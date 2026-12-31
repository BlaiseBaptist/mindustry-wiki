import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastFrame.bend as W
import ./LastLead.bend as V
import ./LastQuiet.bend as Q
import ./LastSplit.bend as S
import ./LastTrail.bend as X
import ./LastWay.bend as Y
import ./Machine.bend as M
import ./Ports.bend as P

# The last case of four needed smelters, part 6: a print at its start, whatever its tiles and their order.
# Every block is empty and stands in the update order once if it is updated at all, else not.

# ---- One block ----

# An empty cell of the kind the block needs; u says whether it is in the update order.
def empty_in(u: Bool, x: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>) -> Bool:
  match x c:
    case None{} None{}:
      True{}
    case Some{B.Track{speed, arm, rot, front, al}} Some{B.Belt{load, +low, +nap}}:
      u && (V.bare(load, low) && Nat.is_eq(nap, 0n))
    case Some{B.Oven{on, gain, full, near}} Some{B.Smelt{coal, sand, made, +progress, turn}}:
      u && ((U32.is_eq(gain, 1) && U32.is_eq(full, 40)) && H.seated(1n, progress))
    case Some{B.Hub{near}} Some{B.Held{held, from, gate, age, +sand, +coal, silicon}}:
      u && ((Nat.is_eq(sand, 0n) && Nat.is_eq(coal, 0n)) && Bool.not(gate))
    case Some{B.Span{phase, on, to, open, near}} Some{B.Stock{sand, coal, silicon, take, +turn, buffer, count, had}}:
      u && Nat.is_eq(turn, 0n)
    case Some{B.Gate{kind, item, near}} Some{B.Flips{e, n, w, s}}:
      Bool.not(u)
    case Some{B.Cross{near}} Some{c}:
      True{}
    case Some{B.Lifter{item, unit, full}} Some{c}:
      True{}
    case Some{B.Stack{dock, front, near}} Some{c}:
      True{}
    case Some{B.Sink{}} Some{c}:
      True{}
    case Some{B.Fixed{}} Some{c}:
      True{}
    case x c:
      False{}

# What B.trays makes of a block.
def trayed(any: Bool, tray: Bool, p: B.Part, dock: B.Dock, front: Maybe<&2, Nat>, ws: +List<B.Way>) -> B.Part:
  match any:
    case False{}:
      p
    case True{}:
      B.stacked(tray, p, dock, front, ws)

def pull_raw(m: Maybe<&2, B.Part>, it: M.Item) -> M.Yes(H.drawn(Q.some_part(m), Q.rawk(), it)):
  match m it:
    case None{} it:
      {==}
    case Some{p} M.Coal{}:
      {==}
    case Some{p} M.Sand{}:
      {==}
    case Some{p} M.Silicon{}:
      {==}

def pulls_raw(+parts: +List<B.Part>, +set: Maybe<&2, M.Item>, +to: Nat, +it: M.Item) -> M.Yes(H.pulls(parts, Q.raws(parts), set, Q.rawk(), to, it)):
  +g = {H.lets(set, it) && H.source(List.get(&2, B.Part, parts, to)) : Bool}
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, Q.raws(parts), to), Q.some_part(List.get(&2, B.Part, parts, to)), Q.raws_get(parts, to)) : M.Yes(H.imp(g, H.drawn(_, Q.rawk(), it)))
  Q.imp_true(g, H.drawn(Q.some_part(List.get(&2, B.Part, parts, to)), Q.rawk(), it), pull_raw(List.get(&2, B.Part, parts, to), it))

def partners_raw(ps: +List<B.Partner>, +parts: +List<B.Part>, +i: Nat, +set: Maybe<&2, M.Item>) -> M.Yes(H.partners_ok(ps, parts, Q.raws(parts), i, set, Q.rawk())):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, used}, +rest}:
      +ms = Q.raws(parts)
      +a = H.pulls(parts, ms, set, Q.rawk(), to, M.Coal{})
      +b = H.pulls(parts, ms, set, Q.rawk(), to, M.Sand{})
      +c = H.pulls(parts, ms, set, Q.rawk(), to, M.Silicon{})
      +f = H.flow(parts, ms, Q.rawk(), Some{to}, dir, B.plain(i))
      M.joined((a && (b && c)) && f, H.partners_ok(rest, parts, ms, i, set, Q.rawk()),
        M.joined(a && (b && c), f, M.joined(a, b && c, pulls_raw(parts, set, to, M.Coal{}), M.joined(b, c, pulls_raw(parts, set, to, M.Sand{}), pulls_raw(parts, set, to, M.Silicon{}))), Q.flow_raw(parts, Some{to}, dir, B.plain(i))),
        partners_raw(rest, parts, i, set))

def flips_empty(rot: Game.Rot, +kind: B.Valve, +item: Maybe<&2, M.Item>, +near: B.Four) -> M.Yes(empty_in(False{}, Some{B.Gate{kind, item, near}}, Some{B.flips_of(rot)})):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def flips_hold(rot: Game.Rot, +parts: +List<B.Part>, +i: Nat, +p: B.Part) -> M.Yes(H.hold(parts, Q.raws(parts), i, p, Q.rawm(), B.flips_of(rot))):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def tile_empty(any: Bool, b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +t: B.Tile, +places: +List<B.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +used: +List<Nat>, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>) ->
    M.Yes(empty_in(B.updates(b), Some{trayed(any, B.stack_block(b), B.part_of(b, rot, item, t, M.Nominal{}, places, i, on, ws), dock, front, near)}, Some{B.fresh(b, rot, ws, used)})):
  match any b:
    case False{} B.Smelter{}:
      {==}
    case False{} B.Node{}:
      {==}
    case False{} B.Conveyor{}:
      {==}
    case False{} B.Titanium{}:
      {==}
    case False{} B.Armored{}:
      {==}
    case False{} B.Plastanium{}:
      {==}
    case False{} B.Junction{}:
      {==}
    case False{} B.Bridge{}:
      {==}
    case False{} B.Phase{}:
      {==}
    case False{} B.Sorter{}:
      flips_empty(rot, B.Sort{}, item, B.four(ws))
    case False{} B.Inverted{}:
      flips_empty(rot, B.Invert{}, item, B.four(ws))
    case False{} B.Router{}:
      {==}
    case False{} B.Distributor{}:
      {==}
    case False{} B.Overflow{}:
      flips_empty(rot, B.Over{}, item, B.four(ws))
    case False{} B.Underflow{}:
      flips_empty(rot, B.Under{}, item, B.four(ws))
    case False{} B.Unloader{}:
      {==}
    case False{} B.Driver{}:
      {==}
    case False{} B.Void{}:
      {==}
    case True{} B.Smelter{}:
      {==}
    case True{} B.Node{}:
      {==}
    case True{} B.Conveyor{}:
      {==}
    case True{} B.Titanium{}:
      {==}
    case True{} B.Armored{}:
      {==}
    case True{} B.Plastanium{}:
      {==}
    case True{} B.Junction{}:
      {==}
    case True{} B.Bridge{}:
      {==}
    case True{} B.Phase{}:
      {==}
    case True{} B.Sorter{}:
      flips_empty(rot, B.Sort{}, item, B.four(ws))
    case True{} B.Inverted{}:
      flips_empty(rot, B.Invert{}, item, B.four(ws))
    case True{} B.Router{}:
      {==}
    case True{} B.Distributor{}:
      {==}
    case True{} B.Overflow{}:
      flips_empty(rot, B.Over{}, item, B.four(ws))
    case True{} B.Underflow{}:
      flips_empty(rot, B.Under{}, item, B.four(ws))
    case True{} B.Unloader{}:
      {==}
    case True{} B.Driver{}:
      {==}
    case True{} B.Void{}:
      {==}

def tile_hold(any: Bool, b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +t: B.Tile, +places: +List<B.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +used: +List<Nat>, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +parts: +List<B.Part>) ->
    M.Yes(H.hold(parts, Q.raws(parts), i, trayed(any, B.stack_block(b), B.part_of(b, rot, item, t, M.Nominal{}, places, i, on, ws), dock, front, near), Q.rawm(), B.fresh(b, rot, ws, used))):
  match any b:
    case False{} B.Smelter{}:
      {==}
    case False{} B.Node{}:
      {==}
    case False{} B.Conveyor{}:
      {==}
    case False{} B.Titanium{}:
      {==}
    case False{} B.Armored{}:
      {==}
    case False{} B.Plastanium{}:
      {==}
    case False{} B.Junction{}:
      {==}
    case False{} B.Bridge{}:
      {==}
    case False{} B.Phase{}:
      {==}
    case False{} B.Sorter{}:
      flips_hold(rot, parts, i, B.Gate{B.Sort{}, item, B.four(ws)})
    case False{} B.Inverted{}:
      flips_hold(rot, parts, i, B.Gate{B.Invert{}, item, B.four(ws)})
    case False{} B.Router{}:
      {==}
    case False{} B.Distributor{}:
      {==}
    case False{} B.Overflow{}:
      flips_hold(rot, parts, i, B.Gate{B.Over{}, item, B.four(ws)})
    case False{} B.Underflow{}:
      flips_hold(rot, parts, i, B.Gate{B.Under{}, item, B.four(ws)})
    case False{} B.Unloader{}:
      partners_raw(B.ranks(B.partners(ws, used)), parts, i, item)
    case False{} B.Driver{}:
      {==}
    case False{} B.Void{}:
      {==}
    case True{} B.Smelter{}:
      {==}
    case True{} B.Node{}:
      {==}
    case True{} B.Conveyor{}:
      {==}
    case True{} B.Titanium{}:
      {==}
    case True{} B.Armored{}:
      {==}
    case True{} B.Plastanium{}:
      {==}
    case True{} B.Junction{}:
      {==}
    case True{} B.Bridge{}:
      {==}
    case True{} B.Phase{}:
      {==}
    case True{} B.Sorter{}:
      flips_hold(rot, parts, i, B.Gate{B.Sort{}, item, B.four(ws)})
    case True{} B.Inverted{}:
      flips_hold(rot, parts, i, B.Gate{B.Invert{}, item, B.four(ws)})
    case True{} B.Router{}:
      {==}
    case True{} B.Distributor{}:
      {==}
    case True{} B.Overflow{}:
      flips_hold(rot, parts, i, B.Gate{B.Over{}, item, B.four(ws)})
    case True{} B.Underflow{}:
      flips_hold(rot, parts, i, B.Gate{B.Under{}, item, B.four(ws)})
    case True{} B.Unloader{}:
      partners_raw(B.ranks(B.partners(ws, used)), parts, i, item)
    case True{} B.Driver{}:
      {==}
    case True{} B.Void{}:
      {==}

# ---- All of them ----

def started(ps: +List<B.Tile>, xs: +List<B.Part>, cs: +List<B.Cell>) -> Bool:
  match ps xs cs:
    case Nil{} Nil{} Nil{}:
      True{}
    case Con{t, r} Con{x, s} Con{c, u}:
      empty_in(B.updates(B.block_of(t)), Some{x}, Some{c}) && started(r, s, u)
    case ps xs cs:
      False{}

def Born(+ps: +List<B.Tile>, +xs: +List<B.Part>, +cs: +List<B.Cell>, +k: Nat, +parts: +List<B.Part>) -> Data:
  M.Both(M.Yes(started(ps, xs, cs)), M.Yes(H.holds(xs, Q.raws(xs), cs, k, parts, Q.raws(parts))))

def born_con(+t: B.Tile, +r: +List<B.Tile>, +x: B.Part, +s: +List<B.Part>, +c: B.Cell, +u: +List<B.Cell>, +k: Nat, +parts: +List<B.Part>,
  +a: M.Yes(empty_in(B.updates(B.block_of(t)), Some{x}, Some{c})), +b: M.Yes(H.hold(parts, Q.raws(parts), k, x, Q.rawm(), c)), +g: Born(r, s, u, 1n+k, parts)) -> Born(t <> r, x <> s, c <> u, k, parts):
  (+p, +q) = g
  (M.joined(empty_in(B.updates(B.block_of(t)), Some{x}, Some{c}), started(r, s, u), a, p), M.joined(H.hold(parts, Q.raws(parts), k, x, Q.rawm(), c), H.holds(s, Q.raws(s), u, 1n+k, parts, Q.raws(parts)), b, q))

def born_plain(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +orders: +List<B.Row>, +used: +List<B.Row>, +parts: +List<B.Part>) ->
    Born(ps, B.parts(ps, k, places, M.Nominal{}, on, orders), B.cells(ps, k, places, orders, used), k, parts):
  match ps:
    case Nil{}:
      ({==}, {==})
    case Con{+t, +r}:
      +b = B.block_of(t)
      +ws = B.permute(B.row_at(orders, k), B.near(places, 0n, t))
      +us = B.row_at(used, k)
      born_con(t, r, B.part_of(b, B.rot_of(t), B.set_of(t), t, M.Nominal{}, places, k, B.bool_at(on, k), ws), B.parts(r, 1n+k, places, M.Nominal{}, on, orders), B.fresh(b, B.rot_of(t), ws, us), B.cells(r, 1n+k, places, orders, used), k, parts,
        tile_empty(False{}, b, B.rot_of(t), B.set_of(t), t, places, k, B.bool_at(on, k), ws, us, B.Hauls{}, None{}, Nil{}), tile_hold(False{}, b, B.rot_of(t), B.set_of(t), t, places, k, B.bool_at(on, k), ws, us, B.Hauls{}, None{}, Nil{}, parts),
        born_plain(r, 1n+k, places, on, orders, used, parts))

# The tiles before position k.
def split_get(pre: +List<B.Tile>, +t: B.Tile, +r: +List<B.Tile>) -> {List.get(&2, B.Tile, List.append(&2, B.Tile, pre, t <> r), List.length(&2, B.Tile, pre)) == Some{t} : Maybe<&2, B.Tile>}:
  match pre:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      split_get(b, t, r)

def split_app(pre: +List<B.Tile>, +t: B.Tile, +r: +List<B.Tile>) -> {List.append(&2, B.Tile, List.append(&2, B.Tile, pre, [t]), r) == List.append(&2, B.Tile, pre, t <> r) : +List<B.Tile>}:
  match pre:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => a <> z, List.append(&2, B.Tile, List.append(&2, B.Tile, b, [t]), r), List.append(&2, B.Tile, b, t <> r), split_app(b, t, r))

def split_len(pre: +List<B.Tile>, +t: B.Tile) -> {List.length(&2, B.Tile, List.append(&2, B.Tile, pre, [t])) == 1n+List.length(&2, B.Tile, pre) : Nat}:
  match pre:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      Equal.cong(Nat, Nat, z => 1n+z, List.length(&2, B.Tile, List.append(&2, B.Tile, b, [t])), 1n+List.length(&2, B.Tile, b), split_len(b, t))

def tray_tile(t: B.Tile) -> {B.stack_block(B.block_of(t)) == B.tray_tile(Some{t}) : Bool}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def tray_here(+pre: +List<B.Tile>, +t: B.Tile, +r: +List<B.Tile>, +places: +List<B.Tile>, +k: Nat, +ea: {List.append(&2, B.Tile, pre, t <> r) == places : +List<B.Tile>}, +el: {List.length(&2, B.Tile, pre) == k : Nat}) -> {B.stack_block(B.block_of(t)) == B.is_tray(places, Some{k}) : Bool}:
  %ea : {B.stack_block(B.block_of(t)) == B.tray_tile(List.get(&2, B.Tile, _, k)) : Bool}
  %el : {B.stack_block(B.block_of(t)) == B.tray_tile(List.get(&2, B.Tile, List.append(&2, B.Tile, pre, t <> r), _)) : Bool}
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, List.append(&2, B.Tile, pre, t <> r), List.length(&2, B.Tile, pre)), Some{t}, split_get(pre, t, r)) : {B.stack_block(B.block_of(t)) == B.tray_tile(_) : Bool}
  tray_tile(t)

def born_stacks(ps: +List<B.Tile>, +pre: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +orders: +List<B.Row>, +used: +List<B.Row>, +rings: +List<B.Ring>, +ds: +List<B.Dock>, +parts: +List<B.Part>,
  +ea: {List.append(&2, B.Tile, pre, ps) == places : +List<B.Tile>}, +el: {List.length(&2, B.Tile, pre) == k : Nat}) ->
    Born(ps, B.stacks(B.parts(ps, k, places, M.Nominal{}, on, orders), k, places, rings, ds), B.cells(ps, k, places, orders, used), k, parts):
  match ps:
    case Nil{}:
      ({==}, {==})
    case Con{+t, +r}:
      +b = B.block_of(t)
      +ws = B.permute(B.row_at(orders, k), B.near(places, 0n, t))
      +us = B.row_at(used, k)
      +p = B.part_of(b, B.rot_of(t), B.set_of(t), t, M.Nominal{}, places, k, B.bool_at(on, k), ws)
      +dk = B.dock_at(ds, Some{k})
      +fr = B.pick4(B.four(B.ring_at(rings, k)), B.rot_at(places, Some{k}))
      +rg = B.ring_at(rings, k)
      %tray_here(pre, t, r, places, k, ea, el) : Born(t <> r, B.stacked(_, p, dk, fr, rg) <> B.stacks(B.parts(r, 1n+k, places, M.Nominal{}, on, orders), 1n+k, places, rings, ds), B.cells(t <> r, k, places, orders, used), k, parts)
      born_con(t, r, B.stacked(B.stack_block(b), p, dk, fr, rg), B.stacks(B.parts(r, 1n+k, places, M.Nominal{}, on, orders), 1n+k, places, rings, ds), B.fresh(b, B.rot_of(t), ws, us), B.cells(r, 1n+k, places, orders, used), k, parts,
        tile_empty(True{}, b, B.rot_of(t), B.set_of(t), t, places, k, B.bool_at(on, k), ws, us, dk, fr, rg), tile_hold(True{}, b, B.rot_of(t), B.set_of(t), t, places, k, B.bool_at(on, k), ws, us, dk, fr, rg, parts),
        born_stacks(r, List.append(&2, B.Tile, pre, [t]), 1n+k, places, on, orders, used, rings, ds, parts,
          Equal.trans(+List<B.Tile>, List.append(&2, B.Tile, List.append(&2, B.Tile, pre, [t]), r), List.append(&2, B.Tile, pre, t <> r), places, split_app(pre, t, r), ea),
          Equal.trans(Nat, List.length(&2, B.Tile, List.append(&2, B.Tile, pre, [t])), 1n+List.length(&2, B.Tile, pre), 1n+k, split_len(pre, t), Equal.cong(Nat, Nat, z => 1n+z, List.length(&2, B.Tile, pre), k, el))))

def born(any: Bool, +places: +List<B.Tile>, +on: +List<Bool>, +orders: +List<B.Row>, +used: +List<B.Row>, +parts: +List<B.Part>) ->
    Born(places, B.trays(any, B.parts(places, 0n, places, M.Nominal{}, on, orders), places, orders), B.cells(places, 0n, places, orders, used), 0n, parts):
  match any:
    case False{}:
      born_plain(places, 0n, places, on, orders, used, parts)
    case True{}:
      born_stacks(places, Nil{}, 0n, places, on, orders, used, B.rings(places, 0n, places, orders), B.docks_of(B.docks(places, orders)), parts, {==}, {==})

# ---- The update order ----

def in_order(t: Maybe<&2, B.Tile>) -> Bool:
  match t:
    case None{}:
      False{}
    case Some{t}:
      B.updates(B.block_of(t))

def above(k: Nat, j: Nat, +h: M.Yes(Nat.is_lt(j, k))) -> {Nat.is_eq(k, j) == False{} : Bool}:
  match k j:
    case 0n 0n:
      H.no_yes({Nat.is_eq(0n, 0n) == False{} : Bool}, h)
    case 0n 1n+j:
      {==}
    case 1n+k 0n:
      {==}
    case 1n+k 1n+j:
      above(k, j, h)

def order_low_go(u: Bool, +k: Nat, +j: Nat, +xs: +List<Nat>, +h: M.Yes(Nat.is_lt(j, k)), +e: {V.tally(xs, j) == 0n : Nat}) -> {V.tally(B.cons_nat(u, k, xs), j) == 0n : Nat}:
  match u:
    case False{}:
      e
    case True{}:
      Equal.trans(Nat, V.tally(k <> xs, j), V.tally(xs, j), 0n, V.tally_other(k, xs, j, above(k, j, h)), e)

def order_low(ps: +List<B.Tile>, +k: Nat, +j: Nat, +h: M.Yes(Nat.is_lt(j, k))) -> {V.tally(B.order(ps, k), j) == 0n : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      order_low_go(B.updates(B.block_of(t)), k, j, B.order(r, 1n+k), h, order_low(r, 1n+k, j, A.lt_trans(j, k, 1n+k, h, A.lt_succ(k))))

def order_head(u: Bool, +k: Nat, +xs: +List<Nat>, +e: {V.tally(xs, k) == 0n : Nat}) -> {V.tally(B.cons_nat(u, k, xs), k) == M.ones(u) : Nat}:
  match u:
    case False{}:
      e
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(k, k), True{}, A.is_eq_refl(k)) : {Nat.add(M.ones(_), V.tally(xs, k)) == 1n : Nat}
      Equal.cong(Nat, Nat, z => 1n+z, V.tally(xs, k), 0n, e)

def order_past(u: Bool, +k: Nat, +j: Nat, +xs: +List<Nat>, +h: M.Yes(Nat.is_lt(k, j))) -> {V.tally(B.cons_nat(u, k, xs), j) == V.tally(xs, j) : Nat}:
  match u:
    case False{}:
      {==}
    case True{}:
      V.tally_other(k, xs, j, Equal.trans(Bool, Nat.is_eq(k, j), Nat.is_eq(j, k), False{}, Y.eq_flip(k, j), above(j, k, h)))

def lt_plus(+k: Nat, +i: Nat) -> M.Yes(Nat.is_lt(k, 1n+Nat.add(i, k))):
  A.lt_of_succ_le(k, 1n+Nat.add(i, k), A.le_add_l(i, k))

def order_get(ps: +List<B.Tile>, +k: Nat, i: Nat) -> {V.tally(B.order(ps, k), Nat.add(i, k)) == M.ones(in_order(List.get(&2, B.Tile, ps, i))) : Nat}:
  match ps i:
    case Nil{} i:
      {==}
    case Con{+t, +r} 0n:
      order_head(B.updates(B.block_of(t)), k, B.order(r, 1n+k), order_low(r, 1n+k, k, A.lt_succ(k)))
    case Con{+t, +r} 1n++i:
      Equal.trans(Nat, V.tally(B.order(t <> r, k), 1n+Nat.add(i, k)), V.tally(B.order(r, 1n+k), 1n+Nat.add(i, k)), M.ones(in_order(List.get(&2, B.Tile, r, i))),
        order_past(B.updates(B.block_of(t)), k, 1n+Nat.add(i, k), B.order(r, 1n+k), lt_plus(k, i)),
        (%A.add_succ(i, k) : {V.tally(B.order(r, 1n+k), _) == M.ones(in_order(List.get(&2, B.Tile, r, i))) : Nat}
          order_get(r, 1n+k, i)))

# ---- What is seen of one block at the start ----

def empty_get(ps: +List<B.Tile>, xs: +List<B.Part>, cs: +List<B.Cell>, i: Nat, +h: M.Yes(started(ps, xs, cs))) -> M.Yes(empty_in(in_order(List.get(&2, B.Tile, ps, i)), List.get(&2, B.Part, xs, i), List.get(&2, B.Cell, cs, i))):
  match ps xs cs i:
    case Nil{} Nil{} Nil{} i:
      {==}
    case Con{+t, +r} Con{+x, +s} Con{+c, +u} 0n:
      M.left(empty_in(B.updates(B.block_of(t)), Some{x}, Some{c}), started(r, s, u), h)
    case Con{+t, +r} Con{+x, +s} Con{+c, +u} 1n+j:
      empty_get(r, s, u, j, M.right(empty_in(B.updates(B.block_of(t)), Some{x}, Some{c}), started(r, s, u), h))
    case Nil{} Nil{} Con{+c, +u} +i:
      H.no_yes(M.Yes(empty_in(False{}, None{}, List.get(&2, B.Cell, c <> u, i))), h)
    case Nil{} Con{+x, +s} +cs +i:
      H.no_yes(M.Yes(empty_in(False{}, List.get(&2, B.Part, x <> s, i), List.get(&2, B.Cell, cs, i))), h)
    case Con{+t, +r} Nil{} +cs +i:
      H.no_yes(M.Yes(empty_in(in_order(List.get(&2, B.Tile, t <> r, i)), None{}, List.get(&2, B.Cell, cs, i))), h)
    case Con{+t, +r} Con{+x, +s} Nil{} +i:
      H.no_yes(M.Yes(empty_in(in_order(List.get(&2, B.Tile, t <> r, i)), List.get(&2, B.Part, x <> s, i), None{})), h)

# The place in the order of a block that is in it (u), or not.
def sits(l: V.Line, +y: V.Eye, +c: Maybe<&2, B.Cell>, +u: Bool) -> Bool:
  V.eye(y, c) && V.lined(l, B.asleep(c), 0n, M.ones(u))

def once(u: Bool, +h: M.Yes(u)) -> {True{} == u : Bool}:
  match u:
    case True{}:
      {==}
    case False{}:
      H.no_yes({True{} == False{} : Bool}, h)

def never(u: Bool, +h: M.Yes(Bool.not(u))) -> {False{} == u : Bool}:
  match u:
    case False{}:
      {==}
    case True{}:
      H.no_yes({False{} == True{} : Bool}, h)

def young_start(x: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>, +u: Bool, +h: M.Yes(empty_in(u, x, c))) -> M.Yes(Q.no_young(x, sits(V.Awaits{}, V.Young{0n}, c, u))):
  match x c:
    case None{} +c:
      {==}
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Smelt{+coal, +sand, +made, +progress, +turn}}:
      +z = {(U32.is_eq(gain, 1) && U32.is_eq(full, 40)) && H.seated(1n, progress) : Bool}
      %once(u, M.left(u, z, h)) : M.Yes(sits(V.Awaits{}, V.Young{0n}, Some{B.Smelt{coal, sand, made, progress, turn}}, _))
      M.joined(H.seated(1n, progress), True{}, M.right(U32.is_eq(gain, 1) && U32.is_eq(full, 40), H.seated(1n, progress), M.right(u, z, h)), {==})
    case Some{B.Oven{+a0, +a1, +a2, +a3}} None{}:
      H.no_yes(M.Yes(Q.no_young(Some{B.Oven{a0, a1, a2, a3}}, sits(V.Awaits{}, V.Young{0n}, None{}, u))), h)
    case Some{B.Oven{+a0, +a1, +a2, +a3}} Some{B.Belt{+b0, +b1, +b2}}:
      H.no_yes(M.Yes(Q.no_young(Some{B.Oven{a0, a1, a2, a3}}, sits(V.Awaits{}, V.Young{0n}, Some{B.Belt{b0, b1, b2}}, u))), h)
    case Some{B.Oven{+a0, +a1, +a2, +a3}} Some{B.Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}}:
      H.no_yes(M.Yes(Q.no_young(Some{B.Oven{a0, a1, a2, a3}}, sits(V.Awaits{}, V.Young{0n}, Some{B.Held{b0, b1, b2, b3, b4, b5, b6}}, u))), h)
    case Some{B.Oven{+a0, +a1, +a2, +a3}} Some{B.Lanes{+b0, +b1, +b2, +b3, +b4}}:
      H.no_yes(M.Yes(Q.no_young(Some{B.Oven{a0, a1, a2, a3}}, sits(V.Awaits{}, V.Young{0n}, Some{B.Lanes{b0, b1, b2, b3, b4}}, u))), h)
    case Some{B.Oven{+a0, +a1, +a2, +a3}} Some{B.Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}}:
      H.no_yes(M.Yes(Q.no_young(Some{B.Oven{a0, a1, a2, a3}}, sits(V.Awaits{}, V.Young{0n}, Some{B.Stock{b0, b1, b2, b3, b4, b5, b6, b7}}, u))), h)
    case Some{B.Oven{+a0, +a1, +a2, +a3}} Some{B.Flips{+b0, +b1, +b2, +b3}}:
      H.no_yes(M.Yes(Q.no_young(Some{B.Oven{a0, a1, a2, a3}}, sits(V.Awaits{}, V.Young{0n}, Some{B.Flips{b0, b1, b2, b3}}, u))), h)
    case Some{B.Oven{+a0, +a1, +a2, +a3}} Some{B.Lift{+b0, +b1, +b2}}:
      H.no_yes(M.Yes(Q.no_young(Some{B.Oven{a0, a1, a2, a3}}, sits(V.Awaits{}, V.Young{0n}, Some{B.Lift{b0, b1, b2}}, u))), h)
    case Some{B.Oven{+a0, +a1, +a2, +a3}} Some{B.Tray{+b0, +b1, +b2, +b3, +b4, +b5}}:
      H.no_yes(M.Yes(Q.no_young(Some{B.Oven{a0, a1, a2, a3}}, sits(V.Awaits{}, V.Young{0n}, Some{B.Tray{b0, b1, b2, b3, b4, b5}}, u))), h)
    case Some{B.Oven{+a0, +a1, +a2, +a3}} Some{B.Still{}}:
      H.no_yes(M.Yes(Q.no_young(Some{B.Oven{a0, a1, a2, a3}}, sits(V.Awaits{}, V.Young{0n}, Some{B.Still{}}, u))), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}} +c:
      {==}
    case Some{B.Hub{+a0}} +c:
      {==}
    case Some{B.Cross{+a0}} +c:
      {==}
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}} +c:
      {==}
    case Some{B.Gate{+a0, +a1, +a2}} +c:
      {==}
    case Some{B.Lifter{+a0, +a1, +a2}} +c:
      {==}
    case Some{B.Stack{+a0, +a1, +a2}} +c:
      {==}
    case Some{B.Sink{}} +c:
      {==}
    case Some{B.Fixed{}} +c:
      {==}

def turns_start(x: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>, +u: Bool, +h: M.Yes(empty_in(u, x, c))) -> M.Yes(Bool.not(X.is_gate(x)) || sits(V.Midway{}, V.Turns{}, c, u)):
  match x c:
    case None{} +c:
      {==}
    case Some{B.Gate{+kind, +item, +near}} Some{B.Flips{+e, +n, +w, +s}}:
      %never(u, h) : M.Yes(sits(V.Midway{}, V.Turns{}, Some{B.Flips{e, n, w, s}}, _))
      {==}
    case Some{B.Gate{+a0, +a1, +a2}} None{}:
      H.no_yes(M.Yes(Bool.not(X.is_gate(Some{B.Gate{a0, a1, a2}})) || sits(V.Midway{}, V.Turns{}, None{}, u)), h)
    case Some{B.Gate{+a0, +a1, +a2}} Some{B.Belt{+b0, +b1, +b2}}:
      H.no_yes(M.Yes(Bool.not(X.is_gate(Some{B.Gate{a0, a1, a2}})) || sits(V.Midway{}, V.Turns{}, Some{B.Belt{b0, b1, b2}}, u)), h)
    case Some{B.Gate{+a0, +a1, +a2}} Some{B.Smelt{+b0, +b1, +b2, +b3, +b4}}:
      H.no_yes(M.Yes(Bool.not(X.is_gate(Some{B.Gate{a0, a1, a2}})) || sits(V.Midway{}, V.Turns{}, Some{B.Smelt{b0, b1, b2, b3, b4}}, u)), h)
    case Some{B.Gate{+a0, +a1, +a2}} Some{B.Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}}:
      H.no_yes(M.Yes(Bool.not(X.is_gate(Some{B.Gate{a0, a1, a2}})) || sits(V.Midway{}, V.Turns{}, Some{B.Held{b0, b1, b2, b3, b4, b5, b6}}, u)), h)
    case Some{B.Gate{+a0, +a1, +a2}} Some{B.Lanes{+b0, +b1, +b2, +b3, +b4}}:
      H.no_yes(M.Yes(Bool.not(X.is_gate(Some{B.Gate{a0, a1, a2}})) || sits(V.Midway{}, V.Turns{}, Some{B.Lanes{b0, b1, b2, b3, b4}}, u)), h)
    case Some{B.Gate{+a0, +a1, +a2}} Some{B.Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}}:
      H.no_yes(M.Yes(Bool.not(X.is_gate(Some{B.Gate{a0, a1, a2}})) || sits(V.Midway{}, V.Turns{}, Some{B.Stock{b0, b1, b2, b3, b4, b5, b6, b7}}, u)), h)
    case Some{B.Gate{+a0, +a1, +a2}} Some{B.Lift{+b0, +b1, +b2}}:
      H.no_yes(M.Yes(Bool.not(X.is_gate(Some{B.Gate{a0, a1, a2}})) || sits(V.Midway{}, V.Turns{}, Some{B.Lift{b0, b1, b2}}, u)), h)
    case Some{B.Gate{+a0, +a1, +a2}} Some{B.Tray{+b0, +b1, +b2, +b3, +b4, +b5}}:
      H.no_yes(M.Yes(Bool.not(X.is_gate(Some{B.Gate{a0, a1, a2}})) || sits(V.Midway{}, V.Turns{}, Some{B.Tray{b0, b1, b2, b3, b4, b5}}, u)), h)
    case Some{B.Gate{+a0, +a1, +a2}} Some{B.Still{}}:
      H.no_yes(M.Yes(Bool.not(X.is_gate(Some{B.Gate{a0, a1, a2}})) || sits(V.Midway{}, V.Turns{}, Some{B.Still{}}, u)), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}} +c:
      {==}
    case Some{B.Oven{+a0, +a1, +a2, +a3}} +c:
      {==}
    case Some{B.Hub{+a0}} +c:
      {==}
    case Some{B.Cross{+a0}} +c:
      {==}
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}} +c:
      {==}
    case Some{B.Lifter{+a0, +a1, +a2}} +c:
      {==}
    case Some{B.Stack{+a0, +a1, +a2}} +c:
      {==}
    case Some{B.Sink{}} +c:
      {==}
    case Some{B.Fixed{}} +c:
      {==}

# The blocks a trail can have.
def carries(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      True{}
    case Some{B.Hub{near}}:
      True{}
    case Some{B.Span{phase, powered, to, open, near}}:
      True{}
    case Some{B.Sink{}}:
      True{}
    case o:
      False{}

def hands_carries(p: Maybe<&2, B.Part>, +far: Nat, +parts: +List<B.Part>, +i: Nat, +j: Nat, +h: M.Yes(S.hands(far, parts, p, i, j))) -> M.Yes(carries(p)):
  match p:
    case None{}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Oven{+a0, +a1, +a2, +a3}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Hub{+a0}}:
      {==}
    case Some{B.Cross{+a0}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Gate{+a0, +a1, +a2}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Lifter{+a0, +a1, +a2}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Stack{+a0, +a1, +a2}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      H.no_yes(M.Yes(False{}), h)

def out_carries(p: Maybe<&2, B.Part>, +far: Nat, +parts: +List<B.Part>, +h: M.Yes(S.way_out(far, parts, p))) -> M.Yes(carries(p)):
  match p:
    case None{}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Oven{+a0, +a1, +a2, +a3}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Hub{+a0}}:
      {==}
    case Some{B.Cross{+a0}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Gate{+a0, +a1, +a2}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Lifter{+a0, +a1, +a2}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Stack{+a0, +a1, +a2}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      H.no_yes(M.Yes(False{}), h)

def shut(g: Bool, +at: Bool, +h: M.Yes(Bool.not(g))) -> M.Yes(Bool.not(g && at)):
  match g:
    case False{}:
      {==}
    case True{}:
      H.no_yes(M.Yes(Bool.not(True{} && at)), h)

def open_start(x: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +last: S.Pace, +i: Nat, +u: Bool, +h: M.Yes(empty_in(u, x, c)), +ca: M.Yes(carries(x))) ->
    M.Yes(S.is_sink(x) || sits(V.Somewhere{}, X.ready(parts, last, x, i), c, u)):
  match x c:
    case None{} +c:
      H.no_yes(M.Yes(False{} || sits(V.Somewhere{}, X.ready(parts, last, None{}, i), c, u)), ca)
    case Some{B.Sink{}} +c:
      {==}
    case Some{B.Track{+speed, +arm, +rot, +front, +al}} Some{B.Belt{+load, +low, +nap}}:
      +z = {V.bare(load, low) && Nat.is_eq(nap, 0n) : Bool}
      +p = {Some{B.Track{speed, arm, rot, front, al}} : Maybe<&2, B.Part>}
      +k = X.count(parts, last, p)
      %once(u, M.left(u, z, h)) : M.Yes(sits(V.Somewhere{}, X.ready(parts, last, p, i), Some{B.Belt{load, low, nap}}, _))
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, Y.zero_eq(nap, M.right(V.bare(load, low), Nat.is_eq(nap, 0n), M.right(u, z, h)))) : M.Yes((V.bare(load, low) || (Nat.is_eq(nap, 0n) && V.nears(load, k, speed))) && V.lined(V.Somewhere{}, _, 0n, 1n))
      M.joined(V.bare(load, low) || (Nat.is_eq(nap, 0n) && V.nears(load, k, speed)), True{}, W.or_left(V.bare(load, low), Nat.is_eq(nap, 0n) && V.nears(load, k, speed), M.left(V.bare(load, low), Nat.is_eq(nap, 0n), M.right(u, z, h))), {==})
    case Some{B.Hub{+near}} Some{B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}}:
      +b = {Nat.is_eq(sand, 0n) && Nat.is_eq(coal, 0n) : Bool}
      +p = {Some{B.Hub{near}} : Maybe<&2, B.Part>}
      +at = Nat.is_eq(from, X.skip_part(p, i))
      %once(u, M.left(u, b && Bool.not(gate), h)) : M.Yes(sits(V.Somewhere{}, X.ready(parts, last, p, i), Some{B.Held{held, from, gate, age, sand, coal, silicon}}, _))
      M.joined(b && Bool.not(gate && at), True{}, M.joined(b, Bool.not(gate && at), M.left(b, Bool.not(gate), M.right(u, b && Bool.not(gate), h)), shut(gate, at, M.right(b, Bool.not(gate), M.right(u, b && Bool.not(gate), h)))), {==})
    case Some{B.Span{+phase, +on, +to, +open, +near}} Some{B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}}:
      +p = {Some{B.Span{phase, on, to, open, near}} : Maybe<&2, B.Part>}
      %once(u, M.left(u, Nat.is_eq(turn, 0n), h)) : M.Yes(sits(V.Somewhere{}, X.ready(parts, last, p, i), Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}}, _))
      M.joined(Nat.is_eq(turn, 0n), True{}, M.right(u, Nat.is_eq(turn, 0n), h), {==})
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}} None{}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Track{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Track{a0, a1, a2, a3, a4}}, i), None{}, u)), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}} Some{B.Smelt{+b0, +b1, +b2, +b3, +b4}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Track{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Track{a0, a1, a2, a3, a4}}, i), Some{B.Smelt{b0, b1, b2, b3, b4}}, u)), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}} Some{B.Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Track{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Track{a0, a1, a2, a3, a4}}, i), Some{B.Held{b0, b1, b2, b3, b4, b5, b6}}, u)), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}} Some{B.Lanes{+b0, +b1, +b2, +b3, +b4}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Track{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Track{a0, a1, a2, a3, a4}}, i), Some{B.Lanes{b0, b1, b2, b3, b4}}, u)), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}} Some{B.Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Track{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Track{a0, a1, a2, a3, a4}}, i), Some{B.Stock{b0, b1, b2, b3, b4, b5, b6, b7}}, u)), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}} Some{B.Flips{+b0, +b1, +b2, +b3}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Track{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Track{a0, a1, a2, a3, a4}}, i), Some{B.Flips{b0, b1, b2, b3}}, u)), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}} Some{B.Lift{+b0, +b1, +b2}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Track{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Track{a0, a1, a2, a3, a4}}, i), Some{B.Lift{b0, b1, b2}}, u)), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}} Some{B.Tray{+b0, +b1, +b2, +b3, +b4, +b5}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Track{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Track{a0, a1, a2, a3, a4}}, i), Some{B.Tray{b0, b1, b2, b3, b4, b5}}, u)), h)
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}} Some{B.Still{}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Track{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Track{a0, a1, a2, a3, a4}}, i), Some{B.Still{}}, u)), h)
    case Some{B.Hub{+a0}} None{}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Hub{a0}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Hub{a0}}, i), None{}, u)), h)
    case Some{B.Hub{+a0}} Some{B.Belt{+b0, +b1, +b2}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Hub{a0}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Hub{a0}}, i), Some{B.Belt{b0, b1, b2}}, u)), h)
    case Some{B.Hub{+a0}} Some{B.Smelt{+b0, +b1, +b2, +b3, +b4}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Hub{a0}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Hub{a0}}, i), Some{B.Smelt{b0, b1, b2, b3, b4}}, u)), h)
    case Some{B.Hub{+a0}} Some{B.Lanes{+b0, +b1, +b2, +b3, +b4}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Hub{a0}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Hub{a0}}, i), Some{B.Lanes{b0, b1, b2, b3, b4}}, u)), h)
    case Some{B.Hub{+a0}} Some{B.Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Hub{a0}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Hub{a0}}, i), Some{B.Stock{b0, b1, b2, b3, b4, b5, b6, b7}}, u)), h)
    case Some{B.Hub{+a0}} Some{B.Flips{+b0, +b1, +b2, +b3}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Hub{a0}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Hub{a0}}, i), Some{B.Flips{b0, b1, b2, b3}}, u)), h)
    case Some{B.Hub{+a0}} Some{B.Lift{+b0, +b1, +b2}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Hub{a0}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Hub{a0}}, i), Some{B.Lift{b0, b1, b2}}, u)), h)
    case Some{B.Hub{+a0}} Some{B.Tray{+b0, +b1, +b2, +b3, +b4, +b5}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Hub{a0}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Hub{a0}}, i), Some{B.Tray{b0, b1, b2, b3, b4, b5}}, u)), h)
    case Some{B.Hub{+a0}} Some{B.Still{}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Hub{a0}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Hub{a0}}, i), Some{B.Still{}}, u)), h)
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}} None{}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Span{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Span{a0, a1, a2, a3, a4}}, i), None{}, u)), h)
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}} Some{B.Belt{+b0, +b1, +b2}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Span{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Span{a0, a1, a2, a3, a4}}, i), Some{B.Belt{b0, b1, b2}}, u)), h)
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}} Some{B.Smelt{+b0, +b1, +b2, +b3, +b4}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Span{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Span{a0, a1, a2, a3, a4}}, i), Some{B.Smelt{b0, b1, b2, b3, b4}}, u)), h)
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}} Some{B.Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Span{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Span{a0, a1, a2, a3, a4}}, i), Some{B.Held{b0, b1, b2, b3, b4, b5, b6}}, u)), h)
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}} Some{B.Lanes{+b0, +b1, +b2, +b3, +b4}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Span{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Span{a0, a1, a2, a3, a4}}, i), Some{B.Lanes{b0, b1, b2, b3, b4}}, u)), h)
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}} Some{B.Flips{+b0, +b1, +b2, +b3}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Span{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Span{a0, a1, a2, a3, a4}}, i), Some{B.Flips{b0, b1, b2, b3}}, u)), h)
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}} Some{B.Lift{+b0, +b1, +b2}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Span{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Span{a0, a1, a2, a3, a4}}, i), Some{B.Lift{b0, b1, b2}}, u)), h)
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}} Some{B.Tray{+b0, +b1, +b2, +b3, +b4, +b5}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Span{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Span{a0, a1, a2, a3, a4}}, i), Some{B.Tray{b0, b1, b2, b3, b4, b5}}, u)), h)
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}} Some{B.Still{}}:
      H.no_yes(M.Yes(S.is_sink(Some{B.Span{a0, a1, a2, a3, a4}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Span{a0, a1, a2, a3, a4}}, i), Some{B.Still{}}, u)), h)
    case Some{B.Oven{+a0, +a1, +a2, +a3}} +c:
      H.no_yes(M.Yes(S.is_sink(Some{B.Oven{a0, a1, a2, a3}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Oven{a0, a1, a2, a3}}, i), c, u)), ca)
    case Some{B.Cross{+a0}} +c:
      H.no_yes(M.Yes(S.is_sink(Some{B.Cross{a0}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Cross{a0}}, i), c, u)), ca)
    case Some{B.Gate{+a0, +a1, +a2}} +c:
      H.no_yes(M.Yes(S.is_sink(Some{B.Gate{a0, a1, a2}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Gate{a0, a1, a2}}, i), c, u)), ca)
    case Some{B.Lifter{+a0, +a1, +a2}} +c:
      H.no_yes(M.Yes(S.is_sink(Some{B.Lifter{a0, a1, a2}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Lifter{a0, a1, a2}}, i), c, u)), ca)
    case Some{B.Stack{+a0, +a1, +a2}} +c:
      H.no_yes(M.Yes(S.is_sink(Some{B.Stack{a0, a1, a2}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Stack{a0, a1, a2}}, i), c, u)), ca)
    case Some{B.Fixed{}} +c:
      H.no_yes(M.Yes(S.is_sink(Some{B.Fixed{}}) || sits(V.Somewhere{}, X.ready(parts, last, Some{B.Fixed{}}, i), c, u)), ca)

# ---- The whole print at the start ----

def work0(+places: +List<B.Tile>, +cells: +List<B.Cell>) -> B.Work:
  B.Work{cells, Nil{}, B.order(places, 0n), 0n, False{}, False{}}

def tally_start(+places: +List<B.Tile>, +i: Nat) -> {M.ones(in_order(List.get(&2, B.Tile, places, i))) == V.tally(B.order(places, 0n), i) : Nat}:
  Equal.sym(Nat, V.tally(B.order(places, 0n), i), M.ones(in_order(List.get(&2, B.Tile, places, i))), (%A.add_zero(i) : {V.tally(B.order(places, 0n), _) == M.ones(in_order(List.get(&2, B.Tile, places, i))) : Nat}
    order_get(places, 0n, i)))

def sits_placed(+l: V.Line, +y: V.Eye, +i: Nat, +places: +List<B.Tile>, +cells: +List<B.Cell>) -> {sits(l, y, List.get(&2, B.Cell, cells, i), in_order(List.get(&2, B.Tile, places, i))) == V.placed(l, y, i, work0(places, cells)) : Bool}:
  +c = List.get(&2, B.Cell, cells, i)
  %tally_start(places, i) : {(V.eye(y, c) && V.lined(l, B.asleep(c), 0n, M.ones(in_order(List.get(&2, B.Tile, places, i))))) == (V.eye(y, c) && V.lined(l, B.asleep(c), 0n, _)) : Bool}
  {==}

def calms_start(n: Nat, +places: +List<B.Tile>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +h: M.Yes(started(places, parts, cells))) -> M.Yes(Q.calms(n, 0n, parts, work0(places, cells))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = work0(places, cells)
      +u = in_order(List.get(&2, B.Tile, places, j))
      +c = List.get(&2, B.Cell, cells, j)
      M.joined(Q.no_young(List.get(&2, B.Part, parts, j), Q.phased(0n, j, w)), Q.calms(j, 0n, parts, w), Q.young_map(List.get(&2, B.Part, parts, j), sits(V.Awaits{}, V.Young{0n}, c, u), Q.phased(0n, j, w), young_start(List.get(&2, B.Part, parts, j), c, u, empty_get(places, parts, cells, j, h)),
        +x => W.or_left(V.placed(V.Awaits{}, V.Young{0n}, j, w), V.placed(V.Updated{}, V.Young{1n}, j, w), (%sits_placed(V.Awaits{}, V.Young{0n}, j, places, cells) : M.Yes(_)
          x))), calms_start(j, places, parts, cells, h))

def gated_start(n: Nat, +places: +List<B.Tile>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +h: M.Yes(started(places, parts, cells))) -> M.Yes(X.gated(n, parts, work0(places, cells))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +g = Bool.not(X.is_gate(Y.part_of(parts, j)))
      M.joined(Y.gate_one(parts, j, work0(places, cells)), X.gated(j, parts, work0(places, cells)), (%sits_placed(V.Midway{}, V.Turns{}, j, places, cells) : M.Yes(g || _)
        turns_start(Y.part_of(parts, j), List.get(&2, B.Cell, cells, j), in_order(List.get(&2, B.Tile, places, j)), empty_get(places, parts, cells, j, h))), gated_start(j, places, parts, cells, h))

def one_open(+j: Nat, +last: S.Pace, +places: +List<B.Tile>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +h: M.Yes(started(places, parts, cells)), +ca: M.Yes(carries(Y.part_of(parts, j)))) ->
    M.Yes(Y.open_one(parts, last, Y.part_of(parts, j), j, work0(places, cells))):
  %sits_placed(V.Somewhere{}, X.ready(parts, last, Y.part_of(parts, j), j), j, places, cells) : M.Yes(S.is_sink(Y.part_of(parts, j)) || _)
  open_start(Y.part_of(parts, j), List.get(&2, B.Cell, cells, j), parts, last, j, in_order(List.get(&2, B.Tile, places, j)), empty_get(places, parts, cells, j, h), ca)

def later_start(path: +List<Nat>, +far: Nat, +places: +List<B.Tile>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +h: M.Yes(started(places, parts, cells)), +le: M.Yes(S.leads(path, far, parts))) -> M.Yes(Y.later(path, far, parts, work0(places, cells))):
  match path:
    case Nil{}:
      {==}
    case Con{+i, Nil{}}:
      M.joined(Y.open_one(parts, Y.pace(Nil{}, far), Y.part_of(parts, i), i, work0(places, cells)), True{}, one_open(i, Y.pace(Nil{}, far), places, parts, cells, h, out_carries(Y.part_of(parts, i), far, parts, le)), {==})
    case Con{+i, Con{+j, +r}}:
      +a = S.hands(far, parts, Y.part_of(parts, i), i, j)
      +b = S.leads(j <> r, far, parts)
      M.joined(Y.open_one(parts, Y.pace(j <> r, far), Y.part_of(parts, i), i, work0(places, cells)), Y.later(j <> r, far, parts, work0(places, cells)),
        one_open(i, Y.pace(j <> r, far), places, parts, cells, h, hands_carries(Y.part_of(parts, i), far, parts, i, j, M.left(a, b, le))), later_start(j <> r, far, places, parts, cells, h, M.right(a, b, le)))

def even_start(x: B.Part, c: B.Cell, +u: Bool, +h: M.Yes(empty_in(u, Some{x}, Some{c}))) -> M.Yes(Q.even(x)):
  match x c:
    case B.Oven{+on, +gain, +full, +near} B.Smelt{+coal, +sand, +made, +progress, +turn}:
      +a = {U32.is_eq(gain, 1) && U32.is_eq(full, 40) : Bool}
      M.left(a, H.seated(1n, progress), M.right(u, a && H.seated(1n, progress), h))
    case B.Oven{+a0, +a1, +a2, +a3} B.Belt{+b0, +b1, +b2}:
      H.no_yes(M.Yes(Q.even(B.Oven{a0, a1, a2, a3})), h)
    case B.Oven{+a0, +a1, +a2, +a3} B.Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}:
      H.no_yes(M.Yes(Q.even(B.Oven{a0, a1, a2, a3})), h)
    case B.Oven{+a0, +a1, +a2, +a3} B.Lanes{+b0, +b1, +b2, +b3, +b4}:
      H.no_yes(M.Yes(Q.even(B.Oven{a0, a1, a2, a3})), h)
    case B.Oven{+a0, +a1, +a2, +a3} B.Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}:
      H.no_yes(M.Yes(Q.even(B.Oven{a0, a1, a2, a3})), h)
    case B.Oven{+a0, +a1, +a2, +a3} B.Flips{+b0, +b1, +b2, +b3}:
      H.no_yes(M.Yes(Q.even(B.Oven{a0, a1, a2, a3})), h)
    case B.Oven{+a0, +a1, +a2, +a3} B.Lift{+b0, +b1, +b2}:
      H.no_yes(M.Yes(Q.even(B.Oven{a0, a1, a2, a3})), h)
    case B.Oven{+a0, +a1, +a2, +a3} B.Tray{+b0, +b1, +b2, +b3, +b4, +b5}:
      H.no_yes(M.Yes(Q.even(B.Oven{a0, a1, a2, a3})), h)
    case B.Oven{+a0, +a1, +a2, +a3} B.Still{}:
      H.no_yes(M.Yes(Q.even(B.Oven{a0, a1, a2, a3})), h)
    case B.Track{+a0, +a1, +a2, +a3, +a4} +c:
      {==}
    case B.Hub{+a0} +c:
      {==}
    case B.Cross{+a0} +c:
      {==}
    case B.Span{+a0, +a1, +a2, +a3, +a4} +c:
      {==}
    case B.Gate{+a0, +a1, +a2} +c:
      {==}
    case B.Lifter{+a0, +a1, +a2} +c:
      {==}
    case B.Stack{+a0, +a1, +a2} +c:
      {==}
    case B.Sink{} +c:
      {==}
    case B.Fixed{} +c:
      {==}


def evens_start(ps: +List<B.Tile>, xs: +List<B.Part>, cs: +List<B.Cell>, +h: M.Yes(started(ps, xs, cs))) -> M.Yes(Q.evens(xs)):
  match ps xs cs:
    case Nil{} Nil{} Nil{}:
      {==}
    case Con{+t, +r} Con{+x, +s} Con{+c, +u}:
      +a = empty_in(B.updates(B.block_of(t)), Some{x}, Some{c})
      M.joined(Q.even(x), Q.evens(s), even_start(x, c, B.updates(B.block_of(t)), M.left(a, started(r, s, u), h)), evens_start(r, s, u, M.right(a, started(r, s, u), h)))
    case Nil{} Nil{} Con{+c, +u}:
      H.no_yes(M.Yes(True{}), h)
    case Nil{} Con{+x, +s} +cs:
      H.no_yes(M.Yes(Q.evens(x <> s)), h)
    case Con{+t, +r} Nil{} +cs:
      H.no_yes(M.Yes(True{}), h)
    case Con{+t, +r} Con{+x, +s} Nil{}:
      H.no_yes(M.Yes(Q.evens(x <> s)), h)
