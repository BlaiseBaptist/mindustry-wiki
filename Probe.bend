import Base
import ./Objective.bend as Laws
import ./Search.bend as Search

# A decision procedure may time out. None must never mean "impossible".
# An area decision gives either a refutation at all costs or a budget to
# try for that area. Exact queries then give a witness or a refutation.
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
  ~P: Nat -> Nat -> Type,
  ~probe: @a:Nat -> @c:Nat -> decision(P(a, c)),
  fuel: Nat, +a: Nat, +start: Nat
) -> Maybe<Search.costs(c => P(a, index(c, start)), fuel)>:
  match fuel:
    case 0n:
      last(P(a, start), probe(a, start))
    case 1n+f:
      step(P(a, start), Search.costs(c => P(a, index(c, 1n+start)), f),
        probe(a, start), u => scan_cost(~P, ~probe, f, a, 1n+start))

def shifted(P: Nat -> Nat -> Type, start: Nat, a: Nat, c: Nat) -> Type:
  P(index(a, start), index(c, 0n))

def pack(-P: Nat -> Type, fuel: Nat, trace: Maybe<Search.costs(P, fuel)>) -> Maybe<Search.row(P)>:
  match trace:
    case None{}:
      None{}
    case Some{proof}:
      Some{(fuel, proof)}

def found(-P: Nat -> Nat -> Type, -start: Nat, -fuel: Nat,
  r: Maybe<Search.row(c => P(start, index(c, 0n)))>) ->
    Maybe<Search.areas(a => c => shifted(P, start, a, c), 1n+fuel)>:
  match r:
    case None{}:
      None{}
    case Some{proof}:
      Some{Inl{proof}}

def area_step(
  -P: Nat -> Nat -> Type, -start: Nat, -fuel: Nat,
  answer: area_decision(c => P(start, c)),
  find: Nat -> Maybe<Search.row(c => P(start, index(c, 0n)))>,
  more: Unit -> Maybe<Search.areas(a => c => shifted(P, 1n+start, a, c), fuel)>
) -> Maybe<Search.areas(a => c => shifted(P, start, a, c), 1n+fuel)>:
  match answer:
    case None{}:
      None{}
    case Some{d}:
      match d:
        case Inl{no}:
          skip(Search.row(c => P(start, index(c, 0n))),
            @c:Nat -> P(start, index(c, 0n)) -> Empty,
            Search.areas(a => c => shifted(P, 1n+start, a, c), fuel),
            c => p => no(index(c, 0n), p), more(Unit{}))
        case Inr{limit}:
          found(P, start, fuel, find(limit))

def area_last(-P: Nat -> Type, answer: area_decision(P),
  find: Nat -> Maybe<Search.row(c => P(index(c, 0n)))>) ->
    Maybe<Search.row(c => P(index(c, 0n)))>:
  match answer:
    case None{}:
      None{}
    case Some{d}:
      match d:
        case Inl{no}:
          None{}
        case Inr{limit}:
          find(limit)

def scan_row(
  ~P: Nat -> Nat -> Type, ~probe: @a:Nat -> @c:Nat -> decision(P(a, c)),
  +limit: Nat, start: Nat
) -> Maybe<Search.row(c => P(start, index(c, 0n)))>:
  pack(c => P(start, index(c, 0n)), limit, scan_cost(~P, ~probe, limit, start, 0n))

def scan(
  ~P: Nat -> Nat -> Type,
  ~area: @a:Nat -> area_decision(c => P(a, c)),
  ~probe: @a:Nat -> @c:Nat -> decision(P(a, c)),
  fuel: Nat, +start: Nat
) -> Maybe<Search.areas(a => c => shifted(P, start, a, c), fuel)>:
  match fuel:
    case 0n:
      area_last(c => P(start, c), area(start),
        limit => scan_row(~P, ~probe, limit, start))
    case 1n+f:
      area_step(P, start, f, area(start),
        limit => scan_row(~P, ~probe, limit, start),
        u => scan(~P, ~area, ~probe, f, 1n+start))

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

def reindex(-P: Nat -> Nat -> Type, +a: Nat, +c: Nat, witness: P(a, c)) ->
    shifted(P, 0n, a, c):
  %Equal.sym(Nat, index(a, 0n), a, identity(a)) : P(_, index(c, 0n))
  %Equal.sym(Nat, index(c, 0n), c, identity(c)) : P(a, _)
  witness

def compare(-P: Nat -> Nat -> Type, -a: Nat, -c: Nat,
  best: @b:Nat -> @d:Nat -> shifted(P, 0n, b, d) -> Laws.no_worse(a, c, b, d),
  +b: Nat, +d: Nat, rival: P(b, d)) -> Laws.no_worse(a, c, b, d):
  best(b, d, reindex(P, b, d, rival))

def restore(-P: Nat -> Nat -> Type, solution: Search.minimum(a => c => shifted(P, 0n, a, c))) ->
    Search.minimum(P):
  (+a, +c, witness, best) = solution
  (a, c, (%identity(a) : P(_, c); %identity(c) : P(index(a, 0n), _); witness),
    b => d => rival => compare(P, a, c, best, b, d, rival))

def conclude(-P: Nat -> Nat -> Type, fuel: Nat,
  trace: Maybe<Search.areas(a => c => shifted(P, 0n, a, c), fuel)>) -> Maybe<Search.minimum(P)>:
  match trace:
    case None{}:
      None{}
    case Some{evidence}:
      Some{restore(P, Search.minimize(a => c => shifted(P, 0n, a, c), fuel, evidence))}

def solve(
  ~P: Nat -> Nat -> Type,
  ~area: @a:Nat -> area_decision(c => P(a, c)),
  ~probe: @a:Nat -> @c:Nat -> decision(P(a, c)),
  +fuel: Nat
) -> Maybe<Search.minimum(P)>:
  conclude(P, fuel, scan(~P, ~area, ~probe, fuel, 0n))
