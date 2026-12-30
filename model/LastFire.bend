import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastGive.bend as I
import ./LastHop.bend as J
import ./LastPlace.bend as G
import ./LastSeat.bend as S
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastTake.bend as U
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# Into a smelter and out of it.
#
# Chain lets a plastanium conveyor hand its stack to any block it faces, silicon to a smelter too. The strip has no such step,
# so a design in which a plastanium conveyor of the print faces a smelter is left out here (Fronts).

# Smelter number q stands at c.
def OvenNo(os: +List<G.Cell>, q: Nat, +c: G.Cell) -> Data:
  match os q:
    case Nil{} q:
      Empty
    case Con{+o, r} 0n:
      {o == c : G.Cell}
    case Con{o, r} 1n+i:
      OvenNo(r, i, c)

def oven_in(os: +List<G.Cell>, +q: Nat, +k: Nat, +c: G.Cell, h: OvenNo(os, q, c)) -> S.OvenIn(os, k, Nat.add(q, k), c):
  match os q:
    case Nil{} 0n:
      Empty.absurd(S.OvenIn(Nil{}, k, k, c), h)
    case Nil{} 1n+i:
      Empty.absurd(S.OvenIn(Nil{}, k, 1n+Nat.add(i, k), c), h)
    case Con{o, r} 0n:
      Inl{(h, {==})}
    case Con{o, r} 1n+i:
      Inr{(%A.add_succ(i, k) : S.OvenIn(r, 1n+k, _, c)
        oven_in(r, i, 1n+k, c, h))}

def oven_at(+os: +List<G.Cell>, +q: Nat, +c: G.Cell, h: OvenNo(os, q, c)) -> S.OvenIn(os, 0n, q, c):
  %A.add_zero(q) : S.OvenIn(os, 0n, _, c)
  oven_in(os, q, 0n, c, h)

# Block l, the tile u, is the print's smelter number q.
def Fired(+v: E.Env, +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell) -> Data:
  M.Both(C.At(E.site(v), l, u), M.Both(M.Yes(Nat.is_lt(l, E.own(v))), M.Both({W.is_oven(B.block_of(u)) == True{} : Bool}, M.Both(T.Sits(u, E.left(v), E.low(v), c), OvenNo(G.ovens_of(E.frame(v)), q, c)))))

def f_at(+v: E.Env, +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, h: Fired(v, l, u, q, c)) -> C.At(E.site(v), l, u):
  (a, r) = h
  a

def f_lt(+v: E.Env, +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, h: Fired(v, l, u, q, c)) -> M.Yes(Nat.is_lt(l, E.own(v))):
  (a, r) = h
  (b, r2) = r
  b

def f_is(+v: E.Env, +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, h: Fired(v, l, u, q, c)) -> {W.is_oven(B.block_of(u)) == True{} : Bool}:
  (a, r) = h
  (b, r2) = r
  (e, r3) = r2
  e

def f_sits(+v: E.Env, +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, h: Fired(v, l, u, q, c)) -> T.Sits(u, E.left(v), E.low(v), c):
  (a, r) = h
  (b, r2) = r
  (e, r3) = r2
  (f, g) = r3
  f

def f_no(+v: E.Env, +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, h: Fired(v, l, u, q, c)) -> OvenNo(G.ovens_of(E.frame(v)), q, c):
  (a, r) = h
  (b, r2) = r
  (e, r3) = r2
  (f, g) = r3
  g

def oven_block(b: B.Block, h: {W.is_oven(b) == True{} : Bool}) -> {b == B.Smelter{} : B.Block}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      S.false_yes({B.Node{} == B.Smelter{} : B.Block}, h)
    case B.Conveyor{}:
      S.false_yes({B.Conveyor{} == B.Smelter{} : B.Block}, h)
    case B.Titanium{}:
      S.false_yes({B.Titanium{} == B.Smelter{} : B.Block}, h)
    case B.Armored{}:
      S.false_yes({B.Armored{} == B.Smelter{} : B.Block}, h)
    case B.Plastanium{}:
      S.false_yes({B.Plastanium{} == B.Smelter{} : B.Block}, h)
    case B.Junction{}:
      S.false_yes({B.Junction{} == B.Smelter{} : B.Block}, h)
    case B.Bridge{}:
      S.false_yes({B.Bridge{} == B.Smelter{} : B.Block}, h)
    case B.Phase{}:
      S.false_yes({B.Phase{} == B.Smelter{} : B.Block}, h)
    case B.Sorter{}:
      S.false_yes({B.Sorter{} == B.Smelter{} : B.Block}, h)
    case B.Inverted{}:
      S.false_yes({B.Inverted{} == B.Smelter{} : B.Block}, h)
    case B.Router{}:
      S.false_yes({B.Router{} == B.Smelter{} : B.Block}, h)
    case B.Distributor{}:
      S.false_yes({B.Distributor{} == B.Smelter{} : B.Block}, h)
    case B.Overflow{}:
      S.false_yes({B.Overflow{} == B.Smelter{} : B.Block}, h)
    case B.Underflow{}:
      S.false_yes({B.Underflow{} == B.Smelter{} : B.Block}, h)
    case B.Unloader{}:
      S.false_yes({B.Unloader{} == B.Smelter{} : B.Block}, h)
    case B.Driver{}:
      S.false_yes({B.Driver{} == B.Smelter{} : B.Block}, h)
    case B.Void{}:
      S.false_yes({B.Void{} == B.Smelter{} : B.Block}, h)

def two_of(+u: B.Tile, +h: {W.is_oven(B.block_of(u)) == True{} : Bool}) -> {B.size(B.block_of(u)) == 2n : Nat}:
  Equal.cong(B.Block, Nat, B.size, B.block_of(u), B.Smelter{}, oven_block(B.block_of(u), h))

def oven_num(u: B.Tile, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +q: Nat, +c: G.Cell, h: T.Sits(u, lx, ly, c), +w: OvenNo(cs, q, c), +nu: G.Yes(G.numbered(cs, cs, 0n))) -> {W.no_of(cs, lx, ly, W.spot_of(Some{u}, True{})) == q : Nat}:
  match u:
    case B.Tile{b, +x, +y, r, i, None{}, ls}:
      (hx, hy) = h
      %Equal.sym(Nat, x, G.sx(lx, c), hx) : {G.cell_no(cs, lx, ly, _, y, 0n) == q : Nat}
      %Equal.sym(Nat, y, G.sy(ly, c), hy) : {G.cell_no(cs, lx, ly, G.sx(lx, c), _, 0n) == q : Nat}
      S.number(cs, lx, ly, q, c, oven_at(cs, q, c, w), nu)
    case B.Tile{b, +x, +y, r, i, Some{l}, ls}:
      (hx, hy) = h
      %Equal.sym(Nat, x, G.sx(lx, c), hx) : {G.cell_no(cs, lx, ly, _, y, 0n) == q : Nat}
      %Equal.sym(Nat, y, G.sy(ly, c), hy) : {G.cell_no(cs, lx, ly, G.sx(lx, c), _, 0n) == q : Nat}
      S.number(cs, lx, ly, q, c, oven_at(cs, q, c, w), nu)

# The smelter's stop.
def stop_oven(+v: E.Env, +nu: G.Yes(G.numbered(G.ovens_of(E.frame(v)), G.ovens_of(E.frame(v)), 0n)), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +h: Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat) -> {E.stop(v, C.Stop{l, d, n}) == K.Oven{q} : K.Stop}:
  +g = {E.frame(v) : G.Frame}
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), l), Some{u}, f_at(v, l, u, q, c, h)) : {W.stop_in(_, Nat.is_lt(l, E.own(v)), g, lx, ly, d, n) == K.Oven{q} : K.Stop}
  %Equal.sym(Bool, Nat.is_lt(l, E.own(v)), True{}, f_lt(v, l, u, q, c, h)) : {W.stop_in(Some{u}, _, g, lx, ly, d, n) == K.Oven{q} : K.Stop}
  %Equal.sym(Bool, W.is_oven(B.block_of(u)), True{}, f_is(v, l, u, q, c, h)) : {W.stop_if(_, W.no_of(G.ovens_of(g), lx, ly, W.spot_of(Some{u}, True{})), K.At{W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{u}, True{})), W.dir_if(W.steers(B.block_of(u)), G.tn(G.turn_of(g), d)), n}) == K.Oven{q} : K.Stop}
  Equal.cong(Nat, K.Stop, x => K.Oven{x}, W.no_of(G.ovens_of(g), lx, ly, W.spot_of(Some{u}, True{})), q, oven_num(u, G.ovens_of(g), lx, ly, q, c, f_sits(v, l, u, q, c, h), f_no(v, l, u, q, c, h), nu))

# ---- Into it ----

def fire_met(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: Fired(v, l, u, q, c), +o: Game.Rot, +e: {B.touching(t, u) == Some{o} : Maybe<&2, Game.Rot>}) ->
    S.Fired(G.js_of(p), E.foot(v), G.tn(G.turn_of(E.frame(v)), o), q):
  S.seat_fires(E.frame(v), E.foot(v), E.left(v), E.low(v), p, q, c, o, E.s_in(v, k, t, s, p, h), oven_at(G.ovens_of(E.frame(v)), q, c, f_no(v, l, u, q, c, hq)), E.beside_of(v, fa),
    (%E.s_size(v, k, t, s, p, h) : {G.touch_at(E.left(v), E.low(v), _, G.at_of(p), 2n, c) == Some{o} : Maybe<&2, Game.Rot>}
      (%two_of(u, f_is(v, l, u, q, c, hq)) : {G.touch_at(E.left(v), E.low(v), B.size(B.block_of(t)), G.at_of(p), _, c) == Some{o} : Maybe<&2, Game.Rot>}
        Equal.trans(Maybe<&2, Game.Rot>, G.touch_at(E.left(v), E.low(v), B.size(B.block_of(t)), G.at_of(p), B.size(B.block_of(u)), c), B.touching(t, u), Some{o}, E.touch_sits(t, u, E.left(v), E.low(v), G.at_of(p), c, E.s_sits(v, k, t, s, p, h), f_sits(v, l, u, q, c, hq)), e))))

# Coal or sand at tile j drops into smelter q.
def drop(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +d: Game.Rot, +n: Nat, +q: Nat, +rw: M.Yes(K.raw(i)), h: V.Drop(f, vs, i, j, d, n, q)) -> R.Carry(i, f, vs, K.At{j, d, n}, K.Oven{q}):
  match i:
    case K.Coal{}:
      s => R.longer(K.Coal{}, f, vs, K.Oven{q}, K.At{j, d, n}, h, s)
    case K.Sand{}:
      s => R.longer(K.Sand{}, f, vs, K.Oven{q}, K.At{j, d, n}, h, s)
    case K.Sil{}:
      S.false_yes(R.Carry(K.Sil{}, f, vs, K.At{j, d, n}, K.Oven{q}), rw)

def into(+v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +rw: M.Yes(K.raw(i)), +o: Game.Rot, +po: M.Yes(I.poised(B.block_of(t), d, n)), +g: M.Yes(K.ask(K.Give{i, E.dir(v, t, d), n, G.tn(G.turn_of(E.frame(v)), o)}, E.kind(v, t, k))),
    x: S.Fired(G.js_of(p), E.foot(v), G.tn(G.turn_of(E.frame(v)), o), q)) -> E.carry(v, i, E.at(v, t, d, n), K.Oven{q}):
  (+j, (+mj, y)) = x
  R.and_on(i, E.foot(v), E.view(v), E.at(v, t, d, n), K.At{j, E.dir(v, t, d), n}, K.Oven{q}, E.to_tile(v, fa, i, k, t, s, p, h, d, n, po, j, mj),
    drop(i, E.foot(v), E.view(v), j, E.dir(v, t, d), n, q, rw, (G.tn(G.turn_of(E.frame(v)), o), (y, R.asks(E.view(v), j, E.kind(v, t, k), K.Give{i, E.dir(v, t, d), n, G.tn(G.turn_of(E.frame(v)), o)}, R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), j, E.are_of(v, fa, k, t, s, p, h), mj), g)))))
