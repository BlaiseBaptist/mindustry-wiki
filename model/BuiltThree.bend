import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Built.bend as Bu
import ./BuiltUp.bend as Bd
import ./Craft.bend as Cr
import ./Cycle.bend as C
import ./Drift.bend as Dr
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Rate.bend as R
import ./Stock.bend as St
import ./Table.bend as Tb
import ./ThreeAny.bend as O
import ./ThreeDawn.bend as Da
import ./ThreeDusk.bend as Du
import ./ThreeFeed.bend as Fe
import ./ThreeGood.bend as G
import ./ThreePour.bend as Po
import ./ThreeRide.bend as Ri
import ./ThreeRuns.bend as Th
import ./ThreeTick.bend as Tk
import ./Timing.bend as T

# The 6x3 with three smelters keeps up in whatever order its blocks were built
# (built_three). Written by explore/audit/built.py from the last part of
# ThreeAny.bend; only the start differs. The invariant asks that each smelter is
# in the order once and each belt that is awake at least once (ThreeDawn.Listed).

def filed() -> +List<Nat>:
  [0n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n]

def start_of(+build: +List<Nat>) -> Da.Past:
  Da.Past{O.new_cup(), O.new_cup(), O.new_cup(), O.new_sides(), O.new_sides(), O.new_sides(), O.new_strip(), O.new_strip(), O.new_strip(), O.new_strip(), 0n, 0n, 0n, 0n,
    build, 0n, 0n, 0n, 0n, False{}}

def below() -> M.Listed(15n, filed()):
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))

def seen(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +k: Nat) -> {Or.tally(filed(), k) == Or.tally(build, k) : Nat}:
  Equal.sym(Nat, Or.tally(build, k), Or.tally(filed(), k), Bu.count_same(build, filed(), k, so))

def all_known() -> Or.All(~Th.known, filed()):
  ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{})))))))))))

def counted(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed()))) -> Da.Listed(start_of(build)):
  ((%seen(build, so, 0n) : {_ == 1n : Nat}; {==}), ((%seen(build, so, 4n) : {_ == 1n : Nat}; {==}), ((%seen(build, so, 3n) : {_ == 1n : Nat}; {==}),
    ((%seen(build, so, 8n) : T.Le(1n, Nat.add(_, 0n)); {==}), ((%seen(build, so, 9n) : T.Le(1n, Nat.add(_, 0n)); {==}),
      ((%seen(build, so, 6n) : T.Le(1n, Nat.add(_, 0n)); {==}), ((%seen(build, so, 10n) : T.Le(1n, Nat.add(_, 0n)); {==}),
        (Bu.all_same(~Th.known, build, filed(), so, all_known()),
          (%Equal.sym(Nat, M.len(build), 11n, Bu.len_same(build, filed(), 15n, so, below())) : T.Le(Nat.add(_, 0n), 11n); {==})))))))))

def dawn_new(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +f: Da.Fix) -> Da.Dawn(f, start_of(build)):
  (({==}, ({==}, O.craft_new(Da.f_t(f)))), (({==}, ({==}, O.craft_new(Da.f_t(f)))), (({==}, ({==}, O.craft_new(Da.f_t(f)))),
    ((Unit{}, ({==}, Inl{{==}})), ((Unit{}, ({==}, Inl{{==}})), ((Unit{}, ({==}, Inl{{==}})), ((Unit{}, ({==}, Inl{{==}})),
      (O.rest_new(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 1237n, 117n), ({==}, (O.rest_new(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 697n, 117n), ({==}, (Inr{{==}},
        ((Inr{({==}, {==})}, ({==}, (Inl{{==}}, {==}))), ((Inr{({==}, {==})}, ({==}, (Inl{{==}}, {==}))), (O.kept_new(Da.f_t(f)),
          counted(build, so))))))))))))))))

def state0(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), ) -> B.State:
  Po.state(start_of(build), 0n, 0n)

def mind(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +c: R.Rate, +s: R.Rate) -> Ri.Mind:
  Ri.Mind{start_of(build), 0n, 0n, 0n, 0n, R.per_tick(c), R.per_tick(s)}

def inv_new(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +f: Da.Fix, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +c: R.Rate, +d: R.Rate, +w: +List<S.Haul>, +fm: Da.Firm(f),
  +s1: Ri.Side(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, 0n, 0n, 0n, S.seen(w, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(start_of(build), 0n, 0n))), +s2: Ri.Side(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, 0n, 0n, 0n, S.seen(w, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(start_of(build), 0n, 0n)))) ->
    Ri.Inv(Da.f_t(f), Ri.Aim{f, n, p, b, q}, Ri.Mind{start_of(build), 0n, 0n, 0n, 0n, c, d}, Ri.Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(start_of(build), 0n, 0n)}):
  ({==}, ({==}, ({==}, (fm, (dawn_new(build, so, f), (s1, s2))))))

def starts(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, gc: R.Rate, gd: R.Rate, +c: R.Rate, +s: R.Rate, +w: +List<S.Haul>, +top: R.Le(r, Tb.rate(90n)), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd),
  +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}), +qb: Fe.Belt(o, g, 43003360, v, 5n, 12n), +sb: Fe.Belt(o, g, 18790482, u, 12n, 28n), +seven: T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o)),
  +set: M.Both(M.Yes(S.settles(S.seen(w, 0n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gc), 0n)), M.Yes(S.settles(S.seen(w, 1n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gd), 0n)))) ->
    Ri.Inv(t, O.aim(t, l, r, o, g, v, u, gc, gd), mind(build, so, c, s), Ri.Ride{w, O.plant0(t, l, c, s), state0(build, so)}):
  match gc gd:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      (x, y) = set
      +f = O.fix_of(t, l, r, o, g, v, u)
      +p2 = {Nat.add(p, Nat.mul(59n, 1n+p)) : Nat}
      +q2 = {Nat.add(q, Nat.mul(59n, 1n+q)) : Nat}
      O.inv_as(Da.f_t(f), t, Ri.Aim{f, a, p2, b, q2}, O.aim(t, l, r, o, g, v, u, R.Rate{a, p}, R.Rate{b, q}), Ri.Mind{start_of(build), 0n, 0n, 0n, 0n, R.per_tick(c), R.per_tick(s)}, mind(build, so, c, s),
        Ri.Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), R.per_tick(c), R.per_tick(s)), Po.state(start_of(build), 0n, 0n)}, Ri.Ride{w, O.plant0(t, l, c, s), state0(build, so)}, {==}, {==}, {==}, {==},
        inv_new(build, so, f, a, p2, b, q2, R.per_tick(c), R.per_tick(s), w, O.firm(t, l, r, o, g, v, u, top, qb, sb, seven),
          O.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 40n), a, p2, S.seen(w, 0n, O.plant0(t, l, c, s), state0(build, so)), O.under_one(a, p, oc), O.coal_use(r, R.Rate{a, p}, hc), x),
          O.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 20n), b, q2, S.seen(w, 1n, O.plant0(t, l, c, s), state0(build, so)), O.under_one(b, q, od), O.sand_use(r, R.Rate{b, q}, hd), y)))

def settled0(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +w: +List<S.Haul>, fair: S.Fair([R.per_tick(gc), R.per_tick(gd)], w, O.plant0(t, l, c, s), state0(build, so))) ->
    M.Both(M.Yes(S.settles(S.seen(w, 0n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gc), 0n)), M.Yes(S.settles(S.seen(w, 1n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gd), 0n))):
  O.both_settled(S.settles(S.seen(w, 0n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gc), 0n), S.settles(S.seen(w, 1n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gd), 0n), R.per_tick(gc), R.per_tick(gd), w, O.plant0(t, l, c, s), state0(build, so), {==}, {==}, fair)

def live0(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{O.plant0(t, l, c, s), state0(build, so)}

def steady_any(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +top: R.Le(r, Tb.rate(90n)), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}), +qb: Fe.Belt(o, g, 43003360, v, 5n, 12n), +sb: Fe.Belt(o, g, 18790482, u, 12n, 28n), +seven: T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o))) ->
    Up.SteadyAny(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  ((Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 477n)), Ri.coal_most(O.aim(M.Nominal{}, l, r, o, g, v, u, gc, gd))), +w => fair =>
      O.silicon_from(r, O.aim(M.Nominal{}, l, r, o, g, v, u, gc, gd), mind(build, so, c, s), w, O.plant0(M.Nominal{}, l, c, s), state0(build, so), O.aim_owes(M.Nominal{}, l, r, o, g, v, u, gc, gd), O.aim_part(M.Nominal{}, l, r, o, g, v, u, gc, gd),
        starts(build, so, M.Nominal{}, l, r, o, g, v, u, gc, gd, c, s, w, top, hc, hd, oc, od, qb, sb, seven, settled0(build, so, M.Nominal{}, l, gc, gd, c, s, w, fair)))),
    (Nat.mul(20n, Ri.coal_most(O.aim(M.Float{}, l, r, o, g, v, u, gc, gd))), +w => fair =>
      O.labour_from(r, O.aim(M.Float{}, l, r, o, g, v, u, gc, gd), mind(build, so, c, s), w, O.plant0(M.Float{}, l, c, s), state0(build, so), O.aim_owes(M.Float{}, l, r, o, g, v, u, gc, gd), O.aim_part(M.Float{}, l, r, o, g, v, u, gc, gd),
        starts(build, so, M.Float{}, l, r, o, g, v, u, gc, gd, c, s, w, top, hc, hd, oc, od, qb, sb, seven, settled0(build, so, M.Float{}, l, gc, gd, c, s, w, fair)))))

def three_by(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +r: R.Rate, +le: R.Le(r, Tb.rate(90n)), +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, g: K.Enough(Tb.base_of(G.three()), r, gc, gd), +l: B.Luck) ->
    Up.SteadyAny(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  (x, y) = g
  (a, b) = x
  (o, q) = y
  steady_any(build, so, l, r, M.one(), M.gap(), T.val(43003328), T.val(18790450), gc, gd, c, s, le, a, b, R.trans(gc, Tb.first_cap(Tb.base_of(G.three())), R.Rate{30n, 0n}, o, {==}), R.trans(gd, Tb.second_cap(Tb.base_of(G.three())), R.Rate{30n, 0n}, q, {==}), Fe.quick_belt(), Fe.slow_belt(), Fe.quick_seven())

def begins(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {live0(build, so, t, l, c, s) == Bd.begin(G.three(), c, s, t, l, build) : B.Live}:
  Equal.cong(B.Live, B.Live, x => L.reorder(x, build), O.live0(t, l, c, s), K.begin(G.three(), c, s, t, l), O.begin_is(t, l, c, s))

# ThreeAny.three_any for every order of the blocks: the smelters, the unloader,
# the belts of the print, those outside that bring the supply and those behind
# the outlets.
law built_three:
  Bd.AnyBuilt(G.three(), Tb.rate(90n), filed())

def built_three():
  +build => +so => +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    O.any_as(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), Bd.begin(G.three(), c, s, M.Nominal{}, l, build), Bd.begin(G.three(), c, s, M.Float{}, l, build), r,
      [R.per_tick(gc), R.per_tick(gd)], S.asked(Tb.made(G.three(), gc, gd)), begins(build, so, M.Nominal{}, l, c, s), begins(build, so, M.Float{}, l, c, s), O.asks(gc, gd),
      three_by(build, so, r, le, c, s, gc, gd, g, l))
