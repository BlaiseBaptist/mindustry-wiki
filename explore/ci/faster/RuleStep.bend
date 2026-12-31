import Base
import ../../../model/AnyRuns.bend as Runs
import ../../../model/AnyUp.bend as Up
import ../../../model/Arith.bend as A
import ./RowPick.bend as C
import ../../../model/Final.bend as F
import ../../../model/KeepUp.bend as K
import ../../../model/Law.bend as L
import ../../../model/Machine.bend as M
import ../../../model/Rate.bend as R
import ./RuleBest.bend as N
import ../../../model/RuleTop.bend as Top
import ../../../model/Supply.bend as Supply
import ../../../model/Table.bend as X
import ../../../model/Top.bend as Old
import ../../../model/Yield.bend as Y

# What RuleCertain3, RuleCertain4 and RuleCertain5 share: from the size limit for
# k smelters and one print with k smelters to the best answer in one copy. The
# print need not be the table's; only the area of the table's row k is used.

# ---- Nothing beats the area of row k in one copy ----

# For any table, as in RuleNamed.best_of.
def floor_in(+q: R.Request, +rows: +List<F.Row>, +some: X.Yes(Old.some_row(rows)), ours: @r:F.Row -> F.Member(r, rows) -> X.Found(r),
  floor: F.Floor(Top.official, q, F.offer(Old.best_row(rows, F.units(q)), F.units(q)))) -> N.FloorRow(q, X.place(Old.best_row(rows, F.units(q)))):
  N.floor_row(q, Old.best_row(rows, F.units(q)), ours(Old.best_row(rows, F.units(q)), Old.best_in(rows, F.units(q), some)), floor)

def floor_at(-k: Nat, -j: Nat, +q: R.Request, e: {k == j : Nat}, h: N.FloorRow(q, k)) -> N.FloorRow(q, j):
  %e : N.FloorRow(q, _)
  h

def FloorOf(+q: R.Request, +a: Nat, +n: Nat) -> Type:
  F.Floor(Top.official, q, F.Plan{a, n})

# ---- Any print ----

# What the inlets carry, in KeepUp's words (which can be used twice) and back.
def caps_of(+u: Nat, +p: X.Print, h: X.Carries(u, p)) -> K.Caps(p, X.rate(u)):
  (a, b) = h
  (a, b)

def carries_of(+u: Nat, +p: X.Print, h: K.Caps(p, X.rate(u))) -> X.Carries(u, p):
  (a, b) = h
  (a, b)

# n copies of a print with Core that keeps up serve q, if n u units are enough.
def one_serves(+u: Nat, +m: Nat, +p: X.Print, g: X.Core(u, m, p), claim: Up.AnyUp(p, X.rate(u)), two: K.TwoPorts(p), +q: R.Request, +n: Nat,
  +want: Y.Wants(q), fit: Supply.Fits(q), +enough: X.Covers(q, Nat.mul(n, u)), +a: Nat, +tiles: {X.area_in(p) == a : Nat}, floor: FloorOf(q, a, n)) ->
    N.Best(q, X.design_of(p, q, n), a, n):
  (+same, t1) = g
  (cost, t2) = t1
  (range, t3) = t2
  (clean, t4) = t3
  (caps, t5) = t4
  (lit, sound) = t5
  +cap = {caps_of(u, p, caps) : K.Caps(p, X.rate(u))}
  +coal = {L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}) : R.Rate}
  +sand = {L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}) : R.Rate}
  ((X.legal_from(u, p, carries_of(u, p, cap), sound, q, n, want, fit, enough),
      Runs.copies_any(p, X.rate(u), claim, two, cap, q, n, want, K.shared_enough(q, n, u, want, enough))),
    (Equal.trans(Nat, F.area(X.made(p, coal, sand)), X.area_in(p), a, X.area_from(p, same, coal, sand), tiles), floor))

def once(-n: Nat, +q: R.Request, +u: Nat, e: {X.times(u, q) == n : Nat}, h: X.Covers(q, Nat.mul(X.times(u, q), u))) -> X.Covers(q, Nat.mul(n, u)):
  %e : X.Covers(q, Nat.mul(_, u))
  h

# Row k is the best for q and one copy of it is enough: nothing beats its area in one copy.
law floor_step:
  for +q: R.Request
  for +want: Y.Wants(q)
  for +k: Nat
  for +row: C.Best(k, F.units(q))
  for +one: {X.copies(k, q) == 1n : Nat}
  for rooms: Top.Rooms(q)
  FloorOf(q, X.area_at(k), 1n)

def floor_copies(+k: Nat, -n: Nat, +q: R.Request, e: {X.copies(k, q) == n : Nat}, h: N.FloorRow(q, k)) -> FloorOf(q, X.area_at(k), n):
  %e : FloorOf(q, X.area_at(k), _)
  h

def floor_step(q, want, k, row, one, rooms):
  floor_copies(k, 1n, q, one,
    floor_at(X.place(Old.best_row(X.prints(), F.units(q))), k, q, row, floor_in(q, X.prints(), {==}, r => i => X.find(r, i), N.floor_of(q, want, rooms))))

# A print of k smelters and a tiles that keeps up, in one copy.
law step:
  for +k: Nat
  for +t: X.Print
  for +a: Nat
  for +tiles: {X.area_in(t) == a : Nat}
  for good: X.Good(k, t)
  for two: K.TwoPorts(t)
  for claim: Up.AnyUp(t, X.rate(Nat.mul(k, 30n)))
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +pk: X.Yes(Nat.is_lt(0n, Nat.mul(k, 30n)))
  for +one: {X.times(Nat.mul(k, 30n), q) == 1n : Nat}
  for floor: FloorOf(q, a, 1n)
  N.Best(q, X.design_of(t, q, 1n), a, 1n)

def step(k, t, a, tiles, good, two, claim, q, want, fit, pk, one, floor):
  one_serves(Nat.mul(k, 30n), k, t, X.core_of(k, t, good), claim, two, q, 1n, want, fit,
    once(1n, q, Nat.mul(k, 30n), one, X.times_enough(Nat.mul(k, 30n), q, pk, want)), a, tiles, floor)

# ---- Rates ----

def more_go(+w: R.Rate, +r: R.Rate, +low: R.Rate, b: Bool, +e: {R.is_le(w, low) == b : Bool}, +le: R.Le(low, r), +more: N.More(w, r)) -> N.More(w, low):
  match b:
    case False{}:
      e
    case True{}:
      Empty.absurd(N.More(w, low), A.true_false(Equal.trans(Bool, True{}, R.is_le(w, r), False{},
        Equal.sym(Bool, R.is_le(w, r), True{}, R.trans(w, low, r, e, le)), more)))

# What is more than r is more than anything up to r.
def more_than(+w: R.Rate, +r: R.Rate, +low: R.Rate, +le: R.Le(low, r), +more: N.More(w, r)) -> N.More(w, low):
  more_go(w, r, low, R.is_le(w, low), {==}, le, more)
