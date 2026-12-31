import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FiveBoard.bend as P
import ./FiveCook.bend as Ck
import ./FiveCooks.bend as Co
import ./FiveEight.bend as E8
import ./FiveEightGo.bend as G8
import ./FiveFacts.bend as Ff
import ./FiveHold.bend as Ho
import ./FiveHoldMore.bend as Hm
import ./FiveHoist.bend as Hi
import ./FiveLanes.bend as Fl
import ./FiveLift.bend as Li
import ./FiveMoves.bend as Fm
import ./FiveOpen.bend as Op
import ./FiveOrder.bend as Od
import ./FiveOven.bend as Ov
import ./FiveRolls.bend as Ro
import ./FiveSilica.bend as Sa
import ./FiveSilicaMore.bend as Sm
import ./FiveSilicon.bend as Sil
import ./FiveSix.bend as S
import ./FiveSixGo.bend as G
import ./FiveSixOre.bend as So
import ./FiveSixSi.bend as Si
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# A visit of the unloader 6 or 8 keeps what FiveFacts.bend says of the tick.
# Written by explore/three/gen/lifts5.py.

def arms_of(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Rest(Ff.e_d(e), Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo)) -> Ff.Arms(u, v):
  (a, (b, c)) = h
  b

# ---- What the unloader 6 can and can't move ----

def can6_of(c: M.Item, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +h: M.Yes(Li.cans(S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n, c))) -> Ff.Can6(c, z):
  match c:
    case M.Silicon{}:
      Unit{}
    case M.Coal{}:
      %So.can_is(En.Coal{}, g, t, l, b, z, ua, ur, uh) : {_ == True{} : Bool}
      h
    case M.Sand{}:
      %So.can_is(En.Sand{}, g, t, l, b, z, ua, ur, uh) : {_ == True{} : Bool}
      h

def not6_of(c: M.Item, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +h: M.No(Li.cans(S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n, c))) -> Ff.Not6(c, z):
  match c:
    case M.Silicon{}:
      Unit{}
    case M.Coal{}:
      %So.can_is(En.Coal{}, g, t, l, b, z, ua, ur, uh) : {_ == False{} : Bool}
      h
    case M.Sand{}:
      %So.can_is(En.Sand{}, g, t, l, b, z, ua, ur, uh) : {_ == False{} : Bool}
      h

def idle8(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +ok: E8.Ok(ps), +c: M.No(Li.cans(ps, P.parts(t, l), F.work_at(b, z, rest), 8n, En.item(o)))) -> Ff.Idle8s(o, z):
  (G8.eight_idle(o, t, l, b, k, z, rest, ps, G8.R{}, G8.H{}, {==}, ok, c), (G8.eight_idle(o, t, l, b, k, z, rest, ps, G8.R{}, G8.E{}, {==}, ok, c), (G8.eight_idle(o, t, l, b, k, z, rest, ps, G8.H{}, G8.R{}, {==}, ok, c), (G8.eight_idle(o, t, l, b, k, z, rest, ps, G8.H{}, G8.E{}, {==}, ok, c), (G8.eight_idle(o, t, l, b, k, z, rest, ps, G8.E{}, G8.R{}, {==}, ok, c), G8.eight_idle(o, t, l, b, k, z, rest, ps, G8.E{}, G8.H{}, {==}, ok, c))))))

def not8_of(c: M.Item, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +ok: E8.Ok(ps), +h: M.No(Li.cans(ps, P.parts(t, l), F.work_at(b, z, rest), 8n, c))) -> Ff.Not8(c, z):
  match c:
    case M.Silicon{}:
      Unit{}
    case M.Coal{}:
      idle8(En.Coal{}, t, l, b, k, z, rest, ps, ok, h)
    case M.Sand{}:
      idle8(En.Sand{}, t, l, b, k, z, rest, ps, ok, h)

def nothing6(last: M.Item, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, h: Li.Nothing(last, S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n)) -> M.Both(Ff.Not6(M.Coal{}, z), Ff.Not6(M.Sand{}, z)):
  match last:
    case M.Coal{}:
      (a, (b1, c)) = h
      (not6_of(M.Coal{}, g, t, l, b, z, rest, ua, ur, uh, c), not6_of(M.Sand{}, g, t, l, b, z, rest, ua, ur, uh, b1))
    case M.Sand{}:
      (a, (b1, c)) = h
      (not6_of(M.Coal{}, g, t, l, b, z, rest, ua, ur, uh, a), not6_of(M.Sand{}, g, t, l, b, z, rest, ua, ur, uh, c))
    case M.Silicon{}:
      (a, (b1, c)) = h
      (not6_of(M.Coal{}, g, t, l, b, z, rest, ua, ur, uh, b1), not6_of(M.Sand{}, g, t, l, b, z, rest, ua, ur, uh, a))

def nothing8(last: M.Item, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +ok: E8.Ok(ps), h: Li.Nothing(last, ps, P.parts(t, l), F.work_at(b, z, rest), 8n)) -> M.Both(Ff.Not8(M.Coal{}, z), Ff.Not8(M.Sand{}, z)):
  match last:
    case M.Coal{}:
      (a, (b1, c)) = h
      (not8_of(M.Coal{}, t, l, b, k, z, rest, ps, ok, c), not8_of(M.Sand{}, t, l, b, k, z, rest, ps, ok, b1))
    case M.Sand{}:
      (a, (b1, c)) = h
      (not8_of(M.Coal{}, t, l, b, k, z, rest, ps, ok, a), not8_of(M.Sand{}, t, l, b, k, z, rest, ps, ok, c))
    case M.Silicon{}:
      (a, (b1, c)) = h
      (not8_of(M.Coal{}, t, l, b, k, z, rest, ps, ok, b1), not8_of(M.Sand{}, t, l, b, k, z, rest, ps, ok, a))

def turned6_or(+last: M.Item, +c: M.Item, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, h: St.OneOf({c == B.after_item(last) : M.Item}, M.Both(M.No(Li.cans(S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n, B.after_item(last))), St.OneOf({c == B.after_item(B.after_item(last)) : M.Item}, M.Both(M.No(Li.cans(S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n, B.after_item(B.after_item(last)))), {c == last : M.Item}))))) -> Ff.Turn(Ff.Not6(B.after_item(last), z), Ff.Not6(B.after_item(B.after_item(last)), z), last, c):
  match h:
    case Inl{e}:
      Inl{e}
    case Inr{(n, Inl{e})}:
      Inr{(not6_of(B.after_item(last), g, t, l, b, z, rest, ua, ur, uh, n), Inl{e})}
    case Inr{(n, Inr{(n2, e)})}:
      Inr{(not6_of(B.after_item(last), g, t, l, b, z, rest, ua, ur, uh, n), Inr{(not6_of(B.after_item(B.after_item(last)), g, t, l, b, z, rest, ua, ur, uh, n2), e)})}

def turned8_or(+last: M.Item, +c: M.Item, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +ok: E8.Ok(ps), h: St.OneOf({c == B.after_item(last) : M.Item}, M.Both(M.No(Li.cans(ps, P.parts(t, l), F.work_at(b, z, rest), 8n, B.after_item(last))), St.OneOf({c == B.after_item(B.after_item(last)) : M.Item}, M.Both(M.No(Li.cans(ps, P.parts(t, l), F.work_at(b, z, rest), 8n, B.after_item(B.after_item(last)))), {c == last : M.Item}))))) -> Ff.Turn(Ff.Not8(B.after_item(last), z), Ff.Not8(B.after_item(B.after_item(last)), z), last, c):
  match h:
    case Inl{e}:
      Inl{e}
    case Inr{(n, Inl{e})}:
      Inr{(not8_of(B.after_item(last), t, l, b, k, z, rest, ps, ok, n), Inl{e})}
    case Inr{(n, Inr{(n2, e)})}:
      Inr{(not8_of(B.after_item(last), t, l, b, k, z, rest, ps, ok, n), Inr{(not8_of(B.after_item(B.after_item(last)), t, l, b, k, z, rest, ps, ok, n2), e)})}

def turned6(+last: M.Item, +c: M.Item, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, h: Li.Turn(last, c, S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n)) -> Ff.Turn6(z, last, c):
  (a, r) = h
  (can6_of(c, g, t, l, b, z, rest, ua, ur, uh, a), turned6_or(last, c, g, t, l, b, z, rest, ua, ur, uh, r))

def turned8(+last: M.Item, +c: M.Item, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +ok: E8.Ok(ps), h: Li.Turn(last, c, ps, P.parts(t, l), F.work_at(b, z, rest), 8n)) -> Ff.Turn8(z, last, c):
  (a, r) = h
  turned8_or(last, c, t, l, b, k, z, rest, ps, ok, r)

# ---- The state after a visit ----

def with_six(+m: F.Arm, c: Ff.Core) -> Ff.Core:
  match c:
    case Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}:
      Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, m, v, ys}

def with_eight(+m: F.Arm, c: Ff.Core) -> Ff.Core:
  match c:
    case Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}:
      Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, m, ys}

# y: the state after coal or sand was moved.
def core_six(+z: F.Z, +y: F.Z, +m: F.Arm, +dn: +List<Nat>, +e: {Ff.core(y) == Ff.core(z) : Ff.Core}) -> {Ff.core(F.set_done(dn, F.set_hoist(F.Six{}, m, y))) == Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), m, F.z_v(z), F.k_seen(F.z_y(z))} : Ff.Core}:
  Equal.cong(Ff.Core, Ff.Core, c => with_six(m, c), Ff.core(y), Ff.core(z), e)

def core_eight(+z: F.Z, +y: F.Z, +m: F.Arm, +dn: +List<Nat>, +e: {Ff.core(y) == Ff.core(z) : Ff.Core}) -> {Ff.core(F.set_done(dn, F.set_hoist(F.Eight{}, m, y))) == Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), m, F.k_seen(F.z_y(z))} : Ff.Core}:
  Equal.cong(Ff.Core, Ff.Core, c => with_eight(m, c), Ff.core(y), Ff.core(z), e)

def done_moved(+o: En.Ore, x: G.Way6, +z: F.Z) -> {F.z_done(G.moved(o, x, z)) == F.z_done(z) : +List<Nat>}:
  match x:
    case G.Keep{}:
      {==}
    case G.AR{}:
      {==}
    case G.AH{}:
      {==}
    case G.RH{}:
      {==}
    case G.HR{}:
      {==}

def done_shift(+o: En.Ore, to: F.Who, from: F.Who, +z: F.Z) -> {F.z_done(G.shift(o, to, from, z)) == F.z_done(z) : +List<Nat>}:
  match to from:
    case F.A{} F.A{}:
      {==}
    case F.A{} F.R{}:
      {==}
    case F.A{} F.H{}:
      {==}
    case F.A{} F.L{}:
      {==}
    case F.A{} F.E{}:
      {==}
    case F.R{} F.A{}:
      {==}
    case F.R{} F.R{}:
      {==}
    case F.R{} F.H{}:
      {==}
    case F.R{} F.L{}:
      {==}
    case F.R{} F.E{}:
      {==}
    case F.H{} F.A{}:
      {==}
    case F.H{} F.R{}:
      {==}
    case F.H{} F.H{}:
      {==}
    case F.H{} F.L{}:
      {==}
    case F.H{} F.E{}:
      {==}
    case F.L{} F.A{}:
      {==}
    case F.L{} F.R{}:
      {==}
    case F.L{} F.H{}:
      {==}
    case F.L{} F.L{}:
      {==}
    case F.L{} F.E{}:
      {==}
    case F.E{} F.A{}:
      {==}
    case F.E{} F.R{}:
      {==}
    case F.E{} F.H{}:
      {==}
    case F.E{} F.L{}:
      {==}
    case F.E{} F.E{}:
      {==}

def done_moved8(+o: En.Ore, x: G8.Way8, +z: F.Z) -> {F.z_done(G8.moved8(o, x, z)) == F.z_done(z) : +List<Nat>}:
  match x:
    case G8.Stay{}:
      {==}
    case G8.Go{+p, +q}:
      done_shift(o, G8.who(p), G8.who(q), z)

# The end of a visit that moves no silicon: m, u: the unloader and what it did.
def six_ends(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest}), +runs: Ff.Runs(e, ms, z0, z), +m: F.Arm, +u: Ff.Lift6, +co: {Ff.core(Ff.six_on(u, z)) == Ff.core(z) : Ff.Core}, +dn: {F.z_done(Ff.six_on(u, z)) == F.z_done(z) : +List<Nat>}, +ar: Ff.Arms(m, F.z_v(z)),
  +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})) == F.work_at(Ff.e_b(e), F.set_done(Con{2n, F.z_done(Ff.six_on(u, z))}, F.set_hoist(F.Six{}, m, Ff.six_on(u, z))), rest) : B.Work}, +dz: Ff.Does6(e, z, m, u)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))):
  Co.add(e, n, z0, z, ms, rest, Ff.Six{m, u}, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})), (%dn : {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})) == F.work_at(Ff.e_b(e), F.set_done(Con{2n, _}, F.set_hoist(F.Six{}, m, Ff.six_on(u, z))), rest) : B.Work}
      eq),
    (%Equal.sym(Ff.Core, Ff.core(Ff.after(e, Ff.Six{m, u}, z)), Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), m, F.z_v(z), F.k_seen(F.z_y(z))}, core_six(z, Ff.six_on(u, z), m, Con{2n, F.z_done(z)}, co)) : Ff.Facts(e, _, Con{2n, F.z_done(z)}, rest)
      Ho.hold_six(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, m, ar, facts)),
    (%Equal.sym(Ff.Core, Ff.core(Ff.after(e, Ff.Six{m, u}, z)), Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), m, F.z_v(z), F.k_seen(F.z_y(z))}, core_six(z, Ff.six_on(u, z), m, Con{2n, F.z_done(z)}, co)) : Ff.Fuel(n, _, rest)
      Hm.fuel_plain(n, Ff.core(z), 2n, rest, fuel)), dz, Co.new_of(e, Ff.core(z), 2n, rest, F.z_done(z), {==}, facts), (facts, runs))

# The end of a visit that moves no silicon: m, u: the unloader and what it did.
def eight_ends(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{8n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{8n, rest}), +runs: Ff.Runs(e, ms, z0, z), +m: F.Arm, +u: Ff.Lift8, +co: {Ff.core(Ff.eight_on(u, z)) == Ff.core(z) : Ff.Core}, +dn: {F.z_done(Ff.eight_on(u, z)) == F.z_done(z) : +List<Nat>}, +ar: Ff.Arms(F.z_u(z), m),
  +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest})) == F.work_at(Ff.e_b(e), F.set_done(Con{8n, F.z_done(Ff.eight_on(u, z))}, F.set_hoist(F.Eight{}, m, Ff.eight_on(u, z))), rest) : B.Work}, +dz: Ff.Does8(e, z, m, u)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest}))):
  Co.add(e, n, z0, z, ms, rest, Ff.Eight{m, u}, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest})), (%dn : {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest})) == F.work_at(Ff.e_b(e), F.set_done(Con{8n, _}, F.set_hoist(F.Eight{}, m, Ff.eight_on(u, z))), rest) : B.Work}
      eq),
    (%Equal.sym(Ff.Core, Ff.core(Ff.after(e, Ff.Eight{m, u}, z)), Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), m, F.k_seen(F.z_y(z))}, core_eight(z, Ff.eight_on(u, z), m, Con{8n, F.z_done(z)}, co)) : Ff.Facts(e, _, Con{8n, F.z_done(z)}, rest)
      Ho.hold_eight(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, m, ar, facts)),
    (%Equal.sym(Ff.Core, Ff.core(Ff.after(e, Ff.Eight{m, u}, z)), Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), m, F.k_seen(F.z_y(z))}, core_eight(z, Ff.eight_on(u, z), m, Con{8n, F.z_done(z)}, co)) : Ff.Fuel(n, _, rest)
      Hm.fuel_plain(n, Ff.core(z), 8n, rest, fuel)), dz, Co.new_of(e, Ff.core(z), 8n, rest, F.z_done(z), {==}, facts), (facts, runs))

# ---- The unloader 6 ----

def six_wait(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest}), +runs: Ff.Runs(e, ms, z0, z), +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +eg: {F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}, +ok: E8.Ok(F.m_ps(F.z_v(z))), +lt: M.Yes(U32.is_lt((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e)))), +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})) == Hi.put_six(Ff.e_b(e), (F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh), z, rest) : B.Work}) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))):
  six_ends(e, n, z0, z, rest, ms, gear, facts, fuel, runs, F.Arm{(F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh)}, Ff.Wait6{}, {==}, {==}, ((g, (ua, (ur, (uh, {==})))), ok), eq, (lt, (%Equal.sym(+List<B.Partner>, F.m_ps(F.z_u(z)), S.trio(g, ua, ur, uh), eg) : {F.Arm{(F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh)} == F.Arm{(F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), F.m_last(F.z_u(z)), _} : F.Arm}
    {==})))

def six_idle(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest}), +runs: Ff.Runs(e, ms, z0, z), +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +eg: {F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}, +ok: E8.Ok(F.m_ps(F.z_v(z))), +lt: M.No(U32.is_lt((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e)))), +no: M.Both(Ff.Not6(M.Coal{}, z), Ff.Not6(M.Sand{}, z)), +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})) == Hi.put_six(Ff.e_b(e), M.lower((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e))), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh), z, rest) : B.Work}) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))):
  six_ends(e, n, z0, z, rest, ms, gear, facts, fuel, runs, F.Arm{M.lower((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e))), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh)}, Ff.Idle6{}, {==}, {==}, ((g, (ua, (ur, (uh, {==})))), ok), eq, (lt, ((%Equal.sym(+List<B.Partner>, F.m_ps(F.z_u(z)), S.trio(g, ua, ur, uh), eg) : {F.Arm{M.lower((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e))), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh)} == F.Arm{M.lower((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e))), F.m_last(F.z_u(z)), _} : F.Arm}
    {==}), no)))

def six_ore(+o: En.Ore, +e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest}), +runs: Ff.Runs(e, ms, z0, z), +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +eg: {F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}, +ok: E8.Ok(F.m_ps(F.z_v(z))), +lt: M.No(U32.is_lt((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e)))), +tu: Ff.Turn6(z, F.m_last(F.z_u(z)), En.item(o)), h: Hi.Ore_six(o, g, ua, ur, uh, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))):
  (+x, h1) = h
  (+q, h2) = h1
  (+qa, h3) = h2
  (+qr, h4) = h3
  (+qh, h5) = h4
  (+eq, h6) = h5
  (why, mem) = h6
  six_ends(e, n, z0, z, rest, ms, gear, facts, fuel, runs, F.Arm{G.clock(x, (F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e))), En.item(o), S.trio(q, qa, qr, qh)}, Ff.Ore6{o, x}, Ff.core_moved(o, x, z), done_moved(o, x, z), ((q, (qa, (qr, (qh, {==})))), ok), eq,
    (lt, (tu, (g, (ua, (ur, (uh, (q, (qa, (qr, (qh, (eg, ({==}, (why, mem))))))))))))))

def pred_of(+a: Nat, h: {Nat.is_eq(a, 0n) == False{} : Bool}) -> {a == 1n+A.pred(a) : Nat}:
  match a:
    case 0n:
      Empty.absurd({0n == 1n : Nat}, A.true_false(h))
    case 1n+b:
      {==}

def sub_none(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+b:
      {==}

def less_of(a: Nat) -> {Nat.sub(a, 1n) == A.pred(a) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++b:
      sub_none(b)

def one_more(+q: Fl.Gear, +s: F.Strip, +next: M.Load, h: Fl.Next(q, Fm.X{}, 0n, s, s, False{}, 15n, Nil{}, next)) -> Fl.More(q, Fm.X{}, 1n, s, Fm.fuller(Fm.X{}, s, next), Fm.wakes(s)):
  (+again, y) = h
  (a, +fi) = y
  (%M.snd({F.s_nap(Fm.fuller(Fm.X{}, s, next)) == 0n : Nat}, {again == Fm.wakes(s) : Bool}, Fl.more_awake(q, Fm.X{}, 1n, s, Fm.fuller(Fm.X{}, s, next), again, fi)) : Fl.More(q, Fm.X{}, 1n, s, Fm.fuller(Fm.X{}, s, next), _)
    fi)

def some_le(a: Nat, h: {Nat.is_eq(a, 0n) == False{} : Bool}) -> T.Le(1n, a):
  match a:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), A.true_false(h))
    case 1n++b:
      A.zero_le(b)

def more_many(+q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: Fl.More(q, Fm.X{}, 1n, s0, s, woke)) -> {Dr.many(F.s_due(s)) == 1n+Dr.many(F.s_due(s0)) : Nat}:
  (a, r) = h
  (b, r2) = r
  b

def six_si(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest}), +runs: Ff.Runs(e, ms, z0, z), +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +ok: E8.Ok(F.m_ps(F.z_v(z))), +lt: M.No(U32.is_lt((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e)))), +tu: Ff.Turn6(z, F.m_last(F.z_u(z)), M.Silicon{}), +q: S.Order, +qa: Nat, +qr: Nat, +qh: Nat, +next: M.Load, +gg: Fm.Trio, +some: {Nat.is_eq(F.p_made(F.z_h(z)), 0n) == False{} : Bool},
  +mo: Fl.More(Ff.e_q(e), Fm.X{}, 1n, F.z_j(z), Fm.fuller(Fm.X{}, F.z_j(z), next), Fm.wakes(F.z_j(z))), +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})) == Hi.put_six(Ff.e_b(e), ((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32) - P.full(Ff.e_t(e)) : U32), M.Silicon{}, S.trio(q, qa, qr, qh), Si.taken(Si.H{}, Si.laid(z, next, gg)), M.wake(Fm.wakes(F.z_j(z)), 15n, rest)) : B.Work}) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))):
  Co.add(e, n, z0, z, ms, rest, Ff.Six{F.Arm{((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32) - P.full(Ff.e_t(e)) : U32), M.Silicon{}, S.trio(q, qa, qr, qh)}, Ff.Sil6{next, gg}}, M.wake(Fm.wakes(F.z_j(z)), 15n, rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})), eq,
    (%Equal.sym(Nat, Nat.sub(F.p_made(F.z_h(z)), 1n), A.pred(F.p_made(F.z_h(z))), less_of(F.p_made(F.z_h(z)))) : Ff.Facts(e, Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), _, F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), Fm.fuller(Fm.X{}, F.z_j(z), next), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.Arm{((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32) - P.full(Ff.e_t(e)) : U32), M.Silicon{}, S.trio(q, qa, qr, qh)}, F.z_v(z), F.k_seen(F.z_y(z))}, Con{2n, F.z_done(z)}, M.wake(Fm.wakes(F.z_j(z)), 15n, rest))
      Hm.hold_six_si(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, Co.fit_of(e, gear), A.pred(F.p_made(F.z_h(z))), F.Arm{((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32) - P.full(Ff.e_t(e)) : U32), M.Silicon{}, S.trio(q, qa, qr, qh)}, ((q, (qa, (qr, (qh, {==})))), ok), Fm.fuller(Fm.X{}, F.z_j(z), next), Fm.wakes(F.z_j(z)), mo, (%pred_of(F.p_made(F.z_h(z)), some) : Ff.Facts(e, Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), _, F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z))}, F.z_done(z), Con{2n, rest})
        facts))),
    Hm.fuel_put_sj(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 2n, rest, Fm.fuller(Fm.X{}, F.z_j(z), next), Fm.wakes(F.z_j(z)), fuel, Inr{({==}, {==})}), (lt, (tu, ({==}, ({==}, (some_le(F.p_made(F.z_h(z)), some), more_many(Ff.e_q(e), F.z_j(z), Fm.fuller(Fm.X{}, F.z_j(z), next), Fm.wakes(F.z_j(z)), mo)))))), Co.new_of(e, Ff.core(z), 2n, rest, F.z_done(z), {==}, facts), (facts, runs))

def six_from(f: Si.From, +e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest}), +runs: Ff.Runs(e, ms, z0, z), +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +ok: E8.Ok(F.m_ps(F.z_v(z))), +lt: M.No(U32.is_lt((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e)))), +tu: Ff.Turn6(z, F.m_last(F.z_u(z)), M.Silicon{}), +q: S.Order, +qa: Nat, +qr: Nat, +qh: Nat, +next: M.Load, +gg: Fm.Trio, +some: {Nat.is_eq(Si.made(f, z), 0n) == False{} : Bool},
  +pu: Fm.Pushed(Fm.X{}, F.z_j(z), next), +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})) == Hi.put_six(Ff.e_b(e), ((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32) - P.full(Ff.e_t(e)) : U32), M.Silicon{}, S.trio(q, qa, qr, qh), Si.taken(f, Si.laid(z, next, gg)), M.wake(Fm.wakes(F.z_j(z)), 15n, rest)) : B.Work}) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))):
  match f:
    case Si.R{}:
      Empty.absurd(Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))), A.true_false((%Co.empty_r(F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), Co.few(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{2n, rest}, facts)) : {Nat.is_eq(_, 0n) == False{} : Bool}
        some)))
    case Si.H{}:
      six_si(e, n, z0, z, rest, ms, gear, facts, fuel, runs, g, ua, ur, uh, ok, lt, tu, q, qa, qr, qh, next, gg, some, one_more(Ff.e_q(e), F.z_j(z), next, Fl.put_first(Ff.e_q(e), Fm.X{}, F.z_j(z), 15n, Nil{}, next, Fl.got(Ff.e_q(e), Fm.X{}, Co.fit_of(e, gear), F.z_j(z), next, Ro.lane_j(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{2n, rest}, Co.silica(e, Ff.core(z), F.z_done(z), Con{2n, rest}, facts)), pu), pu)), eq)

def six_silicon(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest}), +runs: Ff.Runs(e, ms, z0, z), +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +ok: E8.Ok(F.m_ps(F.z_v(z))), +lt: M.No(U32.is_lt((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e)))), +tu: Ff.Turn6(z, F.m_last(F.z_u(z)), M.Silicon{}), h: Hi.Silicon_six(g, ua, ur, uh, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))):
  (+f, h1) = h
  (+q, h2) = h1
  (+qa, h3) = h2
  (+qr, h4) = h3
  (+qh, h5) = h4
  (+next, h6) = h5
  (+gg, h7) = h6
  (+some, h8) = h7
  (+pu, eq) = h8
  six_from(f, e, n, z0, z, rest, ms, gear, facts, fuel, runs, g, ua, ur, uh, ok, lt, tu, q, qa, qr, qh, next, gg, some, pu, eq)

def six_acts(c: M.Item, +e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest}), +runs: Ff.Runs(e, ms, z0, z), +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +eg: {F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}, +ok: E8.Ok(F.m_ps(F.z_v(z))), +lt: M.No(U32.is_lt((F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e)))), +tu: Ff.Turn6(z, F.m_last(F.z_u(z)), c), h: Hi.Acts_six(c, g, ua, ur, uh, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))):
  match c:
    case M.Coal{}:
      six_ore(En.Coal{}, e, n, z0, z, rest, ms, gear, facts, fuel, runs, g, ua, ur, uh, eg, ok, lt, tu, h)
    case M.Sand{}:
      six_ore(En.Sand{}, e, n, z0, z, rest, ms, gear, facts, fuel, runs, g, ua, ur, uh, eg, ok, lt, tu, h)
    case M.Silicon{}:
      six_silicon(e, n, z0, z, rest, ms, gear, facts, fuel, runs, g, ua, ur, uh, ok, lt, tu, h)

def six_or(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest}), +runs: Ff.Runs(e, ms, z0, z), +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +eg: {F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}, +ok: E8.Ok(F.m_ps(F.z_v(z))), h: Hi.Goes_six(g, ua, ur, uh, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))):
  match h:
    case Inl{(a, eq)}:
      six_wait(e, n, z0, z, rest, ms, gear, facts, fuel, runs, g, ua, ur, uh, eg, ok, a, eq)
    case Inr{(a, Inl{(no, eq)})}:
      six_idle(e, n, z0, z, rest, ms, gear, facts, fuel, runs, g, ua, ur, uh, eg, ok, a, nothing6(F.m_last(F.z_u(z)), g, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), z, rest, ua, ur, uh, no), eq)
    case Inr{(a, Inr{(+c, (tu, y))})}:
      six_acts(c, e, n, z0, z, rest, ms, gear, facts, fuel, runs, g, ua, ur, uh, eg, ok, a, turned6(F.m_last(F.z_u(z)), c, g, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), z, rest, ua, ur, uh, tu), y)

def six_with(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest}), +runs: Ff.Runs(e, ms, z0, z), +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +eg: {F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}, +ok: E8.Ok(F.m_ps(F.z_v(z)))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))):
  six_or(e, n, z0, z, rest, ms, gear, facts, fuel, runs, g, ua, ur, uh, eg, ok, Hi.six_goes(g, ua, ur, uh, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, eg))

def six_arms(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: Ff.Arms(F.z_u(z), F.z_v(z))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest}))):
  (h0, ok) = h
  (+g, h1) = h0
  (+ua, h2) = h1
  (+ur, h3) = h2
  (+uh, eg) = h3
  six_with(e, n, z0, z, rest, ms, gear, facts, fuel, runs, g, ua, ur, uh, eg, ok)

law turn_six:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{2n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{2n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{2n, rest})))

def turn_six(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  six_arms(e, n, z0, z, rest, ms, gear, facts, fuel, runs, arms_of(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{2n, rest}, Ro.rest_of(e, Ff.core(z), F.z_done(z), Con{2n, rest}, facts)))

# ---- The unloader 8 ----

def eight_ore(+o: En.Ore, +e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{8n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{8n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a6: Sigma<&2, &2, S.Order, +g => Sigma<&2, &2, Nat, +ua => Sigma<&2, &2, Nat, +ur => Sigma<&2, &2, Nat, +uh => {F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}>>>>, +ok: E8.Ok(F.m_ps(F.z_v(z))), +lt: M.No(U32.is_lt((F.m_time(F.z_v(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e)))), +tu: Ff.Turn8(z, F.m_last(F.z_v(z)), En.item(o)), h: Hi.Ore_eight(o, F.m_ps(F.z_v(z)), ok, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest}))):
  (+x, h1) = h
  (+qs, h2) = h1
  (+ok1, h3) = h2
  (+eq, why) = h3
  eight_ends(e, n, z0, z, rest, ms, gear, facts, fuel, runs, F.Arm{G8.clock(x, (F.m_time(F.z_v(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e))), En.item(o), qs}, Ff.Ore8{o, x}, Ff.core_moved8(o, x, z), done_moved8(o, x, z), (a6, ok1), eq, (lt, (tu, (why, ({==}, {==})))))

def eight_acts(c: M.Item, +e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{8n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{8n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a6: Sigma<&2, &2, S.Order, +g => Sigma<&2, &2, Nat, +ua => Sigma<&2, &2, Nat, +ur => Sigma<&2, &2, Nat, +uh => {F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}>>>>, +ok: E8.Ok(F.m_ps(F.z_v(z))), +lt: M.No(U32.is_lt((F.m_time(F.z_v(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e)))), +tu: Ff.Turn8(z, F.m_last(F.z_v(z)), c), h: Hi.Acts_eight(c, F.m_ps(F.z_v(z)), ok, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest}))):
  match c:
    case M.Coal{}:
      eight_ore(En.Coal{}, e, n, z0, z, rest, ms, gear, facts, fuel, runs, a6, ok, lt, tu, h)
    case M.Sand{}:
      eight_ore(En.Sand{}, e, n, z0, z, rest, ms, gear, facts, fuel, runs, a6, ok, lt, tu, h)
    case M.Silicon{}:
      Empty.absurd(Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest}))), h)

def eight_or(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{8n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{8n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a6: Sigma<&2, &2, S.Order, +g => Sigma<&2, &2, Nat, +ua => Sigma<&2, &2, Nat, +ur => Sigma<&2, &2, Nat, +uh => {F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}>>>>, +ok: E8.Ok(F.m_ps(F.z_v(z))), h: Hi.Goes_eight(F.m_ps(F.z_v(z)), ok, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest}))):
  match h:
    case Inl{(a, eq)}:
      eight_ends(e, n, z0, z, rest, ms, gear, facts, fuel, runs, F.Arm{(F.m_time(F.z_v(z)) + P.unit(Ff.e_t(e)) : U32), F.m_last(F.z_v(z)), F.m_ps(F.z_v(z))}, Ff.Wait8{}, {==}, {==}, (a6, ok), eq, (a, {==}))
    case Inr{(a, Inl{(no, eq)})}:
      eight_ends(e, n, z0, z, rest, ms, gear, facts, fuel, runs, F.Arm{M.lower((F.m_time(F.z_v(z)) + P.unit(Ff.e_t(e)) : U32), P.full(Ff.e_t(e))), F.m_last(F.z_v(z)), F.m_ps(F.z_v(z))}, Ff.Idle8{}, {==}, {==}, (a6, ok), eq, (a, ({==}, nothing8(F.m_last(F.z_v(z)), Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, F.m_ps(F.z_v(z)), ok, no))))
    case Inr{(a, Inr{(+c, (tu, y))})}:
      eight_acts(c, e, n, z0, z, rest, ms, gear, facts, fuel, runs, a6, ok, a, turned8(F.m_last(F.z_v(z)), c, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, F.m_ps(F.z_v(z)), ok, tu), y)

def eight_with(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{8n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{8n, rest}), +runs: Ff.Runs(e, ms, z0, z), +a6: Sigma<&2, &2, S.Order, +g => Sigma<&2, &2, Nat, +ua => Sigma<&2, &2, Nat, +ur => Sigma<&2, &2, Nat, +uh => {F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}>>>>, +ok: E8.Ok(F.m_ps(F.z_v(z)))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest}))):
  eight_or(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a6, ok, Hi.eight_goes(F.m_ps(F.z_v(z)), ok, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, {==}))

def eight_arms(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{8n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{8n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: Ff.Arms(F.z_u(z), F.z_v(z))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest}))):
  (a6, ok) = h
  eight_with(e, n, z0, z, rest, ms, gear, facts, fuel, runs, a6, ok)

law turn_eight:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{8n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{8n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest})))

def turn_eight(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  eight_arms(e, n, z0, z, rest, ms, gear, facts, fuel, runs, arms_of(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{8n, rest}, Ro.rest_of(e, Ff.core(z), F.z_done(z), Con{8n, rest}, facts)))
