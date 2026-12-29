#!/usr/bin/env bash
# Rebuild the wiki: fetch the latest (or $MINDUSTRY_VERSION) release, dump game data, generate the static site.
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.local/opt/jdk-25/bin:/opt/homebrew/opt/openjdk@25/bin:/opt/homebrew/opt/rustup/bin:/opt/homebrew/bin:$PATH"
# One build at a time: concurrent runs share build/next and would clobber each other.
mkdir -p build
if ! mkdir build/.lock 2>/dev/null; then
  pid="$(cat build/.lock/pid 2>/dev/null || true)"
  if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then echo "another build (pid $pid) is running" >&2; exit 1; fi
  rm -rf build/.lock && mkdir build/.lock
fi
echo $$ > build/.lock/pid
trap 'rm -rf build/.lock' EXIT
VER="${MINDUSTRY_VERSION:-$(curl -fsSL https://api.github.com/repos/Anuken/Mindustry/releases/latest | python3 -c 'import json,sys;print(json.load(sys.stdin)["tag_name"])')}"
mkdir -p vendor build
if [[ "$(cat vendor/VERSION 2>/dev/null)" != "$VER" ]]; then
  echo "fetching Mindustry $VER"
  for f in server-release.jar assets.jar; do curl -fsSL -o "vendor/$f.tmp" "https://github.com/Anuken/Mindustry/releases/download/$VER/$f" && mv "vendor/$f.tmp" "vendor/$f"; done
  rm -rf vendor/assets && unzip -q vendor/assets.jar 'assets/*' -d vendor
  echo "$VER" > vendor/VERSION
fi
if [[ -d vendor/wiki/.git ]]; then git -C vendor/wiki pull -q --ff-only || true; else git clone -q --depth 1 https://github.com/MindustryGame/wiki vendor/wiki; fi
[[ -d node_modules/marked ]] || npm ci --silent || npm install --silent
rm -rf build/next && mkdir -p build/classes build/next
# The server (static files plus the blueprint and map libraries); deploy.sh restarts it.
cargo build -q --release --manifest-path packages/mindustry-serve/Cargo.toml
if command -v cargo >/dev/null 2>&1 && [ -f packages/nn_packer/Cargo.toml ]; then
  cargo build -q --lib --manifest-path packages/nn_packer/Cargo.toml --release --target wasm32-unknown-unknown
  cargo build -q --lib --manifest-path packages/blueprint/Cargo.toml --release --target wasm32-unknown-unknown
fi
javac -nowarn -cp vendor/server-release.jar -d build/classes dumper/*.java 2>&1 | grep -v '^Note' || true
java --enable-native-access=ALL-UNNAMED -Dicons=build/next/icons -cp build/classes:vendor/server-release.jar Dump build/data.json
# Planet globes: hex terrain colors and sector outlines (about a second).
java --enable-native-access=ALL-UNNAMED -Djava.awt.headless=true -cp build/classes:vendor/server-release.jar:vendor/assets Globe build/globe.json
# Cache the scan and its PNGs together until the game or renderer changes.
scan_version="$VER-$(cat dumper/Sector{Scan,Map}.java | cksum)"
if [[ "$(cat build/sectors.version 2>/dev/null)" != "$scan_version" || ! -s build/sectors.json || ! -d build/maps ]]; then
  echo "scanning sectors (maps, ores, liquids, waves; about 2 minutes)"
  rm -f build/sectors.version
  # ContentLoader reads sprites/block_colors.png from the client assets.
  java --enable-native-access=ALL-UNNAMED -Djava.awt.headless=true -cp build/classes:vendor/server-release.jar:vendor/assets SectorScan build/sectors.json.tmp
  mv build/sectors.json.tmp build/sectors.json
  echo "$scan_version" > build/sectors.version
fi
OUT=build/next node gen/gen.mjs
# atomic-ish swap so the live site never serves a half-built tree
rm -rf build/old; [[ -d build/site ]] && mv build/site build/old; mv build/next build/site; rm -rf build/old
echo "built $VER at $(date)"
