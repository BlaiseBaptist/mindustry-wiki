import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Machine.bend as M
import ./Timing.bend as T

# One supply line of a print with four smelters: why the feed throws nothing away
# unless the print is full of the item. This is Stock.bend with a fourth smelter
# and an item worth at least 24 ticks (coal: 40).
#
# An item is p ticks of work, q = m p in the units of the credit. x is the work
# the print holds as this item, y that and the work done since the tick began, so
# y never falls during a tick. g is the credit of the feed. e is the deadline of
# the last item on the belt, r the visits until its entrance is open for sure,
# owed what the request asks a tick. "Full" means more than m full.

def OneOf(-A: Data, -B: Data) -> Data:
  Either<&2, &2, A, B>

# Either the entrance opens before five items wait, or the print is full and
# stays so until then. z: 1 at the end of a tick, 5 while four smelters may still work.
def Safe(+z: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +g: Nat, +x: Nat, +r: Nat) -> Data:
  OneOf(T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), T.Le(Nat.add(full, Nat.add(z, Nat.mul(4n, r))), Nat.add(x, Nat.mul(5n, p))))

def Opens(+z: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +g: Nat, +x: Nat, +d: Nat, +e: Nat) -> Data:
  Sigma<&2, &2, Nat, +r => M.Both(T.Le(e, Nat.add(d, r)), Safe(z, owed, q, p, full, g, x, r))>

# Between two ticks.
def Rest(+owed: Nat, +q: Nat, +p: Nat, +full: Nat, +g: Nat, +x: Nat, +e: Nat) -> Data:
  M.Both(T.Le(g, Nat.mul(5n, q)), Opens(1n, owed, q, p, full, g, x, 7n, e))

# In a tick, after the feeds. a: what the print held before it, in units of m.
# d: 8 before the belt's visit, 7 after it.
def Going(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat) -> Data:
  M.Both(M.Both(T.Le(h, Nat.mul(5n, q)), OneOf(T.Le(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h)),
      T.Le(Nat.mul(m, Nat.add(full, 5n)), Nat.add(Nat.mul(m, y), h)))),
    Opens(5n, owed, q, p, full, h, y, d, e))

# What the numbers have to satisfy.
def Fits(+m: Nat, +owed: Nat, +p: Nat, +full: Nat) -> Data:
  M.Both(M.Both(T.Le(1n, m), T.Le(owed, Nat.mul(4n, m))), M.Both(T.Le(24n, p), T.Le(Nat.add(full, 25n), Nat.mul(46n, p))))

def m_one(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, ok: Fits(m, owed, p, full)) -> T.Le(1n, m):
  ((a, b), (c, d)) = ok
  a

def asks(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, ok: Fits(m, owed, p, full)) -> T.Le(owed, Nat.mul(4n, m)):
  ((a, b), (c, d)) = ok
  b

def worth(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, ok: Fits(m, owed, p, full)) -> T.Le(24n, p):
  ((a, b), (c, d)) = ok
  c

def holds(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, ok: Fits(m, owed, p, full)) -> T.Le(Nat.add(full, 25n), Nat.mul(46n, p)):
  ((a, b), (c, d)) = ok
  d

# 24 m <= q
def rich(+m: Nat, +p: Nat, +h: T.Le(24n, p)) -> T.Le(Nat.mul(24n, m), Nat.mul(m, p)):
  %A.mul_comm(m, 24n) : T.Le(_, Nat.mul(m, p))
  A.mul_le_mul_l(m, 24n, p, h)

def spread(+m: Nat, +x: Nat, +k: Nat, +p: Nat) -> {Nat.mul(m, Nat.add(x, Nat.mul(k, p))) == Nat.add(Nat.mul(m, x), Nat.mul(k, Nat.mul(m, p))) : Nat}:
  Equal.trans(Nat, Nat.mul(m, Nat.add(x, Nat.mul(k, p))), Nat.add(Nat.mul(m, x), Nat.mul(m, Nat.mul(k, p))), Nat.add(Nat.mul(m, x), Nat.mul(k, Nat.mul(m, p))),
    A.mul_add(m, x, Nat.mul(k, p)),
    Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(m, x), z), Nat.mul(m, Nat.mul(k, p)), Nat.mul(k, Nat.mul(m, p)),
      Equal.trans(Nat, Nat.mul(m, Nat.mul(k, p)), Nat.mul(Nat.mul(k, m), p), Nat.mul(k, Nat.mul(m, p)), Arr.swap3(k, m, p), A.mul_assoc(k, m, p))))

def six(+m: Nat, +owed: Nat, +q: Nat, +asked: T.Le(owed, Nat.mul(4n, m)), +qm: T.Le(Nat.mul(24n, m), q)) -> T.Le(Nat.mul(6n, owed), q):
  T.lin(T.Claim{T.Times{6n, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.Times{4n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{2n}}}, T.Claim{T.Times{24n, T.V{2n}}, T.V{1n}}], [owed, q, m], (asked, (asked, (asked, (asked, (asked, (asked, (qm, Unit{}))))))), {==})

def three_more(+full: Nat, +x: Nat, +p: Nat, +z: Nat, +u: T.Le(Nat.add(full, Nat.add(1n, Nat.mul(4n, 1n+z))), Nat.add(x, Nat.mul(5n, p)))) ->
    T.Le(Nat.add(full, Nat.add(1n, Nat.add(4n, Nat.mul(4n, z)))), Nat.add(x, Nat.mul(5n, p))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.K{4n}, T.Times{4n, T.V{1n}}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}},
    [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}], [full, z, x, p], (u, Unit{}), {==})

# r after k items came in: 5 visits more for each, one less for the visit to come.
def later(+k: Nat, +r: Nat) -> Nat:
  Nat.add(Nat.mul(5n, k), A.pred(r))

# The credit went down by the k items.
def safe_paid(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +g: Nat, +h: Nat, +x: Nat, k: Nat, r: Nat, +one: T.Le(1n, m), +asked: T.Le(owed, Nat.mul(4n, m)), +dear: T.Le(24n, p), +qm: T.Le(Nat.mul(24n, m), q), +g5: T.Le(g, Nat.mul(5n, q)), +h5: T.Le(h, Nat.mul(5n, q)),
  +few: T.Le(k, 3n), +pay: T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed)), s: Safe(1n, owed, q, p, full, g, x, r)) ->
    Safe(5n, owed, q, p, full, h, Nat.add(x, Nat.mul(k, p)), later(k, r)):
  match k r s:
    case 0n 0n s:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{5n, T.V{1n}}}], [h, q], (h5, Unit{}), {==})}
    case 0n 1n++z Inl{u}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Times{5n, T.V{2n}}}], [h, Nat.mul(z, owed), q, g, owed], (pay, (u, Unit{})), {==})}
    case 0n 1n++z Inr{u}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{5n}, T.Times{4n, T.V{1n}}}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Times{5n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.K{4n}, T.Times{4n, T.V{1n}}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}], [full, z, x, p], (three_more(full, x, p, z, u), Unit{}), {==})}
    case 1n 0n s:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{2n}}}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.V{3n}, T.Times{5n, T.V{2n}}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{2n}}], [h, owed, q, g], (pay, (g5, (six(m, owed, q, asked, qm), Unit{}))), {==})}
    case 1n 1n++z Inl{u}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}}}, T.Times{5n, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Times{5n, T.V{3n}}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{3n}}], [h, owed, Nat.mul(z, owed), q, g], (pay, (u, (six(m, owed, q, asked, qm), Unit{}))), {==})}
    case 1n 1n++z Inr{u}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{5n}, T.Times{4n, T.Plus{T.K{5n}, T.V{1n}}}}}, T.Plus{T.Plus{T.V{2n}, T.Times{1n, T.V{3n}}}, T.Times{5n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.K{4n}, T.Times{4n, T.V{1n}}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}, T.Claim{T.K{24n}, T.V{3n}}], [full, z, x, p], (three_more(full, x, p, z, u), (dear, Unit{})), {==})}
    case 2n 0n s:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{10n, T.V{1n}}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{2n}}}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.V{3n}, T.Times{5n, T.V{2n}}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{2n}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{2n}}], [h, owed, q, g], (pay, (g5, (six(m, owed, q, asked, qm), (six(m, owed, q, asked, qm), Unit{})))), {==})}
    case 2n 1n++z Inl{u}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}}}}}}}}, T.Times{5n, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{3n}}}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Times{5n, T.V{3n}}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{3n}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{3n}}], [h, owed, Nat.mul(z, owed), q, g], (pay, (u, (six(m, owed, q, asked, qm), (six(m, owed, q, asked, qm), Unit{})))), {==})}
    case 2n 1n++z Inr{u}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{5n}, T.Times{4n, T.Plus{T.K{10n}, T.V{1n}}}}}, T.Plus{T.Plus{T.V{2n}, T.Times{2n, T.V{3n}}}, T.Times{5n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.K{4n}, T.Times{4n, T.V{1n}}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}, T.Claim{T.K{24n}, T.V{3n}}, T.Claim{T.K{24n}, T.V{3n}}], [full, z, x, p], (three_more(full, x, p, z, u), (dear, (dear, Unit{}))), {==})}
    case 3n 0n s:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{15n, T.V{1n}}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.V{3n}, T.Times{5n, T.V{2n}}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{2n}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{2n}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{2n}}], [h, owed, q, g], (pay, (g5, (six(m, owed, q, asked, qm), (six(m, owed, q, asked, qm), (six(m, owed, q, asked, qm), Unit{}))))), {==})}
    case 3n 1n++z Inl{u}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}}}}}}}}}}}}}, T.Times{5n, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{3n}}}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Times{5n, T.V{3n}}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{3n}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{3n}}, T.Claim{T.Times{6n, T.V{1n}}, T.V{3n}}], [h, owed, Nat.mul(z, owed), q, g], (pay, (u, (six(m, owed, q, asked, qm), (six(m, owed, q, asked, qm), (six(m, owed, q, asked, qm), Unit{}))))), {==})}
    case 3n 1n++z Inr{u}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{5n}, T.Times{4n, T.Plus{T.K{15n}, T.V{1n}}}}}, T.Plus{T.Plus{T.V{2n}, T.Times{3n, T.V{3n}}}, T.Times{5n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.K{4n}, T.Times{4n, T.V{1n}}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}, T.Claim{T.K{24n}, T.V{3n}}, T.Claim{T.K{24n}, T.V{3n}}, T.Claim{T.K{24n}, T.V{3n}}], [full, z, x, p], (three_more(full, x, p, z, u), (dear, (dear, (dear, Unit{})))), {==})}
    case 4n+w r s:
      Empty.absurd(Safe(5n, owed, q, p, full, h, Nat.add(x, Nat.mul(4n+w, p)), later(4n+w, r)), A.false_true(few))

# The last deadline after k items came in.
def Last(+k: Nat, +e: Nat, +f: Nat) -> Data:
  M.Both(T.Le(k, 3n), M.Both(T.Le(f, 23n), OneOf(M.Both(T.Le(1n, k), T.Le(f, Nat.add(8n, Nat.mul(5n, k)))), T.Le(f, Nat.add(e, Nat.mul(5n, k))))))

def pred_least(r: Nat) -> T.Le(r, 1n+A.pred(r)):
  match r:
    case 0n:
      {==}
    case 1n++z:
      A.le_refl(1n+z)

def fresh(+k: Nat, +e: Nat, +f: Nat, +r: Nat, +er: T.Le(e, Nat.add(7n, r)), new: OneOf(M.Both(T.Le(1n, k), T.Le(f, Nat.add(8n, Nat.mul(5n, k)))), T.Le(f, Nat.add(e, Nat.mul(5n, k))))) ->
    T.Le(f, Nat.add(8n, later(k, r))):
  match new:
    case Inl{w}:
      (z, u) = w
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.V{1n}}}], [f, Nat.mul(5n, k), A.pred(r)], (u, Unit{}), {==})
    case Inr{u}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.V{3n}, T.Plus{T.K{7n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.K{1n}, T.V{2n}}}], [f, Nat.mul(5n, k), A.pred(r), e, r], (u, (er, (pred_least(r), Unit{}))), {==})

# What came in is worth what was asked.
def flows(+m: Nat, +owed: Nat, +p: Nat, +g: Nat, +x: Nat, +k: Nat, +h: Nat, +in: T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, Nat.mul(m, p))))) ->
    T.Le(Nat.add(Nat.add(Nat.mul(m, x), g), owed), Nat.add(Nat.mul(m, Nat.add(x, Nat.mul(k, p))), h)):
  %Equal.sym(Nat, Nat.mul(m, Nat.add(x, Nat.mul(k, p))), Nat.add(Nat.mul(m, x), Nat.mul(k, Nat.mul(m, p))), spread(m, x, k, p)) :
    T.Le(Nat.add(Nat.add(Nat.mul(m, x), g), owed), Nat.add(_, h))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{4n}, T.V{3n}}}],
    [Nat.mul(m, x), g, owed, Nat.mul(k, Nat.mul(m, p)), h], (in, Unit{}), {==})

def fed_exact(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, +g: Nat, +x: Nat, +e: Nat, +k: Nat, +h: Nat, +f: Nat, +fits: Fits(m, owed, p, full),
  +g5: T.Le(g, Nat.mul(5n, Nat.mul(m, p))), +h5: T.Le(h, Nat.mul(5n, Nat.mul(m, p))), +new: Last(k, e, f), +r: Nat, +er: T.Le(e, Nat.add(7n, r)),
  +s: Safe(1n, owed, Nat.mul(m, p), p, full, g, x, r),
  +in: T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, Nat.mul(m, p)))), out: {h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, Nat.mul(m, p))), Nat.add(g, owed))) -> Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(k, p)), 8n, f):
  match out:
    case Inl{z}:
      ((h5, Inl{flows(m, owed, p, g, x, k, h, in)}), (15n, (M.fst(T.Le(f, 23n), OneOf(M.Both(T.Le(1n, k), T.Le(f, Nat.add(8n, Nat.mul(5n, k)))), T.Le(f, Nat.add(e, Nat.mul(5n, k)))), M.snd(T.Le(k, 3n), M.Both(T.Le(f, 23n), OneOf(M.Both(T.Le(1n, k), T.Le(f, Nat.add(8n, Nat.mul(5n, k)))), T.Le(f, Nat.add(e, Nat.mul(5n, k))))), new)),
        Inl{(%Equal.sym(Nat, h, 0n, z) : T.Le(Nat.add(_, Nat.mul(15n, owed)), Nat.mul(5n, Nat.mul(m, p)))
          T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{6n, T.V{0n}}, T.V{1n}}, T.Claim{T.Times{6n, T.V{0n}}, T.V{1n}}, T.Claim{T.Times{6n, T.V{0n}}, T.V{1n}}], [owed, Nat.mul(m, p)], (six(m, owed, Nat.mul(m, p), asks(m, owed, p, full, fits), rich(m, p, worth(m, owed, p, full, fits))), (six(m, owed, Nat.mul(m, p), asks(m, owed, p, full, fits), rich(m, p, worth(m, owed, p, full, fits))), (six(m, owed, Nat.mul(m, p), asks(m, owed, p, full, fits), rich(m, p, worth(m, owed, p, full, fits))), Unit{}))), {==}))})))
    case Inr{pay}:
      ((h5, Inl{flows(m, owed, p, g, x, k, h, in)}), (later(k, r),
        (fresh(k, e, f, r, er, M.snd(T.Le(f, 23n), OneOf(M.Both(T.Le(1n, k), T.Le(f, Nat.add(8n, Nat.mul(5n, k)))), T.Le(f, Nat.add(e, Nat.mul(5n, k)))), M.snd(T.Le(k, 3n), M.Both(T.Le(f, 23n), OneOf(M.Both(T.Le(1n, k), T.Le(f, Nat.add(8n, Nat.mul(5n, k)))), T.Le(f, Nat.add(e, Nat.mul(5n, k))))), new))),
          safe_paid(m, owed, Nat.mul(m, p), p, full, g, h, x, k, r, m_one(m, owed, p, full, fits), asks(m, owed, p, full, fits), worth(m, owed, p, full, fits), rich(m, p, worth(m, owed, p, full, fits)), g5, h5, M.fst(T.Le(k, 3n), M.Both(T.Le(f, 23n), OneOf(M.Both(T.Le(1n, k), T.Le(f, Nat.add(8n, Nat.mul(5n, k)))), T.Le(f, Nat.add(e, Nat.mul(5n, k))))), new), pay, s))))

def last_same(+e: Nat, +f: Nat, new: Last(0n, e, f)) -> T.Le(f, Nat.add(e, 0n)):
  (a, b) = new
  (c, d) = b
  match d:
    case Inl{u}:
      (z, w) = u
      Empty.absurd(T.Le(f, Nat.add(e, 0n)), A.false_true(z))
    case Inr{u}:
      u

# The feed threw something away: then the print is full.
def fed_over(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, +g: Nat, +x: Nat, +e: Nat, k: Nat, +h: Nat, +f: Nat, +fits: Fits(m, owed, p, full),
  +g5: T.Le(g, Nat.mul(5n, Nat.mul(m, p))), +h5: T.Le(h, Nat.mul(5n, Nat.mul(m, p))), new: Last(k, e, f), r: Nat, er: T.Le(e, Nat.add(7n, r)),
  s: Safe(1n, owed, Nat.mul(m, p), p, full, g, x, r), +hq: {h == Nat.mul(5n, Nat.mul(m, p)) : Nat},
  +lost: T.Le(1n+Nat.add(Nat.mul(5n, Nat.mul(m, p)), Nat.mul(k, Nat.mul(m, p))), Nat.add(g, owed)), shut: T.Le(1n, k) | T.Le(8n, e)) -> Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(k, p)), 8n, f):
  match k r s shut:
    case 0n 0n s Inl{u}:
      Empty.absurd(Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(0n, p)), 8n, f), A.false_true(u))
    case 0n 0n s Inr{u}:
      Empty.absurd(Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(0n, p)), 8n, f), A.false_true(A.le_trans(8n, e, 7n, u, er)))
    case 0n 1n++z s Inl{u}:
      Empty.absurd(Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(0n, p)), 8n, f), A.false_true(u))
    case 0n 1n++z Inl{v} Inr{u}:
      Empty.absurd(Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(0n, p)), 8n, f), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.V{0n}}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Times{5n, T.V{0n}}}], [Nat.mul(m, p), g, owed, Nat.mul(z, owed)], (lost, (v, Unit{})), {==})))
    case 0n 1n++z Inr{+v} Inr{u}:
      +w = {three_more(full, x, p, z, v) : T.Le(Nat.add(full, Nat.add(1n, Nat.add(4n, Nat.mul(4n, z)))), Nat.add(x, Nat.mul(5n, p)))}
      +w4 = {T.lin(T.Claim{T.Plus{T.V{0n}, T.K{5n}}, T.Plus{T.V{1n}, T.Times{5n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.K{4n}, T.Times{4n, T.V{3n}}}}}, T.Plus{T.V{1n}, T.Times{5n, T.V{2n}}}}], [full, x, p, z], (w, Unit{}), {==}) : T.Le(Nat.add(full, 5n), Nat.add(x, Nat.mul(5n, p)))}
      ((h5, Inr{(%Equal.sym(Nat, h, Nat.mul(5n, Nat.mul(m, p)), hq) : T.Le(Nat.mul(m, Nat.add(full, 5n)), Nat.add(Nat.mul(m, Nat.add(x, 0n)), _))
          %Equal.sym(Nat, Nat.add(x, 0n), x, A.add_zero(x)) : T.Le(Nat.mul(m, Nat.add(full, 5n)), Nat.add(Nat.mul(m, _), Nat.mul(5n, Nat.mul(m, p))))
          %spread(m, x, 5n, p) : T.Le(Nat.mul(m, Nat.add(full, 5n)), _)
          A.mul_le_mul_l(m, Nat.add(full, 5n), Nat.add(x, Nat.mul(5n, p)), w4))}),
        (z, (A.le_trans(f, Nat.add(e, 0n), 8n+z, last_same(e, f, new), (%Equal.sym(Nat, Nat.add(e, 0n), e, A.add_zero(e)) : T.Le(_, 8n+z)
            er)), Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{5n}, T.Times{4n, T.V{1n}}}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Times{5n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.K{4n}, T.Times{4n, T.V{1n}}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}], [full, z, x, p], (w, Unit{}), {==})})))
    case 1n++j r s shut:
      Empty.absurd(Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(1n+j, p)), 8n, f), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{0n}, T.V{1n}}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{2n}, T.Times{5n, T.V{0n}}}, T.Claim{T.V{3n}, T.Times{4n, T.V{4n}}}, T.Claim{T.Times{24n, T.V{4n}}, T.V{0n}}], [Nat.mul(m, p), Nat.mul(j, Nat.mul(m, p)), g, owed, m], (lost, (g5, (asks(m, owed, p, full, fits), (rich(m, p, worth(m, owed, p, full, fits)), Unit{})))), {==})))

def arrives(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, +g: Nat, +x: Nat, +e: Nat, +k: Nat, +h: Nat, +f: Nat, -Shut: Data, +fits: Fits(m, owed, p, full),
  +g5: T.Le(g, Nat.mul(5n, Nat.mul(m, p))), +h5: T.Le(h, Nat.mul(5n, Nat.mul(m, p))), +new: Last(k, e, f), +r: Nat, +er: T.Le(e, Nat.add(7n, r)),
  +s: Safe(1n, owed, Nat.mul(m, p), p, full, g, x, r),
  c: (T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, Nat.mul(m, p)))) &
        (({h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, Nat.mul(m, p))), Nat.add(g, owed))) & (T.Le(1n+h, Nat.mul(m, p)) | Shut))) |
      ({h == Nat.mul(5n, Nat.mul(m, p)) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, Nat.mul(m, p)), Nat.mul(k, Nat.mul(m, p))), Nat.add(g, owed)) & Shut)),
  shut: Shut -> (T.Le(1n, k) | T.Le(8n, e))) -> Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(k, p)), 8n, f):
  match c:
    case Inl{u}:
      (in, v) = u
      (back, w) = v
      fed_exact(m, owed, p, full, g, x, e, k, h, f, fits, g5, h5, new, r, er, s, in, back)
    case Inr{u}:
      (hq, v) = u
      (lost, z) = v
      fed_over(m, owed, p, full, g, x, e, k, h, f, fits, g5, h5, new, r, er, s, hq, lost, shut(z))

law line_fed:
  for +m: Nat
  for +owed: Nat
  for +p: Nat
  for +full: Nat
  for +g: Nat
  for +x: Nat
  for +e: Nat
  for +k: Nat
  for +h: Nat
  for +f: Nat
  for -Shut: Data
  for +fits: Fits(m, owed, p, full)
  for +rest: Rest(owed, Nat.mul(m, p), p, full, g, x, e)
  for came: Arr.Arrival(g, owed, Nat.mul(m, p), k, h, Shut)
  for +new: Last(k, e, f)
  for shut: Shut -> (T.Le(1n, k) | T.Le(8n, e))
  Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(k, p)), 8n, f)

def line_fed(m, owed, p, full, g, x, e, k, h, f, Shut, fits, rest, came, new, shut):
  (+g5, op) = rest
  (+r, op2) = op
  (+er, +s) = op2
  (+h5, c) = came
  arrives(m, owed, p, full, g, x, e, k, h, f, Shut, fits, g5, h5, new, r, er, s, c, shut)

# Four smelters worked at most: w.
def Line(+m: Nat, +owed: Nat, +full: Nat, +a: Nat, +h: Nat, +x: Nat, +w: Nat) -> Type:
  T.Le(Nat.add(a, owed), Nat.add(Nat.add(Nat.mul(m, x), h), Nat.mul(m, w))) | T.Le(1n+Nat.mul(m, full), Nat.add(Nat.mul(m, x), h))

def safe_end(+owed: Nat, +q: Nat, +p: Nat, +full: Nat, +h: Nat, +y: Nat, +x: Nat, +w: Nat, +r: Nat, +few: T.Le(w, 4n), +le: T.Le(y, Nat.add(x, w)),
  s: Safe(5n, owed, q, p, full, h, y, r)) -> Safe(1n, owed, q, p, full, h, x, r):
  match s:
    case Inl{u}:
      Inl{u}
    case Inr{u}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Times{4n, T.V{1n}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{5n}, T.Times{4n, T.V{1n}}}}, T.Plus{T.V{4n}, T.Times{5n, T.V{3n}}}}, T.Claim{T.V{5n}, T.K{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}], [full, r, x, p, y, w], (u, (few, (le, Unit{}))), {==})}

law line_ends:
  for +m: Nat
  for +owed: Nat
  for +q: Nat
  for +p: Nat
  for +full: Nat
  for +a: Nat
  for +h: Nat
  for +y: Nat
  for +e: Nat
  for +x: Nat
  for +w: Nat
  for +one: T.Le(1n, m)
  for +few: T.Le(w, 4n)
  for +le: T.Le(y, Nat.add(x, w))
  for i: Going(m, owed, q, p, full, a, h, y, 7n, e)
  Rest(owed, q, p, full, h, x, e) & Line(m, owed, full, a, h, x, w)

def line_or(+m: Nat, +owed: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +x: Nat, +w: Nat, +one: T.Le(1n, m),
  +my: T.Le(Nat.mul(m, y), Nat.add(Nat.mul(m, x), Nat.mul(m, w))), +mw: T.Le(Nat.mul(m, w), Nat.mul(4n, m)),
  i: OneOf(T.Le(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h)), T.Le(Nat.mul(m, Nat.add(full, 5n)), Nat.add(Nat.mul(m, y), h)))) -> Line(m, owed, full, a, h, x, w):
  match i:
    case Inl{u}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{4n}}}],
        [a, owed, Nat.mul(m, x), h, Nat.mul(m, w), Nat.mul(m, y)], (u, (my, Unit{})), {==})}
    case Inr{+u}:
      +u2 = {(%A.mul_comm(m, 5n) : T.Le(Nat.add(Nat.mul(m, full), _), Nat.add(Nat.mul(m, y), h))
          %A.mul_add(m, full, 5n) : T.Le(_, Nat.add(Nat.mul(m, y), h))
          u) : T.Le(Nat.add(Nat.mul(m, full), Nat.mul(5n, m)), Nat.add(Nat.mul(m, y), h))}
      Inr{T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{5n, T.V{3n}}}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{5n}}}, T.Claim{T.V{5n}, T.Times{4n, T.V{3n}}}, T.Claim{T.K{1n}, T.V{3n}}], [Nat.mul(m, full), Nat.mul(m, x), h, m, Nat.mul(m, y), Nat.mul(m, w)], (u2, (my, (mw, (one, Unit{})))), {==})}

def line_go(+m: Nat, +owed: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +x: Nat, +w: Nat, +one: T.Le(1n, m), +few: T.Le(w, 4n), +le: T.Le(y, Nat.add(x, w)),
  i: OneOf(T.Le(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h)), T.Le(Nat.mul(m, Nat.add(full, 5n)), Nat.add(Nat.mul(m, y), h)))) -> Line(m, owed, full, a, h, x, w):
  +my = {(%A.mul_add(m, x, w) : T.Le(Nat.mul(m, y), _)
      A.mul_le_mul_l(m, y, Nat.add(x, w), le)) : T.Le(Nat.mul(m, y), Nat.add(Nat.mul(m, x), Nat.mul(m, w)))}
  +mw = {(%A.mul_comm(m, 4n) : T.Le(Nat.mul(m, w), _)
      A.mul_le_mul_l(m, w, 4n, few)) : T.Le(Nat.mul(m, w), Nat.mul(4n, m))}
  line_or(m, owed, full, a, h, y, x, w, one, my, mw, i)

def line_ends(m, owed, q, p, full, a, h, y, e, x, w, one, few, le, i):
  (b, op) = i
  (h5, flow) = b
  (+r, op2) = op
  (er, s) = op2
  ((h5, (r, (er, safe_end(owed, q, p, full, h, y, x, w, r, few, le, s)))), line_go(m, owed, full, a, h, y, x, w, one, few, le, flow))

def pred_down(e: Nat, +n: Nat, h: T.Le(e, 1n+n)) -> T.Le(A.pred(e), n):
  match e:
    case 0n:
      A.zero_le(n)
    case 1n+z:
      h

# The visit to the belt takes one off the last deadline.
def line_seen(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +e: Nat, +f: Nat, +le: T.Le(f, A.pred(e)),
  i: Going(m, owed, q, p, full, a, h, y, 8n, e)) -> Going(m, owed, q, p, full, a, h, y, 7n, f):
  (b, op) = i
  (+r, op2) = op
  (er, s) = op2
  (b, (r, (A.le_trans(f, A.pred(e), Nat.add(7n, r), le, pred_down(e, Nat.add(7n, r), er)), s)))

# A belt that is seen again, or that holds nothing.
def line_less(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, +f: Nat, +le: T.Le(f, e),
  i: Going(m, owed, q, p, full, a, h, y, d, e)) -> Going(m, owed, q, p, full, a, h, y, d, f):
  (b, op) = i
  (+r, op2) = op
  (er, s) = op2
  (b, (r, (A.le_trans(f, e, Nat.add(d, r), le, er), s)))

# A stuck belt with 1n+n items: the print holds 40 more of the item.
law line_jams:
  for +m: Nat
  for +owed: Nat
  for +q: Nat
  for +p: Nat
  for +full: Nat
  for +a: Nat
  for +h: Nat
  for +y: Nat
  for +d: Nat
  for +e: Nat
  for +n: Nat
  for +f: Nat
  for +fits: Fits(m, owed, p, full)
  for +top: T.Le(f, Nat.add(12n, Nat.mul(5n, n)))
  for +much: T.Le(Nat.mul(p, Nat.add(41n, n)), y)
  for i: Going(m, owed, q, p, full, a, h, y, d, e)
  Going(m, owed, q, p, full, a, h, y, 7n, f)

def line_jams(m, owed, q, p, full, a, h, y, d, e, n, f, fits, top, much, i):
  (b, op) = i
  +pn = {A.mul_le_mul_r(24n, p, n, worth(m, owed, p, full, fits)) : T.Le(Nat.mul(24n, n), Nat.mul(p, n))}
  +sp = {(%A.mul_comm(p, 41n) : T.Le(Nat.add(_, Nat.mul(p, n)), y)
      %A.mul_add(p, 41n, n) : T.Le(_, y)
      much) : T.Le(Nat.add(Nat.mul(41n, p), Nat.mul(p, n)), y)}
  (b, (Nat.add(5n, Nat.mul(5n, n)), (top, Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{5n}, T.Times{4n, T.Plus{T.K{5n}, T.Times{5n, T.V{1n}}}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{25n}}, T.Times{46n, T.V{3n}}}, T.Claim{T.Times{24n, T.V{1n}}, T.V{4n}}, T.Claim{T.Plus{T.Times{41n, T.V{3n}}, T.V{4n}}, T.V{2n}}], [full, n, y, p, Nat.mul(p, n)], (holds(m, owed, p, full, fits), (pn, (sp, Unit{}))), {==})})))

def grow_flow(+m: Nat, +owed: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +z: Nat, +mz: T.Le(Nat.mul(m, y), Nat.mul(m, z)),
  s: OneOf(T.Le(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h)), T.Le(Nat.mul(m, Nat.add(full, 5n)), Nat.add(Nat.mul(m, y), h)))) ->
    OneOf(T.Le(Nat.add(a, owed), Nat.add(Nat.mul(m, z), h)), T.Le(Nat.mul(m, Nat.add(full, 5n)), Nat.add(Nat.mul(m, z), h))):
  match s:
    case Inl{u}:
      Inl{A.le_trans(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h), Nat.add(Nat.mul(m, z), h), u, A.add_le_add_r(Nat.mul(m, y), Nat.mul(m, z), h, mz))}
    case Inr{u}:
      Inr{A.le_trans(Nat.mul(m, Nat.add(full, 5n)), Nat.add(Nat.mul(m, y), h), Nat.add(Nat.mul(m, z), h), u, A.add_le_add_r(Nat.mul(m, y), Nat.mul(m, z), h, mz))}

def grow_safe(+owed: Nat, +q: Nat, +p: Nat, +full: Nat, +h: Nat, +y: Nat, +z: Nat, +r: Nat, +le: T.Le(y, z), s: Safe(5n, owed, q, p, full, h, y, r)) ->
    Safe(5n, owed, q, p, full, h, z, r):
  match s:
    case Inl{u}:
      Inl{u}
    case Inr{u}:
      Inr{A.le_trans(Nat.add(full, Nat.add(5n, Nat.mul(4n, r))), Nat.add(y, Nat.mul(5n, p)), Nat.add(z, Nat.mul(5n, p)), u, A.add_le_add_r(y, z, Nat.mul(5n, p), le))}

# y may grow.
def line_grows(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, +z: Nat, +le: T.Le(y, z),
  i: Going(m, owed, q, p, full, a, h, y, d, e)) -> Going(m, owed, q, p, full, a, h, z, d, e):
  (b, op) = i
  (h5, flow) = b
  (+r, op2) = op
  (er, s) = op2
  +mz = {A.mul_le_mul_l(m, y, z, le) : T.Le(Nat.mul(m, y), Nat.mul(m, z))}
  ((h5, grow_flow(m, owed, full, a, h, y, z, mz, flow)), (r, (er, grow_safe(owed, q, p, full, h, y, z, r, le, s))))
