import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./ChainMaker.bend as K
import ./ChainNone.bend as N
import ./Final.bend as F
import ./FloorSite.bend as V
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# NO PRINT THAT TURNS LEAD AND SCRAP INTO METAGLASS HAS FEWER THAN 8 TILES (size),
# whatever machines, conveyors and nodes it is built from. Who delivers metaglass has a
# kiln (ChainMaker): 2x2 tiles. It needs a node of its own, an inlet for lead, one for
# scrap and an outlet, and those three don't fit on what is left of a box of 7 tiles:
# the box argument is that of KilnSize, with scrap in place of sand.
# Written by explore/chains2/gen/gen_size.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Both(A: Data, B: Data) -> Data:
  M.Both(A, B)

def rec() -> G.Recipe:
  Rs.metaglass_from_scrap()

def KB() -> G.Maker:
  Rs.kiln_in_metaglass_from_scrap()

def KP() -> G.Maker:
  Rs.pulverizer_in_metaglass_from_scrap()

def is_kiln(k: G.Maker, e: Yes(L.same_maker(k, KB()))) -> Both({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k))):
  %Equal.sym(G.Maker, k, KB(), V.maker_sound(k, KB(), e)) : Both({G.maker_size(_) == 2n : Nat}, Yes(G.power_of(_)))
  ({==}, {==})

# The rest has a maker of it if this block is a pulverizer.
def not_go(k: G.Maker, +r: +List<G.Tile>, +e: {k == KP() : G.Maker}, h: Yes(Bool.not(Bool.and(N.off(G.makes_of(k), 1n), K.tiles_off(r, 1n))))) -> Yes(K.has_maker(r, 1n)):
  %e : Yes(Bool.not(Bool.and(N.off(G.makes_of(_), 1n), K.tiles_off(r, 1n))))
  h

def not_this(+k: G.Maker, +r: +List<G.Tile>, e: Yes(L.same_maker(k, KP())), h: Yes(Bool.not(Bool.and(N.off(G.makes_of(k), 1n), K.tiles_off(r, 1n))))) -> Yes(K.has_maker(r, 1n)):
  not_go(k, r, V.maker_sound(k, KP(), e), h)

# A print of this chain that makes metaglass holds a kiln.
def kiln_in(ts: +List<G.Tile>, +kn: Yes(L.all_known(ts, rec())), +some: Yes(K.has_maker(ts, 1n))) -> Z.Fed(ts):
  match ts:
    case Nil{}:
      Empty.absurd(Z.Fed(Nil{}), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      +a = {L.one_of([KB(), KP()], k) : Bool}
      +b = {L.set_ok(item, rec()) : Bool}
      +t = {G.Tile{G.Factory{k}, x, y, rot, item, to, links} : G.Tile}
      T.either(L.same_maker(k, KB()), L.same_maker(k, KP()) || False{}, Z.Fed(t <> r), Z.left(a, b, Z.left(a && b, L.all_known(r, rec()), kn)),
        e => Z.kiln_here(k, x, y, rot, item, to, links, r, is_kiln(k, e)),
        e => Z.kiln_later(t, r, kiln_in(r, Z.right(a && b, L.all_known(r, rec()), kn), not_this(k, r, Z.or_out(L.same_maker(k, KP()), e), some))))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Node{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Large{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Armored{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Junction{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Phase{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Router{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Driver{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.kiln_later(G.Tile{G.Void{}, x, y, rot, item, to, links}, r, kiln_in(r, Z.right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))

def crowded(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +u: Nat, +v: Nat, +dir: Game.Rot, +r: +List<P.Outlet>, +grid: +List<Game.Link>, +gx: Nat, +gy: Nat, fed: Z.Fed(ts), lead: Z.Source(ins, ts, L.bounds(ts), 0n), scrap: Z.Source(ins, ts, L.bounds(ts), 3n),
  +h: Z.Yes(G.apart(Z.plot(ts, ins, P.Outlet{u, v, dir} <> r, grid))), +g: Z.Yes(Z.has(1n, ts, gx, gy)), +o: Z.Yes(Z.has(2n, ts, u, v)), +lo: Z.Yes(B.looks_out(L.bounds(ts), u, v, dir)), +small: Z.Yes(Nat.is_lt(F.area_of(L.bounds(ts)), 8n))) -> Empty:
  (+kx, fed1) = fed
  (+ky, fed2) = fed1
  (pw, +k) = fed2
  (+x, a1) = lead
  (+y, a2) = a1
  (+f, a3) = a2
  (+p, b1) = scrap
  (+q, b2) = b1
  (+e, b3) = b2
  +w1 = {a3 : Z.Both(Z.Yes(Z.here(ins, 0n, x, y, f)), Z.Both(Z.Yes(Z.has(2n, ts, x, y)), Z.Yes(B.looks_out(L.bounds(ts), x, y, f))))}
  +h1 = {M.fst(Z.Yes(Z.here(ins, 0n, x, y, f)), Z.Both(Z.Yes(Z.has(2n, ts, x, y)), Z.Yes(B.looks_out(L.bounds(ts), x, y, f))), w1) : Z.Yes(Z.here(ins, 0n, x, y, f))}
  +v1 = {M.snd(Z.Yes(Z.here(ins, 0n, x, y, f)), Z.Both(Z.Yes(Z.has(2n, ts, x, y)), Z.Yes(B.looks_out(L.bounds(ts), x, y, f))), w1) : Z.Both(Z.Yes(Z.has(2n, ts, x, y)), Z.Yes(B.looks_out(L.bounds(ts), x, y, f)))}
  +c1 = {M.fst(Z.Yes(Z.has(2n, ts, x, y)), Z.Yes(B.looks_out(L.bounds(ts), x, y, f)), v1) : Z.Yes(Z.has(2n, ts, x, y))}
  +l1 = {M.snd(Z.Yes(Z.has(2n, ts, x, y)), Z.Yes(B.looks_out(L.bounds(ts), x, y, f)), v1) : Z.Yes(B.looks_out(L.bounds(ts), x, y, f))}
  +w2 = {b3 : Z.Both(Z.Yes(Z.here(ins, 3n, p, q, e)), Z.Both(Z.Yes(Z.has(2n, ts, p, q)), Z.Yes(B.looks_out(L.bounds(ts), p, q, e))))}
  +h2 = {M.fst(Z.Yes(Z.here(ins, 3n, p, q, e)), Z.Both(Z.Yes(Z.has(2n, ts, p, q)), Z.Yes(B.looks_out(L.bounds(ts), p, q, e))), w2) : Z.Yes(Z.here(ins, 3n, p, q, e))}
  +v2 = {M.snd(Z.Yes(Z.here(ins, 3n, p, q, e)), Z.Both(Z.Yes(Z.has(2n, ts, p, q)), Z.Yes(B.looks_out(L.bounds(ts), p, q, e))), w2) : Z.Both(Z.Yes(Z.has(2n, ts, p, q)), Z.Yes(B.looks_out(L.bounds(ts), p, q, e)))}
  +c2 = {M.fst(Z.Yes(Z.has(2n, ts, p, q)), Z.Yes(B.looks_out(L.bounds(ts), p, q, e)), v2) : Z.Yes(Z.has(2n, ts, p, q))}
  +l2 = {M.snd(Z.Yes(Z.has(2n, ts, p, q)), Z.Yes(B.looks_out(L.bounds(ts), p, q, e)), v2) : Z.Yes(B.looks_out(L.bounds(ts), p, q, e))}
  +us = {P.Outlet{u, v, dir} <> r : +List<P.Outlet>}
  +n = {G.tlen(G.shift(ts)) : Nat}
  +ap = {apart_print(ts, ins, us, grid, h) : Z.Yes(G.apart(G.shift(ts)))}
  Z.no_three(L.bounds(ts), kx, ky, gx, gy, x, y, f, p, q, e, u, v, dir,
    Z.in_box(0n, ts, kx, ky, Z.under(ts, kx, ky, kx, ky, k, Z.both(M.inside(kx, kx, 2n), M.inside(ky, ky, 2n), Z.first_in(kx), Z.first_in(ky)))),
    Z.in_box(0n, ts, 1n+kx, 1n+ky, Z.under(ts, kx, ky, 1n+kx, 1n+ky, k, Z.both(M.inside(1n+kx, kx, 2n), M.inside(1n+ky, ky, 2n), Z.corner_in(kx), Z.corner_in(ky)))),
    small, Z.site_at(1n, ts, kx, ky, gx, gy, ap, {==}, {==}, k, g),
    Z.gate_at(ts, kx, ky, gx, gy, x, y, f, ap, k, g, c1, l1), Z.gate_at(ts, kx, ky, gx, gy, p, q, e, ap, k, g, c2, l2), Z.gate_at(ts, kx, ky, gx, gy, u, v, dir, ap, k, g, o, lo),
    i => j => m => Z.no_twins(ins, us, G.shift(ts), grid, n, 0n, 3n, x, y, f, {==}, h1, Z.here_as(ins, 3n, p, q, e, x, y, f, i, j, m, h2), h),
    i => j => m => Z.no_loop(ins, r, G.shift(ts), grid, n, 0n, u, v, dir, Z.here_as(ins, 0n, x, y, f, u, v, dir, Equal.sym(Nat, x, u, i), Equal.sym(Nat, y, v, j), Equal.sym(Game.Rot, f, dir, m), h1), h),
    i => j => m => Z.no_loop(ins, r, G.shift(ts), grid, n, 3n, u, v, dir, Z.here_as(ins, 3n, p, q, e, u, v, dir, Equal.sym(Nat, p, u, i), Equal.sym(Nat, q, v, j), Equal.sym(Game.Rot, e, dir, m), h2), h))

def final(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, outs: +List<P.Outlet>, +grid: +List<Game.Link>, so: Z.Yes(B.some_outlet(outs)), node: Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Z.Yes(Z.has(1n, ts, x, y))>>, fed: Z.Fed(ts),
  lead: Z.Source(ins, ts, L.bounds(ts), 0n), scrap: Z.Source(ins, ts, L.bounds(ts), 3n), +ok: Z.Yes(L.outlets_ok(outs, ts, L.bounds(ts))), +h: Z.Yes(G.apart(Z.plot(ts, ins, outs, grid))), small: Z.Yes(Nat.is_lt(F.area_of(L.bounds(ts)), 8n))) -> Empty:
  match outs:
    case Nil{}:
      M.clash(so)
    case Con{P.Outlet{+u, +v, +dir}, +r}:
      (+gx, n1) = node
      (+gy, g) = n1
      +b = {L.bounds(ts) : B.Bounds}
      +s = {G.find(ts, 0n, u, v) : Maybe<&2, G.Spot>}
      +z = {out_port(s, b, u, v, dir, Z.left(L.outlet_at(s, b, u, v, dir), L.outlets_ok(r, ts, b), ok)) : Z.Both(Z.Yes(Z.spot_isa(2n, s)), Z.Yes(B.looks_out(b, u, v, dir)))}
      crowded(ts, ins, u, v, dir, r, grid, gx, gy, fed, lead, scrap, h, g, Z.found(2n, ts, 0n, u, v, M.fst(Z.Yes(Z.spot_isa(2n, s)), Z.Yes(B.looks_out(b, u, v, dir)), z)), M.snd(Z.Yes(Z.spot_isa(2n, s)), Z.Yes(B.looks_out(b, u, v, dir)), z), small)

# d: a design with a kiln (mk) that keeps the rules for one copy's share w of the
# metaglass and any budget bs, w not zero.
law eight:
  for +d: G.Design
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Yes(Nat.is_lt(0n, R.num(w)))
  for +mk: Yes(K.has_maker(G.tiles_of(d), 1n))
  for +h: Yes(L.legal(d, L.Request{Rs.metaglass_from_scrap(), w, bs}))
  Yes(Nat.is_le(8n, F.area_of(L.bounds(G.tiles_of(d)))))

def eight(d, w, bs, want, mk, h):
  match d:
    case G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}:
      +d1 = {G.Design{G.Layout{wide, high, ts}, ins, outs, grid} : G.Design}
      +rec = {Rs.metaglass_from_scrap() : G.Recipe}
      +q = {L.Request{Rs.metaglass_from_scrap(), w, bs} : L.Request}
      +b = {L.bounds(ts) : B.Bounds}
      +front = {Z.left(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(4n, 0n, ins, q), h) : Yes(L.all_known(ts, rec) && G.placed(d1))}
      +rest = {Z.right(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(4n, 0n, ins, q), h) : Yes(L.ports_ok(d1, q) && L.supplied_ok(4n, 0n, ins, q))}
      +sup = {Z.right(L.ports_ok(d1, q), L.supplied_ok(4n, 0n, ins, q), rest) : Yes(L.supplied_ok(4n, 0n, ins, q))}
      +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
      +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
      +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
      +G2 = {L.inlets_ok(ins, rec, ts, b) && G3 : Bool}
      +G1 = {B.some_outlet(outs) && G2 : Bool}
      +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
      +p0 = {Z.right(B.box_ok(b), G0, Z.left(L.ports_ok(d1, q), L.supplied_ok(4n, 0n, ins, q), rest)) : Yes(G0)}
      +p1 = {Z.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
      +p2 = {Z.right(B.some_outlet(outs), G2, p1) : Yes(G2)}
      +p3 = {Z.right(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(G3)}
      +p4 = {Z.right(L.outlets_ok(outs, ts, b), G4, p3) : Yes(G4)}
      +p5 = {Z.right(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4) : Yes(G5)}
      +ok = {Z.left(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(L.inlets_ok(ins, rec, ts, b))}
      +fed = {kiln_in(ts, Z.left(L.all_known(ts, rec), G.placed(d1), front), mk) : Z.Fed(ts)}
      +one = {L.within(ins, 0n, S.nth_rate(bs, 0n)) && L.enough(ins, 0n, L.use(q, 0n)) : Bool}
      +two = {L.within(ins, 3n, S.nth_rate(bs, 3n)) && L.enough(ins, 3n, L.use(q, 3n)) : Bool}
      ended(Nat.is_le(8n, F.area_of(b)), F.area_of(b), {==}, small =>
        final(ts, ins, outs, grid, Z.left(B.some_outlet(outs), G2, p1),
          linked(grid, ts, granted(B.some_link(grid), L.needs_power(ts), powered(ts, fed), Z.left(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4)), Z.right(P.distinct(grid), L.all_nodes(grid, ts), p5)),
          fed, supply(ins, ts, q, 0n, ok, used(w, want), Z.left(one, two && True{}, sup)), supply(ins, ts, q, 3n, ok, used(w, want), Z.left(two, True{}, Z.right(one, two && True{}, sup))),
          Z.left(L.outlets_ok(outs, ts, b), G4, p3), Z.right(G.all_modelled(ts), G.apart(G.places_of(G.site(d1))), Z.right(L.all_known(ts, rec), G.placed(d1), front)), small))

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{rec(), w, bs}

def share_pos(w: R.Rate, k: Nat, h: U.positive(w)) -> Yes(Nat.is_lt(0n, R.num(M.share(w, k)))):
  match w:
    case R.Rate{a, p}:
      h

def with_kiln(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +k: Nat, +want: U.positive(w), h: L.works(ask(w, bs), d, 1n+k)) -> Yes(Nat.is_le(8n, X.area(d))):
  (+le, kp) = h
  +j = {Nat.sub(1n+k, 1n) : Nat}
  eight(d, M.share(w, j), L.shares(bs, j), share_pos(w, j, want), K.maker(ask(w, bs), d, 1n+k, want, {==}, (le, kp)), le)

def size_go(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, n: Nat, +want: U.positive(w), pn: Yes(Nat.is_lt(0n, n)), h: L.works(ask(w, bs), d, n)) -> Yes(Nat.is_le(8n, X.area(d))):
  match n:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(8n, X.area(d))), M.clash(pn))
    case 1n++k:
      with_kiln(w, bs, d, k, want, h)

# THE SIZE LIMIT, for any rate w above none, any supply bs and any number n of copies.
law size:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +d: G.Design
  for +n: Nat
  for +want: U.positive(w)
  for pn: Yes(Nat.is_lt(0n, n))
  for h: L.works(ask(w, bs), d, n)
  Yes(Nat.is_le(8n, X.area(d)))

def size(w, bs, d, n, want, pn, h):
  size_go(w, bs, d, n, want, pn, h)
