# go NAME: quick check, short output
D=/tmp/claude-0/s/022086466667/scratchpad; f=$1; rm -f $D/w/$f.out; (nohup bash $D/chk.sh $f >/dev/null 2>&1 &)
for i in $(seq 55); do [ -f $D/w/$f.out ] && break; sleep 1; done
[ -f $D/w/$f.out ] || echo "still running"
grep -v "^- .*:" $D/w/$f.out | cut -c1-420; grep "expected\|observed\|message" $D/w/$f.out | cut -c1-700
