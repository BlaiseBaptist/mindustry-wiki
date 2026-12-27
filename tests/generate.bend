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

# Cells (tiles per copy, copies). The seed (2, 1) costs nothing; (1, 1)
# scores less but is feasible only at its inclusive ceiling, cost 1.
# Every other cell is empty.
def first(n: Nat, c: Nat) -> Type:
  match n:
    case 0n:
      Empty
    case 1n+m:
      match m:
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
        case 1n+j:
          Empty

def second(n: Nat, c: Nat) -> Type:
  match n:
    case 0n:
      Empty
    case 1n+m:
      match m:
        case 0n:
          match c:
            case 0n:
              Unit
            case 1n+d:
              Empty
        case 1n+j:
          Empty

def score(a: Nat, n: Nat, c: Nat) -> Type:
  match a:
    case 0n:
      Empty
    case 1n+b:
      match b:
        case 0n:
          first(n, c)
        case 1n+e:
          match e:
            case 0n:
              second(n, c)
            case 1n+k:
              Empty

def query_first(n: Nat, c: Nat) -> G.decide(first(n, c)):
  match n:
    case 0n:
      Inr{p => p}
    case 1n+m:
      match m:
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
        case 1n+j:
          Inr{p => p}

def query_second(n: Nat, c: Nat) -> G.decide(second(n, c)):
  match n:
    case 0n:
      Inr{p => p}
    case 1n+m:
      match m:
        case 0n:
          match c:
            case 0n:
              Inl{Unit{}}
            case 1n+d:
              Inr{p => p}
        case 1n+j:
          Inr{p => p}

def query(a: Nat, n: Nat, c: Nat) -> G.decide(score(a, n, c)):
  match a:
    case 0n:
      Inr{p => p}
    case 1n+b:
      match b:
        case 0n:
          query_first(n, c)
        case 1n+e:
          match e:
            case 0n:
              query_second(n, c)
            case 1n+k:
              Inr{p => p}

# The seed's span is 2: a ceiling for each cell of 0..2 by 0..2.
def caps() -> G.limits(2n, 2n, score):
  (((0n, d => p => p), (0n, d => p => %Probe.identity(1n+d) : score(2n, 1n, _); p), (0n, d => p => p)),
   (((0n, d => p => p), (1n, d => p => %Probe.identity(1n+1n+d) : score(1n, 1n, _); p), (0n, d => p => p)),
    ((0n, d => p => p), (0n, d => p => p), (0n, d => p => p))))

def checks(result: Search.minimum(score)) -> Type:
  (a, n, c, witness, best) = result
  {a == 1n : Nat} & {n == 1n : Nat} & {c == 1n : Nat}

def improves() -> checks(G.minimize(~Unit, ~(r => score), ~(r => query), Unit{}, 2n, 1n, 0n, Unit{}, caps())):
  ({==}, {==}, {==})

# Unbounded encodings and copy counts; one tile and zero cost per copy.
def one(x: +List<U32>) -> Nat:
  1n

def free(x: +List<U32>) -> Nat:
  0n

def placed(x: +List<U32>) -> Type:
  Unit

def serves(r: Unit, x: +List<U32>, n: Nat) -> Type:
  Unit

def possible(a: Nat, n: Nat, c: Nat) -> Type:
  Opt.feasible(Unit, Unit{}, placed, serves, one, one, free, a, n, c)

def cost(n: Nat) -> {0n == Nat.mul(n, 0n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      cost(k)

def zero_cost(n: Nat) -> Type:
  match n:
    case 0n:
      Unit
    case 1n+k:
      Empty

def no_price(+n: Nat, -a: Nat, +c: Nat, witness: possible(a, n, 1n+c)) -> Empty:
  (x, pos, legal, runs, size, price) = witness
  %Equal.trans(Nat, 0n, Nat.mul(n, 0n), 1n+c,
    cost(n), Equal.sym(Nat, 1n+c, Nat.mul(n, 0n), price)) : zero_cost(_)
  Unit{}

def no_copies(-a: Nat, -c: Nat, witness: possible(a, 0n, c)) -> Empty:
  (x, pos, legal, runs, size, price) = witness
  %pos : D.discriminate(_)
  Unit{}

def one_tile(a: Nat) -> Type:
  match a:
    case 0n:
      Empty
    case 1n+b:
      match b:
        case 0n:
          Unit
        case 1n+k:
          Empty

def wrong_size(-a: Nat, -n: Nat, -c: Nat, bad: one_tile(a) -> Empty, witness: possible(a, n, c)) -> Empty:
  (x, pos, legal, runs, size, price) = witness
  bad(%Equal.sym(Nat, a, Nat.mul(one(x), one(x)), size) : one_tile(_); Unit{})

def exact_one(n: Nat, c: Nat) -> G.decide(possible(1n, n, c)):
  match n:
    case 0n:
      Inr{p => no_copies(1n, c, p)}
    case 1n++k:
      match c:
        case 0n:
          Inl{([42], {==}, (Unit{}, {==}), Unit{}, {==}, cost(1n+k))}
        case 1n+d:
          Inr{p => no_price(1n+k, 1n, d, p)}

def exact(a: Nat, n: Nat, c: Nat) -> G.decide(possible(a, n, c)):
  match a:
    case 0n:
      Inr{p => wrong_size(0n, n, c, t => t, p)}
    case 1n+b:
      match b:
        case 0n:
          exact_one(n, c)
        case 1n+k:
          Inr{p => wrong_size(2n+k, n, c, t => t, p)}

def output(result: Opt.result(Unit, Unit{}, placed, serves, one, one, free)) -> Type:
  (x, n, proof) = result
  {x == [42] : +List<U32>} & {n == 1n : Nat}

# The seed is two copies of [99]. One copy of [42] replaces it.
def free_tiles(x: +List<U32>, legal: Opt.legal(placed, one, one, x)) -> Unit:
  Unit{}

def replaces_seed() -> output(Laws.generate(~Unit, ~(r => possible), ~(r => exact), Unit{}, placed, serves,
    one, one, free, {==}, 1n, 2n, 0n,
    ([99], {==}, (Unit{}, {==}), Unit{}, {==}, {==}),
    Ceiling.caps(~placed, ~one, ~one, ~free, ~0n, ~free_tiles, Unit, Unit{}, serves, 1n, 2n))):
  ({==}, {==})

# Two items on one tile: the ceiling of a cell is copies * tiles * 2.
def two(x: +List<U32>) -> Nat:
  2n

def two_tiles(x: +List<U32>, legal: Opt.legal(placed, one, one, x)) -> I.covers(2n, 2n):
  Unit{}

def ceilings(caps: G.limits(1n, 2n, Ceiling.feasible(Unit, Unit{}, placed, serves, one, one, two))) ->
    Type:
  (((l12, b12), (l11, b11), (l10, b10)), ((l02, b02), (l01, b01), (l00, b00))) = caps
  {l12 == 4n : Nat} & {l11 == 2n : Nat} & {l10 == 0n : Nat} & {l02 == 0n : Nat}

def doubled() -> ceilings(Ceiling.grid(~placed, ~one, ~one, ~two, ~2n, ~two_tiles,
    Unit, Unit{}, serves, 1n, 2n)):
  ({==}, {==}, {==}, {==})

# The seed's own cell has a cheaper cost: the search finds it.
def cheap(n: Nat, c: Nat) -> Type:
  match n:
    case 0n:
      Empty
    case 1n+m:
      match m:
        case 0n:
          match c:
            case 0n:
              Unit
            case 1n+d:
              match d:
                case 0n:
                  Unit
                case 1n+k:
                  Empty
        case 1n+k:
          Empty

def same_cell(a: Nat, n: Nat, c: Nat) -> Type:
  match a:
    case 0n:
      Empty
    case 1n+b:
      match b:
        case 0n:
          cheap(n, c)
        case 1n+k:
          Empty

def cheap_prices(n: Nat, c: Nat) -> G.decide(cheap(n, c)):
  match n:
    case 0n:
      Inr{p => p}
    case 1n+m:
      match m:
        case 0n:
          match c:
            case 0n:
              Inl{Unit{}}
            case 1n+d:
              match d:
                case 0n:
                  Inl{Unit{}}
                case 1n+k:
                  Inr{p => p}
        case 1n+k:
          Inr{p => p}

def prices(a: Nat, n: Nat, c: Nat) -> G.decide(same_cell(a, n, c)):
  match a:
    case 0n:
      Inr{p => p}
    case 1n+b:
      match b:
        case 0n:
          cheap_prices(n, c)
        case 1n+k:
          Inr{p => p}

def cheapest(result: Search.minimum(same_cell)) -> Type:
  (a, n, c, witness, best) = result
  {a == 1n : Nat} & {n == 1n : Nat} & {c == 0n : Nat}

def improves_cost() -> cheapest(G.minimize(~Unit, ~(r => same_cell), ~(r => prices), Unit{}, 1n, 1n, 1n, Unit{},
    (((1n, d => p => %Probe.identity(1n+1n+d) : same_cell(1n, 1n, _); p), (0n, d => p => p)),
     ((0n, d => p => p), (0n, d => p => p))))):
  ({==}, {==}, {==})
