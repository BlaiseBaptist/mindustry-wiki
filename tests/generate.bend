import Base
import ../LAWS.bend as Laws
import ../PROOF.bend as Proof
import ../tests/delivery.bend as D
import ../Probe.bend as Probe
import ../Inventory.bend as I
import ../Generate.bend as G
import ../Optimize.bend as Opt
import ../Search.bend as Search
import ../Ceiling.bend as Ceiling

# Area wins even when the seed costs nothing. The smaller area is
# feasible only at its inclusive ceiling. Area zero is empty.
def score(a: Nat, c: Nat) -> Type:
  match a:
    case 0n:
      Empty
    case 1n+b:
      match b:
        case 0n:
          match c:
            case 0n:
              Empty
            case 1n+d:
              match d:
                case 0n:
                  Unit
                case 1n+k:
                  Empty
        case 1n+k:
          match c:
            case 0n:
              Unit
            case 1n+d:
              Empty

def query(a: Nat, c: Nat) -> G.decide(score(a, c)):
  match a:
    case 0n:
      Inr{p => p}
    case 1n+b:
      match b:
        case 0n:
          match c:
            case 0n:
              Inr{p => p}
            case 1n+d:
              match d:
                case 0n:
                  Inl{Unit{}}
                case 1n+k:
                  Inr{p => p}
        case 1n+k:
          match c:
            case 0n:
              Inl{Unit{}}
            case 1n+d:
              Inr{p => p}

def checks(result: Search.minimum(score)) -> Type:
  (a, c, witness, best) = result
  {a == 1n : Nat} & {c == 1n : Nat}

def improves() -> checks(G.minimize(~Unit, ~(r => score), ~(r => query), Unit{}, 2n, 0n, Unit{},
    ((0n, d => p => p),
     (1n, d => p => %Probe.identity(1n+1n+d) : score(1n, _); p),
     (0n, d => p => %Probe.identity(1n+d) : score(2n, _); p)))):
  ({==}, {==})

# Unbounded encodings and copy counts; one tile and zero cost per copy.
def one(x: +List<U32>) -> Nat:
  1n

def free(x: +List<U32>) -> Nat:
  0n

def placed(x: +List<U32>) -> Type:
  Unit

def serves(r: Unit, x: +List<U32>, n: Nat) -> Type:
  Unit

def possible(a: Nat, c: Nat) -> Type:
  Opt.feasible(Unit, Unit{}, placed, serves, one, one, free, a, c)

def area(n: Nat) -> {n == Nat.mul(n, 1n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      Equal.cong(Nat, Nat, x => 1n+x, k, Nat.mul(k, 1n), area(k))

def cost(n: Nat) -> {0n == Nat.mul(n, 0n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      cost(k)

def zero(n: Nat) -> Type:
  match n:
    case 0n:
      Unit
    case 1n+k:
      Empty

def no_price(-a: Nat, +c: Nat, witness: possible(a, 1n+c)) -> Empty:
  (x, +n, pos, legal, runs, eq, price) = witness
  %Equal.trans(Nat, 0n, Nat.mul(n, 0n), 1n+c,
    cost(n), Equal.sym(Nat, 1n+c, Nat.mul(n, 0n), price)) : zero(_)
  Unit{}

def no_space(-c: Nat, witness: possible(0n, c)) -> Empty:
  (x, n, pos, legal, runs, eq, price) = witness
  D.nonzero(n, pos, eq)

def exact(a: Nat, c: Nat) -> G.decide(possible(a, c)):
  match a:
    case 0n:
      Inr{p => no_space(c, p)}
    case 1n++k:
      match c:
        case 0n:
          Inl{([42], 1n+k, {==}, (Unit{}, {==}), Unit{}, area(1n+k), cost(1n+k))}
        case 1n+d:
          Inr{p => no_price(1n+k, d, p)}

def over(-a: Nat, +d: Nat, p: possible(a, Probe.index(1n+d, 0n))) -> Empty:
  no_price(a, d, %Probe.identity(1n+d) : possible(a, _); p)

def cap(a: Nat) -> G.bounds(possible, a):
  (0n, d => p => over(a, d, p))

def output(result: Opt.result(Unit, Unit{}, placed, serves, one, one, free)) -> Type:
  (x, n, proof) = result
  {x == [42] : +List<U32>} & {n == 1n : Nat}

def replaces_seed() -> output(Laws.generate(~Unit, ~(r => possible), ~(r => exact), Unit{}, placed, serves,
    one, one, free, {==}, 2n, 0n,
    ([99], 2n, {==}, (Unit{}, {==}), Unit{}, {==}, {==}), (cap(0n), cap(1n), cap(2n)))):
  ({==}, {==})

# The same run with ceilings derived from a per-tile price of zero.
def free_tiles(x: +List<U32>, legal: Opt.legal(placed, one, one, x)) -> Unit:
  Unit{}

def priced_caps() -> output(Laws.generate(~Unit, ~(r => possible), ~(r => exact), Unit{}, placed, serves,
    one, one, free, {==}, 2n, 0n,
    ([99], 2n, {==}, (Unit{}, {==}), Unit{}, {==}, {==}),
    Ceiling.caps(~placed, ~one, ~one, ~free, ~0n, ~free_tiles, Unit, Unit{}, serves, 2n, 0n))):
  ({==}, {==})

# Two items on one tile: the ceiling at each area is twice the area.
def two(x: +List<U32>) -> Nat:
  2n

def two_tiles(x: +List<U32>, legal: Opt.legal(placed, one, one, x)) -> I.covers(2n, 2n):
  Unit{}

def ceilings(caps: G.limits(2n, Ceiling.feasible(Unit, Unit{}, placed, serves, one, one, two), 0n)) ->
    Type:
  ((l0, b0), (l1, b1), (l2, b2)) = caps
  {l0 == 0n : Nat} & {l1 == 2n : Nat} & {l2 == 4n : Nat}

def doubled() -> ceilings(Ceiling.caps(~placed, ~one, ~one, ~two, ~2n, ~two_tiles,
    Unit, Unit{}, serves, 2n, 0n)):
  ({==}, {==}, {==})

# Same area as the seed: cost zero wins without skipping the final row.
def same_area(a: Nat, c: Nat) -> Type:
  match c:
    case 0n:
      Unit
    case 1n+d:
      match d:
        case 0n:
          Unit
        case 1n+k:
          Empty

def prices(a: Nat, c: Nat) -> G.decide(same_area(a, c)):
  match c:
    case 0n:
      Inl{Unit{}}
    case 1n+d:
      match d:
        case 0n:
          Inl{Unit{}}
        case 1n+k:
          Inr{p => p}

def cheapest(result: Search.minimum(same_area)) -> Type:
  (a, c, witness, best) = result
  {a == 0n : Nat} & {c == 0n : Nat}

def improves_cost() -> cheapest(G.minimize(~Unit, ~(r => same_area), ~(r => prices), Unit{}, 0n, 1n, Unit{},
    (1n, d => p => %Probe.identity(1n+1n+d) : same_area(0n, _); p))):
  ({==}, {==})
