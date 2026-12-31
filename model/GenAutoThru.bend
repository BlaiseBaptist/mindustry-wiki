import Base
import ./Arith.bend as A
import ./GenAutoRefuse.bend as Rf
import ./GenAutoCert.bend as C
import ./GenAutoRead.bend as Rd
import ./GenAutoFire.bend as Fi
import ./GenAutoFuel.bend as Fu
import ./GenAutoFeed.bend as Fd
import ./GenAutoPhase.bend as Ph
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenPhaseDoor.bend as Dn
import ./GenAutoOk.bend as Ok
import ./GenAutoFill.bend as Fl
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenAutoTally.bend as Ta
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./GenPhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# An inlet that stands before a phase conveyor gives it its items. While it
# does, the end of the conveyor holds no credit; the true one is beside it.

# ---- The one door ----

def span_door(+parts: +List<G.Part>, +j: Nat, +far: Nat, +p: G.Part, +dir: Game.Rot, +f: B.From, +item: Nat, +gp: {List.get(&2, G.Part, parts, j) == Some{p} : Maybe<&2, G.Part>}, +ep: {p == Sp.span_part(far, p) : G.Part}) ->
    {Mo.outs(3n, parts, Some{j}, G.part_at(parts, Some{j}), dir, f, item) == [Mo.Door{Some{j}, dir, f, G.part_at(parts, Some{j})}] : +List<Mo.Door>}:
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, j), Some{p}, gp) : {Mo.outs(3n, parts, Some{j}, _, dir, f, item) == [Mo.Door{Some{j}, dir, f, _}] : +List<Mo.Door>}
  %Equal.sym(G.Part, p, Sp.span_part(far, p), ep) : {Mo.outs(3n, parts, Some{j}, Some{_}, dir, f, item) == [Mo.Door{Some{j}, dir, f, Some{_}}] : +List<Mo.Door>}
  {==}

def span_plain(+far: Nat, +p: G.Part, +ep: {p == Sp.span_part(far, p) : G.Part}) -> M.Yes(Mo.plain(Some{p})):
  Ph.plain_as(p, Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), ep)

def ahead_is(+far: Nat, +p: G.Part, +dir: Game.Rot, +ep: {p == Sp.span_part(far, p) : G.Part}, +ap: M.Yes(Ok.opens_up(Some{p}, dir))) -> M.Yes(B.not_ahead(Some{B.Way{far, Sp.aim_of(p)}}, dir)):
  %ep : M.Yes(Ok.opens_up(Some{_}, dir))
  ap

# It says no only when it is full.
def full_link(+r0: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +ap: M.Yes(Ok.opens_up(Some{p}, dir)),
  +fit: Sp.Fit(r0, p, C.Link{True{}, item, k, odd, had, far}, c, c0), +no: M.No(Mo.taker(Some{p}, Some{c}, dir, B.supply(back), item))) -> M.No(Nat.is_lt(k, 10n)):
  Se.no_both(Nat.is_lt(k, 10n), (%Equal.trans(Bool, B.not_ahead(Some{B.Way{far, Sp.aim_of(p)}}, dir), True{}, True{}, ahead_is(far, p, dir, Ph.link_part(r0, p, c, c0, True{}, item, k, odd, had, far, fit), ap), {==}) : M.No(Nat.is_lt(k, 10n) && _)
    %Dn.door_asks(Sp.ore(Sp.r_mk(r0), item), Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, dir, B.supply(back)) : M.No(_)
    %Ph.link_cell(r0, p, c, c0, True{}, item, k, odd, had, far, fit) : M.No(Mo.taker(Some{Sp.span_part(far, p)}, Some{_}, dir, B.supply(back), item))
    %Ph.link_part(r0, p, c, c0, True{}, item, k, odd, had, far, fit) : M.No(Mo.taker(Some{_}, Some{c}, dir, B.supply(back), item))
    no))

def full_seen_in(+e: S.Hall, +w: G.Work, +j: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +ap: M.Yes(Ok.opens_up(G.part_at(S.h_parts(e), Some{j}), dir)), +no: M.No(Mo.any(Mo.outs(3n, S.h_parts(e), Some{j}, G.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item), G.cells_of(w), item)),
  +p: G.Part, +c: G.Cell, +c0: G.Cell, +g1: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}, +g2: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +g3: {List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>}, +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(j, C.Link{True{}, item, k, odd, had, far}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w))) -> M.No(Nat.is_lt(k, 10n)):
  full_link(S.h_r(e), p, c, c0, item, k, odd, had, far, dir, back, (%g1 : M.Yes(Ok.opens_up(_, dir))
    ap), fit,
    (%g2 : M.No(Mo.taker(Some{p}, _, dir, B.supply(back), item))
     %g1 : M.No(Mo.taker(_, List.get(&2, G.Cell, G.cells_of(w), j), dir, B.supply(back), item))
     Rf.or_no_l(Mo.takes(G.cells_of(w), item, Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}), False{},
       (%span_door(S.h_parts(e), j, far, p, dir, B.supply(back), item, g1, Ph.link_part(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit)) : M.No(Mo.any(_, G.cells_of(w), item))
         no))))

def full_seen(+e: S.Hall, +w: G.Work, +j: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +ap: M.Yes(Ok.opens_up(G.part_at(S.h_parts(e), Some{j}), dir)), +no: M.No(Mo.any(Mo.outs(3n, S.h_parts(e), Some{j}, G.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item), G.cells_of(w), item)),
  fo: Rd.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, C.Link{True{}, item, k, odd, had, far}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> M.No(Nat.is_lt(k, 10n)):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  full_seen_in(e, w, j, item, k, odd, had, far, dir, back, ap, no, p, c, c0, g1, g2, g3, fit, q)

# The door is one, and it is no gate.
def door_seen_in(+e: S.Hall, +j: Nat, +item: Nat, +far: Nat, +dir: Game.Rot, +back: Nat, +p: G.Part, +g1: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}, +ep: {p == Sp.span_part(far, p) : G.Part}) -> M.Both({Mo.outs(3n, S.h_parts(e), Some{j}, G.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item) == [Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}] : +List<Mo.Door>}, M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{j})))):
  (span_door(S.h_parts(e), j, far, p, dir, B.supply(back), item, g1, ep), (%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, S.h_parts(e), j), Some{p}, g1) : M.Yes(Mo.plain(_))
    span_plain(far, p, ep)))

def door_with(+e: S.Hall, +w: G.Work, +j: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +g1: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}, +g2: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +g3: {List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>}, +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(j, C.Link{True{}, item, k, odd, had, far}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w))) -> M.Both({Mo.outs(3n, S.h_parts(e), Some{j}, G.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item) == [Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}] : +List<Mo.Door>}, M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{j})))):
  door_seen_in(e, j, item, far, dir, back, p, g1, Ph.link_part(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit))

def door_seen(+e: S.Hall, +w: G.Work, +j: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, fo: Rd.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, C.Link{True{}, item, k, odd, had, far}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> M.Both({Mo.outs(3n, S.h_parts(e), Some{j}, G.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item) == [Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}] : +List<Mo.Door>}, M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{j})))):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  door_with(e, w, j, item, k, odd, had, far, dir, back, p, c, c0, g1, g2, g3, fit, q)

# ---- An item gets in ----

def done_link(+mk: G.Maker, +p: G.Part, +c: G.Cell, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +t: B.Tick, +w: G.Work, +j: Nat, +ep: {p == Sp.span_part(far, p) : G.Part}, +ec: {c == Sp.stock_cell(mk, item, k, M.ones(odd), had, c) : G.Cell}, +g2: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, B.supply(back), item))) ->
    {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), Some{p}}, item, t, w)) == Se.done_of(w) : +List<Nat>}:
  %Equal.sym(G.Part, p, Sp.span_part(far, p), ep) : {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), Some{_}}, item, t, w)) == Se.done_of(w) : +List<Nat>}
  %Equal.sym(G.Work, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), Some{Sp.span_part(far, p)}}, item, t, w), G.put(j, En.stock(Sp.ore(mk, item), 1n+k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had), False{}, w),
      Dn.span_lands(Sp.ore(mk, item), Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, dir, B.supply(back), t, w, j, (%ec : {List.get(&2, G.Cell, G.cells_of(w), j) == Some{_} : Maybe<&2, G.Cell>}
        g2), (%Dn.door_asks(Sp.ore(mk, item), Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, dir, B.supply(back)) : M.Yes(_)
        %ec : M.Yes(Mo.taker(Some{Sp.span_part(far, p)}, Some{_}, dir, B.supply(back), item))
        %ep : M.Yes(Mo.taker(Some{_}, Some{c}, dir, B.supply(back), item))
        go))) : {Se.done_of(_) == Se.done_of(w) : +List<Nat>}
  Fd.done_put(j, En.stock(Sp.ore(mk, item), 1n+k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had), False{}, w)

def item_in_with(+e: S.Hall, +xs: +List<C.Spot>, +w: G.Work, +t: B.Tick, +j: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +get: {List.get(&2, C.Spot, xs, j) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, None{}, xs, w), +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +go: M.Yes(Mo.takes(G.cells_of(w), item, Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})})), +p: G.Part, +c: G.Cell, +c0: G.Cell, +g1: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}, +g2: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +g3: {List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>}, +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(j, C.Link{True{}, item, k, odd, had, far}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w))) -> M.Both(Ph.More(e, None{}, xs, j, C.Link{True{}, item, 1n+k, odd, had, far}, k, Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, w)), {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, w)) == Se.done_of(w) : +List<Nat>}):
  +tk = {(%g2 : M.Yes(Mo.taker(Some{p}, _, dir, B.supply(back), item))
     %g1 : M.Yes(Mo.taker(_, List.get(&2, G.Cell, G.cells_of(w), j), dir, B.supply(back), item))
     go) : M.Yes(Mo.taker(Some{p}, Some{c}, dir, B.supply(back), item))}
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, S.h_parts(e), j), Some{p}, g1) : M.Both(Ph.More(e, None{}, xs, j, C.Link{True{}, item, 1n+k, odd, had, far}, k, Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), _}, item, t, w)), {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), _}, item, t, w)) == Se.done_of(w) : +List<Nat>})
  (Ph.link_more(e, None{}, xs, w, j, p, c, c0, True{}, item, k, odd, had, far, dir, B.supply(back), t, Nat.mul(3n, top), top, get, g1, g2, g3, fit, q, tk, st, fu),
    done_link(Sp.r_mk(S.h_r(e)), p, c, item, k, odd, had, far, dir, back, t, w, j, Ph.link_part(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit), Ph.link_cell(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit), g2, tk))

def item_in(+e: S.Hall, +xs: +List<C.Spot>, +w: G.Work, +t: B.Tick, +j: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +top: Nat, +get: {List.get(&2, C.Spot, xs, j) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, None{}, xs, w), +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +go: M.Yes(Mo.takes(G.cells_of(w), item, Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})})), fo: Rd.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, C.Link{True{}, item, k, odd, had, far}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> M.Both(Ph.More(e, None{}, xs, j, C.Link{True{}, item, 1n+k, odd, had, far}, k, Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, w)), {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, w)) == Se.done_of(w) : +List<Nat>}):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  item_in_with(e, xs, w, t, j, item, k, odd, had, far, dir, back, top, get, st, fu, go, p, c, c0, g1, g2, g3, fit, q)

# ---- One round ----

# After k items.
def Room(+e: S.Hall, +t: B.Tick, +xs: +List<C.Spot>, +j: Nat, +far: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +side: Game.Rot, +dir: Game.Rot, +back: Nat, +top: Nat, +k: Nat, +w: G.Work) -> Data:
  M.Both(Pu.Stand(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), M.Both({Se.done_of(w) == Nil{} : +List<Nat>}, Pu.Fuel(Nat.mul(3n, top), top, w)))

def Round(+e: S.Hall, +t: B.Tick, +xs: +List<C.Spot>, +j: Nat, +far: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +side: Game.Rot, +dir: Game.Rot, +back: Nat, +top: Nat, +k: Nat, +got: Maybe<&2, G.Work>) -> Data:
  St.OneOf(M.Both({got == None{} : Maybe<&2, G.Work>}, M.No(Nat.is_lt(Nat.add(k, n), 10n))), Sigma<&2, &2, G.Work, +v => M.Both({got == Some{v} : Maybe<&2, G.Work>}, Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, 1n+k, v))>)

def room_end(+e: S.Hall, +t: B.Tick, +xs: +List<C.Spot>, +j: Nat, +far: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +side: Game.Rot, +dir: Game.Rot, +back: Nat, +top: Nat, +gb: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, +ap: M.Yes(Ok.opens_up(G.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: G.Work, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, h: M.Both(Ph.More(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), j, C.Link{True{}, item, 1n+Nat.add(k, n), odd, had, far}, Nat.add(k, n), Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, w)), {Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, w)) == Se.done_of(w) : +List<Nat>})) -> Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, 1n+k, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, w)):
  (+mo, +dd) = h
  ((%Fd.set_set(List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}, C.Link{True{}, item, 1n+Nat.add(k, n), odd, had, far}) : Pu.Stand(e, None{}, _, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, w))
      Ph.more_stand(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), j, C.Link{True{}, item, 1n+Nat.add(k, n), odd, had, far}, Nat.add(k, n), Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, w), mo)), (Equal.trans(+List<Nat>, Se.done_of(Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, w)), Se.done_of(w), Nil{}, dd, dn), Ph.more_fuel(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), j, C.Link{True{}, item, 1n+Nat.add(k, n), odd, had, far}, Nat.add(k, n), Nat.mul(3n, top), top, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, w), mo)))

def room_at(+e: S.Hall, +t: B.Tick, +xs: +List<C.Spot>, +j: Nat, +far: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +side: Game.Rot, +dir: Game.Rot, +back: Nat, +top: Nat, +gb: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, +ap: M.Yes(Ok.opens_up(G.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: G.Work, +ds: +List<G.Cell>, +st: Pu.Stand(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +go: M.Yes(Mo.takes(ds, item, Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})})), +fl: Mo.Flipped(S.h_parts(e), G.cells_of(w), ds)) -> Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, 1n+k, Mo.land(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, item, t, Mo.recell(w, ds))):
  +wd = {Mo.recell(w, ds) : G.Work}
  +gy = {Ta.get_set(List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, n, odd, had, far}, C.Link{True{}, item, Nat.add(k, n), odd, had, far}, gb) : {List.get(&2, C.Spot, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), j) == Some{C.Link{True{}, item, Nat.add(k, n), odd, had, far}} : Maybe<&2, C.Spot>}}
  +sd = {Fu.stand_flip(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), w, ds, fl, st) : Pu.Stand(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), wd)}
  room_end(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, gb, ap, k, wd, Equal.trans(+List<Nat>, Se.done_of(wd), Se.done_of(w), Nil{}, Fd.done_cells(ds, w), dn),
    item_in(e, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), wd, t, j, item, Nat.add(k, n), odd, had, far, dir, back, top, gy, sd, Fu.fuel_flip(Nat.mul(3n, top), top, S.h_parts(e), w, ds, fl, fu),
      (%Equal.sym(+List<G.Cell>, G.cells_of(wd), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, item, Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}))
        go), Fi.found(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), wd, j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}, gy, sd)))

def round_in(+e: S.Hall, +t: B.Tick, +xs: +List<C.Spot>, +j: Nat, +far: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +side: Game.Rot, +dir: Game.Rot, +back: Nat, +top: Nat, +gb: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, +ap: M.Yes(Ok.opens_up(G.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: G.Work, +st: Pu.Stand(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +ds: +List<G.Cell>, +d: Mo.Door, +w2: G.Work,
  +pl: M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{j}))), +fl: Mo.Flipped(S.h_parts(e), G.cells_of(w), ds), in: Mo.In(d, [Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}]), +go: M.Yes(Mo.takes(G.cells_of(w), item, d)), +eo: {w2 == Mo.land(d, item, t, Mo.recell(w, ds)) : G.Work}) -> Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, 1n+k, w2):
  match in:
    case Inr{no}:
      Empty.absurd(Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, 1n+k, w2), no)
    case Inl{+ed}:
      %Equal.sym(G.Work, w2, Mo.land(d, item, t, Mo.recell(w, ds)), eo) : Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, 1n+k, _)
      %ed : Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, 1n+k, Mo.land(_, item, t, Mo.recell(w, ds)))
      room_at(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, gb, ap, k, w, ds, st, dn, fu,
        (%Mo.takes_same(Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, S.h_parts(e), G.cells_of(w), ds, item, fl, ((({==}, pl)), Unit{})) : M.Yes(_)
          %Equal.sym(Mo.Door, Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}, d, ed) : M.Yes(Mo.takes(G.cells_of(w), item, _))
          go), fl)

def round_land(+e: S.Hall, +t: B.Tick, +xs: +List<C.Spot>, +j: Nat, +far: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +side: Game.Rot, +dir: Game.Rot, +back: Nat, +top: Nat, +gb: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, +ap: M.Yes(Ok.opens_up(G.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: G.Work, +st: Pu.Stand(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +w2: G.Work, +pl: M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{j}))), l: Mo.Landing(S.h_parts(e), t, item, [Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}], w, w2)) -> Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, 1n+k, w2):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (in, l4) = l3
  (go, eo) = l4
  round_in(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, gb, ap, k, w, st, dn, fu, ds, d, w2, pl, fl, in, go, eo)

def round_go(+e: S.Hall, +t: B.Tick, +xs: +List<C.Spot>, +j: Nat, +far: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +side: Game.Rot, +dir: Game.Rot, +back: Nat, +top: Nat, +gb: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, +ap: M.Yes(Ok.opens_up(G.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: G.Work, +st: Pu.Stand(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +got: Maybe<&2, G.Work>, +pl: M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{j}))), +fo: Rd.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}, S.h_parts(e), G.cells_of(w), S.h_olds(e)), +eo: {Mo.outs(3n, S.h_parts(e), Some{j}, G.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item) == [Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}] : +List<Mo.Door>}, gv: Mo.Given(S.h_parts(e), t, item, [Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}], w, got)) -> Round(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, k, got):
  match gv:
    case Inl{h}:
      (none, no) = h
      Inl{(none, full_seen(e, w, j, item, Nat.add(k, n), odd, had, far, dir, back, ap, (%Equal.sym(+List<Mo.Door>, Mo.outs(3n, S.h_parts(e), Some{j}, G.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item), [Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}], eo) : M.No(Mo.any(_, G.cells_of(w), item))
        no), fo))}
    case Inr{h}:
      (+out, h1) = h
      (some, l) = h1
      Inr{(out, (some, round_land(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, gb, ap, k, w, st, dn, fu, out, pl, l)))}

def round_with(+e: S.Hall, +t: B.Tick, +xs: +List<C.Spot>, +j: Nat, +far: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +side: Game.Rot, +dir: Game.Rot, +back: Nat, +top: Nat, +gb: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, +ap: M.Yes(Ok.opens_up(G.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: G.Work, +st: Pu.Stand(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +fo: Rd.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}, S.h_parts(e), G.cells_of(w), S.h_olds(e)), d: M.Both({Mo.outs(3n, S.h_parts(e), Some{j}, G.part_at(S.h_parts(e), Some{j}), dir, B.supply(back), item) == [Mo.Door{Some{j}, dir, B.supply(back), G.part_at(S.h_parts(e), Some{j})}] : +List<Mo.Door>}, M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{j}))))) -> Round(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, k, G.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w)):
  (+eo, +pl) = d
  round_go(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, gb, ap, k, w, st, dn, fu, G.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w), pl, fo, eo, (%eo : Mo.Given(S.h_parts(e), t, item, _, w, G.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w))
    Mo.give_is(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w, S.b_valves(e, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), G.cells_of(w), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), w, st)))))

def round_is(+e: S.Hall, +t: B.Tick, +xs: +List<C.Spot>, +j: Nat, +far: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +side: Game.Rot, +dir: Game.Rot, +back: Nat, +top: Nat, +gb: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, +ap: M.Yes(Ok.opens_up(G.part_at(S.h_parts(e), Some{j}), dir)), +k: Nat, +w: G.Work, h: Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, k, w)) -> Round(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, k, G.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w)):
  (+st, h1) = h
  (dn, fu) = h1
  +fo = {Fi.found(e, None{}, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}), w, j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}, Ta.get_set(List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j, C.Link{True{}, item, n, odd, had, far}, C.Link{True{}, item, Nat.add(k, n), odd, had, far}, gb), st) : Rd.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, C.Link{True{}, item, Nat.add(k, n), odd, had, far}, S.h_parts(e), G.cells_of(w), S.h_olds(e))}
  round_with(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, gb, ap, k, w, st, dn, fu, fo, door_seen(e, w, j, item, Nat.add(k, n), odd, had, far, dir, back, fo))

# ---- All rounds of a tick ----

# rest: what still waits, k: what went in.
def Fell(+e: S.Hall, +t: B.Tick, +xs: +List<C.Spot>, +j: Nat, +far: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +side: Game.Rot, +dir: Game.Rot, +back: Nat, +top: Nat, +total: Nat, f: G.Fill) -> Data:
  match f:
    case G.Fill{+rest, +k, +w}:
      M.Both(Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, k, w), M.Both({Nat.add(rest, k) == total : Nat}, St.OneOf(T.Le(1n+rest, 1n), St.OneOf(M.No(Nat.is_lt(Nat.add(k, n), 10n)), T.Le(1n, k)))))

def sub_none(l: Nat) -> {Nat.sub(l, 0n) == l : Nat}:
  match l:
    case 0n:
      {==}
    case 1n+m:
      {==}

def fell_some(+e: S.Hall, +t: B.Tick, +xs: +List<C.Spot>, +j: Nat, +far: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +side: Game.Rot, +dir: Game.Rot, +back: Nat, +top: Nat, +total: Nat, +m: Nat, +l: Nat, +k: Nat, +w: G.Work, +i: Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, k, w), +sum: {Nat.add(1n+l, k) == total : Nat}, r: Round(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, k, G.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w)),
  next: @+v:G.Work -> @+i2:Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, 1n+k, v) -> Fell(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, total, G.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, G.Fill{l, 1n+k, v}))) -> Fell(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, total, G.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, G.fed(G.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w), 1n+l, 1n, k, w))):
  match r:
    case Inl{+h}:
      +nn = {M.fst({G.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w) == None{} : Maybe<&2, G.Work>}, M.No(Nat.is_lt(Nat.add(k, n), 10n)), h) : {G.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w) == None{} : Maybe<&2, G.Work>}}
      %Equal.sym(Maybe<&2, G.Work>, G.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w), None{}, nn) : Fell(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, total, G.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, G.fed(_, 1n+l, 1n, k, w)))
      %Equal.sym(G.Fill, G.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, G.Fill{1n+l, k, w}), G.Fill{1n+l, k, w}, Fl.fill_same(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, 1n+l, k, w, (%Equal.sym(Bool, Nat.is_le(1n, 1n+l), True{}, A.zero_le(l)) : {G.ripe_give(_, S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w) == None{} : Maybe<&2, G.Work>}
          nn))) : Fell(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, total, _)
      (i, (sum, Inr{Inl{M.snd({G.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w) == None{} : Maybe<&2, G.Work>}, M.No(Nat.is_lt(Nat.add(k, n), 10n)), h)}}))
    case Inr{h}:
      (+v, h1) = h
      (some, i2) = h1
      %Equal.sym(Maybe<&2, G.Work>, G.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w), Some{v}, some) : Fell(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, total, G.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, G.fed(_, 1n+l, 1n, k, w)))
      %Equal.sym(Nat, Nat.sub(l, 0n), l, sub_none(l)) : Fell(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, total, G.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, G.Fill{_, 1n+k, v}))
      next(v, i2)

law fell_is:
  for m: Nat
  for +e: S.Hall
  for +t: B.Tick
  for +xs: +List<C.Spot>
  for +j: Nat
  for +far: Nat
  for +item: Nat
  for +n: Nat
  for +odd: Bool
  for +had: Bool
  for +n2: Nat
  for +side: Game.Rot
  for +dir: Game.Rot
  for +back: Nat
  for +top: Nat
  for +gb: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{True{}, item, n2, 3n, 0n, j, side}), j) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}
  for +ap: M.Yes(Ok.opens_up(G.part_at(S.h_parts(e), Some{j}), dir))
  for +total: Nat
  for l: Nat
  for +k: Nat
  for +w: G.Work
  for +i: Room(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, k, w)
  for +sum: {Nat.add(l, k) == total : Nat}
  for +more: T.Le(1n, Nat.add(m, k))
  Fell(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, total, G.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, G.Fill{l, k, w}))

def fell_is(m, e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, gb, ap, total, l, k, w, i, sum, more):
  match m l:
    case 0n +l:
      (i, (sum, Inr{Inr{more}}))
    case 1n++m 0n:
      %Equal.sym(G.Fill, G.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, G.Fill{0n, k, w}), G.Fill{0n, k, w}, Fl.fill_same(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, 0n, k, w, {==})) : Fell(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, total, _)
      (i, (sum, Inl{{==}}))
    case 1n++m 1n++l:
      %Equal.sym(Bool, Nat.is_le(1n, 1n+l), True{}, A.zero_le(l)) : Fell(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, total, G.fill.go(m, S.h_parts(e), t, Some{j}, dir, back, 1n, item, G.fed(G.ripe_give(_, S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w), 1n+l, 1n, k, w)))
      fell_some(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, total, m, l, k, w, i, sum, round_is(e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, gb, ap, k, w, i),
        +v => +i2 => fell_is(m, e, t, xs, j, far, item, n, odd, had, n2, side, dir, back, top, gb, ap, total, l, 1n+k, v, i2, Equal.trans(Nat, Nat.add(l, 1n+k), 1n+Nat.add(l, k), total, A.add_succ(l, k), sum),
          (%Equal.sym(Nat, Nat.add(m, 1n+k), 1n+Nat.add(m, k), A.add_succ(m, k)) : T.Le(1n, _)
            A.zero_le(Nat.add(m, k)))))
