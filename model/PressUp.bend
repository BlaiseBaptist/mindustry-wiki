import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./AnySupply.bend as Any
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PressClock.bend as C
import ./PressOrder.bend as O
import ./PressSums.bend as S
import ./PressOne.bend as P
import ./PressTick.bend as Tk
import ./PressAny.bend as An
import ./PressMade.bend as Md
import ./Ports.bend as Po
import ./ThreeFeed.bend as Fe
import ./GenUp.bend as Up
import ./PressTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# The plant of the 3x2 for one graphite press keeps up at every rate up to 2/3 a second,
# for all arrivals that keep the guarantee. Written by
# explore/graphite/proof/pre.py from up.src.




# ---- The first state is good ----

def gear_of(+o1: U32, +gp: U32, +v: Nat, +s: U32, h: Fe.Belt(o1, gp, s, v, 12n, 28n)) -> P.Gear(s, o1, gp, v):
  (speed, (wide, more)) = h
  (speed, wide)

def good_start(+t: M.Timing, +o1: U32, +v: Nat, +k: Nat, +c: Nat) -> P.Good(t, o1, v, k, Nat.mul(c, 0n), 0n, 0n, 0n, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, P.Gh{90n, 0n, 0n, 29n, 0n, 0n, 0n, 0n}, Nil{}, [4n, 3n, 2n, 1n, 0n]):
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : P.Good(t, o1, v, k, _, 0n, 0n, 0n, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, P.Gh{90n, 0n, 0n, 29n, 0n, 0n, 0n, 0n}, Nil{}, [4n, 3n, 2n, 1n, 0n])
  ((({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, ({==}, (Unit{}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{}))))))))))), ((S.stock_start(k), (S.paid_start(k), C.wound_start(t))), (({==}, Unit{}), Unit{})))

# ---- The sizes ----

# rn / (1 + rp) graphite a second is asked for, gn / (1 + gd) coal a second is
# guaranteed. p is 1 + rp and q is 1 + gd.

def turn(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  %A.mul_assoc(a, b, c) : {_ == Nat.mul(b, Nat.mul(a, c)) : Nat}
  %A.mul_comm(b, a) : {Nat.mul(_, c) == Nat.mul(b, Nat.mul(a, c)) : Nat}
  A.mul_assoc(b, a, c)

def three_q(+rn: Nat, +q: Nat) -> {Nat.mul(Nat.mul(rn, 3n), q) == Nat.mul(3n, Nat.mul(rn, q)) : Nat}:
  %A.mul_comm(3n, rn) : {Nat.mul(_, q) == Nat.mul(3n, Nat.mul(rn, q)) : Nat}
  A.mul_assoc(3n, rn, q)

def fits_work(+rn: Nat, +p: Nat, +q: Nat, +top: T.Le(Nat.mul(rn, 3n), Nat.mul(2n, p))) -> T.Le(Nat.mul(6n, Nat.mul(rn, q)), Nat.mul(1n, Nat.mul(4n, Nat.mul(p, q)))):
  +h = {A.mul_le_mul_r(Nat.mul(rn, 3n), Nat.mul(2n, p), q, top) : T.Le(Nat.mul(Nat.mul(rn, 3n), q), Nat.mul(Nat.mul(2n, p), q))}
  +a = {A.le_of_eq(Nat.mul(3n, Nat.mul(rn, q)), Nat.mul(Nat.mul(rn, 3n), q), Equal.sym(Nat, Nat.mul(Nat.mul(rn, 3n), q), Nat.mul(3n, Nat.mul(rn, q)), three_q(rn, q))) : T.Le(Nat.mul(3n, Nat.mul(rn, q)), Nat.mul(Nat.mul(rn, 3n), q))}
  +b = {A.le_of_eq(Nat.mul(Nat.mul(2n, p), q), Nat.mul(2n, Nat.mul(p, q)), A.mul_assoc(2n, p, q)) : T.Le(Nat.mul(Nat.mul(2n, p), q), Nat.mul(2n, Nat.mul(p, q)))}
  T.lin(T.Claim{T.Times{6n, T.V{0n}}, T.Times{1n, T.Times{4n, T.V{1n}}}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.Times{3n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{3n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{1n}}}], [Nat.mul(rn, q), Nat.mul(p, q), Nat.mul(Nat.mul(rn, 3n), q), Nat.mul(Nat.mul(2n, p), q)], (h, (h, (a, (a, (b, (b, Unit{})))))), {==})

def fits_coal(+rn: Nat, +gn: Nat, +p: Nat, +q: Nat, +en: T.Le(Nat.mul(Nat.mul(2n, rn), q), Nat.mul(gn, p))) -> T.Le(Nat.mul(6n, Nat.mul(rn, q)), Nat.mul(Nat.mul(3n, p), gn)):
  +a = {A.le_of_eq(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(Nat.mul(2n, rn), q), Equal.sym(Nat, Nat.mul(Nat.mul(2n, rn), q), Nat.mul(2n, Nat.mul(rn, q)), A.mul_assoc(2n, rn, q))) : T.Le(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(Nat.mul(2n, rn), q))}
  +b = {A.le_of_eq(Nat.mul(gn, p), Nat.mul(p, gn), A.mul_comm(gn, p)) : T.Le(Nat.mul(gn, p), Nat.mul(p, gn))}
  +e = {A.le_of_eq(Nat.mul(3n, Nat.mul(p, gn)), Nat.mul(Nat.mul(3n, p), gn), Equal.sym(Nat, Nat.mul(Nat.mul(3n, p), gn), Nat.mul(3n, Nat.mul(p, gn)), A.mul_assoc(3n, p, gn))) : T.Le(Nat.mul(3n, Nat.mul(p, gn)), Nat.mul(Nat.mul(3n, p), gn))}
  T.lin(T.Claim{T.Times{6n, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.Times{3n, T.V{4n}}, T.V{1n}}], [Nat.mul(rn, q), Nat.mul(Nat.mul(3n, p), gn), Nat.mul(Nat.mul(2n, rn), q), Nat.mul(gn, p), Nat.mul(p, gn)], (en, (en, (en, (a, (a, (a, (b, (b, (b, (e, Unit{})))))))))), {==})

def coal_is(+p: Nat, +q: Nat) -> {Nat.mul(Nat.mul(3n, p), Nat.mul(60n, q)) == Nat.mul(45n, Nat.mul(1n, Nat.mul(4n, Nat.mul(p, q)))) : Nat}:
  +w = {Nat.mul(p, q) : Nat}
  Equal.trans(Nat, Nat.mul(Nat.mul(3n, p), Nat.mul(60n, q)), Nat.mul(3n, Nat.mul(60n, w)), Nat.mul(45n, Nat.mul(1n, Nat.mul(4n, w))),
    Equal.trans(Nat, Nat.mul(Nat.mul(3n, p), Nat.mul(60n, q)), Nat.mul(3n, Nat.mul(p, Nat.mul(60n, q))), Nat.mul(3n, Nat.mul(60n, w)), A.mul_assoc(3n, p, Nat.mul(60n, q)),
      Equal.cong(Nat, Nat, z => Nat.mul(3n, z), Nat.mul(p, Nat.mul(60n, q)), Nat.mul(60n, w), turn(p, 60n, q))),
    A.le_antisym(Nat.mul(3n, Nat.mul(60n, w)), Nat.mul(45n, Nat.mul(1n, Nat.mul(4n, w))), T.lin(T.Claim{T.Times{3n, T.Times{60n, T.V{0n}}}, T.Times{45n, T.Times{1n, T.Times{4n, T.V{0n}}}}}, [], [w], Unit{}, {==}), T.lin(T.Claim{T.Times{45n, T.Times{1n, T.Times{4n, T.V{0n}}}}, T.Times{3n, T.Times{60n, T.V{0n}}}}, [], [w], Unit{}, {==})))

# ---- P.Out of the units ----


def deep(+a: Nat, +m: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(m, Nat.mul(b, c))) == Nat.mul(m, Nat.mul(Nat.mul(b, a), c)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(m, Nat.mul(b, c))), Nat.mul(m, Nat.mul(a, Nat.mul(b, c))), Nat.mul(m, Nat.mul(Nat.mul(b, a), c)), turn(a, m, Nat.mul(b, c)),
    Equal.cong(Nat, Nat, z => Nat.mul(m, z), Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(b, a), c),
      Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(b, Nat.mul(a, c)), Nat.mul(Nat.mul(b, a), c), turn(a, b, c),
        Equal.sym(Nat, Nat.mul(Nat.mul(b, a), c), Nat.mul(b, Nat.mul(a, c)), A.mul_assoc(b, a, c)))))

def six_off(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +q: Nat, +h: An.Sells(Nat.mul(4n, Nat.mul(p, q)), Nat.mul(6n, Nat.mul(rn, q)), 0n, ti, so)) -> T.Le(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(240n, Nat.mul(p, q)))):
  +a = {A.le_of_eq(Nat.mul(6n, Nat.mul(Nat.mul(rn, ti), q)), Nat.mul(ti, Nat.mul(6n, Nat.mul(rn, q))), Equal.sym(Nat, Nat.mul(ti, Nat.mul(6n, Nat.mul(rn, q))), Nat.mul(6n, Nat.mul(Nat.mul(rn, ti), q)), deep(ti, 6n, rn, q))) : T.Le(Nat.mul(6n, Nat.mul(Nat.mul(rn, ti), q)), Nat.mul(ti, Nat.mul(6n, Nat.mul(rn, q))))}
  +b = {A.mul_le_mul_l(90n, Nat.mul(so, Nat.mul(4n, Nat.mul(p, q))), Nat.mul(4n, Nat.mul(Nat.mul(p, so), q)), A.le_of_eq(Nat.mul(so, Nat.mul(4n, Nat.mul(p, q))), Nat.mul(4n, Nat.mul(Nat.mul(p, so), q)), deep(so, 4n, p, q))) : T.Le(Nat.mul(90n, Nat.mul(so, Nat.mul(4n, Nat.mul(p, q)))), Nat.mul(90n, Nat.mul(4n, Nat.mul(Nat.mul(p, so), q))))}
  R.le_mul_cancel(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(240n, Nat.mul(p, q))), 5n,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{0n}, T.V{2n}}, T.Plus{T.Times{90n, T.V{3n}}, T.Times{360n, T.Times{4n, T.V{4n}}}}}, T.Claim{T.Times{6n, T.V{5n}}, T.V{2n}}, T.Claim{T.Times{90n, T.V{3n}}, T.Times{90n, T.Times{4n, T.V{6n}}}}, T.Claim{T.V{0n}, T.Times{6n, T.V{5n}}}, T.Claim{T.Times{6n, T.Plus{T.Times{60n, T.V{6n}}, T.Times{240n, T.V{4n}}}}, T.V{1n}}], [Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 6n), Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(240n, Nat.mul(p, q))), 6n), Nat.mul(ti, Nat.mul(6n, Nat.mul(rn, q))), Nat.mul(so, Nat.mul(4n, Nat.mul(p, q))), Nat.mul(p, q), Nat.mul(Nat.mul(rn, ti), q), Nat.mul(Nat.mul(p, so), q)], (h, (a, (b, (A.le_of_eq(Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 6n), Nat.mul(6n, Nat.mul(Nat.mul(rn, ti), q)), A.mul_comm(Nat.mul(Nat.mul(rn, ti), q), 6n)), (A.le_of_eq(Nat.mul(6n, Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(240n, Nat.mul(p, q)))), Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(240n, Nat.mul(p, q))), 6n), A.mul_comm(6n, Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(240n, Nat.mul(p, q))))), Unit{}))))), {==}))

def mid_is(+so: Nat, +p: Nat, +q: Nat) -> {Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(240n, Nat.mul(p, q))) == Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(p, so)), Nat.mul(240n, p)), q) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(p, so)), Nat.mul(240n, p)), q), Nat.add(Nat.mul(Nat.mul(60n, Nat.mul(p, so)), q), Nat.mul(Nat.mul(240n, p), q)), A.add_mul(Nat.mul(60n, Nat.mul(p, so)), Nat.mul(240n, p), q)) : {Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(240n, Nat.mul(p, q))) == _ : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, Nat.mul(p, so)), q), Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), A.mul_assoc(60n, Nat.mul(p, so), q)) : {Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(240n, Nat.mul(p, q))) == Nat.add(_, Nat.mul(Nat.mul(240n, p), q)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(240n, p), q), Nat.mul(240n, Nat.mul(p, q)), A.mul_assoc(240n, p, q)) : {Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(240n, Nat.mul(p, q))) == Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), _) : Nat}
  {==}

def plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: An.Sells(Nat.mul(4n, Nat.mul(p, 1n+gd)), Nat.mul(6n, Nat.mul(rn, 1n+gd)), 0n, ti, so)) ->
    T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(240n, p))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, Nat.mul(p, so)), A.mul_assoc(60n, p, so)) : T.Le(Nat.mul(rn, ti), Nat.add(_, Nat.mul(240n, p)))
  R.le_mul_cancel(Nat.mul(rn, ti), Nat.add(Nat.mul(60n, Nat.mul(p, so)), Nat.mul(240n, p)), gd, (%mid_is(so, p, 1n+gd) : T.Le(Nat.mul(Nat.mul(rn, ti), 1n+gd), _)
    six_off(rn, ti, so, p, 1n+gd, h)))

# ---- For all arrivals ----

def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +t: M.Timing, +o: P.Order2, +s: U32, +n: Nat, +d: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn())) -> M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{gn, gd}), GL.seen(w, 0n, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()), Any.settles(GL.seen(w, 0n, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n), {==}, fair(0n))

def keeps_up(+t: M.Timing, +o: P.Order2, +s: U32, +o1: U32, +gp: U32, +v: Nat, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +gear: P.Gear(s, o1, gp, v),
  +top: T.Le(Nat.mul(rn, 3n), Nat.mul(2n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~(y => G.report(y)), R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()):
  (Nat.mul(240n, 1n+rp), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~(y => G.report(y)), w, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()))), Nat.mul(240n, 1n+rp)),
      plain(rn, Any.ticks(w), Nat.add(GL.gained(~(y => G.report(y)), w, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()), 0n), 1n+rp, gd,
        An.runs(w, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, P.Gh{90n, 0n, 0n, 29n, 0n, 0n, 0n, 0n}, t, o, s, Some{1n}, True{}, o1, gp, v, Nat.mul(4n, Nat.mul(1n+rp, 1n+gd)), R.per_tick(R.Rate{n, d}), 0n,
          Nat.mul(3n, 1n+rp), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(6n, Nat.mul(rn, 1n+gd)), 0n, 0n, False{}, [4n, 3n, 2n, 1n, 0n], 0n, 0n, 0n, gear,
          (fits_work(rn, 1n+rp, 1n+gd, top), (fits_coal(rn, gn, 1n+rp, 1n+gd, en), coal_is(1n+rp, 1n+gd))), A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), good_start(t, o1, v, Nat.mul(4n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(3n, 1n+rp)), settled(gn, gd, w, t, o, s, n, d, fair)))))
