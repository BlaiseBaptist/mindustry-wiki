import Base
import ./Arith.bend as A
import ./AutoBoard.bend as Bo
import ./AutoCount.bend as Co
import ./AutoDoor.bend as D
import ./AutoDrop.bend as De
import ./AutoFire.bend as Fi
import ./AutoFuel.bend as Fu
import ./AutoGoes.bend as Go
import ./AutoOutlet.bend as Ou
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# Silicon that leaves a smelter lands on its outlet, whatever door it takes.

# ---- The outlet's spot ----

def Drained(+xs: +List<Sp.Spot>, +k: Nat, +quick: Bool, +side: Bool) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Dr.Due, +due => Sigma<&2, &2, Nat, +s => {List.get(&2, Sp.Spot, xs, k) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}>>>

# The kind says it is an outlet of this sort.
def sort_of(x: Maybe<&2, Sp.Spot>, quick: Bool, side: Bool) -> Bool:
  match x:
    case Some{Sp.Drain{fresh, q, d, due, s}}:
      Bool.not(Bool.xor(q, quick)) && Bool.not(Bool.xor(d, side))
    case o:
      False{}

def drained_head(x: Sp.Spot, +r: +List<Sp.Spot>, quick: Bool, side: Bool, +h: M.Yes(sort_of(Some{Pl.kind(x)}, quick, side))) -> Drained(x <> r, 0n, quick, side):
  match x quick side:
    case Sp.Melt{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8} +quick +side:
      Empty.absurd(Drained(Sp.Melt{a0, a1, a2, a3, a4, a5, a6, a7, a8} <> r, 0n, quick, side), M.clash(h))
    case Sp.Head{+a0, +a1, +a2, +a3, +a4} +quick +side:
      Empty.absurd(Drained(Sp.Head{a0, a1, a2, a3, a4} <> r, 0n, quick, side), M.clash(h))
    case Sp.Idle{+a0} +quick +side:
      Empty.absurd(Drained(Sp.Idle{a0} <> r, 0n, quick, side), M.clash(h))
    case Sp.Link{+a0, +lit, +lk, +odd, +had, +far} +quick +side:
      Empty.absurd(Drained(Sp.Link{a0, lit, lk, odd, had, far} <> r, 0n, quick, side), M.clash(h))
    case Sp.Tail{+a0, +lit, +lk, +lr, +lh, +from} +quick +side:
      Empty.absurd(Drained(Sp.Tail{a0, lit, lk, lr, lh, from} <> r, 0n, quick, side), M.clash(h))
    case Sp.Rest{} +quick +side:
      Empty.absurd(Drained(Sp.Rest{} <> r, 0n, quick, side), M.clash(h))
    case Sp.Drain{+fresh, True{}, True{}, +due, +s} True{} True{}:
      (fresh, (due, (s, {==})))
    case Sp.Drain{+fresh, True{}, True{}, +due, +s} True{} False{}:
      Empty.absurd(Drained(Sp.Drain{fresh, True{}, True{}, due, s} <> r, 0n, True{}, False{}), M.clash(h))
    case Sp.Drain{+fresh, True{}, True{}, +due, +s} False{} True{}:
      Empty.absurd(Drained(Sp.Drain{fresh, True{}, True{}, due, s} <> r, 0n, False{}, True{}), M.clash(h))
    case Sp.Drain{+fresh, True{}, True{}, +due, +s} False{} False{}:
      Empty.absurd(Drained(Sp.Drain{fresh, True{}, True{}, due, s} <> r, 0n, False{}, False{}), M.clash(h))
    case Sp.Drain{+fresh, True{}, False{}, +due, +s} True{} True{}:
      Empty.absurd(Drained(Sp.Drain{fresh, True{}, False{}, due, s} <> r, 0n, True{}, True{}), M.clash(h))
    case Sp.Drain{+fresh, True{}, False{}, +due, +s} True{} False{}:
      (fresh, (due, (s, {==})))
    case Sp.Drain{+fresh, True{}, False{}, +due, +s} False{} True{}:
      Empty.absurd(Drained(Sp.Drain{fresh, True{}, False{}, due, s} <> r, 0n, False{}, True{}), M.clash(h))
    case Sp.Drain{+fresh, True{}, False{}, +due, +s} False{} False{}:
      Empty.absurd(Drained(Sp.Drain{fresh, True{}, False{}, due, s} <> r, 0n, False{}, False{}), M.clash(h))
    case Sp.Drain{+fresh, False{}, True{}, +due, +s} True{} True{}:
      Empty.absurd(Drained(Sp.Drain{fresh, False{}, True{}, due, s} <> r, 0n, True{}, True{}), M.clash(h))
    case Sp.Drain{+fresh, False{}, True{}, +due, +s} True{} False{}:
      Empty.absurd(Drained(Sp.Drain{fresh, False{}, True{}, due, s} <> r, 0n, True{}, False{}), M.clash(h))
    case Sp.Drain{+fresh, False{}, True{}, +due, +s} False{} True{}:
      (fresh, (due, (s, {==})))
    case Sp.Drain{+fresh, False{}, True{}, +due, +s} False{} False{}:
      Empty.absurd(Drained(Sp.Drain{fresh, False{}, True{}, due, s} <> r, 0n, False{}, False{}), M.clash(h))
    case Sp.Drain{+fresh, False{}, False{}, +due, +s} True{} True{}:
      Empty.absurd(Drained(Sp.Drain{fresh, False{}, False{}, due, s} <> r, 0n, True{}, True{}), M.clash(h))
    case Sp.Drain{+fresh, False{}, False{}, +due, +s} True{} False{}:
      Empty.absurd(Drained(Sp.Drain{fresh, False{}, False{}, due, s} <> r, 0n, True{}, False{}), M.clash(h))
    case Sp.Drain{+fresh, False{}, False{}, +due, +s} False{} True{}:
      Empty.absurd(Drained(Sp.Drain{fresh, False{}, False{}, due, s} <> r, 0n, False{}, True{}), M.clash(h))
    case Sp.Drain{+fresh, False{}, False{}, +due, +s} False{} False{}:
      (fresh, (due, (s, {==})))

def drained(xs: +List<Sp.Spot>, k: Nat, +quick: Bool, +side: Bool, +h: M.Yes(sort_of(List.get(&2, Sp.Spot, Pl.kinds_of(xs), k), quick, side))) -> Drained(xs, k, quick, side):
  match xs k:
    case Nil{} +k:
      Empty.absurd(Drained(Nil{}, k, quick, side), M.clash(h))
    case Con{+x, +r} 0n:
      drained_head(x, r, quick, side, h)
    case Con{+x, +r} 1n++j:
      drained(r, j, quick, side, h)

# ---- The silicon there is ----

def five_stow(+xs: +List<Sp.Spot>, +j: Nat, item: M.Item, +m: Nat, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +fresh2: Bool, +due2: Dr.Due, +s2: Nat, +e: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>},
  +one: {Dr.many(due2) == 1n+Dr.many(due) : Nat}) -> {Co.five(List.set(&2, Sp.Spot, xs, j, Sp.Drain{fresh2, quick, side, due2, s2}), item, m) == Co.more_worth(40n, Co.five(xs, item, m)) : Co.Five}:
  match item:
    case +item:
      +x = {Sp.Drain{fresh, quick, side, due, s} : Sp.Spot}
      +y = {Sp.Drain{fresh2, quick, side, due2, s2} : Sp.Spot}
      +ys = {List.set(&2, Sp.Spot, xs, j, y) : +List<Sp.Spot>}
      Co.five_is(Ta.sum(ys, Ta.InLine{item, m}), Ta.sum(ys, Ta.InLine{Co.other(item), m}), Ta.sum(ys, Ta.Yet{}), Ta.sum(ys, Ta.Did{}), Ta.sum(ys, Ta.Worth{}),
        Ta.sum(xs, Ta.InLine{item, m}), Ta.sum(xs, Ta.InLine{Co.other(item), m}), Ta.sum(xs, Ta.Yet{}), Ta.sum(xs, Ta.Did{}), Nat.add(Ta.sum(xs, Ta.Worth{}), 40n),
        Ta.sum_same(xs, j, Ta.InLine{item, m}, x, y, e, {==}), Ta.sum_same(xs, j, Ta.InLine{Co.other(item), m}, x, y, e, {==}), Ta.sum_same(xs, j, Ta.Yet{}, x, y, e, {==}), Ta.sum_same(xs, j, Ta.Did{}, x, y, e, {==}),
        Co.sum_more(xs, j, Ta.Worth{}, x, y, 40n, e, (%Equal.sym(Nat, Dr.many(due2), 1n+Dr.many(due), one) : {Nat.mul(40n, _) == Nat.add(40n, Nat.mul(40n, Dr.many(due))) : Nat}
          A.mul_succ(40n, Dr.many(due)))))

# ---- One landing ----

# The spots after it. o: the outlet, that owes g rounds more. x0: the smelter's
# spot, that has its turn.
def Stows(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +extra: Nat, +out: B.Work) -> Data:
  Sigma<&2, &2, +List<Sp.Spot>, +ys => M.Both(Pu.Stand(e, v, ys, out), M.Both({Co.five(ys, item, m) == Co.more_worth(40n, Co.five(xs, item, m)) : Co.Five},
    M.Both({List.get(&2, Sp.Spot, ys, i) == Some{x0} : Maybe<&2, Sp.Spot>}, M.Both(T.Le(1n, Ta.open_in(ys, o)), M.Both(Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, o, Nat.add(Nat.mul(40n, Nat.mul(5n, g)), extra)), Pu.Fuel(1n+n, top, out))))))>

def melt_kept(q: Bool, +xs: +List<Sp.Spot>, +k: Nat, +i: Nat, +x: Sp.Spot, +x0: Sp.Spot, +y: Sp.Spot, +is0: {Nat.is_eq(k, i) == q : Bool}, +mx: M.No(Pl.is_melt(Some{x})), +no: M.Yes(Pl.is_melt(Some{x0})),
  +gx: {List.get(&2, Sp.Spot, xs, k) == Some{x} : Maybe<&2, Sp.Spot>}, +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}) -> {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, k, y), i) == Some{x0} : Maybe<&2, Sp.Spot>}:
  match q:
    case False{}:
      Equal.trans(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, k, y), i), List.get(&2, Sp.Spot, xs, i), Some{x0}, Ta.get_other(xs, k, i, y, is0), g0)
    case True{}:
      Empty.absurd({List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, k, y), i) == Some{x0} : Maybe<&2, Sp.Spot>}, A.true_false((%mx : {True{} == _ : Bool}
        %gx : {True{} == Pl.is_melt(_) : Bool}
        %Equal.sym(Nat, k, i, A.eq_of_is_eq(k, i, is0)) : {True{} == Pl.is_melt(List.get(&2, Sp.Spot, xs, _)) : Bool}
        %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, xs, i), Some{x0}, g0) : {True{} == Pl.is_melt(_) : Bool}
        %Equal.sym(Bool, Pl.is_melt(Some{x0}), True{}, no) : {True{} == _ : Bool}
        {==})))

def round_some(g: Nat, +h: T.Le(1n, g)) -> T.Le(1n, Nat.mul(5n, g)):
  match g:
    case 0n:
      Empty.absurd(T.Le(1n, Nat.mul(5n, 0n)), A.false_true(h))
    case 1n++k:
      A.le_add_r(1n, Nat.add(k, Nat.mul(4n, 1n+k)))

def board_fuel(+r: Sp.Rule, +n: Nat, +top: Nat, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +t: B.Tick, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +in: Bool, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +h: Pu.Fuel(n, top, w),
  b: De.Boarded(r, w, j, dir, f, M.Silicon{}, t, quick, p, c, due, in)) -> Pu.Fuel(1n+n, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, M.Silicon{}, t, w)):
  (+next, b1) = b
  (+land, gr) = b1
  %Equal.sym(B.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, M.Silicon{}, t, w), B.put(j, B.Belt{next, Sp.low_of(c), 0n}, B.cell_asleep(c), w), land) : Pu.Fuel(1n+n, top, _)
  Fu.fuel_put(n, top, w, j, c, B.Belt{next, Sp.low_of(c), 0n}, gc, {==}, h)

def stow_ends(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: B.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +p: B.Part, +c: B.Cell, +fresh: Bool, +due: Dr.Due, +s: Nat, +in: Bool, +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +me: M.Yes(Pl.is_melt(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, o, extra), +fu: Pu.Fuel(n, top, w),
  +gx: {List.get(&2, Sp.Spot, xs, o) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +ff: Pu.Fuel(1n+n, top, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, M.Silicon{}, t, w)),
  d: De.Dropped(e, v, xs, o, quick, side, in, g, fresh, due, s, c, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, M.Silicon{}, t, w))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, M.Silicon{}, t, w)):
  (sd, +one) = d
  +du = {En.added(due, Sp.apart(quick), Pu.path(in, quick)) : Dr.Due}
  +fr = {fresh || B.cell_asleep(c) : Bool}
  +y = {De.drop_to(quick, side, in, g, fresh, due, s, c) : Sp.Spot}
  (List.set(&2, Sp.Spot, xs, o, y), (sd, (five_stow(xs, o, item, m, fresh, quick, side, due, s, fr, du, Nat.add(s, Nat.mul(5n, g)), gx, one),
    (melt_kept(Nat.is_eq(o, i), xs, o, i, Sp.Drain{fresh, quick, side, due, s}, x0, y, {==}, {==}, me, gx, g0),
      ((%Equal.sym(Nat, Ta.open_in(List.set(&2, Sp.Spot, xs, o, y), o), Nat.add(s, Nat.mul(5n, g)), Ta.open_at(xs, o, Sp.Drain{fresh, quick, side, due, s}, y, gx)) : T.Le(1n, _)
        A.le_trans(1n, Nat.mul(5n, g), Nat.add(s, Nat.mul(5n, g)), round_some(g, gs), A.le_add_l(s, Nat.mul(5n, g)))),
        (Ou.outlets_on(Pl.p_outs(S.h_p(e)), xs, o, Nat.mul(5n, g), extra, fresh, quick, side, due, s, fr, quick, side, du, gx, round_some(g, gs), ou), ff))))))

def stow_seen(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: B.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +p: B.Part, +c: B.Cell, +fresh: Bool, +due: Dr.Due, +s: Nat, +in: Bool, +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +me: M.Yes(Pl.is_melt(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, o, extra), +fu: Pu.Fuel(n, top, w),
  +gx: {List.get(&2, Sp.Spot, xs, o) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), o) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{c} : Maybe<&2, B.Cell>},
  +way: {Pl.door_way(Mo.Door{Some{o}, dir, f, Some{p}}) == Some{in} : Maybe<&2, Bool>}, +fits: De.Fits(g, quick, side, in), +tk: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, M.Silicon{})), h: De.Seen(e, v, w, o, Sp.Drain{fresh, quick, side, due, s}, p, c)) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, M.Silicon{}, t, w)):
  (+c0, h1) = h
  (go0, h2) = h1
  (+fit, q) = h2
  stow_ends(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, dir, f, p, c, fresh, due, s, in, g0, me, gs, st, ou, fu, gx,
    board_fuel(S.h_r(e), n, top, w, o, dir, f, t, quick, p, c, due, in, gc, fu,
      De.boarded_is(S.h_r(e), w, o, dir, f, M.Silicon{}, t, quick, p, c, due, in, z, gears, De.drain_runs(S.h_r(e), p, c, c0, fresh, quick, side, due, s, fit), way, gc, tk)),
    De.drop_is(e, v, xs, w, o, dir, f, t, p, c, fresh, quick, side, in, g, due, s, z, gears, gx, gp, gc, way, fits, tk, st))

# How it gets on the belt.
def stow_way(y: Maybe<&2, Bool>, +e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: B.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +p: B.Part, +c: B.Cell, +fresh: Bool, +due: Dr.Due, +s: Nat, +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +me: M.Yes(Pl.is_melt(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, o, extra), +fu: Pu.Fuel(n, top, w),
  +gx: {List.get(&2, Sp.Spot, xs, o) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), o) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{c} : Maybe<&2, B.Cell>},
  +way: {Pl.door_way(Mo.Door{Some{o}, dir, f, Some{p}}) == y : Maybe<&2, Bool>}, +fits: M.Yes(Pl.fits(g, quick, side, y)), +tk: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, M.Silicon{}))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, M.Silicon{}, t, w)):
  match y:
    case None{}:
      Empty.absurd(Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, M.Silicon{}, t, w)), M.clash(fits))
    case Some{+in}:
      stow_seen(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, dir, f, p, c, fresh, due, s, in, g0, me, gs, st, ou, fu, gx, gp, gc, way, De.fits_is(in, g, quick, side, fits), tk,
        De.seen_is(e, v, w, o, Sp.Drain{fresh, quick, side, due, s}, p, c, gp, gc, Fi.found(e, v, xs, w, o, Sp.Drain{fresh, quick, side, due, s}, gx, st)))

def stow_found(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: B.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +fresh: Bool, +due: Dr.Due, +s: Nat, +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +me: M.Yes(Pl.is_melt(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, o, extra), +fu: Pu.Fuel(n, top, w),
  +gx: {List.get(&2, Sp.Spot, xs, o) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +he: {List.get(&2, B.Part, S.h_parts(e), o) == part : Maybe<&2, B.Part>}, +fits: M.Yes(Pl.fits(g, quick, side, Pl.door_way(Mo.Door{Some{o}, dir, f, part}))), +tk: M.Yes(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), o), dir, f, M.Silicon{})),
  fo: Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), o, o, Sp.Drain{fresh, quick, side, due, s}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, part}, M.Silicon{}, t, w)):
  (+p, r1) = fo
  (+c, r2) = r1
  (c0, r3) = r2
  (gl, r4) = r3
  (+g1, g23) = gl
  (+g2, g3) = g23
  +hp = {Equal.trans(Maybe<&2, B.Part>, part, List.get(&2, B.Part, S.h_parts(e), o), Some{p}, Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), o), part, he), g1) : {part == Some{p} : Maybe<&2, B.Part>}}
  %Equal.sym(Maybe<&2, B.Part>, part, Some{p}, hp) : Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, _}, M.Silicon{}, t, w))
  stow_way(Pl.door_way(Mo.Door{Some{o}, dir, f, Some{p}}), e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, dir, f, p, c, fresh, due, s, g0, me, gs, st, ou, fu, gx, g1, g2, {==},
    (%hp : M.Yes(Pl.fits(g, quick, side, Pl.door_way(Mo.Door{Some{o}, dir, f, _})))
      fits),
    (%g2 : M.Yes(Mo.taker(Some{p}, _, dir, f, M.Silicon{}))
      %hp : M.Yes(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), o), dir, f, M.Silicon{}))
      tk))

def stow_drained(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: B.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +me: M.Yes(Pl.is_melt(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, o, extra), +fu: Pu.Fuel(n, top, w), +he: {List.get(&2, B.Part, S.h_parts(e), o) == part : Maybe<&2, B.Part>},
  +fits: M.Yes(Pl.fits(g, quick, side, Pl.door_way(Mo.Door{Some{o}, dir, f, part}))), +tk: M.Yes(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), o), dir, f, M.Silicon{})), h: Drained(xs, o, quick, side)) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, part}, M.Silicon{}, t, w)):
  (+fresh, h1) = h
  (+due, h2) = h1
  (+s, +gx) = h2
  stow_found(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, dir, f, part, fresh, due, s, g0, me, gs, st, ou, fu, gx, he, fits, tk, Fi.found(e, v, xs, w, o, Sp.Drain{fresh, quick, side, due, s}, gx, st))

def stow_door(to: Maybe<&2, Nat>, +e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: B.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +me: M.Yes(Pl.is_melt(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, o, extra), +fu: Pu.Fuel(n, top, w), +he: {B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}, +so: M.Yes(sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side)),
  +pa: M.Yes(B.is_place(to, o) && Pl.fits(g, quick, side, Pl.door_way(Mo.Door{to, dir, f, part}))), +tk: M.Yes(Mo.taker(part, B.cell_at(B.cells_of(w), to), dir, f, M.Silicon{}))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{to, dir, f, part}, M.Silicon{}, t, w)):
  match to:
    case None{}:
      Empty.absurd(Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{None{}, dir, f, part}, M.Silicon{}, t, w)), M.clash(pa))
    case Some{+k}:
      +ko = {A.eq_of_is_eq(k, o, M.left(Nat.is_eq(k, o), Pl.fits(g, quick, side, Pl.door_way(Mo.Door{Some{k}, dir, f, part})), pa)) : {k == o : Nat}}
      %Equal.sym(Nat, k, o, ko) : Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{_}, dir, f, part}, M.Silicon{}, t, w))
      stow_drained(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, dir, f, part, g0, me, gs, st, ou, fu,
        (%ko : {List.get(&2, B.Part, S.h_parts(e), _) == part : Maybe<&2, B.Part>}
          he), (%ko : M.Yes(Pl.fits(g, quick, side, Pl.door_way(Mo.Door{Some{_}, dir, f, part})))
          M.right(Nat.is_eq(k, o), Pl.fits(g, quick, side, Pl.door_way(Mo.Door{Some{k}, dir, f, part})), pa)), (%ko : M.Yes(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), _), dir, f, M.Silicon{}))
          tk), drained(xs, o, quick, side, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : M.Yes(sort_of(List.get(&2, Sp.Spot, _, o), quick, side))
          so)))

# ---- Whatever door the silicon takes ----

def stow_new(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: B.Work, +t: B.Tick, +ds: +List<B.Cell>, d: Mo.Door, +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +me: M.Yes(Pl.is_melt(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, Mo.recell(w, ds)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, o, extra), +fu: Pu.Fuel(n, top, Mo.recell(w, ds)), +so: M.Yes(sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side)),
  +re: Mo.Real(S.h_parts(e), [d]), +tk: M.Yes(Mo.takes(B.cells_of(Mo.recell(w, ds)), M.Silicon{}, d)), +pa: M.Yes(Pl.passes(Pl.Drops{o, g, quick, side}, d))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(d, M.Silicon{}, t, Mo.recell(w, ds))):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      +h1 = {M.fst(Mo.Here(S.h_parts(e), to, part), Unit, re) : Mo.Here(S.h_parts(e), to, part)}
      +he = {M.fst({B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}, M.Yes(Mo.plain(part)), h1) : {B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}}
      stow_door(to, e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, Mo.recell(w, ds), t, dir, f, part, g0, me, gs, st, ou, fu, he, so,
        Go.not_dead(D.dead_part(part, dir, f, M.Silicon{}), B.is_place(to, o) && Pl.fits(g, quick, side, Pl.door_way(Mo.Door{to, dir, f, part})), pa,
          q => A.true_false(Equal.trans(Bool, True{}, Mo.taker(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), dir, f, M.Silicon{}), False{}, Equal.sym(Bool, Mo.taker(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), dir, f, M.Silicon{}), True{}, tk), D.dead_shut(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), dir, f, M.Silicon{}, q)))), tk)

def stows_go(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: B.Work, +t: B.Tick, +ds: +List<B.Cell>, +out: B.Work, +d: Mo.Door, +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +me: M.Yes(Pl.is_melt(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, o, extra), +fu: Pu.Fuel(n, top, w), +so: M.Yes(sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side)),
  +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds), +tk: M.Yes(Mo.takes(B.cells_of(w), M.Silicon{}, d)), +eq: {out == Mo.land(d, M.Silicon{}, t, Mo.recell(w, ds)) : B.Work}, both: M.Both(Mo.Real(S.h_parts(e), [d]), M.Yes(Pl.passes(Pl.Drops{o, g, quick, side}, d)))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, out):
  (+r1, +pa) = both
  %Equal.sym(B.Work, out, Mo.land(d, M.Silicon{}, t, Mo.recell(w, ds)), eq) : Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, _)
  stow_new(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, ds, d, g0, me, gs, Fu.stand_flip(e, v, xs, w, ds, fl, st), ou, Fu.fuel_flip(n, top, S.h_parts(e), w, ds, fl, fu), so, r1,
    (%Equal.sym(+List<B.Cell>, B.cells_of(Mo.recell(w, ds)), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, M.Silicon{}, d))
      Go.door_in(d, S.h_parts(e), B.cells_of(w), ds, M.Silicon{}, fl, r1, tk)), pa)

law stows_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +i: Nat
  for +x0: Sp.Spot
  for +item: M.Item
  for +m: Nat
  for +n: Nat
  for +top: Nat
  for +o: Nat
  for +g: Nat
  for +quick: Bool
  for +side: Bool
  for +extra: Nat
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +w: B.Work
  for +t: B.Tick
  for +es: +List<Mo.Door>
  for +out: B.Work
  for +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}
  for +me: M.Yes(Pl.is_melt(Some{x0}))
  for +gs: T.Le(1n, g)
  for +st: Pu.Stand(e, v, xs, w)
  for +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, o, extra)
  for +fu: Pu.Fuel(n, top, w)
  for +so: M.Yes(sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side))
  for +re: Mo.Real(S.h_parts(e), es)
  for +ev: M.Yes(Pl.every(Pl.Drops{o, g, quick, side}, es))
  for l: Mo.Landing(S.h_parts(e), t, M.Silicon{}, es, w, out)
  Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, out)

def stows_is(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, es, out, g0, me, gs, st, ou, fu, so, re, ev, l):
  (+ds, l1) = l
  (+d, l2) = l1
  (+fl, l3) = l2
  (in, l4) = l3
  (tk, eq) = l4
  stows_go(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, ds, out, d, g0, me, gs, st, ou, fu, so, fl, tk, eq, Go.in_both(Pl.Drops{o, g, quick, side}, S.h_parts(e), es, d, re, ev, in))
