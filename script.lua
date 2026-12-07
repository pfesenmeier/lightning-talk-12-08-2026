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
  vim.print(by_ext) --> { lua = { 'a.lua', 'c.lua' }, md = { 'b.md' } }
end

-- Strings: split, trim, startswith, inspect
do
  vim.print(vim.split('a,b,,c', ',')) --> { 'a', 'b', '', 'c' }
  vim.print(vim.split('a,b,,c', ',', { trimempty = true, plain = true }))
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

-- LSP: configure and enable a server, no plugin (needs lua-language-server)
do
  vim.lsp.config('lua_ls', {
    cmd = { 'lua-language-server' },
    filetypes = { 'lua' },
    root_markers = { { '.luarc.json', '.luarc.jsonc' }, '.git' },
    settings = { Lua = { runtime = { version = 'LuaJIT' } } },
  })
  if vim.fn.executable('lua-language-server') == 1 then
    vim.lsp.enable('lua_ls') -- attaches to this buffer and every Lua buffer after
    print('lua_ls enabled; give it a second, then run the next block')
  else
    print('lua-language-server is not on $PATH')
  end
end

-- LSP: ask the attached servers for this file's symbols
do
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    print('attached:', client.name, client.root_dir)
  end
  local params = { textDocument = vim.lsp.util.make_text_document_params() }
  vim.lsp.buf_request_all(0, 'textDocument/documentSymbol', params, function(results)
    for _, res in pairs(results) do
      for _, sym in ipairs(res.result or {}) do
        print(vim.lsp.protocol.SymbolKind[sym.kind], sym.name)
      end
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

---------------------------------------------------------------------------
-- COMING IN 0.13 (nightly): :connect with no arguments, and over SSH
---------------------------------------------------------------------------
--
-- From :h :connect and :h remote-ssh on the master branch:
--
--   :connect
--     A menu (vim.ui.select) of servers from serverlist() plus the hosts in
--     ~/.ssh/config, most recently active first. Pick one to attach to it.
--
--   :connect ssh://[{user}@]{host}[:{port}]
--     :connect ssh://myhost
--     :connect ssh://user@192.168.1.100
--     :connect ssh://root@server:2222
--     Uses the remote nvim if it is at least as new as yours, otherwise
--     installs one; copies stdpath('config') to ~/.config/nvim-remote/
--     (no plugins: vim.pack installs those); runs it with
--     NVIM_APPNAME=nvim-remote and attaches this UI through an SSH tunnel.
--     Needs key-based ssh auth (it runs with BatchMode=yes, so no prompts).
--
--   :detach!
--     Mark this UI "detachable": if the terminal or ssh link dies, the
--     server keeps running. Reconnect with :connect ssh://myhost, then
--     :connect (no arguments) on the remote to pick your old session.
--
-- Changes to the 0.12 demo above when running 0.13:
--   - :connect! is gone. Plain :connect now stops the server you leave if
--     this was its only UI, unless you ran :detach! first. So in step 5,
--     run :detach! before :connect if you want to come back to talk.sock.
--
-- Demo sequence (0.13):
--  1. Run "Start a second nvim" above, so there is a server to list.
--  2. :connect              -> pick /tmp/talk-other.sock from the menu
--  3. :connect              -> pick talk.sock again to come home
--  4. :connect ssh://myhost -> same UI, the remote machine's nvim
--     (the default statusline shows the remote hostname)

-- Which servers would :connect list? serverlist() finds the other nvims too
do
  if vim.fn.has('nvim-0.13') == 1 then
    -- info=true (0.13): address, pid, own, and last user activity per server
    for _, s in ipairs(vim.fn.serverlist({ info = true })) do
      print(('%-40s pid %-7d %s'):format(s.addr, s.pid, s.own and '(this one)' or ''))
    end
  else
    print('running ' .. tostring(vim.version()) .. ': the :connect menu and ssh:// need 0.13')
    vim.print(vim.fn.serverlist({ peer = true })) -- peer=true: other nvims, not just ours
  end
end
