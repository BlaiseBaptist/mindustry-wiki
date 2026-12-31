import Base
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Crossed.bend as Cr
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastCrossBoard.bend as CB
import ./LastCrossLone.bend as CO
import ./LastCrossSite.bend as CS
import ./LastCrossWalk.bend as CC
import ./LastCrossWay.bend as CW
import ./LastEnds.bend as En
import ./LastFire.bend as F
import ./LastGive.bend as I
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastSeat.bend as Se
import ./LastStep.bend as E
import ./LastStride.bend as Y
import ./LastTake.bend as U
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./Machine.bend as M

# In a working print with a crossed inlet some tile takes the silicon of each smelter. As LastFire has it, but with the tile
# itself; and then all that the trees for a crossed inlet ask of the board.

def out_given(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: F.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +o: Game.Rot, +po: M.Yes(I.poised(B.block_of(t), d, n)), +w: M.Yes(K.ask(K.Take{G.tn(G.turn_of(E.frame(v)), o), 0n, E.dir(v, t, d), n}, E.kind(v, t, k))),
    x: Se.Fired(G.js_of(p), E.foot(v), K.back(G.tn(G.turn_of(E.frame(v)), o)), q)) -> CB.Out(E.foot(v), E.view(v), q):
  (+j, (+mj, y)) = x
  +a = {G.tn(G.turn_of(E.frame(v)), o) : Game.Rot}
  +e = {Equal.sym(Game.Rot, K.back(K.back(a)), a, R.back_back(a)) : {a == K.back(K.back(a)) : Game.Rot}}
  (j, (E.dir(v, t, d), (n, Inr{(K.back(a), (y, (%e : M.Yes(V.tile(E.view(v), j, K.Take{_, 0n, E.dir(v, t, d), n}))
      R.asks(E.view(v), j, E.kind(v, t, k), K.Take{a, 0n, E.dir(v, t, d), n}, R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), j, E.are_of(v, fa, k, t, s, p, h), mj), w))))})))

def out_drawn(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: F.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +o: Game.Rot, +po: M.Yes(I.poised(B.block_of(t), d, n)), +w: F.LetsIt(K.Sil{}, E.dir(v, t, d), n, E.kind(v, t, k)),
    x: Se.Fired(G.js_of(p), E.foot(v), K.back(G.tn(G.turn_of(E.frame(v)), o)), q)) -> CB.Out(E.foot(v), E.view(v), q):
  (+j, (+mj, y)) = x
  +a = {G.tn(G.turn_of(E.frame(v)), o) : Game.Rot}
  (j, (E.dir(v, t, d), (n, Inl{(K.back(a), (y, (Se.fst(M.Yes(K.east(E.dir(v, t, d), n)), M.Yes(K.ask(K.Lets{K.Sil{}}, E.kind(v, t, k))), w),
      R.asks(E.view(v), j, E.kind(v, t, k), K.Lets{K.Sil{}}, R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), j, E.are_of(v, fa, k, t, s, p, h), mj), Se.snd(M.Yes(K.east(E.dir(v, t, d), n)), M.Yes(K.ask(K.Lets{K.Sil{}}, E.kind(v, t, k))), w)))))})))

def out_side(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: F.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +e: Game.Rot, +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(K.Sil{}))), +mm: Maybe<&2, Game.Rot>, +em: {B.touching(u, t) == mm : Maybe<&2, Game.Rot>},
    +x: M.Yes(CL.by_side(mm, u, t, E.site(v), W.item_of(K.Sil{}), C.Stop{l, e, 0n}, k, C.Stop{k, d, n}))) -> CB.Out(E.foot(v), E.view(v), q):
  match mm:
    case None{}:
      Se.false_yes(CB.Out(E.foot(v), E.view(v), q), x)
    case Some{+o}:
      +it = {W.item_of(K.Sil{}) : M.Item}
      +aa = {C.same_stop(C.arrive(B.block_of(t), k, o, 0n), C.Stop{k, d, n}) : Bool}
      +ss = {C.shallow(C.Stop{k, d, n}) : Bool}
      +gg = {C.gives(u, E.site(v), l, e, o, it) : Bool}
      +tt = {CL.takes(t, E.site(v), o, B.is_belt(B.block_of(u)), it) : Bool}
      +dd = {C.draws(B.block_of(u), t, it) : Bool}
      +xa = {M.left(aa && ss, (gg && tt) || dd, x) : M.Yes(aa && ss)}
      +po = {E.lands(B.block_of(t), k, o, 0n, k, d, n, M.left(aa, ss, xa), M.right(aa, ss, xa)) : M.Yes(I.poised(B.block_of(t), d, n))}
      C.or_do(gg && tt, dd, CB.Out(E.foot(v), E.view(v), q), M.right(aa && ss, (gg && tt) || dd, x),
        +y => out_given(v, fa, k, t, s, p, h, l, u, q, c, hq, d, n, o, po,
          U.takes_ok(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), K.Sil{}, o, 0n, B.is_belt(B.block_of(u)), k, k, d, n, E.s_no(v, k, t, s, p, h), E.s_nv(v, k, t, s, p, h), ct, M.right(aa, ss, xa), M.left(aa, ss, xa), M.right(gg, tt, y)),
          F.met_fire(v, fa, k, t, s, p, h, l, u, q, c, hq, o, em)),
        +y => out_drawn(v, fa, k, t, s, p, h, l, u, q, c, hq, d, n, o, po, F.lets_at(t, B.block_of(u), K.Sil{}, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), G.tn(G.turn_of(E.frame(v)), d), d, n, po, y), F.met_fire(v, fa, k, t, s, p, h, l, u, q, c, hq, o, em)))

def hop_out(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: F.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +e: Game.Rot, +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(K.Sil{}))),
    +x: M.Yes(CL.hopped(u, t, E.site(v), W.item_of(K.Sil{}), C.Stop{l, e, 0n}, k, C.Stop{k, d, n}))) -> CB.Out(E.foot(v), E.view(v), q):
  +ts = {E.site(v) : +List<B.Tile>}
  +a = {CL.by_side(B.touching(u, t), u, t, ts, W.item_of(K.Sil{}), C.Stop{l, e, 0n}, k, C.Stop{k, d, n}) : Bool}
  +b = {C.by_link(B.link_way(ts, u), C.Stop{k, d, n}) : Bool}
  +w = {C.by_stack(u, ts, k, C.Stop{k, d, n}) : Bool}
  C.or_do(a, b || w, CB.Out(E.foot(v), E.view(v), q), x,
    +y => out_side(v, fa, k, t, s, p, h, l, u, q, c, hq, d, n, e, ct, B.touching(u, t), {==}, y),
    +y => C.or_do(b, w, CB.Out(E.foot(v), E.view(v), q), y,
      +g => Empty.absurd(CB.Out(E.foot(v), E.view(v), q), F.oven_span(B.block_of(u), F.f_is(v, l, u, q, c, hq), C.link_owner(u, ts, C.Stop{k, d, n}, g))),
      +g => Empty.absurd(CB.Out(E.foot(v), E.view(v), q), F.oven_stack(B.block_of(u), F.f_is(v, l, u, q, c, hq), M.left(B.stack_block(B.block_of(u)), B.is_place(C.ahead_of(ts, u), k), M.left(B.stack_block(B.block_of(u)) && B.is_place(C.ahead_of(ts, u), k), C.same_stop(C.Stop{k, Game.East{}, 0n}, C.Stop{k, d, n}), g))))))

# ---- The first step of the silicon ----

def on_spot(z: X.Spot, +v: E.Env, +w: Nat, +h: Nat, +g: CO.Ground(v, w, h), +k: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: F.Fired(v, k, u, q, c), +eu: C.At(B.shift(E.tiles_of(v)), k, u), +ov: M.Yes(C.is_oven_block(B.block_of(u))), +l: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +et: C.At(B.shift(E.tiles_of(v)), l, t), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), l, M.Silicon{})), +e: M.Yes(CL.hopped(u, t, E.site(v), M.Silicon{}, C.Stop{k, Game.East{}, 0n}, l, C.Stop{l, d, n})), +y: X.Good(v, l, t, z)) -> CB.Out(E.foot(v), E.view(v), q):
  match z:
    case X.Sit{+s, +p}:
      hop_out(v, CO.g_facts(v, w, h, g), l, t, s, p, y, k, u, q, c, hq, d, n, Game.East{}, ct, e)
    case X.Oven{+q2, +c2}:
      Empty.absurd(CB.Out(E.foot(v), E.view(v), q), Y.oven_oven(u, t, E.site(v), M.Silicon{}, k, Game.East{}, 0n, l, d, n, F.f_is(v, k, u, q, c, hq), F.f_is(v, l, t, q2, c2, y), e))
    case X.Out{+b, +x, +y0, +s, +l2, +u2, +z2, +p}:
      Empty.absurd(CB.Out(E.foot(v), E.view(v), q), M.clash(Equal.trans(Bool, False{}, Nat.is_lt(l, E.own(v)), True{}, Equal.sym(Bool, Nat.is_lt(l, E.own(v)), False{}, X.o_lt(v, l, t, b, x, y0, s, l2, u2, z2, p, y)), C.at_short(B.shift(E.tiles_of(v)), l, t, et))))

def on_seat(+v: E.Env, +w: Nat, +h: Nat, +g: CO.Ground(v, w, h), +k: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: F.Fired(v, k, u, q, c), +eu: C.At(B.shift(E.tiles_of(v)), k, u), +ov: M.Yes(C.is_oven_block(B.block_of(u))), +l: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +et: C.At(B.shift(E.tiles_of(v)), l, t), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), l, M.Silicon{})), +e: M.Yes(CL.hopped(u, t, E.site(v), M.Silicon{}, C.Stop{k, Game.East{}, 0n}, l, C.Stop{l, d, n})), x: Z.Found(v, l, t)) -> CB.Out(E.foot(v), E.view(v), q):
  (+z, y) = x
  on_spot(z, v, w, h, g, k, u, q, c, hq, eu, ov, l, d, n, t, et, ct, e, y)

def oven_letter(b: B.Block, +h: M.Yes(C.is_oven_block(b))) -> {C.block_letter(b) == C.Oven{} : C.Letter}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({C.block_letter(B.Node{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({C.block_letter(B.Conveyor{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({C.block_letter(B.Titanium{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({C.block_letter(B.Armored{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({C.block_letter(B.Plastanium{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({C.block_letter(B.Junction{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({C.block_letter(B.Bridge{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({C.block_letter(B.Phase{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({C.block_letter(B.Sorter{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({C.block_letter(B.Inverted{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Router{}:
      Empty.absurd({C.block_letter(B.Router{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({C.block_letter(B.Distributor{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({C.block_letter(B.Overflow{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({C.block_letter(B.Underflow{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({C.block_letter(B.Unloader{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({C.block_letter(B.Driver{}) == C.Oven{} : C.Letter}, M.clash(h))
    case B.Void{}:
      Empty.absurd({C.block_letter(B.Void{}) == C.Oven{} : C.Letter}, M.clash(h))

def taken_by(+v: E.Env, +w: Nat, +h: Nat, +g: CO.Ground(v, w, h), +k: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: F.Fired(v, k, u, q, c), +eu: C.At(B.shift(E.tiles_of(v)), k, u), +ov: M.Yes(C.is_oven_block(B.block_of(u))), +l: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +et: C.At(E.site(v), l, t), +ct: M.Yes(C.carries(E.site(v), M.Silicon{}, C.Stop{l, d, n})), +e: M.Yes(CL.hopped(u, t, E.site(v), M.Silicon{}, C.Stop{k, Game.East{}, 0n}, l, C.Stop{l, d, n})), x: Cr.Sort(E.tiles_of(v), E.ins_of(v), E.outs_of(v), l, t)) -> CB.Out(E.foot(v), E.view(v), q):
  match x:
    case Inl{+ow}:
      on_seat(v, w, h, g, k, u, q, c, hq, eu, ov, l, d, n, t, ow, CC.carry_at(v, K.Sil{}, C.Stop{l, d, n}, t, et, ct), e, CS.own_found(v, CO.g_laid(v, w, h, g), l, t, et, C.at_short(B.shift(E.tiles_of(v)), l, t, ow), En.not_if(C.is_void(B.block_of(t)), y => C.own_sink(E.tiles_of(v), E.ins_of(v), E.outs_of(v), CO.g_world(v, w, h, g), l, t, ow, y))))
    case Inr{(+ge, r)}:
      Empty.absurd(CB.Out(E.foot(v), E.view(v), q), Cr.take_far(E.tiles_of(v), E.ins_of(v), E.outs_of(v), CO.g_world(v, w, h, g), k, Game.East{}, 0n, u, eu, Equal.trans(C.Letter, C.letter(k, B.tlen(B.shift(E.tiles_of(v))), C.ground(E.tiles_of(v), E.ins_of(v), E.outs_of(v))), C.block_letter(B.block_of(u)), C.Oven{}, C.own_letter(E.tiles_of(v), E.ins_of(v), E.outs_of(v), k, u, eu), oven_letter(B.block_of(u), ov)), l, ge, C.Stop{l, d, n}, {==}, t, et, CW.hop_more(u, t, E.site(v), M.Silicon{}, C.Stop{k, Game.East{}, 0n}, l, C.Stop{l, d, n}, e), r))

# Some tile takes the silicon of the smelter.
def emptied(r: +List<C.Stop>, +v: E.Env, +w: Nat, +h: Nat, +g: CO.Ground(v, w, h), +k: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: F.Fired(v, k, u, q, c), +eu: C.At(B.shift(E.tiles_of(v)), k, u), +ov: M.Yes(C.is_oven_block(B.block_of(u))), +l: CL.Lives(True{}, Nil{}, E.site(v), M.Silicon{}, C.body(k), r)) -> CB.Out(E.foot(v), E.view(v), q):
  match r:
    case Nil{}:
      Empty.absurd(CB.Out(E.foot(v), E.view(v), q), C.own_sink(E.tiles_of(v), E.ins_of(v), E.outs_of(v), CO.g_world(v, w, h, g), k, u, eu, C.ends_void(E.tiles_of(v), E.ins_of(v), E.outs_of(v), C.body(k), u, C.in_site(E.tiles_of(v), E.ins_of(v), E.outs_of(v), k, u, eu), l)))
    case Con{C.Stop{+j, +d, +n}, +r2}:
      +ts = {E.site(v) : +List<B.Tile>}
      +st = {CL.live_step(True{}, Nil{}, ts, M.Silicon{}, C.body(k), C.Stop{j, d, n}, r2, l) : M.Yes(CL.step(ts, M.Silicon{}, C.body(k), C.Stop{j, d, n}))}
      +ct = {CL.step_into(ts, M.Silicon{}, C.body(k), C.Stop{j, d, n}, st) : M.Yes(C.carries(ts, M.Silicon{}, C.Stop{j, d, n}))}
      C.tile_do(List.get(&2, B.Tile, ts, j), ts, j, M.Silicon{}, {==}, ct, CB.Out(E.foot(v), E.view(v), q), +t => +et => taken_by(v, w, h, g, k, u, q, c, hq, eu, ov, j, d, n, t, et, ct, CL.step_hop(ts, M.Silicon{}, C.body(k), C.Stop{j, d, n}, u, t, C.in_site(E.tiles_of(v), E.ins_of(v), E.outs_of(v), k, u, eu), et, st), Cr.kind(E.tiles_of(v), E.ins_of(v), E.outs_of(v), CO.g_world(v, w, h, g), j, t, et)))
