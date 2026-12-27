import Base
import ../Objective.bend as Laws
import ../Search.bend as Search

# Cells (tiles per copy, copies): (1, 1) costs at least 2, (2, 1) and
# (1, 2) cost anything. Scores: 1, 2 and 2.4, so (1, 1) wins at cost 2
# even though the seed (2, 1) costs nothing.
def at_least_two(c: Nat) -> Type:
  match c:
    case 0n:
      Empty
    case 1n+d:
      match d:
        case 0n:
          Empty
        case 1n+e:
          Unit

def one_tile(n: Nat, c: Nat) -> Type:
  match n:
    case 0n:
      Empty
    case 1n+m:
      match m:
        case 0n:
          at_least_two(c)
        case 1n+k:
          match k:
            case 0n:
              Unit
            case 1n+j:
              Empty

def two_tiles(n: Nat) -> Type:
  match n:
    case 0n:
      Empty
    case 1n+m:
      match m:
        case 0n:
          Unit
        case 1n+k:
          Empty

def score(a: Nat, n: Nat, c: Nat) -> Type:
  match a:
    case 0n:
      Empty
    case 1n+x:
      match x:
        case 0n:
          one_tile(n, c)
        case 1n+y:
          match y:
            case 0n:
              two_tiles(n)
            case 1n+z:
              Empty

def two_le(d: Nat, p: at_least_two(d)) -> {Nat.is_le(2n, d) == True{} : Bool}:
  match d:
    case 0n:
      match p:
    case 1n+e:
      match e:
        case 0n:
          match p:
        case 1n+f:
          Search.zero_le(f)

def free(-P: Nat -> Nat -> Nat -> Type, -a: Nat, -n: Nat, w: P(a, n, 0n)) -> Search.cell(P, a, n):
  Inl{(0n, w, d => p => Search.zero_le(d))}

def none(-P: Nat -> Nat -> Nat -> Type, -a: Nat, -n: Nat, no: @d:Nat -> P(a, n, d) -> Empty) ->
    Search.cell(P, a, n):
  Inr{no}

# The box of the seed (2, 1): span is 2, so cells 0..2 by 0..2.
def evidence() -> Search.grid(2n, 2n, score):
  ((none(score, 2n, 2n, d => p => p), free(score, 2n, 1n, Unit{}), none(score, 2n, 0n, d => p => p)),
   ((free(score, 1n, 2n, Unit{}), Inl{(2n, Unit{}, d => p => two_le(d, p))}, none(score, 1n, 0n, d => p => p)),
    (none(score, 0n, 2n, d => p => p), none(score, 0n, 1n, d => p => p), none(score, 0n, 0n, d => p => p))))

def checks(result: Search.minimum(score)) -> Type:
  (a, n, c, witness, best) = result
  {a == 1n : Nat} & {n == 1n : Nat} & {c == 2n : Nat}

def regression() -> checks(Search.minimize(score, 2n, 1n, 0n, Unit{}, evidence())):
  ({==}, {==}, {==})

# Apply the universal comparison to rivals of every kind.
def rival(result: Search.minimum(score), b: Nat, m: Nat, d: Nat) -> Type:
  (a, n, c, witness, best) = result
  Laws.no_worse(a, n, c, b, m, d)

def against(+b: Nat, +m: Nat, +d: Nat, pb: {Nat.is_lt(0n, b) == True{} : Bool},
  pm: {Nat.is_lt(0n, m) == True{} : Bool}, p: score(b, m, d), result: Search.minimum(score)) ->
    rival(result, b, m, d):
  (a, n, c, witness, best) = result
  best(b, m, d, pb, pm, p)

def two_copies() -> rival(Search.minimize(score, 2n, 1n, 0n, Unit{}, evidence()), 1n, 2n, 0n):
  against(1n, 2n, 0n, {==}, {==}, Unit{}, Search.minimize(score, 2n, 1n, 0n, Unit{}, evidence()))

def larger() -> rival(Search.minimize(score, 2n, 1n, 0n, Unit{}, evidence()), 2n, 1n, 0n):
  against(2n, 1n, 0n, {==}, {==}, Unit{}, Search.minimize(score, 2n, 1n, 0n, Unit{}, evidence()))

def dearer() -> rival(Search.minimize(score, 2n, 1n, 0n, Unit{}, evidence()), 1n, 1n, 5n):
  against(1n, 1n, 5n, {==}, {==}, Unit{}, Search.minimize(score, 2n, 1n, 0n, Unit{}, evidence()))

# Everything is free: the box (0..1, 0..1) of the seed (1, 1) wins at once,
# and a rival outside the box is beaten through the seed.
def anything(a: Nat, n: Nat, c: Nat) -> Type:
  match a:
    case 0n:
      Empty
    case 1n+x:
      match n:
        case 0n:
          Empty
        case 1n+y:
          Unit

def all_free() -> Search.grid(1n, 1n, anything):
  ((free(anything, 1n, 1n, Unit{}), none(anything, 1n, 0n, d => p => p)),
   (none(anything, 0n, 1n, d => p => p), none(anything, 0n, 0n, d => p => p)))

def free_checks(result: Search.minimum(anything)) -> Type:
  (a, n, c, witness, best) = result
  {a == 1n : Nat} & {n == 1n : Nat} & {c == 0n : Nat}

def free_regression() -> free_checks(Search.minimize(anything, 1n, 1n, 0n, Unit{}, all_free())):
  ({==}, {==}, {==})

def far(result: Search.minimum(anything)) -> Type:
  (a, n, c, witness, best) = result
  Laws.no_worse(a, n, c, 3n, 2n, 0n)

def outside(result: Search.minimum(anything)) -> far(result):
  (a, n, c, witness, best) = result
  best(3n, 2n, 0n, {==}, {==}, Unit{})

def outside_regression() -> far(Search.minimize(anything, 1n, 1n, 0n, Unit{}, all_free())):
  outside(Search.minimize(anything, 1n, 1n, 0n, Unit{}, all_free()))
