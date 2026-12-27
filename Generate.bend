import Base
import ./Probe.bend as Probe
import ./Search.bend as Search
import ./Optimize.bend as Opt
import ./Objective.bend as Objective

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

# The costs of one area, as model/ and its tests use them. The request r is
# an ordinary argument: one compiled search serves them all.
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

# The costs of one cell: n copies of a tiles per copy.
def cell_row(~R: Data, ~P: R -> Nat -> Nat -> Nat -> Type,
  ~query: @r:R -> @a:Nat -> @n:Nat -> @c:Nat -> decide(P(r, a, n, c)), +r: R,
  limit: Nat, +a: Nat, +n: Nat, +start: Nat,
  bound: ceiling(limit, c => P(r, a, n, Probe.index(c, start)))) ->
    outcome(c => P(r, a, n, Probe.index(c, start))):
  match limit:
    case 0n:
      step(c => P(r, a, n, Probe.index(c, start)), query(r, a, n, start), u => Inr{bound})
    case 1n+k:
      step(c => P(r, a, n, Probe.index(c, start)), query(r, a, n, start),
        u => cell_row(~R, ~P, ~query, r, k, a, n, 1n+start, bound))

# An inclusive cost ceiling for the cell (a, n).
def bounds(P: Nat -> Nat -> Nat -> Type, a: Nat, n: Nat) -> Type:
  &limit:Nat -> ceiling(limit, c => P(a, n, Probe.index(c, 0n)))

# A ceiling for each cell (b, 0..k), then for each cell of the box (0..kb, 0..km).
def ceilings(k: Nat, P: Nat -> Nat -> Nat -> Type, b: Nat) -> Type:
  match k:
    case 0n:
      bounds(P, b, 0n)
    case 1n+j:
      bounds(P, b, 1n+j) & ceilings(j, P, b)

def limits(kb: Nat, km: Nat, P: Nat -> Nat -> Nat -> Type) -> Type:
  match kb:
    case 0n:
      ceilings(km, P, 0n)
    case 1n+i:
      ceilings(km, P, 1n+i) & limits(i, km, P)

def settle(-P: Nat -> Nat -> Nat -> Type, -a: Nat, -n: Nat,
  result: outcome(c => P(a, n, Probe.index(c, 0n)))) -> Search.cell(P, a, n):
  match result:
    case Inl{best}:
      Inl{Probe.unshift(c => P(a, n, c), best)}
    case Inr{none}:
      Inr{Probe.unshift_none(c => P(a, n, c), none)}

def at_cell(~R: Data, ~P: R -> Nat -> Nat -> Nat -> Type,
  ~query: @r:R -> @a:Nat -> @n:Nat -> @c:Nat -> decide(P(r, a, n, c)), +r: R,
  +a: Nat, +n: Nat, cap: bounds(P(r), a, n)) -> Search.cell(P(r), a, n):
  (limit, bound) = cap
  settle(P(r), a, n, cell_row(~R, ~P, ~query, r, limit, a, n, 0n, bound))

def decide_cells(~R: Data, ~P: R -> Nat -> Nat -> Nat -> Type,
  ~query: @r:R -> @a:Nat -> @n:Nat -> @c:Nat -> decide(P(r, a, n, c)), +r: R,
  k: Nat, +a: Nat, caps: ceilings(k, P(r), a)) -> Search.cells(k, P(r), a):
  match k:
    case 0n:
      at_cell(~R, ~P, ~query, r, a, 0n, caps)
    case 1n++j:
      (head, tail) = caps
      (at_cell(~R, ~P, ~query, r, a, 1n+j, head), decide_cells(~R, ~P, ~query, r, j, a, tail))

def decide_grid(~R: Data, ~P: R -> Nat -> Nat -> Nat -> Type,
  ~query: @r:R -> @a:Nat -> @n:Nat -> @c:Nat -> decide(P(r, a, n, c)), +r: R,
  kb: Nat, +km: Nat, caps: limits(kb, km, P(r))) -> Search.grid(kb, km, P(r)):
  match kb:
    case 0n:
      decide_cells(~R, ~P, ~query, r, km, 0n, caps)
    case 1n++i:
      (head, tail) = caps
      (decide_cells(~R, ~P, ~query, r, km, 1n+i, head), decide_grid(~R, ~P, ~query, r, i, km, tail))

# Decide every cell the seed's score allows: at most span tiles per copy and
# span copies, each up to its cost ceiling. Past the box the seed wins.
def minimize(~R: Data, ~P: R -> Nat -> Nat -> Nat -> Type,
  ~query: @r:R -> @a:Nat -> @n:Nat -> @c:Nat -> decide(P(r, a, n, c)), +r: R,
  +area: Nat, +copies: Nat, +cost: Nat, seed: P(r, area, copies, cost),
  caps: limits(Objective.span(area, copies), Objective.span(area, copies), P(r))) ->
    Search.minimum(P(r)):
  Search.minimize(P(r), area, copies, cost, seed,
    decide_grid(~R, ~P, ~query, r, Objective.span(area, copies), Objective.span(area, copies), caps))
