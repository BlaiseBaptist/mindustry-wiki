import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorDoors.bend as Dr
import ./FloorGround.bend as U
import ./FloorLimit.bend as Li
import ./FloorPrint.bend as W
import ./FloorRim.bend as Q
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorSeen.bend as Seen
import ./FloorSums.bend as Sm
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./AnySupply.bend as S
import ./KilnSize.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# THE SHARPER LIMITS FOR THREE MACHINES OR MORE, with one open argument (Together).
# If a machine has only one carrying tile beside it, and no other carrying tile lies
# beside that one, then all its items and what it makes go through that tile. With
# fewer sides on the rim than ports, the tile can only be an unloader that draws the
# raw items out of a neighbour machine. Silicon has a proof that this doesn't work
# (RuleLeak on t3/finish-bend-proof); for the other recipes it is open. With it, two
# inlets and a node, 2x2 machines need 18, 22 and 28 tiles for three, four and five
# (FloorSeen.deep_3, deep_4, deep_5) instead of 16, 20 and 26.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# OPEN. Every machine of d that something hands to has a second carrying tile
# beside it, or beside the only one, or that one has a side on the rim for every
# port (one for each of its and one for the goal).
def Together(d: G.Design, +u: Nat, +its: +List<Nat>) -> Data:
  match d:
    case G.Design{G.Layout{lw, lh, +ts}, +ins, +outs, grid}:
      +b = {L.bounds(ts) : B.Bounds}
      +ps = {V.app(G.shift(ts), V.around(ins, outs, G.shift(ts))) : +List<G.Tile>}
      Yes(T.all_reached(Li.spots(ts, ps, b), T.carried(T.cells(U.wide(b), U.high(b)), U.picked(ts, U.Ports{}, ps, b)), True{}, 1n+Dr.len_of(its), 1n+u, U.wide(b), U.high(b)))

# As FloorDoors.ground_doors, for the scan with deep.
law ground_deep:
  for +its: +List<Nat>
  for q: L.Request
  for d: G.Design
  for +u: Nat
  for +power: Bool
  for +n: Nat
  for +a: Nat
  for c: T.Clean(T.Job{u, power, 1n+Dr.len_of(its), True{}}, 1n+n, a)
  for +z: Yes(Li.alike(G.makers_of(L.recipe_of(q)), 1n+u, power))
  for +h: Yes(L.legal(d, q))
  for +m: Yes(Nat.is_le(1n+n, V.touched(d)))
  for +w: Yes(Nat.is_lt(0n, Rate.num(L.wanted_of(q))))
  for +iy: Yes(Dr.inputs(its, L.recipe_of(q)))
  for +dp: Together(d, u, its)
  Yes(Nat.is_le(a, U.area(d)))

def ground_deep(its, q, d, u, power, n, a, c, z, h, m, w, iy, dp):
  match q d:
    case L.Request{+rr, +ww, +bb} G.Design{G.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +q = {L.Request{rr, ww, bb} : L.Request}
      +d = {G.Design{G.Layout{lw, lh, ts}, ins, outs, grid} : G.Design}
      +b = {L.bounds(ts) : B.Bounds}
      +ps = {V.app(G.shift(ts), V.around(ins, outs, G.shift(ts))) : +List<G.Tile>}
      +fs = {U.picked(ts, U.Fed{}, ps, b) : +List<R.Sq>}
      +ns = {U.picked(ts, U.Nodes{}, ps, b) : +List<R.Sq>}
      +os = {U.picked(ts, U.Ports{}, ps, b) : +List<R.Sq>}
      +gs = {Li.spots(ts, ps, b) : +List<T.Cell>}
      +i = {U.in_bounds(ts) : Yes(U.all_in(ts, b))}
      +kp = {L.all_known(ts, rr) && G.placed(d) : Bool}
      +po = {L.ports_ok(d, q) : Bool}
      +su = {L.supplied_ok(G.kinds_of(rr), 0n, ins, q) : Bool}
      +h1 = {M.left(kp, po && su, h) : Yes(kp)}
      +k = {M.left(L.all_known(ts, rr), G.placed(d), h1) : Yes(L.all_known(ts, rr))}
      +pl = {M.right(G.all_modelled(ts), G.apart(ps), M.right(L.all_known(ts, rr), G.placed(d), h1)) : Yes(G.apart(ps))}
      +p0 = {M.left(po, su, M.right(kp, po && su, h)) : Yes(po)}
      +c7 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
      +c6 = {B.some_link(grid) || Bool.not(L.needs_power(ts)) : Bool}
      +c5 = {L.outlets_ok(outs, ts, b) : Bool}
      +c4 = {L.inlets_ok(ins, rr, ts, b) : Bool}
      +c3 = {B.some_outlet(outs) : Bool}
      +c2 = {Nat.is_lt(0n, L.makers(ts)) : Bool}
      +p1 = {M.right(B.box_ok(b), c2 && (c3 && (c4 && (c5 && (c6 && c7)))), p0) : Yes(c2 && (c3 && (c4 && (c5 && (c6 && c7)))))}
      +p2 = {M.right(c2, c3 && (c4 && (c5 && (c6 && c7))), p1) : Yes(c3 && (c4 && (c5 && (c6 && c7))))}
      +p3 = {M.right(c3, c4 && (c5 && (c6 && c7)), p2) : Yes(c4 && (c5 && (c6 && c7)))}
      +p4 = {M.right(c4, c5 && (c6 && c7), p3) : Yes(c5 && (c6 && c7))}
      +p5 = {M.right(c5, c6 && c7, p4) : Yes(c6 && c7)}
      +nd = {M.right(P.distinct(grid), L.all_nodes(grid, ts), M.right(c6, c7, p5)) : Yes(L.all_nodes(grid, ts))}
      +ap = {U.print_apart(b, ts, ps, i, Li.apart_app(G.shift(ts), V.around(ins, outs, G.shift(ts)), pl)) : Yes(R.apart(R.join(fs, R.join(ns, os))))}
      +lo = {U.picked_lies(ts, U.Ports{}, ps, b, i) : Yes(R.inside(os, U.wide(b), U.high(b)))}
      +li = {U.join_lies(fs, R.join(ns, os), U.wide(b), U.high(b), U.picked_lies(ts, U.Fed{}, ps, b, i), U.join_lies(ns, os, U.wide(b), U.high(b), U.picked_lies(ts, U.Nodes{}, ps, b, i), lo)) : Yes(R.inside(R.join(fs, R.join(ns, os)), U.wide(b), U.high(b)))}
      +sm = {Li.same_squares(ts, ps, b, rr, 1n+u, power, z, k) : {fs == T.squares(gs, 1n+u) : +List<R.Sq>}}
      +ln = {(%Li.counted(ts, ps, b) : Yes(Nat.is_le(1n+n, _)); m) : Yes(Nat.is_le(1n+n, T.len(gs)))}
      +ig = {W.in_gates_ok(ins, rr, ts, ps, b, i, M.left(c4, c5 && (c6 && c7), p3)) : Yes(W.in_gates(ins, b, os))}
      +og = {W.out_gates_ok(outs, ts, ps, b, i, M.left(c5, c6 && c7, p4)) : Yes(W.out_gates(outs, b, os))}
      T.limit(T.Job{u, power, 1n+Dr.len_of(its), True{}}, n, a, c, gs, ns, os, Li.tap_at(grid, b), U.wide(b), U.high(b),
        (%sm : Yes(R.apart(R.join(_, R.join(ns, os)))); ap), (%sm : Yes(R.inside(R.join(_, R.join(ns, os)), U.wide(b), U.high(b))); li), ln,
        Li.has_tap(power, L.needs_power(ts), grid, ts, ps, b, i, Li.some_power(ts, ps, b, rr, 1n+u, power, z, k, A.lt_of_succ_le(0n, T.len(gs), A.le_trans(1n, 1n+n, T.len(gs), A.zero_le(n), ln))), M.left(c6, c7, p5), nd),
        R.and_i(Nat.is_le(1n+Dr.len_of(its), T.rim(T.carried(T.cells(U.wide(b), U.high(b)), os), U.wide(b), U.high(b))), T.all_reached(gs, T.carried(T.cells(U.wide(b), U.high(b)), os), True{}, 1n+Dr.len_of(its), 1n+u, U.wide(b), U.high(b)),
          Dr.ports_rim(its, q, ts, ins, os, Dr.doors(its, q, ts, ins, os, ig, w, iy, M.left(c4, c5 && (c6 && c7), p3), M.right(po, su, M.right(kp, po && su, h))), outs, grid, ig, og, w, iy, M.left(c4, c5 && (c6 && c7), p3), M.right(po, su, M.right(kp, po && su, h)), M.left(c3, c4 && (c5 && (c6 && c7)), p2), M.left(c5, c6 && c7, p4),
            M.right(G.all_modelled(ts), G.apart(ps), M.right(L.all_known(ts, rr), G.placed(d), h1)), lo),
          dp))

# Three, four and five 2x2 machines with power and two items from outside.
law three_deep:
  for +i: Nat
  for +j: Nat
  for q: L.Request
  for d: G.Design
  for +z: Yes(Li.alike(G.makers_of(L.recipe_of(q)), 2n, True{}))
  for +h: Yes(L.legal(d, q))
  for +m: Yes(Nat.is_le(3n, V.touched(d)))
  for +w: Yes(Nat.is_lt(0n, Rate.num(L.wanted_of(q))))
  for +iy: Yes(Dr.inputs([i, j], L.recipe_of(q)))
  for +dp: Together(d, 1n, [i, j])
  Yes(Nat.is_le(18n, U.area(d)))

def three_deep(i, j, q, d, z, h, m, w, iy, dp):
  ground_deep([i, j], q, d, 1n, True{}, 2n, 18n, Seen.deep_3(), z, h, m, w, iy, dp)

law four_deep:
  for +i: Nat
  for +j: Nat
  for q: L.Request
  for d: G.Design
  for +z: Yes(Li.alike(G.makers_of(L.recipe_of(q)), 2n, True{}))
  for +h: Yes(L.legal(d, q))
  for +m: Yes(Nat.is_le(4n, V.touched(d)))
  for +w: Yes(Nat.is_lt(0n, Rate.num(L.wanted_of(q))))
  for +iy: Yes(Dr.inputs([i, j], L.recipe_of(q)))
  for +dp: Together(d, 1n, [i, j])
  Yes(Nat.is_le(22n, U.area(d)))

def four_deep(i, j, q, d, z, h, m, w, iy, dp):
  ground_deep([i, j], q, d, 1n, True{}, 3n, 22n, Seen.deep_4(), z, h, m, w, iy, dp)

law five_deep:
  for +i: Nat
  for +j: Nat
  for q: L.Request
  for d: G.Design
  for +z: Yes(Li.alike(G.makers_of(L.recipe_of(q)), 2n, True{}))
  for +h: Yes(L.legal(d, q))
  for +m: Yes(Nat.is_le(5n, V.touched(d)))
  for +w: Yes(Nat.is_lt(0n, Rate.num(L.wanted_of(q))))
  for +iy: Yes(Dr.inputs([i, j], L.recipe_of(q)))
  for +dp: Together(d, 1n, [i, j])
  Yes(Nat.is_le(28n, U.area(d)))

def five_deep(i, j, q, d, z, h, m, w, iy, dp):
  ground_deep([i, j], q, d, 1n, True{}, 4n, 28n, Seen.deep_5(), z, h, m, w, iy, dp)
