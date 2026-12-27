import Base
import ./Probe.bend as Probe
import ./Search.bend as Search
import ./Optimize.bend as Opt

# A total decision constructs a witness or disproves this exact score.
def decide(P: Type) -> Type:
  P | (P -> Empty)

def impossible(P: Nat -> Type) -> Type:
  @c:Nat -> P(c) -> Empty

# Inclusive cost ceiling. At zero, every strictly positive cost is impossible.
def ceiling(limit: Nat, P: Nat -> Type) -> Type:
  match limit:
    case 0n:
      impossible(c => P(1n+c))
    case 1n+k:
      ceiling(k, c => P(1n+c))

def exclude(-P: Nat -> Type, no: P(0n) -> Empty,
  rest: impossible(c => P(1n+c)), c: Nat, p: P(c)) -> Empty:
  match c:
    case 0n:
      no(p)
    case 1n+k:
      rest(k, p)

def outcome(P: Nat -> Type) -> Type:
  Search.least_cost(P) | impossible(P)

def advance(-P: Nat -> Type, no: P(0n) -> Empty,
  tail: outcome(c => P(1n+c))) -> outcome(P):
  match tail:
    case Inl{best}:
      Inl{Search.next_cost(P, no, best)}
    case Inr{rest}:
      Inr{c => p => exclude(P, no, rest, c, p)}

def step(-P: Nat -> Type, answer: decide(P(0n)),
  more: Unit -> outcome(c => P(1n+c))) -> outcome(P):
  match answer:
    case Inl{p}:
      Inl{(0n, p, d => other => Search.zero_le(d))}
    case Inr{no}:
      advance(P, no, more(Unit{}))

# The request r is an ordinary argument: one compiled search serves them all.
def row(~R: Data, ~P: R -> Nat -> Nat -> Type,
  ~query: @r:R -> @a:Nat -> @c:Nat -> decide(P(r, a, c)), +r: R,
  limit: Nat, +a: Nat, +start: Nat,
  bound: ceiling(limit, c => P(r, a, Probe.index(c, start)))) ->
    outcome(c => P(r, a, Probe.index(c, start))):
  match limit:
    case 0n:
      step(c => P(r, a, Probe.index(c, start)), query(r, a, start), u => Inr{bound})
    case 1n+k:
      step(c => P(r, a, Probe.index(c, start)), query(r, a, start),
        u => row(~R, ~P, ~query, r, k, a, 1n+start, bound))

# At the seed's area an empty row contradicts the seed itself.
def last(-P: Nat -> Nat -> Type, c: Nat, seed: P(0n, c),
  result: outcome(d => P(0n, d))) -> Search.minimum(P):
  match result:
    case Inl{best}:
      Search.finish(P, best)
    case Inr{no}:
      Empty.absurd(Search.minimum(P), no(c, seed))

def earlier(-P: Nat -> Nat -> Type, result: outcome(d => P(0n, d)),
  more: Unit -> Search.minimum(a => c => P(1n+a, c))) -> Search.minimum(P):
  match result:
    case Inl{best}:
      Search.finish(P, best)
    case Inr{no}:
      Search.next_area(P, no, more(Unit{}))

def bounds(P: Nat -> Nat -> Type, a: Nat) -> Type:
  &limit:Nat -> ceiling(limit, c => P(a, Probe.index(c, 0n)))

def at_area(~R: Data, ~P: R -> Nat -> Nat -> Type,
  ~query: @r:R -> @a:Nat -> @c:Nat -> decide(P(r, a, c)), +r: R,
  +a: Nat, limits: bounds(P(r), a)) -> outcome(c => P(r, a, Probe.index(c, 0n))):
  (limit, bound) = limits
  row(~R, ~P, ~query, r, limit, a, 0n, bound)

# A ceiling for each area from start through the seed, inclusive.
def limits(n: Nat, P: Nat -> Nat -> Type, start: Nat) -> Type:
  match n:
    case 0n:
      bounds(P, start)
    case 1n+k:
      bounds(P, start) & limits(k, P, 1n+start)

def scan(~R: Data, ~P: R -> Nat -> Nat -> Type,
  ~query: @r:R -> @a:Nat -> @c:Nat -> decide(P(r, a, c)), +r: R,
  remaining: Nat, +start: Nat, cost: Nat, seed: Probe.shifted(P(r), start, remaining, cost),
  caps: limits(remaining, P(r), start)) -> Search.minimum(a => c => Probe.shifted(P(r), start, a, c)):
  match remaining:
    case 0n:
      last(a => c => Probe.shifted(P(r), start, a, c), cost, seed,
        at_area(~R, ~P, ~query, r, start, caps))
    case 1n+k:
      (head, tail) = caps
      earlier(a => c => Probe.shifted(P(r), start, a, c),
        at_area(~R, ~P, ~query, r, start, head),
        u => scan(~R, ~P, ~query, r, k, 1n+start, cost, seed, tail))

def minimize(~R: Data, ~P: R -> Nat -> Nat -> Type,
  ~query: @r:R -> @a:Nat -> @c:Nat -> decide(P(r, a, c)), +r: R,
  +area: Nat, +cost: Nat, seed: P(r, area, cost), caps: limits(area, P(r), 0n)) ->
    Search.minimum(P(r)):
  Probe.restore(P(r), scan(~R, ~P, ~query, r, area, 0n, cost, Probe.reindex(P(r), area, cost, seed), caps))
