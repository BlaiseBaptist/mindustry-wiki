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

def row(~P: Nat -> Nat -> Type, ~query: @a:Nat -> @c:Nat -> decide(P(a, c)),
  limit: Nat, +a: Nat, +start: Nat,
  bound: ceiling(limit, c => P(a, Probe.index(c, start)))) ->
    outcome(c => P(a, Probe.index(c, start))):
  match limit:
    case 0n:
      step(c => P(a, Probe.index(c, start)), query(a, start), u => Inr{bound})
    case 1n+k:
      step(c => P(a, Probe.index(c, start)), query(a, start),
        u => row(~P, ~query, k, a, 1n+start, bound))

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

def at_area(~P: Nat -> Nat -> Type, ~query: @a:Nat -> @c:Nat -> decide(P(a, c)),
  +a: Nat, limits: bounds(P, a)) -> outcome(c => P(a, Probe.index(c, 0n))):
  (limit, bound) = limits
  row(~P, ~query, limit, a, 0n, bound)

# A ceiling for each area from start through the seed, inclusive.
def limits(n: Nat, P: Nat -> Nat -> Type, start: Nat) -> Type:
  match n:
    case 0n:
      bounds(P, start)
    case 1n+k:
      bounds(P, start) & limits(k, P, 1n+start)

def scan(~P: Nat -> Nat -> Type, ~query: @a:Nat -> @c:Nat -> decide(P(a, c)),
  remaining: Nat, +start: Nat, cost: Nat, seed: Probe.shifted(P, start, remaining, cost),
  caps: limits(remaining, P, start)) -> Search.minimum(a => c => Probe.shifted(P, start, a, c)):
  match remaining:
    case 0n:
      last(a => c => Probe.shifted(P, start, a, c), cost, seed,
        at_area(~P, ~query, start, caps))
    case 1n+k:
      (head, tail) = caps
      earlier(a => c => Probe.shifted(P, start, a, c),
        at_area(~P, ~query, start, head),
        u => scan(~P, ~query, k, 1n+start, cost, seed, tail))

def minimize(~P: Nat -> Nat -> Type, ~query: @a:Nat -> @c:Nat -> decide(P(a, c)),
  +area: Nat, +cost: Nat, seed: P(area, cost), caps: limits(area, P, 0n)) ->
    Search.minimum(P):
  Probe.restore(P, scan(~P, ~query, area, 0n, cost, Probe.reindex(P, area, cost, seed), caps))

# No minimum, search trace, or per-output optimality proof is an input.
def generate(
  ~P: Nat -> Nat -> Type, ~query: @a:Nat -> @c:Nat -> decide(P(a, c)),
  -R: Data, -r: R, -placed: +List<U32> -> Type, -serves: R -> +List<U32> -> Nat -> Type,
  w: +List<U32> -> Nat, h: +List<U32> -> Nat, items: +List<U32> -> Nat,
  same: {P == (a => c => Opt.feasible(R, r, placed, serves, w, h, items, a, c)) : Nat -> Nat -> Type},
  +area: Nat, +cost: Nat, seed: P(area, cost), caps: limits(area, P, 0n)
) -> Opt.result(R, r, placed, serves, w, h, items):
  Opt.certify(R, r, placed, serves, w, h, items,
    (%same : Search.minimum(_)
     minimize(~P, ~query, area, cost, seed, caps)))
