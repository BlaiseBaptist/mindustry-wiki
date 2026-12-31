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
import ./FluidDuoMade.bend as Dm
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenPour.bend as Gp
import ./GenUp.bend as Up
import ./GenWetRecipes.bend as Rs
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# The law of the 4x3 print with two spore presses behind an overflow gate.
# Written by explore/fluids/proof/pre.py from duofirst.src.

# ---- The sizes ----
# cn / m oil is asked for a second (m is 1 + cb), gn / q items a second are guaranteed
# (q is 1 + gd). A press makes one oil a tick, a craft takes 20 ticks and one item.

def fits_two(+cn: Nat, +m: Nat, +q: Nat, +top: T.Le(Nat.mul(20n, cn), Nat.mul(120n, m))) -> T.Le(Nat.mul(20n, Nat.mul(cn, q)), Nat.mul(2n, Nat.mul(60n, Nat.mul(m, q)))):
  T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Times{60n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{120n, T.V{1n}}}], [Nat.mul(20n, Nat.mul(cn, q)), Nat.mul(m, q), Nat.mul(Nat.mul(20n, cn), q), Nat.mul(Nat.mul(120n, m), q)], (A.le_of_eq(Nat.mul(20n, Nat.mul(cn, q)), Nat.mul(Nat.mul(20n, cn), q), Equal.sym(Nat, Nat.mul(Nat.mul(20n, cn), q), Nat.mul(20n, Nat.mul(cn, q)), A.mul_assoc(20n, cn, q))), (A.mul_le_mul_r(Nat.mul(20n, cn), Nat.mul(120n, m), q, top), (A.le_of_eq(Nat.mul(Nat.mul(120n, m), q), Nat.mul(120n, Nat.mul(m, q)), A.mul_assoc(120n, m, q)), Unit{}))), {==})

def sizes_of(+k: Nat) -> S.Sizes(k, Nat.mul(20n, k), 13n, 6n):
  ((A.le_refl(Nat.mul(20n, k)), T.lin(T.Claim{T.Times{6n, T.Times{2n, T.V{0n}}}, T.Times{20n, T.V{0n}}}, [], [k], Unit{}, {==})), ((T.lin(T.Claim{T.Times{13n, T.Times{2n, T.V{0n}}}, T.Times{2n, T.Times{20n, T.V{0n}}}}, [], [k], Unit{}, {==}), T.lin(T.Claim{T.Times{20n, T.V{0n}}, T.Times{13n, T.Times{2n, T.V{0n}}}}, [], [k], Unit{}, {==})), {==}))

# The debt at the end, as FluidUp counts it.
def as_up(+t: Nat, +so: Nat, +k: Nat, +h: T.Le(t, Nat.add(Nat.mul(so, Nat.mul(20n, k)), Nat.add(Nat.mul(4n, Nat.mul(20n, k)), Nat.mul(20n, Nat.mul(20n, k)))))) -> T.Le(t, Nat.add(Nat.mul(so, Nat.mul(20n, k)), Nat.add(Nat.mul(3n, Nat.mul(20n, k)), Nat.mul(420n, k)))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{3n, T.Times{20n, T.V{2n}}}, T.Times{420n, T.V{2n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{4n, T.Times{20n, T.V{2n}}}, T.Times{20n, T.Times{20n, T.V{2n}}}}}}], [t, Nat.mul(so, Nat.mul(20n, k)), k], (h, Unit{}), {==})

# ---- The start ----

def good_start(+o1: U32, +v: Nat, +k: Nat, +c: Nat) -> Dd.Good(C.Oil{}, o1, v, 13n, 6n, k, Nat.mul(c, 0n), 0n, 0n, False{}, Dd.St{0n, 0n, 0, 0, P.R0{}, M.one(), 0n, 0n, Du.T45{}}, Dd.Gh{20n, 20n, 0n, F.W0{}}):
  (((S.near_start(k, 20n, Nat.mul(20n, k), {==}), A.zero_le(Nat.add(0n, Nat.mul(c, 0n)))), Unit{}), (((Unit{}, Unit{}), Unit{}), (((({==}, {==}), (C.wound_start(C.Oil{}), C.wound_start(C.Oil{}))), ({==}, {==})), (({==}, {==}), {==}))))

# ---- For all arrivals ----

def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn())) -> M.Yes(Any.settles(GL.seen(w, 0n, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), R.per_tick(R.Rate{gn, gd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{gn, gd}), GL.seen(w, 0n, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), Any.settles(GL.seen(w, 0n, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), R.per_tick(R.Rate{gn, gd}), 0n), {==}, fair(0n))

# The run with k as a variable, so that no number is written out.
def run_two(+o1: U32, +gp: U32, +v: Nat, +gear: P.Gear(43003360, o1, gp, v, 13n, 6n), +ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +k: Nat, +c: Nat, +gn: Nat, +p1: Nat, +ak: Nat, +f1: T.Le(ak, Nat.mul(2n, k)), +f2: T.Le(k, Nat.mul(20n, k)), +f3: T.Le(ak, Nat.mul(c, gn)), +f4: {Nat.mul(c, 1n+p1) == Nat.mul(20n, k) : Nat}, +w: +List<Any.Haul>, +low: T.Le(0n, p1), hs: M.Yes(Any.settles(GL.seen(w, 0n, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), R.Rate{gn, p1}, 0n))) ->
    T.Le(Nat.mul(Any.ticks(w), ak), Nat.add(Nat.mul(Nat.add(An.counts(w, C.Oil{}, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), 0n), Nat.mul(20n, k)), Nat.add(Nat.mul(3n, Nat.mul(20n, k)), Nat.mul(420n, k)))):
  as_up(Nat.mul(Any.ticks(w), ak), Nat.add(An.counts(w, C.Oil{}, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), 0n), k,
    Da.runs(w, Dd.St{0n, 0n, 0, 0, P.R0{}, M.one(), 0n, 0n, Du.T45{}}, Dd.Gh{20n, 20n, 0n, F.W0{}}, C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d}), k, c, gn, p1, ak, o1, gp, v, 13n, 6n,
      0n, 0n, False{}, 0n, 0n, {==}, ((f1, f2), (f3, f4)), gear, sizes_of(k), {==}, low, good_start(o1, v, k, c), hs))

# FluidUp.bare and told in one, for sizes sp and e that stay letters.
def paid(+w1: Nat, +sp: Nat, +e: Nat, +cn: Nat, +m: Nat, +gd: Nat, +ti: Nat, +so: Nat, +tw: Nat, +k: Nat, +et: {tw == 1n+w1 : Nat}, +ek: {k == Nat.mul(60n, Nat.mul(m, 1n+gd)) : Nat}, +h: T.Le(Nat.mul(ti, Nat.mul(tw, Nat.mul(cn, 1n+gd))), Nat.add(Nat.mul(so, Nat.mul(tw, k)), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k))))) ->
    T.Le(Nat.mul(cn, ti), Nat.add(Nat.mul(Nat.mul(60n, m), so), Nat.mul(60n, Nat.mul(m, Nat.add(Nat.mul(3n, sp), e))))):
  %Fu.told(m, so, sp, e) : T.Le(Nat.mul(cn, ti), _)
  Fu.bare(w1, sp, e, cn, m, gd, ti, so, (%et : T.Le(Nat.mul(ti, Nat.mul(_, Nat.mul(cn, 1n+gd))), Nat.add(Nat.mul(so, Nat.mul(_, Nat.mul(60n, Nat.mul(m, 1n+gd)))), Nat.add(Nat.mul(3n, Nat.mul(sp, Nat.mul(60n, Nat.mul(m, 1n+gd)))), Nat.mul(e, Nat.mul(60n, Nat.mul(m, 1n+gd))))))
    (%ek : T.Le(Nat.mul(ti, Nat.mul(tw, Nat.mul(cn, 1n+gd))), Nat.add(Nat.mul(so, Nat.mul(tw, _)), Nat.add(Nat.mul(3n, Nat.mul(sp, _)), Nat.mul(e, _))))
      h)))

def counts_are(+sp: Nat, +m: Nat, +gd: Nat) -> {Nat.mul(Nat.mul(sp, m), 1n+Nat.add(gd, Nat.mul(59n, 1n+gd))) == Nat.mul(sp, Nat.mul(60n, Nat.mul(m, 1n+gd))) : Nat}:
  Fu.items_are(sp, m, 1n+gd)

def grows(+k: Nat) -> T.Le(k, Nat.mul(20n, k)):
  T.lin(T.Claim{T.V{0n}, T.Times{20n, T.V{0n}}}, [], [k], Unit{}, {==})

def ran(+o1: U32, +gp: U32, +v: Nat, +gear: P.Gear(43003360, o1, gp, v, 13n, 6n), +ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(20n, cn), Nat.mul(120n, 1n+cb)), +en: T.Le(Nat.mul(20n, Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(20n, 1n+cb), gn)), +w: +List<Any.Haul>, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn())) ->
    T.Le(Nat.mul(Any.ticks(w), Nat.mul(20n, Nat.mul(cn, 1n+gd))), Nat.add(Nat.mul(Nat.add(An.counts(w, C.Oil{}, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), 0n), Nat.mul(20n, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)))), Nat.add(Nat.mul(3n, Nat.mul(20n, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)))), Nat.mul(420n, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)))))):
  run_two(o1, gp, v, gear, ws, vs, n, d, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)), Nat.mul(20n, 1n+cb), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(20n, Nat.mul(cn, 1n+gd)),
    fits_two(cn, 1n+cb, 1n+gd, top), grows(Nat.mul(60n, Nat.mul(1n+cb, 1n+gd))), en, counts_are(20n, 1n+cb, gd), w, A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), settled(gn, gd, w, ws, vs, n, d, fair))

def keeps_up(+o1: U32, +gp: U32, +v: Nat, +gear: P.Gear(43003360, o1, gp, v, 13n, 6n), +ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(20n, cn), Nat.mul(120n, 1n+cb)), +en: T.Le(Nat.mul(20n, Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(20n, 1n+cb), gn)), +w: +List<Any.Haul>, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn())) ->
    T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.add(An.counts(w, C.Oil{}, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), 0n)), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, 20n), 420n))))):
  paid(19n, 20n, 420n, cn, 1n+cb, gd, Any.ticks(w), Nat.add(An.counts(w, C.Oil{}, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), 0n), 20n, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)), {==}, {==},
    ran(o1, gp, v, gear, ws, vs, n, d, cn, cb, gn, gd, top, en, w, fair))

def as_one(+a: Nat, +b: Nat, +c: Nat, +l: Nat, h: T.Le(a, Nat.add(Nat.mul(b, Nat.add(c, 0n)), l))) -> T.Le(a, Nat.add(Nat.mul(b, Nat.mul(1n, c)), l)):
  h

def held(+ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(20n, cn), Nat.mul(120n, 1n+cb)), +en: T.Le(Nat.mul(20n, Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(20n, 1n+cb), gn)), +w: +List<Any.Haul>, g: Gr.Geared(43003360, 13n, 6n), fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn())) ->
    T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, An.counts(w, C.Oil{}, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()))), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, 20n), 420n))))):
  (+o1, g1) = g
  (+gp, g2) = g1
  (+v, +gear) = g2
  as_one(Nat.mul(cn, Any.ticks(w)), Nat.mul(60n, 1n+cb), An.counts(w, C.Oil{}, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, 20n), 420n))), keeps_up(o1, gp, v, gear, ws, vs, n, d, cn, cb, gn, gd, top, en, w, fair))

# late stays a letter here.
def sure_with(+ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +late: Nat,
  all: @+w:+List<Any.Haul> -> @fair:GL.Fair([R.per_tick(R.Rate{gn, gd})], w, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()) -> T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, An.counts(w, C.Oil{}, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()))), late))) -> GL.sure(~(x => Gp.crafts(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()):
  (late, +w => fair =>
    A.covers_of_le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, GL.gained(~(x => Gp.crafts(x)), w, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()))), late),
      (%Fi.poured(w, C.Oil{}, Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn(), {==}) : T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, _)), late))
        all(w, fair))))

def pours(+ws: +List<B.Way>, +vs: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(20n, cn), Nat.mul(120n, 1n+cb)), +en: T.Le(Nat.mul(20n, Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(20n, 1n+cb), gn))) -> GL.sure(~(x => Gp.crafts(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], Da.plant(C.Oil{}, ws, vs, R.per_tick(R.Rate{n, d})), Dm.dawn()):
  sure_with(ws, vs, n, d, cn, cb, gn, gd, Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, 20n), 420n))), w => fair => held(ws, vs, n, d, cn, cb, gn, gd, top, en, w, Gr.quick(), fair))

# ---- From every start ----

def pours_from(+l: B.Luck, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(20n, cn), Nat.mul(120n, 1n+cb)), +en: T.Le(Nat.mul(20n, Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(20n, 1n+cb), gn)), p: Dm.Starts(n, d, l)) -> GL.sure_from(~(x => Gp.crafts(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], Dm.aimed(n, d, l)):
  (+ws, p1) = p
  (+vs, i) = p1
  %i : GL.sure_from(~(x => Gp.crafts(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], _)
  pours(ws, vs, n, d, cn, cb, gn, gd, top, en)

def oil_top(+rn: Nat, +rp: Nat, +le: T.Le(Nat.mul(rn, 1n), Nat.mul(36n, 1n+rp))) -> T.Le(Nat.mul(20n, Nat.mul(1n, rn)), Nat.mul(120n, Nat.add(1n, Nat.add(Nat.mul(5n, Nat.add(1n, rp)), rp)))):
  +x = {A.le_trans(rn, Nat.mul(rn, 1n), Nat.mul(36n, 1n+rp), A.le_of_eq(rn, Nat.mul(rn, 1n), Equal.sym(Nat, Nat.mul(rn, 1n), rn, A.mul_one(rn))), le) : T.Le(rn, Nat.mul(36n, Nat.add(1n, rp)))}
  +y = {A.mul_le_mul_l(20n, rn, Nat.mul(36n, 1n+rp), x) : T.Le(Nat.mul(20n, rn), Nat.mul(20n, Nat.mul(36n, Nat.add(1n, rp))))}
  T.lin(T.Claim{T.Times{20n, T.Times{1n, T.V{0n}}}, T.Times{120n, T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}, T.V{1n}}}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Times{20n, T.Times{36n, T.Plus{T.K{1n}, T.V{1n}}}}}], [rn, rp], (y, Unit{}), {==})

# ---- The law ----

def only(+r: R.Rate, +gs: +List<R.Rate>, h: Up.Enough(GL.inlets(Up.base_of(Dm.dry())), gs, Rs.oil(), r, G.tiles_of(Up.base_of(Dm.dry())))) -> Fi.Only(C.Oil{}, r, gs):
  Fi.one_inlet(C.Oil{}, r, gs, G.tiles_of(Up.base_of(Dm.dry())), 1n, 2n, Game.North{}, R.Rate{6n, 0n}, h)

def each(r: R.Rate, +n: Nat, +d: Nat, +gn: Nat, +gd: Nat, +l: B.Luck, +le: R.Le(r, Dm.top()), +en: R.Le(GL.use(Up.asks(Rs.oil(), r), 0n), R.Rate{gn, gd})) -> Gp.Flows(Rs.oil(), r, 1n, GL.asked(GL.supplied(Up.base_of(Dm.dry()), [R.Rate{gn, gd}])), Up.begin(Rs.oil(), Dm.dry(), [R.Rate{n, d}], M.Float{}, l)):
  match r:
    case R.Rate{+rn, +rp}:
      pours_from(l, n, d, Nat.mul(1n, rn), Nat.add(Nat.mul(5n, 1n+rp), rp), gn, gd, oil_top(rn, rp, le), Fi.crafts_fit(20n, Nat.mul(1n, rn), 1n+Nat.add(Nat.mul(5n, 1n+rp), rp), 1n+gd, gn, en), Dm.begins_ready(l, n, d))

def both(+r: R.Rate, +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck, +le: R.Le(r, Dm.top()), h: Fi.Only(C.Oil{}, r, rs), g: Fi.Only(C.Oil{}, r, gs)) -> Gp.Flows(Rs.oil(), r, 1n, GL.asked(GL.supplied(Up.base_of(Dm.dry()), gs)), Up.begin(Rs.oil(), Dm.dry(), rs, M.Float{}, l)):
  (+n, (+d, (e, cap))) = h
  (+gn, (+gd, (f, +en))) = g
  %e : Gp.Flows(Rs.oil(), r, 1n, GL.asked(GL.supplied(Up.base_of(Dm.dry()), gs)), Up.begin(Rs.oil(), Dm.dry(), _, M.Float{}, l))
  %f : Gp.Flows(Rs.oil(), r, 1n, GL.asked(GL.supplied(Up.base_of(Dm.dry()), _)), Up.begin(Rs.oil(), Dm.dry(), [R.Rate{n, d}], M.Float{}, l))
  each(r, n, d, gn, gd, l, le, en)

# The print keeps up at every rate up to what two presses can make (36 oil a second),
# for every pattern of arrivals that keeps the guarantee and for every order of the
# neighbours. Nothing is left open.
law two_presses:
  Gp.AnyPour(Rs.oil(), Dm.dry(), Dm.top())

def two_presses():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l => both(r, rs, gs, l, le, only(r, rs, h), only(r, gs, g))
