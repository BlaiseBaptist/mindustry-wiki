#!/usr/bin/env python3
"""Cells of a view tick by tick. trace.py VIEWS LINE TICKS"""
import sys,re,subprocess,os
from cases import *
path,line,n=sys.argv[1],int(sys.argv[2]),sys.argv[3]
l=open(path).read().splitlines()[line]; l=re.sub(r'^[\d ]+ (?=[ABC])','',l); d=designs(l)[-1]; print(l); print(re.findall(r'B\.Tile\{B\.(\w+)',d))
H=HEAD[:HEAD.index('def bits')]+'''def show(x: B.Live) -> +List<B.Cell>:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      cells

def bad(x: B.Live) -> Bool:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      fault

def hits(n: Nat, b: Bool, +x: B.Live) -> +List<+List<B.Cell>>:
  match n b:
    case _ True{}:
      Nil{}
    case 0n False{}:
      Nil{}
    case 1n+m False{}:
      +y = B.step(x)
      show(y) <> hits(m, bad(y), y)
'''
here=os.path.dirname(os.path.abspath(__file__)); f=here+'/t_trace.bend'
open(f,'w').write(H+'def main() -> +List<+List<B.Cell>>:\n  hits(%sn, False{}, B.init(B.Job{Last.filled(%s), M.Nominal{}, Last.out_first(%s)}))\n'%(n,d,d))
r=subprocess.run(['bend',f,'-o',here+'/t.exe'],capture_output=True,text=True)
r=subprocess.run([here+'/t.exe'],capture_output=True,text=True)
o=(r.stdout+r.stderr); open('/tmp/claude-0/s/087581583121/scratchpad/trace.out','w').write(o)
# split per tick
s=o.replace('\n',' '); 
sys.setrecursionlimit(100000)
def split(t):
    out=[];dep=0;cur=''
    for c in t:
        if c in '[{(':dep+=1
        if c in ']})':dep-=1
        if c==',' and dep==0: out.append(cur.strip());cur='';continue
        cur+=c
    out.append(cur.strip());return out
s=s.strip(); s=s[1:s.rindex(']')]
for k,t in enumerate(split(s)):
    cs=split(t.strip()[1:-1]); z=[]
    for c in cs:
        c=re.sub(r'(Blocks|Machine|B|M)\.','',c)
        m=re.match(r'Smelt\{(\w+), (\w+), (\w+), (\w+)',c)
        if m: z.append('S(%s,%s,%s)'%m.groups()[:3]); continue
        m=re.match(r'Stock\{(\w+), (\w+), (\w+), (\w)\w*\{\}, (\w+), (.*), (\w+), (\w+)\{\}\}',c)
        if m: z.append('P(s%s c%s m%s %s t%s)'%m.groups()[:5]); continue
        if c.startswith('Still'): z.append('.');continue
        z.append(c[:46])
    print(k+1,' '.join(z))
