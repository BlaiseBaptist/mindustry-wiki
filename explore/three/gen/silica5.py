#!/usr/bin/env python3
"""Writes model/FiveSilica.bend: the silicon of the print with five smelters, joined: what every visit keeps of it."""
import re
P='arhle'
F_=[(f'm{x}','Nat') for x in P]+[(f'l{x}','Nat') for x in P]+[(f'p{x}','U32') for x in P]+[(f's{x}','F.Strip') for x in 'cji']+[(f'v{x}','Nat') for x in P]+[(f't{x}','Nat') for x in 'cji']
N=[a for a,_ in F_]
CON=lambda **k:'Sn{'+', '.join(k.get(a,a) for a in N)+'}'
VARS=', '.join(f'+{a}: {t}' for a,t in F_)
E='+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear'
EA='t, fire, phi, q'
W=lambda k,s:f'over({k}n, Dr.rear(F.s_due({s})))'
def parts(**k):
    g=lambda a:k.get(a,a)
    return [
     *[f'Cr.Craft(t, {g("l"+x)}, {g("p"+x)})' for x in P],
     f'{{{g("mr")} == 0n : Nat}}',
     f'Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, {g("ml")}, {g("mh")}, {g("ll")}, {g("lh")}, {g("vl")}, {g("vh")}, {W(17,g("si"))}, {g("ti")})>',
     f'Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, {g("ma")}, {g("mh")}, {g("la")}, {g("lh")}, {g("va")}, {g("vh")}, {W(17,g("sj"))}, {g("tj")})>',
     f'Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, {g("me")}, {g("le")}, {g("lr")}, {g("ve")}, {g("vr")}, {W(8,g("sc"))}, {g("tc")}), Op.Cee(q, {g("sc")}, {g("me")}, {g("le")}, {g("lr")}, {g("ve")}, {g("vr")}, {g("tc")}))>',
     f'Fl.Lane(q, F.Cee{{}}, {g("sc")})',f'Fl.Lane(q, F.Jay{{}}, {g("sj")})',f'Fl.Lane(q, F.Eye{{}}, {g("si")})']
K=['ca','cr','ch','cl','ce','zr','half','share','edge','lc','lj','li']
def both(ps): return ps[0] if len(ps)==1 else f'M.Both({ps[0]}, {both(ps[1:])})'
def tup(ps): return ps[0] if len(ps)==1 else f'({ps[0]}, {tup(ps[1:])})'
WORK=lambda m1,g,m,l,l1:f'T.Le(Nat.add(Nat.mul(40n, Nat.add({m1}, {g})), {l}), Nat.add(Nat.mul(40n, {m}), 1n+{l1}))'
SENT=lambda side,m1,g,s:f'St.OneOf({{fire == False{{}} : Bool}}, St.OneOf({{{m1} == 0n : Nat}}, St.OneOf(T.Le(1n, {g}), Fl.Refused({side}, {s}))))'
out=[]
w=out.append
w('''import Base
import ./Arith.bend as A
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Enter.bend as Ent
import ./FiveBehind.bend as Be
import ./FiveCook.bend as Co
import ./FiveKept.bend as Ke
import ./FiveLanes.bend as Fl
import ./FiveMoves.bend as Fm
import ./FiveOpen.bend as Op
import ./FiveShip.bend as Sh
import ./FiveSilicon.bend as Sil
import ./FiveState.bend as F
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The silicon of the print with five smelters: the three invariants of
# FiveSilicon.bend, the belt c of FiveOpen.bend, the belts and the crafts, and
# that every visit of a smelter, a belt or the unloader 6 keeps all of them.
# Written by explore/three/gen/silica5.py.

# ---- For how many visits a belt is shut ----

def over(k: Nat, r: Nat) -> Nat:
  match k r:
    case 0n r:
      r
    case 1n+k 0n:
      0n
    case 1n+k 1n+r:
      over(k, r)

def over_le(k: Nat, r: Nat) -> T.Le(r, Nat.add(k, over(k, r))):
  match k r:
    case 0n +r:
      A.le_refl(r)
    case 1n+k 0n:
      {==}
    case 1n+k 1n+r:
      over_le(k, r)

def over_most(k: Nat, r: Nat, +c: Nat, +h: T.Le(r, Nat.add(k, c))) -> T.Le(over(k, r), c):
  match k r:
    case 0n r:
      h
    case 1n+k 0n:
      A.zero_le(c)
    case 1n+k 1n+r:
      over_most(k, r, c, h)

def over_some(k: Nat, r: Nat, +h: T.Le(1n+k, r)) -> T.Le(1n, over(k, r)):
  match k r:
    case 0n r:
      h
    case 1n+k 0n:
      h
    case 1n+k 1n+r:
      over_some(k, r, h)

def over_one(k: Nat, r: Nat) -> T.Le(over(k, r), A.pred(over(k, 1n+r))):
  match k r:
    case 0n +r:
      A.le_refl(r)
    case 1n 0n:
      {==}
    case 1n 1n++r:
      A.le_refl(r)
    case 2n+k 0n:
      {==}
    case 2n+k 1n+r:
      over_one(1n+k, r)

def pred_or(+a: Nat, b: Nat, +h: T.Le(a, A.pred(b))) -> St.OneOf(T.Le(1n+a, b), {a == 0n : Nat}):
  match b:
    case 0n:
      Inr{A.le_zero(a, h)}
    case 1n+c:
      Inl{h}

def over_up(k: Nat, a: Nat, b: Nat, +h: T.Le(a, b)) -> T.Le(over(k, a), over(k, b)):
  match k a b:
    case 0n a b:
      h
    case 1n+k 0n +b:
      A.zero_le(over(1n+k, b))
    case 1n+k 1n+a 0n:
      Empty.absurd(T.Le(over(k, a), 0n), A.false_true(h))
    case 1n+k 1n+a 1n+b:
      over_up(k, a, b, h)

# A visit of the belt: a deadline less.
def over_less(+k: Nat, +a: Nat, b: Nat, +h: T.Le(a, A.pred(b))) -> St.OneOf(T.Le(1n+over(k, a), over(k, b)), {over(k, a) == 0n : Nat}):
  match b:
    case 0n:
      pred_or(over(k, a), over(k, 0n), A.le_trans(over(k, a), 0n, A.pred(over(k, 0n)), over_none(k, a, h), A.zero_le(A.pred(over(k, 0n)))))
    case 1n++c:
      pred_or(over(k, a), over(k, 1n+c), A.le_trans(over(k, a), over(k, c), A.pred(over(k, 1n+c)), over_up(k, a, c, h), over_one(k, c)))
'''.replace('# A visit of the belt: a deadline less.','''def over_none(+k: Nat, +a: Nat, +h: T.Le(a, 0n)) -> T.Le(over(k, a), 0n):
  over_most(k, a, 0n, A.le_trans(a, 0n, Nat.add(k, 0n), h, A.zero_le(Nat.add(k, 0n))))

# A visit of the belt: a deadline less.'''))
w('''
# n more on the belt, from behind and from the side.
def far_go(+n: Nat, +r: Nat, +r0: Nat, x: St.OneOf(T.Le(r, Nat.add(Nat.mul(12n, n), 17n)), T.Le(r, Nat.add(Nat.mul(12n, n), r0)))) -> T.Le(over(17n, r), Nat.add(Nat.mul(15n, n), over(17n, r0))):
  match x:
    case Inl{+h}:
      over_most(17n, r, Nat.add(Nat.mul(15n, n), over(17n, r0)), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.Times{15n, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.K{17n}}}], [r, n, over(17n, r0)], (h, Unit{}), {==}))
    case Inr{+h}:
      over_most(17n, r, Nat.add(Nat.mul(15n, n), over(17n, r0)), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.Times{15n, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.K{17n}, T.V{2n}}}], [r, n, over(17n, r0), r0], (h, (over_le(17n, r0), Unit{})), {==}))

def side_go(+n: Nat, +r: Nat, +r0: Nat, x: St.OneOf(T.Le(r, Nat.add(Nat.mul(12n, n), 3n)), T.Le(r, Nat.add(Nat.mul(12n, n), r0)))) -> T.Le(over(8n, r), Nat.add(Nat.mul(12n, n), over(8n, r0))):
  match x:
    case Inl{+h}:
      over_most(8n, r, Nat.add(Nat.mul(12n, n), over(8n, r0)), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Plus{T.Times{12n, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.K{3n}}}], [r, n, over(8n, r0)], (h, Unit{}), {==}))
    case Inr{+h}:
      over_most(8n, r, Nat.add(Nat.mul(12n, n), over(8n, r0)), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Plus{T.Times{12n, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.K{8n}, T.V{2n}}}], [r, n, over(8n, r0), r0], (h, (over_le(8n, r0), Unit{})), {==}))

def end_go(+r: Nat, +r0: Nat, x: St.OneOf(T.Le(r, 29n), T.Le(r, Nat.add(12n, r0)))) -> St.OneOf(T.Le(over(8n, r), 24n), T.Le(over(8n, r), 12n+over(8n, r0))):
  match x:
    case Inl{+h}:
      Inl{over_most(8n, r, 24n, A.le_trans(r, 29n, 32n, h, {==}))}
    case Inr{+h}:
      Inr{over_most(8n, r, 12n+over(8n, r0), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{2n}}}, T.Claim{T.V{2n}, T.Plus{T.K{8n}, T.V{1n}}}], [r, over(8n, r0), r0], (h, (over_le(8n, r0), Unit{})), {==}))}

def zero_or(n: Nat) -> St.OneOf({n == 0n : Nat}, T.Le(1n, n)):
  match n:
    case 0n:
      Inl{{==}}
    case 1n+m:
      Inr{A.zero_le(m)}
''')
for who in 'AHL':
    src=f'Fm.{who}{{}}'
    w(f'''
def far_{who.lower()}(n: Nat, +q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, +h: Fl.Filled(q, {src}, n, s0, s, woke)) -> T.Le({W(17,'s')}, Nat.add(Nat.mul(15n, n), {W(17,'s0')})):
  match n:
    case 0n:
      %M.fst({{s == s0 : F.Strip}}, {{woke == False{{}} : Bool}}, h) : T.Le({W(17,'s')}, over(17n, Dr.rear(F.s_due(_))))
      A.le_refl({W(17,'s')})
    case 1n++m:
      far_go(1n+m, Dr.rear(F.s_due(s)), Dr.rear(F.s_due(s0)), Fl.more_rear(q, {src}, 1n+m, s0, s, woke, h))
''')
w(f'''
def side_e(n: Nat, +q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, +h: Fl.Filled(q, Fm.E{{}}, n, s0, s, woke)) -> T.Le({W(8,'s')}, Nat.add(Nat.mul(12n, n), {W(8,'s0')})):
  match n:
    case 0n:
      %M.fst({{s == s0 : F.Strip}}, {{woke == False{{}} : Bool}}, h) : T.Le({W(8,'s')}, over(8n, Dr.rear(F.s_due(_))))
      A.le_refl({W(8,'s')})
    case 1n++m:
      side_go(1n+m, Dr.rear(F.s_due(s)), Dr.rear(F.s_due(s0)), Fl.more_rear(q, Fm.E{{}}, 1n+m, s0, s, woke, h))
''')
w('''
def lane_of(n: Nat, +w: Fm.Src, +q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, +h: Fl.Filled(q, w, n, s0, s, woke), +la: Fl.Lane(q, Fm.src_lane(w), s0)) -> Fl.Lane(q, Fm.src_lane(w), s):
  match n:
    case 0n:
      %Equal.sym(F.Strip, s, s0, M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, h)) : Fl.Lane(q, Fm.src_lane(w), _)
      la
    case 1n+m:
      Fl.more_lane(q, w, 1n+m, s0, s, woke, h)

# What it offers goes out unless its belt is shut.
def sent_far(+w: Fm.Src, +e1: {Fm.src_side(w) == False{} : Bool}, +q: Fl.Gear, +f: Fl.Fit(q), +fire: Bool, +m: Nat, +g: Nat, +s: F.Strip, +la: Fl.Lane(q, Fm.src_lane(w), s), +e2: {Fl.shut_at(Fm.src_lane(w)) == 18n : Nat},
  x: St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(Fm.src_side(w), s))))) -> Sil.Fired(fire, m, g, over(17n, Dr.rear(F.s_due(s)))):
  match x:
    case Inl{h}:
      Inl{h}
    case Inr{Inl{h}}:
      Inr{Inl{h}}
    case Inr{Inr{Inl{h}}}:
      Inr{Inr{Inl{h}}}
    case Inr{Inr{Inr{+h}}}:
      Inr{Inr{Inr{over_some(17n, Dr.rear(F.s_due(s)), (%e2 : T.Le(_, Dr.rear(F.s_due(s)))
        Fl.refuses(w, q, s, f, la, h)))}}}

def sent_side(+q: Fl.Gear, +f: Fl.Fit(q), +fire: Bool, +m: Nat, +g: Nat, +s: F.Strip, +la: Fl.Lane(q, F.Cee{}, s),
  x: St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(True{}, s))))) -> Sil.Fired(fire, m, g, over(8n, Dr.rear(F.s_due(s)))):
  match x:
    case Inl{h}:
      Inl{h}
    case Inr{Inl{h}}:
      Inr{Inl{h}}
    case Inr{Inr{Inl{h}}}:
      Inr{Inr{Inl{h}}}
    case Inr{Inr{Inr{+h}}}:
      Inr{Inr{Inr{over_some(8n, Dr.rear(F.s_due(s)), Fl.refuses(Fm.E{}, q, s, f, la, h))}}}

# ---- The facts ----
# m, l, p: the silicon a smelter holds, the steps left and its progress. s: the belts.
# v: 1 if a smelter was visited in this tick, t: 1 if a belt is still to be visited.

type Sn is Data:
''' + '  Sn{'+', '.join(f'{a}: {t}' for a,t in F_)+'}\n')
w(f'\ndef Facts({E}, n: Sn) -> Data:\n  match n:\n    case {"Sn{"+", ".join("+"+a for a in N)+"}"}:\n      {both(parts())}\n')
HD=f'{E}, {VARS}'
def visit(name,hyps,new,parts_new,doc,head=''):
    hs=', '.join(f'+{a}: {t}' for a,t in hyps)
    w(f'\n# {doc}\nlaw {name}:\n'+''.join(f'  for {x}\n' for x in split(f'{HD}, {hs}'))+f'  for h: Facts({EA}, {CON(**head)})\n  Facts({EA}, {CON(**new)})\n')
    names=[a for a,_ in hyps]
    w(f'\ndef {name}({EA}, {", ".join(N)}, {", ".join(names)}, h):\n')
    for i,k in enumerate(K[:-1]):
        w(f'  (+{k}, h{i+1}) = h{i if i else ""}\n')
    w(f'  {name}_in({EA}, {", ".join(N)}, {", ".join(names)}, {", ".join(K[:-1])}, h{len(K)-1})\n')
def split(t):
    o=[];d=0;c=''
    for i,ch in enumerate(t):
        if ch in '(<{[': d+=1
        if ch in ')}]' or (ch=='>' and t[i-1] not in '-='): d-=1
        if ch==',' and d==0: o.append(c.strip()); c=''
        else: c+=ch
    return o+[c.strip()]
def inner(name,hyps,head,new,body,extra=''):
    ps=parts(**head)
    hs=', '.join(f'+{a}: {t}' for a,t in hyps)
    w(extra)
    w(f'\ndef {name}_in({HD}, {hs}, '+', '.join(f'+{k}: {p}' for k,p in zip(K,ps))+f') -> Facts({EA}, {CON(**new)}):\n  {tup([body.get(k,k) for k in K])}\n')
FIT=('f','Fl.Fit(q)')
LIM=[(f'b{x}',f'T.Le(v{x}, 1n)') for x in P]
CM=lambda x,c=None:f'Cr.craft_most(t, l{x}, p{x}, c{x})'
C1='Cr.craft_most(t, l1, p1, c1)'
# helper: open the Sigma of an invariant
def opened(name,args,sig,goal,body):
    """args: [(n,type)] ; sig: name of the Sigma argument"""
    a=', '.join(f'+{n}: {t}' for n,t in args)
    w(f'\ndef {name}({a}, x: {sig}) -> {goal}:\n  (+u, +h) = x\n  {body}\n')
SG=lambda s:f'Sigma<&2, &2, Nat, +u => {s}>'
FO='+fire: Bool, +phi: Nat'
B0=[('fire','Bool'),('phi','Nat')]
nat=lambda s:[(x,'Nat') for x in s.split()]
hh=lambda a,b='':0
opened('half_l',B0+nat('m n l k w shut tl m1 g l1 shut1')+[('e',WORK('m1','g','m','l','l1')),('r','T.Le(shut1, Nat.add(Nat.mul(15n, g), shut))'),('o','Sil.Fired(fire, m1, g, shut)')],
  SG('Sil.Half(fire, phi, u, m, n, l, k, 0n, w, shut, tl)'),SG('Sil.Half(fire, phi, u, m1, n, l1, k, 1n, w, shut1, tl)'),
  '(Nat.add(Nat.mul(3n, g), u), Sil.half_first(fire, phi, u, m, n, l, k, w, shut, tl, m1, g, l1, shut1, h, e, r, o, zero_or(g)))')
opened('half_h',B0+nat('m n l k v shut tl n1 g k1 shut1')+[('e',WORK('n1','g','n','k','k1')),('r','T.Le(shut1, Nat.add(Nat.mul(15n, g), shut))'),('o','Sil.Fired(fire, n1, g, shut)')],
  SG('Sil.Half(fire, phi, u, m, n, l, k, v, 0n, shut, tl)'),SG('Sil.Half(fire, phi, u, m, n1, l, k1, v, 1n, shut1, tl)'),
  '(Nat.add(Nat.mul(3n, g), u), Sil.half_second(fire, phi, u, n, m, k, l, v, shut, tl, n1, g, k1, shut1, h, e, r, o, zero_or(g)))')
opened('share_a',B0+nat('m n l k w shut tl m1 g l1 shut1')+[('e',WORK('m1','g','m','l','l1')),('r','T.Le(shut1, Nat.add(Nat.mul(15n, g), shut))'),('o','Sil.Fired(fire, m1, g, shut)')],
  SG('Sil.Share(fire, phi, u, m, n, l, k, 0n, w, shut, tl)'),SG('Sil.Share(fire, phi, u, m1, n, l1, k, 1n, w, shut1, tl)'),
  '(Nat.add(Nat.mul(3n, g), u), Sil.share_first(fire, phi, u, m, n, l, k, w, shut, tl, m1, g, l1, shut1, h, e, r, o, zero_or(g)))')
opened('share_h',B0+nat('m n l k v shut tl n1 g k1')+[('e',WORK('n1','g','n','k','k1'))],
  SG('Sil.Share(fire, phi, u, m, n, l, k, v, 0n, shut, tl)'),SG('Sil.Share(fire, phi, u, m, n1, l, k1, v, 1n, shut, tl)'),
  '(u, Sil.share_second(fire, phi, u, m, n, l, k, v, shut, tl, n1, g, k1, h, e))')
# ---- L
def smelter(name,x,side,lane,strip,doc,body,extra='',more=[]):
    hyps=[FIT,*nat('m1 g l1'),('p1','U32'),('s','F.Strip'),('woke','Bool'),('c1','Cr.Craft(t, l1, p1)'),('e',WORK('m1','g',f'm{x}',f'l{x}','l1')),
      ('o',SENT(side,'m1','g',strip)),('fi',f'Fl.Filled(q, Fm.{x.upper()}{{}}, g, {strip}, s, woke)')]+more
    head={f'v{x}':'0n'}; new={f'm{x}':'m1',f'l{x}':'l1',f'p{x}':'p1',f'v{x}':'1n',strip:'s'}
    b={f'c{x}':'c1',{'sc':'lc','sj':'lj','si':'li'}[strip]:f'lane_of(g, Fm.{x.upper()}{{}}, q, {strip}, s, woke, fi, {({"sc":"lc","sj":"lj","si":"li"})[strip]})'}
    b.update(body); inner(name,hyps,head,new,b,extra); visit(name,hyps,new,None,doc,head)
R17=lambda x,s:f'far_{x}(g, q, {s}, s, woke, fi)'
S17=lambda x,s,m,la:f'sent_far(Fm.{x.upper()}{{}}, {{==}}, q, f, fire, {m}, g, {s}, {la}, {{==}}, o)'
w('\n# ---- The smelters ----\n')
smelter('oven_l','l','False{}','Eye','si','L is visited. g: what it put on the belt.',{'half':f'half_l(fire, phi, ml, mh, ll, lh, vh, {W(17,"si")}, ti, m1, g, l1, {W(17,"s")}, e, {R17("l","si")}, {S17("l","si","m1","li")}, half)'})
smelter('oven_h','h','False{}','Eye','si','H is visited.',{'half':f'half_h(fire, phi, ml, mh, ll, lh, vl, {W(17,"si")}, ti, m1, g, l1, {W(17,"s")}, e, {R17("h","si")}, {S17("h","si","m1","li")}, half)',
  'share':f'share_h(fire, phi, ma, mh, la, lh, va, {W(17,"sj")}, tj, m1, g, l1, e, share)'})
smelter('oven_a','a','False{}','Jay','sj','A is visited.',{'share':f'share_a(fire, phi, ma, mh, la, lh, vh, {W(17,"sj")}, tj, m1, g, l1, {W(17,"s")}, e, {R17("a","sj")}, {S17("a","sj","m1","lj")}, share)'})
# E
EDGE=lambda m,l,k,v,w_,s,tl:SG(f'M.Both(Sil.Edge(fire, phi, u, {m}, {l}, {k}, {v}, {w_}, {W(8,s)}, {tl}), Op.Cee(q, {s}, {m}, {l}, {k}, {v}, {w_}, {tl}))')
BE='M.Both(T.Le(l, 39n), M.Both(T.Le(k, 39n), M.Both(T.Le(l1, 39n), M.Both(T.Le(w, 1n), T.Le(tl, 1n)))))'
w(f'''
def with_cee(+q: Fl.Gear, {FO}, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +s: F.Strip, +tl: Nat, +c: Op.Cee(q, s, m, l, k, v, w, tl), x: {SG(f"Sil.Edge(fire, phi, u, m, l, k, v, w, {W(8,'s')}, tl)")}) -> {EDGE('m','l','k','v','w','s','tl')}:
  (u, h) = x
  (u, (h, c))

def edge_e(+q: Fl.Gear, +f: Fl.Fit(q), {FO}, +m: Nat, +l: Nat, +k: Nat, +w: Nat, +tl: Nat, +m1: Nat, +g: Nat, +l1: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +e: {WORK('m1','g','m','l','l1')}, +o: Sil.Fired(fire, m1, g, {W(8,'s0')}),
  +fi: Fl.Filled(q, Fm.E{{}}, g, s0, s, woke), +b: {BE}, +la: Fl.Lane(q, F.Cee{{}}, s0), x: {EDGE('m','l','k','0n','w','s0','tl')}) -> {EDGE('m1','l1','k','1n','w','s','tl')}:
  (+u, y) = x
  (+h, +c) = y
  with_cee(q, fire, phi, m1, l1, k, 1n, w, s, tl, Ke.beside_keeps(g, q, f, s0, s, woke, fire, phi, u, m, l, k, w, {W(8,'s0')}, tl, m1, l1, fi, c, h, e, b, over_le(8n, Dr.rear(F.s_due(s0))), la),
    Sil.edge_first(fire, phi, u, m, l, k, w, {W(8,'s0')}, tl, m1, g, l1, {W(8,'s')}, h, e, o, side_e(g, q, s0, s, woke, fi)))
'''.replace('  (+h, +c) = y\n','  edge_e_in(@)\n') if 0 else f'''
def with_cee(+q: Fl.Gear, {FO}, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +s: F.Strip, +tl: Nat, +c: Op.Cee(q, s, m, l, k, v, w, tl), x: {SG(f"Sil.Edge(fire, phi, u, m, l, k, v, w, {W(8,'s')}, tl)")}) -> {EDGE('m','l','k','v','w','s','tl')}:
  (u, h) = x
  (u, (h, c))

def edge_e(+q: Fl.Gear, +f: Fl.Fit(q), {FO}, +m: Nat, +l: Nat, +k: Nat, +w: Nat, +tl: Nat, +m1: Nat, +g: Nat, +l1: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +e: {WORK('m1','g','m','l','l1')}, +o: Sil.Fired(fire, m1, g, {W(8,'s0')}),
  +fi: Fl.Filled(q, Fm.E{{}}, g, s0, s, woke), +b: {BE}, +la: Fl.Lane(q, F.Cee{{}}, s0), x: {EDGE('m','l','k','0n','w','s0','tl')}) -> {EDGE('m1','l1','k','1n','w','s','tl')}:
  (+u, +y) = x
  +h = {{M.fst(Sil.Edge(fire, phi, u, m, l, k, 0n, w, {W(8,'s0')}, tl), Op.Cee(q, s0, m, l, k, 0n, w, tl), y) : Sil.Edge(fire, phi, u, m, l, k, 0n, w, {W(8,'s0')}, tl)}}
  with_cee(q, fire, phi, m1, l1, k, 1n, w, s, tl, Ke.beside_keeps(g, q, f, s0, s, woke, fire, phi, u, m, l, k, w, {W(8,'s0')}, tl, m1, l1, fi, M.snd(Sil.Edge(fire, phi, u, m, l, k, 0n, w, {W(8,'s0')}, tl), Op.Cee(q, s0, m, l, k, 0n, w, tl), y), h, e, b, over_le(8n, Dr.rear(F.s_due(s0))), la),
    Sil.edge_first(fire, phi, u, m, l, k, w, {W(8,'s0')}, tl, m1, g, l1, {W(8,'s')}, h, e, o, side_e(g, q, s0, s, woke, fi)))
''')
smelter('oven_e','e','True{}','Cee','sc','E is visited.',{'edge':f'edge_e(q, f, fire, phi, me, le, lr, vr, tc, m1, g, l1, sc, s, woke, e, sent_side(q, f, fire, m1, g, sc, lc, o), fi, ({CM("e")}, ({CM("r")}, ({C1}, (bw, bt)))), lc, edge)'},
  more=[('bw','T.Le(vr, 1n)'),('bt','T.Le(tc, 1n)')])
# R
KEEP='M.Both({g == 0n : Nat}, T.Le(k, 1n+k1))'
FIN='M.Both({g == 1n : Nat}, M.Both({k == 0n : Nat}, {k1 == 39n : Nat}))'
w(f'''
# R: it puts nothing on the belt, or ends a craft and puts one on.
def edge_r(+q: Fl.Gear, {FO}, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +tl: Nat, g: Nat, +k1: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +fi: Fl.Filled(q, Fm.R{{}}, g, s0, s, woke), +e: T.Le(Nat.add(Nat.mul(40n, g), k), 1n+k1), +g1: T.Le(g, 1n),
  +b: M.Both(T.Le(l, 39n), M.Both(T.Le(k1, 39n), M.Both(T.Le(v, 1n), T.Le(tl, 1n)))), x: {EDGE('m','l','k','v','0n','s0','tl')}) -> {EDGE('m','l','k1','v','1n','s','tl')}:
  (+u, +y) = x
  +h = {{M.fst(Sil.Edge(fire, phi, u, m, l, k, v, 0n, {W(8,'s0')}, tl), Op.Cee(q, s0, m, l, k, v, 0n, tl), y) : Sil.Edge(fire, phi, u, m, l, k, v, 0n, {W(8,'s0')}, tl)}}
  edge_r_go(g, q, fire, phi, m, l, k, v, tl, k1, s0, s, woke, fi, e, g1, b, u, h, M.snd(Sil.Edge(fire, phi, u, m, l, k, v, 0n, {W(8,'s0')}, tl), Op.Cee(q, s0, m, l, k, v, 0n, tl), y))
'''.replace('def edge_r(',f'''def edge_r_go(g: Nat, +q: Fl.Gear, {FO}, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +tl: Nat, +k1: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +fi: Fl.Filled(q, Fm.R{{}}, g, s0, s, woke), +e: T.Le(Nat.add(Nat.mul(40n, g), k), 1n+k1), +g1: T.Le(g, 1n),
  +b: M.Both(T.Le(l, 39n), M.Both(T.Le(k1, 39n), M.Both(T.Le(v, 1n), T.Le(tl, 1n)))), +u: Nat, +h: Sil.Edge(fire, phi, u, m, l, k, v, 0n, {W(8,'s0')}, tl), +c: Op.Cee(q, s0, m, l, k, v, 0n, tl)) -> {EDGE('m','l','k1','v','1n','s','tl')}:
  match g:
    case 0n:
      %Equal.sym(F.Strip, s, s0, M.fst({{s == s0 : F.Strip}}, {{woke == False{{}} : Bool}}, fi)) : {EDGE('m','l','k1','v','1n','_','tl')}
      with_cee(q, fire, phi, m, l, k1, v, 1n, s0, tl, Ke.behind_waits(q, s0, m, l, k, v, tl, k1, c, e), Sil.edge_second(fire, phi, u, m, l, k, v, {W(8,'s0')}, tl, 0n, k1, {W(8,'s0')}, h, e, Inl{{({{==}}, A.le_refl({W(8,'s0')}))}}))
    case 1n:
      with_cee(q, fire, phi, m, l, k1, v, 1n, s, tl, Ke.behind_keeps(q, s0, s, woke, fire, phi, u, m, l, k, v, {W(8,'s0')}, tl, k1, fi, c, h, e, b, over_le(8n, Dr.rear(F.s_due(s0)))),
        Sil.edge_second(fire, phi, u, m, l, k, v, {W(8,'s0')}, tl, 1n, k1, {W(8,'s')}, h, e, second_of({W(8,'s')}, {W(8,'s0')}, end_go(Dr.rear(F.s_due(s)), Dr.rear(F.s_due(s0)), Fl.more_rear(q, Fm.R{{}}, 1n, s0, s, woke, fi)))))
    case 2n+j:
      Empty.absurd({EDGE('m','l','k1','v','1n','s','tl')}, A.false_true(g1))

def edge_r(''').replace('def edge_r_go(','''def second_of(+a: Nat, +b: Nat, x: St.OneOf(T.Le(a, 24n), T.Le(a, 12n+b))) -> St.OneOf(M.Both({1n == 0n : Nat}, T.Le(a, b)), St.OneOf(M.Both({1n == 1n : Nat}, T.Le(a, 24n)), M.Both({1n == 1n : Nat}, T.Le(a, 12n+b)))):
  match x:
    case Inl{h}:
      Inr{Inl{({==}, h)}}
    case Inr{h}:
      Inr{Inr{({==}, h)}}

def edge_r_go(''',1).replace(', g: Nat, +k1',', +g: Nat, +k1').replace('# R: it puts nothing on the belt, or ends a craft and puts one on.\ndef second_of','def second_of').replace('def edge_r_go(','# R: it puts nothing on the belt, or ends a craft and puts one on.\ndef edge_r_go(',1))
hyps=[FIT,*nat('g l1'),('p1','U32'),('s','F.Strip'),('woke','Bool'),('c1','Cr.Craft(t, l1, p1)'),('e','T.Le(Nat.add(Nat.mul(40n, g), lr), 1n+l1)'),('g1','T.Le(g, 1n)'),('fi','Fl.Filled(q, Fm.R{}, g, sc, s, woke)'),('bw','T.Le(ve, 1n)'),('bt','T.Le(tc, 1n)')]
head={'vr':'0n'}; new={'mr':'0n','lr':'l1','pr':'p1','vr':'1n','sc':'s'}
inner('oven_r',hyps,head,new,{'cr':'c1','zr':'{==}','lc':'lane_of(g, Fm.R{}, q, sc, s, woke, fi, lc)','edge':f'edge_r(q, fire, phi, me, le, lr, ve, tc, g, l1, sc, s, woke, fi, e, g1, ({CM("e")}, ({C1}, (bw, bt))), edge)'})
visit('oven_r',hyps,new,None,'R is visited: it holds none after it either.',head)
# ---- belts
w('\n# ---- The belts ----\n')
LESS=lambda s0,k:f'over_less({k}n, Dr.rear(F.s_due(s)), Dr.rear(F.s_due({s0})), fa)'
ST='St.OneOf(T.Le(1n+shut1, shut), {shut1 == 0n : Nat})'
for nm in ('Half','Share'):
    opened(f'{nm.lower()}_roll',B0+nat('m n l k v w shut tl shut1')+[('t1','T.Le(tl, 1n)'),('r',ST)],SG(f'Sil.{nm}(fire, phi, u, m, n, l, k, v, w, shut, tl)'),SG(f'Sil.{nm}(fire, phi, u, m, n, l, k, v, w, shut1, 0n)'),
      f'(u, Sil.{nm.lower()}_belt(fire, phi, u, m, n, l, k, v, w, shut, tl, shut1, 0n, h, r, t1))')
w(f'''
def edge_roll(+q: Fl.Gear, {FO}, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +s0: F.Strip, +tl: Nat, +s: F.Strip, +t1: T.Le(tl, 1n), +r: St.OneOf(T.Le(1n+{W(8,'s')}, {W(8,'s0')}), {{{W(8,'s')} == 0n : Nat}}), +keep: @-c:Op.Cee(q, s0, m, l, k, v, w, tl) -> Op.Cee(q, s, m, l, k, v, w, 0n),
  x: {EDGE('m','l','k','v','w','s0','tl')}) -> {EDGE('m','l','k','v','w','s','0n')}:
  (+u, y) = x
  (h, c) = y
  (u, (Sil.edge_belt(fire, phi, u, m, l, k, v, w, {W(8,'s0')}, tl, {W(8,'s')}, 0n, h, r, t1), keep(c)))
'''.replace(f'+keep: @-c:Op.Cee(q, s0, m, l, k, v, w, tl) -> Op.Cee(q, s, m, l, k, v, w, 0n),','+f: Fl.Fit(q), +ro: Op.Room(q), +hr: Sh.Here, +is0: {Sh.strip(Sh.w_of(hr), Sh.z_of(hr)) == s0 : F.Strip}, +la0: Fl.Lane(q, F.Cee{}, s0), +sd: Nat, +mo: Sh.Moves(q, hr, s0, s, sd),').replace('  (h, c) = y\n','  (h, +c) = y\n').replace('keep(c)','Ke.belt_keeps(q, f, ro, hr, s0, s, is0, la0, sd, m, l, k, v, w, tl, t1, mo, c)').replace('(+u, y) = x\n  (h, +c) = y\n  (u, (Sil.edge_belt(','''(+u, +y) = x
  +h = {M.fst(Sil.Edge(fire, phi, u, m, l, k, v, w, @, tl), Op.Cee(q, s0, m, l, k, v, w, tl), y) : Sil.Edge(fire, phi, u, m, l, k, v, w, @, tl)}
  +c = {M.snd(Sil.Edge(fire, phi, u, m, l, k, v, w, @, tl), Op.Cee(q, s0, m, l, k, v, w, tl), y) : Op.Cee(q, s0, m, l, k, v, w, tl)}
  (u, (Sil.edge_belt('''.replace('@',W(8,'s0'))))
w('''
# A belt with items is awake after a visit.
def ship_lane(+n: F.Lane, +q: Fl.Gear, +hr: Sh.Here, +s0: F.Strip, +s: F.Strip, +sd: Nat, +mo: Sh.Moves(q, hr, s0, s, sd)) -> Fl.Lane(q, n, s):
  Sh.rolls_lane(n, q, hr, s0, s, sd, mo)
'''.replace('Sh.rolls_lane(n, q, hr, s0, s, sd, mo)','ship_lane_go(n, q, hr, s0, s, sd, mo)') if 0 else '')
MO=[('hr','Sh.Here'),('s','F.Strip'),('sd','Nat')]
w('''
def nap_kept(+a: Nat, +b: Nat, +sd: Nat, +nap: Nat, +full: Nat, x: St.OneOf(M.Both({b == 0n : Nat}, {nap == full : Nat}), M.Both(T.Le(1n, b), {nap == 0n : Nat})), +e: {Nat.add(sd, a) == b : Nat}) -> St.OneOf({a == 0n : Nat}, {nap == 0n : Nat}):
  match x:
    case Inr{(h, z)}:
      Inr{z}
    case Inl{(+z, h)}:
      Inl{A.le_zero(a, A.le_trans(a, Nat.add(sd, a), 0n, A.le_add_l(sd, a), A.le_of_eq(Nat.add(sd, a), 0n, Equal.trans(Nat, Nat.add(sd, a), b, 0n, e, z))))}

# What a visit leaves on a belt has its facts again.
def ship_lane(+n: F.Lane, +q: Fl.Gear, +hr: Sh.Here, +s0: F.Strip, +s: F.Strip, +sd: Nat, +sk: Nat, +sm: {Nat.add(sk, Dr.many(F.s_due(s))) == Dr.many(F.s_due(s0)) : Nat}, mo: Sh.Moves(q, hr, s0, s, sd)) -> Fl.Lane(q, n, s):
  (row, (low, (+tall, (many, (fa, (load, nap)))))) = mo
  (row, (A.le_trans(Dr.rear(F.s_due(s)), Dr.roof(Dr.many(F.s_due(s)), 28n, 12n), 1n+Dr.roof(Dr.many(F.s_due(s)), 28n, 12n), tall, A.le_succ(Dr.roof(Dr.many(F.s_due(s)), 28n, 12n))),
    (nap_kept(Dr.many(F.s_due(s)), Dr.many(F.s_due(s0)), sk, F.s_nap(s), M.doze(Nat.is_lt(F.s_nap(s0), 60n), F.s_nap(s0)), nap, sm), Inl{low})))
''')
FA=lambda s0:f'T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due({s0}))))'
for x,lane,nm,st_,mk in (('i','Eye','half','si','li'),('j','Jay','share','sj','lj')):
    hyps=[('s','F.Strip'),('fa',FA(st_)),('la1',f'Fl.Lane(q, F.{lane}{{}}, s)'),('t1',f'T.Le(t{x}, 1n)')]
    a=('ml, mh, ll, lh, vl, vh' if x=='i' else 'ma, mh, la, lh, va, vh')
    inner(f'belt_{x}',hyps,{},{st_:'s',f't{x}':'0n'},{nm:f'{nm}_roll(fire, phi, {a}, {W(17,st_)}, t{x}, {W(17,"s")}, t1, {LESS(st_,17)}, {nm})',mk:'la1'})
    visit(f'belt_{x}',hyps,{st_:'s',f't{x}':'0n'},None,f'The belt {x} is visited.',{})
hyps=[FIT,('ro','Op.Room(q)'),('hr','Sh.Here'),('s','F.Strip'),('sd','Nat'),('is0','{Sh.strip(Sh.w_of(hr), Sh.z_of(hr)) == sc : F.Strip}'),('mo','Sh.Moves(q, hr, sc, s, sd)'),('fa',FA('sc')),('la1','Fl.Lane(q, F.Cee{}, s)'),('t1','T.Le(tc, 1n)')]
inner('belt_c',hyps,{},{'sc':'s','tc':'0n'},{'edge':f'edge_roll(q, fire, phi, me, le, lr, ve, vr, sc, tc, s, t1, {LESS("sc",8)}, f, ro, hr, is0, lc, sd, mo, edge)','lc':'la1'})
visit('belt_c',hyps,{'sc':'s','tc':'0n'},None,'The belt c is visited.',{})
# ---- a belt is woken: it is to be visited (again)
w('\n# ---- A belt is put on the list ----\n')
for nm in ('Half','Share','Edge'):
    a='m, n, l, k, v, w' if nm!='Edge' else 'm, l, k, v, w'
    va=nat('m n l k v w shut tl tl1' if nm!='Edge' else 'm l k v w shut tl tl1')
    V=', '.join(f'+{n}: {t}' for n,t in B0+[('u','Nat')]+va)
    w(f'''
def {nm.lower()}_up({V}, +c: T.Le(tl, tl1), h: Sil.{nm}(fire, phi, u, {a}, shut, tl)) -> Sil.{nm}(fire, phi, u, {a}, shut, tl1):
  (+p, r) = h
  (A.le_trans(shut, Nat.add(Nat.mul(5n, u), Nat.add(phi, tl)), Nat.add(Nat.mul(5n, u), Nat.add(phi, tl1)), p, A.add_le_add_l(Nat.mul(5n, u), Nat.add(phi, tl), Nat.add(phi, tl1), A.add_le_add_l(phi, tl, tl1, c))), r)
''')
w(f'''
def back_up(+r: Nat, +k: Nat, +w: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), x: Be.Back(r, k, w, tl)) -> Be.Back(r, k, w, tl1):
  match x:
    case Inl{{h}}:
      Inl{{h}}
    case Inr{{+h}}:
      Inr{{A.le_trans(1n+r, Nat.add(17n, Nat.add(Nat.add(k, w), tl)), Nat.add(17n, Nat.add(Nat.add(k, w), tl1)), h, A.add_le_add_l(17n, Nat.add(Nat.add(k, w), tl), Nat.add(Nat.add(k, w), tl1), A.add_le_add_l(Nat.add(k, w), tl, tl1, c)))}}

def more_up(+a: Nat, +b: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), +h: T.Le(a, Nat.add(b, tl))) -> T.Le(a, Nat.add(b, tl1)):
  A.le_trans(a, Nat.add(b, tl), Nat.add(b, tl1), h, A.add_le_add_l(b, tl, tl1, c))

def twice_up(+a: Nat, +b: Nat, +d: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), +h: T.Le(a, Nat.add(b, Nat.add(d, tl)))) -> T.Le(a, Nat.add(b, Nat.add(d, tl1))):
  A.le_trans(a, Nat.add(b, Nat.add(d, tl)), Nat.add(b, Nat.add(d, tl1)), h, A.add_le_add_l(b, Nat.add(d, tl), Nat.add(d, tl1), A.add_le_add_l(d, tl, tl1, c)))
''')
open('model/FiveSilica.bend','w').write(''.join(out))
