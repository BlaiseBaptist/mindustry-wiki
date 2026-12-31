import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorSite.bend as Si
import ./FloorStill.bend as F
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P

# WHAT STANDS AT A PLACE OF A PLANT, and to which places it never hands anything.
# FloorSite says this for all blocks at once and a machine that none of them touches;
# here it is for one block and any place.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Tile_at(+ts: +List<G.Tile>, +k: Nat, +q: G.Tile) -> Data:
  {List.get(&2, G.Tile, ts, k) == Some{q} : Maybe<&2, G.Tile>}

# ---- The part of a tile ----

def ways_of(+r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat) -> +List<B.Way>:
  B.permute(B.row_at(os, x), G.near(ps, 0n, t))

def plain_part(+r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat) -> G.Part:
  G.part_of(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, tm, ps, x, B.bool_at(on, x), ways_of(r, ps, tm, on, os, t, x))

def tray_part(+r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat) -> G.Part:
  G.Stack{B.dock_at(B.docks_of(G.docks(ps, os)), Some{x}), B.pick4(B.four(ways_of(r, ps, tm, on, os, t, x)), G.rot_get(Some{t})), ways_of(r, ps, tm, on, os, t, x)}

def is_tray(t: G.Tile) -> Bool:
  G.tray_tile(Some{t})

def made(tray: Bool, +r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat) -> G.Part:
  match tray:
    case True{}:
      tray_part(r, ps, tm, on, os, t, x)
    case False{}:
      plain_part(r, ps, tm, on, os, t, x)

def some(m: Maybe<&2, G.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      True{}

def some_part(m: Maybe<&2, G.Part>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      True{}

def mapped(m: Maybe<&2, G.Tile>, +r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat) -> Maybe<&2, G.Part>:
  match m:
    case None{}:
      None{}
    case Some{+q}:
      Some{plain_part(r, ps, tm, on, os, q, i)}

def way_mapped(m: Maybe<&2, G.Tile>, +r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat) -> +List<B.Way>:
  match m:
    case None{}:
      Nil{}
    case Some{+q}:
      ways_of(r, ps, tm, on, os, q, i)

def stack_mapped(m: Maybe<&2, G.Part>, +i: Nat, +ps: +List<G.Tile>, +rs: +List<B.Ring>, +ds: +List<B.Dock>) -> Maybe<&2, G.Part>:
  match m:
    case None{}:
      None{}
    case Some{q}:
      Some{G.stacked(G.is_tray(ps, Some{i}), q, B.dock_at(ds, Some{i}), B.pick4(B.four(B.ring_at(rs, i)), G.rot_at(ps, Some{i})), B.ring_at(rs, i))}

def or_none(a: Bool, b: Bool, y: {Bool.or(a, b) == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case True{}:
      y
    case False{}:
      {==}

def or_none2(a: Bool, b: Bool, y: {Bool.or(a, b) == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({b == False{} : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, y)))
    case False{}:
      y

def left_only(a: Bool, y: Yes(Bool.or(a, False{}))) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), M.clash(y))

def get_plain(qs: +List<G.Tile>, j: Nat, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat, +s: {Nat.add(j, i) == x : Nat}, +e: {List.get(&2, G.Tile, qs, j) == Some{t} : Maybe<&2, G.Tile>}) ->
    {List.get(&2, G.Part, G.parts(qs, i, r, ps, tm, on, os), j) == Some{plain_part(r, ps, tm, on, os, t, x)} : Maybe<&2, G.Part>}:
  match qs j:
    case Nil{} j:
      Empty.absurd({None{} == Some{plain_part(r, ps, tm, on, os, t, x)} : Maybe<&2, G.Part>}, M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => some(z), None{}, Some{t}, e)))
    case Con{+q, +rest} 0n:
      %s : {Some{plain_part(r, ps, tm, on, os, q, i)} == Some{plain_part(r, ps, tm, on, os, t, _)} : Maybe<&2, G.Part>}
      Equal.cong(Maybe<&2, G.Tile>, Maybe<&2, G.Part>, z => mapped(z, r, ps, tm, on, os, i), Some{q}, Some{t}, e)
    case Con{+q, +rest} 1n++p:
      get_plain(rest, p, 1n+i, r, ps, tm, on, os, t, x, Equal.trans(Nat, Nat.add(p, 1n+i), 1n+Nat.add(p, i), x, A.add_succ(p, i), s), e)

def get_ring(qs: +List<G.Tile>, j: Nat, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat, +s: {Nat.add(j, i) == x : Nat}, +e: {List.get(&2, G.Tile, qs, j) == Some{t} : Maybe<&2, G.Tile>}) ->
    {B.ring_at(G.rings(qs, i, ps, os), j) == ways_of(r, ps, tm, on, os, t, x) : +List<B.Way>}:
  match qs j:
    case Nil{} j:
      Empty.absurd({Nil{} == ways_of(r, ps, tm, on, os, t, x) : +List<B.Way>}, M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => some(z), None{}, Some{t}, e)))
    case Con{+q, +rest} 0n:
      %s : {ways_of(r, ps, tm, on, os, q, i) == ways_of(r, ps, tm, on, os, t, _) : +List<B.Way>}
      Equal.cong(Maybe<&2, G.Tile>, +List<B.Way>, z => way_mapped(z, r, ps, tm, on, os, i), Some{q}, Some{t}, e)
    case Con{+q, +rest} 1n++p:
      get_ring(rest, p, 1n+i, r, ps, tm, on, os, t, x, Equal.trans(Nat, Nat.add(p, 1n+i), 1n+Nat.add(p, i), x, A.add_succ(p, i), s), e)

def get_stacks(xs: +List<G.Part>, j: Nat, +i: Nat, +ps: +List<G.Tile>, +rs: +List<B.Ring>, +ds: +List<B.Dock>, +p: G.Part, +x: Nat, +s: {Nat.add(j, i) == x : Nat}, +e: {List.get(&2, G.Part, xs, j) == Some{p} : Maybe<&2, G.Part>}) ->
    {List.get(&2, G.Part, G.stacks(xs, i, ps, rs, ds), j) == Some{G.stacked(G.is_tray(ps, Some{x}), p, B.dock_at(ds, Some{x}), B.pick4(B.four(B.ring_at(rs, x)), G.rot_at(ps, Some{x})), B.ring_at(rs, x))} : Maybe<&2, G.Part>}:
  match xs j:
    case Nil{} j:
      Empty.absurd({None{} == Some{G.stacked(G.is_tray(ps, Some{x}), p, B.dock_at(ds, Some{x}), B.pick4(B.four(B.ring_at(rs, x)), G.rot_at(ps, Some{x})), B.ring_at(rs, x))} : Maybe<&2, G.Part>}, M.clash(Equal.cong(Maybe<&2, G.Part>, Bool, z => some_part(z), None{}, Some{p}, e)))
    case Con{+q, +rest} 0n:
      %s : {Some{G.stacked(G.is_tray(ps, Some{i}), q, B.dock_at(ds, Some{i}), B.pick4(B.four(B.ring_at(rs, i)), G.rot_at(ps, Some{i})), B.ring_at(rs, i))} == Some{G.stacked(G.is_tray(ps, Some{_}), p, B.dock_at(ds, Some{_}), B.pick4(B.four(B.ring_at(rs, _)), G.rot_at(ps, Some{_})), B.ring_at(rs, _))} : Maybe<&2, G.Part>}
      Equal.cong(Maybe<&2, G.Part>, Maybe<&2, G.Part>, z => stack_mapped(z, i, ps, rs, ds), Some{q}, Some{p}, e)
    case Con{+q, +rest} 1n++m:
      get_stacks(rest, m, 1n+i, ps, rs, ds, p, x, Equal.trans(Nat, Nat.add(m, 1n+i), 1n+Nat.add(m, i), x, A.add_succ(m, i), s), e)

def no_tray(ps: +List<G.Tile>, j: Nat, +t: G.Tile, +n: {G.has_tray(ps) == False{} : Bool}, +e: Tile_at(ps, j, t)) -> {is_tray(t) == False{} : Bool}:
  match ps j:
    case Nil{} j:
      Empty.absurd({is_tray(t) == False{} : Bool}, M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => some(z), None{}, Some{t}, e)))
    case Con{+q, +rest} 0n:
      %e : {G.tray_tile(_) == False{} : Bool}
      or_none(G.tray_tile(Some{q}), G.has_tray(rest), n)
    case Con{+q, +rest} 1n++p:
      no_tray(rest, p, t, or_none2(G.tray_tile(Some{q}), G.has_tray(rest), n), e)

def stacked_made(b: Bool, +r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat) -> {G.stacked(b, plain_part(r, ps, tm, on, os, t, x), B.dock_at(B.docks_of(G.docks(ps, os)), Some{x}), B.pick4(B.four(ways_of(r, ps, tm, on, os, t, x)), G.rot_get(Some{t})), ways_of(r, ps, tm, on, os, t, x)) == made(b, r, ps, tm, on, os, t, x) : G.Part}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def trayed(any: Bool, +r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat, +a: {G.has_tray(ps) == any : Bool}, +e: Tile_at(ps, x, t)) -> {List.get(&2, G.Part, G.trays(any, G.parts(ps, 0n, r, ps, tm, on, os), ps, os), x) == Some{made(is_tray(t), r, ps, tm, on, os, t, x)} : Maybe<&2, G.Part>}:
  match any:
    case False{}:
      +g = {get_plain(ps, x, 0n, r, ps, tm, on, os, t, x, A.add_zero(x), e) : {List.get(&2, G.Part, G.parts(ps, 0n, r, ps, tm, on, os), x) == Some{plain_part(r, ps, tm, on, os, t, x)} : Maybe<&2, G.Part>}}
      %Equal.sym(Bool, is_tray(t), False{}, no_tray(ps, x, t, a, e)) : {List.get(&2, G.Part, G.parts(ps, 0n, r, ps, tm, on, os), x) == Some{made(_, r, ps, tm, on, os, t, x)} : Maybe<&2, G.Part>}
      g
    case True{}:
      +g = {get_plain(ps, x, 0n, r, ps, tm, on, os, t, x, A.add_zero(x), e) : {List.get(&2, G.Part, G.parts(ps, 0n, r, ps, tm, on, os), x) == Some{plain_part(r, ps, tm, on, os, t, x)} : Maybe<&2, G.Part>}}
      +rs = {G.rings(ps, 0n, ps, os) : +List<B.Ring>}
      +ds = {B.docks_of(G.docks(ps, os)) : +List<B.Dock>}
      +p = {plain_part(r, ps, tm, on, os, t, x) : G.Part}
      +l = {List.get(&2, G.Part, G.stacks(G.parts(ps, 0n, r, ps, tm, on, os), 0n, ps, rs, ds), x) : Maybe<&2, G.Part>}
      +y = {get_stacks(G.parts(ps, 0n, r, ps, tm, on, os), x, 0n, ps, rs, ds, p, x, A.add_zero(x), g) : {l == Some{G.stacked(G.is_tray(ps, Some{x}), p, B.dock_at(ds, Some{x}), B.pick4(B.four(B.ring_at(rs, x)), G.rot_at(ps, Some{x})), B.ring_at(rs, x))} : Maybe<&2, G.Part>}}
      +y2 = {(%get_ring(ps, x, 0n, r, ps, tm, on, os, t, x, A.add_zero(x), e) : {l == Some{G.stacked(G.is_tray(ps, Some{x}), p, B.dock_at(ds, Some{x}), B.pick4(B.four(_), G.rot_at(ps, Some{x})), _)} : Maybe<&2, G.Part>}; y) : {l == Some{G.stacked(G.is_tray(ps, Some{x}), p, B.dock_at(ds, Some{x}), B.pick4(B.four(ways_of(r, ps, tm, on, os, t, x)), G.rot_at(ps, Some{x})), ways_of(r, ps, tm, on, os, t, x))} : Maybe<&2, G.Part>}}
      +y3 = {(%e : {l == Some{G.stacked(G.tray_tile(_), p, B.dock_at(ds, Some{x}), B.pick4(B.four(ways_of(r, ps, tm, on, os, t, x)), G.rot_get(_)), ways_of(r, ps, tm, on, os, t, x))} : Maybe<&2, G.Part>}; y2) : {l == Some{G.stacked(is_tray(t), p, B.dock_at(ds, Some{x}), B.pick4(B.four(ways_of(r, ps, tm, on, os, t, x)), G.rot_get(Some{t})), ways_of(r, ps, tm, on, os, t, x))} : Maybe<&2, G.Part>}}
      %stacked_made(is_tray(t), r, ps, tm, on, os, t, x) : {l == Some{_} : Maybe<&2, G.Part>}
      y3

# THE PART AT x.
def part_there(+r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat, +e: Tile_at(ps, x, t)) -> {List.get(&2, G.Part, Si.plant_parts(r, ps, tm, on, os), x) == Some{made(is_tray(t), r, ps, tm, on, os, t, x)} : Maybe<&2, G.Part>}:
  trayed(G.has_tray(ps), r, ps, tm, on, os, t, x, {==}, e)

# ---- Where it hands nothing ----

# The link of t doesn't lead to k.
def unlinked(+ps: +List<G.Tile>, +t: G.Tile, +k: Nat) -> Bool:
  Si.way_ok(G.link_way(ps, t), k)

def linked_ok(to: Maybe<&2, B.Way>, +ws: +List<B.Way>, +k: Nat, +a: Yes(Si.way_ok(to, k)), y: Yes(F.off_ways(ws, k))) -> Yes(F.off_link(to, ws, k)):
  Si.off_link_ok(to, ws, k, a, y)

def plain_off(b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +k: Nat, +u: Yes(unlinked(ps, t, k)), +y: Yes(F.off_ways(ws, k))) ->
    Yes(F.avoids(G.part_of(b, rot, it, t, r, tm, ps, i, on, ws), k)):
  match b:
    case G.Factory{+mk}:
      Si.oven_ok(tm, mk, on, ws, k)
    case G.Unloader{}:
      Si.lifter_ok(tm, it, r, k)
    case G.Conveyor{}:
      F.off_pick(B.four(ws), rot, k, Si.four_off(ws, k, y))
    case G.Titanium{}:
      F.off_pick(B.four(ws), rot, k, Si.four_off(ws, k, y))
    case G.Armored{}:
      F.off_pick(B.four(ws), rot, k, Si.four_off(ws, k, y))
    case G.Junction{}:
      Si.four_off(ws, k, y)
    case G.Bridge{}:
      linked_ok(G.link_way(ps, t), ws, k, u, y)
    case G.Phase{}:
      linked_ok(G.link_way(ps, t), ws, k, u, y)
    case G.Sorter{}:
      Si.four_off(ws, k, y)
    case G.Inverted{}:
      Si.four_off(ws, k, y)
    case G.Overflow{}:
      Si.four_off(ws, k, y)
    case G.Underflow{}:
      Si.four_off(ws, k, y)
    case G.Router{}:
      y
    case G.Distributor{}:
      y
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def made_off(b: Bool, +r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat, +k: Nat, +u: Yes(unlinked(ps, t, k)), +y: Yes(F.off_ways(ways_of(r, ps, tm, on, os, t, x), k))) -> Yes(F.avoids(made(b, r, ps, tm, on, os, t, x), k)):
  match b:
    case True{}:
      R.and_i(F.off(k, B.pick4(B.four(ways_of(r, ps, tm, on, os, t, x)), G.rot_get(Some{t}))), F.off_ways(ways_of(r, ps, tm, on, os, t, x), k), F.off_pick(B.four(ways_of(r, ps, tm, on, os, t, x)), G.rot_get(Some{t}), k, Si.four_off(ways_of(r, ps, tm, on, os, t, x), k, y)), y)
    case False{}:
      plain_off(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, tm, ps, x, B.bool_at(on, x), ways_of(r, ps, tm, on, os, t, x), k, u, y)

# A block that neither touches the one at k nor links to it hands it nothing.
def far_off(+r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat, +q: G.Tile, +k: Nat, +ek: Tile_at(ps, k, q), +u: Yes(unlinked(ps, t, k)), +c: Yes(Si.misses(t, q))) -> Yes(F.avoids(made(is_tray(t), r, ps, tm, on, os, t, x), k)):
  made_off(is_tray(t), r, ps, tm, on, os, t, x, k, u, Si.permute_off(B.row_at(os, x), G.near(ps, 0n, t), k,
    (%A.add_zero(k) : Yes(F.off_ways(G.near(ps, 0n, t), _)); Si.near_off(ps, 0n, k, t, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{q}, ek) : Yes(Si.misses_at(t, _)); c)))))

# ---- Belts: only to the block in front ----

def is_belt(b: G.Block) -> Bool:
  match b:
    case G.Conveyor{}:
      True{}
    case G.Titanium{}:
      True{}
    case G.Armored{}:
      True{}
    case o:
      False{}

# Not one of the ways that lead to k points to d.
def way_aside(w: B.Way, +d: Game.Rot, +k: Nat) -> Bool:
  match w:
    case B.Way{j, e}:
      Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(e, d)))

def aside(ws: +List<B.Way>, +d: Game.Rot, +k: Nat) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{w, r}:
      Bool.and(way_aside(w, d, k), aside(r, d, k))

def pick_set(f: B.Four, e: Game.Rot, +j: Nat, d: Game.Rot, +k: Nat, +a: Yes(Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(e, d)))), +y: Yes(F.off(k, B.pick4(f, d)))) -> Yes(F.off(k, B.pick4(B.set4(f, e, j), d))):
  match f e d:
    case B.Four{+a1, +a2, +a3, +a4} Game.East{} Game.East{}:
      left_only(F.off(k, Some{j}), a)
    case B.Four{+a1, +a2, +a3, +a4} Game.East{} Game.North{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.East{} Game.West{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.East{} Game.South{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.North{} Game.East{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.North{} Game.North{}:
      left_only(F.off(k, Some{j}), a)
    case B.Four{+a1, +a2, +a3, +a4} Game.North{} Game.West{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.North{} Game.South{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.West{} Game.East{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.West{} Game.North{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.West{} Game.West{}:
      left_only(F.off(k, Some{j}), a)
    case B.Four{+a1, +a2, +a3, +a4} Game.West{} Game.South{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.South{} Game.East{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.South{} Game.North{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.South{} Game.West{}:
      y
    case B.Four{+a1, +a2, +a3, +a4} Game.South{} Game.South{}:
      left_only(F.off(k, Some{j}), a)

def pick_none(d: Game.Rot, +k: Nat) -> Yes(F.off(k, B.pick4(B.Four{None{}, None{}, None{}, None{}}, d))):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def pick_aside(ws: +List<B.Way>, +d: Game.Rot, +k: Nat, +y: Yes(aside(ws, d, k))) -> Yes(F.off(k, B.pick4(B.four(ws), d))):
  match ws:
    case Nil{}:
      pick_none(d, k)
    case Con{B.Way{+j, +e}, +r}:
      +a = {Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(e, d))) : Bool}
      pick_set(B.four(r), e, j, d, k, R.and_l(a, aside(r, d, k), y), pick_aside(r, d, k, R.and_r(a, aside(r, d, k), y)))

def aside_at(w: Maybe<&2, B.Way>, +d: Game.Rot, +k: Nat) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      way_aside(v, d, k)

def nth_aside(ws: +List<B.Way>, n: Nat, +d: Game.Rot, +k: Nat, +y: Yes(aside(ws, d, k))) -> Yes(aside_at(B.nth(ws, n), d, k)):
  match ws n:
    case Nil{} n:
      {==}
    case Con{+h, Nil{}} n:
      R.and_l(way_aside(h, d, k), True{}, y)
    case Con{+h, Con{+a, +r}} 0n:
      R.and_l(way_aside(h, d, k), aside(a <> r, d, k), y)
    case Con{+h, Con{+a, +r}} 1n+p:
      nth_aside(a <> r, p, d, k, R.and_r(way_aside(h, d, k), aside(a <> r, d, k), y))

def drop_aside(ws: +List<B.Way>, n: Nat, +d: Game.Rot, +k: Nat, +y: Yes(aside(ws, d, k))) -> Yes(aside(B.drop(ws, n), d, k)):
  match ws n:
    case Nil{} n:
      {==}
    case Con{+h, Nil{}} n:
      {==}
    case Con{+h, Con{+a, +r}} 0n:
      R.and_r(way_aside(h, d, k), aside(a <> r, d, k), y)
    case Con{+h, Con{+a, +r}} 1n+p:
      R.and_i(way_aside(h, d, k), aside(B.drop(a <> r, p), d, k), R.and_l(way_aside(h, d, k), aside(a <> r, d, k), y), drop_aside(a <> r, p, d, k, R.and_r(way_aside(h, d, k), aside(a <> r, d, k), y)))

def cons_aside(w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +d: Game.Rot, +k: Nat, a: Yes(aside_at(w, d, k)), +y: Yes(aside(ws, d, k))) -> Yes(aside(B.cons_way(w, ws), d, k)):
  match w:
    case None{}:
      y
    case Some{+v}:
      R.and_i(way_aside(v, d, k), aside(ws, d, k), a, y)

def permute_aside(cs: +List<Nat>, +ws: +List<B.Way>, +d: Game.Rot, +k: Nat, +y: Yes(aside(ws, d, k))) -> Yes(aside(B.permute(cs, ws), d, k)):
  match cs:
    case Nil{}:
      y
    case Con{+c, +r}:
      cons_aside(B.nth(ws, c), B.permute(r, B.drop(ws, c)), d, k, nth_aside(ws, c, d, k, y), permute_aside(r, B.drop(ws, c), d, k, drop_aside(ws, c, d, k, y)))

# q isn't at the side d.
def not_side(m: Maybe<&2, Game.Rot>, +d: Game.Rot) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{e}:
      Bool.not(P.same_rot(e, d))

def side_aside(m: Maybe<&2, Game.Rot>, +j: Nat, +rest: +List<B.Way>, +d: Game.Rot, +k: Nat, a: Yes(Bool.or(F.off(k, Some{j}), not_side(m, d))), +y: Yes(aside(rest, d, k))) -> Yes(aside(B.way_if(m, j, rest), d, k)):
  match m:
    case None{}:
      y
    case Some{+e}:
      R.and_i(Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(e, d))), aside(rest, d, k), a, y)

def past_aside(qs: +List<G.Tile>, +j: Nat, +p: G.Tile, +d: Game.Rot, +k: Nat, +l: Yes(Nat.is_lt(k, j))) -> Yes(aside(G.near(qs, j, p), d, k)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      side_aside(G.touching(p, q), j, G.near(r, 1n+j, p), d, k, T.or_l(F.off(k, Some{j}), not_side(G.touching(p, q), d), Si.later(j, k, l)), past_aside(r, 1n+j, p, d, k, A.lt_trans(k, j, 1n+j, l, A.lt_succ(j))))

def the(m: Maybe<&2, G.Tile>, q: G.Tile) -> G.Tile:
  match m:
    case None{}:
      q
    case Some{t}:
      t

def near_aside(qs: +List<G.Tile>, +j: Nat, k2: Nat, +p: G.Tile, +q: G.Tile, +d: Game.Rot, +e: {List.get(&2, G.Tile, qs, k2) == Some{q} : Maybe<&2, G.Tile>}, +u: Yes(not_side(G.touching(p, q), d))) -> Yes(aside(G.near(qs, j, p), d, Nat.add(k2, j))):
  match qs k2:
    case Nil{} k2:
      {==}
    case Con{+q2, +r} 0n:
      +e2 = {Equal.cong(Maybe<&2, G.Tile>, G.Tile, z => the(z, q), Some{q2}, Some{q}, e) : {q2 == q : G.Tile}}
      side_aside(G.touching(p, q2), j, G.near(r, 1n+j, p), d, j, T.or_r(F.off(j, Some{j}), not_side(G.touching(p, q2), d), (%Equal.sym(G.Tile, q2, q, e2) : Yes(not_side(G.touching(p, _), d)); u)), past_aside(r, 1n+j, p, d, j, A.lt_succ(j)))
    case Con{+q2, +r} 1n++i:
      side_aside(G.touching(p, q2), j, G.near(r, 1n+j, p), d, 1n+Nat.add(i, j), T.or_l(F.off(1n+Nat.add(i, j), Some{j}), not_side(G.touching(p, q2), d), Si.sooner(i, j)),
        (%A.add_succ(i, j) : Yes(aside(G.near(r, 1n+j, p), d, _)); near_aside(r, 1n+j, i, p, q, d, e, u)))

def belt_plain(b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +k: Nat, +y: Yes(aside(ws, rot, k)), n: Yes(is_belt(b))) ->
    Yes(F.avoids(G.part_of(b, rot, it, t, r, tm, ps, i, on, ws), k)):
  match b:
    case G.Conveyor{}:
      pick_aside(ws, rot, k, y)
    case G.Titanium{}:
      pick_aside(ws, rot, k, y)
    case G.Armored{}:
      pick_aside(ws, rot, k, y)
    case G.Factory{+mk}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Factory{mk}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Node{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Node{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Large{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Large{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Plastanium{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Plastanium{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Junction{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Junction{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Bridge{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Bridge{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Phase{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Phase{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Sorter{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Sorter{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Inverted{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Inverted{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Router{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Router{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Distributor{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Distributor{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Overflow{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Overflow{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Underflow{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Underflow{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Unloader{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Unloader{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Driver{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Driver{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))
    case G.Void{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Void{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(n))

def belt_tray(b: G.Block, n: Yes(is_belt(b))) -> {G.stack_block(b) == False{} : Bool}:
  match b:
    case G.Factory{mk}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      Empty.absurd({G.stack_block(G.Plastanium{}) == False{} : Bool}, M.clash(n))
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def tile_tray(t: G.Tile, n: Yes(is_belt(G.block_of(t)))) -> {is_tray(t) == False{} : Bool}:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      belt_tray(b, n)

# A belt hands nothing to a block that isn't in front of it.
def belt_off(+r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +t: G.Tile, +x: Nat, +q: G.Tile, +k: Nat, +ek: Tile_at(ps, k, q), +n: Yes(is_belt(G.block_of(t))), +c: Yes(not_side(G.touching(t, q), G.rot_of(t)))) -> Yes(F.avoids(made(is_tray(t), r, ps, tm, on, os, t, x), k)):
  %Equal.sym(Bool, is_tray(t), False{}, tile_tray(t, n)) : Yes(F.avoids(made(_, r, ps, tm, on, os, t, x), k))
  belt_plain(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, tm, ps, x, B.bool_at(on, x), ways_of(r, ps, tm, on, os, t, x), k, permute_aside(B.row_at(os, x), G.near(ps, 0n, t), G.rot_of(t), k,
    (%A.add_zero(k) : Yes(aside(G.near(ps, 0n, t), G.rot_of(t), _)); near_aside(ps, 0n, k, t, q, G.rot_of(t), ek, c))), n)
