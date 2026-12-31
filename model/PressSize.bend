import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# No print that makes graphite has fewer than 6 tiles. This follows from the
# rules a print must keep (GenLaw.legal) alone: it holds a press (2x2) and an
# inlet for coal on another block. A box that holds a press and one more tile is
# at least 3x2. The parts about any print are KilnSize's.
# Written by explore/graphite/proof/size.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def size_pick(a: Bool, +n: Nat, +e: Bool, +h: Yes((a && (Nat.is_eq(n, 2n) && e)) || False{})) -> {n == 2n : Nat}:
  match a:
    case True{}:
      A.eq_of_is_eq(n, 2n, Z.left(Nat.is_eq(n, 2n), e, Z.or_out(Nat.is_eq(n, 2n) && e, h)))
    case False{}:
      Empty.absurd({n == 2n : Nat}, M.clash(h))

def press_size(k: G.Maker, h: Yes(L.one_of([Rs.graphite_press()], k))) -> {G.maker_size(k) == 2n : Nat}:
  match k:
    case G.Maker{a0, +a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      size_pick(Nat.is_eq(a0, 0n), a1, Nat.is_eq(a2, 105n) && (Bool.not(Bool.xor(a3, False{})) && (Nat.is_eq(a4, 90n) && (U32.is_eq(a5, 11930465) && (U32.is_eq(a6, 1073741824) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [0n, 2n]) && (Nat.is_eq(a10, 0n) && Nat.is_eq(a11, 1n))))))))), h)

# A press in the print.
def Held(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Yes(Z.stands(ts, x, y))>>

def held_later(+t: G.Tile, +r: +List<G.Tile>, f: Held(r)) -> Held(t <> r):
  (+kx, more) = f
  (+ky, k) = more
  (kx, (ky, Z.or_in(Z.isa(0n, t) && Z.foot(t, kx, ky), Z.stands(r, kx, ky), k)))

def held_here(+k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, +s: {G.maker_size(k) == 2n : Nat}) ->
    Held(G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r):
  (x, (y, Z.or_a(Nat.is_eq(G.maker_size(k), 2n) && (Nat.is_eq(x, x) && Nat.is_eq(y, y)), Z.stands(r, x, y),
    Z.both(Nat.is_eq(G.maker_size(k), 2n), Nat.is_eq(x, x) && Nat.is_eq(y, y), Z.eq_yes(G.maker_size(k), 2n, s), Z.both(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y))))))

# A legal print holds a press.
def press_in(ts: +List<G.Tile>, +kn: Yes(L.all_known(ts, Rs.graphite())), +some: Yes(Nat.is_lt(0n, L.makers(ts)))) -> Held(ts):
  match ts:
    case Nil{}:
      Empty.absurd(Held(Nil{}), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_here(k, x, y, rot, item, to, links, r, press_size(k, Z.left(L.one_of([Rs.graphite_press()], k), L.set_ok(item, Rs.graphite()), Z.left(L.one_of([Rs.graphite_press()], k) && L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn))))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Node{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Large{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Armored{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Junction{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Phase{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Router{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Driver{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      held_later(G.Tile{G.Void{}, x, y, rot, item, to, links}, r, press_in(r, Z.right(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some))

# ---- The box ----

def big(+w: Nat, +h: Nat, +m: Nat, +n: Nat, +a: Yes(Nat.is_le(m, w)), +b: Yes(Nat.is_le(n, h)), +c: Yes(Nat.is_le(6n, Nat.mul(m, n))), +l: Yes(Nat.is_lt(Nat.mul(w, h), 6n))) -> Empty:
  A.lt_not_le(Nat.mul(w, h), 6n, l, A.le_trans(6n, Nat.mul(m, n), Nat.mul(w, h), c, A.mul_le_mul(m, w, n, h, a, b)))

def shape(w: Nat, h: Nat, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, +a: Yes(Nat.is_lt(1n+kx, w)), +b: Yes(Nat.is_lt(1n+ky, h)), +l: Yes(Nat.is_lt(Nat.mul(w, h), 6n)), +f: Z.Free(w, h, kx, ky, x, y)) -> Empty:
  match w h:
    case 0n h:
      A.not_lt_zero(1n+kx, a)
    case 1n h:
      A.not_lt_zero(kx, a)
    case 2n++i 0n:
      A.not_lt_zero(1n+ky, b)
    case 2n++i 1n:
      A.not_lt_zero(ky, b)
    case 2n 2n:
      Z.full2(kx, ky, x, y, a, b, f)
    case 2n 3n++j:
      big(2n, 3n+j, 2n, 3n, {==}, A.zero_le(j), {==}, l)
    case 3n++i 2n++j:
      big(3n+i, 2n+j, 3n, 2n, A.zero_le(i), A.zero_le(j), {==}, l)

# A box around a press and a tile beside it.
def crowded(b: B.Bounds, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, +k: Yes(Z.cell_in(b, kx, ky)), +c: Yes(Z.cell_in(b, 1n+kx, 1n+ky)), +s: Z.Site(b, kx, ky, x, y), +small: Yes(Nat.is_lt(F.area_of(b), 6n))) -> Empty:
  match b:
    case B.Bounds{+l, +d, +r, +t}:
      shape(Nat.sub(r, l), Nat.sub(t, d), Nat.sub(kx, l), Nat.sub(ky, d), Nat.sub(x, l), Nat.sub(y, d),
        (%Z.suc_sub(l, kx, Z.in_l(l, d, r, t, kx, ky, k)) : Yes(Nat.is_lt(_, Nat.sub(r, l))); Z.lt_sub(l, 1n+kx, r, Z.in_l(l, d, r, t, 1n+kx, 1n+ky, c), Z.in_r(l, d, r, t, 1n+kx, 1n+ky, c))),
        (%Z.suc_sub(d, ky, Z.in_d(l, d, r, t, kx, ky, k)) : Yes(Nat.is_lt(_, Nat.sub(t, d))); Z.lt_sub(d, 1n+ky, t, Z.in_d(l, d, r, t, 1n+kx, 1n+ky, c), Z.in_t(l, d, r, t, 1n+kx, 1n+ky, c))),
        small, Z.freed(l, d, r, t, kx, ky, x, y, k, s))

def ended(b: Bool, +n: Nat, e: {Nat.is_le(6n, n) == b : Bool}, f: Yes(Nat.is_lt(n, 6n)) -> Empty) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), f(A.lt_of_le_false(6n, n, e)))

def twice_used(w: R.Rate, h: Yes(Nat.is_lt(0n, R.num(w)))) -> Yes(Nat.is_lt(0n, R.num(L.times(R.Rate{2n, 0n}, w)))):
  match w:
    case R.Rate{0n, +p}:
      h
    case R.Rate{1n+n, +p}:
      {==}

def final(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, held: Held(ts), coal: Z.Source(ins, ts, L.bounds(ts), 1n), +ap: Yes(G.apart(G.shift(ts))), +small: Yes(Nat.is_lt(F.area_of(L.bounds(ts)), 6n))) -> Empty:
  (+kx, h1) = held
  (+ky, +k) = h1
  (+x, a1) = coal
  (+y, a2) = a1
  (+f, a3) = a2
  (h, c) = a3
  (+at, out) = c
  crowded(L.bounds(ts), kx, ky, x, y,
    Z.in_box(0n, ts, kx, ky, Z.under(ts, kx, ky, kx, ky, k, Z.both(M.inside(kx, kx, 2n), M.inside(ky, ky, 2n), Z.first_in(kx), Z.first_in(ky)))),
    Z.in_box(0n, ts, 1n+kx, 1n+ky, Z.under(ts, kx, ky, 1n+kx, 1n+ky, k, Z.both(M.inside(1n+kx, kx, 2n), M.inside(1n+ky, ky, 2n), Z.corner_in(kx), Z.corner_in(ky)))),
    Z.site_at(2n, ts, kx, ky, x, y, ap, {==}, {==}, k, at), small)

# EVERY PRINT THAT MAKES GRAPHITE HAS 6 TILES OR MORE. d: a design that keeps the
# rules for one copy's share w of the graphite and any budget bs, w not zero. How
# well it keeps up plays no part.
law six:
  for +d: G.Design
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Yes(Nat.is_lt(0n, R.num(w)))
  for +h: Yes(L.legal(d, L.Request{Rs.graphite(), w, bs}))
  Yes(Nat.is_le(6n, F.area_of(L.bounds(G.tiles_of(d)))))

def six(d, w, bs, want, h):
  match d:
    case G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}:
      +d1 = {G.Design{G.Layout{wide, high, ts}, ins, outs, grid} : G.Design}
      +rec = {Rs.graphite() : G.Recipe}
      +q = {L.Request{Rs.graphite(), w, bs} : L.Request}
      +b = {L.bounds(ts) : B.Bounds}
      +front = {Z.left(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(2n, 0n, ins, q), h) : Yes(L.all_known(ts, rec) && G.placed(d1))}
      +rest = {Z.right(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(2n, 0n, ins, q), h) : Yes(L.ports_ok(d1, q) && L.supplied_ok(2n, 0n, ins, q))}
      +sup = {Z.right(L.ports_ok(d1, q), L.supplied_ok(2n, 0n, ins, q), rest) : Yes(L.supplied_ok(2n, 0n, ins, q))}
      +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
      +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
      +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
      +G2 = {L.inlets_ok(ins, rec, ts, b) && G3 : Bool}
      +G1 = {B.some_outlet(outs) && G2 : Bool}
      +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
      +p0 = {Z.right(B.box_ok(b), G0, Z.left(L.ports_ok(d1, q), L.supplied_ok(2n, 0n, ins, q), rest)) : Yes(G0)}
      +p1 = {Z.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
      +p2 = {Z.right(B.some_outlet(outs), G2, p1) : Yes(G2)}
      +one = {L.within(ins, 1n, S.nth_rate(bs, 1n)) && L.enough(ins, 1n, L.use(q, 1n)) : Bool}
      ended(Nat.is_le(6n, F.area_of(b)), F.area_of(b), {==}, small =>
        final(ts, ins, press_in(ts, Z.left(L.all_known(ts, rec), G.placed(d1), front), Z.left(Nat.is_lt(0n, L.makers(ts)), G1, p0)),
          Z.supply(ins, ts, q, 1n, Z.left(L.inlets_ok(ins, rec, ts, b), G3, p2), twice_used(w, want), Z.left(one, True{}, sup)),
          Z.apart_print(ts, ins, outs, grid, Z.right(G.all_modelled(ts), G.apart(G.places_of(G.site(d1))), Z.right(L.all_known(ts, rec), G.placed(d1), front))), small))
