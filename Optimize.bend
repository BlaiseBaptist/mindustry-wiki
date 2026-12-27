import Base
import ./Objective.bend as Laws
import ./Search.bend as Search

# The fixed model supplies placement and service for arbitrary byte strings.
# Empty rectangles are not legal schematics, including for rivals.
def legal(-placed: +List<U32> -> Type, -w: +List<U32> -> Nat, -h: +List<U32> -> Nat,
  -x: +List<U32>) -> Type:
  placed(x) & {Nat.is_lt(0n, Nat.mul(w(x), h(x))) == True{} : Bool}

# Do not replace this existential with membership in a generator's catalogue.
# a is the area of one copy, n the copy count and c the total cost.
def feasible(
  -R: Data, -r: R, -placed: +List<U32> -> Type, -serves: R -> +List<U32> -> Nat -> Type,
  -w: +List<U32> -> Nat, -h: +List<U32> -> Nat, -items: +List<U32> -> Nat,
  -a: Nat, -n: Nat, -c: Nat
) -> Type:
  &x:+List<U32> ->
    {Nat.is_lt(0n, n) == True{} : Bool} &
    legal(placed, w, h, x) & serves(r, x, n) &
    {a == Nat.mul(w(x), h(x)) : Nat} &
    {c == Nat.mul(n, items(x)) : Nat}

def against(
  -R: Data, -r: R, -placed: +List<U32> -> Type, -serves: R -> +List<U32> -> Nat -> Type,
  w: +List<U32> -> Nat, h: +List<U32> -> Nat, items: +List<U32> -> Nat,
  -a: Nat, -n: Nat, -c: Nat,
  best: @b:Nat -> @m:Nat -> @d:Nat -> {Nat.is_lt(0n, b) == True{} : Bool} ->
    {Nat.is_lt(0n, m) == True{} : Bool} ->
    feasible(R, r, placed, serves, w, h, items, b, m, d) -> Laws.no_worse(a, n, c, b, m, d),
  +x: +List<U32>, +k: Nat, +pos: {Nat.is_lt(0n, k) == True{} : Bool},
  valid: legal(placed, w, h, x), runs: serves(r, x, k)
) -> Laws.no_worse(a, n, c, Nat.mul(w(x), h(x)), k, Nat.mul(k, items(x))):
  (placed_ok, +nonempty) = valid
  best(Nat.mul(w(x), h(x)), k, Nat.mul(k, items(x)), nonempty, pos,
    (x, pos, (placed_ok, nonempty), runs, {==}, {==}))

def result(
  -R: Data, -r: R, -placed: +List<U32> -> Type, -serves: R -> +List<U32> -> Nat -> Type,
  -w: +List<U32> -> Nat, -h: +List<U32> -> Nat, -items: +List<U32> -> Nat
) -> Type:
  &x:+List<U32> -> &n:Nat ->
    Laws.is_minimal(R, r, y => legal(placed, w, h, y), serves, w, h, items, x, n)

def twice(-A: Data, -B: Type, +value: A, use: A -> A -> B) -> B:
  use(value, value)

def certify(
  -R: Data, -r: R, -placed: +List<U32> -> Type, -serves: R -> +List<U32> -> Nat -> Type,
  w: +List<U32> -> Nat, h: +List<U32> -> Nat, items: +List<U32> -> Nat,
  solution: Search.minimum(a => n => c => feasible(R, r, placed, serves, w, h, items, a, n, c))
) -> result(R, r, placed, serves, w, h, items):
  (a, n, c, (x, pos, (placed_ok, nonempty), runs, area, cost), best) = solution
  twice({Nat.is_lt(0n, Nat.mul(w(x), h(x))) == True{} : Bool},
    result(R, r, placed, serves, w, h, items), nonempty, first => second =>
    (x, n, pos, (placed_ok, first), runs, second,
    y => k => pk => ok => works =>
      %area : Laws.no_worse(_, n, Nat.mul(n, items(x)), Nat.mul(w(y), h(y)), k, Nat.mul(k, items(y)))
      %cost : Laws.no_worse(a, n, _, Nat.mul(w(y), h(y)), k, Nat.mul(k, items(y)))
      against(R, r, placed, serves, w, h, items, a, n, c, best, y, k, pk, ok, works)))
