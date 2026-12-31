#!/usr/bin/env python3
"""Writes model/FiveCooks.bend: a visit of a smelter keeps what FiveFacts.bend says of the tick."""
from facts5 import F_,N,AT,PROJ,P
IMP='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FiveCook.bend as Ck
import ./FiveFacts.bend as Ff
import ./FiveHold.bend as Ho
import ./FiveHoldMore.bend as Hm
import ./FiveLanes.bend as Fl
import ./FiveMoves.bend as Fm
import ./FiveOpen.bend as Op
import ./FiveOrder.bend as Od
import ./FiveOven.bend as Ov
import ./FiveSilica.bend as Sa
import ./FiveSilicaMore.bend as Sm
import ./FiveSilicon.bend as Sil
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T
'''
CNT=lambda d,i:f'L.count({d}, {i}n)'
VARS=', '.join(f'+{a}: {t}' for a,t in F_); ARGS=', '.join(N)
C=lambda **k:'Ff.Core{'+', '.join(k.get(a,a) for a in N)+'}'
Z=', '.join(PROJ[a] for a in N)
STRIP=dict(a=('sj','Jay',15),l=('si','Eye',16),h=('si','Eye',16),e=('sc','Cee',6),r=('sc','Cee',6))
K=['ca','cr','ch','cl','ce','zr','half','share','edge','lc','lj','li']
GEAR='+gear: Ff.Gear(e)'
TURN='+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>'
def main():
    out=[];w=out.append
    w(IMP+'''
# A visit of a smelter keeps what FiveFacts.bend says of the tick: laws turn_l,
# turn_h, turn_a, turn_e and turn_r. Written by explore/three/gen/turns5.py.

def fit_of(+e: Ff.Env, h: Ff.Gear(e)) -> Fl.Fit(Ff.e_q(e)):
  (a, r) = h
  a

def fire_is(+e: Ff.Env, h: Ff.Gear(e)) -> {B.fire_of(Ff.e_k(e)) == Ff.e_fire(e) : Bool}:
  (a, (b, (c, (d, r)))) = h
  d

def warm_is(+e: Ff.Env, h: Ff.Gear(e)) -> {B.warm_of(Ff.e_k(e)) == F.had_of(Ff.e_b(e)) : Bool}:
  (a, (b, (c, (d, r)))) = h
  r

# One more visit on the record.
def filled_many(+q: Fl.Gear, +w: Fm.Src, n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: Fl.Filled(q, w, n, s0, s, woke)) -> {Dr.many(F.s_due(s)) == Nat.add(n, Dr.many(F.s_due(s0))) : Nat}:
  match n:
    case 0n:
      (e, r) = h
      Equal.cong(F.Strip, Nat, x => Dr.many(F.s_due(x)), s, s0, e)
    case 1n++m:
      (a, r) = h
      (b, r2) = r
      b

def add(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +ms: +List<Ff.Mark>, +rest: +List<Nat>, +ev: Ff.Ev, +todo: +List<Nat>, +w: B.Work, +eq: {w == F.work_at(Ff.e_b(e), Ff.after(e, ev, z), todo) : B.Work}, +fa: Ff.Facts(e, Ff.core(Ff.after(e, ev, z)), F.z_done(Ff.after(e, ev, z)), todo),
  +fu: Ff.Fuel(n, Ff.core(Ff.after(e, ev, z)), todo), +dz: Ff.Does(e, ev, z), +fr: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +ru: M.Both(Ff.Facts(e, Ff.core(z), F.z_done(z), Con{Ff.at(ev), rest}), Ff.Runs(e, ms, z0, z))) -> Ff.Holds(e, n, z0, w):
  (Ff.after(e, ev, z), (todo, (Con{Ff.Mark{ev, z}, ms}, (eq, (fa, (fu, ({==}, (dz, (fr, ((rest, M.fst(Ff.Facts(e, Ff.core(z), F.z_done(z), Con{Ff.at(ev), rest}), Ff.Runs(e, ms, z0, z), ru)), M.snd(Ff.Facts(e, Ff.core(z), F.z_done(z), Con{Ff.at(ev), rest}), Ff.Runs(e, ms, z0, z), ru)))))))))))

def new_of(+e: Ff.Env, +c: Ff.Core, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +l: M.Yes(Od.listed(Ff.places(c), i)), h: Ff.Facts(e, c, done, Con{i, rest})) -> {L.count(done, i) == 0n : Nat}:
  (+od, r) = h
  Ho.fresh(Ff.places(c), i, rest, done, od, l)

def put_or(n: Nat, +q: Fl.Gear, +w: Fm.Src, +s0: F.Strip, +s: F.Strip, +woke: Bool, +h: Fl.Filled(q, w, n, s0, s, woke)) -> St.OneOf(M.Both({s == s0 : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(s0) : Bool})):
  match n:
    case 0n:
      Inl{h}
    case 1n+m:
      Inr{Fl.more_awake(q, w, 1n+m, s0, s, woke, h)}

def ready_lt(+m: Nat, +h: T.Le(m, 3n)) -> {Nat.is_lt(m, 10n) == True{} : Bool}:
  A.lt_of_succ_le(m, 10n, A.le_trans(1n+m, 4n, 10n, h, {==}))

def and_true(b: Bool, +c: Bool, +h: {c == True{} : Bool}) -> {(True{} && (b && c)) == b : Bool}:
  match b:
    case True{}:
      h
    case False{}:
      {==}

def ready_is(+k: B.Tick, +b: Bool, +m: Nat, +a: {B.warm_of(k) == b : Bool}, +h: T.Le(m, 3n)) -> {(True{} && (B.warm_of(k) && Nat.is_lt(m, 10n))) == b : Bool}:
  %Equal.sym(Bool, B.warm_of(k), b, a) : {(True{} && (_ && Nat.is_lt(m, 10n))) == b : Bool}
  and_true(b, Nat.is_lt(m, 10n), ready_lt(m, h))


# ---- The steps of a craft and the silicon ----

def down_less(t: M.Timing, +left: Nat, +l: Nat, +h: Ck.Down(t, left, l)) -> T.Le(left, 1n+l):
  match t:
    case M.Nominal{}:
      A.le_of_eq(left, 1n+l, h)
    case M.Float{}:
      down_or(left, l, h)

def less_steps(+sum: Nat, +made: Nat, +left: Nat, +l: Nat, +a: {sum == made : Nat}, +b: T.Le(left, 1n+l)) -> T.Le(Nat.add(Nat.mul(40n, sum), left), Nat.add(Nat.mul(40n, made), 1n+l)):
  %Equal.sym(Nat, sum, made, a) : T.Le(Nat.add(Nat.mul(40n, _), left), Nat.add(Nat.mul(40n, made), 1n+l))
  A.add_le_add_l(Nat.mul(40n, made), left, 1n+l, b)

def end_steps(+sum: Nat, +made: Nat, +left: Nat, +l: Nat, +a: {sum == 1n+made : Nat}, +b: {left == 0n : Nat}, +c: {l == 39n : Nat}) -> T.Le(Nat.add(Nat.mul(40n, sum), left), Nat.add(Nat.mul(40n, made), 1n+l)):
  %Equal.sym(Nat, sum, 1n+made, a) : T.Le(Nat.add(Nat.mul(40n, _), left), Nat.add(Nat.mul(40n, made), 1n+l))
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{1n}, T.V{2n}}}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.K{39n}, T.V{2n}}], [made, left, l], (A.le_of_eq(left, 0n, b), (A.le_of_eq(39n, l, Equal.sym(Nat, l, 39n, c)), Unit{})), {==})

# Either no silicon is made, or a craft ends.
def Yields(+made: Nat, +left: Nat, +sum: Nat, +l: Nat) -> Data:
  St.OneOf(M.Both({sum == made : Nat}, T.Le(left, 1n+l)), M.Both({sum == 1n+made : Nat}, M.Both({left == 0n : Nat}, {l == 39n : Nat})))

def yields(+t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, h: Ck.Did(t, ready, coal, sand, made, left, p, a, s, sum, l, q, d)) -> Yields(made, left, sum, l):
  match h:
    case Inl{x}:
      (x1, (x2, (x3, (+x4, (x5, (x6, x7)))))) = x
      Inl{(x5, A.le_trans(left, l, 1n+l, A.le_of_eq(left, l, Equal.sym(Nat, l, left, x4)), A.le_succ(l)))}
    case Inr{Inl{x}}:
      (x1, (x2, (x3, (+x4, (x5, x6))))) = x
      Inl{(x5, down_less(t, left, l, x4))}
    case Inr{Inr{x}}:
      (x1, (x2, (x3, (x4, (x5, x6))))) = x
      Inr{(x5, x4)}

def yield_work(+made: Nat, +left: Nat, +sum: Nat, +l: Nat, h: Yields(made, left, sum, l)) -> T.Le(Nat.add(Nat.mul(40n, sum), left), Nat.add(Nat.mul(40n, made), 1n+l)):
  match h:
    case Inl{(a, b)}:
      less_steps(sum, made, left, l, a, b)
    case Inr{(a, y)}:
      (b, c) = y
      end_steps(sum, made, left, l, a, b, c)
'''.replace('def down_less(','''def down_or(+left: Nat, +l: Nat, h: St.OneOf({left == 1n+l : Nat}, M.Both({left == 0n : Nat}, {l == 0n : Nat}))) -> T.Le(left, 1n+l):
  match h:
    case Inl{x}:
      A.le_of_eq(left, 1n+l, x)
    case Inr{(x, y)}:
      A.le_trans(left, 0n, 1n+l, A.le_of_eq(left, 0n, x), {==})

def down_less(''',1))
    # what a smelter needs before a visit
    V5={x:CNT('done',AT[x]) for x in P}
    over={f'v{x}':V5[x] for x in P}; over.update(tc=CNT('todo',6),tj=CNT('todo',15),ti=CNT('todo',16))
    HS='Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e)'
    SNF=', '.join(N[:18]+[V5[x] for x in P]+[CNT('todo',6),CNT('todo',15),CNT('todo',16)])
    w('\n# ---- What the facts say of one smelter ----\n')
    w(f'''
def silica(+e: Ff.Env, +c: Ff.Core, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Facts(e, c, done, todo)) -> Sa.Facts({HS}, Ff.sn(c, done, todo)):
  (a, (b, (c1, r))) = h
  c1

def order(+e: Ff.Env, +c: Ff.Core, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Facts(e, c, done, todo)) -> Od.Ord(Ff.places(c), todo, done):
  (a, r) = h
  a

def seen_most(+e: Ff.Env, {VARS}, +done: +List<Nat>, +todo: +List<Nat>, +i: Nat, +l: M.Yes(Od.listed(Ff.places({C()}), i)), +h: Ff.Facts(e, {C()}, done, todo)) -> T.Le(L.count(done, i), 1n):
  Ho.most_done(L.count(todo, i), L.count(done, i), Ho.most(Ff.places({C()}), i, todo, done, order(e, {C()}, done, todo, h), l))

def todo_most(+e: Ff.Env, {VARS}, +done: +List<Nat>, +todo: +List<Nat>, +i: Nat, +l: M.Yes(Od.listed(Ff.places({C()}), i)), +h: Ff.Facts(e, {C()}, done, todo)) -> T.Le(L.count(todo, i), 1n):
  Ho.most_todo(L.count(todo, i), L.count(done, i), Ho.most(Ff.places({C()}), i, todo, done, order(e, {C()}, done, todo, h), l))

def Few({", ".join(f"+m{x}: Nat" for x in P)}) -> Data:
  M.Both(T.Le(ma, 3n), M.Both({{mr == 0n : Nat}}, M.Both(T.Le(mh, 2n), M.Both(T.Le(ml, 2n), T.Le(me, 2n)))))

# No smelter is full of silicon at any time of a tick.
law few:
  for +e: Ff.Env
'''+''.join(f'  for +{a}: {t}\n' for a,t in F_)+f'''  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +h: Ff.Facts(e, {C()}, done, todo)
  Few(ma, mr, mh, ml, me)

def few(e, {ARGS}, done, todo, h):
  Sm.never_full({HS}, {SNF}, {", ".join(f"seen_most(e, {ARGS}, done, todo, {AT[x]}n, {{==}}, h)" for x in P)}, silica(e, {C()}, done, todo, h))
''')
    for x in P:
        i=P.index(x); s,ln,j=STRIP[x]
        pat=['q%d'%t for t in range(12)]; tp=pat[-1]
        for q in reversed(pat[:-1]): tp=f'({q}, {tp})'
        lq=pat[K.index({'sc':'lc','sj':'lj','si':'li'}[s])]
        w(f'''
def craft_{x}(+e: Ff.Env, {VARS}, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts({HS}, Ff.sn({C()}, done, todo))) -> M.Both(Cr.Craft(Ff.e_t(e), l{x}, p{x}), Fl.Lane(Ff.e_q(e), F.{ln}{{}}, {s})):
  {tp} = h
  ({pat[i]}, {lq})

def made_{x}({", ".join(f"+m{y}: Nat" for y in P)}, h: Few({", ".join("m"+y for y in P)})) -> T.Le(m{x}, 3n):
  (a, (r, (h1, (l, e)))) = h
  '''+dict(a='a',r='A.le_trans(mr, 0n, 3n, A.le_of_eq(mr, 0n, r), {==})',h='A.le_trans(mh, 2n, 3n, h1, {==})',l='A.le_trans(ml, 2n, 3n, l, {==})',e='A.le_trans(me, 2n, 3n, e, {==})')[x]+'\n')
    w(f'''
def empty_r({", ".join(f"+m{y}: Nat" for y in P)}, h: Few({", ".join("m"+y for y in P)})) -> {{mr == 0n : Nat}}:
  (a, (r, (h1, (l, e)))) = h
  r

def with_cee(+q: Fl.Gear, +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +s: F.Strip, +tl: Nat, x: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, v, w, Sa.over(8n, Dr.rear(F.s_due(s))), tl), Op.Cee(q, s, m, l, k, v, w, tl))>) -> Op.Cee(q, s, m, l, k, v, w, tl):
  (+u, y) = x
  (a, b) = y
  b

def cee_at(+e: Ff.Env, {VARS}, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts({HS}, Ff.sn({C()}, done, todo))) -> Op.Cee(Ff.e_q(e), sc, me, le, lr, {CNT("done",9)}, {CNT("done",3)}, {CNT("todo",6)}):
  (q0, (q1, (q2, (q3, (q4, (q5, (q6, (q7, (q8, r))))))))) = h
  with_cee(Ff.e_q(e), Ff.e_fire(e), Ff.e_phi(e), me, le, lr, {CNT("done",9)}, {CNT("done",3)}, sc, {CNT("todo",6)}, q8)

# ---- The smelters ----
''')
    for x in 'lhae':
        s,ln,j=STRIP[x]; X=x.upper(); i=AT[x]
        SRC=f'Ov.src(F.{X}{{}})'
        tod=f'Con{{{i}n, rest}}'
        W0=f'Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {tod}))'
        LAN=f'Fm.my_lane({SRC}, z)'
        HAND=f'Ov.hand(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.{X}{{}}, z, rest, Ff.e_q(e))'
        FACTS=f'+gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), {tod}), +fuel: Ff.Fuel(1n+n, Ff.core(z), {tod}), +runs: Ff.Runs(e, ms, z0, z)'
        FACTN='gear, facts, fuel, runs'
        OUT='Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}'
        OV='+a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +k: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio'
        PT=f'F.pot(F.{X}{{}}, z)'
        DID=lambda r:f'Ck.Did(Ff.e_t(e), {r}, F.p_coal({PT}), F.p_sand({PT}), F.p_made({PT}), F.p_left({PT}), F.p_prog({PT}), a, s, Nat.add(m, k), left, qq, d)'
        RD=f'Ov.ready(Ff.e_k(e), F.{X}{{}}, z)'
        w(f'''
def turn_{x}_all({TURN}, {FACTS}, {OV}, +eq: {{{W0} == F.work_at(Ff.e_b(e), Ov.after(F.{X}{{}}, z, {OUT}), Ov.still(F.{X}{{}}, rest, {OUT})) : B.Work}}, +did: {DID("F.had_of(Ff.e_b(e))")}, +cr: Cr.Craft(Ff.e_t(e), left, qq), +fd: Ck.Fired(Ff.e_fire(e), m, k, {HAND}), +fi: Fl.Filled(Ff.e_q(e), {SRC}, k, {LAN}, strip, woke)) -> Ff.Holds(e, n, z0, {W0}):
  add(e, n, z0, z, ms, rest, Ff.Cook{{F.{X}{{}}, {OUT}}}, M.wake(woke, {j}n, rest), {W0}, eq,
    Ho.hold_{x}_pot(e, {Z}, F.z_done(z), rest, fit_of(e, gear), m, k, left, qq, strip, woke, cr, yield_work(F.p_made({PT}), F.p_left({PT}), Nat.add(m, k), left, yields(Ff.e_t(e), F.had_of(Ff.e_b(e)), F.p_coal({PT}), F.p_sand({PT}), F.p_made({PT}), F.p_left({PT}), F.p_prog({PT}), a, s, Nat.add(m, k), left, qq, d, did)), fd, fi, put_or(k, Ff.e_q(e), {SRC}, {LAN}, strip, woke, fi), facts),
    Hm.fuel_put_{s}(n, {Z}, {i}n, rest, strip, woke, fuel, put_or(k, Ff.e_q(e), {SRC}, {LAN}, strip, woke, fi)), (did, filled_many(Ff.e_q(e), {SRC}, k, {LAN}, strip, woke, fi)), new_of(e, Ff.core(z), {i}n, rest, F.z_done(z), {{==}}, facts), (facts, runs))

def turn_{x}_out({TURN}, {FACTS}, o: Ov.Out, +eq: {{{W0} == F.work_at(Ff.e_b(e), Ov.after(F.{X}{{}}, z, o), Ov.still(F.{X}{{}}, rest, o)) : B.Work}}, +y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.{X}{{}}, z, rest, Ff.e_q(e), o)) -> Ff.Holds(e, n, z0, {W0}):
  match o:
    case Ov.Out{{+a, +s, +m, +qq, +turn, +left, +d, +k, +strip, +woke, +g}}:
      turn_{x}_in(e, n, z0, z, rest, ms, {FACTN}, a, s, m, qq, turn, left, d, k, strip, woke, g, eq, y)
'''.replace(f'\ndef turn_{x}_out(',f'''
def turn_{x}_in({TURN}, {FACTS}, {OV}, +eq: {{{W0} == F.work_at(Ff.e_b(e), Ov.after(F.{X}{{}}, z, {OUT}), Ov.still(F.{X}{{}}, rest, {OUT})) : B.Work}}, y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.{X}{{}}, z, rest, Ff.e_q(e), {OUT})) -> Ff.Holds(e, n, z0, {W0}):
  (+did, (+cr, (+fd, (+hd, fi)))) = y
  turn_{x}_all(e, n, z0, z, rest, ms, {FACTN}, a, s, m, qq, turn, left, d, k, strip, woke, g, eq,
    (%ready_is(Ff.e_k(e), F.had_of(Ff.e_b(e)), F.p_made({PT}), warm_is(e, gear), made_{x}({", ".join(PROJ["m"+y] for y in P)}, few(e, {Z}, F.z_done(z), {tod}, facts))) : {DID("_")}
      did), cr, (%fire_is(e, gear) : Ck.Fired(_, m, k, {HAND})
      fd), fi)

def turn_{x}_out(''',1)+f'''
def turn_{x}_go({TURN}, {FACTS}, h: Ov.Goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.{X}{{}}, z, rest, Ff.e_q(e), {W0})) -> Ff.Holds(e, n, z0, {W0}):
  (+o, y) = h
  (eq, fa) = y
  turn_{x}_out(e, n, z0, z, rest, ms, {FACTN}, o, eq, fa)

def turn_{x}_craft({TURN}, {FACTS}, h: M.Both(Cr.Craft(Ff.e_t(e), F.p_left({PT}), F.p_prog({PT})), Fl.Lane(Ff.e_q(e), Fm.src_lane({SRC}), {LAN}))) -> Ff.Holds(e, n, z0, {W0}):
  (+cr, la) = h
  turn_{x}_go(e, n, z0, z, rest, ms, {FACTN}, Ov.oven_goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.{X}{{}}, z, rest, Ff.e_q(e), fit_of(e, gear), cr, la))

law turn_{x}:
'''+law_head()+f'''  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), {tod})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), {tod})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, {W0})

def turn_{x}(e, n, z0, z, rest, ms, {FACTN}):
  turn_{x}_craft(e, n, z0, z, rest, ms, {FACTN}, craft_{x}(e, {Z}, F.z_done(z), {tod}, silica(e, Ff.core(z), F.z_done(z), {tod}, facts)))
''')
    # R is made from L's text
    i0=max(q for q,t in enumerate(out) if 'law turn_l:' in t)
    t=out[i0].replace('turn_l','turn_r').replace('F.L{}','F.R{}').replace('Con{7n, rest}','Con{3n, rest}').replace('craft_l(','craft_r(').replace('made_l(','made_r(').replace('M.wake(woke, 16n, rest)','M.wake(woke, 6n, rest)').replace('fuel_put_si','fuel_put_sc').replace(', 7n, rest,',', 3n, rest,')
    PT='F.pot(F.R{}, z)'
    old=t[t.index('    Ho.hold_l_pot('):t.index('    Hm.fuel_put_sc')]
    SRC='Ov.src(F.R{})'; LAN=f'Fm.my_lane({SRC}, z)'
    new=f'''    (%Equal.sym(Nat, m, 0n, bare_m(m, k, F.p_left({PT}), left, br)) : Ff.Facts(e, {C(**{**{a:PROJ[a] for a in N},'mr':'_','lr':'left','pr':'qq','sc':'strip'})}, Con{{3n, F.z_done(z)}}, M.wake(woke, 6n, rest))
      Ho.hold_r_pot(e, {Z}, F.z_done(z), rest, fit_of(e, gear), k, left, qq, strip, woke, cr, bare_work(m, k, F.p_left({PT}), left, br), bare_one(m, k, F.p_left({PT}), left, br), fi, put_or(k, Ff.e_q(e), {SRC}, {LAN}, strip, woke, fi), facts)),
'''
    t=t.replace(old,new)
    HAND=f'Ov.hand(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.R{{}}, z, rest, Ff.e_q(e))'
    t=t.replace(f'+fd: Ck.Fired(Ff.e_fire(e), m, k, {HAND})',f'+br: Bare(m, k, F.p_left({PT}), left)')
    a=t.index('(%fire_is(e, gear)'); b=t.index('      fd), fi)',a)
    DIDR=f'Ck.Did(Ff.e_t(e), Ov.ready(Ff.e_k(e), F.R{{}}, z), F.p_coal({PT}), F.p_sand({PT}), F.p_made({PT}), F.p_left({PT}), F.p_prog({PT}), a, s, Nat.add(m, k), left, qq, d)'
    t=t[:a]+f'''bare_of(Ff.e_q(e), fit_of(e, gear), F.z_c(z), F.p_made(F.z_e(z)), F.p_left(F.z_e(z)), {CNT("F.z_done(z)",9)}, {CNT("rest",6)}, m, k, F.p_made({PT}), F.p_left({PT}), left, empty_r({", ".join(PROJ["m"+y] for y in P)}, few(e, {Z}, F.z_done(z), Con{{3n, rest}}, facts)),
      Fl.lane_row(Ff.e_q(e), F.Cee{{}}, F.z_c(z), M.snd(Cr.Craft(Ff.e_t(e), F.p_left({PT}), F.p_prog({PT})), Fl.Lane(Ff.e_q(e), F.Cee{{}}, F.z_c(z)), craft_r(e, {Z}, F.z_done(z), Con{{3n, rest}}, silica(e, Ff.core(z), F.z_done(z), Con{{3n, rest}}, facts)))),
      todo_most(e, {Z}, F.z_done(z), Con{{3n, rest}}, 6n, {{==}}, facts),
      (%new_of(e, Ff.core(z), 3n, rest, F.z_done(z), {{==}}, facts) : Op.Cee(Ff.e_q(e), F.z_c(z), F.p_made(F.z_e(z)), F.p_left(F.z_e(z)), F.p_left({PT}), {CNT("F.z_done(z)",9)}, _, {CNT("rest",6)})
        cee_at(e, {Z}, F.z_done(z), Con{{3n, rest}}, silica(e, Ff.core(z), F.z_done(z), Con{{3n, rest}}, facts))), hd,
      yields(Ff.e_t(e), Ov.ready(Ff.e_k(e), F.R{{}}, z), F.p_coal({PT}), F.p_sand({PT}), F.p_made({PT}), F.p_left({PT}), F.p_prog({PT}), a, s, Nat.add(m, k), left, qq, d, did)), fi)'''+t[b+len('      fd), fi)'):]
    HD='St.OneOf({Nat.add(m, n) == made : Nat}, St.OneOf(T.Le(1n, n), Fl.Refused(False{}, s)))'
    w('''
# ---- R hands out at once what it makes: the belt c is never shut for it ----

# m, n: the silicon it keeps and what it puts on the belt.
def Bare(+m: Nat, +n: Nat, +left: Nat, +l: Nat) -> Data:
  M.Both({m == 0n : Nat}, M.Both(T.Le(n, 1n), T.Le(Nat.add(Nat.mul(40n, n), left), 1n+l)))

def bare_m(+m: Nat, +n: Nat, +left: Nat, +l: Nat, h: Bare(m, n, left, l)) -> {m == 0n : Nat}:
  (a, (b, c)) = h
  a

def bare_one(+m: Nat, +n: Nat, +left: Nat, +l: Nat, h: Bare(m, n, left, l)) -> T.Le(n, 1n):
  (a, (b, c)) = h
  b

def bare_work(+m: Nat, +n: Nat, +left: Nat, +l: Nat, h: Bare(m, n, left, l)) -> T.Le(Nat.add(Nat.mul(40n, n), left), 1n+l):
  (a, (b, c)) = h
  c

# Nothing was made.
def bare_none(+m: Nat, +n: Nat, +made: Nat, +left: Nat, +l: Nat, +z: {made == 0n : Nat}, +e: {Nat.add(m, n) == made : Nat}, +b: T.Le(left, 1n+l)) -> Bare(m, n, left, l):
  +c = {A.le_trans(Nat.add(m, n), made, 0n, A.le_of_eq(Nat.add(m, n), made, e), A.le_of_eq(made, 0n, z)) : T.Le(Nat.add(m, n), 0n)}
  (A.le_zero(m, A.le_trans(m, Nat.add(m, n), 0n, A.le_add_r(m, n), c)), (A.le_trans(n, 0n, 1n, A.le_trans(n, Nat.add(m, n), 0n, A.le_add_l(m, n), c), {==}),
    (%Equal.sym(Nat, n, 0n, A.le_zero(n, A.le_trans(n, Nat.add(m, n), 0n, A.le_add_l(m, n), c))) : T.Le(Nat.add(Nat.mul(40n, _), left), 1n+l)
      b)))

# A craft ends, and one is put on the belt.
def bare_some(+m: Nat, +n: Nat, +made: Nat, +left: Nat, +l: Nat, +z: {made == 0n : Nat}, +e: {Nat.add(m, n) == 1n+made : Nat}, +a: {left == 0n : Nat}, +b: {l == 39n : Nat}, +p: T.Le(1n, n)) -> Bare(m, n, left, l):
  +c = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.V{2n}, T.K{0n}}], [m, n, made], (A.le_of_eq(Nat.add(m, n), 1n+made, e), (A.le_of_eq(made, 0n, z), Unit{})), {==}) : T.Le(Nat.add(m, n), 1n)}
  (A.le_zero(m, T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Claim{T.K{1n}, T.V{1n}}], [m, n], (c, (p, Unit{})), {==})), (A.le_trans(n, Nat.add(m, n), 1n, A.le_add_l(m, n), c),
    T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.K{1n}, T.V{2n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.K{40n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.K{39n}, T.V{2n}}], [n, left, l], (A.mul_le_mul_l(40n, n, 1n, A.le_trans(n, Nat.add(m, n), 1n, A.le_add_l(m, n), c)), (A.le_of_eq(left, 0n, a), (A.le_of_eq(39n, l, Equal.sym(Nat, l, 39n, b)), Unit{}))), {==})))

def bare_end(+q: Fl.Gear, +f: Fl.Fit(q), +s: F.Strip, +me: Nat, +le: Nat, +ve: Nat, +tl: Nat, +m: Nat, +n: Nat, +made: Nat, +left: Nat, +l: Nat, +z: {made == 0n : Nat}, +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)), +t1: T.Le(tl, 1n), +c: Op.Cee(q, s, me, le, left, ve, 0n, tl),
  +e: {Nat.add(m, n) == 1n+made : Nat}, +a: {left == 0n : Nat}, +b: {l == 39n : Nat}, h: '''+HD+''') -> Bare(m, n, left, l):
  match h:
    case Inl{+x}:
      Empty.absurd(Bare(m, n, left, l), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.V{0n}}], [made, Nat.add(m, n)], (A.le_of_eq(1n+made, Nat.add(m, n), Equal.sym(Nat, Nat.add(m, n), 1n+made, e)), (A.le_of_eq(Nat.add(m, n), made, x), Unit{})), {==})))
    case Inr{Inl{+p}}:
      bare_some(m, n, made, left, l, z, e, a, b, p)
    case Inr{Inr{+y}}:
      Empty.absurd(Bare(m, n, left, l), Op.never_refused(q, f, s, row, me, le, ve, tl, t1, (%a : Op.Cee(q, s, me, le, _, ve, 0n, tl)
        c), y))

def bare_of(+q: Fl.Gear, +f: Fl.Fit(q), +s: F.Strip, +me: Nat, +le: Nat, +ve: Nat, +tl: Nat, +m: Nat, +n: Nat, +made: Nat, +left: Nat, +l: Nat, +z: {made == 0n : Nat}, +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)), +t1: T.Le(tl, 1n), +c: Op.Cee(q, s, me, le, left, ve, 0n, tl),
  +h: '''+HD+''', y: Yields(made, left, Nat.add(m, n), l)) -> Bare(m, n, left, l):
  match y:
    case Inl{(e, b)}:
      bare_none(m, n, made, left, l, z, e, b)
    case Inr{(e, y1)}:
      (a, b) = y1
      bare_end(q, f, s, me, le, ve, tl, m, n, made, left, l, z, row, t1, c, e, a, b, h)
''')
    w(t)
    open('model/FiveCooks.bend','w').write(''.join(out))
def law_head():
    return '  for +e: Ff.Env\n  for +n: Nat\n  for +z0: F.Z\n  for +z: F.Z\n  for +rest: +List<Nat>\n  for +ms: +List<Ff.Mark>\n  for +gear: Ff.Gear(e)\n'
if __name__=='__main__': main()
