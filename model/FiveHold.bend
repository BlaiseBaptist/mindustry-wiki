import Base
import ./Arith.bend as A
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FiveFacts.bend as Ff
import ./FiveLanes.bend as Fl
import ./FiveMoves.bend as Fm
import ./FiveOpen.bend as Op
import ./FiveOrder.bend as Od
import ./FiveShip.bend as Sh
import ./FiveSilica.bend as Sa
import ./FiveSilicaMore.bend as Sm
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# Every kind of visit keeps the facts of FiveFacts.bend: the order, the silicon,
# the coal belt, and what is left of the updates. In terms of the core of the state.
# Written by explore/three/gen/hold5.py.

# ---- What the order says of one block ----

def one_zero(b: Bool, +s: Nat, +x: Nat, +y: Nat, +h: {Nat.add(s, Nat.add(Nat.add(M.ones(b), x), y)) == 1n : Nat}) -> Od.At(b, s, 0n):
  match b:
    case False{}:
      Unit{}
    case True{}:
      A.le_zero(s, T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.K{1n}}], [s, x, y], (A.le_of_eq(Nat.add(s, Nat.add(Nat.add(1n, x), y)), 1n, h), Unit{}), {==}))

# Who is listed is awake.
def awake(ps: +List<Od.Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: Od.Ord(ps, Con{i, rest}, done)) -> Od.Slept(ps, i, 0n):
  match ps:
    case Nil{}:
      Unit{}
    case Con{Od.Place{+j, +s}, r}:
      (e, t) = h
      (one_zero(Nat.is_eq(i, j), s, L.count(rest, j), L.count(done, j), e), awake(r, i, rest, done, t))

def one_most(b: Bool, +i: Nat, +j: Nat, +s: Nat, +todo: +List<Nat>, +done: +List<Nat>, +e: {Nat.is_eq(i, j) == b : Bool}, +h: {Nat.add(s, Nat.add(L.count(todo, j), L.count(done, j))) == 1n : Nat}, +l: {(b || False{}) == True{} : Bool}) -> T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n):
  match b:
    case False{}:
      Empty.absurd(T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n), A.false_true(l))
    case True{}:
      %Equal.sym(Nat, i, j, A.eq_of_is_eq(i, j, e)) : T.Le(Nat.add(L.count(todo, _), L.count(done, _)), 1n)
      A.le_trans(Nat.add(L.count(todo, j), L.count(done, j)), Nat.add(s, Nat.add(L.count(todo, j), L.count(done, j))), 1n, A.le_add_l(s, Nat.add(L.count(todo, j), L.count(done, j))), A.le_of_eq(Nat.add(s, Nat.add(L.count(todo, j), L.count(done, j))), 1n, h))

def most_or(b: Bool, +i: Nat, +j: Nat, +s: Nat, +todo: +List<Nat>, +done: +List<Nat>, +e: {Nat.is_eq(i, j) == b : Bool}, +h: {Nat.add(s, Nat.add(L.count(todo, j), L.count(done, j))) == 1n : Nat}, +c: Bool, +l: {(b || c) == True{} : Bool}, more: {c == True{} : Bool} -> T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n)) -> T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n):
  match b:
    case False{}:
      more(l)
    case True{}:
      one_most(True{}, i, j, s, todo, done, e, h, {==})

# A block of the print is once in the lists at most.
def most(ps: +List<Od.Place>, +i: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(ps, todo, done), +l: M.Yes(Od.listed(ps, i))) -> T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n):
  match ps:
    case Nil{}:
      Empty.absurd(T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n), A.false_true(l))
    case Con{Od.Place{+j, +s}, +r}:
      (+e, t) = h
      most_or(Nat.is_eq(i, j), i, j, s, todo, done, {==}, e, Od.listed(r, i), l, m => most(r, i, todo, done, t, m))

def most_todo(+a: Nat, +b: Nat, +h: T.Le(Nat.add(a, b), 1n)) -> T.Le(a, 1n):
  A.le_trans(a, Nat.add(a, b), 1n, A.le_add_r(a, b), h)

def most_done(+a: Nat, +b: Nat, +h: T.Le(Nat.add(a, b), 1n)) -> T.Le(b, 1n):
  A.le_trans(b, Nat.add(a, b), 1n, A.le_add_l(a, b), h)

def self_eq(n: Nat) -> {Nat.is_eq(n, n) == True{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      self_eq(m)

def fresh_of(+b: Bool, +x: Nat, +y: Nat, +e: {b == True{} : Bool}, +h: T.Le(Nat.add(Nat.add(M.ones(b), x), y), 1n)) -> {y == 0n : Nat}:
  A.le_zero(y, T.lin(T.Claim{T.V{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1n}}], [x, y], ((%e : T.Le(Nat.add(Nat.add(M.ones(_), x), y), 1n)
    h), Unit{}), {==}))

# Who is listed wasn't visited.
def fresh(+ps: +List<Od.Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +h: Od.Ord(ps, Con{i, rest}, done), +l: M.Yes(Od.listed(ps, i))) -> {L.count(done, i) == 0n : Nat}:
  fresh_of(Nat.is_eq(i, i), L.count(rest, i), L.count(done, i), self_eq(i), most(ps, i, Con{i, rest}, done, h, l))

# ---- The order after a visit ----

def Listed(+ps: +List<Od.Place>, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both(Od.Ord(ps, todo, done), Od.Only(ps, todo))

def plain(+ps: +List<Od.Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +h: Od.Ord(ps, Con{i, rest}, done), +o: Od.Only(ps, Con{i, rest})) -> Listed(ps, rest, Con{i, done}):
  (Od.ord_on(ps, i, rest, done, h), M.snd(M.Yes(Od.listed(ps, i)), Od.Only(ps, rest), o))

# A visited belt sleeps now (off) or is awake.
def belt(off: Bool, +ps: +List<Od.Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +h: Od.Ord(ps, Con{i, rest}, done), +o: Od.Only(ps, Con{i, rest})) -> Listed(Od.put(ps, i, M.ones(off)), Sh.todo_of(off, rest), Sh.done_of(off, i, done)):
  match off:
    case True{}:
      (Od.ord_off(ps, i, rest, done, h), Od.only_put(M.swap(rest), ps, i, 1n, Od.only_swap(rest, ps, M.snd(M.Yes(Od.listed(ps, i)), Od.Only(ps, rest), o))))
    case False{}:
      (Od.ord_wake(False{}, ps, i, rest, Con{i, done}, awake(ps, i, rest, done, h), Od.ord_on(ps, i, rest, done, h)), Od.only_put(rest, ps, i, 0n, M.snd(M.Yes(Od.listed(ps, i)), Od.Only(ps, rest), o)))

# A visited block puts items on belt j.
def woken(+b: Bool, +ps: +List<Od.Place>, +i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +h: Od.Ord(ps, Con{i, rest}, done), +o: Od.Only(ps, Con{i, rest}), +a: Od.Slept(ps, j, M.ones(b)), +l: M.Yes(Od.listed(ps, j))) -> Listed(Od.put(ps, j, 0n), M.wake(b, j, rest), Con{i, done}):
  (Od.ord_wake(b, ps, j, rest, Con{i, done}, a, Od.ord_on(ps, i, rest, done, h)), Od.only_put(M.wake(b, j, rest), ps, j, 0n, Od.only_wake(b, ps, j, rest, M.snd(M.Yes(Od.listed(ps, i)), Od.Only(ps, rest), o), l)))

# ---- The lists' counts ----

def count_woke(b: Bool, +j: Nat, +rest: +List<Nat>, +k: Nat) -> T.Le(L.count(rest, k), L.count(M.wake(b, j, rest), k)):
  match b:
    case False{}:
      A.le_refl(L.count(rest, k))
    case True{}:
      %Equal.sym(Nat, L.count(List.append(&2, Nat, rest, [j]), k), Nat.add(M.ones(Nat.is_eq(j, k)), L.count(rest, k)), Od.count_end(rest, j, k)) : T.Le(L.count(rest, k), _)
      A.le_add_l(M.ones(Nat.is_eq(j, k)), L.count(rest, k))

def count_off(b: Bool, +rest: +List<Nat>, +k: Nat) -> T.Le(L.count(rest, k), L.count(Sh.todo_of(b, rest), k)):
  match b:
    case False{}:
      A.le_refl(L.count(rest, k))
    case True{}:
      %Equal.sym(Nat, L.count(M.swap(rest), k), L.count(rest, k), Or.count_swap(rest, k)) : T.Le(L.count(rest, k), _)
      A.le_refl(L.count(rest, k))

def done_off(b: Bool, +i: Nat, +done: +List<Nat>, +k: Nat, +e: {Nat.is_eq(i, k) == False{} : Bool}) -> {L.count(Sh.done_of(b, i, done), k) == L.count(done, k) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_eq(i, k), False{}, e) : {Nat.add(M.ones(_), L.count(done, k)) == L.count(done, k) : Nat}
      {==}

def known_off(b: Bool, +i: Nat, +done: +List<Nat>, +e: M.Yes(Od.listed(Ff.names(), i)), +h: Od.Only(Ff.names(), done)) -> Od.Only(Ff.names(), Sh.done_of(b, i, done)):
  match b:
    case True{}:
      h
    case False{}:
      (e, h)

def late_up(+s: F.Strip, +n: Nat, +m: Nat, +le: T.Le(n, m), h: Ff.Late(s, n)) -> Ff.Late(s, m):
  match h:
    case Inl{a}:
      Inl{A.le_trans(1n, n, m, a, le)}
    case Inr{b}:
      Inr{b}

def len_off(b: Bool, +rest: +List<Nat>) -> {M.len(Sh.todo_of(b, rest)) == M.len(rest) : Nat}:
  match b:
    case True{}:
      Od.len_swap(rest)
    case False{}:
      {==}

def ones_most(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# ---- The silicon when the lists get longer ----

def relist(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +c1: T.Le(tc, t1), +c2: T.Le(tj, t2), +c3: T.Le(ti, t3), +h: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti})) -> Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, t1, t2, t3}):
  Sm.list_i(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, t1, t2, ti, t3, c3, Sm.list_j(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, t1, tj, ti, t2, c2, Sm.list_c(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, t1, c1, h)))

# ---- Visits that touch no silicon ----

def hold_end_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{12n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{12n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{12n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{12n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{12n, done}, rest):
  +lo = {plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 12n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{12n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{12n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{12n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest), lo), (hsi, (ka, (ar, (yq, (lq, ({==}, kn))))))))

# The phase end.
law hold_end:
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
  for +rest: +List<Nat>
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{12n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{12n, done}, rest)

def hold_end(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_end_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, od, on, hsi, ka, ar, yq, lq, kn)

def hold_out19_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{19n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{19n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{19n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{19n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{19n, done}, rest):
  +lo = {plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 19n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{19n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{19n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{19n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest), lo), (hsi, (ka, (ar, (yq, (lq, ({==}, kn))))))))

# A way out.
law hold_out19:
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
  for +rest: +List<Nat>
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{19n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{19n, done}, rest)

def hold_out19(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_out19_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, od, on, hsi, ka, ar, yq, lq, kn)

def hold_out20_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{20n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{20n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{20n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{20n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{20n, done}, rest):
  +lo = {plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 20n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{20n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{20n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{20n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest), lo), (hsi, (ka, (ar, (yq, (lq, ({==}, kn))))))))

# A way out.
law hold_out20:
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
  for +rest: +List<Nat>
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{20n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{20n, done}, rest)

def hold_out20(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_out20_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, od, on, hsi, ka, ar, yq, lq, kn)

def hold_out21_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{21n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{21n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{21n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{21n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{21n, done}, rest):
  +lo = {plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 21n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{21n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{21n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest, Con{21n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), rest), lo), (hsi, (ka, (ar, (yq, (lq, ({==}, kn))))))))

# A way out.
law hold_out21:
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
  for +rest: +List<Nat>
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{21n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{21n, done}, rest)

def hold_out21(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_out21_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, od, on, hsi, ka, ar, yq, lq, kn)

def hold_six_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +u1: F.Arm, +ar1: Ff.Arms(u1, v), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{2n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{2n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{2n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{2n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u1, v, ys}, Con{2n, done}, rest):
  +lo = {plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 2n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u1, v, ys}), rest, Con{2n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u1, v, ys}), rest, Con{2n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u1, v, ys}), rest), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u1, v, ys}), rest, Con{2n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u1, v, ys}), rest), lo), (hsi, (ka, (ar1, (yq, (lq, ({==}, kn))))))))

# The unloader 6, but for silicon.
law hold_six:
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
  for +rest: +List<Nat>
  for +u1: F.Arm
  for +ar1: Ff.Arms(u1, v)
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{2n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u1, v, ys}, Con{2n, done}, rest)

def hold_six(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, u1, ar1, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_six_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, u1, ar1, od, on, hsi, ka, ar, yq, lq, kn)

def hold_eight_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +v1: F.Arm, +ar1: Ff.Arms(u, v1), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{8n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{8n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{8n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{8n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v1, ys}, Con{8n, done}, rest):
  +lo = {plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 8n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v1, ys}), rest, Con{8n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v1, ys}), rest, Con{8n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v1, ys}), rest), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v1, ys}), rest, Con{8n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v1, ys}), rest), lo), (hsi, (ka, (ar1, (yq, (lq, ({==}, kn))))))))

# The unloader 8.
law hold_eight:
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
  for +rest: +List<Nat>
  for +v1: F.Arm
  for +ar1: Ff.Arms(u, v1)
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{8n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v1, ys}, Con{8n, done}, rest)

def hold_eight(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, v1, ar1, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_eight_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, v1, ar1, od, on, hsi, ka, ar, yq, lq, kn)

def hold_link_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{14n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{14n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{14n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{14n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, True{}}, Con{14n, done}, rest):
  +lo = {plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 14n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, True{}}), rest, Con{14n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, True{}}), rest, Con{14n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, True{}}), rest), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, True{}}), rest, Con{14n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, True{}}), rest), lo), (hsi, (ka, (ar, (Equal.cong(Nat, Nat, n => 1n+n, 0n, L.count(done, 14n), Equal.sym(Nat, L.count(done, 14n), 0n, fresh(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 14n, rest, done, od, {==}))), (lq, ({==}, kn))))))))

# The phase conveyor outside.
law hold_link:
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
  for +rest: +List<Nat>
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{14n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, True{}}, Con{14n, done}, rest)

def hold_link(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_link_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, od, on, hsi, ka, ar, yq, lq, kn)

# ---- The belts ----

def hold_n1_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +n9: Nat, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{17n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{17n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{17n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{17n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n9, n2, u, v, ys}, Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), Sh.todo_of(Nat.is_eq(n9, 60n), rest)):
  +lo = {belt(Nat.is_eq(n9, 60n), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 17n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n9, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(n9, 60n), rest), Sh.done_of(Nat.is_eq(n9, 60n), 17n, done))}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n9, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(n9, 60n), rest), Sh.done_of(Nat.is_eq(n9, 60n), 17n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n9, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(n9, 60n), rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n9, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(n9, 60n), rest), Sh.done_of(Nat.is_eq(n9, 60n), 17n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n9, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(n9, 60n), rest)), lo), ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 9n), L.count(done, 9n), done_off(Nat.is_eq(n9, 60n), 17n, done, 9n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 0n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 3n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 5n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 7n), _, L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 7n), L.count(done, 7n), done_off(Nat.is_eq(n9, 60n), 17n, done, 7n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 0n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 3n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 5n), _, L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 5n), L.count(done, 5n), done_off(Nat.is_eq(n9, 60n), 17n, done, 5n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 0n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 3n), _, L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 3n), L.count(done, 3n), done_off(Nat.is_eq(n9, 60n), 17n, done, 3n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 0n), _, L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 0n), L.count(done, 0n), done_off(Nat.is_eq(n9, 60n), 17n, done, 0n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, _, L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n)})
      relist(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n), count_off(Nat.is_eq(n9, 60n), rest, 6n), count_off(Nat.is_eq(n9, 60n), rest, 15n), count_off(Nat.is_eq(n9, 60n), rest, 16n), hsi)))))), (ka, (ar, ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), 14n), L.count(done, 14n), done_off(Nat.is_eq(n9, 60n), 17n, done, 14n, {==})) : {M.ones(ys) == _ : Nat}
      yq), (late_up(sk, L.count(rest, 13n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 13n), count_off(Nat.is_eq(n9, 60n), rest, 13n), lq), known_off(Nat.is_eq(n9, 60n), 17n, done, {==}, kn))))))))

# The empty belt 17.
law hold_n1:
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
  for +rest: +List<Nat>
  for +n9: Nat
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{17n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n9, n2, u, v, ys}, Sh.done_of(Nat.is_eq(n9, 60n), 17n, done), Sh.todo_of(Nat.is_eq(n9, 60n), rest))

def hold_n1(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, n9, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_n1_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, n9, od, on, hsi, ka, ar, yq, lq, kn)

def hold_n2_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +n9: Nat, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{18n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{18n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{18n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{18n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n9, u, v, ys}, Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), Sh.todo_of(Nat.is_eq(n9, 60n), rest)):
  +lo = {belt(Nat.is_eq(n9, 60n), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 18n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n9, u, v, ys}), Sh.todo_of(Nat.is_eq(n9, 60n), rest), Sh.done_of(Nat.is_eq(n9, 60n), 18n, done))}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n9, u, v, ys}), Sh.todo_of(Nat.is_eq(n9, 60n), rest), Sh.done_of(Nat.is_eq(n9, 60n), 18n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n9, u, v, ys}), Sh.todo_of(Nat.is_eq(n9, 60n), rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n9, u, v, ys}), Sh.todo_of(Nat.is_eq(n9, 60n), rest), Sh.done_of(Nat.is_eq(n9, 60n), 18n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n9, u, v, ys}), Sh.todo_of(Nat.is_eq(n9, 60n), rest)), lo), ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 9n), L.count(done, 9n), done_off(Nat.is_eq(n9, 60n), 18n, done, 9n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 0n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 3n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 5n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 7n), _, L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 7n), L.count(done, 7n), done_off(Nat.is_eq(n9, 60n), 18n, done, 7n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 0n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 3n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 5n), _, L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 5n), L.count(done, 5n), done_off(Nat.is_eq(n9, 60n), 18n, done, 5n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 0n), L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 3n), _, L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 3n), L.count(done, 3n), done_off(Nat.is_eq(n9, 60n), 18n, done, 3n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 0n), _, L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 0n), L.count(done, 0n), done_off(Nat.is_eq(n9, 60n), 18n, done, 0n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, _, L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n)})
      relist(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 16n), count_off(Nat.is_eq(n9, 60n), rest, 6n), count_off(Nat.is_eq(n9, 60n), rest, 15n), count_off(Nat.is_eq(n9, 60n), rest, 16n), hsi)))))), (ka, (ar, ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), 14n), L.count(done, 14n), done_off(Nat.is_eq(n9, 60n), 18n, done, 14n, {==})) : {M.ones(ys) == _ : Nat}
      yq), (late_up(sk, L.count(rest, 13n), L.count(Sh.todo_of(Nat.is_eq(n9, 60n), rest), 13n), count_off(Nat.is_eq(n9, 60n), rest, 13n), lq), known_off(Nat.is_eq(n9, 60n), 18n, done, {==}, kn))))))))

# The empty belt 18.
law hold_n2:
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
  for +rest: +List<Nat>
  for +n9: Nat
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{18n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n9, u, v, ys}, Sh.done_of(Nat.is_eq(n9, 60n), 18n, done), Sh.todo_of(Nat.is_eq(n9, 60n), rest))

def hold_n2(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, n9, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_n2_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, n9, od, on, hsi, ka, ar, yq, lq, kn)

def hold_coal_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +ka1: Ff.Kay(Ff.e_d(e), s), +lo1: {F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{13n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{13n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{13n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{13n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}, Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)):
  +lo = {belt(Nat.is_eq(F.s_nap(s), 60n), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 13n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done))}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), lo), ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 9n), L.count(done, 9n), done_off(Nat.is_eq(F.s_nap(s), 60n), 13n, done, 9n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 3n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 5n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 7n), _, L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 7n), L.count(done, 7n), done_off(Nat.is_eq(F.s_nap(s), 60n), 13n, done, 7n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 3n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 5n), _, L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 5n), L.count(done, 5n), done_off(Nat.is_eq(F.s_nap(s), 60n), 13n, done, 5n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 3n), _, L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 3n), L.count(done, 3n), done_off(Nat.is_eq(F.s_nap(s), 60n), 13n, done, 3n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 0n), _, L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 0n), L.count(done, 0n), done_off(Nat.is_eq(F.s_nap(s), 60n), 13n, done, 0n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, _, L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      relist(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 6n), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 15n), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 16n), hsi)))))), (ka1, (ar, ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), 14n), L.count(done, 14n), done_off(Nat.is_eq(F.s_nap(s), 60n), 13n, done, 14n, {==})) : {M.ones(ys) == _ : Nat}
      yq), (Inr{lo1}, known_off(Nat.is_eq(F.s_nap(s), 60n), 13n, done, {==}, kn))))))))

# The coal belt.
law hold_coal:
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
  for +rest: +List<Nat>
  for +s: F.Strip
  for +ka1: Ff.Kay(Ff.e_d(e), s)
  for +lo1: {F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{13n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}, Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 13n, done), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest))

def hold_coal(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, ka1, lo1, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_coal_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, ka1, lo1, od, on, hsi, ka, ar, yq, lq, kn)

def hold_i_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(si)))), +la1: Fl.Lane(Ff.e_q(e), F.Eye{}, s), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{16n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{16n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{16n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{16n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}, Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)):
  +lo = {belt(Nat.is_eq(F.s_nap(s), 60n), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 16n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done))}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), lo), ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 9n), L.count(done, 9n), done_off(Nat.is_eq(F.s_nap(s), 60n), 16n, done, 9n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 3n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 5n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 7n), _, L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 7n), L.count(done, 7n), done_off(Nat.is_eq(F.s_nap(s), 60n), 16n, done, 7n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 3n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 5n), _, L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 5n), L.count(done, 5n), done_off(Nat.is_eq(F.s_nap(s), 60n), 16n, done, 5n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 3n), _, L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 3n), L.count(done, 3n), done_off(Nat.is_eq(F.s_nap(s), 60n), 16n, done, 3n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 0n), _, L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 0n), L.count(done, 0n), done_off(Nat.is_eq(F.s_nap(s), 60n), 16n, done, 0n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, _, L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      relist(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), 0n, L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 6n), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 15n), A.zero_le(L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)), Sa.belt_i(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), 1n+L.count(rest, 16n), s, fa, la1, most_todo(1n+L.count(rest, 16n), L.count(done, 16n), most(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 16n, Con{16n, rest}, done, od, {==})), hsi))))))), (ka, (ar, ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), 14n), L.count(done, 14n), done_off(Nat.is_eq(F.s_nap(s), 60n), 16n, done, 14n, {==})) : {M.ones(ys) == _ : Nat}
      yq), (late_up(sk, L.count(rest, 13n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 13n), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 13n), lq), known_off(Nat.is_eq(F.s_nap(s), 60n), 16n, done, {==}, kn))))))))

# The belt i.
law hold_i:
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
  for +rest: +List<Nat>
  for +s: F.Strip
  for +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(si))))
  for +la1: Fl.Lane(Ff.e_q(e), F.Eye{}, s)
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{16n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}, Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 16n, done), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest))

def hold_i(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, fa, la1, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_i_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, fa, la1, od, on, hsi, ka, ar, yq, lq, kn)

def hold_j_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(sj)))), +la1: Fl.Lane(Ff.e_q(e), F.Jay{}, s), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{15n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{15n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{15n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{15n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}, Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)):
  +lo = {belt(Nat.is_eq(F.s_nap(s), 60n), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 15n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done))}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), lo), ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 9n), L.count(done, 9n), done_off(Nat.is_eq(F.s_nap(s), 60n), 15n, done, 9n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 3n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 5n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 7n), _, L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 7n), L.count(done, 7n), done_off(Nat.is_eq(F.s_nap(s), 60n), 15n, done, 7n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 3n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 5n), _, L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 5n), L.count(done, 5n), done_off(Nat.is_eq(F.s_nap(s), 60n), 15n, done, 5n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 3n), _, L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 3n), L.count(done, 3n), done_off(Nat.is_eq(F.s_nap(s), 60n), 15n, done, 3n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 0n), _, L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 0n), L.count(done, 0n), done_off(Nat.is_eq(F.s_nap(s), 60n), 15n, done, 0n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, _, L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      relist(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), 0n, L.count(rest, 16n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 6n), A.zero_le(L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n)), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 16n), Sa.belt_j(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), 1n+L.count(rest, 15n), L.count(rest, 16n), s, fa, la1, most_todo(1n+L.count(rest, 15n), L.count(done, 15n), most(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 15n, Con{15n, rest}, done, od, {==})), hsi))))))), (ka, (ar, ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), 14n), L.count(done, 14n), done_off(Nat.is_eq(F.s_nap(s), 60n), 15n, done, 14n, {==})) : {M.ones(ys) == _ : Nat}
      yq), (late_up(sk, L.count(rest, 13n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 13n), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 13n), lq), known_off(Nat.is_eq(F.s_nap(s), 60n), 15n, done, {==}, kn))))))))

# The belt j.
law hold_j:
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
  for +rest: +List<Nat>
  for +s: F.Strip
  for +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(sj))))
  for +la1: Fl.Lane(Ff.e_q(e), F.Jay{}, s)
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{15n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}, Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 15n, done), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest))

def hold_j(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, fa, la1, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_j_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, fa, la1, od, on, hsi, ka, ar, yq, lq, kn)

def hold_c_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +f: Fl.Fit(Ff.e_q(e)), +ro: Op.Room(Ff.e_q(e)), +hr: Sh.Here, +s: F.Strip, +sd: Nat, +is0: {Sh.strip(Sh.w_of(hr), Sh.z_of(hr)) == sc : F.Strip}, +mo: Sh.Moves(Ff.e_q(e), hr, sc, s, sd), +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(sc)))), +la1: Fl.Lane(Ff.e_q(e), F.Cee{}, s), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{6n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{6n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{6n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{6n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}, Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)):
  +lo = {belt(Nat.is_eq(F.s_nap(s), 60n), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 6n, rest, done, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done))}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done)), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), lo), ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 9n), L.count(done, 9n), done_off(Nat.is_eq(F.s_nap(s), 60n), 6n, done, 9n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 3n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 5n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 7n), _, L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 7n), L.count(done, 7n), done_off(Nat.is_eq(F.s_nap(s), 60n), 6n, done, 7n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 3n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 5n), _, L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 5n), L.count(done, 5n), done_off(Nat.is_eq(F.s_nap(s), 60n), 6n, done, 5n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 0n), L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 3n), _, L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 3n), L.count(done, 3n), done_off(Nat.is_eq(F.s_nap(s), 60n), 6n, done, 3n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 0n), _, L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      (%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 0n), L.count(done, 0n), done_off(Nat.is_eq(F.s_nap(s), 60n), 6n, done, 0n, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, _, L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n)})
      relist(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), 0n, L.count(rest, 15n), L.count(rest, 16n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 15n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 16n), A.zero_le(L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 6n)), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 15n), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 16n), Sa.belt_c(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), 1n+L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), f, ro, hr, s, sd, is0, mo, fa, la1, most_todo(1n+L.count(rest, 6n), L.count(done, 6n), most(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 6n, Con{6n, rest}, done, od, {==})), hsi))))))), (ka, (ar, ((%Equal.sym(Nat, L.count(Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), 14n), L.count(done, 14n), done_off(Nat.is_eq(F.s_nap(s), 60n), 6n, done, 14n, {==})) : {M.ones(ys) == _ : Nat}
      yq), (late_up(sk, L.count(rest, 13n), L.count(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest), 13n), count_off(Nat.is_eq(F.s_nap(s), 60n), rest, 13n), lq), known_off(Nat.is_eq(F.s_nap(s), 60n), 6n, done, {==}, kn))))))))

# The belt c.
law hold_c:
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
  for +rest: +List<Nat>
  for +f: Fl.Fit(Ff.e_q(e))
  for +ro: Op.Room(Ff.e_q(e))
  for +hr: Sh.Here
  for +s: F.Strip
  for +sd: Nat
  for +is0: {Sh.strip(Sh.w_of(hr), Sh.z_of(hr)) == sc : F.Strip}
  for +mo: Sh.Moves(Ff.e_q(e), hr, sc, s, sd)
  for +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(sc))))
  for +la1: Fl.Lane(Ff.e_q(e), F.Cee{}, s)
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{6n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}, Sh.done_of(Nat.is_eq(F.s_nap(s), 60n), 6n, done), Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest))

def hold_c(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, ro, hr, s, sd, is0, mo, fa, la1, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_c_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, ro, hr, s, sd, is0, mo, fa, la1, od, on, hsi, ka, ar, yq, lq, kn)

# ---- The smelters ----

def laid_l_on(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +e1: {F.s_nap(s) == 0n : Nat}, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{7n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{7n, rest})) -> Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(Fm.wakes(si), 16n, rest), Con{7n, done}):
  %Equal.sym(Nat, F.s_nap(s), 0n, e1) : Listed([Od.Place{0n, 0n}, Od.Place{2n, 0n}, Od.Place{3n, 0n}, Od.Place{5n, 0n}, Od.Place{6n, Ff.idle(F.s_nap(sc))}, Od.Place{7n, 0n}, Od.Place{8n, 0n}, Od.Place{9n, 0n}, Od.Place{12n, 0n}, Od.Place{13n, Ff.idle(F.s_nap(sk))}, Od.Place{14n, 0n}, Od.Place{15n, Ff.idle(F.s_nap(sj))}, Od.Place{16n, Ff.idle(_)}, Od.Place{17n, Ff.idle(n1)}, Od.Place{18n, Ff.idle(n2)}, Od.Place{19n, 0n}, Od.Place{20n, 0n}, Od.Place{21n, 0n}], M.wake(Fm.wakes(si), 16n, rest), Con{7n, done})
  woken(Fm.wakes(si), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 7n, 16n, rest, done, od, on, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, ({==}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))))), {==})

def laid_l(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +woke: Bool, wo: St.OneOf(M.Both({s == si : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(si) : Bool})), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{7n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{7n, rest})) -> Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest), Con{7n, done}):
  match wo:
    case Inl{(e1, e2)}:
      %Equal.sym(F.Strip, s, si, e1) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, _, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest), Con{7n, done})
      %Equal.sym(Bool, woke, False{}, e2) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), M.wake(_, 16n, rest), Con{7n, done})
      plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 7n, rest, done, od, on)
    case Inr{(e1, e2)}:
      %Equal.sym(Bool, woke, Fm.wakes(si), e2) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(_, 16n, rest), Con{7n, done})
      laid_l_on(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, e1, od, on)

def hold_l_pot_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +f: Fl.Fit(Ff.e_q(e)), +m1: Nat, +g: Nat, +l1: Nat, +p1: U32, +s: F.Strip, +woke: Bool, +c1: Cr.Craft(Ff.e_t(e), l1, p1), +w1: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), ll), Nat.add(Nat.mul(40n, ml), 1n+l1)), +o: St.OneOf({Ff.e_fire(e) == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, si)))), +fi: Fl.Filled(Ff.e_q(e), Fm.L{}, g, si, s, woke), +wo: St.OneOf(M.Both({s == si : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(si) : Bool})), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{7n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{7n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{7n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{7n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, m1, me, la, lr, lh, l1, le, pa, pr, ph, p1, pe, sc, sj, s, sk, n1, n2, u, v, ys}, Con{7n, done}, M.wake(woke, 16n, rest)):
  +lo = {laid_l(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, woke, wo, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, m1, me, la, lr, lh, l1, le, pa, pr, ph, p1, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest), Con{7n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, m1, me, la, lr, lh, l1, le, pa, pr, ph, p1, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest), Con{7n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, m1, me, la, lr, lh, l1, le, pa, pr, ph, p1, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, m1, me, la, lr, lh, l1, le, pa, pr, ph, p1, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest), Con{7n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, m1, me, la, lr, lh, l1, le, pa, pr, ph, p1, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest)), lo), ((%Equal.sym(Nat, L.count(done, 7n), 0n, fresh(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 7n, rest, done, od, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, m1, me, la, lr, lh, l1, le, pa, pr, ph, p1, pe, sc, sj, s, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), 1n+_, L.count(done, 9n), L.count(M.wake(woke, 16n, rest), 6n), L.count(M.wake(woke, 16n, rest), 15n), L.count(M.wake(woke, 16n, rest), 16n)})
      relist(e, ma, mr, mh, m1, me, la, lr, lh, l1, le, pa, pr, ph, p1, pe, sc, sj, s, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), 1n, L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), L.count(M.wake(woke, 16n, rest), 6n), L.count(M.wake(woke, 16n, rest), 15n), L.count(M.wake(woke, 16n, rest), 16n), count_woke(woke, 16n, rest, 6n), count_woke(woke, 16n, rest, 15n), count_woke(woke, 16n, rest, 16n), Sa.oven_l(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), 0n, L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), f, m1, g, l1, p1, s, woke, c1, w1, o, fi, (%fresh(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 7n, rest, done, od, {==}) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), _, L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n)})
      hsi)))), (ka, (ar, (yq, (late_up(sk, L.count(rest, 13n), L.count(M.wake(woke, 16n, rest), 13n), count_woke(woke, 16n, rest, 13n), lq), ({==}, kn))))))))

# The smelter L.
law hold_l_pot:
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
  for +rest: +List<Nat>
  for +f: Fl.Fit(Ff.e_q(e))
  for +m1: Nat
  for +g: Nat
  for +l1: Nat
  for +p1: U32
  for +s: F.Strip
  for +woke: Bool
  for +c1: Cr.Craft(Ff.e_t(e), l1, p1)
  for +w1: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), ll), Nat.add(Nat.mul(40n, ml), 1n+l1))
  for +o: St.OneOf({Ff.e_fire(e) == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, si))))
  for +fi: Fl.Filled(Ff.e_q(e), Fm.L{}, g, si, s, woke)
  for +wo: St.OneOf(M.Both({s == si : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(si) : Bool}))
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{7n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, m1, me, la, lr, lh, l1, le, pa, pr, ph, p1, pe, sc, sj, s, sk, n1, n2, u, v, ys}, Con{7n, done}, M.wake(woke, 16n, rest))

def hold_l_pot(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, m1, g, l1, p1, s, woke, c1, w1, o, fi, wo, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_l_pot_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, m1, g, l1, p1, s, woke, c1, w1, o, fi, wo, od, on, hsi, ka, ar, yq, lq, kn)

def laid_h_on(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +e1: {F.s_nap(s) == 0n : Nat}, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{5n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{5n, rest})) -> Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(Fm.wakes(si), 16n, rest), Con{5n, done}):
  %Equal.sym(Nat, F.s_nap(s), 0n, e1) : Listed([Od.Place{0n, 0n}, Od.Place{2n, 0n}, Od.Place{3n, 0n}, Od.Place{5n, 0n}, Od.Place{6n, Ff.idle(F.s_nap(sc))}, Od.Place{7n, 0n}, Od.Place{8n, 0n}, Od.Place{9n, 0n}, Od.Place{12n, 0n}, Od.Place{13n, Ff.idle(F.s_nap(sk))}, Od.Place{14n, 0n}, Od.Place{15n, Ff.idle(F.s_nap(sj))}, Od.Place{16n, Ff.idle(_)}, Od.Place{17n, Ff.idle(n1)}, Od.Place{18n, Ff.idle(n2)}, Od.Place{19n, 0n}, Od.Place{20n, 0n}, Od.Place{21n, 0n}], M.wake(Fm.wakes(si), 16n, rest), Con{5n, done})
  woken(Fm.wakes(si), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 5n, 16n, rest, done, od, on, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, ({==}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))))), {==})

def laid_h(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +woke: Bool, wo: St.OneOf(M.Both({s == si : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(si) : Bool})), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{5n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{5n, rest})) -> Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest), Con{5n, done}):
  match wo:
    case Inl{(e1, e2)}:
      %Equal.sym(F.Strip, s, si, e1) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, _, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest), Con{5n, done})
      %Equal.sym(Bool, woke, False{}, e2) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), M.wake(_, 16n, rest), Con{5n, done})
      plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 5n, rest, done, od, on)
    case Inr{(e1, e2)}:
      %Equal.sym(Bool, woke, Fm.wakes(si), e2) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(_, 16n, rest), Con{5n, done})
      laid_h_on(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, e1, od, on)

def hold_h_pot_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +f: Fl.Fit(Ff.e_q(e)), +m1: Nat, +g: Nat, +l1: Nat, +p1: U32, +s: F.Strip, +woke: Bool, +c1: Cr.Craft(Ff.e_t(e), l1, p1), +w1: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), lh), Nat.add(Nat.mul(40n, mh), 1n+l1)), +o: St.OneOf({Ff.e_fire(e) == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, si)))), +fi: Fl.Filled(Ff.e_q(e), Fm.H{}, g, si, s, woke), +wo: St.OneOf(M.Both({s == si : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(si) : Bool})), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{5n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{5n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{5n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{5n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, m1, ml, me, la, lr, l1, ll, le, pa, pr, p1, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}, Con{5n, done}, M.wake(woke, 16n, rest)):
  +lo = {laid_h(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, woke, wo, od, on) : Listed(Ff.places(Ff.Core{ma, mr, m1, ml, me, la, lr, l1, ll, le, pa, pr, p1, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest), Con{5n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, m1, ml, me, la, lr, l1, ll, le, pa, pr, p1, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest), Con{5n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, m1, ml, me, la, lr, l1, ll, le, pa, pr, p1, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, m1, ml, me, la, lr, l1, ll, le, pa, pr, p1, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest), Con{5n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, m1, ml, me, la, lr, l1, ll, le, pa, pr, p1, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), M.wake(woke, 16n, rest)), lo), ((%Equal.sym(Nat, L.count(done, 5n), 0n, fresh(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 5n, rest, done, od, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, m1, ml, me, la, lr, l1, ll, le, pa, pr, p1, pl, pe, sc, sj, s, L.count(done, 0n), L.count(done, 3n), 1n+_, L.count(done, 7n), L.count(done, 9n), L.count(M.wake(woke, 16n, rest), 6n), L.count(M.wake(woke, 16n, rest), 15n), L.count(M.wake(woke, 16n, rest), 16n)})
      relist(e, ma, mr, m1, ml, me, la, lr, l1, ll, le, pa, pr, p1, pl, pe, sc, sj, s, L.count(done, 0n), L.count(done, 3n), 1n, L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), L.count(M.wake(woke, 16n, rest), 6n), L.count(M.wake(woke, 16n, rest), 15n), L.count(M.wake(woke, 16n, rest), 16n), count_woke(woke, 16n, rest, 6n), count_woke(woke, 16n, rest, 15n), count_woke(woke, 16n, rest, 16n), Sa.oven_h(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), 0n, L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), f, m1, g, l1, p1, s, woke, c1, w1, o, fi, (%fresh(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 5n, rest, done, od, {==}) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), _, L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n)})
      hsi)))), (ka, (ar, (yq, (late_up(sk, L.count(rest, 13n), L.count(M.wake(woke, 16n, rest), 13n), count_woke(woke, 16n, rest, 13n), lq), ({==}, kn))))))))

# The smelter H.
law hold_h_pot:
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
  for +rest: +List<Nat>
  for +f: Fl.Fit(Ff.e_q(e))
  for +m1: Nat
  for +g: Nat
  for +l1: Nat
  for +p1: U32
  for +s: F.Strip
  for +woke: Bool
  for +c1: Cr.Craft(Ff.e_t(e), l1, p1)
  for +w1: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), lh), Nat.add(Nat.mul(40n, mh), 1n+l1))
  for +o: St.OneOf({Ff.e_fire(e) == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, si))))
  for +fi: Fl.Filled(Ff.e_q(e), Fm.H{}, g, si, s, woke)
  for +wo: St.OneOf(M.Both({s == si : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(si) : Bool}))
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{5n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, m1, ml, me, la, lr, l1, ll, le, pa, pr, p1, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}, Con{5n, done}, M.wake(woke, 16n, rest))

def hold_h_pot(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, m1, g, l1, p1, s, woke, c1, w1, o, fi, wo, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_h_pot_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, m1, g, l1, p1, s, woke, c1, w1, o, fi, wo, od, on, hsi, ka, ar, yq, lq, kn)

def laid_a_on(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +e1: {F.s_nap(s) == 0n : Nat}, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{0n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{0n, rest})) -> Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), M.wake(Fm.wakes(sj), 15n, rest), Con{0n, done}):
  %Equal.sym(Nat, F.s_nap(s), 0n, e1) : Listed([Od.Place{0n, 0n}, Od.Place{2n, 0n}, Od.Place{3n, 0n}, Od.Place{5n, 0n}, Od.Place{6n, Ff.idle(F.s_nap(sc))}, Od.Place{7n, 0n}, Od.Place{8n, 0n}, Od.Place{9n, 0n}, Od.Place{12n, 0n}, Od.Place{13n, Ff.idle(F.s_nap(sk))}, Od.Place{14n, 0n}, Od.Place{15n, Ff.idle(_)}, Od.Place{16n, Ff.idle(F.s_nap(si))}, Od.Place{17n, Ff.idle(n1)}, Od.Place{18n, Ff.idle(n2)}, Od.Place{19n, 0n}, Od.Place{20n, 0n}, Od.Place{21n, 0n}], M.wake(Fm.wakes(sj), 15n, rest), Con{0n, done})
  woken(Fm.wakes(sj), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 0n, 15n, rest, done, od, on, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, ({==}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))))), {==})

def laid_a(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +woke: Bool, wo: St.OneOf(M.Both({s == sj : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sj) : Bool})), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{0n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{0n, rest})) -> Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), M.wake(woke, 15n, rest), Con{0n, done}):
  match wo:
    case Inl{(e1, e2)}:
      %Equal.sym(F.Strip, s, sj, e1) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, _, si, sk, n1, n2, u, v, ys}), M.wake(woke, 15n, rest), Con{0n, done})
      %Equal.sym(Bool, woke, False{}, e2) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), M.wake(_, 15n, rest), Con{0n, done})
      plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 0n, rest, done, od, on)
    case Inr{(e1, e2)}:
      %Equal.sym(Bool, woke, Fm.wakes(sj), e2) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), M.wake(_, 15n, rest), Con{0n, done})
      laid_a_on(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, e1, od, on)

def hold_a_pot_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +f: Fl.Fit(Ff.e_q(e)), +m1: Nat, +g: Nat, +l1: Nat, +p1: U32, +s: F.Strip, +woke: Bool, +c1: Cr.Craft(Ff.e_t(e), l1, p1), +w1: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), la), Nat.add(Nat.mul(40n, ma), 1n+l1)), +o: St.OneOf({Ff.e_fire(e) == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, sj)))), +fi: Fl.Filled(Ff.e_q(e), Fm.A{}, g, sj, s, woke), +wo: St.OneOf(M.Both({s == sj : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sj) : Bool})), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{0n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{0n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{0n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{0n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{m1, mr, mh, ml, me, l1, lr, lh, ll, le, p1, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}, Con{0n, done}, M.wake(woke, 15n, rest)):
  +lo = {laid_a(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, woke, wo, od, on) : Listed(Ff.places(Ff.Core{m1, mr, mh, ml, me, l1, lr, lh, ll, le, p1, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), M.wake(woke, 15n, rest), Con{0n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{m1, mr, mh, ml, me, l1, lr, lh, ll, le, p1, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), M.wake(woke, 15n, rest), Con{0n, done}), Od.Only(Ff.places(Ff.Core{m1, mr, mh, ml, me, l1, lr, lh, ll, le, p1, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), M.wake(woke, 15n, rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{m1, mr, mh, ml, me, l1, lr, lh, ll, le, p1, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), M.wake(woke, 15n, rest), Con{0n, done}), Od.Only(Ff.places(Ff.Core{m1, mr, mh, ml, me, l1, lr, lh, ll, le, p1, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), M.wake(woke, 15n, rest)), lo), ((%Equal.sym(Nat, L.count(done, 0n), 0n, fresh(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 0n, rest, done, od, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{m1, mr, mh, ml, me, l1, lr, lh, ll, le, p1, pr, ph, pl, pe, sc, s, si, 1n+_, L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(M.wake(woke, 15n, rest), 6n), L.count(M.wake(woke, 15n, rest), 15n), L.count(M.wake(woke, 15n, rest), 16n)})
      relist(e, m1, mr, mh, ml, me, l1, lr, lh, ll, le, p1, pr, ph, pl, pe, sc, s, si, 1n, L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), L.count(M.wake(woke, 15n, rest), 6n), L.count(M.wake(woke, 15n, rest), 15n), L.count(M.wake(woke, 15n, rest), 16n), count_woke(woke, 15n, rest, 6n), count_woke(woke, 15n, rest, 15n), count_woke(woke, 15n, rest, 16n), Sa.oven_a(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 0n, L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), f, m1, g, l1, p1, s, woke, c1, w1, o, fi, (%fresh(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 0n, rest, done, od, {==}) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, _, L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n)})
      hsi)))), (ka, (ar, (yq, (late_up(sk, L.count(rest, 13n), L.count(M.wake(woke, 15n, rest), 13n), count_woke(woke, 15n, rest, 13n), lq), ({==}, kn))))))))

# The smelter A.
law hold_a_pot:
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
  for +rest: +List<Nat>
  for +f: Fl.Fit(Ff.e_q(e))
  for +m1: Nat
  for +g: Nat
  for +l1: Nat
  for +p1: U32
  for +s: F.Strip
  for +woke: Bool
  for +c1: Cr.Craft(Ff.e_t(e), l1, p1)
  for +w1: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), la), Nat.add(Nat.mul(40n, ma), 1n+l1))
  for +o: St.OneOf({Ff.e_fire(e) == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, sj))))
  for +fi: Fl.Filled(Ff.e_q(e), Fm.A{}, g, sj, s, woke)
  for +wo: St.OneOf(M.Both({s == sj : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sj) : Bool}))
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{0n, rest})
  Ff.Facts(e, Ff.Core{m1, mr, mh, ml, me, l1, lr, lh, ll, le, p1, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}, Con{0n, done}, M.wake(woke, 15n, rest))

def hold_a_pot(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, m1, g, l1, p1, s, woke, c1, w1, o, fi, wo, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_a_pot_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, m1, g, l1, p1, s, woke, c1, w1, o, fi, wo, od, on, hsi, ka, ar, yq, lq, kn)

def laid_e_on(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +e1: {F.s_nap(s) == 0n : Nat}, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{9n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{9n, rest})) -> Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(Fm.wakes(sc), 6n, rest), Con{9n, done}):
  %Equal.sym(Nat, F.s_nap(s), 0n, e1) : Listed([Od.Place{0n, 0n}, Od.Place{2n, 0n}, Od.Place{3n, 0n}, Od.Place{5n, 0n}, Od.Place{6n, Ff.idle(_)}, Od.Place{7n, 0n}, Od.Place{8n, 0n}, Od.Place{9n, 0n}, Od.Place{12n, 0n}, Od.Place{13n, Ff.idle(F.s_nap(sk))}, Od.Place{14n, 0n}, Od.Place{15n, Ff.idle(F.s_nap(sj))}, Od.Place{16n, Ff.idle(F.s_nap(si))}, Od.Place{17n, Ff.idle(n1)}, Od.Place{18n, Ff.idle(n2)}, Od.Place{19n, 0n}, Od.Place{20n, 0n}, Od.Place{21n, 0n}], M.wake(Fm.wakes(sc), 6n, rest), Con{9n, done})
  woken(Fm.wakes(sc), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 9n, 6n, rest, done, od, on, (Unit{}, (Unit{}, (Unit{}, (Unit{}, ({==}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))))), {==})

def laid_e(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +woke: Bool, wo: St.OneOf(M.Both({s == sc : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sc) : Bool})), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{9n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{9n, rest})) -> Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest), Con{9n, done}):
  match wo:
    case Inl{(e1, e2)}:
      %Equal.sym(F.Strip, s, sc, e1) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, _, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest), Con{9n, done})
      %Equal.sym(Bool, woke, False{}, e2) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), M.wake(_, 6n, rest), Con{9n, done})
      plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 9n, rest, done, od, on)
    case Inr{(e1, e2)}:
      %Equal.sym(Bool, woke, Fm.wakes(sc), e2) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(_, 6n, rest), Con{9n, done})
      laid_e_on(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, e1, od, on)

def hold_e_pot_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +f: Fl.Fit(Ff.e_q(e)), +m1: Nat, +g: Nat, +l1: Nat, +p1: U32, +s: F.Strip, +woke: Bool, +c1: Cr.Craft(Ff.e_t(e), l1, p1), +w1: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), le), Nat.add(Nat.mul(40n, me), 1n+l1)), +o: St.OneOf({Ff.e_fire(e) == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(True{}, sc)))), +fi: Fl.Filled(Ff.e_q(e), Fm.E{}, g, sc, s, woke), +wo: St.OneOf(M.Both({s == sc : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sc) : Bool})), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{9n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{9n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{9n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{9n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, m1, la, lr, lh, ll, l1, pa, pr, ph, pl, p1, s, sj, si, sk, n1, n2, u, v, ys}, Con{9n, done}, M.wake(woke, 6n, rest)):
  +lo = {laid_e(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, woke, wo, od, on) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, m1, la, lr, lh, ll, l1, pa, pr, ph, pl, p1, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest), Con{9n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, m1, la, lr, lh, ll, l1, pa, pr, ph, pl, p1, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest), Con{9n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, m1, la, lr, lh, ll, l1, pa, pr, ph, pl, p1, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, m1, la, lr, lh, ll, l1, pa, pr, ph, pl, p1, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest), Con{9n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, m1, la, lr, lh, ll, l1, pa, pr, ph, pl, p1, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest)), lo), ((%Equal.sym(Nat, L.count(done, 9n), 0n, fresh(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 9n, rest, done, od, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, m1, la, lr, lh, ll, l1, pa, pr, ph, pl, p1, s, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), 1n+_, L.count(M.wake(woke, 6n, rest), 6n), L.count(M.wake(woke, 6n, rest), 15n), L.count(M.wake(woke, 6n, rest), 16n)})
      relist(e, ma, mr, mh, ml, m1, la, lr, lh, ll, l1, pa, pr, ph, pl, p1, s, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), 1n, L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), L.count(M.wake(woke, 6n, rest), 6n), L.count(M.wake(woke, 6n, rest), 15n), L.count(M.wake(woke, 6n, rest), 16n), count_woke(woke, 6n, rest, 6n), count_woke(woke, 6n, rest, 15n), count_woke(woke, 6n, rest, 16n), Sa.oven_e(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), 0n, L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), f, m1, g, l1, p1, s, woke, c1, w1, o, fi, most_done(L.count(rest, 3n), L.count(done, 3n), most(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 3n, Con{9n, rest}, done, od, {==})), most_todo(L.count(rest, 6n), L.count(done, 6n), most(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 6n, Con{9n, rest}, done, od, {==})), (%fresh(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 9n, rest, done, od, {==}) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), _, L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n)})
      hsi)))), (ka, (ar, (yq, (late_up(sk, L.count(rest, 13n), L.count(M.wake(woke, 6n, rest), 13n), count_woke(woke, 6n, rest, 13n), lq), ({==}, kn))))))))

# The smelter E.
law hold_e_pot:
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
  for +rest: +List<Nat>
  for +f: Fl.Fit(Ff.e_q(e))
  for +m1: Nat
  for +g: Nat
  for +l1: Nat
  for +p1: U32
  for +s: F.Strip
  for +woke: Bool
  for +c1: Cr.Craft(Ff.e_t(e), l1, p1)
  for +w1: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), le), Nat.add(Nat.mul(40n, me), 1n+l1))
  for +o: St.OneOf({Ff.e_fire(e) == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(True{}, sc))))
  for +fi: Fl.Filled(Ff.e_q(e), Fm.E{}, g, sc, s, woke)
  for +wo: St.OneOf(M.Both({s == sc : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sc) : Bool}))
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{9n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, mh, ml, m1, la, lr, lh, ll, l1, pa, pr, ph, pl, p1, s, sj, si, sk, n1, n2, u, v, ys}, Con{9n, done}, M.wake(woke, 6n, rest))

def hold_e_pot(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, m1, g, l1, p1, s, woke, c1, w1, o, fi, wo, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_e_pot_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, m1, g, l1, p1, s, woke, c1, w1, o, fi, wo, od, on, hsi, ka, ar, yq, lq, kn)

def laid_r_on(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +e1: {F.s_nap(s) == 0n : Nat}, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{3n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{3n, rest})) -> Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(Fm.wakes(sc), 6n, rest), Con{3n, done}):
  %Equal.sym(Nat, F.s_nap(s), 0n, e1) : Listed([Od.Place{0n, 0n}, Od.Place{2n, 0n}, Od.Place{3n, 0n}, Od.Place{5n, 0n}, Od.Place{6n, Ff.idle(_)}, Od.Place{7n, 0n}, Od.Place{8n, 0n}, Od.Place{9n, 0n}, Od.Place{12n, 0n}, Od.Place{13n, Ff.idle(F.s_nap(sk))}, Od.Place{14n, 0n}, Od.Place{15n, Ff.idle(F.s_nap(sj))}, Od.Place{16n, Ff.idle(F.s_nap(si))}, Od.Place{17n, Ff.idle(n1)}, Od.Place{18n, Ff.idle(n2)}, Od.Place{19n, 0n}, Od.Place{20n, 0n}, Od.Place{21n, 0n}], M.wake(Fm.wakes(sc), 6n, rest), Con{3n, done})
  woken(Fm.wakes(sc), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 3n, 6n, rest, done, od, on, (Unit{}, (Unit{}, (Unit{}, (Unit{}, ({==}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))))), {==})

def laid_r(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +woke: Bool, wo: St.OneOf(M.Both({s == sc : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sc) : Bool})), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{3n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{3n, rest})) -> Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest), Con{3n, done}):
  match wo:
    case Inl{(e1, e2)}:
      %Equal.sym(F.Strip, s, sc, e1) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, _, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest), Con{3n, done})
      %Equal.sym(Bool, woke, False{}, e2) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), M.wake(_, 6n, rest), Con{3n, done})
      plain(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 3n, rest, done, od, on)
    case Inr{(e1, e2)}:
      %Equal.sym(Bool, woke, Fm.wakes(sc), e2) : Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(_, 6n, rest), Con{3n, done})
      laid_r_on(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, e1, od, on)

def hold_r_pot_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +f: Fl.Fit(Ff.e_q(e)), +g: Nat, +l1: Nat, +p1: U32, +s: F.Strip, +woke: Bool, +c1: Cr.Craft(Ff.e_t(e), l1, p1), +w1: T.Le(Nat.add(Nat.mul(40n, g), lr), 1n+l1), +g1: T.Le(g, 1n), +fi: Fl.Filled(Ff.e_q(e), Fm.R{}, g, sc, s, woke), +wo: St.OneOf(M.Both({s == sc : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sc) : Bool})), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{3n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{3n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{3n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{3n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, 0n, mh, ml, me, la, l1, lh, ll, le, pa, p1, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}, Con{3n, done}, M.wake(woke, 6n, rest)):
  +lo = {laid_r(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, s, woke, wo, od, on) : Listed(Ff.places(Ff.Core{ma, 0n, mh, ml, me, la, l1, lh, ll, le, pa, p1, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest), Con{3n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, 0n, mh, ml, me, la, l1, lh, ll, le, pa, p1, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest), Con{3n, done}), Od.Only(Ff.places(Ff.Core{ma, 0n, mh, ml, me, la, l1, lh, ll, le, pa, p1, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, 0n, mh, ml, me, la, l1, lh, ll, le, pa, p1, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest), Con{3n, done}), Od.Only(Ff.places(Ff.Core{ma, 0n, mh, ml, me, la, l1, lh, ll, le, pa, p1, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), M.wake(woke, 6n, rest)), lo), ((%Equal.sym(Nat, L.count(done, 3n), 0n, fresh(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 3n, rest, done, od, {==})) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, 0n, mh, ml, me, la, l1, lh, ll, le, pa, p1, ph, pl, pe, s, sj, si, L.count(done, 0n), 1n+_, L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(M.wake(woke, 6n, rest), 6n), L.count(M.wake(woke, 6n, rest), 15n), L.count(M.wake(woke, 6n, rest), 16n)})
      relist(e, ma, 0n, mh, ml, me, la, l1, lh, ll, le, pa, p1, ph, pl, pe, s, sj, si, L.count(done, 0n), 1n, L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), L.count(M.wake(woke, 6n, rest), 6n), L.count(M.wake(woke, 6n, rest), 15n), L.count(M.wake(woke, 6n, rest), 16n), count_woke(woke, 6n, rest, 6n), count_woke(woke, 6n, rest, 15n), count_woke(woke, 6n, rest, 16n), Sa.oven_r(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), 0n, L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), f, g, l1, p1, s, woke, c1, w1, g1, fi, most_done(L.count(rest, 9n), L.count(done, 9n), most(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 9n, Con{3n, rest}, done, od, {==})), most_todo(L.count(rest, 6n), L.count(done, 6n), most(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 6n, Con{3n, rest}, done, od, {==})), (%fresh(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 3n, rest, done, od, {==}) : Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), _, L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n)})
      hsi)))), (ka, (ar, (yq, (late_up(sk, L.count(rest, 13n), L.count(M.wake(woke, 6n, rest), 13n), count_woke(woke, 6n, rest, 13n), lq), ({==}, kn))))))))

# The smelter R.
law hold_r_pot:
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
  for +rest: +List<Nat>
  for +f: Fl.Fit(Ff.e_q(e))
  for +g: Nat
  for +l1: Nat
  for +p1: U32
  for +s: F.Strip
  for +woke: Bool
  for +c1: Cr.Craft(Ff.e_t(e), l1, p1)
  for +w1: T.Le(Nat.add(Nat.mul(40n, g), lr), 1n+l1)
  for +g1: T.Le(g, 1n)
  for +fi: Fl.Filled(Ff.e_q(e), Fm.R{}, g, sc, s, woke)
  for +wo: St.OneOf(M.Both({s == sc : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sc) : Bool}))
  for h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{3n, rest})
  Ff.Facts(e, Ff.Core{ma, 0n, mh, ml, me, la, l1, lh, ll, le, pa, p1, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}, Con{3n, done}, M.wake(woke, 6n, rest))

def hold_r_pot(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, g, l1, p1, s, woke, c1, w1, g1, fi, wo, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_r_pot_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, g, l1, p1, s, woke, c1, w1, g1, fi, wo, od, on, hsi, ka, ar, yq, lq, kn)
