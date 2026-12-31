import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveKay.bend as Co
import ./FiveCook.bend as Ck
import ./FiveEight.bend as E8
import ./FiveEightGo.bend as G8
import ./FiveEnd.bend as En5
import ./FiveGive.bend as Fg
import ./FiveLanes.bend as Fl
import ./FiveLink.bend as Lk
import ./FiveMoves.bend as Fm
import ./FiveOpen.bend as Op
import ./FiveOrder.bend as Od
import ./FiveOven.bend as Ov
import ./FiveQuiet.bend as Qu
import ./FiveShip.bend as Sh
import ./FiveSilica.bend as Sa
import ./FiveSix.bend as S
import ./FiveSixGo.bend as G
import ./FiveSixOre.bend as So
import ./FiveSixSi.bend as Si
import ./FiveState.bend as F
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# What is known of the print with five smelters in the middle of a tick, and
# the record of what its blocks did since the start of the tick.
# Written by explore/three/gen/facts5.py.

# phi: the ticks until smelters offer again. q, d: the measures of the slow and the fast belts.
type Env is Data:
  Env{t: M.Timing, l: B.Luck, b: F.Beat, k: B.Tick, fire: Bool, phi: Nat, q: Fl.Gear, d: Co.Gear}

def e_t(x: Env) -> M.Timing:
  match x:
    case Env{t, l, b, k, fire, phi, q, d}:
      t

def e_l(x: Env) -> B.Luck:
  match x:
    case Env{t, l, b, k, fire, phi, q, d}:
      l

def e_b(x: Env) -> F.Beat:
  match x:
    case Env{t, l, b, k, fire, phi, q, d}:
      b

def e_k(x: Env) -> B.Tick:
  match x:
    case Env{t, l, b, k, fire, phi, q, d}:
      k

def e_fire(x: Env) -> Bool:
  match x:
    case Env{t, l, b, k, fire, phi, q, d}:
      fire

def e_phi(x: Env) -> Nat:
  match x:
    case Env{t, l, b, k, fire, phi, q, d}:
      phi

def e_q(x: Env) -> Fl.Gear:
  match x:
    case Env{t, l, b, k, fire, phi, q, d}:
      q

def e_d(x: Env) -> Co.Gear:
  match x:
    case Env{t, l, b, k, fire, phi, q, d}:
      d

def plan(+e: Env) -> +List<B.Part>:
  P.parts(e_t(e), e_l(e))

def Gear(+e: Env) -> Data:
  M.Both(Fl.Fit(e_q(e)), M.Both(Op.Room(e_q(e)), M.Both(Co.Fit(e_d(e)), M.Both({B.fire_of(e_k(e)) == e_fire(e) : Bool}, {B.warm_of(e_k(e)) == F.had_of(e_b(e)) : Bool}))))

# ---- The part of the state that coal and sand don't touch ----
# m, l, p: the silicon, the steps left and the progress of the smelters A, R, H, L, E. s: the belts.
# n1, n2: the naps of the empty belts. u, v: the unloaders 6 and 8. ys: the phase conveyor outside was visited.

type Core is Data:
  Core{ma: Nat, mr: Nat, mh: Nat, ml: Nat, me: Nat, la: Nat, lr: Nat, lh: Nat, ll: Nat, le: Nat, pa: U32, pr: U32, ph: U32, pl: U32, pe: U32, sc: F.Strip, sj: F.Strip, si: F.Strip, sk: F.Strip, n1: Nat, n2: Nat, u: F.Arm, v: F.Arm, ys: Bool}

def core(+z: F.Z) -> Core:
  Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z))}

def idle(nap: Nat) -> Nat:
  M.ones(Nat.is_eq(nap, 60n))

# The blocks that are visited, and 1 for a belt that sleeps.
def places(+c: Core) -> +List<Od.Place>:
  match c:
    case Core{+ma, +mr, +mh, +ml, +me, +la, +lr, +lh, +ll, +le, +pa, +pr, +ph, +pl, +pe, +sc, +sj, +si, +sk, +n1, +n2, +u, +v, +ys}:
      [Od.Place{0n, 0n}, Od.Place{2n, 0n}, Od.Place{3n, 0n}, Od.Place{5n, 0n}, Od.Place{6n, idle(F.s_nap(sc))}, Od.Place{7n, 0n}, Od.Place{8n, 0n}, Od.Place{9n, 0n}, Od.Place{12n, 0n}, Od.Place{13n, idle(F.s_nap(sk))}, Od.Place{14n, 0n}, Od.Place{15n, idle(F.s_nap(sj))}, Od.Place{16n, idle(F.s_nap(si))}, Od.Place{17n, idle(n1)}, Od.Place{18n, idle(n2)}, Od.Place{19n, 0n}, Od.Place{20n, 0n}, Od.Place{21n, 0n}]

def napping(+c: Core) -> Nat:
  match c:
    case Core{+ma, +mr, +mh, +ml, +me, +la, +lr, +lh, +ll, +le, +pa, +pr, +ph, +pl, +pe, +sc, +sj, +si, +sk, +n1, +n2, +u, +v, +ys}:
      Nat.add(idle(F.s_nap(sc)), Nat.add(idle(F.s_nap(sk)), Nat.add(idle(F.s_nap(sj)), Nat.add(idle(F.s_nap(si)), Nat.add(idle(n1), Nat.add(idle(n2), 0n))))))

def sn(+c: Core, +done: +List<Nat>, +todo: +List<Nat>) -> Sa.Sn:
  match c:
    case Core{+ma, +mr, +mh, +ml, +me, +la, +lr, +lh, +ll, +le, +pa, +pr, +ph, +pl, +pe, +sc, +sj, +si, +sk, +n1, +n2, +u, +v, +ys}:
      Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(todo, 6n), L.count(todo, 15n), L.count(todo, 16n)}

def Arms(+u: F.Arm, +v: F.Arm) -> Data:
  M.Both(Sigma<&2, &2, S.Order, +g => Sigma<&2, &2, Nat, +ua => Sigma<&2, &2, Nat, +ur => Sigma<&2, &2, Nat, +uh => {F.m_ps(u) == S.trio(g, ua, ur, uh) : +List<B.Partner>}>>>>, E8.Ok(F.m_ps(v)))

def Kay(+d: Co.Gear, +s: F.Strip) -> Data:
  M.Both(Co.Lane(d, s), St.OneOf({Dr.many(F.s_due(s)) == 0n : Nat}, {F.s_nap(s) == 0n : Nat}))

# Unless the coal belt is still to be visited, it knows the place of its last item. n: how often it is listed.
def Late(+s: F.Strip, +n: Nat) -> Data:
  St.OneOf(T.Le(1n, n), {F.s_low(s) == Dr.lowest(F.s_load(s)) : U32})

# The blocks that are visited.
def names() -> +List<Od.Place>:
  [Od.Place{0n, 0n}, Od.Place{2n, 0n}, Od.Place{3n, 0n}, Od.Place{5n, 0n}, Od.Place{6n, 0n}, Od.Place{7n, 0n}, Od.Place{8n, 0n}, Od.Place{9n, 0n}, Od.Place{12n, 0n}, Od.Place{13n, 0n}, Od.Place{14n, 0n}, Od.Place{15n, 0n}, Od.Place{16n, 0n}, Od.Place{17n, 0n}, Od.Place{18n, 0n}, Od.Place{19n, 0n}, Od.Place{20n, 0n}, Od.Place{21n, 0n}]

def Rest(+d: Co.Gear, +c: Core, +done: +List<Nat>, +todo: +List<Nat>) -> Data:
  match c:
    case Core{+ma, +mr, +mh, +ml, +me, +la, +lr, +lh, +ll, +le, +pa, +pr, +ph, +pl, +pe, +sc, +sj, +si, +sk, +n1, +n2, +u, +v, +ys}:
      M.Both(Kay(d, sk), M.Both(Arms(u, v), M.Both({M.ones(ys) == L.count(done, 14n) : Nat}, M.Both(Late(sk, L.count(todo, 13n)), Od.Only(names(), done)))))

def Facts(+e: Env, +c: Core, +done: +List<Nat>, +todo: +List<Nat>) -> Data:
  M.Both(Od.Ord(places(c), todo, done), M.Both(Od.Only(places(c), todo), M.Both(Sa.Facts(e_t(e), e_fire(e), e_phi(e), e_q(e), sn(c, done, todo)), Rest(e_d(e), c, done, todo))))

def Fuel(+n: Nat, +c: Core, +todo: +List<Nat>) -> Data:
  T.Le(Nat.add(napping(c), Nat.mul(2n, M.len(todo))), n)

# ---- What a block did ----

type Lift6 is Data:
  Wait6{}
  Idle6{}
  Ore6{o: En.Ore, x: G.Way6}
  Sil6{next: M.Load, gg: Fm.Trio}

type Lift8 is Data:
  Wait8{}
  Idle8{}
  Ore8{o: En.Ore, x: G8.Way8}

# Cook: a smelter, Coal: the coal belt, Roll: a silicon belt, End: P, Link: the phase
# conveyor outside, Six and Eight: the unloaders with their new state, Bare: an empty belt.
type Ev is Data:
  Cook{w: F.Who, o: Ov.Out}
  Coal{s: F.Strip, g: Nat}
  Roll{w: Sh.Ship, s: F.Strip, sd: Nat}
  End{}
  Link{}
  Six{m: F.Arm, u: Lift6}
  Eight{m: F.Arm, u: Lift8}
  Bare{w: Qu.Bare}
  Outlet{w: Qu.Outlet}

def at(ev: Ev) -> Nat:
  match ev:
    case Cook{w, o}:
      Fm.src_at(Ov.src(w))
    case Coal{s, g}:
      13n
    case Roll{w, s, sd}:
      Sh.at(w)
    case End{}:
      12n
    case Link{}:
      14n
    case Six{m, u}:
      2n
    case Eight{m, u}:
      8n
    case Bare{w}:
      Qu.no(w)
    case Outlet{w}:
      Qu.out_no(w)

def six_on(u: Lift6, +z: F.Z) -> F.Z:
  match u:
    case Wait6{}:
      z
    case Idle6{}:
      z
    case Ore6{+o, x}:
      G.moved(o, x, z)
    case Sil6{+next, +gg}:
      Si.taken(Si.H{}, Si.laid(z, next, gg))

def eight_on(u: Lift8, +z: F.Z) -> F.Z:
  match u:
    case Wait8{}:
      z
    case Idle8{}:
      z
    case Ore8{+o, x}:
      G8.moved8(o, x, z)

def after(+e: Env, ev: Ev, +z: F.Z) -> F.Z:
  match ev:
    case Cook{+w, +o}:
      Ov.after(w, z, o)
    case Coal{+s, +g}:
      Co.after(z, s, g)
    case Roll{+w, +s, +sd}:
      Sh.after(w, z, s, sd)
    case End{}:
      En5.after(En5.six(e_l(e)), z, En5.goes(e_l(e), z))
    case Link{}:
      Lk.after(e_b(e), z)
    case Six{+m, u}:
      F.set_done(Con{2n, F.z_done(z)}, F.set_hoist(F.Six{}, m, six_on(u, z)))
    case Eight{+m, u}:
      F.set_done(Con{8n, F.z_done(z)}, F.set_hoist(F.Eight{}, m, eight_on(u, z)))
    case Bare{+w}:
      Qu.after(w, z)
    case Outlet{+w}:
      F.set_done(Con{Qu.out_no(w), F.z_done(z)}, z)

# An unloader can move c, or can't. Of silicon nothing is said.
def Can6(c: M.Item, +z: F.Z) -> Data:
  match c:
    case M.Coal{}:
      M.Yes(So.Can6(En.Coal{}, z))
    case M.Sand{}:
      M.Yes(So.Can6(En.Sand{}, z))
    case M.Silicon{}:
      Unit

def Not6(c: M.Item, +z: F.Z) -> Data:
  match c:
    case M.Coal{}:
      M.No(So.Can6(En.Coal{}, z))
    case M.Sand{}:
      M.No(So.Can6(En.Sand{}, z))
    case M.Silicon{}:
      Unit

def Idle8s(+o: En.Ore, +z: F.Z) -> Data:
  M.Both(G8.Idle(o, G8.R{}, G8.H{}, z), M.Both(G8.Idle(o, G8.R{}, G8.E{}, z), M.Both(G8.Idle(o, G8.H{}, G8.R{}, z), M.Both(G8.Idle(o, G8.H{}, G8.E{}, z), M.Both(G8.Idle(o, G8.E{}, G8.R{}, z), G8.Idle(o, G8.E{}, G8.H{}, z))))))

def Not8(c: M.Item, +z: F.Z) -> Data:
  match c:
    case M.Coal{}:
      Idle8s(En.Coal{}, z)
    case M.Sand{}:
      Idle8s(En.Sand{}, z)
    case M.Silicon{}:
      Unit

# c is the first in turn that can be moved.
def Turn(-n1: Data, -n2: Data, +last: M.Item, +c: M.Item) -> Data:
  St.OneOf({c == B.after_item(last) : M.Item}, M.Both(n1, St.OneOf({c == B.after_item(B.after_item(last)) : M.Item}, M.Both(n2, {c == last : M.Item}))))

def Turn6(+z: F.Z, +last: M.Item, +c: M.Item) -> Data:
  M.Both(Can6(c, z), Turn(Not6(B.after_item(last), z), Not6(B.after_item(B.after_item(last)), z), last, c))

def Turn8(+z: F.Z, +last: M.Item, +c: M.Item) -> Data:
  Turn(Not8(B.after_item(last), z), Not8(B.after_item(B.after_item(last)), z), last, c)

def now(+e: Env, +m: F.Arm) -> U32:
  (F.m_time(m) + P.unit(e_t(e)) : U32)

def Does6(+e: Env, +z: F.Z, +m: F.Arm, u: Lift6) -> Data:
  match u:
    case Wait6{}:
      M.Both(M.Yes(U32.is_lt(now(e, F.z_u(z)), P.full(e_t(e)))), {m == F.Arm{now(e, F.z_u(z)), F.m_last(F.z_u(z)), F.m_ps(F.z_u(z))} : F.Arm})
    case Idle6{}:
      M.Both(M.No(U32.is_lt(now(e, F.z_u(z)), P.full(e_t(e)))), M.Both({m == F.Arm{M.lower(now(e, F.z_u(z)), P.full(e_t(e))), F.m_last(F.z_u(z)), F.m_ps(F.z_u(z))} : F.Arm}, M.Both(Not6(M.Coal{}, z), Not6(M.Sand{}, z))))
    case Ore6{+o, +x}:
      M.Both(M.No(U32.is_lt(now(e, F.z_u(z)), P.full(e_t(e)))), M.Both(Turn6(z, F.m_last(F.z_u(z)), En.item(o)),
        Sigma<&2, &2, S.Order, +g => Sigma<&2, &2, Nat, +ua => Sigma<&2, &2, Nat, +ur => Sigma<&2, &2, Nat, +uh => Sigma<&2, &2, S.Order, +q => Sigma<&2, &2, Nat, +qa => Sigma<&2, &2, Nat, +qr => Sigma<&2, &2, Nat, +qh =>
          M.Both({F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}, M.Both({m == F.Arm{G.clock(x, now(e, F.z_u(z)), P.full(e_t(e))), En.item(o), S.trio(q, qa, qr, qh)} : F.Arm}, M.Both(G.Why(o, x, z, ua, ur, uh), G.Mem(x, ua, ur, uh, qa, qr, qh))))>>>>>>>>))
    case Sil6{+next, gg}:
      M.Both(M.No(U32.is_lt(now(e, F.z_u(z)), P.full(e_t(e)))), M.Both(Turn6(z, F.m_last(F.z_u(z)), M.Silicon{}), M.Both({F.m_time(m) == (now(e, F.z_u(z)) - P.full(e_t(e)) : U32) : U32}, M.Both({F.m_last(m) == M.Silicon{} : M.Item}, M.Both(T.Le(1n, F.p_made(F.z_h(z))), {Dr.many(F.s_due(Fm.fuller(Fm.X{}, F.z_j(z), next))) == 1n+Dr.many(F.s_due(F.z_j(z))) : Nat})))))

def Does8(+e: Env, +z: F.Z, +m: F.Arm, u: Lift8) -> Data:
  match u:
    case Wait8{}:
      M.Both(M.Yes(U32.is_lt(now(e, F.z_v(z)), P.full(e_t(e)))), {m == F.Arm{now(e, F.z_v(z)), F.m_last(F.z_v(z)), F.m_ps(F.z_v(z))} : F.Arm})
    case Idle8{}:
      M.Both(M.No(U32.is_lt(now(e, F.z_v(z)), P.full(e_t(e)))), M.Both({m == F.Arm{M.lower(now(e, F.z_v(z)), P.full(e_t(e))), F.m_last(F.z_v(z)), F.m_ps(F.z_v(z))} : F.Arm}, M.Both(Not8(M.Coal{}, z), Not8(M.Sand{}, z))))
    case Ore8{+o, +x}:
      M.Both(M.No(U32.is_lt(now(e, F.z_v(z)), P.full(e_t(e)))), M.Both(Turn8(z, F.m_last(F.z_v(z)), En.item(o)), M.Both(G8.Why(o, x, z), M.Both({F.m_time(m) == G8.clock(x, now(e, F.z_v(z)), P.full(e_t(e))) : U32}, {F.m_last(m) == En.item(o) : M.Item}))))

# What is known of a visit, by the state before it. A smelter is never full: only
# in the first tick, without power, it can't work.
def Does(+e: Env, ev: Ev, +z: F.Z) -> Data:
  match ev:
    case Cook{+w, o}:
      match o:
        case Ov.Out{+a, +s, +m, +qq, turn, +left, +did, +n, +strip, woke, g}:
          M.Both(Ck.Did(e_t(e), F.had_of(e_b(e)), F.p_coal(F.pot(w, z)), F.p_sand(F.pot(w, z)), F.p_made(F.pot(w, z)), F.p_left(F.pot(w, z)), F.p_prog(F.pot(w, z)), a, s, Nat.add(m, n), left, qq, did),
            {Dr.many(F.s_due(strip)) == Nat.add(n, Dr.many(F.s_due(Fm.my_lane(Ov.src(w), z)))) : Nat})
    case Coal{+s, +g}:
      Co.Moves(e_d(e), z, F.z_k(z), s, g)
    case Roll{+w, +s, +sd}:
      {Nat.add(sd, Dr.many(F.s_due(s))) == Nat.add(F.z_sold(z), Dr.many(F.s_due(Sh.strip(w, z)))) : Nat}
    case End{}:
      Unit
    case Link{}:
      Unit
    case Six{+m, u}:
      Does6(e, z, m, u)
    case Eight{+m, u}:
      Does8(e, z, m, u)
    case Bare{w}:
      Unit
    case Outlet{w}:
      Unit

# One visit. y: the state before it.
type Mark is Data:
  Mark{ev: Ev, y: F.Z}

# The visits from z0 to z, the last one first. Nobody was visited before.
def Runs(+e: Env, ms: +List<Mark>, +z0: F.Z, +z: F.Z) -> Data:
  match ms:
    case Nil{}:
      {z == z0 : F.Z}
    case Con{Mark{+ev, +y}, r}:
      M.Both({z == after(e, ev, y) : F.Z}, M.Both(Does(e, ev, y), M.Both({L.count(F.z_done(y), at(ev)) == 0n : Nat}, M.Both(Sigma<&2, &2, +List<Nat>, +rest => Facts(e, core(y), F.z_done(y), Con{at(ev), rest})>, Runs(e, r, z0, y)))))

def Holds(+e: Env, +n: Nat, +z0: F.Z, +w: B.Work) -> Data:
  Sigma<&2, &2, F.Z, +z => Sigma<&2, &2, +List<Nat>, +todo => Sigma<&2, &2, +List<Mark>, +ms =>
    M.Both({w == F.work_at(e_b(e), z, todo) : B.Work}, M.Both(Facts(e, core(z), F.z_done(z), todo), M.Both(Fuel(n, core(z), todo), Runs(e, ms, z0, z))))>>>

# ---- Coal and sand don't touch the core ----

def core_done(+z: F.Z, +x: +List<Nat>) -> {core(F.set_done(x, z)) == core(z) : Core}:
  {==}

def core_end(+z: F.Z, +x: F.Tank) -> {core(F.set_end(x, z)) == core(z) : Core}:
  {==}

def core_sold(+z: F.Z, +x: Nat) -> {core(F.set_sold(x, z)) == core(z) : Core}:
  {==}

def core_fed(o: En.Ore, w: F.Who, +z: F.Z) -> {core(Fg.fed(o, w, z)) == core(z) : Core}:
  match o w:
    case En.Coal{} F.A{}:
      {==}
    case En.Coal{} F.R{}:
      {==}
    case En.Coal{} F.H{}:
      {==}
    case En.Coal{} F.L{}:
      {==}
    case En.Coal{} F.E{}:
      {==}
    case En.Sand{} F.A{}:
      {==}
    case En.Sand{} F.R{}:
      {==}
    case En.Sand{} F.H{}:
      {==}
    case En.Sand{} F.L{}:
      {==}
    case En.Sand{} F.E{}:
      {==}

def core_drop(o: En.Ore, w: F.Who, +z: F.Z) -> {core(F.set_pot(w, G.drop(o, F.pot(w, z)), z)) == core(z) : Core}:
  match o w:
    case En.Coal{} F.A{}:
      {==}
    case En.Coal{} F.R{}:
      {==}
    case En.Coal{} F.H{}:
      {==}
    case En.Coal{} F.L{}:
      {==}
    case En.Coal{} F.E{}:
      {==}
    case En.Sand{} F.A{}:
      {==}
    case En.Sand{} F.R{}:
      {==}
    case En.Sand{} F.H{}:
      {==}
    case En.Sand{} F.L{}:
      {==}
    case En.Sand{} F.E{}:
      {==}

def core_either(b: Bool, +x: F.Z, +y: F.Z, +c: Core, +e1: {core(x) == c : Core}, +e2: {core(y) == c : Core}) -> {core(Fg.either(b, x, y)) == c : Core}:
  match b:
    case True{}:
      e1
    case False{}:
      e2

def core_shift(o: En.Ore, to: F.Who, from: F.Who, +z: F.Z) -> {core(G.shift(o, to, from, z)) == core(z) : Core}:
  match o to from:
    case En.Coal{} F.A{} F.A{}:
      {==}
    case En.Coal{} F.A{} F.R{}:
      {==}
    case En.Coal{} F.A{} F.H{}:
      {==}
    case En.Coal{} F.A{} F.L{}:
      {==}
    case En.Coal{} F.A{} F.E{}:
      {==}
    case En.Coal{} F.R{} F.A{}:
      {==}
    case En.Coal{} F.R{} F.R{}:
      {==}
    case En.Coal{} F.R{} F.H{}:
      {==}
    case En.Coal{} F.R{} F.L{}:
      {==}
    case En.Coal{} F.R{} F.E{}:
      {==}
    case En.Coal{} F.H{} F.A{}:
      {==}
    case En.Coal{} F.H{} F.R{}:
      {==}
    case En.Coal{} F.H{} F.H{}:
      {==}
    case En.Coal{} F.H{} F.L{}:
      {==}
    case En.Coal{} F.H{} F.E{}:
      {==}
    case En.Coal{} F.L{} F.A{}:
      {==}
    case En.Coal{} F.L{} F.R{}:
      {==}
    case En.Coal{} F.L{} F.H{}:
      {==}
    case En.Coal{} F.L{} F.L{}:
      {==}
    case En.Coal{} F.L{} F.E{}:
      {==}
    case En.Coal{} F.E{} F.A{}:
      {==}
    case En.Coal{} F.E{} F.R{}:
      {==}
    case En.Coal{} F.E{} F.H{}:
      {==}
    case En.Coal{} F.E{} F.L{}:
      {==}
    case En.Coal{} F.E{} F.E{}:
      {==}
    case En.Sand{} F.A{} F.A{}:
      {==}
    case En.Sand{} F.A{} F.R{}:
      {==}
    case En.Sand{} F.A{} F.H{}:
      {==}
    case En.Sand{} F.A{} F.L{}:
      {==}
    case En.Sand{} F.A{} F.E{}:
      {==}
    case En.Sand{} F.R{} F.A{}:
      {==}
    case En.Sand{} F.R{} F.R{}:
      {==}
    case En.Sand{} F.R{} F.H{}:
      {==}
    case En.Sand{} F.R{} F.L{}:
      {==}
    case En.Sand{} F.R{} F.E{}:
      {==}
    case En.Sand{} F.H{} F.A{}:
      {==}
    case En.Sand{} F.H{} F.R{}:
      {==}
    case En.Sand{} F.H{} F.H{}:
      {==}
    case En.Sand{} F.H{} F.L{}:
      {==}
    case En.Sand{} F.H{} F.E{}:
      {==}
    case En.Sand{} F.L{} F.A{}:
      {==}
    case En.Sand{} F.L{} F.R{}:
      {==}
    case En.Sand{} F.L{} F.H{}:
      {==}
    case En.Sand{} F.L{} F.L{}:
      {==}
    case En.Sand{} F.L{} F.E{}:
      {==}
    case En.Sand{} F.E{} F.A{}:
      {==}
    case En.Sand{} F.E{} F.R{}:
      {==}
    case En.Sand{} F.E{} F.H{}:
      {==}
    case En.Sand{} F.E{} F.L{}:
      {==}
    case En.Sand{} F.E{} F.E{}:
      {==}

def core_moved(+o: En.Ore, x: G.Way6, +z: F.Z) -> {core(G.moved(o, x, z)) == core(z) : Core}:
  match x:
    case G.Keep{}:
      {==}
    case G.AR{}:
      core_shift(o, F.A{}, F.R{}, z)
    case G.AH{}:
      core_shift(o, F.A{}, F.H{}, z)
    case G.RH{}:
      core_shift(o, F.R{}, F.H{}, z)
    case G.HR{}:
      core_shift(o, F.H{}, F.R{}, z)

def core_moved8(+o: En.Ore, x: G8.Way8, +z: F.Z) -> {core(G8.moved8(o, x, z)) == core(z) : Core}:
  match x:
    case G8.Stay{}:
      {==}
    case G8.Go{+p, +q}:
      core_shift(o, G8.who(p), G8.who(q), z)

def core_one(+z: F.Z) -> {core(Co.one_coal(z)) == core(z) : Core}:
  core_either(Fg.room(En.Coal{}, F.L{}, z), Fg.fed(En.Coal{}, F.L{}, z), Fg.fed(En.Coal{}, F.H{}, z), core(z), core_fed(En.Coal{}, F.L{}, z), core_fed(En.Coal{}, F.H{}, z))

def core_pour(n: Nat, +z: F.Z) -> {core(Co.pour(n, z)) == core(z) : Core}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      Equal.trans(Core, core(Co.one_coal(Co.pour(m, z))), core(Co.pour(m, z)), core(z), core_one(Co.pour(m, z)), core_pour(m, z))

def core_eats(x: En5.Went, +z: F.Z) -> {core(En5.eats(x, z)) == core(z) : Core}:
  match x:
    case En5.Kept{}:
      {==}
    case En5.East{}:
      core_fed(En.Sand{}, F.E{}, z)
    case En5.Gate{}:
      core_either(Fg.room(En.Sand{}, F.H{}, z), Fg.fed(En.Sand{}, F.H{}, z), Fg.fed(En.Sand{}, F.L{}, z), core(z), core_fed(En.Sand{}, F.H{}, z), core_fed(En.Sand{}, F.L{}, z))

def core_filled(b: Bool, +z: F.Z) -> {core(Lk.filled(b, z)) == core(z) : Core}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}
