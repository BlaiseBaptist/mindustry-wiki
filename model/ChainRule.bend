import Base
import ../Inventory.bend as I
import ./Machine.bend as M
import ./Repeat.bend as Rep
import ./Arith.bend as A
import ./Calm.bend as C
import ./LinkHerd.bend as Herd
import ./LinkChains.bend as Chains
import ./LinkSize.bend as Size

# When a blueprint for a whole chain is best.
#
# The request names the raw items with the rate each may bring, and the final item
# with its rate. The blueprint is free in everything between: which crafters make
# the middle items, how many, and how they are joined. So the rule never looks at a
# middle item. It asks, as Rule.works does for silicon:
#   legal   the game can place it and power it from a node of its own, its inlets
#           take raw items of the request only, one inlet an item a copy, no more
#           in all than the request allows, and its outlet gives the final item
#   keeps   one constant bounds how far n copies fall behind, for every arrival
#           pattern that is on time (AnySupply.Fair), at every moment
# and then the lowest score, the fewest copies, the lowest cost, in this order.
#
# D is the type of designs, W what may arrive in a run. A model of the game gives
# legal, fed (the arrivals are on time), made and ticks. Rule.works is the case of
# Blocks with coal and sand; Blocks has no crafter but the smelter yet, so no
# print with a pulverizer can be put into it.

type Request is Data:
  Request{raws: +List<Nat>, num: Nat, den: Nat}

def num_of(q: Request) -> Nat:
  match q:
    case Request{raws, num, den}:
      num

def den_of(q: Request) -> Nat:
  match q:
    case Request{raws, num, den}:
      den

def keeps(~D: Data, ~W: Data, ~fed: Request -> D -> Nat -> W -> Data, ~made: D -> W -> Nat, ~ticks: W -> Nat, +q: Request, +d: D, +n: Nat) -> Type:
  &c:Nat -> @+w:W -> fed(q, d, n, w) ->
    I.covers(Nat.mul(num_of(q), ticks(w)), Nat.add(Nat.mul(den_of(q), Nat.mul(n, made(d, w))), c))

def works(~D: Data, ~W: Data, ~legal: Request -> D -> Nat -> Data, ~fed: Request -> D -> Nat -> W -> Data, ~made: D -> W -> Nat, ~ticks: W -> Nat,
  +q: Request, +d: D, +n: Nat) -> Type:
  legal(q, d, n) & keeps(~D, ~W, ~fed, ~made, ~ticks, q, d, n)

# ---- The score ----

def power(+b: Nat, k: Nat) -> Nat:
  match k:
    case 0n:
      1n
    case 1n+j:
      Nat.mul(b, power(b, j))

# area * n * 1.2^(n - 1) against area2 * m * 1.2^(m - 1), both times 5^(n - 1 + m - 1).
def part(+area: Nat, +n: Nat, +m: Nat) -> Nat:
  Nat.mul(Nat.mul(area, n), Nat.mul(power(6n, A.pred(n)), power(5n, A.pred(m))))

# (area, n, cost) is no worse than (area2, m, cost2).
def NoWorse(+area: Nat, +n: Nat, +cost: Nat, +area2: Nat, +m: Nat, +cost2: Nat) -> Type:
  I.covers(1n+part(area, n, m), part(area2, m, n)) |
    ({part(area, n, m) == part(area2, m, n) : Nat} & (I.covers(1n+n, m) | ({n == m : Nat} & I.covers(cost, cost2))))

def best(~D: Data, ~Works: D -> Nat -> Type, ~area: D -> Nat, ~cost: D -> Nat, +d: D, +n: Nat) -> Type:
  Works(d, n) & (@+e:D -> @+m:Nat -> Works(e, 1n+m) -> NoWorse(area(d), n, cost(d), area(e), 1n+m, cost(e)))

# ---- More copies don't help a small chain ----

def power_up(k: Nat) -> I.covers(power(5n, k), power(6n, k)):
  match k:
    case 0n:
      Unit{}
    case 1n++j:
      Rep.le_trans(Nat.mul(5n, power(5n, j)), Nat.mul(5n, power(6n, j)), Nat.mul(6n, power(6n, j)), C.scale(5n, power(5n, j), power(6n, j), power_up(j)),
        I.prepend(Nat.mul(5n, power(6n, j)), power(6n, j), Nat.mul(5n, power(6n, j)), Rep.le_refl(Nat.mul(5n, power(6n, j)))))

def both_up(+a: Nat, +b: Nat, +c: Nat, +d: Nat, x: I.covers(a, b), y: I.covers(c, d)) -> I.covers(Nat.mul(a, c), Nat.mul(b, d)):
  Rep.le_trans(Nat.mul(a, c), Nat.mul(b, c), Nat.mul(b, d), C.mul_grow(a, b, c, x), C.scale(b, c, d, y))

# One box of a tiles against 1 + k copies of a box of b tiles: if one box has at
# least a tiles, and two of the smallest have too, no number of copies scores lower.
def one_box(+a: Nat, +least: Nat, +b: Nat, k: Nat, two: I.covers(a, Nat.mul(least, 2n)), each: I.covers(least, b), single: {k == 0n : Nat} -> I.covers(a, b)) ->
    I.covers(Nat.mul(a, power(5n, k)), Nat.mul(Nat.mul(b, 1n+k), power(6n, k))):
  match k:
    case 0n:
      both_up(a, Nat.mul(b, 1n), 1n, 1n, (%Equal.sym(Nat, Nat.mul(b, 1n), b, A.mul_one(b)) : I.covers(a, _); single({==})), Rep.le_refl(1n))
    case 1n++j:
      both_up(a, Nat.mul(b, 2n+j), power(5n, 1n+j), power(6n, 1n+j),
        Rep.le_trans(a, Nat.mul(least, 2n), Nat.mul(b, 2n+j), two, both_up(least, b, 2n, 2n+j, each, I.base(2n, j))), power_up(1n+j))

# A copy of any of the three chains has a crafter, a pulverizer, a node and ports
# for two raw items and the product: at least 8 tiles (LinkSize.eight). So one box
# of 9 tiles for silicon, or for metaglass above 1.5, has the lowest score, and one
# of 8 for metaglass up to 1.5. With 4 ports the same holds for pyratite.
def nine_best(+w: Nat, +h: Nat, +rs: +List<+List<Size.Tile>>, +k: Nat, +box: Size.Rows(2n+h, 0n, 2n+w, 2n+h, rs), has: Size.Holds(4n, 1n, 3n, rs),
  full: {k == 0n : Nat} -> Size.Holds(4n, 2n, 3n, rs)) -> I.covers(Nat.mul(9n, power(5n, k)), Nat.mul(Nat.mul(Nat.mul(2n+h, 2n+w), 1n+k), power(6n, k))):
  one_box(9n, 8n, Nat.mul(2n+h, 2n+w), k, Unit{}, Size.eight(w, h, rs, box, has), e => Size.nine(w, h, rs, box, full(e)))

def eight_best(+w: Nat, +h: Nat, +rs: +List<+List<Size.Tile>>, +k: Nat, +box: Size.Rows(2n+h, 0n, 2n+w, 2n+h, rs), +has: Size.Holds(4n, 1n, 3n, rs)) ->
    I.covers(Nat.mul(8n, power(5n, k)), Nat.mul(Nat.mul(Nat.mul(2n+h, 2n+w), 1n+k), power(6n, k))):
  one_box(8n, 8n, Nat.mul(2n+h, 2n+w), k, Unit{}, Size.eight(w, h, rs, box, has), e => Size.eight(w, h, rs, box, has))

# ---- The rule can be met ----
#
# For crafters that touch (LinkHerd), the chain of 2 pulverizers and a smelter
# keeps every request up to one silicon every 40 ticks.

def on_time(q: Request, d: Unit, n: Nat, +w: +List<Herd.Day>) -> Data:
  match q:
    case Request{raws, +num, +den}:
      Herd.Runs(Chains.silicon_mill(num, den), 10n, w, Chains.silicon_net(num, den))

def silicon_rule(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(40n, num), den), +w: +List<Herd.Day>, r: on_time(Request{[Nat.mul(2n, num), num], num, den}, Unit{}, 1n, w)) ->
    I.covers(Nat.mul(num, Herd.days(w)), Nat.add(Nat.mul(den, Nat.mul(1n, Herd.made(Chains.silicon_mill(num, den), 10n, w, Chains.silicon_net(num, den)))), Herd.most(Chains.silicon_mill(num, den)))):
  +got = Herd.made(Chains.silicon_mill(num, den), 10n, w, Chains.silicon_net(num, den))
  %Equal.sym(Nat, Nat.mul(1n, got), got, A.one_mul(got)) : I.covers(Nat.mul(num, Herd.days(w)), Nat.add(Nat.mul(den, _), Herd.most(Chains.silicon_mill(num, den))))
  %A.add_zero(Nat.mul(num, Herd.days(w))) : I.covers(_, Nat.add(Nat.mul(den, got), Herd.most(Chains.silicon_mill(num, den))))
  Chains.silicon_keeps(num, den, fast, w, r)
