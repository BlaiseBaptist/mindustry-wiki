#!/usr/bin/env python3
"""Writes the Bend proof that a design of leak.txt fails, for one design of each leaking skeleton and five dry ones.

usage: BEND=.../bend designs.py leak.txt [NAME...]   writes designs/NAME.bend; no names: all 28

Each run is cut into pieces of 8 ticks between states written out in full, which `bend` prints: the
kernel can't carry a whole run in one step. The supply is full, and every block between the smelters serves the
outside first; `fault_tick` is the first tick with a fault then.
"""
import os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from patterns import load

MOV={'5':[(2,0),(8,0),(2,1),(5,1),(8,1)],'7':[(2,0),(8,0),(2,1),(7,1),(8,1)]}
OV={'5':[0,3,6,9],'7':[0,3,5,9]}
R=['East','North','West','South']; I=['Sand','Coal','Silicon']
def tiles(n,ks,rot):
    out=[f'B.Tile{{B.Smelter{{}}, {x}n, 0n, Game.East{{}}, None{{}}, None{{}}, []}}' for x in OV[n]]
    pw=[(x,0) for x in OV[n]]
    r=rot
    for i,k in enumerate(ks):
        x,y=MOV[n][i]; item='None{}'; to='None{}'; d=0
        a=re.findall(r'[\w]+',k)
        if a[0]=='Span':
            b='Phase' if a[1]=='true' else 'Bridge'
            if a[2]!='99': tx,ty=MOV[n][int(a[2])]; to=f'Some{{Game.Link{{{tx}n, {ty}n}}}}'
            if b=='Phase': pw.append((x,y))
        elif a[0]=='Belt': b=a[1]; d=int(a[2])
        elif a[0]=='Unl': b='Unloader'; item='None{}' if a[1]=='3' else 'Some{M.%s{}}'%I[int(a[1])]
        elif a[0]=='Sorter': b='Inverted' if a[2]=='true' else 'Sorter'; item='None{}' if a[1]=='3' else 'Some{M.%s{}}'%I[int(a[1])]; d=r%4; r//=4
        elif a[0]=='Gate': b='Underflow' if a[1]=='true' else 'Overflow'; d=r%4; r//=4
        else: b=a[0]
        out.append(f'B.Tile{{B.{b}{{}}, {x}n, {y}n, Game.{R[d]}{{}}, {item}, {to}, []}}')
    nx=int(n); out.append(f'B.Tile{{B.Node{{}}, {nx}n, 0n, Game.East{{}}, None{{}}, None{{}}, [%s]}}'%', '.join(f'Game.Link{{{x}n, {y}n}}' for x,y in pw))
    return out
def ports(n,ex):
    ins=[];outs=[]
    for a,d,u in ex:
        x,y=MOV[n][a]
        if u=='Exit': outs.append(f'P.Outlet{{{x}n, {y}n, Game.{R[d]}{{}}}}')
        else: ins.append((int(u[3]),f'{x}n, {y}n, Game.{R[d]}{{}}, M.{I[int(u[3])]}{{}}'))
    return [t for _,t in sorted(ins)],outs

def design(ks,ex,rot,n,name):
    t=tiles(n,ks,rot); i,o=ports(n,ex)
    return f'''def {name}(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{{B.Layout{{11n, 2n, [
      {(','+chr(10)+'      ').join(t)}]}},
    [P.Inlet{{{i[0]}, a}}, P.Inlet{{{i[1]}, b}}], [{', '.join(o)}], [Game.Link{{{n}n, 0n}}]}}
'''
head='''import Base
import ../../../model/Blocks.bend as B
import ../../../model/Game.bend as Game
import ../../../model/Machine.bend as M
import ../../../model/Ports.bend as P
import ../../../model/Rate.bend as R
'''
luck='''def sink_first() -> B.Luck:
  B.Luck{[B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}], []}

'''
H = head + '''import ../../../model/Cycle.bend as C
import ../../../model/Handover.bend as H
import ../../../model/Law.bend as L
import ../../../model/Strips.bend as S

''' + luck

def picked():
    best = {}
    for n,rot,ks,ex,dry,w in load():
        if dry: continue
        sk=(n,)+tuple(re.sub(r'Span\(\w+, (\d+)\)',lambda m:'E' if m[1]=='99' else 'S>'+m[1],k) if k.startswith('Span') else ('U' if k.startswith('Unl') else 'P') for k in ks)
        c=(w,rot,len(ex),str(ks))
        if sk not in best or c<best[sk][0]: best[sk]=(c,ks,ex,rot,n)
    return sorted(best.items(), key=lambda x: x[1][0])

STEP=8
jobs=[(f'leak_{i}',ks,ex,rot,n,1) for i,(sk,(c,ks,ex,rot,n)) in enumerate(picked())]
seen=set()
for n,rot,ks,ex,d,w in load():
    if d:
        key=(n,sum('Plast' in k for k in ks))
        if key not in seen: seen.add(key); jobs.append((f'dry_{len(seen)-1}',ks,ex,rot,n,0))
def split(s):
    out=[];d=0;b=0
    for i,c in enumerate(s):
        if c in '{[(': d+=1
        elif c in '}])': d-=1
        elif c==',' and d==0: out.append(s[b:i].strip()); b=i+1
    return out+[s[b:].strip()]
def clean(s):
    for a in ('Blocks','Machine','Game','Rate','Ports','Handover'): s=s.replace(f'../../../model/{a}.',{'Blocks':'B.','Machine':'M.','Game':'Game.','Rate':'R.','Ports':'P.','Handover':'H.'}[a])
    return s
def facts(group):
    body='''type Box is Data:
  Box{s: B.Site, d: B.Design, xs: +List<B.Live>, ms: +List<H.Mark>}

def r() -> R.Rate:
  R.Rate{0n, 0n}

def first(+d: B.Design) -> B.Live:
  B.init(B.Job{S.filled(d), M.Nominal{}, sink_first()})

def list(n: Nat, +x: B.Live) -> +List<B.Live>:
  match n:
    case 0n:
      [x]
    case 1n+p:
      x <> list(p, C.run(~B.Live, ~B.step, %dn, x))

'''%STEP
    for g in group: body+=design(g[1],g[2],g[3],g[4],g[0])+'\n'
    body+='def main() -> +List<Box>:\n  ['+',\n    '.join(f'Box{{B.site(S.filled({g[0]}(r(), r()))), S.filled({g[0]}(r(), r())), list({(g[5]-1)//STEP if g[5] else 0}n, first({g[0]}(r(), r()))), {"[]" if g[5] else f"H.marks(first({g[0]}(r(), r())))"}}}' for g in group)+']\n'
    t=printed(f'f_{group[0][0]}',body)
    t=clean(t.strip().split('\n')[0])
    if not t.startswith('['): print(t[:2000]); raise SystemExit(1)
    return [split(x[x.index('{')+1:-1]) for x in split(t[1:-1])]
def printed(name,body):
    f=f'{HERE}/designs/{name}.bend'
    open(f,'w').write(H+body)
    r=subprocess.run([os.environ['BEND'],f],capture_output=True,text=True); os.remove(f)
    return r.stdout+r.stderr
def ticks(t,k):
    last=(k-1)//STEP*STEP
    return f'{k-t}n' if t>=last else f'Nat.add({STEP}n, {ticks(t+STEP,k)})'
def text(g,f):
    name,ks,ex,rot,n,k=g; site,full,xs,ms=f; xs=split(xs[1:-1])
    pl,s0=split(xs[0][xs[0].index('{')+1:-1])
    st=[split(x[x.index('{')+1:-1])[1] for x in xs]
    o=design(ks,ex,rot,n,name)
    o+=f'\ndef {name}_full() -> B.Design:\n  {full}\n\ndef {name}_site() -> B.Site:\n  {site}\n\ndef {name}_plant() -> B.Plant:\n  {pl}\n'
    for i,s in enumerate(st): o+=f'\ndef {name}_at{i*STEP}() -> B.State:\n  {s}\n'
    o+=f'''
def {name}_filled(+a: R.Rate, +b: R.Rate) -> {{S.filled({name}(a, b)) == {name}_full() : B.Design}}:
  {{==}}

def {name}_sited() -> {{B.site({name}_full()) == {name}_site() : B.Site}}:
  {{==}}

def {name}_placed() -> M.Yes(B.all_modelled(B.tiles_of({name}_full())) && B.apart(B.places_of({name}_site()))):
  {{==}}

def {name}_docks() -> {{B.dock_short({name}_site(), sink_first()) == False{{}} : Bool}}:
  {{==}}

def {name}_parts() -> {{B.plant_of({name}_site(), M.Nominal{{}}, sink_first()) == {name}_plant() : B.Plant}}:
  {{==}}

def {name}_state() -> {{B.start({name}_site(), sink_first(), False{{}}) == {name}_at0() : B.State}}:
  {{==}}

def {name}_begun() -> {{B.init(B.Job{{{name}_full(), M.Nominal{{}}, sink_first()}}) == B.Live{{{name}_plant(), {name}_at0()}} : B.Live}}:
  S.begun({name}_full(), sink_first(), {name}_site(), {name}_plant(), {name}_at0(), {name}_sited(), {name}_placed(), {name}_docks(), {name}_parts(), {name}_state())
'''
    if k:
        last=(len(st)-1)*STEP; rest=k-last
        o+=f'\ndef {name}_end{last}() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, {rest}n, B.Live{{{name}_plant(), {name}_at{last}()}}))):\n  {{==}}\n'
        for i in range(len(st)-2,-1,-1):
            t=i*STEP
            o+=f'''
def {name}_from{t}() -> {{C.run(~B.Live, ~B.step, {STEP}n, B.Live{{{name}_plant(), {name}_at{t}()}}) == B.Live{{{name}_plant(), {name}_at{t+STEP}()}} : B.Live}}:
  {{==}}

def {name}_end{t}() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, {ticks(t,k)}, B.Live{{{name}_plant(), {name}_at{t}()}}))):
  S.onward({STEP}n, {ticks(t+STEP,k)}, B.Live{{{name}_plant(), {name}_at{t}()}}, B.Live{{{name}_plant(), {name}_at{t+STEP}()}}, {name}_from{t}(), {name}_end{t+STEP}())
'''
        o+=f'''
def {name}_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +want: H.Wanted(q), w: L.works(q, {name}(a, b), n)) -> Empty:
  S.leak_fails(q, {name}(a, b), n, want, sink_first(), {ticks(0,k)}, S.leaks_from({name}(a, b), sink_first(), {ticks(0,k)}, {name}_full(), B.Live{{{name}_plant(), {name}_at0()}}, {name}_filled(a, b), {name}_begun(), {name}_end0()), w)
'''
    else:
        o+=f'''
def {name}_marks() -> +List<H.Mark>:
  {ms}

def {name}_closed() -> M.Yes(H.certifies(B.Live{{{name}_plant(), {name}_at0()}}, {name}_marks())):
  {{==}}

def {name}_few() -> M.Yes(Nat.is_le(H.makers_in(B.Live{{{name}_plant(), {name}_at0()}}, {name}_marks()), 3n)):
  {{==}}

def {name}_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, {name}(a, b), n)) -> Empty:
  S.cut_off(q, {name}(a, b), n, four, sink_first(), {name}_full(), B.Live{{{name}_plant(), {name}_at0()}}, {name}_marks(), {name}_filled(a, b), {name}_begun(), {name}_closed(), {name}_few(), w)
'''
    return o

def fault_tick(g):
    t=printed(f'k_{g[0]}',design(*g[1:5],g[0])+f'''
def stop(b: Bool, k: Nat, more: Unit -> Nat) -> Nat:
  match b:
    case True{{}}:
      k
    case False{{}}:
      more(Unit{{}})

def first(f: Nat, +k: Nat, +x: B.Live) -> Nat:
  match f:
    case 0n:
      0n
    case 1n+g:
      stop(S.faulted(x), k, u => first(g, 1n+k, B.step(x)))

def main() -> Nat:
  first(500n, 0n, B.init(B.Job{{S.filled({g[0]}(R.Rate{{0n, 0n}}, R.Rate{{0n, 0n}})), M.Nominal{{}}, sink_first()}}))
''')
    return int(t.strip().split('n')[0])

def write(g):
    if g[5]:
        g=g[:5]+(fault_tick(g),)
        print(g[0], 'faults at tick', g[5], g[1], g[2], flush=True)
        if not g[5]: raise SystemExit(g[0]+' has no fault in 500 ticks')
    open(f'{HERE}/designs/{g[0]}.bend','w').write(H+text(g,facts([g])[0]).rstrip()+'\n')

if __name__ == '__main__':
    with ThreadPoolExecutor(4) as e: list(e.map(write,[g for g in jobs if not sys.argv[2:] or g[0] in sys.argv[2:]]))
