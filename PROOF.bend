import Base
import ./Inventory.bend as I
import ./LAWS.bend as Laws
import ./Objective.bend as Objective
import ./Generate.bend as G
import ./Optimize.bend as Opt
import ./Search.bend as Search

def Laws.generate(R, P, query, r, placed, serves, w, h, items, same, area, cost, seed, caps):
  Opt.certify(R, r, placed, serves, w, h, items,
    (%same : Search.minimum(_)
     G.minimize(~R, ~P, ~query, r, area, cost, seed, caps)))

# Mandatory inventory for the direct silicon request (Mindustry v160.8):
# 2x2 smelter, one power node, two inlets and one outlet.
def min_area() -> Nat:
  Nat.add(Nat.mul(2n, 2n), Nat.add(1n, 3n))

def min_items() -> Nat:
  Nat.add(Nat.add(30n, 25n), Nat.add(Nat.add(2n, 6n), 3n))

# Relax away routing, wasted space and additional copies. Every feasible
# deployment has at least this much occupied space and construction cost.
law silicon_bound:
  for extra_area: Nat
  for extra_items: Nat
  Objective.no_worse(min_area(), min_items(),
    Nat.add(min_area(), extra_area), Nat.add(min_items(), extra_items))

def silicon_bound(extra_area, extra_items):
  match extra_area:
    case 0n:
      match extra_items:
        case 0n:
          {==}
        case 1n+p:
          {==}
    case 1n+p:
      {==}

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

def compare(-a: Nat, -c: Nat, evidence: inventory_bound(a, c)) ->
    Objective.no_worse(min_area(), min_items(), a, c):
  ((x, ax), (y, cy)) = evidence
  %ax : Objective.no_worse(min_area(), min_items(), _, c)
  %cy : Objective.no_worse(min_area(), min_items(), Nat.add(min_area(), x), _)
  silicon_bound(x, y)

def compare_made(
  -area: Nat, -cost: Nat, -a: Nat, -c: Nat,
  size_ok: {min_area() == area : Nat},
  cost_ok: {min_items() == cost : Nat},
  evidence: inventory_bound(a, c)
) -> Objective.no_worse(Nat.mul(1n, area), Nat.mul(1n, cost), a, c):
  %size_ok : Objective.no_worse(Nat.mul(1n, _), Nat.mul(1n, cost), a, c)
  %cost_ok : Objective.no_worse(Nat.mul(1n, min_area()), Nat.mul(1n, _), a, c)
  compare(a, c, evidence)

# The game is an external oracle. Quantify over ALL readings for every
# other encoding. A deployment must pass its trial and account for all
# occupied tiles and construction items, including identical copies.
def eligible(
  -width: +List<U32> -> Nat, -height: +List<U32> -> Nat, -items: +List<U32> -> Nat,
  -trial: +List<U32> -> Nat -> Bool, -other: +List<U32>, -count: Nat
) -> Type:
  {trial(other, count) == True{} : Bool} &
  accounts(Nat.mul(count, Nat.mul(width(other), height(other))), Nat.mul(count, items(other)))

def trial_bound(-a: Nat, -c: Nat, -t: Bool, e: {t == True{} : Bool} & accounts(a, c)) ->
    inventory_bound(a, c):
  (ok, census) = e
  derive(a, c, census)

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
  ({==}, legal, (runs, census),
    (%size_ok : {Nat.is_lt(0n, _) == True{} : Bool}; {==}),
    other => count => positive => ok => works =>
      compare_made(Nat.mul(width(made), height(made)), items(made),
        Nat.mul(count, Nat.mul(width(other), height(other))), Nat.mul(count, items(other)),
        size_ok, cost_ok, trial_bound(Nat.mul(count, Nat.mul(width(other), height(other))),
          Nat.mul(count, items(other)), trial(other, count), works)))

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
