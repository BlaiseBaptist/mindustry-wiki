import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Behind.bend as H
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



# ---- A smelter's clock ----

# Progress with c more ticks before the one that ends the craft.
def nom(c: Nat) -> U32:
  match c:
    case 0n:
      39
    case 1n:
      38
    case 2n:
      37
    case 3n:
      36
    case 4n:
      35
    case 5n:
      34
    case 6n:
      33
    case 7n:
      32
    case 8n:
      31
    case 9n:
      30
    case 10n:
      29
    case 11n:
      28
    case 12n:
      27
    case 13n:
      26
    case 14n:
      25
    case 15n:
      24
    case 16n:
      23
    case 17n:
      22
    case 18n:
      21
    case 19n:
      20
    case 20n:
      19
    case 21n:
      18
    case 22n:
      17
    case 23n:
      16
    case 24n:
      15
    case 25n:
      14
    case 26n:
      13
    case 27n:
      12
    case 28n:
      11
    case 29n:
      10
    case 30n:
      9
    case 31n:
      8
    case 32n:
      7
    case 33n:
      6
    case 34n:
      5
    case 35n:
      4
    case 36n:
      3
    case 37n:
      2
    case 38n:
      1
    case k:
      0

# c: at least so many full ticks are left before the one that ends the craft; exactly so many under Nominal timing.
def Clock(t: M.Timing, +c: Nat, +p: U32) -> Data:
  match t:
    case M.Float{}:
      T.Ahead(c, p)
    case M.Nominal{}:
      M.Both(T.Le(c, 39n), {p == nom(c) : U32})

def clock_top(t: M.Timing, +c: Nat, +p: U32, h: Clock(t, c, p)) -> T.Le(c, 39n):
  match t:
    case M.Float{}:
      (a, b) = h
      a
    case M.Nominal{}:
      (a, b) = h
      a

def Nom(t: M.Timing, A: Data) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      A

# A full tick: x is the progress before the check, b says that it is not yet full.
def Turned(+t: M.Timing, +c: Nat, +p: U32, +x: U32, b: Bool) -> Data:
  match b:
    case True{}:
      Sigma<&2, &2, Nat, +k => M.Both(Clock(t, k, M.within(x)), M.Both({M.within(x) == T.pace(t, p) : U32}, M.Both(T.Le(c, 1n+k), M.Both(T.Le(k, c), Nom(t, T.Le(1n+k, c))))))>
    case False{}:
      M.Both(Clock(t, 39n, M.within((x - full_of(t) : U32))), M.Both({M.within((x - full_of(t) : U32)) == T.pace(t, p) : U32}, T.Le(c, 0n)))

def adv(+t: M.Timing, +p: U32) -> U32:
  M.rounded((p + gain_of(t) : U32))

def pred_up(c: Nat) -> T.Le(c, 1n+A.pred(c)):
  match c:
    case 0n:
      {==}
    case 1n+(+c):
      A.le_refl(c)

def pred_le(c: Nat) -> T.Le(A.pred(c), c):
  match c:
    case 0n:
      {==}
    case 1n+(+c):
      A.le_succ(c)

def turned_over(+c: Nat, +p: U32, +e: M.No(U32.is_lt(T.stepped(p), M.one())), h: M.Both({c == 0n : Nat}, T.Ahead(39n, M.within((T.stepped(p) - M.one() : U32))))) -> Turned(M.Float{}, c, p, T.stepped(p), False{}):
  (+z, a) = h
  (a, (Equal.sym(U32, T.pace(M.Float{}, p), M.within((T.stepped(p) - M.one() : U32)), T.pace_over(p, e)), A.le_of_eq(c, 0n, z)))

def turned_f(b: Bool, +c: Nat, +p: U32, +h: T.Ahead(c, p), +e: {U32.is_lt(T.stepped(p), M.one()) == b : Bool}) -> Turned(M.Float{}, c, p, T.stepped(p), b):
  match b:
    case True{}:
      (A.pred(c), (T.turn_on(c, p, h, e), (Equal.sym(U32, T.pace(M.Float{}, p), M.within(T.stepped(p)), T.pace_on(p, e)), (pred_up(c), (pred_le(c), Unit{})))))
    case False{}:
      turned_over(c, p, e, T.turn_over(c, p, h, e))

def turned_n(b: Bool, c: Nat, +h: T.Le(c, 39n), +e: {U32.is_lt(M.rounded((nom(c) + 1 : U32)), 40) == b : Bool}) -> Turned(M.Nominal{}, c, nom(c), M.rounded((nom(c) + 1 : U32)), b):
  match b c:
    case True{} 0n:
      is_clash(Turned(M.Nominal{}, 0n, 39, M.rounded((39 + 1 : U32)), True{}), e)
    case False{} 0n:
      (({==}, {==}), ({==}, {==}))
    case True{} 1n:
      (0n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 1n:
      is_clash(Turned(M.Nominal{}, 1n, 38, M.rounded((38 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 2n:
      (1n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 2n:
      is_clash(Turned(M.Nominal{}, 2n, 37, M.rounded((37 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 3n:
      (2n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 3n:
      is_clash(Turned(M.Nominal{}, 3n, 36, M.rounded((36 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 4n:
      (3n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 4n:
      is_clash(Turned(M.Nominal{}, 4n, 35, M.rounded((35 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 5n:
      (4n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 5n:
      is_clash(Turned(M.Nominal{}, 5n, 34, M.rounded((34 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 6n:
      (5n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 6n:
      is_clash(Turned(M.Nominal{}, 6n, 33, M.rounded((33 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 7n:
      (6n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 7n:
      is_clash(Turned(M.Nominal{}, 7n, 32, M.rounded((32 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 8n:
      (7n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 8n:
      is_clash(Turned(M.Nominal{}, 8n, 31, M.rounded((31 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 9n:
      (8n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 9n:
      is_clash(Turned(M.Nominal{}, 9n, 30, M.rounded((30 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 10n:
      (9n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 10n:
      is_clash(Turned(M.Nominal{}, 10n, 29, M.rounded((29 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 11n:
      (10n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 11n:
      is_clash(Turned(M.Nominal{}, 11n, 28, M.rounded((28 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 12n:
      (11n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 12n:
      is_clash(Turned(M.Nominal{}, 12n, 27, M.rounded((27 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 13n:
      (12n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 13n:
      is_clash(Turned(M.Nominal{}, 13n, 26, M.rounded((26 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 14n:
      (13n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 14n:
      is_clash(Turned(M.Nominal{}, 14n, 25, M.rounded((25 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 15n:
      (14n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 15n:
      is_clash(Turned(M.Nominal{}, 15n, 24, M.rounded((24 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 16n:
      (15n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 16n:
      is_clash(Turned(M.Nominal{}, 16n, 23, M.rounded((23 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 17n:
      (16n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 17n:
      is_clash(Turned(M.Nominal{}, 17n, 22, M.rounded((22 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 18n:
      (17n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 18n:
      is_clash(Turned(M.Nominal{}, 18n, 21, M.rounded((21 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 19n:
      (18n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 19n:
      is_clash(Turned(M.Nominal{}, 19n, 20, M.rounded((20 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 20n:
      (19n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 20n:
      is_clash(Turned(M.Nominal{}, 20n, 19, M.rounded((19 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 21n:
      (20n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 21n:
      is_clash(Turned(M.Nominal{}, 21n, 18, M.rounded((18 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 22n:
      (21n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 22n:
      is_clash(Turned(M.Nominal{}, 22n, 17, M.rounded((17 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 23n:
      (22n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 23n:
      is_clash(Turned(M.Nominal{}, 23n, 16, M.rounded((16 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 24n:
      (23n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 24n:
      is_clash(Turned(M.Nominal{}, 24n, 15, M.rounded((15 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 25n:
      (24n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 25n:
      is_clash(Turned(M.Nominal{}, 25n, 14, M.rounded((14 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 26n:
      (25n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 26n:
      is_clash(Turned(M.Nominal{}, 26n, 13, M.rounded((13 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 27n:
      (26n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 27n:
      is_clash(Turned(M.Nominal{}, 27n, 12, M.rounded((12 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 28n:
      (27n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 28n:
      is_clash(Turned(M.Nominal{}, 28n, 11, M.rounded((11 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 29n:
      (28n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 29n:
      is_clash(Turned(M.Nominal{}, 29n, 10, M.rounded((10 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 30n:
      (29n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 30n:
      is_clash(Turned(M.Nominal{}, 30n, 9, M.rounded((9 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 31n:
      (30n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 31n:
      is_clash(Turned(M.Nominal{}, 31n, 8, M.rounded((8 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 32n:
      (31n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 32n:
      is_clash(Turned(M.Nominal{}, 32n, 7, M.rounded((7 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 33n:
      (32n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 33n:
      is_clash(Turned(M.Nominal{}, 33n, 6, M.rounded((6 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 34n:
      (33n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 34n:
      is_clash(Turned(M.Nominal{}, 34n, 5, M.rounded((5 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 35n:
      (34n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 35n:
      is_clash(Turned(M.Nominal{}, 35n, 4, M.rounded((4 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 36n:
      (35n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 36n:
      is_clash(Turned(M.Nominal{}, 36n, 3, M.rounded((3 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 37n:
      (36n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 37n:
      is_clash(Turned(M.Nominal{}, 37n, 2, M.rounded((2 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 38n:
      (37n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 38n:
      is_clash(Turned(M.Nominal{}, 38n, 1, M.rounded((1 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case True{} 39n:
      (38n, (({==}, {==}), ({==}, ({==}, ({==}, {==})))))
    case False{} 39n:
      is_clash(Turned(M.Nominal{}, 39n, 0, M.rounded((0 + 1 : U32)), False{}), Equal.sym(Bool, True{}, False{}, e))
    case b 40n+(+c):
      is_clash(Turned(M.Nominal{}, 40n+c, 0, M.rounded((0 + 1 : U32)), b), h)

def turned_at(+b: Bool, +c: Nat, +p: U32, +a: T.Le(c, 39n), +q: {p == nom(c) : U32}, +e: {U32.is_lt(adv(M.Nominal{}, p), 40) == b : Bool}) -> Turned(M.Nominal{}, c, p, adv(M.Nominal{}, p), b):
  %Equal.sym(U32, p, nom(c), q) : Turned(M.Nominal{}, c, _, M.rounded((_ + 1 : U32)), b)
  turned_n(b, c, a, (%q : {U32.is_lt(M.rounded((_ + 1 : U32)), 40) == b : Bool}
    e))

def turned_ok(t: M.Timing, b: Bool, +c: Nat, +p: U32, +h: Clock(t, c, p), +e: {U32.is_lt(adv(t, p), full_of(t)) == b : Bool}) -> Turned(t, c, p, adv(t, p), b):
  match t:
    case M.Float{}:
      turned_f(b, c, p, h, e)
    case M.Nominal{}:
      (+a, +q) = h
      turned_at(b, c, p, a, q, e)

# Under Nominal timing a smelter that waits doesn't pass for one that works.
def still_at(c: Nat, +h: T.Le(c, 39n)) -> M.No(U32.is_eq(nom(c), T.pace(M.Nominal{}, nom(c)))):
  match c:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}
    case 19n:
      {==}
    case 20n:
      {==}
    case 21n:
      {==}
    case 22n:
      {==}
    case 23n:
      {==}
    case 24n:
      {==}
    case 25n:
      {==}
    case 26n:
      {==}
    case 27n:
      {==}
    case 28n:
      {==}
    case 29n:
      {==}
    case 30n:
      {==}
    case 31n:
      {==}
    case 32n:
      {==}
    case 33n:
      {==}
    case 34n:
      {==}
    case 35n:
      {==}
    case 36n:
      {==}
    case 37n:
      {==}
    case 38n:
      {==}
    case 39n:
      {==}
    case 40n+(+c):
      is_clash(M.No(U32.is_eq(0, T.pace(M.Nominal{}, 0))), h)

def still_ok(+c: Nat, +p: U32, h: Clock(M.Nominal{}, c, p)) -> M.No(U32.is_eq(p, T.pace(M.Nominal{}, p))):
  (a, +q) = h
  %Equal.sym(U32, p, nom(c), q) : M.No(U32.is_eq(_, T.pace(M.Nominal{}, _)))
  still_at(c, a)

# ---- The outlet belt's entrance ----

# If one entrance is open the one from behind is.
def Implies(a: Bool, b: Bool) -> Data:
  match a:
    case True{}:
      M.Yes(b)
    case False{}:
      Unit

def implies_self(a: Bool) -> Implies(a, a):
  match a:
    case True{}:
      {==}
    case False{}:
      Unit{}

def implies(a: Bool, +b: Bool, +lo: U32, b1: Pos, +e: {U32.is_lt(M.side_gap(), lo) == a : Bool}, +f: {U32.is_le(M.gap(), lo) == b : Bool}) -> Implies(can(a, b1), can(b, b1)):
  match a:
    case True{}:
      +y = {Equal.trans(Bool, b, U32.is_le(M.gap(), lo), True{}, Equal.sym(Bool, U32.is_le(M.gap(), lo), b, f), T.below_trans(M.gap(), M.side_gap(), lo, {==}, T.lt_le(M.side_gap(), lo, e))) : M.Yes(b)}
      %Equal.sym(Bool, b, True{}, y) : Implies(can(True{}, b1), can(_, b1))
      implies_self(can(True{}, b1))
    case False{}:
      Unit{}

def Chosen(back: Bool, x: Maybe<&2, Hit>) -> Data:
  match x:
    case None{}:
      M.No(back)
    case Some{Hit{k, +y}}:
      M.Both(M.Yes(back), T.Below(y, M.one()))

def picked(+one: Bool, l0: Bool, l1: Bool, back: Bool, side: Bool, +j: Nat, +k: Nat, +y: U32, +ty: T.Below(y, M.one()), +i: Implies(side, back)) ->
    M.Both(Chosen(back, pick2(~Hit, l0, l1, back, side, Hit{j, 0}, Hit{k, y})), Chosen(back, pick2(~Hit, l0, l1, side, back, Hit{j, y}, Hit{k, 0}))):
  match l0 l1 back side:
    case True{} True{} True{} True{}:
      (({==}, {==}), ({==}, ty))
    case True{} True{} True{} False{}:
      (({==}, {==}), ({==}, {==}))
    case True{} True{} False{} True{}:
      is_clash(M.Both(Chosen(False{}, pick2(~Hit, True{}, True{}, False{}, True{}, Hit{j, 0}, Hit{k, y})), Chosen(False{}, pick2(~Hit, True{}, True{}, True{}, False{}, Hit{j, y}, Hit{k, 0}))), i)
    case True{} True{} False{} False{}:
      ({==}, {==})
    case True{} False{} True{} True{}:
      (({==}, {==}), ({==}, ty))
    case True{} False{} True{} False{}:
      (({==}, {==}), ({==}, {==}))
    case True{} False{} False{} True{}:
      is_clash(M.Both(Chosen(False{}, pick2(~Hit, True{}, False{}, False{}, True{}, Hit{j, 0}, Hit{k, y})), Chosen(False{}, pick2(~Hit, True{}, False{}, True{}, False{}, Hit{j, y}, Hit{k, 0}))), i)
    case True{} False{} False{} False{}:
      ({==}, {==})
    case False{} True{} True{} True{}:
      (({==}, ty), ({==}, {==}))
    case False{} True{} True{} False{}:
      (({==}, {==}), ({==}, {==}))
    case False{} True{} False{} True{}:
      is_clash(M.Both(Chosen(False{}, pick2(~Hit, False{}, True{}, False{}, True{}, Hit{j, 0}, Hit{k, y})), Chosen(False{}, pick2(~Hit, False{}, True{}, True{}, False{}, Hit{j, y}, Hit{k, 0}))), i)
    case False{} True{} False{} False{}:
      ({==}, {==})
    case False{} False{} True{} True{}:
      (({==}, {==}), ({==}, ty))
    case False{} False{} True{} False{}:
      (({==}, {==}), ({==}, {==}))
    case False{} False{} False{} True{}:
      is_clash(M.Both(Chosen(False{}, pick2(~Hit, False{}, False{}, False{}, True{}, Hit{j, 0}, Hit{k, y})), Chosen(False{}, pick2(~Hit, False{}, False{}, True{}, False{}, Hit{j, y}, Hit{k, 0}))), i)
    case False{} False{} False{} False{}:
      ({==}, {==})

def middle_ok() -> T.Below(M.middle(), M.one()):
  {==}

def zero_ok() -> T.Below(0, M.one()):
  {==}

def chosen_ok(two: Bool, e: Bool, +turn: Nat, +back: Bool, +side: Bool, +i: Implies(side, back)) -> Chosen(back, choose(two, e, turn, back, side)):
  match two e:
    case False{} False{}:
      M.fst(Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, side, Hit{1n, 0}, Hit{2n, M.middle()})), Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), side, back, Hit{1n, M.middle()}, Hit{2n, 0})),
        picked(True{}, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, side, 1n, 2n, M.middle(), middle_ok(), i))
    case False{} True{}:
      M.snd(Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, side, Hit{1n, 0}, Hit{2n, M.middle()})), Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), side, back, Hit{1n, M.middle()}, Hit{2n, 0})),
        picked(True{}, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, side, 1n, 2n, M.middle(), middle_ok(), i))
    case True{} False{}:
      M.fst(Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, False{}, Hit{1n, 0}, Hit{2n, 0})), Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, back, Hit{1n, 0}, Hit{2n, 0})),
        picked(True{}, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, False{}, 1n, 2n, 0, zero_ok(), Unit{}))
    case True{} True{}:
      M.snd(Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, False{}, Hit{1n, 0}, Hit{2n, 0})), Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, back, Hit{1n, 0}, Hit{2n, 0})),
        picked(True{}, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, False{}, 1n, 2n, 0, zero_ok(), Unit{}))

# A silicon is put on the outlet belt: at most 29 from the end, or 12 more than the last.
def Newer_o(+t: Nat, +n: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_o(e, b, lo), M.Both(T.Le(29n, len_o(e, b)), M.Both(T.Le(t, len_o(e, b)), M.Both(Either<&2, &2, T.Le(len_o(e, b), 29n), T.Le(len_o(e, b), 12n+t)>, {size(b) == 1n+n : Nat}))))>

def mx_side.if(c: Bool, +a: Nat, +b: Nat) -> Either<&2, &2, T.Le(pk_o(c, b, a), b), T.Le(pk_o(c, b, a), a)>:
  match c:
    case True{}:
      Inl{A.le_refl(b)}
    case False{}:
      Inr{A.le_refl(a)}

def mx_side(+a: Nat, +b: Nat) -> Either<&2, &2, T.Le(mx_o(a, b), b), T.Le(mx_o(a, b), a)>:
  mx_side.if(Nat.is_le(a, b), a, b)

def newer_o(open: Bool, b: Pos, +y: U32, +ty: T.Below(y, M.one()), +e: Nat, +lo: U32, +c: M.Yes(can(open, b)), +h: Belt_o(e, b, lo)) -> Newer_o(len_o(e, b), size(b), pushed(b, y), lo):
  match open b:
    case True{} P0{}:
      (+h1, +hl) = h
      (29n, ((at_any_o(29n, y, ty, {==}), at_up_o(0n, 29n, lo, {==}, hl)), ({==}, ({==}, (Inl{{==}}, {==})))))
    case True{} P1{+p}:
      (+hp, +hl) = h
      +d = {mx_o(e, 17n) : Nat}
      +le = {le_mx_l_o(e, 17n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(12n, 17n, d, le_mx_r_o(e, 17n)) : T.Le(29n, 12n+d)}
      +up = {A.le_trans(e, d, 12n+d, le, A.le_add_l(12n, d)) : T.Le(e, 12n+d)}
      (d, (((at_up_o(e, d, p, le, hp), at_any_o(12n+d, y, ty, l8)), at_up_o(e, 12n+d, lo, up, hl)), (l8, (up, (mx_side(e, 17n), {==})))))
    case True{} P2{+p, +q}:
      (+h1, +hl) = h
      (+hp, +hq) = h1
      +d = {mx_o(e, 5n) : Nat}
      +le = {le_mx_l_o(e, 5n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(24n, 5n, d, le_mx_r_o(e, 5n)) : T.Le(29n, 24n+d)}
      +up = {A.le_trans(e, d, 12n+d, le, A.le_add_l(12n, d)) : T.Le(e, 12n+d)}
      (d, (((at_up_o(e, d, p, le, hp), (at_up_o(12n+e, 12n+d, q, le, hq), at_any_o(24n+d, y, ty, l8))), at_up_o(12n+e, 24n+d, lo, up, hl)), (l8, (up, (mx_side(e, 5n), {==})))))
    case True{} P3{p, q, r}:
      is_clash(Newer_o(len_o(e, P3{p, q, r}), 3n, P3{p, q, r}, lo), c)
    case False{} b:
      is_clash(Newer_o(len_o(e, b), size(b), pushed(b, y), lo), c)

def shut_ok_o(open: Bool, b: Pos, +e: Nat, +lo: U32, +c: M.No(can(open, b)), +op: {U32.is_le(M.gap(), lo) == open : Bool}, +h: Belt_o(e, b, lo)) -> T.Le(18n, len_o(e, b)):
  match open b:
    case True{} P0{}:
      is_clash(T.Le(18n, 0n), Equal.sym(Bool, True{}, False{}, c))
    case True{} P1{p}:
      is_clash(T.Le(18n, e), Equal.sym(Bool, True{}, False{}, c))
    case True{} P2{p, q}:
      is_clash(T.Le(18n, 12n+e), Equal.sym(Bool, True{}, False{}, c))
    case True{} P3{p, q, r}:
      {==}
    case False{} +b:
      (h1, +hl) = h
      shut_o(lo, len_o(e, b), at_in_o(len_o(e, b), lo, hl), op, at_pos_o(len_o(e, b), lo, hl))

# tt: the last item is at most so many visits from the end. It counts down by itself, also when the belt is empty.
def Far_o(+tt: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_o(e, b, lo), T.Le(len_o(e, b), tt))>

def Newest_o(+t: Nat, +n: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +u => M.Both(Far_o(u, b, lo), M.Both(T.Le(29n, u), M.Both(T.Le(t, u), M.Both(Either<&2, &2, T.Le(u, 29n), T.Le(u, 12n+t)>, {size(b) == 1n+n : Nat}))))>

def top_side.if(c: Bool, +t: Nat, +n: Nat, +n1: Nat, +e: Nat, +b: Pos, +lo: U32, +q: {Nat.is_le(29n, 12n+t) == c : Bool}, +le: T.Le(n1, t), +hb: Belt_o(e, b, lo), +up: Either<&2, &2, T.Le(len_o(e, b), 29n), T.Le(len_o(e, b), 12n+n1)>, +sz: {size(b) == 1n+n : Nat}) -> Newest_o(t, n, b, lo):
  match c up:
    case True{} Inl{+a}:
      (12n+t, ((e, (hb, A.le_trans(len_o(e, b), 29n, 12n+t, a, q))), (q, (A.le_add_l(12n, t), (Inr{A.le_refl(t)}, sz)))))
    case True{} Inr{+a}:
      (12n+t, ((e, (hb, A.le_trans(len_o(e, b), 12n+n1, 12n+t, a, le))), (q, (A.le_add_l(12n, t), (Inr{A.le_refl(t)}, sz)))))
    case False{} Inl{+a}:
      (29n, ((e, (hb, a)), ({==}, (T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{12n}, T.V{0n}}}, T.K{29n}}], [t], (A.succ_le_of_lt(12n+t, 29n, A.lt_of_le_false(29n, 12n+t, q)), Unit{}), {==}), (Inl{{==}}, sz)))))
    case False{} Inr{+a}:
      (29n, ((e, (hb, T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{12n}, T.V{2n}}}, T.K{29n}}], [len_o(e, b), n1, t], (a, (le, (A.succ_le_of_lt(12n+t, 29n, A.lt_of_le_false(29n, 12n+t, q)), Unit{}))), {==}))),
        ({==}, (T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{12n}, T.V{0n}}}, T.K{29n}}], [t], (A.succ_le_of_lt(12n+t, 29n, A.lt_of_le_false(29n, 12n+t, q)), Unit{}), {==}), (Inl{{==}}, sz)))))

def newest_in(+t: Nat, +n: Nat, +n1: Nat, +b: Pos, +lo: U32, +le: T.Le(n1, t), +h: Newer_o(n1, n, b, lo)) -> Newest_o(t, n, b, lo):
  (+e, +h1) = h
  (+hb, +h2) = h1
  (a, +h3) = h2
  (b1, +h4) = h3
  (+up, +sz) = h4
  top_side.if(Nat.is_le(29n, 12n+t), t, n, n1, e, b, lo, {==}, le, hb, up, sz)

def newest_o(+open: Bool, +b: Pos, +y: U32, +ty: T.Below(y, M.one()), +t: Nat, +lo: U32, +c: M.Yes(can(open, b)), +h: Far_o(t, b, lo)) -> Newest_o(t, size(b), pushed(b, y), lo):
  (+e, +h1) = h
  (+hb, +le) = h1
  newest_in(t, size(b), len_o(e, b), pushed(b, y), lo, le, newer_o(open, b, y, ty, e, lo, c, hb))

def shut_far_o(+open: Bool, +b: Pos, +t: Nat, +lo: U32, +c: M.No(can(open, b)), +op: {U32.is_le(M.gap(), lo) == open : Bool}, +h: Far_o(t, b, lo)) -> T.Le(18n, t):
  (+e, +h1) = h
  (+hb, +le) = h1
  A.le_trans(18n, len_o(e, b), t, shut_ok_o(open, b, e, lo, c, op, hb), le)

# ---- A smelter's update ----
#
# It has a coal, s sand, m silicon and c ticks to go; mm, cc: the other's silicon and
# ticks; v: smelters updated before it in this tick; d: 1 once the outlet belt had its
# visit; z: ticks since the last one in which the buffers were unloaded; tt: how far the
# last item on the outlet belt is.

# It worked, for w = 1, or stood still.
def Did(+t: M.Timing, +p: U32, +q: U32, +w: Nat) -> Data:
  Either<&2, &2, M.Both({q == T.pace(t, p) : U32}, {w == 1n : Nat}), M.Both({q == p : U32}, {w == 0n : Nat})>

def Why(+warm: Bool, +a: Nat, +s: Nat, +w: Nat) -> Data:
  Either<&2, &2, T.Le(1n, w), Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(a, 0n), T.Le(s, 1n)>>>

def Core(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +p: U32, +c: Nat, +a1: Nat, +s1: Nat, +p1: U32, +c1: Nat, +w: Nat) -> Data:
  M.Both(Clock(t, c1, p1), M.Both(Did(t, p, p1, w), M.Both(M.Both(T.Le(a1, a), T.Le(s1, s)),
    M.Both(M.Both(T.Le(Nat.add(Nat.mul(40n, a), c), Nat.add(Nat.mul(40n, a1), Nat.add(c1, w))), T.Le(Nat.add(Nat.mul(40n, a1), c1), Nat.add(Nat.mul(40n, a), c))),
    M.Both(M.Both(T.Le(Nat.add(Nat.mul(20n, s), c), Nat.add(Nat.mul(20n, s1), Nat.add(c1, w))), T.Le(Nat.add(Nat.mul(20n, s1), c1), Nat.add(Nat.mul(20n, s), c))),
      Why(warm, a1, s1, w))))))

# What a push did to the update order: nothing, or a sleeping belt woke.
def Woken(+b: Pos, +no: Nat, +todo: +List<Nat>, +b1: Pos, +no1: Nat, +todo1: +List<Nat>) -> Data:
  Either<&2, &2, M.Both({b1 == b : Pos}, M.Both({no1 == no : Nat}, {todo1 == todo : +List<Nat>})), M.Both({no1 == 0n : Nat}, {todo1 == M.wake(Nat.is_eq(no, 60n), 3n, todo) : +List<Nat>})>

def Wait(+m: Nat, +least: Nat, +tt: Nat, +d: Nat, +z: Nat) -> Data:
  Either<&2, &2, T.Le(m, 0n), T.Le(least, Nat.add(tt, Nat.add(d, z)))>

def Room(+mm: Nat, +m: Nat, +tt: Nat, +d: Nat, +c: Nat, +cc: Nat, +v: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(34n, Nat.add(mm, m)), Nat.add(Nat.mul(2n, tt), Nat.mul(2n, d))), Nat.add(58n, Nat.add(c, Nat.add(cc, v))))

# least, z1: what a silicon in the buffer says of the outlet belt.
def Smelted(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +least: Nat, +z1: Nat, +tt: Nat,
  +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, o: Ov) -> Data:
  match o:
    case Ov{+a1, +s1, +m1, +p1, tn, +b1, +no1, +todo1}:
      Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +e1 => Sigma<&2, &2, Nat, +w => M.Both(Core(t, warm, a, s, p, c, a1, s1, p1, c1, w), M.Both(Far_o(e1, b1, lo), M.Both(Room(mm, m1, e1, d, c1, cc, 1n+v),
        M.Both(Wait(m1, least, e1, d, z1), M.Both(T.Le(tt, e1), M.Both(Woken(b, no, todo, b1, no1, todo1),
          Nom(t, T.Le(Nat.add(w, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), c1)), Nat.add(Nat.mul(40n, Nat.add(m1, size(b1))), c)))))))))>>>

def nom_in(t: M.Timing, -A: Data, h: A) -> Nom(t, A):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      h

def crafted_room(+m: Nat, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +tt: Nat, +t1: Nat, +c0: T.Le(c, 0n), +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +room: Room(mm, m, tt, d, c, cc, v),
  wait: Wait(Nat.add(mm, m), 17n, tt, d, z), up: Either<&2, &2, T.Le(t1, 29n), T.Le(t1, 12n+tt)>) -> Room(mm, m, t1, d, 39n, cc, 1n+v):
  match wait up:
    case wait Inr{+u}:
      T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.K{39n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.V{2n}}, T.Times{2n, T.V{3n}}}, T.V{6n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.K{70n}}}, T.Claim{T.V{2n}, T.Plus{T.K{12n}, T.V{6n}}}], [mm, m, t1, d, cc, v, tt], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.V{2n}}, T.Times{2n, T.V{3n}}}, T.V{4n}}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.K{70n}}}, [T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{7n}, T.Plus{T.V{5n}, T.V{6n}}}}}, T.Claim{T.V{7n}, T.K{0n}}, T.Claim{T.V{2n}, T.Plus{T.K{12n}, T.V{4n}}}], [mm, m, t1, d, tt, cc, v, c], (room, (c0, (u, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(34n, mm), Nat.mul(34n, m)), t1), Nat.mul(2n, d)), tt), Nat.add(Nat.add(cc, v), 70n))}, (u, Unit{})), {==})
    case Inl{+w} Inl{+u}:
      T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.K{39n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.V{3n}}, T.K{59n}}, T.Claim{T.V{3n}, T.K{1n}}], [mm, m, t1, d, cc, v], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.V{3n}}, T.K{59n}}, [T.Claim{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.V{2n}}, T.K{29n}}, T.Claim{T.V{2n}, T.K{29n}}, T.Claim{T.V{3n}, T.K{1n}}], [mm, m, t1, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.V{2n}}, T.K{29n}}, [T.Claim{T.Plus{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.V{2n}, T.K{29n}}], [mm, m, t1], ({T.lin(T.Claim{T.Plus{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], (w, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(3n, mm), Nat.mul(3n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(5n, mm), Nat.mul(5n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(7n, mm), Nat.mul(7n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(9n, mm), Nat.mul(9n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(11n, mm), Nat.mul(11n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(13n, mm), Nat.mul(13n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(15n, mm), Nat.mul(15n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(17n, mm), Nat.mul(17n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(19n, mm), Nat.mul(19n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(21n, mm), Nat.mul(21n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(23n, mm), Nat.mul(23n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(25n, mm), Nat.mul(25n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(27n, mm), Nat.mul(27n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(29n, mm), Nat.mul(29n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(31n, mm), Nat.mul(31n, m)), 0n)}, (w, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(33n, mm), Nat.mul(33n, m)), 0n)}, (w, (u, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(34n, mm), Nat.mul(34n, m)), t1), 29n)}, (u, (hd, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(34n, mm), Nat.mul(34n, m)), Nat.mul(2n, t1)), d), 59n)}, (hd, Unit{})), {==})
    case Inr{+w} Inl{+u}:
      T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.K{39n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{3n, T.V{3n}}}, T.V{6n}}, T.V{7n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.K{109n}}}, T.Claim{T.K{17n}, T.Plus{T.V{6n}, T.Plus{T.V{3n}, T.V{7n}}}}], [mm, m, t1, d, cc, v, tt, z], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{3n, T.V{3n}}}, T.V{4n}}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.K{109n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{4n, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.K{122n}}}, T.Claim{T.V{5n}, T.K{4n}}, T.Claim{T.K{17n}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.V{5n}}}}], [mm, m, t1, d, tt, z, cc, v], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{4n, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.K{122n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{3n, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.K{117n}}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{5n}, T.K{4n}}], [mm, m, t1, d, tt, z, cc, v], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{3n, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.K{117n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.V{2n}}, T.Times{2n, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.K{87n}}}, T.Claim{T.V{2n}, T.K{29n}}, T.Claim{T.V{3n}, T.K{1n}}], [mm, m, t1, d, tt, cc, v], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.V{2n}}, T.Times{2n, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.K{87n}}}, [T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{7n}, T.Plus{T.V{5n}, T.V{6n}}}}}, T.Claim{T.V{7n}, T.K{0n}}, T.Claim{T.V{2n}, T.K{29n}}], [mm, m, t1, d, tt, cc, v, c], (room, (c0, (u, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(34n, mm), Nat.mul(34n, m)), t1), Nat.mul(2n, d)), Nat.mul(2n, tt)), Nat.add(Nat.add(cc, v), 87n))}, (u, (hd, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(34n, mm), Nat.mul(34n, m)), Nat.mul(2n, t1)), Nat.mul(3n, d)), Nat.mul(2n, tt)), Nat.add(Nat.add(cc, v), 117n))}, (hd, (hz, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(34n, mm), Nat.mul(34n, m)), Nat.mul(2n, t1)), Nat.mul(4n, d)), Nat.mul(2n, tt)), z), Nat.add(Nat.add(cc, v), 122n))}, (hz, (w, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(34n, mm), Nat.mul(34n, m)), Nat.mul(2n, t1)), Nat.mul(3n, d)), tt), z), Nat.add(Nat.add(cc, v), 109n))}, (w, Unit{})), {==})

def crafted_in(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +p1: U32, +k: Nat, +y: U32, +core: Core(t, warm, a, s, p, c, a1, s1, p1, 39n, 1n), +c0: T.Le(c, 0n), +hd: T.Le(d, 1n), +hz: T.Le(z, 4n),
  +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(Nat.add(mm, m), 17n, e, d, z), +nw: Newest_o(e, size(b), pushed(b, y), lo)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 17n, z, e, b, no, todo, lo, Ov{a1, s1, m, p1, k, pushed(b, y), 0n, M.wake(Nat.is_eq(no, 60n), 3n, todo)}):
  (+e1, +n1) = nw
  (+hb, +n2) = n1
  (+far, +n3) = n2
  (+more, +n4) = n3
  (+up, +sz) = n4
  (39n, (e1, (1n, (core, (hb, (crafted_room(m, c, mm, cc, v, d, z, e, e1, c0, hd, hz, room, wait, up),
    (Inr{T.lin(T.Claim{T.K{17n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{29n}, T.V{0n}}], [e1, d, z], (far, Unit{}), {==})}, (more, (Inr{({==}, {==})},
      nom_in(t, T.Le(Nat.add(1n, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), 39n)), Nat.add(Nat.mul(40n, Nat.add(m, size(pushed(b, y)))), c)),
(%Equal.sym(Nat, size(pushed(b, y)), 1n+size(b), sz) : T.Le(Nat.add(1n, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), 39n)), Nat.add(Nat.mul(40n, Nat.add(m, _)), c))
          T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.K{39n}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.V{2n}}}, [], [m, size(b), c], Unit{}, {==}))))))))))))

# The craft is done and its silicon goes out or into the buffer.
def crafted_ok(x: Maybe<&2, Hit>, +t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +p1: U32, +tn: Nat, +core: Core(t, warm, a, s, p, c, a1, s1, p1, 39n, 1n), +c0: T.Le(c, 0n), +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +hb: Far_o(e, b, lo),
  +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(Nat.add(mm, m), 17n, e, d, z), +ch: Chosen(can(U32.is_le(M.gap(), lo), b), x)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 17n, z, e, b, no, todo, lo, mcrafted(x, a1, s1, m, p1, tn, b, no, todo)):
  match x:
    case None{}:
      +far = {shut_far_o(U32.is_le(M.gap(), lo), b, e, lo, ch, {==}, hb) : T.Le(18n, e)}
      (39n, (e, (1n, (core, (hb, (
        T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.K{39n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}, [T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{6n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.V{6n}, T.K{0n}}], [mm, m, e, d, cc, v, c], (room, (c0, Unit{})), {==}),
        (Inr{T.lin(T.Claim{T.K{17n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{18n}, T.V{0n}}], [e, d, z], (far, Unit{}), {==})}, (A.le_refl(e), (Inl{({==}, ({==}, {==}))},
          nom_in(t, T.Le(Nat.add(1n, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), 39n)), Nat.add(Nat.mul(40n, Nat.add(1n+m, size(b))), c)), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.K{39n}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}, T.V{2n}}}, [], [m, size(b), c], Unit{}, {==})))))))))))
    case Some{Hit{k, +y}}:
      (+cn, +ty) = ch
      crafted_in(t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, a1, s1, p1, k, y, core, c0, hd, hz, room, wait, newest_o(U32.is_le(M.gap(), lo), b, y, ty, e, lo, cn, hb))

def nom_same(t: M.Timing, +w: Nat, +c1: Nat, +c: Nat, +x: Nat, +h: Nom(t, T.Le(Nat.add(w, c1), c))) -> Nom(t, T.Le(Nat.add(w, Nat.add(x, c1)), Nat.add(x, c))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}], [w, x, c1, c], (h, Unit{}), {==})

# The craft goes on, or nothing happens.
def same_belt(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +p1: U32, +tn: Nat, +c1: Nat, +w: Nat, +core: Core(t, warm, a, s, p, c, a1, s1, p1, c1, w), +hb: Far_o(e, b, lo), +down: T.Le(c, 1n+c1), +exact: Nom(t, T.Le(Nat.add(w, c1), c)),
  +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(m, 17n, e, d, z)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 17n, z, e, b, no, todo, lo, Ov{a1, s1, m, p1, tn, b, no, todo}):
  (c1, (e, (w, (core, (hb, (
    T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.V{6n}}}}}}, [T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{7n}, T.Plus{T.V{5n}, T.V{6n}}}}}, T.Claim{T.V{7n}, T.Plus{T.K{1n}, T.V{4n}}}], [mm, m, e, d, c1, cc, v, c], (room, (down, Unit{})), {==}),
    (wait, (A.le_refl(e), (Inl{({==}, ({==}, {==}))}, nom_same(t, w, c1, c, Nat.mul(40n, Nat.add(m, size(b))), exact))))))))))

def Heated(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +tt: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +o: Ov) -> Data:
  Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 17n, z, tt, b, no, todo, lo, o)

def heat_ok(u: Bool, +t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +q: Turned(t, c, p, adv(t, p), u), +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +hb: Far_o(e, b, lo), +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(Nat.add(mm, m), 17n, e, d, z), +mine: Wait(m, 17n, e, d, z)) ->
    Heated(t, warm, 1n+a, 2n+s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, mheat(u, a, s, m, adv(t, p), full_of(t), tn, two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo)):
  match u:
    case True{}:
      (+k, +q1) = q
      (+cl, +q2) = q1
      (+pc, +q3) = q2
      (+dn, +q4) = q3
      (+up, +ex) = q4
      same_belt(t, warm, 1n+a, 2n+s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, 1n+a, 2n+s, M.within(adv(t, p)), tn, k, 1n,
        (cl, (Inl{(pc, {==})}, ((A.le_refl(a), A.le_refl(s)), (
          (T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.Plus{T.V{2n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [a, c, k], (dn, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.V{2n}}], [a, k, c], (up, Unit{}), {==})),
          ((T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.Plus{T.V{2n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [s, c, k], (dn, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.V{2n}}], [s, k, c], (up, Unit{}), {==})),
            Inl{{==}}))))), hb, dn, ex, room, mine)
    case False{}:
      (+cl, +q1) = q
      (+pc, +c0) = q1
      crafted_ok(offered(two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, b), t, warm, 1n+a, 2n+s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, a, s, M.within((adv(t, p) - full_of(t) : U32)), tn,
        (cl, (Inl{(pc, {==})}, ((A.le_succ(a), A.le_trans(s, 1n+s, 2n+s, A.le_succ(s), A.le_succ(s))), (
          (T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [a, c], (c0, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}}, [], [a, c], Unit{}, {==})),
          ((T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [s, c], (c0, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}}, [], [s, c], Unit{}, {==})),
            Inl{{==}}))))), c0, hd, hz, hb, room, wait,
        chosen_ok(two, e1, tn, can(U32.is_le(M.gap(), lo), b), can(U32.is_lt(M.side_gap(), lo), b), implies(U32.is_lt(M.side_gap(), lo), U32.is_le(M.gap(), lo), lo, b, {==}, {==})))

def idle_ok(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat,
  +h: Clock(t, c, p), +hb: Far_o(e, b, lo), +room: Room(mm, m, e, d, c, cc, v), +mine: Wait(m, 17n, e, d, z), +why: Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(a, 0n), T.Le(s, 1n)>>) ->
    Heated(t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, Ov{a, s, m, p, tn, b, no, todo}):
  same_belt(t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, a, s, p, tn, c, 0n,
    (h, (Inr{({==}, {==})}, ((A.le_refl(a), A.le_refl(s)), (
      (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{1n}, T.K{0n}}}}, [], [a, c], Unit{}, {==}), A.le_refl(Nat.add(Nat.mul(40n, a), c))),
      ((T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{1n}, T.K{0n}}}}, [], [s, c], Unit{}, {==}), A.le_refl(Nat.add(Nat.mul(20n, s), c))), Inr{why}))))), hb, A.le_succ(c), nom_in(t, T.Le(Nat.add(0n, c), c), A.le_refl(c)), room, mine)

def not_ready(warm: Bool, +m: Nat, +h: M.Yes(Nat.is_lt(m, 10n)), +e: M.No(warm && Nat.is_lt(m, 10n))) -> M.No(warm):
  match warm:
    case True{}:
      is_clash(M.No(True{}), Equal.trans(Bool, False{}, Nat.is_lt(m, 10n), True{}, Equal.sym(Bool, Nat.is_lt(m, 10n), False{}, e), h))
    case False{}:
      {==}

def cook_ok(r: Bool, a: Nat, s: Nat, +t: M.Timing, +warm: Bool, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +h: Clock(t, c, p), +m10: M.Yes(Nat.is_lt(m, 10n)), +q: {(warm && Nat.is_lt(m, 10n)) == r : Bool}, +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +hb: Far_o(e, b, lo), +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(Nat.add(mm, m), 17n, e, d, z), +mine: Wait(m, 17n, e, d, z)) ->
    Heated(t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, mcook(r, a, s, m, p, tn, gain_of(t), full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo)):
  match r a s:
    case True{} 1n+(+a) 2n+(+s):
      heat_ok(U32.is_lt(adv(t, p), full_of(t)), t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, two, e1, turned_ok(t, U32.is_lt(adv(t, p), full_of(t)), c, p, h, {==}), hd, hz, hb, room, wait, mine)
    case True{} 0n +s:
      idle_ok(t, warm, 0n, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, h, hb, room, mine, Inr{Inl{{==}}})
    case True{} 1n+(+a) 0n:
      idle_ok(t, warm, 1n+a, 0n, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, h, hb, room, mine, Inr{Inr{{==}}})
    case True{} 1n+(+a) 1n:
      idle_ok(t, warm, 1n+a, 1n, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, h, hb, room, mine, Inr{Inr{{==}}})
    case False{} +a +s:
      idle_ok(t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, h, hb, room, mine, Inl{not_ready(warm, m, m10, q)})



# ---- The buffer is unloaded ----

def least_of(fire: Bool) -> Nat:
  match fire:
    case True{}:
      18n
    case False{}:
      17n

def slack_of(fire: Bool, +z: Nat) -> Nat:
  match fire:
    case True{}:
      0n
    case False{}:
      z

def woken_on(+b: Pos, +no: Nat, +todo: +List<Nat>, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +b2: Pos, +h: Woken(b, no, todo, b1, no1, todo1)) -> Woken(b, no, todo, b2, 0n, M.wake(Nat.is_eq(no1, 60n), 3n, todo1)):
  match h:
    case Inl{(+e1, (+e2, +e3))}:
      Inr{({==}, (%Equal.sym(Nat, no1, no, e2) : {M.wake(Nat.is_eq(_, 60n), 3n, todo1) == M.wake(Nat.is_eq(no, 60n), 3n, todo) : +List<Nat>}
        Equal.cong(+List<Nat>, +List<Nat>, l => M.wake(Nat.is_eq(no, 60n), 3n, l), todo1, todo, e3)))}
    case Inr{(+e1, +e2)}:
      Inr{({==}, (%Equal.sym(Nat, no1, 0n, e1) : {M.wake(Nat.is_eq(_, 60n), 3n, todo1) == M.wake(Nat.is_eq(no, 60n), 3n, todo) : +List<Nat>}
        e2))}

def nom_out(t: M.Timing, +x: Nat, +c: Nat, +k: Nat, +n1: Nat, +n2: Nat, +sz: {n2 == 1n+n1 : Nat}, +h: Nom(t, T.Le(x, Nat.add(Nat.mul(40n, Nat.add(1n+k, n1)), c)))) -> Nom(t, T.Le(x, Nat.add(Nat.mul(40n, Nat.add(k, n2)), c))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      %Equal.sym(Nat, n2, 1n+n1, sz) : T.Le(x, Nat.add(Nat.mul(40n, Nat.add(k, _)), c))
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.V{3n}}}], [x, k, n1, c], (h, Unit{}), {==})

def unload_room(+mm: Nat, +k: Nat, +tt: Nat, +t1: Nat, +d: Nat, +c: Nat, +cc: Nat, +v: Nat, +z: Nat, +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +room: Room(mm, 1n+k, tt, d, c, cc, v),
  +wait: Wait(1n+k, 17n, tt, d, z), +up: Either<&2, &2, T.Le(t1, 29n), T.Le(t1, 12n+tt)>) -> Room(mm, k, t1, d, c, cc, v):
  match wait up:
    case wait Inr{+u}:
      T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.Times{2n, T.V{7n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}, T.Claim{T.V{2n}, T.Plus{T.K{12n}, T.V{7n}}}, T.Claim{T.V{2n}, T.Plus{T.K{12n}, T.V{7n}}}], [mm, k, t1, d, c, cc, v, tt], (room, (u, (u, Unit{}))), {==})
    case Inl{+w} Inl{u}:
      is_clash(Room(mm, k, t1, d, c, cc, v), w)
    case Inr{+w} Inl{+u}:
      T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{4n, T.V{3n}}}, T.Times{2n, T.V{7n}}}, T.Times{2n, T.V{8n}}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}, T.K{92n}}}, T.Claim{T.K{17n}, T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.V{8n}}}}, T.Claim{T.K{17n}, T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.V{8n}}}}], [mm, k, t1, d, c, cc, v, tt, z], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{4n, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.Times{2n, T.V{5n}}}, T.Plus{T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.V{8n}}, T.K{92n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{4n, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.V{8n}}, T.K{84n}}}, T.Claim{T.V{5n}, T.K{4n}}, T.Claim{T.V{5n}, T.K{4n}}], [mm, k, t1, d, tt, z, c, cc, v], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{4n, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{7n}}, T.K{84n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{2n, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{7n}}, T.K{82n}}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}], [mm, k, t1, d, tt, c, cc, v], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Times{2n, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{7n}}, T.K{82n}}}, [T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, T.Claim{T.V{2n}, T.K{29n}}, T.Claim{T.V{2n}, T.K{29n}}], [mm, k, t1, d, tt, c, cc, v], (room, (u, (u, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(34n, mm), Nat.mul(34n, k)), Nat.mul(2n, t1)), Nat.mul(2n, d)), Nat.mul(2n, tt)), Nat.add(Nat.add(Nat.add(c, cc), v), 82n))}, (hd, (hd, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(34n, mm), Nat.mul(34n, k)), Nat.mul(2n, t1)), Nat.mul(4n, d)), Nat.mul(2n, tt)), Nat.add(Nat.add(Nat.add(c, cc), v), 84n))}, (hz, (hz, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(34n, mm), Nat.mul(34n, k)), Nat.mul(2n, t1)), Nat.mul(4n, d)), Nat.mul(2n, tt)), Nat.mul(2n, z)), Nat.add(Nat.add(Nat.add(c, cc), v), 92n))}, (w, (w, Unit{}))), {==})

def unload_in(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +tt: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +k: Nat, +p1: U32, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +c1: Nat, +e1: Nat, +w: Nat, +tn: Nat, +y: U32,
  +core: Core(t, warm, a, s, p, c, a1, s1, p1, c1, w), +room: Room(mm, 1n+k, e1, d, c1, cc, 1n+v), +wait: Wait(1n+k, 17n, e1, d, z), +more: T.Le(tt, e1),
  +wok: Woken(b, no, todo, b1, no1, todo1), +nm: Nom(t, T.Le(Nat.add(w, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), c1)), Nat.add(Nat.mul(40n, Nat.add(1n+k, size(b1))), c))),
  +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +nw: Newest_o(e1, size(b1), pushed(b1, y), lo)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 18n, 0n, tt, b, no, todo, lo, Ov{a1, s1, k, p1, tn, pushed(b1, y), 0n, M.wake(Nat.is_eq(no1, 60n), 3n, todo1)}):
  (+e2, +n1) = nw
  (+hb, +n2) = n1
  (+far, +n3) = n2
  (+up, +n4) = n3
  (+top, +sz) = n4
  (c1, (e2, (w, (core, (hb, (unload_room(mm, k, e1, e2, d, c1, cc, 1n+v, z, hd, hz, room, wait, top),
    (Inr{T.lin(T.Claim{T.K{18n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}}, [T.Claim{T.K{29n}, T.V{0n}}], [e2, d], (far, Unit{}), {==})}, (A.le_trans(tt, e1, e2, more, up), (woken_on(b, no, todo, b1, no1, todo1, pushed(b1, y), wok),
      nom_out(t, Nat.add(w, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), c1)), c, k, size(b1), size(pushed(b1, y)), sz, nm))))))))))

def unload_at(x: Maybe<&2, Hit>, +t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +tt: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +k: Nat, +p1: U32, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +tn: Nat, +c1: Nat, +e1: Nat, +w: Nat, +ch: Chosen(can(U32.is_le(M.gap(), lo), b1), x),
  +core: Core(t, warm, a, s, p, c, a1, s1, p1, c1, w), +hb: Far_o(e1, b1, lo), +room: Room(mm, 1n+k, e1, d, c1, cc, 1n+v), +wait: Wait(1n+k, 17n, e1, d, z), +more: T.Le(tt, e1),
  +wok: Woken(b, no, todo, b1, no1, todo1), +nm: Nom(t, T.Le(Nat.add(w, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), c1)), Nat.add(Nat.mul(40n, Nat.add(1n+k, size(b1))), c))),
  +hd: T.Le(d, 1n), +hz: T.Le(z, 4n)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 18n, 0n, tt, b, no, todo, lo, mcrafted(x, a1, s1, k, p1, tn, b1, no1, todo1)):
  match x:
    case None{}:
      +far = {shut_far_o(U32.is_le(M.gap(), lo), b1, e1, lo, ch, {==}, hb) : T.Le(18n, e1)}
      (c1, (e1, (w, (core, (hb, (room, (Inr{T.lin(T.Claim{T.K{18n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}}, [T.Claim{T.K{18n}, T.V{0n}}], [e1, d], (far, Unit{}), {==})}, (more, (wok, nm)))))))))
    case Some{Hit{j, +y}}:
      (+cn, +ty) = ch
      unload_in(t, warm, a, s, m, p, c, mm, cc, v, d, z, tt, b, no, todo, lo, a1, s1, k, p1, b1, no1, todo1, c1, e1, w, j, y, core, room, wait, more, wok, nm, hd, hz,
        newest_o(U32.is_le(M.gap(), lo), b1, y, ty, e1, lo, cn, hb))

def dump_ok(fire: Bool, o: Ov, +t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +tt: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +two: Bool, +e: Bool,
  +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +h: Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 17n, z, tt, b, no, todo, lo, o)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, least_of(fire), slack_of(fire, z), tt, b, no, todo, lo, mdump(fire, o, two, e, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo))):
  match fire o:
    case True{} Ov{+a1, +s1, 0n, +p1, +tn, +b1, +no1, +todo1}:
      (+c1, +h1) = h
      (+e1, +h2) = h1
      (+w, +h3) = h2
      (+core, +h4) = h3
      (+hb, +h5) = h4
      (+room, +h6) = h5
      (wait, +h7) = h6
      (c1, (e1, (w, (core, (hb, (room, (Inl{{==}}, h7)))))))
    case True{} Ov{+a1, +s1, 1n+(+k), +p1, +tn, +b1, +no1, +todo1}:
      (+c1, +h1) = h
      (+e1, +h2) = h1
      (+w, +h3) = h2
      (+core, +h4) = h3
      (+hb, +h5) = h4
      (+room, +h6) = h5
      (+wait, +h7) = h6
      (+more, +h8) = h7
      (+wok, +nm) = h8
      unload_at(offered(two, e, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, b1), t, warm, a, s, m, p, c, mm, cc, v, d, z, tt, b, no, todo, lo, a1, s1, k, p1, b1, no1, todo1, tn, c1, e1, w,
        chosen_ok(two, e, tn, can(U32.is_le(M.gap(), lo), b1), can(U32.is_lt(M.side_gap(), lo), b1), implies(U32.is_lt(M.side_gap(), lo), U32.is_le(M.gap(), lo), lo, b1, {==}, {==})),
        core, hb, room, wait, more, wok, nm, hd, hz)
    case False{} o:
      h

def few.if(b: Bool, +m: Nat, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +tt: Nat, +q: {Nat.is_le(1n+m, 10n) == b : Bool}, +hc: T.Le(c, 39n), +hv: T.Le(v, 1n), +hcc: T.Le(cc, 39n), +room: Room(mm, m, tt, d, c, cc, v)) -> T.Le(1n+m, 10n):
  match b:
    case True{}:
      q
    case False{}:
      Empty.absurd(T.Le(1n+m, 10n), T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{61n}}, T.Times{14n, T.V{3n}}}, T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{4n}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Times{2n, T.V{6n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}}}], [c, v, cc, m, mm, tt, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{61n}}, T.Times{14n, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{101n}}, T.Times{14n, T.V{3n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{39n}}], [c, v, cc, m], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{101n}}, T.Times{14n, T.V{1n}}}, [T.Claim{T.K{130n}, T.Times{13n, T.V{1n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.V{0n}, T.K{39n}}], [c, m], ({T.lin(T.Claim{T.K{130n}, T.Times{13n, T.V{0n}}}, [T.Claim{T.K{110n}, T.Times{11n, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}], [m], ({T.lin(T.Claim{T.K{110n}, T.Times{11n, T.V{0n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}], [m], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}], [m], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}], [m], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}], [m], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.K{11n}, T.Plus{T.K{1n}, T.V{0n}}}], [m], (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), Unit{}))), {==}) : T.Le(30n, Nat.mul(3n, m))}, (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), Unit{}))), {==}) : T.Le(50n, Nat.mul(5n, m))}, (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), Unit{}))), {==}) : T.Le(70n, Nat.mul(7n, m))}, (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), Unit{}))), {==}) : T.Le(90n, Nat.mul(9n, m))}, (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), Unit{}))), {==}) : T.Le(110n, Nat.mul(11n, m))}, (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), Unit{}))), {==}) : T.Le(130n, Nat.mul(13n, m))}, (A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)), (hc, Unit{}))), {==}) : T.Le(Nat.add(c, 101n), Nat.mul(14n, m))}, (hv, (hcc, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(c, v), cc), 61n), Nat.mul(14n, m))}, (room, Unit{})), {==})))

def few_silicon(+m: Nat, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +tt: Nat, +hc: T.Le(c, 39n), +hv: T.Le(v, 1n), +hcc: T.Le(cc, 39n), +room: Room(mm, m, tt, d, c, cc, v)) -> T.Le(1n+m, 10n):
  few.if(Nat.is_le(1n+m, 10n), m, c, mm, cc, v, d, tt, {==}, hc, hv, hcc, room)

# A smelter's whole update.
def smelt_ok(+tk: B.Tick, +a: Nat, +s: Nat, +t: M.Timing, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +h: Clock(t, c, p), +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +hv: T.Le(v, 1n), +hc: T.Le(cc, 39n), +hb: Far_o(e, b, lo), +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(Nat.add(mm, m), 17n, e, d, z), +mine: Wait(m, 17n, e, d, z)) ->
    Smelted(t, B.warm_of(tk), a, s, m, p, c, mm, cc, v, d, least_of(B.fire_of(tk)), slack_of(B.fire_of(tk), z), e, b, no, todo, lo,
      msmelt(tk, a, s, m, p, tn, gain_of(t), full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo)):
  +m10 = {A.lt_of_succ_le(m, 10n, few_silicon(m, c, mm, cc, v, d, e, clock_top(t, c, p, h), hv, hc, room)) : M.Yes(Nat.is_lt(m, 10n))}
  dump_ok(B.fire_of(tk), mcook(ready(tk, m), a, s, m, p, tn, gain_of(t), full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo), t, B.warm_of(tk), a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, two, e1, hd, hz,
    cook_ok(ready(tk, m), a, s, t, B.warm_of(tk), m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, two, e1, h, m10, {==}, hd, hz, hb, room, wait, mine))



# ---- The update order, counted ----

# What an entry i counts: k below 11, that it is k; 11, that it is none of the print's; 12, one.
def wt(k: Nat, +i: Nat) -> Nat:
  match k:
    case 11n:
      M.ones(Nat.is_lt(10n, i))
    case 12n:
      1n
    case +k:
      M.ones(Nat.is_eq(i, k))

def total(+k: Nat, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{+i, rest}:
      Nat.add(wt(k, i), total(k, rest))

def add_swap(+a: Nat, +b: Nat, +c: Nat) -> {Nat.add(a, Nat.add(b, c)) == Nat.add(b, Nat.add(a, c)) : Nat}:
  Equal.trans(Nat, Nat.add(a, Nat.add(b, c)), Nat.add(Nat.add(a, b), c), Nat.add(b, Nat.add(a, c)), Equal.sym(Nat, Nat.add(Nat.add(a, b), c), Nat.add(a, Nat.add(b, c)), A.add_assoc(a, b, c)),
    (%A.add_comm(b, a) : {Nat.add(_, c) == Nat.add(b, Nat.add(a, c)) : Nat}
      A.add_assoc(b, a, c)))

def total_rev(+k: Nat, xs: +List<Nat>, +ys: +List<Nat>) -> {total(k, List.reverse.go(&2, Nat, xs, ys)) == Nat.add(total(k, xs), total(k, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      Equal.trans(Nat, total(k, List.reverse.go(&2, Nat, r, i <> ys)), Nat.add(total(k, r), Nat.add(wt(k, i), total(k, ys))), Nat.add(Nat.add(wt(k, i), total(k, r)), total(k, ys)), total_rev(k, r, i <> ys),
        Equal.trans(Nat, Nat.add(total(k, r), Nat.add(wt(k, i), total(k, ys))), Nat.add(wt(k, i), Nat.add(total(k, r), total(k, ys))), Nat.add(Nat.add(wt(k, i), total(k, r)), total(k, ys)),
          add_swap(total(k, r), wt(k, i), total(k, ys)), Equal.sym(Nat, Nat.add(Nat.add(wt(k, i), total(k, r)), total(k, ys)), Nat.add(wt(k, i), Nat.add(total(k, r), total(k, ys))), A.add_assoc(wt(k, i), total(k, r), total(k, ys)))))

def total_go(+k: Nat, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {total(k, M.swap.go(t, h, acc)) == Nat.add(wt(k, h), Nat.add(total(k, t), total(k, acc))) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, n => Nat.add(wt(k, h), n), total(k, List.reverse(&2, Nat, acc)), total(k, acc), Equal.trans(Nat, total(k, List.reverse(&2, Nat, acc)), Nat.add(total(k, acc), 0n), total(k, acc), total_rev(k, acc, Nil{}), A.add_zero(total(k, acc))))
    case Con{+x, +r}:
      Equal.trans(Nat, total(k, M.swap.go(r, x, h <> acc)), Nat.add(wt(k, x), Nat.add(total(k, r), Nat.add(wt(k, h), total(k, acc)))), Nat.add(wt(k, h), Nat.add(Nat.add(wt(k, x), total(k, r)), total(k, acc))), total_go(k, r, x, h <> acc),
        Equal.trans(Nat, Nat.add(wt(k, x), Nat.add(total(k, r), Nat.add(wt(k, h), total(k, acc)))), Nat.add(Nat.add(wt(k, x), total(k, r)), Nat.add(wt(k, h), total(k, acc))), Nat.add(wt(k, h), Nat.add(Nat.add(wt(k, x), total(k, r)), total(k, acc))),
          Equal.sym(Nat, Nat.add(Nat.add(wt(k, x), total(k, r)), Nat.add(wt(k, h), total(k, acc))), Nat.add(wt(k, x), Nat.add(total(k, r), Nat.add(wt(k, h), total(k, acc)))), A.add_assoc(wt(k, x), total(k, r), Nat.add(wt(k, h), total(k, acc)))),
          add_swap(Nat.add(wt(k, x), total(k, r)), wt(k, h), total(k, acc))))

def total_swap(+k: Nat, xs: +List<Nat>) -> {total(k, xs) == total(k, M.swap(xs)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.sym(Nat, total(k, M.swap.go(t, h, Nil{})), Nat.add(wt(k, h), total(k, t)), (%A.add_zero(total(k, t)) : {total(k, M.swap.go(t, h, Nil{})) == Nat.add(wt(k, h), _) : Nat}
        total_go(k, t, h, Nil{})))

def total_end(+k: Nat, xs: +List<Nat>, +i: Nat) -> {Nat.add(wt(k, i), total(k, xs)) == total(k, List.append(&2, Nat, xs, [i])) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %total_end(k, t, i) : {Nat.add(wt(k, i), Nat.add(wt(k, h), total(k, t))) == Nat.add(wt(k, h), _) : Nat}
      add_swap(wt(k, i), wt(k, h), total(k, t))

# A belt with a turn in this tick, or asleep and empty.
def Slot(+b: Pos, +n: Nat, +x: Nat, +y: Nat) -> Data:
  Either<&2, &2, M.Both(M.No(Nat.is_eq(n, 60n)), Same(Nat.add(x, y), 1n)), M.Both(M.Yes(Nat.is_eq(n, 60n)), M.Both({b == P0{} : Pos}, T.Le(Nat.add(x, y), 0n)))>

# u: visits that the loop has left.
def Ordn(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +x0: Nat, +x1: Nat, +x3: Nat, +x6: Nat, +x7: Nat, +x11: Nat, +x12: Nat, +y0: Nat, +y1: Nat, +y3: Nat, +y6: Nat, +y7: Nat, +y11: Nat, +y12: Nat) -> Data:
  M.Both(Same(Nat.add(x0, y0), 1n), M.Both(Same(Nat.add(x1, y1), 1n), M.Both(Slot(bo, no, x3, y3), M.Both(Slot(bc, nc, x6, y6), M.Both(Slot(bs, ns, x7, y7), M.Both(T.Le(Nat.add(x11, y11), 0n),
    M.Both(T.Le(Nat.add(x12, y12), Nat.add(5n, Nat.add(Nat.add(x3, y3), Nat.add(Nat.add(x6, y6), Nat.add(x7, y7))))), T.Le(Nat.add(x12, Nat.add(x0, x1)), u))))))))

def Ord(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +todo: +List<Nat>) -> Data:
  Ordn(u, bo, no, bc, nc, bs, ns, total(0n, todo), total(1n, todo), total(3n, todo), total(6n, todo), total(7n, todo), total(11n, todo), total(12n, todo), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))

def ord_swap(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ordn(u, bo, no, bc, nc, bs, ns, total(0n, rest), total(1n, rest), total(3n, rest), total(6n, rest), total(7n, rest), total(11n, rest), total(12n, rest), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))) -> Ord(u, bo, no, bc, nc, bs, ns, done, M.swap(rest)):
  %total_swap(0n, rest) : Ordn(u, bo, no, bc, nc, bs, ns, _, total(1n, M.swap(rest)), total(3n, M.swap(rest)), total(6n, M.swap(rest)), total(7n, M.swap(rest)), total(11n, M.swap(rest)), total(12n, M.swap(rest)), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_swap(1n, rest) : Ordn(u, bo, no, bc, nc, bs, ns, total(0n, rest), _, total(3n, M.swap(rest)), total(6n, M.swap(rest)), total(7n, M.swap(rest)), total(11n, M.swap(rest)), total(12n, M.swap(rest)), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_swap(3n, rest) : Ordn(u, bo, no, bc, nc, bs, ns, total(0n, rest), total(1n, rest), _, total(6n, M.swap(rest)), total(7n, M.swap(rest)), total(11n, M.swap(rest)), total(12n, M.swap(rest)), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_swap(6n, rest) : Ordn(u, bo, no, bc, nc, bs, ns, total(0n, rest), total(1n, rest), total(3n, rest), _, total(7n, M.swap(rest)), total(11n, M.swap(rest)), total(12n, M.swap(rest)), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_swap(7n, rest) : Ordn(u, bo, no, bc, nc, bs, ns, total(0n, rest), total(1n, rest), total(3n, rest), total(6n, rest), _, total(11n, M.swap(rest)), total(12n, M.swap(rest)), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_swap(11n, rest) : Ordn(u, bo, no, bc, nc, bs, ns, total(0n, rest), total(1n, rest), total(3n, rest), total(6n, rest), total(7n, rest), _, total(12n, M.swap(rest)), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_swap(12n, rest) : Ordn(u, bo, no, bc, nc, bs, ns, total(0n, rest), total(1n, rest), total(3n, rest), total(6n, rest), total(7n, rest), total(11n, rest), _, total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  h

def ord_wake(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ordn(u, bo, no, bc, nc, bs, ns, Nat.add(wt(0n, 3n), total(0n, rest)), Nat.add(wt(1n, 3n), total(1n, rest)), Nat.add(wt(3n, 3n), total(3n, rest)), Nat.add(wt(6n, 3n), total(6n, rest)), Nat.add(wt(7n, 3n), total(7n, rest)), Nat.add(wt(11n, 3n), total(11n, rest)), Nat.add(wt(12n, 3n), total(12n, rest)), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))) -> Ord(u, bo, no, bc, nc, bs, ns, done, List.append(&2, Nat, rest, [3n])):
  %total_end(0n, rest, 3n) : Ordn(u, bo, no, bc, nc, bs, ns, _, total(1n, List.append(&2, Nat, rest, [3n])), total(3n, List.append(&2, Nat, rest, [3n])), total(6n, List.append(&2, Nat, rest, [3n])), total(7n, List.append(&2, Nat, rest, [3n])), total(11n, List.append(&2, Nat, rest, [3n])), total(12n, List.append(&2, Nat, rest, [3n])), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_end(1n, rest, 3n) : Ordn(u, bo, no, bc, nc, bs, ns, Nat.add(wt(0n, 3n), total(0n, rest)), _, total(3n, List.append(&2, Nat, rest, [3n])), total(6n, List.append(&2, Nat, rest, [3n])), total(7n, List.append(&2, Nat, rest, [3n])), total(11n, List.append(&2, Nat, rest, [3n])), total(12n, List.append(&2, Nat, rest, [3n])), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_end(3n, rest, 3n) : Ordn(u, bo, no, bc, nc, bs, ns, Nat.add(wt(0n, 3n), total(0n, rest)), Nat.add(wt(1n, 3n), total(1n, rest)), _, total(6n, List.append(&2, Nat, rest, [3n])), total(7n, List.append(&2, Nat, rest, [3n])), total(11n, List.append(&2, Nat, rest, [3n])), total(12n, List.append(&2, Nat, rest, [3n])), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_end(6n, rest, 3n) : Ordn(u, bo, no, bc, nc, bs, ns, Nat.add(wt(0n, 3n), total(0n, rest)), Nat.add(wt(1n, 3n), total(1n, rest)), Nat.add(wt(3n, 3n), total(3n, rest)), _, total(7n, List.append(&2, Nat, rest, [3n])), total(11n, List.append(&2, Nat, rest, [3n])), total(12n, List.append(&2, Nat, rest, [3n])), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_end(7n, rest, 3n) : Ordn(u, bo, no, bc, nc, bs, ns, Nat.add(wt(0n, 3n), total(0n, rest)), Nat.add(wt(1n, 3n), total(1n, rest)), Nat.add(wt(3n, 3n), total(3n, rest)), Nat.add(wt(6n, 3n), total(6n, rest)), _, total(11n, List.append(&2, Nat, rest, [3n])), total(12n, List.append(&2, Nat, rest, [3n])), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_end(11n, rest, 3n) : Ordn(u, bo, no, bc, nc, bs, ns, Nat.add(wt(0n, 3n), total(0n, rest)), Nat.add(wt(1n, 3n), total(1n, rest)), Nat.add(wt(3n, 3n), total(3n, rest)), Nat.add(wt(6n, 3n), total(6n, rest)), Nat.add(wt(7n, 3n), total(7n, rest)), _, total(12n, List.append(&2, Nat, rest, [3n])), total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  %total_end(12n, rest, 3n) : Ordn(u, bo, no, bc, nc, bs, ns, Nat.add(wt(0n, 3n), total(0n, rest)), Nat.add(wt(1n, 3n), total(1n, rest)), Nat.add(wt(3n, 3n), total(3n, rest)), Nat.add(wt(6n, 3n), total(6n, rest)), Nat.add(wt(7n, 3n), total(7n, rest)), Nat.add(wt(11n, 3n), total(11n, rest)), _, total(0n, done), total(1n, done), total(3n, done), total(6n, done), total(7n, done), total(11n, done), total(12n, done))
  h

def turn_one(+x: Nat, +y: Nat, +h: Same(Nat.add(1n+x, y), 1n)) -> Same(Nat.add(x, 1n+y), 1n):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1n}}], [x, y], (same_l(Nat.add(1n+x, y), 1n, h), Unit{}), {==}), T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [x, y], Unit{}, {==}))

# The belt whose turn it is had one; m is its new count of idle ticks.
def slot_turn(+b: Pos, +n: Nat, +x: Nat, +y: Nat, +b1: Pos, +m: Nat, +ok: M.No(Nat.is_eq(m, 60n)), +h: Slot(b, n, 1n+x, y)) -> Slot(b1, m, x, 1n+y):
  match h:
    case Inl{(a, +s)}:
      Inl{(ok, turn_one(x, y, s))}
    case Inr{(a, (b, +s))}:
      is_clash(Slot(b1, m, x, 1n+y), s)

def slot_sleep(+b: Pos, +n: Nat, +x: Nat, +y: Nat, +m: Nat, +ok: M.Yes(Nat.is_eq(m, 60n)), +h: Slot(b, n, 1n+x, y)) -> Slot(P0{}, m, x, y):
  match h:
    case Inl{(a, +s)}:
      Inr{(ok, ({==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1n}}], [x, y], (same_l(Nat.add(1n+x, y), 1n, s), Unit{}), {==})))}
    case Inr{(a, (b, +s))}:
      is_clash(Slot(P0{}, m, x, y), s)

# Nobody has had its turn twice.
def first_turn(+b: Pos, +n: Nat, +x: Nat, +y: Nat, +h: Slot(b, n, 1n+x, y)) -> T.Le(y, 0n):
  match h:
    case Inl{(a, +s)}:
      T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.K{1n}}], [y, x], (same_l(Nat.add(1n+x, y), 1n, s), Unit{}), {==})
    case Inr{(a, (b, +s))}:
      is_clash(T.Le(y, 0n), s)

def first_one(+x: Nat, +y: Nat, +s: Same(Nat.add(1n+x, y), 1n)) -> T.Le(y, 0n):
  T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.K{1n}}], [y, x], (same_l(Nat.add(1n+x, y), 1n, s), Unit{}), {==})

def ord_turn0(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 0n <> rest)) -> M.Both(Ord(u, bo, no, bc, nc, bs, ns, 0n <> done, rest), T.Le(1n+Nat.add(total(12n, rest), Nat.add(total(0n, rest), total(1n, rest))), u)):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  ((turn_one(total(0n, rest), total(0n, done), h0), (h1, (h3, (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==})))))))), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==}))

def ord_turn1(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 1n <> rest)) -> M.Both(Ord(u, bo, no, bc, nc, bs, ns, 1n <> done, rest), T.Le(1n+Nat.add(total(12n, rest), Nat.add(total(0n, rest), total(1n, rest))), u)):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  ((h0, (turn_one(total(1n, rest), total(1n, done), h1), (h3, (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==})))))))), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==}))

def ord_turn2(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 2n <> rest)) -> Ord(u, bo, no, bc, nc, bs, ns, 2n <> done, rest):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  (h0, (h1, (h3, (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==}))))))))

def ord_turn3(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +b1: Pos, +n1: Nat, +ok: M.No(Nat.is_eq(n1, 60n)), +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 3n <> rest)) -> Ord(u, b1, n1, bc, nc, bs, ns, 3n <> done, rest):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  (h0, (h1, (slot_turn(bo, no, total(3n, rest), total(3n, done), b1, n1, ok, h3), (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==}))))))))

def ord_turn4(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 4n <> rest)) -> Ord(u, bo, no, bc, nc, bs, ns, 4n <> done, rest):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  (h0, (h1, (h3, (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==}))))))))

def ord_turn5(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 5n <> rest)) -> Ord(u, bo, no, bc, nc, bs, ns, 5n <> done, rest):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  (h0, (h1, (h3, (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==}))))))))

def ord_turn6(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +b1: Pos, +n1: Nat, +ok: M.No(Nat.is_eq(n1, 60n)), +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 6n <> rest)) -> Ord(u, bo, no, b1, n1, bs, ns, 6n <> done, rest):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  (h0, (h1, (h3, (slot_turn(bc, nc, total(6n, rest), total(6n, done), b1, n1, ok, h6), (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==}))))))))

def ord_turn7(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +b1: Pos, +n1: Nat, +ok: M.No(Nat.is_eq(n1, 60n)), +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 7n <> rest)) -> Ord(u, bo, no, bc, nc, b1, n1, 7n <> done, rest):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  (h0, (h1, (h3, (h6, (slot_turn(bs, ns, total(7n, rest), total(7n, done), b1, n1, ok, h7), (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.K{1n}, T.V{7n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.K{1n}, T.V{6n}}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==}))))))))

def ord_turn8(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 8n <> rest)) -> Ord(u, bo, no, bc, nc, bs, ns, 8n <> done, rest):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  (h0, (h1, (h3, (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==}))))))))

def ord_turn9(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 9n <> rest)) -> Ord(u, bo, no, bc, nc, bs, ns, 9n <> done, rest):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  (h0, (h1, (h3, (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==}))))))))

def ord_turn10(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 10n <> rest)) -> Ord(u, bo, no, bc, nc, bs, ns, 10n <> done, rest):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  (h0, (h1, (h3, (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==}))))))))

def ord_sleep3(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +n1: Nat, +ok: M.Yes(Nat.is_eq(n1, 60n)), +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 3n <> rest)) -> Ord(u, P0{}, n1, bc, nc, bs, ns, done, M.swap(rest)):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  ord_swap(u, P0{}, n1, bc, nc, bs, ns, done, rest, (h0, (h1, (slot_sleep(bo, no, total(3n, rest), total(3n, done), n1, ok, h3), (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==})))))))))

def ord_sleep6(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +n1: Nat, +ok: M.Yes(Nat.is_eq(n1, 60n)), +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 6n <> rest)) -> Ord(u, bo, no, P0{}, n1, bs, ns, done, M.swap(rest)):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  ord_swap(u, bo, no, P0{}, n1, bs, ns, done, rest, (h0, (h1, (h3, (slot_sleep(bc, nc, total(6n, rest), total(6n, done), n1, ok, h6), (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==})))))))))

def ord_sleep7(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +n1: Nat, +ok: M.Yes(Nat.is_eq(n1, 60n)), +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 7n <> rest)) -> Ord(u, bo, no, bc, nc, P0{}, n1, done, M.swap(rest)):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  ord_swap(u, bo, no, bc, nc, P0{}, n1, done, rest, (h0, (h1, (h3, (h6, (slot_sleep(bs, ns, total(7n, rest), total(7n, done), n1, ok, h7), (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.K{1n}, T.V{6n}}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==})))))))))

def ord_sleep8(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 8n <> rest)) -> Ord(u, bo, no, bc, nc, bs, ns, done, M.swap(rest)):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  ord_swap(u, bo, no, bc, nc, bs, ns, done, rest, (h0, (h1, (h3, (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==})))))))))

def ord_sleep9(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 9n <> rest)) -> Ord(u, bo, no, bc, nc, bs, ns, done, M.swap(rest)):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
  ord_swap(u, bo, no, bc, nc, bs, ns, done, rest, (h0, (h1, (h3, (h6, (h7, (hb, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}], [total(12n, rest), total(0n, rest), total(1n, rest), u], (hu, Unit{}), {==})))))))))

def slot_wake(b: Bool, +bo: Pos, +no: Nat, +x: Nat, +y: Nat, +b1: Pos, +e: {Nat.is_eq(no, 60n) == b : Bool}, +h: Slot(bo, no, x, y)) -> Slot(b1, 0n, Nat.add(M.ones(b), x), y):
  match b h:
    case True{} Inl{(+a, s)}:
      is_clash(Slot(b1, 0n, 1n+x, y), Equal.trans(Bool, False{}, Nat.is_eq(no, 60n), True{}, Equal.sym(Bool, Nat.is_eq(no, 60n), False{}, a), e))
    case True{} Inr{(a, (b, +s))}:
      Inl{({==}, (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [x, y], (s, Unit{}), {==}), T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}, [], [x, y], Unit{}, {==})))}
    case False{} Inl{(a, +s)}:
      Inl{({==}, s)}
    case False{} Inr{(+a, s)}:
      is_clash(Slot(b1, 0n, x, y), Equal.trans(Bool, False{}, Nat.is_eq(no, 60n), True{}, Equal.sym(Bool, Nat.is_eq(no, 60n), False{}, e), a))

def ord_push.if(b: Bool, +u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +b1: Pos, +e: {Nat.is_eq(no, 60n) == b : Bool}, +h: Ord(u, bo, no, bc, nc, bs, ns, done, rest), +hv: T.Le(1n+Nat.add(total(12n, rest), Nat.add(total(0n, rest), total(1n, rest))), u)) ->
    Ord(u, b1, 0n, bc, nc, bs, ns, done, M.wake(b, 3n, rest)):
  match b:
    case True{}:
      (+h0, +r1) = h
      (+h1, +r2) = r1
      (+h3, +r3) = r2
      (+h6, +r4) = r3
      (+h7, +r5) = r4
      (+hb, +r6) = r5
      (+hl, +hu) = r6
      ord_wake(u, b1, 0n, bc, nc, bs, ns, done, rest, (h0, (h1, (slot_wake(True{}, bo, no, total(3n, rest), total(3n, done), b1, e, h3), (h6, (h7, (hb, (
        T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}}], [total(12n, rest), total(12n, done), total(3n, rest), total(3n, done), total(6n, rest), total(6n, done), total(7n, rest), total(7n, done)], (hl, Unit{}), {==}), hv))))))))
    case False{}:
      (+h0, +r1) = h
      (+h1, +r2) = r1
      (+h3, +r3) = r2
      (+h6, +r4) = r3
      (+h7, +r5) = r4
      (+hb, +r6) = r5
      (+hl, +hu) = r6
      (h0, (h1, (slot_wake(False{}, bo, no, total(3n, rest), total(3n, done), b1, e, h3), (h6, (h7, r5)))))

def ord_woken(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rest: +List<Nat>, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +h: Ord(u, bo, no, bc, nc, bs, ns, done, rest), +hv: T.Le(1n+Nat.add(total(12n, rest), Nat.add(total(0n, rest), total(1n, rest))), u), +w: Woken(bo, no, rest, b1, no1, todo1)) ->
    Ord(u, b1, no1, bc, nc, bs, ns, done, todo1):
  match w:
    case Inl{(+e1, (+e2, +e3))}:
      %Equal.sym(Pos, b1, bo, e1) : Ord(u, _, no1, bc, nc, bs, ns, done, todo1)
      %Equal.sym(Nat, no1, no, e2) : Ord(u, bo, _, bc, nc, bs, ns, done, todo1)
      %Equal.sym(+List<Nat>, todo1, rest, e3) : Ord(u, bo, no, bc, nc, bs, ns, done, _)
      h
    case Inr{(+e1, +e2)}:
      %Equal.sym(Nat, no1, 0n, e1) : Ord(u, b1, _, bc, nc, bs, ns, done, todo1)
      %Equal.sym(+List<Nat>, todo1, M.wake(Nat.is_eq(no, 60n), 3n, rest), e2) : Ord(u, b1, 0n, bc, nc, bs, ns, done, _)
      ord_push.if(Nat.is_eq(no, 60n), u, bo, no, bc, nc, bs, ns, done, rest, b1, {==}, h, hv)



# ---- What holds after every update of a tick ----

def Ended(+d: Nat, +b: Pos, +lo: U32) -> Data:
  Either<&2, &2, T.Le(d, 0n), Ends(b, lo)>


# All about one supply belt: k and b hold its items, of which none is lost.
def Line_c(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat) -> Data:
  M.Both(Fits(k), M.Both(Belt_f(e, b, lo), M.Both(Ended(d, b, lo), M.Both(K_c(m, l, held_c(Nat.add(stock(k), size(b)), cc), g, len_f(e, b), w, d), Kept_c(m, l, zz, held_c(Nat.add(stock(k), size(b)), cc), g, w)))))

def line_bake_c(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +k1: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +cc1: Nat, +w: Nat, +w1: Nat, +d: Nat, +fit: Fits(k1),
  +le: T.Le(Nat.add(held_c(Nat.add(stock(k), size(b)), cc), w), Nat.add(held_c(Nat.add(stock(k1), size(b)), cc1), w1)), +h: Line_c(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Line_c(m, l, zz, g, k1, b, lo, e, cc1, w1, d):
  (f0, +h1) = h
  (+hb, +h2) = h1
  (+he, +h3) = h2
  (+kk, +kp) = h3
  (fit, (hb, (he, (K_more_c(m, l, held_c(Nat.add(stock(k), size(b)), cc), held_c(Nat.add(stock(k1), size(b)), cc1), g, len_f(e, b), w, w1, d, le, kk),
    Kept_more_c(m, l, zz, held_c(Nat.add(stock(k), size(b)), cc), held_c(Nat.add(stock(k1), size(b)), cc1), g, w, w1, le, kp)))))

def Lined_c(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +n: Nat, +cc: Nat, +w: Nat, +d: Nat, o: Out) -> Data:
  match o:
    case Out{+k, +b, +lo}:
      Sigma<&2, &2, Nat, +e => M.Both(Same(Nat.add(stock(k), size(b)), n), Line_c(m, l, zz, g, k, b, lo, e, cc, w, 1n+d))>

def held_up_c(+n: Nat, +n1: Nat, +cc: Nat, +le: T.Le(n, n1)) -> T.Le(held_c(n, cc), held_c(n1, cc)):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{1n}}}, [T.Claim{T.Times{39n, T.V{0n}}, T.Times{39n, T.V{2n}}}, T.Claim{T.V{0n}, T.V{2n}}], [n, cc, n1], ({T.lin(T.Claim{T.Times{39n, T.V{0n}}, T.Times{39n, T.V{1n}}}, [T.Claim{T.Times{37n, T.V{0n}}, T.Times{37n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{37n, T.V{0n}}, T.Times{37n, T.V{1n}}}, [T.Claim{T.Times{35n, T.V{0n}}, T.Times{35n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{35n, T.V{0n}}, T.Times{35n, T.V{1n}}}, [T.Claim{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, [T.Claim{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, [T.Claim{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, [T.Claim{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, [T.Claim{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, [T.Claim{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, [T.Claim{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, [T.Claim{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, [T.Claim{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], (le, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(3n, n), Nat.mul(3n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(5n, n), Nat.mul(5n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(7n, n), Nat.mul(7n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(9n, n), Nat.mul(9n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(11n, n), Nat.mul(11n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(13n, n), Nat.mul(13n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(15n, n), Nat.mul(15n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(17n, n), Nat.mul(17n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(19n, n), Nat.mul(19n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(21n, n), Nat.mul(21n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(23n, n), Nat.mul(23n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(25n, n), Nat.mul(25n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(27n, n), Nat.mul(27n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(29n, n), Nat.mul(29n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(31n, n), Nat.mul(31n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(33n, n), Nat.mul(33n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(35n, n), Nat.mul(35n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(37n, n), Nat.mul(37n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(39n, n), Nat.mul(39n, n1))}, (le, Unit{})), {==})

def line_went_c(o: Out, d: Nat, +m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +first: T.Le(d, 0n), +hl: T.Le(l, Nat.mul(2n, m)), +top: T.Le(g, Nat.mul(200n, m)),
  +went: Went(Nat.add(stock(k), size(b)), len_f(e, b), o), +h: Line_c(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Lined_c(m, l, zz, g, Nat.add(stock(k), size(b)), cc, w, d, o):
  match o d went:
    case Out{+k1, +b1, +lo1} 1n+(+d) went:
      is_clash(Lined_c(m, l, zz, g, Nat.add(stock(k), size(b)), cc, w, 1n+d, Out{k1, b1, lo1}), first)
    case Out{+k1, +b1, +lo1} 0n Inl{(+fit, (+sm, (+e1, (+hb, (+en, +le)))))}:
      (f0, +h1) = h
      (hb0, +h2) = h1
      (he0, +h3) = h2
      (+kk, +kp) = h3
      +up = {held_up_c(Nat.add(stock(k), size(b)), Nat.add(stock(k1), size(b1)), cc, same_r(Nat.add(stock(k1), size(b1)), Nat.add(stock(k), size(b)), sm)) : T.Le(held_c(Nat.add(stock(k), size(b)), cc), held_c(Nat.add(stock(k1), size(b1)), cc))}
      (e1, (sm, (fit, (hb, (Inr{en}, (K_near_c(m, l, held_c(Nat.add(stock(k), size(b)), cc), held_c(Nat.add(stock(k1), size(b1)), cc), g, len_f(e, b), len_f(e1, b1), w, up, le, top, kk),
        Kept_more_c(m, l, zz, held_c(Nat.add(stock(k), size(b)), cc), held_c(Nat.add(stock(k1), size(b1)), cc), g, w, w, A.add_le_add_r(held_c(Nat.add(stock(k), size(b)), cc), held_c(Nat.add(stock(k1), size(b1)), cc), w, up), kp)))))))
    case Out{Sk{+x1, +y1, +f1}, +b1, +lo1} 0n Inr{((+jx, +jy), (+fit, (+sm, (+e1, (+hb, (+en, +le))))))}:
      (f0, +h1) = h
      (hb0, +h2) = h1
      (he0, +h3) = h2
      (kk, +kp) = h3
      +up = {held_up_c(Nat.add(stock(k), size(b)), Nat.add(Nat.add(x1, y1), size(b1)), cc, same_r(Nat.add(Nat.add(x1, y1), size(b1)), Nat.add(stock(k), size(b)), sm)) : T.Le(held_c(Nat.add(stock(k), size(b)), cc), held_c(Nat.add(Nat.add(x1, y1), size(b1)), cc))}
      (e1, (sm, (fit, (hb, (Inr{en}, (K_jam_c(m, l, held_c(Nat.add(Nat.add(x1, y1), size(b1)), cc), g, len_f(e1, b1), w, hl,
          T.lin(T.Claim{T.K{800n}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.V{3n}}}, [T.Claim{T.K{790n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{39n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1, size(b1), cc], ({T.lin(T.Claim{T.K{790n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{39n, T.V{1n}}}}, [T.Claim{T.K{770n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{37n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{770n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{37n, T.V{1n}}}}, [T.Claim{T.K{750n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{35n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{750n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{35n, T.V{1n}}}}, [T.Claim{T.K{730n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{33n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{730n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{33n, T.V{1n}}}}, [T.Claim{T.K{710n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{31n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{710n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{31n, T.V{1n}}}}, [T.Claim{T.K{690n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{29n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{690n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{29n, T.V{1n}}}}, [T.Claim{T.K{670n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{27n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{670n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{27n, T.V{1n}}}}, [T.Claim{T.K{650n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{25n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{650n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{25n, T.V{1n}}}}, [T.Claim{T.K{630n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{23n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{630n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{23n, T.V{1n}}}}, [T.Claim{T.K{610n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{21n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{610n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{21n, T.V{1n}}}}, [T.Claim{T.K{590n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{19n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{590n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{19n, T.V{1n}}}}, [T.Claim{T.K{570n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{17n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{570n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{17n, T.V{1n}}}}, [T.Claim{T.K{550n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{15n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{550n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{15n, T.V{1n}}}}, [T.Claim{T.K{530n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{13n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{530n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{13n, T.V{1n}}}}, [T.Claim{T.K{510n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{11n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{510n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{11n, T.V{1n}}}}, [T.Claim{T.K{490n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{9n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{490n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{9n, T.V{1n}}}}, [T.Claim{T.K{470n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{7n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{470n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{7n, T.V{1n}}}}, [T.Claim{T.K{450n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{5n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{450n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{5n, T.V{1n}}}}, [T.Claim{T.K{430n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{3n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{430n}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{3n, T.V{1n}}}}, [T.Claim{T.K{410n}, T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{410n}, T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}}, [T.Claim{T.K{390n}, T.Times{39n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{390n}, T.Times{39n, T.V{0n}}}, [T.Claim{T.K{370n}, T.Times{37n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{370n}, T.Times{37n, T.V{0n}}}, [T.Claim{T.K{350n}, T.Times{35n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{350n}, T.Times{35n, T.V{0n}}}, [T.Claim{T.K{330n}, T.Times{33n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{330n}, T.Times{33n, T.V{0n}}}, [T.Claim{T.K{310n}, T.Times{31n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{310n}, T.Times{31n, T.V{0n}}}, [T.Claim{T.K{290n}, T.Times{29n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{290n}, T.Times{29n, T.V{0n}}}, [T.Claim{T.K{270n}, T.Times{27n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{270n}, T.Times{27n, T.V{0n}}}, [T.Claim{T.K{250n}, T.Times{25n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{250n}, T.Times{25n, T.V{0n}}}, [T.Claim{T.K{230n}, T.Times{23n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{230n}, T.Times{23n, T.V{0n}}}, [T.Claim{T.K{210n}, T.Times{21n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{210n}, T.Times{21n, T.V{0n}}}, [T.Claim{T.K{190n}, T.Times{19n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{190n}, T.Times{19n, T.V{0n}}}, [T.Claim{T.K{170n}, T.Times{17n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{170n}, T.Times{17n, T.V{0n}}}, [T.Claim{T.K{150n}, T.Times{15n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{150n}, T.Times{15n, T.V{0n}}}, [T.Claim{T.K{130n}, T.Times{13n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{130n}, T.Times{13n, T.V{0n}}}, [T.Claim{T.K{110n}, T.Times{11n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{110n}, T.Times{11n, T.V{0n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], (jx, (jx, (jx, Unit{}))), {==}) : T.Le(30n, Nat.mul(3n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(50n, Nat.mul(5n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(70n, Nat.mul(7n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(90n, Nat.mul(9n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(110n, Nat.mul(11n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(130n, Nat.mul(13n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(150n, Nat.mul(15n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(170n, Nat.mul(17n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(190n, Nat.mul(19n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(210n, Nat.mul(21n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(230n, Nat.mul(23n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(250n, Nat.mul(25n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(270n, Nat.mul(27n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(290n, Nat.mul(29n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(310n, Nat.mul(31n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(330n, Nat.mul(33n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(350n, Nat.mul(35n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(370n, Nat.mul(37n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(390n, Nat.mul(39n, x1))}, (jx, (jy, Unit{}))), {==}) : T.Le(410n, Nat.add(Nat.mul(40n, x1), y1))}, (jy, (jy, Unit{}))), {==}) : T.Le(430n, Nat.add(Nat.mul(40n, x1), Nat.mul(3n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(450n, Nat.add(Nat.mul(40n, x1), Nat.mul(5n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(470n, Nat.add(Nat.mul(40n, x1), Nat.mul(7n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(490n, Nat.add(Nat.mul(40n, x1), Nat.mul(9n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(510n, Nat.add(Nat.mul(40n, x1), Nat.mul(11n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(530n, Nat.add(Nat.mul(40n, x1), Nat.mul(13n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(550n, Nat.add(Nat.mul(40n, x1), Nat.mul(15n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(570n, Nat.add(Nat.mul(40n, x1), Nat.mul(17n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(590n, Nat.add(Nat.mul(40n, x1), Nat.mul(19n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(610n, Nat.add(Nat.mul(40n, x1), Nat.mul(21n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(630n, Nat.add(Nat.mul(40n, x1), Nat.mul(23n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(650n, Nat.add(Nat.mul(40n, x1), Nat.mul(25n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(670n, Nat.add(Nat.mul(40n, x1), Nat.mul(27n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(690n, Nat.add(Nat.mul(40n, x1), Nat.mul(29n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(710n, Nat.add(Nat.mul(40n, x1), Nat.mul(31n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(730n, Nat.add(Nat.mul(40n, x1), Nat.mul(33n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(750n, Nat.add(Nat.mul(40n, x1), Nat.mul(35n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(770n, Nat.add(Nat.mul(40n, x1), Nat.mul(37n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(790n, Nat.add(Nat.mul(40n, x1), Nat.mul(39n, y1)))}, (jy, Unit{})), {==}), le),
        Kept_more_c(m, l, zz, held_c(Nat.add(stock(k), size(b)), cc), held_c(Nat.add(Nat.add(x1, y1), size(b1)), cc), g, w, w, A.add_le_add_r(held_c(Nat.add(stock(k), size(b)), cc), held_c(Nat.add(Nat.add(x1, y1), size(b1)), cc), w, up), kp)))))))

def line_empty_c(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +d1: Nat, +one_: T.Le(d1, 1n), +top: T.Le(g, Nat.mul(200n, m)), +h: Line_c(m, l, zz, g, k, P0{}, lo, e, cc, w, d)) ->
    Line_c(m, l, zz, g, k, P0{}, M.one(), 0n, cc, w, d1):
  (+fit, +h1) = h
  (hb0, +h2) = h1
  (he0, +h3) = h2
  (kk, +kp) = h3
  (fit, ((Unit{}, (low_one(), Unit{})), (Inr{Unit{}}, (Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{200n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{200n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{1n, T.V{3n}}}], [g, Nat.mul(l, Nat.add(0n, d1)), m, l, Nat.mul(l, 1n)], (top, (mul_up(l, Nat.add(0n, d1), 1n, one_), (same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n)), Unit{}))), {==})}, kp))))


# All about one supply belt: k and b hold its items, of which none is lost.
def Line_s(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat) -> Data:
  M.Both(Fits(k), M.Both(Belt_f(e, b, lo), M.Both(Ended(d, b, lo), M.Both(K_s(m, l, held_s(Nat.add(stock(k), size(b)), cc), g, len_f(e, b), w, d), Kept_s(m, l, zz, held_s(Nat.add(stock(k), size(b)), cc), g, w)))))

def line_bake_s(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +k1: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +cc1: Nat, +w: Nat, +w1: Nat, +d: Nat, +fit: Fits(k1),
  +le: T.Le(Nat.add(held_s(Nat.add(stock(k), size(b)), cc), w), Nat.add(held_s(Nat.add(stock(k1), size(b)), cc1), w1)), +h: Line_s(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Line_s(m, l, zz, g, k1, b, lo, e, cc1, w1, d):
  (f0, +h1) = h
  (+hb, +h2) = h1
  (+he, +h3) = h2
  (+kk, +kp) = h3
  (fit, (hb, (he, (K_more_s(m, l, held_s(Nat.add(stock(k), size(b)), cc), held_s(Nat.add(stock(k1), size(b)), cc1), g, len_f(e, b), w, w1, d, le, kk),
    Kept_more_s(m, l, zz, held_s(Nat.add(stock(k), size(b)), cc), held_s(Nat.add(stock(k1), size(b)), cc1), g, w, w1, le, kp)))))

def Lined_s(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +n: Nat, +cc: Nat, +w: Nat, +d: Nat, o: Out) -> Data:
  match o:
    case Out{+k, +b, +lo}:
      Sigma<&2, &2, Nat, +e => M.Both(Same(Nat.add(stock(k), size(b)), n), Line_s(m, l, zz, g, k, b, lo, e, cc, w, 1n+d))>

def held_up_s(+n: Nat, +n1: Nat, +cc: Nat, +le: T.Le(n, n1)) -> T.Le(held_s(n, cc), held_s(n1, cc)):
  T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{1n}}}, [T.Claim{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{2n}}}, T.Claim{T.V{0n}, T.V{2n}}], [n, cc, n1], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, [T.Claim{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [n, n1], (le, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(3n, n), Nat.mul(3n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(5n, n), Nat.mul(5n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(7n, n), Nat.mul(7n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(9n, n), Nat.mul(9n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(11n, n), Nat.mul(11n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(13n, n), Nat.mul(13n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(15n, n), Nat.mul(15n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(17n, n), Nat.mul(17n, n1))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.mul(19n, n), Nat.mul(19n, n1))}, (le, Unit{})), {==})

def line_went_s(o: Out, d: Nat, +m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +first: T.Le(d, 0n), +hl: T.Le(l, Nat.mul(2n, m)), +top: T.Le(g, Nat.mul(100n, m)),
  +went: Went(Nat.add(stock(k), size(b)), len_f(e, b), o), +h: Line_s(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Lined_s(m, l, zz, g, Nat.add(stock(k), size(b)), cc, w, d, o):
  match o d went:
    case Out{+k1, +b1, +lo1} 1n+(+d) went:
      is_clash(Lined_s(m, l, zz, g, Nat.add(stock(k), size(b)), cc, w, 1n+d, Out{k1, b1, lo1}), first)
    case Out{+k1, +b1, +lo1} 0n Inl{(+fit, (+sm, (+e1, (+hb, (+en, +le)))))}:
      (f0, +h1) = h
      (hb0, +h2) = h1
      (he0, +h3) = h2
      (+kk, +kp) = h3
      +up = {held_up_s(Nat.add(stock(k), size(b)), Nat.add(stock(k1), size(b1)), cc, same_r(Nat.add(stock(k1), size(b1)), Nat.add(stock(k), size(b)), sm)) : T.Le(held_s(Nat.add(stock(k), size(b)), cc), held_s(Nat.add(stock(k1), size(b1)), cc))}
      (e1, (sm, (fit, (hb, (Inr{en}, (K_near_s(m, l, held_s(Nat.add(stock(k), size(b)), cc), held_s(Nat.add(stock(k1), size(b1)), cc), g, len_f(e, b), len_f(e1, b1), w, up, le, top, kk),
        Kept_more_s(m, l, zz, held_s(Nat.add(stock(k), size(b)), cc), held_s(Nat.add(stock(k1), size(b1)), cc), g, w, w, A.add_le_add_r(held_s(Nat.add(stock(k), size(b)), cc), held_s(Nat.add(stock(k1), size(b1)), cc), w, up), kp)))))))
    case Out{Sk{+x1, +y1, +f1}, +b1, +lo1} 0n Inr{((+jx, +jy), (+fit, (+sm, (+e1, (+hb, (+en, +le))))))}:
      (f0, +h1) = h
      (hb0, +h2) = h1
      (he0, +h3) = h2
      (kk, +kp) = h3
      +up = {held_up_s(Nat.add(stock(k), size(b)), Nat.add(Nat.add(x1, y1), size(b1)), cc, same_r(Nat.add(Nat.add(x1, y1), size(b1)), Nat.add(stock(k), size(b)), sm)) : T.Le(held_s(Nat.add(stock(k), size(b)), cc), held_s(Nat.add(Nat.add(x1, y1), size(b1)), cc))}
      (e1, (sm, (fit, (hb, (Inr{en}, (K_jam_s(m, l, held_s(Nat.add(Nat.add(x1, y1), size(b1)), cc), g, len_f(e1, b1), w, hl,
          T.lin(T.Claim{T.K{400n}, T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.V{3n}}}, [T.Claim{T.K{390n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{19n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1, size(b1), cc], ({T.lin(T.Claim{T.K{390n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{19n, T.V{1n}}}}, [T.Claim{T.K{370n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{17n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{370n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{17n, T.V{1n}}}}, [T.Claim{T.K{350n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{15n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{350n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{15n, T.V{1n}}}}, [T.Claim{T.K{330n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{13n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{330n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{13n, T.V{1n}}}}, [T.Claim{T.K{310n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{11n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{310n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{11n, T.V{1n}}}}, [T.Claim{T.K{290n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{9n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{290n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{9n, T.V{1n}}}}, [T.Claim{T.K{270n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{7n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{270n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{7n, T.V{1n}}}}, [T.Claim{T.K{250n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{5n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{250n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{5n, T.V{1n}}}}, [T.Claim{T.K{230n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{3n, T.V{1n}}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{230n}, T.Plus{T.Times{20n, T.V{0n}}, T.Times{3n, T.V{1n}}}}, [T.Claim{T.K{210n}, T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{210n}, T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}}, [T.Claim{T.K{190n}, T.Times{19n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{1n}}], [x1, y1], ({T.lin(T.Claim{T.K{190n}, T.Times{19n, T.V{0n}}}, [T.Claim{T.K{170n}, T.Times{17n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{170n}, T.Times{17n, T.V{0n}}}, [T.Claim{T.K{150n}, T.Times{15n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{150n}, T.Times{15n, T.V{0n}}}, [T.Claim{T.K{130n}, T.Times{13n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{130n}, T.Times{13n, T.V{0n}}}, [T.Claim{T.K{110n}, T.Times{11n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{110n}, T.Times{11n, T.V{0n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x1], (jx, (jx, (jx, Unit{}))), {==}) : T.Le(30n, Nat.mul(3n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(50n, Nat.mul(5n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(70n, Nat.mul(7n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(90n, Nat.mul(9n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(110n, Nat.mul(11n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(130n, Nat.mul(13n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(150n, Nat.mul(15n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(170n, Nat.mul(17n, x1))}, (jx, (jx, Unit{}))), {==}) : T.Le(190n, Nat.mul(19n, x1))}, (jx, (jy, Unit{}))), {==}) : T.Le(210n, Nat.add(Nat.mul(20n, x1), y1))}, (jy, (jy, Unit{}))), {==}) : T.Le(230n, Nat.add(Nat.mul(20n, x1), Nat.mul(3n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(250n, Nat.add(Nat.mul(20n, x1), Nat.mul(5n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(270n, Nat.add(Nat.mul(20n, x1), Nat.mul(7n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(290n, Nat.add(Nat.mul(20n, x1), Nat.mul(9n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(310n, Nat.add(Nat.mul(20n, x1), Nat.mul(11n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(330n, Nat.add(Nat.mul(20n, x1), Nat.mul(13n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(350n, Nat.add(Nat.mul(20n, x1), Nat.mul(15n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(370n, Nat.add(Nat.mul(20n, x1), Nat.mul(17n, y1)))}, (jy, (jy, Unit{}))), {==}) : T.Le(390n, Nat.add(Nat.mul(20n, x1), Nat.mul(19n, y1)))}, (jy, Unit{})), {==}), le),
        Kept_more_s(m, l, zz, held_s(Nat.add(stock(k), size(b)), cc), held_s(Nat.add(Nat.add(x1, y1), size(b1)), cc), g, w, w, A.add_le_add_r(held_s(Nat.add(stock(k), size(b)), cc), held_s(Nat.add(Nat.add(x1, y1), size(b1)), cc), w, up), kp)))))))

def line_empty_s(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +d1: Nat, +one_: T.Le(d1, 1n), +top: T.Le(g, Nat.mul(100n, m)), +h: Line_s(m, l, zz, g, k, P0{}, lo, e, cc, w, d)) ->
    Line_s(m, l, zz, g, k, P0{}, M.one(), 0n, cc, w, d1):
  (+fit, +h1) = h
  (hb0, +h2) = h1
  (he0, +h3) = h2
  (kk, +kp) = h3
  (fit, ((Unit{}, (low_one(), Unit{})), (Inr{Unit{}}, (Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{100n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{100n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{1n, T.V{3n}}}], [g, Nat.mul(l, Nat.add(0n, d1)), m, l, Nat.mul(l, 1n)], (top, (mul_up(l, Nat.add(0n, d1), 1n, one_), (same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n)), Unit{}))), {==})}, kp))))


# v: smelters updated so far. w: how many of them worked. If one didn't, coal or
# sand runs short, which it did before the power came on too.
def Lack(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat, +cc: Nat) -> Data:
  M.Both(Either<&2, &2, T.Le(v, w), Either<&2, &2, T.Le(held_c(nc, cc), 598n), T.Le(held_s(ns, cc), 358n)>>, Either<&2, &2, M.Yes(warm), T.Le(held_c(nc, cc), 598n)>)

def lack_a(+v: Nat, +v1: Nat, +w: Nat, +w1: Nat, +nc: Nat, +nc1: Nat, +ns: Nat, +ns1: Nat, +cc: Nat, +cc1: Nat, +on: T.Le(Nat.add(v1, w), Nat.add(v, w1)),
  +hc: T.Le(held_c(nc1, cc1), held_c(nc, cc)), +hs: T.Le(held_s(ns1, cc1), held_s(ns, cc)), a: Either<&2, &2, T.Le(v, w), Either<&2, &2, T.Le(held_c(nc, cc), 598n), T.Le(held_s(ns, cc), 358n)>>) ->
    Either<&2, &2, T.Le(v1, w1), Either<&2, &2, T.Le(held_c(nc1, cc1), 598n), T.Le(held_s(ns1, cc1), 358n)>>:
  match a:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{2n}, T.V{1n}}}], [v1, w1, v, w], (a, (on, Unit{})), {==})}
    case Inr{Inl{+a}}:
      Inr{Inl{A.le_trans(held_c(nc1, cc1), held_c(nc, cc), 598n, hc, a)}}
    case Inr{Inr{+a}}:
      Inr{Inr{A.le_trans(held_s(ns1, cc1), held_s(ns, cc), 358n, hs, a)}}

def lack_b(+warm: Bool, +nc: Nat, +nc1: Nat, +cc: Nat, +cc1: Nat, +hc: T.Le(held_c(nc1, cc1), held_c(nc, cc)), b: Either<&2, &2, M.Yes(warm), T.Le(held_c(nc, cc), 598n)>) -> Either<&2, &2, M.Yes(warm), T.Le(held_c(nc1, cc1), 598n)>:
  match b:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{A.le_trans(held_c(nc1, cc1), held_c(nc, cc), 598n, hc, a)}

def lack_go(+warm: Bool, +v: Nat, +v1: Nat, +w: Nat, +w1: Nat, +nc: Nat, +nc1: Nat, +ns: Nat, +ns1: Nat, +cc: Nat, +cc1: Nat, +on: T.Le(Nat.add(v1, w), Nat.add(v, w1)),
  +hc: T.Le(held_c(nc1, cc1), held_c(nc, cc)), +hs: T.Le(held_s(ns1, cc1), held_s(ns, cc)), +h: Lack(warm, v, w, nc, ns, cc)) -> Lack(warm, v1, w1, nc1, ns1, cc1):
  (+a, +b) = h
  (lack_a(v, v1, w, w1, nc, nc1, ns, ns1, cc, cc1, on, hc, hs, a), lack_b(warm, nc, nc1, cc, cc1, hc, b))

def lack_cold(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +nc1: Nat, +ns1: Nat, +cc: Nat, +cc1: Nat, +k: M.No(warm), +hc: T.Le(held_c(nc1, cc1), held_c(nc, cc)), b: Either<&2, &2, M.Yes(warm), T.Le(held_c(nc, cc), 598n)>) -> Lack(warm, v, w, nc1, ns1, cc1):
  match b:
    case Inl{+a}:
      is_clash(Lack(warm, v, w, nc1, ns1, cc1), Equal.trans(Bool, False{}, warm, True{}, Equal.sym(Bool, warm, False{}, k), a))
    case Inr{+a}:
      +r = {A.le_trans(held_c(nc1, cc1), held_c(nc, cc), 598n, hc, a) : T.Le(held_c(nc1, cc1), 598n)}
      (Inr{Inl{r}}, Inr{r})

# A smelter's update. a, s: what it has now; x, y: what the other one has.
def lack_bake(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +nc1: Nat, +ns: Nat, +ns1: Nat, +cc: Nat, +cc1: Nat, +wi: Nat, +a: Nat, +s: Nat, +x: Nat, +y: Nat,
  +hx: T.Le(x, 10n), +hy: T.Le(y, 10n), +nc_is: T.Le(nc1, Nat.add(Nat.add(a, x), 3n)), +ns_is: T.Le(ns1, Nat.add(Nat.add(s, y), 3n)), +c78: T.Le(cc1, 78n),
  +hc: T.Le(held_c(nc1, cc1), held_c(nc, cc)), +hs: T.Le(held_s(ns1, cc1), held_s(ns, cc)), why: Why(warm, a, s, wi), +h: Lack(warm, v, w, nc, ns, cc)) -> Lack(warm, 1n+v, Nat.add(wi, w), nc1, ns1, cc1):
  match why:
    case Inl{+k}:
      lack_go(warm, v, 1n+v, w, Nat.add(wi, w), nc, nc1, ns, ns1, cc, cc1, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}}, [T.Claim{T.K{1n}, T.V{2n}}], [v, w, wi], (k, Unit{}), {==}), hc, hs, h)
    case Inr{Inl{+k}}:
      (a0, +b) = h
      lack_cold(warm, 1n+v, Nat.add(wi, w), nc, nc1, ns1, cc, cc1, k, hc, b)
    case Inr{Inr{Inl{+k}}}:
      (a0, +b) = h
      (Inr{Inl{T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.K{598n}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.V{2n}, T.K{510n}}}, T.Claim{T.V{2n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{78n}}], [nc1, cc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.V{1n}, T.K{510n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.K{490n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.K{490n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.K{470n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.K{470n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.K{450n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.K{450n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{9n, T.V{1n}}, T.K{430n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{9n, T.V{1n}}, T.K{430n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{11n, T.V{1n}}, T.K{410n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{11n, T.V{1n}}, T.K{410n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{13n, T.V{1n}}, T.K{390n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{13n, T.V{1n}}, T.K{390n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{15n, T.V{1n}}, T.K{370n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{15n, T.V{1n}}, T.K{370n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{17n, T.V{1n}}, T.K{350n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{17n, T.V{1n}}, T.K{350n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{19n, T.V{1n}}, T.K{330n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{19n, T.V{1n}}, T.K{330n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{21n, T.V{1n}}, T.K{310n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{21n, T.V{1n}}, T.K{310n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{23n, T.V{1n}}, T.K{290n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{23n, T.V{1n}}, T.K{290n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{25n, T.V{1n}}, T.K{270n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{25n, T.V{1n}}, T.K{270n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{27n, T.V{1n}}, T.K{250n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{27n, T.V{1n}}, T.K{250n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{29n, T.V{1n}}, T.K{230n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{29n, T.V{1n}}, T.K{230n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{31n, T.V{1n}}, T.K{210n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{31n, T.V{1n}}, T.K{210n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{33n, T.V{1n}}, T.K{190n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{33n, T.V{1n}}, T.K{190n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{35n, T.V{1n}}, T.K{170n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{35n, T.V{1n}}, T.K{170n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{37n, T.V{1n}}, T.K{150n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{37n, T.V{1n}}, T.K{150n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{39n, T.V{1n}}, T.K{130n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{39n, T.V{1n}}, T.K{130n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.V{2n}, T.Times{40n, T.V{1n}}}, T.K{120n}}}, T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{10n}}], [nc1, x, a], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{3n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{3n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{5n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{5n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{7n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{7n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{9n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{9n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{11n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{11n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{13n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{13n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{15n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{15n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{17n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{17n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{19n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{19n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{21n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{21n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{23n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{23n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{25n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{25n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{27n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{27n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{29n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{29n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{31n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{31n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{33n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{33n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{35n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{35n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{37n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{37n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{39n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Plus{T.Times{39n, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.K{120n}}}, [T.Claim{T.Times{39n, T.V{0n}}, T.Plus{T.Plus{T.Times{39n, T.V{1n}}, T.Times{39n, T.V{2n}}}, T.K{117n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{1n}, T.K{0n}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{39n, T.V{0n}}, T.Plus{T.Plus{T.Times{39n, T.V{1n}}, T.Times{39n, T.V{2n}}}, T.K{117n}}}, [T.Claim{T.Times{37n, T.V{0n}}, T.Plus{T.Plus{T.Times{37n, T.V{1n}}, T.Times{37n, T.V{2n}}}, T.K{111n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{37n, T.V{0n}}, T.Plus{T.Plus{T.Times{37n, T.V{1n}}, T.Times{37n, T.V{2n}}}, T.K{111n}}}, [T.Claim{T.Times{35n, T.V{0n}}, T.Plus{T.Plus{T.Times{35n, T.V{1n}}, T.Times{35n, T.V{2n}}}, T.K{105n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{35n, T.V{0n}}, T.Plus{T.Plus{T.Times{35n, T.V{1n}}, T.Times{35n, T.V{2n}}}, T.K{105n}}}, [T.Claim{T.Times{33n, T.V{0n}}, T.Plus{T.Plus{T.Times{33n, T.V{1n}}, T.Times{33n, T.V{2n}}}, T.K{99n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{33n, T.V{0n}}, T.Plus{T.Plus{T.Times{33n, T.V{1n}}, T.Times{33n, T.V{2n}}}, T.K{99n}}}, [T.Claim{T.Times{31n, T.V{0n}}, T.Plus{T.Plus{T.Times{31n, T.V{1n}}, T.Times{31n, T.V{2n}}}, T.K{93n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{31n, T.V{0n}}, T.Plus{T.Plus{T.Times{31n, T.V{1n}}, T.Times{31n, T.V{2n}}}, T.K{93n}}}, [T.Claim{T.Times{29n, T.V{0n}}, T.Plus{T.Plus{T.Times{29n, T.V{1n}}, T.Times{29n, T.V{2n}}}, T.K{87n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.Plus{T.Plus{T.Times{29n, T.V{1n}}, T.Times{29n, T.V{2n}}}, T.K{87n}}}, [T.Claim{T.Times{27n, T.V{0n}}, T.Plus{T.Plus{T.Times{27n, T.V{1n}}, T.Times{27n, T.V{2n}}}, T.K{81n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.Plus{T.Plus{T.Times{27n, T.V{1n}}, T.Times{27n, T.V{2n}}}, T.K{81n}}}, [T.Claim{T.Times{25n, T.V{0n}}, T.Plus{T.Plus{T.Times{25n, T.V{1n}}, T.Times{25n, T.V{2n}}}, T.K{75n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.Plus{T.Plus{T.Times{25n, T.V{1n}}, T.Times{25n, T.V{2n}}}, T.K{75n}}}, [T.Claim{T.Times{23n, T.V{0n}}, T.Plus{T.Plus{T.Times{23n, T.V{1n}}, T.Times{23n, T.V{2n}}}, T.K{69n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.Plus{T.Plus{T.Times{23n, T.V{1n}}, T.Times{23n, T.V{2n}}}, T.K{69n}}}, [T.Claim{T.Times{21n, T.V{0n}}, T.Plus{T.Plus{T.Times{21n, T.V{1n}}, T.Times{21n, T.V{2n}}}, T.K{63n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.Plus{T.Plus{T.Times{21n, T.V{1n}}, T.Times{21n, T.V{2n}}}, T.K{63n}}}, [T.Claim{T.Times{19n, T.V{0n}}, T.Plus{T.Plus{T.Times{19n, T.V{1n}}, T.Times{19n, T.V{2n}}}, T.K{57n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.Plus{T.Plus{T.Times{19n, T.V{1n}}, T.Times{19n, T.V{2n}}}, T.K{57n}}}, [T.Claim{T.Times{17n, T.V{0n}}, T.Plus{T.Plus{T.Times{17n, T.V{1n}}, T.Times{17n, T.V{2n}}}, T.K{51n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.Plus{T.Plus{T.Times{17n, T.V{1n}}, T.Times{17n, T.V{2n}}}, T.K{51n}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Plus{T.Times{15n, T.V{1n}}, T.Times{15n, T.V{2n}}}, T.K{45n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Plus{T.Times{15n, T.V{1n}}, T.Times{15n, T.V{2n}}}, T.K{45n}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Plus{T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}, T.K{39n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Plus{T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}, T.K{39n}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Plus{T.Times{11n, T.V{1n}}, T.Times{11n, T.V{2n}}}, T.K{33n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Plus{T.Times{11n, T.V{1n}}, T.Times{11n, T.V{2n}}}, T.K{33n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Plus{T.Times{9n, T.V{1n}}, T.Times{9n, T.V{2n}}}, T.K{27n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Plus{T.Times{9n, T.V{1n}}, T.Times{9n, T.V{2n}}}, T.K{27n}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Plus{T.Times{7n, T.V{1n}}, T.Times{7n, T.V{2n}}}, T.K{21n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Plus{T.Times{7n, T.V{1n}}, T.Times{7n, T.V{2n}}}, T.K{21n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Plus{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{2n}}}, T.K{15n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Plus{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{2n}}}, T.K{15n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{3n, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.K{9n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{3n, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.K{9n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [nc1, a, x], (nc_is, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(3n, nc1), Nat.add(Nat.add(Nat.mul(3n, a), Nat.mul(3n, x)), 9n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(5n, nc1), Nat.add(Nat.add(Nat.mul(5n, a), Nat.mul(5n, x)), 15n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(7n, nc1), Nat.add(Nat.add(Nat.mul(7n, a), Nat.mul(7n, x)), 21n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(9n, nc1), Nat.add(Nat.add(Nat.mul(9n, a), Nat.mul(9n, x)), 27n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(11n, nc1), Nat.add(Nat.add(Nat.mul(11n, a), Nat.mul(11n, x)), 33n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(13n, nc1), Nat.add(Nat.add(Nat.mul(13n, a), Nat.mul(13n, x)), 39n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(15n, nc1), Nat.add(Nat.add(Nat.mul(15n, a), Nat.mul(15n, x)), 45n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(17n, nc1), Nat.add(Nat.add(Nat.mul(17n, a), Nat.mul(17n, x)), 51n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(19n, nc1), Nat.add(Nat.add(Nat.mul(19n, a), Nat.mul(19n, x)), 57n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(21n, nc1), Nat.add(Nat.add(Nat.mul(21n, a), Nat.mul(21n, x)), 63n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(23n, nc1), Nat.add(Nat.add(Nat.mul(23n, a), Nat.mul(23n, x)), 69n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(25n, nc1), Nat.add(Nat.add(Nat.mul(25n, a), Nat.mul(25n, x)), 75n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(27n, nc1), Nat.add(Nat.add(Nat.mul(27n, a), Nat.mul(27n, x)), 81n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(29n, nc1), Nat.add(Nat.add(Nat.mul(29n, a), Nat.mul(29n, x)), 87n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(31n, nc1), Nat.add(Nat.add(Nat.mul(31n, a), Nat.mul(31n, x)), 93n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(33n, nc1), Nat.add(Nat.add(Nat.mul(33n, a), Nat.mul(33n, x)), 99n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(35n, nc1), Nat.add(Nat.add(Nat.mul(35n, a), Nat.mul(35n, x)), 105n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(37n, nc1), Nat.add(Nat.add(Nat.mul(37n, a), Nat.mul(37n, x)), 111n))}, (nc_is, (nc_is, Unit{}))), {==}) : T.Le(Nat.mul(39n, nc1), Nat.add(Nat.add(Nat.mul(39n, a), Nat.mul(39n, x)), 117n))}, (nc_is, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(39n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(37n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(35n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(33n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(31n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(29n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(27n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(25n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(23n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(21n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(19n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(17n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(15n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(13n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(11n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(9n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(7n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(5n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(Nat.mul(3n, a), Nat.mul(40n, x)), 120n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.add(a, Nat.mul(40n, x)), 120n))}, (k, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(39n, x), 130n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(37n, x), 150n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(35n, x), 170n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(33n, x), 190n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(31n, x), 210n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(29n, x), 230n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(27n, x), 250n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(25n, x), 270n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(23n, x), 290n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(21n, x), 310n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(19n, x), 330n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(17n, x), 350n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(15n, x), 370n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(13n, x), 390n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(11n, x), 410n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(9n, x), 430n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(7n, x), 450n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(5n, x), 470n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(Nat.mul(3n, x), 490n))}, (hx, (hx, Unit{}))), {==}) : T.Le(Nat.mul(40n, nc1), Nat.add(x, 510n))}, (hx, (c78, Unit{}))), {==})}}, lack_b(warm, nc, nc1, cc, cc1, hc, b))
    case Inr{Inr{Inr{+k}}}:
      (a0, +b) = h
      (Inr{Inr{T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.K{358n}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.V{2n}, T.K{270n}}}, T.Claim{T.V{2n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{78n}}], [ns1, cc1, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.V{1n}, T.K{270n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.K{250n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [ns1, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.K{250n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.K{230n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [ns1, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.K{230n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.K{210n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [ns1, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.K{210n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{9n, T.V{1n}}, T.K{190n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [ns1, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{9n, T.V{1n}}, T.K{190n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{11n, T.V{1n}}, T.K{170n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [ns1, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{11n, T.V{1n}}, T.K{170n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{13n, T.V{1n}}, T.K{150n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [ns1, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{13n, T.V{1n}}, T.K{150n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{15n, T.V{1n}}, T.K{130n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [ns1, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{15n, T.V{1n}}, T.K{130n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{17n, T.V{1n}}, T.K{110n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [ns1, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{17n, T.V{1n}}, T.K{110n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{19n, T.V{1n}}, T.K{90n}}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [ns1, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Times{19n, T.V{1n}}, T.K{90n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.V{2n}, T.Times{20n, T.V{1n}}}, T.K{79n}}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{10n}}], [ns1, y, s], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{20n, T.V{2n}}}, T.K{79n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{3n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{77n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{3n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{77n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{5n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{75n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{5n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{75n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{7n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{73n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{7n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{73n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{9n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{71n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{9n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{71n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{11n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{69n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{11n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{69n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{13n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{67n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{13n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{67n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{15n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{65n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{15n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{65n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{17n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{63n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{17n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{63n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{19n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{61n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Plus{T.Plus{T.Times{19n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{61n}}}, [T.Claim{T.Times{19n, T.V{0n}}, T.Plus{T.Plus{T.Times{19n, T.V{1n}}, T.Times{19n, T.V{2n}}}, T.K{57n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{1n}, T.K{1n}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.Plus{T.Plus{T.Times{19n, T.V{1n}}, T.Times{19n, T.V{2n}}}, T.K{57n}}}, [T.Claim{T.Times{17n, T.V{0n}}, T.Plus{T.Plus{T.Times{17n, T.V{1n}}, T.Times{17n, T.V{2n}}}, T.K{51n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.Plus{T.Plus{T.Times{17n, T.V{1n}}, T.Times{17n, T.V{2n}}}, T.K{51n}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Plus{T.Times{15n, T.V{1n}}, T.Times{15n, T.V{2n}}}, T.K{45n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Plus{T.Times{15n, T.V{1n}}, T.Times{15n, T.V{2n}}}, T.K{45n}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Plus{T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}, T.K{39n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Plus{T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}, T.K{39n}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Plus{T.Times{11n, T.V{1n}}, T.Times{11n, T.V{2n}}}, T.K{33n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Plus{T.Times{11n, T.V{1n}}, T.Times{11n, T.V{2n}}}, T.K{33n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Plus{T.Times{9n, T.V{1n}}, T.Times{9n, T.V{2n}}}, T.K{27n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Plus{T.Times{9n, T.V{1n}}, T.Times{9n, T.V{2n}}}, T.K{27n}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Plus{T.Times{7n, T.V{1n}}, T.Times{7n, T.V{2n}}}, T.K{21n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Plus{T.Times{7n, T.V{1n}}, T.Times{7n, T.V{2n}}}, T.K{21n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Plus{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{2n}}}, T.K{15n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Plus{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{2n}}}, T.K{15n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{3n, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.K{9n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [ns1, s, y], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{3n, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.K{9n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}}], [ns1, s, y], (ns_is, (ns_is, (ns_is, Unit{}))), {==}) : T.Le(Nat.mul(3n, ns1), Nat.add(Nat.add(Nat.mul(3n, s), Nat.mul(3n, y)), 9n))}, (ns_is, (ns_is, Unit{}))), {==}) : T.Le(Nat.mul(5n, ns1), Nat.add(Nat.add(Nat.mul(5n, s), Nat.mul(5n, y)), 15n))}, (ns_is, (ns_is, Unit{}))), {==}) : T.Le(Nat.mul(7n, ns1), Nat.add(Nat.add(Nat.mul(7n, s), Nat.mul(7n, y)), 21n))}, (ns_is, (ns_is, Unit{}))), {==}) : T.Le(Nat.mul(9n, ns1), Nat.add(Nat.add(Nat.mul(9n, s), Nat.mul(9n, y)), 27n))}, (ns_is, (ns_is, Unit{}))), {==}) : T.Le(Nat.mul(11n, ns1), Nat.add(Nat.add(Nat.mul(11n, s), Nat.mul(11n, y)), 33n))}, (ns_is, (ns_is, Unit{}))), {==}) : T.Le(Nat.mul(13n, ns1), Nat.add(Nat.add(Nat.mul(13n, s), Nat.mul(13n, y)), 39n))}, (ns_is, (ns_is, Unit{}))), {==}) : T.Le(Nat.mul(15n, ns1), Nat.add(Nat.add(Nat.mul(15n, s), Nat.mul(15n, y)), 45n))}, (ns_is, (ns_is, Unit{}))), {==}) : T.Le(Nat.mul(17n, ns1), Nat.add(Nat.add(Nat.mul(17n, s), Nat.mul(17n, y)), 51n))}, (ns_is, (ns_is, Unit{}))), {==}) : T.Le(Nat.mul(19n, ns1), Nat.add(Nat.add(Nat.mul(19n, s), Nat.mul(19n, y)), 57n))}, (ns_is, (k, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.add(Nat.mul(19n, s), Nat.mul(20n, y)), 61n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.add(Nat.mul(17n, s), Nat.mul(20n, y)), 63n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.add(Nat.mul(15n, s), Nat.mul(20n, y)), 65n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.add(Nat.mul(13n, s), Nat.mul(20n, y)), 67n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.add(Nat.mul(11n, s), Nat.mul(20n, y)), 69n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.add(Nat.mul(9n, s), Nat.mul(20n, y)), 71n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.add(Nat.mul(7n, s), Nat.mul(20n, y)), 73n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.add(Nat.mul(5n, s), Nat.mul(20n, y)), 75n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.add(Nat.mul(3n, s), Nat.mul(20n, y)), 77n))}, (k, (k, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.add(s, Nat.mul(20n, y)), 79n))}, (k, (hy, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.mul(19n, y), 90n))}, (hy, (hy, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.mul(17n, y), 110n))}, (hy, (hy, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.mul(15n, y), 130n))}, (hy, (hy, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.mul(13n, y), 150n))}, (hy, (hy, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.mul(11n, y), 170n))}, (hy, (hy, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.mul(9n, y), 190n))}, (hy, (hy, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.mul(7n, y), 210n))}, (hy, (hy, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.mul(5n, y), 230n))}, (hy, (hy, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(Nat.mul(3n, y), 250n))}, (hy, (hy, Unit{}))), {==}) : T.Le(Nat.mul(20n, ns1), Nat.add(y, 270n))}, (hy, (c78, Unit{}))), {==})}}, lack_b(warm, nc, nc1, cc, cc1, hc, b))

# A smelter: p0 is its progress when the tick began, w counts 1 if it worked, v 1 if it had its turn.
def Oven(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat) -> Data:
  M.Both(Clock(t, c, p), M.Both(Did(t, p0, p, w), Either<&2, &2, T.Le(1n, v), M.Both({p == p0 : U32}, {w == 0n : Nat})>))

def oven_clock(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +h: Oven(t, p0, p, c, w, v)) -> Clock(t, c, p):
  (a, b) = h
  a

def oven_fresh.of(+p0: U32, +p: U32, +w: Nat, +v: Nat, +first: T.Le(v, 0n), e: Either<&2, &2, T.Le(1n, v), M.Both({p == p0 : U32}, {w == 0n : Nat})>) -> M.Both({p == p0 : U32}, {w == 0n : Nat}):
  match e:
    case Inl{+a}:
      is_clash(M.Both({p == p0 : U32}, {w == 0n : Nat}), A.le_trans(1n, v, 0n, a, first))
    case Inr{b}:
      b

def oven_fresh(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +first: T.Le(v, 0n), +h: Oven(t, p0, p, c, w, v)) -> M.Both({p == p0 : U32}, {w == 0n : Nat}):
  (a, +b) = h
  (d, +e) = b
  oven_fresh.of(p0, p, w, v, first, e)

def oven_bake(+t: M.Timing, +p0: U32, +p: U32, +p1: U32, +c1: Nat, +w1: Nat, +v: Nat, +cl: Clock(t, c1, p1), +did: Did(t, p, p1, w1), +same_: {p == p0 : U32}) -> Oven(t, p0, p1, c1, w1, 1n+v):
  (cl, ((%same_ : Did(t, _, p1, w1)
    did), Inl{A.zero_le(v)}))

# The outlet belt and the two buffers.
def Waits(+fire: Bool, +z: Nat, +m: Nat, v: Nat, +tt: Nat, +d: Nat) -> Data:
  match v:
    case 0n:
      Wait(m, 17n, tt, d, z)
    case 1n+v:
      Wait(m, least_of(fire), tt, d, slack_of(fire, z))

def Outlet(+fire: Bool, +z: Nat, +m1: Nat, +m2: Nat, +b: Pos, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat, +v1: Nat, +v2: Nat, +d: Nat) -> Data:
  M.Both(Far_o(tt, b, lo), M.Both(Room(m2, m1, tt, d, c1, c2, Nat.add(v1, v2)), M.Both(Waits(fire, z, m1, v1, tt, d), Waits(fire, z, m2, v2, tt, d))))

def wait_more(+m: Nat, +least: Nat, +tt: Nat, +t1: Nat, +d: Nat, +z: Nat, +le: T.Le(tt, t1), h: Wait(m, least, tt, d, z)) -> Wait(m, least, t1, d, z):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{A.le_trans(least, Nat.add(tt, Nat.add(d, z)), Nat.add(t1, Nat.add(d, z)), a, A.add_le_add_r(tt, t1, Nat.add(d, z), le))}

def waits_more(v: Nat, +fire: Bool, +z: Nat, +m: Nat, +tt: Nat, +t1: Nat, +d: Nat, +le: T.Le(tt, t1), +h: Waits(fire, z, m, v, tt, d)) -> Waits(fire, z, m, v, t1, d):
  match v:
    case 0n:
      wait_more(m, 17n, tt, t1, d, z, le, h)
    case 1n+v:
      wait_more(m, least_of(fire), tt, t1, d, slack_of(fire, z), le, h)

def wait_fire(fire: Bool, +z: Nat, +m: Nat, +tt: Nat, +d: Nat, h: Wait(m, least_of(fire), tt, d, slack_of(fire, z))) -> Wait(m, 17n, tt, d, z):
  match fire h:
    case fire Inl{a}:
      Inl{a}
    case True{} Inr{+a}:
      Inr{T.lin(T.Claim{T.K{17n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{18n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}}], [tt, d, z], (a, Unit{}), {==})}
    case False{} Inr{a}:
      Inr{a}

def waits_any(v: Nat, +fire: Bool, +z: Nat, +m: Nat, +tt: Nat, +d: Nat, +h: Waits(fire, z, m, v, tt, d)) -> Wait(m, 17n, tt, d, z):
  match v:
    case 0n:
      h
    case 1n+v:
      wait_fire(fire, z, m, tt, d, h)

def wait_both(+m1: Nat, +m2: Nat, +tt: Nat, +d: Nat, +z: Nat, a: Wait(m1, 17n, tt, d, z), b: Wait(m2, 17n, tt, d, z)) -> Wait(Nat.add(m1, m2), 17n, tt, d, z):
  match a b:
    case Inl{+x} Inl{+y}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [m1, m2], (x, (y, Unit{})), {==})}
    case Inr{x} b:
      Inr{x}
    case Inl{x} Inr{y}:
      Inr{y}

def room_swap(+m1: Nat, +m2: Nat, +tt: Nat, +d: Nat, +c1: Nat, +c2: Nat, +v: Nat, +v1: Nat, +le: T.Le(v, v1), +h: Room(m1, m2, tt, d, c2, c1, v)) -> Room(m2, m1, tt, d, c1, c2, v1):
  T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.V{7n}, T.V{6n}}, T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{1n}, T.V{0n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.V{7n}}}}}], [m2, m1, tt, d, c1, c2, v1, v], (le, (h, Unit{})), {==})

# The belt's own visit: tt comes down by one and d makes up for it.
def room_down(tt: Nat, +mm: Nat, +m: Nat, +c: Nat, +cc: Nat, +v: Nat, +z: Nat, +hz: T.Le(z, 4n), +room: Room(mm, m, tt, 0n, c, cc, v), w: Wait(Nat.add(mm, m), 17n, tt, 0n, z)) -> Room(mm, m, A.pred(tt), 1n, c, cc, v):
  match tt w:
    case 0n Inl{+a}:
      T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.K{0n}}, T.Times{2n, T.K{1n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.Plus{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m, c, cc, v], ({T.lin(T.Claim{T.Plus{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], (a, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(3n, mm), Nat.mul(3n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(5n, mm), Nat.mul(5n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(7n, mm), Nat.mul(7n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(9n, mm), Nat.mul(9n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(11n, mm), Nat.mul(11n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(13n, mm), Nat.mul(13n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(15n, mm), Nat.mul(15n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(17n, mm), Nat.mul(17n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(19n, mm), Nat.mul(19n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(21n, mm), Nat.mul(21n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(23n, mm), Nat.mul(23n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(25n, mm), Nat.mul(25n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(27n, mm), Nat.mul(27n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(29n, mm), Nat.mul(29n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(31n, mm), Nat.mul(31n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(33n, mm), Nat.mul(33n, m)), 0n)}, (a, Unit{})), {==})
    case 0n Inr{+a}:
      is_clash(Room(mm, m, 0n, 1n, c, cc, v), A.le_trans(17n, Nat.add(0n, Nat.add(0n, z)), 4n, a, hz))
    case 1n+(+k) w:
      T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.K{1n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.Plus{T.K{1n}, T.V{2n}}}, T.Times{2n, T.K{0n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}], [mm, m, k, c, cc, v], (room, Unit{}), {==})

def wait_down(tt: Nat, +m: Nat, +least: Nat, +z: Nat, h: Wait(m, least, tt, 0n, z)) -> Wait(m, least, A.pred(tt), 1n, z):
  match tt h:
    case tt Inl{a}:
      Inl{a}
    case 0n Inr{+a}:
      Inr{A.le_trans(least, z, 1n+z, a, A.le_succ(z))}
    case 1n+(+k) Inr{+a}:
      Inr{A.le_trans(least, 1n+Nat.add(k, z), Nat.add(k, 1n+z), a, A.le_of_eq(1n+Nat.add(k, z), Nat.add(k, 1n+z), Equal.sym(Nat, Nat.add(k, 1n+z), 1n+Nat.add(k, z), A.add_succ(k, z))))}

def waits_down(v: Nat, +fire: Bool, +z: Nat, +m: Nat, +tt: Nat, +h: Waits(fire, z, m, v, tt, 0n)) -> Waits(fire, z, m, v, A.pred(tt), 1n):
  match v:
    case 0n:
      wait_down(tt, m, 17n, z, h)
    case 1n+v:
      wait_down(tt, m, least_of(fire), slack_of(fire, z), h)

def outlet_down(d: Nat, +fire: Bool, +z: Nat, +m1: Nat, +m2: Nat, +b: Pos, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat, +v1: Nat, +v2: Nat, +b1: Pos, +lo1: U32, +first: T.Le(d, 0n), +hz: T.Le(z, 4n),
  +far: Far_o(A.pred(tt), b1, lo1), +h: Outlet(fire, z, m1, m2, b, lo, tt, c1, c2, v1, v2, d)) -> Outlet(fire, z, m1, m2, b1, lo1, A.pred(tt), c1, c2, v1, v2, 1n+d):
  match d:
    case 0n:
      (hb, +h1) = h
      (+room, +h2) = h1
      (+wa, +wb) = h2
      (far, (room_down(tt, m2, m1, c1, c2, Nat.add(v1, v2), z, hz, room, wait_both(m2, m1, tt, 0n, z, waits_any(v2, fire, z, m2, tt, 0n, wb), waits_any(v1, fire, z, m1, tt, 0n, wa))),
        (waits_down(v1, fire, z, m1, tt, wa), waits_down(v2, fire, z, m2, tt, wb))))
    case 1n+(+d):
      is_clash(Outlet(fire, z, m1, m2, b1, lo1, A.pred(tt), c1, c2, v1, v2, 2n+d), first)

def far_empty(+tt: Nat) -> Far_o(tt, P0{}, M.one()):
  (0n, ((Unit{}, low_one_o()), A.zero_le(tt)))

def pred_mono(a: Nat, b: Nat, +h: T.Le(a, b)) -> T.Le(A.pred(a), A.pred(b)):
  match a b:
    case 0n b:
      A.zero_le(A.pred(b))
    case 1n+a 0n:
      is_clash(T.Le(a, 0n), h)
    case 1n+a 1n+b:
      h

def far_moved(+tt: Nat, +b: Pos, +lo: U32, +u: Nat, +up: T.Le(u, tt), +h: Some_o(A.pred(u), b, lo)) -> Far_o(A.pred(tt), b, lo):
  (+e, +h1) = h
  (+hb, +le) = h1
  (e, (hb, A.le_trans(len_o(e, b), A.pred(u), A.pred(tt), le, pred_mono(u, tt, up))))

def Sent_far(+s: Nat, +tt: Nat, o: Sold) -> Data:
  match o:
    case Sold{+x, +b, +lo}:
      M.Both(Same(Nat.add(x, size(b)), s), Far_o(A.pred(tt), b, lo))

def Sent_of(b: Pos, +x: Nat, +tt: Nat) -> Data:
  match b:
    case P0{}:
      Unit
    case P1{+p}:
      Sent_far(Nat.add(x, 1n), tt, ov1(x, M.lead(p, slow(), M.one())))
    case P2{+p, +q}:
      Sent_far(Nat.add(x, 2n), tt, ov2(x, M.lead(p, slow(), M.one()), q))
    case P3{+p, +q, +r}:
      Sent_far(Nat.add(x, 3n), tt, ov3(x, M.lead(p, slow(), M.one()), q, r))

def sent_far(o: Sold, +s: Nat, +u: Nat, +tt: Nat, +up: T.Le(u, tt), +h: Sent(s, A.pred(u), o)) -> Sent_far(s, tt, o):
  match o:
    case Sold{+x, +b, +lo}:
      (+sm, +so) = h
      (sm, far_moved(tt, b, lo, u, up, so))

# The outlet belt's move, for any number of items.
def sent_ok(b: Pos, +x: Nat, +tt: Nat, +lo: U32, +h: Far_o(tt, b, lo)) -> Sent_of(b, x, tt):
  match b:
    case P0{}:
      Unit{}
    case P1{+p}:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+hp, hl) = hb
      sent_far(ov1(x, M.lead(p, slow(), M.one())), Nat.add(x, 1n), e, tt, le, ogo1(e, x, p, Nat.add(x, 1n), (A.le_refl(Nat.add(x, 1n)), A.le_refl(Nat.add(x, 1n))), hp))
    case P2{+p, +q}:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+hi, hl) = hb
      (+hp, +hq) = hi
      sent_far(ov2(x, M.lead(p, slow(), M.one()), q), Nat.add(x, 2n), 12n+e, tt, le, ogo2(e, x, p, q, Nat.add(x, 2n), (A.le_refl(Nat.add(x, 2n)), A.le_refl(Nat.add(x, 2n))), hp, hq))
    case P3{+p, +q, +r}:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+hi, hl) = hb
      (+hp, +hi2) = hi
      (+hq, +hr) = hi2
      sent_far(ov3(x, M.lead(p, slow(), M.one()), q, r), Nat.add(x, 3n), 24n+e, tt, le, ogo3(e, x, p, q, r, Nat.add(x, 3n), (A.le_refl(Nat.add(x, 3n)), A.le_refl(Nat.add(x, 3n))), hp, hq, hr))

# Nominal timing only: the work done is in the silicon sold, or still held.
# hh, c0: silicon held (40 each) and ticks to go when the tick began.
def Keep(+t: M.Timing, +hh: Nat, +c0: Nat, +w: Nat, +cc: Nat, +q: Nat, +n: Nat, +sold: Nat) -> Data:
  Nom(t, T.Le(Nat.add(Nat.add(w, hh), cc), Nat.add(Nat.mul(40n, Nat.add(sold, Nat.add(q, n))), c0)))

def keep_go(t: M.Timing, +hh: Nat, +c0: Nat, +w: Nat, +cc: Nat, +q: Nat, +n: Nat, +sold: Nat, +n1: Nat, +x: Nat, +sm: Same(Nat.add(x, n1), Nat.add(sold, n)), +h: Keep(t, hh, c0, w, cc, q, n, sold)) -> Keep(t, hh, c0, w, cc, q, n1, x):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      +s = {T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}], [sold, q, n, x, n1], (same_r(Nat.add(x, n1), Nat.add(sold, n), sm), Unit{}), {==}) : T.Le(Nat.add(sold, Nat.add(q, n)), Nat.add(x, Nat.add(q, n1)))}
      A.le_trans(Nat.add(Nat.add(w, hh), cc), Nat.add(Nat.mul(40n, Nat.add(sold, Nat.add(q, n))), c0), Nat.add(Nat.mul(40n, Nat.add(x, Nat.add(q, n1))), c0), h,
        A.add_le_add_r(Nat.mul(40n, Nat.add(sold, Nat.add(q, n))), Nat.mul(40n, Nat.add(x, Nat.add(q, n1))), c0, mul_up(40n, Nat.add(sold, Nat.add(q, n)), Nat.add(x, Nat.add(q, n1)), s)))

def forty(+s: Nat, +m: Nat, +mm: Nat, +n: Nat) -> T.Le(Nat.mul(40n, Nat.add(s, Nat.add(Nat.add(m, mm), n))), Nat.add(Nat.mul(40n, Nat.add(m, n)), Nat.mul(40n, Nat.add(s, mm)))):
  T.lin(T.Claim{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}}, T.Plus{T.Times{40n, T.Plus{T.V{1n}, T.V{3n}}}, T.Times{40n, T.Plus{T.V{0n}, T.V{2n}}}}}, [], [s, m, mm, n], Unit{}, {==})

def forty_up(+s: Nat, +m: Nat, +mm: Nat, +n: Nat) -> T.Le(Nat.add(Nat.mul(40n, Nat.add(m, n)), Nat.mul(40n, Nat.add(s, mm))), Nat.mul(40n, Nat.add(s, Nat.add(Nat.add(m, mm), n)))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{40n, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{1n}}}}}, [], [m, n, s, mm], Unit{}, {==})

# A smelter's update: m, c are its silicon and ticks to go, mm, cc the other's.
def keep_bake(t: M.Timing, +hh: Nat, +c0: Nat, +w: Nat, +wi: Nat, +c: Nat, +c1: Nat, +cc: Nat, +m: Nat, +m1: Nat, +mm: Nat, +n: Nat, +n1: Nat, +sold: Nat,
  +now: Nom(t, T.Le(Nat.add(wi, Nat.add(Nat.mul(40n, Nat.add(m, n)), c1)), Nat.add(Nat.mul(40n, Nat.add(m1, n1)), c))), +h: Keep(t, hh, c0, w, Nat.add(c, cc), Nat.add(m, mm), n, sold)) ->
    Keep(t, hh, c0, Nat.add(wi, w), Nat.add(c1, cc), Nat.add(m1, mm), n1, sold):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      +x0 = {Nat.add(m, n) : Nat}
      +x1 = {Nat.add(m1, n1) : Nat}
      +y = {Nat.add(sold, mm) : Nat}
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.V{8n}}}, T.Claim{T.Plus{T.V{7n}, T.V{8n}}, T.V{5n}}], [wi, w, hh, c1, cc, Nat.mul(40n, Nat.add(sold, Nat.add(Nat.add(m1, mm), n1))), c0, Nat.mul(40n, Nat.add(m1, n1)), Nat.mul(40n, Nat.add(sold, mm))], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{7n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{8n}, T.V{3n}}}, T.Plus{T.V{6n}, T.V{9n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{9n}, T.V{4n}}}, T.Plus{T.V{10n}, T.V{5n}}}, T.Claim{T.V{10n}, T.Plus{T.V{8n}, T.V{7n}}}], [wi, w, hh, c1, cc, c0, Nat.mul(40n, Nat.add(m1, n1)), Nat.mul(40n, Nat.add(sold, mm)), Nat.mul(40n, Nat.add(m, n)), c, Nat.mul(40n, Nat.add(sold, Nat.add(Nat.add(m, mm), n)))], (now, (h, (forty(sold, m, mm, n), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(wi, w), hh), c1), cc), Nat.add(Nat.add(c0, Nat.mul(40n, Nat.add(m1, n1))), Nat.mul(40n, Nat.add(sold, mm))))}, (forty_up(sold, m1, mm, n1), Unit{})), {==})



# ---- The whole print ----
#
# tk: the tick. m, l: the smelters owe l / m of a tick each tick. ps: ticks since the buffers were unloaded.
# p10, p20: the smelters' progress when the tick began. zc, zs: what was held as coal and as sand then.
# gc, gs: the feeds' credit. hh, c0: silicon held and ticks to go then. u: visits that the loop has left.
# Of the state after some updates it holds that there are c1, c2, ... with:
def Loop(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +u: Nat, x: St) -> Data:
  match x:
    case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, +todo, +sold, +lost}:
      Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +w1 => Sigma<&2, &2, Nat, +w2 => Sigma<&2, &2, Nat, +tt => Sigma<&2, &2, Nat, +ec => Sigma<&2, &2, Nat, +es => M.Both(Oven(t, p10, p1, c1, w1, total(0n, done)), M.Both(Oven(t, p20, p2, c2, w2, total(1n, done)), M.Both(Line_c(m, l, zc, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done)), M.Both(Line_s(m, l, zs, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done)), M.Both(Lack(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), M.Both(Outlet(B.fire_of(tk), ps, m1, m2, bo, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done)), M.Both(Keep(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold), M.Both({lost == False{} : Bool}, Ord(u, bo, no, bc, nc, bs, ns, done, todo)))))))))>>>>>>>


def slot_low(+b: Pos, +n: Nat, +x: Nat, +y: Nat, +h: Slot(b, n, x, y)) -> T.Le(y, 1n):
  match h:
    case Inl{(a, +s)}:
      T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{1n}}], [y, x], (same_l(Nat.add(x, y), 1n, s), Unit{}), {==})
    case Inr{(a, (b, +s))}:
      T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{0n}}], [y, x], (s, Unit{}), {==})

def size_most(b: Pos) -> T.Le(size(b), 3n):
  match b:
    case P0{}:
      {==}
    case P1{p}:
      {==}
    case P2{p, q}:
      {==}
    case P3{p, q, r}:
      {==}

def woken_from(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +w: Woken(bo, no, rs, b1, no1, todo1),
  +h: M.Both(Ord(u, bo, no, bc, nc, bs, ns, done, rs), T.Le(1n+Nat.add(total(12n, rs), Nat.add(total(0n, rs), total(1n, rs))), u))) -> Ord(u, b1, no1, bc, nc, bs, ns, done, todo1):
  (+a, +b) = h
  ord_woken(u, bo, no, bc, nc, bs, ns, done, rs, b1, no1, todo1, a, b, w)

def keep_re(t: M.Timing, +hh: Nat, +c0: Nat, +w: Nat, +w1: Nat, +cc: Nat, +cc1: Nat, +q: Nat, +q1: Nat, +n: Nat, +sold: Nat, +a: T.Le(w1, w), +b: T.Le(cc1, cc), +c: T.Le(q, q1), +h: Keep(t, hh, c0, w, cc, q, n, sold)) -> Keep(t, hh, c0, w1, cc1, q1, n, sold):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{3n}}], [w1, hh, cc1, Nat.mul(40n, Nat.add(sold, Nat.add(q1, n))), c0, Nat.mul(40n, Nat.add(sold, Nat.add(q, n)))], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.V{6n}}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.V{0n}, T.V{5n}}, T.Claim{T.V{2n}, T.V{6n}}], [w1, hh, cc1, c0, Nat.mul(40n, Nat.add(sold, Nat.add(q, n))), w, cc], (h, (a, (b, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(w1, hh), cc1), Nat.add(c0, Nat.mul(40n, Nat.add(sold, Nat.add(q, n)))))}, (mul_up(40n, Nat.add(sold, Nat.add(q, n)), Nat.add(sold, Nat.add(q1, n)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}}, [T.Claim{T.V{1n}, T.V{3n}}], [sold, q, n, q1], (c, Unit{}), {==})), Unit{})), {==})


def line_fits_c(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +h: Line_c(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Fits(k):
  (+a, b1) = h
  a

def line_belt_c(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +h: Line_c(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Belt_f(e, b, lo):
  (a, +b1) = h
  (+b2, b3) = b1
  b2


def line_fits_s(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +h: Line_s(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Fits(k):
  (+a, b1) = h
  a

def line_belt_s(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +h: Line_s(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Belt_f(e, b, lo):
  (a, +b1) = h
  (+b2, b3) = b1
  b2


def far_of(+fire: Bool, +z: Nat, +m1: Nat, +m2: Nat, +b: Pos, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat, +v1: Nat, +v2: Nat, +d: Nat, +h: Outlet(fire, z, m1, m2, b, lo, tt, c1, c2, v1, v2, d)) -> Far_o(tt, b, lo):
  (+a, b1) = h
  a


def ord_first0(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +od: Ord(u, bo, no, bc, nc, bs, ns, done, 0n <> rs)) -> T.Le(total(0n, done), 0n):
  (+h0, +r0) = od
  first_one(total(0n, rs), total(0n, done), h0)


def ord_low0(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +od: Ord(u, bo, no, bc, nc, bs, ns, done, rs)) -> T.Le(total(0n, done), 1n):
  (+h0, +r0) = od
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{1n}}], [total(0n, done), total(0n, rs)], (same_l(Nat.add(total(0n, rs), total(0n, done)), 1n, h0), Unit{}), {==})


def ord_first1(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +od: Ord(u, bo, no, bc, nc, bs, ns, done, 1n <> rs)) -> T.Le(total(1n, done), 0n):
  (+h0, +r0) = od
  (+h1, +r1) = r0
  first_one(total(1n, rs), total(1n, done), h1)


def ord_low1(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +od: Ord(u, bo, no, bc, nc, bs, ns, done, rs)) -> T.Le(total(1n, done), 1n):
  (+h0, +r0) = od
  (+h1, +r1) = r0
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{1n}}], [total(1n, done), total(1n, rs)], (same_l(Nat.add(total(1n, rs), total(1n, done)), 1n, h1), Unit{}), {==})


def ord_first3(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +od: Ord(u, bo, no, bc, nc, bs, ns, done, 3n <> rs)) -> T.Le(total(3n, done), 0n):
  (+h0, +r0) = od
  (+h1, +r1) = r0
  (+h3, +r2) = r1
  first_turn(bo, no, total(3n, rs), total(3n, done), h3)


def ord_low3(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +od: Ord(u, bo, no, bc, nc, bs, ns, done, rs)) -> T.Le(total(3n, done), 1n):
  (+h0, +r0) = od
  (+h1, +r1) = r0
  (+h3, +r2) = r1
  slot_low(bo, no, total(3n, rs), total(3n, done), h3)


def ord_first6(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +od: Ord(u, bo, no, bc, nc, bs, ns, done, 6n <> rs)) -> T.Le(total(6n, done), 0n):
  (+h0, +r0) = od
  (+h1, +r1) = r0
  (+h3, +r2) = r1
  (+h6, +r3) = r2
  first_turn(bc, nc, total(6n, rs), total(6n, done), h6)


def ord_low6(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +od: Ord(u, bo, no, bc, nc, bs, ns, done, rs)) -> T.Le(total(6n, done), 1n):
  (+h0, +r0) = od
  (+h1, +r1) = r0
  (+h3, +r2) = r1
  (+h6, +r3) = r2
  slot_low(bc, nc, total(6n, rs), total(6n, done), h6)


def ord_first7(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +od: Ord(u, bo, no, bc, nc, bs, ns, done, 7n <> rs)) -> T.Le(total(7n, done), 0n):
  (+h0, +r0) = od
  (+h1, +r1) = r0
  (+h3, +r2) = r1
  (+h6, +r3) = r2
  (+h7, +r4) = r3
  first_turn(bs, ns, total(7n, rs), total(7n, done), h7)


def ord_low7(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +od: Ord(u, bo, no, bc, nc, bs, ns, done, rs)) -> T.Le(total(7n, done), 1n):
  (+h0, +r0) = od
  (+h1, +r1) = r0
  (+h3, +r2) = r1
  (+h6, +r3) = r2
  (+h7, +r4) = r3
  slot_low(bs, ns, total(7n, rs), total(7n, done), h7)


def loop2(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 2n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 2n <> done, rs, sold, lost}):
  (+c1, +q1) = hy
  (+c2, +q2) = q1
  (+w1, +q3) = q2
  (+w2, +q4) = q3
  (+tt, +q5) = q4
  (+ec, +q6) = q5
  (+es, +q7) = q6
  (+k_ov1, +q8) = q7
  (+k_ov2, +q9) = q8
  (+k_lc, +q10) = q9
  (+k_ls, +q11) = q10
  (+k_lk, +q12) = q11
  (+k_ot, +q13) = q12
  (+k_kp, +q14) = q13
  (+k_nl, +od) = q14
  (c1, (c2, (w1, (w2, (tt, (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (k_ot, (k_kp, (k_nl, ord_turn2(u, bo, no, bc, nc, bs, ns, done, rs, od))))))))))))))))


def loop4(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 4n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 4n <> done, rs, sold, lost}):
  (+c1, +q1) = hy
  (+c2, +q2) = q1
  (+w1, +q3) = q2
  (+w2, +q4) = q3
  (+tt, +q5) = q4
  (+ec, +q6) = q5
  (+es, +q7) = q6
  (+k_ov1, +q8) = q7
  (+k_ov2, +q9) = q8
  (+k_lc, +q10) = q9
  (+k_ls, +q11) = q10
  (+k_lk, +q12) = q11
  (+k_ot, +q13) = q12
  (+k_kp, +q14) = q13
  (+k_nl, +od) = q14
  (c1, (c2, (w1, (w2, (tt, (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (k_ot, (k_kp, (k_nl, ord_turn4(u, bo, no, bc, nc, bs, ns, done, rs, od))))))))))))))))


def loop5(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 5n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 5n <> done, rs, sold, lost}):
  (+c1, +q1) = hy
  (+c2, +q2) = q1
  (+w1, +q3) = q2
  (+w2, +q4) = q3
  (+tt, +q5) = q4
  (+ec, +q6) = q5
  (+es, +q7) = q6
  (+k_ov1, +q8) = q7
  (+k_ov2, +q9) = q8
  (+k_lc, +q10) = q9
  (+k_ls, +q11) = q10
  (+k_lk, +q12) = q11
  (+k_ot, +q13) = q12
  (+k_kp, +q14) = q13
  (+k_nl, +od) = q14
  (c1, (c2, (w1, (w2, (tt, (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (k_ot, (k_kp, (k_nl, ord_turn5(u, bo, no, bc, nc, bs, ns, done, rs, od))))))))))))))))


def loop10(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 10n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 10n <> done, rs, sold, lost}):
  (+c1, +q1) = hy
  (+c2, +q2) = q1
  (+w1, +q3) = q2
  (+w2, +q4) = q3
  (+tt, +q5) = q4
  (+ec, +q6) = q5
  (+es, +q7) = q6
  (+k_ov1, +q8) = q7
  (+k_ov2, +q9) = q8
  (+k_lc, +q10) = q9
  (+k_ls, +q11) = q10
  (+k_lk, +q12) = q11
  (+k_ot, +q13) = q12
  (+k_kp, +q14) = q13
  (+k_nl, +od) = q14
  (c1, (c2, (w1, (w2, (tt, (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (k_ot, (k_kp, (k_nl, ord_turn10(u, bo, no, bc, nc, bs, ns, done, rs, od))))))))))))))))


def rs8(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 8n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, rest(gone, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, nap(n8), n9}, 8n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      (c1, (c2, (w1, (w2, (tt, (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (k_ot, (k_kp, (k_nl, ord_sleep8(u, bo, no, bc, nc, bs, ns, done, rs, od))))))))))))))))
    case False{}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      (c1, (c2, (w1, (w2, (tt, (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (k_ot, (k_kp, (k_nl, ord_turn8(u, bo, no, bc, nc, bs, ns, done, rs, od))))))))))))))))


def rs9(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 9n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, rest(gone, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, nap(n9)}, 9n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      (c1, (c2, (w1, (w2, (tt, (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (k_ot, (k_kp, (k_nl, ord_sleep9(u, bo, no, bc, nc, bs, ns, done, rs, od))))))))))))))))
    case False{}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      (c1, (c2, (w1, (w2, (tt, (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (k_ot, (k_kp, (k_nl, ord_turn9(u, bo, no, bc, nc, bs, ns, done, rs, od))))))))))))))))


def put6(o: Out, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +w1: Nat, +w2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +ln: Lined_c(m, l, zc, gc, Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), o), +k_ov1: Oven(t, p10, p1, c1, w1, total(0n, done)), +k_ov2: Oven(t, p20, p2, c2, w2, total(1n, done)), +k_ls: Line_s(m, l, zs, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), +k_ot: Outlet(B.fire_of(tk), ps, m1, m2, bo, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done)), +k_kp: Keep(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold), +k_nl: {lost == False{} : Bool}, +od: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 6n <> rs)) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, putc(o, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, rs, sold, lost)):
  match o:
    case Out{Sk{+x1, +x2, +fx}, +bx, +lx}:
      (+ex, +l1) = ln
      (+sm, +l2) = l1
      (c1, (c2, (w1, (w2, (tt, (ex, (es, (k_ov1, (k_ov2, (l2, (k_ls, (lack_go(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(x1, x2), size(bx)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2), Nat.add(c1, c2), A.le_refl(Nat.add(Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2))), held_up_c(Nat.add(Nat.add(x1, x2), size(bx)), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2), same_l(Nat.add(Nat.add(x1, x2), size(bx)), Nat.add(Nat.add(a1, a2), size(bc)), sm)), A.le_refl(held_s(Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2))), k_lk), (k_ot, (k_kp, (k_nl, ord_turn6(u, bo, no, bc, nc, bs, ns, done, rs, bx, 0n, {==}, od))))))))))))))))


def rs6(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +is_: {Nat.is_eq(nap(nc), 60n) == gone : Bool}, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P0{}, lc, nc, bs, ls, ns, n8, n9}, done, 6n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, rest(gone, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, P0{}, M.one(), nap(nc), bs, ls, ns, n8, n9}, 6n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      +fi = {ord_first6(1n+u, bo, no, P0{}, nc, bs, ns, done, rs, od) : T.Le(total(6n, done), 0n)}
      (c1, (c2, (w1, (w2, (tt, (0n, (es, (k_ov1, (k_ov2, (line_empty_c(m, l, zc, gc, Sk{a1, a2, f}, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), total(6n, done), A.le_trans(total(6n, done), 0n, 1n, fi, {==}), tc, k_lc), (k_ls, (k_lk, (k_ot, (k_kp, (k_nl, ord_sleep6(u, bo, no, P0{}, nc, bs, ns, done, rs, nap(nc), is_, od))))))))))))))))
    case False{}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      +fi = {ord_first6(1n+u, bo, no, P0{}, nc, bs, ns, done, rs, od) : T.Le(total(6n, done), 0n)}
      (c1, (c2, (w1, (w2, (tt, (0n, (es, (k_ov1, (k_ov2, (line_empty_c(m, l, zc, gc, Sk{a1, a2, f}, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), 1n+total(6n, done), fi, tc, k_lc), (k_ls, (k_lk, (k_ot, (k_kp, (k_nl, ord_turn6(u, bo, no, P0{}, nc, bs, ns, done, rs, P0{}, nap(nc), is_, od))))))))))))))))


def went1(+e: Nat, +k: Sk, +p: U32, +lo: U32, +fit: Fits(k), +h: Belt_f(e, P1{p}, lo)) -> Went(Nat.add(stock(k), 1n), e, mv1(k, M.lead(p, fast(), M.one()))):
  (+hp, r) = h
  go1_ok(e, k, p, Nat.add(stock(k), 1n), fit, (A.le_refl(Nat.add(stock(k), 1n)), A.le_refl(Nat.add(stock(k), 1n))), hp)

def went2(+e: Nat, +k: Sk, +p: U32, +q: U32, +lo: U32, +fit: Fits(k), +h: Belt_f(e, P2{p, q}, lo)) -> Went(Nat.add(stock(k), 2n), 5n+e, mv2(k, M.lead(p, fast(), M.one()), q)):
  (+hi, +r) = h
  (+hp, +hq) = hi
  (hl, +sp) = r
  go2_ok(e, k, p, q, Nat.add(stock(k), 2n), fit, (A.le_refl(Nat.add(stock(k), 2n)), A.le_refl(Nat.add(stock(k), 2n))), hp, hq, sp)

def went3(+e: Nat, +k: Sk, +p: U32, +q: U32, +r: U32, +lo: U32, +fit: Fits(k), +h: Belt_f(e, P3{p, q, r}, lo)) -> Went(Nat.add(stock(k), 3n), 10n+e, mv3(k, M.lead(p, fast(), M.one()), q, r)):
  (+hi, +r1) = h
  (+hp, +hi2) = hi
  (+hq, +hr) = hi2
  (hl, +ss) = r1
  (+sp, +sq) = ss
  go3_ok(e, k, p, q, r, Nat.add(stock(k), 3n), fit, (A.le_refl(Nat.add(stock(k), 3n)), A.le_refl(Nat.add(stock(k), 3n))), hp, hq, hr, sp, sq)


def loop6(bc: Pos, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 6n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, vis6(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rs, sold, lost)):
  match bc:
    case P0{}:
      rs6(Nat.is_eq(nap(nc), 60n), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, {==}, hy)
    case P1{+p}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      put6(mv1(Sk{a1, a2, f}, M.lead(p, fast(), M.one())), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P1{p}, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, c1, c2, w1, w2, tt, ec, es,
        line_went_c(mv1(Sk{a1, a2, f}, M.lead(p, fast(), M.one())), total(6n, done), m, l, zc, gc, Sk{a1, a2, f}, P1{p}, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), ord_first6(1n+u, bo, no, P1{p}, nc, bs, ns, done, rs, od), hl, tc,
          went1(ec, Sk{a1, a2, f}, p, lc, line_fits_c(m, l, zc, gc, Sk{a1, a2, f}, P1{p}, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), k_lc), line_belt_c(m, l, zc, gc, Sk{a1, a2, f}, P1{p}, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), k_lc)), k_lc),
        k_ov1, k_ov2, k_ls, k_lk, k_ot, k_kp, k_nl, od)
    case P2{+p, +q}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      put6(mv2(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P2{p, q}, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, c1, c2, w1, w2, tt, ec, es,
        line_went_c(mv2(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q), total(6n, done), m, l, zc, gc, Sk{a1, a2, f}, P2{p, q}, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), ord_first6(1n+u, bo, no, P2{p, q}, nc, bs, ns, done, rs, od), hl, tc,
          went2(ec, Sk{a1, a2, f}, p, q, lc, line_fits_c(m, l, zc, gc, Sk{a1, a2, f}, P2{p, q}, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), k_lc), line_belt_c(m, l, zc, gc, Sk{a1, a2, f}, P2{p, q}, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), k_lc)), k_lc),
        k_ov1, k_ov2, k_ls, k_lk, k_ot, k_kp, k_nl, od)
    case P3{+p, +q, +r}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      put6(mv3(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q, r), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, c1, c2, w1, w2, tt, ec, es,
        line_went_c(mv3(Sk{a1, a2, f}, M.lead(p, fast(), M.one()), q, r), total(6n, done), m, l, zc, gc, Sk{a1, a2, f}, P3{p, q, r}, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), ord_first6(1n+u, bo, no, P3{p, q, r}, nc, bs, ns, done, rs, od), hl, tc,
          went3(ec, Sk{a1, a2, f}, p, q, r, lc, line_fits_c(m, l, zc, gc, Sk{a1, a2, f}, P3{p, q, r}, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), k_lc), line_belt_c(m, l, zc, gc, Sk{a1, a2, f}, P3{p, q, r}, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), k_lc)), k_lc),
        k_ov1, k_ov2, k_ls, k_lk, k_ot, k_kp, k_nl, od)


def put7(o: Out, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +w1: Nat, +w2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +ln: Lined_s(m, l, zs, gs, Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), o), +k_ov1: Oven(t, p10, p1, c1, w1, total(0n, done)), +k_ov2: Oven(t, p20, p2, c2, w2, total(1n, done)), +k_lc: Line_c(m, l, zc, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), +k_ot: Outlet(B.fire_of(tk), ps, m1, m2, bo, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done)), +k_kp: Keep(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold), +k_nl: {lost == False{} : Bool}, +od: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 7n <> rs)) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, puts(o, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, rs, sold, lost)):
  match o:
    case Out{Sk{+x1, +x2, +fx}, +bx, +lx}:
      (+ex, +l1) = ln
      (+sm, +l2) = l1
      (c1, (c2, (w1, (w2, (tt, (ec, (ex, (k_ov1, (k_ov2, (k_lc, (l2, (lack_go(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(Nat.add(x1, x2), size(bx)), Nat.add(c1, c2), Nat.add(c1, c2), A.le_refl(Nat.add(Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2))), A.le_refl(held_c(Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2))), held_up_s(Nat.add(Nat.add(x1, x2), size(bx)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2), same_l(Nat.add(Nat.add(x1, x2), size(bx)), Nat.add(Nat.add(s1, s2), size(bs)), sm)), k_lk), (k_ot, (k_kp, (k_nl, ord_turn7(u, bo, no, bc, nc, bs, ns, done, rs, bx, 0n, {==}, od))))))))))))))))


def rs7(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +is_: {Nat.is_eq(nap(ns), 60n) == gone : Bool}, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P0{}, ls, ns, n8, n9}, done, 7n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, rest(gone, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P0{}, M.one(), nap(ns), n8, n9}, 7n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      +fi = {ord_first7(1n+u, bo, no, bc, nc, P0{}, ns, done, rs, od) : T.Le(total(7n, done), 0n)}
      (c1, (c2, (w1, (w2, (tt, (ec, (0n, (k_ov1, (k_ov2, (k_lc, (line_empty_s(m, l, zs, gs, Sk{s1, s2, h}, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), total(7n, done), A.le_trans(total(7n, done), 0n, 1n, fi, {==}), ts, k_ls), (k_lk, (k_ot, (k_kp, (k_nl, ord_sleep7(u, bo, no, bc, nc, P0{}, ns, done, rs, nap(ns), is_, od))))))))))))))))
    case False{}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      +fi = {ord_first7(1n+u, bo, no, bc, nc, P0{}, ns, done, rs, od) : T.Le(total(7n, done), 0n)}
      (c1, (c2, (w1, (w2, (tt, (ec, (0n, (k_ov1, (k_ov2, (k_lc, (line_empty_s(m, l, zs, gs, Sk{s1, s2, h}, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), 1n+total(7n, done), fi, ts, k_ls), (k_lk, (k_ot, (k_kp, (k_nl, ord_turn7(u, bo, no, bc, nc, P0{}, ns, done, rs, P0{}, nap(ns), is_, od))))))))))))))))


def loop7(bs: Pos, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 7n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, vis7(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rs, sold, lost)):
  match bs:
    case P0{}:
      rs7(Nat.is_eq(nap(ns), 60n), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, ns, n8, n9, done, rs, sold, lost, {==}, hy)
    case P1{+p}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      put7(mv1(Sk{s1, s2, h}, M.lead(p, fast(), M.one())), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P1{p}, ls, ns, n8, n9, done, rs, sold, lost, c1, c2, w1, w2, tt, ec, es,
        line_went_s(mv1(Sk{s1, s2, h}, M.lead(p, fast(), M.one())), total(7n, done), m, l, zs, gs, Sk{s1, s2, h}, P1{p}, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), ord_first7(1n+u, bo, no, bc, nc, P1{p}, ns, done, rs, od), hl, ts,
          went1(es, Sk{s1, s2, h}, p, ls, line_fits_s(m, l, zs, gs, Sk{s1, s2, h}, P1{p}, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), k_ls), line_belt_s(m, l, zs, gs, Sk{s1, s2, h}, P1{p}, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), k_ls)), k_ls),
        k_ov1, k_ov2, k_lc, k_lk, k_ot, k_kp, k_nl, od)
    case P2{+p, +q}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      put7(mv2(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P2{p, q}, ls, ns, n8, n9, done, rs, sold, lost, c1, c2, w1, w2, tt, ec, es,
        line_went_s(mv2(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q), total(7n, done), m, l, zs, gs, Sk{s1, s2, h}, P2{p, q}, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), ord_first7(1n+u, bo, no, bc, nc, P2{p, q}, ns, done, rs, od), hl, ts,
          went2(es, Sk{s1, s2, h}, p, q, ls, line_fits_s(m, l, zs, gs, Sk{s1, s2, h}, P2{p, q}, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), k_ls), line_belt_s(m, l, zs, gs, Sk{s1, s2, h}, P2{p, q}, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), k_ls)), k_ls),
        k_ov1, k_ov2, k_lc, k_lk, k_ot, k_kp, k_nl, od)
    case P3{+p, +q, +r}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      put7(mv3(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q, r), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, P3{p, q, r}, ls, ns, n8, n9, done, rs, sold, lost, c1, c2, w1, w2, tt, ec, es,
        line_went_s(mv3(Sk{s1, s2, h}, M.lead(p, fast(), M.one()), q, r), total(7n, done), m, l, zs, gs, Sk{s1, s2, h}, P3{p, q, r}, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), ord_first7(1n+u, bo, no, bc, nc, P3{p, q, r}, ns, done, rs, od), hl, ts,
          went3(es, Sk{s1, s2, h}, p, q, r, ls, line_fits_s(m, l, zs, gs, Sk{s1, s2, h}, P3{p, q, r}, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), k_ls), line_belt_s(m, l, zs, gs, Sk{s1, s2, h}, P3{p, q, r}, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), k_ls)), k_ls),
        k_ov1, k_ov2, k_lc, k_lk, k_ot, k_kp, k_nl, od)


def put3(o: Sold, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +w1: Nat, +w2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +sn: Sent_far(Nat.add(sold, size(bo)), tt, o), +k_ov1: Oven(t, p10, p1, c1, w1, total(0n, done)), +k_ov2: Oven(t, p20, p2, c2, w2, total(1n, done)), +k_lc: Line_c(m, l, zc, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done)), +k_ls: Line_s(m, l, zs, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), +k_ot: Outlet(B.fire_of(tk), ps, m1, m2, bo, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done)), +k_kp: Keep(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold), +k_nl: {lost == False{} : Bool}, +od: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 3n <> rs)) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, puto(o, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, lost)):
  match o:
    case Sold{+x, +bx, +lx}:
      (+sm, +fr) = sn
      (c1, (c2, (w1, (w2, (A.pred(tt), (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (outlet_down(total(3n, done), B.fire_of(tk), ps, m1, m2, bo, lo, tt, c1, c2, total(0n, done), total(1n, done), bx, lx, ord_first3(1n+u, bo, no, bc, nc, bs, ns, done, rs, od), hz, fr, k_ot), (keep_go(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold, size(bx), x, sm, k_kp), (k_nl, ord_turn3(u, bo, no, bc, nc, bs, ns, done, rs, bx, 0n, {==}, od))))))))))))))))


def outlet_still(+fire: Bool, +z: Nat, +m1: Nat, +m2: Nat, +b: Pos, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat, +v1: Nat, +v2: Nat, +d: Nat, +h: Outlet(fire, z, m1, m2, b, lo, tt, c1, c2, v1, v2, d)) -> Outlet(fire, z, m1, m2, P0{}, M.one(), tt, c1, c2, v1, v2, d):
  (a, +b1) = h
  (far_empty(tt), b1)

def rest3(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +is_: {Nat.is_eq(nap(no), 60n) == gone : Bool}, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 3n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, rest(gone, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, P0{}, M.one(), nap(no), bc, lc, nc, bs, ls, ns, n8, n9}, 3n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      (c1, (c2, (w1, (w2, (tt, (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (outlet_still(B.fire_of(tk), ps, m1, m2, P0{}, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done), k_ot), (k_kp, (k_nl, ord_sleep3(u, P0{}, no, bc, nc, bs, ns, done, rs, nap(no), is_, od))))))))))))))))
    case False{}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      (c1, (c2, (w1, (w2, (A.pred(tt), (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (outlet_down(total(3n, done), B.fire_of(tk), ps, m1, m2, P0{}, lo, tt, c1, c2, total(0n, done), total(1n, done), P0{}, M.one(), ord_first3(1n+u, P0{}, no, bc, nc, bs, ns, done, rs, od), hz, far_empty(A.pred(tt)), k_ot), (k_kp, (k_nl, ord_turn3(u, P0{}, no, bc, nc, bs, ns, done, rs, P0{}, nap(no), is_, od))))))))))))))))


def loop3(bo: Pos, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 3n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, vis3(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rs, sold, lost)):
  match bo:
    case P0{}:
      rest3(Nat.is_eq(nap(no), 60n), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, {==}, hy)
    case P1{+p}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      put3(ov1(sold, M.lead(p, slow(), M.one())), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, c1, c2, w1, w2, tt, ec, es, sent_ok(P1{p}, sold, tt, lo, far_of(B.fire_of(tk), ps, m1, m2, P1{p}, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done), k_ot)), k_ov1, k_ov2, k_lc, k_ls, k_lk, k_ot, k_kp, k_nl, od)
    case P2{+p, +q}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      put3(ov2(sold, M.lead(p, slow(), M.one()), q), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, c1, c2, w1, w2, tt, ec, es, sent_ok(P2{p, q}, sold, tt, lo, far_of(B.fire_of(tk), ps, m1, m2, P2{p, q}, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done), k_ot)), k_ov1, k_ov2, k_lc, k_ls, k_lk, k_ot, k_kp, k_nl, od)
    case P3{+p, +q, +r}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      put3(ov3(sold, M.lead(p, slow(), M.one()), q, r), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, c1, c2, w1, w2, tt, ec, es, sent_ok(P3{p, q, r}, sold, tt, lo, far_of(B.fire_of(tk), ps, m1, m2, P3{p, q, r}, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done), k_ot)), k_ov1, k_ov2, k_lc, k_ls, k_lk, k_ot, k_kp, k_nl, od)


def bake0(o: Ov, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +w1: Nat, +w2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +pe: {p1 == p10 : U32}, +w0: T.Le(w1, 0n), +oct: T.Le(c2, 39n), +of_c: Fits(Sk{a1, a2, f}), +of_s: Fits(Sk{s1, s2, h}),
  +w_o: Waits(B.fire_of(tk), ps, m2, total(1n, done), tt, total(3n, done)), +sm: Smelted(t, B.warm_of(tk), a1, s1, m1, p1, c1, m2, c2, Nat.add(total(0n, done), total(1n, done)), total(3n, done), least_of(B.fire_of(tk)), slack_of(B.fire_of(tk), ps), tt, bo, no, rs, lo, o), +k_ov1: Oven(t, p10, p1, c1, w1, total(0n, done)), +k_ov2: Oven(t, p20, p2, c2, w2, total(1n, done)), +k_lc: Line_c(m, l, zc, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done)), +k_ls: Line_s(m, l, zs, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), +k_kp: Keep(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold), +k_nl: {lost == False{} : Bool}, +od: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 0n <> rs)) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, puth1(o, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)):
  match o:
    case Ov{+ax, +sx, +mx, +px, +tx, +bx, +nx, +rx}:
      (+ofc0, +ofc) = of_c
      (+ofs0, +ofs) = of_s
      (+cx, +j1) = sm
      (+tx1, +j2) = j1
      (+wx, +j3) = j2
      (+core, +j4) = j3
      (+cl, +g1) = core
      (+did, +g2) = g1
      (+ls_, +g3) = g2
      (+la, +lsx) = ls_
      (+hc_, +g4) = g3
      (+hc1, +hc2) = hc_
      (+hs_, +why) = g4
      (+hs1, +hs2) = hs_
      (+far, +j5) = j4
      (+room, +j6) = j5
      (+wt, +j7) = j6
      (+more, +j8) = j7
      (+wok, +nm) = j8
      +fit_c = {(A.le_trans(ax, a1, 10n, la, ofc0), ofc) : Fits(Sk{ax, a2, f})}
      +fit_s = {(A.le_trans(sx, s1, 10n, lsx, ofs0), ofs) : Fits(Sk{sx, s2, h})}
      (cx, (c2, (wx, (w2, (tx1, (ec, (es, (oven_bake(t, p10, p1, px, cx, wx, total(0n, done), cl, did, pe), (k_ov2, (line_bake_c(m, l, zc, gc, Sk{a1, a2, f}, Sk{ax, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(cx, c2), Nat.add(w1, w2), Nat.add(wx, w2), total(6n, done), fit_c, T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{7n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{8n}, T.V{4n}}}, T.Plus{T.V{9n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{3n}}, T.Plus{T.Times{40n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Claim{T.V{5n}, T.K{0n}}], [a1, a2, size(bc), c1, c2, w1, w2, ax, cx, wx], (hc1, (w0, Unit{})), {==}), k_lc), (line_bake_s(m, l, zs, gs, Sk{s1, s2, h}, Sk{sx, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(cx, c2), Nat.add(w1, w2), Nat.add(wx, w2), total(7n, done), fit_s, T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Plus{T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{7n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{8n}, T.V{4n}}}, T.Plus{T.V{9n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{3n}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Claim{T.V{5n}, T.K{0n}}], [s1, s2, size(bs), c1, c2, w1, w2, sx, cx, wx], (hs1, (w0, Unit{})), {==}), k_ls), (lack_go(B.warm_of(tk), 1n+Nat.add(total(0n, done), total(1n, done)), Nat.add(1n+total(0n, done), total(1n, done)), Nat.add(wx, Nat.add(w1, w2)), Nat.add(wx, w2), Nat.add(Nat.add(ax, a2), size(bc)), Nat.add(Nat.add(ax, a2), size(bc)), Nat.add(Nat.add(sx, s2), size(bs)), Nat.add(Nat.add(sx, s2), size(bs)), Nat.add(cx, c2), Nat.add(cx, c2), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{4n}}}}, [T.Claim{T.V{3n}, T.K{0n}}], [total(0n, done), total(1n, done), wx, w1, w2], (w0, Unit{}), {==}), A.le_refl(held_c(Nat.add(Nat.add(ax, a2), size(bc)), Nat.add(cx, c2))), A.le_refl(held_s(Nat.add(Nat.add(sx, s2), size(bs)), Nat.add(cx, c2))), lack_bake(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(ax, a2), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(Nat.add(sx, s2), size(bs)), Nat.add(c1, c2), Nat.add(cx, c2), wx, ax, sx, a2, s2, ofc, ofs, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{3n}}}, [T.Claim{T.V{2n}, T.K{3n}}], [ax, a2, size(bc)], (size_most(bc), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{3n}}}, [T.Claim{T.V{2n}, T.K{3n}}], [sx, s2, size(bs)], (size_most(bs), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{78n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}], [cx, c2], (clock_top(t, cx, px, cl), (oct, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{6n}, T.V{4n}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{3n}}, T.Plus{T.Times{40n, T.V{5n}}, T.V{6n}}}], [ax, a2, size(bc), cx, c2, a1, c1], (hc2, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{6n}, T.V{4n}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{3n}}, T.Plus{T.Times{20n, T.V{5n}}, T.V{6n}}}], [sx, s2, size(bs), cx, c2, s1, c1], (hs2, Unit{}), {==}), why, k_lk)), ((far, (room, (wt, waits_more(total(1n, done), B.fire_of(tk), ps, m2, tt, tx1, total(3n, done), more, w_o)))), (keep_re(t, hh, c0, Nat.add(wx, Nat.add(w1, w2)), Nat.add(wx, w2), Nat.add(cx, c2), Nat.add(cx, c2), Nat.add(mx, m2), Nat.add(mx, m2), size(bx), sold, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}}, [], [wx, w2, w1], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{0n}, T.V{1n}}}, [], [cx, c2], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{0n}, T.V{1n}}}, [], [mx, m2], Unit{}, {==}), keep_bake(t, hh, c0, Nat.add(w1, w2), wx, c1, cx, c2, m1, mx, m2, size(bo), size(bx), sold, nm, k_kp)), (k_nl, woken_from(u, bo, no, bc, nc, bs, ns, 0n <> done, rs, bx, nx, rx, wok, ord_turn0(u, bo, no, bc, nc, bs, ns, done, rs, od)))))))))))))))))


def enter0(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e1: Bool, +e2: Bool, +c1: Nat, +c2: Nat, +w1: Nat, +w2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +fresh: M.Both({p1 == p10 : U32}, {w1 == 0n : Nat}), +k_ov1: Oven(t, p10, p1, c1, w1, total(0n, done)), +k_ov2: Oven(t, p20, p2, c2, w2, total(1n, done)), +k_lc: Line_c(m, l, zc, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done)), +k_ls: Line_s(m, l, zs, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), +k_ot: Outlet(B.fire_of(tk), ps, m1, m2, bo, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done)), +k_kp: Keep(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold), +k_nl: {lost == False{} : Bool}, +od: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 0n <> rs)) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, vis0(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, gain_of(t), full_of(t), e1, e2, tk, done, rs, sold, lost)):
  (+pe, +we) = fresh
  (+far, +i1) = k_ot
  (+room, +i2) = i1
  (+wa, +wb) = i2
  +d1 = {ord_low3(1n+u, bo, no, bc, nc, bs, ns, done, 0n <> rs, od) : T.Le(total(3n, done), 1n)}
  +fi = {ord_first0(1n+u, bo, no, bc, nc, bs, ns, done, rs, od) : T.Le(total(0n, done), 0n)}
  +lv = {ord_low1(1n+u, bo, no, bc, nc, bs, ns, done, 0n <> rs, od) : T.Le(total(1n, done), 1n)}
  +oct = {clock_top(t, c2, p2, oven_clock(t, p20, p2, c2, w2, total(1n, done), k_ov2)) : T.Le(c2, 39n)}
  bake0(msmelt(tk, a1, s1, m1, p1, t1, gain_of(t), full_of(t), False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, rs), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, c1, c2, w1, w2, tt, ec, es, pe, A.le_of_eq(w1, 0n, we), oct,
    line_fits_c(m, l, zc, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), k_lc), line_fits_s(m, l, zs, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), k_ls), wb,
    smelt_ok(tk, a1, s1, t, m1, p1, c1, m2, c2, Nat.add(total(0n, done), total(1n, done)), total(3n, done), ps, tt, bo, no, rs, lo, t1, False{}, e1, oven_clock(t, p10, p1, c1, w1, total(0n, done), k_ov1), d1, hz,
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{1n}}], [total(0n, done), total(1n, done)], (fi, (lv, Unit{})), {==}), oct, far, room,
      wait_both(m2, m1, tt, total(3n, done), ps, waits_any(total(1n, done), B.fire_of(tk), ps, m2, tt, total(3n, done), wb), waits_any(total(0n, done), B.fire_of(tk), ps, m1, tt, total(3n, done), wa)),
      waits_any(total(0n, done), B.fire_of(tk), ps, m1, tt, total(3n, done), wa)),
    k_ov1, k_ov2, k_lc, k_ls, k_lk, k_kp, k_nl, od)


def loop0(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e1: Bool, +e2: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 0n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, vis0(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, gain_of(t), full_of(t), e1, e2, tk, done, rs, sold, lost)):
  (+c1, +q1) = hy
  (+c2, +q2) = q1
  (+w1, +q3) = q2
  (+w2, +q4) = q3
  (+tt, +q5) = q4
  (+ec, +q6) = q5
  (+es, +q7) = q6
  (+k_ov1, +q8) = q7
  (+k_ov2, +q9) = q8
  (+k_lc, +q10) = q9
  (+k_ls, +q11) = q10
  (+k_lk, +q12) = q11
  (+k_ot, +q13) = q12
  (+k_kp, +q14) = q13
  (+k_nl, +od) = q14
  enter0(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, e1, e2, c1, c2, w1, w2, tt, ec, es, oven_fresh(t, p10, p1, c1, w1, total(0n, done), ord_first0(1n+u, bo, no, bc, nc, bs, ns, done, rs, od), k_ov1), k_ov1, k_ov2, k_lc, k_ls, k_lk, k_ot, k_kp, k_nl, od)


def bake1(o: Ov, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +w1: Nat, +w2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +pe: {p2 == p20 : U32}, +w0: T.Le(w2, 0n), +oct: T.Le(c1, 39n), +of_c: Fits(Sk{a1, a2, f}), +of_s: Fits(Sk{s1, s2, h}),
  +w_o: Waits(B.fire_of(tk), ps, m1, total(0n, done), tt, total(3n, done)), +sm: Smelted(t, B.warm_of(tk), a2, s2, m2, p2, c2, m1, c1, Nat.add(total(0n, done), total(1n, done)), total(3n, done), least_of(B.fire_of(tk)), slack_of(B.fire_of(tk), ps), tt, bo, no, rs, lo, o), +k_ov1: Oven(t, p10, p1, c1, w1, total(0n, done)), +k_ov2: Oven(t, p20, p2, c2, w2, total(1n, done)), +k_lc: Line_c(m, l, zc, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done)), +k_ls: Line_s(m, l, zs, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), +k_kp: Keep(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold), +k_nl: {lost == False{} : Bool}, +od: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 1n <> rs)) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, puth2(o, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)):
  match o:
    case Ov{+ax, +sx, +mx, +px, +tx, +bx, +nx, +rx}:
      (+ofc, +ofc0) = of_c
      (+ofs, +ofs0) = of_s
      (+cx, +j1) = sm
      (+tx1, +j2) = j1
      (+wx, +j3) = j2
      (+core, +j4) = j3
      (+cl, +g1) = core
      (+did, +g2) = g1
      (+ls_, +g3) = g2
      (+la, +lsx) = ls_
      (+hc_, +g4) = g3
      (+hc1, +hc2) = hc_
      (+hs_, +why) = g4
      (+hs1, +hs2) = hs_
      (+far, +j5) = j4
      (+room, +j6) = j5
      (+wt, +j7) = j6
      (+more, +j8) = j7
      (+wok, +nm) = j8
      +fit_c = {(ofc, A.le_trans(ax, a2, 10n, la, ofc0)) : Fits(Sk{a1, ax, f})}
      +fit_s = {(ofs, A.le_trans(sx, s2, 10n, lsx, ofs0)) : Fits(Sk{s1, sx, h})}
      (c1, (cx, (w1, (wx, (tx1, (ec, (es, (k_ov1, (oven_bake(t, p20, p2, px, cx, wx, total(1n, done), cl, did, pe), (line_bake_c(m, l, zc, gc, Sk{a1, a2, f}, Sk{a1, ax, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(c1, cx), Nat.add(w1, w2), Nat.add(w1, wx), total(6n, done), fit_c, T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.V{7n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{8n}}}, T.Plus{T.V{5n}, T.V{9n}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{4n}}, T.Plus{T.Times{40n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Claim{T.V{6n}, T.K{0n}}], [a1, a2, size(bc), c1, c2, w1, w2, ax, cx, wx], (hc1, (w0, Unit{})), {==}), k_lc), (line_bake_s(m, l, zs, gs, Sk{s1, s2, h}, Sk{s1, sx, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(c1, cx), Nat.add(w1, w2), Nat.add(w1, wx), total(7n, done), fit_s, T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Plus{T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.V{7n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{8n}}}, T.Plus{T.V{5n}, T.V{9n}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{1n}}, T.V{4n}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Claim{T.V{6n}, T.K{0n}}], [s1, s2, size(bs), c1, c2, w1, w2, sx, cx, wx], (hs1, (w0, Unit{})), {==}), k_ls), (lack_go(B.warm_of(tk), 1n+Nat.add(total(0n, done), total(1n, done)), Nat.add(total(0n, done), 1n+total(1n, done)), Nat.add(wx, Nat.add(w1, w2)), Nat.add(w1, wx), Nat.add(Nat.add(a1, ax), size(bc)), Nat.add(Nat.add(a1, ax), size(bc)), Nat.add(Nat.add(s1, sx), size(bs)), Nat.add(Nat.add(s1, sx), size(bs)), Nat.add(c1, cx), Nat.add(c1, cx), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{3n}, T.V{2n}}}}, [T.Claim{T.V{4n}, T.K{0n}}], [total(0n, done), total(1n, done), wx, w1, w2], (w0, Unit{}), {==}), A.le_refl(held_c(Nat.add(Nat.add(a1, ax), size(bc)), Nat.add(c1, cx))), A.le_refl(held_s(Nat.add(Nat.add(s1, sx), size(bs)), Nat.add(c1, cx))), lack_bake(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(a1, ax), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(Nat.add(s1, sx), size(bs)), Nat.add(c1, c2), Nat.add(c1, cx), wx, ax, sx, a1, s1, ofc, ofs, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.K{3n}}}, [T.Claim{T.V{2n}, T.K{3n}}], [a1, ax, size(bc)], (size_most(bc), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.K{3n}}}, [T.Claim{T.V{2n}, T.K{3n}}], [s1, sx, size(bs)], (size_most(bs), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{78n}}, [T.Claim{T.V{1n}, T.K{39n}}, T.Claim{T.V{0n}, T.K{39n}}], [c1, cx], (clock_top(t, cx, px, cl), (oct, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{4n}}, T.Plus{T.Times{40n, T.V{5n}}, T.V{6n}}}], [a1, ax, size(bc), c1, cx, a2, c2], (hc2, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{1n}}, T.V{4n}}, T.Plus{T.Times{20n, T.V{5n}}, T.V{6n}}}], [s1, sx, size(bs), c1, cx, s2, c2], (hs2, Unit{}), {==}), why, k_lk)), ((far, (room_swap(m1, mx, tx1, total(3n, done), c1, cx, 1n+Nat.add(total(0n, done), total(1n, done)), Nat.add(total(0n, done), 1n+total(1n, done)), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [total(0n, done), total(1n, done)], Unit{}, {==}), room), (waits_more(total(0n, done), B.fire_of(tk), ps, m1, tt, tx1, total(3n, done), more, w_o), wt))), (keep_re(t, hh, c0, Nat.add(wx, Nat.add(w1, w2)), Nat.add(w1, wx), Nat.add(cx, c1), Nat.add(c1, cx), Nat.add(mx, m1), Nat.add(m1, mx), size(bx), sold, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [w1, wx, w2], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.V{0n}}}, [], [c1, cx], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.V{0n}}}, [], [mx, m1], Unit{}, {==}), keep_bake(t, hh, c0, Nat.add(w1, w2), wx, c2, cx, c1, m2, mx, m1, size(bo), size(bx), sold, nm, keep_re(t, hh, c0, Nat.add(w1, w2), Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(c2, c1), Nat.add(m1, m2), Nat.add(m2, m1), size(bo), sold, A.le_refl(Nat.add(w1, w2)), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.V{0n}}}, [], [c2, c1], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.V{0n}}}, [], [m1, m2], Unit{}, {==}), k_kp))), (k_nl, woken_from(u, bo, no, bc, nc, bs, ns, 1n <> done, rs, bx, nx, rx, wok, ord_turn1(u, bo, no, bc, nc, bs, ns, done, rs, od)))))))))))))))))


def enter1(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e1: Bool, +e2: Bool, +c1: Nat, +c2: Nat, +w1: Nat, +w2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +fresh: M.Both({p2 == p20 : U32}, {w2 == 0n : Nat}), +k_ov1: Oven(t, p10, p1, c1, w1, total(0n, done)), +k_ov2: Oven(t, p20, p2, c2, w2, total(1n, done)), +k_lc: Line_c(m, l, zc, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done)), +k_ls: Line_s(m, l, zs, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), +k_ot: Outlet(B.fire_of(tk), ps, m1, m2, bo, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done)), +k_kp: Keep(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold), +k_nl: {lost == False{} : Bool}, +od: Ord(1n+u, bo, no, bc, nc, bs, ns, done, 1n <> rs)) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, vis1(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, gain_of(t), full_of(t), e1, e2, tk, done, rs, sold, lost)):
  (+pe, +we) = fresh
  (+far, +i1) = k_ot
  (+room, +i2) = i1
  (+wa, +wb) = i2
  +d1 = {ord_low3(1n+u, bo, no, bc, nc, bs, ns, done, 1n <> rs, od) : T.Le(total(3n, done), 1n)}
  +fi = {ord_first1(1n+u, bo, no, bc, nc, bs, ns, done, rs, od) : T.Le(total(1n, done), 0n)}
  +lv = {ord_low0(1n+u, bo, no, bc, nc, bs, ns, done, 1n <> rs, od) : T.Le(total(0n, done), 1n)}
  +oct = {clock_top(t, c1, p1, oven_clock(t, p10, p1, c1, w1, total(0n, done), k_ov1)) : T.Le(c1, 39n)}
  bake1(msmelt(tk, a2, s2, m2, p2, t2, gain_of(t), full_of(t), True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, rs), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, c1, c2, w1, w2, tt, ec, es, pe, A.le_of_eq(w2, 0n, we), oct,
    line_fits_c(m, l, zc, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), k_lc), line_fits_s(m, l, zs, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), k_ls), wa,
    smelt_ok(tk, a2, s2, t, m2, p2, c2, m1, c1, Nat.add(total(0n, done), total(1n, done)), total(3n, done), ps, tt, bo, no, rs, lo, t2, True{}, e2, oven_clock(t, p20, p2, c2, w2, total(1n, done), k_ov2), d1, hz,
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{1n}}], [total(0n, done), total(1n, done)], (fi, (lv, Unit{})), {==}), oct, far, room_swap(m2, m1, tt, total(3n, done), c2, c1, Nat.add(total(0n, done), total(1n, done)), Nat.add(total(0n, done), total(1n, done)), A.le_refl(Nat.add(total(0n, done), total(1n, done))), room),
      wait_both(m1, m2, tt, total(3n, done), ps, waits_any(total(0n, done), B.fire_of(tk), ps, m1, tt, total(3n, done), wa), waits_any(total(1n, done), B.fire_of(tk), ps, m2, tt, total(3n, done), wb)),
      waits_any(total(1n, done), B.fire_of(tk), ps, m2, tt, total(3n, done), wb)),
    k_ov1, k_ov2, k_lc, k_ls, k_lk, k_kp, k_nl, od)


def loop1(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e1: Bool, +e2: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, 1n <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, vis1(Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, gain_of(t), full_of(t), e1, e2, tk, done, rs, sold, lost)):
  (+c1, +q1) = hy
  (+c2, +q2) = q1
  (+w1, +q3) = q2
  (+w2, +q4) = q3
  (+tt, +q5) = q4
  (+ec, +q6) = q5
  (+es, +q7) = q6
  (+k_ov1, +q8) = q7
  (+k_ov2, +q9) = q8
  (+k_lc, +q10) = q9
  (+k_ls, +q11) = q10
  (+k_lk, +q12) = q11
  (+k_ot, +q13) = q12
  (+k_kp, +q14) = q13
  (+k_nl, +od) = q14
  enter1(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, e1, e2, c1, c2, w1, w2, tt, ec, es, oven_fresh(t, p20, p2, c2, w2, total(1n, done), ord_first1(1n+u, bo, no, bc, nc, bs, ns, done, rs, od), k_ov2), k_ov1, k_ov2, k_lc, k_ls, k_lk, k_ot, k_kp, k_nl, od)


# Any block's update.
def visit_ok(i: Nat, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e1: Bool, +e2: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, i <> rs, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, mvis(i, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, gain_of(t), full_of(t), e1, e2, tk, done, rs, sold, lost)):
  match i:
    case 0n:
      loop0(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, e1, e2, hy)
    case 1n:
      loop1(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, e1, e2, hy)
    case 2n:
      loop2(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, hy)
    case 3n:
      loop3(bo, tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, hy)
    case 4n:
      loop4(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, hy)
    case 5n:
      loop5(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, hy)
    case 6n:
      loop6(bc, tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, hy)
    case 7n:
      loop7(bs, tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, ns, n8, n9, done, rs, sold, lost, hy)
    case 8n:
      rs8(Nat.is_eq(nap(n8), 60n), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, hy)
    case 9n:
      rs9(Nat.is_eq(nap(n9), 60n), tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, hy)
    case 10n:
      loop10(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, u, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, hy)
    case 11n+(+j):
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      (h0, +r0) = od
      (h1, +r1) = r0
      (h3, +r2) = r1
      (h6, +r3) = r2
      (h7, +r4) = r3
      (+hb, r5) = r4
      is_clash(Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, mvis(11n+j, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, gain_of(t), full_of(t), e1, e2, tk, done, rs, sold, lost)), hb)

# When the loop is through: nobody is left.
def Through(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, x: St) -> Data:
  match x:
    case St{+z, +done, Nil{}, +sold, +lost}:
      Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 0n, St{z, done, Nil{}, sold, lost})
    case St{z, done, Con{i, r}, sold, lost}:
      {False{} == True{} : Bool}

def through_ok(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +u: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, u, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, Nil{}, sold, lost})) -> Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 0n, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, Nil{}, sold, lost}):
  (+c1, +q1) = hy
  (+c2, +q2) = q1
  (+w1, +q3) = q2
  (+w2, +q4) = q3
  (+tt, +q5) = q4
  (+ec, +q6) = q5
  (+es, +q7) = q6
  (+k_ov1, +q8) = q7
  (+k_ov2, +q9) = q8
  (+k_lc, +q10) = q9
  (+k_ls, +q11) = q10
  (+k_lk, +q12) = q11
  (+k_ot, +q13) = q12
  (+k_kp, +q14) = q13
  (+k_nl, +od) = q14
  (+h0, +r0) = od
  (+h1, +r1) = r0
  (+h3, +r2) = r1
  (+h6, +r3) = r2
  (+h7, +r4) = r3
  (+hb, +r5) = r4
  (+hn, hu) = r5
  (c1, (c2, (w1, (w2, (tt, (ec, (es, (k_ov1, (k_ov2, (k_lc, (k_ls, (k_lk, (k_ot, (k_kp, (k_nl, (h0, (h1, (h3, (h6, (h7, (hb, (hn, {==}))))))))))))))))))))))

def run_ok(fuel: Nat, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +ps: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +e1: Bool, +e2: Bool, x: St, +hy: Loop(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, fuel, x)) -> Through(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, mrun(fuel, gain_of(t), full_of(t), e1, e2, tk, x)):
  match fuel x:
    case 0n St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Nil{}, +sold, +lost}:
      hy
    case 0n St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{+i, +rs}, +sold, +lost}:
      (+c1, +q1) = hy
      (+c2, +q2) = q1
      (+w1, +q3) = q2
      (+w2, +q4) = q3
      (+tt, +q5) = q4
      (+ec, +q6) = q5
      (+es, +q7) = q6
      (+k_ov1, +q8) = q7
      (+k_ov2, +q9) = q8
      (+k_lc, +q10) = q9
      (+k_ls, +q11) = q10
      (+k_lk, +q12) = q11
      (+k_ot, +q13) = q12
      (+k_kp, +q14) = q13
      (+k_nl, +od) = q14
      (h0, +r0) = od
      (h1, +r1) = r0
      (h3, +r2) = r1
      (h6, +r3) = r2
      (h7, +r4) = r3
      (hb, +r5) = r4
      (hn, +hu) = r5
      is_clash(Through(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, i <> rs, sold, True{}}), hu)
    case 1n+(+k) St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Nil{}, +sold, +lost}:
      through_ok(tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, 1n+k, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost, hy)
    case 1n+(+k) St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{+i, +rs}, +sold, +lost}:
      run_ok(k, tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, e1, e2, mvis(i, Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, gain_of(t), full_of(t), e1, e2, tk, done, rs, sold, lost), visit_ok(i, tk, t, m, l, ps, p10, p20, zc, zs, gc, gs, hh, c0, hl, hz, tc, ts, k, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, sold, lost, e1, e2, hy))



# ---- From one tick to the next ----

def slot_most(+b: Pos, +n: Nat, +x: Nat, +y: Nat, +h: Slot(b, n, x, y)) -> T.Le(Nat.add(x, y), 1n):
  match h:
    case Inl{(a, +s)}:
      same_l(Nat.add(x, y), 1n, s)
    case Inr{(a, (b, +s))}:
      A.le_trans(Nat.add(x, y), 0n, 1n, s, {==})

def add_nil(+x: Nat, +h: T.Le(Nat.add(x, 0n), 1n)) -> T.Le(x, 1n):
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{1n}}], [x], (h, Unit{}), {==})


def ord_in6(b: Bool, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +todo: +List<Nat>, +b1: Pos, +e: {Nat.is_eq(nc, 60n) == b : Bool}, +h: Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, todo)) -> Ord(44n, bo, no, b1, 0n, bs, ns, Nil{}, M.wake(b, 6n, todo)):
  match b:
    case True{}:
      (+h0, +r1) = h
      (+h1, +r2) = r1
      (+h3, +r3) = r2
      (+h6, +r4) = r3
      (+h7, +r5) = r4
      (+hb, +r6) = r5
      (+hl, +hu) = r6
      %total_end(0n, todo, 6n) : Ordn(44n, bo, no, b1, 0n, bs, ns, _, total(1n, List.append(&2, Nat, todo, [6n])), total(3n, List.append(&2, Nat, todo, [6n])), total(6n, List.append(&2, Nat, todo, [6n])), total(7n, List.append(&2, Nat, todo, [6n])), total(11n, List.append(&2, Nat, todo, [6n])), total(12n, List.append(&2, Nat, todo, [6n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(1n, todo, 6n) : Ordn(44n, bo, no, b1, 0n, bs, ns, Nat.add(wt(0n, 6n), total(0n, todo)), _, total(3n, List.append(&2, Nat, todo, [6n])), total(6n, List.append(&2, Nat, todo, [6n])), total(7n, List.append(&2, Nat, todo, [6n])), total(11n, List.append(&2, Nat, todo, [6n])), total(12n, List.append(&2, Nat, todo, [6n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(3n, todo, 6n) : Ordn(44n, bo, no, b1, 0n, bs, ns, Nat.add(wt(0n, 6n), total(0n, todo)), Nat.add(wt(1n, 6n), total(1n, todo)), _, total(6n, List.append(&2, Nat, todo, [6n])), total(7n, List.append(&2, Nat, todo, [6n])), total(11n, List.append(&2, Nat, todo, [6n])), total(12n, List.append(&2, Nat, todo, [6n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(6n, todo, 6n) : Ordn(44n, bo, no, b1, 0n, bs, ns, Nat.add(wt(0n, 6n), total(0n, todo)), Nat.add(wt(1n, 6n), total(1n, todo)), Nat.add(wt(3n, 6n), total(3n, todo)), _, total(7n, List.append(&2, Nat, todo, [6n])), total(11n, List.append(&2, Nat, todo, [6n])), total(12n, List.append(&2, Nat, todo, [6n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(7n, todo, 6n) : Ordn(44n, bo, no, b1, 0n, bs, ns, Nat.add(wt(0n, 6n), total(0n, todo)), Nat.add(wt(1n, 6n), total(1n, todo)), Nat.add(wt(3n, 6n), total(3n, todo)), Nat.add(wt(6n, 6n), total(6n, todo)), _, total(11n, List.append(&2, Nat, todo, [6n])), total(12n, List.append(&2, Nat, todo, [6n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(11n, todo, 6n) : Ordn(44n, bo, no, b1, 0n, bs, ns, Nat.add(wt(0n, 6n), total(0n, todo)), Nat.add(wt(1n, 6n), total(1n, todo)), Nat.add(wt(3n, 6n), total(3n, todo)), Nat.add(wt(6n, 6n), total(6n, todo)), Nat.add(wt(7n, 6n), total(7n, todo)), _, total(12n, List.append(&2, Nat, todo, [6n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(12n, todo, 6n) : Ordn(44n, bo, no, b1, 0n, bs, ns, Nat.add(wt(0n, 6n), total(0n, todo)), Nat.add(wt(1n, 6n), total(1n, todo)), Nat.add(wt(3n, 6n), total(3n, todo)), Nat.add(wt(6n, 6n), total(6n, todo)), Nat.add(wt(7n, 6n), total(7n, todo)), Nat.add(wt(11n, 6n), total(11n, todo)), _, 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      (h0, (h1, (h3, (slot_wake(True{}, bc, nc, total(6n, todo), 0n, b1, e, h6), (h7, (hb, (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{0n}}, T.Plus{T.V{3n}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Plus{T.V{3n}, T.K{0n}}}}}}], [total(12n, todo), total(3n, todo), total(6n, todo), total(7n, todo)], (hl, Unit{}), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{44n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{9n}}, T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}], [total(12n, todo), total(0n, todo), total(1n, todo)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{9n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{7n}}}, T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}, T.Claim{T.Plus{T.V{1n}, T.K{0n}}, T.K{1n}}], [total(12n, todo), total(0n, todo), total(7n, todo)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{7n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}}}}, T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}, T.Claim{T.Plus{T.V{3n}, T.K{0n}}, T.K{1n}}], [total(12n, todo), total(7n, todo), total(3n, todo), total(6n, todo)], (hl, (slot_most(bo, no, total(3n, todo), 0n, h3), (slot_most(bc, nc, total(6n, todo), 0n, h6), Unit{}))), {==}) : T.Le(total(12n, todo), Nat.add(total(7n, todo), 7n))}, (slot_most(bs, ns, total(7n, todo), 0n, h7), (same_l(Nat.add(total(0n, todo), 0n), 1n, h0), Unit{}))), {==}) : T.Le(Nat.add(total(12n, todo), total(0n, todo)), 9n)}, (same_l(Nat.add(total(1n, todo), 0n), 1n, h1), Unit{})), {==}))))))))
    case False{}:
      (+h0, +r1) = h
      (+h1, +r2) = r1
      (+h3, +r3) = r2
      (+h6, +r4) = r3
      (+h7, +r5) = r4
      (+hb, +r6) = r5
      (+hl, +hu) = r6
      (h0, (h1, (h3, (slot_wake(False{}, bc, nc, total(6n, todo), 0n, b1, e, h6), (h7, r5)))))


def Fedo6(+bo: Pos, +no: Nat, +bs: Pos, +ns: Nat, f: Fd) -> Data:
  match f:
    case Fd{level, count, +bc, +nc, +todo}:
      Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, todo)

def fedo6_round(cond: Bool, +bo: Pos, +no: Nat, +bs: Pos, +ns: Nat, +v: Nat, +unit: Nat, +count: Nat, +bc: Pos, +nc: Nat, +todo: +List<Nat>, +h: Fedo6(bo, no, bs, ns, Fd{v, count, bc, nc, todo})) -> Fedo6(bo, no, bs, ns, mfed(cond, 6n, v, unit, count, bc, nc, todo)):
  match cond:
    case True{}:
      ord_in6(Nat.is_eq(nc, 60n), bo, no, bc, nc, bs, ns, todo, pushed(bc, 0), {==}, h)
    case False{}:
      h

def fedo6_go(r: Nat, +bo: Pos, +no: Nat, +bs: Pos, +ns: Nat, +open: Bool, +unit: Nat, f: Fd, +h: Fedo6(bo, no, bs, ns, f)) -> Fedo6(bo, no, bs, ns, mfill.go(r, 6n, open, unit, f)):
  match r f:
    case 0n f:
      h
    case 1n+(+p) Fd{+v, +count, +b, +n, +todo}:
      fedo6_go(p, bo, no, bs, ns, open, unit, mfed(Nat.is_le(unit, v) && can(open, b), 6n, v, unit, count, b, n, todo), fedo6_round(Nat.is_le(unit, v) && can(open, b), bo, no, bs, ns, v, unit, count, b, n, todo, h))

def fedo6_cap(+bo: Pos, +no: Nat, +bs: Pos, +ns: Nat, +unit: Nat, f: Fd, +h: Fedo6(bo, no, bs, ns, f)) -> Fedo6(bo, no, bs, ns, mcap(unit, f)):
  match f:
    case Fd{+v, +count, +b, +n, +todo}:
      h

def fedo6_ok(+bo: Pos, +no: Nat, +bs: Pos, +ns: Nat, +open: Bool, +num: Nat, +unit: Nat, +v: Nat, +bc: Pos, +nc: Nat, +todo: +List<Nat>, +h: Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, todo)) -> Fedo6(bo, no, bs, ns, mfill(6n, open, num, unit, v, bc, nc, todo)):
  fedo6_cap(bo, no, bs, ns, unit, mfill.go(6n, 6n, open, unit, Fd{Nat.add(num, v), 0n, bc, nc, todo}), fedo6_go(6n, bo, no, bs, ns, open, unit, Fd{Nat.add(num, v), 0n, bc, nc, todo}, h))


def ord_in7(b: Bool, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +todo: +List<Nat>, +b1: Pos, +e: {Nat.is_eq(ns, 60n) == b : Bool}, +h: Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, todo)) -> Ord(44n, bo, no, bc, nc, b1, 0n, Nil{}, M.wake(b, 7n, todo)):
  match b:
    case True{}:
      (+h0, +r1) = h
      (+h1, +r2) = r1
      (+h3, +r3) = r2
      (+h6, +r4) = r3
      (+h7, +r5) = r4
      (+hb, +r6) = r5
      (+hl, +hu) = r6
      %total_end(0n, todo, 7n) : Ordn(44n, bo, no, bc, nc, b1, 0n, _, total(1n, List.append(&2, Nat, todo, [7n])), total(3n, List.append(&2, Nat, todo, [7n])), total(6n, List.append(&2, Nat, todo, [7n])), total(7n, List.append(&2, Nat, todo, [7n])), total(11n, List.append(&2, Nat, todo, [7n])), total(12n, List.append(&2, Nat, todo, [7n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(1n, todo, 7n) : Ordn(44n, bo, no, bc, nc, b1, 0n, Nat.add(wt(0n, 7n), total(0n, todo)), _, total(3n, List.append(&2, Nat, todo, [7n])), total(6n, List.append(&2, Nat, todo, [7n])), total(7n, List.append(&2, Nat, todo, [7n])), total(11n, List.append(&2, Nat, todo, [7n])), total(12n, List.append(&2, Nat, todo, [7n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(3n, todo, 7n) : Ordn(44n, bo, no, bc, nc, b1, 0n, Nat.add(wt(0n, 7n), total(0n, todo)), Nat.add(wt(1n, 7n), total(1n, todo)), _, total(6n, List.append(&2, Nat, todo, [7n])), total(7n, List.append(&2, Nat, todo, [7n])), total(11n, List.append(&2, Nat, todo, [7n])), total(12n, List.append(&2, Nat, todo, [7n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(6n, todo, 7n) : Ordn(44n, bo, no, bc, nc, b1, 0n, Nat.add(wt(0n, 7n), total(0n, todo)), Nat.add(wt(1n, 7n), total(1n, todo)), Nat.add(wt(3n, 7n), total(3n, todo)), _, total(7n, List.append(&2, Nat, todo, [7n])), total(11n, List.append(&2, Nat, todo, [7n])), total(12n, List.append(&2, Nat, todo, [7n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(7n, todo, 7n) : Ordn(44n, bo, no, bc, nc, b1, 0n, Nat.add(wt(0n, 7n), total(0n, todo)), Nat.add(wt(1n, 7n), total(1n, todo)), Nat.add(wt(3n, 7n), total(3n, todo)), Nat.add(wt(6n, 7n), total(6n, todo)), _, total(11n, List.append(&2, Nat, todo, [7n])), total(12n, List.append(&2, Nat, todo, [7n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(11n, todo, 7n) : Ordn(44n, bo, no, bc, nc, b1, 0n, Nat.add(wt(0n, 7n), total(0n, todo)), Nat.add(wt(1n, 7n), total(1n, todo)), Nat.add(wt(3n, 7n), total(3n, todo)), Nat.add(wt(6n, 7n), total(6n, todo)), Nat.add(wt(7n, 7n), total(7n, todo)), _, total(12n, List.append(&2, Nat, todo, [7n])), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      %total_end(12n, todo, 7n) : Ordn(44n, bo, no, bc, nc, b1, 0n, Nat.add(wt(0n, 7n), total(0n, todo)), Nat.add(wt(1n, 7n), total(1n, todo)), Nat.add(wt(3n, 7n), total(3n, todo)), Nat.add(wt(6n, 7n), total(6n, todo)), Nat.add(wt(7n, 7n), total(7n, todo)), Nat.add(wt(11n, 7n), total(11n, todo)), _, 0n, 0n, 0n, 0n, 0n, 0n, 0n)
      (h0, (h1, (h3, (h6, (slot_wake(True{}, bs, ns, total(7n, todo), 0n, b1, e, h7), (hb, (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Plus{T.V{3n}, T.K{0n}}}}}}], [total(12n, todo), total(3n, todo), total(6n, todo), total(7n, todo)], (hl, Unit{}), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{44n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{9n}}, T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}], [total(12n, todo), total(0n, todo), total(1n, todo)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{9n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{7n}}}, T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}, T.Claim{T.Plus{T.V{1n}, T.K{0n}}, T.K{1n}}], [total(12n, todo), total(0n, todo), total(7n, todo)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{7n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}}}}, T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}, T.Claim{T.Plus{T.V{3n}, T.K{0n}}, T.K{1n}}], [total(12n, todo), total(7n, todo), total(3n, todo), total(6n, todo)], (hl, (slot_most(bo, no, total(3n, todo), 0n, h3), (slot_most(bc, nc, total(6n, todo), 0n, h6), Unit{}))), {==}) : T.Le(total(12n, todo), Nat.add(total(7n, todo), 7n))}, (slot_most(bs, ns, total(7n, todo), 0n, h7), (same_l(Nat.add(total(0n, todo), 0n), 1n, h0), Unit{}))), {==}) : T.Le(Nat.add(total(12n, todo), total(0n, todo)), 9n)}, (same_l(Nat.add(total(1n, todo), 0n), 1n, h1), Unit{})), {==}))))))))
    case False{}:
      (+h0, +r1) = h
      (+h1, +r2) = r1
      (+h3, +r3) = r2
      (+h6, +r4) = r3
      (+h7, +r5) = r4
      (+hb, +r6) = r5
      (+hl, +hu) = r6
      (h0, (h1, (h3, (h6, (slot_wake(False{}, bs, ns, total(7n, todo), 0n, b1, e, h7), r5)))))


def Fedo7(+bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, f: Fd) -> Data:
  match f:
    case Fd{level, count, +bs, +ns, +todo}:
      Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, todo)

def fedo7_round(cond: Bool, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +v: Nat, +unit: Nat, +count: Nat, +bs: Pos, +ns: Nat, +todo: +List<Nat>, +h: Fedo7(bo, no, bc, nc, Fd{v, count, bs, ns, todo})) -> Fedo7(bo, no, bc, nc, mfed(cond, 7n, v, unit, count, bs, ns, todo)):
  match cond:
    case True{}:
      ord_in7(Nat.is_eq(ns, 60n), bo, no, bc, nc, bs, ns, todo, pushed(bs, 0), {==}, h)
    case False{}:
      h

def fedo7_go(r: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +open: Bool, +unit: Nat, f: Fd, +h: Fedo7(bo, no, bc, nc, f)) -> Fedo7(bo, no, bc, nc, mfill.go(r, 7n, open, unit, f)):
  match r f:
    case 0n f:
      h
    case 1n+(+p) Fd{+v, +count, +b, +n, +todo}:
      fedo7_go(p, bo, no, bc, nc, open, unit, mfed(Nat.is_le(unit, v) && can(open, b), 7n, v, unit, count, b, n, todo), fedo7_round(Nat.is_le(unit, v) && can(open, b), bo, no, bc, nc, v, unit, count, b, n, todo, h))

def fedo7_cap(+bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +unit: Nat, f: Fd, +h: Fedo7(bo, no, bc, nc, f)) -> Fedo7(bo, no, bc, nc, mcap(unit, f)):
  match f:
    case Fd{+v, +count, +b, +n, +todo}:
      h

def fedo7_ok(+bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +open: Bool, +num: Nat, +unit: Nat, +v: Nat, +bs: Pos, +ns: Nat, +todo: +List<Nat>, +h: Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, todo)) -> Fedo7(bo, no, bc, nc, mfill(7n, open, num, unit, v, bs, ns, todo)):
  fedo7_cap(bo, no, bc, nc, unit, mfill.go(6n, 7n, open, unit, Fd{Nat.add(num, v), 0n, bs, ns, todo}), fedo7_go(6n, bo, no, bc, nc, open, unit, Fd{Nat.add(num, v), 0n, bs, ns, todo}, h))


def turn_over(+y: Nat, +h: Same(Nat.add(0n, y), 1n)) -> Same(Nat.add(Nat.add(y, 0n), 0n), 1n):
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}, T.K{1n}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.K{1n}}], [y], (same_l(Nat.add(0n, y), 1n, h), Unit{}), {==}), T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}}, [T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{0n}}}], [y], (same_r(Nat.add(0n, y), 1n, h), Unit{}), {==}))

def slot_over(+b: Pos, +n: Nat, +y: Nat, +h: Slot(b, n, 0n, y)) -> Slot(b, n, Nat.add(y, 0n), 0n):
  match h:
    case Inl{(a, +s)}:
      Inl{(a, turn_over(y, s))}
    case Inr{(a, (b1, +s))}:
      Inr{(a, (b1, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}, T.K{0n}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.K{0n}}], [y], (s, Unit{}), {==})))}

def ord_over(+bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +h: Ord(0n, bo, no, bc, nc, bs, ns, done, Nil{})) -> Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, List.reverse.go(&2, Nat, done, Nil{})):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, hu) = r6
  %Equal.sym(Nat, total(0n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(0n, done), 0n), total_rev(0n, done, Nil{})) : Ordn(44n, bo, no, bc, nc, bs, ns, _, total(1n, List.reverse.go(&2, Nat, done, Nil{})), total(3n, List.reverse.go(&2, Nat, done, Nil{})), total(6n, List.reverse.go(&2, Nat, done, Nil{})), total(7n, List.reverse.go(&2, Nat, done, Nil{})), total(11n, List.reverse.go(&2, Nat, done, Nil{})), total(12n, List.reverse.go(&2, Nat, done, Nil{})), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %Equal.sym(Nat, total(1n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(1n, done), 0n), total_rev(1n, done, Nil{})) : Ordn(44n, bo, no, bc, nc, bs, ns, Nat.add(total(0n, done), 0n), _, total(3n, List.reverse.go(&2, Nat, done, Nil{})), total(6n, List.reverse.go(&2, Nat, done, Nil{})), total(7n, List.reverse.go(&2, Nat, done, Nil{})), total(11n, List.reverse.go(&2, Nat, done, Nil{})), total(12n, List.reverse.go(&2, Nat, done, Nil{})), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %Equal.sym(Nat, total(3n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(3n, done), 0n), total_rev(3n, done, Nil{})) : Ordn(44n, bo, no, bc, nc, bs, ns, Nat.add(total(0n, done), 0n), Nat.add(total(1n, done), 0n), _, total(6n, List.reverse.go(&2, Nat, done, Nil{})), total(7n, List.reverse.go(&2, Nat, done, Nil{})), total(11n, List.reverse.go(&2, Nat, done, Nil{})), total(12n, List.reverse.go(&2, Nat, done, Nil{})), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %Equal.sym(Nat, total(6n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(6n, done), 0n), total_rev(6n, done, Nil{})) : Ordn(44n, bo, no, bc, nc, bs, ns, Nat.add(total(0n, done), 0n), Nat.add(total(1n, done), 0n), Nat.add(total(3n, done), 0n), _, total(7n, List.reverse.go(&2, Nat, done, Nil{})), total(11n, List.reverse.go(&2, Nat, done, Nil{})), total(12n, List.reverse.go(&2, Nat, done, Nil{})), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %Equal.sym(Nat, total(7n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(7n, done), 0n), total_rev(7n, done, Nil{})) : Ordn(44n, bo, no, bc, nc, bs, ns, Nat.add(total(0n, done), 0n), Nat.add(total(1n, done), 0n), Nat.add(total(3n, done), 0n), Nat.add(total(6n, done), 0n), _, total(11n, List.reverse.go(&2, Nat, done, Nil{})), total(12n, List.reverse.go(&2, Nat, done, Nil{})), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %Equal.sym(Nat, total(11n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(11n, done), 0n), total_rev(11n, done, Nil{})) : Ordn(44n, bo, no, bc, nc, bs, ns, Nat.add(total(0n, done), 0n), Nat.add(total(1n, done), 0n), Nat.add(total(3n, done), 0n), Nat.add(total(6n, done), 0n), Nat.add(total(7n, done), 0n), _, total(12n, List.reverse.go(&2, Nat, done, Nil{})), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %Equal.sym(Nat, total(12n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(12n, done), 0n), total_rev(12n, done, Nil{})) : Ordn(44n, bo, no, bc, nc, bs, ns, Nat.add(total(0n, done), 0n), Nat.add(total(1n, done), 0n), Nat.add(total(3n, done), 0n), Nat.add(total(6n, done), 0n), Nat.add(total(7n, done), 0n), Nat.add(total(11n, done), 0n), _, 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  (turn_over(total(0n, done), h0), (turn_over(total(1n, done), h1), (slot_over(bo, no, total(3n, done), h3), (slot_over(bc, nc, total(6n, done), h6), (slot_over(bs, ns, total(7n, done), h7), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}, T.K{0n}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.K{0n}}], [total(11n, done)], (hb, Unit{}), {==}),
    (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{0n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.K{0n}}, T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.K{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{0n}, T.V{2n}}, T.Plus{T.K{0n}, T.V{3n}}}}}}], [total(12n, done), total(3n, done), total(6n, done), total(7n, done)], (hl, Unit{}), {==}),
     T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.Plus{T.V{2n}, T.K{0n}}}}, T.K{44n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{9n}}, T.Claim{T.Plus{T.K{0n}, T.V{2n}}, T.K{1n}}], [total(12n, done), total(0n, done), total(1n, done)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{9n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{7n}}}, T.Claim{T.Plus{T.K{0n}, T.V{2n}}, T.K{1n}}, T.Claim{T.Plus{T.K{0n}, T.V{1n}}, T.K{1n}}], [total(12n, done), total(0n, done), total(7n, done)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{7n}}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.K{5n}, T.Plus{T.Plus{T.K{0n}, T.V{2n}}, T.Plus{T.Plus{T.K{0n}, T.V{3n}}, T.Plus{T.K{0n}, T.V{1n}}}}}}, T.Claim{T.Plus{T.K{0n}, T.V{2n}}, T.K{1n}}, T.Claim{T.Plus{T.K{0n}, T.V{3n}}, T.K{1n}}], [total(12n, done), total(7n, done), total(3n, done), total(6n, done)], (hl, (slot_most(bo, no, 0n, total(3n, done), h3), (slot_most(bc, nc, 0n, total(6n, done), h6), Unit{}))), {==}) : T.Le(total(12n, done), Nat.add(total(7n, done), 7n))}, (slot_most(bs, ns, 0n, total(7n, done), h7), (same_l(Nat.add(0n, total(0n, done)), 1n, h0), Unit{}))), {==}) : T.Le(Nat.add(total(12n, done), total(0n, done)), 9n)}, (same_l(Nat.add(0n, total(1n, done)), 1n, h1), Unit{})), {==}))))))))

# ---- The clock ----

# The buffers are unloaded in this tick, or one more tick has passed since.
def Beat(+c: Nat) -> Data:
  Either<&2, &2, M.Yes(Nat.is_eq(B.rem5(B.later(c)), 0n)), M.Both(M.No(Nat.is_eq(B.rem5(B.later(c)), 0n)), {B.rem5(B.later(c)) == 1n+B.rem5(c) : Nat})>

def beat(c: Nat) -> Beat(c):
  match c:
    case 0n:
      Inr{({==}, {==})}
    case 1n:
      Inr{({==}, {==})}
    case 2n:
      Inr{({==}, {==})}
    case 3n:
      Inr{({==}, {==})}
    case 4n:
      Inl{{==}}
    case 5n:
      Inr{({==}, {==})}
    case 6n:
      Inr{({==}, {==})}
    case 7n:
      Inr{({==}, {==})}
    case 8n:
      Inr{({==}, {==})}
    case 9n:
      Inl{{==}}
    case 10n:
      Inr{({==}, {==})}
    case 11n:
      Inr{({==}, {==})}
    case 12n:
      Inr{({==}, {==})}
    case 13n:
      Inr{({==}, {==})}
    case 14n:
      Inl{{==}}
    case 15n:
      Inr{({==}, {==})}
    case 16n:
      Inr{({==}, {==})}
    case 17n:
      Inr{({==}, {==})}
    case 18n:
      Inr{({==}, {==})}
    case 19n+(+c):
      Inl{{==}}

def rem5_low(c: Nat) -> T.Le(B.rem5(c), 4n):
  match c:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n+c:
      rem5_low(c)

def wait_next.at(+c: Nat, +fire: Bool, +is_: {Nat.is_eq(B.rem5(B.later(c)), 0n) == fire : Bool}, +m: Nat, +tt: Nat, +d: Nat, +hd: T.Le(d, 1n), +b: Beat(c), +h: Wait(m, least_of(fire), tt, d, slack_of(fire, B.rem5(c)))) -> Wait(m, 17n, tt, 0n, B.rem5(B.later(c))):
  match fire b h:
    case fire b Inl{a}:
      Inl{a}
    case True{} b Inr{+a}:
      Inr{T.lin(T.Claim{T.K{17n}, T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}}, [T.Claim{T.K{18n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.K{0n}}}}, T.Claim{T.V{2n}, T.K{1n}}], [tt, B.rem5(B.later(c)), d], (a, (hd, Unit{})), {==})}
    case False{} Inl{+y} Inr{a}:
      is_clash(Wait(m, 17n, tt, 0n, B.rem5(B.later(c))), Equal.trans(Bool, False{}, Nat.is_eq(B.rem5(B.later(c)), 0n), True{}, Equal.sym(Bool, Nat.is_eq(B.rem5(B.later(c)), 0n), False{}, is_), y))
    case False{} Inr{(n, +y)} Inr{+a}:
      Inr{T.lin(T.Claim{T.K{17n}, T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}}, [T.Claim{T.K{17n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{3n}}, T.V{1n}}], [tt, B.rem5(B.later(c)), d, B.rem5(c)], (a, (hd, (A.le_of_eq(1n+B.rem5(c), B.rem5(B.later(c)), Equal.sym(Nat, B.rem5(B.later(c)), 1n+B.rem5(c), y)), Unit{}))), {==})}

# An empty belt that sleeps had no visit: its count comes down here.
def wait_nap.at(tt: Nat, +c: Nat, +fire: Bool, +is_: {Nat.is_eq(B.rem5(B.later(c)), 0n) == fire : Bool}, +m: Nat, +d: Nat, +hd: T.Le(d, 0n), +b: Beat(c), +h: Wait(m, least_of(fire), tt, d, slack_of(fire, B.rem5(c)))) -> Wait(m, 17n, A.pred(tt), 0n, B.rem5(B.later(c))):
  match tt fire b h:
    case tt fire b Inl{a}:
      Inl{a}
    case 0n True{} b Inr{+a}:
      is_clash(Wait(m, 17n, 0n, 0n, B.rem5(B.later(c))), T.lin(T.Claim{T.K{18n}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.K{18n}, T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.K{0n}}}}], [d], (hd, (a, Unit{})), {==}))
    case 0n False{} b Inr{+a}:
      is_clash(Wait(m, 17n, 0n, 0n, B.rem5(B.later(c))), T.lin(T.Claim{T.K{17n}, T.K{4n}}, [T.Claim{T.V{0n}, T.K{4n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.K{17n}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.V{0n}}}}], [B.rem5(c), d], (rem5_low(c), (hd, (a, Unit{}))), {==}))
    case 1n+(+k) True{} b Inr{+a}:
      Inr{T.lin(T.Claim{T.K{17n}, T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}}, [T.Claim{T.K{18n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.K{0n}}}}, T.Claim{T.V{2n}, T.K{0n}}], [k, B.rem5(B.later(c)), d], (a, (hd, Unit{})), {==})}
    case 1n+(+k) False{} Inl{+y} Inr{a}:
      is_clash(Wait(m, 17n, k, 0n, B.rem5(B.later(c))), Equal.trans(Bool, False{}, Nat.is_eq(B.rem5(B.later(c)), 0n), True{}, Equal.sym(Bool, Nat.is_eq(B.rem5(B.later(c)), 0n), False{}, is_), y))
    case 1n+(+k) False{} Inr{(n, +y)} Inr{+a}:
      Inr{T.lin(T.Claim{T.K{17n}, T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}}, [T.Claim{T.K{17n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{3n}}, T.V{1n}}], [k, B.rem5(B.later(c)), d, B.rem5(c)], (a, (hd, (A.le_of_eq(1n+B.rem5(c), B.rem5(B.later(c)), Equal.sym(Nat, B.rem5(B.later(c)), 1n+B.rem5(c), y)), Unit{}))), {==})}

def Outlet0(+z: Nat, +m1: Nat, +m2: Nat, +b: Pos, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat) -> Data:
  M.Both(Far_o(tt, b, lo), M.Both(Room(m2, m1, tt, 0n, c1, c2, 0n), M.Both(Wait(m1, 17n, tt, 0n, z), Wait(m2, 17n, tt, 0n, z))))

def waits_seen(v: Nat, +fire: Bool, +z: Nat, +m: Nat, +tt: Nat, +d: Nat, +seen: T.Le(1n, v), +h: Waits(fire, z, m, v, tt, d)) -> Wait(m, least_of(fire), tt, d, slack_of(fire, z)):
  match v:
    case 0n:
      is_clash(Wait(m, least_of(fire), tt, d, slack_of(fire, z)), seen)
    case 1n+v:
      h

def room_nap(tt: Nat, +mm: Nat, +m: Nat, +c1: Nat, +c2: Nat, +d: Nat, +v: Nat, +z: Nat, +hz: T.Le(z, 4n), +hd: T.Le(d, 0n), +hv: T.Le(v, 2n), +room: Room(mm, m, tt, d, c1, c2, v), +w: Wait(Nat.add(mm, m), 17n, tt, d, z)) -> Room(mm, m, A.pred(tt), 0n, c1, c2, 0n):
  match tt w:
    case 0n Inl{+a}:
      T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.K{0n}}, T.Times{2n, T.K{0n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m, c1, c2], ({T.lin(T.Claim{T.Plus{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], ({T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mm, m], (a, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(3n, mm), Nat.mul(3n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(5n, mm), Nat.mul(5n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(7n, mm), Nat.mul(7n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(9n, mm), Nat.mul(9n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(11n, mm), Nat.mul(11n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(13n, mm), Nat.mul(13n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(15n, mm), Nat.mul(15n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(17n, mm), Nat.mul(17n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(19n, mm), Nat.mul(19n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(21n, mm), Nat.mul(21n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(23n, mm), Nat.mul(23n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(25n, mm), Nat.mul(25n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(27n, mm), Nat.mul(27n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(29n, mm), Nat.mul(29n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(31n, mm), Nat.mul(31n, m)), 0n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(33n, mm), Nat.mul(33n, m)), 0n)}, (a, Unit{})), {==})
    case 0n Inr{+a}:
      is_clash(Room(mm, m, 0n, 0n, c1, c2, 0n), T.lin(T.Claim{T.K{17n}, T.K{4n}}, [T.Claim{T.K{17n}, T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{4n}}], [d, z], (a, (hd, (hz, Unit{}))), {==}))
    case 1n+(+k) w:
      T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.K{0n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.V{5n}, T.K{2n}}, T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.Plus{T.K{1n}, T.V{2n}}}, T.Times{2n, T.V{6n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}], [mm, m, k, c1, c2, v, d], (hv, (room, Unit{})), {==})

def far_low(+u: Nat, +b: Pos, +lo: U32, +e: {b == P0{} : Pos}, +h: Belt_o(u, b, lo)) -> At_o(0n, lo):
  (h1, +hl) = h
  %Equal.cong(Pos, Nat, q => len_o(u, q), b, P0{}, e) : At_o(_, lo)
  hl


def far_nap(+tt: Nat, +b: Pos, +lo: U32, +e: {b == P0{} : Pos}, +h: Far_o(tt, b, lo)) -> Far_o(A.pred(tt), b, lo):
  (+u, +h1) = h
  (+hb, le) = h1
  %Equal.sym(Pos, b, P0{}, e) : Far_o(A.pred(tt), _, lo)
  (0n, ((Unit{}, far_low(u, b, lo, e, hb)), A.zero_le(A.pred(tt))))

def outlet_next(+c: Nat, +m1: Nat, +m2: Nat, +b: Pos, +n: Nat, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat, +v1: Nat, +v2: Nat, +d: Nat, +o1: Same(Nat.add(0n, v1), 1n), +o2: Same(Nat.add(0n, v2), 1n), +sl: Slot(b, n, 0n, d),
  +h: Outlet(Nat.is_eq(B.rem5(B.later(c)), 0n), B.rem5(c), m1, m2, b, lo, tt, c1, c2, v1, v2, d)) -> Sigma<&2, &2, Nat, +u => Outlet0(B.rem5(B.later(c)), m1, m2, b, lo, u, c1, c2)>:
  match sl:
    case Inl{(a, +s)}:
      (+far, +i1) = h
      (+room, +i2) = i1
      (+wa, +wb) = i2
      +fire = {Nat.is_eq(B.rem5(B.later(c)), 0n) : Bool}
      (tt, (far, (T.lin(T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.K{0n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.V{6n}}, T.K{56n}}}, T.Claim{T.Plus{T.K{0n}, T.V{5n}}, T.K{1n}}, T.Claim{T.Plus{T.K{0n}, T.V{6n}}, T.K{1n}}], [m2, m1, tt, c1, c2, v1, v2], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.V{6n}}, T.K{56n}}}, [T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{2n, T.V{7n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{7n}}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{7n}}}], [m2, m1, tt, c1, c2, v1, v2, d], (room, (same_r(Nat.add(0n, d), 1n, s), (same_r(Nat.add(0n, d), 1n, s), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(34n, m2), Nat.mul(34n, m1)), Nat.mul(2n, tt)), Nat.add(Nat.add(Nat.add(Nat.add(c1, c2), v1), v2), 56n))}, (same_l(Nat.add(0n, v1), 1n, o1), (same_l(Nat.add(0n, v2), 1n, o2), Unit{}))), {==}),
        (wait_next.at(c, fire, {==}, m1, tt, d, same_l(Nat.add(0n, d), 1n, s), beat(c), waits_seen(v1, fire, B.rem5(c), m1, tt, d, same_r(Nat.add(0n, v1), 1n, o1), wa)),
         wait_next.at(c, fire, {==}, m2, tt, d, same_l(Nat.add(0n, d), 1n, s), beat(c), waits_seen(v2, fire, B.rem5(c), m2, tt, d, same_r(Nat.add(0n, v2), 1n, o2), wb))))))
    case Inr{(a, (+e, +s))}:
      (+far, +i1) = h
      (+room, +i2) = i1
      (+wa, +wb) = i2
      +fire = {Nat.is_eq(B.rem5(B.later(c)), 0n) : Bool}
      (A.pred(tt), (far_nap(tt, b, lo, e, far), (room_nap(tt, m2, m1, c1, c2, d, Nat.add(v1, v2), B.rem5(c), rem5_low(c), s, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.K{1n}}, T.Claim{T.Plus{T.K{0n}, T.V{1n}}, T.K{1n}}], [v1, v2], (same_l(Nat.add(0n, v1), 1n, o1), (same_l(Nat.add(0n, v2), 1n, o2), Unit{})), {==}), room,
          wait_both(m2, m1, tt, d, B.rem5(c), waits_any(v2, fire, B.rem5(c), m2, tt, d, wb), waits_any(v1, fire, B.rem5(c), m1, tt, d, wa))),
        (wait_nap.at(tt, c, fire, {==}, m1, d, s, beat(c), waits_seen(v1, fire, B.rem5(c), m1, tt, d, same_r(Nat.add(0n, v1), 1n, o1), wa)),
         wait_nap.at(tt, c, fire, {==}, m2, d, s, beat(c), waits_seen(v2, fire, B.rem5(c), m2, tt, d, same_r(Nat.add(0n, v2), 1n, o2), wb))))))

# A supply line between two ticks. r: what comes in a tick; v: the backlog.
def Store_c(+m: Nat, +l: Nat, +r: R.Rate, +v: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat) -> Data:
  M.Both(Fits(k), M.Both(T.Le(Nat.mul(g, R.den(r)), Nat.mul(Nat.mul(40n, m), v)), M.Both(T.Le(g, Nat.mul(200n, m)), M.Both(Belt_f(e, b, lo), M.Both(Ends(b, lo),
    K_c(m, l, held_c(Nat.add(stock(k), size(b)), cc), g, len_f(e, b), 2n, 1n))))))

def k_seen_c(d: Nat, +m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, 2n), +a: T.Le(1n, d), +b: T.Le(d, 1n), +k: K_c(m, l, h, g, n, w, d)) -> K_c(m, l, h, g, n, 2n, 1n):
  match d:
    case 0n:
      is_clash(K_c(m, l, h, g, n, 2n, 1n), a)
    case 1n:
      K_more_c(m, l, h, h, g, n, w, 2n, 1n, A.add_le_add_l(h, w, 2n, hw), k)
    case 2n+d:
      is_clash(K_c(m, l, h, g, n, 2n, 1n), b)

def ends_seen.of(d: Nat, +b: Pos, +lo: U32, +a: T.Le(1n, d), +h: Ended(d, b, lo)) -> Ends(b, lo):
  match h:
    case Inl{+n}:
      is_clash(Ends(b, lo), A.le_trans(1n, d, 0n, a, n))
    case Inr{e}:
      e

def ends_nap(b: Pos, +lo: U32, +e: {b == P0{} : Pos}) -> Ends(b, lo):
  %Equal.sym(Pos, b, P0{}, e) : Ends(_, lo)
  Unit{}

def len_nap(+u: Nat, +b: Pos, +e: {b == P0{} : Pos}) -> T.Le(len_f(u, b), 0n):
  %Equal.sym(Pos, b, P0{}, e) : T.Le(len_f(u, _), 0n)
  {==}

def store_c(+m: Nat, +l: Nat, +zz: Nat, +r: R.Rate, +v: Nat, +g: Nat, +k: Sk, +b: Pos, +n: Nat, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +hw: T.Le(w, 2n), +cr: T.Le(Nat.mul(g, R.den(r)), Nat.mul(Nat.mul(40n, m), v)), +top: T.Le(g, Nat.mul(200n, m)),
  +sl: Slot(b, n, 0n, d), +h: Line_c(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Store_c(m, l, r, v, g, k, b, lo, e, cc):
  match sl:
    case Inl{(a, +s)}:
      (+fit, +h1) = h
      (+hb, +h2) = h1
      (+he, +h3) = h2
      (+kk, kp) = h3
      (fit, (cr, (top, (hb, (ends_seen.of(d, b, lo, same_r(Nat.add(0n, d), 1n, s), he), k_seen_c(d, m, l, held_c(Nat.add(stock(k), size(b)), cc), g, len_f(e, b), w, hw, same_r(Nat.add(0n, d), 1n, s), same_l(Nat.add(0n, d), 1n, s), kk))))))
    case Inr{(a, (+q, s))}:
      (+fit, +h1) = h
      (+hb, +h2) = h1
      (he, h3) = h2
      (fit, (cr, (top, (hb, (ends_nap(b, lo, q), Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{200n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{200n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{1n, T.V{3n}}}], [g, Nat.mul(l, Nat.add(len_f(e, b), 1n)), m, l, Nat.mul(l, 1n)], (top, (mul_up(l, Nat.add(len_f(e, b), 1n), 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{1n}}, [T.Claim{T.V{0n}, T.K{0n}}], [len_f(e, b)], (len_nap(e, b, q), Unit{}), {==})), (same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n)), Unit{}))), {==})})))))


# A supply line between two ticks. r: what comes in a tick; v: the backlog.
def Store_s(+m: Nat, +l: Nat, +r: R.Rate, +v: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat) -> Data:
  M.Both(Fits(k), M.Both(T.Le(Nat.mul(g, R.den(r)), Nat.mul(Nat.mul(20n, m), v)), M.Both(T.Le(g, Nat.mul(100n, m)), M.Both(Belt_f(e, b, lo), M.Both(Ends(b, lo),
    K_s(m, l, held_s(Nat.add(stock(k), size(b)), cc), g, len_f(e, b), 2n, 1n))))))

def k_seen_s(d: Nat, +m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, 2n), +a: T.Le(1n, d), +b: T.Le(d, 1n), +k: K_s(m, l, h, g, n, w, d)) -> K_s(m, l, h, g, n, 2n, 1n):
  match d:
    case 0n:
      is_clash(K_s(m, l, h, g, n, 2n, 1n), a)
    case 1n:
      K_more_s(m, l, h, h, g, n, w, 2n, 1n, A.add_le_add_l(h, w, 2n, hw), k)
    case 2n+d:
      is_clash(K_s(m, l, h, g, n, 2n, 1n), b)

def store_s(+m: Nat, +l: Nat, +zz: Nat, +r: R.Rate, +v: Nat, +g: Nat, +k: Sk, +b: Pos, +n: Nat, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +hw: T.Le(w, 2n), +cr: T.Le(Nat.mul(g, R.den(r)), Nat.mul(Nat.mul(20n, m), v)), +top: T.Le(g, Nat.mul(100n, m)),
  +sl: Slot(b, n, 0n, d), +h: Line_s(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Store_s(m, l, r, v, g, k, b, lo, e, cc):
  match sl:
    case Inl{(a, +s)}:
      (+fit, +h1) = h
      (+hb, +h2) = h1
      (+he, +h3) = h2
      (+kk, kp) = h3
      (fit, (cr, (top, (hb, (ends_seen.of(d, b, lo, same_r(Nat.add(0n, d), 1n, s), he), k_seen_s(d, m, l, held_s(Nat.add(stock(k), size(b)), cc), g, len_f(e, b), w, hw, same_r(Nat.add(0n, d), 1n, s), same_l(Nat.add(0n, d), 1n, s), kk))))))
    case Inr{(a, (+q, s))}:
      (+fit, +h1) = h
      (+hb, +h2) = h1
      (he, h3) = h2
      (fit, (cr, (top, (hb, (ends_nap(b, lo, q), Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{100n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{100n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{1n, T.V{3n}}}], [g, Nat.mul(l, Nat.add(len_f(e, b), 1n)), m, l, Nat.mul(l, 1n)], (top, (mul_up(l, Nat.add(len_f(e, b), 1n), 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{1n}}, [T.Claim{T.V{0n}, T.K{0n}}], [len_f(e, b)], (len_nap(e, b, q), Unit{}), {==})), (same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n)), Unit{}))), {==})})))))



# ---- A whole tick ----

# The state between two ticks. ec, es, tt: how far the last items are; gc, gs: the feeds' credit.
def State(+t: M.Timing, +m: Nat, +l: Nat, +r1: R.Rate, +r2: R.Rate, +c1: Nat, +c2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat, u: U) -> Data:
  match u:
    case U{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}:
      M.Both(Clock(t, c1, p1), M.Both(Clock(t, c2, p2), M.Both(Store_c(m, l, r1, v1, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2)), M.Both(Store_s(m, l, r2, v2, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2)), M.Both(Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a1, a2), 0n)>, M.Both(Outlet0(B.rem5(clock), m1, m2, bo, lo, tt, c1, c2), M.Both({fault == False{} : Bool}, Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, order))))))))

# A tick's result k. p10 to c0: see Loop.
def Ticked(+t: M.Timing, +m: Nat, +l: Nat, +r1: R.Rate, +r2: R.Rate, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +hh: Nat, +c0: Nat, k: Tk) -> Data:
  match k:
    case Tk{U{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}, +sold, coal, sand}:
      Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +tt => Sigma<&2, &2, Nat, +ec => Sigma<&2, &2, Nat, +es => Sigma<&2, &2, Nat, +gc => Sigma<&2, &2, Nat, +gs => Sigma<&2, &2, Nat, +w1 => Sigma<&2, &2, Nat, +w2 => M.Both(State(t, m, l, r1, r2, c1, c2, tt, ec, es, gc, gs, U{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault}), M.Both(Did(t, p10, p1, w1), M.Both(Did(t, p20, p2, w2), M.Both(Kept_c(m, l, zc, held_c(Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2)), gc, Nat.add(w1, w2)), M.Both(Kept_s(m, l, zs, held_s(Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), gs, Nat.add(w1, w2)), M.Both(Either<&2, &2, T.Le(2n, Nat.add(w1, w2)), Either<&2, &2, T.Le(held_c(Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2)), 598n), T.Le(held_s(Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), 358n)>>, Keep(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold)))))))>>>>>>>>>

def did_most(+t: M.Timing, +p: U32, +q: U32, +w: Nat, h: Did(t, p, q, w)) -> T.Le(w, 1n):
  match h:
    case Inl{(a, +e)}:
      A.le_of_eq(w, 1n, e)
    case Inr{(a, +e)}:
      A.le_trans(w, 0n, 1n, A.le_of_eq(w, 0n, e), {==})

def or_no(a: Bool, b: Bool, +x: {a == False{} : Bool}, +y: {b == False{} : Bool}) -> {(a || b) == False{} : Bool}:
  match a b:
    case False{} False{}:
      {==}
    case True{} b:
      is_clash({(True{} || b) == False{} : Bool}, Equal.sym(Bool, True{}, False{}, x))
    case False{} True{}:
      is_clash({(False{} || True{}) == False{} : Bool}, Equal.sym(Bool, True{}, False{}, y))

def why_left(+v1: Nat, +v2: Nat, +w: Nat, +hc: Nat, +hs: Nat, +o1: Same(Nat.add(0n, v1), 1n), +o2: Same(Nat.add(0n, v2), 1n), h: Either<&2, &2, T.Le(Nat.add(v1, v2), w), Either<&2, &2, T.Le(hc, 598n), T.Le(hs, 358n)>>) ->
    Either<&2, &2, T.Le(2n, w), Either<&2, &2, T.Le(hc, 598n), T.Le(hs, 358n)>>:
  match h:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.K{2n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{1n}}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{2n}}}], [w, v1, v2], (a, (same_r(Nat.add(0n, v1), 1n, o1), (same_r(Nat.add(0n, v2), 1n, o2), Unit{}))), {==})}
    case Inr{a}:
      Inr{a}


def line_kept_c(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +h: Line_c(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Kept_c(m, l, zz, held_c(Nat.add(stock(k), size(b)), cc), g, w):
  (a, +h1) = h
  (b1, +h2) = h1
  (c, +h3) = h2
  (d1, +kp) = h3
  kp


def line_kept_s(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +h: Line_s(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Kept_s(m, l, zz, held_s(Nat.add(stock(k), size(b)), cc), g, w):
  (a, +h1) = h
  (b1, +h2) = h1
  (c, +h3) = h2
  (d1, +kp) = h3
  kp


def settled(+t: M.Timing, +m: Nat, +l: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +r1: R.Rate, +r2: R.Rate, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool, +fo: {fault == False{} : Bool}, +cr1: T.Le(Nat.mul(gc, R.den(r1)), Nat.mul(Nat.mul(40n, m), v1)), +cr2: T.Le(Nat.mul(gs, R.den(r2)), Nat.mul(Nat.mul(20n, m), v2)), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +c1: Nat, +c2: Nat, +w1: Nat, +w2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +k_ov1: Oven(t, p10, p1, c1, w1, total(0n, done)), +k_ov2: Oven(t, p20, p2, c2, w2, total(1n, done)), +k_lc: Line_c(m, l, zc, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done)), +k_ls: Line_s(m, l, zs, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done)), +k_lk: Lack(warm, Nat.add(total(0n, done), total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), +k_ot: Outlet(Nat.is_eq(B.rem5(B.later(clock)), 0n), B.rem5(clock), m1, m2, bo, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done)), +k_kp: Keep(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold), +k_nl: {lost == False{} : Bool}, +od: Ord(0n, bo, no, bc, nc, bs, ns, done, Nil{}),
  +nx: Sigma<&2, &2, Nat, +u => Outlet0(B.rem5(B.later(clock)), m1, m2, bo, lo, u, c1, c2)>, +h0: Same(Nat.add(0n, total(0n, done)), 1n), +h1: Same(Nat.add(0n, total(1n, done)), 1n), +h6: Slot(bc, nc, 0n, total(6n, done)), +h7: Slot(bs, ns, 0n, total(7n, done))) ->
    Ticked(t, m, l, r1, r2, p10, p20, zc, zs, hh, c0, mt3(St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, Nil{}, sold, lost}, v1, v2, q1, q2, B.later(clock), fault)):
  (+cl1, +oa) = k_ov1
  (+di1, ob) = oa
  (+cl2, +oc) = k_ov2
  (+di2, oe) = oc
  (+la, lb) = k_lk
  (+un, +ot) = nx
  +ww = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [w1, w2], (did_most(t, p10, p1, w1, di1), (did_most(t, p20, p2, w2, di2), Unit{})), {==}) : T.Le(Nat.add(w1, w2), 2n)}
  (c1, (c2, (un, (ec, (es, (gc, (gs, (w1, (w2, ((cl1, (cl2, (store_c(m, l, zc, r1, v1, gc, Sk{a1, a2, f}, bc, nc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), ww, cr1, tc, h6, k_lc), (store_s(m, l, zs, r2, v2, gs, Sk{s1, s2, h}, bs, ns, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), ww, cr2, ts, h7, k_ls), (Inl{{==}}, (ot, (or_no(fault, lost, fo, k_nl), ord_over(bo, no, bc, nc, bs, ns, done, od)))))))), (di1, (di2, (line_kept_c(m, l, zc, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), total(6n, done), k_lc), (line_kept_s(m, l, zs, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), total(7n, done), k_ls), (why_left(total(0n, done), total(1n, done), Nat.add(w1, w2), held_c(Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2)), held_s(Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), h0, h1, la), k_kp)))))))))))))))


def settle_ok(st: St, +t: M.Timing, +m: Nat, +l: Nat, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +gc: Nat, +gs: Nat, +hh: Nat, +c0: Nat, +r1: R.Rate, +r2: R.Rate, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +fo: {fault == False{} : Bool}, +cr1: T.Le(Nat.mul(gc, R.den(r1)), Nat.mul(Nat.mul(40n, m), v1)), +cr2: T.Le(Nat.mul(gs, R.den(r2)), Nat.mul(Nat.mul(20n, m), v2)), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)), +hy: Through(B.tick_of(B.later(clock), warm), t, m, l, B.rem5(clock), p10, p20, zc, zs, gc, gs, hh, c0, st)) -> Ticked(t, m, l, r1, r2, p10, p20, zc, zs, hh, c0, mt3(st, v1, v2, q1, q2, B.later(clock), fault)):
  match st:
    case St{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Nil{}, +sold, +lost}:
      (+c1, +qq1) = hy
      (+c2, +qq2) = qq1
      (+w1, +qq3) = qq2
      (+w2, +qq4) = qq3
      (+tt, +qq5) = qq4
      (+ec, +qq6) = qq5
      (+es, +qq7) = qq6
      (+k_ov1, +qq8) = qq7
      (+k_ov2, +qq9) = qq8
      (+k_lc, +qq10) = qq9
      (+k_ls, +qq11) = qq10
      (+k_lk, +qq12) = qq11
      (+k_ot, +qq13) = qq12
      (+k_kp, +qq14) = qq13
      (+k_nl, +od) = qq14
      (+h0, +r_1) = od
      (+h1, +r_2) = r_1
      (+h3, +r_3) = r_2
      (+h6, +r_4) = r_3
      (+h7, r_5) = r_4
      settled(t, m, l, p10, p20, zc, zs, gc, gs, hh, c0, r1, r2, v1, v2, q1, q2, clock, warm, fault, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost, fo, cr1, cr2, tc, ts, c1, c2, w1, w2, tt, ec, es, k_ov1, k_ov2, k_lc, k_ls, k_lk, k_ot, k_kp, k_nl, od, outlet_next(clock, m1, m2, bo, no, lo, tt, c1, c2, total(0n, done), total(1n, done), total(3n, done), h0, h1, h3, k_ot), h0, h1, h6, h7)
    case St{z, done, Con{i, r}, sold, lost}:
      is_clash(Ticked(t, m, l, r1, r2, p10, p20, zc, zs, hh, c0, mt3(St{z, done, Con{i, r}, sold, lost}, v1, v2, q1, q2, B.later(clock), fault)), hy)


def cold_ok(+warm: Bool, +a: Nat, +n: Nat, +cc: Nat, +hn: T.Le(n, 3n), +hc: T.Le(cc, 78n), h: Either<&2, &2, M.Yes(warm), T.Le(a, 0n)>) -> Either<&2, &2, M.Yes(warm), T.Le(held_c(Nat.add(a, n), cc), 598n)>:
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+z}:
      Inr{T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.K{598n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{39n, T.V{1n}}}, T.K{117n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{2n}, T.K{78n}}], [a, n, cc], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{39n, T.V{1n}}}, T.K{117n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{37n, T.V{1n}}}, T.K{111n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{37n, T.V{1n}}}, T.K{111n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{35n, T.V{1n}}}, T.K{105n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{35n, T.V{1n}}}, T.K{105n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.K{99n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.K{99n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.K{93n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.K{93n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{87n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{87n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{81n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{81n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{75n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{75n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{69n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{69n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{63n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{63n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{57n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{57n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{51n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{51n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{45n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{45n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{39n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{39n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{33n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{33n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{27n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{27n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{21n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{21n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{15n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{15n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{9n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{9n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.K{3n}}, [T.Claim{T.Times{39n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], ({T.lin(T.Claim{T.Times{39n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{37n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{37n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{35n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{35n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{33n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{33n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{31n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{31n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{29n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{27n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{25n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{23n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{21n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{19n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{17n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{15n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{13n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{11n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{9n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{7n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{0n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [a], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(3n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(5n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(7n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(9n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(11n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(13n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(15n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(17n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(19n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(21n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(23n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(25n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(27n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(29n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(31n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(33n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(35n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(37n, a), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.mul(39n, a), 0n)}, (z, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), n), 3n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(3n, n)), 9n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(5n, n)), 15n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(7n, n)), 21n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(9n, n)), 27n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(11n, n)), 33n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(13n, n)), 39n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(15n, n)), 45n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(17n, n)), 51n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(19n, n)), 57n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(21n, n)), 63n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(23n, n)), 69n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(25n, n)), 75n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(27n, n)), 81n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(29n, n)), 87n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(31n, n)), 93n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(33n, n)), 99n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(35n, n)), 105n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(37n, n)), 111n)}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, a), Nat.mul(39n, n)), 117n)}, (hn, (hc, Unit{}))), {==})}

def keep_start(t: M.Timing, +q: Nat, +n: Nat, +cc: Nat) -> Keep(t, Nat.mul(40n, Nat.add(q, n)), cc, 0n, cc, q, n, 0n):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      A.le_refl(Nat.add(Nat.mul(40n, Nat.add(q, n)), cc))


def tick2_ok(f2: Fd, +t: M.Timing, +m: Nat, +l: Nat, +r1: R.Rate, +r2: R.Rate, +e1: Bool, +e2: Bool, +hl: T.Le(l, Nat.mul(2n, m)), +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +zc: Nat, +zs: Nat, +v1: Nat, +q1: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +fo: {fault == False{} : Bool}, +c1: Nat, +c2: Nat, +tt: Nat, +ck1: Clock(t, c1, p1), +ck2: Clock(t, c2, p2), +fic: Fits(Sk{a1, a2, f}), +fis: Fits(Sk{s1, s2, h}), +cold: Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a1, a2), 0n)>, +ot: Outlet0(B.rem5(clock), m1, m2, bo, lo, tt, c1, c2), +gc: Nat, +ec: Nat, +cr1: T.Le(Nat.mul(gc, R.den(r1)), Nat.mul(Nat.mul(40n, m), v1)), +hbc: Belt_f(ec, bc, lc), +tc: T.Le(gc, Nat.mul(200n, m)), +kc_: K_c(m, l, held_c(Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2)), gc, len_f(ec, bc), 0n, 0n), +kpc: Kept_c(m, l, zc, held_c(Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2)), gc, 0n), +hs: Fed_s(m, l, R.den(r2), Nat.add(s1, s2), Nat.add(c1, c2), ls, zs, f2), +os: Fedo7(bo, no, bc, nc, f2)) -> Ticked(t, m, l, r1, r2, p1, p2, zc, zs, Nat.mul(40n, Nat.add(Nat.add(m1, m2), size(bo))), Nat.add(c1, c2), mt2(f2, v1, q1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, gain_of(t), full_of(t), e1, e2, B.tick_of(B.later(clock), warm), B.later(clock), fault)):
  match f2:
    case Fd{+v2, +q2, +bs, +ns, +todo}:
      (+gs, +x1) = hs
      (+es, +x2) = x1
      (+cr2, +x3) = x2
      (+hbs, +x4) = x3
      (+ts, +x5) = x4
      (+ks_, +kps) = x5
      +od = {os : Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, todo)}
      settle_ok(mrun(44n, gain_of(t), full_of(t), e1, e2, B.tick_of(B.later(clock), warm), St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}), t, m, l, p1, p2, zc, zs, gc, gs, Nat.mul(40n, Nat.add(Nat.add(m1, m2), size(bo))), Nat.add(c1, c2), r1, r2, v1, v2, q1, q2, clock, warm, fault, fo, cr1, cr2, tc, ts,
        run_ok(44n, B.tick_of(B.later(clock), warm), t, m, l, B.rem5(clock), p1, p2, zc, zs, gc, gs, Nat.mul(40n, Nat.add(Nat.add(m1, m2), size(bo))), Nat.add(c1, c2), hl, rem5_low(clock), tc, ts, e1, e2, St{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}, (c1, (c2, (0n, (0n, (tt, (ec, (es, ((ck1, (Inr{({==}, {==})}, Inr{({==}, {==})})), ((ck2, (Inr{({==}, {==})}, Inr{({==}, {==})})), ((fic, (hbc, (Inl{{==}}, (kc_, kpc)))), ((fis, (hbs, (Inl{{==}}, (ks_, kps)))), ((Inl{{==}}, cold_ok(warm, Nat.add(a1, a2), size(bc), Nat.add(c1, c2), size_most(bc), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{78n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}], [c1, c2], (clock_top(t, c1, p1, ck1), (clock_top(t, c2, p2, ck2), Unit{})), {==}), cold)), (ot, (keep_start(t, Nat.add(m1, m2), size(bo), Nat.add(c1, c2)), ({==}, od)))))))))))))))))


def tick1_ok(f1: Fd, +t: M.Timing, +m: Nat, +l: Nat, +r1: R.Rate, +r2: R.Rate, +e1: Bool, +e2: Bool, +hl: T.Le(l, Nat.mul(2n, m)), +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +zc: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +fo: {fault == False{} : Bool}, +c1: Nat, +c2: Nat, +tt: Nat, +ck1: Clock(t, c1, p1), +ck2: Clock(t, c2, p2), +fic: Fits(Sk{a1, a2, f}), +fis: Fits(Sk{s1, s2, h}), +cold: Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a1, a2), 0n)>, +ot: Outlet0(B.rem5(clock), m1, m2, bo, lo, tt, c1, c2), +gs: Nat, +es: Nat, +use: T.Le(Nat.mul(l, R.den(r2)), Nat.mul(Nat.mul(20n, m), R.num(r2))), +hc: Fed_c(m, l, R.den(r1), Nat.add(a1, a2), Nat.add(c1, c2), lc, zc, f1), +hs: Store_s(m, l, r2, v2, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2)), +oc: Fedo6(bo, no, bs, ns, f1)) -> Ticked(t, m, l, r1, r2, p1, p2, zc, stock_s(m, Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2), gs), Nat.mul(40n, Nat.add(Nat.add(m1, m2), size(bo))), Nat.add(c1, c2), mt1(f1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, gain_of(t), full_of(t), e1, e2, r2, v2, B.tick_of(B.later(clock), warm), B.later(clock), fault)):
  match f1:
    case Fd{+v1, +q1, +bc, +nc, +todo}:
      (+gc, +x1) = hc
      (+ec, +x2) = x1
      (+cr1, +x3) = x2
      (+hbc, +x4) = x3
      (+tc, +x5) = x4
      (+kc_, +kpc) = x5
      (sf, +y1) = hs
      (+cr, +y2) = y1
      (+top, +y3) = y2
      (+hbs, +y4) = y3
      (+he, +ks_) = y4
      +od = {oc : Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, todo)}
      tick2_ok(mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), t, m, l, r1, r2, e1, e2, hl, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, zc, stock_s(m, Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2), gs), v1, q1, clock, warm, fault, fo, c1, c2, tt, ck1, ck2, fic, fis, cold, ot, gc, ec, cr1, hbc, tc, kc_, kpc,
        feed_s(m, l, R.num(r2), R.den(r2), Nat.add(s1, s2), Nat.add(c1, c2), ls, 7n, v2, bs, ns, todo, gs, es, 2n, {==}, hl, use, cr, hbs, he, top, ks_),
        fedo7_ok(bo, no, bc, nc, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo, od))


def tick1_of(+t: M.Timing, +m: Nat, +l: Nat, +r1: R.Rate, +r2: R.Rate, +e1: Bool, +e2: Bool, +hl: T.Le(l, Nat.mul(2n, m)), +use1: T.Le(Nat.mul(l, R.den(r1)), Nat.mul(Nat.mul(40n, m), R.num(r1))), +use2: T.Le(Nat.mul(l, R.den(r2)), Nat.mul(Nat.mul(20n, m), R.num(r2))), +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +order: +List<Nat>, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +c1: Nat, +c2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat,
  +ck1: Clock(t, c1, p1), +ck2: Clock(t, c2, p2), +cold: Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a1, a2), 0n)>, +ot: Outlet0(B.rem5(clock), m1, m2, bo, lo, tt, c1, c2), +fo: {fault == False{} : Bool}, +od: Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, order), +sc: Store_c(m, l, r1, v1, gc, Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2)), +ss: Store_s(m, l, r2, v2, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2))) -> Ticked(t, m, l, r1, r2, p1, p2, stock_c(m, Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2), gc), stock_s(m, Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2), gs), Nat.mul(40n, Nat.add(Nat.add(m1, m2), size(bo))), Nat.add(c1, c2), mtick(gain_of(t), full_of(t), e1, e2, r1, r2, U{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault})):
  (+fic, +y1) = sc
  (+cr, +y2) = y1
  (+top, +y3) = y2
  (+hbc, +y4) = y3
  (+he, +kc_) = y4
  (+fis, sz) = ss
  tick1_ok(mfill(6n, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order), t, m, l, r1, r2, e1, e2, hl, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, stock_c(m, Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2), gc), v2, clock, warm, fault, fo, c1, c2, tt, ck1, ck2, fic, fis, cold, ot, gs, es, use2,
    feed_c(m, l, R.num(r1), R.den(r1), Nat.add(a1, a2), Nat.add(c1, c2), lc, 6n, v1, bc, nc, order, gc, ec, 2n, {==}, hl, use1, cr, hbc, he, top, kc_),
    ss, fedo6_ok(bo, no, bs, ns, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order, od))

# A tick keeps the state, and says how much was worked, held and sold.
def tick_ok(+t: M.Timing, +m: Nat, +l: Nat, +r1: R.Rate, +r2: R.Rate, +e1: Bool, +e2: Bool, +hl: T.Le(l, Nat.mul(2n, m)), +use1: T.Le(Nat.mul(l, R.den(r1)), Nat.mul(Nat.mul(40n, m), R.num(r1))), +use2: T.Le(Nat.mul(l, R.den(r2)), Nat.mul(Nat.mul(20n, m), R.num(r2))), +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat, +bc: Pos, +lc: U32, +nc: Nat, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +order: +List<Nat>, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +c1: Nat, +c2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat,
  +hy: State(t, m, l, r1, r2, c1, c2, tt, ec, es, gc, gs, U{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault})) -> Ticked(t, m, l, r1, r2, p1, p2, stock_c(m, Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2), gc), stock_s(m, Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2), gs), Nat.mul(40n, Nat.add(Nat.add(m1, m2), size(bo))), Nat.add(c1, c2), mtick(gain_of(t), full_of(t), e1, e2, r1, r2, U{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault})):
  (+ck1, +i1) = hy
  (+ck2, +i2) = i1
  (+sc, +i3) = i2
  (+ss, +i4) = i3
  (+cold, +i5) = i4
  (+ot, +i6) = i5
  (+fo, +od) = i6
  tick1_of(t, m, l, r1, r2, e1, e2, hl, use1, use2, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, order, v1, v2, clock, warm, fault, c1, c2, tt, ec, es, gc, gs, ck1, ck2, cold, ot, fo, od, sc, ss)



# ---- For ever ----

# What stays the same: the smelters owe l / m of a tick each tick; r1, r2: coal and sand a tick.
type Aim is Data:
  Aim{m: Nat, l: Nat, r1: R.Rate, r2: R.Rate, e1: Bool, e2: Bool}

type Far is Data:
  Far{c1: Nat, c2: Nat, tt: Nat, ec: Nat, es: Nat, gc: Nat, gs: Nat}

def aimed(+t: M.Timing, e: Aim, g: Far, x: Run) -> Data:
  match e g x:
    case Aim{+m, +l, +r1, +r2, +e1, +e2} Far{+c1, +c2, +tt, +ec, +es, +gc, +gs} Run{+env, +u}:
      M.Both({env == Env{gain_of(t), full_of(t), e1, e2, r1, r2} : Env}, M.Both(T.Le(1n, m), M.Both(T.Le(l, Nat.mul(2n, m)), M.Both(T.Le(Nat.mul(l, R.den(r1)), Nat.mul(Nat.mul(40n, m), R.num(r1))), M.Both(T.Le(Nat.mul(l, R.den(r2)), Nat.mul(Nat.mul(20n, m), R.num(r2))), State(t, m, l, r1, r2, c1, c2, tt, ec, es, gc, gs, u))))))

def coal_in(+m: Nat, +c1: Nat, +c2: Nat, +gc: Nat, u: U) -> Nat:
  match u:
    case U{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}:
      stock_c(m, Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2), gc)

def sand_in(+m: Nat, +c1: Nat, +c2: Nat, +gs: Nat, u: U) -> Nat:
  match u:
    case U{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}:
      stock_s(m, Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2), gs)

# Silicon held, in ticks of work, with what the smelters have done of the next.
def done_in(+c1: Nat, +c2: Nat, u: U) -> Nat:
  match u:
    case U{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}:
      Nat.add(Nat.mul(40n, Nat.add(Nat.add(m1, m2), size(bo))), Nat.sub(80n, Nat.add(c1, c2)))

def coal_at(e: Aim, g: Far, x: Run) -> Nat:
  match e g x:
    case Aim{+m, +l, +r1, +r2, +e1, +e2} Far{+c1, +c2, +tt, +ec, +es, +gc, +gs} Run{env, u}:
      coal_in(m, c1, c2, gc, u)

def sand_at(e: Aim, g: Far, x: Run) -> Nat:
  match e g x:
    case Aim{+m, +l, +r1, +r2, +e1, +e2} Far{+c1, +c2, +tt, +ec, +es, +gc, +gs} Run{env, u}:
      sand_in(m, c1, c2, gs, u)

def done_at(e: Aim, g: Far, x: Run) -> Nat:
  match e g x:
    case Aim{+m, +l, +r1, +r2, +e1, +e2} Far{+c1, +c2, +tt, +ec, +es, +gc, +gs} Run{env, u}:
      done_in(c1, c2, u)

def owes(e: Aim) -> Nat:
  match e:
    case Aim{m, l, r1, r2, e1, e2}:
      l

def part(e: Aim) -> Nat:
  match e:
    case Aim{m, l, r1, r2, e1, e2}:
      m

def coal_most(e: Aim) -> Nat:
  Nat.mul(part(e), 799n)

def sand_most(e: Aim) -> Nat:
  Nat.mul(part(e), 459n)

def worked(+t: M.Timing, +x: Run) -> Nat:
  T.between(t, mdial(x), mdial(mstep(x)))

def Lined(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(a, owed), Nat.add(b, done)), T.Le(full, b)>

def Cause(+owed: Nat, +done: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat) -> Data:
  Either<&2, &2, T.Le(owed, done), Either<&2, &2, T.Le(1n+a, b), T.Le(1n+c, d)>>

# What a tick with result k owes: the state again, the supply lines, and the silicon.
def After(+t: M.Timing, +m: Nat, +l: Nat, +r1: R.Rate, +r2: R.Rate, +e1: Bool, +e2: Bool, +zc: Nat, +zs: Nat, +zd: Nat, +w: Nat, +k: Tk) -> Data:
  Sigma<&2, &2, Far, +h => M.Both(aimed(t, Aim{m, l, r1, r2, e1, e2}, h, Run{Env{gain_of(t), full_of(t), e1, e2, r1, r2}, u_of(k)}),
    M.Both(Lined(zc, coal_at(Aim{m, l, r1, r2, e1, e2}, h, Run{Env{gain_of(t), full_of(t), e1, e2, r1, r2}, u_of(k)}), l, Nat.mul(m, w), Nat.mul(m, 799n)),
      M.Both(Lined(zs, sand_at(Aim{m, l, r1, r2, e1, e2}, h, Run{Env{gain_of(t), full_of(t), e1, e2, r1, r2}, u_of(k)}), l, Nat.mul(m, w), Nat.mul(m, 459n)),
        M.Both(Cause(l, Nat.mul(m, w), coal_at(Aim{m, l, r1, r2, e1, e2}, h, Run{Env{gain_of(t), full_of(t), e1, e2, r1, r2}, u_of(k)}), Nat.mul(m, 799n), sand_at(Aim{m, l, r1, r2, e1, e2}, h, Run{Env{gain_of(t), full_of(t), e1, e2, r1, r2}, u_of(k)}), Nat.mul(m, 459n)),
          Nom(t, T.Le(Nat.add(w, zd), Nat.add(Nat.mul(40n, msold(k)), done_at(Aim{m, l, r1, r2, e1, e2}, h, Run{Env{gain_of(t), full_of(t), e1, e2, r1, r2}, u_of(k)}))))))))>

# w is the work that is counted.
def Counted(+t: M.Timing, +n: Nat, +w: Nat) -> Data:
  M.Both(T.Le(w, n), Nom(t, T.Le(n, w)))

def no_clock.at(t: M.Timing, +c: Nat, +p: U32, h: Clock(t, c, p)) -> Counted(t, M.ones(U32.is_eq(p, T.pace(t, p))), 0n):
  match t:
    case M.Float{}:
      (A.zero_le(M.ones(U32.is_eq(p, T.pace(M.Float{}, p)))), Unit{})
    case M.Nominal{}:
      %Equal.sym(Bool, U32.is_eq(p, T.pace(M.Nominal{}, p)), False{}, still_ok(c, p, h)) : Counted(M.Nominal{}, M.ones(_), 0n)
      ({==}, {==})

def one_counted(t: M.Timing) -> Counted(t, 1n, 1n):
  match t:
    case M.Float{}:
      ({==}, Unit{})
    case M.Nominal{}:
      ({==}, {==})

def did_count(+t: M.Timing, +c: Nat, +p: U32, +q: U32, +w: Nat, +ck: Clock(t, c, p), h: Did(t, p, q, w)) -> Counted(t, M.ones(U32.is_eq(q, T.pace(t, p))), w):
  match h:
    case Inl{(+a, +b)}:
      %Equal.sym(Nat, w, 1n, b) : Counted(t, M.ones(U32.is_eq(q, T.pace(t, p))), _)
      %Equal.sym(U32, q, T.pace(t, p), a) : Counted(t, M.ones(U32.is_eq(_, T.pace(t, p))), 1n)
      %Equal.sym(Bool, U32.is_eq(T.pace(t, p), T.pace(t, p)), True{}, M.u32_same(T.pace(t, p))) : Counted(t, M.ones(_), 1n)
      one_counted(t)
    case Inr{(+a, +b)}:
      %Equal.sym(Nat, w, 0n, b) : Counted(t, M.ones(U32.is_eq(q, T.pace(t, p))), _)
      %Equal.sym(U32, q, p, a) : Counted(t, M.ones(U32.is_eq(_, T.pace(t, p))), 0n)
      no_clock.at(t, c, p, ck)

def left_of(-A: Data, -B: Data, p: M.Both(A, B)) -> A:
  (a, b) = p
  a

def stage_of(t: M.Timing, +w1: Nat, +w2: Nat, +n1: Nat, +n2: Nat, +q0: Nat, +q: Nat, +n: Nat, +sold: Nat, +c0: Nat, +cc: Nat, +h0: T.Le(c0, 78n), +h1: T.Le(cc, 78n),
  +a: Counted(t, n1, w1), +b: Counted(t, n2, w2), +k: Keep(t, Nat.mul(40n, q0), c0, Nat.add(w1, w2), cc, q, n, sold)) ->
    Nom(t, T.Le(Nat.add(Nat.add(n1, Nat.add(n2, 0n)), Nat.add(Nat.mul(40n, q0), Nat.sub(80n, c0))), Nat.add(Nat.mul(40n, sold), Nat.add(Nat.mul(40n, Nat.add(q, n)), Nat.sub(80n, cc))))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      (a0, +a1) = a
      (b0, +b1) = b
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}, T.Plus{T.Times{40n, T.V{4n}}, T.Plus{T.Times{40n, T.Plus{T.V{5n}, T.V{6n}}}, T.V{7n}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.V{8n}}, T.Plus{T.Plus{T.Plus{T.Times{40n, T.V{4n}}, T.Times{40n, T.V{5n}}}, T.Times{40n, T.V{6n}}}, T.V{9n}}}, T.Claim{T.Plus{T.V{9n}, T.V{3n}}, T.K{80n}}, T.Claim{T.K{80n}, T.Plus{T.V{8n}, T.V{7n}}}], [n1, n2, q0, Nat.sub(80n, c0), sold, q, n, Nat.sub(80n, cc), cc, c0], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Times{40n, T.V{4n}}, T.Times{40n, T.V{5n}}}, T.Times{40n, T.V{6n}}}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{8n}, T.V{9n}}, T.Times{40n, T.V{2n}}}, T.V{3n}}, T.Plus{T.Times{40n, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.V{7n}}}, T.Claim{T.V{0n}, T.V{8n}}, T.Claim{T.V{1n}, T.V{9n}}], [n1, n2, q0, cc, sold, q, n, c0, w1, w2], (k, (a1, (b1, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(n1, n2), Nat.mul(40n, q0)), cc), Nat.add(Nat.add(Nat.add(Nat.mul(40n, sold), Nat.mul(40n, q)), Nat.mul(40n, n)), c0))}, (A.le_of_eq(Nat.add(c0, Nat.sub(80n, c0)), 80n, A.add_sub_of_le(c0, 80n, A.le_trans(c0, 78n, 80n, h0, {==}))), (A.le_of_eq(80n, Nat.add(cc, Nat.sub(80n, cc)), Equal.sym(Nat, Nat.add(cc, Nat.sub(80n, cc)), 80n, A.add_sub_of_le(cc, 80n, A.le_trans(cc, 78n, 80n, h1, {==})))), Unit{}))), {==})

def owed_done(+m: Nat, +l: Nat, +w: Nat, +n: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +a: T.Le(2n, w), +b: T.Le(w, n)) -> T.Le(l, Nat.mul(m, n)):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{3n}}], [l, Nat.mul(m, n), m, Nat.mul(m, 2n)], (hl, (mul_up(m, 2n, n, A.le_trans(2n, w, n, a, b)), (same_r(Nat.mul(m, 2n), Nat.mul(2n, m), swap_mul(m, 2n)), Unit{}))), {==})


def lined_c(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +g: Nat, +w: Nat, +n: Nat, +hw: T.Le(w, 2n), +b: T.Le(w, n), k: Kept_c(m, l, z, h, g, w)) -> Lined(z, Nat.add(Nat.mul(m, h), g), l, Nat.mul(m, n), Nat.mul(m, 799n)):
  match k:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{4n}}], [z, l, Nat.mul(m, h), g, Nat.mul(m, n), Nat.mul(m, Nat.add(h, w)), Nat.mul(m, w)], (a, (same_l(Nat.mul(m, Nat.add(h, w)), Nat.add(Nat.mul(m, h), Nat.mul(m, w)), split_mul(m, h, w)), (mul_up(m, w, n, b), Unit{}))), {==})}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{4n}}}, T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{3n}}], [Nat.mul(m, 799n), Nat.mul(m, h), g, Nat.mul(m, 801n), Nat.mul(m, 2n)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{3n}}], [Nat.mul(m, 801n), Nat.mul(m, h), g, Nat.mul(m, 2n), Nat.mul(m, Nat.add(h, w)), Nat.mul(m, w)], (a, (same_l(Nat.mul(m, Nat.add(h, w)), Nat.add(Nat.mul(m, h), Nat.mul(m, w)), split_mul(m, h, w)), (mul_up(m, w, 2n, hw), Unit{}))), {==}) : T.Le(Nat.mul(m, 801n), Nat.add(Nat.add(Nat.mul(m, h), g), Nat.mul(m, 2n)))}, (same_r(Nat.mul(m, 801n), Nat.add(Nat.mul(m, 799n), Nat.mul(m, 2n)), split_mul(m, 799n, 2n)), Unit{})), {==})}

def low_c(+m: Nat, +h: Nat, +g: Nat, +one_: T.Le(1n, m), +a: T.Le(h, 598n), +top: T.Le(g, Nat.mul(200n, m))) -> T.Le(1n+Nat.add(Nat.mul(m, h), g), Nat.mul(m, 799n)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.K{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{4n}}, T.V{3n}}], [Nat.mul(m, h), g, Nat.mul(m, 799n), Nat.mul(201n, m), Nat.mul(200n, m), m], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Claim{T.Plus{T.V{6n}, T.V{7n}}, T.V{3n}}, T.Claim{T.V{2n}, T.V{7n}}], [Nat.mul(m, h), g, Nat.mul(201n, m), Nat.mul(m, 799n), Nat.mul(200n, m), m, Nat.mul(m, 598n), Nat.mul(m, 201n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.K{1n}, T.V{3n}}, T.Claim{T.V{0n}, T.V{4n}}], [Nat.mul(m, h), g, Nat.mul(200n, m), m, Nat.mul(m, 598n)], (top, (one_, (mul_up(m, h, 598n, a), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(m, h), g), 1n), Nat.add(Nat.add(Nat.mul(200n, m), m), Nat.mul(m, 598n)))}, (same_r(Nat.mul(m, 799n), Nat.add(Nat.mul(m, 598n), Nat.mul(m, 201n)), split_mul(m, 598n, 201n)), (same_r(Nat.mul(m, 201n), Nat.mul(201n, m), swap_mul(m, 201n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(m, h), g), Nat.mul(201n, m)), 1n), Nat.add(Nat.add(Nat.mul(m, 799n), Nat.mul(200n, m)), m))}, (A.le_refl(Nat.mul(201n, m)), Unit{})), {==})


def lined_s(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +g: Nat, +w: Nat, +n: Nat, +hw: T.Le(w, 2n), +b: T.Le(w, n), k: Kept_s(m, l, z, h, g, w)) -> Lined(z, Nat.add(Nat.mul(m, h), g), l, Nat.mul(m, n), Nat.mul(m, 459n)):
  match k:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{4n}}], [z, l, Nat.mul(m, h), g, Nat.mul(m, n), Nat.mul(m, Nat.add(h, w)), Nat.mul(m, w)], (a, (same_l(Nat.mul(m, Nat.add(h, w)), Nat.add(Nat.mul(m, h), Nat.mul(m, w)), split_mul(m, h, w)), (mul_up(m, w, n, b), Unit{}))), {==})}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{4n}}}, T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{3n}}], [Nat.mul(m, 459n), Nat.mul(m, h), g, Nat.mul(m, 461n), Nat.mul(m, 2n)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{3n}}], [Nat.mul(m, 461n), Nat.mul(m, h), g, Nat.mul(m, 2n), Nat.mul(m, Nat.add(h, w)), Nat.mul(m, w)], (a, (same_l(Nat.mul(m, Nat.add(h, w)), Nat.add(Nat.mul(m, h), Nat.mul(m, w)), split_mul(m, h, w)), (mul_up(m, w, 2n, hw), Unit{}))), {==}) : T.Le(Nat.mul(m, 461n), Nat.add(Nat.add(Nat.mul(m, h), g), Nat.mul(m, 2n)))}, (same_r(Nat.mul(m, 461n), Nat.add(Nat.mul(m, 459n), Nat.mul(m, 2n)), split_mul(m, 459n, 2n)), Unit{})), {==})}

def low_s(+m: Nat, +h: Nat, +g: Nat, +one_: T.Le(1n, m), +a: T.Le(h, 358n), +top: T.Le(g, Nat.mul(100n, m))) -> T.Le(1n+Nat.add(Nat.mul(m, h), g), Nat.mul(m, 459n)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.K{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{4n}}, T.V{3n}}], [Nat.mul(m, h), g, Nat.mul(m, 459n), Nat.mul(101n, m), Nat.mul(100n, m), m], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Claim{T.Plus{T.V{6n}, T.V{7n}}, T.V{3n}}, T.Claim{T.V{2n}, T.V{7n}}], [Nat.mul(m, h), g, Nat.mul(101n, m), Nat.mul(m, 459n), Nat.mul(100n, m), m, Nat.mul(m, 358n), Nat.mul(m, 101n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.K{1n}, T.V{3n}}, T.Claim{T.V{0n}, T.V{4n}}], [Nat.mul(m, h), g, Nat.mul(100n, m), m, Nat.mul(m, 358n)], (top, (one_, (mul_up(m, h, 358n, a), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(m, h), g), 1n), Nat.add(Nat.add(Nat.mul(100n, m), m), Nat.mul(m, 358n)))}, (same_r(Nat.mul(m, 459n), Nat.add(Nat.mul(m, 358n), Nat.mul(m, 101n)), split_mul(m, 358n, 101n)), (same_r(Nat.mul(m, 101n), Nat.mul(101n, m), swap_mul(m, 101n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(m, h), g), Nat.mul(101n, m)), 1n), Nat.add(Nat.add(Nat.mul(m, 459n), Nat.mul(100n, m)), m))}, (A.le_refl(Nat.mul(101n, m)), Unit{})), {==})


def cause_of(+m: Nat, +l: Nat, +w: Nat, +n: Nat, +a: Nat, +b: Nat, +gc: Nat, +gs: Nat, +one_: T.Le(1n, m), +hl: T.Le(l, Nat.mul(2n, m)), +up: T.Le(w, n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)),
  h: Either<&2, &2, T.Le(2n, w), Either<&2, &2, T.Le(a, 598n), T.Le(b, 358n)>>) -> Cause(l, Nat.mul(m, n), Nat.add(Nat.mul(m, a), gc), Nat.mul(m, 799n), Nat.add(Nat.mul(m, b), gs), Nat.mul(m, 459n)):
  match h:
    case Inl{+x}:
      Inl{owed_done(m, l, w, n, hl, x, up)}
    case Inr{Inl{+x}}:
      Inr{Inl{low_c(m, a, gc, one_, x, tc)}}
    case Inr{Inr{+x}}:
      Inr{Inr{low_s(m, b, gs, one_, x, ts)}}

def both_up(+t: M.Timing, +n1: Nat, +n2: Nat, +w1: Nat, +w2: Nat, +a: Counted(t, n1, w1), +b: Counted(t, n2, w2)) -> T.Le(Nat.add(w1, w2), Nat.add(n1, Nat.add(n2, 0n))):
  (+x, a1) = a
  (+y, b1) = b
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [w1, w2, n1, n2], (x, (y, Unit{})), {==})

def clocks_top(+t: M.Timing, +c1: Nat, +c2: Nat, +p1: U32, +p2: U32, +a: Clock(t, c1, p1), +b: Clock(t, c2, p2)) -> T.Le(Nat.add(c1, c2), 78n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{78n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}], [c1, c2], (clock_top(t, c1, p1, a), (clock_top(t, c2, p2, b), Unit{})), {==})

def after_ok(k: Tk, +t: M.Timing, +m: Nat, +l: Nat, +r1: R.Rate, +r2: R.Rate, +e1: Bool, +e2: Bool, +q1: U32, +q2: U32, +f0: Bool, +zc: Nat, +zs: Nat, +q0: Nat, +a1_: Nat, +a2_: Nat, +one_: T.Le(1n, m), +hl: T.Le(l, Nat.mul(2n, m)), +use1: T.Le(Nat.mul(l, R.den(r1)), Nat.mul(Nat.mul(40n, m), R.num(r1))), +use2: T.Le(Nat.mul(l, R.den(r2)), Nat.mul(Nat.mul(20n, m), R.num(r2))),
  +old1: Clock(t, a1_, q1), +old2: Clock(t, a2_, q2), +hy: Ticked(t, m, l, r1, r2, q1, q2, zc, zs, Nat.mul(40n, q0), Nat.add(a1_, a2_), k)) ->
    After(t, m, l, r1, r2, e1, e2, zc, zs, Nat.add(Nat.mul(40n, q0), Nat.sub(80n, Nat.add(a1_, a2_))), T.between(t, T.Dial{f0, [q1, q2]}, udial(u_of(k))), k):
  match k:
    case Tk{U{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}, +sold, coal, sand}:
      (+c1, +i0) = hy
      (+c2, +i1) = i0
      (+tt, +i2) = i1
      (+ec, +i3) = i2
      (+es, +i4) = i3
      (+gc, +i5) = i4
      (+gs, +i6) = i5
      (+w1, +i7) = i6
      (+w2, +i8) = i7
      (+st, +j0) = i8
      (+ck1, +st_0) = st
      (+ck2, +st_1) = st_0
      (+sc, +st_2) = st_1
      (+fc, +sc_0) = sc
      (+cr1, +sc_1) = sc_0
      (+tc, +sc_z) = sc_1
      (+ss, +st_3) = st_2
      (+fs_, +ss_0) = ss
      (+cr2, +ss_1) = ss_0
      (+ts, +ss_z) = ss_1
      (+cold, +st_4) = st_3
      (+ot, +st_5) = st_4
      (+fo, +od) = st_5
      (+di1, +j1) = j0
      (+di2, +j2) = j1
      (+kc_, +j3) = j2
      (+ks_, +j4) = j3
      (+wy, +kp) = j4
      +n1 = {did_count(t, a1_, q1, p1, w1, old1, di1) : Counted(t, M.ones(U32.is_eq(p1, T.pace(t, q1))), w1)}
      +n2 = {did_count(t, a2_, q2, p2, w2, old2, di2) : Counted(t, M.ones(U32.is_eq(p2, T.pace(t, q2))), w2)}
      +up = {both_up(t, M.ones(U32.is_eq(p1, T.pace(t, q1))), M.ones(U32.is_eq(p2, T.pace(t, q2))), w1, w2, n1, n2) : T.Le(Nat.add(w1, w2), Nat.add(M.ones(U32.is_eq(p1, T.pace(t, q1))), Nat.add(M.ones(U32.is_eq(p2, T.pace(t, q2))), 0n)))}
      +ww = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [w1, w2], (did_most(t, q1, p1, w1, di1), (did_most(t, q2, p2, w2, di2), Unit{})), {==}) : T.Le(Nat.add(w1, w2), 2n)}
      %Equal.sym(Bool, fault, False{}, fo) : After(t, m, l, r1, r2, e1, e2, zc, zs, Nat.add(Nat.mul(40n, q0), Nat.sub(80n, Nat.add(a1_, a2_))), T.between(t, T.Dial{f0, [q1, q2]}, T.Dial{_, [p1, p2]}), Tk{U{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, _}, sold, coal, sand})
      (Far{c1, c2, tt, ec, es, gc, gs}, (({==}, (one_, (hl, (use1, (use2, (ck1, (ck2, (sc, (ss, (cold, (ot, ({==}, od)))))))))))),
        (lined_c(m, l, zc, held_c(Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2)), gc, Nat.add(w1, w2), Nat.add(M.ones(U32.is_eq(p1, T.pace(t, q1))), Nat.add(M.ones(U32.is_eq(p2, T.pace(t, q2))), 0n)), ww, up, kc_), (lined_s(m, l, zs, held_s(Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), gs, Nat.add(w1, w2), Nat.add(M.ones(U32.is_eq(p1, T.pace(t, q1))), Nat.add(M.ones(U32.is_eq(p2, T.pace(t, q2))), 0n)), ww, up, ks_),
          (cause_of(m, l, Nat.add(w1, w2), Nat.add(M.ones(U32.is_eq(p1, T.pace(t, q1))), Nat.add(M.ones(U32.is_eq(p2, T.pace(t, q2))), 0n)), held_c(Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2)), held_s(Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2)), gc, gs, one_, hl, up, tc, ts, wy),
            stage_of(t, w1, w2, M.ones(U32.is_eq(p1, T.pace(t, q1))), M.ones(U32.is_eq(p2, T.pace(t, q2))), q0, Nat.add(m1, m2), size(bo), sold, Nat.add(a1_, a2_), Nat.add(c1, c2),
              clocks_top(t, a1_, a2_, q1, q2, old1, old2), clocks_top(t, c1, c2, p1, p2, ck1, ck2), n1, n2, kp))))))

# One tick of a run.
def Go(+t: M.Timing, +e: Aim, +g: Far, +x: Run) -> Data:
  Sigma<&2, &2, Far, +h => M.Both(aimed(t, e, h, mstep(x)),
    M.Both(Lined(coal_at(e, g, x), coal_at(e, h, mstep(x)), owes(e), Nat.mul(part(e), worked(t, x)), coal_most(e)),
      M.Both(Lined(sand_at(e, g, x), sand_at(e, h, mstep(x)), owes(e), Nat.mul(part(e), worked(t, x)), sand_most(e)),
        M.Both(Cause(owes(e), Nat.mul(part(e), worked(t, x)), coal_at(e, h, mstep(x)), coal_most(e), sand_at(e, h, mstep(x)), sand_most(e)),
          Nom(t, T.Le(Nat.add(worked(t, x), done_at(e, g, x)), Nat.add(Nat.mul(40n, msold(mreport(x))), done_at(e, h, mstep(x)))))))))>

def go_ok(+t: M.Timing, e: Aim, g: Far, x: Run, +i: aimed(t, e, g, x)) -> Go(t, e, g, x):
  match e g x:
    case Aim{+m, +l, +r1, +r2, +e1, +e2} Far{+c1, +c2, +tt, +ec, +es, +gc, +gs} Run{+env, U{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}}:
      (+same, +i0) = i
      (+one_, +k_0) = i0
      (+hl, +k_1) = k_0
      (+use1, +k_2) = k_1
      (+use2, +st) = k_2
      (+ck1, +s_0) = st
      (+ck2, +s_1) = s_0
      (+sc, +s_2) = s_1
      (+ss, +s_3) = s_2
      (+cold, +s_4) = s_3
      (+ot, +s_5) = s_4
      (+fo, +od) = s_5
      %Equal.sym(Env, env, Env{gain_of(t), full_of(t), e1, e2, r1, r2}, same) : Go(t, Aim{m, l, r1, r2, e1, e2}, Far{c1, c2, tt, ec, es, gc, gs}, Run{_, U{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault}})
      after_ok(mtick(gain_of(t), full_of(t), e1, e2, r1, r2, U{Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault}), t, m, l, r1, r2, e1, e2, p1, p2, fault, stock_c(m, Nat.add(Nat.add(a1, a2), size(bc)), Nat.add(c1, c2), gc), stock_s(m, Nat.add(Nat.add(s1, s2), size(bs)), Nat.add(c1, c2), gs), Nat.add(Nat.add(m1, m2), size(bo)), c1, c2, one_, hl, use1, use2, ck1, ck2,
        tick_ok(t, m, l, r1, r2, e1, e2, hl, use1, use2, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, order, v1, v2, clock, warm, fault, c1, c2, tt, ec, es, gc, gs, st))

def lined_is(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat, h: Lined(a, b, owed, done, full)) -> H.Line(a, b, owed, done, full):
  match h:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{x}

def cause_is(+owed: Nat, +done: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, h: Cause(owed, done, a, b, c, d)) -> H.Reason(owed, done, a, b, c, d):
  match h:
    case Inl{x}:
      Inl{x}
    case Inr{Inl{x}}:
      Inr{Inl{x}}
    case Inr{Inr{x}}:
      Inr{Inr{x}}

def turn_of(~t: M.Timing, +e: Aim, +g: Far, +x: Run, +go: Go(t, e, g, x)) ->
    H.Turn(~Run, ~mstep, ~(z => worked(t, z)), ~Aim, ~Far, ~(a => b => z => aimed(t, a, b, z)), ~coal_at, ~sand_at, ~owes, ~part, ~coal_most, ~sand_most, e, g, x):
  (+h, +r1) = go
  (+i, +r2) = r1
  (+a, +r3) = r2
  (+b, +r4) = r3
  (+c, d) = r4
  (h, (i, (lined_is(coal_at(e, g, x), coal_at(e, h, mstep(x)), owes(e), Nat.mul(part(e), worked(t, x)), coal_most(e), a),
    (lined_is(sand_at(e, g, x), sand_at(e, h, mstep(x)), owes(e), Nat.mul(part(e), worked(t, x)), sand_most(e), b),
      cause_is(owes(e), Nat.mul(part(e), worked(t, x)), coal_at(e, h, mstep(x)), coal_most(e), sand_at(e, h, mstep(x)), sand_most(e), c)))))

def stage_is(+e: Aim, +g: Far, +x: Run, +go: Go(M.Nominal{}, e, g, x)) ->
    H.Stage(~Run, ~mstep, ~(z => worked(M.Nominal{}, z)), ~(z => msold(mreport(z))), ~Aim, ~Far, ~(a => b => z => aimed(M.Nominal{}, a, b, z)), ~done_at, e, g, x):
  (+h, +r1) = go
  (+i, +r2) = r1
  (a, +r3) = r2
  (b, +r4) = r3
  (c, +d) = r4
  (h, (i, d))

def done_most(+t: M.Timing, e: Aim, g: Far, x: Run, +i: aimed(t, e, g, x)) -> T.Le(done_at(e, g, x), 400n):
  match e g x:
    case Aim{+m, +l, +r1, +r2, +e1, +e2} Far{+c1, +c2, +tt, +ec, +es, +gc, +gs} Run{+env, U{Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}}:
      (same, +i0) = i
      (+one_, +k_0) = i0
      (+hl, +k_1) = k_0
      (+use1, +k_2) = k_1
      (+use2, +st) = k_2
      (+ck1, +s_0) = st
      (+ck2, +s_1) = s_0
      (+sc, +s_2) = s_1
      (+ss, +s_3) = s_2
      (+cold, +s_4) = s_3
      (+ot, +s_5) = s_4
      (+far, +ot_0) = ot
      (+room, +wt) = ot_0
      (+fo, +od) = s_5
      T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.V{3n}}, T.K{400n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{68n, T.V{0n}}, T.Times{68n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.V{3n}}, T.Times{4n, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.K{316n}}}, T.Claim{T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{3n}}, T.K{80n}}], [m1, m2, size(bo), Nat.sub(80n, Nat.add(c1, c2)), tt, c1, c2], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{68n, T.V{0n}}, T.Times{68n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.V{3n}}, T.Times{4n, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.K{316n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Times{2n, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.K{178n}}}, T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{1n}, T.V{0n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Times{2n, T.K{0n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.K{0n}}}}}, T.Claim{T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{3n}}, T.K{80n}}], [m1, m2, size(bo), Nat.sub(80n, Nat.add(c1, c2)), tt, c1, c2], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Times{2n, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.K{178n}}}, [T.Claim{T.Times{39n, T.V{2n}}, T.K{117n}}, T.Claim{T.V{2n}, T.K{3n}}, T.Claim{T.Plus{T.Times{34n, T.Plus{T.V{1n}, T.V{0n}}}, T.Plus{T.Times{2n, T.V{3n}}, T.Times{2n, T.K{0n}}}}, T.Plus{T.K{58n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}], [m1, m2, size(bo), tt, c1, c2], ({T.lin(T.Claim{T.Times{39n, T.V{0n}}, T.K{117n}}, [T.Claim{T.Times{37n, T.V{0n}}, T.K{111n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{37n, T.V{0n}}, T.K{111n}}, [T.Claim{T.Times{35n, T.V{0n}}, T.K{105n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{35n, T.V{0n}}, T.K{105n}}, [T.Claim{T.Times{33n, T.V{0n}}, T.K{99n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{33n, T.V{0n}}, T.K{99n}}, [T.Claim{T.Times{31n, T.V{0n}}, T.K{93n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{31n, T.V{0n}}, T.K{93n}}, [T.Claim{T.Times{29n, T.V{0n}}, T.K{87n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.K{87n}}, [T.Claim{T.Times{27n, T.V{0n}}, T.K{81n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.K{81n}}, [T.Claim{T.Times{25n, T.V{0n}}, T.K{75n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.K{75n}}, [T.Claim{T.Times{23n, T.V{0n}}, T.K{69n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.K{69n}}, [T.Claim{T.Times{21n, T.V{0n}}, T.K{63n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.K{63n}}, [T.Claim{T.Times{19n, T.V{0n}}, T.K{57n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.K{57n}}, [T.Claim{T.Times{17n, T.V{0n}}, T.K{51n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.K{51n}}, [T.Claim{T.Times{15n, T.V{0n}}, T.K{45n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.K{45n}}, [T.Claim{T.Times{13n, T.V{0n}}, T.K{39n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.K{39n}}, [T.Claim{T.Times{11n, T.V{0n}}, T.K{33n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.K{33n}}, [T.Claim{T.Times{9n, T.V{0n}}, T.K{27n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.K{27n}}, [T.Claim{T.Times{7n, T.V{0n}}, T.K{21n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.K{21n}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{15n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{15n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{9n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{9n}}, [T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [size(bo)], (size_most(bo), (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(3n, size(bo)), 9n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(5n, size(bo)), 15n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(7n, size(bo)), 21n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(9n, size(bo)), 27n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(11n, size(bo)), 33n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(13n, size(bo)), 39n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(15n, size(bo)), 45n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(17n, size(bo)), 51n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(19n, size(bo)), 57n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(21n, size(bo)), 63n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(23n, size(bo)), 69n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(25n, size(bo)), 75n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(27n, size(bo)), 81n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(29n, size(bo)), 87n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(31n, size(bo)), 93n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(33n, size(bo)), 99n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(35n, size(bo)), 105n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(37n, size(bo)), 111n)}, (size_most(bo), (size_most(bo), Unit{}))), {==}) : T.Le(Nat.mul(39n, size(bo)), 117n)}, (size_most(bo), (room, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(34n, m1), Nat.mul(34n, m2)), Nat.mul(40n, size(bo))), Nat.mul(2n, tt)), Nat.add(Nat.add(c1, c2), 178n))}, (room, (A.le_of_eq(Nat.add(Nat.add(c1, c2), Nat.sub(80n, Nat.add(c1, c2))), 80n, A.add_sub_of_le(Nat.add(c1, c2), 80n, A.le_trans(Nat.add(c1, c2), 78n, 80n, clocks_top(t, c1, c2, p1, p2, ck1, ck2), {==}))), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(68n, m1), Nat.mul(68n, m2)), Nat.mul(40n, size(bo))), Nat.sub(80n, Nat.add(c1, c2))), Nat.mul(4n, tt)), Nat.add(Nat.add(c1, c2), 316n))}, (A.le_of_eq(Nat.add(Nat.add(c1, c2), Nat.sub(80n, Nat.add(c1, c2))), 80n, A.add_sub_of_le(Nat.add(c1, c2), 80n, A.le_trans(Nat.add(c1, c2), 78n, 80n, clocks_top(t, c1, c2, p1, p2, ck1, ck2), {==}))), Unit{})), {==})

def coal_ok(+e: Aim) -> T.Le(coal_most(e), coal_most(e)):
  A.le_refl(coal_most(e))

def sand_ok(+e: Aim) -> T.Le(sand_most(e), coal_most(e)):
  mul_up(part(e), 459n, 799n, {==})

# The work is never more than most(e) behind what is owed.
def run_behind(~t: M.Timing, +e: Aim, +g: Far, +x: Run, +i: aimed(t, e, g, x)) -> H.Behind(~Run, ~mstep, ~(z => worked(t, z)), owes(e), part(e), coal_most(e), x):
  H.counted_by(~Run, ~mstep, ~(z => worked(t, z)), ~Aim, ~Far, ~(a => b => z => aimed(t, a, b, z)), ~coal_at, ~sand_at, ~owes, ~part, ~coal_most, ~sand_most, ~coal_most,
    ~(+a => +b => +z => +h => turn_of(~t, a, b, z, go_ok(t, a, b, z, h))), ~coal_ok, ~sand_ok, e, g, x, i)

def run_sells(+e: Aim, +g: Far, +x: Run, +i: aimed(M.Nominal{}, e, g, x)) -> H.Sells(~Run, ~mstep, ~(z => worked(M.Nominal{}, z)), ~(z => msold(mreport(z))), 400n, x):
  H.sells_by(~Run, ~mstep, ~(z => worked(M.Nominal{}, z)), ~(z => msold(mreport(z))), ~Aim, ~Far, ~(a => b => z => aimed(M.Nominal{}, a, b, z)), ~done_at, ~(a => 400n),
    ~(+a => +b => +z => +h => stage_is(a, b, z, go_ok(M.Nominal{}, a, b, z, h))), ~(+a => +b => +z => +h => done_most(M.Nominal{}, a, b, z, h)), e, g, x, i)

# The same of the law's machine.
def labour_eq(+t: M.Timing, +x: Run) -> {T.between(t, L.dial(emb(x)), L.dial(B.step(emb(x)))) == worked(t, x) : Nat}:
  %Equal.sym(B.Live, B.step(emb(x)), emb(mstep(x)), step_eq(x)) : {T.between(t, L.dial(emb(x)), L.dial(_)) == worked(t, x) : Nat}
  %Equal.sym(T.Dial, L.dial(emb(mstep(x))), mdial(mstep(x)), dial_eq(mstep(x))) : {T.between(t, L.dial(emb(x)), _) == worked(t, x) : Nat}
  %Equal.sym(T.Dial, L.dial(emb(x)), mdial(x), dial_eq(x)) : {T.between(t, _, mdial(mstep(x))) == worked(t, x) : Nat}
  {==}

def labour_step(+a: Nat, +a1: Nat, +b: Nat, +b1: Nat, e: {a == b : Nat}, f: {a1 == b1 : Nat}) -> {Nat.add(b, b1) == Nat.add(a, a1) : Nat}:
  %e : {Nat.add(_, b1) == Nat.add(a, a1) : Nat}
  %f : {Nat.add(a, _) == Nat.add(a, a1) : Nat}
  {==}

def made_next(~t: M.Timing, +p: Nat, +x: Run, +y: B.Live, +e: {B.step(emb(x)) == y : B.Live}, h: {C.made(~Run, ~mstep, ~(z => worked(t, z)), p, mstep(x)) == C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), p, y) : Nat}) -> {C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), p, B.step(emb(x))) == C.made(~Run, ~mstep, ~(z => worked(t, z)), p, mstep(x)) : Nat}:
  %Equal.sym(B.Live, B.step(emb(x)), y, e) : {C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), p, _) == C.made(~Run, ~mstep, ~(z => worked(t, z)), p, mstep(x)) : Nat}
  Equal.sym(Nat, C.made(~Run, ~mstep, ~(z => worked(t, z)), p, mstep(x)), C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), p, y), h)

def labour_made(~t: M.Timing, u: Nat, +x: Run) ->
    {C.made(~Run, ~mstep, ~(z => worked(t, z)), u, x) == C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), u, emb(x)) : Nat}:
  match u:
    case 0n:
      {==}
    case 1n+(+p):
      labour_step(T.between(t, L.dial(emb(x)), L.dial(B.step(emb(x)))), C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), p, B.step(emb(x))), worked(t, x), C.made(~Run, ~mstep, ~(z => worked(t, z)), p, mstep(x)),
        labour_eq(t, x), made_next(~t, p, x, emb(mstep(x)), step_eq(x), labour_made(~t, p, mstep(x))))

def silicon_made(+u: Nat, +x: Run) ->
    {C.made(~Run, ~mstep, ~(z => msold(mreport(z))), u, x) == C.made(~B.Live, ~B.step, ~B.silicon, u, emb(x)) : Nat}:
  Equal.sym(Nat, C.made(~B.Live, ~B.step, ~B.silicon, u, emb(x)), C.made(~Run, ~mstep, ~(z => msold(mreport(z))), u, x),
    made_eq(~B.silicon, ~(z => msold(mreport(z))), ~(+z => silicon_eq(z)), u, x))

def behind_as(+a: Nat, +b: Nat, +owed: Nat, +per: Nat, +most: Nat, +u: Nat, e: {a == b : Nat}, h: T.Le(Nat.mul(owed, u), Nat.add(Nat.mul(per, a), most))) -> T.Le(Nat.mul(owed, u), Nat.add(Nat.mul(per, b), most)):
  %e : T.Le(Nat.mul(owed, u), Nat.add(Nat.mul(per, _), most))
  h

def sells_as(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +kept: Nat, e: {a == b : Nat}, f: {c == d : Nat}, h: T.Le(a, Nat.add(Nat.mul(40n, c), kept))) -> T.Le(b, Nat.add(Nat.mul(40n, d), kept)):
  %e : T.Le(_, Nat.add(Nat.mul(40n, d), kept))
  %f : T.Le(a, Nat.add(Nat.mul(40n, _), kept))
  h

def live_behind(~t: M.Timing, +owed: Nat, +per: Nat, +most: Nat, +x: Run, h: H.Behind(~Run, ~mstep, ~(z => worked(t, z)), owed, per, most, x)) ->
    H.Behind(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), owed, per, most, emb(x)):
  +u => behind_as(C.made(~Run, ~mstep, ~(z => worked(t, z)), u, x), C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), u, emb(x)), owed, per, most, u, labour_made(~t, u, x), h(u))

def live_sells(+kept: Nat, +x: Run, h: H.Sells(~Run, ~mstep, ~(z => worked(M.Nominal{}, z)), ~(z => msold(mreport(z))), kept, x)) ->
    H.Sells(~B.Live, ~B.step, ~(z => H.labour_in(~M.Nominal{}, z)), ~B.silicon, kept, emb(x)):
  +u => sells_as(C.made(~Run, ~mstep, ~(z => worked(M.Nominal{}, z)), u, x), C.made(~B.Live, ~B.step, ~(z => H.labour_in(~M.Nominal{}, z)), u, emb(x)),
    C.made(~Run, ~mstep, ~(z => msold(mreport(z))), u, x), C.made(~B.Live, ~B.step, ~B.silicon, u, emb(x)), kept, labour_made(~M.Nominal{}, u, x), silicon_made(u, x), h(u))

# ---- The start, and the rates ----

def clock_new(t: M.Timing) -> Clock(t, 39n, 0):
  match t:
    case M.Float{}:
      ({==}, {==})
    case M.Nominal{}:
      ({==}, {==})

def belt_new() -> Belt_f(0n, P0{}, M.one()):
  (Unit{}, (({==}, {==}), Unit{}))

def store_new_c(+m: Nat, +l: Nat, +r: R.Rate) -> Store_c(m, l, r, 0n, 0n, Sk{0n, 0n, False{}}, P0{}, M.one(), 0n, 78n):
  (({==}, {==}), (A.zero_le(Nat.mul(Nat.mul(40n, m), 0n)), (A.zero_le(Nat.mul(200n, m)), (belt_new(), (Unit{},
    Inl{T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Times{200n, T.V{1n}}, T.Times{8n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Times{1n, T.V{2n}}}], [Nat.mul(l, Nat.add(len_f(0n, P0{}), 1n)), m, l], (same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n)), Unit{}), {==})})))))

def store_new_s(+m: Nat, +l: Nat, +r: R.Rate) -> Store_s(m, l, r, 0n, 0n, Sk{0n, 0n, False{}}, P0{}, M.one(), 0n, 78n):
  (({==}, {==}), (A.zero_le(Nat.mul(Nat.mul(20n, m), 0n)), (A.zero_le(Nat.mul(100n, m)), (belt_new(), (Unit{},
    Inl{T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Times{100n, T.V{1n}}, T.Times{8n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Times{1n, T.V{2n}}}], [Nat.mul(l, Nat.add(len_f(0n, P0{}), 1n)), m, l], (same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n)), Unit{}), {==})})))))

def order_new() -> Ord(44n, P0{}, 0n, P0{}, 0n, P0{}, 0n, Nil{}, [0n, 1n, 3n, 6n, 7n, 8n, 9n, 10n]):
  (({==}, {==}), (({==}, {==}), (Inl{({==}, ({==}, {==}))}, (Inl{({==}, ({==}, {==}))}, (Inl{({==}, ({==}, {==}))}, ({==}, ({==}, {==})))))))

def outlet_new() -> Outlet0(0n, 0n, 0n, P0{}, M.one(), 0n, 39n, 39n):
  (far_empty(0n), ({==}, (Inl{{==}}, Inl{{==}})))

def new_far() -> Far:
  Far{39n, 39n, 0n, 0n, 0n, 0n, 0n}

def aim_of(+r: R.Rate, +c: R.Rate, +s: R.Rate, +l: B.Luck) -> Aim:
  Aim{H.per_of(r), H.owed_of(r), R.per_tick(c), R.per_tick(s), turn1(l), turn2(l)}

def drawn_out(+k: Nat, +a: Nat, +j: Nat, +q: Nat) -> {Nat.mul(Nat.mul(k, a), Nat.mul(j, q)) == Nat.mul(k, Nat.mul(j, Nat.mul(a, q))) : Nat}:
  %R.mul_left(a, j, q) : {Nat.mul(Nat.mul(k, a), Nat.mul(j, q)) == Nat.mul(k, _) : Nat}
  R.mul_assoc(k, a, Nat.mul(j, q))

def drawn_deep(+k: Nat, +j: Nat, +p: Nat, +n: Nat) -> {Nat.mul(Nat.mul(k, Nat.mul(j, p)), n) == Nat.mul(k, Nat.mul(j, Nat.mul(n, p))) : Nat}:
  %R.mul_comm(p, n) : {Nat.mul(Nat.mul(k, Nat.mul(j, p)), n) == Nat.mul(k, Nat.mul(j, _)) : Nat}
  %R.mul_assoc(j, p, n) : {Nat.mul(Nat.mul(k, Nat.mul(j, p)), n) == Nat.mul(k, _) : Nat}
  R.mul_assoc(k, Nat.mul(j, p), n)

def coal_use(r: R.Rate, c: R.Rate, +h: R.Le(r, c)) -> T.Le(Nat.mul(H.owed_of(r), R.den(R.per_tick(c))), Nat.mul(Nat.mul(40n, H.per_of(r)), R.num(R.per_tick(c)))):
  match r c:
    case R.Rate{+a, +p} R.Rate{+n, +q}:
      R.le_cast(Nat.mul(2n, Nat.mul(60n, Nat.mul(a, 1n+q))), Nat.mul(Nat.mul(2n, a), Nat.mul(60n, 1n+q)), Nat.mul(40n, Nat.mul(3n, Nat.mul(n, 1n+p))), Nat.mul(Nat.mul(40n, Nat.mul(3n, 1n+p)), n),
        Equal.sym(Nat, Nat.mul(Nat.mul(2n, a), Nat.mul(60n, 1n+q)), Nat.mul(2n, Nat.mul(60n, Nat.mul(a, 1n+q))), drawn_out(2n, a, 60n, 1n+q)),
        Equal.sym(Nat, Nat.mul(Nat.mul(40n, Nat.mul(3n, 1n+p)), n), Nat.mul(40n, Nat.mul(3n, Nat.mul(n, 1n+p))), drawn_deep(40n, 3n, 1n+p, n)),
        T.lin(T.Claim{T.Times{2n, T.Times{60n, T.V{0n}}}, T.Times{40n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.Times{119n, T.V{0n}}, T.Times{119n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{119n, T.V{0n}}, T.Times{119n, T.V{1n}}}, [T.Claim{T.Times{117n, T.V{0n}}, T.Times{117n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{117n, T.V{0n}}, T.Times{117n, T.V{1n}}}, [T.Claim{T.Times{115n, T.V{0n}}, T.Times{115n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{115n, T.V{0n}}, T.Times{115n, T.V{1n}}}, [T.Claim{T.Times{113n, T.V{0n}}, T.Times{113n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{113n, T.V{0n}}, T.Times{113n, T.V{1n}}}, [T.Claim{T.Times{111n, T.V{0n}}, T.Times{111n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{111n, T.V{0n}}, T.Times{111n, T.V{1n}}}, [T.Claim{T.Times{109n, T.V{0n}}, T.Times{109n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{109n, T.V{0n}}, T.Times{109n, T.V{1n}}}, [T.Claim{T.Times{107n, T.V{0n}}, T.Times{107n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{107n, T.V{0n}}, T.Times{107n, T.V{1n}}}, [T.Claim{T.Times{105n, T.V{0n}}, T.Times{105n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{105n, T.V{0n}}, T.Times{105n, T.V{1n}}}, [T.Claim{T.Times{103n, T.V{0n}}, T.Times{103n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{103n, T.V{0n}}, T.Times{103n, T.V{1n}}}, [T.Claim{T.Times{101n, T.V{0n}}, T.Times{101n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{101n, T.V{0n}}, T.Times{101n, T.V{1n}}}, [T.Claim{T.Times{99n, T.V{0n}}, T.Times{99n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{99n, T.V{0n}}, T.Times{99n, T.V{1n}}}, [T.Claim{T.Times{97n, T.V{0n}}, T.Times{97n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{97n, T.V{0n}}, T.Times{97n, T.V{1n}}}, [T.Claim{T.Times{95n, T.V{0n}}, T.Times{95n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{95n, T.V{0n}}, T.Times{95n, T.V{1n}}}, [T.Claim{T.Times{93n, T.V{0n}}, T.Times{93n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{93n, T.V{0n}}, T.Times{93n, T.V{1n}}}, [T.Claim{T.Times{91n, T.V{0n}}, T.Times{91n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{91n, T.V{0n}}, T.Times{91n, T.V{1n}}}, [T.Claim{T.Times{89n, T.V{0n}}, T.Times{89n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{89n, T.V{0n}}, T.Times{89n, T.V{1n}}}, [T.Claim{T.Times{87n, T.V{0n}}, T.Times{87n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{87n, T.V{0n}}, T.Times{87n, T.V{1n}}}, [T.Claim{T.Times{85n, T.V{0n}}, T.Times{85n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{85n, T.V{0n}}, T.Times{85n, T.V{1n}}}, [T.Claim{T.Times{83n, T.V{0n}}, T.Times{83n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{83n, T.V{0n}}, T.Times{83n, T.V{1n}}}, [T.Claim{T.Times{81n, T.V{0n}}, T.Times{81n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{81n, T.V{0n}}, T.Times{81n, T.V{1n}}}, [T.Claim{T.Times{79n, T.V{0n}}, T.Times{79n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{79n, T.V{0n}}, T.Times{79n, T.V{1n}}}, [T.Claim{T.Times{77n, T.V{0n}}, T.Times{77n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{77n, T.V{0n}}, T.Times{77n, T.V{1n}}}, [T.Claim{T.Times{75n, T.V{0n}}, T.Times{75n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{75n, T.V{0n}}, T.Times{75n, T.V{1n}}}, [T.Claim{T.Times{73n, T.V{0n}}, T.Times{73n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{73n, T.V{0n}}, T.Times{73n, T.V{1n}}}, [T.Claim{T.Times{71n, T.V{0n}}, T.Times{71n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{71n, T.V{0n}}, T.Times{71n, T.V{1n}}}, [T.Claim{T.Times{69n, T.V{0n}}, T.Times{69n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{69n, T.V{0n}}, T.Times{69n, T.V{1n}}}, [T.Claim{T.Times{67n, T.V{0n}}, T.Times{67n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{67n, T.V{0n}}, T.Times{67n, T.V{1n}}}, [T.Claim{T.Times{65n, T.V{0n}}, T.Times{65n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{65n, T.V{0n}}, T.Times{65n, T.V{1n}}}, [T.Claim{T.Times{63n, T.V{0n}}, T.Times{63n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{63n, T.V{0n}}, T.Times{63n, T.V{1n}}}, [T.Claim{T.Times{61n, T.V{0n}}, T.Times{61n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{61n, T.V{0n}}, T.Times{61n, T.V{1n}}}, [T.Claim{T.Times{59n, T.V{0n}}, T.Times{59n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{59n, T.V{0n}}, T.Times{59n, T.V{1n}}}, [T.Claim{T.Times{57n, T.V{0n}}, T.Times{57n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{57n, T.V{0n}}, T.Times{57n, T.V{1n}}}, [T.Claim{T.Times{55n, T.V{0n}}, T.Times{55n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{55n, T.V{0n}}, T.Times{55n, T.V{1n}}}, [T.Claim{T.Times{53n, T.V{0n}}, T.Times{53n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{53n, T.V{0n}}, T.Times{53n, T.V{1n}}}, [T.Claim{T.Times{51n, T.V{0n}}, T.Times{51n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{51n, T.V{0n}}, T.Times{51n, T.V{1n}}}, [T.Claim{T.Times{49n, T.V{0n}}, T.Times{49n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{49n, T.V{0n}}, T.Times{49n, T.V{1n}}}, [T.Claim{T.Times{47n, T.V{0n}}, T.Times{47n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{47n, T.V{0n}}, T.Times{47n, T.V{1n}}}, [T.Claim{T.Times{45n, T.V{0n}}, T.Times{45n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{45n, T.V{0n}}, T.Times{45n, T.V{1n}}}, [T.Claim{T.Times{43n, T.V{0n}}, T.Times{43n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{43n, T.V{0n}}, T.Times{43n, T.V{1n}}}, [T.Claim{T.Times{41n, T.V{0n}}, T.Times{41n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{41n, T.V{0n}}, T.Times{41n, T.V{1n}}}, [T.Claim{T.Times{39n, T.V{0n}}, T.Times{39n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{39n, T.V{0n}}, T.Times{39n, T.V{1n}}}, [T.Claim{T.Times{37n, T.V{0n}}, T.Times{37n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{37n, T.V{0n}}, T.Times{37n, T.V{1n}}}, [T.Claim{T.Times{35n, T.V{0n}}, T.Times{35n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{35n, T.V{0n}}, T.Times{35n, T.V{1n}}}, [T.Claim{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, [T.Claim{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, [T.Claim{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, [T.Claim{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, [T.Claim{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, [T.Claim{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, [T.Claim{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, [T.Claim{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, [T.Claim{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(a, 1n+q), Nat.mul(n, 1n+p)], (h, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(3n, Nat.mul(a, 1n+q)), Nat.mul(3n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(5n, Nat.mul(a, 1n+q)), Nat.mul(5n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(7n, Nat.mul(a, 1n+q)), Nat.mul(7n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(9n, Nat.mul(a, 1n+q)), Nat.mul(9n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(11n, Nat.mul(a, 1n+q)), Nat.mul(11n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(13n, Nat.mul(a, 1n+q)), Nat.mul(13n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(15n, Nat.mul(a, 1n+q)), Nat.mul(15n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(17n, Nat.mul(a, 1n+q)), Nat.mul(17n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(19n, Nat.mul(a, 1n+q)), Nat.mul(19n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(21n, Nat.mul(a, 1n+q)), Nat.mul(21n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(23n, Nat.mul(a, 1n+q)), Nat.mul(23n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(25n, Nat.mul(a, 1n+q)), Nat.mul(25n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(27n, Nat.mul(a, 1n+q)), Nat.mul(27n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(29n, Nat.mul(a, 1n+q)), Nat.mul(29n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(31n, Nat.mul(a, 1n+q)), Nat.mul(31n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(33n, Nat.mul(a, 1n+q)), Nat.mul(33n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(35n, Nat.mul(a, 1n+q)), Nat.mul(35n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(37n, Nat.mul(a, 1n+q)), Nat.mul(37n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(39n, Nat.mul(a, 1n+q)), Nat.mul(39n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(41n, Nat.mul(a, 1n+q)), Nat.mul(41n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(43n, Nat.mul(a, 1n+q)), Nat.mul(43n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(45n, Nat.mul(a, 1n+q)), Nat.mul(45n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(47n, Nat.mul(a, 1n+q)), Nat.mul(47n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(49n, Nat.mul(a, 1n+q)), Nat.mul(49n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(51n, Nat.mul(a, 1n+q)), Nat.mul(51n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(53n, Nat.mul(a, 1n+q)), Nat.mul(53n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(55n, Nat.mul(a, 1n+q)), Nat.mul(55n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(57n, Nat.mul(a, 1n+q)), Nat.mul(57n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(59n, Nat.mul(a, 1n+q)), Nat.mul(59n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(61n, Nat.mul(a, 1n+q)), Nat.mul(61n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(63n, Nat.mul(a, 1n+q)), Nat.mul(63n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(65n, Nat.mul(a, 1n+q)), Nat.mul(65n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(67n, Nat.mul(a, 1n+q)), Nat.mul(67n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(69n, Nat.mul(a, 1n+q)), Nat.mul(69n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(71n, Nat.mul(a, 1n+q)), Nat.mul(71n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(73n, Nat.mul(a, 1n+q)), Nat.mul(73n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(75n, Nat.mul(a, 1n+q)), Nat.mul(75n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(77n, Nat.mul(a, 1n+q)), Nat.mul(77n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(79n, Nat.mul(a, 1n+q)), Nat.mul(79n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(81n, Nat.mul(a, 1n+q)), Nat.mul(81n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(83n, Nat.mul(a, 1n+q)), Nat.mul(83n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(85n, Nat.mul(a, 1n+q)), Nat.mul(85n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(87n, Nat.mul(a, 1n+q)), Nat.mul(87n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(89n, Nat.mul(a, 1n+q)), Nat.mul(89n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(91n, Nat.mul(a, 1n+q)), Nat.mul(91n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(93n, Nat.mul(a, 1n+q)), Nat.mul(93n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(95n, Nat.mul(a, 1n+q)), Nat.mul(95n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(97n, Nat.mul(a, 1n+q)), Nat.mul(97n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(99n, Nat.mul(a, 1n+q)), Nat.mul(99n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(101n, Nat.mul(a, 1n+q)), Nat.mul(101n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(103n, Nat.mul(a, 1n+q)), Nat.mul(103n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(105n, Nat.mul(a, 1n+q)), Nat.mul(105n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(107n, Nat.mul(a, 1n+q)), Nat.mul(107n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(109n, Nat.mul(a, 1n+q)), Nat.mul(109n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(111n, Nat.mul(a, 1n+q)), Nat.mul(111n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(113n, Nat.mul(a, 1n+q)), Nat.mul(113n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(115n, Nat.mul(a, 1n+q)), Nat.mul(115n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(117n, Nat.mul(a, 1n+q)), Nat.mul(117n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(119n, Nat.mul(a, 1n+q)), Nat.mul(119n, Nat.mul(n, 1n+p)))}, (h, Unit{})), {==}))

def sand_use(r: R.Rate, s: R.Rate, +h: R.Le(R.scale(2n, r), s)) -> T.Le(Nat.mul(H.owed_of(r), R.den(R.per_tick(s))), Nat.mul(Nat.mul(20n, H.per_of(r)), R.num(R.per_tick(s)))):
  match r s:
    case R.Rate{+a, +p} R.Rate{+n, +q}:
      R.le_cast(Nat.mul(60n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(Nat.mul(2n, a), Nat.mul(60n, 1n+q)), Nat.mul(20n, Nat.mul(3n, Nat.mul(n, 1n+p))), Nat.mul(Nat.mul(20n, Nat.mul(3n, 1n+p)), n),
        R.mul_left(60n, Nat.mul(2n, a), 1n+q),
        Equal.sym(Nat, Nat.mul(Nat.mul(20n, Nat.mul(3n, 1n+p)), n), Nat.mul(20n, Nat.mul(3n, Nat.mul(n, 1n+p))), drawn_deep(20n, 3n, 1n+p, n)),
        T.lin(T.Claim{T.Times{60n, T.V{0n}}, T.Times{20n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.Times{59n, T.V{0n}}, T.Times{59n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{59n, T.V{0n}}, T.Times{59n, T.V{1n}}}, [T.Claim{T.Times{57n, T.V{0n}}, T.Times{57n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{57n, T.V{0n}}, T.Times{57n, T.V{1n}}}, [T.Claim{T.Times{55n, T.V{0n}}, T.Times{55n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{55n, T.V{0n}}, T.Times{55n, T.V{1n}}}, [T.Claim{T.Times{53n, T.V{0n}}, T.Times{53n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{53n, T.V{0n}}, T.Times{53n, T.V{1n}}}, [T.Claim{T.Times{51n, T.V{0n}}, T.Times{51n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{51n, T.V{0n}}, T.Times{51n, T.V{1n}}}, [T.Claim{T.Times{49n, T.V{0n}}, T.Times{49n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{49n, T.V{0n}}, T.Times{49n, T.V{1n}}}, [T.Claim{T.Times{47n, T.V{0n}}, T.Times{47n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{47n, T.V{0n}}, T.Times{47n, T.V{1n}}}, [T.Claim{T.Times{45n, T.V{0n}}, T.Times{45n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{45n, T.V{0n}}, T.Times{45n, T.V{1n}}}, [T.Claim{T.Times{43n, T.V{0n}}, T.Times{43n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{43n, T.V{0n}}, T.Times{43n, T.V{1n}}}, [T.Claim{T.Times{41n, T.V{0n}}, T.Times{41n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{41n, T.V{0n}}, T.Times{41n, T.V{1n}}}, [T.Claim{T.Times{39n, T.V{0n}}, T.Times{39n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{39n, T.V{0n}}, T.Times{39n, T.V{1n}}}, [T.Claim{T.Times{37n, T.V{0n}}, T.Times{37n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{37n, T.V{0n}}, T.Times{37n, T.V{1n}}}, [T.Claim{T.Times{35n, T.V{0n}}, T.Times{35n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{35n, T.V{0n}}, T.Times{35n, T.V{1n}}}, [T.Claim{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{33n, T.V{0n}}, T.Times{33n, T.V{1n}}}, [T.Claim{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{31n, T.V{0n}}, T.Times{31n, T.V{1n}}}, [T.Claim{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, [T.Claim{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, [T.Claim{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, [T.Claim{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, [T.Claim{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, [T.Claim{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, [T.Claim{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p)], (h, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(3n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(3n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(5n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(5n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(7n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(7n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(9n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(9n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(11n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(11n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(13n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(13n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(15n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(15n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(17n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(17n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(19n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(19n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(21n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(21n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(23n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(23n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(25n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(25n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(27n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(27n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(29n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(29n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(31n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(31n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(33n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(33n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(35n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(35n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(37n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(37n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(39n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(39n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(41n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(41n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(43n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(43n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(45n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(45n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(47n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(47n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(49n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(49n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(51n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(51n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(53n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(53n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(55n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(55n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(57n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(57n, Nat.mul(n, 1n+p)))}, (h, (h, Unit{}))), {==}) : T.Le(Nat.mul(59n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(59n, Nat.mul(n, 1n+p)))}, (h, Unit{})), {==}))

# r is at most 3 a second: a smelter crafts once in 40 ticks.
def two_full(r: R.Rate, +h: R.Le(r, R.Rate{3n, 0n})) -> T.Le(H.owed_of(r), Nat.mul(2n, H.per_of(r))):
  match r:
    case R.Rate{+a, +p}:
      T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.V{2n}}}, T.Claim{T.V{2n}, T.Times{3n, T.V{1n}}}], [a, 1n+p, Nat.mul(a, 1n)], ({T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{3n, T.V{1n}}}], [a, 1n+p, Nat.mul(a, 1n)], (A.le_of_eq(a, Nat.mul(a, 1n), Equal.sym(Nat, Nat.mul(a, 1n), a, A.mul_one(a))), (A.le_of_eq(a, Nat.mul(a, 1n), Equal.sym(Nat, Nat.mul(a, 1n), a, A.mul_one(a))), (h, Unit{}))), {==}) : T.Le(Nat.mul(2n, a), Nat.add(Nat.mul(3n, 1n+p), Nat.mul(a, 1n)))}, (h, Unit{})), {==})

def per_some(r: R.Rate) -> T.Le(1n, H.per_of(r)):
  match r:
    case R.Rate{a, +p}:
      A.zero_le(Nat.add(p, Nat.mul(2n, 1n+p)))

def aimed_new(+t: M.Timing, +l: B.Luck, +r: R.Rate, +c: R.Rate, +s: R.Rate, +top: R.Le(r, R.Rate{3n, 0n}), +hc: R.Le(r, c), +hs: R.Le(R.scale(2n, r), s)) -> aimed(t, aim_of(r, c, s, l), new_far(), run0(t, l, c, s)):
  ({==}, (per_some(r), (two_full(r, top), (coal_use(r, c, hc), (sand_use(r, s, hs),
    (clock_new(t), (clock_new(t), (store_new_c(H.per_of(r), H.owed_of(r), R.per_tick(c)), (store_new_s(H.per_of(r), H.owed_of(r), R.per_tick(s)),
      (Inr{{==}}, (outlet_new(), ({==}, order_new()))))))))))))

def start_at(+c: R.Rate, +s: R.Rate, +t: M.Timing, +l: B.Luck) -> B.Live:
  L.start(L.Filed{}, B.Job{two_fed(c, s), t, l})

# At any r up to 3 silicon a second, and any supply that holds what r uses, the
# print keeps up for ever, for every luck and under both timings.
law two_keep_up:
  for +r: R.Rate
  for +top: R.Le(r, R.Rate{3n, 0n})
  for +c: R.Rate
  for +s: R.Rate
  for +coal: R.Le(r, c)
  for +sand: R.Le(R.scale(2n, r), s)
  for +l: B.Luck
  H.Steady(start_at(c, s, M.Nominal{}, l), start_at(c, s, M.Float{}, l), r)

def two_keep_up(r, top, c, s, coal, sand, l):
  +e = {aim_of(r, c, s, l) : Aim}
  +n = {aimed_new(M.Nominal{}, l, r, c, s, top, coal, sand) : aimed(M.Nominal{}, aim_of(r, c, s, l), new_far(), run0(M.Nominal{}, l, c, s))}
  %Equal.sym(B.Live, start_at(c, s, M.Nominal{}, l), emb(run0(M.Nominal{}, l, c, s)), init_eq(M.Nominal{}, l, c, s)) : H.Steady(_, start_at(c, s, M.Float{}, l), r)
  %Equal.sym(B.Live, start_at(c, s, M.Float{}, l), emb(run0(M.Float{}, l, c, s)), init_eq(M.Float{}, l, c, s)) : H.Steady(emb(run0(M.Nominal{}, l, c, s)), _, r)
  ((coal_most(e), live_behind(~M.Nominal{}, owes(e), part(e), coal_most(e), run0(M.Nominal{}, l, c, s), run_behind(~M.Nominal{}, e, new_far(), run0(M.Nominal{}, l, c, s), n))),
    ((400n, live_sells(400n, run0(M.Nominal{}, l, c, s), run_sells(e, new_far(), run0(M.Nominal{}, l, c, s), n))),
      (coal_most(e), live_behind(~M.Float{}, owes(e), part(e), coal_most(e), run0(M.Float{}, l, c, s), run_behind(~M.Float{}, e, new_far(), run0(M.Float{}, l, c, s), aimed_new(M.Float{}, l, r, c, s, top, coal, sand))))))
