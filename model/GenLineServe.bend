import Base
import ./Arith.bend as A
import ./GenLinePay.bend as Pa
import ./Machine.bend as M
import ./Timing.bend as T

# A block v of a line whose targets are hungry (explore/genlines/README.md, (c) and (d)). Arithmetic only.
#
#   k     what the makers use in a tick, and the fall of a debt        q     an item
#   e     v's debt: q more for an item that comes in, k less a tick, never under 0
#   held  items in v        d     the largest debt among the targets
#   late  k times the ticks after which an item of v is due: its way through, and v's lag

def Serves(+q: Nat, +late: Nat, +e: Nat, +held: Nat, +d: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(q, held), d), Nat.add(e, late))

# ---- What came in lately ----

# The items that v holds came in within the last a ticks: its debt still has them.
def Fresh(+k: Nat, +q: Nat, +e: Nat, +held: Nat, +a: Nat) -> Data:
  T.Le(Nat.mul(q, held), Nat.add(e, Nat.mul(k, a)))

law fresh_tick:
  for +k: Nat
  for +q: Nat
  for +e: Nat
  for +held: Nat
  for +a: Nat
  for +h: Fresh(k, q, e, held, a)
  Fresh(k, q, Pa.fall(k, 0n, e), held, 1n+a)

def fresh_tick(k, q, e, held, a, h):
  %Equal.sym(Nat, Nat.mul(k, 1n+a), Nat.add(k, Nat.mul(k, a)), A.mul_succ(k, a)) : T.Le(Nat.mul(q, held), Nat.add(Pa.fall(k, 0n, e), _))
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.V{5n}, T.V{2n}}],
    [Nat.mul(q, held), e, Pa.fall(k, 0n, e), k, Nat.mul(k, a), Nat.sub(e, k)], (h, (Pa.sub_most(k, e), (Pa.le_max_b(0n, Nat.sub(e, k)), Unit{}))), {==})

law fresh_came:
  for +k: Nat
  for +q: Nat
  for +e: Nat
  for +held: Nat
  for +a: Nat
  for +h: Fresh(k, q, e, held, a)
  Fresh(k, q, Nat.add(e, q), 1n+held, a)

def fresh_came(k, q, e, held, a, h):
  %Equal.sym(Nat, Nat.mul(q, 1n+held), Nat.add(q, Nat.mul(q, held)), A.mul_succ(q, held)) : T.Le(_, Nat.add(Nat.add(e, q), Nat.mul(k, a)))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}], [q, Nat.mul(q, held), e, Nat.mul(k, a)], (h, Unit{}), {==})

# ---- (c) from tick to tick ----

# No item is due and no target owes a full tick: what v holds came in lately. So it starts, and so it goes on after a pause.
law serves_fresh:
  for +k: Nat
  for +q: Nat
  for +e: Nat
  for +held: Nat
  for +a: Nat
  for +late: Nat
  for +soon: T.Le(Nat.mul(k, a), late)
  for +h: Fresh(k, q, e, held, a)
  Serves(q, late, e, held, 0n)

def serves_fresh(k, q, e, held, a, late, soon, h):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{3n}}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [Nat.mul(q, held), e, Nat.mul(k, a), late], (soon, (h, Unit{})), {==})

def fall_back(+k: Nat, +d: Nat, +owes: T.Le(k, d)) -> T.Le(Nat.add(Pa.fall(k, 0n, d), k), d):
  A.le_trans(Nat.add(Pa.fall(k, 0n, d), k), Nat.add(Nat.sub(d, k), k), d,
    A.add_le_add_r(Pa.fall(k, 0n, d), Nat.sub(d, k), k, Pa.max_le(0n, Nat.sub(d, k), Nat.sub(d, k), A.zero_le(Nat.sub(d, k)), A.le_refl(Nat.sub(d, k)))), Pa.back_low(k, d, owes))

# A tick in which a target owes at least a tick: both debts fall alike.
law serves_tick:
  for +k: Nat
  for +q: Nat
  for +late: Nat
  for +e: Nat
  for +held: Nat
  for +d: Nat
  for +owes: T.Le(k, d)
  for +h: Serves(q, late, e, held, d)
  Serves(q, late, Pa.fall(k, 0n, e), held, Pa.fall(k, 0n, d))

def serves_tick(k, q, late, e, held, d, owes, h):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.V{5n}, T.Plus{T.V{7n}, T.V{6n}}}, T.Claim{T.V{7n}, T.V{2n}}, T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.V{4n}}],
    [Nat.mul(q, held), Pa.fall(k, 0n, d), Pa.fall(k, 0n, e), late, d, e, k, Nat.sub(e, k)],
    (h, (Pa.sub_most(k, e), (Pa.le_max_b(0n, Nat.sub(e, k)), (fall_back(k, d, owes), Unit{})))), {==})

# An item comes in.
law serves_came:
  for +q: Nat
  for +late: Nat
  for +e: Nat
  for +held: Nat
  for +d: Nat
  for +h: Serves(q, late, e, held, d)
  Serves(q, late, Nat.add(e, q), 1n+held, d)

def serves_came(q, late, e, held, d, h):
  %Equal.sym(Nat, Nat.mul(q, 1n+held), Nat.add(q, Nat.mul(q, held)), A.mul_succ(q, held)) : T.Le(Nat.add(_, d), Nat.add(Nat.add(e, q), late))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{0n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}],
    [q, Nat.mul(q, held), d, e, late], (h, Unit{}), {==})

# An item goes on, to any target: the largest debt grows by an item at most.
law serves_went:
  for +q: Nat
  for +late: Nat
  for +e: Nat
  for +held: Nat
  for +d: Nat
  for +d2: Nat
  for +more: T.Le(d2, Nat.add(d, q))
  for +h: Serves(q, late, e, 1n+held, d)
  Serves(q, late, e, held, d2)

def serves_went(q, late, e, held, d, d2, more, h):
  T.lin(T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{0n}}}, T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}],
    [q, Nat.mul(q, held), d, e, late, d2], (more, ((%A.mul_succ(q, held) : T.Le(Nat.add(_, d), Nat.add(e, late))
      h), Unit{})), {==})

# ---- (d) ----

# v is full, and it has places enough: its debt lasts for up more, one tick and the lag of the block before.
law full_owes:
  for +q: Nat
  for +late: Nat
  for +e: Nat
  for +cap: Nat
  for +d: Nat
  for +up: Nat
  for +places: T.Le(Nat.add(late, up), Nat.mul(q, cap))
  for +h: Serves(q, late, e, cap, d)
  T.Le(up, e)

def full_owes(q, late, e, cap, d, up, places, h):
  T.lin(T.Claim{T.V{1n}, T.V{4n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{0n}}}], [late, up, Nat.mul(q, cap), d, e], (places, (h, Unit{})), {==})

# So a full block with a debt under a tick has no hungry targets.
law full_calm:
  for +q: Nat
  for +late: Nat
  for +e: Nat
  for +cap: Nat
  for +d: Nat
  for +up: Nat
  for +places: T.Le(Nat.add(late, up), Nat.mul(q, cap))
  for +low: T.Le(1n+e, up)
  for h: Serves(q, late, e, cap, d)
  Empty

def full_calm(q, late, e, cap, d, up, places, low, h):
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.V{0n}}], [e, up], (low, (full_owes(q, late, e, cap, d, up, places, h), Unit{})), {==}))
