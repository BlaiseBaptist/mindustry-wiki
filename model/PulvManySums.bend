import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# The sums behind m pulverizers fed by one titanium belt through sorters and
# gates, without the machines. Written by explore/pulver/many/proof/pre.py from
# ManySums.src.
#
# k is one working tick, in a unit that makes everything whole. One scrap is a
# craft, 40 ticks of work.
#   a: scrap in all the pulverizers, n: scrap on the belt, l: scrap waiting at the inlet.
#   w: for each pulverizer the ticks in which its craft surely doesn't end yet
#     (39 without a craft), all added.
#   e: visits of the belt until its entry has room, at most.
#   d: how far the work is behind what is asked for.
#   g: what the supply still owes.
#   u: pulverizers that still have their turn in this tick. f: 1 if the belt has.
# Nothing here says which pulverizer gets the scrap. If one has none, then the
# others hold at most ten each, and Line says that d is small (idle_low). If all
# have scrap then they all work, and d doesn't grow. Room is what makes Line
# true again when the inlet is full and the supply stops (many_full).


def Line(+k: Nat, +m: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat) -> Data:
  T.Le(Nat.add(d, Nat.mul(39n, Nat.mul(m, k))), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), Nat.add(Nat.mul(n, k), Nat.mul(l, k)))), Nat.add(g, Nat.mul(w, k))))

def Room(+k: Nat, +m: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +f: Nat) -> Data:
  T.Le(Nat.add(Nat.add(d, Nat.mul(e, Nat.mul(m, k))), Nat.mul(39n, Nat.mul(m, k))), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), Nat.add(Nat.mul(n, k), Nat.mul(5n, k)))), Nat.add(Nat.mul(w, k), Nat.mul(f, Nat.mul(m, k)))))

def Cap(+k: Nat, +m: Nat, +d: Nat, +u: Nat) -> Data:
  T.Le(d, Nat.add(Nat.mul(40n, Nat.mul(10n, Nat.mul(m, k))), Nat.mul(u, k)))

def Many(+k: Nat, +m: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +u: Nat, +f: Nat) -> Data:
  M.Both(Line(k, m, g, l, a, w, d, n), M.Both(Room(k, m, a, w, d, n, e, f), Cap(k, m, d, u)))

# Each pulverizer has a scrap or no craft.
def Stocked(+k: Nat, +m: Nat, +a: Nat, +w: Nat) -> Data:
  T.Le(Nat.mul(39n, Nat.mul(m, k)), Nat.add(Nat.mul(40n, Nat.mul(a, k)), Nat.mul(w, k)))

# ---- The belt's turn ----

# The items move on.
law many_slide:
  for +k: Nat
  for +m: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +u: Nat
  for s: Many(k, m, g, l, a, w, d, n, 1n+e, u, 1n)
  Many(k, m, g, l, a, w, d, n, e, u, 0n)

def many_slide(k, m, g, l, a, w, d, n, e, u, s):
  (line, (room, cap)) = s
  (line, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Times{5n, T.V{5n}}}}}, T.Plus{T.V{6n}, T.K{0n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Times{5n, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{2n}, T.K{0n}}}}}], [d, Nat.mul(e, Nat.mul(m, k)), Nat.mul(m, k), Nat.mul(a, k), Nat.mul(n, k), k, Nat.mul(w, k)], (room, Unit{}), {==}), cap))

# The entry has room already.
law many_open:
  for +k: Nat
  for +m: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +u: Nat
  for +le: T.Le(Nat.add(d, Nat.mul(39n, Nat.mul(m, k))), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), Nat.add(Nat.mul(n, k), Nat.mul(5n, k)))), Nat.mul(w, k)))
  for s: Many(k, m, g, l, a, w, d, n, e, u, 1n)
  Many(k, m, g, l, a, w, d, n, 0n, u, 0n)

def many_open(k, m, g, l, a, w, d, n, e, u, le, s):
  (line, (room, cap)) = s
  (line, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{5n, T.V{4n}}}}}, T.Plus{T.V{5n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{5n, T.V{4n}}}}}, T.V{5n}}}], [d, Nat.mul(m, k), Nat.mul(a, k), Nat.mul(n, k), k, Nat.mul(w, k)], (le, Unit{}), {==}), cap))

# A pulverizer gets the lead item.
law many_give:
  for +k: Nat
  for +m: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +u: Nat
  for +f: Nat
  for s: Many(k, m, g, l, a, w, d, 1n+n, e, u, f)
  Many(k, m, g, l, 1n+a, w, d, n, e, u, f)

def many_give(k, m, g, l, a, w, d, n, e, u, f, s):
  (line, (room, cap)) = s
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{2n}, T.V{4n}}, T.V{5n}}}}, T.Plus{T.V{6n}, T.V{7n}}}}], [d, Nat.mul(m, k), k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(w, k)], (line, Unit{}), {==}),
    (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.Times{5n, T.V{3n}}}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{3n}, T.V{5n}}, T.Times{5n, T.V{3n}}}}}, T.Plus{T.V{6n}, T.V{7n}}}}], [d, Nat.mul(e, Nat.mul(m, k)), Nat.mul(m, k), k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(w, k), Nat.mul(f, Nat.mul(m, k))], (room, Unit{}), {==}), cap))

# All are full, so the belt stands still: the count starts again.
law many_stuck:
  for +k: Nat
  for +m: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +u: Nat
  for +f: Nat
  for +few: T.Le(Nat.mul(45n, Nat.mul(m, k)), Nat.mul(240n, k))
  for +um: T.Le(Nat.mul(u, k), Nat.mul(m, k))
  for +full: T.Le(Nat.mul(10n, Nat.mul(m, k)), Nat.mul(a, k))
  for s: Many(k, m, g, l, a, w, d, 1n+n, e, u, f)
  Many(k, m, g, l, a, w, d, 1n+n, 5n, u, 0n)

def many_stuck(k, m, g, l, a, w, d, n, e, u, f, few, um, full, s):
  (line, (room, cap_)) = s
  +cap = {cap_ : Cap(k, m, d, u)}
  (line, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{5n, T.V{3n}}}}}, T.Plus{T.V{5n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.Times{10n, T.V{1n}}}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{1n}}, T.Claim{T.Times{45n, T.V{1n}}, T.Times{240n, T.V{3n}}}, T.Claim{T.Times{40n, T.Times{10n, T.V{1n}}}, T.Times{40n, T.V{2n}}}], [d, Nat.mul(m, k), Nat.mul(a, k), k, Nat.mul(n, k), Nat.mul(w, k), Nat.mul(u, k)], (cap, (um, (few, (A.mul_le_mul_l(40n, Nat.mul(10n, Nat.mul(m, k)), Nat.mul(a, k), full), Unit{})))), {==}), cap))

# ---- A pulverizer's turn ----

# One of them has no scrap, so the work isn't far behind.
law idle_low:
  for +k: Nat
  for +m: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +ge: T.Le(g, Nat.mul(40n, k))
  for +n3: T.Le(Nat.mul(n, k), Nat.mul(3n, k))
  for +l5: T.Le(Nat.mul(l, k), Nat.mul(5n, k))
  for +wm: T.Le(Nat.mul(w, k), Nat.mul(39n, Nat.mul(m, k)))
  for +idle: T.Le(Nat.add(Nat.mul(10n, k), Nat.mul(a, k)), Nat.mul(10n, Nat.mul(m, k)))
  for line: Line(k, m, g, l, a, w, d, n)
  T.Le(d, Nat.mul(40n, Nat.mul(10n, Nat.mul(m, k))))

def idle_low(k, m, g, l, a, w, d, n, e, ge, n3, l5, wm, idle, line):
  T.lin(T.Claim{T.V{0n}, T.Times{40n, T.Times{10n, T.V{1n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Claim{T.V{5n}, T.Times{40n, T.V{7n}}}, T.Claim{T.Times{40n, T.V{3n}}, T.Times{40n, T.Times{3n, T.V{7n}}}}, T.Claim{T.Times{40n, T.V{4n}}, T.Times{40n, T.Times{5n, T.V{7n}}}}, T.Claim{T.V{6n}, T.Times{39n, T.V{1n}}}, T.Claim{T.Times{40n, T.Plus{T.Times{10n, T.V{7n}}, T.V{2n}}}, T.Times{40n, T.Times{10n, T.V{1n}}}}], [d, Nat.mul(m, k), Nat.mul(a, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(w, k), k], (line, (ge, (A.mul_le_mul_l(40n, Nat.mul(n, k), Nat.mul(3n, k), n3), (A.mul_le_mul_l(40n, Nat.mul(l, k), Nat.mul(5n, k), l5), (wm, (A.mul_le_mul_l(40n, Nat.add(Nat.mul(10n, k), Nat.mul(a, k)), Nat.mul(10n, Nat.mul(m, k)), idle), Unit{})))))), {==})

# A turn without work.
law many_wait:
  for +k: Nat
  for +m: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +u: Nat
  for +f: Nat
  for +low: T.Le(d, Nat.mul(40n, Nat.mul(10n, Nat.mul(m, k))))
  for s: Many(k, m, g, l, a, w, d, n, e, 1n+u, f)
  Many(k, m, g, l, a, w, d, n, e, u, f)

def many_wait(k, m, g, l, a, w, d, n, e, u, f, low, s):
  (line, (room, cap)) = s
  (line, (room, T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.Times{10n, T.V{1n}}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{40n, T.Times{10n, T.V{1n}}}}], [d, Nat.mul(m, k), Nat.mul(u, k)], (low, Unit{}), {==})))

# y off d, or all of it.
def Lessened(+d: Nat, +y: Nat) -> Type:
  &c:Nat -> T.Le(d, Nat.add(c, y)) & (T.Le(Nat.add(c, y), d) | {c == 0n : Nat})

def lessen_if(+d: Nat, +y: Nat, h: {Nat.is_le(y, d) == True{} : Bool} | {Nat.is_lt(d, y) == True{} : Bool}) -> Lessened(d, y):
  match h:
    case Inl{x}:
      +e = {A.add_sub_of_le(y, d, x) : {Nat.add(y, Nat.sub(d, y)) == d : Nat}}
      +s = {Nat.sub(d, y) : Nat}
      +i = {Equal.trans(Nat, Nat.add(s, y), Nat.add(y, s), d, A.add_comm(s, y), e) : {Nat.add(s, y) == d : Nat}}
      (s, (A.le_of_eq(d, Nat.add(s, y), Equal.sym(Nat, Nat.add(s, y), d, i)), Inl{A.le_of_eq(Nat.add(s, y), d, i)}))
    case Inr{x}:
      (0n, (A.lt_le(d, y, x), Inr{{==}}))

def lessen(+d: Nat, +y: Nat) -> Lessened(d, y):
  lessen_if(d, y, A.le_or_gt(y, d))

def Worked(+k: Nat, +m: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +u: Nat, +f: Nat) -> Type:
  &v:Nat -> M.Both(T.Le(d, Nat.add(v, Nat.mul(1n, k))), Many(k, m, g, l, a, w, v, n, e, u, f))

# A tick of work: b scrap and z afterwards. In a craft b is a and z at least
# w - 1; at the end of one b is a - 1 and z is w + 39.
law many_work:
  for +k: Nat
  for +m: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +b: Nat
  for +z: Nat
  for +u: Nat
  for +f: Nat
  for +few: T.Le(Nat.mul(5n, Nat.mul(m, k)), Nat.mul(200n, k))
  for +e5: T.Le(Nat.mul(e, Nat.mul(m, k)), Nat.mul(5n, Nat.mul(m, k)))
  for +step: T.Le(Nat.add(Nat.mul(40n, Nat.mul(a, k)), Nat.mul(w, k)), Nat.add(Nat.add(Nat.mul(40n, Nat.mul(b, k)), Nat.mul(z, k)), Nat.mul(1n, k)))
  for +some: Stocked(k, m, b, z)
  for s: Many(k, m, g, l, a, w, d, n, e, 1n+u, f)
  Worked(k, m, g, l, b, z, d, n, e, u, f)

def many_work_at(+k: Nat, +m: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +b: Nat, +z: Nat, +u: Nat, +f: Nat, +few: T.Le(Nat.mul(5n, Nat.mul(m, k)), Nat.mul(200n, k)), +e5: T.Le(Nat.mul(e, Nat.mul(m, k)), Nat.mul(5n, Nat.mul(m, k))), +step: T.Le(Nat.add(Nat.mul(40n, Nat.mul(a, k)), Nat.mul(w, k)), Nat.add(Nat.add(Nat.mul(40n, Nat.mul(b, k)), Nat.mul(z, k)), Nat.mul(1n, k))), +some: Stocked(k, m, b, z),
  x: Lessened(d, Nat.mul(1n, k)), s: Many(k, m, g, l, a, w, d, n, e, 1n+u, f)) -> Worked(k, m, g, l, b, z, d, n, e, u, f):
  (+v, (less, or)) = x
  match or:
    case Inl{+le}:
      (line, (room, cap)) = s
      (v, (less, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{7n}}}, T.V{8n}}, T.Claim{T.Plus{T.V{8n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{9n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{10n}}}}, T.Claim{T.Plus{T.Times{40n, T.V{9n}}, T.V{10n}}, T.Plus{T.Plus{T.Times{40n, T.V{2n}}, T.V{6n}}, T.Times{1n, T.V{7n}}}}], [v, Nat.mul(m, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(z, k), k, d, Nat.mul(a, k), Nat.mul(w, k)], (le, (line, (step, Unit{}))), {==}),
        (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Times{5n, T.V{5n}}}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{5n}}}, T.V{8n}}, T.Claim{T.Plus{T.Plus{T.V{8n}, T.V{1n}}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.V{9n}, T.Plus{T.V{4n}, T.Times{5n, T.V{5n}}}}}, T.Plus{T.V{10n}, T.V{7n}}}}, T.Claim{T.Plus{T.Times{40n, T.V{9n}}, T.V{10n}}, T.Plus{T.Plus{T.Times{40n, T.V{3n}}, T.V{6n}}, T.Times{1n, T.V{5n}}}}], [v, Nat.mul(e, Nat.mul(m, k)), Nat.mul(m, k), Nat.mul(b, k), Nat.mul(n, k), k, Nat.mul(z, k), Nat.mul(f, Nat.mul(m, k)), d, Nat.mul(a, k), Nat.mul(w, k)], (le, (room, (step, Unit{}))), {==}),
          T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.Times{10n, T.V{1n}}}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.Times{40n, T.Times{10n, T.V{1n}}}, T.Plus{T.V{3n}, T.V{2n}}}}], [v, Nat.mul(m, k), Nat.mul(u, k), k, d], (le, (cap, Unit{})), {==})))))
    case Inr{+o}:
      (0n, ((%o : T.Le(d, Nat.add(_, Nat.mul(1n, k)))
        less), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{39n, T.V{0n}}}, T.Plus{T.Times{40n, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Times{39n, T.V{0n}}, T.Plus{T.Times{40n, T.V{1n}}, T.V{5n}}}], [Nat.mul(m, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(z, k)], (some, Unit{}), {==}),
        (T.lin(T.Claim{T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{5n, T.V{4n}}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Times{39n, T.V{1n}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{5n}}}, T.Claim{T.V{0n}, T.Times{5n, T.V{1n}}}, T.Claim{T.Times{5n, T.V{1n}}, T.Times{200n, T.V{4n}}}], [Nat.mul(e, Nat.mul(m, k)), Nat.mul(m, k), Nat.mul(b, k), Nat.mul(n, k), k, Nat.mul(z, k), Nat.mul(f, Nat.mul(m, k))], (some, (e5, (few, Unit{}))), {==}), T.lin(T.Claim{T.K{0n}, T.Plus{T.Times{40n, T.Times{10n, T.V{0n}}}, T.V{1n}}}, [], [Nat.mul(m, k), Nat.mul(u, k)], Unit{}, {==})))))

def many_work(k, m, g, l, a, w, d, n, e, b, z, u, f, few, e5, step, some, s):
  many_work_at(k, m, g, l, a, w, d, n, e, b, z, u, f, few, e5, step, some, lessen(d, Nat.mul(1n, k)), s)

# ---- The start of a tick ----

# An item goes from the inlet onto the belt.
law many_load:
  for +k: Nat
  for +m: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +u: Nat
  for +f: Nat
  for +few: T.Le(Nat.mul(5n, Nat.mul(m, k)), Nat.mul(40n, k))
  for s: Many(k, m, g, 1n+l, a, w, d, n, e, u, f)
  Many(k, m, g, l, a, w, d, 1n+n, 5n, u, f)

def many_load(k, m, g, l, a, w, d, n, e, u, f, few, s):
  (line, (room, cap)) = s
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.V{7n}}}}], [d, Nat.mul(m, k), Nat.mul(a, k), k, Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(w, k)], (line, Unit{}), {==}),
    (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{5n, T.V{3n}}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{7n}}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{4n}, T.Times{5n, T.V{3n}}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Claim{T.Times{5n, T.V{1n}}, T.Times{40n, T.V{3n}}}], [d, Nat.mul(m, k), Nat.mul(a, k), k, Nat.mul(n, k), Nat.mul(w, k), Nat.mul(f, Nat.mul(m, k)), Nat.mul(e, Nat.mul(m, k))], (room, (few, Unit{})), {==}), cap))

# What the supply owes after b items came: x more is asked for.
def Owing(+k: Nat, +x: Nat, +g: Nat, +h: Nat, +b: Nat) -> Data:
  T.Le(Nat.add(g, x), Nat.add(h, Nat.mul(40n, Nat.mul(b, k))))

# A new tick asks for x, at most a tick of work from each, and b items came.
law many_day:
  for +k: Nat
  for +m: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +b: Nat
  for +h: Nat
  for +x: Nat
  for +hx: T.Le(x, Nat.mul(m, k))
  for +owe: Owing(k, x, g, h, b)
  for s: Many(k, m, g, l, a, w, d, n, e, 0n, 0n)
  Many(k, m, h, Nat.add(b, l), a, w, Nat.add(d, x), n, e, m, 1n)

def many_day(k, m, g, l, a, w, d, n, e, b, h, x, hx, owe, s):
  (line, (room, cap)) = s
  ((%Equal.sym(Nat, Nat.mul(Nat.add(b, l), k), Nat.add(Nat.mul(b, k), Nat.mul(l, k)), A.add_mul(b, l, k)) : T.Le(Nat.add(Nat.add(d, x), Nat.mul(39n, Nat.mul(m, k))), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), Nat.add(Nat.mul(n, k), _))), Nat.add(h, Nat.mul(w, k))))
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}, T.Plus{T.V{7n}, T.V{8n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{6n}}}}, T.Plus{T.V{9n}, T.V{8n}}}}, T.Claim{T.Plus{T.V{9n}, T.V{1n}}, T.Plus{T.V{7n}, T.Times{40n, T.V{5n}}}}], [d, x, Nat.mul(m, k), Nat.mul(a, k), Nat.mul(n, k), Nat.mul(b, k), Nat.mul(l, k), h, Nat.mul(w, k), g], (line, (owe, Unit{})), {==})),
    (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Times{39n, T.V{3n}}}, T.Plus{T.Times{40n, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Times{5n, T.V{6n}}}}}, T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.Times{39n, T.V{3n}}}, T.Plus{T.Times{40n, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Times{5n, T.V{6n}}}}}, T.Plus{T.V{7n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.V{3n}}], [d, x, Nat.mul(e, Nat.mul(m, k)), Nat.mul(m, k), Nat.mul(a, k), Nat.mul(n, k), k, Nat.mul(w, k)], (room, (hx, Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{40n, T.Times{10n, T.V{2n}}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.Times{10n, T.V{2n}}}, T.K{0n}}}, T.Claim{T.V{1n}, T.V{2n}}], [d, x, Nat.mul(m, k)], (cap, (hx, Unit{})), {==})))

# The inlet is full and the entry has no room yet: five wait, the supply owes nothing.
law many_full:
  for +k: Nat
  for +m: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +u: Nat
  for s: Many(k, m, g, l, a, w, d, n, 1n+e, u, 1n)
  Many(k, m, 0n, 5n, a, w, d, n, 1n+e, u, 1n)

def many_full(k, m, g, l, a, w, d, n, e, u, s):
  (line, (room_, cap)) = s
  +room = {room_ : Room(k, m, a, w, d, n, 1n+e, 1n)}
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{5n, T.V{4n}}}}}, T.Plus{T.K{0n}, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{6n}}}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{5n, T.V{4n}}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.K{0n}}}}}], [d, Nat.mul(m, k), Nat.mul(a, k), Nat.mul(n, k), k, Nat.mul(w, k), Nat.mul(e, Nat.mul(m, k))], (room, Unit{}), {==}), (room, cap))

# Nothing done, nothing asked: no scrap, and no craft anywhere.
def many_start(+k: Nat, +m: Nat, +few: T.Le(Nat.mul(5n, Nat.mul(m, k)), Nat.mul(200n, k)), +w: Nat, +all: T.Le(Nat.mul(39n, Nat.mul(m, k)), Nat.mul(w, k))) -> Many(k, m, 0n, 0n, 0n, w, 0n, 0n, 5n, 0n, 0n):
  (T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{39n, T.V{0n}}}, T.Plus{T.Times{40n, T.Plus{T.K{0n}, T.Plus{T.K{0n}, T.K{0n}}}}, T.Plus{T.K{0n}, T.V{1n}}}}, [T.Claim{T.Times{39n, T.V{0n}}, T.V{1n}}], [Nat.mul(m, k), Nat.mul(w, k)], (all, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.K{0n}, T.Times{5n, T.V{0n}}}, T.Times{39n, T.V{0n}}}, T.Plus{T.Times{40n, T.Plus{T.K{0n}, T.Plus{T.K{0n}, T.Times{5n, T.V{1n}}}}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.Times{39n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{5n, T.V{0n}}, T.Times{200n, T.V{1n}}}], [Nat.mul(m, k), k, Nat.mul(w, k)], (all, (few, Unit{})), {==}), A.zero_le(Nat.add(Nat.mul(40n, Nat.mul(10n, Nat.mul(m, k))), 0n))))

# ---- What is done ----

# base: what was asked for so far. got: the working ticks so far, of all.
def Done(+k: Nat, +base: Nat, +got: Nat, +d: Nat) -> Data:
  T.Le(base, Nat.add(Nat.mul(got, k), d))

def done_work(+k: Nat, +base: Nat, +got: Nat, +d: Nat, +v: Nat, +le: T.Le(d, Nat.add(v, Nat.mul(1n, k))), h: Done(k, base, got, d)) -> Done(k, base, 1n+got, v):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{3n}, T.Times{1n, T.V{1n}}}}], [base, k, Nat.mul(got, k), v, d], (h, (le, Unit{})), {==})

def done_day(+k: Nat, +base: Nat, +got: Nat, +d: Nat, +x: Nat, h: Done(k, base, got, d)) -> Done(k, Nat.add(base, x), got, Nat.add(d, x)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}], [base, x, Nat.mul(got, k), d], (h, Unit{}), {==})

# At the end of a tick all that was asked for is done, but for 400 ticks for each pulverizer.
law many_end:
  for +k: Nat
  for +m: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f: Nat
  for +base: Nat
  for +got: Nat
  for +done: Done(k, base, got, d)
  for s: Many(k, m, g, l, a, w, d, n, e, 0n, f)
  T.Le(base, Nat.add(Nat.mul(got, k), Nat.mul(40n, Nat.mul(10n, Nat.mul(m, k)))))

def many_end(k, m, g, l, a, w, d, n, e, f, base, got, done, s):
  (line, (room, cap)) = s
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{40n, T.Times{10n, T.V{2n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.Times{40n, T.Times{10n, T.V{2n}}}, T.K{0n}}}], [base, Nat.mul(got, k), Nat.mul(m, k), d], (done, (cap, Unit{})), {==})
