import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./AnySupply.bend as Any
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PlastClock.bend as C
import ./PressOrder.bend as O
import ./PlastSums.bend as S
import ./PlastOne.bend as P
import ./PlastTick.bend as Tk
import ./PlastAny.bend as An
import ./PlastMade.bend as Md
import ./Ports.bend as Po
import ./ThreeFeed.bend as Fe
import ./GenUp.bend as Up
import ./PlastTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# The plant of the 2x4 for one plastanium compressor keeps up at every rate up to 1 a second,
# for all arrivals that keep the guarantee. Written by
# explore/plast/proof/pre.py from up.src.




# ---- The first state is good ----

def gear_of(+o1: U32, +gp: U32, +v: Nat, +s: U32, h: Fe.Belt(o1, gp, s, v, 12n, 28n)) -> P.Gear(s, o1, gp, v):
  (speed, (wide, more)) = h
  (speed, wide)

def good_start(+t: M.Timing, +o1: U32, +v: Nat, +k: Nat, +c: Nat) -> P.Good(t, o1, v, k, False{}, 0n, 0, Nat.mul(c, 0n), 0n, 0n, 0n, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, P.Gh{60n, 0n, 0n, 29n, 0n, 0n, 0n, 0n}, Nil{}, [5n, 4n, 2n, 1n, 0n]):
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : P.Good(t, o1, v, k, False{}, 0n, 0, _, 0n, 0n, 0n, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, P.Gh{60n, 0n, 0n, 29n, 0n, 0n, 0n, 0n}, Nil{}, [5n, 4n, 2n, 1n, 0n])
  ((({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, ({==}, (Unit{}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{}))))))))))), ((S.stock_start(k), (S.pay_start(t, k, False{}), C.wound_start(t))), (({==}, Unit{}), Unit{})))

# ---- The sizes ----

# rn / (1 + rp) plastanium a second is asked for, gn / (1 + gd) titanium a second is
# guaranteed. p is 1 + rp and q is 1 + gd.

def turn(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  %A.mul_assoc(a, b, c) : {_ == Nat.mul(b, Nat.mul(a, c)) : Nat}
  %A.mul_comm(b, a) : {Nat.mul(_, c) == Nat.mul(b, Nat.mul(a, c)) : Nat}
  A.mul_assoc(b, a, c)

def under_one(+rn: Nat, +p: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, p))) -> T.Le(rn, p):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{2n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.V{2n}}], [rn, p, Nat.mul(rn, 1n)], (top, (A.le_of_eq(Nat.mul(1n, rn), Nat.mul(rn, 1n), A.mul_comm(1n, rn)), Unit{})), {==})

def fits_work(+rn: Nat, +p: Nat, +q: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, p))) -> T.Le(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(1n, Nat.mul(2n, Nat.mul(p, q)))):
  T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{1n, T.Times{2n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(rn, q), Nat.mul(p, q)], (A.mul_le_mul_r(rn, p, q, under_one(rn, p, top)), (A.mul_le_mul_r(rn, p, q, under_one(rn, p, top)), Unit{})), {==})

def fits_metal(+rn: Nat, +gn: Nat, +p: Nat, +q: Nat, +en: T.Le(Nat.mul(Nat.mul(2n, rn), q), Nat.mul(gn, p))) -> T.Le(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(p, gn)):
  T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.mul(rn, q), Nat.mul(p, gn), Nat.mul(Nat.mul(2n, rn), q), Nat.mul(gn, p)], (en, (A.le_of_eq(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(Nat.mul(2n, rn), q), Equal.sym(Nat, Nat.mul(Nat.mul(2n, rn), q), Nat.mul(2n, Nat.mul(rn, q)), A.mul_assoc(2n, rn, q))), (A.le_of_eq(Nat.mul(gn, p), Nat.mul(p, gn), A.mul_comm(gn, p)), Unit{}))), {==})

def metal_is(+p: Nat, +q: Nat) -> {Nat.mul(p, Nat.mul(60n, q)) == Nat.mul(30n, Nat.mul(1n, Nat.mul(2n, Nat.mul(p, q)))) : Nat}:
  +w = {Nat.mul(p, q) : Nat}
  Equal.trans(Nat, Nat.mul(p, Nat.mul(60n, q)), Nat.mul(60n, w), Nat.mul(30n, Nat.mul(1n, Nat.mul(2n, w))), turn(p, 60n, q),
    A.le_antisym(Nat.mul(60n, w), Nat.mul(30n, Nat.mul(1n, Nat.mul(2n, w))), T.lin(T.Claim{T.Times{60n, T.V{0n}}, T.Times{30n, T.Times{1n, T.Times{2n, T.V{0n}}}}}, [], [w], Unit{}, {==}), T.lin(T.Claim{T.Times{30n, T.Times{1n, T.Times{2n, T.V{0n}}}}, T.Times{60n, T.V{0n}}}, [], [w], Unit{}, {==})))

# ---- P.Out of the units ----


def deep(+a: Nat, +m: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(m, Nat.mul(b, c))) == Nat.mul(m, Nat.mul(Nat.mul(b, a), c)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(m, Nat.mul(b, c))), Nat.mul(m, Nat.mul(a, Nat.mul(b, c))), Nat.mul(m, Nat.mul(Nat.mul(b, a), c)), turn(a, m, Nat.mul(b, c)),
    Equal.cong(Nat, Nat, z => Nat.mul(m, z), Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(b, a), c),
      Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(b, Nat.mul(a, c)), Nat.mul(Nat.mul(b, a), c), turn(a, b, c),
        Equal.sym(Nat, Nat.mul(Nat.mul(b, a), c), Nat.mul(b, Nat.mul(a, c)), A.mul_assoc(b, a, c)))))

def asked_is(+rn: Nat, +ti: Nat, +q: Nat) -> T.Le(Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q)))):
  A.le_of_eq(Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Equal.sym(Nat, Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), deep(ti, 2n, rn, q)))

def made_is(+so: Nat, +p: Nat, +q: Nat) -> T.Le(Nat.mul(so, Nat.mul(2n, Nat.mul(p, q))), Nat.mul(2n, Nat.mul(Nat.mul(p, so), q))):
  A.le_of_eq(Nat.mul(so, Nat.mul(2n, Nat.mul(p, q))), Nat.mul(2n, Nat.mul(Nat.mul(p, so), q)), deep(so, 2n, p, q))

# e plastanium of m ticks each, and c ticks more: what a time off is, with q or without.
def two_off(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +q: Nat, +m: Nat, +c: Nat, +h: T.Le(Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), Nat.add(Nat.mul(2n, Nat.mul(m, Nat.mul(Nat.mul(p, so), q))), Nat.mul(2n, Nat.mul(c, Nat.mul(p, q)))))) -> T.Le(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), Nat.mul(c, Nat.mul(p, q)))):
  R.le_mul_cancel(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), Nat.mul(c, Nat.mul(p, q))), 1n,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Times{2n, T.V{2n}}, T.Plus{T.Times{2n, T.V{3n}}, T.Times{2n, T.V{4n}}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{2n}}}, T.Claim{T.Times{2n, T.Plus{T.V{3n}, T.V{4n}}}, T.V{1n}}], [Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 2n), Nat.mul(Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), Nat.mul(c, Nat.mul(p, q))), 2n), Nat.mul(Nat.mul(rn, ti), q), Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), Nat.mul(c, Nat.mul(p, q))], (h, (A.le_of_eq(Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 2n), Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), A.mul_comm(Nat.mul(Nat.mul(rn, ti), q), 2n)), (A.le_of_eq(Nat.mul(2n, Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), Nat.mul(c, Nat.mul(p, q)))), Nat.mul(Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), Nat.mul(c, Nat.mul(p, q))), 2n), A.mul_comm(2n, Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), Nat.mul(c, Nat.mul(p, q))))), Unit{}))), {==}))

def mid_is(+so: Nat, +p: Nat, +q: Nat, +m: Nat, +c: Nat) -> {Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), Nat.mul(c, Nat.mul(p, q))) == Nat.mul(Nat.add(Nat.mul(m, Nat.mul(p, so)), Nat.mul(c, p)), q) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(m, Nat.mul(p, so)), Nat.mul(c, p)), q), Nat.add(Nat.mul(Nat.mul(m, Nat.mul(p, so)), q), Nat.mul(Nat.mul(c, p), q)), A.add_mul(Nat.mul(m, Nat.mul(p, so)), Nat.mul(c, p), q)) : {Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), Nat.mul(c, Nat.mul(p, q))) == _ : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(m, Nat.mul(p, so)), q), Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), A.mul_assoc(m, Nat.mul(p, so), q)) : {Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), Nat.mul(c, Nat.mul(p, q))) == Nat.add(_, Nat.mul(Nat.mul(c, p), q)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(c, p), q), Nat.mul(c, Nat.mul(p, q)), A.mul_assoc(c, p, q)) : {Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), Nat.mul(c, Nat.mul(p, q))) == Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), q)), _) : Nat}
  {==}

def plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +m: Nat, +c: Nat, +h: T.Le(Nat.mul(Nat.mul(rn, ti), 1n+gd), Nat.add(Nat.mul(m, Nat.mul(Nat.mul(p, so), 1n+gd)), Nat.mul(c, Nat.mul(p, 1n+gd))))) -> T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(m, Nat.mul(p, so)), Nat.mul(c, p))):
  R.le_mul_cancel(Nat.mul(rn, ti), Nat.add(Nat.mul(m, Nat.mul(p, so)), Nat.mul(c, p)), gd, (%mid_is(so, p, 1n+gd, m, c) : T.Le(Nat.mul(Nat.mul(rn, ti), 1n+gd), _)
    h))

def sold_plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: An.Sells(Nat.mul(2n, Nat.mul(p, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, ti, so)) ->
    T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(240n, p))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, Nat.mul(p, so)), A.mul_assoc(60n, p, so)) : T.Le(Nat.mul(rn, ti), Nat.add(_, Nat.mul(240n, p)))
  +q = {1n+gd : Nat}
  plain(rn, ti, so, p, gd, 60n, 240n, two_off(rn, ti, so, p, q, 60n, 240n,
    T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.Times{2n, T.Times{60n, T.V{1n}}}, T.Times{2n, T.Times{240n, T.V{2n}}}}}, [T.Claim{T.Plus{T.K{0n}, T.V{3n}}, T.Plus{T.Times{60n, T.V{4n}}, T.Times{240n, T.Times{2n, T.V{2n}}}}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{3n}}, T.Claim{T.Times{60n, T.V{4n}}, T.Times{60n, T.Times{2n, T.V{1n}}}}], [Nat.mul(Nat.mul(rn, ti), q), Nat.mul(Nat.mul(p, so), q), Nat.mul(p, q), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Nat.mul(so, Nat.mul(2n, Nat.mul(p, q)))], (h, (asked_is(rn, ti, q), (A.mul_le_mul_l(60n, Nat.mul(so, Nat.mul(2n, Nat.mul(p, q))), Nat.mul(2n, Nat.mul(Nat.mul(p, so), q)), made_is(so, p, q)), Unit{}))), {==})))

# The work of a craft is 60 ticks, so both sides count 60 times.
def work_plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: An.Toils(Nat.mul(2n, Nat.mul(p, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, ti, so)) ->
    T.Le(Nat.mul(Nat.mul(60n, rn), ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, Nat.mul(120n, p)))):
  +q = {1n+gd : Nat}
  +g = {plain(rn, ti, so, p, gd, 1n, 120n, two_off(rn, ti, so, p, q, 1n, 120n,
    T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.Times{2n, T.Times{1n, T.V{1n}}}, T.Times{2n, T.Times{120n, T.V{2n}}}}}, [T.Claim{T.Plus{T.K{0n}, T.V{3n}}, T.Plus{T.V{4n}, T.Times{120n, T.Times{2n, T.V{2n}}}}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{3n}}, T.Claim{T.V{4n}, T.Times{2n, T.V{1n}}}], [Nat.mul(Nat.mul(rn, ti), q), Nat.mul(Nat.mul(p, so), q), Nat.mul(p, q), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Nat.mul(so, Nat.mul(2n, Nat.mul(p, q)))], (h, (asked_is(rn, ti, q), (made_is(so, p, q), Unit{}))), {==}))) : T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(1n, Nat.mul(p, so)), Nat.mul(120n, p)))}
  +g1 = {T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{120n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{1n, T.V{1n}}, T.Times{120n, T.V{2n}}}}], [Nat.mul(rn, ti), Nat.mul(p, so), p], (g, Unit{}), {==}) : T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(p, so), Nat.mul(120n, p)))}
  +a = {Nat.mul(p, so) : Nat}
  +c = {Nat.mul(120n, p) : Nat}
  A.le_trans(Nat.mul(Nat.mul(60n, rn), ti), Nat.mul(60n, Nat.mul(rn, ti)), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, c)), A.le_of_eq(Nat.mul(Nat.mul(60n, rn), ti), Nat.mul(60n, Nat.mul(rn, ti)), A.mul_assoc(60n, rn, ti)),
    A.le_trans(Nat.mul(60n, Nat.mul(rn, ti)), Nat.mul(60n, Nat.add(a, c)), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, c)), A.mul_le_mul_l(60n, Nat.mul(rn, ti), Nat.add(a, c), g1),
      A.le_of_eq(Nat.mul(60n, Nat.add(a, c)), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, c)),
        Equal.trans(Nat, Nat.mul(60n, Nat.add(a, c)), Nat.add(Nat.mul(60n, a), Nat.mul(60n, c)), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, c)), A.mul_add(60n, a, c),
          Equal.cong(Nat, Nat, z => Nat.add(z, Nat.mul(60n, c)), Nat.mul(60n, a), Nat.mul(Nat.mul(60n, p), so), Equal.sym(Nat, Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, a), A.mul_assoc(60n, p, so)))))))

# ---- For all arrivals ----

def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +t: M.Timing, +o: Fo.Three, +s: U32, +gg: Nat, +n: Nat, +d: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, Md.dawn())) -> M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{gn, gd}), GL.seen(w, 0n, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, Md.dawn()), Any.settles(GL.seen(w, 0n, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n), {==}, fair(0n))

def tally(+w: +List<Any.Haul>, +t: M.Timing, +o: Fo.Three, +s: U32, +o1: U32, +gp: U32, +v: Nat, +gg: Nat, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +gear: P.Gear(s, o1, gp, v), +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), +counted: An.Counted(t, gg),
  fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, Md.dawn())) -> An.Tally(t, Nat.mul(2n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, Md.dawn()), 0n), Nat.add(GL.gained(~(y => GL.work(y)), w, G.Plant{P.parts(t, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, Md.dawn()), Nat.add(C.worked(0, 0), 0n))):
  An.runs(w, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, P.Gh{60n, 0n, 0n, 29n, 0n, 0n, 0n, 0n}, t, o, s, Some{1n}, True{}, o1, gp, v, Nat.mul(2n, Nat.mul(1n+rp, 1n+gd)), R.per_tick(R.Rate{n, d}), gg,
    1n+rp, gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, 0n, False{}, [5n, 4n, 2n, 1n, 0n], 0n, 0n, 0n, False{}, 0n, 0, gear, counted,
    (fits_work(rn, 1n+rp, 1n+gd, top), (fits_metal(rn, gn, 1n+rp, 1n+gd, en), metal_is(1n+rp, 1n+gd))), {==}, A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), good_start(t, o1, v, Nat.mul(2n, Nat.mul(1n+rp, 1n+gd)), 1n+rp), settled(gn, gd, w, t, o, s, gg, n, d, fair))

# Under Nominal timing the plastanium comes out.
def keeps_sold(+o: Fo.Three, +s: U32, +o1: U32, +gp: U32, +v: Nat, +gg: Nat, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +gear: P.Gear(s, o1, gp, v), +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) ->
    GL.sure(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{P.parts(M.Nominal{}, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, Md.dawn()):
  (Nat.mul(240n, 1n+rp), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~G.report, w, G.Plant{P.parts(M.Nominal{}, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, Md.dawn()))), Nat.mul(240n, 1n+rp)),
      sold_plain(rn, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{P.parts(M.Nominal{}, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], gg}, Md.dawn()), 0n), 1n+rp, gd, tally(w, M.Nominal{}, o, s, o1, gp, v, gg, n, d, rn, rp, gn, gd, gear, top, en, Unit{}, fair))))

# Under Float the compressor works for it: 60 ticks for each plastanium.
def keeps_work(+o: Fo.Three, +s: U32, +o1: U32, +gp: U32, +v: Nat, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +gear: P.Gear(s, o1, gp, v), +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) ->
    GL.sure(~(y => GL.work(y)), R.per_tick(GL.times(R.Rate{60n, 0n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{P.parts(M.Float{}, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], 5n}, Md.dawn()):
  (Nat.mul(60n, Nat.mul(120n, 1n+rp)), +w => fair =>
    A.covers_of_le(Nat.mul(Nat.mul(60n, rn), Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~(y => GL.work(y)), w, G.Plant{P.parts(M.Float{}, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], 5n}, Md.dawn()))), Nat.mul(60n, Nat.mul(120n, 1n+rp))),
      work_plain(rn, Any.ticks(w), Nat.add(GL.gained(~(y => GL.work(y)), w, G.Plant{P.parts(M.Float{}, o, s, Some{1n}, True{}), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.per_tick(R.Rate{n, d})}], 5n}, Md.dawn()), 0n), 1n+rp, gd, tally(w, M.Float{}, o, s, o1, gp, v, 5n, n, d, rn, rp, gn, gd, gear, top, en, {==}, fair))))
