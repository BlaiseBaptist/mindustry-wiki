import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveTurns.bend as Tu
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The timer of an unloader as a count: at its k-th visit from now it can move an
# item. After a move that is the fifth or the sixth.

def unit(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      2097152
    case M.Nominal{}:
      11

def full(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      11439011
    case M.Nominal{}:
      60

# Five visits don't fill the timer, six do.
def Pace(+u: U32, +f: U32) -> Data:
  M.Both(M.No(T.tall32(f)), M.Both(T.Le(1n+Nat.mul(5n, T.val(u)), T.val(f)), T.Le(T.val(f), Nat.mul(6n, T.val(u)))))

def round_six(+u: U32, +f: U32, +s: Tu.Short(u), +e: T.Below(f, (Tu.two(Tu.two(u)) + Tu.two(u) : U32))) -> T.Le(T.val(f), Nat.mul(6n, T.val(u))):
  A.le_trans(T.val(f), T.val((Tu.two(Tu.two(u)) + Tu.two(u) : U32)), Nat.mul(6n, T.val(u)), T.le_val(f, (Tu.two(Tu.two(u)) + Tu.two(u) : U32), e),
    Tu.up_add(Tu.two(Tu.two(u)), Tu.two(u), 4n, 2n, u, Tu.short_four(u, s), Tu.short_two(u, s), Tu.up_four(u, s), Tu.up_two(u, s)))

def pace_of(+u: U32, +f: U32, +s: Tu.Short(u), +t: M.No(T.tall32(f)), +e: T.Under((Tu.two(Tu.two(u)) + u : U32), f), +g: T.Below(f, (Tu.two(Tu.two(u)) + Tu.two(u) : U32))) -> Pace(u, f):
  (t, (Tu.round_rest(u, f, s, e), round_six(u, f, s, g)))

# Under a name, for the checker would unfold the numbers.
def pace_at(+t: M.Timing, +u: U32, +f: U32, +eu: {unit(t) == u : U32}, +ef: {full(t) == f : U32}, +h: Pace(u, f)) -> Pace(unit(t), full(t)):
  %Equal.sym(U32, unit(t), u, eu) : Pace(_, full(t))
  %Equal.sym(U32, full(t), f, ef) : Pace(u, _)
  h

def pace(t: M.Timing) -> Pace(unit(t), full(t)):
  match t:
    case M.Float{}:
      pace_at(M.Float{}, 2097152, 11439011, {==}, {==}, pace_of(2097152, 11439011, ({==}, ({==}, ({==}, {==}))), {==}, {==}, {==}))
    case M.Nominal{}:
      pace_at(M.Nominal{}, 11, 60, {==}, {==}, pace_of(11, 60, ({==}, ({==}, ({==}, {==}))), {==}, {==}, {==}))

# p + 1 visits to go.
def Fills(+x: Nat, +p: Nat, +u: Nat, +f: Nat) -> Data:
  M.Both(T.Le(f, Nat.add(x, Nat.mul(1n+p, u))), St.OneOf({p == 0n : Nat}, T.Le(1n+Nat.add(x, Nat.mul(p, u)), f)))

def Clock(+u: U32, +f: U32, +time: U32, k: Nat) -> Data:
  match k:
    case 0n:
      Empty
    case 1n++p:
      M.Both(T.Le(T.val(time), T.val(f)), M.Both(T.Le(1n+p, 6n), Fills(T.val(time), p, T.val(u), T.val(f))))

def small(+u: U32, +f: U32, +time: U32, h: Pace(u, f), +l: T.Le(T.val(time), T.val(f))) -> Tu.Small(time, u, f):
  (tf, (+a, b)) = h
  (tf, (l, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.Times{5n, T.V{0n}}}, T.V{1n}}], [T.val(u), T.val(f)], (a, Unit{}), {==})))

# ---- The timer winds ----

def succ_zero(+q: Nat, +e: {1n+q == 0n : Nat}) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(0n, 0n), False{}, {==}, (%e : {Nat.is_eq(_, 0n) == False{} : Bool}
    {==})))

def near(+x: Nat, +q: Nat, +u: Nat, +f: Nat, +y: Nat, +hi: T.Le(y, Nat.add(x, u)), b: St.OneOf({1n+q == 0n : Nat}, T.Le(1n+Nat.add(x, Nat.mul(1n+q, u)), f))) -> St.OneOf({q == 0n : Nat}, T.Le(1n+Nat.add(y, Nat.mul(q, u)), f)):
  match b:
    case Inl{e}:
      Empty.absurd(St.OneOf({q == 0n : Nat}, T.Le(1n+Nat.add(y, Nat.mul(q, u)), f)), succ_zero(q, e))
    case Inr{+c}:
      Inr{T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.V{4n}}}, T.V{0n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.V{0n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [f, x, u, y, Nat.mul(q, u)], (c, (hi, Unit{})), {==})}

def fills_on(+x: Nat, p: Nat, +u: Nat, +f: Nat, +y: Nat, +lo: T.Le(Nat.add(x, u), y), +hi: T.Le(y, Nat.add(x, u)), +run: T.Le(1n+y, f), h: Fills(x, p, u, f)) -> Sigma<&2, &2, Nat, +q => M.Both({p == 1n+q : Nat}, Fills(y, q, u, f))>:
  match p:
    case 0n:
      (+a, b) = h
      Empty.absurd(Sigma<&2, &2, Nat, +q => M.Both({0n == 1n+q : Nat}, Fills(y, q, u, f))>, M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}},
        [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{3n}}, T.V{0n}}], [f, x, u, y], (a, (lo, (run, Unit{}))), {==})))
    case 1n++q:
      (+a, b) = h
      (q, ({==}, (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{4n}}}}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}], [f, x, u, y, Nat.mul(q, u)], (a, (lo, Unit{})), {==}),
        near(x, q, u, f, y, hi, b))))

# Wound: one visit less to go.
def Wound(+u: U32, +f: U32, +time: U32, +k: Nat) -> Data:
  Sigma<&2, &2, Nat, +q => M.Both({k == 2n+q : Nat}, Clock(u, f, (time + u : U32), 1n+q))>

def wound_go(+u: U32, +f: U32, +time: U32, +p: Nat, +l: T.Le(1n+p, 6n), +run: T.Le(1n+T.val((time + u : U32)), T.val(f)), x: Sigma<&2, &2, Nat, +q => M.Both({p == 1n+q : Nat}, Fills(T.val((time + u : U32)), q, T.val(u), T.val(f)))>) -> Wound(u, f, time, 1n+p):
  (+q, (+e, h)) = x
  (q, (Equal.cong(Nat, Nat, z => 1n+z, p, 1n+q, e), (A.le_trans(T.val((time + u : U32)), 1n+T.val((time + u : U32)), T.val(f), A.le_succ(T.val((time + u : U32))), run),
    (A.le_trans(1n+q, 2n+q, 6n, A.le_succ(1n+q), (%e : T.Le(1n+_, 6n)
      l)), h))))

def wound_in(+u: U32, +f: U32, +time: U32, +p: Nat, +pa: Pace(u, f), +run: M.Yes(U32.is_lt((time + u : U32), f)), h: Clock(u, f, time, 1n+p)) -> Wound(u, f, time, 1n+p):
  (+a, (+b, c)) = h
  +sm = {small(u, f, time, pa, a) : Tu.Small(time, u, f)}
  +r = {T.lt_val((time + u : U32), f, run) : T.Le(1n+T.val((time + u : U32)), T.val(f))}
  wound_go(u, f, time, p, b, r, fills_on(T.val(time), p, T.val(u), T.val(f), T.val((time + u : U32)), Tu.sum_least(time, u, f, sm), Tu.sum_most(time, u, f, sm), r, c))

def wound(+u: U32, +f: U32, +time: U32, k: Nat, +pa: Pace(u, f), +h: Clock(u, f, time, k), +run: M.Yes(U32.is_lt((time + u : U32), f))) -> Wound(u, f, time, k):
  match k:
    case 0n:
      Empty.absurd(Wound(u, f, time, 0n), h)
    case 1n++p:
      wound_in(u, f, time, p, pa, run, h)

# ---- It is full ----

def one_not(+x: Nat, +q: Nat, +u: Nat, +f: Nat, +y: Nat, +hi: T.Le(y, Nat.add(x, u)), +top: T.Le(f, y), b: St.OneOf({1n+q == 0n : Nat}, T.Le(1n+Nat.add(x, Nat.mul(1n+q, u)), f))) -> {2n+q == 1n : Nat}:
  match b:
    case Inl{e}:
      Empty.absurd({2n+q == 1n : Nat}, succ_zero(q, e))
    case Inr{+c}:
      Empty.absurd({2n+q == 1n : Nat}, M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}},
        [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.V{0n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{0n}, T.V{3n}}], [f, x, u, y, Nat.mul(q, u)], (c, (hi, (top, Unit{}))), {==})))

def one_left(+x: Nat, p: Nat, +u: Nat, +f: Nat, +y: Nat, +hi: T.Le(y, Nat.add(x, u)), +top: T.Le(f, y), h: Fills(x, p, u, f)) -> {1n+p == 1n : Nat}:
  match p:
    case 0n:
      {==}
    case 1n++q:
      (a, b) = h
      one_not(x, q, u, f, y, hi, top, b)

def at_in(+u: U32, +f: U32, +time: U32, +p: Nat, +pa: Pace(u, f), +run: M.No(U32.is_lt((time + u : U32), f)), h: Clock(u, f, time, 1n+p)) -> M.Both({1n+p == 1n : Nat}, T.Le(T.val(time), T.val(f))):
  (+a, (+b, c)) = h
  (one_left(T.val(time), p, T.val(u), T.val(f), T.val((time + u : U32)), Tu.sum_most(time, u, f, small(u, f, time, pa, a)), T.nlt_val((time + u : U32), f, run), c), a)

def at_one(+u: U32, +f: U32, +time: U32, k: Nat, +pa: Pace(u, f), +h: Clock(u, f, time, k), +run: M.No(U32.is_lt((time + u : U32), f))) -> M.Both({k == 1n : Nat}, T.Le(T.val(time), T.val(f))):
  match k:
    case 0n:
      Empty.absurd(M.Both({0n == 1n : Nat}, T.Le(T.val(time), T.val(f))), h)
    case 1n++p:
      at_in(u, f, time, p, pa, run, h)

# Nothing moves: it stays full.
def stays(+u: U32, +f: U32, +time: U32, +run: M.No(U32.is_lt((time + u : U32), f))) -> Clock(u, f, M.lower((time + u : U32), f), 1n):
  (Tu.pick_most(U32.is_lt(f, (time + u : U32)), (time + u : U32), f, {==}), ({==},
    (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.V{1n}}], [T.val(f), T.val(M.lower((time + u : U32), f)), T.val(u)],
      (Tu.pick_least(U32.is_lt(f, (time + u : U32)), f, (time + u : U32), T.val(f), A.le_refl(T.val(f)), T.nlt_val((time + u : U32), f, run)), Unit{}), {==}), Inl{{==}})))

# An item moved.
def Again(+u: U32, +f: U32, +y: U32) -> Data:
  Sigma<&2, &2, Nat, +k => M.Both(M.Both(T.Le(5n, k), T.Le(k, 6n)), Clock(u, f, y, k))>

def again_go(b: Bool, +u: U32, +f: U32, +y: U32, +yf: T.Le(T.val(y), T.val(f)), +yu: T.Le(T.val(y), T.val(u)), +r5: T.Le(1n+Nat.mul(5n, T.val(u)), T.val(f)), +r6: T.Le(T.val(f), Nat.mul(6n, T.val(u))),
  +e: {Nat.is_le(T.val(f), Nat.add(T.val(y), Nat.mul(5n, T.val(u)))) == b : Bool}) -> Again(u, f, y):
  match b:
    case True{}:
      (5n, (({==}, {==}), (yf, ({==}, (e, Inr{T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Times{4n, T.V{1n}}}}, T.V{2n}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.Times{5n, T.V{1n}}}, T.V{2n}}], [T.val(y), T.val(u), T.val(f)], (yu, (r5, Unit{})), {==})})))))
    case False{}:
      (6n, (({==}, {==}), (yf, ({==}, (T.lin(T.Claim{T.V{2n}, T.Plus{T.V{0n}, T.Times{6n, T.V{1n}}}}, [T.Claim{T.V{2n}, T.Times{6n, T.V{1n}}}], [T.val(y), T.val(u), T.val(f)], (r6, Unit{}), {==}),
        Inr{(%A.lt_succ_le(Nat.add(T.val(y), Nat.mul(5n, T.val(u))), T.val(f)) : M.Yes(_)
          A.lt_of_le_false(T.val(f), Nat.add(T.val(y), Nat.mul(5n, T.val(u))), e))})))))

def again(+u: U32, +f: U32, +time: U32, +pa: Pace(u, f), +l: T.Le(T.val(time), T.val(f)), +run: M.No(U32.is_lt((time + u : U32), f))) -> Again(u, f, ((time + u : U32) - f : U32)):
  +sm = {small(u, f, time, pa, l) : Tu.Small(time, u, f)}
  +y = {((time + u : U32) - f : U32) : U32}
  +up = {Tu.over_most(time, u, f, sm, run) : T.Le(Nat.add(T.val(((time + u : U32) - f : U32)), T.val(f)), Nat.add(T.val(time), T.val(u)))}
  +yu = {T.lin(T.Claim{T.V{0n}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{1n}, T.V{3n}}], [T.val(y), T.val(time), T.val(u), T.val(f)], (up, (l, Unit{})), {==}) : T.Le(T.val(y), T.val(u))}
  again_go(Nat.is_le(T.val(f), Nat.add(T.val(y), Nat.mul(5n, T.val(u)))), u, f, y, A.le_trans(T.val(y), T.val(u), T.val(f), yu, Tu.small_unit(time, u, f, sm)), yu, M.fst(T.Le(1n+Nat.mul(5n, T.val(u)), T.val(f)), T.Le(T.val(f), Nat.mul(6n, T.val(u))), M.snd(M.No(T.tall32(f)), M.Both(T.Le(1n+Nat.mul(5n, T.val(u)), T.val(f)), T.Le(T.val(f), Nat.mul(6n, T.val(u)))), pa)), M.snd(T.Le(1n+Nat.mul(5n, T.val(u)), T.val(f)), T.Le(T.val(f), Nat.mul(6n, T.val(u))), M.snd(M.No(T.tall32(f)), M.Both(T.Le(1n+Nat.mul(5n, T.val(u)), T.val(f)), T.Le(T.val(f), Nat.mul(6n, T.val(u)))), pa)), {==})
