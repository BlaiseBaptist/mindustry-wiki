#!/usr/bin/env python3
"""Runs Last.refuted on the views left over by the tap law. usage: cases.py left.txt FIRST STEP COUNT OUT
Line n of the views is taken for n = FIRST, FIRST+STEP, ... Every Gate is tried as overflow and as underflow gate, all alike or mixed."""
import re,sys,os,subprocess,itertools
R=['East','North','West','South']; I={1:'Coal',2:'Sand',4:'Silicon'}
OV={'A':[0,3,5,8],'B':[0,3,5,9],'C':[0,3,6,9]}
def cells(w):
    o={x+i for x in OV[w] for i in (0,1)}; return [(x,y) for x in range(11) if x not in o for y in (0,1)]
def parse(l):
    a,b,c=l.split('|'); w=a.split()[0]
    ks=re.findall(r'(\w+)(?:\(([^)]*)\))?',b); ps=[tuple(map(int,p)) for p in re.findall(r'\((\d+), (\d+), (\d+)\)',c)]
    return w,a.split()[-1],ks,ps
def items(m,yes,no):
    m=int(m)
    return {0:(yes,None),7:(no,None),1:(yes,1),2:(yes,2),4:(yes,4),6:(no,1),5:(no,2),3:(no,4)}[m]
def it(i): return 'None{}' if i is None else 'Some{M.%s{}}'%I[i]
def designs(l):
    w,key,ks,ps=parse(l); C=cells(w); ng=sum(k=='Gate' for k,_ in ks); out=[]
    for gs in itertools.product(['Overflow','Underflow'],repeat=ng):
        gs=iter(gs); ts=['B.Tile{B.Smelter{}, %dn, 0n, Game.East{}, None{}, None{}, []}'%x for x in OV[w]]; pw=[(x,0) for x in OV[w]]; node=None
        for (x,y),(k,a) in zip(C,ks):
            d=0;i=None;to='None{}'
            if k=='Inert':
                if node is None: node=(x,y)
                continue
            if k=='Hub': b='Router'
            elif k=='Cross': b='Junction'
            elif k=='Belt': b='Titanium';d=int(a)
            elif k=='Armored': b='Armored';d=int(a)
            elif k=='Tray': b='Plastanium';d=int(a)
            elif k=='Sort': b,i=items(a,'Sorter','Inverted')
            elif k=='Gate': b=next(gs)
            elif k=='Unl': b='Unloader';i=None if a=='7' else int(a)
            elif k=='End': b='Phase' if a=='true' else 'Bridge'
            elif k=='Link':
                p,t=a.split(', '); b='Phase' if p=='true' else 'Bridge'; to='Some{Game.Link{%dn, %dn}}'%C[int(t)]
            else: raise Exception(k)
            if b=='Phase': pw.append((x,y))
            ts.append('B.Tile{B.%s{}, %dn, %dn, Game.%s{}, %s, %s, []}'%(b,x,y,R[d],it(i),to))
        ts.append('B.Tile{B.Node{}, %dn, %dn, Game.East{}, None{}, None{}, [%s]}'%(*node,', '.join('Game.Link{%dn, %dn}'%p for p in pw)))
        ins=['P.Inlet{%dn, %dn, Game.%s{}, M.%s{}, Rate.Rate{0n, 0n}}'%(*C[j],R[d],I[v]) for j,d,v in ps if v!=4]
        os_=['P.Outlet{%dn, %dn, Game.%s{}}'%(*C[j],R[d]) for j,d,v in ps if v==4]
        out.append('B.Design{B.Layout{11n, 2n, [%s]}, [%s], [%s], [Game.Link{%dn, %dn}]}'%(', '.join(ts),', '.join(ins),', '.join(os_),*node))
    return out
HEAD='''import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Last.bend as Last
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate

def bits(ds: +List<B.Design>) -> +List<Nat>:
  match ds:
    case Nil{}:
      Nil{}
    case Con{+d, r}:
      +a = Last.starved(d)
      +b = Last.leaky_in(List.length(&2, B.Tile, B.tiles_of(d)), d)
      Nat.add(M.ones(a), Nat.add(Nat.mul(2n, M.ones(b)), Nat.add(Nat.mul(4n, M.ones(Bool.not(a || b) && Last.spills_by(4n, d))), Nat.mul(8n, M.ones(B.legal(Last.filled(d), Rate.Request{Rate.Rate{9n, 2n}, Rate.Rate{1n, 1n}, Rate.Rate{1n, 1n}})))))) <> bits(r)

'''
import sys
if __name__=="__main__":
    path,first,step,count,out=sys.argv[1],*map(int,sys.argv[2:5]),sys.argv[5]
    ls=open(path).read().splitlines()[first::step][:count]; ds=[(l,n,d) for l in ls for n,d in enumerate(designs(l))]
    here=os.path.dirname(os.path.abspath(__file__)); f=f'{here}/c_{os.path.basename(out)}.bend'
    open(f,'w').write(HEAD+'def main() -> +List<Nat>:\n  bits([%s])\n'%',\n    '.join(d for _,_,d in ds))
    exe=os.path.abspath(out)+'.exe'
    r=subprocess.run(['bend',f,'-o',exe],capture_output=True,text=True)
    if not os.path.exists(exe): sys.exit((r.stdout+r.stderr)[-3000:])
    r=subprocess.run([exe],capture_output=True,text=True); os.remove(exe); os.remove(f)
    got=re.findall(r'\d+',r.stdout)
    if len(got)!=len(ds): sys.exit('count %d %d '%(len(got),len(ds))+(r.stdout+r.stderr)[-2000:])
    with open(out,'w') as o:
        for g,(l,n,d) in zip(got,ds): o.write(f'{g} {n} {l}\n')
