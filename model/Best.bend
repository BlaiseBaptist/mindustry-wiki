import Base
import ../Objective.bend as Laws
import ./Arith.bend as A
import ./Game.bend as Game
import ./Lift.bend as Lift
import ./Machine.bend as M
import ./Msch.bend as Msch
import ./Overlap.bend as O
import ./Place.bend as P
import ./Rate.bend as R
import ./Runs.bend as Runs
import ./Same.bend as Same
import ./Schematic.bend as S
import ./Supply.bend as Supply

# The best blueprint for a silicon request, without a search.
#
# `best` takes a runtime request q and returns either bytes and a copy count
# that are minimal among all Mindustry files (Msch.Real: the files that decode
# and hold a block, each measured on what the game builds, served as Runs.runs
# says), or a proof that no file and no copy count serves q.
#
# - 0 silicon: one conveyor, one copy. Fully proved here.
# - coal < wanted or sand < 2 wanted: refuted by Supply.possible.
# - otherwise: the least n copies of the 4x2 print with 40 num <= n den,
#   where num / den is the wanted rate per tick.
#
# Three facts are taken as arguments, not proved here: OneOven, Seed and
# TrialBound below. That a serving print passes the trial is proved (`tried`).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# The request
# -----------

def wanted(q: R.Request) -> R.Rate:
  match q:
    case R.Request{w, c, s}:
      w

def Wants(q: R.Request) -> Data:
  Yes(Nat.is_lt(0n, R.num(wanted(q))))

# n smelters, each crafting once per 40 ticks, can make what q wants per tick:
# num * 40 <= n * den, with num / den = Rate.per_tick(wanted).
def Enough(+q: R.Request, n: Nat) -> Data:
  Yes(Nat.is_le(Nat.mul(R.num(R.per_tick(wanted(q))), 40n), Nat.mul(n, R.den(R.per_tick(wanted(q))))))

# n is the least positive count with Enough.
def Least(+q: R.Request, +n: Nat) -> Type:
  Yes(Nat.is_lt(0n, n)) & (Enough(q, n) & (@m:Nat -> Enough(q, m) -> Yes(Nat.is_le(n, m))))

# The prints
# ----------

# The 4x2 print of tests/model/machine.bend: area 8, cost 66.
def oven() -> Game.Layout:
  Game.Layout{4n, 2n, [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []}, Game.Tile{Game.Conveyor{}, 0n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.East{}, []}, Game.Tile{Game.Node{}, 3n, 1n, Game.East{}, [Game.Link{1n, 0n}]}]}

# One conveyor: area 1, cost 1.
def belt() -> Game.Layout:
  Game.Layout{1n, 1n, [Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []}]}

# The facts taken as arguments
# ----------------------------

# Only one oven per print can ever craft.
def OneOven() -> Type:
  @q:R.Request -> Wants(q) -> @l:Game.Layout -> @n:Nat -> Runs.runs(q, l, n) -> Enough(q, n)

# The least such number of copies of the 4x2 print serves q.
def Seed() -> Type:
  @q:R.Request -> Wants(q) -> Supply.Fits(q) -> @n:Nat -> Least(q, n) -> Runs.runs(q, oven(), n)

# Every print the trial accepts covers a box of at least 8 tiles and costs at least 66.
def TrialBound() -> Type:
  @l:Game.Layout -> Yes(M.trial(l)) ->
    Yes(Nat.is_le(8n, Nat.mul(P.w(l), P.h(l)))) & Yes(Nat.is_le(66n, P.items(l)))

# What the answer is judged on
# ----------------------------

def W(x: +List<U32>) -> Nat:
  Lift.tally(Game.Layout, Msch.seen, P.w, 0n, x)

def H(x: +List<U32>) -> Nat:
  Lift.tally(Game.Layout, Msch.seen, P.h, 0n, x)

def C(x: +List<U32>) -> Nat:
  Lift.tally(Game.Layout, Msch.seen, P.items, 0n, x)

# Runs.runs, as the function Msch.Real takes.
def runs(q: R.Request, l: Game.Layout, n: Nat) -> Type:
  Runs.runs(q, l, n)

def Answer(+q: R.Request) -> Type:
  Msch.Real(R.Request, q, runs)

# No file and no copy count serves q.
def Unserved(+q: R.Request) -> Type:
  @y:+List<U32> -> @k:Nat -> Lift.serves(Game.Layout, R.Request, Msch.seen, runs, q, y, k) -> Empty

# The least count
# ---------------

# ceil(x / (1 + k))
def ceil(x: Nat, +k: Nat) -> Nat:
  Nat.div(Nat.add(x, k), 1n+k)

def ceil_rem(+x: Nat, +k: Nat, lt: Yes(Nat.is_lt(Nat.mod(Nat.add(x, k), 1n+k), 1n+k))) ->
    Yes(Nat.is_le(Nat.mod(Nat.add(x, k), 1n+k), k)):
  A.succ_le_of_lt(Nat.mod(Nat.add(x, k), 1n+k), 1n+k, lt)

def ceil_top(+x: Nat, +k: Nat,
    d: {Nat.add(x, k) == Nat.add(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k)) : Nat},
    lt: Yes(Nat.is_lt(Nat.mod(Nat.add(x, k), 1n+k), 1n+k))) ->
    Yes(Nat.is_le(Nat.add(x, k), Nat.add(Nat.mul(ceil(x, k), 1n+k), k))):
  %Equal.sym(Nat, Nat.add(x, k), Nat.add(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k)), d) :
    Yes(Nat.is_le(_, Nat.add(Nat.mul(ceil(x, k), 1n+k), k)))
  A.add_le_add_l(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k), k, ceil_rem(x, k, lt))

def cancel_k(+x: Nat, +k: Nat, +y: Nat, h: Yes(Nat.is_le(Nat.add(x, k), Nat.add(y, k)))) -> Yes(Nat.is_le(x, y)):
  R.le_add_cancel(k, x, y,
    %A.add_comm(x, k) : Yes(Nat.is_le(_, Nat.add(k, y)))
    %A.add_comm(y, k) : Yes(Nat.is_le(Nat.add(x, k), _))
    h)

law ceil_enough:
  for +x: Nat
  for +k: Nat
  Yes(Nat.is_le(x, Nat.mul(ceil(x, k), 1n+k)))

def ceil_enough_go(+x: Nat, +k: Nat, dm: A.DivMod(Nat.add(x, k), 1n+k)) ->
    Yes(Nat.is_le(x, Nat.mul(ceil(x, k), 1n+k))):
  (d, lt) = dm
  cancel_k(x, k, Nat.mul(ceil(x, k), 1n+k), ceil_top(x, k, d, lt))

def ceil_enough(x, k):
  ceil_enough_go(x, k, A.div_mod(Nat.add(x, k), 1n+k, {==}))

def ceil_bottom(+x: Nat, +k: Nat,
    d: {Nat.add(x, k) == Nat.add(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k)) : Nat}) ->
    Yes(Nat.is_le(Nat.mul(ceil(x, k), 1n+k), Nat.add(x, k))):
  %Equal.sym(Nat, Nat.add(x, k), Nat.add(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k)), d) :
    Yes(Nat.is_le(Nat.mul(ceil(x, k), 1n+k), _))
  A.le_add_r(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k))

def ceil_clash(+x: Nat, +k: Nat, +m: Nat, e: Yes(Nat.is_le(x, Nat.mul(m, 1n+k))),
    gt: Yes(Nat.is_lt(m, ceil(x, k))), dm: A.DivMod(Nat.add(x, k), 1n+k)) -> Empty:
  (d, lt) = dm
  +z = Nat.add(k, Nat.mul(m, 1n+k))
  A.lt_not_le(z, 1n+z, A.lt_succ(z),
    %A.add_comm(Nat.mul(m, 1n+k), k) : Yes(Nat.is_le(Nat.mul(1n+m, 1n+k), _))
    A.le_trans(Nat.mul(1n+m, 1n+k), Nat.mul(ceil(x, k), 1n+k), Nat.add(Nat.mul(m, 1n+k), k),
      A.mul_le_mul_r(1n+m, ceil(x, k), 1n+k, A.succ_le_of_lt(m, ceil(x, k), gt)),
      A.le_trans(Nat.mul(ceil(x, k), 1n+k), Nat.add(x, k), Nat.add(Nat.mul(m, 1n+k), k),
        ceil_bottom(x, k, d), A.add_le_add_r(x, Nat.mul(m, 1n+k), k, e))))

def ceil_pick(+x: Nat, +k: Nat, +m: Nat, e: Yes(Nat.is_le(x, Nat.mul(m, 1n+k))),
    o: Yes(Nat.is_le(ceil(x, k), m)) | Yes(Nat.is_lt(m, ceil(x, k)))) -> Yes(Nat.is_le(ceil(x, k), m)):
  match o:
    case Inl{le}:
      le
    case Inr{gt}:
      Empty.absurd(Yes(Nat.is_le(ceil(x, k), m)), ceil_clash(x, k, m, e, gt, A.div_mod(Nat.add(x, k), 1n+k, {==})))

law ceil_least:
  for +x: Nat
  for +k: Nat
  for +m: Nat
  for e: Yes(Nat.is_le(x, Nat.mul(m, 1n+k)))
  Yes(Nat.is_le(ceil(x, k), m))

def ceil_least(x, k, m, e):
  ceil_pick(x, k, m, e, A.le_or_gt(ceil(x, k), m))

law ceil_pos:
  for +x: Nat
  for +k: Nat
  for pos: Yes(Nat.is_lt(0n, x))
  Yes(Nat.is_lt(0n, ceil(x, k)))

def ceil_pos(x, k, pos):
  A.pos_of_mul_l(ceil(x, k), 1n+k, A.lt_le_trans(0n, x, Nat.mul(ceil(x, k), 1n+k), pos, ceil_enough(x, k)))

# 60 (1 + p) - 1: the per-tick denominator of Rate{_, p}, less one.
def tick(+p: Nat) -> Nat:
  Nat.add(p, Nat.mul(59n, 1n+p))

def count_of(w: R.Rate) -> Nat:
  match w:
    case R.Rate{0n, p}:
      1n
    case R.Rate{1n+a, +p}:
      ceil(Nat.mul(1n+a, 40n), tick(p))

# The number of copies `best` answers with.
def copies(q: R.Request) -> Nat:
  match q:
    case R.Request{w, c, s}:
      count_of(w)

def ask(a: Nat, p: Nat, c: R.Rate, s: R.Rate) -> R.Request:
  R.Request{R.Rate{1n+a, p}, c, s}

def least_of(+a: Nat, +p: Nat, -c: R.Rate, -s: R.Rate, +m: Nat, e: Enough(ask(a, p, c, s), m)) ->
    Yes(Nat.is_le(copies(ask(a, p, c, s)), m)):
  ceil_least(Nat.mul(1n+a, 40n), tick(p), m, e)

law least:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  Least(ask(a, p, c, s), copies(ask(a, p, c, s)))

def least(a, p, c, s):
  (ceil_pos(Nat.mul(1n+a, 40n), tick(p), {==}),
    (ceil_enough(Nat.mul(1n+a, 40n), tick(p)), +m => e => least_of(a, p, c, s, m, e)))

# Lexicographic order
# -------------------

def lex_go(+a: Nat, -c: Nat, +b: Nat, -d: Nat, x: Yes(Nat.is_le(a, b)), y: Yes(Nat.is_le(c, d)),
    o: Yes(Nat.is_lt(a, b)) | Yes(Nat.is_le(b, a))) -> Laws.no_worse(a, c, b, d):
  match o:
    case Inl{lt}:
      Msch.or_l(Nat.is_lt(a, b), Bool.and(Nat.is_eq(a, b), Nat.is_le(c, d)), lt)
    case Inr{ge}:
      Msch.or_r(Nat.is_lt(a, b), Bool.and(Nat.is_eq(a, b), Nat.is_le(c, d)),
        M.joined(Nat.is_eq(a, b), Nat.is_le(c, d), A.is_eq_of_eq(a, b, A.le_antisym(a, b, x, ge)), y))

# No more area and no more cost is no worse.
law lex:
  for +a: Nat
  for +c: Nat
  for +b: Nat
  for +d: Nat
  for x: Yes(Nat.is_le(a, b))
  for y: Yes(Nat.is_le(c, d))
  Laws.no_worse(a, c, b, d)

def lex(a, c, b, d, x, y):
  lex_go(a, c, b, d, x, y, A.lt_or_ge(a, b))

# Serving needs the trial
# -----------------------

# A print that never delivers can't serve a positive request.
def starve_go(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, want: Yes(Nat.is_lt(0n, a)), +l: Game.Layout, +n: Nat,
    none: Same.Barren(R.Request{R.Rate{a, p}, c, s}, l, n), d: Same.Delivers(R.Request{R.Rate{a, p}, c, s}, l, n)) -> Empty:
  (+slack, holds) = d
  +t = {1n+slack : Nat}
  +h = {A.le_of_covers(Nat.mul(a, t), slack,
    Same.nothing_wanted(a, 1n+tick(p), n, t, slack, M.init(Runs.job(R.Request{R.Rate{a, p}, c, s}, l, n)),
      none(t), holds(t))) : Yes(Nat.is_le(Nat.mul(a, t), slack))}
  A.lt_not_le(slack, t, A.lt_succ(slack), A.le_trans(t, Nat.mul(a, t), slack, A.le_mul_l(a, t, want), h))

def starve(+q: R.Request, want: Wants(q), +l: Game.Layout, +n: Nat, none: Same.Barren(q, l, n),
    works: Runs.runs(q, l, n)) -> Empty:
  match q:
    case R.Request{R.Rate{+a, +p}, +c, +s}:
      starve_go(a, p, c, s, want, l, n, none, Same.silicon_part(R.Request{R.Rate{a, p}, c, s}, l, n, works))

def tried_if(b: Bool, +q: R.Request, want: Wants(q), +l: Game.Layout, +n: Nat, +e: {M.trial(l) == b : Bool},
    works: Runs.runs(q, l, n)) -> Yes(M.trial(l)):
  match b:
    case True{}:
      e
    case False{}:
      Empty.absurd(Yes(M.trial(l)), starve(q, want, l, n, Same.rejected(q, l, n, e), works))

# A print that serves a positive request passes Machine.trial.
law tried:
  for +q: R.Request
  for want: Wants(q)
  for +l: Game.Layout
  for +n: Nat
  for works: Runs.runs(q, l, n)
  Yes(M.trial(l))

def tried(q, want, l, n, works):
  tried_if(M.trial(l), q, want, l, n, {==}, works)

# Rivals of the 4x2 print
# -----------------------

def sized(+n: Nat, +k: Nat, +l: Game.Layout, +le: Yes(Nat.is_le(n, k)),
    sz: Yes(Nat.is_le(8n, Nat.mul(P.w(l), P.h(l)))) & Yes(Nat.is_le(66n, P.items(l)))) ->
    Laws.no_worse(Nat.mul(n, 8n), Nat.mul(n, 66n), Nat.mul(k, Nat.mul(P.w(l), P.h(l))), Nat.mul(k, P.items(l))):
  (area, cost) = sz
  lex(Nat.mul(n, 8n), Nat.mul(n, 66n), Nat.mul(k, Nat.mul(P.w(l), P.h(l))), Nat.mul(k, P.items(l)),
    A.mul_le_mul(n, k, 8n, Nat.mul(P.w(l), P.h(l)), le, area),
    A.mul_le_mul(n, k, 66n, P.items(l), le, cost))

def rival_trial(b: Bool, one_oven: OneOven(), bound: TrialBound(), +q: R.Request, want: Wants(q), +n: Nat,
    least: @m:Nat -> Enough(q, m) -> Yes(Nat.is_le(n, m)), +k: Nat, +l: Game.Layout,
    +e: {M.trial(l) == b : Bool}, works: Runs.runs(q, l, k)) ->
    Laws.no_worse(Nat.mul(n, 8n), Nat.mul(n, 66n), Nat.mul(k, Nat.mul(P.w(l), P.h(l))), Nat.mul(k, P.items(l))):
  match b:
    case True{}:
      sized(n, k, l, least(k, one_oven(q, want, l, k, works)), bound(l, e))
    case False{}:
      Empty.absurd(Laws.no_worse(Nat.mul(n, 8n), Nat.mul(n, 66n), Nat.mul(k, Nat.mul(P.w(l), P.h(l))), Nat.mul(k, P.items(l))),
        starve(q, want, l, k, Same.rejected(q, l, k, e), works))

def rival_print(one_oven: OneOven(), bound: TrialBound(), +q: R.Request, want: Wants(q), +n: Nat,
    least: @m:Nat -> Enough(q, m) -> Yes(Nat.is_le(n, m)), +k: Nat, m: Msch.Print(),
    works: Lift.holds(Game.Layout, z => Runs.runs(q, z, k), Msch.laid(m))) ->
    Laws.no_worse(Nat.mul(n, 8n), Nat.mul(n, 66n), Nat.mul(k, Nat.mul(Msch.wide(Msch.laid(m)), Msch.tall(Msch.laid(m)))),
      Nat.mul(k, Msch.dear(Msch.laid(m)))):
  match m:
    case None{}:
      Empty.absurd(Laws.no_worse(Nat.mul(n, 8n), Nat.mul(n, 66n), Nat.mul(k, Nat.mul(0n, 0n)), Nat.mul(k, 0n)), works)
    case Some{+l}:
      rival_trial(M.trial(O.built(l)), one_oven, bound, q, want, n, least, k, O.built(l), {==}, works)

# Rivals of the conveyor
# ----------------------

def price_pos(t: Game.Tile) -> Yes(Nat.is_le(1n, P.price(t))):
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}
        case Game.Node{}:
          {==}

# A print with a block costs at least 1.
law cost_pos:
  for ts: +List<Game.Tile>
  for f: Yes(P.filled(ts))
  Yes(Nat.is_le(1n, P.cost_sum(ts)))

def cost_pos(ts, f):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(f))
    case +t <> +us:
      A.le_trans(1n, P.price(t), Nat.add(P.price(t), P.cost_sum(us)), price_pos(t),
        A.le_add_r(P.price(t), P.cost_sum(us)))

def rival_built(+k: Nat, +pk: Yes(Nat.is_lt(0n, k)), +l: Game.Layout, f: Yes(P.filled(P.tiles(l))),
    full: Yes(Nat.is_lt(0n, Nat.mul(P.w(l), P.h(l))))) ->
    Laws.no_worse(1n, 1n, Nat.mul(k, Nat.mul(P.w(l), P.h(l))), Nat.mul(k, P.items(l))):
  lex(1n, 1n, Nat.mul(k, Nat.mul(P.w(l), P.h(l))), Nat.mul(k, P.items(l)),
    A.succ_le_of_lt(0n, Nat.mul(k, Nat.mul(P.w(l), P.h(l))), A.mul_pos(k, Nat.mul(P.w(l), P.h(l)), pk, full)),
    A.mul_le_mul(1n, k, 1n, P.items(l), A.succ_le_of_lt(0n, k, pk), cost_pos(P.tiles(l), f)))

def rival_belt(+k: Nat, +pk: Yes(Nat.is_lt(0n, k)), m: Msch.Print(),
    some: Lift.holds(Game.Layout, z => Yes(Msch.some_block(z)), m),
    full: Yes(Nat.is_lt(0n, Nat.mul(Msch.wide(Msch.laid(m)), Msch.tall(Msch.laid(m)))))) ->
    Laws.no_worse(1n, 1n, Nat.mul(k, Nat.mul(Msch.wide(Msch.laid(m)), Msch.tall(Msch.laid(m)))),
      Nat.mul(k, Msch.dear(Msch.laid(m)))):
  match m:
    case None{}:
      Empty.absurd(Laws.no_worse(1n, 1n, Nat.mul(k, Nat.mul(0n, 0n)), Nat.mul(k, 0n)), some)
    case Some{+l}:
      rival_built(k, pk, O.built(l), O.built_filled(l, some), full)

def rival_file(+k: Nat, +pk: Yes(Nat.is_lt(0n, k)), +y: +List<U32>,
    ok: Lift.placed(Game.Layout, Msch.decode, z => Msch.some_block(z), y) & Yes(Nat.is_lt(0n, Nat.mul(W(y), H(y))))) ->
    Laws.no_worse(1n, 1n, Nat.mul(k, Nat.mul(W(y), H(y))), Nat.mul(k, C(y))):
  (some, full) = ok
  rival_belt(k, pk, Msch.decode(y), some, full)

# Building the answer
# -------------------

def see_some(-x: +List<U32>, -l: Game.Layout, +see: {Msch.seen(x) == Some{l} : Msch.Print()}) ->
    {Some{l} == Msch.seen(x) : Msch.Print()}:
  Equal.sym(Msch.Print(), Msch.seen(x), Some{l}, see)

def placed_at(-x: +List<U32>, -l: Game.Layout, dec: {Msch.decode(x) == Some{l} : Msch.Print()},
    ok: Yes(Msch.some_block(l))) -> Lift.placed(Game.Layout, Msch.decode, z => Msch.some_block(z), x):
  %Equal.sym(Msch.Print(), Msch.decode(x), Some{l}, dec) : Lift.holds(Game.Layout, z => Yes(Msch.some_block(z)), _)
  ok

def full_at(-x: +List<U32>, -l: Game.Layout, +see: {Msch.seen(x) == Some{l} : Msch.Print()},
    full: Yes(Nat.is_lt(0n, Nat.mul(P.w(l), P.h(l))))) -> Yes(Nat.is_lt(0n, Nat.mul(W(x), H(x)))):
  %see_some(x, l, see) :
    Yes(Nat.is_lt(0n, Nat.mul(Lift.measure(Game.Layout, P.w, 0n, _), Lift.measure(Game.Layout, P.h, 0n, _))))
  full

def serves_at(-q: R.Request, -x: +List<U32>, -l: Game.Layout, -n: Nat,
    +see: {Msch.seen(x) == Some{l} : Msch.Print()}, works: Runs.runs(q, l, n)) ->
    Lift.serves(Game.Layout, R.Request, Msch.seen, runs, q, x, n):
  %see_some(x, l, see) : Lift.holds(Game.Layout, z => Runs.runs(q, z, n), _)
  works

def measured(-x: +List<U32>, -l: Game.Layout, +see: {Msch.seen(x) == Some{l} : Msch.Print()}, -n: Nat,
    -b: Nat, -d: Nat, h: Laws.no_worse(Nat.mul(n, Nat.mul(P.w(l), P.h(l))), Nat.mul(n, P.items(l)), b, d)) ->
    Laws.no_worse(Nat.mul(n, Nat.mul(W(x), H(x))), Nat.mul(n, C(x)), b, d):
  %see_some(x, l, see) :
    Laws.no_worse(Nat.mul(n, Nat.mul(Lift.measure(Game.Layout, P.w, 0n, _), Lift.measure(Game.Layout, P.h, 0n, _))),
      Nat.mul(n, Lift.measure(Game.Layout, P.items, 0n, _)), b, d)
  h

# n copies of the print l, given that they serve q and that no rival beats them.
def answer(+q: R.Request, +l: Game.Layout, +n: Nat, pos: Yes(Nat.is_lt(0n, n)), +fit: Yes(Msch.fits(l)),
    some: Yes(Msch.some_block(l)), +full: Yes(Nat.is_lt(0n, Nat.mul(P.w(l), P.h(l)))), works: Runs.runs(q, l, n),
    best: @y:+List<U32> -> @k:Nat -> Yes(Nat.is_lt(0n, k)) ->
      (Lift.placed(Game.Layout, Msch.decode, z => Msch.some_block(z), y) & Yes(Nat.is_lt(0n, Nat.mul(W(y), H(y))))) ->
      Lift.serves(Game.Layout, R.Request, Msch.seen, runs, q, y, k) ->
      Laws.no_worse(Nat.mul(n, Nat.mul(P.w(l), P.h(l))), Nat.mul(n, P.items(l)), Nat.mul(k, Nat.mul(W(y), H(y))),
        Nat.mul(k, C(y)))) -> Answer(q):
  +x = Msch.encode(l)
  +see = Msch.seen_round(l, fit)
  (x, n, pos,
    (placed_at(x, l, Msch.round(l, P.and_l(S.in_range(l), P.separate(P.tiles(l)), fit)), some), full_at(x, l, see, full)),
    serves_at(q, x, l, n, see, works), full_at(x, l, see, full),
    +y => +k => pk => ok => w =>
      measured(x, l, see, n, Nat.mul(k, Nat.mul(W(y), H(y))), Nat.mul(k, C(y)), best(y, k, pk, ok, w)))

# 0 silicon: one conveyor.
def zero(+p: Nat, +c: R.Rate, +s: R.Rate) -> Answer(R.Request{R.Rate{0n, p}, c, s}):
  answer(R.Request{R.Rate{0n, p}, c, s}, belt(), 1n, {==}, {==}, {==}, {==},
    Same.frugal(R.Request{R.Rate{0n, p}, c, s}, belt(), 1n, (0n, t => Unit{})),
    +y => +k => pk => ok => w => rival_file(k, pk, y, ok))

# Enough coal and sand: the least count of 4x2 prints.
def enough(one_oven: OneOven(), seed: Seed(), bound: TrialBound(), +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate,
    fits: Supply.Fits(ask(a, p, c, s))) -> Answer(ask(a, p, c, s)):
  +n = copies(ask(a, p, c, s))
  answer(ask(a, p, c, s), oven(), n, ceil_pos(Nat.mul(1n+a, 40n), tick(p), {==}), {==}, {==}, {==}, seed(ask(a, p, c, s), {==}, fits, n, least(a, p, c, s)),
    +y => +k => pk => ok => w =>
      rival_print(one_oven, bound, ask(a, p, c, s), {==}, n, +m => e => least_of(a, p, c, s, m, e), k, Msch.decode(y), w))

def refute_at(-q: R.Request, +k: Nat, no: Supply.Refuted(q), m: Msch.Print(),
    s: Lift.holds(Game.Layout, z => Runs.runs(q, z, k), m)) -> Empty:
  match m:
    case None{}:
      s
    case Some{+l}:
      no(l, k, s)

def unserved(-q: R.Request, no: Supply.Refuted(q)) -> Unserved(q):
  +y => +k => s => refute_at(q, k, no, Msch.seen(y), s)

def positive(one_oven: OneOven(), seed: Seed(), bound: TrialBound(), +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate,
    o: Supply.Fits(ask(a, p, c, s)) | Supply.Refuted(ask(a, p, c, s))) ->
    Answer(ask(a, p, c, s)) | Unserved(ask(a, p, c, s)):
  match o:
    case Inl{fits}:
      Inl{enough(one_oven, seed, bound, a, p, c, s, fits)}
    case Inr{no}:
      Inr{unserved(ask(a, p, c, s), no)}

# The theorem
# -----------

# For every request: the best file and copy count among all Mindustry files
# (smallest total area, then cost), or a proof that nothing serves it.
law best:
  for one_oven: OneOven()
  for seed: Seed()
  for bound: TrialBound()
  for +q: R.Request
  Answer(q) | Unserved(q)

def best(one_oven, seed, bound, q):
  match q:
    case R.Request{R.Rate{0n, +p}, +c, +s}:
      Inl{zero(p, c, s)}
    case R.Request{R.Rate{1n+a, +p}, +c, +s}:
      positive(one_oven, seed, bound, a, p, c, s, Supply.possible(ask(a, p, c, s)))
