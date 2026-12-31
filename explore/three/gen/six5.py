#!/usr/bin/env python3
"""Writes model/FiveSixGo.bend: what one step of the unloader 6 does with an ore, by who gives and who takes."""
P_='P.parts(t, l)'; CE='F.cells(b, z)'; W='F.work_at(b, z, rest)'
PS='S.trio(g, ua, ur, uh)'
BASE='+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat'
BA='o, g, t, l, b, k, z, rest, ua, ur, uh'
def h(w): return f'have(o, F.{w}{{}}, z)'
PT=dict(A='S.pa(ua)',R='S.pr(ur)',H='S.ph(uh)'); TO=dict(A=1,R=3,H=5); DR=dict(A='West',R='East',H='North'); US=dict(A='ua',R='ur',H='uh')
def look(w): return f'U.look({P_}, {CE}, 2n, En.item(o), {PT[w]})'
def st(w):
    if w=='A': return f'B.Stat{{1n, Game.West{{}}, 1n+ua, 0n, False{{}}, Nat.is_lt({h("A")}, 10n)}}'
    return f'B.Stat{{{TO[w]}n, Game.{DR[w]}{{}}, 1n+{US[w]}, Nat.mul(3n, {h(w)}), Li.some({h(w)}), Nat.is_lt({h(w)}, 10n)}}'
def lk(w): return f'O.look_{w.lower()}(o, t, l, b, z, {US[w]})'
FD=lambda p,q:f'Pu.Found({PT[p]}, {PT[q]}, {PS}, {P_}, {CE}, 2n, En.item(o))'
SO=f'U.sorted({PS}, {P_}, {CE}, 2n, En.item(o))'
FT=lambda p:f'{{B.first_taker({SO}) == Some{{{look(p)}}} : Maybe<&2, B.Stat>}}'
LG=lambda q:f'{{B.last_giver({SO}) == Some{{{look(q)}}} : Maybe<&2, B.Stat>}}'
s='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveGive.bend as Fg
import ./FiveLift.bend as Li
import ./FivePull.bend as Pu
import ./FiveSix.bend as S
import ./FiveSixOre.bend as O
import ./FiveState.bend as F
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# What one step of the unloader 6 does with coal or sand, on numbers. If A has
# room it gets one from the fuller of R and H, unless one of these is empty and
# has gone unused for longer; else R and H share. Written by explore/three/gen/six5.py.

def have(+o: En.Ore, +w: F.Who, +z: F.Z) -> Nat:
  O.have(o, w, z)

# To whom and from whom.
type Way6 is Data:
  Keep{}
  AR{}
  AH{}
  RH{}
  HR{}

# ---- Small steps ----

def one_or(n: Nat, +e: M.Yes(Li.some(n))) -> T.Le(1n, n):
  match n:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), A.false_true(e))
    case 1n+k:
      A.zero_le(k)

def none_of(n: Nat, +e: M.No(Li.some(n))) -> {n == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      Empty.absurd({1n+k == 0n : Nat}, A.true_false(e))

def key_le(+x: B.Stat, +y: B.Stat, +n: Nat, +m: Nat, +f: U.Fore(x, y), +ex: {U.key_of(x) == Li.rank(n) : Nat}, +ey: {U.key_of(y) == Li.rank(m) : Nat}) -> T.Le(n, m):
  Li.rank_le(n, m, (%ey : T.Le(Li.rank(n), _)
    (%ex : T.Le(_, U.key_of(y))
      U.fore_key(x, y, f))))

def same_three(+x: Nat, +y: Nat, +e: M.Yes(Nat.is_eq(Nat.mul(3n, x), Nat.mul(3n, y)))) -> {x == y : Nat}:
  A.le_antisym(x, y, Li.third(x, y, A.le_of_eq(Nat.mul(3n, x), Nat.mul(3n, y), A.eq_of_is_eq(Nat.mul(3n, x), Nat.mul(3n, y), e))), Li.third(y, x, A.le_of_eq(Nat.mul(3n, y), Nat.mul(3n, x), Equal.sym(Nat, Nat.mul(3n, x), Nat.mul(3n, y), A.eq_of_is_eq(Nat.mul(3n, x), Nat.mul(3n, y), e)))))

def eq_flip(+a: Nat, +b: Nat, +e: M.Yes(Nat.is_eq(a, b))) -> M.Yes(Nat.is_eq(b, a)):
  A.is_eq_of_eq(b, a, Equal.sym(Nat, a, b, A.eq_of_is_eq(a, b, e)))

def not_none(+n: Nat, +h: T.Le(1n, n), +e: M.Yes(Nat.is_eq(Nat.mul(3n, n), 0n))) -> Empty:
  +z = {same_three(n, 0n, e) : {n == 0n : Nat}}
  A.false_true((%z : T.Le(1n, _)
    h))

def eq_no(+n: Nat, +m: Nat, +e: {n == m : Nat}) -> M.Yes(Nat.is_eq(Nat.mul(3n, n), Nat.mul(3n, m))):
  %e : M.Yes(Nat.is_eq(Nat.mul(3n, n), Nat.mul(3n, _)))
  A.is_eq_refl(Nat.mul(3n, n))

# q holds at least as many as p, they aren't equal or q is full, and p has room: q holds more.
def more_of(+p: Nat, +q: Nat, +h: T.Le(p, q), +r: M.Yes(Nat.is_lt(p, 10n)), +c: M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, q), Nat.mul(3n, p))) || Bool.not(Nat.is_lt(q, 10n)))) -> T.Le(1n+p, q):
  more_or(A.dec_eq(p, q), p, q, h, r, c)

'''
s=s.replace('''def more_of(''','''def strict(+p: Nat, +q: Nat, +h: T.Le(p, q), n: {p == q : Nat} -> Empty, x: {Nat.is_lt(p, q) == True{} : Bool} | {Nat.is_le(q, p) == True{} : Bool}) -> T.Le(1n+p, q):
  match x:
    case Inl{a}:
      A.succ_le_of_lt(p, q, a)
    case Inr{b}:
      Empty.absurd(T.Le(1n+p, q), n(A.le_antisym(p, q, h, b)))

def no_both(+p: Nat, +e: M.Yes(Bool.not(True{}) || Bool.not(Nat.is_lt(p, 10n))), +r: M.Yes(Nat.is_lt(p, 10n))) -> Empty:
  A.false_true((%r : M.Yes(Bool.not(_))
    e))

def more_or(x: {p == q : Nat} | ({p == q : Nat} -> Empty), +p: Nat, +q: Nat, +h: T.Le(p, q), +r: M.Yes(Nat.is_lt(p, 10n)), +c: M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, q), Nat.mul(3n, p))) || Bool.not(Nat.is_lt(q, 10n)))) -> T.Le(1n+p, q):
  match x:
    case Inl{+e}:
      Empty.absurd(T.Le(1n+p, q), no_both(p, (%eq_no(p, p, {==}) : M.Yes(Bool.not(_) || Bool.not(Nat.is_lt(p, 10n)))
        (%Equal.sym(Nat, p, q, e) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, _), Nat.mul(3n, p))) || Bool.not(Nat.is_lt(_, 10n)))
          c)), r))
    case Inr{n}:
      strict(p, q, h, n, A.lt_or_ge(p, q))

def more_of(''').replace('def more_or(x: {p == q : Nat} | ({p == q : Nat} -> Empty), +p: Nat, +q: Nat,','def more_or(+p: Nat, +q: Nat, x: {p == q : Nat} | ({p == q : Nat} -> Empty),').replace('more_or(A.dec_eq(p, q), p, q,','more_or(p, q, A.dec_eq(p, q),')
s+='# ---- What it sees, as numbers ----\n\n'
for w in 'RH':
    L=w.lower()
    s+=f'''def key_{L}({BASE}) -> {{U.key_of({look(w)}) == Li.rank({h(w)}) : Nat}}:
  Equal.cong(B.Stat, Nat, x => U.key_of(x), {look(w)}, {st(w)}, {lk(w)})

def gives_{L}({BASE}) -> {{B.gives_of({look(w)}) == Li.some({h(w)}) : Bool}}:
  Equal.cong(B.Stat, Bool, x => B.gives_of(x), {look(w)}, {st(w)}, {lk(w)})

def load_{L}({BASE}) -> {{U.load_at({look(w)}) == Nat.mul(3n, {h(w)}) : Nat}}:
  Equal.cong(B.Stat, Nat, x => U.load_at(x), {look(w)}, {st(w)}, {lk(w)})

'''
for w in 'ARH':
    L=w.lower()
    s+=f'''def takes_{L}({BASE}) -> {{B.takes_of({look(w)}) == Nat.is_lt({h(w)}, 10n) : Bool}}:
  Equal.cong(B.Stat, Bool, x => B.takes_of(x), {look(w)}, {st(w)}, {lk(w)})

'''
OTH=dict(R='H',H='R')
for w in 'RH':
    x=OTH[w]
    # low: first taker w -> have w <= have x ; high: last giver w -> have x <= have w
    s+=f'''# {w} is the first that takes it: {x} holds no less.
def low_{w.lower()}_or(c: Bool, {BASE}, +e: {FT(w)}, +r: M.Yes(Nat.is_lt({h(w)}, 10n)), +q: {{Nat.is_lt({h(x)}, 10n) == c : Bool}}) -> T.Le({h(w)}, {h(x)}):
  match c:
    case True{{}}:
      key_le({look(w)}, {look(x)}, {h(w)}, {h(x)}, Pu.first_of({PT[w]}, {PS}, {P_}, {CE}, 2n, En.item(o), e, {PT[x]}, S.of_{x.lower()}(g, ua, ur, uh), Equal.trans(Bool, B.takes_of({look(x)}), Nat.is_lt({h(x)}, 10n), True{{}}, takes_{x.lower()}({BA}), q)), key_{w.lower()}({BA}), key_{x.lower()}({BA}))
    case False{{}}:
      A.le_trans({h(w)}, 10n, {h(x)}, A.lt_le({h(w)}, 10n, r), A.le_of_lt_false({h(x)}, 10n, q))

def low_{w.lower()}({BASE}, +e: {FT(w)}, +r: M.Yes(Nat.is_lt({h(w)}, 10n))) -> T.Le({h(w)}, {h(x)}):
  low_{w.lower()}_or(Nat.is_lt({h(x)}, 10n), {BA}, e, r, {{==}})

# {w} is the last that gives it: {x} holds no more.
def high_{w.lower()}_or(c: Bool, {BASE}, +e: {LG(w)}, +q: {{Li.some({h(x)}) == c : Bool}}) -> T.Le({h(x)}, {h(w)}):
  match c:
    case True{{}}:
      key_le({look(x)}, {look(w)}, {h(x)}, {h(w)}, Pu.last_of({PT[w]}, {PS}, {P_}, {CE}, 2n, En.item(o), e, {PT[x]}, S.of_{x.lower()}(g, ua, ur, uh), Equal.trans(Bool, B.gives_of({look(x)}), Li.some({h(x)}), True{{}}, gives_{x.lower()}({BA}), q)), key_{x.lower()}({BA}), key_{w.lower()}({BA}))
    case False{{}}:
      %Equal.sym(Nat, {h(x)}, 0n, none_of({h(x)}, q)) : T.Le(_, {h(w)})
      A.zero_le({h(w)})

def high_{w.lower()}({BASE}, +e: {LG(w)}) -> T.Le({h(x)}, {h(w)}):
  high_{w.lower()}_or(Li.some({h(x)}), {BA}, e, {{==}})

# {w} takes it though A has room: it is empty, and A was used no earlier.
def tie_{w.lower()}(+n: Nat, +ua: Nat, +u: Nat, +z: {{n == 0n : Nat}}, +f: M.No(B.before(B.Stat{{1n, Game.West{{}}, 1n+ua, 0n, False{{}}, True{{}}}}, B.Stat{{{TO[w]}n, Game.{DR[w]}{{}}, 1n+u, Nat.mul(3n, n), Li.some(n), Nat.is_lt(n, 10n)}}))) -> T.Le(ua, u):
  A.le_of_lt_false(u, ua, (%z : M.No(B.before(B.Stat{{1n, Game.West{{}}, 1n+ua, 0n, False{{}}, True{{}}}}, B.Stat{{{TO[w]}n, Game.{DR[w]}{{}}, 1n+u, Nat.mul(3n, _), Li.some(_), Nat.is_lt(_, 10n)}}))
    f))

def past_{w.lower()}_in({BASE}, +q: M.Yes(Nat.is_lt({h("A")}, 10n)), +f: U.Fore({look(w)}, {look("A")})) -> M.Both({{{h(w)} == 0n : Nat}}, T.Le(ua, {US[w]})):
  +f1 = {{(%{lk(w)} : M.No(B.before({look("A")}, _))
    f) : M.No(B.before({look("A")}, {st(w)}))}}
  +f2 = {{(%{lk("A")} : M.No(B.before(_, {st(w)}))
    f1) : M.No(B.before({st("A")}, {st(w)}))}}
  +f3 = {{(%q : M.No(B.before(B.Stat{{1n, Game.West{{}}, 1n+ua, 0n, False{{}}, _}}, {st(w)}))
    f2) : M.No(B.before(B.Stat{{1n, Game.West{{}}, 1n+ua, 0n, False{{}}, True{{}}}}, {st(w)}))}}
  +z1 = {{A.le_zero({h(w)}, key_le({st(w)}, B.Stat{{1n, Game.West{{}}, 1n+ua, 0n, False{{}}, True{{}}}}, {h(w)}, 0n, f3, {{==}}, {{==}})) : {{{h(w)} == 0n : Nat}}}}
  (z1, tie_{w.lower()}({h(w)}, ua, {US[w]}, z1, f3))

def Late_{w}(+o: En.Ore, +z: F.Z, +ua: Nat, +u: Nat) -> Data:
  St.OneOf(T.Le(10n, {h("A")}), M.Both({{{h(w)} == 0n : Nat}}, T.Le(ua, u)))

def past_{w.lower()}_or(c: Bool, {BASE}, +e: {FT(w)}, +q: {{Nat.is_lt({h("A")}, 10n) == c : Bool}}) -> Late_{w}(o, z, ua, {US[w]}):
  match c:
    case True{{}}:
      Inr{{past_{w.lower()}_in({BA}, q, Pu.first_of({PT[w]}, {PS}, {P_}, {CE}, 2n, En.item(o), e, {PT["A"]}, S.of_a(g, ua, ur, uh), Equal.trans(Bool, B.takes_of({look("A")}), Nat.is_lt({h("A")}, 10n), True{{}}, takes_a({BA}), q)))}}
    case False{{}}:
      Inl{{A.le_of_lt_false({h("A")}, 10n, q)}}

def past_{w.lower()}({BASE}, +e: {FT(w)}) -> Late_{w}(o, z, ua, {US[w]}):
  past_{w.lower()}_or(Nat.is_lt({h("A")}, 10n), {BA}, e, {{==}})

'''
# ---------- outcome
ROOM=lambda w:f'M.Yes(Nat.is_lt({h(w)}, 10n))'
s+=f'''# ---- The step ----

# One of the ore less in w.
def drop(o: En.Ore, +p: F.Pot) -> F.Pot:
  match o:
    case En.Coal{{}}:
      F.Pot{{Nat.sub(F.p_coal(p), 1n), F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}}
    case En.Sand{{}}:
      F.Pot{{F.p_coal(p), Nat.sub(F.p_sand(p), 1n), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}}

def shift(+o: En.Ore, +to: F.Who, +from: F.Who, +z: F.Z) -> F.Z:
  F.set_pot(from, drop(o, F.pot(from, z)), Fg.fed(o, to, z))

def moved(+o: En.Ore, x: Way6, +z: F.Z) -> F.Z:
  match x:
    case Keep{{}}:
      z
    case AR{{}}:
      shift(o, F.A{{}}, F.R{{}}, z)
    case AH{{}}:
      shift(o, F.A{{}}, F.H{{}}, z)
    case RH{{}}:
      shift(o, F.R{{}}, F.H{{}}, z)
    case HR{{}}:
      shift(o, F.H{{}}, F.R{{}}, z)

def clock(x: Way6, +now: U32, +full: U32) -> U32:
  match x:
    case Keep{{}}:
      M.lower(now, full)
    case o:
      (now - full : U32)

# When each happens.
def Why(+o: En.Ore, x: Way6, +z: F.Z, +ua: Nat, +ur: Nat, +uh: Nat) -> Data:
  match x:
    case Keep{{}}:
      M.Both(T.Le(10n, {h("A")}), M.Both({{{h("R")} == {h("H")} : Nat}}, M.Both(T.Le(1n, {h("R")}), T.Le(1n+{h("R")}, 10n))))
    case AR{{}}:
      M.Both(T.Le(1n+{h("A")}, 10n), M.Both(T.Le(1n, {h("R")}), T.Le({h("H")}, {h("R")})))
    case AH{{}}:
      M.Both(T.Le(1n+{h("A")}, 10n), M.Both(T.Le(1n, {h("H")}), T.Le({h("R")}, {h("H")})))
    case RH{{}}:
      M.Both(T.Le(1n+{h("R")}, 10n), M.Both(T.Le(1n+{h("R")}, {h("H")}), Late_R(o, z, ua, ur)))
    case HR{{}}:
      M.Both(T.Le(1n+{h("H")}, 10n), M.Both(T.Le(1n+{h("H")}, {h("R")}), Late_H(o, z, ua, uh)))

# How long each has gone unused then.
def Mem(x: Way6, +ua: Nat, +ur: Nat, +uh: Nat, +qa: Nat, +qr: Nat, +qh: Nat) -> Data:
  match x:
    case Keep{{}}:
      St.OneOf(St.OneOf(T.Le(ua, ur), T.Le(ua, uh)), M.Both(T.Le(1n+qr, qa), T.Le(1n+qh, qa)))
    case AR{{}}:
      Unit
    case AH{{}}:
      Unit
    case o:
      M.Both(T.Le(1n+qr, qa), T.Le(1n+qh, qa))

def Did({BASE}, +now: U32, +full: U32, +out: B.Moved) -> Data:
  Sigma<&2, &2, Way6, +x => Sigma<&2, &2, S.Order, +q => Sigma<&2, &2, Nat, +qa => Sigma<&2, &2, Nat, +qr => Sigma<&2, &2, Nat, +qh =>
    M.Both({{out == B.Moved{{B.Lift{{clock(x, now, full), En.item(o), S.trio(q, qa, qr, qh)}}, F.work_at(b, moved(o, x, z), rest)}} : B.Moved}}, M.Both(Why(o, x, z, ua, ur, uh), Mem(x, ua, ur, uh, qa, qr, qh)))>>>>>

# ---- The memory ----

def mem_less(+q: S.Order, +va: Nat, +vr: Nat, +vh: Nat, +hr: T.Le(1n+vr, va), +hh: T.Le(1n+vh, va)) ->
    M.Both(T.Le(1n+B.below(S.trio(q, va, vr, vh), vr), B.below(S.trio(q, va, vr, vh), va)), T.Le(1n+B.below(S.trio(q, va, vr, vh), vh), B.below(S.trio(q, va, vr, vh), va))):
  (S.below_more(S.trio(q, va, vr, vh), 3n, Game.East{{}}, vr, va, hr, S.of_r(q, va, vr, vh)), S.below_more(S.trio(q, va, vr, vh), 5n, Game.North{{}}, vh, va, hh, S.of_h(q, va, vr, vh)))

def mem_or(+q: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, x: {{Nat.is_lt(ur, ua) == True{{}} : Bool}} | {{Nat.is_le(ua, ur) == True{{}} : Bool}}, y: {{Nat.is_lt(uh, ua) == True{{}} : Bool}} | {{Nat.is_le(ua, uh) == True{{}} : Bool}}) ->
    Mem(Keep{{}}, ua, ur, uh, B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ua), B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ur), B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+uh)):
  match x y:
    case Inr{{a}} _:
      Inl{{Inl{{a}}}}
    case Inl{{a}} Inr{{c}}:
      Inl{{Inr{{c}}}}
    case Inl{{a}} Inl{{c}}:
      Inr{{mem_less(q, 1n+ua, 1n+ur, 1n+uh, A.succ_le_of_lt(ur, ua, a), A.succ_le_of_lt(uh, ua, c))}}

'''
from itertools import product
WAY=lambda p,q:f'{p}{q}'
HYP=lambda p,q:f'+fd: {FT(p)}, +ld: {LG(q)}, +tk: M.Yes(B.takes_of({look(p)})), +gv: M.Yes(B.gives_of({look(q)}))'
TKN=lambda p:f'Equal.trans(Bool, Nat.is_lt({h(p)}, 10n), B.takes_of({look(p)}), True{{}}, Equal.sym(Bool, B.takes_of({look(p)}), Nat.is_lt({h(p)}, 10n), takes_{p.lower()}({BA})), tk)'
GVN=lambda q:f'Equal.trans(Bool, Li.some({h(q)}), B.gives_of({look(q)}), True{{}}, Equal.sym(Bool, B.gives_of({look(q)}), Li.some({h(q)}), gives_{q.lower()}({BA})), gv)'
AFT=lambda a,c:f'U.after({PS}, {P_}, {CE}, 2n, En.item(o), {a}, {c})'
s+='# ---- The cases ----\n\n'
for p,q in product('ARH','RH'):
    n=(p+q).lower()
    # numbers
    if p=='A':
        s+=f'''def why_{n}({BASE}, {HYP(p,q)}) -> Why(o, {p+q}{{}}, z, ua, ur, uh):
  (A.succ_le_of_lt({h(p)}, 10n, {TKN(p)}), (one_or({h(q)}, {GVN(q)}), high_{q.lower()}({BA}, ld)))

def keep_{n}({BASE}, +now: U32, +full: U32, {HYP(p,q)}, +ev: M.Yes(Nat.is_eq(U.load_at({look(q)}), U.load_at({look(p)})))) -> Empty:
  not_none({h(q)}, one_or({h(q)}, {GVN(q)}), (%{lk('A')} : M.Yes(Nat.is_eq(Nat.mul(3n, {h(q)}), U.load_at(_)))
    (%load_{q.lower()}({BA}) : M.Yes(Nat.is_eq(_, U.load_at({look('A')})))
      ev)))

'''
        KEPT=lambda qs:f'Empty.absurd(Did({BA}, now, full, out), keep_{n}({BA}, now, full, fd, ld, tk, gv, ev))'
    else:
        MV=f'M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, {h(q)}), Nat.mul(3n, {h(p)}))) || Bool.not(Nat.is_lt({h(q)}, 10n)))'
        s+=f'''def moving_{n}({BASE}, +c: Pu.Moving({PT[p]}, {PT[q]}, {P_}, {CE}, 2n, En.item(o))) -> {MV}:
  %load_{p.lower()}({BA}) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, {h(q)}), _)) || Bool.not(Nat.is_lt({h(q)}, 10n)))
  %load_{q.lower()}({BA}) : M.Yes(Bool.not(Nat.is_eq(_, U.load_at({look(p)}))) || Bool.not(Nat.is_lt({h(q)}, 10n)))
  %takes_{q.lower()}({BA}) : M.Yes(Bool.not(Nat.is_eq(U.load_at({look(q)}), U.load_at({look(p)}))) || Bool.not(_))
  c

'''
        LOW='A.le_refl('+h(p)+')' if p==q else f'low_{p.lower()}({BA}, fd, {TKN(p)})'
        more=f'more_of({h(p)}, {h(q)}, {LOW}, {TKN(p)}, moving_{n}({BA}, c))'
        if p==q:
            s+=f'''def why_{n}({BASE}, {HYP(p,q)}, +c: Pu.Moving({PT[p]}, {PT[q]}, {P_}, {CE}, 2n, En.item(o))) -> Empty:
  A.lt_not_le({h(p)}, {h(p)}, A.lt_of_succ_le({h(p)}, {h(p)}, {more}), A.le_refl({h(p)}))

'''
        else:
            s+=f'''def why_{n}({BASE}, {HYP(p,q)}, +c: Pu.Moving({PT[p]}, {PT[q]}, {P_}, {CE}, 2n, En.item(o))) -> Why(o, {p+q}{{}}, z, ua, ur, uh):
  (A.succ_le_of_lt({h(p)}, 10n, {TKN(p)}), ({more}, past_{p.lower()}({BA}, fd)))

'''
        if p==q:
            x=OTH[p]
            EQ=f'A.le_antisym({h(p)}, {h(x)}, low_{p.lower()}({BA}, fd, {TKN(p)}), high_{p.lower()}({BA}, ld))' # p == x
        else:
            x=q
            EQ=f'''same_three({h(p)}, {h(q)}, (%load_{q.lower()}({BA}) : M.Yes(Nat.is_eq(Nat.mul(3n, {h(p)}), _))
    (%load_{p.lower()}({BA}) : M.Yes(Nat.is_eq(_, U.load_at({look(q)})))
      eq_flip(U.load_at({look(q)}), U.load_at({look(p)}), ev))))'''
        def SY(a,b,t): return t if a=='R' else f'Equal.sym(Nat, {h(a)}, {h(b)}, {t})'
        s+=f'''def full_{n}({BASE}, +one: T.Le(1n, {h(p)}), x: Late_{p}(o, z, ua, {US[p]})) -> T.Le(10n, {h("A")}):
  match x:
    case Inl{{a}}:
      a
    case Inr{{+y}}:
      Empty.absurd(T.Le(10n, {h("A")}), A.false_true((%M.fst({{{h(p)} == 0n : Nat}}, T.Le(ua, {US[p]}), y) : T.Le(1n, _)
        one)))

def keep_{n}({BASE}, {HYP(p,q)}, +ev: M.Yes(Nat.is_eq(U.load_at({look(q)}), U.load_at({look(p)})))) -> Why(o, Keep{{}}, z, ua, ur, uh):
  +e = {{{EQ} : {{{h(p)} == {h(x)} : Nat}}}}
  +q1 = {{one_or({h(q)}, {GVN(q)}) : T.Le(1n, {h(q)})}}
  +r1 = {{A.succ_le_of_lt({h(p)}, 10n, {TKN(p)}) : T.Le(1n+{h(p)}, 10n)}}
'''
        # 1 <= have p
        onep='q1' if p==q else f'(%Equal.sym(Nat, {h(p)}, {h(q)}, e) : T.Le(1n, _)\n    q1)'
        s+=f'  +p1 = {{{onep} : T.Le(1n, {h(p)})}}\n'
        if p=='R':
            s+=f'  (full_{n}({BA}, p1, past_{p.lower()}({BA}, fd)), (e, (p1, r1)))\n\n'
        else:
            s+=f'''  (full_{n}({BA}, p1, past_{p.lower()}({BA}, fd)), (Equal.sym(Nat, {h("H")}, {h("R")}, e), ((%e : T.Le(1n, _)
    p1), (%e : T.Le(1n+_, 10n)
      r1))))

'''
        KEPT=lambda qs:f'''kept_as({BA}, now, full, out, qs, qe, S.after_is(g, t, l, {CE}, En.item(o), None{{}}, None{{}}, ua, ur, uh), oe, keep_{n}({BA}, fd, ld, tk, gv, ev))'''
    # hands
    OUT=f'U.gone({TO[q]}n, En.item(o), now, full, qs, Pu.handed({P_}, k, 2n, En.item(o), {W}, {TO[p]}n, Game.{DR[p]}{{}}))'
    if p!=q:
        s+=f'''def goes_{n}(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +now: U32, +full: U32, +qs: +List<B.Partner>, +r: {{Fg.room(o, F.{p}{{}}, z) == True{{}} : Bool}}) ->
    {{{OUT} == B.Moved{{B.Lift{{(now - full : U32), En.item(o), qs}}, F.work_at(b, moved(o, {p+q}{{}}, z), rest)}} : B.Moved}}:
  match o:
'''
        for c in ('Coal','Sand'):
            HN=f'Pu.handed({P_}, k, 2n, M.{c}{{}}, {W}, {TO[p]}n, Game.{DR[p]}{{}})'
            s+=f'''    case En.{c}{{}}:
      %Equal.sym(B.Work, {HN}, F.work_at(b, Fg.fed(En.{c}{{}}, F.{p}{{}}, z), rest), Fg.six_{c.lower()}_{p.lower()}_hands(t, l, b, k, rest, z, r)) :
        {{U.gone({TO[q]}n, M.{c}{{}}, now, full, qs, _) == B.Moved{{B.Lift{{(now - full : U32), M.{c}{{}}, qs}}, F.work_at(b, moved(En.{c}{{}}, {p+q}{{}}, z), rest)}} : B.Moved}}
      {{==}}
'''
        s+='\n'
        X=f'Some{{{TO[q]}n}}, Some{{{TO[p]}n}}'
        va='1n+ua' if p!='A' else '0n'; vr='0n' if 'R' in p+q else '1n+ur'; vh='0n' if 'H' in p+q else '1n+uh'
        TR=lambda g_:f'S.trio({g_}, {va}, {vr}, {vh})'
        mem='Unit{}' if p=='A' else f'mem_less(q, {va}, 0n, 0n, A.zero_le(ua), A.zero_le(ua))'
        s+=f'''def went_{n}({BASE}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +qe: {{qs == {AFT(f"Some{{{TO[q]}n}}",f"Some{{{TO[p]}n}}")} : +List<B.Partner>}},
  a: S.After({X}, ua, ur, uh, {AFT(f"Some{{{TO[q]}n}}",f"Some{{{TO[p]}n}}")}), +oe: {{out == {OUT} : B.Moved}}, +r: {{Fg.room(o, F.{p}{{}}, z) == True{{}} : Bool}}, +y: Why(o, {p+q}{{}}, z, ua, ur, uh)) -> Did({BA}, now, full, out):
  (+q, +ae) = a
  +qf = {{Equal.trans(+List<B.Partner>, qs, {AFT(f"Some{{{TO[q]}n}}",f"Some{{{TO[p]}n}}")}, S.ranked(q, {TR("q")}, {va}, {vr}, {vh}), qe, ae) : {{qs == S.ranked(q, {TR("q")}, {va}, {vr}, {vh}) : +List<B.Partner>}}}}
  ({p+q}{{}}, (q, (B.below({TR("q")}, {va}), (B.below({TR("q")}, {vr}), (B.below({TR("q")}, {vh}), ((%qf : {{out == B.Moved{{B.Lift{{(now - full : U32), En.item(o), _}}, F.work_at(b, moved(o, {p+q}{{}}, z), rest)}} : B.Moved}}
    Equal.trans(B.Moved, out, {OUT}, B.Moved{{B.Lift{{(now - full : U32), En.item(o), qs}}, F.work_at(b, moved(o, {p+q}{{}}, z), rest)}}, oe, goes_{n}(o, t, l, b, k, z, rest, now, full, qs, r))), (y, {mem})))))))

'''
        WENT=f'went_{n}({BA}, now, full, out, qs, qe, S.after_is(g, t, l, {CE}, En.item(o), {X}, ua, ur, uh), oe, {TKN(p)}, why_{n}({BA}, fd, ld, tk, gv{"" if p=="A" else ", c"}))'
    else:
        WENT=f'Empty.absurd(Did({BA}, now, full, out), why_{n}({BA}, fd, ld, tk, gv, c))'
    s+=f'''def case_{n}({BASE}, +now: U32, +full: U32, +out: B.Moved, {HYP(p,q)}, +qs: +List<B.Partner>,
  how: ({{qs == {AFT("None{}","None{}")} : +List<B.Partner>}} & U.Kept({PT[p]}, {PT[q]}, {P_}, 2n, En.item(o), {W}, now, full, qs, out)) |
    ({{qs == {AFT(f"Some{{{TO[q]}n}}",f"Some{{{TO[p]}n}}")} : +List<B.Partner>}} & (Pu.Moving({PT[p]}, {PT[q]}, {P_}, {CE}, 2n, En.item(o)) & Pu.Went({PT[p]}, {PT[q]}, {P_}, k, 2n, En.item(o), {W}, now, full, qs, out)))) -> Did({BA}, now, full, out):
  match how:
    case Inl{{y}}:
      (+qe, y1) = y
      (+ev, y2) = y1
      (tq, oe) = y2
      {KEPT('qs')}
    case Inr{{y}}:
      (+qe, y1) = y
      (c, oe) = y1
      {WENT}

'''
KA=f'''def kept_as({BASE}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +qe: {{qs == {AFT("None{}","None{}")} : +List<B.Partner>}}, a: S.After(None{{}}, None{{}}, ua, ur, uh, {AFT("None{}","None{}")}),
  +oe: {{out == B.Moved{{B.Lift{{M.lower(now, full), En.item(o), qs}}, {W}}} : B.Moved}}, +y: Why(o, Keep{{}}, z, ua, ur, uh)) -> Did({BA}, now, full, out):
  (+q, +ae) = a
  +qf = {{Equal.trans(+List<B.Partner>, qs, {AFT("None{}","None{}")}, S.ranked(q, S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ua, 1n+ur, 1n+uh), qe, ae) : {{qs == S.ranked(q, S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ua, 1n+ur, 1n+uh) : +List<B.Partner>}}}}
  (Keep{{}}, (q, (B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ua), (B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ur), (B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+uh),
    ((%qf : {{out == B.Moved{{B.Lift{{M.lower(now, full), En.item(o), _}}, {W}}} : B.Moved}}
      oe), (y, mem_or(q, ua, ur, uh, A.lt_or_ge(ur, ua), A.lt_or_ge(uh, ua)))))))))

'''
s=s.replace('# ---- The cases ----\n\n','# ---- The cases ----\n\n'+KA)
# dispatch
s+='''# ---- Who it is ----

def Who3(+ua: Nat, +ur: Nat, +uh: Nat, +p: B.Partner) -> Data:
  St.OneOf({p == S.pa(ua) : B.Partner}, St.OneOf({p == S.pr(ur) : B.Partner}, {p == S.ph(uh) : B.Partner}))

def who3(g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +p: B.Partner, m: U.Of(p, S.trio(g, ua, ur, uh))) -> Who3(ua, ur, uh, p):
  match g m:
'''
ix='ARH'
SH={'A':'Inl{@}','R':'Inr{Inl{@}}','H':'Inr{Inr{@}}'}
for o in ['ARH','AHR','RAH','RHA','HAR','HRA']:
    for i,c in enumerate(o):
        pat='Inr{'*i+'Inl{e}'+'}'*i
        s+=f'    case S.{o}{{}} {pat}:\n      '+SH[c].replace('@',f'Equal.sym(B.Partner, {PT[c]}, p, e)')+'\n'
    s+=f'    case S.{o}{{}} Inr{{Inr{{Inr{{e}}}}}}:\n      Empty.absurd(Who3(ua, ur, uh, p), e)\n'
FDg=lambda P,Q:(f'+fd: {{B.first_taker({SO}) == Some{{U.look({P_}, {CE}, 2n, En.item(o), {P})}} : Maybe<&2, B.Stat>}}, +ld: {{B.last_giver({SO}) == Some{{U.look({P_}, {CE}, 2n, En.item(o), {Q})}} : Maybe<&2, B.Stat>}}, '
  f'+tk: M.Yes(B.takes_of(U.look({P_}, {CE}, 2n, En.item(o), {P}))), +gv: M.Yes(B.gives_of(U.look({P_}, {CE}, 2n, En.item(o), {Q})))')
HOW=lambda P,Q:(f'({{qs == {AFT("None{}","None{}")} : +List<B.Partner>}} & U.Kept({P}, {Q}, {P_}, 2n, En.item(o), {W}, now, full, qs, out)) |\n'
  f'    ({{qs == {AFT(f"Some{{U.partner_to({Q})}}",f"Some{{U.partner_to({P})}}")} : +List<B.Partner>}} & (Pu.Moving({P}, {Q}, {P_}, {CE}, 2n, En.item(o)) & Pu.Went({P}, {Q}, {P_}, k, 2n, En.item(o), {W}, now, full, qs, out)))')
REST=lambda P,Q:f'({FDg(P,Q)})'
# type of remaining goal as function of p,q: package as one Type
s+=f'''
def Step({BASE}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, +q: B.Partner) -> Type:
  (Pu.Found(p, q, {PS}, {P_}, {CE}, 2n, En.item(o)) & (M.Yes(B.takes_of(U.look({P_}, {CE}, 2n, En.item(o), p))) & M.Yes(B.gives_of(U.look({P_}, {CE}, 2n, En.item(o), q))))) &
    ({HOW("p","q")})

'''
for p,q in product('ARH','RH'):
    n=(p+q).lower()
    s+=f'''def open_{n}({BASE}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, x: Step({BA}, now, full, out, qs, {PT[p]}, {PT[q]})) -> Did({BA}, now, full, out):
  (x1, how) = x
  (+fo, x2) = x1
  (tk, gv) = x2
  case_{n}({BA}, now, full, out, M.fst({FT(p)}, {LG(q)}, fo), M.snd({FT(p)}, {LG(q)}, fo), tk, gv, qs, how)

'''
s+=f'''def no_giver({BASE}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, x: Step({BA}, now, full, out, qs, p, S.pa(ua))) -> Empty:
  (x1, how) = x
  (fo, x2) = x1
  (tk, gv) = x2
  A.false_true((%{lk("A")} : M.Yes(B.gives_of(_))
    gv))

'''
for p in 'ARH':
    s+=f'''def giver_{p.lower()}({BASE}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +q: B.Partner, w: Who3(ua, ur, uh, q), x: Step({BA}, now, full, out, qs, {PT[p]}, q)) -> Did({BA}, now, full, out):
  match w:
    case Inl{{+e}}:
      Empty.absurd(Did({BA}, now, full, out), no_giver({BA}, now, full, out, qs, {PT[p]}, (%e : Step({BA}, now, full, out, qs, {PT[p]}, _)
        x)))
    case Inr{{Inl{{+e}}}}:
      open_{p.lower()}r({BA}, now, full, out, qs, (%e : Step({BA}, now, full, out, qs, {PT[p]}, _)
        x))
    case Inr{{Inr{{+e}}}}:
      open_{p.lower()}h({BA}, now, full, out, qs, (%e : Step({BA}, now, full, out, qs, {PT[p]}, _)
        x))

'''
s+=f'''def taker({BASE}, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, +q: B.Partner, v: Who3(ua, ur, uh, p), w: Who3(ua, ur, uh, q), x: Step({BA}, now, full, out, qs, p, q)) -> Did({BA}, now, full, out):
  match v:
'''
for p,pat in (('A','Inl{+e}'),('R','Inr{Inl{+e}}'),('H','Inr{Inr{+e}}')):
    s+=f'''    case {pat}:
      giver_{p.lower()}({BA}, now, full, out, qs, q, w, (%e : Step({BA}, now, full, out, qs, _, q)
        x))
'''
s+=f'''
law six_ore:
'''+''.join(f'  for {a}\n' for a in BASE.split(', '))+f'''  for +now: U32
  for +full: U32
  for +out: B.Moved
  for x: Pu.Pulled({PS}, {P_}, k, 2n, En.item(o), {W}, now, full, out)
  Did({BA}, now, full, out)

def six_ore({BA}, now, full, out, x):
  (+p, x1) = x
  (+q, x2) = x1
  (+qs, x3) = x2
  (of, x4) = x3
  (op, oq) = of
  (ta, x5) = x4
  (fo, how) = x5
  taker({BA}, now, full, out, qs, p, q, who3(g, ua, ur, uh, p, op), who3(g, ua, ur, uh, q, oq), ((fo, ta), how))
'''
s=s.replace('#LAWEND','')
open('model/FiveSixGo.bend','w').write(s)
