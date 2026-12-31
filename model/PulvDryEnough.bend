import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorKind.bend as KD
import ./FloorMade.bend as D
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorTick.bend as K
import ./FloorWork.bend as W
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./PulvDry.bend as Z
import ./PulvDryFlood.bend as Y
import ./PulvDryStart.bend as S
import ./Rate.bend as Rate

# WHAT A DESIGN WITH A DRY ZONE CAN DELIVER (dry_enough). Written from
# dryEnough.src with pre.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# All places of the site.
def places(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>) -> +List<G.Tile>:
  V.app(ts, V.around(ins, outs, ts))

# The places of a zone.
type Spots is Data:
  Spots{h: Nat, p: Nat, q: Nat}

def zone_of(s: Spots, +ps: +List<G.Tile>, u: S.Trio) -> Z.Zone:
  match s u:
    case Spots{h, p, q} S.Trio{th, tp, tq}:
      Z.Zone{h, p, q, S.beside(ps, 0n, th)}

# The hub th stands at h, the machines tp and tq at p and q.
def Stand(+ps: +List<G.Tile>, s: Spots, u: S.Trio) -> Data:
  match s u:
    case Spots{+h, +p, +q} S.Trio{+th, +tp, +tq}:
      M.Both({List.get(&2, G.Tile, ps, h) == Some{th} : Maybe<&2, G.Tile>}, M.Both({List.get(&2, G.Tile, ps, p) == Some{tp} : Maybe<&2, G.Tile>}, {List.get(&2, G.Tile, ps, q) == Some{tq} : Maybe<&2, G.Tile>}))

def trio_ok(u: S.Trio) -> Bool:
  match u:
    case S.Trio{+th, +tp, +tq}:
      Bool.and(Bool.not(V.tile_fac(th)), Bool.and(V.tile_fac(tp), V.tile_fac(tq)))

# No inlet leads to the zone.
def closed(+ls: +List<G.Lead>, s: Spots) -> Bool:
  match s:
    case Spots{+h, +p, +q}:
      Bool.and(V.leads_off(ls, h), Bool.and(V.leads_off(ls, p), V.leads_off(ls, q)))

# Nothing reaches the zone s of the design with these tiles.
def dry(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +s: Spots, +u: S.Trio) -> Bool:
  +ps = {places(ts, ins, outs) : +List<G.Tile>}
  Bool.and(trio_ok(u), Bool.and(closed(G.leads_of(G.leads(ins, ts, G.tlen(ts))), s), S.tiles_ok(ps, 0n, ps, zone_of(s, ps, u), u)))

def start_dry(+r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +feeds: +List<G.Feed>, +os: +List<B.Row>, +us: +List<B.Row>, +levels: +List<Nat>, +fault: Bool, +k: FF.Orb, +g: Nat, +h: Nat, +p: Nat, +q: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile,
  +a: Yes(FF.all_timed(V.plant_parts(r, ps, tm, on, os), k)), +b: Yes(K.others(feeds, D.goal(k))), +c: Yes(FF.clean(G.cells(ps, 0n, r, ps, os, us), k)),
  +eh: {List.get(&2, G.Tile, ps, h) == Some{th} : Maybe<&2, G.Tile>}, +ep: {List.get(&2, G.Tile, ps, p) == Some{tp} : Maybe<&2, G.Tile>}, +eq: {List.get(&2, G.Tile, ps, q) == Some{tq} : Maybe<&2, G.Tile>},
  +fh: Yes(Bool.not(V.tile_fac(th))), +fp: Yes(V.tile_fac(tp)), +fq: Yes(V.tile_fac(tq)),
  +y: Yes(S.tiles_ok(ps, 0n, ps, Z.Zone{h, p, q, S.beside(ps, 0n, th)}, S.Trio{th, tp, tq})), +pr: Yes(V.all_proper(ps, g, G.kinds_of(r))), +fd: Yes(Z.off_feeds(feeds, Z.Zone{h, p, q, S.beside(ps, 0n, th)}))) ->
    Y.Sound(G.Live{G.Plant{V.plant_parts(r, ps, tm, on, os), feeds, 0n}, G.State{G.cells(ps, 0n, r, ps, os, us), G.order(ps, 0n), levels, 0n, False{}, fault}}, k, g, S.kinds(ps), Z.Zone{h, p, q, S.beside(ps, 0n, th)}, S.rest_of(ps, 0n, Z.Zone{h, p, q, S.beside(ps, 0n, th)})):
  +bs = {S.beside(ps, 0n, th) : +List<Nat>}
  +zo = {Z.Zone{h, p, q, bs} : Z.Zone}
  +u = {S.Trio{th, tp, tq} : S.Trio}
  +xs = {V.plant_parts(r, ps, tm, on, os) : +List<G.Part>}
  +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
  +m = {G.Plant{xs, feeds, 0n} : G.Plant}
  +a1 = {FF.all_timed(xs, k) : Bool}
  +a2 = {K.others(feeds, D.goal(k)) : Bool}
  +a3 = {FF.clean(cs, k) : Bool}
  +a4 = {Nat.is_le(D.turns(D.Crew{xs, Y.crossed(S.kinds(ps), 0n, zo)}, G.order(ps, 0n)), S.rest_of(ps, 0n, zo)) : Bool}
  +a5 = {W.all_say(S.kinds(ps), m, cs, 0n, g) : Bool}
  +a6 = {Z.keeps(cs, zo, g) : Bool}
  +a7 = {Z.alone(m, zo) : Bool}
  +g1 = {Z.all_fine(cs, 0n, zo, g) : Bool}
  +g2 = {Z.blank_at(List.get(&2, G.Cell, cs, h), zo) : Bool}
  +g3 = {Z.idle_at(List.get(&2, G.Cell, cs, p), g) : Bool}
  +g4 = {Z.idle_at(List.get(&2, G.Cell, cs, q), g) : Bool}
  +gd = {R.and_i(g1, Bool.and(g2, Bool.and(g3, g4)), S.cells_dry(ps, 0n, r, ps, os, us, zo, g, th, tp, tq, eh, ep, eq, fp, fq, {==}, y, pr),
    R.and_i(g2, Bool.and(g3, g4), S.blank_start(r, ps, os, us, zo, u, eh, fh, {==}, y), R.and_i(g3, g4, S.idle_start(r, ps, os, us, g, p, tp, ep, fp, pr), S.idle_start(r, ps, os, us, g, q, tq, eq, fq, pr)))) : Yes(Z.good(cs, zo, g))}
  +kp = {R.and_i(Z.good(cs, zo, g), Z.all_clean(bs, cs), gd, S.beside_clean(ps, 0n, r, ps, os, us, th, {==})) : Yes(a6)}
  +qu = {R.and_i(Z.lone(xs, zo), Z.flat(bs, xs), S.lone_dry(xs, 0n, r, tm, ps, on, os, zo, th, tp, tq, eh, ep, eq, {==}, y), S.beside_flat(ps, 0n, r, tm, ps, on, os, zo, u, {==}, y)) : Yes(Z.quiet(xs, zo))}
  +al = {R.and_i(Z.quiet(xs, zo), Z.off_feeds(feeds, zo), qu, fd) : Yes(a7)}
  R.and_i(a1, Bool.and(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))))), a, R.and_i(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7)))), b,
    R.and_i(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))), c, R.and_i(a4, Bool.and(a5, Bool.and(a6, a7)), S.order_rest(ps, 0n, ps, xs, zo, {==}),
      R.and_i(a5, Bool.and(a6, a7), S.kinds_say(ps, 0n, r, ps, os, us, m, g, {==}), R.and_i(a6, a7, kp, al))))))

# The marks and the zone of a design.
def places_of(d: G.Design) -> +List<G.Tile>:
  match d:
    case G.Design{G.Layout{w, h, tiles}, +ins, +outs, grid}:
      places(G.shift(tiles), ins, outs)

def dry_of(d: G.Design, +s: Spots, +u: S.Trio) -> Bool:
  match d:
    case G.Design{G.Layout{w, h, tiles}, +ins, +outs, grid}:
      dry(G.shift(tiles), ins, outs, s, u)

# The machines of d outside the zone.
def others_of(+d: G.Design, +s: Spots, +u: S.Trio) -> Nat:
  S.rest_of(places_of(d), 0n, zone_of(s, places_of(d), u))

def design_dry(+r: G.Recipe, d: G.Design, l: B.Luck, +k: FF.Orb, s: Spots, u: S.Trio, +one: Yes(V.one_step(r)), +kn: Yes(L.all_known(G.tiles_of(d), r)), +io: Yes(X.ins_other(L.inlets(d), D.goal(k))), +sg: Yes(X.single(r, k)), +st: Stand(places_of(d), s, u), +dr: Yes(dry_of(d, s, u))) ->
    Y.Sound(L.start(G.Job{r, d, M.Nominal{}, l}), k, G.goal_of(r), S.kinds(places_of(d)), zone_of(s, places_of(d), u), others_of(d, s, u)):
  match d l s u:
    case G.Design{G.Layout{+w, +h, +tiles}, +ins, +outs, +grid} B.Luck{+os, +us} Spots{+ih, +ip, +iq} S.Trio{+th, +tp, +tq}:
      +eh = {M.fst({List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), ih) == Some{th} : Maybe<&2, G.Tile>}, M.Both({List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), ip) == Some{tp} : Maybe<&2, G.Tile>}, {List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), iq) == Some{tq} : Maybe<&2, G.Tile>}), st) : {List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), ih) == Some{th} : Maybe<&2, G.Tile>}}
      +e2 = {M.snd({List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), ih) == Some{th} : Maybe<&2, G.Tile>}, M.Both({List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), ip) == Some{tp} : Maybe<&2, G.Tile>}, {List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), iq) == Some{tq} : Maybe<&2, G.Tile>}), st) : M.Both({List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), ip) == Some{tp} : Maybe<&2, G.Tile>}, {List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), iq) == Some{tq} : Maybe<&2, G.Tile>})}
      +ep = {M.fst({List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), ip) == Some{tp} : Maybe<&2, G.Tile>}, {List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), iq) == Some{tq} : Maybe<&2, G.Tile>}, e2) : {List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), ip) == Some{tp} : Maybe<&2, G.Tile>}}
      +eq = {M.snd({List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), ip) == Some{tp} : Maybe<&2, G.Tile>}, {List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), iq) == Some{tq} : Maybe<&2, G.Tile>}, e2) : {List.get(&2, G.Tile, places(G.shift(tiles), ins, outs), iq) == Some{tq} : Maybe<&2, G.Tile>}}
      +s1 = {Nat.is_eq(G.goal_of(r), D.goal(k)) : Bool}
      +s2 = {X.kinds_right(G.makers_of(r), k) : Bool}
      +s3 = {Bool.not(L.is_input(r, D.goal(k))) : Bool}
      +s4 = {FF.in_time(k, 0) : Bool}
      +t2 = {R.and_r(s1, Bool.and(s2, Bool.and(s3, s4)), sg) : Yes(Bool.and(s2, Bool.and(s3, s4)))}
      +e = {R.and_l(s1, Bool.and(s2, Bool.and(s3, s4)), sg) : Yes(s1)}
      +kr = {R.and_l(s2, Bool.and(s3, s4), t2) : Yes(s2)}
      +z0 = {R.and_r(s3, s4, R.and_r(s2, Bool.and(s3, s4), t2)) : Yes(s4)}
      +ts = {G.shift(tiles) : +List<G.Tile>}
      +ex = {V.around(ins, outs, ts) : +List<G.Tile>}
      +ld = {G.leads(ins, ts, G.tlen(ts)) : G.Leads}
      +ls = {G.leads_of(ld) : +List<G.Lead>}
      +ps = {V.app(ts, ex) : +List<G.Tile>}
      +z = {Nat.add(G.tlen(ts), Nat.add(G.tlen(G.extra_of(ld)), G.tlen(G.drain_extra(G.drains(outs, ts))))) : Nat}
      +on = {G.power(ps, G.grid_nodes(grid, ts), G.grid_of(ld)) : +List<Bool>}
      +pr = {X.app_right(ts, ex, k, X.shift_right(tiles, r, k, kn, kr), V.around_fac(ins, outs, ts)) : Yes(X.tiles_right(ps, k))}
      +fs = {V.feeds_at(ins, ts, z) : +List<G.Feed>}
      +d0 = {G.Design{G.Layout{w, h, tiles}, ins, outs, grid} : G.Design}
      +sp = {Spots{ih, ip, iq} : Spots}
      +tr = {S.Trio{th, tp, tq} : S.Trio}
      +zo = {Z.Zone{ih, ip, iq, S.beside(ps, 0n, th)} : Z.Zone}
      +b1 = {trio_ok(tr) : Bool}
      +b2 = {closed(ls, sp) : Bool}
      +b3 = {S.tiles_ok(ps, 0n, ps, zo, tr) : Bool}
      +h1 = {R.and_l(b1, Bool.and(b2, b3), dr) : Yes(b1)}
      +h2 = {R.and_l(b2, b3, R.and_r(b1, Bool.and(b2, b3), dr)) : Yes(b2)}
      +h3 = {R.and_r(b2, b3, R.and_r(b1, Bool.and(b2, b3), dr)) : Yes(b3)}
      +f1 = {Bool.not(V.tile_fac(th)) : Bool}
      +f2 = {V.tile_fac(tp) : Bool}
      +f3 = {V.tile_fac(tq) : Bool}
      +o1 = {V.leads_off(ls, ih) : Bool}
      +o2 = {V.leads_off(ls, ip) : Bool}
      +o3 = {V.leads_off(ls, iq) : Bool}
      start_dry(r, ps, M.Nominal{}, on, fs, os, us, G.zeros(fs), Bool.not(G.placed(d0)) || G.dock_short(G.site(d0), B.Luck{os, us}), k, G.goal_of(r), ih, ip, iq, th, tp, tq,
        X.trays_timed(G.has_tray(ps), G.parts(ps, 0n, r, ps, M.Nominal{}, on, os), ps, os, k, X.parts_timed(ps, 0n, r, ps, on, os, k, pr, e)),
        X.site_other(ins, ts, z, D.goal(k), io), X.cells_right(ps, 0n, r, ps, os, us, k, pr, z0), eh, ep, eq,
        R.and_l(f1, Bool.and(f2, f3), h1), R.and_l(f2, f3, R.and_r(f1, Bool.and(f2, f3), h1)), R.and_r(f2, f3, R.and_r(f1, Bool.and(f2, f3), h1)), h3,
        V.proper_app(ts, ex, G.goal_of(r), G.kinds_of(r), V.known_all(tiles, r, kn, one), V.around_fac(ins, outs, ts)),
        S.feeds_dry(fs, zo, S.feeds_off(ins, ts, z, ip, R.and_l(o2, o3, R.and_r(o1, Bool.and(o2, o3), h2))), S.feeds_off(ins, ts, z, iq, R.and_r(o2, o3, R.and_r(o1, Bool.and(o2, o3), h2))), S.feeds_off(ins, ts, z, ih, R.and_l(o1, Bool.and(o2, o3), h2))))

# A DESIGN WITH A DRY ZONE. As FloorFlood.enough, but the machines counted are
# those outside the zone.
law dry_enough:
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for +l: B.Luck
  for +k: FF.Orb
  for +s: Spots
  for +u: S.Trio
  for +one: Yes(V.one_step(L.recipe_of(q)))
  for +sg: Yes(X.single(L.recipe_of(q), k))
  for +ev: Yes(O.even(k))
  for +ck: Yes(FF.clock(k))
  for +st: Stand(places_of(d), s, u)
  for +dr: Yes(dry_of(d, s, u))
  for h: L.works(q, d, n)
  X.Fits(Rate.per_tick(L.wanted_of(q)), n, k, others_of(d, s, u))

def dry_enough(q, d, n, l, k, s, u, one, sg, ev, ck, st, dr, h):
  (+le, kp) = h
  +r = {L.recipe_of(q) : G.Recipe}
  +qs = {L.split(q, Nat.sub(n, 1n)) : L.Request}
  +s1 = {Nat.is_eq(G.goal_of(r), D.goal(k)) : Bool}
  +s2 = {X.kinds_right(G.makers_of(r), k) : Bool}
  +s3 = {Bool.not(L.is_input(r, D.goal(k))) : Bool}
  +s4 = {FF.in_time(k, 0) : Bool}
  +ni = {R.and_l(s3, s4, R.and_r(s2, Bool.and(s3, s4), R.and_r(s1, Bool.and(s2, Bool.and(s3, s4)), sg))) : Yes(s3)}
  +sm = {X.split_same(q, Nat.sub(n, 1n)) : {L.recipe_of(qs) == r : G.Recipe}}
  +kn = {(%sm : Yes(L.all_known(G.tiles_of(d), _)); X.known_of(qs, d, le)) : Yes(L.all_known(G.tiles_of(d), r))}
  +io = {X.legal_other(d, qs, D.goal(k), le, (%Equal.sym(G.Recipe, L.recipe_of(qs), r, sm) : Yes(Bool.not(L.is_input(_, D.goal(k)))); ni)) : Yes(X.ins_other(L.inlets(d), D.goal(k)))}
  Y.sums(Rate.per_tick(L.wanted_of(q)), n, L.asked(d), X.begin(q, d, l), k, G.goal_of(r), S.kinds(places_of(d)), zone_of(s, places_of(d), u), others_of(d, s, u), N.asked_slow(d, N.legal_calm(d, qs, le)), ev, ck, design_dry(r, d, l, k, s, u, one, kn, io, sg, st, dr),
    X.first(L.sure_from(~G.report, Rate.per_tick(L.wanted_of(q)), n, L.asked(d), X.begin(q, d, l)), L.Floats(G.toils_of(r), L.wanted_of(q), n, L.asked(d), L.start(G.Job{r, d, M.Float{}, l})), N.kept(q, d, n, l, kp)))
