#!/usr/bin/env bash
# gen/base.css is the shared design system for the Mindustry, Factorio and shapez.io wikis.
# This repo (mindustry-wiki) holds the canonical copy; run this after editing it to copy it
# byte-for-byte into the sister repos. Override locations with FACTORIO_WIKI / SHAPEZ_WIKI.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
for dest in "${FACTORIO_WIKI:-$HOME/factorio-wiki}" "${SHAPEZ_WIKI:-$HOME/shapez-wiki}"; do
  if [[ -d "$dest/gen" ]]; then cp "$here/gen/base.css" "$dest/gen/base.css" && echo "synced -> $dest/gen/base.css"
  else echo "skip (no $dest/gen)" >&2; fi
done
