import Base
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./FluidSums.bend as F
import ./FluidAny.bend as An
import ./FluidGear.bend as Gr
import ./FluidMade.bend as Md
import ./FluidUp.bend as Fu
import ./FluidFirst.bend as Fi
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./FluidDuoDay.bend as Dd
import ./FluidDuoAny.bend as Da
import ./FluidMixMade.bend as Dm
import ./FluidMixAny.bend as Ma
import ./FluidDuoFirst.bend as Df
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenPour.bend as Gp
import ./GenUp.bend as Up
import ./GenWetRecipes.bend as Rs
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# The law of the 5x3 print with two cryofluid mixers behind an overflow gate.
# Written by explore/fluids/proof/pre.py from mixfirst.src.

# ---- The sizes ----
# cn / m ticks of work are asked for a tick of 60, 5 for a unit of cryofluid (m is 1 + cb),
# gn / q items a second are guaranteed (q is 1 + gd). A craft takes 120 ticks and one item.

def fits_two(+cn: Nat, +m: Nat, +q: Nat, +top: T.Le(Nat.mul(1n, cn), Nat.mul(120n, m))) -> T.Le(Nat.mul(1n, Nat.mul(cn, q)), Nat.mul(2n, Nat.mul(60n, Nat.mul(m, q)))):
  T.lin(T.Claim{T.Times{1n, T.V{0n}}, T.Times{2n, T.Times{60n, T.V{1n}}}}, [T.Claim{T.Times{1n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{120n, T.V{1n}}}], [Nat.mul(cn, q), Nat.mul(m, q), Nat.mul(Nat.mul(1n, cn), q), Nat.mul(Nat.mul(120n, m), q)], (A.le_of_eq(Nat.mul(1n, Nat.mul(cn, q)), Nat.mul(Nat.mul(1n, cn), q), Equal.sym(Nat, Nat.mul(Nat.mul(1n, cn), q), Nat.mul(1n, Nat.mul(cn, q)), A.mul_assoc(1n, cn, q))), (A.mul_le_mul_r(Nat.mul(1n, cn), Nat.mul(120n, m), q, top), (A.le_of_eq(Nat.mul(Nat.mul(120n, m), q), Nat.mul(120n, Nat.mul(m, q)), A.mul_assoc(120n, m, q)), Unit{}))), {==})

# Items come so seldom that the belt may take its time: 60 turns for all of it, 53
# between two items. It needs 13 and 6.
def sizes_of(+k: Nat) -> S.Sizes(k, Nat.mul(120n, k), 60n, 53n):
  ((T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Times{120n, T.V{0n}}}, [], [k], Unit{}, {==}), T.lin(T.Claim{T.Times{53n, T.Times{2n, T.V{0n}}}, T.Times{120n, T.V{0n}}}, [], [k], Unit{}, {==})), ((T.lin(T.Claim{T.Times{60n, T.Times{2n, T.V{0n}}}, T.Times{2n, T.Times{120n, T.V{0n}}}}, [], [k], Unit{}, {==}), T.lin(T.Claim{T.Times{120n, T.V{0n}}, T.Times{60n, T.Times{2n, T.V{0n}}}}, [], [k], Unit{}, {==})), {==}))

def long_gear(+s: U32, +o1: U32, +gp: U32, +v: Nat, g: P.Gear(s, o1, gp, v, 13n, 6n)) -> P.Gear(s, o1, gp, v, 60n, 53n):
  ((two, (caps, (st, sl))), (wide, (lead, more))) = g
  ((two, (caps, (st, A.le_trans(Nat.add(T.val(gp), 96n), Nat.mul(6n, v), Nat.mul(53n, v), sl, A.mul_le_mul_r(6n, 53n, v, {==}))))),
    (A.le_trans(T.val(o1), Nat.mul(13n, v), Nat.mul(60n, v), wide, A.mul_le_mul_r(13n, 60n, v, {==})), (lead, ({==}, {==}))))

def long_belt(g: Gr.Geared(43003360, 13n, 6n)) -> Gr.Geared(43003360, 60n, 53n):
  (+o1, g1) = g
  (+gp, g2) = g1
  (+v, gear) = g2
  (o1, (gp, (v, long_gear(43003360, o1, gp, v, gear))))

# The debt at the end, as FluidUp counts it.
def as_up(+t: Nat, +so: Nat, +k: Nat, +h: T.Le(Nat.add(0n, Nat.add(t, Nat.add(Nat.mul(120n, k), Nat.mul(120n, k)))), Nat.add(Nat.mul(so, k), Nat.add(Nat.mul(0n, Nat.mul(120n, k)), Nat.mul(24n, Nat.mul(120n, k)))))) -> T.Le(t, Nat.add(Nat.mul(so, Nat.mul(1n, k)), Nat.add(Nat.mul(3n, Nat.mul(120n, k)), Nat.mul(2520n, k)))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{3n, T.Times{120n, T.V{2n}}}, T.Times{2520n, T.V{2n}}}}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.Times{120n, T.V{2n}}, T.Times{120n, T.V{2n}}}}}, T.Plus{T.V{3n}, T.Plus{T.Times{0n, T.Times{120n, T.V{2n}}}, T.Times{24n, T.Times{120n, T.V{2n}}}}}}, T.Claim{T.V{3n}, T.V{1n}}], [t, Nat.mul(so, Nat.mul(1n, k)), k, Nat.mul(so, k)], (h, (A.mul_le_mul_l(so, k, Nat.mul(1n, k), T.lin(T.Claim{T.V{0n}, T.Times{1n, T.V{0n}}}, [], [k], Unit{}, {==})), Unit{})), {==})

def grows(+k: Nat) -> T.Le(k, Nat.mul(120n, k)):
  T.lin(T.Claim{T.V{0n}, T.Times{120n, T.V{0n}}}, [], [k], Unit{}, {==})

# ---- The start ----

def good_start(+o1: U32, +v: Nat, +k: Nat, +c: Nat) -> Dd.Good(C.Cryo{}, o1, v, 60n, 53n, k, Nat.mul(c, 0n), 0n, 0n, False{}, Dd.St{0n, 0n, 0, 0, P.R0{}, M.one(), 0n, 0n, Du.T45{}}, Dd.Gh{120n, 120n, 0n, F.W0{}}):
  (((S.near_start(k, 120n, Nat.mul(120n, k), {==}), A.zero_le(Nat.add(0n, Nat.mul(c, 0n)))), Unit{}), (((Unit{}, Unit{}), Unit{}), (((({==}, {==}), (C.wound_start(C.Cryo{}), C.wound_start(C.Cryo{}))), ({==}, {==})), (({==}, {==}), {==}))))

# ---- For all arrivals ----

def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn())) -> M.Yes(Any.settles(GL.seen(w, 0n, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), R.per_tick(R.Rate{gn, gd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{gn, gd}), GL.seen(w, 0n, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), Any.settles(GL.seen(w, 0n, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), R.per_tick(R.Rate{gn, gd}), 0n), {==}, fair(0n))

# The run with k as a variable, so that no number is written out.
def run_two(+o1: U32, +gp: U32, +v: Nat, +gear: P.Gear(43003360, o1, gp, v, 60n, 53n), +ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +k: Nat, +c: Nat, +gn: Nat, +p1: Nat, +ak: Nat, +f1: T.Le(ak, Nat.mul(2n, k)), +f2: T.Le(k, Nat.mul(120n, k)), +f3: T.Le(ak, Nat.mul(c, gn)), +f4: {Nat.mul(c, 1n+p1) == Nat.mul(120n, k) : Nat}, +w: +List<Any.Haul>, +low: T.Le(0n, p1), hs: M.Yes(Any.settles(GL.seen(w, 0n, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), R.Rate{gn, p1}, 0n))) ->
    T.Le(Nat.mul(Any.ticks(w), ak), Nat.add(Nat.mul(An.counts(w, C.Cryo{}, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), Nat.mul(1n, k)), Nat.add(Nat.mul(3n, Nat.mul(120n, k)), Nat.mul(2520n, k)))):
  as_up(Nat.mul(Any.ticks(w), ak), An.counts(w, C.Cryo{}, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), k,
    Ma.runs(w, Dd.St{0n, 0n, 0, 0, P.R0{}, M.one(), 0n, 0n, Du.T45{}}, Dd.Gh{120n, 120n, 0n, F.W0{}}, C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d}), k, c, gn, p1, ak, o1, gp, v, 60n, 53n,
      0n, 0n, False{}, 0n, 0n, {==}, {==}, ((f1, f2), (f3, f4)), gear, sizes_of(k), {==}, low, good_start(o1, v, k, c), hs))

def ran(+o1: U32, +gp: U32, +v: Nat, +gear: P.Gear(43003360, o1, gp, v, 60n, 53n), +ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(1n, cn), Nat.mul(120n, 1n+cb)), +en: T.Le(Nat.mul(1n, Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(120n, 1n+cb), gn)), +w: +List<Any.Haul>, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn())) ->
    T.Le(Nat.mul(Any.ticks(w), Nat.mul(1n, Nat.mul(cn, 1n+gd))), Nat.add(Nat.mul(An.counts(w, C.Cryo{}, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), Nat.mul(1n, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)))), Nat.add(Nat.mul(3n, Nat.mul(120n, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)))), Nat.mul(2520n, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)))))):
  run_two(o1, gp, v, gear, ws, vs, n, d, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)), Nat.mul(120n, 1n+cb), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(1n, Nat.mul(cn, 1n+gd)),
    fits_two(cn, 1n+cb, 1n+gd, top), grows(Nat.mul(60n, Nat.mul(1n+cb, 1n+gd))), en, Df.counts_are(120n, 1n+cb, gd), w, A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), settled(gn, gd, w, ws, vs, n, d, fair))

def keeps_up(+o1: U32, +gp: U32, +v: Nat, +gear: P.Gear(43003360, o1, gp, v, 60n, 53n), +ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(1n, cn), Nat.mul(120n, 1n+cb)), +en: T.Le(Nat.mul(1n, Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(120n, 1n+cb), gn)), +w: +List<Any.Haul>, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn())) ->
    T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), An.counts(w, C.Cryo{}, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn())), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, 120n), 2520n))))):
  Df.paid(0n, 120n, 2520n, cn, 1n+cb, gd, Any.ticks(w), An.counts(w, C.Cryo{}, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), 1n, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)), {==}, {==},
    ran(o1, gp, v, gear, ws, vs, n, d, cn, cb, gn, gd, top, en, w, fair))

def one_copy(+a: Nat, +b: Nat, +c: Nat, +l: Nat, h: T.Le(a, Nat.add(Nat.mul(b, c), l))) -> T.Le(a, Nat.add(Nat.mul(b, Nat.mul(1n, c)), l)):
  %Equal.sym(Nat, Nat.mul(1n, c), c, A.one_mul(c)) : T.Le(a, Nat.add(Nat.mul(b, _), l))
  h

def held(+ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(1n, cn), Nat.mul(120n, 1n+cb)), +en: T.Le(Nat.mul(1n, Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(120n, 1n+cb), gn)), +w: +List<Any.Haul>, g: Gr.Geared(43003360, 60n, 53n), fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn())) ->
    T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, An.counts(w, C.Cryo{}, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()))), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, 120n), 2520n))))):
  (+o1, g1) = g
  (+gp, g2) = g1
  (+v, +gear) = g2
  one_copy(Nat.mul(cn, Any.ticks(w)), Nat.mul(60n, 1n+cb), An.counts(w, C.Cryo{}, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, 120n), 2520n))), keeps_up(o1, gp, v, gear, ws, vs, n, d, cn, cb, gn, gd, top, en, w, fair))

# late stays a letter here.
def sure_with(+ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +late: Nat,
  all: @+w:+List<Any.Haul> -> @fair:GL.Fair([R.per_tick(R.Rate{gn, gd})], w, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()) -> T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, An.counts(w, C.Cryo{}, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()))), late))) -> GL.sure(~(x => GL.work(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()):
  (late, +w => fair =>
    A.covers_of_le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, GL.gained(~(x => GL.work(x)), w, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()))), late),
      (%Fi.worked(w, C.Cryo{}, Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn(), {==}) : T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, _)), late))
        all(w, fair))))

def pours(+ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(1n, cn), Nat.mul(120n, 1n+cb)), +en: T.Le(Nat.mul(1n, Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(120n, 1n+cb), gn))) -> GL.sure(~(x => GL.work(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], Da.plant(C.Cryo{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()):
  sure_with(ws, vs, n, d, cn, cb, gn, gd, Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, 120n), 2520n))), w => fair => held(ws, vs, n, d, cn, cb, gn, gd, top, en, w, long_belt(Gr.quick()), fair))

# ---- From every start ----

def turns_from(+l: B.Luck, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(1n, cn), Nat.mul(120n, 1n+cb)), +en: T.Le(Nat.mul(1n, Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(120n, 1n+cb), gn)), p: Dm.Starts(n, d, l)) -> GL.sure_from(~(x => GL.work(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], Dm.aimed(n, d, l)):
  (+ws, p1) = p
  (+vs, i) = p1
  %i : GL.sure_from(~(x => GL.work(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], _)
  pours(ws, vs, n, d, cn, cb, gn, gd, top, en)

def cryo_top(+rn: Nat, +rp: Nat, +le: T.Le(Nat.mul(rn, 1n), Nat.mul(24n, 1n+rp))) -> T.Le(Nat.mul(1n, Nat.mul(5n, rn)), Nat.mul(120n, Nat.add(1n, Nat.add(Nat.mul(0n, Nat.add(1n, rp)), rp)))):
  +x = {A.le_trans(rn, Nat.mul(rn, 1n), Nat.mul(24n, 1n+rp), A.le_of_eq(rn, Nat.mul(rn, 1n), Equal.sym(Nat, Nat.mul(rn, 1n), rn, A.mul_one(rn))), le) : T.Le(rn, Nat.mul(24n, Nat.add(1n, rp)))}
  +y = {A.mul_le_mul_l(5n, rn, Nat.mul(24n, 1n+rp), x) : T.Le(Nat.mul(5n, rn), Nat.mul(5n, Nat.mul(24n, Nat.add(1n, rp))))}
  T.lin(T.Claim{T.Times{1n, T.Times{5n, T.V{0n}}}, T.Times{120n, T.Plus{T.K{1n}, T.Plus{T.Times{0n, T.Plus{T.K{1n}, T.V{1n}}}, T.V{1n}}}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.Times{24n, T.Plus{T.K{1n}, T.V{1n}}}}}], [rn, rp], (y, Unit{}), {==})

# ---- The law ----

def only(+r: R.Rate, +gs: +List<R.Rate>, h: Up.Enough(GL.inlets(Up.base_of(Dm.dry())), gs, Rs.cryofluid(), r, G.tiles_of(Up.base_of(Dm.dry())))) -> Fi.Only(C.Cryo{}, r, gs):
  Fi.one_inlet(C.Cryo{}, r, gs, G.tiles_of(Up.base_of(Dm.dry())), 1n, 2n, Game.North{}, R.Rate{1n, 0n}, h)

def each(r: R.Rate, +n: Nat, +d: Nat, +gn: Nat, +gd: Nat, +l: B.Luck, +le: R.Le(r, Dm.top()), +en: R.Le(GL.use(Up.asks(Rs.cryofluid(), r), 0n), R.Rate{gn, gd})) -> Gp.Flows(Rs.cryofluid(), r, 1n, GL.asked(GL.supplied(Up.base_of(Dm.dry()), [R.Rate{gn, gd}])), Up.begin(Rs.cryofluid(), Dm.dry(), [R.Rate{n, d}], M.Float{}, l)):
  match r:
    case R.Rate{+rn, +rp}:
      (turns_from(l, n, d, Nat.mul(5n, rn), Nat.add(Nat.mul(0n, 1n+rp), rp), gn, gd, cryo_top(rn, rp, le), Fi.cryo_fit(rn, rp, 1n+gd, gn, en), Dm.begins_ready(l, n, d)), Unit{})

def both(+r: R.Rate, +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck, +le: R.Le(r, Dm.top()), h: Fi.Only(C.Cryo{}, r, rs), g: Fi.Only(C.Cryo{}, r, gs)) -> Gp.Flows(Rs.cryofluid(), r, 1n, GL.asked(GL.supplied(Up.base_of(Dm.dry()), gs)), Up.begin(Rs.cryofluid(), Dm.dry(), rs, M.Float{}, l)):
  (+n, (+d, (e, cap))) = h
  (+gn, (+gd, (f, +en))) = g
  %e : Gp.Flows(Rs.cryofluid(), r, 1n, GL.asked(GL.supplied(Up.base_of(Dm.dry()), gs)), Up.begin(Rs.cryofluid(), Dm.dry(), _, M.Float{}, l))
  %f : Gp.Flows(Rs.cryofluid(), r, 1n, GL.asked(GL.supplied(Up.base_of(Dm.dry()), _)), Up.begin(Rs.cryofluid(), Dm.dry(), [R.Rate{n, d}], M.Float{}, l))
  each(r, n, d, gn, gd, l, le, en)

# The print keeps up at every rate up to what two mixers can make (24 cryofluid a second),
# for every pattern of arrivals that keeps the guarantee and for every order of the
# neighbours. Nothing is left open.
law two_mixers:
  Gp.AnyPour(Rs.cryofluid(), Dm.dry(), Dm.top())

def two_mixers():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l => both(r, rs, gs, l, le, only(r, rs, h), only(r, gs, g))
