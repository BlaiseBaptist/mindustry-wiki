import Base
import ../../Inventory.bend as I
import ../../model/Cycle.bend as Cycle

# One warm-up tick, then two items every third tick: exactly 2/3 per tick.
type Phase is Data:
  Cold{}
  Load{}
  Craft{}
  Drop{}

def tick(s: Phase) -> Phase:
  match s:
    case Cold{}:
      Load{}
    case Load{}:
      Craft{}
    case Craft{}:
      Drop{}
    case Drop{}:
      Load{}

def drops(s: Phase) -> Nat:
  match s:
    case Cold{}:
      0n
    case Load{}:
      0n
    case Craft{}:
      0n
    case Drop{}:
      2n

def holds(-P: Type, d: P | (P -> Empty)) -> Bool:
  match d:
    case Inl{yes}:
      True{}
    case Inr{no}:
      False{}

def rate(num: Nat, den: Nat) -> Bool:
  holds(Cycle.sustained(~Phase, ~tick, ~drops, num, den, Cold{}),
    Cycle.decide_rate(~Phase, ~tick, ~drops, num, den, 1n, 3n, Cold{}, Unit{}, {==}))

# The same machine through a later, doubled cycle.
def rate_again(num: Nat, den: Nat) -> Bool:
  holds(Cycle.sustained(~Phase, ~tick, ~drops, num, den, Cold{}),
    Cycle.decide_rate(~Phase, ~tick, ~drops, num, den, 2n, 6n, Cold{}, Unit{}, {==}))

def budget(num: Nat, den: Nat) -> Bool:
  holds(Cycle.bounded(~Phase, ~tick, ~drops, num, den, Cold{}),
    Cycle.decide_budget(~Phase, ~tick, ~drops, num, den, 1n, 3n, Cold{}, Unit{}, {==}))

def state() -> {Cycle.run(~Phase, ~tick, 6n, Cold{}) == Drop{} : Phase}:
  {==}

def total() -> {Cycle.made(~Phase, ~tick, ~drops, 7n, Cold{}) == 4n : Nat}:
  {==}

def exact() -> {rate(2n, 3n) == True{} : Bool}:
  {==}

def slower() -> {rate(5n, 8n) == True{} : Bool}:
  {==}

def faster() -> {rate(3n, 4n) == False{} : Bool}:
  {==}

def same_exact() -> {rate_again(2n, 3n) == True{} : Bool}:
  {==}

def same_faster() -> {rate_again(3n, 4n) == False{} : Bool}:
  {==}

def in_budget() -> {budget(2n, 3n) == True{} : Bool}:
  {==}

def over_budget() -> {budget(5n, 8n) == False{} : Bool}:
  {==}

# A refuted rate is refuted for the definition itself, not just for the test.
def never(claim: Cycle.sustained(~Phase, ~tick, ~drops, 3n, 4n, Cold{})) -> Empty:
  Cycle.misses_rate(~Phase, ~tick, ~drops, 3n, 4n, 1n, 3n, Cold{}, {==}, Unit{}, claim)

# A thousand ticks in, from the cycle alone.
def far() -> {Cycle.made(~Phase, ~tick, ~drops, Nat.add(1n, Nat.mul(333n, 3n)), Cold{}) == 666n : Nat}:
  Cycle.made_cycle(~Phase, ~tick, ~drops, 1n, 3n, Cold{}, {==}, 333n)
