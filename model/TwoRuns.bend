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
