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
