import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorFlood.bend as Fl
import ./FloorFlow.bend as Fo
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorKind.bend as K
import ./FloorSite.bend as V
import ./FloorWork.bend as Wk
import ./FloorTouch.bend as Tw
import ./FluidPodFirst.bend as C
import ./FluidPodSize.bend as Ps
import ./FluidRoom.bend as X
import ./FluidSize.bend as Fz
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenWet.bend as Wet
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# A single print that makes more coal or spores than one maker can has 12 tiles or
# more: two makers of 2x2 (FloorFlood.enough of session bend2-floor), a power node of
# its own, a block where the items leave and a pipe, in a box of at least 2 by 2.
# Written by explore/fluids/proof/pre.py from twinsize.src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Two makers are needed ----

def orb(z: C.Goal) -> FF.Orb:
  match z:
    case C.Coal{}:
      FF.Orb{0n, 1n, 30n, 536870912}
    case C.Spores{}:
      FF.Orb{0n, 1n, 100n, 536870912}

def orb_single(z: C.Goal) -> Yes(Fl.single(C.recipe(z), orb(z))):
  match z:
    case C.Coal{}:
      {==}
    case C.Spores{}:
      {==}

def orb_even(z: C.Goal) -> Yes(Fo.even(orb(z))):
  match z:
    case C.Coal{}:
      {==}
    case C.Spores{}:
      {==}

def orb_clock(z: C.Goal) -> Yes(FF.clock(orb(z))):
  match z:
    case C.Coal{}:
      {==}
    case C.Spores{}:
      {==}

def is_one(b: G.Block) -> T.Le(R.bit(V.is_fac(b)), M.ones(Z.kind(0n, b))):
  match b:
    case G.Factory{k}:
      {==}
    case G.Node{}:
      A.zero_le(M.ones(Z.kind(0n, G.Node{})))
    case G.Large{}:
      A.zero_le(M.ones(Z.kind(0n, G.Large{})))
    case G.Conveyor{}:
      A.zero_le(M.ones(Z.kind(0n, G.Conveyor{})))
    case G.Titanium{}:
      A.zero_le(M.ones(Z.kind(0n, G.Titanium{})))
    case G.Armored{}:
      A.zero_le(M.ones(Z.kind(0n, G.Armored{})))
    case G.Plastanium{}:
      A.zero_le(M.ones(Z.kind(0n, G.Plastanium{})))
    case G.Junction{}:
      A.zero_le(M.ones(Z.kind(0n, G.Junction{})))
    case G.Bridge{}:
      A.zero_le(M.ones(Z.kind(0n, G.Bridge{})))
    case G.Phase{}:
      A.zero_le(M.ones(Z.kind(0n, G.Phase{})))
    case G.Sorter{}:
      A.zero_le(M.ones(Z.kind(0n, G.Sorter{})))
    case G.Inverted{}:
      A.zero_le(M.ones(Z.kind(0n, G.Inverted{})))
    case G.Router{}:
      A.zero_le(M.ones(Z.kind(0n, G.Router{})))
    case G.Distributor{}:
      A.zero_le(M.ones(Z.kind(0n, G.Distributor{})))
    case G.Overflow{}:
      A.zero_le(M.ones(Z.kind(0n, G.Overflow{})))
    case G.Underflow{}:
      A.zero_le(M.ones(Z.kind(0n, G.Underflow{})))
    case G.Unloader{}:
      A.zero_le(M.ones(Z.kind(0n, G.Unloader{})))
    case G.Driver{}:
      A.zero_le(M.ones(Z.kind(0n, G.Driver{})))
    case G.Void{}:
      A.zero_le(M.ones(Z.kind(0n, G.Void{})))

def facs(ts: +List<G.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(R.bit(V.tile_fac(t)), facs(r))

def facs_shift(ts: +List<G.Tile>) -> T.Le(facs(G.shift(ts)), X.held(0n, ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, +r}:
      A.add_le_add(R.bit(V.is_fac(k)), M.ones(Z.kind(0n, k)), facs(G.shift(r)), X.held(0n, r), is_one(k), facs_shift(r))

def bit_no(b: Bool, +n: Nat, y: Yes(Bool.not(b))) -> {Nat.add(R.bit(b), n) == n : Nat}:
  match b:
    case True{}:
      Empty.absurd({1n+n == n : Nat}, M.clash(y))
    case False{}:
      {==}

def facs_none(ts: +List<G.Tile>, +y: Yes(V.no_fac(ts))) -> {facs(ts) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.trans(Nat, Nat.add(R.bit(V.tile_fac(t)), facs(r)), facs(r), 0n, bit_no(V.tile_fac(t), facs(r), R.and_l(Bool.not(V.tile_fac(t)), V.no_fac(r), y)), facs_none(r, R.and_r(Bool.not(V.tile_fac(t)), V.no_fac(r), y)))

def facs_app(a: +List<G.Tile>, +b: +List<G.Tile>, +y: Yes(V.no_fac(b))) -> {facs(V.app(a, b)) == facs(a) : Nat}:
  match a:
    case Nil{}:
      facs_none(b, y)
    case Con{+t, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(R.bit(V.tile_fac(t)), z), facs(V.app(r, b)), facs(r), facs_app(r, b, y))

# A place without a maker has no work to do.
def judge(fc: Bool, +m: G.Plant, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +k: Nat, +t: G.Tile, +g: Nat, +ef: {V.tile_fac(t) == fc : Bool}, +e: {List.get(&2, G.Tile, ps, k) == Some{t} : Maybe<&2, G.Tile>}) ->
    Yes(Bool.or(K.clean(G.cells(ps, 0n, r, ps, os, us), k), Bool.or(Wk.lonely(m, G.cells(ps, 0n, r, ps, os, us), k, g), fc))):
  match fc:
    case False{}:
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      Tw.or_l(K.clean(cs, k), Bool.or(Wk.lonely(m, cs, k, g), False{}),
        V.cells_bare(ps, k, 0n, r, ps, os, us, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{t}, e) : Yes(Bool.not(V.some_fac(_)));
          (%Equal.sym(Bool, V.tile_fac(t), False{}, ef) : Yes(Bool.not(_)); {==}))))
    case True{}:
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      Tw.or_r(K.clean(cs, k), Bool.or(Wk.lonely(m, cs, k, g), True{}), Tw.or_r(Wk.lonely(m, cs, k, g), True{}, {==}))

def busy_facs(qs: +List<G.Tile>, +i: Nat, +m: G.Plant, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +g: Nat, +e: {V.tdrop(i, ps) == qs : +List<G.Tile>}) ->
    T.Le(Wk.busy(G.cells(qs, i, r, ps, os, us), m, G.cells(ps, 0n, r, ps, os, us), i, g), facs(qs)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      A.add_le_add(Wk.one(Wk.mark(m, cs, i, g)), R.bit(V.tile_fac(t)), Wk.busy(G.cells(rest, 1n+i, r, ps, os, us), m, cs, 1n+i, g), facs(rest),
        V.one_mark(K.clean(cs, i), Wk.lonely(m, cs, i, g), V.tile_fac(t), judge(V.tile_fac(t), m, r, ps, os, us, i, t, g, {==}, V.tdrop_get(i, ps, t, rest, e))),
        busy_facs(rest, 1n+i, m, r, ps, os, us, g, V.tdrop_next(i, ps, t, rest, e)))

# No more makers can work than the print has. (FloorSite.busy_touched is for makers
# that wait for an item; these need none.)
def busy_held(+r: G.Recipe, +w: Nat, +h: Nat, +tiles: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +os: +List<B.Row>, +us: +List<B.Row>, +g: Nat) ->
    T.Le(N.busy_of(L.start(G.Job{r, G.Design{G.Layout{w, h, tiles}, ins, outs, grid}, M.Nominal{}, B.Luck{os, us}}), g), X.held(0n, tiles)):
  +ts = {G.shift(tiles) : +List<G.Tile>}
  +ex = {V.around(ins, outs, ts) : +List<G.Tile>}
  +ps = {V.app(ts, ex) : +List<G.Tile>}
  +ld = {G.leads(ins, ts, G.tlen(ts)) : G.Leads}
  +z = {Nat.add(G.tlen(ts), Nat.add(G.tlen(G.extra_of(ld)), G.tlen(G.drain_extra(G.drains(outs, ts))))) : Nat}
  +m = {G.Plant{V.plant_parts(r, ps, M.Nominal{}, G.power(ps, G.grid_nodes(grid, ts), G.grid_of(ld)), os), V.feeds_at(ins, ts, z), 0n} : G.Plant}
  A.le_trans(Wk.busy(G.cells(ps, 0n, r, ps, os, us), m, G.cells(ps, 0n, r, ps, os, us), 0n, g), facs(ps), X.held(0n, tiles), busy_facs(ps, 0n, m, r, ps, os, us, g, {==}),
    A.le_trans(facs(ps), facs(ts), X.held(0n, tiles), A.le_of_eq(facs(ps), facs(ts), facs_app(ts, ex, V.around_fac(ins, outs, ts))), facs_shift(tiles)))

# One maker, or none, makes no more than top.
def none_more(+rn: Nat, +t: Nat, +d: Nat, +u: Nat, +few: T.Le(u, 1n), +h: T.Le(Nat.mul(rn, t), Nat.mul(d, Nat.mul(1n, Nat.mul(1n, u))))) -> T.Le(Nat.mul(rn, t), d):
  A.le_trans(Nat.mul(rn, t), Nat.mul(d, Nat.mul(1n, Nat.mul(1n, u))), d, h,
    (%Equal.sym(Nat, Nat.mul(1n, Nat.mul(1n, u)), Nat.mul(1n, u), A.one_mul(Nat.mul(1n, u))) : T.Le(Nat.mul(d, _), d)
      (%Equal.sym(Nat, Nat.mul(1n, u), u, A.one_mul(u)) : T.Le(Nat.mul(d, _), d)
        A.le_trans(Nat.mul(d, u), Nat.mul(d, 1n), d, A.mul_le_mul_l(d, u, 1n, few), A.le_of_eq(Nat.mul(d, 1n), d, A.mul_one(d))))))

def coal_top(+rn: Nat, +rp: Nat, +h: T.Le(Nat.mul(rn, 30n), Nat.mul(60n, 1n+rp))) -> T.Le(Nat.mul(rn, 1n), Nat.mul(2n, 1n+rp)):
  %Equal.sym(Nat, Nat.mul(rn, 1n), rn, A.mul_one(rn)) : T.Le(_, Nat.mul(2n, 1n+rp))
  Rate.le_mul_cancel(rn, Nat.mul(2n, 1n+rp), 29n,
    (%A.mul_comm(30n, Nat.mul(2n, 1n+rp)) : T.Le(Nat.mul(rn, 30n), _)
      (%A.mul_assoc(30n, 2n, 1n+rp) : T.Le(Nat.mul(rn, 30n), _)
        h)))

def spore_top(+rn: Nat, +rp: Nat, +h: T.Le(Nat.mul(rn, 100n), Nat.mul(60n, 1n+rp))) -> T.Le(Nat.mul(rn, 5n), Nat.mul(3n, 1n+rp)):
  Rate.le_mul_cancel(Nat.mul(rn, 5n), Nat.mul(3n, 1n+rp), 19n,
    (%A.mul_comm(20n, Nat.mul(rn, 5n)) : T.Le(_, Nat.mul(Nat.mul(3n, 1n+rp), 20n))
      (%C.spin(rn) : T.Le(_, Nat.mul(Nat.mul(3n, 1n+rp), 20n))
        (%A.mul_comm(20n, Nat.mul(3n, 1n+rp)) : T.Le(Nat.mul(rn, 100n), _)
          (%A.mul_assoc(20n, 3n, 1n+rp) : T.Le(Nat.mul(rn, 100n), _)
            h)))))

def too_much(z: C.Goal, w: Rate.Rate, +u: Nat, +few: T.Le(u, 1n), +h: Fl.Fits(Rate.per_tick(w), 1n, orb(z), u)) -> Yes(Rate.is_le(w, C.top(z))):
  match z w:
    case C.Coal{} Rate.Rate{+rn, +rp}:
      coal_top(rn, rp, none_more(rn, 30n, Nat.mul(60n, 1n+rp), u, few, h))
    case C.Spores{} Rate.Rate{+rn, +rp}:
      spore_top(rn, rp, none_more(rn, 100n, Nat.mul(60n, 1n+rp), u, few, h))

def two_or(+z: C.Goal, +w: Rate.Rate, +u: Nat, +more: {Rate.is_le(w, C.top(z)) == False{} : Bool}, +h: Fl.Fits(Rate.per_tick(w), 1n, orb(z), u), o: {Nat.is_lt(u, 2n) == True{} : Bool} | {Nat.is_le(2n, u) == True{} : Bool}) -> T.Le(2n, u):
  match o:
    case Inr{ge}:
      ge
    case Inl{lt}:
      Empty.absurd(T.Le(2n, u), A.true_false(Equal.trans(Bool, True{}, Rate.is_le(w, C.top(z)), False{}, Equal.sym(Bool, Rate.is_le(w, C.top(z)), True{}, too_much(z, w, u, A.succ_le_of_lt(u, 2n, lt), h)), more)))

# ---- The box ----

def eleven(w: Nat, h: Nat, +a: T.Le(2n, w), +b: T.Le(2n, h), +c: T.Le(11n, Nat.mul(w, h))) -> T.Le(12n, Nat.mul(w, h)):
  match w h:
    case 0n h:
      Empty.absurd(T.Le(12n, 0n), M.clash(a))
    case 1n h:
      Empty.absurd(T.Le(12n, Nat.mul(1n, h)), M.clash(a))
    case 2n++i 0n:
      Empty.absurd(T.Le(12n, Nat.mul(2n+i, 0n)), M.clash(b))
    case 2n++i 1n:
      Empty.absurd(T.Le(12n, Nat.mul(2n+i, 1n)), M.clash(b))
    case 2n 2n:
      Empty.absurd(T.Le(12n, 4n), M.clash(c))
    case 2n 3n:
      Empty.absurd(T.Le(12n, 6n), M.clash(c))
    case 2n 4n:
      Empty.absurd(T.Le(12n, 8n), M.clash(c))
    case 2n 5n:
      Empty.absurd(T.Le(12n, 10n), M.clash(c))
    case 3n 2n:
      Empty.absurd(T.Le(12n, 6n), M.clash(c))
    case 3n 3n:
      Empty.absurd(T.Le(12n, 9n), M.clash(c))
    case 4n 2n:
      Empty.absurd(T.Le(12n, 8n), M.clash(c))
    case 5n 2n:
      Empty.absurd(T.Le(12n, 10n), M.clash(c))
    case 2n 6n++j:
      A.mul_le_mul(2n, 2n, 6n, 6n+j, {==}, A.zero_le(j))
    case 3n 4n++j:
      A.mul_le_mul(3n, 3n, 4n, 4n+j, {==}, A.zero_le(j))
    case 4n++i 3n++j:
      A.mul_le_mul(4n, 4n+i, 3n, 3n+j, A.zero_le(i), A.zero_le(j))
    case 6n++i 2n:
      A.mul_le_mul(6n, 6n+i, 2n, 2n, A.zero_le(i), {==})

def summed(+ts: +List<G.Tile>, +ps: +List<W.Pipes>, +area: Nat, +y: Yes(X.all_sided(ts, 2n)), +a: T.Le(2n, X.held(0n, ts)), +b: T.Le(1n, X.held(1n, ts)), +c: T.Le(1n, X.held(2n, ts)), +p: T.Le(1n, X.mass(W.feet(ps))), +o: T.Le(Nat.add(X.mass(W.feet(ps)), X.mass(ts)), area)) -> T.Le(11n, area):
  T.lin(T.Claim{T.K{11n}, T.V{0n}}, [T.Claim{T.K{8n}, T.V{1n}}, T.Claim{T.K{1n}, T.V{2n}}, T.Claim{T.K{1n}, T.V{3n}}, T.Claim{T.K{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{5n}}, T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.V{0n}}],
    [area, Nat.mul(X.held(0n, ts), 4n), X.held(1n, ts), X.held(2n, ts), X.mass(W.feet(ps)), X.mass(ts)], (A.mul_le_mul_r(2n, X.held(0n, ts), 4n, a), (b, (c, (p, (X.counted(ts, 2n, y), (o, Unit{})))))), {==})

def print_twelve(+z: C.Goal, +w: Rate.Rate, +bs: +List<Rate.Rate>, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +ps: +List<W.Pipes>, +ss: +List<W.Source>,
  +laid: Yes(W.laid(C.drinks(z), W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss})), +h: Yes(L.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.Request{C.recipe(z), w, bs})), +both: T.Le(2n, X.held(0n, ts))) -> T.Le(12n, F.area_of(W.around_all(ps, L.bounds(ts)))):
  +rec = {C.recipe(z) : G.Recipe}
  +q = {L.Request{C.recipe(z), w, bs} : L.Request}
  +b = {L.bounds(ts) : B.Bounds}
  +sup = {L.supplied_ok(G.kinds_of(rec), 0n, ins, q) : Bool}
  +front = {Z.left(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), L.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h) : Yes(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}))}
  +rest = {Z.right(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), L.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h) : Yes(L.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup)}
  +kn = {Z.left(L.all_known(ts, rec), G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), front) : Yes(L.all_known(ts, rec))}
  +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
  +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
  +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
  +G2 = {L.inlets_ok(ins, rec, ts, b) && G3 : Bool}
  +G1 = {B.some_outlet(outs) && G2 : Bool}
  +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
  +p0 = {Z.right(B.box_ok(b), G0, Z.left(L.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q), sup, rest)) : Yes(G0)}
  +p1 = {Z.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
  +p2 = {Z.right(B.some_outlet(outs), G2, p1) : Yes(G2)}
  +p3 = {Z.right(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(G3)}
  +p4 = {Z.right(L.outlets_ok(outs, ts, b), G4, p3) : Yes(G4)}
  +p5 = {Z.right(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4) : Yes(G5)}
  +some = {Z.left(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(Nat.is_lt(0n, L.makers(ts)))}
  +sd = {Ps.sides(ts, z, kn) : Yes(X.all_sided(ts, 2n))}
  +pw = {Ps.powers(ts, z, kn, some) : M.Both(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)))}
  +node = {Fz.node_there(ts, Z.linked(grid, ts, Z.granted(B.some_link(grid), L.needs_power(ts), M.snd(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)), pw), Z.left(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4)), Z.right(P.distinct(grid), L.all_nodes(grid, ts), p5))) : T.Le(1n, X.held(1n, ts))}
  +port = {Ps.leaves(outs, ts, b, Z.left(B.some_outlet(outs), G2, p1), Z.left(L.outlets_ok(outs, ts, b), G4, p3)) : T.Le(1n, X.held(2n, ts))}
  +A2 = {G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), G.places_of(G.site(G.Design{G.Layout{wide, high, ts}, ins, outs, grid})))) : Bool}
  +A3 = {W.drinks_ok(C.drinks(z), ss, ps, ts, W.around_all(ps, L.bounds(ts))) : Bool}
  +in = {Z.right(B.box_ok(W.around_all(ps, L.bounds(ts))) && W.ports_out(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, W.around_all(ps, L.bounds(ts))), (A2 && W.links_ok(ps, ps)) && A3, laid) : Yes((A2 && W.links_ok(ps, ps)) && A3)}
  +ap = {Z.left(A2, W.links_ok(ps, ps), Z.left(A2 && W.links_ok(ps, ps), A3, in)) : Yes(A2)}
  +ld = {G.leads(ins, G.shift(ts), G.tlen(G.shift(ts))) : G.Leads}
  +dr = {G.drains(outs, G.shift(ts)) : G.Drains}
  +all = {X.whole(ps, ts, List.append(&2, G.Tile, G.extra_of(ld), List.append(&2, G.Tile, G.drain_extra(dr), List.append(&2, G.Tile, G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr)))), ap) : T.Le(Nat.add(X.mass(W.feet(ps)), X.mass(ts)), F.area_of(W.around_all(ps, L.bounds(ts))))}
  +sum = {summed(ts, ps, F.area_of(W.around_all(ps, L.bounds(ts))), sd, both, node, port, X.one_pipe(ps, Ps.piped(ps, z, ss, ts, W.around_all(ps, L.bounds(ts)), Z.right(A2 && W.links_ok(ps, ps), A3, in))), all) : T.Le(11n, F.area_of(W.around_all(ps, L.bounds(ts))))}
  +rm = {Fz.roomy(ts, 2n, W.around_all(ps, L.bounds(ts)), X.tiles_in(ps, ts, L.bounds(ts), X.in_bounds(ts)), sd, some) : Fz.Roomy(W.around_all(ps, L.bounds(ts)), 2n)}
  %X.area_is(W.around_all(ps, L.bounds(ts))) : T.Le(12n, _)
  eleven(X.wide(W.around_all(ps, L.bounds(ts))), X.high(W.around_all(ps, L.bounds(ts))), M.fst(T.Le(2n, X.wide(W.around_all(ps, L.bounds(ts)))), T.Le(2n, X.high(W.around_all(ps, L.bounds(ts)))), rm), M.snd(T.Le(2n, X.wide(W.around_all(ps, L.bounds(ts)))), T.Le(2n, X.high(W.around_all(ps, L.bounds(ts)))), rm),
    (%Equal.sym(Nat, Nat.mul(X.wide(W.around_all(ps, L.bounds(ts))), X.high(W.around_all(ps, L.bounds(ts)))), F.area_of(W.around_all(ps, L.bounds(ts))), X.area_is(W.around_all(ps, L.bounds(ts)))) : T.Le(11n, _)
      sum))

# A SINGLE PRINT THAT MAKES MORE THAN 2 COAL OR 3/5 OF A SPORE POD A SECOND HAS 12
# TILES OR MORE. Small and large nodes are allowed.
law two_makers:
  for +z: C.Goal
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +there: +List<Rate.Rate>
  for +more: {Rate.is_le(w, C.top(z)) == False{} : Bool}
  for d: W.Wet
  for h: W.works(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, d, 1n)
  Yes(Nat.is_le(12n, Wet.area(d)))

def makers_two(+z: C.Goal, +w: Rate.Rate, +bs: +List<Rate.Rate>, +more: {Rate.is_le(w, C.top(z)) == False{} : Bool}, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>,
  h: L.works(L.Request{C.recipe(z), w, bs}, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, 1n)) -> T.Le(2n, X.held(0n, ts)):
  +u = {N.busy_of(Fl.begin(L.Request{C.recipe(z), w, bs}, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, B.Luck{Nil{}, Nil{}}), 0n) : Nat}
  +two = {two_or(z, w, u, more, Fl.enough(L.Request{C.recipe(z), w, bs}, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, 1n, B.Luck{Nil{}, Nil{}}, 0n, orb(z), orb_single(z), orb_even(z), orb_clock(z), h), A.lt_or_ge(u, 2n)) : T.Le(2n, u)}
  A.le_trans(2n, u, X.held(0n, ts), two, busy_held(C.recipe(z), wide, high, ts, ins, outs, grid, Nil{}, Nil{}, 0n))

def two_makers(z, w, bs, there, more, d, h):
  match d:
    case W.Wet{G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}, +ps, +ss}:
      (+pl, rest) = h
      (+lg, keeps) = rest
      +x = {W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss} : W.Wet}
      +q = {L.Request{C.recipe(z), M.share(w, 0n), L.shares(bs, 0n)} : L.Request}
      print_twelve(z, M.share(w, 0n), L.shares(bs, 0n), wide, high, ts, ins, outs, grid, ps, ss, Z.left(W.laid(C.drinks(z), x), W.enough(C.drinks(z), ss, there, M.share(w, 0n), 0n), pl), lg,
        makers_two(z, w, bs, more, wide, high, ts, ins, outs, grid, (lg, keeps)))
