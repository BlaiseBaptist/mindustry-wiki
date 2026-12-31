import Base
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./FluidSums.bend as S
import ./FluidTick.bend as Tk
import ./FluidTurns.bend as U
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenPour.bend as Gp
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./Rate.bend as R
import ./Timing.bend as T

# All ticks of the print of FluidOne, for any arrivals that keep the guarantee.
# Written by explore/fluids/proof/pre.py from any.src.

def state(+z: C.Brew, x: P.St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> G.State:
  match x:
    case P.St{+a, +p, +turn, +r, +low, +n1, +n3}:
      G.State{P.cells(z, a, p, turn, r, low, n1, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}

# What is known of the sizes: x is asked for in a tick, at most a tick k of work
# and at most what the supply guarantees; c times one item is a craft's work.
def Fits(+k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat) -> Data:
  M.Both(T.Le(x, Nat.mul(1n, k)), M.Both(T.Le(x, Nat.mul(c, n)), {Nat.mul(c, 1n+p1) == Nat.mul(ct, k) : Nat}))

def fit_x(+k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, o: Fits(k, ct, c, n, p1, x)) -> T.Le(x, Nat.mul(1n, k)):
  (a, (b, d)) = o
  a

def fit_n(+k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, o: Fits(k, ct, c, n, p1, x)) -> T.Le(x, Nat.mul(c, n)):
  (a, (b, d)) = o
  b

def fit_c(+k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, o: Fits(k, ct, c, n, p1, x)) -> {Nat.mul(c, 1n+p1) == Nat.mul(ct, k) : Nat}:
  (a, (b, d)) = o
  d

# ---- What is owed ----


def owed_most(+k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +o: Fits(k, ct, c, n, p1, x), +low: T.Le(g, p1)) -> T.Le(Nat.mul(c, g), Nat.mul(1n, Nat.mul(ct, k))):
  T.lin(T.Claim{T.V{0n}, T.Times{1n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [Nat.mul(c, g), Nat.mul(ct, k), Nat.mul(c, 1n+p1)], (A.mul_le_mul_l(c, g, 1n+p1, A.le_trans(g, p1, 1n+p1, low, A.le_succ(p1))), (A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(ct, k), fit_c(k, ct, c, n, p1, x, o)), Unit{})), {==})

def sub_most(+a: Nat, +b: Nat, or: {Nat.is_le(b, a) == True{} : Bool} | {Nat.is_lt(a, b) == True{} : Bool}) -> T.Le(a, Nat.add(Nat.sub(a, b), b)):
  match or:
    case Inl{y}:
      %A.add_comm(b, Nat.sub(a, b)) : T.Le(a, _)
      %Equal.sym(Nat, Nat.add(b, Nat.sub(a, b)), a, A.add_sub_of_le(b, a, y)) : T.Le(a, _)
      A.le_refl(a)
    case Inr{y}:
      A.le_trans(a, b, Nat.add(Nat.sub(a, b), b), A.lt_le(a, b, y), A.le_add_l(Nat.sub(a, b), b))

def owing(b: Bool, +k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +o: Fits(k, ct, c, n, p1, x)) -> S.Owing(M.ones(b), k, ct, x, Nat.mul(c, g), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g))):
  match b:
    case True{}:
      +s = {Nat.sub(Nat.add(n, g), 1n+p1) : Nat}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{1n, T.V{3n}}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{7n}}}, T.Claim{T.V{7n}, T.V{3n}}], [Nat.mul(c, g), x, Nat.mul(c, s), Nat.mul(ct, k), Nat.mul(c, n), Nat.mul(c, Nat.add(n, g)), Nat.mul(c, Nat.add(s, 1n+p1)), Nat.mul(c, 1n+p1)], (fit_n(k, ct, c, n, p1, x, o), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), (A.mul_le_mul_l(c, Nat.add(n, g), Nat.add(s, 1n+p1), sub_most(Nat.add(n, g), 1n+p1, A.le_or_gt(1n+p1, Nat.add(n, g)))), (A.le_of_eq(Nat.mul(c, Nat.add(s, 1n+p1)), Nat.add(Nat.mul(c, s), Nat.mul(c, 1n+p1)), A.mul_add(c, s, 1n+p1)), (A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(ct, k), fit_c(k, ct, c, n, p1, x, o)), Unit{}))))), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{2n}}], [Nat.mul(c, g), x, Nat.mul(c, Nat.add(n, g)), Nat.mul(c, n)], (fit_n(k, ct, c, n, p1, x, o), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), Unit{})), {==})

def kept_owed(full: Bool, +c: Nat, +n: Nat, +p1: Nat, +b: Bool, +g: Nat) -> {Tk.kept(full, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g))) == Nat.mul(c, Any.owed(full, R.Rate{n, p1}, b, g)) : Nat}:
  match full:
    case True{}:
      Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c))
    case False{}:
      {==}

# ---- What the law counts ----

def tally_as(t: Bool, +s0: G.State, +s1: G.State, +gauge: Nat) -> Nat:
  match t:
    case False{}:
      Gp.done(s0, s1, gauge)
    case True{}:
      GL.between(s0, s1, gauge)

# Crafts of the melter and the press, ticks of the mixer.
def tally(+z: C.Brew, +x: G.Live) -> Nat:
  tally_as(C.by_tick(z), GL.live_state(x), GL.live_state(G.step(x)), GL.gauge_of(x))

def counts(w: +List<Any.Haul>, +z: C.Brew, +m: G.Plant, +s: G.State) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+i, rest}:
      Nat.add(tally(z, GL.fed(m, i, s)), counts(rest, z, m, GL.after(m, i, s)))

def no_turns(r: P.Ride, +low: U32, +n1: Nat, +n3: Nat) -> {GL.turns(P.belt1(r, low, n1) <> G.Still{} <> G.Belt{G.Empty{}, M.one(), n3} <> Nil{}) == Nil{} : +List<GL.Turn>}:
  match r:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, y}:
      {==}

def one_turn(+z: C.Brew, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low: U32, +n1: Nat, +n3: Nat) -> {GL.turns(P.cells(z, a, p, turn, r, low, n1, n3)) == [GL.Turn{P.maker(z), p}] : +List<GL.Turn>}:
  %Equal.sym(+List<GL.Turn>, GL.turns(P.belt1(r, low, n1) <> G.Still{} <> G.Belt{G.Empty{}, M.one(), n3} <> Nil{}), Nil{}, no_turns(r, low, n1, n3)) : {GL.Turn{P.maker(z), p} <> _ == [GL.Turn{P.maker(z), p}] : +List<GL.Turn>}
  {==}

def tally_turns(t: Bool, +xs: +List<GL.Turn>, +ys: +List<GL.Turn>, +gauge: Nat) -> Nat:
  match t:
    case False{}:
      Gp.finished(xs, ys, gauge)
    case True{}:
      GL.worked(xs, ys, gauge)

def one_tally(z: C.Brew, +p: U32, +p2: U32) -> {tally_turns(C.by_tick(z), [GL.Turn{P.maker(z), p}], [GL.Turn{P.maker(z), p2}], P.name(z)) == P.seen(z, p, p2) : Nat}:
  match z:
    case C.Slag{}:
      A.add_zero(M.ones(U32.is_lt(p2, p)))
    case C.Oil{}:
      A.add_zero(M.ones(U32.is_lt(p2, p)))
    case C.Cryo{}:
      A.add_zero(M.ones(C.one_step(C.Cryo{}, p, p2)))

def tally_of(t: Bool, +cs: +List<G.Cell>, +o1: +List<Nat>, +l1: +List<Nat>, +c1: Nat, +w1: Bool, +ds: +List<G.Cell>, +o2: +List<Nat>, +l2: +List<Nat>, +c2: Nat, +w2: Bool, +gauge: Nat) ->
    {tally_as(t, G.State{cs, o1, l1, c1, w1, False{}}, G.State{ds, o2, l2, c2, w2, False{}}, gauge) == tally_turns(t, GL.turns(cs), GL.turns(ds), gauge) : Nat}:
  match t:
    case False{}:
      {==}
    case True{}:
      {==}

def tally_is(+z: C.Brew, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low: U32, +n1: Nat, +n3: Nat, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool, x2: P.St, +done2: +List<Nat>, +l2: Nat, +now: Nat) ->
    {tally_as(C.by_tick(z), state(z, P.St{a, p, turn, r, low, n1, n3}, done, l, clock, warm), Tk.state_of(z, x2, done2, l2, now), P.name(z)) == P.seen(z, p, Tk.progress(x2)) : Nat}:
  match x2:
    case P.St{+a2, +p2, +turn2, +r2, +low2, +m1, +m3}:
      +e1 = {one_turn(z, a, p, turn, r, low, n1, n3) : {GL.turns(P.cells(z, a, p, turn, r, low, n1, n3)) == [GL.Turn{P.maker(z), p}] : +List<GL.Turn>}}
      +e2 = {one_turn(z, a2, p2, turn2, r2, low2, m1, m3) : {GL.turns(P.cells(z, a2, p2, turn2, r2, low2, m1, m3)) == [GL.Turn{P.maker(z), p2}] : +List<GL.Turn>}}
      Equal.trans(Nat, tally_as(C.by_tick(z), state(z, P.St{a, p, turn, r, low, n1, n3}, done, l, clock, warm), Tk.state_of(z, P.St{a2, p2, turn2, r2, low2, m1, m3}, done2, l2, now), P.name(z)),
        tally_turns(C.by_tick(z), GL.turns(P.cells(z, a, p, turn, r, low, n1, n3)), GL.turns(P.cells(z, a2, p2, turn2, r2, low2, m1, m3)), P.name(z)), P.seen(z, p, p2),
        tally_of(C.by_tick(z), P.cells(z, a, p, turn, r, low, n1, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, P.cells(z, a2, p2, turn2, r2, low2, m1, m3), List.reverse.go(&2, Nat, done2, Nil{}), [l2], now, True{}, P.name(z)),
        (%Equal.sym(+List<GL.Turn>, GL.turns(P.cells(z, a, p, turn, r, low, n1, n3)), [GL.Turn{P.maker(z), p}], e1) : {tally_turns(C.by_tick(z), _, GL.turns(P.cells(z, a2, p2, turn2, r2, low2, m1, m3)), P.name(z)) == P.seen(z, p, p2) : Nat}
          (%Equal.sym(+List<GL.Turn>, GL.turns(P.cells(z, a2, p2, turn2, r2, low2, m1, m3)), [GL.Turn{P.maker(z), p2}], e2) : {tally_turns(C.by_tick(z), [GL.Turn{P.maker(z), p}], _, P.name(z)) == P.seen(z, p, p2) : Nat}
            one_tally(z, p, p2))))

# ---- One tick after another ----

# What one of the things counted is worth.
def worth(t: Bool, +ct: Nat, +k: Nat) -> Nat:
  match t:
    case False{}:
      Nat.mul(ct, k)
    case True{}:
      k

# What is done keeps up with what is asked for, but for u.
def Sells(+m: Nat, +u: Nat, +x: Nat, +base: Nat, +ticks: Nat, +n: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(ticks, x)), Nat.add(Nat.mul(n, m), u))

def Settled(+z: C.Brew, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(b), 0n}}], P.name(z)}, re))), 0n)), R.Rate{n, p1}, b, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(b), 0n}}], P.name(z)}, re))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(b), 0n}}], P.name(z)}, re))), 0n)), R.Rate{n, p1}, b, gg)))


# P.In the first tick nothing was asked for before.
def Cold(w: Bool, +d: Nat) -> Data:
  match w:
    case True{}:
      Unit
    case False{}:
      {d == 0n : Nat}

def cool_of(w: Bool, +k: Nat, +d: Nat, +x: Nat, +few: T.Le(x, Nat.mul(1n, k)), o: Cold(w, d)) -> P.Cool(w, k, Nat.add(d, x)):
  match w:
    case True{}:
      Unit{}
    case False{}:
      %Equal.sym(Nat, d, 0n, o) : T.Le(Nat.add(_, x), Nat.mul(1n, k))
      few

# The state between two ticks.
def Fit(+z: C.Brew, +o1: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +w: Bool, x: P.St, y: P.Gh, +done: +List<Nat>) -> Data:
  match x y:
    case P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +n}:
      M.Both(M.Both(U.Three(Nil{}, done, P.nap1(r, n1), n3, f0, f1), S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, f1, 0n)),
        M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), M.Both(P.Rides(o1, v, r, row, low), Cold(w, d))))


def sells_on(+m: Nat, +u: Nat, +x: Nat, +base: Nat, +ticks: Nat, +cts: Nat, +n2: Nat, +tl: Nat, +q: Nat, +o: Sells(m, u, x, Nat.add(base, x), ticks, Nat.add(cts, n2)), +le: T.Le(n2, Nat.add(tl, q))) -> Sells(m, u, x, base, 1n+ticks, Nat.add(Nat.add(tl, cts), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{5n}, T.V{4n}}}, T.Claim{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}, T.Claim{T.V{7n}, T.V{8n}}, T.Claim{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}, T.Claim{T.Plus{T.V{9n}, T.V{6n}}, T.V{11n}}, T.Claim{T.Plus{T.V{11n}, T.V{10n}}, T.V{3n}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(tl, cts), q), m), u, Nat.mul(Nat.add(cts, n2), m), Nat.mul(cts, m), Nat.mul(n2, m), Nat.mul(Nat.add(tl, q), m), Nat.mul(tl, m), Nat.mul(q, m), Nat.mul(Nat.add(tl, cts), m)], (o, (A.le_of_eq(Nat.mul(Nat.add(cts, n2), m), Nat.add(Nat.mul(cts, m), Nat.mul(n2, m)), A.add_mul(cts, n2, m)), (A.mul_le_mul_r(n2, Nat.add(tl, q), m, le), (A.le_of_eq(Nat.mul(Nat.add(tl, q), m), Nat.add(Nat.mul(tl, m), Nat.mul(q, m)), A.add_mul(tl, q, m)), (A.le_of_eq(Nat.add(Nat.mul(tl, m), Nat.mul(cts, m)), Nat.mul(Nat.add(tl, cts), m), Equal.sym(Nat, Nat.mul(Nat.add(tl, cts), m), Nat.add(Nat.mul(tl, m), Nat.mul(cts, m)), A.add_mul(tl, cts, m))), (A.le_of_eq(Nat.add(Nat.mul(Nat.add(tl, cts), m), Nat.mul(q, m)), Nat.mul(Nat.add(Nat.add(tl, cts), q), m), Equal.sym(Nat, Nat.mul(Nat.add(Nat.add(tl, cts), q), m), Nat.add(Nat.mul(Nat.add(tl, cts), m), Nat.mul(q, m)), A.add_mul(Nat.add(tl, cts), q, m))), Unit{})))))), {==})

# What the evening says, for the next tick.
def next_fit(x2: P.St, y2: P.Gh, +z: C.Brew, +w: Bool, +o1: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +lv: Nat, +base: Nat, +q: Nat, +p0: U32, +done2: +List<Nat>,
  good: P.Good(z, w, o1, v, k, E, h, g, lv, base, q, p0, x2, y2, Nil{}, done2)) -> M.Both(Fit(z, o1, v, k, E, h, g, lv, base, True{}, x2, y2, done2), T.Le(Tk.did(y2), Nat.add(P.seen(z, p0, Tk.progress(x2)), q))):
  match x2 y2:
    case P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, 0n, +f1, +n}:
      (three, (st, ((both, did), (rid, cool)))) = good
      (((three, st), (both, (rid, Unit{}))), did)
    case P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, 1n++f0, +f1, +n}:
      (three, others) = good
      Empty.absurd(M.Both(Fit(z, o1, v, k, E, h, g, lv, base, True{}, P.St{a, p, turn, r, low, n1, n3}, P.Gh{left, d, row, 1n+f0, f1, n}, done2), T.Le(n, Nat.add(P.seen(z, p0, p), q))),
        A.zero_succ(f0, T.first({0n == 1n+f0 : Nat}, {0n == f1 : Nat}, Tk.none_three(done2, P.nap1(r, n1), n3, 1n+f0, f1, three))))

def morning(x2: P.St, y2: P.Gh, +z: C.Brew, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low: U32, +n1: Nat, +n3: Nat, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool, +lv: Nat, +done2: +List<Nat>, +now: Nat, +re: G.After, +ere: {G.After{Tk.state_of(z, x2, done2, lv, now), 0n} == re : G.After},
  +fit: M.Both(Fit(z, o1, v, k, E, h, Nat.mul(c, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), lv, Nat.add(base, x), True{}, x2, y2, done2), T.Le(Tk.did(y2), Nat.add(P.seen(z, p, Tk.progress(x2)), q))),
  +hs: Settled(z, ws, s, f3, al, o1, gp, v, k, E, h, rt, c, n, p1, x, b, gg, rest, G.After{Tk.state_of(z, x2, done2, lv, now), 0n}), then: @+x2:P.St -> @+y2:P.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+low:T.Le(gg, p1) -> @+fit:Fit(z, o1, v, k, E, h, Nat.mul(c, gg), l, base, True{}, x2, y2, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, state(z, x2, done, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sells(worth(C.by_tick(z), C.span(z), k), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k)), x, base, Any.ticks(rest), Nat.add(counts(rest, z, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, state(z, x2, done, l, clock, True{})), Tk.did(y2)))) -> Sells(worth(C.by_tick(z), C.span(z), k), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k)), x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(tally_as(C.by_tick(z), state(z, P.St{a, p, turn, r, low, n1, n3}, done, l, clock, warm), GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(b), 0n}}], P.name(z)}, re)), P.name(z)), counts(rest, z, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(b), 0n}}], P.name(z)}, re)))), q)):
  match x2 y2:
    case P.St{+a2, +p2, +turn2, +r2, +low2, +m1, +m3} P.Gh{+left, +d, +row, +f0, +f1, +n2}:
      +x3 = {P.St{a2, p2, turn2, r2, low2, m1, m3} : P.St}
      +y3 = {P.Gh{left, d, row, f0, f1, n2} : P.Gh}
      +sn = {state(z, x3, done2, lv, now, True{}) : G.State}
      %ere : Sells(worth(C.by_tick(z), C.span(z), k), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k)), x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(tally_as(C.by_tick(z), state(z, P.St{a, p, turn, r, low, n1, n3}, done, l, clock, warm), GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(b), 0n}}], P.name(z)}, _)), P.name(z)), counts(rest, z, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(b), 0n}}], P.name(z)}, _)))), q))
      %Equal.sym(Nat, tally_as(C.by_tick(z), state(z, P.St{a, p, turn, r, low, n1, n3}, done, l, clock, warm), sn, P.name(z)), P.seen(z, p, p2), tally_is(z, a, p, turn, r, low, n1, n3, done, l, clock, warm, x3, done2, lv, now)) : Sells(worth(C.by_tick(z), C.span(z), k), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k)), x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(_, counts(rest, z, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, sn)), q))
      sells_on(worth(C.by_tick(z), C.span(z), k), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k)), x, base, Any.ticks(rest), counts(rest, z, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, sn), n2, P.seen(z, p, p2), q,
        then(x3, y3, lv, now, done2, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), Nat.add(base, x),
          M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, sn), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), hs),
          T.first(Fit(z, o1, v, k, E, h, Nat.mul(c, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), lv, Nat.add(base, x), True{}, x3, y3, done2), T.Le(n2, Nat.add(P.seen(z, p, p2), q)), fit),
          M.right(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, sn), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), hs)),
        T.second(Fit(z, o1, v, k, E, h, Nat.mul(c, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), lv, Nat.add(base, x), True{}, x3, y3, done2), T.Le(n2, Nat.add(P.seen(z, p, p2), q)), fit))

def evening(+z: C.Brew, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low: U32, +n1: Nat, +n3: Nat, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool, +now: Nat, +re: G.After,
  ev: Tk.Evening(z, warm, o1, v, k, E, h, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, gg)), Nat.add(base, x), q, p, now, re), hs: Settled(z, ws, s, f3, al, o1, gp, v, k, E, h, rt, c, n, p1, x, b, gg, rest, re), then: @+x2:P.St -> @+y2:P.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+low:T.Le(gg, p1) -> @+fit:Fit(z, o1, v, k, E, h, Nat.mul(c, gg), l, base, True{}, x2, y2, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, state(z, x2, done, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sells(worth(C.by_tick(z), C.span(z), k), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k)), x, base, Any.ticks(rest), Nat.add(counts(rest, z, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, state(z, x2, done, l, clock, True{})), Tk.did(y2)))) -> Sells(worth(C.by_tick(z), C.span(z), k), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k)), x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(tally_as(C.by_tick(z), state(z, P.St{a, p, turn, r, low, n1, n3}, done, l, clock, warm), GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(b), 0n}}], P.name(z)}, re)), P.name(z)), counts(rest, z, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(b), 0n}}], P.name(z)}, re)))), q)):
  (+lv, q1) = ev
  (+x2, q2) = q1
  (+y2, q3) = q2
  (+done2, q4) = q3
  (+its, good) = q4
  morning(x2, y2, z, ws, s, f3, al, o1, gp, v, k, E, h, rt, c, n, p1, x, b, gg, rest, base, q, a, p, turn, r, low, n1, n3, done, l, clock, warm, lv, done2, now, re, Equal.sym(G.After, re, G.After{Tk.state_of(z, x2, done2, lv, now), 0n}, its),
    next_fit(x2, y2, z, warm, o1, v, k, E, h, Nat.mul(c, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), lv, Nat.add(base, x), q, p, done2,
      (%kept_owed(Nat.is_le(5n, lv), c, n, p1, b, gg) : P.Good(z, warm, o1, v, k, E, h, _, lv, Nat.add(base, x), q, p, x2, y2, Nil{}, done2)
        good)),
    (%its : Settled(z, ws, s, f3, al, o1, gp, v, k, E, h, rt, c, n, p1, x, b, gg, rest, _); hs), then)

def idle_cap(a: Nat, +f0: Nat, +k: Nat, +ct: Nat, +E: Nat, +h: Nat, +d: Nat, +o: {0n == f0 : Nat}, cap: S.Cap(a, f0, k, ct, E, h, d)) -> S.Cap(a, 0n, k, ct, E, h, d):
  %Equal.sym(Nat, 0n, f0, o) : S.Cap(a, _, k, ct, E, h, d)
  cap

def cap_of(+k: Nat, +ct: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, st: S.Stock(k, ct, E, h, g, l, a, left, d, row, f0, f1, 0n)) -> S.Cap(a, f0, k, ct, E, h, d):
  (x, (cap, more)) = st
  cap

def ends(t: Bool, +a: Nat, +k: Nat, +ct: Nat, +E: Nat, +h: Nat, +base: Nat, +left: Nat, +d: Nat, +n: Nat, +cap: S.Cap(a, 0n, k, ct, E, h, d), o: P.owes(t, k, ct, base, left, d, n)) ->
    T.Le(base, Nat.add(Nat.mul(n, worth(t, ct, k)), Nat.add(Nat.mul(3n, Nat.mul(ct, k)), Nat.mul(E, k)))):
  match t:
    case False{}:
      S.paid_end(a, k, ct, E, h, base, left, d, n, cap, o)
    case True{}:
      S.spent_end(a, k, ct, E, h, base, d, n, cap, o)

def stop(+z: C.Brew, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +l: Nat, +base: Nat, +w: Bool, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, +q: Nat, +done: +List<Nat>, fit: Fit(z, o1, v, k, E, h, g, l, base, w, P.St{a, p, turn, r, low, n1, n3}, P.Gh{left, d, row, f0, f1, q}, done)) -> Sells(worth(C.by_tick(z), C.span(z), k), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k)), x, base, 0n, q):
  ((three, st), ((ow, wound), rest)) = fit
  %Equal.sym(Nat, Nat.add(base, 0n), base, A.add_zero(base)) : T.Le(_, Nat.add(Nat.mul(q, worth(C.by_tick(z), C.span(z), k)), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k))))
  ends(C.by_tick(z), a, k, C.span(z), E, h, base, left, d, q, idle_cap(a, f0, k, C.span(z), E, h, d, T.first({0n == f0 : Nat}, {0n == f1 : Nat}, Tk.none_three(done, P.nap1(r, n1), n3, f0, f1, three)), cap_of(k, C.span(z), E, h, g, l, a, left, d, row, f0, f1, st)), ow)

def day(+z: C.Brew, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +i: Any.Haul, +rest: +List<Any.Haul>, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, +q: Nat, +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +fits: Fits(k, C.span(z), c, n, p1, x), +low1: T.Le(gg, p1),
  fit: Fit(z, o1, v, k, E, h, Nat.mul(c, gg), l, base, warm, P.St{a, p, turn, r, low, n1, n3}, P.Gh{left, d, row, f0, f1, q}, done), +hs: M.Yes(Any.settles(GL.seen(Con{i, rest}, 0n, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, state(z, P.St{a, p, turn, r, low, n1, n3}, done, l, clock, warm)), R.Rate{n, p1}, gg)), then: @+x2:P.St -> @+y2:P.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+low:T.Le(gg, p1) -> @+fit:Fit(z, o1, v, k, E, h, Nat.mul(c, gg), l, base, True{}, x2, y2, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, state(z, x2, done, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sells(worth(C.by_tick(z), C.span(z), k), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k)), x, base, Any.ticks(rest), Nat.add(counts(rest, z, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, state(z, x2, done, l, clock, True{})), Tk.did(y2)))) ->
    Sells(worth(C.by_tick(z), C.span(z), k), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k)), x, base, Any.ticks(Con{i, rest}), Nat.add(counts(Con{i, rest}, z, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, state(z, P.St{a, p, turn, r, low, n1, n3}, done, l, clock, warm)), q)):
  ((three, st), ((ow, wound), (rid, cold))) = fit
  evening(z, ws, s, f3, al, o1, gp, v, k, E, h, rt, c, n, p1, x, Any.head_bool(Any.brings_of(i)), gg, rest, base, q, a, p, turn, r, low, n1, n3, done, l, clock, warm, B.later(clock), G.tick(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}], P.name(z)}, G.State{P.cells(z, a, p, turn, r, low, n1, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}),
    Tk.tick_ok(Any.head_bool(Any.brings_of(i)), clock, warm, P.name(z), z, ws, s, f3, al, o1, gp, v, k, E, h, Nat.mul(c, gg), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, Any.head_bool(Any.brings_of(i)), gg)), x, l, base, a, p, turn, r, low, n1, n3, left, d, row, f0, f1, q, done, gear, sz,
      fit_x(k, C.span(z), c, n, p1, x, fits), owed_most(k, C.span(z), c, n, p1, x, gg, fits, low1), owing(Any.head_bool(Any.brings_of(i)), k, C.span(z), c, n, p1, x, gg, fits), three, st, ow, wound, rid, cool_of(warm, k, d, x, fit_x(k, C.span(z), c, n, p1, x, fits), cold)),
    (%Equal.sym(Bool, Any.head_bool(Any.brings_of(i)), Any.nth_bool(Any.brings_of(i), 0n), Any.head_bool_nth(Any.brings_of(i))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}], P.name(z)}, G.tick(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}], P.name(z)}, G.State{P.cells(z, a, p, turn, r, low, n1, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}], P.name(z)}, G.tick(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}], P.name(z)}, G.State{P.cells(z, a, p, turn, r, low, n1, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}], P.name(z)}, G.tick(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}], P.name(z)}, G.State{P.cells(z, a, p, turn, r, low, n1, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg)))
      hs), then)

# For all arrivals: whatever comes, as long as less than one item is owed.
def runs(w: +List<Any.Haul>, x2: P.St, y2: P.Gh, +z: C.Brew, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +fits: Fits(k, C.span(z), c, n, p1, x), +low1: T.Le(gg, p1),
  +fit: Fit(z, o1, v, k, E, h, Nat.mul(c, gg), l, base, warm, x2, y2, done), +hs: M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, state(z, x2, done, l, clock, warm)), R.Rate{n, p1}, gg))) ->
    Sells(worth(C.by_tick(z), C.span(z), k), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), k)), Nat.mul(E, k)), x, base, Any.ticks(w), Nat.add(counts(w, z, G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, rt}], P.name(z)}, state(z, x2, done, l, clock, warm)), Tk.did(y2))):
  match w x2 y2:
    case Nil{} P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +q}:
      stop(z, ws, s, f3, al, o1, gp, v, k, E, h, rt, c, n, p1, x, Nat.mul(c, gg), l, base, warm, a, p, turn, r, low, n1, n3, left, d, row, f0, f1, q, done, fit)
    case Con{+i, +rest} P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +q}:
      day(z, ws, s, f3, al, o1, gp, v, k, E, h, rt, c, n, p1, x, i, rest, a, p, turn, r, low, n1, n3, left, d, row, f0, f1, q, l, clock, warm, done, gg, base, gear, sz, fits, low1, fit, hs,
        +x3 => +y3 => +l3 => +clock3 => +done3 => +gg3 => +base3 => +low3 => +fit3 => +hs3 => runs(rest, x3, y3, z, ws, s, f3, al, o1, gp, v, k, E, h, rt, c, n, p1, x, l3, clock3, True{}, done3, gg3, base3, gear, sz, fits, low3, fit3, hs3))
