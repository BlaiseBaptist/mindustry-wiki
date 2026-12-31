import Base
import ./Arith.bend as A
import ./Machine.bend as M

# A link between two power networks makes them one. The game then gives every block
# min(1, made / used) of the power it asks for (PowerGraph.distributePower, v160.9),
# and a maker with a part of its power works that much slower. GenBlocks only knows
# full power or none: a design is judged as if its network makes enough. So the link
# of a neighbour does no harm exactly if the joined network makes enough, which is
# said here, in any unit of power. Batteries only put a shortage off.

# A network that makes and uses this much gives full power.
def enough(made: Nat, used: Nat) -> Bool:
  Nat.is_le(used, made)

# Two networks with enough have enough together.
law both_enough:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for +d: Nat
  for +x: M.Yes(enough(a, b))
  for +y: M.Yes(enough(c, d))
  M.Yes(enough(Nat.add(a, c), Nat.add(b, d)))

def both_enough(a, b, c, d, x, y):
  A.add_le_add(b, a, d, c, x, y)

def le_cancel(c: Nat, +a: Nat, +b: Nat) -> {Nat.is_le(Nat.add(c, a), Nat.add(c, b)) == Nat.is_le(a, b) : Bool}:
  match c:
    case 0n:
      {==}
    case 1n+k:
      le_cancel(k, a, b)

# The print's network uses n and has s to spare; the other makes m and lacks d.
# Together they have enough exactly if what lacks is no more than what is spare.
law spare_covers:
  for +n: Nat
  for +s: Nat
  for +m: Nat
  for +d: Nat
  {enough(Nat.add(Nat.add(n, s), m), Nat.add(n, Nat.add(m, d))) == Nat.is_le(d, s) : Bool}

def spare_covers(n, s, m, d):
  %Equal.sym(Nat, Nat.add(Nat.add(n, s), m), Nat.add(n, Nat.add(s, m)), A.add_assoc(n, s, m)) : {Nat.is_le(Nat.add(n, Nat.add(m, d)), _) == Nat.is_le(d, s) : Bool}
  %Equal.sym(Bool, Nat.is_le(Nat.add(n, Nat.add(m, d)), Nat.add(n, Nat.add(s, m))), Nat.is_le(Nat.add(m, d), Nat.add(s, m)), le_cancel(n, Nat.add(m, d), Nat.add(s, m))) : {_ == Nat.is_le(d, s) : Bool}
  %A.add_comm(m, s) : {Nat.is_le(Nat.add(m, d), _) == Nat.is_le(d, s) : Bool}
  le_cancel(m, d, s)
