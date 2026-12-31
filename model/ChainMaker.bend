import Base
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./ChainNone.bend as Z
import ./FloorFlood.bend as Fl
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorTick.bend as K
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# WHO DELIVERS SOMETHING MAKES IT (maker), for every recipe, one kind of machine or a
# chain: GenLaw asks a chain only for the work of the machines that a craft waits for,
# so this gives the last machine of the chain, which the size limits need.
# Written by explore/chains2/maker.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- No machine makes k ----

def block_off(b: G.Block, +k: Nat) -> Bool:
  match b:
    case G.Factory{m}:
      Z.off(G.makes_of(m), k)
    case o:
      True{}

def tiles_off(ts: +List<G.Tile>, +k: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(block_off(G.block_of(t), k), tiles_off(r, k))

# Some machine of the print makes k.
def has_maker(ts: +List<G.Tile>, +k: Nat) -> Bool:
  Bool.not(tiles_off(ts, k))

def shift_off(ts: +List<G.Tile>, +k: Nat, +y: Yes(tiles_off(ts, k))) -> Yes(tiles_off(G.shift(ts), k)):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, x, yy, rot, set, to, links}, +rest}:
      R.and_i(block_off(b, k), tiles_off(G.shift(rest), k), R.and_l(block_off(b, k), tiles_off(rest, k), y), shift_off(rest, k, R.and_r(block_off(b, k), tiles_off(rest, k), y)))

def plain_off(b: G.Block, +k: Nat, y: Yes(Bool.not(V.is_fac(b)))) -> Yes(block_off(b, k)):
  match b:
    case G.Factory{+m}:
      Empty.absurd(Yes(Z.off(G.makes_of(m), k)), M.clash(y))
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

def none_off(b: +List<G.Tile>, +k: Nat, +y: Yes(V.no_fac(b))) -> Yes(tiles_off(b, k)):
  match b:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      R.and_i(block_off(G.block_of(t), k), tiles_off(r, k), plain_off(G.block_of(t), k, R.and_l(Bool.not(V.tile_fac(t)), V.no_fac(r), y)), none_off(r, k, R.and_r(Bool.not(V.tile_fac(t)), V.no_fac(r), y)))

def app_off(a: +List<G.Tile>, +b: +List<G.Tile>, +k: Nat, +x: Yes(tiles_off(a, k)), +y: Yes(V.no_fac(b))) -> Yes(tiles_off(V.app(a, b), k)):
  match a:
    case Nil{}:
      none_off(b, k, y)
    case Con{+t, +r}:
      R.and_i(block_off(G.block_of(t), k), tiles_off(V.app(r, b), k), R.and_l(block_off(G.block_of(t), k), tiles_off(r, k), x), app_off(r, b, k, R.and_r(block_off(G.block_of(t), k), tiles_off(r, k), x), y))

# ---- What takes the goal ----

def part_sink(b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +k: Nat, +e: Yes(Nat.is_eq(G.goal_of(r), k))) ->
    Yes(Z.sink(Some{G.part_of(b, rot, it, t, r, M.Nominal{}, ps, i, on, ws)}, k)):
  match b:
    case G.Void{}:
      e
    case G.Factory{+m}:
      {==}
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

def parts_sink(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +k: Nat, +e: Yes(Nat.is_eq(G.goal_of(r), k))) -> Yes(Z.sinks(G.parts(qs, i, r, ps, M.Nominal{}, on, os), k)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      R.and_i(Z.sink(Some{G.part_of(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, M.Nominal{}, ps, i, B.bool_at(on, i), ws)}, k), Z.sinks(G.parts(rest, 1n+i, r, ps, M.Nominal{}, on, os), k),
        part_sink(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, ps, i, B.bool_at(on, i), ws, k, e), parts_sink(rest, 1n+i, r, ps, on, os, k, e))

def stacked_sink(tray: Bool, +p: G.Part, +dock: B.Dock, +front: Maybe<&2, Nat>, +ws: +List<B.Way>, +k: Nat, y: Yes(Z.sink(Some{p}, k))) -> Yes(Z.sink(Some{G.stacked(tray, p, dock, front, ws)}, k)):
  match tray:
    case True{}:
      {==}
    case False{}:
      y

def stacks_sink(xs: +List<G.Part>, +i: Nat, +ps: +List<G.Tile>, +rs: +List<B.Ring>, +ds: +List<B.Dock>, +k: Nat, +y: Yes(Z.sinks(xs, k))) -> Yes(Z.sinks(G.stacks(xs, i, ps, rs, ds), k)):
  match xs:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +q = {G.stacked(G.is_tray(ps, Some{i}), p, B.dock_at(ds, Some{i}), B.pick4(B.four(B.ring_at(rs, i)), G.rot_at(ps, Some{i})), B.ring_at(rs, i)) : G.Part}
      R.and_i(Z.sink(Some{q}, k), Z.sinks(G.stacks(r, 1n+i, ps, rs, ds), k),
        stacked_sink(G.is_tray(ps, Some{i}), p, B.dock_at(ds, Some{i}), B.pick4(B.four(B.ring_at(rs, i)), G.rot_at(ps, Some{i})), B.ring_at(rs, i), k, R.and_l(Z.sink(Some{p}, k), Z.sinks(r, k), y)),
        stacks_sink(r, 1n+i, ps, rs, ds, k, R.and_r(Z.sink(Some{p}, k), Z.sinks(r, k), y)))

def trays_sink(any: Bool, +xs: +List<G.Part>, +ps: +List<G.Tile>, +os: +List<B.Row>, +k: Nat, +y: Yes(Z.sinks(xs, k))) -> Yes(Z.sinks(G.trays(any, xs, ps, os), k)):
  match any:
    case False{}:
      y
    case True{}:
      stacks_sink(xs, 0n, ps, G.rings(ps, 0n, ps, os), B.docks_of(G.docks(ps, os)), k, y)

# ---- Everything starts empty ----

def zeros_off(n: Nat, +j: Nat, +k: Nat) -> Yes(Z.absent(G.zeros0(n), j, k)):
  match n:
    case 0n:
      {==}
    case 1n+m:
      R.and_i(Bool.or(Z.off(j, k), True{}), Z.absent(G.zeros0(m), 1n+j, k), T.or_r(Z.off(j, k), True{}, {==}), zeros_off(m, 1n+j, k))

def flips_off(rot: Game.Rot, +k: Nat) -> Yes(Z.bare(G.flips_of(rot), k)):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def cell_off(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +us: +List<Nat>, +k: Nat, y: Yes(block_off(b, k))) -> Yes(Z.bare(G.fresh(b, rot, r, ws, us), k)):
  match b:
    case G.Factory{+m}:
      R.and_i(Z.off(G.makes_of(m), k), Z.absent(G.zeros0(G.kinds_of(r)), 0n, k), y, zeros_off(G.kinds_of(r), 0n, k))
    case G.Bridge{}:
      R.and_i(Z.absent(G.zeros0(G.kinds_of(r)), 0n, k), True{}, zeros_off(G.kinds_of(r), 0n, k), {==})
    case G.Phase{}:
      R.and_i(Z.absent(G.zeros0(G.kinds_of(r)), 0n, k), True{}, zeros_off(G.kinds_of(r), 0n, k), {==})
    case G.Sorter{}:
      flips_off(rot, k)
    case G.Inverted{}:
      flips_off(rot, k)
    case G.Overflow{}:
      flips_off(rot, k)
    case G.Underflow{}:
      flips_off(rot, k)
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

def cells_off(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +k: Nat, +y: Yes(tiles_off(qs, k))) -> Yes(Z.clean(G.cells(qs, i, r, ps, os, us), k)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      R.and_i(Z.bare(G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i)), k), Z.clean(G.cells(rest, 1n+i, r, ps, os, us), k),
        cell_off(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i), k, R.and_l(block_off(G.block_of(t), k), tiles_off(rest, k), y)),
        cells_off(rest, 1n+i, r, ps, os, us, k, R.and_r(block_off(G.block_of(t), k), tiles_off(rest, k), y)))

# ---- The start of a print, and the long run ----

def Barren(x: G.Live, +k: Nat) -> Data:
  match x:
    case G.Live{G.Plant{+parts, +feeds, gauge}, +s}:
      Yes(Bool.and(Z.sinks(parts, k), Bool.and(K.others(feeds, k), Z.clean(Z.state_cells(s), k))))

def design_barren(+r: G.Recipe, d: G.Design, l: B.Luck, +k: Nat, +e: Yes(Nat.is_eq(G.goal_of(r), k)), +y: Yes(tiles_off(G.tiles_of(d), k)), +io: Yes(Fl.ins_other(L.inlets(d), k))) -> Barren(L.start(G.Job{r, d, M.Nominal{}, l}), k):
  match d l:
    case G.Design{G.Layout{+w, +h, +tiles}, +ins, +outs, +grid} B.Luck{+os, +us}:
      +ts = {G.shift(tiles) : +List<G.Tile>}
      +ld = {G.leads(ins, ts, G.tlen(ts)) : G.Leads}
      +ps = {V.app(ts, V.around(ins, outs, ts)) : +List<G.Tile>}
      +z = {Nat.add(G.tlen(ts), Nat.add(G.tlen(G.extra_of(ld)), G.tlen(G.drain_extra(G.drains(outs, ts))))) : Nat}
      +on = {G.power(ps, G.grid_nodes(grid, ts), G.grid_of(ld)) : +List<Bool>}
      +fs = {V.feeds_at(ins, ts, z) : +List<G.Feed>}
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      +xs = {V.plant_parts(r, ps, M.Nominal{}, on, os) : +List<G.Part>}
      R.and_i(Z.sinks(xs, k), Bool.and(K.others(fs, k), Z.clean(cs, k)),
        trays_sink(G.has_tray(ps), G.parts(ps, 0n, r, ps, M.Nominal{}, on, os), ps, os, k, parts_sink(ps, 0n, r, ps, on, os, k, e)),
        R.and_i(K.others(fs, k), Z.clean(cs, k), Fl.site_other(ins, ts, z, k, io),
          cells_off(ps, 0n, r, ps, os, us, k, app_off(ts, V.around(ins, outs, ts), k, shift_off(tiles, k, y), V.around_fac(ins, outs, ts)))))

def too_much(num: Nat, +c: Nat, +p: Yes(Nat.is_lt(0n, num)), +y: Yes(Nat.is_le(Nat.mul(num, 1n+c), c))) -> Empty:
  match num:
    case 0n:
      M.clash(p)
    case 1n++m:
      A.lt_not_le(c, 1n+c, A.lt_succ(c), A.le_trans(1n+c, Nat.mul(1n+m, 1n+c), c, A.le_add_r(1n+c, Nat.mul(m, 1n+c)), y))

def nothing(+d: Nat, +n: Nat, +c: Nat) -> {Nat.add(Nat.mul(d, Nat.mul(n, 0n)), c) == c : Nat}:
  %Equal.sym(Nat, Nat.mul(n, 0n), 0n, A.mul_zero(n)) : {Nat.add(Nat.mul(d, _), c) == c : Nat}
  %Equal.sym(Nat, Nat.mul(d, 0n), 0n, A.mul_zero(d)) : {Nat.add(_, c) == c : Nat}
  {==}

# A barren print can't keep any request.
def starves(x: G.Live, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +k: Nat, +sl: Yes(N.all_slow(gs)), +p: Yes(Nat.is_lt(0n, Rate.num(r))), +y: Barren(x, k), h: L.sure_from(~G.report, r, n, gs, x)) -> Empty:
  match x:
    case G.Live{G.Plant{+parts, +feeds, +gauge}, +s}:
      (+c, f) = h
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +w = {N.flood(1n+c, N.ones(gs)) : +List<S.Haul>}
      +t = {N.flood_ticks(1n+c, N.ones(gs)) : {S.ticks(w) == 1n+c : Nat}}
      +g = {L.gained(~G.report, w, m, s) : Nat}
      +a = {Z.sinks(parts, k) : Bool}
      +b = {K.others(feeds, k) : Bool}
      +e = {Z.clean(Z.state_cells(s), k) : Bool}
      +y2 = {R.and_r(a, Bool.and(b, e), y) : Yes(Bool.and(b, e))}
      +g0 = {Z.step_none(w, parts, feeds, gauge, s, k, R.and_l(a, Bool.and(b, e), y), R.and_l(b, e, y2), R.and_r(b, e, y2)) : {g == 0n : Nat}}
      +z = {A.le_of_covers(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, g)), c), f(w, N.fair(1n+c, gs, m, s, sl))) :
        Yes(Nat.is_le(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, g)), c)))}
      too_much(Rate.num(r), c, p,
        (%nothing(Rate.den(r), n, c) : Yes(Nat.is_le(Nat.mul(Rate.num(r), 1n+c), _))
         %g0 : Yes(Nat.is_le(Nat.mul(Rate.num(r), 1n+c), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, _)), c)))
         %t : Yes(Nat.is_le(Nat.mul(Rate.num(r), _), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, g)), c)))
         z))

def tick_pos(w: Rate.Rate, h: U.positive(w)) -> Yes(Nat.is_lt(0n, Rate.num(Rate.per_tick(w)))):
  match w:
    case Rate.Rate{a, p}:
      h

def split_same(q: L.Request, e: Nat) -> {L.recipe_of(L.split(q, e)) == L.recipe_of(q) : G.Recipe}:
  match q:
    case L.Request{r, w, b}:
      {==}

def maker_go(+q: L.Request, +d: G.Design, +n: Nat, +want: U.positive(L.wanted_of(q)), +ni: Yes(Bool.not(L.is_input(L.recipe_of(q), G.goal_of(L.recipe_of(q))))), h: L.works(q, d, n), +y: Yes(tiles_off(G.tiles_of(d), G.goal_of(L.recipe_of(q))))) -> Empty:
  (+le, kp) = h
  +r = {L.recipe_of(q) : G.Recipe}
  +k = {G.goal_of(r) : Nat}
  +qs = {L.split(q, Nat.sub(n, 1n)) : L.Request}
  +sm = {split_same(q, Nat.sub(n, 1n)) : {L.recipe_of(qs) == r : G.Recipe}}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +io = {Fl.legal_other(d, qs, k, le, (%Equal.sym(G.Recipe, L.recipe_of(qs), r, sm) : Yes(Bool.not(L.is_input(_, k))); ni)) : Yes(Fl.ins_other(L.inlets(d), k))}
  starves(L.start(G.Job{r, d, M.Nominal{}, l}), Rate.per_tick(L.wanted_of(q)), n, L.asked(d), k, N.asked_slow(d, N.legal_calm(d, qs, le)), tick_pos(L.wanted_of(q), want), design_barren(r, d, l, k, A.is_eq_refl(k), y, io),
    Fl.first(L.sure_from(~G.report, Rate.per_tick(L.wanted_of(q)), n, L.asked(d), L.start(G.Job{r, d, M.Nominal{}, l})), L.Floats(G.toils_of(r), L.wanted_of(q), n, L.asked(d), L.start(G.Job{r, d, M.Float{}, l})), N.kept(q, d, n, l, kp)))

# WHO DELIVERS SOMETHING MAKES IT. q: a request for any recipe whose goal is no raw
# item (ni, by {==}), for some of it (want); d in n copies keeps it, however it is
# built. Then d has a machine that makes the goal. Nothing is left open.
law maker:
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for +want: U.positive(L.wanted_of(q))
  for +ni: Yes(Bool.not(L.is_input(L.recipe_of(q), G.goal_of(L.recipe_of(q)))))
  for h: L.works(q, d, n)
  Yes(has_maker(G.tiles_of(d), G.goal_of(L.recipe_of(q))))

def maker(q, d, n, want, ni, h):
  T.not_i(tiles_off(G.tiles_of(d), G.goal_of(L.recipe_of(q))), y => maker_go(q, d, n, want, ni, h, y))
