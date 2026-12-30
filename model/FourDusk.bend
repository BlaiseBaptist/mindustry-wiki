import Base
import ./Arith.bend as A
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FourBelt.bend as Fb
import ./FourBoard.bend as F
import ./FourDawn.bend as Da
import ./FourFacts.bend as Ff
import ./FourNight.bend as Fn
import ./FourOrder.bend as Fo
import ./FourSums.bend as Su
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# The end of a tick of the 24-tile print: what the updates leave is ready for the
# next tick, and the books of the tick. Some general lemmas are those of
# model/ThreeDusk.bend of claude/bend2-three 5a1cb2b.

def dusk(+x: Da.Past, +z: F.Z, +hc: Nat, +hs: Nat) -> Da.Past:
  Da.Past{z, F.after(Da.p_b(x)), List.reverse.go(&2, Nat, F.z_done(z), Nil{}), hc, hs, Nat.sub(Nat.add(Da.p_h0(x), Ff.dids(z)), Nat.mul(40n, F.z_sold(z))), B.later(Da.p_clock(x))}

# ---- The list is done ----

def seat_seen(b: Bool, +done: +List<Nat>, +i: Nat, h: Fo.Seat(Nil{}, done, i, M.ones(b))) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      (a, c) = h
      Empty.absurd({False{} == True{} : Bool}, A.zero_succ(0n, a))

def count_rev(+xs: +List<Nat>, +k: Nat) -> {L.count(List.reverse.go(&2, Nat, xs, Nil{}), k) == L.count(xs, k) : Nat}:
  Equal.trans(Nat, L.count(List.reverse.go(&2, Nat, xs, Nil{}), k), Nat.add(L.count(xs, k), 0n), L.count(xs, k), Or.count_reverse(xs, Nil{}, k), A.add_zero(L.count(xs, k)))

def seat_next(+b: Bool, +done: +List<Nat>, +i: Nat, h: Fo.Seat(Nil{}, done, i, M.ones(b))) -> Fo.Seat(List.reverse.go(&2, Nat, done, Nil{}), Nil{}, i, 0n):
  (a, c) = h
  (Equal.trans(Nat, Nat.add(L.count(List.reverse.go(&2, Nat, done, Nil{}), i), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), i), 1n, A.add_zero(L.count(List.reverse.go(&2, Nat, done, Nil{}), i)),
    Equal.trans(Nat, L.count(List.reverse.go(&2, Nat, done, Nil{}), i), L.count(done, i), 1n, count_rev(done, i), Equal.trans(Nat, L.count(done, i), M.ones(b), 1n, c, a))), {==})

def bed_next(+done: +List<Nat>, +i: Nat, +nap: Nat, +h: Fo.Bed(Nil{}, done, i, nap)) -> Fo.Bed(List.reverse.go(&2, Nat, done, Nil{}), Nil{}, i, nap):
  %Equal.sym(Nat, L.count(List.reverse.go(&2, Nat, done, Nil{}), i), L.count(done, i), count_rev(done, i)) : {Nat.add(Fo.asleep(nap), Nat.add(_, 0n)) == 1n : Nat}
  %Equal.sym(Nat, Nat.add(L.count(done, i), 0n), L.count(done, i), A.add_zero(L.count(done, i))) : {Nat.add(Fo.asleep(nap), _) == 1n : Nat}
  h

def none_rear(d: Dr.Due, +h: {Dr.many(d) == 0n : Nat}) -> {Dr.rear(d) == 0n : Nat}:
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{+e}:
      Empty.absurd({Dr.rear(Dr.D1{e}) == 0n : Nat}, A.zero_succ(0n, Equal.sym(Nat, 1n, 0n, h)))
    case Dr.D2{+e, +f}:
      Empty.absurd({Dr.rear(Dr.D2{e, f}) == 0n : Nat}, A.zero_succ(1n, Equal.sym(Nat, 2n, 0n, h)))
    case Dr.D3{+e, +f, +g}:
      Empty.absurd({Dr.rear(Dr.D3{e, f, g}) == 0n : Nat}, A.zero_succ(2n, Equal.sym(Nat, 3n, 0n, h)))

# A belt is on the next list, or it is empty.
def bed_rear(+n: Nat, +nap: Nat, +d: Dr.Due, +h: {Nat.add(Fo.asleep(nap), Nat.add(n, 0n)) == 1n : Nat}, x: St.OneOf({Dr.many(d) == 0n : Nat}, {nap == 0n : Nat})) -> St.OneOf({n == 1n : Nat}, {Dr.rear(d) == 0n : Nat}):
  match x:
    case Inl{y}:
      Inr{none_rear(d, y)}
    case Inr{+y}:
      Inl{Equal.trans(Nat, n, Nat.add(n, 0n), 1n, Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)), (%y : {Nat.add(Fo.asleep(_), Nat.add(n, 0n)) == 1n : Nat}
        h))}

def span_next(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +n: Nat, +r: Nat, +e: {r == Nat.add(n, 0n) : Nat}, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(0n, n))))), 14n)) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(r, 0n))))), 14n):
  %Equal.sym(Nat, r, Nat.add(n, 0n), e) : T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(_, 0n))))), 14n)
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.K{0n}}, T.K{0n}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.K{14n}}], [a, b, c, d, n], (h, Unit{}), {==})

# ---- The clock ----

def phase_next(c: Nat, +h: T.Le(c, 19n)) -> Fn.Step(Da.fire_at(B.later(c)), Da.phase_at(c), Da.phase_at(B.later(c))):
  match c:
    case 0n:
      Inl{({==}, {==})}
    case 1n:
      Inl{({==}, {==})}
    case 2n:
      Inl{({==}, {==})}
    case 3n:
      Inr{({==}, ({==}, {==}))}
    case 4n:
      Inl{({==}, {==})}
    case 5n:
      Inl{({==}, {==})}
    case 6n:
      Inl{({==}, {==})}
    case 7n:
      Inl{({==}, {==})}
    case 8n:
      Inr{({==}, ({==}, {==}))}
    case 9n:
      Inl{({==}, {==})}
    case 10n:
      Inl{({==}, {==})}
    case 11n:
      Inl{({==}, {==})}
    case 12n:
      Inl{({==}, {==})}
    case 13n:
      Inr{({==}, ({==}, {==}))}
    case 14n:
      Inl{({==}, {==})}
    case 15n:
      Inl{({==}, {==})}
    case 16n:
      Inl{({==}, {==})}
    case 17n:
      Inl{({==}, {==})}
    case 18n:
      Inr{({==}, ({==}, {==}))}
    case 19n:
      Inl{({==}, {==})}
    case 20n++j:
      Empty.absurd(Fn.Step(Da.fire_at(B.later(20n+j)), Da.phase_at(20n+j), Da.phase_at(B.later(20n+j))), A.false_true(h))

def clock_next(c: Nat) -> T.Le(B.later(c), 19n):
  match c:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}
    case 19n++j:
      {==}

# ---- One smelter ----

def pot_next(+t: M.Timing, +p: F.Pot, +h: Ff.PotOk(t, p)) -> Ff.PotOk(t, Da.fresh_pot(p)):
  (Ff.pot_coal(t, p, h), (Ff.pot_sand(t, p, h), (Ff.pot_craft(t, p, h), Inl{({==}, {==})})))

def left_low(+t: M.Timing, +p: F.Pot, +h: Ff.PotOk(t, p)) -> T.Le(F.p_left(p), 39n):
  Cr.craft_most(t, F.p_left(p), F.p_prog(p), Ff.pot_craft(t, p, h))

def did_one(+t: M.Timing, +p: F.Pot, h: Ff.Track(t, p)) -> T.Le(F.p_did(p), 1n):
  match h:
    case Inl{y}:
      (a, b) = y
      A.le_trans(F.p_did(p), 0n, 1n, A.le_of_eq(F.p_did(p), 0n, a), {==})
    case Inr{y}:
      (a, b) = y
      A.le_of_eq(F.p_did(p), 1n, a)

def four_most(+k: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: T.Le(a, k), +y: T.Le(b, k), +z: T.Le(c, k), +w: T.Le(d, k)) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(4n, k)):
  T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Times{4n, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}, T.Claim{T.V{2n}, T.V{0n}}, T.Claim{T.V{3n}, T.V{0n}}, T.Claim{T.V{4n}, T.V{0n}}], [k, a, b, c, d], (x, (y, (z, (w, Unit{})))), {==})

def seen_a(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> {F.p_seen(F.z_a(z)) == True{} : Bool}:
  seat_seen(F.p_seen(F.z_a(z)), F.z_done(z), 0n, Fo.ord_seat0(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def seen_c(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> {F.p_seen(F.z_c(z)) == True{} : Bool}:
  seat_seen(F.p_seen(F.z_c(z)), F.z_done(z), 1n, Fo.ord_seat1(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def seen_d(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> {F.p_seen(F.z_d(z)) == True{} : Bool}:
  seat_seen(F.p_seen(F.z_d(z)), F.z_done(z), 2n, Fo.ord_seat2(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def seen_e(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> {F.p_seen(F.z_e(z)) == True{} : Bool}:
  seat_seen(F.p_seen(F.z_e(z)), F.z_done(z), 3n, Fo.ord_seat3(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def seen_p(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> {F.k_seen(F.z_p(z)) == True{} : Bool}:
  seat_seen(F.k_seen(F.z_p(z)), F.z_done(z), 4n, Fo.ord_seat4(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def seen_q(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> {F.k_seen(F.z_q(z)) == True{} : Bool}:
  seat_seen(F.k_seen(F.z_q(z)), F.z_done(z), 5n, Fo.ord_seat5(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def seen_x(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> {F.k_seen(F.z_x(z)) == True{} : Bool}:
  seat_seen(F.k_seen(F.z_x(z)), F.z_done(z), 11n, Fo.ord_seat11(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def seen_y(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> {F.k_seen(F.z_y(z)) == True{} : Bool}:
  seat_seen(F.k_seen(F.z_y(z)), F.z_done(z), 12n, Fo.ord_seat12(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def left_a(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> T.Le(F.p_left(F.z_a(z)), 39n):
  left_low(Da.f_t(f), F.z_a(z), Ff.f_pa(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))

def left_c(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> T.Le(F.p_left(F.z_c(z)), 39n):
  left_low(Da.f_t(f), F.z_c(z), Ff.f_pc(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))

def left_d(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> T.Le(F.p_left(F.z_d(z)), 39n):
  left_low(Da.f_t(f), F.z_d(z), Ff.f_pd(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))

def left_e(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> T.Le(F.p_left(F.z_e(z)), 39n):
  left_low(Da.f_t(f), F.z_e(z), Ff.f_pe(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))

def lefts_low(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> T.Le(Ff.lefts(z), 156n):
  four_most(39n, F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), left_a(f, x, hc, hs, kc, ks, z, fa), left_c(f, x, hc, hs, kc, ks, z, fa), left_d(f, x, hc, hs, kc, ks, z, fa), left_e(f, x, hc, hs, kc, ks, z, fa))

def dids_low(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> T.Le(Ff.dids(z), 4n):
  four_most(1n, F.p_did(F.z_a(z)), F.p_did(F.z_c(z)), F.p_did(F.z_d(z)), F.p_did(F.z_e(z)), did_one(Da.f_t(f), F.z_a(z), Ff.pot_track(Da.f_t(f), F.z_a(z), Ff.f_pa(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), did_one(Da.f_t(f), F.z_c(z), Ff.pot_track(Da.f_t(f), F.z_c(z), Ff.f_pc(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), did_one(Da.f_t(f), F.z_d(z), Ff.pot_track(Da.f_t(f), F.z_d(z), Ff.f_pd(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), did_one(Da.f_t(f), F.z_e(z), Ff.pot_track(Da.f_t(f), F.z_e(z), Ff.f_pe(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))))

def coal_seen(+b: F.Beat, +s: Nat, +p: Nat, +x: Nat, +r: Nat, +d: Nat, +fp: Bool, +fx: Bool, +b0: Nat, +rr: Nat, +rf: Nat, +e1: {fp == True{} : Bool}, +e2: {fx == True{} : Bool}, +h: Su.Coal(b, s, p, x, r, d, fp, fx, b0, rr, rf)) -> Su.Coal(b, s, p, x, r, d, True{}, True{}, b0, rr, rf):
  %e1 : Su.Coal(b, s, p, x, r, d, _, True{}, b0, rr, rf)
  %e2 : Su.Coal(b, s, p, x, r, d, fp, _, b0, rr, rf)
  h

def coal_done(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Su.Coal(Da.p_b(x), Ff.coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), Ff.lefts(z), Ff.dids(z), True{}, True{}, Ff.e_cb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(hc, Fn.uses(Da.p_b(x), Da.f_owed(f))), Nat.mul(5n, Da.coal_worth(f))):
  coal_seen(Da.p_b(x), Ff.coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), Ff.lefts(z), Ff.dids(z), F.k_seen(F.z_p(z)), F.k_seen(F.z_x(z)), Ff.e_cb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(hc, Fn.uses(Da.p_b(x), Da.f_owed(f))), Nat.mul(5n, Da.coal_worth(f)), seen_p(f, x, hc, hs, kc, ks, z, fa), seen_x(f, x, hc, hs, kc, ks, z, fa), Ff.f_coal(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))

def coal_next(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Fn.CoalWait(F.after(Da.p_b(x)), hc, Da.f_owed(f), Da.coal_worth(f), F.k_n(F.z_x(z)), Da.coal_of(z)):
  Fn.coal_next(Da.p_b(x), Ff.coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), Ff.lefts(z), Ff.dids(z), Ff.e_cb(Da.env(f, x, hc, hs, kc, ks)), hc, Da.f_owed(f), Da.coal_worth(f), coal_done(f, x, hc, hs, kc, ks, z, fa), dids_low(f, x, hc, hs, kc, ks, z, fa))

def coal_last(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Fn.CoalEnd(F.after(Da.p_b(x)), Ff.coals(z), F.k_n(F.z_p(z)), Ff.lefts(z)):
  Fn.coal_last(Da.p_b(x), Ff.coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), Ff.lefts(z), Ff.dids(z), Ff.e_cb(Da.env(f, x, hc, hs, kc, ks)), hc, Da.f_owed(f), Da.coal_worth(f), coal_done(f, x, hc, hs, kc, ks, z, fa), dids_low(f, x, hc, hs, kc, ks, z, fa))

def coal_base(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> T.Le(Ff.e_cb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(Da.coal_of(z), Ff.dids(z))):
  Fn.coal_base(Da.p_b(x), Ff.coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), Ff.lefts(z), Ff.dids(z), Ff.e_cb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(hc, Fn.uses(Da.p_b(x), Da.f_owed(f))), Nat.mul(5n, Da.coal_worth(f)), True{}, True{}, coal_done(f, x, hc, hs, kc, ks, z, fa))

def coal_ten(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> M.Both(T.Le(F.k_n(F.z_p(z)), 10n), T.Le(F.k_n(F.z_x(z)), 10n)):
  Fn.coal_ten(Da.p_b(x), Ff.coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), Ff.lefts(z), Ff.dids(z), Ff.e_cb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(hc, Fn.uses(Da.p_b(x), Da.f_owed(f))), Nat.mul(5n, Da.coal_worth(f)), True{}, True{}, coal_done(f, x, hc, hs, kc, ks, z, fa))

def sand_seen(+b: F.Beat, +s: Nat, +p: Nat, +x: Nat, +r: Nat, +d: Nat, +fp: Bool, +fx: Bool, +b0: Nat, +rr: Nat, +rf: Nat, +e1: {fp == True{} : Bool}, +e2: {fx == True{} : Bool}, +h: Su.Sand(b, s, p, x, r, d, fp, fx, b0, rr, rf)) -> Su.Sand(b, s, p, x, r, d, True{}, True{}, b0, rr, rf):
  %e1 : Su.Sand(b, s, p, x, r, d, _, True{}, b0, rr, rf)
  %e2 : Su.Sand(b, s, p, x, r, d, fp, _, b0, rr, rf)
  h

def sand_done(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Su.Sand(Da.p_b(x), Ff.sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), Ff.lefts(z), Ff.dids(z), True{}, True{}, Ff.e_sb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(hs, Fn.uses(Da.p_b(x), Da.f_owed(f))), Nat.mul(5n, Da.sand_worth(f))):
  sand_seen(Da.p_b(x), Ff.sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), Ff.lefts(z), Ff.dids(z), F.k_seen(F.z_q(z)), F.k_seen(F.z_y(z)), Ff.e_sb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(hs, Fn.uses(Da.p_b(x), Da.f_owed(f))), Nat.mul(5n, Da.sand_worth(f)), seen_q(f, x, hc, hs, kc, ks, z, fa), seen_y(f, x, hc, hs, kc, ks, z, fa), Ff.f_sand(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))

def sand_next(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Fn.SandWait(F.after(Da.p_b(x)), hs, Da.f_owed(f), Da.sand_worth(f), F.k_n(F.z_y(z)), Da.sand_of(z)):
  Fn.sand_next(Da.p_b(x), Ff.sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), Ff.lefts(z), Ff.dids(z), Ff.e_sb(Da.env(f, x, hc, hs, kc, ks)), hs, Da.f_owed(f), Da.sand_worth(f), sand_done(f, x, hc, hs, kc, ks, z, fa), dids_low(f, x, hc, hs, kc, ks, z, fa))

def sand_last(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Fn.SandEnd(F.after(Da.p_b(x)), Ff.sands(z), F.k_n(F.z_q(z)), Ff.lefts(z)):
  Fn.sand_last(Da.p_b(x), Ff.sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), Ff.lefts(z), Ff.dids(z), Ff.e_sb(Da.env(f, x, hc, hs, kc, ks)), hs, Da.f_owed(f), Da.sand_worth(f), sand_done(f, x, hc, hs, kc, ks, z, fa), dids_low(f, x, hc, hs, kc, ks, z, fa))

def sand_base(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> T.Le(Ff.e_sb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(Da.sand_of(z), Ff.dids(z))):
  Fn.sand_base(Da.p_b(x), Ff.sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), Ff.lefts(z), Ff.dids(z), Ff.e_sb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(hs, Fn.uses(Da.p_b(x), Da.f_owed(f))), Nat.mul(5n, Da.sand_worth(f)), True{}, True{}, sand_done(f, x, hc, hs, kc, ks, z, fa))

def sand_ten(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> M.Both(T.Le(F.k_n(F.z_q(z)), 10n), T.Le(F.k_n(F.z_y(z)), 10n)):
  Fn.sand_ten(Da.p_b(x), Ff.sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), Ff.lefts(z), Ff.dids(z), Ff.e_sb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(hs, Fn.uses(Da.p_b(x), Da.f_owed(f))), Nat.mul(5n, Da.sand_worth(f)), True{}, True{}, sand_done(f, x, hc, hs, kc, ks, z, fa))

def bed_8(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Fo.Bed(List.reverse.go(&2, Nat, F.z_done(z), Nil{}), Nil{}, 8n, F.s_nap(F.z_h1(z))):
  bed_next(F.z_done(z), 8n, F.s_nap(F.z_h1(z)), Fo.ord_bed8(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def bed_9(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Fo.Bed(List.reverse.go(&2, Nat, F.z_done(z), Nil{}), Nil{}, 9n, F.s_nap(F.z_h2(z))):
  bed_next(F.z_done(z), 9n, F.s_nap(F.z_h2(z)), Fo.ord_bed9(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def bed_13(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Fo.Bed(List.reverse.go(&2, Nat, F.z_done(z), Nil{}), Nil{}, 13n, F.z_n3(z)):
  bed_next(F.z_done(z), 13n, F.z_n3(z), Fo.ord_bed13(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def bed_14(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Fo.Bed(List.reverse.go(&2, Nat, F.z_done(z), Nil{}), Nil{}, 14n, F.z_n4(z)):
  bed_next(F.z_done(z), 14n, F.z_n4(z), Fo.ord_bed14(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def west_seen(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Fn.Halves(Da.fire_at(Da.p_clock(x)), Da.phase_at(Da.p_clock(x)), F.p_made(F.z_a(z)), F.p_made(F.z_c(z)), F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), 1n, 1n, Dr.rear(F.s_due(F.z_h1(z))), 0n):
  %seen_a(f, x, hc, hs, kc, ks, z, fa) : Fn.Halves(Da.fire_at(Da.p_clock(x)), Da.phase_at(Da.p_clock(x)), F.p_made(F.z_a(z)), F.p_made(F.z_c(z)), F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), M.ones(_), 1n, Dr.rear(F.s_due(F.z_h1(z))), 0n)
  %seen_c(f, x, hc, hs, kc, ks, z, fa) : Fn.Halves(Da.fire_at(Da.p_clock(x)), Da.phase_at(Da.p_clock(x)), F.p_made(F.z_a(z)), F.p_made(F.z_c(z)), F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), M.ones(F.p_seen(F.z_a(z))), M.ones(_), Dr.rear(F.s_due(F.z_h1(z))), 0n)
  Ff.f_west(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)

def west_next(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{}), +ck: T.Le(Da.p_clock(x), 19n)) -> Fn.Halves(Da.fire_at(B.later(Da.p_clock(x))), Da.phase_at(B.later(Da.p_clock(x))), F.p_made(F.z_a(z)), F.p_made(F.z_c(z)), F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), 0n, 0n, Dr.rear(F.s_due(F.z_h1(z))), L.count(List.reverse.go(&2, Nat, F.z_done(z), Nil{}), 8n)):
  Fn.half_next(Da.fire_at(Da.p_clock(x)), Da.fire_at(B.later(Da.p_clock(x))), Da.phase_at(Da.p_clock(x)), Da.phase_at(B.later(Da.p_clock(x))), F.p_made(F.z_a(z)), F.p_made(F.z_c(z)), F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), Dr.rear(F.s_due(F.z_h1(z))), L.count(List.reverse.go(&2, Nat, F.z_done(z), Nil{}), 8n), west_seen(f, x, hc, hs, kc, ks, z, fa), left_a(f, x, hc, hs, kc, ks, z, fa), left_c(f, x, hc, hs, kc, ks, z, fa), bed_rear(L.count(List.reverse.go(&2, Nat, F.z_done(z), Nil{}), 8n), F.s_nap(F.z_h1(z)), F.s_due(F.z_h1(z)), bed_8(f, x, hc, hs, kc, ks, z, fa), Fb.lane_nap(Da.f_o(f), Da.f_v(f), F.z_h1(z), Ff.f_lw(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), phase_next(Da.p_clock(x), ck))

def east_seen(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Fn.Halves(Da.fire_at(Da.p_clock(x)), Da.phase_at(Da.p_clock(x)), F.p_made(F.z_d(z)), F.p_made(F.z_e(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), 1n, 1n, Dr.rear(F.s_due(F.z_h2(z))), 0n):
  %seen_d(f, x, hc, hs, kc, ks, z, fa) : Fn.Halves(Da.fire_at(Da.p_clock(x)), Da.phase_at(Da.p_clock(x)), F.p_made(F.z_d(z)), F.p_made(F.z_e(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), M.ones(_), 1n, Dr.rear(F.s_due(F.z_h2(z))), 0n)
  %seen_e(f, x, hc, hs, kc, ks, z, fa) : Fn.Halves(Da.fire_at(Da.p_clock(x)), Da.phase_at(Da.p_clock(x)), F.p_made(F.z_d(z)), F.p_made(F.z_e(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), M.ones(F.p_seen(F.z_d(z))), M.ones(_), Dr.rear(F.s_due(F.z_h2(z))), 0n)
  Ff.f_east(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)

def east_next(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{}), +ck: T.Le(Da.p_clock(x), 19n)) -> Fn.Halves(Da.fire_at(B.later(Da.p_clock(x))), Da.phase_at(B.later(Da.p_clock(x))), F.p_made(F.z_d(z)), F.p_made(F.z_e(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), 0n, 0n, Dr.rear(F.s_due(F.z_h2(z))), L.count(List.reverse.go(&2, Nat, F.z_done(z), Nil{}), 9n)):
  Fn.half_next(Da.fire_at(Da.p_clock(x)), Da.fire_at(B.later(Da.p_clock(x))), Da.phase_at(Da.p_clock(x)), Da.phase_at(B.later(Da.p_clock(x))), F.p_made(F.z_d(z)), F.p_made(F.z_e(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), Dr.rear(F.s_due(F.z_h2(z))), L.count(List.reverse.go(&2, Nat, F.z_done(z), Nil{}), 9n), east_seen(f, x, hc, hs, kc, ks, z, fa), left_d(f, x, hc, hs, kc, ks, z, fa), left_e(f, x, hc, hs, kc, ks, z, fa), bed_rear(L.count(List.reverse.go(&2, Nat, F.z_done(z), Nil{}), 9n), F.s_nap(F.z_h2(z)), F.s_due(F.z_h2(z)), bed_9(f, x, hc, hs, kc, ks, z, fa), Fb.lane_nap(Da.f_o(f), Da.f_v(f), F.z_h2(z), Ff.f_le(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), phase_next(Da.p_clock(x), ck))

def sub_none(+a: Nat, +b: Nat, +e: {Nat.is_le(b, a) == False{} : Bool}) -> {Nat.sub(a, b) == 0n : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      {==}
    case 1n+x 0n:
      Empty.absurd({Nat.sub(1n+x, 0n) == 0n : Nat}, A.true_false(e))
    case 1n++x 1n++y:
      sub_none(x, y, e)

def sub_covers(+a: Nat, +b: Nat, s: Bool, +is0: {Nat.is_le(b, a) == s : Bool}) -> St.OneOf({Nat.add(b, Nat.sub(a, b)) == a : Nat}, M.Both({Nat.sub(a, b) == 0n : Nat}, T.Le(a, b))):
  match s:
    case True{}:
      Inl{A.add_sub_of_le(b, a, is0)}
    case False{}:
      Inr{(sub_none(a, b, is0), A.lt_le(a, b, A.lt_of_le_false(b, a, is0)))}

def paid(+a: Nat, +b: Nat, x: St.OneOf({Nat.add(b, Nat.sub(a, b)) == a : Nat}, M.Both({Nat.sub(a, b) == 0n : Nat}, T.Le(a, b)))) -> T.Le(a, Nat.add(b, Nat.sub(a, b))):
  match x:
    case Inl{+e}:
      A.le_of_eq(a, Nat.add(b, Nat.sub(a, b)), Equal.sym(Nat, Nat.add(b, Nat.sub(a, b)), a, e))
    case Inr{y}:
      (e, le) = y
      A.le_trans(a, b, Nat.add(b, Nat.sub(a, b)), le, A.le_add_r(b, Nat.sub(a, b)))

def sold_or(+a: Nat, +b: Nat, x: St.OneOf({Nat.add(b, Nat.sub(a, b)) == a : Nat}, M.Both({Nat.sub(a, b) == 0n : Nat}, T.Le(a, b)))) -> St.OneOf({Nat.add(b, Nat.sub(a, b)) == a : Nat}, {Nat.sub(a, b) == 0n : Nat}):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      (e, le) = y
      Inr{e}

def books_next(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Su.Books(Da.f_t(f), Nat.sub(Nat.add(Da.p_h0(x), Ff.dids(z)), Nat.mul(40n, F.z_sold(z))), 0n, Ff.lefts(z), 0n, Nat.add(F.p_made(F.z_a(z)), F.p_made(F.z_c(z))), Nat.add(F.p_made(F.z_d(z)), F.p_made(F.z_e(z))), Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z)))):
  Fn.books_next(Da.f_t(f), Da.p_h0(x), Ff.dids(z), Ff.lefts(z), F.z_sold(z), Nat.add(F.p_made(F.z_a(z)), F.p_made(F.z_c(z))), Nat.add(F.p_made(F.z_d(z)), F.p_made(F.z_e(z))), Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z))), Nat.sub(Nat.add(Da.p_h0(x), Ff.dids(z)), Nat.mul(40n, F.z_sold(z))), Ff.f_books(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa), sold_or(Nat.add(Da.p_h0(x), Ff.dids(z)), Nat.mul(40n, F.z_sold(z)), sub_covers(Nat.add(Da.p_h0(x), Ff.dids(z)), Nat.mul(40n, F.z_sold(z)), Nat.is_le(Nat.mul(40n, F.z_sold(z)), Nat.add(Da.p_h0(x), Ff.dids(z))), {==})), lefts_low(f, x, hc, hs, kc, ks, z, fa))

def ord_next(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Fo.Ord(List.reverse.go(&2, Nat, F.z_done(z), Nil{}), Nil{}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z)):
  (seat_next(F.p_seen(F.z_a(z)), F.z_done(z), 0n, Fo.ord_seat0(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), (seat_next(F.p_seen(F.z_c(z)), F.z_done(z), 1n, Fo.ord_seat1(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), (seat_next(F.p_seen(F.z_d(z)), F.z_done(z), 2n, Fo.ord_seat2(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), (seat_next(F.p_seen(F.z_e(z)), F.z_done(z), 3n, Fo.ord_seat3(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), (seat_next(F.k_seen(F.z_p(z)), F.z_done(z), 4n, Fo.ord_seat4(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), (seat_next(F.k_seen(F.z_q(z)), F.z_done(z), 5n, Fo.ord_seat5(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), (seat_next(F.k_seen(F.z_x(z)), F.z_done(z), 11n, Fo.ord_seat11(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), (seat_next(F.k_seen(F.z_y(z)), F.z_done(z), 12n, Fo.ord_seat12(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), (bed_8(f, x, hc, hs, kc, ks, z, fa), (bed_9(f, x, hc, hs, kc, ks, z, fa), (bed_13(f, x, hc, hs, kc, ks, z, fa), (bed_14(f, x, hc, hs, kc, ks, z, fa), (Or.all_reverse(~(k => Fo.known(k)), F.z_done(z), Nil{}, Fo.ord_alldone(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)), Unit{}), (Unit{}, span_next(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(F.z_done(z)), M.len(List.reverse.go(&2, Nat, F.z_done(z), Nil{})), Fo.len_reverse(F.z_done(z), Nil{}), Fo.ord_span(Nil{}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))))))))))))))))

# The print is ready for the next tick.
def dusk_dawn(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{}), +tc: T.Le(hc, Nat.mul(5n, Da.coal_worth(f))), +ts: T.Le(hs, Nat.mul(5n, Da.sand_worth(f))), +ck: T.Le(Da.p_clock(x), 19n)) -> Da.Dawn(f, dusk(x, z, hc, hs)):
  (pot_next(Da.f_t(f), F.z_a(z), Ff.f_pa(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)), (pot_next(Da.f_t(f), F.z_c(z), Ff.f_pc(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)), (pot_next(Da.f_t(f), F.z_d(z), Ff.f_pd(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)), (pot_next(Da.f_t(f), F.z_e(z), Ff.f_pe(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)), (coal_last(f, x, hc, hs, kc, ks, z, fa), (coal_next(f, x, hc, hs, kc, ks, z, fa), (coal_ten(f, x, hc, hs, kc, ks, z, fa), (tc, (sand_last(f, x, hc, hs, kc, ks, z, fa), (sand_next(f, x, hc, hs, kc, ks, z, fa), (sand_ten(f, x, hc, hs, kc, ks, z, fa), (ts, (west_next(f, x, hc, hs, kc, ks, z, fa, ck), (east_next(f, x, hc, hs, kc, ks, z, fa, ck), (Ff.f_lw(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa), (Ff.f_le(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa), (books_next(f, x, hc, hs, kc, ks, z, fa), (ord_next(f, x, hc, hs, kc, ks, z, fa), clock_next(Da.p_clock(x))))))))))))))))))))

