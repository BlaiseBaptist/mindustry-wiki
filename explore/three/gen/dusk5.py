#!/usr/bin/env python3
"""Writes model/FiveDusk.bend: from the end of a tick of FiveBelt.five() to the start of the next one."""
import sys; sys.dont_write_bytecode=True
from facts5 import F_,N,AT,PLACES,P,PROJ
out=[];w=out.append
C=lambda **k:'Ff.Core{'+', '.join(k.get(a,a) for a in N)+'}'
VARS=', '.join(f'+{a}: {t}' for a,t in F_); ARGS=', '.join(N)
Z=', '.join(PROJ[a] for a in N)
CNT=lambda d,i:f'L.count({d}, {i}n)'
w('''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveCoal.bend as Co
import ./FiveFacts.bend as Ff
import ./FiveLanes.bend as Fl
import ./FiveOpen.bend as Op
import ./FiveOrder.bend as Od
import ./FiveSilica.bend as Sa
import ./FiveSilicaMore.bend as Sm
import ./FiveState.bend as F
import ./FiveTurn.bend as Tn
import ./Law.bend as L
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# From the end of a tick of the print with five smelters to the start of the
# next one: what FiveFacts.bend says stays true. Written by explore/three/gen/dusk5.py.

# What doesn't change in a run: the timing, the luck, the measures of the slow and the fast belts.
type Fix is Data:
  Fix{t: M.Timing, l: B.Luck, q: Fl.Gear, d: Co.Gear}
''')
for a,t in (('t','M.Timing'),('l','B.Luck'),('q','Fl.Gear'),('d','Co.Gear')):
    w(f'\ndef f_{a}(x: Fix) -> {t}:\n  match x:\n    case Fix{{t, l, q, d}}:\n      {a}\n')
w('''
def Firm(+f: Fix) -> Data:
  M.Both(Fl.Fit(f_q(f)), M.Both(Op.Room(f_q(f)), M.Both(Co.Fit(f_d(f)), T.Le(Nat.add(Nat.mul(7n, Co.d_v(f_d(f))), T.val(Co.d_g(f_d(f)))), T.val(Co.d_o(f_d(f)))))))

# The tick after the one with number c.
def env(+f: Fix, +b: F.Beat, +c: Nat) -> Ff.Env:
  Ff.Env{f_t(f), f_l(f), b, B.tick_of(B.later(c), F.had_of(b)), Sm.fire_next(Tn.phi_of(c)), Sm.phi_next(Tn.phi_of(c)), f_q(f), f_d(f)}

def gear(+f: Fix, +b: F.Beat, +c: Nat, fm: Firm(f), +h: T.Le(c, 19n)) -> Ff.Gear(env(f, b, c)):
  (fq, r) = fm
  (ro, r2) = r
  (fd, seven) = r2
  (fq, (ro, (fd, (M.fst({B.fire_of(B.tick_of(B.later(c), F.had_of(b))) == Sm.fire_next(Tn.phi_of(c)) : Bool}, M.Both({Sm.phi_next(Tn.phi_of(c)) == Tn.phi_of(B.later(c)) : Nat}, T.Le(B.later(c), 19n)), Tn.clock_on(c, F.had_of(b), h)), {==}))))

# The print at the start of a tick.
def unseen(+k: F.Tank) -> F.Tank:
  F.Tank{F.k_n(k), F.k_take(k), F.k_turn(k), False{}}

def clean(+z: F.Z) -> F.Z:
  F.Z{F.z_a(z), F.z_r(z), F.z_h(z), F.z_l(z), F.z_e(z), F.z_p(z), unseen(F.z_y(z)), F.z_k(z), F.z_c(z), F.z_j(z), F.z_i(z), F.z_u(z), F.z_v(z), F.z_fj(z), F.z_fi(z), F.z_fg(z), F.z_n1(z), F.z_n2(z), Nil{}, 0n}

# What is known between two ticks. c: the number of the last tick, b: the beat of the next one.
def Dawn(+f: Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>) -> Data:
  M.Both(T.Le(c, 19n), M.Both(Ff.Facts(env(f, b, c), Ff.core(clean(z)), Nil{}, todo), {F.s_low(F.z_k(z)) == Dr.lowest(F.s_load(F.z_k(z))) : U32}))

def low_now(+s: F.Strip, h: Ff.Late(s, 0n)) -> {F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}:
  match h:
    case Inl{a}:
      Empty.absurd({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, A.false_true(a))
    case Inr{b}:
      b

def up_is(b: Bool, +x: Nat, +y: Nat, +e: {y == x : Nat}, +h: {Nat.add(M.ones(b), x) == 1n : Nat}) -> {Sm.up(b) == y : Nat}:
  match b:
    case True{}:
      Equal.sym(Nat, y, 0n, Equal.trans(Nat, y, x, 0n, e, Equal.cong(Nat, Nat, n => A.pred(n), 1n+x, 1n, h)))
    case False{}:
      Equal.sym(Nat, y, 1n, Equal.trans(Nat, y, x, 1n, e, h))

# ---- The order, for one block ----
''')
pl=f'Ff.places({C()})'
for k,(i,s) in enumerate(PLACES):
    if i not in (0,3,5,7,9,14,6,15,16,13): continue
    sl='0n' if s is None else f'Ff.idle({s})'
    pat=''; 
    body=''
    prev='h'
    for q in range(k+1):
        body+=f'  (e{q}, h{q}) = {prev}\n'; prev=f'h{q}'
    w(f'\ndef at{i}({VARS}, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord({pl}, todo, done)) -> {{Nat.add({sl}, Nat.add({CNT("todo",i)}, {CNT("done",i)})) == 1n : Nat}}:\n{body}  e{k}\n')
SN=lambda v,t:'Sa.Sn{'+', '.join(N[:18]+v+t)+'}'
C2=C(ys='False{}')
E='env(f, b, c)'; E2='env(f, F.after(b), B.later(c))'
hs=[('od',f'Od.Ord({pl}, Nil{{}}, done)'),('hsi',f'Sa.Facts(f_t(f), Sm.fire_next(Tn.phi_of(c)), Sm.phi_next(Tn.phi_of(c)), f_q(f), Ff.sn({C()}, done, Nil{{}}))'),('ka','Ff.Kay(f_d(f), sk)'),('ar','Ff.Arms(u, v)'),('lq','Ff.Late(sk, 0n)'),('kn','Od.Only(Ff.names(), done)')]
PH='Sm.phi_next(Tn.phi_of(c))'
fin='SA'
# silicon
t='hsi'
v=[CNT('done',AT[x]) for x in P]
S0=f'f_t(f), Sm.fire_next(Tn.phi_of(c)), {PH}, f_q(f)'
base='hsi'
for n in range(5):   # replace v[n] by 1n, inside out: v[0..n-1] already 1
    vv=['1n']*n+['_']+v[n+1:]
    base=f'(%at{AT[P[n]]}({ARGS}, Nil{{}}, done, od) : Sa.Facts({S0}, {SN(vv,["0n"]*3)})\n      {base})'
da=f'Sm.dawn({S0}, {", ".join(N[:18])}, 1n, 1n, 1n, 1n, 1n, 0n, 0n, 0n, {base})'
UP=lambda s:f'Sm.up(Nat.is_eq(F.s_nap({s}), 60n))'
cur=[UP('sc'),UP('sj'),UP('si')]
S1=lambda ph:f'f_t(f), Sm.fire_next({ph}), Sm.phi_next({ph}), f_q(f)'
da=f'(%M.fst({{{PH} == Tn.phi_of(B.later(c)) : Nat}}, T.Le(B.later(c), 19n), ck) : Sa.Facts({S1("_")}, {SN(["0n"]*5,cur)})\n      {da})'
for n,(s,i) in enumerate((('sc',6),('sj',15),('si',16))):
    tt=[CNT('Tn.back(done)',k) for k in (6,15,16)][:n]+['_']+cur[n+1:]
    da=f'(%up_is(Nat.is_eq(F.s_nap({s}), 60n), {CNT("done",i)}, {CNT("Tn.back(done)",i)}, Tn.count_back(done, {i}n), at{i}({ARGS}, Nil{{}}, done, od)) : Sa.Facts({S1("Tn.phi_of(B.later(c))")}, {SN(["0n"]*5,tt)})\n      {da})'
w(f'''
# ---- The facts ----

def turn_in(+f: Fix, +b: F.Beat, +c: Nat, {VARS}, +done: +List<Nat>, +ck: M.Both({{{PH} == Tn.phi_of(B.later(c)) : Nat}}, T.Le(B.later(c), 19n)), {", ".join(f"+{a}: {t}" for a,t in hs)}) -> Ff.Facts({E2}, {C2}, Nil{{}}, Tn.back(done)):
  (Tn.ord_back({pl}, done, od), (Od.only_back(done, Nil{{}}, Ff.places({C2}), Tn.only_named(done, {C2}, kn), Unit{{}}), ({da},
    (ka, (ar, ({{==}}, (Inr{{low_now(sk, lq)}}, Unit{{}})))))))

def seen_by(b: Bool, +n: Nat, +e: {{M.ones(b) == n : Nat}}, +h: {{n == 1n : Nat}}) -> {{b == True{{}} : Bool}}:
  match b:
    case True{{}}:
      {{==}}
    case False{{}}:
      Empty.absurd({{False{{}} == True{{}} : Bool}}, A.false_true(A.le_of_eq(1n, 0n, Equal.sym(Nat, 0n, 1n, Equal.trans(Nat, 0n, n, 1n, e, h)))))

def Turned(+f: Fix, +b: F.Beat, +c: Nat, +done: +List<Nat>, {VARS}) -> Data:
  M.Both(Ff.Facts({E2}, {C2}, Nil{{}}, Tn.back(done)), M.Both({{F.s_low(sk) == Dr.lowest(F.s_load(sk)) : U32}}, {{ys == True{{}} : Bool}}))

def turned(+f: Fix, +b: F.Beat, +c: Nat, +done: +List<Nat>, {VARS}, +h: T.Le(c, 19n), fa: Ff.Facts({E}, {C()}, done, Nil{{}})) -> Turned(f, b, c, done, {ARGS}):
  (+od, r1) = fa
  (on, r2) = r1
  (+hsi, r3) = r2
  (+ka, r4) = r3
  (+ar, r5) = r4
  (+yq, r6) = r5
  (+lq, kn) = r6
  (turn_in(f, b, c, {ARGS}, done, M.snd({{B.fire_of(B.tick_of(B.later(c), F.had_of(b))) == Sm.fire_next(Tn.phi_of(c)) : Bool}}, M.Both({{{PH} == Tn.phi_of(B.later(c)) : Nat}}, T.Le(B.later(c), 19n)), Tn.clock_on(c, F.had_of(b), h)), od, hsi, ka, ar, lq, kn),
    (low_now(sk, lq), seen_by(ys, {CNT("done",14)}, yq, at14({ARGS}, Nil{{}}, done, od))))

def Night(+f: Fix, +b: F.Beat, +c: Nat, +z: F.Z) -> Data:
  M.Both(Dawn(f, F.after(b), B.later(c), z, Tn.back(F.z_done(z))), {{F.k_seen(F.z_y(z)) == True{{}} : Bool}})

def later_low(+f: Fix, +b: F.Beat, +c: Nat, +h: T.Le(c, 19n)) -> T.Le(B.later(c), 19n):
  M.snd({{{PH} == Tn.phi_of(B.later(c)) : Nat}}, T.Le(B.later(c), 19n), M.snd({{B.fire_of(B.tick_of(B.later(c), F.had_of(b))) == Sm.fire_next(Tn.phi_of(c)) : Bool}}, M.Both({{{PH} == Tn.phi_of(B.later(c)) : Nat}}, T.Le(B.later(c), 19n)), Tn.clock_on(c, F.had_of(b), h)))

def night_of(+f: Fix, +b: F.Beat, +c: Nat, +z: F.Z, +h: T.Le(c, 19n), t: Turned(f, b, c, F.z_done(z), {Z})) -> Night(f, b, c, z):
  (a, r) = t
  (l, s) = r
  ((later_low(f, b, c, h), (a, l)), s)

# The end of a tick is the start of the next one.
law night:
  for +f: Fix
  for +b: F.Beat
  for +c: Nat
  for +z: F.Z
  for +h: T.Le(c, 19n)
  for fa: Ff.Facts({E}, Ff.core(z), F.z_done(z), Nil{{}})
  Night(f, b, c, z)

def night(f, b, c, z, h, fa):
  night_of(f, b, c, z, h, turned(f, b, c, F.z_done(z), {Z}, h, fa))

# ---- The cells ----

def link_same(+b: F.Beat, +k: F.Tank, +h: {{F.k_seen(k) == True{{}} : Bool}}) -> {{F.link_cell(F.after(b), unseen(k)) == F.link_cell(b, k) : B.Cell}}:
  %Equal.sym(Bool, F.k_seen(k), True{{}}, h) : {{F.link_cell(F.after(b), unseen(k)) == F.link_at(F.now_of(_, b), k) : B.Cell}}
  {{==}}

def with_link(+z: F.Z, +x: B.Cell) -> +List<B.Cell>:
  [F.smelt(F.z_a(z)), F.flips(F.z_fj(z)), F.lift_of(F.z_u(z)), F.smelt(F.z_r(z)), B.Still{{}}, F.smelt(F.z_h(z)), F.belt_of(F.z_c(z)), F.smelt(F.z_l(z)), F.lift_of(F.z_v(z)), F.smelt(F.z_e(z)), F.flips(F.z_fi(z)), F.flips(F.z_fg(z)),
   F.end_cell(F.z_p(z)), F.belt_of(F.z_k(z)), x, F.belt_of(F.z_j(z)), F.belt_of(F.z_i(z)), F.bare(F.z_n1(z)), F.bare(F.z_n2(z)), B.Still{{}}, B.Still{{}}, B.Still{{}}]

# The start of a tick has the cells of the end of the last one.
def cells_same(+b: F.Beat, +z: F.Z, +h: {{F.k_seen(F.z_y(z)) == True{{}} : Bool}}) -> {{F.cells(F.after(b), clean(z)) == F.cells(b, z) : +List<B.Cell>}}:
  Equal.cong(B.Cell, +List<B.Cell>, x => with_link(z, x), F.link_cell(F.after(b), unseen(F.z_y(z))), F.link_cell(b, F.z_y(z)), link_same(b, F.z_y(z), h))
''')
open('model/FiveDusk.bend','w').write(''.join(out))
