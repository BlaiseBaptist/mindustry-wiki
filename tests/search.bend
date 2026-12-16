import Base
import ../Search.bend as Search

# Area 1 costs at least 2; area 2 can cost zero.
def score(a: Nat, c: Nat) -> Type:
  match a:
    case 0n:
      Empty
    case 1n+x:
      match x:
        case 0n:
          match c:
            case 0n:
              Empty
            case 1n+y:
              match y:
                case 0n:
                  Empty
                case 1n+z:
                  Unit
        case 1n+y:
          Unit

def evidence() -> Search.areas(score, 1n):
  Inr{(c => p => p, (2n, Inr{(p => p, Inr{(p => p, Unit{})})}))}

def checks(result: Search.minimum(score)) -> Type:
  (a, c, witness, best) = result
  {a == 1n : Nat} & {c == 2n : Nat}

def regression() -> checks(Search.minimize(score, 1n, evidence())):
  ({==}, {==})

# An immediate zero-score witness remains valid with unused fuel.
def zero(a: Nat, c: Nat) -> Type:
  Unit

def zero_checks(result: Search.minimum(zero)) -> Type:
  (a, c, witness, best) = result
  {a == 0n : Nat} & {c == 0n : Nat}

def zero_regression() -> zero_checks(Search.minimize(zero, 3n, Inl{(3n, Inl{Unit{}})})):
  ({==}, {==})

# Apply the universal comparison to rivals in both ordering branches.
def area_rival(result: Search.minimum(score)) -> Type:
  (a, c, witness, best) = result
  {Nat.is_lt(a, 2n) || (Nat.is_eq(a, 2n) && Nat.is_le(c, 0n)) == True{} : Bool}

def compare_area(result: Search.minimum(score)) -> area_rival(result):
  (a, c, witness, best) = result
  best(2n, 0n, Unit{})

def cost_rival(result: Search.minimum(score)) -> Type:
  (a, c, witness, best) = result
  {Nat.is_lt(a, 1n) || (Nat.is_eq(a, 1n) && Nat.is_le(c, 3n)) == True{} : Bool}

def compare_cost(result: Search.minimum(score)) -> cost_rival(result):
  (a, c, witness, best) = result
  best(1n, 3n, Unit{})

def area_regression() -> area_rival(Search.minimize(score, 1n, evidence())):
  compare_area(Search.minimize(score, 1n, evidence()))

def cost_regression() -> cost_rival(Search.minimize(score, 1n, evidence())):
  compare_cost(Search.minimize(score, 1n, evidence()))
