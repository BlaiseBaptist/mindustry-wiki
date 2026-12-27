import Base
import ../Probe.bend as Probe
import ../Delivery.bend as Delivery
import ../Serving.bend as Serving
import ../Search.bend as Search
import ../Optimize.bend as Opt

# Synthetic model with infinitely many encodings and copy counts. Every
# encoding has one unit of area and one item of cost. There is no finite
# shortlist: excluding zero must work for arbitrary bytes and count.
def one(x: +List<U32>) -> Nat:
  1n

def valid(x: +List<U32>) -> Type:
  Unit

def runs(r: Unit, x: +List<U32>, n: Nat) -> Type:
  Unit

def possible(a: Nat, n: Nat, c: Nat) -> Type:
  Opt.feasible(Unit, Unit{}, valid, runs, one, one, one, a, n, c)

def discriminate(b: Bool) -> Type:
  match b:
    case True{}:
      Empty
    case False{}:
      Unit

def nonzero(n: Nat, pos: {Nat.is_lt(0n, n) == True{} : Bool},
  eq: {0n == Nat.mul(n, 1n) : Nat}) -> Empty:
  match n:
    case 0n:
      %pos : discriminate(_)
      Unit{}
    case 1n+p:
      %eq : discriminate(Nat.is_lt(0n, _))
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

# Every encoding has one tile: other areas are empty at every cost.
def wrong_size(-a: Nat, -n: Nat, -c: Nat, bad: one_tile(a) -> Empty, witness: possible(a, n, c)) -> Empty:
  (x, pos, placement, production, area, cost) = witness
  bad(%Equal.sym(Nat, a, Nat.mul(one(x), one(x)), area) : one_tile(_); Unit{})

def no_copies(-a: Nat, -c: Nat, witness: possible(a, 0n, c)) -> Empty:
  (x, pos, placement, production, area, cost) = witness
  %pos : discriminate(_)
  Unit{}

def no_cost(witness: possible(1n, 1n, 0n)) -> Empty:
  (x, pos, placement, production, area, cost) = witness
  nonzero(1n, pos, cost)

def area_one(n: Nat) -> Probe.area_decision(c => possible(1n, n, c)):
  match n:
    case 0n:
      Some{Inl{c => p => no_copies(1n, c, p)}}
    case 1n+k:
      Some{Inr{3n}}

def area(a: Nat, n: Nat) -> Probe.area_decision(c => possible(a, n, c)):
  match a:
    case 0n:
      Some{Inl{c => p => wrong_size(0n, n, c, t => t, p)}}
    case 1n+b:
      match b:
        case 0n:
          area_one(n)
        case 1n+k:
          Some{Inl{c => p => wrong_size(2n+k, n, c, t => t, p)}}

# One copy of [42] costs exactly one item. Larger cells time out.
def cost_one(n: Nat, c: Nat) -> Probe.decision(possible(1n, n, c)):
  match n:
    case 0n:
      None{}
    case 1n+m:
      match m:
        case 0n:
          match c:
            case 0n:
              Some{Inr{no_cost}}
            case 1n+d:
              match d:
                case 0n:
                  Some{Inl{([42], {==}, (Unit{}, {==}), Unit{}, {==}, {==})}}
                case 1n+k:
                  None{}
        case 1n+j:
          None{}

def cost(a: Nat, n: Nat, c: Nat) -> Probe.decision(possible(a, n, c)):
  match a:
    case 0n:
      None{}
    case 1n+p:
      match p:
        case 0n:
          cost_one(n, c)
        case 1n+k:
          None{}

def reply(-e: Maybe<Search.minimum(possible)>,
  result: &x:Serving.Response ->
    Serving.safe(Unit, Unit{}, y => Opt.legal(valid, one, one, y), runs, one, one, one, x) &
    {Delivery.exported(x) == Delivery.present(Search.minimum(possible), e) : Bool}
) -> Serving.Response:
  (x, proof) = result
  x

def answer(evidence: Maybe<Search.minimum(possible)>) -> Serving.Response:
  reply(evidence, Delivery.generate(Unit, Unit{}, valid, runs, one, one, one, evidence))

# The box 0..1 by 0..1 holds the answer, and its span, 1, fits the box.
def delivers() -> {answer(Probe.solve(~possible, ~area, ~cost, 1n)) == Serving.Blueprint{[42], 1n} : Serving.Response}:
  {==}

# The box 0..0 by 0..0 holds nothing: no answer.
def withholds() -> {answer(Probe.solve(~possible, ~area, ~cost, 0n)) == Serving.Withheld{} : Serving.Response}:
  {==}

# An unresolved cell cannot be skipped to take a witness elsewhere.
def unknown_area(a: Nat, n: Nat) -> Probe.area_decision(c => possible(a, n, c)):
  match a:
    case 0n:
      None{}
    case 1n+p:
      area(1n+p, n)

def unknown_cost(a: Nat, n: Nat, c: Nat) -> Probe.decision(possible(a, n, c)):
  match c:
    case 0n:
      None{}
    case 1n+p:
      cost(a, n, 1n+p)

def area_gap() -> {answer(Probe.solve(~possible, ~unknown_area, ~cost, 1n)) == Serving.Withheld{} : Serving.Response}:
  {==}

def cost_gap() -> {answer(Probe.solve(~possible, ~area, ~unknown_cost, 1n)) == Serving.Withheld{} : Serving.Response}:
  {==}

def short_one(n: Nat) -> Probe.area_decision(c => possible(1n, n, c)):
  match n:
    case 0n:
      area_one(0n)
    case 1n+k:
      Some{Inr{0n}}

def short_budget(a: Nat, n: Nat) -> Probe.area_decision(c => possible(a, n, c)):
  match a:
    case 0n:
      area(0n, n)
    case 1n+p:
      match p:
        case 0n:
          short_one(n)
        case 1n+k:
          area(2n+k, n)

def cost_limit() -> {answer(Probe.solve(~possible, ~short_budget, ~cost, 1n)) == Serving.Withheld{} : Serving.Response}:
  {==}
