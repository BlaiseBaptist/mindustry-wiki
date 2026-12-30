#!/usr/bin/env python3
"""silicon.py: writes model/FiveSilicon.bend. lia.py is explore/four/gen/lia.py of claude/bend2-four 9893016, unchanged (needs scipy)."""
import sys; sys.path.insert(0,'explore/three/gen')
from lia import *
import lia
raw=lambda s: OUT.append(s.strip('\n')+'\n\n')
raw('''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The silicon of five smelters, on numbers only: what every update of a tick
# keeps, and that no smelter ever holds ten. Written by
# explore/three/gen/silicon.py; Half is as in FourSums.bend of claude/bend2-four.
#
# Smelters offer every fifth tick. fire: this is such a tick, phi: ticks to the
# next. shut: for how many of its visits a belt takes no more. u: how often 5
# ticks more that is than phi. tl: 1 if the belt is still to be visited in
# this tick. v, w: 1 if a smelter was. l, k: the steps left of their crafts.
# m, n: the silicon they hold.
#
# An item shuts a plain belt for 12 visits to what comes from behind: 15 ticks
# with the wait for the next offer. Two smelters make 2 in 40 ticks.
#   Half: L and H behind the belt over i. 6 takes some of H's.
#   Share: A (m) and the unloader 6, which brings what H (n) holds. R holds none.
#   Edge: E (m) beside the belt c, which R (k) shuts for up to 25 ticks when it ends a craft.
''')
raw(NOTDEF)
le=lambda a,b: f'T.Le({a}, {b})'
def add(*x):
    return x[0] if len(x)==1 else f'Nat.add({x[0]}, {add(*x[1:])})'
def mul(k,x): return f'Nat.mul({k}n, {x})'
both=lambda *x: x[0] if len(x)==1 else f'M.Both({x[0]}, {both(*x[1:])})'
N0='{%s == %s : Nat}'
def inv(name,cn,cu,c,pl,visits,doc,second_out):
    """cn*items + cu*(5u+phi) <= c + pl. On an offering tick with an open belt: one cu more, and what was visited holds none."""
    t='Nat.add(Nat.mul(5n, u), phi)'
    items=mul(cn,'Nat.add(m, n)') if name!='Edge' else mul(cn,'m')
    out=[le(add('m',mul(10,'v')),'10n')]+([le(add('n',mul(10,'w')),'10n')] if second_out else [])
    data(name,'fire: Bool; phi u m n l k v w shut tl: Nat' if name!='Edge' else 'fire: Bool; phi u m l k v w shut tl: Nat',
     both(le('shut','Nat.add(Nat.mul(5n, u), Nat.add(phi, tl))'),
      f'St.OneOf({le(add(items,mul(cu,t)),add(str(c)+"n",pl))}, '+both('{fire == True{} : Bool}',N0%('shut','0n'),N0%('u','0n'),N0%('phi','4n'),le(items,add(str(c+cu)+"n",pl)),*out)+')'),doc)
S='Nat.add(Nat.add(l, k), Nat.add(v, w))'
MAC['Fired']=(['fire','m','n','shut'],'St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, shut))))')
raw('''# What a smelter offers goes out, when it has some, unless the belt is shut. g: how many went.
def Fired(+fire: Bool, +m: Nat, +g: Nat, +shut: Nat) -> Data:
  '''+MAC['Fired'][1].replace('T.Le(1n, n)','T.Le(1n, g)').replace('(1n, shut)','(1n, shut)'))
craft=lambda m,m1,g,l,l1: le(add(mul(40,f'Nat.add({m1}, {g})'),l),add(mul(40,m),f'1n+{l1}'))
def nights(name,args,most,extra=()):
    A=lambda fire,phi,u,v,tl: f'{name}({fire}, {phi}, {u}, {args}, {v}, {v}, shut, {tl})'
    V='fire: Bool; phi u '+args.replace(',','')+' shut: Nat'
    lemma(name.lower()+'_night',V,[('h',A('fire','1n+phi','u','1n','0n'))]+list(extra),A('False{}','phi','u','0n','1n'),doc='The next tick, not an offering one.')
    lemma(name.lower()+'_offer_more',V,[('h',A('fire','0n','1n+u','1n','0n'))]+list(extra),A('True{}','4n','u','0n','1n'),doc='The next tick is an offering one.')
    lemma(name.lower()+'_offer',V,[('h',A('fire','0n','0n','1n','0n')),A2]+list(extra),A('True{}','4n','0n','0n','1n'))
def belt(name,args):
    V='fire: Bool; phi u '+args.replace(',','')+' v w shut tl shut1 tl1: Nat'
    lemma(name.lower()+'_belt',V,[('h',f'{name}(fire, phi, u, {args}, v, w, shut, tl)'),('r','St.OneOf(T.Le(1n+shut1, shut), {shut1 == 0n : Nat})'),('c','T.Le(tl, 1n+tl1)')],f'{name}(fire, phi, u, {args}, v, w, shut1, tl1)',doc='The belt is visited.')
B2=('b','M.Both(T.Le(v, 1n), T.Le(w, 1n))'); A2=('a','M.Both(T.Le(l, 39n), T.Le(k, 39n))')
gz=('z','St.OneOf({g == 0n : Nat}, T.Le(1n, g))')
# ---- Half
inv('Half',40,2,6,S,2,'L (m) and H (n) and the belt over i.',True)
V='fire: Bool; phi u m n l k w shut tl m1 g l1 shut1: Nat'
hy=[('e',craft('m','m1','g','l','l1')),('r',le('shut1','Nat.add(Nat.mul(15n, g), shut)')),('f','Fired(fire, m1, g, shut)'),gz]
lemma('half_first',V,[('h','Half(fire, phi, u, m, n, l, k, 0n, w, shut, tl)')]+hy,'Half(fire, phi, Nat.add(Nat.mul(3n, g), u), m1, n, l1, k, 1n, w, shut1, tl)',doc='L is visited: g go out.')
lemma('half_second',V,[('h','Half(fire, phi, u, n, m, k, l, w, 0n, shut, tl)')]+hy,'Half(fire, phi, Nat.add(Nat.mul(3n, g), u), n, m1, k, l1, w, 1n, shut1, tl)',doc='H is visited.')
lemma('half_six','fire: Bool; phi u m n l k v w shut tl: Nat',[('h','Half(fire, phi, u, m, 1n+n, l, k, v, w, shut, tl)')],'Half(fire, phi, u, m, n, l, k, v, w, shut, tl)',doc='The unloader 6 takes one from H.')
belt('Half','m, n, l, k'); nights('Half','m, n, l, k',9)
HV='fire: Bool; phi u m n l k v w shut tl: Nat'
lemma('half_most',HV,[('h','Half(fire, phi, u, m, n, l, k, v, w, shut, tl)'),A2,B2],'M.Both(T.Le(m, 2n), T.Le(n, 2n))',doc='Neither ever holds more than two.')
lemma('half_rest',HV,[('h','Half(fire, phi, u, m, n, l, k, v, w, shut, tl)'),A2,B2],'T.Le(Nat.mul(40n, n), Nat.add(49n, k))',doc='What H holds, by the steps left of its craft.')
# ---- Share
inv('Share',40,2,56,S,2,'A (m) and the belt under j, where 6 brings what H (n) holds.',False)
lemma('share_first',V,[('h','Share(fire, phi, u, m, n, l, k, 0n, w, shut, tl)')]+hy,'Share(fire, phi, Nat.add(Nat.mul(3n, g), u), m1, n, l1, k, 1n, w, shut1, tl)',doc='A is visited.')
lemma('share_second','fire: Bool; phi u m n l k v shut tl n1 g k1: Nat',[('h','Share(fire, phi, u, m, n, l, k, v, 0n, shut, tl)'),('e',craft('n','n1','g','k','k1'))],'Share(fire, phi, u, m, n1, l, k1, v, 1n, shut, tl)',doc='H is visited: what it hands out goes to the other belt.')
lemma('share_six',HV+'; shut1: Nat',[('h','Share(fire, phi, u, m, 1n+n, l, k, v, w, shut, tl)'),('r',le('shut1','15n+shut'))],'Share(fire, phi, 3n+u, m, n, l, k, v, w, shut1, tl)',doc='The unloader 6 moves one from H to the belt.')
belt('Share','m, n, l, k'); nights('Share','m, n, l, k',9,[('n0','T.Le(Nat.mul(40n, n), Nat.add(49n, k))')])
lemma('share_most',HV,[('h','Share(fire, phi, u, m, n, l, k, v, w, shut, tl)'),A2,B2],'T.Le(m, 3n)',doc='A never holds more than three.')
# ---- Edge
E='Nat.add(Nat.mul(3n, Nat.add(l, v)), Nat.mul(5n, Nat.add(k, w)))'
inv('Edge',120,8,24,E,2,'E (m) beside the belt c. shut is for what comes from the side.',False)
raw('# With an item out on an offering tick, 2 more offers later the belt is open again to E, or 4 after one of R.')
EA='T.Le(Nat.add(Nat.mul(120n, m), Nat.mul(8n, Nat.add(Nat.mul(5n, u), phi))), Nat.add(24n, '+E+'))'
EB=both('{fire == True{} : Bool}',N0%('shut','0n'),N0%('u','0n'),N0%('phi','4n'),le('Nat.mul(120n, m)','Nat.add(32n, '+E+')'),le(add('m',mul(10,'v')),'10n'))
data('EdgeA','phi u m l k v w: Nat',EA,'The two ways of Edge.')
data('EdgeB','fire: Bool; phi u m l k v w shut: Nat',EB)
bnd=('p',le('shut','Nat.add(Nat.mul(5n, u), Nat.add(phi, tl))'))
ONE='St.OneOf(M.Both({g == 0n : Nat}, T.Le(shut1, shut)), St.OneOf(M.Both({g == 1n : Nat}, T.Le(shut1, 24n)), M.Both({g == 1n : Nat}, T.Le(shut1, 12n+shut))))'
def edge(nm,V,g1,g2,e,f,r,doc,parts):
    """parts: (suffix, what g is, u in the first way, u in the second)."""
    vA=g1.replace('Edge(fire, phi, u, m, l, k, ','EdgeA(phi, u, m, l, k, ').replace(', shut, tl)',')')
    vB=g1.replace('Edge(','EdgeB(').replace(', shut, tl)',', shut)')
    vs=[(x,t.strip()) for q in V.split(';') for ns,t in [q.split(':')] for x in ns.split()]
    hs=[('h',g1),e]+f+[r]; P=bnd[1]; B=f'St.OneOf({vA}, {vB})'
    sub=lambda t,w: __import__('re').sub(r'\bg\b',w,t.replace('PRED','g' if w=='1n+g' else 'g') if w!='1n+g' else t).replace('PRED','g')
    for suf,w,ua,ub in parts:
        vars_=[(x,t) for x,t in vs if x!='g' or 'g' in w]
        VV='; '.join(f'{x}: {t}' for x,t in vars_)
        hh=[(n,sub(t,w)) for n,t in [e]+f+[r]]
        lemma(nm+suf+'_a',VV,[bnd,('h',vA)]+hh,sub(g2(ua),w)); lemma(nm+suf+'_b',VV,[bnd,('h',vB)]+hh,sub(g2(ub),w))
        call=', '.join(x for x,_ in vars_); ex=''.join(f'+{x}: {t}, ' for x,t in vars_); res=sub('Sigma<&2, &2, Nat, +q => '+g2('q')+'>',w); tl_=', '.join(x for x,_ in hs[1:])
        raw(f"""def {nm}{suf}_go({ex}+p: {P}, o: {B}, {', '.join(f'+{x}: {t}' for x,t in hh)}) ->
    {res}:
  match o:
    case Inl{{+a}}:
      ({sub(ua,w)}, {nm}{suf}_a({call}, p, a, {tl_}))
    case Inr{{+b}}:
      ({sub(ub,w)}, {nm}{suf}_b({call}, p, b, {tl_}))""")
    ex=''.join(f'g: {t}, ' if x=='g' and len(parts)>1 else f'+{x}: {t}, ' for x,t in vs); res='Sigma<&2, &2, Nat, +q => '+g2('q')+'>'; tl_=', '.join(x for x,_ in hs[1:])
    call=lambda skip: ', '.join(x for x,_ in vs if not(skip and x=='g'))
    fs=f'M.fst({P}, {B}, h), M.snd({P}, {B}, h), {tl_}'
    raw(f"""# {doc}
def {nm}({ex}{', '.join(f'+{x}: {t}' for x,t in hs)}) ->
    {res}:
"""+(f"  {nm}_go({call(0)}, {fs})" if len(parts)==1 else f"  match g:\n    case 0n:\n      {nm}_none_go({call(1)}, {fs})\n    case 1n++g:\n      {nm}_some_go({call(0)}, {fs})"))
edge('edge_first','fire: Bool; phi u m l k w shut tl m1 g l1 shut1: Nat','Edge(fire, phi, u, m, l, k, 0n, w, shut, tl)',lambda q:f'Edge(fire, phi, {q}, m1, l1, k, 1n, w, shut1, tl)',('e',craft('m','m1','g','l','l1')),[('f','Fired(fire, m1, g, shut)')],('r',le('shut1','Nat.add(Nat.mul(12n, g), shut)')),'E is visited: g go out.',
  [('_none','0n','u','0n'),('_some','1n+g','Nat.add(Nat.mul(3n, g), u)','2n+Nat.mul(3n, PRED)')])
edge('edge_second','fire: Bool; phi u m l k v shut tl g k1 shut1: Nat','Edge(fire, phi, u, m, l, k, v, 0n, shut, tl)',lambda q:f'Edge(fire, phi, {q}, m, l, k1, v, 1n, shut1, tl)',('e',le(add(mul(40,'g'),'k'),'1n+k1')),[],('r',ONE),'R is visited, and hands on what it makes.',[('','g','Nat.add(Nat.mul(5n, g), u)','Nat.mul(4n, g)')])
belt('Edge','m, l, k'); nights('Edge','m, l, k',9)
lemma('edge_most','fire: Bool; phi u m l k v w shut tl: Nat',[('h','Edge(fire, phi, u, m, l, k, v, w, shut, tl)'),A2,B2],'T.Le(m, 2n)',doc='E never holds more than two.')
# ---- the start
for nm,ar in (('Half','0n, 0n, l, k'),('Share','0n, 0n, l, k'),('Edge','0n, l, k')):
    lemma(nm.lower()+'_start','l k phi: Nat',[('p','T.Le(phi, 2n)')],f'{nm}(False{{}}, phi, 0n, {ar}, 1n, 1n, 0n, 0n)',doc='Nothing waits and the belt is empty.' if nm=='Half' else '')
open('model/FiveSilicon.bend','w').write(''.join(OUT))
