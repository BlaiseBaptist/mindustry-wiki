import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Service.bend as Service
import ./Timing.bend as T

# The 2x6 print with two smelters (p_k2_cost127 of tests/model/law.bend) as a
# short machine: a tick of model/Blocks.bend on it is a tick of the short one
# (step_eq), for every luck, timing, supply and update order. Written by
# explore/two/gen.py; the invariant to come is in explore/two/INVARIANT.md.
#
#     S S      S2, the second smelter
#     S S
#     I N      I  inverted sorter set to sand: sand comes in here from the west
#     O C      O  sorter set to sand: coal comes in here; C  the outlet belt
#     S S      S1, the first smelter
#     S S
#
# Site indices: 0 S1, 1 S2, 2 sorter, 3 outlet belt, 4 inverted sorter, 5 node,
# 6 and 7 the titanium belts outside that bring coal and sand, 8 and 9 the
# belts the supply stands on, 10 the sink behind the outlet.

def two_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{B.Layout{2n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 0n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, coal},
     P.Inlet{0n, 3n, Game.West{}, M.Sand{}, sand}],
    [P.Outlet{1n, 2n, Game.East{}}],
    [Game.Link{1n, 3n}]}

# ---- The order of the neighbours: a block's four sides don't depend on it ----

def has_dir(ws: +List<B.Way>, +d: Game.Rot) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{B.Way{k, e}, r}:
      P.same_rot(e, d) || has_dir(r, d)

# No two neighbours on one side.
def spread(ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{k, d}, +r}:
      Bool.not(has_dir(r, d)) && spread(r)

def set_swap(x: B.Four, d: Game.Rot, e: Game.Rot, +j: Nat, +k: Nat, h: M.Yes(Bool.not(P.same_rot(e, d)))) ->
    {B.set4(B.set4(x, d, j), e, k) == B.set4(B.set4(x, e, k), d, j) : B.Four}:
  match x:
    case B.Four{a, b, c, f}:
      match d:
        case Game.East{}:
          match e:
            case Game.East{}:
              Empty.absurd({B.set4(B.set4(B.Four{a, b, c, f}, Game.East{}, j), Game.East{}, k) == B.set4(B.set4(B.Four{a, b, c, f}, Game.East{}, k), Game.East{}, j) : B.Four}, M.clash(h))
            case Game.North{}:
              {==}
            case Game.West{}:
              {==}
            case Game.South{}:
              {==}
        case Game.North{}:
          match e:
            case Game.East{}:
              {==}
            case Game.North{}:
              Empty.absurd({B.set4(B.set4(B.Four{a, b, c, f}, Game.North{}, j), Game.North{}, k) == B.set4(B.set4(B.Four{a, b, c, f}, Game.North{}, k), Game.North{}, j) : B.Four}, M.clash(h))
            case Game.West{}:
              {==}
            case Game.South{}:
              {==}
        case Game.West{}:
          match e:
            case Game.East{}:
              {==}
            case Game.North{}:
              {==}
            case Game.West{}:
              Empty.absurd({B.set4(B.set4(B.Four{a, b, c, f}, Game.West{}, j), Game.West{}, k) == B.set4(B.set4(B.Four{a, b, c, f}, Game.West{}, k), Game.West{}, j) : B.Four}, M.clash(h))
            case Game.South{}:
              {==}
        case Game.South{}:
          match e:
            case Game.East{}:
              {==}
            case Game.North{}:
              {==}
            case Game.West{}:
              {==}
            case Game.South{}:
              Empty.absurd({B.set4(B.set4(B.Four{a, b, c, f}, Game.South{}, j), Game.South{}, k) == B.set4(B.set4(B.Four{a, b, c, f}, Game.South{}, k), Game.South{}, j) : B.Four}, M.clash(h))

def not_or_l(a: Bool, b: Bool, h: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(a)):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def not_or_r(a: Bool, b: Bool, h: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(b)):
  match a:
    case True{}:
      Empty.absurd(M.Yes(Bool.not(b)), M.clash(h))
    case False{}:
      h

def not_or(a: Bool, b: Bool, h: M.Yes(Bool.not(a)), i: M.Yes(Bool.not(b))) -> M.Yes(Bool.not(a || b)):
  match a:
    case True{}:
      h
    case False{}:
      i

def and_yes(a: Bool, b: Bool, h: M.Yes(a), i: M.Yes(b)) -> M.Yes(a && b):
  match a:
    case True{}:
      i
    case False{}:
      h

def dir_of(w: Maybe<&2, B.Way>, +d: Game.Rot) -> Bool:
  match w:
    case None{}:
      False{}
    case Some{B.Way{k, e}}:
      P.same_rot(e, d)

def nth_dir(r: +List<B.Way>, n: Nat, +k: Nat, +e: Game.Rot, +d: Game.Rot, +h: M.Yes(Bool.not(has_dir(B.Way{k, e} <> r, d)))) ->
    M.Yes(Bool.not(dir_of(B.nth(B.Way{k, e} <> r, n), d))):
  match r:
    case Nil{}:
      not_or_l(P.same_rot(e, d), False{}, h)
    case Con{B.Way{+k2, +e2}, +r2}:
      match n:
        case 0n:
          not_or_l(P.same_rot(e, d), has_dir(B.Way{k2, e2} <> r2, d), h)
        case 1n+p:
          nth_dir(r2, p, k2, e2, d, not_or_r(P.same_rot(e, d), has_dir(B.Way{k2, e2} <> r2, d), h))

def drop_dir(r: +List<B.Way>, n: Nat, +k: Nat, +e: Game.Rot, +d: Game.Rot, +h: M.Yes(Bool.not(has_dir(B.Way{k, e} <> r, d)))) ->
    M.Yes(Bool.not(has_dir(B.drop(B.Way{k, e} <> r, n), d))):
  match r:
    case Nil{}:
      {==}
    case Con{B.Way{+k2, +e2}, +r2}:
      match n:
        case 0n:
          not_or_r(P.same_rot(e, d), has_dir(B.Way{k2, e2} <> r2, d), h)
        case 1n+(+p):
          not_or(P.same_rot(e, d), has_dir(B.drop(B.Way{k2, e2} <> r2, p), d),
            not_or_l(P.same_rot(e, d), has_dir(B.Way{k2, e2} <> r2, d), h),
            drop_dir(r2, p, k2, e2, d, not_or_r(P.same_rot(e, d), has_dir(B.Way{k2, e2} <> r2, d), h)))

def drop_spread(r: +List<B.Way>, n: Nat, +k: Nat, +e: Game.Rot, +h: M.Yes(spread(B.Way{k, e} <> r))) ->
    M.Yes(spread(B.drop(B.Way{k, e} <> r, n))):
  match r:
    case Nil{}:
      {==}
    case Con{B.Way{+k2, +e2}, +r2}:
      match n:
        case 0n:
          M.right(Bool.not(has_dir(B.Way{k2, e2} <> r2, e)), spread(B.Way{k2, e2} <> r2), h)
        case 1n+(+p):
          and_yes(Bool.not(has_dir(B.drop(B.Way{k2, e2} <> r2, p), e)), spread(B.drop(B.Way{k2, e2} <> r2, p)),
            drop_dir(r2, p, k2, e2, e, M.left(Bool.not(has_dir(B.Way{k2, e2} <> r2, e)), spread(B.Way{k2, e2} <> r2), h)), drop_spread(r2, p, k2, e2, M.right(Bool.not(has_dir(B.Way{k2, e2} <> r2, e)), spread(B.Way{k2, e2} <> r2), h)))

def pull(x: Maybe<&2, B.Way>, +k: Nat, +e: Game.Rot, +ds: +List<B.Way>, +rs: +List<B.Way>,
  h: M.Yes(Bool.not(dir_of(x, e))), +i: {B.four(B.cons_way(x, ds)) == B.four(rs) : B.Four}) ->
    {B.four(B.cons_way(x, B.Way{k, e} <> ds)) == B.set4(B.four(rs), e, k) : B.Four}:
  match x:
    case None{}:
      Equal.cong(B.Four, B.Four, y => B.set4(y, e, k), B.four(ds), B.four(rs), i)
    case Some{B.Way{+j, +d}}:
      %i : {B.set4(B.set4(B.four(ds), e, k), d, j) == B.set4(_, e, k) : B.Four}
      set_swap(B.four(ds), e, d, k, j, h)

def pulled(r: +List<B.Way>, n: Nat, +k: Nat, +e: Game.Rot, +h: M.Yes(spread(B.Way{k, e} <> r))) ->
    {B.four(B.cons_way(B.nth(B.Way{k, e} <> r, n), B.drop(B.Way{k, e} <> r, n))) == B.four(B.Way{k, e} <> r) : B.Four}:
  match r:
    case Nil{}:
      {==}
    case Con{B.Way{+k2, +e2}, +r2}:
      match n:
        case 0n:
          {==}
        case 1n+(+p):
          pull(B.nth(B.Way{k2, e2} <> r2, p), k, e, B.drop(B.Way{k2, e2} <> r2, p), B.Way{k2, e2} <> r2,
            nth_dir(r2, p, k2, e2, e, M.left(Bool.not(has_dir(B.Way{k2, e2} <> r2, e)), spread(B.Way{k2, e2} <> r2), h)),
            pulled(r2, p, k2, e2, M.right(Bool.not(has_dir(B.Way{k2, e2} <> r2, e)), spread(B.Way{k2, e2} <> r2), h)))

def four_cons(x: Maybe<&2, B.Way>, +a: +List<B.Way>, +b: +List<B.Way>, i: {B.four(a) == B.four(b) : B.Four}) ->
    {B.four(B.cons_way(x, a)) == B.four(B.cons_way(x, b)) : B.Four}:
  match x:
    case None{}:
      i
    case Some{B.Way{+j, +d}}:
      Equal.cong(B.Four, B.Four, y => B.set4(y, d, j), B.four(a), B.four(b), i)

def sides_same(cs: +List<Nat>, ws: +List<B.Way>, +h: M.Yes(spread(ws))) -> {B.four(B.permute(cs, ws)) == B.four(ws) : B.Four}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      match ws:
        case Nil{}:
          sides_same(r, Nil{}, h)
        case Con{B.Way{+k, +e}, +t}:
          Equal.trans(B.Four, B.four(B.cons_way(B.nth(B.Way{k, e} <> t, c), B.permute(r, B.drop(B.Way{k, e} <> t, c)))),
            B.four(B.cons_way(B.nth(B.Way{k, e} <> t, c), B.drop(B.Way{k, e} <> t, c))), B.four(B.Way{k, e} <> t),
            four_cons(B.nth(B.Way{k, e} <> t, c), B.permute(r, B.drop(B.Way{k, e} <> t, c)), B.drop(B.Way{k, e} <> t, c),
              sides_same(r, B.drop(B.Way{k, e} <> t, c), drop_spread(t, c, k, e, h))),
            pulled(t, c, k, e, h))

# Two neighbours: whether they change places.
def turned(cs: +List<Nat>) -> Bool:
  match cs:
    case Con{1n+c, r}:
      True{}
    case o:
      False{}

def pair(o: Bool, x: B.Way, y: B.Way) -> +List<B.Way>:
  match o:
    case False{}:
      [x, y]
    case True{}:
      [y, x]

def permute_nil(cs: +List<Nat>) -> {B.permute(cs, []) == [] : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{c, r}:
      permute_nil(r)

def permute_one(cs: +List<Nat>, +x: B.Way) -> {B.permute(cs, [x]) == [x] : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{c, +r}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => x <> t, B.permute(r, []), [], permute_nil(r))

def permute_two(cs: +List<Nat>, +x: B.Way, +y: B.Way) -> {B.permute(cs, [x, y]) == pair(turned(cs), x, y) : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => x <> t, B.permute(r, [y]), [y], permute_one(r, y))
    case Con{1n+c, +r}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => y <> t, B.permute(r, [x]), [x], permute_one(r, x))

# ---- The plant ----

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def outside(b: B.Block, x: Nat, y: Nat) -> B.Tile:
  B.Tile{b, x, y, Game.East{}, None{}, None{}, []}

def places() -> +List<B.Tile>:
  [outside(B.Smelter{}, 4n, 4n), outside(B.Smelter{}, 4n, 8n),
   B.Tile{B.Sorter{}, 4n, 6n, Game.East{}, Some{M.Sand{}}, None{}, []}, outside(B.Conveyor{}, 5n, 6n),
   B.Tile{B.Inverted{}, 4n, 7n, Game.East{}, Some{M.Sand{}}, None{}, []},
   B.Tile{B.Node{}, 5n, 7n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}]},
   outside(B.Titanium{}, 3n, 6n), outside(B.Titanium{}, 3n, 7n), outside(B.Conveyor{}, 2n, 6n),
   outside(B.Conveyor{}, 2n, 7n), outside(B.Void{}, 6n, 6n)]

def feeds2(r1: R.Rate, r2: R.Rate) -> +List<B.Feed>:
  [B.Feed{Some{6n}, Game.East{}, 8n, M.Coal{}, r1}, B.Feed{Some{7n}, Game.East{}, 9n, M.Sand{}, r2}]

def belt(speed: U32, x: B.Four) -> B.Part:
  B.track(speed, False{}, Game.East{}, B.pick4(x, Game.East{}), places())

def raw(v1: B.Part, v2: B.Part, x2: B.Four, x3: B.Four, x4: B.Four, x6: B.Four, x7: B.Four, x8: B.Four, x9: B.Four,
  fs: +List<B.Feed>) -> B.Plant:
  B.Plant{[v1, v2, B.Gate{B.Sort{}, Some{M.Sand{}}, x2}, belt(18790482, x3), B.Gate{B.Invert{}, Some{M.Sand{}}, x4}, B.Fixed{},
    belt(43003360, x6), belt(43003360, x7), belt(18790482, x8), belt(18790482, x9), B.Sink{}], fs}

# g, fu: a craft's gain per tick and its full mark. e1, e2: whether S1 and S2
# see their two neighbours in the other order.
def near1(e: Bool) -> +List<B.Way>:
  pair(e, way(2n, Game.North{}), way(3n, Game.North{}))

def near2(e: Bool) -> +List<B.Way>:
  pair(e, way(4n, Game.South{}), way(5n, Game.South{}))

def parts(+g: U32, +fu: U32, e1: Bool, e2: Bool) -> +List<B.Part>:
  [B.Oven{True{}, g, fu, near1(e1)}, B.Oven{True{}, g, fu, near2(e2)},
   B.Gate{B.Sort{}, Some{M.Sand{}}, B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}},
   B.Track{18790482, False{}, Game.East{}, Some{10n}, False{}},
   B.Gate{B.Invert{}, Some{M.Sand{}}, B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}}, B.Fixed{},
   B.Track{43003360, False{}, Game.East{}, Some{2n}, False{}}, B.Track{43003360, False{}, Game.East{}, Some{4n}, False{}},
   B.Track{18790482, False{}, Game.East{}, Some{6n}, True{}}, B.Track{18790482, False{}, Game.East{}, Some{7n}, True{}},
   B.Sink{}]

def gain_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      13421773
    case M.Nominal{}:
      1

def full_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      M.one()
    case M.Nominal{}:
      40

def turn1(l: B.Luck) -> Bool:
  match l:
    case B.Luck{o, u}:
      turned(B.row_at(o, 0n))

def turn2(l: B.Luck) -> Bool:
  match l:
    case B.Luck{o, u}:
      turned(B.row_at(o, 1n))

def ovens_same(t: M.Timing, e: Bool, +f: Bool, +r1: R.Rate, +r2: R.Rate) ->
    {raw(B.oven(t, True{}, near1(e)), B.oven(t, True{}, near2(f)), B.four([way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})]), B.four([way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})]), B.four([way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})]), B.four([way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})]), B.four([way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})]), B.four([way(6n, Game.East{}), way(9n, Game.North{})]), B.four([way(7n, Game.East{}), way(8n, Game.South{})]), feeds2(r1, r2)) ==
     B.Plant{parts(gain_of(t), full_of(t), e, f), feeds2(r1, r2)} : B.Plant}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# compile, for every timing, luck and supply.
def compiled(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {B.compile(B.Job{two_fed(c, s), t, l}) ==
     B.Plant{parts(gain_of(t), full_of(t), turn1(l), turn2(l)), feeds2(R.per_tick(c), R.per_tick(s))} : B.Plant}:
  match l:
    case B.Luck{+o, u}:
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 2n), [way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})])), B.four([way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})]), sides_same(B.row_at(o, 2n), [way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})], {==})) :
        {raw(B.oven(t, True{}, B.permute(B.row_at(o, 0n), [way(2n, Game.North{}), way(3n, Game.North{})])), B.oven(t, True{}, B.permute(B.row_at(o, 1n), [way(4n, Game.South{}), way(5n, Game.South{})])), _, B.four(B.permute(B.row_at(o, 3n), [way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})])), B.four(B.permute(B.row_at(o, 4n), [way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})])), B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})])), B.four(B.permute(B.row_at(o, 7n), [way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})])), B.four(B.permute(B.row_at(o, 8n), [way(6n, Game.East{}), way(9n, Game.North{})])), B.four(B.permute(B.row_at(o, 9n), [way(7n, Game.East{}), way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == B.Plant{parts(gain_of(t), full_of(t), turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s))} : B.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 3n), [way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})])), B.four([way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})]), sides_same(B.row_at(o, 3n), [way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})], {==})) :
        {raw(B.oven(t, True{}, B.permute(B.row_at(o, 0n), [way(2n, Game.North{}), way(3n, Game.North{})])), B.oven(t, True{}, B.permute(B.row_at(o, 1n), [way(4n, Game.South{}), way(5n, Game.South{})])), B.four([way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})]), _, B.four(B.permute(B.row_at(o, 4n), [way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})])), B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})])), B.four(B.permute(B.row_at(o, 7n), [way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})])), B.four(B.permute(B.row_at(o, 8n), [way(6n, Game.East{}), way(9n, Game.North{})])), B.four(B.permute(B.row_at(o, 9n), [way(7n, Game.East{}), way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == B.Plant{parts(gain_of(t), full_of(t), turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s))} : B.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 4n), [way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})])), B.four([way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})]), sides_same(B.row_at(o, 4n), [way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})], {==})) :
        {raw(B.oven(t, True{}, B.permute(B.row_at(o, 0n), [way(2n, Game.North{}), way(3n, Game.North{})])), B.oven(t, True{}, B.permute(B.row_at(o, 1n), [way(4n, Game.South{}), way(5n, Game.South{})])), B.four([way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})]), B.four([way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})]), _, B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})])), B.four(B.permute(B.row_at(o, 7n), [way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})])), B.four(B.permute(B.row_at(o, 8n), [way(6n, Game.East{}), way(9n, Game.North{})])), B.four(B.permute(B.row_at(o, 9n), [way(7n, Game.East{}), way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == B.Plant{parts(gain_of(t), full_of(t), turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s))} : B.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 6n), [way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})])), B.four([way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})]), sides_same(B.row_at(o, 6n), [way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})], {==})) :
        {raw(B.oven(t, True{}, B.permute(B.row_at(o, 0n), [way(2n, Game.North{}), way(3n, Game.North{})])), B.oven(t, True{}, B.permute(B.row_at(o, 1n), [way(4n, Game.South{}), way(5n, Game.South{})])), B.four([way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})]), B.four([way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})]), B.four([way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})]), _, B.four(B.permute(B.row_at(o, 7n), [way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})])), B.four(B.permute(B.row_at(o, 8n), [way(6n, Game.East{}), way(9n, Game.North{})])), B.four(B.permute(B.row_at(o, 9n), [way(7n, Game.East{}), way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == B.Plant{parts(gain_of(t), full_of(t), turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s))} : B.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 7n), [way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})])), B.four([way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})]), sides_same(B.row_at(o, 7n), [way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})], {==})) :
        {raw(B.oven(t, True{}, B.permute(B.row_at(o, 0n), [way(2n, Game.North{}), way(3n, Game.North{})])), B.oven(t, True{}, B.permute(B.row_at(o, 1n), [way(4n, Game.South{}), way(5n, Game.South{})])), B.four([way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})]), B.four([way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})]), B.four([way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})]), B.four([way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})]), _, B.four(B.permute(B.row_at(o, 8n), [way(6n, Game.East{}), way(9n, Game.North{})])), B.four(B.permute(B.row_at(o, 9n), [way(7n, Game.East{}), way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == B.Plant{parts(gain_of(t), full_of(t), turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s))} : B.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 8n), [way(6n, Game.East{}), way(9n, Game.North{})])), B.four([way(6n, Game.East{}), way(9n, Game.North{})]), sides_same(B.row_at(o, 8n), [way(6n, Game.East{}), way(9n, Game.North{})], {==})) :
        {raw(B.oven(t, True{}, B.permute(B.row_at(o, 0n), [way(2n, Game.North{}), way(3n, Game.North{})])), B.oven(t, True{}, B.permute(B.row_at(o, 1n), [way(4n, Game.South{}), way(5n, Game.South{})])), B.four([way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})]), B.four([way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})]), B.four([way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})]), B.four([way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})]), B.four([way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})]), _, B.four(B.permute(B.row_at(o, 9n), [way(7n, Game.East{}), way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == B.Plant{parts(gain_of(t), full_of(t), turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s))} : B.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 9n), [way(7n, Game.East{}), way(8n, Game.South{})])), B.four([way(7n, Game.East{}), way(8n, Game.South{})]), sides_same(B.row_at(o, 9n), [way(7n, Game.East{}), way(8n, Game.South{})], {==})) :
        {raw(B.oven(t, True{}, B.permute(B.row_at(o, 0n), [way(2n, Game.North{}), way(3n, Game.North{})])), B.oven(t, True{}, B.permute(B.row_at(o, 1n), [way(4n, Game.South{}), way(5n, Game.South{})])), B.four([way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})]), B.four([way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})]), B.four([way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})]), B.four([way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})]), B.four([way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})]), B.four([way(6n, Game.East{}), way(9n, Game.North{})]), _, feeds2(R.per_tick(c), R.per_tick(s))) == B.Plant{parts(gain_of(t), full_of(t), turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s))} : B.Plant}
      %Equal.sym(+List<B.Way>, B.permute(B.row_at(o, 0n), [way(2n, Game.North{}), way(3n, Game.North{})]), pair(turned(B.row_at(o, 0n)), way(2n, Game.North{}), way(3n, Game.North{})), permute_two(B.row_at(o, 0n), way(2n, Game.North{}), way(3n, Game.North{}))) :
        {raw(B.oven(t, True{}, _), B.oven(t, True{}, B.permute(B.row_at(o, 1n), [way(4n, Game.South{}), way(5n, Game.South{})])), B.four([way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})]), B.four([way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})]), B.four([way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})]), B.four([way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})]), B.four([way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})]), B.four([way(6n, Game.East{}), way(9n, Game.North{})]), B.four([way(7n, Game.East{}), way(8n, Game.South{})]), feeds2(R.per_tick(c), R.per_tick(s))) == B.Plant{parts(gain_of(t), full_of(t), turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s))} : B.Plant}
      %Equal.sym(+List<B.Way>, B.permute(B.row_at(o, 1n), [way(4n, Game.South{}), way(5n, Game.South{})]), pair(turned(B.row_at(o, 1n)), way(4n, Game.South{}), way(5n, Game.South{})), permute_two(B.row_at(o, 1n), way(4n, Game.South{}), way(5n, Game.South{}))) :
        {raw(B.oven(t, True{}, pair(turned(B.row_at(o, 0n)), way(2n, Game.North{}), way(3n, Game.North{}))), B.oven(t, True{}, _), B.four([way(0n, Game.South{}), way(3n, Game.East{}), way(4n, Game.North{}), way(6n, Game.West{})]), B.four([way(0n, Game.South{}), way(2n, Game.West{}), way(5n, Game.North{}), way(10n, Game.East{})]), B.four([way(1n, Game.North{}), way(2n, Game.South{}), way(5n, Game.East{}), way(7n, Game.West{})]), B.four([way(2n, Game.East{}), way(7n, Game.North{}), way(8n, Game.West{})]), B.four([way(4n, Game.East{}), way(6n, Game.South{}), way(9n, Game.West{})]), B.four([way(6n, Game.East{}), way(9n, Game.North{})]), B.four([way(7n, Game.East{}), way(8n, Game.South{})]), feeds2(R.per_tick(c), R.per_tick(s))) == B.Plant{parts(gain_of(t), full_of(t), turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s))} : B.Plant}
      ovens_same(t, turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n)), R.per_tick(c), R.per_tick(s))

# ---- The state, in short ----

# The items of a belt are of one kind, so their positions say all, front first.
type Pos is Data:
  P0{}
  P1{p: U32}
  P2{p: U32, q: U32}
  P3{p: U32, q: U32, r: U32}

def load(+i: M.Item, b: Pos) -> M.Load:
  match b:
    case P0{}:
      M.Empty{}
    case P1{p}:
      M.One{i, p}
    case P2{p, q}:
      M.Two{i, p, i, q}
    case P3{p, q, r}:
      M.Three{i, p, i, q, i, r}

# What S1 and S2 hold of an item, and whether its gate serves S2 next.
type Sk is Data:
  Sk{x: Nat, y: Nat, f: Bool}

# kc, ks: coal and sand. m, p, t: a smelter's silicon, progress and where its
# next search of the neighbours starts. b, l, n: items, lowest position and
# idle ticks of the outlet belt (o), the coal belt (c) and the sand belt (s).
# n8, n9: idle ticks of the two empty belts the supply stands on.
type Z is Data:
  Z{kc: Sk, ks: Sk, m1: Nat, p1: U32, t1: Nat, m2: Nat, p2: U32, t2: Nat, bo: Pos, lo: U32, no: Nat,
    bc: Pos, lc: U32, nc: Nat, bs: Pos, ls: U32, ns: Nat, n8: Nat, n9: Nat}

def flips(f: Bool) -> B.Cell:
  B.Flips{f, False{}, False{}, False{}}

def cells(z: Z) -> +List<B.Cell>:
  match z:
    case Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}:
      [B.Smelt{a1, s1, m1, p1, t1}, B.Smelt{a2, s2, m2, p2, t2}, flips(f), B.Belt{load(M.Silicon{}, bo), lo, no}, flips(h),
       B.Still{}, B.Belt{load(M.Coal{}, bc), lc, nc}, B.Belt{load(M.Sand{}, bs), ls, ns}, B.Belt{M.Empty{}, M.one(), n8},
       B.Belt{M.Empty{}, M.one(), n9}, B.Still{}]

# The work of a tick: no wrong item has left.
def work(z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> B.Work:
  B.Work{cells(z), done, todo, sold, False{}, lost}

type St is Data:
  St{z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool}

def wk(x: St) -> B.Work:
  match x:
    case St{z, done, todo, sold, lost}:
      work(z, done, todo, sold, lost)

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

# ---- An item at the end of a supply belt, in short ----

# r1, r2: S1 and S2 have room. With room in both they take turns.
def takes(r1: Bool, r2: Bool, k: Sk) -> Maybe<&2, Sk>:
  match r1 r2 k:
    case True{} True{} Sk{x, y, False{}}:
      Some{Sk{1n+x, y, True{}}}
    case True{} True{} Sk{x, y, True{}}:
      Some{Sk{x, 1n+y, False{}}}
    case True{} False{} Sk{x, y, f}:
      Some{Sk{1n+x, y, f}}
    case False{} True{} Sk{x, y, f}:
      Some{Sk{x, 1n+y, f}}
    case False{} False{} Sk{x, y, f}:
      None{}

def through(+k: Sk) -> Maybe<&2, Sk>:
  match k:
    case Sk{+x, +y, f}:
      takes(Nat.is_lt(x, 10n), Nat.is_lt(y, 10n), Sk{x, y, f})

# ---- A supply belt, in short ----

type Out is Data:
  Out{k: Sk, b: Pos, lo: U32}

def at1(end: Bool, g: Maybe<&2, Sk>, k: Sk, +p: U32) -> Out:
  match end g:
    case True{} Some{j}:
      Out{j, P0{}, M.one()}
    case _ _:
      Out{k, P1{p}, p}

def mv1(+k: Sk, +p: U32) -> Out:
  at1(U32.is_le(M.one(), p), through(k), k, p)

def stay2(k: Sk, +p: U32, +q: U32) -> Out:
  Out{k, P2{p, q}, M.lower(p, q)}

def at2(end: Bool, g: Maybe<&2, Sk>, k: Sk, +p: U32, +q: U32) -> Out:
  match end g:
    case True{} Some{j}:
      mv1(j, M.lead(q, fast(), M.one()))
    case _ _:
      stay2(k, p, M.follow(q, p, fast(), M.one()))

def mv2(+k: Sk, +p: U32, +q: U32) -> Out:
  at2(U32.is_le(M.one(), p), through(k), k, p, q)

def stay3(k: Sk, +p: U32, +q: U32, +r: U32) -> Out:
  Out{k, P3{p, q, r}, M.lower(M.lower(p, q), r)}

def stay3q(k: Sk, +p: U32, +q: U32, +r: U32) -> Out:
  stay3(k, p, q, M.follow(r, q, fast(), M.one()))

def at3(end: Bool, g: Maybe<&2, Sk>, k: Sk, +p: U32, +q: U32, +r: U32) -> Out:
  match end g:
    case True{} Some{j}:
      mv2(j, M.lead(q, fast(), M.one()), r)
    case _ _:
      stay3q(k, p, M.follow(q, p, fast(), M.one()), r)

def mv3(+k: Sk, +p: U32, +q: U32, +r: U32) -> Out:
  at3(U32.is_le(M.one(), p), through(k), k, p, q, r)

# The order after a belt's update: a belt that fell asleep leaves it.
def rest(gone: Bool, z: Z, k: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> St:
  match gone:
    case True{}:
      St{z, done, M.swap(todo), sold, lost}
    case False{}:
      St{z, k <> done, todo, sold, lost}

def nap(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def gavec(m: Maybe<&2, Sk>, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, B.Work>:
  match m:
    case Some{k}:
      Some{work(Z{k, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}
    case None{}:
      None{}

# What the gate does with an item once it has picked a side.
def handc(+k: B.Pick, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: B.Work, +f: Bool) -> B.Work:
  +v = B.flip(Some{2n}, k, B.Sides{f, False{}, False{}, False{}}, w)
  B.hand(2n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k), B.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)), B.cell_at(B.cells_of(v), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)),
    B.heading(k, Game.East{}), B.onward(Some{2n}, B.Sort{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}), M.Coal{}, v)

# The second gate hands it straight on.
def farc(+k: B.Pick, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: B.Work, +f: Bool) -> B.Work:
  +v = B.flip(Some{4n}, k, B.Sides{f, False{}, False{}, False{}}, w)
  B.hand(1n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k), B.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)), B.cell_at(B.cells_of(v), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)),
    B.heading(k, Game.North{}), B.onward(Some{4n}, B.Invert{}, B.onward(Some{2n}, B.Sort{}, B.From{6n, True{}, False{}, False{}, False{}, False{}})), M.Coal{}, v)

def gatec.TT(f: Bool, +a1: Nat, +a2: Nat, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(a1, 10n) == True{} : Bool}, +er2: {Nat.is_lt(a2, 10n) == True{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(True{}, True{}, Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match f:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(True{}, True{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(True{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(True{}, True{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(takes(True{}, True{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(True{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(takes(True{}, True{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{B.stored(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1}), False{}, Some{0n}, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{1n+a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(True{}, True{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(True{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(True{}, True{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(takes(True{}, True{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(True{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(takes(True{}, True{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{farc(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), h)} == Some{work(Z{Sk{a1, 1n+a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{B.stored(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2}), False{}, Some{1n}, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{a1, 1n+a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}

def gatec.TF(f: Bool, +a1: Nat, +a2: Nat, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(a1, 10n) == True{} : Bool}, +er2: {Nat.is_lt(a2, 10n) == False{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(True{}, False{}, Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match f:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(True{}, False{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(True{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(True{}, False{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(takes(True{}, False{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(True{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(takes(True{}, False{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{B.stored(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1}), False{}, Some{0n}, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{1n+a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(True{}, False{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(True{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(True{}, False{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(takes(True{}, False{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(True{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(takes(True{}, False{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{B.stored(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1}), False{}, Some{0n}, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{1n+a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}

def gatec.FT(f: Bool, +a1: Nat, +a2: Nat, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(a1, 10n) == False{} : Bool}, +er2: {Nat.is_lt(a2, 10n) == True{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(False{}, True{}, Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match f:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(False{}, True{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(False{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(False{}, True{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(takes(False{}, True{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(False{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(takes(False{}, True{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{farc(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), h)} == Some{work(Z{Sk{a1, 1n+a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{B.stored(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2}), False{}, Some{1n}, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{a1, 1n+a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(False{}, True{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(False{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(False{}, True{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(takes(False{}, True{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{handc(B.split(Game.South{}, B.taken(B.guard(False{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(takes(False{}, True{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{farc(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), h)} == Some{work(Z{Sk{a1, 1n+a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{B.stored(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2}), False{}, Some{1n}, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{a1, 1n+a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}

def gatec.FF(f: Bool, +a1: Nat, +a2: Nat, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(a1, 10n) == False{} : Bool}, +er2: {Nat.is_lt(a2, 10n) == False{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(False{}, False{}, Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match f:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(False{}, False{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(False{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, False{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(False{}, False{}, Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(_, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(Nat.is_lt(a2, 10n), B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(False{}, False{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.taken(B.guard(False{}, B.Smelt{1n+a1, s1, m1, p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{1n+a2, s2, m2, p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, True{}}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(False{}, False{}, Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}

def givec.at(r1: Bool, r2: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(a1, 10n) == r1 : Bool}, +er2: {Nat.is_lt(a2, 10n) == r2 : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(takes(r1, r2, Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match r1 r2:
    case True{} True{}:
      gatec.TT(f, a1, a2, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case True{} False{}:
      gatec.TF(f, a1, a2, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case False{} True{}:
      gatec.FT(f, a1, a2, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case False{} False{}:
      gatec.FF(f, a1, a2, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)

# The item goes to S1 and S2 in turn, to the one with room, or stays.
def givec(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(through(Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  givec.at(Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, {==}, g, fu, e1, e2, t, done, todo, sold, lost)

def givec.is(m: Maybe<&2, Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, e: {through(Sk{a1, a2, f}) == m : Maybe<&2, Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(m, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  %e : {B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(_, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
  givec(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)

def gaves(m: Maybe<&2, Sk>, +a1: Nat, +a2: Nat, +f: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, B.Work>:
  match m:
    case Some{k}:
      Some{work(Z{Sk{a1, a2, f}, k, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}
    case None{}:
      None{}

# What the gate does with an item once it has picked a side.
def hands(+k: B.Pick, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: B.Work, +f: Bool) -> B.Work:
  +v = B.flip(Some{4n}, k, B.Sides{f, False{}, False{}, False{}}, w)
  B.hand(2n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k), B.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)), B.cell_at(B.cells_of(v), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)),
    B.heading(k, Game.East{}), B.onward(Some{4n}, B.Invert{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}), M.Sand{}, v)

# The second gate hands it straight on.
def fars(+k: B.Pick, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: B.Work, +f: Bool) -> B.Work:
  +v = B.flip(Some{2n}, k, B.Sides{f, False{}, False{}, False{}}, w)
  B.hand(1n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k), B.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)), B.cell_at(B.cells_of(v), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)),
    B.heading(k, Game.South{}), B.onward(Some{2n}, B.Sort{}, B.onward(Some{4n}, B.Invert{}, B.From{7n, True{}, False{}, False{}, False{}, False{}})), M.Sand{}, v)

def gates.TT(h: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(s1, 10n) == True{} : Bool}, +er2: {Nat.is_lt(s2, 10n) == True{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(True{}, True{}, Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match h:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(True{}, True{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(True{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(True{}, True{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(takes(True{}, True{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(True{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(takes(True{}, True{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{fars(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), f)} == Some{work(Z{Sk{a1, a2, f}, Sk{1n+s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{B.stored(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1}), False{}, Some{0n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{a1, a2, f}, Sk{1n+s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(True{}, True{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(True{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(True{}, True{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(takes(True{}, True{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(True{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(takes(True{}, True{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{B.stored(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2}), False{}, Some{1n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{a1, a2, f}, Sk{s1, 1n+s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}

def gates.TF(h: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(s1, 10n) == True{} : Bool}, +er2: {Nat.is_lt(s2, 10n) == False{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(True{}, False{}, Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match h:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(True{}, False{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(True{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(True{}, False{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(takes(True{}, False{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(True{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(takes(True{}, False{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{fars(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), f)} == Some{work(Z{Sk{a1, a2, f}, Sk{1n+s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{B.stored(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1}), False{}, Some{0n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{a1, a2, f}, Sk{1n+s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(True{}, False{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(True{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(True{}, False{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(takes(True{}, False{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(True{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(takes(True{}, False{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{fars(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), f)} == Some{work(Z{Sk{a1, a2, f}, Sk{1n+s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{B.stored(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1}), False{}, Some{0n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{a1, a2, f}, Sk{1n+s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}

def gates.FT(h: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(s1, 10n) == False{} : Bool}, +er2: {Nat.is_lt(s2, 10n) == True{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(False{}, True{}, Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match h:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(False{}, True{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(False{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(False{}, True{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(takes(False{}, True{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(False{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(takes(False{}, True{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{B.stored(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2}), False{}, Some{1n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{a1, a2, f}, Sk{s1, 1n+s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(False{}, True{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(False{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(False{}, True{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(takes(False{}, True{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(False{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(takes(False{}, True{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{B.stored(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2}), False{}, Some{1n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Z{Sk{a1, a2, f}, Sk{s1, 1n+s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, B.Work>}
      {==}

def gates.FF(h: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(s1, 10n) == False{} : Bool}, +er2: {Nat.is_lt(s2, 10n) == False{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(False{}, False{}, Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match h:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(False{}, False{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(False{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(False{}, False{}, Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(_, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(Nat.is_lt(s2, 10n), B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(False{}, False{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {B.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, B.taken(B.guard(False{}, B.Smelt{a1, 1n+s1, m1, p1, t1})), Game.South{})), Game.North{}, B.taken(B.guard(_, B.Smelt{a2, 1n+s2, m2, p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(False{}, False{}, Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}

def gives.at(r1: Bool, r2: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(s1, 10n) == r1 : Bool}, +er2: {Nat.is_lt(s2, 10n) == r2 : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(takes(r1, r2, Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match r1 r2:
    case True{} True{}:
      gates.TT(h, a1, a2, f, s1, s2, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case True{} False{}:
      gates.TF(h, a1, a2, f, s1, s2, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case False{} True{}:
      gates.FT(h, a1, a2, f, s1, s2, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case False{} False{}:
      gates.FF(h, a1, a2, f, s1, s2, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)

# The item goes to S1 and S2 in turn, to the one with room, or stays.
def gives(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(through(Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  gives.at(Nat.is_lt(s1, 10n), Nat.is_lt(s2, 10n), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, {==}, g, fu, e1, e2, t, done, todo, sold, lost)

def gives.is(m: Maybe<&2, Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, e: {through(Sk{s1, s2, h}) == m : Maybe<&2, Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(m, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  %e : {B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(_, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
  gives(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)

# ---- Belt 6 ----

# After its update, before it is put back: the work still holds its old cell.
def movedc(o: Out, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Moved:
  match o:
    case Out{k, b, low}:
      B.Moved{B.Belt{load(M.Coal{}, b), low, 0n}, work(Z{k, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}

def putc(o: Out, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match o:
    case Out{k, b, low}:
      St{Z{k, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, b, low, 0n, bs, ls, ns, n8, n9}, 6n <> done, todo, sold, lost}

def settledc(o: Out, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.settle(6n, movedc(o, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)) == wk(putc(o, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, todo, sold, lost)) : B.Work}:
  match o:
    case Out{Sk{x, y, g}, b, low}:
      {==}

def go1c(end: Bool, m: Maybe<&2, Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {through(Sk{a1, a2, f}) == m : Maybe<&2, Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.one.go(B.exits(end, parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), M.Coal{}, p, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(at1(end, m, Sk{a1, a2, f}, p), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(Some{Sk{x, y, j}}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(Some{Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.one.go(_, M.Coal{}, p, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(at1(True{}, Some{Sk{x, y, j}}, Sk{a1, a2, f}, p), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      {==}
    case True{} None{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(None{}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.one.go(_, M.Coal{}, p, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(at1(True{}, None{}, Sk{a1, a2, f}, p), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      {==}

def move1c(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.move1(M.Coal{}, p, parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(mv1(Sk{a1, a2, f}, p), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  go1c(U32.is_le(M.one(), p), through(Sk{a1, a2, f}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, done, todo, sold, lost)

def go2c(end: Bool, m: Maybe<&2, Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {through(Sk{a1, a2, f}) == m : Maybe<&2, Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.two.go(B.exits(end, parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), M.Coal{}, p, M.Coal{}, q, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(at2(end, m, Sk{a1, a2, f}, p, q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(Some{Sk{x, y, j}}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(Some{Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.two.go(_, M.Coal{}, p, M.Coal{}, q, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(at2(True{}, Some{Sk{x, y, j}}, Sk{a1, a2, f}, p, q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      move1c(x, y, j, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, fast(), M.one()), done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(None{}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.two.go(_, M.Coal{}, p, M.Coal{}, q, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(at2(True{}, None{}, Sk{a1, a2, f}, p, q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      {==}

def move2c(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.move2(M.Coal{}, p, M.Coal{}, q, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(mv2(Sk{a1, a2, f}, p, q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  go2c(U32.is_le(M.one(), p), through(Sk{a1, a2, f}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, q, done, todo, sold, lost)

def go3c(end: Bool, m: Maybe<&2, Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {through(Sk{a1, a2, f}) == m : Maybe<&2, Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.three.go(B.exits(end, parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), M.Coal{}, p, M.Coal{}, q, M.Coal{}, r, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(at3(end, m, Sk{a1, a2, f}, p, q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(Some{Sk{x, y, j}}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(Some{Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.three.go(_, M.Coal{}, p, M.Coal{}, q, M.Coal{}, r, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(at3(True{}, Some{Sk{x, y, j}}, Sk{a1, a2, f}, p, q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      move2c(x, y, j, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, fast(), M.one()), r, done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(None{}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.three.go(_, M.Coal{}, p, M.Coal{}, q, M.Coal{}, r, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(at3(True{}, None{}, Sk{a1, a2, f}, p, q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      {==}

def move3c(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.move3(M.Coal{}, p, M.Coal{}, q, M.Coal{}, r, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(mv3(Sk{a1, a2, f}, p, q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  go3c(U32.is_le(M.one(), p), through(Sk{a1, a2, f}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, q, r, done, todo, sold, lost)

# The update of belt 6, in short.
def vis6(z: Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      match bc:
        case P0{}:
          rest(Nat.is_eq(nap(nc), 60n), Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P0{}, M.one(), nap(nc), bs, ls, ns, n8, n9}, 6n, done, todo, sold, lost)
        case P1{+p}:
          putc(mv1(Sk{a1, a2, f}, M.lead(p, fast(), M.one())), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, todo, sold, lost)
        case P2{+p, +q}:
          putc(mv2(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, todo, sold, lost)
        case P3{+p, +q, +r}:
          putc(mv3(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, todo, sold, lost)

def idle6(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.requeue(gone, B.Belt{M.Empty{}, M.one(), d}, 6n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P0{}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     wk(rest(gone, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P0{}, M.one(), d, bs, ls, ns, n8, n9}, 6n, done, todo, sold, lost)) : B.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit6(bc: Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Belt{load(M.Coal{}, bc), lc, nc}}, Some{B.Track{43003360, False{}, Game.East{}, Some{2n}, False{}}}, parts(g, fu, e1, e2), t, 6n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     wk(vis6(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) : B.Work}:
  match bc:
    case P0{}:
      idle6(Nat.is_eq(nap(nc), 60n), nap(nc), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case P1{+p}:
      %Equal.sym(B.Moved, B.move1(M.Coal{}, M.lead(p, fast(), M.one()), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P1{p}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedc(mv1(Sk{a1, a2, f}, M.lead(p, fast(), M.one())), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P1{p}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), move1c(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P1{p}, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, fast(), M.one()), done, todo, sold, lost)) :
        {B.settle(6n, _) == wk(putc(mv1(Sk{a1, a2, f}, M.lead(p, fast(), M.one())), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, todo, sold, lost)) : B.Work}
      settledc(mv1(Sk{a1, a2, f}, M.lead(p, fast(), M.one())), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P1{p}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case P2{+p, +q}:
      %Equal.sym(B.Moved, B.move2(M.Coal{}, M.lead(p, fast(), M.one()), M.Coal{}, q, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P2{p, q}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedc(mv2(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P2{p, q}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), move2c(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P2{p, q}, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, fast(), M.one()), q, done, todo, sold, lost)) :
        {B.settle(6n, _) == wk(putc(mv2(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, todo, sold, lost)) : B.Work}
      settledc(mv2(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P2{p, q}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case P3{+p, +q, +r}:
      %Equal.sym(B.Moved, B.move3(M.Coal{}, M.lead(p, fast(), M.one()), M.Coal{}, q, M.Coal{}, r, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedc(mv3(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), move3c(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, fast(), M.one()), q, r, done, todo, sold, lost)) :
        {B.settle(6n, _) == wk(putc(mv3(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, todo, sold, lost)) : B.Work}
      settledc(mv3(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

# ---- Belt 7 ----

# After its update, before it is put back: the work still holds its old cell.
def moveds(o: Out, +a1: Nat, +a2: Nat, +f: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Moved:
  match o:
    case Out{k, b, low}:
      B.Moved{B.Belt{load(M.Sand{}, b), low, 0n}, work(Z{Sk{a1, a2, f}, k, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}

def puts(o: Out, +a1: Nat, +a2: Nat, +f: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match o:
    case Out{k, b, low}:
      St{Z{Sk{a1, a2, f}, k, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, b, low, 0n, n8, n9}, 7n <> done, todo, sold, lost}

def settleds(o: Out, +a1: Nat, +a2: Nat, +f: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.settle(7n, moveds(o, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)) == wk(puts(o, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, todo, sold, lost)) : B.Work}:
  match o:
    case Out{Sk{x, y, g}, b, low}:
      {==}

def go1s(end: Bool, m: Maybe<&2, Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {through(Sk{s1, s2, h}) == m : Maybe<&2, Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.one.go(B.exits(end, parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), M.Sand{}, p, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(at1(end, m, Sk{s1, s2, h}, p), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(Some{Sk{x, y, j}}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(Some{Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.one.go(_, M.Sand{}, p, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(at1(True{}, Some{Sk{x, y, j}}, Sk{s1, s2, h}, p), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      {==}
    case True{} None{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(None{}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.one.go(_, M.Sand{}, p, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(at1(True{}, None{}, Sk{s1, s2, h}, p), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      {==}

def move1s(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.move1(M.Sand{}, p, parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(mv1(Sk{s1, s2, h}, p), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  go1s(U32.is_le(M.one(), p), through(Sk{s1, s2, h}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, done, todo, sold, lost)

def go2s(end: Bool, m: Maybe<&2, Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {through(Sk{s1, s2, h}) == m : Maybe<&2, Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.two.go(B.exits(end, parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), M.Sand{}, p, M.Sand{}, q, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(at2(end, m, Sk{s1, s2, h}, p, q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(Some{Sk{x, y, j}}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(Some{Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.two.go(_, M.Sand{}, p, M.Sand{}, q, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(at2(True{}, Some{Sk{x, y, j}}, Sk{s1, s2, h}, p, q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      move1s(a1, a2, f, x, y, j, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, fast(), M.one()), done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(None{}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.two.go(_, M.Sand{}, p, M.Sand{}, q, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(at2(True{}, None{}, Sk{s1, s2, h}, p, q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      {==}

def move2s(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.move2(M.Sand{}, p, M.Sand{}, q, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(mv2(Sk{s1, s2, h}, p, q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  go2s(U32.is_le(M.one(), p), through(Sk{s1, s2, h}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, q, done, todo, sold, lost)

def go3s(end: Bool, m: Maybe<&2, Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {through(Sk{s1, s2, h}) == m : Maybe<&2, Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.three.go(B.exits(end, parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), M.Sand{}, p, M.Sand{}, q, M.Sand{}, r, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(at3(end, m, Sk{s1, s2, h}, p, q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(Some{Sk{x, y, j}}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(Some{Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.three.go(_, M.Sand{}, p, M.Sand{}, q, M.Sand{}, r, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(at3(True{}, Some{Sk{x, y, j}}, Sk{s1, s2, h}, p, q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      move2s(a1, a2, f, x, y, j, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, fast(), M.one()), r, done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(None{}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.three.go(_, M.Sand{}, p, M.Sand{}, q, M.Sand{}, r, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(at3(True{}, None{}, Sk{s1, s2, h}, p, q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}
      {==}

def move3s(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.move3(M.Sand{}, p, M.Sand{}, q, M.Sand{}, r, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(mv3(Sk{s1, s2, h}, p, q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : B.Moved}:
  go3s(U32.is_le(M.one(), p), through(Sk{s1, s2, h}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, q, r, done, todo, sold, lost)

# The update of belt 7, in short.
def vis7(z: Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      match bs:
        case P0{}:
          rest(Nat.is_eq(nap(ns), 60n), Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P0{}, M.one(), nap(ns), n8, n9}, 7n, done, todo, sold, lost)
        case P1{+p}:
          puts(mv1(Sk{s1, s2, h}, M.lead(p, fast(), M.one())), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, todo, sold, lost)
        case P2{+p, +q}:
          puts(mv2(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, todo, sold, lost)
        case P3{+p, +q, +r}:
          puts(mv3(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, todo, sold, lost)

def idle7(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.requeue(gone, B.Belt{M.Empty{}, M.one(), d}, 7n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P0{}, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     wk(rest(gone, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P0{}, M.one(), d, n8, n9}, 7n, done, todo, sold, lost)) : B.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit7(bs: Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Belt{load(M.Sand{}, bs), ls, ns}}, Some{B.Track{43003360, False{}, Game.East{}, Some{4n}, False{}}}, parts(g, fu, e1, e2), t, 7n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     wk(vis7(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) : B.Work}:
  match bs:
    case P0{}:
      idle7(Nat.is_eq(nap(ns), 60n), nap(ns), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, ns, n8, n9, done, todo, sold, lost)
    case P1{+p}:
      %Equal.sym(B.Moved, B.move1(M.Sand{}, M.lead(p, fast(), M.one()), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P1{p}, ls, ns, n8, n9}, done, todo, sold, lost)), moveds(mv1(Sk{s1, s2, h}, M.lead(p, fast(), M.one())), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P1{p}, ls, ns, n8, n9, done, todo, sold, lost), move1s(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P1{p}, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, fast(), M.one()), done, todo, sold, lost)) :
        {B.settle(7n, _) == wk(puts(mv1(Sk{s1, s2, h}, M.lead(p, fast(), M.one())), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, todo, sold, lost)) : B.Work}
      settleds(mv1(Sk{s1, s2, h}, M.lead(p, fast(), M.one())), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P1{p}, ls, ns, n8, n9, done, todo, sold, lost)
    case P2{+p, +q}:
      %Equal.sym(B.Moved, B.move2(M.Sand{}, M.lead(p, fast(), M.one()), M.Sand{}, q, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P2{p, q}, ls, ns, n8, n9}, done, todo, sold, lost)), moveds(mv2(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P2{p, q}, ls, ns, n8, n9, done, todo, sold, lost), move2s(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P2{p, q}, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, fast(), M.one()), q, done, todo, sold, lost)) :
        {B.settle(7n, _) == wk(puts(mv2(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, todo, sold, lost)) : B.Work}
      settleds(mv2(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P2{p, q}, ls, ns, n8, n9, done, todo, sold, lost)
    case P3{+p, +q, +r}:
      %Equal.sym(B.Moved, B.move3(M.Sand{}, M.lead(p, fast(), M.one()), M.Sand{}, q, M.Sand{}, r, fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P3{p, q, r}, ls, ns, n8, n9}, done, todo, sold, lost)), moveds(mv3(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P3{p, q, r}, ls, ns, n8, n9, done, todo, sold, lost), move3s(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P3{p, q, r}, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, fast(), M.one()), q, r, done, todo, sold, lost)) :
        {B.settle(7n, _) == wk(puts(mv3(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, todo, sold, lost)) : B.Work}
      settleds(mv3(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P3{p, q, r}, ls, ns, n8, n9, done, todo, sold, lost)

# ---- The outlet belt, in short: every item that reaches its end is sold ----

# x: silicon sold.
type Sold is Data:
  Sold{x: Nat, b: Pos, lo: U32}

def o1(end: Bool, x: Nat, +p: U32) -> Sold:
  match end:
    case False{}:
      Sold{x, P1{p}, p}
    case True{}:
      Sold{1n+x, P0{}, M.one()}

def ov1(x: Nat, +p: U32) -> Sold:
  o1(U32.is_le(M.one(), p), x, p)

def ostay2(x: Nat, +p: U32, +q: U32) -> Sold:
  Sold{x, P2{p, q}, M.lower(p, q)}

def o2(end: Bool, x: Nat, +p: U32, +q: U32) -> Sold:
  match end:
    case False{}:
      ostay2(x, p, M.follow(q, p, slow(), M.one()))
    case True{}:
      ov1(1n+x, M.lead(q, slow(), M.one()))

def ov2(x: Nat, +p: U32, +q: U32) -> Sold:
  o2(U32.is_le(M.one(), p), x, p, q)

def ostay3(x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  Sold{x, P3{p, q, r}, M.lower(M.lower(p, q), r)}

def ostay3q(x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  ostay3(x, p, q, M.follow(r, q, slow(), M.one()))

def o3(end: Bool, x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  match end:
    case False{}:
      ostay3q(x, p, M.follow(q, p, slow(), M.one()), r)
    case True{}:
      ov2(1n+x, M.lead(q, slow(), M.one()), r)

def ov3(x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  o3(U32.is_le(M.one(), p), x, p, q, r)

def movedo(o: Sold, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> B.Moved:
  match o:
    case Sold{x, b, low}:
      B.Moved{B.Belt{load(M.Silicon{}, b), low, 0n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, x, lost)}

def puto(o: Sold, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> St:
  match o:
    case Sold{x, b, low}:
      St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, b, low, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, 3n <> done, todo, x, lost}

def settledo(o: Sold, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> {B.settle(3n, movedo(o, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)) == wk(puto(o, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)) : B.Work}:
  match o:
    case Sold{x, b, low}:
      {==}

def go1o(end: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.one.go(B.exits(end, parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), M.Silicon{}, p, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(o1(end, sold, p), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      {==}

def move1o(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.move1(M.Silicon{}, p, parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(ov1(sold, p), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : B.Moved}:
  go1o(U32.is_le(M.one(), p), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, p, done, todo, sold, lost)

def go2o(end: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.two.go(B.exits(end, parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), M.Silicon{}, p, M.Silicon{}, q, slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(o2(end, sold, p, q), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move1o(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, slow(), M.one()), done, todo, 1n+sold, lost)

def move2o(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.move2(M.Silicon{}, p, M.Silicon{}, q, slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(ov2(sold, p, q), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : B.Moved}:
  go2o(U32.is_le(M.one(), p), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, p, q, done, todo, sold, lost)

def go3o(end: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.three.go(B.exits(end, parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), M.Silicon{}, p, M.Silicon{}, q, M.Silicon{}, r, slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(o3(end, sold, p, q, r), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : B.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move2o(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, slow(), M.one()), r, done, todo, 1n+sold, lost)

def move3o(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.move3(M.Silicon{}, p, M.Silicon{}, q, M.Silicon{}, r, slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(ov3(sold, p, q, r), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : B.Moved}:
  go3o(U32.is_le(M.one(), p), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, p, q, r, done, todo, sold, lost)

def vis3(z: Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      match bo:
        case P0{}:
          rest(Nat.is_eq(nap(no), 60n), Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, M.one(), nap(no), bc, lc, nc, bs, ls, ns, n8, n9}, 3n, done, todo, sold, lost)
        case P1{+p}:
          puto(ov1(sold, M.lead(p, slow(), M.one())), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)
        case P2{+p, +q}:
          puto(ov2(sold, M.lead(p, slow(), M.one()), q), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)
        case P3{+p, +q, +r}:
          puto(ov3(sold, M.lead(p, slow(), M.one()), q, r), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)

def idle3(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.requeue(gone, B.Belt{M.Empty{}, M.one(), d}, 3n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(rest(gone, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, M.one(), d, bc, lc, nc, bs, ls, ns, n8, n9}, 3n, done, todo, sold, lost)) : B.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit3(bo: Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Belt{load(M.Silicon{}, bo), lo, no}}, Some{B.Track{18790482, False{}, Game.East{}, Some{10n}, False{}}}, parts(g, fu, e1, e2), t, 3n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     wk(vis3(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) : B.Work}:
  match bo:
    case P0{}:
      idle3(Nat.is_eq(nap(no), 60n), nap(no), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case P1{+p}:
      %Equal.sym(B.Moved, B.move1(M.Silicon{}, M.lead(p, slow(), M.one()), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedo(ov1(sold, M.lead(p, slow(), M.one())), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost), move1o(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, slow(), M.one()), done, todo, sold, lost)) :
        {B.settle(3n, _) == wk(puto(ov1(sold, M.lead(p, slow(), M.one())), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)) : B.Work}
      settledo(ov1(sold, M.lead(p, slow(), M.one())), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)
    case P2{+p, +q}:
      %Equal.sym(B.Moved, B.move2(M.Silicon{}, M.lead(p, slow(), M.one()), M.Silicon{}, q, slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedo(ov2(sold, M.lead(p, slow(), M.one()), q), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost), move2o(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, slow(), M.one()), q, done, todo, sold, lost)) :
        {B.settle(3n, _) == wk(puto(ov2(sold, M.lead(p, slow(), M.one()), q), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)) : B.Work}
      settledo(ov2(sold, M.lead(p, slow(), M.one()), q), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)
    case P3{+p, +q, +r}:
      %Equal.sym(B.Moved, B.move3(M.Silicon{}, M.lead(p, slow(), M.one()), M.Silicon{}, q, M.Silicon{}, r, slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedo(ov3(sold, M.lead(p, slow(), M.one()), q, r), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost), move3o(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, slow(), M.one()), q, r, done, todo, sold, lost)) :
        {B.settle(3n, _) == wk(puto(ov3(sold, M.lead(p, slow(), M.one()), q, r), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)) : B.Work}
      settledo(ov3(sold, M.lead(p, slow(), M.one()), q, r), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)

# ---- The two empty belts, the gates, the node and the sink ----

def vis8(z: Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      rest(Nat.is_eq(nap(n8), 60n), Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, nap(n8), n9}, 8n, done, todo, sold, lost)

def idle8(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.requeue(gone, B.Belt{M.Empty{}, M.one(), d}, 8n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(rest(gone, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, d, n9}, 8n, done, todo, sold, lost)) : B.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit8(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Belt{M.Empty{}, M.one(), n8}}, Some{B.Track{18790482, False{}, Game.East{}, Some{6n}, True{}}}, parts(g, fu, e1, e2), t, 8n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(vis8(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) : B.Work}:
  idle8(Nat.is_eq(nap(n8), 60n), nap(n8), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

def vis9(z: Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      rest(Nat.is_eq(nap(n9), 60n), Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, nap(n9)}, 9n, done, todo, sold, lost)

def idle9(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.requeue(gone, B.Belt{M.Empty{}, M.one(), d}, 9n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(rest(gone, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, d}, 9n, done, todo, sold, lost)) : B.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit9(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Belt{M.Empty{}, M.one(), n9}}, Some{B.Track{18790482, False{}, Game.East{}, Some{7n}, True{}}}, parts(g, fu, e1, e2), t, 9n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(vis9(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) : B.Work}:
  idle9(Nat.is_eq(nap(n9), 60n), nap(n9), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

def visit2(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{flips(f)}, Some{B.Gate{B.Sort{}, Some{M.Sand{}}, B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}}}, parts(g, fu, e1, e2), t, 2n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 2n <> done, todo, sold, lost}) : B.Work}:
  {==}

def visit4(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{flips(h)}, Some{B.Gate{B.Invert{}, Some{M.Sand{}}, B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}}}, parts(g, fu, e1, e2), t, 4n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 4n <> done, todo, sold, lost}) : B.Work}:
  {==}

def visit5(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Still{}}, Some{B.Fixed{}}, parts(g, fu, e1, e2), t, 5n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 5n <> done, todo, sold, lost}) : B.Work}:
  {==}

def visit10(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Still{}}, Some{B.Sink{}}, parts(g, fu, e1, e2), t, 10n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 10n <> done, todo, sold, lost}) : B.Work}:
  {==}

# An index past the last block: the update loop is lost.
def visit11(+i: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(None{}, None{}, parts(g, fu, e1, e2), t, (11n+i), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, (11n+i) <> done, todo, sold, True{}}) : B.Work}:
  {==}

# ---- Two neighbours searched in turn, for any print ----

# Whether a place is looked at now: those from turn on first (late), then the rest.
def now(ge: Bool, +late: Bool) -> Bool:
  Bool.not(Bool.xor(ge, late))

def wanted(h: Bool) -> Maybe<&2, M.Item>:
  match h:
    case True{}:
      Some{M.Silicon{}}
    case False{}:
      None{}

def pick1(~T: Data, h: Bool, x: T, later: Maybe<&2, T>) -> Maybe<&2, T>:
  match h:
    case True{}:
      Some{x}
    case False{}:
      later

# l0, l1: turn is at most 0, at most 1. o0, o1: the first and second neighbour take it.
def pick2(~T: Data, +l0: Bool, +l1: Bool, +o0: Bool, +o1: Bool, +x: T, +y: T) -> Maybe<&2, T>:
  pick1(~T, now(l0, True{}) && o0, x, pick1(~T, now(l1, True{}) && o1, y,
    pick1(~T, now(l0, False{}) && o0, x, pick1(~T, now(l1, False{}) && o1, y, None{}))))

def takes_it(+ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, +d: Game.Rot) -> Bool:
  B.accepts(3n, ps, cs, Some{i}, List.get(&2, B.Part, ps, i), List.get(&2, B.Cell, cs, i), d, B.plain(me), M.Silicon{})

def first_w(ok: Bool) -> {B.first3(False{}, False{}, ok) == wanted(ok) : Maybe<&2, M.Item>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def wants_eq(+ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, d: Game.Rot, +ok: Bool,
  +e: {takes_it(ps, cs, me, i, d) == ok : Bool}) ->
    {B.wants(ps, cs, B.plain(me), B.silicon_only(), B.Way{i, d}) == wanted(ok) : Maybe<&2, M.Item>}:
  match d:
    case Game.East{}:
      %Equal.sym(Bool, takes_it(ps, cs, me, i, Game.East{}), ok, e) : {B.first3(False{}, False{}, _) == wanted(ok) : Maybe<&2, M.Item>}
      first_w(ok)
    case Game.North{}:
      %Equal.sym(Bool, takes_it(ps, cs, me, i, Game.North{}), ok, e) : {B.first3(False{}, False{}, _) == wanted(ok) : Maybe<&2, M.Item>}
      first_w(ok)
    case Game.West{}:
      %Equal.sym(Bool, takes_it(ps, cs, me, i, Game.West{}), ok, e) : {B.first3(False{}, False{}, _) == wanted(ok) : Maybe<&2, M.Item>}
      first_w(ok)
    case Game.South{}:
      %Equal.sym(Bool, takes_it(ps, cs, me, i, Game.South{}), ok, e) : {B.first3(False{}, False{}, _) == wanted(ok) : Maybe<&2, M.Item>}
      first_w(ok)

def due_eq(now: Bool, +ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +ok: Bool,
  +e: {takes_it(ps, cs, me, i, d) == ok : Bool}) ->
    {B.due(now, ps, cs, B.plain(me), B.silicon_only(), B.Way{i, d}) == wanted(now && ok) : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      wants_eq(ps, cs, me, i, d, ok, e)
    case False{}:
      {==}

def spot(+k: Nat, +i: Nat, +d: Game.Rot) -> B.Found:
  B.Found{k, i, d, M.Silicon{}}

def found_eq(h: Bool, +k: Nat, +i: Nat, +d: Game.Rot, later: Unit -> Maybe<&2, B.Found>) ->
    {B.found(wanted(h), B.Way{i, d}, k, later) == pick1(~B.Found, h, spot(k, i, d), later(Unit{})) : Maybe<&2, B.Found>}:
  match h:
    case True{}:
      {==}
    case False{}:
      {==}

def cong_pick(h: Bool, +x: B.Found, a: Maybe<&2, B.Found>, b: Maybe<&2, B.Found>, e: {a == b : Maybe<&2, B.Found>}) ->
    {pick1(~B.Found, h, x, a) == pick1(~B.Found, h, x, b) : Maybe<&2, B.Found>}:
  match h:
    case True{}:
      {==}
    case False{}:
      e

def seek2(+l0: Bool, +l1: Bool, +late: Bool, +turn: Nat, +ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +j: Nat, +c: Game.Rot,
  +o0: Bool, +o1: Bool, +e0: {takes_it(ps, cs, me, i, d) == o0 : Bool}, +e1: {takes_it(ps, cs, me, j, c) == o1 : Bool},
  +q0: {Nat.is_le(turn, 0n) == l0 : Bool}, +q1: {Nat.is_le(turn, 1n) == l1 : Bool}) ->
    {B.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, late, ps, cs, B.plain(me), B.silicon_only()) ==
     pick1(~B.Found, now(l0, late) && o0, spot(0n, i, d), pick1(~B.Found, now(l1, late) && o1, spot(1n, j, c), None{})) : Maybe<&2, B.Found>}:
  %q0 : {B.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, late, ps, cs, B.plain(me), B.silicon_only()) ==
     pick1(~B.Found, now(_, late) && o0, spot(0n, i, d), pick1(~B.Found, now(l1, late) && o1, spot(1n, j, c), None{})) : Maybe<&2, B.Found>}
  %q1 : {B.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, late, ps, cs, B.plain(me), B.silicon_only()) ==
     pick1(~B.Found, now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), pick1(~B.Found, now(_, late) && o1, spot(1n, j, c), None{})) : Maybe<&2, B.Found>}
  %Equal.sym(Maybe<&2, M.Item>, B.due(now(Nat.is_le(turn, 0n), late), ps, cs, B.plain(me), B.silicon_only(), B.Way{i, d}), wanted(now(Nat.is_le(turn, 0n), late) && o0),
      due_eq(now(Nat.is_le(turn, 0n), late), ps, cs, me, i, d, o0, e0)) :
    {B.found(_, B.Way{i, d}, 0n, u => B.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), B.silicon_only())) ==
     pick1(~B.Found, now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), pick1(~B.Found, now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{})) : Maybe<&2, B.Found>}
  Equal.trans(Maybe<&2, B.Found>,
    B.found(wanted(now(Nat.is_le(turn, 0n), late) && o0), B.Way{i, d}, 0n, u => B.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), B.silicon_only())),
    pick1(~B.Found, now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), B.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), B.silicon_only())),
    pick1(~B.Found, now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), pick1(~B.Found, now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{})),
    found_eq(now(Nat.is_le(turn, 0n), late) && o0, 0n, i, d, u => B.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), B.silicon_only())),
    cong_pick(now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), B.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), B.silicon_only()),
      pick1(~B.Found, now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{}),
      (%Equal.sym(Maybe<&2, M.Item>, B.due(now(Nat.is_le(turn, 1n), late), ps, cs, B.plain(me), B.silicon_only(), B.Way{j, c}), wanted(now(Nat.is_le(turn, 1n), late) && o1),
          due_eq(now(Nat.is_le(turn, 1n), late), ps, cs, me, j, c, o1, e1)) :
        {B.found(_, B.Way{j, c}, 1n, u => None{}) == pick1(~B.Found, now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{}) : Maybe<&2, B.Found>}
       found_eq(now(Nat.is_le(turn, 1n), late) && o1, 1n, j, c, u => None{}))))

def early2(a: Bool, b: Bool, +turn: Nat, +ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +j: Nat, +c: Game.Rot, +x: B.Found, +y: B.Found) ->
    {B.or_early(pick1(~B.Found, a, x, pick1(~B.Found, b, y, None{})), [B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), B.silicon_only()) ==
     pick1(~B.Found, a, x, pick1(~B.Found, b, y, B.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, False{}, ps, cs, B.plain(me), B.silicon_only()))) : Maybe<&2, B.Found>}:
  match a b:
    case True{} v:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# The whole search over two neighbours, for any print whose answers are known.
def scan2(+turn: Nat, +ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +j: Nat, +c: Game.Rot,
  +o0: Bool, +o1: Bool, +e0: {takes_it(ps, cs, me, i, d) == o0 : Bool}, +e1: {takes_it(ps, cs, me, j, c) == o1 : Bool}) ->
    {B.scan([B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), B.silicon_only()) ==
     pick2(~B.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), o0, o1, spot(0n, i, d), spot(1n, j, c)) : Maybe<&2, B.Found>}:
  +l0 = {Nat.is_le(turn, 0n) : Bool}
  +l1 = {Nat.is_le(turn, 1n) : Bool}
  +x = {spot(0n, i, d) : B.Found}
  +y = {spot(1n, j, c) : B.Found}
  %Equal.sym(Maybe<&2, B.Found>, B.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, True{}, ps, cs, B.plain(me), B.silicon_only()),
      pick1(~B.Found, now(l0, True{}) && o0, x, pick1(~B.Found, now(l1, True{}) && o1, y, None{})),
      seek2(l0, l1, True{}, turn, ps, cs, me, i, d, j, c, o0, o1, e0, e1, {==}, {==})) :
    {B.or_early(_, [B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), B.silicon_only()) == pick2(~B.Found, l0, l1, o0, o1, x, y) : Maybe<&2, B.Found>}
  %seek2(l0, l1, False{}, turn, ps, cs, me, i, d, j, c, o0, o1, e0, e1, {==}, {==}) :
    {B.or_early(pick1(~B.Found, now(l0, True{}) && o0, x, pick1(~B.Found, now(l1, True{}) && o1, y, None{})), [B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), B.silicon_only()) ==
     pick1(~B.Found, now(l0, True{}) && o0, x, pick1(~B.Found, now(l1, True{}) && o1, y, _)) : Maybe<&2, B.Found>}
  early2(now(l0, True{}) && o0, now(l1, True{}) && o1, turn, ps, cs, me, i, d, j, c, x, y)

# Handing over at the place found: h0 and h1 say what happens at each of them.
def emit_pick(l0: Bool, l1: Bool, o0: Bool, o1: Bool, +x: B.Found, +y: B.Found, +a: B.Sent, +b: B.Sent,
  +ps: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  h0: M.Yes(o0) -> {B.emit(Some{x}, ps, t, B.plain(me), w) == Some{a} : Maybe<&2, B.Sent>},
  h1: M.Yes(o1) -> {B.emit(Some{y}, ps, t, B.plain(me), w) == Some{b} : Maybe<&2, B.Sent>}) ->
    {B.emit(pick2(~B.Found, l0, l1, o0, o1, x, y), ps, t, B.plain(me), w) ==
     pick2(~B.Sent, l0, l1, o0, o1, a, b) : Maybe<&2, B.Sent>}:
  match l0 l1 o0 o1:
    case True{} True{} True{} True{}:
      h0({==})
    case True{} True{} True{} False{}:
      h0({==})
    case True{} True{} False{} True{}:
      h1({==})
    case True{} True{} False{} False{}:
      {==}
    case True{} False{} True{} True{}:
      h0({==})
    case True{} False{} True{} False{}:
      h0({==})
    case True{} False{} False{} True{}:
      h1({==})
    case True{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{}:
      h1({==})
    case False{} True{} True{} False{}:
      h0({==})
    case False{} True{} False{} True{}:
      h1({==})
    case False{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{}:
      h0({==})
    case False{} False{} True{} False{}:
      h0({==})
    case False{} False{} False{} True{}:
      h1({==})
    case False{} False{} False{} False{}:
      {==}

# ---- The outlet belt takes a silicon ----

# Its entrance is open and it holds fewer than three items.
def can(open: Bool, b: Pos) -> Bool:
  match open b:
    case True{} P0{}:
      True{}
    case True{} P1{p}:
      True{}
    case True{} P2{p, q}:
      True{}
    case _ _:
      False{}

# y: where it enters, 0 from behind and the middle from the side.
def pushed(b: Pos, +y: U32) -> Pos:
  match b:
    case P0{}:
      P1{y}
    case P1{p}:
      P2{p, y}
    case P2{p, q}:
      P3{p, q, y}
    case P3{p, q, r}:
      P3{p, q, r}

# Where a smelter puts a silicon: its next search starts at turn; y as above.
type Hit is Data:
  Hit{turn: Nat, y: U32}

# two: S2 rather than S1. e: it sees its neighbours in the other order. back and
# side: the outlet belt takes an item from behind (through the sorter, for S2
# through both gates) and from the side (S1 only).
def choose(two: Bool, e: Bool, +turn: Nat, +back: Bool, +side: Bool) -> Maybe<&2, Hit>:
  match two e:
    case False{} False{}:
      pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, side, Hit{1n, 0}, Hit{2n, M.middle()})
    case False{} True{}:
      pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), side, back, Hit{1n, M.middle()}, Hit{2n, 0})
    case True{} False{}:
      pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, False{}, Hit{1n, 0}, Hit{2n, 0})
    case True{} True{}:
      pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, back, Hit{1n, 0}, Hit{2n, 0})

def ok_sorter(open: Bool, bo: Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), lo) == open : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool) ->
    {takes_it(parts(g, fu, e1, e2), cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 0n, 2n, Game.North{}) == can(open, bo) : Bool}:
  match open bo:
    case True{} P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.split(Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == True{} : Bool}
      {==}
    case True{} P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.split(Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == True{} : Bool}
      {==}
    case True{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.split(Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == True{} : Bool}
      {==}
    case True{} P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.split(Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P3{p, q, r}), M.Silicon{}, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == False{} : Bool}
      {==}
    case False{} P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.split(Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == False{} : Bool}
      {==}
    case False{} P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.split(Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == False{} : Bool}
      {==}
    case False{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.split(Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == False{} : Bool}
      {==}
    case False{} P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.split(Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P3{p, q, r}), M.Silicon{}, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == False{} : Bool}
      {==}

# The sorter hands a silicon on (n: what is left of the model's fuel).
def exit_sorter(+k: B.Pick, +n: Nat, +from: B.From, +dir: Game.Rot, +f: Bool, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: B.Work) -> B.Work:
  +v = B.flip(Some{2n}, k, B.Sides{f, False{}, False{}, False{}}, w)
  B.hand(n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k), B.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)), B.cell_at(B.cells_of(v), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)),
    B.heading(k, dir), from, M.Silicon{}, v)

def go_sorter(open: Bool, bo: Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), lo) == open : Bool}, yes: M.Yes(can(open, bo)), +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, B.part_at(parts(g, fu, e1, e2), Some{2n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}:
  match open bo:
    case True{} P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, 0, lo)), Game.West{}, False{}, Game.North{}, False{}), 2n, B.onward(Some{2n}, B.Sort{}, B.plain(0n)), Game.North{}, f, g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      {==}
    case True{} P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, 0, lo)), Game.West{}, False{}, Game.North{}, False{}), 2n, B.onward(Some{2n}, B.Sort{}, B.plain(0n)), Game.North{}, f, g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      {==}
    case True{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, 0, lo)), Game.West{}, False{}, Game.North{}, False{}), 2n, B.onward(Some{2n}, B.Sort{}, B.plain(0n)), Game.North{}, f, g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      {==}
    case True{} P3{+p, +q, +r}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, B.part_at(parts(g, fu, e1, e2), Some{2n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P3{p, q, r}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P0{}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, B.part_at(parts(g, fu, e1, e2), Some{2n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P1{+p}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, B.part_at(parts(g, fu, e1, e2), Some{2n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P2{+p, +q}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, B.part_at(parts(g, fu, e1, e2), Some{2n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P3{+p, +q, +r}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, B.part_at(parts(g, fu, e1, e2), Some{2n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P3{p, q, r}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))

def ok_side(open: Bool, bo: Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_lt(M.side_gap(), lo) == open : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool) ->
    {takes_it(parts(g, fu, e1, e2), cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 0n, 3n, Game.North{}) == can(open, bo) : Bool}:
  match open bo:
    case True{} P0{}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, M.middle(), lo)) == True{} : Bool}
      {==}
    case True{} P1{+p}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, M.middle(), lo)) == True{} : Bool}
      {==}
    case True{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, M.middle(), lo)) == True{} : Bool}
      {==}
    case True{} P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P3{p, q, r}), M.Silicon{}, M.middle(), lo)) == False{} : Bool}
      {==}
    case False{} P0{}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), False{}, er) : {B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, M.middle(), lo)) == False{} : Bool}
      {==}
    case False{} P1{+p}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), False{}, er) : {B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, M.middle(), lo)) == False{} : Bool}
      {==}
    case False{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), False{}, er) : {B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, M.middle(), lo)) == False{} : Bool}
      {==}
    case False{} P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), False{}, er) : {B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P3{p, q, r}), M.Silicon{}, M.middle(), lo)) == False{} : Bool}
      {==}

def go_side(open: Bool, bo: Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_lt(M.side_gap(), lo) == open : Bool}, yes: M.Yes(can(open, bo)), +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, B.part_at(parts(g, fu, e1, e2), Some{3n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}:
  match open bo:
    case True{} P0{}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, M.middle(), lo), Nat.is_eq(no, 60n), Some{3n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P0{}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      {==}
    case True{} P1{+p}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, M.middle(), lo), Nat.is_eq(no, 60n), Some{3n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P1{p}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      {==}
    case True{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, M.middle(), lo), Nat.is_eq(no, 60n), Some{3n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P2{p, q}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      {==}
    case True{} P3{+p, +q, +r}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, B.part_at(parts(g, fu, e1, e2), Some{3n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P3{p, q, r}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P0{}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, B.part_at(parts(g, fu, e1, e2), Some{3n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P0{}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P1{+p}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, B.part_at(parts(g, fu, e1, e2), Some{3n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P1{p}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P2{+p, +q}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, B.part_at(parts(g, fu, e1, e2), Some{3n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P2{p, q}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P3{+p, +q, +r}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, B.part_at(parts(g, fu, e1, e2), Some{3n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P3{p, q, r}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))

def ok_both(open: Bool, bo: Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), lo) == open : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool) ->
    {takes_it(parts(g, fu, e1, e2), cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 1n, 4n, Game.South{}) == can(open, bo) : Bool}:
  match open bo:
    case True{} P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, 0, lo)), Game.South{}, False{})), Game.South{})) == True{} : Bool}
      {==}
    case True{} P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, 0, lo)), Game.South{}, False{})), Game.South{})) == True{} : Bool}
      {==}
    case True{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, 0, lo)), Game.South{}, False{})), Game.South{})) == True{} : Bool}
      {==}
    case True{} P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P3{p, q, r}), M.Silicon{}, 0, lo)), Game.South{}, False{})), Game.South{})) == False{} : Bool}
      {==}
    case False{} P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, 0, lo)), Game.South{}, False{})), Game.South{})) == False{} : Bool}
      {==}
    case False{} P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, 0, lo)), Game.South{}, False{})), Game.South{})) == False{} : Bool}
      {==}
    case False{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, 0, lo)), Game.South{}, False{})), Game.South{})) == False{} : Bool}
      {==}
    case False{} P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P3{p, q, r}), M.Silicon{}, 0, lo)), Game.South{}, False{})), Game.South{})) == False{} : Bool}
      {==}

# The inverted sorter hands a silicon on to the sorter.
def exit_both(+k: B.Pick, +h: Bool, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: B.Work) -> B.Work:
  +v = B.flip(Some{4n}, k, B.Sides{h, False{}, False{}, False{}}, w)
  B.hand(2n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k), B.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)), B.cell_at(B.cells_of(v), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)),
    B.heading(k, Game.South{}), B.onward(Some{4n}, B.Invert{}, B.plain(1n)), M.Silicon{}, v)

def go_both(open: Bool, bo: Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), lo) == open : Bool}, yes: M.Yes(can(open, bo)), +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, B.part_at(parts(g, fu, e1, e2), Some{4n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}:
  match open bo:
    case True{} P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_both(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, 0, lo)), Game.South{}, False{})), Game.South{}), h, g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, 0, lo)), Game.South{}, False{}), 1n, B.onward(Some{2n}, B.Sort{}, B.onward(Some{4n}, B.Invert{}, B.plain(1n))), Game.South{}, f, g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P0{}), M.Silicon{}, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      {==}
    case True{} P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_both(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, 0, lo)), Game.South{}, False{})), Game.South{}), h, g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, 0, lo)), Game.South{}, False{}), 1n, B.onward(Some{2n}, B.Sort{}, B.onward(Some{4n}, B.Invert{}, B.plain(1n))), Game.South{}, f, g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P1{p}), M.Silicon{}, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      {==}
    case True{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_both(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, 0, lo)), Game.South{}, False{})), Game.South{}), h, g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.West{}, False{}, Game.East{}, B.taken(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, 0, lo)), Game.South{}, False{}), 1n, B.onward(Some{2n}, B.Sort{}, B.onward(Some{4n}, B.Invert{}, B.plain(1n))), Game.South{}, f, g, fu, e1, e2, t, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.stored(B.belt_in(_ && True{}, load(M.Silicon{}, P2{p, q}), M.Silicon{}, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}
      {==}
    case True{} P3{+p, +q, +r}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, B.part_at(parts(g, fu, e1, e2), Some{4n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P3{p, q, r}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P0{}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, B.part_at(parts(g, fu, e1, e2), Some{4n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P1{+p}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, B.part_at(parts(g, fu, e1, e2), Some{4n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P2{+p, +q}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, B.part_at(parts(g, fu, e1, e2), Some{4n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))
    case False{} P3{+p, +q, +r}:
      Empty.absurd({B.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, B.part_at(parts(g, fu, e1, e2), Some{4n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(P3{p, q, r}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : B.Work}, M.clash(yes))

# ---- A smelter offers a silicon ----

def sentm(x: Maybe<&2, Hit>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, B.Sent>:
  match x:
    case None{}:
      None{}
    case Some{Hit{k, y}}:
      Some{B.Sent{k, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, y), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}}

def sent_pick(l0: Bool, l1: Bool, o0: Bool, o1: Bool, +y0: U32, +y1: U32, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {pick2(~B.Sent, l0, l1, o0, o1, B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, y0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, y1), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}) ==
     sentm(pick2(~Hit, l0, l1, o0, o1, Hit{1n, y0}, Hit{2n, y1}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Sent>}:
  match l0 l1 o0 o1:
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{}:
      {==}
    case True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{}:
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

def unload1(e1: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +turn: Nat, +g: U32, +fu: U32, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.unload(parts(g, fu, e1, e2), t, 0n, near1(e1), turn, B.silicon_only(), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     sentm(choose(False{}, e1, turn, can(U32.is_le(M.gap(), lo), bo), can(U32.is_lt(M.side_gap(), lo), bo)), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Sent>}:
  match e1:
    case False{}:
      %Equal.sym(Maybe<&2, B.Found>, B.scan([B.Way{2n, Game.North{}}, B.Way{3n, Game.North{}}], turn, parts(g, fu, False{}, e2), cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), B.plain(0n), B.silicon_only()), pick2(~B.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), can(U32.is_lt(M.side_gap(), lo), bo), spot(0n, 2n, Game.North{}), spot(1n, 3n, Game.North{})),
          scan2(turn, parts(g, fu, False{}, e2), cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 0n, 2n, Game.North{}, 3n, Game.North{}, can(U32.is_le(M.gap(), lo), bo), can(U32.is_lt(M.side_gap(), lo), bo), ok_sorter(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, False{}, e2), ok_side(U32.is_lt(M.side_gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, False{}, e2))) :
        {B.emit(_, parts(g, fu, False{}, e2), t, B.plain(0n), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == sentm(pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), can(U32.is_lt(M.side_gap(), lo), bo), Hit{1n, 0}, Hit{2n, M.middle()}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, B.Sent>, B.emit(pick2(~B.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), can(U32.is_lt(M.side_gap(), lo), bo), spot(0n, 2n, Game.North{}), spot(1n, 3n, Game.North{})), parts(g, fu, False{}, e2), t, B.plain(0n), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), pick2(~B.Sent, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), can(U32.is_lt(M.side_gap(), lo), bo), B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}),
          emit_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), can(U32.is_lt(M.side_gap(), lo), bo), spot(0n, 2n, Game.North{}), spot(1n, 3n, Game.North{}), B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, parts(g, fu, False{}, e2), t, 0n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost),
          yes => (%Equal.sym(B.Work, B.hand(3n, parts(g, fu, False{}, e2), t, Some{2n}, B.part_at(parts(g, fu, False{}, e2), Some{2n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_sorter(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, False{}, e2, t, done, todo, sold, lost)) :
           {Some{B.Sent{1n, M.Silicon{}, _}} == Some{B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, B.Sent>} {==}),
          yes => (%Equal.sym(B.Work, B.hand(3n, parts(g, fu, False{}, e2), t, Some{3n}, B.part_at(parts(g, fu, False{}, e2), Some{3n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_side(U32.is_lt(M.side_gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, False{}, e2, t, done, todo, sold, lost)) :
           {Some{B.Sent{2n, M.Silicon{}, _}} == Some{B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, B.Sent>} {==}))) :
        {_ == sentm(pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), can(U32.is_lt(M.side_gap(), lo), bo), Hit{1n, 0}, Hit{2n, M.middle()}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Sent>}
      sent_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), can(U32.is_lt(M.side_gap(), lo), bo), 0, M.middle(), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case True{}:
      %Equal.sym(Maybe<&2, B.Found>, B.scan([B.Way{3n, Game.North{}}, B.Way{2n, Game.North{}}], turn, parts(g, fu, True{}, e2), cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), B.plain(0n), B.silicon_only()), pick2(~B.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_lt(M.side_gap(), lo), bo), can(U32.is_le(M.gap(), lo), bo), spot(0n, 3n, Game.North{}), spot(1n, 2n, Game.North{})),
          scan2(turn, parts(g, fu, True{}, e2), cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 0n, 3n, Game.North{}, 2n, Game.North{}, can(U32.is_lt(M.side_gap(), lo), bo), can(U32.is_le(M.gap(), lo), bo), ok_side(U32.is_lt(M.side_gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, True{}, e2), ok_sorter(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, True{}, e2))) :
        {B.emit(_, parts(g, fu, True{}, e2), t, B.plain(0n), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == sentm(pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_lt(M.side_gap(), lo), bo), can(U32.is_le(M.gap(), lo), bo), Hit{1n, M.middle()}, Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, B.Sent>, B.emit(pick2(~B.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_lt(M.side_gap(), lo), bo), can(U32.is_le(M.gap(), lo), bo), spot(0n, 3n, Game.North{}), spot(1n, 2n, Game.North{})), parts(g, fu, True{}, e2), t, B.plain(0n), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), pick2(~B.Sent, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_lt(M.side_gap(), lo), bo), can(U32.is_le(M.gap(), lo), bo), B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}),
          emit_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_lt(M.side_gap(), lo), bo), can(U32.is_le(M.gap(), lo), bo), spot(0n, 3n, Game.North{}), spot(1n, 2n, Game.North{}), B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, parts(g, fu, True{}, e2), t, 0n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost),
          yes => (%Equal.sym(B.Work, B.hand(3n, parts(g, fu, True{}, e2), t, Some{3n}, B.part_at(parts(g, fu, True{}, e2), Some{3n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_side(U32.is_lt(M.side_gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, True{}, e2, t, done, todo, sold, lost)) :
           {Some{B.Sent{1n, M.Silicon{}, _}} == Some{B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, B.Sent>} {==}),
          yes => (%Equal.sym(B.Work, B.hand(3n, parts(g, fu, True{}, e2), t, Some{2n}, B.part_at(parts(g, fu, True{}, e2), Some{2n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_sorter(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, True{}, e2, t, done, todo, sold, lost)) :
           {Some{B.Sent{2n, M.Silicon{}, _}} == Some{B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, B.Sent>} {==}))) :
        {_ == sentm(pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_lt(M.side_gap(), lo), bo), can(U32.is_le(M.gap(), lo), bo), Hit{1n, M.middle()}, Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Sent>}
      sent_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_lt(M.side_gap(), lo), bo), can(U32.is_le(M.gap(), lo), bo), M.middle(), 0, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

def unload2(e2: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +turn: Nat, +g: U32, +fu: U32, +e1: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.unload(parts(g, fu, e1, e2), t, 1n, near2(e2), turn, B.silicon_only(), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     sentm(choose(True{}, e2, turn, can(U32.is_le(M.gap(), lo), bo), can(U32.is_lt(M.side_gap(), lo), bo)), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Sent>}:
  match e2:
    case False{}:
      %Equal.sym(Maybe<&2, B.Found>, B.scan([B.Way{4n, Game.South{}}, B.Way{5n, Game.South{}}], turn, parts(g, fu, e1, False{}), cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), B.plain(1n), B.silicon_only()), pick2(~B.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), False{}, spot(0n, 4n, Game.South{}), spot(1n, 5n, Game.South{})),
          scan2(turn, parts(g, fu, e1, False{}), cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 1n, 4n, Game.South{}, 5n, Game.South{}, can(U32.is_le(M.gap(), lo), bo), False{}, ok_both(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, False{}), {==})) :
        {B.emit(_, parts(g, fu, e1, False{}), t, B.plain(1n), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == sentm(pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), False{}, Hit{1n, 0}, Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, B.Sent>, B.emit(pick2(~B.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), False{}, spot(0n, 4n, Game.South{}), spot(1n, 5n, Game.South{})), parts(g, fu, e1, False{}), t, B.plain(1n), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), pick2(~B.Sent, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), False{}, B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}),
          emit_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), False{}, spot(0n, 4n, Game.South{}), spot(1n, 5n, Game.South{}), B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, parts(g, fu, e1, False{}), t, 1n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost),
          yes => (%Equal.sym(B.Work, B.hand(3n, parts(g, fu, e1, False{}), t, Some{4n}, B.part_at(parts(g, fu, e1, False{}), Some{4n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_both(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, e1, False{}, t, done, todo, sold, lost)) :
           {Some{B.Sent{1n, M.Silicon{}, _}} == Some{B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, B.Sent>} {==}),
          yes => Empty.absurd({B.emit(Some{spot(1n, 5n, Game.South{})}, parts(g, fu, e1, False{}), t, B.plain(1n), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == Some{B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, B.Sent>}, M.clash(yes)))) :
        {_ == sentm(pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), False{}, Hit{1n, 0}, Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Sent>}
      sent_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), can(U32.is_le(M.gap(), lo), bo), False{}, 0, 0, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case True{}:
      %Equal.sym(Maybe<&2, B.Found>, B.scan([B.Way{5n, Game.South{}}, B.Way{4n, Game.South{}}], turn, parts(g, fu, e1, True{}), cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), B.plain(1n), B.silicon_only()), pick2(~B.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, can(U32.is_le(M.gap(), lo), bo), spot(0n, 5n, Game.South{}), spot(1n, 4n, Game.South{})),
          scan2(turn, parts(g, fu, e1, True{}), cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 1n, 5n, Game.South{}, 4n, Game.South{}, False{}, can(U32.is_le(M.gap(), lo), bo), {==}, ok_both(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, True{}))) :
        {B.emit(_, parts(g, fu, e1, True{}), t, B.plain(1n), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == sentm(pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, can(U32.is_le(M.gap(), lo), bo), Hit{1n, 0}, Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, B.Sent>, B.emit(pick2(~B.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, can(U32.is_le(M.gap(), lo), bo), spot(0n, 5n, Game.South{}), spot(1n, 4n, Game.South{})), parts(g, fu, e1, True{}), t, B.plain(1n), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), pick2(~B.Sent, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, can(U32.is_le(M.gap(), lo), bo), B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}),
          emit_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, can(U32.is_le(M.gap(), lo), bo), spot(0n, 5n, Game.South{}), spot(1n, 4n, Game.South{}), B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, parts(g, fu, e1, True{}), t, 1n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost),
          yes => Empty.absurd({B.emit(Some{spot(0n, 5n, Game.South{})}, parts(g, fu, e1, True{}), t, B.plain(1n), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == Some{B.Sent{1n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, B.Sent>}, M.clash(yes)),
          yes => (%Equal.sym(B.Work, B.hand(3n, parts(g, fu, e1, True{}), t, Some{4n}, B.part_at(parts(g, fu, e1, True{}), Some{4n}), B.cell_at(cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_both(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, e1, True{}, t, done, todo, sold, lost)) :
           {Some{B.Sent{2n, M.Silicon{}, _}} == Some{B.Sent{2n, M.Silicon{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, B.Sent>} {==}))) :
        {_ == sentm(pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, can(U32.is_le(M.gap(), lo), bo), Hit{1n, 0}, Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Sent>}
      sent_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, can(U32.is_le(M.gap(), lo), bo), 0, 0, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

# ---- A smelter's update, in short ----

# What it changes: its own cell, the outlet belt's items and idle ticks, and the
# update order (a sleeping outlet belt is woken).
type Ov is Data:
  Ov{a: Nat, s: Nat, m: Nat, pr: U32, tn: Nat, bo: Pos, no: Nat, todo: +List<Nat>}

# The silicon goes to the outlet belt or into the buffer.
def mcrafted(x: Maybe<&2, Hit>, a: Nat, s: Nat, m: Nat, pr: U32, tn: Nat, bo: Pos, +no: Nat, todo: +List<Nat>) -> Ov:
  match x:
    case Some{Hit{k, y}}:
      Ov{a, s, m, pr, k, pushed(bo, y), 0n, M.wake(Nat.is_eq(no, 60n), 3n, todo)}
    case None{}:
      Ov{a, s, 1n+m, pr, tn, bo, no, todo}

def offered(+two: Bool, +e: Bool, +back: Bool, +side: Bool, +tn: Nat, +bo: Pos) -> Maybe<&2, Hit>:
  choose(two, e, tn, can(back, bo), can(side, bo))

def mheat(unfinished: Bool, c: Nat, s2: Nat, m: Nat, +p: U32, fu: U32, +tn: Nat, +two: Bool, +e: Bool, +back: Bool, +side: Bool, +bo: Pos, +no: Nat, todo: +List<Nat>) -> Ov:
  match unfinished:
    case True{}:
      Ov{1n+c, 2n+s2, m, M.within(p), tn, bo, no, todo}
    case False{}:
      mcrafted(offered(two, e, back, side, tn, bo), c, s2, m, M.within((p - fu : U32)), tn, bo, no, todo)

def mcook(ready: Bool, a: Nat, s: Nat, m: Nat, +pr: U32, +tn: Nat, +g: U32, +fu: U32, +two: Bool, +e: Bool, +back: Bool, +side: Bool, +bo: Pos, +no: Nat, todo: +List<Nat>) -> Ov:
  match ready a s:
    case True{} 1n+c 2n+s2:
      mheat(U32.is_lt(M.rounded((pr + g : U32)), fu), c, s2, m, M.rounded((pr + g : U32)), fu, tn, two, e, back, side, bo, no, todo)
    case _ c s2:
      Ov{c, s2, m, pr, tn, bo, no, todo}

def mdump(fire: Bool, o: Ov, +two: Bool, +e: Bool, +back: Bool, +side: Bool) -> Ov:
  match fire o:
    case True{} Ov{a, s, 1n+made, pr, +tn, +bo, +no, todo}:
      mcrafted(offered(two, e, back, side, tn, bo), a, s, made, pr, tn, bo, no, todo)
    case _ v:
      v

def ready(+t: B.Tick, m: Nat) -> Bool:
  B.warm_of(t) && Nat.is_lt(m, 10n)

def msmelt(+t: B.Tick, a: Nat, s: Nat, +m: Nat, +pr: U32, +tn: Nat, +g: U32, +fu: U32, +two: Bool, +e: Bool, +back: Bool, +side: Bool, +bo: Pos, +no: Nat, todo: +List<Nat>) -> Ov:
  mdump(B.fire_of(t), mcook(ready(t, m), a, s, m, pr, tn, g, fu, two, e, back, side, bo, no, todo), two, e, back, side)

# ---- S1 ----

# After its update, before it is put back: the work still holds its old cell.
def movedh1(o: Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Moved:
  match o:
    case Ov{a, s, m, pr, tn, bo, no, todo}:
      B.Moved{B.Smelt{a, s, m, pr, tn}, work(Z{Sk{x1, a2, f}, Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}

def puth1(o: Ov, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match o:
    case Ov{a, s, m, pr, tn, bo, no, todo}:
      St{Z{Sk{a, a2, f}, Sk{s, s2, h}, m, pr, tn, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 0n <> done, todo, sold, lost}

def settledh1(o: Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.settle(0n, movedh1(o, x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) == wk(puth1(o, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) : B.Work}:
  match o:
    case Ov{a, s, m, pr, tn, bo, no, todo}:
      {==}

def crafted1(x: Maybe<&2, Hit>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Pos, +no: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.crafted(sentm(x, x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), a, s, m, pr, tn, work(Z{Sk{x1, a2, f}, Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(mcrafted(x, a, s, m, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}:
  match x:
    case Some{Hit{k, y}}:
      {==}
    case None{}:
      {==}

def dumped1(x: Maybe<&2, Hit>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Pos, +no: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.dumped(sentm(x, x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), a, s, m, pr, tn, work(Z{Sk{x1, a2, f}, Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(mcrafted(x, a, s, m, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}:
  match x:
    case Some{Hit{k, y}}:
      {==}
    case None{}:
      {==}

def heat1(unfinished: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Pos, +no: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.heat(unfinished, c, s, m, p, fu, tn, parts(g, fu, e1, e2), t, 0n, near1(e1), work(Z{Sk{x1, a2, f}, Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(mheat(unfinished, c, s, m, p, fu, tn, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(parts(g, fu, e1, e2), t, 0n, near1(e1), tn, B.silicon_only(), work(Z{Sk{x1, a2, f}, Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), sentm(offered(False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), unload1(e1, x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, tn, g, fu, e2, t, done, todo, sold, lost)) :
        {B.crafted(_, c, s, m, M.within((p - fu : U32)), tn, work(Z{Sk{x1, a2, f}, Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(mheat(False{}, c, s, m, p, fu, tn, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}
      crafted1(offered(False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), c, s, m, M.within((p - fu : U32)), tn, x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, done, todo, sold, lost)

def cook1(ready: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.cook(ready, a1, s1, m1, p1, t1, g, fu, parts(g, fu, e1, e2), t, 0n, near1(e1), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     movedh1(mcook(ready, a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}:
  match ready:
    case False{}:
      {==}
    case True{}:
      match a1:
        case 0n:
          {==}
        case 1n+(+c):
          match s1:
            case 0n:
              {==}
            case 1n:
              {==}
            case 2n+(+d):
              heat1(U32.is_lt(M.rounded((p1 + g : U32)), fu), c, d, m1, M.rounded((p1 + g : U32)), t1, 1n+c, 2n+d, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, g, fu, e1, e2, t, done, todo, sold, lost)

def dump1(fire: Bool, o: Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.dump(fire, parts(g, fu, e1, e2), t, 0n, near1(e1), movedh1(o, x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) == movedh1(mdump(fire, o, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo)), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}:
  match fire o:
    case False{} Ov{a, s, m, pr, tn, bo, no, todo}:
      {==}
    case True{} Ov{a, s, 0n, pr, tn, bo, no, todo}:
      {==}
    case True{} Ov{+a, +s, 1n+(+made), +pr, +tn, +bo, +no, +todo}:
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(parts(g, fu, e1, e2), t, 0n, near1(e1), tn, B.silicon_only(), work(Z{Sk{x1, a2, f}, Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), sentm(offered(False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), unload1(e1, x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, tn, g, fu, e2, t, done, todo, sold, lost)) :
        {B.dumped(_, a, s, made, pr, tn, work(Z{Sk{x1, a2, f}, Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(mcrafted(offered(False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a, s, made, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}
      dumped1(offered(False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a, s, made, pr, tn, x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, done, todo, sold, lost)

def vis0(z: Z, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      puth1(msmelt(t, a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)

def visit0(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Smelt{a1, s1, m1, p1, t1}}, Some{B.Oven{True{}, g, fu, near1(e1)}}, parts(g, fu, e1, e2), t, 0n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(vis0(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : B.Work}:
  %Equal.sym(B.Moved, B.cook(ready(t, m1), a1, s1, m1, p1, t1, g, fu, parts(g, fu, e1, e2), t, 0n, near1(e1), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedh1(mcook(ready(t, m1), a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost), cook1(ready(t, m1), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
    {B.settle(0n, B.dump(B.fire_of(t), parts(g, fu, e1, e2), t, 0n, near1(e1), _)) == wk(vis0(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : B.Work}
  %Equal.sym(B.Moved, B.dump(B.fire_of(t), parts(g, fu, e1, e2), t, 0n, near1(e1), movedh1(mcook(ready(t, m1), a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)), movedh1(msmelt(t, a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost),
      dump1(B.fire_of(t), mcook(ready(t, m1), a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, sold, lost)) :
    {B.settle(0n, _) == wk(vis0(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : B.Work}
  settledh1(msmelt(t, a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)

# ---- S2 ----

# After its update, before it is put back: the work still holds its old cell.
def movedh2(o: Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Moved:
  match o:
    case Ov{a, s, m, pr, tn, bo, no, todo}:
      B.Moved{B.Smelt{a, s, m, pr, tn}, work(Z{Sk{a1, x1, f}, Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}

def puth2(o: Ov, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match o:
    case Ov{a, s, m, pr, tn, bo, no, todo}:
      St{Z{Sk{a1, a, f}, Sk{s1, s, h}, m1, p1, t1, m, pr, tn, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 1n <> done, todo, sold, lost}

def settledh2(o: Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.settle(1n, movedh2(o, x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) == wk(puth2(o, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) : B.Work}:
  match o:
    case Ov{a, s, m, pr, tn, bo, no, todo}:
      {==}

def crafted2(x: Maybe<&2, Hit>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Pos, +no: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.crafted(sentm(x, a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), a, s, m, pr, tn, work(Z{Sk{a1, x1, f}, Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(mcrafted(x, a, s, m, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}:
  match x:
    case Some{Hit{k, y}}:
      {==}
    case None{}:
      {==}

def dumped2(x: Maybe<&2, Hit>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Pos, +no: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.dumped(sentm(x, a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), a, s, m, pr, tn, work(Z{Sk{a1, x1, f}, Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(mcrafted(x, a, s, m, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}:
  match x:
    case Some{Hit{k, y}}:
      {==}
    case None{}:
      {==}

def heat2(unfinished: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Pos, +no: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.heat(unfinished, c, s, m, p, fu, tn, parts(g, fu, e1, e2), t, 1n, near2(e2), work(Z{Sk{a1, x1, f}, Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(mheat(unfinished, c, s, m, p, fu, tn, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(parts(g, fu, e1, e2), t, 1n, near2(e2), tn, B.silicon_only(), work(Z{Sk{a1, x1, f}, Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), sentm(offered(True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), unload2(e2, a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, tn, g, fu, e1, t, done, todo, sold, lost)) :
        {B.crafted(_, c, s, m, M.within((p - fu : U32)), tn, work(Z{Sk{a1, x1, f}, Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(mheat(False{}, c, s, m, p, fu, tn, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}
      crafted2(offered(True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), c, s, m, M.within((p - fu : U32)), tn, x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, done, todo, sold, lost)

def cook2(ready: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.cook(ready, a2, s2, m2, p2, t2, g, fu, parts(g, fu, e1, e2), t, 1n, near2(e2), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     movedh2(mcook(ready, a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}:
  match ready:
    case False{}:
      {==}
    case True{}:
      match a2:
        case 0n:
          {==}
        case 1n+(+c):
          match s2:
            case 0n:
              {==}
            case 1n:
              {==}
            case 2n+(+d):
              heat2(U32.is_lt(M.rounded((p2 + g : U32)), fu), c, d, m2, M.rounded((p2 + g : U32)), t2, 1n+c, 2n+d, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, g, fu, e1, e2, t, done, todo, sold, lost)

def dump2(fire: Bool, o: Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.dump(fire, parts(g, fu, e1, e2), t, 1n, near2(e2), movedh2(o, x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) == movedh2(mdump(fire, o, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo)), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}:
  match fire o:
    case False{} Ov{a, s, m, pr, tn, bo, no, todo}:
      {==}
    case True{} Ov{a, s, 0n, pr, tn, bo, no, todo}:
      {==}
    case True{} Ov{+a, +s, 1n+(+made), +pr, +tn, +bo, +no, +todo}:
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(parts(g, fu, e1, e2), t, 1n, near2(e2), tn, B.silicon_only(), work(Z{Sk{a1, x1, f}, Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), sentm(offered(True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), unload2(e2, a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, tn, g, fu, e1, t, done, todo, sold, lost)) :
        {B.dumped(_, a, s, made, pr, tn, work(Z{Sk{a1, x1, f}, Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(mcrafted(offered(True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a, s, made, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : B.Moved}
      dumped2(offered(True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a, s, made, pr, tn, x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, done, todo, sold, lost)

def vis1(z: Z, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match z:
    case Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      puth2(msmelt(t, a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)

def visit1(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.visit(Some{B.Smelt{a2, s2, m2, p2, t2}}, Some{B.Oven{True{}, g, fu, near2(e2)}}, parts(g, fu, e1, e2), t, 1n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(vis1(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : B.Work}:
  %Equal.sym(B.Moved, B.cook(ready(t, m2), a2, s2, m2, p2, t2, g, fu, parts(g, fu, e1, e2), t, 1n, near2(e2), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedh2(mcook(ready(t, m2), a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost), cook2(ready(t, m2), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
    {B.settle(1n, B.dump(B.fire_of(t), parts(g, fu, e1, e2), t, 1n, near2(e2), _)) == wk(vis1(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : B.Work}
  %Equal.sym(B.Moved, B.dump(B.fire_of(t), parts(g, fu, e1, e2), t, 1n, near2(e2), movedh2(mcook(ready(t, m2), a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)), movedh2(msmelt(t, a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost),
      dump2(B.fire_of(t), mcook(ready(t, m2), a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, sold, lost)) :
    {B.settle(1n, _) == wk(vis1(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : B.Work}
  settledh2(msmelt(t, a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)

# From explore/fable-whole/fourruns/sections.py, like the shape of the whole file.

# ---- A feed's six rounds, in short ----

# Backlog, items placed, the belt's items and idle ticks, the update order.
type Fd is Data:
  Fd{level: Nat, count: Nat, b: Pos, n: Nat, todo: +List<Nat>}

def mfed(ok: Bool, k: Nat, level: Nat, unit: Nat, count: Nat, b: Pos, +n: Nat, todo: +List<Nat>) -> Fd:
  match ok:
    case True{}:
      Fd{Nat.sub(level, unit), 1n+count, pushed(b, 0), 0n, M.wake(Nat.is_eq(n, 60n), k, todo)}
    case False{}:
      Fd{level, count, b, n, todo}

def mfill.go(rounds: Nat, +k: Nat, +open: Bool, +unit: Nat, f: Fd) -> Fd:
  match rounds:
    case 0n:
      f
    case 1n+p:
      match f:
        case Fd{+level, count, +b, n, todo}:
          mfill.go(p, k, open, unit, mfed(Nat.is_le(unit, level) && can(open, b), k, level, unit, count, b, n, todo))

def mcap(unit: Nat, f: Fd) -> Fd:
  match f:
    case Fd{level, count, b, n, todo}:
      Fd{Nat.min(level, Nat.mul(5n, unit)), count, b, n, todo}

def mfill(+k: Nat, +open: Bool, +num: Nat, +unit: Nat, level: Nat, b: Pos, n: Nat, todo: +List<Nat>) -> Fd:
  mcap(unit, mfill.go(6n, k, open, unit, Fd{Nat.add(num, level), 0n, b, n, todo}))

def givenc(ok: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, B.Work>:
  match ok:
    case True{}:
      Some{work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, pushed(bc, 0), lc, 0n, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(nc, 60n), 6n, todo), sold, lost)}
    case False{}:
      None{}

# The feed hands an item to belt 6 when its entrance is open and it holds fewer than three.
def feedc.at(open: Bool, bc: Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), lc) == open : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(can(open, bc), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match open bc:
    case True{} P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P0{}), M.Coal{}, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P0{}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P0{}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {Some{B.stored(B.belt_in(_ && True{}, load(M.Coal{}, P0{}), M.Coal{}, 0, lc), Nat.is_eq(nc, 60n), Some{6n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P0{}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P0{}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case True{} P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P1{p}), M.Coal{}, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P1{p}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P1{p}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {Some{B.stored(B.belt_in(_ && True{}, load(M.Coal{}, P1{p}), M.Coal{}, 0, lc), Nat.is_eq(nc, 60n), Some{6n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P1{p}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P1{p}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case True{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P2{p, q}), M.Coal{}, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P2{p, q}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P2{p, q}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {Some{B.stored(B.belt_in(_ && True{}, load(M.Coal{}, P2{p, q}), M.Coal{}, 0, lc), Nat.is_eq(nc, 60n), Some{6n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P2{p, q}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P2{p, q}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case True{} P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P3{p, q, r}), M.Coal{}, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case False{} P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), False{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P0{}), M.Coal{}, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P0{}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P0{}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case False{} P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), False{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P1{p}), M.Coal{}, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P1{p}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P1{p}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case False{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), False{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P2{p, q}), M.Coal{}, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P2{p, q}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P2{p, q}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case False{} P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), False{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Coal{}, P3{p, q, r}), M.Coal{}, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}

def feedc(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.give(parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(can(U32.is_le(M.gap(), lc), bc), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  feedc.at(U32.is_le(M.gap(), lc), bc, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, done, todo, sold, lost)

def fill_ofc(f_: Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Fill:
  match f_:
    case Fd{level, count, b, n, todo}:
      B.Fill{level, count, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, b, lc, n, bs, ls, ns, n8, n9}, done, todo, sold, lost)}

def fed_gavec(ok: Bool, +level: Nat, +unit: Nat, +count: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fed(givenc(ok, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), level, unit, count, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == fill_ofc(mfed(ok, 6n, level, unit, count, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : B.Fill}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def fedc(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fed(B.ripe_give(ripe, parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), level, unit, count, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     fill_ofc(mfed(ripe && can(U32.is_le(M.gap(), lc), bc), 6n, level, unit, count, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : B.Fill}:
  match ripe:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), givenc(can(U32.is_le(M.gap(), lc), bc), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), feedc(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.fed(_, level, unit, count, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == fill_ofc(mfed(can(U32.is_le(M.gap(), lc), bc), 6n, level, unit, count, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : B.Fill}
      fed_gavec(can(U32.is_le(M.gap(), lc), bc), level, unit, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

def fillgoc(k: Nat, f_: Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +unit: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fill.go(k, parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, 8n, unit, M.Coal{}, fill_ofc(f_, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost)) == fill_ofc(mfill.go(k, 6n, U32.is_le(M.gap(), lc), unit, f_), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : B.Fill}:
  match k:
    case 0n:
      {==}
    case 1n+k2:
      match f_:
        case Fd{+level, +count, +bc, +nc, +todo}:
          %Equal.sym(B.Fill, B.fed(B.ripe_give(Nat.is_le(unit, level), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), M.Coal{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), level, unit, count, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), fill_ofc(mfed(Nat.is_le(unit, level) && can(U32.is_le(M.gap(), lc), bc), 6n, level, unit, count, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost),
            fedc(Nat.is_le(unit, level), level, unit, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
            {B.fill.go(k2, parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, 8n, unit, M.Coal{}, _) == fill_ofc(mfill.go(k2, 6n, U32.is_le(M.gap(), lc), unit, mfed(Nat.is_le(unit, level) && can(U32.is_le(M.gap(), lc), bc), 6n, level, unit, count, bc, nc, todo)), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : B.Fill}
          fillgoc(k2, mfed(Nat.is_le(unit, level) && can(U32.is_le(M.gap(), lc), bc), 6n, level, unit, count, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, unit, done, sold, lost)

def cappedc(f_: Fd, +unit: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.capped(unit, fill_ofc(f_, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost)) == fill_ofc(mcap(unit, f_), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : B.Fill}:
  match f_:
    case Fd{level, count, b, n, todo}:
      {==}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fillc(+rate: R.Rate, +level: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fill(B.Feed{Some{6n}, Game.East{}, 8n, M.Coal{}, rate}, parts(g, fu, e1, e2), t, level, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     fill_ofc(mfill(6n, U32.is_le(M.gap(), lc), R.num(rate), R.den(rate), level, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : B.Fill}:
  +unit = {R.den(rate) : Nat}
  %Equal.sym(B.Fill, B.fill.go(6n, parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, 8n, unit, M.Coal{}, fill_ofc(Fd{Nat.add(R.num(rate), level), 0n, bc, nc, todo}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost)), fill_ofc(mfill.go(6n, 6n, U32.is_le(M.gap(), lc), unit, Fd{Nat.add(R.num(rate), level), 0n, bc, nc, todo}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost), fillgoc(6n, Fd{Nat.add(R.num(rate), level), 0n, bc, nc, todo}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, unit, done, sold, lost)) :
    {B.capped(unit, _) == fill_ofc(mfill(6n, U32.is_le(M.gap(), lc), R.num(rate), unit, level, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : B.Fill}
  cappedc(mfill.go(6n, 6n, U32.is_le(M.gap(), lc), unit, Fd{Nat.add(R.num(rate), level), 0n, bc, nc, todo}), unit, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost)

def givens(ok: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, B.Work>:
  match ok:
    case True{}:
      Some{work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, pushed(bs, 0), ls, 0n, n8, n9}, done, M.wake(Nat.is_eq(ns, 60n), 7n, todo), sold, lost)}
    case False{}:
      None{}

# The feed hands an item to belt 7 when its entrance is open and it holds fewer than three.
def feeds.at(open: Bool, bs: Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), ls) == open : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.give(parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(can(open, bs), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  match open bs:
    case True{} P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P0{}), M.Sand{}, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P0{}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P0{}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {Some{B.stored(B.belt_in(_ && True{}, load(M.Sand{}, P0{}), M.Sand{}, 0, ls), Nat.is_eq(ns, 60n), Some{7n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P0{}, ls, ns, n8, n9}, done, todo, sold, lost))} == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P0{}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case True{} P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P1{p}), M.Sand{}, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P1{p}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P1{p}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {Some{B.stored(B.belt_in(_ && True{}, load(M.Sand{}, P1{p}), M.Sand{}, 0, ls), Nat.is_eq(ns, 60n), Some{7n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P1{p}, ls, ns, n8, n9}, done, todo, sold, lost))} == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P1{p}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case True{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P2{p, q}), M.Sand{}, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P2{p, q}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P2{p, q}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {Some{B.stored(B.belt_in(_ && True{}, load(M.Sand{}, P2{p, q}), M.Sand{}, 0, ls), Nat.is_eq(ns, 60n), Some{7n}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P2{p, q}, ls, ns, n8, n9}, done, todo, sold, lost))} == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P2{p, q}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case True{} P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P3{p, q, r}), M.Sand{}, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P3{p, q, r}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P3{p, q, r}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case False{} P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), False{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P0{}), M.Sand{}, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P0{}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P0{}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case False{} P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), False{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P1{p}), M.Sand{}, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P1{p}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P1{p}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case False{} P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), False{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P2{p, q}), M.Sand{}, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P2{p, q}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P2{p, q}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}
    case False{} P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), False{}, er) : {B.sent(B.taken(B.belt_in(_ && True{}, load(M.Sand{}, P3{p, q, r}), M.Sand{}, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P3{p, q, r}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P3{p, q, r}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}
      {==}

def feeds(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.give(parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(can(U32.is_le(M.gap(), ls), bs), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, B.Work>}:
  feeds.at(U32.is_le(M.gap(), ls), bs, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, done, todo, sold, lost)

def fill_ofs(f_: Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Fill:
  match f_:
    case Fd{level, count, b, n, todo}:
      B.Fill{level, count, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, b, ls, n, n8, n9}, done, todo, sold, lost)}

def fed_gaves(ok: Bool, +level: Nat, +unit: Nat, +count: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fed(givens(ok, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), level, unit, count, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == fill_ofs(mfed(ok, 7n, level, unit, count, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : B.Fill}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def feds(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fed(B.ripe_give(ripe, parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), level, unit, count, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     fill_ofs(mfed(ripe && can(U32.is_le(M.gap(), ls), bs), 7n, level, unit, count, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : B.Fill}:
  match ripe:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), givens(can(U32.is_le(M.gap(), ls), bs), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), feeds(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {B.fed(_, level, unit, count, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == fill_ofs(mfed(can(U32.is_le(M.gap(), ls), bs), 7n, level, unit, count, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : B.Fill}
      fed_gaves(can(U32.is_le(M.gap(), ls), bs), level, unit, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

def fillgos(k: Nat, f_: Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +unit: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fill.go(k, parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, 9n, unit, M.Sand{}, fill_ofs(f_, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost)) == fill_ofs(mfill.go(k, 7n, U32.is_le(M.gap(), ls), unit, f_), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : B.Fill}:
  match k:
    case 0n:
      {==}
    case 1n+k2:
      match f_:
        case Fd{+level, +count, +bs, +ns, +todo}:
          %Equal.sym(B.Fill, B.fed(B.ripe_give(Nat.is_le(unit, level), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), M.Sand{}, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), level, unit, count, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), fill_ofs(mfed(Nat.is_le(unit, level) && can(U32.is_le(M.gap(), ls), bs), 7n, level, unit, count, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost),
            feds(Nat.is_le(unit, level), level, unit, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
            {B.fill.go(k2, parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, 9n, unit, M.Sand{}, _) == fill_ofs(mfill.go(k2, 7n, U32.is_le(M.gap(), ls), unit, mfed(Nat.is_le(unit, level) && can(U32.is_le(M.gap(), ls), bs), 7n, level, unit, count, bs, ns, todo)), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : B.Fill}
          fillgos(k2, mfed(Nat.is_le(unit, level) && can(U32.is_le(M.gap(), ls), bs), 7n, level, unit, count, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, unit, done, sold, lost)

def cappeds(f_: Fd, +unit: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {B.capped(unit, fill_ofs(f_, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost)) == fill_ofs(mcap(unit, f_), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : B.Fill}:
  match f_:
    case Fd{level, count, b, n, todo}:
      {==}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fills(+rate: R.Rate, +level: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {B.fill(B.Feed{Some{7n}, Game.East{}, 9n, M.Sand{}, rate}, parts(g, fu, e1, e2), t, level, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     fill_ofs(mfill(7n, U32.is_le(M.gap(), ls), R.num(rate), R.den(rate), level, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : B.Fill}:
  +unit = {R.den(rate) : Nat}
  %Equal.sym(B.Fill, B.fill.go(6n, parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, 9n, unit, M.Sand{}, fill_ofs(Fd{Nat.add(R.num(rate), level), 0n, bs, ns, todo}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost)), fill_ofs(mfill.go(6n, 7n, U32.is_le(M.gap(), ls), unit, Fd{Nat.add(R.num(rate), level), 0n, bs, ns, todo}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost), fillgos(6n, Fd{Nat.add(R.num(rate), level), 0n, bs, ns, todo}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, unit, done, sold, lost)) :
    {B.capped(unit, _) == fill_ofs(mfill(7n, U32.is_le(M.gap(), ls), R.num(rate), unit, level, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : B.Fill}
  cappeds(mfill.go(6n, 7n, U32.is_le(M.gap(), ls), unit, Fd{Nat.add(R.num(rate), level), 0n, bs, ns, todo}), unit, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost)

# ---- The update loop, in short ----

def mvis(i: Nat, z: Z, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match i z:
    case 0n Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      vis0(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)
    case 1n Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      vis1(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)
    case 2n Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 2n <> done, todo, sold, lost}
    case 3n Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      vis3(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)
    case 4n Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 4n <> done, todo, sold, lost}
    case 5n Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 5n <> done, todo, sold, lost}
    case 6n Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      vis6(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)
    case 7n Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      vis7(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)
    case 8n Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      vis8(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)
    case 9n Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      vis9(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)
    case 10n Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 10n <> done, todo, sold, lost}
    case 11n+(+j) Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, (11n+j) <> done, todo, sold, True{}}

def mrun(fuel: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, st: St) -> St:
  match fuel:
    case 0n:
      match st:
        case St{z, done, Nil{}, sold, lost}:
          St{z, done, Nil{}, sold, lost}
        case St{z, done, todo, sold, lost}:
          St{z, done, todo, sold, True{}}
    case 1n+k:
      match st:
        case St{z, done, Nil{}, sold, lost}:
          St{z, done, Nil{}, sold, lost}
        case St{z, done, Con{i, rest}, sold, lost}:
          mrun(k, g, fu, e1, e2, t, mvis(i, z, g, fu, e1, e2, t, done, rest, sold, lost))

# The model's update loop on this print is the short loop, for every order and fuel.
def run_eq(fuel: Nat, st: St, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick) -> {B.run(fuel, parts(g, fu, e1, e2), t, wk(st)) == wk(mrun(fuel, g, fu, e1, e2, t, st)) : B.Work}:
  match fuel:
    case 0n:
      match st:
        case St{z, done, Nil{}, sold, lost}:
          {==}
        case St{z, done, Con{i, rest}, sold, lost}:
          {==}
    case 1n+(+k):
      match st:
        case St{z, +done, Nil{}, +sold, +lost}:
          {==}
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{0n, +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(Some{B.Smelt{a1, s1, m1, p1, t1}}, Some{B.Oven{True{}, g, fu, near1(e1)}}, parts(g, fu, e1, e2), t, 0n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(vis0(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost)), visit0(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, vis0(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost))) : B.Work}
          run_eq(k, vis0(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost), g, fu, e1, e2, t)
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{1n, +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(Some{B.Smelt{a2, s2, m2, p2, t2}}, Some{B.Oven{True{}, g, fu, near2(e2)}}, parts(g, fu, e1, e2), t, 1n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(vis1(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost)), visit1(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, vis1(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost))) : B.Work}
          run_eq(k, vis1(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost), g, fu, e1, e2, t)
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{2n, +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(Some{flips(f)}, Some{B.Gate{B.Sort{}, Some{M.Sand{}}, B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}}}, parts(g, fu, e1, e2), t, 2n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 2n <> done, rest, sold, lost}), visit2(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 2n <> done, rest, sold, lost})) : B.Work}
          run_eq(k, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 2n <> done, rest, sold, lost}, g, fu, e1, e2, t)
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{3n, +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(Some{B.Belt{load(M.Silicon{}, bo), lo, no}}, Some{B.Track{18790482, False{}, Game.East{}, Some{10n}, False{}}}, parts(g, fu, e1, e2), t, 3n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(vis3(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), visit3(bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, vis3(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost))) : B.Work}
          run_eq(k, vis3(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost), g, fu, e1, e2, t)
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{4n, +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(Some{flips(h)}, Some{B.Gate{B.Invert{}, Some{M.Sand{}}, B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}}}, parts(g, fu, e1, e2), t, 4n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 4n <> done, rest, sold, lost}), visit4(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 4n <> done, rest, sold, lost})) : B.Work}
          run_eq(k, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 4n <> done, rest, sold, lost}, g, fu, e1, e2, t)
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{5n, +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(Some{B.Still{}}, Some{B.Fixed{}}, parts(g, fu, e1, e2), t, 5n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 5n <> done, rest, sold, lost}), visit5(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 5n <> done, rest, sold, lost})) : B.Work}
          run_eq(k, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 5n <> done, rest, sold, lost}, g, fu, e1, e2, t)
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{6n, +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(Some{B.Belt{load(M.Coal{}, bc), lc, nc}}, Some{B.Track{43003360, False{}, Game.East{}, Some{2n}, False{}}}, parts(g, fu, e1, e2), t, 6n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(vis6(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), visit6(bc, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, vis6(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost))) : B.Work}
          run_eq(k, vis6(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost), g, fu, e1, e2, t)
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{7n, +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(Some{B.Belt{load(M.Sand{}, bs), ls, ns}}, Some{B.Track{43003360, False{}, Game.East{}, Some{4n}, False{}}}, parts(g, fu, e1, e2), t, 7n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(vis7(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), visit7(bs, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, vis7(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost))) : B.Work}
          run_eq(k, vis7(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost), g, fu, e1, e2, t)
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{8n, +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(Some{B.Belt{M.Empty{}, M.one(), n8}}, Some{B.Track{18790482, False{}, Game.East{}, Some{6n}, True{}}}, parts(g, fu, e1, e2), t, 8n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(vis8(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), visit8(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, vis8(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost))) : B.Work}
          run_eq(k, vis8(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost), g, fu, e1, e2, t)
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{9n, +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(Some{B.Belt{M.Empty{}, M.one(), n9}}, Some{B.Track{18790482, False{}, Game.East{}, Some{7n}, True{}}}, parts(g, fu, e1, e2), t, 9n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(vis9(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), visit9(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, vis9(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost))) : B.Work}
          run_eq(k, vis9(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost), g, fu, e1, e2, t)
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{10n, +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(Some{B.Still{}}, Some{B.Sink{}}, parts(g, fu, e1, e2), t, 10n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 10n <> done, rest, sold, lost}), visit10(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 10n <> done, rest, sold, lost})) : B.Work}
          run_eq(k, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 10n <> done, rest, sold, lost}, g, fu, e1, e2, t)
        case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{11n+(+j), +rest}, +sold, +lost}:
          %Equal.sym(B.Work, B.visit(None{}, None{}, parts(g, fu, e1, e2), t, (11n+j), work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, (11n+j) <> done, rest, sold, True{}}), visit11(j, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {B.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, (11n+j) <> done, rest, sold, True{}})) : B.Work}
          run_eq(k, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, (11n+j) <> done, rest, sold, True{}}, g, fu, e1, e2, t)

# ---- One tick, in short ----

# The whole state: the short cells, the update order, the two backlogs, the
# clock, whether power is on yet, and the fault flag.
type U is Data:
  U{z: Z, order: +List<Nat>, v1: Nat, v2: Nat, clock: Nat, warm: Bool, fault: Bool}

def state(u: U) -> B.State:
  match u:
    case U{z, order, v1, v2, clock, warm, fault}:
      B.State{cells(z), order, [v1, v2], clock, warm, fault}

# A tick's result: the new state, silicon sold, coal and sand taken in.
type Tk is Data:
  Tk{u: U, sold: Nat, coal: Nat, sand: Nat}

def fault_of(u: U) -> Bool:
  match u:
    case U{z, order, v1, v2, clock, warm, fault}:
      fault

def after_of(k: Tk) -> B.After:
  match k:
    case Tk{+u, sold, coal, sand}:
      B.After{state(u), M.Report{M.deliver(fault_of(u), sold), coal, sand}}

def mt3(st: St, lv1: Nat, lv2: Nat, c1: Nat, c2: Nat, now: Nat, fault: Bool) -> Tk:
  match st:
    case St{z, done, todo, sold, lost}:
      Tk{U{z, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold, c1, c2}

def mt2(f2: Fd, lv1: Nat, c1: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, now: Nat, fault: Bool) -> Tk:
  match f2:
    case Fd{level, count, bs, ns, todo}:
      mt3(mrun(44n, g, fu, e1, e2, t, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}), lv1, level, c1, count, now, fault)

def mt1(f1: Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +r2: R.Rate, v2: Nat, +t: B.Tick, now: Nat, fault: Bool) -> Tk:
  match f1:
    case Fd{level, count, bc, nc, todo}:
      mt2(mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), level, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault)

def mtick(+g: U32, +fu: U32, +e1: Bool, +e2: Bool, +r1: R.Rate, +r2: R.Rate, u: U) -> Tk:
  match u:
    case U{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, order, v1, v2, +clock, warm, fault}:
      mt1(mfill(6n, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, r2, v2, B.tick_of(B.later(clock), warm), B.later(clock), fault)

def or_false(b: Bool) -> {b || False{} == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def tick3(st: St, +lv1: Nat, +lv2: Nat, +c1: Nat, +c2: Nat, +now: Nat, +fault: Bool) ->
    {B.close(B.Pour{[lv1, lv2], c1, c2, wk(st)}, now, fault) == after_of(mt3(st, lv1, lv2, c1, c2, now, fault)) : B.After}:
  match st:
    case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, +todo, +sold, +lost}:
      %Equal.sym(Bool, lost || False{}, lost, or_false(lost)) :
        {B.finish(fault || _, cells(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), List.reverse.go(&2, Nat, done, todo), [lv1, lv2], now, sold, c1, c2) ==
         after_of(Tk{U{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold, c1, c2}) : B.After}
      {==}

def tick2(f2: Fd, +lv1: Nat, +c1: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +now: Nat, +fault: Bool, +wold: B.Work) ->
    {B.close(B.ran(parts(g, fu, e1, e2), t, B.absorb(fill_ofs(f2, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, Nil{}, 0n, False{}), B.Pour{[lv1], c1, 0n, wold}, M.Sand{})), now, fault) ==
     after_of(mt2(f2, lv1, c1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault)) : B.After}:
  match f2:
    case Fd{+level, +count, +bs, +ns, +todo}:
      %Equal.sym(B.Work, B.run(44n, parts(g, fu, e1, e2), t, wk(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}})), wk(mrun(44n, g, fu, e1, e2, t, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}})), run_eq(44n, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}, g, fu, e1, e2, t)) :
        {B.close(B.Pour{[lv1, level], c1, count, _}, now, fault) == after_of(mt3(mrun(44n, g, fu, e1, e2, t, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}), lv1, level, c1, count, now, fault)) : B.After}
      tick3(mrun(44n, g, fu, e1, e2, t, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}), lv1, level, c1, count, now, fault)

def tick1(f1: Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +r2: R.Rate, +v2: Nat, +t: B.Tick, +now: Nat, +fault: Bool, +wold: B.Work) ->
    {B.close(B.ran(parts(g, fu, e1, e2), t, B.pour([B.Feed{Some{7n}, Game.East{}, 9n, M.Sand{}, r2}], parts(g, fu, e1, e2), t, [v2],
       B.absorb(fill_ofc(f1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, Nil{}, 0n, False{}), B.Pour{Nil{}, 0n, 0n, wold}, M.Coal{}))), now, fault) ==
     after_of(mt1(f1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, r2, v2, t, now, fault)) : B.After}:
  match f1:
    case Fd{+level, +count, +bc, +nc, +todo}:
      %Equal.sym(B.Fill, B.fill(B.Feed{Some{7n}, Game.East{}, 9n, M.Sand{}, r2}, parts(g, fu, e1, e2), t, v2, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{})), fill_ofs(mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, Nil{}, 0n, False{}), fills(r2, v2, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, Nil{}, todo, 0n, False{})) :
        {B.close(B.ran(parts(g, fu, e1, e2), t, B.absorb(_, B.Pour{[level], count, 0n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{})}, M.Sand{})), now, fault) ==
         after_of(mt2(mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), level, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault)) : B.After}
      tick2(mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), level, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}))

# One tick of the model on this print is one tick of the short machine: for every
# order of the neighbours (e1, e2), craft clock (g, fu), supply (r1, r2) and state.
def tick_eq(u: U, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +r1: R.Rate, +r2: R.Rate) -> {B.tick(B.Plant{parts(g, fu, e1, e2), feeds2(r1, r2)}, state(u)) == after_of(mtick(g, fu, e1, e2, r1, r2, u)) : B.After}:
  match u:
    case U{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}:
      +now = {B.later(clock) : Nat}
      +t = {B.tick_of(now, warm) : B.Tick}
      %Equal.sym(B.Fill, B.fill(B.Feed{Some{6n}, Game.East{}, 8n, M.Coal{}, r1}, parts(g, fu, e1, e2), t, v1, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, order, 0n, False{})), fill_ofc(mfill(6n, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, Nil{}, 0n, False{}), fillc(r1, v1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, Nil{}, order, 0n, False{})) :
        {B.close(B.ran(parts(g, fu, e1, e2), t, B.pour([B.Feed{Some{7n}, Game.East{}, 9n, M.Sand{}, r2}], parts(g, fu, e1, e2), t, [v2], B.absorb(_, B.Pour{Nil{}, 0n, 0n, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, order, 0n, False{})}, M.Coal{}))), now, fault) ==
         after_of(mt1(mfill(6n, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, r2, v2, t, now, fault)) : B.After}
      tick1(mfill(6n, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, r2, v2, t, now, fault, work(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, order, 0n, False{}))

# ---- The short machine and the model, side by side ----

# What stays fixed: the craft clock's gain and full mark, the neighbour orders,
# the two supplies per tick.
type Env is Data:
  Env{g: U32, fu: U32, e1: Bool, e2: Bool, r1: R.Rate, r2: R.Rate}

type Run is Data:
  Run{e: Env, u: U}

def u_of(k: Tk) -> U:
  match k:
    case Tk{u, sold, coal, sand}:
      u

def mreport(x: Run) -> Tk:
  match x:
    case Run{Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}:
      mtick(g, fu, e1, e2, r1, r2, u)

def mstep(x: Run) -> Run:
  match x:
    case Run{Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}:
      Run{Env{g, fu, e1, e2, r1, r2}, u_of(mtick(g, fu, e1, e2, r1, r2, u))}

def msold(k: Tk) -> Nat:
  match k:
    case Tk{u, sold, coal, sand}:
      M.deliver(fault_of(u), sold)

def mcoal(k: Tk) -> Nat:
  match k:
    case Tk{u, sold, coal, sand}:
      coal

def msand(k: Tk) -> Nat:
  match k:
    case Tk{u, sold, coal, sand}:
      sand

# The model's state for a state of the short machine.
def emb(x: Run) -> B.Live:
  match x:
    case Run{Env{g, fu, e1, e2, r1, r2}, u}:
      B.Live{B.Plant{parts(g, fu, e1, e2), feeds2(r1, r2)}, state(u)}

def after_tk(k: Tk, +m: B.Plant) -> {B.after(m, after_of(k)) == B.Live{m, state(u_of(k))} : B.Live}:
  match k:
    case Tk{u, sold, coal, sand}:
      {==}

# A step of the model is a step of the short machine.
def step_eq(+x: Run) -> {B.step(emb(x)) == emb(mstep(x)) : B.Live}:
  match x:
    case Run{Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}:
      %Equal.sym(B.After, B.tick(B.Plant{parts(g, fu, e1, e2), feeds2(r1, r2)}, state(u)), after_of(mtick(g, fu, e1, e2, r1, r2, u)), tick_eq(u, g, fu, e1, e2, r1, r2)) :
        {B.after(B.Plant{parts(g, fu, e1, e2), feeds2(r1, r2)}, _) == B.Live{B.Plant{parts(g, fu, e1, e2), feeds2(r1, r2)}, state(u_of(mtick(g, fu, e1, e2, r1, r2, u)))} : B.Live}
      after_tk(mtick(g, fu, e1, e2, r1, r2, u), B.Plant{parts(g, fu, e1, e2), feeds2(r1, r2)})

def silicon_of(k: Tk) -> {M.silicon_in(B.report_of(after_of(k))) == msold(k) : Nat}:
  match k:
    case Tk{+u, sold, coal, sand}:
      {==}

def silicon_eq(x: Run) -> {B.silicon(emb(x)) == msold(mreport(x)) : Nat}:
  match x:
    case Run{Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}:
      %Equal.sym(B.After, B.tick(B.Plant{parts(g, fu, e1, e2), feeds2(r1, r2)}, state(u)), after_of(mtick(g, fu, e1, e2, r1, r2, u)), tick_eq(u, g, fu, e1, e2, r1, r2)) :
        {M.silicon_in(B.report_of(_)) == msold(mtick(g, fu, e1, e2, r1, r2, u)) : Nat}
      silicon_of(mtick(g, fu, e1, e2, r1, r2, u))

def coal_of(k: Tk) -> {M.coal_in(B.report_of(after_of(k))) == mcoal(k) : Nat}:
  match k:
    case Tk{+u, sold, coal, sand}:
      {==}

def coal_eq(x: Run) -> {B.coal(emb(x)) == mcoal(mreport(x)) : Nat}:
  match x:
    case Run{Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}:
      %Equal.sym(B.After, B.tick(B.Plant{parts(g, fu, e1, e2), feeds2(r1, r2)}, state(u)), after_of(mtick(g, fu, e1, e2, r1, r2, u)), tick_eq(u, g, fu, e1, e2, r1, r2)) :
        {M.coal_in(B.report_of(_)) == mcoal(mtick(g, fu, e1, e2, r1, r2, u)) : Nat}
      coal_of(mtick(g, fu, e1, e2, r1, r2, u))

def sand_of(k: Tk) -> {M.sand_in(B.report_of(after_of(k))) == msand(k) : Nat}:
  match k:
    case Tk{+u, sold, coal, sand}:
      {==}

def sand_eq(x: Run) -> {B.sand(emb(x)) == msand(mreport(x)) : Nat}:
  match x:
    case Run{Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}:
      %Equal.sym(B.After, B.tick(B.Plant{parts(g, fu, e1, e2), feeds2(r1, r2)}, state(u)), after_of(mtick(g, fu, e1, e2, r1, r2, u)), tick_eq(u, g, fu, e1, e2, r1, r2)) :
        {M.sand_in(B.report_of(_)) == msand(mtick(g, fu, e1, e2, r1, r2, u)) : Nat}
      sand_of(mtick(g, fu, e1, e2, r1, r2, u))

def z0() -> Z:
  Z{Sk{0n, 0n, False{}}, Sk{0n, 0n, False{}}, 0n, 0, 0n, 0n, 0, 0n, P0{}, M.one(), 0n, P0{}, M.one(), 0n, P0{}, M.one(), 0n, 0n, 0n}

def u0() -> U:
  U{z0(), [0n, 1n, 3n, 6n, 7n, 8n, 9n, 10n], 0n, 0n, 0n, False{}, False{}}

def run0(+t: M.Timing, +l: B.Luck, c: R.Rate, s: R.Rate) -> Run:
  Run{Env{gain_of(t), full_of(t), turn1(l), turn2(l), R.per_tick(c), R.per_tick(s)}, u0()}

def started(l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {B.start(B.site(two_fed(c, s)), l, Bool.not(B.placed(two_fed(c, s))) || B.dock_short(B.site(two_fed(c, s)), l)) == state(u0()) : B.State}:
  match l:
    case B.Luck{o, u}:
      {==}

# The model's start state for this print, for every timing, luck and supply.
def init_eq(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {B.init(B.Job{two_fed(c, s), t, l}) == emb(run0(t, l, c, s)) : B.Live}:
  %Equal.sym(B.Plant, B.compile(B.Job{two_fed(c, s), t, l}), B.Plant{parts(gain_of(t), full_of(t), turn1(l), turn2(l)), feeds2(R.per_tick(c), R.per_tick(s))}, compiled(t, l, c, s)) :
    {B.Live{_, B.start(B.site(two_fed(c, s)), l, Bool.not(B.placed(two_fed(c, s))) || B.dock_short(B.site(two_fed(c, s)), l))} == emb(run0(t, l, c, s)) : B.Live}
  %Equal.sym(B.State, B.start(B.site(two_fed(c, s)), l, Bool.not(B.placed(two_fed(c, s))) || B.dock_short(B.site(two_fed(c, s)), l)), state(u0()), started(l, c, s)) :
    {B.Live{B.Plant{parts(gain_of(t), full_of(t), turn1(l), turn2(l)), feeds2(R.per_tick(c), R.per_tick(s))}, _} == emb(run0(t, l, c, s)) : B.Live}
  {==}

# ---- The dial of P8 ----

def udial(u: U) -> T.Dial:
  match u:
    case U{Z{kc, ks, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault}:
      T.Dial{fault, [p1, p2]}

def mdial(x: Run) -> T.Dial:
  match x:
    case Run{e, u}:
      udial(u)

def dial_eq(x: Run) -> {L.dial(emb(x)) == mdial(x) : T.Dial}:
  match x:
    case Run{Env{g, fu, e1, e2, r1, r2}, U{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault}}:
      {==}

def mwork(+x: Run) -> Nat:
  T.work_on(~Run, ~mstep, ~mdial, x)

def work_eq(+x: Run) -> {T.work_on(~B.Live, ~B.step, ~L.dial, emb(x)) == mwork(x) : Nat}:
  %Equal.sym(B.Live, B.step(emb(x)), emb(mstep(x)), step_eq(x)) : {T.between(M.Float{}, L.dial(emb(x)), L.dial(_)) == mwork(x) : Nat}
  %Equal.sym(T.Dial, L.dial(emb(mstep(x))), mdial(mstep(x)), dial_eq(mstep(x))) : {T.between(M.Float{}, L.dial(emb(x)), _) == mwork(x) : Nat}
  %Equal.sym(T.Dial, L.dial(emb(x)), mdial(x), dial_eq(x)) : {T.between(M.Float{}, _, mdial(mstep(x))) == mwork(x) : Nat}
  {==}

# Whatever is counted per tick, the model's total over n ticks is the short machine's.
def made_eq(~a: B.Live -> Nat, ~b: Run -> Nat, ~same: @+x:Run -> {a(emb(x)) == b(x) : Nat}, n: Nat, +x: Run) ->
    {C.made(~B.Live, ~B.step, ~a, n, emb(x)) == C.made(~Run, ~mstep, ~b, n, x) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+(+p):
      %Equal.sym(Nat, a(emb(x)), b(x), same(x)) :
        {Nat.add(_, C.made(~B.Live, ~B.step, ~a, p, B.step(emb(x)))) == Nat.add(b(x), C.made(~Run, ~mstep, ~b, p, mstep(x))) : Nat}
      %Equal.sym(B.Live, B.step(emb(x)), emb(mstep(x)), step_eq(x)) :
        {Nat.add(b(x), C.made(~B.Live, ~B.step, ~a, p, _)) == Nat.add(b(x), C.made(~Run, ~mstep, ~b, p, mstep(x))) : Nat}
      Equal.cong(Nat, Nat, m => Nat.add(b(x), m), C.made(~B.Live, ~B.step, ~a, p, emb(mstep(x))), C.made(~Run, ~mstep, ~b, p, mstep(x)),
        made_eq(~a, ~b, ~same, p, mstep(x)))


# ---- The items of a belt (supply), speed 43003360 ----

def Le_f(a: Nat, b: Nat) -> Data:
  {Nat.is_le(a, b) == True{} : Bool}
# ---- How far an item is from the end of its belt ----

def speed_f() -> U32:
  43003360

def k1_f() -> M.No(T.tall32(M.one())):
  {==}

def k2_f() -> M.No(T.tall32(536870912)):
  {==}

def k3_f() -> M.No(T.tall32(1073741824)):
  {==}

def k4_f() -> M.No(T.tall32(0)):
  {==}

def k5_f() -> M.No(T.tall32(43003328)):
  {==}

def k6_f() -> M.No(T.tall32(32)):
  {==}

def k7_f() -> Le_f(32n, T.val(32)):
  {==}

def k8_f() -> T.Under(M.one(), 1073741824):
  {==}

def k9_f() -> M.Yes(T.capped(M.one(), M.one())):
  {==}

def k10_f() -> T.Below(0, M.one()):
  {==}

def k11_f() -> M.No(T.tall32(96)):
  {==}

def k12_f() -> Le_f(96n, T.val(96)):
  {==}

def k13_f() -> Le_f(T.val(0), 0n):
  {==}

def k14_f() -> T.Under(speed_f(), 536870912):
  {==}

def k15_f() -> M.Yes(T.capped((M.one() + speed_f() : U32), 1073741824)):
  {==}

def k16_f() -> T.Below((43003328 + 32 : U32), speed_f()):
  {==}

def k17_f() -> M.No(T.tall32(M.gap())):
  {==}

def k18_f() -> M.No(T.tall32(214748464)):
  {==}

def k19_f() -> T.Below((M.gap() + 96 : U32), 214748464):
  {==}

def below_refl_f(+x: U32) -> T.Below(x, x):
  T.val_le(x, x, A.le_refl(T.val(x)))

def nlt_below_f(+a: U32, +b: U32, e: M.No(U32.is_lt(a, b))) -> T.Below(b, a):
  T.val_le(b, a, T.nlt_val(a, b, e))

def pos_pick_f(b: Bool, +o: U32, +x: U32, +y: U32, +D: U32, hx: T.Below(o, (x + D : U32)), hy: T.Below(o, (y + D : U32))) ->
    T.Below(o, (M.pick(b, x, y) + D : U32)):
  match b:
    case True{}:
      hx
    case False{}:
      hy

def self_add_f(+o: U32, +D: U32, +to: M.No(T.tall32(o)), +tD: M.No(T.tall32(D))) -> T.Below(o, (o + D : U32)):
  T.val_le(o, (o + D : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [T.val(o), T.val((o + D : U32)), T.val(D)], (T.add_least(o, D, to, tD), Unit{}), {==}))

def add_le_f(+a: U32, +b: U32, +h: U32, +k: U32, +th: M.No(T.tall32(h)), +tk: M.No(T.tall32(k)), +x: T.Below(a, h), +y: T.Below(b, k)) ->
    T.Below((a + b : U32), (h + k : U32)):
  T.val_le((a + b : U32), (h + k : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{2n}}], [T.val((a + b : U32)), T.val((h + k : U32)), T.val(k), T.val(b)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{4n}, T.V{5n}}], [T.val((a + b : U32)), T.val(k), T.val((h + k : U32)), T.val(b), T.val(a), T.val(h)], (T.add_most(a, b, T.small(a, h, x, th), T.small(b, k, y, tk)), (T.add_least(h, k, th, tk), (T.le_val(a, h, x), Unit{}))), {==}) : Le_f(Nat.add(T.val((a + b : U32)), T.val(k)), Nat.add(T.val((h + k : U32)), T.val(b)))}, (T.le_val(b, k, y), Unit{})), {==}))

def add_zero_f(+o: U32, +p: U32, +z: U32, +tp: M.No(T.tall32(p)), +tz: M.No(T.tall32(z)), +hz: Le_f(T.val(z), 0n), +h: T.Below(o, (p + z : U32))) -> T.Below(o, p):
  T.val_le(o, p, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.K{0n}}], [T.val(o), T.val(p), T.val((p + z : U32)), T.val(z)], (T.le_val(o, (p + z : U32), h), (T.add_most(p, z, tp, tz), (hz, Unit{}))), {==}))

# Adding a small constant k, counted as n.
def add_k_f(+w: U32, +k: U32, +n: Nat, +tw: M.No(T.tall32(w)), +tk: M.No(T.tall32(k)), +hk: Le_f(n, T.val(k))) -> Le_f(Nat.add(T.val(w), n), T.val((w + k : U32))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [T.val(w), n, T.val((w + k : U32)), T.val(k)], (T.add_least(w, k, tw, tk), (hk, Unit{})), {==})

# A sum of a position and a step no larger than s rounds to 32 less at worst and stays short.
def round_sum_f(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) ->
    M.Both(Le_f(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32))))):
  +ts = {T.small(s, 536870912, T.lt_le(s, 536870912, ys), k2_f()) : M.No(T.tall32(s))}
  +top = {T.push_top(p, x, tp, T.lt_of(x, s, 536870912, xs, ys)) : T.Under((p + x : U32), 1073741824)}
  +le = {add_le_f(p, x, M.one(), s, k1_f(), ts, tp, xs) : T.Below((p + x : U32), (M.one() + s : U32))}
  (T.round_loses((p + x : U32), top),
    T.small(M.rounded((p + x : U32)), 1073741824, T.rounded_under((p + x : U32), (M.one() + s : U32), 1073741824, le, top, cap), k3_f()))

def round_lo_f(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) -> Le_f(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)):
  T.first(Le_f(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32)))), round_sum_f(p, x, s, tp, xs, ys, cap))

def round_nt_f(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) -> M.No(T.tall32(M.rounded((p + x : U32)))):
  T.second(Le_f(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32)))), round_sum_f(p, x, s, tp, xs, ys, cap))

# The heart of a free move: r is the rounded sum p + s, and D1 <= D0 + w with w + 32 <= s.
def lead_core_f(+o: U32, +p: U32, +s: U32, +w: U32, +D1: U32, +D0: U32, +r: U32,
  +tp: M.No(T.tall32(p)), +ts: M.No(T.tall32(s)), +tw: M.No(T.tall32(w)), +t1: M.No(T.tall32(D1)), +t0: M.No(T.tall32(D0)), +tr: M.No(T.tall32(r)),
  +hr: Le_f(T.val((p + s : U32)), Nat.add(T.val(r), 32n)), +hw: T.Below((w + 32 : U32), s),
  +h: T.Below(o, (p + D1 : U32)), +t: T.Below(D1, (D0 + w : U32))) -> T.Below(o, (r + D0 : U32)):
  T.val_le(o, (r + D0 : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.K{32n}}}, T.Claim{T.Plus{T.V{4n}, T.K{32n}}, T.V{2n}}, T.Claim{T.Plus{T.V{5n}, T.V{3n}}, T.V{1n}}], [T.val(o), T.val((r + D0 : U32)), T.val((w + 32 : U32)), T.val(D0), T.val(w), T.val(r)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.K{32n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{6n}}}, T.Claim{T.V{6n}, T.Plus{T.V{4n}, T.K{32n}}}, T.Claim{T.V{1n}, T.V{5n}}], [T.val(o), T.val((w + 32 : U32)), T.val(D0), T.val(w), T.val(r), T.val(s), T.val((p + s : U32))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{4n}}], [T.val(o), T.val(s), T.val(D0), T.val(w), T.val((p + s : U32)), T.val(p), T.val((D0 + w : U32))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}], [T.val(o), T.val(p), T.val((D0 + w : U32)), T.val((p + D1 : U32)), T.val(D1)], (T.le_val(o, (p + D1 : U32), h), (T.add_most(p, D1, tp, t1), (T.le_val(D1, (D0 + w : U32), t), Unit{}))), {==}) : Le_f(T.val(o), Nat.add(T.val(p), T.val((D0 + w : U32))))}, (T.add_most(D0, w, t0, tw), (T.add_least(p, s, tp, ts), Unit{}))), {==}) : Le_f(Nat.add(T.val(o), T.val(s)), Nat.add(Nat.add(T.val(D0), T.val(w)), T.val((p + s : U32))))}, (hr, (T.le_val((w + 32 : U32), s, hw), Unit{}))), {==}) : Le_f(Nat.add(T.val(o), T.val((w + 32 : U32))), Nat.add(Nat.add(Nat.add(T.val(D0), T.val(w)), T.val(r)), 32n))}, (add_k_f(w, 32, 32n, tw, k6_f(), k7_f()), (T.add_least(r, D0, tr, t0), Unit{}))), {==}))

# The lead item: within D1 of the end before its move, within D0 after it.
def lead_gen_f(+p: U32, +s: U32, +w: U32, +D1: U32, +D0: U32,
  +tp: T.Below(p, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: M.No(T.tall32(w)), +t1: M.No(T.tall32(D1)), +t0: M.No(T.tall32(D0)), +hw: T.Below((w + 32 : U32), s),
  +h: T.Below(M.one(), (p + D1 : U32)), +t: T.Below(D1, (D0 + w : U32))) ->
    T.Below(M.one(), (M.lead(p, s, M.one()) + D0 : U32)):
  +r = {M.rounded((p + s : U32)) : U32}
  +ts = {T.small(s, 536870912, T.lt_le(s, 536870912, ys), k2_f()) : M.No(T.tall32(s))}
  +hr = {round_lo_f(p, s, s, tp, below_refl_f(s), ys, cap) : Le_f(T.val((p + s : U32)), Nat.add(T.val(M.rounded((p + s : U32))), 32n))}
  +tr = {round_nt_f(p, s, s, tp, below_refl_f(s), ys, cap) : M.No(T.tall32(M.rounded((p + s : U32))))}
  +same = {self_add_f(M.one(), D0, k1_f(), t0) : T.Below(M.one(), (M.one() + D0 : U32))}
  +core = {lead_core_f(M.one(), p, s, w, D1, D0, r, T.small(p, M.one(), tp, k1_f()), ts, tw, t1, t0, tr, hr, hw, h, t) : T.Below(M.one(), (r + D0 : U32))}
  +low = {pos_pick_f(U32.is_lt(M.one(), r), M.one(), M.one(), r, D0, same, core) : T.Below(M.one(), (M.lower(r, M.one()) + D0 : U32))}
  pos_pick_f(U32.is_lt(M.one(), M.lower(r, M.one())), M.one(), M.one(), M.lower(r, M.one()), D0, same, low)

# max(a - b, 0) loses 32 at worst and stays on the belt.
def above_if_f(c: Bool, +a: U32, +b: U32, +z: U32, +ta: T.Below(a, M.one()), +hz: T.Below(z, M.one()), +e: {U32.is_lt(b, a) == c : Bool}) ->
    M.Both(Le_f(T.val(a), Nat.add(Nat.add(T.val(M.pick(c, M.rounded((a - b : U32)), z)), T.val(b)), 32n)),
      T.Below(M.pick(c, M.rounded((a - b : U32)), z), M.one())):
  match c:
    case True{}:
      +hb = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [T.val(b), T.val(a)], (T.lt_val(b, a, e), Unit{}), {==}) : Le_f(T.val(b), T.val(a))}
      +in = {T.below_trans((a - b : U32), a, M.one(), T.val_le((a - b : U32), a,
          T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [T.val((a - b : U32)), T.val(a), T.val(b)], (T.sub_val(a, b, hb), Unit{}), {==})), ta) : T.Below((a - b : U32), M.one())}
      +top = {T.lt_of((a - b : U32), M.one(), 1073741824, in, k8_f()) : T.Under((a - b : U32), 1073741824)}
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{32n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.K{32n}}}], [T.val(a), T.val(M.rounded((a - b : U32))), T.val(b), T.val((a - b : U32))], (T.sub_keeps(a, b), (T.round_loses((a - b : U32), top), Unit{})), {==}),
        T.rounded_under((a - b : U32), M.one(), M.one(), in, top, k9_f()))
    case False{}:
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{32n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [T.val(a), T.val(z), T.val(b)], (T.nlt_val(b, a, e), Unit{}), {==}), hz)

def above_val_f(+a: U32, +b: U32, +ta: T.Below(a, M.one())) ->
    M.Both(Le_f(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one())):
  above_if_f(U32.is_lt(b, a), a, b, 0, ta, k10_f(), {==})

def above_lo_f(+a: U32, +b: U32, +ta: T.Below(a, M.one())) -> Le_f(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)):
  T.first(Le_f(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one()), above_val_f(a, b, ta))

def above_in_f(+a: U32, +b: U32, +ta: T.Below(a, M.one())) -> T.Below(M.above(a, b), M.one()):
  T.second(Le_f(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one()), above_val_f(a, b, ta))

# M.follow with the gap as an argument.
def follow_g_f(+q: U32, ahead: U32, g: U32, s: U32, limit: U32) -> U32:
  M.within(M.lower(M.rounded((q + M.lower(M.above(M.above(ahead, g), q), s) : U32)), limit))

# A follower held up by the item ahead ends within Dp + g96 of the end.
def jam_core_f(+o: U32, +q: U32, +ahead: U32, +g: U32, +g96: U32, +Dp: U32, +D: U32, +A2: U32, +r: U32,
  +tq: M.No(T.tall32(q)), +ta: M.No(T.tall32(ahead)), +tA: M.No(T.tall32(A2)), +tr: M.No(T.tall32(r)), +tg: M.No(T.tall32(g)), +tg96: M.No(T.tall32(g96)), +tDp: M.No(T.tall32(Dp)), +tD: M.No(T.tall32(D)),
  +hg: T.Below((g + 96 : U32), g96), +hp: T.Below(o, (ahead + Dp : U32)), +t2: T.Below((Dp + g96 : U32), D),
  +f: Le_f(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n)),
  +hr: Le_f(T.val((q + A2 : U32)), Nat.add(T.val(r), 32n))) -> T.Below(o, (r + D : U32)):
  T.val_le(o, (r + D : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}], [T.val(o), T.val((r + D : U32)), T.val(r), T.val(D)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}, T.K{96n}}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.Plus{T.V{4n}, T.K{96n}}, T.V{5n}}], [T.val(o), T.val(r), T.val(D), T.val(g96), T.val(g), T.val((g + 96 : U32))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.K{96n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{2n}}, T.V{3n}}, T.K{96n}}}, T.Claim{T.V{6n}, T.V{4n}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{6n}}], [T.val(o), T.val(g96), T.val(g), T.val(r), T.val(D), T.val(Dp), T.val((Dp + g96 : U32))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.K{96n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{4n}}, T.V{5n}}, T.V{2n}}, T.K{64n}}}, T.Claim{T.Plus{T.V{5n}, T.V{4n}}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{3n}, T.K{32n}}}], [T.val(o), T.val(Dp), T.val(g), T.val(r), T.val(A2), T.val(q), T.val((q + A2 : U32))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{64n}}}, [T.Claim{T.V{0n}, T.V{5n}}, T.Claim{T.V{5n}, T.Plus{T.V{6n}, T.V{1n}}}, T.Claim{T.V{6n}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.K{64n}}}], [T.val(o), T.val(Dp), T.val(A2), T.val(q), T.val(g), T.val((ahead + Dp : U32)), T.val(ahead)], (T.le_val(o, (ahead + Dp : U32), hp), (T.add_most(ahead, Dp, ta, tDp), (f, Unit{}))), {==}) : Le_f(T.val(o), Nat.add(Nat.add(Nat.add(Nat.add(T.val(Dp), T.val(A2)), T.val(q)), T.val(g)), 64n))}, (T.add_least(q, A2, tq, tA), (hr, Unit{}))), {==}) : Le_f(T.val(o), Nat.add(Nat.add(Nat.add(T.val(Dp), T.val(g)), T.val(r)), 96n))}, (T.le_val((Dp + g96 : U32), D, t2), (T.add_least(Dp, g96, tDp, tg96), Unit{}))), {==}) : Le_f(Nat.add(T.val(o), T.val(g96)), Nat.add(Nat.add(Nat.add(T.val(g), T.val(r)), T.val(D)), 96n))}, (T.le_val((g + 96 : U32), g96, hg), (add_k_f(g, 96, 96n, tg, k11_f(), k12_f()), Unit{}))), {==}) : Le_f(T.val(o), Nat.add(T.val(r), T.val(D)))}, (T.add_least(r, D, tr, tD), Unit{})), {==}))

# The step of a follower is the speed s (free) or what is left behind the item ahead, A2.
def follow_st_f(c: Bool, +q: U32, +ahead: U32, +g: U32, +s: U32, +w: U32, +g96: U32, +Dq: U32, +Dp: U32, +D: U32, +A2: U32,
  +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: M.No(T.tall32(w)), +tg: M.No(T.tall32(g)), +tg96: M.No(T.tall32(g96)), +tDq: M.No(T.tall32(Dq)), +tDp: M.No(T.tall32(Dp)), +tD: M.No(T.tall32(D)),
  +hw: T.Below((w + 32 : U32), s), +hg: T.Below((g + 96 : U32), g96),
  +hq: T.Below(M.one(), (q + Dq : U32)), +hp: T.Below(M.one(), (ahead + Dp : U32)),
  +t1: T.Below(Dq, (D + w : U32)), +t2: T.Below((Dp + g96 : U32), D),
  +f: Le_f(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n)), +b2: T.Below(A2, M.one()),
  +e: {U32.is_lt(s, A2) == c : Bool}) ->
    T.Below(M.one(), (M.rounded((q + M.pick(c, s, A2) : U32)) + D : U32)):
  match c:
    case True{}:
      +hr = {round_lo_f(q, s, s, tq, below_refl_f(s), ys, cap) : Le_f(T.val((q + s : U32)), Nat.add(T.val(M.rounded((q + s : U32))), 32n))}
      +tr = {round_nt_f(q, s, s, tq, below_refl_f(s), ys, cap) : M.No(T.tall32(M.rounded((q + s : U32))))}
      lead_core_f(M.one(), q, s, w, Dq, D, M.rounded((q + s : U32)), T.small(q, M.one(), tq, k1_f()), T.small(s, 536870912, T.lt_le(s, 536870912, ys), k2_f()), tw, tDq, tD, tr, hr, hw, hq, t1)
    case False{}:
      +xs = {nlt_below_f(s, A2, e) : T.Below(A2, s)}
      +hr = {round_lo_f(q, A2, s, tq, xs, ys, cap) : Le_f(T.val((q + A2 : U32)), Nat.add(T.val(M.rounded((q + A2 : U32))), 32n))}
      +tr = {round_nt_f(q, A2, s, tq, xs, ys, cap) : M.No(T.tall32(M.rounded((q + A2 : U32))))}
      +r = {M.rounded((q + A2 : U32)) : U32}
      jam_core_f(M.one(), q, ahead, g, g96, Dp, D, A2, r, T.small(q, M.one(), tq, k1_f()), T.small(ahead, M.one(), ta, k1_f()), T.small(A2, M.one(), b2, k1_f()), tr, tg, tg96, tDp, tD, hg, hp, t2, f, hr)

# A follower: within Dq before its move and behind an item within Dp, within D after it,
# if D >= Dq - w (free) and D >= Dp + g96 (held up by the item ahead).
def follow_gen_f(+q: U32, +ahead: U32, +g: U32, +s: U32, +w: U32, +g96: U32, +Dq: U32, +Dp: U32, +D: U32,
  +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: M.No(T.tall32(w)), +tg: M.No(T.tall32(g)), +tg96: M.No(T.tall32(g96)), +tDq: M.No(T.tall32(Dq)), +tDp: M.No(T.tall32(Dp)), +tD: M.No(T.tall32(D)),
  +hw: T.Below((w + 32 : U32), s), +hg: T.Below((g + 96 : U32), g96),
  +hq: T.Below(M.one(), (q + Dq : U32)), +hp: T.Below(M.one(), (ahead + Dp : U32)),
  +t1: T.Below(Dq, (D + w : U32)), +t2: T.Below((Dp + g96 : U32), D)) ->
    T.Below(M.one(), (follow_g_f(q, ahead, g, s, M.one()) + D : U32)):
  +A1 = {M.above(ahead, g) : U32}
  +A2 = {M.above(A1, q) : U32}
  +f1 = {above_lo_f(ahead, g, ta) : Le_f(T.val(ahead), Nat.add(Nat.add(T.val(A1), T.val(g)), 32n))}
  +b1 = {above_in_f(ahead, g, ta) : T.Below(A1, M.one())}
  +f2 = {above_lo_f(A1, q, b1) : Le_f(T.val(A1), Nat.add(Nat.add(T.val(A2), T.val(q)), 32n))}
  +b2 = {above_in_f(A1, q, b1) : T.Below(A2, M.one())}
  +f = {T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.K{64n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{4n}, T.V{3n}}, T.K{32n}}}, T.Claim{T.V{4n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{32n}}}], [T.val(ahead), T.val(A2), T.val(q), T.val(g), T.val(A1)], (f1, (f2, Unit{})), {==}) :
    Le_f(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n))}
  +r = {M.rounded((q + M.lower(A2, s) : U32)) : U32}
  +same = {self_add_f(M.one(), D, k1_f(), tD) : T.Below(M.one(), (M.one() + D : U32))}
  +core = {follow_st_f(U32.is_lt(s, A2), q, ahead, g, s, w, g96, Dq, Dp, D, A2, tq, ta, ys, cap, tw, tg, tg96, tDq, tDp, tD, hw, hg, hq, hp, t1, t2, f, b2, {==}) :
    T.Below(M.one(), (r + D : U32))}
  +low = {pos_pick_f(U32.is_lt(M.one(), r), M.one(), M.one(), r, D, same, core) : T.Below(M.one(), (M.lower(r, M.one()) + D : U32))}
  pos_pick_f(U32.is_lt(M.one(), M.lower(r, M.one())), M.one(), M.one(), M.lower(r, M.one()), D, same, low)


# ---- Distances by visits: del_f(d) is what d free visits cover at least ----

def dels_f() -> +List<U32>:
  [43003328, 86006656, 129009984, 172013312, 215016640, 258019968, 301023296, 344026624, 387029952, 430033280, 473036608, 516039936, 559043264, 602046592, 645049920, 688053248, 731056576, 774059904, 817063232, 860066560, 903069888, 946073216, 989076544, 1032079872, 1075083200, 1118086528, 1161089856, 1204093184, 1247096512, 1290099840]

def dels12_f() -> +List<U32>:
  [258019968, 301023296, 344026624, 387029952, 430033280, 473036608, 516039936, 559043264, 602046592, 645049920, 688053248, 731056576, 774059904, 817063232, 860066560, 903069888, 946073216, 989076544, 1032079872, 1075083200, 1118086528, 1161089856, 1204093184, 1247096512, 1290099840]

def del_f(d: Nat) -> U32:
  T.lim_at(d, 0, dels_f())

def k20_f() -> T.Below(M.one(), (M.gap() + del_f(8n) : U32)):
  {==}

def k21_f() -> T.Under((M.gap() + del_f(7n) : U32), M.one()):
  {==}


# Each entry is short, at least the one before and at most 43003328 more.
def falls_f(xs: +List<U32>, +low: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, rest}:
      Bool.not(T.tall32(x)) && (U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)))

def falls_ok_f() -> M.Yes(falls_f(dels_f(), 0)):
  {==}

def del_nt_f(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls_f(xs, low))) -> M.No(T.tall32(T.lim_at(d, low, xs))):
  match d:
    case 0n:
      tl
    case 1n+p:
      match xs:
        case Nil{}:
          tl
        case Con{+x, +rest}:
          del_nt_f(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 43003328 : U32)), falls_f(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)), ok))))

def del_up_f(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls_f(xs, low))) -> T.Below(T.lim_at(d, low, xs), T.lim_at(1n+d, low, xs)):
  match d:
    case 0n:
      match xs:
        case Nil{}:
          below_refl_f(low)
        case Con{+x, +rest}:
          M.left(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)), ok))
    case 1n+p:
      match xs:
        case Nil{}:
          below_refl_f(low)
        case Con{+x, +rest}:
          del_up_f(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 43003328 : U32)), falls_f(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)), ok))))

def del_step_f(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls_f(xs, low))) ->
    T.Below(T.lim_at(1n+d, low, xs), (T.lim_at(d, low, xs) + 43003328 : U32)):
  match d:
    case 0n:
      match xs:
        case Nil{}:
          self_add_f(low, 43003328, tl, k5_f())
        case Con{+x, +rest}:
          M.left(U32.is_le(x, (low + 43003328 : U32)), falls_f(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)), ok)))
    case 1n+p:
      match xs:
        case Nil{}:
          self_add_f(low, 43003328, tl, k5_f())
        case Con{+x, +rest}:
          del_step_f(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 43003328 : U32)), falls_f(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)), ok))))

def del_ge_f(d: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(falls_f(xs, low))) -> T.Below(low, T.lim_at(d, low, xs)):
  match d:
    case 0n:
      below_refl_f(low)
    case 1n+(+p):
      match xs:
        case Nil{}:
          below_refl_f(low)
        case Con{+x, +rest}:
          T.below_trans(low, x, T.lim_at(p, x, rest),
            M.left(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)), ok)),
            del_ge_f(p, x, rest, M.right(U32.is_le(x, (low + 43003328 : U32)), falls_f(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)), ok)))))

def del_mono_at_f(a: Nat, b: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(falls_f(xs, low)), h: Le_f(a, b)) ->
    T.Below(T.lim_at(a, low, xs), T.lim_at(b, low, xs)):
  match a b:
    case 0n q:
      del_ge_f(q, low, xs, ok)
    case 1n+p 0n:
      Empty.absurd(T.Below(T.lim_at(1n+p, low, xs), low), M.clash(h))
    case 1n+p 1n+q:
      match xs:
        case Nil{}:
          below_refl_f(low)
        case Con{+x, +rest}:
          del_mono_at_f(p, q, x, rest, M.right(U32.is_le(x, (low + 43003328 : U32)), falls_f(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_f(rest, x)), ok))), h)

def del_tall_f(+d: Nat) -> M.No(T.tall32(del_f(d))):
  del_nt_f(d, 0, dels_f(), k4_f(), falls_ok_f())

def del_mono_f(+a: Nat, +b: Nat, h: Le_f(a, b)) -> T.Below(del_f(a), del_f(b)):
  del_mono_at_f(a, b, 0, dels_f(), falls_ok_f(), h)

def del_next_f(+d: Nat) -> T.Below(del_f(1n+d), (del_f(d) + 43003328 : U32)):
  del_step_f(d, 0, dels_f(), k4_f(), falls_ok_f())

# 5 visits cover the gap between two items and three roundings.
def far_f(xa: +List<U32>, xb: +List<U32>, +la: U32, +lb: U32) -> Bool:
  match xa xb:
    case Con{+x, ra} Con{+y, rb}:
      U32.is_le((la + 214748464 : U32), lb) && far_f(ra, rb, x, y)
    case _ _:
      U32.is_le((la + 214748464 : U32), lb)

def far_ok_f() -> M.Yes(far_f(dels_f(), dels12_f(), 0, 215016640)):
  {==}

def far_at_f(d: Nat, +la: U32, xa: +List<U32>, +lb: U32, xb: +List<U32>, +ok: M.Yes(far_f(xa, xb, la, lb)),
  +fa: Le_f(d, T.size_of(xa)), +fb: Le_f(d, T.size_of(xb))) -> T.Below((T.lim_at(d, la, xa) + 214748464 : U32), T.lim_at(d, lb, xb)):
  match d:
    case 0n:
      match xa xb:
        case Con{+x, +ra} Con{+y, +rb}:
          M.left(U32.is_le((la + 214748464 : U32), lb), far_f(ra, rb, x, y), ok)
        case Con{x, ra} Nil{}:
          ok
        case Nil{} rb:
          ok
    case 1n+p:
      match xa xb:
        case Con{+x, +ra} Con{+y, +rb}:
          far_at_f(p, x, ra, y, rb, M.right(U32.is_le((la + 214748464 : U32), lb), far_f(ra, rb, x, y), ok), fa, fb)
        case Con{x, ra} Nil{}:
          Empty.absurd(T.Below((T.lim_at(1n+p, la, Con{x, ra}) + 214748464 : U32), lb), M.clash(fb))
        case Nil{} rb:
          Empty.absurd(T.Below((la + 214748464 : U32), T.lim_at(1n+p, lb, rb)), M.clash(fa))

def del_far_f(+d: Nat, +fit: Le_f(d, 25n)) -> T.Below((del_f(d) + 214748464 : U32), del_f(5n+d)):
  far_at_f(d, 0, dels_f(), 215016640, dels12_f(), far_ok_f(), T.lin(T.Claim{T.V{0n}, T.K{30n}}, [T.Claim{T.V{0n}, T.K{25n}}], [d], (fit, Unit{}), {==}), fit)

# ---- A deadline: the item reaches the end within d visits if nothing stops it ----

def pos_f(d: Nat, p: U32) -> Data:
  T.Below(M.one(), (p + del_f(d) : U32))

def pos_new_f() -> pos_f(13n, 0):
  {==}

def pos_end_f(+p: U32, +tp: T.Below(p, M.one()), +h: pos_f(0n, p)) -> T.Below(M.one(), p):
  add_zero_f(M.one(), p, 0, T.small(p, M.one(), tp, k1_f()), k4_f(), k13_f(), h)

def pos_at_f(+p: U32, +tp: T.Below(p, M.one()), +h: T.Below(M.one(), p)) -> pos_f(0n, p):
  T.below_trans(M.one(), p, (p + 0 : U32), h, self_add_f(p, 0, T.small(p, M.one(), tp, k1_f()), k4_f()))

def pos_mono_f(+d: Nat, +e: Nat, +p: U32, +tp: T.Below(p, M.one()), +le: Le_f(d, e), +h: pos_f(d, p)) -> pos_f(e, p):
  T.below_trans(M.one(), (p + del_f(d) : U32), (p + del_f(e) : U32), h,
    add_le_f(p, del_f(d), p, del_f(e), T.small(p, M.one(), tp, k1_f()), del_tall_f(e), below_refl_f(p), del_mono_f(d, e, le)))

def in_belt_f(+x: U32, h: M.AtMost(x)) -> T.Below(x, M.one()):
  nlt_below_f(M.one(), x, h)

# The lead item moves: one visit less.
def lead_far_f(+p: U32, +d: Nat, +tp: T.Below(p, M.one()), +h: pos_f(1n+d, p)) -> pos_f(d, M.lead(p, speed_f(), M.one())):
  lead_gen_f(p, speed_f(), 43003328, del_f(1n+d), del_f(d), tp, k14_f(), k15_f(), k5_f(), del_tall_f(1n+d), del_tall_f(d), k16_f(), h, del_next_f(d))

def pk_f(c: Bool, x: Nat, y: Nat) -> Nat:
  match c:
    case True{}:
      x
    case False{}:
      y

def mx_f(+a: Nat, +b: Nat) -> Nat:
  pk_f(Nat.is_le(a, b), b, a)

def le_mx_l_f.if(c: Bool, +a: Nat, +b: Nat, e: {Nat.is_le(a, b) == c : Bool}) -> Le_f(a, pk_f(c, b, a)):
  match c:
    case True{}:
      e
    case False{}:
      A.le_refl(a)

def le_mx_l_f(+a: Nat, +b: Nat) -> Le_f(a, mx_f(a, b)):
  le_mx_l_f.if(Nat.is_le(a, b), a, b, {==})

def le_mx_r_f.if(c: Bool, +a: Nat, +b: Nat, e: {Nat.is_le(a, b) == c : Bool}) -> Le_f(b, pk_f(c, b, a)):
  match c:
    case True{}:
      A.le_refl(b)
    case False{}:
      A.lt_le(b, a, A.lt_of_le_false(a, b, e))

def le_mx_r_f(+a: Nat, +b: Nat) -> Le_f(b, mx_f(a, b)):
  le_mx_r_f.if(Nat.is_le(a, b), a, b, {==})

def mx_add_le_f.if(c: Bool, -a: Nat, -b: Nat, -k: Nat, -r: Nat, ha: Le_f(Nat.add(a, k), r), hb: Le_f(Nat.add(b, k), r)) -> Le_f(Nat.add(pk_f(c, b, a), k), r):
  match c:
    case True{}:
      hb
    case False{}:
      ha

def mx_add_le_f(+a: Nat, +b: Nat, -k: Nat, -r: Nat, ha: Le_f(Nat.add(a, k), r), hb: Le_f(Nat.add(b, k), r)) -> Le_f(Nat.add(mx_f(a, b), k), r):
  mx_add_le_f.if(Nat.is_le(a, b), a, b, k, r, ha, hb)

# The same for a deadline that was one more a visit ago.
def mxp_add_le_f(a: Nat, +b: Nat, -k: Nat, -r: Nat, ha: Le_f(Nat.add(a, k), 1n+r), hb: Le_f(Nat.add(b, k), r)) -> Le_f(Nat.add(mx_f(A.pred(a), b), k), r):
  match a:
    case 0n:
      %Equal.sym(Bool, Nat.is_le(0n, b), True{}, A.zero_le(b)) : Le_f(Nat.add(pk_f(_, b, 0n), k), r)
      hb
    case 1n+(+p):
      mx_add_le_f(p, b, k, r, ha, hb)

def free_of_f(dq: Nat, +m: Nat, h: Le_f(A.pred(dq), m)) -> T.Below(del_f(dq), (del_f(m) + 43003328 : U32)):
  match dq:
    case 0n:
      T.below_trans(del_f(0n), del_f(m), (del_f(m) + 43003328 : U32), del_mono_f(0n, m, A.zero_le(m)), self_add_f(del_f(m), 43003328, del_tall_f(m), k5_f()))
    case 1n+(+k):
      T.below_trans(del_f(1n+k), (del_f(k) + 43003328 : U32), (del_f(m) + 43003328 : U32), del_next_f(k),
        T.shift_le(del_f(k), del_f(m), 43003328, del_tall_f(m), k5_f(), del_mono_f(k, m, h)))

# A follower moves: one visit less, or twelve more than the item ahead.
def follow_far_f(+q: U32, +ahead: U32, +dq: Nat, +dp: Nat, +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()),
  +hq: pos_f(dq, q), +hp: pos_f(dp, ahead), +fit: Le_f(dp, 25n)) -> pos_f(mx_f(A.pred(dq), 5n+dp), M.follow(q, ahead, speed_f(), M.one())):
  +m = {mx_f(A.pred(dq), 5n+dp) : Nat}
  follow_gen_f(q, ahead, M.gap(), speed_f(), 43003328, 214748464, del_f(dq), del_f(dp), del_f(m), tq, ta, k14_f(), k15_f(), k5_f(), k17_f(), k18_f(),
    del_tall_f(dq), del_tall_f(dp), del_tall_f(m), k16_f(), k19_f(), hq, hp, free_of_f(dq, m, le_mx_l_f(A.pred(dq), 5n+dp)),
    T.below_trans((del_f(dp) + 214748464 : U32), del_f(5n+dp), del_f(m), del_far_f(dp, fit), del_mono_f(5n+dp, m, le_mx_r_f(A.pred(dq), 5n+dp))))

# An item behind an open entrance is within 18 visits of the end.
def opened_f(+p: U32, +tp: T.Below(p, M.one()), +h: T.Below(M.gap(), p)) -> pos_f(8n, p):
  T.below_trans(M.one(), (M.gap() + del_f(8n) : U32), (p + del_f(8n) : U32), k20_f(),
    T.shift_le(M.gap(), p, del_f(8n), T.small(p, M.one(), tp, k1_f()), del_tall_f(8n), h))

def shut_core_f(+o: U32, +g: U32, +lo: U32, +D: U32, +tlo: M.No(T.tall32(lo)), +tg: M.No(T.tall32(g)), +tD: M.No(T.tall32(D)), +c: M.No(U32.is_le(g, lo)),
  +h: T.Below(o, (lo + D : U32)), +k: T.Under((g + D : U32), o)) -> Empty:
  T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{3n}}, T.V{0n}}], [T.val(o), T.val(D), T.val(g), T.val((g + D : U32))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{4n}}, T.V{2n}}], [T.val(o), T.val(D), T.val(g), T.val((lo + D : U32)), T.val(lo)], (T.le_val(o, (lo + D : U32), h), (T.add_most(lo, D, tlo, tD), (T.nle_val(g, lo, c), Unit{}))), {==}) : Le_f(Nat.add(T.val(o), 1n), Nat.add(T.val(D), T.val(g)))}, (T.add_least(g, D, tg, tD), (T.lt_val((g + D : U32), o, k), Unit{}))), {==}))

def shut_f.if(c: Bool, +lo: U32, +d: Nat, +tlo: T.Below(lo, M.one()), +shut: M.No(U32.is_le(M.gap(), lo)), +h: pos_f(d, lo),
  +e: {Nat.is_le(8n, d) == c : Bool}) -> Le_f(8n, d):
  match c:
    case True{}:
      e
    case False{}:
      Empty.absurd(Le_f(8n, d), shut_core_f(M.one(), M.gap(), lo, del_f(7n), T.small(lo, M.one(), tlo, k1_f()), k17_f(), del_tall_f(7n), shut,
        pos_mono_f(d, 7n, lo, tlo, A.succ_le_of_lt(d, 8n, A.lt_of_le_false(8n, d, e)), h), k21_f()))

# An item behind a shut entrance is at least 18 visits from the end.
def shut_f(+lo: U32, +d: Nat, +tlo: T.Below(lo, M.one()), +shut: M.No(U32.is_le(M.gap(), lo)), +h: pos_f(d, lo)) -> Le_f(8n, d):
  shut_f.if(Nat.is_le(8n, d), lo, d, tlo, shut, h, {==})

def low_l_f.if(c: Bool, +a: U32, +b: U32, e: {U32.is_lt(b, a) == c : Bool}) -> T.Below(M.pick(c, b, a), a):
  match c:
    case True{}:
      T.lt_le(b, a, e)
    case False{}:
      below_refl_f(a)

def low_l_f(+a: U32, +b: U32) -> T.Below(M.lower(a, b), a):
  low_l_f.if(U32.is_lt(b, a), a, b, {==})

def low_r_f.if(c: Bool, +a: U32, +b: U32, e: {U32.is_lt(b, a) == c : Bool}) -> T.Below(M.pick(c, b, a), b):
  match c:
    case True{}:
      below_refl_f(b)
    case False{}:
      nlt_below_f(b, a, e)

def low_r_f(+a: U32, +b: U32) -> T.Below(M.lower(a, b), b):
  low_r_f.if(U32.is_lt(b, a), a, b, {==})

def pos_low_f(+d: Nat, +a: U32, +b: U32, ha: pos_f(d, a), hb: pos_f(d, b)) -> pos_f(d, M.lower(a, b)):
  pos_pick_f(U32.is_lt(b, a), M.one(), b, a, del_f(d), hb, ha)


# ---- The items of a belt (outlet), speed 18790482 ----

def Le_o(a: Nat, b: Nat) -> Data:
  {Nat.is_le(a, b) == True{} : Bool}
# ---- How far an item is from the end of its belt ----

def speed_o() -> U32:
  18790482

def k1_o() -> M.No(T.tall32(M.one())):
  {==}

def k2_o() -> M.No(T.tall32(536870912)):
  {==}

def k3_o() -> M.No(T.tall32(1073741824)):
  {==}

def k4_o() -> M.No(T.tall32(0)):
  {==}

def k5_o() -> M.No(T.tall32(18790450)):
  {==}

def k6_o() -> M.No(T.tall32(32)):
  {==}

def k7_o() -> Le_o(32n, T.val(32)):
  {==}

def k8_o() -> T.Under(M.one(), 1073741824):
  {==}

def k9_o() -> M.Yes(T.capped(M.one(), M.one())):
  {==}

def k10_o() -> T.Below(0, M.one()):
  {==}

def k11_o() -> M.No(T.tall32(96)):
  {==}

def k12_o() -> Le_o(96n, T.val(96)):
  {==}

def k13_o() -> Le_o(T.val(0), 0n):
  {==}

def k14_o() -> T.Under(speed_o(), 536870912):
  {==}

def k15_o() -> M.Yes(T.capped((M.one() + speed_o() : U32), 1073741824)):
  {==}

def k16_o() -> T.Below((18790450 + 32 : U32), speed_o()):
  {==}

def k17_o() -> M.No(T.tall32(M.gap())):
  {==}

def k18_o() -> M.No(T.tall32(214748464)):
  {==}

def k19_o() -> T.Below((M.gap() + 96 : U32), 214748464):
  {==}

def below_refl_o(+x: U32) -> T.Below(x, x):
  T.val_le(x, x, A.le_refl(T.val(x)))

def nlt_below_o(+a: U32, +b: U32, e: M.No(U32.is_lt(a, b))) -> T.Below(b, a):
  T.val_le(b, a, T.nlt_val(a, b, e))

def pos_pick_o(b: Bool, +o: U32, +x: U32, +y: U32, +D: U32, hx: T.Below(o, (x + D : U32)), hy: T.Below(o, (y + D : U32))) ->
    T.Below(o, (M.pick(b, x, y) + D : U32)):
  match b:
    case True{}:
      hx
    case False{}:
      hy

def self_add_o(+o: U32, +D: U32, +to: M.No(T.tall32(o)), +tD: M.No(T.tall32(D))) -> T.Below(o, (o + D : U32)):
  T.val_le(o, (o + D : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [T.val(o), T.val((o + D : U32)), T.val(D)], (T.add_least(o, D, to, tD), Unit{}), {==}))

def add_le_o(+a: U32, +b: U32, +h: U32, +k: U32, +th: M.No(T.tall32(h)), +tk: M.No(T.tall32(k)), +x: T.Below(a, h), +y: T.Below(b, k)) ->
    T.Below((a + b : U32), (h + k : U32)):
  T.val_le((a + b : U32), (h + k : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{2n}}], [T.val((a + b : U32)), T.val((h + k : U32)), T.val(k), T.val(b)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{4n}, T.V{5n}}], [T.val((a + b : U32)), T.val(k), T.val((h + k : U32)), T.val(b), T.val(a), T.val(h)], (T.add_most(a, b, T.small(a, h, x, th), T.small(b, k, y, tk)), (T.add_least(h, k, th, tk), (T.le_val(a, h, x), Unit{}))), {==}) : Le_o(Nat.add(T.val((a + b : U32)), T.val(k)), Nat.add(T.val((h + k : U32)), T.val(b)))}, (T.le_val(b, k, y), Unit{})), {==}))

def add_zero_o(+o: U32, +p: U32, +z: U32, +tp: M.No(T.tall32(p)), +tz: M.No(T.tall32(z)), +hz: Le_o(T.val(z), 0n), +h: T.Below(o, (p + z : U32))) -> T.Below(o, p):
  T.val_le(o, p, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.K{0n}}], [T.val(o), T.val(p), T.val((p + z : U32)), T.val(z)], (T.le_val(o, (p + z : U32), h), (T.add_most(p, z, tp, tz), (hz, Unit{}))), {==}))

# Adding a small constant k, counted as n.
def add_k_o(+w: U32, +k: U32, +n: Nat, +tw: M.No(T.tall32(w)), +tk: M.No(T.tall32(k)), +hk: Le_o(n, T.val(k))) -> Le_o(Nat.add(T.val(w), n), T.val((w + k : U32))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [T.val(w), n, T.val((w + k : U32)), T.val(k)], (T.add_least(w, k, tw, tk), (hk, Unit{})), {==})

# A sum of a position and a step no larger than s rounds to 32 less at worst and stays short.
def round_sum_o(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) ->
    M.Both(Le_o(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32))))):
  +ts = {T.small(s, 536870912, T.lt_le(s, 536870912, ys), k2_o()) : M.No(T.tall32(s))}
  +top = {T.push_top(p, x, tp, T.lt_of(x, s, 536870912, xs, ys)) : T.Under((p + x : U32), 1073741824)}
  +le = {add_le_o(p, x, M.one(), s, k1_o(), ts, tp, xs) : T.Below((p + x : U32), (M.one() + s : U32))}
  (T.round_loses((p + x : U32), top),
    T.small(M.rounded((p + x : U32)), 1073741824, T.rounded_under((p + x : U32), (M.one() + s : U32), 1073741824, le, top, cap), k3_o()))

def round_lo_o(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) -> Le_o(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)):
  T.first(Le_o(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32)))), round_sum_o(p, x, s, tp, xs, ys, cap))

def round_nt_o(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) -> M.No(T.tall32(M.rounded((p + x : U32)))):
  T.second(Le_o(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32)))), round_sum_o(p, x, s, tp, xs, ys, cap))

# The heart of a free move: r is the rounded sum p + s, and D1 <= D0 + w with w + 32 <= s.
def lead_core_o(+o: U32, +p: U32, +s: U32, +w: U32, +D1: U32, +D0: U32, +r: U32,
  +tp: M.No(T.tall32(p)), +ts: M.No(T.tall32(s)), +tw: M.No(T.tall32(w)), +t1: M.No(T.tall32(D1)), +t0: M.No(T.tall32(D0)), +tr: M.No(T.tall32(r)),
  +hr: Le_o(T.val((p + s : U32)), Nat.add(T.val(r), 32n)), +hw: T.Below((w + 32 : U32), s),
  +h: T.Below(o, (p + D1 : U32)), +t: T.Below(D1, (D0 + w : U32))) -> T.Below(o, (r + D0 : U32)):
  T.val_le(o, (r + D0 : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.K{32n}}}, T.Claim{T.Plus{T.V{4n}, T.K{32n}}, T.V{2n}}, T.Claim{T.Plus{T.V{5n}, T.V{3n}}, T.V{1n}}], [T.val(o), T.val((r + D0 : U32)), T.val((w + 32 : U32)), T.val(D0), T.val(w), T.val(r)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.K{32n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{6n}}}, T.Claim{T.V{6n}, T.Plus{T.V{4n}, T.K{32n}}}, T.Claim{T.V{1n}, T.V{5n}}], [T.val(o), T.val((w + 32 : U32)), T.val(D0), T.val(w), T.val(r), T.val(s), T.val((p + s : U32))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{4n}}], [T.val(o), T.val(s), T.val(D0), T.val(w), T.val((p + s : U32)), T.val(p), T.val((D0 + w : U32))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}], [T.val(o), T.val(p), T.val((D0 + w : U32)), T.val((p + D1 : U32)), T.val(D1)], (T.le_val(o, (p + D1 : U32), h), (T.add_most(p, D1, tp, t1), (T.le_val(D1, (D0 + w : U32), t), Unit{}))), {==}) : Le_o(T.val(o), Nat.add(T.val(p), T.val((D0 + w : U32))))}, (T.add_most(D0, w, t0, tw), (T.add_least(p, s, tp, ts), Unit{}))), {==}) : Le_o(Nat.add(T.val(o), T.val(s)), Nat.add(Nat.add(T.val(D0), T.val(w)), T.val((p + s : U32))))}, (hr, (T.le_val((w + 32 : U32), s, hw), Unit{}))), {==}) : Le_o(Nat.add(T.val(o), T.val((w + 32 : U32))), Nat.add(Nat.add(Nat.add(T.val(D0), T.val(w)), T.val(r)), 32n))}, (add_k_o(w, 32, 32n, tw, k6_o(), k7_o()), (T.add_least(r, D0, tr, t0), Unit{}))), {==}))

# The lead item: within D1 of the end before its move, within D0 after it.
def lead_gen_o(+p: U32, +s: U32, +w: U32, +D1: U32, +D0: U32,
  +tp: T.Below(p, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: M.No(T.tall32(w)), +t1: M.No(T.tall32(D1)), +t0: M.No(T.tall32(D0)), +hw: T.Below((w + 32 : U32), s),
  +h: T.Below(M.one(), (p + D1 : U32)), +t: T.Below(D1, (D0 + w : U32))) ->
    T.Below(M.one(), (M.lead(p, s, M.one()) + D0 : U32)):
  +r = {M.rounded((p + s : U32)) : U32}
  +ts = {T.small(s, 536870912, T.lt_le(s, 536870912, ys), k2_o()) : M.No(T.tall32(s))}
  +hr = {round_lo_o(p, s, s, tp, below_refl_o(s), ys, cap) : Le_o(T.val((p + s : U32)), Nat.add(T.val(M.rounded((p + s : U32))), 32n))}
  +tr = {round_nt_o(p, s, s, tp, below_refl_o(s), ys, cap) : M.No(T.tall32(M.rounded((p + s : U32))))}
  +same = {self_add_o(M.one(), D0, k1_o(), t0) : T.Below(M.one(), (M.one() + D0 : U32))}
  +core = {lead_core_o(M.one(), p, s, w, D1, D0, r, T.small(p, M.one(), tp, k1_o()), ts, tw, t1, t0, tr, hr, hw, h, t) : T.Below(M.one(), (r + D0 : U32))}
  +low = {pos_pick_o(U32.is_lt(M.one(), r), M.one(), M.one(), r, D0, same, core) : T.Below(M.one(), (M.lower(r, M.one()) + D0 : U32))}
  pos_pick_o(U32.is_lt(M.one(), M.lower(r, M.one())), M.one(), M.one(), M.lower(r, M.one()), D0, same, low)

# max(a - b, 0) loses 32 at worst and stays on the belt.
def above_if_o(c: Bool, +a: U32, +b: U32, +z: U32, +ta: T.Below(a, M.one()), +hz: T.Below(z, M.one()), +e: {U32.is_lt(b, a) == c : Bool}) ->
    M.Both(Le_o(T.val(a), Nat.add(Nat.add(T.val(M.pick(c, M.rounded((a - b : U32)), z)), T.val(b)), 32n)),
      T.Below(M.pick(c, M.rounded((a - b : U32)), z), M.one())):
  match c:
    case True{}:
      +hb = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [T.val(b), T.val(a)], (T.lt_val(b, a, e), Unit{}), {==}) : Le_o(T.val(b), T.val(a))}
      +in = {T.below_trans((a - b : U32), a, M.one(), T.val_le((a - b : U32), a,
          T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [T.val((a - b : U32)), T.val(a), T.val(b)], (T.sub_val(a, b, hb), Unit{}), {==})), ta) : T.Below((a - b : U32), M.one())}
      +top = {T.lt_of((a - b : U32), M.one(), 1073741824, in, k8_o()) : T.Under((a - b : U32), 1073741824)}
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{32n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.K{32n}}}], [T.val(a), T.val(M.rounded((a - b : U32))), T.val(b), T.val((a - b : U32))], (T.sub_keeps(a, b), (T.round_loses((a - b : U32), top), Unit{})), {==}),
        T.rounded_under((a - b : U32), M.one(), M.one(), in, top, k9_o()))
    case False{}:
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{32n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [T.val(a), T.val(z), T.val(b)], (T.nlt_val(b, a, e), Unit{}), {==}), hz)

def above_val_o(+a: U32, +b: U32, +ta: T.Below(a, M.one())) ->
    M.Both(Le_o(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one())):
  above_if_o(U32.is_lt(b, a), a, b, 0, ta, k10_o(), {==})

def above_lo_o(+a: U32, +b: U32, +ta: T.Below(a, M.one())) -> Le_o(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)):
  T.first(Le_o(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one()), above_val_o(a, b, ta))

def above_in_o(+a: U32, +b: U32, +ta: T.Below(a, M.one())) -> T.Below(M.above(a, b), M.one()):
  T.second(Le_o(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one()), above_val_o(a, b, ta))

# M.follow with the gap as an argument.
def follow_g_o(+q: U32, ahead: U32, g: U32, s: U32, limit: U32) -> U32:
  M.within(M.lower(M.rounded((q + M.lower(M.above(M.above(ahead, g), q), s) : U32)), limit))

# A follower held up by the item ahead ends within Dp + g96 of the end.
def jam_core_o(+o: U32, +q: U32, +ahead: U32, +g: U32, +g96: U32, +Dp: U32, +D: U32, +A2: U32, +r: U32,
  +tq: M.No(T.tall32(q)), +ta: M.No(T.tall32(ahead)), +tA: M.No(T.tall32(A2)), +tr: M.No(T.tall32(r)), +tg: M.No(T.tall32(g)), +tg96: M.No(T.tall32(g96)), +tDp: M.No(T.tall32(Dp)), +tD: M.No(T.tall32(D)),
  +hg: T.Below((g + 96 : U32), g96), +hp: T.Below(o, (ahead + Dp : U32)), +t2: T.Below((Dp + g96 : U32), D),
  +f: Le_o(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n)),
  +hr: Le_o(T.val((q + A2 : U32)), Nat.add(T.val(r), 32n))) -> T.Below(o, (r + D : U32)):
  T.val_le(o, (r + D : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}], [T.val(o), T.val((r + D : U32)), T.val(r), T.val(D)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}, T.K{96n}}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.Plus{T.V{4n}, T.K{96n}}, T.V{5n}}], [T.val(o), T.val(r), T.val(D), T.val(g96), T.val(g), T.val((g + 96 : U32))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.K{96n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{2n}}, T.V{3n}}, T.K{96n}}}, T.Claim{T.V{6n}, T.V{4n}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{6n}}], [T.val(o), T.val(g96), T.val(g), T.val(r), T.val(D), T.val(Dp), T.val((Dp + g96 : U32))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.K{96n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{4n}}, T.V{5n}}, T.V{2n}}, T.K{64n}}}, T.Claim{T.Plus{T.V{5n}, T.V{4n}}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{3n}, T.K{32n}}}], [T.val(o), T.val(Dp), T.val(g), T.val(r), T.val(A2), T.val(q), T.val((q + A2 : U32))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{64n}}}, [T.Claim{T.V{0n}, T.V{5n}}, T.Claim{T.V{5n}, T.Plus{T.V{6n}, T.V{1n}}}, T.Claim{T.V{6n}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.K{64n}}}], [T.val(o), T.val(Dp), T.val(A2), T.val(q), T.val(g), T.val((ahead + Dp : U32)), T.val(ahead)], (T.le_val(o, (ahead + Dp : U32), hp), (T.add_most(ahead, Dp, ta, tDp), (f, Unit{}))), {==}) : Le_o(T.val(o), Nat.add(Nat.add(Nat.add(Nat.add(T.val(Dp), T.val(A2)), T.val(q)), T.val(g)), 64n))}, (T.add_least(q, A2, tq, tA), (hr, Unit{}))), {==}) : Le_o(T.val(o), Nat.add(Nat.add(Nat.add(T.val(Dp), T.val(g)), T.val(r)), 96n))}, (T.le_val((Dp + g96 : U32), D, t2), (T.add_least(Dp, g96, tDp, tg96), Unit{}))), {==}) : Le_o(Nat.add(T.val(o), T.val(g96)), Nat.add(Nat.add(Nat.add(T.val(g), T.val(r)), T.val(D)), 96n))}, (T.le_val((g + 96 : U32), g96, hg), (add_k_o(g, 96, 96n, tg, k11_o(), k12_o()), Unit{}))), {==}) : Le_o(T.val(o), Nat.add(T.val(r), T.val(D)))}, (T.add_least(r, D, tr, tD), Unit{})), {==}))

# The step of a follower is the speed s (free) or what is left behind the item ahead, A2.
def follow_st_o(c: Bool, +q: U32, +ahead: U32, +g: U32, +s: U32, +w: U32, +g96: U32, +Dq: U32, +Dp: U32, +D: U32, +A2: U32,
  +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: M.No(T.tall32(w)), +tg: M.No(T.tall32(g)), +tg96: M.No(T.tall32(g96)), +tDq: M.No(T.tall32(Dq)), +tDp: M.No(T.tall32(Dp)), +tD: M.No(T.tall32(D)),
  +hw: T.Below((w + 32 : U32), s), +hg: T.Below((g + 96 : U32), g96),
  +hq: T.Below(M.one(), (q + Dq : U32)), +hp: T.Below(M.one(), (ahead + Dp : U32)),
  +t1: T.Below(Dq, (D + w : U32)), +t2: T.Below((Dp + g96 : U32), D),
  +f: Le_o(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n)), +b2: T.Below(A2, M.one()),
  +e: {U32.is_lt(s, A2) == c : Bool}) ->
    T.Below(M.one(), (M.rounded((q + M.pick(c, s, A2) : U32)) + D : U32)):
  match c:
    case True{}:
      +hr = {round_lo_o(q, s, s, tq, below_refl_o(s), ys, cap) : Le_o(T.val((q + s : U32)), Nat.add(T.val(M.rounded((q + s : U32))), 32n))}
      +tr = {round_nt_o(q, s, s, tq, below_refl_o(s), ys, cap) : M.No(T.tall32(M.rounded((q + s : U32))))}
      lead_core_o(M.one(), q, s, w, Dq, D, M.rounded((q + s : U32)), T.small(q, M.one(), tq, k1_o()), T.small(s, 536870912, T.lt_le(s, 536870912, ys), k2_o()), tw, tDq, tD, tr, hr, hw, hq, t1)
    case False{}:
      +xs = {nlt_below_o(s, A2, e) : T.Below(A2, s)}
      +hr = {round_lo_o(q, A2, s, tq, xs, ys, cap) : Le_o(T.val((q + A2 : U32)), Nat.add(T.val(M.rounded((q + A2 : U32))), 32n))}
      +tr = {round_nt_o(q, A2, s, tq, xs, ys, cap) : M.No(T.tall32(M.rounded((q + A2 : U32))))}
      +r = {M.rounded((q + A2 : U32)) : U32}
      jam_core_o(M.one(), q, ahead, g, g96, Dp, D, A2, r, T.small(q, M.one(), tq, k1_o()), T.small(ahead, M.one(), ta, k1_o()), T.small(A2, M.one(), b2, k1_o()), tr, tg, tg96, tDp, tD, hg, hp, t2, f, hr)

# A follower: within Dq before its move and behind an item within Dp, within D after it,
# if D >= Dq - w (free) and D >= Dp + g96 (held up by the item ahead).
def follow_gen_o(+q: U32, +ahead: U32, +g: U32, +s: U32, +w: U32, +g96: U32, +Dq: U32, +Dp: U32, +D: U32,
  +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: M.No(T.tall32(w)), +tg: M.No(T.tall32(g)), +tg96: M.No(T.tall32(g96)), +tDq: M.No(T.tall32(Dq)), +tDp: M.No(T.tall32(Dp)), +tD: M.No(T.tall32(D)),
  +hw: T.Below((w + 32 : U32), s), +hg: T.Below((g + 96 : U32), g96),
  +hq: T.Below(M.one(), (q + Dq : U32)), +hp: T.Below(M.one(), (ahead + Dp : U32)),
  +t1: T.Below(Dq, (D + w : U32)), +t2: T.Below((Dp + g96 : U32), D)) ->
    T.Below(M.one(), (follow_g_o(q, ahead, g, s, M.one()) + D : U32)):
  +A1 = {M.above(ahead, g) : U32}
  +A2 = {M.above(A1, q) : U32}
  +f1 = {above_lo_o(ahead, g, ta) : Le_o(T.val(ahead), Nat.add(Nat.add(T.val(A1), T.val(g)), 32n))}
  +b1 = {above_in_o(ahead, g, ta) : T.Below(A1, M.one())}
  +f2 = {above_lo_o(A1, q, b1) : Le_o(T.val(A1), Nat.add(Nat.add(T.val(A2), T.val(q)), 32n))}
  +b2 = {above_in_o(A1, q, b1) : T.Below(A2, M.one())}
  +f = {T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.K{64n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{4n}, T.V{3n}}, T.K{32n}}}, T.Claim{T.V{4n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{32n}}}], [T.val(ahead), T.val(A2), T.val(q), T.val(g), T.val(A1)], (f1, (f2, Unit{})), {==}) :
    Le_o(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n))}
  +r = {M.rounded((q + M.lower(A2, s) : U32)) : U32}
  +same = {self_add_o(M.one(), D, k1_o(), tD) : T.Below(M.one(), (M.one() + D : U32))}
  +core = {follow_st_o(U32.is_lt(s, A2), q, ahead, g, s, w, g96, Dq, Dp, D, A2, tq, ta, ys, cap, tw, tg, tg96, tDq, tDp, tD, hw, hg, hq, hp, t1, t2, f, b2, {==}) :
    T.Below(M.one(), (r + D : U32))}
  +low = {pos_pick_o(U32.is_lt(M.one(), r), M.one(), M.one(), r, D, same, core) : T.Below(M.one(), (M.lower(r, M.one()) + D : U32))}
  pos_pick_o(U32.is_lt(M.one(), M.lower(r, M.one())), M.one(), M.one(), M.lower(r, M.one()), D, same, low)


# ---- Distances by visits: del_o(d) is what d free visits cover at least ----

def dels_o() -> +List<U32>:
  [18790450, 37580900, 56371350, 75161800, 93952250, 112742700, 131533150, 150323600, 169114050, 187904500, 206694950, 225485400, 244275850, 263066300, 281856750, 300647200, 319437650, 338228100, 357018550, 375809000, 394599450, 413389900, 432180350, 450970800, 469761250, 488551700, 507342150, 526132600, 544923050, 563713500, 582503950, 601294400, 620084850, 638875300, 657665750, 676456200, 695246650, 714037100, 732827550, 751618000, 770408450, 789198900, 807989350, 826779800, 845570250, 864360700, 883151150, 901941600, 920732050, 939522500, 958312950, 977103400, 995893850, 1014684300, 1033474750, 1052265200, 1071055650, 1089846100, 1108636550, 1127427000, 1146217450, 1165007900, 1183798350, 1202588800, 1221379250, 1240169700]

def dels12_o() -> +List<U32>:
  [244275850, 263066300, 281856750, 300647200, 319437650, 338228100, 357018550, 375809000, 394599450, 413389900, 432180350, 450970800, 469761250, 488551700, 507342150, 526132600, 544923050, 563713500, 582503950, 601294400, 620084850, 638875300, 657665750, 676456200, 695246650, 714037100, 732827550, 751618000, 770408450, 789198900, 807989350, 826779800, 845570250, 864360700, 883151150, 901941600, 920732050, 939522500, 958312950, 977103400, 995893850, 1014684300, 1033474750, 1052265200, 1071055650, 1089846100, 1108636550, 1127427000, 1146217450, 1165007900, 1183798350, 1202588800, 1221379250, 1240169700]

def del_o(d: Nat) -> U32:
  T.lim_at(d, 0, dels_o())

def k20_o() -> T.Below(M.one(), (M.gap() + del_o(18n) : U32)):
  {==}

def k21_o() -> T.Under((M.gap() + del_o(17n) : U32), M.one()):
  {==}


# Each entry is short, at least the one before and at most 18790450 more.
def falls_o(xs: +List<U32>, +low: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, rest}:
      Bool.not(T.tall32(x)) && (U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)))

def falls_ok_o() -> M.Yes(falls_o(dels_o(), 0)):
  {==}

def del_nt_o(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls_o(xs, low))) -> M.No(T.tall32(T.lim_at(d, low, xs))):
  match d:
    case 0n:
      tl
    case 1n+p:
      match xs:
        case Nil{}:
          tl
        case Con{+x, +rest}:
          del_nt_o(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 18790450 : U32)), falls_o(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)), ok))))

def del_up_o(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls_o(xs, low))) -> T.Below(T.lim_at(d, low, xs), T.lim_at(1n+d, low, xs)):
  match d:
    case 0n:
      match xs:
        case Nil{}:
          below_refl_o(low)
        case Con{+x, +rest}:
          M.left(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)), ok))
    case 1n+p:
      match xs:
        case Nil{}:
          below_refl_o(low)
        case Con{+x, +rest}:
          del_up_o(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 18790450 : U32)), falls_o(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)), ok))))

def del_step_o(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls_o(xs, low))) ->
    T.Below(T.lim_at(1n+d, low, xs), (T.lim_at(d, low, xs) + 18790450 : U32)):
  match d:
    case 0n:
      match xs:
        case Nil{}:
          self_add_o(low, 18790450, tl, k5_o())
        case Con{+x, +rest}:
          M.left(U32.is_le(x, (low + 18790450 : U32)), falls_o(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)), ok)))
    case 1n+p:
      match xs:
        case Nil{}:
          self_add_o(low, 18790450, tl, k5_o())
        case Con{+x, +rest}:
          del_step_o(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 18790450 : U32)), falls_o(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)), ok))))

def del_ge_o(d: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(falls_o(xs, low))) -> T.Below(low, T.lim_at(d, low, xs)):
  match d:
    case 0n:
      below_refl_o(low)
    case 1n+(+p):
      match xs:
        case Nil{}:
          below_refl_o(low)
        case Con{+x, +rest}:
          T.below_trans(low, x, T.lim_at(p, x, rest),
            M.left(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)), ok)),
            del_ge_o(p, x, rest, M.right(U32.is_le(x, (low + 18790450 : U32)), falls_o(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)), ok)))))

def del_mono_at_o(a: Nat, b: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(falls_o(xs, low)), h: Le_o(a, b)) ->
    T.Below(T.lim_at(a, low, xs), T.lim_at(b, low, xs)):
  match a b:
    case 0n q:
      del_ge_o(q, low, xs, ok)
    case 1n+p 0n:
      Empty.absurd(T.Below(T.lim_at(1n+p, low, xs), low), M.clash(h))
    case 1n+p 1n+q:
      match xs:
        case Nil{}:
          below_refl_o(low)
        case Con{+x, +rest}:
          del_mono_at_o(p, q, x, rest, M.right(U32.is_le(x, (low + 18790450 : U32)), falls_o(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 18790450 : U32)) && falls_o(rest, x)), ok))), h)

def del_tall_o(+d: Nat) -> M.No(T.tall32(del_o(d))):
  del_nt_o(d, 0, dels_o(), k4_o(), falls_ok_o())

def del_mono_o(+a: Nat, +b: Nat, h: Le_o(a, b)) -> T.Below(del_o(a), del_o(b)):
  del_mono_at_o(a, b, 0, dels_o(), falls_ok_o(), h)

def del_next_o(+d: Nat) -> T.Below(del_o(1n+d), (del_o(d) + 18790450 : U32)):
  del_step_o(d, 0, dels_o(), k4_o(), falls_ok_o())

# 12 visits cover the gap between two items and three roundings.
def far_o(xa: +List<U32>, xb: +List<U32>, +la: U32, +lb: U32) -> Bool:
  match xa xb:
    case Con{+x, ra} Con{+y, rb}:
      U32.is_le((la + 214748464 : U32), lb) && far_o(ra, rb, x, y)
    case _ _:
      U32.is_le((la + 214748464 : U32), lb)

def far_ok_o() -> M.Yes(far_o(dels_o(), dels12_o(), 0, 225485400)):
  {==}

def far_at_o(d: Nat, +la: U32, xa: +List<U32>, +lb: U32, xb: +List<U32>, +ok: M.Yes(far_o(xa, xb, la, lb)),
  +fa: Le_o(d, T.size_of(xa)), +fb: Le_o(d, T.size_of(xb))) -> T.Below((T.lim_at(d, la, xa) + 214748464 : U32), T.lim_at(d, lb, xb)):
  match d:
    case 0n:
      match xa xb:
        case Con{+x, +ra} Con{+y, +rb}:
          M.left(U32.is_le((la + 214748464 : U32), lb), far_o(ra, rb, x, y), ok)
        case Con{x, ra} Nil{}:
          ok
        case Nil{} rb:
          ok
    case 1n+p:
      match xa xb:
        case Con{+x, +ra} Con{+y, +rb}:
          far_at_o(p, x, ra, y, rb, M.right(U32.is_le((la + 214748464 : U32), lb), far_o(ra, rb, x, y), ok), fa, fb)
        case Con{x, ra} Nil{}:
          Empty.absurd(T.Below((T.lim_at(1n+p, la, Con{x, ra}) + 214748464 : U32), lb), M.clash(fb))
        case Nil{} rb:
          Empty.absurd(T.Below((la + 214748464 : U32), T.lim_at(1n+p, lb, rb)), M.clash(fa))

def del_far_o(+d: Nat, +fit: Le_o(d, 54n)) -> T.Below((del_o(d) + 214748464 : U32), del_o(12n+d)):
  far_at_o(d, 0, dels_o(), 225485400, dels12_o(), far_ok_o(), T.lin(T.Claim{T.V{0n}, T.K{66n}}, [T.Claim{T.V{0n}, T.K{54n}}], [d], (fit, Unit{}), {==}), fit)

# ---- A deadline: the item reaches the end within d visits if nothing stops it ----

def pos_o(d: Nat, p: U32) -> Data:
  T.Below(M.one(), (p + del_o(d) : U32))

def pos_new_o() -> pos_o(29n, 0):
  {==}

def pos_end_o(+p: U32, +tp: T.Below(p, M.one()), +h: pos_o(0n, p)) -> T.Below(M.one(), p):
  add_zero_o(M.one(), p, 0, T.small(p, M.one(), tp, k1_o()), k4_o(), k13_o(), h)

def pos_at_o(+p: U32, +tp: T.Below(p, M.one()), +h: T.Below(M.one(), p)) -> pos_o(0n, p):
  T.below_trans(M.one(), p, (p + 0 : U32), h, self_add_o(p, 0, T.small(p, M.one(), tp, k1_o()), k4_o()))

def pos_mono_o(+d: Nat, +e: Nat, +p: U32, +tp: T.Below(p, M.one()), +le: Le_o(d, e), +h: pos_o(d, p)) -> pos_o(e, p):
  T.below_trans(M.one(), (p + del_o(d) : U32), (p + del_o(e) : U32), h,
    add_le_o(p, del_o(d), p, del_o(e), T.small(p, M.one(), tp, k1_o()), del_tall_o(e), below_refl_o(p), del_mono_o(d, e, le)))

def in_belt_o(+x: U32, h: M.AtMost(x)) -> T.Below(x, M.one()):
  nlt_below_o(M.one(), x, h)

# The lead item moves: one visit less.
def lead_far_o(+p: U32, +d: Nat, +tp: T.Below(p, M.one()), +h: pos_o(1n+d, p)) -> pos_o(d, M.lead(p, speed_o(), M.one())):
  lead_gen_o(p, speed_o(), 18790450, del_o(1n+d), del_o(d), tp, k14_o(), k15_o(), k5_o(), del_tall_o(1n+d), del_tall_o(d), k16_o(), h, del_next_o(d))

def pk_o(c: Bool, x: Nat, y: Nat) -> Nat:
  match c:
    case True{}:
      x
    case False{}:
      y

def mx_o(+a: Nat, +b: Nat) -> Nat:
  pk_o(Nat.is_le(a, b), b, a)

def le_mx_l_o.if(c: Bool, +a: Nat, +b: Nat, e: {Nat.is_le(a, b) == c : Bool}) -> Le_o(a, pk_o(c, b, a)):
  match c:
    case True{}:
      e
    case False{}:
      A.le_refl(a)

def le_mx_l_o(+a: Nat, +b: Nat) -> Le_o(a, mx_o(a, b)):
  le_mx_l_o.if(Nat.is_le(a, b), a, b, {==})

def le_mx_r_o.if(c: Bool, +a: Nat, +b: Nat, e: {Nat.is_le(a, b) == c : Bool}) -> Le_o(b, pk_o(c, b, a)):
  match c:
    case True{}:
      A.le_refl(b)
    case False{}:
      A.lt_le(b, a, A.lt_of_le_false(a, b, e))

def le_mx_r_o(+a: Nat, +b: Nat) -> Le_o(b, mx_o(a, b)):
  le_mx_r_o.if(Nat.is_le(a, b), a, b, {==})

def mx_add_le_o.if(c: Bool, -a: Nat, -b: Nat, -k: Nat, -r: Nat, ha: Le_o(Nat.add(a, k), r), hb: Le_o(Nat.add(b, k), r)) -> Le_o(Nat.add(pk_o(c, b, a), k), r):
  match c:
    case True{}:
      hb
    case False{}:
      ha

def mx_add_le_o(+a: Nat, +b: Nat, -k: Nat, -r: Nat, ha: Le_o(Nat.add(a, k), r), hb: Le_o(Nat.add(b, k), r)) -> Le_o(Nat.add(mx_o(a, b), k), r):
  mx_add_le_o.if(Nat.is_le(a, b), a, b, k, r, ha, hb)

# The same for a deadline that was one more a visit ago.
def mxp_add_le_o(a: Nat, +b: Nat, -k: Nat, -r: Nat, ha: Le_o(Nat.add(a, k), 1n+r), hb: Le_o(Nat.add(b, k), r)) -> Le_o(Nat.add(mx_o(A.pred(a), b), k), r):
  match a:
    case 0n:
      %Equal.sym(Bool, Nat.is_le(0n, b), True{}, A.zero_le(b)) : Le_o(Nat.add(pk_o(_, b, 0n), k), r)
      hb
    case 1n+(+p):
      mx_add_le_o(p, b, k, r, ha, hb)

def free_of_o(dq: Nat, +m: Nat, h: Le_o(A.pred(dq), m)) -> T.Below(del_o(dq), (del_o(m) + 18790450 : U32)):
  match dq:
    case 0n:
      T.below_trans(del_o(0n), del_o(m), (del_o(m) + 18790450 : U32), del_mono_o(0n, m, A.zero_le(m)), self_add_o(del_o(m), 18790450, del_tall_o(m), k5_o()))
    case 1n+(+k):
      T.below_trans(del_o(1n+k), (del_o(k) + 18790450 : U32), (del_o(m) + 18790450 : U32), del_next_o(k),
        T.shift_le(del_o(k), del_o(m), 18790450, del_tall_o(m), k5_o(), del_mono_o(k, m, h)))

# A follower moves: one visit less, or twelve more than the item ahead.
def follow_far_o(+q: U32, +ahead: U32, +dq: Nat, +dp: Nat, +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()),
  +hq: pos_o(dq, q), +hp: pos_o(dp, ahead), +fit: Le_o(dp, 54n)) -> pos_o(mx_o(A.pred(dq), 12n+dp), M.follow(q, ahead, speed_o(), M.one())):
  +m = {mx_o(A.pred(dq), 12n+dp) : Nat}
  follow_gen_o(q, ahead, M.gap(), speed_o(), 18790450, 214748464, del_o(dq), del_o(dp), del_o(m), tq, ta, k14_o(), k15_o(), k5_o(), k17_o(), k18_o(),
    del_tall_o(dq), del_tall_o(dp), del_tall_o(m), k16_o(), k19_o(), hq, hp, free_of_o(dq, m, le_mx_l_o(A.pred(dq), 12n+dp)),
    T.below_trans((del_o(dp) + 214748464 : U32), del_o(12n+dp), del_o(m), del_far_o(dp, fit), del_mono_o(12n+dp, m, le_mx_r_o(A.pred(dq), 12n+dp))))

# An item behind an open entrance is within 18 visits of the end.
def opened_o(+p: U32, +tp: T.Below(p, M.one()), +h: T.Below(M.gap(), p)) -> pos_o(18n, p):
  T.below_trans(M.one(), (M.gap() + del_o(18n) : U32), (p + del_o(18n) : U32), k20_o(),
    T.shift_le(M.gap(), p, del_o(18n), T.small(p, M.one(), tp, k1_o()), del_tall_o(18n), h))

def shut_core_o(+o: U32, +g: U32, +lo: U32, +D: U32, +tlo: M.No(T.tall32(lo)), +tg: M.No(T.tall32(g)), +tD: M.No(T.tall32(D)), +c: M.No(U32.is_le(g, lo)),
  +h: T.Below(o, (lo + D : U32)), +k: T.Under((g + D : U32), o)) -> Empty:
  T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{3n}}, T.V{0n}}], [T.val(o), T.val(D), T.val(g), T.val((g + D : U32))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{4n}}, T.V{2n}}], [T.val(o), T.val(D), T.val(g), T.val((lo + D : U32)), T.val(lo)], (T.le_val(o, (lo + D : U32), h), (T.add_most(lo, D, tlo, tD), (T.nle_val(g, lo, c), Unit{}))), {==}) : Le_o(Nat.add(T.val(o), 1n), Nat.add(T.val(D), T.val(g)))}, (T.add_least(g, D, tg, tD), (T.lt_val((g + D : U32), o, k), Unit{}))), {==}))

def shut_o.if(c: Bool, +lo: U32, +d: Nat, +tlo: T.Below(lo, M.one()), +shut: M.No(U32.is_le(M.gap(), lo)), +h: pos_o(d, lo),
  +e: {Nat.is_le(18n, d) == c : Bool}) -> Le_o(18n, d):
  match c:
    case True{}:
      e
    case False{}:
      Empty.absurd(Le_o(18n, d), shut_core_o(M.one(), M.gap(), lo, del_o(17n), T.small(lo, M.one(), tlo, k1_o()), k17_o(), del_tall_o(17n), shut,
        pos_mono_o(d, 17n, lo, tlo, A.succ_le_of_lt(d, 18n, A.lt_of_le_false(18n, d, e)), h), k21_o()))

# An item behind a shut entrance is at least 18 visits from the end.
def shut_o(+lo: U32, +d: Nat, +tlo: T.Below(lo, M.one()), +shut: M.No(U32.is_le(M.gap(), lo)), +h: pos_o(d, lo)) -> Le_o(18n, d):
  shut_o.if(Nat.is_le(18n, d), lo, d, tlo, shut, h, {==})

def low_l_o.if(c: Bool, +a: U32, +b: U32, e: {U32.is_lt(b, a) == c : Bool}) -> T.Below(M.pick(c, b, a), a):
  match c:
    case True{}:
      T.lt_le(b, a, e)
    case False{}:
      below_refl_o(a)

def low_l_o(+a: U32, +b: U32) -> T.Below(M.lower(a, b), a):
  low_l_o.if(U32.is_lt(b, a), a, b, {==})

def low_r_o.if(c: Bool, +a: U32, +b: U32, e: {U32.is_lt(b, a) == c : Bool}) -> T.Below(M.pick(c, b, a), b):
  match c:
    case True{}:
      below_refl_o(b)
    case False{}:
      nlt_below_o(b, a, e)

def low_r_o(+a: U32, +b: U32) -> T.Below(M.lower(a, b), b):
  low_r_o.if(U32.is_lt(b, a), a, b, {==})

def pos_low_o(+d: Nat, +a: U32, +b: U32, ha: pos_o(d, a), hb: pos_o(d, b)) -> pos_o(d, M.lower(a, b)):
  pos_pick_o(U32.is_lt(b, a), M.one(), b, a, del_o(d), hb, ha)



# ---- Rounding keeps an item past any multiple of 64 it has passed ----

def near_keep(+s: U32, +half: U32, +k: Nat, +c: U32, +even: Bool, +ts: M.No(T.tall32(s)), +th: M.No(T.tall32(half)),
  +tp: M.No(T.tall32((half - 1 : U32))), +e2: {U32.not(((half + half : U32) - 1 : U32)) == U32{T.high(32n, k)} : U32},
  +e3: {(c .&. U32{T.high(32n, k)} : U32) == c : U32}, +h: T.Below(c, s)) ->
    T.Below(c, ((s + M.tie(half, even) : U32) .&. U32.not(((half + half : U32) - 1 : U32)) : U32)):
  +t = {M.tie(half, even) : U32}
  %Equal.sym(U32, U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)}, e2) : T.Below(c, ((s + t : U32) .&. _ : U32))
  +a = {T.mask_mono_val(k, c, (s + t : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}], [T.val(c), T.val((s + t : U32)), T.val(s), T.val(t)], (T.le_val(c, s, h), (T.add_least(s, t, ts, T.tie_short(even, half, tp, th)), Unit{})), {==})) :
    T.Le(T.val((c .&. U32{T.high(32n, k)} : U32)), T.val(((s + t : U32) .&. U32{T.high(32n, k)} : U32)))}
  T.val_le(c, ((s + t : U32) .&. U32{T.high(32n, k)} : U32),
    (%e3 : T.Le(T.val(_), T.val(((s + t : U32) .&. U32{T.high(32n, k)} : U32)))
      a))

def wide() -> U32:
  236000000

def wide_over() -> U32:
  50000000

def wt0() -> M.No(T.tall32(1)):
  {==}

def wp0() -> M.No(T.tall32((1 - 1 : U32))):
  {==}

def wm0() -> {U32.not(((1 + 1 : U32) - 1 : U32)) == U32{T.high(32n, 1n)} : U32}:
  {==}

def wc0() -> {(236000000 .&. U32{T.high(32n, 1n)} : U32) == 236000000 : U32}:
  {==}

def wn0(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.nearest(s, 1)):
  near_keep(s, 1, 1n, 236000000, U32.is_zero((s .&. (1 + 1 : U32) : U32)), ts, wt0(), wp0(), wm0(), wc0(), h)

def wt1() -> M.No(T.tall32(2)):
  {==}

def wp1() -> M.No(T.tall32((2 - 1 : U32))):
  {==}

def wm1() -> {U32.not(((2 + 2 : U32) - 1 : U32)) == U32{T.high(32n, 2n)} : U32}:
  {==}

def wc1() -> {(236000000 .&. U32{T.high(32n, 2n)} : U32) == 236000000 : U32}:
  {==}

def wn1(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.nearest(s, 2)):
  near_keep(s, 2, 2n, 236000000, U32.is_zero((s .&. (2 + 2 : U32) : U32)), ts, wt1(), wp1(), wm1(), wc1(), h)

def wt2() -> M.No(T.tall32(4)):
  {==}

def wp2() -> M.No(T.tall32((4 - 1 : U32))):
  {==}

def wm2() -> {U32.not(((4 + 4 : U32) - 1 : U32)) == U32{T.high(32n, 3n)} : U32}:
  {==}

def wc2() -> {(236000000 .&. U32{T.high(32n, 3n)} : U32) == 236000000 : U32}:
  {==}

def wn2(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.nearest(s, 4)):
  near_keep(s, 4, 3n, 236000000, U32.is_zero((s .&. (4 + 4 : U32) : U32)), ts, wt2(), wp2(), wm2(), wc2(), h)

def wt3() -> M.No(T.tall32(8)):
  {==}

def wp3() -> M.No(T.tall32((8 - 1 : U32))):
  {==}

def wm3() -> {U32.not(((8 + 8 : U32) - 1 : U32)) == U32{T.high(32n, 4n)} : U32}:
  {==}

def wc3() -> {(236000000 .&. U32{T.high(32n, 4n)} : U32) == 236000000 : U32}:
  {==}

def wn3(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.nearest(s, 8)):
  near_keep(s, 8, 4n, 236000000, U32.is_zero((s .&. (8 + 8 : U32) : U32)), ts, wt3(), wp3(), wm3(), wc3(), h)

def wt4() -> M.No(T.tall32(16)):
  {==}

def wp4() -> M.No(T.tall32((16 - 1 : U32))):
  {==}

def wm4() -> {U32.not(((16 + 16 : U32) - 1 : U32)) == U32{T.high(32n, 5n)} : U32}:
  {==}

def wc4() -> {(236000000 .&. U32{T.high(32n, 5n)} : U32) == 236000000 : U32}:
  {==}

def wn4(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.nearest(s, 16)):
  near_keep(s, 16, 5n, 236000000, U32.is_zero((s .&. (16 + 16 : U32) : U32)), ts, wt4(), wp4(), wm4(), wc4(), h)

def wt5() -> M.No(T.tall32(32)):
  {==}

def wp5() -> M.No(T.tall32((32 - 1 : U32))):
  {==}

def wm5() -> {U32.not(((32 + 32 : U32) - 1 : U32)) == U32{T.high(32n, 6n)} : U32}:
  {==}

def wc5() -> {(236000000 .&. U32{T.high(32n, 6n)} : U32) == 236000000 : U32}:
  {==}

def wn5(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.nearest(s, 32)):
  near_keep(s, 32, 6n, 236000000, U32.is_zero((s .&. (32 + 32 : U32) : U32)), ts, wt5(), wp5(), wm5(), wc5(), h)

def wt6() -> M.No(T.tall32(64)):
  {==}

def wp6() -> M.No(T.tall32((64 - 1 : U32))):
  {==}

def wm6() -> {U32.not(((64 + 64 : U32) - 1 : U32)) == U32{T.high(32n, 7n)} : U32}:
  {==}

def wc6() -> {(236000000 .&. U32{T.high(32n, 7n)} : U32) == 236000000 : U32}:
  {==}

def wn6(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.nearest(s, 64)):
  near_keep(s, 64, 7n, 236000000, U32.is_zero((s .&. (64 + 64 : U32) : U32)), ts, wt6(), wp6(), wm6(), wc6(), h)

def wt7() -> M.No(T.tall32(128)):
  {==}

def wp7() -> M.No(T.tall32((128 - 1 : U32))):
  {==}

def wm7() -> {U32.not(((128 + 128 : U32) - 1 : U32)) == U32{T.high(32n, 8n)} : U32}:
  {==}

def wc7() -> {(236000000 .&. U32{T.high(32n, 8n)} : U32) == 236000000 : U32}:
  {==}

def wn7(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.nearest(s, 128)):
  near_keep(s, 128, 8n, 236000000, U32.is_zero((s .&. (128 + 128 : U32) : U32)), ts, wt7(), wp7(), wm7(), wc7(), h)

def wg7(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.rounded.go(0n, s, 128, b)):
  wn7(s, ts, h)

def wg6(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.rounded.go(1n, s, 64, b)):
  match b:
    case True{}:
      wn6(s, ts, h)
    case False{}:
      wg7(U32.is_lt(s, (64 * 67108864 : U32)), s, ts, h)

def wg5(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.rounded.go(2n, s, 32, b)):
  match b:
    case True{}:
      wn5(s, ts, h)
    case False{}:
      wg6(U32.is_lt(s, (32 * 67108864 : U32)), s, ts, h)

def wg4(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.rounded.go(3n, s, 16, b)):
  match b:
    case True{}:
      wn4(s, ts, h)
    case False{}:
      wg5(U32.is_lt(s, (16 * 67108864 : U32)), s, ts, h)

def wg3(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.rounded.go(4n, s, 8, b)):
  match b:
    case True{}:
      wn3(s, ts, h)
    case False{}:
      wg4(U32.is_lt(s, (8 * 67108864 : U32)), s, ts, h)

def wg2(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.rounded.go(5n, s, 4, b)):
  match b:
    case True{}:
      wn2(s, ts, h)
    case False{}:
      wg3(U32.is_lt(s, (4 * 67108864 : U32)), s, ts, h)

def wg1(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.rounded.go(6n, s, 2, b)):
  match b:
    case True{}:
      wn1(s, ts, h)
    case False{}:
      wg2(U32.is_lt(s, (2 * 67108864 : U32)), s, ts, h)

def wg0(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.rounded.go(7n, s, 1, b)):
  match b:
    case True{}:
      wn0(s, ts, h)
    case False{}:
      wg1(U32.is_lt(s, (1 * 67108864 : U32)), s, ts, h)

def wide_if(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(wide(), s)) -> T.Below(wide(), M.rounded.if(s, b)):
  match b:
    case True{}:
      h
    case False{}:
      wg0(U32.is_lt(s, 33554432), s, ts, h)

def wide_round(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(wide(), s)) -> T.Below(wide(), M.rounded(s)):
  wide_if(U32.is_lt(s, 16777216), s, ts, h)



# ---- An item well behind an open entrance, and the one ahead of it ----

# p is ahead of q on a supply belt. If q has passed a gap, p is past wide().
def Sp(p: U32, q: U32) -> Data:
  Either<&2, &2, T.Below(wide(), p), T.Below(q, wide_over())>

def pick_keep(b: Bool, +o: U32, x: U32, y: U32, hx: T.Below(o, x), hy: T.Below(o, y)) -> T.Below(o, M.pick(b, x, y)):
  match b:
    case True{}:
      hx
    case False{}:
      hy

def half_nt() -> M.No(T.tall32(1073741824)):
  {==}

def one_nt() -> M.No(T.tall32(M.one())):
  {==}

def wide_one() -> T.Below(wide(), M.one()):
  {==}

def zero_val() -> T.Le(T.val(0), 0n):
  {==}

def fast_top() -> T.Under(fast(), 536870912):
  {==}

def half_v() -> M.No(T.tall32(536870912)):
  {==}

def sum_short(+q: U32, +x: U32, +v: U32, +tq: T.Below(q, M.one()), +xv: T.Below(x, v), +yv: T.Under(v, 536870912)) -> T.Under((q + x : U32), 1073741824):
  T.push_top(q, x, tq, T.lt_of(x, v, 536870912, xv, yv))

def wide_sum(+q: U32, +x: U32, +v: U32, +tq: T.Below(q, M.one()), +xv: T.Below(x, v), +yv: T.Under(v, 536870912), +h: T.Below(wide(), q)) ->
    T.Below(wide(), M.within(M.lower(M.rounded((q + x : U32)), M.one()))):
  +ts = {T.small(q, M.one(), tq, one_nt()) : M.No(T.tall32(q))}
  +tx = {T.small(x, 536870912, T.lt_le(x, 536870912, T.lt_of(x, v, 536870912, xv, yv)), half_v()) : M.No(T.tall32(x))}
  +top = {sum_short(q, x, v, tq, xv, yv) : T.Under((q + x : U32), 1073741824)}
  +up = {T.below_trans(wide(), q, (q + x : U32), h, T.val_le(q, (q + x : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [T.val(q), T.val((q + x : U32)), T.val(x)], (T.add_least(q, x, ts, tx), Unit{}), {==}))) : T.Below(wide(), (q + x : U32))}
  +r = {wide_round((q + x : U32), T.small((q + x : U32), 1073741824, T.lt_le((q + x : U32), 1073741824, top), half_nt()), up) : T.Below(wide(), M.rounded((q + x : U32)))}
  +l = {pick_keep(U32.is_lt(M.one(), M.rounded((q + x : U32))), wide(), M.one(), M.rounded((q + x : U32)), wide_one(), r) :
    T.Below(wide(), M.lower(M.rounded((q + x : U32)), M.one()))}
  pick_keep(U32.is_lt(M.one(), M.lower(M.rounded((q + x : U32)), M.one())), wide(), M.one(), M.lower(M.rounded((q + x : U32)), M.one()), wide_one(), l)

def wide_lead(+q: U32, +tq: T.Below(q, M.one()), +h: T.Below(wide(), q)) -> T.Below(wide(), M.lead(q, fast(), M.one())):
  wide_sum(q, fast(), fast(), tq, below_refl_f(fast()), fast_top(), h)

def wide_follow(+q: U32, +p: U32, +tq: T.Below(q, M.one()), +h: T.Below(wide(), q)) -> T.Below(wide(), M.follow(q, p, fast(), M.one())):
  wide_sum(q, M.lower(M.above(M.above(p, M.gap()), q), fast()), fast(), tq, low_r_f(M.above(M.above(p, M.gap()), q), fast()), fast_top(), h)

# What is left of wide() behind a gap.
def rest_z() -> U32:
  21251632

def z_nt() -> M.No(T.tall32(rest_z())):
  {==}

def gap_nt() -> M.No(T.tall32(M.gap())):
  {==}

def over_nt() -> M.No(T.tall32(wide_over())):
  {==}

def z_gap() -> T.Below(wide(), (rest_z() + M.gap() : U32)):
  {==}

def z_cap() -> M.Yes(T.capped(rest_z(), rest_z())):
  {==}

def z_top() -> T.Under(rest_z(), 1073741824):
  {==}

def z_two() -> M.Yes(T.capped((rest_z() + rest_z() : U32), wide_over())):
  {==}

def z_both() -> T.Under((rest_z() + rest_z() : U32), 1073741824):
  {==}

def over_cap() -> M.Yes(T.capped(wide_over(), wide_over())):
  {==}

def over_top() -> T.Under(wide_over(), 1073741824):
  {==}

def z_low() -> T.Below(0, rest_z()):
  {==}

def zero_nt() -> M.No(T.tall32(0)):
  {==}

def ahead_if(b: Bool, +p: U32, +g: U32, +w: U32, +z: U32, +tz: M.No(T.tall32(z)), +tg: M.No(T.tall32(g)), +zg: T.Below(w, (z + g : U32)), +cap: M.Yes(T.capped(z, z)), +top: T.Under(z, 1073741824), +zl: T.Below(0, z), +e: {U32.is_lt(g, p) == b : Bool}, +h: T.Below(p, w)) -> T.Below(M.pick(b, M.rounded((p - g : U32)), 0), z):
  match b:
    case True{}:
      +hg = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [T.val(g), T.val(p)], (T.lt_val(g, p, e), Unit{}), {==}) : T.Le(T.val(g), T.val(p))}
      +in = {T.val_le((p - g : U32), z, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [T.val((p - g : U32)), T.val(z), T.val(g), T.val((z + g : U32))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.V{2n}}], [T.val((p - g : U32)), T.val(g), T.val((z + g : U32)), T.val(p), T.val(w)], (T.sub_val(p, g, hg), (T.le_val(p, w, h), (T.le_val(w, (z + g : U32), zg), Unit{}))), {==}) : T.Le(Nat.add(T.val((p - g : U32)), T.val(g)), T.val((z + g : U32)))}, (T.add_most(z, g, tz, tg), Unit{})), {==})) : T.Below((p - g : U32), z)}
      T.rounded_under((p - g : U32), z, z, in, T.lt_of((p - g : U32), z, 1073741824, in, top), cap)
    case False{}:
      zl

# a - q for an a that is at most z.
def behind_if(b: Bool, +a: U32, +q: U32, +v: U32, +z: U32, +o: U32, +n: U32, +tz: M.No(T.tall32(z)), +to: M.No(T.tall32(o)), +tn: M.No(T.tall32(n)), +zn: T.Le(T.val(n), 0n),
  +cap: M.Yes(T.capped(z, z)), +top: T.Under(z, 1073741824), +two: M.Yes(T.capped((z + z : U32), o)), +both: T.Under((z + z : U32), 1073741824),
  +ocap: M.Yes(T.capped(o, o)), +otop: T.Under(o, 1073741824), +e: {U32.is_lt(q, a) == b : Bool}, +ha: T.Below(a, z), +hq: T.Below(q, o)) ->
    T.Below(M.rounded((q + M.lower(M.pick(b, M.rounded((a - q : U32)), n), v) : U32)), o):
  match b:
    case True{}:
      +hg = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [T.val(q), T.val(a)], (T.lt_val(q, a, e), Unit{}), {==}) : T.Le(T.val(q), T.val(a))}
      +qz = {T.below_trans(q, a, z, T.val_le(q, a, hg), ha) : T.Below(q, z)}
      +in = {T.below_trans((a - q : U32), a, z, T.val_le((a - q : U32), a, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [T.val((a - q : U32)), T.val(a), T.val(q)], (T.sub_val(a, q, hg), Unit{}), {==})), ha) : T.Below((a - q : U32), z)}
      +x = {M.lower(M.rounded((a - q : U32)), v) : U32}
      +xz = {T.below_trans(x, M.rounded((a - q : U32)), z, low_l_f(M.rounded((a - q : U32)), v),
          T.rounded_under((a - q : U32), z, z, in, T.lt_of((a - q : U32), z, 1073741824, in, top), cap)) : T.Below(x, z)}
      +s = {add_le_f(q, x, z, z, tz, tz, qz, xz) : T.Below((q + x : U32), (z + z : U32))}
      T.rounded_under((q + x : U32), (z + z : U32), o, s, T.lt_of((q + x : U32), (z + z : U32), 1073741824, s, both), two)
    case False{}:
      +x = {M.lower(n, v) : U32}
      +s = {T.val_le((q + x : U32), o, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [T.val((q + x : U32)), T.val(o), T.val(q)], ({T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.K{0n}}], [T.val((q + x : U32)), T.val(q), T.val(x), T.val(n)], (T.add_most(q, x, T.small(q, o, hq, to), T.small(x, n, low_l_f(n, v), tn)), (T.le_val(x, n, low_l_f(n, v)), (zn, Unit{}))), {==}) : T.Le(T.val((q + x : U32)), T.val(q))}, (T.le_val(q, o, hq), Unit{})), {==})) : T.Below((q + x : U32), o)}
      T.rounded_under((q + x : U32), o, o, s, T.lt_of((q + x : U32), o, 1073741824, s, otop), ocap)

def below_no(+w: U32, +p: U32, +hp: M.No(U32.is_le(w, p))) -> T.Le(T.val(p), T.val(w)):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [T.val(p), T.val(w)], (T.nle_val(w, p, hp), Unit{}), {==})

def low_follow(+q: U32, +p: U32, +hp: M.No(U32.is_le(wide(), p)), +hq: T.Below(q, wide_over())) -> T.Below(M.follow(q, p, fast(), M.one()), wide_over()):
  +a = {M.above(p, M.gap()) : U32}
  +pw = {T.val_le(p, wide(), below_no(wide(), p, hp)) : T.Below(p, wide())}
  +ha = {ahead_if(U32.is_lt(M.gap(), p), p, M.gap(), wide(), rest_z(), z_nt(), gap_nt(), z_gap(), z_cap(), z_top(), z_low(), {==}, pw) : T.Below(a, rest_z())}
  +r = {M.rounded((q + M.lower(M.above(a, q), fast()) : U32)) : U32}
  +hr = {behind_if(U32.is_lt(q, a), a, q, fast(), rest_z(), wide_over(), 0, z_nt(), over_nt(), zero_nt(), zero_val(), z_cap(), z_top(), z_two(), z_both(), over_cap(), over_top(), {==}, ha, hq) : T.Below(r, wide_over())}
  T.below_trans(M.within(M.lower(r, M.one())), M.lower(r, M.one()), wide_over(), low_l_f(M.lower(r, M.one()), M.one()),
    T.below_trans(M.lower(r, M.one()), r, wide_over(), low_l_f(r, M.one()), hr))

# Only the item ahead moves.
def sp_up(-p: U32, -p1: U32, -q: U32, s: Sp(p, q), keep: T.Below(wide(), p) -> T.Below(wide(), p1)) -> Sp(p1, q):
  match s:
    case Inl{h}:
      Inl{keep(h)}
    case Inr{h}:
      Inr{h}

def sp_on.if(b: Bool, +p: U32, +p1: U32, +q: U32, +e: {U32.is_le(wide(), p1) == b : Bool}, s: Sp(p, q), keep: T.Below(wide(), p) -> T.Below(wide(), p1)) ->
    Sp(p1, M.follow(q, p1, fast(), M.one())):
  match b:
    case True{}:
      Inl{e}
    case False{}:
      match s:
        case Inl{h}:
          Empty.absurd(Sp(p1, M.follow(q, p1, fast(), M.one())), M.clash(Equal.trans(Bool, False{}, U32.is_le(wide(), p1), True{}, Equal.sym(Bool, U32.is_le(wide(), p1), False{}, e), keep(h))))
        case Inr{+h}:
          Inr{low_follow(q, p1, e, h)}

def sp_on(+p: U32, +p1: U32, +q: U32, s: Sp(p, q), keep: T.Below(wide(), p) -> T.Below(wide(), p1)) -> Sp(p1, M.follow(q, p1, fast(), M.one())):
  sp_on.if(U32.is_le(wide(), p1), p, p1, q, {==}, s, keep)



# ---- The visit of a belt ----

def size(b: Pos) -> Nat:
  match b:
    case P0{}:
      0n
    case P1{p}:
      1n
    case P2{p, q}:
      2n
    case P3{p, q, r}:
      3n

def Same(+a: Nat, +b: Nat) -> Data:
  M.Both(T.Le(a, b), T.Le(b, a))

def same_l(+a: Nat, +b: Nat, h: Same(a, b)) -> T.Le(a, b):
  (x, y) = h
  x

def same_r(+a: Nat, +b: Nat, h: Same(a, b)) -> T.Le(b, a):
  (x, y) = h
  y

# d: an item on the belt has at most d visits to the end.
def At_f(d: Nat, +p: U32) -> Data:
  M.Both(T.Below(p, M.one()), pos_f(d, p))

def at_in_f(-d: Nat, +p: U32, h: At_f(d, p)) -> T.Below(p, M.one()):
  (a, b) = h
  a

def at_pos_f(-d: Nat, +p: U32, h: At_f(d, p)) -> pos_f(d, p):
  (a, b) = h
  b

def at_up_f(+d: Nat, +e: Nat, +p: U32, +le: T.Le(d, e), +h: At_f(d, p)) -> At_f(e, p):
  (at_in_f(d, p, h), pos_mono_f(d, e, p, at_in_f(d, p, h), le, at_pos_f(d, p, h)))

def zero_low_f(+p: U32) -> T.Below(0, p):
  T.val_le(0, p, A.le_trans(T.val(0), 0n, T.val(p), k13_f(), A.zero_le(T.val(p))))

# From anywhere on the belt it is 13 at most.
def at_any_f(+d: Nat, +p: U32, +tp: T.Below(p, M.one()), +le: T.Le(13n, d)) -> At_f(d, p):
  (tp, pos_mono_f(13n, d, p, tp, le, T.below_trans(M.one(), (0 + del_f(13n) : U32), (p + del_f(13n) : U32), pos_new_f(),
    T.shift_le(0, p, del_f(13n), T.small(p, M.one(), tp, k1_f()), del_tall_f(13n), zero_low_f(p)))))

def at_new_f(+d: Nat, +le: T.Le(13n, d)) -> At_f(d, 0):
  at_any_f(d, 0, k10_f(), le)

def at_lead_f(+p: U32, +d: Nat, +h: At_f(1n+d, p)) -> At_f(d, M.lead(p, fast(), M.one())):
  (in_belt_f(M.lead(p, fast(), M.one()), M.lead_ok(p, fast(), M.one())), lead_far_f(p, d, at_in_f(1n+d, p, h), at_pos_f(1n+d, p, h)))

def at_lead0_f(+p: U32, +h: At_f(0n, p)) -> At_f(0n, M.lead(p, fast(), M.one())):
  at_lead_f(p, 0n, at_up_f(0n, 1n, p, {==}, h))

def same_pk_f(c: Bool, +a: Nat) -> T.Le(pk_f(c, a, a), a):
  match c:
    case True{}:
      A.le_refl(a)
    case False{}:
      A.le_refl(a)

def at_follow_f.if(b: Bool, +q: U32, +p: U32, +d: Nat, +e: {Nat.is_le(d, 25n) == b : Bool}, +hq: At_f(6n+d, q), +hp: At_f(d, p)) ->
    At_f(5n+d, M.follow(q, p, fast(), M.one())):
  match b:
    case True{}:
      +to = {in_belt_f(M.follow(q, p, fast(), M.one()), M.follow_ok(q, p, fast(), M.one())) : T.Below(M.follow(q, p, fast(), M.one()), M.one())}
      (to, pos_mono_f(mx_f(5n+d, 5n+d), 5n+d, M.follow(q, p, fast(), M.one()), to, same_pk_f(Nat.is_le(5n+d, 5n+d), 5n+d),
        follow_far_f(q, p, 6n+d, d, at_in_f(6n+d, q, hq), at_in_f(d, p, hp), at_pos_f(6n+d, q, hq), at_pos_f(d, p, hp), e)))
    case False{}:
      at_any_f(5n+d, M.follow(q, p, fast(), M.one()), in_belt_f(M.follow(q, p, fast(), M.one()), M.follow_ok(q, p, fast(), M.one())),
        T.lin(T.Claim{T.K{13n}, T.Plus{T.K{5n}, T.V{0n}}}, [T.Claim{T.K{26n}, T.V{0n}}], [d], (A.succ_le_of_lt(25n, d, A.lt_of_le_false(d, 25n, e)), Unit{}), {==}))

# The follower of an item that is d from the end after its own move.
def at_follow_f(+q: U32, +p: U32, +d: Nat, +hq: At_f(6n+d, q), +hp: At_f(d, p)) -> At_f(5n+d, M.follow(q, p, fast(), M.one())):
  at_follow_f.if(Nat.is_le(d, 25n), q, p, d, {==}, hq, hp)

def at_low_f(+d: Nat, +a: U32, +b: U32, +ha: At_f(d, a), +hb: At_f(d, b)) -> At_f(d, M.lower(a, b)):
  (T.below_trans(M.lower(a, b), a, M.one(), low_l_f(a, b), at_in_f(d, a, ha)), pos_low_f(d, a, b, at_pos_f(d, a, ha), at_pos_f(d, b, hb)))

# e: the front item's distance. Each item further back is 5 more.
def Items_f(+e: Nat, b: Pos) -> Data:
  match b:
    case P0{}:
      Unit
    case P1{+p}:
      At_f(e, p)
    case P2{+p, +q}:
      M.Both(At_f(e, p), At_f(5n+e, q))
    case P3{+p, +q, +r}:
      M.Both(At_f(e, p), M.Both(At_f(5n+e, q), At_f(10n+e, r)))

# The distance of the last item: when it is at the end the belt is empty.
def len_f(+e: Nat, b: Pos) -> Nat:
  match b:
    case P0{}:
      0n
    case P1{p}:
      e
    case P2{p, q}:
      5n+e
    case P3{p, q, r}:
      10n+e

def not_end_f(+p: U32, +h: At_f(0n, p), +e: M.No(U32.is_le(M.one(), p))) -> Empty:
  M.clash(Equal.trans(Bool, False{}, U32.is_le(M.one(), p), True{}, Equal.sym(Bool, U32.is_le(M.one(), p), False{}, e),
    pos_end_f(p, at_in_f(0n, p, h), at_pos_f(0n, p, h))))

# d: an item on the belt has at most d visits to the end.
def At_o(d: Nat, +p: U32) -> Data:
  M.Both(T.Below(p, M.one()), pos_o(d, p))

def at_in_o(-d: Nat, +p: U32, h: At_o(d, p)) -> T.Below(p, M.one()):
  (a, b) = h
  a

def at_pos_o(-d: Nat, +p: U32, h: At_o(d, p)) -> pos_o(d, p):
  (a, b) = h
  b

def at_up_o(+d: Nat, +e: Nat, +p: U32, +le: T.Le(d, e), +h: At_o(d, p)) -> At_o(e, p):
  (at_in_o(d, p, h), pos_mono_o(d, e, p, at_in_o(d, p, h), le, at_pos_o(d, p, h)))

def zero_low_o(+p: U32) -> T.Below(0, p):
  T.val_le(0, p, A.le_trans(T.val(0), 0n, T.val(p), k13_o(), A.zero_le(T.val(p))))

# From anywhere on the belt it is 29 at most.
def at_any_o(+d: Nat, +p: U32, +tp: T.Below(p, M.one()), +le: T.Le(29n, d)) -> At_o(d, p):
  (tp, pos_mono_o(29n, d, p, tp, le, T.below_trans(M.one(), (0 + del_o(29n) : U32), (p + del_o(29n) : U32), pos_new_o(),
    T.shift_le(0, p, del_o(29n), T.small(p, M.one(), tp, k1_o()), del_tall_o(29n), zero_low_o(p)))))

def at_new_o(+d: Nat, +le: T.Le(29n, d)) -> At_o(d, 0):
  at_any_o(d, 0, k10_o(), le)

def at_lead_o(+p: U32, +d: Nat, +h: At_o(1n+d, p)) -> At_o(d, M.lead(p, slow(), M.one())):
  (in_belt_o(M.lead(p, slow(), M.one()), M.lead_ok(p, slow(), M.one())), lead_far_o(p, d, at_in_o(1n+d, p, h), at_pos_o(1n+d, p, h)))

def at_lead0_o(+p: U32, +h: At_o(0n, p)) -> At_o(0n, M.lead(p, slow(), M.one())):
  at_lead_o(p, 0n, at_up_o(0n, 1n, p, {==}, h))

def same_pk_o(c: Bool, +a: Nat) -> T.Le(pk_o(c, a, a), a):
  match c:
    case True{}:
      A.le_refl(a)
    case False{}:
      A.le_refl(a)

def at_follow_o.if(b: Bool, +q: U32, +p: U32, +d: Nat, +e: {Nat.is_le(d, 54n) == b : Bool}, +hq: At_o(13n+d, q), +hp: At_o(d, p)) ->
    At_o(12n+d, M.follow(q, p, slow(), M.one())):
  match b:
    case True{}:
      +to = {in_belt_o(M.follow(q, p, slow(), M.one()), M.follow_ok(q, p, slow(), M.one())) : T.Below(M.follow(q, p, slow(), M.one()), M.one())}
      (to, pos_mono_o(mx_o(12n+d, 12n+d), 12n+d, M.follow(q, p, slow(), M.one()), to, same_pk_o(Nat.is_le(12n+d, 12n+d), 12n+d),
        follow_far_o(q, p, 13n+d, d, at_in_o(13n+d, q, hq), at_in_o(d, p, hp), at_pos_o(13n+d, q, hq), at_pos_o(d, p, hp), e)))
    case False{}:
      at_any_o(12n+d, M.follow(q, p, slow(), M.one()), in_belt_o(M.follow(q, p, slow(), M.one()), M.follow_ok(q, p, slow(), M.one())),
        T.lin(T.Claim{T.K{29n}, T.Plus{T.K{12n}, T.V{0n}}}, [T.Claim{T.K{55n}, T.V{0n}}], [d], (A.succ_le_of_lt(54n, d, A.lt_of_le_false(d, 54n, e)), Unit{}), {==}))

# The follower of an item that is d from the end after its own move.
def at_follow_o(+q: U32, +p: U32, +d: Nat, +hq: At_o(13n+d, q), +hp: At_o(d, p)) -> At_o(12n+d, M.follow(q, p, slow(), M.one())):
  at_follow_o.if(Nat.is_le(d, 54n), q, p, d, {==}, hq, hp)

def at_low_o(+d: Nat, +a: U32, +b: U32, +ha: At_o(d, a), +hb: At_o(d, b)) -> At_o(d, M.lower(a, b)):
  (T.below_trans(M.lower(a, b), a, M.one(), low_l_o(a, b), at_in_o(d, a, ha)), pos_low_o(d, a, b, at_pos_o(d, a, ha), at_pos_o(d, b, hb)))

# e: the front item's distance. Each item further back is 12 more.
def Items_o(+e: Nat, b: Pos) -> Data:
  match b:
    case P0{}:
      Unit
    case P1{+p}:
      At_o(e, p)
    case P2{+p, +q}:
      M.Both(At_o(e, p), At_o(12n+e, q))
    case P3{+p, +q, +r}:
      M.Both(At_o(e, p), M.Both(At_o(12n+e, q), At_o(24n+e, r)))

# The distance of the last item: when it is at the end the belt is empty.
def len_o(+e: Nat, b: Pos) -> Nat:
  match b:
    case P0{}:
      0n
    case P1{p}:
      e
    case P2{p, q}:
      12n+e
    case P3{p, q, r}:
      24n+e

def not_end_o(+p: U32, +h: At_o(0n, p), +e: M.No(U32.is_le(M.one(), p))) -> Empty:
  M.clash(Equal.trans(Bool, False{}, U32.is_le(M.one(), p), True{}, Equal.sym(Bool, U32.is_le(M.one(), p), False{}, e),
    pos_end_o(p, at_in_o(0n, p, h), at_pos_o(0n, p, h))))

# ---- A supply belt ----

def stock(k: Sk) -> Nat:
  match k:
    case Sk{x, y, f}:
      Nat.add(x, y)

def Fits(k: Sk) -> Data:
  match k:
    case Sk{+x, +y, f}:
      M.Both(T.Le(x, 10n), T.Le(y, 10n))

def Full(k: Sk) -> Data:
  match k:
    case Sk{+x, +y, f}:
      M.Both(T.Le(10n, x), T.Le(10n, y))

def Took(+k: Sk, m: Maybe<&2, Sk>) -> Data:
  match m:
    case None{}:
      Full(k)
    case Some{+j}:
      M.Both(Fits(j), Same(stock(j), 1n+stock(k)))

def took.at(b: Bool, c: Bool, +x: Nat, +y: Nat, f: Bool, +e: {Nat.is_lt(x, 10n) == b : Bool}, +g: {Nat.is_lt(y, 10n) == c : Bool}, +hx: T.Le(x, 10n), +hy: T.Le(y, 10n)) ->
    Took(Sk{x, y, f}, takes(b, c, Sk{x, y, f})):
  match b c f:
    case True{} True{} False{}:
      ((A.succ_le_of_lt(x, 10n, e), hy), (A.le_refl(1n+Nat.add(x, y)), A.le_refl(1n+Nat.add(x, y))))
    case True{} True{} True{}:
      ((hx, A.succ_le_of_lt(y, 10n, g)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}}, [], [x, y], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [x, y], Unit{}, {==})))
    case True{} False{} f:
      ((A.succ_le_of_lt(x, 10n, e), hy), (A.le_refl(1n+Nat.add(x, y)), A.le_refl(1n+Nat.add(x, y))))
    case False{} True{} f:
      ((hx, A.succ_le_of_lt(y, 10n, g)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}}, [], [x, y], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [x, y], Unit{}, {==})))
    case False{} False{} f:
      (A.le_of_lt_false(x, 10n, e), A.le_of_lt_false(y, 10n, g))

def took_ok(k: Sk, h: Fits(k)) -> Took(k, through(k)):
  match k:
    case Sk{+x, +y, f}:
      (+hx, +hy) = h
      took.at(Nat.is_lt(x, 10n), Nat.is_lt(y, 10n), x, y, f, {==}, {==}, hx, hy)

def Space(b: Pos) -> Data:
  match b:
    case P0{}:
      Unit
    case P1{p}:
      Unit
    case P2{+p, +q}:
      Sp(p, q)
    case P3{+p, +q, +r}:
      M.Both(Sp(p, q), Sp(q, r))

# lo is not above the last item. True from a belt's visit to the next feed.
def Ends(b: Pos, +lo: U32) -> Data:
  match b:
    case P0{}:
      Unit
    case P1{p}:
      T.Below(lo, p)
    case P2{p, q}:
      T.Below(lo, q)
    case P3{p, q, r}:
      T.Below(lo, r)

def Belt_f(+e: Nat, +b: Pos, +lo: U32) -> Data:
  M.Both(Items_f(e, b), M.Both(At_f(len_f(e, b), lo), Space(b)))

def Some_f(+u: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_f(e, b, lo), M.Both(Ends(b, lo), T.Le(len_f(e, b), u)))>

# After a visit: s items in the smelters and on the belt, the last of them at most u from the end.
def Done(+s: Nat, +u: Nat, o: Out) -> Data:
  match o:
    case Out{+k, +b, +lo}:
      M.Both(Fits(k), M.Both(Same(Nat.add(stock(k), size(b)), s), Some_f(u, b, lo)))

def Jam(o: Out) -> Data:
  match o:
    case Out{+k, b, lo}:
      Full(k)

def low_one() -> At_f(0n, M.one()):
  (below_refl_f(M.one()), pos_at_f(M.one(), below_refl_f(M.one()), below_refl_f(M.one())))

def same_on(+a: Nat, +b: Nat, +s: Nat, +h: Same(a, 1n+b), +g: Same(s, 1n+b)) -> Same(a, s):
  (T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{1n}}], [a, s, b], (same_l(a, 1n+b, h), (same_r(s, 1n+b, g), Unit{})), {==}),
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{1n}}], [s, a, b], (same_l(s, 1n+b, g), (same_r(a, 1n+b, h), Unit{})), {==}))

def add0(+a: Nat, +s: Nat, +h: Same(a, s)) -> Same(Nat.add(a, 0n), s):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{1n}}], [a, s], (same_l(a, s, h), Unit{}), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [s, a], (same_r(a, s, h), Unit{}), {==}))

def shift(+a: Nat, +b: Nat, +n: Nat, +s: Nat, +h: Same(a, 1n+b), +g: Same(Nat.add(b, 1n+n), s)) -> Same(Nat.add(a, n), s):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Claim{T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}], [a, n, s, b], (same_l(a, 1n+b, h), (same_l(Nat.add(b, 1n+n), s, g), Unit{})), {==}),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{3n}}, T.V{1n}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{2n}}}}], [s, a, n, b], (same_r(a, 1n+b, h), (same_r(Nat.add(b, 1n+n), s, g), Unit{})), {==}))

# One item, d from the end after its move.
def stay1_ok(+k: Sk, +p: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 1n), s), +hp: At_f(d, p)) -> Done(s, d, Out{k, P1{p}, p}):
  (fit, (hs, (d, ((hp, (hp, Unit{})), (below_refl_f(p), A.le_refl(d))))))

def gone1_ok(+k: Sk, +j: Sk, +d: Nat, +s: Nat, +hs: Same(Nat.add(stock(k), 1n), s), +t: M.Both(Fits(j), Same(stock(j), 1n+stock(k)))) -> Done(s, d, Out{j, P0{}, M.one()}):
  (+fj, +hj) = t
  (fj, (shift(stock(j), stock(k), 0n, s, hj, hs), (0n, ((Unit{}, (low_one(), Unit{})), (Unit{}, A.zero_le(d))))))

def at1_ok(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 1n), s), +hp: At_f(d, p), +t: Took(k, m)) ->
    Done(s, d, at1(end, m, k, p)):
  match end m:
    case True{} Some{+j}:
      gone1_ok(k, j, d, s, hs, t)
    case True{} None{}:
      stay1_ok(k, p, d, s, fit, hs, hp)
    case False{} m:
      stay1_ok(k, p, d, s, fit, hs, hp)

def mv1_ok(+k: Sk, +p: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 1n), s), +hp: At_f(d, p)) -> Done(s, d, mv1(k, p)):
  at1_ok(U32.is_le(M.one(), p), through(k), k, p, d, s, fit, hs, hp, took_ok(k, fit))

def stay2_ok(+k: Sk, +p: U32, +q: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 2n), s), +hp: At_f(d, p), +hq: At_f(5n+d, q), +hs2: Sp(p, q)) ->
    Done(s, 5n+d, stay2(k, p, q)):
  (fit, (hs, (d, (((hp, hq), (at_low_f(5n+d, p, q, at_up_f(d, 5n+d, p, A.le_add_l(5n, d), hp), hq), hs2)), (low_r_f(p, q), A.le_refl(5n+d))))))

def at2_ok(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +q: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 2n), s), +hp: At_f(d, p), +hq: At_f(6n+d, q), +hs2: Sp(p, q), +t: Took(k, m)) ->
    Done(s, 5n+d, at2(end, m, k, p, q)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      mv1_ok(j, M.lead(q, fast(), M.one()), 5n+d, s, fj, shift(stock(j), stock(k), 1n, s, hj, hs), at_lead_f(q, 5n+d, hq))
    case True{} None{}:
      stay2_ok(k, p, M.follow(q, p, fast(), M.one()), d, s, fit, hs, hp, at_follow_f(q, p, d, hq, hp), sp_on(p, p, q, hs2, h => h))
    case False{} m:
      stay2_ok(k, p, M.follow(q, p, fast(), M.one()), d, s, fit, hs, hp, at_follow_f(q, p, d, hq, hp), sp_on(p, p, q, hs2, h => h))

def mv2_ok(+k: Sk, +p: U32, +q: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 2n), s), +hp: At_f(d, p), +hq: At_f(6n+d, q), +hs2: Sp(p, q)) ->
    Done(s, 5n+d, mv2(k, p, q)):
  at2_ok(U32.is_le(M.one(), p), through(k), k, p, q, d, s, fit, hs, hp, hq, hs2, took_ok(k, fit))

def stay3_ok(+k: Sk, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(d, p), +hq: At_f(5n+d, q), +hr: At_f(10n+d, r),
  +hs2: Sp(p, q), +hs3: Sp(q, r)) -> Done(s, 10n+d, stay3(k, p, q, r)):
  (fit, (hs, (d, (((hp, (hq, hr)), (at_low_f(10n+d, M.lower(p, q), r, at_low_f(10n+d, p, q, at_up_f(d, 10n+d, p, A.le_add_l(10n, d), hp), at_up_f(5n+d, 10n+d, q, A.le_add_l(5n, 5n+d), hq)), hr), (hs2, hs3))),
    (low_r_f(M.lower(p, q), r), A.le_refl(10n+d))))))

def jam3_ok(+k: Sk, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(d, p), +hq: At_f(6n+d, q), +hr: At_f(11n+d, r),
  +hs2: Sp(p, q), +hs3: Sp(q, r)) -> Done(s, 10n+d, stay3q(k, p, M.follow(q, p, fast(), M.one()), r)):
  +q1 = {M.follow(q, p, fast(), M.one()) : U32}
  +h1 = {at_follow_f(q, p, d, hq, hp) : At_f(5n+d, q1)}
  stay3_ok(k, p, q1, M.follow(r, q1, fast(), M.one()), d, s, fit, hs, hp, h1, at_follow_f(r, q1, 5n+d, hr, h1), sp_on(p, p, q, hs2, h => h),
    sp_on(q, q1, r, hs3, h => wide_follow(q, p, at_in_f(6n+d, q, hq), h)))

def at3_ok(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(d, p), +hq: At_f(6n+d, q), +hr: At_f(11n+d, r),
  +hs2: Sp(p, q), +hs3: Sp(q, r), +t: Took(k, m)) -> Done(s, 10n+d, at3(end, m, k, p, q, r)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      mv2_ok(j, M.lead(q, fast(), M.one()), r, 5n+d, s, fj, shift(stock(j), stock(k), 2n, s, hj, hs), at_lead_f(q, 5n+d, hq), hr,
        sp_up(q, M.lead(q, fast(), M.one()), r, hs3, h => wide_lead(q, at_in_f(6n+d, q, hq), h)))
    case True{} None{}:
      jam3_ok(k, p, q, r, d, s, fit, hs, hp, hq, hr, hs2, hs3)
    case False{} m:
      jam3_ok(k, p, q, r, d, s, fit, hs, hp, hq, hr, hs2, hs3)

def mv3_ok(+k: Sk, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(d, p), +hq: At_f(6n+d, q), +hr: At_f(11n+d, r),
  +hs2: Sp(p, q), +hs3: Sp(q, r)) -> Done(s, 10n+d, mv3(k, p, q, r)):
  at3_ok(U32.is_le(M.one(), p), through(k), k, p, q, r, d, s, fit, hs, hp, hq, hr, hs2, hs3, took_ok(k, fit))

def up_done(+u: Nat, +v: Nat, +s: Nat, o: Out, +le: T.Le(u, v), h: Done(s, u, o)) -> Done(s, v, o):
  match o:
    case Out{+k, +b, +lo}:
      (a, r1) = h
      (c, r2) = r1
      (+e, r3) = r2
      (x, r4) = r3
      (y, z) = r4
      (a, (c, (e, (x, (y, A.le_trans(len_f(e, b), u, v, z, le))))))

# The end of a visit: the last item came one nearer, or both smelters are full.
def Went(+s: Nat, +t: Nat, +o: Out) -> Data:
  Either<&2, &2, Done(s, A.pred(t), o), M.Both(Jam(o), Done(s, 10n, o))>

# The front item stood at the end already.
def top1(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 1n), s), +hp: At_f(0n, p), +t: Took(k, m)) -> Went(s, 0n, at1(end, m, k, p)):
  match end m:
    case True{} Some{+j}:
      Inl{gone1_ok(k, j, 0n, s, hs, t)}
    case True{} None{}:
      Inl{stay1_ok(k, p, 0n, s, fit, hs, hp)}
    case False{} m:
      Inl{stay1_ok(k, p, 0n, s, fit, hs, hp)}

def top2(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +q: U32, +s: Nat, +e: {U32.is_le(M.one(), p) == end : Bool}, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 2n), s), +hp: At_f(0n, p), +hq: At_f(5n, q), +hs2: Sp(p, q), +t: Took(k, m)) ->
    Went(s, 5n, at2(end, m, k, p, q)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      Inl{mv1_ok(j, M.lead(q, fast(), M.one()), 4n, s, fj, shift(stock(j), stock(k), 1n, s, hj, hs), at_lead_f(q, 4n, hq))}
    case True{} None{}:
      Inr{(t, up_done(5n, 10n, s, stay2(k, p, M.follow(q, p, fast(), M.one())), {==}, at2_ok(True{}, None{}, k, p, q, 0n, s, fit, hs, hp, at_up_f(5n, 6n, q, {==}, hq), hs2, t)))}
    case False{} m:
      Empty.absurd(Went(s, 5n, at2(False{}, m, k, p, q)), not_end_f(p, hp, e))

def top3(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +q: U32, +r: U32, +s: Nat, +e: {U32.is_le(M.one(), p) == end : Bool}, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(0n, p), +hq: At_f(5n, q), +hr: At_f(10n, r),
  +hs2: Sp(p, q), +hs3: Sp(q, r), +t: Took(k, m)) -> Went(s, 10n, at3(end, m, k, p, q, r)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      Inl{mv2_ok(j, M.lead(q, fast(), M.one()), r, 4n, s, fj, shift(stock(j), stock(k), 2n, s, hj, hs), at_lead_f(q, 4n, hq), hr,
        sp_up(q, M.lead(q, fast(), M.one()), r, hs3, h => wide_lead(q, at_in_f(5n, q, hq), h)))}
    case True{} None{}:
      Inr{(t, at3_ok(True{}, None{}, k, p, q, r, 0n, s, fit, hs, hp, at_up_f(5n, 6n, q, {==}, hq), at_up_f(10n, 11n, r, {==}, hr), hs2, hs3, t))}
    case False{} m:
      Empty.absurd(Went(s, 10n, at3(False{}, m, k, p, q, r)), not_end_f(p, hp, e))

def go1_ok(e: Nat, +k: Sk, +p: U32, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 1n), s), +hp: At_f(e, p)) -> Went(s, e, mv1(k, M.lead(p, fast(), M.one()))):
  match e:
    case 0n:
      top1(U32.is_le(M.one(), M.lead(p, fast(), M.one())), through(k), k, M.lead(p, fast(), M.one()), s, fit, hs, at_lead0_f(p, hp), took_ok(k, fit))
    case 1n+(+d):
      Inl{mv1_ok(k, M.lead(p, fast(), M.one()), d, s, fit, hs, at_lead_f(p, d, hp))}

def go2_ok(e: Nat, +k: Sk, +p: U32, +q: U32, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 2n), s), +hp: At_f(e, p), +hq: At_f(5n+e, q), +hs2: Sp(p, q)) ->
    Went(s, 5n+e, mv2(k, M.lead(p, fast(), M.one()), q)):
  match e:
    case 0n:
      top2(U32.is_le(M.one(), M.lead(p, fast(), M.one())), through(k), k, M.lead(p, fast(), M.one()), q, s, {==}, fit, hs, at_lead0_f(p, hp), hq,
        sp_up(p, M.lead(p, fast(), M.one()), q, hs2, h => wide_lead(p, at_in_f(0n, p, hp), h)), took_ok(k, fit))
    case 1n+(+d):
      Inl{mv2_ok(k, M.lead(p, fast(), M.one()), q, d, s, fit, hs, at_lead_f(p, d, hp), hq, sp_up(p, M.lead(p, fast(), M.one()), q, hs2, h => wide_lead(p, at_in_f(1n+d, p, hp), h)))}

def go3_ok(e: Nat, +k: Sk, +p: U32, +q: U32, +r: U32, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(e, p), +hq: At_f(5n+e, q), +hr: At_f(10n+e, r), +hs2: Sp(p, q), +hs3: Sp(q, r)) ->
    Went(s, 10n+e, mv3(k, M.lead(p, fast(), M.one()), q, r)):
  match e:
    case 0n:
      top3(U32.is_le(M.one(), M.lead(p, fast(), M.one())), through(k), k, M.lead(p, fast(), M.one()), q, r, s, {==}, fit, hs, at_lead0_f(p, hp), hq, hr,
        sp_up(p, M.lead(p, fast(), M.one()), q, hs2, h => wide_lead(p, at_in_f(0n, p, hp), h)), hs3, took_ok(k, fit))
    case 1n+(+d):
      Inl{mv3_ok(k, M.lead(p, fast(), M.one()), q, r, d, s, fit, hs, at_lead_f(p, d, hp), hq, hr, sp_up(p, M.lead(p, fast(), M.one()), q, hs2, h => wide_lead(p, at_in_f(1n+d, p, hp), h)), hs3)}

# ---- The outlet belt ----

def Belt_o(+e: Nat, +b: Pos, +lo: U32) -> Data:
  M.Both(Items_o(e, b), At_o(len_o(e, b), lo))

def Some_o(+u: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_o(e, b, lo), T.Le(len_o(e, b), u))>

# s: silicon on the belt and sold so far in this tick.
def Sent(+s: Nat, +u: Nat, o: Sold) -> Data:
  match o:
    case Sold{+x, +b, +lo}:
      M.Both(Same(Nat.add(x, size(b)), s), Some_o(u, b, lo))

def low_one_o() -> At_o(0n, M.one()):
  (below_refl_o(M.one()), pos_at_o(M.one(), below_refl_o(M.one()), below_refl_o(M.one())))

def step_one(+x: Nat, +n: Nat, +s: Nat, +g: Same(Nat.add(x, 1n+n), s)) -> Same(Nat.add(1n+x, n), s):
  shift(1n+x, x, n, s, (A.le_refl(1n+x), A.le_refl(1n+x)), g)

def o1_ok(end: Bool, +x: Nat, +p: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 1n), s), +hp: At_o(d, p)) -> Sent(s, d, o1(end, x, p)):
  match end:
    case False{}:
      (hs, (d, ((hp, hp), A.le_refl(d))))
    case True{}:
      (step_one(x, 0n, s, hs), (0n, ((Unit{}, low_one_o()), A.zero_le(d))))

def ov1_ok(+x: Nat, +p: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 1n), s), +hp: At_o(d, p)) -> Sent(s, d, ov1(x, p)):
  o1_ok(U32.is_le(M.one(), p), x, p, d, s, hs, hp)

def o2_ok(end: Bool, +x: Nat, +p: U32, +q: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 2n), s), +hp: At_o(d, p), +hq: At_o(13n+d, q)) -> Sent(s, 12n+d, o2(end, x, p, q)):
  match end:
    case False{}:
      +q1 = {M.follow(q, p, slow(), M.one()) : U32}
      +h1 = {at_follow_o(q, p, d, hq, hp) : At_o(12n+d, q1)}
      (hs, (d, (((hp, h1), at_low_o(12n+d, p, q1, at_up_o(d, 12n+d, p, A.le_add_l(12n, d), hp), h1)), A.le_refl(12n+d))))
    case True{}:
      ov1_ok(1n+x, M.lead(q, slow(), M.one()), 12n+d, s, step_one(x, 1n, s, hs), at_lead_o(q, 12n+d, hq))

def ov2_ok(+x: Nat, +p: U32, +q: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 2n), s), +hp: At_o(d, p), +hq: At_o(13n+d, q)) -> Sent(s, 12n+d, ov2(x, p, q)):
  o2_ok(U32.is_le(M.one(), p), x, p, q, d, s, hs, hp, hq)

def o3_ok(end: Bool, +x: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 3n), s), +hp: At_o(d, p), +hq: At_o(13n+d, q), +hr: At_o(25n+d, r)) -> Sent(s, 24n+d, o3(end, x, p, q, r)):
  match end:
    case False{}:
      +q1 = {M.follow(q, p, slow(), M.one()) : U32}
      +h1 = {at_follow_o(q, p, d, hq, hp) : At_o(12n+d, q1)}
      +r1 = {M.follow(r, q1, slow(), M.one()) : U32}
      +h2 = {at_follow_o(r, q1, 12n+d, hr, h1) : At_o(24n+d, r1)}
      (hs, (d, (((hp, (h1, h2)), at_low_o(24n+d, M.lower(p, q1), r1, at_low_o(24n+d, p, q1, at_up_o(d, 24n+d, p, A.le_add_l(24n, d), hp), at_up_o(12n+d, 24n+d, q1, A.le_add_l(12n, 12n+d), h1)), h2)), A.le_refl(24n+d))))
    case True{}:
      ov2_ok(1n+x, M.lead(q, slow(), M.one()), r, 12n+d, s, step_one(x, 2n, s, hs), at_lead_o(q, 12n+d, hq), hr)

def ov3_ok(+x: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 3n), s), +hp: At_o(d, p), +hq: At_o(13n+d, q), +hr: At_o(25n+d, r)) -> Sent(s, 24n+d, ov3(x, p, q, r)):
  o3_ok(U32.is_le(M.one(), p), x, p, q, r, d, s, hs, hp, hq, hr)

# With the front item at the end already it leaves.
def out2(end: Bool, +x: Nat, +p: U32, +q: U32, +s: Nat, +e: {U32.is_le(M.one(), p) == end : Bool}, +hs: Same(Nat.add(x, 2n), s), +hp: At_o(0n, p), +hq: At_o(12n, q)) -> Sent(s, 11n, o2(end, x, p, q)):
  match end:
    case False{}:
      Empty.absurd(Sent(s, 11n, o2(False{}, x, p, q)), not_end_o(p, hp, e))
    case True{}:
      ov1_ok(1n+x, M.lead(q, slow(), M.one()), 11n, s, step_one(x, 1n, s, hs), at_lead_o(q, 11n, hq))

def out3(end: Bool, +x: Nat, +p: U32, +q: U32, +r: U32, +s: Nat, +e: {U32.is_le(M.one(), p) == end : Bool}, +hs: Same(Nat.add(x, 3n), s), +hp: At_o(0n, p), +hq: At_o(12n, q), +hr: At_o(24n, r)) -> Sent(s, 23n, o3(end, x, p, q, r)):
  match end:
    case False{}:
      Empty.absurd(Sent(s, 23n, o3(False{}, x, p, q, r)), not_end_o(p, hp, e))
    case True{}:
      ov2_ok(1n+x, M.lead(q, slow(), M.one()), r, 11n, s, step_one(x, 2n, s, hs), at_lead_o(q, 11n, hq), hr)

def ogo1(e: Nat, +x: Nat, +p: U32, +s: Nat, +hs: Same(Nat.add(x, 1n), s), +hp: At_o(e, p)) -> Sent(s, A.pred(e), ov1(x, M.lead(p, slow(), M.one()))):
  match e:
    case 0n:
      ov1_ok(x, M.lead(p, slow(), M.one()), 0n, s, hs, at_lead0_o(p, hp))
    case 1n+(+d):
      ov1_ok(x, M.lead(p, slow(), M.one()), d, s, hs, at_lead_o(p, d, hp))

def ogo2(e: Nat, +x: Nat, +p: U32, +q: U32, +s: Nat, +hs: Same(Nat.add(x, 2n), s), +hp: At_o(e, p), +hq: At_o(12n+e, q)) -> Sent(s, 11n+e, ov2(x, M.lead(p, slow(), M.one()), q)):
  match e:
    case 0n:
      out2(U32.is_le(M.one(), M.lead(p, slow(), M.one())), x, M.lead(p, slow(), M.one()), q, s, {==}, hs, at_lead0_o(p, hp), hq)
    case 1n+(+d):
      ov2_ok(x, M.lead(p, slow(), M.one()), q, d, s, hs, at_lead_o(p, d, hp), hq)

def ogo3(e: Nat, +x: Nat, +p: U32, +q: U32, +r: U32, +s: Nat, +hs: Same(Nat.add(x, 3n), s), +hp: At_o(e, p), +hq: At_o(12n+e, q), +hr: At_o(24n+e, r)) -> Sent(s, 23n+e, ov3(x, M.lead(p, slow(), M.one()), q, r)):
  match e:
    case 0n:
      out3(U32.is_le(M.one(), M.lead(p, slow(), M.one())), x, M.lead(p, slow(), M.one()), q, r, s, {==}, hs, at_lead0_o(p, hp), hq, hr)
    case 1n+(+d):
      ov3_ok(x, M.lead(p, slow(), M.one()), q, r, d, s, hs, at_lead_o(p, d, hp), hq, hr)



# ---- An open entrance brings the ghosts of a supply belt up to date ----

def wide_pos() -> pos_f(7n, wide()):
  {==}

def wide_nt() -> M.No(T.tall32(wide())):
  {==}

def gap_wide() -> M.No(U32.is_le(M.gap(), wide_over())):
  {==}

def at_past_f(+d: Nat, +o: U32, +p: U32, +tp: T.Below(p, M.one()), +ho: pos_f(d, o), +h: T.Below(o, p)) -> At_f(d, p):
  (tp, T.below_trans(M.one(), (o + del_f(d) : U32), (p + del_f(d) : U32), ho, T.shift_le(o, p, del_f(d), T.small(p, M.one(), tp, k1_f()), del_tall_f(d), h)))

def Fresh(+t: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_f(e, b, lo), M.Both(T.Le(len_f(e, b), t), T.Le(len_f(e, b), 12n)))>

def fresh1.if(c: Bool, +e: Nat, +p: U32, +lo: U32, +q: {Nat.is_le(e, 8n) == c : Bool}, +h: Belt_f(e, P1{p}, lo), +g: At_f(8n, p), +gl: At_f(8n, lo)) -> Fresh(e, P1{p}, lo):
  match c:
    case True{}:
      (e, (h, (A.le_refl(e), A.le_trans(e, 8n, 12n, q, {==}))))
    case False{}:
      (8n, ((g, (gl, Unit{})), (A.lt_le(8n, e, A.lt_of_le_false(e, 8n, q)), {==})))

def fresh2.if(c: Bool, +e: Nat, +p: U32, +r: U32, +lo: U32, +q: {Nat.is_le(e, 7n) == c : Bool}, +h: Belt_f(e, P2{p, r}, lo), +g: At_f(7n, p), +gr: At_f(12n, r), +gl: At_f(12n, lo), +hs: Sp(p, r)) ->
    Fresh(5n+e, P2{p, r}, lo):
  match c:
    case True{}:
      (e, (h, (A.le_refl(5n+e), q)))
    case False{}:
      (7n, (((g, gr), (gl, hs)), (A.lt_le(7n, e, A.lt_of_le_false(e, 7n, q)), {==})))

def sp_open(+p: U32, +q: U32, +h: T.Below(M.gap(), q), s: Sp(p, q)) -> T.Below(wide(), p):
  match s:
    case Inl{w}:
      w
    case Inr{+w}:
      Empty.absurd(T.Below(wide(), p), M.clash(Equal.trans(Bool, False{}, U32.is_le(M.gap(), wide_over()), True{},
        Equal.sym(Bool, U32.is_le(M.gap(), wide_over()), False{}, gap_wide()), T.below_trans(M.gap(), q, wide_over(), h, w))))

def is_clash(-X: Data, h: {False{} == True{} : Bool}) -> X:
  Empty.absurd(X, M.clash(h))

def fresh_ok(open: Bool, b: Pos, +e: Nat, +lo: U32, +c: M.Yes(can(open, b)), +op: {U32.is_le(M.gap(), lo) == open : Bool}, +h: Belt_f(e, b, lo), +n: Ends(b, lo)) -> Fresh(len_f(e, b), b, lo):
  match open b:
    case True{} P0{}:
      (0n, (h, ({==}, {==})))
    case True{} P1{+p}:
      (+h1, +h2) = h
      +hl = {M.fst(At_f(e, lo), Unit, h2) : At_f(e, lo)}
      +tl = {at_in_f(e, lo, hl) : T.Below(lo, M.one())}
      +l8 = {(tl, opened_f(lo, tl, op)) : At_f(8n, lo)}
      fresh1.if(Nat.is_le(e, 8n), e, p, lo, {==}, h, at_past_f(8n, lo, p, at_in_f(e, p, h1), at_pos_f(8n, lo, l8), n), l8)
    case True{} P2{+p, +q}:
      (+h1, +h2) = h
      (+hp, +hq) = h1
      (+hl, +hs) = h2
      +tl = {at_in_f(5n+e, lo, hl) : T.Below(lo, M.one())}
      +l8 = {(tl, opened_f(lo, tl, op)) : At_f(8n, lo)}
      +tq = {at_in_f(5n+e, q, hq) : T.Below(q, M.one())}
      +wp = {sp_open(p, q, T.below_trans(M.gap(), lo, q, op, n), hs) : T.Below(wide(), p)}
      fresh2.if(Nat.is_le(e, 7n), e, p, q, lo, {==}, (h1, (hl, hs)), at_past_f(7n, wide(), p, at_in_f(e, p, hp), wide_pos(), wp),
        at_up_f(8n, 12n, q, {==}, at_past_f(8n, lo, q, tq, at_pos_f(8n, lo, l8), n)), at_up_f(8n, 12n, lo, {==}, l8), hs)
    case True{} P3{p, q, r}:
      is_clash(Fresh(len_f(e, P3{p, q, r}), P3{p, q, r}, lo), c)
    case False{} b:
      is_clash(Fresh(len_f(e, b), b, lo), c)

# An item is put on the belt: at most 13 from the end, or 5 more than the last.
def Newer(+t: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_f(e, b, lo), M.Both(T.Le(13n, len_f(e, b)), T.Le(len_f(e, b), 5n+mx_f(t, 8n))))>

def k10_over() -> T.Below(0, wide_over()):
  {==}

def mx_five.if(c: Bool, +e: Nat, +q: {Nat.is_le(e, 3n) == c : Bool}) -> T.Le(10n+pk_f(c, 3n, e), 5n+pk_f(c, 8n, 5n+e)):
  match c:
    case True{}:
      {==}
    case False{}:
      A.le_refl(e)

def mx_five(+e: Nat) -> T.Le(10n+mx_f(e, 3n), 5n+mx_f(5n+e, 8n)):
  mx_five.if(Nat.is_le(e, 3n), e, {==})

def newer_ok(open: Bool, b: Pos, +e: Nat, +lo: U32, +c: M.Yes(can(open, b)), +h: Belt_f(e, b, lo)) -> Newer(len_f(e, b), pushed(b, 0), lo):
  match open b:
    case True{} P0{}:
      (+h1, +h2) = h
      +hl = {M.fst(At_f(0n, lo), Unit, h2) : At_f(0n, lo)}
      (13n, ((at_new_f(13n, {==}), (at_up_f(0n, 13n, lo, {==}, hl), Unit{})), ({==}, {==})))
    case True{} P1{+p}:
      (+hp, +h2) = h
      +hl = {M.fst(At_f(e, lo), Unit, h2) : At_f(e, lo)}
      +d = {mx_f(e, 8n) : Nat}
      +le = {le_mx_l_f(e, 8n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(5n, 8n, d, le_mx_r_f(e, 8n)) : T.Le(13n, 5n+d)}
      (d, (((at_up_f(e, d, p, le, hp), at_new_f(5n+d, l8)), (at_up_f(e, 5n+d, lo, A.le_trans(e, d, 5n+d, le, A.le_add_l(5n, d)), hl), Inr{k10_over()})), (l8, A.le_refl(5n+d))))
    case True{} P2{+p, +q}:
      (+h1, +h2) = h
      (+hp, +hq) = h1
      (+hl, +hs) = h2
      +d = {mx_f(e, 3n) : Nat}
      +le = {le_mx_l_f(e, 3n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(10n, 3n, d, le_mx_r_f(e, 3n)) : T.Le(13n, 10n+d)}
      (d, (((at_up_f(e, d, p, le, hp), (at_up_f(5n+e, 5n+d, q, le, hq), at_new_f(10n+d, l8))),
          (at_up_f(5n+e, 10n+d, lo, A.le_trans(e, d, 5n+d, le, A.le_add_l(5n, d)), hl), (hs, Inr{k10_over()}))), (l8, mx_five(e))))
    case True{} P3{p, q, r}:
      is_clash(Newer(len_f(e, P3{p, q, r}), pushed(P3{p, q, r}, 0), lo), c)
    case False{} b:
      is_clash(Newer(len_f(e, b), pushed(b, 0), lo), c)

# A shut or full belt has its last item at least 8 from the end.
def shut_ok(open: Bool, b: Pos, +e: Nat, +lo: U32, +c: M.No(can(open, b)), +op: {U32.is_le(M.gap(), lo) == open : Bool}, +h: Belt_f(e, b, lo)) -> T.Le(8n, len_f(e, b)):
  match open b:
    case True{} P0{}:
      is_clash(T.Le(8n, 0n), Equal.sym(Bool, True{}, False{}, c))
    case True{} P1{p}:
      is_clash(T.Le(8n, e), Equal.sym(Bool, True{}, False{}, c))
    case True{} P2{p, q}:
      is_clash(T.Le(8n, 5n+e), Equal.sym(Bool, True{}, False{}, c))
    case True{} P3{p, q, r}:
      {==}
    case False{} +b:
      (h1, +h2) = h
      +hl = {M.fst(At_f(len_f(e, b), lo), Space(b), h2) : At_f(len_f(e, b), lo)}
      shut_f(lo, len_f(e, b), at_in_f(len_f(e, b), lo, hl), op, at_pos_f(len_f(e, b), lo, hl))

def mul_up(+m: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(Nat.mul(m, a), Nat.mul(m, b)):
  A.mul_le_mul_l(m, a, b, h)

def swap_mul(+a: Nat, +b: Nat) -> Same(Nat.mul(a, b), Nat.mul(b, a)):
  (A.le_of_eq(Nat.mul(a, b), Nat.mul(b, a), A.mul_comm(a, b)), A.le_of_eq(Nat.mul(b, a), Nat.mul(a, b), A.mul_comm(b, a)))

def split_mul(+m: Nat, +a: Nat, +b: Nat) -> Same(Nat.mul(m, Nat.add(a, b)), Nat.add(Nat.mul(m, a), Nat.mul(m, b))):
  (A.le_of_eq(Nat.mul(m, Nat.add(a, b)), Nat.add(Nat.mul(m, a), Nat.mul(m, b)), A.mul_add(m, a, b)),
    A.le_of_eq(Nat.add(Nat.mul(m, a), Nat.mul(m, b)), Nat.mul(m, Nat.add(a, b)), Equal.sym(Nat, Nat.mul(m, Nat.add(a, b)), Nat.add(Nat.mul(m, a), Nat.mul(m, b)), A.mul_add(m, a, b))))

def near_one(+a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(Nat.add(a, 1n), Nat.add(1n+b, 0n)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.V{1n}}], [a, b], (h, Unit{}), {==})

def one_mul(+l: Nat) -> T.Le(Nat.mul(1n, l), l):
  T.lin(T.Claim{T.Times{1n, T.V{0n}}, T.V{0n}}, [], [l], Unit{}, {==})

# ---- The coal line: what the print holds as coal, in smelter-ticks ----
#
# m, l: the smelters owe l / m of a tick a tick. t: coal in both smelters and on
# the belt. c: ticks both crafts still take at least. g: the feed's credit, 40 m
# for an item. w: ticks of work done in this tick. d: 1 once the belt had its visit.

def held_c(+t: Nat, +c: Nat) -> Nat:
  Nat.add(Nat.mul(40n, t), c)

def stock_c(+m: Nat, +t: Nat, +c: Nat, +g: Nat) -> Nat:
  Nat.add(Nat.mul(m, held_c(t, c)), g)

def K1_c(+m: Nat, +l: Nat, +g: Nat, +n: Nat, +d: Nat) -> Data:
  T.Le(Nat.add(g, Nat.mul(l, Nat.add(n, d))), Nat.add(Nat.mul(200n, m), Nat.mul(8n, l)))

def K2_c(+m: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  T.Le(Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, d)))), Nat.add(Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), g))

# The credit doesn't run over before the entrance opens, or there is plenty.
def K_c(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  Either<&2, &2, K1_c(m, l, g, n, d), K2_c(m, h, g, n, w, d)>

# z: what was held when the tick began.
def Kept_c(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +g: Nat, +w: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g)), T.Le(Nat.mul(m, 801n), Nat.add(Nat.mul(m, Nat.add(h, w)), g))>

def K_more_c(+m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, +n: Nat, +w: Nat, +w1: Nat, +d: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: K_c(m, l, h, g, n, w, d)) -> K_c(m, l, h1, g, n, w1, d):
  match k:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, d)))), Nat.mul(m, Nat.add(h1, Nat.add(w1, 14n))), g, Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w1, 14n)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{14n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [h, w, h1, w1], (le, Unit{}), {==})), Unit{})), {==})}

def Kept_more_c(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +h1: Nat, +g: Nat, +w: Nat, +w1: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: Kept_c(m, l, z, h, g, w)) -> Kept_c(m, l, z, h1, g, w1):
  match k:
    case Inl{+a}:
      Inl{A.le_trans(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
        A.add_le_add_r(Nat.mul(m, Nat.add(h, w)), Nat.mul(m, Nat.add(h1, w1)), g, mul_up(m, Nat.add(h, w), Nat.add(h1, w1), le)))}
    case Inr{+a}:
      Inr{A.le_trans(Nat.mul(m, 801n), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
        A.add_le_add_r(Nat.mul(m, Nat.add(h, w)), Nat.mul(m, Nat.add(h1, w1)), g, mul_up(m, Nat.add(h, w), Nat.add(h1, w1), le)))}

# The belt's visit brought the last item nearer.
def K_near_c(+m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, n: Nat, +n1: Nat, +w: Nat, +le: T.Le(h, h1), +up: T.Le(n1, A.pred(n)), +top: T.Le(g, Nat.mul(200n, m)), k: K_c(m, l, h, g, n, w, 0n)) -> K_c(m, l, h1, g, n1, w, 1n):
  match n:
    case 0n:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{200n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{200n, T.V{2n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, l, Nat.mul(1n, l)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{200n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Times{200n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.V{3n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, Nat.mul(1n, l), Nat.mul(l, 1n)], (top, (mul_up(l, Nat.add(n1, 1n), 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{1n}}, [T.Claim{T.V{0n}, T.K{0n}}], [n1], (up, Unit{}), {==})), (same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n)), Unit{}))), {==}) : T.Le(Nat.add(g, Nat.mul(l, Nat.add(n1, 1n))), Nat.add(Nat.mul(200n, m), Nat.mul(1n, l)))}, (one_mul(l), Unit{})), {==})}
    case 1n+(+n):
      match k:
        case Inl{+a}:
          Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{200n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.Times{200n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, T.Claim{T.V{1n}, T.V{4n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, l, Nat.mul(l, Nat.add(1n+n, 0n))], (a, (mul_up(l, Nat.add(n1, 1n), Nat.add(1n+n, 0n), near_one(n1, n, up)), Unit{})), {==})}
        case Inr{+a}:
          Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.V{4n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n1, 1n)))), Nat.mul(m, Nat.add(h1, Nat.add(w, 14n))), g, Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(1n+n, 0n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w, 14n)), A.add_le_add_r(h, h1, Nat.add(w, 14n), le)), (mul_up(m, Nat.add(799n, Nat.mul(2n, Nat.add(n1, 1n))), Nat.add(799n, Nat.mul(2n, Nat.add(1n+n, 0n))), T.lin(T.Claim{T.Plus{T.K{799n}, T.Times{2n, T.Plus{T.V{0n}, T.K{1n}}}}, T.Plus{T.K{799n}, T.Times{2n, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}], [n1, n], (near_one(n1, n, up), (near_one(n1, n, up), Unit{})), {==})), Unit{}))), {==})}

# The belt waits because both smelters are full.
def K_jam_c.if(b: Bool, +m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +full: T.Le(800n, h), +n10: T.Le(n, 10n),
  +e: {Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(200n, m), Nat.mul(8n, l))) == b : Bool}) -> K_c(m, l, h, g, n, w, 1n):
  match b:
    case True{}:
      Inl{e}
    case False{}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{187n, T.V{3n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{1n}}], [Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 1n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), g, m, Nat.mul(m, 814n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{187n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{194n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{821n, T.V{1n}}}, T.Claim{T.Times{814n, T.V{1n}}, T.V{3n}}], [Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 1n)))), m, g, Nat.mul(m, 814n), Nat.mul(m, 821n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{194n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{196n, T.V{1n}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 1n)))), m, g, Nat.mul(m, 821n), l], ({T.lin(T.Claim{T.Plus{T.Times{196n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Times{200n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.Times{3n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Times{2n, T.V{0n}}}, T.Claim{T.V{2n}, T.Times{2n, T.V{0n}}}], [m, g, l], ({T.lin(T.Claim{T.Plus{T.Times{200n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.Times{3n, T.V{2n}}}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{200n, T.V{0n}}, T.Times{8n, T.V{2n}}}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{11n, T.V{2n}}}], [m, g, l, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, 11n)], (A.succ_le_of_lt(Nat.add(Nat.mul(200n, m), Nat.mul(8n, l)), Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), A.lt_of_le_false(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(200n, m), Nat.mul(8n, l)), e)), (mul_up(l, Nat.add(n, 1n), 11n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{11n}}, [T.Claim{T.V{0n}, T.K{10n}}], [n], (n10, Unit{}), {==})), (same_l(Nat.mul(l, 11n), Nat.mul(11n, l), swap_mul(l, 11n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(200n, m), 1n), Nat.add(g, Nat.mul(3n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(196n, m), 1n), Nat.add(g, l))}, (hl, (mul_up(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 1n))), 821n, T.lin(T.Claim{T.Plus{T.K{799n}, T.Times{2n, T.Plus{T.V{0n}, T.K{1n}}}}, T.K{821n}}, [T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{0n}, T.K{10n}}], [n], (n10, (n10, Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 1n)))), Nat.mul(194n, m)), 1n), Nat.add(g, Nat.mul(m, 821n)))}, (same_l(Nat.mul(m, 821n), Nat.mul(821n, m), swap_mul(m, 821n)), (same_r(Nat.mul(m, 814n), Nat.mul(814n, m), swap_mul(m, 814n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 1n)))), Nat.mul(187n, m)), 1n), Nat.add(g, Nat.mul(m, 814n)))}, (mul_up(m, 814n, Nat.add(h, Nat.add(w, 14n)), T.lin(T.Claim{T.K{814n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}}, [T.Claim{T.K{800n}, T.V{0n}}], [h, w], (full, Unit{}), {==})), Unit{})), {==})}

def K_jam_c(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +full: T.Le(800n, h), +n10: T.Le(n, 10n)) -> K_c(m, l, h, g, n, w, 1n):
  K_jam_c.if(Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(200n, m), Nat.mul(8n, l))), m, l, h, g, n, w, hl, full, n10, {==})

# ---- The sand line: what the print holds as sand, in smelter-ticks ----
#
# m, l: the smelters owe l / m of a tick a tick. t: sand in both smelters and on
# the belt. c: ticks both crafts still take at least. g: the feed's credit, 20 m
# for an item. w: ticks of work done in this tick. d: 1 once the belt had its visit.

def held_s(+t: Nat, +c: Nat) -> Nat:
  Nat.add(Nat.mul(20n, t), c)

def stock_s(+m: Nat, +t: Nat, +c: Nat, +g: Nat) -> Nat:
  Nat.add(Nat.mul(m, held_s(t, c)), g)

def K1_s(+m: Nat, +l: Nat, +g: Nat, +n: Nat, +d: Nat) -> Data:
  T.Le(Nat.add(g, Nat.mul(l, Nat.add(n, d))), Nat.add(Nat.mul(100n, m), Nat.mul(8n, l)))

def K2_s(+m: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  T.Le(Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, d)))), Nat.add(Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), g))

# The credit doesn't run over before the entrance opens, or there is plenty.
def K_s(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  Either<&2, &2, K1_s(m, l, g, n, d), K2_s(m, h, g, n, w, d)>

# z: what was held when the tick began.
def Kept_s(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +g: Nat, +w: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g)), T.Le(Nat.mul(m, 461n), Nat.add(Nat.mul(m, Nat.add(h, w)), g))>

def K_more_s(+m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, +n: Nat, +w: Nat, +w1: Nat, +d: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: K_s(m, l, h, g, n, w, d)) -> K_s(m, l, h1, g, n, w1, d):
  match k:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, d)))), Nat.mul(m, Nat.add(h1, Nat.add(w1, 14n))), g, Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w1, 14n)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{14n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [h, w, h1, w1], (le, Unit{}), {==})), Unit{})), {==})}

def Kept_more_s(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +h1: Nat, +g: Nat, +w: Nat, +w1: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: Kept_s(m, l, z, h, g, w)) -> Kept_s(m, l, z, h1, g, w1):
  match k:
    case Inl{+a}:
      Inl{A.le_trans(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
        A.add_le_add_r(Nat.mul(m, Nat.add(h, w)), Nat.mul(m, Nat.add(h1, w1)), g, mul_up(m, Nat.add(h, w), Nat.add(h1, w1), le)))}
    case Inr{+a}:
      Inr{A.le_trans(Nat.mul(m, 461n), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
        A.add_le_add_r(Nat.mul(m, Nat.add(h, w)), Nat.mul(m, Nat.add(h1, w1)), g, mul_up(m, Nat.add(h, w), Nat.add(h1, w1), le)))}

# The belt's visit brought the last item nearer.
def K_near_s(+m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, n: Nat, +n1: Nat, +w: Nat, +le: T.Le(h, h1), +up: T.Le(n1, A.pred(n)), +top: T.Le(g, Nat.mul(100n, m)), k: K_s(m, l, h, g, n, w, 0n)) -> K_s(m, l, h1, g, n1, w, 1n):
  match n:
    case 0n:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{100n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{100n, T.V{2n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, l, Nat.mul(1n, l)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{100n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Times{100n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.V{3n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, Nat.mul(1n, l), Nat.mul(l, 1n)], (top, (mul_up(l, Nat.add(n1, 1n), 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{1n}}, [T.Claim{T.V{0n}, T.K{0n}}], [n1], (up, Unit{}), {==})), (same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n)), Unit{}))), {==}) : T.Le(Nat.add(g, Nat.mul(l, Nat.add(n1, 1n))), Nat.add(Nat.mul(100n, m), Nat.mul(1n, l)))}, (one_mul(l), Unit{})), {==})}
    case 1n+(+n):
      match k:
        case Inl{+a}:
          Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{100n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.Times{100n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, T.Claim{T.V{1n}, T.V{4n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, l, Nat.mul(l, Nat.add(1n+n, 0n))], (a, (mul_up(l, Nat.add(n1, 1n), Nat.add(1n+n, 0n), near_one(n1, n, up)), Unit{})), {==})}
        case Inr{+a}:
          Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.V{4n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n1, 1n)))), Nat.mul(m, Nat.add(h1, Nat.add(w, 14n))), g, Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(1n+n, 0n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w, 14n)), A.add_le_add_r(h, h1, Nat.add(w, 14n), le)), (mul_up(m, Nat.add(459n, Nat.mul(2n, Nat.add(n1, 1n))), Nat.add(459n, Nat.mul(2n, Nat.add(1n+n, 0n))), T.lin(T.Claim{T.Plus{T.K{459n}, T.Times{2n, T.Plus{T.V{0n}, T.K{1n}}}}, T.Plus{T.K{459n}, T.Times{2n, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}], [n1, n], (near_one(n1, n, up), (near_one(n1, n, up), Unit{})), {==})), Unit{}))), {==})}

# The belt waits because both smelters are full.
def K_jam_s.if(b: Bool, +m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +full: T.Le(400n, h), +n10: T.Le(n, 10n),
  +e: {Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(100n, m), Nat.mul(8n, l))) == b : Bool}) -> K_s(m, l, h, g, n, w, 1n):
  match b:
    case True{}:
      Inl{e}
    case False{}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{27n, T.V{3n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{1n}}], [Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 1n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), g, m, Nat.mul(m, 414n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{27n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{94n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{481n, T.V{1n}}}, T.Claim{T.Times{414n, T.V{1n}}, T.V{3n}}], [Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 1n)))), m, g, Nat.mul(m, 414n), Nat.mul(m, 481n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{94n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{96n, T.V{1n}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 1n)))), m, g, Nat.mul(m, 481n), l], ({T.lin(T.Claim{T.Plus{T.Times{96n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Times{100n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.Times{3n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Times{2n, T.V{0n}}}, T.Claim{T.V{2n}, T.Times{2n, T.V{0n}}}], [m, g, l], ({T.lin(T.Claim{T.Plus{T.Times{100n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.Times{3n, T.V{2n}}}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{100n, T.V{0n}}, T.Times{8n, T.V{2n}}}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{11n, T.V{2n}}}], [m, g, l, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, 11n)], (A.succ_le_of_lt(Nat.add(Nat.mul(100n, m), Nat.mul(8n, l)), Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), A.lt_of_le_false(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(100n, m), Nat.mul(8n, l)), e)), (mul_up(l, Nat.add(n, 1n), 11n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{11n}}, [T.Claim{T.V{0n}, T.K{10n}}], [n], (n10, Unit{}), {==})), (same_l(Nat.mul(l, 11n), Nat.mul(11n, l), swap_mul(l, 11n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(100n, m), 1n), Nat.add(g, Nat.mul(3n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(96n, m), 1n), Nat.add(g, l))}, (hl, (mul_up(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 1n))), 481n, T.lin(T.Claim{T.Plus{T.K{459n}, T.Times{2n, T.Plus{T.V{0n}, T.K{1n}}}}, T.K{481n}}, [T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{0n}, T.K{10n}}], [n], (n10, (n10, Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 1n)))), Nat.mul(94n, m)), 1n), Nat.add(g, Nat.mul(m, 481n)))}, (same_l(Nat.mul(m, 481n), Nat.mul(481n, m), swap_mul(m, 481n)), (same_r(Nat.mul(m, 414n), Nat.mul(414n, m), swap_mul(m, 414n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 1n)))), Nat.mul(27n, m)), 1n), Nat.add(g, Nat.mul(m, 414n)))}, (mul_up(m, 414n, Nat.add(h, Nat.add(w, 14n)), T.lin(T.Claim{T.K{414n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}}, [T.Claim{T.K{400n}, T.V{0n}}], [h, w], (full, Unit{}), {==})), Unit{})), {==})}

def K_jam_s(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +full: T.Le(400n, h), +n10: T.Le(n, 10n)) -> K_s(m, l, h, g, n, w, 1n):
  K_jam_s.if(Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(100n, m), Nat.mul(8n, l))), m, l, h, g, n, w, hl, full, n10, {==})



# ---- The feed of a supply belt ----

def size_push(open: Bool, b: Pos, +c: M.Yes(can(open, b))) -> M.Both({size(pushed(b, 0)) == 1n+size(b) : Nat}, T.Le(size(b), 2n)):
  match open b:
    case True{} P0{}:
      ({==}, {==})
    case True{} P1{p}:
      ({==}, {==})
    case True{} P2{p, q}:
      ({==}, {==})
    case True{} P3{p, q, r}:
      is_clash(M.Both({3n == 4n : Nat}, T.Le(3n, 2n)), c)
    case False{} b:
      is_clash(M.Both({size(pushed(b, 0)) == 1n+size(b) : Nat}, T.Le(size(b), 2n)), c)

def mx_le.if(c: Bool, +a: Nat, +b: Nat, +k: Nat, +x: T.Le(a, k), +y: T.Le(b, k)) -> T.Le(pk_f(c, b, a), k):
  match c:
    case True{}:
      y
    case False{}:
      x

def mx_le(+a: Nat, +b: Nat, +k: Nat, +x: T.Le(a, k), +y: T.Le(b, k)) -> T.Le(mx_f(a, b), k):
  mx_le.if(Nat.is_le(a, b), a, b, k, x, y)

# An item leaves the backlog v. Its price a leaves the credit g, or what is left of g does.
def Paid(+a: Nat, +g: Nat, +u: Nat, +den: Nat) -> Data:
  Sigma<&2, &2, Nat, +h => M.Both(T.Le(Nat.mul(h, den), Nat.mul(a, u)), M.Both(T.Le(g, Nat.add(h, a)), Either<&2, &2, T.Le(Nat.add(h, a), g), T.Le(h, 0n)>))>

def times_add(+a: Nat, +b: Nat, +c: Nat) -> Same(Nat.mul(Nat.add(a, b), c), Nat.add(Nat.mul(a, c), Nat.mul(b, c))):
  (A.le_of_eq(Nat.mul(Nat.add(a, b), c), Nat.add(Nat.mul(a, c), Nat.mul(b, c)), A.add_mul(a, b, c)),
    A.le_of_eq(Nat.add(Nat.mul(a, c), Nat.mul(b, c)), Nat.mul(Nat.add(a, b), c), Equal.sym(Nat, Nat.mul(Nat.add(a, b), c), Nat.add(Nat.mul(a, c), Nat.mul(b, c)), A.add_mul(a, b, c))))

def pay_core(+a: Nat, +g: Nat, +h: Nat, +v: Nat, +u: Nat, +den: Nat, +hv: T.Le(v, Nat.add(den, u)), +hg: T.Le(Nat.add(h, a), g), +c: T.Le(Nat.mul(g, den), Nat.mul(a, v))) -> T.Le(Nat.mul(h, den), Nat.mul(a, u)):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{1n}}}], [Nat.mul(h, den), Nat.mul(a, u), Nat.mul(a, den), Nat.mul(a, v), Nat.mul(a, Nat.add(den, u))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.V{2n}}], [Nat.mul(h, den), Nat.mul(a, den), Nat.mul(a, v), Nat.mul(Nat.add(h, a), den), Nat.mul(g, den)], (same_r(Nat.mul(Nat.add(h, a), den), Nat.add(Nat.mul(h, den), Nat.mul(a, den)), times_add(h, a, den)), (A.mul_le_mul_r(Nat.add(h, a), g, den, hg), (c, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(h, den), Nat.mul(a, den)), Nat.mul(a, v))}, (mul_up(a, v, Nat.add(den, u), hv), (same_l(Nat.mul(a, Nat.add(den, u)), Nat.add(Nat.mul(a, den), Nat.mul(a, u)), split_mul(a, den, u)), Unit{}))), {==})

def pay.if(b: Bool, +a: Nat, +g: Nat, +v: Nat, +den: Nat, +e: {Nat.is_le(a, g) == b : Bool}, +hd: T.Le(den, v), +c: T.Le(Nat.mul(g, den), Nat.mul(a, v))) -> Paid(a, g, Nat.sub(v, den), den):
  match b:
    case True{}:
      +h = {Nat.sub(g, a) : Nat}
      +q = {A.add_sub_of_le(a, g, e) : {Nat.add(a, Nat.sub(g, a)) == g : Nat}}
      +up = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}], [h, a, g], (A.le_of_eq(Nat.add(a, h), g, q), Unit{}), {==}) : T.Le(Nat.add(h, a), g)}
      (h, (pay_core(a, g, h, v, Nat.sub(v, den), den, A.le_of_eq(v, Nat.add(den, Nat.sub(v, den)), Equal.sym(Nat, Nat.add(den, Nat.sub(v, den)), v, A.add_sub_of_le(den, v, hd))), up, c),
        (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [g, h, a], (A.le_of_eq(g, Nat.add(a, h), Equal.sym(Nat, Nat.add(a, h), g, q)), Unit{}), {==}), Inl{up})))
    case False{}:
      (0n, (A.zero_le(Nat.mul(a, Nat.sub(v, den))), (A.lt_le(g, a, A.lt_of_le_false(a, g, e)), Inr{{==}})))

def pay(+a: Nat, +g: Nat, +v: Nat, +den: Nat, +hd: T.Le(den, v), +c: T.Le(Nat.mul(g, den), Nat.mul(a, v))) -> Paid(a, g, Nat.sub(v, den), den):
  pay.if(Nat.is_le(a, g), a, g, v, den, {==}, hd, c)

def min_up(+p: Nat, +q: Nat, h: Either<&2, &2, {Nat.min(p, q) == p : Nat}, {Nat.min(p, q) == q : Nat}>) -> Either<&2, &2, {Nat.min(1n+p, 1n+q) == 1n+p : Nat}, {Nat.min(1n+p, 1n+q) == 1n+q : Nat}>:
  match h:
    case Inl{e}:
      Inl{Equal.cong(Nat, Nat, x => 1n+x, Nat.min(p, q), p, e)}
    case Inr{e}:
      Inr{Equal.cong(Nat, Nat, x => 1n+x, Nat.min(p, q), q, e)}

def min_is(+a: Nat, +b: Nat) -> Either<&2, &2, {Nat.min(a, b) == a : Nat}, {Nat.min(a, b) == b : Nat}>:
  match a b:
    case 0n b:
      Inl{{==}}
    case 1n+(+p) 0n:
      Inr{{==}}
    case 1n+(+p) 1n+(+q):
      min_up(p, q, min_is(p, q))

def under_min.of(+x: Nat, +a: Nat, +p: Nat, +q: Nat, +hp: T.Le(x, Nat.mul(a, p)), +hq: T.Le(x, Nat.mul(a, q)), h: Either<&2, &2, {Nat.min(p, q) == p : Nat}, {Nat.min(p, q) == q : Nat}>) ->
    T.Le(x, Nat.mul(a, Nat.min(p, q))):
  match h:
    case Inl{e}:
      %Equal.sym(Nat, Nat.min(p, q), p, e) : T.Le(x, Nat.mul(a, _))
      hp
    case Inr{e}:
      %Equal.sym(Nat, Nat.min(p, q), q, e) : T.Le(x, Nat.mul(a, _))
      hq

def and_true(a: Bool, b: Bool, +e: M.Yes(a && b)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case True{} True{}:
      ({==}, {==})
    case True{} False{}:
      is_clash(M.Both(M.Yes(True{}), M.Yes(False{})), e)
    case False{} b:
      is_clash(M.Both(M.Yes(False{}), M.Yes(b)), e)

def Was(c: Bool, a: Bool, b: Bool) -> Data:
  match c:
    case True{}:
      M.Both(M.Yes(a), M.Yes(b))
    case False{}:
      Unit

def was_ok(a: Bool, b: Bool) -> Was(a && b, a, b):
  match a b:
    case True{} True{}:
      ({==}, {==})
    case True{} False{}:
      Unit{}
    case False{} b:
      Unit{}

def Maybe_fresh(c: Bool, +e: Nat, +b: Pos, +lo: U32) -> Data:
  match c:
    case True{}:
      Fresh(len_f(e, b), b, lo)
    case False{}:
      Unit

def fresh_if(c: Bool, +e: Nat, +b: Pos, +lo: U32, +q: {can(U32.is_le(M.gap(), lo), b) == c : Bool}, +h: Belt_f(e, b, lo), +n: Ends(b, lo)) -> Maybe_fresh(c, e, b, lo):
  match c:
    case True{}:
      fresh_ok(U32.is_le(M.gap(), lo), b, e, lo, q, {==}, h, n)
    case False{}:
      Unit{}

def had(c: Bool, +y: M.Yes(c), +e: Nat, +b: Pos, +lo: U32, f: Maybe_fresh(c, e, b, lo)) -> Fresh(len_f(e, b), b, lo):
  match c:
    case True{}:
      f
    case False{}:
      is_clash(Fresh(len_f(e, b), b, lo), y)

def and_no(a: Bool, b: Bool, +e: M.No(a && b)) -> Either<&2, &2, M.No(a), M.No(b)>:
  match a b:
    case True{} True{}:
      is_clash(Either<&2, &2, M.No(True{}), M.No(True{})>, Equal.sym(Bool, True{}, False{}, e))
    case True{} False{}:
      Inr{{==}}
    case False{} b:
      Inl{{==}}

def idle_go(p: Nat, +k: Nat, +open: Bool, +unit: Nat, +v: Nat, +c: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>, +e: M.No(Nat.is_le(unit, v) && can(open, b))) ->
    {mfill.go(p, k, open, unit, Fd{v, c, b, n, todo}) == Fd{v, c, b, n, todo} : Fd}:
  match p:
    case 0n:
      {==}
    case 1n+(+p):
      %Equal.sym(Bool, Nat.is_le(unit, v) && can(open, b), False{}, e) : {mfill.go(p, k, open, unit, mfed(_, k, v, unit, c, b, n, todo)) == Fd{v, c, b, n, todo} : Fd}
      idle_go(p, k, open, unit, v, c, b, n, todo, e)

def low_credit.if(b: Bool, +a: Nat, +g: Nat, +v: Nat, +den: Nat, +e: {Nat.is_le(g, a) == b : Bool}, +hv: T.Le(1n+v, den), +c: T.Le(Nat.mul(g, den), Nat.mul(a, v))) -> T.Le(g, a):
  match b:
    case True{}:
      e
    case False{}:
      Empty.absurd(T.Le(g, a), T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}], [den, v], ({T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.V{1n}}], [den, Nat.mul(a, den), Nat.mul(g, den), Nat.mul(a, v)], (A.mul_le_mul_r(1n+a, g, den, A.succ_le_of_lt(a, g, A.lt_of_le_false(g, a, e))), (c, (mul_up(a, v, den, A.le_trans(v, 1n+v, den, A.le_succ(v), hv)), Unit{}))), {==}) : T.Le(den, 0n)}, (hv, Unit{})), {==})))

# A backlog of less than an item is a credit of no more than one.
def low_credit(+a: Nat, +g: Nat, +v: Nat, +den: Nat, +hv: T.Le(1n+v, den), +c: T.Le(Nat.mul(g, den), Nat.mul(a, v))) -> T.Le(g, a):
  low_credit.if(Nat.is_le(g, a), a, g, v, den, {==}, hv, c)

# A push: what holds before one, and after.
def Ripe_c(+m: Nat, +l: Nat, +g: Nat, +n: Nat) -> Data:
  Either<&2, &2, T.Le(n, 12n), M.Both(T.Le(13n, n), K1_c(m, l, g, n, 0n))>

def Put_c(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, f: Fd) -> Data:
  match f:
    case Fd{+v, count, +b, i, todo}:
      Sigma<&2, &2, Nat, +g => Sigma<&2, &2, Nat, +e => M.Both(T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(40n, m), v)), M.Both(Belt_f(e, b, lo), M.Both(T.Le(13n, len_f(e, b)),
        M.Both(T.Le(len_f(e, b), Nat.add(12n, Nat.mul(5n, size(b)))), M.Both(T.Le(Nat.add(g, Nat.mul(40n, m)), Nat.add(Nat.mul(200n, m), l)), M.Both(K1_c(m, l, g, len_f(e, b), 0n),
          T.Le(z, stock_c(m, Nat.add(s, size(b)), c, g))))))))>>

def k1_new_c(+m: Nat, +l: Nat, +g: Nat, +h: Nat, +n: Nat, +n1: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hg: T.Le(g, Nat.add(Nat.mul(200n, m), l)), +up: T.Le(n1, 5n+mx_f(n, 8n)), +low: T.Le(n1, 27n),
  r: Ripe_c(m, l, g, n), p: Either<&2, &2, T.Le(Nat.add(h, Nat.mul(40n, m)), g), T.Le(h, 0n)>) -> K1_c(m, l, h, n1, 0n):
  match r p:
    case r Inr{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{200n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{36n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{36n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{32n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{32n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{28n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{28n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{24n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{24n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{16n, T.V{2n}}, T.Times{19n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{16n, T.V{2n}}, T.Times{19n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{12n, T.V{2n}}, T.Times{21n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{12n, T.V{2n}}, T.Times{21n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{8n, T.V{2n}}, T.Times{23n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{8n, T.V{2n}}, T.Times{23n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{4n, T.V{2n}}, T.Times{25n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{4n, T.V{2n}}, T.Times{25n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{27n, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{27n, T.V{2n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{27n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), l, Nat.mul(l, 27n)], (z, (mul_up(l, Nat.add(n1, 0n), 27n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{27n}}, [T.Claim{T.V{0n}, T.K{27n}}], [n1], (low, Unit{}), {==})), (same_l(Nat.mul(l, 27n), Nat.mul(27n, l), swap_mul(l, 27n)), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.mul(27n, l))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(4n, m), Nat.mul(25n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(8n, m), Nat.mul(23n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(12n, m), Nat.mul(21n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(16n, m), Nat.mul(19n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(20n, m), Nat.mul(17n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(24n, m), Nat.mul(15n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(28n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(32n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(36n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})
    case Inl{+t} Inl{+q}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{200n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{178n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{178n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{174n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{174n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{170n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{170n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{166n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{166n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{162n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{162n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Times{160n, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{17n, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, 17n)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Times{160n, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{2n}}}, T.V{5n}}, T.Claim{T.V{5n}, T.Plus{T.Times{200n, T.V{2n}}, T.V{3n}}}, T.Claim{T.V{1n}, T.V{4n}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, 17n), g], (q, (hg, (mul_up(l, Nat.add(n1, 0n), 17n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{17n}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{12n}}], [n1, mx_f(n, 8n)], (up, (mx_le(n, 8n, 12n, t, {==}), Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.add(Nat.mul(160n, m), l), Nat.mul(l, 17n)))}, (same_l(Nat.mul(l, 17n), Nat.mul(17n, l), swap_mul(l, 17n)), (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(162n, m), Nat.mul(17n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(166n, m), Nat.mul(15n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(170n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(174n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(178n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})
    case Inr{(+t1, +t2)} Inl{+q}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{200n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{168n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{168n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{164n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{164n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{160n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{160n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.Plus{T.Times{160n, T.V{2n}}, T.Times{8n, T.V{3n}}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.V{6n}, T.Times{5n, T.V{3n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), Nat.mul(l, 5n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{160n, T.V{3n}}, T.Times{8n, T.V{4n}}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{3n}}}, T.V{6n}}, T.Claim{T.Plus{T.V{6n}, T.V{2n}}, T.Plus{T.Times{200n, T.V{3n}}, T.Times{8n, T.V{4n}}}}, T.Claim{T.V{1n}, T.V{5n}}], [h, Nat.mul(l, Nat.add(n1, 0n)), Nat.mul(l, Nat.add(n, 0n)), m, l, Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), g], (q, (t2, (mul_up(l, Nat.add(n1, 0n), Nat.add(Nat.add(n, 0n), 5n), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{5n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{2n}}}, T.Claim{T.V{2n}, T.V{1n}}], [n1, n, mx_f(n, 8n)], (up, (mx_le(n, 8n, n, A.le_refl(n), A.le_trans(8n, 13n, n, {==}, t1)), Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.mul(l, Nat.add(n, 0n))), Nat.add(Nat.add(Nat.mul(160n, m), Nat.mul(8n, l)), Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n))))}, (same_l(Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), Nat.add(Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, 5n)), split_mul(l, Nat.add(n, 0n), 5n)), (same_l(Nat.mul(l, 5n), Nat.mul(5n, l), swap_mul(l, 5n)), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(160n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(164n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(168n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})

def paid_top_c(+m: Nat, +l: Nat, +g: Nat, +h: Nat, +hg: T.Le(g, Nat.add(Nat.mul(200n, m), l)), p: Either<&2, &2, T.Le(Nat.add(h, Nat.mul(40n, m)), g), T.Le(h, 0n)>) ->
    T.Le(Nat.add(h, Nat.mul(40n, m)), Nat.add(Nat.mul(200n, m), l)):
  match p:
    case Inl{+q}:
      A.le_trans(Nat.add(h, Nat.mul(40n, m)), g, Nat.add(Nat.mul(200n, m), l), q, hg)
    case Inr{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{1n}}}, T.Plus{T.Times{200n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [h, m, l], (z, Unit{}), {==})

# An item more on the belt is worth what the credit paid.
def worth_c(+m: Nat, +s: Nat, +n: Nat, +c: Nat, +g: Nat, +h: Nat, +z: Nat, +hz: T.Le(z, stock_c(m, Nat.add(s, n), c, g)), +hg: T.Le(g, Nat.add(h, Nat.mul(40n, m)))) -> T.Le(z, stock_c(m, Nat.add(s, 1n+n), c, h)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{1n}}], [z, Nat.mul(m, held_c(Nat.add(s, 1n+n), c)), h, Nat.mul(m, held_c(Nat.add(s, n), c)), Nat.mul(m, 40n), Nat.mul(m, Nat.add(held_c(Nat.add(s, n), c), 40n))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.Times{40n, T.V{5n}}}}, T.Claim{T.Times{40n, T.V{5n}}, T.V{3n}}], [z, h, Nat.mul(m, held_c(Nat.add(s, n), c)), Nat.mul(m, 40n), g, m], (hz, (hg, (same_r(Nat.mul(m, 40n), Nat.mul(40n, m), swap_mul(m, 40n)), Unit{}))), {==}) : T.Le(z, Nat.add(Nat.add(h, Nat.mul(m, held_c(Nat.add(s, n), c))), Nat.mul(m, 40n)))}, (same_r(Nat.mul(m, Nat.add(held_c(Nat.add(s, n), c), 40n)), Nat.add(Nat.mul(m, held_c(Nat.add(s, n), c)), Nat.mul(m, 40n)), split_mul(m, held_c(Nat.add(s, n), c), 40n)), (mul_up(m, Nat.add(held_c(Nat.add(s, n), c), 40n), held_c(Nat.add(s, 1n+n), c), T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.K{40n}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.V{2n}}}, [], [s, n, c], Unit{}, {==})), Unit{}))), {==})

def put_on_c.at(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +v: Nat, +count: Nat, +b: Pos, +todo: +List<Nat>, +g: Nat, +e: Nat, +open: Bool,
  +hl: T.Le(l, Nat.mul(2n, m)), +can_: M.Yes(can(open, b)), +hd: T.Le(den, v), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(40n, m), v)), +hb: Belt_f(e, b, lo),
  +ht: T.Le(len_f(e, b), Nat.add(12n, Nat.mul(5n, size(b)))), +hg: T.Le(g, Nat.add(Nat.mul(200n, m), l)), +hr: Ripe_c(m, l, g, len_f(e, b)), +hz: T.Le(z, stock_c(m, Nat.add(s, size(b)), c, g)),
  +pd0: Paid(Nat.mul(40n, m), g, Nat.sub(v, den), den), +nw0: Newer(len_f(e, b), pushed(b, 0), lo), +sz0: M.Both({size(pushed(b, 0)) == 1n+size(b) : Nat}, T.Le(size(b), 2n))) ->
    Put_c(m, l, den, s, c, lo, z, Fd{Nat.sub(v, den), count, pushed(b, 0), 0n, todo}):
  (+h, pd) = pd0
  (+p1, pe) = pd
  (+p2, +p3) = pe
  (+e1, nw) = nw0
  (+n1, nx) = nw
  (+n2, +n3) = nx
  (+sz, +s2) = sz0
  +t1 = {T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{2n}}}, T.Claim{T.V{2n}, T.Plus{T.K{12n}, T.Times{5n, T.V{1n}}}}], [len_f(e1, pushed(b, 0)), size(b), mx_f(len_f(e, b), 8n)], (n3, (mx_le(len_f(e, b), 8n, Nat.add(12n, Nat.mul(5n, size(b))), ht, T.lin(T.Claim{T.K{8n}, T.Plus{T.K{12n}, T.Times{5n, T.V{0n}}}}, [], [size(b)], Unit{}, {==})), Unit{})), {==}) : T.Le(len_f(e1, pushed(b, 0)), Nat.add(12n, Nat.mul(5n, 1n+size(b))))}
  (h, (e1, (p1, (n1, (n2, (
    (%Equal.sym(Nat, size(pushed(b, 0)), 1n+size(b), sz) : T.Le(len_f(e1, pushed(b, 0)), Nat.add(12n, Nat.mul(5n, _)))
      t1),
    (paid_top_c(m, l, g, h, hg, p3), (
      k1_new_c(m, l, g, h, len_f(e, b), len_f(e1, pushed(b, 0)), hl, hg, n3, T.lin(T.Claim{T.V{0n}, T.K{27n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{25n}}}, T.Claim{T.V{1n}, T.K{2n}}], [len_f(e1, pushed(b, 0)), size(b)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{25n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{3n, T.V{1n}}, T.K{21n}}}, T.Claim{T.V{1n}, T.K{2n}}, T.Claim{T.V{1n}, T.K{2n}}], [len_f(e1, pushed(b, 0)), size(b)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{3n, T.V{1n}}, T.K{21n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}, T.Claim{T.V{1n}, T.K{2n}}, T.Claim{T.V{1n}, T.K{2n}}], [len_f(e1, pushed(b, 0)), size(b)], (t1, (s2, (s2, Unit{}))), {==}) : T.Le(len_f(e1, pushed(b, 0)), Nat.add(Nat.mul(3n, size(b)), 21n))}, (s2, (s2, Unit{}))), {==}) : T.Le(len_f(e1, pushed(b, 0)), Nat.add(size(b), 25n))}, (s2, Unit{})), {==}), hr, p3),
      (%Equal.sym(Nat, size(pushed(b, 0)), 1n+size(b), sz) : T.Le(z, stock_c(m, Nat.add(s, _), c, h))
        worth_c(m, s, size(b), c, g, h, z, hz, p2))))))))))

def put_on_c(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +v: Nat, +count: Nat, +b: Pos, +todo: +List<Nat>, +g: Nat, +e: Nat, +open: Bool,
  +hl: T.Le(l, Nat.mul(2n, m)), +can_: M.Yes(can(open, b)), +hd: T.Le(den, v), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(40n, m), v)), +hb: Belt_f(e, b, lo),
  +ht: T.Le(len_f(e, b), Nat.add(12n, Nat.mul(5n, size(b)))), +hg: T.Le(g, Nat.add(Nat.mul(200n, m), l)), +hr: Ripe_c(m, l, g, len_f(e, b)), +hz: T.Le(z, stock_c(m, Nat.add(s, size(b)), c, g))) ->
    Put_c(m, l, den, s, c, lo, z, Fd{Nat.sub(v, den), count, pushed(b, 0), 0n, todo}):
  put_on_c.at(m, l, den, s, c, lo, z, v, count, b, todo, g, e, open, hl, can_, hd, hc, hb, ht, hg, hr, hz,
    pay(Nat.mul(40n, m), g, v, den, hd, hc), newer_ok(open, b, e, lo, can_, hb), size_push(open, b, can_))

def round_c(cond: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +k: Nat, +open: Bool, +v: Nat, +count: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>,
  +e: {(Nat.is_le(den, v) && can(open, b)) == cond : Bool}, +hl: T.Le(l, Nat.mul(2n, m)), +h: Put_c(m, l, den, s, c, lo, z, Fd{v, count, b, i, todo}), +was: Was(cond, Nat.is_le(den, v), can(open, b))) ->
    Put_c(m, l, den, s, c, lo, z, mfed(cond, k, v, den, count, b, i, todo)):
  match cond:
    case True{}:
      (+g, h1) = h
      (+d, h2) = h1
      (+a1, h3) = h2
      (+a2, h4) = h3
      (+a3, h5) = h4
      (+a4, h6) = h5
      (+a5, h7) = h6
      (+a6, +a7) = h7
      (+hd, +hc) = was
      put_on_c(m, l, den, s, c, lo, z, v, 1n+count, b, M.wake(Nat.is_eq(i, 60n), k, todo), g, d, open, hl, hc, hd, a1, a2, a4,
        T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{2n}}}], [g, Nat.mul(200n, m), l, Nat.mul(40n, m)], (a5, Unit{}), {==}), Inr{(a3, a6)}, a7)
    case False{}:
      h

def rounds_c(r: Nat, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +k: Nat, +open: Bool, +hl: T.Le(l, Nat.mul(2n, m)), f: Fd, +h: Put_c(m, l, den, s, c, lo, z, f)) ->
    Put_c(m, l, den, s, c, lo, z, mfill.go(r, k, open, den, f)):
  match r f:
    case 0n f:
      h
    case 1n+(+p) Fd{+v, +count, +b, +i, +todo}:
      rounds_c(p, m, l, den, s, c, lo, z, k, open, hl, mfed(Nat.is_le(den, v) && can(open, b), k, v, den, count, b, i, todo),
        round_c(Nat.is_le(den, v) && can(open, b), m, l, den, s, c, lo, z, k, open, v, count, b, i, todo, {==}, hl, h, was_ok(Nat.is_le(den, v), can(open, b))))

# After the feed: the credit, the belt and the two halves of the invariant.
def Fed_c(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, f: Fd) -> Data:
  match f:
    case Fd{+v, count, +b, i, todo}:
      Sigma<&2, &2, Nat, +g => Sigma<&2, &2, Nat, +e => M.Both(T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(40n, m), v)), M.Both(Belt_f(e, b, lo), M.Both(T.Le(g, Nat.mul(200n, m)),
        M.Both(K_c(m, l, held_c(Nat.add(s, size(b)), c), g, len_f(e, b), 0n, 0n), Kept_c(m, l, z, held_c(Nat.add(s, size(b)), c), g, 0n)))))>>

# At most five items of backlog are kept: a credit of five items fits.
def cut_c(+m: Nat, +g: Nat, +v: Nat, +den: Nat, +hg: T.Le(g, Nat.mul(200n, m)), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(40n, m), v))) -> T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(40n, m), Nat.min(v, Nat.mul(5n, den)))):
  +a = {Nat.mul(40n, m) : Nat}
  under_min.of(Nat.mul(g, den), a, v, Nat.mul(5n, den), hc,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [Nat.mul(g, den), Nat.mul(a, Nat.mul(5n, den)), Nat.mul(Nat.mul(a, 5n), den)], (A.mul_le_mul_r(g, Nat.mul(a, 5n), den, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Times{200n, T.V{2n}}}, T.Claim{T.Times{5n, T.Times{40n, T.V{2n}}}, T.V{1n}}], [g, Nat.mul(a, 5n), m], (hg, (same_r(Nat.mul(a, 5n), Nat.mul(5n, a), swap_mul(a, 5n)), Unit{})), {==})), (A.le_of_eq(Nat.mul(Nat.mul(a, 5n), den), Nat.mul(a, Nat.mul(5n, den)), A.mul_assoc(a, 5n, den)), Unit{})), {==}),
    min_is(v, Nat.mul(5n, den)))

def plus_0_c(+m: Nat, +h: Nat, +g: Nat, +z: Nat, +l: Nat, +e: T.Le(Nat.add(z, l), Nat.add(Nat.mul(m, h), g))) -> Kept_c(m, l, z, h, g, 0n):
  Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.V{4n}, T.V{2n}}], [z, l, Nat.mul(m, Nat.add(h, 0n)), g, Nat.mul(m, h)], (e, (mul_up(m, h, Nat.add(h, 0n), A.le_add_r(h, 0n)), Unit{})), {==})}

def capped_c(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +hl: T.Le(l, Nat.mul(2n, m)), f: Fd, +h: Put_c(m, l, den, s, c, lo, Nat.add(z, l), f)) -> Fed_c(m, l, den, s, c, lo, z, mcap(den, f)):
  match f:
    case Fd{+v, +count, +b, +i, +todo}:
      (+g, h1) = h
      (+d, h2) = h1
      (+a1, h3) = h2
      (+a2, h4) = h3
      (a3, h5) = h4
      (a4, h6) = h5
      (+a5, h7) = h6
      (+a6, +a7) = h7
      +top = {T.lin(T.Claim{T.V{0n}, T.Times{200n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{1n}}}, T.Plus{T.Times{200n, T.V{1n}}, T.V{2n}}}, T.Claim{T.V{2n}, T.Times{2n, T.V{1n}}}], [g, m, l], (a5, (hl, Unit{})), {==}) : T.Le(g, Nat.mul(200n, m))}
      (g, (d, (cut_c(m, g, v, den, top, a1), (a2, (top, (Inl{a6}, plus_0_c(m, held_c(Nat.add(s, size(b)), c), g, z, l, a7)))))))

# Nothing was put on the belt.
def K_wait_c(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +g1: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, 2n), +up: T.Le(g1, Nat.add(g, l)), +more: T.Le(g, g1), k: K_c(m, l, h, g, n, w, 1n)) -> K_c(m, l, h, g1, n, 0n, 0n):
  match k:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{200n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.Plus{T.Times{200n, T.V{2n}}, T.Times{9n, T.V{3n}}}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.V{4n}}, T.Claim{T.Times{1n, T.V{3n}}, T.V{6n}}], [g1, Nat.mul(l, Nat.add(n, 0n)), m, l, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, n), Nat.mul(l, 1n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{200n, T.V{3n}}, T.Times{9n, T.V{4n}}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{6n}, T.V{2n}}, T.Plus{T.Times{200n, T.V{3n}}, T.Times{8n, T.V{4n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{6n}, T.V{4n}}}, T.Claim{T.V{1n}, T.V{5n}}], [g1, Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, Nat.add(n, 1n)), m, l, Nat.mul(l, n), g], (a, (up, (mul_up(l, Nat.add(n, 0n), n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{0n}}, [], [n], Unit{}, {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(g1, Nat.mul(l, Nat.add(n, 0n))), Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.add(Nat.mul(200n, m), Nat.mul(9n, l)), Nat.mul(l, n)))}, (same_r(Nat.mul(l, Nat.add(n, 1n)), Nat.add(Nat.mul(l, n), Nat.mul(l, 1n)), split_mul(l, n, 1n)), (same_r(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n)), Unit{}))), {==})}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{3n}}}], [Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 0n)))), Nat.mul(m, Nat.add(h, Nat.add(0n, 14n))), g1, Nat.mul(m, 2n), Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 2n))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}], [Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 0n)))), Nat.mul(m, 2n), g1, Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 2n)), Nat.mul(m, Nat.add(Nat.add(799n, Nat.mul(2n, Nat.add(n, 0n))), 2n)), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(Nat.add(799n, Nat.mul(2n, Nat.add(n, 0n))), 2n)), g1, Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 1n)))), g], (a, (more, (mul_up(m, Nat.add(Nat.add(799n, Nat.mul(2n, Nat.add(n, 0n))), 2n), Nat.add(799n, Nat.mul(2n, Nat.add(n, 1n))), T.lin(T.Claim{T.Plus{T.Plus{T.K{799n}, T.Times{2n, T.Plus{T.V{0n}, T.K{0n}}}}, T.K{2n}}, T.Plus{T.K{799n}, T.Times{2n, T.Plus{T.V{0n}, T.K{1n}}}}}, [], [n], Unit{}, {==})), Unit{}))), {==}) : T.Le(Nat.mul(m, Nat.add(Nat.add(799n, Nat.mul(2n, Nat.add(n, 0n))), 2n)), Nat.add(g1, Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))))}, (mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(Nat.add(h, Nat.add(0n, 14n)), 2n), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.K{14n}}}, T.K{2n}}}, [T.Claim{T.V{1n}, T.K{2n}}], [h, w], (hw, Unit{}), {==})), (same_r(Nat.mul(m, Nat.add(Nat.add(799n, Nat.mul(2n, Nat.add(n, 0n))), 2n)), Nat.add(Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 0n)))), Nat.mul(m, 2n)), split_mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 0n))), 2n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 0n)))), Nat.mul(m, 2n)), Nat.add(g1, Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 2n))))}, (same_l(Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 2n)), Nat.add(Nat.mul(m, Nat.add(h, Nat.add(0n, 14n))), Nat.mul(m, 2n)), split_mul(m, Nat.add(h, Nat.add(0n, 14n)), 2n)), Unit{})), {==})}

# The credit runs over only when there is plenty.
def Over_c(+m: Nat, +l: Nat, +h: Nat, +g: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(g, l), Nat.mul(200n, m)), T.Le(Nat.mul(m, 801n), Nat.add(Nat.mul(m, h), g))>

def over_c(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, 2n), +far: T.Le(8n, n), k: K_c(m, l, h, g, n, w, 1n)) -> Over_c(m, l, h, g):
  match k:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{200n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Times{200n, T.V{2n}}, T.Times{8n, T.V{1n}}}}, T.Claim{T.V{4n}, T.V{3n}}, T.Claim{T.Times{9n, T.V{1n}}, T.V{4n}}], [g, l, m, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, 9n)], (a, (mul_up(l, 9n, Nat.add(n, 1n), T.lin(T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.K{1n}}}, [T.Claim{T.K{8n}, T.V{0n}}], [n], (far, Unit{}), {==})), (same_r(Nat.mul(l, 9n), Nat.mul(9n, l), swap_mul(l, 9n)), Unit{}))), {==})}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.V{3n}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{5n}}}], [Nat.mul(m, 801n), Nat.mul(m, h), g, Nat.mul(m, Nat.add(801n, 16n)), Nat.mul(m, Nat.add(h, 16n)), Nat.mul(m, 16n)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{4n}, T.V{2n}}], [Nat.mul(m, Nat.add(801n, 16n)), g, Nat.mul(m, Nat.add(h, 16n)), Nat.mul(m, Nat.add(799n, Nat.mul(2n, Nat.add(n, 1n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (mul_up(m, Nat.add(801n, 16n), Nat.add(799n, Nat.mul(2n, Nat.add(n, 1n))), T.lin(T.Claim{T.Plus{T.K{801n}, T.K{16n}}, T.Plus{T.K{799n}, T.Times{2n, T.Plus{T.V{0n}, T.K{1n}}}}}, [T.Claim{T.K{8n}, T.V{0n}}, T.Claim{T.K{8n}, T.V{0n}}], [n], (far, (far, Unit{})), {==})), (mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h, 16n), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.V{0n}, T.K{16n}}}, [T.Claim{T.V{1n}, T.K{2n}}], [h, w], (hw, Unit{}), {==})), Unit{}))), {==}) : T.Le(Nat.mul(m, Nat.add(801n, 16n)), Nat.add(g, Nat.mul(m, Nat.add(h, 16n))))}, (same_r(Nat.mul(m, Nat.add(801n, 16n)), Nat.add(Nat.mul(m, 801n), Nat.mul(m, 16n)), split_mul(m, 801n, 16n)), (same_l(Nat.mul(m, Nat.add(h, 16n)), Nat.add(Nat.mul(m, h), Nat.mul(m, 16n)), split_mul(m, h, 16n)), Unit{}))), {==})}

def spill_c.if(b: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +v: Nat, +count: Nat, +b1: Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 2n),
  +q: {Nat.is_le(Nat.add(g, l), Nat.mul(200n, m)) == b : Bool}, +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(40n, m), v)), +hb: Belt_f(e, b1, lo), +hg: T.Le(g, Nat.mul(200n, m)),
  +k: K_c(m, l, held_c(Nat.add(s, size(b1)), c), g, len_f(e, b1), w, 1n), o: Over_c(m, l, held_c(Nat.add(s, size(b1)), c), g)) ->
    Fed_c(m, l, den, s, c, lo, stock_c(m, Nat.add(s, size(b1)), c, g), mcap(den, Fd{v, count, b1, i, todo})):
  match b o:
    case True{} o:
      (Nat.add(g, l), (e, (cut_c(m, Nat.add(g, l), v, den, q, hc), (hb, (q, (K_wait_c(m, l, held_c(Nat.add(s, size(b1)), c), g, Nat.add(g, l), len_f(e, b1), w, hw, A.le_refl(Nat.add(g, l)), A.le_add_r(g, l), k),
        plus_0_c(m, held_c(Nat.add(s, size(b1)), c), Nat.add(g, l), stock_c(m, Nat.add(s, size(b1)), c, g), l,
          T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [Nat.mul(m, held_c(Nat.add(s, size(b1)), c)), g, l], Unit{}, {==}))))))))
    case False{} Inl{+no}:
      is_clash(Fed_c(m, l, den, s, c, lo, stock_c(m, Nat.add(s, size(b1)), c, g), mcap(den, Fd{v, count, b1, i, todo})),
        Equal.trans(Bool, False{}, Nat.is_le(Nat.add(g, l), Nat.mul(200n, m)), True{}, Equal.sym(Bool, Nat.is_le(Nat.add(g, l), Nat.mul(200n, m)), False{}, q), no))
    case False{} Inr{+big}:
      +top = {Nat.mul(200n, m) : Nat}
      +lt = {A.lt_le(top, Nat.add(g, l), A.lt_of_le_false(Nat.add(g, l), top, q)) : T.Le(top, Nat.add(g, l))}
      (top, (e, (cut_c(m, top, v, den, A.le_refl(top), A.le_trans(Nat.mul(top, den), Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(40n, m), v), A.mul_le_mul_r(top, Nat.add(g, l), den, lt), hc)), (hb, (A.le_refl(top),
        (K_wait_c(m, l, held_c(Nat.add(s, size(b1)), c), g, top, len_f(e, b1), w, hw, lt, hg, k),
        Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.mul(m, 801n), Nat.mul(m, Nat.add(held_c(Nat.add(s, size(b1)), c), 0n)), top, Nat.mul(m, held_c(Nat.add(s, size(b1)), c)), g], (big, (hg, (mul_up(m, held_c(Nat.add(s, size(b1)), c), Nat.add(held_c(Nat.add(s, size(b1)), c), 0n), A.le_add_r(held_c(Nat.add(s, size(b1)), c), 0n)), Unit{}))), {==})}))))))

def why_c(+m: Nat, +l: Nat, +den: Nat, +v: Nat, +g: Nat, +h: Nat, +e: Nat, +b: Pos, +lo: U32, +w: Nat, +hw: T.Le(w, 2n), +hb: Belt_f(e, b, lo), +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(40n, m), v)),
  +k: K_c(m, l, h, g, len_f(e, b), w, 1n), n: Either<&2, &2, M.No(Nat.is_le(den, v)), M.No(can(U32.is_le(M.gap(), lo), b))>) -> Over_c(m, l, h, g):
  match n:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.V{0n}, T.Times{200n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{40n, T.V{1n}}}], [Nat.add(g, l), m], (low_credit(Nat.mul(40n, m), Nat.add(g, l), v, den, A.succ_le_of_lt(v, den, A.lt_of_le_false(den, v, a)), hc), Unit{}), {==})}
    case Inr{+a}:
      over_c(m, l, h, g, len_f(e, b), w, hw, shut_ok(U32.is_le(M.gap(), lo), b, e, lo, a, {==}, hb), k)

def first_c(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +v: Nat, +b: Pos, +todo: +List<Nat>, +g: Nat, +open: Bool, +hl: T.Le(l, Nat.mul(2n, m)), +cn: M.Yes(can(open, b)), +hd: T.Le(den, v),
  +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(40n, m), v)), +hg: T.Le(g, Nat.mul(200n, m)), +t: Nat, +f: Fresh(t, b, lo)) ->
    Put_c(m, l, den, s, c, lo, Nat.add(stock_c(m, Nat.add(s, size(b)), c, g), l), Fd{Nat.sub(v, den), 1n, pushed(b, 0), 0n, todo}):
  (+d, f1) = f
  (+nb, f2) = f1
  (f3, +n12) = f2
  put_on_c(m, l, den, s, c, lo, Nat.add(stock_c(m, Nat.add(s, size(b)), c, g), l), v, 1n, b, todo, Nat.add(g, l), d, open, hl, cn, hd, hc, nb,
    T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.Times{5n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{12n}}], [len_f(d, b), size(b)], (n12, Unit{}), {==}), A.add_le_add_r(g, Nat.mul(200n, m), l, hg), Inl{n12},
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [Nat.mul(m, held_c(Nat.add(s, size(b)), c)), g, l], Unit{}, {==}))

def feed_c.if(cond: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +v: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 2n), +hl: T.Le(l, Nat.mul(2n, m)),
  +q: {(Nat.is_le(den, v) && can(U32.is_le(M.gap(), lo), b)) == cond : Bool}, +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(40n, m), v)), +hb: Belt_f(e, b, lo), +he: Ends(b, lo), +hg: T.Le(g, Nat.mul(200n, m)),
  +kk: K_c(m, l, held_c(Nat.add(s, size(b)), c), g, len_f(e, b), w, 1n), +was: Was(cond, Nat.is_le(den, v), can(U32.is_le(M.gap(), lo), b)), +fr: Maybe_fresh(can(U32.is_le(M.gap(), lo), b), e, b, lo)) ->
    Fed_c(m, l, den, s, c, lo, stock_c(m, Nat.add(s, size(b)), c, g), mcap(den, mfill.go(5n, k, U32.is_le(M.gap(), lo), den, mfed(cond, k, v, den, 0n, b, i, todo)))):
  match cond:
    case True{}:
      (+hd, +cn) = was
      +z = {stock_c(m, Nat.add(s, size(b)), c, g) : Nat}
      capped_c(m, l, den, s, c, lo, z, hl, mfill.go(5n, k, U32.is_le(M.gap(), lo), den, Fd{Nat.sub(v, den), 1n, pushed(b, 0), 0n, M.wake(Nat.is_eq(i, 60n), k, todo)}),
        rounds_c(5n, m, l, den, s, c, lo, Nat.add(z, l), k, U32.is_le(M.gap(), lo), hl, Fd{Nat.sub(v, den), 1n, pushed(b, 0), 0n, M.wake(Nat.is_eq(i, 60n), k, todo)},
          first_c(m, l, den, s, c, lo, v, b, M.wake(Nat.is_eq(i, 60n), k, todo), g, U32.is_le(M.gap(), lo), hl, cn, hd, hc, hg, len_f(e, b), had(can(U32.is_le(M.gap(), lo), b), cn, e, b, lo, fr))))
    case False{}:
      %Equal.sym(Fd, mfill.go(5n, k, U32.is_le(M.gap(), lo), den, Fd{v, 0n, b, i, todo}), Fd{v, 0n, b, i, todo}, idle_go(5n, k, U32.is_le(M.gap(), lo), den, v, 0n, b, i, todo, q)) :
        Fed_c(m, l, den, s, c, lo, stock_c(m, Nat.add(s, size(b)), c, g), mcap(den, _))
      spill_c.if(Nat.is_le(Nat.add(g, l), Nat.mul(200n, m)), m, l, den, s, c, lo, v, 0n, b, i, todo, g, e, w, hw, {==}, hc, hb, hg, kk,
        why_c(m, l, den, v, g, held_c(Nat.add(s, size(b)), c), e, b, lo, w, hw, hb, hc, kk, and_no(Nat.is_le(den, v), can(U32.is_le(M.gap(), lo), b), q)))

# num / den items a tick come in, worth at least l.
def feed_c(+m: Nat, +l: Nat, +num: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +v: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 2n), +hl: T.Le(l, Nat.mul(2n, m)),
  +use: T.Le(Nat.mul(l, den), Nat.mul(Nat.mul(40n, m), num)), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(40n, m), v)), +hb: Belt_f(e, b, lo), +he: Ends(b, lo), +hg: T.Le(g, Nat.mul(200n, m)),
  +kk: K_c(m, l, held_c(Nat.add(s, size(b)), c), g, len_f(e, b), w, 1n)) ->
    Fed_c(m, l, den, s, c, lo, stock_c(m, Nat.add(s, size(b)), c, g), mfill(k, U32.is_le(M.gap(), lo), num, den, v, b, i, todo)):
  +v1 = {Nat.add(num, v) : Nat}
  feed_c.if(Nat.is_le(den, v1) && can(U32.is_le(M.gap(), lo), b), m, l, den, s, c, lo, k, v1, b, i, todo, g, e, w, hw, hl, {==},
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}], [Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(40n, m), Nat.add(num, v)), Nat.mul(Nat.mul(40n, m), num), Nat.mul(Nat.mul(40n, m), v)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}], [Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(40n, m), num), Nat.mul(Nat.mul(40n, m), v), Nat.mul(l, den), Nat.mul(g, den)], (use, (hc, (same_l(Nat.mul(Nat.add(g, l), den), Nat.add(Nat.mul(g, den), Nat.mul(l, den)), times_add(g, l, den)), Unit{}))), {==}) : T.Le(Nat.mul(Nat.add(g, l), den), Nat.add(Nat.mul(Nat.mul(40n, m), num), Nat.mul(Nat.mul(40n, m), v)))}, (same_r(Nat.mul(Nat.mul(40n, m), Nat.add(num, v)), Nat.add(Nat.mul(Nat.mul(40n, m), num), Nat.mul(Nat.mul(40n, m), v)), split_mul(Nat.mul(40n, m), num, v)), Unit{})), {==}), hb, he, hg, kk,
    was_ok(Nat.is_le(den, v1), can(U32.is_le(M.gap(), lo), b)), fresh_if(can(U32.is_le(M.gap(), lo), b), e, b, lo, {==}, hb, he))

# A push: what holds before one, and after.
def Ripe_s(+m: Nat, +l: Nat, +g: Nat, +n: Nat) -> Data:
  Either<&2, &2, T.Le(n, 12n), M.Both(T.Le(13n, n), K1_s(m, l, g, n, 0n))>

def Put_s(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, f: Fd) -> Data:
  match f:
    case Fd{+v, count, +b, i, todo}:
      Sigma<&2, &2, Nat, +g => Sigma<&2, &2, Nat, +e => M.Both(T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(20n, m), v)), M.Both(Belt_f(e, b, lo), M.Both(T.Le(13n, len_f(e, b)),
        M.Both(T.Le(len_f(e, b), Nat.add(12n, Nat.mul(5n, size(b)))), M.Both(T.Le(Nat.add(g, Nat.mul(20n, m)), Nat.add(Nat.mul(100n, m), l)), M.Both(K1_s(m, l, g, len_f(e, b), 0n),
          T.Le(z, stock_s(m, Nat.add(s, size(b)), c, g))))))))>>

def k1_new_s(+m: Nat, +l: Nat, +g: Nat, +h: Nat, +n: Nat, +n1: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hg: T.Le(g, Nat.add(Nat.mul(100n, m), l)), +up: T.Le(n1, 5n+mx_f(n, 8n)), +low: T.Le(n1, 27n),
  r: Ripe_s(m, l, g, n), p: Either<&2, &2, T.Le(Nat.add(h, Nat.mul(20n, m)), g), T.Le(h, 0n)>) -> K1_s(m, l, h, n1, 0n):
  match r p:
    case r Inr{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{100n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{36n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{36n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{32n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{32n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{28n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{28n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{24n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{24n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{16n, T.V{2n}}, T.Times{19n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{16n, T.V{2n}}, T.Times{19n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{12n, T.V{2n}}, T.Times{21n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{12n, T.V{2n}}, T.Times{21n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{8n, T.V{2n}}, T.Times{23n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{8n, T.V{2n}}, T.Times{23n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{4n, T.V{2n}}, T.Times{25n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{4n, T.V{2n}}, T.Times{25n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{27n, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{27n, T.V{2n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{27n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), l, Nat.mul(l, 27n)], (z, (mul_up(l, Nat.add(n1, 0n), 27n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{27n}}, [T.Claim{T.V{0n}, T.K{27n}}], [n1], (low, Unit{}), {==})), (same_l(Nat.mul(l, 27n), Nat.mul(27n, l), swap_mul(l, 27n)), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.mul(27n, l))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(4n, m), Nat.mul(25n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(8n, m), Nat.mul(23n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(12n, m), Nat.mul(21n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(16n, m), Nat.mul(19n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(20n, m), Nat.mul(17n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(24n, m), Nat.mul(15n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(28n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(32n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(36n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})
    case Inl{+t} Inl{+q}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{100n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{98n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{98n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{94n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{94n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{86n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{86n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{82n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{82n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Times{80n, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{17n, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, 17n)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Times{80n, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{20n, T.V{2n}}}, T.V{5n}}, T.Claim{T.V{5n}, T.Plus{T.Times{100n, T.V{2n}}, T.V{3n}}}, T.Claim{T.V{1n}, T.V{4n}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, 17n), g], (q, (hg, (mul_up(l, Nat.add(n1, 0n), 17n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{17n}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{12n}}], [n1, mx_f(n, 8n)], (up, (mx_le(n, 8n, 12n, t, {==}), Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.add(Nat.mul(80n, m), l), Nat.mul(l, 17n)))}, (same_l(Nat.mul(l, 17n), Nat.mul(17n, l), swap_mul(l, 17n)), (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(82n, m), Nat.mul(17n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(86n, m), Nat.mul(15n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(90n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(94n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(98n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})
    case Inr{(+t1, +t2)} Inl{+q}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{100n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{88n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{88n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{84n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{84n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.Plus{T.Times{80n, T.V{2n}}, T.Times{8n, T.V{3n}}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.V{6n}, T.Times{5n, T.V{3n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), Nat.mul(l, 5n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{80n, T.V{3n}}, T.Times{8n, T.V{4n}}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{20n, T.V{3n}}}, T.V{6n}}, T.Claim{T.Plus{T.V{6n}, T.V{2n}}, T.Plus{T.Times{100n, T.V{3n}}, T.Times{8n, T.V{4n}}}}, T.Claim{T.V{1n}, T.V{5n}}], [h, Nat.mul(l, Nat.add(n1, 0n)), Nat.mul(l, Nat.add(n, 0n)), m, l, Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), g], (q, (t2, (mul_up(l, Nat.add(n1, 0n), Nat.add(Nat.add(n, 0n), 5n), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{5n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{2n}}}, T.Claim{T.V{2n}, T.V{1n}}], [n1, n, mx_f(n, 8n)], (up, (mx_le(n, 8n, n, A.le_refl(n), A.le_trans(8n, 13n, n, {==}, t1)), Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.mul(l, Nat.add(n, 0n))), Nat.add(Nat.add(Nat.mul(80n, m), Nat.mul(8n, l)), Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n))))}, (same_l(Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), Nat.add(Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, 5n)), split_mul(l, Nat.add(n, 0n), 5n)), (same_l(Nat.mul(l, 5n), Nat.mul(5n, l), swap_mul(l, 5n)), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(80n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(84n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(88n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})

def paid_top_s(+m: Nat, +l: Nat, +g: Nat, +h: Nat, +hg: T.Le(g, Nat.add(Nat.mul(100n, m), l)), p: Either<&2, &2, T.Le(Nat.add(h, Nat.mul(20n, m)), g), T.Le(h, 0n)>) ->
    T.Le(Nat.add(h, Nat.mul(20n, m)), Nat.add(Nat.mul(100n, m), l)):
  match p:
    case Inl{+q}:
      A.le_trans(Nat.add(h, Nat.mul(20n, m)), g, Nat.add(Nat.mul(100n, m), l), q, hg)
    case Inr{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{20n, T.V{1n}}}, T.Plus{T.Times{100n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [h, m, l], (z, Unit{}), {==})

# An item more on the belt is worth what the credit paid.
def worth_s(+m: Nat, +s: Nat, +n: Nat, +c: Nat, +g: Nat, +h: Nat, +z: Nat, +hz: T.Le(z, stock_s(m, Nat.add(s, n), c, g)), +hg: T.Le(g, Nat.add(h, Nat.mul(20n, m)))) -> T.Le(z, stock_s(m, Nat.add(s, 1n+n), c, h)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{1n}}], [z, Nat.mul(m, held_s(Nat.add(s, 1n+n), c)), h, Nat.mul(m, held_s(Nat.add(s, n), c)), Nat.mul(m, 20n), Nat.mul(m, Nat.add(held_s(Nat.add(s, n), c), 20n))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.Times{20n, T.V{5n}}}}, T.Claim{T.Times{20n, T.V{5n}}, T.V{3n}}], [z, h, Nat.mul(m, held_s(Nat.add(s, n), c)), Nat.mul(m, 20n), g, m], (hz, (hg, (same_r(Nat.mul(m, 20n), Nat.mul(20n, m), swap_mul(m, 20n)), Unit{}))), {==}) : T.Le(z, Nat.add(Nat.add(h, Nat.mul(m, held_s(Nat.add(s, n), c))), Nat.mul(m, 20n)))}, (same_r(Nat.mul(m, Nat.add(held_s(Nat.add(s, n), c), 20n)), Nat.add(Nat.mul(m, held_s(Nat.add(s, n), c)), Nat.mul(m, 20n)), split_mul(m, held_s(Nat.add(s, n), c), 20n)), (mul_up(m, Nat.add(held_s(Nat.add(s, n), c), 20n), held_s(Nat.add(s, 1n+n), c), T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.K{20n}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.V{2n}}}, [], [s, n, c], Unit{}, {==})), Unit{}))), {==})

def put_on_s.at(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +v: Nat, +count: Nat, +b: Pos, +todo: +List<Nat>, +g: Nat, +e: Nat, +open: Bool,
  +hl: T.Le(l, Nat.mul(2n, m)), +can_: M.Yes(can(open, b)), +hd: T.Le(den, v), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(20n, m), v)), +hb: Belt_f(e, b, lo),
  +ht: T.Le(len_f(e, b), Nat.add(12n, Nat.mul(5n, size(b)))), +hg: T.Le(g, Nat.add(Nat.mul(100n, m), l)), +hr: Ripe_s(m, l, g, len_f(e, b)), +hz: T.Le(z, stock_s(m, Nat.add(s, size(b)), c, g)),
  +pd0: Paid(Nat.mul(20n, m), g, Nat.sub(v, den), den), +nw0: Newer(len_f(e, b), pushed(b, 0), lo), +sz0: M.Both({size(pushed(b, 0)) == 1n+size(b) : Nat}, T.Le(size(b), 2n))) ->
    Put_s(m, l, den, s, c, lo, z, Fd{Nat.sub(v, den), count, pushed(b, 0), 0n, todo}):
  (+h, pd) = pd0
  (+p1, pe) = pd
  (+p2, +p3) = pe
  (+e1, nw) = nw0
  (+n1, nx) = nw
  (+n2, +n3) = nx
  (+sz, +s2) = sz0
  +t1 = {T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{2n}}}, T.Claim{T.V{2n}, T.Plus{T.K{12n}, T.Times{5n, T.V{1n}}}}], [len_f(e1, pushed(b, 0)), size(b), mx_f(len_f(e, b), 8n)], (n3, (mx_le(len_f(e, b), 8n, Nat.add(12n, Nat.mul(5n, size(b))), ht, T.lin(T.Claim{T.K{8n}, T.Plus{T.K{12n}, T.Times{5n, T.V{0n}}}}, [], [size(b)], Unit{}, {==})), Unit{})), {==}) : T.Le(len_f(e1, pushed(b, 0)), Nat.add(12n, Nat.mul(5n, 1n+size(b))))}
  (h, (e1, (p1, (n1, (n2, (
    (%Equal.sym(Nat, size(pushed(b, 0)), 1n+size(b), sz) : T.Le(len_f(e1, pushed(b, 0)), Nat.add(12n, Nat.mul(5n, _)))
      t1),
    (paid_top_s(m, l, g, h, hg, p3), (
      k1_new_s(m, l, g, h, len_f(e, b), len_f(e1, pushed(b, 0)), hl, hg, n3, T.lin(T.Claim{T.V{0n}, T.K{27n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{25n}}}, T.Claim{T.V{1n}, T.K{2n}}], [len_f(e1, pushed(b, 0)), size(b)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{25n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{3n, T.V{1n}}, T.K{21n}}}, T.Claim{T.V{1n}, T.K{2n}}, T.Claim{T.V{1n}, T.K{2n}}], [len_f(e1, pushed(b, 0)), size(b)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{3n, T.V{1n}}, T.K{21n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}, T.Claim{T.V{1n}, T.K{2n}}, T.Claim{T.V{1n}, T.K{2n}}], [len_f(e1, pushed(b, 0)), size(b)], (t1, (s2, (s2, Unit{}))), {==}) : T.Le(len_f(e1, pushed(b, 0)), Nat.add(Nat.mul(3n, size(b)), 21n))}, (s2, (s2, Unit{}))), {==}) : T.Le(len_f(e1, pushed(b, 0)), Nat.add(size(b), 25n))}, (s2, Unit{})), {==}), hr, p3),
      (%Equal.sym(Nat, size(pushed(b, 0)), 1n+size(b), sz) : T.Le(z, stock_s(m, Nat.add(s, _), c, h))
        worth_s(m, s, size(b), c, g, h, z, hz, p2))))))))))

def put_on_s(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +v: Nat, +count: Nat, +b: Pos, +todo: +List<Nat>, +g: Nat, +e: Nat, +open: Bool,
  +hl: T.Le(l, Nat.mul(2n, m)), +can_: M.Yes(can(open, b)), +hd: T.Le(den, v), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(20n, m), v)), +hb: Belt_f(e, b, lo),
  +ht: T.Le(len_f(e, b), Nat.add(12n, Nat.mul(5n, size(b)))), +hg: T.Le(g, Nat.add(Nat.mul(100n, m), l)), +hr: Ripe_s(m, l, g, len_f(e, b)), +hz: T.Le(z, stock_s(m, Nat.add(s, size(b)), c, g))) ->
    Put_s(m, l, den, s, c, lo, z, Fd{Nat.sub(v, den), count, pushed(b, 0), 0n, todo}):
  put_on_s.at(m, l, den, s, c, lo, z, v, count, b, todo, g, e, open, hl, can_, hd, hc, hb, ht, hg, hr, hz,
    pay(Nat.mul(20n, m), g, v, den, hd, hc), newer_ok(open, b, e, lo, can_, hb), size_push(open, b, can_))

def round_s(cond: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +k: Nat, +open: Bool, +v: Nat, +count: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>,
  +e: {(Nat.is_le(den, v) && can(open, b)) == cond : Bool}, +hl: T.Le(l, Nat.mul(2n, m)), +h: Put_s(m, l, den, s, c, lo, z, Fd{v, count, b, i, todo}), +was: Was(cond, Nat.is_le(den, v), can(open, b))) ->
    Put_s(m, l, den, s, c, lo, z, mfed(cond, k, v, den, count, b, i, todo)):
  match cond:
    case True{}:
      (+g, h1) = h
      (+d, h2) = h1
      (+a1, h3) = h2
      (+a2, h4) = h3
      (+a3, h5) = h4
      (+a4, h6) = h5
      (+a5, h7) = h6
      (+a6, +a7) = h7
      (+hd, +hc) = was
      put_on_s(m, l, den, s, c, lo, z, v, 1n+count, b, M.wake(Nat.is_eq(i, 60n), k, todo), g, d, open, hl, hc, hd, a1, a2, a4,
        T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{2n}}}], [g, Nat.mul(100n, m), l, Nat.mul(20n, m)], (a5, Unit{}), {==}), Inr{(a3, a6)}, a7)
    case False{}:
      h

def rounds_s(r: Nat, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +k: Nat, +open: Bool, +hl: T.Le(l, Nat.mul(2n, m)), f: Fd, +h: Put_s(m, l, den, s, c, lo, z, f)) ->
    Put_s(m, l, den, s, c, lo, z, mfill.go(r, k, open, den, f)):
  match r f:
    case 0n f:
      h
    case 1n+(+p) Fd{+v, +count, +b, +i, +todo}:
      rounds_s(p, m, l, den, s, c, lo, z, k, open, hl, mfed(Nat.is_le(den, v) && can(open, b), k, v, den, count, b, i, todo),
        round_s(Nat.is_le(den, v) && can(open, b), m, l, den, s, c, lo, z, k, open, v, count, b, i, todo, {==}, hl, h, was_ok(Nat.is_le(den, v), can(open, b))))

# After the feed: the credit, the belt and the two halves of the invariant.
def Fed_s(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, f: Fd) -> Data:
  match f:
    case Fd{+v, count, +b, i, todo}:
      Sigma<&2, &2, Nat, +g => Sigma<&2, &2, Nat, +e => M.Both(T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(20n, m), v)), M.Both(Belt_f(e, b, lo), M.Both(T.Le(g, Nat.mul(100n, m)),
        M.Both(K_s(m, l, held_s(Nat.add(s, size(b)), c), g, len_f(e, b), 0n, 0n), Kept_s(m, l, z, held_s(Nat.add(s, size(b)), c), g, 0n)))))>>

# At most five items of backlog are kept: a credit of five items fits.
def cut_s(+m: Nat, +g: Nat, +v: Nat, +den: Nat, +hg: T.Le(g, Nat.mul(100n, m)), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(20n, m), v))) -> T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(20n, m), Nat.min(v, Nat.mul(5n, den)))):
  +a = {Nat.mul(20n, m) : Nat}
  under_min.of(Nat.mul(g, den), a, v, Nat.mul(5n, den), hc,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [Nat.mul(g, den), Nat.mul(a, Nat.mul(5n, den)), Nat.mul(Nat.mul(a, 5n), den)], (A.mul_le_mul_r(g, Nat.mul(a, 5n), den, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Times{100n, T.V{2n}}}, T.Claim{T.Times{5n, T.Times{20n, T.V{2n}}}, T.V{1n}}], [g, Nat.mul(a, 5n), m], (hg, (same_r(Nat.mul(a, 5n), Nat.mul(5n, a), swap_mul(a, 5n)), Unit{})), {==})), (A.le_of_eq(Nat.mul(Nat.mul(a, 5n), den), Nat.mul(a, Nat.mul(5n, den)), A.mul_assoc(a, 5n, den)), Unit{})), {==}),
    min_is(v, Nat.mul(5n, den)))

def plus_0_s(+m: Nat, +h: Nat, +g: Nat, +z: Nat, +l: Nat, +e: T.Le(Nat.add(z, l), Nat.add(Nat.mul(m, h), g))) -> Kept_s(m, l, z, h, g, 0n):
  Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.V{4n}, T.V{2n}}], [z, l, Nat.mul(m, Nat.add(h, 0n)), g, Nat.mul(m, h)], (e, (mul_up(m, h, Nat.add(h, 0n), A.le_add_r(h, 0n)), Unit{})), {==})}

def capped_s(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +hl: T.Le(l, Nat.mul(2n, m)), f: Fd, +h: Put_s(m, l, den, s, c, lo, Nat.add(z, l), f)) -> Fed_s(m, l, den, s, c, lo, z, mcap(den, f)):
  match f:
    case Fd{+v, +count, +b, +i, +todo}:
      (+g, h1) = h
      (+d, h2) = h1
      (+a1, h3) = h2
      (+a2, h4) = h3
      (a3, h5) = h4
      (a4, h6) = h5
      (+a5, h7) = h6
      (+a6, +a7) = h7
      +top = {T.lin(T.Claim{T.V{0n}, T.Times{100n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{20n, T.V{1n}}}, T.Plus{T.Times{100n, T.V{1n}}, T.V{2n}}}, T.Claim{T.V{2n}, T.Times{2n, T.V{1n}}}], [g, m, l], (a5, (hl, Unit{})), {==}) : T.Le(g, Nat.mul(100n, m))}
      (g, (d, (cut_s(m, g, v, den, top, a1), (a2, (top, (Inl{a6}, plus_0_s(m, held_s(Nat.add(s, size(b)), c), g, z, l, a7)))))))

# Nothing was put on the belt.
def K_wait_s(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +g1: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, 2n), +up: T.Le(g1, Nat.add(g, l)), +more: T.Le(g, g1), k: K_s(m, l, h, g, n, w, 1n)) -> K_s(m, l, h, g1, n, 0n, 0n):
  match k:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{100n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.Plus{T.Times{100n, T.V{2n}}, T.Times{9n, T.V{3n}}}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.V{4n}}, T.Claim{T.Times{1n, T.V{3n}}, T.V{6n}}], [g1, Nat.mul(l, Nat.add(n, 0n)), m, l, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, n), Nat.mul(l, 1n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{100n, T.V{3n}}, T.Times{9n, T.V{4n}}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{6n}, T.V{2n}}, T.Plus{T.Times{100n, T.V{3n}}, T.Times{8n, T.V{4n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{6n}, T.V{4n}}}, T.Claim{T.V{1n}, T.V{5n}}], [g1, Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, Nat.add(n, 1n)), m, l, Nat.mul(l, n), g], (a, (up, (mul_up(l, Nat.add(n, 0n), n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{0n}}, [], [n], Unit{}, {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(g1, Nat.mul(l, Nat.add(n, 0n))), Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.add(Nat.mul(100n, m), Nat.mul(9n, l)), Nat.mul(l, n)))}, (same_r(Nat.mul(l, Nat.add(n, 1n)), Nat.add(Nat.mul(l, n), Nat.mul(l, 1n)), split_mul(l, n, 1n)), (same_r(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n)), Unit{}))), {==})}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{3n}}}], [Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 0n)))), Nat.mul(m, Nat.add(h, Nat.add(0n, 14n))), g1, Nat.mul(m, 2n), Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 2n))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}], [Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 0n)))), Nat.mul(m, 2n), g1, Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 2n)), Nat.mul(m, Nat.add(Nat.add(459n, Nat.mul(2n, Nat.add(n, 0n))), 2n)), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(Nat.add(459n, Nat.mul(2n, Nat.add(n, 0n))), 2n)), g1, Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 1n)))), g], (a, (more, (mul_up(m, Nat.add(Nat.add(459n, Nat.mul(2n, Nat.add(n, 0n))), 2n), Nat.add(459n, Nat.mul(2n, Nat.add(n, 1n))), T.lin(T.Claim{T.Plus{T.Plus{T.K{459n}, T.Times{2n, T.Plus{T.V{0n}, T.K{0n}}}}, T.K{2n}}, T.Plus{T.K{459n}, T.Times{2n, T.Plus{T.V{0n}, T.K{1n}}}}}, [], [n], Unit{}, {==})), Unit{}))), {==}) : T.Le(Nat.mul(m, Nat.add(Nat.add(459n, Nat.mul(2n, Nat.add(n, 0n))), 2n)), Nat.add(g1, Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))))}, (mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(Nat.add(h, Nat.add(0n, 14n)), 2n), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.K{14n}}}, T.K{2n}}}, [T.Claim{T.V{1n}, T.K{2n}}], [h, w], (hw, Unit{}), {==})), (same_r(Nat.mul(m, Nat.add(Nat.add(459n, Nat.mul(2n, Nat.add(n, 0n))), 2n)), Nat.add(Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 0n)))), Nat.mul(m, 2n)), split_mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 0n))), 2n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 0n)))), Nat.mul(m, 2n)), Nat.add(g1, Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 2n))))}, (same_l(Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 2n)), Nat.add(Nat.mul(m, Nat.add(h, Nat.add(0n, 14n))), Nat.mul(m, 2n)), split_mul(m, Nat.add(h, Nat.add(0n, 14n)), 2n)), Unit{})), {==})}

# The credit runs over only when there is plenty.
def Over_s(+m: Nat, +l: Nat, +h: Nat, +g: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(g, l), Nat.mul(100n, m)), T.Le(Nat.mul(m, 461n), Nat.add(Nat.mul(m, h), g))>

def over_s(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, 2n), +far: T.Le(8n, n), k: K_s(m, l, h, g, n, w, 1n)) -> Over_s(m, l, h, g):
  match k:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{100n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Times{100n, T.V{2n}}, T.Times{8n, T.V{1n}}}}, T.Claim{T.V{4n}, T.V{3n}}, T.Claim{T.Times{9n, T.V{1n}}, T.V{4n}}], [g, l, m, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, 9n)], (a, (mul_up(l, 9n, Nat.add(n, 1n), T.lin(T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.K{1n}}}, [T.Claim{T.K{8n}, T.V{0n}}], [n], (far, Unit{}), {==})), (same_r(Nat.mul(l, 9n), Nat.mul(9n, l), swap_mul(l, 9n)), Unit{}))), {==})}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.V{3n}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{5n}}}], [Nat.mul(m, 461n), Nat.mul(m, h), g, Nat.mul(m, Nat.add(461n, 16n)), Nat.mul(m, Nat.add(h, 16n)), Nat.mul(m, 16n)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{4n}, T.V{2n}}], [Nat.mul(m, Nat.add(461n, 16n)), g, Nat.mul(m, Nat.add(h, 16n)), Nat.mul(m, Nat.add(459n, Nat.mul(2n, Nat.add(n, 1n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (mul_up(m, Nat.add(461n, 16n), Nat.add(459n, Nat.mul(2n, Nat.add(n, 1n))), T.lin(T.Claim{T.Plus{T.K{461n}, T.K{16n}}, T.Plus{T.K{459n}, T.Times{2n, T.Plus{T.V{0n}, T.K{1n}}}}}, [T.Claim{T.K{8n}, T.V{0n}}, T.Claim{T.K{8n}, T.V{0n}}], [n], (far, (far, Unit{})), {==})), (mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h, 16n), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.V{0n}, T.K{16n}}}, [T.Claim{T.V{1n}, T.K{2n}}], [h, w], (hw, Unit{}), {==})), Unit{}))), {==}) : T.Le(Nat.mul(m, Nat.add(461n, 16n)), Nat.add(g, Nat.mul(m, Nat.add(h, 16n))))}, (same_r(Nat.mul(m, Nat.add(461n, 16n)), Nat.add(Nat.mul(m, 461n), Nat.mul(m, 16n)), split_mul(m, 461n, 16n)), (same_l(Nat.mul(m, Nat.add(h, 16n)), Nat.add(Nat.mul(m, h), Nat.mul(m, 16n)), split_mul(m, h, 16n)), Unit{}))), {==})}

def spill_s.if(b: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +v: Nat, +count: Nat, +b1: Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 2n),
  +q: {Nat.is_le(Nat.add(g, l), Nat.mul(100n, m)) == b : Bool}, +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(20n, m), v)), +hb: Belt_f(e, b1, lo), +hg: T.Le(g, Nat.mul(100n, m)),
  +k: K_s(m, l, held_s(Nat.add(s, size(b1)), c), g, len_f(e, b1), w, 1n), o: Over_s(m, l, held_s(Nat.add(s, size(b1)), c), g)) ->
    Fed_s(m, l, den, s, c, lo, stock_s(m, Nat.add(s, size(b1)), c, g), mcap(den, Fd{v, count, b1, i, todo})):
  match b o:
    case True{} o:
      (Nat.add(g, l), (e, (cut_s(m, Nat.add(g, l), v, den, q, hc), (hb, (q, (K_wait_s(m, l, held_s(Nat.add(s, size(b1)), c), g, Nat.add(g, l), len_f(e, b1), w, hw, A.le_refl(Nat.add(g, l)), A.le_add_r(g, l), k),
        plus_0_s(m, held_s(Nat.add(s, size(b1)), c), Nat.add(g, l), stock_s(m, Nat.add(s, size(b1)), c, g), l,
          T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [Nat.mul(m, held_s(Nat.add(s, size(b1)), c)), g, l], Unit{}, {==}))))))))
    case False{} Inl{+no}:
      is_clash(Fed_s(m, l, den, s, c, lo, stock_s(m, Nat.add(s, size(b1)), c, g), mcap(den, Fd{v, count, b1, i, todo})),
        Equal.trans(Bool, False{}, Nat.is_le(Nat.add(g, l), Nat.mul(100n, m)), True{}, Equal.sym(Bool, Nat.is_le(Nat.add(g, l), Nat.mul(100n, m)), False{}, q), no))
    case False{} Inr{+big}:
      +top = {Nat.mul(100n, m) : Nat}
      +lt = {A.lt_le(top, Nat.add(g, l), A.lt_of_le_false(Nat.add(g, l), top, q)) : T.Le(top, Nat.add(g, l))}
      (top, (e, (cut_s(m, top, v, den, A.le_refl(top), A.le_trans(Nat.mul(top, den), Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(20n, m), v), A.mul_le_mul_r(top, Nat.add(g, l), den, lt), hc)), (hb, (A.le_refl(top),
        (K_wait_s(m, l, held_s(Nat.add(s, size(b1)), c), g, top, len_f(e, b1), w, hw, lt, hg, k),
        Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.mul(m, 461n), Nat.mul(m, Nat.add(held_s(Nat.add(s, size(b1)), c), 0n)), top, Nat.mul(m, held_s(Nat.add(s, size(b1)), c)), g], (big, (hg, (mul_up(m, held_s(Nat.add(s, size(b1)), c), Nat.add(held_s(Nat.add(s, size(b1)), c), 0n), A.le_add_r(held_s(Nat.add(s, size(b1)), c), 0n)), Unit{}))), {==})}))))))

def why_s(+m: Nat, +l: Nat, +den: Nat, +v: Nat, +g: Nat, +h: Nat, +e: Nat, +b: Pos, +lo: U32, +w: Nat, +hw: T.Le(w, 2n), +hb: Belt_f(e, b, lo), +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(20n, m), v)),
  +k: K_s(m, l, h, g, len_f(e, b), w, 1n), n: Either<&2, &2, M.No(Nat.is_le(den, v)), M.No(can(U32.is_le(M.gap(), lo), b))>) -> Over_s(m, l, h, g):
  match n:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.V{0n}, T.Times{100n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{20n, T.V{1n}}}], [Nat.add(g, l), m], (low_credit(Nat.mul(20n, m), Nat.add(g, l), v, den, A.succ_le_of_lt(v, den, A.lt_of_le_false(den, v, a)), hc), Unit{}), {==})}
    case Inr{+a}:
      over_s(m, l, h, g, len_f(e, b), w, hw, shut_ok(U32.is_le(M.gap(), lo), b, e, lo, a, {==}, hb), k)

def first_s(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +v: Nat, +b: Pos, +todo: +List<Nat>, +g: Nat, +open: Bool, +hl: T.Le(l, Nat.mul(2n, m)), +cn: M.Yes(can(open, b)), +hd: T.Le(den, v),
  +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(20n, m), v)), +hg: T.Le(g, Nat.mul(100n, m)), +t: Nat, +f: Fresh(t, b, lo)) ->
    Put_s(m, l, den, s, c, lo, Nat.add(stock_s(m, Nat.add(s, size(b)), c, g), l), Fd{Nat.sub(v, den), 1n, pushed(b, 0), 0n, todo}):
  (+d, f1) = f
  (+nb, f2) = f1
  (f3, +n12) = f2
  put_on_s(m, l, den, s, c, lo, Nat.add(stock_s(m, Nat.add(s, size(b)), c, g), l), v, 1n, b, todo, Nat.add(g, l), d, open, hl, cn, hd, hc, nb,
    T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.Times{5n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{12n}}], [len_f(d, b), size(b)], (n12, Unit{}), {==}), A.add_le_add_r(g, Nat.mul(100n, m), l, hg), Inl{n12},
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [Nat.mul(m, held_s(Nat.add(s, size(b)), c)), g, l], Unit{}, {==}))

def feed_s.if(cond: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +v: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 2n), +hl: T.Le(l, Nat.mul(2n, m)),
  +q: {(Nat.is_le(den, v) && can(U32.is_le(M.gap(), lo), b)) == cond : Bool}, +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(20n, m), v)), +hb: Belt_f(e, b, lo), +he: Ends(b, lo), +hg: T.Le(g, Nat.mul(100n, m)),
  +kk: K_s(m, l, held_s(Nat.add(s, size(b)), c), g, len_f(e, b), w, 1n), +was: Was(cond, Nat.is_le(den, v), can(U32.is_le(M.gap(), lo), b)), +fr: Maybe_fresh(can(U32.is_le(M.gap(), lo), b), e, b, lo)) ->
    Fed_s(m, l, den, s, c, lo, stock_s(m, Nat.add(s, size(b)), c, g), mcap(den, mfill.go(5n, k, U32.is_le(M.gap(), lo), den, mfed(cond, k, v, den, 0n, b, i, todo)))):
  match cond:
    case True{}:
      (+hd, +cn) = was
      +z = {stock_s(m, Nat.add(s, size(b)), c, g) : Nat}
      capped_s(m, l, den, s, c, lo, z, hl, mfill.go(5n, k, U32.is_le(M.gap(), lo), den, Fd{Nat.sub(v, den), 1n, pushed(b, 0), 0n, M.wake(Nat.is_eq(i, 60n), k, todo)}),
        rounds_s(5n, m, l, den, s, c, lo, Nat.add(z, l), k, U32.is_le(M.gap(), lo), hl, Fd{Nat.sub(v, den), 1n, pushed(b, 0), 0n, M.wake(Nat.is_eq(i, 60n), k, todo)},
          first_s(m, l, den, s, c, lo, v, b, M.wake(Nat.is_eq(i, 60n), k, todo), g, U32.is_le(M.gap(), lo), hl, cn, hd, hc, hg, len_f(e, b), had(can(U32.is_le(M.gap(), lo), b), cn, e, b, lo, fr))))
    case False{}:
      %Equal.sym(Fd, mfill.go(5n, k, U32.is_le(M.gap(), lo), den, Fd{v, 0n, b, i, todo}), Fd{v, 0n, b, i, todo}, idle_go(5n, k, U32.is_le(M.gap(), lo), den, v, 0n, b, i, todo, q)) :
        Fed_s(m, l, den, s, c, lo, stock_s(m, Nat.add(s, size(b)), c, g), mcap(den, _))
      spill_s.if(Nat.is_le(Nat.add(g, l), Nat.mul(100n, m)), m, l, den, s, c, lo, v, 0n, b, i, todo, g, e, w, hw, {==}, hc, hb, hg, kk,
        why_s(m, l, den, v, g, held_s(Nat.add(s, size(b)), c), e, b, lo, w, hw, hb, hc, kk, and_no(Nat.is_le(den, v), can(U32.is_le(M.gap(), lo), b), q)))

# num / den items a tick come in, worth at least l.
def feed_s(+m: Nat, +l: Nat, +num: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +v: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 2n), +hl: T.Le(l, Nat.mul(2n, m)),
  +use: T.Le(Nat.mul(l, den), Nat.mul(Nat.mul(20n, m), num)), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(20n, m), v)), +hb: Belt_f(e, b, lo), +he: Ends(b, lo), +hg: T.Le(g, Nat.mul(100n, m)),
  +kk: K_s(m, l, held_s(Nat.add(s, size(b)), c), g, len_f(e, b), w, 1n)) ->
    Fed_s(m, l, den, s, c, lo, stock_s(m, Nat.add(s, size(b)), c, g), mfill(k, U32.is_le(M.gap(), lo), num, den, v, b, i, todo)):
  +v1 = {Nat.add(num, v) : Nat}
  feed_s.if(Nat.is_le(den, v1) && can(U32.is_le(M.gap(), lo), b), m, l, den, s, c, lo, k, v1, b, i, todo, g, e, w, hw, hl, {==},
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}], [Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(20n, m), Nat.add(num, v)), Nat.mul(Nat.mul(20n, m), num), Nat.mul(Nat.mul(20n, m), v)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}], [Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(20n, m), num), Nat.mul(Nat.mul(20n, m), v), Nat.mul(l, den), Nat.mul(g, den)], (use, (hc, (same_l(Nat.mul(Nat.add(g, l), den), Nat.add(Nat.mul(g, den), Nat.mul(l, den)), times_add(g, l, den)), Unit{}))), {==}) : T.Le(Nat.mul(Nat.add(g, l), den), Nat.add(Nat.mul(Nat.mul(20n, m), num), Nat.mul(Nat.mul(20n, m), v)))}, (same_r(Nat.mul(Nat.mul(20n, m), Nat.add(num, v)), Nat.add(Nat.mul(Nat.mul(20n, m), num), Nat.mul(Nat.mul(20n, m), v)), split_mul(Nat.mul(20n, m), num, v)), Unit{})), {==}), hb, he, hg, kk,
    was_ok(Nat.is_le(den, v1), can(U32.is_le(M.gap(), lo), b)), fresh_if(can(U32.is_le(M.gap(), lo), b), e, b, lo, {==}, hb, he))
