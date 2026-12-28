import Base
import ../../Inventory.bend as I
import ../../model/Arith.bend as A
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

# One warm-up tick, then a loop of three: load a coal, load two sand, drop a
# silicon. Per copy that is 20 silicon, 20 coal and 40 sand per second.
type Phase is Data:
  Cold{}
  Coal{}
  Sand{}
  Drop{}

def tick(s: Phase) -> Phase:
  match s:
    case Cold{}:
      Coal{}
    case Coal{}:
      Sand{}
    case Sand{}:
      Drop{}
    case Drop{}:
      Coal{}

def silicon(s: Phase) -> Nat:
  match s:
    case Drop{}:
      1n
    case _:
      0n

def coal(s: Phase) -> Nat:
  match s:
    case Coal{}:
      1n
    case _:
      0n

def sand(s: Phase) -> Nat:
  match s:
    case Sand{}:
      2n
    case _:
      0n

def beat(+s: Phase) -> V.Tally<Phase>:
  V.Tally{silicon(s), coal(s), sand(s), tick(s)}

def code(s: Phase) -> Nat:
  match s:
    case Cold{}:
      0n
    case Coal{}:
      1n
    case Sand{}:
      2n
    case Drop{}:
      3n

def decode(n: Nat) -> Phase:
  match n:
    case 0n:
      Cold{}
    case 1n:
      Coal{}
    case 2n:
      Sand{}
    case 3n+m:
      Drop{}

def back(s: Phase) -> {decode(code(s)) == s : Phase}:
  match s:
    case Cold{}:
      {==}
    case Coal{}:
      {==}
    case Sand{}:
      {==}
    case Drop{}:
      {==}

def coded(e: Unit, s: Phase, ok: Unit) -> I.covers(1n+code(s), 4n):
  match s:
    case Cold{}:
      Unit{}
    case Coal{}:
      Unit{}
    case Sand{}:
      Unit{}
    case Drop{}:
      Unit{}

def same_code(+x: Phase, +y: Phase, e: {code(x) == code(y) : Nat}) -> {x == y : Phase}:
  %back(x) : {_ == y : Phase}
  %back(y) : {decode(code(x)) == _ : Phase}
  Equal.cong(Nat, Phase, n => decode(n), code(x), code(y), e)

def eq(x: Phase, y: Phase) -> Bool:
  Nat.is_eq(code(x), code(y))

def sound(+x: Phase, +y: Phase, e: {eq(x, y) == True{} : Bool}) -> {x == y : Phase}:
  same_code(x, y, A.eq_of_is_eq(code(x), code(y), e))

def complete(+x: Phase, y: Phase, e: {x == y : Phase}) -> {eq(x, y) == True{} : Bool}:
  %e : {eq(x, _) == True{} : Bool}
  A.is_eq_refl(code(x))

def serves(r: R.Request, n: Nat) -> Type:
  V.serves(~Phase, ~tick, ~silicon, ~coal, ~sand, r, Cold{}, n)

def decide(r: R.Request, +n: Nat) -> serves(r, n) | (serves(r, n) -> Empty):
  V.decide(~Phase, ~tick, ~silicon, ~coal, ~sand, ~(+s => beat(s)), ~(s => {==}),
    ~eq, ~(+x => +y => e => sound(x, y, e)), ~(+x => y => e => complete(x, y, e)),
    ~Unit, ~(e => s => code(s)), ~(e => s => Unit), ~(e => 4n), ~(e => s => ok => Unit{}), ~(e => s => ok => coded(e, s, ok)),
    ~(e => +x => +y => a => b => same => same_code(x, y, same)), ~(e => 2n), ~(e => Unit{}),
    Unit{}, r, Cold{}, n, Unit{})

def check(+r: R.Request, +n: Nat) -> Bool:
  V.verdict(serves(r, n), decide(r, n))

# Whole items per second.
def ask(w: Nat, c: Nat, s: Nat) -> R.Request:
  R.Request{R.Rate{w, 0n}, R.Rate{c, 0n}, R.Rate{s, 0n}}

# Exactly the machine's rates: the lost warm-up tick is forgiven.
def exact() -> {check(ask(20n, 20n, 40n), 1n) == True{} : Bool}:
  {==}

def too_fast() -> {check(ask(21n, 20n, 40n), 1n) == False{} : Bool}:
  {==}

# 20.1 per second: a small shortfall is still a shortfall.
def just_too_fast() -> {check(R.Request{R.Rate{201n, 9n}, R.Rate{20n, 0n}, R.Rate{40n, 0n}}, 1n) ==
    False{} : Bool}:
  {==}

def coal_short() -> {check(ask(20n, 19n, 40n), 1n) == False{} : Bool}:
  {==}

def sand_short() -> {check(ask(20n, 20n, 39n), 1n) == False{} : Bool}:
  {==}

# One copy is too slow, two are enough, three overdraw the budget.
def one_copy() -> {check(ask(40n, 40n, 80n), 1n) == False{} : Bool}:
  {==}

def two_copies() -> {check(ask(40n, 40n, 80n), 2n) == True{} : Bool}:
  {==}

def three_copies() -> {check(ask(40n, 40n, 80n), 3n) == False{} : Bool}:
  {==}

def no_copies() -> {check(ask(1n, 40n, 80n), 0n) == False{} : Bool}:
  {==}

# The specification really counts every copy: 2 copies, 7 ticks.
def counted() -> {V.fleet_made(~Phase, ~tick, ~silicon, 7n, V.copies(Phase, 2n, Cold{})) == 4n : Nat}:
  {==}

# 20 written as 200/10.
def rewritten() -> {check(R.Request{R.Rate{200n, 9n}, R.Rate{20n, 0n}, R.Rate{40n, 0n}}, 1n) ==
    check(ask(20n, 20n, 40n), 1n) : Bool}:
  V.same_verdict(~Phase, ~tick, ~silicon, ~coal, ~sand,
    R.Request{R.Rate{200n, 9n}, R.Rate{20n, 0n}, R.Rate{40n, 0n}}, ask(20n, 20n, 40n), Cold{}, 1n,
    ({==}, ({==}, {==})), decide(R.Request{R.Rate{200n, 9n}, R.Rate{20n, 0n}, R.Rate{40n, 0n}}, 1n),
    decide(ask(20n, 20n, 40n), 1n))

# Any proof for 20 per second also serves 15 with larger budgets.
def easier(claim: serves(ask(20n, 20n, 40n), 1n)) -> serves(ask(15n, 25n, 40n), 1n):
  V.serves_easier(~Phase, ~tick, ~silicon, ~coal, ~sand, ask(20n, 20n, 40n), ask(15n, 25n, 40n),
    Cold{}, 1n, ({==}, ({==}, {==})), claim)
