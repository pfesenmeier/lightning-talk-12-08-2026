#!/usr/bin/env bash
# A pretend coding agent for the plex demos in script.lua: no network, no
# account. It reports its state the way Claude Code does, with OSC 7501:
#   ESC ] 7501 ; key=value:key=value ESC \
# `title` and `msg` are base64. Usage: fake-agent.sh [prompt]

prompt=${1:-fix the build}

osc() { printf '\033]7501;app=fake-agent:%s\033\\' "$1"; }
b64() { printf '%s' "$1" | base64 | tr -d '\n'; }

echo "fake agent: $prompt"
for p in 0 20 40 60 80; do
  osc "state=working:progress=$p:title=$(b64 "$prompt")"
  echo "thinking... $p%"
  sleep 1
done

osc "state=blocked:kind=permission:msg=$(b64 'run make test?')"
read -rp 'Allow make test? [y/n] ' answer

if [ "$answer" = y ]; then
  osc "state=working:progress=90:title=$(b64 "$prompt")"
  echo 'running make test...'
  sleep 2
  osc "state=done:title=$(b64 "$prompt")"
  echo 'done!'
else
  osc "state=error:msg=$(b64 'permission denied')"
  echo 'gave up'
fi
read -rp 'press Enter to exit '
