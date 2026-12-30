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
EMPTIES
def tile_hold(any: Bool, b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +t: B.Tile, +places: +List<B.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +used: +List<Nat>, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +parts: +List<B.Part>) ->
    M.Yes(H.hold(parts, Q.raws(parts), i, trayed(any, B.stack_block(b), B.part_of(b, rot, item, t, M.Nominal{}, places, i, on, ws), dock, front, near), Q.rawm(), B.fresh(b, rot, ws, used))):
  match any b:
HOLDS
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

def order_low(ps: +List<B.Tile>, +k: Nat, +j: Nat, +h: M.Yes(Nat.is_lt(j, k))) -> {V.tally(B.order(ps, k), j) == 0n : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      order_low_go(B.updates(B.block_of(t)), k, j, B.order(r, 1n+k), h, order_low(r, 1n+k, j, A.lt_trans(j, k, 1n+k, h, A.lt_succ(k))))

def order_low_go(u: Bool, +k: Nat, +j: Nat, +xs: +List<Nat>, +h: M.Yes(Nat.is_lt(j, k)), +e: {V.tally(xs, j) == 0n : Nat}) -> {V.tally(B.cons_nat(u, k, xs), j) == 0n : Nat}:
  match u:
    case False{}:
      e
    case True{}:
      Equal.trans(Nat, V.tally(k <> xs, j), V.tally(xs, j), 0n, V.tally_other(k, xs, j, above(k, j, h)), e)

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

def lt_plus(+k: Nat, +i: Nat) -> M.Yes(Nat.is_lt(k, 1n+Nat.add(i, k))):
  A.lt_of_succ_le(k, 1n+Nat.add(i, k), A.le_add_l(i, k))
