#!/usr/bin/env python3
"""Ticks until the first fault, for underflow gates. times.py VIEWS SEED OUT : each view once, tiles shuffled."""
import sys,re,random,subprocess,os
from cases import *
path,seed,out=sys.argv[1:4]; g=random.Random(int(seed)); ds=[]
for l in open(path):
    d=designs(l); d=d[-1]  # all gates underflow
    h,m,t=re.match(r'(B\.Design\{B\.Layout\{11n, 2n, \[)(.*)(\]\}, \[.*)$',d).groups()
    i=m.index  # split tiles
    ts=re.findall(r'B\.Tile\{(?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*\}',m); g.shuffle(ts)
    m2,t2=t[2:].split('], [',1)[0],0
    ds.append((l,h+', '.join(ts)+t))
H=HEAD[:HEAD.index('def bits')]+'''def hits(n: Nat, +k: Nat, x: B.Live) -> Nat:
  match n:
    case 0n:
      9999n
    case 1n+m:
      go(m, k, x)

def go(+m: Nat, +k: Nat, +x: B.Live) -> Nat:
  hit(Last.faulted(x), m, k, x)

def hit(b: Bool, +m: Nat, +k: Nat, +x: B.Live) -> Nat:
  match b:
    case True{}:
      k
    case False{}:
      hits(m, 1n+k, B.step(x))
'''
H=H.replace('''def hits(n: Nat, +k: Nat, x: B.Live) -> Nat:
  match n:
    case 0n:
      9999n
    case 1n+m:
      go(m, k, x)

def go(+m: Nat, +k: Nat, +x: B.Live) -> Nat:
  hit(Last.faulted(x), m, k, x)

def hit(b: Bool, +m: Nat, +k: Nat, +x: B.Live) -> Nat:
  match b:
    case True{}:
      k
    case False{}:
      hits(m, 1n+k, B.step(x))
''','''def hits(n: Nat, b: Bool, +k: Nat, +x: B.Live) -> Nat:
  match n b:
    case _ True{}:
      k
    case 0n False{}:
      9999n
    case 1n+m False{}:
      +y = B.step(x)
      hits(m, Last.faulted(y), 1n+k, y)

def when(+d: B.Design, +l: B.Luck) -> Nat:
  hits(1500n, False{}, 0n, B.init(B.Job{Last.filled(d), M.Nominal{}, l}))

def all(ds: +List<B.Design>) -> +List<Nat>:
  match ds:
    case Nil{}:
      Nil{}
    case Con{+d, r}:
      when(d, Last.out_first(d)) <> when(d, B.Luck{Nil{}, Nil{}}) <> when(d, B.Luck{Last.same_rows(12n, 1n), Nil{}}) <> when(d, B.Luck{Last.same_rows(12n, 2n), Nil{}}) <> when(d, B.Luck{Last.same_rows(12n, 3n), Nil{}}) <> all(r)

''')
here=os.path.dirname(os.path.abspath(__file__)); f=f'{here}/t_{os.path.basename(out)}.bend'
open(f,'w').write(H+'def main() -> +List<Nat>:\n  all([%s])\n'%',\n    '.join(d for _,d in ds))
exe=os.path.abspath(out)+'.exe'
r=subprocess.run(['bend',f,'-o',exe],capture_output=True,text=True)
if not os.path.exists(exe): sys.exit((r.stdout+r.stderr)[-3000:])
r=subprocess.run([exe],capture_output=True,text=True); got=re.findall(r'\d+',r.stdout)
with open(out,'w') as o:
    for i,(l,d) in enumerate(ds): o.write(' '.join(got[5*i:5*i+5])+'  '+l)
