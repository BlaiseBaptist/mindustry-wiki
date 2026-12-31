import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorFlow.bend as O
import ./FloorMade.bend as D
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorSums.bend as U
import ./FloorTick.bend as K
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# ENOUGH MACHINES (enough): a print that keeps a request has enough machines
# that something hands to, for the goods it must deliver. FloorTick bounds what
# a tick delivers; here that is added up over an endless flood of supply.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- Any number of ticks ----

def after_fine(s: G.State, +k: FF.Orb, y: Yes(FF.clean(FF.state_cells(s), k))) -> Yes(FF.clean(W.cells_of(s), k)):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

def to_fine(s: G.State, +k: FF.Orb, y: Yes(FF.clean(W.cells_of(s), k))) -> Yes(FF.clean(FF.state_cells(s), k)):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

# What a tick (r) leaves for the next, with e still to come from there.
def one_more(r: G.After, +m: G.Plant, +k: FF.Orb, +u: D.Crew, +c: Nat, +p: Nat, +t: Nat, +n: Nat, +e: Nat, +y: K.Done(r, k, u, Nat.add(c, p), n),
  f: Le(K.turns_in(u, L.live_state(G.after(m, r))), n) -> Le(Nat.mul(D.ticks(k), e), Nat.add(K.cells_in(k, L.live_state(G.after(m, r))), Nat.mul(t, p)))) ->
    Le(Nat.mul(D.ticks(k), Nat.add(G.report_of(r), e)), Nat.add(c, Nat.add(p, Nat.mul(t, p)))):
  match r:
    case G.After{+s, +sold}:
      +tk = {D.ticks(k) : Nat}
      +c2 = {K.cells_in(k, s) : Nat}
      +a = {Nat.mul(sold, tk) : Nat}
      +y1 = {R.and_l(Nat.is_le(Nat.add(a, c2), Nat.add(c, p)), Nat.is_le(K.turns_in(u, s), n), y) : Le(Nat.add(a, c2), Nat.add(c, p))}
      +y2 = {R.and_r(Nat.is_le(Nat.add(a, c2), Nat.add(c, p)), Nat.is_le(K.turns_in(u, s), n), y) : Le(K.turns_in(u, s), n)}
      +z = {f(y2) : Le(Nat.mul(tk, e), Nat.add(c2, Nat.mul(t, p)))}
      +q = {Nat.mul(tk, e) : Nat}
      +tp = {Nat.mul(t, p) : Nat}
      %Equal.sym(Nat, Nat.mul(tk, Nat.add(sold, e)), Nat.add(Nat.mul(tk, sold), q), A.mul_add(tk, sold, e)) : Le(_, Nat.add(c, Nat.add(p, tp)))
      %A.mul_comm(sold, tk) : Le(Nat.add(_, q), Nat.add(c, Nat.add(p, tp)))
      A.le_trans(Nat.add(a, q), Nat.add(a, Nat.add(c2, tp)), Nat.add(c, Nat.add(p, tp)), A.add_le_add_l(a, q, Nat.add(c2, tp), z),
        U.by([a, c2, c, p, tp], U.P{U.V{0n}, U.P{U.V{1n}, U.V{4n}}}, U.P{U.V{2n}, U.P{U.V{3n}, U.V{4n}}}, U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}, {==}, y1))

# WHAT A PRINT DELIVERS IS MADE BY THE MACHINES THAT MAY WORK. w: any arrivals;
# ms: marks that hold at the start; n: at least the visits of machines marked May
# in a tick. Every item delivered costs k's ticks of such a machine's time, for
# the count it makes at once, beyond what was inside at the start.
law all_ticks:
  for w: +List<S.Haul>
  for +k: FF.Orb
  for +parts: +List<G.Part>
  for +ms: +List<W.Mark>
  for +feeds: +List<G.Feed>
  for +gauge: Nat
  for +s: G.State
  for +g: Nat
  for +n: Nat
  for +l: Le(K.turns_in(D.Crew{parts, ms}, s), n)
  for +ev: Yes(O.even(k))
  for +ck: Yes(FF.clock(k))
  for +tm: Yes(FF.all_timed(parts, k))
  for +ne: Yes(K.others(feeds, D.goal(k)))
  for +fc: Yes(FF.clean(W.cells_of(s), k))
  for +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g))
  Le(Nat.mul(D.ticks(k), L.gained(~G.report, w, G.Plant{parts, feeds, gauge}, s)), Nat.add(K.cells_in(k, s), Nat.mul(S.ticks(w), Nat.mul(D.count(k), n))))

def all_ticks(w, k, parts, ms, feeds, gauge, s, g, n, l, ev, ck, tm, ne, fc, sy):
  match w:
    case Nil{}:
      %Equal.sym(Nat, Nat.mul(D.ticks(k), 0n), 0n, A.mul_zero(D.ticks(k))) : Le(_, Nat.add(K.cells_in(k, s), 0n))
      A.zero_le(Nat.add(K.cells_in(k, s), 0n))
    case Con{S.Haul{+bs}, +rest}:
      +u = {D.Crew{parts, ms} : D.Crew}
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +f2 = {L.loaded(feeds, bs) : +List<G.Feed>}
      +m2 = {G.Plant{parts, f2, gauge} : G.Plant}
      +c = {K.cells_in(k, s) : Nat}
      +p = {Nat.mul(D.count(k), n) : Nat}
      +s2 = {L.after(m, S.Haul{bs}, s) : G.State}
      one_more(G.tick(m2, s), m2, k, u, c, p, S.ticks(rest), n, L.gained(~G.report, rest, m, s2),
        K.tick_in(k, parts, ms, f2, gauge, s, g, Nat.add(c, p), n, A.le_refl(Nat.add(c, p)), l, ev, ck, tm, K.loaded_others(feeds, bs, D.goal(k), ne), fc, K.say_loaded(ms, parts, feeds, gauge, bs, W.cells_of(s), 0n, g, sy)),
        z => all_ticks(rest, k, parts, ms, feeds, gauge, s2, g, n, z, ev, ck, tm, ne,
          after_fine(s2, k, FF.step_fine(m, S.Haul{bs}, s, k, ck, tm, to_fine(s, k, fc))), W.say_step(ms, m, S.Haul{bs}, s, 0n, g, sy)))

# ---- The machines at the start ----

# A kind of machine as the counting needs it.
def right_kind(+m: G.Maker, +k: FF.Orb) -> Bool:
  Bool.and(FF.is_kind(m, k), Nat.is_eq(G.ticks_of(m), D.ticks(k)))

def kinds_right(ms: +List<G.Maker>, +k: FF.Orb) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case Con{m, r}:
      Bool.and(right_kind(m, k), kinds_right(r, k))

def block_right(b: G.Block, +k: FF.Orb) -> Bool:
  match b:
    case G.Factory{m}:
      right_kind(m, k)
    case o:
      True{}

def tiles_right(ts: +List<G.Tile>, +k: FF.Orb) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(block_right(G.block_of(t), k), tiles_right(r, k))

def one_right(ks: +List<G.Maker>, +m: G.Maker, +k: FF.Orb, +o: Yes(L.one_of(ks, m)), +h: Yes(kinds_right(ks, k))) -> Yes(right_kind(m, k)):
  match ks:
    case Nil{}:
      Empty.absurd(Yes(right_kind(m, k)), M.clash(o))
    case Con{+a, +r}:
      T.either(L.same_maker(m, a), L.one_of(r, m), Yes(right_kind(m, k)), o,
        z => (%Equal.sym(G.Maker, m, a, V.maker_sound(m, a, z)) : Yes(right_kind(_, k)); R.and_l(right_kind(a, k), kinds_right(r, k), h)),
        z => one_right(r, m, k, z, R.and_r(right_kind(a, k), kinds_right(r, k), h)))

def known_right(b: G.Block, +r: G.Recipe, +k: FF.Orb, +y: Yes(L.known(b, r)), +h: Yes(kinds_right(G.makers_of(r), k))) -> Yes(block_right(b, k)):
  match b:
    case G.Factory{+m}:
      one_right(G.makers_of(r), m, k, y, h)
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def shift_right(ts: +List<G.Tile>, +r: G.Recipe, +k: FF.Orb, +y: Yes(L.all_known(ts, r)), +h: Yes(kinds_right(G.makers_of(r), k))) -> Yes(tiles_right(G.shift(ts), k)):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, x, yy, rot, +set, to, links}, +rest}:
      R.and_i(block_right(b, k), tiles_right(G.shift(rest), k),
        known_right(b, r, k, R.and_l(L.known(b, r), L.set_ok(set, r), R.and_l(Bool.and(L.known(b, r), L.set_ok(set, r)), L.all_known(rest, r), y)), h),
        shift_right(rest, r, k, R.and_r(Bool.and(L.known(b, r), L.set_ok(set, r)), L.all_known(rest, r), y), h))

def plain_right(b: G.Block, +k: FF.Orb, y: Yes(Bool.not(V.is_fac(b)))) -> Yes(block_right(b, k)):
  match b:
    case G.Factory{+m}:
      Empty.absurd(Yes(right_kind(m, k)), M.clash(y))
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def none_right(b: +List<G.Tile>, +k: FF.Orb, +y: Yes(V.no_fac(b))) -> Yes(tiles_right(b, k)):
  match b:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      R.and_i(block_right(G.block_of(t), k), tiles_right(r, k), plain_right(G.block_of(t), k, R.and_l(Bool.not(V.tile_fac(t)), V.no_fac(r), y)), none_right(r, k, R.and_r(Bool.not(V.tile_fac(t)), V.no_fac(r), y)))

def app_right(a: +List<G.Tile>, +b: +List<G.Tile>, +k: FF.Orb, +x: Yes(tiles_right(a, k)), +y: Yes(V.no_fac(b))) -> Yes(tiles_right(V.app(a, b), k)):
  match a:
    case Nil{}:
      none_right(b, k, y)
    case Con{+t, +r}:
      R.and_i(block_right(G.block_of(t), k), tiles_right(V.app(r, b), k), R.and_l(block_right(G.block_of(t), k), tiles_right(r, k), x), app_right(r, b, k, R.and_r(block_right(G.block_of(t), k), tiles_right(r, k), x), y))

# ---- Their parts keep the machine's own time ----

def u32_refl(+x: Nat, +y: Nat, e: Yes(Nat.is_eq(x, y))) -> Yes(U32.is_eq(U32.from_nat(x), U32.from_nat(y))):
  %A.eq_of_is_eq(x, y, e) : Yes(U32.is_eq(U32.from_nat(x), U32.from_nat(_)))
  M.u32_same(U32.from_nat(x))

def part_timed(b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +k: FF.Orb, y: Yes(block_right(b, k)), +e: Yes(Nat.is_eq(G.goal_of(r), D.goal(k)))) ->
    Yes(FF.timed(Some{G.part_of(b, rot, it, t, r, M.Nominal{}, ps, i, on, ws)}, k)):
  match b k:
    case G.Factory{+m} FF.Orb{+goal, +count, +ticks, +whole}:
      u32_refl(G.ticks_of(m), ticks, R.and_r(FF.is_kind(m, FF.Orb{goal, count, ticks, whole}), Nat.is_eq(G.ticks_of(m), ticks), y))
    case G.Void{} FF.Orb{+goal, +count, +ticks, +whole}:
      e
    case G.Node{} k:
      {==}
    case G.Large{} k:
      {==}
    case G.Conveyor{} k:
      {==}
    case G.Titanium{} k:
      {==}
    case G.Armored{} k:
      {==}
    case G.Plastanium{} k:
      {==}
    case G.Junction{} k:
      {==}
    case G.Bridge{} k:
      {==}
    case G.Phase{} k:
      {==}
    case G.Sorter{} k:
      {==}
    case G.Inverted{} k:
      {==}
    case G.Router{} k:
      {==}
    case G.Distributor{} k:
      {==}
    case G.Overflow{} k:
      {==}
    case G.Underflow{} k:
      {==}
    case G.Unloader{} k:
      {==}
    case G.Driver{} k:
      {==}

def parts_timed(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +k: FF.Orb, +y: Yes(tiles_right(qs, k)), +e: Yes(Nat.is_eq(G.goal_of(r), D.goal(k)))) -> Yes(FF.all_timed(G.parts(qs, i, r, ps, M.Nominal{}, on, os), k)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      R.and_i(FF.timed(Some{G.part_of(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, M.Nominal{}, ps, i, B.bool_at(on, i), ws)}, k), FF.all_timed(G.parts(rest, 1n+i, r, ps, M.Nominal{}, on, os), k),
        part_timed(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, ps, i, B.bool_at(on, i), ws, k, R.and_l(block_right(G.block_of(t), k), tiles_right(rest, k), y), e),
        parts_timed(rest, 1n+i, r, ps, on, os, k, R.and_r(block_right(G.block_of(t), k), tiles_right(rest, k), y), e))

def stacked_timed(tray: Bool, +p: G.Part, +dock: B.Dock, +front: Maybe<&2, Nat>, +ws: +List<B.Way>, +k: FF.Orb, y: Yes(FF.timed(Some{p}, k))) -> Yes(FF.timed(Some{G.stacked(tray, p, dock, front, ws)}, k)):
  match tray:
    case True{}:
      {==}
    case False{}:
      y

def stacks_timed(xs: +List<G.Part>, +i: Nat, +ps: +List<G.Tile>, +rs: +List<B.Ring>, +ds: +List<B.Dock>, +k: FF.Orb, +y: Yes(FF.all_timed(xs, k))) -> Yes(FF.all_timed(G.stacks(xs, i, ps, rs, ds), k)):
  match xs:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +q = {G.stacked(G.is_tray(ps, Some{i}), p, B.dock_at(ds, Some{i}), B.pick4(B.four(B.ring_at(rs, i)), G.rot_at(ps, Some{i})), B.ring_at(rs, i)) : G.Part}
      R.and_i(FF.timed(Some{q}, k), FF.all_timed(G.stacks(r, 1n+i, ps, rs, ds), k),
        stacked_timed(G.is_tray(ps, Some{i}), p, B.dock_at(ds, Some{i}), B.pick4(B.four(B.ring_at(rs, i)), G.rot_at(ps, Some{i})), B.ring_at(rs, i), k, R.and_l(FF.timed(Some{p}, k), FF.all_timed(r, k), y)),
        stacks_timed(r, 1n+i, ps, rs, ds, k, R.and_r(FF.timed(Some{p}, k), FF.all_timed(r, k), y)))

def trays_timed(any: Bool, +xs: +List<G.Part>, +ps: +List<G.Tile>, +os: +List<B.Row>, +k: FF.Orb, +y: Yes(FF.all_timed(xs, k))) -> Yes(FF.all_timed(G.trays(any, xs, ps, os), k)):
  match any:
    case False{}:
      y
    case True{}:
      stacks_timed(xs, 0n, ps, G.rings(ps, 0n, ps, os), B.docks_of(G.docks(ps, os)), k, y)

# ---- Their cells start clean ----

def flips_right(rot: Game.Rot, +k: FF.Orb) -> Yes(FF.fine(G.flips_of(rot), k)):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def cell_right(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +us: +List<Nat>, +k: FF.Orb, y: Yes(block_right(b, k)), +z: Yes(FF.in_time(k, 0))) -> Yes(FF.fine(G.fresh(b, rot, r, ws, us), k)):
  match b:
    case G.Factory{+m}:
      R.and_i(FF.is_kind(m, k), FF.in_time(k, 0), R.and_l(FF.is_kind(m, k), Nat.is_eq(G.ticks_of(m), D.ticks(k)), y), z)
    case G.Sorter{}:
      flips_right(rot, k)
    case G.Inverted{}:
      flips_right(rot, k)
    case G.Overflow{}:
      flips_right(rot, k)
    case G.Underflow{}:
      flips_right(rot, k)
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def cells_right(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +k: FF.Orb, +y: Yes(tiles_right(qs, k)), +z: Yes(FF.in_time(k, 0))) -> Yes(FF.clean(G.cells(qs, i, r, ps, os, us), k)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      R.and_i(FF.fine(G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i)), k), FF.clean(G.cells(rest, 1n+i, r, ps, os, us), k),
        cell_right(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i), k, R.and_l(block_right(G.block_of(t), k), tiles_right(rest, k), y), z),
        cells_right(rest, 1n+i, r, ps, os, us, k, R.and_r(block_right(G.block_of(t), k), tiles_right(rest, k), y), z))

# ---- Each is visited once a tick ----

def worth_le(b: Bool, +n: Nat) -> Le(D.worth(b, n), n):
  match b:
    case True{}:
      A.zero_le(n)
    case False{}:
      A.le_refl(n)

def nth_marks(n: Nat, j: Nat, +m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat, l: Yes(Nat.is_lt(j, n))) -> {D.nth_mark(W.marks(n, m, cs, k, g), j) == W.one(W.mark(m, cs, Nat.add(j, k), g)) : Nat}:
  match n j:
    case 0n +j:
      Empty.absurd({D.nth_mark(Nil{}, j) == W.one(W.mark(m, cs, Nat.add(j, k), g)) : Nat}, A.lt_not_le(j, 0n, l, A.zero_le(j)))
    case 1n+p 0n:
      {==}
    case 1n+p 1n++q:
      %A.add_succ(q, k) : {D.nth_mark(W.marks(p, m, cs, 1n+k, g), q) == W.one(W.mark(m, cs, _, g)) : Nat}
      nth_marks(p, q, m, cs, 1n+k, g, l)

def cons_turns(b: Bool, +u: D.Crew, +i: Nat, +js: +List<Nat>) -> Le(D.turns(u, B.cons_nat(b, i, js)), Nat.add(D.turn_of(u, i), D.turns(u, js))):
  match b:
    case True{}:
      A.le_refl(D.turns(u, i <> js))
    case False{}:
      A.le_add_l(D.turn_of(u, i), D.turns(u, js))

def nth_eq(+z: Nat, +i: Nat, +m: G.Plant, +cs: +List<G.Cell>, +g: Nat, +l: Yes(Nat.is_lt(i, z))) -> {D.nth_mark(W.marks(z, m, cs, 0n, g), i) == W.one(W.mark(m, cs, i, g)) : Nat}:
  %A.add_zero(i) : {D.nth_mark(W.marks(z, m, cs, 0n, g), i) == W.one(W.mark(m, cs, _, g)) : Nat}
  nth_marks(z, i, m, cs, 0n, g, l)

def order_turns(qs: +List<G.Tile>, +i: Nat, +z: Nat, +parts: +List<G.Part>, +m: G.Plant, +cs: +List<G.Cell>, +g: Nat, +e: {Nat.add(G.tlen(qs), i) == z : Nat}) ->
    Le(D.turns(D.Crew{parts, W.marks(z, m, cs, 0n, g)}, G.order(qs, i)), W.mays(W.marks(G.tlen(qs), m, cs, i, g))):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ms = {W.marks(z, m, cs, 0n, g) : +List<W.Mark>}
      +u = {D.Crew{parts, ms} : D.Crew}
      +js = {G.order(rest, 1n+i) : +List<Nat>}
      +a = {W.one(W.mark(m, cs, i, g)) : Nat}
      +lt = {(%e : Yes(Nat.is_lt(i, _)); A.lt_of_succ_le(i, 1n+Nat.add(G.tlen(rest), i), A.le_add_l(G.tlen(rest), i))) : Yes(Nat.is_lt(i, z))}
      +h = {(%nth_eq(z, i, m, cs, g, lt) : Le(D.turn_of(u, i), _); worth_le(D.is_track(List.get(&2, G.Part, parts, i)), D.nth_mark(ms, i))) : Le(D.turn_of(u, i), a)}
      A.le_trans(D.turns(u, B.cons_nat(G.updates(G.block_of(t)), i, js)), Nat.add(D.turn_of(u, i), D.turns(u, js)), Nat.add(a, W.mays(W.marks(G.tlen(rest), m, cs, 1n+i, g))),
        cons_turns(G.updates(G.block_of(t)), u, i, js),
        A.add_le_add(D.turn_of(u, i), a, D.turns(u, js), W.mays(W.marks(G.tlen(rest), m, cs, 1n+i, g)), h,
          order_turns(rest, 1n+i, z, parts, m, cs, g, Equal.trans(Nat, Nat.add(G.tlen(rest), 1n+i), 1n+Nat.add(G.tlen(rest), i), z, A.add_succ(G.tlen(rest), i), e))))

# ---- Nothing of the goal comes in ----

def differs(b: Bool, +it: Nat, +g: Nat, +r: G.Recipe, e: {Nat.is_eq(it, g) == b : Bool}, i: Yes(L.is_input(r, it)), n: Yes(Bool.not(L.is_input(r, g)))) -> Yes(Bool.not(b)):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(Yes(False{}), R.not_both(L.is_input(r, g), (%A.eq_of_is_eq(it, g, e) : Yes(L.is_input(r, _)); i), n))

def ins_other(ins: +List<G.Inlet>, +g: Nat) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{G.Inlet{x, y, from, item, rate}, rest}:
      Bool.and(Bool.not(Nat.is_eq(item, g)), ins_other(rest, g))

def inlet_other(s: Maybe<&2, G.Spot>, +r: G.Recipe, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +g: Nat, h: Yes(L.inlet_at(s, r, b, x, y, from, item, rate)), n: Yes(Bool.not(L.is_input(r, g)))) -> Yes(Bool.not(Nat.is_eq(item, g))):
  match s:
    case None{}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, g))), M.clash(h))
    case Some{G.Spot{k, G.Tile{+blk, tx, ty, rot, set, to, links}}}:
      differs(Nat.is_eq(item, g), item, g, r, {==}, M.left(L.is_input(r, item), Rate.is_le(rate, L.carries(blk)),
        M.right(B.looks_out(b, x, y, from), L.is_input(r, item) && Rate.is_le(rate, L.carries(blk)),
          M.right(L.is_port(blk), B.looks_out(b, x, y, from) && (L.is_input(r, item) && Rate.is_le(rate, L.carries(blk))), h))), n)

def inlets_other(ins: +List<G.Inlet>, +r: G.Recipe, +tiles: +List<G.Tile>, +b: B.Bounds, +g: Nat, +h: Yes(L.inlets_ok(ins, r, tiles, b)), +n: Yes(Bool.not(L.is_input(r, g)))) -> Yes(ins_other(ins, g)):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +a = {L.inlet_at(G.find(tiles, 0n, x, y), r, b, x, y, from, item, rate) : Bool}
      M.joined(Bool.not(Nat.is_eq(item, g)), ins_other(rest, g), inlet_other(G.find(tiles, 0n, x, y), r, b, x, y, from, item, rate, g, M.left(a, L.inlets_ok(rest, r, tiles, b), h), n),
        inlets_other(rest, r, tiles, b, g, M.right(a, L.inlets_ok(rest, r, tiles, b), h), n))

def lead_other(l: G.Lead, +g: Nat) -> Bool:
  match l:
    case G.Lead{item, entry, at, dir, rate}:
      Bool.not(Nat.is_eq(item, g))

def leads_other(ls: +List<G.Lead>, +g: Nat) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{l, r}:
      Bool.and(lead_other(l, g), leads_other(r, g))

def led_other(e: G.Entry, s: Maybe<&2, G.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +rest: G.Leads, +k2: Nat, +g: Nat, +a: Yes(Bool.not(Nat.is_eq(item, g))), +b: Yes(leads_other(G.leads_of(rest), g))) ->
    Yes(leads_other(G.leads_of(G.join(G.led(e, s, k, x, y, from, item, rate), k2, rest)), g)):
  match e rest:
    case G.Direct{} G.Leads{+es, +ls, +gs}:
      M.joined(Bool.not(Nat.is_eq(item, g)), leads_other(ls, g), a, b)
    case G.Pushed{c} G.Leads{+es, +ls, +gs}:
      M.joined(Bool.not(Nat.is_eq(item, g)), leads_other(ls, g), a, b)
    case G.Beamed{+c} G.Leads{+es, +ls, +gs}:
      M.joined(Bool.not(Nat.is_eq(item, g)), leads_other(ls, g), a, b)

def all_other(ins: +List<G.Inlet>, +tiles: +List<G.Tile>, +k: Nat, +g: Nat, +h: Yes(ins_other(ins, g))) -> Yes(leads_other(G.leads_of(G.leads(ins, tiles, k)), g)):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +sp = {G.find(tiles, 0n, 4n+x, 4n+y) : Maybe<&2, G.Spot>}
      +l = {G.led(G.entry_kind(sp, from, rate), sp, k, 4n+x, 4n+y, from, item, rate) : G.Led}
      +q = {Bool.not(Nat.is_eq(item, g)) : Bool}
      led_other(G.entry_kind(sp, from, rate), sp, k, 4n+x, 4n+y, from, item, rate, G.leads(rest, tiles, G.next(l, k)), k, g,
        M.left(q, ins_other(rest, g), h), all_other(rest, tiles, G.next(l, k), g, M.right(q, ins_other(rest, g), h)))

def keep_other(yes: Bool, +l: G.Lead, +rest: +List<G.Lead>, +g: Nat, a: Yes(lead_other(l, g)), +b: Yes(leads_other(rest, g))) -> Yes(leads_other(G.keep(yes, l, rest), g)):
  match yes:
    case True{}:
      M.joined(lead_other(l, g), leads_other(rest, g), a, b)
    case False{}:
      b

def group_other(ls: +List<G.Lead>, +item: Nat, +want: Bool, +g: Nat, +h: Yes(leads_other(ls, g))) -> Yes(leads_other(G.group(ls, item, want), g)):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +rest}:
      keep_other(Bool.not(Bool.xor(Nat.is_eq(G.lead_item(l), item), want)), l, G.group(rest, item, want), g, M.left(lead_other(l, g), leads_other(rest, g), h),
        group_other(rest, item, want, g, M.right(lead_other(l, g), leads_other(rest, g), h)))

def both_other(a: +List<G.Lead>, +b: +List<G.Lead>, +g: Nat, +x: Yes(leads_other(a, g)), +y: Yes(leads_other(b, g))) -> Yes(leads_other(List.append(&2, G.Lead, a, b), g)):
  match a:
    case Nil{}:
      y
    case Con{+l, +r}:
      M.joined(lead_other(l, g), leads_other(List.append(&2, G.Lead, r, b), g), M.left(lead_other(l, g), leads_other(r, g), x), both_other(r, b, g, M.right(lead_other(l, g), leads_other(r, g), x), y))

def feeds_other(ls: +List<G.Lead>, +k: Nat, +g: Nat, +h: Yes(leads_other(ls, g))) -> Yes(K.others(G.feeds_of(ls, k), g)):
  match ls:
    case Nil{}:
      {==}
    case Con{G.Lead{+item, entry, at, dir, rate}, +rest}:
      +q = {Bool.not(Nat.is_eq(item, g)) : Bool}
      M.joined(q, K.others(G.feeds_of(rest, 1n+k), g), M.left(q, leads_other(rest, g), h), feeds_other(rest, 1n+k, g, M.right(q, leads_other(rest, g), h)))

def site_other(+ins: +List<G.Inlet>, +ts: +List<G.Tile>, +z: Nat, +g: Nat, +h: Yes(ins_other(ins, g))) -> Yes(K.others(V.feeds_at(ins, ts, z), g)):
  +ls = {G.leads_of(G.leads(ins, ts, G.tlen(ts))) : +List<G.Lead>}
  +c = {all_other(ins, ts, G.tlen(ts), g, h) : Yes(leads_other(ls, g))}
  feeds_other(G.grouped(ls), z, g, both_other(G.group(ls, G.first_item(ls), True{}), G.group(ls, G.first_item(ls), False{}), g, group_other(ls, G.first_item(ls), True{}, g, c), group_other(ls, G.first_item(ls), False{}, g, c)))

def legal_other(d: G.Design, +q: L.Request, +g: Nat, +h: Yes(L.legal(d, q)), +n: Yes(Bool.not(L.is_input(L.recipe_of(q), g)))) -> Yes(ins_other(L.inlets(d), g)):
  match d:
    case G.Design{G.Layout{+w, +h0, +tiles}, +ins, +outs, +grid}:
      +d0 = {G.Design{G.Layout{w, h0, tiles}, ins, outs, grid} : G.Design}
      +b = {L.bounds(tiles) : B.Bounds}
      +r = {L.recipe_of(q) : G.Recipe}
      +e = {(B.some_link(grid) || Bool.not(L.needs_power(tiles))) && (P.distinct(grid) && L.all_nodes(grid, tiles)) : Bool}
      +o = {L.outlets_ok(outs, tiles, b) && e : Bool}
      +i = {L.inlets_ok(ins, r, tiles, b) && o : Bool}
      +p = {M.left(L.ports_ok(d0, q), L.supplied_ok(G.kinds_of(r), 0n, ins, q), M.right(L.all_known(tiles, r) && G.placed(d0), L.ports_ok(d0, q) && L.supplied_ok(G.kinds_of(r), 0n, ins, q), h)) : Yes(L.ports_ok(d0, q))}
      inlets_other(ins, r, tiles, b, g, M.left(L.inlets_ok(ins, r, tiles, b), o,
        M.right(B.some_outlet(outs), i, M.right(Nat.is_lt(0n, L.makers(tiles)), B.some_outlet(outs) && i,
          M.right(B.box_ok(b), Nat.is_lt(0n, L.makers(tiles)) && (B.some_outlet(outs) && i), p)))), n)

# ---- The sum of it ----

def turn3(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  %A.mul_assoc(a, b, c) : {_ == Nat.mul(b, Nat.mul(a, c)) : Nat}
  %A.mul_assoc(b, a, c) : {Nat.mul(Nat.mul(a, b), c) == _ : Nat}
  Equal.cong(Nat, Nat, z => Nat.mul(z, c), Nat.mul(a, b), Nat.mul(b, a), A.mul_comm(a, b))

# num t <= de n e + c for what is delivered (e), and k e <= c0 + t p.
def long_run(+num: Nat, +de: Nat, +n: Nat, +e: Nat, +c: Nat, +k: Nat, +c0: Nat, +t: Nat, +p: Nat, y: Le(Nat.mul(num, t), Nat.add(Nat.mul(de, Nat.mul(n, e)), c)), z: Le(Nat.mul(k, e), Nat.add(c0, Nat.mul(t, p)))) ->
    Le(Nat.mul(Nat.mul(num, k), t), Nat.add(Nat.mul(Nat.mul(de, Nat.mul(n, p)), t), Nat.add(Nat.mul(de, Nat.mul(n, c0)), Nat.mul(k, c)))):
  +x = {Nat.mul(de, Nat.mul(n, e)) : Nat}
  +b = {Nat.mul(Nat.mul(de, Nat.mul(n, p)), t) : Nat}
  +a0 = {Nat.mul(de, Nat.mul(n, c0)) : Nat}
  +kc = {Nat.mul(k, c) : Nat}
  +kx = {Nat.mul(de, Nat.mul(n, Nat.mul(k, e))) : Nat}
  +goal = {Nat.add(b, Nat.add(a0, kc)) : Nat}
  +e1 = {Equal.trans(Nat, Nat.mul(k, x), Nat.mul(de, Nat.mul(k, Nat.mul(n, e))), kx, turn3(k, de, Nat.mul(n, e)), Equal.cong(Nat, Nat, w => Nat.mul(de, w), Nat.mul(k, Nat.mul(n, e)), Nat.mul(n, Nat.mul(k, e)), turn3(k, n, e))) : {Nat.mul(k, x) == kx : Nat}}
  +e2 = {Equal.trans(Nat, Nat.mul(de, Nat.mul(n, Nat.add(c0, Nat.mul(t, p)))), Nat.mul(de, Nat.add(Nat.mul(n, c0), Nat.mul(n, Nat.mul(t, p)))), Nat.add(a0, Nat.mul(de, Nat.mul(n, Nat.mul(t, p)))),
    Equal.cong(Nat, Nat, w => Nat.mul(de, w), Nat.mul(n, Nat.add(c0, Nat.mul(t, p))), Nat.add(Nat.mul(n, c0), Nat.mul(n, Nat.mul(t, p))), A.mul_add(n, c0, Nat.mul(t, p))), A.mul_add(de, Nat.mul(n, c0), Nat.mul(n, Nat.mul(t, p)))) :
    {Nat.mul(de, Nat.mul(n, Nat.add(c0, Nat.mul(t, p)))) == Nat.add(a0, Nat.mul(de, Nat.mul(n, Nat.mul(t, p)))) : Nat}}
  +s1 = {A.mul_le_mul_l(de, Nat.mul(n, Nat.mul(k, e)), Nat.mul(n, Nat.add(c0, Nat.mul(t, p))), A.mul_le_mul_l(n, Nat.mul(k, e), Nat.add(c0, Nat.mul(t, p)), z)) : Le(kx, Nat.mul(de, Nat.mul(n, Nat.add(c0, Nat.mul(t, p)))))}
  +s2 = {(%N.swap3(de, n, t, p) : Le(kx, Nat.add(a0, _)); (%e2 : Le(kx, _); s1)) : Le(kx, Nat.add(a0, b))}
  +s3 = {(%e1 : Le(Nat.mul(k, Nat.mul(num, t)), Nat.add(_, kc)); (%A.mul_add(k, x, c) : Le(Nat.mul(k, Nat.mul(num, t)), _); A.mul_le_mul_l(k, Nat.mul(num, t), Nat.add(x, c), y))) : Le(Nat.mul(k, Nat.mul(num, t)), Nat.add(kx, kc))}
  +e3 = {Equal.trans(Nat, Nat.mul(Nat.mul(num, k), t), Nat.mul(num, Nat.mul(k, t)), Nat.mul(k, Nat.mul(num, t)), A.mul_assoc(num, k, t), turn3(num, k, t)) : {Nat.mul(Nat.mul(num, k), t) == Nat.mul(k, Nat.mul(num, t)) : Nat}}
  %Equal.sym(Nat, Nat.mul(Nat.mul(num, k), t), Nat.mul(k, Nat.mul(num, t)), e3) : Le(_, goal)
  A.le_trans(Nat.mul(k, Nat.mul(num, t)), Nat.add(kx, kc), goal, s3, U.by([kx, kc, a0, b], U.P{U.V{0n}, U.V{1n}}, U.P{U.V{3n}, U.P{U.V{2n}, U.V{1n}}}, U.V{0n}, U.P{U.V{2n}, U.V{3n}}, {==}, s2))

# What the start x must be for the counting.
def Sound(x: G.Live, +k: FF.Orb, +g: Nat) -> Data:
  match x:
    case G.Live{G.Plant{+parts, +feeds, +gauge}, +s}:
      +cs = {W.cells_of(s) : +List<G.Cell>}
      Yes(Bool.and(FF.all_timed(parts, k), Bool.and(K.others(feeds, D.goal(k)), Bool.and(FF.clean(cs, k),
        Nat.is_le(K.turns_in(D.Crew{parts, W.marks(W.size(cs), G.Plant{parts, feeds, gauge}, cs, 0n, g)}, s), W.mays(W.marks(W.size(cs), G.Plant{parts, feeds, gauge}, cs, 0n, g)))))))

# r a tick needs so many machines (u) of kind k, n copies together.
def Fits(+r: Rate.Rate, +n: Nat, +k: FF.Orb, +u: Nat) -> Data:
  Le(Nat.mul(Rate.num(r), D.ticks(k)), Nat.mul(Rate.den(r), Nat.mul(n, Nat.mul(D.count(k), u))))

def sums(+rt: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: G.Live, +k: FF.Orb, +g: Nat, +sl: Yes(N.all_slow(gs)), +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +ok: Sound(x, k, g), h: L.sure_from(~G.report, rt, n, gs, x)) -> Fits(rt, n, k, N.busy_of(x, g)):
  match x:
    case G.Live{G.Plant{+parts, +feeds, +gauge}, +s}:
      (+c, f) = h
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +cs = {W.cells_of(s) : +List<G.Cell>}
      +ms = {W.marks(W.size(cs), m, cs, 0n, g) : +List<W.Mark>}
      +u = {W.busy(cs, m, cs, 0n, g) : Nat}
      +a1 = {FF.all_timed(parts, k) : Bool}
      +a2 = {K.others(feeds, D.goal(k)) : Bool}
      +a3 = {FF.clean(cs, k) : Bool}
      +a4 = {Nat.is_le(K.turns_in(D.Crew{parts, ms}, s), W.mays(ms)) : Bool}
      +o2 = {R.and_r(a1, Bool.and(a2, Bool.and(a3, a4)), ok) : Yes(Bool.and(a2, Bool.and(a3, a4)))}
      +o3 = {R.and_r(a2, Bool.and(a3, a4), o2) : Yes(Bool.and(a3, a4))}
      +c0 = {K.cells_in(k, s) : Nat}
      +de = {Rate.den(rt) : Nat}
      +p = {Nat.mul(D.count(k), u) : Nat}
      +e = {Nat.add(Nat.mul(de, Nat.mul(n, c0)), Nat.mul(D.ticks(k), c)) : Nat}
      +w = {N.flood(1n+e, N.ones(gs)) : +List<S.Haul>}
      +t = {N.flood_ticks(1n+e, N.ones(gs)) : {S.ticks(w) == 1n+e : Nat}}
      +got = {L.gained(~G.report, w, m, s) : Nat}
      +y = {A.le_of_covers(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(n, got)), c), f(w, N.fair(1n+e, gs, m, s, sl))) : Le(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(n, got)), c))}
      +z = {all_ticks(w, k, parts, ms, feeds, gauge, s, g, u, A.le_trans(K.turns_in(D.Crew{parts, ms}, s), W.mays(ms), u, R.and_r(a3, a4, o3), W.mays_busy(W.size(cs), cs, m, cs, 0n, g, {==})),
        ev, ck, R.and_l(a1, Bool.and(a2, Bool.and(a3, a4)), ok), R.and_l(a2, Bool.and(a3, a4), o2), R.and_l(a3, a4, o3), W.marks_say(W.size(cs), m, cs, 0n, g)) : Le(Nat.mul(D.ticks(k), got), Nat.add(c0, Nat.mul(S.ticks(w), p)))}
      %N.any_gauge(cs, parts, feeds, gauge, cs, 0n, g) : Le(Nat.mul(Rate.num(rt), D.ticks(k)), Nat.mul(de, Nat.mul(n, Nat.mul(D.count(k), _))))
      N.steady_le(Nat.mul(Rate.num(rt), D.ticks(k)), Nat.mul(de, Nat.mul(n, p)), e,
        (%t : Le(Nat.mul(Nat.mul(Rate.num(rt), D.ticks(k)), _), Nat.add(Nat.mul(Nat.mul(de, Nat.mul(n, p)), _), e)); long_run(Rate.num(rt), de, n, got, c, D.ticks(k), c0, S.ticks(w), p, y, z)))

# ---- The start of a design ----

# A recipe with one kind of machine, k: every machine of it is k, none takes in
# what is wanted, and a machine that starts is at the start of its craft.
def single(+r: G.Recipe, +k: FF.Orb) -> Bool:
  Bool.and(Nat.is_eq(G.goal_of(r), D.goal(k)), Bool.and(kinds_right(G.makers_of(r), k), Bool.and(Bool.not(L.is_input(r, D.goal(k))), FF.in_time(k, 0))))

def size_cells(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>) -> {W.size(G.cells(qs, i, r, ps, os, us)) == G.tlen(qs) : Nat}:
  match qs:
    case Nil{}:
      {==}
    case Con{t, +rest}:
      A.succ_cong(W.size(G.cells(rest, 1n+i, r, ps, os, us)), G.tlen(rest), size_cells(rest, 1n+i, r, ps, os, us))

# The four facts at the start, for parts xs from the places ps.
def start_sound(+r: G.Recipe, +ps: +List<G.Tile>, +xs: +List<G.Part>, +feeds: +List<G.Feed>, +os: +List<B.Row>, +us: +List<B.Row>, +levels: +List<Nat>, +fault: Bool, +k: FF.Orb, +g: Nat,
  a: Yes(FF.all_timed(xs, k)), b: Yes(K.others(feeds, D.goal(k))), c: Yes(FF.clean(G.cells(ps, 0n, r, ps, os, us), k))) ->
    Sound(G.Live{G.Plant{xs, feeds, 0n}, G.State{G.cells(ps, 0n, r, ps, os, us), G.order(ps, 0n), levels, 0n, False{}, fault}}, k, g):
  +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
  +m = {G.Plant{xs, feeds, 0n} : G.Plant}
  +js = {G.order(ps, 0n) : +List<Nat>}
  +o = {(%Equal.sym(Nat, W.size(cs), G.tlen(ps), size_cells(ps, 0n, r, ps, os, us)) : Le(D.turns(D.Crew{xs, W.marks(_, m, cs, 0n, g)}, js), W.mays(W.marks(_, m, cs, 0n, g))); order_turns(ps, 0n, G.tlen(ps), xs, m, cs, g, A.add_zero(G.tlen(ps)))) :
    Le(D.turns(D.Crew{xs, W.marks(W.size(cs), m, cs, 0n, g)}, js), W.mays(W.marks(W.size(cs), m, cs, 0n, g)))}
  +a4 = {Nat.is_le(D.turns(D.Crew{xs, W.marks(W.size(cs), m, cs, 0n, g)}, js), W.mays(W.marks(W.size(cs), m, cs, 0n, g))) : Bool}
  R.and_i(FF.all_timed(xs, k), Bool.and(K.others(feeds, D.goal(k)), Bool.and(FF.clean(cs, k), a4)), a, R.and_i(K.others(feeds, D.goal(k)), Bool.and(FF.clean(cs, k), a4), b, R.and_i(FF.clean(cs, k), a4, c, o)))

def design_sound(+r: G.Recipe, d: G.Design, l: B.Luck, +k: FF.Orb, +g: Nat, +kn: Yes(L.all_known(G.tiles_of(d), r)), +io: Yes(ins_other(L.inlets(d), D.goal(k))), +sg: Yes(single(r, k))) -> Sound(L.start(G.Job{r, d, M.Nominal{}, l}), k, g):
  match d l:
    case G.Design{G.Layout{+w, +h, +tiles}, +ins, +outs, +grid} B.Luck{+os, +us}:
      +s1 = {Nat.is_eq(G.goal_of(r), D.goal(k)) : Bool}
      +s2 = {kinds_right(G.makers_of(r), k) : Bool}
      +s3 = {Bool.not(L.is_input(r, D.goal(k))) : Bool}
      +s4 = {FF.in_time(k, 0) : Bool}
      +t2 = {R.and_r(s1, Bool.and(s2, Bool.and(s3, s4)), sg) : Yes(Bool.and(s2, Bool.and(s3, s4)))}
      +e = {R.and_l(s1, Bool.and(s2, Bool.and(s3, s4)), sg) : Yes(s1)}
      +kr = {R.and_l(s2, Bool.and(s3, s4), t2) : Yes(s2)}
      +z0 = {R.and_r(s3, s4, R.and_r(s2, Bool.and(s3, s4), t2)) : Yes(s4)}
      +ts = {G.shift(tiles) : +List<G.Tile>}
      +ld = {G.leads(ins, ts, G.tlen(ts)) : G.Leads}
      +ps = {V.app(ts, V.around(ins, outs, ts)) : +List<G.Tile>}
      +z = {Nat.add(G.tlen(ts), Nat.add(G.tlen(G.extra_of(ld)), G.tlen(G.drain_extra(G.drains(outs, ts))))) : Nat}
      +on = {G.power(ps, G.grid_nodes(grid, ts), G.grid_of(ld)) : +List<Bool>}
      +pr = {app_right(ts, V.around(ins, outs, ts), k, shift_right(tiles, r, k, kn, kr), V.around_fac(ins, outs, ts)) : Yes(tiles_right(ps, k))}
      +fs = {V.feeds_at(ins, ts, z) : +List<G.Feed>}
      +d0 = {G.Design{G.Layout{w, h, tiles}, ins, outs, grid} : G.Design}
      start_sound(r, ps, V.plant_parts(r, ps, M.Nominal{}, on, os), fs, os, us, G.zeros(fs), Bool.not(G.placed(d0)) || G.dock_short(G.site(d0), B.Luck{os, us}), k, g,
        trays_timed(G.has_tray(ps), G.parts(ps, 0n, r, ps, M.Nominal{}, on, os), ps, os, k, parts_timed(ps, 0n, r, ps, on, os, k, pr, e)),
        site_other(ins, ts, z, D.goal(k), io),
        cells_right(ps, 0n, r, ps, os, us, k, pr, z0))

def known_of(q: L.Request, d: G.Design, +h: Yes(L.legal(d, q))) -> Yes(L.all_known(G.tiles_of(d), L.recipe_of(q))):
  match q d:
    case L.Request{+rr, +ww, +bb} G.Design{+ly, +ins, +outs, +grid}:
      +q = {L.Request{rr, ww, bb} : L.Request}
      +d = {G.Design{ly, ins, outs, grid} : G.Design}
      +kp = {L.all_known(G.tiles_of(d), rr) && G.placed(d) : Bool}
      M.left(L.all_known(G.tiles_of(d), rr), G.placed(d), M.left(kp, L.ports_ok(d, q) && L.supplied_ok(G.kinds_of(rr), 0n, ins, q), h))

def first(-A: Type, -B: Type, h: A & B) -> A:
  (a, b) = h
  a

def split_same(q: L.Request, e: Nat) -> {L.recipe_of(L.split(q, e)) == L.recipe_of(q) : G.Recipe}:
  match q:
    case L.Request{r, w, b}:
      {==}

# The start of design d under Nominal timing.
def begin(+q: L.Request, +d: G.Design, +l: B.Luck) -> G.Live:
  L.start(G.Job{L.recipe_of(q), d, M.Nominal{}, l})

# ENOUGH MACHINES THAT GET SOMETHING. q: a request for a recipe with one kind of
# machine, k (sg; ev and ck say that k's clock is right, each by {==}); n copies
# of the design d keep it; l: any luck; g: any item. Then what is wanted a tick,
# times the ticks of a craft, is at most what the machines of the n copies that
# may work make at once.
law enough:
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for +l: B.Luck
  for +g: Nat
  for +k: FF.Orb
  for +sg: Yes(single(L.recipe_of(q), k))
  for +ev: Yes(O.even(k))
  for +ck: Yes(FF.clock(k))
  for h: L.works(q, d, n)
  Fits(Rate.per_tick(L.wanted_of(q)), n, k, N.busy_of(begin(q, d, l), g))

def enough(q, d, n, l, g, k, sg, ev, ck, h):
  (+le, kp) = h
  +r = {L.recipe_of(q) : G.Recipe}
  +qs = {L.split(q, Nat.sub(n, 1n)) : L.Request}
  +s1 = {Nat.is_eq(G.goal_of(r), D.goal(k)) : Bool}
  +s2 = {kinds_right(G.makers_of(r), k) : Bool}
  +s3 = {Bool.not(L.is_input(r, D.goal(k))) : Bool}
  +s4 = {FF.in_time(k, 0) : Bool}
  +ni = {R.and_l(s3, s4, R.and_r(s2, Bool.and(s3, s4), R.and_r(s1, Bool.and(s2, Bool.and(s3, s4)), sg))) : Yes(s3)}
  +sm = {split_same(q, Nat.sub(n, 1n)) : {L.recipe_of(qs) == r : G.Recipe}}
  +kn = {(%sm : Yes(L.all_known(G.tiles_of(d), _)); known_of(qs, d, le)) : Yes(L.all_known(G.tiles_of(d), r))}
  +io = {legal_other(d, qs, D.goal(k), le, (%Equal.sym(G.Recipe, L.recipe_of(qs), r, sm) : Yes(Bool.not(L.is_input(_, D.goal(k)))); ni)) : Yes(ins_other(L.inlets(d), D.goal(k)))}
  sums(Rate.per_tick(L.wanted_of(q)), n, L.asked(d), begin(q, d, l), k, g, N.asked_slow(d, N.legal_calm(d, qs, le)), ev, ck, design_sound(r, d, l, k, g, kn, io, sg),
    first(L.sure_from(~G.report, Rate.per_tick(L.wanted_of(q)), n, L.asked(d), begin(q, d, l)), L.Floats(G.toils_of(r), L.wanted_of(q), n, L.asked(d), L.start(G.Job{r, d, M.Float{}, l})), N.kept(q, d, n, l, kp)))
