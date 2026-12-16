import Base
import ./Objective.bend as Laws

# P(area, cost) holds when a deployment achieves exactly those totals.
# A search can stop at a witness or advance one score with a refutation.
# Fuel limits only the producer's work, never the rivals in the conclusion.
def costs(P: Nat -> Type, fuel: Nat) -> Type:
  match fuel:
    case 0n:
      P(0n)
    case 1n+f:
      P(0n) | ((P(0n) -> Empty) & costs(c => P(1n+c), f))

def least_cost(P: Nat -> Type) -> Type:
  &c:Nat -> P(c) & (@d:Nat -> P(d) -> {Nat.is_le(c, d) == True{} : Bool})

def zero_le(d: Nat) -> {Nat.is_le(0n, d) == True{} : Bool}:
  match d:
    case 0n:
      {==}
    case 1n+p:
      {==}

def skip_cost(-P: Nat -> Type, -c: Nat, no: P(0n) -> Empty,
  best: @d:Nat -> P(1n+d) -> {Nat.is_le(c, d) == True{} : Bool},
  d: Nat, rival: P(d)) -> {Nat.is_le(1n+c, d) == True{} : Bool}:
  match d:
    case 0n:
      Empty.absurd({Nat.is_le(1n+c, 0n) == True{} : Bool}, no(rival))
    case 1n+p:
      best(p, rival)

def next_cost(-P: Nat -> Type, no: P(0n) -> Empty, rest: least_cost(c => P(1n+c))) ->
    least_cost(P):
  (c, witness, best) = rest
  (1n+c, witness, d => rival => skip_cost(P, c, no, best, d, rival))

def minimize_cost(-P: Nat -> Type, fuel: Nat, evidence: costs(P, fuel)) -> least_cost(P):
  match fuel:
    case 0n:
      (0n, evidence, d => rival => zero_le(d))
    case 1n+f:
      match evidence:
        case Inl{witness}:
          (0n, witness, d => rival => zero_le(d))
        case Inr{step}:
          (no, rest) = step
          next_cost(P, no, minimize_cost(c => P(1n+c), f, rest))

# Skipping an area requires impossibility at EVERY cost, not just costs
# below the incumbent. When the area is feasible, minimize cost there.
def row(P: Nat -> Type) -> Type:
  &fuel:Nat -> costs(P, fuel)

def areas(P: Nat -> Nat -> Type, fuel: Nat) -> Type:
  match fuel:
    case 0n:
      row(c => P(0n, c))
    case 1n+f:
      row(c => P(0n, c)) |
        ((@c:Nat -> P(0n, c) -> Empty) & areas(a => c => P(1n+a, c), f))

def minimum(P: Nat -> Nat -> Type) -> Type:
  &a:Nat -> &c:Nat -> P(a, c) & (@b:Nat -> @d:Nat -> P(b, d) -> Laws.no_worse(a, c, b, d))

def at_zero(-P: Nat -> Nat -> Type, -c: Nat,
  best: @d:Nat -> P(0n, d) -> {Nat.is_le(c, d) == True{} : Bool},
  b: Nat, d: Nat, rival: P(b, d)) -> Laws.no_worse(0n, c, b, d):
  match b:
    case 0n:
      best(d, rival)
    case 1n+p:
      {==}

def finish(-P: Nat -> Nat -> Type, result: least_cost(c => P(0n, c))) -> minimum(P):
  (c, witness, best) = result
  (0n, c, witness, b => d => rival => at_zero(P, c, best, b, d, rival))

def solve_row(-P: Nat -> Nat -> Type, r: row(c => P(0n, c))) -> minimum(P):
  (fuel, evidence) = r
  finish(P, minimize_cost(c => P(0n, c), fuel, evidence))

def skip_area(-P: Nat -> Nat -> Type, -a: Nat, -c: Nat, no: @d:Nat -> P(0n, d) -> Empty,
  best: @b:Nat -> @d:Nat -> P(1n+b, d) -> Laws.no_worse(a, c, b, d),
  b: Nat, d: Nat, rival: P(b, d)) -> Laws.no_worse(1n+a, c, b, d):
  match b:
    case 0n:
      Empty.absurd(Laws.no_worse(1n+a, c, 0n, d), no(d, rival))
    case 1n+p:
      best(p, d, rival)

def next_area(-P: Nat -> Nat -> Type, no: @d:Nat -> P(0n, d) -> Empty,
  rest: minimum(a => c => P(1n+a, c))) -> minimum(P):
  (a, c, witness, best) = rest
  (1n+a, c, witness, b => d => rival => skip_area(P, a, c, no, best, b, d, rival))

law minimize:
  for -P: Nat -> Nat -> Type
  for fuel: Nat
  for evidence: areas(P, fuel)
  minimum(P)

def minimize(P, fuel, evidence):
  match fuel:
    case 0n:
      solve_row(P, evidence)
    case 1n+f:
      match evidence:
        case Inl{r}:
          solve_row(P, r)
        case Inr{step}:
          (no, rest) = step
          next_area(P, no, minimize(a => c => P(1n+a, c), f, rest))
