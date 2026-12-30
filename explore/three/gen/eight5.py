#!/usr/bin/env python3
"""Writes model/FiveEightGo.bend: what one step of the unloader 8 does with an ore."""
from itertools import product
P_='P.parts(t, l)'; CE='F.cells(b, z)'; W='F.work_at(b, z, rest)'; I='En.item(o)'
B0='+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>'
BA='o, t, l, b, k, z, rest, ps'
S=lambda i:f'U.sorted(ps, {P_}, {CE}, 8n, {i})'
lk=lambda x,u,i=I:f'U.look({P_}, {CE}, 8n, {i}, E8.one(near({x}), {u}))'
h=lambda x:f'have(o, {x}, z)'
st=lambda x,u:f'B.Stat{{E8.at(near({x})), E8.way(near({x})), 1n+{u}, Nat.mul(3n, {h(x)}), Li.some({h(x)}), Nat.is_lt({h(x)}, 10n)}}'
FT=lambda x,u:f'{{B.first_taker({S(I)}) == Some{{{lk(x,u)}}} : Maybe<&2, B.Stat>}}'
LG=lambda x,u:f'{{B.last_giver({S(I)}) == Some{{{lk(x,u)}}} : Maybe<&2, B.Stat>}}'
s='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveEight.bend as E8
import ./FiveGive.bend as Fg
import ./FiveLift.bend as Li
import ./FivePull.bend as Pu
import ./FiveSixGo.bend as G
import ./FiveState.bend as F
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# What one step of the unloader 8 does with coal or sand, on numbers: one goes from
# a fullest to an emptiest of R, H and E, unless all three hold the same. With
# silicon it does nothing. Written by explore/three/gen/eight5.py.

type Three is Data:
  R{}
  H{}
  E{}

def near(x: Three) -> E8.Near:
  match x:
    case R{}:
      E8.R{}
    case H{}:
      E8.H{}
    case E{}:
      E8.E{}

def who(x: Three) -> F.Who:
  match x:
    case R{}:
      F.R{}
    case H{}:
      F.H{}
    case E{}:
      F.E{}

def have(+o: En.Ore, +x: Three, +z: F.Z) -> Nat:
  Fg.ore(o, F.pot(who(x), z))

# ---- What it sees ----

'''
s+=f'''def look_is(o: En.Ore, x: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> {{{lk("x","u")} == {st("x","u")} : B.Stat}}:
  match o x:
'''
AT=dict(R=(3,'South'),H=(5,'West'),E=(9,'East'))
for c,x in product(('Coal','Sand'),'RHE'):
    a,d=AT[x]; hh=f'have(En.{c}{{}}, {x}{{}}, z)'
    s+=f'''    case En.{c}{{}} {x}{{}}:
      %Fg.eight_{c.lower()}_{x.lower()}_takes(t, l, b, z) : {{U.look({P_}, {CE}, 8n, M.{c}{{}}, E8.one(E8.{x}{{}}, u)) == B.Stat{{{a}n, Game.{d}{{}}, 1n+u, Nat.mul(3n, {hh}), Li.some({hh}), _}} : B.Stat}}
      {{==}}
'''
s+=f'''
def shut(a: Bool, +c: B.Cell) -> M.No(B.taken(B.guard(a && False{{}}, c))):
  match a:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def end_takes(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> M.No(B.takes_of(U.look({P_}, {CE}, 8n, {I}, E8.one(E8.P{{}}, u)))):
  match o:
    case En.Coal{{}}:
      shut(Nat.is_lt(Nat.add(F.k_n(F.z_p(z)), 0n), 10n), B.Stock{{F.k_n(F.z_p(z)), 1n, 0n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z)), Nil{{}}, 0n, False{{}}}})
    case En.Sand{{}}:
      shut(Nat.is_lt(Nat.add(F.k_n(F.z_p(z)), 0n), 10n), B.Stock{{1n+F.k_n(F.z_p(z)), 0n, 0n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z)), Nil{{}}, 0n, False{{}}}})

def end_gives(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> M.No(B.gives_of(U.look({P_}, {CE}, 8n, {I}, E8.one(E8.P{{}}, u)))):
  match o:
    case En.Coal{{}}:
      {{==}}
    case En.Sand{{}}:
      {{==}}

'''
AR='+o: En.Ore, +x: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat'
for n,ty,val,fn in (('key','Nat',f'Li.rank({h("x")})','U.key_of'),('gives','Bool',f'Li.some({h("x")})','B.gives_of'),('load','Nat',f'Nat.mul(3n, {h("x")})','U.load_at'),('takes','Bool',f'Nat.is_lt({h("x")}, 10n)','B.takes_of')):
    s+=f'''def {n}_is({AR}) -> {{{fn}({lk("x","u")}) == {val} : {ty}}}:
'''
    if n=='key': s+=f'  Equal.trans(Nat, U.key_of({lk("x","u")}), U.key_of({st("x","u")}), {val}, Equal.cong(B.Stat, Nat, y => U.key_of(y), {lk("x","u")}, {st("x","u")}, look_is(o, x, t, l, b, z, u)), {{==}})\n\n'
    else: s+=f'  Equal.cong(B.Stat, {ty}, y => {fn}(y), {lk("x","u")}, {st("x","u")}, look_is(o, x, t, l, b, z, u))\n\n'
s+=f'''# ---- Emptiest and fullest ----

def low_in({B0}, +p: Three, +v: Nat, +x: Three, +e: {FT("p","v")}, +q: M.Yes(Nat.is_lt({h("x")}, 10n)), s: E8.Seen(near(x), ps)) -> T.Le({h("p")}, {h("x")}):
  (+u, m) = s
  G.key_le({lk("p","v")}, {lk("x","u")}, {h("p")}, {h("x")}, Pu.first_of(E8.one(near(p), v), ps, {P_}, {CE}, 8n, {I}, e, E8.one(near(x), u), m, Equal.trans(Bool, B.takes_of({lk("x","u")}), Nat.is_lt({h("x")}, 10n), True{{}}, takes_is(o, x, t, l, b, z, u), q)),
    key_is(o, p, t, l, b, z, v), key_is(o, x, t, l, b, z, u))

def low_or(c: Bool, {B0}, +p: Three, +v: Nat, +x: Three, +e: {FT("p","v")}, +r: M.Yes(Nat.is_lt({h("p")}, 10n)), +w: M.Yes(E8.there(near(x), ps)), +q: {{Nat.is_lt({h("x")}, 10n) == c : Bool}}) -> T.Le({h("p")}, {h("x")}):
  match c:
    case True{{}}:
      low_in({BA}, p, v, x, e, q, E8.seen(near(x), ps, w))
    case False{{}}:
      A.le_trans({h("p")}, 10n, {h("x")}, A.lt_le({h("p")}, 10n, r), A.le_of_lt_false({h("x")}, 10n, q))

def high_in({B0}, +p: Three, +v: Nat, +x: Three, +e: {LG("p","v")}, +q: M.Yes(Li.some({h("x")})), s: E8.Seen(near(x), ps)) -> T.Le({h("x")}, {h("p")}):
  (+u, m) = s
  G.key_le({lk("x","u")}, {lk("p","v")}, {h("x")}, {h("p")}, Pu.last_of(E8.one(near(p), v), ps, {P_}, {CE}, 8n, {I}, e, E8.one(near(x), u), m, Equal.trans(Bool, B.gives_of({lk("x","u")}), Li.some({h("x")}), True{{}}, gives_is(o, x, t, l, b, z, u), q)),
    key_is(o, x, t, l, b, z, u), key_is(o, p, t, l, b, z, v))

def high_or(c: Bool, {B0}, +p: Three, +v: Nat, +x: Three, +e: {LG("p","v")}, +w: M.Yes(E8.there(near(x), ps)), +q: {{Li.some({h("x")}) == c : Bool}}) -> T.Le({h("x")}, {h("p")}):
  match c:
    case True{{}}:
      high_in({BA}, p, v, x, e, q, E8.seen(near(x), ps, w))
    case False{{}}:
      %Equal.sym(Nat, {h("x")}, 0n, G.none_of({h("x")}, q)) : T.Le(_, {h("p")})
      A.zero_le({h("p")})

def has3(x: Three, +ps: +List<B.Partner>, +w: E8.Ok(ps)) -> M.Yes(E8.there(near(x), ps)):
  (a, (r, (h, e))) = w
  has3_of(x, ps, r, h, e)

# p holds no more, or no less, than any of the three.
def Lowest(+o: En.Ore, +p: Three, +z: F.Z) -> Data:
  M.Both(T.Le({h("p")}, {h("R{}")}), M.Both(T.Le({h("p")}, {h("H{}")}), T.Le({h("p")}, {h("E{}")})))

def Highest(+o: En.Ore, +p: Three, +z: F.Z) -> Data:
  M.Both(T.Le({h("R{}")}, {h("p")}), M.Both(T.Le({h("H{}")}, {h("p")}), T.Le({h("E{}")}, {h("p")})))

def lowest({B0}, +p: Three, +v: Nat, +w: E8.Ok(ps), +e: {FT("p","v")}, +r: M.Yes(Nat.is_lt({h("p")}, 10n))) -> Lowest(o, p, z):
  ({", (".join(f"low_or(Nat.is_lt({h(x+'{}')}, 10n), {BA}, p, v, {x}{{}}, e, r, has3({x}{{}}, ps, w), {{==}})" for x in "RHE")})))

def highest({B0}, +p: Three, +v: Nat, +w: E8.Ok(ps), +e: {LG("p","v")}) -> Highest(o, p, z):
  ({", (".join(f"high_or(Li.some({h(x+'{}')}), {BA}, p, v, {x}{{}}, e, has3({x}{{}}, ps, w), {{==}})" for x in "RHE")})))

'''
s=s.replace('def has3(','''def has3_of(x: Three, +ps: +List<B.Partner>, +r: M.Yes(E8.there(E8.R{}, ps)), +h: M.Yes(E8.there(E8.H{}, ps)), +e: M.Yes(E8.there(E8.E{}, ps))) -> M.Yes(E8.there(near(x), ps)):
  match x:
    case R{}:
      r
    case H{}:
      h
    case E{}:
      e

def has3(''')
OUTG=lambda i:f'U.gone(E8.at(near(q)), {i}, now, full, qs, Pu.handed({P_}, k, 8n, {i}, {W}, E8.at(near(p)), E8.way(near(p))))'
s+=f'''def low_of(+o: En.Ore, +p: Three, +z: F.Z, x: Three, +a: Lowest(o, p, z)) -> T.Le({h("p")}, {h("x")}):
  match x:
    case R{{}}:
      M.fst(T.Le({h("p")}, {h("R{}")}), M.Both(T.Le({h("p")}, {h("H{}")}), T.Le({h("p")}, {h("E{}")})), a)
    case H{{}}:
      M.fst(T.Le({h("p")}, {h("H{}")}), T.Le({h("p")}, {h("E{}")}), M.snd(T.Le({h("p")}, {h("R{}")}), M.Both(T.Le({h("p")}, {h("H{}")}), T.Le({h("p")}, {h("E{}")})), a))
    case E{{}}:
      M.snd(T.Le({h("p")}, {h("H{}")}), T.Le({h("p")}, {h("E{}")}), M.snd(T.Le({h("p")}, {h("R{}")}), M.Both(T.Le({h("p")}, {h("H{}")}), T.Le({h("p")}, {h("E{}")})), a))

# ---- The step ----

type Way8 is Data:
  Stay{{}}
  Go{{to: Three, from: Three}}

def moved8(+o: En.Ore, x: Way8, +z: F.Z) -> F.Z:
  match x:
    case Stay{{}}:
      z
    case Go{{+p, +q}}:
      G.shift(o, who(p), who(q), z)

def clock(x: Way8, +now: U32, +full: U32) -> U32:
  match x:
    case Stay{{}}:
      M.lower(now, full)
    case Go{{p, q}}:
      (now - full : U32)

# When: the three are equal, with some and with room; or q holds more than p.
def Why(+o: En.Ore, x: Way8, +z: F.Z) -> Data:
  match x:
    case Stay{{}}:
      M.Both({{{h("R{}")} == {h("H{}")} : Nat}}, M.Both({{{h("R{}")} == {h("E{}")} : Nat}}, M.Both(T.Le(1n, {h("R{}")}), T.Le(1n+{h("R{}")}, 10n))))
    case Go{{+p, +q}}:
      M.Both(T.Le(1n+{h("p")}, {h("q")}), M.Both(T.Le(1n+{h("p")}, 10n), M.Both(Lowest(o, p, z), Highest(o, q, z))))

def Did({B0}, +now: U32, +full: U32, +out: B.Moved) -> Data:
  Sigma<&2, &2, Way8, +x => Sigma<&2, &2, +List<B.Partner>, +qs =>
    M.Both(E8.Ok(qs), M.Both({{out == B.Moved{{B.Lift{{clock(x, now, full), {I}, qs}}, F.work_at(b, moved8(o, x, z), rest)}} : B.Moved}}, Why(o, x, z)))>>

def goes(o: En.Ore, p: Three, q: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +now: U32, +full: U32, +qs: +List<B.Partner>, +r: {{Fg.room(o, who(p), z) == True{{}} : Bool}}, +d: T.Le(1n+{h("p")}, {h("q")})) ->
    {{{OUTG(I)} == B.Moved{{B.Lift{{(now - full : U32), {I}, qs}}, F.work_at(b, moved8(o, Go{{p, q}}, z), rest)}} : B.Moved}}:
  match o p q:
'''
for c,p,q in product(('Coal','Sand'),'RHE','RHE'):
    a,d=AT[p]; f=AT[q][0]
    HN=f'Pu.handed({P_}, k, 8n, M.{c}{{}}, {W}, {a}n, Game.{d}{{}})'
    if p==q:
        hh=f'have(En.{c}{{}}, {p}{{}}, z)'
        s+=f'''    case En.{c}{{}} {p}{{}} {q}{{}}:
      Empty.absurd({{U.gone({f}n, M.{c}{{}}, now, full, qs, {HN}) == B.Moved{{B.Lift{{(now - full : U32), M.{c}{{}}, qs}}, F.work_at(b, moved8(En.{c}{{}}, Go{{{p}{{}}, {q}{{}}}}, z), rest)}} : B.Moved}}, A.lt_not_le({hh}, {hh}, A.lt_of_succ_le({hh}, {hh}, d), A.le_refl({hh})))
'''
        continue
    s+=f'''    case En.{c}{{}} {p}{{}} {q}{{}}:
      %Equal.sym(B.Work, {HN}, F.work_at(b, Fg.fed(En.{c}{{}}, F.{p}{{}}, z), rest), Fg.eight_{c.lower()}_{p.lower()}_hands(t, l, b, k, rest, z, r)) :
        {{U.gone({f}n, M.{c}{{}}, now, full, qs, _) == B.Moved{{B.Lift{{(now - full : U32), M.{c}{{}}, qs}}, F.work_at(b, moved8(En.{c}{{}}, Go{{{p}{{}}, {q}{{}}}}, z), rest)}} : B.Moved}}
      {{==}}
'''
ONE=lambda x,u:f'E8.one(near({x}), {u})'
TK=f'M.Yes(B.takes_of({lk("p","v")}))'; GV=f'M.Yes(B.gives_of({lk("q","w")}))'
HYP=f'+p: Three, +v: Nat, +q: Three, +w: Nat, +ok: E8.Ok(ps), +fd: {FT("p","v")}, +ld: {LG("q","w")}, +tk: {TK}, +gv: {GV}'
HA='p, v, q, w, ok, fd, ld, tk, gv'
s+=f'''
# ---- The cases ----

def room_of({B0}, {HYP}) -> M.Yes(Nat.is_lt({h("p")}, 10n)):
  Equal.trans(Bool, Nat.is_lt({h("p")}, 10n), B.takes_of({lk("p","v")}), True{{}}, Equal.sym(Bool, B.takes_of({lk("p","v")}), Nat.is_lt({h("p")}, 10n), takes_is(o, p, t, l, b, z, v)), tk)

def some_of({B0}, {HYP}) -> M.Yes(Li.some({h("q")})):
  Equal.trans(Bool, Li.some({h("q")}), B.gives_of({lk("q","w")}), True{{}}, Equal.sym(Bool, B.gives_of({lk("q","w")}), Li.some({h("q")}), gives_is(o, q, t, l, b, z, w)), gv)

def moving({B0}, {HYP}, +c: Pu.Moving({ONE("p","v")}, {ONE("q","w")}, {P_}, {CE}, 8n, {I})) -> M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, {h("q")}), Nat.mul(3n, {h("p")}))) || Bool.not(Nat.is_lt({h("q")}, 10n))):
  %load_is(o, p, t, l, b, z, v) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, {h("q")}), _)) || Bool.not(Nat.is_lt({h("q")}, 10n)))
  %load_is(o, q, t, l, b, z, w) : M.Yes(Bool.not(Nat.is_eq(_, U.load_at({lk("p","v")}))) || Bool.not(Nat.is_lt({h("q")}, 10n)))
  %takes_is(o, q, t, l, b, z, w) : M.Yes(Bool.not(Nat.is_eq(U.load_at({lk("q","w")}), U.load_at({lk("p","v")}))) || Bool.not(_))
  c

def why_go({B0}, {HYP}, +c: Pu.Moving({ONE("p","v")}, {ONE("q","w")}, {P_}, {CE}, 8n, {I})) -> Why(o, Go{{p, q}}, z):
  +r = {{room_of({BA}, {HA}) : M.Yes(Nat.is_lt({h("p")}, 10n))}}
  +a = {{lowest({BA}, p, v, ok, fd, r) : Lowest(o, p, z)}}
  (G.more_of({h("p")}, {h("q")}, low_of(o, p, z, q, a), r, moving({BA}, {HA}, c)), (A.succ_le_of_lt({h("p")}, 10n, r), (a, highest({BA}, q, w, ok, ld))))

def even({B0}, {HYP}, +ev: M.Yes(Nat.is_eq(U.load_at({lk("q","w")}), U.load_at({lk("p","v")})))) -> {{{h("q")} == {h("p")} : Nat}}:
  G.same_three({h("q")}, {h("p")}, (%load_is(o, q, t, l, b, z, w) : M.Yes(Nat.is_eq(_, Nat.mul(3n, {h("p")})))
    (%load_is(o, p, t, l, b, z, v) : M.Yes(Nat.is_eq(U.load_at({lk("q","w")}), _))
      ev)))

# All between the least and the most, and these are equal.
def level(+o: En.Ore, +p: Three, +q: Three, +z: F.Z, +x: Three, +e: {{{h("q")} == {h("p")} : Nat}}, +a: T.Le({h("p")}, {h("x")}), +c: T.Le({h("x")}, {h("q")})) -> {{{h("p")} == {h("x")} : Nat}}:
  A.le_antisym({h("p")}, {h("x")}, a, (%e : T.Le({h("x")}, _)
    c))

def why_stay_in(+o: En.Ore, +p: Three, +q: Three, +z: F.Z, +r: T.Le(1n+{h("p")}, 10n), +s: T.Le(1n, {h("q")}), +e: {{{h("q")} == {h("p")} : Nat}}, +a: Lowest(o, p, z), +c: Highest(o, q, z)) -> Why(o, Stay{{}}, z):
  (+a1, +a2) = a
  (+a3, +a4) = a2
  (+c1, +c2) = c
  (+c3, +c4) = c2
  +er = {{level(o, p, q, z, R{{}}, e, a1, c1) : {{{h("p")} == {h("R{}")} : Nat}}}}
  +eh = {{level(o, p, q, z, H{{}}, e, a3, c3) : {{{h("p")} == {h("H{}")} : Nat}}}}
  +ee = {{level(o, p, q, z, E{{}}, e, a4, c4) : {{{h("p")} == {h("E{}")} : Nat}}}}
  (Equal.trans(Nat, {h("R{}")}, {h("p")}, {h("H{}")}, Equal.sym(Nat, {h("p")}, {h("R{}")}, er), eh), (Equal.trans(Nat, {h("R{}")}, {h("p")}, {h("E{}")}, Equal.sym(Nat, {h("p")}, {h("R{}")}, er), ee),
    ((%er : T.Le(1n, _)
      (%e : T.Le(1n, _)
        s)), (%er : T.Le(1n+_, 10n)
      r))))

def why_stay({B0}, {HYP}, +ev: M.Yes(Nat.is_eq(U.load_at({lk("q","w")}), U.load_at({lk("p","v")})))) -> Why(o, Stay{{}}, z):
  +r = {{room_of({BA}, {HA}) : M.Yes(Nat.is_lt({h("p")}, 10n))}}
  why_stay_in(o, p, q, z, A.succ_le_of_lt({h("p")}, 10n, r), G.one_or({h("q")}, some_of({BA}, {HA})), even({BA}, {HA}, ev), lowest({BA}, p, v, ok, fd, r), highest({BA}, q, w, ok, ld))

'''
AF=lambda a,c,i=I:f'U.after(ps, {P_}, {CE}, 8n, {i}, {a}, {c})'
HOW=lambda P,Q,i=I:(f'({{qs == {AF("None{}","None{}",i)} : +List<B.Partner>}} & U.Kept({P}, {Q}, {P_}, 8n, {i}, {W}, now, full, qs, out)) |\n'
  f'    ({{qs == {AF(f"Some{{U.partner_to({Q})}}",f"Some{{U.partner_to({P})}}",i)} : +List<B.Partner>}} & (Pu.Moving({P}, {Q}, {P_}, {CE}, 8n, {i}) & Pu.Went({P}, {Q}, {P_}, k, 8n, {i}, {W}, now, full, qs, out)))')
SM=lambda a,c:f'(%Equal.sym(+List<B.Partner>, qs, {AF(a,c)}, qe) : E8.Ok(_)\n        E8.ok_after(ps, {P_}, {CE}, 8n, {I}, {a}, {c}, ok))'
D=f'Did({BA}, now, full, out)'
s+=f'''def case_of({B0}, +now: U32, +full: U32, +out: B.Moved, {HYP}, +qs: +List<B.Partner>, how: {HOW(ONE("p","v"),ONE("q","w"))}) -> {D}:
  match how:
    case Inl{{(+qe, (+ev, (tq, oe)))}}:
      (Stay{{}}, (qs, ({SM("None{}","None{}")}, (oe, why_stay({BA}, {HA}, ev)))))
    case Inr{{(+qe, (+c, oe))}}:
      (Go{{p, q}}, (qs, ({SM("Some{E8.at(near(q))}","Some{E8.at(near(p))}")}, (Equal.trans(B.Moved, out, {OUTG(I)}, B.Moved{{B.Lift{{(now - full : U32), {I}, qs}}, F.work_at(b, moved8(o, Go{{p, q}}, z), rest)}}, oe, goes(o, p, q, t, l, b, k, z, rest, now, full, qs, room_of({BA}, {HA}), M.fst(T.Le(1n+{h("p")}, {h("q")}), M.Both(T.Le(1n+{h("p")}, 10n), M.Both(Lowest(o, p, z), Highest(o, q, z))), why_go({BA}, {HA}, c)))),
        why_go({BA}, {HA}, c)))))

# ---- Who it is ----

def Ends(+p: B.Partner, +q: B.Partner, {B0}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>) -> Type:
  (Pu.Found(p, q, ps, {P_}, {CE}, 8n, {I}) & (M.Yes(B.takes_of(U.look({P_}, {CE}, 8n, {I}, p))) & M.Yes(B.gives_of(U.look({P_}, {CE}, 8n, {I}, q))))) & ({HOW("p","q")})

def open({B0}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: Three, +v: Nat, +q: Three, +w: Nat, +ok: E8.Ok(ps), x: Ends({ONE("p","v")}, {ONE("q","w")}, {BA}, now, full, out, qs)) -> {D}:
  (x1, how) = x
  (+fo, x2) = x1
  (tk, gv) = x2
  case_of({BA}, now, full, out, p, v, q, w, ok, M.fst({FT("p","v")}, {LG("q","w")}, fo), M.snd({FT("p","v")}, {LG("q","w")}, fo), tk, gv, qs, how)

def no_taker({B0}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +v: Nat, +q: B.Partner, x: Ends(E8.one(E8.P{{}}, v), q, {BA}, now, full, out, qs)) -> Empty:
  (x1, how) = x
  (fo, x2) = x1
  (tk, gv) = x2
  A.true_false(Equal.trans(Bool, True{{}}, B.takes_of(U.look({P_}, {CE}, 8n, {I}, E8.one(E8.P{{}}, v))), False{{}}, Equal.sym(Bool, B.takes_of(U.look({P_}, {CE}, 8n, {I}, E8.one(E8.P{{}}, v))), True{{}}, tk), end_takes(o, t, l, b, z, v)))

def no_giver({B0}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, +w: Nat, x: Ends(p, E8.one(E8.P{{}}, w), {BA}, now, full, out, qs)) -> Empty:
  (x1, how) = x
  (fo, x2) = x1
  (tk, gv) = x2
  A.true_false(Equal.trans(Bool, True{{}}, B.gives_of(U.look({P_}, {CE}, 8n, {I}, E8.one(E8.P{{}}, w))), False{{}}, Equal.sym(Bool, B.gives_of(U.look({P_}, {CE}, 8n, {I}, E8.one(E8.P{{}}, w))), True{{}}, gv), end_gives(o, t, l, b, z, w)))

def kinds({B0}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, m: E8.Near, n: E8.Near, +v: Nat, +w: Nat, +ok: E8.Ok(ps), x: Ends(E8.one(m, v), E8.one(n, w), {BA}, now, full, out, qs)) -> {D}:
  match m n:
'''
for p,q in product('RHEP','RHEP'):
    s+=f'    case E8.{p}{{}} E8.{q}{{}}:\n'
    if p=='P': s+=f'      Empty.absurd({D}, no_taker({BA}, now, full, out, qs, v, E8.one(E8.{q}{{}}, w), x))\n'
    elif q=='P': s+=f'      Empty.absurd({D}, no_giver({BA}, now, full, out, qs, E8.one(E8.{p}{{}}, v), w, x))\n'
    else: s+=f'      open({BA}, now, full, out, qs, {p}{{}}, v, {q}{{}}, w, ok, x)\n'
s+=f'''
def whoever({B0}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, +q: B.Partner, +ok: E8.Ok(ps), n: E8.Named(p), m: E8.Named(q), x: Ends(p, q, {BA}, now, full, out, qs)) -> {D}:
  (+i, n1) = n
  (+v, n2) = n1
  (+j, m1) = m
  (+w, m2) = m1
  kinds({BA}, now, full, out, qs, i, j, v, w, ok, (%n2 : Ends(_, E8.one(j, w), {BA}, now, full, out, qs)
    (%m2 : Ends(p, _, {BA}, now, full, out, qs)
      x)))

law eight_ore:
'''+''.join(f'  for {a}\n' for a in B0.split(', '))+f'''  for +now: U32
  for +full: U32
  for +out: B.Moved
  for +ok: E8.Ok(ps)
  for x: Pu.Pulled(ps, {P_}, k, 8n, {I}, {W}, now, full, out)
  {D}

def eight_ore({BA}, now, full, out, ok, x):
  (+p, x1) = x
  (+q, x2) = x1
  (+qs, x3) = x2
  (of, x4) = x3
  (op, oq) = of
  (ta, x5) = x4
  (fo, how) = x5
  +al = {{M.fst(M.Yes(E8.all(ps)), M.Both(M.Yes(E8.there(E8.R{{}}, ps)), M.Both(M.Yes(E8.there(E8.H{{}}, ps)), M.Yes(E8.there(E8.E{{}}, ps)))), ok) : M.Yes(E8.all(ps))}}
  whoever({BA}, now, full, out, qs, p, q, ok, E8.named(p, ps, al, op), E8.named(q, ps, al, oq), ((fo, ta), how))

# ---- Nothing with silicon ----

def no_silicon(m: E8.Near, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> M.No(B.takes_of(U.look({P_}, {CE}, 8n, M.Silicon{{}}, E8.one(m, u)))):
  match m:
    case E8.R{{}}:
      {{==}}
    case E8.H{{}}:
      {{==}}
    case E8.E{{}}:
      {{==}}
    case E8.P{{}}:
      shut(Nat.is_lt(Nat.add(F.k_n(F.z_p(z)), 0n), 10n), B.Stock{{F.k_n(F.z_p(z)), 0n, 1n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z)), Nil{{}}, 0n, False{{}}}})

def silicon_named(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +p: B.Partner, n: E8.Named(p), +tk: M.Yes(B.takes_of(U.look({P_}, {CE}, 8n, M.Silicon{{}}, p)))) -> Empty:
  (+i, n1) = n
  (+v, n2) = n1
  A.true_false(Equal.trans(Bool, True{{}}, B.takes_of(U.look({P_}, {CE}, 8n, M.Silicon{{}}, E8.one(i, v))), False{{}}, Equal.sym(Bool, B.takes_of(U.look({P_}, {CE}, 8n, M.Silicon{{}}, E8.one(i, v))), True{{}}, (%n2 : M.Yes(B.takes_of(U.look({P_}, {CE}, 8n, M.Silicon{{}}, _)))
    tk)), no_silicon(i, t, l, b, z, v)))

law eight_silicon:
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  for +ps: +List<B.Partner>
  for +now: U32
  for +full: U32
  for +out: B.Moved
  for +ok: E8.Ok(ps)
  for x: Pu.Pulled(ps, {P_}, k, 8n, M.Silicon{{}}, {W}, now, full, out)
  Empty

def eight_silicon(t, l, b, k, z, rest, ps, now, full, out, ok, x):
  (+p, x1) = x
  (+q, x2) = x1
  (qs, x3) = x2
  (of, x4) = x3
  (op, oq) = of
  (ta, x5) = x4
  (tk, gv) = ta
  silicon_named(t, l, b, z, p, E8.named(p, ps, M.fst(M.Yes(E8.all(ps)), M.Both(M.Yes(E8.there(E8.R{{}}, ps)), M.Both(M.Yes(E8.there(E8.H{{}}, ps)), M.Yes(E8.there(E8.E{{}}, ps)))), ok), op), tk)

# ---- When it can't move ----

# What x holds is none, or y has no room.
def Idle(+o: En.Ore, +x: Three, +y: Three, +z: F.Z) -> Data:
  St.OneOf({{{h("x")} == 0n : Nat}}, T.Le(10n, {h("y")}))

def bare3(+o: En.Ore, +x: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> B.Stat:
  E8.bare({P_}, {CE}, 8n, {I}, {ONE("x","u")})

def bare_takes({AR}, +e: M.Yes(Nat.is_lt({h("x")}, 10n))) -> M.Yes(B.takes_of(bare3(o, x, t, l, b, z, u))):
  Equal.trans(Bool, B.takes_of({lk("x","u")}), Nat.is_lt({h("x")}, 10n), True{{}}, takes_is(o, x, t, l, b, z, u), e)

def bare_gives({AR}, +e: M.Yes(Li.some({h("x")}))) -> M.Yes(B.gives_of(bare3(o, x, t, l, b, z, u))):
  Equal.trans(Bool, B.gives_of({lk("x","u")}), Li.some({h("x")}), True{{}}, gives_is(o, x, t, l, b, z, u), e)

def spot(s: B.Stat) -> Nat:
  match s:
    case B.Stat{{to, dir, used, load, gives, takes}}:
      to

def apart(x: Three, y: Three, +n: {{Nat.is_eq(E8.at(near(x)), E8.at(near(y))) == False{{}} : Bool}}, +o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat, +v: Nat, e: {{bare3(o, y, t, l, b, z, v) == bare3(o, x, t, l, b, z, u) : B.Stat}}) -> Empty:
  A.true_false(Equal.trans(Bool, True{{}}, Nat.is_eq(E8.at(near(x)), E8.at(near(y))), False{{}}, Equal.sym(Bool, Nat.is_eq(E8.at(near(x)), E8.at(near(y))), True{{}}, A.is_eq_of_eq(E8.at(near(x)), E8.at(near(y)),
    Equal.sym(Nat, E8.at(near(y)), E8.at(near(x)), Equal.cong(B.Stat, Nat, s => spot(s), bare3(o, y, t, l, b, z, v), bare3(o, x, t, l, b, z, u), e)))), n))

def idle_no({B0}, +x: Three, +y: Three, +n: {{Nat.is_eq(E8.at(near(x)), E8.at(near(y))) == False{{}} : Bool}}, +c: M.No(U.can(ps, {P_}, {CE}, 8n, {I})), +a: M.Yes(Li.some({h("x")})), +r: M.Yes(Nat.is_lt({h("y")}, 10n)), sx: E8.Seen(near(x), ps), sy: E8.Seen(near(y), ps)) -> Empty:
  (+u, m) = sx
  (+v, j) = sy
  A.true_false(Equal.trans(Bool, True{{}}, U.can(ps, {P_}, {CE}, 8n, {I}), False{{}}, Equal.sym(Bool, U.can(ps, {P_}, {CE}, 8n, {I}), True{{}},
    E8.could(bare3(o, y, t, l, b, z, v), bare3(o, x, t, l, b, z, u), B.stats(ps, {P_}, {CE}, 8n, {I}), False{{}}, False{{}}, e => apart(x, y, n, o, t, l, b, z, u, v, e),
      E8.among({ONE("y","v")}, ps, {P_}, {CE}, 8n, {I}, j), E8.among({ONE("x","u")}, ps, {P_}, {CE}, 8n, {I}, m), bare_takes(o, y, t, l, b, z, v, r), bare_gives(o, x, t, l, b, z, u, a))), c))

def idle_or(d: Bool, f: Bool, {B0}, +x: Three, +y: Three, +n: {{Nat.is_eq(E8.at(near(x)), E8.at(near(y))) == False{{}} : Bool}}, +ok: E8.Ok(ps), +c: M.No(U.can(ps, {P_}, {CE}, 8n, {I})), +a: {{Li.some({h("x")}) == d : Bool}}, +r: {{Nat.is_lt({h("y")}, 10n) == f : Bool}}) -> Idle(o, x, y, z):
  match d f:
    case False{{}} _:
      Inl{{G.none_of({h("x")}, a)}}
    case True{{}} False{{}}:
      Inr{{A.le_of_lt_false({h("y")}, 10n, r)}}
    case True{{}} True{{}}:
      Empty.absurd(Idle(o, x, y, z), idle_no({BA}, x, y, n, c, a, r, E8.seen(near(x), ps, has3(x, ps, ok)), E8.seen(near(y), ps, has3(y, ps, ok))))

law eight_idle:
'''+''.join(f'  for {a}\n' for a in B0.split(', '))+f'''  for +x: Three
  for +y: Three
  for +n: {{Nat.is_eq(E8.at(near(x)), E8.at(near(y))) == False{{}} : Bool}}
  for +ok: E8.Ok(ps)
  for +c: M.No(U.can(ps, {P_}, {CE}, 8n, {I}))
  Idle(o, x, y, z)

def eight_idle({BA}, x, y, n, ok, c):
  idle_or(Li.some({h("x")}), Nat.is_lt({h("y")}, 10n), {BA}, x, y, n, ok, c, {{==}}, {{==}})
'''
open('model/FiveEightGo.bend','w').write(s)
