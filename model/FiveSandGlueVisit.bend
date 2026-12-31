import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveCook.bend as Ck
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveGive.bend as Fg
import ./FiveKay.bend as Co
import ./FiveLink.bend as Lk
import ./FiveMoves.bend as Fm
import ./FiveOven.bend as Ov
import ./FiveQuiet.bend as Qu
import ./FiveSandGlue.bend as G
import ./FiveSandGlueArms.bend as V6
import ./FiveSandGlueCook.bend as K
import ./FiveSandGlueFine.bend as N
import ./FiveSandGlueLow.bend as Lo
import ./FiveSeam.bend as Sm
import ./FiveShip.bend as Sh
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# Every visit of a tick is one of the events of the sand half, for each order and both timings.
# Written by explore/other/bend/gluez.py.

# ---- Nothing that counts for sand ----

# The view of z where done is the list of those visited.
def seen(+l: B.Luck, +done: +List<Nat>, +z: F.Z) -> G.See:
  G.See{F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(done, 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(done, 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(done, 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(done, 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(done, 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(done, 14n), L.count(done, 12n), M.ones(En5.east_next(En5.six(l), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(done, 2n), F.z_v(z), L.count(done, 8n)}

def one_same_by(first: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, Fg.either(first, Fg.fed(En.Coal{}, F.L{}, z), Fg.fed(En.Coal{}, F.H{}, z))) == seen(l, done, z) : G.See}:
  match first:
    case True{}:
      {==}
    case False{}:
      {==}

def one_same(+l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, Co.one_coal(z)) == seen(l, done, z) : G.See}:
  one_same_by(Fg.room(En.Coal{}, F.L{}, z), l, done, z)

def pour_same(n: Nat, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, Co.pour(n, z)) == seen(l, done, z) : G.See}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      %Equal.sym(G.See, seen(l, done, Co.one_coal(Co.pour(m, z))), seen(l, done, Co.pour(m, z)), one_same(l, done, Co.pour(m, z))) : {_ == seen(l, done, z) : G.See}
      pour_same(m, l, done, z)

def list_6(off: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, z) == seen(l, Sh.done_of(off, 6n, done), z) : G.See}:
  match off:
    case True{}:
      {==}
    case False{}:
      {==}

def list_13(off: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, z) == seen(l, Sh.done_of(off, 13n, done), z) : G.See}:
  match off:
    case True{}:
      {==}
    case False{}:
      {==}

def list_15(off: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, z) == seen(l, Sh.done_of(off, 15n, done), z) : G.See}:
  match off:
    case True{}:
      {==}
    case False{}:
      {==}

def list_16(off: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, z) == seen(l, Sh.done_of(off, 16n, done), z) : G.See}:
  match off:
    case True{}:
      {==}
    case False{}:
      {==}

def list_17(off: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, z) == seen(l, Sh.done_of(off, 17n, done), z) : G.See}:
  match off:
    case True{}:
      {==}
    case False{}:
      {==}

def list_18(off: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, z) == seen(l, Sh.done_of(off, 18n, done), z) : G.See}:
  match off:
    case True{}:
      {==}
    case False{}:
      {==}

def list_19(off: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, z) == seen(l, Sh.done_of(off, 19n, done), z) : G.See}:
  match off:
    case True{}:
      {==}
    case False{}:
      {==}

def list_20(off: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, z) == seen(l, Sh.done_of(off, 20n, done), z) : G.See}:
  match off:
    case True{}:
      {==}
    case False{}:
      {==}

def list_21(off: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, z) == seen(l, Sh.done_of(off, 21n, done), z) : G.See}:
  match off:
    case True{}:
      {==}
    case False{}:
      {==}

def belt(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +s: F.Strip, +g: Nat) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Coal{s, g}, z)), 0n, 0n):
  +e1 = {pour_same(g, Ff.e_l(en), Sh.done_of(Co.off(s), 13n, F.z_done(z)), z) : {seen(Ff.e_l(en), Sh.done_of(Co.off(s), 13n, F.z_done(z)), Co.pour(g, z)) == seen(Ff.e_l(en), Sh.done_of(Co.off(s), 13n, F.z_done(z)), z) : G.See}}
  G.still_as(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Coal{s, g}, z)), (%Equal.sym(G.See, seen(Ff.e_l(en), Sh.done_of(Co.off(s), 13n, F.z_done(z)), Co.pour(g, z)), seen(Ff.e_l(en), Sh.done_of(Co.off(s), 13n, F.z_done(z)), z), e1) : {seen(Ff.e_l(en), F.z_done(z), z) == _ : G.See}
    list_13(Co.off(s), Ff.e_l(en), F.z_done(z), z)), know)

def roll(w9: Sh.Ship, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +s: F.Strip, +sd: Nat) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Roll{w9, s, sd}, z)), 0n, 0n):
  match w9:
    case Sh.Cee{}:
      G.still_as(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Roll{Sh.Cee{}, s, sd}, z)), list_6(Sh.off(s), Ff.e_l(en), F.z_done(z), z), know)
    case Sh.Jay{}:
      G.still_as(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Roll{Sh.Jay{}, s, sd}, z)), list_15(Sh.off(s), Ff.e_l(en), F.z_done(z), z), know)
    case Sh.Eye{}:
      G.still_as(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Roll{Sh.Eye{}, s, sd}, z)), list_16(Sh.off(s), Ff.e_l(en), F.z_done(z), z), know)

def bare(w9: Qu.Bare, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z))) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Bare{w9}, z)), 0n, 0n):
  match w9:
    case Qu.B17{}:
      G.still_as(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Bare{Qu.B17{}}, z)), list_17(Qu.rests(Qu.B17{}, z), Ff.e_l(en), F.z_done(z), z), know)
    case Qu.B18{}:
      G.still_as(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Bare{Qu.B18{}}, z)), list_18(Qu.rests(Qu.B18{}, z), Ff.e_l(en), F.z_done(z), z), know)

def outlet(w9: Qu.Outlet, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z))) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Outlet{w9}, z)), 0n, 0n):
  match w9:
    case Qu.O19{}:
      G.still_as(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Outlet{Qu.O19{}}, z)), list_19(False{}, Ff.e_l(en), F.z_done(z), z), know)
    case Qu.O20{}:
      G.still_as(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Outlet{Qu.O20{}}, z)), list_20(False{}, Ff.e_l(en), F.z_done(z), z), know)
    case Qu.O21{}:
      G.still_as(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Outlet{Qu.O21{}}, z)), list_21(False{}, Ff.e_l(en), F.z_done(z), z), know)

# The same view in other words.
def as_seen(+tm: M.Timing, +b: F.Beat, +m: G.Mem, +s: G.See, +s2: G.See, +s3: G.See, +d: Nat, +k: Nat, +e: {s3 == s2 : G.See}, st: G.Step(tm, b, m, s, s2, d, k)) -> G.Step(tm, b, m, s, s3, d, k):
  %Equal.sym(G.See, s3, s2, e) : G.Step(tm, b, m, s, _, d, k)
  st

# ---- The conveyor O ----

def link_same(ok: Bool, +en: Ff.Env, +z: F.Z) -> {G.see(Ff.e_l(en), F.set_done(Con{14n, F.z_done(z)}, F.set_link(F.Tank{Lk.less(ok, F.k_n(F.z_y(z))), Lk.take_of(Lk.is_go(Ff.e_b(en)), F.k_n(F.z_y(z)), F.k_take(F.z_y(z))), F.k_turn(F.z_y(z)), True{}}, Lk.filled(ok, z)))) == G.See{F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), Lo.plus_if(ok, F.k_n(F.z_p(z))), Lk.less(ok, F.k_n(F.z_y(z))), 1n+L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n)} : G.See}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def link(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 14n) == 0n : Nat}) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Link{}, z)), 0n, 0n):
  as_seen(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.See{F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), Lo.plus_if(Lo.sends(Ff.e_b(en), F.k_n(F.z_y(z)), F.k_n(F.z_p(z))), F.k_n(F.z_p(z))), Lk.less(Lo.sends(Ff.e_b(en), F.k_n(F.z_y(z)), F.k_n(F.z_p(z))), F.k_n(F.z_y(z))), 1n+L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n)}, G.see(Ff.e_l(en), Ff.after(en, Ff.Link{}, z)), 0n, 0n, link_same(Lk.sends(Ff.e_b(en), z), en, z),
    Lo.link(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, e0))

# ---- The phase end P ----

def gate_same(r: Bool, +en: Ff.Env, +z: F.Z) -> {G.see(Ff.e_l(en), F.set_done(Con{12n, F.z_done(z)}, F.set_end(F.Tank{En5.less(En5.Gate{}, F.k_n(F.z_p(z))), F.k_take(F.z_p(z)), En5.turn_after(En5.six(Ff.e_l(en)), En5.Gate{}, F.k_turn(F.z_p(z))), True{}}, Fg.either(r, Fg.fed(En.Sand{}, F.H{}, z), Fg.fed(En.Sand{}, F.L{}, z))))) == G.See{Lo.plus_if(Lo.eat_l(En5.Gate{}, r), F.p_sand(F.z_l(z))), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), Lo.plus_if(Lo.eat_h(En5.Gate{}, r), F.p_sand(F.z_h(z))), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), Lo.plus_if(Lo.eat_e(En5.Gate{}), F.p_sand(F.z_e(z))), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), En5.less(En5.Gate{}, F.k_n(F.z_p(z))), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), 1n+L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), En5.turn_after(En5.six(Ff.e_l(en)), En5.Gate{}, F.k_turn(F.z_p(z))))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n)} : G.See}:
  match r:
    case True{}:
      {==}
    case False{}:
      {==}

def end_same(x: En5.Went, +en: Ff.Env, +z: F.Z) -> {G.see(Ff.e_l(en), F.set_done(Con{12n, F.z_done(z)}, F.set_end(F.Tank{En5.less(x, F.k_n(F.z_p(z))), F.k_take(F.z_p(z)), En5.turn_after(En5.six(Ff.e_l(en)), x, F.k_turn(F.z_p(z))), True{}}, En5.eats(x, z)))) == G.See{Lo.plus_if(Lo.eat_l(x, Nat.is_lt(F.p_sand(F.z_h(z)), 10n)), F.p_sand(F.z_l(z))), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), Lo.plus_if(Lo.eat_h(x, Nat.is_lt(F.p_sand(F.z_h(z)), 10n)), F.p_sand(F.z_h(z))), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), Lo.plus_if(Lo.eat_e(x), F.p_sand(F.z_e(z))), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), En5.less(x, F.k_n(F.z_p(z))), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), 1n+L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), En5.turn_after(En5.six(Ff.e_l(en)), x, F.k_turn(F.z_p(z))))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n)} : G.See}:
  match x:
    case En5.Kept{}:
      {==}
    case En5.East{}:
      {==}
    case En5.Gate{}:
      gate_same(Nat.is_lt(F.p_sand(F.z_h(z)), 10n), en, z)

def end(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 12n) == 0n : Nat}) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.End{}, z)), 0n, 0n):
  as_seen(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.See{Lo.plus_if(Lo.eat_l(En5.goes(Ff.e_l(en), z), Nat.is_lt(F.p_sand(F.z_h(z)), 10n)), F.p_sand(F.z_l(z))), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), Lo.plus_if(Lo.eat_h(En5.goes(Ff.e_l(en), z), Nat.is_lt(F.p_sand(F.z_h(z)), 10n)), F.p_sand(F.z_h(z))), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), Lo.plus_if(Lo.eat_e(En5.goes(Ff.e_l(en), z)), F.p_sand(F.z_e(z))), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), En5.less(En5.goes(Ff.e_l(en), z), F.k_n(F.z_p(z))), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), 1n+L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), En5.turn_after(En5.six(Ff.e_l(en)), En5.goes(Ff.e_l(en), z), F.k_turn(F.z_p(z))))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n)}, G.see(Ff.e_l(en), Ff.after(en, Ff.End{}, z)), 0n, 0n, end_same(En5.goes(Ff.e_l(en), z), en, z),
    Lo.end(Ff.e_t(en), Ff.e_b(en), En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z))), En5.east_next(En5.six(Ff.e_l(en)), En5.turn_after(En5.six(Ff.e_l(en)), En5.goes(Ff.e_l(en), z), F.k_turn(F.z_p(z)))), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, e0, En5.turns_round(En5.six(Ff.e_l(en)), En5.goes(Ff.e_l(en), z), F.k_turn(F.z_p(z)))))

# ---- The smelters ----

def cook_l(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +a0: Nat, +s0: Nat, +m0: Nat, +q0: U32, +turn: Nat, +left: Nat, +did: Nat, +n0: Nat, +strip: F.Strip, +woke: Bool, +g0: Fm.Trio, +e0: {L.count(F.z_done(z), 7n) == 0n : Nat}, +fine: N.FineAt(en, Ff.Cook{F.L{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z, G.Mem{n, c, x6, x8, u6, u8, w}), +h: Ff.Does(en, Ff.Cook{F.L{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Cook{F.L{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z)), did, 1n):
  (+h0, +h9) = h
  K.cook_l(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), F.had_of(Ff.e_b(en)), F.p_coal(F.z_l(z)), F.p_made(F.z_l(z)), F.p_prog(F.z_l(z)), a0, s0, Nat.add(m0, n0), left, q0, did, know, A.le_of_eq(L.count(F.z_done(z), 7n), 0n, e0), fine, h0)

def cook_h(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +a0: Nat, +s0: Nat, +m0: Nat, +q0: U32, +turn: Nat, +left: Nat, +did: Nat, +n0: Nat, +strip: F.Strip, +woke: Bool, +g0: Fm.Trio, +e0: {L.count(F.z_done(z), 5n) == 0n : Nat}, +fine: N.FineAt(en, Ff.Cook{F.H{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z, G.Mem{n, c, x6, x8, u6, u8, w}), +h: Ff.Does(en, Ff.Cook{F.H{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Cook{F.H{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z)), did, 1n):
  (+h0, +h9) = h
  K.cook_h(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), F.had_of(Ff.e_b(en)), F.p_coal(F.z_h(z)), F.p_made(F.z_h(z)), F.p_prog(F.z_h(z)), a0, s0, Nat.add(m0, n0), left, q0, did, know, A.le_of_eq(L.count(F.z_done(z), 5n), 0n, e0), fine, h0)

def cook_a(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +a0: Nat, +s0: Nat, +m0: Nat, +q0: U32, +turn: Nat, +left: Nat, +did: Nat, +n0: Nat, +strip: F.Strip, +woke: Bool, +g0: Fm.Trio, +e0: {L.count(F.z_done(z), 0n) == 0n : Nat}, +fine: N.FineAt(en, Ff.Cook{F.A{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z, G.Mem{n, c, x6, x8, u6, u8, w}), +h: Ff.Does(en, Ff.Cook{F.A{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Cook{F.A{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z)), did, 1n):
  (+h0, +h9) = h
  K.cook_a(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), F.had_of(Ff.e_b(en)), F.p_coal(F.z_a(z)), F.p_made(F.z_a(z)), F.p_prog(F.z_a(z)), a0, s0, Nat.add(m0, n0), left, q0, did, know, A.le_of_eq(L.count(F.z_done(z), 0n), 0n, e0), fine, h0)

def cook_r(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +a0: Nat, +s0: Nat, +m0: Nat, +q0: U32, +turn: Nat, +left: Nat, +did: Nat, +n0: Nat, +strip: F.Strip, +woke: Bool, +g0: Fm.Trio, +e0: {L.count(F.z_done(z), 3n) == 0n : Nat}, +fine: N.FineAt(en, Ff.Cook{F.R{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z, G.Mem{n, c, x6, x8, u6, u8, w}), +h: Ff.Does(en, Ff.Cook{F.R{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Cook{F.R{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z)), did, 1n):
  (+h0, +h9) = h
  K.cook_r(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), F.had_of(Ff.e_b(en)), F.p_coal(F.z_r(z)), F.p_made(F.z_r(z)), F.p_prog(F.z_r(z)), a0, s0, Nat.add(m0, n0), left, q0, did, know, A.le_of_eq(L.count(F.z_done(z), 3n), 0n, e0), fine, h0)

def cook_e(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +a0: Nat, +s0: Nat, +m0: Nat, +q0: U32, +turn: Nat, +left: Nat, +did: Nat, +n0: Nat, +strip: F.Strip, +woke: Bool, +g0: Fm.Trio, +e0: {L.count(F.z_done(z), 9n) == 0n : Nat}, +fine: N.FineAt(en, Ff.Cook{F.E{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z, G.Mem{n, c, x6, x8, u6, u8, w}), +h: Ff.Does(en, Ff.Cook{F.E{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Cook{F.E{}, Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}}, z)), did, 1n):
  (+h0, +h9) = h
  K.cook_e(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), F.had_of(Ff.e_b(en)), F.p_coal(F.z_e(z)), F.p_made(F.z_e(z)), F.p_prog(F.z_e(z)), a0, s0, Nat.add(m0, n0), left, q0, did, know, A.le_of_eq(L.count(F.z_done(z), 9n), 0n, e0), fine, h0)

def cook(w9: F.Who, o: Ov.Out, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), Fm.src_at(Ov.src(w9))) == 0n : Nat}, +fine: N.FineAt(en, Ff.Cook{w9, o}, z, G.Mem{n, c, x6, x8, u6, u8, w}), +h: Ff.Does(en, Ff.Cook{w9, o}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Cook{w9, o}, z)), Ov.o_d(o), 1n):
  match w9 o:
    case F.L{} Ov.Out{+a0, +s0, +m0, +q0, +turn, +left, +did, +n0, +strip, +woke, +g0}:
      cook_l(en, z, n, c, x6, x8, u6, u8, w, know, a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0, e0, fine, h)
    case F.H{} Ov.Out{+a0, +s0, +m0, +q0, +turn, +left, +did, +n0, +strip, +woke, +g0}:
      cook_h(en, z, n, c, x6, x8, u6, u8, w, know, a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0, e0, fine, h)
    case F.A{} Ov.Out{+a0, +s0, +m0, +q0, +turn, +left, +did, +n0, +strip, +woke, +g0}:
      cook_a(en, z, n, c, x6, x8, u6, u8, w, know, a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0, e0, fine, h)
    case F.R{} Ov.Out{+a0, +s0, +m0, +q0, +turn, +left, +did, +n0, +strip, +woke, +g0}:
      cook_r(en, z, n, c, x6, x8, u6, u8, w, know, a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0, e0, fine, h)
    case F.E{} Ov.Out{+a0, +s0, +m0, +q0, +turn, +left, +did, +n0, +strip, +woke, +g0}:
      cook_e(en, z, n, c, x6, x8, u6, u8, w, know, a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0, e0, fine, h)

# ---- All ----

# ev is what happens at a visit, m the numbers before it. The new ones are about the state after it.
def visit(ev: Ff.Ev, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +fine: N.FineAt(en, ev, z, G.Mem{n, c, x6, x8, u6, u8, w}), +h: Ff.Does(en, ev, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, ev, z)), Sm.works(ev), N.oven(ev)):
  match ev:
    case Ff.Cook{+a, +o}:
      cook(a, o, en, z, n, c, x6, x8, u6, u8, w, know, e0, fine, h)
    case Ff.Coal{+s, +g}:
      belt(en, z, n, c, x6, x8, u6, u8, w, know, s, g)
    case Ff.Roll{+a, +s, +sd}:
      roll(a, en, z, n, c, x6, x8, u6, u8, w, know, s, sd)
    case Ff.End{}:
      end(en, z, n, c, x6, x8, u6, u8, w, know, e0)
    case Ff.Link{}:
      link(en, z, n, c, x6, x8, u6, u8, w, know, e0)
    case Ff.Six{+m, +a}:
      V6.visit6(a, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, h)
    case Ff.Eight{+m, +a}:
      V6.visit8(a, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, h)
    case Ff.Bare{+a}:
      bare(a, en, z, n, c, x6, x8, u6, u8, w, know)
    case Ff.Outlet{+a}:
      outlet(a, en, z, n, c, x6, x8, u6, u8, w, know)
