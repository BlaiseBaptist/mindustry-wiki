import Base
import ../../../model/AnyRuns.bend as Runs
import ../../../model/AnyUp.bend as Up
import ../../../model/Arith.bend as A
import ../../../model/Blocks.bend as B
import ./RowPick.bend as C
import ../../../model/Final.bend as F
import ../../../model/Game.bend as Game
import ../../../model/KeepUp.bend as K
import ../../../model/Law.bend as L
import ../../../model/Machine.bend as M
import ../../../model/OneAny.bend as One
import ../../../model/Ports.bend as P
import ../../../model/Rate.bend as R
import ../../../model/Rule.bend as Rule
import ./RuleCertain.bend as Certain
import ../../../model/RuleTop.bend as Top
import ../../../model/Slope.bend as Sl
import ../../../model/Supply.bend as Supply
import ../../../model/Table.bend as X
import ../../../model/Timing.bend as T
import ../../../model/Top.bend as Old
import ../../../model/Yield.bend as Y

# The answers with the print named. Final.Certain says that some design is best;
# here the design is written out.
#
#   best_one   0 < w <= 3/2 silicon a second: one 4x2, 8 tiles.
#   best_two   3/2 < w <= 3: one 2x6, 12 tiles.
#   best_row   any request: the row the table picks, in the number of copies it
#              takes, from Run(q) and Rooms(q).
#
# All of it is about the official law, Rule.works.

# d in n copies meets the official law for q, it covers a tiles, and no design in
# any number of copies that meets the law for q scores lower than a tiles in n
# copies, or as low with fewer copies.
def Best(+q: R.Request, +d: B.Design, +a: Nat, +n: Nat) -> Type:
  Rule.works(q, d, n) & ({F.area(d) == a : Nat} & F.Floor(Top.official, q, F.Plan{a, n}))

# w is more than r.
def More(+w: R.Rate, +r: R.Rate) -> Data:
  {R.is_le(w, r) == False{} : Bool}

# ---- The prints ----

# w: the silicon a second. The coal inlet is connected for w a second and the
# sand inlet for 2 w, which is what the smelters use.
#
#   > S S N      S smelter, N power node, > conveyor
#   > S S >      sand comes in above, coal below, silicon leaves below
def four_by_two(+w: R.Rate) -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, w},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.scale(2n, w)}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def two_by_six(+w: R.Rate) -> B.Design:
  B.Design{B.Layout{2n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 0n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, w},
     P.Inlet{0n, 3n, Game.West{}, M.Sand{}, R.scale(2n, w)}],
    [P.Outlet{1n, 2n, Game.East{}}],
    [Game.Link{1n, 3n}]}

# One copy's share of w is w.
def share_none(w: R.Rate) -> {w == M.share(w, 0n) : R.Rate}:
  match w:
    case R.Rate{+a, +p}:
      Equal.cong(Nat, R.Rate, x => R.Rate{a, x}, p, Nat.add(p, 0n), Equal.sym(Nat, Nat.add(p, 0n), p, A.add_zero(p)))

# Any print, in one copy, with its inlets at w and 2 w.
def one_copy(+p: X.Print, +w: R.Rate, +c: R.Rate, +s: R.Rate) -> {X.made(p, w, R.scale(2n, w)) == X.design_of(p, R.Request{w, c, s}, 1n) : B.Design}:
  Equal.cong(R.Rate, B.Design, x => X.made(p, x, R.scale(2n, x)), w, M.share(w, 0n), share_none(w))

# Table.design(1n, q, 1n) and Table.design(2n, q, 1n), written out.
law design_one:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  {four_by_two(w) == X.design(1n, R.Request{w, c, s}, 1n) : B.Design}

def design_one(w, c, s):
  one_copy(X.chosen(1n), w, c, s)

law design_two:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  {two_by_six(w) == X.design(2n, R.Request{w, c, s}, 1n) : B.Design}

def design_two(w, c, s):
  one_copy(X.chosen(2n), w, c, s)

def best_as(-d: B.Design, -e: B.Design, +q: R.Request, +a: Nat, +n: Nat, same: {d == e : B.Design}, h: Best(q, e, a, n)) -> Best(q, d, a, n):
  %Equal.sym(B.Design, d, e, same) : Best(q, _, a, n)
  h

# ---- The picked row ----

# Row k in the number of copies the table takes.
def BestRow(+q: R.Request, +k: Nat) -> Type:
  Best(q, X.design(k, q, X.copies(k, q)), X.area_at(k), X.copies(k, q))

def FloorRow(+q: R.Request, +k: Nat) -> Type:
  F.Floor(Top.official, q, F.Plan{X.area_at(k), X.copies(k, q)})

def floor_row(+q: R.Request, -r: F.Row, found: X.Found(r), floor: F.Floor(Top.official, q, F.offer(r, F.units(q)))) -> FloorRow(q, X.place(r)):
  (+k, good) = found
  (+ok, +same) = good
  %same : FloorRow(q, X.place(_))
  %Equal.sym(Nat, X.place(X.row_at(k)), k, X.place_back(k, ok)) : FloorRow(q, _)
  %Equal.sym(F.Row, X.row_at(k), r, same) : F.Floor(Top.official, q, F.offer(_, F.units(q)))
  floor

def listed_row(-r: F.Row, found: X.Found(r)) -> X.Yes(X.listed(X.place(r))):
  (+k, good) = found
  (+ok, +same) = good
  %same : X.Yes(X.listed(X.place(_)))
  %Equal.sym(Nat, X.place(X.row_at(k)), k, X.place_back(k, ok)) : X.Yes(X.listed(_))
  ok

def best_at(+k: Nat, +q: R.Request, +ok: X.Yes(X.listed(k)), +want: Y.Wants(q), fit: Supply.Fits(q), run: Up.AnyUp(X.chosen(k), X.rate(X.units_at(k))),
  floor: FloorRow(q, k)) -> BestRow(q, k):
  +n = {X.copies(k, q) : Nat}
  (Runs.row_any(k, run, q, ok, want, fit),
    (X.area_core(X.units_at(k), X.smelters_at(k), X.chosen(k), X.core(k, ok), L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}), L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{})),
      floor))

# For any table: a checker that unfolds ten rows is slow.
def best_of(+q: R.Request, +rows: +List<F.Row>, +some: X.Yes(Old.some_row(rows)), ours: @r:F.Row -> F.Member(r, rows) -> X.Found(r),
  again: @r:F.Row -> F.Member(r, rows) -> X.Found(r), +want: Y.Wants(q), fit: Supply.Fits(q),
  run: Up.AnyUp(X.chosen(X.place(Old.best_row(rows, F.units(q)))), X.rate(X.units_at(X.place(Old.best_row(rows, F.units(q)))))),
  floor: F.Floor(Top.official, q, F.offer(Old.best_row(rows, F.units(q)), F.units(q)))) -> BestRow(q, X.place(Old.best_row(rows, F.units(q)))):
  +r = {Old.best_row(rows, F.units(q)) : F.Row}
  best_at(X.place(r), q, listed_row(r, ours(r, Old.best_in(rows, F.units(q), some))), want, fit, run,
    floor_row(q, r, again(r, Old.best_in(rows, F.units(q), some)), floor))

def floor_of(+q: R.Request, want: Y.Wants(q), rooms: Top.Rooms(q)) -> F.Floor(Top.official, q, Old.plan(q)):
  F.floor_rooms(~Sl.top_limit, Top.official, q, want, Top.size_any(), Old.plan(q), rooms)

def with_run(+q: R.Request, +want: Y.Wants(q), fits: Supply.Fits(q) & Supply.Fits(q), run: Top.Run(q), rooms: Top.Rooms(q)) ->
    BestRow(q, X.place(Old.best_row(X.prints(), F.units(q)))):
  (one, two) = fits
  best_of(q, X.prints(), {==}, r => i => X.find(r, i), r => i => X.find(r, i), want, one, run(want, two), floor_of(q, want, rooms))

# The print the table picks for q, named by its place: it is the best answer for
# q once it keeps up (Run) and the open size limits are proved (Rooms).
law best_row:
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for run: Top.Run(q)
  for rooms: Top.Rooms(q)
  BestRow(q, X.place(Old.best_row(X.prints(), F.units(q))))

def best_row(q, want, fit, run, rooms):
  with_run(q, want, Old.twice(q, fit), run, rooms)

# ---- One copy ----

# At most 1 + m units are one copy of a print of 1 + m units.
def one_enough(+u: Nat, +m: Nat, +pos: X.Yes(Nat.is_lt(0n, u)), +le: X.Yes(Nat.is_le(u, Nat.mul(1n, 1n+m)))) -> {F.ceil(u, m) == 1n : Nat}:
  A.le_antisym(F.ceil(u, m), 1n, F.ceil_least(u, m, 1n, le), A.succ_le_of_lt(0n, F.ceil(u, m), F.ceil_pos(u, m, pos)))

def BestIn(+q: R.Request, +k: Nat, +n: Nat) -> Type:
  Best(q, X.design(k, q, n), X.area_at(k), n)

def at_row(-k: Nat, -j: Nat, +q: R.Request, e: {k == j : Nat}, h: BestRow(q, k)) -> BestRow(q, j):
  %e : BestRow(q, _)
  h

def in_copies(+k: Nat, -n: Nat, +q: R.Request, e: {X.copies(k, q) == n : Nat}, h: BestRow(q, k)) -> BestIn(q, k, n):
  %e : BestIn(q, k, _)
  h

# Over any q: see RuleCertain.bend.
def named_one_any(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), +e: {F.ceil(F.units(q), 29n) == 1n : Nat}, rooms: Old.Rooms(q)) -> Best(q, X.design(1n, q, 1n), 8n, 1n):
  +u = {F.units(q) : Nat}
  in_copies(1n, 1n, q, one_enough(u, 29n, F.units_pos(q, want), C.upto(1n, u, e)),
    at_row(X.place(Old.best_row(X.prints(), F.units(q))), 1n, q, C.row_one(u, e, C.upto(1n, u, e)),
      best_row(q, want, fit, Certain.run_one_any(q, e), Top.rooms_over(q, rooms))))

# For every request that needs one smelter: Table.design(1n, q, 1n).
law named_one:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}
  Best(F.ask(a, p, c, s), X.design(1n, F.ask(a, p, c, s), 1n), 8n, 1n)

def named_one(a, p, c, s, fit, need):
  named_one_any(F.ask(a, p, c, s), {==}, fit, C.units_are(a, p, c, s, 1n, need), Old.rooms_one(a, p, c, s, need))

# Over any q: see RuleCertain.bend.
def named_two_any(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), +e: {F.ceil(F.units(q), 29n) == 2n : Nat}, rooms: Old.Rooms(q)) -> Best(q, X.design(2n, q, 1n), 12n, 1n):
  +u = {F.units(q) : Nat}
  in_copies(2n, 1n, q, one_enough(u, 59n, F.units_pos(q, want), C.upto(2n, u, e)),
    at_row(X.place(Old.best_row(X.prints(), F.units(q))), 2n, q, C.row_two(u, e, C.upto(2n, u, e)),
      best_row(q, want, fit, Certain.run_two_any(q, e), Top.rooms_over(q, rooms))))

# For every request that needs two: Table.design(2n, q, 1n).
law named_two:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}
  Best(F.ask(a, p, c, s), X.design(2n, F.ask(a, p, c, s), 1n), 12n, 1n)

def named_two(a, p, c, s, fit, need):
  named_two_any(F.ask(a, p, c, s), {==}, fit, C.units_are(a, p, c, s, 2n, need), Old.rooms_two(a, p, c, s, need))

# ---- From silicon a second to smelters ----

# x / b <= 3 m / 2 means 40 x <= m 60 b.
def to_ticks(+x: Nat, +b: Nat, +m: Nat, +h: T.Le(Nat.mul(x, 2n), Nat.mul(Nat.mul(3n, m), b))) -> T.Le(Nat.mul(x, 40n), Nat.mul(m, Nat.mul(60n, b))):
  +y = {Nat.mul(m, b) : Nat}
  +g = {(%A.mul_assoc(3n, m, b) : T.Le(Nat.mul(2n, x), _)
    (%A.mul_comm(x, 2n) : T.Le(_, Nat.mul(Nat.mul(3n, m), b))
     h)) : T.Le(Nat.mul(2n, x), Nat.mul(3n, y))}
  %A.mul_comm(40n, x) : T.Le(_, Nat.mul(m, Nat.mul(60n, b)))
  %R.mul_left(60n, m, b) : T.Le(Nat.mul(40n, x), _)
  T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Times{60n, T.V{1n}}}, [T.Claim{T.Times{20n, T.Times{2n, T.V{0n}}}, T.Times{20n, T.Times{3n, T.V{1n}}}}],
    [x, y], (A.mul_le_mul_l(20n, Nat.mul(2n, x), Nat.mul(3n, y), g), Unit{}), {==})

def from_ticks(+x: Nat, +b: Nat, +m: Nat, +h: T.Le(Nat.mul(x, 40n), Nat.mul(m, Nat.mul(60n, b)))) -> T.Le(Nat.mul(x, 2n), Nat.mul(Nat.mul(3n, m), b)):
  +y = {Nat.mul(m, b) : Nat}
  +g = {(%Equal.sym(Nat, Nat.mul(60n, y), Nat.mul(m, Nat.mul(60n, b)), R.mul_left(60n, m, b)) : T.Le(Nat.mul(40n, x), _)
    (%A.mul_comm(x, 40n) : T.Le(_, Nat.mul(m, Nat.mul(60n, b)))
     h)) : T.Le(Nat.mul(40n, x), Nat.mul(60n, y))}
  %A.mul_comm(2n, x) : T.Le(_, Nat.mul(Nat.mul(3n, m), b))
  %Equal.sym(Nat, Nat.mul(Nat.mul(3n, m), b), Nat.mul(3n, y), A.mul_assoc(3n, m, b)) : T.Le(Nat.mul(2n, x), _)
  R.le_mul_cancel(Nat.mul(2n, x), Nat.mul(3n, y), 19n,
    (%A.mul_comm(20n, Nat.mul(2n, x)) : T.Le(_, Nat.mul(Nat.mul(3n, y), 20n))
    (%A.mul_comm(20n, Nat.mul(3n, y)) : T.Le(Nat.mul(20n, Nat.mul(2n, x)), _)
     T.lin(T.Claim{T.Times{20n, T.Times{2n, T.V{0n}}}, T.Times{20n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Times{60n, T.V{1n}}}],
       [x, y], (g, Unit{}), {==}))))

# 1.5 silicon a second for each of k smelters.
def rate_of(k: Nat) -> R.Rate:
  R.Rate{Nat.mul(3n, k), 1n}

def least_go(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +k: Nat, +more: More(R.Rate{1n+a, p}, rate_of(k)),
  o: X.Yes(Nat.is_lt(k, F.needed(F.ask(a, p, c, s)))) | X.Yes(Nat.is_le(F.needed(F.ask(a, p, c, s)), k))) -> X.Yes(Nat.is_lt(k, F.needed(F.ask(a, p, c, s)))):
  match o:
    case Inl{lt}:
      lt
    case Inr{le}:
      +t = {F.tick(p) : Nat}
      +z = {F.ceil(Nat.mul(1n+a, 40n), t) : Nat}
      Empty.absurd(X.Yes(Nat.is_lt(k, F.needed(F.ask(a, p, c, s)))), A.true_false(
        Equal.trans(Bool, True{}, R.is_le(R.Rate{1n+a, p}, rate_of(k)), False{},
          Equal.sym(Bool, R.is_le(R.Rate{1n+a, p}, rate_of(k)), True{}, from_ticks(1n+a, 1n+p, k,
            A.le_trans(Nat.mul(1n+a, 40n), Nat.mul(z, 1n+t), Nat.mul(k, 1n+t), F.ceil_enough(Nat.mul(1n+a, 40n), t), A.mul_le_mul_r(z, k, 1n+t, le)))),
          more)))

# More than 3 k / 2 and at most 3 (1 + k) / 2 silicon a second: 1 + k smelters.
law smelters:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +k: Nat
  for +more: More(R.Rate{1n+a, p}, rate_of(k))
  for +le: R.Le(R.Rate{1n+a, p}, rate_of(1n+k))
  {F.needed(F.ask(a, p, c, s)) == 1n+k : Nat}

def smelters(a, p, c, s, k, more, le):
  +n = {F.needed(F.ask(a, p, c, s)) : Nat}
  A.le_antisym(n, 1n+k, F.ceil_least(Nat.mul(1n+a, 40n), F.tick(p), 1n+k, to_ticks(1n+a, 1n+p, 1n+k, le)),
    A.succ_le_of_lt(k, n, least_go(a, p, c, s, k, more, A.lt_or_ge(k, n))))

# ---- In plain numbers ----

# A request wants w silicon a second, has c coal and s sand a second, and these
# are enough: w coal and 2 w sand.

# 0 < w <= 3/2: one 4x2.
law best_one:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{3n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Best(R.Request{w, c, s}, four_by_two(w), 8n, 1n)

def best_one(w, c, s, some, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(Best(R.Request{R.Rate{0n, p}, c, s}, four_by_two(R.Rate{0n, p}), 8n, 1n), A.false_true(some))
    case R.Rate{1n++a, +p}:
      best_as(four_by_two(R.Rate{1n+a, p}), X.design(1n, F.ask(a, p, c, s), 1n), F.ask(a, p, c, s), 8n, 1n, design_one(R.Rate{1n+a, p}, c, s),
        named_one(a, p, c, s, (coal, sand), smelters(a, p, c, s, 0n, {==}, le)))

# 3/2 < w <= 3: one 2x6.
law best_two:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: More(w, R.Rate{3n, 1n})
  for +le: R.Le(w, R.Rate{3n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Best(R.Request{w, c, s}, two_by_six(w), 12n, 1n)

def best_two(w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(Best(R.Request{R.Rate{0n, p}, c, s}, two_by_six(R.Rate{0n, p}), 12n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      best_as(two_by_six(R.Rate{1n+a, p}), X.design(2n, F.ask(a, p, c, s), 1n), F.ask(a, p, c, s), 12n, 1n, design_two(R.Rate{1n+a, p}, c, s),
        named_two(a, p, c, s, (coal, sand), smelters(a, p, c, s, 1n, more, R.trans(R.Rate{1n+a, p}, R.Rate{3n, 0n}, rate_of(2n), le, {==}))))
