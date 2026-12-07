-- Live demos for the "Lua stdlib" and "Editor stdlib" slides. Needs Neovim 0.12+.
--
-- Each example is one paragraph with no blank lines inside, so:
--   vip        select the block under the cursor
--   :lua       runs it (the prompt shows :'<,'>lua)
--   :messages  scroll back through everything printed
--
-- Blocks are wrapped in `do ... end` so each one runs on its own: locals
-- do not survive from one :lua to the next anyway.

---------------------------------------------------------------------------
-- LUA STDLIB: the `vim` module
---------------------------------------------------------------------------

-- vim.iter: one chainable API over lists, dicts and plain Lua iterators
do
  local nums = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }
  local odd_squares = vim.iter(nums)
    :filter(function(n) return n % 2 == 1 end)
    :map(function(n) return n * n end)
    :totable()
  vim.print(odd_squares) --> { 1, 9, 25, 49, 81 }
  print(vim.iter(nums):fold(0, function(sum, n) return sum + n end)) --> 55
  -- take() with a predicate and unique() are new in 0.12
  vim.print(vim.iter({ 1, 2, 3, 10, 1 }):take(function(n) return n < 5 end):totable()) --> { 1, 2, 3 }
  vim.print(vim.iter({ 'a', 'b', 'a', 'c', 'b' }):unique():totable()) --> { 'a', 'b', 'c' }
end

-- vim.iter on any iterator: gmatch, dict pairs, enumerate, join
do
  local words = vim.iter(('the quick brown fox'):gmatch('%a+'))
    :map(string.upper)
    :join(' | ')
  print(words) --> THE | QUICK | BROWN | FOX
  -- dicts yield (key, value); vim.spairs walks them in sorted key order
  local cfg = vim.iter(vim.spairs({ theme = 'dark', font = 'mono', size = 14 }))
    :map(function(k, v) return k .. '=' .. tostring(v) end)
    :join(', ')
  print(cfg) --> font=mono, size=14, theme=dark
  vim.iter({ 'a', 'b', 'c' }):enumerate():each(function(i, s) print(i, s) end)
end

-- Tables: deepcopy, deep merge, auto-vivifying tables
do
  local defaults = { ui = { border = 'rounded', width = 80 }, keys = { 'q' } }
  local copy = vim.deepcopy(defaults)
  copy.ui.width = 120
  print('original untouched:', defaults.ui.width) --> 80
  local merged = vim.tbl_deep_extend('force', defaults, { ui = { width = 100 } })
  vim.print(merged) --> ui keeps border = 'rounded', width becomes 100
  local by_ext = vim.defaulttable() -- missing keys spring into empty tables
  for _, f in ipairs({ 'a.lua', 'b.md', 'c.lua' }) do
    table.insert(by_ext[vim.fs.ext(f)], f)
  end
  print(vim.inspect(by_ext, { -- hide the metatables defaulttable adds
    process = function(item, path) if path[#path] ~= vim.inspect.METATABLE then return item end end,
  })) --> { lua = { 'a.lua', 'c.lua' }, md = { 'b.md' } }
end

-- Strings: split, trim, startswith, inspect
do
  vim.print(vim.split('a,b,,c', ',')) --> { 'a', 'b', '', 'c' }
  vim.print(vim.split(',a,b,,c,', ',', { trimempty = true })) --> same: empty ends dropped
  print('[' .. vim.trim('   padded   ') .. ']') --> [padded]
  print(vim.startswith('neovim', 'neo'), vim.endswith('neovim', 'vim')) --> true true
  print(vim.inspect({ nested = { 1, 2, { deep = true } } }))
end

-- Lists: dedupe in place and binary search (new in 0.12)
do
  local t = { 1, 2, 2, 3, 1, 4 }
  vim.list.unique(t)
  vim.print(t) --> { 1, 2, 3, 4 }
  local sorted = { 10, 20, 30, 40 }
  local at = vim.list.bisect(sorted, 25)
  table.insert(sorted, at, 25)
  vim.print(sorted) --> { 10, 20, 25, 30, 40 }
end

-- Encoding: JSON (pretty printing is new in 0.12), base64, hex
do
  local data = { name = 'neovim', tags = { 'editor', 'lua' }, stars = 90000 }
  print(vim.json.encode(data, { indent = '  ', sort_keys = true }))
  vim.print(vim.json.decode('{ "a": 1 /* comments ok */ }', { skip_comments = true }))
  local b64 = vim.base64.encode('hello, lightning talk')
  print(b64, '->', vim.base64.decode(b64))
  print(vim.text.hexencode('nvim')) --> 6E76696D
end

-- Text diffs without a shell: vim.text.diff
do
  local before = 'one\ntwo\nthree\n'
  local after = 'one\n2\nthree\nfour\n'
  print(vim.text.diff(before, after))
end

-- Versions: parse, compare, ranges
do
  local v = vim.version() -- the running Neovim
  print('running', tostring(v))
  print('>= 0.12?', vim.version.ge(v, '0.12'))
  local range = vim.version.range('^1.2')
  print(tostring(range), range:has('1.9.0'), range:has('2.0.0')) --> ... true false
  print(vim.version.cmp('1.10.0', '1.9.3')) --> 1 (not fooled by string order)
end

-- vim.re: PEG grammars (LPeg) when Lua patterns are not enough
do
  local kv = vim.re.compile([[
    pairs <- {| pair (',' pair)* |}
    pair  <- {| {%w+} '=' {%w+} |}
  ]])
  vim.print(kv:match('a=1,b=2,c=3')) --> { { 'a', '1' }, { 'b', '2' }, { 'c', '3' } }
end

---------------------------------------------------------------------------
-- EDITOR STDLIB: the editor as a runtime
---------------------------------------------------------------------------

-- File system: find the project root, list it, find files by predicate
do
  local root = vim.fs.root(0, { '.git', 'init.lua' }) or vim.uv.cwd()
  print('root:', root)
  for name, type in vim.fs.dir(root) do
    print(type, name)
  end
  local lua_files = vim.fs.find(function(name) return vim.fs.ext(name) == 'lua' end, {
    path = root, type = 'file', limit = math.huge,
  })
  for _, f in ipairs(lua_files) do
    print('lua:', vim.fs.relpath(root, f))
  end
  print(vim.fs.joinpath(root, 'slides.md'))
end

-- File watcher: libuv fs_event (inotify / FSEvents under the hood)
do
  local path = vim.fn.tempname()
  vim.fn.writefile({ 'v1' }, path)
  local watcher = assert(vim.uv.new_fs_event())
  watcher:start(path, {}, vim.schedule_wrap(function(err, fname, events)
    print('changed:', vim.fs.basename(fname), vim.inspect(events), '->', vim.fn.readfile(path)[1])
  end))
  print('watching', path)
  -- Simulate edits from "somewhere else", then clean up.
  vim.defer_fn(function() vim.fn.writefile({ 'v2' }, path) end, 300)
  vim.defer_fn(function() vim.fn.writefile({ 'v3' }, path) end, 800)
  vim.defer_fn(function()
    watcher:stop()
    watcher:close()
    vim.fs.rm(path)
    print('watcher closed')
  end, 1500)
end

-- Processes: vim.system, sync and async
do
  local res = vim.system({ 'git', 'log', '--oneline', '-3' }, { text = true }):wait()
  print('exit', res.code)
  print(res.stdout)
  vim.system({ 'sh', '-c', 'sleep 1; echo done in the background' }, { text = true }, function(r)
    vim.schedule(function() print(vim.trim(r.stdout)) end)
  end)
  print('...not blocked')
end

-- Tree-sitter: query THIS buffer like a database (Lua parser ships with nvim)
do
  local parser = assert(vim.treesitter.get_parser(0, 'lua'))
  local root = parser:parse()[1]:root()
  local query = vim.treesitter.query.parse('lua', '(function_call name: (_) @fn)')
  local counts = vim.defaulttable(function() return 0 end)
  for _, node in query:iter_captures(root, 0) do
    local name = vim.treesitter.get_node_text(node, 0)
    counts[name] = counts[name] + 1
  end
  local top = vim.iter(pairs(counts)):totable()
  table.sort(top, function(a, b) return a[2] > b[2] end)
  for i = 1, math.min(8, #top) do
    print(('%3d  %s'):format(top[i][2], top[i][1]))
  end
end

-- Tree-sitter on a plain string: pull every heading out of slides.md
do
  local root = vim.fs.root(0, '.git') or vim.uv.cwd()
  local src = table.concat(vim.fn.readfile(vim.fs.joinpath(root, 'slides.md')), '\n')
  local parser = vim.treesitter.get_string_parser(src, 'markdown')
  local tree = parser:parse()[1]
  local query = vim.treesitter.query.parse('markdown', '(atx_heading (inline) @title)')
  for _, node in query:iter_captures(tree:root(), src) do
    print('slide:', vim.treesitter.get_node_text(node, src))
  end
end

-- LSP: what init.lua registered (vim.lsp.config + vim.lsp.enable, no plugin)
do
  local cfg = vim.lsp.config.lua_ls
  if not cfg then return print('lua_ls is not registered: start with  nvim -u init.lua') end
  print('cmd:         ', table.concat(cfg.cmd, ' '))
  print('filetypes:   ', table.concat(cfg.filetypes, ', '))
  print('library:     ', table.concat(cfg.settings.Lua.workspace.library, ', '))
  print('enabled:     ', vim.lsp.is_enabled('lua_ls'))
  print('installed at:', vim.fn.exepath('lua-language-server'))
end

-- LSP: ask the attached servers for this file's symbols
do
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients == 0 then return print('no LSP client attached; run the block above') end
  for _, client in ipairs(clients) do
    print('attached:', client.name, client.root_dir)
  end
  local params = { textDocument = vim.lsp.util.make_text_document_params() }
  vim.lsp.buf_request_all(0, 'textDocument/documentSymbol', params, function(results)
    for _, res in pairs(results) do
      local symbols = res.result or {}
      print(#symbols .. ' symbols, the first few:')
      for i = 1, math.min(8, #symbols) do
        print('  ' .. vim.lsp.protocol.SymbolKind[symbols[i].kind], symbols[i].name)
      end
    end
  end)
end

-- LSP: hover over vim.deepcopy, the docs come from Neovim's own runtime
do
  local lnum = vim.fn.search([[vim\.deepcopy(defaults)]], 'nw') -- in the Tables block
  local col = vim.fn.getline(lnum):find('deepcopy') - 1
  local params = {
    textDocument = vim.lsp.util.make_text_document_params(),
    position = { line = lnum - 1, character = col },
  }
  vim.lsp.buf_request_all(0, 'textDocument/hover', params, function(results)
    for _, res in pairs(results) do
      local text = res.result and res.result.contents.value or 'no hover yet, try again'
      print(table.concat(vim.list_slice(vim.split(text, '\n'), 1, 12), '\n'))
    end
  end)
end

-- HTTP get: vim.net.request (new in 0.12, uses curl)
do
  vim.net.request('https://api.github.com/repos/neovim/neovim', {}, vim.schedule_wrap(function(err, res)
    if err then return print('error:', err) end
    local repo = vim.json.decode(res.body)
    print(('%s has %d stars'):format(repo.full_name, repo.stargazers_count))
  end))
  print('request sent, still responsive...')
end

-- HTTP serve + get: a tiny server on libuv TCP, then fetch from it
do
  local server = assert(vim.uv.new_tcp())
  server:bind('127.0.0.1', 0) -- port 0: let the OS pick a free one
  server:listen(128, function(err)
    assert(not err, err)
    local sock = assert(vim.uv.new_tcp())
    server:accept(sock)
    sock:read_start(function(read_err, chunk)
      if read_err or not chunk then return sock:close() end
      local path = chunk:match('^GET (%S+)') or '?'
      local body = vim.json.encode({ hello = 'from inside neovim', path = path, pid = vim.uv.os_getpid() })
      sock:write(table.concat({
        'HTTP/1.1 200 OK',
        'Content-Type: application/json',
        'Content-Length: ' .. #body,
        'Connection: close',
        '',
        body,
      }, '\r\n'), function() sock:close() end)
    end)
  end)
  local url = ('http://127.0.0.1:%d/lightning'):format(server:getsockname().port)
  print('serving on', url)
  vim.net.request(url, {}, vim.schedule_wrap(function(err, res)
    print(err or ('got: ' .. res.body))
    server:close()
    print('server closed')
  end))
end

---------------------------------------------------------------------------
-- CLIENT / SERVER: every nvim is a server, the TUI is just a client
---------------------------------------------------------------------------
--
-- Demo sequence (:h ui-lifecycle). Start the talk nvim at a known address:
--
--   $ nvim --listen /tmp/talk.sock -u init.lua script.lua
--
--  1. Run "Who am I?" below            -> startreason = normal
--  2. :restart lua print('back! startreason = ' .. vim.v.startreason)
--     Same windows, same cursor, brand new process (ZR does the same).
--     Run "Who am I?" again: new pid, startreason = restart.
--  3. :detach
--     The terminal is back, but the editor is still running:
--       $ nvim --server /tmp/talk.sock --remote-expr 'v:servername'
--       $ nvim --server /tmp/talk.sock --remote README.md
--       $ nvim --server /tmp/talk.sock --remote-ui
--     Reattached, and README.md is open.
--     Run the same --remote-ui in a second terminal, then "Who's connected?":
--     two TUIs on one editor, typing in either shows up in both.
--  4. Run "Start a second nvim" and "Drive it over RPC" below.
--  5. :connect /tmp/talk-other.sock
--     This UI now shows the other nvim, with the text Lua wrote into it.
--  6. :connect! /tmp/talk.sock
--     Back home; the "!" stops the other nvim, since no UI is left on it.

-- Who am I? Server address, process, why it started, attached UIs
do
  print('server:     ', vim.v.servername)
  print('all servers:', table.concat(vim.fn.serverlist(), ', '))
  print('pid:        ', vim.uv.os_getpid())
  print('startreason:', vim.v.startreason)
  for _, ui in ipairs(vim.api.nvim_list_uis()) do
    print(('ui on channel %d: %dx%d'):format(ui.chan, ui.width, ui.height))
  end
end

-- Who's connected? Every channel on this server: UIs, RPC clients, terminals
do
  print('server: ' .. vim.v.servername)
  local ui_chans = {}
  for _, ui in ipairs(vim.api.nvim_list_uis()) do
    ui_chans[ui.chan] = ('%dx%d'):format(ui.width, ui.height)
  end
  for _, chan in ipairs(vim.api.nvim_list_chans()) do
    local client = chan.client or {}
    print(('chan %-3d %-8s %-8s %-12s %s'):format(
      chan.id,
      chan.stream,                 -- stdio, socket, job, stderr
      chan.mode,                   -- rpc, terminal, bytes
      client.name or '-',          -- e.g. nvim-tui (set via nvim_set_client_info)
      ui_chans[chan.id] and ('UI ' .. ui_chans[chan.id]) or ''
    ))
  end
end

-- Start a second nvim: headless, no UI at all, listening on its own socket
do
  local addr = '/tmp/talk-other.sock'
  vim.fn.jobstart({ 'nvim', '--headless', '--clean', '--listen', addr }, { detach = true })
  local up = vim.wait(3000, function() return vim.uv.fs_stat(addr) ~= nil end)
  print(up and ('other nvim listening on ' .. addr) or 'other nvim did not start')
end

-- Drive it over RPC from Lua: the same API every UI and plugin client uses
do
  local chan = vim.fn.sockconnect('pipe', '/tmp/talk-other.sock', { rpc = true })
  vim.rpcrequest(chan, 'nvim_buf_set_lines', 0, 0, -1, false, {
    '# Written over RPC',
    '',
    'from ' .. vim.v.servername .. ' (pid ' .. vim.uv.os_getpid() .. ')',
    'at ' .. os.date('%H:%M:%S'),
  })
  vim.rpcrequest(chan, 'nvim_set_option_value', 'filetype', 'markdown', {})
  local info = vim.rpcrequest(chan, 'nvim_exec_lua', [[
    return { pid = vim.uv.os_getpid(), uis = #vim.api.nvim_list_uis() }
  ]], {})
  print(('other nvim: pid %d, %d UIs attached'):format(info.pid, info.uis))
  vim.fn.chanclose(chan)
  print('now try  :connect /tmp/talk-other.sock')
end

-- Other nvims on this machine: peer=true lists servers this one did not start.
-- It finds nvims at their default address (no --listen), so start one in
-- another terminal with plain `nvim` first; /tmp/talk-other.sock won't show.
do
  print('ours:  ', table.concat(vim.fn.serverlist(), ', '))
  print('peers: ', table.concat(vim.fn.serverlist({ peer = true }), ', '))
end

---------------------------------------------------------------------------
-- HEADS UP: 0.13 is coming soon (talk only, this demo runs on 0.12)
---------------------------------------------------------------------------
--
-- Not runnable on 0.12. From :h :connect and :h remote-ssh on master:
--
--   :connect
--     No arguments: a menu of known nvim servers plus the hosts in
--     ~/.ssh/config, most recently active first.
--
--   :connect ssh://[{user}@]{host}[:{port}]
--     e.g. :connect ssh://myhost  or  :connect ssh://root@server:2222
--     Attaches this UI to nvim on the remote over an SSH tunnel. Installs
--     nvim there if needed, copies your config to ~/.config/nvim-remote/.
--     Needs key-based ssh auth.
--
--   :detach!
--     Keep the server running if the terminal or ssh link drops.
--
--   Also: :connect! goes away; plain :connect stops the server you leave
--   when no other UI is attached to it.

---------------------------------------------------------------------------
-- TERMINAL: a real terminal emulator (libvterm) you can script
---------------------------------------------------------------------------
--
-- Demo sequence:
--  1. Run "Start a terminal" below: a shell opens in a split.
--  2. Run "Listen for escape sequences", then in that shell type:
--       printf '\033]7777;hello from the shell\033\\'
--     and nvim pops a notification. Then  cd /tmp  and watch :pwd follow.
--  3. Run "Shell integration": every prompt gets a sign, and ]] / [[
--     jump between prompts in Normal mode.
--  4. Run "Send keys", then "A terminal with Lua behind it": the cursor
--     lands in the new split, press <C-b> and type. <C-b> then <C-w>p to
--     get back to script.lua, and run "Exit codes".
--
-- Terminal-mode keys: <C-b> toggles in and out of Terminal mode (init.lua
-- maps it; the built-in way out is <C-\><C-n>, and i goes back in).

-- Start a terminal: :terminal, term:// buffers, or jobstart with term=true
do
  vim.cmd('botright 15split')
  vim.cmd.enew()
  -- bash --norc: PROMPT_COMMAND below is bash-only, and no rc overrides it
  local chan = vim.fn.jobstart({ 'bash', '--norc' }, { term = true })
  vim.g.demo_term_chan = chan -- keep it for the blocks below
  vim.g.demo_term_buf = vim.api.nvim_get_current_buf()
  print(('terminal on channel %d, buffer %d, pid %d'):format(
    chan, vim.g.demo_term_buf, vim.fn.jobpid(chan)))
  vim.cmd.wincmd('p') -- back to script.lua
end

-- Listen for escape sequences: TermRequest fires on OSC / DCS / APC output
do
  if not vim.g.demo_term_chan then return print('run "Start a terminal" first') end
  local group = vim.api.nvim_create_augroup('demo.termrequest', {})
  vim.api.nvim_create_autocmd('TermRequest', {
    group = group,
    callback = function(ev)
      local seq = ev.data.sequence
      -- A made-up OSC 7777: any program in the terminal can call into nvim
      local msg = seq:match('^\027%]7777;(.*)')
      if msg then
        vim.notify('terminal says: ' .. msg)
        return
      end
      -- OSC 7: the shell reports its directory, nvim follows with :lcd
      local dir = seq:match('^\027%]7;file://[^/]*(/.*)')
      if dir and vim.fn.isdirectory(dir) == 1 then
        vim.b[ev.buf].osc7_dir = dir
        if vim.api.nvim_get_current_buf() == ev.buf then vim.cmd.lcd(dir) end
        print('shell moved to ' .. dir)
      end
    end,
  })
  -- Teach the demo shell to report its directory after every command
  vim.fn.chansend(vim.g.demo_term_chan,
    [[PROMPT_COMMAND='printf "\033]7;file://%s%s\007" "$HOSTNAME" "$PWD"']] .. '\r')
  print('listening; try the printf from the demo notes in the terminal')
end

-- Shell integration: OSC 133 marks each prompt, ]] and [[ jump between them
do
  if not vim.g.demo_term_chan then return print('run "Start a terminal" first') end
  local ns = vim.api.nvim_create_namespace('demo.prompt')
  vim.api.nvim_create_autocmd('TermRequest', {
    group = vim.api.nvim_create_augroup('demo.prompt', {}),
    callback = function(ev)
      if ev.data.sequence:match('^\027%]133;A') then
        local lnum = ev.data.cursor[1]
        if lnum > 0 then
          vim.api.nvim_buf_set_extmark(ev.buf, ns, lnum - 1, 0, {
            sign_text = '▶', sign_hl_group = 'SpecialChar',
          })
        end
      end
    end,
  })
  local win = vim.fn.bufwinid(vim.g.demo_term_buf)
  if win ~= -1 then vim.wo[win].signcolumn = 'auto' end
  -- Emit OSC 133;A at each prompt (keeping the OSC 7 from the block above)
  vim.fn.chansend(vim.g.demo_term_chan,
    [[PROMPT_COMMAND="$PROMPT_COMMAND"'; printf "\033]133;A\007"']] .. '\r')
  print('prompts now get a sign; run a few commands, then ]] / [[ in Normal mode')
end

-- Send keys: chansend types into the terminal; b:term_title is its title
do
  if not vim.g.demo_term_chan then return print('run "Start a terminal" first') end
  local chan = vim.g.demo_term_chan
  vim.fn.chansend(chan, 'echo "typed by Lua at $(date +%T)"; ls\r')
  vim.fn.chansend(chan, [[printf '\033]2;my demo title\007']] .. '\r')
  vim.defer_fn(function()
    print('title:', vim.b[vim.g.demo_term_buf].term_title)
  end, 300)
end

-- A terminal with Lua behind it: nvim_open_term renders ANSI, no process
do
  vim.cmd('botright 10split')
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(0, buf)
  local chan
  chan = vim.api.nvim_open_term(buf, {
    -- Every key typed in Terminal mode comes here; echo it back, shouting
    on_input = function(_, _, _, data)
      vim.api.nvim_chan_send(chan, data == '\r' and '\r\n> ' or data:upper())
    end,
  })
  vim.api.nvim_chan_send(chan, table.concat({
    '\027[1;35mHello\027[0m from \027[4mnvim_open_term\027[0m',
    '\027[32mgreen\027[0m \027[33myellow\027[0m \027[44m blue bg \027[0m',
    'type here (press i first), it SHOUTS back',
    '> ',
  }, '\r\n'))
end

-- Exit codes: TermClose reports the status of the job
do
  if not vim.g.demo_term_chan then return print('run "Start a terminal" first') end
  vim.api.nvim_create_autocmd('TermClose', {
    group = vim.api.nvim_create_augroup('demo.termclose', {}),
    callback = function(ev)
      print(('terminal %d exited with status %d'):format(ev.buf, vim.v.event.status))
    end,
  })
  vim.fn.chansend(vim.g.demo_term_chan, 'exit 3\r')
end

---------------------------------------------------------------------------
-- PLEX: agents side by side, built from the parts above
---------------------------------------------------------------------------
--
-- plex.nvim is set up in init.lua. fake-agent.sh, next to this file, is a
-- pretend agent: it reports its state with OSC 7501 like Claude Code does,
-- with no network or account. Swap in real Claude Code where noted.
--
-- Demo sequence:
--  1. plex.term: run "A fake agent". Watch the statusline icon go
--     ○ ◔ ◑ ◕, then ⏸ with a notification. Type y and Enter: ● and "is done".
--     <C-b> then <C-w>p to get back here.
--  2. plex.termlink: run "Links in a terminal", then click a link, or <C-b>
--     and gf on it. <C-o> comes back.
--  3. plex.projects: run "Add this folder as a project", then "Start its
--     server", then :PlexProjectConnect lightning-talk-12-08-2026 and look
--     around (:pwd, :ls). The printed :connect command brings you back.
--  4. plex.agents: run "Start two agents", then "List the agents" a few
--     times. The statusline counts them.
--  5. plex.explorer: <Leader>ep. l on the project, l on default: the agents.
--     h back to workspaces, add a line  demo/say hi  and press =, then y:
--     a git worktree and an agent in it. <Tab> for every agent, <CR> on one
--     to jump to it. q closes.
--  6. Run "Clean up".

-- A fake agent (plex.term): in a split; its state shows in the statusline
do
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  vim.api.nvim_create_autocmd('User', {
    group = vim.api.nvim_create_augroup('demo.plexterm', {}),
    pattern = 'PlexTermStatus',
    callback = function(ev)
      local s = ev.data.status
      print(('buffer %d: %s %s'):format(ev.data.buf, s and s.state or 'cleared',
        s and (s.progress or s.kind or '') or ''))
    end,
  })
  vim.cmd('botright 12split')
  vim.cmd.enew()
  vim.fn.jobstart({ vim.fs.joinpath(dir, 'fake-agent.sh'), 'fix the build' }, { term = true })
  vim.cmd.startinsert()
end

-- What plex.term knows about every terminal (run after the one above)
do
  for buf, status in pairs(PlexTerm.statuses()) do
    print(buf, PlexTerm.get_icon(buf), vim.inspect(status))
  end
  print('most urgent, sent to your terminal tab:', vim.inspect(PlexTerm.get_editor_icon()))
end

-- Links in a terminal (plex.termlink): OSC 8 links, clickable in nvim
do
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  local init = vim.fs.joinpath(dir, 'init.lua')
  local line = vim.iter(ipairs(vim.fn.readfile(init)))
    :find(function(_, l) return l:find('plex.termlink', 1, true) end)
  -- ESC ] 8 ; ; URI ESC \  text  ESC ] 8 ; ; ESC \
  local link = function(uri, text) return ('\27]8;;%s\27\\%s\27]8;;\27\\'):format(uri, text) end
  local text = table.concat({
    'a file at a line: ' .. link(('file://%s#L%d'):format(init, line), 'init.lua'),
    'a web page:       ' .. link('https://neovim.io/doc/user/terminal.html', 'terminal docs'),
    'ls --hyperlink (GNU ls; eza --hyperlink on macOS):',
  }, '\n')
  vim.cmd('botright 12split')
  vim.cmd.enew()
  vim.fn.jobstart({ 'bash', '--norc', '-c',
    'printf "%s\\n" "$1"; ls --hyperlink=always "$2"; exec bash --norc', '_', text, dir },
    { term = true })
  vim.defer_fn(function()
    print('links:', vim.inspect(PlexTermLink.get_links(vim.api.nvim_get_current_buf())))
  end, 500)
end

-- Add this folder as a project (plex.projects); a git repo, so worktrees
do
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  local name = PlexProjects.add(dir)
  for _, ws in ipairs(PlexProjects.workspaces(name)) do
    print(ws.label, ws.path, ws.addr)
  end
end

-- Start its server (plex.projects): a headless nvim; run Lua in it
do
  local name = 'lightning-talk-12-08-2026'
  local addr = PlexProjects.ensure(name)
  print('server:', addr)
  print('its pid:', PlexProjects.run(name, 'default', 'return vim.fn.getpid()'),
    'ours:', vim.fn.getpid())
  print('its cwd:', PlexProjects.run(name, 'default', 'return vim.fn.getcwd()'))
  print('running:', vim.inspect(vim.tbl_map(function(s) return s.label end, PlexProjects.servers())))
  print(('go:   :PlexProjectConnect %s'):format(name))
  print(('back: :connect %s'):format(vim.v.servername))
end

-- Start two agents (plex.agents) in the project's server, without showing
-- them. To use real Claude Code, skip the setup line: agent_cmd defaults to
-- { 'claude' }, with the prompt appended.
do
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  require('plex.agents').setup({ agent_cmd = { vim.fs.joinpath(dir, 'fake-agent.sh') } })
  local addr = PlexProjects.ensure('lightning-talk-12-08-2026')
  print('buffer', PlexAgents.add(addr, 'fix the login bug'), 'in', addr)
  print('buffer', PlexAgents.add(addr, 'write the release notes'), 'in', addr)
end

-- List the agents (plex.agents) in every running project server, asked over
-- RPC. Run it a few times: the states move on.
do
  for _, a in ipairs(PlexAgents.list()) do
    print(a.icon, a.server.label or a.server.addr, 'buffer ' .. a.bufnr, a.text)
  end
end

-- Clean up: stop the project's servers (their agents with them), then drop
-- it from the list. remove() refuses the project this nvim's cwd is in, so
-- step out for it. A worktree made in the explorer stays: delete its line
-- there first.
do
  local name = 'lightning-talk-12-08-2026'
  if #PlexProjects.servers() > 0 then PlexProjects.stop(name, nil, true) end
  vim.cmd.cd('~')
  PlexProjects.remove(name, true)
  vim.cmd.cd('-')
  print('projects left:', #PlexProjects.list(), 'servers left:', #PlexProjects.servers())
end
