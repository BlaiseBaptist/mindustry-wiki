import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveEightGo.bend as E8
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveLift.bend as Li
import ./FiveSandGlue.bend as G
import ./FiveSandGlueClock.bend as C
import ./FiveSandGlueLift.bend as U
import ./FiveSixGo.bend as S6
import ./FiveSixOre.bend as So
import ./FiveSix.bend as Sx
import ./FiveMoves.bend as Fm
import ./FiveSixSi.bend as Si
import ./FiveState.bend as F
import ./FiveTurns.bend as Tn
import ./Law.bend as L
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# A visit of the unloaders 6 and 8, for the sand half, in the state of the print.
# Written by explore/other/bend/gluez.py.

# ---- The turns ----

# Coal goes after coal: silicon was passed over, and sand.
def coal_c3(-N: Data, -E: Data, h: M.Both(N, E)) -> N:
  (n, e) = h
  n

def coal_c2(-N: Data, -E: Data, h: St.OneOf({M.Coal{} == M.Sand{} : M.Item}, M.Both(N, E))) -> N:
  match h:
    case Inl{e}:
      Empty.absurd(N, U.coal_sand(e))
    case Inr{w}:
      coal_c3(N, E, w)

def coal_c1(-A: Data, -N: Data, -E: Data, h: M.Both(A, St.OneOf({M.Coal{} == M.Sand{} : M.Item}, M.Both(N, E)))) -> N:
  (a, b) = h
  coal_c2(N, E, b)

def coal_c(-A: Data, -N: Data, -E: Data, h: St.OneOf({M.Coal{} == M.Silicon{} : M.Item}, M.Both(A, St.OneOf({M.Coal{} == M.Sand{} : M.Item}, M.Both(N, E))))) -> N:
  match h:
    case Inl{e}:
      Empty.absurd(N, U.coal_silicon(e))
    case Inr{w}:
      coal_c1(A, N, E, w)

# Coal or silicon goes after silicon: sand was passed over.
def coal_s(-N: Data, -R: Data, h: St.OneOf({M.Coal{} == M.Sand{} : M.Item}, M.Both(N, R))) -> N:
  match h:
    case Inl{e}:
      Empty.absurd(N, U.coal_sand(e))
    case Inr{w}:
      coal_c3(N, R, w)

def silicon_s(-N: Data, -R: Data, h: St.OneOf({M.Silicon{} == M.Sand{} : M.Item}, M.Both(N, R))) -> N:
  match h:
    case Inl{e}:
      Empty.absurd(N, U.silicon_sand(e))
    case Inr{w}:
      coal_c3(N, R, w)

def coal6(last: M.Item, +z: F.Z, h: Ff.Turn(Ff.Not6(B.after_item(last), z), Ff.Not6(B.after_item(B.after_item(last)), z), last, M.Coal{})) -> St.OneOf(T.Le(1n+Tn.away(True{}, M.Coal{}, M.Sand{}), Tn.away(True{}, last, M.Sand{})), Ff.Not6(M.Sand{}, z)):
  match last:
    case M.Sand{}:
      Inl{{==}}
    case M.Coal{}:
      Inr{coal_c(Ff.Not6(M.Silicon{}, z), Ff.Not6(M.Sand{}, z), {M.Coal{} == M.Coal{} : M.Item}, h)}
    case M.Silicon{}:
      Inr{coal_s(Ff.Not6(M.Sand{}, z), St.OneOf({M.Coal{} == M.Coal{} : M.Item}, M.Both(Ff.Not6(M.Coal{}, z), {M.Coal{} == M.Silicon{} : M.Item})), h)}

def silicon6(last: M.Item, +z: F.Z, h: Ff.Turn(Ff.Not6(B.after_item(last), z), Ff.Not6(B.after_item(B.after_item(last)), z), last, M.Silicon{})) -> St.OneOf(T.Le(1n+Tn.away(True{}, M.Silicon{}, M.Sand{}), Tn.away(True{}, last, M.Sand{})), Ff.Not6(M.Sand{}, z)):
  match last:
    case M.Sand{}:
      Inl{{==}}
    case M.Coal{}:
      Inl{{==}}
    case M.Silicon{}:
      Inr{silicon_s(Ff.Not6(M.Sand{}, z), St.OneOf({M.Silicon{} == M.Coal{} : M.Item}, M.Both(Ff.Not6(M.Coal{}, z), {M.Silicon{} == M.Silicon{} : M.Item})), h)}

def coal8(last: M.Item, +z: F.Z, h: Ff.Turn(Ff.Not8(B.after_item(last), z), Ff.Not8(B.after_item(B.after_item(last)), z), last, M.Coal{})) -> St.OneOf(T.Le(1n+Tn.away(False{}, M.Coal{}, M.Sand{}), Tn.away(False{}, last, M.Sand{})), Ff.Not8(M.Sand{}, z)):
  match last:
    case M.Sand{}:
      Inl{{==}}
    case M.Coal{}:
      Inr{coal_c(Ff.Not8(M.Silicon{}, z), Ff.Not8(M.Sand{}, z), {M.Coal{} == M.Coal{} : M.Item}, h)}
    case M.Silicon{}:
      Inr{coal_s(Ff.Not8(M.Sand{}, z), St.OneOf({M.Coal{} == M.Coal{} : M.Item}, M.Both(Ff.Not8(M.Coal{}, z), {M.Coal{} == M.Silicon{} : M.Item})), h)}

# ---- Unloader 6 ----

def wait6(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +h: Ff.Does6(en, z, m, Ff.Wait6{})) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Wait6{}}, z)), 0n, 0n):
  (+ok, +me) = h
  U.wait6(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, know, e0, ok, (%Equal.sym(F.Arm, m, F.Arm{Ff.now(en, F.z_u(z)), F.m_last(F.z_u(z)), F.m_ps(F.z_u(z))}, me) : {F.m_time(_) == Ff.now(en, F.z_u(z)) : U32}
    {==}), (%Equal.sym(F.Arm, m, F.Arm{Ff.now(en, F.z_u(z)), F.m_last(F.z_u(z)), F.m_ps(F.z_u(z))}, me) : {F.m_last(_) == F.m_last(F.z_u(z)) : M.Item}
    {==}))

def idle6c(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en)))), +me: {m == F.Arm{M.lower(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))), F.m_last(F.z_u(z)), F.m_ps(F.z_u(z))} : F.Arm}, +h: M.Both(Ff.Not6(M.Coal{}, z), Ff.Not6(M.Sand{}, z))) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Idle6{}}, z)), 0n, 0n):
  (nc, +ns) = h
  U.other6(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, False{}, F.m_last(F.z_u(z)), know, e0, g, (%Equal.sym(F.Arm, m, F.Arm{M.lower(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))), F.m_last(F.z_u(z)), F.m_ps(F.z_u(z))}, me) : {F.m_time(_) == M.lower(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))) : U32}
    {==}), (%Equal.sym(F.Arm, m, F.Arm{M.lower(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))), F.m_last(F.z_u(z)), F.m_ps(F.z_u(z))}, me) : {F.m_last(_) == F.m_last(F.z_u(z)) : M.Item}
    {==}), U.pass6(T.Le(1n+Tn.away(True{}, F.m_last(F.z_u(z)), M.Sand{}), Tn.away(True{}, F.m_last(F.z_u(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, Inr{ns}))

def idle6b(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en)))), +h: M.Both({m == F.Arm{M.lower(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))), F.m_last(F.z_u(z)), F.m_ps(F.z_u(z))} : F.Arm}, M.Both(Ff.Not6(M.Coal{}, z), Ff.Not6(M.Sand{}, z)))) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Idle6{}}, z)), 0n, 0n):
  (+me, +h2) = h
  idle6c(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, me, h2)

def idle6(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +h: Ff.Does6(en, z, m, Ff.Idle6{})) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Idle6{}}, z)), 0n, 0n):
  (+g, +h1) = h
  idle6b(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, h1)

def silicon_6(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +next: M.Load, +gg: Fm.Trio, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en)))), +turn: Ff.Turn(Ff.Not6(B.after_item(F.m_last(F.z_u(z))), z), Ff.Not6(B.after_item(B.after_item(F.m_last(F.z_u(z)))), z), F.m_last(F.z_u(z)), M.Silicon{}), +mt: {F.m_time(m) == (Ff.now(en, F.z_u(z)) - P.full(Ff.e_t(en)) : U32) : U32}, +ml: {F.m_last(m) == M.Silicon{} : M.Item}) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Sil6{next, gg}}, z)), 0n, 0n):
  U.other6(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Silicon{}, know, e0, g, mt, ml, U.pass6(T.Le(1n+Tn.away(True{}, M.Silicon{}, M.Sand{}), Tn.away(True{}, F.m_last(F.z_u(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, silicon6(F.m_last(F.z_u(z)), z, turn)))

def silicon_at6(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +next: M.Load, +gg: Fm.Trio, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +h: Ff.Does6(en, z, m, Ff.Sil6{next, gg})) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Sil6{next, gg}}, z)), 0n, 0n):
  (+g, +h1) = h
  (+t0, +h2) = h1
  (+mt, +h3) = h2
  (+ml, +h4) = h3
  silicon_6(en, z, n, c, x6, x8, u6, u8, w, m, next, gg, know, e0, g, M.snd(Unit, Ff.Turn(Ff.Not6(B.after_item(F.m_last(F.z_u(z))), z), Ff.Not6(B.after_item(B.after_item(F.m_last(F.z_u(z)))), z), F.m_last(F.z_u(z)), M.Silicon{}), t0), mt, ml)

def coal_6(x: S6.Way6, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en)))), +turn: Ff.Turn(Ff.Not6(B.after_item(F.m_last(F.z_u(z))), z), Ff.Not6(B.after_item(B.after_item(F.m_last(F.z_u(z)))), z), F.m_last(F.z_u(z)), M.Coal{}), +mt: {F.m_time(m) == S6.clock(x, Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Coal{} : M.Item}) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Ore6{En.Coal{}, x}}, z)), 0n, 0n):
  match x:
    case S6.Keep{}:
      U.other6(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, False{}, M.Coal{}, know, e0, g, mt, ml, U.pass6(T.Le(1n+Tn.away(True{}, M.Coal{}, M.Sand{}), Tn.away(True{}, F.m_last(F.z_u(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal6(F.m_last(F.z_u(z)), z, turn)))
    case S6.AR{}:
      U.other6(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass6(T.Le(1n+Tn.away(True{}, M.Coal{}, M.Sand{}), Tn.away(True{}, F.m_last(F.z_u(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal6(F.m_last(F.z_u(z)), z, turn)))
    case S6.AH{}:
      U.other6(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass6(T.Le(1n+Tn.away(True{}, M.Coal{}, M.Sand{}), Tn.away(True{}, F.m_last(F.z_u(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal6(F.m_last(F.z_u(z)), z, turn)))
    case S6.RH{}:
      U.other6(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass6(T.Le(1n+Tn.away(True{}, M.Coal{}, M.Sand{}), Tn.away(True{}, F.m_last(F.z_u(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal6(F.m_last(F.z_u(z)), z, turn)))
    case S6.HR{}:
      U.other6(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass6(T.Le(1n+Tn.away(True{}, M.Coal{}, M.Sand{}), Tn.away(True{}, F.m_last(F.z_u(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal6(F.m_last(F.z_u(z)), z, turn)))

def keep_6(+ua: Nat, +ur: Nat, +uh: Nat, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == S6.clock(S6.Keep{}, Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: S6.Why(En.Sand{}, S6.Keep{}, z, ua, ur, uh)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Ore6{En.Sand{}, S6.Keep{}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +r1) = r0
  U.other6(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, False{}, M.Sand{}, know, e0, g, mt, ml, Inr{Inr{(w0, (A.le_of_eq(F.p_sand(F.z_h(z)), F.p_sand(F.z_r(z)), Equal.sym(Nat, F.p_sand(F.z_r(z)), F.p_sand(F.z_h(z)), w1)), A.le_of_eq(F.p_sand(F.z_r(z)), F.p_sand(F.z_h(z)), w1)))}})

def go_ar(+ua: Nat, +ur: Nat, +uh: Nat, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == S6.clock(S6.AR{}, Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: S6.Why(En.Sand{}, S6.AR{}, z, ua, ur, uh)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Ore6{En.Sand{}, S6.AR{}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +w2) = r0
  U.sand6_ra(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, Nat.sub(F.p_sand(F.z_r(z)), 1n), know, e0, g, mt, ml, U.sub_a(F.p_sand(F.z_r(z)), w1), U.sub_b(F.p_sand(F.z_r(z)), w1), w0, w2)

def go_ah(+ua: Nat, +ur: Nat, +uh: Nat, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == S6.clock(S6.AH{}, Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: S6.Why(En.Sand{}, S6.AH{}, z, ua, ur, uh)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Ore6{En.Sand{}, S6.AH{}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +w2) = r0
  U.sand6_ha(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, Nat.sub(F.p_sand(F.z_h(z)), 1n), know, e0, g, mt, ml, U.sub_a(F.p_sand(F.z_h(z)), w1), U.sub_b(F.p_sand(F.z_h(z)), w1), w0, w2)

def late_r2(+z: F.Z, +ua: Nat, +ur: Nat, h: M.Both({F.p_sand(F.z_r(z)) == 0n : Nat}, T.Le(ua, ur))) -> T.Le(F.p_sand(F.z_r(z)), 0n):
  (+e, +w) = h
  A.le_of_eq(F.p_sand(F.z_r(z)), 0n, e)

def late_r(+z: F.Z, +ua: Nat, +ur: Nat, +h: S6.Late_R(En.Sand{}, z, ua, ur)) -> St.OneOf(T.Le(10n, F.p_sand(F.z_a(z))), T.Le(F.p_sand(F.z_r(z)), 0n)):
  match h:
    case Inl{+w}:
      Inl{w}
    case Inr{w}:
      Inr{late_r2(z, ua, ur, w)}

def go_rh(+ua: Nat, +ur: Nat, +uh: Nat, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == S6.clock(S6.RH{}, Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: S6.Why(En.Sand{}, S6.RH{}, z, ua, ur, uh)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Ore6{En.Sand{}, S6.RH{}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +w2) = r0
  U.sand6_hr(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, Nat.sub(F.p_sand(F.z_h(z)), 1n), know, e0, g, mt, ml, U.sub_a(F.p_sand(F.z_h(z)), U.one_of_more(F.p_sand(F.z_r(z)), F.p_sand(F.z_h(z)), w1)), U.sub_b(F.p_sand(F.z_h(z)), U.one_of_more(F.p_sand(F.z_r(z)), F.p_sand(F.z_h(z)), w1)), w0, w1, late_r(z, ua, ur, w2))

def late_h2(+z: F.Z, +ua: Nat, +uh: Nat, h: M.Both({F.p_sand(F.z_h(z)) == 0n : Nat}, T.Le(ua, uh))) -> T.Le(F.p_sand(F.z_h(z)), 0n):
  (+e, +w) = h
  A.le_of_eq(F.p_sand(F.z_h(z)), 0n, e)

def late_h(+z: F.Z, +ua: Nat, +uh: Nat, +h: S6.Late_H(En.Sand{}, z, ua, uh)) -> St.OneOf(T.Le(10n, F.p_sand(F.z_a(z))), T.Le(F.p_sand(F.z_h(z)), 0n)):
  match h:
    case Inl{+w}:
      Inl{w}
    case Inr{w}:
      Inr{late_h2(z, ua, uh, w)}

def go_hr(+ua: Nat, +ur: Nat, +uh: Nat, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == S6.clock(S6.HR{}, Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: S6.Why(En.Sand{}, S6.HR{}, z, ua, ur, uh)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Ore6{En.Sand{}, S6.HR{}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +w2) = r0
  U.sand6_rh(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, Nat.sub(F.p_sand(F.z_r(z)), 1n), know, e0, g, mt, ml, U.sub_a(F.p_sand(F.z_r(z)), U.one_of_more(F.p_sand(F.z_h(z)), F.p_sand(F.z_r(z)), w1)), U.sub_b(F.p_sand(F.z_r(z)), U.one_of_more(F.p_sand(F.z_h(z)), F.p_sand(F.z_r(z)), w1)), w0, w1, late_h(z, ua, uh, w2))

def sand_6(x: S6.Way6, +ua: Nat, +ur: Nat, +uh: Nat, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == S6.clock(x, Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: S6.Why(En.Sand{}, x, z, ua, ur, uh)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Ore6{En.Sand{}, x}}, z)), 0n, 0n):
  match x:
    case S6.Keep{}:
      keep_6(ua, ur, uh, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case S6.AR{}:
      go_ar(ua, ur, uh, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case S6.AH{}:
      go_ah(ua, ur, uh, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case S6.RH{}:
      go_rh(ua, ur, uh, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case S6.HR{}:
      go_hr(ua, ur, uh, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)

def ore_6(o: En.Ore, x: S6.Way6, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +ua: Nat, +ur: Nat, +uh: Nat, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en)))), +turn: Ff.Turn(Ff.Not6(B.after_item(F.m_last(F.z_u(z))), z), Ff.Not6(B.after_item(B.after_item(F.m_last(F.z_u(z)))), z), F.m_last(F.z_u(z)), En.item(o)), +mt: {F.m_time(m) == S6.clock(x, Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == En.item(o) : M.Item}, +h: S6.Why(o, x, z, ua, ur, uh)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Ore6{o, x}}, z)), 0n, 0n):
  match o:
    case En.Coal{}:
      coal_6(x, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, turn, mt, ml)
    case En.Sand{}:
      sand_6(x, ua, ur, uh, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)

def ore_at6(+o: En.Ore, +x: S6.Way6, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +h: Ff.Does6(en, z, m, Ff.Ore6{o, x})) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, Ff.Ore6{o, x}}, z)), 0n, 0n):
  (+g, h1) = h
  (+t0, h2) = h1
  (+g_, s0) = h2
  (+ua, s1) = s0
  (+ur, s2) = s1
  (+uh, s3) = s2
  (+q, s4) = s3
  (+qa, s5) = s4
  (+qr, s6) = s5
  (+qh, s7) = s6
  (+ps, r0) = s7
  (+me, r1) = r0
  (+why, +me2) = r1
  ore_6(o, x, en, z, n, c, x6, x8, u6, u8, w, m, ua, ur, uh, know, e0, g, M.snd(Ff.Can6(En.item(o), z), Ff.Turn(Ff.Not6(B.after_item(F.m_last(F.z_u(z))), z), Ff.Not6(B.after_item(B.after_item(F.m_last(F.z_u(z)))), z), F.m_last(F.z_u(z)), En.item(o)), t0), (%Equal.sym(F.Arm, m, F.Arm{S6.clock(x, Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))), En.item(o), Sx.trio(q, qa, qr, qh)}, me) : {F.m_time(_) == S6.clock(x, Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))) : U32}
    {==}), (%Equal.sym(F.Arm, m, F.Arm{S6.clock(x, Ff.now(en, F.z_u(z)), P.full(Ff.e_t(en))), En.item(o), Sx.trio(q, qa, qr, qh)}, me) : {F.m_last(_) == En.item(o) : M.Item}
    {==}), why)

# Unloader 6 is visited.
def visit6(u: Ff.Lift6, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 2n) == 0n : Nat}, +h: Ff.Does6(en, z, m, u)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Six{m, u}, z)), 0n, 0n):
  match u:
    case Ff.Wait6{}:
      wait6(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, h)
    case Ff.Idle6{}:
      idle6(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, h)
    case Ff.Ore6{+a, +x}:
      ore_at6(a, x, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, h)
    case Ff.Sil6{+next, +gg}:
      silicon_at6(en, z, n, c, x6, x8, u6, u8, w, m, next, gg, know, e0, h)

# ---- Unloader 8 ----

def wait8(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +h: Ff.Does8(en, z, m, Ff.Wait8{})) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Wait8{}}, z)), 0n, 0n):
  (+ok, +me) = h
  U.wait8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, know, e0, ok, (%Equal.sym(F.Arm, m, F.Arm{Ff.now(en, F.z_v(z)), F.m_last(F.z_v(z)), F.m_ps(F.z_v(z))}, me) : {F.m_time(_) == Ff.now(en, F.z_v(z)) : U32}
    {==}), (%Equal.sym(F.Arm, m, F.Arm{Ff.now(en, F.z_v(z)), F.m_last(F.z_v(z)), F.m_ps(F.z_v(z))}, me) : {F.m_last(_) == F.m_last(F.z_v(z)) : M.Item}
    {==}))

def idle8c(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +me: {m == F.Arm{M.lower(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))), F.m_last(F.z_v(z)), F.m_ps(F.z_v(z))} : F.Arm}, +h: M.Both(Ff.Not8(M.Coal{}, z), Ff.Not8(M.Sand{}, z))) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Idle8{}}, z)), 0n, 0n):
  (nc, +ns) = h
  U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, False{}, F.m_last(F.z_v(z)), know, e0, g, (%Equal.sym(F.Arm, m, F.Arm{M.lower(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))), F.m_last(F.z_v(z)), F.m_ps(F.z_v(z))}, me) : {F.m_time(_) == M.lower(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}
    {==}), (%Equal.sym(F.Arm, m, F.Arm{M.lower(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))), F.m_last(F.z_v(z)), F.m_ps(F.z_v(z))}, me) : {F.m_last(_) == F.m_last(F.z_v(z)) : M.Item}
    {==}), U.pass8(T.Le(1n+Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{}), Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, Inr{ns}))

def idle8b(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +h: M.Both({m == F.Arm{M.lower(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))), F.m_last(F.z_v(z)), F.m_ps(F.z_v(z))} : F.Arm}, M.Both(Ff.Not8(M.Coal{}, z), Ff.Not8(M.Sand{}, z)))) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Idle8{}}, z)), 0n, 0n):
  (+me, +h2) = h
  idle8c(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, me, h2)

def idle8(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +h: Ff.Does8(en, z, m, Ff.Idle8{})) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Idle8{}}, z)), 0n, 0n):
  (+g, +h1) = h
  idle8b(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, h1)

def coal_8(x: E8.Way8, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +turn: Ff.Turn(Ff.Not8(B.after_item(F.m_last(F.z_v(z))), z), Ff.Not8(B.after_item(B.after_item(F.m_last(F.z_v(z)))), z), F.m_last(F.z_v(z)), M.Coal{}), +mt: {F.m_time(m) == E8.clock(x, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Coal{} : M.Item}) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Coal{}, x}}, z)), 0n, 0n):
  match x:
    case E8.Stay{}:
      U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, False{}, M.Coal{}, know, e0, g, mt, ml, U.pass8(T.Le(1n+Tn.away(False{}, M.Coal{}, M.Sand{}), Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal8(F.m_last(F.z_v(z)), z, turn)))
    case E8.Go{E8.R{}, E8.R{}}:
      U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass8(T.Le(1n+Tn.away(False{}, M.Coal{}, M.Sand{}), Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal8(F.m_last(F.z_v(z)), z, turn)))
    case E8.Go{E8.R{}, E8.H{}}:
      U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass8(T.Le(1n+Tn.away(False{}, M.Coal{}, M.Sand{}), Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal8(F.m_last(F.z_v(z)), z, turn)))
    case E8.Go{E8.R{}, E8.E{}}:
      U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass8(T.Le(1n+Tn.away(False{}, M.Coal{}, M.Sand{}), Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal8(F.m_last(F.z_v(z)), z, turn)))
    case E8.Go{E8.H{}, E8.R{}}:
      U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass8(T.Le(1n+Tn.away(False{}, M.Coal{}, M.Sand{}), Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal8(F.m_last(F.z_v(z)), z, turn)))
    case E8.Go{E8.H{}, E8.H{}}:
      U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass8(T.Le(1n+Tn.away(False{}, M.Coal{}, M.Sand{}), Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal8(F.m_last(F.z_v(z)), z, turn)))
    case E8.Go{E8.H{}, E8.E{}}:
      U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass8(T.Le(1n+Tn.away(False{}, M.Coal{}, M.Sand{}), Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal8(F.m_last(F.z_v(z)), z, turn)))
    case E8.Go{E8.E{}, E8.R{}}:
      U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass8(T.Le(1n+Tn.away(False{}, M.Coal{}, M.Sand{}), Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal8(F.m_last(F.z_v(z)), z, turn)))
    case E8.Go{E8.E{}, E8.H{}}:
      U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass8(T.Le(1n+Tn.away(False{}, M.Coal{}, M.Sand{}), Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal8(F.m_last(F.z_v(z)), z, turn)))
    case E8.Go{E8.E{}, E8.E{}}:
      U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, True{}, M.Coal{}, know, e0, g, mt, ml, U.pass8(T.Le(1n+Tn.away(False{}, M.Coal{}, M.Sand{}), Tn.away(False{}, F.m_last(F.z_v(z)), M.Sand{})), Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know, coal8(F.m_last(F.z_v(z)), z, turn)))

def stay_8(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Stay{}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: E8.Why(En.Sand{}, E8.Stay{}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Stay{}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +r1) = r0
  U.other8(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, False{}, M.Sand{}, know, e0, g, mt, ml, Inr{(A.le_of_eq(F.p_sand(F.z_h(z)), F.p_sand(F.z_r(z)), Equal.sym(Nat, F.p_sand(F.z_r(z)), F.p_sand(F.z_h(z)), w0)), (A.le_of_eq(F.p_sand(F.z_r(z)), F.p_sand(F.z_h(z)), w0), (A.le_of_eq(F.p_sand(F.z_r(z)), F.p_sand(F.z_e(z)), w1), A.le_of_eq(F.p_sand(F.z_e(z)), F.p_sand(F.z_r(z)), Equal.sym(Nat, F.p_sand(F.z_r(z)), F.p_sand(F.z_e(z)), w1)))))})

def pass_rr(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.R{}, E8.R{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: E8.Why(En.Sand{}, E8.Go{E8.R{}, E8.R{}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.R{}, E8.R{}}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  Empty.absurd(G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.R{}, E8.R{}}}}, z)), 0n, 0n), U.never(F.p_sand(F.z_r(z)), w0))

def pass_hr_in(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.R{}, E8.H{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +w0: T.Le(Nat.add(1n, F.p_sand(F.z_r(z))), F.p_sand(F.z_h(z))), +w1: T.Le(Nat.add(1n, F.p_sand(F.z_r(z))), 10n), +lo: E8.Lowest(En.Sand{}, E8.R{}, z), +hi: E8.Highest(En.Sand{}, E8.H{}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.R{}, E8.H{}}}}, z)), 0n, 0n):
  (+l0, +lr) = lo
  (+l1, +l2) = lr
  (+k0, +kr) = hi
  (+k1, +k2) = kr
  U.sand8_hr(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, Nat.sub(F.p_sand(F.z_h(z)), 1n), know, e0, g, mt, ml, U.sub_a(F.p_sand(F.z_h(z)), U.one_of_more(F.p_sand(F.z_r(z)), F.p_sand(F.z_h(z)), w0)), U.sub_b(F.p_sand(F.z_h(z)), U.one_of_more(F.p_sand(F.z_r(z)), F.p_sand(F.z_h(z)), w0)), w1, w0, k2, l2)

def pass_hr(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.R{}, E8.H{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: E8.Why(En.Sand{}, E8.Go{E8.R{}, E8.H{}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.R{}, E8.H{}}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +r1) = r0
  (+lo, +hi) = r1
  pass_hr_in(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, w0, w1, lo, hi)

def pass_er_in(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.R{}, E8.E{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +w0: T.Le(Nat.add(1n, F.p_sand(F.z_r(z))), F.p_sand(F.z_e(z))), +w1: T.Le(Nat.add(1n, F.p_sand(F.z_r(z))), 10n), +lo: E8.Lowest(En.Sand{}, E8.R{}, z), +hi: E8.Highest(En.Sand{}, E8.E{}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.R{}, E8.E{}}}}, z)), 0n, 0n):
  (+l0, +lr) = lo
  (+l1, +l2) = lr
  (+k0, +kr) = hi
  (+k1, +k2) = kr
  U.sand8_er(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, Nat.sub(F.p_sand(F.z_e(z)), 1n), know, e0, g, mt, ml, U.sub_a(F.p_sand(F.z_e(z)), U.one_of_more(F.p_sand(F.z_r(z)), F.p_sand(F.z_e(z)), w0)), U.sub_b(F.p_sand(F.z_e(z)), U.one_of_more(F.p_sand(F.z_r(z)), F.p_sand(F.z_e(z)), w0)), w1, w0, k1, l1)

def pass_er(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.R{}, E8.E{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: E8.Why(En.Sand{}, E8.Go{E8.R{}, E8.E{}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.R{}, E8.E{}}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +r1) = r0
  (+lo, +hi) = r1
  pass_er_in(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, w0, w1, lo, hi)

def pass_rh_in(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.H{}, E8.R{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +w0: T.Le(Nat.add(1n, F.p_sand(F.z_h(z))), F.p_sand(F.z_r(z))), +w1: T.Le(Nat.add(1n, F.p_sand(F.z_h(z))), 10n), +lo: E8.Lowest(En.Sand{}, E8.H{}, z), +hi: E8.Highest(En.Sand{}, E8.R{}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.H{}, E8.R{}}}}, z)), 0n, 0n):
  (+l0, +lr) = lo
  (+l1, +l2) = lr
  (+k0, +kr) = hi
  (+k1, +k2) = kr
  U.sand8_rh(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, Nat.sub(F.p_sand(F.z_r(z)), 1n), know, e0, g, mt, ml, U.sub_a(F.p_sand(F.z_r(z)), U.one_of_more(F.p_sand(F.z_h(z)), F.p_sand(F.z_r(z)), w0)), U.sub_b(F.p_sand(F.z_r(z)), U.one_of_more(F.p_sand(F.z_h(z)), F.p_sand(F.z_r(z)), w0)), w1, w0, k2, l2)

def pass_rh(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.H{}, E8.R{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: E8.Why(En.Sand{}, E8.Go{E8.H{}, E8.R{}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.H{}, E8.R{}}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +r1) = r0
  (+lo, +hi) = r1
  pass_rh_in(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, w0, w1, lo, hi)

def pass_hh(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.H{}, E8.H{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: E8.Why(En.Sand{}, E8.Go{E8.H{}, E8.H{}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.H{}, E8.H{}}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  Empty.absurd(G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.H{}, E8.H{}}}}, z)), 0n, 0n), U.never(F.p_sand(F.z_h(z)), w0))

def pass_eh_in(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.H{}, E8.E{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +w0: T.Le(Nat.add(1n, F.p_sand(F.z_h(z))), F.p_sand(F.z_e(z))), +w1: T.Le(Nat.add(1n, F.p_sand(F.z_h(z))), 10n), +lo: E8.Lowest(En.Sand{}, E8.H{}, z), +hi: E8.Highest(En.Sand{}, E8.E{}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.H{}, E8.E{}}}}, z)), 0n, 0n):
  (+l0, +lr) = lo
  (+l1, +l2) = lr
  (+k0, +kr) = hi
  (+k1, +k2) = kr
  U.sand8_eh(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, Nat.sub(F.p_sand(F.z_e(z)), 1n), know, e0, g, mt, ml, U.sub_a(F.p_sand(F.z_e(z)), U.one_of_more(F.p_sand(F.z_h(z)), F.p_sand(F.z_e(z)), w0)), U.sub_b(F.p_sand(F.z_e(z)), U.one_of_more(F.p_sand(F.z_h(z)), F.p_sand(F.z_e(z)), w0)), w1, w0, k0, l0)

def pass_eh(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.H{}, E8.E{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: E8.Why(En.Sand{}, E8.Go{E8.H{}, E8.E{}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.H{}, E8.E{}}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +r1) = r0
  (+lo, +hi) = r1
  pass_eh_in(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, w0, w1, lo, hi)

def pass_re_in(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.E{}, E8.R{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +w0: T.Le(Nat.add(1n, F.p_sand(F.z_e(z))), F.p_sand(F.z_r(z))), +w1: T.Le(Nat.add(1n, F.p_sand(F.z_e(z))), 10n), +lo: E8.Lowest(En.Sand{}, E8.E{}, z), +hi: E8.Highest(En.Sand{}, E8.R{}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.E{}, E8.R{}}}}, z)), 0n, 0n):
  (+l0, +lr) = lo
  (+l1, +l2) = lr
  (+k0, +kr) = hi
  (+k1, +k2) = kr
  U.sand8_re(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, Nat.sub(F.p_sand(F.z_r(z)), 1n), know, e0, g, mt, ml, U.sub_a(F.p_sand(F.z_r(z)), U.one_of_more(F.p_sand(F.z_e(z)), F.p_sand(F.z_r(z)), w0)), U.sub_b(F.p_sand(F.z_r(z)), U.one_of_more(F.p_sand(F.z_e(z)), F.p_sand(F.z_r(z)), w0)), w1, w0, k1, l1)

def pass_re(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.E{}, E8.R{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: E8.Why(En.Sand{}, E8.Go{E8.E{}, E8.R{}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.E{}, E8.R{}}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +r1) = r0
  (+lo, +hi) = r1
  pass_re_in(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, w0, w1, lo, hi)

def pass_he_in(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.E{}, E8.H{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +w0: T.Le(Nat.add(1n, F.p_sand(F.z_e(z))), F.p_sand(F.z_h(z))), +w1: T.Le(Nat.add(1n, F.p_sand(F.z_e(z))), 10n), +lo: E8.Lowest(En.Sand{}, E8.E{}, z), +hi: E8.Highest(En.Sand{}, E8.H{}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.E{}, E8.H{}}}}, z)), 0n, 0n):
  (+l0, +lr) = lo
  (+l1, +l2) = lr
  (+k0, +kr) = hi
  (+k1, +k2) = kr
  U.sand8_he(Ff.e_t(en), Ff.e_b(en), n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), m, Nat.sub(F.p_sand(F.z_h(z)), 1n), know, e0, g, mt, ml, U.sub_a(F.p_sand(F.z_h(z)), U.one_of_more(F.p_sand(F.z_e(z)), F.p_sand(F.z_h(z)), w0)), U.sub_b(F.p_sand(F.z_h(z)), U.one_of_more(F.p_sand(F.z_e(z)), F.p_sand(F.z_h(z)), w0)), w1, w0, k0, l0)

def pass_he(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.E{}, E8.H{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: E8.Why(En.Sand{}, E8.Go{E8.E{}, E8.H{}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.E{}, E8.H{}}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  (+w1, +r1) = r0
  (+lo, +hi) = r1
  pass_he_in(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, w0, w1, lo, hi)

def pass_ee(+en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(E8.Go{E8.E{}, E8.E{}}, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: E8.Why(En.Sand{}, E8.Go{E8.E{}, E8.E{}}, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.E{}, E8.E{}}}}, z)), 0n, 0n):
  (+w0, +r0) = h
  Empty.absurd(G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, E8.Go{E8.E{}, E8.E{}}}}, z)), 0n, 0n), U.never(F.p_sand(F.z_e(z)), w0))

def sand_8(x: E8.Way8, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +mt: {F.m_time(m) == E8.clock(x, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +h: E8.Why(En.Sand{}, x, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{En.Sand{}, x}}, z)), 0n, 0n):
  match x:
    case E8.Stay{}:
      stay_8(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case E8.Go{E8.R{}, E8.R{}}:
      pass_rr(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case E8.Go{E8.R{}, E8.H{}}:
      pass_hr(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case E8.Go{E8.R{}, E8.E{}}:
      pass_er(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case E8.Go{E8.H{}, E8.R{}}:
      pass_rh(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case E8.Go{E8.H{}, E8.H{}}:
      pass_hh(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case E8.Go{E8.H{}, E8.E{}}:
      pass_eh(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case E8.Go{E8.E{}, E8.R{}}:
      pass_re(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case E8.Go{E8.E{}, E8.H{}}:
      pass_he(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)
    case E8.Go{E8.E{}, E8.E{}}:
      pass_ee(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)

def ore_8(o: En.Ore, x: E8.Way8, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +g: M.No(U32.is_lt(Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en)))), +turn: Ff.Turn(Ff.Not8(B.after_item(F.m_last(F.z_v(z))), z), Ff.Not8(B.after_item(B.after_item(F.m_last(F.z_v(z)))), z), F.m_last(F.z_v(z)), En.item(o)), +mt: {F.m_time(m) == E8.clock(x, Ff.now(en, F.z_v(z)), P.full(Ff.e_t(en))) : U32}, +ml: {F.m_last(m) == En.item(o) : M.Item}, +h: E8.Why(o, x, z)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{o, x}}, z)), 0n, 0n):
  match o:
    case En.Coal{}:
      coal_8(x, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, turn, mt, ml)
    case En.Sand{}:
      sand_8(x, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, mt, ml, h)

def ore_at8(+o: En.Ore, +x: E8.Way8, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +h: Ff.Does8(en, z, m, Ff.Ore8{o, x})) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, Ff.Ore8{o, x}}, z)), 0n, 0n):
  (+g, h1) = h
  (+turn, h2) = h1
  (+why, h3) = h2
  (+mt, +ml) = h3
  ore_8(o, x, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, g, turn, mt, ml, why)

# Unloader 8 is visited.
def visit8(u: Ff.Lift8, +en: Ff.Env, +z: F.Z, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +m: F.Arm, +know: G.Know(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z)), +e0: {L.count(F.z_done(z), 8n) == 0n : Nat}, +h: Ff.Does8(en, z, m, u)) -> G.Step(Ff.e_t(en), Ff.e_b(en), G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, Ff.Eight{m, u}, z)), 0n, 0n):
  match u:
    case Ff.Wait8{}:
      wait8(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, h)
    case Ff.Idle8{}:
      idle8(en, z, n, c, x6, x8, u6, u8, w, m, know, e0, h)
    case Ff.Ore8{+a, +x}:
      ore_at8(a, x, en, z, n, c, x6, x8, u6, u8, w, m, know, e0, h)

