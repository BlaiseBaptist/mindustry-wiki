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
