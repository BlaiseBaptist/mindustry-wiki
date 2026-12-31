import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T
import ./KilnTrio.bend as Tr
import ./TwoRuns.bend as Two

# The outlet belt of kilns B and C in the 6x3 with three kilns, a titanium conveyor: one kiln
# fills it from behind, the other from the side. How far the last item is from the end, what a
# visit and a push do to that, and when both entrances are open. After TwoRuns' laws for a plain
# conveyor. Written by explore/metaglass/three/belt.py.

# ---- How far an item is from the end: del_s(d) is what d visits cover, and the last visit's rest ----

def dels_s() -> +List<U32>:
  [63834304, 106837632, 149840960, 192844288, 235847616, 278850944, 321854272, 364857600, 407860928, 450864256, 493867584, 536870912, 579874240, 622877568, 665880896, 708884224, 751887552, 794890880, 837894208, 880897536, 923900864, 966904192, 1009907520, 1052910848, 1095914176, 1138917504, 1181920832, 1224924160, 1267927488, 1310930816]

def dels12_s() -> +List<U32>:
  [278850944, 321854272, 364857600, 407860928, 450864256, 493867584, 536870912, 579874240, 622877568, 665880896, 708884224, 751887552, 794890880, 837894208, 880897536, 923900864, 966904192, 1009907520, 1052910848, 1095914176, 1138917504, 1181920832, 1224924160, 1267927488, 1310930816]

def del_s(d: Nat) -> U32:
  T.lim_at(d, 20830976, dels_s())

def k_off() -> M.No(T.tall32(20830976)):
  {==}

def falls_s(xs: +List<U32>, +low: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, rest}:
      Bool.not(T.tall32(x)) && (U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)))

def falls_ok_s() -> M.Yes(falls_s(dels_s(), 20830976)):
  {==}

def del_nt_s(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls_s(xs, low))) -> M.No(T.tall32(T.lim_at(d, low, xs))):
  match d:
    case 0n:
      tl
    case 1n+p:
      match xs:
        case Nil{}:
          tl
        case Con{+x, +rest}:
          del_nt_s(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 43003328 : U32)), falls_s(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)), ok))))

def del_up_s(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls_s(xs, low))) -> T.Below(T.lim_at(d, low, xs), T.lim_at(1n+d, low, xs)):
  match d:
    case 0n:
      match xs:
        case Nil{}:
          Two.below_refl_f(low)
        case Con{+x, +rest}:
          M.left(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)), ok))
    case 1n+p:
      match xs:
        case Nil{}:
          Two.below_refl_f(low)
        case Con{+x, +rest}:
          del_up_s(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 43003328 : U32)), falls_s(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)), ok))))

def del_step_s(d: Nat, +low: U32, xs: +List<U32>, +tl: M.No(T.tall32(low)), +ok: M.Yes(falls_s(xs, low))) ->
    T.Below(T.lim_at(1n+d, low, xs), (T.lim_at(d, low, xs) + 43003328 : U32)):
  match d:
    case 0n:
      match xs:
        case Nil{}:
          Two.self_add_f(low, 43003328, tl, Two.k5_f())
        case Con{+x, +rest}:
          M.left(U32.is_le(x, (low + 43003328 : U32)), falls_s(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)), ok)))
    case 1n+p:
      match xs:
        case Nil{}:
          Two.self_add_f(low, 43003328, tl, Two.k5_f())
        case Con{+x, +rest}:
          del_step_s(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)), ok)),
            M.right(U32.is_le(x, (low + 43003328 : U32)), falls_s(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)), ok))))

def del_ge_s(d: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(falls_s(xs, low))) -> T.Below(low, T.lim_at(d, low, xs)):
  match d:
    case 0n:
      Two.below_refl_f(low)
    case 1n+(+p):
      match xs:
        case Nil{}:
          Two.below_refl_f(low)
        case Con{+x, +rest}:
          T.below_trans(low, x, T.lim_at(p, x, rest),
            M.left(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)), ok)),
            del_ge_s(p, x, rest, M.right(U32.is_le(x, (low + 43003328 : U32)), falls_s(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)), ok)))))

def del_mono_at_s(a: Nat, b: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(falls_s(xs, low)), h: Two.Le_f(a, b)) ->
    T.Below(T.lim_at(a, low, xs), T.lim_at(b, low, xs)):
  match a b:
    case 0n q:
      del_ge_s(q, low, xs, ok)
    case 1n+p 0n:
      Empty.absurd(T.Below(T.lim_at(1n+p, low, xs), low), M.clash(h))
    case 1n+p 1n+q:
      match xs:
        case Nil{}:
          Two.below_refl_f(low)
        case Con{+x, +rest}:
          del_mono_at_s(p, q, x, rest, M.right(U32.is_le(x, (low + 43003328 : U32)), falls_s(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + 43003328 : U32)) && falls_s(rest, x)), ok))), h)

def del_tall_s(+d: Nat) -> M.No(T.tall32(del_s(d))):
  del_nt_s(d, 20830976, dels_s(), k_off(), falls_ok_s())

def del_mono_s(+a: Nat, +b: Nat, h: Two.Le_f(a, b)) -> T.Below(del_s(a), del_s(b)):
  del_mono_at_s(a, b, 20830976, dels_s(), falls_ok_s(), h)

def del_next_s(+d: Nat) -> T.Below(del_s(1n+d), (del_s(d) + 43003328 : U32)):
  del_step_s(d, 20830976, dels_s(), k_off(), falls_ok_s())

def far_s(xa: +List<U32>, xb: +List<U32>, +la: U32, +lb: U32) -> Bool:
  match xa xb:
    case Con{+x, ra} Con{+y, rb}:
      U32.is_le((la + 214748464 : U32), lb) && far_s(ra, rb, x, y)
    case _ _:
      U32.is_le((la + 214748464 : U32), lb)

def far_ok_s() -> M.Yes(far_s(dels_s(), dels12_s(), 20830976, 235847616)):
  {==}

def far_at_s(d: Nat, +la: U32, xa: +List<U32>, +lb: U32, xb: +List<U32>, +ok: M.Yes(far_s(xa, xb, la, lb)),
  +fa: Two.Le_f(d, T.size_of(xa)), +fb: Two.Le_f(d, T.size_of(xb))) -> T.Below((T.lim_at(d, la, xa) + 214748464 : U32), T.lim_at(d, lb, xb)):
  match d:
    case 0n:
      match xa xb:
        case Con{+x, +ra} Con{+y, +rb}:
          M.left(U32.is_le((la + 214748464 : U32), lb), far_s(ra, rb, x, y), ok)
        case Con{x, ra} Nil{}:
          ok
        case Nil{} rb:
          ok
    case 1n+p:
      match xa xb:
        case Con{+x, +ra} Con{+y, +rb}:
          far_at_s(p, x, ra, y, rb, M.right(U32.is_le((la + 214748464 : U32), lb), far_s(ra, rb, x, y), ok), fa, fb)
        case Con{x, ra} Nil{}:
          Empty.absurd(T.Below((T.lim_at(1n+p, la, Con{x, ra}) + 214748464 : U32), lb), M.clash(fb))
        case Nil{} rb:
          Empty.absurd(T.Below((la + 214748464 : U32), T.lim_at(1n+p, lb, rb)), M.clash(fa))

def del_far_s(+d: Nat, +fit: Two.Le_f(d, 25n)) -> T.Below((del_s(d) + 214748464 : U32), del_s(5n+d)):
  far_at_s(d, 20830976, dels_s(), 235847616, dels12_s(), far_ok_s(), T.lin(T.Claim{T.V{0n}, T.K{30n}}, [T.Claim{T.V{0n}, T.K{25n}}], [d], (fit, Unit{}), {==}), fit)

def pos_s(d: Nat, p: U32) -> Data:
  T.Below(M.one(), (p + del_s(d) : U32))

def pos_new_s() -> pos_s(12n, 0):
  {==}

def pos_mono_s(+d: Nat, +e: Nat, +p: U32, +tp: T.Below(p, M.one()), +le: Two.Le_f(d, e), +h: pos_s(d, p)) -> pos_s(e, p):
  T.below_trans(M.one(), (p + del_s(d) : U32), (p + del_s(e) : U32), h,
    Two.add_le_f(p, del_s(d), p, del_s(e), T.small(p, M.one(), tp, Two.k1_f()), del_tall_s(e), Two.below_refl_f(p), del_mono_s(d, e, le)))

def lead_far_s(+p: U32, +d: Nat, +tp: T.Below(p, M.one()), +h: pos_s(1n+d, p)) -> pos_s(d, M.lead(p, Two.speed_f(), M.one())):
  Two.lead_gen_f(p, Two.speed_f(), 43003328, del_s(1n+d), del_s(d), tp, Two.k14_f(), Two.k15_f(), Two.k5_f(), del_tall_s(1n+d), del_tall_s(d), Two.k16_f(), h, del_next_s(d))

def free_of_s(dq: Nat, +m: Nat, h: Two.Le_f(A.pred(dq), m)) -> T.Below(del_s(dq), (del_s(m) + 43003328 : U32)):
  match dq:
    case 0n:
      T.below_trans(del_s(0n), del_s(m), (del_s(m) + 43003328 : U32), del_mono_s(0n, m, A.zero_le(m)), Two.self_add_f(del_s(m), 43003328, del_tall_s(m), Two.k5_f()))
    case 1n+(+k):
      T.below_trans(del_s(1n+k), (del_s(k) + 43003328 : U32), (del_s(m) + 43003328 : U32), del_next_s(k),
        T.shift_le(del_s(k), del_s(m), 43003328, del_tall_s(m), Two.k5_f(), del_mono_s(k, m, h)))

def follow_far_s(+q: U32, +ahead: U32, +dq: Nat, +dp: Nat, +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()),
  +hq: pos_s(dq, q), +hp: pos_s(dp, ahead), +fit: Two.Le_f(dp, 25n)) -> pos_s(Two.mx_f(A.pred(dq), 5n+dp), M.follow(q, ahead, Two.speed_f(), M.one())):
  +m = {Two.mx_f(A.pred(dq), 5n+dp) : Nat}
  Two.follow_gen_f(q, ahead, M.gap(), Two.speed_f(), 43003328, 214748464, del_s(dq), del_s(dp), del_s(m), tq, ta, Two.k14_f(), Two.k15_f(), Two.k5_f(), Two.k17_f(), Two.k18_f(),
    del_tall_s(dq), del_tall_s(dp), del_tall_s(m), Two.k16_f(), Two.k19_f(), hq, hp, free_of_s(dq, m, Two.le_mx_l_f(A.pred(dq), 5n+dp)),
    T.below_trans((del_s(dp) + 214748464 : U32), del_s(5n+dp), del_s(m), del_far_s(dp, fit), del_mono_s(5n+dp, m, Two.le_mx_r_f(A.pred(dq), 5n+dp))))

def pos_low_s(+d: Nat, +a: U32, +b: U32, ha: pos_s(d, a), hb: pos_s(d, b)) -> pos_s(d, M.lower(a, b)):
  Two.pos_pick_f(U32.is_lt(b, a), M.one(), b, a, del_s(d), hb, ha)

def At_s(d: Nat, +p: U32) -> Data:
  M.Both(T.Below(p, M.one()), pos_s(d, p))

def at_in_s(-d: Nat, +p: U32, h: At_s(d, p)) -> T.Below(p, M.one()):
  (a, b) = h
  a

def at_pos_s(-d: Nat, +p: U32, h: At_s(d, p)) -> pos_s(d, p):
  (a, b) = h
  b

def at_up_s(+d: Nat, +e: Nat, +p: U32, +le: T.Le(d, e), +h: At_s(d, p)) -> At_s(e, p):
  (at_in_s(d, p, h), pos_mono_s(d, e, p, at_in_s(d, p, h), le, at_pos_s(d, p, h)))

def at_any_s(+d: Nat, +p: U32, +tp: T.Below(p, M.one()), +le: T.Le(12n, d)) -> At_s(d, p):
  (tp, pos_mono_s(12n, d, p, tp, le, T.below_trans(M.one(), (0 + del_s(12n) : U32), (p + del_s(12n) : U32), pos_new_s(),
    T.shift_le(0, p, del_s(12n), T.small(p, M.one(), tp, Two.k1_f()), del_tall_s(12n), Two.zero_low_f(p)))))

def at_lead_s(+p: U32, +d: Nat, +h: At_s(1n+d, p)) -> At_s(d, M.lead(p, Tr.fast(), M.one())):
  (Two.in_belt_f(M.lead(p, Tr.fast(), M.one()), M.lead_ok(p, Tr.fast(), M.one())), lead_far_s(p, d, at_in_s(1n+d, p, h), at_pos_s(1n+d, p, h)))

def at_follow_s.if(b: Bool, +q: U32, +p: U32, +d: Nat, +e: {Nat.is_le(d, 25n) == b : Bool}, +hq: At_s(6n+d, q), +hp: At_s(d, p)) ->
    At_s(5n+d, M.follow(q, p, Tr.fast(), M.one())):
  match b:
    case True{}:
      +to = {Two.in_belt_f(M.follow(q, p, Tr.fast(), M.one()), M.follow_ok(q, p, Tr.fast(), M.one())) : T.Below(M.follow(q, p, Tr.fast(), M.one()), M.one())}
      (to, pos_mono_s(Two.mx_f(5n+d, 5n+d), 5n+d, M.follow(q, p, Tr.fast(), M.one()), to, Two.same_pk_f(Nat.is_le(5n+d, 5n+d), 5n+d),
        follow_far_s(q, p, 6n+d, d, at_in_s(6n+d, q, hq), at_in_s(d, p, hp), at_pos_s(6n+d, q, hq), at_pos_s(d, p, hp), e)))
    case False{}:
      at_any_s(5n+d, M.follow(q, p, Tr.fast(), M.one()), Two.in_belt_f(M.follow(q, p, Tr.fast(), M.one()), M.follow_ok(q, p, Tr.fast(), M.one())),
        T.lin(T.Claim{T.K{12n}, T.Plus{T.K{5n}, T.V{0n}}}, [T.Claim{T.K{26n}, T.V{0n}}], [d], (A.succ_le_of_lt(25n, d, A.lt_of_le_false(d, 25n, e)), Unit{}), {==}))

def at_follow_s(+q: U32, +p: U32, +d: Nat, +hq: At_s(6n+d, q), +hp: At_s(d, p)) -> At_s(5n+d, M.follow(q, p, Tr.fast(), M.one())):
  at_follow_s.if(Nat.is_le(d, 25n), q, p, d, {==}, hq, hp)

def at_low_s(+d: Nat, +a: U32, +b: U32, +ha: At_s(d, a), +hb: At_s(d, b)) -> At_s(d, M.lower(a, b)):
  (T.below_trans(M.lower(a, b), a, M.one(), Two.low_l_f(a, b), at_in_s(d, a, ha)), pos_low_s(d, a, b, at_pos_s(d, a, ha), at_pos_s(d, b, hb)))

def at_lead0_s(+p: U32, +h: At_s(0n, p)) -> At_s(0n, M.lead(p, Tr.fast(), M.one())):
  at_lead_s(p, 0n, at_up_s(0n, 1n, p, {==}, h))

def k_last() -> T.Below(del_s(0n), (0 + 43003328 : U32)):
  {==}

def leaves(+p: U32, +h: At_s(0n, p)) -> T.Below(M.one(), M.lead(p, Tr.fast(), M.one())):
  +r = {M.lead(p, Tr.fast(), M.one()) : U32}
  +tr = {Two.in_belt_f(r, M.lead_ok(p, Tr.fast(), M.one())) : T.Below(r, M.one())}
  Two.add_zero_f(M.one(), r, 0, T.small(r, M.one(), tr, Two.k1_f()), Two.k4_f(), Two.k13_f(),
    Two.lead_gen_f(p, Two.speed_f(), 43003328, del_s(0n), 0, at_in_s(0n, p, h), Two.k14_f(), Two.k15_f(), Two.k5_f(), del_tall_s(0n), Two.k4_f(), Two.k16_f(), at_pos_s(0n, p, h), k_last()))

def k_side() -> M.No(T.tall32(M.side_gap())):
  {==}

# Within 3 the item is past both entrances.
def past_side.if(c: Bool, +lo: U32, +d: Nat, +le: T.Le(d, 3n), +h: At_s(d, lo), +e: {U32.is_lt(M.side_gap(), lo) == c : Bool}) -> M.Yes(c):
  match c:
    case True{}:
      {==}
    case False{}:
      T.below_trans(M.one(), (lo + del_s(3n) : U32), (M.side_gap() + del_s(3n) : U32), pos_mono_s(d, 3n, lo, at_in_s(d, lo, h), le, at_pos_s(d, lo, h)),
        T.shift_le(lo, M.side_gap(), del_s(3n), k_side(), del_tall_s(3n), Two.nlt_below_f(M.side_gap(), lo, e)))

def past_side(+lo: U32, +d: Nat, +le: T.Le(d, 3n), +h: At_s(d, lo)) -> M.Yes(U32.is_lt(M.side_gap(), lo)):
  past_side.if(U32.is_lt(M.side_gap(), lo), lo, d, le, h, {==})

def past_back(+lo: U32, +d: Nat, +le: T.Le(d, 3n), +h: At_s(d, lo)) -> M.Yes(U32.is_le(M.gap(), lo)):
  T.below_trans(M.gap(), M.side_gap(), lo, {==}, T.lt_le(M.side_gap(), lo, past_side(lo, d, le, h)))

def Items_s(+e: Nat, b: Two.Pos) -> Data:
  match b:
    case Two.P0{}:
      Unit
    case Two.P1{+p}:
      At_s(e, p)
    case Two.P2{+p, +q}:
      M.Both(At_s(e, p), At_s(5n+e, q))
    case Two.P3{+p, +q, +r}:
      M.Both(At_s(e, p), M.Both(At_s(5n+e, q), At_s(10n+e, r)))

def len_s(+e: Nat, b: Two.Pos) -> Nat:
  match b:
    case Two.P0{}:
      0n
    case Two.P1{p}:
      e
    case Two.P2{p, q}:
      5n+e
    case Two.P3{p, q, r}:
      10n+e

def Belt_s(+e: Nat, +b: Two.Pos, +lo: U32) -> Data:
  M.Both(Items_s(e, b), At_s(len_s(e, b), lo))

def Some_s(+u: Nat, +b: Two.Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_s(e, b, lo), T.Le(len_s(e, b), u))>

def low_one_s() -> At_s(0n, M.one()):
  (Two.below_refl_f(M.one()), {==})

def Newer_s(+t: Nat, +n: Nat, +b: Two.Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_s(e, b, lo), M.Both(T.Le(12n, len_s(e, b)), M.Both(T.Le(t, len_s(e, b)), M.Both(Either<&2, &2, T.Le(len_s(e, b), 12n), T.Le(len_s(e, b), 5n+t)>, {Two.size(b) == 1n+n : Nat}))))>

def newer_s(open: Bool, b: Two.Pos, +y: U32, +ty: T.Below(y, M.one()), +e: Nat, +lo: U32, +c: M.Yes(Two.can(open, b)), +h: Belt_s(e, b, lo)) -> Newer_s(len_s(e, b), Two.size(b), Two.pushed(b, y), lo):
  match open b:
    case True{} Two.P0{}:
      (+h1, +hl) = h
      (12n, ((at_any_s(12n, y, ty, {==}), at_up_s(0n, 12n, lo, {==}, hl)), ({==}, ({==}, (Inl{{==}}, {==})))))
    case True{} Two.P1{+p}:
      (+hp, +hl) = h
      +d = {Two.mx_o(e, 7n) : Nat}
      +le = {Two.le_mx_l_o(e, 7n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(5n, 7n, d, Two.le_mx_r_o(e, 7n)) : T.Le(12n, 5n+d)}
      +up = {A.le_trans(e, d, 5n+d, le, A.le_add_l(5n, d)) : T.Le(e, 5n+d)}
      (d, (((at_up_s(e, d, p, le, hp), at_any_s(5n+d, y, ty, l8)), at_up_s(e, 5n+d, lo, up, hl)), (l8, (up, (Two.mx_side(e, 7n), {==})))))
    case True{} Two.P2{+p, +q}:
      (+h1, +hl) = h
      (+hp, +hq) = h1
      +d = {Two.mx_o(e, 2n) : Nat}
      +le = {Two.le_mx_l_o(e, 2n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(10n, 2n, d, Two.le_mx_r_o(e, 2n)) : T.Le(12n, 10n+d)}
      +up = {A.le_trans(e, d, 5n+d, le, A.le_add_l(5n, d)) : T.Le(e, 5n+d)}
      (d, (((at_up_s(e, d, p, le, hp), (at_up_s(5n+e, 5n+d, q, le, hq), at_any_s(10n+d, y, ty, l8))), at_up_s(5n+e, 10n+d, lo, up, hl)), (l8, (up, (Two.mx_side(e, 2n), {==})))))
    case True{} Two.P3{p, q, r}:
      Two.is_clash(Newer_s(len_s(e, Two.P3{p, q, r}), 3n, Two.P3{p, q, r}, lo), c)
    case False{} b:
      Two.is_clash(Newer_s(len_s(e, b), Two.size(b), Two.pushed(b, y), lo), c)

def Far_s(+tt: Nat, +b: Two.Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_s(e, b, lo), T.Le(len_s(e, b), tt))>

def Newest_s(+t: Nat, +n: Nat, +b: Two.Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +u => M.Both(Far_s(u, b, lo), M.Both(T.Le(12n, u), M.Both(T.Le(t, u), M.Both(Either<&2, &2, T.Le(u, 12n), T.Le(u, 5n+t)>, {Two.size(b) == 1n+n : Nat}))))>

def top_side_s.if(c: Bool, +t: Nat, +n: Nat, +n1: Nat, +e: Nat, +b: Two.Pos, +lo: U32, +q: {Nat.is_le(12n, 5n+t) == c : Bool}, +le: T.Le(n1, t), +hb: Belt_s(e, b, lo), +up: Either<&2, &2, T.Le(len_s(e, b), 12n), T.Le(len_s(e, b), 5n+n1)>, +sz: {Two.size(b) == 1n+n : Nat}) -> Newest_s(t, n, b, lo):
  match c up:
    case True{} Inl{+a}:
      (5n+t, ((e, (hb, A.le_trans(len_s(e, b), 12n, 5n+t, a, q))), (q, (A.le_add_l(5n, t), (Inr{A.le_refl(t)}, sz)))))
    case True{} Inr{+a}:
      (5n+t, ((e, (hb, A.le_trans(len_s(e, b), 5n+n1, 5n+t, a, le))), (q, (A.le_add_l(5n, t), (Inr{A.le_refl(t)}, sz)))))
    case False{} Inl{+a}:
      (12n, ((e, (hb, a)), ({==}, (T.lin(T.Claim{T.V{0n}, T.K{12n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{5n}, T.V{0n}}}, T.K{12n}}], [t], (A.succ_le_of_lt(5n+t, 12n, A.lt_of_le_false(12n, 5n+t, q)), Unit{}), {==}), (Inl{{==}}, sz)))))
    case False{} Inr{+a}:
      (12n, ((e, (hb, T.lin(T.Claim{T.V{0n}, T.K{12n}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{1n}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{5n}, T.V{2n}}}, T.K{12n}}], [len_s(e, b), n1, t], (a, (le, (A.succ_le_of_lt(5n+t, 12n, A.lt_of_le_false(12n, 5n+t, q)), Unit{}))), {==}))),
        ({==}, (T.lin(T.Claim{T.V{0n}, T.K{12n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{5n}, T.V{0n}}}, T.K{12n}}], [t], (A.succ_le_of_lt(5n+t, 12n, A.lt_of_le_false(12n, 5n+t, q)), Unit{}), {==}), (Inl{{==}}, sz)))))

def newest_in_s(+t: Nat, +n: Nat, +n1: Nat, +b: Two.Pos, +lo: U32, +le: T.Le(n1, t), +h: Newer_s(n1, n, b, lo)) -> Newest_s(t, n, b, lo):
  (+e, +h1) = h
  (+hb, +h2) = h1
  (a, +h3) = h2
  (b1, +h4) = h3
  (+up, +sz) = h4
  top_side_s.if(Nat.is_le(12n, 5n+t), t, n, n1, e, b, lo, {==}, le, hb, up, sz)

def newest_s(+open: Bool, +b: Two.Pos, +y: U32, +ty: T.Below(y, M.one()), +t: Nat, +lo: U32, +c: M.Yes(Two.can(open, b)), +h: Far_s(t, b, lo)) -> Newest_s(t, Two.size(b), Two.pushed(b, y), lo):
  (+e, +h1) = h
  (+hb, +le) = h1
  newest_in_s(t, Two.size(b), len_s(e, b), Two.pushed(b, y), lo, le, newer_s(open, b, y, ty, e, lo, c, hb))

# s: metaglass on the belt and sold so far in this tick.
def Sent(+s: Nat, +u: Nat, o: Tr.Sold) -> Data:
  match o:
    case Tr.Sold{+x, +b, +lo}:
      M.Both(Two.Same(Nat.add(x, Two.size(b)), s), Some_s(u, b, lo))

def sl1_ok(end: Bool, +x: Nat, +p: U32, +d: Nat, +s: Nat, +hs: Two.Same(Nat.add(x, 1n), s), +hp: At_s(d, p)) -> Sent(s, d, Tr.sl1(end, x, p)):
  match end:
    case False{}:
      (hs, (d, ((hp, hp), A.le_refl(d))))
    case True{}:
      (Two.step_one(x, 0n, s, hs), (0n, ((Unit{}, low_one_s()), A.zero_le(d))))

def sv1_ok(+x: Nat, +p: U32, +d: Nat, +s: Nat, +hs: Two.Same(Nat.add(x, 1n), s), +hp: At_s(d, p)) -> Sent(s, d, Tr.sv1(x, p)):
  sl1_ok(U32.is_le(M.one(), p), x, p, d, s, hs, hp)

def sl2_ok(end: Bool, +x: Nat, +p: U32, +q: U32, +d: Nat, +s: Nat, +hs: Two.Same(Nat.add(x, 2n), s), +hp: At_s(d, p), +hq: At_s(6n+d, q)) -> Sent(s, 5n+d, Tr.sl2(end, 43003360, x, p, q)):
  match end:
    case False{}:
      +q1 = {M.follow(q, p, Tr.fast(), M.one()) : U32}
      +h1 = {at_follow_s(q, p, d, hq, hp) : At_s(5n+d, q1)}
      (hs, (d, (((hp, h1), at_low_s(5n+d, p, q1, at_up_s(d, 5n+d, p, A.le_add_l(5n, d), hp), h1)), A.le_refl(5n+d))))
    case True{}:
      sv1_ok(1n+x, M.lead(q, Tr.fast(), M.one()), 5n+d, s, Two.step_one(x, 1n, s, hs), at_lead_s(q, 5n+d, hq))

def sv2_ok(+x: Nat, +p: U32, +q: U32, +d: Nat, +s: Nat, +hs: Two.Same(Nat.add(x, 2n), s), +hp: At_s(d, p), +hq: At_s(6n+d, q)) -> Sent(s, 5n+d, Tr.sv2(43003360, x, p, q)):
  sl2_ok(U32.is_le(M.one(), p), x, p, q, d, s, hs, hp, hq)

def sl3_ok(end: Bool, +x: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +hs: Two.Same(Nat.add(x, 3n), s), +hp: At_s(d, p), +hq: At_s(6n+d, q), +hr: At_s(11n+d, r)) -> Sent(s, 10n+d, Tr.sl3(end, 43003360, x, p, q, r)):
  match end:
    case False{}:
      +q1 = {M.follow(q, p, Tr.fast(), M.one()) : U32}
      +h1 = {at_follow_s(q, p, d, hq, hp) : At_s(5n+d, q1)}
      +r1 = {M.follow(r, q1, Tr.fast(), M.one()) : U32}
      +h2 = {at_follow_s(r, q1, 5n+d, hr, h1) : At_s(10n+d, r1)}
      (hs, (d, (((hp, (h1, h2)), at_low_s(10n+d, M.lower(p, q1), r1, at_low_s(10n+d, p, q1, at_up_s(d, 10n+d, p, A.le_add_l(10n, d), hp), at_up_s(5n+d, 10n+d, q1, A.le_add_l(5n, 5n+d), h1)), h2)), A.le_refl(10n+d))))
    case True{}:
      sv2_ok(1n+x, M.lead(q, Tr.fast(), M.one()), r, 5n+d, s, Two.step_one(x, 2n, s, hs), at_lead_s(q, 5n+d, hq), hr)

def sv3_ok(+x: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +hs: Two.Same(Nat.add(x, 3n), s), +hp: At_s(d, p), +hq: At_s(6n+d, q), +hr: At_s(11n+d, r)) -> Sent(s, 10n+d, Tr.sv3(43003360, x, p, q, r)):
  sl3_ok(U32.is_le(M.one(), p), x, p, q, r, d, s, hs, hp, hq, hr)

# With the front item 0 from the end it leaves.
def off1(end: Bool, +x: Nat, +p: U32, +s: Nat, +y: M.Yes(end), +hs: Two.Same(Nat.add(x, 1n), s)) -> Sent(s, 0n, Tr.sl1(end, x, p)):
  match end:
    case False{}:
      Two.is_clash(Sent(s, 0n, Tr.sl1(False{}, x, p)), y)
    case True{}:
      (Two.step_one(x, 0n, s, hs), (0n, ((Unit{}, low_one_s()), {==})))

def off2(end: Bool, +x: Nat, +p: U32, +q: U32, +s: Nat, +y: M.Yes(end), +hs: Two.Same(Nat.add(x, 2n), s), +hq: At_s(5n, q)) -> Sent(s, 4n, Tr.sl2(end, 43003360, x, p, q)):
  match end:
    case False{}:
      Two.is_clash(Sent(s, 4n, Tr.sl2(False{}, 43003360, x, p, q)), y)
    case True{}:
      sv1_ok(1n+x, M.lead(q, Tr.fast(), M.one()), 4n, s, Two.step_one(x, 1n, s, hs), at_lead_s(q, 4n, hq))

def off3(end: Bool, +x: Nat, +p: U32, +q: U32, +r: U32, +s: Nat, +y: M.Yes(end), +hs: Two.Same(Nat.add(x, 3n), s), +hq: At_s(5n, q), +hr: At_s(10n, r)) -> Sent(s, 9n, Tr.sl3(end, 43003360, x, p, q, r)):
  match end:
    case False{}:
      Two.is_clash(Sent(s, 9n, Tr.sl3(False{}, 43003360, x, p, q, r)), y)
    case True{}:
      sv2_ok(1n+x, M.lead(q, Tr.fast(), M.one()), r, 4n, s, Two.step_one(x, 2n, s, hs), at_lead_s(q, 4n, hq), hr)

def go1(e: Nat, +x: Nat, +p: U32, +s: Nat, +hs: Two.Same(Nat.add(x, 1n), s), +hp: At_s(e, p)) -> Sent(s, A.pred(e), Tr.sv1(x, M.lead(p, Tr.fast(), M.one()))):
  match e:
    case 0n:
      off1(U32.is_le(M.one(), M.lead(p, Tr.fast(), M.one())), x, M.lead(p, Tr.fast(), M.one()), s, leaves(p, hp), hs)
    case 1n+(+d):
      sv1_ok(x, M.lead(p, Tr.fast(), M.one()), d, s, hs, at_lead_s(p, d, hp))

def go2(e: Nat, +x: Nat, +p: U32, +q: U32, +s: Nat, +hs: Two.Same(Nat.add(x, 2n), s), +hp: At_s(e, p), +hq: At_s(5n+e, q)) -> Sent(s, 4n+e, Tr.sv2(43003360, x, M.lead(p, Tr.fast(), M.one()), q)):
  match e:
    case 0n:
      off2(U32.is_le(M.one(), M.lead(p, Tr.fast(), M.one())), x, M.lead(p, Tr.fast(), M.one()), q, s, leaves(p, hp), hs, hq)
    case 1n+(+d):
      sv2_ok(x, M.lead(p, Tr.fast(), M.one()), q, d, s, hs, at_lead_s(p, d, hp), hq)

def go3(e: Nat, +x: Nat, +p: U32, +q: U32, +r: U32, +s: Nat, +hs: Two.Same(Nat.add(x, 3n), s), +hp: At_s(e, p), +hq: At_s(5n+e, q), +hr: At_s(10n+e, r)) -> Sent(s, 9n+e, Tr.sv3(43003360, x, M.lead(p, Tr.fast(), M.one()), q, r)):
  match e:
    case 0n:
      off3(U32.is_le(M.one(), M.lead(p, Tr.fast(), M.one())), x, M.lead(p, Tr.fast(), M.one()), q, r, s, leaves(p, hp), hs, hq, hr)
    case 1n+(+d):
      sv3_ok(x, M.lead(p, Tr.fast(), M.one()), q, r, d, s, hs, at_lead_s(p, d, hp), hq, hr)

# After a visit the last item is one nearer.
def Near_s(+s: Nat, +tt: Nat, o: Tr.Sold) -> Data:
  match o:
    case Tr.Sold{+x, +b, +lo}:
      M.Both(Two.Same(Nat.add(x, Two.size(b)), s), Far_s(A.pred(tt), b, lo))

def pred_up(a: Nat, b: Nat, +h: T.Le(a, b)) -> T.Le(A.pred(a), A.pred(b)):
  match a b:
    case 0n q:
      A.zero_le(A.pred(q))
    case 1n+p 0n:
      Two.is_clash(T.Le(p, 0n), h)
    case 1n+p 1n+q:
      h

def near_in(+s: Nat, +u: Nat, +tt: Nat, o: Tr.Sold, +le: T.Le(u, A.pred(tt)), h: Sent(s, u, o)) -> Near_s(s, tt, o):
  match o:
    case Tr.Sold{+x, +b, +lo}:
      (+hs, h1) = h
      (+e, h2) = h1
      (+hb, +l1) = h2
      (hs, (e, (hb, A.le_trans(len_s(e, b), u, A.pred(tt), l1, le))))

def same_refl(+a: Nat) -> Two.Same(a, a):
  (A.le_refl(a), A.le_refl(a))

def sell_ok(b: Two.Pos, +x: Nat, +tt: Nat, +lo: U32, +h: Far_s(tt, b, lo)) -> Near_s(Nat.add(x, Two.size(b)), tt, Tr.sell(43003360, x, b)):
  match b h:
    case Two.P0{} h:
      (same_refl(Nat.add(x, 0n)), (0n, ((Unit{}, low_one_s()), A.zero_le(A.pred(tt)))))
    case Two.P1{+p} h:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+hp, +hl) = hb
      near_in(Nat.add(x, 1n), A.pred(e), tt, Tr.sv1(x, M.lead(p, Tr.fast(), M.one())), pred_up(e, tt, le), go1(e, x, p, Nat.add(x, 1n), same_refl(Nat.add(x, 1n)), hp))
    case Two.P2{+p, +q} h:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+h2, +hl) = hb
      (+hp, +hq) = h2
      near_in(Nat.add(x, 2n), 4n+e, tt, Tr.sv2(43003360, x, M.lead(p, Tr.fast(), M.one()), q), pred_up(5n+e, tt, le), go2(e, x, p, q, Nat.add(x, 2n), same_refl(Nat.add(x, 2n)), hp, hq))
    case Two.P3{+p, +q, +r} h:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+h2, +hl) = hb
      (+hp, +h3) = h2
      (+hq, +hr) = h3
      near_in(Nat.add(x, 3n), 9n+e, tt, Tr.sv3(43003360, x, M.lead(p, Tr.fast(), M.one()), q, r), pred_up(10n+e, tt, le), go3(e, x, p, q, r, Nat.add(x, 3n), same_refl(Nat.add(x, 3n)), hp, hq, hr))

# Within 3 the belt takes another item from either side.
def Free(+side: Bool, +b: Two.Pos, +lo: U32) -> Data:
  M.Yes(Two.can(Tr.open_at(side, lo), b))

def can_yes(o: Bool, +b: Two.Pos, y: M.Yes(o), +c: M.Yes(Two.can(True{}, b))) -> M.Yes(Two.can(o, b)):
  match o:
    case True{}:
      c
    case False{}:
      Two.is_clash(M.Yes(Two.can(False{}, b)), y)

def free_in(side: Bool, b: Two.Pos, +d: Nat, +lo: U32, +one_: T.Le(Two.size(b), 2n), +le: T.Le(d, 3n), +h: At_s(d, lo)) -> Free(side, b, lo):
  match side b:
    case True{} Two.P3{p, q, r}:
      Two.is_clash(Free(True{}, Two.P3{p, q, r}, lo), one_)
    case False{} Two.P3{p, q, r}:
      Two.is_clash(Free(False{}, Two.P3{p, q, r}, lo), one_)
    case True{} Two.P0{}:
      can_yes(U32.is_lt(M.side_gap(), lo), Two.P0{}, past_side(lo, d, le, h), {==})
    case True{} Two.P1{p}:
      can_yes(U32.is_lt(M.side_gap(), lo), Two.P1{p}, past_side(lo, d, le, h), {==})
    case True{} Two.P2{p, q}:
      can_yes(U32.is_lt(M.side_gap(), lo), Two.P2{p, q}, past_side(lo, d, le, h), {==})
    case False{} Two.P0{}:
      can_yes(U32.is_le(M.gap(), lo), Two.P0{}, past_back(lo, d, le, h), {==})
    case False{} Two.P1{p}:
      can_yes(U32.is_le(M.gap(), lo), Two.P1{p}, past_back(lo, d, le, h), {==})
    case False{} Two.P2{p, q}:
      can_yes(U32.is_le(M.gap(), lo), Two.P2{p, q}, past_back(lo, d, le, h), {==})

def few(b: Two.Pos, +e: Nat, +le: T.Le(len_s(e, b), 3n)) -> T.Le(Two.size(b), 2n):
  match b:
    case Two.P0{}:
      {==}
    case Two.P1{p}:
      {==}
    case Two.P2{p, q}:
      {==}
    case Two.P3{p, q, r}:
      Two.is_clash(T.Le(3n, 2n), le)

def free_ok(+side: Bool, +b: Two.Pos, +tt: Nat, +lo: U32, +le: T.Le(tt, 3n), +h: Far_s(tt, b, lo)) -> Free(side, b, lo):
  (+e, +h1) = h
  (+hb, +l1) = h1
  (+h2, +hl) = hb
  +l3 = {A.le_trans(len_s(e, b), tt, 3n, l1, le) : T.Le(len_s(e, b), 3n)}
  free_in(side, b, len_s(e, b), lo, few(b, e, l3), l3, hl)
