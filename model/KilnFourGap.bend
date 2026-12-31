import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T
import ./TwoRuns.bend as Two

# The gaps between the items of a full-speed supply belt: once an item has passed a gap, the
# one ahead of it has at most three visits to go, so an open entrance means a last item of
# at most eight. The laws of model/TwoRuns.bend have twelve there, too many for four kilns.
# Written by explore/metaglass/four/gap.py.

def wide() -> U32:
  407994368

def wide_over() -> U32:
  214748352

def wc0() -> {(407994368 .&. U32{T.high(32n, 1n)} : U32) == 407994368 : U32}:
  {==}

def wn0(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.nearest(s, 1)):
  Two.near_keep(s, 1, 1n, 407994368, U32.is_zero((s .&. (1 + 1 : U32) : U32)), ts, Two.wt0(), Two.wp0(), Two.wm0(), wc0(), h)

def wc1() -> {(407994368 .&. U32{T.high(32n, 2n)} : U32) == 407994368 : U32}:
  {==}

def wn1(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.nearest(s, 2)):
  Two.near_keep(s, 2, 2n, 407994368, U32.is_zero((s .&. (2 + 2 : U32) : U32)), ts, Two.wt1(), Two.wp1(), Two.wm1(), wc1(), h)

def wc2() -> {(407994368 .&. U32{T.high(32n, 3n)} : U32) == 407994368 : U32}:
  {==}

def wn2(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.nearest(s, 4)):
  Two.near_keep(s, 4, 3n, 407994368, U32.is_zero((s .&. (4 + 4 : U32) : U32)), ts, Two.wt2(), Two.wp2(), Two.wm2(), wc2(), h)

def wc3() -> {(407994368 .&. U32{T.high(32n, 4n)} : U32) == 407994368 : U32}:
  {==}

def wn3(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.nearest(s, 8)):
  Two.near_keep(s, 8, 4n, 407994368, U32.is_zero((s .&. (8 + 8 : U32) : U32)), ts, Two.wt3(), Two.wp3(), Two.wm3(), wc3(), h)

def wc4() -> {(407994368 .&. U32{T.high(32n, 5n)} : U32) == 407994368 : U32}:
  {==}

def wn4(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.nearest(s, 16)):
  Two.near_keep(s, 16, 5n, 407994368, U32.is_zero((s .&. (16 + 16 : U32) : U32)), ts, Two.wt4(), Two.wp4(), Two.wm4(), wc4(), h)

def wc5() -> {(407994368 .&. U32{T.high(32n, 6n)} : U32) == 407994368 : U32}:
  {==}

def wn5(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.nearest(s, 32)):
  Two.near_keep(s, 32, 6n, 407994368, U32.is_zero((s .&. (32 + 32 : U32) : U32)), ts, Two.wt5(), Two.wp5(), Two.wm5(), wc5(), h)

def wc6() -> {(407994368 .&. U32{T.high(32n, 7n)} : U32) == 407994368 : U32}:
  {==}

def wn6(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.nearest(s, 64)):
  Two.near_keep(s, 64, 7n, 407994368, U32.is_zero((s .&. (64 + 64 : U32) : U32)), ts, Two.wt6(), Two.wp6(), Two.wm6(), wc6(), h)

def wc7() -> {(407994368 .&. U32{T.high(32n, 8n)} : U32) == 407994368 : U32}:
  {==}

def wn7(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.nearest(s, 128)):
  Two.near_keep(s, 128, 8n, 407994368, U32.is_zero((s .&. (128 + 128 : U32) : U32)), ts, Two.wt7(), Two.wp7(), Two.wm7(), wc7(), h)

def wg7(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.rounded.go(0n, s, 128, b)):
  wn7(s, ts, h)

def wg6(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.rounded.go(1n, s, 64, b)):
  match b:
    case True{}:
      wn6(s, ts, h)
    case False{}:
      wg7(U32.is_lt(s, (64 * 67108864 : U32)), s, ts, h)

def wg5(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.rounded.go(2n, s, 32, b)):
  match b:
    case True{}:
      wn5(s, ts, h)
    case False{}:
      wg6(U32.is_lt(s, (32 * 67108864 : U32)), s, ts, h)

def wg4(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.rounded.go(3n, s, 16, b)):
  match b:
    case True{}:
      wn4(s, ts, h)
    case False{}:
      wg5(U32.is_lt(s, (16 * 67108864 : U32)), s, ts, h)

def wg3(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.rounded.go(4n, s, 8, b)):
  match b:
    case True{}:
      wn3(s, ts, h)
    case False{}:
      wg4(U32.is_lt(s, (8 * 67108864 : U32)), s, ts, h)

def wg2(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.rounded.go(5n, s, 4, b)):
  match b:
    case True{}:
      wn2(s, ts, h)
    case False{}:
      wg3(U32.is_lt(s, (4 * 67108864 : U32)), s, ts, h)

def wg1(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.rounded.go(6n, s, 2, b)):
  match b:
    case True{}:
      wn1(s, ts, h)
    case False{}:
      wg2(U32.is_lt(s, (2 * 67108864 : U32)), s, ts, h)

def wg0(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(407994368, s)) -> T.Below(407994368, M.rounded.go(7n, s, 1, b)):
  match b:
    case True{}:
      wn0(s, ts, h)
    case False{}:
      wg1(U32.is_lt(s, (1 * 67108864 : U32)), s, ts, h)

def wide_if(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(wide(), s)) -> T.Below(wide(), M.rounded.if(s, b)):
  match b:
    case True{}:
      h
    case False{}:
      wg0(U32.is_lt(s, 33554432), s, ts, h)

def wide_round(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(wide(), s)) -> T.Below(wide(), M.rounded(s)):
  wide_if(U32.is_lt(s, 16777216), s, ts, h)

def Sp(p: U32, q: U32) -> Data:
  Either<&2, &2, T.Below(wide(), p), T.Below(q, wide_over())>

def wide_one() -> T.Below(wide(), M.one()):
  {==}

def wide_sum(+q: U32, +x: U32, +v: U32, +tq: T.Below(q, M.one()), +xv: T.Below(x, v), +yv: T.Under(v, 536870912), +h: T.Below(wide(), q)) ->
    T.Below(wide(), M.within(M.lower(M.rounded((q + x : U32)), M.one()))):
  +ts = {T.small(q, M.one(), tq, Two.one_nt()) : M.No(T.tall32(q))}
  +tx = {T.small(x, 536870912, T.lt_le(x, 536870912, T.lt_of(x, v, 536870912, xv, yv)), Two.half_v()) : M.No(T.tall32(x))}
  +top = {Two.sum_short(q, x, v, tq, xv, yv) : T.Under((q + x : U32), 1073741824)}
  +up = {T.below_trans(wide(), q, (q + x : U32), h, T.val_le(q, (q + x : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [T.val(q), T.val((q + x : U32)), T.val(x)], (T.add_least(q, x, ts, tx), Unit{}), {==}))) : T.Below(wide(), (q + x : U32))}
  +r = {wide_round((q + x : U32), T.small((q + x : U32), 1073741824, T.lt_le((q + x : U32), 1073741824, top), Two.half_nt()), up) : T.Below(wide(), M.rounded((q + x : U32)))}
  +l = {Two.pick_keep(U32.is_lt(M.one(), M.rounded((q + x : U32))), wide(), M.one(), M.rounded((q + x : U32)), wide_one(), r) :
    T.Below(wide(), M.lower(M.rounded((q + x : U32)), M.one()))}
  Two.pick_keep(U32.is_lt(M.one(), M.lower(M.rounded((q + x : U32)), M.one())), wide(), M.one(), M.lower(M.rounded((q + x : U32)), M.one()), wide_one(), l)

def wide_lead(+q: U32, +tq: T.Below(q, M.one()), +h: T.Below(wide(), q)) -> T.Below(wide(), M.lead(q, Two.fast(), M.one())):
  wide_sum(q, Two.fast(), Two.fast(), tq, Two.below_refl_f(Two.fast()), Two.fast_top(), h)

def wide_follow(+q: U32, +p: U32, +tq: T.Below(q, M.one()), +h: T.Below(wide(), q)) -> T.Below(wide(), M.follow(q, p, Two.fast(), M.one())):
  wide_sum(q, M.lower(M.above(M.above(p, M.gap()), q), Two.fast()), Two.fast(), tq, Two.low_r_f(M.above(M.above(p, M.gap()), q), Two.fast()), Two.fast_top(), h)

def rest_z() -> U32:
  193246000

def z_nt() -> M.No(T.tall32(rest_z())):
  {==}

def over_nt() -> M.No(T.tall32(wide_over())):
  {==}

def z_gap() -> T.Below(wide(), (rest_z() + M.gap() : U32)):
  {==}

def z_cap() -> M.Yes(T.capped(rest_z(), rest_z())):
  {==}

def z_top() -> T.Under(rest_z(), 1073741824):
  {==}

def over_cap() -> M.Yes(T.capped(wide_over(), wide_over())):
  {==}

def over_top() -> T.Under(wide_over(), 1073741824):
  {==}

def z_low() -> T.Below(0, rest_z()):
  {==}

def cut() -> U32:
  171744000

def spare() -> U32:
  21502000

def cut_nt() -> M.No(T.tall32(cut())):
  {==}

def spare_nt() -> M.No(T.tall32(spare())):
  {==}

def fast_nt() -> M.No(T.tall32(Two.fast())):
  {==}

# v: the step. c: up to there a step stays below o. y: what is left of z past c.
def behind_far(b: Bool, +a: U32, +q: U32, +v: U32, +z: U32, +o: U32, +c: U32, +y: U32, +tz: M.No(T.tall32(z)), +tc: M.No(T.tall32(c)), +ty: M.No(T.tall32(y)), +tv: M.No(T.tall32(v)),
  +e: {U32.is_le(q, c) == b : Bool}, +hg: T.Le(T.val(q), T.val(a)), +ha: T.Below(a, z), +zc: T.Below(z, (y + c : U32)),
  +cap1: M.Yes(T.capped((c + v : U32), o)), +top1: T.Under((c + v : U32), 1073741824), +cap2: M.Yes(T.capped((z + y : U32), o)), +top2: T.Under((z + y : U32), 1073741824), +capy: M.Yes(T.capped(y, y)), +topy: T.Under(y, 1073741824)) ->
    T.Below(M.rounded((q + M.lower(M.rounded((a - q : U32)), v) : U32)), o):
  match b:
    case True{}:
      +x = {M.lower(M.rounded((a - q : U32)), v) : U32}
      +s = {Two.add_le_f(q, x, c, v, tc, tv, e, Two.low_r_f(M.rounded((a - q : U32)), v)) : T.Below((q + x : U32), (c + v : U32))}
      T.rounded_under((q + x : U32), (c + v : U32), o, s, T.lt_of((q + x : U32), (c + v : U32), 1073741824, s, top1), cap1)
    case False{}:
      +x = {M.lower(M.rounded((a - q : U32)), v) : U32}
      +qz = {T.below_trans(q, a, z, T.val_le(q, a, hg), ha) : T.Below(q, z)}
      +in = {T.val_le((a - q : U32), y, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.K{1n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}], [T.val((a - q : U32)), T.val(y), T.val(c), T.val(z), T.val((y + c : U32))], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}], [T.val((a - q : U32)), T.val(c), T.val(z), T.val(q), T.val(a)], (T.sub_val(a, q, hg), (T.le_val(a, z, ha), (T.nle_val(q, c, e), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(T.val((a - q : U32)), T.val(c)), 1n), T.val(z))}, (T.le_val(z, (y + c : U32), zc), (T.add_most(y, c, ty, tc), Unit{}))), {==})) : T.Below((a - q : U32), y)}
      +xs = {T.below_trans(x, M.rounded((a - q : U32)), y, Two.low_l_f(M.rounded((a - q : U32)), v),
          T.rounded_under((a - q : U32), y, y, in, T.lt_of((a - q : U32), y, 1073741824, in, topy), capy)) : T.Below(x, y)}
      +s = {Two.add_le_f(q, x, z, y, tz, ty, qz, xs) : T.Below((q + x : U32), (z + y : U32))}
      T.rounded_under((q + x : U32), (z + y : U32), o, s, T.lt_of((q + x : U32), (z + y : U32), 1073741824, s, top2), cap2)

# An item follows one that isn't past wide(): it doesn't pass the gap.
def behind(b: Bool, +a: U32, +q: U32, +v: U32, +z: U32, +o: U32, +n: U32, +c: U32, +y: U32, +tz: M.No(T.tall32(z)), +to: M.No(T.tall32(o)), +tn: M.No(T.tall32(n)), +zn: T.Le(T.val(n), 0n),
  +tc: M.No(T.tall32(c)), +ty: M.No(T.tall32(y)), +tv: M.No(T.tall32(v)), +zc: T.Below(z, (y + c : U32)),
  +cap1: M.Yes(T.capped((c + v : U32), o)), +top1: T.Under((c + v : U32), 1073741824), +cap2: M.Yes(T.capped((z + y : U32), o)), +top2: T.Under((z + y : U32), 1073741824), +capy: M.Yes(T.capped(y, y)), +topy: T.Under(y, 1073741824),
  +ocap: M.Yes(T.capped(o, o)), +otop: T.Under(o, 1073741824), +e: {U32.is_lt(q, a) == b : Bool}, +ha: T.Below(a, z), +hq: T.Below(q, o)) ->
    T.Below(M.rounded((q + M.lower(M.pick(b, M.rounded((a - q : U32)), n), v) : U32)), o):
  match b:
    case True{}:
      behind_far(U32.is_le(q, c), a, q, v, z, o, c, y, tz, tc, ty, tv, {==}, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [T.val(q), T.val(a)], (T.lt_val(q, a, e), Unit{}), {==}), ha, zc, cap1, top1, cap2, top2, capy, topy)
    case False{}:
      +x = {M.lower(n, v) : U32}
      +s = {T.val_le((q + x : U32), o, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [T.val((q + x : U32)), T.val(o), T.val(q)], ({T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.K{0n}}], [T.val((q + x : U32)), T.val(q), T.val(x), T.val(n)], (T.add_most(q, x, T.small(q, o, hq, to), T.small(x, n, Two.low_l_f(n, v), tn)), (T.le_val(x, n, Two.low_l_f(n, v)), (zn, Unit{}))), {==}) : T.Le(T.val((q + x : U32)), T.val(q))}, (T.le_val(q, o, hq), Unit{})), {==})) : T.Below((q + x : U32), o)}
      T.rounded_under((q + x : U32), o, o, s, T.lt_of((q + x : U32), o, 1073741824, s, otop), ocap)

def low_follow(+q: U32, +p: U32, +hp: M.No(U32.is_le(wide(), p)), +hq: T.Below(q, wide_over())) -> T.Below(M.follow(q, p, Two.fast(), M.one()), wide_over()):
  +a = {M.above(p, M.gap()) : U32}
  +pw = {T.val_le(p, wide(), Two.below_no(wide(), p, hp)) : T.Below(p, wide())}
  +ha = {Two.ahead_if(U32.is_lt(M.gap(), p), p, M.gap(), wide(), rest_z(), z_nt(), Two.gap_nt(), z_gap(), z_cap(), z_top(), z_low(), {==}, pw) : T.Below(a, rest_z())}
  +r = {M.rounded((q + M.lower(M.above(a, q), Two.fast()) : U32)) : U32}
  +hr = {behind(U32.is_lt(q, a), a, q, Two.fast(), rest_z(), wide_over(), 0, cut(), spare(), z_nt(), over_nt(), Two.zero_nt(), Two.zero_val(), cut_nt(), spare_nt(), fast_nt(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, over_cap(), over_top(), {==}, ha, hq) : T.Below(r, wide_over())}
  T.below_trans(M.within(M.lower(r, M.one())), M.lower(r, M.one()), wide_over(), Two.low_l_f(M.lower(r, M.one()), M.one()),
    T.below_trans(M.lower(r, M.one()), r, wide_over(), Two.low_l_f(r, M.one()), hr))

def sp_up(-p: U32, -p1: U32, -q: U32, s: Sp(p, q), keep: T.Below(wide(), p) -> T.Below(wide(), p1)) -> Sp(p1, q):
  match s:
    case Inl{h}:
      Inl{keep(h)}
    case Inr{h}:
      Inr{h}

def sp_on.if(b: Bool, +p: U32, +p1: U32, +q: U32, +e: {U32.is_le(wide(), p1) == b : Bool}, s: Sp(p, q), keep: T.Below(wide(), p) -> T.Below(wide(), p1)) ->
    Sp(p1, M.follow(q, p1, Two.fast(), M.one())):
  match b:
    case True{}:
      Inl{e}
    case False{}:
      match s:
        case Inl{h}:
          Empty.absurd(Sp(p1, M.follow(q, p1, Two.fast(), M.one())), M.clash(Equal.trans(Bool, False{}, U32.is_le(wide(), p1), True{}, Equal.sym(Bool, U32.is_le(wide(), p1), False{}, e), keep(h))))
        case Inr{+h}:
          Inr{low_follow(q, p1, e, h)}

def sp_on(+p: U32, +p1: U32, +q: U32, s: Sp(p, q), keep: T.Below(wide(), p) -> T.Below(wide(), p1)) -> Sp(p1, M.follow(q, p1, Two.fast(), M.one())):
  sp_on.if(U32.is_le(wide(), p1), p, p1, q, {==}, s, keep)

def Space(b: Two.Pos) -> Data:
  match b:
    case Two.P0{}:
      Unit
    case Two.P1{p}:
      Unit
    case Two.P2{+p, +q}:
      Sp(p, q)
    case Two.P3{+p, +q, +r}:
      M.Both(Sp(p, q), Sp(q, r))

def Belt_f(+e: Nat, +b: Two.Pos, +lo: U32) -> Data:
  M.Both(Two.Items_f(e, b), M.Both(Two.At_f(Two.len_f(e, b), lo), Space(b)))

def Some_f(+u: Nat, +b: Two.Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_f(e, b, lo), M.Both(Two.Ends(b, lo), T.Le(Two.len_f(e, b), u)))>

def wide_pos() -> Two.pos_f(3n, wide()):
  {==}

def gap_wide() -> M.No(U32.is_le(M.gap(), wide_over())):
  {==}

def Fresh(+t: Nat, +b: Two.Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_f(e, b, lo), M.Both(T.Le(Two.len_f(e, b), t), T.Le(Two.len_f(e, b), 8n)))>

def fresh1.if(c: Bool, +e: Nat, +p: U32, +lo: U32, +q: {Nat.is_le(e, 8n) == c : Bool}, +h: Belt_f(e, Two.P1{p}, lo), +g: Two.At_f(8n, p), +gl: Two.At_f(8n, lo)) -> Fresh(e, Two.P1{p}, lo):
  match c:
    case True{}:
      (e, (h, (A.le_refl(e), A.le_trans(e, 8n, 8n, q, {==}))))
    case False{}:
      (8n, ((g, (gl, Unit{})), (A.lt_le(8n, e, A.lt_of_le_false(e, 8n, q)), {==})))

def fresh2.if(c: Bool, +e: Nat, +p: U32, +r: U32, +lo: U32, +q: {Nat.is_le(e, 3n) == c : Bool}, +h: Belt_f(e, Two.P2{p, r}, lo), +g: Two.At_f(3n, p), +gr: Two.At_f(8n, r), +gl: Two.At_f(8n, lo), +hs: Sp(p, r)) ->
    Fresh(5n+e, Two.P2{p, r}, lo):
  match c:
    case True{}:
      (e, (h, (A.le_refl(5n+e), q)))
    case False{}:
      (3n, (((g, gr), (gl, hs)), (A.lt_le(3n, e, A.lt_of_le_false(e, 3n, q)), {==})))

def sp_open(+p: U32, +q: U32, +h: T.Below(M.gap(), q), s: Sp(p, q)) -> T.Below(wide(), p):
  match s:
    case Inl{w}:
      w
    case Inr{+w}:
      Empty.absurd(T.Below(wide(), p), M.clash(Equal.trans(Bool, False{}, U32.is_le(M.gap(), wide_over()), True{},
        Equal.sym(Bool, U32.is_le(M.gap(), wide_over()), False{}, gap_wide()), T.below_trans(M.gap(), q, wide_over(), h, w))))

def fresh_ok(open: Bool, b: Two.Pos, +e: Nat, +lo: U32, +c: M.Yes(Two.can(open, b)), +op: {U32.is_le(M.gap(), lo) == open : Bool}, +h: Belt_f(e, b, lo), +n: Two.Ends(b, lo)) -> Fresh(Two.len_f(e, b), b, lo):
  match open b:
    case True{} Two.P0{}:
      (0n, (h, ({==}, {==})))
    case True{} Two.P1{+p}:
      (+h1, +h2) = h
      +hl = {M.fst(Two.At_f(e, lo), Unit, h2) : Two.At_f(e, lo)}
      +tl = {Two.at_in_f(e, lo, hl) : T.Below(lo, M.one())}
      +l8 = {(tl, Two.opened_f(lo, tl, op)) : Two.At_f(8n, lo)}
      fresh1.if(Nat.is_le(e, 8n), e, p, lo, {==}, h, Two.at_past_f(8n, lo, p, Two.at_in_f(e, p, h1), Two.at_pos_f(8n, lo, l8), n), l8)
    case True{} Two.P2{+p, +q}:
      (+h1, +h2) = h
      (+hp, +hq) = h1
      (+hl, +hs) = h2
      +tl = {Two.at_in_f(5n+e, lo, hl) : T.Below(lo, M.one())}
      +l8 = {(tl, Two.opened_f(lo, tl, op)) : Two.At_f(8n, lo)}
      +tq = {Two.at_in_f(5n+e, q, hq) : T.Below(q, M.one())}
      +wp = {sp_open(p, q, T.below_trans(M.gap(), lo, q, op, n), hs) : T.Below(wide(), p)}
      fresh2.if(Nat.is_le(e, 3n), e, p, q, lo, {==}, (h1, (hl, hs)), Two.at_past_f(3n, wide(), p, Two.at_in_f(e, p, hp), wide_pos(), wp),
        Two.at_up_f(8n, 8n, q, {==}, Two.at_past_f(8n, lo, q, tq, Two.at_pos_f(8n, lo, l8), n)), Two.at_up_f(8n, 8n, lo, {==}, l8), hs)
    case True{} Two.P3{p, q, r}:
      Two.is_clash(Fresh(Two.len_f(e, Two.P3{p, q, r}), Two.P3{p, q, r}, lo), c)
    case False{} b:
      Two.is_clash(Fresh(Two.len_f(e, b), b, lo), c)

def Newer(+t: Nat, +b: Two.Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_f(e, b, lo), M.Both(T.Le(13n, Two.len_f(e, b)), T.Le(Two.len_f(e, b), 5n+Two.mx_f(t, 8n))))>

def k10_over() -> T.Below(0, wide_over()):
  {==}

def newer_ok(open: Bool, b: Two.Pos, +e: Nat, +lo: U32, +c: M.Yes(Two.can(open, b)), +h: Belt_f(e, b, lo)) -> Newer(Two.len_f(e, b), Two.pushed(b, 0), lo):
  match open b:
    case True{} Two.P0{}:
      (+h1, +h2) = h
      +hl = {M.fst(Two.At_f(0n, lo), Unit, h2) : Two.At_f(0n, lo)}
      (13n, ((Two.at_new_f(13n, {==}), (Two.at_up_f(0n, 13n, lo, {==}, hl), Unit{})), ({==}, {==})))
    case True{} Two.P1{+p}:
      (+hp, +h2) = h
      +hl = {M.fst(Two.At_f(e, lo), Unit, h2) : Two.At_f(e, lo)}
      +d = {Two.mx_f(e, 8n) : Nat}
      +le = {Two.le_mx_l_f(e, 8n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(5n, 8n, d, Two.le_mx_r_f(e, 8n)) : T.Le(13n, 5n+d)}
      (d, (((Two.at_up_f(e, d, p, le, hp), Two.at_new_f(5n+d, l8)), (Two.at_up_f(e, 5n+d, lo, A.le_trans(e, d, 5n+d, le, A.le_add_l(5n, d)), hl), Inr{k10_over()})), (l8, A.le_refl(5n+d))))
    case True{} Two.P2{+p, +q}:
      (+h1, +h2) = h
      (+hp, +hq) = h1
      (+hl, +hs) = h2
      +d = {Two.mx_f(e, 3n) : Nat}
      +le = {Two.le_mx_l_f(e, 3n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(10n, 3n, d, Two.le_mx_r_f(e, 3n)) : T.Le(13n, 10n+d)}
      (d, (((Two.at_up_f(e, d, p, le, hp), (Two.at_up_f(5n+e, 5n+d, q, le, hq), Two.at_new_f(10n+d, l8))),
          (Two.at_up_f(5n+e, 10n+d, lo, A.le_trans(e, d, 5n+d, le, A.le_add_l(5n, d)), hl), (hs, Inr{k10_over()}))), (l8, Two.mx_five(e))))
    case True{} Two.P3{p, q, r}:
      Two.is_clash(Newer(Two.len_f(e, Two.P3{p, q, r}), Two.pushed(Two.P3{p, q, r}, 0), lo), c)
    case False{} b:
      Two.is_clash(Newer(Two.len_f(e, b), Two.pushed(b, 0), lo), c)

def shut_ok(open: Bool, b: Two.Pos, +e: Nat, +lo: U32, +c: M.No(Two.can(open, b)), +op: {U32.is_le(M.gap(), lo) == open : Bool}, +h: Belt_f(e, b, lo)) -> T.Le(8n, Two.len_f(e, b)):
  match open b:
    case True{} Two.P0{}:
      Two.is_clash(T.Le(8n, 0n), Equal.sym(Bool, True{}, False{}, c))
    case True{} Two.P1{p}:
      Two.is_clash(T.Le(8n, e), Equal.sym(Bool, True{}, False{}, c))
    case True{} Two.P2{p, q}:
      Two.is_clash(T.Le(8n, 5n+e), Equal.sym(Bool, True{}, False{}, c))
    case True{} Two.P3{p, q, r}:
      {==}
    case False{} +b:
      (h1, +h2) = h
      +hl = {M.fst(Two.At_f(Two.len_f(e, b), lo), Space(b), h2) : Two.At_f(Two.len_f(e, b), lo)}
      Two.shut_f(lo, Two.len_f(e, b), Two.at_in_f(Two.len_f(e, b), lo, hl), op, Two.at_pos_f(Two.len_f(e, b), lo, hl))

def Maybe_fresh(c: Bool, +e: Nat, +b: Two.Pos, +lo: U32) -> Data:
  match c:
    case True{}:
      Fresh(Two.len_f(e, b), b, lo)
    case False{}:
      Unit

def fresh_if(c: Bool, +e: Nat, +b: Two.Pos, +lo: U32, +q: {Two.can(U32.is_le(M.gap(), lo), b) == c : Bool}, +h: Belt_f(e, b, lo), +n: Two.Ends(b, lo)) -> Maybe_fresh(c, e, b, lo):
  match c:
    case True{}:
      fresh_ok(U32.is_le(M.gap(), lo), b, e, lo, q, {==}, h, n)
    case False{}:
      Unit{}

def had(c: Bool, +y: M.Yes(c), +e: Nat, +b: Two.Pos, +lo: U32, f: Maybe_fresh(c, e, b, lo)) -> Fresh(Two.len_f(e, b), b, lo):
  match c:
    case True{}:
      f
    case False{}:
      Two.is_clash(Fresh(Two.len_f(e, b), b, lo), y)
