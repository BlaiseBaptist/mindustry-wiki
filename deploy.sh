#!/usr/bin/env bash
# Deploy the live wiki: fast-forward to origin/main, rebuild the site and server, install the server's
# launchd job from hosting/ if it changed (else restart it), check it answers.
# Wrapped in main so bash parses the whole file before the pull can rewrite it.
set -euo pipefail
main() {
  cd "$(dirname "$0")"
  git fetch -q origin
  git switch -q main
  git merge --ff-only -q origin/main
  ./build.sh
  local label=com.blaise.mindustry-wiki.serve domain="gui/$(id -u)"
  local plist="$HOME/Library/LaunchAgents/$label.plist"
  mkdir -p logs
  if cmp -s "hosting/$label.plist" "$plist"; then
    launchctl kickstart -k "$domain/$label"
  else
    cp "hosting/$label.plist" "$plist"
    launchctl bootout "$domain/$label" 2>/dev/null || true
    for _ in 1 2 3 4 5; do launchctl bootstrap "$domain" "$plist" 2>/dev/null && break; sleep 1; done
  fi
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    if curl -fsS -o /dev/null http://127.0.0.1:8747/; then echo "deployed $(git rev-parse --short HEAD)"; return; fi
    sleep 1
  done
  echo "server did not answer on 127.0.0.1:8747" >&2; return 1
}
main "$@"
