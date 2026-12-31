import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./MultiDuoRounds.bend as Fe
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiPairNext.bend as Nx
import ./MultiPairOne.bend as D
import ./MultiPairTick.bend as Tc
import ./MultiPress.bend as Pr
import ./MultiRows.bend as Ro
import ./MultiRuns.bend as Ru
import ./MultiTick.bend as Tk
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# The 6x4 for two multi-presses over any arrivals that keep the guarantee: what it
# sells never falls behind by more than a constant, under both timings.
# Written by explore/multi/gen_pair_close.py and fill.py.

@def C = +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat, +ew: Nat, +gn: Nat, +gp: Nat
@def CA = tm, late, na, nb, nm, rs, ro, N, D, q, V, top, ew, gn, gp
@def H = +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew)), +nu: Tc.Nums(N, D, q, V, top)
@def HA = okI, okN, iI, jI, okO, iO, jO, fq, fg, fn, nu

# The print as a plant, connected for the rate r0.
def plant(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +r0: R.Rate) -> G.Plant:
  G.Plant{D.parts(tm, late, na, nb), [G.Feed{Some{6n}, Game.South{}, 7n, 1n, r0}], nm}

def sum(+N: Nat, +t: Nat, +V: Nat, +sold: Nat, +g: Nat, +top: Nat, +lag: Nat, +lag2: Nat, +ov: Nat, +o2: Nat, +l2: Nat, +l1: Nat,
  +h: T.Le(Nat.add(Nat.add(lag, N), Nat.add(ov, l2)), Nat.add(lag2, Nat.add(l1, Nat.mul(Nat.add(sold, o2), V)))),
  +i: T.Le(Nat.add(Nat.add(lag2, Nat.mul(N, t)), Nat.mul(o2, V)), Nat.add(Nat.mul(V, g), Nat.add(l2, Nat.add(top, Nat.mul(6n, V)))))) ->
    T.Le(Nat.add(Nat.add(lag, Nat.mul(N, 1n+t)), ov), Nat.add(Nat.mul(V, Nat.add(sold, g)), Nat.add(l1, Nat.add(top, Nat.mul(6n, V))))):
  +e1 = {A.le_of_eq(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)), A.mul_succ(N, t)) : T.Le(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)))}
  +e2 = {A.le_of_eq(Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), Nat.mul(V, Nat.add(sold, g)), Equal.sym(Nat, Nat.mul(V, Nat.add(sold, g)), Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), A.mul_add(V, sold, g))) : T.Le(Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), Nat.mul(V, Nat.add(sold, g)))}
  +e3 = {A.le_of_eq(Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, Nat.add(sold, o2)), A.mul_comm(Nat.add(sold, o2), V)) : T.Le(Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, Nat.add(sold, o2)))}
  +e4 = {A.le_of_eq(Nat.mul(V, Nat.add(sold, o2)), Nat.add(Nat.mul(V, sold), Nat.mul(V, o2)), A.mul_add(V, sold, o2)) : T.Le(Nat.mul(V, Nat.add(sold, o2)), Nat.add(Nat.mul(V, sold), Nat.mul(V, o2)))}
  +e5 = {A.le_of_eq(Nat.mul(V, o2), Nat.mul(o2, V), A.mul_comm(V, o2)) : T.Le(Nat.mul(V, o2), Nat.mul(o2, V))}
  @lin{{ (lag + n1) + ov <= vs + (l1 + (top + 6*V)) ||| (lag + N) + (ov + l2) <= lag2 + (l1 + sv) :: h ||| (lag2 + nt) + ow <= vg + (l2 + (top + 6*V)) :: i ||| n1 <= N + nt :: e1 ||| vS + vg <= vs :: e2 ||| sv <= vT :: e3 ||| vT <= vS + vo :: e4 ||| vo <= ow :: e5
    ||| n1 := Nat.mul(N, 1n+t) ||| nt := Nat.mul(N, t) ||| vs := Nat.mul(V, Nat.add(sold, g)) ||| vS := Nat.mul(V, sold) ||| vg := Nat.mul(V, g) ||| sv := Nat.mul(Nat.add(sold, o2), V) ||| vT := Nat.mul(V, Nat.add(sold, o2)) ||| vo := Nat.mul(V, o2) ||| ow := Nat.mul(o2, V) }}

def end(u: Tc.Id, @C, +g: Nat, qu: Tc.Quiet(u, @CA, g)) -> T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, 0n)), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, 0n), Nat.add(Tc.left_of(u, D), Nat.add(top, Nat.mul(6n, V))))):
  match u:
    case Tc.Id{+a0, +p0, +t0, +a1, +p1, +t1, +O, +Q, +C, +z, +rest, +lag, +ca, +ra, +cb, +rb, +level}:
      (i, q1) = qu
      (cp, q2) = q1
      (ws, q3) = q2
      (wd, q4) = q3
      (or, q5) = q4
      (+lt, ee) = q5
      +m = {A.mul_le_mul_r(Nat.add(Lo.held(O), Lo.held(Q)), 6n, V, A.add_le_add(Lo.held(O), 3n, Lo.held(Q), 3n, Ru.held_most(O), Ru.held_most(Q))) : T.Le(Nat.mul(Nat.add(Lo.held(O), Lo.held(Q)), V), Nat.mul(6n, V))}
      %Equal.sym(Nat, Nat.mul(N, 0n), 0n, A.mul_zero(N)) : T.Le(Nat.add(Nat.add(lag, _), Nat.mul(Nat.add(Lo.held(O), Lo.held(Q)), V)), Nat.add(Nat.mul(V, 0n), Nat.add(Nat.add(Nat.mul(1n+ca, D), Nat.mul(1n+cb, D)), Nat.add(top, Nat.mul(6n, V)))))
      @lin{{ (lag + 0) + ov <= v0 + (l1 + (top + 6*V)) ||| lag <= top :: lt ||| ov <= 6*V :: m ||| ov := Nat.mul(Nat.add(Lo.held(O), Lo.held(Q)), V) ||| v0 := Nat.mul(V, 0n) ||| l1 := Nat.add(Nat.mul(1n+ca, D), Nat.mul(1n+cb, D)) }}

@def TICK = G.tick(Tc.plant(tm, late, na, nb, nm, Ru.bit(h)), Tc.state_of(u, clock, warm))
@def G2 = Tk.owes(Tk.lev(@TICK), gn, gp, Ru.bit(h), g)

def step(@C, +r0: R.Rate, +g: Nat, +h: S.Haul, +rest: +List<S.Haul>, +u: Tc.Id, +clock: Nat, +warm: Bool, nx: Tc.Next(@CA, Ru.bit(h), u, clock, warm, g),
  k: @+u2: Tc.Id -> @+sold: Nat -> @+eq: {@TICK == G.After{Tc.state_of(u2, B.later(clock), True{}), sold} : G.After} -> @+q2: Tc.Quiet(u2, @CA, @G2) -> T.Le(Nat.add(Nat.add(Tc.lag_of(u2), Nat.mul(N, S.ticks(rest))), Nat.mul(Tc.out_of(u2), V)), Nat.add(Nat.mul(V, L.gained(~G.report, rest, plant(tm, late, na, nb, nm, r0), Tc.state_of(u2, B.later(clock), True{}))), Nat.add(Tc.left_of(u2, D), Nat.add(top, Nat.mul(6n, V)))))) ->
    T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, S.ticks(Con{h, rest}))), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, L.gained(~G.report, Con{h, rest}, plant(tm, late, na, nb, nm, r0), Tc.state_of(u, clock, warm))), Nat.add(Tc.left_of(u, D), Nat.add(top, Nat.mul(6n, V))))):
  (+u2, r1) = nx
  (+sold, r2) = r1
  (+eq, r3) = r2
  (+q2, bk) = r3
  %Equal.sym(G.After, @TICK, G.After{Tc.state_of(u2, B.later(clock), True{}), sold}, eq) :
    T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, S.ticks(Con{h, rest}))), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, Nat.add(G.report_of(_), L.gained(~G.report, rest, plant(tm, late, na, nb, nm, r0), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, Ru.bit(h)), _))))), Nat.add(Tc.left_of(u, D), Nat.add(top, Nat.mul(6n, V)))))
  sum(N, S.ticks(rest), V, sold, L.gained(~G.report, rest, plant(tm, late, na, nb, nm, r0), Tc.state_of(u2, B.later(clock), True{})), top, Tc.lag_of(u), Tc.lag_of(u2), Nat.mul(Tc.out_of(u), V), Tc.out_of(u2), Tc.left_of(u2, D), Tc.left_of(u, D), bk, k(u2, sold, eq, q2))

def moved(+e: G.After, +u2: Tc.Id, +clock: Nat, +sold: Nat, +mt: G.Plant, +m: G.Plant, +rest: +List<S.Haul>, +gn: Nat, +gp: Nat, +g: Nat, +eq: {e == G.After{Tc.state_of(u2, clock, True{}), sold} : G.After}, +y: M.Yes(S.settles(L.seen(rest, 0n, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, g))) ->
    M.Yes(S.settles(L.seen(rest, 0n, m, Tc.state_of(u2, clock, True{})), R.Rate{gn, gp}, g)):
  %eq : M.Yes(S.settles(L.seen(rest, 0n, m, L.live_state(G.after(mt, _))), R.Rate{gn, gp}, g))
  y

# What the print sells, whatever comes.
def sells(w: +List<S.Haul>, @C, @H, +r0: R.Rate, +g: Nat, +u: Tc.Id, +clock: Nat, +warm: Bool, +cold: Pr.Cold(warm, Nat.add(Tc.lag_of(u), N), top), +y: M.Yes(S.settles(L.seen(w, 0n, plant(tm, late, na, nb, nm, r0), Tc.state_of(u, clock, warm)), R.Rate{gn, gp}, g)), qu: Tc.Quiet(u, @CA, g)) ->
    T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, S.ticks(w))), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, L.gained(~G.report, w, plant(tm, late, na, nb, nm, r0), Tc.state_of(u, clock, warm))), Nat.add(Tc.left_of(u, D), Nat.add(top, Nat.mul(6n, V))))):
  match w:
    case Nil{}:
      end(u, @CA, g, qu)
    case Con{+h, +rest}:
      +t0 = {Ru.split(@TICK, h, Ru.bit(h), gn, gp, g, Tc.plant(tm, late, na, nb, nm, Ru.bit(h)), plant(tm, late, na, nb, nm, r0), rest, Ru.bit_is(S.brings_of(h)), y) :
        M.Both(T.Le(@G2, gp), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, na, nb, nm, r0), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, Ru.bit(h)), @TICK))), R.Rate{gn, gp}, @G2)))}
      step(@CA, r0, g, h, rest, u, clock, warm,
        Nx.next(u, @CA, @HA, Ru.bit(h), clock, warm, g, M.fst(T.Le(@G2, gp), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, na, nb, nm, r0), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, Ru.bit(h)), @TICK))), R.Rate{gn, gp}, @G2)), t0), Ru.cold_of(late, warm, clock, Nat.add(Tc.lag_of(u), N), top, cold), qu),
        u2 => sold => eq => q2 => sells(rest, @CA, @HA, r0, @G2, u2, B.later(clock), True{}, Unit{},
          moved(@TICK, u2, B.later(clock), sold, Tc.plant(tm, late, na, nb, nm, Ru.bit(h)), plant(tm, late, na, nb, nm, r0), rest, gn, gp, @G2, eq, M.snd(T.Le(@G2, gp), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, na, nb, nm, r0), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, Ru.bit(h)), @TICK))), R.Rate{gn, gp}, @G2)), t0)), q2))
