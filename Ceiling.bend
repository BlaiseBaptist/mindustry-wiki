import Base
import ./Inventory.bend as I
import ./Optimize.bend as Opt
import ./Generate.bend as G
import ./Probe.bend as Probe
import ./Objective.bend as Objective

# The cost ceilings that Laws.generate needs, from one fact about the model:
# a legal schematic costs at most `price` items per tile of its rectangle.
# Blocks never overlap and each occupies at least one tile, so the most
# expensive allowed block per footprint tile is such a price.
def priced(-placed: +List<U32> -> Type, -w: +List<U32> -> Nat, -h: +List<U32> -> Nat,
  -items: +List<U32> -> Nat, -price: Nat) -> Type:
  @x:+List<U32> -> Opt.legal(placed, w, h, x) ->
    I.covers(items(x), Nat.mul(Nat.mul(w(x), h(x)), price))

def add_assoc(a: Nat, -b: Nat, -c: Nat) ->
    {Nat.add(Nat.add(a, b), c) == Nat.add(a, Nat.add(b, c)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(Nat.add(p, b), c),
        Nat.add(p, Nat.add(b, c)), add_assoc(p, b, c))

def distrib(t: Nat, -u: Nat, +price: Nat) ->
    {Nat.mul(Nat.add(t, u), price) == Nat.add(Nat.mul(t, price), Nat.mul(u, price)) : Nat}:
  match t:
    case 0n:
      {==}
    case 1n+q:
      Equal.trans(Nat, Nat.add(price, Nat.mul(Nat.add(q, u), price)),
        Nat.add(price, Nat.add(Nat.mul(q, price), Nat.mul(u, price))),
        Nat.add(Nat.add(price, Nat.mul(q, price)), Nat.mul(u, price)),
        Equal.cong(Nat, Nat, n => Nat.add(price, n), Nat.mul(Nat.add(q, u), price),
          Nat.add(Nat.mul(q, price), Nat.mul(u, price)), distrib(q, u, price)),
        Equal.sym(Nat, Nat.add(Nat.add(price, Nat.mul(q, price)), Nat.mul(u, price)),
          Nat.add(price, Nat.add(Nat.mul(q, price), Nat.mul(u, price))),
          add_assoc(price, Nat.mul(q, price), Nat.mul(u, price))))

# n copies cost at most the price of all their tiles.
def scale(n: Nat, +t: Nat, +price: Nat, +r: Nat, +one: I.covers(r, Nat.mul(t, price))) ->
    I.covers(Nat.mul(n, r), Nat.mul(Nat.mul(n, t), price)):
  match n:
    case 0n:
      Unit{}
    case 1n++p:
      %Equal.sym(Nat, Nat.mul(Nat.add(t, Nat.mul(p, t)), price),
        Nat.add(Nat.mul(t, price), Nat.mul(Nat.mul(p, t), price)),
        distrib(t, Nat.mul(p, t), price)) : I.covers(Nat.add(r, Nat.mul(p, r)), _)
      I.combine(r, Nat.mul(t, price), Nat.mul(p, r), Nat.mul(Nat.mul(p, t), price),
        one, scale(p, t, price, r, one))

# Every feasible deployment of n copies of a tiles costs at most n * a * price.
def bound(~placed: +List<U32> -> Type, ~w: +List<U32> -> Nat, ~h: +List<U32> -> Nat,
  ~items: +List<U32> -> Nat, ~price: Nat, ~per_tile: priced(placed, w, h, items, price),
  -R: Data, -r: R, -serves: R -> +List<U32> -> Nat -> Type,
  -a: Nat, +n: Nat, -c: Nat, witness: Opt.feasible(R, r, placed, serves, w, h, items, a, n, c)) ->
    I.covers(c, Nat.mul(Nat.mul(n, a), price)):
  (+x, pos, legal, runs, size, cost) = witness
  %Equal.sym(Nat, a, Nat.mul(w(x), h(x)), size) : I.covers(c, Nat.mul(Nat.mul(n, _), price))
  %Equal.sym(Nat, c, Nat.mul(n, items(x)), cost) : I.covers(_, Nat.mul(Nat.mul(n, Nat.mul(w(x), h(x))), price))
  scale(n, Nat.mul(w(x), h(x)), price, items(x), per_tile(x, legal))

# An upper bound on every feasible cost is an inclusive Generate.ceiling.
def below(-Q: Nat -> Type, limit: Nat, upper: @c:Nat -> Q(c) -> I.covers(c, limit)) ->
    G.ceiling(limit, Q):
  match limit:
    case 0n:
      c => q => upper(1n+c, q)
    case 1n+k:
      below(c => Q(1n+c), k, c => q => upper(1n+c, q))

def feasible(-R: Data, -r: R, -placed: +List<U32> -> Type, -serves: R -> +List<U32> -> Nat -> Type,
  -w: +List<U32> -> Nat, -h: +List<U32> -> Nat, -items: +List<U32> -> Nat) -> Nat -> Nat -> Nat -> Type:
  a => n => c => Opt.feasible(R, r, placed, serves, w, h, items, a, n, c)

def cap(~placed: +List<U32> -> Type, ~w: +List<U32> -> Nat, ~h: +List<U32> -> Nat,
  ~items: +List<U32> -> Nat, ~price: Nat, ~per_tile: priced(placed, w, h, items, price),
  -R: Data, -r: R, -serves: R -> +List<U32> -> Nat -> Type, +a: Nat, +n: Nat) ->
    G.bounds(feasible(R, r, placed, serves, w, h, items), a, n):
  (Nat.mul(Nat.mul(n, a), price),
   below(c => Opt.feasible(R, r, placed, serves, w, h, items, a, n, Probe.index(c, 0n)),
     Nat.mul(Nat.mul(n, a), price),
     +c => q => bound(~placed, ~w, ~h, ~items, ~price, ~per_tile, R, r, serves, a, n, c,
       %Probe.identity(c) : Opt.feasible(R, r, placed, serves, w, h, items, a, n, _); q)))

def column(~placed: +List<U32> -> Type, ~w: +List<U32> -> Nat, ~h: +List<U32> -> Nat,
  ~items: +List<U32> -> Nat, ~price: Nat, ~per_tile: priced(placed, w, h, items, price),
  -R: Data, -r: R, -serves: R -> +List<U32> -> Nat -> Type, k: Nat, +a: Nat) ->
    G.ceilings(k, feasible(R, r, placed, serves, w, h, items), a):
  match k:
    case 0n:
      cap(~placed, ~w, ~h, ~items, ~price, ~per_tile, R, r, serves, a, 0n)
    case 1n++j:
      (cap(~placed, ~w, ~h, ~items, ~price, ~per_tile, R, r, serves, a, 1n+j),
       column(~placed, ~w, ~h, ~items, ~price, ~per_tile, R, r, serves, j, a))

def grid(~placed: +List<U32> -> Type, ~w: +List<U32> -> Nat, ~h: +List<U32> -> Nat,
  ~items: +List<U32> -> Nat, ~price: Nat, ~per_tile: priced(placed, w, h, items, price),
  -R: Data, -r: R, -serves: R -> +List<U32> -> Nat -> Type, kb: Nat, +km: Nat) ->
    G.limits(kb, km, feasible(R, r, placed, serves, w, h, items)):
  match kb:
    case 0n:
      column(~placed, ~w, ~h, ~items, ~price, ~per_tile, R, r, serves, km, 0n)
    case 1n++i:
      (column(~placed, ~w, ~h, ~items, ~price, ~per_tile, R, r, serves, km, 1n+i),
       grid(~placed, ~w, ~h, ~items, ~price, ~per_tile, R, r, serves, i, km))

# The `caps` argument of Laws.generate for a seed of n copies of a tiles.
# The model, its price and the price proof are templates: fixed at compile time.
def caps(~placed: +List<U32> -> Type, ~w: +List<U32> -> Nat, ~h: +List<U32> -> Nat,
  ~items: +List<U32> -> Nat, ~price: Nat, ~per_tile: priced(placed, w, h, items, price),
  -R: Data, -r: R, -serves: R -> +List<U32> -> Nat -> Type, +a: Nat, +n: Nat) ->
    G.limits(Objective.span(a, n), Objective.span(a, n), feasible(R, r, placed, serves, w, h, items)):
  grid(~placed, ~w, ~h, ~items, ~price, ~per_tile, R, r, serves, Objective.span(a, n), Objective.span(a, n))
