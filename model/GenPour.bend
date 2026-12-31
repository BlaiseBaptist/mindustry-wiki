import Base
import ./AnySupply.bend as S
import ../Objective.bend as Obj
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# The law for recipes whose goal is a liquid. Written by explore/recipe/pour.py.
#
# Such a maker gives its liquid in every tick in which it works, so what is
# delivered is its ticks at full speed (GenLaw.work), under the game's floats.
# But the crafts of the melter and the spore press now and then take a tick less
# than craftTime, once in 838861 and 419430 crafts, and then give that much less
# for the same items. Counted in ticks they would fall behind without end when
# they get just what they use, so for them (no toils) the crafts are counted.
# In GenBlocks its crafts make no item: count is 0, and makes is a place of the
# recipe's list that no item ever has.
#
# What is taken for granted, besides what GenLiquids.bend says: whatever a maker
# gives runs off at once, through pipes that lead from it to the drain.
# Stricter than the game: no pipe may take both the goal and a drink. In the game a
# pipe that stays full of one refuses the other, so such a print can work there.

# ---- The drain ----

# An item print without outlets, its pipes, and where the goal leaves.
type Well is Data:
  Well{wet: W.Wet, drain: P.Outlet}

def wet_of(w: Well) -> W.Wet:
  match w:
    case Well{x, d}:
      x

def dry_of(w: Well) -> G.Design:
  W.dry_of(wet_of(w))

# One of the jets goes to that place.
def hits(js: +List<W.Jet>, +x: Nat, +y: Nat) -> Bool:
  match js:
    case Nil{}:
      False{}
    case Con{W.Jet{u, v, dir, by}, r}:
      (Bool.not(W.spans(by)) && (Nat.is_eq(u, x) && Nat.is_eq(v, y))) || hits(r, x, y)

# One of the jets gets into the pipe p.
def filled(js: +List<W.Jet>, +p: W.Pipes) -> Bool:
  match js:
    case Nil{}:
      False{}
    case Con{W.Jet{+x, +y, +dir, +by}, r}:
      (W.on(W.foot(p), x, y) && W.lets_in(p, dir, by)) || filled(r, p)

# Where the drain leads.
def beyond(d: P.Outlet) -> W.Jet:
  match d:
    case P.Outlet{x, y, dir}:
      W.ahead(1n+x, 1n+y, dir, W.ByConduit{})

# The pipe at the drain gives outwards, and is reached.
def gives_out(f: W.Found, out: W.Jet, +js: +List<W.Jet>) -> Bool:
  match f out:
    case W.Nothing{} _:
      False{}
    case W.Here{i, +p} W.Jet{+x, +y, dir, by}:
      hits(W.mouths(p), x, y) && filled(js, p)

# What a maker gives, to all the tiles beside it.
def poured(t: G.Tile, +ps: +List<W.Pipes>) -> +List<W.Jet>:
  match t:
    case G.Tile{+b, x, y, rot, item, to, links}:
      W.flood(Nat.mul(2n, W.fuel_for(Nat.add(G.size(b), List.length(&2, W.Pipes, ps)))), W.Wash{W.around(G.size(b), 1n+x, 1n+y, G.size(b)), Nil{}}, ps, Nil{})

# No open conduit pours onto the ground, but at the drain it may leave the print.
def tight(js: +List<W.Jet>, +solid: +List<G.Tile>, +out: W.Jet) -> Bool:
  match js out:
    case Nil{} _:
      True{}
    case Con{W.Jet{+x, +y, dir, by}, r} W.Jet{+u, +v, +od, +ob}:
      (Bool.not(W.leaks(by)) || (W.any_on(solid, x, y) || (Nat.is_eq(x, u) && Nat.is_eq(y, v)))) && tight(r, solid, W.Jet{u, v, od, ob})

# All that the sources reach.
def drink_jets(ss: +List<W.Source>, +ps: +List<W.Pipes>) -> +List<W.Jet>:
  match ss:
    case Nil{}:
      Nil{}
    case Con{s, r}:
      List.append(&2, W.Jet, W.jets(ps, s), drink_jets(r, ps))

def crosses(p: W.Pipes) -> Bool:
  match p:
    case W.Laid{k, x, y, rot, to}:
      W.is_cross(k)

# No pipe takes both what is made and what is drunk. A junction may: it carries
# two flows crosswise, and two in one direction would come from one pipe.
def unmixed(qs: +List<W.Pipes>, +js: +List<W.Jet>, +wet: +List<W.Jet>) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+p, r}:
      (crosses(p) || Bool.not(filled(js, p) && filled(wet, p))) && unmixed(r, js, wet)

def runs_off(+js: +List<W.Jet>, +wet: +List<W.Jet>, +ps: +List<W.Pipes>, +solid: +List<G.Tile>, +d: P.Outlet, at: W.Found) -> Bool:
  gives_out(at, beyond(d), js) && (tight(js, solid, beyond(d)) && unmixed(ps, js, wet))

def is_maker(b: G.Block) -> Bool:
  match b:
    case G.Factory{k}:
      True{}
    case o:
      False{}

# From every maker the liquid gets to the drain.
def all_drained(ts: +List<G.Tile>, +wet: +List<W.Jet>, +ps: +List<W.Pipes>, +solid: +List<G.Tile>, +d: P.Outlet, +at: W.Found) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{G.Tile{+b, +x, +y, +rot, +item, +to, +links}, r}:
      (Bool.not(is_maker(b)) || runs_off(poured(G.Tile{b, x, y, rot, item, to, links}, ps), wet, ps, solid, d, at)) && all_drained(r, wet, ps, solid, d, at)

def drained(w: Well) -> Bool:
  match w:
    case Well{W.Wet{+dry, +ps, +ss}, P.Outlet{+x, +y, +dir}}:
      B.looks_out(W.box(W.Wet{dry, ps, ss}), x, y, dir) &&
        all_drained(G.tiles_of(dry), drink_jets(ss, ps), ps, List.append(&2, G.Tile, W.feet(ps), G.tiles_of(dry)), P.Outlet{x, y, dir}, W.pipe_at(ps, 0n, 1n+x, 1n+y))

# ---- The law for the item print ----

# GenLaw.ports_ok, but no item leaves.
def ports_ok(d: G.Design, +q: L.Request) -> Bool:
  match d:
    case G.Design{G.Layout{w, h, +tiles}, +ins, +outs, +grid}:
      +b = L.bounds(tiles)
      B.box_ok(b) && (Nat.is_lt(0n, L.makers(tiles)) && (Bool.not(B.some_outlet(outs)) &&
        (L.inlets_ok(ins, L.recipe_of(q), tiles, b) && (L.outlets_ok(outs, tiles, b) &&
        ((B.some_link(grid) || Bool.not(L.needs_power(tiles))) && (P.distinct(grid) && L.all_nodes(grid, tiles)))))))

def legal(+d: G.Design, +q: L.Request) -> Bool:
  (L.all_known(G.tiles_of(d), L.recipe_of(q)) && G.placed(d)) &&
    (ports_ok(d, q) && L.supplied_ok(G.kinds_of(L.recipe_of(q)), 0n, L.inlets(d), q))

# How many makers named by the gauge finish a craft in the coming tick: their
# progress falls.
def finished(xs: +List<L.Turn>, ys: +List<L.Turn>, +name: Nat) -> Nat:
  match xs ys:
    case Con{L.Turn{k, p}, r} Con{L.Turn{k2, p2}, s}:
      Nat.add(M.ones(Nat.is_eq(G.name_of(k), name) && U32.is_lt(p2, p)), finished(r, s, name))
    case _ _:
      0n

# After a fault nothing counts.
def done(a: G.State, b: G.State, +name: Nat) -> Nat:
  match a b:
    case G.State{xs, o1, l1, c1, w1, f1} G.State{ys, o2, l2, c2, w2, f2}:
      M.deliver(f2, finished(L.turns(xs), L.turns(ys), name))

def crafts(+x: G.Live) -> Nat:
  done(L.live_state(x), L.live_state(G.step(x)), L.gauge_of(x))

def name_in(ks: +List<G.Maker>) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{k, r}:
      G.name_of(k)

def first_need(ks: +List<G.Maker>) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{k, r}:
      G.nth0(G.needs_of(k), 0n)

# Crafts for one unit of the goal: what it uses of the first item, by what a
# craft takes of it. For recipes with one maker.
def crafts_for(+r: G.Recipe) -> R.Rate:
  L.times(R.Rate{1n, A.pred(first_need(G.makers_of(r)))}, S.nth_rate(G.uses_of(r), 0n))

def flow_by(ts: +List<G.Toil>, +r: G.Recipe, +w: R.Rate, +n: Nat, +gs: +List<R.Rate>, +y: G.Live) -> Type:
  match ts:
    case Nil{}:
      L.sure_from(~(z => crafts(z)), R.per_tick(L.times(crafts_for(r), w)), n, gs, G.aim(name_in(G.makers_of(r)), y))
    case Con{+t, +rest}:
      L.Works(t <> rest, w, n, gs, y)

# The makers work as many ticks as w of the goal takes, in units a second (the
# toils say how many ticks one unit takes), or finish as many crafts.
def Flows(+r: G.Recipe, +w: R.Rate, +n: Nat, +gs: +List<R.Rate>, +y: G.Live) -> Type:
  flow_by(G.toils_of(r), r, w, n, gs, y)

def shared_flow(ts: +List<G.Toil>, +r: G.Recipe, +w: R.Rate, +j: Nat, +gs: +List<R.Rate>, +y: G.Live, h: flow_by(ts, r, M.share(w, j), 1n, gs, y)) -> flow_by(ts, r, w, 1n+j, gs, y):
  match ts:
    case Nil{}:
      +u = {crafts_for(r) : R.Rate}
      +x = {G.aim(name_in(G.makers_of(r)), y) : G.Live}
      C.shared_sure(~(z => crafts(z)), L.times(u, w), j, gs, x, (%C.times_share(u, w, j) : L.sure_from(~(z => crafts(z)), R.per_tick(_), 1n, gs, x); h))
    case Con{+t, +rest}:
      C.shared_works(t <> rest, w, j, gs, y, h)

def holds(+q: L.Request, +n: Nat, +d: G.Design, +gs: +List<R.Rate>, +l: B.Luck) -> Type:
  Flows(L.recipe_of(q), L.wanted_of(q), n, gs, L.start(G.Job{L.recipe_of(q), d, M.Float{}, l}))

def keeps_any(+q: L.Request, +d: G.Design, +n: Nat) -> Type:
  @rs:+List<R.Rate> -> @gs:+List<R.Rate> ->
    M.Yes(L.offers(d, rs, L.split(q, Nat.sub(n, 1n)))) -> M.Yes(L.offers(d, gs, L.split(q, Nat.sub(n, 1n)))) ->
    M.Yes(L.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))) -> @l:B.Luck ->
      holds(q, n, L.supplied(d, rs), L.asked(L.supplied(d, gs)), l)

# ---- The law ----

def plumbed(+o: W.Order, +w: Well, +n: Nat) -> Bool:
  W.plumbed(o, wet_of(w), n) && (drained(w) && R.is_le(M.share(L.wanted_of(W.request_of(o)), Nat.sub(n, 1n)), W.most()))

# n copies of w keep the order o, whose wanted is in units of the liquid a second.
def works(+o: W.Order, +w: Well, +n: Nat) -> Type:
  M.Yes(plumbed(o, w, n)) & (M.Yes(legal(dry_of(w), L.split(W.request_of(o), Nat.sub(n, 1n)))) & keeps_any(W.request_of(o), dry_of(w), n))

# ---- What a session proves about its print ----

# As GenUp.AnyUp: the makers' work at every rate r up to top.
def AnyPour(+rec: G.Recipe, +p: Up.Print, +top: R.Rate) -> Type:
  @+r:R.Rate -> @+some:Up.positive(r) -> @+le:R.Le(r, top) ->
    @+rs:+List<R.Rate> -> @+h:Up.Enough(L.inlets(Up.base_of(p)), rs, rec, r, G.tiles_of(Up.base_of(p))) ->
    @+gs:+List<R.Rate> -> @+g:Up.Enough(L.inlets(Up.base_of(p)), gs, rec, r, G.tiles_of(Up.base_of(p))) ->
    @+fit:M.Yes(L.suits(L.inlets(L.supplied(Up.base_of(p), rs)), L.inlets(L.supplied(Up.base_of(p), gs)))) -> @+l:B.Luck ->
      Flows(rec, r, 1n, L.asked(L.supplied(Up.base_of(p), gs)), Up.begin(rec, p, rs, M.Float{}, l))

# As GenCopies.Core, with no item outlet.
def Core(+rec: G.Recipe, +p: Up.Print, +top: R.Rate) -> Data:
  M.Both(M.Yes(L.all_known(G.tiles_of(Up.base_of(p)), rec)), M.Both(M.Yes(ports_ok(C.made(rec, p, top), Up.asks(rec, top))),
    M.Both(M.Yes(C.each_once(G.kinds_of(rec), 0n, L.inlets(Up.base_of(p)), rec)), M.Yes(C.lone(L.inlets(Up.base_of(p)))))))

# ---- Copies, as in GenCopies ----

def legal_copies(+rec: G.Recipe, p: Up.Print, +top: R.Rate, core: Core(rec, p, top), still: C.Placed(rec, p), +w: R.Rate, +bs: +List<R.Rate>, +k: Nat,
  +want: Up.positive(w), +fit: C.Fits(L.Request{rec, w, bs}), +le: R.Le(M.share(w, k), top)) ->
    M.Yes(legal(C.made(rec, p, M.share(w, k)), L.split(L.Request{rec, w, bs}, k))):
  match p:
    case Up.Print{area, cost, G.Design{G.Layout{+wd, +ht, +tiles}, +ins, +outs, +grid}}:
      (+known, c1) = core
      (+ports, c2) = c1
      (+once, one) = c2
      +r = {M.share(w, k) : R.Rate}
      +b = {L.bounds(tiles) : B.Bounds}
      +q = {L.split(L.Request{rec, w, bs}, k) : L.Request}
      +fr = {L.refit(ins, C.uses_at(ins, rec, r)) : +List<G.Inlet>}
      +ft = {L.refit(ins, C.uses_at(ins, rec, top)) : +List<G.Inlet>}
      +d = {G.Design{G.Layout{wd, ht, tiles}, fr, outs, grid} : G.Design}
      +a1 = {B.box_ok(b) : Bool}
      +a2 = {Nat.is_lt(0n, L.makers(tiles)) : Bool}
      +a3 = {Bool.not(B.some_outlet(outs)) : Bool}
      +a4 = {L.inlets_ok(ft, rec, tiles, b) : Bool}
      +n4 = {L.inlets_ok(fr, rec, tiles, b) : Bool}
      +a5 = {L.outlets_ok(outs, tiles, b) && ((B.some_link(grid) || Bool.not(L.needs_power(tiles))) && (P.distinct(grid) && L.all_nodes(grid, tiles))) : Bool}
      +h1 = {M.right(a1, a2 && (a3 && (a4 && a5)), ports) : M.Yes(a2 && (a3 && (a4 && a5)))}
      +h2 = {M.right(a2, a3 && (a4 && a5), h1) : M.Yes(a3 && (a4 && a5))}
      +h3 = {M.right(a3, a4 && a5, h2) : M.Yes(a4 && a5)}
      +pk = {M.joined(a1, a2 && (a3 && (n4 && a5)), M.left(a1, a2 && (a3 && (a4 && a5)), ports),
        M.joined(a2, a3 && (n4 && a5), M.left(a2, a3 && (a4 && a5), h1),
          M.joined(a3, n4 && a5, M.left(a3, a4 && a5, h2),
            M.joined(n4, a5, C.inlets_lower(ins, rec, tiles, b, r, top, le, M.left(a4, a5, h3)), M.right(a4, a5, h3))))) : M.Yes(ports_ok(d, q))}
      M.joined(L.all_known(tiles, rec) && G.placed(d), ports_ok(d, q) && L.supplied_ok(G.kinds_of(rec), 0n, fr, q),
        M.joined(L.all_known(tiles, rec), G.placed(d), known, still(r)),
        M.joined(ports_ok(d, q), L.supplied_ok(G.kinds_of(rec), 0n, fr, q), pk,
          C.supplies(G.kinds_of(rec), 0n, ins, rec, w, bs, k, want, once, fit)))

def offered(+rec: G.Recipe, p: Up.Print, +top: R.Rate, core: Core(rec, p, top), +r: R.Rate, +bs: +List<R.Rate>, +le: R.Le(r, top), +rs: +List<R.Rate>,
  +ok: M.Yes(L.offers(C.made(rec, p, r), rs, L.Request{rec, r, bs}))) ->
    M.Both({L.supplied(C.made(rec, p, r), rs) == L.supplied(Up.base_of(p), C.complete(L.inlets(Up.base_of(p)), rs, rec, r)) : G.Design},
      Up.Enough(L.inlets(Up.base_of(p)), C.complete(L.inlets(Up.base_of(p)), rs, rec, r), rec, r, G.tiles_of(Up.base_of(p)))):
  match p:
    case Up.Print{area, cost, G.Design{G.Layout{+wd, +ht, +tiles}, +ins, +outs, +grid}}:
      (+known, c1) = core
      (+ports, c2) = c1
      (+once, one) = c2
      +b = {L.bounds(tiles) : B.Bounds}
      +a1 = {B.box_ok(b) : Bool}
      +a2 = {Nat.is_lt(0n, L.makers(tiles)) : Bool}
      +a3 = {Bool.not(B.some_outlet(outs)) : Bool}
      +a4 = {L.inlets_ok(L.refit(ins, C.uses_at(ins, rec, top)), rec, tiles, b) : Bool}
      +a5 = {L.outlets_ok(outs, tiles, b) && ((B.some_link(grid) || Bool.not(L.needs_power(tiles))) && (P.distinct(grid) && L.all_nodes(grid, tiles))) : Bool}
      +io = {M.left(a4, a5, M.right(a3, a4 && a5, M.right(a2, a3 && (a4 && a5), M.right(a1, a2 && (a3 && (a4 && a5)), ports)))) : M.Yes(a4)}
      (Equal.cong(+List<G.Inlet>, G.Design, z => G.Design{G.Layout{wd, ht, tiles}, z, outs, grid}, L.refit(L.refit(ins, C.uses_at(ins, rec, r)), rs),
          L.refit(ins, C.complete(ins, rs, rec, r)), C.twice(ins, rs, rec, r)),
        C.full_all(ins, rs, Nil{}, rec, r, tiles, bs, one, C.clear_nil(ins), C.inlets_carry(ins, rec, tiles, b, r, C.inlets_lower(ins, rec, tiles, b, r, top, le, io)), ok))

def keeps_go(+rec: G.Recipe, +p: Up.Print, +top: R.Rate, claim: AnyPour(rec, p, top), +r: R.Rate, +some: Up.positive(r), +le: R.Le(r, top),
  +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck,
  a: M.Both({L.supplied(C.made(rec, p, r), rs) == L.supplied(Up.base_of(p), C.complete(L.inlets(Up.base_of(p)), rs, rec, r)) : G.Design},
    Up.Enough(L.inlets(Up.base_of(p)), C.complete(L.inlets(Up.base_of(p)), rs, rec, r), rec, r, G.tiles_of(Up.base_of(p)))),
  b: M.Both({L.supplied(C.made(rec, p, r), gs) == L.supplied(Up.base_of(p), C.complete(L.inlets(Up.base_of(p)), gs, rec, r)) : G.Design},
    Up.Enough(L.inlets(Up.base_of(p)), C.complete(L.inlets(Up.base_of(p)), gs, rec, r), rec, r, G.tiles_of(Up.base_of(p)))),
  +su: M.Yes(L.suits(L.inlets(L.supplied(C.made(rec, p, r), rs)), L.inlets(L.supplied(C.made(rec, p, r), gs))))) ->
    Flows(rec, r, 1n, L.asked(L.supplied(C.made(rec, p, r), gs)), L.start(G.Job{rec, L.supplied(C.made(rec, p, r), rs), M.Float{}, l})):
  (+e, +en) = a
  (+f, +gn) = b
  +cs = {C.complete(L.inlets(Up.base_of(p)), rs, rec, r) : +List<R.Rate>}
  +ds = {C.complete(L.inlets(Up.base_of(p)), gs, rec, r) : +List<R.Rate>}
  +dr = {L.supplied(C.made(rec, p, r), rs) : G.Design}
  +dg = {L.supplied(C.made(rec, p, r), gs) : G.Design}
  +br = {L.supplied(Up.base_of(p), cs) : G.Design}
  +bg = {L.supplied(Up.base_of(p), ds) : G.Design}
  %Equal.sym(G.Design, dr, br, e) : Flows(rec, r, 1n, L.asked(dg), L.start(G.Job{rec, _, M.Float{}, l}))
  %Equal.sym(G.Design, dg, bg, f) : Flows(rec, r, 1n, L.asked(_), Up.begin(rec, p, cs, M.Float{}, l))
  claim(r, some, le, cs, en, ds, gn, (%e : M.Yes(L.suits(L.inlets(_), L.inlets(bg))); %f : M.Yes(L.suits(L.inlets(dr), L.inlets(_))); su), l)

def keeps_copies(+rec: G.Recipe, +p: Up.Print, +top: R.Rate, +core: Core(rec, p, top), claim: AnyPour(rec, p, top), +w: R.Rate, +bs: +List<R.Rate>,
  +j: Nat, +want: Up.positive(w), +le: R.Le(M.share(w, j), top)) ->
    @rs:+List<R.Rate> -> @gs:+List<R.Rate> ->
      M.Yes(L.offers(C.made(rec, p, M.share(w, j)), rs, L.split(L.Request{rec, w, bs}, j))) -> M.Yes(L.offers(C.made(rec, p, M.share(w, j)), gs, L.split(L.Request{rec, w, bs}, j))) ->
      M.Yes(L.suits(L.inlets(L.supplied(C.made(rec, p, M.share(w, j)), rs)), L.inlets(L.supplied(C.made(rec, p, M.share(w, j)), gs)))) -> @l:B.Luck ->
        holds(L.Request{rec, w, bs}, 1n+j, L.supplied(C.made(rec, p, M.share(w, j)), rs), L.asked(L.supplied(C.made(rec, p, M.share(w, j)), gs)), l):
  +r = {M.share(w, j) : R.Rate}
  +rs => +gs => +oa => +ob => +su => +l =>
    shared_flow(G.toils_of(rec), rec, w, j, L.asked(L.supplied(C.made(rec, p, r), gs)), L.start(G.Job{rec, L.supplied(C.made(rec, p, r), rs), M.Float{}, l}),
      keeps_go(rec, p, top, claim, r, C.shared_pos(w, j, want), le, rs, gs, l,
        offered(rec, p, top, core, r, L.shares(bs, j), le, rs, oa), offered(rec, p, top, core, r, L.shares(bs, j), le, gs, ob), su))

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- A print for a request ----

type Print is Data:
  Print{wet: Wet.Print, drain: P.Outlet}

def wet_print(p: Print) -> Wet.Print:
  match p:
    case Print{w, d}:
      w

def dry_print(p: Print) -> Up.Print:
  Wet.dry_print(wet_print(p))

def made(+rec: G.Recipe, +ds: +List<W.Drink>, p: Print, +r: R.Rate) -> Well:
  match p:
    case Print{w, d}:
      Well{Wet.made(rec, ds, w, r), d}

def design_of(o: W.Order, p: Print, +n: Nat) -> Well:
  match o:
    case W.Order{L.Request{+rec, w, bs}, +ds, there}:
      made(rec, ds, p, M.share(w, Nat.sub(n, 1n)))

# The pipes are in order at every rate: r => {==}.
def Laid(+rec: G.Recipe, +ds: +List<W.Drink>, +p: Print) -> Type:
  @+r:R.Rate -> M.Yes(W.laid(ds, wet_of(made(rec, ds, p, r))) && drained(made(rec, ds, p, r)))

def pipes_ok(+rec: G.Recipe, +ds: +List<W.Drink>, +d: Up.Print, +ps: +List<W.Pipes>, +ss: +List<W.Source>, +dr: P.Outlet, +w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>,
  +top: R.Rate, +k: Nat, +laid: M.Yes(W.laid(ds, wet_of(made(rec, ds, Print{Wet.Print{d, ps, ss}, dr}, M.share(w, k)))) && drained(made(rec, ds, Print{Wet.Print{d, ps, ss}, dr}, M.share(w, k)))),
  +le: R.Le(M.share(w, k), top), +water: Wet.fits(ds, ss, there, w, top), +small: R.Le(top, W.most())) ->
    M.Yes((W.laid(ds, W.Wet{C.made(rec, d, M.share(w, k)), ps, Wet.drawn(ds, ss, M.share(w, k))}) && W.enough(ds, Wet.drawn(ds, ss, M.share(w, k)), there, M.share(w, k), k)) &&
      (drained(made(rec, ds, Print{Wet.Print{d, ps, ss}, dr}, M.share(w, k))) && R.is_le(M.share(w, k), W.most()))):
  +x = {W.Wet{C.made(rec, d, M.share(w, k)), ps, Wet.drawn(ds, ss, M.share(w, k))} : W.Wet}
  +a = {W.laid(ds, x) : Bool}
  +e = {W.enough(ds, Wet.drawn(ds, ss, M.share(w, k)), there, M.share(w, k), k) : Bool}
  +g = {drained(Well{x, dr}) : Bool}
  M.joined(a && e, g && R.is_le(M.share(w, k), W.most()), M.joined(a, e, M.left(a, g, laid), Wet.supply(ds, ss, there, w, top, k, le, water)),
    M.joined(g, R.is_le(M.share(w, k), W.most()), M.right(a, g, laid), R.trans(M.share(w, k), top, W.most(), le, small)))

def items_ok(+rec: G.Recipe, +p: Up.Print, +top: R.Rate, +core: Core(rec, p, top), still: C.Placed(rec, p), claim: AnyPour(rec, p, top), +w: R.Rate, +bs: +List<R.Rate>, +j: Nat,
  +want: Up.positive(w), +fit: C.Fits(L.Request{rec, w, bs}), +le: R.Le(M.share(w, j), top)) ->
    M.Yes(legal(C.made(rec, p, M.share(w, Nat.sub(1n+j, 1n))), L.split(L.Request{rec, w, bs}, Nat.sub(1n+j, 1n)))) & keeps_any(L.Request{rec, w, bs}, C.made(rec, p, M.share(w, Nat.sub(1n+j, 1n))), 1n+j):
  +q = {L.Request{rec, w, bs} : L.Request}
  %C.pred_of(j) : M.Yes(legal(C.made(rec, p, M.share(w, _)), L.split(q, _))) &
    (@rs:+List<R.Rate> -> @gs:+List<R.Rate> -> M.Yes(L.offers(C.made(rec, p, M.share(w, _)), rs, L.split(q, _))) -> M.Yes(L.offers(C.made(rec, p, M.share(w, _)), gs, L.split(q, _))) ->
      M.Yes(L.suits(L.inlets(L.supplied(C.made(rec, p, M.share(w, _)), rs)), L.inlets(L.supplied(C.made(rec, p, M.share(w, _)), gs)))) -> @l:B.Luck ->
        holds(q, 1n+j, L.supplied(C.made(rec, p, M.share(w, _)), rs), L.asked(L.supplied(C.made(rec, p, M.share(w, _)), gs)), l))
  (legal_copies(rec, p, top, core, still, w, bs, j, want, fit, le), keeps_copies(rec, p, top, core, claim, w, bs, j, want, le))

# Enough copies of a print whose makers keep up meet the law. small: a copy makes
# no more at top than one outside conduit takes.
law copies_work:
  for +p: Print
  for +top: R.Rate
  for o: W.Order
  for +core: Core(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for still: C.Placed(L.recipe_of(W.request_of(o)), dry_print(p))
  for laid: Laid(L.recipe_of(W.request_of(o)), W.drinks_of(o), p)
  for claim: AnyPour(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for n: Nat
  for +want: Up.positive(L.wanted_of(W.request_of(o)))
  for +fit: C.Fits(W.request_of(o))
  for +water: Wet.Water(o, wet_print(p), top)
  for +small: R.Le(top, W.most())
  for +enough: C.Shared(W.request_of(o), n, top)
  works(o, design_of(o, p, n), n)

def copies_work(p, top, o, core, still, laid, claim, n, want, fit, water, small, enough):
  match p:
    case Print{Wet.Print{+d, +ps, +ss}, +dr}:
      match o:
        case W.Order{L.Request{+rec, +w, +bs}, +ds, +there}:
          match n:
            case 0n:
              Empty.absurd(works(W.Order{L.Request{rec, w, bs}, ds, there}, design_of(W.Order{L.Request{rec, w, bs}, ds, there}, Print{Wet.Print{d, ps, ss}, dr}, 0n), 0n),
                C.no_copy(w, top, want, enough))
            case 1n++j:
              +k = {Nat.sub(1n+j, 1n) : Nat}
              (pipes_ok(rec, ds, d, ps, ss, dr, w, bs, there, top, k, laid(M.share(w, k)), (%C.pred_of(j) : R.Le(M.share(w, _), top); C.share_top(w, top, j, enough)), water, small),
                items_ok(rec, d, top, core, still, claim, w, bs, j, want, fit, C.share_top(w, top, j, enough)))

# ---- Nothing scores lower ----

def area(w: Well) -> Nat:
  Wet.area(wet_of(w))

def cost(w: Well) -> Nat:
  Wet.cost(wet_of(w))

def Floor(+o: W.Order, +p: F.Plan) -> Type:
  @+e:Well -> @+c:Nat -> Yes(Nat.is_lt(0n, c)) -> works(o, e, c) -> F.Beats(p, F.Plan{area(e), c})

# As GenBest.Size. one: what a maker gives a second.
def Size(+r: G.Recipe, +ds: +List<W.Drink>, +one: R.Rate, limit: Nat -> Nat) -> Type:
  @+w:R.Rate -> @+bs:+List<R.Rate> -> @+there:+List<R.Rate> -> @+d:Well -> @+n:Nat -> Up.positive(w) -> Yes(Nat.is_lt(0n, n)) ->
    works(W.Order{L.Request{r, w, bs}, ds, there}, d, n) -> Yes(Nat.is_le(limit(Best.makers_for(M.share(w, Nat.sub(n, 1n)), one)), area(d)))

def floor_go(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))), +r: G.Recipe, +ds: +List<W.Drink>, +one: R.Rate, +w: R.Rate,
  +bs: +List<R.Rate>, +there: +List<R.Rate>, size: Size(r, ds, one, limit), +some: Up.positive(one), +want: Up.positive(w), +d: Well, c: Nat, pc: Yes(Nat.is_lt(0n, c)),
  h: works(W.Order{L.Request{r, w, bs}, ds, there}, d, c)) -> F.Beats(F.lowest(~limit, Best.makers_for(w, one)), F.Plan{area(d), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.lowest(~limit, Best.makers_for(w, one)), F.Plan{area(d), 0n}), A.false_true(pc))
    case 1n++k:
      +K = {Best.makers_for(w, one) : Nat}
      F.beats_trans(F.lowest(~limit, K), F.Plan{limit(F.ceil(K, k)), 1n+k}, F.Plan{area(d), 1n+k},
        F.lowest_holds(~limit, ~least, K, k, Best.some_maker(w, one, want)),
        F.bigger(limit(F.ceil(K, k)), area(d), 1n+k,
          (%Best.share_makers(w, one, k, some) : Yes(Nat.is_le(limit(_), area(d)))
            %F.less_one(k) : Yes(Nat.is_le(limit(Best.makers_for(M.share(w, _), one)), area(d)))
            size(w, bs, there, d, 1n+k, want, {==}, h))))

law floor:
  for ~limit: Nat -> Nat
  for ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m)))
  for +one: R.Rate
  for +some: Up.positive(one)
  for o: W.Order
  for want: Up.positive(L.wanted_of(W.request_of(o)))
  for size: Size(L.recipe_of(W.request_of(o)), W.drinks_of(o), one, limit)
  Floor(o, F.lowest(~limit, Best.makers_for(L.wanted_of(W.request_of(o)), one)))

def floor(limit, least, one, some, o, want, size):
  match o:
    case W.Order{L.Request{+r, +w, +bs}, +ds, +there}:
      +yes = {want : Up.positive(w)}
      e => c => pc => h => floor_go(~limit, ~least, r, ds, one, w, bs, there, size, some, yes, e, c, pc, h)

# ---- The best answer ----

def Best(+o: W.Order, +w: Well, +n: Nat) -> Type:
  M.Yes(Nat.is_lt(0n, n)) & (works(o, w, n) & Floor(o, F.Plan{area(w), n}))

def print_area(+p: Print) -> Nat:
  Wet.print_area(wet_print(p))

def order_area(o: W.Order, p: Print, +n: Nat) -> {area(design_of(o, p, n)) == print_area(p) : Nat}:
  match o p:
    case W.Order{L.Request{+rec, +w, bs}, +ds, there} Print{+x, d}:
      Wet.made_area(rec, ds, x, M.share(w, Nat.sub(n, 1n)))

def lower_floor(+o: W.Order, +p: F.Plan, +low: F.Plan, +h: Yes(F.wins(p, low)), f: Floor(o, low)) -> Floor(o, p):
  e => c => pc => w => F.beats_trans(p, low, F.Plan{area(e), c}, F.wins_true(p, low, h), f(e, c, pc, w))

law best_print:
  for +p: Print
  for +top: R.Rate
  for +o: W.Order
  for +core: Core(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for still: C.Placed(L.recipe_of(W.request_of(o)), dry_print(p))
  for laid: Laid(L.recipe_of(W.request_of(o)), W.drinks_of(o), p)
  for claim: AnyPour(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for +n: Nat
  for +want: Up.positive(L.wanted_of(W.request_of(o)))
  for +fit: C.Fits(W.request_of(o))
  for +water: Wet.Water(o, wet_print(p), top)
  for +small: R.Le(top, W.most())
  for +enough: C.Shared(W.request_of(o), n, top)
  for +limit: F.Plan
  for +low: Yes(F.wins(F.Plan{print_area(p), n}, limit))
  for floor: Floor(o, limit)
  Best(o, design_of(o, p, n), n)

def best_print(p, top, o, core, still, laid, claim, n, want, fit, water, small, enough, limit, low, floor):
  (Best.copies_pos(n, L.wanted_of(W.request_of(o)), top, want, enough), (copies_work(p, top, o, core, still, laid, claim, n, want, fit, water, small, enough),
    %Equal.sym(Nat, area(design_of(o, p, n)), print_area(p), order_area(o, p, n)) : Floor(o, F.Plan{_, n})
    lower_floor(o, F.Plan{print_area(p), n}, limit, low, floor)))

# ---- Cost ----

def Cheapest(+q: W.Order, +a: Nat, +n: Nat, +c: Nat) -> Type:
  @+e:Well -> works(q, e, n) -> {area(e) == a : Nat} -> Yes(Nat.is_le(c, cost(e)))

def cost_go(+q: W.Order, +a: Nat, +n: Nat, +c: Nat, +e: Well, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), cheap: Cheapest(q, a, n, c),
  w: works(q, e, k), h: F.Beats(F.Plan{a, n}, F.Plan{area(e), k})) ->
    Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))):
  match h:
    case Inl{lt}:
      Inl{lt}
    case Inr{(+eq, few)}:
      match few:
        case Inl{lt}:
          Inr{(eq, Inl{lt})}
        case Inr{(+same, z)}:
          +ea = {F.same_area(a, area(e), n, pn, (%Equal.sym(Nat, n, k, same) : {Obj.weight(a, n, _) == Obj.weight(area(e), _, n) : Nat}; eq)) : {a == area(e) : Nat}}
          Inr{(eq, Inr{(same,
            (%same : Yes(Nat.is_le(Nat.mul(n, c), Nat.mul(_, cost(e))))
             A.mul_le_mul_l(n, c, cost(e),
               cheap(e, (%Equal.sym(Nat, n, k, same) : works(q, e, _); w), Equal.sym(Nat, a, area(e), ea)))))})}

def cost_if(b: Bool, +q: W.Order, +a: Nat, +n: Nat, +c: Nat, +e: Well, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), +pk: Yes(Nat.is_lt(0n, k)),
  cheap: Cheapest(q, a, n, c), floor: Floor(q, F.Plan{a, n}), w: works(q, e, k), +t: {F.wins(F.Plan{a, n}, F.Plan{area(e), k}) == b : Bool}) ->
    Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))):
  match b:
    case True{}:
      cost_go(q, a, n, c, e, k, pn, cheap, w, F.wins_true(F.Plan{a, n}, F.Plan{area(e), k}, t))
    case False{}:
      Empty.absurd(Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))),
        F.second(F.Beats(F.Plan{area(e), k}, F.Plan{a, n}), F.Beats(F.Plan{a, n}, F.Plan{area(e), k}) -> Empty,
          F.wins_false(F.Plan{a, n}, F.Plan{area(e), k}, t))(floor(e, k, pk, w)))

# The whole order: score, then copies, then total cost.
def Least(+q: W.Order, +d: Well, +n: Nat) -> Type:
  @+e:Well -> @+k:Nat -> @+pk:Yes(Nat.is_lt(0n, k)) -> works(q, e, k) ->
    Obj.no_worse(area(d), n, Nat.mul(n, cost(d)), area(e), k, Nat.mul(k, cost(e)))

law best_cost:
  for +q: W.Order
  for +d: Well
  for +n: Nat
  for +pn: Yes(Nat.is_lt(0n, n))
  for floor: Floor(q, F.Plan{area(d), n})
  for cheap: Cheapest(q, area(d), n, cost(d))
  Least(q, d, n)

def best_cost(q, d, n, pn, floor, cheap):
  e => k => +pk => w =>
    +e2 = e
    +k2 = k
    cost_if(F.wins(F.Plan{area(d), n}, F.Plan{area(e2), k2}), q, area(d), n, cost(d), e2, k2, pn, pk, cheap, floor, w, {==})
