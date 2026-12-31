# fault ticks: several orders for each view. times.py FIRST STEP OUT [variant]
import sys; sys.path.insert(0,'/opt/gate/run')
from trace import *
first,step,out=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3]; N=int(sys.argv[4]) if len(sys.argv)>4 else 4
ls=[l for l in open('/opt/gate/run/gates.txt').read().split('\n') if l][first::step]
g=random.Random(first+1); ds=[]
for l in ls:
    for k in range(N):
        d,ts=shuffled(l,g.randrange(1,10**6)); ds.append(d)
s='''import Base
import ../model/Blocks.bend as B
import ../model/Game.bend as Game
import ../model/Last.bend as Last
import ../model/Machine.bend as M
import ../model/Ports.bend as P
import ../model/Rate.bend as Rate
def hits(n: Nat, b: Bool, +k: Nat, +x: B.Live) -> Nat:
  match n b:
    case _ True{}:
      k
    case 0n False{}:
      9999n
    case 1n+m False{}:
      +y = B.step(x)
      hits(m, Last.faulted(y), 1n+k, y)
def all(ds: +List<B.Design>) -> +List<Nat>:
  match ds:
    case Nil{}:
      Nil{}
    case Con{+d, r}:
      hits(3000n, False{}, 0n, B.init(B.Job{Last.filled(d), M.Nominal{}, B.Luck{Nil{}, Nil{}}})) <> all(r)
def main() -> +List<Nat>:
  all([%s])
'''%',\n '.join(ds)
f='/opt/gate/run/h%d.bend'%first; open(f,'w').write(s); e=f[:-5]+'.exe'
r=subprocess.run([BEND,f,'-o',e],capture_output=True,text=True)
if not os.path.exists(e): print(r.stdout[-800:],r.stderr[-800:]); sys.exit(1)
v=re.findall(r'(\d+)n',subprocess.run([e],capture_output=True,text=True).stdout); os.remove(e); os.remove(f)
with open(out,'w') as o:
    for i,l in enumerate(ls): o.write(' '.join(v[N*i:N*i+N])+' | '+l+'\n')
