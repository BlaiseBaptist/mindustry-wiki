# bis.sh FILE(in /opt/dev/model): check prefixes in parallel, 4 at a time, 25 s each
export PATH=/opt/tools/bend/bin:/opt/tools/lean-4.34.0-linux/bin:$PATH
cd /opt/dev; F=$1
python3 - $F <<'P'
import re,sys
t=open('model/%s.bend'%sys.argv[1]).read()
idx=[m.start() for m in re.finditer(r'(?m)^(def|type) ',t)]
names=[re.match(r'(?:def|type) ([\w.]+)',t[i:])[1] for i in idx]
n=len(idx)
cuts=sorted({n*k//8 for k in range(1,9)})
for c in cuts:
    end=idx[c] if c<n else len(t)
    open('model/Bis%d.bend'%c,'w').write(t[:end])
    print(c,names[c-1])
P
ls model/Bis*.bend | xargs -P 3 -I{} sh -c 's=$(date +%s); r=$(timeout 25 bend {} --check-only 2>&1 | head -1); echo "{} $r $(( $(date +%s)-s ))s"' | sort -V
rm -f model/Bis*.bend
