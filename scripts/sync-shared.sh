#!/usr/bin/env bash
# Files shared byte-for-byte by every wiki: the design system (gen/base.css), the list of wikis behind
# each site's /wikis/ page (gen/wikis.mjs), the static server (packages/wiki-serve) and the tests that
# guard them. This repo (mindustry-wiki)
# holds the canonical copies; run this after editing one to copy them into the sister checkouts.
# Sister checkouts live at ~/<name>-wiki; set WIKIS_HOME to look elsewhere.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
files=(gen/base.css gen/wikis.mjs tests/base-css.test.mjs tests/wikis.test.mjs tests/wiki-serve.test.mjs tests/helpers/wiki-serve.mjs
       packages/wiki-serve/Cargo.toml packages/wiki-serve/Cargo.lock packages/wiki-serve/src/lib.rs packages/wiki-serve/src/main.rs)
for name in factorio shapez shapez2 space-engineers space-engineers-2 nightreign; do
  dest="${WIKIS_HOME:-$HOME}/$name-wiki"
  if [[ ! -d "$dest/gen" ]]; then echo "skip (no $dest/gen)" >&2; continue; fi
  for f in "${files[@]}"; do mkdir -p "$dest/$(dirname "$f")" && cp "$here/$f" "$dest/$f"; done
  echo "synced -> $dest"
done
