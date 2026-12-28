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
