import Base
import ./Objective.bend as Laws
import ./Search.bend as Search

# The fixed model supplies placement and service for arbitrary byte strings.
# Empty rectangles are not legal schematics, including for rivals.
def legal(-placed: +List<U32> -> Type, -w: +List<U32> -> Nat, -h: +List<U32> -> Nat,
  -x: +List<U32>) -> Type:
  placed(x) & {Nat.is_lt(0n, Nat.mul(w(x), h(x))) == True{} : Bool}

# Do not replace this existential with membership in a generator's catalogue.
# In particular a refutation must rule out every positive copy count.
def feasible(
  -R: Data, -r: R, -placed: +List<U32> -> Type, -serves: R -> +List<U32> -> Nat -> Type,
  -w: +List<U32> -> Nat, -h: +List<U32> -> Nat, -items: +List<U32> -> Nat,
  -a: Nat, -c: Nat
) -> Type:
  &x:+List<U32> -> &n:Nat ->
    {Nat.is_lt(0n, n) == True{} : Bool} &
    legal(placed, w, h, x) & serves(r, x, n) &
    {a == Nat.mul(n, Nat.mul(w(x), h(x))) : Nat} &
    {c == Nat.mul(n, items(x)) : Nat}

def against(
  -R: Data, -r: R, -placed: +List<U32> -> Type, -serves: R -> +List<U32> -> Nat -> Type,
  w: +List<U32> -> Nat, h: +List<U32> -> Nat, items: +List<U32> -> Nat,
  -a: Nat, -c: Nat,
  best: @b:Nat -> @d:Nat -> feasible(R, r, placed, serves, w, h, items, b, d) -> Laws.no_worse(a, c, b, d),
  +x: +List<U32>, +n: Nat, pos: {Nat.is_lt(0n, n) == True{} : Bool},
  valid: legal(placed, w, h, x), runs: serves(r, x, n)
) -> Laws.no_worse(a, c, Nat.mul(n, Nat.mul(w(x), h(x))), Nat.mul(n, items(x))):
  best(Nat.mul(n, Nat.mul(w(x), h(x))), Nat.mul(n, items(x)),
    (x, n, pos, valid, runs, {==}, {==}))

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
  solution: Search.minimum(a => c => feasible(R, r, placed, serves, w, h, items, a, c))
) -> result(R, r, placed, serves, w, h, items):
  (a, c, (x, n, pos, (placed_ok, nonempty), runs, area, cost), best) = solution
  twice({Nat.is_lt(0n, Nat.mul(w(x), h(x))) == True{} : Bool},
    result(R, r, placed, serves, w, h, items), nonempty, first => second =>
    (x, n, pos, (placed_ok, first), runs, second,
    y => k => pk => ok => works =>
      %area : Laws.no_worse(_, Nat.mul(n, items(x)), Nat.mul(k, Nat.mul(w(y), h(y))), Nat.mul(k, items(y)))
      %cost : Laws.no_worse(a, _, Nat.mul(k, Nat.mul(w(y), h(y))), Nat.mul(k, items(y)))
      against(R, r, placed, serves, w, h, items, a, c, best, y, k, pk, ok, works)))
