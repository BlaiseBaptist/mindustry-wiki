# Run the kernel check of each file, one at a time (two at once run out of 16 GB). DIR: a copy of model/ and tests/model/; bend on PATH.
cd "$DIR"
for f in model/LargeRoom model/LargeFloor model/RuleCertain45 model/LargeBest model/LargeBest45 tests/model/largenode; do
 s=$(date +%s); o=out.$(basename $f); bend $f.bend --verdict > $o 2>&1 & p=$!; m=0
 while kill -0 $p 2>/dev/null; do r=$(awk '/^anon /{print int($2/1048576)}' /sys/fs/cgroup/memory.stat 2>/dev/null); [ "${r:-0}" -gt $m ] && m=$r; sleep 2; done
 echo "$f $(($(date +%s)-s))s peak(all)=${m}MB $(tail -1 $o | cut -c1-200)" >> done.txt; pkill -P 1 bendtt; done
