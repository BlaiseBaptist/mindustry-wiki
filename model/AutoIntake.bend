import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./AutoCount.bend as Co
import ./AutoDrop.bend as De
import ./AutoExit.bend as Ex
import ./AutoFeed.bend as Fd
import ./AutoFire.bend as Fi
import ./AutoGauge.bend as Ga
import ./AutoGoes.bend as Go
import ./AutoHop.bend as Ho
import ./AutoInlet.bend as In
import ./AutoKin.bend as Ki
import ./AutoLine.bend as Li
import ./AutoMorn.bend as Mr
import ./AutoPaid.bend as Pd
import ./AutoPhase.bend as Ph
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./AutoList.bend as Ls
import ./AutoThru.bend as Th
import ./AutoTie.bend as Ti
import ./AutoTies.bend as Tz
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Stock.bend as St
import ./ThreeDebt.bend as Dt
import ./Timing.bend as T

# One inlet's turn, whatever block it stands before. h: the line's new credit,
# ys: the spots, of which only those of the item's own line changed.
def Intake(+e: S.Hall, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +g: Nat, +top: Nat, +n: Nat, +pp: Nat, +came: Bool, +dd: Nat, f: B.Fill) -> Data:
  match f:
    case B.Fill{+rest, +k, +w}:
      Sigma<&2, &2, Nat, +h => Sigma<&2, &2, +List<Sp.Spot>, +ys => M.Both(Pu.Stand(e, None{}, ys, w), M.Both(Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, 0n, 0n), M.Both(Pu.Fuel(Nat.mul(3n, top), top, w), M.Both({Se.done_of(w) == Nil{} : +List<Nat>}, M.Both(Ki.Kin(item, xs, ys), M.Both(T.Le(Nat.add(Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Sp.r_owed(S.h_r(e))), Ta.sum(ys, Ta.InLine{item, Sp.r_m(S.h_r(e))})), M.Both(Arr.Covered(h, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd))), Ti.Limits(item, h, ys))))))))>>

# ---- The books of a feed ----

def grew(+m: Nat, +w: Nat, +g: Nat, +h: Nat, +k: Nat, +owed: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat,
  +e: {Nat.add(b, Nat.add(Nat.mul(Nat.mul(m, w), u), g)) == Nat.add(a, Nat.add(Nat.mul(Nat.mul(m, w), v), h)) : Nat}, +mn: {v == Nat.add(k, u) : Nat}, +wn: T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, Nat.mul(m, w))))) -> T.Le(Nat.add(a, owed), b):
  +q = {Nat.mul(m, w) : Nat}
  +e2 = {Equal.trans(Nat, Nat.add(b, Nat.add(Nat.mul(q, u), g)), Nat.add(a, Nat.add(Nat.mul(q, v), h)), Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), e,
    Equal.cong(Nat, Nat, y => Nat.add(a, Nat.add(y, h)), Nat.mul(q, v), Nat.add(Nat.mul(k, q), Nat.mul(q, u)),
      Equal.trans(Nat, Nat.mul(q, v), Nat.mul(q, Nat.add(k, u)), Nat.add(Nat.mul(k, q), Nat.mul(q, u)), Equal.cong(Nat, Nat, y => Nat.mul(q, y), v, Nat.add(k, u), mn),
        Equal.trans(Nat, Nat.mul(q, Nat.add(k, u)), Nat.add(Nat.mul(q, k), Nat.mul(q, u)), Nat.add(Nat.mul(k, q), Nat.mul(q, u)), A.mul_add(q, k, u), Equal.cong(Nat, Nat, y => Nat.add(y, Nat.mul(q, u)), Nat.mul(q, k), Nat.mul(k, q), A.mul_comm(q, k))))))
    : {Nat.add(b, Nat.add(Nat.mul(q, u), g)) == Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)) : Nat}}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{6n}, T.V{5n}}, T.V{4n}}}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{3n}}}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{6n}}}], [a, owed, b, g, h, Nat.mul(q, u), Nat.mul(k, q)],
    (A.le_of_eq(Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), Nat.add(b, Nat.add(Nat.mul(q, u), g)), Equal.sym(Nat, Nat.add(b, Nat.add(Nat.mul(q, u), g)), Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), e2)), (wn, Unit{})), {==})

def went_grew(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, w: Li.Went(g, owed, q, k, h)) -> T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))):
  (a, b) = w
  (c, d) = b
  c

# ---- The numbers of a phase conveyor ----

def lag_any(b: Bool, had: Bool, odd: Bool, f: Bool) -> T.Le(Sp.lag_of(b, Sp.lag(True{}, had, odd, f, True{})), 3n):
  match b had odd f:
    case True{} had odd f:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{}:
      {==}
    case False{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{}:
      {==}
    case False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{}:
      {==}

# r2: how many ticks the end may still wait.
def Pick(+h: Nat, +owed: Nat, +q: Nat, +k: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool) -> Data:
  Sigma<&2, &2, Nat, +r2 => M.Both(T.Le(Nat.add(h, Nat.mul(r2, owed)), Nat.mul(5n, q)), T.Le(Sp.lag_of(Nat.is_lt(Nat.add(k, n), 10n), Sp.lag(True{}, had, odd, f, True{})), r2))>

# An item went in, or less than an item is owed: three ticks are free.
def pick_three(+owed: Nat, +q: Nat, +h: Nat, +k: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, +le: T.Le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q))) -> Pick(h, owed, q, k, n, had, odd, f):
  (3n, (le, lag_any(Nat.is_lt(Nat.add(k, n), 10n), had, odd, f)))

def went_in(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +kq: Nat, +r: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), up: Either<&2, &2, {h == 0n : Nat}, T.Le(Nat.add(h, Nat.add(q, kq)), Nat.add(g, owed))>) -> T.Le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q)):
  match up:
    case Inl{+z}:
      %Equal.sym(Nat, h, 0n, z) : T.Le(Nat.add(_, Nat.mul(3n, owed)), Nat.mul(5n, q))
      T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{4n, T.V{0n}}, T.V{1n}}], [owed, q], (four, Unit{}), {==})
    case Inr{+u}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Times{5n, T.V{2n}}},
        [T.Claim{T.Times{4n, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.Times{5n, T.V{2n}}}], [h, owed, q, kq, g, Nat.mul(r, owed)],
        (four, (u, (low, Unit{}))), {==})

def less_one(+owed: Nat, +q: Nat, +h: Nat, +four: T.Le(Nat.mul(4n, owed), q), +l: T.Le(1n+h, q)) -> T.Le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Times{4n, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}], [h, owed, q], (four, (l, Unit{})), {==})

# It is full: the end has a tick more than it needs, and this is that tick.
def pick_full(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, r: Nat, +no: M.No(Nat.is_lt(n, 10n)), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(1n+Sp.lag(True{}, had, odd, f, True{}), r), +up: T.Le(h, Nat.add(g, owed))) -> Pick(h, owed, q, 0n, n, had, odd, f):
  match r:
    case 0n:
      Empty.absurd(Pick(h, owed, q, 0n, n, had, odd, f), A.false_true(st))
    case 1n++s:
      (s, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Times{5n, T.V{2n}}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}], [h, Nat.mul(s, owed), q, g, owed], (low, (up, Unit{})), {==}),
        (%Equal.sym(Bool, Nat.is_lt(n, 10n), False{}, no) : T.Le(Sp.lag_of(_, Sp.lag(True{}, had, odd, f, True{})), s)
          st)))

def open_tie(+n: Nat, +x: Nat, +r: Nat, +no: M.No(Nat.is_lt(n, 10n)), +h: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), x), r)) -> T.Le(x, r):
  (%no : T.Le(Sp.lag_of(_, x), r)
    h)

def zero_up(+g: Nat, +owed: Nat, +h: Nat, up: Either<&2, &2, {h == 0n : Nat}, T.Le(Nat.add(h, 0n), Nat.add(g, owed))>) -> T.Le(h, Nat.add(g, owed)):
  match up:
    case Inl{+z}:
      %Equal.sym(Nat, h, 0n, z) : T.Le(_, Nat.add(g, owed))
      A.zero_le(Nat.add(g, owed))
    case Inr{+u}:
      %A.add_zero(h) : T.Le(_, Nat.add(g, owed))
      u

def pick_shut(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, +r: Nat, k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), 1n+Sp.lag(True{}, had, odd, f, True{})), r), +up: Either<&2, &2, {h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))>, end: St.OneOf(M.No(Nat.is_lt(Nat.add(k, n), 10n)), T.Le(1n, k))) -> Pick(h, owed, q, k, n, had, odd, f):
  match k end:
    case 1n++i e:
      pick_three(owed, q, h, 1n+i, n, had, odd, f, went_in(g, owed, q, h, Nat.mul(i, q), r, four, low, up))
    case 0n Inl{+no}:
      pick_full(g, owed, q, h, n, had, odd, f, r, no, low, open_tie(n, 1n+Sp.lag(True{}, had, odd, f, True{}), r, no, st), zero_up(g, owed, h, up))
    case 0n Inr{+one}:
      Empty.absurd(Pick(h, owed, q, 0n, n, had, odd, f), A.false_true(one))

# The credit never passes five items.
def over_go(+g: Nat, +owed: Nat, +q: Nat, +n: Nat, r: Nat, +x: Nat, k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), 1n+x), r), +ov: T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, owed)), end: St.OneOf(M.No(Nat.is_lt(Nat.add(k, n), 10n)), T.Le(1n, k))) -> Empty:
  match r k end:
    case r 1n++i e:
      A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{4n, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Times{5n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.V{1n}}, T.Plus{T.V{1n}, T.V{4n}}}}, T.Plus{T.V{2n}, T.V{0n}}}], [owed, q, g, Nat.mul(r, owed), Nat.mul(i, q)], (four, (low, (ov, Unit{}))), {==}))
    case 0n 0n Inl{+no}:
      A.false_true(open_tie(n, 1n+x, 0n, no, st))
    case 1n++s 0n Inl{+no}:
      A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}, T.Times{5n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.V{1n}}, T.K{0n}}}, T.Plus{T.V{2n}, T.V{0n}}}], [owed, q, g, Nat.mul(s, owed)], (low, (ov, Unit{})), {==}))
    case 0n 0n Inr{+one}:
      A.false_true(one)
    case 1n++s 0n Inr{+one}:
      A.false_true(one)

def up_data(+h: Nat, +a: Nat, +b: Nat, u: {h == 0n : Nat} | T.Le(a, b)) -> Either<&2, &2, {h == 0n : Nat}, T.Le(a, b)>:
  match u:
    case Inl{+x}:
      Inl{x}
    case Inr{+x}:
      Inr{x}

def pick_end(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, +r: Nat, +k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), 1n+Sp.lag(True{}, had, odd, f, True{})), r), +up: Either<&2, &2, {h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))>, end: T.Le(1n+h, q) | St.OneOf(M.No(Nat.is_lt(Nat.add(k, n), 10n)), T.Le(1n, k))) -> Pick(h, owed, q, k, n, had, odd, f):
  match end:
    case Inl{+l}:
      pick_three(owed, q, h, k, n, had, odd, f, less_one(owed, q, h, four, l))
    case Inr{s}:
      pick_shut(g, owed, q, h, n, had, odd, f, r, k, four, low, st, up, s)

def pick_is(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, +r: Nat, +k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), 1n+Sp.lag(True{}, had, odd, f, True{})), r), a: Arr.Arrival(g, owed, q, k, h, St.OneOf(M.No(Nat.is_lt(Nat.add(k, n), 10n)), T.Le(1n, k)))) -> M.Both(T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))), Pick(h, owed, q, k, n, had, odd, f)):
  (most, x) = a
  match x:
    case Inl{y}:
      (+in, y1) = y
      (up, end) = y1
      (in, pick_end(g, owed, q, h, n, had, odd, f, r, k, four, low, st, up_data(h, Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed), up), end))
    case Inr{y}:
      (e, y1) = y
      (ov, s) = y1
      Empty.absurd(M.Both(T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))), Pick(h, owed, q, k, n, had, odd, f)), over_go(g, owed, q, n, r, Sp.lag(True{}, had, odd, f, True{}), k, four, low, st, ov, s))

# ---- The books of the three notes ----

def val_tail(+item: M.Item, +m: Nat, +n: Nat, +r: Nat, +h: Nat, +from: Nat) -> {Ta.val(Ta.InLine{item, m}, Sp.Tail{True{}, item, n, r, h, from}) == Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), n), h) : Nat}:
  %Equal.sym(Bool, M.same_item(item, item), True{}, Ga.same_self(item)) : {Ta.when(_, Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), n), h)) == Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), n), h) : Nat}
  {==}

def val_link(+item: M.Item, +m: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat) -> {Ta.val(Ta.InLine{item, m}, Sp.Link{True{}, item, n, odd, had, far}) == Nat.mul(Nat.mul(m, Sp.worth(item)), n) : Nat}:
  %Equal.sym(Bool, M.same_item(item, item), True{}, Ga.same_self(item)) : {Ta.when(_, Nat.mul(Nat.mul(m, Sp.worth(item)), n)) == Nat.mul(Nat.mul(m, Sp.worth(item)), n) : Nat}
  {==}

def three_steps(+s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +t0: Nat, +tg: Nat, +th: Nat, +l0: Nat, +l1: Nat, +q: Nat, +n2: Nat, +n: Nat, +k: Nat, +g: Nat, +h: Nat, +owed: Nat,
  +e1: {Nat.add(s1, tg) == Nat.add(s0, t0) : Nat}, +e2: {Nat.add(s2, l0) == Nat.add(s1, l1) : Nat}, +e3: {Nat.add(s3, t0) == Nat.add(s2, th) : Nat},
  +vg: {tg == Nat.add(Nat.mul(q, n2), g) : Nat}, +vh: {th == Nat.add(Nat.mul(q, n2), h) : Nat}, +v0: {l0 == Nat.mul(q, n) : Nat}, +v1: {l1 == Nat.mul(q, Nat.add(k, n)) : Nat}, +in: T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q)))) -> T.Le(Nat.add(s0, owed), s3):
  +mv = {Equal.trans(Nat, Nat.mul(q, Nat.add(k, n)), Nat.add(Nat.mul(q, k), Nat.mul(q, n)), Nat.add(Nat.mul(k, q), Nat.mul(q, n)), A.mul_add(q, k, n), Equal.cong(Nat, Nat, y => Nat.add(y, Nat.mul(q, n)), Nat.mul(q, k), Nat.mul(k, q), A.mul_comm(q, k))) : {Nat.mul(q, Nat.add(k, n)) == Nat.add(Nat.mul(k, q), Nat.mul(q, n)) : Nat}}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}},
    [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{4n}, T.V{6n}}, T.Plus{T.V{7n}, T.V{8n}}}, T.Claim{T.Plus{T.V{7n}, T.V{9n}}, T.Plus{T.V{2n}, T.V{3n}}},
     T.Claim{T.V{5n}, T.Plus{T.V{10n}, T.V{11n}}}, T.Claim{T.Plus{T.V{10n}, T.V{12n}}, T.V{9n}}, T.Claim{T.V{8n}, T.V{13n}}, T.Claim{T.Plus{T.V{14n}, T.V{13n}}, T.V{6n}}, T.Claim{T.Plus{T.V{11n}, T.V{1n}}, T.Plus{T.V{12n}, T.V{14n}}}],
    [s0, owed, s3, t0, s1, tg, l1, s2, l0, th, Nat.mul(q, n2), g, h, Nat.mul(q, n), Nat.mul(k, q)],
    (A.le_of_eq(Nat.add(s0, t0), Nat.add(s1, tg), Equal.sym(Nat, Nat.add(s1, tg), Nat.add(s0, t0), e1)), (A.le_of_eq(Nat.add(s1, l1), Nat.add(s2, l0), Equal.sym(Nat, Nat.add(s2, l0), Nat.add(s1, l1), e2)), (A.le_of_eq(Nat.add(s2, th), Nat.add(s3, t0), Equal.sym(Nat, Nat.add(s3, t0), Nat.add(s2, th), e3)),
      (A.le_of_eq(tg, Nat.add(Nat.mul(q, n2), g), vg), (A.le_of_eq(Nat.add(Nat.mul(q, n2), h), th, Equal.sym(Nat, th, Nat.add(Nat.mul(q, n2), h), vh)), (A.le_of_eq(l0, Nat.mul(q, n), v0), (A.le_of_eq(Nat.add(Nat.mul(k, q), Nat.mul(q, n)), l1, Equal.sym(Nat, l1, Nat.add(Nat.mul(k, q), Nat.mul(q, n)), Equal.trans(Nat, l1, Nat.mul(q, Nat.add(k, n)), Nat.add(Nat.mul(k, q), Nat.mul(q, n)), v1, mv))), (in, Unit{})))))))), {==})

# ---- The end's note ----

def note_in(+e: S.Hall, +zs: +List<Sp.Spot>, w: B.Work, +far: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +x: Sp.Spot, +y: Sp.Spot,
  +get: {List.get(&2, Sp.Spot, zs, far) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), far) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), far) == Some{c} : Maybe<&2, B.Cell>}, +go: {List.get(&2, B.Cell, S.h_olds(e), far) == Some{c0} : Maybe<&2, B.Cell>},
  +pl: M.Yes(Mo.plain(Some{p})), +same: {Pl.kind(x) == Pl.kind(y) : Sp.Spot}, +l: M.Yes(Sp.live(x)), +fit: Sp.Fit(S.h_r(e), p, y, c, c0), +q: Sp.Queue(far, y, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w)), all: Pu.Stand(e, None{}, zs, w)) -> Pu.Stand(e, None{}, List.set(&2, Sp.Spot, zs, far, y), w):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (+b, ok) = all
      ((%Pd.set_same(cells, far, c, gc) : S.Blocks(e, List.set(&2, Sp.Spot, zs, far, y), _, todo, done)
        S.blocks_set(e, zs, cells, Ls.Keep{}, far, todo, done, p, c0, x, y, c, get, gp, go, pl, same, l, fit, q, b)), ok)

def tail_fit(+r0: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +n2: Nat, +r: Nat, +h: Nat, +r2: Nat, +h2: Nat, +j: Nat, +free: {Sp.r_cap(r0) == Sp.Free{} : Sp.Caps}, +low: T.Le(Nat.add(h2, Nat.mul(r2, Sp.r_owed(r0))), Nat.mul(5n, Nat.mul(Sp.r_m(r0), Sp.worth(item)))), f: Sp.Fit(r0, p, Sp.Tail{True{}, item, n2, r, h, j}, c, c0)) -> Sp.Fit(r0, p, Sp.Tail{True{}, item, n2, r2, h2, j}, c, c0):
  (a, f1) = f
  (nm, un) = a
  (pc, f2) = f1
  (ten, lo) = f2
  ((nm, Pd.free_under(Sp.r_cap(r0), item, h2, free)), (pc, (ten, low)))

def note_with(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +far: Nat, +item: M.Item, +n2: Nat, +r: Nat, +h: Nat, +r2: Nat, +h2: Nat, +j: Nat, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +low: T.Le(Nat.add(h2, Nat.mul(r2, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +get: {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{True{}, item, n2, r, h, j}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, None{}, zs, w),
  +p: B.Part, +c: B.Cell, +c0: B.Cell, +gp: {List.get(&2, B.Part, S.h_parts(e), far) == Some{p} : Maybe<&2, B.Part>}, +g2: {List.get(&2, B.Cell, B.cells_of(w), far) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), far) == Some{c0} : Maybe<&2, B.Cell>}, +fit: Sp.Fit(S.h_r(e), p, Sp.Tail{True{}, item, n2, r, h, j}, c, c0), +q: Sp.Queue(far, Sp.Tail{True{}, item, n2, r, h, j}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w))) -> Pu.Stand(e, None{}, List.set(&2, Sp.Spot, zs, far, Sp.Tail{True{}, item, n2, r2, h2, j}), w):
  note_in(e, zs, w, far, p, c, c0, Sp.Tail{True{}, item, n2, r, h, j}, Sp.Tail{True{}, item, n2, r2, h2, j}, get, gp, g2, g3, Ho.exit_plain(p, Ph.tail_part(S.h_r(e), p, c, c0, True{}, item, n2, r, h, j, fit)), {==}, {==}, tail_fit(S.h_r(e), p, c, c0, item, n2, r, h, r2, h2, j, free, low, fit), q, st)

def note_found(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +far: Nat, +item: M.Item, +n2: Nat, +r: Nat, +h: Nat, +r2: Nat, +h2: Nat, +j: Nat, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +low: T.Le(Nat.add(h2, Nat.mul(r2, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +get: {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{True{}, item, n2, r, h, j}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, None{}, zs, w),
  fo: Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), far, far, Sp.Tail{True{}, item, n2, r, h, j}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Pu.Stand(e, None{}, List.set(&2, Sp.Spot, zs, far, Sp.Tail{True{}, item, n2, r2, h2, j}), w):
  (+p, r1) = fo
  (+c, r3) = r1
  (+c0, r4) = r3
  (gs, r5) = r4
  (gp, g23) = gs
  (g2, g3) = g23
  (fit, q) = r5
  note_with(e, zs, w, far, item, n2, r, h, r2, h2, j, free, low, get, st, p, c, c0, gp, g2, g3, fit, q)

def tail_note(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +far: Nat, +item: M.Item, +n2: Nat, +r: Nat, +h: Nat, +r2: Nat, +h2: Nat, +j: Nat, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +low: T.Le(Nat.add(h2, Nat.mul(r2, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +get: {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{True{}, item, n2, r, h, j}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, None{}, zs, w)) -> Pu.Stand(e, None{}, List.set(&2, Sp.Spot, zs, far, Sp.Tail{True{}, item, n2, r2, h2, j}), w):
  note_found(e, zs, w, far, item, n2, r, h, r2, h2, j, free, low, get, st, Fi.found(e, None{}, zs, w, far, Sp.Tail{True{}, item, n2, r, h, j}, get, st))

def spot_same(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +h: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}) -> {List.set(&2, Sp.Spot, xs, j, x) == xs : +List<Sp.Spot>}:
  match xs j:
    case Nil{} i:
      {==}
    case Con{+a, +r} 0n:
      Equal.cong(Sp.Spot, +List<Sp.Spot>, s => s <> r, x, a, Equal.sym(Sp.Spot, a, x, Su.some_is(~Sp.Spot, a, x, h)))
    case Con{+a, +r} 1n++m:
      Equal.cong(+List<Sp.Spot>, +List<Sp.Spot>, s => a <> s, List.set(&2, Sp.Spot, r, m, x), r, spot_same(r, m, x, h))

# ---- What the three notes leave as it was ----

def meets_link(+zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +n2: Nat, +r: Nat, +gl: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +le: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(True{}, had, odd, Sp.is_full(n2), True{})), r)) -> Tz.Meets(List.get(&2, Sp.Spot, zs, j), True{}, n2, r):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, zs, j), Some{Sp.Link{True{}, item, n, odd, had, far}}, gl) : Tz.Meets(_, True{}, n2, r)
  le

def pulled(+zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +gl: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}) -> Sp.Pulls(far, item, List.get(&2, Sp.Spot, zs, j)):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, zs, j), Some{Sp.Link{True{}, item, n, odd, had, far}}, gl) : Sp.Pulls(far, item, _)
  ({==}, {==})

def drawn(+zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +n2: Nat, +r: Nat, +h: Nat, +gt: {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{True{}, item, n2, r, h, j}} : Maybe<&2, Sp.Spot>}, +le: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(True{}, had, odd, Sp.is_full(n2), True{})), r)) -> Sp.Drawn(j, True{}, item, n, odd, had, List.get(&2, Sp.Spot, zs, far)):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, zs, far), Some{Sp.Tail{True{}, item, n2, r, h, j}}, gt) : Sp.Drawn(j, True{}, item, n, odd, had, _)
  ({==}, ({==}, le))

# The end's note changed.
def outs_note(+bs: +List<Nat>, +zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +n2: Nat, +r: Nat, +h: Nat, +r2: Nat, +h2: Nat, +ne: M.No(Nat.is_eq(far, j)), +gl: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gt: {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{True{}, item, n2, r, h, j}} : Maybe<&2, Sp.Spot>}, +le: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(True{}, had, odd, Sp.is_full(n2), True{})), r2), +ou: Ta.Outlets(bs, zs, 0n, 0n)) -> Ta.Outlets(bs, List.set(&2, Sp.Spot, zs, far, Sp.Tail{True{}, item, n2, r2, h2, j}), 0n, 0n):
  Ph.outlets_phase(bs, zs, 0n, 0n, far, Sp.Tail{True{}, item, n2, r, h, j}, Sp.Tail{True{}, item, n2, r2, h2, j}, gt, {==}, {==}, ({==}, ({==}, meets_link(zs, j, item, n, odd, had, far, n2, r2, gl, le))),
    pulled(List.set(&2, Sp.Spot, zs, far, Sp.Tail{True{}, item, n2, r2, h2, j}), j, item, n, odd, had, far, Ho.far_gone(zs, far, j, Sp.Tail{True{}, item, n2, r2, h2, j}, Sp.Link{True{}, item, n, odd, had, far}, ne, gl)), ou)

def outs_more(+bs: +List<Nat>, +zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +n2: Nat, +k: Nat, +ne: M.No(Nat.is_eq(j, far)), +gl: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gt: {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{True{}, item, n2, 3n, 0n, j}} : Maybe<&2, Sp.Spot>}, +ou: Ta.Outlets(bs, zs, 0n, 0n)) -> Ta.Outlets(bs, List.set(&2, Sp.Spot, zs, j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), 0n, 0n):
  Ph.outlets_phase(bs, zs, 0n, 0n, j, Sp.Link{True{}, item, n, odd, had, far}, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}, gl, {==}, {==}, ({==}, {==}),
    drawn(List.set(&2, Sp.Spot, zs, j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), j, item, Nat.add(k, n), odd, had, far, n2, 3n, 0n, Ho.far_gone(zs, j, far, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}, Sp.Tail{True{}, item, n2, 3n, 0n, j}, ne, gt), lag_any(Nat.is_lt(Nat.add(k, n), 10n), had, odd, Sp.is_full(n2))), ou)

# ---- After the rounds ----

def thru_end(+e: S.Hall, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n0: Nat, +odd: Bool, +had: Bool, +n2: Nat, +r: Nat, +g: Nat, +top: Nat, +n: Nat, +pp: Nat, +came: Bool, +dd: Nat, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +ne: M.No(Nat.is_eq(j, far)), +gl: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{True{}, item, n0, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gt: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{True{}, item, n2, r, g, j}} : Maybe<&2, Sp.Spot>}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), far, item)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +rest: Nat, +k: Nat, +w: B.Work, +h: Nat, +r2: Nat, +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +cv: Arr.Covered(h, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd))),
  +in: T.Le(Nat.add(g, Sp.r_owed(S.h_r(e))), Nat.add(h, Nat.mul(k, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))))), +low: T.Le(Nat.add(h, Nat.mul(r2, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +tie: T.Le(Sp.lag_of(Nat.is_lt(Nat.add(k, n0), 10n), Sp.lag(True{}, had, odd, Sp.is_full(n2), True{})), r2)) -> Intake(e, xs, j, item, g, top, n, pp, came, dd, B.Fill{rest, k, w}):
  +en = {Ho.turn_ne(j, far, ne) : M.No(Nat.is_eq(far, j))}
  +g1 = {Ta.get_set(xs, far, Sp.Tail{True{}, item, n2, r, g, j}, Sp.Tail{True{}, item, n2, 3n, 0n, j}, gt) : {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), far) == Some{Sp.Tail{True{}, item, n2, 3n, 0n, j}} : Maybe<&2, Sp.Spot>}}
  +l1 = {Ho.far_gone(xs, far, j, Sp.Tail{True{}, item, n2, 3n, 0n, j}, Sp.Link{True{}, item, n0, odd, had, far}, en, gl) : {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j) == Some{Sp.Link{True{}, item, n0, odd, had, far}} : Maybe<&2, Sp.Spot>}}
  +g2 = {Ho.far_gone(List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, far, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}, Sp.Tail{True{}, item, n2, 3n, 0n, j}, ne, g1) : {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), far) == Some{Sp.Tail{True{}, item, n2, 3n, 0n, j}} : Maybe<&2, Sp.Spot>}}
  +l2 = {Ta.get_set(List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, n0, odd, had, far}, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}, l1) : {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), j) == Some{Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}} : Maybe<&2, Sp.Spot>}}
  +ys = {List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), far, Sp.Tail{True{}, item, n2, r2, h, j}) : +List<Sp.Spot>}
  +sy = {tail_note(e, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), w, far, item, n2, 3n, 0n, r2, h, j, free, low, g2, st) : Pu.Stand(e, None{}, ys, w)}
  (h, (ys, (sy, (outs_note(Pl.p_outs(S.h_p(e)), List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), j, item, Nat.add(k, n0), odd, had, far, n2, 3n, 0n, r2, h, en, l2, g2, tie, outs_more(Pl.p_outs(S.h_p(e)), List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, item, n0, odd, had, far, n2, k, ne, l1, g1,
      outs_note(Pl.p_outs(S.h_p(e)), xs, j, item, n0, odd, had, far, n2, r, g, 3n, 0n, en, gl, gt, lag_any(Nat.is_lt(n0, 10n), had, odd, Sp.is_full(n2)), ou))),
    (fu, (dn, (Ki.kin_trans(item, xs, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), ys, Ki.kin_trans(item, xs, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), Ki.kin_set(item, xs, far, Sp.Tail{True{}, item, n2, r, g, j}, Sp.Tail{True{}, item, n2, 3n, 0n, j}, gt, {==}, {==}), Ki.kin_set(item, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, n0, odd, had, far}, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}, l1, {==}, {==})), Ki.kin_set(item, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), far, Sp.Tail{True{}, item, n2, 3n, 0n, j}, Sp.Tail{True{}, item, n2, r2, h, j}, g2, {==}, {==})),
      (three_steps(Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), far, Sp.Tail{True{}, item, n2, r2, h, j}), Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.val(Ta.InLine{item, Sp.r_m(S.h_r(e))}, Sp.Tail{True{}, item, n2, 3n, 0n, j}), Ta.val(Ta.InLine{item, Sp.r_m(S.h_r(e))}, Sp.Tail{True{}, item, n2, r, g, j}), Ta.val(Ta.InLine{item, Sp.r_m(S.h_r(e))}, Sp.Tail{True{}, item, n2, r2, h, j}), Ta.val(Ta.InLine{item, Sp.r_m(S.h_r(e))}, Sp.Link{True{}, item, n0, odd, had, far}), Ta.val(Ta.InLine{item, Sp.r_m(S.h_r(e))}, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n2, n0, k, g, h, Sp.r_owed(S.h_r(e)),
          Ta.sum_set(xs, far, Ta.InLine{item, Sp.r_m(S.h_r(e))}, Sp.Tail{True{}, item, n2, r, g, j}, Sp.Tail{True{}, item, n2, 3n, 0n, j}, gt), Ta.sum_set(List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Ta.InLine{item, Sp.r_m(S.h_r(e))}, Sp.Link{True{}, item, n0, odd, had, far}, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}, l1), Ta.sum_set(List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), far, Ta.InLine{item, Sp.r_m(S.h_r(e))}, Sp.Tail{True{}, item, n2, 3n, 0n, j}, Sp.Tail{True{}, item, n2, r2, h, j}, g2),
          val_tail(item, Sp.r_m(S.h_r(e)), n2, r, g, j), val_tail(item, Sp.r_m(S.h_r(e)), n2, r2, h, j), val_link(item, Sp.r_m(S.h_r(e)), n0, odd, had, far), val_link(item, Sp.r_m(S.h_r(e)), Nat.add(k, n0), odd, had, far), in),
        (cv, Ti.limits_solo(List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), far, Sp.Tail{True{}, item, n2, r2, h, j}), far, item, h, Sp.Tail{True{}, item, n2, r2, h, j}, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(ys), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, None{}, ys, w, sy)) : M.Yes(Ti.solo(_, far, item))
          sol), Ta.get_set(List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), far, Sp.Tail{True{}, item, n2, 3n, 0n, j}, Sp.Tail{True{}, item, n2, r2, h, j}, g2), Ti.lim_own(item, h, h, A.le_refl(h))))))))))))

def thru_pick(+e: S.Hall, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n0: Nat, +odd: Bool, +had: Bool, +n2: Nat, +r: Nat, +g: Nat, +top: Nat, +n: Nat, +pp: Nat, +came: Bool, +dd: Nat, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +ne: M.No(Nat.is_eq(j, far)), +gl: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{True{}, item, n0, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gt: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{True{}, item, n2, r, g, j}} : Maybe<&2, Sp.Spot>}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), far, item)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +rest: Nat, +k: Nat, +w: B.Work, +h: Nat, +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +cv: Arr.Covered(h, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd))),
  x: M.Both(T.Le(Nat.add(g, Sp.r_owed(S.h_r(e))), Nat.add(h, Nat.mul(k, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))))), Pick(h, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, n0, had, odd, Sp.is_full(n2)))) -> Intake(e, xs, j, item, g, top, n, pp, came, dd, B.Fill{rest, k, w}):
  (+in, y) = x
  (+r2, z) = y
  (low, tie) = z
  thru_end(e, xs, j, far, item, n0, odd, had, n2, r, g, top, n, pp, came, dd, free, ne, gl, gt, sol, ou, rest, k, w, h, r2, st, dn, fu, cv, in, low, tie)

def thru_paid(+e: S.Hall, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n0: Nat, +odd: Bool, +had: Bool, +n2: Nat, +r: Nat, +g: Nat, +top: Nat, +n: Nat, +pp: Nat, +came: Bool, +dd: Nat, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +ne: M.No(Nat.is_eq(j, far)), +gl: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{True{}, item, n0, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gt: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{True{}, item, n2, r, g, j}} : Maybe<&2, Sp.Spot>}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), far, item)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +four: T.Le(Nat.mul(4n, Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +low: T.Le(Nat.add(g, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +tie: T.Le(Sp.lag_of(Nat.is_lt(n0, 10n), 1n+Sp.lag(True{}, had, odd, Sp.is_full(n2), True{})), r), +rest: Nat, +k: Nat, +w: B.Work, +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w),
  cr: Dt.Credited(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, 1n+pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd)), St.OneOf(M.No(Nat.is_lt(Nat.add(k, n0), 10n)), T.Le(1n, k)))) -> Intake(e, xs, j, item, g, top, n, pp, came, dd, B.Fill{rest, k, w}):
  (+h, cx) = cr
  (ar, cv) = cx
  thru_pick(e, xs, j, far, item, n0, odd, had, n2, r, g, top, n, pp, came, dd, free, ne, gl, gt, sol, ou, rest, k, w, h, st, dn, fu, cv, pick_is(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), h, n0, had, odd, Sp.is_full(n2), r, k, four, low, tie, ar))

def shut_type(+rest: Nat, -Sh: Data, s: St.OneOf(T.Le(1n+rest, 1n), Sh)) -> T.Le(1n+rest, 1n) | Sh:
  match s:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{x}

def thru_room(+e: S.Hall, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n0: Nat, +odd: Bool, +had: Bool, +n2: Nat, +r: Nat, +g: Nat, +top: Nat, +n: Nat, +pp: Nat, +came: Bool, +dd: Nat, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +ne: M.No(Nat.is_eq(j, far)), +gl: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{True{}, item, n0, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gt: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{True{}, item, n2, r, g, j}} : Maybe<&2, Sp.Spot>}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), far, item)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +four: T.Le(Nat.mul(4n, Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +low: T.Le(Nat.add(g, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +tie: T.Le(Sp.lag_of(Nat.is_lt(n0, 10n), 1n+Sp.lag(True{}, had, odd, Sp.is_full(n2), True{})), r), +l: Nat, +qp: T.Le(1n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n)), +was: T.Le(dd, pp), +rest: Nat, +k: Nat, +w: B.Work, +dl: T.Le(Dt.debt(rest, n, pp, came, dd), pp), +sum: {Nat.add(rest, k) == Nat.add(M.ones(came), l) : Nat}, +s: St.OneOf(T.Le(1n+rest, 1n), St.OneOf(M.No(Nat.is_lt(Nat.add(k, n0), 10n)), T.Le(1n, k))),
  rm: M.Both(Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n0), odd, had, far}), w), M.Both({Se.done_of(w) == Nil{} : +List<Nat>}, Pu.Fuel(Nat.mul(3n, top), top, w)))) -> Intake(e, xs, j, item, g, top, n, pp, came, dd, B.Fill{rest, k, w}):
  (st, x) = rm
  (dn, fu) = x
  thru_paid(e, xs, j, far, item, n0, odd, had, n2, r, g, top, n, pp, came, dd, free, ne, gl, gt, sol, ou, four, low, tie, rest, k, w, st, dn, fu, Dt.credit_on(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, n, pp, l, dd, came, rest, St.OneOf(M.No(Nat.is_lt(Nat.add(k, n0), 10n)), T.Le(1n, k)), qp, cov, inn, was, dl, sum, shut_type(rest, St.OneOf(M.No(Nat.is_lt(Nat.add(k, n0), 10n)), T.Le(1n, k)), s)))

def thru_fell(+e: S.Hall, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n0: Nat, +odd: Bool, +had: Bool, +n2: Nat, +r: Nat, +g: Nat, +top: Nat, +n: Nat, +pp: Nat, +came: Bool, +dd: Nat, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +ne: M.No(Nat.is_eq(j, far)), +gl: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{True{}, item, n0, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gt: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{True{}, item, n2, r, g, j}} : Maybe<&2, Sp.Spot>}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), far, item)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +four: T.Le(Nat.mul(4n, Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +low: T.Le(Nat.add(g, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +tie: T.Le(Sp.lag_of(Nat.is_lt(n0, 10n), 1n+Sp.lag(True{}, had, odd, Sp.is_full(n2), True{})), r), +l: Nat, +qp: T.Le(1n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n)), +was: T.Le(dd, pp), +t: B.Tick, +dir: Game.Rot, +back: Nat, f: B.Fill, +dl: T.Le(Dt.debt(In.rest_of(f), n, pp, came, dd), pp), x: Th.Fell(e, t, xs, j, far, item, n0, odd, had, n2, dir, back, top, Nat.add(M.ones(came), l), f)) -> Intake(e, xs, j, item, g, top, n, pp, came, dd, f):
  match f:
    case B.Fill{+rest, +k, +w}:
      (rm, y) = x
      (sum, s) = y
      thru_room(e, xs, j, far, item, n0, odd, had, n2, r, g, top, n, pp, came, dd, free, ne, gl, gt, sol, ou, four, low, tie, l, qp, cov, inn, was, rest, k, w, dl, sum, s, rm)

def three_owed(+owed: Nat, +q: Nat, +four: T.Le(Nat.mul(4n, owed), q)) -> T.Le(Nat.add(0n, Nat.mul(3n, owed)), Nat.mul(5n, q)):
  T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{4n, T.V{0n}}, T.V{1n}}], [owed, q], (four, Unit{}), {==})

def thru_is(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +dir: Game.Rot, +back: Nat, +g: Nat, +top: Nat, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +kk: Nat, +w: B.Work, +far: Nat, +n0: Nat, +odd: Bool, +had: Bool, +n2: Nat, +r: Nat, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +some: T.Le(1n, Sp.r_m(S.h_r(e))), +hw: T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), kk)), +so: M.Yes(Co.solid(item)), +ne: M.No(Nat.is_eq(j, far)), +gl: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{True{}, item, n0, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gt: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{True{}, item, n2, r, g, j}} : Maybe<&2, Sp.Spot>}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), far, item)), +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{j}), dir)), +four: T.Le(Nat.mul(4n, Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +low: T.Le(Nat.add(g, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +tie: T.Le(Sp.lag_of(Nat.is_lt(n0, 10n), 1n+Sp.lag(True{}, had, odd, Sp.is_full(n2), True{})), r), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +st: Pu.Stand(e, None{}, xs, w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n)), +was: T.Le(dd, pp), +dl: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w})), n, pp, came, dd), pp)) -> Intake(e, xs, j, item, g, top, n, pp, came, dd, B.fill.go(6n, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w})):
  +l1 = {Ho.far_gone(xs, far, j, Sp.Tail{True{}, item, n2, 3n, 0n, j}, Sp.Link{True{}, item, n0, odd, had, far}, Ho.turn_ne(j, far, ne), gl) : {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j) == Some{Sp.Link{True{}, item, n0, odd, had, far}} : Maybe<&2, Sp.Spot>}}
  +s1 = {tail_note(e, xs, w, far, item, n2, r, g, 3n, 0n, j, free, three_owed(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), four), gt, st) : Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), w)}
  thru_fell(e, xs, j, far, item, n0, odd, had, n2, r, g, top, n, pp, came, dd, free, ne, gl, gt, sol, ou, four, low, tie, l, In.worth_some(Sp.r_m(S.h_r(e)), item, so, some), cov, inn, was, t, dir, back, B.fill.go(6n, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w}), dl,
    Th.fell_is(6n, e, t, xs, j, far, item, n0, odd, had, n2, dir, back, top, so, l1, ap, Nat.add(M.ones(came), l), Nat.add(M.ones(came), l), 0n, w,
      ((%Equal.sym(+List<Sp.Spot>, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, n0, odd, had, far}), List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), spot_same(List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, n0, odd, had, far}, l1)) : Pu.Stand(e, None{}, _, w)
        s1), (dn, fu)), A.add_zero(Nat.add(M.ones(came), l)), {==}))

# ---- The line that starts with a belt ----

def onto_end(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +dir: Game.Rot, +back: Nat, +g: Nat, +top: Nat, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +kk: Nat, +w: B.Work, +quick: Bool, +fresh: Bool, +due: Dr.Due, +rest: Nat, +k: Nat, +w2: B.Work, +h: Nat, +du: Dr.Due, +fr: Bool, +gl: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), j, item)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +sy: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fr, item, quick, du, h}), w2), +wn: Li.Went(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, h), +cv: Arr.Covered(h, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd))), +mn: {Dr.many(du) == Nat.add(k, Dr.many(due)) : Nat}, +dn: {Se.done_of(w2) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w2)) -> Intake(e, xs, j, item, g, top, n, pp, came, dd, B.Fill{rest, k, w2}):
  +ys = {List.set(&2, Sp.Spot, xs, j, Sp.Head{fr, item, quick, du, h}) : +List<Sp.Spot>}
  (h, (ys, (sy, (Ta.outlets_same(Pl.p_outs(S.h_p(e)), xs, 0n, 0n, j, Sp.Head{fresh, item, quick, due, g}, Sp.Head{fr, item, quick, du, h}, gl, {==}, ou), (fu, (dn, (Ki.kin_set(item, xs, j, Sp.Head{fresh, item, quick, due, g}, Sp.Head{fr, item, quick, du, h}, gl, {==}, {==}),
    (grew(Sp.r_m(S.h_r(e)), Sp.worth(item), g, h, k, Sp.r_owed(S.h_r(e)), Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(List.set(&2, Sp.Spot, xs, j, Sp.Head{fr, item, quick, du, h}), Ta.InLine{item, Sp.r_m(S.h_r(e))}), Dr.many(due), Dr.many(du),
        (%Ga.same_self(item) : {Nat.add(Ta.sum(List.set(&2, Sp.Spot, xs, j, Sp.Head{fr, item, quick, du, h}), Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.when(_, Nat.add(Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Dr.many(due)), g))) == Nat.add(Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.when(_, Nat.add(Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Dr.many(du)), h))) : Nat}
          Ta.sum_set(xs, j, Ta.InLine{item, Sp.r_m(S.h_r(e))}, Sp.Head{fresh, item, quick, due, g}, Sp.Head{fr, item, quick, du, h}, gl)), mn, went_grew(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, h, wn)),
      (cv, Ti.limits_solo(List.set(&2, Sp.Spot, xs, j, Sp.Head{fr, item, quick, du, h}), j, item, h, Sp.Head{fr, item, quick, du, h}, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(ys), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, None{}, ys, w2, sy)) : M.Yes(Ti.solo(_, j, item))
        sol), Ta.get_set(xs, j, Sp.Head{fresh, item, quick, due, g}, Sp.Head{fr, item, quick, du, h}, gl), Ti.lim_own(item, h, h, A.le_refl(h))))))))))))

def onto_is(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +dir: Game.Rot, +back: Nat, +g: Nat, +top: Nat, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +kk: Nat, +w: B.Work, +z: Pu.Sizes, +entry: Maybe<&2, Nat>, +quick: Bool, +fresh: Bool, +due: Dr.Due, +gl: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), j, item)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), f: B.Fill, x: In.Taken(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, n, pp, came, dd, f)) -> Intake(e, xs, j, item, g, top, n, pp, came, dd, f):
  match f:
    case B.Fill{+rest, +k, +w2}:
      (+h, x1) = x
      (+du, x2) = x1
      (+fr, x3) = x2
      (sy, x4) = x3
      (hm, x5) = x4
      (wn, x6) = x5
      (cv, x7) = x6
      (mn, x8) = x7
      (dn, fu) = x8
      onto_end(e, t, xs, j, item, dir, back, g, top, came, n, pp, l, dd, kk, w, quick, fresh, due, rest, k, w2, h, du, fr, gl, sol, ou, sy, wn, cv, mn, dn, fu)

# ---- Both ----

def four_owed(+owed: Nat, +m: Nat, +k: Nat, +item: M.Item, +hw: T.Le(owed, Nat.mul(m, k)), +ok: M.Yes(Pl.link_ok(k, item))) -> T.Le(Nat.mul(4n, owed), Nat.mul(m, Sp.worth(item))):
  In.scale_num(owed, m, k, Sp.worth(item), 4n, hw, (%Equal.sym(Nat, Nat.mul(1n, Sp.worth(item)), Sp.worth(item), A.one_mul(Sp.worth(item))) : T.Le(Nat.mul(4n, k), _)
    M.left(Nat.is_le(Nat.mul(4n, k), Sp.worth(item)), Nat.is_le(Nat.add(Pl.brim(k, item, True{}), Nat.mul(3n, k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(25n, Sp.worth(item)))), ok)))

law intake_is:
  for lip: Pl.Lip
  for +e: S.Hall
  for +t: B.Tick
  for +xs: +List<Sp.Spot>
  for +j: Nat
  for +item: M.Item
  for +dir: Game.Rot
  for +back: Nat
  for +g: Nat
  for +top: Nat
  for +came: Bool
  for +n: Nat
  for +pp: Nat
  for +l: Nat
  for +dd: Nat
  for +kk: Nat
  for +w: B.Work
  for +z: Pu.Sizes
  for +entry: Maybe<&2, Nat>
  for +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}
  for +gears: Pu.Gears(S.h_r(e), z)
  for +some: T.Le(1n, Sp.r_m(S.h_r(e)))
  for +hw: T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), kk))
  for +so: M.Yes(Co.solid(item))
  for +ok: M.Yes(Pl.lip_ok(kk, item, lip))
  for +gi: Pl.Gives(S.h_parts(e), entry, j, item, lip, dir, back)
  for +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), Pl.holder(j, lip), item))
  for fr: Mr.Front(xs, j, item, lip, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), g)
  for +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +st: Pu.Stand(e, None{}, xs, w)
  for +dn: {Se.done_of(w) == Nil{} : +List<Nat>}
  for +fu: Pu.Fuel(Nat.mul(3n, top), top, w)
  for +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd))
  for +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n))
  for +was: T.Le(dd, pp)
  for +dl: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w})), n, pp, came, dd), pp)
  Intake(e, xs, j, item, g, top, n, pp, came, dd, B.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w}))

def intake_is(lip, e, t, xs, j, item, dir, back, g, top, came, n, pp, l, dd, kk, w, z, entry, free, gears, some, hw, so, ok, gi, sol, fr, ou, st, dn, fu, cov, inn, was, dl):
  match lip:
    case Pl.Onto{+quick}:
      (ev, op) = gi
      (+fresh, x1) = fr
      (+due, x2) = x1
      (+gl, ca) = x2
      onto_is(e, t, xs, j, item, dir, back, g, top, came, n, pp, l, dd, kk, w, z, entry, quick, fresh, due, gl, sol, ou, B.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w}),
        In.inlet_is(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, came, n, pp, l, dd, kk, w, free, gears, some, hw, so, ok, ev, op, gl, ca, st, dn, fu, cov, inn, was, dl))
    case Pl.Thru{+far}:
      (+en, +ap) = gi
      (+n0, x1) = fr
      (+odd, x2) = x1
      (+had, x3) = x2
      (+n2, x4) = x3
      (+r, x5) = x4
      (+gl, x6) = x5
      (+gt, x7) = x6
      (tie, low) = x7
      %Equal.sym(Maybe<&2, Nat>, entry, Some{j}, en) : Intake(e, xs, j, item, g, top, n, pp, came, dd, B.fill.go(6n, S.h_parts(e), t, _, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w}))
      thru_is(e, t, xs, j, item, dir, back, g, top, came, n, pp, l, dd, kk, w, far, n0, odd, had, n2, r, free, some, hw, so, Ho.two_places(Nat.is_eq(j, far), xs, j, far, Sp.Link{True{}, item, n0, odd, had, far}, Sp.Tail{True{}, item, n2, r, g, j}, {==}, gl, gt, {==}, {==}), gl, gt, sol, ap, four_owed(Sp.r_owed(S.h_r(e)), Sp.r_m(S.h_r(e)), kk, item, hw, ok), low, tie, ou, st, dn, fu, cov, inn, was,
        (%en : T.Le(Dt.debt(In.rest_of(B.fill.go(6n, S.h_parts(e), t, _, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w})), n, pp, came, dd), pp)
          dl))
