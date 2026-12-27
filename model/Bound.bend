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
  M.right(Place.valid(l), M.trial.tiles(Place.tiles(l)), e)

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
      Nat.add(pot(cells, e), Nat.add(Nat.mul(sold, 40n), ovens_at(P, todo)))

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
       (three(pot(cells, e), pot(List.set(&2, M.Cell, cells, i, c2), e), Nat.mul(sold, 40n), Nat.mul(sold, 40n),
          ovens_at(P, todo), ovens_at(P, M.wake(woke, i, todo)), wt(item),
          pot_set(cells, i, e, c2, wt(item), c, g, hi), A.le_refl(Nat.mul(sold, 40n)),
          at_wake(woke, P, i, todo, yw => belt_zero(P, cells, i, c, woke, g, fk, ew, yw))),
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
      (fine, (le_eq(Nat.add(pot(cells, e), Nat.add(40n, Nat.add(Nat.mul(sold, 40n), ovens_at(P, todo)))),
          Nat.add(40n, Nat.add(pot(cells, e), Nat.add(Nat.mul(sold, 40n), ovens_at(P, todo)))),
          A.add_left_comm(pot(cells, e), 40n, Nat.add(Nat.mul(sold, 40n), ovens_at(P, todo)))),
        A.le_refl(Nat.add(ovens_at(P, done), ovens_at(P, todo)))))
    case M.Coal{} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (fine, (A.le_refl(Nat.add(pot(cells, e), Nat.add(Nat.mul(sold, 40n), ovens_at(P, todo)))),
        A.le_refl(Nat.add(ovens_at(P, done), ovens_at(P, todo)))))
    case M.Sand{} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (fine, (A.le_refl(Nat.add(pot(cells, e), Nat.add(Nat.mul(sold, 40n), ovens_at(P, todo)))),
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

# ---- Putting an updated cell back ----

def SetOk(+P: +List<M.Part>, +i: Nat, +w0: M.Work, +base: Nat, +v: M.Work) -> Data:
  M.Both(Fine(P, v), M.Both(Le(Mw(P, v, None{}), Nat.add(base, Mw(P, w0, Some{i}))),
    Le(Dw(P, v), Nat.add(bump(List.get(&2, M.Part, P, i)), Dw(P, w0)))))

def mw_put(+cells: +List<M.Cell>, +i: Nat, +c: M.Cell, +s: Nat, +t1: Nat, +t2: Nat, le: Le(t1, t2)) ->
    Le(Nat.add(phi(List.set(&2, M.Cell, cells, i, c)), Nat.add(s, t1)),
      Nat.add(cellv(c), Nat.add(pot(cells, Some{i}), Nat.add(s, t2)))):
  %A.add_assoc(cellv(c), pot(cells, Some{i}), Nat.add(s, t2)) :
    Le(Nat.add(phi(List.set(&2, M.Cell, cells, i, c)), Nat.add(s, t1)), _)
  A.add_le_add(phi(List.set(&2, M.Cell, cells, i, c)), Nat.add(cellv(c), pot(cells, Some{i})),
    Nat.add(s, t1), Nat.add(s, t2), pot_put(cells, i, c), A.add_le_add_l(s, t1, t2, le))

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

def requeue_ok(gone: Bool, +c: M.Cell, +i: Nat, +P: +List<M.Part>, v: M.Work, +w0: M.Work, -k0: Sort, +base: Nat,
  fv: Fine(P, v), kc: {kind(c) == k0 : Sort}, sc: M.Yes(smallc(c)),
  lm: Le(Nat.add(cellv(c), Mw(P, v, Some{i})), Nat.add(base, Mw(P, w0, Some{i}))), ld: Le(Dw(P, v), Dw(P, w0)),
  ek: {List.get(&2, Sort, pkinds(P), i) == Some{k0} : Maybe<&2, Sort>}) ->
    SetOk(P, i, w0, base, M.requeue(gone, c, i, v)):
  match gone:
    case True{}:
      match v:
        case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          (+fk, fs) = fv
          ((kinds_put(cells, P, i, c, k0, fk, kc, ek), small_set(cells, i, c, fs, sc)),
           (A.le_trans(Mw(P, M.Work{List.set(&2, M.Cell, cells, i, c), done, M.swap(todo), sold, wrong, lost}, None{}),
              Nat.add(cellv(c), Mw(P, M.Work{cells, done, todo, sold, wrong, lost}, Some{i})),
              Nat.add(base, Mw(P, w0, Some{i})),
              mw_put(cells, i, c, Nat.mul(sold, 40n), ovens_at(P, M.swap(todo)), ovens_at(P, todo), at_swap(P, todo)),
              lm),
            A.le_trans(Nat.add(ovens_at(P, done), ovens_at(P, M.swap(todo))), Dw(P, w0),
              Nat.add(bump(List.get(&2, M.Part, P, i)), Dw(P, w0)),
              A.le_trans(Nat.add(ovens_at(P, done), ovens_at(P, M.swap(todo))),
                Nat.add(ovens_at(P, done), ovens_at(P, todo)), Dw(P, w0),
                A.add_le_add_l(ovens_at(P, done), ovens_at(P, M.swap(todo)), ovens_at(P, todo), at_swap(P, todo)),
                ld),
              A.le_add_l(bump(List.get(&2, M.Part, P, i)), Dw(P, w0)))))
    case False{}:
      match v:
        case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          (+fk, fs) = fv
          ((kinds_put(cells, P, i, c, k0, fk, kc, ek), small_set(cells, i, c, fs, sc)),
           (A.le_trans(Mw(P, M.Work{List.set(&2, M.Cell, cells, i, c), i <> done, todo, sold, wrong, lost}, None{}),
              Nat.add(cellv(c), Mw(P, M.Work{cells, done, todo, sold, wrong, lost}, Some{i})),
              Nat.add(base, Mw(P, w0, Some{i})),
              mw_put(cells, i, c, Nat.mul(sold, 40n), ovens_at(P, todo), ovens_at(P, todo),
                A.le_refl(ovens_at(P, todo))),
              lm),
            (%Equal.sym(Nat, Nat.add(Nat.add(bump(List.get(&2, M.Part, P, i)), ovens_at(P, done)), ovens_at(P, todo)), Nat.add(bump(List.get(&2, M.Part, P, i)), Nat.add(ovens_at(P, done), ovens_at(P, todo))),
               A.add_assoc(bump(List.get(&2, M.Part, P, i)), ovens_at(P, done), ovens_at(P, todo))) :
               Le(_, Nat.add(bump(List.get(&2, M.Part, P, i)), Dw(P, w0)))
             A.add_le_add_l(bump(List.get(&2, M.Part, P, i)), Nat.add(ovens_at(P, done), ovens_at(P, todo)),
               Dw(P, w0), ld))))

def settle_ok(+i: Nat, r: M.Moved, +P: +List<M.Part>, +w0: M.Work, -k0: Sort, +base: Nat,
  ek: {List.get(&2, Sort, pkinds(P), i) == Some{k0} : Maybe<&2, Sort>}, mo: MovedOk(P, Some{i}, k0, w0, base, r)) ->
    SetOk(P, i, w0, base, M.settle(i, r)):
  match r:
    case M.Moved{+c, +v}:
      (fv, m1) = mo
      (kc, m2) = m1
      (sc, m3) = m2
      (lm, ld) = m3
      requeue_ok(M.asleep(c), c, i, P, v, w0, k0, base, fv, kc, sc, lm, ld, ek)

# (b + x) + (p + (s + r)) <= F + (s + (b + r)) when x + p <= F.
def visit_arith(+b: Nat, +x: Nat, +p: Nat, +s: Nat, +r: Nat, +F: Nat, h: Le(Nat.add(x, p), F)) ->
    Le(Nat.add(Nat.add(b, x), Nat.add(p, Nat.add(s, r))), Nat.add(F, Nat.add(s, Nat.add(b, r)))):
  A.le_trans(Nat.add(Nat.add(b, x), Nat.add(p, Nat.add(s, r))), Nat.add(Nat.add(x, p), Nat.add(s, Nat.add(b, r))),
    Nat.add(F, Nat.add(s, Nat.add(b, r))),
    le_eq(Nat.add(Nat.add(b, x), Nat.add(p, Nat.add(s, r))), Nat.add(Nat.add(x, p), Nat.add(s, Nat.add(b, r))),
      (%Equal.sym(Nat, Nat.add(Nat.add(x, p), Nat.add(s, Nat.add(b, r))), Nat.add(x, Nat.add(p, Nat.add(s, Nat.add(b, r)))),
          A.add_assoc(x, p, Nat.add(s, Nat.add(b, r)))) :
         {Nat.add(Nat.add(b, x), Nat.add(p, Nat.add(s, r))) == _ : Nat}
       %A.add_left_comm(b, s, r) : {Nat.add(Nat.add(b, x), Nat.add(p, Nat.add(s, r))) == Nat.add(x, Nat.add(p, _)) : Nat}
       %A.add_left_comm(b, p, Nat.add(s, r)) :
         {Nat.add(Nat.add(b, x), Nat.add(p, Nat.add(s, r))) == Nat.add(x, _) : Nat}
       %A.add_assoc(x, b, Nat.add(p, Nat.add(s, r))) : {Nat.add(Nat.add(b, x), Nat.add(p, Nat.add(s, r))) == _ : Nat}
       %A.add_comm(b, x) : {Nat.add(Nat.add(b, x), Nat.add(p, Nat.add(s, r))) == Nat.add(_, Nat.add(p, Nat.add(s, r))) : Nat}
       {==})),
    A.add_le_add_r(Nat.add(x, p), F, Nat.add(s, Nat.add(b, r)), h))

# b + (d + r) <= d + (b + r)
def swap_le(+b: Nat, +d: Nat, +r: Nat) -> Le(Nat.add(b, Nat.add(d, r)), Nat.add(d, Nat.add(b, r))):
  le_eq(Nat.add(b, Nat.add(d, r)), Nat.add(d, Nat.add(b, r)), A.add_left_comm(b, d, r))

def visit_some(+P: +List<M.Part>, +i: Nat, +c: M.Cell, +fire: Bool, +cells: +List<M.Cell>,
  +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  so: SetOk(P, i, M.Work{cells, done, rest, sold, wrong, lost}, Nat.add(bump(List.get(&2, M.Part, P, i)), cellv(c)),
    M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))),
  pg: Le(Nat.add(cellv(c), pot(cells, Some{i})), phi(cells))) ->
    Step(P, None{}, M.Work{cells, done, i <> rest, sold, wrong, lost},
      M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})), 0n):
  (fv, r1) = so
  (lm, ld) = r1
  (fv, (A.le_trans(Mw(P, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost})), None{}), Nat.add(Nat.add(bump(List.get(&2, M.Part, P, i)), cellv(c)), Mw(P, M.Work{cells, done, rest, sold, wrong, lost}, Some{i})),
      Nat.add(phi(cells), Nat.add(Nat.mul(sold, 40n), Nat.add(bump(List.get(&2, M.Part, P, i)), ovens_at(P, rest)))),
      lm, visit_arith(bump(List.get(&2, M.Part, P, i)), cellv(c), pot(cells, Some{i}), Nat.mul(sold, 40n), ovens_at(P, rest), phi(cells), pg)),
    A.le_trans(Dw(P, M.settle(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}))), Nat.add(bump(List.get(&2, M.Part, P, i)), Dw(P, M.Work{cells, done, rest, sold, wrong, lost})), Nat.add(ovens_at(P, done), Nat.add(bump(List.get(&2, M.Part, P, i)), ovens_at(P, rest))),
      ld, swap_le(bump(List.get(&2, M.Part, P, i)), ovens_at(P, done), ovens_at(P, rest)))))

# One visit of the update order: the work measure and the smelter count never grow.
def visit_ok(cell: Maybe<&2, M.Cell>, +P: +List<M.Part>, +i: Nat, +fire: Bool, +cells: +List<M.Cell>,
  +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +g: {List.get(&2, M.Cell, cells, i) == cell : Maybe<&2, M.Cell>}, np: M.Yes(nominal(P)), +fine: FineC(P, cells)) ->
    Step(P, None{}, M.Work{cells, done, i <> rest, sold, wrong, lost},
      M.visit(cell, List.get(&2, M.Part, P, i), i, fire, M.Work{cells, done, rest, sold, wrong, lost}), 0n):
  match cell:
    case None{}:
      (fine, (A.add_le_add_l(phi(cells), Nat.add(Nat.mul(sold, 40n), ovens_at(P, rest)),
          Nat.add(Nat.mul(sold, 40n), Nat.add(bump(List.get(&2, M.Part, P, i)), ovens_at(P, rest))),
          A.add_le_add_l(Nat.mul(sold, 40n), ovens_at(P, rest),
            Nat.add(bump(List.get(&2, M.Part, P, i)), ovens_at(P, rest)),
            A.le_add_l(bump(List.get(&2, M.Part, P, i)), ovens_at(P, rest)))),
        (%Equal.sym(Nat, Nat.add(Nat.add(bump(List.get(&2, M.Part, P, i)), ovens_at(P, done)), ovens_at(P, rest)), Nat.add(bump(List.get(&2, M.Part, P, i)), Nat.add(ovens_at(P, done), ovens_at(P, rest))),
               A.add_assoc(bump(List.get(&2, M.Part, P, i)), ovens_at(P, done), ovens_at(P, rest))) :
           Le(_, Nat.add(ovens_at(P, done), Nat.add(bump(List.get(&2, M.Part, P, i)), ovens_at(P, rest))))
         swap_le(bump(List.get(&2, M.Part, P, i)), ovens_at(P, done), ovens_at(P, rest)))))
    case Some{+c}:
      (+fk, +fs) = fine
      visit_some(P, i, c, fire, cells, done, rest, sold, wrong, lost,
        settle_ok(i, M.update(List.get(&2, M.Part, P, i), c, fire, M.Work{cells, done, rest, sold, wrong, lost}), P,
          M.Work{cells, done, rest, sold, wrong, lost}, kind(c),
          Nat.add(bump(List.get(&2, M.Part, P, i)), cellv(c)), sort_at(cells, pkinds(P), i, c, g, fk),
          update_ok(List.get(&2, M.Part, P, i), c, P, Some{i}, fire, M.Work{cells, done, rest, sold, wrong, lost},
            nom_get(P, i, np), small_get(cells, i, c, g, fs), fine)),
        pot_get(cells, i, c, g))

def Inv(+P: +List<M.Part>, +w: M.Work, +q0: Nat, +d0: Nat) -> Data:
  M.Both(Fine(P, w), M.Both(Le(Mw(P, w, None{}), q0), Le(Dw(P, w), d0)))

def inv_step(+P: +List<M.Part>, +w: M.Work, +v: M.Work, +q0: Nat, +d0: Nat, st: Step(P, None{}, w, v, 0n),
  inv: Inv(P, w, q0, d0)) -> Inv(P, v, q0, d0):
  (fv, r1) = st
  (lm, ld) = r1
  (fw, r2) = inv
  (lq, ldd) = r2
  (fv, (A.le_trans(Mw(P, v, None{}), Mw(P, w, None{}), q0, lm, lq), A.le_trans(Dw(P, v), Dw(P, w), d0, ld, ldd)))

def visited(+P: +List<M.Part>, +i: Nat, +fire: Bool, +cells: +List<M.Cell>,
  +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +q0: Nat, +d0: Nat,
  np: M.Yes(nominal(P)), inv: Inv(P, M.Work{cells, done, i <> rest, sold, wrong, lost}, q0, d0)) ->
    Inv(P, M.visit(List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, P, i), i, fire,
      M.Work{cells, done, rest, sold, wrong, lost}), q0, d0):
  (+fine, r1) = inv
  inv_step(P, M.Work{cells, done, i <> rest, sold, wrong, lost},
    M.visit(List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, P, i), i, fire,
      M.Work{cells, done, rest, sold, wrong, lost}), q0, d0,
    visit_ok(List.get(&2, M.Cell, cells, i), P, i, fire, cells, done, rest, sold, wrong, lost, {==}, np, fine),
    (fine, r1))

# The whole update order.
def run_ok(fuel: Nat, +P: +List<M.Part>, +fire: Bool, w: M.Work, +q0: Nat, +d0: Nat, +np: M.Yes(nominal(P)),
  inv: Inv(P, w, q0, d0)) -> Inv(P, M.run(fuel, P, fire, w), q0, d0):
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
          run_ok(f, P, fire, M.visit(List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, P, i), i, fire,
              M.Work{cells, done, rest, sold, wrong, lost}), q0, d0, np,
            visited(P, i, fire, cells, done, rest, sold, wrong, lost, q0, d0, np, inv))

# ---- Feeding the ports: coal and sand weigh nothing ----

def FInv(+P: +List<M.Part>, f: M.Fill, +q0: Nat, +d0: Nat) -> Data:
  match f:
    case M.Fill{level, count, +w}:
      Inv(P, w, q0, d0)

def fed_ok(took: Maybe<&2, M.Work>, +P: +List<M.Part>, +level: Nat, +unit: Nat, +count: Nat, +w: M.Work,
  +item: M.Item, +q0: Nat, +d0: Nat, z: {wt(item) == 0n : Nat}, off: OffOk(P, None{}, w, took, wt(item)),
  inv: Inv(P, w, q0, d0)) -> FInv(P, M.fed(took, level, unit, count, w), q0, d0):
  match took:
    case Some{+v}:
      inv_step(P, w, v, q0, d0, (%z : Step(P, None{}, w, v, _); off), inv)
    case None{}:
      inv

def fill_go_ok(n: Nat, +P: +List<M.Part>, +port: Nat, +unit: Nat, +item: M.Item, f: M.Fill, +q0: Nat, +d0: Nat,
  +z: {wt(item) == 0n : Nat}, inv: FInv(P, f, q0, d0)) -> FInv(P, M.fill.go(n, port, unit, item, f), q0, d0):
  match n:
    case 0n:
      inv
    case 1n+p:
      match f:
        case M.Fill{+level, +count, +w}:
          (+fine, r1) = inv
          fill_go_ok(p, P, port, unit, item,
            M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, w), level, unit, count, w), q0, d0, z,
            fed_ok(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, w), P, level, unit, count, w, item,
              q0, d0, z, exits_ok(Nat.is_le(unit, level), P, None{}, M.Into{port, False{}}, item, w, fine), (fine, r1)))

def capped_ok(+unit: Nat, f: M.Fill, +P: +List<M.Part>, +q0: Nat, +d0: Nat, inv: FInv(P, f, q0, d0)) ->
    FInv(P, M.capped(unit, f), q0, d0):
  match f:
    case M.Fill{level, count, w}:
      inv

def fill_ok(f: M.Feed, +P: +List<M.Part>, +item: M.Item, +level: Nat, +w: M.Work, +q0: Nat, +d0: Nat,
  z: {wt(item) == 0n : Nat}, inv: Inv(P, w, q0, d0)) -> FInv(P, M.fill(f, item, level, w), q0, d0):
  match f:
    case M.Feed{None{}, +rate}:
      capped_ok(Rate.den(rate), M.Fill{Nat.add(Rate.num(rate), level), 0n, w}, P, q0, d0, inv)
    case M.Feed{Some{+i}, +rate}:
      capped_ok(Rate.den(rate), M.fill.go(3n, i, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}),
        P, q0, d0, fill_go_ok(3n, P, i, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}, q0, d0,
          z, inv))

# ---- One tick ----

def TickOk(+P: +List<M.Part>, +q0: Nat, +d0: Nat, r: M.After) -> Data:
  match r:
    case M.After{M.State{+cells, +order, coal, sand, clock, fault}, M.Report{sil, ci, si}}:
      M.Both(FineC(P, cells), M.Both(Le(Nat.add(Nat.mul(sil, 40n), phi(cells)), q0), Le(ovens_at(P, order), d0)))

def deliver_le(fault: Bool, +sold: Nat) -> Le(M.deliver(fault, sold), sold):
  match fault:
    case True{}:
      A.zero_le(sold)
    case False{}:
      A.le_refl(sold)

# d * 40 + p <= q from d <= s and p + (s * 40 + t) <= q.
def close_arith(+d: Nat, +s: Nat, +p: Nat, +t: Nat, +q: Nat, dl: Le(d, s),
  lq: Le(Nat.add(p, Nat.add(Nat.mul(s, 40n), t)), q)) -> Le(Nat.add(Nat.mul(d, 40n), p), q):
  A.le_trans(Nat.add(Nat.mul(d, 40n), p), Nat.add(p, Nat.add(Nat.mul(s, 40n), t)), q,
    (%A.add_comm(p, Nat.mul(d, 40n)) : Le(_, Nat.add(p, Nat.add(Nat.mul(s, 40n), t)))
     A.add_le_add_l(p, Nat.mul(d, 40n), Nat.add(Nat.mul(s, 40n), t),
       A.le_trans(Nat.mul(d, 40n), Nat.mul(s, 40n), Nat.add(Nat.mul(s, 40n), t),
         A.mul_le_mul_r(d, s, 40n, dl), A.le_add_r(Nat.mul(s, 40n), t)))),
    lq)

def close_ok(+parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, w: M.Work, +coal: Nat, +coal_in: Nat, +sand: Nat,
  +sand_in: Nat, +clock: Nat, +fault: Bool, +q0: Nat, +d0: Nat, inv: Inv(parts, w, q0, d0)) ->
    TickOk(parts, q0, d0, M.close(M.Machine{parts, cf, sf}, w, coal, coal_in, sand, sand_in, clock, fault)):
  match w:
    case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (fine, r1) = inv
      (lq, ld) = r1
      (fine, (close_arith(M.deliver(fault || (lost || (wrong || Bool.not(M.port_pure(cf, M.Coal{}, cells) &&
            M.port_pure(sf, M.Sand{}, cells)))), sold), sold, phi(cells), ovens_at(parts, todo), q0,
          deliver_le(fault || (lost || (wrong || Bool.not(M.port_pure(cf, M.Coal{}, cells) &&
            M.port_pure(sf, M.Sand{}, cells)))), sold), lq),
        (%Equal.sym(Nat, ovens_at(parts, List.reverse.go(&2, Nat, done, todo)),
            Nat.add(ovens_at(parts, done), ovens_at(parts, todo)), at_rev(parts, done, todo)) : Le(_, d0)
         ld)))

def with_sand_ok(+parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, f: M.Fill, +coal: Nat, +coal_in: Nat, +clock: Nat,
  +fault: Bool, +q0: Nat, +d0: Nat, +np: M.Yes(nominal(parts)), inv: FInv(parts, f, q0, d0)) ->
    TickOk(parts, q0, d0, M.with_sand(M.Machine{parts, cf, sf}, f, coal, coal_in, clock, fault)):
  match f:
    case M.Fill{+sand, +sand_in, +w}:
      close_ok(parts, cf, sf, M.run(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w),
        coal, coal_in, sand, sand_in, clock, fault, q0, d0,
        run_ok(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w, q0, d0, np, inv))

def with_coal_ok(+parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, f: M.Fill, +sand: Nat, +clock: Nat,
  +fault: Bool, +q0: Nat, +d0: Nat, +np: M.Yes(nominal(parts)), inv: FInv(parts, f, q0, d0)) ->
    TickOk(parts, q0, d0, M.with_coal(M.Machine{parts, cf, sf}, f, sand, clock, fault)):
  match f:
    case M.Fill{+coal, +coal_in, +w}:
      with_sand_ok(parts, cf, sf, M.fill(sf, M.Sand{}, sand, w), coal, coal_in, clock, fault, q0, d0, np,
        fill_ok(sf, parts, M.Sand{}, sand, w, q0, d0, {==}, inv))

def tick_ok(+parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, +cells: +List<M.Cell>, +order: +List<Nat>,
  +coal: Nat, +sand: Nat, +clock: Nat, +fault: Bool, +np: M.Yes(nominal(parts)), fine: FineC(parts, cells)) ->
    TickOk(parts, Nat.add(phi(cells), ovens_at(parts, order)), ovens_at(parts, order),
      M.tick(M.Machine{parts, cf, sf}, M.State{cells, order, coal, sand, clock, fault})):
  with_coal_ok(parts, cf, sf, M.fill(cf, M.Coal{}, coal, M.Work{cells, Nil{}, order, 0n, False{}, False{}}), sand,
    M.later(clock), fault, Nat.add(phi(cells), ovens_at(parts, order)), ovens_at(parts, order), np,
    fill_ok(cf, parts, M.Coal{}, coal, M.Work{cells, Nil{}, order, 0n, False{}, False{}},
      Nat.add(phi(cells), ovens_at(parts, order)), ovens_at(parts, order), {==},
      (fine, (A.le_refl(Nat.add(phi(cells), ovens_at(parts, order))), A.le_refl(ovens_at(parts, order))))))

# ---- Tick after tick ----

def LiveOk(+K: Nat, x: M.Live) -> Data:
  match x:
    case M.Live{M.Machine{+parts, cf, sf}, M.State{+cells, +order, coal, sand, clock, fault}}:
      M.Both(M.Yes(nominal(parts)), M.Both(Le(ovens_at(parts, order), K), FineC(parts, cells)))

def phil(x: M.Live) -> Nat:
  match x:
    case M.Live{m, M.State{+cells, order, coal, sand, clock, fault}}:
      phi(cells)

# p + o <= K + p when o <= K.
def comm_le(+p: Nat, +o: Nat, +K: Nat, le: Le(o, K)) -> Le(Nat.add(p, o), Nat.add(K, p)):
  %A.add_comm(p, K) : Le(Nat.add(p, o), _)
  A.add_le_add_l(p, o, K, le)

def after_ok(+parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, r: M.After, +K: Nat, +q0: Nat, +d0: Nat, +p0: Nat,
  +np: M.Yes(nominal(parts)), dk: Le(d0, K), bq: Le(q0, Nat.add(K, p0)), t: TickOk(parts, q0, d0, r)) ->
    M.Both(LiveOk(K, M.after(M.Machine{parts, cf, sf}, r)),
      Le(Nat.add(Nat.mul(M.silicon_in(M.report_of(r)), 40n), phil(M.after(M.Machine{parts, cf, sf}, r))),
        Nat.add(K, p0))):
  match r:
    case M.After{M.State{+cells, +order, coal, sand, clock, fault}, M.Report{+sil, ci, si}}:
      (fine, r1) = t
      (lq, lo) = r1
      ((np, (A.le_trans(ovens_at(parts, order), d0, K, lo, dk), fine)),
       A.le_trans(Nat.add(Nat.mul(sil, 40n), phi(cells)), q0, Nat.add(K, p0), lq, bq))

# One tick: 40 per silicon delivered plus the new potential is at most K plus the old.
def live_step(x: M.Live, +K: Nat, ok: LiveOk(K, x)) ->
    M.Both(LiveOk(K, M.step(x)), Le(Nat.add(Nat.mul(M.silicon(x), 40n), phil(M.step(x))), Nat.add(K, phil(x)))):
  match x:
    case M.Live{M.Machine{+parts, +cf, +sf}, M.State{+cells, +order, +coal, +sand, +clock, +fault}}:
      (+np, r1) = ok
      (+lo, fine) = r1
      after_ok(parts, cf, sf, M.tick(M.Machine{parts, cf, sf}, M.State{cells, order, coal, sand, clock, fault}), K,
        Nat.add(phi(cells), ovens_at(parts, order)), ovens_at(parts, order), phi(cells), np, lo,
        comm_le(phi(cells), ovens_at(parts, order), K, lo),
        tick_ok(parts, cf, sf, cells, order, coal, sand, clock, fault, np, fine))

def made_of(t: Nat, +x: M.Live) -> Nat:
  C.made(~M.Live, ~M.step, ~M.silicon, t, x)

# a + b <= (K + pK) + P from b <= pK + Q and a + Q <= K + P.
def made_arith(+a: Nat, +b: Nat, +K: Nat, +pK: Nat, +Q: Nat, +P: Nat, ih: Le(b, Nat.add(pK, Q)),
  st: Le(Nat.add(a, Q), Nat.add(K, P))) -> Le(Nat.add(a, b), Nat.add(Nat.add(K, pK), P)):
  A.le_trans(Nat.add(a, b), Nat.add(pK, Nat.add(a, Q)), Nat.add(Nat.add(K, pK), P),
    (%A.add_left_comm(a, pK, Q) : Le(Nat.add(a, b), _)
     A.add_le_add_l(a, b, Nat.add(pK, Q), ih)),
    (%A.add_comm(pK, K) : Le(Nat.add(pK, Nat.add(a, Q)), Nat.add(_, P))
     %Equal.sym(Nat, Nat.add(Nat.add(pK, K), P), Nat.add(pK, Nat.add(K, P)), A.add_assoc(pK, K, P)) :
       Le(Nat.add(pK, Nat.add(a, Q)), _)
     A.add_le_add_l(pK, Nat.add(a, Q), Nat.add(K, P), st)))

def made_next(+p: Nat, +x: M.Live, +K: Nat,
  st: M.Both(LiveOk(K, M.step(x)), Le(Nat.add(Nat.mul(M.silicon(x), 40n), phil(M.step(x))), Nat.add(K, phil(x)))),
  rec: LiveOk(K, M.step(x)) -> Le(Nat.mul(made_of(p, M.step(x)), 40n), Nat.add(Nat.mul(p, K), phil(M.step(x))))) ->
    Le(Nat.mul(made_of(1n+p, x), 40n), Nat.add(Nat.mul(1n+p, K), phil(x))):
  (lk, le) = st
  %Equal.sym(Nat, Nat.mul(Nat.add(M.silicon(x), made_of(p, M.step(x))), 40n),
    Nat.add(Nat.mul(M.silicon(x), 40n), Nat.mul(made_of(p, M.step(x)), 40n)),
    A.add_mul(M.silicon(x), made_of(p, M.step(x)), 40n)) : Le(_, Nat.add(Nat.mul(1n+p, K), phil(x)))
  made_arith(Nat.mul(M.silicon(x), 40n), Nat.mul(made_of(p, M.step(x)), 40n), K, Nat.mul(p, K), phil(M.step(x)),
    phil(x), rec(lk), le)

# Over t ticks: 40 per silicon is at most t * K plus the starting potential.
def made_bound(t: Nat, +x: M.Live, +K: Nat, ok: LiveOk(K, x)) ->
    Le(Nat.mul(made_of(t, x), 40n), Nat.add(Nat.mul(t, K), phil(x))):
  match t:
    case 0n:
      A.zero_le(phil(x))
    case 1n++p:
      made_next(p, x, K, live_step(x, K, ok), lk => made_bound(p, M.step(x), K, lk))

# ---- The start ----

def track_zero2(speed: U32, rot: Game.Rot, target: Maybe<&2, M.Spot>) ->
    {bump(Some{M.track(speed, rot, target)}) == 0n : Nat}:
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

# A belt part is no smelter.
def track_zero(port: Bool, +speed: U32, +rot: Game.Rot, +tiles: +List<Game.Tile>, +x: Nat, +y: Nat) ->
    {bump(Some{M.port_track(port, speed, rot, tiles, x, y)}) == 0n : Nat}:
  match port:
    case True{}:
      {==}
    case False{}:
      track_zero2(speed, rot, M.find_at(tiles, M.front(rot, x, y)))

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

def skip(k: Nat, P: +List<M.Part>) -> +List<M.Part>:
  match k:
    case 0n:
      P
    case 1n+j:
      match P:
        case Nil{}:
          Nil{}
        case Con{h, t}:
          skip(j, t)

def head(P: +List<M.Part>) -> Maybe<&2, M.Part>:
  match P:
    case Nil{}:
      None{}
    case Con{h, t}:
      Some{h}

def tail(P: +List<M.Part>) -> +List<M.Part>:
  match P:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      t

def get_skip(P: +List<M.Part>, k: Nat) -> {List.get(&2, M.Part, P, k) == head(skip(k, P)) : Maybe<&2, M.Part>}:
  match P k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{h, t} 0n:
      {==}
    case Con{h, t} 1n+j:
      get_skip(t, j)

def skip_succ(P: +List<M.Part>, k: Nat) -> {skip(1n+k, P) == tail(skip(k, P)) : +List<M.Part>}:
  match P k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{h, t} 0n:
      {==}
    case Con{h, t} 1n+j:
      skip_succ(t, j)

def next_skip(+P: +List<M.Part>, +k: Nat, +Q: +List<M.Part>, d: {skip(k, P) == Q : +List<M.Part>}) ->
    {skip(1n+k, P) == tail(Q) : +List<M.Part>}:
  Equal.trans(+List<M.Part>, skip(1n+k, P), tail(skip(k, P)), tail(Q), skip_succ(P, k),
    Equal.cong(+List<M.Part>, +List<M.Part>, z => tail(z), skip(k, P), Q, d))

def at_head(+P: +List<M.Part>, +k: Nat, +xs: +List<Nat>, +Q: +List<M.Part>, d: {skip(k, P) == Q : +List<M.Part>}) ->
    {ovens_at(P, k <> xs) == Nat.add(bump(head(Q)), ovens_at(P, xs)) : Nat}:
  Equal.cong(Maybe<&2, M.Part>, Nat, z => Nat.add(bump(z), ovens_at(P, xs)), List.get(&2, M.Part, P, k), head(Q),
    Equal.trans(Maybe<&2, M.Part>, List.get(&2, M.Part, P, k), head(skip(k, P)), head(Q), get_skip(P, k),
      Equal.cong(+List<M.Part>, Maybe<&2, M.Part>, z => head(z), skip(k, P), Q, d)))

def at_belt(+P: +List<M.Part>, +k: Nat, +xs: +List<Nat>, +h: M.Part, +Q: +List<M.Part>, -n: Nat,
  d: {skip(k, P) == h <> Q : +List<M.Part>}, z: {bump(Some{h}) == 0n : Nat}, rest: {ovens_at(P, xs) == n : Nat}) ->
    {ovens_at(P, k <> xs) == n : Nat}:
  %rest : {ovens_at(P, k <> xs) == _ : Nat}
  %z : {ovens_at(P, k <> xs) == Nat.add(_, ovens_at(P, xs)) : Nat}
  at_head(P, k, xs, h <> Q, d)

# The update order names each smelter once.
def at_order(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>, +b: M.Box, +pw: M.Power, +k: Nat, +P: +List<M.Part>,
  +d: {skip(k, P) == M.parts(rest, tiles, M.Nominal{}, b, pw) : +List<M.Part>}) ->
    {ovens_at(P, M.order(rest, k)) == M.count_smelters(rest) : Nat}:
  match rest:
    case Nil{}:
      +d1 = next_skip(P, k, M.parts(Nil{}, tiles, M.Nominal{}, b, pw), d)
      +d2 = next_skip(P, 1n+k, tail(M.parts(Nil{}, tiles, M.Nominal{}, b, pw)), d1)
      Equal.trans(Nat, ovens_at(P, [k, 1n+k, 2n+k]), ovens_at(P, [1n+k, 2n+k]), 0n,
        at_head(P, k, [1n+k, 2n+k], M.parts(Nil{}, tiles, M.Nominal{}, b, pw), d),
        Equal.trans(Nat, ovens_at(P, [1n+k, 2n+k]), ovens_at(P, [2n+k]), 0n,
          at_head(P, 1n+k, [2n+k], tail(M.parts(Nil{}, tiles, M.Nominal{}, b, pw)), d1),
          at_head(P, 2n+k, Nil{}, tail(tail(M.parts(Nil{}, tiles, M.Nominal{}, b, pw))), d2)))
    case Con{Game.Tile{Game.Smelter{}, +x, +y, +rot, +links}, +more}:
      Equal.trans(Nat, ovens_at(P, k <> M.order(more, 1n+k)), 1n+ovens_at(P, M.order(more, 1n+k)),
        1n+M.count_smelters(more),
        at_head(P, k, M.order(more, 1n+k),
          M.parts(Con{Game.Tile{Game.Smelter{}, x, y, rot, links}, more}, tiles, M.Nominal{}, b, pw), d),
        A.succ_cong(ovens_at(P, M.order(more, 1n+k)), M.count_smelters(more),
          at_order(more, tiles, b, pw, 1n+k, P,
            next_skip(P, k, M.parts(Con{Game.Tile{Game.Smelter{}, x, y, rot, links}, more}, tiles, M.Nominal{}, b, pw),
              d))))
    case Con{Game.Tile{Game.Conveyor{}, +x, +y, +rot, +links}, +more}:
      at_belt(P, k, M.order(more, 1n+k), M.port_track(M.is_sink(b, x, y, rot), 18790482, rot, tiles, x, y),
        M.parts(more, tiles, M.Nominal{}, b, pw), M.count_smelters(more), d,
        track_zero(M.is_sink(b, x, y, rot), 18790482, rot, tiles, x, y),
        at_order(more, tiles, b, pw, 1n+k, P,
          next_skip(P, k, M.parts(Con{Game.Tile{Game.Conveyor{}, x, y, rot, links}, more}, tiles, M.Nominal{}, b, pw),
            d)))
    case Con{Game.Tile{Game.Titanium{}, +x, +y, +rot, +links}, +more}:
      at_belt(P, k, M.order(more, 1n+k), M.port_track(M.is_sink(b, x, y, rot), 43003360, rot, tiles, x, y),
        M.parts(more, tiles, M.Nominal{}, b, pw), M.count_smelters(more), d,
        track_zero(M.is_sink(b, x, y, rot), 43003360, rot, tiles, x, y),
        at_order(more, tiles, b, pw, 1n+k, P,
          next_skip(P, k, M.parts(Con{Game.Tile{Game.Titanium{}, x, y, rot, links}, more}, tiles, M.Nominal{}, b, pw),
            d)))
    case Con{Game.Tile{Game.Node{}, +x, +y, +rot, +links}, +more}:
      at_order(more, tiles, b, pw, 1n+k, P,
        next_skip(P, k, M.parts(Con{Game.Tile{Game.Node{}, x, y, rot, links}, more}, tiles, M.Nominal{}, b, pw), d))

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

def start_of(+tiles: +List<Game.Tile>, +b: M.Box, +q: Rate.Request, +fault: Bool) -> M.Live:
  M.Live{M.assemble(tiles, b, M.Nominal{}, q),
    M.State{M.start(M.assemble(tiles, b, M.Nominal{}, q)), M.order(tiles, 0n), 0n, 0n, 0n, fault}}

# The machine starts within the invariant, at zero potential.
def start_ok(+tiles: +List<Game.Tile>, b: M.Box, q: Rate.Request, +fault: Bool) ->
    M.Both(LiveOk(M.count_smelters(tiles), start_of(tiles, b, q, fault)), {phil(start_of(tiles, b, q, fault)) == 0n : Nat}):
  match b:
    case M.Box{+left, +bottom, +right}:
      match q:
        case Rate.Request{+wanted, +coal, +sand}:
          ((nominal_parts(tiles, tiles, M.Box{left, bottom, right}, M.grid(tiles, tiles)),
            (le_eq(ovens_at(M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles)),
                M.order(tiles, 0n)), M.count_smelters(tiles),
              at_order(tiles, tiles, M.Box{left, bottom, right}, M.grid(tiles, tiles), 0n,
                M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles)), {==})),
             (fresh_kinds(M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles))),
              fresh_small(M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles)))))),
           fresh_phi(M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles))))

def start_bound(+t: Nat, +tiles: +List<Game.Tile>, +b: M.Box, +q: Rate.Request, +fault: Bool,
  st: M.Both(LiveOk(M.count_smelters(tiles), start_of(tiles, b, q, fault)),
    {phil(start_of(tiles, b, q, fault)) == 0n : Nat})) ->
    Le(Nat.mul(made_of(t, start_of(tiles, b, q, fault)), 40n), Nat.mul(t, M.count_smelters(tiles))):
  (ok, z) = st
  %A.add_zero(Nat.mul(t, M.count_smelters(tiles))) :
    Le(Nat.mul(made_of(t, start_of(tiles, b, q, fault)), 40n), _)
  %z : Le(Nat.mul(made_of(t, start_of(tiles, b, q, fault)), 40n), Nat.add(Nat.mul(t, M.count_smelters(tiles)), _))
  made_bound(t, start_of(tiles, b, q, fault), M.count_smelters(tiles), ok)

# ---- Law 1: k smelters make at most k silicon per 40 ticks ----

law production:
  for +q: Rate.Request
  for +l: Game.Layout
  for +n: Nat
  for t: Nat
  Le(Nat.mul(made(Runs.job(q, l, n), t), 40n), Nat.mul(t, M.count_smelters(Place.tiles(l))))

def production(q, l, n, t):
  match l:
    case Game.Layout{+w, +h, +tiles}:
      start_bound(t, tiles, M.box_of(tiles), M.split(q, Nat.sub(n, 1n)),
        Bool.not(M.trial(Game.Layout{w, h, tiles})),
        start_ok(tiles, M.box_of(tiles), M.split(q, Nat.sub(n, 1n)), Bool.not(M.trial(Game.Layout{w, h, tiles}))))
