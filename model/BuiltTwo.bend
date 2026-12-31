import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Built.bend as Bu
import ./BuiltUp.bend as Bd
import ./Cycle.bend as C
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./RowRuns.bend as Row
import ./Table.bend as Tb
import ./Timing.bend as T
import ./TwoAny.bend as O
import ./TwoRuns.bend as Two

# The 2x6 with two smelters keeps up in whatever order its blocks were built
# (built_two). Written by explore/audit/built.py from the last part of
# TwoAny.bend; only the start differs. TwoRuns' invariant asks of the order how
# often each block is in it, and that is the same in any other order.

def filed() -> +List<Nat>:
  [0n, 1n, 3n, 6n, 7n, 8n, 9n, 10n]

def start_of(+build: +List<Nat>) -> Two.U:
  Two.U{Two.z0(), build, 0n, 0n, 0n, False{}, False{}}

def below() -> M.Listed(11n, filed()):
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))

def is_sum(~k: Nat, xs: +List<Nat>) -> {Two.total(k, xs) == Bu.sum(~(x => Two.wt(k, x)), xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(Two.wt(k, x), z), Two.total(k, r), Bu.sum(~(y => Two.wt(k, y)), r), is_sum(~k, r))

def as_filed(~k: Nat, +build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed()))) -> {Two.total(k, filed()) == Two.total(k, build) : Nat}:
  Equal.sym(Nat, Two.total(k, build), Two.total(k, filed()),
    Equal.trans(Nat, Two.total(k, build), Bu.sum(~(x => Two.wt(k, x)), build), Two.total(k, filed()), is_sum(~k, build),
      Equal.trans(Nat, Bu.sum(~(x => Two.wt(k, x)), build), Bu.sum(~(x => Two.wt(k, x)), filed()), Two.total(k, filed()),
        Bu.sum_same(~(x => Two.wt(k, x)), build, filed(), 11n, so, below()),
        Equal.sym(Nat, Two.total(k, filed()), Bu.sum(~(x => Two.wt(k, x)), filed()), is_sum(~k, filed())))))

def counted(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed()))) -> Two.Ord(44n, Two.P0{}, 0n, Two.P0{}, 0n, Two.P0{}, 0n, Nil{}, build):
  %as_filed(~0n, build, so) : Two.Ordn(44n, Two.P0{}, 0n, Two.P0{}, 0n, Two.P0{}, 0n, _, Two.total(1n, build), Two.total(3n, build), Two.total(6n, build), Two.total(7n, build), Two.total(11n, build), Two.total(12n, build), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %as_filed(~1n, build, so) : Two.Ordn(44n, Two.P0{}, 0n, Two.P0{}, 0n, Two.P0{}, 0n, Two.total(0n, filed()), _, Two.total(3n, build), Two.total(6n, build), Two.total(7n, build), Two.total(11n, build), Two.total(12n, build), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %as_filed(~3n, build, so) : Two.Ordn(44n, Two.P0{}, 0n, Two.P0{}, 0n, Two.P0{}, 0n, Two.total(0n, filed()), Two.total(1n, filed()), _, Two.total(6n, build), Two.total(7n, build), Two.total(11n, build), Two.total(12n, build), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %as_filed(~6n, build, so) : Two.Ordn(44n, Two.P0{}, 0n, Two.P0{}, 0n, Two.P0{}, 0n, Two.total(0n, filed()), Two.total(1n, filed()), Two.total(3n, filed()), _, Two.total(7n, build), Two.total(11n, build), Two.total(12n, build), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %as_filed(~7n, build, so) : Two.Ordn(44n, Two.P0{}, 0n, Two.P0{}, 0n, Two.P0{}, 0n, Two.total(0n, filed()), Two.total(1n, filed()), Two.total(3n, filed()), Two.total(6n, filed()), _, Two.total(11n, build), Two.total(12n, build), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %as_filed(~11n, build, so) : Two.Ordn(44n, Two.P0{}, 0n, Two.P0{}, 0n, Two.P0{}, 0n, Two.total(0n, filed()), Two.total(1n, filed()), Two.total(3n, filed()), Two.total(6n, filed()), Two.total(7n, filed()), _, Two.total(12n, build), 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  %as_filed(~12n, build, so) : Two.Ordn(44n, Two.P0{}, 0n, Two.P0{}, 0n, Two.P0{}, 0n, Two.total(0n, filed()), Two.total(1n, filed()), Two.total(3n, filed()), Two.total(6n, filed()), Two.total(7n, filed()), Two.total(11n, filed()), _, 0n, 0n, 0n, 0n, 0n, 0n, 0n)
  Two.order_new()

def run_of(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate, +build: +List<Nat>) -> Two.Run:
  Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)}, start_of(build)}

def aimed_new(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +r: R.Rate, +c: R.Rate, +s: R.Rate, +top: R.Le(r, R.Rate{3n, 0n}), +hc: R.Le(r, c), +hs: R.Le(R.scale(2n, r), s)) -> Two.aimed(t, Two.aim_of(r, c, s, l), Two.new_far(), run_of(t, l, c, s, build)):
  ({==}, (Two.per_some(r), (Two.two_full(r, top), (Two.coal_use(r, c, hc), (Two.sand_use(r, s, hs),
    (Two.clock_new(t), (Two.clock_new(t), (Two.store_new_c(H.per_of(r), H.owed_of(r), R.per_tick(c)), (Two.store_new_s(H.per_of(r), H.owed_of(r), R.per_tick(s)),
      (Inr{{==}}, (Two.outlet_new(), ({==}, counted(build, so)))))))))))))

def live0(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{O.plant(t, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build))}

def mind0(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +c: R.Rate, +s: R.Rate) -> O.Mind:
  O.Mind{Two.new_far(), 0n, 0n, 0n, 0n, start_of(build), R.per_tick(c), R.per_tick(s)}

def starts(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +r: R.Rate, gc: R.Rate, gd: R.Rate, +c: R.Rate, +s: R.Rate, +w: +List<S.Haul>, +top: R.Le(r, R.Rate{3n, 0n}), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd),
  +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}),
  +set: M.Both(M.Yes(S.settles(S.seen(w, 0n, O.plant(t, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build))), R.per_tick(gc), 0n)),
    M.Yes(S.settles(S.seen(w, 1n, O.plant(t, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build))), R.per_tick(gd), 0n)))) ->
    O.Inv(t, Two.aim_of(r, gc, gd, l), mind0(build, so, c, s), O.Ride{w, O.plant(t, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build))}):
  match gc gd:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      (x, y) = set
      ({==}, ((O.under_one(a, p, oc), O.under_one(b, q, od)), ((A.zero_le(Nat.add(p, Nat.mul(59n, 1n+p))), (Inl{{==}}, x)), ((A.zero_le(Nat.add(q, Nat.mul(59n, 1n+q))), (Inl{{==}}, y)),
        ({==}, ({==}, aimed_new(build, so, t, l, r, R.Rate{a, p}, R.Rate{b, q}, top, hc, hd)))))))

def steady_any(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +l: B.Luck, +r: R.Rate, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +top: R.Le(r, R.Rate{3n, 0n}), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n})) -> Up.SteadyAny(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  +e = {Two.aim_of(r, gc, gd, l) : Two.Aim}
  ((Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 400n)), Two.coal_most(e)), +w => fair =>
      O.silicon_from(r, e, mind0(build, so, c, s), w, O.plant(M.Nominal{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build)), {==}, {==}, starts(build, so, M.Nominal{}, l, r, gc, gd, c, s, w, top, hc, hd, oc, od,
        O.both_settled(S.settles(S.seen(w, 0n, O.plant(M.Nominal{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build))), R.per_tick(gc), 0n), S.settles(S.seen(w, 1n, O.plant(M.Nominal{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build))), R.per_tick(gd), 0n), R.per_tick(gc), R.per_tick(gd), w, O.plant(M.Nominal{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build)), {==}, {==}, fair)))),
    (Nat.mul(20n, Two.coal_most(e)), +w => fair =>
      O.labour_from(r, e, mind0(build, so, c, s), w, O.plant(M.Float{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build)), {==}, {==}, starts(build, so, M.Float{}, l, r, gc, gd, c, s, w, top, hc, hd, oc, od,
        O.both_settled(S.settles(S.seen(w, 0n, O.plant(M.Float{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build))), R.per_tick(gc), 0n), S.settles(S.seen(w, 1n, O.plant(M.Float{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build))), R.per_tick(gd), 0n), R.per_tick(gc), R.per_tick(gd), w, O.plant(M.Float{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(start_of(build)), {==}, {==}, fair)))))

def two_by(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +r: R.Rate, +le: R.Le(r, R.Rate{3n, 0n}), +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, g: K.Enough(Tb.base_of(Tb.chosen(2n)), r, gc, gd), +l: B.Luck) ->
    Up.SteadyAny(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  (x, y) = g
  (a, b) = x
  (o, q) = y
  steady_any(build, so, l, r, gc, gd, c, s, le, a, b, R.trans(gc, Tb.first_cap(Tb.base_of(Tb.chosen(2n))), R.Rate{30n, 0n}, o, {==}), R.trans(gd, Tb.second_cap(Tb.base_of(Tb.chosen(2n))), R.Rate{30n, 0n}, q, {==}))

def begins(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {live0(build, so, t, l, c, s) == Bd.begin(Tb.chosen(2n), c, s, t, l, build) : B.Live}:
  Equal.cong(B.Live, B.Live, x => L.reorder(x, build), O.live0(t, l, c, s), K.begin(Tb.chosen(2n), c, s, t, l), O.start_is(t, l, c, s))

# TwoAny.two_any for every order of the blocks: the smelters, the belts of the
# print, those outside that bring the supply and the one behind the outlet.
law built_two:
  Bd.AnyBuilt(Tb.chosen(2n), Tb.rate(Tb.units_at(2n)), filed())

def built_two():
  +build => +so => +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    O.any_as(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), Bd.begin(Tb.chosen(2n), c, s, M.Nominal{}, l, build), Bd.begin(Tb.chosen(2n), c, s, M.Float{}, l, build), r,
      [R.per_tick(gc), R.per_tick(gd)], S.asked(Tb.made(Tb.chosen(2n), gc, gd)), begins(build, so, M.Nominal{}, l, c, s), begins(build, so, M.Float{}, l, c, s), O.asks(gc, gd),
      two_by(build, so, r, R.trans(r, Tb.rate(Tb.units_at(2n)), R.Rate{3n, 0n}, le, {==}), c, s, gc, gd, g, l))
