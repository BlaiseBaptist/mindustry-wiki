import Base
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

def down_or(+left: Nat, +l: Nat, h: St.OneOf({left == 1n+l : Nat}, M.Both({left == 0n : Nat}, {l == 0n : Nat}))) -> T.Le(left, 1n+l):
  match h:
    case Inl{x}:
      A.le_of_eq(left, 1n+l, x)
    case Inr{(x, y)}:
      A.le_trans(left, 0n, 1n+l, A.le_of_eq(left, 0n, x), {==})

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

# ---- What the facts say of one smelter ----

def silica(+e: Ff.Env, +c: Ff.Core, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Facts(e, c, done, todo)) -> Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(c, done, todo)):
  (a, (b, (c1, r))) = h
  c1

def order(+e: Ff.Env, +c: Ff.Core, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Facts(e, c, done, todo)) -> Od.Ord(Ff.places(c), todo, done):
  (a, r) = h
  a

def seen_most(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, +i: Nat, +l: M.Yes(Od.listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), i)), +h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo)) -> T.Le(L.count(done, i), 1n):
  Ho.most_done(L.count(todo, i), L.count(done, i), Ho.most(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), i, todo, done, order(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo, h), l))

def todo_most(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, +i: Nat, +l: M.Yes(Od.listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), i)), +h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo)) -> T.Le(L.count(todo, i), 1n):
  Ho.most_todo(L.count(todo, i), L.count(done, i), Ho.most(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), i, todo, done, order(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo, h), l))

def Few(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat) -> Data:
  M.Both(T.Le(ma, 3n), M.Both({mr == 0n : Nat}, M.Both(T.Le(mh, 2n), M.Both(T.Le(ml, 2n), T.Le(me, 2n)))))

# No smelter is full of silicon at any time of a tick.
law few:
  for +e: Ff.Env
  for +ma: Nat
  for +mr: Nat
  for +mh: Nat
  for +ml: Nat
  for +me: Nat
  for +la: Nat
  for +lr: Nat
  for +lh: Nat
  for +ll: Nat
  for +le: Nat
  for +pa: U32
  for +pr: U32
  for +ph: U32
  for +pl: U32
  for +pe: U32
  for +sc: F.Strip
  for +sj: F.Strip
  for +si: F.Strip
  for +sk: F.Strip
  for +n1: Nat
  for +n2: Nat
  for +u: F.Arm
  for +v: F.Arm
  for +ys: Bool
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo)
  Few(ma, mr, mh, ml, me)

def few(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, todo, h):
  Sm.never_full(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(todo, 6n), L.count(todo, 15n), L.count(todo, 16n), seen_most(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, todo, 0n, {==}, h), seen_most(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, todo, 3n, {==}, h), seen_most(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, todo, 5n, {==}, h), seen_most(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, todo, 7n, {==}, h), seen_most(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, todo, 9n, {==}, h), silica(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo, h))

def craft_a(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo))) -> M.Both(Cr.Craft(Ff.e_t(e), la, pa), Fl.Lane(Ff.e_q(e), F.Jay{}, sj)):
  (q0, (q1, (q2, (q3, (q4, (q5, (q6, (q7, (q8, (q9, (q10, q11))))))))))) = h
  (q0, q10)

def made_a(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, h: Few(ma, mr, mh, ml, me)) -> T.Le(ma, 3n):
  (a, (r, (h1, (l, e)))) = h
  a

def craft_r(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo))) -> M.Both(Cr.Craft(Ff.e_t(e), lr, pr), Fl.Lane(Ff.e_q(e), F.Cee{}, sc)):
  (q0, (q1, (q2, (q3, (q4, (q5, (q6, (q7, (q8, (q9, (q10, q11))))))))))) = h
  (q1, q9)

def made_r(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, h: Few(ma, mr, mh, ml, me)) -> T.Le(mr, 3n):
  (a, (r, (h1, (l, e)))) = h
  A.le_trans(mr, 0n, 3n, A.le_of_eq(mr, 0n, r), {==})

def craft_h(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo))) -> M.Both(Cr.Craft(Ff.e_t(e), lh, ph), Fl.Lane(Ff.e_q(e), F.Eye{}, si)):
  (q0, (q1, (q2, (q3, (q4, (q5, (q6, (q7, (q8, (q9, (q10, q11))))))))))) = h
  (q2, q11)

def made_h(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, h: Few(ma, mr, mh, ml, me)) -> T.Le(mh, 3n):
  (a, (r, (h1, (l, e)))) = h
  A.le_trans(mh, 2n, 3n, h1, {==})

def craft_l(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo))) -> M.Both(Cr.Craft(Ff.e_t(e), ll, pl), Fl.Lane(Ff.e_q(e), F.Eye{}, si)):
  (q0, (q1, (q2, (q3, (q4, (q5, (q6, (q7, (q8, (q9, (q10, q11))))))))))) = h
  (q3, q11)

def made_l(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, h: Few(ma, mr, mh, ml, me)) -> T.Le(ml, 3n):
  (a, (r, (h1, (l, e)))) = h
  A.le_trans(ml, 2n, 3n, l, {==})

def craft_e(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo))) -> M.Both(Cr.Craft(Ff.e_t(e), le, pe), Fl.Lane(Ff.e_q(e), F.Cee{}, sc)):
  (q0, (q1, (q2, (q3, (q4, (q5, (q6, (q7, (q8, (q9, (q10, q11))))))))))) = h
  (q4, q9)

def made_e(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, h: Few(ma, mr, mh, ml, me)) -> T.Le(me, 3n):
  (a, (r, (h1, (l, e)))) = h
  A.le_trans(me, 2n, 3n, e, {==})

def empty_r(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, h: Few(ma, mr, mh, ml, me)) -> {mr == 0n : Nat}:
  (a, (r, (h1, (l, e)))) = h
  r

def with_cee(+q: Fl.Gear, +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +s: F.Strip, +tl: Nat, x: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, v, w, Sa.over(8n, Dr.rear(F.s_due(s))), tl), Op.Cee(q, s, m, l, k, v, w, tl))>) -> Op.Cee(q, s, m, l, k, v, w, tl):
  (+u, y) = x
  (a, b) = y
  b

def cee_at(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo))) -> Op.Cee(Ff.e_q(e), sc, me, le, lr, L.count(done, 9n), L.count(done, 3n), L.count(todo, 6n)):
  (q0, (q1, (q2, (q3, (q4, (q5, (q6, (q7, (q8, r))))))))) = h
  with_cee(Ff.e_q(e), Ff.e_fire(e), Ff.e_phi(e), me, le, lr, L.count(done, 9n), L.count(done, 3n), sc, L.count(todo, 6n), q8)

# ---- The smelters ----

def turn_l_all(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{7n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{7n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +k: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.L{}, z, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}), Ov.still(F.L{}, rest, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) : B.Work}, +did: Ck.Did(Ff.e_t(e), F.had_of(Ff.e_b(e)), F.p_coal(F.pot(F.L{}, z)), F.p_sand(F.pot(F.L{}, z)), F.p_made(F.pot(F.L{}, z)), F.p_left(F.pot(F.L{}, z)), F.p_prog(F.pot(F.L{}, z)), a, s, Nat.add(m, k), left, qq, d), +cr: Cr.Craft(Ff.e_t(e), left, qq), +fd: Ck.Fired(Ff.e_fire(e), m, k, Ov.hand(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.L{}, z, rest, Ff.e_q(e))), +fi: Fl.Filled(Ff.e_q(e), Ov.src(F.L{}), k, Fm.my_lane(Ov.src(F.L{}), z), strip, woke)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest}))):
  add(e, n, z0, z, ms, rest, Ff.Cook{F.L{}, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}}, M.wake(woke, 16n, rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest})), eq,
    Ho.hold_l_pot(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, fit_of(e, gear), m, k, left, qq, strip, woke, cr, yield_work(F.p_made(F.pot(F.L{}, z)), F.p_left(F.pot(F.L{}, z)), Nat.add(m, k), left, yields(Ff.e_t(e), F.had_of(Ff.e_b(e)), F.p_coal(F.pot(F.L{}, z)), F.p_sand(F.pot(F.L{}, z)), F.p_made(F.pot(F.L{}, z)), F.p_left(F.pot(F.L{}, z)), F.p_prog(F.pot(F.L{}, z)), a, s, Nat.add(m, k), left, qq, d, did)), fd, fi, put_or(k, Ff.e_q(e), Ov.src(F.L{}), Fm.my_lane(Ov.src(F.L{}), z), strip, woke, fi), facts),
    Hm.fuel_put_si(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 7n, rest, strip, woke, fuel, put_or(k, Ff.e_q(e), Ov.src(F.L{}), Fm.my_lane(Ov.src(F.L{}), z), strip, woke, fi)), (did, filled_many(Ff.e_q(e), Ov.src(F.L{}), k, Fm.my_lane(Ov.src(F.L{}), z), strip, woke, fi)), new_of(e, Ff.core(z), 7n, rest, F.z_done(z), {==}, facts), (facts, runs))

def turn_l_in(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{7n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{7n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +k: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.L{}, z, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}), Ov.still(F.L{}, rest, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) : B.Work}, y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.L{}, z, rest, Ff.e_q(e), Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest}))):
  (+did, (+cr, (+fd, (+hd, fi)))) = y
  turn_l_all(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a, s, m, qq, turn, left, d, k, strip, woke, g, eq,
    (%ready_is(Ff.e_k(e), F.had_of(Ff.e_b(e)), F.p_made(F.pot(F.L{}, z)), warm_is(e, gear), made_l(F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), few(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{7n, rest}, facts))) : Ck.Did(Ff.e_t(e), _, F.p_coal(F.pot(F.L{}, z)), F.p_sand(F.pot(F.L{}, z)), F.p_made(F.pot(F.L{}, z)), F.p_left(F.pot(F.L{}, z)), F.p_prog(F.pot(F.L{}, z)), a, s, Nat.add(m, k), left, qq, d)
      did), cr, (%fire_is(e, gear) : Ck.Fired(_, m, k, Ov.hand(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.L{}, z, rest, Ff.e_q(e)))
      fd), fi)

def turn_l_out(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{7n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{7n, rest}), +runs: Ff.Runs(e, ms, z0, z), o: Ov.Out, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.L{}, z, o), Ov.still(F.L{}, rest, o)) : B.Work}, +y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.L{}, z, rest, Ff.e_q(e), o)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest}))):
  match o:
    case Ov.Out{+a, +s, +m, +qq, +turn, +left, +d, +k, +strip, +woke, +g}:
      turn_l_in(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a, s, m, qq, turn, left, d, k, strip, woke, g, eq, y)

def turn_l_go(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{7n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{7n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: Ov.Goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.L{}, z, rest, Ff.e_q(e), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest}))):
  (+o, y) = h
  (eq, fa) = y
  turn_l_out(e, n, z0, z, rest, ms, gear, facts, fuel, runs, o, eq, fa)

def turn_l_craft(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{7n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{7n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: M.Both(Cr.Craft(Ff.e_t(e), F.p_left(F.pot(F.L{}, z)), F.p_prog(F.pot(F.L{}, z))), Fl.Lane(Ff.e_q(e), Fm.src_lane(Ov.src(F.L{})), Fm.my_lane(Ov.src(F.L{}), z)))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest}))):
  (+cr, la) = h
  turn_l_go(e, n, z0, z, rest, ms, gear, facts, fuel, runs, Ov.oven_goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.L{}, z, rest, Ff.e_q(e), fit_of(e, gear), cr, la))

law turn_l:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{7n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{7n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest})))

def turn_l(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  turn_l_craft(e, n, z0, z, rest, ms, gear, facts, fuel, runs, craft_l(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{7n, rest}, silica(e, Ff.core(z), F.z_done(z), Con{7n, rest}, facts)))

def turn_h_all(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{5n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{5n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +k: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{5n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.H{}, z, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}), Ov.still(F.H{}, rest, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) : B.Work}, +did: Ck.Did(Ff.e_t(e), F.had_of(Ff.e_b(e)), F.p_coal(F.pot(F.H{}, z)), F.p_sand(F.pot(F.H{}, z)), F.p_made(F.pot(F.H{}, z)), F.p_left(F.pot(F.H{}, z)), F.p_prog(F.pot(F.H{}, z)), a, s, Nat.add(m, k), left, qq, d), +cr: Cr.Craft(Ff.e_t(e), left, qq), +fd: Ck.Fired(Ff.e_fire(e), m, k, Ov.hand(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.H{}, z, rest, Ff.e_q(e))), +fi: Fl.Filled(Ff.e_q(e), Ov.src(F.H{}), k, Fm.my_lane(Ov.src(F.H{}), z), strip, woke)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{5n, rest}))):
  add(e, n, z0, z, ms, rest, Ff.Cook{F.H{}, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}}, M.wake(woke, 16n, rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{5n, rest})), eq,
    Ho.hold_h_pot(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, fit_of(e, gear), m, k, left, qq, strip, woke, cr, yield_work(F.p_made(F.pot(F.H{}, z)), F.p_left(F.pot(F.H{}, z)), Nat.add(m, k), left, yields(Ff.e_t(e), F.had_of(Ff.e_b(e)), F.p_coal(F.pot(F.H{}, z)), F.p_sand(F.pot(F.H{}, z)), F.p_made(F.pot(F.H{}, z)), F.p_left(F.pot(F.H{}, z)), F.p_prog(F.pot(F.H{}, z)), a, s, Nat.add(m, k), left, qq, d, did)), fd, fi, put_or(k, Ff.e_q(e), Ov.src(F.H{}), Fm.my_lane(Ov.src(F.H{}), z), strip, woke, fi), facts),
    Hm.fuel_put_si(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 5n, rest, strip, woke, fuel, put_or(k, Ff.e_q(e), Ov.src(F.H{}), Fm.my_lane(Ov.src(F.H{}), z), strip, woke, fi)), (did, filled_many(Ff.e_q(e), Ov.src(F.H{}), k, Fm.my_lane(Ov.src(F.H{}), z), strip, woke, fi)), new_of(e, Ff.core(z), 5n, rest, F.z_done(z), {==}, facts), (facts, runs))

def turn_h_in(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{5n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{5n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +k: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{5n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.H{}, z, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}), Ov.still(F.H{}, rest, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) : B.Work}, y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.H{}, z, rest, Ff.e_q(e), Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{5n, rest}))):
  (+did, (+cr, (+fd, (+hd, fi)))) = y
  turn_h_all(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a, s, m, qq, turn, left, d, k, strip, woke, g, eq,
    (%ready_is(Ff.e_k(e), F.had_of(Ff.e_b(e)), F.p_made(F.pot(F.H{}, z)), warm_is(e, gear), made_h(F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), few(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{5n, rest}, facts))) : Ck.Did(Ff.e_t(e), _, F.p_coal(F.pot(F.H{}, z)), F.p_sand(F.pot(F.H{}, z)), F.p_made(F.pot(F.H{}, z)), F.p_left(F.pot(F.H{}, z)), F.p_prog(F.pot(F.H{}, z)), a, s, Nat.add(m, k), left, qq, d)
      did), cr, (%fire_is(e, gear) : Ck.Fired(_, m, k, Ov.hand(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.H{}, z, rest, Ff.e_q(e)))
      fd), fi)

def turn_h_out(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{5n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{5n, rest}), +runs: Ff.Runs(e, ms, z0, z), o: Ov.Out, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{5n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.H{}, z, o), Ov.still(F.H{}, rest, o)) : B.Work}, +y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.H{}, z, rest, Ff.e_q(e), o)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{5n, rest}))):
  match o:
    case Ov.Out{+a, +s, +m, +qq, +turn, +left, +d, +k, +strip, +woke, +g}:
      turn_h_in(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a, s, m, qq, turn, left, d, k, strip, woke, g, eq, y)

def turn_h_go(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{5n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{5n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: Ov.Goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.H{}, z, rest, Ff.e_q(e), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{5n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{5n, rest}))):
  (+o, y) = h
  (eq, fa) = y
  turn_h_out(e, n, z0, z, rest, ms, gear, facts, fuel, runs, o, eq, fa)

def turn_h_craft(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{5n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{5n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: M.Both(Cr.Craft(Ff.e_t(e), F.p_left(F.pot(F.H{}, z)), F.p_prog(F.pot(F.H{}, z))), Fl.Lane(Ff.e_q(e), Fm.src_lane(Ov.src(F.H{})), Fm.my_lane(Ov.src(F.H{}), z)))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{5n, rest}))):
  (+cr, la) = h
  turn_h_go(e, n, z0, z, rest, ms, gear, facts, fuel, runs, Ov.oven_goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.H{}, z, rest, Ff.e_q(e), fit_of(e, gear), cr, la))

law turn_h:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{5n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{5n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{5n, rest})))

def turn_h(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  turn_h_craft(e, n, z0, z, rest, ms, gear, facts, fuel, runs, craft_h(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{5n, rest}, silica(e, Ff.core(z), F.z_done(z), Con{5n, rest}, facts)))

def turn_a_all(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{0n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{0n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +k: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{0n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.A{}, z, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}), Ov.still(F.A{}, rest, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) : B.Work}, +did: Ck.Did(Ff.e_t(e), F.had_of(Ff.e_b(e)), F.p_coal(F.pot(F.A{}, z)), F.p_sand(F.pot(F.A{}, z)), F.p_made(F.pot(F.A{}, z)), F.p_left(F.pot(F.A{}, z)), F.p_prog(F.pot(F.A{}, z)), a, s, Nat.add(m, k), left, qq, d), +cr: Cr.Craft(Ff.e_t(e), left, qq), +fd: Ck.Fired(Ff.e_fire(e), m, k, Ov.hand(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.A{}, z, rest, Ff.e_q(e))), +fi: Fl.Filled(Ff.e_q(e), Ov.src(F.A{}), k, Fm.my_lane(Ov.src(F.A{}), z), strip, woke)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{0n, rest}))):
  add(e, n, z0, z, ms, rest, Ff.Cook{F.A{}, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}}, M.wake(woke, 15n, rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{0n, rest})), eq,
    Ho.hold_a_pot(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, fit_of(e, gear), m, k, left, qq, strip, woke, cr, yield_work(F.p_made(F.pot(F.A{}, z)), F.p_left(F.pot(F.A{}, z)), Nat.add(m, k), left, yields(Ff.e_t(e), F.had_of(Ff.e_b(e)), F.p_coal(F.pot(F.A{}, z)), F.p_sand(F.pot(F.A{}, z)), F.p_made(F.pot(F.A{}, z)), F.p_left(F.pot(F.A{}, z)), F.p_prog(F.pot(F.A{}, z)), a, s, Nat.add(m, k), left, qq, d, did)), fd, fi, put_or(k, Ff.e_q(e), Ov.src(F.A{}), Fm.my_lane(Ov.src(F.A{}), z), strip, woke, fi), facts),
    Hm.fuel_put_sj(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 0n, rest, strip, woke, fuel, put_or(k, Ff.e_q(e), Ov.src(F.A{}), Fm.my_lane(Ov.src(F.A{}), z), strip, woke, fi)), (did, filled_many(Ff.e_q(e), Ov.src(F.A{}), k, Fm.my_lane(Ov.src(F.A{}), z), strip, woke, fi)), new_of(e, Ff.core(z), 0n, rest, F.z_done(z), {==}, facts), (facts, runs))

def turn_a_in(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{0n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{0n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +k: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{0n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.A{}, z, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}), Ov.still(F.A{}, rest, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) : B.Work}, y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.A{}, z, rest, Ff.e_q(e), Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{0n, rest}))):
  (+did, (+cr, (+fd, (+hd, fi)))) = y
  turn_a_all(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a, s, m, qq, turn, left, d, k, strip, woke, g, eq,
    (%ready_is(Ff.e_k(e), F.had_of(Ff.e_b(e)), F.p_made(F.pot(F.A{}, z)), warm_is(e, gear), made_a(F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), few(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{0n, rest}, facts))) : Ck.Did(Ff.e_t(e), _, F.p_coal(F.pot(F.A{}, z)), F.p_sand(F.pot(F.A{}, z)), F.p_made(F.pot(F.A{}, z)), F.p_left(F.pot(F.A{}, z)), F.p_prog(F.pot(F.A{}, z)), a, s, Nat.add(m, k), left, qq, d)
      did), cr, (%fire_is(e, gear) : Ck.Fired(_, m, k, Ov.hand(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.A{}, z, rest, Ff.e_q(e)))
      fd), fi)

def turn_a_out(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{0n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{0n, rest}), +runs: Ff.Runs(e, ms, z0, z), o: Ov.Out, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{0n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.A{}, z, o), Ov.still(F.A{}, rest, o)) : B.Work}, +y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.A{}, z, rest, Ff.e_q(e), o)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{0n, rest}))):
  match o:
    case Ov.Out{+a, +s, +m, +qq, +turn, +left, +d, +k, +strip, +woke, +g}:
      turn_a_in(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a, s, m, qq, turn, left, d, k, strip, woke, g, eq, y)

def turn_a_go(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{0n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{0n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: Ov.Goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.A{}, z, rest, Ff.e_q(e), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{0n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{0n, rest}))):
  (+o, y) = h
  (eq, fa) = y
  turn_a_out(e, n, z0, z, rest, ms, gear, facts, fuel, runs, o, eq, fa)

def turn_a_craft(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{0n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{0n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: M.Both(Cr.Craft(Ff.e_t(e), F.p_left(F.pot(F.A{}, z)), F.p_prog(F.pot(F.A{}, z))), Fl.Lane(Ff.e_q(e), Fm.src_lane(Ov.src(F.A{})), Fm.my_lane(Ov.src(F.A{}), z)))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{0n, rest}))):
  (+cr, la) = h
  turn_a_go(e, n, z0, z, rest, ms, gear, facts, fuel, runs, Ov.oven_goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.A{}, z, rest, Ff.e_q(e), fit_of(e, gear), cr, la))

law turn_a:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{0n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{0n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{0n, rest})))

def turn_a(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  turn_a_craft(e, n, z0, z, rest, ms, gear, facts, fuel, runs, craft_a(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{0n, rest}, silica(e, Ff.core(z), F.z_done(z), Con{0n, rest}, facts)))

def turn_e_all(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{9n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{9n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +k: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.E{}, z, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}), Ov.still(F.E{}, rest, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) : B.Work}, +did: Ck.Did(Ff.e_t(e), F.had_of(Ff.e_b(e)), F.p_coal(F.pot(F.E{}, z)), F.p_sand(F.pot(F.E{}, z)), F.p_made(F.pot(F.E{}, z)), F.p_left(F.pot(F.E{}, z)), F.p_prog(F.pot(F.E{}, z)), a, s, Nat.add(m, k), left, qq, d), +cr: Cr.Craft(Ff.e_t(e), left, qq), +fd: Ck.Fired(Ff.e_fire(e), m, k, Ov.hand(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.E{}, z, rest, Ff.e_q(e))), +fi: Fl.Filled(Ff.e_q(e), Ov.src(F.E{}), k, Fm.my_lane(Ov.src(F.E{}), z), strip, woke)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest}))):
  add(e, n, z0, z, ms, rest, Ff.Cook{F.E{}, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}}, M.wake(woke, 6n, rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest})), eq,
    Ho.hold_e_pot(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, fit_of(e, gear), m, k, left, qq, strip, woke, cr, yield_work(F.p_made(F.pot(F.E{}, z)), F.p_left(F.pot(F.E{}, z)), Nat.add(m, k), left, yields(Ff.e_t(e), F.had_of(Ff.e_b(e)), F.p_coal(F.pot(F.E{}, z)), F.p_sand(F.pot(F.E{}, z)), F.p_made(F.pot(F.E{}, z)), F.p_left(F.pot(F.E{}, z)), F.p_prog(F.pot(F.E{}, z)), a, s, Nat.add(m, k), left, qq, d, did)), fd, fi, put_or(k, Ff.e_q(e), Ov.src(F.E{}), Fm.my_lane(Ov.src(F.E{}), z), strip, woke, fi), facts),
    Hm.fuel_put_sc(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 9n, rest, strip, woke, fuel, put_or(k, Ff.e_q(e), Ov.src(F.E{}), Fm.my_lane(Ov.src(F.E{}), z), strip, woke, fi)), (did, filled_many(Ff.e_q(e), Ov.src(F.E{}), k, Fm.my_lane(Ov.src(F.E{}), z), strip, woke, fi)), new_of(e, Ff.core(z), 9n, rest, F.z_done(z), {==}, facts), (facts, runs))

def turn_e_in(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{9n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{9n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +k: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.E{}, z, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}), Ov.still(F.E{}, rest, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) : B.Work}, y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.E{}, z, rest, Ff.e_q(e), Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest}))):
  (+did, (+cr, (+fd, (+hd, fi)))) = y
  turn_e_all(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a, s, m, qq, turn, left, d, k, strip, woke, g, eq,
    (%ready_is(Ff.e_k(e), F.had_of(Ff.e_b(e)), F.p_made(F.pot(F.E{}, z)), warm_is(e, gear), made_e(F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), few(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{9n, rest}, facts))) : Ck.Did(Ff.e_t(e), _, F.p_coal(F.pot(F.E{}, z)), F.p_sand(F.pot(F.E{}, z)), F.p_made(F.pot(F.E{}, z)), F.p_left(F.pot(F.E{}, z)), F.p_prog(F.pot(F.E{}, z)), a, s, Nat.add(m, k), left, qq, d)
      did), cr, (%fire_is(e, gear) : Ck.Fired(_, m, k, Ov.hand(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.E{}, z, rest, Ff.e_q(e)))
      fd), fi)

def turn_e_out(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{9n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{9n, rest}), +runs: Ff.Runs(e, ms, z0, z), o: Ov.Out, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.E{}, z, o), Ov.still(F.E{}, rest, o)) : B.Work}, +y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.E{}, z, rest, Ff.e_q(e), o)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest}))):
  match o:
    case Ov.Out{+a, +s, +m, +qq, +turn, +left, +d, +k, +strip, +woke, +g}:
      turn_e_in(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a, s, m, qq, turn, left, d, k, strip, woke, g, eq, y)

def turn_e_go(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{9n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{9n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: Ov.Goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.E{}, z, rest, Ff.e_q(e), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest}))):
  (+o, y) = h
  (eq, fa) = y
  turn_e_out(e, n, z0, z, rest, ms, gear, facts, fuel, runs, o, eq, fa)

def turn_e_craft(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{9n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{9n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: M.Both(Cr.Craft(Ff.e_t(e), F.p_left(F.pot(F.E{}, z)), F.p_prog(F.pot(F.E{}, z))), Fl.Lane(Ff.e_q(e), Fm.src_lane(Ov.src(F.E{})), Fm.my_lane(Ov.src(F.E{}), z)))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest}))):
  (+cr, la) = h
  turn_e_go(e, n, z0, z, rest, ms, gear, facts, fuel, runs, Ov.oven_goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.E{}, z, rest, Ff.e_q(e), fit_of(e, gear), cr, la))

law turn_e:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{9n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{9n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest})))

def turn_e(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  turn_e_craft(e, n, z0, z, rest, ms, gear, facts, fuel, runs, craft_e(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{9n, rest}, silica(e, Ff.core(z), F.z_done(z), Con{9n, rest}, facts)))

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
  +e: {Nat.add(m, n) == 1n+made : Nat}, +a: {left == 0n : Nat}, +b: {l == 39n : Nat}, h: St.OneOf({Nat.add(m, n) == made : Nat}, St.OneOf(T.Le(1n, n), Fl.Refused(False{}, s)))) -> Bare(m, n, left, l):
  match h:
    case Inl{+x}:
      Empty.absurd(Bare(m, n, left, l), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.V{0n}}], [made, Nat.add(m, n)], (A.le_of_eq(1n+made, Nat.add(m, n), Equal.sym(Nat, Nat.add(m, n), 1n+made, e)), (A.le_of_eq(Nat.add(m, n), made, x), Unit{})), {==})))
    case Inr{Inl{+p}}:
      bare_some(m, n, made, left, l, z, e, a, b, p)
    case Inr{Inr{+y}}:
      Empty.absurd(Bare(m, n, left, l), Op.never_refused(q, f, s, row, me, le, ve, tl, t1, (%a : Op.Cee(q, s, me, le, _, ve, 0n, tl)
        c), y))

def bare_of(+q: Fl.Gear, +f: Fl.Fit(q), +s: F.Strip, +me: Nat, +le: Nat, +ve: Nat, +tl: Nat, +m: Nat, +n: Nat, +made: Nat, +left: Nat, +l: Nat, +z: {made == 0n : Nat}, +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)), +t1: T.Le(tl, 1n), +c: Op.Cee(q, s, me, le, left, ve, 0n, tl),
  +h: St.OneOf({Nat.add(m, n) == made : Nat}, St.OneOf(T.Le(1n, n), Fl.Refused(False{}, s))), y: Yields(made, left, Nat.add(m, n), l)) -> Bare(m, n, left, l):
  match y:
    case Inl{(e, b)}:
      bare_none(m, n, made, left, l, z, e, b)
    case Inr{(e, y1)}:
      (a, b) = y1
      bare_end(q, f, s, me, le, ve, tl, m, n, made, left, l, z, row, t1, c, e, a, b, h)

def turn_r_all(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{3n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{3n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +k: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{3n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.R{}, z, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}), Ov.still(F.R{}, rest, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) : B.Work}, +did: Ck.Did(Ff.e_t(e), F.had_of(Ff.e_b(e)), F.p_coal(F.pot(F.R{}, z)), F.p_sand(F.pot(F.R{}, z)), F.p_made(F.pot(F.R{}, z)), F.p_left(F.pot(F.R{}, z)), F.p_prog(F.pot(F.R{}, z)), a, s, Nat.add(m, k), left, qq, d), +cr: Cr.Craft(Ff.e_t(e), left, qq), +br: Bare(m, k, F.p_left(F.pot(F.R{}, z)), left), +fi: Fl.Filled(Ff.e_q(e), Ov.src(F.R{}), k, Fm.my_lane(Ov.src(F.R{}), z), strip, woke)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{3n, rest}))):
  add(e, n, z0, z, ms, rest, Ff.Cook{F.R{}, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}}, M.wake(woke, 6n, rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{3n, rest})), eq,
    (%Equal.sym(Nat, m, 0n, bare_m(m, k, F.p_left(F.pot(F.R{}, z)), left, br)) : Ff.Facts(e, Ff.Core{F.p_made(F.z_a(z)), _, F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), left, F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), qq, F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), strip, F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z))}, Con{3n, F.z_done(z)}, M.wake(woke, 6n, rest))
      Ho.hold_r_pot(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, fit_of(e, gear), k, left, qq, strip, woke, cr, bare_work(m, k, F.p_left(F.pot(F.R{}, z)), left, br), bare_one(m, k, F.p_left(F.pot(F.R{}, z)), left, br), fi, put_or(k, Ff.e_q(e), Ov.src(F.R{}), Fm.my_lane(Ov.src(F.R{}), z), strip, woke, fi), facts)),
    Hm.fuel_put_sc(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 3n, rest, strip, woke, fuel, put_or(k, Ff.e_q(e), Ov.src(F.R{}), Fm.my_lane(Ov.src(F.R{}), z), strip, woke, fi)), (did, filled_many(Ff.e_q(e), Ov.src(F.R{}), k, Fm.my_lane(Ov.src(F.R{}), z), strip, woke, fi)), new_of(e, Ff.core(z), 3n, rest, F.z_done(z), {==}, facts), (facts, runs))

def turn_r_in(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{3n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{3n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +k: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{3n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.R{}, z, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g}), Ov.still(F.R{}, rest, Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) : B.Work}, y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.R{}, z, rest, Ff.e_q(e), Ov.Out{a, s, m, qq, turn, left, d, k, strip, woke, g})) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{3n, rest}))):
  (+did, (+cr, (+fd, (+hd, fi)))) = y
  turn_r_all(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a, s, m, qq, turn, left, d, k, strip, woke, g, eq,
    (%ready_is(Ff.e_k(e), F.had_of(Ff.e_b(e)), F.p_made(F.pot(F.R{}, z)), warm_is(e, gear), made_r(F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), few(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{3n, rest}, facts))) : Ck.Did(Ff.e_t(e), _, F.p_coal(F.pot(F.R{}, z)), F.p_sand(F.pot(F.R{}, z)), F.p_made(F.pot(F.R{}, z)), F.p_left(F.pot(F.R{}, z)), F.p_prog(F.pot(F.R{}, z)), a, s, Nat.add(m, k), left, qq, d)
      did), cr, bare_of(Ff.e_q(e), fit_of(e, gear), F.z_c(z), F.p_made(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), L.count(rest, 6n), m, k, F.p_made(F.pot(F.R{}, z)), F.p_left(F.pot(F.R{}, z)), left, empty_r(F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), few(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{3n, rest}, facts)),
      Fl.lane_row(Ff.e_q(e), F.Cee{}, F.z_c(z), M.snd(Cr.Craft(Ff.e_t(e), F.p_left(F.pot(F.R{}, z)), F.p_prog(F.pot(F.R{}, z))), Fl.Lane(Ff.e_q(e), F.Cee{}, F.z_c(z)), craft_r(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{3n, rest}, silica(e, Ff.core(z), F.z_done(z), Con{3n, rest}, facts)))),
      todo_most(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{3n, rest}, 6n, {==}, facts),
      (%new_of(e, Ff.core(z), 3n, rest, F.z_done(z), {==}, facts) : Op.Cee(Ff.e_q(e), F.z_c(z), F.p_made(F.z_e(z)), F.p_left(F.z_e(z)), F.p_left(F.pot(F.R{}, z)), L.count(F.z_done(z), 9n), _, L.count(rest, 6n))
        cee_at(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{3n, rest}, silica(e, Ff.core(z), F.z_done(z), Con{3n, rest}, facts))), hd,
      yields(Ff.e_t(e), Ov.ready(Ff.e_k(e), F.R{}, z), F.p_coal(F.pot(F.R{}, z)), F.p_sand(F.pot(F.R{}, z)), F.p_made(F.pot(F.R{}, z)), F.p_left(F.pot(F.R{}, z)), F.p_prog(F.pot(F.R{}, z)), a, s, Nat.add(m, k), left, qq, d, did)), fi)

def turn_r_out(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{3n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{3n, rest}), +runs: Ff.Runs(e, ms, z0, z), o: Ov.Out, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{3n, rest})) == F.work_at(Ff.e_b(e), Ov.after(F.R{}, z, o), Ov.still(F.R{}, rest, o)) : B.Work}, +y: Ov.Fact(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.R{}, z, rest, Ff.e_q(e), o)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{3n, rest}))):
  match o:
    case Ov.Out{+a, +s, +m, +qq, +turn, +left, +d, +k, +strip, +woke, +g}:
      turn_r_in(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a, s, m, qq, turn, left, d, k, strip, woke, g, eq, y)

def turn_r_go(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{3n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{3n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: Ov.Goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.R{}, z, rest, Ff.e_q(e), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{3n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{3n, rest}))):
  (+o, y) = h
  (eq, fa) = y
  turn_r_out(e, n, z0, z, rest, ms, gear, facts, fuel, runs, o, eq, fa)

def turn_r_craft(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{3n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{3n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: M.Both(Cr.Craft(Ff.e_t(e), F.p_left(F.pot(F.R{}, z)), F.p_prog(F.pot(F.R{}, z))), Fl.Lane(Ff.e_q(e), Fm.src_lane(Ov.src(F.R{})), Fm.my_lane(Ov.src(F.R{}), z)))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{3n, rest}))):
  (+cr, la) = h
  turn_r_go(e, n, z0, z, rest, ms, gear, facts, fuel, runs, Ov.oven_goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.R{}, z, rest, Ff.e_q(e), fit_of(e, gear), cr, la))

law turn_r:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{3n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{3n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{3n, rest})))

def turn_r(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  turn_r_craft(e, n, z0, z, rest, ms, gear, facts, fuel, runs, craft_r(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{3n, rest}, silica(e, Ff.core(z), F.z_done(z), Con{3n, rest}, facts)))
