import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenLiquids.bend as W
import ./KilnSize.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./RandBlocks.bend as X
import ./RandLaw.bend as L
import ./RandQuiet.bend as Q
import ./RandRecipes.bend as Rs
import ./Rate.bend as R

# HOW MANY MACHINES A PRINT NEEDS. A machine does one tick of work a tick, so n copies of a print
# with m separators do n times m at most (law needs). It holds for every print that serves a
# request, whatever the draws are to be sorted by.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- A day's work ----

def one_if(outs: +List<Nat>) -> Nat:
  match outs:
    case Nil{}:
      0n
    case Con{x, r}:
      1n

# How many places draw.
def active(ds: +List<+List<Nat>>) -> Nat:
  match ds:
    case Nil{}:
      0n
    case Con{o, r}:
      Nat.add(one_if(o), active(r))

def ones_le(b: Bool) -> Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def le_more(+a: Nat, +b: Nat, +c: Nat, h: Le(a, b)) -> Le(a, Nat.add(c, b)):
  A.le_trans(a, b, Nat.add(c, b), h, A.le_add_l(c, b))

def busy_nil(items: +List<Maybe<&2, Nat>>, ys: +List<G.Cell>) -> {L.busy(items, Nil{}, ys) == 0n : Nat}:
  match items:
    case Nil{}:
      {==}
    case Con{None{}, r}:
      {==}
    case Con{Some{i}, r}:
      {==}

def busy_end(items: +List<Maybe<&2, Nat>>, x: G.Cell, xs: +List<G.Cell>) -> {L.busy(items, x <> xs, Nil{}) == 0n : Nat}:
  match items x:
    case Nil{} x:
      {==}
    case Con{None{}, r} x:
      {==}
    case Con{Some{i}, r} G.Belt{p0, p1, p2}:
      {==}
    case Con{Some{i}, r} G.Craft{p0, p1, p2, p3}:
      {==}
    case Con{Some{i}, r} G.Held{p0, p1, p2, p3, p4}:
      {==}
    case Con{Some{i}, r} G.Lanes{p0, p1, p2, p3, p4}:
      {==}
    case Con{Some{i}, r} G.Stock{p0, p1, p2, p3, p4, p5}:
      {==}
    case Con{Some{i}, r} G.Flips{p0, p1, p2, p3}:
      {==}
    case Con{Some{i}, r} G.Lift{p0, p1, p2}:
      {==}
    case Con{Some{i}, r} G.Tray{p0, p1, p2, p3, p4, p5}:
      {==}
    case Con{Some{i}, r} G.Still{}:
      {==}

def busy_step(x: G.Cell, y: G.Cell, i: Nat, +its: +List<Maybe<&2, Nat>>, +u: +List<G.Cell>, +v: +List<G.Cell>, +a: Nat, +h: Le(L.busy(its, u, v), a)) -> Le(L.busy(Some{i} <> its, x <> u, y <> v), 1n+a):
  match x y:
    case G.Belt{p0, p1, p2} y:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Craft{p0, p1, p2, p3} G.Belt{q0, q1, q2}:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Craft{p0, p1, +p2, p3} G.Craft{q0, q1, +q2, q3}:
      A.add_le_add(M.ones(Bool.not(U32.is_eq(p2, q2))), 1n, L.busy(its, u, v), a, ones_le(Bool.not(U32.is_eq(p2, q2))), h)
    case G.Craft{p0, p1, p2, p3} G.Held{q0, q1, q2, q3, q4}:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Craft{p0, p1, p2, p3} G.Lanes{q0, q1, q2, q3, q4}:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Craft{p0, p1, p2, p3} G.Stock{q0, q1, q2, q3, q4, q5}:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Craft{p0, p1, p2, p3} G.Flips{q0, q1, q2, q3}:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Craft{p0, p1, p2, p3} G.Lift{q0, q1, q2}:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Craft{p0, p1, p2, p3} G.Tray{q0, q1, q2, q3, q4, q5}:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Craft{p0, p1, p2, p3} G.Still{}:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Held{p0, p1, p2, p3, p4} y:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Lanes{p0, p1, p2, p3, p4} y:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Stock{p0, p1, p2, p3, p4, p5} y:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Flips{p0, p1, p2, p3} y:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Lift{p0, p1, p2} y:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Tray{p0, p1, p2, p3, p4, p5} y:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))
    case G.Still{} y:
      A.le_trans(L.busy(its, u, v), a, 1n+a, h, A.le_add_l(1n, a))

def busy_le(ds: +List<+List<Nat>>, +rs: +List<Nat>, xs: +List<G.Cell>, ys: +List<G.Cell>) -> Le(L.busy(X.dealt(ds, rs), xs, ys), active(ds)):
  match ds xs ys:
    case Nil{} xs ys:
      {==}
    case Con{Nil{}, r} Nil{} ys:
      A.zero_le(active(r))
    case Con{Con{+a, +s}, r} Nil{} ys:
      A.zero_le(1n+active(r))
    case Con{Nil{}, r} Con{x, u} Nil{}:
      A.zero_le(active(r))
    case Con{Con{+a, +s}, +r} Con{+x, +u} Nil{}:
      %Equal.sym(Nat, L.busy(X.dealt((a <> s) <> r, rs), x <> u, Nil{}), 0n, busy_end(X.dealt((a <> s) <> r, rs), x, u)) : Le(_, 1n+active(r))
      {==}
    case Con{Nil{}, r} Con{x, u} Con{y, v}:
      busy_le(r, P.tail0(rs), u, v)
    case Con{Con{+a, +s}, +r} Con{+x, +u} Con{+y, +v}:
      busy_step(x, y, X.drawn(a <> s, P.head0(rs)), X.dealt(r, P.tail0(rs)), u, v, active(r), busy_le(r, P.tail0(rs), u, v))


# ---- The work of a run ----

def work_add(a: L.Tally, b: L.Tally) -> {L.work_of(L.add(a, b)) == Nat.add(L.work_of(a), L.work_of(b)) : Nat}:
  match a b:
    case L.Tally{w, m, g, c} L.Tally{v, n, h, d}:
      {==}

def tallied_le(+ds: +List<+List<Nat>>, +rs: +List<Nat>, +xs: +List<G.Cell>, y: X.Live, ss: +List<L.Sort>) -> Le(L.work_of(L.tallied(X.dealt(ds, rs), xs, y, ss)), active(ds)):
  match y:
    case X.Live{e, m, G.State{+ys, o, l, c, w, fault}, +got}:
      busy_le(ds, rs, xs, ys)

def total_le(w: +List<L.Day>, +x: X.Live, +ss: +List<L.Sort>, +ds: +List<+List<Nat>>, +e: {X.draws_in(x) == ds : +List<+List<Nat>>}) -> Le(L.work_of(L.total(w, x, ss)), Nat.mul(L.days(w), active(ds))):
  match w:
    case Nil{}:
      {==}
    case Con{+d, +r}:
      %Equal.sym(Nat, L.work_of(L.add(L.day(d, x, ss), L.total(r, L.next(d, x), ss))), Nat.add(L.work_of(L.day(d, x, ss)), L.work_of(L.total(r, L.next(d, x), ss))), work_add(L.day(d, x, ss), L.total(r, L.next(d, x), ss))) :
        Le(_, Nat.add(active(ds), Nat.mul(L.days(r), active(ds))))
      A.add_le_add(L.work_of(L.day(d, x, ss)), active(ds), L.work_of(L.total(r, L.next(d, x), ss)), Nat.mul(L.days(r), active(ds)),
        (%e : Le(L.work_of(L.day(d, x, ss)), active(_)); tallied_le(X.draws_in(x), L.rolls_of(d), L.cells_of(x), L.next(d, x), ss)),
        total_le(r, L.next(d, x), ss, ds, Equal.trans(+List<+List<Nat>>, X.draws_in(L.next(d, x)), X.draws_in(x), ds, Q.next_draws(d, x), e)))

# ---- Who draws ----

def outs_le(b: Bool, +outs: +List<Nat>) -> Le(one_if(X.outs_if(b, outs, u => X.outs_of(Nil{}, 0n))), 1n):
  match b outs:
    case True{} Nil{}:
      {==}
    case True{} Con{x, r}:
      {==}
    case False{} outs:
      {==}

def one_le(xs: +List<Nat>) -> Le(one_if(xs), 1n):
  match xs:
    case Nil{}:
      {==}
    case Con{x, r}:
      {==}

# Only makers draw.
def drawers(ts: +List<G.Tile>, +ms: +List<X.Mix>) -> Le(active(X.draws_of(ts, ms)), GL.makers(ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{G.Factory{+k}, x, y, rot, item, to, links}, +r}:
      A.add_le_add(one_if(X.outs_of(ms, G.name_of(k))), 1n, active(X.draws_of(r, ms)), GL.makers(r), one_le(X.outs_of(ms, G.name_of(k))), drawers(r, ms))
    case Con{G.Tile{G.Node{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Large{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Armored{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Junction{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Phase{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Router{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Driver{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)
    case Con{G.Tile{G.Void{}, x, y, rot, item, to, links}, r}:
      drawers(r, ms)

def makers_append(xs: +List<G.Tile>, +ys: +List<G.Tile>) -> {GL.makers(List.append(&2, G.Tile, xs, ys)) == Nat.add(GL.makers(xs), GL.makers(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{G.Tile{G.Factory{k}, x, y, rot, item, to, links}, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, GL.makers(List.append(&2, G.Tile, r, ys)), Nat.add(GL.makers(r), GL.makers(ys)), makers_append(r, ys))
    case Con{G.Tile{G.Node{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Large{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Armored{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Junction{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Phase{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Router{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Driver{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)
    case Con{G.Tile{G.Void{}, x, y, rot, item, to, links}, r}:
      makers_append(r, ys)

def makers_shift(ts: +List<G.Tile>) -> {GL.makers(G.shift(ts)) == GL.makers(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{G.Factory{k}, x, y, rot, item, to, links}, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, GL.makers(G.shift(r)), GL.makers(r), makers_shift(r))
    case Con{G.Tile{G.Node{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Large{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Armored{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Junction{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Phase{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Router{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Driver{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)
    case Con{G.Tile{G.Void{}, x, y, rot, item, to, links}, r}:
      makers_shift(r)

def Idle(d: G.Drains) -> Data:
  M.Both({GL.makers(G.drain_extra(d)) == 0n : Nat}, {GL.makers(G.voids_of(d)) == 0n : Nat})

def void_idle(at: Game.Link, dir: Game.Rot, +vs: +List<G.Tile>) -> {GL.makers(G.outside(G.Void{}, at, dir, None{}) <> vs) == GL.makers(vs) : Nat}:
  match at:
    case Game.Link{x, y}:
      {==}

def belt_idle(at: Game.Link, dir: Game.Rot, +vs: +List<G.Tile>) -> {GL.makers(G.outside(G.Conveyor{}, at, dir, None{}) <> vs) == GL.makers(vs) : Nat}:
  match at:
    case Game.Link{x, y}:
      {==}

def drain_idle(direct: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, d: G.Drains, i: Idle(d)) -> Idle(G.drain(direct, x, y, dir, d)):
  match direct d:
    case True{} G.Drains{+es, +vs}:
      (a, b) = i
      (a, Equal.trans(Nat, GL.makers(G.outside(G.Void{}, B.ahead(x, y, dir, 1n), dir, None{}) <> vs), GL.makers(vs), 0n, void_idle(B.ahead(x, y, dir, 1n), dir, vs), b))
    case False{} G.Drains{+es, +vs}:
      (a, b) = i
      (Equal.trans(Nat, GL.makers(G.outside(G.Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{}) <> es), GL.makers(es), 0n, belt_idle(B.ahead(x, y, dir, 1n), dir, es), a),
        Equal.trans(Nat, GL.makers(G.outside(G.Void{}, B.ahead(x, y, dir, 2n), dir, None{}) <> vs), GL.makers(vs), 0n, void_idle(B.ahead(x, y, dir, 2n), dir, vs), b))

def drains_idle(outs: +List<P.Outlet>, +ts: +List<G.Tile>) -> Idle(G.drains(outs, ts)):
  match outs:
    case Nil{}:
      ({==}, {==})
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      drain_idle(G.faces_out(G.find(ts, 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, G.drains(r, ts), drains_idle(r, ts))

# A design without inlets: only its own makers draw.
def site_makers(+ts: +List<G.Tile>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +w: Nat, +h: Nat) -> {GL.makers(G.places_of(G.site(G.Design{G.Layout{w, h, ts}, Nil{}, outs, grid}))) == GL.makers(ts) : Nat}:
  +us = G.shift(ts)
  +dr = G.drains(outs, us)
  +i = {drains_idle(outs, us) : Idle(dr)}
  +more = List.append(&2, G.Tile, G.drain_extra(dr), G.voids_of(dr))
  +none = {(%Equal.sym(Nat, GL.makers(more), Nat.add(GL.makers(G.drain_extra(dr)), GL.makers(G.voids_of(dr))), makers_append(G.drain_extra(dr), G.voids_of(dr))) : {_ == 0n : Nat}
    %Equal.sym(Nat, GL.makers(G.drain_extra(dr)), 0n, M.fst({GL.makers(G.drain_extra(dr)) == 0n : Nat}, {GL.makers(G.voids_of(dr)) == 0n : Nat}, i)) : {Nat.add(_, GL.makers(G.voids_of(dr))) == 0n : Nat}
    M.snd({GL.makers(G.drain_extra(dr)) == 0n : Nat}, {GL.makers(G.voids_of(dr)) == 0n : Nat}, i)) : {GL.makers(more) == 0n : Nat}}
  %Equal.sym(Nat, GL.makers(List.append(&2, G.Tile, us, more)), Nat.add(GL.makers(us), GL.makers(more)), makers_append(us, more)) : {_ == GL.makers(ts) : Nat}
  %Equal.sym(Nat, GL.makers(more), 0n, none) : {Nat.add(GL.makers(us), _) == GL.makers(ts) : Nat}
  %A.add_comm(0n, GL.makers(us)) : {_ == GL.makers(ts) : Nat}
  makers_shift(ts)

def open_draws(x: G.Live, +ds: +List<+List<Nat>>, +kinds: Nat) -> {X.draws_in(X.open(x, ds, kinds)) == ds : +List<+List<Nat>>}:
  match x:
    case G.Live{G.Plant{parts, feeds, gauge}, G.State{cells, order, levels, clock, warm, fault}}:
      {==}

# ---- A run of n days with nothing from outside ----

def idle(n: Nat) -> +List<L.Day>:
  match n:
    case 0n:
      Nil{}
    case 1n+k:
      L.Day{S.Haul{Nil{}}, Nil{}} <> idle(k)

def idle_days(n: Nat) -> {L.days(idle(n)) == n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      Equal.cong(Nat, Nat, x => 1n+x, L.days(idle(k)), k, idle_days(k))

# No separator takes an item from outside, so a legal print has no inlet.
def no_input(item: Nat, e: Yes(GL.is_input(Rs.separating(), item))) -> Empty:
  match item:
    case 0n:
      M.clash(e)
    case 1n:
      M.clash(e)
    case 2n:
      M.clash(e)
    case 3n:
      M.clash(e)
    case 4n+k:
      M.clash(e)

def bad_inlet(s: Maybe<&2, G.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: R.Rate, h: Yes(GL.inlet_at(s, Rs.separating(), b, x, y, from, item, rate))) -> Empty:
  match s:
    case None{}:
      M.clash(h)
    case Some{G.Spot{k, G.Tile{+blk, tx, ty, rot, set, to, links}}}:
      no_input(item, K.left(GL.is_input(Rs.separating(), item), R.is_le(rate, GL.carries(blk)),
        K.right(B.looks_out(b, x, y, from), GL.is_input(Rs.separating(), item) && R.is_le(rate, GL.carries(blk)),
          K.right(GL.is_port(blk), B.looks_out(b, x, y, from) && (GL.is_input(Rs.separating(), item) && R.is_le(rate, GL.carries(blk))), h))))

def no_inlets(ins: +List<G.Inlet>, +ts: +List<G.Tile>, +b: B.Bounds, h: Yes(GL.inlets_ok(ins, Rs.separating(), ts, b))) -> {ins == Nil{} : +List<G.Inlet>}:
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +r}:
      Empty.absurd({G.Inlet{x, y, from, item, rate} <> r == Nil{} : +List<G.Inlet>}, bad_inlet(G.find(ts, 0n, x, y), b, x, y, from, item, rate,
        K.left(GL.inlet_at(G.find(ts, 0n, x, y), Rs.separating(), b, x, y, from, item, rate), GL.inlets_ok(r, Rs.separating(), ts, b), h)))

# ---- Work against time ----

# a N <= b N + c for N = 1 + c says a <= b.
def long_run(+a: Nat, +b: Nat, +c: Nat, +h: Le(Nat.mul(a, 1n+c), Nat.add(Nat.mul(b, 1n+c), c)), o: Yes(Nat.is_le(a, b)) | Yes(Nat.is_lt(b, a))) -> Le(a, b):
  match o:
    case Inl{x}:
      x
    case Inr{+x}:
      +up = {A.mul_le_mul_r(1n+b, a, 1n+c, A.succ_le_of_lt(b, a, x)) : Le(Nat.add(1n+c, Nat.mul(b, 1n+c)), Nat.mul(a, 1n+c))}
      +all = {A.le_trans(1n+Nat.add(c, Nat.mul(b, 1n+c)), Nat.mul(a, 1n+c), Nat.add(Nat.mul(b, 1n+c), c), up, h) : Le(1n+Nat.add(c, Nat.mul(b, 1n+c)), Nat.add(Nat.mul(b, 1n+c), c))}
      Empty.absurd(Le(a, b), A.true_false(Equal.trans(Bool, True{}, Nat.is_lt(Nat.add(Nat.mul(b, 1n+c), c), Nat.add(Nat.mul(b, 1n+c), c)), False{},
        Equal.sym(Bool, Nat.is_lt(Nat.add(Nat.mul(b, 1n+c), c), Nat.add(Nat.mul(b, 1n+c), c)), True{},
          A.lt_of_succ_le(Nat.add(Nat.mul(b, 1n+c), c), Nat.add(Nat.mul(b, 1n+c), c), (%A.add_comm(c, Nat.mul(b, 1n+c)) : Le(1n+_, Nat.add(Nat.mul(b, 1n+c), c)); all))),
        A.lt_irrefl(Nat.add(Nat.mul(b, 1n+c), c)))))

# work <= N m, and a N <= d n work + c.
def enough(+a: Nat, +d: Nat, +n: Nat, +m: Nat, +c: Nat, +work: Nat, h: Le(work, Nat.mul(1n+c, m)), g: Le(Nat.mul(a, 1n+c), Nat.add(Nat.mul(d, Nat.mul(n, work)), c))) -> Le(a, Nat.mul(d, Nat.mul(n, m))):
  +t = {1n+c : Nat}
  +one = {(%Equal.sym(Nat, Nat.mul(Nat.mul(d, Nat.mul(n, m)), t), Nat.mul(d, Nat.mul(Nat.mul(n, m), t)), A.mul_assoc(d, Nat.mul(n, m), t)) : Le(Nat.mul(d, Nat.mul(n, work)), _)
    A.mul_le_mul_l(d, Nat.mul(n, work), Nat.mul(Nat.mul(n, m), t),
      (%Equal.sym(Nat, Nat.mul(Nat.mul(n, m), t), Nat.mul(n, Nat.mul(m, t)), A.mul_assoc(n, m, t)) : Le(Nat.mul(n, work), _)
        A.mul_le_mul_l(n, work, Nat.mul(m, t), (%A.mul_comm(t, m) : Le(work, _); h))))) : Le(Nat.mul(d, Nat.mul(n, work)), Nat.mul(Nat.mul(d, Nat.mul(n, m)), t))}
  long_run(a, Nat.mul(d, Nat.mul(n, m)), c,
    A.le_trans(Nat.mul(a, t), Nat.add(Nat.mul(d, Nat.mul(n, work)), c), Nat.add(Nat.mul(Nat.mul(d, Nat.mul(n, m)), t), c), g, A.add_le_add_r(Nat.mul(d, Nat.mul(n, work)), Nat.mul(Nat.mul(d, Nat.mul(n, m)), t), c, one)),
    A.le_or_gt(a, Nat.mul(d, Nat.mul(n, m))))

# ---- The law ----

def separators(+goal: Maybe<&2, Nat>, +want: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>) -> L.Ask:
  L.Ask{Rs.separating(), [Rs.separator_mix()], Rs.separator_drinks(), goal, want, bs, there}

def tiles_in(p: L.Plan) -> +List<G.Tile>:
  G.tiles_of(L.dry(p))

# The work a tick that a asks of all copies, and what they can do: one tick each machine.
def Enough(+want: R.Rate, +p: L.Plan, +n: Nat) -> Data:
  Le(R.num(L.work_rate(Rs.separating(), want)), Nat.mul(R.den(L.work_rate(Rs.separating(), want)), Nat.mul(n, GL.makers(tiles_in(p)))))

def inputs_part(+q: GL.Request, +w: Nat, +h: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +dry: Yes(GL.legal(G.Design{G.Layout{w, h, ts}, ins, outs, grid}, q))) ->
    Yes(GL.inlets_ok(ins, GL.recipe_of(q), ts, GL.bounds(ts))):
  +d1 = {G.Design{G.Layout{w, h, ts}, ins, outs, grid} : G.Design}
  +b = {GL.bounds(ts) : B.Bounds}
  +G3 = {GL.outlets_ok(outs, ts, b) && ((B.some_link(grid) || Bool.not(GL.needs_power(ts))) && (P.distinct(grid) && GL.all_nodes(grid, ts))) : Bool}
  +G2 = {GL.inlets_ok(ins, GL.recipe_of(q), ts, b) && G3 : Bool}
  +G1 = {B.some_outlet(outs) && G2 : Bool}
  +G0 = {Nat.is_lt(0n, GL.makers(ts)) && G1 : Bool}
  +sup = {GL.supplied_ok(G.kinds_of(GL.recipe_of(q)), 0n, ins, q) : Bool}
  K.left(GL.inlets_ok(ins, GL.recipe_of(q), ts, b), G3, K.right(B.some_outlet(outs), G2, K.right(Nat.is_lt(0n, GL.makers(ts)), G1, K.right(B.box_ok(b), G0,
    K.left(GL.ports_ok(d1, q), sup, K.right(GL.all_known(ts, GL.recipe_of(q)) && G.placed(d1), GL.ports_ok(d1, q) && sup, dry))))))

def first(-X: Data, -Y: Type, z: X & Y) -> X:
  (x, y) = z
  x

def from_steady(+goal: Maybe<&2, Nat>, +want: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +wd: Nat, +hg: Nat, +ts: +List<G.Tile>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +ps: +List<W.Pipes>, +ss: +List<W.Source>, +sorts: +List<L.Sort>, +n: Nat,
  st: L.Steady(L.work_rate(Rs.separating(), want), n, GL.asked(G.Design{G.Layout{wd, hg, ts}, Nil{}, outs, grid}), L.begin(separators(goal, want, bs, there), G.Design{G.Layout{wd, hg, ts}, Nil{}, outs, grid}, M.Float{}, B.Luck{Nil{}, Nil{}}), sorts)) ->
    Enough(want, L.Plan{W.Wet{G.Design{G.Layout{wd, hg, ts}, Nil{}, outs, grid}, ps, ss}, sorts}, n):
  (+c, run) = st
  +d = {G.Design{G.Layout{wd, hg, ts}, Nil{}, outs, grid} : G.Design}
  +x = L.begin(separators(goal, want, bs, there), d, M.Float{}, B.Luck{Nil{}, Nil{}})
  +ds = X.draws_of(G.places_of(G.site(d)), [Rs.separator_mix()])
  +r = L.work_rate(Rs.separating(), want)
  +w = idle(1n+c)
  +work = L.work_of(L.total(w, x, sorts))
  +has = {open_draws(G.init(G.Job{Rs.separating(), d, M.Float{}, B.Luck{Nil{}, Nil{}}}), ds, 4n) : {X.draws_in(x) == ds : +List<+List<Nat>>}}
  +few = {(%site_makers(ts, outs, grid, wd, hg) : Le(active(ds), _); drawers(G.places_of(G.site(d)), [Rs.separator_mix()])) : Le(active(ds), GL.makers(ts))}
  +did = {(%idle_days(1n+c) : Le(work, Nat.mul(_, GL.makers(ts)))
    A.le_trans(work, Nat.mul(L.days(w), active(ds)), Nat.mul(L.days(w), GL.makers(ts)), total_le(w, x, sorts, ds, has), A.mul_le_mul_l(L.days(w), active(ds), GL.makers(ts), few))) : Le(work, Nat.mul(1n+c, GL.makers(ts)))}
  enough(R.num(r), R.den(r), n, GL.makers(ts), c, work, did,
    (%idle_days(1n+c) : Le(Nat.mul(R.num(r), _), Nat.add(Nat.mul(R.den(r), Nat.mul(n, work)), c))
      A.le_of_covers(Nat.mul(R.num(r), L.days(w)), Nat.add(Nat.mul(R.den(r), Nat.mul(n, work)), c),
        first(I.covers(Nat.mul(R.num(r), L.days(w)), Nat.add(Nat.mul(R.den(r), Nat.mul(n, work)), c)),
          ((@+i:Nat -> I.covers(G.nth0(L.made_of(L.total(w, x, sorts)), i), Nat.add(G.nth0(L.gave_of(L.total(w, x, sorts)), i), c))) & M.Yes(L.clean_of(L.total(w, x, sorts)))),
          run(w, i => a => v => b => e => f => Unit{})))))

def from_keeps(+goal: Maybe<&2, Nat>, +want: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +wd: Nat, +hg: Nat, +ts: +List<G.Tile>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +ps: +List<W.Pipes>, +ss: +List<W.Source>, +sorts: +List<L.Sort>, +n: Nat,
  k: L.keeps(separators(goal, want, bs, there), L.Plan{W.Wet{G.Design{G.Layout{wd, hg, ts}, Nil{}, outs, grid}, ps, ss}, sorts}, n)) ->
    Enough(want, L.Plan{W.Wet{G.Design{G.Layout{wd, hg, ts}, Nil{}, outs, grid}, ps, ss}, sorts}, n):
  from_steady(goal, want, bs, there, wd, hg, ts, outs, grid, ps, ss, sorts, n, k(Nil{}, Nil{}, {==}, {==}, {==}, B.Luck{Nil{}, Nil{}}, M.Float{}))

def some_in(ins: +List<G.Inlet>) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{i, r}:
      True{}

def by_inlets(+goal: Maybe<&2, Nat>, +want: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +wd: Nat, +hg: Nat, +ts: +List<G.Tile>, ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +ps: +List<W.Pipes>, +ss: +List<W.Source>, +sorts: +List<L.Sort>, +n: Nat,
  e: {ins == Nil{} : +List<G.Inlet>}, k: L.keeps(separators(goal, want, bs, there), L.Plan{W.Wet{G.Design{G.Layout{wd, hg, ts}, ins, outs, grid}, ps, ss}, sorts}, n)) ->
    Enough(want, L.Plan{W.Wet{G.Design{G.Layout{wd, hg, ts}, ins, outs, grid}, ps, ss}, sorts}, n):
  match ins:
    case Nil{}:
      from_keeps(goal, want, bs, there, wd, hg, ts, outs, grid, ps, ss, sorts, n, k)
    case Con{+i, +r}:
      Empty.absurd(Enough(want, L.Plan{W.Wet{G.Design{G.Layout{wd, hg, ts}, i <> r, outs, grid}, ps, ss}, sorts}, n), A.true_false((%e : {some_in(i <> r) == some_in(_) : Bool}; {==})))

# n copies of p serve the request only if the separators in them can do the work it takes.
law needs:
  for +goal: Maybe<&2, Nat>
  for +want: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +p: L.Plan
  for +n: Nat
  for w: L.works(separators(goal, want, bs, there), p, n)
  Enough(want, p, n)

def needs(goal, want, bs, there, p, n, w):
  match p:
    case L.Plan{W.Wet{G.Design{G.Layout{+wd, +hg, +ts}, +ins, +outs, +grid}, +ps, +ss}, +sorts}:
      (+h, k) = w
      +a = {separators(goal, want, bs, there) : L.Ask}
      +pl = {L.Plan{W.Wet{G.Design{G.Layout{wd, hg, ts}, ins, outs, grid}, ps, ss}, sorts} : L.Plan}
      +q = {GL.split(L.request(a), Nat.sub(n, 1n)) : GL.Request}
      +dry = {K.right(W.plumbed(L.order(a), L.wet_of(pl), n), GL.legal(L.dry(pl), q), K.right(L.marked(a, pl), W.plumbed(L.order(a), L.wet_of(pl), n) && GL.legal(L.dry(pl), q), h)) : Yes(GL.legal(L.dry(pl), q))}
      by_inlets(goal, want, bs, there, wd, hg, ts, ins, outs, grid, ps, ss, sorts, n, no_inlets(ins, ts, GL.bounds(ts), inputs_part(q, wd, hg, ts, ins, outs, grid, dry)), k)
