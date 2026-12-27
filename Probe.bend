import Base
import ./Objective.bend as Laws
import ./Search.bend as Search

# A decision procedure may time out. None must never mean "impossible".
# A cell decision, for one area per copy and one copy count, gives either a
# refutation at all costs or a budget to try for that cell. Exact queries
# then give a witness or a refutation.
def area_decision(P: Nat -> Type) -> Type:
  Maybe<((@c:Nat -> P(c) -> Empty) | Nat)>

def decision(P: Type) -> Type:
  Maybe<(P | (P -> Empty))>

# Definitionally, index(1+k, start) = index(k, 1+start), which is how the
# search trace shifts its predicate each time it rules out a score.
def index(k: Nat, start: Nat) -> Nat:
  match k:
    case 0n:
      start
    case 1n+p:
      index(p, 1n+start)

def last(-P: Type, answer: decision(P)) -> Maybe<P>:
  match answer:
    case None{}:
      None{}
    case Some{d}:
      match d:
        case Inl{p}:
          Some{p}
        case Inr{no}:
          None{}

def skip(-A: Type, -B: Type, -C: Type, no: B, rest: Maybe<C>) -> Maybe<(A | (B & C))>:
  match rest:
    case None{}:
      None{}
    case Some{tail}:
      Some{Inr{(no, tail)}}

def step(-P: Type, -T: Type, answer: decision(P), more: Unit -> Maybe<T>) ->
    Maybe<(P | ((P -> Empty) & T))>:
  match answer:
    case None{}:
      None{}
    case Some{d}:
      match d:
        case Inl{p}:
          Some{Inl{p}}
        case Inr{no}:
          skip(P, P -> Empty, T, no, more(Unit{}))

def scan_cost(
  ~P: Nat -> Nat -> Nat -> Type,
  ~probe: @a:Nat -> @n:Nat -> @c:Nat -> decision(P(a, n, c)),
  fuel: Nat, +a: Nat, +n: Nat, +start: Nat
) -> Maybe<Search.costs(c => P(a, n, index(c, start)), fuel)>:
  match fuel:
    case 0n:
      last(P(a, n, start), probe(a, n, start))
    case 1n+f:
      step(P(a, n, start), Search.costs(c => P(a, n, index(c, 1n+start)), f),
        probe(a, n, start), u => scan_cost(~P, ~probe, f, a, n, 1n+start))

def successor(+k: Nat, +start: Nat) -> {index(k, 1n+start) == 1n+index(k, start) : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      successor(p, 1n+start)

def identity(k: Nat) -> {index(k, 0n) == k : Nat}:
  match k:
    case 0n:
      {==}
    case 1n++p:
      Equal.trans(Nat, index(p, 1n), 1n+index(p, 0n), 1n+p, successor(p, 0n),
        Equal.cong(Nat, Nat, x => 1n+x, index(p, 0n), p, identity(p)))

# Undo the shift of a cost scan that started at zero.
def unshift(-Q: Nat -> Type, least: Search.least_cost(c => Q(index(c, 0n)))) -> Search.least_cost(Q):
  (+c, witness, low) = least
  (c, (%identity(c) : Q(_); witness),
    +d => q => low(d, (%Equal.sym(Nat, index(d, 0n), d, identity(d)) : Q(_); q)))

def unshift_none(-Q: Nat -> Type, no: @c:Nat -> Q(index(c, 0n)) -> Empty) -> (@d:Nat -> Q(d) -> Empty):
  +d => q => no(d, (%Equal.sym(Nat, index(d, 0n), d, identity(d)) : Q(_); q))

def settle_row(-P: Nat -> Nat -> Nat -> Type, -a: Nat, -n: Nat,
  found: Maybe<Search.row(c => P(a, n, index(c, 0n)))>) -> Maybe<Search.cell(P, a, n)>:
  match found:
    case None{}:
      None{}
    case Some{r}:
      (fuel, evidence) = r
      Some{Inl{unshift(c => P(a, n, c),
        Search.minimize_cost(c => P(a, n, index(c, 0n)), fuel, evidence))}}

def pack(-P: Nat -> Type, fuel: Nat, trace: Maybe<Search.costs(P, fuel)>) -> Maybe<Search.row(P)>:
  match trace:
    case None{}:
      None{}
    case Some{proof}:
      Some{(fuel, proof)}

def cell_answer(
  ~P: Nat -> Nat -> Nat -> Type,
  ~probe: @a:Nat -> @n:Nat -> @c:Nat -> decision(P(a, n, c)),
  +a: Nat, +n: Nat, answer: area_decision(c => P(a, n, c))
) -> Maybe<Search.cell(P, a, n)>:
  match answer:
    case None{}:
      None{}
    case Some{d}:
      match d:
        case Inl{no}:
          Some{Inr{no}}
        case Inr{+limit}:
          settle_row(P, a, n, pack(c => P(a, n, index(c, 0n)), limit, scan_cost(~P, ~probe, limit, a, n, 0n)))

def probe_cell(
  ~P: Nat -> Nat -> Nat -> Type,
  ~area: @a:Nat -> @n:Nat -> area_decision(c => P(a, n, c)),
  ~probe: @a:Nat -> @n:Nat -> @c:Nat -> decision(P(a, n, c)),
  +a: Nat, +n: Nat
) -> Maybe<Search.cell(P, a, n)>:
  cell_answer(~P, ~probe, a, n, area(a, n))

def pair_rest(-A: Type, -B: Type, x: A, rest: Maybe<B>) -> Maybe<(A & B)>:
  match rest:
    case None{}:
      None{}
    case Some{y}:
      Some{(x, y)}

def pair(-A: Type, -B: Type, first: Maybe<A>, rest: Unit -> Maybe<B>) -> Maybe<(A & B)>:
  match first:
    case None{}:
      None{}
    case Some{x}:
      pair_rest(A, B, x, rest(Unit{}))

def probe_cells(
  ~P: Nat -> Nat -> Nat -> Type,
  ~area: @a:Nat -> @n:Nat -> area_decision(c => P(a, n, c)),
  ~probe: @a:Nat -> @n:Nat -> @c:Nat -> decision(P(a, n, c)),
  k: Nat, +a: Nat
) -> Maybe<Search.cells(k, P, a)>:
  match k:
    case 0n:
      probe_cell(~P, ~area, ~probe, a, 0n)
    case 1n++j:
      pair(Search.cell(P, a, 1n+j), Search.cells(j, P, a), probe_cell(~P, ~area, ~probe, a, 1n+j),
        u => probe_cells(~P, ~area, ~probe, j, a))

def probe_grid(
  ~P: Nat -> Nat -> Nat -> Type,
  ~area: @a:Nat -> @n:Nat -> area_decision(c => P(a, n, c)),
  ~probe: @a:Nat -> @n:Nat -> @c:Nat -> decision(P(a, n, c)),
  kb: Nat, +km: Nat
) -> Maybe<Search.grid(kb, km, P)>:
  match kb:
    case 0n:
      probe_cells(~P, ~area, ~probe, km, 0n)
    case 1n++i:
      pair(Search.cells(km, P, 1n+i), Search.grid(i, km, P), probe_cells(~P, ~area, ~probe, km, 1n+i),
        u => probe_grid(~P, ~area, ~probe, i, km))

def conclude(-P: Nat -> Nat -> Nat -> Type, +fuel: Nat, trace: Maybe<Search.grid(fuel, fuel, P)>) ->
    Maybe<Search.minimum(P)>:
  match trace:
    case None{}:
      None{}
    case Some{evidence}:
      Search.checked(P, fuel, Search.sweep(fuel, fuel, P, evidence))

# Decide every cell with at most `fuel` tiles per copy and `fuel` copies.
# The answer is the minimum only if no rival outside that box could beat it.
def solve(
  ~P: Nat -> Nat -> Nat -> Type,
  ~area: @a:Nat -> @n:Nat -> area_decision(c => P(a, n, c)),
  ~probe: @a:Nat -> @n:Nat -> @c:Nat -> decision(P(a, n, c)),
  +fuel: Nat
) -> Maybe<Search.minimum(P)>:
  conclude(P, fuel, probe_grid(~P, ~area, ~probe, fuel, fuel))
