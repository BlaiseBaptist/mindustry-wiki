#!/bin/bash
# Every outlet of class 1*: the search over all states (capacity) and long random runs with full stores (busy). Writes outlets.txt.
cd "$(dirname "$0")"; b=$(mktemp -d); for f in capacity busy; do g++ -O2 -march=native -std=c++20 -o $b/$f $f.cpp || exit 1; done; export b BUSY=1
{ echo "# capacity SPEED T COUNT FULL PAY WAYS SHORT ASK: all states, after any pauses; then nobody lacks supply"
printf '%s\n' "- plain 30 1 2 30 b,b 1" "- plain 30 1 2 30 s,s 1" "- plain 30 1 2 30 b,s 1" "- plain 30 1 2 30 bs,b 1" "- plain 30 2 4 15 b 1" "0 plain 90 8 30 40 b 1 3" "1 plain 90 8 30 40 b 1 3" "0 plain 90 8 30 53 b 1 4" | xargs -P 2 -I{} bash -c 'set -- {}; o=$1; shift; [ $o = - ] || export ORDER=$o; r=$(timeout 1500 $b/capacity $* 2>/dev/null | head -1); echo "$* ${ORDER:+order $o}: ${r:-no answer in 25 minutes}"'
echo "# busy SPEED T COUNT FULL WAYS RATE RUNS TICKS: random pauses, then a long time of plenty; stores of full size, the game's floats"
printf '%s\n' "plain 30 1 10 b,b 4" "plain 30 1 10 s,s 4" "plain 30 1 10 b,s 4" "plain 30 1 10 bs,b 4" "plain 30 1 10 b,s 4.05" "plain 30 2 20 b 4" "plain 90 8 30 b 4.5" "plain 90 8 30 b 4.6" "titanium 90 8 30 b,s 10.6666667" "titanium 90 8 30 b,s 10.8" | xargs -P 2 -I{} sh -c 'echo "{}: $($b/busy {} 4000 60000)"'; } > outlets.txt; rm -r "$b"
