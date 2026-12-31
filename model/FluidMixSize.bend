import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./FloorNeed.bend as N
import ./FloorSite.bend as V
import ./FluidLone.bend as Lo
import ./FluidDuoSize.bend as Ds
import ./FluidPace.bend as Pc
import ./FloorKind.bend as K
import ./FloorFlood.bend as Fl
import ./AnySupply.bend as S
import ./FluidMade.bend as Md
import ./FluidClock.bend as C
import ./FluidRoom.bend as X
import ./FluidSize.bend as Fz
import ./FluidTwinSize.bend as Tw
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenPour.bend as Gp
import ./GenWetRecipes.bend as Rs
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# A single print that makes more than 12 cryofluid a second has 12 tiles or more. The
# law counts the ticks a mixer works, and one mixer works at most one tick a tick.
# Written by explore/fluids/proof/mix.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- What one mixer works ----

def none_worked(ys: +List<L.Turn>, +g: Nat) -> T.Le(L.worked(Nil{}, ys, g), 0n):
  match ys:
    case Nil{}:
      {==}
    case Con{y, r}:
      {==}

def one_bit(b: Bool) -> T.Le(Nat.add(M.ones(b), 0n), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def len(xs: +List<L.Turn>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{t, r}:
      1n+len(r)

def one_worked(xs: +List<L.Turn>, ys: +List<L.Turn>, +g: Nat, h: T.Le(len(xs), 1n)) -> T.Le(L.worked(xs, ys, g), 1n):
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{y, r}:
      {==}
    case Con{L.Turn{+k, +p}, Nil{}} Nil{}:
      {==}
    case Con{L.Turn{+k, +p}, Nil{}} Con{L.Turn{+k2, +p2}, +r}:
      A.le_trans(L.worked([L.Turn{k, p}], L.Turn{k2, p2} <> r, g), Nat.add(M.ones(Nat.is_eq(G.name_of(k), g) && U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), p))), 0n), 1n,
        A.add_le_add_l(M.ones(Nat.is_eq(G.name_of(k), g) && U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), p))), L.worked(Nil{}, r, g), 0n, none_worked(r, g)),
        one_bit(Nat.is_eq(G.name_of(k), g) && U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), p))))
    case Con{+t, Con{u, r}} +ys:
      Empty.absurd(T.Le(L.worked(t <> (u <> r), ys, g), 1n), M.clash(h))

# At a place stands at most one machine.
def one_there(c: Maybe<&2, G.Cell>) -> T.Le(len(Pc.turn_at(c)), 1n):
  match c:
    case None{}:
      {==}
    case Some{G.Belt{load, low, nap}}:
      {==}
    case Some{G.Craft{m, held, p, turn}}:
      {==}
    case Some{G.Held{it, fr, gt, ag, ts}}:
      {==}
    case Some{G.Lanes{sn, e1, n1, w1, s1}}:
      {==}
    case Some{G.Stock{hd, tk, tn, bf, ct, hh}}:
      {==}
    case Some{G.Flips{e1, n1, w1, s1}}:
      {==}
    case Some{G.Lift{tm, ls, pp}}:
      {==}
    case Some{G.Tray{ls, ct, fl, cl, wm, tn}}:
      {==}
    case Some{G.Still{}}:
      {==}

def told(f: Bool, +n: Nat) -> T.Le(M.deliver(f, n), n):
  match f:
    case True{}:
      A.zero_le(n)
    case False{}:
      A.le_refl(n)

def between_le(a: G.State, b: G.State, +g: Nat) -> T.Le(L.between(a, b, g), L.worked(L.turns(K.state_cells(a)), L.turns(K.state_cells(b)), g)):
  match a b:
    case G.State{+xs, o1, l1, c1, w1, f1} G.State{+ys, o2, l2, c2, w2, f2}:
      told(f2, L.worked(L.turns(xs), L.turns(ys), g))

def work_le(m: G.Plant, h: S.Haul, +s: G.State) -> T.Le(L.work(L.fed(m, h, s)), L.worked(L.turns(K.state_cells(s)), L.turns(K.state_cells(L.after(m, h, s))), Pc.gauge_in(m))):
  match m h:
    case G.Plant{+parts, +feeds, +gauge} S.Haul{+bs}:
      between_le(s, L.live_state(G.step(G.Live{G.Plant{parts, L.loaded(feeds, bs), gauge}, s})), gauge)

def tick_worked(+m: G.Plant, +h: S.Haul, +s: G.State, +j: Nat, +so: Yes(Pc.solo(K.state_cells(s), j, 0n))) -> T.Le(L.work(L.fed(m, h, s)), 1n):
  +xs = {K.state_cells(s) : +List<G.Cell>}
  +ys = {K.state_cells(L.after(m, h, s)) : +List<G.Cell>}
  +g = {Pc.gauge_in(m) : Nat}
  A.le_trans(L.work(L.fed(m, h, s)), L.worked(L.turns(xs), L.turns(ys), g), 1n, work_le(m, h, s),
    (%Equal.sym(+List<L.Turn>, L.turns(xs), Pc.turn_at(List.get(&2, G.Cell, xs, j)), Pc.one_turn(xs, j, j, 0n, A.add_zero(j), so)) : T.Le(L.worked(_, L.turns(ys), g), 1n)
      (%Equal.sym(+List<L.Turn>, L.turns(ys), Pc.turn_at(List.get(&2, G.Cell, ys, j)), Pc.one_turn(ys, j, j, 0n, A.add_zero(j), Pc.solo_step(m, h, s, j, so))) : T.Le(L.worked(Pc.turn_at(List.get(&2, G.Cell, xs, j)), _, g), 1n)
        one_worked(Pc.turn_at(List.get(&2, G.Cell, xs, j)), Pc.turn_at(List.get(&2, G.Cell, ys, j)), g, one_there(List.get(&2, G.Cell, xs, j))))))

def all_worked(w: +List<S.Haul>, +m: G.Plant, +s: G.State, +j: Nat, +so: Yes(Pc.solo(K.state_cells(s), j, 0n))) -> T.Le(L.gained(~(z => L.work(z)), w, m, s), S.ticks(w)):
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      A.add_le_add(L.work(L.fed(m, h, s)), 1n, L.gained(~(z => L.work(z)), rest, m, L.after(m, h, s)), S.ticks(rest), tick_worked(m, h, s, j, so), all_worked(rest, m, L.after(m, h, s), j, Pc.solo_step(m, h, s, j, so)))

def ones(+got: Nat, +t: Nat, +h: T.Le(got, t)) -> T.Le(Nat.mul(1n, got), Nat.add(0n, Nat.mul(t, 1n))):
  %Equal.sym(Nat, Nat.mul(1n, got), got, A.one_mul(got)) : T.Le(_, Nat.mul(t, 1n))
  %Equal.sym(Nat, Nat.mul(t, 1n), t, A.mul_one(t)) : T.Le(got, _)
  h

# In the long run at most one tick of work a tick.
def sums(+rt: Rate.Rate, +gs: +List<Rate.Rate>, x: G.Live, +j: Nat, +k: Lo.Gear, +sl: Yes(N.all_slow(gs)), al: Lo.Alone(x, j, k), h: L.sure_from(~(z => L.work(z)), rt, 1n, gs, x)) -> T.Le(Nat.mul(Rate.num(rt), 1n), Nat.mul(Rate.den(rt), Nat.mul(1n, 1n))):
  match x:
    case G.Live{+m, +s}:
      (cm, al2) = al
      (hd, so) = al2
      (+c, f) = h
      +de = {Rate.den(rt) : Nat}
      +e = {Nat.add(Nat.mul(de, Nat.mul(1n, 0n)), Nat.mul(1n, c)) : Nat}
      +w = {N.flood(1n+e, N.ones(gs)) : +List<S.Haul>}
      +t = {N.flood_ticks(1n+e, N.ones(gs)) : {S.ticks(w) == 1n+e : Nat}}
      +got = {L.gained(~(z => L.work(z)), w, m, s) : Nat}
      +y = {A.le_of_covers(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(1n, got)), c), f(w, N.fair(1n+e, gs, m, s, sl))) : T.Le(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(1n, got)), c))}
      N.steady_le(Nat.mul(Rate.num(rt), 1n), Nat.mul(de, Nat.mul(1n, 1n)), e,
        (%t : T.Le(Nat.mul(Nat.mul(Rate.num(rt), 1n), _), Nat.add(Nat.mul(Nat.mul(de, Nat.mul(1n, 1n)), _), e)); Fl.long_run(Rate.num(rt), de, 1n, got, c, 1n, 0n, S.ticks(w), 1n, y, ones(got, S.ticks(w), all_worked(w, m, s, j, so)))))

# What one mixer makes: 12 a second.
def most() -> Rate.Rate:
  Rate.Rate{12n, 0n}

def twelve(+n: Nat, +p: Nat, +h: T.Le(Nat.mul(Nat.mul(5n, n), 1n), Nat.mul(1n+Nat.add(Nat.add(Nat.mul(0n, 1n+p), p), Nat.mul(59n, 1n+Nat.add(Nat.mul(0n, 1n+p), p))), 1n))) -> T.Le(Nat.mul(n, 1n), Nat.mul(12n, 1n+p)):
  %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : T.Le(_, Nat.mul(12n, 1n+p))
  +a = {Nat.mul(5n, n) : Nat}
  +b = {1n+Nat.add(p, Nat.mul(59n, 1n+p)) : Nat}
  +h2 = {(%A.mul_one(a) : T.Le(_, b); (%A.mul_one(b) : T.Le(Nat.mul(a, 1n), _); h)) : T.Le(a, b)}
  Rate.le_mul_cancel(n, Nat.mul(12n, 1n+p), 4n,
    (%A.mul_comm(5n, n) : T.Le(_, Nat.mul(Nat.mul(12n, 1n+p), 5n))
      (%A.mul_comm(5n, Nat.mul(12n, 1n+p)) : T.Le(Nat.mul(5n, n), _)
        T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.Times{12n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Times{59n, T.Plus{T.K{1n}, T.V{1n}}}}}}], [n, p], (h2, Unit{}), {==}))))

def in_rate(w: Rate.Rate, h: T.Le(Nat.mul(Rate.num(Rate.per_tick(L.times(Rate.Rate{5n, 0n}, w))), 1n), Nat.mul(Rate.den(Rate.per_tick(L.times(Rate.Rate{5n, 0n}, w))), Nat.mul(1n, 1n)))) -> Yes(Rate.is_le(w, most())):
  match w:
    case Rate.Rate{+n, +p}:
      twelve(n, p, h)

# ---- The design's own rates are an offer ----

def kept(+q: L.Request, +d: G.Design, +n: Nat, +l: B.Luck, k: Gp.keeps_any(q, d, n)) -> Gp.holds(q, n, d, L.asked(d), l):
  +e = {N.supplied_none(d) : {L.supplied(d, Nil{}) == d : G.Design}}
  %e : Gp.holds(q, n, _, L.asked(_), l)
  k(Nil{}, Nil{}, N.offer_none(L.inlets(d), Nil{}, G.tiles_of(d), L.split(q, Nat.sub(n, 1n))), N.offer_none(L.inlets(d), Nil{}, G.tiles_of(d), L.split(q, Nat.sub(n, 1n))),
    N.suits_self(L.inlets(L.supplied(d, Nil{}))), l)

def print_twelve(+w: Rate.Rate, +bs: +List<Rate.Rate>, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +ps: +List<W.Pipes>, +ss: +List<W.Source>, +d: P.Outlet, +want: Yes(Nat.is_lt(0n, Rate.num(w))), +off: Yes(Gp.drained(Gp.Well{W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss}, d})),
  +laid: Yes(W.laid(Rs.cryofluid_drinks(), W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss})), +h: Yes(Gp.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.Request{Rs.cryofluid(), w, bs})), +both: T.Le(2n, X.held(0n, ts))) -> T.Le(12n, F.area_of(W.around_all(ps, L.bounds(ts)))):
  +rec = {Rs.cryofluid() : G.Recipe}
  +q = {L.Request{Rs.cryofluid(), w, bs} : L.Request}
  +b = {L.bounds(ts) : B.Bounds}
  +sup = {L.supplied_ok(G.kinds_of(rec), 0n, ins, q) : Bool}
  +front = {Z.left(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h) : Yes(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}))}
  +rest = {Z.right(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h) : Yes(Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup)}
  +kn = {Z.left(L.all_known(ts, rec), G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), front) : Yes(L.all_known(ts, rec))}
  +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
  +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
  +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
  +G2 = {L.inlets_ok(ins, rec, ts, b) && G3 : Bool}
  +G1 = {Bool.not(B.some_outlet(outs)) && G2 : Bool}
  +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
  +p0 = {Z.right(B.box_ok(b), G0, Z.left(Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q), sup, rest)) : Yes(G0)}
  +p1 = {Z.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
  +p2 = {Z.right(Bool.not(B.some_outlet(outs)), G2, p1) : Yes(G2)}
  +p3 = {Z.right(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(G3)}
  +p4 = {Z.right(L.outlets_ok(outs, ts, b), G4, p3) : Yes(G4)}
  +p5 = {Z.right(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4) : Yes(G5)}
  +some = {Z.left(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(Nat.is_lt(0n, L.makers(ts)))}
  +sd = {Fz.sides(ts, C.Cryo{}, kn) : Yes(X.all_sided(ts, 2n))}
  +pw = {Fz.powers(ts, C.Cryo{}, kn, some) : M.Both(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)))}
  +node = {Fz.node_there(ts, Z.linked(grid, ts, Z.granted(B.some_link(grid), L.needs_power(ts), M.snd(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)), pw), Z.left(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4)), Z.right(P.distinct(grid), L.all_nodes(grid, ts), p5))) : T.Le(1n, X.held(1n, ts))}
  +port = {Fz.port_there(ins, ts, b, Z.supply(ins, ts, q, 0n, Z.left(L.inlets_ok(ins, rec, ts, b), G3, p2), Fz.needs(C.Cryo{}, w, bs, want), Fz.comes(C.Cryo{}, w, bs, ins, Z.right(Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q), sup, rest)))) : T.Le(1n, X.held(2n, ts))}
  +A2 = {G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), G.places_of(G.site(G.Design{G.Layout{wide, high, ts}, ins, outs, grid})))) : Bool}
  +A3 = {W.drinks_ok(Rs.cryofluid_drinks(), ss, ps, ts, W.around_all(ps, L.bounds(ts))) : Bool}
  +in = {Z.right(B.box_ok(W.around_all(ps, L.bounds(ts))) && W.ports_out(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, W.around_all(ps, L.bounds(ts))), (A2 && W.links_ok(ps, ps)) && A3, laid) : Yes((A2 && W.links_ok(ps, ps)) && A3)}
  +ap = {Z.left(A2, W.links_ok(ps, ps), Z.left(A2 && W.links_ok(ps, ps), A3, in)) : Yes(A2)}
  +ld = {G.leads(ins, G.shift(ts), G.tlen(G.shift(ts))) : G.Leads}
  +dr = {G.drains(outs, G.shift(ts)) : G.Drains}
  +all = {X.whole(ps, ts, List.append(&2, G.Tile, G.extra_of(ld), List.append(&2, G.Tile, G.drain_extra(dr), List.append(&2, G.Tile, G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr)))), ap) : T.Le(Nat.add(X.mass(W.feet(ps)), X.mass(ts)), F.area_of(W.around_all(ps, L.bounds(ts))))}
  +sum = {Tw.summed(ts, ps, F.area_of(W.around_all(ps, L.bounds(ts))), sd, both, node, port, X.one_pipe(ps, Fz.piped(ps, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ss, d, some, off)), all) : T.Le(11n, F.area_of(W.around_all(ps, L.bounds(ts))))}
  +rm = {Fz.roomy(ts, 2n, W.around_all(ps, L.bounds(ts)), X.tiles_in(ps, ts, L.bounds(ts), X.in_bounds(ts)), sd, some) : Fz.Roomy(W.around_all(ps, L.bounds(ts)), 2n)}
  %X.area_is(W.around_all(ps, L.bounds(ts))) : T.Le(12n, _)
  Tw.eleven(X.wide(W.around_all(ps, L.bounds(ts))), X.high(W.around_all(ps, L.bounds(ts))), M.fst(T.Le(2n, X.wide(W.around_all(ps, L.bounds(ts)))), T.Le(2n, X.high(W.around_all(ps, L.bounds(ts)))), rm), M.snd(T.Le(2n, X.wide(W.around_all(ps, L.bounds(ts)))), T.Le(2n, X.high(W.around_all(ps, L.bounds(ts)))), rm),
    (%Equal.sym(Nat, Nat.mul(X.wide(W.around_all(ps, L.bounds(ts))), X.high(W.around_all(ps, L.bounds(ts)))), F.area_of(W.around_all(ps, L.bounds(ts))), X.area_is(W.around_all(ps, L.bounds(ts)))) : T.Le(11n, _)
      sum))

# ---- Two mixers ----

def first(-A: Type, -B: Type, h: A & B) -> A:
  (a, b) = h
  a

def slow_ins(+q: L.Request, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +h: Yes(Gp.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q))) -> Yes(N.calm_ins(ins)):
  +b = {L.bounds(ts) : B.Bounds}
  +r = {L.recipe_of(q) : G.Recipe}
  +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && (P.distinct(grid) && L.all_nodes(grid, ts)) : Bool}
  +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
  +G2 = {L.inlets_ok(ins, r, ts, b) && G3 : Bool}
  +G1 = {Bool.not(B.some_outlet(outs)) && G2 : Bool}
  +sup = {L.supplied_ok(G.kinds_of(r), 0n, ins, q) : Bool}
  N.inlets_calm(ins, r, ts, b, Z.left(L.inlets_ok(ins, r, ts, b), G3, Z.right(Bool.not(B.some_outlet(outs)), G2, Z.right(Nat.is_lt(0n, L.makers(ts)), G1, Z.right(B.box_ok(b), Nat.is_lt(0n, L.makers(ts)) && G1,
    Z.left(Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q), sup, Z.right(L.all_known(ts, r) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h)))))))

def one_most(+w: Rate.Rate, +bs: +List<Rate.Rate>, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +lg: Yes(Gp.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.Request{Rs.cryofluid(), M.share(w, 0n), L.shares(bs, 0n)})), keeps: Gp.keeps_any(L.Request{Rs.cryofluid(), w, bs}, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, 1n), +few: T.Le(X.held(0n, ts), 1n)) -> Yes(Rate.is_le(w, most())):
  +kn = {Z.left(L.all_known(ts, Rs.cryofluid()), G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Z.left(L.all_known(ts, Rs.cryofluid()) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.Request{Rs.cryofluid(), M.share(w, 0n), L.shares(bs, 0n)}) && L.supplied_ok(G.kinds_of(Rs.cryofluid()), 0n, ins, L.Request{Rs.cryofluid(), M.share(w, 0n), L.shares(bs, 0n)}), lg)) : Yes(L.all_known(ts, Rs.cryofluid()))}
  in_rate(w, sums(Rate.per_tick(L.times(Rate.Rate{5n, 0n}, w)), L.asked(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), G.aim(8n, L.start(G.Job{Rs.cryofluid(), G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, M.Float{}, B.Luck{Nil{}, Nil{}}})), Lo.place_of(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Lo.Gear{8947849, 1073741824},
    N.asked_slow(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, slow_ins(L.Request{Rs.cryofluid(), M.share(w, 0n), L.shares(bs, 0n)}, wide, high, ts, ins, outs, grid, lg)), Lo.start_alone(Rs.cryofluid(), G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, B.Luck{Nil{}, Nil{}}, Lo.Gear{8947849, 1073741824}, 8n, kn, {==}, few), first(L.sure_from(~(z => L.work(z)), Rate.per_tick(L.times(Rate.Rate{5n, 0n}, w)), 1n, L.asked(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), G.aim(8n, L.start(G.Job{Rs.cryofluid(), G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, M.Float{}, B.Luck{Nil{}, Nil{}}}))), Unit, kept(L.Request{Rs.cryofluid(), w, bs}, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, 1n, B.Luck{Nil{}, Nil{}}, keeps))))

def two_or(+w: Rate.Rate, +bs: +List<Rate.Rate>, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +lg: Yes(Gp.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.Request{Rs.cryofluid(), M.share(w, 0n), L.shares(bs, 0n)})), keeps: Gp.keeps_any(L.Request{Rs.cryofluid(), w, bs}, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, 1n), +more: {Rate.is_le(w, most()) == False{} : Bool},
  o: {Nat.is_lt(X.held(0n, ts), 2n) == True{} : Bool} | {Nat.is_le(2n, X.held(0n, ts)) == True{} : Bool}) -> T.Le(2n, X.held(0n, ts)):
  match o:
    case Inr{ge}:
      ge
    case Inl{lt}:
      Empty.absurd(T.Le(2n, X.held(0n, ts)), A.true_false(Equal.trans(Bool, True{}, Rate.is_le(w, most()), False{}, Equal.sym(Bool, Rate.is_le(w, most()), True{}, one_most(w, bs, wide, high, ts, ins, outs, grid, lg, keeps, A.succ_le_of_lt(X.held(0n, ts), 2n, lt))), more)))

# A SINGLE PRINT THAT MAKES MORE THAN 12 CRYOFLUID A SECOND HAS 12 TILES OR MORE.
# Small and large nodes are allowed.
law two_mixers_size:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +there: +List<Rate.Rate>
  for +want: Yes(Nat.is_lt(0n, Rate.num(w)))
  for +more: {Rate.is_le(w, most()) == False{} : Bool}
  for d: Gp.Well
  for h: Gp.works(W.Order{L.Request{Rs.cryofluid(), w, bs}, Rs.cryofluid_drinks(), there}, d, 1n)
  Yes(Nat.is_le(12n, Gp.area(d)))

def two_mixers_size(w, bs, there, want, more, d, h):
  match d:
    case Gp.Well{W.Wet{G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}, +ps, +ss}, +dr}:
      (+pl, rest) = h
      (+lg, keeps) = rest
      +x = {W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss} : W.Wet}
      +E1 = {W.enough(Rs.cryofluid_drinks(), ss, there, M.share(w, 0n), 0n) : Bool}
      +E2 = {Rate.is_le(M.share(w, 0n), W.most()) : Bool}
      +a = {Z.left(W.laid(Rs.cryofluid_drinks(), x) && E1, Gp.drained(Gp.Well{x, dr}) && E2, pl) : Yes(W.laid(Rs.cryofluid_drinks(), x) && E1)}
      +c = {Z.right(W.laid(Rs.cryofluid_drinks(), x) && E1, Gp.drained(Gp.Well{x, dr}) && E2, pl) : Yes(Gp.drained(Gp.Well{x, dr}) && E2)}
      print_twelve(M.share(w, 0n), L.shares(bs, 0n), wide, high, ts, ins, outs, grid, ps, ss, dr, Fz.shared_pos(w, 0n, want), Z.left(Gp.drained(Gp.Well{x, dr}), E2, c), Z.left(W.laid(Rs.cryofluid_drinks(), x), E1, a), lg,
        two_or(w, bs, wide, high, ts, ins, outs, grid, lg, keeps, more, A.lt_or_ge(X.held(0n, ts), 2n)))
