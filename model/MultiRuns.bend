import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiFeed.bend as Fe
import ./MultiFill.bend as Fi
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiOutlet.bend as Ou
import ./MultiPress.bend as Pr
import ./MultiRows.bend as Ro
import ./MultiSteps.bend as Se
import ./MultiTick.bend as Tk
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Or
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# The 3x4 for one multi-press over any arrivals that keep the guarantee: what it
# sells never falls behind by more than a constant, under both timings.
# Written by explore/multi/fill.py from explore/multi/src.


def bit(h: S.Haul) -> Bool:
  S.head_bool(S.brings_of(h))

def bit_is(+bs: +List<Bool>) -> {S.nth_bool(bs, 0n) == S.head_bool(bs) : Bool}:
  match bs:
    case Nil{}:
      {==}
    case Con{a, r}:
      {==}

# The print as a plant, connected for the rate r0.
def plant(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +r0: R.Rate) -> G.Plant:
  G.Plant{Se.parts(tm, late, codes), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, r0}], nm}

# What the inlet's count says about the first tick and about the rest.
def split(e: G.After, h: S.Haul, +c: Bool, +gn: Nat, +gp: Nat, +g: Nat, +mt: G.Plant, +m: G.Plant, +rest: +List<S.Haul>, +ec: {S.nth_bool(S.brings_of(h), 0n) == c : Bool},
  +y: M.Yes(S.settles(L.look(0n, h, L.live_state(G.after(mt, e))) <> L.seen(rest, 0n, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, g))) ->
    M.Both(T.Le(Tk.owes(Tk.lev(e), gn, gp, c, g), gp), M.Yes(S.settles(L.seen(rest, 0n, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, Tk.owes(Tk.lev(e), gn, gp, c, g)))):
  match e h:
    case G.After{G.State{+cells, +order, +levels, +clock, +warm, +fault}, sold} S.Haul{+bs}:
      +q = {G.State{cells, order, levels, clock, warm, fault} : G.State}
      +z = {(%ec : M.Yes(Nat.is_le(Tk.owes(S.nth_nat(levels, 0n), gn, gp, _, g), gp) && S.settles(L.seen(rest, 0n, m, q), R.Rate{gn, gp}, Tk.owes(S.nth_nat(levels, 0n), gn, gp, _, g))); y) : M.Yes(Nat.is_le(Tk.owes(S.nth_nat(levels, 0n), gn, gp, c, g), gp) && S.settles(L.seen(rest, 0n, m, q), R.Rate{gn, gp}, Tk.owes(S.nth_nat(levels, 0n), gn, gp, c, g)))}
      (M.left(Nat.is_le(Tk.owes(S.nth_nat(levels, 0n), gn, gp, c, g), gp), S.settles(L.seen(rest, 0n, m, q), R.Rate{gn, gp}, Tk.owes(S.nth_nat(levels, 0n), gn, gp, c, g)), z),
        M.right(Nat.is_le(Tk.owes(S.nth_nat(levels, 0n), gn, gp, c, g), gp), S.settles(L.seen(rest, 0n, m, q), R.Rate{gn, gp}, Tk.owes(S.nth_nat(levels, 0n), gn, gp, c, g)), z))

# In the very first tick a press visited before its node has no power.
def cold_of(late: Bool, warm: Bool, +clock: Nat, +lag: Nat, +top: Nat, +h: Pr.Cold(warm, lag, top)) -> Pr.Cold(Pr.power(late, B.tick_of(B.later(clock), warm)), lag, top):
  match late warm:
    case False{} warm:
      Unit{}
    case True{} True{}:
      Unit{}
    case True{} False{}:
      h

def held_most(O: On.Bt) -> T.Le(Lo.held(O), 3n):
  match O:
    case On.Bt{Li.P0{}, low, n}:
      {==}
    case On.Bt{Li.P1{x}, low, n}:
      {==}
    case On.Bt{Li.P2{x, y}, low, n}:
      {==}
    case On.Bt{Li.P3{x, y, v}, low, n}:
      {==}

def sum(+N: Nat, +t: Nat, +V: Nat, +sold: Nat, +g: Nat, +top: Nat, +lag: Nat, +lag2: Nat, +ov: Nat, +o2: Nat, +l2: Nat, +l1: Nat,
  +h: T.Le(Nat.add(Nat.add(lag, N), Nat.add(ov, l2)), Nat.add(lag2, Nat.add(l1, Nat.mul(Nat.add(sold, o2), V)))),
  +i: T.Le(Nat.add(Nat.add(lag2, Nat.mul(N, t)), Nat.mul(o2, V)), Nat.add(Nat.mul(V, g), Nat.add(l2, Nat.add(top, Nat.mul(3n, V)))))) ->
    T.Le(Nat.add(Nat.add(lag, Nat.mul(N, 1n+t)), ov), Nat.add(Nat.mul(V, Nat.add(sold, g)), Nat.add(l1, Nat.add(top, Nat.mul(3n, V))))):
  +e1 = {A.le_of_eq(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)), A.mul_succ(N, t)) : T.Le(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)))}
  +e2 = {A.le_of_eq(Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), Nat.mul(V, Nat.add(sold, g)), Equal.sym(Nat, Nat.mul(V, Nat.add(sold, g)), Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), A.mul_add(V, sold, g))) : T.Le(Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), Nat.mul(V, Nat.add(sold, g)))}
  +e3 = {A.le_of_eq(Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, Nat.add(sold, o2)), A.mul_comm(Nat.add(sold, o2), V)) : T.Le(Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, Nat.add(sold, o2)))}
  +e4 = {A.le_of_eq(Nat.mul(V, Nat.add(sold, o2)), Nat.add(Nat.mul(V, sold), Nat.mul(V, o2)), A.mul_add(V, sold, o2)) : T.Le(Nat.mul(V, Nat.add(sold, o2)), Nat.add(Nat.mul(V, sold), Nat.mul(V, o2)))}
  +e5 = {A.le_of_eq(Nat.mul(V, o2), Nat.mul(o2, V), A.mul_comm(V, o2)) : T.Le(Nat.mul(V, o2), Nat.mul(o2, V))}
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Times{3n, T.V{6n}}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{7n}}, T.V{8n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.Times{3n, T.V{6n}}}, T.V{9n}}}, T.Claim{T.V{9n}, T.Plus{T.V{8n}, T.V{10n}}}, T.Claim{T.V{10n}, T.V{7n}}], [lag, Nat.mul(N, 1n+t), ov, Nat.mul(V, Nat.add(sold, g)), l1, top, V, Nat.mul(o2, V), Nat.mul(V, sold), Nat.mul(V, Nat.add(sold, o2)), Nat.mul(V, o2)], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{7n}}, T.Times{3n, T.V{8n}}}, T.V{9n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Times{3n, T.V{8n}}}, T.V{10n}}, T.V{11n}}}, T.Claim{T.Plus{T.V{4n}, T.V{11n}}, T.V{5n}}, T.Claim{T.V{10n}, T.V{9n}}], [lag, Nat.mul(N, 1n+t), ov, Nat.mul(o2, V), Nat.mul(V, sold), Nat.mul(V, Nat.add(sold, g)), l1, top, V, Nat.mul(V, Nat.add(sold, o2)), Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, g)], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Times{3n, T.V{6n}}}, T.V{7n}}, T.V{8n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{9n}}, T.Plus{T.V{2n}, T.V{10n}}}, T.Plus{T.V{11n}, T.Plus{T.V{4n}, T.V{7n}}}}, T.Claim{T.Plus{T.Plus{T.V{11n}, T.V{12n}}, T.V{3n}}, T.Plus{T.V{8n}, T.Plus{T.V{10n}, T.Plus{T.V{5n}, T.Times{3n, T.V{6n}}}}}}, T.Claim{T.V{1n}, T.Plus{T.V{9n}, T.V{12n}}}], [lag, Nat.mul(N, 1n+t), ov, Nat.mul(o2, V), l1, top, V, Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, g), N, l2, lag2, Nat.mul(N, t)], (h, (i, (e1, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(lag, Nat.mul(N, 1n+t)), ov), Nat.mul(o2, V)), Nat.add(Nat.add(Nat.add(Nat.add(l1, top), Nat.mul(3n, V)), Nat.mul(Nat.add(sold, o2), V)), Nat.mul(V, g)))}, (e2, (e3, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(lag, Nat.mul(N, 1n+t)), ov), Nat.mul(o2, V)), Nat.mul(V, sold)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(V, Nat.add(sold, g)), l1), top), Nat.mul(3n, V)), Nat.mul(V, Nat.add(sold, o2))))}, (e4, (e5, Unit{}))), {==})

def end(u: Tk.Id, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, qu: Tk.Quiet(u, tm, late, codes, nm, rs, ro, N, D, q, V, top, ew, gn, gp, g)) -> T.Le(Nat.add(Nat.add(Tk.lag_of(u), Nat.mul(N, 0n)), Nat.mul(Tk.out_of(u), V)), Nat.add(Nat.mul(V, 0n), Nat.add(Nat.mul(Tk.left_of(u), D), Nat.add(top, Nat.mul(3n, V))))):
  match u:
    case Tk.Id{+a, +p, +tn, +I, +O, +z, +rest, +lag, +c, +R, +level}:
      (i, q1) = qu
      (o, q2) = q1
      (w, q3) = q2
      (c30, q4) = q3
      (or, q5) = q4
      (+lt, ee) = q5
      +m = {A.mul_le_mul_r(Lo.held(O), 3n, V, held_most(O)) : T.Le(Nat.mul(Lo.held(O), V), Nat.mul(3n, V))}
      %Equal.sym(Nat, Nat.mul(N, 0n), 0n, A.mul_zero(N)) : T.Le(Nat.add(Nat.add(lag, _), Nat.mul(Lo.held(O), V)), Nat.add(Nat.mul(V, 0n), Nat.add(Nat.mul(1n+c, D), Nat.add(top, Nat.mul(3n, V)))))
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Times{3n, T.V{5n}}}}}}, [T.Claim{T.V{0n}, T.V{4n}}, T.Claim{T.V{1n}, T.Times{3n, T.V{5n}}}], [lag, Nat.mul(Lo.held(O), V), Nat.mul(V, 0n), Nat.mul(1n+c, D), top, V], (lt, (m, Unit{})), {==})


def step(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +r0: R.Rate, +g: Nat, +h: S.Haul, +rest: +List<S.Haul>, +u: Tk.Id, +clock: Nat, +warm: Bool, nx: Tk.Next(tm, late, codes, nm, rs, ro, N, D, q, V, top, ew, gn, gp, bit(h), u, clock, warm, g),
  k: @+u2: Tk.Id -> @+sold: Nat -> @+eq: {G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm)) == G.After{Tk.state_of(u2, B.later(clock), True{}), sold} : G.After} -> @+q2: Tk.Quiet(u2, tm, late, codes, nm, rs, ro, N, D, q, V, top, ew, gn, gp, Tk.owes(Tk.lev(G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))), gn, gp, bit(h), g)) -> T.Le(Nat.add(Nat.add(Tk.lag_of(u2), Nat.mul(N, S.ticks(rest))), Nat.mul(Tk.out_of(u2), V)), Nat.add(Nat.mul(V, L.gained(~G.report, rest, plant(tm, late, codes, nm, r0), Tk.state_of(u2, B.later(clock), True{}))), Nat.add(Nat.mul(Tk.left_of(u2), D), Nat.add(top, Nat.mul(3n, V)))))) ->
    T.Le(Nat.add(Nat.add(Tk.lag_of(u), Nat.mul(N, S.ticks(Con{h, rest}))), Nat.mul(Tk.out_of(u), V)), Nat.add(Nat.mul(V, L.gained(~G.report, Con{h, rest}, plant(tm, late, codes, nm, r0), Tk.state_of(u, clock, warm))), Nat.add(Nat.mul(Tk.left_of(u), D), Nat.add(top, Nat.mul(3n, V))))):
  (+u2, r1) = nx
  (+sold, r2) = r1
  (+eq, r3) = r2
  (+q2, bk) = r3
  %Equal.sym(G.After, G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm)), G.After{Tk.state_of(u2, B.later(clock), True{}), sold}, eq) :
    T.Le(Nat.add(Nat.add(Tk.lag_of(u), Nat.mul(N, S.ticks(Con{h, rest}))), Nat.mul(Tk.out_of(u), V)), Nat.add(Nat.mul(V, Nat.add(G.report_of(_), L.gained(~G.report, rest, plant(tm, late, codes, nm, r0), L.live_state(G.after(Tk.plant(tm, late, codes, nm, bit(h)), _))))), Nat.add(Nat.mul(Tk.left_of(u), D), Nat.add(top, Nat.mul(3n, V)))))
  sum(N, S.ticks(rest), V, sold, L.gained(~G.report, rest, plant(tm, late, codes, nm, r0), Tk.state_of(u2, B.later(clock), True{})), top, Tk.lag_of(u), Tk.lag_of(u2), Nat.mul(Tk.out_of(u), V), Tk.out_of(u2), Nat.mul(Tk.left_of(u2), D), Nat.mul(Tk.left_of(u), D), bk, k(u2, sold, eq, q2))

def moved(+e: G.After, +u2: Tk.Id, +clock: Nat, +sold: Nat, +mt: G.Plant, +m: G.Plant, +rest: +List<S.Haul>, +gn: Nat, +gp: Nat, +g: Nat, +eq: {e == G.After{Tk.state_of(u2, clock, True{}), sold} : G.After}, +y: M.Yes(S.settles(L.seen(rest, 0n, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, g))) ->
    M.Yes(S.settles(L.seen(rest, 0n, m, Tk.state_of(u2, clock, True{})), R.Rate{gn, gp}, g)):
  %eq : M.Yes(S.settles(L.seen(rest, 0n, m, L.live_state(G.after(mt, _))), R.Rate{gn, gp}, g))
  y

# What the print sells, whatever comes.
def sells(w: +List<S.Haul>, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew)), +hN: T.Le(N, D), +hq: {q == Nat.mul(10n, D) : Nat}, +hV: {V == Nat.mul(15n, D) : Nat}, +ht: {top == Nat.mul(130n, D) : Nat}, +r0: R.Rate, +g: Nat, +u: Tk.Id, +clock: Nat, +warm: Bool, +cold: Pr.Cold(warm, Nat.add(Tk.lag_of(u), N), top), +y: M.Yes(S.settles(L.seen(w, 0n, plant(tm, late, codes, nm, r0), Tk.state_of(u, clock, warm)), R.Rate{gn, gp}, g)), qu: Tk.Quiet(u, tm, late, codes, nm, rs, ro, N, D, q, V, top, ew, gn, gp, g)) ->
    T.Le(Nat.add(Nat.add(Tk.lag_of(u), Nat.mul(N, S.ticks(w))), Nat.mul(Tk.out_of(u), V)), Nat.add(Nat.mul(V, L.gained(~G.report, w, plant(tm, late, codes, nm, r0), Tk.state_of(u, clock, warm))), Nat.add(Nat.mul(Tk.left_of(u), D), Nat.add(top, Nat.mul(3n, V))))):
  match w:
    case Nil{}:
      end(u, tm, late, codes, nm, rs, ro, N, D, q, V, top, ew, gn, gp, g, qu)
    case Con{+h, +rest}:
      +t0 = {split(G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm)), h, bit(h), gn, gp, g, Tk.plant(tm, late, codes, nm, bit(h)), plant(tm, late, codes, nm, r0), rest, bit_is(S.brings_of(h)), y) :
        M.Both(T.Le(Tk.owes(Tk.lev(G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))), gn, gp, bit(h), g), gp), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, codes, nm, r0), L.live_state(G.after(Tk.plant(tm, late, codes, nm, bit(h)), G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))))), R.Rate{gn, gp}, Tk.owes(Tk.lev(G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))), gn, gp, bit(h), g))))}
      step(tm, late, codes, nm, rs, ro, N, D, q, V, top, ew, gn, gp, r0, g, h, rest, u, clock, warm,
        Tk.next(u, tm, late, codes, nm, rs, ro, N, D, q, V, top, ew, gn, gp, okI, okN, iI, jI, okO, iO, jO, fq, fg, fn, hN, hq, hV, ht, bit(h), clock, warm, g, M.fst(T.Le(Tk.owes(Tk.lev(G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))), gn, gp, bit(h), g), gp), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, codes, nm, r0), L.live_state(G.after(Tk.plant(tm, late, codes, nm, bit(h)), G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))))), R.Rate{gn, gp}, Tk.owes(Tk.lev(G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))), gn, gp, bit(h), g))), t0), cold_of(late, warm, clock, Nat.add(Tk.lag_of(u), N), top, cold), qu),
        u2 => sold => eq => q2 => sells(rest, tm, late, codes, nm, rs, ro, N, D, q, V, top, ew, gn, gp, okI, okN, iI, jI, okO, iO, jO, fq, fg, fn, hN, hq, hV, ht, r0, Tk.owes(Tk.lev(G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))), gn, gp, bit(h), g), u2, B.later(clock), True{}, Unit{},
          moved(G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm)), u2, B.later(clock), sold, Tk.plant(tm, late, codes, nm, bit(h)), plant(tm, late, codes, nm, r0), rest, gn, gp, Tk.owes(Tk.lev(G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))), gn, gp, bit(h), g), eq, M.snd(T.Le(Tk.owes(Tk.lev(G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))), gn, gp, bit(h), g), gp), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, codes, nm, r0), L.live_state(G.after(Tk.plant(tm, late, codes, nm, bit(h)), G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))))), R.Rate{gn, gp}, Tk.owes(Tk.lev(G.tick(Tk.plant(tm, late, codes, nm, bit(h)), Tk.state_of(u, clock, warm))), gn, gp, bit(h), g))), t0)), q2))
