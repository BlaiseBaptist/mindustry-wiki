import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./FiveBelt.bend as G
import ./FiveBoard.bend as P5
import ./FiveBooks.bend as Bs
import ./FiveDays.bend as Dy
import ./FiveDusk.bend as Du
import ./FiveFacts.bend as Ff
import ./FiveFar.bend as Fa
import ./FiveGear.bend as Ge
import ./FiveKay.bend as Co
import ./FiveLanes.bend as Fl
import ./FiveNew.bend as Nw
import ./FiveOpen.bend as Op
import ./FiveRide.bend as R5
import ./FiveSeam.bend as Se
import ./FiveStart.bend as F5
import ./FiveState.bend as F
import ./FiveTick.bend as Tk
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Table.bend as Tb
import ./ThreeAny.bend as An
import ./ThreeFeed.bend as Fe
import ./ThreeRide.bend as Ri
import ./Timing.bend as T

# The 7x4 of 28 tiles and cost 440 with five smelters (FiveBelt.five) keeps up at
# every rate up to 7.5 silicon a second, however unevenly coal and sand come.
#
# Open arguments, all stated in FiveSeam: the invariants Coal and Sand and what
# they have to show (Starts, CoalVisits, SandVisits, Turns, Bounds).

# ---- From work to silicon a second ----

def silicon_from(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  +r: R.Rate, +a: R5.Aim, +g: R5.Mind, +w: +List<S.Haul>, +m: B.Plant, +s: B.State, +eo: {R5.owes(a) == H.owed_of(r) : Nat}, +ep: {R5.part(a) == H.per_of(r) : Nat}, +i: R5.Inv(~Coal, ~Sand, M.Nominal{}, a, g, Ri.Ride{w, m, s}), +lim: Nat, +lo: T.Le(195n, lim), bd: Fa.Bounds(~Sand, lim)) ->
    I.covers(Nat.mul(R.num(R.per_tick(r)), S.ticks(w)), Nat.add(Nat.mul(R.den(R.per_tick(r)), Nat.mul(1n, S.gained(~B.silicon, w, m, s))), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 857n)), Fa.most(lim, a)))):
  +x = {Ri.Ride{w, m, s} : Ri.Ride}
  +t = S.ticks(w)
  +v = {C.made(~Ri.Ride, ~Ri.next, ~(z => R5.labour(M.Nominal{}, Ri.now(z))), t, x) : Nat}
  An.silicon_least(r, t, v, C.made(~Ri.Ride, ~Ri.next, ~(z => B.silicon(Ri.now(z))), t, x), S.gained(~B.silicon, w, m, s), Fa.most(lim, a), 857n,
    (%eo : T.Le(Nat.mul(_, t), Nat.add(Nat.mul(H.per_of(r), v), Fa.most(lim, a)));
     %ep : T.Le(Nat.mul(R5.owes(a), t), Nat.add(Nat.mul(_, v), Fa.most(lim, a)));
     Fa.behind(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, ~M.Nominal{}, t, a, g, x, i, lim, lo, bd)),
    Fa.sells(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, a, g, x, i)(t), Ri.made_gained(~B.silicon, w, m, s))

def labour_from(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  +r: R.Rate, +a: R5.Aim, +g: R5.Mind, +w: +List<S.Haul>, +m: B.Plant, +s: B.State, +eo: {R5.owes(a) == H.owed_of(r) : Nat}, +ep: {R5.part(a) == H.per_of(r) : Nat}, +i: R5.Inv(~Coal, ~Sand, M.Float{}, a, g, Ri.Ride{w, m, s}), +lim: Nat, +lo: T.Le(195n, lim), bd: Fa.Bounds(~Sand, lim)) ->
    I.covers(Nat.mul(R.num(R.per_tick(T.labour(r))), S.ticks(w)), Nat.add(Nat.mul(R.den(R.per_tick(T.labour(r))), Nat.mul(1n, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s))), Nat.mul(20n, Fa.most(lim, a)))):
  +x = {Ri.Ride{w, m, s} : Ri.Ride}
  +t = S.ticks(w)
  +v = {C.made(~Ri.Ride, ~Ri.next, ~(z => R5.labour(M.Float{}, Ri.now(z))), t, x) : Nat}
  An.labour_least(r, t, v, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s), Fa.most(lim, a),
    (%eo : T.Le(Nat.mul(_, t), Nat.add(Nat.mul(H.per_of(r), v), Fa.most(lim, a)));
     %ep : T.Le(Nat.mul(R5.owes(a), t), Nat.add(Nat.mul(_, v), Fa.most(lim, a)));
     Fa.behind(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, ~M.Float{}, t, a, g, x, i, lim, lo, bd)),
    Ri.made_gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s))

# ---- The start ----

def fifteens(+d: Nat) -> T.Le(Nat.mul(150n, d), Nat.mul(Nat.mul(5n, Nat.mul(3n, d)), 10n)):
  %A.mul_comm(10n, Nat.mul(5n, Nat.mul(3n, d))) : T.Le(Nat.mul(150n, d), _)
  T.lin(T.Claim{T.Times{150n, T.V{0n}}, T.Times{10n, T.Times{5n, T.Times{3n, T.V{0n}}}}}, [], [d], Unit{}, {==})

def owed_most(+n: Nat, +d: Nat, +h: T.Le(Nat.mul(n, 20n), Nat.mul(150n, d))) -> T.Le(Nat.mul(2n, n), Nat.mul(5n, Nat.mul(3n, d))):
  R.le_mul_cancel(Nat.mul(2n, n), Nat.mul(5n, Nat.mul(3n, d)), 9n,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Times{20n, T.V{2n}}}, T.Claim{T.Times{20n, T.V{2n}}, T.Times{150n, T.V{3n}}}, T.Claim{T.Times{150n, T.V{3n}}, T.V{1n}}],
      [Nat.mul(Nat.mul(2n, n), 10n), Nat.mul(Nat.mul(5n, Nat.mul(3n, d)), 10n), n, d],
      (Fe.tens(n), ((%A.mul_comm(n, 20n) : T.Le(_, Nat.mul(150n, d))
        h), (fifteens(d), Unit{}))), {==}))

# r is at most 7.5 a second: five smelters craft once in 40 ticks each.
def five_full(r: R.Rate, +h: R.Le(r, Tb.rate(150n))) -> T.Le(H.owed_of(r), Nat.mul(5n, H.per_of(r))):
  match r:
    case R.Rate{+a, +p}:
      owed_most(a, 1n+p, h)

def aim(+t: M.Timing, +l: B.Luck, +r: R.Rate, +q: Fl.Gear, +d: Co.Gear, gc: R.Rate, gd: R.Rate) -> R5.Aim:
  match gc gd:
    case R.Rate{+a, +p} R.Rate{+b, +u}:
      R5.Aim{Du.Fix{t, l, q, d}, H.per_of(r), H.owed_of(r), a, Nat.add(p, Nat.mul(59n, 1n+p)), b, Nat.add(u, Nat.mul(59n, 1n+u))}

def first(+l: B.Luck, +m: Nat) -> Dy.Past:
  Dy.Past{F.Cold{}, 0n, Nw.new_z(l), Nat.mul(195n, m), 0n, 0n}

def mind(+l: B.Luck, +r: R.Rate, +c: R.Rate, +s: R.Rate) -> R5.Mind:
  R5.Mind{first(l, H.per_of(r)), Nw.all_todo(), 0n, 0n, 0n, 0n, R.per_tick(c), R.per_tick(s)}

def plant0(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> B.Plant:
  P5.plant(t, l, R.per_tick(c), R.per_tick(s))

def state0(+l: B.Luck) -> B.State:
  Tk.state(F.Cold{}, 0n, Nw.new_z(l), Nw.all_todo(), 0n, 0n)

def live0(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{plant0(t, l, c, s), state0(l)}

def Firm(+q: Fl.Gear, +d: Co.Gear) -> Data:
  M.Both(Fl.Fit(q), M.Both(Op.Room(q), M.Both(Co.Fit(d), T.Le(Nat.add(Nat.mul(7n, Co.d_v(d)), T.val(Co.d_g(d))), T.val(Co.d_o(d))))))

def starts(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +t: M.Timing, +l: B.Luck, +r: R.Rate, +q: Fl.Gear, +d: Co.Gear, gc: R.Rate, gd: R.Rate, +c: R.Rate, +s: R.Rate, +w: +List<S.Haul>, +top: R.Le(r, Tb.rate(150n)), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd),
  +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}), +fm: Firm(q, d),
  +set: M.Both(M.Yes(S.settles(S.seen(w, 0n, plant0(t, l, c, s), state0(l)), R.per_tick(gc), 0n)), M.Yes(S.settles(S.seen(w, 1n, plant0(t, l, c, s), state0(l)), R.per_tick(gd), 0n)))) ->
    R5.Inv(~Coal, ~Sand, t, aim(t, l, r, q, d, gc, gd), mind(l, r, c, s), Ri.Ride{w, plant0(t, l, c, s), state0(l)}):
  match gc gd:
    case R.Rate{+a, +p} R.Rate{+b, +u}:
      (x, y) = set
      ({==}, ({==}, ({==}, ((fm, (An.per_some(r), (five_full(r, top), (Nw.dawn_new(Du.Fix{t, l, q, d}), ({==}, Inl{{==}}))))),
        (An.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 40n), a, Nat.add(p, Nat.mul(59n, 1n+p)), S.seen(w, 0n, plant0(t, l, c, s), state0(l)), An.under_one(a, p, oc), An.coal_use(r, R.Rate{a, p}, hc), x),
          An.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 20n), b, Nat.add(u, Nat.mul(59n, 1n+u)), S.seen(w, 1n, plant0(t, l, c, s), state0(l)), An.under_one(b, u, od), An.sand_use(r, R.Rate{b, u}, hd), y))))))

def aim_owes(+t: M.Timing, +l: B.Luck, +r: R.Rate, +q: Fl.Gear, +d: Co.Gear, gc: R.Rate, gd: R.Rate) -> {R5.owes(aim(t, l, r, q, d, gc, gd)) == H.owed_of(r) : Nat}:
  match gc gd:
    case R.Rate{a, p} R.Rate{b, u}:
      {==}

def aim_part(+t: M.Timing, +l: B.Luck, +r: R.Rate, +q: Fl.Gear, +d: Co.Gear, gc: R.Rate, gd: R.Rate) -> {R5.part(aim(t, l, r, q, d, gc, gd)) == H.per_of(r) : Nat}:
  match gc gd:
    case R.Rate{a, p} R.Rate{b, u}:
      {==}

def settled0(+t: M.Timing, +l: B.Luck, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +w: +List<S.Haul>, fair: S.Fair([R.per_tick(gc), R.per_tick(gd)], w, plant0(t, l, c, s), state0(l))) ->
    M.Both(M.Yes(S.settles(S.seen(w, 0n, plant0(t, l, c, s), state0(l)), R.per_tick(gc), 0n)), M.Yes(S.settles(S.seen(w, 1n, plant0(t, l, c, s), state0(l)), R.per_tick(gd), 0n))):
  An.both_settled(S.settles(S.seen(w, 0n, plant0(t, l, c, s), state0(l)), R.per_tick(gc), 0n), S.settles(S.seen(w, 1n, plant0(t, l, c, s), state0(l)), R.per_tick(gd), 0n), R.per_tick(gc), R.per_tick(gd), w, plant0(t, l, c, s), state0(l), {==}, {==}, fair)

# At any r up to 7.5 silicon a second, for any two guarantees that hold what r uses.
def steady_any(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  +lim: Nat, +lo: T.Le(195n, lim), bd: Fa.Bounds(~Sand, lim), bd2: Fa.Bounds(~Sand, lim), +l: B.Luck, +r: R.Rate, +q: Fl.Gear, +d: Co.Gear, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +top: R.Le(r, Tb.rate(150n)), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}), +fm: Firm(q, d)) ->
    Up.SteadyAny(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  ((Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 857n)), Fa.most(lim, aim(M.Nominal{}, l, r, q, d, gc, gd))), +w => fair =>
      silicon_from(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, r, aim(M.Nominal{}, l, r, q, d, gc, gd), mind(l, r, c, s), w, plant0(M.Nominal{}, l, c, s), state0(l), aim_owes(M.Nominal{}, l, r, q, d, gc, gd), aim_part(M.Nominal{}, l, r, q, d, gc, gd),
        starts(~Coal, ~Sand, M.Nominal{}, l, r, q, d, gc, gd, c, s, w, top, hc, hd, oc, od, fm, settled0(M.Nominal{}, l, gc, gd, c, s, w, fair)), lim, lo, bd)),
    (Nat.mul(20n, Fa.most(lim, aim(M.Float{}, l, r, q, d, gc, gd))), +w => fair =>
      labour_from(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, r, aim(M.Float{}, l, r, q, d, gc, gd), mind(l, r, c, s), w, plant0(M.Float{}, l, c, s), state0(l), aim_owes(M.Float{}, l, r, q, d, gc, gd), aim_part(M.Float{}, l, r, q, d, gc, gd),
        starts(~Coal, ~Sand, M.Float{}, l, r, q, d, gc, gd, c, s, w, top, hc, hd, oc, od, fm, settled0(M.Float{}, l, gc, gd, c, s, w, fair)), lim, lo, bd2)))

# ---- The print of the table ----

def begin_is(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {live0(t, l, c, s) == K.begin(G.five(), c, s, t, l) : B.Live}:
  Equal.sym(B.Live, K.begin(G.five(), c, s, t, l), live0(t, l, c, s), F5.init_is(t, l, c, s))

def asks(+c: R.Rate, +s: R.Rate) -> {[R.per_tick(c), R.per_tick(s)] == S.asked(Tb.made(G.five(), c, s)) : +List<R.Rate>}:
  {==}

def caps() -> M.Both(R.Le(Tb.first_cap(Tb.base_of(G.five())), R.Rate{30n, 0n}), R.Le(Tb.second_cap(Tb.base_of(G.five())), R.Rate{30n, 0n})):
  ({==}, {==})

# The belts' measures stay variables down to here: put in, they are numbers too
# large for the kernel to compare.
def steady_go(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  +lim: Nat, +lo: T.Le(195n, lim), bd: Fa.Bounds(~Sand, lim), bd2: Fa.Bounds(~Sand, lim), +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +sp: U32, +sg: U32, +sh: U32, +mid: U32, +v: Nat, +s2: U32, +v2: Nat, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +top: R.Le(r, Tb.rate(150n)), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}),
  +f1: Fl.Fit(Fl.Gear{o, g, sp, sg, sh, mid, v}), +f2: Op.Room(Fl.Gear{o, g, sp, sg, sh, mid, v}), +f3: Co.Fit(Co.Gear{o, g, s2, v2}), +f4: T.Le(Nat.add(Nat.mul(7n, v2), T.val(g)), T.val(o))) ->
    Up.SteadyAny(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  steady_any(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, lim, lo, bd, bd2, l, r, Fl.Gear{o, g, sp, sg, sh, mid, v}, Co.Gear{o, g, s2, v2}, gc, gd, c, s, top, hc, hd, oc, od, (f1, (f2, (f3, f4))))

def five_by(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  +lim: Nat, +lo: T.Le(195n, lim), bd: Fa.Bounds(~Sand, lim), bd2: Fa.Bounds(~Sand, lim), +r: R.Rate, +le: R.Le(r, Tb.rate(150n)), +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, g: K.Enough(Tb.base_of(G.five()), r, gc, gd), +l: B.Luck) ->
    Up.SteadyAny(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  (x, y) = g
  (a, b) = x
  (o, u) = y
  steady_go(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, lim, lo, bd, bd2, l, r, M.one(), M.gap(), 18790482, M.side_gap(), 375809633, M.middle(), T.val(18790450), 43003360, T.val(43003328), gc, gd, c, s, le, a, b,
    R.trans(gc, Tb.first_cap(Tb.base_of(G.five())), R.Rate{30n, 0n}, o, {==}), R.trans(gd, Tb.second_cap(Tb.base_of(G.five())), R.Rate{30n, 0n}, u, {==}), Ge.slow_fits(), Ge.slow_room(), Ge.quick_fits(), Fe.quick_seven())

# The claim, once the two halves are there. lim: how many ticks the smelters may
# be behind, the 195 of the start included (1230 for now). bd and bd2 are the same bound, asked
# for twice as it is used for each timing.
def five_from(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  +lim: Nat, +lo: T.Le(195n, lim), bd: Fa.Bounds(~Sand, lim), bd2: Fa.Bounds(~Sand, lim)) -> Up.AnyUp(G.five(), Tb.rate(150n)):
  +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    An.any_as(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), K.begin(G.five(), c, s, M.Nominal{}, l), K.begin(G.five(), c, s, M.Float{}, l), r,
      [R.per_tick(gc), R.per_tick(gd)], S.asked(Tb.made(G.five(), gc, gd)), begin_is(M.Nominal{}, l, c, s), begin_is(M.Float{}, l, c, s), asks(gc, gd),
      five_by(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, lim, lo, bd, bd2, r, le, c, s, gc, gd, g, l))

# Used once with halves that say nothing: then only the bound is left, and it is
# false. It shows the kernel all of the above, and claims nothing.
def five_plain(+lim: Nat, +lo: T.Le(195n, lim), bd: Fa.Bounds(~R5.plain, lim), bd2: Fa.Bounds(~R5.plain, lim)) -> Up.AnyUp(G.five(), Tb.rate(150n)):
  five_from(~R5.plain, ~R5.plain, ~R5.plain2, ~R5.plain_s, ~R5.plain_s, ~R5.plain_cv, ~R5.plain_sv, ~R5.plain_t, ~R5.plain_t, lim, lo, bd, bd2)
