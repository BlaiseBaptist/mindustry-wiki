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

def possible(a: Nat, c: Nat) -> Type:
  Opt.feasible(Unit, Unit{}, valid, runs, one, one, one, a, c)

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

def no_area(-c: Nat, witness: possible(0n, c)) -> Empty:
  (x, n, pos, placement, production, area, cost) = witness
  nonzero(n, pos, area)

def no_cost(witness: possible(1n, 0n)) -> Empty:
  (x, n, pos, placement, production, area, cost) = witness
  nonzero(n, pos, cost)

def area(a: Nat) -> Probe.area_decision(c => possible(a, c)):
  match a:
    case 0n:
      Some{Inl{c => p => no_area(c, p)}}
    case 1n+p:
      Some{Inr{3n}}

def cost(a: Nat, c: Nat) -> Probe.decision(possible(a, c)):
  match a:
    case 0n:
      None{}
    case 1n+p:
      match p:
        case 0n:
          match c:
            case 0n:
              Some{Inr{no_cost}}
            case 1n+d:
              match d:
                case 0n:
                  Some{Inl{([42], 1n, {==}, (Unit{}, {==}), Unit{}, {==}, {==})}}
                case 1n+k:
                  None{}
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

def delivers() -> {answer(Probe.solve(~possible, ~area, ~cost, 3n)) == Serving.Blueprint{[42], 1n} : Serving.Response}:
  {==}

def withholds() -> {answer(Probe.solve(~possible, ~area, ~cost, 0n)) == Serving.Withheld{} : Serving.Response}:
  {==}

# An unresolved smaller score cannot be skipped to take a later witness.
def unknown_area(a: Nat) -> Probe.area_decision(c => possible(a, c)):
  match a:
    case 0n:
      None{}
    case 1n+p:
      Some{Inr{3n}}

def unknown_cost(a: Nat, c: Nat) -> Probe.decision(possible(a, c)):
  match c:
    case 0n:
      None{}
    case 1n+p:
      cost(a, 1n+p)

def area_gap() -> {answer(Probe.solve(~possible, ~unknown_area, ~cost, 3n)) == Serving.Withheld{} : Serving.Response}:
  {==}

def cost_gap() -> {answer(Probe.solve(~possible, ~area, ~unknown_cost, 3n)) == Serving.Withheld{} : Serving.Response}:
  {==}

def short_budget(a: Nat) -> Probe.area_decision(c => possible(a, c)):
  match a:
    case 0n:
      Some{Inl{c => p => no_area(c, p)}}
    case 1n+p:
      Some{Inr{0n}}

def cost_limit() -> {answer(Probe.solve(~possible, ~short_budget, ~cost, 3n)) == Serving.Withheld{} : Serving.Response}:
  {==}
