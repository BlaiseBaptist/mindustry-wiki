#!/bin/bash
# long.sh PRINT.json...: 300 random neighbour orders with Float timing, 600 s each, tiles placed, reversed and shuffled; the rate is taken over the
# last 300 s. For prints of ten machines and more: they get exactly the scrap they need, so it takes minutes until every machine has some in
# stock, and the 120 s of ../test.sh are too short for them. "paused" counts every pause after the first 100 s, so also those of the start.
cd "$(dirname "$0")/../../.." || exit 1
for f in "$@"; do for t in placed reversed 7; do
  echo "$(basename "$f" .json), tiles $t: $(explore/sim2/target/release/sim2 orders --timing float --tiles $t --count 300 --limit 300 --seconds 600 "$f" | tail -n +2 | tr -s '\n ' ' ')"
done; done
