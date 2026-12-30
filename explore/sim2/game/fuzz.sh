#!/bin/sh
# Random prints of some crafters against the real game, on 4 processors.
#   sh game/fuzz.sh graphite-press[,kiln...] [COUNT] [FIRST SEED] [more options of sim2 fuzz]
# COUNT prints of each kind: small, wide, and wide with other neighbor orders, counters and clocks. SIM is the program.
set -e
here=$(cd "$(dirname "$0")" && pwd)
of=$1; count=${2:-400}; first=${3:-1}; shift; [ $# -gt 0 ] && shift; [ $# -gt 0 ] && shift
sim=${SIM:-$here/../target/release/sim2}
dir=$(mktemp -d)
part=$((count / 4))
: > "$dir/none"
sh "$here/run.sh" "$dir/none" > /dev/null 2>&1
for k in 0 1 2 3; do
    seed=$((first + k * part))
    {
        $sim fuzz --of "$of" --stocked --seed $seed --count $part "$@"
        $sim fuzz --of "$of" --stocked --seed $seed --count $part --wide "$@"
        $sim fuzz --of "$of" --stocked --seed $seed --count $part --wide --mix "$@"
    } > "$dir/$k.txt" 2> "$dir/$k.err"
    sh "$here/run.sh" "$dir/$k.txt" > "$dir/$k.out" 2>&1 &
done
wait
grep -h "^DIFFER" "$dir"/*.out | head -5 || true
awk -v of="$of" '/^CRAFTS/ { crafts += $2 } /^UNITS/ { units += $2 } /^TOTAL/ { same += $2; bad += $8; ticks += $10; n++ } END { print of ": " same " cases match on every tick, " bad " differ, " ticks " ticks, " crafts " crafts" (units ? ", " units " units" : "") (n < 4 ? ", A PART FAILED" : "") }' "$dir"/*.out "$dir"/*.err
[ -n "$KEEP" ] && echo "$dir" || rm -r "$dir"
