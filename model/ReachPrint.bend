import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as Fl
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as Pl
import ./Ports.bend as P
import ./PortFacts.bend as PF
import ./Reach.bend as Re
import ./SharedSize.bend as S

# Reach on a design: in a print whose smelters are all makers, each smelter touches one of the print's own nodes, or
# such a node's laser reaches it.

def Yes(b: Bool) -> Data:
  M.Yes(b)

def lit_oven(any: Bool, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +on: +List<Bool>, +i: Nat,
    h: Yes(C.lit(Some{C.full_part(any, ts, on, i, B.Tile{B.Smelter{}, x, y, rot, set, to, ls})}))) -> Yes(B.bool_at(on, i)):
  match any:
    case True{}:
      h
    case False{}:
      h

def lit_on(t: B.Tile, +any: Bool, +ts: +List<B.Tile>, +on: +List<Bool>, +i: Nat, s: Yes(PF.sm(t)), h: Yes(C.lit(Some{C.full_part(any, ts, on, i, t)}))) -> Yes(B.bool_at(on, i)):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      match b:
        case B.Smelter{}:
          lit_oven(any, x, y, rot, set, to, ls, ts, on, i, h)
        case B.Node{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Conveyor{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Titanium{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Armored{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Plastanium{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Junction{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Bridge{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Phase{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Sorter{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Inverted{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Router{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Distributor{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Overflow{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Underflow{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Unloader{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Driver{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))
        case B.Void{}:
          Empty.absurd(Yes(B.bool_at(on, i)), A.false_true(s))

# A block that is no node doesn't count.
def dark_or(-a: Bool, b: Bool, n: Yes(a) -> Empty, h: Yes(a) | Yes(b)) -> Yes(b):
  match h:
    case Inl{y}:
      Empty.absurd(Yes(b), n(y))
    case Inr{y}:
      y

def dark(us: +List<B.Tile>, +q: B.Tile, +l: Yes(PF.light(us)), h: Yes(Re.some_node(us, q))) -> Empty:
  match us:
    case Nil{}:
      A.false_true(h)
    case Con{+t, +r}:
      dark(r, q, Pl.and_r(Bool.not(PF.heavy(t)), PF.light(r), l),
        dark_or(Re.lights(t, q), Re.some_node(r, q), y => Pl.not_yes(PF.heavy(t), Pl.and_l(Bool.not(PF.heavy(t)), PF.light(r), l), PF.or_r(PF.sm(t), PF.nd(t), Pl.and_l(PF.nd(t), B.laser(t, q) || PF.side(t, q), y))),
          PF.or_e(Re.lights(t, q), Re.some_node(r, q), h)))

# The outside has no node: it is one of the print's.
def inner(ts: +List<B.Tile>, +us: +List<B.Tile>, +q: B.Tile, +l: Yes(PF.light(us)), h: Yes(Re.some_node(PF.plus(ts, us), q))) -> Yes(Re.some_node(ts, q)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Re.some_node(Nil{}, q)), dark(us, q, l, h))
    case Con{+t, +r}:
      S.either(Re.lights(t, q), Re.some_node(PF.plus(r, us), q), Yes(Re.some_node(t <> r, q)), h,
        y => PF.or_l(Re.lights(t, q), Re.some_node(r, q), y), y => PF.or_r(Re.lights(t, q), Re.some_node(r, q), inner(r, us, q, l, y)))

def lit_reached(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +ti: B.Tile, +ei: Fl.TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)),
    +o: Yes(B.bool_at(PF.current(PF.ground(tiles, ins, os), B.grid_nodes(grid, B.shift(tiles)), B.grid_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), i))) -> Yes(Re.some_node(B.shift(tiles), ti)):
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +us = {PF.outer(ins, os, ts) : +List<B.Tile>}
  +pl = {PF.ground(tiles, ins, os) : +List<B.Tile>}
  +ns = {B.grid_nodes(grid, ts) : +List<Nat>}
  +own = {B.grid_of(B.leads(ins, ts, B.tlen(ts))) : +List<Nat>}
  +g = {PF.grid_nodes_ok(grid, ts, us) : Yes(PF.grid_ok(ns, pl))}
  +w = {PF.own_light(ins, ts, B.tlen(ts), us, PF.outer_light(ins, os, ts), A.le_refl(B.tlen(ts))) : Yes(PF.own_ok(own, pl))}
  +e = {Fl.up_tile(tiles, ins, os, i, ti, ei) : Fl.TileAt(pl, i, ti)}
  inner(ts, us, ti, PF.outer_light(ins, os, ts), Re.feed_node(pl, 0n, pl, i, ti, {==}, e, si,
    (%A.add_zero(i) : Yes(Nat.is_le(1n, PF.feed(pl, 0n, PF.wires(pl), _, ti)))
     Re.lit_get(pl, PF.current(pl, ns, own), i, 0n, pl, ti, e, o, si,
      PF.lit_spread(B.members(pl), pl, B.lit_first(pl, 0n, ns, own, PF.wires(pl)), PF.lit_first(pl, 0n, pl, ns, own, {==}, g, w))))))

# A smelter of the print that has power touches a node of the print, or a node of the print has it in reach.
def oven_reached(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +ti: B.Tile, +ei: Fl.TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)),
    +m: Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), i)))) -> Yes(Re.some_node(B.shift(tiles), ti)):
  +pl = {PF.ground(tiles, ins, os) : +List<B.Tile>}
  +on = {PF.current(pl, B.grid_nodes(grid, B.shift(tiles)), B.grid_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))) : +List<Bool>}
  lit_reached(tiles, ins, os, grid, i, ti, ei, si, lit_on(ti, B.has_tray(pl), pl, on, i, si,
    (%C.part_here(pl, on, i, ti, Fl.up_tile(tiles, ins, os, i, ti, ei)) : Yes(C.lit(_)) m)))

def tiles_in(d: B.Design) -> +List<B.Tile>:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      B.shift(tiles)

def powered_node(d: B.Design, +i: Nat, +ti: B.Tile, +ei: Fl.TileAt(tiles_in(d), i, ti), +si: Yes(PF.sm(ti)), +m: Yes(C.lit(List.get(&2, B.Part, C.parts(d), i)))) -> Yes(Re.some_node(tiles_in(d), ti)):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      oven_reached(w, h, tiles, ins, os, grid, i, ti, ei, si, m)

def maker_lit(+d: B.Design, +i: Nat, h: Yes(C.maker(d, i))) -> Yes(C.lit(List.get(&2, B.Part, C.parts(d), i))):
  M.left(C.lit(List.get(&2, B.Part, C.parts(d), i)), C.has(C.reach(False{}, C.feeds(d), C.places(d), M.Coal{}), C.body(i)) &&
    (C.has(C.reach(False{}, C.feeds(d), C.places(d), M.Sand{}), C.body(i)) && C.has(C.reach(True{}, Nil{}, C.places(d), M.Silicon{}), C.body(i))), h)

# In a print whose smelters are all makers, each has a node of the print in reach.
law reached:
  for +d: B.Design
  for +hk: Yes(Nat.is_le(S.smelters_of(d), C.makers(d)))
  for +i: Nat
  for +ti: B.Tile
  for +ei: Fl.TileAt(tiles_in(d), i, ti)
  for +si: Yes(PF.sm(ti))
  Yes(Re.some_node(tiles_in(d), ti))

def reached(d, hk, i, ti, ei, si):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      oven_reached(w, h, tiles, ins, os, grid, i, ti, ei, si, maker_lit(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i, Fl.all_makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, hk, i,
        (%C.shift_len(tiles) : Yes(Nat.is_lt(i, _)) Fl.get_lt(B.shift(tiles), i, ti, ei)),
        (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, PF.ground(tiles, ins, os), i), Some{ti}, Fl.up_tile(tiles, ins, os, i, ti, ei)) : Yes(PF.sm_of(_)) si))))
