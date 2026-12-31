import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Flow.bend as Fl
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastGive.bend as I
import ./LastHeld.bend as HE
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastSeat.bend as S
import ./LastShape.bend as N
import ./LastStep.bend as E
import ./LastTake.bend as LT
import ./LastView.bend as W
import ./LeakPlace.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Slope.bend as Sl
import ./TrayFree.bend as TF
import ./TrayTake.bend as TT

# In the view of a print no plastanium conveyor that loads faces nothing: it faces another, which does not load back.

def docks(+ts: +List<B.Tile>) -> +List<B.Dock>:
  B.docks_of(B.docks(ts, Nil{}))

def not_yes(b: Bool, h: M.Yes(b), n: M.Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      M.clash(n)
    case False{}:
      M.clash(h)

def tx(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      x

def ty(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      y

def xy_self(t: B.Tile) -> M.Yes(CL.is_xy(t, tx(t), ty(t))):
  match t:
    case B.Tile{b, +x, +y, r, i, to, ls}:
      M.joined(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y))

def link_no(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +h: M.Yes(K.ask(K.Loads{}, W.link_kind(w, g, lx, ly, ts, n)))) -> Empty:
  match w:
    case None{}:
      M.clash(h)
    case Some{B.Way{k, d}}:
      M.clash(h)

def load_go(b: B.Block, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +h: M.Yes(K.ask(K.Loads{}, W.kind(B.Tile{b, x, y, r, it, to, ls}, k, g, lx, ly, ts, n)))) -> M.Yes(B.stack_block(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(M.Yes(False{}), link_no(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, it, to, ls}), g, lx, ly, ts, n, h))
    case B.Phase{}:
      Empty.absurd(M.Yes(False{}), link_no(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, it, to, ls}), g, lx, ly, ts, n, h))
    case B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

def load_stack(t: B.Tile, +v: E.Env, +k: Nat, +h: M.Yes(K.ask(K.Loads{}, E.kind(v, t, k)))) -> M.Yes(B.stack_block(B.block_of(t))):
  match t:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      load_go(b, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), x, y, r, it, to, ls, h)

def lo(+v: E.Env, +t: B.Tile) -> Bool:
  CL.loads_xy(docks(E.site(v)), E.site(v), tx(t), ty(t))

def faced_to(+v: E.Env, +t: B.Tile) -> Game.Rot:
  G.tn(G.turn_of(E.frame(v)), B.rot_of(t))

def stack_go(b: B.Block, +v: E.Env, +k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +h: M.Yes(B.stack_block(b))) -> {E.kind(v, B.Tile{b, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}:
  match b:
    case B.Smelter{}:
      Empty.absurd({E.kind(v, B.Tile{B.Smelter{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Node{}:
      Empty.absurd({E.kind(v, B.Tile{B.Node{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({E.kind(v, B.Tile{B.Conveyor{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({E.kind(v, B.Tile{B.Titanium{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({E.kind(v, B.Tile{B.Armored{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      Empty.absurd({E.kind(v, B.Tile{B.Junction{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({E.kind(v, B.Tile{B.Bridge{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({E.kind(v, B.Tile{B.Phase{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({E.kind(v, B.Tile{B.Sorter{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({E.kind(v, B.Tile{B.Inverted{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Router{}:
      Empty.absurd({E.kind(v, B.Tile{B.Router{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({E.kind(v, B.Tile{B.Distributor{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({E.kind(v, B.Tile{B.Overflow{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({E.kind(v, B.Tile{B.Underflow{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({E.kind(v, B.Tile{B.Unloader{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({E.kind(v, B.Tile{B.Driver{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))
    case B.Void{}:
      Empty.absurd({E.kind(v, B.Tile{B.Void{}, x, y, r, it, to, ls}, k) == W.tray_if(CL.loads_xy(docks(E.site(v)), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)) : K.K}, M.clash(h))

def stack_kind(t: B.Tile, +v: E.Env, +k: Nat, +h: M.Yes(B.stack_block(B.block_of(t)))) -> {E.kind(v, t, k) == W.tray_if(lo(v, t), faced_to(v, t)) : K.K}:
  match t:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      stack_go(b, v, k, x, y, r, it, to, ls, h)

def stack_dev(b: B.Block, +h: M.Yes(B.stack_block(b))) -> M.Yes(HE.dev(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Yes(HE.dev(B.Smelter{})), M.clash(h))
    case B.Node{}:
      Empty.absurd(M.Yes(HE.dev(B.Node{})), M.clash(h))
    case B.Conveyor{}:
      Empty.absurd(M.Yes(HE.dev(B.Conveyor{})), M.clash(h))
    case B.Titanium{}:
      Empty.absurd(M.Yes(HE.dev(B.Titanium{})), M.clash(h))
    case B.Armored{}:
      Empty.absurd(M.Yes(HE.dev(B.Armored{})), M.clash(h))
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      Empty.absurd(M.Yes(HE.dev(B.Junction{})), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(M.Yes(HE.dev(B.Bridge{})), M.clash(h))
    case B.Phase{}:
      Empty.absurd(M.Yes(HE.dev(B.Phase{})), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(M.Yes(HE.dev(B.Sorter{})), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(M.Yes(HE.dev(B.Inverted{})), M.clash(h))
    case B.Router{}:
      Empty.absurd(M.Yes(HE.dev(B.Router{})), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(M.Yes(HE.dev(B.Distributor{})), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(M.Yes(HE.dev(B.Overflow{})), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(M.Yes(HE.dev(B.Underflow{})), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(M.Yes(HE.dev(B.Unloader{})), M.clash(h))
    case B.Driver{}:
      Empty.absurd(M.Yes(HE.dev(B.Driver{})), M.clash(h))
    case B.Void{}:
      Empty.absurd(M.Yes(HE.dev(B.Void{})), M.clash(h))

def tray_dev(b: Bool, +r: Game.Rot, +h: M.Yes(K.ask(K.Loads{}, W.tray_if(b, r)))) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      h

def tray_faces(b: Bool, +r: Game.Rot, +y: M.Yes(b)) -> M.Yes(K.ask(K.Faces{r}, W.tray_if(b, r))):
  match b:
    case True{}:
      V.rot_same(r)
    case False{}:
      Empty.absurd(M.Yes(False{}), M.clash(y))

def tray_meets(b: Bool, +q: Game.Rot, +r: Game.Rot, n: M.Yes(b) -> M.Yes(Bool.not(K.rot(q, r)))) -> M.Yes(K.ask(K.Meets{r}, W.tray_if(b, q))):
  match b:
    case True{}:
      n({==})
    case False{}:
      {==}

# ---- Two that load do not face each other ----

def loads_at(+ts: +List<B.Tile>, +ap: M.Yes(B.apart(ts)), +k: Nat, +t: B.Tile, +e: C.At(ts, k, t), +h: M.Yes(CL.loads_xy(docks(ts), ts, tx(t), ty(t)))) -> M.Yes(B.loads(B.dock_at(docks(ts), Some{k}))):
  TT.same_place(ts, ap, k, t, e, tx(t), ty(t), xy_self(t), TT.loader(docks(ts), ts, tx(t), ty(t), h))

# What makes a way to block j count in B.faced.
def aims(+ts: +List<B.Tile>, +j: Nat, +d: Game.Rot, +n: Nat) -> Bool:
  Nat.is_lt(j, n) && (B.is_tray(ts, Some{j}) && B.turned(B.rot_at(ts, Some{j}), B.back(d)))

def way_faced(m: Maybe<&2, Game.Rot>, +k: Nat, +r: +List<B.Way>, +ts: +List<B.Tile>, +n: Nat, h: M.Yes(B.faced(r, ts, n))) -> M.Yes(B.faced(B.way_if(m, k, r), ts, n)):
  match m:
    case None{}:
      h
    case Some{+d}:
      C.or_r(aims(ts, k, d, n), B.faced(r, ts, n), h)

def near_faced(qs: +List<B.Tile>, i: Nat, +m: Nat, +u: B.Tile, +ts: +List<B.Tile>, +t: B.Tile, +d: Game.Rot, +n: Nat, +e: C.At(qs, i, t), +o: {B.touching(u, t) == Some{d} : Maybe<&2, Game.Rot>}, +h: M.Yes(aims(ts, Nat.add(i, m), d, n))) -> M.Yes(B.faced(B.near(qs, m, u), ts, n)):
  match qs i:
    case Nil{} +i:
      Fl.get_nil(i, t, M.Yes(False{}), e)
    case Con{+q, +r} 0n:
      %Equal.sym(B.Tile, q, t, Fl.tile_same(q, t, e)) : M.Yes(B.faced(B.way_if(B.touching(u, _), m, B.near(r, 1n+m, u)), ts, n))
      %Equal.sym(Maybe<&2, Game.Rot>, B.touching(u, t), Some{d}, o) : M.Yes(B.faced(B.way_if(_, m, B.near(r, 1n+m, u)), ts, n))
      C.or_l(aims(ts, m, d, n), B.faced(B.near(r, 1n+m, u), ts, n), h)
    case Con{+q, +r} 1n++j:
      way_faced(B.touching(u, q), m, B.near(r, 1n+m, u), ts, n,
        near_faced(r, j, 1n+m, u, ts, t, d, n, e, o, (%Equal.sym(Nat, Nat.add(j, 1n+m), 1n+Nat.add(j, m), A.add_succ(j, m)) : M.Yes(aims(ts, _, d, n))
          h)))

def tray_true(t: B.Tile, +h: M.Yes(B.stack_block(B.block_of(t)))) -> M.Yes(B.tray_tile(Some{t})):
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      h

def rot_got(t: B.Tile) -> {B.rot_get(Some{t}) == B.rot_of(t) : Game.Rot}:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      {==}

# Block k faces block l, a loading conveyor placed after it: that cannot be.
def no_late(+ts: +List<B.Tile>, +k: Nat, +t: B.Tile, +ek: C.At(ts, k, t), +l: Nat, +u: B.Tile, +el: C.At(ts, l, u), +sk: M.Yes(B.stack_block(B.block_of(t))), +lu: M.Yes(B.loads(B.dock_at(docks(ts), Some{l}))), +d: Game.Rot, +o: {B.touching(u, t) == Some{d} : Maybe<&2, Game.Rot>}, +r: M.Yes(P.same_rot(B.rot_of(t), B.back(d))), +lt: M.Yes(Nat.is_lt(k, l))) -> Empty:
  +y = {(%Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : M.Yes(aims(ts, _, d, l))
    M.joined(Nat.is_lt(k, l), B.is_tray(ts, Some{k}) && B.turned(B.rot_at(ts, Some{k}), B.back(d)), lt, M.joined(B.is_tray(ts, Some{k}), B.turned(B.rot_at(ts, Some{k}), B.back(d)),
      (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), Some{t}, ek) : M.Yes(B.tray_tile(_))
        tray_true(t, sk)),
      (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), Some{t}, ek) : M.Yes(P.same_rot(B.rot_get(_), B.back(d)))
        (%Equal.sym(Game.Rot, B.rot_get(Some{t}), B.rot_of(t), rot_got(t)) : M.Yes(P.same_rot(_, B.back(d)))
          r))))) : M.Yes(aims(ts, Nat.add(k, 0n), d, l))}
  not_yes(B.faced(B.near(ts, 0n, u), ts, l), near_faced(ts, k, 0n, u, ts, t, d, l, ek, o, y), TF.loads_free(ts, l, u, el, lu))

def rot_back(a: Game.Rot) -> M.Yes(P.same_rot(a, B.back(B.back(a)))):
  match a:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def rot_not(a: Game.Rot, +h: M.Yes(P.same_rot(B.back(a), a))) -> Empty:
  match a:
    case Game.East{}:
      M.clash(h)
    case Game.North{}:
      M.clash(h)
    case Game.West{}:
      M.clash(h)
    case Game.South{}:
      M.clash(h)

def not_facing(+ts: +List<B.Tile>, +k: Nat, +t: B.Tile, +ek: C.At(ts, k, t), +l: Nat, +u: B.Tile, +el: C.At(ts, l, u), +sk: M.Yes(B.stack_block(B.block_of(t))), +sl: M.Yes(B.stack_block(B.block_of(u))), +lt: M.Yes(B.loads(B.dock_at(docks(ts), Some{k}))), +lu: M.Yes(B.loads(B.dock_at(docks(ts), Some{l}))),
    +o: {B.touching(t, u) == Some{B.rot_of(t)} : Maybe<&2, Game.Rot>}, +r: M.Yes(P.same_rot(B.back(B.rot_of(t)), B.rot_of(u))), c: M.Yes(Nat.is_lt(k, l)) | ({k == l : Nat} | M.Yes(Nat.is_lt(l, k)))) -> Empty:
  match c:
    case Inl{y}:
      no_late(ts, k, t, ek, l, u, el, sk, lu, B.back(B.rot_of(t)), (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(u, t), Sl.mback(B.touching(t, u)), Sl.back_touch(t, u)) : {_ == Some{B.back(B.rot_of(t))} : Maybe<&2, Game.Rot>}
        Equal.cong(Maybe<&2, Game.Rot>, Maybe<&2, Game.Rot>, m => Sl.mback(m), B.touching(t, u), Some{B.rot_of(t)}, o)), rot_back(B.rot_of(t)), y)
    case Inr{Inl{y}}:
      rot_not(B.rot_of(t), (%Equal.sym(B.Tile, t, u, L.same_at(ts, k, l, t, u, y, ek, el)) : M.Yes(P.same_rot(B.back(B.rot_of(t)), B.rot_of(_)))
        r))
    case Inr{Inr{y}}:
      no_late(ts, l, u, el, k, t, ek, sl, lt, B.rot_of(t), o, (%Sl.same_rot_e(B.back(B.rot_of(t)), B.rot_of(u), r) : M.Yes(P.same_rot(_, B.back(B.rot_of(t))))
        Sl.same_rot_refl(B.back(B.rot_of(t)))), y)

# ---- The strip ----

def yes_no(b: Bool, f: M.Yes(b) -> Empty) -> M.Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(False{}), f({==}))
    case False{}:
      {==}

def not_back(+v: E.Env, +ap: M.Yes(B.apart(E.site(v))), +k: Nat, +t: B.Tile, +ek: C.At(E.site(v), k, t), +l: Nat, +u: B.Tile, +el: C.At(E.site(v), l, u), +sk: M.Yes(B.stack_block(B.block_of(t))), +sl: M.Yes(B.stack_block(B.block_of(u))), +lt: M.Yes(lo(v, t)), +o: {B.touching(t, u) == Some{B.rot_of(t)} : Maybe<&2, Game.Rot>}, +lu: M.Yes(lo(v, u))) -> M.Yes(Bool.not(K.rot(faced_to(v, u), K.back(faced_to(v, t))))):
  +ts = {E.site(v) : +List<B.Tile>}
  yes_no(K.rot(faced_to(v, u), K.back(faced_to(v, t))), +y => not_facing(ts, k, t, ek, l, u, el, sk, sl, loads_at(ts, ap, k, t, ek, lt), loads_at(ts, ap, l, u, el, lu), o, (%LT.back_tn(G.turn_of(E.frame(v)), B.rot_of(u), B.rot_of(t)) : M.Yes(_)
    y), A.trichotomy(k, l)))

def led(+v: E.Env, +fa: E.Facts(v), +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q), +sk: M.Yes(B.stack_block(B.block_of(t))), +sl: M.Yes(B.stack_block(B.block_of(u))), +lt: M.Yes(lo(v, t)),
    +o: {B.touching(t, u) == Some{B.rot_of(t)} : Maybe<&2, Game.Rot>}, x: S.Met(G.js_of(p), G.js_of(q), E.foot(v), faced_to(v, t))) -> M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, faced_to(v, t))):
  (+i, (+c, (+mi, (+mc, (+a, b))))) = x
  +ts = {E.site(v) : +List<B.Tile>}
  +ap = {E.apart_of(v, fa) : M.Yes(B.apart(ts))}
  +h = {HE.h_seat(v, j, k, t, s, p, ho) : E.Seated(v, k, t, s, p)}
  +ij = {HE.is_j(G.js_of(p), j, i, HE.h_all(v, j, k, t, s, p, ho), mi) : {j == i : Nat}}
  +kt = {E.kind(v, t, k) : K.K}
  +ku = {E.kind(v, u, l) : K.K}
  +it = {R.are_at(G.js_of(p), E.view(v), kt, j, E.are_of(v, fa, k, t, s, p, h), HE.h_has(v, j, k, t, s, p, ho)) : R.Is(E.view(v), j, kt)}
  +iu = {R.are_at(G.js_of(q), E.view(v), ku, c, E.are_of(v, fa, l, u, z, q, hq), mc) : R.Is(E.view(v), c, ku)}
  +fx = {faced_to(v, t) : Game.Rot}
  M.joined(K.any(K.Faces{fx}, K.kinds(V.single(E.view(v)), j)), K.met(K.side(E.foot(v), j, fx), V.single(E.view(v)), fx),
    HE.any_one(K.Faces{fx}, E.view(v), j, kt, it, (%Equal.sym(K.K, kt, W.tray_if(lo(v, t), fx), stack_kind(t, v, k, sk)) : M.Yes(K.ask(K.Faces{fx}, _))
      tray_faces(lo(v, t), fx, lt))),
    (%Equal.sym(K.Side, K.side(E.foot(v), j, fx), K.By{c}, (%Equal.sym(Nat, j, i, ij) : {K.side(E.foot(v), _, fx) == K.By{c} : K.Side}
      a)) : M.Yes(K.met(_, V.single(E.view(v)), fx))
      HE.any_one(K.Meets{K.back(fx)}, E.view(v), c, ku, iu, (%Equal.sym(K.K, ku, W.tray_if(lo(v, u), faced_to(v, u)), stack_kind(u, v, l, sl)) : M.Yes(K.ask(K.Meets{K.back(fx)}, _))
        tray_meets(lo(v, u), faced_to(v, u), K.back(fx), y => not_back(v, ap, k, t, E.s_at(v, k, t, s, p, h), l, u, E.s_at(v, l, u, z, q, hq), sk, sl, lt, o, y))))))

def by_dir(x: Game.Rot, -z: Bool, -f: +List<K.Sides>, -ms: +List<K.Mask>, -j: Nat, h: M.Yes(K.led_by(f, ms, j, x)), a: M.Yes(K.led_by(f, ms, j, Game.East{})) -> M.Yes(z), b: M.Yes(K.led_by(f, ms, j, Game.North{})) -> M.Yes(z), c: M.Yes(K.led_by(f, ms, j, Game.West{})) -> M.Yes(z), d: M.Yes(K.led_by(f, ms, j, Game.South{})) -> M.Yes(z)) -> M.Yes(z):
  match x:
    case Game.East{}:
      a(h)
    case Game.North{}:
      b(h)
    case Game.West{}:
      c(h)
    case Game.South{}:
      d(h)

def by_dirs(x: Game.Rot, +f: +List<K.Sides>, +ms: +List<K.Mask>, +j: Nat, h: M.Yes(K.led_by(f, ms, j, x))) -> M.Yes(K.led_by(f, ms, j, Game.East{}) || (K.led_by(f, ms, j, Game.North{}) || (K.led_by(f, ms, j, Game.West{}) || K.led_by(f, ms, j, Game.South{})))):
  +e = {K.led_by(f, ms, j, Game.East{}) : Bool}
  +n = {K.led_by(f, ms, j, Game.North{}) : Bool}
  +w = {K.led_by(f, ms, j, Game.West{}) : Bool}
  +s = {K.led_by(f, ms, j, Game.South{}) : Bool}
  by_dir(x, e || (n || (w || s)), f, ms, j, h, y => C.or_l(e, n || (w || s), y), y => C.or_r(e, n || (w || s), C.or_l(n, w || s, y)), y => C.or_r(e, n || (w || s), C.or_r(n, w || s, C.or_l(w, s, y))), y => C.or_r(e, n || (w || s), C.or_r(n, w || s, C.or_r(w, s, y))))

def led_seat(+v: E.Env, +fa: E.Facts(v), +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, t, s, p), +sk: M.Yes(B.stack_block(B.block_of(t))), +lt: M.Yes(lo(v, t)), +l: Nat, +u: B.Tile, +sl: M.Yes(B.stack_block(B.block_of(u))), +o: {B.touching(t, u) == Some{B.rot_of(t)} : Maybe<&2, Game.Rot>}, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q)) -> M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, faced_to(v, t))):
  led(v, fa, j, k, t, s, p, ho, l, u, z, q, hq, sk, sl, lt, o, E.meet_of(v, fa, k, t, s, p, HE.h_seat(v, j, k, t, s, p, ho), l, u, z, q, hq, B.rot_of(t), o))

def lone_seat(+v: E.Env, +fa: E.Facts(v), +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, t, s, p), +sk: M.Yes(B.stack_block(B.block_of(t))), +lt: M.Yes(lo(v, t)), +l: Nat, +u: B.Tile, +sl: M.Yes(B.stack_block(B.block_of(u))), +o: {B.touching(t, u) == Some{B.rot_of(t)} : Maybe<&2, Game.Rot>}, x: HE.Seat(v, l, u)) -> M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, faced_to(v, t))):
  (+z, y) = x
  (+q, hq0) = y
  led_seat(v, fa, j, k, t, s, p, ho, sk, lt, l, u, sl, o, z, q, hq0)

def side_eq(m: Maybe<&2, Game.Rot>, +d: Game.Rot, +h: M.Yes(H.on_side(m, d))) -> {m == Some{d} : Maybe<&2, Game.Rot>}:
  match m:
    case None{}:
      Empty.absurd({None{} == Some{d} : Maybe<&2, Game.Rot>}, M.clash(h))
    case Some{+e}:
      %Sl.same_rot_e(e, d, h) : {Some{e} == Some{_} : Maybe<&2, Game.Rot>}
      {==}

def tray_stack(t: B.Tile, +h: M.Yes(B.tray_tile(Some{t}))) -> M.Yes(B.stack_block(B.block_of(t))):
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      h

def lone_got(+v: E.Env, +fa: E.Facts(v), +la: Z.Laid(v), +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, t, s, p), +sk: M.Yes(B.stack_block(B.block_of(t))), +lt: M.Yes(lo(v, t)), +l: Nat, m: Maybe<&2, B.Tile>, +e: {List.get(&2, B.Tile, E.site(v), l) == m : Maybe<&2, B.Tile>}, +tr: M.Yes(B.tray_tile(m)), +si: M.Yes(H.touches(m, t, B.rot_of(t)))) -> M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, faced_to(v, t))):
  match m:
    case None{}:
      Empty.absurd(M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, faced_to(v, t))), M.clash(tr))
    case Some{+u}:
      +sl = {tray_stack(u, tr) : M.Yes(B.stack_block(B.block_of(u)))}
      lone_seat(v, fa, j, k, t, s, p, ho, sk, lt, l, u, sl, side_eq(B.touching(t, u), B.rot_of(t), si), HE.dev_seat(v, la, l, u, e, stack_dev(B.block_of(u), sl)))

def lone_led(+v: E.Env, +fa: E.Facts(v), +la: Z.Laid(v), +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, t, s, p), +sk: M.Yes(B.stack_block(B.block_of(t))), +lt: M.Yes(lo(v, t)), a: Maybe<&2, Nat>, +tr: M.Yes(B.is_tray(E.site(v), a)), +si: M.Yes(H.side_ok(a, B.rot_of(t), E.site(v), t))) -> M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, faced_to(v, t))):
  match a:
    case None{}:
      Empty.absurd(M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, faced_to(v, t))), M.clash(tr))
    case Some{+l}:
      lone_got(v, fa, la, j, k, t, s, p, ho, sk, lt, l, List.get(&2, B.Tile, E.site(v), l), {==}, tr, si)

def lone_fin(+v: E.Env, +fa: E.Facts(v), +la: Z.Laid(v), +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, t, s, p), +a: M.Yes(K.ask(K.Loads{}, E.kind(v, t, k)))) -> &x:Game.Rot -> M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, x)):
  +ts = {E.site(v) : +List<B.Tile>}
  +sk = {load_stack(t, v, k, a) : M.Yes(B.stack_block(B.block_of(t)))}
  +ek = {E.s_at(v, k, t, s, p, HE.h_seat(v, j, k, t, s, p, ho)) : C.At(ts, k, t)}
  +lt = {tray_dev(lo(v, t), faced_to(v, t), (%stack_kind(t, v, k, sk) : M.Yes(K.ask(K.Loads{}, _))
    a)) : M.Yes(lo(v, t))}
  (faced_to(v, t), lone_led(v, fa, la, j, k, t, s, p, ho, sk, lt, C.ahead_of(ts, t), C.loads_face(ts, k, t, ek, loads_at(ts, E.apart_of(v, fa), k, t, ek, lt)), C.near_side(ts, t, B.rot_of(t))))

def lone_end(+f: +List<K.Sides>, +ms: +List<K.Mask>, +j: Nat, +n: M.Yes(Bool.not(K.led_by(f, ms, j, Game.East{}) || (K.led_by(f, ms, j, Game.North{}) || (K.led_by(f, ms, j, Game.West{}) || K.led_by(f, ms, j, Game.South{}))))), x: &x:Game.Rot -> M.Yes(K.led_by(f, ms, j, x))) -> Empty:
  (+d, y) = x
  not_yes(K.led_by(f, ms, j, Game.East{}) || (K.led_by(f, ms, j, Game.North{}) || (K.led_by(f, ms, j, Game.West{}) || K.led_by(f, ms, j, Game.South{}))), by_dirs(d, f, ms, j, y), n)

def lone_held(+v: E.Env, +fa: E.Facts(v), +la: Z.Laid(v), +j: Nat, h: HE.Held(v, j, K.Loads{})) -> &x:Game.Rot -> M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, x)):
  (+k, h1) = h
  (+t, h2) = h1
  (+s, h3) = h2
  (+p, h4) = h3
  (+ho, a0) = h4
  lone_fin(v, fa, la, j, k, t, s, p, ho, a0)

def lone_go(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: Z.Laid(v), +j: Nat, +y: M.Yes(K.lone(E.foot(v), V.single(E.view(v)), j))) -> Empty:
  +f = {E.foot(v) : +List<K.Sides>}
  +ms = {V.single(E.view(v)) : +List<K.Mask>}
  +l1 = {Nat.is_lt(j, 6n) : Bool}
  +l2 = {K.all(K.Loads{}, K.kinds(ms, j)) : Bool}
  +l3 = {K.led_by(f, ms, j, Game.East{}) || (K.led_by(f, ms, j, Game.North{}) || (K.led_by(f, ms, j, Game.West{}) || K.led_by(f, ms, j, Game.South{}))) : Bool}
  +r = {M.right(l1, l2 && Bool.not(l3), y) : M.Yes(l2 && Bool.not(l3))}
  lone_end(f, ms, j, M.right(l2, Bool.not(l3), r), lone_held(v, fa, la, j, HE.held(t0, v, fr, fa, la, j, M.left(l1, l2 && Bool.not(l3), y), K.Loads{}, {==}, M.left(l2, Bool.not(l3), r))))

def lone_no(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: Z.Laid(v), +j: Nat) -> M.Yes(Bool.not(K.lone(E.foot(v), V.single(E.view(v)), j))):
  yes_no(K.lone(E.foot(v), V.single(E.view(v)), j), +y => lone_go(t0, v, fr, fa, la, j, y))
