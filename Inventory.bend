import Base

# Constructive required <= actual: cancel one unit from both sides until
# the requirement is met (Unit) or the supply is exhausted (Empty).
def covers(required: Nat, actual: Nat) -> Data:
  match required:
    case 0n:
      Unit
    case 1n+r:
      match actual:
        case 0n:
          Empty
        case 1n+a:
          covers(r, a)

def grow(r: Nat, a: Nat, x: covers(r, a)) -> covers(r, 1n+a):
  match r:
    case 0n:
      Unit{}
    case 1n+t:
      match a:
        case 0n:
          match x:
        case 1n+p:
          grow(t, p, x)

def prepend(+r: Nat, a: Nat, +b: Nat, y: covers(r, b)) -> covers(r, Nat.add(a, b)):
  match a:
    case 0n:
      y
    case 1n++p:
      grow(r, Nat.add(p, b), prepend(r, p, b, y))

def combine(r: Nat, a: Nat, s: Nat, b: Nat, x: covers(r, a), y: covers(s, b)) ->
    covers(Nat.add(r, s), Nat.add(a, b)):
  match r:
    case 0n:
      prepend(s, a, b, y)
    case 1n+t:
      match a:
        case 0n:
          match x:
        case 1n+p:
          combine(t, p, s, b, x, y)

def base(n: Nat, extra: Nat) -> covers(n, Nat.add(n, extra)):
  match n:
    case 0n:
      Unit{}
    case 1n+p:
      base(p, extra)

def one(n: Nat, +price: Nat, ok: covers(1n, n)) -> covers(price, Nat.mul(n, price)):
  match n:
    case 0n:
      match ok:
    case 1n+p:
      base(price, Nat.mul(p, price))

def lift(-t: Nat, -p: Nat, e: (&d:Nat -> {Nat.add(t, d) == p : Nat})) ->
    (&d:Nat -> {Nat.add(1n+t, d) == 1n+p : Nat}):
  (d, eq) = e
  (d, Equal.cong(Nat, Nat, n => 1n+n, Nat.add(t, d), p, eq))

def slack(r: Nat, a: Nat, x: covers(r, a)) -> (&d:Nat -> {Nat.add(r, d) == a : Nat}):
  match r:
    case 0n:
      (a, {==})
    case 1n+t:
      match a:
        case 0n:
          match x:
        case 1n+p:
          lift(t, p, slack(t, p, x))

# s smelters, n nodes, b belts. Each belt costs one base unit of
# either space or material. Extra is vacant space or upgrade materials.
def total(s: Nat, n: Nat, b: Nat, extra: Nat, machine: Nat, node: Nat) -> Nat:
  Nat.add(Nat.mul(s, machine), Nat.add(Nat.mul(n, node), Nat.add(extra, b)))

def resources(+s: Nat, +n: Nat, +b: Nat, +extra: Nat, +machine: Nat, +node: Nat,
  works: covers(1n, s), grid: covers(1n, n), ports: covers(3n, b)) ->
    covers(Nat.add(machine, Nat.add(node, 3n)), total(s, n, b, extra, machine, node)):
  combine(machine, Nat.mul(s, machine), Nat.add(node, 3n),
    Nat.add(Nat.mul(n, node), Nat.add(extra, b)), one(s, machine, works),
    combine(node, Nat.mul(n, node), 3n, Nat.add(extra, b),
      one(n, node, grid), prepend(3n, extra, b, ports)))
