import Base
import ./Arith.bend as A
import ./FiveBoard.bend as P
import ./FiveCook.bend as Ck
import ./FiveDusk.bend as Du
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveKay.bend as Co
import ./FiveOven.bend as Ov
import ./FiveMoves.bend as Fm
import ./FiveSand.bend as S
import ./FiveSandGlue.bend as G
import ./FiveSandGlueBook.bend as Bk
import ./FiveSandGlueClock.bend as C
import ./FiveSandGlueFine.bend as N
import ./FiveSandGlueHeld.bend as H
import ./FiveSandGlueRoom.bend as R
import ./FiveSandGlueVisit.bend as Vi
import ./FiveSeam.bend as Sm
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The sand half as a predicate on the seam of the print with five smelters (FiveSeam.Spot), and that each visit keeps it (FiveSeam.SandVisits).
# dd: ticks that sand leaves to coal on top of FiveSand's 1025. room: a number that the coal half chooses, in parts, for each Spot.
# Written by explore/other/bend/gluez.py.

# ---- The predicate ----

def Good(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +h: G.Mem) -> Data:
  M.Both(G.Know(Du.f_t(f), b, h, G.see(Du.f_l(f), z)), Bk.Book(dd, m, lag, gs, r, h, G.see(Du.f_l(f), z)))

# There are numbers that fit the print and the books. r: the room.
def SandR(+dd: Nat, +r: Nat, x: Sm.Spot) -> Data:
  match x:
    case Sm.Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      Sigma<&2, &2, G.Mem, +h => Good(dd, f, m, b, z, lag, gs, r, h)>

def Sand(~room: Sm.Spot -> Nat, +dd: Nat, +x: Sm.Spot) -> Data:
  SandR(dd, room(x), x)

# ---- What the coal half has to show ----

# d: 1 if this smelter works in the visit, s: its sand. m parts of the room go if it stands still for want of coal.
def Moves(d: Nat, +s: Nat, +m: Nat, +r: Nat, +r2: Nat) -> Data:
  match d:
    case 0n:
      St.OneOf(M.Both(T.Le(s, 1n), T.Le(r2, r)), T.Le(Nat.add(r2, m), r))
    case 1n+j:
      T.Le(r2, r)

def Change(ev: Ff.Ev, +z: F.Z, +m: Nat, +r: Nat, +r2: Nat) -> Data:
  match ev:
    case Ff.Cook{+w, +o}:
      Moves(Ov.o_d(o), F.p_sand(F.pot(w, z)), m, r, r2)
    case o:
      T.Le(r2, r)

# The lag is low: then the room may be anything up to 120 m.
def LowLag(+dd: Nat, +m: Nat, +lag: Nat, +r: Nat) -> Data:
  T.Le(Nat.add(lag, r), Nat.mul(Nat.add(1116n, dd), m))

# r2: the room after the visit, lag2: the lag then.
def PromiseR(+dd: Nat, +ev: Ff.Ev, +m: Nat, +z: F.Z, +lag2: Nat, +r: Nat, +r2: Nat) -> Data:
  M.Both(T.Le(r2, Nat.mul(120n, m)), St.OneOf(Change(ev, z, m, r, r2), LowLag(dd, m, lag2, r2)))

# What the coal half shows of a visit: FiveSeam's Fine.
def Promise(~room: Sm.Spot -> Nat, +dd: Nat, +ev: Ff.Ev, +x: Sm.Spot) -> Data:
  PromiseR(dd, ev, Sm.s_m(x), Sm.s_z(x), Sm.s_lag(Sm.visited(ev, x)), room(x), room(Sm.visited(ev, x)))

# ---- From the invariant ----

# At most five smelters are visited, and n is at most 1225.
def five_in(+sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +bins: H.Bins(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 5n):
  (+b0, +r0) = bins
  (+b1, +r1) = r0
  (+b2, +r2) = r1
  (+b3, +r3) = r2
  (+b4, +r4) = r3
  (+b5, +r5) = r4
  (+b6, +r6) = r5
  (+b7, +r7) = r6
  (+b8, +r8) = r7
  (+b9, +r9) = r8
  (+b10, +r10) = r9
  (+b11, +r11) = r10
  (+b12, +r12) = r11
  (+b13, +r13) = r12
  (+b14, +r14) = r13
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{5n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{4n}}, T.Claim{T.V{4n}, T.K{1n}}], [vl, vh, va, vr, ve], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{4n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, T.Claim{T.V{3n}, T.K{1n}}], [vl, vh, va, vr], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, T.Claim{T.V{2n}, T.K{1n}}], [vl, vh, va], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [vl, vh], (b2, (b5, Unit{})), {==}) : T.Le(Nat.add(vl, vh), 2n)}, (b8, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vl, vh), va), 3n)}, (b11, Unit{})), {==}) : T.Le(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), 4n)}, (b14, Unit{})), {==})

def five_of(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo})) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 5n):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  five_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins)

def no_room(+n: Nat, +c: Nat, +h0: T.Le(Nat.add(n, c), 1225n)) -> T.Le(n, 1225n):
  T.lin(T.Claim{T.V{0n}, T.K{1225n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1225n}}], [n, c], (h0, Unit{}), {==})

def most_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t)) -> T.Le(n, 1225n):
  (+main, +r0) = inv
  (+m0, +r1) = main
  no_room(n, c, m0)

def most_of(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo})) -> T.Le(n, 1225n):
  (+held, +kk) = know
  (+inv, +bh) = held
  most_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, inv)

# ---- Facts about a visit ----

def oven_one(ev: Ff.Ev) -> T.Le(N.oven(ev), 1n):
  match ev:
    case Ff.Cook{w, o}:
      {==}
    case Ff.Coal{s7, g7}:
      {==}
    case Ff.Roll{w7, s7, d7}:
      {==}
    case Ff.End{}:
      {==}
    case Ff.Link{}:
      {==}
    case Ff.Six{m7, u7}:
      {==}
    case Ff.Eight{m7, u7}:
      {==}
    case Ff.Bare{w7}:
      {==}
    case Ff.Outlet{w7}:
      {==}

def did_eq(+d: Nat, +e: Nat, +he: T.Le(e, 1n), +h: {d == e : Nat}) -> T.Le(d, 1n):
  %Equal.sym(Nat, d, e, h) : T.Le(_, 1n)
  he

def did_stays(+tm: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, +x: Ck.Stays(ready, coal, sand, made, left, p, a, s, sum, l, q, d)) -> T.Le(d, 1n):
  (+e, +r) = x
  did_eq(d, 0n, {==}, e)

def did_steps(+tm: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, +x: Ck.Steps(tm, coal, sand, made, left, p, a, s, sum, l, q, d)) -> T.Le(d, 1n):
  (+e, +r) = x
  did_eq(d, 1n, {==}, e)

def did_ends(+tm: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, +x: Ck.Ends(tm, coal, sand, made, left, p, a, s, sum, l, q, d)) -> T.Le(d, 1n):
  (+e, +r) = x
  did_eq(d, 1n, {==}, e)

def did_low2(+tm: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, y: St.OneOf(Ck.Steps(tm, coal, sand, made, left, p, a, s, sum, l, q, d), Ck.Ends(tm, coal, sand, made, left, p, a, s, sum, l, q, d))) -> T.Le(d, 1n):
  match y:
    case Inl{+x}:
      did_steps(tm, coal, sand, made, left, p, a, s, sum, l, q, d, x)
    case Inr{+x}:
      did_ends(tm, coal, sand, made, left, p, a, s, sum, l, q, d, x)

def did_low(+tm: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, h: Ck.Did(tm, ready, coal, sand, made, left, p, a, s, sum, l, q, d)) -> T.Le(d, 1n):
  match h:
    case Inl{+x}:
      did_stays(tm, ready, coal, sand, made, left, p, a, s, sum, l, q, d, x)
    case Inr{y}:
      did_low2(tm, coal, sand, made, left, p, a, s, sum, l, q, d, y)

def cook_low(o: Ov.Out, +w: F.Who, +en: Ff.Env, +z: F.Z, +h: Ff.Does(en, Ff.Cook{w, o}, z)) -> T.Le(Ov.o_d(o), 1n):
  match o:
    case Ov.Out{+a0, +s0, +m0, +q0, +turn, +left, +did, +n0, +strip, +woke, +g0}:
      (+h0, +h9) = h
      did_low(Ff.e_t(en), F.had_of(Ff.e_b(en)), F.p_coal(F.pot(w, z)), F.p_sand(F.pot(w, z)), F.p_made(F.pot(w, z)), F.p_left(F.pot(w, z)), F.p_prog(F.pot(w, z)), a0, s0, Nat.add(m0, n0), left, q0, did, h0)

def works_low(ev: Ff.Ev, +en: Ff.Env, +z: F.Z, +h: Ff.Does(en, ev, z)) -> T.Le(Sm.works(ev), N.oven(ev)):
  match ev:
    case Ff.Cook{+w, +o}:
      cook_low(o, w, en, z, h)
    case Ff.Coal{s7, g7}:
      {==}
    case Ff.Roll{w7, s7, d7}:
      {==}
    case Ff.End{}:
      {==}
    case Ff.Link{}:
      {==}
    case Ff.Six{m7, u7}:
      {==}
    case Ff.Eight{m7, u7}:
      {==}
    case Ff.Bare{w7}:
      {==}
    case Ff.Outlet{w7}:
      {==}

def plus_0(+v: Nat, +h0: T.Le(v, 5n)) -> T.Le(Nat.add(v, 0n), 5n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{5n}}, [T.Claim{T.V{0n}, T.K{5n}}], [v], (h0, Unit{}), {==})

def seat(w9: F.Who, +f: Du.Fix, +b: F.Beat, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +e0: {L.count(F.z_done(z), Fm.src_at(Ov.src(w9))) == 0n : Nat}) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), 1n), 5n):
  match w9:
    case F.L{}:
      R.seat_l(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, A.le_of_eq(L.count(F.z_done(z), 7n), 0n, e0))
    case F.H{}:
      R.seat_h(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, A.le_of_eq(L.count(F.z_done(z), 5n), 0n, e0))
    case F.A{}:
      R.seat_a(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, A.le_of_eq(L.count(F.z_done(z), 0n), 0n, e0))
    case F.R{}:
      R.seat_r(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, A.le_of_eq(L.count(F.z_done(z), 3n), 0n, e0))
    case F.E{}:
      R.seat_e(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, A.le_of_eq(L.count(F.z_done(z), 9n), 0n, e0))

def seats(ev: Ff.Ev, +f: Du.Fix, +b: F.Beat, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n):
  match ev:
    case Ff.Cook{+w9, +o}:
      seat(w9, f, b, z, n, c, x6, x8, u6, u8, w, know, fresh)
    case Ff.Coal{s7, g7}:
      plus_0(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), five_of(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know))
    case Ff.Roll{w7, s7, d7}:
      plus_0(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), five_of(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know))
    case Ff.End{}:
      plus_0(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), five_of(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know))
    case Ff.Link{}:
      plus_0(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), five_of(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know))
    case Ff.Six{m7, u7}:
      plus_0(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), five_of(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know))
    case Ff.Eight{m7, u7}:
      plus_0(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), five_of(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know))
    case Ff.Bare{w7}:
      plus_0(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), five_of(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know))
    case Ff.Outlet{w7}:
      plus_0(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), five_of(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know))

# ---- With the new c the visit is allowed ----

# Every smelter that stands still has less than two sand.
def ShortAt(d: Nat, +s: Nat) -> Data:
  match d:
    case 0n:
      T.Le(s, 1n)
    case 1n+j:
      Unit

def Short(ev: Ff.Ev, +z: F.Z) -> Data:
  match ev:
    case Ff.Cook{+w, +o}:
      ShortAt(Ov.o_d(o), F.p_sand(F.pot(w, z)))
    case o:
      Unit

def fine_short_at(d: Nat, -Main: Data, +s: Nat, h: ShortAt(d, s)) -> G.Fine(d, s, Main):
  match d:
    case 0n:
      Inl{h}
    case 1n+j:
      Unit{}

def fine_main_at(d: Nat, -Main: Data, +s: Nat, h: Main) -> G.Fine(d, s, Main):
  match d:
    case 0n:
      Inr{h}
    case 1n+j:
      Unit{}

def fine_short(ev: Ff.Ev, +f: Du.Fix, +b: F.Beat, +z: F.Z, +ck: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +c1: Nat, h: Short(ev, z)) -> N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}):
  match ev:
    case Ff.Cook{+w9, +o}:
      fine_short_at(Ov.o_d(o), N.MainAt(w9, Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), F.p_sand(F.pot(w9, z)), h)
    case Ff.Coal{s7, g7}:
      Unit{}
    case Ff.Roll{w7, s7, d7}:
      Unit{}
    case Ff.End{}:
      Unit{}
    case Ff.Link{}:
      Unit{}
    case Ff.Six{m7, u7}:
      Unit{}
    case Ff.Eight{m7, u7}:
      Unit{}
    case Ff.Bare{w7}:
      Unit{}
    case Ff.Outlet{w7}:
      Unit{}

def main_less(w9: F.Who, +f: Du.Fix, +b: F.Beat, +z: F.Z, +ck: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +c1: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +lo: T.Le(Nat.add(1n, c1), c)) -> N.MainAt(w9, Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)):
  match w9:
    case F.L{}:
      R.less_l(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, lo)
    case F.H{}:
      R.less_h(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, lo)
    case F.A{}:
      R.less_a(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, lo)
    case F.R{}:
      R.less_r(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, lo)
    case F.E{}:
      R.less_e(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, lo)

def main_low(w9: F.Who, +f: Du.Fix, +b: F.Beat, +z: F.Z, +ck: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +c1: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +lo: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> N.MainAt(w9, Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)):
  match w9:
    case F.L{}:
      R.low_l(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, lo)
    case F.H{}:
      R.low_h(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, lo)
    case F.A{}:
      R.low_a(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, lo)
    case F.R{}:
      R.low_r(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, lo)
    case F.E{}:
      R.low_e(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, lo)

def fine_less(ev: Ff.Ev, +f: Du.Fix, +b: F.Beat, +z: F.Z, +ck: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +c1: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +lo: T.Le(Nat.add(1n, c1), c)) -> N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}):
  match ev:
    case Ff.Cook{+w9, +o}:
      fine_main_at(Ov.o_d(o), N.MainAt(w9, Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), F.p_sand(F.pot(w9, z)), main_less(w9, f, b, z, ck, n, c, x6, x8, u6, u8, w, c1, know, lo))
    case Ff.Coal{s7, g7}:
      Unit{}
    case Ff.Roll{w7, s7, d7}:
      Unit{}
    case Ff.End{}:
      Unit{}
    case Ff.Link{}:
      Unit{}
    case Ff.Six{m7, u7}:
      Unit{}
    case Ff.Eight{m7, u7}:
      Unit{}
    case Ff.Bare{w7}:
      Unit{}
    case Ff.Outlet{w7}:
      Unit{}

def one_up(+nn: Nat, +c1: Nat, +n: Nat, +h0: T.Le(Nat.add(nn, c1), 1116n), +h1: T.Le(Nat.add(n, 1n), Nat.add(nn, 0n))) -> T.Le(Nat.add(Nat.add(1n, n), c1), 1116n):
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}, [T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.K{1116n}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{2n}, T.K{0n}}}], [n, c1, nn], (h0, (h1, Unit{})), {==})

def fine_low_at(d: Nat, +nn: Nat, +w9: F.Who, +f: Du.Fix, +b: F.Beat, +z: F.Z, +ck: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +c1: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +lo: T.Le(Nat.add(nn, c1), 1116n), +a1: T.Le(Nat.add(n, 1n), Nat.add(nn, d))) -> G.Fine(d, F.p_sand(F.pot(w9, z)), N.MainAt(w9, Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z))):
  match d:
    case 0n:
      Inr{main_low(w9, f, b, z, ck, n, c, x6, x8, u6, u8, w, c1, know, one_up(nn, c1, n, lo, a1))}
    case 1n+j:
      Unit{}

def fine_low(ev: Ff.Ev, +nn: Nat, +f: Du.Fix, +b: F.Beat, +z: F.Z, +ck: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +c1: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +lo: T.Le(Nat.add(nn, c1), 1116n), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev)))) -> N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}):
  match ev:
    case Ff.Cook{+w9, +o}:
      fine_low_at(Ov.o_d(o), nn, w9, f, b, z, ck, n, c, x6, x8, u6, u8, w, c1, know, lo, a1)
    case Ff.Coal{s7, g7}:
      Unit{}
    case Ff.Roll{w7, s7, d7}:
      Unit{}
    case Ff.End{}:
      Unit{}
    case Ff.Link{}:
      Unit{}
    case Ff.Six{m7, u7}:
      Unit{}
    case Ff.Eight{m7, u7}:
      Unit{}
    case Ff.Bare{w7}:
      Unit{}
    case Ff.Outlet{w7}:
      Unit{}

def split_0(+s: Nat, +m: Nat, +r: Nat, +r2: Nat, h: St.OneOf(M.Both(T.Le(s, 1n), T.Le(r2, r)), T.Le(Nat.add(r2, m), r))) -> St.OneOf(M.Both(T.Le(s, 1n), T.Le(r2, r)), M.Both(T.Le(0n, 0n), T.Le(Nat.add(r2, m), r))):
  match h:
    case Inl{w}:
      Inl{w}
    case Inr{w}:
      Inr{({==}, w)}

def split_at(d: Nat, +s: Nat, +m: Nat, +r: Nat, +r2: Nat, h: Moves(d, s, m, r, r2)) -> St.OneOf(M.Both(ShortAt(d, s), T.Le(r2, r)), M.Both(T.Le(d, 0n), T.Le(Nat.add(r2, m), r))):
  match d:
    case 0n:
      split_0(s, m, r, r2, h)
    case 1n+j:
      Inl{(Unit{}, h)}

def split(ev: Ff.Ev, +z: F.Z, +m: Nat, +r: Nat, +r2: Nat, h: Change(ev, z, m, r, r2)) -> St.OneOf(M.Both(Short(ev, z), T.Le(r2, r)), M.Both(T.Le(Sm.works(ev), 0n), T.Le(Nat.add(r2, m), r))):
  match ev:
    case Ff.Cook{+w, +o}:
      split_at(Ov.o_d(o), F.p_sand(F.pot(w, z)), m, r, r2, h)
    case Ff.Coal{s7, g7}:
      Inl{(Unit{}, h)}
    case Ff.Roll{w7, s7, d7}:
      Inl{(Unit{}, h)}
    case Ff.End{}:
      Inl{(Unit{}, h)}
    case Ff.Link{}:
      Inl{(Unit{}, h)}
    case Ff.Six{m7, u7}:
      Inl{(Unit{}, h)}
    case Ff.Eight{m7, u7}:
      Inl{(Unit{}, h)}
    case Ff.Bare{w7}:
      Inl{(Unit{}, h)}
    case Ff.Outlet{w7}:
      Inl{(Unit{}, h)}

# ---- A new c for the visit ----

def below_nn(+nn: Nat, +c1: Nat, +n: Nat, +k: Nat, +d: Nat, +h0: T.Le(Nat.add(nn, c1), 1116n), +h1: T.Le(Nat.add(n, k), Nat.add(nn, d)), +h2: T.Le(d, k)) -> T.Le(Nat.add(n, c1), 1116n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1116n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.K{1116n}}}, T.Claim{T.V{3n}, T.V{2n}}], [n, c1, k, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.K{1116n}}}, [T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.K{1116n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{4n}, T.V{3n}}}], [n, c1, k, d, nn], (h0, (h1, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n, c1), k), Nat.add(d, 1116n))}, (h2, Unit{})), {==})

def fin_low(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), +k1: T.Le(N.oven(ev), 1n), +fv: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n), +b0n: T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +upn: St.OneOf(T.Le(nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), m))), +hr: T.Le(r2, Nat.mul(120n, m)), +b6: T.Le(Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +wo: T.Le(Sm.works(ev), N.oven(ev)), +h: Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m)))), M.Both(T.Le(Nat.add(nn, c1), 1116n), T.Le(c1, 120n)))>) -> Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>:
  (+c1, +s0) = h
  (+s1, +s2) = s0
  (+s3, +s4) = s2
  (c1, (R.low_know(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, below_nn(nn, c1, n, N.oven(ev), Sm.works(ev), s3, a1, wo), s4), (fine_low(ev, nn, f, b, z, ck, n, c, x6, x8, u6, u8, w, c1, know, s3, a1), s1)))

def ready_low(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), +k1: T.Le(N.oven(ev), 1n), +fv: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n), +b0n: T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +upn: St.OneOf(T.Le(nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), m))), +hr: T.Le(r2, Nat.mul(120n, m)), +b6: T.Le(Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +wo: T.Le(Sm.works(ev), N.oven(ev)), +lo: T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), r2), Nat.add(Nat.mul(1116n, m), Nat.mul(dd, m)))) -> Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>:
  fin_low(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, k1, fv, b0n, upn, hr, b6, wo, Bk.pick_low(dd, m, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), r2, nn, b0n, hr, lo, fv, upn))

def fin_keep(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), +k1: T.Le(N.oven(ev), 1n), +fv: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n), +b0n: T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +upn: St.OneOf(T.Le(nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), m))), +hr: T.Le(r2, Nat.mul(120n, m)), +b6: T.Le(Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +wo: T.Le(Sm.works(ev), N.oven(ev)), +sh: Short(ev, z), +h: Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m)))), T.Le(c1, c))>) -> Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>:
  (+c1, +s0) = h
  (+s1, +s2) = s0
  (c1, (R.less_know(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, s2), (fine_short(ev, f, b, z, ck, n, c, x6, x8, u6, u8, w, c1, sh), s1)))

def swap_a(+v: Nat, +k: Nat, +h0: T.Le(v, v)) -> T.Le(Nat.add(v, k), Nat.add(k, v)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.V{0n}}}, [], [v, k], Unit{}, {==})

def swap_b(+v: Nat, +k: Nat, +h0: T.Le(v, v)) -> T.Le(Nat.add(k, v), Nat.add(v, k)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.V{0n}}}, [], [k, v], Unit{}, {==})

def more_d(+x: Nat, +d: Nat, +h0: T.Le(x, x)) -> T.Le(x, Nat.add(x, d)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.V{1n}}}, [], [x, d], Unit{}, {==})

def ready_keep(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), +k1: T.Le(N.oven(ev), 1n), +fv: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n), +b0n: T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +upn: St.OneOf(T.Le(nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), m))), +hr: T.Le(r2, Nat.mul(120n, m)), +b6: T.Le(Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +wo: T.Le(Sm.works(ev), N.oven(ev)), +sh: Short(ev, z), +hk: T.Le(r2, r), h: St.OneOf(M.Both(T.Le(lag, Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(m, Sm.works(ev)))), T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(m, Sm.works(ev))), lag)), M.Both(T.Le(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), 0n), T.Le(lag, Nat.mul(m, Sm.works(ev)))))) -> Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>:
  match h:
    case Inl{+w9}:
      fin_keep(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, k1, fv, b0n, upn, hr, b6, wo, sh, Bk.pick_keep(dd, m, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), r2, nn, c, Bk.fit_keep(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m), r, Nat.mul(n, m), Nat.mul(c, m), m, Nat.mul(dd, m), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m), Nat.mul(N.oven(ev), m), Nat.mul(nn, m), Nat.mul(Sm.works(ev), m), Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(m, Sm.works(ev)), r2, b6, Bk.mul12(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), N.oven(ev), Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m, swap_a(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev), A.le_refl(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n))))), Bk.mul22(n, N.oven(ev), nn, Sm.works(ev), m, a1), M.snd(T.Le(lag, Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(m, Sm.works(ev)))), T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(m, Sm.works(ev))), lag), w9), A.le_of_eq(Nat.mul(Sm.works(ev), m), Nat.mul(m, Sm.works(ev)), A.mul_comm(Sm.works(ev), m)), hk)))
    case Inr{+w9}:
      ready_low(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, k1, fv, b0n, upn, hr, b6, wo, Bk.off_low(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), r2, m, Nat.mul(dd, m), M.fst(T.Le(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), 0n), T.Le(lag, Nat.mul(m, Sm.works(ev))), w9), hr))

def fin_stall(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), +k1: T.Le(N.oven(ev), 1n), +fv: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n), +b0n: T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +upn: St.OneOf(T.Le(nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), m))), +hr: T.Le(r2, Nat.mul(120n, m)), +b6: T.Le(Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +wo: T.Le(Sm.works(ev), N.oven(ev)), +j: Nat, +hj: T.Le(1n+j, c), +h: Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m)))), T.Le(c1, j))>) -> Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>:
  (+c1, +s0) = h
  (+s1, +s2) = s0
  +lo = {A.le_trans(1n+c1, 1n+j, c, s2, hj) : T.Le(1n+c1, c)}
  (c1, (R.less_know(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), c1, know, A.le_trans(c1, 1n+c1, c, A.le_succ(c1), lo)), (fine_less(ev, f, b, z, ck, n, c, x6, x8, u6, u8, w, c1, know, lo), s1)))

def drop_0(+k: Nat, +m: Nat, +h0: T.Le(k, Nat.add(m, 0n))) -> T.Le(k, m):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}], [k, m], (h0, Unit{}), {==})

def one_times(+k: Nat, +m: Nat, +h: T.Le(k, 1n)) -> T.Le(Nat.mul(k, m), m):
  drop_0(Nat.mul(k, m), m, A.mul_le_mul_r(k, 1n, m, h))

def ready_stall_c(cc: Nat, +dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), +k1: T.Le(N.oven(ev), 1n), +fv: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n), +b0n: T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +upn: St.OneOf(T.Le(nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), m))), +hr: T.Le(r2, Nat.mul(120n, m)), +b6: T.Le(Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +wo: T.Le(Sm.works(ev), N.oven(ev)), +d0: T.Le(Sm.works(ev), 0n), +hs: T.Le(Nat.add(r2, m), r), +b2s: T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), m)), +ll: T.Le(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), lag), +hc: T.Le(cc, c), +bc: T.Le(Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(cc, m)), Nat.mul(5n, m)), Nat.mul(dd, m)))) -> Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>:
  match cc:
    case 0n:
      Empty.absurd(Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>, M.clash(Bk.no_stall(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m), r, Nat.mul(n, m), m, Nat.mul(dd, m), r2, bc, b2s, hs)))
    case 1n++j:
      fin_stall(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, k1, fv, b0n, upn, hr, b6, wo, j, hc, Bk.pick_keep(dd, m, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), r2, nn, j, Bk.fit_stall(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m), r, Nat.mul(n, m), m, Nat.mul(j, m), Nat.mul(dd, m), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m), Nat.mul(N.oven(ev), m), Nat.mul(nn, m), Nat.mul(Sm.works(ev), m), Nat.sub(lag, Nat.mul(m, Sm.works(ev))), r2, bc, Bk.mul12(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), N.oven(ev), Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m, swap_a(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev), A.le_refl(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n))))), Bk.mul22(n, N.oven(ev), nn, Sm.works(ev), m, a1), one_times(N.oven(ev), m, k1), A.mul_le_mul_r(Sm.works(ev), 0n, m, d0), ll, hs)))

def early_sum(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), +k1: T.Le(N.oven(ev), 1n), +fv: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n), +b0n: T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +upn: St.OneOf(T.Le(nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), m))), +hr: T.Le(r2, Nat.mul(120n, m)), +b6: T.Le(Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +wo: T.Le(Sm.works(ev), N.oven(ev)), +early: T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n))), +h: Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, 120n), M.Both(T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m)))), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m)))), Nat.add(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), m)))))>) -> Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m)))), M.Both(T.Le(Nat.add(nn, c1), 1116n), T.Le(c1, 120n)))>:
  (+c1, +s0) = h
  (+s1, +s2) = s0
  (+s3, +s4) = s2
  (c1, (s3, (Bk.early(nn, Sm.works(ev), n, N.oven(ev), Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), c1, a0, k1, early, five_of(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know), s1), s1)))

def ready_stall(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), +k1: T.Le(N.oven(ev), 1n), +fv: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n), +b0n: T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +upn: St.OneOf(T.Le(nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), m))), +hr: T.Le(r2, Nat.mul(120n, m)), +b6: T.Le(Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +wo: T.Le(Sm.works(ev), N.oven(ev)), +d0: T.Le(Sm.works(ev), 0n), +hs: T.Le(Nat.add(r2, m), r), +ll: T.Le(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), lag), h: St.OneOf(T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), m)))) -> Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>:
  match h:
    case Inl{+w9}:
      fin_low(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, k1, fv, b0n, upn, hr, b6, wo, early_sum(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, k1, fv, b0n, upn, hr, b6, wo, w9, Bk.least_at(120n, m, Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Bk.fit_120(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m), Nat.mul(nn, m), m, Nat.mul(dd, m), r2, b0n, hr))))
    case Inr{+w9}:
      ready_stall_c(c, dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, k1, fv, b0n, upn, hr, b6, wo, d0, hs, w9, ll, A.le_refl(c), b6)

def ready_split(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), +k1: T.Le(N.oven(ev), 1n), +fv: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n), +b0n: T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +upn: St.OneOf(T.Le(nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), m))), +hr: T.Le(r2, Nat.mul(120n, m)), +b6: T.Le(Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +wo: T.Le(Sm.works(ev), N.oven(ev)), +b2: St.OneOf(T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), m))), h: St.OneOf(M.Both(Short(ev, z), T.Le(r2, r)), M.Both(T.Le(Sm.works(ev), 0n), T.Le(Nat.add(r2, m), r)))) -> Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>:
  match h:
    case Inl{+w9}:
      ready_keep(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, k1, fv, b0n, upn, hr, b6, wo, M.fst(Short(ev, z), T.Le(r2, r), w9), M.snd(Short(ev, z), T.Le(r2, r), w9), Bk.cut(lag, Nat.mul(m, Sm.works(ev))))
    case Inr{+w9}:
      ready_stall(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, k1, fv, b0n, upn, hr, b6, wo, M.fst(T.Le(Sm.works(ev), 0n), T.Le(Nat.add(r2, m), r), w9), M.snd(T.Le(Sm.works(ev), 0n), T.Le(Nat.add(r2, m), r), w9), Bk.cut_less(lag, Nat.mul(m, Sm.works(ev)), Bk.cut(lag, Nat.mul(m, Sm.works(ev)))), b2)

def low_form(+dd: Nat, +m: Nat, +l: Nat, +r: Nat, +h: LowLag(dd, m, l, r)) -> T.Le(Nat.add(l, r), Nat.add(Nat.mul(1116n, m), Nat.mul(dd, m))):
  %A.add_mul(1116n, dd, m) : T.Le(Nat.add(l, r), _)
  h

def ready_by(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), +k1: T.Le(N.oven(ev), 1n), +fv: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n), +b0n: T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +upn: St.OneOf(T.Le(nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), m))), +hr: T.Le(r2, Nat.mul(120n, m)), +b6: T.Le(Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +wo: T.Le(Sm.works(ev), N.oven(ev)), +b2: St.OneOf(T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n))), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n, m)), Nat.mul(5n, m)), Nat.mul(dd, m)), Nat.add(Nat.add(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), m))), h: St.OneOf(Change(ev, z, m, r, r2), LowLag(dd, m, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), r2))) -> Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>:
  match h:
    case Inl{+w9}:
      ready_split(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, k1, fv, b0n, upn, hr, b6, wo, b2, split(ev, z, m, r, r2, w9))
    case Inr{+w9}:
      ready_low(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, k1, fv, b0n, upn, hr, b6, wo, low_form(dd, m, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), r2, w9))

def turn_a(+d: Nat, +nn: Nat, +s: Nat, +h0: T.Le(Nat.add(d, nn), s)) -> T.Le(Nat.add(nn, d), s):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}], [nn, d, s], (h0, Unit{}), {==})

def turn_b(+s: Nat, +d: Nat, +nn: Nat, +h0: T.Le(s, Nat.add(d, nn))) -> T.Le(s, Nat.add(nn, d)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [s, nn, d], (h0, Unit{}), {==})

def fits_in(+d: Nat, +k: Nat, +n: Nat, +h0: T.Le(d, k)) -> T.Le(d, Nat.add(n, k)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [d, n, k], (h0, Unit{}), {==})

def ready_nn(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +book: Bk.Book(dd, m, lag, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +wo: T.Le(Sm.works(ev), N.oven(ev)), +fv: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), 5n), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), +prom: PromiseR(dd, ev, m, z, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), r, r2)) -> Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>:
  (+b0, +e1) = book
  (+b1, +e2) = e1
  (+b2, +e3) = e2
  (+b3, +e4) = e3
  (+b4, +e5) = e4
  (+b5, +b6) = e5
  (+hr, +hp) = prom
  ready_by(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, know, a0, a1, oven_one(ev), fv, M.fst(T.Le(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))), T.Le(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.add(Nat.add(Nat.add(Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), m), Nat.mul(25n, m)), Nat.mul(dd, m)), gs)), Bk.low_at(dd, m, lag, gs, n, Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), Sm.works(ev), N.oven(ev), fv, a0, a1, swap_a(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev), A.le_refl(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)))), swap_b(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev), A.le_refl(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)))), more_d(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), Sm.works(ev), A.le_refl(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))))), b0, b1, Bk.cut(lag, Nat.mul(m, Sm.works(ev))))), Bk.top_at(dd, m, lag, gs, n, Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), nn, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), Sm.works(ev), N.oven(ev), fv, a0, a1, swap_a(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev), A.le_refl(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)))), swap_b(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev), A.le_refl(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)))), more_d(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), Sm.works(ev), A.le_refl(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))))), b0, b1, b2), hr, b6, wo, b2, hp)

def ready_go(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +book: Bk.Book(dd, m, lag, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +wo: T.Le(Sm.works(ev), N.oven(ev)), +prom: PromiseR(dd, ev, m, z, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), r, r2)) -> Sigma<&2, &2, Nat, +nn => M.Both(M.Both(T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev)))), Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>)>:
  +e0 = {A.add_sub_of_le(Sm.works(ev), Nat.add(n, N.oven(ev)), fits_in(Sm.works(ev), N.oven(ev), n, wo)) : {Nat.add(Sm.works(ev), Nat.sub(Nat.add(n, N.oven(ev)), Sm.works(ev))) == Nat.add(n, N.oven(ev)) : Nat}}
  +a0 = {turn_a(Sm.works(ev), Nat.sub(Nat.add(n, N.oven(ev)), Sm.works(ev)), Nat.add(n, N.oven(ev)), A.le_of_eq(Nat.add(Sm.works(ev), Nat.sub(Nat.add(n, N.oven(ev)), Sm.works(ev))), Nat.add(n, N.oven(ev)), e0)) : T.Le(Nat.add(Nat.sub(Nat.add(n, N.oven(ev)), Sm.works(ev)), Sm.works(ev)), Nat.add(n, N.oven(ev)))}
  +a1 = {turn_b(Nat.add(n, N.oven(ev)), Sm.works(ev), Nat.sub(Nat.add(n, N.oven(ev)), Sm.works(ev)), A.le_of_eq(Nat.add(n, N.oven(ev)), Nat.add(Sm.works(ev), Nat.sub(Nat.add(n, N.oven(ev)), Sm.works(ev))), Equal.sym(Nat, Nat.add(Sm.works(ev), Nat.sub(Nat.add(n, N.oven(ev)), Sm.works(ev))), Nat.add(n, N.oven(ev)), e0))) : T.Le(Nat.add(n, N.oven(ev)), Nat.add(Nat.sub(Nat.add(n, N.oven(ev)), Sm.works(ev)), Sm.works(ev)))}
  (Nat.sub(Nat.add(n, N.oven(ev)), Sm.works(ev)), ((a0, a1), ready_nn(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, Nat.sub(Nat.add(n, N.oven(ev)), Sm.works(ev)), know, book, wo, seats(ev, f, b, z, n, c, x6, x8, u6, u8, w, know, fresh), a0, a1, prom)))

# ---- The visit ----

def new_cov(+l2: Nat, +vkp: Nat, +r2: Nat, +c1p: Nat, +nnp: Nat, +p: Nat, +ddp: Nat, +n2p: Nat, +v2p: Nat, +c2p: Nat, +h0: T.Le(Nat.add(Nat.add(l2, vkp), r2), Nat.add(c1p, Nat.add(Nat.add(nnp, Nat.mul(5n, p)), ddp))), +h1: T.Le(nnp, n2p), +h2: T.Le(v2p, vkp), +h3: T.Le(c1p, c2p)) -> T.Le(Nat.add(Nat.add(l2, v2p), r2), Nat.add(Nat.add(Nat.add(n2p, c2p), Nat.mul(5n, p)), ddp)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{5n, T.V{5n}}}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.Times{5n, T.V{5n}}}, T.V{6n}}, T.V{7n}}}, T.Claim{T.V{7n}, T.V{4n}}], [l2, v2p, r2, n2p, c2p, p, ddp, c1p], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.Times{5n, T.V{4n}}}, T.V{5n}}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{7n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.Times{5n, T.V{4n}}}, T.V{5n}}, T.V{6n}}}, T.Claim{T.V{1n}, T.V{7n}}], [l2, v2p, r2, n2p, p, ddp, c1p, vkp], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.Times{5n, T.V{4n}}}, T.V{5n}}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}, T.Plus{T.V{6n}, T.Plus{T.Plus{T.V{7n}, T.Times{5n, T.V{4n}}}, T.V{5n}}}}, T.Claim{T.V{7n}, T.V{3n}}], [l2, r2, vkp, n2p, p, ddp, c1p, nnp], (h0, (h1, Unit{})), {==}) : T.Le(Nat.add(Nat.add(l2, r2), vkp), Nat.add(Nat.add(Nat.add(n2p, Nat.mul(5n, p)), ddp), c1p))}, (h2, Unit{})), {==}) : T.Le(Nat.add(Nat.add(l2, v2p), r2), Nat.add(Nat.add(Nat.add(n2p, Nat.mul(5n, p)), ddp), c1p))}, (h3, Unit{})), {==})

def nn_n2(+nn: Nat, +d: Nat, +nk: Nat, +n2: Nat, +h0: T.Le(Nat.add(nn, d), nk), +h1: T.Le(nk, Nat.add(n2, d))) -> T.Le(nn, n2):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [nn, n2, d, nk], (h0, (h1, Unit{})), {==})

def v2_vk(+v2: Nat, +k: Nat, +v: Nat, +h0: T.Le(v2, Nat.add(k, v))) -> T.Le(v2, Nat.add(v, k)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [v2, v, k], (h0, Unit{}), {==})

def on_goes(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +c1: Nat, +z2: F.Z, +book: Bk.Book(dd, m, lag, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +cov: T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m)))), +n_: Nat, +c_: Nat, +x6_: Nat, +x8_: Nat, +u6_: Nat, +u8_: Nat, +w_: Nat, +know2: G.Know(Du.f_t(f), b, G.Mem{n_, c_, x6_, x8_, u6_, u8_, w_}, G.see(Du.f_l(f), z2)), +goes: G.Goes(Sm.works(ev), N.oven(ev), G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z), G.Mem{n_, c_, x6_, x8_, u6_, u8_, w_}, G.see(Du.f_l(f), z2))) -> Sigma<&2, &2, G.Mem, +h2 => Good(dd, f, m, b, z2, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), gs, r2, h2)>:
  (+g0, +t0) = goes
  (+g1, +t1) = t0
  (+g2, +t2) = t1
  (+g3, +t3) = t2
  (+g4, +t4) = t3
  (+g5, +t5) = t4
  (+g6, +t6) = t5
  (+g7, +t7) = t6
  (G.Mem{n_, c_, x6_, x8_, u6_, u8_, w_}, (know2, Bk.book_visit(dd, m, lag, gs, r, n, c, Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), w, n_, c_, Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z2), 7n), L.count(F.z_done(z2), 5n)), L.count(F.z_done(z2), 0n)), L.count(F.z_done(z2), 3n)), L.count(F.z_done(z2), 9n)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z2))), F.p_left(F.z_l(z2))), Nat.mul(20n, F.p_sand(F.z_h(z2)))), F.p_left(F.z_h(z2))), Nat.mul(20n, F.p_sand(F.z_a(z2)))), F.p_left(F.z_a(z2))), Nat.mul(20n, F.p_sand(F.z_r(z2)))), F.p_left(F.z_r(z2))), Nat.mul(20n, F.p_sand(F.z_e(z2)))), F.p_left(F.z_e(z2))), Nat.mul(20n, F.k_n(F.z_p(z2)))), Nat.mul(20n, F.k_n(F.z_y(z2)))), w_, Sm.works(ev), N.oven(ev), r2, five_of(Du.f_t(f), b, n_, c_, x6_, x8_, u6_, u8_, w_, F.p_sand(F.z_l(z2)), F.p_left(F.z_l(z2)), L.count(F.z_done(z2), 7n), F.p_sand(F.z_h(z2)), F.p_left(F.z_h(z2)), L.count(F.z_done(z2), 5n), F.p_sand(F.z_a(z2)), F.p_left(F.z_a(z2)), L.count(F.z_done(z2), 0n), F.p_sand(F.z_r(z2)), F.p_left(F.z_r(z2)), L.count(F.z_done(z2), 3n), F.p_sand(F.z_e(z2)), F.p_left(F.z_e(z2)), L.count(F.z_done(z2), 9n), F.k_n(F.z_p(z2)), F.k_n(F.z_y(z2)), L.count(F.z_done(z2), 14n), L.count(F.z_done(z2), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z2)))), F.z_u(z2), L.count(F.z_done(z2), 2n), F.z_v(z2), L.count(F.z_done(z2), 8n), know2), g0, g1, g4, g5, g6, g2, g3, book, new_cov(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m), r2, Nat.mul(c1, m), Nat.mul(nn, m), m, Nat.mul(dd, m), Nat.mul(n_, m), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z2), 7n), L.count(F.z_done(z2), 5n)), L.count(F.z_done(z2), 0n)), L.count(F.z_done(z2), 3n)), L.count(F.z_done(z2), 9n)), m), Nat.mul(c_, m), cov, A.mul_le_mul_r(nn, n_, m, nn_n2(nn, Sm.works(ev), Nat.add(n, N.oven(ev)), n_, a0, g1)), A.mul_le_mul_r(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z2), 7n), L.count(F.z_done(z2), 5n)), L.count(F.z_done(z2), 0n)), L.count(F.z_done(z2), 3n)), L.count(F.z_done(z2), 9n)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m, v2_vk(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z2), 7n), L.count(F.z_done(z2), 5n)), L.count(F.z_done(z2), 0n)), L.count(F.z_done(z2), 3n)), L.count(F.z_done(z2), 9n)), N.oven(ev), Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), g4)), A.mul_le_mul_r(c1, c_, m, t7)))))

def on_mem(m2: G.Mem, +dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +c1: Nat, +z2: F.Z, +book: Bk.Book(dd, m, lag, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +cov: T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m)))), +know2: G.Know(Du.f_t(f), b, m2, G.see(Du.f_l(f), z2)), +goes: G.Goes(Sm.works(ev), N.oven(ev), G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z), m2, G.see(Du.f_l(f), z2))) -> Sigma<&2, &2, G.Mem, +h2 => Good(dd, f, m, b, z2, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), gs, r2, h2)>:
  match m2:
    case G.Mem{+n_, +c_, +x6_, +x8_, +u6_, +u8_, +w_}:
      on_goes(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, c1, z2, book, a0, cov, n_, c_, x6_, x8_, u6_, u8_, w_, know2, goes)

def on_step(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +c1: Nat, +z2: F.Z, +book: Bk.Book(dd, m, lag, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +cov: T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m)))), +st: G.Step(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z), G.see(Du.f_l(f), z2), Sm.works(ev), N.oven(ev))) -> Sigma<&2, &2, G.Mem, +h2 => Good(dd, f, m, b, z2, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), gs, r2, h2)>:
  (+m2, +e) = st
  (+know2, +goes) = e
  on_mem(m2, dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, c1, z2, book, a0, cov, know2, goes)

def on_ready(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +nn: Nat, +book: Bk.Book(dd, m, lag, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +a0: T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), +does: Ff.Does(Du.env(f, b, ck), ev, z), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +h: Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>) -> Sigma<&2, &2, G.Mem, +h2 => Good(dd, f, m, b, Ff.after(Du.env(f, b, ck), ev, z), Nat.sub(lag, Nat.mul(m, Sm.works(ev))), gs, r2, h2)>:
  (+c1, +e0) = h
  (+know1, +e1) = e0
  (+fine, +cov) = e1
  on_step(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, c1, Ff.after(Du.env(f, b, ck), ev, z), book, a0, cov, Vi.visit(ev, Du.env(f, b, ck), z, n, c1, x6, x8, u6, u8, w, know1, fresh, fine, does))

def on_go(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +book: Bk.Book(dd, m, lag, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +does: Ff.Does(Du.env(f, b, ck), ev, z), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +h: Sigma<&2, &2, Nat, +nn => M.Both(M.Both(T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev)))), Sigma<&2, &2, Nat, +c1 => M.Both(G.Know(Du.f_t(f), b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), M.Both(N.FineAt(Du.env(f, b, ck), ev, z, G.Mem{n, c1, x6, x8, u6, u8, w}), T.Le(Nat.add(Nat.add(Nat.sub(lag, Nat.mul(m, Sm.works(ev))), Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), N.oven(ev)), m)), r2), Nat.add(Nat.mul(c1, m), Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))))))>)>) -> Sigma<&2, &2, G.Mem, +h2 => Good(dd, f, m, b, Ff.after(Du.env(f, b, ck), ev, z), Nat.sub(lag, Nat.mul(m, Sm.works(ev))), gs, r2, h2)>:
  (+nn, +e0) = h
  (+aa, +rd) = e0
  on_ready(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, nn, book, M.fst(T.Le(Nat.add(nn, Sm.works(ev)), Nat.add(n, N.oven(ev))), T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev))), aa), does, fresh, rd)

def on_good(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +good: Good(dd, f, m, b, z, lag, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}), +does: Ff.Does(Du.env(f, b, ck), ev, z), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +prom: PromiseR(dd, ev, m, z, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), r, r2)) -> Sigma<&2, &2, G.Mem, +h2 => Good(dd, f, m, b, Ff.after(Du.env(f, b, ck), ev, z), Nat.sub(lag, Nat.mul(m, Sm.works(ev))), gs, r2, h2)>:
  (+know, +book) = good
  on_go(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, book, does, fresh, ready_go(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, know, book, fresh, works_low(ev, Du.env(f, b, ck), z, does), prom))

def on_h(h: G.Mem, +dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +good: Good(dd, f, m, b, z, lag, gs, r, h), +does: Ff.Does(Du.env(f, b, ck), ev, z), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +prom: PromiseR(dd, ev, m, z, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), r, r2)) -> Sigma<&2, &2, G.Mem, +h2 => Good(dd, f, m, b, Ff.after(Du.env(f, b, ck), ev, z), Nat.sub(lag, Nat.mul(m, Sm.works(ev))), gs, r2, h2)>:
  match h:
    case G.Mem{+n, +c, +x6, +x8, +u6, +u8, +w}:
      on_good(dd, f, m, b, z, lag, gs, r, r2, ck, ev, n, c, x6, x8, u6, u8, w, good, does, fresh, prom)

def on_sand(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +r2: Nat, +ck: Nat, +ev: Ff.Ev, +s: Sigma<&2, &2, G.Mem, +h => Good(dd, f, m, b, z, lag, gs, r, h)>, +does: Ff.Does(Du.env(f, b, ck), ev, z), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +prom: PromiseR(dd, ev, m, z, Nat.sub(lag, Nat.mul(m, Sm.works(ev))), r, r2)) -> Sigma<&2, &2, G.Mem, +h2 => Good(dd, f, m, b, Ff.after(Du.env(f, b, ck), ev, z), Nat.sub(lag, Nat.mul(m, Sm.works(ev))), gs, r2, h2)>:
  (+h, +good) = s
  on_h(h, dd, f, m, b, z, lag, gs, r, r2, ck, ev, good, does, fresh, prom)

def visits(x: Sm.Spot, +dd: Nat, +r: Nat, +r2: Nat, +ev: Ff.Ev, +s: SandR(dd, r, x), +v: Sm.Visit(ev, x), +g: PromiseR(dd, ev, Sm.s_m(x), Sm.s_z(x), Sm.s_lag(Sm.visited(ev, x)), r, r2)) -> SandR(dd, r2, Sm.visited(ev, x)):
  match x:
    case Sm.Spot{+f, +m, +owed, +b, +ck, +z, +lag, +gc, +gs}:
      (+does, +e0) = v
      (+fresh, +facts) = e0
      on_sand(dd, f, m, b, z, lag, gs, r, r2, ck, ev, s, does, fresh, g)

# FiveSeam.SandVisits for Sand and Promise.
def sand_visits(~room: Sm.Spot -> Nat, +dd: Nat, +x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +s: Sand(~room, dd, x), +v: Sm.Visit(ev, x), +g: Promise(~room, dd, ev, x)) -> Sand(~room, dd, Sm.visited(ev, x)):
  visits(x, dd, room(x), room(Sm.visited(ev, x)), ev, s, v, g)

# ---- The bound ----

def bound_on(+l: Nat, +vp: Nat, +np: Nat, +p: Nat, +ddp: Nat, +h0: T.Le(Nat.add(l, vp), Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp)), +h1: T.Le(np, Nat.mul(1225n, p))) -> T.Le(l, Nat.add(Nat.mul(1230n, p), ddp)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{1230n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.Times{5n, T.V{1n}}}, T.V{2n}}}, T.Claim{T.V{4n}, T.Times{1225n, T.V{1n}}}], [l, p, ddp, vp, np], (h0, (h1, Unit{})), {==})

def bound_sum(+dd: Nat, +p: Nat, +l: Nat, +h: T.Le(l, Nat.add(Nat.mul(1230n, p), Nat.mul(dd, p)))) -> T.Le(l, Nat.mul(Nat.add(1230n, dd), p)):
  %Equal.sym(Nat, Nat.mul(Nat.add(1230n, dd), p), Nat.add(Nat.mul(1230n, p), Nat.mul(dd, p)), A.add_mul(1230n, dd, p)) : T.Le(l, _)
  h

def bound_good(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +good: Good(dd, f, m, b, z, lag, gs, r, G.Mem{n, c, x6, x8, u6, u8, w})) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):
  (+know, +book) = good
  (+b0, +e0) = book
  bound_sum(dd, m, lag, bound_on(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m), Nat.mul(n, m), m, Nat.mul(dd, m), b0, A.mul_le_mul_r(n, 1225n, m, most_of(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know))))

def bound_h(h: G.Mem, +dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +good: Good(dd, f, m, b, z, lag, gs, r, h)) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):
  match h:
    case G.Mem{+n, +c, +x6, +x8, +u6, +u8, +w}:
      bound_good(dd, f, m, b, z, lag, gs, r, n, c, x6, x8, u6, u8, w, good)

def bound_at(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +s: Sigma<&2, &2, G.Mem, +h => Good(dd, f, m, b, z, lag, gs, r, h)>) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):
  (+h, +good) = s
  bound_h(h, dd, f, m, b, z, lag, gs, r, good)

def bounds_r(x: Sm.Spot, +dd: Nat, +r: Nat, +s: SandR(dd, r, x)) -> T.Le(Sm.s_lag(x), Nat.mul(Nat.add(1230n, dd), Sm.s_m(x))):
  match x:
    case Sm.Spot{+f, +m, +owed, +b, +ck, +z, +lag, +gc, +gs}:
      bound_at(dd, f, m, b, z, lag, gs, r, s)

# FiveSeam.Bounds, with dd ticks more.
def bounds(~room: Sm.Spot -> Nat, +dd: Nat, +x: Sm.Spot, +p: Sm.Par(x), +s: Sand(~room, dd, x)) -> T.Le(Sm.s_lag(x), Nat.mul(Nat.add(1230n, dd), Sm.s_m(x))):
  bounds_r(x, dd, room(x), s)
