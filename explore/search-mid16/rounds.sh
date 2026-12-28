#!/bin/sh
# rounds.sh LIST SECONDS SLOWER ROUNDS: every box of LIST ("W H K WANT" a line, WANT 0 for full speed) in turn, one
# thread each on all cores. LIST is read again every round.
cd "$(dirname "$0")"; mkdir -p logs
for r in $(seq 1 "$4"); do
  xargs -P "$(nproc)" -L 1 sh -c 'WANT=$3 nice -n 5 ./target/release/mid16 search $0 $1 $2 '"$2"' '"$(date +%s | tail -c 7)"' '"$3"' 1 $(ls seeds/*.json prints/*.json 2>/dev/null) >> logs/k$2-$0x$1-w$3.log 2>&1' < "$1"
done
