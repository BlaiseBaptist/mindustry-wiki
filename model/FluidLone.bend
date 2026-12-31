import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFlood.bend as Fl
import ./FloorKind.bend as K
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorTouch.bend as T
import ./FluidPace.bend as P
import ./FluidTwinSize.bend as Tw
import ./FluidRoom.bend as X
import ./FluidWatch.bend as W
import ./FluidWatched.bend as Wd
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenPour.bend as Gp
import ./Machine.bend as M
import ./Ports.bend as Po
import ./Rate.bend as Rate
import ./Timing.bend as Tm

# Written by explore/fluids/proof/lone.py; the part on machines of one kind is that
# of FloorFlood.bend (session bend2-floor).
# A print with at most one machine makes at most what one machine can.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# How fast the machines of a recipe go: gain a tick, whole for a craft.
type Gear is Data:
  Gear{gain: U32, whole: U32}

def right_kind(+m: G.Maker, k: Gear) -> Bool:
  match k:
    case Gear{+g, +w}:
      Bool.and(U32.is_eq(G.gain_of(m), g), U32.is_eq(G.whole_of(m), w))

def kinds_right(ms: +List<G.Maker>, +k: Gear) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case Con{m, r}:
      Bool.and(right_kind(m, k), kinds_right(r, k))

def block_right(b: G.Block, +k: Gear) -> Bool:
  match b:
    case G.Factory{m}:
      right_kind(m, k)
    case o:
      True{}

def tiles_right(ts: +List<G.Tile>, +k: Gear) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(block_right(G.block_of(t), k), tiles_right(r, k))

def one_right(ks: +List<G.Maker>, +m: G.Maker, +k: Gear, +o: Yes(L.one_of(ks, m)), +h: Yes(kinds_right(ks, k))) -> Yes(right_kind(m, k)):
  match ks:
    case Nil{}:
      Empty.absurd(Yes(right_kind(m, k)), M.clash(o))
    case Con{+a, +r}:
      T.either(L.same_maker(m, a), L.one_of(r, m), Yes(right_kind(m, k)), o,
        z => (%Equal.sym(G.Maker, m, a, V.maker_sound(m, a, z)) : Yes(right_kind(_, k)); R.and_l(right_kind(a, k), kinds_right(r, k), h)),
        z => one_right(r, m, k, z, R.and_r(right_kind(a, k), kinds_right(r, k), h)))

def known_right(b: G.Block, +r: G.Recipe, +k: Gear, +y: Yes(L.known(b, r)), +h: Yes(kinds_right(G.makers_of(r), k))) -> Yes(block_right(b, k)):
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

def shift_right(ts: +List<G.Tile>, +r: G.Recipe, +k: Gear, +y: Yes(L.all_known(ts, r)), +h: Yes(kinds_right(G.makers_of(r), k))) -> Yes(tiles_right(G.shift(ts), k)):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, x, yy, rot, +set, to, links}, +rest}:
      R.and_i(block_right(b, k), tiles_right(G.shift(rest), k),
        known_right(b, r, k, R.and_l(L.known(b, r), L.set_ok(set, r), R.and_l(Bool.and(L.known(b, r), L.set_ok(set, r)), L.all_known(rest, r), y)), h),
        shift_right(rest, r, k, R.and_r(Bool.and(L.known(b, r), L.set_ok(set, r)), L.all_known(rest, r), y), h))

def plain_right(b: G.Block, +k: Gear, y: Yes(Bool.not(V.is_fac(b)))) -> Yes(block_right(b, k)):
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

def none_right(b: +List<G.Tile>, +k: Gear, +y: Yes(V.no_fac(b))) -> Yes(tiles_right(b, k)):
  match b:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      R.and_i(block_right(G.block_of(t), k), tiles_right(r, k), plain_right(G.block_of(t), k, R.and_l(Bool.not(V.tile_fac(t)), V.no_fac(r), y)), none_right(r, k, R.and_r(Bool.not(V.tile_fac(t)), V.no_fac(r), y)))


def app_right(a: +List<G.Tile>, +b: +List<G.Tile>, +k: Gear, +x: Yes(tiles_right(a, k)), +y: Yes(V.no_fac(b))) -> Yes(tiles_right(V.app(a, b), k)):
  match a:
    case Nil{}:
      none_right(b, k, y)
    case Con{+t, +r}:
      R.and_i(block_right(G.block_of(t), k), tiles_right(V.app(r, b), k), R.and_l(block_right(G.block_of(t), k), tiles_right(r, k), x), app_right(r, b, k, R.and_r(block_right(G.block_of(t), k), tiles_right(r, k), x), y))

# ---- The place of the first machine, or the end ----

def step_past(b: Bool, n: Nat) -> Nat:
  match b:
    case True{}:
      0n
    case False{}:
      1n+n

def spot(ts: +List<G.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      step_past(V.is_fac(G.block_of(t)), spot(r))

# At the start, with the progress at zero.
def eye(j: Nat, k: Gear) -> W.Eye:
  match k:
    case Gear{gain, whole}:
      W.Eye{j, 0, 0, 1n, 1n, gain, whole}

def flips_bare(rot: Game.Rot, +j: Nat, +k: Gear) -> Yes(W.bare(G.flips_of(rot), eye(j, k))):
  match rot k:
    case Game.East{} Gear{g, w}:
      {==}
    case Game.North{} Gear{g, w}:
      {==}
    case Game.West{} Gear{g, w}:
      {==}
    case Game.South{} Gear{g, w}:
      {==}

def flips_plain(rot: Game.Rot) -> Yes(K.bare(G.flips_of(rot))):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def fresh_mine(+m: G.Maker, k: Gear, +j: Nat, +y: Yes(right_kind(m, k))) -> Yes(W.mine(m, 0, eye(j, k))):
  match k:
    case Gear{+g, +w}:
      R.and_i(U32.is_eq(G.whole_of(m), w), True{}, R.and_r(U32.is_eq(G.gain_of(m), g), U32.is_eq(G.whole_of(m), w), y), {==})

# What stands at the place when a run starts.
def fresh_ok(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +us: +List<Nat>, +j: Nat, +k: Gear, +y: Yes(block_right(b, k))) -> Yes(W.bare(G.fresh(b, rot, r, ws, us), eye(j, k))):
  match b:
    case G.Factory{+m}:
      fresh_mine(m, k, j, y)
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
      flips_bare(rot, j, k)
    case G.Inverted{}:
      flips_bare(rot, j, k)
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      flips_bare(rot, j, k)
    case G.Underflow{}:
      flips_bare(rot, j, k)
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def fresh_plain(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +us: +List<Nat>, +y: Yes(Bool.not(V.is_fac(b)))) -> Yes(K.bare(G.fresh(b, rot, r, ws, us))):
  match b:
    case G.Factory{+m}:
      Empty.absurd(Yes(K.bare(G.fresh(G.Factory{m}, rot, r, ws, us))), A.true_false(Equal.sym(Bool, False{}, True{}, y)))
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
      flips_plain(rot)
    case G.Inverted{}:
      flips_plain(rot)
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      flips_plain(rot)
    case G.Underflow{}:
      flips_plain(rot)
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

# ---- One machine at most: the others are none ----

def no_first(b: Bool, +n: Nat, y: Le(Nat.add(R.bit(b), n), 0n)) -> Yes(Bool.not(b)):
  match b:
    case False{}:
      {==}
    case True{}:
      y

def no_rest(b: Bool, +n: Nat, y: Le(Nat.add(R.bit(b), n), 0n)) -> Le(n, 0n):
  match b:
    case False{}:
      y
    case True{}:
      Empty.absurd(Le(n, 0n), A.true_false(Equal.sym(Bool, False{}, True{}, y)))

def none_solo(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +j: Nat, +f: Le(Tw.facs(qs), 0n)) -> Yes(P.solo(G.cells(qs, i, r, ps, os, us), j, i)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      +c = {G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i)) : G.Cell}
      R.and_i(Bool.or(Nat.is_eq(i, j), K.bare(c)), P.solo(G.cells(rest, 1n+i, r, ps, os, us), j, 1n+i),
        T.or_r(Nat.is_eq(i, j), K.bare(c), fresh_plain(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i), no_first(V.is_fac(G.block_of(t)), Tw.facs(rest), f))),
        none_solo(rest, 1n+i, r, ps, os, us, j, no_rest(V.is_fac(G.block_of(t)), Tw.facs(rest), f)))

def one_solo(b: Bool, +t: G.Tile, +rest: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +j: Nat, +fb: {V.is_fac(G.block_of(t)) == b : Bool}, +f: Le(Nat.add(R.bit(b), Tw.facs(rest)), 1n), +e: {Nat.add(step_past(b, spot(rest)), i) == j : Nat},
  more: Le(Tw.facs(rest), 1n) -> {Nat.add(spot(rest), 1n+i) == j : Nat} -> Yes(P.solo(G.cells(rest, 1n+i, r, ps, os, us), j, 1n+i))) -> Yes(P.solo(G.cells(t <> rest, i, r, ps, os, us), j, i)):
  match b:
    case True{}:
      +c = {G.fresh(G.block_of(t), G.rot_of(t), r, B.permute(B.row_at(os, i), G.near(ps, 0n, t)), B.row_at(us, i)) : G.Cell}
      R.and_i(Bool.or(Nat.is_eq(i, j), K.bare(c)), P.solo(G.cells(rest, 1n+i, r, ps, os, us), j, 1n+i), T.or_l(Nat.is_eq(i, j), K.bare(c), A.is_eq_of_eq(i, j, e)), none_solo(rest, 1n+i, r, ps, os, us, j, f))
    case False{}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      +c = {G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i)) : G.Cell}
      R.and_i(Bool.or(Nat.is_eq(i, j), K.bare(c)), P.solo(G.cells(rest, 1n+i, r, ps, os, us), j, 1n+i), T.or_r(Nat.is_eq(i, j), K.bare(c), fresh_plain(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i), Equal.cong(Bool, Bool, z => Bool.not(z), V.is_fac(G.block_of(t)), False{}, fb))),
        more(f, Equal.trans(Nat, Nat.add(spot(rest), 1n+i), 1n+Nat.add(spot(rest), i), j, A.add_succ(spot(rest), i), e)))

def cells_solo(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +j: Nat, +f: Le(Tw.facs(qs), 1n), +e: {Nat.add(spot(qs), i) == j : Nat}) -> Yes(P.solo(G.cells(qs, i, r, ps, os, us), j, i)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      one_solo(V.is_fac(G.block_of(t)), t, rest, i, r, ps, os, us, j, {==}, f, e, x => y => cells_solo(rest, 1n+i, r, ps, os, us, j, x, y))

# ---- What stands at the place ----

def spot_cell(qs: +List<G.Tile>, n: Nat, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +j: Nat, +k: Gear, +y: Yes(tiles_right(qs, k))) -> Yes(W.bare_at(List.get(&2, G.Cell, G.cells(qs, i, r, ps, os, us), n), eye(j, k))):
  match qs n:
    case Nil{} n:
      {==}
    case Con{+t, +rest} 0n:
      fresh_ok(G.block_of(t), G.rot_of(t), r, B.permute(B.row_at(os, i), G.near(ps, 0n, t)), B.row_at(us, i), j, k, R.and_l(block_right(G.block_of(t), k), tiles_right(rest, k), y))
    case Con{+t, +rest} 1n+p:
      spot_cell(rest, p, 1n+i, r, ps, os, us, j, k, R.and_r(block_right(G.block_of(t), k), tiles_right(rest, k), y))

def oven_calm(+m: G.Maker, k: Gear, +j: Nat, +pw: Bool, +lt: Bool, +ws: +List<B.Way>, y: Yes(right_kind(m, k))) -> Yes(W.calm_at(Some{G.Oven{pw, lt, G.gain_of(m), G.whole_of(m), ws}}, eye(j, k))):
  match k:
    case Gear{+g, +w}:
      y

def part_calm(b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +j: Nat, +k: Gear, y: Yes(block_right(b, k)), f: Yes(V.is_fac(b))) ->
    Yes(W.calm_at(Some{G.part_of(b, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))):
  match b:
    case G.Factory{+m}:
      oven_calm(m, k, j, G.oven_on(G.power_of(m), on), G.power_of(m), ws, y)
    case G.Node{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Node{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Large{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Large{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Conveyor{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Conveyor{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Titanium{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Titanium{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Armored{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Armored{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Plastanium{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Plastanium{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Junction{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Junction{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Bridge{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Bridge{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Phase{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Phase{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Sorter{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Sorter{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Inverted{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Inverted{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Router{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Router{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Distributor{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Distributor{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Overflow{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Overflow{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Underflow{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Underflow{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Unloader{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Unloader{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Driver{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Driver{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))
    case G.Void{}:
      Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.Void{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))

def spot_go(b: Bool, +t: G.Tile, +rest: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +j: Nat, +k: Gear, +fb: {V.is_fac(G.block_of(t)) == b : Bool}, +y: Yes(block_right(G.block_of(t), k)),
  z: Yes(W.calm_at(List.get(&2, G.Part, G.parts(rest, 1n+i, r, ps, M.Float{}, on, os), spot(rest)), eye(j, k)))) -> Yes(W.calm_at(List.get(&2, G.Part, G.parts(t <> rest, i, r, ps, M.Float{}, on, os), step_past(b, spot(rest))), eye(j, k))):
  match b:
    case True{}:
      part_calm(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, ps, i, B.bool_at(on, i), B.permute(B.row_at(os, i), G.near(ps, 0n, t)), j, k, y, fb)
    case False{}:
      z

def spot_part(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +j: Nat, +k: Gear, +y: Yes(tiles_right(qs, k))) -> Yes(W.calm_at(List.get(&2, G.Part, G.parts(qs, i, r, ps, M.Float{}, on, os), spot(qs)), eye(j, k))):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      spot_go(V.is_fac(G.block_of(t)), t, rest, i, r, ps, on, os, j, k, {==}, R.and_l(block_right(G.block_of(t), k), tiles_right(rest, k), y), spot_part(rest, 1n+i, r, ps, on, os, j, k, R.and_r(block_right(G.block_of(t), k), tiles_right(rest, k), y)))

def tray_calm(tray: Bool, +p: G.Part, +dock: B.Dock, +front: Maybe<&2, Nat>, +ws: +List<B.Way>, k: W.Eye, y: Yes(W.calm_at(Some{p}, k))) -> Yes(W.calm_at(Some{G.stacked(tray, p, dock, front, ws)}, k)):
  match tray k:
    case True{} W.Eye{j, a, b, left, cap, gain, whole}:
      {==}
    case False{} k:
      y

def stacks_calm(xs: +List<G.Part>, n: Nat, +i: Nat, +ps: +List<G.Tile>, +rs: +List<B.Ring>, +ds: +List<B.Dock>, +k: W.Eye, +y: Yes(W.calm_at(List.get(&2, G.Part, xs, n), k))) -> Yes(W.calm_at(List.get(&2, G.Part, G.stacks(xs, i, ps, rs, ds), n), k)):
  match xs n:
    case Nil{} n:
      y
    case Con{+p, +r} 0n:
      tray_calm(G.is_tray(ps, Some{i}), p, B.dock_at(ds, Some{i}), B.pick4(B.four(B.ring_at(rs, i)), G.rot_at(ps, Some{i})), B.ring_at(rs, i), k, y)
    case Con{+p, +r} 1n+q:
      stacks_calm(r, q, 1n+i, ps, rs, ds, k, y)

def trays_calm(any: Bool, +xs: +List<G.Part>, +n: Nat, +ps: +List<G.Tile>, +os: +List<B.Row>, +k: W.Eye, +y: Yes(W.calm_at(List.get(&2, G.Part, xs, n), k))) -> Yes(W.calm_at(List.get(&2, G.Part, G.trays(any, xs, ps, os), n), k)):
  match any:
    case False{}:
      y
    case True{}:
      stacks_calm(xs, n, 0n, ps, G.rings(ps, 0n, ps, os), B.docks_of(G.docks(ps, os)), k, y)

# ---- One turn a tick ----

def later(b: Bool, +i: Nat, +j: Nat, +e: {Nat.is_eq(i, j) == b : Bool}, +l: Yes(Nat.is_lt(j, i))) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.lt_not_le(j, i, l, A.le_of_eq(i, j, A.eq_of_is_eq(i, j, e))))

def up(+j: Nat, +i: Nat, +l: Yes(Nat.is_lt(j, i))) -> Yes(Nat.is_lt(j, 1n+i)):
  A.lt_of_succ_le(j, 1n+i, A.le_trans(1n+j, i, 1n+i, A.succ_le_of_lt(j, i, l), A.le_succ(i)))

def early_none(b: Bool, +i: Nat, +j: Nat, +js: +List<Nat>, +l: Yes(Nat.is_lt(j, i)), y: {W.times(j, js) == 0n : Nat}) -> {W.times(j, B.cons_nat(b, i, js)) == 0n : Nat}:
  match b:
    case False{}:
      y
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(i, j), False{}, later(Nat.is_eq(i, j), i, j, {==}, l)) : {Nat.add(M.ones(_), W.times(j, js)) == 0n : Nat}
      y

def order_none(qs: +List<G.Tile>, +i: Nat, +j: Nat, +l: Yes(Nat.is_lt(j, i))) -> {W.times(j, G.order(qs, i)) == 0n : Nat}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      early_none(G.updates(G.block_of(t)), i, j, G.order(r, 1n+i), l, order_none(r, 1n+i, j, up(j, i, l)))

def once_go(b: Bool, +i: Nat, +j: Nat, +r: +List<G.Tile>, +e: {Nat.is_eq(i, j) == b : Bool}, y: Le(W.times(j, G.order(r, 1n+i)), 1n)) -> Le(Nat.add(M.ones(b), W.times(j, G.order(r, 1n+i))), 1n):
  match b:
    case False{}:
      y
    case True{}:
      %Equal.sym(Nat, W.times(j, G.order(r, 1n+i)), 0n, order_none(r, 1n+i, j, (%A.eq_of_is_eq(i, j, e) : Yes(Nat.is_lt(_, 1n+i)); A.lt_succ(i)))) : Le(Nat.add(1n, _), 1n)
      {==}

def once_if(b: Bool, +i: Nat, +j: Nat, +r: +List<G.Tile>, +y: Le(W.times(j, G.order(r, 1n+i)), 1n)) -> Le(W.times(j, B.cons_nat(b, i, G.order(r, 1n+i))), 1n):
  match b:
    case False{}:
      y
    case True{}:
      once_go(Nat.is_eq(i, j), i, j, r, {==}, y)

def order_once(qs: +List<G.Tile>, +i: Nat, +j: Nat) -> Le(W.times(j, G.order(qs, i)), 1n):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      once_if(G.updates(G.block_of(t)), i, j, r, order_once(r, 1n+i, j))

# ---- The start of a design ----

def clock_in(k: Gear) -> Data:
  match k:
    case Gear{gain, whole}:
      P.Clock(gain, whole)

# What the start x must be: the machine at j, its progress zero, and no other.
def Alone(x: G.Live, +j: Nat, +k: Gear) -> Type:
  match x:
    case G.Live{+m, +s}:
      Yes(W.calm(Wd.plant_parts(m), eye(j, k))) & (Yes(Wd.held(s, eye(j, k))) & Yes(P.solo(K.state_cells(s), j, 0n)))

def place_of(d: G.Design) -> Nat:
  match d:
    case G.Design{G.Layout{w, h, +tiles}, +ins, +outs, grid}:
      +ts = {G.shift(tiles) : +List<G.Tile>}
      spot(V.app(ts, V.around(ins, outs, ts)))

def tiles_in(d: G.Design) -> +List<G.Tile>:
  match d:
    case G.Design{G.Layout{w, h, tiles}, ins, outs, grid}:
      tiles

def held_start(+ps: +List<G.Tile>, +r: G.Recipe, +os: +List<B.Row>, +us: +List<B.Row>, +levels: +List<Nat>, +fault: Bool, k: Gear, +y: Yes(tiles_right(ps, k))) -> Yes(Wd.held(G.State{G.cells(ps, 0n, r, ps, os, us), G.order(ps, 0n), levels, 0n, False{}, fault}, eye(spot(ps), k))):
  match k:
    case Gear{+g, +w}:
      R.and_i(W.clean(G.cells(ps, 0n, r, ps, os, us), eye(spot(ps), Gear{g, w})), Nat.is_le(W.times(spot(ps), G.order(ps, 0n)), 1n), spot_cell(ps, spot(ps), 0n, r, ps, os, us, spot(ps), Gear{g, w}, y), order_once(ps, 0n, spot(ps)))

def calm_start(+xs: +List<G.Part>, +j: Nat, k: Gear, y: Yes(W.calm_at(List.get(&2, G.Part, xs, j), eye(j, k)))) -> Yes(W.calm(xs, eye(j, k))):
  match k:
    case Gear{+g, +w}:
      y

def start_alone(+r: G.Recipe, d: G.Design, l: B.Luck, +k: Gear, +name: Nat, +kn: Yes(L.all_known(G.tiles_of(d), r)), +kr: Yes(kinds_right(G.makers_of(r), k)), +few: Le(X.held(0n, G.tiles_of(d)), 1n)) -> Alone(G.aim(name, L.start(G.Job{r, d, M.Float{}, l})), place_of(d), k):
  match d l:
    case G.Design{G.Layout{+w, +h, +tiles}, +ins, +outs, +grid} B.Luck{+os, +us}:
      +ts = {G.shift(tiles) : +List<G.Tile>}
      +ld = {G.leads(ins, ts, G.tlen(ts)) : G.Leads}
      +ex = {V.around(ins, outs, ts) : +List<G.Tile>}
      +ps = {V.app(ts, ex) : +List<G.Tile>}
      +z = {Nat.add(G.tlen(ts), Nat.add(G.tlen(G.extra_of(ld)), G.tlen(G.drain_extra(G.drains(outs, ts))))) : Nat}
      +on = {G.power(ps, G.grid_nodes(grid, ts), G.grid_of(ld)) : +List<Bool>}
      +pr = {app_right(ts, ex, k, shift_right(tiles, r, k, kn, kr), V.around_fac(ins, outs, ts)) : Yes(tiles_right(ps, k))}
      +fs = {V.feeds_at(ins, ts, z) : +List<G.Feed>}
      +j = {spot(ps) : Nat}
      +one = {A.le_trans(Tw.facs(ps), Tw.facs(ts), 1n, A.le_of_eq(Tw.facs(ps), Tw.facs(ts), Tw.facs_app(ts, ex, V.around_fac(ins, outs, ts))), A.le_trans(Tw.facs(ts), X.held(0n, tiles), 1n, Tw.facs_shift(tiles), few)) : Le(Tw.facs(ps), 1n)}
      (calm_start(V.plant_parts(r, ps, M.Float{}, on, os), j, k, trays_calm(G.has_tray(ps), G.parts(ps, 0n, r, ps, M.Float{}, on, os), j, ps, os, eye(j, k), spot_part(ps, 0n, r, ps, on, os, j, k, pr))),
        (held_start(ps, r, os, us, G.zeros(fs), Bool.not(G.placed(G.Design{G.Layout{w, h, tiles}, ins, outs, grid})) || G.dock_short(G.site(G.Design{G.Layout{w, h, tiles}, ins, outs, grid}), B.Luck{os, us}), k, pr),
          cells_solo(ps, 0n, r, ps, os, us, j, one, A.add_zero(j))))

# ---- What it can make in the long run ----

# n machines make at most gain + 32 each a tick, and a craft is whole.
def Fits(+r: Rate.Rate, +n: Nat, k: Gear) -> Data:
  match k:
    case Gear{gain, whole}:
      Le(Nat.mul(Rate.num(r), Tm.val(whole)), Nat.mul(Rate.den(r), Nat.mul(n, Nat.add(Tm.val(gain), 32n))))

# No progress is less than a whole craft.
def low_in(k: Gear) -> Data:
  match k:
    case Gear{gain, whole}:
      Tm.Below(0, whole)

def sums(+rt: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: G.Live, +j: Nat, k: Gear, +sl: Yes(N.all_slow(gs)), +ck: clock_in(k), +zl: low_in(k), al: Alone(x, j, k), h: L.sure_from(~(z => Gp.crafts(z)), rt, n, gs, x)) -> Fits(rt, n, k):
  match x k:
    case G.Live{+m, +s} Gear{+gain, +whole}:
      (+cm, al2) = al
      (+hd, so) = al2
      (+c, f) = h
      +de = {Rate.den(rt) : Nat}
      +c0 = {Tm.val(0) : Nat}
      +v = {Tm.val(whole) : Nat}
      +p = {Nat.add(Tm.val(gain), 32n) : Nat}
      +e = {Nat.add(Nat.mul(de, Nat.mul(n, c0)), Nat.mul(v, c)) : Nat}
      +w = {N.flood(1n+e, N.ones(gs)) : +List<S.Haul>}
      +t = {N.flood_ticks(1n+e, N.ones(gs)) : {S.ticks(w) == 1n+e : Nat}}
      +got = {L.gained(~(z => Gp.crafts(z)), w, m, s) : Nat}
      +y = {A.le_of_covers(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(n, got)), c), f(w, N.fair(1n+e, gs, m, s, sl))) : Le(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(n, got)), c))}
      +z = {(%A.mul_comm(got, v) : Le(_, Nat.add(c0, Nat.mul(S.ticks(w), p))); P.all_made(w, m, s, j, 0, gain, whole, ck, cm, hd, so, zl)) : Le(Nat.mul(v, got), Nat.add(c0, Nat.mul(S.ticks(w), p)))}
      N.steady_le(Nat.mul(Rate.num(rt), v), Nat.mul(de, Nat.mul(n, p)), e,
        (%t : Le(Nat.mul(Nat.mul(Rate.num(rt), v), _), Nat.add(Nat.mul(Nat.mul(de, Nat.mul(n, p)), _), e)); Fl.long_run(Rate.num(rt), de, n, got, c, v, c0, S.ticks(w), p, y, z)))
