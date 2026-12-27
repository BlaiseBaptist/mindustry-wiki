import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as Place
import ./Rate.bend as Rate
import ./Runs.bend as Runs
import ./Service.bend as V
import ./Best.bend as Best

# Laws that let the search skip a layout without simulating it. All are about
# Runs.runs, which uses Nominal timing (40 ticks per craft).

def Le(a: Nat, b: Nat) -> Data:
  {Nat.is_le(a, b) == True{} : Bool}

# ---- Small facts ----

def lt_self(+s: Nat, x: Le(1n+s, s)) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(s, s), True{},
    Equal.sym(Bool, Nat.is_lt(s, s), False{}, A.lt_irrefl(s)),
    Equal.trans(Bool, Nat.is_lt(s, s), Nat.is_le(1n+s, s), True{}, A.lt_succ_le(s, s), x)))

# 1 + a + b <= a is impossible.
def past(+a: Nat, +b: Nat, x: Le(1n+Nat.add(a, b), a)) -> Empty:
  lt_self(Nat.add(a, b), A.le_trans(1n+Nat.add(a, b), a, Nat.add(a, b), x, A.le_add_r(a, b)))

def or_left(-a: Bool, -b: Bool, e: M.Yes(a)) -> M.Yes(a || b):
  %Equal.sym(Bool, a, True{}, e) : M.Yes(_ || b)
  {==}

def or_right(a: Bool, -b: Bool, e: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      e

# ---- The silicon one print delivers ----

# Silicon delivered by the job's print in its first t ticks.
def made(+j: M.Job, t: Nat) -> Nat:
  C.made(~M.Live, ~M.step, ~M.silicon, t, M.init(j))

# The request's silicon rate is above zero.
def positive(q: Rate.Request) -> Bool:
  match q:
    case Rate.Request{w, c, s}:
      Nat.is_lt(0n, Rate.num(w))

# ---- Law 2: a print that runs passes the trial ----

def faulted(+q: Rate.Request, +l: Game.Layout, +n: Nat, e: {M.trial(l) == False{} : Bool}) ->
    {M.faulty(M.init(Runs.job(q, l, n))) == True{} : Bool}:
  %Equal.sym(Bool, M.trial(l), False{}, e) : {Bool.not(_) == True{} : Bool}
  {==}

# (1 + N)(1 + c) items can't fit in c once nothing is made.
def stalled(+N: Nat, +F: Nat, -m: Nat, +c: Nat, z: {m == 0n : Nat},
  h: I.covers(Nat.mul(1n+N, 1n+c), Nat.add(Nat.mul(F, m), c))) -> Empty:
  past(c, Nat.mul(N, 1n+c), A.le_of_covers(Nat.mul(1n+N, 1n+c), c,
    (%A.mul_zero(F) :
      I.covers(Nat.mul(1n+N, 1n+c), Nat.add(_, c))
     %z : I.covers(Nat.mul(1n+N, 1n+c), Nat.add(Nat.mul(F, _), c))
     h)))

def gate(b: Bool, +q: Rate.Request, +l: Game.Layout, +n: Nat, +N: Nat, +F: Nat, +c: Nat,
  e: {M.trial(l) == b : Bool},
  h: I.covers(Nat.mul(1n+N, 1n+c), Nat.add(Nat.mul(F, made(Runs.job(q, l, n), 1n+c)), c))) ->
    {M.trial(l) == True{} : Bool}:
  match b:
    case True{}:
      e
    case False{}:
      Empty.absurd({M.trial(l) == True{} : Bool}, stalled(N, F, made(Runs.job(q, l, n), 1n+c), c,
        M.faulted_makes_none(1n+c, M.init(Runs.job(q, l, n)), faulted(q, l, n, e)), h))

def trial_sus(+N1: Nat, +p: Nat, +c: Rate.Rate, +s: Rate.Rate, +l: Game.Layout, +n: Nat,
  sus: C.sustained(~M.Live, ~M.step, ~M.silicon, 1n+N1,
    Nat.mul(Rate.den(Rate.per_tick(Rate.Rate{1n+N1, p})), n),
    M.init(Runs.job(Rate.Request{Rate.Rate{1n+N1, p}, c, s}, l, n)))) -> {M.trial(l) == True{} : Bool}:
  (+k, all) = sus
  gate(M.trial(l), Rate.Request{Rate.Rate{1n+N1, p}, c, s}, l, n, N1,
    Nat.mul(Rate.den(Rate.per_tick(Rate.Rate{1n+N1, p})), n), k, {==}, all(1n+k))

def trial_rate(+w: Rate.Rate, +c: Rate.Rate, +s: Rate.Rate, +l: Game.Layout, +n: Nat,
  pos: {positive(Rate.Request{w, c, s}) == True{} : Bool},
  d: V.delivers(~M.Live, ~M.step, ~M.silicon, Rate.per_tick(w),
    M.init(Runs.job(Rate.Request{w, c, s}, l, n)), n)) -> {M.trial(l) == True{} : Bool}:
  match w:
    case Rate.Rate{N, +p}:
      match N:
        case 0n:
          Empty.absurd({M.trial(l) == True{} : Bool}, A.false_true(pos))
        case 1n++N1:
          trial_sus(N1, p, c, s, l, n, V.one_delivers(~M.Live, ~M.step, ~M.silicon,
            Rate.per_tick(Rate.Rate{1n+N1, p}),
            M.init(Runs.job(Rate.Request{Rate.Rate{1n+N1, p}, c, s}, l, n)), n, d))

# With a positive wanted rate, a print that meets the request passes the
# trial: a layout the trial rejects starts faulted and delivers nothing.
law runs_trial:
  for +q: Rate.Request
  for +l: Game.Layout
  for +n: Nat
  for pos: {positive(q) == True{} : Bool}
  for ok: Runs.runs(q, l, n)
  {M.trial(l) == True{} : Bool}

def runs_trial(q, l, n, pos, ok):
  match q:
    case Rate.Request{+w, +c, +s}:
      (d, rest) = ok
      trial_rate(w, c, s, l, n, pos, d)

# ---- Law 3: what the trial asks of the tile list ----

# The one place that names trial's first conjunct (Place.valid today). Nothing
# else here depends on it: if it becomes Place.placeable, change this line.
def trial_tiles(+l: Game.Layout, e: M.Yes(M.trial(l))) -> M.Yes(M.trial.tiles(Place.tiles(l))):
  M.right(Place.placeable(l), M.trial.tiles(Place.tiles(l)), e)

# Exactly one power node.
law one_node:
  for +tiles: +List<Game.Tile>
  for e: M.Yes(M.trial.tiles(tiles))
  {M.count_nodes(tiles) == 1n : Nat}

def one_node(tiles, e):
  A.eq_of_is_eq(M.count_nodes(tiles), 1n, M.left(Nat.is_eq(M.count_nodes(tiles), 1n),
    Nat.is_lt(0n, M.count_smelters(tiles)) && M.ports(tiles, M.box_of(tiles)), e))

# At least one smelter.
law some_smelter:
  for +tiles: +List<Game.Tile>
  for e: M.Yes(M.trial.tiles(tiles))
  {Nat.is_lt(0n, M.count_smelters(tiles)) == True{} : Bool}

def some_smelter(tiles, e):
  M.left(Nat.is_lt(0n, M.count_smelters(tiles)), M.ports(tiles, M.box_of(tiles)),
    M.right(Nat.is_eq(M.count_nodes(tiles), 1n),
      Nat.is_lt(0n, M.count_smelters(tiles)) && M.ports(tiles, M.box_of(tiles)), e))

def is_belt(b: Game.Block) -> Bool:
  match b:
    case Game.Conveyor{}:
      True{}
    case Game.Titanium{}:
      True{}
    case o:
      False{}

# Some tile of the list is a conveyor or titanium conveyor at x, y facing east.
# Adding tiles never makes it false.
def belt_east(tiles: +List<Game.Tile>, +x: Nat, +y: Nat) -> Bool:
  match tiles:
    case Nil{}:
      False{}
    case Con{Game.Tile{b, tx, ty, rot, links}, rest}:
      (is_belt(b) && (M.is_east(rot) && (Nat.is_eq(tx, x) && Nat.is_eq(ty, y)))) ||
        belt_east(rest, x, y)

# The coal port (left, bottom), the sand port above it and the exit (right,
# bottom), in the box of the whole list; the exit is east of the inputs.
def port_belts(+tiles: +List<Game.Tile>, b: M.Box) -> Bool:
  match b:
    case M.Box{+left, +bottom, +right}:
      Nat.is_lt(left, right) && (belt_east(tiles, left, bottom) &&
        (belt_east(tiles, left, 1n+bottom) && belt_east(tiles, right, bottom)))

def inside_one(+x: Nat, +tx: Nat, +e: M.Yes(M.inside(1n+x, 1n+tx, 1n))) -> M.Yes(Nat.is_eq(tx, x)):
  A.is_eq_of_eq(tx, x, A.le_antisym(tx, x, M.left(Nat.is_le(tx, x), Nat.is_lt(x, Nat.add(tx, 1n)), e),
    (%A.add_comm(tx, 1n) : M.Yes(Nat.is_le(1n+x, _))
     %A.lt_succ_le(x, Nat.add(tx, 1n)) : M.Yes(_)
     M.right(Nat.is_le(tx, x), Nat.is_lt(x, Nat.add(tx, 1n)), e))))

def spot_east(+k: Nat, b: Game.Block, +x: Nat, +y: Nat, rot: Game.Rot,
  e: M.Yes(Maybe.is_some(&2, Nat, M.port_of(Some{M.Spot{k, b, x, y, rot}})))) ->
    M.Yes(is_belt(b) && M.is_east(rot)):
  match b:
    case Game.Smelter{}:
      Empty.absurd(M.Yes(False{}), A.false_true(e))
    case Game.Conveyor{}:
      match rot:
        case Game.East{}:
          {==}
        case Game.North{}:
          Empty.absurd(M.Yes(False{}), A.false_true(e))
        case Game.West{}:
          Empty.absurd(M.Yes(False{}), A.false_true(e))
        case Game.South{}:
          Empty.absurd(M.Yes(False{}), A.false_true(e))
    case Game.Titanium{}:
      match rot:
        case Game.East{}:
          {==}
        case Game.North{}:
          Empty.absurd(M.Yes(False{}), A.false_true(e))
        case Game.West{}:
          Empty.absurd(M.Yes(False{}), A.false_true(e))
        case Game.South{}:
          Empty.absurd(M.Yes(False{}), A.false_true(e))
    case Game.Node{}:
      Empty.absurd(M.Yes(False{}), A.false_true(e))

# A belt is one tile, so covering x, y means standing there.
def spot_here(b: Game.Block, +tx: Nat, +ty: Nat, rot: Game.Rot, +x: Nat, +y: Nat,
  +be: M.Yes(is_belt(b) && M.is_east(rot)),
  +hit: M.Yes(M.inside(1n+x, 1n+tx, Game.size(b)) && M.inside(1n+y, 1n+ty, Game.size(b)))) ->
    M.Yes(is_belt(b) && (M.is_east(rot) && (Nat.is_eq(tx, x) && Nat.is_eq(ty, y)))):
  match b:
    case Game.Conveyor{}:
      M.joined(True{}, M.is_east(rot) && (Nat.is_eq(tx, x) && Nat.is_eq(ty, y)), {==},
        M.joined(M.is_east(rot), Nat.is_eq(tx, x) && Nat.is_eq(ty, y), be,
          M.joined(Nat.is_eq(tx, x), Nat.is_eq(ty, y),
            inside_one(x, tx, M.left(M.inside(1n+x, 1n+tx, 1n), M.inside(1n+y, 1n+ty, 1n), hit)),
            inside_one(y, ty, M.right(M.inside(1n+x, 1n+tx, 1n), M.inside(1n+y, 1n+ty, 1n), hit)))))
    case Game.Titanium{}:
      M.joined(True{}, M.is_east(rot) && (Nat.is_eq(tx, x) && Nat.is_eq(ty, y)), {==},
        M.joined(M.is_east(rot), Nat.is_eq(tx, x) && Nat.is_eq(ty, y), be,
          M.joined(Nat.is_eq(tx, x), Nat.is_eq(ty, y),
            inside_one(x, tx, M.left(M.inside(1n+x, 1n+tx, 1n), M.inside(1n+y, 1n+ty, 1n), hit)),
            inside_one(y, ty, M.right(M.inside(1n+x, 1n+tx, 1n), M.inside(1n+y, 1n+ty, 1n), hit)))))
    case Game.Smelter{}:
      Empty.absurd(M.Yes(False{}), A.false_true(be))
    case Game.Node{}:
      Empty.absurd(M.Yes(False{}), A.false_true(be))

def found_east(hit: Bool, +k: Nat, +b: Game.Block, +tx: Nat, +ty: Nat, +rot: Game.Rot,
  +rest: +List<Game.Tile>, +x: Nat, +y: Nat,
  same: {M.inside(1n+x, 1n+tx, Game.size(b)) && M.inside(1n+y, 1n+ty, Game.size(b)) == hit : Bool},
  e: M.Yes(Maybe.is_some(&2, Nat, M.port_of(M.find.if(hit, M.Spot{k, b, 1n+tx, 1n+ty, rot},
    u => M.find(rest, 1n+k, 1n+x, 1n+y))))),
  more: M.Yes(Maybe.is_some(&2, Nat, M.port_of(M.find(rest, 1n+k, 1n+x, 1n+y)))) ->
    M.Yes(belt_east(rest, x, y))) ->
    M.Yes((is_belt(b) && (M.is_east(rot) && (Nat.is_eq(tx, x) && Nat.is_eq(ty, y)))) ||
      belt_east(rest, x, y)):
  match hit:
    case True{}:
      or_left(is_belt(b) && (M.is_east(rot) && (Nat.is_eq(tx, x) && Nat.is_eq(ty, y))),
        belt_east(rest, x, y), spot_here(b, tx, ty, rot, x, y, spot_east(k, b, 1n+tx, 1n+ty, rot, e), same))
    case False{}:
      or_right(is_belt(b) && (M.is_east(rot) && (Nat.is_eq(tx, x) && Nat.is_eq(ty, y))),
        belt_east(rest, x, y), more(e))

def find_east(tiles: +List<Game.Tile>, +k: Nat, +x: Nat, +y: Nat,
  e: M.Yes(Maybe.is_some(&2, Nat, M.port_of(M.find(tiles, k, 1n+x, 1n+y))))) ->
    M.Yes(belt_east(tiles, x, y)):
  match tiles:
    case Nil{}:
      e
    case Con{Game.Tile{+b, +tx, +ty, +rot, links}, +rest}:
      found_east(M.inside(1n+x, 1n+tx, Game.size(b)) && M.inside(1n+y, 1n+ty, Game.size(b)),
        k, b, tx, ty, rot, rest, x, y, {==}, e,
        f => find_east(rest, 1n+k, x, y, f))

def ports_east(+tiles: +List<Game.Tile>, b: M.Box, +e: M.Yes(M.ports(tiles, b))) ->
    M.Yes(port_belts(tiles, b)):
  match b:
    case M.Box{+left, +bottom, +right}:
      +lt = Nat.is_lt(left, right)
      +p1 = M.is_port(tiles, left, bottom)
      +p2 = M.is_port(tiles, left, 1n+bottom)
      +p3 = M.is_port(tiles, right, bottom)
      +rest = M.right(lt, p1 && (p2 && p3), e)
      +rest2 = M.right(p1, p2 && p3, rest)
      M.joined(lt, belt_east(tiles, left, bottom) &&
          (belt_east(tiles, left, 1n+bottom) && belt_east(tiles, right, bottom)),
        M.left(lt, p1 && (p2 && p3), e),
        M.joined(belt_east(tiles, left, bottom),
          belt_east(tiles, left, 1n+bottom) && belt_east(tiles, right, bottom),
          find_east(tiles, 0n, left, bottom, M.left(p1, p2 && p3, rest)),
          M.joined(belt_east(tiles, left, 1n+bottom), belt_east(tiles, right, bottom),
            find_east(tiles, 0n, left, 1n+bottom, M.left(p2, p3, rest2)),
            find_east(tiles, 0n, right, bottom, M.right(p2, p3, rest2)))))

# East-facing belts at both input ports and at the exit.
law port_belts_east:
  for +tiles: +List<Game.Tile>
  for e: M.Yes(M.trial.tiles(tiles))
  M.Yes(port_belts(tiles, M.box_of(tiles)))

def port_belts_east(tiles, e):
  ports_east(tiles, M.box_of(tiles), M.right(Nat.is_lt(0n, M.count_smelters(tiles)),
    M.ports(tiles, M.box_of(tiles)), M.right(Nat.is_eq(M.count_nodes(tiles), 1n),
      Nat.is_lt(0n, M.count_smelters(tiles)) && M.ports(tiles, M.box_of(tiles)), e)))

# ---- Law 1: the production bound ----
#
# A potential: 40 for each silicon in the machine (on a belt or in a smelter's
# buffer), plus each smelter's craft progress in ticks. Updating a smelter
# raises it by at most 1 (a craft turns 39 progress into 40 silicon), moving
# an item never raises it, and silicon leaving at the exit lowers it by 40.
# A smelter is updated at most once a tick, so 40 * delivered <= k * ticks.

def wt(i: M.Item) -> Nat:
  match i:
    case M.Coal{}:
      0n
    case M.Sand{}:
      0n
    case M.Silicon{}:
      40n

def loadv(l: M.Load) -> Nat:
  match l:
    case M.Empty{}:
      0n
    case M.One{a, p}:
      wt(a)
    case M.Two{a, p, b, q}:
      Nat.add(wt(a), wt(b))
    case M.Three{a, p, b, q, c, r}:
      Nat.add(wt(a), Nat.add(wt(b), wt(c)))

def sv(made: Nat, progress: U32) -> Nat:
  Nat.add(Nat.mul(made, 40n), U32.to_nat(progress))

def cellv(c: M.Cell) -> Nat:
  match c:
    case M.Belt{load, low, nap}:
      loadv(load)
    case M.Smelt{coal, sand, made, progress, turn}:
      sv(made, progress)
    case M.Still{}:
      0n

# All cells but the one at index e, if any.
def pot(cells: +List<M.Cell>, e: Maybe<&2, Nat>) -> Nat:
  match cells e:
    case Nil{} _:
      0n
    case Con{c, t} None{}:
      Nat.add(cellv(c), pot(t, None{}))
    case Con{c, t} Some{0n}:
      pot(t, None{})
    case Con{c, t} Some{1n+p}:
      Nat.add(cellv(c), pot(t, Some{p}))

def phi(cells: +List<M.Cell>) -> Nat:
  pot(cells, None{})

type Sort is Data:
  KBelt{}
  KSmelt{}
  KStill{}

def kind(c: M.Cell) -> Sort:
  match c:
    case M.Belt{load, low, nap}:
      KBelt{}
    case M.Smelt{coal, sand, made, progress, turn}:
      KSmelt{}
    case M.Still{}:
      KStill{}

def ckinds(cells: +List<M.Cell>) -> +List<Sort>:
  match cells:
    case Nil{}:
      Nil{}
    case Con{c, t}:
      kind(c) <> ckinds(t)

def pkind(p: M.Part) -> Sort:
  match p:
    case M.Track{speed, exit, aligned}:
      KBelt{}
    case M.Oven{on, gain, full, outs}:
      KSmelt{}
    case M.Fixed{}:
      KStill{}

def pkinds(ps: +List<M.Part>) -> +List<Sort>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, t}:
      pkind(p) <> pkinds(t)

# 1 for a smelter.
def bump(p: Maybe<&2, M.Part>) -> Nat:
  match p:
    case None{}:
      0n
    case Some{x}:
      match x:
        case M.Track{speed, exit, aligned}:
          0n
        case M.Oven{on, gain, full, outs}:
          1n
        case M.Fixed{}:
          0n

def ovens(ps: +List<M.Part>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{p, t}:
      Nat.add(bump(Some{p}), ovens(t))

# Smelters among the entries of an update order.
def ovens_at(+P: +List<M.Part>, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, t}:
      Nat.add(bump(List.get(&2, M.Part, P, x)), ovens_at(P, t))

# Craft progress is a whole number of ticks below 40.
def small.go(n: Nat, +p: U32) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n++m:
      U32.is_eq(p, U32.from_nat(m)) || small.go(m, p)

def small(+p: U32) -> Bool:
  small.go(40n, p)

def smallc(c: M.Cell) -> Bool:
  match c:
    case M.Belt{load, low, nap}:
      True{}
    case M.Smelt{coal, sand, made, +progress, turn}:
      small(progress)
    case M.Still{}:
      True{}

def allsmall(cells: +List<M.Cell>) -> Bool:
  match cells:
    case Nil{}:
      True{}
    case Con{c, t}:
      smallc(c) && allsmall(t)

# Every smelter part takes 40 steps of 1 per craft: Nominal timing.
def nomp(p: M.Part) -> Bool:
  match p:
    case M.Track{speed, exit, aligned}:
      True{}
    case M.Oven{on, gain, full, outs}:
      U32.is_eq(gain, 1) && U32.is_eq(full, 40)
    case M.Fixed{}:
      True{}

def nomm(p: Maybe<&2, M.Part>) -> Bool:
  match p:
    case None{}:
      True{}
    case Some{x}:
      nomp(x)

def nominal(ps: +List<M.Part>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, t}:
      nomp(p) && nominal(t)

# What one update of a smelter at progress p can lead to.
def good.if(b: Bool, +p: U32, +q: U32) -> Bool:
  match b:
    case True{}:
      small(M.within(q)) && Nat.is_le(U32.to_nat(M.within(q)), 1n+U32.to_nat(p))
    case False{}:
      small(M.within((q - 40 : U32))) &&
        Nat.is_le(Nat.add(40n, U32.to_nat(M.within((q - 40 : U32)))), 1n+U32.to_nat(p))

def good(+p: U32) -> Bool:
  +q = M.rounded((p + 1 : U32))
  good.if(U32.is_lt(q, 40), p, q)

def table(n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      good(U32.from_nat(m)) && table(m)

# Checked by evaluation: all 40 progress values.
def table_ok() -> M.Yes(table(40n)):
  {==}

def good_at(b: Bool, +m: Nat, +p: U32, eb: {U32.is_eq(p, U32.from_nat(m)) == b : Bool},
  s: M.Yes(b || small.go(m, p)), +t: M.Yes(good(U32.from_nat(m)) && table(m)),
  more: M.Yes(small.go(m, p)) -> M.Yes(table(m)) -> M.Yes(good(p))) -> M.Yes(good(p)):
  match b:
    case True{}:
      %Equal.sym(U32, p, U32.from_nat(m), M.u32_sound(p, U32.from_nat(m), eb)) : M.Yes(good(_))
      M.left(good(U32.from_nat(m)), table(m), t)
    case False{}:
      more(s, M.right(good(U32.from_nat(m)), table(m), t))

def good_go(n: Nat, +p: U32, s: M.Yes(small.go(n, p)), t: M.Yes(table(n))) -> M.Yes(good(p)):
  match n:
    case 0n:
      Empty.absurd(M.Yes(good(p)), A.false_true(s))
    case 1n++m:
      good_at(U32.is_eq(p, U32.from_nat(m)), m, p, {==}, s, t, s2 => t2 => good_go(m, p, s2, t2))

def good_of(+p: U32, s: M.Yes(small(p))) -> M.Yes(good(p)):
  good_go(40n, p, s, table_ok())

# ---- Arithmetic glue ----

def le_eq(+a: Nat, -b: Nat, e: {a == b : Nat}) -> Le(a, b):
  A.le_of_eq(a, b, e)

# c + a <= d + (c + b) from a <= d + b.
def lift(+c: Nat, +a: Nat, +b: Nat, +d: Nat, x: Le(a, Nat.add(d, b))) ->
    Le(Nat.add(c, a), Nat.add(d, Nat.add(c, b))):
  %A.add_left_comm(c, d, b) : Le(Nat.add(c, a), _)
  A.add_le_add_l(c, a, Nat.add(d, b), x)

# a + p <= d + (b + p) from a <= d + b.
def lead(+a: Nat, +b: Nat, +p: Nat, +d: Nat, x: Le(a, Nat.add(d, b))) ->
    Le(Nat.add(a, p), Nat.add(d, Nat.add(b, p))):
  %A.add_assoc(d, b, p) : Le(Nat.add(a, p), _)
  A.add_le_add_r(a, Nat.add(d, b), p, x)

# x <= (d + base) + w from x <= base + v and v <= d + w.
def shift(+x: Nat, +base: Nat, +v: Nat, +d: Nat, +w: Nat, a: Le(x, Nat.add(base, v)),
  b: Le(v, Nat.add(d, w))) -> Le(x, Nat.add(Nat.add(d, base), w)):
  A.le_trans(x, Nat.add(base, v), Nat.add(Nat.add(d, base), w), a,
    %A.add_comm(base, d) : Le(Nat.add(base, v), Nat.add(_, w))
    %Equal.sym(Nat, Nat.add(Nat.add(base, d), w), Nat.add(base, Nat.add(d, w)), A.add_assoc(base, d, w)) :
      Le(Nat.add(base, v), _)
    A.add_le_add_l(base, v, Nat.add(d, w), b))

# a2 + (b2 + c2) <= d + (a + (b + c)).
def three(+a: Nat, +a2: Nat, +b: Nat, +b2: Nat, +c: Nat, +c2: Nat, +d: Nat, x: Le(a2, Nat.add(d, a)),
  y: Le(b2, b), z: Le(c2, c)) -> Le(Nat.add(a2, Nat.add(b2, c2)), Nat.add(d, Nat.add(a, Nat.add(b, c)))):
  %A.add_assoc(d, a, Nat.add(b, c)) : Le(Nat.add(a2, Nat.add(b2, c2)), _)
  A.add_le_add(a2, Nat.add(d, a), Nat.add(b2, c2), Nat.add(b, c), x, A.add_le_add(b2, b, c2, c, y, z))

# ---- Lists of cells ----

def some_cell(+x: M.Cell, -y: M.Cell, e: {Some{x} == Some{y} : Maybe<&2, M.Cell>}) -> {x == y : M.Cell}:
  M.some_inj(x, y, e)

def some_sort(+x: Sort, -y: Sort, e: {Some{x} == Some{y} : Maybe<&2, Sort>}) -> {x == y : Sort}:
  %e : {x == Maybe.default(&2, Sort, _, x) : Sort}
  {==}

def none_cell(-c: M.Cell, e: {None{} == Some{c} : Maybe<&2, M.Cell>}) -> Empty:
  M.not_none(c, e)

# The cell at i plus all the others is the whole.
def pot_get(cells: +List<M.Cell>, i: Nat, +c: M.Cell,
  g: {List.get(&2, M.Cell, cells, i) == Some{c} : Maybe<&2, M.Cell>}) ->
    Le(Nat.add(cellv(c), pot(cells, Some{i})), phi(cells)):
  match cells i:
    case Nil{} _:
      Empty.absurd(Le(Nat.add(cellv(c), 0n), 0n), none_cell(c, g))
    case Con{+h, +t} 0n:
      %some_cell(h, c, g) : Le(Nat.add(cellv(_), pot(t, None{})), Nat.add(cellv(h), pot(t, None{})))
      A.le_refl(Nat.add(cellv(h), pot(t, None{})))
    case Con{+h, +t} 1n++p:
      %A.add_left_comm(cellv(h), cellv(c), pot(t, Some{p})) :
        Le(_, Nat.add(cellv(h), pot(t, None{})))
      A.add_le_add_l(cellv(h), Nat.add(cellv(c), pot(t, Some{p})), pot(t, None{}), pot_get(t, p, c, g))

# Storing x at i: the whole is at most x plus the others.
def pot_put(cells: +List<M.Cell>, i: Nat, +x: M.Cell) ->
    Le(phi(List.set(&2, M.Cell, cells, i, x)), Nat.add(cellv(x), pot(cells, Some{i}))):
  match cells i:
    case Nil{} _:
      A.zero_le(Nat.add(cellv(x), 0n))
    case Con{h, +t} 0n:
      A.le_refl(Nat.add(cellv(x), pot(t, None{})))
    case Con{+h, +t} 1n++p:
      lift(cellv(h), phi(List.set(&2, M.Cell, t, p, x)), pot(t, Some{p}), cellv(x), pot_put(t, p, x))

def head_le(+x: Nat, +h: Nat, +p: Nat, +d: Nat, hi: Le(x, Nat.add(d, h))) ->
    Le(Nat.add(x, p), Nat.add(d, Nat.add(h, p))):
  lead(x, h, p, d, hi)

def recast(-cj: M.Cell, +h: M.Cell, +x: M.Cell, +d: Nat, eq: {h == cj : M.Cell},
  hi: Le(cellv(x), Nat.add(d, cellv(cj)))) -> Le(cellv(x), Nat.add(d, cellv(h))):
  %Equal.sym(M.Cell, h, cj, eq) : Le(cellv(x), Nat.add(d, cellv(_)))
  hi

# Storing x at j, worth at most d more than what was there, adds at most d to
# the cells other than e.
def pot_set(cells: +List<M.Cell>, j: Nat, e: Maybe<&2, Nat>, +x: M.Cell, +d: Nat, -cj: M.Cell,
  g: {List.get(&2, M.Cell, cells, j) == Some{cj} : Maybe<&2, M.Cell>},
  hi: Le(cellv(x), Nat.add(d, cellv(cj)))) ->
    Le(pot(List.set(&2, M.Cell, cells, j, x), e), Nat.add(d, pot(cells, e))):
  match cells j e:
    case Nil{} _ _:
      A.zero_le(Nat.add(d, pot(Nil{}, e)))
    case Con{+h, +t} 0n None{}:
      head_le(cellv(x), cellv(h), pot(t, None{}), d, recast(cj, h, x, d, some_cell(h, cj, g), hi))
    case Con{+h, +t} 0n Some{0n}:
      A.le_add_l(d, pot(t, None{}))
    case Con{+h, +t} 0n Some{1n++p}:
      head_le(cellv(x), cellv(h), pot(t, Some{p}), d, recast(cj, h, x, d, some_cell(h, cj, g), hi))
    case Con{+h, +t} 1n++q None{}:
      lift(cellv(h), pot(List.set(&2, M.Cell, t, q, x), None{}), pot(t, None{}), d,
        pot_set(t, q, None{}, x, d, cj, g, hi))
    case Con{+h, +t} 1n++q Some{0n}:
      pot_set(t, q, None{}, x, d, cj, g, hi)
    case Con{+h, +t} 1n++q Some{1n++p}:
      lift(cellv(h), pot(List.set(&2, M.Cell, t, q, x), Some{p}), pot(t, Some{p}), d,
        pot_set(t, q, Some{p}, x, d, cj, g, hi))

# ---- Sorts of cells never change ----

def sorts_get(cells: +List<M.Cell>, i: Nat, -c: M.Cell,
  g: {List.get(&2, M.Cell, cells, i) == Some{c} : Maybe<&2, M.Cell>}) ->
    {List.get(&2, Sort, ckinds(cells), i) == Some{kind(c)} : Maybe<&2, Sort>}:
  match cells i:
    case Nil{} _:
      Empty.absurd({None{} == Some{kind(c)} : Maybe<&2, Sort>}, none_cell(c, g))
    case Con{+h, t} 0n:
      Equal.cong(M.Cell, Maybe<&2, Sort>, y => Some{kind(y)}, h, c, some_cell(h, c, g))
    case Con{h, t} 1n+p:
      sorts_get(t, p, c, g)

def sorts_set(cells: +List<M.Cell>, i: Nat, +x: M.Cell,
  ek: {List.get(&2, Sort, ckinds(cells), i) == Some{kind(x)} : Maybe<&2, Sort>}) ->
    {ckinds(List.set(&2, M.Cell, cells, i, x)) == ckinds(cells) : +List<Sort>}:
  match cells i:
    case Nil{} _:
      {==}
    case Con{+h, +t} 0n:
      Equal.cong(Sort, +List<Sort>, k => k <> ckinds(t), kind(x), kind(h),
        Equal.sym(Sort, kind(h), kind(x), some_sort(kind(h), kind(x), ek)))
    case Con{+h, +t} 1n+p:
      Equal.cong(+List<Sort>, +List<Sort>, ks => kind(h) <> ks, ckinds(List.set(&2, M.Cell, t, p, x)),
        ckinds(t), sorts_set(t, p, x, ek))

# The sort at i, through an equation between sort lists.
def sort_at(+cells: +List<M.Cell>, +ks: +List<Sort>, +i: Nat, +c: M.Cell,
  g: {List.get(&2, M.Cell, cells, i) == Some{c} : Maybe<&2, M.Cell>},
  fk: {ckinds(cells) == ks : +List<Sort>}) -> {List.get(&2, Sort, ks, i) == Some{kind(c)} : Maybe<&2, Sort>}:
  %fk : {List.get(&2, Sort, _, i) == Some{kind(c)} : Maybe<&2, Sort>}
  sorts_get(cells, i, c, g)

def small_get(cells: +List<M.Cell>, i: Nat, -c: M.Cell,
  g: {List.get(&2, M.Cell, cells, i) == Some{c} : Maybe<&2, M.Cell>}, s: M.Yes(allsmall(cells))) ->
    M.Yes(smallc(c)):
  match cells i:
    case Nil{} _:
      Empty.absurd(M.Yes(smallc(c)), none_cell(c, g))
    case Con{+h, +t} 0n:
      %some_cell(h, c, g) : M.Yes(smallc(_))
      M.left(smallc(h), allsmall(t), s)
    case Con{+h, +t} 1n+p:
      small_get(t, p, c, g, M.right(smallc(h), allsmall(t), s))

def small_set(cells: +List<M.Cell>, i: Nat, +x: M.Cell, +s: M.Yes(allsmall(cells)), +n: M.Yes(smallc(x))) ->
    M.Yes(allsmall(List.set(&2, M.Cell, cells, i, x))):
  match cells i:
    case Nil{} _:
      {==}
    case Con{+h, +t} 0n:
      M.joined(smallc(x), allsmall(t), n, M.right(smallc(h), allsmall(t), s))
    case Con{+h, +t} 1n+p:
      M.joined(smallc(h), allsmall(List.set(&2, M.Cell, t, p, x)), M.left(smallc(h), allsmall(t), s),
        small_set(t, p, x, M.right(smallc(h), allsmall(t), s), n))

def no_sort(m: Maybe<&2, Sort>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{k}:
      Empty

def none_sort(-k: Sort, e: {None{} == Some{k} : Maybe<&2, Sort>}) -> Empty:
  %e : no_sort(_)
  Unit{}

def smelt_sort(m: Maybe<&2, Sort>) -> Type:
  match m:
    case None{}:
      Empty
    case Some{k}:
      match k:
        case KBelt{}:
          Empty
        case KSmelt{}:
          Unit
        case KStill{}:
          Empty

def smelt_belt(e: {Some{KSmelt{}} == Some{KBelt{}} : Maybe<&2, Sort>}) -> Empty:
  %e : smelt_sort(_)
  Unit{}

# Where the sorts say belt, the part is no smelter.
def belt_bump(P: +List<M.Part>, i: Nat, e: {List.get(&2, Sort, pkinds(P), i) == Some{KBelt{}} : Maybe<&2, Sort>}) ->
    {bump(List.get(&2, M.Part, P, i)) == 0n : Nat}:
  match P i:
    case Nil{} _:
      Empty.absurd({0n == 0n : Nat}, none_sort(KBelt{}, e))
    case Con{M.Track{speed, exit, aligned}, t} 0n:
      {==}
    case Con{M.Oven{on, gain, full, outs}, t} 0n:
      Empty.absurd({1n == 0n : Nat}, smelt_belt(e))
    case Con{M.Fixed{}, t} 0n:
      {==}
    case Con{p, t} 1n+q:
      belt_bump(t, q, e)

def asleep_belt(c: M.Cell, e: M.Yes(M.asleep(c))) -> {kind(c) == KBelt{} : Sort}:
  match c:
    case M.Belt{load, low, nap}:
      {==}
    case M.Smelt{coal, sand, made, progress, turn}:
      Empty.absurd({KSmelt{} == KBelt{} : Sort}, A.false_true(e))
    case M.Still{}:
      Empty.absurd({KStill{} == KBelt{} : Sort}, A.false_true(e))

# ---- Smelters in an update order ----

def at_append(+P: +List<M.Part>, xs: +List<Nat>, +ys: +List<Nat>) ->
    {ovens_at(P, List.append(&2, Nat, xs, ys)) == Nat.add(ovens_at(P, xs), ovens_at(P, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %Equal.sym(Nat, Nat.add(Nat.add(bump(List.get(&2, M.Part, P, h)), ovens_at(P, t)), ovens_at(P, ys)),
        Nat.add(bump(List.get(&2, M.Part, P, h)), Nat.add(ovens_at(P, t), ovens_at(P, ys))),
        A.add_assoc(bump(List.get(&2, M.Part, P, h)), ovens_at(P, t), ovens_at(P, ys))) :
        {Nat.add(bump(List.get(&2, M.Part, P, h)), ovens_at(P, List.append(&2, Nat, t, ys))) == _ : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(bump(List.get(&2, M.Part, P, h)), z),
        ovens_at(P, List.append(&2, Nat, t, ys)), Nat.add(ovens_at(P, t), ovens_at(P, ys)), at_append(P, t, ys))

def at_rev(+P: +List<M.Part>, xs: +List<Nat>, +acc: +List<Nat>) ->
    {ovens_at(P, List.reverse.go(&2, Nat, xs, acc)) == Nat.add(ovens_at(P, xs), ovens_at(P, acc)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %Equal.sym(Nat, ovens_at(P, List.reverse.go(&2, Nat, t, h <> acc)),
        Nat.add(ovens_at(P, t), ovens_at(P, h <> acc)), at_rev(P, t, h <> acc)) :
        {_ == Nat.add(Nat.add(bump(List.get(&2, M.Part, P, h)), ovens_at(P, t)), ovens_at(P, acc)) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.add(bump(List.get(&2, M.Part, P, h)), ovens_at(P, t)), ovens_at(P, acc)),
        Nat.add(bump(List.get(&2, M.Part, P, h)), Nat.add(ovens_at(P, t), ovens_at(P, acc))),
        A.add_assoc(bump(List.get(&2, M.Part, P, h)), ovens_at(P, t), ovens_at(P, acc))) :
        {Nat.add(ovens_at(P, t), Nat.add(bump(List.get(&2, M.Part, P, h)), ovens_at(P, acc))) == _ : Nat}
      A.add_left_comm(ovens_at(P, t), bump(List.get(&2, M.Part, P, h)), ovens_at(P, acc))

# a + (b + (c + d)) = c + ((a + b) + d)
def perm4(+a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {Nat.add(a, Nat.add(b, Nat.add(c, d))) == Nat.add(c, Nat.add(Nat.add(a, b), d)) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(a, b), d), Nat.add(a, Nat.add(b, d)), A.add_assoc(a, b, d)) :
    {Nat.add(a, Nat.add(b, Nat.add(c, d))) == Nat.add(c, _) : Nat}
  %Equal.sym(Nat, Nat.add(b, Nat.add(c, d)), Nat.add(c, Nat.add(b, d)), A.add_left_comm(b, c, d)) :
    {Nat.add(a, _) == Nat.add(c, Nat.add(a, Nat.add(b, d))) : Nat}
  A.add_left_comm(a, c, Nat.add(b, d))

def at_swap_go(+P: +List<M.Part>, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) ->
    {ovens_at(P, M.swap.go(t, h, acc)) ==
     Nat.add(bump(List.get(&2, M.Part, P, h)), Nat.add(ovens_at(P, t), ovens_at(P, acc))) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, z => Nat.add(bump(List.get(&2, M.Part, P, h)), z),
        ovens_at(P, List.reverse.go(&2, Nat, acc, Nil{})), ovens_at(P, acc),
        Equal.trans(Nat, ovens_at(P, List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(ovens_at(P, acc), 0n),
          ovens_at(P, acc), at_rev(P, acc, Nil{}), A.add_zero(ovens_at(P, acc))))
    case Con{+x, +r}:
      Equal.trans(Nat, ovens_at(P, M.swap.go(r, x, h <> acc)),
        Nat.add(bump(List.get(&2, M.Part, P, x)), Nat.add(ovens_at(P, r),
          Nat.add(bump(List.get(&2, M.Part, P, h)), ovens_at(P, acc)))),
        Nat.add(bump(List.get(&2, M.Part, P, h)), Nat.add(Nat.add(bump(List.get(&2, M.Part, P, x)),
          ovens_at(P, r)), ovens_at(P, acc))),
        at_swap_go(P, r, x, h <> acc),
        perm4(bump(List.get(&2, M.Part, P, x)), ovens_at(P, r), bump(List.get(&2, M.Part, P, h)), ovens_at(P, acc)))

# Moving the last entry to the front keeps the count.
def at_swap(+P: +List<M.Part>, todo: +List<Nat>) -> Le(ovens_at(P, M.swap(todo)), ovens_at(P, todo)):
  match todo:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      le_eq(ovens_at(P, M.swap.go(t, h, Nil{})), ovens_at(P, h <> t),
        Equal.trans(Nat, ovens_at(P, M.swap.go(t, h, Nil{})),
          Nat.add(bump(List.get(&2, M.Part, P, h)), Nat.add(ovens_at(P, t), 0n)), ovens_at(P, h <> t),
          at_swap_go(P, t, h, Nil{}),
          Equal.cong(Nat, Nat, z => Nat.add(bump(List.get(&2, M.Part, P, h)), z), Nat.add(ovens_at(P, t), 0n),
            ovens_at(P, t), A.add_zero(ovens_at(P, t)))))

# Waking a belt adds no smelter to the order.
def at_wake(woke: Bool, +P: +List<M.Part>, +i: Nat, +todo: +List<Nat>,
  z: M.Yes(woke) -> {bump(List.get(&2, M.Part, P, i)) == 0n : Nat}) ->
    Le(ovens_at(P, M.wake(woke, i, todo)), ovens_at(P, todo)):
  match woke:
    case True{}:
      le_eq(ovens_at(P, List.append(&2, Nat, todo, [i])), ovens_at(P, todo),
        Equal.trans(Nat, ovens_at(P, List.append(&2, Nat, todo, [i])),
          Nat.add(ovens_at(P, todo), Nat.add(bump(List.get(&2, M.Part, P, i)), 0n)), ovens_at(P, todo),
          at_append(P, todo, [i]),
          (%Equal.sym(Nat, bump(List.get(&2, M.Part, P, i)), 0n, z({==})) :
            {Nat.add(ovens_at(P, todo), Nat.add(_, 0n)) == ovens_at(P, todo) : Nat}
           A.add_zero(ovens_at(P, todo)))))
    case False{}:
      A.le_refl(ovens_at(P, todo))

def nom_get(P: +List<M.Part>, i: Nat, np: M.Yes(nominal(P))) -> M.Yes(nomm(List.get(&2, M.Part, P, i))):
  match P i:
    case Nil{} _:
      {==}
    case Con{+p, +t} 0n:
      M.left(nomp(p), nominal(t), np)
    case Con{+p, +t} 1n+q:
      nom_get(t, q, M.right(nomp(p), nominal(t), np))

# ---- A tick in progress ----

def FineC(+P: +List<M.Part>, +cells: +List<M.Cell>) -> Data:
  M.Both({ckinds(cells) == pkinds(P) : +List<Sort>}, M.Yes(allsmall(cells)))

def Fine(+P: +List<M.Part>, w: M.Work) -> Data:
  match w:
    case M.Work{+cells, done, todo, sold, wrong, lost}:
      FineC(P, cells)

# Potential of the cells but e, 40 per silicon sold, and the smelters still due.
def Mw(+P: +List<M.Part>, w: M.Work, e: Maybe<&2, Nat>) -> Nat:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      Nat.add(pot(cells, e), Nat.mul(sold, 40n))

# Smelters in the order, updated or not.
def Dw(+P: +List<M.Part>, w: M.Work) -> Nat:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      Nat.add(ovens_at(P, done), ovens_at(P, todo))

def Step(+P: +List<M.Part>, +e: Maybe<&2, Nat>, +w: M.Work, +v: M.Work, +d: Nat) -> Data:
  M.Both(Fine(P, v), M.Both(Le(Mw(P, v, e), Nat.add(d, Mw(P, w, e))), Le(Dw(P, v), Dw(P, w))))

def OffOk(+P: +List<M.Part>, +e: Maybe<&2, Nat>, +w: M.Work, o: Maybe<&2, M.Work>, +d: Nat) -> Data:
  match o:
    case None{}:
      Unit
    case Some{+v}:
      Step(P, e, w, v, d)

def RecvOk(k0: Sort, +v0: Nat, +item: M.Item, o: Maybe<&2, M.Cell>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{+c}:
      M.Both({kind(c) == k0 : Sort}, M.Both(M.Yes(smallc(c)), Le(cellv(c), Nat.add(wt(item), v0))))

def enter_ok(free: Bool, load: M.Load, +item: M.Item, +y: U32, +low: U32) ->
    RecvOk(KBelt{}, loadv(load), item, M.enter(free, load, item, y, low)):
  match free load:
    case True{} M.Empty{}:
      ({==}, ({==}, A.le_add_r(wt(item), 0n)))
    case True{} M.One{+a, p}:
      ({==}, ({==}, le_eq(Nat.add(wt(a), wt(item)), Nat.add(wt(item), wt(a)), A.add_comm(wt(a), wt(item)))))
    case True{} M.Two{+a, p, +b, q}:
      ({==}, ({==}, le_eq(Nat.add(wt(a), Nat.add(wt(b), wt(item))), Nat.add(wt(item), Nat.add(wt(a), wt(b))),
        Equal.trans(Nat, Nat.add(wt(a), Nat.add(wt(b), wt(item))), Nat.add(Nat.add(wt(a), wt(b)), wt(item)),
          Nat.add(wt(item), Nat.add(wt(a), wt(b))),
          Equal.sym(Nat, Nat.add(Nat.add(wt(a), wt(b)), wt(item)), Nat.add(wt(a), Nat.add(wt(b), wt(item))),
            A.add_assoc(wt(a), wt(b), wt(item))),
          A.add_comm(Nat.add(wt(a), wt(b)), wt(item))))))
    case True{} M.Three{a, p, b, q, c, r}:
      Unit{}
    case False{} l:
      Unit{}

def coal_in(room: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat,
  sc: M.Yes(small(progress))) ->
    RecvOk(KSmelt{}, sv(made, progress), M.Coal{}, M.add_coal(room, coal, sand, made, progress, turn)):
  match room:
    case True{}:
      ({==}, (sc, A.le_refl(sv(made, progress))))
    case False{}:
      Unit{}

def sand_in(room: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat,
  sc: M.Yes(small(progress))) ->
    RecvOk(KSmelt{}, sv(made, progress), M.Sand{}, M.add_sand(room, coal, sand, made, progress, turn)):
  match room:
    case True{}:
      ({==}, (sc, A.le_refl(sv(made, progress))))
    case False{}:
      Unit{}

# A cell taking an item gains at most the item's worth and keeps its sort.
def receive_ok(c: M.Cell, +side: Bool, +item: M.Item, sc: M.Yes(smallc(c))) ->
    RecvOk(kind(c), cellv(c), item, M.receive(c, side, item)):
  match c:
    case M.Belt{+load, +low, nap}:
      enter_ok(M.open(low, side), load, item, M.entry(side), low)
    case M.Smelt{+coal, +sand, +made, +progress, +turn}:
      match item:
        case M.Coal{}:
          coal_in(Nat.is_lt(coal, 10n), coal, sand, made, progress, turn, sc)
        case M.Sand{}:
          sand_in(Nat.is_lt(sand, 10n), coal, sand, made, progress, turn, sc)
        case M.Silicon{}:
          Unit{}
    case M.Still{}:
      Unit{}

# A cell that was asleep is a belt, so no smelter joins the order.
def belt_zero(+P: +List<M.Part>, +cells: +List<M.Cell>, +i: Nat, +c: M.Cell, woke: Bool,
  g: {List.get(&2, M.Cell, cells, i) == Some{c} : Maybe<&2, M.Cell>},
  fk: {ckinds(cells) == pkinds(P) : +List<Sort>}, ew: {M.asleep(c) == woke : Bool}, yw: M.Yes(woke)) ->
    {bump(List.get(&2, M.Part, P, i)) == 0n : Nat}:
  belt_bump(P, i, Equal.trans(Maybe<&2, Sort>, List.get(&2, Sort, pkinds(P), i), Some{kind(c)}, Some{KBelt{}},
    sort_at(cells, pkinds(P), i, c, g, fk),
    Equal.cong(Sort, Maybe<&2, Sort>, k => Some{k}, kind(c), KBelt{},
      asleep_belt(c, Equal.trans(Bool, M.asleep(c), woke, True{}, ew, yw)))))

def stored_ok(got: Maybe<&2, M.Cell>, +woke: Bool, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +i: Nat,
  +item: M.Item, +c: M.Cell, +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat,
  +wrong: Bool, +lost: Bool, +ew: {M.asleep(c) == woke : Bool}, r: RecvOk(kind(c), cellv(c), item, got),
  +g: {List.get(&2, M.Cell, cells, i) == Some{c} : Maybe<&2, M.Cell>}, fine: FineC(P, cells)) ->
    OffOk(P, e, M.Work{cells, done, todo, sold, wrong, lost},
      M.stored(got, woke, i, M.Work{cells, done, todo, sold, wrong, lost}), wt(item)):
  match got:
    case None{}:
      Unit{}
    case Some{+c2}:
      (k2, r2) = r
      (s2, hi) = r2
      (+fk, fs) = fine
      ((Equal.trans(+List<Sort>, ckinds(List.set(&2, M.Cell, cells, i, c2)), ckinds(cells), pkinds(P),
          sorts_set(cells, i, c2,
            (%Equal.sym(Sort, kind(c2), kind(c), k2) :
               {List.get(&2, Sort, ckinds(cells), i) == Some{_} : Maybe<&2, Sort>}
             sorts_get(cells, i, c, g))), fk),
        small_set(cells, i, c2, fs, s2)),
       (lead(pot(List.set(&2, M.Cell, cells, i, c2), e), pot(cells, e), Nat.mul(sold, 40n), wt(item),
          pot_set(cells, i, e, c2, wt(item), c, g, hi)),
        A.add_le_add_l(ovens_at(P, done), ovens_at(P, M.wake(woke, i, todo)), ovens_at(P, todo),
          at_wake(woke, P, i, todo, yw => belt_zero(P, cells, i, c, woke, g, fk, ew, yw)))))

def hand_ok(target: Maybe<&2, M.Cell>, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +i: Nat, +side: Bool,
  +item: M.Item, +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool,
  +lost: Bool, +g: {List.get(&2, M.Cell, cells, i) == target : Maybe<&2, M.Cell>}, +fine: FineC(P, cells)) ->
    OffOk(P, e, M.Work{cells, done, todo, sold, wrong, lost},
      M.hand(target, i, side, item, M.Work{cells, done, todo, sold, wrong, lost}), wt(item)):
  match target:
    case None{}:
      Unit{}
    case Some{+c}:
      stored_ok(M.receive(c, side, item), M.asleep(c), P, e, i, item, c, cells, done, todo, sold, wrong, lost,
        {==}, receive_ok(c, side, item, small_get(cells, i, c, g,
          M.snd({ckinds(cells) == pkinds(P) : +List<Sort>}, M.Yes(allsmall(cells)), fine))), g, fine)

def ship_ok(+P: +List<M.Part>, +e: Maybe<&2, Nat>, item: M.Item, w: M.Work, +fine: Fine(P, w)) ->
    OffOk(P, e, w, Some{M.ship(item, w)}, wt(item)):
  match item w:
    case M.Silicon{} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (fine, (le_eq(Nat.add(pot(cells, e), Nat.add(40n, Nat.mul(sold, 40n))),
          Nat.add(40n, Nat.add(pot(cells, e), Nat.mul(sold, 40n))),
          A.add_left_comm(pot(cells, e), 40n, Nat.mul(sold, 40n))),
        A.le_refl(Nat.add(ovens_at(P, done), ovens_at(P, todo)))))
    case M.Coal{} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (fine, (A.le_refl(Nat.add(pot(cells, e), Nat.mul(sold, 40n))),
        A.le_refl(Nat.add(ovens_at(P, done), ovens_at(P, todo)))))
    case M.Sand{} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (fine, (A.le_refl(Nat.add(pot(cells, e), Nat.mul(sold, 40n))),
        A.le_refl(Nat.add(ovens_at(P, done), ovens_at(P, todo)))))

def offer_ok(+P: +List<M.Part>, +e: Maybe<&2, Nat>, exit: M.Exit, +item: M.Item, w: M.Work, +fine: Fine(P, w)) ->
    OffOk(P, e, w, M.offer(exit, item, w), wt(item)):
  match exit:
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      ship_ok(P, e, item, w, fine)
    case M.Into{+i, side}:
      match w:
        case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          hand_ok(List.get(&2, M.Cell, cells, i), P, e, i, side, item, cells, done, todo, sold, wrong, lost,
            {==}, fine)

def exits_ok(end: Bool, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +exit: M.Exit, +item: M.Item, +w: M.Work,
  +fine: Fine(P, w)) -> OffOk(P, e, w, M.exits(end, exit, item, w), wt(item)):
  match end:
    case True{}:
      offer_ok(P, e, exit, item, w, fine)
    case False{}:
      Unit{}

# ---- Updating one cell ----

# r is the updated cell, not yet stored, and the work after its offers.
def MovedOk(+P: +List<M.Part>, +e: Maybe<&2, Nat>, k0: Sort, +w: M.Work, +base: Nat, r: M.Moved) -> Data:
  match r:
    case M.Moved{+c, +v}:
      M.Both(Fine(P, v), M.Both({kind(c) == k0 : Sort}, M.Both(M.Yes(smallc(c)),
        M.Both(Le(Nat.add(cellv(c), Mw(P, v, e)), Nat.add(base, Mw(P, w, e))), Le(Dw(P, v), Dw(P, w))))))

def moved_after(+P: +List<M.Part>, +e: Maybe<&2, Nat>, k0: Sort, +w: M.Work, +v: M.Work, +d: Nat, +base: Nat,
  r: M.Moved, st: Step(P, e, w, v, d), mo: MovedOk(P, e, k0, v, base, r)) ->
    MovedOk(P, e, k0, w, Nat.add(d, base), r):
  match r:
    case M.Moved{+c, +u}:
      (fv, sr) = st
      (lv, dv) = sr
      (fu, m1) = mo
      (kc, m2) = m1
      (sc, m3) = m2
      (lm, ld) = m3
      (fu, (kc, (sc, (shift(Nat.add(cellv(c), Mw(P, u, e)), base, Mw(P, v, e), d, Mw(P, w, e), lm, lv),
        A.le_trans(Dw(P, u), Dw(P, v), Dw(P, w), ld, dv)))))

def moved_weak(+P: +List<M.Part>, +e: Maybe<&2, Nat>, k0: Sort, +w: M.Work, +base: Nat, +base2: Nat,
  r: M.Moved, le: Le(base, base2), mo: MovedOk(P, e, k0, w, base, r)) -> MovedOk(P, e, k0, w, base2, r):
  match r:
    case M.Moved{+c, +u}:
      (fu, m1) = mo
      (kc, m2) = m1
      (sc, m3) = m2
      (lm, ld) = m3
      (fu, (kc, (sc, (A.le_trans(Nat.add(cellv(c), Mw(P, u, e)), Nat.add(base, Mw(P, w, e)),
        Nat.add(base2, Mw(P, w, e)), lm, A.add_le_add_r(base, base2, Mw(P, w, e), le)), ld))))

def moved_stay(+P: +List<M.Part>, +e: Maybe<&2, Nat>, +c: M.Cell, +w: M.Work, sc: M.Yes(smallc(c)),
  fine: Fine(P, w)) -> MovedOk(P, e, kind(c), w, cellv(c), M.Moved{c, w}):
  (fine, ({==}, (sc, (A.le_refl(Nat.add(cellv(c), Mw(P, w, e))), A.le_refl(Dw(P, w))))))

# ---- Belts ----

def one_go_ok(left: Maybe<&2, M.Work>, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +a: M.Item, +p: U32,
  +w: M.Work, off: OffOk(P, e, w, left, wt(a)), fine: Fine(P, w)) ->
    MovedOk(P, e, KBelt{}, w, wt(a), M.one.go(left, a, p, w)):
  match left:
    case Some{+v}:
      (fv, sr) = off
      (lv, dv) = sr
      (fv, ({==}, ({==}, (lv, dv))))
    case None{}:
      (fine, ({==}, ({==}, (A.le_refl(Nat.add(wt(a), Mw(P, w, e))), A.le_refl(Dw(P, w))))))

def move1_ok(+P: +List<M.Part>, +e: Maybe<&2, Nat>, +a: M.Item, +p: U32, +exit: M.Exit, +w: M.Work,
  +fine: Fine(P, w)) -> MovedOk(P, e, KBelt{}, w, wt(a), M.move1(a, p, exit, w)):
  one_go_ok(M.leave(p, exit, a, w), P, e, a, p, w, exits_ok(U32.is_le(M.one(), p), P, e, exit, a, w, fine), fine)

def two_go_ok(left: Maybe<&2, M.Work>, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +a: M.Item, +p: U32,
  +b: M.Item, +q: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work,
  off: OffOk(P, e, w, left, wt(a)), fine: Fine(P, w)) ->
    MovedOk(P, e, KBelt{}, w, Nat.add(wt(a), wt(b)), M.two.go(left, a, p, b, q, speed, limit, exit, w)):
  match left:
    case Some{+v}:
      (+fv, sr) = off
      moved_after(P, e, KBelt{}, w, v, wt(a), wt(b), M.move1(b, M.lead(q, speed, limit), exit, v), (fv, sr),
        move1_ok(P, e, b, M.lead(q, speed, limit), exit, v, fv))
    case None{}:
      (fine, ({==}, ({==}, (A.le_refl(Nat.add(Nat.add(wt(a), wt(b)), Mw(P, w, e))), A.le_refl(Dw(P, w))))))

def move2_ok(+P: +List<M.Part>, +e: Maybe<&2, Nat>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32,
  +limit: U32, +exit: M.Exit, +w: M.Work, +fine: Fine(P, w)) ->
    MovedOk(P, e, KBelt{}, w, Nat.add(wt(a), wt(b)), M.move2(a, p, b, q, speed, limit, exit, w)):
  two_go_ok(M.leave(p, exit, a, w), P, e, a, p, b, q, speed, limit, exit, w,
    exits_ok(U32.is_le(M.one(), p), P, e, exit, a, w, fine), fine)

def three_go_ok(left: Maybe<&2, M.Work>, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +a: M.Item, +p: U32,
  +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work,
  off: OffOk(P, e, w, left, wt(a)), fine: Fine(P, w)) ->
    MovedOk(P, e, KBelt{}, w, Nat.add(wt(a), Nat.add(wt(b), wt(c))),
      M.three.go(left, a, p, b, q, c, r, speed, limit, exit, w)):
  match left:
    case Some{+v}:
      (+fv, sr) = off
      moved_after(P, e, KBelt{}, w, v, wt(a), Nat.add(wt(b), wt(c)),
        M.move2(b, M.lead(q, speed, limit), c, r, speed, limit, exit, v), (fv, sr),
        move2_ok(P, e, b, M.lead(q, speed, limit), c, r, speed, limit, exit, v, fv))
    case None{}:
      (fine, ({==}, ({==}, (A.le_refl(Nat.add(Nat.add(wt(a), Nat.add(wt(b), wt(c))), Mw(P, w, e))),
        A.le_refl(Dw(P, w))))))

def move3_ok(+P: +List<M.Part>, +e: Maybe<&2, Nat>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item,
  +r: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work, +fine: Fine(P, w)) ->
    MovedOk(P, e, KBelt{}, w, Nat.add(wt(a), Nat.add(wt(b), wt(c))),
      M.move3(a, p, b, q, c, r, speed, limit, exit, w)):
  three_go_ok(M.leave(p, exit, a, w), P, e, a, p, b, q, c, r, speed, limit, exit, w,
    exits_ok(U32.is_le(M.one(), p), P, e, exit, a, w, fine), fine)

def roll_ok(load: M.Load, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +nap: Nat, +speed: U32, +exit: M.Exit,
  +limit: U32, +w: M.Work, +fine: Fine(P, w)) ->
    MovedOk(P, e, KBelt{}, w, loadv(load), M.roll(load, nap, speed, exit, limit, w)):
  match load:
    case M.Empty{}:
      (fine, ({==}, ({==}, (A.le_refl(Mw(P, w, e)), A.le_refl(Dw(P, w))))))
    case M.One{+a, +p}:
      move1_ok(P, e, a, M.lead(p, speed, limit), exit, w, fine)
    case M.Two{+a, +p, +b, +q}:
      move2_ok(P, e, a, M.lead(p, speed, limit), b, q, speed, limit, exit, w, fine)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      move3_ok(P, e, a, M.lead(p, speed, limit), b, q, c, r, speed, limit, exit, w, fine)

# ---- Smelters ----

def SentOk(+P: +List<M.Part>, +e: Maybe<&2, Nat>, +w: M.Work, o: Maybe<&2, M.Sent>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{M.Sent{t, +v}}:
      Step(P, e, w, v, 40n)

def due_ok(now: Bool, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +exit: M.Exit, +w: M.Work, +fine: Fine(P, w)) ->
    OffOk(P, e, w, M.due(now, exit, w), 40n):
  match now:
    case True{}:
      offer_ok(P, e, exit, M.Silicon{}, w, fine)
    case False{}:
      Unit{}

def try_ok(sent: Maybe<&2, M.Work>, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +k: Nat,
  -rest: Unit -> Maybe<&2, M.Sent>, +w: M.Work, off: OffOk(P, e, w, sent, 40n),
  more: SentOk(P, e, w, rest(Unit{}))) -> SentOk(P, e, w, M.try(sent, k, rest)):
  match sent:
    case Some{+v}:
      off
    case None{}:
      more

def seek_ok(outs: +List<M.Exit>, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +k: Nat, +turn: Nat, +late: Bool,
  +w: M.Work, +fine: Fine(P, w)) -> SentOk(P, e, w, M.seek(outs, k, turn, late, w)):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+x, +rest}:
      try_ok(M.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, w), P, e, k,
        u => M.seek(rest, 1n+k, turn, late, w), w,
        due_ok(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), P, e, x, w, fine),
        seek_ok(rest, P, e, 1n+k, turn, late, w, fine))

def or_early_ok(found: Maybe<&2, M.Sent>, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +outs: +List<M.Exit>,
  +turn: Nat, +w: M.Work, +fine: Fine(P, w), f: SentOk(P, e, w, found)) ->
    SentOk(P, e, w, M.or_early(found, outs, turn, w)):
  match found:
    case Some{M.Sent{+t, +v}}:
      f
    case None{}:
      seek_ok(outs, P, e, 0n, turn, False{}, w, fine)

def unload_ok(+P: +List<M.Part>, +e: Maybe<&2, Nat>, +outs: +List<M.Exit>, +turn: Nat, +w: M.Work,
  +fine: Fine(P, w)) -> SentOk(P, e, w, M.unload(outs, turn, w)):
  or_early_ok(M.seek(outs, 0n, turn, True{}, w), P, e, outs, turn, w, fine,
    seek_ok(outs, P, e, 0n, turn, True{}, w, fine))

# x + v <= (40 + x) + w from v <= 40 + w.
def plus40(+x: Nat, +v: Nat, +w: Nat, le: Le(v, Nat.add(40n, w))) -> Le(Nat.add(x, v), Nat.add(Nat.add(40n, x), w)):
  %A.add_left_comm(x, 40n, w) : Le(Nat.add(x, v), _)
  A.add_le_add_l(x, v, Nat.add(40n, w), le)

def crafted_ok(out: Maybe<&2, M.Sent>, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +coal: Nat, +sand: Nat,
  +made: Nat, +progress: U32, +turn: Nat, +w: M.Work, so: SentOk(P, e, w, out), sp: M.Yes(small(progress)),
  fine: Fine(P, w)) ->
    MovedOk(P, e, KSmelt{}, w, Nat.add(40n, sv(made, progress)), M.crafted(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{M.Sent{+t, +v}}:
      (fv, sr) = so
      (lv, dv) = sr
      (fv, ({==}, (sp, (plus40(sv(made, progress), Mw(P, v, e), Mw(P, w, e), lv), dv))))
    case None{}:
      (fine, ({==}, (sp, (A.le_refl(Nat.add(Nat.add(40n, sv(made, progress)), Mw(P, w, e))), A.le_refl(Dw(P, w))))))

# x + q <= 1 + (x + p) from q <= 1 + p.
def one_more(+x: Nat, +q: Nat, +p: Nat, le: Le(q, 1n+p)) -> Le(Nat.add(x, q), 1n+Nat.add(x, p)):
  %A.add_succ(x, p) : Le(Nat.add(x, q), _)
  A.add_le_add_l(x, q, 1n+p, le)

# 40 + (x + q) <= 1 + (x + p) from 40 + q <= 1 + p.
def craft_le(+x: Nat, +q: Nat, +p: Nat, le: Le(Nat.add(40n, q), 1n+p)) ->
    Le(Nat.add(40n, Nat.add(x, q)), 1n+Nat.add(x, p)):
  %A.add_left_comm(x, 40n, q) : Le(_, 1n+Nat.add(x, p))
  one_more(x, Nat.add(40n, q), p, le)

def heat_ok(u: Bool, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +c: Nat, +s: Nat, +made: Nat, +progress: U32,
  +p: U32, +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +g: M.Yes(good.if(u, progress, p)), +fine: Fine(P, w)) ->
    MovedOk(P, e, KSmelt{}, w, 1n+sv(made, progress), M.heat(u, c, s, made, p, 40, turn, outs, w)):
  match u:
    case True{}:
      (fine, ({==}, (M.left(small(M.within(p)), Nat.is_le(U32.to_nat(M.within(p)), 1n+U32.to_nat(progress)), g),
        (A.add_le_add_r(sv(made, M.within(p)), 1n+sv(made, progress), Mw(P, w, e),
          one_more(Nat.mul(made, 40n), U32.to_nat(M.within(p)), U32.to_nat(progress),
            M.right(small(M.within(p)), Nat.is_le(U32.to_nat(M.within(p)), 1n+U32.to_nat(progress)), g))),
         A.le_refl(Dw(P, w))))))
    case False{}:
      moved_weak(P, e, KSmelt{}, w, Nat.add(40n, sv(made, M.within((p - 40 : U32)))), 1n+sv(made, progress),
        M.crafted(M.unload(outs, turn, w), c, s, made, M.within((p - 40 : U32)), turn, w),
        craft_le(Nat.mul(made, 40n), U32.to_nat(M.within((p - 40 : U32))), U32.to_nat(progress),
          M.right(small(M.within((p - 40 : U32))),
            Nat.is_le(Nat.add(40n, U32.to_nat(M.within((p - 40 : U32)))), 1n+U32.to_nat(progress)), g)),
        crafted_ok(M.unload(outs, turn, w), P, e, c, s, made, M.within((p - 40 : U32)), turn, w,
          unload_ok(P, e, outs, turn, w, fine),
          M.left(small(M.within((p - 40 : U32))),
            Nat.is_le(Nat.add(40n, U32.to_nat(M.within((p - 40 : U32)))), 1n+U32.to_nat(progress)), g),
          fine))

def smelt_stay(+P: +List<M.Part>, +e: Maybe<&2, Nat>, +c: Nat, +s: Nat, +made: Nat, +progress: U32, +turn: Nat,
  +w: M.Work, sp: M.Yes(small(progress)), fine: Fine(P, w)) ->
    MovedOk(P, e, KSmelt{}, w, 1n+sv(made, progress), M.Moved{M.Smelt{c, s, made, progress, turn}, w}):
  (fine, ({==}, (sp, (A.le_succ(Nat.add(sv(made, progress), Mw(P, w, e))), A.le_refl(Dw(P, w))))))

def cook_ok(ready: Bool, coal: Nat, sand: Nat, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +made: Nat,
  +progress: U32, +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +sp: M.Yes(small(progress)), +fine: Fine(P, w)) ->
    MovedOk(P, e, KSmelt{}, w, 1n+sv(made, progress),
      M.cook(ready, coal, sand, made, progress, turn, 1, 40, outs, w)):
  match ready coal sand:
    case True{} 1n++c 2n++s:
      heat_ok(U32.is_lt(M.rounded((progress + 1 : U32)), 40), P, e, c, s, made, progress,
        M.rounded((progress + 1 : U32)), turn, outs, w, good_of(progress, sp), fine)
    case True{} 0n s:
      smelt_stay(P, e, 0n, s, made, progress, turn, w, sp, fine)
    case True{} 1n++c 0n:
      smelt_stay(P, e, 1n+c, 0n, made, progress, turn, w, sp, fine)
    case True{} 1n++c 1n:
      smelt_stay(P, e, 1n+c, 1n, made, progress, turn, w, sp, fine)
    case False{} c s:
      smelt_stay(P, e, c, s, made, progress, turn, w, sp, fine)

def dumped_ok(out: Maybe<&2, M.Sent>, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +coal: Nat, +sand: Nat, +made: Nat,
  +progress: U32, +turn: Nat, +v: M.Work, +w: M.Work, +base: Nat, so: SentOk(P, e, v, out),
  mo: MovedOk(P, e, KSmelt{}, w, base, M.Moved{M.Smelt{coal, sand, 1n+made, progress, turn}, v})) ->
    MovedOk(P, e, KSmelt{}, w, base, M.dumped(out, coal, sand, made, progress, turn, v)):
  match out:
    case Some{M.Sent{+t, +u}}:
      (fu, sr) = so
      (lu, du) = sr
      (fv, m1) = mo
      (kc, m2) = m1
      (sc, m3) = m2
      (lm, ld) = m3
      (fu, ({==}, (sc, (A.le_trans(Nat.add(sv(made, progress), Mw(P, u, e)),
          Nat.add(Nat.add(40n, sv(made, progress)), Mw(P, v, e)), Nat.add(base, Mw(P, w, e)),
          plus40(sv(made, progress), Mw(P, u, e), Mw(P, v, e), lu), lm),
        A.le_trans(Dw(P, u), Dw(P, v), Dw(P, w), du, ld)))))
    case None{}:
      mo

def dump_ok(fire: Bool, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +outs: +List<M.Exit>, r: M.Moved, +w: M.Work,
  +base: Nat, mo: MovedOk(P, e, KSmelt{}, w, base, r)) -> MovedOk(P, e, KSmelt{}, w, base, M.dump(fire, outs, r)):
  match fire:
    case False{}:
      mo
    case True{}:
      match r:
        case M.Moved{M.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +v}:
          (+fv, rest) = mo
          dumped_ok(M.unload(outs, turn, v), P, e, coal, sand, made, progress, turn, v, w, base,
            unload_ok(P, e, outs, turn, v, fv), (fv, rest))
        case M.Moved{M.Smelt{+coal, +sand, 0n, +progress, +turn}, +v}:
          mo
        case M.Moved{M.Belt{+load, +low, +nap}, +v}:
          mo
        case M.Moved{M.Still{}, +v}:
          mo

# One update of a cell: the potential grows by at most 1 for a smelter, 0 otherwise.
def update_ok(part: Maybe<&2, M.Part>, c: M.Cell, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +fire: Bool, +w: M.Work,
  np: M.Yes(nomm(part)), sc: M.Yes(smallc(c)), +fine: Fine(P, w)) ->
    MovedOk(P, e, kind(c), w, Nat.add(bump(part), cellv(c)), M.update(part, c, fire, w)):
  match part:
    case None{}:
      moved_stay(P, e, c, w, sc, fine)
    case Some{M.Fixed{}}:
      moved_stay(P, e, c, w, sc, fine)
    case Some{M.Track{+speed, +exit, +aligned}}:
      match c:
        case M.Belt{+load, +low, +nap}:
          match w:
            case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
              roll_ok(load, P, e, nap, speed, exit, M.limit(aligned, exit, cells),
                M.Work{cells, done, todo, sold, wrong, lost}, fine)
        case M.Smelt{+coal, +sand, +made, +progress, +turn}:
          moved_stay(P, e, M.Smelt{coal, sand, made, progress, turn}, w, sc, fine)
        case M.Still{}:
          moved_stay(P, e, M.Still{}, w, sc, fine)
    case Some{M.Oven{+on, +gain, +full, +outs}}:
      match c:
        case M.Smelt{+coal, +sand, +made, +progress, +turn}:
          +np2 = np
          %Equal.sym(U32, gain, 1, M.u32_sound(gain, 1, M.left(U32.is_eq(gain, 1), U32.is_eq(full, 40), np2))) :
            MovedOk(P, e, KSmelt{}, w, 1n+sv(made, progress), M.dump(fire, outs,
              M.cook(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, _, full, outs, w)))
          %Equal.sym(U32, full, 40, M.u32_sound(full, 40, M.right(U32.is_eq(gain, 1), U32.is_eq(full, 40), np2))) :
            MovedOk(P, e, KSmelt{}, w, 1n+sv(made, progress), M.dump(fire, outs,
              M.cook(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, 1, _, outs, w)))
          dump_ok(fire, P, e, outs, M.cook(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, 1, 40, outs, w),
            w, 1n+sv(made, progress),
            cook_ok(on && Nat.is_lt(made, 10n), coal, sand, P, e, made, progress, turn, outs, w, sc, fine))
        case M.Belt{+load, +low, +nap}:
          moved_weak(P, e, KBelt{}, w, loadv(load), 1n+loadv(load), M.Moved{M.Belt{load, low, nap}, w},
            A.le_succ(loadv(load)), moved_stay(P, e, M.Belt{load, low, nap}, w, sc, fine))
        case M.Still{}:
          moved_weak(P, e, KStill{}, w, 0n, 1n, M.Moved{M.Still{}, w}, A.le_succ(0n),
            moved_stay(P, e, M.Still{}, w, sc, fine))


# ---- Where coal can go: along belt exits from the coal port ----

# The cell a belt part hands its items to.
def nxt(p: Maybe<&2, M.Part>) -> Maybe<&2, Nat>:
  match p:
    case Some{M.Track{speed, M.Into{k, side}, aligned}}:
      Some{k}
    case o:
      None{}

# g steps along the exits from m.
def walk(g: Nat, +P: +List<M.Part>, m: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match g m:
    case 0n m:
      m
    case 1n+h None{}:
      None{}
    case 1n+h Some{i}:
      walk(h, P, nxt(List.get(&2, M.Part, P, i)))

def Reach(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat) -> Data:
  Sigma<&2, &2, Nat, g => {walk(g, P, port) == Some{j} : Maybe<&2, Nat>}>

def walk_none(g: Nat, +P: +List<M.Part>) -> {walk(g, P, None{}) == None{} : Maybe<&2, Nat>}:
  match g:
    case 0n:
      {==}
    case 1n+h:
      {==}

def isnone(m: Maybe<&2, Nat>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{x}:
      False{}

def none_some(-j: Nat, e: {None{} == Some{j} : Maybe<&2, Nat>}) -> Empty:
  A.true_false(Equal.cong(Maybe<&2, Nat>, Bool, m => isnone(m), None{}, Some{j}, e))

def some_nat(+x: Nat, -y: Nat, e: {Some{x} == Some{y} : Maybe<&2, Nat>}) -> {x == y : Nat}:
  %e : {x == Maybe.default(&2, Nat, _, x) : Nat}
  {==}

# One more step from j, when j hands on to k.
def walk_snoc(g: Nat, +P: +List<M.Part>, m: Maybe<&2, Nat>, +j: Nat, +k: Nat,
  e: {walk(g, P, m) == Some{j} : Maybe<&2, Nat>}, n: {nxt(List.get(&2, M.Part, P, j)) == Some{k} : Maybe<&2, Nat>}) ->
    {walk(1n+g, P, m) == Some{k} : Maybe<&2, Nat>}:
  match g m:
    case 0n None{}:
      Empty.absurd({None{} == Some{k} : Maybe<&2, Nat>}, none_some(j, e))
    case 0n Some{+i}:
      %Equal.sym(Nat, i, j, some_nat(i, j, e)) : {nxt(List.get(&2, M.Part, P, _)) == Some{k} : Maybe<&2, Nat>}
      n
    case 1n+h None{}:
      Empty.absurd({None{} == Some{k} : Maybe<&2, Nat>}, none_some(j, e))
    case 1n+h Some{+i}:
      walk_snoc(h, P, nxt(List.get(&2, M.Part, P, i)), j, k, e, n)

def reach_next(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat, +k: Nat, r: Reach(P, port, j),
  n: {nxt(List.get(&2, M.Part, P, j)) == Some{k} : Maybe<&2, Nat>}) -> Reach(P, port, k):
  (+g, e) = r
  (1n+g, walk_snoc(g, P, port, j, k, e, n))

# Two cells where the walk stops are the same cell.
def walk_uniq(g: Nat, h: Nat, +P: +List<M.Part>, m: Maybe<&2, Nat>, +x: Nat, +y: Nat,
  ex: {walk(g, P, m) == Some{x} : Maybe<&2, Nat>}, ey: {walk(h, P, m) == Some{y} : Maybe<&2, Nat>},
  sx: {nxt(List.get(&2, M.Part, P, x)) == None{} : Maybe<&2, Nat>},
  sy: {nxt(List.get(&2, M.Part, P, y)) == None{} : Maybe<&2, Nat>}) -> {x == y : Nat}:
  match g h m:
    case 0n 0n None{}:
      Empty.absurd({x == y : Nat}, none_some(x, ex))
    case 0n 0n Some{+i}:
      Equal.trans(Nat, x, i, y, Equal.sym(Nat, i, x, some_nat(i, x, ex)), some_nat(i, y, ey))
    case 0n 1n+b None{}:
      Empty.absurd({x == y : Nat}, none_some(x, ex))
    case 0n 1n+b Some{+i}:
      Empty.absurd({x == y : Nat}, none_some(y,
        (%walk_none(b, P) : {_ == Some{y} : Maybe<&2, Nat>}
         %sx : {walk(b, P, _) == Some{y} : Maybe<&2, Nat>}
         %some_nat(i, x, ex) : {walk(b, P, nxt(List.get(&2, M.Part, P, _))) == Some{y} : Maybe<&2, Nat>}
         ey)))
    case 1n+a 0n None{}:
      Empty.absurd({x == y : Nat}, none_some(y, ey))
    case 1n+a 0n Some{+i}:
      Empty.absurd({x == y : Nat}, none_some(x,
        (%walk_none(a, P) : {_ == Some{x} : Maybe<&2, Nat>}
         %sy : {walk(a, P, _) == Some{x} : Maybe<&2, Nat>}
         %some_nat(i, y, ey) : {walk(a, P, nxt(List.get(&2, M.Part, P, _))) == Some{x} : Maybe<&2, Nat>}
         ex)))
    case 1n+a 1n+b None{}:
      Empty.absurd({x == y : Nat}, none_some(x, ex))
    case 1n+a 1n+b Some{+i}:
      walk_uniq(a, b, P, nxt(List.get(&2, M.Part, P, i)), x, y, ex, ey, sx, sy)

def reach_uniq(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +x: Nat, +y: Nat, rx: Reach(P, port, x),
  ry: Reach(P, port, y), sx: {nxt(List.get(&2, M.Part, P, x)) == None{} : Maybe<&2, Nat>},
  sy: {nxt(List.get(&2, M.Part, P, y)) == None{} : Maybe<&2, Nat>}) -> {x == y : Nat}:
  (+g, ex) = rx
  (+h, ey) = ry
  walk_uniq(g, h, P, port, x, y, ex, ey, sx, sy)

# ---- Which cells hold coal ----

def is_coal(i: M.Item) -> Bool:
  match i:
    case M.Coal{}:
      True{}
    case o:
      False{}

def pos(n: Nat) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n+k:
      True{}

def holdsl(l: M.Load) -> Bool:
  match l:
    case M.Empty{}:
      False{}
    case M.One{a, p}:
      is_coal(a)
    case M.Two{a, p, b, q}:
      is_coal(a) || is_coal(b)
    case M.Three{a, p, b, q, c, r}:
      is_coal(a) || (is_coal(b) || is_coal(c))

def holds(c: M.Cell) -> Bool:
  match c:
    case M.Belt{load, low, nap}:
      holdsl(load)
    case M.Smelt{coal, sand, made, progress, turn}:
      pos(coal)
    case M.Still{}:
      False{}

def TB(b: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat) -> Data:
  match b:
    case True{}:
      Reach(P, port, j)
    case False{}:
      Unit

# Every cell holding coal, from index j on, lies on the walk from the coal port.
def TL(+P: +List<M.Part>, +port: Maybe<&2, Nat>, cells: +List<M.Cell>, +j: Nat) -> Data:
  match cells:
    case Nil{}:
      Unit
    case Con{c, t}:
      M.Both(TB(holds(c), P, port, j), TL(P, port, t, 1n+j))

def Taint(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +cells: +List<M.Cell>) -> Data:
  TL(P, port, cells, 0n)

def use_tb(b: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat, e: M.Yes(b), t: TB(b, P, port, j)) ->
    Reach(P, port, j):
  match b:
    case True{}:
      t
    case False{}:
      Empty.absurd(Reach(P, port, j), A.false_true(e))

def mk_tb(b: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat, f: M.Yes(b) -> Reach(P, port, j)) ->
    TB(b, P, port, j):
  match b:
    case True{}:
      f({==})
    case False{}:
      Unit{}

def or_split(a: Bool, -b: Bool, e: M.Yes(a || b)) -> M.Yes(a) | M.Yes(b):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{e}

def tl_get(cells: +List<M.Cell>, i: Nat, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat, +c: M.Cell,
  g: {List.get(&2, M.Cell, cells, i) == Some{c} : Maybe<&2, M.Cell>}, t: TL(P, port, cells, j)) ->
    TB(holds(c), P, port, Nat.add(j, i)):
  match cells i:
    case Nil{} _:
      Empty.absurd(TB(holds(c), P, port, Nat.add(j, i)), none_cell(c, g))
    case Con{+h, +r} 0n:
      (th, tr) = t
      %Equal.sym(Nat, Nat.add(j, 0n), j, A.add_zero(j)) : TB(holds(c), P, port, _)
      %some_cell(h, c, g) : TB(holds(_), P, port, j)
      th
    case Con{+h, +r} 1n+p:
      (th, tr) = t
      %Equal.sym(Nat, Nat.add(j, 1n+p), 1n+Nat.add(j, p), A.add_succ(j, p)) : TB(holds(c), P, port, _)
      tl_get(r, p, P, port, 1n+j, c, g, tr)

def tl_set(cells: +List<M.Cell>, i: Nat, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat, +x: M.Cell,
  t: TL(P, port, cells, j), hx: TB(holds(x), P, port, Nat.add(j, i))) ->
    TL(P, port, List.set(&2, M.Cell, cells, i, x), j):
  match cells i:
    case Nil{} _:
      Unit{}
    case Con{+h, +r} 0n:
      (th, tr) = t
      ((%A.add_zero(j) : TB(holds(x), P, port, _); hx), tr)
    case Con{+h, +r} 1n+p:
      (th, tr) = t
      (th, tl_set(r, p, P, port, 1n+j, x, tr, (%A.add_succ(j, p) :
        TB(holds(x), P, port, _); hx)))

# Reading and writing the taint at index i.
def taint_at(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +cells: +List<M.Cell>, +i: Nat, +c: M.Cell,
  g: {List.get(&2, M.Cell, cells, i) == Some{c} : Maybe<&2, M.Cell>}, t: Taint(P, port, cells), h: M.Yes(holds(c))) ->
    Reach(P, port, i):
  use_tb(holds(c), P, port, i, h, tl_get(cells, i, P, port, 0n, c, g, t))

def taint_put(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +cells: +List<M.Cell>, +i: Nat, +x: M.Cell,
  t: Taint(P, port, cells), hx: M.Yes(holds(x)) -> Reach(P, port, i)) ->
    Taint(P, port, List.set(&2, M.Cell, cells, i, x)):
  tl_set(cells, i, P, port, 0n, x, t, mk_tb(holds(x), P, port, i, hx))

# ---- Each smelter index, counted in an update order ----

def ow.if(b: Bool, +P: +List<M.Part>, x: Nat) -> Nat:
  match b:
    case True{}:
      bump(List.get(&2, M.Part, P, x))
    case False{}:
      0n

def ow(+P: +List<M.Part>, +o: Nat, +x: Nat) -> Nat:
  ow.if(Nat.is_eq(x, o), P, x)

def occ(+P: +List<M.Part>, +o: Nat, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, t}:
      Nat.add(ow(P, o, x), occ(P, o, t))

def ow_zero.if(b: Bool, +P: +List<M.Part>, +x: Nat, z: {bump(List.get(&2, M.Part, P, x)) == 0n : Nat}) ->
    {ow.if(b, P, x) == 0n : Nat}:
  match b:
    case True{}:
      z
    case False{}:
      {==}

def ow_zero(+P: +List<M.Part>, +o: Nat, +x: Nat, z: {bump(List.get(&2, M.Part, P, x)) == 0n : Nat}) ->
    {ow(P, o, x) == 0n : Nat}:
  ow_zero.if(Nat.is_eq(x, o), P, x, z)

def occ_append(+P: +List<M.Part>, +o: Nat, xs: +List<Nat>, +ys: +List<Nat>) ->
    {occ(P, o, List.append(&2, Nat, xs, ys)) == Nat.add(occ(P, o, xs), occ(P, o, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %Equal.sym(Nat, Nat.add(Nat.add(ow(P, o, h), occ(P, o, t)), occ(P, o, ys)),
        Nat.add(ow(P, o, h), Nat.add(occ(P, o, t), occ(P, o, ys))),
        A.add_assoc(ow(P, o, h), occ(P, o, t), occ(P, o, ys))) :
        {Nat.add(ow(P, o, h), occ(P, o, List.append(&2, Nat, t, ys))) == _ : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(ow(P, o, h), z),
        occ(P, o, List.append(&2, Nat, t, ys)), Nat.add(occ(P, o, t), occ(P, o, ys)), occ_append(P, o, t, ys))

def occ_rev(+P: +List<M.Part>, +o: Nat, xs: +List<Nat>, +acc: +List<Nat>) ->
    {occ(P, o, List.reverse.go(&2, Nat, xs, acc)) == Nat.add(occ(P, o, xs), occ(P, o, acc)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %Equal.sym(Nat, occ(P, o, List.reverse.go(&2, Nat, t, h <> acc)),
        Nat.add(occ(P, o, t), occ(P, o, h <> acc)), occ_rev(P, o, t, h <> acc)) :
        {_ == Nat.add(Nat.add(ow(P, o, h), occ(P, o, t)), occ(P, o, acc)) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.add(ow(P, o, h), occ(P, o, t)), occ(P, o, acc)),
        Nat.add(ow(P, o, h), Nat.add(occ(P, o, t), occ(P, o, acc))),
        A.add_assoc(ow(P, o, h), occ(P, o, t), occ(P, o, acc))) :
        {Nat.add(occ(P, o, t), Nat.add(ow(P, o, h), occ(P, o, acc))) == _ : Nat}
      A.add_left_comm(occ(P, o, t), ow(P, o, h), occ(P, o, acc))

def occ_swap_go(+P: +List<M.Part>, +o: Nat, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) ->
    {occ(P, o, M.swap.go(t, h, acc)) ==
     Nat.add(ow(P, o, h), Nat.add(occ(P, o, t), occ(P, o, acc))) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, z => Nat.add(ow(P, o, h), z),
        occ(P, o, List.reverse.go(&2, Nat, acc, Nil{})), occ(P, o, acc),
        Equal.trans(Nat, occ(P, o, List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(occ(P, o, acc), 0n),
          occ(P, o, acc), occ_rev(P, o, acc, Nil{}), A.add_zero(occ(P, o, acc))))
    case Con{+x, +r}:
      Equal.trans(Nat, occ(P, o, M.swap.go(r, x, h <> acc)),
        Nat.add(ow(P, o, x), Nat.add(occ(P, o, r),
          Nat.add(ow(P, o, h), occ(P, o, acc)))),
        Nat.add(ow(P, o, h), Nat.add(Nat.add(ow(P, o, x),
          occ(P, o, r)), occ(P, o, acc))),
        occ_swap_go(P, o, r, x, h <> acc),
        perm4(ow(P, o, x), occ(P, o, r), ow(P, o, h), occ(P, o, acc)))

# Moving the last entry to the front keeps the count.
def occ_swap(+P: +List<M.Part>, +o: Nat, todo: +List<Nat>) -> {occ(P, o, M.swap(todo)) == occ(P, o, todo) : Nat}:
  match todo:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, occ(P, o, M.swap.go(t, h, Nil{})),
        Nat.add(ow(P, o, h), Nat.add(occ(P, o, t), 0n)), occ(P, o, h <> t),
        occ_swap_go(P, o, t, h, Nil{}),
        Equal.cong(Nat, Nat, z => Nat.add(ow(P, o, h), z), Nat.add(occ(P, o, t), 0n),
          occ(P, o, t), A.add_zero(occ(P, o, t))))

def occ_wake(woke: Bool, +P: +List<M.Part>, +o: Nat, +i: Nat, +todo: +List<Nat>,
  z: M.Yes(woke) -> {bump(List.get(&2, M.Part, P, i)) == 0n : Nat}) ->
    {occ(P, o, M.wake(woke, i, todo)) == occ(P, o, todo) : Nat}:
  match woke:
    case True{}:
      Equal.trans(Nat, occ(P, o, List.append(&2, Nat, todo, [i])),
        Nat.add(occ(P, o, todo), Nat.add(ow(P, o, i), 0n)), occ(P, o, todo),
        occ_append(P, o, todo, [i]),
        (%Equal.sym(Nat, ow(P, o, i), 0n, ow_zero(P, o, i, z({==}))) :
          {Nat.add(occ(P, o, todo), Nat.add(_, 0n)) == occ(P, o, todo) : Nat}
         A.add_zero(occ(P, o, todo))))
    case False{}:
      {==}

def kinds_put(+cells: +List<M.Cell>, +P: +List<M.Part>, +i: Nat, +c: M.Cell, -k0: Sort,
  +fk: {ckinds(cells) == pkinds(P) : +List<Sort>}, kc: {kind(c) == k0 : Sort},
  ek: {List.get(&2, Sort, pkinds(P), i) == Some{k0} : Maybe<&2, Sort>}) ->
    {ckinds(List.set(&2, M.Cell, cells, i, c)) == pkinds(P) : +List<Sort>}:
  Equal.trans(+List<Sort>, ckinds(List.set(&2, M.Cell, cells, i, c)), ckinds(cells), pkinds(P),
    sorts_set(cells, i, c,
      (%Equal.sym(+List<Sort>, ckinds(cells), pkinds(P), fk) :
         {List.get(&2, Sort, _, i) == Some{kind(c)} : Maybe<&2, Sort>}
       %Equal.sym(Sort, kind(c), k0, kc) : {List.get(&2, Sort, pkinds(P), i) == Some{_} : Maybe<&2, Sort>}
       ek)),
    fk)

# ---- The smelters of an order, in order ----

def ofl.if(b: Nat, +x: Nat, r: +List<Nat>) -> +List<Nat>:
  match b:
    case 0n:
      r
    case 1n+k:
      x <> r

def ofl(+P: +List<M.Part>, xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{+x, t}:
      ofl.if(bump(List.get(&2, M.Part, P, x)), x, ofl(P, t))

def P_bit(b: Bool) -> Nat:
  match b:
    case True{}:
      1n
    case False{}:
      0n

def eqb(+x: Nat, +o: Nat) -> Nat:
  P_bit(Nat.is_eq(x, o))

def cnt(+o: Nat, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{+x, t}:
      Nat.add(eqb(x, o), cnt(o, t))

def bump01(p: Maybe<&2, M.Part>) -> {bump(p) == 0n : Nat} | {bump(p) == 1n : Nat}:
  match p:
    case None{}:
      Inl{{==}}
    case Some{M.Track{speed, exit, aligned}}:
      Inl{{==}}
    case Some{M.Oven{on, gain, full, outs}}:
      Inr{{==}}
    case Some{M.Fixed{}}:
      Inl{{==}}

def ow_cnt0(c: Bool, +P: +List<M.Part>, +x: Nat, +r: Nat, z: {bump(List.get(&2, M.Part, P, x)) == 0n : Nat}) ->
    {Nat.add(ow.if(c, P, x), r) == r : Nat}:
  match c:
    case True{}:
      %Equal.sym(Nat, bump(List.get(&2, M.Part, P, x)), 0n, z) : {Nat.add(_, r) == r : Nat}
      {==}
    case False{}:
      {==}

def ow_cnt1(c: Bool, +P: +List<M.Part>, +x: Nat, +r: Nat, z: {bump(List.get(&2, M.Part, P, x)) == 1n : Nat}) ->
    {Nat.add(ow.if(c, P, x), r) == Nat.add(P_bit(c), r) : Nat}:
  match c:
    case True{}:
      %Equal.sym(Nat, bump(List.get(&2, M.Part, P, x)), 1n, z) : {Nat.add(_, r) == 1n+r : Nat}
      {==}
    case False{}:
      {==}

def occ_step(+P: +List<M.Part>, +o: Nat, +x: Nat, +t: +List<Nat>,
  d: {bump(List.get(&2, M.Part, P, x)) == 0n : Nat} | {bump(List.get(&2, M.Part, P, x)) == 1n : Nat}) ->
    {Nat.add(ow(P, o, x), cnt(o, ofl(P, t))) == cnt(o, ofl(P, x <> t)) : Nat}:
  match d:
    case Inl{+z}:
      %Equal.sym(Nat, bump(List.get(&2, M.Part, P, x)), 0n, z) : {Nat.add(ow(P, o, x), cnt(o, ofl(P, t))) == cnt(o, ofl.if(_, x, ofl(P, t))) : Nat}
      ow_cnt0(Nat.is_eq(x, o), P, x, cnt(o, ofl(P, t)), z)
    case Inr{+z}:
      %Equal.sym(Nat, bump(List.get(&2, M.Part, P, x)), 1n, z) : {Nat.add(ow(P, o, x), cnt(o, ofl(P, t))) == cnt(o, ofl.if(_, x, ofl(P, t))) : Nat}
      ow_cnt1(Nat.is_eq(x, o), P, x, cnt(o, ofl(P, t)), z)

# Counting o in the order is counting it among the order's smelters.
def occ_ofl(+P: +List<M.Part>, +o: Nat, xs: +List<Nat>) -> {occ(P, o, xs) == cnt(o, ofl(P, xs)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +t}:
      Equal.trans(Nat, Nat.add(ow(P, o, x), occ(P, o, t)), Nat.add(ow(P, o, x), cnt(o, ofl(P, t))),
        cnt(o, ofl(P, x <> t)),
        Equal.cong(Nat, Nat, z => Nat.add(ow(P, o, x), z), occ(P, o, t), cnt(o, ofl(P, t)), occ_ofl(P, o, t)),
        occ_step(P, o, x, t, bump01(List.get(&2, M.Part, P, x))))

def occ_same(+P: +List<M.Part>, +o: Nat, +xs: +List<Nat>, +ys: +List<Nat>,
  e: {ofl(P, xs) == ofl(P, ys) : +List<Nat>}) -> {occ(P, o, xs) == occ(P, o, ys) : Nat}:
  Equal.trans(Nat, occ(P, o, xs), cnt(o, ofl(P, xs)), occ(P, o, ys), occ_ofl(P, o, xs),
    Equal.trans(Nat, cnt(o, ofl(P, xs)), cnt(o, ofl(P, ys)), occ(P, o, ys),
      Equal.cong(+List<Nat>, Nat, z => cnt(o, z), ofl(P, xs), ofl(P, ys), e),
      Equal.sym(Nat, occ(P, o, ys), cnt(o, ofl(P, ys)), occ_ofl(P, o, ys))))

def ofl_snoc(+P: +List<M.Part>, +i: Nat, todo: +List<Nat>, +z: {bump(List.get(&2, M.Part, P, i)) == 0n : Nat}) ->
    {ofl(P, List.append(&2, Nat, todo, [i])) == ofl(P, todo) : +List<Nat>}:
  match todo:
    case Nil{}:
      %Equal.sym(Nat, bump(List.get(&2, M.Part, P, i)), 0n, z) : {ofl.if(_, i, Nil{}) == Nil{} : +List<Nat>}
      {==}
    case Con{+x, +t}:
      Equal.cong(+List<Nat>, +List<Nat>, r => ofl.if(bump(List.get(&2, M.Part, P, x)), x, r),
        ofl(P, List.append(&2, Nat, t, [i])), ofl(P, t), ofl_snoc(P, i, t, z))

def ofl_wake(woke: Bool, +P: +List<M.Part>, +i: Nat, todo: +List<Nat>,
  z: M.Yes(woke) -> {bump(List.get(&2, M.Part, P, i)) == 0n : Nat}) ->
    {ofl(P, M.wake(woke, i, todo)) == ofl(P, todo) : +List<Nat>}:
  match woke:
    case True{}:
      ofl_snoc(P, i, todo, z({==}))
    case False{}:
      {==}

# ---- Coal through one cell update ----

def wc(w: M.Work) -> +List<M.Cell>:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      cells

def wd(w: M.Work) -> +List<Nat>:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      done

def wq(w: M.Work) -> +List<Nat>:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      todo

def CIn(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +w: M.Work) -> Data:
  M.Both(Taint(P, port, wc(w)), {ckinds(wc(w)) == pkinds(P) : +List<Sort>})

# v after w: coal still on the walk, sorts kept, done kept, the same smelters queued.
def CoalW(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +w: M.Work, +v: M.Work) -> Data:
  M.Both(CIn(P, port, v), M.Both({wd(v) == wd(w) : +List<Nat>}, {ofl(P, wq(v)) == ofl(P, wq(w)) : +List<Nat>}))

def CoalOff(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +w: M.Work, ov: Maybe<&2, M.Work>) -> Data:
  match ov:
    case None{}:
      Unit
    case Some{+v}:
      CoalW(P, port, w, v)

def coalw_refl(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +w: M.Work, ci: CIn(P, port, w)) ->
    CoalW(P, port, w, w):
  (ci, ({==}, {==}))

def coalw_trans(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +w: M.Work, +v: M.Work, +u: M.Work,
  a: CoalW(P, port, w, v), b: CoalW(P, port, v, u)) -> CoalW(P, port, w, u):
  (ca, ra) = a
  (da, qa) = ra
  (cb, rb) = b
  (db, qb) = rb
  (cb, (Equal.trans(+List<Nat>, wd(u), wd(v), wd(w), db, da),
    Equal.trans(+List<Nat>, ofl(P, wq(u)), ofl(P, wq(v)), ofl(P, wq(w)), qb, qa)))

def cin_of(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +w: M.Work, +v: M.Work, a: CoalW(P, port, w, v)) ->
    CIn(P, port, v):
  (ca, ra) = a
  ca

def tb_any(b: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat, r: Reach(P, port, j)) -> TB(b, P, port, j):
  match b:
    case True{}:
      r
    case False{}:
      Unit{}

def tb_or(x: Bool, y: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat, a: TB(x, P, port, j),
  b: TB(y, P, port, j)) -> TB(x || y, P, port, j):
  match x:
    case True{}:
      a
    case False{}:
      b

def tb_l(x: Bool, -y: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat, h: TB(x || y, P, port, j)) ->
    TB(x, P, port, j):
  match x:
    case True{}:
      h
    case False{}:
      Unit{}

def tb_r(x: Bool, y: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat, h: TB(x || y, P, port, j)) ->
    TB(y, P, port, j):
  match x:
    case True{}:
      tb_any(y, P, port, j, h)
    case False{}:
      h

def imp(a: Bool, b: Bool) -> Bool:
  match a:
    case True{}:
      b
    case False{}:
      True{}

def imp_use(a: Bool, -b: Bool, i: M.Yes(imp(a, b)), x: M.Yes(a)) -> M.Yes(b):
  match a:
    case True{}:
      i
    case False{}:
      Empty.absurd(M.Yes(b), A.false_true(x))

def imp_refl(a: Bool) -> M.Yes(imp(a, a)):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def imp_assoc(x: Bool, y: Bool, z: Bool) -> M.Yes(imp(x || (y || z), (x || y) || z)):
  match x y:
    case True{} _:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      imp_refl(z)

def imp_true(x: Bool) -> M.Yes(imp(True{}, x || True{})):
  match x:
    case True{}:
      {==}
    case False{}:
      {==}

def imp_false(x: Bool) -> M.Yes(imp(x, x || False{})):
  match x:
    case True{}:
      {==}
    case False{}:
      {==}

# A received item: the sort is kept, and coal in the new cell was there or is the item.
def RecvH(+c: M.Cell, +item: M.Item, got: Maybe<&2, M.Cell>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+c2}:
      M.Both({kind(c2) == kind(c) : Sort}, M.Yes(imp(holds(c2), holds(c) || is_coal(item))))

def belt_recv(free: Bool, load: M.Load, +item: M.Item, +y: U32, +low: U32, +nap: Nat) ->
    RecvH(M.Belt{load, low, nap}, item, M.enter(free, load, item, y, low)):
  match free:
    case False{}:
      Unit{}
    case True{}:
      match load:
        case M.Empty{}:
          ({==}, imp_refl(is_coal(item)))
        case M.One{+a, +p}:
          ({==}, imp_refl(is_coal(a) || is_coal(item)))
        case M.Two{+a, +p, +b, +q}:
          ({==}, imp_assoc(is_coal(a), is_coal(b), is_coal(item)))
        case M.Three{a, p, b, q, c, r}:
          Unit{}

def coal_recv(room: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat) ->
    RecvH(M.Smelt{coal, sand, made, progress, turn}, M.Coal{}, M.add_coal(room, coal, sand, made, progress, turn)):
  match room:
    case True{}:
      ({==}, imp_true(pos(coal)))
    case False{}:
      Unit{}

def sand_recv(room: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat) ->
    RecvH(M.Smelt{coal, sand, made, progress, turn}, M.Sand{}, M.add_sand(room, coal, sand, made, progress, turn)):
  match room:
    case True{}:
      ({==}, imp_false(pos(coal)))
    case False{}:
      Unit{}

def recv_h(c: M.Cell, +side: Bool, +item: M.Item) -> RecvH(c, item, M.receive(c, side, item)):
  match c:
    case M.Belt{+load, +low, +nap}:
      belt_recv(M.open(low, side), load, item, M.entry(side), low, nap)
    case M.Smelt{+coal, +sand, +made, +progress, +turn}:
      match item:
        case M.Coal{}:
          coal_recv(Nat.is_lt(coal, 10n), coal, sand, made, progress, turn)
        case M.Sand{}:
          sand_recv(Nat.is_lt(sand, 10n), coal, sand, made, progress, turn)
        case M.Silicon{}:
          Unit{}
    case M.Still{}:
      Unit{}

def recv_pick(+P: +List<M.Part>, +port: Maybe<&2, Nat>,
  +cells: +List<M.Cell>, +k: Nat, +c: M.Cell, +item: M.Item, d: M.Yes(holds(c)) | M.Yes(is_coal(item)),
  g: {List.get(&2, M.Cell, cells, k) == Some{c} : Maybe<&2, M.Cell>}, t: Taint(P, port, cells),
  src: TB(is_coal(item), P, port, k)) -> Reach(P, port, k):
  match d:
    case Inl{hc}:
      taint_at(P, port, cells, k, c, g, t, hc)
    case Inr{hi}:
      use_tb(is_coal(item), P, port, k, hi, src)

def stored_c(got: Maybe<&2, M.Cell>, +woke: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +k: Nat,
  +item: M.Item, +c: M.Cell, +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat,
  +wrong: Bool, +lost: Bool, +ew: {M.asleep(c) == woke : Bool}, rh: RecvH(c, item, got),
  +g: {List.get(&2, M.Cell, cells, k) == Some{c} : Maybe<&2, M.Cell>},
  ci: CIn(P, port, M.Work{cells, done, todo, sold, wrong, lost}), +src: TB(is_coal(item), P, port, k)) ->
    CoalOff(P, port, M.Work{cells, done, todo, sold, wrong, lost},
      M.stored(got, woke, k, M.Work{cells, done, todo, sold, wrong, lost})):
  match got:
    case None{}:
      Unit{}
    case Some{+c2}:
      (kc2, +im) = rh
      (+t, +fk) = ci
      ((taint_put(P, port, cells, k, c2, t,
          h => recv_pick(P, port, cells, k, c, item,
            or_split(holds(c), is_coal(item), imp_use(holds(c2), holds(c) || is_coal(item), im, h)), g, t, src)),
        kinds_put(cells, P, k, c2, kind(c), fk, kc2, sort_at(cells, pkinds(P), k, c, g, fk))),
       ({==}, ofl_wake(woke, P, k, todo, yw => belt_zero(P, cells, k, c, woke, g, fk, ew, yw))))

def hand_c(target: Maybe<&2, M.Cell>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +k: Nat, +side: Bool,
  +item: M.Item, +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool,
  +lost: Bool, +g: {List.get(&2, M.Cell, cells, k) == target : Maybe<&2, M.Cell>},
  ci: CIn(P, port, M.Work{cells, done, todo, sold, wrong, lost}), src: TB(is_coal(item), P, port, k)) ->
    CoalOff(P, port, M.Work{cells, done, todo, sold, wrong, lost},
      M.hand(target, k, side, item, M.Work{cells, done, todo, sold, wrong, lost})):
  match target:
    case None{}:
      Unit{}
    case Some{+c}:
      stored_c(M.receive(c, side, item), M.asleep(c), P, port, k, item, c, cells, done, todo, sold, wrong, lost,
        {==}, recv_h(c, side, item), g, ci, src)

def ship_c(+P: +List<M.Part>, +port: Maybe<&2, Nat>, item: M.Item, w: M.Work, ci: CIn(P, port, w)) ->
    CoalOff(P, port, w, Some{M.ship(item, w)}):
  match item w:
    case M.Silicon{} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (ci, ({==}, {==}))
    case M.Coal{} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (ci, ({==}, {==}))
    case M.Sand{} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (ci, ({==}, {==}))

# Coal offered through an exit lands on the walk.
def ExitS(+P: +List<M.Part>, +port: Maybe<&2, Nat>, exit: M.Exit, +b: Bool) -> Data:
  match exit:
    case M.Into{+k, side}:
      TB(b, P, port, k)
    case o:
      Unit

def offer_c(+P: +List<M.Part>, +port: Maybe<&2, Nat>, exit: M.Exit, +item: M.Item, w: M.Work,
  ci: CIn(P, port, w), src: ExitS(P, port, exit, is_coal(item))) -> CoalOff(P, port, w, M.offer(exit, item, w)):
  match exit:
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      ship_c(P, port, item, w, ci)
    case M.Into{+k, +side}:
      match w:
        case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          hand_c(List.get(&2, M.Cell, cells, k), P, port, k, side, item, cells, done, todo, sold, wrong, lost,
            {==}, ci, src)

def exits_c(end: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +exit: M.Exit, +item: M.Item, +w: M.Work,
  ci: CIn(P, port, w), src: ExitS(P, port, exit, is_coal(item))) -> CoalOff(P, port, w, M.exits(end, exit, item, w)):
  match end:
    case True{}:
      offer_c(P, port, exit, item, w, ci, src)
    case False{}:
      Unit{}

# ---- Coal on belts ----

def CoalMoved(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +w: M.Work, r: M.Moved) -> Data:
  match r:
    case M.Moved{+c, +v}:
      M.Both(TB(holds(c), P, port, i), CoalW(P, port, w, v))

def moved_c_after(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +w: M.Work, +v: M.Work, r: M.Moved,
  cw: CoalW(P, port, w, v), cm: CoalMoved(P, port, i, v, r)) -> CoalMoved(P, port, i, w, r):
  match r:
    case M.Moved{+c, +u}:
      (h, cu) = cm
      (h, coalw_trans(P, port, w, v, u, cw, cu))

def ExitN(+P: +List<M.Part>, exit: M.Exit, +i: Nat) -> Data:
  match exit:
    case M.Into{+k, side}:
      {nxt(List.get(&2, M.Part, P, i)) == Some{k} : Maybe<&2, Nat>}
    case o:
      Unit

def src_of(exit: M.Exit, b: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, h: TB(b, P, port, i),
  n: ExitN(P, exit, i)) -> ExitS(P, port, exit, b):
  match exit:
    case M.Into{+k, side}:
      match b:
        case True{}:
          reach_next(P, port, i, k, h, n)
        case False{}:
          Unit{}
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def one_go_c(left: Maybe<&2, M.Work>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +a: M.Item,
  +p: U32, +w: M.Work, off: CoalOff(P, port, w, left), ha: TB(is_coal(a), P, port, i), ci: CIn(P, port, w)) ->
    CoalMoved(P, port, i, w, M.one.go(left, a, p, w)):
  match left:
    case Some{+v}:
      (Unit{}, off)
    case None{}:
      (ha, coalw_refl(P, port, w, ci))

def move1_c(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +a: M.Item, +p: U32, +exit: M.Exit,
  +w: M.Work, +ha: TB(is_coal(a), P, port, i), nx: ExitN(P, exit, i), +ci: CIn(P, port, w)) ->
    CoalMoved(P, port, i, w, M.move1(a, p, exit, w)):
  one_go_c(M.leave(p, exit, a, w), P, port, i, a, p, w,
    exits_c(U32.is_le(M.one(), p), P, port, exit, a, w, ci, src_of(exit, is_coal(a), P, port, i, ha, nx)), ha, ci)

def two_go_c(left: Maybe<&2, M.Work>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +a: M.Item,
  +p: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work,
  off: CoalOff(P, port, w, left), ha: TB(is_coal(a), P, port, i), hb: TB(is_coal(b), P, port, i),
  nx: ExitN(P, exit, i), ci: CIn(P, port, w)) ->
    CoalMoved(P, port, i, w, M.two.go(left, a, p, b, q, speed, limit, exit, w)):
  match left:
    case Some{+v}:
      (+cv, rv) = off
      moved_c_after(P, port, i, w, v, M.move1(b, M.lead(q, speed, limit), exit, v), (cv, rv),
        move1_c(P, port, i, b, M.lead(q, speed, limit), exit, v, hb, nx, cv))
    case None{}:
      (tb_or(is_coal(a), is_coal(b), P, port, i, ha, hb), coalw_refl(P, port, w, ci))

def move2_c(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32,
  +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work, +ha: TB(is_coal(a), P, port, i),
  hb: TB(is_coal(b), P, port, i), +nx: ExitN(P, exit, i), +ci: CIn(P, port, w)) ->
    CoalMoved(P, port, i, w, M.move2(a, p, b, q, speed, limit, exit, w)):
  two_go_c(M.leave(p, exit, a, w), P, port, i, a, p, b, q, speed, limit, exit, w,
    exits_c(U32.is_le(M.one(), p), P, port, exit, a, w, ci, src_of(exit, is_coal(a), P, port, i, ha, nx)),
    ha, hb, nx, ci)

def three_go_c(left: Maybe<&2, M.Work>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +a: M.Item,
  +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work,
  off: CoalOff(P, port, w, left), ha: TB(is_coal(a), P, port, i), hb: TB(is_coal(b), P, port, i),
  hc: TB(is_coal(c), P, port, i), nx: ExitN(P, exit, i), ci: CIn(P, port, w)) ->
    CoalMoved(P, port, i, w, M.three.go(left, a, p, b, q, c, r, speed, limit, exit, w)):
  match left:
    case Some{+v}:
      (+cv, rv) = off
      moved_c_after(P, port, i, w, v, M.move2(b, M.lead(q, speed, limit), c, r, speed, limit, exit, v), (cv, rv),
        move2_c(P, port, i, b, M.lead(q, speed, limit), c, r, speed, limit, exit, v, hb, hc, nx, cv))
    case None{}:
      (tb_or(is_coal(a), is_coal(b) || is_coal(c), P, port, i, ha, tb_or(is_coal(b), is_coal(c), P, port, i, hb, hc)),
       coalw_refl(P, port, w, ci))

def move3_c(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32,
  +c: M.Item, +r: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work, +ha: TB(is_coal(a), P, port, i),
  hb: TB(is_coal(b), P, port, i), hc: TB(is_coal(c), P, port, i), +nx: ExitN(P, exit, i), +ci: CIn(P, port, w)) ->
    CoalMoved(P, port, i, w, M.move3(a, p, b, q, c, r, speed, limit, exit, w)):
  three_go_c(M.leave(p, exit, a, w), P, port, i, a, p, b, q, c, r, speed, limit, exit, w,
    exits_c(U32.is_le(M.one(), p), P, port, exit, a, w, ci, src_of(exit, is_coal(a), P, port, i, ha, nx)),
    ha, hb, hc, nx, ci)

def roll_c(load: M.Load, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +nap: Nat, +speed: U32,
  +exit: M.Exit, +limit: U32, +w: M.Work, +hl: TB(holdsl(load), P, port, i), nx: ExitN(P, exit, i),
  ci: CIn(P, port, w)) -> CoalMoved(P, port, i, w, M.roll(load, nap, speed, exit, limit, w)):
  match load:
    case M.Empty{}:
      (Unit{}, coalw_refl(P, port, w, ci))
    case M.One{+a, +p}:
      move1_c(P, port, i, a, M.lead(p, speed, limit), exit, w, hl, nx, ci)
    case M.Two{+a, +p, +b, +q}:
      move2_c(P, port, i, a, M.lead(p, speed, limit), b, q, speed, limit, exit, w,
        tb_l(is_coal(a), is_coal(b), P, port, i, hl), tb_r(is_coal(a), is_coal(b), P, port, i, hl), nx, ci)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      move3_c(P, port, i, a, M.lead(p, speed, limit), b, q, c, r, speed, limit, exit, w,
        tb_l(is_coal(a), is_coal(b) || is_coal(c), P, port, i, hl),
        tb_l(is_coal(b), is_coal(c), P, port, i, tb_r(is_coal(a), is_coal(b) || is_coal(c), P, port, i, hl)),
        tb_r(is_coal(b), is_coal(c), P, port, i, tb_r(is_coal(a), is_coal(b) || is_coal(c), P, port, i, hl)), nx, ci)

# ---- Coal at smelters: they only ever send silicon ----

def SentC(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +w: M.Work, s: Maybe<&2, M.Sent>) -> Data:
  match s:
    case None{}:
      Unit
    case Some{M.Sent{t, +v}}:
      CoalW(P, port, w, v)

def sil_src(exit: M.Exit, +P: +List<M.Part>, +port: Maybe<&2, Nat>) -> ExitS(P, port, exit, False{}):
  match exit:
    case M.Into{+k, side}:
      Unit{}
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def due_c(now: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +exit: M.Exit, +w: M.Work,
  ci: CIn(P, port, w)) -> CoalOff(P, port, w, M.due(now, exit, w)):
  match now:
    case True{}:
      offer_c(P, port, exit, M.Silicon{}, w, ci, sil_src(exit, P, port))
    case False{}:
      Unit{}

def try_c(sent: Maybe<&2, M.Work>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +k: Nat,
  -rest: Unit -> Maybe<&2, M.Sent>, +w: M.Work, off: CoalOff(P, port, w, sent),
  more: SentC(P, port, w, rest(Unit{}))) -> SentC(P, port, w, M.try(sent, k, rest)):
  match sent:
    case Some{+v}:
      off
    case None{}:
      more

def seek_c(outs: +List<M.Exit>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +k: Nat, +turn: Nat, +late: Bool,
  +w: M.Work, +ci: CIn(P, port, w)) -> SentC(P, port, w, M.seek(outs, k, turn, late, w)):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+x, +rest}:
      try_c(M.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, w), P, port, k,
        u => M.seek(rest, 1n+k, turn, late, w), w,
        due_c(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), P, port, x, w, ci),
        seek_c(rest, P, port, 1n+k, turn, late, w, ci))

def or_early_c(found: Maybe<&2, M.Sent>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +outs: +List<M.Exit>,
  +turn: Nat, +w: M.Work, f: SentC(P, port, w, found), ci: CIn(P, port, w)) ->
    SentC(P, port, w, M.or_early(found, outs, turn, w)):
  match found:
    case Some{M.Sent{+t, +v}}:
      f
    case None{}:
      seek_c(outs, P, port, 0n, turn, False{}, w, ci)

def unload_c(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +outs: +List<M.Exit>, +turn: Nat, +w: M.Work,
  +ci: CIn(P, port, w)) -> SentC(P, port, w, M.unload(outs, turn, w)):
  or_early_c(M.seek(outs, 0n, turn, True{}, w), P, port, outs, turn, w,
    seek_c(outs, P, port, 0n, turn, True{}, w, ci), ci)

def crafted_c(out: Maybe<&2, M.Sent>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +coal: Nat,
  +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: M.Work, so: SentC(P, port, w, out),
  hc: TB(pos(coal), P, port, i), ci: CIn(P, port, w)) ->
    CoalMoved(P, port, i, w, M.crafted(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{M.Sent{+t, +v}}:
      (hc, so)
    case None{}:
      (hc, coalw_refl(P, port, w, ci))

def heat_c(u: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +c: Nat, +s: Nat, +made: Nat,
  +p: U32, +full: U32, +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +ri: Reach(P, port, i), +ci: CIn(P, port, w)) ->
    CoalMoved(P, port, i, w, M.heat(u, c, s, made, p, full, turn, outs, w)):
  match u:
    case True{}:
      (ri, coalw_refl(P, port, w, ci))
    case False{}:
      crafted_c(M.unload(outs, turn, w), P, port, i, c, s, made, M.within((p - full : U32)), turn, w,
        unload_c(P, port, outs, turn, w, ci), tb_any(pos(c), P, port, i, ri), ci)

def cook_c(ready: Bool, coal: Nat, sand: Nat, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat,
  +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +outs: +List<M.Exit>, +w: M.Work,
  +ri: Reach(P, port, i), +ci: CIn(P, port, w)) ->
    CoalMoved(P, port, i, w, M.cook(ready, coal, sand, made, progress, turn, gain, full, outs, w)):
  match ready coal sand:
    case True{} 1n++c 2n++s:
      heat_c(U32.is_lt(M.rounded((progress + gain : U32)), full), P, port, i, c, s, made,
        M.rounded((progress + gain : U32)), full, turn, outs, w, ri, ci)
    case True{} 0n s:
      (Unit{}, coalw_refl(P, port, w, ci))
    case True{} 1n++c 0n:
      (ri, coalw_refl(P, port, w, ci))
    case True{} 1n++c 1n:
      (ri, coalw_refl(P, port, w, ci))
    case False{} c s:
      (tb_any(pos(c), P, port, i, ri), coalw_refl(P, port, w, ci))

def dumped_c(out: Maybe<&2, M.Sent>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +coal: Nat,
  +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +v: M.Work, +w: M.Work, so: SentC(P, port, v, out),
  hc: TB(pos(coal), P, port, i), cw: CoalW(P, port, w, v)) ->
    CoalMoved(P, port, i, w, M.dumped(out, coal, sand, made, progress, turn, v)):
  match out:
    case Some{M.Sent{+t, +u}}:
      (hc, coalw_trans(P, port, w, v, u, cw, so))
    case None{}:
      (hc, cw)

# Dumping keeps the coal count.
def dump_c(fire: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +outs: +List<M.Exit>, r: M.Moved,
  +w: M.Work, cm: CoalMoved(P, port, i, w, r)) -> CoalMoved(P, port, i, w, M.dump(fire, outs, r)):
  match fire:
    case False{}:
      cm
    case True{}:
      match r:
        case M.Moved{M.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +v}:
          (hc, +cw) = cm
          dumped_c(M.unload(outs, turn, v), P, port, i, coal, sand, made, progress, turn, v, w,
            unload_c(P, port, outs, turn, v, cin_of(P, port, w, v, cw)), hc, cw)
        case M.Moved{M.Smelt{+coal, +sand, 0n, +progress, +turn}, +v}:
          cm
        case M.Moved{M.Belt{+load, +low, +nap}, +v}:
          cm
        case M.Moved{M.Still{}, +v}:
          cm

def cook0_c(ready: Bool, fire: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +sand: Nat,
  +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +outs: +List<M.Exit>, +w: M.Work,
  ci: CIn(P, port, w)) ->
    CoalMoved(P, port, i, w, M.dump(fire, outs, M.cook(ready, 0n, sand, made, progress, turn, gain, full, outs, w))):
  match ready:
    case True{}:
      dump_c(fire, P, port, i, outs, M.Moved{M.Smelt{0n, sand, made, progress, turn}, w}, w,
        (Unit{}, coalw_refl(P, port, w, ci)))
    case False{}:
      dump_c(fire, P, port, i, outs, M.Moved{M.Smelt{0n, sand, made, progress, turn}, w}, w,
        (Unit{}, coalw_refl(P, port, w, ci)))

def exit_n(exit: M.Exit, +P: +List<M.Part>, +i: Nat, +speed: U32, +aligned: Bool,
  gp: {List.get(&2, M.Part, P, i) == Some{M.Track{speed, exit, aligned}} : Maybe<&2, M.Part>}) -> ExitN(P, exit, i):
  match exit:
    case M.Into{+k, +s}:
      Equal.cong(Maybe<&2, M.Part>, Maybe<&2, Nat>, p => nxt(p), List.get(&2, M.Part, P, i),
        Some{M.Track{speed, M.Into{k, s}, aligned}}, gp)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

# One update of the cell at i keeps coal on the walk.
def update_c(part: Maybe<&2, M.Part>, c: M.Cell, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat,
  +fire: Bool, +w: M.Work, gp: {List.get(&2, M.Part, P, i) == part : Maybe<&2, M.Part>},
  hc: TB(holds(c), P, port, i), ci: CIn(P, port, w)) -> CoalMoved(P, port, i, w, M.update(part, c, fire, w)):
  match part:
    case None{}:
      (hc, coalw_refl(P, port, w, ci))
    case Some{M.Fixed{}}:
      (hc, coalw_refl(P, port, w, ci))
    case Some{M.Track{+speed, +exit, +aligned}}:
      match c:
        case M.Belt{+load, +low, +nap}:
          match w:
            case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
              roll_c(load, P, port, i, nap, speed, exit, M.limit(aligned, exit, cells),
                M.Work{cells, done, todo, sold, wrong, lost}, hc, exit_n(exit, P, i, speed, aligned, gp), ci)
        case M.Smelt{+coal, +sand, +made, +progress, +turn}:
          (hc, coalw_refl(P, port, w, ci))
        case M.Still{}:
          (hc, coalw_refl(P, port, w, ci))
    case Some{M.Oven{+on, +gain, +full, +outs}}:
      match c:
        case M.Smelt{0n, +sand, +made, +progress, +turn}:
          cook0_c(on && Nat.is_lt(made, 10n), fire, P, port, i, sand, made, progress, turn, gain, full, outs, w, ci)
        case M.Smelt{1n++k, +sand, +made, +progress, +turn}:
          dump_c(fire, P, port, i, outs,
            M.cook(on && Nat.is_lt(made, 10n), 1n+k, sand, made, progress, turn, gain, full, outs, w), w,
            cook_c(on && Nat.is_lt(made, 10n), 1n+k, sand, P, port, i, made, progress, turn, gain, full, outs, w,
              hc, ci))
        case M.Belt{+load, +low, +nap}:
          (hc, coalw_refl(P, port, w, ci))
        case M.Still{}:
          (hc, coalw_refl(P, port, w, ci))

# ---- The potential grows only where a smelter holds coal ----

def posn(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+k:
      1n

def cookc(c: M.Cell) -> Nat:
  match c:
    case M.Smelt{coal, sand, made, progress, turn}:
      posn(coal)
    case o:
      0n

def cookb(p: Maybe<&2, M.Part>, c: M.Cell) -> Nat:
  match p:
    case Some{M.Oven{on, gain, full, outs}}:
      cookc(c)
    case o:
      0n

def cook0_ok(ready: Bool, fire: Bool, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +sand: Nat, +made: Nat,
  +progress: U32, +turn: Nat, +gain: U32, +full: U32, +outs: +List<M.Exit>, +w: M.Work,
  +sc: M.Yes(smallc(M.Smelt{0n, sand, made, progress, turn})), +fine: Fine(P, w)) ->
    MovedOk(P, e, KSmelt{}, w, sv(made, progress),
      M.dump(fire, outs, M.cook(ready, 0n, sand, made, progress, turn, gain, full, outs, w))):
  match ready:
    case True{}:
      dump_ok(fire, P, e, outs, M.Moved{M.Smelt{0n, sand, made, progress, turn}, w}, w, sv(made, progress),
        moved_stay(P, e, M.Smelt{0n, sand, made, progress, turn}, w, sc, fine))
    case False{}:
      dump_ok(fire, P, e, outs, M.Moved{M.Smelt{0n, sand, made, progress, turn}, w}, w, sv(made, progress),
        moved_stay(P, e, M.Smelt{0n, sand, made, progress, turn}, w, sc, fine))

def update2_ok(part: Maybe<&2, M.Part>, c: M.Cell, +P: +List<M.Part>, +e: Maybe<&2, Nat>, +fire: Bool, +w: M.Work,
  np: M.Yes(nomm(part)), sc: M.Yes(smallc(c)), +fine: Fine(P, w)) ->
    MovedOk(P, e, kind(c), w, Nat.add(cookb(part, c), cellv(c)), M.update(part, c, fire, w)):
  match part:
    case None{}:
      moved_stay(P, e, c, w, sc, fine)
    case Some{M.Fixed{}}:
      moved_stay(P, e, c, w, sc, fine)
    case Some{M.Track{+speed, +exit, +aligned}}:
      match c:
        case M.Belt{+load, +low, +nap}:
          match w:
            case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
              roll_ok(load, P, e, nap, speed, exit, M.limit(aligned, exit, cells),
                M.Work{cells, done, todo, sold, wrong, lost}, fine)
        case M.Smelt{+coal, +sand, +made, +progress, +turn}:
          moved_stay(P, e, M.Smelt{coal, sand, made, progress, turn}, w, sc, fine)
        case M.Still{}:
          moved_stay(P, e, M.Still{}, w, sc, fine)
    case Some{M.Oven{+on, +gain, +full, +outs}}:
      match c:
        case M.Smelt{0n, +sand, +made, +progress, +turn}:
          cook0_ok(on && Nat.is_lt(made, 10n), fire, P, e, sand, made, progress, turn, gain, full, outs, w, sc, fine)
        case M.Smelt{1n++k, +sand, +made, +progress, +turn}:
          +np2 = np
          %Equal.sym(U32, gain, 1, M.u32_sound(gain, 1, M.left(U32.is_eq(gain, 1), U32.is_eq(full, 40), np2))) :
            MovedOk(P, e, KSmelt{}, w, 1n+sv(made, progress), M.dump(fire, outs,
              M.cook(on && Nat.is_lt(made, 10n), 1n+k, sand, made, progress, turn, _, full, outs, w)))
          %Equal.sym(U32, full, 40, M.u32_sound(full, 40, M.right(U32.is_eq(gain, 1), U32.is_eq(full, 40), np2))) :
            MovedOk(P, e, KSmelt{}, w, 1n+sv(made, progress), M.dump(fire, outs,
              M.cook(on && Nat.is_lt(made, 10n), 1n+k, sand, made, progress, turn, 1, _, outs, w)))
          dump_ok(fire, P, e, outs,
            M.cook(on && Nat.is_lt(made, 10n), 1n+k, sand, made, progress, turn, 1, 40, outs, w),
            w, 1n+sv(made, progress),
            cook_ok(on && Nat.is_lt(made, 10n), 1n+k, sand, P, e, made, progress, turn, outs, w, sc, fine))
        case M.Belt{+load, +low, +nap}:
          moved_stay(P, e, M.Belt{load, low, nap}, w, sc, fine)
        case M.Still{}:
          moved_stay(P, e, M.Still{}, w, sc, fine)

# ---- One visit: potential, coal and the queue together ----

def SetOk(+P: +List<M.Part>, +i: Nat, +w0: M.Work, +base: Nat, +v: M.Work) -> Data:
  M.Both(Fine(P, v), Le(Mw(P, v, None{}), Nat.add(base, Mw(P, w0, Some{i}))))

def mw_put(+cells: +List<M.Cell>, +i: Nat, +c: M.Cell, +s: Nat) ->
    Le(Nat.add(phi(List.set(&2, M.Cell, cells, i, c)), s), Nat.add(cellv(c), Nat.add(pot(cells, Some{i}), s))):
  %A.add_assoc(cellv(c), pot(cells, Some{i}), s) : Le(Nat.add(phi(List.set(&2, M.Cell, cells, i, c)), s), _)
  A.add_le_add_r(phi(List.set(&2, M.Cell, cells, i, c)), Nat.add(cellv(c), pot(cells, Some{i})), s, pot_put(cells, i, c))

def requeue_ok(gone: Bool, +c: M.Cell, +i: Nat, +P: +List<M.Part>, v: M.Work, +w0: M.Work, -k0: Sort, +base: Nat,
  fv: Fine(P, v), kc: {kind(c) == k0 : Sort}, sc: M.Yes(smallc(c)),
  lm: Le(Nat.add(cellv(c), Mw(P, v, Some{i})), Nat.add(base, Mw(P, w0, Some{i}))),
  ek: {List.get(&2, Sort, pkinds(P), i) == Some{k0} : Maybe<&2, Sort>}) ->
    SetOk(P, i, w0, base, M.requeue(gone, c, i, v)):
  match gone:
    case True{}:
      match v:
        case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          (+fk, fs) = fv
          ((kinds_put(cells, P, i, c, k0, fk, kc, ek), small_set(cells, i, c, fs, sc)),
           A.le_trans(Nat.add(phi(List.set(&2, M.Cell, cells, i, c)), Nat.mul(sold, 40n)),
             Nat.add(cellv(c), Nat.add(pot(cells, Some{i}), Nat.mul(sold, 40n))),
             Nat.add(base, Mw(P, w0, Some{i})), mw_put(cells, i, c, Nat.mul(sold, 40n)), lm))
    case False{}:
      match v:
        case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          (+fk, fs) = fv
          ((kinds_put(cells, P, i, c, k0, fk, kc, ek), small_set(cells, i, c, fs, sc)),
           A.le_trans(Nat.add(phi(List.set(&2, M.Cell, cells, i, c)), Nat.mul(sold, 40n)),
             Nat.add(cellv(c), Nat.add(pot(cells, Some{i}), Nat.mul(sold, 40n))),
             Nat.add(base, Mw(P, w0, Some{i})), mw_put(cells, i, c, Nat.mul(sold, 40n)), lm))

def settle_ok(+i: Nat, r: M.Moved, +P: +List<M.Part>, +w0: M.Work, -k0: Sort, +base: Nat,
  ek: {List.get(&2, Sort, pkinds(P), i) == Some{k0} : Maybe<&2, Sort>}, mo: MovedOk(P, Some{i}, k0, w0, base, r)) ->
    SetOk(P, i, w0, base, M.settle(i, r)):
  match r:
    case M.Moved{+c, +v}:
      (fv, m1) = mo
      (kc, m2) = m1
      (sc, m3) = m2
      (lm, ld) = m3
      requeue_ok(M.asleep(c), c, i, P, v, w0, k0, base, fv, kc, sc, lm, ek)

# A choice between two facts, as data.
def Pick(b: Bool, X: Data, Y: Data) -> Data:
  match b:
    case True{}:
      X
    case False{}:
      Y

def OrD(X: Data, Y: Data) -> Data:
  Sigma<&2, &2, Bool, b => Pick(b, X, Y)>

# How the update order moved: entry i went to done, or fell asleep (and was no smelter).
def DE(+P: +List<M.Part>, +i: Nat, +done: +List<Nat>, +dn: +List<Nat>) -> Data:
  OrD({dn == i <> done : +List<Nat>},
    M.Both({dn == done : +List<Nat>}, {bump(List.get(&2, M.Part, P, i)) == 0n : Nat}))

# The smelters still due are those of rest, maybe rotated.
def OE(+P: +List<M.Part>, +tn: +List<Nat>, +rest: +List<Nat>) -> Data:
  OrD({ofl(P, tn) == ofl(P, rest) : +List<Nat>},
    Sigma<&2, &2, +List<Nat>, y => M.Both({tn == M.swap(y) : +List<Nat>}, {ofl(P, y) == ofl(P, rest) : +List<Nat>})>)

def VQ(+P: +List<M.Part>, +i: Nat, +done: +List<Nat>, +rest: +List<Nat>, +w: M.Work) -> Data:
  M.Both(DE(P, i, done, wd(w)), OE(P, wq(w), rest))

def occ_oe.go(b: Bool, +P: +List<M.Part>, +o: Nat, +tn: +List<Nat>, +rest: +List<Nat>,
  x: Pick(b, {ofl(P, tn) == ofl(P, rest) : +List<Nat>},
    Sigma<&2, &2, +List<Nat>, y => M.Both({tn == M.swap(y) : +List<Nat>}, {ofl(P, y) == ofl(P, rest) : +List<Nat>})>)) ->
    {occ(P, o, tn) == occ(P, o, rest) : Nat}:
  match b:
    case True{}:
      occ_same(P, o, tn, rest, x)
    case False{}:
      (+y, c) = x
      (e1, e2) = c
      %Equal.sym(+List<Nat>, tn, M.swap(y), e1) : {occ(P, o, _) == occ(P, o, rest) : Nat}
      Equal.trans(Nat, occ(P, o, M.swap(y)), occ(P, o, y), occ(P, o, rest), occ_swap(P, o, y), occ_same(P, o, y, rest, e2))

def occ_oe(+P: +List<M.Part>, +o: Nat, +tn: +List<Nat>, +rest: +List<Nat>, oe: OE(P, tn, rest)) ->
    {occ(P, o, tn) == occ(P, o, rest) : Nat}:
  (+b, x) = oe
  occ_oe.go(b, P, o, tn, rest, x)

def de_occ.go(b: Bool, +P: +List<M.Part>, +o: Nat, +i: Nat, +done: +List<Nat>, +D: +List<Nat>, +R: Nat,
  x: Pick(b, {D == i <> done : +List<Nat>}, M.Both({D == done : +List<Nat>}, {bump(List.get(&2, M.Part, P, i)) == 0n : Nat}))) ->
    {Nat.add(occ(P, o, D), R) == Nat.add(occ(P, o, done), Nat.add(ow(P, o, i), R)) : Nat}:
  match b:
    case True{}:
      %Equal.sym(+List<Nat>, D, i <> done, x) :
        {Nat.add(occ(P, o, _), R) == Nat.add(occ(P, o, done), Nat.add(ow(P, o, i), R)) : Nat}
      Equal.trans(Nat, Nat.add(Nat.add(ow(P, o, i), occ(P, o, done)), R), Nat.add(ow(P, o, i), Nat.add(occ(P, o, done), R)),
        Nat.add(occ(P, o, done), Nat.add(ow(P, o, i), R)),
        A.add_assoc(ow(P, o, i), occ(P, o, done), R), A.add_left_comm(ow(P, o, i), occ(P, o, done), R))
    case False{}:
      (e, z) = x
      %Equal.sym(+List<Nat>, D, done, e) :
        {Nat.add(occ(P, o, _), R) == Nat.add(occ(P, o, done), Nat.add(ow(P, o, i), R)) : Nat}
      %Equal.sym(Nat, ow(P, o, i), 0n, ow_zero(P, o, i, z)) :
        {Nat.add(occ(P, o, done), R) == Nat.add(occ(P, o, done), Nat.add(_, R)) : Nat}
      {==}

def de_occ(+P: +List<M.Part>, +o: Nat, +i: Nat, +done: +List<Nat>, +D: +List<Nat>, +R: Nat, de: DE(P, i, done, D)) ->
    {Nat.add(occ(P, o, D), R) == Nat.add(occ(P, o, done), Nat.add(ow(P, o, i), R)) : Nat}:
  (+b, x) = de
  de_occ.go(b, P, o, i, done, D, R, x)

def vq_occ(+P: +List<M.Part>, +o: Nat, +i: Nat, +done: +List<Nat>, +rest: +List<Nat>, +w: M.Work,
  vq: VQ(P, i, done, rest, w)) ->
    {occ(P, o, List.reverse.go(&2, Nat, wd(w), wq(w))) == occ(P, o, List.reverse.go(&2, Nat, done, i <> rest)) : Nat}:
  (de, oe) = vq
  Equal.trans(Nat, occ(P, o, List.reverse.go(&2, Nat, wd(w), wq(w))), Nat.add(occ(P, o, wd(w)), occ(P, o, wq(w))),
    occ(P, o, List.reverse.go(&2, Nat, done, i <> rest)), occ_rev(P, o, wd(w), wq(w)),
    Equal.trans(Nat, Nat.add(occ(P, o, wd(w)), occ(P, o, wq(w))), Nat.add(occ(P, o, wd(w)), occ(P, o, rest)),
      occ(P, o, List.reverse.go(&2, Nat, done, i <> rest)),
      Equal.cong(Nat, Nat, z => Nat.add(occ(P, o, wd(w)), z), occ(P, o, wq(w)), occ(P, o, rest),
        occ_oe(P, o, wq(w), rest, oe)),
      Equal.trans(Nat, Nat.add(occ(P, o, wd(w)), occ(P, o, rest)),
        Nat.add(occ(P, o, done), Nat.add(ow(P, o, i), occ(P, o, rest))),
        occ(P, o, List.reverse.go(&2, Nat, done, i <> rest)),
        de_occ(P, o, i, done, wd(w), occ(P, o, rest), de),
        Equal.sym(Nat, occ(P, o, List.reverse.go(&2, Nat, done, i <> rest)),
          Nat.add(occ(P, o, done), occ(P, o, i <> rest)), occ_rev(P, o, done, i <> rest)))))

# Each index j .. j+n-1 is queued at most once as a smelter.
def allc(n: Nat, +j: Nat, +P: +List<M.Part>, +xs: +List<Nat>) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+k:
      Nat.is_le(occ(P, j, xs), 1n) && allc(k, 1n+j, P, xs)

def allc_vq(n: Nat, +j: Nat, +P: +List<M.Part>, +i: Nat, +done: +List<Nat>, +rest: +List<Nat>, +w: M.Work,
  +vq: VQ(P, i, done, rest, w)) ->
    {allc(n, j, P, List.reverse.go(&2, Nat, wd(w), wq(w))) == allc(n, j, P, List.reverse.go(&2, Nat, done, i <> rest)) : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      %vq_occ(P, j, i, done, rest, w, vq) :
        {Bool.and(Nat.is_le(occ(P, j, List.reverse.go(&2, Nat, wd(w), wq(w))), 1n), allc(k, 1n+j, P, List.reverse.go(&2, Nat, wd(w), wq(w)))) ==
          Bool.and(Nat.is_le(_, 1n), allc(k, 1n+j, P, List.reverse.go(&2, Nat, done, i <> rest))) : Bool}
      %allc_vq(k, 1n+j, P, i, done, rest, w, vq) :
        {Bool.and(Nat.is_le(occ(P, j, List.reverse.go(&2, Nat, wd(w), wq(w))), 1n), allc(k, 1n+j, P, List.reverse.go(&2, Nat, wd(w), wq(w)))) ==
          Bool.and(Nat.is_le(occ(P, j, List.reverse.go(&2, Nat, wd(w), wq(w))), 1n), _) : Bool}
      {==}

def same_occ(+P: +List<M.Part>, +o: Nat, +w: M.Work, +v: M.Work, ed: {wd(v) == wd(w) : +List<Nat>},
  eq: {ofl(P, wq(v)) == ofl(P, wq(w)) : +List<Nat>}) ->
    {occ(P, o, List.reverse.go(&2, Nat, wd(v), wq(v))) == occ(P, o, List.reverse.go(&2, Nat, wd(w), wq(w))) : Nat}:
  %Equal.sym(Nat, occ(P, o, List.reverse.go(&2, Nat, wd(v), wq(v))), Nat.add(occ(P, o, wd(v)), occ(P, o, wq(v))), occ_rev(P, o, wd(v), wq(v))) : {_ == occ(P, o, List.reverse.go(&2, Nat, wd(w), wq(w))) : Nat}
  %Equal.sym(Nat, occ(P, o, List.reverse.go(&2, Nat, wd(w), wq(w))), Nat.add(occ(P, o, wd(w)), occ(P, o, wq(w))), occ_rev(P, o, wd(w), wq(w))) : {Nat.add(occ(P, o, wd(v)), occ(P, o, wq(v))) == _ : Nat}
  %ed : {Nat.add(occ(P, o, wd(v)), occ(P, o, wq(v))) == Nat.add(occ(P, o, _), occ(P, o, wq(w))) : Nat}
  Equal.cong(Nat, Nat, z => Nat.add(occ(P, o, wd(v)), z), occ(P, o, wq(v)), occ(P, o, wq(w)), occ_same(P, o, wq(v), wq(w), eq))

def allc_same(n: Nat, +j: Nat, +P: +List<M.Part>, +w: M.Work, +v: M.Work, +ed: {wd(v) == wd(w) : +List<Nat>},
  +eq: {ofl(P, wq(v)) == ofl(P, wq(w)) : +List<Nat>}) ->
    {allc(n, j, P, List.reverse.go(&2, Nat, wd(v), wq(v))) == allc(n, j, P, List.reverse.go(&2, Nat, wd(w), wq(w))) : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      %same_occ(P, j, w, v, ed, eq) :
        {Bool.and(Nat.is_le(occ(P, j, List.reverse.go(&2, Nat, wd(v), wq(v))), 1n), allc(k, 1n+j, P, List.reverse.go(&2, Nat, wd(v), wq(v)))) ==
          Bool.and(Nat.is_le(_, 1n), allc(k, 1n+j, P, List.reverse.go(&2, Nat, wd(w), wq(w)))) : Bool}
      %allc_same(k, 1n+j, P, w, v, ed, eq) :
        {Bool.and(Nat.is_le(occ(P, j, List.reverse.go(&2, Nat, wd(v), wq(v))), 1n), allc(k, 1n+j, P, List.reverse.go(&2, Nat, wd(v), wq(v)))) ==
          Bool.and(Nat.is_le(occ(P, j, List.reverse.go(&2, Nat, wd(v), wq(v))), 1n), _) : Bool}
      {==}

def allc_at(o: Nat, n: Nat, +j: Nat, +P: +List<M.Part>, +xs: +List<Nat>, lt: M.Yes(Nat.is_lt(o, n)),
  a: M.Yes(allc(n, j, P, xs))) -> Le(occ(P, Nat.add(j, o), xs), 1n):
  match o n:
    case 0n 0n:
      Empty.absurd(Le(occ(P, Nat.add(j, 0n), xs), 1n), A.not_lt_zero(0n, lt))
    case 1n+p 0n:
      Empty.absurd(Le(occ(P, Nat.add(j, 1n+p), xs), 1n), A.not_lt_zero(1n+p, lt))
    case 0n 1n+k:
      %Equal.sym(Nat, Nat.add(j, 0n), j, A.add_zero(j)) : Le(occ(P, _, xs), 1n)
      M.left(Nat.is_le(occ(P, j, xs), 1n), allc(k, 1n+j, P, xs), a)
    case 1n+p 1n+k:
      %Equal.sym(Nat, Nat.add(j, 1n+p), 1n+Nat.add(j, p), A.add_succ(j, p)) : Le(occ(P, _, xs), 1n)
      allc_at(p, k, 1n+j, P, xs, lt, M.right(Nat.is_le(occ(P, j, xs), 1n), allc(k, 1n+j, P, xs), a))

def plen(P: +List<M.Part>) -> Nat:
  match P:
    case Nil{}:
      0n
    case Con{p, t}:
      1n+plen(t)

def bump_lt(P: +List<M.Part>, i: Nat, e: {bump(List.get(&2, M.Part, P, i)) == 1n : Nat}) -> M.Yes(Nat.is_lt(i, plen(P))):
  match P i:
    case Nil{} _:
      Empty.absurd(M.Yes(Nat.is_lt(i, 0n)), A.zero_succ(0n, e))
    case Con{p, t} 0n:
      {==}
    case Con{p, t} 1n+q:
      bump_lt(t, q, e)

# ---- At most one cook per tick ----

def Cooked(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +m: Nat, +todo: +List<Nat>) -> Data:
  Sigma<&2, &2, Nat, x => M.Both(Le(m, 1n+q0), M.Both(Reach(P, port, x),
    M.Both({nxt(List.get(&2, M.Part, P, x)) == None{} : Maybe<&2, Nat>}, {occ(P, x, todo) == 0n : Nat})))>

# The work measure is within q0, or within 1 + q0 after the one smelter x cooked
# and left the queue.
def FL(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +m: Nat, +todo: +List<Nat>) -> Data:
  OrD(Le(m, q0), Cooked(P, port, q0, m, todo))

def CookI(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat, +b: Nat) -> Data:
  OrD({b == 0n : Nat}, M.Both({b == 1n : Nat}, M.Both(Reach(P, port, i),
    M.Both({nxt(List.get(&2, M.Part, P, i)) == None{} : Maybe<&2, Nat>}, {bump(List.get(&2, M.Part, P, i)) == 1n : Nat}))))

def cook_cell(c: M.Cell, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat,
  +np: {nxt(List.get(&2, M.Part, P, i)) == None{} : Maybe<&2, Nat>},
  +bp: {bump(List.get(&2, M.Part, P, i)) == 1n : Nat}, hc: TB(holds(c), P, port, i)) -> CookI(P, port, i, cookc(c)):
  match c:
    case M.Smelt{0n, sand, made, progress, turn}:
      (True{}, {==})
    case M.Smelt{1n+k, sand, made, progress, turn}:
      (False{}, ({==}, (hc, (np, bp))))
    case M.Belt{load, low, nap}:
      (True{}, {==})
    case M.Still{}:
      (True{}, {==})

def cook_info(part: Maybe<&2, M.Part>, c: M.Cell, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +i: Nat,
  +gp: {List.get(&2, M.Part, P, i) == part : Maybe<&2, M.Part>}, hc: TB(holds(c), P, port, i)) ->
    CookI(P, port, i, cookb(part, c)):
  match part:
    case Some{M.Oven{+on, +gain, +full, +outs}}:
      cook_cell(c, P, port, i,
        Equal.cong(Maybe<&2, M.Part>, Maybe<&2, Nat>, p => nxt(p), List.get(&2, M.Part, P, i), Some{M.Oven{on, gain, full, outs}}, gp),
        Equal.cong(Maybe<&2, M.Part>, Nat, p => bump(p), List.get(&2, M.Part, P, i), Some{M.Oven{on, gain, full, outs}}, gp), hc)
    case Some{M.Track{speed, exit, aligned}}:
      (True{}, {==})
    case Some{M.Fixed{}}:
      (True{}, {==})
    case None{}:
      (True{}, {==})

def tail0(+a: Nat, +b: Nat, e: {Nat.add(a, b) == 0n : Nat}) -> {b == 0n : Nat}:
  A.le_zero(b, (%e : Le(b, _); A.le_add_l(a, b)))

def one_rest(+d: Nat, +r: Nat, h: Le(Nat.add(d, 1n+r), 1n)) -> {r == 0n : Nat}:
  tail0(d, r, A.le_zero(Nat.add(d, r), (%A.add_succ(d, r) : Le(_, 1n); h)))

def ow_self(+P: +List<M.Part>, +i: Nat, bi: {bump(List.get(&2, M.Part, P, i)) == 1n : Nat}) -> {ow(P, i, i) == 1n : Nat}:
  %Equal.sym(Bool, Nat.is_eq(i, i), True{}, A.is_eq_refl(i)) : {ow.if(_, P, i) == 1n : Nat}
  bi

def keep_cooked(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +i: Nat, +rest: +List<Nat>, +m0: Nat, +m1: Nat,
  +tn: +List<Nat>, ck: Cooked(P, port, q0, m0, i <> rest), lm: Le(m1, m0), +oe: OE(P, tn, rest)) ->
    Cooked(P, port, q0, m1, tn):
  (+x, r) = ck
  (a, r2) = r
  (rx, r3) = r2
  (sx, ox) = r3
  (x, (A.le_trans(m1, m0, 1n+q0, lm, a), (rx, (sx,
    Equal.trans(Nat, occ(P, x, tn), occ(P, x, rest), 0n, occ_oe(P, x, tn, rest, oe), tail0(ow(P, x, i), occ(P, x, rest), ox))))))

def keep_fl(b: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +i: Nat, +rest: +List<Nat>, +m0: Nat,
  +m1: Nat, +tn: +List<Nat>, fl: Pick(b, Le(m0, q0), Cooked(P, port, q0, m0, i <> rest)), lm: Le(m1, m0),
  +oe: OE(P, tn, rest)) -> FL(P, port, q0, m1, tn):
  match b:
    case True{}:
      (True{}, A.le_trans(m1, m0, q0, lm, fl))
    case False{}:
      (False{}, keep_cooked(P, port, q0, i, rest, m0, m1, tn, fl, lm, oe))

# A first cook at i: i is queued once, so it is gone from what is left.
def first_cook(b: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +n: Nat, +q0: Nat, +i: Nat, +done: +List<Nat>,
  +rest: +List<Nat>, +m0: Nat, +m1: Nat, +tn: +List<Nat>, fl: Pick(b, Le(m0, q0), Cooked(P, port, q0, m0, i <> rest)),
  lm: Le(m1, 1n+m0), ri: Reach(P, port, i), si: {nxt(List.get(&2, M.Part, P, i)) == None{} : Maybe<&2, Nat>},
  +bi: {bump(List.get(&2, M.Part, P, i)) == 1n : Nat}, ac: M.Yes(allc(plen(P), 0n, P, List.reverse.go(&2, Nat, done, i <> rest))),
  +oe: OE(P, tn, rest)) -> FL(P, port, q0, m1, tn):
  match b:
    case True{}:
      (False{}, (i, (A.le_trans(m1, 1n+m0, 1n+q0, lm, fl), (ri, (si,
        Equal.trans(Nat, occ(P, i, tn), occ(P, i, rest), 0n, occ_oe(P, i, tn, rest, oe),
          one_rest(occ(P, i, done), occ(P, i, rest),
            (%ow_self(P, i, bi) : Le(Nat.add(occ(P, i, done), Nat.add(_, occ(P, i, rest))), 1n);
             (%occ_rev(P, i, done, i <> rest) : Le(_, 1n);
              allc_at(i, plen(P), 0n, P, List.reverse.go(&2, Nat, done, i <> rest), bump_lt(P, i, bi), ac))))))))))
    case False{}:
      (+x, r) = fl
      (a, r2) = r
      (rx, r3) = r2
      (sx, ox) = r3
      Empty.absurd(FL(P, port, q0, m1, tn),
        A.succ_zero(occ(P, i, rest),
          (%ow_self(P, i, bi) : {Nat.add(_, occ(P, i, rest)) == 0n : Nat};
           (%Equal.sym(Nat, i, x, reach_uniq(P, port, i, x, ri, rx, si, sx)) : {occ(P, _, i <> rest) == 0n : Nat}; ox))))

def flag_go(c: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +n: Nat, +q0: Nat, +i: Nat, +done: +List<Nat>,
  +rest: +List<Nat>, +m0: Nat, +m1: Nat, +tn: +List<Nat>, +bk: Nat,
  ci: Pick(c, {bk == 0n : Nat}, M.Both({bk == 1n : Nat}, M.Both(Reach(P, port, i),
    M.Both({nxt(List.get(&2, M.Part, P, i)) == None{} : Maybe<&2, Nat>}, {bump(List.get(&2, M.Part, P, i)) == 1n : Nat})))),
  fl: FL(P, port, q0, m0, i <> rest), lm: Le(m1, Nat.add(bk, m0)),
  ac: M.Yes(allc(plen(P), 0n, P, List.reverse.go(&2, Nat, done, i <> rest))), +oe: OE(P, tn, rest)) ->
    FL(P, port, q0, m1, tn):
  match c:
    case True{}:
      (+b, f) = fl
      keep_fl(b, P, port, q0, i, rest, m0, m1, tn, f, (%ci : Le(m1, Nat.add(_, m0)); lm), oe)
    case False{}:
      (z, h2) = ci
      (ri, h3) = h2
      (si, bi) = h3
      (+b, f) = fl
      first_cook(b, P, port, n, q0, i, done, rest, m0, m1, tn, f, (%z : Le(m1, Nat.add(_, m0)); lm), ri, si, bi, ac, oe)

# ---- The run invariant ----

def RI(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +w: M.Work) -> Data:
  M.Both(FineC(P, wc(w)), M.Both(Taint(P, port, wc(w)),
    M.Both(M.Yes(allc(plen(P), 0n, P, List.reverse.go(&2, Nat, wd(w), wq(w)))), FL(P, port, q0, Mw(P, w, None{}), wq(w)))))

def fine_wc(+P: +List<M.Part>, w: M.Work, f: Fine(P, w)) -> FineC(P, wc(w)):
  match w:
    case M.Work{+cells, done, todo, sold, wrong, lost}:
      f

def sleep_bump(+P: +List<M.Part>, +i: Nat, +c: M.Cell, -k0: Sort,
  ek: {List.get(&2, Sort, pkinds(P), i) == Some{k0} : Maybe<&2, Sort>}, kc: {kind(c) == k0 : Sort},
  a: M.Yes(M.asleep(c))) -> {bump(List.get(&2, M.Part, P, i)) == 0n : Nat}:
  belt_bump(P, i, (%Equal.trans(Sort, k0, kind(c), KBelt{}, Equal.sym(Sort, kind(c), k0, kc), asleep_belt(c, a)) :
    {List.get(&2, Sort, pkinds(P), i) == Some{_} : Maybe<&2, Sort>}; ek))

def requeue_c(gone: Bool, +c: M.Cell, +i: Nat, +P: +List<M.Part>, +port: Maybe<&2, Nat>, v: M.Work, +done: +List<Nat>,
  +rest: +List<Nat>, hb: M.Yes(gone) -> {bump(List.get(&2, M.Part, P, i)) == 0n : Nat}, tb: TB(holds(c), P, port, i),
  t: Taint(P, port, wc(v)), ed: {wd(v) == done : +List<Nat>}, eq: {ofl(P, wq(v)) == ofl(P, rest) : +List<Nat>}) ->
    M.Both(Taint(P, port, wc(M.requeue(gone, c, i, v))), VQ(P, i, done, rest, M.requeue(gone, c, i, v))):
  match gone:
    case True{}:
      match v:
        case M.Work{+cells, +d, +todo, +sold, +wrong, +lost}:
          (taint_put(P, port, cells, i, c, t, h => use_tb(holds(c), P, port, i, h, tb)),
           ((False{}, (ed, hb({==}))), (False{}, (todo, ({==}, eq)))))
    case False{}:
      match v:
        case M.Work{+cells, +d, +todo, +sold, +wrong, +lost}:
          (taint_put(P, port, cells, i, c, t, h => use_tb(holds(c), P, port, i, h, tb)),
           ((True{}, Equal.cong(+List<Nat>, +List<Nat>, z => i <> z, d, done, ed)), (True{}, eq)))

def settle_c(+i: Nat, r: M.Moved, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +done: +List<Nat>, +rest: +List<Nat>,
  -k0: Sort, +w1: M.Work, +base: Nat, +ek: {List.get(&2, Sort, pkinds(P), i) == Some{k0} : Maybe<&2, Sort>},
  mo: MovedOk(P, Some{i}, k0, w1, base, r), cm: CoalMoved(P, port, i, w1, r), ed0: {wd(w1) == done : +List<Nat>},
  eq0: {wq(w1) == rest : +List<Nat>}) ->
    M.Both(Taint(P, port, wc(M.settle(i, r))), VQ(P, i, done, rest, M.settle(i, r))):
  match r:
    case M.Moved{+c2, +v}:
      (fv, m1) = mo
      (kc, m2) = m1
      (tb, cw) = cm
      (cin, r2) = cw
      (tv, fkv) = cin
      (ed, eq) = r2
      requeue_c(M.asleep(c2), c2, i, P, port, v, done, rest, a => sleep_bump(P, i, c2, k0, ek, kc, a), tb, tv,
        Equal.trans(+List<Nat>, wd(v), wd(w1), done, ed, ed0),
        Equal.trans(+List<Nat>, ofl(P, wq(v)), ofl(P, wq(w1)), ofl(P, rest), eq,
          Equal.cong(+List<Nat>, +List<Nat>, z => ofl(P, z), wq(w1), rest, eq0)))

# (b + x) + (p + s) <= b + (F + s) when x + p <= F.
def vis_arith(+b: Nat, +x: Nat, +p: Nat, +s: Nat, +F: Nat, h: Le(Nat.add(x, p), F)) ->
    Le(Nat.add(Nat.add(b, x), Nat.add(p, s)), Nat.add(b, Nat.add(F, s))):
  %Equal.sym(Nat, Nat.add(Nat.add(b, x), Nat.add(p, s)), Nat.add(b, Nat.add(x, Nat.add(p, s))), A.add_assoc(b, x, Nat.add(p, s))) :
    Le(_, Nat.add(b, Nat.add(F, s)))
  %A.add_assoc(x, p, s) : Le(Nat.add(b, _), Nat.add(b, Nat.add(F, s)))
  A.add_le_add_l(b, Nat.add(Nat.add(x, p), s), Nat.add(F, s), A.add_le_add_r(Nat.add(x, p), F, s, h))

def fst(-X: Data, -Y: Data, b: M.Both(X, Y)) -> X:
  (x, y) = b
  x

def snd(-X: Data, -Y: Data, b: M.Both(X, Y)) -> Y:
  (x, y) = b
  y

def vsome2(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +i: Nat, +c: M.Cell, +fire: Bool, +cells: +List<M.Cell>,
  +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +g: {List.get(&2, M.Cell, cells, i) == Some{c} : Maybe<&2, M.Cell>},
  so: SetOk(P, i, M.Work{cells, done, rest, sold, wrong, lost}, Nat.add(cookb(List.get(&2, M.Part, P, i), c), cellv(c)), M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))),
  +sc: M.Both(Taint(P, port, wc(M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})))), VQ(P, i, done, rest, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})))),
  ci: CookI(P, port, i, cookb(List.get(&2, M.Part, P, i), c)),
  +ac: M.Yes(allc(plen(P), 0n, P, List.reverse.go(&2, Nat, done, i <> rest))),
  fl: FL(P, port, q0, Nat.add(phi(cells), Nat.mul(sold, 40n)), i <> rest)) -> RI(P, port, q0, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))):
  (fv, lmS) = so
  (+cb, cix) = ci
  (fine_wc(P, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})), fv),
   (fst(Taint(P, port, wc(M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})))), VQ(P, i, done, rest, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))), sc), (Equal.trans(Bool, allc(plen(P), 0n, P, List.reverse.go(&2, Nat, wd(M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))), wq(M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))))),
      allc(plen(P), 0n, P, List.reverse.go(&2, Nat, done, i <> rest)), True{},
      allc_vq(plen(P), 0n, P, i, done, rest, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})), snd(Taint(P, port, wc(M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})))), VQ(P, i, done, rest, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))), sc)), ac),
    flag_go(cb, P, port, plen(P), q0, i, done, rest, Nat.add(phi(cells), Nat.mul(sold, 40n)), Mw(P, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})), None{}), wq(M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))),
      cookb(List.get(&2, M.Part, P, i), c), cix, fl,
      A.le_trans(Mw(P, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})), None{}), Nat.add(Nat.add(cookb(List.get(&2, M.Part, P, i), c), cellv(c)), Nat.add(pot(cells, Some{i}), Nat.mul(sold, 40n))),
        Nat.add(cookb(List.get(&2, M.Part, P, i), c), Nat.add(phi(cells), Nat.mul(sold, 40n))), lmS,
        vis_arith(cookb(List.get(&2, M.Part, P, i), c), cellv(c), pot(cells, Some{i}), Nat.mul(sold, 40n), phi(cells), pot_get(cells, i, c, g))),
      ac, snd(DE(P, i, done, wd(M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})))), OE(P, wq(M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))), rest), snd(Taint(P, port, wc(M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})))), VQ(P, i, done, rest, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))), sc))))))

def vsome(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +i: Nat, +c: M.Cell, +fire: Bool, +cells: +List<M.Cell>,
  +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +g: {List.get(&2, M.Cell, cells, i) == Some{c} : Maybe<&2, M.Cell>}, +np: M.Yes(nominal(P)),
  inv: RI(P, port, q0, M.Work{cells, done, i <> rest, sold, wrong, lost})) -> RI(P, port, q0, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))):
  (+fine, r1) = inv
  (+tc, r2) = r1
  (+ac, fl) = r2
  vsome2(P, port, q0, i, c, fire, cells, done, rest, sold, wrong, lost, g,
    settle_ok(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}), P, M.Work{cells, done, rest, sold, wrong, lost}, kind(c), Nat.add(cookb(List.get(&2, M.Part, P, i), c), cellv(c)), sort_at(cells, pkinds(P), i, c, g, fst({ckinds(cells) == pkinds(P) : +List<Sort>}, M.Yes(allsmall(cells)), fine)),
      update2_ok(List.get(&2, M.Part, P, i), c, P, Some{i}, fire, M.Work{cells, done, rest, sold, wrong, lost}, nom_get(P, i, np), small_get(cells, i, c, g, snd({ckinds(cells) == pkinds(P) : +List<Sort>}, M.Yes(allsmall(cells)), fine)), fine)),
    settle_c(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}), P, port, done, rest, kind(c), M.Work{cells, done, rest, sold, wrong, lost}, Nat.add(cookb(List.get(&2, M.Part, P, i), c), cellv(c)), sort_at(cells, pkinds(P), i, c, g, fst({ckinds(cells) == pkinds(P) : +List<Sort>}, M.Yes(allsmall(cells)), fine)),
      update2_ok(List.get(&2, M.Part, P, i), c, P, Some{i}, fire, M.Work{cells, done, rest, sold, wrong, lost}, nom_get(P, i, np), small_get(cells, i, c, g, snd({ckinds(cells) == pkinds(P) : +List<Sort>}, M.Yes(allsmall(cells)), fine)), fine),
      update_c(List.get(&2, M.Part, P, i), c, P, port, i, fire, M.Work{cells, done, rest, sold, wrong, lost}, {==}, tl_get(cells, i, P, port, 0n, c, g, tc), (tc, fst({ckinds(cells) == pkinds(P) : +List<Sort>}, M.Yes(allsmall(cells)), fine))),
      {==}, {==}),
    cook_info(List.get(&2, M.Part, P, i), c, P, port, i, {==}, tl_get(cells, i, P, port, 0n, c, g, tc)),
    ac, fl)

def vnone(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +i: Nat, +cells: +List<M.Cell>,
  +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  inv: RI(P, port, q0, M.Work{cells, done, i <> rest, sold, wrong, lost})) ->
    RI(P, port, q0, M.Work{cells, i <> done, rest, sold, wrong, True{}}):
  (fine, r1) = inv
  (tc, r2) = r1
  (ac, fl) = r2
  (+b, f) = fl
  (fine, (tc, (ac, keep_fl(b, P, port, q0, i, rest, Nat.add(phi(cells), Nat.mul(sold, 40n)),
    Nat.add(phi(cells), Nat.mul(sold, 40n)), rest, f, A.le_refl(Nat.add(phi(cells), Nat.mul(sold, 40n))), (True{}, {==})))))

def vis_cell(cell: Maybe<&2, M.Cell>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +i: Nat, +fire: Bool,
  +cells: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +g: {List.get(&2, M.Cell, cells, i) == cell : Maybe<&2, M.Cell>}, +np: M.Yes(nominal(P)),
  inv: RI(P, port, q0, M.Work{cells, done, i <> rest, sold, wrong, lost})) ->
    RI(P, port, q0, M.visit(cell, List.get(&2, M.Part, P, i), i, fire, M.Work{cells, done, rest, sold, wrong, lost})):
  match cell:
    case None{}:
      vnone(P, port, q0, i, cells, done, rest, sold, wrong, lost, inv)
    case Some{+c}:
      vsome(P, port, q0, i, c, fire, cells, done, rest, sold, wrong, lost, g, np, inv)

# The whole update order.
def run_ok(fuel: Nat, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +fire: Bool, w: M.Work,
  +np: M.Yes(nominal(P)), inv: RI(P, port, q0, w)) -> RI(P, port, q0, M.run(fuel, P, fire, w)):
  match fuel:
    case 0n:
      match w:
        case M.Work{cells, done, Nil{}, sold, wrong, lost}:
          inv
        case M.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
          inv
    case 1n++f:
      match w:
        case M.Work{cells, done, Nil{}, sold, wrong, lost}:
          inv
        case M.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          run_ok(f, P, port, q0, fire, M.visit(List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, P, i), i, fire,
              M.Work{cells, done, rest, sold, wrong, lost}), np,
            vis_cell(List.get(&2, M.Cell, cells, i), P, port, q0, i, fire, cells, done, rest, sold, wrong, lost, {==}, np, inv))

# ---- Feeding the ports ----

def FRI(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, f: M.Fill) -> Data:
  match f:
    case M.Fill{level, count, +w}:
      RI(P, port, q0, w)

def wc_fine(+P: +List<M.Part>, w: M.Work, f: FineC(P, wc(w))) -> Fine(P, w):
  match w:
    case M.Work{+cells, done, todo, sold, wrong, lost}:
      f

def same_cooked(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +m0: Nat, +m1: Nat, +t0: +List<Nat>,
  +t1: +List<Nat>, ck: Cooked(P, port, q0, m0, t0), lm: Le(m1, m0), +eq: {ofl(P, t1) == ofl(P, t0) : +List<Nat>}) ->
    Cooked(P, port, q0, m1, t1):
  (+x, r) = ck
  (a, r2) = r
  (rx, r3) = r2
  (sx, ox) = r3
  (x, (A.le_trans(m1, m0, 1n+q0, lm, a), (rx, (sx,
    Equal.trans(Nat, occ(P, x, t1), occ(P, x, t0), 0n, occ_same(P, x, t1, t0, eq), ox)))))

def same_fl(b: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +m0: Nat, +m1: Nat, +t0: +List<Nat>,
  +t1: +List<Nat>, fl: Pick(b, Le(m0, q0), Cooked(P, port, q0, m0, t0)), lm: Le(m1, m0),
  +eq: {ofl(P, t1) == ofl(P, t0) : +List<Nat>}) -> FL(P, port, q0, m1, t1):
  match b:
    case True{}:
      (True{}, A.le_trans(m1, m0, q0, lm, fl))
    case False{}:
      (False{}, same_cooked(P, port, q0, m0, m1, t0, t1, fl, lm, eq))

def offer_ri(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +w: M.Work, +v: M.Work, st: Step(P, None{}, w, v, 0n),
  cin: CIn(P, port, v), +ed: {wd(v) == wd(w) : +List<Nat>}, +eq: {ofl(P, wq(v)) == ofl(P, wq(w)) : +List<Nat>},
  inv: RI(P, port, q0, w)) -> RI(P, port, q0, v):
  (fv, r1) = st
  (lm, ld) = r1
  (tv, kv) = cin
  (fine, r3) = inv
  (tc, r4) = r3
  (ac, fl) = r4
  (+b, f) = fl
  (fine_wc(P, v, fv), (tv, (Equal.trans(Bool, allc(plen(P), 0n, P, List.reverse.go(&2, Nat, wd(v), wq(v))),
      allc(plen(P), 0n, P, List.reverse.go(&2, Nat, wd(w), wq(w))), True{}, allc_same(plen(P), 0n, P, w, v, ed, eq), ac),
    same_fl(b, P, port, q0, Mw(P, w, None{}), Mw(P, v, None{}), wq(w), wq(v), f, lm, eq))))

def fed_ri(took: Maybe<&2, M.Work>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +level: Nat, +unit: Nat,
  +count: Nat, +w: M.Work, +item: M.Item, z: {wt(item) == 0n : Nat}, off: OffOk(P, None{}, w, took, wt(item)),
  co: CoalOff(P, port, w, took), inv: RI(P, port, q0, w)) -> FRI(P, port, q0, M.fed(took, level, unit, count, w)):
  match took:
    case Some{+v}:
      (cin, r2) = co
      (ed, eq) = r2
      offer_ri(P, port, q0, w, v, (%z : Step(P, None{}, w, v, _); off), cin, ed, eq, inv)
    case None{}:
      inv

def fill_go_ri(n: Nat, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +k: Nat, +unit: Nat, +item: M.Item, f: M.Fill,
  +q0: Nat, +z: {wt(item) == 0n : Nat}, +src: ExitS(P, port, M.Into{k, False{}}, is_coal(item)),
  inv: FRI(P, port, q0, f)) -> FRI(P, port, q0, M.fill.go(n, k, unit, item, f)):
  match n:
    case 0n:
      inv
    case 1n+p:
      match f:
        case M.Fill{+level, +count, +w}:
          (+fine, r1) = inv
          (+tc, r2) = r1
          fill_go_ri(p, P, port, k, unit, item,
            M.fed(M.exits(Nat.is_le(unit, level), M.Into{k, False{}}, item, w), level, unit, count, w), q0, z, src,
            fed_ri(M.exits(Nat.is_le(unit, level), M.Into{k, False{}}, item, w), P, port, q0, level, unit, count, w, item, z,
              exits_ok(Nat.is_le(unit, level), P, None{}, M.Into{k, False{}}, item, w, wc_fine(P, w, fine)),
              exits_c(Nat.is_le(unit, level), P, port, M.Into{k, False{}}, item, w,
                (tc, fst({ckinds(wc(w)) == pkinds(P) : +List<Sort>}, M.Yes(allsmall(wc(w))), fine)), src),
              (fine, (tc, r2))))

def capped_ri(+unit: Nat, f: M.Fill, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, inv: FRI(P, port, q0, f)) ->
    FRI(P, port, q0, M.capped(unit, f)):
  match f:
    case M.Fill{level, count, w}:
      inv

def fport(f: M.Feed) -> Maybe<&2, Nat>:
  match f:
    case M.Feed{p, rate}:
      p

def fill_coal_ri(f: M.Feed, +P: +List<M.Part>, +level: Nat, +w: M.Work, +q0: Nat, inv: RI(P, fport(f), q0, w)) ->
    FRI(P, fport(f), q0, M.fill(f, M.Coal{}, level, w)):
  match f:
    case M.Feed{None{}, +rate}:
      capped_ri(Rate.den(rate), M.Fill{Nat.add(Rate.num(rate), level), 0n, w}, P, None{}, q0, inv)
    case M.Feed{Some{+k}, +rate}:
      capped_ri(Rate.den(rate), M.fill.go(3n, k, Rate.den(rate), M.Coal{}, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}),
        P, Some{k}, q0, fill_go_ri(3n, P, Some{k}, k, Rate.den(rate), M.Coal{}, M.Fill{Nat.add(Rate.num(rate), level), 0n, w},
          q0, {==}, (0n, {==}), inv))

def fill_sand_ri(f: M.Feed, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +level: Nat, +w: M.Work, +q0: Nat,
  inv: RI(P, port, q0, w)) -> FRI(P, port, q0, M.fill(f, M.Sand{}, level, w)):
  match f:
    case M.Feed{None{}, +rate}:
      capped_ri(Rate.den(rate), M.Fill{Nat.add(Rate.num(rate), level), 0n, w}, P, port, q0, inv)
    case M.Feed{Some{+k}, +rate}:
      capped_ri(Rate.den(rate), M.fill.go(3n, k, Rate.den(rate), M.Sand{}, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}),
        P, port, q0, fill_go_ri(3n, P, port, k, Rate.den(rate), M.Sand{}, M.Fill{Nat.add(Rate.num(rate), level), 0n, w},
          q0, {==}, Unit{}, inv))

# ---- One tick: 40 per silicon plus the new potential is at most 1 plus the old ----

def TickR(+P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, r: M.After) -> Data:
  match r:
    case M.After{M.State{+cells, +order, coal, sand, clock, fault}, M.Report{+sil, ci, si}}:
      M.Both(FineC(P, cells), M.Both(Taint(P, port, cells), M.Both(M.Yes(allc(plen(P), 0n, P, order)),
        Le(Nat.add(Nat.mul(sil, 40n), phi(cells)), 1n+q0))))

def deliver_le(fault: Bool, +sold: Nat) -> Le(M.deliver(fault, sold), sold):
  match fault:
    case True{}:
      A.zero_le(sold)
    case False{}:
      A.le_refl(sold)

def fl_le(b: Bool, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +q0: Nat, +m: Nat, +t: +List<Nat>,
  f: Pick(b, Le(m, q0), Cooked(P, port, q0, m, t))) -> Le(m, 1n+q0):
  match b:
    case True{}:
      A.le_trans(m, q0, 1n+q0, f, A.le_succ(q0))
    case False{}:
      (+x, r) = f
      (a, r2) = r
      a

# d * 40 + p <= Q from d <= s and p + s * 40 <= Q.
def close2(+d: Nat, +s: Nat, +p: Nat, +Q: Nat, dl: Le(d, s), lq: Le(Nat.add(p, Nat.mul(s, 40n)), Q)) ->
    Le(Nat.add(Nat.mul(d, 40n), p), Q):
  A.le_trans(Nat.add(Nat.mul(d, 40n), p), Nat.add(p, Nat.mul(s, 40n)), Q,
    (%A.add_comm(p, Nat.mul(d, 40n)) : Le(_, Nat.add(p, Nat.mul(s, 40n)))
     A.add_le_add_l(p, Nat.mul(d, 40n), Nat.mul(s, 40n), A.mul_le_mul_r(d, s, 40n, dl))),
    lq)

def close_ri(+parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, w: M.Work, +coal: Nat, +coal_in: Nat, +sand: Nat,
  +sand_in: Nat, +clock: Nat, +fault: Bool, +q0: Nat, inv: RI(parts, fport(cf), q0, w)) ->
    TickR(parts, fport(cf), q0, M.close(M.Machine{parts, cf, sf}, w, coal, coal_in, sand, sand_in, clock, fault)):
  match w:
    case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (fine, r1) = inv
      (tc, r2) = r1
      (ac, fl) = r2
      (+b, f) = fl
      (fine, (tc, (ac, close2(M.deliver(fault || (lost || (wrong || Bool.not(M.port_pure(cf, M.Coal{}, cells) &&
            M.port_pure(sf, M.Sand{}, cells)))), sold), sold, phi(cells), 1n+q0,
          deliver_le(fault || (lost || (wrong || Bool.not(M.port_pure(cf, M.Coal{}, cells) &&
            M.port_pure(sf, M.Sand{}, cells)))), sold),
          fl_le(b, parts, fport(cf), q0, Nat.add(phi(cells), Nat.mul(sold, 40n)), todo, f)))))

def with_sand_ri(+parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, f: M.Fill, +coal: Nat, +coal_in: Nat, +clock: Nat,
  +fault: Bool, +q0: Nat, +np: M.Yes(nominal(parts)), inv: FRI(parts, fport(cf), q0, f)) ->
    TickR(parts, fport(cf), q0, M.with_sand(M.Machine{parts, cf, sf}, f, coal, coal_in, clock, fault)):
  match f:
    case M.Fill{+sand, +sand_in, +w}:
      close_ri(parts, cf, sf, M.run(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w),
        coal, coal_in, sand, sand_in, clock, fault, q0,
        run_ok(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, fport(cf), q0, Nat.is_eq(clock, 0n), w, np, inv))

def with_coal_ri(+parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, f: M.Fill, +sand: Nat, +clock: Nat,
  +fault: Bool, +q0: Nat, +np: M.Yes(nominal(parts)), inv: FRI(parts, fport(cf), q0, f)) ->
    TickR(parts, fport(cf), q0, M.with_coal(M.Machine{parts, cf, sf}, f, sand, clock, fault)):
  match f:
    case M.Fill{+coal, +coal_in, +w}:
      with_sand_ri(parts, cf, sf, M.fill(sf, M.Sand{}, sand, w), coal, coal_in, clock, fault, q0, np,
        fill_sand_ri(sf, parts, fport(cf), sand, w, q0, inv))

def tick_ri(+parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, +cells: +List<M.Cell>, +order: +List<Nat>,
  +coal: Nat, +sand: Nat, +clock: Nat, +fault: Bool, +np: M.Yes(nominal(parts)), fine: FineC(parts, cells),
  tc: Taint(parts, fport(cf), cells), ac: M.Yes(allc(plen(parts), 0n, parts, order))) ->
    TickR(parts, fport(cf), Nat.add(phi(cells), 0n), M.tick(M.Machine{parts, cf, sf}, M.State{cells, order, coal, sand, clock, fault})):
  with_coal_ri(parts, cf, sf, M.fill(cf, M.Coal{}, coal, M.Work{cells, Nil{}, order, 0n, False{}, False{}}), sand,
    M.later(clock), fault, Nat.add(phi(cells), 0n), np,
    fill_coal_ri(cf, parts, coal, M.Work{cells, Nil{}, order, 0n, False{}, False{}}, Nat.add(phi(cells), 0n),
      (fine, (tc, (ac, (True{}, A.le_refl(Nat.add(phi(cells), 0n))))))))

# ---- Tick after tick ----

def LI(x: M.Live) -> Data:
  match x:
    case M.Live{M.Machine{+parts, +cf, sf}, M.State{+cells, +order, coal, sand, clock, fault}}:
      M.Both(M.Yes(nominal(parts)), M.Both(FineC(parts, cells), M.Both(Taint(parts, fport(cf), cells),
        M.Yes(allc(plen(parts), 0n, parts, order)))))

def phil(x: M.Live) -> Nat:
  match x:
    case M.Live{m, M.State{+cells, order, coal, sand, clock, fault}}:
      phi(cells)

def after_ri(+parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, r: M.After, +p0: Nat, +np: M.Yes(nominal(parts)),
  t: TickR(parts, fport(cf), Nat.add(p0, 0n), r)) ->
    M.Both(LI(M.after(M.Machine{parts, cf, sf}, r)),
      Le(Nat.add(Nat.mul(M.silicon_in(M.report_of(r)), 40n), phil(M.after(M.Machine{parts, cf, sf}, r))), 1n+p0)):
  match r:
    case M.After{M.State{+cells, +order, coal, sand, clock, fault}, M.Report{+sil, ci, si}}:
      (fine, r1) = t
      (tc, r2) = r1
      (ac, lq) = r2
      ((np, (fine, (tc, ac))), (%A.add_zero(p0) : Le(Nat.add(Nat.mul(sil, 40n), phi(cells)), 1n+_); lq))

def live_step(x: M.Live, ok: LI(x)) ->
    M.Both(LI(M.step(x)), Le(Nat.add(Nat.mul(M.silicon(x), 40n), phil(M.step(x))), 1n+phil(x))):
  match x:
    case M.Live{M.Machine{+parts, +cf, +sf}, M.State{+cells, +order, +coal, +sand, +clock, +fault}}:
      (+np, r1) = ok
      (fine, r2) = r1
      (tc, ac) = r2
      after_ri(parts, cf, sf, M.tick(M.Machine{parts, cf, sf}, M.State{cells, order, coal, sand, clock, fault}),
        phi(cells), np, tick_ri(parts, cf, sf, cells, order, coal, sand, clock, fault, np, fine, tc, ac))

def made_of(t: Nat, +x: M.Live) -> Nat:
  C.made(~M.Live, ~M.step, ~M.silicon, t, x)

# a + b <= (1 + p) + P from b <= p + Q and a + Q <= 1 + P.
def made_arith(+a: Nat, +b: Nat, +p: Nat, +Q: Nat, +P: Nat, ih: Le(b, Nat.add(p, Q)),
  st: Le(Nat.add(a, Q), 1n+P)) -> Le(Nat.add(a, b), Nat.add(1n+p, P)):
  A.le_trans(Nat.add(a, b), Nat.add(p, Nat.add(a, Q)), Nat.add(1n+p, P),
    (%A.add_left_comm(a, p, Q) : Le(Nat.add(a, b), _)
     A.add_le_add_l(a, b, Nat.add(p, Q), ih)),
    (%A.add_comm(p, 1n) : Le(Nat.add(p, Nat.add(a, Q)), Nat.add(_, P))
     %Equal.sym(Nat, Nat.add(Nat.add(p, 1n), P), Nat.add(p, 1n+P), A.add_assoc(p, 1n, P)) :
       Le(Nat.add(p, Nat.add(a, Q)), _)
     A.add_le_add_l(p, Nat.add(a, Q), 1n+P, st)))

def made_next(+p: Nat, +x: M.Live,
  st: M.Both(LI(M.step(x)), Le(Nat.add(Nat.mul(M.silicon(x), 40n), phil(M.step(x))), 1n+phil(x))),
  rec: LI(M.step(x)) -> Le(Nat.mul(made_of(p, M.step(x)), 40n), Nat.add(p, phil(M.step(x))))) ->
    Le(Nat.mul(made_of(1n+p, x), 40n), Nat.add(1n+p, phil(x))):
  (lk, le) = st
  %Equal.sym(Nat, Nat.mul(Nat.add(M.silicon(x), made_of(p, M.step(x))), 40n),
    Nat.add(Nat.mul(M.silicon(x), 40n), Nat.mul(made_of(p, M.step(x)), 40n)),
    A.add_mul(M.silicon(x), made_of(p, M.step(x)), 40n)) : Le(_, Nat.add(1n+p, phil(x)))
  made_arith(Nat.mul(M.silicon(x), 40n), Nat.mul(made_of(p, M.step(x)), 40n), p, phil(M.step(x)), phil(x), rec(lk), le)

# Over t ticks: 40 per silicon is at most t plus the starting potential.
def made_bound(t: Nat, +x: M.Live, ok: LI(x)) -> Le(Nat.mul(made_of(t, x), 40n), Nat.add(t, phil(x))):
  match t:
    case 0n:
      A.zero_le(phil(x))
    case 1n++p:
      made_next(p, x, live_step(x, ok), lk => made_bound(p, M.step(x), lk))

# ---- The start ----

def track_nom2(speed: U32, rot: Game.Rot, target: Maybe<&2, M.Spot>) -> M.Yes(nomp(M.track(speed, rot, target))):
  match target:
    case None{}:
      {==}
    case Some{M.Spot{k, Game.Smelter{}, x, y, facing}}:
      {==}
    case Some{M.Spot{k, Game.Conveyor{}, x, y, facing}}:
      {==}
    case Some{M.Spot{k, Game.Titanium{}, x, y, facing}}:
      {==}
    case Some{M.Spot{k, Game.Node{}, x, y, facing}}:
      {==}

def track_nom(port: Bool, +speed: U32, +rot: Game.Rot, +tiles: +List<Game.Tile>, +x: Nat, +y: Nat) ->
    M.Yes(nomp(M.port_track(port, speed, rot, tiles, x, y))):
  match port:
    case True{}:
      {==}
    case False{}:
      track_nom2(speed, rot, M.find_at(tiles, M.front(rot, x, y)))


def nominal_parts(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>, +b: M.Box, +pw: M.Power) ->
    M.Yes(nominal(M.parts(rest, tiles, M.Nominal{}, b, pw))):
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{Game.Smelter{}, +x, +y, +rot, +links}, +more}:
      nominal_parts(more, tiles, b, pw)
    case Con{Game.Tile{Game.Conveyor{}, +x, +y, +rot, +links}, +more}:
      M.joined(nomp(M.port_track(M.is_sink(b, x, y, rot), 18790482, rot, tiles, x, y)),
        nominal(M.parts(more, tiles, M.Nominal{}, b, pw)),
        track_nom(M.is_sink(b, x, y, rot), 18790482, rot, tiles, x, y), nominal_parts(more, tiles, b, pw))
    case Con{Game.Tile{Game.Titanium{}, +x, +y, +rot, +links}, +more}:
      M.joined(nomp(M.port_track(M.is_sink(b, x, y, rot), 43003360, rot, tiles, x, y)),
        nominal(M.parts(more, tiles, M.Nominal{}, b, pw)),
        track_nom(M.is_sink(b, x, y, rot), 43003360, rot, tiles, x, y), nominal_parts(more, tiles, b, pw))
    case Con{Game.Tile{Game.Node{}, +x, +y, +rot, +links}, +more}:
      nominal_parts(more, tiles, b, pw)

def fresh_kind(p: M.Part) -> {kind(M.fresh(p)) == pkind(p) : Sort}:
  match p:
    case M.Track{speed, exit, aligned}:
      {==}
    case M.Oven{on, gain, full, outs}:
      {==}
    case M.Fixed{}:
      {==}

def fresh_kinds(ps: +List<M.Part>) -> {ckinds(M.fresh_all(ps)) == pkinds(ps) : +List<Sort>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +rest}:
      %fresh_kind(p) : {ckinds(M.fresh_all(p <> rest)) == _ <> pkinds(rest) : +List<Sort>}
      Equal.cong(+List<Sort>, +List<Sort>, z => kind(M.fresh(p)) <> z, ckinds(M.fresh_all(rest)), pkinds(rest),
        fresh_kinds(rest))

def fresh_small(ps: +List<M.Part>) -> M.Yes(allsmall(M.fresh_all(ps))):
  match ps:
    case Nil{}:
      {==}
    case Con{M.Track{speed, exit, aligned}, +rest}:
      fresh_small(rest)
    case Con{M.Oven{on, gain, full, outs}, +rest}:
      fresh_small(rest)
    case Con{M.Fixed{}, +rest}:
      fresh_small(rest)

def fresh_phi(ps: +List<M.Part>) -> {phi(M.fresh_all(ps)) == 0n : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{M.Track{speed, exit, aligned}, +rest}:
      fresh_phi(rest)
    case Con{M.Oven{on, gain, full, outs}, +rest}:
      fresh_phi(rest)
    case Con{M.Fixed{}, +rest}:
      fresh_phi(rest)

def fresh_taint(ps: +List<M.Part>, +P: +List<M.Part>, +port: Maybe<&2, Nat>, +j: Nat) -> TL(P, port, M.fresh_all(ps), j):
  match ps:
    case Nil{}:
      Unit{}
    case Con{M.Track{speed, exit, aligned}, +rest}:
      (Unit{}, fresh_taint(rest, P, port, 1n+j))
    case Con{M.Oven{on, gain, full, outs}, +rest}:
      (Unit{}, fresh_taint(rest, P, port, 1n+j))
    case Con{M.Fixed{}, +rest}:
      (Unit{}, fresh_taint(rest, P, port, 1n+j))

# The first update order names each index at most once.
def bump_le1(p: Maybe<&2, M.Part>) -> Le(bump(p), 1n):
  match p:
    case None{}:
      {==}
    case Some{M.Track{speed, exit, aligned}}:
      {==}
    case Some{M.Oven{on, gain, full, outs}}:
      {==}
    case Some{M.Fixed{}}:
      {==}

def owif_le(b: Bool, +P: +List<M.Part>, +x: Nat) -> Le(ow.if(b, P, x), 1n):
  match b:
    case True{}:
      bump_le1(List.get(&2, M.Part, P, x))
    case False{}:
      {==}

def ow_ne(+P: +List<M.Part>, +o: Nat, +x: Nat, ne: {x == o : Nat} -> Empty) -> {ow(P, o, x) == 0n : Nat}:
  %Equal.sym(Bool, Nat.is_eq(x, o), False{}, A.is_eq_false_of_ne(x, o, ne)) : {ow.if(_, P, x) == 0n : Nat}
  {==}

def ow_lt(+P: +List<M.Part>, +o: Nat, +x: Nat, lt: M.Yes(Nat.is_lt(o, x))) -> {ow(P, o, x) == 0n : Nat}:
  ow_ne(P, o, x, e => A.true_false(Equal.trans(Bool, True{}, Nat.is_lt(o, o), False{},
    Equal.sym(Bool, Nat.is_lt(o, o), True{}, (%e : {Nat.is_lt(o, _) == True{} : Bool}; lt)), A.lt_irrefl(o))))

def below_cons(+P: +List<M.Part>, +o: Nat, +x: Nat, +t: +List<Nat>, lt: M.Yes(Nat.is_lt(o, x)),
  r: {occ(P, o, t) == 0n : Nat}) -> {occ(P, o, x <> t) == 0n : Nat}:
  %Equal.sym(Nat, ow(P, o, x), 0n, ow_lt(P, o, x, lt)) : {Nat.add(_, occ(P, o, t)) == 0n : Nat}
  r

def lt_up(+o: Nat, +k: Nat, lt: M.Yes(Nat.is_lt(o, k))) -> M.Yes(Nat.is_lt(o, 1n+k)):
  A.lt_trans(o, k, 1n+k, lt, A.lt_succ(k))

def below(rest: +List<Game.Tile>, +k: Nat, +o: Nat, +P: +List<M.Part>, +lt: M.Yes(Nat.is_lt(o, k))) ->
    {occ(P, o, M.order(rest, k)) == 0n : Nat}:
  match rest:
    case Nil{}:
      below_cons(P, o, k, [1n+k, 2n+k], lt,
        below_cons(P, o, 1n+k, [2n+k], lt_up(o, k, lt),
          below_cons(P, o, 2n+k, Nil{}, lt_up(o, 1n+k, lt_up(o, k, lt)), {==})))
    case Con{Game.Tile{Game.Node{}, x, y, rot, links}, +more}:
      below(more, 1n+k, o, P, lt_up(o, k, lt))
    case Con{Game.Tile{Game.Smelter{}, +x, +y, +rot, +links}, +more}:
      below_cons(P, o, k, M.order(more, 1n+k), lt, below(more, 1n+k, o, P, lt_up(o, k, lt)))
    case Con{Game.Tile{Game.Conveyor{}, +x, +y, +rot, +links}, +more}:
      below_cons(P, o, k, M.order(more, 1n+k), lt, below(more, 1n+k, o, P, lt_up(o, k, lt)))
    case Con{Game.Tile{Game.Titanium{}, +x, +y, +rot, +links}, +more}:
      below_cons(P, o, k, M.order(more, 1n+k), lt, below(more, 1n+k, o, P, lt_up(o, k, lt)))

def once_cons(+P: +List<M.Part>, +o: Nat, +x: Nat, +t: +List<Nat>, d: {x == o : Nat} | ({x == o : Nat} -> Empty),
  z: {x == o : Nat} -> {occ(P, o, t) == 0n : Nat}, ih: Le(occ(P, o, t), 1n)) -> Le(occ(P, o, x <> t), 1n):
  match d:
    case Inl{e}:
      (%Equal.sym(Nat, occ(P, o, t), 0n, z(e)) : Le(Nat.add(ow(P, o, x), _), 1n);
       (%Equal.sym(Nat, Nat.add(ow(P, o, x), 0n), ow(P, o, x), A.add_zero(ow(P, o, x))) : Le(_, 1n);
        owif_le(Nat.is_eq(x, o), P, x)))
    case Inr{ne}:
      (%Equal.sym(Nat, ow(P, o, x), 0n, ow_ne(P, o, x, ne)) : Le(Nat.add(_, occ(P, o, t)), 1n); ih)

def at_k(+o: Nat, +k: Nat, e: {k == o : Nat}) -> M.Yes(Nat.is_lt(o, 1n+k)):
  (%e : {Nat.is_lt(_, 1n+k) == True{} : Bool}; A.lt_succ(k))

def one_order(rest: +List<Game.Tile>, +k: Nat, +o: Nat, +P: +List<M.Part>) -> Le(occ(P, o, M.order(rest, k)), 1n):
  match rest:
    case Nil{}:
      once_cons(P, o, k, [1n+k, 2n+k], A.dec_eq(k, o),
        +e => below_cons(P, o, 1n+k, [2n+k], at_k(o, k, e), below_cons(P, o, 2n+k, Nil{}, lt_up(o, 1n+k, at_k(o, k, e)), {==})),
        once_cons(P, o, 1n+k, [2n+k], A.dec_eq(1n+k, o),
          e => below_cons(P, o, 2n+k, Nil{}, at_k(o, 1n+k, e), {==}),
          once_cons(P, o, 2n+k, Nil{}, A.dec_eq(2n+k, o), e => {==}, A.zero_le(1n))))
    case Con{Game.Tile{Game.Node{}, x, y, rot, links}, +more}:
      one_order(more, 1n+k, o, P)
    case Con{Game.Tile{Game.Smelter{}, +x, +y, +rot, +links}, +more}:
      once_cons(P, o, k, M.order(more, 1n+k), A.dec_eq(k, o), e => below(more, 1n+k, o, P, at_k(o, k, e)),
        one_order(more, 1n+k, o, P))
    case Con{Game.Tile{Game.Conveyor{}, +x, +y, +rot, +links}, +more}:
      once_cons(P, o, k, M.order(more, 1n+k), A.dec_eq(k, o), e => below(more, 1n+k, o, P, at_k(o, k, e)),
        one_order(more, 1n+k, o, P))
    case Con{Game.Tile{Game.Titanium{}, +x, +y, +rot, +links}, +more}:
      once_cons(P, o, k, M.order(more, 1n+k), A.dec_eq(k, o), e => below(more, 1n+k, o, P, at_k(o, k, e)),
        one_order(more, 1n+k, o, P))

def allc_order(n: Nat, +j: Nat, +P: +List<M.Part>, +tiles: +List<Game.Tile>, +k: Nat) ->
    M.Yes(allc(n, j, P, M.order(tiles, k))):
  match n:
    case 0n:
      {==}
    case 1n+m:
      M.joined(Nat.is_le(occ(P, j, M.order(tiles, k)), 1n), allc(m, 1n+j, P, M.order(tiles, k)),
        one_order(tiles, k, j, P), allc_order(m, 1n+j, P, tiles, k))

def start_of(+tiles: +List<Game.Tile>, +b: M.Box, +q: Rate.Request, +fault: Bool) -> M.Live:
  M.Live{M.assemble(tiles, b, M.Nominal{}, q),
    M.State{M.start(M.assemble(tiles, b, M.Nominal{}, q)), M.order(tiles, 0n), 0n, 0n, 0n, fault}}

# The machine starts within the invariant, at zero potential.
def start_ok(+tiles: +List<Game.Tile>, b: M.Box, q: Rate.Request, +fault: Bool) ->
    M.Both(LI(start_of(tiles, b, q, fault)), {phil(start_of(tiles, b, q, fault)) == 0n : Nat}):
  match b:
    case M.Box{+left, +bottom, +right}:
      match q:
        case Rate.Request{+wanted, +coal, +sand}:
          ((nominal_parts(tiles, tiles, M.Box{left, bottom, right}, M.grid(tiles, tiles)),
            ((fresh_kinds(M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles))),
              fresh_small(M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles)))),
             (fresh_taint(M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles)),
                M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles)),
                M.port_of(M.find(tiles, 0n, 1n+left, 1n+bottom)), 0n),
              allc_order(plen(M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles))), 0n,
                M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles)), tiles, 0n)))),
           fresh_phi(M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles))))

def start_bound(+t: Nat, +tiles: +List<Game.Tile>, +b: M.Box, +q: Rate.Request, +fault: Bool,
  st: M.Both(LI(start_of(tiles, b, q, fault)), {phil(start_of(tiles, b, q, fault)) == 0n : Nat})) ->
    Le(Nat.mul(made_of(t, start_of(tiles, b, q, fault)), 40n), t):
  (ok, z) = st
  %A.add_zero(t) : Le(Nat.mul(made_of(t, start_of(tiles, b, q, fault)), 40n), _)
  %z : Le(Nat.mul(made_of(t, start_of(tiles, b, q, fault)), 40n), Nat.add(t, _))
  made_bound(t, start_of(tiles, b, q, fault), ok)

# ---- Part 2: at most one silicon per 40 ticks, whatever the print ----

law one_per_40:
  for +q: Rate.Request
  for +l: Game.Layout
  for +n: Nat
  for t: Nat
  Le(Nat.mul(made(Runs.job(q, l, n), t), 40n), t)

def one_per_40(q, l, n, t):
  match l:
    case Game.Layout{+w, +h, +tiles}:
      start_bound(t, tiles, M.box_of(tiles), M.split(q, Nat.sub(n, 1n)),
        Bool.not(M.trial(Game.Layout{w, h, tiles})),
        start_ok(tiles, M.box_of(tiles), M.split(q, Nat.sub(n, 1n)), Bool.not(M.trial(Game.Layout{w, h, tiles}))))

# ---- Part 3: the rate one print can serve ----

def le40_go(+m: Nat, +c: Nat, d: M.Yes(Nat.is_le(m, 1n+c)) | M.Yes(Nat.is_lt(1n+c, m)),
  h: Le(Nat.mul(40n, m), Nat.mul(40n, 1n+c))) -> Le(m, 1n+c):
  match d:
    case Inl{e}:
      e
    case Inr{lt}:
      Empty.absurd(Le(m, 1n+c), A.lt_not_le(Nat.mul(40n, 1n+c), Nat.mul(40n, m), A.mul_lt_mul_l(39n, 1n+c, m, lt), h))

# m <= 1 + c from m * 40 <= 40 * (1 + c).
def le40(+m: Nat, +c: Nat, h: Le(Nat.mul(m, 40n), Nat.mul(40n, 1n+c))) -> Le(m, 1n+c):
  le40_go(m, c, A.le_or_gt(m, 1n+c), (%A.mul_comm(m, 40n) : Le(_, Nat.mul(40n, 1n+c)); h))

# N * 40 <= D, from N * (40 * (1 + c)) <= D * m + c and m <= 1 + c.
def rate_go(+N: Nat, +D: Nat, +c: Nat, +m: Nat, d: M.Yes(Nat.is_le(Nat.mul(N, 40n), D)) | M.Yes(Nat.is_lt(D, Nat.mul(N, 40n))),
  cov: Le(Nat.mul(N, Nat.mul(40n, 1n+c)), Nat.add(Nat.mul(D, m), c)), mm: Le(m, 1n+c)) -> Le(Nat.mul(N, 40n), D):
  match d:
    case Inl{e}:
      e
    case Inr{lt}:
      Empty.absurd(Le(Nat.mul(N, 40n), D),
        A.lt_not_le(Nat.add(Nat.mul(D, 1n+c), c), Nat.add(Nat.mul(D, 1n+c), 1n+c),
          A.add_lt_add_l(Nat.mul(D, 1n+c), c, 1n+c, A.lt_succ(c)),
          A.le_trans(Nat.add(Nat.mul(D, 1n+c), 1n+c), Nat.mul(1n+D, 1n+c), Nat.add(Nat.mul(D, 1n+c), c),
            le_eq(Nat.add(Nat.mul(D, 1n+c), 1n+c), Nat.mul(1n+D, 1n+c), A.add_comm(Nat.mul(D, 1n+c), 1n+c)),
            A.le_trans(Nat.mul(1n+D, 1n+c), Nat.mul(N, Nat.mul(40n, 1n+c)), Nat.add(Nat.mul(D, 1n+c), c),
              (%A.mul_assoc(N, 40n, 1n+c) : Le(Nat.mul(1n+D, 1n+c), _);
               A.mul_le_mul_r(1n+D, Nat.mul(N, 40n), 1n+c, A.succ_le_of_lt(D, Nat.mul(N, 40n), lt))),
              A.le_trans(Nat.mul(N, Nat.mul(40n, 1n+c)), Nat.add(Nat.mul(D, m), c), Nat.add(Nat.mul(D, 1n+c), c), cov,
                A.add_le_add_r(Nat.mul(D, m), Nat.mul(D, 1n+c), c, A.mul_le_mul_l(D, m, 1n+c, mm)))))))

def one_oven_go(+w: Rate.Rate, +cr: Rate.Rate, +sr: Rate.Rate, +l: Game.Layout, +n: Nat,
  sus: C.sustained(~M.Live, ~M.step, ~M.silicon, Rate.num(Rate.per_tick(w)), Nat.mul(Rate.den(Rate.per_tick(w)), n),
    M.init(Runs.job(Rate.Request{w, cr, sr}, l, n)))) -> Best.Enough(Rate.Request{w, cr, sr}, n):
  (+c, all) = sus
  (%A.mul_comm(Rate.den(Rate.per_tick(w)), n) : Le(Nat.mul(Rate.num(Rate.per_tick(w)), 40n), _);
   rate_go(Rate.num(Rate.per_tick(w)), Nat.mul(Rate.den(Rate.per_tick(w)), n), c,
     made(Runs.job(Rate.Request{w, cr, sr}, l, n), Nat.mul(40n, 1n+c)),
     A.le_or_gt(Nat.mul(Rate.num(Rate.per_tick(w)), 40n), Nat.mul(Rate.den(Rate.per_tick(w)), n)),
     A.le_of_covers(Nat.mul(Rate.num(Rate.per_tick(w)), Nat.mul(40n, 1n+c)),
       Nat.add(Nat.mul(Nat.mul(Rate.den(Rate.per_tick(w)), n), made(Runs.job(Rate.Request{w, cr, sr}, l, n), Nat.mul(40n, 1n+c))), c),
       all(Nat.mul(40n, 1n+c))),
     le40(made(Runs.job(Rate.Request{w, cr, sr}, l, n), Nat.mul(40n, 1n+c)), c,
       one_per_40(Rate.Request{w, cr, sr}, l, n, Nat.mul(40n, 1n+c)))))

# Only one oven of a print ever crafts, so n copies serving q need num * 40 <= n * den.
law one_oven:
  for +q: Rate.Request
  for want: Best.Wants(q)
  for +l: Game.Layout
  for +n: Nat
  for works: Runs.runs(q, l, n)
  Best.Enough(q, n)

def one_oven(q, want, l, n, works):
  match q:
    case Rate.Request{+w, +cr, +sr}:
      (d, rest) = works
      one_oven_go(w, cr, sr, l, n, V.one_delivers(~M.Live, ~M.step, ~M.silicon, Rate.per_tick(w),
        M.init(Runs.job(Rate.Request{w, cr, sr}, l, n)), n, d))

def one_oven_law() -> Best.OneOven():
  q => want => l => n => works => one_oven(q, want, l, n, works)
