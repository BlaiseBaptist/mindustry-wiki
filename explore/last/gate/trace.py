import sys,re,random,subprocess,os
sys.path.insert(0,'/opt/gate/run')
from rcases import *
BEND='/opt/tools/bend/bin/bend'
def tiles(d):
    h,m,t=re.match(r'(B\.Design\{B\.Layout\{11n, 2n, \[)(.*?)(\]\}, \[.*)$',d).groups()
    return h,re.findall(r'B\.Tile\{(?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*\}',m),t
def shuffled(l,seed):
    d=designs(l)[-1]; h,ts,t=tiles(d)
    if seed: random.Random(seed).shuffle(ts)
    return h+', '.join(ts)+t,ts
def trace(l,seed,n):
    d,ts=shuffled(l,seed)
    s='''import Base
import ../model/Blocks.bend as B
import ../model/Cycle.bend as C
import ../model/Game.bend as Game
import ../model/Last.bend as Last
import ../model/Machine.bend as M
import ../model/Ports.bend as P
import ../model/Rate.bend as Rate
def go(n: Nat, +x: B.Live) -> +List<B.State>:
  match n x:
    case 0n _:
      Nil{}
    case 1n+m B.Live{+p, +s}:
      +y = B.step(B.Live{p, s})
      s <> go(m, y)
type Box is Data:
  Box{s: B.Site, p: B.Live, xs: +List<B.State>}
def main() -> Box:
  +x = B.init(B.Job{Last.filled(%s), M.Nominal{}, B.Luck{Nil{}, Nil{}}})
  Box{B.site(Last.filled(%s)), x, go(%dn, x)}
'''%(d,d,n)
    f='/opt/gate/run/t%d.bend'%os.getpid(); open(f,'w').write(s); e=f[:-5]+'.exe'
    r=subprocess.run([BEND,f,'-o',e],capture_output=True,text=True)
    if not os.path.exists(e): print(r.stdout[-800:],r.stderr[-800:]); sys.exit(1)
    o=subprocess.run([e],capture_output=True,text=True).stdout; os.remove(e); os.remove(f)
    return o
if __name__=='__main__':
    ls=open('/opt/gate/run/gates.txt').read().split('\n'); k=int(sys.argv[1]); o=trace(ls[k],int(sys.argv[2]),int(sys.argv[3])); open(sys.argv[4],'w').write(ls[k]+'\n'+o)
