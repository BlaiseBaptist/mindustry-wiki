import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BlockPlace.bend as BP
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCanon.bend as KK
import ./LastCarry.bend as CA
import ./LastCheck.bend as V
import ./LastFromPlaces.bend as H
import ./LastFromTail.bend as TL
import ./LastFromTiles.bend as FT
import ./LastFromView.bend as F
import ./LastLoose.bend as Z
import ./LastPairs.bend as Q
import ./LastPlace.bend as G
import ./LastPlan.bend as Y
import ./LastPlanned.bend as PL
import ./LastRoles.bend as RO
import ./LastSorted.bend as D
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as SD
import ./LastView.bend as W
import ./LastWritten.bend as WR
import ./Machine.bend as M
import ./Ports.bend as P

# From the view of a print to its written-out plan, part 4: every cell has its tile, and what is linked is a phase conveyor.
# No inlet enters a bridge (LastLoose.dry).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def us(+v: E.Env) -> +List<B.Tile>:
  B.shift(E.tiles_of(v))

def tl(+v: E.Env) -> +List<B.Tile>:
  Q.tail_of(us(v), E.ins_of(v), E.outs_of(v))

def Dry(+v: E.Env) -> Data:
  Yes(Z.dry(E.ins_of(v), us(v)))

def tail_no(+v: E.Env, +dr: Dry(v)) -> Yes(Q.bare(tl(v))):
  Q.tail_bare(us(v), E.ins_of(v), E.outs_of(v), dr)

# ---- A tile outside ----

# k has a block that is not a plain one.
def live(k: K.K) -> Bool:
  match k:
    case K.Hub{}:
      True{}
    case K.Gate{}:
      True{}
    case K.End{}:
      True{}
    case K.Link{m, d}:
      True{}
    case K.Sort{c, s, x}:
      True{}
    case o:
      False{}

def live_belt(+r: Game.Rot, k: K.K, +l: Yes(live(k)), +h: Yes(K.has([k], K.Belt{r}))) -> Empty:
  match k:
    case K.Hub{}:
      M.clash(h)
    case K.Gate{}:
      M.clash(h)
    case K.End{}:
      M.clash(h)
    case K.Link{m, d}:
      M.clash(h)
    case K.Sort{True{}, True{}, True{}}:
      M.clash(h)
    case K.Sort{True{}, True{}, False{}}:
      M.clash(h)
    case K.Sort{True{}, False{}, True{}}:
      M.clash(h)
    case K.Sort{True{}, False{}, False{}}:
      M.clash(h)
    case K.Sort{False{}, True{}, True{}}:
      M.clash(h)
    case K.Sort{False{}, True{}, False{}}:
      M.clash(h)
    case K.Sort{False{}, False{}, True{}}:
      M.clash(h)
    case K.Sort{False{}, False{}, False{}}:
      M.clash(h)
    case K.Inert{}:
      M.clash(l)
    case K.Cross{}:
      M.clash(l)
    case K.Tray{}:
      M.clash(l)
    case K.Load{r2}:
      M.clash(l)
    case K.Belt{r2}:
      M.clash(l)
    case K.Arm{r2}:
      M.clash(l)
    case K.Unl{c, s, z}:
      M.clash(l)

def live_arm(+r: Game.Rot, k: K.K, +l: Yes(live(k)), +h: Yes(K.has([k], K.Arm{r}))) -> Empty:
  match k:
    case K.Hub{}:
      M.clash(h)
    case K.Gate{}:
      M.clash(h)
    case K.End{}:
      M.clash(h)
    case K.Link{m, d}:
      M.clash(h)
    case K.Sort{True{}, True{}, True{}}:
      M.clash(h)
    case K.Sort{True{}, True{}, False{}}:
      M.clash(h)
    case K.Sort{True{}, False{}, True{}}:
      M.clash(h)
    case K.Sort{True{}, False{}, False{}}:
      M.clash(h)
    case K.Sort{False{}, True{}, True{}}:
      M.clash(h)
    case K.Sort{False{}, True{}, False{}}:
      M.clash(h)
    case K.Sort{False{}, False{}, True{}}:
      M.clash(h)
    case K.Sort{False{}, False{}, False{}}:
      M.clash(h)
    case K.Inert{}:
      M.clash(l)
    case K.Cross{}:
      M.clash(l)
    case K.Tray{}:
      M.clash(l)
    case K.Load{r2}:
      M.clash(l)
    case K.Belt{r2}:
      M.clash(l)
    case K.Arm{r2}:
      M.clash(l)
    case K.Unl{c, s, z}:
      M.clash(l)

def live_inert(k: K.K, +l: Yes(live(k)), +h: Yes(K.has([k], K.Inert{}))) -> Empty:
  match k:
    case K.Hub{}:
      M.clash(h)
    case K.Gate{}:
      M.clash(h)
    case K.End{}:
      M.clash(h)
    case K.Link{m, d}:
      M.clash(h)
    case K.Sort{True{}, True{}, True{}}:
      M.clash(h)
    case K.Sort{True{}, True{}, False{}}:
      M.clash(h)
    case K.Sort{True{}, False{}, True{}}:
      M.clash(h)
    case K.Sort{True{}, False{}, False{}}:
      M.clash(h)
    case K.Sort{False{}, True{}, True{}}:
      M.clash(h)
    case K.Sort{False{}, True{}, False{}}:
      M.clash(h)
    case K.Sort{False{}, False{}, True{}}:
      M.clash(h)
    case K.Sort{False{}, False{}, False{}}:
      M.clash(h)
    case K.Inert{}:
      M.clash(l)
    case K.Cross{}:
      M.clash(l)
    case K.Tray{}:
      M.clash(l)
    case K.Load{r2}:
      M.clash(l)
    case K.Belt{r2}:
      M.clash(l)
    case K.Arm{r2}:
      M.clash(l)
    case K.Unl{c, s, z}:
      M.clash(l)

def out_dead(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +kj: K.K, +l: Yes(live(kj)), +ob: Yes(TL.out_b(b)),
    +h: Yes(K.has([kj], W.kind(B.Tile{b, x, y, r, i, to, ls}, k, g, lx, ly, ts, n)))) -> Empty:
  match b:
    case B.Smelter{}:
      M.clash(ob)
    case B.Node{}:
      M.clash(ob)
    case B.Conveyor{}:
      live_belt(G.tn(G.turn_of(g), r), kj, l, h)
    case B.Titanium{}:
      live_belt(G.tn(G.turn_of(g), r), kj, l, h)
    case B.Armored{}:
      live_arm(G.tn(G.turn_of(g), r), kj, l, h)
    case B.Plastanium{}:
      M.clash(ob)
    case B.Junction{}:
      M.clash(ob)
    case B.Bridge{}:
      M.clash(ob)
    case B.Phase{}:
      M.clash(ob)
    case B.Sorter{}:
      M.clash(ob)
    case B.Inverted{}:
      M.clash(ob)
    case B.Router{}:
      M.clash(ob)
    case B.Distributor{}:
      M.clash(ob)
    case B.Overflow{}:
      M.clash(ob)
    case B.Underflow{}:
      M.clash(ob)
    case B.Unloader{}:
      M.clash(ob)
    case B.Driver{}:
      M.clash(ob)
    case B.Void{}:
      live_inert(kj, l, h)

def out_dead_t(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +kj: K.K, +l: Yes(live(kj)), +ob: Yes(TL.out_b(B.block_of(t))), +h: Yes(K.has([kj], W.kind(t, k, g, lx, ly, ts, n)))) -> Empty:
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      out_dead(b, x, y, r, i, to, ls, k, g, lx, ly, ts, n, kj, l, ob, h)

def bare_at(xs: +List<B.Tile>, k: Nat, +t: B.Tile, +b: Yes(TL.bare(xs)), +e: C.At(xs, k, t)) -> Yes(TL.out_b(B.block_of(t))):
  match xs k:
    case Nil{} 0n:
      Empty.absurd(Yes(TL.out_b(B.block_of(t))), C.no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd(Yes(TL.out_b(B.block_of(t))), C.no_some(t, e))
    case Con{+u, +r} 0n:
      %C.some_eq(u, t, e) : Yes(TL.out_b(B.block_of(_)))
      M.left(TL.out_b(B.block_of(u)), TL.bare(r), b)
    case Con{+u, +r} 1n+j:
      bare_at(r, j, t, M.right(TL.out_b(B.block_of(u)), TL.bare(r), b), e)

# A tile of the site past the print's own is one of those outside.
def tail_at(xs: +List<B.Tile>, +ys: +List<B.Tile>, k: Nat, +t: B.Tile, +b: Yes(TL.bare(ys)), +e: C.At(List.append(&2, B.Tile, xs, ys), k, t), +n: {Nat.is_lt(k, B.tlen(xs)) == False{} : Bool}) -> Yes(TL.out_b(B.block_of(t))):
  match xs k:
    case Nil{} +k:
      bare_at(ys, k, t, b, e)
    case Con{u, r} 0n:
      Empty.absurd(Yes(TL.out_b(B.block_of(t))), M.clash(Equal.sym(Bool, True{}, False{}, n)))
    case Con{u, +r} 1n+j:
      tail_at(r, ys, j, t, b, e, n)

# ---- The tile of a cell ----

def bit(b: Bool) -> Yes(b) | {b == False{} : Bool}:
  match b:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{{==}}

# Tile k, the print's own, stands on the cell c of kind kj.
def Tiled(+v: E.Env, +k: Nat, +t: B.Tile, +c: G.Cell, +kj: K.K) -> Data:
  M.Both(C.At(E.site(v), k, t), M.Both(Yes(Nat.is_lt(k, E.own(v))), M.Both(T.Sits(t, E.left(v), E.low(v), c), M.Both(Yes(K.has([kj], E.kind(v, t, k))), {B.size(B.block_of(t)) == 1n : Nat}))))

def TileOf(+v: E.Env, +c: G.Cell, +kj: K.K) -> Type:
  &k:Nat -> (&t:B.Tile -> Tiled(v, k, t, c, kj))

def on_size(+v: E.Env, +ks: +List<K.K>, +k: Nat, +t: B.Tile, +j: Nat, +c: G.Cell, +kj: K.K, o: FT.On(v, ks, k, t, j, c, kj)) -> {B.size(B.block_of(t)) == 1n : Nat}:
  (a1, o4) = o
  (a2, o5) = o4
  (a3, o6) = o5
  (a4, z) = o6
  z

def tiled_on(+v: E.Env, +ks: +List<K.K>, +k: Nat, +t: B.Tile, +c: G.Cell, +kj: K.K, +e: C.At(E.site(v), k, t), +lt: Yes(Nat.is_lt(k, E.own(v))), +cv: Yes(B.covers(t, G.sx(E.left(v), c), G.sy(E.low(v), c))), +h: Yes(K.has([kj], E.kind(v, t, k))), o: FT.OnCell(v, ks, k, t)) -> TileOf(v, c, kj):
  (+j2, o1) = o
  (+c2, o2) = o1
  (+k2, o3) = o2
  +z = {on_size(v, ks, k, t, j2, c2, k2, o3) : {B.size(B.block_of(t)) == 1n : Nat}}
  (k, (t, (e, (lt, (FT.one_covers(t, E.left(v), E.low(v), c, z, cv), (h, z))))))

def kind_oven(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +o: {W.is_oven(B.block_of(t)) == True{} : Bool}) -> {W.kind(t, k, g, lx, ly, ts, n) == K.Inert{} : K.K}:
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          Empty.absurd({W.kind(B.Tile{B.Node{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Conveyor{}:
          Empty.absurd({W.kind(B.Tile{B.Conveyor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Titanium{}:
          Empty.absurd({W.kind(B.Tile{B.Titanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Armored{}:
          Empty.absurd({W.kind(B.Tile{B.Armored{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Plastanium{}:
          Empty.absurd({W.kind(B.Tile{B.Plastanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Junction{}:
          Empty.absurd({W.kind(B.Tile{B.Junction{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Bridge{}:
          Empty.absurd({W.kind(B.Tile{B.Bridge{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Phase{}:
          Empty.absurd({W.kind(B.Tile{B.Phase{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Sorter{}:
          Empty.absurd({W.kind(B.Tile{B.Sorter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Inverted{}:
          Empty.absurd({W.kind(B.Tile{B.Inverted{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Router{}:
          Empty.absurd({W.kind(B.Tile{B.Router{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Distributor{}:
          Empty.absurd({W.kind(B.Tile{B.Distributor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Overflow{}:
          Empty.absurd({W.kind(B.Tile{B.Overflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Underflow{}:
          Empty.absurd({W.kind(B.Tile{B.Underflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Unloader{}:
          Empty.absurd({W.kind(B.Tile{B.Unloader{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Driver{}:
          Empty.absurd({W.kind(B.Tile{B.Driver{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Void{}:
          Empty.absurd({W.kind(B.Tile{B.Void{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))

def kind_void(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +o: {C.is_void(B.block_of(t)) == True{} : Bool}) -> {W.kind(t, k, g, lx, ly, ts, n) == K.Inert{} : K.K}:
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd({W.kind(B.Tile{B.Smelter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Node{}:
          Empty.absurd({W.kind(B.Tile{B.Node{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Conveyor{}:
          Empty.absurd({W.kind(B.Tile{B.Conveyor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Titanium{}:
          Empty.absurd({W.kind(B.Tile{B.Titanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Armored{}:
          Empty.absurd({W.kind(B.Tile{B.Armored{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Plastanium{}:
          Empty.absurd({W.kind(B.Tile{B.Plastanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Junction{}:
          Empty.absurd({W.kind(B.Tile{B.Junction{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Bridge{}:
          Empty.absurd({W.kind(B.Tile{B.Bridge{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Phase{}:
          Empty.absurd({W.kind(B.Tile{B.Phase{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Sorter{}:
          Empty.absurd({W.kind(B.Tile{B.Sorter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Inverted{}:
          Empty.absurd({W.kind(B.Tile{B.Inverted{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Router{}:
          Empty.absurd({W.kind(B.Tile{B.Router{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Distributor{}:
          Empty.absurd({W.kind(B.Tile{B.Distributor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Overflow{}:
          Empty.absurd({W.kind(B.Tile{B.Overflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Underflow{}:
          Empty.absurd({W.kind(B.Tile{B.Underflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Unloader{}:
          Empty.absurd({W.kind(B.Tile{B.Unloader{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Driver{}:
          Empty.absurd({W.kind(B.Tile{B.Driver{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Inert{} : K.K}, M.clash(o))
        case B.Void{}:
          {==}

def inert_no(+x: K.K, +kj: K.K, +l: Yes(live(kj)), +h: Yes(K.has([kj], x)), +e: {x == K.Inert{} : K.K}) -> Empty:
  live_inert(kj, l, (%e : Yes(K.has([kj], _))
    h))

def tile_go(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +k: Nat, +t: B.Tile, +c: G.Cell, +kj: K.K, +l: Yes(live(kj)), +e: C.At(E.site(v), k, t), +cv: Yes(B.covers(t, G.sx(E.left(v), c), G.sy(E.low(v), c))), +h: Yes(K.has([kj], E.kind(v, t, k))),
    a: Yes(Nat.is_lt(k, E.own(v))) | {Nat.is_lt(k, E.own(v)) == False{} : Bool}, o: Yes(W.is_oven(B.block_of(t))) | {W.is_oven(B.block_of(t)) == False{} : Bool}, w: Yes(C.is_void(B.block_of(t))) | {C.is_void(B.block_of(t)) == False{} : Bool}, +dr: Dry(v)) -> TileOf(v, c, kj):
  match a o w:
    case Inr{+a} o w:
      Empty.absurd(TileOf(v, c, kj), out_dead_t(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), kj, l, tail_at(us(v), tl(v), k, t, TL.tail_bare(us(v), E.ins_of(v), E.outs_of(v), dr), e, a), h))
    case Inl{+a} Inl{+o} w:
      Empty.absurd(TileOf(v, c, kj), inert_no(E.kind(v, t, k), kj, l, h, kind_oven(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), o)))
    case Inl{+a} Inr{+o} Inl{+w}:
      Empty.absurd(TileOf(v, c, kj), inert_no(E.kind(v, t, k), kj, l, h, kind_void(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), w)))
    case Inl{+a} Inr{+o} Inr{+w}:
      tiled_on(v, ks, k, t, c, kj, e, a, cv, h, FT.on_cell(v, ks, n, k, t, e, a, o, w))

def seen_at(+v: E.Env, +c: G.Cell) -> Maybe<&2, B.Spot>:
  B.find(E.site(v), 0n, G.sx(E.left(v), c), G.sy(E.low(v), c))

def tile_find(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: Dry(v), +c: G.Cell, +kj: K.K, +l: Yes(live(kj)), m: Maybe<&2, B.Spot>, +em: {seen_at(v, c) == m : Maybe<&2, B.Spot>},
    +cv: FT.CoverAt(m, G.sx(E.left(v), c), G.sy(E.low(v), c)), +h: Yes(K.has([kj], W.kind_at(m, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v))))) -> TileOf(v, c, kj):
  match m:
    case None{}:
      Empty.absurd(TileOf(v, c, kj), live_inert(kj, l, h))
    case Some{B.Spot{+k, +t}}:
      tile_go(v, ks, n, k, t, c, kj, l, H.got_at(E.site(v), k, t, H.got(E.site(v), 0n, G.sx(E.left(v), c), G.sy(E.low(v), c), k, t, em)), cv, h,
        bit(Nat.is_lt(k, E.own(v))), bit(W.is_oven(B.block_of(t))), bit(C.is_void(B.block_of(t))), dr)

def some_kj(+a: K.K, +b: K.K, +ks: +List<K.K>, +j: Nat, +x: FT.KAt(ks, j, a), +y: FT.KAt(ks, j, b)) -> {a == b : K.K}:
  CA.some_k(a, b, Equal.trans(Maybe<&2, K.K>, Some{a}, List.get(&2, K.K, ks, j), Some{b}, Equal.sym(Maybe<&2, K.K>, List.get(&2, K.K, ks, j), Some{a}, x), y))

def has_kj(+ks: +List<K.K>, +j: Nat, +kj: K.K, +x: K.K, +e: FT.KAt(ks, j, kj), k: FT.KindOf(ks, j, x)) -> Yes(K.has([kj], x)):
  (+k0, h) = k
  (+a, b) = h
  %some_kj(k0, kj, ks, j, a, e) : Yes(K.has([_], x))
  b

# A cell whose kind isn't the plain one has a tile of the print.
def tile_of(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: Dry(v), +j: Nat, +c: G.Cell, +kj: K.K, +ec: H.CAt(FT.cells(v), j, c), +ek: FT.KAt(ks, j, kj), +l: Yes(live(kj))) -> TileOf(v, c, kj):
  +g = {E.frame(v) : G.Frame}
  +x = {W.kind_at(seen_at(v, c), g, E.left(v), E.low(v), E.site(v), E.own(v)) : K.K}
  tile_find(v, ks, n, dr, c, kj, l, seen_at(v, c), {==}, FT.find_cover(E.site(v), 0n, G.sx(E.left(v), c), G.sy(E.low(v), c)),
    has_kj(ks, j, kj, x, ek, FT.kind_of(E.view(v), ks, j, x, FT.n_kinds(v, ks, n), T.look_view(FT.cells(v), j, c, g, E.left(v), E.low(v), E.site(v), E.own(v), E.ins_of(v), E.outs_of(v), ec))))
