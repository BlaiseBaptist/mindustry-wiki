# Every smelter beside the quiet unloader k at once, with the unloaders beside each,
# through every visit to another block than k.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakPair.bend as P
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W
import ./LeakQuiet.bend as U

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

type Mated is Data:
  Mated{j: Nat, us: +List<Nat>}

# What the design fixes.
def Pinned(+j: Nat, +us: +List<Nat>, +k: Nat, +parts: +List<B.Part>) -> Data:
  M.Both(M.Both(J.Fit(us, j, k, parts), T.Le(List.length(&2, Nat, us), 2n)), M.Both(Q.Oven(j, parts), No(Nat.is_eq(k, j))))

# What holds while k is quiet.
def Alive(+n: Nat, +j: Nat, +us: +List<Nat>, +k: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(M.Both(O.Once(j, w), J.Lifts(us, w)), M.Both(Yes(W.avoids(List.length(&2, B.Part, parts), parts, B.cells_of(w), k <> us, j)), Q.Mate(n, us, j, k, w)))

def fit_out(us: +List<Nat>, +j: Nat, +k: Nat, +parts: +List<B.Part>, f: J.Fit(us, j, k, parts)) -> No(J.member(us, j)):
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      (s, x) = f
      (y, g) = x
      (+a, b) = y
      %Equal.sym(Bool, Nat.is_eq(j, u), False{}, a) : No(_ || J.member(r, j))
      fit_out(r, j, k, parts, g)

def Set_at(+u: Nat, +parts: +List<B.Part>) -> Data:
  Sigma<&2, &2, Maybe<&2, M.Item>, set => {List.get(&2, B.Part, parts, u) == Some{B.Lifter{set, 11, 60}} : Maybe<&2, B.Part>}>

def fit_go(q: Bool, +a: Nat, +u: Nat, +r: +List<Nat>, +parts: +List<B.Part>, +e: {Nat.is_eq(a, u) == q : Bool}, s: Set_at(u, parts), i: Yes(q || J.member(r, a)), next: Yes(J.member(r, a)) -> Set_at(a, parts)) -> Set_at(a, parts):
  match q:
    case True{}:
      %Equal.sym(Nat, a, u, M.nat_sound(a, u, e)) : Set_at(_, parts)
      s
    case False{}:
      next(i)

def fit_at(us: +List<Nat>, +a: Nat, +j: Nat, +k: Nat, +parts: +List<B.Part>, +i: Yes(J.member(us, a)), +f: J.Fit(us, j, k, parts)) -> Set_at(a, parts):
  match us:
    case Nil{}:
      Empty.absurd(Set_at(a, parts), M.clash(i))
    case Con{+u, +r}:
      (s, x) = f
      (y, +g) = x
      fit_go(Nat.is_eq(a, u), a, u, r, parts, {==}, s, i, i2 => fit_at(r, a, j, k, parts, i2, g))

def lift_go(q: Bool, +a: Nat, +u: Nat, +r: +List<Nat>, +w: B.Work, +e: {Nat.is_eq(a, u) == q : Bool}, s: J.Lift(u, w), i: Yes(q || J.member(r, a)), next: Yes(J.member(r, a)) -> J.Lift(a, w)) -> J.Lift(a, w):
  match q:
    case True{}:
      %Equal.sym(Nat, a, u, M.nat_sound(a, u, e)) : J.Lift(_, w)
      s
    case False{}:
      next(i)

def lift_at(us: +List<Nat>, +a: Nat, +w: B.Work, +i: Yes(J.member(us, a)), +l: J.Lifts(us, w)) -> J.Lift(a, w):
  match us:
    case Nil{}:
      Empty.absurd(J.Lift(a, w), M.clash(i))
    case Con{+u, +r}:
      (s, +g) = l
      lift_go(Nat.is_eq(a, u), a, u, r, w, {==}, s, i, i2 => lift_at(r, a, w, i2, g))

# ---- The unloaders beside it ----

def turned_top(b: Bool, +old: Nat, +new: Nat, h: J.Turned(b, old, new)) -> T.Le(new, 60n):
  match b:
    case True{}:
      (p, q) = h
      A.le_trans(new, 11n, 60n, q, {==})
    case False{}:
      (p, q) = h
      q

def own_lift(+a: Nat, +j: Nat, +w: B.Work, +v: B.Work, o: P.Own(a, j, w, v)) -> J.Lift(a, v):
  (x, y) = o
  (b, z) = x
  (kp, tn) = z
  (l, y2) = y
  (c, hz) = y2
  (l, (turned_top(b, J.clock(V.cell(B.cells_of(w), a)), J.clock(V.cell(B.cells_of(v), a)), tn), c))

def alone_lift(+u: Nat, +w: B.Work, +v: B.Work, l: J.Lift(u, w), +o: O.Once(u, v), al: J.Alone(u, w, v)) -> J.Lift(u, v):
  (x, y) = l
  (h, z) = y
  (e, f) = al
  +g = {Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(v), u), V.cell(B.cells_of(w), u), e) : {V.cell(B.cells_of(w), u) == V.cell(B.cells_of(v), u) : Maybe<&2, B.Cell>}}
  ((%g : Yes(V.lifts(_))
    x), ((%g : T.Le(J.clock(_), 60n)
    h), o))

def lift_once(+u: Nat, +w: B.Work, l: J.Lift(u, w)) -> O.Once(u, w):
  (x, y) = l
  (h, z) = y
  z

def own_one(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +j: Nat, +ej: No(Nat.is_eq(a, j)), s: Set_at(a, parts), l: J.Lift(a, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> J.Lift(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (set, ep) = s
  own_lift(a, j, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), P.own_step(cells, done, rest, sold, wrong, lost, a, parts, t, j, set, ep, ej, l))

def one_step(q: Bool, +u: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +j: Nat, +e: {Nat.is_eq(a, u) == q : Bool}, +ej: No(Nat.is_eq(u, j)), s: Set_at(u, parts), +l: J.Lift(u, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> J.Lift(u, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      +n = {M.nat_sound(a, u, e) : {a == u : Nat}}
      %n : J.Lift(_, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      own_one(cells, done, rest, sold, wrong, lost, a, parts, t, j, (%Equal.sym(Nat, a, u, n) : No(Nat.is_eq(_, j))
        ej), (%Equal.sym(Nat, a, u, n) : Set_at(_, parts)
        s), (%Equal.sym(Nat, a, u, n) : J.Lift(_, B.Work{cells, done, a <> rest, sold, wrong, lost})
        l))
    case False{}:
      alone_lift(u, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), l, J.once_step(cells, done, rest, sold, wrong, lost, a, parts, t, u, e, lift_once(u, B.Work{cells, done, a <> rest, sold, wrong, lost}, l)), J.alone_step(cells, done, rest, sold, wrong, lost, a, parts, t, u, e, P.lift_yes(u, B.Work{cells, done, a <> rest, sold, wrong, lost}, l)))

def flip_eq(a: Nat, b: Nat) -> {Nat.is_eq(a, b) == Nat.is_eq(b, a) : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      {==}
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      flip_eq(p, q)

def swapped(+a: Nat, +b: Nat, +e: No(Nat.is_eq(a, b))) -> No(Nat.is_eq(b, a)):
  Equal.trans(Bool, Nat.is_eq(b, a), Nat.is_eq(a, b), False{}, flip_eq(b, a), e)

def lifts_step(us: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +j: Nat, +k: Nat, +f: J.Fit(us, j, k, parts), +l: J.Lifts(us, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> J.Lifts(us, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match us:
    case Nil{}:
      Unit{}
    case Con{+u, +r}:
      (s, x) = f
      (y, g) = x
      (b, d) = y
      (p, m) = l
      (one_step(Nat.is_eq(a, u), u, cells, done, rest, sold, wrong, lost, a, parts, t, j, {==}, swapped(j, u, b), s, p), lifts_step(r, cells, done, rest, sold, wrong, lost, a, parts, t, j, k, g, m))

# ---- The smelter itself ----

def cored_seated(c: Maybe<&2, B.Cell>, k: Q.Cored(V.core(c))) -> Yes(O.seated(c)):
  match c:
    case None{}:
      Empty.absurd(Yes(False{}), k)
    case Some{B.Belt{+a0, +a1, +a2}}:
      {==}
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      Empty.absurd(Yes(False{}), k)
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Yes(False{}), k)
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      Empty.absurd(Yes(False{}), k)
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      Empty.absurd(Yes(False{}), k)
    case Some{B.Lift{+a0, +a1, +a2}}:
      {==}
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Yes(False{}), k)
    case Some{B.Still{}}:
      Empty.absurd(Yes(False{}), k)

def mate_seated(+n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +w: B.Work, h: Q.Mate(n, us, j, k, w)) -> Yes(O.seated(V.cell(B.cells_of(w), j))):
  (m, c) = h
  cored_seated(V.cell(B.cells_of(w), j), Q.cooks_cored(Q.early(n), n, m, J.todo(k, w), J.todo(j, w), J.young(us, Q.bound(J.todo(k, w)), w), V.core(V.cell(B.cells_of(w), j)), c))

def no_or(a: Bool, b: Bool, +e: No(a), +f: No(b)) -> No(a || b):
  match a:
    case True{}:
      e
    case False{}:
      f

def by_us(+n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: {J.todo(k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}, +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +e: No(Nat.is_eq(a, j)), +i: Yes(J.member(us, a)),
  +ls: J.Lifts(us, B.Work{cells, done, a <> rest, sold, wrong, lost}), s: Set_at(a, parts), +h: Q.Mate(n, us, j, k, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Q.Mate(n, us, j, k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (set, ep) = s
  Q.from_own(n, us, j, k, cells, done, rest, sold, wrong, lost, a, parts, t, ek, hq, e, i, ls, h, P.own_step(cells, done, rest, sold, wrong, lost, a, parts, t, j, set, ep, e, lift_at(us, a, B.Work{cells, done, a <> rest, sold, wrong, lost}, i, ls)))

def by_other(mm: Bool, +n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +em: {J.member(us, a) == mm : Bool}, +ek: {J.todo(k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}, +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +e: No(Nat.is_eq(a, j)), +nk: No(Nat.is_eq(a, k)),
  +ls: J.Lifts(us, B.Work{cells, done, a <> rest, sold, wrong, lost}), +f: J.Fit(us, j, k, parts), +av: Yes(W.avoids(List.length(&2, B.Part, parts), parts, cells, k <> us, j)), +h: Q.Mate(n, us, j, k, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Q.Mate(n, us, j, k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match mm:
    case True{}:
      by_us(n, us, j, k, cells, done, rest, sold, wrong, lost, a, parts, t, ek, hq, e, em, ls, fit_at(us, a, j, k, parts, em, f), h)
    case False{}:
      Q.grown(n, us, j, k, cells, done, rest, sold, wrong, lost, a, parts, t, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), ek, e, A.le_of_eq(J.young(us, Q.bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, Q.bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})),
        Equal.sym(Nat, J.young(us, Q.bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), J.young(us, Q.bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), P.young_same(us, cells, done, rest, sold, wrong, lost, a, parts, t, Q.bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), em, ls))), h,
        S.visit_rel(V.cell(cells, a), List.get(&2, B.Part, parts, a), False{}, j, parts, {==}, t, a, B.Work{cells, done, rest, sold, wrong, lost}, e, S.clear_no(List.get(&2, B.Part, parts, a), j, parts),
          W.ready(a, parts, cells, k <> us, j, av, no_or(Nat.is_eq(a, k), J.member(us, a), nk, em))))

def mate_step(q: Bool, +n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ej: {Nat.is_eq(a, j) == q : Bool}, +ek: {J.todo(k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}, +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +nk: No(Nat.is_eq(a, k)),
  +oj: O.Once(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ls: J.Lifts(us, B.Work{cells, done, a <> rest, sold, wrong, lost}), +f: J.Fit(us, j, k, parts), +ov: Q.Oven(j, parts), +av: Yes(W.avoids(List.length(&2, B.Part, parts), parts, cells, k <> us, j)), +h: Q.Mate(n, us, j, k, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Q.Mate(n, us, j, k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      +e = {M.nat_sound(a, j, ej) : {a == j : Nat}}
      +b = {Equal.sym(Nat, a, j, e) : {j == a : Nat}}
      %e : Q.Mate(n, us, _, k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      Q.self_step(n, us, k, cells, done, rest, sold, wrong, lost, a, parts, t, ek, P.young_same(us, cells, done, rest, sold, wrong, lost, a, parts, t, Q.bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), fit_out(us, a, k, parts, (%b : J.Fit(us, _, k, parts)
        f)), ls), hq, (%b : O.Once(_, B.Work{cells, done, a <> rest, sold, wrong, lost})
        oj), (%b : Q.Oven(_, parts)
        ov), (%b : Q.Mate(n, us, _, k, B.Work{cells, done, a <> rest, sold, wrong, lost})
        h))
    case False{}:
      by_other(J.member(us, a), n, us, j, k, cells, done, rest, sold, wrong, lost, a, parts, t, {==}, ek, hq, ej, nk, ls, f, av, h)

def once_mate(q: Bool, +n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ej: {Nat.is_eq(a, j) == q : Bool}, +oj: O.Once(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), +h: Q.Mate(n, us, j, k, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> O.Once(j, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      +e = {M.nat_sound(a, j, ej) : {a == j : Nat}}
      +b = {Equal.sym(Nat, a, j, e) : {j == a : Nat}}
      %e : O.Once(_, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      U.once_any(V.cell(cells, a), cells, done, rest, sold, wrong, lost, a, parts, t, {==}, (%b : Yes(O.seated(V.cell(cells, _)))
        mate_seated(n, us, j, k, B.Work{cells, done, a <> rest, sold, wrong, lost}, h)), (%b : O.Once(_, B.Work{cells, done, a <> rest, sold, wrong, lost})
        oj))
    case False{}:
      J.once_step(cells, done, rest, sold, wrong, lost, a, parts, t, j, ej, oj)

def alive_go(+n: Nat, +j: Nat, +us: +List<Nat>, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: {J.todo(k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}, +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +nk: No(Nat.is_eq(a, k)), +f: J.Fit(us, j, k, parts), +ov: Q.Oven(j, parts),
  +oj: O.Once(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ls: J.Lifts(us, B.Work{cells, done, a <> rest, sold, wrong, lost}), +av: Yes(W.avoids(List.length(&2, B.Part, parts), parts, cells, k <> us, j)), +m: Q.Mate(n, us, j, k, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Alive(n, j, us, k, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  ((once_mate(Nat.is_eq(a, j), n, us, j, k, cells, done, rest, sold, wrong, lost, a, parts, t, {==}, oj, m), lifts_step(us, cells, done, rest, sold, wrong, lost, a, parts, t, j, k, f, ls)),
    (W.avoids_step(List.length(&2, B.Part, parts), cells, done, rest, sold, wrong, lost, a, parts, t, k <> us, j, av), mate_step(Nat.is_eq(a, j), n, us, j, k, cells, done, rest, sold, wrong, lost, a, parts, t, {==}, ek, hq, nk, oj, ls, f, ov, av, m)))

def alive_step(+n: Nat, +j: Nat, +us: +List<Nat>, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: {J.todo(k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}, +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +nk: No(Nat.is_eq(a, k)), s: Pinned(j, us, k, parts), h: Alive(n, j, us, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) ->
    Alive(n, j, us, k, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (s1, s2) = s
  (f, len) = s1
  (ov, kj) = s2
  (h1, h2) = h
  (oj, ls) = h1
  (av, m) = h2
  alive_go(n, j, us, k, cells, done, rest, sold, wrong, lost, a, parts, t, ek, hq, nk, f, ov, oj, ls, av, m)

# ---- All of them ----

def Pins(js: +List<Mated>, +k: Nat, +parts: +List<B.Part>) -> Data:
  match js:
    case Nil{}:
      Unit
    case Con{Mated{+j, +us}, r}:
      M.Both(Pinned(j, us, k, parts), Pins(r, k, parts))

def Alives(js: +List<Mated>, +n: Nat, +k: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  match js:
    case Nil{}:
      Unit
    case Con{Mated{+j, +us}, r}:
      M.Both(Alive(n, j, us, k, parts, w), Alives(r, n, k, parts, w))

def alives_step(js: +List<Mated>, +n: Nat, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: {J.todo(k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}, +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +nk: No(Nat.is_eq(a, k)), s: Pins(js, k, parts), h: Alives(js, n, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) ->
    Alives(js, n, k, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match js:
    case Nil{}:
      Unit{}
    case Con{Mated{+j, +us}, +r}:
      (s1, s2) = s
      (h1, h2) = h
      (alive_step(n, j, us, k, cells, done, rest, sold, wrong, lost, a, parts, t, ek, hq, nk, s1, h1), alives_step(r, n, k, cells, done, rest, sold, wrong, lost, a, parts, t, ek, hq, nk, s2, h2))
