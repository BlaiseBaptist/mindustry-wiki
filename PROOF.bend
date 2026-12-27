import Base
import ./Inventory.bend as I
import ./LAWS.bend as Laws
import ./Objective.bend as Objective
import ./Generate.bend as G
import ./Optimize.bend as Opt
import ./Search.bend as Search

import ./model/Arith.bend as A

def Laws.generate(R, P, query, r, placed, serves, w, h, items, same, area, count, cost, seed, caps):
  Opt.certify(R, r, placed, serves, w, h, items,
    (%same : Search.minimum(_)
     G.minimize(~R, ~P, ~query, r, area, count, cost, seed, caps)))

def Laws.score_spec(a, n, m):
  Objective.weight_spec(a, n, m)

def Laws.order_refl(a, n, c):
  Objective.refl(a, n, c)

def Laws.order_trans(a1, n1, c1, a2, n2, c2, a3, n3, c3, x, y):
  Objective.trans(a1, n1, c1, a2, n2, c2, a3, n3, c3, x, y)

def Laws.order_total(a, n, c, b, m, d):
  Objective.total(a, n, c, b, m, d)

def Laws.extra_copy(a, n, c, d):
  Objective.extra_copy(a, n, c, d)

def Laws.two_of_40_beat_one_of_100(c, d):
  Objective.two_small_beat_one(c, d)

def Laws.one_of_100_beats_two_of_50(c, d):
  Objective.one_beats_two_large(c, d)

# Mandatory inventory for the direct silicon request (Mindustry v160.8):
# 2x2 smelter, one power node, two inlets and one outlet.
def min_area() -> Nat:
  Nat.add(Nat.mul(2n, 2n), Nat.add(1n, 3n))

def min_items() -> Nat:
  Nat.add(Nat.add(30n, 25n), Nat.add(Nat.add(2n, 6n), 3n))

# Relax away routing and wasted space. One copy of min_area() tiles and
# min_items() items is no worse than m copies of b tiles each, whenever the
# whole deployment holds at least that much space and those items.
law silicon_bound:
  for +b: Nat
  for +m: Nat
  for -d: Nat
  for pm: {Nat.is_lt(0n, m) == True{} : Bool}
  for space: &x:Nat -> {Nat.add(min_area(), x) == Nat.mul(m, b) : Nat}
  for price: &y:Nat -> {Nat.add(min_items(), y) == d : Nat}
  Objective.no_worse(min_area(), 1n, min_items(), b, m, d)

# One copy: compare tiles, then items.
def one_copy(+x: Nat, -d: Nat, price: &y:Nat -> {Nat.add(min_items(), y) == d : Nat}) ->
    Objective.no_worse(min_area(), 1n, min_items(), Nat.add(min_area(), x), 1n, d):
  match x:
    case 0n:
      (+y, ey) = price
      Inr{({==}, Inr{({==}, (%ey : {Nat.is_le(min_items(), _) == True{} : Bool}; A.le_add_r(min_items(), y)))})}
    case 1n+p:
      Inl{{==}}

# 5^(1+k) < 6^(1+k)
def pow_lt(+k: Nat) -> {Nat.is_lt(Nat.pow(5n, 1n+k), Nat.pow(6n, 1n+k)) == True{} : Bool}:
  A.le_lt_trans(Nat.mul(5n, Nat.pow(5n, k)), Nat.mul(5n, Nat.pow(6n, k)), Nat.mul(6n, Nat.pow(6n, k)),
    A.mul_le_mul_l(5n, Nat.pow(5n, k), Nat.pow(6n, k), Objective.pow_le(k)),
    Objective.lt_add_pos(Nat.pow(6n, k), Nat.mul(5n, Nat.pow(6n, k)), Objective.pow_pos(5n, k)))

# (m * b) * q = (b * (m * q)) * 1
def regroup(+m: Nat, +b: Nat, +q: Nat) ->
    {Nat.mul(Nat.mul(m, b), q) == Nat.mul(Nat.mul(b, Nat.mul(m, q)), 1n) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(m, b), q), Nat.mul(Nat.mul(b, m), q), Nat.mul(Nat.mul(b, Nat.mul(m, q)), 1n),
    Equal.cong(Nat, Nat, z => Nat.mul(z, q), Nat.mul(m, b), Nat.mul(b, m), A.mul_comm(m, b)),
    Equal.trans(Nat, Nat.mul(Nat.mul(b, m), q), Nat.mul(b, Nat.mul(m, q)), Nat.mul(Nat.mul(b, Nat.mul(m, q)), 1n),
      A.mul_assoc(b, m, q),
      Equal.sym(Nat, Nat.mul(Nat.mul(b, Nat.mul(m, q)), 1n), Nat.mul(b, Nat.mul(m, q)),
        A.mul_one(Nat.mul(b, Nat.mul(m, q))))))

# Two or more copies of at least min_area() tiles in all score strictly more.
def more_copies(+b: Nat, +k: Nat, -d: Nat,
    space: &x:Nat -> {Nat.add(min_area(), x) == Nat.mul(2n+k, b) : Nat}) ->
    Objective.no_worse(min_area(), 1n, min_items(), b, 2n+k, d):
  (+x, ex) = space
  Inl{(%regroup(2n+k, b, Nat.pow(6n, 1n+k)) :
        {Nat.is_lt(Nat.mul(min_area(), Nat.pow(5n, 1n+k)), _) == True{} : Bool}
      A.lt_le_trans(Nat.mul(min_area(), Nat.pow(5n, 1n+k)), Nat.mul(min_area(), Nat.pow(6n, 1n+k)),
        Nat.mul(Nat.mul(2n+k, b), Nat.pow(6n, 1n+k)),
        A.mul_lt_mul_l(7n, Nat.pow(5n, 1n+k), Nat.pow(6n, 1n+k), pow_lt(k)),
        A.mul_le_mul_r(min_area(), Nat.mul(2n+k, b), Nat.pow(6n, 1n+k),
          A.le_of_diff(min_area(), Nat.mul(2n+k, b), x, ex))))}

def some_copies(+b: Nat, +k: Nat, -d: Nat,
    space: &x:Nat -> {Nat.add(min_area(), x) == Nat.mul(1n+k, b) : Nat},
    price: &y:Nat -> {Nat.add(min_items(), y) == d : Nat}) ->
    Objective.no_worse(min_area(), 1n, min_items(), b, 1n+k, d):
  match k:
    case 0n:
      (+x, ex) = space
      %Equal.trans(Nat, Nat.add(min_area(), x), Nat.add(b, 0n), b, ex, A.add_zero(b)) :
        Objective.no_worse(min_area(), 1n, min_items(), _, 1n, d)
      one_copy(x, d, price)
    case 1n+j:
      more_copies(b, j, d, space)

def silicon_bound(b, m, d, pm, space, price):
  match m:
    case 0n:
      Empty.absurd(Objective.no_worse(min_area(), 1n, min_items(), b, 0n, d), A.false_true(pm))
    case 1n+k:
      some_copies(b, k, d, space, price)

def inventory_bound(a: Nat, c: Nat) -> Type:
  (&x:Nat -> {Nat.add(min_area(), x) == a : Nat}) &
  (&y:Nat -> {Nat.add(min_items(), y) == c : Nat})

# A census over the whole deployment, not one handpicked copy. Only the
# smelter makes silicon in this block set. The interface requires a grid
# connection and three distinct belt ports. Ignore routing and allow any
# number of leftover tiles and premium conveyor construction items.
def accounts(a: Nat, c: Nat) -> Type:
  &s:Nat -> &n:Nat -> &b:Nat -> &space:Nat -> &premium:Nat ->
    I.covers(1n, s) & I.covers(1n, n) & I.covers(3n, b) &
    {I.total(s, n, b, space, 4n, 1n) == a : Nat} &
    {I.total(s, n, b, premium, 55n, 8n) == c : Nat}

def derive(-a: Nat, -c: Nat, census: accounts(a, c)) -> inventory_bound(a, c):
  (+s, +n, +b, +space, +premium, +works, +grid, +ports, area, cost) = census
  %area : inventory_bound(_, c)
  %cost : inventory_bound(I.total(s, n, b, space, 4n, 1n), _)
  (I.slack(min_area(), I.total(s, n, b, space, 4n, 1n),
    I.resources(s, n, b, space, 4n, 1n, works, grid, ports)),
   I.slack(min_items(), I.total(s, n, b, premium, 55n, 8n),
    I.resources(s, n, b, premium, 55n, 8n, works, grid, ports)))

def compare(+b: Nat, +m: Nat, -d: Nat, pm: {Nat.is_lt(0n, m) == True{} : Bool},
  evidence: inventory_bound(Nat.mul(m, b), d)) ->
    Objective.no_worse(min_area(), 1n, min_items(), b, m, d):
  (space, price) = evidence
  silicon_bound(b, m, d, pm, space, price)

# The rival's area per copy, as the oracle reads it.
def rival_area(+b: Nat, +m: Nat, -tiles: Nat, -d: Nat, eb: {b == tiles : Nat},
  pm: {Nat.is_lt(0n, m) == True{} : Bool}) ->
    inventory_bound(Nat.mul(m, tiles), d) -> Objective.no_worse(min_area(), 1n, min_items(), tiles, m, d):
  %eb : inventory_bound(Nat.mul(m, _), d) -> Objective.no_worse(min_area(), 1n, min_items(), _, m, d)
  evidence => compare(b, m, d, pm, evidence)

def compare_made(
  -area: Nat, -cost: Nat, -b: Nat, -m: Nat, -d: Nat,
  size_ok: {min_area() == area : Nat},
  cost_ok: {min_items() == cost : Nat},
  result: Objective.no_worse(min_area(), 1n, min_items(), b, m, d)
) -> Objective.no_worse(area, 1n, Nat.mul(1n, cost), b, m, d):
  %size_ok : Objective.no_worse(_, 1n, Nat.mul(1n, cost), b, m, d)
  %cost_ok : Objective.no_worse(min_area(), 1n, Nat.mul(1n, _), b, m, d)
  result

# The game is an external oracle. Quantify over ALL readings for every
# other encoding. A deployment must pass its trial and account for all
# occupied tiles and construction items, including identical copies. The
# reading also states the footprint of one copy as a number: the placement
# score depends on it, not only on the totals.
def eligible(
  -width: +List<U32> -> Nat, -height: +List<U32> -> Nat, -items: +List<U32> -> Nat,
  -trial: +List<U32> -> Nat -> Bool, -other: +List<U32>, -count: Nat
) -> Type:
  {trial(other, count) == True{} : Bool} &
  accounts(Nat.mul(count, Nat.mul(width(other), height(other))), Nat.mul(count, items(other))) &
  (&tiles:Nat -> {tiles == Nat.mul(width(other), height(other)) : Nat})

def rival(
  -width: +List<U32> -> Nat, -height: +List<U32> -> Nat, -items: +List<U32> -> Nat,
  -trial: +List<U32> -> Nat -> Bool, -other: +List<U32>, +count: Nat,
  pm: {Nat.is_lt(0n, count) == True{} : Bool},
  works: eligible(width, height, items, trial, other, count)
) -> Objective.no_worse(min_area(), 1n, min_items(), Nat.mul(width(other), height(other)), count,
    Nat.mul(count, items(other))):
  (ok, census, footprint) = works
  (+tiles, eb) = footprint
  rival_area(tiles, count, Nat.mul(width(other), height(other)), Nat.mul(count, items(other)), eb, pm,
    derive(Nat.mul(count, Nat.mul(width(other), height(other))), Nat.mul(count, items(other)), census))

def silicon_minimal(
  -width: +List<U32> -> Nat, -height: +List<U32> -> Nat, -items: +List<U32> -> Nat,
  -placed: +List<U32> -> Bool, -trial: +List<U32> -> Nat -> Bool, -made: +List<U32>,
  legal: {placed(made) == True{} : Bool},
  runs: {trial(made, 1n) == True{} : Bool},
  census: accounts(Nat.mul(1n, Nat.mul(width(made), height(made))), Nat.mul(1n, items(made))),
  +size_ok: {min_area() == Nat.mul(width(made), height(made)) : Nat},
  cost_ok: {min_items() == items(made) : Nat}
) -> Objective.is_minimal(Unit, Unit{}, x => {placed(x) == True{} : Bool},
    req => x => n => eligible(width, height, items, trial, x, n),
    width, height, items, made, 1n):
  ({==}, legal, (runs, census, (min_area(), size_ok)),
    (%size_ok : {Nat.is_lt(0n, _) == True{} : Bool}; {==}),
    other => +count => positive => ok => works =>
      compare_made(Nat.mul(width(made), height(made)), items(made),
        Nat.mul(width(other), height(other)), count, Nat.mul(count, items(other)),
        size_ok, cost_ok, rival(width, height, items, trial, other, count, positive, works)))

# The only inputs from the simulator are placement, the trial result and
# the candidate's measured area and cost. No assumption about rivals.
def bind_measurements(
  -width: +List<U32> -> Nat, -height: +List<U32> -> Nat, -items: +List<U32> -> Nat,
  -placed: +List<U32> -> Bool, -trial: +List<U32> -> Nat -> Bool, -made: +List<U32>,
  -area: Nat, -cost: Nat,
  legal: {placed(made) == True{} : Bool},
  runs: {trial(made, 1n) == True{} : Bool},
  +measured_area: {area == Nat.mul(width(made), height(made)) : Nat},
  +measured_cost: {cost == items(made) : Nat},
  size_ok: {min_area() == area : Nat},
  cost_ok: {min_items() == cost : Nat},
  census: accounts(Nat.mul(1n, area), Nat.mul(1n, cost))
) -> Objective.is_minimal(Unit, Unit{}, x => {placed(x) == True{} : Bool},
    req => x => n => eligible(width, height, items, trial, x, n),
    width, height, items, made, 1n):
  silicon_minimal(width, height, items, placed, trial, made, legal, runs,
    (%measured_area : accounts(Nat.mul(1n, _), Nat.mul(1n, items(made)));
     %measured_cost : accounts(Nat.mul(1n, area), Nat.mul(1n, _)); census),
    Equal.trans(Nat, min_area(), area, Nat.mul(width(made), height(made)), size_ok, measured_area),
    Equal.trans(Nat, min_items(), cost, items(made), cost_ok, measured_cost))
