#!/usr/bin/env bash
# Deploy the live wiki (run on war, which hosts it): fast-forward to origin/main, rebuild the site and
# server, install the systemd user units from hosting/, restart the server, check it answers.
# Wrapped in main so bash parses the whole file before the pull can rewrite it.
set -euo pipefail
main() {
  cd "$(dirname "$0")"
  git fetch -q origin
  git switch -q main
  git merge --ff-only -q origin/main
  ./build.sh
  local units="$HOME/.config/systemd/user"
  mkdir -p "$units"
  cp hosting/*.service hosting/*.timer "$units/"
  systemctl --user daemon-reload
  systemctl --user enable -q mindustry-wiki.service
  systemctl --user enable -q --now mindustry-wiki-build.timer
  systemctl --user restart mindustry-wiki.service
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    if curl -fsS -o /dev/null http://127.0.0.1:8747/; then echo "deployed $(git rev-parse --short HEAD)"; return; fi
    sleep 1
  done
  echo "server did not answer on 127.0.0.1:8747" >&2; return 1
}
main "$@"
