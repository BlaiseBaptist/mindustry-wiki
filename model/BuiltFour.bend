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
import ./FourBelt.bend as Fb
import ./FourBoard.bend as F
import ./FourBooks.bend as Bo
import ./FourDawn.bend as Da
import ./FourFacts.bend as Ff
import ./FourNight.bend as Fn
import ./FourOrder.bend as Fo
import ./FourPour.bend as Po
import ./FourPrint.bend as Pr
import ./FourRide.bend as Ri
import ./FourSmelters.bend as O
import ./FourStart.bend as Go
import ./FourSums.bend as Su
import ./FourTick.bend as Tk
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Rate.bend as R
import ./Stock.bend as St
import ./Table.bend as Tb
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# The 6x4 with four smelters keeps up in whatever order its blocks were built
# (built_four). Written by explore/audit/built.py from the last part of
# FourSmelters.bend; only the start differs. The invariant asks that each block
# is in the order once, but for the belts that sleep (FourOrder.Ord).

def filed() -> +List<Nat>:
  [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 11n, 12n, 13n, 14n, 15n, 16n]

def start_of(+build: +List<Nat>) -> Da.Past:
  Da.Past{F.Z{O.new_pot(), O.new_pot(), O.new_pot(), O.new_pot(), O.new_tank(), O.new_tank(), O.new_tank(), O.new_tank(), O.new_sides(), O.new_sides(), O.new_strip(), O.new_strip(), 0n, 0n, Nil{}, 0n}, F.Cold{},
    build, 0n, 0n, 0n, 0n}

def below() -> M.Listed(17n, filed()):
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))))))))

def seen(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +k: Nat) -> {L.count(filed(), k) == L.count(build, k) : Nat}:
  Equal.sym(Nat, L.count(build, k), L.count(filed(), k), Bu.count_same(build, filed(), k, so))

def all_known() -> Or.All(~(k => Fo.known(k)), filed()):
  ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{}))))))))))))))

def ord_new(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), ) -> Fo.Ord(Da.p_todo(start_of(build)), Nil{}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n):
  (((%seen(build, so, 0n) : {Nat.add(_, 0n) == 1n : Nat}; {==}), {==}),
    (((%seen(build, so, 1n) : {Nat.add(_, 0n) == 1n : Nat}; {==}), {==}),
    (((%seen(build, so, 2n) : {Nat.add(_, 0n) == 1n : Nat}; {==}), {==}),
    (((%seen(build, so, 3n) : {Nat.add(_, 0n) == 1n : Nat}; {==}), {==}),
    (((%seen(build, so, 4n) : {Nat.add(_, 0n) == 1n : Nat}; {==}), {==}),
    (((%seen(build, so, 5n) : {Nat.add(_, 0n) == 1n : Nat}; {==}), {==}),
    (((%seen(build, so, 11n) : {Nat.add(_, 0n) == 1n : Nat}; {==}), {==}),
    (((%seen(build, so, 12n) : {Nat.add(_, 0n) == 1n : Nat}; {==}), {==}),
    ((%seen(build, so, 8n) : {Nat.add(0n, Nat.add(_, 0n)) == 1n : Nat}; {==}),
    ((%seen(build, so, 9n) : {Nat.add(0n, Nat.add(_, 0n)) == 1n : Nat}; {==}),
    ((%seen(build, so, 13n) : {Nat.add(0n, Nat.add(_, 0n)) == 1n : Nat}; {==}),
    ((%seen(build, so, 14n) : {Nat.add(0n, Nat.add(_, 0n)) == 1n : Nat}; {==}),
    (Bu.all_same(~(k => Fo.known(k)), build, filed(), so, all_known()), (Unit{},
    (%Equal.sym(Nat, M.len(build), 14n, Bu.len_same(build, filed(), 17n, so, below())) : T.Le(Nat.add(0n, Nat.add(0n, Nat.add(0n, Nat.add(0n, Nat.add(_, 0n))))), 14n); {==})))))))))))))))

def dawn_new(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +f: Da.Fix, +few: T.Le(Da.f_owed(f), Nat.mul(4n, Da.f_m(f)))) -> Da.Dawn(f, start_of(build)):
  (O.pot_new(Da.f_t(f)), (O.pot_new(Da.f_t(f)), (O.pot_new(Da.f_t(f)), (O.pot_new(Da.f_t(f)),
    ({==}, (O.coal_new(Da.f_m(f), Da.f_owed(f), few), (({==}, {==}), (A.zero_le(Nat.mul(5n, Da.coal_worth(f))), ({==}, (O.sand_new(Da.f_m(f), Da.f_owed(f), few), (({==}, {==}), (A.zero_le(Nat.mul(5n, Da.sand_worth(f))),
      ((%seen(build, so, 8n) : Fn.Halves(False{}, 3n, 0n, 0n, 39n, 39n, 0n, 0n, 0n, _); O.half_new()), ((%seen(build, so, 9n) : Fn.Halves(False{}, 3n, 0n, 0n, 39n, 39n, 0n, 0n, 0n, _); O.half_new()), (O.lane_new(Da.f_o(f), Da.f_v(f)), (O.lane_new(Da.f_o(f), Da.f_v(f)), (O.books_new(Da.f_t(f)), (ord_new(build, so), {==}))))))))))))))))))

def state0(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), ) -> B.State:
  Po.state(start_of(build), 0n, 0n)

def mind(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +c: R.Rate, +s: R.Rate) -> Ri.Mind:
  Ri.Mind{start_of(build), 0n, 0n, 0n, 0n, R.per_tick(c), R.per_tick(s)}

def inv_new(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +f: Da.Fix, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +c: R.Rate, +d: R.Rate, +w: +List<S.Haul>, +fm: Da.Firm(f),
  +s1: Ri.Side(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, 0n, 0n, 0n, S.seen(w, 0n, F.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(start_of(build), 0n, 0n))), +s2: Ri.Side(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, 0n, 0n, 0n, S.seen(w, 1n, F.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(start_of(build), 0n, 0n)))) ->
    Ri.Inv(Da.f_t(f), Ri.Aim{f, n, p, b, q}, Ri.Mind{start_of(build), 0n, 0n, 0n, 0n, c, d}, Ri.Ride{w, F.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(start_of(build), 0n, 0n)}):
  ({==}, ({==}, ({==}, (fm, (({==}, {==}), (dawn_new(build, so, f, Da.firm_few(f, fm)), (s1, s2)))))))

def starts(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, gc: R.Rate, gd: R.Rate, +c: R.Rate, +s: R.Rate, +w: +List<S.Haul>, +top: R.Le(r, Tb.rate(120n)), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd),
  +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}), +qb: Fe.Belt(o, g, 43003360, v, 5n, 12n),
  +set: M.Both(M.Yes(S.settles(S.seen(w, 0n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gc), 0n)), M.Yes(S.settles(S.seen(w, 1n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gd), 0n)))) ->
    Ri.Inv(t, O.aim(t, l, r, o, g, v, gc, gd), mind(build, so, c, s), Ri.Ride{w, O.plant0(t, l, c, s), state0(build, so)}):
  match gc gd:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      (x, y) = set
      +f = O.fix_of(t, l, r, o, g, v)
      +p2 = {Nat.add(p, Nat.mul(59n, 1n+p)) : Nat}
      +q2 = {Nat.add(q, Nat.mul(59n, 1n+q)) : Nat}
      O.inv_as(Da.f_t(f), t, Ri.Aim{f, a, p2, b, q2}, O.aim(t, l, r, o, g, v, R.Rate{a, p}, R.Rate{b, q}), Ri.Mind{start_of(build), 0n, 0n, 0n, 0n, R.per_tick(c), R.per_tick(s)}, mind(build, so, c, s),
        Ri.Ride{w, F.plant(Da.f_t(f), Da.f_l(f), R.per_tick(c), R.per_tick(s)), Po.state(start_of(build), 0n, 0n)}, Ri.Ride{w, O.plant0(t, l, c, s), state0(build, so)}, {==}, {==}, {==}, {==},
        inv_new(build, so, f, a, p2, b, q2, R.per_tick(c), R.per_tick(s), w, O.firm(t, l, r, o, g, v, top, qb),
          O.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 40n), a, p2, S.seen(w, 0n, O.plant0(t, l, c, s), state0(build, so)), O.under_one(a, p, oc), O.coal_use(r, R.Rate{a, p}, hc), x),
          O.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 20n), b, q2, S.seen(w, 1n, O.plant0(t, l, c, s), state0(build, so)), O.under_one(b, q, od), O.sand_use(r, R.Rate{b, q}, hd), y)))

def settled0(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +w: +List<S.Haul>, fair: S.Fair([R.per_tick(gc), R.per_tick(gd)], w, O.plant0(t, l, c, s), state0(build, so))) ->
    M.Both(M.Yes(S.settles(S.seen(w, 0n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gc), 0n)), M.Yes(S.settles(S.seen(w, 1n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gd), 0n))):
  O.both_settled(S.settles(S.seen(w, 0n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gc), 0n), S.settles(S.seen(w, 1n, O.plant0(t, l, c, s), state0(build, so)), R.per_tick(gd), 0n), R.per_tick(gc), R.per_tick(gd), w, O.plant0(t, l, c, s), state0(build, so), {==}, {==}, fair)

def live0(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{O.plant0(t, l, c, s), state0(build, so)}

def steady_any(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +top: R.Le(r, Tb.rate(120n)), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}), +qb: Fe.Belt(o, g, 43003360, v, 5n, 12n)) ->
    Up.SteadyAny(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  ((Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 556n)), Ri.coal_most(O.aim(M.Nominal{}, l, r, o, g, v, gc, gd))), +w => fair =>
      O.silicon_from(r, O.aim(M.Nominal{}, l, r, o, g, v, gc, gd), mind(build, so, c, s), w, O.plant0(M.Nominal{}, l, c, s), state0(build, so), O.aim_owes(M.Nominal{}, l, r, o, g, v, gc, gd), O.aim_part(M.Nominal{}, l, r, o, g, v, gc, gd),
        starts(build, so, M.Nominal{}, l, r, o, g, v, gc, gd, c, s, w, top, hc, hd, oc, od, qb, settled0(build, so, M.Nominal{}, l, gc, gd, c, s, w, fair)))),
    (Nat.mul(20n, Ri.coal_most(O.aim(M.Float{}, l, r, o, g, v, gc, gd))), +w => fair =>
      O.labour_from(r, O.aim(M.Float{}, l, r, o, g, v, gc, gd), mind(build, so, c, s), w, O.plant0(M.Float{}, l, c, s), state0(build, so), O.aim_owes(M.Float{}, l, r, o, g, v, gc, gd), O.aim_part(M.Float{}, l, r, o, g, v, gc, gd),
        starts(build, so, M.Float{}, l, r, o, g, v, gc, gd, c, s, w, top, hc, hd, oc, od, qb, settled0(build, so, M.Float{}, l, gc, gd, c, s, w, fair)))))

def four_by(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +r: R.Rate, +le: R.Le(r, Tb.rate(120n)), +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, g: K.Enough(Tb.base_of(Pr.four()), r, gc, gd), +l: B.Luck) ->
    Up.SteadyAny(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  (x, y) = g
  (a, b) = x
  (o, q) = y
  steady_any(build, so, l, r, M.one(), M.gap(), T.val(43003328), gc, gd, c, s, le, a, b, R.trans(gc, Tb.first_cap(Tb.base_of(Pr.four())), R.Rate{30n, 0n}, o, {==}), R.trans(gd, Tb.second_cap(Tb.base_of(Pr.four())), R.Rate{30n, 0n}, q, {==}), Fe.quick_belt())

def begins(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {live0(build, so, t, l, c, s) == Bd.begin(Pr.four(), c, s, t, l, build) : B.Live}:
  Equal.cong(B.Live, B.Live, x => L.reorder(x, build), O.live0(t, l, c, s), K.begin(Pr.four(), c, s, t, l), O.begin_is(t, l, c, s))

# FourSmelters.four_any for every order of the blocks: those of the print and
# those outside its ports.
law built_four:
  Bd.AnyBuilt(Pr.four(), Tb.rate(120n), filed())

def built_four():
  +build => +so => +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    O.any_as(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), Bd.begin(Pr.four(), c, s, M.Nominal{}, l, build), Bd.begin(Pr.four(), c, s, M.Float{}, l, build), r,
      [R.per_tick(gc), R.per_tick(gd)], S.asked(Tb.made(Pr.four(), gc, gd)), begins(build, so, M.Nominal{}, l, c, s), begins(build, so, M.Float{}, l, c, s), O.asks(gc, gd),
      four_by(build, so, r, le, c, s, gc, gd, g, l))
