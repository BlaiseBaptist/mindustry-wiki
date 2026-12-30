#!/bin/sh
# Builds the kiln versions of explore/sim2 and of the search explore/search-second (claude/bend-search-second
# e76d07a) in a new folder DIR: the originals with sim.patch and search.patch.
#   sh build.sh DIR [--source]     --source: only write the source
set -e
here=$(cd "$(dirname "$0")" && pwd)
dir=${1:?which folder?}
mkdir "$dir"
dir=$(cd "$dir" && pwd)
cd "$here/../.."
git archive HEAD explore/sim2 | tar x -C "$dir" --strip-components=1
git cat-file -e e76d07a^{commit} 2>/dev/null || git fetch -q origin claude/bend-search-second
git archive e76d07a explore/search-second/Cargo.toml explore/search-second/Cargo.lock explore/search-second/src | tar x -C "$dir" --strip-components=1
(cd "$dir/sim2" && patch -s -p0 < "$here/sim.patch")
(cd "$dir/search-second" && patch -s -p0 < "$here/search.patch")
[ "$2" = --source ] && exit
(cd "$dir/sim2" && cargo build --release)
(cd "$dir/search-second" && cargo build --release)
