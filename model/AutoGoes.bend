import Base
import ./Arith.bend as A
import ./AutoCount.bend as Co
import ./AutoDoor.bend as D
import ./AutoDrop.bend as De
import ./AutoFire.bend as Fi
import ./AutoFuel.bend as Fu
import ./AutoLand.bend as La
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# Coal or sand that leaves a belt lands in a smelter, whatever door it takes.

# ---- A smelter's spot ----

def Melted(+xs: +List<Sp.Spot>, +k: Nat) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Bool, +did => Sigma<&2, &2, Nat, +out => Sigma<&2, &2, Nat, +g => Sigma<&2, &2, Nat, +coal => Sigma<&2, &2, Nat, +sand => Sigma<&2, &2, Nat, +made => Sigma<&2, &2, Nat, +steps => Sigma<&2, &2, Nat, +rest =>
    {List.get(&2, Sp.Spot, xs, k) == Some{Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}>>>>>>>>>

def melted_head(x: Sp.Spot, +r: +List<Sp.Spot>, +h: M.Yes(Pl.is_melt(Some{Pl.kind(x)}))) -> Melted(x <> r, 0n):
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      (fresh, (did, (out, (g, (coal, (sand, (made, (steps, (rest, {==})))))))))
    case Sp.Head{+fresh, +item, +quick, +due, +h0}:
      Empty.absurd(Melted(Sp.Head{fresh, item, quick, due, h0} <> r, 0n), M.clash(h))
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd(Melted(Sp.Drain{fresh, quick, side, due, s} <> r, 0n), M.clash(h))
    case Sp.Idle{+fresh}:
      Empty.absurd(Melted(Sp.Idle{fresh} <> r, 0n), M.clash(h))
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Empty.absurd(Melted(Sp.Link{fresh, lit, lk, odd, had, far} <> r, 0n), M.clash(h))
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      Empty.absurd(Melted(Sp.Tail{fresh, lit, lk, lr, lh, from} <> r, 0n), M.clash(h))
    case Sp.Rest{}:
      Empty.absurd(Melted(Sp.Rest{} <> r, 0n), M.clash(h))

def melted(xs: +List<Sp.Spot>, k: Nat, +h: M.Yes(Pl.is_melt(List.get(&2, Sp.Spot, Pl.kinds_of(xs), k)))) -> Melted(xs, k):
  match xs k:
    case Nil{} +k:
      Empty.absurd(Melted(Nil{}, k), M.clash(h))
    case Con{+x, +r} 0n:
      melted_head(x, r, h)
    case Con{+x, +r} 1n++j:
      melted(r, j, h)

# ---- A smelter never slept ----

law fuel_awake:
  for +n: Nat
  for +top: Nat
  for w: B.Work
  for +j: Nat
  for +c: B.Cell
  for +d: B.Cell
  for +get: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}
  for +ac: {B.cell_asleep(c) == False{} : Bool}
  for +aw: {B.cell_asleep(d) == False{} : Bool}
  for +h: Pu.Fuel(n, top, w)
  Pu.Fuel(n, top, B.put(j, d, False{}, w))

def naps_same(+cells: +List<B.Cell>, +j: Nat, +c: B.Cell, +d: B.Cell, +e: {List.get(&2, B.Cell, cells, j) == Some{c} : Maybe<&2, B.Cell>}, +ac: {B.cell_asleep(c) == False{} : Bool}, +aw: {B.cell_asleep(d) == False{} : Bool}) -> {S.naps(List.set(&2, B.Cell, cells, j, d)) == S.naps(cells) : Nat}:
  Ta.drop_same(S.naps(List.set(&2, B.Cell, cells, j, d)), S.naps(cells), S.nap(c),
    Equal.trans(Nat, Nat.add(S.naps(List.set(&2, B.Cell, cells, j, d)), S.nap(c)), Nat.add(S.naps(cells), S.nap(d)), Nat.add(S.naps(cells), S.nap(c)), Su.tot_set(~B.Cell, ~(z => S.nap(z)), cells, j, c, d, e),
      Equal.cong(Bool, Nat, z => Nat.add(S.naps(cells), M.ones(z)), B.cell_asleep(d), B.cell_asleep(c), Equal.trans(Bool, B.cell_asleep(d), False{}, B.cell_asleep(c), aw, Equal.sym(Bool, B.cell_asleep(c), False{}, ac)))))

def fuel_awake(n, top, w, j, c, d, get, ac, aw, h):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      %Equal.sym(Nat, S.naps(List.set(&2, B.Cell, cells, j, d)), S.naps(cells), naps_same(cells, j, c, d, get, ac, aw)) : M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, _)), n), T.Le(Nat.add(Nat.add(M.len(todo), M.len(done)), _), top))
      h

def fire_fuel_go(+n: Nat, +top: Nat, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +t: B.Tick, +ts: M.Timing, +p: B.Part, +c: B.Cell, +coal: Nat, +sand: Nat, +made: Nat, +ep: {p == Sp.oven_part(ts, p) : B.Part}, +ec: {c == B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)} : B.Cell},
  +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +h: Pu.Fuel(n, top, w), b: La.Burns(j, dir, f, Sp.oven_part(ts, p), item, coal, sand, made, Sp.clock_of(c), Sp.turn_of(c), t, w)) -> Pu.Fuel(n, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)):
  (ten, +land) = b
  +d = {B.Smelt{La.more_coal(item, coal), La.more_sand(item, sand), made, Sp.clock_of(c), Sp.turn_of(c)} : B.Cell}
  %Equal.sym(B.Part, p, Sp.oven_part(ts, p), ep) : Pu.Fuel(n, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{_}}, item, t, w))
  %Equal.sym(B.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{Sp.oven_part(ts, p)}}, item, t, w), B.put(j, d, False{}, w), land) : Pu.Fuel(n, top, _)
  fuel_awake(n, top, w, j, c, d, gc, Fi.awake(coal, sand, made, Sp.clock_of(c), Sp.turn_of(c), c, ec), {==}, h)

def fire_fuel(+e: S.Hall, +v: Maybe<&2, Nat>, +n: Nat, +top: Nat, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +t: B.Tick, +p: B.Part, +c: B.Cell, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat,
  +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item)), +h: Pu.Fuel(n, top, w), s: De.Seen(e, v, w, j, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}, p, c)) -> Pu.Fuel(n, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)):
  (+c0, s1) = s
  (go0, s2) = s1
  (+fit, q) = s2
  +ep = {Fi.melt_part(S.h_r(e), p, c, c0, fresh, did, coal, sand, made, steps, rest, fit) : {p == Sp.oven_part(Sp.r_t(S.h_r(e)), p) : B.Part}}
  +ec = {Fi.melt_cell(S.h_r(e), p, c, c0, fresh, did, coal, sand, made, steps, rest, fit) : {c == B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)} : B.Cell}}
  fire_fuel_go(n, top, w, j, dir, f, item, t, Sp.r_t(S.h_r(e)), p, c, coal, sand, made, ep, ec, gc, h,
    Fi.burn_at(w, j, dir, f, item, t, Sp.r_t(S.h_r(e)), p, c, coal, sand, made, ep, ec, Fi.melt_ten(S.h_r(e), p, c, c0, fresh, did, coal, sand, made, steps, rest, fit), gc, go))

# ---- One landing ----

# The spots after it: the line has as much more as the item is worth. x0 is the
# spot of the block i, that had its turn.
def Fires(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +out: B.Work) -> Data:
  Sigma<&2, &2, +List<Sp.Spot>, +ys => M.Both(Pu.Stand(e, v, ys, out), M.Both({Co.five(ys, item, m) == Co.more_here(Nat.mul(m, Sp.worth(item)), Co.five(xs, item, m)) : Co.Five},
    M.Both({List.get(&2, Sp.Spot, ys, i) == Some{x0} : Maybe<&2, Sp.Spot>}, M.Both(Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, own, extra), Pu.Fuel(n, top, out)))))>

def spot_kept(q: Bool, +xs: +List<Sp.Spot>, +k: Nat, +i: Nat, +x: Sp.Spot, +x0: Sp.Spot, +y: Sp.Spot, +is0: {Nat.is_eq(k, i) == q : Bool}, +mx: M.Yes(Pl.is_melt(Some{x})), +no: M.No(Pl.is_melt(Some{x0})),
  +gx: {List.get(&2, Sp.Spot, xs, k) == Some{x} : Maybe<&2, Sp.Spot>}, +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}) -> {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, k, y), i) == Some{x0} : Maybe<&2, Sp.Spot>}:
  match q:
    case False{}:
      Equal.trans(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, k, y), i), List.get(&2, Sp.Spot, xs, i), Some{x0}, Ta.get_other(xs, k, i, y, is0), g0)
    case True{}:
      Empty.absurd({List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, k, y), i) == Some{x0} : Maybe<&2, Sp.Spot>}, A.true_false((%mx : {_ == False{} : Bool}
        %gx : {Pl.is_melt(_) == False{} : Bool}
        %Equal.sym(Nat, k, i, A.eq_of_is_eq(k, i, is0)) : {Pl.is_melt(List.get(&2, Sp.Spot, xs, _)) == False{} : Bool}
        %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, xs, i), Some{x0}, g0) : {Pl.is_melt(_) == False{} : Bool}
        no)))

# The block k there is in the way of the door.
def fires_at(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: B.Work, +t: B.Tick, +k: Nat, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +p: B.Part, +c: B.Cell,
  +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat,
  +so: M.Yes(Co.solid(item)), +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +no: M.No(Pl.is_melt(Some{x0})), +gx: {List.get(&2, Sp.Spot, xs, k) == Some{Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>},
  +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, w), +gp: {List.get(&2, B.Part, S.h_parts(e), k) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), k) == Some{c} : Maybe<&2, B.Cell>},
  +hp: {part == Some{p} : Maybe<&2, B.Part>}, +go: M.Yes(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), k), dir, f, item))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{Some{k}, dir, f, part}, item, t, w)):
  %Equal.sym(Maybe<&2, B.Part>, part, Some{p}, hp) : Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{Some{k}, dir, f, _}, item, t, w))
  +tk = {(%gc : M.Yes(Mo.taker(Some{p}, _, dir, f, item))
    %hp : M.Yes(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), k), dir, f, item))
    go) : M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))}
  +x = {Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest} : Sp.Spot}
  +y = {Fi.more(item, fresh, did, out, g, coal, sand, made, steps, rest) : Sp.Spot}
  (List.set(&2, Sp.Spot, xs, k, y), (Fi.fire_is(e, v, xs, w, k, dir, f, item, t, p, c, fresh, did, out, g, coal, sand, made, steps, rest, gx, gp, gc, tk, st),
    (Co.five_fire(xs, k, item, m, fresh, did, out, g, coal, sand, made, steps, rest, so, gx),
      (spot_kept(Nat.is_eq(k, i), xs, k, i, x, x0, y, {==}, {==}, no, gx, g0),
        (Ta.outlets_same(Pl.p_outs(S.h_p(e)), xs, own, extra, k, x, y, gx, {==}, ou),
          fire_fuel(e, v, n, top, w, k, dir, f, item, t, p, c, fresh, did, out, g, coal, sand, made, steps, rest, gc, tk, fu,
            De.seen_is(e, v, w, k, x, p, c, gp, gc, Fi.found(e, v, xs, w, k, x, gx, st))))))))

# The smelter there and its block.
def fires_found(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: B.Work, +t: B.Tick, +k: Nat, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>,
  +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat,
  +so: M.Yes(Co.solid(item)), +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +no: M.No(Pl.is_melt(Some{x0})), +gx: {List.get(&2, Sp.Spot, xs, k) == Some{Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>},
  +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, w), +he: {List.get(&2, B.Part, S.h_parts(e), k) == part : Maybe<&2, B.Part>}, +go: M.Yes(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), k), dir, f, item)),
  fo: Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), k, k, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{Some{k}, dir, f, part}, item, t, w)):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, g3) = g23
  fires_at(e, v, xs, i, x0, item, m, n, top, own, extra, w, t, k, dir, f, part, p, c, fresh, did, out, g, coal, sand, made, steps, rest, so, g0, no, gx, st, ou, fu, g1, g2,
    Equal.trans(Maybe<&2, B.Part>, part, List.get(&2, B.Part, S.h_parts(e), k), Some{p}, Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), k), part, he), g1), go)

def fires_melted(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: B.Work, +t: B.Tick, +k: Nat, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>,
  +so: M.Yes(Co.solid(item)), +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +no: M.No(Pl.is_melt(Some{x0})), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, w),
  +he: {List.get(&2, B.Part, S.h_parts(e), k) == part : Maybe<&2, B.Part>}, +go: M.Yes(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), k), dir, f, item)), h: Melted(xs, k)) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{Some{k}, dir, f, part}, item, t, w)):
  (+fresh, h1) = h
  (+did, h2) = h1
  (+out, h3) = h2
  (+g, h4) = h3
  (+coal, h5) = h4
  (+sand, h6) = h5
  (+made, h7) = h6
  (+steps, h8) = h7
  (+rest, +gx) = h8
  fires_found(e, v, xs, i, x0, item, m, n, top, own, extra, w, t, k, dir, f, part, fresh, did, out, g, coal, sand, made, steps, rest, so, g0, no, gx, st, ou, fu, he, go,
    Fi.found(e, v, xs, w, k, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}, gx, st))

def stand_kinds(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +st: Pu.Stand(e, v, xs, w)) -> S.Kinds(e, xs):
  S.b_kinds(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st))

def fires_door(to: Maybe<&2, Nat>, +e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: B.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>,
  +so: M.Yes(Co.solid(item)), +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +no: M.No(Pl.is_melt(Some{x0})), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, w),
  +he: {B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}, +go: M.Yes(Mo.taker(part, B.cell_at(B.cells_of(w), to), dir, f, item)), +me: M.Yes(Pl.melt_at(Pl.p_kinds(S.h_p(e)), to))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{to, dir, f, part}, item, t, w)):
  match to:
    case None{}:
      Empty.absurd(Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{None{}, dir, f, part}, item, t, w)), M.clash(me))
    case Some{+k}:
      fires_melted(e, v, xs, i, x0, item, m, n, top, own, extra, w, t, k, dir, f, part, so, g0, no, st, ou, fu, he, go,
        melted(xs, k, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), stand_kinds(e, v, xs, w, st)) : M.Yes(Pl.is_melt(List.get(&2, Sp.Spot, _, k)))
          me)))

# A door that takes is not dead.
def not_dead(d: Bool, +o: Bool, +h: M.Yes(d || o), no: {d == True{} : Bool} -> Empty) -> M.Yes(o):
  match d:
    case True{}:
      Empty.absurd(M.Yes(o), no({==}))
    case False{}:
      h

def door_in(+e: Mo.Door, +parts: +List<B.Part>, +cells: +List<B.Cell>, +ds: +List<B.Cell>, +item: M.Item, +fl: Mo.Flipped(parts, cells, ds), +re: Mo.Real(parts, [e]), +tk: M.Yes(Mo.takes(cells, item, e))) -> M.Yes(Mo.takes(ds, item, e)):
  %Mo.takes_same(e, parts, cells, ds, item, fl, re) : M.Yes(_)
  tk

def fires_new(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: B.Work, +ds: +List<B.Cell>, +t: B.Tick, d: Mo.Door,
  +so: M.Yes(Co.solid(item)), +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +no: M.No(Pl.is_melt(Some{x0})), +st: Pu.Stand(e, v, xs, Mo.recell(w, ds)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, Mo.recell(w, ds)),
  +re: Mo.Real(S.h_parts(e), [d]), +tk: M.Yes(Mo.takes(B.cells_of(Mo.recell(w, ds)), item, d)), +pa: M.Yes(Pl.passes(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, d))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(d, item, t, Mo.recell(w, ds))):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      +o = {M.fst(Mo.Here(S.h_parts(e), to, part), Unit, re) : Mo.Here(S.h_parts(e), to, part)}
      +he = {M.fst({B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}, M.Yes(Mo.plain(part)), o) : {B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}}
      fires_door(to, e, v, xs, i, x0, item, m, n, top, own, extra, Mo.recell(w, ds), t, dir, f, part, so, g0, no, st, ou, fu, he, tk,
        M.right(Pl.is_oven(part), Pl.melt_at(Pl.p_kinds(S.h_p(e)), to),
          not_dead(D.dead_part(part, dir, f, item), Pl.is_oven(part) && Pl.melt_at(Pl.p_kinds(S.h_p(e)), to), pa,
            q => A.true_false(Equal.trans(Bool, True{}, Mo.taker(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), dir, f, item), False{}, Equal.sym(Bool, Mo.taker(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), dir, f, item), True{}, tk), D.dead_shut(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), dir, f, item, q))))))

def in_both(+q: Pl.Test, +parts: +List<B.Part>, es: +List<Mo.Door>, +d: Mo.Door, +re: Mo.Real(parts, es), +ev: M.Yes(Pl.every(q, es)), in: Mo.In(d, es)) -> M.Both(Mo.Real(parts, [d]), M.Yes(Pl.passes(q, d))):
  match es:
    case Nil{}:
      Empty.absurd(M.Both(Mo.Real(parts, [d]), M.Yes(Pl.passes(q, d))), in)
    case Con{+x, +r}:
      match in:
        case Inl{y}:
          %y : M.Both(Mo.Real(parts, [_]), M.Yes(Pl.passes(q, _)))
          (Mo.real_head(parts, x, r, re), M.left(Pl.passes(q, x), Pl.every(q, r), ev))
        case Inr{j}:
          in_both(q, parts, r, d, Mo.real_tail(parts, x, r, re), M.right(Pl.passes(q, x), Pl.every(q, r), ev), j)

def goes_go(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +i: Nat, +x0: Sp.Spot, +item: M.Item, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: B.Work, +ds: +List<B.Cell>, +t: B.Tick, +es: +List<Mo.Door>, +out: B.Work, +d: Mo.Door,
  +so: M.Yes(Co.solid(item)), +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}, +no: M.No(Pl.is_melt(Some{x0})), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, w),
  +re: Mo.Real(S.h_parts(e), es), +ev: M.Yes(Pl.every(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, es)), +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds), +tk: M.Yes(Mo.takes(B.cells_of(w), item, d)), +eq: {out == Mo.land(d, item, t, Mo.recell(w, ds)) : B.Work},
  both: M.Both(Mo.Real(S.h_parts(e), [d]), M.Yes(Pl.passes(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, d)))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, out):
  (+r1, +pa) = both
  %Equal.sym(B.Work, out, Mo.land(d, item, t, Mo.recell(w, ds)), eq) : Fires(e, v, xs, i, x0, item, m, n, top, own, extra, _)
  fires_new(e, v, xs, i, x0, item, m, n, top, own, extra, w, ds, t, d, so, g0, no, Fu.stand_flip(e, v, xs, w, ds, fl, st), ou, Fu.fuel_flip(n, top, S.h_parts(e), w, ds, fl, fu), r1,
    (%Equal.sym(+List<B.Cell>, B.cells_of(Mo.recell(w, ds)), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, item, d))
      door_in(d, S.h_parts(e), B.cells_of(w), ds, item, fl, r1, tk)), pa)

# Whatever door the item takes.
law goes_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +i: Nat
  for +x0: Sp.Spot
  for +item: M.Item
  for +m: Nat
  for +n: Nat
  for +top: Nat
  for +own: Nat
  for +extra: Nat
  for +w: B.Work
  for +t: B.Tick
  for +es: +List<Mo.Door>
  for +out: B.Work
  for +so: M.Yes(Co.solid(item))
  for +g0: {List.get(&2, Sp.Spot, xs, i) == Some{x0} : Maybe<&2, Sp.Spot>}
  for +no: M.No(Pl.is_melt(Some{x0}))
  for +st: Pu.Stand(e, v, xs, w)
  for +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, own, extra)
  for +fu: Pu.Fuel(n, top, w)
  for +re: Mo.Real(S.h_parts(e), es)
  for +ev: M.Yes(Pl.every(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, es))
  for l: Mo.Landing(S.h_parts(e), t, item, es, w, out)
  Fires(e, v, xs, i, x0, item, m, n, top, own, extra, out)

def goes_is(e, v, xs, i, x0, item, m, n, top, own, extra, w, t, es, out, so, g0, no, st, ou, fu, re, ev, l):
  (+ds, l1) = l
  (+d, l2) = l1
  (+fl, l3) = l2
  (in, l4) = l3
  (tk, eq) = l4
  goes_go(e, v, xs, i, x0, item, m, n, top, own, extra, w, ds, t, es, out, d, so, g0, no, st, ou, fu, re, ev, fl, tk, eq,
    in_both(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, S.h_parts(e), es, d, re, ev, in))
