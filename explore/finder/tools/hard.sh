#!/bin/bash
# hard.sh OVERDRIVE PRINT...: each print through 48 hard tests of explore/overdrive (lumps with pauses, more than the rate,
# random building and neighbours' order). OVERDRIVE: that folder, built. A line each: the share that passes, or why it can't be run.
o=$1; shift; t=$(mktemp -d)
one() {
  f=$1; n=$(basename "$f" .json)
  case $n in metaglass*) p=metaglass;; pyratite*) p=pyratite;; graphite*) p=graphite;; phase*) p=phase-fabric;; surge*) p=surge-alloy;; *) p=silicon;; esac
  grep -q armored "$f" && { echo "$n not testable: the simulator has no armored conveyor"; return; }
  python3 "$o/plain.py" "$f" $p > "$t/$n" && echo "$n $(timeout 100 "$o/target/release/overdrive" test "$t/$n" 48 24000 each 2>&1 | tail -1 | cut -c1-150)"
}
export -f one; export o t
printf '%s\n' "$@" | xargs -P 4 -I{} bash -c 'one {}' | sort
rm -r "$t"
