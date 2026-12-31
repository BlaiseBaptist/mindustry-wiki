import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastEnds.bend as N
import ./LastFire.bend as F
import ./LastGive.bend as I
import ./LastHop.bend as J
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastPorts.bend as Q
import ./LastRim.bend as D
import ./LastSeat.bend as S
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as Y
import ./LastTake.bend as U
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P

# A whole trail of a print (ChainLoad.brought, ChainLoad.carried) is a walk on the strip.

# ---- A sink hands nothing on ----

def void_gives(t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +d: Game.Rot, +o: Game.Rot, +it: M.Item, +h: {C.is_void(B.block_of(t)) == True{} : Bool}) -> {C.gives(t, ts, k, d, o, it) == False{} : Bool}:
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd({C.gives(B.Tile{B.Smelter{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Node{}:
          Empty.absurd({C.gives(B.Tile{B.Node{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Conveyor{}:
          Empty.absurd({C.gives(B.Tile{B.Conveyor{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Titanium{}:
          Empty.absurd({C.gives(B.Tile{B.Titanium{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Armored{}:
          Empty.absurd({C.gives(B.Tile{B.Armored{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Plastanium{}:
          Empty.absurd({C.gives(B.Tile{B.Plastanium{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Junction{}:
          Empty.absurd({C.gives(B.Tile{B.Junction{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Bridge{}:
          Empty.absurd({C.gives(B.Tile{B.Bridge{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Phase{}:
          Empty.absurd({C.gives(B.Tile{B.Phase{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Sorter{}:
          Empty.absurd({C.gives(B.Tile{B.Sorter{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Inverted{}:
          Empty.absurd({C.gives(B.Tile{B.Inverted{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Router{}:
          Empty.absurd({C.gives(B.Tile{B.Router{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Distributor{}:
          Empty.absurd({C.gives(B.Tile{B.Distributor{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Overflow{}:
          Empty.absurd({C.gives(B.Tile{B.Overflow{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Underflow{}:
          Empty.absurd({C.gives(B.Tile{B.Underflow{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Unloader{}:
          Empty.absurd({C.gives(B.Tile{B.Unloader{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Driver{}:
          Empty.absurd({C.gives(B.Tile{B.Driver{}, x, y, r, i, to, ls}, ts, k, d, o, it) == False{} : Bool}, M.clash(h))
        case B.Void{}:
          {==}

def void_source(b: B.Block, +h: {C.is_void(b) == True{} : Bool}) -> {C.is_source(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      Empty.absurd({C.is_source((B.Smelter{})) == False{} : Bool}, M.clash(h))
    case B.Node{}:
      Empty.absurd({C.is_source((B.Node{})) == False{} : Bool}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({C.is_source((B.Conveyor{})) == False{} : Bool}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({C.is_source((B.Titanium{})) == False{} : Bool}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({C.is_source((B.Armored{})) == False{} : Bool}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({C.is_source((B.Plastanium{})) == False{} : Bool}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({C.is_source((B.Junction{})) == False{} : Bool}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({C.is_source((B.Bridge{})) == False{} : Bool}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({C.is_source((B.Phase{})) == False{} : Bool}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({C.is_source((B.Sorter{})) == False{} : Bool}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({C.is_source((B.Inverted{})) == False{} : Bool}, M.clash(h))
    case B.Router{}:
      Empty.absurd({C.is_source((B.Router{})) == False{} : Bool}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({C.is_source((B.Distributor{})) == False{} : Bool}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({C.is_source((B.Overflow{})) == False{} : Bool}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({C.is_source((B.Underflow{})) == False{} : Bool}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({C.is_source((B.Unloader{})) == False{} : Bool}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({C.is_source((B.Driver{})) == False{} : Bool}, M.clash(h))
    case B.Void{}:
      {==}

def void_span(b: B.Block, +h: {C.is_void(b) == True{} : Bool}, +e: M.Yes(C.is_span(b))) -> Empty:
  match b:
    case B.Smelter{}:
      M.clash(h)
    case B.Node{}:
      M.clash(h)
    case B.Conveyor{}:
      M.clash(h)
    case B.Titanium{}:
      M.clash(h)
    case B.Armored{}:
      M.clash(h)
    case B.Plastanium{}:
      M.clash(h)
    case B.Junction{}:
      M.clash(h)
    case B.Bridge{}:
      M.clash(h)
    case B.Phase{}:
      M.clash(h)
    case B.Sorter{}:
      M.clash(h)
    case B.Inverted{}:
      M.clash(h)
    case B.Router{}:
      M.clash(h)
    case B.Distributor{}:
      M.clash(h)
    case B.Overflow{}:
      M.clash(h)
    case B.Underflow{}:
      M.clash(h)
    case B.Unloader{}:
      M.clash(h)
    case B.Driver{}:
      M.clash(h)
    case B.Void{}:
      M.clash(e)

def void_stack(b: B.Block, +h: {C.is_void(b) == True{} : Bool}, +e: M.Yes(B.stack_block(b))) -> Empty:
  match b:
    case B.Smelter{}:
      M.clash(h)
    case B.Node{}:
      M.clash(h)
    case B.Conveyor{}:
      M.clash(h)
    case B.Titanium{}:
      M.clash(h)
    case B.Armored{}:
      M.clash(h)
    case B.Plastanium{}:
      M.clash(h)
    case B.Junction{}:
      M.clash(h)
    case B.Bridge{}:
      M.clash(h)
    case B.Phase{}:
      M.clash(h)
    case B.Sorter{}:
      M.clash(h)
    case B.Inverted{}:
      M.clash(h)
    case B.Router{}:
      M.clash(h)
    case B.Distributor{}:
      M.clash(h)
    case B.Overflow{}:
      M.clash(h)
    case B.Underflow{}:
      M.clash(h)
    case B.Unloader{}:
      M.clash(h)
    case B.Driver{}:
      M.clash(h)
    case B.Void{}:
      M.clash(e)

def void_hop(+t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +h: {C.is_void(B.block_of(t)) == True{} : Bool}, +e: M.Yes(CL.hopped(t, u, ts, it, C.Stop{k, d, n}, l, C.Stop{l, r, m}))) -> Empty:
  C.or_do(CL.by_side(B.touching(t, u), t, u, ts, it, C.Stop{k, d, n}, l, C.Stop{l, r, m}), C.by_link(B.link_way(ts, t), C.Stop{l, r, m}) || C.by_stack(t, ts, l, C.Stop{l, r, m}), Empty, e,
    +g => CL.dead_side(B.touching(t, u), t, u, ts, it, k, d, n, l, C.Stop{l, r, m}, o => void_gives(t, ts, k, d, o, it, h), C.no_draw(B.block_of(t), u, it, void_source(B.block_of(t), h)), g),
    +g => C.or_do(C.by_link(B.link_way(ts, t), C.Stop{l, r, m}), C.by_stack(t, ts, l, C.Stop{l, r, m}), Empty, g,
      +c => void_span(B.block_of(t), h, C.link_owner(t, ts, C.Stop{l, r, m}, c)),
      +c => void_stack(B.block_of(t), h, M.left(B.stack_block(B.block_of(t)), B.is_place(C.ahead_of(ts, t), l), M.left(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(ts, t), l), C.same_stop(C.Stop{l, Game.East{}, 0n}, C.Stop{l, r, m}), c)))))

# A block that hands an item on isn't a sink.
def no_void(+t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +e: M.Yes(CL.hopped(t, u, ts, it, C.Stop{k, d, n}, l, C.Stop{l, r, m}))) -> {C.is_void(B.block_of(t)) == False{} : Bool}:
  N.not_if(C.is_void(B.block_of(t)), +h => void_hop(t, u, ts, it, k, d, n, l, r, m, h, e))

# ---- A step, taken apart ----

def Hopped(+ts: +List<B.Tile>, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat) -> Type:
  &t:B.Tile -> (&u:B.Tile -> (C.At(ts, k, t) & (C.At(ts, l, u) & (M.Yes(C.can(B.block_of(t), t, ts, k, it)) & (M.Yes(C.can(B.block_of(u), u, ts, l, it)) & M.Yes(CL.hopped(t, u, ts, it, C.Stop{k, d, n}, l, C.Stop{l, r, m})))))))

def hopped_of(p: Maybe<&2, B.Tile>, q: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +ep: {List.get(&2, B.Tile, ts, k) == p : Maybe<&2, B.Tile>}, +eq: {List.get(&2, B.Tile, ts, l) == q : Maybe<&2, B.Tile>},
    +c: M.Yes(C.can_at(p, ts, k, it)), +c2: M.Yes(C.can_at(q, ts, l, it)), +h: M.Yes(CL.hop(p, q, ts, it, C.Stop{k, d, n}, l, C.Stop{l, r, m}))) -> Hopped(ts, it, k, d, n, l, r, m):
  match p q:
    case None{} q:
      Empty.absurd(Hopped(ts, it, k, d, n, l, r, m), M.clash(h))
    case Some{+t} None{}:
      Empty.absurd(Hopped(ts, it, k, d, n, l, r, m), M.clash(h))
    case Some{+t} Some{+u}:
      (t, (u, (ep, (eq, (c, (c2, h))))))

def hopped_at(+ts: +List<B.Tile>, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +h: M.Yes(CL.step(ts, it, C.Stop{k, d, n}, C.Stop{l, r, m}))) -> Hopped(ts, it, k, d, n, l, r, m):
  +a = {C.carries(ts, it, C.Stop{k, d, n}) : Bool}
  +b = {C.carries(ts, it, C.Stop{l, r, m}) : Bool}
  +c = {CL.hop(List.get(&2, B.Tile, ts, k), List.get(&2, B.Tile, ts, l), ts, it, C.Stop{k, d, n}, l, C.Stop{l, r, m}) : Bool}
  +ab = {M.left(a && b, c, h) : M.Yes(a && b)}
  hopped_of(List.get(&2, B.Tile, ts, k), List.get(&2, B.Tile, ts, l), ts, it, k, d, n, l, r, m, {==}, {==}, M.left(a, b, ab), M.right(a, b, ab), M.right(a && b, c, h))

# ---- Where it enters ----

def low_stop(+c: Nat, +lc: M.Yes(Nat.is_le(c, 2n)), +l: Nat, +o: Game.Rot, +v: Nat, +d: Game.Rot, +m: Nat, +h: M.Yes(C.same_stop(C.Stop{l, o, c}, C.Stop{v, d, m}))) -> M.Yes(Nat.is_le(m, 2n)):
  %C.nat_true(c, m, M.right(P.same_rot(o, d), Nat.is_eq(c, m), M.right(Nat.is_eq(l, v), P.same_rot(o, d) && Nat.is_eq(c, m), h))) : M.Yes(Nat.is_le(_, 2n))
  lc

def low_in(b: B.Block, +l: Nat, +o: Game.Rot, +v: Nat, +d: Game.Rot, +m: Nat, +h: M.Yes(C.same_stop(C.arrive(b, l, o, 0n), C.Stop{v, d, m}))) -> M.Yes(Nat.is_le(m, 2n)):
  match b:
    case B.Smelter{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Node{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Conveyor{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Titanium{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Armored{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Plastanium{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Junction{}:
      low_stop(0n, {==}, l, o, v, d, m, h)
    case B.Bridge{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Phase{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Sorter{}:
      low_stop(1n, {==}, l, o, v, d, m, h)
    case B.Inverted{}:
      low_stop(1n, {==}, l, o, v, d, m, h)
    case B.Router{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Distributor{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Overflow{}:
      low_stop(1n, {==}, l, o, v, d, m, h)
    case B.Underflow{}:
      low_stop(1n, {==}, l, o, v, d, m, h)
    case B.Unloader{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Driver{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)
    case B.Void{}:
      low_stop(0n, {==}, l, Game.East{}, v, d, m, h)

def EnteredBy(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +it: M.Item, +a: C.Stop) -> Type:
  &n:Nat -> (&p:P.Inlet -> M.Both(C.InAt(ins, n, p), M.Both(M.Yes(M.same_item(C.in_item(p), it)), M.Yes(CL.let_in(C.find_at(ts, C.port_cell(C.in_x(p), C.in_y(p)), 0n), ts, B.back(C.in_side(p)), it, a)))))

def entered_later(+p0: P.Inlet, +r: +List<P.Inlet>, +ts: +List<B.Tile>, +it: M.Item, +a: C.Stop, h: EnteredBy(r, ts, it, a)) -> EnteredBy(p0 <> r, ts, it, a):
  (n, b) = h
  (1n+n, b)

def entered_by(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +it: M.Item, +a: C.Stop, +h: M.Yes(CL.enters(ins, ts, it, a))) -> EnteredBy(ins, ts, it, a):
  match ins:
    case Nil{}:
      Empty.absurd(EnteredBy(Nil{}, ts, it, a), M.clash(h))
    case Con{P.Inlet{+x, +y, +s, +i, +q}, +r}:
      +si = {M.same_item(i, it) : Bool}
      +le = {CL.let_in(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s), it, a) : Bool}
      C.or_do(si && le, CL.enters(r, ts, it, a), EnteredBy(P.Inlet{x, y, s, i, q} <> r, ts, it, a), h,
        +z => (0n, (P.Inlet{x, y, s, i, q}, ({==}, (M.left(si, le, z), M.right(si, le, z))))), +z => entered_later(P.Inlet{x, y, s, i, q}, r, ts, it, a, entered_by(r, ts, it, a, z)))

# What all walks are about: the tables of the frame, the print's place in it, and its edges.
def Ground(+v: E.Env, +w: Nat, +h: Nat) -> Data:
  M.Both(E.Facts(v), M.Both(X.Ovens(v), M.Both(Z.Laid(v), N.Edges(v, w, h))))

def g_facts(+v: E.Env, +w: Nat, +h: Nat, g: Ground(v, w, h)) -> E.Facts(v):
  (a, b) = g
  a

def g_ovens(+v: E.Env, +w: Nat, +h: Nat, g: Ground(v, w, h)) -> X.Ovens(v):
  (a, b) = g
  (c, d) = b
  c

def g_laid(+v: E.Env, +w: Nat, +h: Nat, g: Ground(v, w, h)) -> Z.Laid(v):
  (a, b) = g
  (c, d) = b
  (e, f) = d
  e

def g_edges(+v: E.Env, +w: Nat, +h: Nat, g: Ground(v, w, h)) -> N.Edges(v, w, h):
  (a, b) = g
  (c, d) = b
  (e, f) = d
  f

def g_world(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h)) -> C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)):
  C.world(E.tiles_of(v), E.ins_of(v), E.outs_of(v), Z.laid_all(v, g_laid(v, w, h, g)))

def lets_in(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +rw: M.Yes(K.raw(i)), h: V.Lets_in(f, vs, i, a)) -> R.Srv(i, f, vs, a):
  match i:
    case K.Coal{}:
      (Nil{}, h)
    case K.Sand{}:
      (Nil{}, h)
    case K.Sil{}:
      Empty.absurd(R.Srv(K.Sil{}, f, vs, a), M.clash(rw))

# Coal and sand go with a carry, silicon against it.
def with(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +b: K.Stop, +rw: M.Yes(K.raw(i)), c: R.Carry(i, f, vs, a, b), s: R.Srv(i, f, vs, a)) -> R.Srv(i, f, vs, b):
  match i:
    case K.Coal{}:
      c(s)
    case K.Sand{}:
      c(s)
    case K.Sil{}:
      Empty.absurd(R.Srv(K.Sil{}, f, vs, b), M.clash(rw))

def in_at(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: E.Seated(v, l, u, z, q), +s: Game.Rot, +d: Game.Rot, +m: Nat, +c: M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i))), +po: M.Yes(I.poised(B.block_of(u), d, m)), +lo: M.Yes(Nat.is_le(m, 2n)),
    +a: M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(s), 0n), C.Stop{l, d, m})), +t: M.Yes(C.is_span(B.block_of(u)) || CL.takes(u, E.site(v), B.back(s), True{}, W.item_of(i))), r: D.Rimmed(v, G.js_of(q), s, K.Of{i})) -> R.Srv(i, E.foot(v), E.view(v), E.stop(v, C.Stop{l, d, m})):
  (+j, r1) = r
  (+mj, r2) = r1
  (sr, ri) = r2
  +tn = {G.turn_of(E.frame(v)) : G.Turn}
  %Equal.sym(K.Stop, E.stop(v, C.Stop{l, d, m}), E.at(v, u, d, m), E.stop_at(v, l, u, z, q, st, d, m)) : R.Srv(i, E.foot(v), E.view(v), _)
  with(i, E.foot(v), E.view(v), K.At{j, E.dir(v, u, d), m}, E.at(v, u, d, m), rw, E.of_tile(v, g_facts(v, w, h, g), i, l, u, z, q, st, d, m, po, j, mj),
    lets_in(i, E.foot(v), E.view(v), K.At{j, E.dir(v, u, d), m}, rw, (G.tn(tn, s), (sr, (ri,
      R.asks(E.view(v), j, E.kind(v, u, l), K.Enter{K.back(G.tn(tn, s)), E.dir(v, u, d), m}, R.are_at(G.js_of(q), E.view(v), E.kind(v, u, l), j, E.are_of(v, g_facts(v, w, h, g), l, u, z, q, st), mj),
        (%Equal.sym(Game.Rot, K.back(G.tn(tn, s)), G.tn(tn, B.back(s)), I.back_tn(tn, s)) : M.Yes(K.ask(K.Enter{_, E.dir(v, u, d), m}, E.kind(v, u, l)))
          U.enters_ok(u, l, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), i, B.back(s), l, l, d, m, E.s_no(v, l, u, z, q, st), E.s_nv(v, l, u, z, q, st), c, lo, a, t))))))))

# What is known of a stop of a trail.
def Good(+v: E.Env, +i: K.Item, +k: Nat, +d: Game.Rot, +n: Nat) -> Type:
  &t:B.Tile -> (C.At(E.site(v), k, t) & (M.Yes(I.poised(B.block_of(t), d, n)) & R.Srv(i, E.foot(v), E.view(v), E.stop(v, C.Stop{k, d, n}))))

def in_seat(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +m: Nat, +p: P.Inlet, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: E.Seated(v, l, u, z, q), +ov: M.Yes(C.over_link(u, C.port_cell(C.in_x(p), C.in_y(p)))), +lo: M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), C.in_x(p), C.in_y(p), C.in_side(p))),
    +c: M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), k), E.site(v), k, W.item_of(i))), +ek: {l == k : Nat}, +hi: M.Yes(W.has_in(E.ins_of(v), W.item_of(i), 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p))),
    +a: M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m})), +t: M.Yes(C.is_span(B.block_of(u)) || CL.takes(u, E.site(v), B.back(C.in_side(p)), True{}, W.item_of(i)))) -> Good(v, i, k, d, m):
  %ek : Good(v, i, _, d, m)
  +a1 = {(%Equal.sym(Nat, l, k, ek) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{_, d, m}))
    a) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{l, d, m}))}
  +c1 = {(%E.s_at(v, l, u, z, q, st) : M.Yes(C.can_at(_, E.site(v), l, W.item_of(i)))
    (%Equal.sym(Nat, l, k, ek) : M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), _), E.site(v), _, W.item_of(i)))
      c)) : M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i)))}
  +l2 = {low_in(B.block_of(u), l, B.back(C.in_side(p)), l, d, m, a1) : M.Yes(Nat.is_le(m, 2n))}
  +po = {E.lands(B.block_of(u), l, B.back(C.in_side(p)), 0n, l, d, m, a1, l2) : M.Yes(I.poised(B.block_of(u), d, m))}
  (u, (E.s_at(v, l, u, z, q, st), (po, in_at(v, w, h, g, i, rw, l, u, z, q, st, C.in_side(p), d, m, c1, po, l2, a1, t,
    N.at_edge(v, w, h, g_edges(v, w, h, g), l, u, z, q, st, C.in_x(p), C.in_y(p), C.in_side(p), K.Of{i}, ov, lo, N.in_port(i, E.ins_of(v), E.outs_of(v), 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p), rw, hi, Q.one_port(E.tiles_of(v), E.ins_of(v), E.outs_of(v), g_world(v, w, h, g), 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p))))))))

def in_dock(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +m: Nat, +n: Nat, +p: P.Inlet, +c: M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), k), E.site(v), k, W.item_of(i))), +ei: C.InAt(E.ins_of(v), n, p), +si: M.Yes(M.same_item(C.in_item(p), W.item_of(i))),
    +le: M.Yes(CL.let_in(C.find_at(E.site(v), C.port_cell(C.in_x(p), C.in_y(p)), 0n), E.site(v), B.back(C.in_side(p)), W.item_of(i), C.Stop{k, d, m})), dk: Z.Docked(v, C.in_x(p), C.in_y(p), C.in_side(p))) -> Good(v, i, k, d, m):
  (+l, a1) = dk
  (+u, a2) = a1
  (+z, a3) = a2
  (+q, a4) = a3
  (st, a5) = a4
  (ov, a6) = a5
  (lo, fi) = a6
  +x = {(%fi : M.Yes(CL.let_in(_, E.site(v), B.back(C.in_side(p)), W.item_of(i), C.Stop{k, d, m}))
    le) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}) && (C.is_span(B.block_of(u)) || CL.takes(u, E.site(v), B.back(C.in_side(p)), True{}, W.item_of(i))))}
  +y = {M.left(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}), C.is_span(B.block_of(u)) || CL.takes(u, E.site(v), B.back(C.in_side(p)), True{}, W.item_of(i)), x) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}))}
  in_seat(v, w, h, g, i, rw, k, d, m, p, l, u, z, q, st, ov, lo, c, Equal.sym(Nat, k, l, C.stop_at(B.block_of(u), l, B.back(C.in_side(p)), 0n, C.Stop{k, d, m}, y)), N.in_has(E.ins_of(v), n, p, W.item_of(i), ei, si), y,
    M.right(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}), C.is_span(B.block_of(u)) || CL.takes(u, E.site(v), B.back(C.in_side(p)), True{}, W.item_of(i)), x))

def in_good(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +m: Nat, +c: M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), k), E.site(v), k, W.item_of(i))), e: EnteredBy(E.ins_of(v), E.site(v), W.item_of(i), C.Stop{k, d, m})) -> Good(v, i, k, d, m):
  (+n, e1) = e
  (+p, e2) = e1
  (+ei, e3) = e2
  (si, le) = e3
  in_dock(v, w, h, g, i, rw, k, d, m, n, p, c, ei, si, le, Z.dock_in(v, g_laid(v, w, h, g), n, p, ei))

# ---- Coal and sand, from the inlet to a smelter ----

def stay_of(+v: E.Env, +k: Nat, +d: Game.Rot, +n: Nat, +r: +List<C.Stop>, +h: M.Yes(C.stays(C.Stop{k, d, n} <> r, E.site(v), E.own(v)))) -> M.Yes(Nat.is_lt(k, E.own(v)) || C.span_at(List.get(&2, B.Tile, E.site(v), k))):
  M.left(Nat.is_lt(k, E.own(v)) || C.span_at(List.get(&2, B.Tile, E.site(v), k)), C.stays(r, E.site(v), E.own(v)), h)

def rest_stay(+v: E.Env, +k: Nat, +d: Game.Rot, +n: Nat, +r: +List<C.Stop>, +h: M.Yes(C.stays(C.Stop{k, d, n} <> r, E.site(v), E.own(v)))) -> M.Yes(C.stays(r, E.site(v), E.own(v))):
  M.right(Nat.is_lt(k, E.own(v)) || C.span_at(List.get(&2, B.Tile, E.site(v), k)), C.stays(r, E.site(v), E.own(v)), h)

# From b, the item comes to the stop k, d, n.
def raw_step(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +t: B.Tile, +u: B.Tile, +ek: C.At(E.site(v), k, t), +el: C.At(E.site(v), l, u), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i))),
    +e: M.Yes(CL.hopped(u, t, E.site(v), W.item_of(i), C.Stop{l, r, m}, k, C.Stop{k, d, n})), fk: Z.Found(v, k, t), fl: Z.Found(v, l, u), o: Good(v, i, l, r, m)) -> Good(v, i, k, d, n):
  (+wk, gk) = fk
  (+wl, gl) = fl
  (+u1, o1) = o
  (+e1, o2) = o1
  (+p1, s) = o2
  +po = {(%C.at_same(E.site(v), l, u1, u, e1, el) : M.Yes(I.poised(B.block_of(_), r, m))
    p1) : M.Yes(I.poised(B.block_of(u), r, m))}
  (t, (ek, (J.hop_poised(u, t, E.site(v), W.item_of(i), l, r, m, k, d, n, e), with(i, E.foot(v), E.view(v), E.stop(v, C.Stop{l, r, m}), E.stop(v, C.Stop{k, d, n}), rw,
    Y.stride(v, g_facts(v, w, h, g), g_ovens(v, w, h, g), i, l, u, wl, gl, k, t, wk, gk, r, m, d, n, po, cu, ct, e), s))))

def void_at(m: Maybe<&2, B.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      C.is_void(B.block_of(t))

def not_void(+v: E.Env, +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +h: {void_at(List.get(&2, B.Tile, E.site(v), k)) == False{} : Bool}) -> {C.is_void(B.block_of(t)) == False{} : Bool}:
  %e : {void_at(_) == False{} : Bool}
  h

def giver(+v: E.Env, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, h: Hopped(E.site(v), it, k, d, n, l, r, m)) -> {void_at(List.get(&2, B.Tile, E.site(v), k)) == False{} : Bool}:
  (+t, x1) = h
  (+u, x2) = x1
  (+e, x3) = x2
  (e2, x4) = x3
  (c, x5) = x4
  (c2, g) = x5
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), k), Some{t}, e) : {void_at(_) == False{} : Bool}
  no_void(t, u, E.site(v), it, k, d, n, l, r, m, g)

def raw_mid(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +t: B.Tile, +u: B.Tile, +ek: C.At(E.site(v), k, t), +el: C.At(E.site(v), l, u), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i))),
    +e: M.Yes(CL.hopped(u, t, E.site(v), W.item_of(i), C.Stop{l, r, m}, k, C.Stop{k, d, n})), +sk: M.Yes(Nat.is_lt(k, E.own(v)) || C.span_at(List.get(&2, B.Tile, E.site(v), k))), +sl: M.Yes(Nat.is_lt(l, E.own(v)) || C.span_at(List.get(&2, B.Tile, E.site(v), l))), +nv: {void_at(List.get(&2, B.Tile, E.site(v), k)) == False{} : Bool}, o: Good(v, i, l, r, m)) -> Good(v, i, k, d, n):
  raw_step(v, w, h, g, i, rw, k, d, n, l, r, m, t, u, ek, el, ct, cu, e, Z.place(v, g_laid(v, w, h, g), k, t, ek, sk, not_void(v, k, t, ek, nv)), Z.place(v, g_laid(v, w, h, g), l, u, el, sl, no_void(u, t, E.site(v), W.item_of(i), l, r, m, k, d, n, e)), o)

def raw_hop(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +sk: M.Yes(Nat.is_lt(k, E.own(v)) || C.span_at(List.get(&2, B.Tile, E.site(v), k))), +sl: M.Yes(Nat.is_lt(l, E.own(v)) || C.span_at(List.get(&2, B.Tile, E.site(v), l))),
    +nv: {void_at(List.get(&2, B.Tile, E.site(v), k)) == False{} : Bool}, o: Good(v, i, l, r, m), x: Hopped(E.site(v), W.item_of(i), l, r, m, k, d, n)) -> Good(v, i, k, d, n):
  (+u, x1) = x
  (+t, x2) = x1
  (+el, x3) = x2
  (+ek, x4) = x3
  (+cu, x5) = x4
  (+ct, e) = x5
  raw_mid(v, w, h, g, i, rw, k, d, n, l, r, m, t, u, ek, el, ct, cu, e, sk, sl, nv, o)

def enters_last(m: Maybe<&2, C.Stop>, +v: E.Env, +it: M.Item) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{a}:
      CL.enters(E.ins_of(v), E.site(v), it, a)

def raw_walk(xs: +List<C.Stop>, +v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +n: Nat, +nv: {void_at(List.get(&2, B.Tile, E.site(v), k)) == False{} : Bool}, +c: M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), k), E.site(v), k, W.item_of(i))),
    +ro: M.Yes(CL.route(C.Stop{k, d, n} <> xs, False{}, E.site(v), W.item_of(i))), +st: M.Yes(C.stays(C.Stop{k, d, n} <> xs, E.site(v), E.own(v))), +en: M.Yes(enters_last(C.last(C.Stop{k, d, n} <> xs), v, W.item_of(i)))) -> Good(v, i, k, d, n):
  match xs:
    case Nil{}:
      in_good(v, w, h, g, i, rw, k, d, n, c, entered_by(E.ins_of(v), E.site(v), W.item_of(i), C.Stop{k, d, n}, en))
    case Con{C.Stop{+l, +r, +m}, +rest}:
      +sp = {CL.step(E.site(v), W.item_of(i), C.Stop{l, r, m}, C.Stop{k, d, n}) : Bool}
      +ot = {CL.route(C.Stop{l, r, m} <> rest, False{}, E.site(v), W.item_of(i)) : Bool}
      +hp = {CL.hop(List.get(&2, B.Tile, E.site(v), l), List.get(&2, B.Tile, E.site(v), k), E.site(v), W.item_of(i), C.Stop{l, r, m}, k, C.Stop{k, d, n}) : Bool}
      +ca = {C.carries(E.site(v), W.item_of(i), C.Stop{l, r, m}) : Bool}
      +cb = {C.carries(E.site(v), W.item_of(i), C.Stop{k, d, n}) : Bool}
      +s1 = {M.left(sp, ot, ro) : M.Yes(sp)}
      raw_hop(v, w, h, g, i, rw, k, d, n, l, r, m, stay_of(v, k, d, n, C.Stop{l, r, m} <> rest, st), stay_of(v, l, r, m, rest, rest_stay(v, k, d, n, C.Stop{l, r, m} <> rest, st)), nv,
        raw_walk(rest, v, w, h, g, i, rw, l, r, m, giver(v, W.item_of(i), l, r, m, k, d, n, hopped_at(E.site(v), W.item_of(i), l, r, m, k, d, n, s1)), M.left(ca, cb, M.left(ca && cb, hp, s1)), M.right(sp, ot, ro), rest_stay(v, k, d, n, C.Stop{l, r, m} <> rest, st), en),
        hopped_at(E.site(v), W.item_of(i), l, r, m, k, d, n, s1))

# ---- Silicon, from a smelter to an outlet ----

def against(+f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +b: K.Stop, c: R.Carry(K.Sil{}, f, vs, a, b), s: R.Srv(K.Sil{}, f, vs, b)) -> R.Srv(K.Sil{}, f, vs, a):
  c(s)

# It leaves from the stop k, d, n, and block k isn't a sink.
def Leaves(+v: E.Env, +k: Nat, +d: Game.Rot, +n: Nat) -> Type:
  {void_at(List.get(&2, B.Tile, E.site(v), k)) == False{} : Bool} & R.Srv(K.Sil{}, E.foot(v), E.view(v), E.stop(v, C.Stop{k, d, n}))

def out_at(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: E.Seated(v, l, u, z, q), +s: Game.Rot, +d: Game.Rot, +m: Nat, +c: M.Yes(C.can(B.block_of(u), u, E.site(v), l, M.Silicon{})), +po: M.Yes(I.poised(B.block_of(u), d, m)),
    +t: M.Yes(C.gives(u, E.site(v), l, d, s, M.Silicon{})), r: D.Rimmed(v, G.js_of(q), s, K.Outs{})) -> R.Srv(K.Sil{}, E.foot(v), E.view(v), E.stop(v, C.Stop{l, d, m})):
  (+j, r1) = r
  (+mj, r2) = r1
  (sr, ri) = r2
  +tn = {G.turn_of(E.frame(v)) : G.Turn}
  %Equal.sym(K.Stop, E.stop(v, C.Stop{l, d, m}), E.at(v, u, d, m), E.stop_at(v, l, u, z, q, st, d, m)) : R.Srv(K.Sil{}, E.foot(v), E.view(v), _)
  against(E.foot(v), E.view(v), E.at(v, u, d, m), K.At{j, E.dir(v, u, d), m}, E.to_tile(v, g_facts(v, w, h, g), K.Sil{}, l, u, z, q, st, d, m, po, j, mj), (Nil{}, (G.tn(tn, s), (sr, (ri,
    R.asks(E.view(v), j, E.kind(v, u, l), K.Give{K.Sil{}, E.dir(v, u, d), m, G.tn(tn, s)}, R.are_at(G.js_of(q), E.view(v), E.kind(v, u, l), j, E.are_of(v, g_facts(v, w, h, g), l, u, z, q, st), mj),
      I.gives_ok(u, l, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), K.Sil{}, d, m, s, E.s_no(v, l, u, z, q, st), c, po, t)))))))

def out_seat(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +k: Nat, +d: Game.Rot, +m: Nat, +t: B.Tile, +ek: C.At(E.site(v), k, t), +po: M.Yes(I.poised(B.block_of(t), d, m)), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, M.Silicon{})), +p: P.Outlet, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: E.Seated(v, l, u, z, q),
    +ov: M.Yes(C.over_link(u, C.port_cell(C.out_x(p), C.out_y(p)))), +lo: M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), C.out_x(p), C.out_y(p), C.out_side(p))), +hi: M.Yes(W.has_out(E.outs_of(v), 4n+C.out_x(p), 4n+C.out_y(p), C.out_side(p))), +e: {l == k : Nat}, +gv: M.Yes(C.gives(u, E.site(v), l, d, C.out_side(p), M.Silicon{}))) -> Leaves(v, k, d, m):
  +tu = {C.at_same(E.site(v), k, t, u, ek, (%e : C.At(E.site(v), _, u)
    E.s_at(v, l, u, z, q, st))) : {t == u : B.Tile}}
  +p1 = {(%tu : M.Yes(I.poised(B.block_of(_), d, m))
    po) : M.Yes(I.poised(B.block_of(u), d, m))}
  +c1 = {(%tu : M.Yes(C.can(B.block_of(_), _, E.site(v), l, M.Silicon{}))
    (%Equal.sym(Nat, l, k, e) : M.Yes(C.can(B.block_of(t), t, E.site(v), _, M.Silicon{}))
      ct)) : M.Yes(C.can(B.block_of(u), u, E.site(v), l, M.Silicon{}))}
  %e : Leaves(v, _, d, m)
  ((%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), l), Some{u}, E.s_at(v, l, u, z, q, st)) : {void_at(_) == False{} : Bool}
    E.s_nv(v, l, u, z, q, st)), out_at(v, w, h, g, l, u, z, q, st, C.out_side(p), d, m, c1, p1, gv,
      N.at_edge(v, w, h, g_edges(v, w, h, g), l, u, z, q, st, C.out_x(p), C.out_y(p), C.out_side(p), K.Outs{}, ov, lo, N.out_port(E.ins_of(v), E.outs_of(v), 4n+C.out_x(p), 4n+C.out_y(p), C.out_side(p), hi, Q.one_port(E.tiles_of(v), E.ins_of(v), E.outs_of(v), g_world(v, w, h, g), 4n+C.out_x(p), 4n+C.out_y(p), C.out_side(p))))))

def out_dock(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +k: Nat, +d: Game.Rot, +m: Nat, +t: B.Tile, +ek: C.At(E.site(v), k, t), +po: M.Yes(I.poised(B.block_of(t), d, m)), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, M.Silicon{})), +n: Nat, +p: P.Outlet, +ei: C.OutAt(E.outs_of(v), n, p),
    +le: M.Yes(C.let_out(C.find_at(E.site(v), C.port_cell(C.out_x(p), C.out_y(p)), 0n), E.site(v), C.out_side(p), C.Stop{k, d, m})), dk: Z.Docked(v, C.out_x(p), C.out_y(p), C.out_side(p))) -> Leaves(v, k, d, m):
  (+l, a1) = dk
  (+u, a2) = a1
  (+z, a3) = a2
  (+q, a4) = a3
  (st, a5) = a4
  (ov, a6) = a5
  (lo, fi) = a6
  +x = {(%fi : M.Yes(C.let_out(_, E.site(v), C.out_side(p), C.Stop{k, d, m}))
    le) : M.Yes(Nat.is_eq(l, k) && C.gives(u, E.site(v), l, d, C.out_side(p), M.Silicon{}))}
  out_seat(v, w, h, g, k, d, m, t, ek, po, ct, p, l, u, z, q, st, ov, lo, N.out_has(E.outs_of(v), n, p, ei), C.nat_true(l, k, M.left(Nat.is_eq(l, k), C.gives(u, E.site(v), l, d, C.out_side(p), M.Silicon{}), x)), M.right(Nat.is_eq(l, k), C.gives(u, E.site(v), l, d, C.out_side(p), M.Silicon{}), x))

def out_good(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +k: Nat, +d: Game.Rot, +m: Nat, +t: B.Tile, +ek: C.At(E.site(v), k, t), +po: M.Yes(I.poised(B.block_of(t), d, m)), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, M.Silicon{})), e: C.LeavesBy(E.outs_of(v), E.site(v), C.Stop{k, d, m})) -> Leaves(v, k, d, m):
  (+n, e1) = e
  (+p, e2) = e1
  (+ei, le) = e2
  out_dock(v, w, h, g, k, d, m, t, ek, po, ct, n, p, ei, le, Z.dock_out(v, g_laid(v, w, h, g), n, p, ei))

def poised_at(m: Maybe<&2, B.Tile>, +d: Game.Rot, +n: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      I.poised(B.block_of(t), d, n)

def Poised(+v: E.Env, +k: Nat, +d: Game.Rot, +n: Nat) -> Bool:
  poised_at(List.get(&2, B.Tile, E.site(v), k), d, n)

def the_poised(+v: E.Env, +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +d: Game.Rot, +n: Nat, +h: M.Yes(Poised(v, k, d, n))) -> M.Yes(I.poised(B.block_of(t), d, n)):
  %e : M.Yes(poised_at(_, d, n))
  h

def next_poised(+v: E.Env, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, h: Hopped(E.site(v), it, k, d, n, l, r, m)) -> M.Yes(Poised(v, l, r, m)):
  (+t, x1) = h
  (+u, x2) = x1
  (e1, x3) = x2
  (+e, x4) = x3
  (c, x5) = x4
  (c2, g) = x5
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), l), Some{u}, e) : M.Yes(poised_at(_, r, m))
  J.hop_poised(t, u, E.site(v), it, k, d, n, l, r, m, g)

def out_first(m: Maybe<&2, B.Tile>, +v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +k: Nat, +d: Game.Rot, +n: Nat, +em: {List.get(&2, B.Tile, E.site(v), k) == m : Maybe<&2, B.Tile>}, +po: M.Yes(poised_at(m, d, n)), +c: M.Yes(C.can_at(m, E.site(v), k, M.Silicon{})), +le: M.Yes(C.leaves(E.outs_of(v), E.site(v), C.Stop{k, d, n}))) -> Leaves(v, k, d, n):
  match m:
    case None{}:
      Empty.absurd(Leaves(v, k, d, n), M.clash(po))
    case Some{+t}:
      out_good(v, w, h, g, k, d, n, t, em, po, c, C.leaves_by(E.outs_of(v), E.site(v), C.Stop{k, d, n}, le))

def sil_step(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +t: B.Tile, +u: B.Tile, +ek: C.At(E.site(v), k, t), +el: C.At(E.site(v), l, u), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, M.Silicon{})), +cu: M.Yes(C.can(B.block_of(u), u, E.site(v), l, M.Silicon{})),
    +e: M.Yes(CL.hopped(t, u, E.site(v), M.Silicon{}, C.Stop{k, d, n}, l, C.Stop{l, r, m})), +po: M.Yes(I.poised(B.block_of(t), d, n)), fk: Z.Found(v, k, t), fl: Z.Found(v, l, u)) -> E.carry(v, K.Sil{}, E.stop(v, C.Stop{k, d, n}), E.stop(v, C.Stop{l, r, m})):
  (+wk, gk) = fk
  (+wl, gl) = fl
  Y.stride(v, g_facts(v, w, h, g), g_ovens(v, w, h, g), K.Sil{}, k, t, wk, gk, l, u, wl, gl, d, n, r, m, po, ct, cu, e)

def sil_hop(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +sk: M.Yes(Nat.is_lt(k, E.own(v)) || C.span_at(List.get(&2, B.Tile, E.site(v), k))), +sl: M.Yes(Nat.is_lt(l, E.own(v)) || C.span_at(List.get(&2, B.Tile, E.site(v), l))), +po: M.Yes(Poised(v, k, d, n)),
    +nk: {void_at(List.get(&2, B.Tile, E.site(v), k)) == False{} : Bool}, o: Leaves(v, l, r, m), x: Hopped(E.site(v), M.Silicon{}, k, d, n, l, r, m)) -> Leaves(v, k, d, n):
  (+nl, s) = o
  (+t, x1) = x
  (+u, x2) = x1
  (+ek, x3) = x2
  (+el, x4) = x3
  (+ct, x5) = x4
  (+cu, e) = x5
  (nk, against(E.foot(v), E.view(v), E.stop(v, C.Stop{k, d, n}), E.stop(v, C.Stop{l, r, m}), sil_step(v, w, h, g, k, d, n, l, r, m, t, u, ek, el, ct, cu, e, the_poised(v, k, t, ek, d, n, po), Z.place(v, g_laid(v, w, h, g), k, t, ek, sk, not_void(v, k, t, ek, nk)), Z.place(v, g_laid(v, w, h, g), l, u, el, sl, not_void(v, l, u, el, nl))), s))

def leaves_last(m: Maybe<&2, C.Stop>, +v: E.Env) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{a}:
      C.leaves(E.outs_of(v), E.site(v), a)

def sil_walk(xs: +List<C.Stop>, +v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +k: Nat, +d: Game.Rot, +n: Nat, +po: M.Yes(Poised(v, k, d, n)), +c: M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), k), E.site(v), k, M.Silicon{})),
    +ro: M.Yes(CL.route(C.Stop{k, d, n} <> xs, True{}, E.site(v), M.Silicon{})), +st: M.Yes(C.stays(C.Stop{k, d, n} <> xs, E.site(v), E.own(v))), +en: M.Yes(leaves_last(C.last(C.Stop{k, d, n} <> xs), v))) -> Leaves(v, k, d, n):
  match xs:
    case Nil{}:
      out_first(List.get(&2, B.Tile, E.site(v), k), v, w, h, g, k, d, n, {==}, po, c, en)
    case Con{C.Stop{+l, +r, +m}, +rest}:
      +sp = {CL.step(E.site(v), M.Silicon{}, C.Stop{k, d, n}, C.Stop{l, r, m}) : Bool}
      +ot = {CL.route(C.Stop{l, r, m} <> rest, True{}, E.site(v), M.Silicon{}) : Bool}
      +hp = {CL.hop(List.get(&2, B.Tile, E.site(v), k), List.get(&2, B.Tile, E.site(v), l), E.site(v), M.Silicon{}, C.Stop{k, d, n}, l, C.Stop{l, r, m}) : Bool}
      +ca = {C.carries(E.site(v), M.Silicon{}, C.Stop{k, d, n}) : Bool}
      +cb = {C.carries(E.site(v), M.Silicon{}, C.Stop{l, r, m}) : Bool}
      +s1 = {M.left(sp, ot, ro) : M.Yes(sp)}
      sil_hop(v, w, h, g, k, d, n, l, r, m, stay_of(v, k, d, n, C.Stop{l, r, m} <> rest, st), stay_of(v, l, r, m, rest, rest_stay(v, k, d, n, C.Stop{l, r, m} <> rest, st)), po, giver(v, M.Silicon{}, k, d, n, l, r, m, hopped_at(E.site(v), M.Silicon{}, k, d, n, l, r, m, s1)),
        sil_walk(rest, v, w, h, g, l, r, m, next_poised(v, M.Silicon{}, k, d, n, l, r, m, hopped_at(E.site(v), M.Silicon{}, k, d, n, l, r, m, s1)), M.right(ca, cb, M.left(ca && cb, hp, s1)), M.right(sp, ot, ro), rest_stay(v, k, d, n, C.Stop{l, r, m} <> rest, st), en),
        hopped_at(E.site(v), M.Silicon{}, k, d, n, l, r, m, s1))
