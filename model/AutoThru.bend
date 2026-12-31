import Base
import ./Arith.bend as A
import ./AutoCount.bend as Co
import ./AutoFire.bend as Fi
import ./AutoFuel.bend as Fu
import ./AutoFeed.bend as Fd
import ./AutoHop.bend as Ho
import ./AutoPhase.bend as Ph
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTally.bend as Ta
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# An inlet that stands before a phase conveyor gives it its items. While it
# does, the end of the conveyor holds no credit; the true one is beside it.

# ---- The one door ----

def span_door(+parts: +List<B.Part>, +j: Nat, +far: Nat, +p: B.Part, +dir: Game.Rot, +f: B.From, +item: M.Item, +gp: {List.get(&2, B.Part, parts, j) == Some{p} : Maybe<&2, B.Part>}, +ep: {p == Sp.span_part(far, p) : B.Part}) ->
    {Mo.outs(3n, parts, Some{j}, B.part_at(parts, Some{j}), dir, f, item) == [Mo.Door{Some{j}, dir, f, B.part_at(parts, Some{j})}] : +List<Mo.Door>}:
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, j), Some{p}, gp) : {Mo.outs(3n, parts, Some{j}, _, dir, f, item) == [Mo.Door{Some{j}, dir, f, _}] : +List<Mo.Door>}
  %Equal.sym(B.Part, p, Sp.span_part(far, p), ep) : {Mo.outs(3n, parts, Some{j}, Some{_}, dir, f, item) == [Mo.Door{Some{j}, dir, f, Some{_}}] : +List<Mo.Door>}
  {==}

def span_plain(+far: Nat, +p: B.Part, +ep: {p == Sp.span_part(far, p) : B.Part}) -> M.Yes(Mo.plain(Some{p})):
  Ph.plain_as(p, Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), ep)

def ahead_is(+far: Nat, +p: B.Part, +dir: Game.Rot, +ep: {p == Sp.span_part(far, p) : B.Part}, +ap: M.Yes(Pl.opens_up(Some{p}, dir))) -> M.Yes(B.not_ahead(Some{B.Way{far, Sp.aim_of(p)}}, dir)):
  %ep : M.Yes(Pl.opens_up(Some{_}, dir))
  ap

# It says no only when it is full.
def full_link(+r0: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +so: M.Yes(Co.solid(item)), +ap: M.Yes(Pl.opens_up(Some{p}, dir)),
  +fit: Sp.Fit(r0, p, Sp.Link{True{}, item, k, odd, had, far}, c, c0), +no: M.No(Mo.taker(Some{p}, Some{c}, dir, B.supply(back), item))) -> M.No(Nat.is_lt(k, 10n)):
  Se.no_both(Nat.is_lt(k, 10n), (%Equal.trans(Bool, B.not_ahead(Some{B.Way{far, Sp.aim_of(p)}}, dir), True{}, True{}, ahead_is(far, p, dir, Ph.link_part(r0, p, c, c0, True{}, item, k, odd, had, far, fit), ap), {==}) : M.No(Nat.is_lt(k, 10n) && _)
    %Ph.door_asks(item, Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, dir, B.supply(back), so) : M.No(_)
    %Ph.link_cell(r0, p, c, c0, True{}, item, k, odd, had, far, fit) : M.No(Mo.taker(Some{Sp.span_part(far, p)}, Some{_}, dir, B.supply(back), item))
    %Ph.link_part(r0, p, c, c0, True{}, item, k, odd, had, far, fit) : M.No(Mo.taker(Some{_}, Some{c}, dir, B.supply(back), item))
    no))

def full_seen_in(+e: S.Hall, +w: B.Work, +j: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +so: M.Yes(Co.solid(item)), +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{j}), dir)), +no: M.No(Mo.any(Mo.outs(3n, S.h_parts(e), Some{j}, B.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item), B.cells_of(w), item)),
  +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +g2: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>}, +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(j, Sp.Link{True{}, item, k, odd, had, far}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w))) -> M.No(Nat.is_lt(k, 10n)):
  full_link(S.h_r(e), p, c, c0, item, k, odd, had, far, dir, back, so, (%g1 : M.Yes(Pl.opens_up(_, dir))
    ap), fit,
    (%g2 : M.No(Mo.taker(Some{p}, _, dir, B.supply(back), item))
     %g1 : M.No(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), j), dir, B.supply(back), item))
     Pl.or_no_l(Mo.takes(B.cells_of(w), item, Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}), False{},
       (%span_door(S.h_parts(e), j, far, p, dir, B.supply(back), item, g1, Ph.link_part(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit)) : M.No(Mo.any(_, B.cells_of(w), item))
         no))))

def full_seen(+e: S.Hall, +w: B.Work, +j: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +so: M.Yes(Co.solid(item)), +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{j}), dir)), +no: M.No(Mo.any(Mo.outs(3n, S.h_parts(e), Some{j}, B.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item), B.cells_of(w), item)),
  fo: Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Link{True{}, item, k, odd, had, far}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> M.No(Nat.is_lt(k, 10n)):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  full_seen_in(e, w, j, item, k, odd, had, far, dir, back, so, ap, no, p, c, c0, g1, g2, g3, fit, q)

# The door is one, and it is no gate.
def door_seen_in(+e: S.Hall, +j: Nat, +item: M.Item, +far: Nat, +dir: Game.Rot, +back: Nat, +p: B.Part, +g1: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ep: {p == Sp.span_part(far, p) : B.Part}) -> M.Both({Mo.outs(3n, S.h_parts(e), Some{j}, B.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item) == [Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}] : +List<Mo.Door>}, M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{j})))):
  (span_door(S.h_parts(e), j, far, p, dir, B.supply(back), item, g1, ep), (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), j), Some{p}, g1) : M.Yes(Mo.plain(_))
    span_plain(far, p, ep)))

def door_with(+e: S.Hall, +w: B.Work, +j: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +g2: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>}, +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(j, Sp.Link{True{}, item, k, odd, had, far}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w))) -> M.Both({Mo.outs(3n, S.h_parts(e), Some{j}, B.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item) == [Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}] : +List<Mo.Door>}, M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{j})))):
  door_seen_in(e, j, item, far, dir, back, p, g1, Ph.link_part(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit))

def door_seen(+e: S.Hall, +w: B.Work, +j: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, fo: Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Link{True{}, item, k, odd, had, far}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> M.Both({Mo.outs(3n, S.h_parts(e), Some{j}, B.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item) == [Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}] : +List<Mo.Door>}, M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{j})))):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  door_with(e, w, j, item, k, odd, had, far, dir, back, p, c, c0, g1, g2, g3, fit, q)

# ---- An item gets in ----

def done_link(+p: B.Part, +c: B.Cell, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +t: B.Tick, +w: B.Work, +j: Nat, +so: M.Yes(Co.solid(item)), +ep: {p == Sp.span_part(far, p) : B.Part}, +ec: {c == Sp.stock_cell(item, k, M.ones(odd), had, c) : B.Cell}, +g2: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, B.supply(back), item))) ->
    {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), Some{p}}, item, t, w)) == Se.done_of(w) : +List<Nat>}:
  %Equal.sym(B.Part, p, Sp.span_part(far, p), ep) : {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), Some{_}}, item, t, w)) == Se.done_of(w) : +List<Nat>}
  %Equal.sym(B.Work, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), Some{Sp.span_part(far, p)}}, item, t, w), B.put(j, En.stock(Sp.ore(item), 1n+k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had), False{}, w),
      Ph.span_lands(item, Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, dir, B.supply(back), t, w, j, so, (%ec : {List.get(&2, B.Cell, B.cells_of(w), j) == Some{_} : Maybe<&2, B.Cell>}
        g2), (%Ph.door_asks(item, Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, dir, B.supply(back), so) : M.Yes(_)
        %ec : M.Yes(Mo.taker(Some{Sp.span_part(far, p)}, Some{_}, dir, B.supply(back), item))
        %ep : M.Yes(Mo.taker(Some{_}, Some{c}, dir, B.supply(back), item))
        go))) : {Se.done_of(_) == Se.done_of(w) : +List<Nat>}
  Fd.done_put(j, En.stock(Sp.ore(item), 1n+k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had), False{}, w)

def item_in_with(+e: S.Hall, +xs: +List<Sp.Spot>, +w: B.Work, +t: B.Tick, +j: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{True{}, item, k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, None{}, xs, w), +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +go: M.Yes(Mo.takes(B.cells_of(w), item, Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})})), +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +g2: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>}, +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(j, Sp.Link{True{}, item, k, odd, had, far}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w))) -> M.Both(Ph.More(e, None{}, xs, j, Sp.Link{True{}, item, 1n+k, odd, had, far}, k, Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, w)), {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, w)) == Se.done_of(w) : +List<Nat>}):
  +tk = {(%g2 : M.Yes(Mo.taker(Some{p}, _, dir, B.supply(back), item))
     %g1 : M.Yes(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), j), dir, B.supply(back), item))
     go) : M.Yes(Mo.taker(Some{p}, Some{c}, dir, B.supply(back), item))}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), j), Some{p}, g1) : M.Both(Ph.More(e, None{}, xs, j, Sp.Link{True{}, item, 1n+k, odd, had, far}, k, Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), _}, item, t, w)), {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), _}, item, t, w)) == Se.done_of(w) : +List<Nat>})
  (Ph.link_more(e, None{}, xs, w, j, p, c, c0, True{}, item, k, odd, had, far, dir, B.supply(back), t, Nat.mul(3n, top), top, so, get, g1, g2, g3, fit, q, tk, st, fu),
    done_link(p, c, item, k, odd, had, far, dir, back, t, w, j, so, Ph.link_part(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit), Ph.link_cell(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit), g2, tk))

def item_in(+e: S.Hall, +xs: +List<Sp.Spot>, +w: B.Work, +t: B.Tick, +j: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{True{}, item, k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, None{}, xs, w), +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +go: M.Yes(Mo.takes(B.cells_of(w), item, Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})})), fo: Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Link{True{}, item, k, odd, had, far}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> M.Both(Ph.More(e, None{}, xs, j, Sp.Link{True{}, item, 1n+k, odd, had, far}, k, Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, w)), {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, w)) == Se.done_of(w) : +List<Nat>}):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  item_in_with(e, xs, w, t, j, item, k, odd, had, far, dir, back, top, so, get, st, fu, go, p, c, c0, g1, g2, g3, fit, q)

# ---- One round ----

# After k items.
def Room(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +k: Nat, +w: B.Work) -> Data:
  M.Both(Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), M.Both({Se.done_of(w) == Nil{} : +List<Nat>}, Pu.Fuel(Nat.mul(3n, top), top, w)))

def Round(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +k: Nat, +got: Maybe<&2, B.Work>) -> Data:
  St.OneOf(M.Both({got == None{} : Maybe<&2, B.Work>}, M.No(Nat.is_lt(Nat.add(k, n), 10n))), Sigma<&2, &2, B.Work, +v => M.Both({got == Some{v} : Maybe<&2, B.Work>}, Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, 1n+k, v))>)

def room_end(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +so: M.Yes(Co.solid(item)), +gb: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: B.Work, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, h: M.Both(Ph.More(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), j, Sp.Link{True{}, item, 1n+Nat.add(k, n), odd, had, far}, Nat.add(k, n), Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, w)), {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, w)) == Se.done_of(w) : +List<Nat>})) -> Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, 1n+k, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, w)):
  (+mo, +dd) = h
  ((%Fd.set_set(List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}, Sp.Link{True{}, item, 1n+Nat.add(k, n), odd, had, far}) : Pu.Stand(e, None{}, _, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, w))
      Ph.more_stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), j, Sp.Link{True{}, item, 1n+Nat.add(k, n), odd, had, far}, Nat.add(k, n), Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, w), mo)), (Equal.trans(+List<Nat>, Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, w)), Se.done_of(w), Nil{}, dd, dn), Ph.more_fuel(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), j, Sp.Link{True{}, item, 1n+Nat.add(k, n), odd, had, far}, Nat.add(k, n), Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, w), mo)))

def room_at(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +so: M.Yes(Co.solid(item)), +gb: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: B.Work, +ds: +List<B.Cell>, +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +go: M.Yes(Mo.takes(ds, item, Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})})), +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds)) -> Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, 1n+k, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, item, t, Mo.recell(w, ds))):
  +wd = {Mo.recell(w, ds) : B.Work}
  +gy = {Ta.get_set(List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, n, odd, had, far}, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}, gb) : {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), j) == Some{Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}} : Maybe<&2, Sp.Spot>}}
  +sd = {Fu.stand_flip(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), w, ds, fl, st) : Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), wd)}
  room_end(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, so, gb, ap, k, wd, Equal.trans(+List<Nat>, Se.done_of(wd), Se.done_of(w), Nil{}, Fd.done_cells(ds, w), dn),
    item_in(e, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), wd, t, j, item, Nat.add(k, n), odd, had, far, dir, back, top, so, gy, sd, Fu.fuel_flip(Nat.mul(3n, top), top, S.h_parts(e), w, ds, fl, fu),
      (%Equal.sym(+List<B.Cell>, B.cells_of(wd), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, item, Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}))
        go), Fi.found(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), wd, j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}, gy, sd)))

def round_in(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +so: M.Yes(Co.solid(item)), +gb: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: B.Work, +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +ds: +List<B.Cell>, +d: Mo.Door, +w2: B.Work,
  +pl: M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{j}))), +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds), in: Mo.In(d, [Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}]), +go: M.Yes(Mo.takes(B.cells_of(w), item, d)), +eo: {w2 == Mo.land(d, item, t, Mo.recell(w, ds)) : B.Work}) -> Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, 1n+k, w2):
  match in:
    case Inr{no}:
      Empty.absurd(Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, 1n+k, w2), no)
    case Inl{+ed}:
      %Equal.sym(B.Work, w2, Mo.land(d, item, t, Mo.recell(w, ds)), eo) : Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, 1n+k, _)
      %ed : Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, 1n+k, Mo.land(_, item, t, Mo.recell(w, ds)))
      room_at(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, so, gb, ap, k, w, ds, st, dn, fu,
        (%Mo.takes_same(Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, S.h_parts(e), B.cells_of(w), ds, item, fl, ((({==}, pl)), Unit{})) : M.Yes(_)
          %Equal.sym(Mo.Door, Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}, d, ed) : M.Yes(Mo.takes(B.cells_of(w), item, _))
          go), fl)

def round_land(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +so: M.Yes(Co.solid(item)), +gb: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: B.Work, +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +w2: B.Work, +pl: M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{j}))), l: Mo.Landing(S.h_parts(e), t, item, [Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}], w, w2)) -> Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, 1n+k, w2):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (in, l4) = l3
  (go, eo) = l4
  round_in(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, so, gb, ap, k, w, st, dn, fu, ds, d, w2, pl, fl, in, go, eo)

def round_go(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +so: M.Yes(Co.solid(item)), +gb: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: B.Work, +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +got: Maybe<&2, B.Work>, +pl: M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{j}))), +fo: Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}, S.h_parts(e), B.cells_of(w), S.h_olds(e)), +eo: {Mo.outs(3n, S.h_parts(e), Some{j}, B.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item) == [Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}] : +List<Mo.Door>}, gv: Mo.Given(S.h_parts(e), t, item, [Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}], w, got)) -> Round(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, k, got):
  match gv:
    case Inl{h}:
      (none, no) = h
      Inl{(none, full_seen(e, w, j, item, Nat.add(k, n), odd, had, far, dir, back, so, ap, (%Equal.sym(+List<Mo.Door>, Mo.outs(3n, S.h_parts(e), Some{j}, B.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item), [Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}], eo) : M.No(Mo.any(_, B.cells_of(w), item))
        no), fo))}
    case Inr{h}:
      (+out, h1) = h
      (some, l) = h1
      Inr{(out, (some, round_land(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, so, gb, ap, k, w, st, dn, fu, out, pl, l)))}

def round_with(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +so: M.Yes(Co.solid(item)), +gb: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: B.Work, +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +fo: Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}, S.h_parts(e), B.cells_of(w), S.h_olds(e)), d: M.Both({Mo.outs(3n, S.h_parts(e), Some{j}, B.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item) == [Mo.Door{Some{j}, dir, B.supply(back), B.part_at(S.h_parts(e), Some{j})}] : +List<Mo.Door>}, M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{j}))))) -> Round(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, k, B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w)):
  (+eo, +pl) = d
  round_go(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, so, gb, ap, k, w, st, dn, fu, B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w), pl, fo, eo, (%eo : Mo.Given(S.h_parts(e), t, item, _, w, B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w))
    Mo.give_is(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w, S.b_valves(e, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), B.cells_of(w), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), w, st)))))

def round_is(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +so: M.Yes(Co.solid(item)), +gb: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: B.Work, h: Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, k, w)) -> Round(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, k, B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w)):
  (+st, h1) = h
  (dn, fu) = h1
  +fo = {Fi.found(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}), w, j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}, Ta.get_set(List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j, Sp.Link{True{}, item, n, odd, had, far}, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}, gb), st) : Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Link{True{}, item, Nat.add(k, n), odd, had, far}, S.h_parts(e), B.cells_of(w), S.h_olds(e))}
  round_with(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, so, gb, ap, k, w, st, dn, fu, fo, door_seen(e, w, j, item, Nat.add(k, n), odd, had, far, dir, back, fo))

# ---- All rounds of a tick ----

# rest: what still waits, k: what went in.
def Fell(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +total: Nat, f: B.Fill) -> Data:
  match f:
    case B.Fill{+rest, +k, +w}:
      M.Both(Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, k, w), M.Both({Nat.add(rest, k) == total : Nat}, St.OneOf(T.Le(1n+rest, 1n), St.OneOf(M.No(Nat.is_lt(Nat.add(k, n), 10n)), T.Le(1n, k)))))

def sub_none(l: Nat) -> {Nat.sub(l, 0n) == l : Nat}:
  match l:
    case 0n:
      {==}
    case 1n+m:
      {==}

def fell_some(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +total: Nat, +m: Nat, +l: Nat, +k: Nat, +w: B.Work, +i: Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, k, w), +sum: {Nat.add(1n+l, k) == total : Nat}, r: Round(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, k, B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w)),
  next: @+v:B.Work -> @+i2:Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, 1n+k, v) -> Fell(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, total, B.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.Fill{l, 1n+k, v}))) -> Fell(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, total, B.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.fed(B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w), 1n+l, 1n, k, w))):
  match r:
    case Inl{+h}:
      +nn = {M.fst({B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w) == None{} : Maybe<&2, B.Work>}, M.No(Nat.is_lt(Nat.add(k, n), 10n)), h) : {B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w) == None{} : Maybe<&2, B.Work>}}
      %Equal.sym(Maybe<&2, B.Work>, B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w), None{}, nn) : Fell(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, total, B.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.fed(_, 1n+l, 1n, k, w)))
      %Equal.sym(B.Fill, B.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.Fill{1n+l, k, w}), B.Fill{1n+l, k, w}, Arr.fill_same(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, 1n+l, k, w, (%Equal.sym(Bool, Nat.is_le(1n, 1n+l), True{}, A.zero_le(l)) : {B.ripe_give(_, S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w) == None{} : Maybe<&2, B.Work>}
          nn))) : Fell(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, total, _)
      (i, (sum, Inr{Inl{M.snd({B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w) == None{} : Maybe<&2, B.Work>}, M.No(Nat.is_lt(Nat.add(k, n), 10n)), h)}}))
    case Inr{h}:
      (+v, h1) = h
      (some, i2) = h1
      %Equal.sym(Maybe<&2, B.Work>, B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w), Some{v}, some) : Fell(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, total, B.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.fed(_, 1n+l, 1n, k, w)))
      %Equal.sym(Nat, Nat.sub(l, 0n), l, sub_none(l)) : Fell(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, total, B.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.Fill{_, 1n+k, v}))
      next(v, i2)

law fell_is:
  for m: Nat
  for +e: S.Hall
  for +t: B.Tick
  for +xs: +List<Sp.Spot>
  for +j: Nat
  for +far: Nat
  for +item: M.Item
  for +n: Nat
  for +odd: Bool
  for +had: Bool
  for +n2: Nat
  for +dir: Game.Rot
  for +back: Nat
  for +top: Nat
  for +so: M.Yes(Co.solid(item))
  for +gb: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{True{}, item, n2, 3n, 0n, j}), j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}
  for +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{j}), dir))
  for +total: Nat
  for l: Nat
  for +k: Nat
  for +w: B.Work
  for +i: Room(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, k, w)
  for +sum: {Nat.add(l, k) == total : Nat}
  for +more: T.Le(1n, Nat.add(m, k))
  Fell(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, total, B.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.Fill{l, k, w}))

def fell_is(m, e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, so, gb, ap, total, l, k, w, i, sum, more):
  match m l:
    case 0n +l:
      (i, (sum, Inr{Inr{more}}))
    case 1n++m 0n:
      %Equal.sym(B.Fill, B.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.Fill{0n, k, w}), B.Fill{0n, k, w}, Arr.fill_same(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, 0n, k, w, {==})) : Fell(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, total, _)
      (i, (sum, Inl{{==}}))
    case 1n++m 1n++l:
      %Equal.sym(Bool, Nat.is_le(1n, 1n+l), True{}, A.zero_le(l)) : Fell(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, total, B.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, B.fed(B.ripe_give(_, S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w), 1n+l, 1n, k, w)))
      fell_some(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, total, m, l, k, w, i, sum, round_is(e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, so, gb, ap, k, w, i),
        +v => +i2 => fell_is(m, e, t, xs, j, far, item, n, odd, had, n2, dir, back, top, so, gb, ap, total, l, 1n+k, v, i2, Equal.trans(Nat, Nat.add(l, 1n+k), 1n+Nat.add(l, k), total, A.add_succ(l, k), sum),
          (%Equal.sym(Nat, Nat.add(m, 1n+k), 1n+Nat.add(m, k), A.add_succ(m, k)) : T.Le(1n, _)
            A.zero_le(Nat.add(m, k)))))
