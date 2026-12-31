import Base
import ./Blocks.bend as B
import ./LastAnyBuild.bend as Lb
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Swap.bend as Sw
import ./SwapAny.bend as An
import ./SwapBegin.bend as Be
import ./SwapInit.bend as In
import ./SwapLaw.bend as La
import ./SwapOuter.bend as Ou
import ./SwapOutlet.bend as Out
import ./SwapRule.bend as Ru

# SwapAny for the official law: a print that meets Rule.works in every order in which it may
# be built still does when its file lists the tiles and the outlets in any other order
# (any_names), if it has at most one node and no plastanium conveyor. The inlets stay.

def Works(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(An.neat(d)) & Ru.Ever(q, d, n)

def OfTiles(x: An.Case, +us: +List<B.Tile>) -> Type:
  match x:
    case An.Case{q, +d, n}:
      Works(q, An.tiled(d, us), n)

def OfOutlets(x: An.Case, +os: +List<P.Outlet>) -> Type:
  match x:
    case An.Case{q, +d, n}:
      Works(q, An.drained(d, os), n)

def swap_tiles(+z: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +f: M.Yes(Sw.fits(z, B.Tile, B.tiles_of(d))), w: Works(q, d, n)) -> Works(q, In.turned(z, d), n):
  (+h, b) = w
  +ts = B.tiles_of(d)
  +pl = {M.left(B.placed(d), An.simple(ts), h) : M.Yes(B.placed(d))}
  +si = {M.right(B.placed(d), An.simple(ts), h) : M.Yes(An.simple(ts))}
  +fa = {An.fair_of(z, ts, si, f) : M.Yes(La.fair(z, ts))}
  (M.joined(B.placed(In.turned(z, d)), An.simple(B.tiles_of(In.turned(z, d))),
    (%Equal.sym(Bool, B.placed(In.turned(z, d)), B.placed(d), Be.placed_at(z, d, La.ready_of(z, d, fa, La.placed_parted(z, d, pl)))) : M.Yes(_); pl),
    (%Equal.sym(+List<B.Tile>, B.tiles_of(In.turned(z, d)), Sw.at(z, B.Tile, ts), Be.tiles_turned(z, d)) : M.Yes(An.simple(_)); An.simple_at(z, ts, si))),
   Ru.tile_swap(z, q, d, n, fa, pl, b))

def swap_outlets(+z: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d))), w: Works(q, d, n)) -> Works(q, Ou.let_out(z, d), n):
  (+h, b) = w
  +ts = B.tiles_of(d)
  +pl = {M.left(B.placed(d), An.simple(ts), h) : M.Yes(B.placed(d))}
  +si = {M.right(B.placed(d), An.simple(ts), h) : M.Yes(An.simple(ts))}
  (M.joined(B.placed(Ou.let_out(z, d)), An.simple(B.tiles_of(Ou.let_out(z, d))),
    (%Equal.sym(Bool, B.placed(Ou.let_out(z, d)), B.placed(d), Out.placed_out(z, d, f, Out.apt_of(z, d, f, pl))) : M.Yes(_); pl),
    (%Equal.sym(+List<B.Tile>, B.tiles_of(Ou.let_out(z, d)), ts, Out.same_tiles(z, d)) : M.Yes(An.simple(_)); si)),
   Ru.outlet_swap(z, q, d, n, f, M.right(Nat.is_le(An.nodes(ts), 1n), Bool.not(B.has_tray(ts)), si), pl, b))

def turn_tiles(+x: An.Case, +pre: +List<B.Tile>, +a: B.Tile, +b: B.Tile, +r: +List<B.Tile>, w: OfTiles(x, An.onto(B.Tile, pre, a <> b <> r))) -> OfTiles(x, An.onto(B.Tile, pre, b <> a <> r)):
  match x:
    case An.Case{+q, +d, +n}:
      +z = An.place(B.Tile, pre, 0n)
      +us = An.onto(B.Tile, pre, a <> b <> r)
      %An.onto_at(B.Tile, pre, 0n, a <> b <> r) : Works(q, An.tiled(d, _), n)
      %An.turned_tiles(z, d, us) : Works(q, _, n)
      swap_tiles(z, q, An.tiled(d, us), n, (%Equal.sym(+List<B.Tile>, B.tiles_of(An.tiled(d, us)), us, An.tiles_in(d, us)) : M.Yes(Sw.fits(z, B.Tile, _)); An.onto_fits(B.Tile, pre, 0n, a <> b <> r, {==})), w)

def turn_outlets(+x: An.Case, +pre: +List<P.Outlet>, +a: P.Outlet, +b: P.Outlet, +r: +List<P.Outlet>, w: OfOutlets(x, An.onto(P.Outlet, pre, a <> b <> r))) -> OfOutlets(x, An.onto(P.Outlet, pre, b <> a <> r)):
  match x:
    case An.Case{+q, +d, +n}:
      +z = An.place(P.Outlet, pre, 0n)
      +us = An.onto(P.Outlet, pre, a <> b <> r)
      %An.onto_at(P.Outlet, pre, 0n, a <> b <> r) : Works(q, An.drained(d, _), n)
      %An.turned_outs(z, d, us) : Works(q, _, n)
      swap_outlets(z, q, An.drained(d, us), n, (%Equal.sym(+List<P.Outlet>, Ou.outs_of(An.drained(d, us)), us, An.outs_in(d, us)) : M.Yes(Sw.fits(z, P.Outlet, _)); An.onto_fits(P.Outlet, pre, 0n, a <> b <> r, {==})), w)

def works_of(+q: Rate.Request, +d: B.Design, +n: Nat, w: Works(q, d, n)) -> Ru.Ever(q, d, n):
  (h, b) = w
  b

# us, os: the tiles and the outlets in the other order.
law any_names:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +us: +List<B.Tile>
  for +os: +List<P.Outlet>
  for +h: M.Yes(Lb.rearranged(B.tiles_of(d), us))
  for +g: M.Yes(Lb.outlets_mixed(Lb.outlets(d), os))
  for +s: M.Yes(An.neat(d))
  for b: Ru.Ever(q, d, n)
  Ru.Ever(q, Lb.laid(d, us, L.inlets(d), os), n)

def any_names(q, d, n, us, os, h, g, s, b):
  +e = An.tiled(d, us)
  %An.both_laid(d, us, os) : Ru.Ever(q, _, n)
  works_of(q, An.drained(e, os), n,
    An.sort(~P.Outlet, ~Lb.outlet_is, ~OfOutlets, ~An.outlet_true, ~turn_outlets, Lb.outlets(e), os, An.Case{q, e, n}, Nil{}, (%Equal.sym(+List<P.Outlet>, Lb.outlets(e), Lb.outlets(d), An.outs_same(d, us)) : M.Yes(Lb.outlets_mixed(_, os)); g),
      (%Equal.sym(B.Design, An.drained(e, Lb.outlets(e)), e, An.drained_self(e)) : Works(q, _, n)
       An.sort(~B.Tile, ~Lb.tile_is, ~OfTiles, ~Lb.tile_true, ~turn_tiles, B.tiles_of(d), us, An.Case{q, d, n}, Nil{}, h,
        (%Equal.sym(B.Design, An.tiled(d, B.tiles_of(d)), d, An.tiled_self(d)) : Works(q, _, n)
         (s, b))))))
