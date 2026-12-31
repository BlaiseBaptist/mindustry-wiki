import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Machine.bend as M
import ./Timing.bend as T

# One supply line of a print with two smelters: why the feed throws nothing away
# unless the print is full of the item. Stock.bend says this for three smelters and
# belts of titanium. Here two smelters work, and the belt can be a slow one.
#
# An item is p ticks of work, q = m p in the units of the credit. x is the work
# the print holds as this item, y that and the work done since the tick began, so
# y never falls during a tick. g is the credit of the feed. e is the deadline of
# the last item on the belt, r the visits until its entrance is open for sure,
# owed what the request asks a tick. "Full" means more than m full.
#
# c: the visits between two items on the belt. d: an item d visits from the end has
# left the entrance open. So when an item comes in, the ones before it are at most
# 1 + d visits from the end (Belt.bend's tight), and the entrance opens again c
# visits later: before the next q of credit is there, since (1 + c) owed <= q.

def OneOf(-A: Data, -B: Data) -> Data:
  Either<&2, &2, A, B>

# Either the entrance opens before five items wait, or the print is full and
# stays so until then. z: 1 at the end of a tick, 3 while two smelters may still work.
def Safe(+z: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +g: Nat, +x: Nat, +r: Nat) -> Data:
  OneOf(T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), T.Le(Nat.add(full, Nat.add(z, Nat.mul(2n, r))), Nat.add(x, Nat.mul(5n, p))))

def Opens(+z: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +g: Nat, +x: Nat, +d: Nat, +e: Nat) -> Data:
  Sigma<&2, &2, Nat, +r => M.Both(T.Le(e, Nat.add(d, r)), Safe(z, owed, q, p, full, g, x, r))>

# Between two ticks.
def Rest(+owed: Nat, +q: Nat, +p: Nat, +full: Nat, +g: Nat, +x: Nat, +d: Nat, +e: Nat) -> Data:
  M.Both(T.Le(g, Nat.mul(5n, q)), Opens(1n, owed, q, p, full, g, x, d, e))

# In a tick, after the feeds. a: what the print held before it, in units of m.
# d: one more before the belt's visit than after it.
def Going(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat) -> Data:
  M.Both(M.Both(T.Le(h, Nat.mul(5n, q)), OneOf(T.Le(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h)), T.Le(Nat.mul(m, Nat.add(full, 3n)), Nat.add(Nat.mul(m, y), h)))),
    Opens(3n, owed, q, p, full, h, y, d, e))

def spread(+m: Nat, +x: Nat, +k: Nat, +p: Nat) -> {Nat.mul(m, Nat.add(x, Nat.mul(k, p))) == Nat.add(Nat.mul(m, x), Nat.mul(k, Nat.mul(m, p))) : Nat}:
  Equal.trans(Nat, Nat.mul(m, Nat.add(x, Nat.mul(k, p))), Nat.add(Nat.mul(m, x), Nat.mul(m, Nat.mul(k, p))), Nat.add(Nat.mul(m, x), Nat.mul(k, Nat.mul(m, p))),
    A.mul_add(m, x, Nat.mul(k, p)),
    Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(m, x), z), Nat.mul(m, Nat.mul(k, p)), Nat.mul(k, Nat.mul(m, p)),
      Equal.trans(Nat, Nat.mul(m, Nat.mul(k, p)), Nat.mul(Nat.mul(k, m), p), Nat.mul(k, Nat.mul(m, p)), Arr.swap3(k, m, p), A.mul_assoc(k, m, p))))

# ---- The feeds ----

# The last deadline after k items came in.
def Last(+c: Nat, +d: Nat, +k: Nat, +e: Nat, +f: Nat) -> Data:
  M.Both(T.Le(k, 3n), OneOf(M.Both(T.Le(1n, k), T.Le(f, Nat.add(1n+d, Nat.mul(k, c)))), M.Both({k == 0n : Nat}, T.Le(f, e))))

def pred_least(r: Nat) -> T.Le(r, 1n+A.pred(r)):
  match r:
    case 0n:
      {==}
    case 1n++z:
      A.le_refl(1n+z)

# What came in is worth what was asked.
def flows(+m: Nat, +owed: Nat, +p: Nat, +g: Nat, +x: Nat, +k: Nat, +h: Nat, +in: T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, Nat.mul(m, p))))) ->
    T.Le(Nat.add(Nat.add(Nat.mul(m, x), g), owed), Nat.add(Nat.mul(m, Nat.add(x, Nat.mul(k, p))), h)):
  %Equal.sym(Nat, Nat.mul(m, Nat.add(x, Nat.mul(k, p))), Nat.add(Nat.mul(m, x), Nat.mul(k, Nat.mul(m, p))), spread(m, x, k, p)) :
    T.Le(Nat.add(Nat.add(Nat.mul(m, x), g), owed), Nat.add(_, h))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{4n}, T.V{3n}}}], [Nat.mul(m, x), g, owed, Nat.mul(k, Nat.mul(m, p)), h], (in, Unit{}), {==})

# The credit went down by the items, or was all given back.
def Paid(+owed: Nat, +q: Nat, +g: Nat, +k: Nat, +h: Nat) -> Data:
  OneOf({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed)))

# Items came in: the entrance opens in time again.
def safe_in(+c: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +g: Nat, +h: Nat, +x: Nat, k: Nat, +slow: T.Le(Nat.mul(1n+c, owed), q), +g5: T.Le(g, Nat.mul(5n, q)),
  +few: T.Le(k, 3n), +some: T.Le(1n, k), pay: Paid(owed, q, g, k, h)) -> Safe(3n, owed, q, p, full, h, x, Nat.mul(k, c)):
  match k pay:
    case 0n +z:
      Empty.absurd(Safe(3n, owed, q, p, full, h, x, Nat.mul(0n, c)), A.false_true(some))
    case 1n++j Inl{z}:
      +a = {A.mul_le_mul_r(1n+j, 3n, Nat.mul(c, owed), few) : T.Le(Nat.mul(1n+j, Nat.mul(c, owed)), Nat.mul(3n, Nat.mul(c, owed)))}
      Inl{(%Equal.sym(Nat, h, 0n, z) : T.Le(Nat.add(_, Nat.mul(Nat.mul(1n+j, c), owed)), Nat.mul(5n, q))
        %Equal.sym(Nat, Nat.mul(Nat.mul(1n+j, c), owed), Nat.mul(1n+j, Nat.mul(c, owed)), A.mul_assoc(1n+j, c, owed)) : T.Le(_, Nat.mul(5n, q))
        T.lin(T.Claim{T.V{0n}, T.Times{5n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{3n, T.V{2n}}}, T.Claim{T.Plus{T.V{3n}, T.V{2n}}, T.V{1n}}, T.Claim{T.Plus{T.V{3n}, T.V{2n}}, T.V{1n}}, T.Claim{T.Plus{T.V{3n}, T.V{2n}}, T.V{1n}}], [Nat.mul(1n+j, Nat.mul(c, owed)), q, Nat.mul(c, owed), owed], (a, (slow, (slow, (slow, Unit{})))), {==}))}
    case 1n++j Inr{+u}:
      +a = {A.mul_le_mul_l(j, Nat.mul(c, owed), q, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{1n}}], [Nat.mul(c, owed), q, owed], (slow, Unit{}), {==})) : T.Le(Nat.mul(j, Nat.mul(c, owed)), Nat.mul(j, q))}
      Inl{(%Equal.sym(Nat, Nat.mul(Nat.mul(1n+j, c), owed), Nat.mul(1n+j, Nat.mul(c, owed)), A.mul_assoc(1n+j, c, owed)) : T.Le(Nat.add(h, _), Nat.mul(5n, q))
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Times{5n, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.V{2n}, T.V{4n}}, T.Claim{T.Plus{T.V{6n}, T.V{1n}}, T.V{3n}}, T.Claim{T.V{5n}, T.Times{5n, T.V{3n}}}], [h, Nat.mul(c, owed), Nat.mul(j, Nat.mul(c, owed)), q, Nat.mul(j, q), g, owed], (u, (a, (slow, (g5, Unit{})))), {==}))}

# None did.
def safe_none(+owed: Nat, +q: Nat, +p: Nat, +full: Nat, +g: Nat, +h: Nat, +x: Nat, r: Nat, +h5: T.Le(h, Nat.mul(5n, q)), pay: Paid(owed, q, g, 0n, h), s: Safe(1n, owed, q, p, full, g, x, r)) ->
    Safe(3n, owed, q, p, full, h, Nat.add(x, 0n), A.pred(r)):
  match r pay s:
    case 0n +w +u:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{5n, T.V{1n}}}], [h, q], (h5, Unit{}), {==})}
    case 1n++z Inl{w} Inl{+u}:
      Inl{(%Equal.sym(Nat, h, 0n, w) : T.Le(Nat.add(_, Nat.mul(z, owed)), Nat.mul(5n, q))
        T.lin(T.Claim{T.V{0n}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{0n}}}, T.Times{5n, T.V{1n}}}], [Nat.mul(z, owed), q, g, owed], (u, Unit{}), {==}))}
    case 1n++z Inr{+w} Inl{+u}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Times{5n, T.V{2n}}}], [h, Nat.mul(z, owed), q, g, owed], (w, (u, Unit{})), {==})}
    case 1n++z +w Inr{+u}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{3n}, T.Times{2n, T.V{1n}}}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Times{5n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}], [full, z, x, p], (u, Unit{}), {==})}

def fed_more(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, +c: Nat, +d: Nat, +g: Nat, +x: Nat, +e: Nat, +k: Nat, +h: Nat, +f: Nat, +slow: T.Le(Nat.mul(1n+c, owed), Nat.mul(m, p)),
  +g5: T.Le(g, Nat.mul(5n, Nat.mul(m, p))), +h5: T.Le(h, Nat.mul(5n, Nat.mul(m, p))), +few: T.Le(k, 3n), +r: Nat, +er: T.Le(e, Nat.add(d, r)), +s: Safe(1n, owed, Nat.mul(m, p), p, full, g, x, r),
  new: OneOf(M.Both(T.Le(1n, k), T.Le(f, Nat.add(1n+d, Nat.mul(k, c)))), M.Both({k == 0n : Nat}, T.Le(f, e))), +pay: Paid(owed, Nat.mul(m, p), g, k, h)) -> Opens(3n, owed, Nat.mul(m, p), p, full, h, Nat.add(x, Nat.mul(k, p)), 1n+d, f):
  match new:
    case Inl{u}:
      (some, far) = u
      (Nat.mul(k, c), (far, safe_in(c, owed, Nat.mul(m, p), p, full, g, h, Nat.add(x, Nat.mul(k, p)), k, slow, g5, few, some, pay)))
    case Inr{u}:
      (+none, far) = u
      %Equal.sym(Nat, k, 0n, none) : Opens(3n, owed, Nat.mul(m, p), p, full, h, Nat.add(x, Nat.mul(_, p)), 1n+d, f)
      (A.pred(r), (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.K{1n}, T.V{2n}}}], [f, d, A.pred(r), e, r], (far, (er, (pred_least(r), Unit{}))), {==}),
        safe_none(owed, Nat.mul(m, p), p, full, g, h, x, r, h5, (%none : Paid(owed, Nat.mul(m, p), g, _, h)
          pay), s)))

def to_paid(+owed: Nat, +q: Nat, +g: Nat, +k: Nat, +h: Nat, x: {h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))) -> Paid(owed, q, g, k, h):
  match x:
    case Inl{z}:
      Inl{z}
    case Inr{z}:
      Inr{z}

def fed_exact(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, +c: Nat, +d: Nat, +g: Nat, +x: Nat, +e: Nat, +k: Nat, +h: Nat, +f: Nat, +slow: T.Le(Nat.mul(1n+c, owed), Nat.mul(m, p)),
  +g5: T.Le(g, Nat.mul(5n, Nat.mul(m, p))), +h5: T.Le(h, Nat.mul(5n, Nat.mul(m, p))), new: Last(c, d, k, e, f), +r: Nat, +er: T.Le(e, Nat.add(d, r)),
  +s: Safe(1n, owed, Nat.mul(m, p), p, full, g, x, r),
  +in: T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, Nat.mul(m, p)))), +pay: Paid(owed, Nat.mul(m, p), g, k, h)) -> Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(k, p)), 1n+d, f):
  (few, how) = new
  ((h5, Inl{flows(m, owed, p, g, x, k, h, in)}), fed_more(m, owed, p, full, c, d, g, x, e, k, h, f, slow, g5, h5, few, r, er, s, how, pay))

def last_same(+c: Nat, +d: Nat, +e: Nat, +f: Nat, new: Last(c, d, 0n, e, f)) -> T.Le(f, e):
  (a, b) = new
  match b:
    case Inl{u}:
      (z, w) = u
      Empty.absurd(T.Le(f, e), A.false_true(z))
    case Inr{u}:
      (z, w) = u
      w

# The feed threw something away: then the print is full.
def fed_over(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, +c: Nat, +d: Nat, +g: Nat, +x: Nat, +e: Nat, k: Nat, +h: Nat, +f: Nat, +slow: T.Le(Nat.mul(1n+c, owed), Nat.mul(m, p)),
  +g5: T.Le(g, Nat.mul(5n, Nat.mul(m, p))), +h5: T.Le(h, Nat.mul(5n, Nat.mul(m, p))), new: Last(c, d, k, e, f), r: Nat, er: T.Le(e, Nat.add(d, r)),
  s: Safe(1n, owed, Nat.mul(m, p), p, full, g, x, r), +hq: {h == Nat.mul(5n, Nat.mul(m, p)) : Nat},
  +lost: T.Le(1n+Nat.add(Nat.mul(5n, Nat.mul(m, p)), Nat.mul(k, Nat.mul(m, p))), Nat.add(g, owed)), shut: T.Le(1n, k) | T.Le(1n+d, e)) -> Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(k, p)), 1n+d, f):
  match k r s shut:
    case 0n +r s Inl{u}:
      Empty.absurd(Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(0n, p)), 1n+d, f), A.false_true(u))
    case 0n 0n s Inr{u}:
      Empty.absurd(Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(0n, p)), 1n+d, f), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.V{0n}, T.K{0n}}}], [d, e], (u, (er, Unit{})), {==})))
    case 0n 1n++z Inl{v} Inr{u}:
      Empty.absurd(Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(0n, p)), 1n+d, f), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.V{0n}}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Times{5n, T.V{0n}}}], [Nat.mul(m, p), g, owed, Nat.mul(z, owed)], (lost, (v, Unit{})), {==})))
    case 0n 1n++z Inr{+v} Inr{u}:
      +w4 = {T.lin(T.Claim{T.Plus{T.V{0n}, T.K{3n}}, T.Plus{T.V{1n}, T.Times{5n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Times{2n, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Plus{T.V{1n}, T.Times{5n, T.V{2n}}}}], [full, x, p, z], (v, Unit{}), {==}) : T.Le(Nat.add(full, 3n), Nat.add(x, Nat.mul(5n, p)))}
      ((h5, Inr{(%Equal.sym(Nat, h, Nat.mul(5n, Nat.mul(m, p)), hq) : T.Le(Nat.mul(m, Nat.add(full, 3n)), Nat.add(Nat.mul(m, Nat.add(x, 0n)), _))
          %Equal.sym(Nat, Nat.add(x, 0n), x, A.add_zero(x)) : T.Le(Nat.mul(m, Nat.add(full, 3n)), Nat.add(Nat.mul(m, _), Nat.mul(5n, Nat.mul(m, p))))
          %spread(m, x, 5n, p) : T.Le(Nat.mul(m, Nat.add(full, 3n)), _)
          A.mul_le_mul_l(m, Nat.add(full, 3n), Nat.add(x, Nat.mul(5n, p)), w4))}),
        (z, (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}], [f, d, z, e], (last_same(c, d, e, f, new), (er, Unit{})), {==}), Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{3n}, T.Times{2n, T.V{1n}}}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Times{5n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}], [full, z, x, p], (v, Unit{}), {==})})))
    case 1n++j +r s shut:
      Empty.absurd(Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(1n+j, p)), 1n+d, f), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{0n}, T.V{1n}}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{2n}, T.Times{5n, T.V{0n}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{0n}}], [Nat.mul(m, p), Nat.mul(j, Nat.mul(m, p)), g, owed, Nat.mul(c, owed)], (lost, (g5, (slow, Unit{}))), {==})))

def arrives(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, +c: Nat, +d: Nat, +g: Nat, +x: Nat, +e: Nat, +k: Nat, +h: Nat, +f: Nat, -Shut: Data, +slow: T.Le(Nat.mul(1n+c, owed), Nat.mul(m, p)),
  +g5: T.Le(g, Nat.mul(5n, Nat.mul(m, p))), +h5: T.Le(h, Nat.mul(5n, Nat.mul(m, p))), +new: Last(c, d, k, e, f), +r: Nat, +er: T.Le(e, Nat.add(d, r)),
  +s: Safe(1n, owed, Nat.mul(m, p), p, full, g, x, r),
  come: (T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, Nat.mul(m, p)))) &
        (({h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, Nat.mul(m, p))), Nat.add(g, owed))) & (T.Le(1n+h, Nat.mul(m, p)) | Shut))) |
      ({h == Nat.mul(5n, Nat.mul(m, p)) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, Nat.mul(m, p)), Nat.mul(k, Nat.mul(m, p))), Nat.add(g, owed)) & Shut)),
  shut: Shut -> (T.Le(1n, k) | T.Le(1n+d, e))) -> Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(k, p)), 1n+d, f):
  match come:
    case Inl{u}:
      (in, v) = u
      (back, w) = v
      fed_exact(m, owed, p, full, c, d, g, x, e, k, h, f, slow, g5, h5, new, r, er, s, in, to_paid(owed, Nat.mul(m, p), g, k, h, back))
    case Inr{u}:
      (hq, v) = u
      (lost, z) = v
      fed_over(m, owed, p, full, c, d, g, x, e, k, h, f, slow, g5, h5, new, r, er, s, hq, lost, shut(z))

# Every arrival that Arrive.bend allows leaves the line in order.
def line_fed(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, +c: Nat, +d: Nat, +g: Nat, +x: Nat, +e: Nat, +k: Nat, +h: Nat, +f: Nat, -Shut: Data, +slow: T.Le(Nat.mul(1n+c, owed), Nat.mul(m, p)), +rest: Rest(owed, Nat.mul(m, p), p, full, g, x, d, e),
  came: Arr.Arrival(g, owed, Nat.mul(m, p), k, h, Shut), +new: Last(c, d, k, e, f), shut: Shut -> (T.Le(1n, k) | T.Le(1n+d, e))) -> Going(m, owed, Nat.mul(m, p), p, full, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(k, p)), 1n+d, f):
  (+g5, op) = rest
  (+r, op2) = op
  (+er, +s) = op2
  (+h5, come) = came
  arrives(m, owed, p, full, c, d, g, x, e, k, h, f, Shut, slow, g5, h5, new, r, er, s, come, shut)

# ---- The end of a tick ----

# Two smelters worked at most: w.
def Line(+m: Nat, +owed: Nat, +full: Nat, +a: Nat, +h: Nat, +x: Nat, +w: Nat) -> Type:
  T.Le(Nat.add(a, owed), Nat.add(Nat.add(Nat.mul(m, x), h), Nat.mul(m, w))) | T.Le(1n+Nat.mul(m, full), Nat.add(Nat.mul(m, x), h))

def safe_end(+owed: Nat, +q: Nat, +p: Nat, +full: Nat, +h: Nat, +y: Nat, +x: Nat, +w: Nat, +r: Nat, +few: T.Le(w, 2n), +le: T.Le(y, Nat.add(x, w)),
  s: Safe(3n, owed, q, p, full, h, y, r)) -> Safe(1n, owed, q, p, full, h, x, r):
  match s:
    case Inl{u}:
      Inl{u}
    case Inr{u}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Times{2n, T.V{1n}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{3n}, T.Times{2n, T.V{1n}}}}, T.Plus{T.V{4n}, T.Times{5n, T.V{3n}}}}, T.Claim{T.V{5n}, T.K{2n}}, T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}], [full, r, x, p, y, w], (u, (few, (le, Unit{}))), {==})}

def line_or(+m: Nat, +owed: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +x: Nat, +w: Nat, +one: T.Le(1n, m),
  +my: T.Le(Nat.mul(m, y), Nat.add(Nat.mul(m, x), Nat.mul(m, w))), +mw: T.Le(Nat.mul(m, w), Nat.mul(2n, m)), i: OneOf(T.Le(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h)), T.Le(Nat.mul(m, Nat.add(full, 3n)), Nat.add(Nat.mul(m, y), h)))) -> Line(m, owed, full, a, h, x, w):
  match i:
    case Inl{u}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{4n}}}], [a, owed, Nat.mul(m, x), h, Nat.mul(m, w), Nat.mul(m, y)], (u, (my, Unit{})), {==})}
    case Inr{+u}:
      +u2 = {(%A.mul_comm(m, 3n) : T.Le(Nat.add(Nat.mul(m, full), _), Nat.add(Nat.mul(m, y), h))
          %A.mul_add(m, full, 3n) : T.Le(_, Nat.add(Nat.mul(m, y), h))
          u) : T.Le(Nat.add(Nat.mul(m, full), Nat.mul(3n, m)), Nat.add(Nat.mul(m, y), h))}
      Inr{T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{3n}}}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{5n}}}, T.Claim{T.V{5n}, T.Times{2n, T.V{3n}}}, T.Claim{T.K{1n}, T.V{3n}}], [Nat.mul(m, full), Nat.mul(m, x), h, m, Nat.mul(m, y), Nat.mul(m, w)], (u2, (my, (mw, (one, Unit{})))), {==})}

def line_go(+m: Nat, +owed: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +x: Nat, +w: Nat, +one: T.Le(1n, m), +few: T.Le(w, 2n), +le: T.Le(y, Nat.add(x, w)), i: OneOf(T.Le(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h)), T.Le(Nat.mul(m, Nat.add(full, 3n)), Nat.add(Nat.mul(m, y), h)))) -> Line(m, owed, full, a, h, x, w):
  +my = {(%A.mul_add(m, x, w) : T.Le(Nat.mul(m, y), _)
      A.mul_le_mul_l(m, y, Nat.add(x, w), le)) : T.Le(Nat.mul(m, y), Nat.add(Nat.mul(m, x), Nat.mul(m, w)))}
  +mw = {(%A.mul_comm(m, 2n) : T.Le(Nat.mul(m, w), _)
      A.mul_le_mul_l(m, w, 2n, few)) : T.Le(Nat.mul(m, w), Nat.mul(2n, m))}
  line_or(m, owed, full, a, h, y, x, w, one, my, mw, i)

def line_ends(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, +x: Nat, +w: Nat, +one: T.Le(1n, m), +few: T.Le(w, 2n), +le: T.Le(y, Nat.add(x, w)),
  i: Going(m, owed, q, p, full, a, h, y, d, e)) -> Rest(owed, q, p, full, h, x, d, e) & Line(m, owed, full, a, h, x, w):
  (b, op) = i
  (h5, flow) = b
  (+r, op2) = op
  (er, s) = op2
  ((h5, (r, (er, safe_end(owed, q, p, full, h, y, x, w, r, few, le, s)))), line_go(m, owed, full, a, h, y, x, w, one, few, le, flow))

# ---- In a tick ----

def pred_down(e: Nat, +n: Nat, h: T.Le(e, 1n+n)) -> T.Le(A.pred(e), n):
  match e:
    case 0n:
      A.zero_le(n)
    case 1n+z:
      h

# The visit to the belt takes one off the last deadline.
def line_seen(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, +f: Nat, +le: T.Le(f, A.pred(e)),
  i: Going(m, owed, q, p, full, a, h, y, 1n+d, e)) -> Going(m, owed, q, p, full, a, h, y, d, f):
  (b, op) = i
  (+r, op2) = op
  (er, s) = op2
  (b, (r, (A.le_trans(f, A.pred(e), Nat.add(d, r), le, pred_down(e, Nat.add(d, r), er)), s)))

# A belt that is seen again, or that holds nothing.
def line_less(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, +f: Nat, +le: T.Le(f, e),
  i: Going(m, owed, q, p, full, a, h, y, d, e)) -> Going(m, owed, q, p, full, a, h, y, d, f):
  (b, op) = i
  (+r, op2) = op
  (er, s) = op2
  (b, (r, (A.le_trans(f, e, Nat.add(d, r), le, er), s)))

# A stuck belt: the print holds so much more of the item that it is full.
def line_jams(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +d2: Nat, +e: Nat, +f: Nat, +r: Nat, +top: T.Le(f, Nat.add(d2, r)),
  +much: T.Le(Nat.add(full, Nat.add(3n, Nat.mul(2n, r))), Nat.add(y, Nat.mul(5n, p))), i: Going(m, owed, q, p, full, a, h, y, d, e)) -> Going(m, owed, q, p, full, a, h, y, d2, f):
  (b, op) = i
  (b, (r, (top, Inr{much})))

def grow_flow(+m: Nat, +owed: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +z: Nat, +mz: T.Le(Nat.mul(m, y), Nat.mul(m, z)), s: OneOf(T.Le(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h)), T.Le(Nat.mul(m, Nat.add(full, 3n)), Nat.add(Nat.mul(m, y), h)))) -> OneOf(T.Le(Nat.add(a, owed), Nat.add(Nat.mul(m, z), h)), T.Le(Nat.mul(m, Nat.add(full, 3n)), Nat.add(Nat.mul(m, z), h))):
  match s:
    case Inl{u}:
      Inl{A.le_trans(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h), Nat.add(Nat.mul(m, z), h), u, A.add_le_add_r(Nat.mul(m, y), Nat.mul(m, z), h, mz))}
    case Inr{u}:
      Inr{A.le_trans(Nat.mul(m, Nat.add(full, 3n)), Nat.add(Nat.mul(m, y), h), Nat.add(Nat.mul(m, z), h), u, A.add_le_add_r(Nat.mul(m, y), Nat.mul(m, z), h, mz))}

def grow_safe(+owed: Nat, +q: Nat, +p: Nat, +full: Nat, +h: Nat, +y: Nat, +z: Nat, +r: Nat, +le: T.Le(y, z), s: Safe(3n, owed, q, p, full, h, y, r)) -> Safe(3n, owed, q, p, full, h, z, r):
  match s:
    case Inl{u}:
      Inl{u}
    case Inr{u}:
      Inr{A.le_trans(Nat.add(full, Nat.add(3n, Nat.mul(2n, r))), Nat.add(y, Nat.mul(5n, p)), Nat.add(z, Nat.mul(5n, p)), u, A.add_le_add_r(y, z, Nat.mul(5n, p), le))}

# y may grow.
def line_grows(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, +z: Nat, +le: T.Le(y, z),
  i: Going(m, owed, q, p, full, a, h, y, d, e)) -> Going(m, owed, q, p, full, a, h, z, d, e):
  (b, op) = i
  (h5, flow) = b
  (+r, op2) = op
  (er, s) = op2
  +mz = {A.mul_le_mul_l(m, y, z, le) : T.Le(Nat.mul(m, y), Nat.mul(m, z))}
  ((h5, grow_flow(m, owed, full, a, h, y, z, mz, flow)), (r, (er, grow_safe(owed, q, p, full, h, y, z, r, le, s))))
