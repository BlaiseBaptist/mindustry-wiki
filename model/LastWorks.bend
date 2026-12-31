import Base
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Flow.bend as Fl
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastFire.bend as F
import ./LastPlace.bend as G
import ./LastShape.bend as N
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as Z
import ./LastStripTrail.bend as Q
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./ReachPrint.bend as RP
import ./Served.bend as Se
import ./SharedSize.bend as S
import ./Yield.bend as Y

# What the lists of a design with four needed smelters come to on the strip: every smelter gets coal and sand and gives
# silicon (LastCheck.Works).

def as_env(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> E.Env:
  N.env(t, tiles, ins, outs)

# ---- From a list to a walk ----

def raw_list(xs: +List<C.Stop>, +v: E.Env, +w: Nat, +h: Nat, +g: Q.Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +nv: {Q.void_at(List.get(&2, B.Tile, E.site(v), k)) == False{} : Bool}, +c: M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), k), E.site(v), k, W.item_of(i))),
    +f: M.Yes(C.is_first(C.first(xs), k)), +en: M.Yes(Q.enters_last(C.last(xs), v, W.item_of(i))), +ro: M.Yes(CL.route(xs, False{}, E.site(v), W.item_of(i))), +st: M.Yes(C.stays(xs, E.site(v), E.own(v)))) -> Q.Good(v, i, k, Game.East{}, 0n):
  match xs:
    case Nil{}:
      Empty.absurd(Q.Good(v, i, k, Game.East{}, 0n), M.clash(f))
    case Con{+a, +r}:
      +e = {C.stop_true(a, C.Stop{k, Game.East{}, 0n}, f) : {a == C.Stop{k, Game.East{}, 0n} : C.Stop}}
      Q.raw_walk(r, v, w, h, g, i, rw, k, Game.East{}, 0n, nv, c, (%e : M.Yes(CL.route(_ <> r, False{}, E.site(v), W.item_of(i)))
        ro), (%e : M.Yes(C.stays(_ <> r, E.site(v), E.own(v)))
        st), (%e : M.Yes(Q.enters_last(C.last(_ <> r), v, W.item_of(i)))
        en))

def sil_list(xs: +List<C.Stop>, +v: E.Env, +w: Nat, +h: Nat, +g: Q.Ground(v, w, h), +k: Nat, +po: M.Yes(Q.Poised(v, k, Game.East{}, 0n)), +c: M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), k), E.site(v), k, M.Silicon{})),
    +f: M.Yes(C.is_first(C.first(xs), k)), +en: M.Yes(Q.leaves_last(C.last(xs), v)), +ro: M.Yes(CL.route(xs, True{}, E.site(v), M.Silicon{})), +st: M.Yes(C.stays(xs, E.site(v), E.own(v)))) -> Q.Leaves(v, k, Game.East{}, 0n):
  match xs:
    case Nil{}:
      Empty.absurd(Q.Leaves(v, k, Game.East{}, 0n), M.clash(f))
    case Con{+a, +r}:
      +e = {C.stop_true(a, C.Stop{k, Game.East{}, 0n}, f) : {a == C.Stop{k, Game.East{}, 0n} : C.Stop}}
      Q.sil_walk(r, v, w, h, g, k, Game.East{}, 0n, po, c, (%e : M.Yes(CL.route(_ <> r, True{}, E.site(v), M.Silicon{}))
        ro), (%e : M.Yes(C.stays(_ <> r, E.site(v), E.own(v)))
        st), (%e : M.Yes(Q.leaves_last(C.last(_ <> r), v))
        en))

def len_shift(ts: +List<B.Tile>) -> {List.length(&2, B.Tile, ts) == B.tlen(B.shift(ts)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{b, x, y, r, i, to, ls}, +rest}:
      Equal.cong(Nat, Nat, z => 1n+z, List.length(&2, B.Tile, rest), B.tlen(B.shift(rest)), len_shift(rest))

def ends_at(m: Maybe<&2, C.Stop>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +t: N.Ten, +it: M.Item, +y: M.Yes(CL.enters_at(m, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, it))) -> M.Yes(Q.enters_last(m, as_env(t, tiles, ins, outs), it)):
  match m:
    case None{}:
      y
    case Some{a}:
      y

def goes_at(m: Maybe<&2, C.Stop>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +t: N.Ten, +y: M.Yes(C.leaves_at(m, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))) -> M.Yes(Q.leaves_last(m, as_env(t, tiles, ins, outs))):
  match m:
    case None{}:
      y
    case Some{a}:
      y

# ---- The smelter with number q ----

# Smelter q of the shape has its corner here.
def spot(t: N.Ten, q: Nat) -> S.Cell:
  match t q:
    case N.ASwap{} 0n:
      S.Cell{1n, 1n}
    case N.ASwap{} 1n:
      S.Cell{1n, 4n}
    case N.ASwap{} 2n:
      S.Cell{1n, 6n}
    case N.ASwap{} 3n:
      S.Cell{1n, 9n}
    case N.BSwap{} 0n:
      S.Cell{1n, 1n}
    case N.BSwap{} 1n:
      S.Cell{1n, 4n}
    case N.BSwap{} 2n:
      S.Cell{1n, 6n}
    case N.BSwap{} 3n:
      S.Cell{1n, 10n}
    case N.CSwap{} 0n:
      S.Cell{1n, 1n}
    case N.CSwap{} 1n:
      S.Cell{1n, 4n}
    case N.CSwap{} 2n:
      S.Cell{1n, 7n}
    case N.CSwap{} 3n:
      S.Cell{1n, 10n}
    case N.BSpin{} 0n:
      S.Cell{1n, 10n}
    case N.BSpin{} 1n:
      S.Cell{1n, 7n}
    case N.BSpin{} 2n:
      S.Cell{1n, 5n}
    case N.BSpin{} 3n:
      S.Cell{1n, 1n}
    case N.ASpin{} 0n:
      S.Cell{1n, 10n}
    case N.ASpin{} 1n:
      S.Cell{1n, 7n}
    case N.ASpin{} 2n:
      S.Cell{1n, 5n}
    case N.ASpin{} 3n:
      S.Cell{1n, 2n}
    case N.ASame{} 0n:
      S.Cell{1n, 1n}
    case N.ASame{} 1n:
      S.Cell{4n, 1n}
    case N.ASame{} 2n:
      S.Cell{6n, 1n}
    case N.ASame{} 3n:
      S.Cell{9n, 1n}
    case N.BSame{} 0n:
      S.Cell{1n, 1n}
    case N.BSame{} 1n:
      S.Cell{4n, 1n}
    case N.BSame{} 2n:
      S.Cell{6n, 1n}
    case N.BSame{} 3n:
      S.Cell{10n, 1n}
    case N.CSame{} 0n:
      S.Cell{1n, 1n}
    case N.CSame{} 1n:
      S.Cell{4n, 1n}
    case N.CSame{} 2n:
      S.Cell{7n, 1n}
    case N.CSame{} 3n:
      S.Cell{10n, 1n}
    case N.BFlip{} 0n:
      S.Cell{10n, 1n}
    case N.BFlip{} 1n:
      S.Cell{7n, 1n}
    case N.BFlip{} 2n:
      S.Cell{5n, 1n}
    case N.BFlip{} 3n:
      S.Cell{1n, 1n}
    case N.AFlip{} 0n:
      S.Cell{10n, 1n}
    case N.AFlip{} 1n:
      S.Cell{7n, 1n}
    case N.AFlip{} 2n:
      S.Cell{5n, 1n}
    case N.AFlip{} 3n:
      S.Cell{2n, 1n}
    case _ _:
      S.Cell{0n, 0n}

def as_cell(c: S.Cell) -> G.Cell:
  match c:
    case S.Cell{i, j}:
      G.Cell{i, j}

def spot_in(t: N.Ten, q: Nat, +h: M.Yes(Nat.is_lt(q, 4n))) -> M.Yes(S.has(N.corners(t), spot(t, q))):
  match t q:
    case N.ASwap{} 0n:
      {==}
    case N.ASwap{} 1n:
      {==}
    case N.ASwap{} 2n:
      {==}
    case N.ASwap{} 3n:
      {==}
    case N.ASwap{} 4n++m:
      Empty.absurd(M.Yes(S.has(N.corners(N.ASwap{}), spot(N.ASwap{}, 4n+m))), V.none_below(m, h))
    case N.BSwap{} 0n:
      {==}
    case N.BSwap{} 1n:
      {==}
    case N.BSwap{} 2n:
      {==}
    case N.BSwap{} 3n:
      {==}
    case N.BSwap{} 4n++m:
      Empty.absurd(M.Yes(S.has(N.corners(N.BSwap{}), spot(N.BSwap{}, 4n+m))), V.none_below(m, h))
    case N.CSwap{} 0n:
      {==}
    case N.CSwap{} 1n:
      {==}
    case N.CSwap{} 2n:
      {==}
    case N.CSwap{} 3n:
      {==}
    case N.CSwap{} 4n++m:
      Empty.absurd(M.Yes(S.has(N.corners(N.CSwap{}), spot(N.CSwap{}, 4n+m))), V.none_below(m, h))
    case N.BSpin{} 0n:
      {==}
    case N.BSpin{} 1n:
      {==}
    case N.BSpin{} 2n:
      {==}
    case N.BSpin{} 3n:
      {==}
    case N.BSpin{} 4n++m:
      Empty.absurd(M.Yes(S.has(N.corners(N.BSpin{}), spot(N.BSpin{}, 4n+m))), V.none_below(m, h))
    case N.ASpin{} 0n:
      {==}
    case N.ASpin{} 1n:
      {==}
    case N.ASpin{} 2n:
      {==}
    case N.ASpin{} 3n:
      {==}
    case N.ASpin{} 4n++m:
      Empty.absurd(M.Yes(S.has(N.corners(N.ASpin{}), spot(N.ASpin{}, 4n+m))), V.none_below(m, h))
    case N.ASame{} 0n:
      {==}
    case N.ASame{} 1n:
      {==}
    case N.ASame{} 2n:
      {==}
    case N.ASame{} 3n:
      {==}
    case N.ASame{} 4n++m:
      Empty.absurd(M.Yes(S.has(N.corners(N.ASame{}), spot(N.ASame{}, 4n+m))), V.none_below(m, h))
    case N.BSame{} 0n:
      {==}
    case N.BSame{} 1n:
      {==}
    case N.BSame{} 2n:
      {==}
    case N.BSame{} 3n:
      {==}
    case N.BSame{} 4n++m:
      Empty.absurd(M.Yes(S.has(N.corners(N.BSame{}), spot(N.BSame{}, 4n+m))), V.none_below(m, h))
    case N.CSame{} 0n:
      {==}
    case N.CSame{} 1n:
      {==}
    case N.CSame{} 2n:
      {==}
    case N.CSame{} 3n:
      {==}
    case N.CSame{} 4n++m:
      Empty.absurd(M.Yes(S.has(N.corners(N.CSame{}), spot(N.CSame{}, 4n+m))), V.none_below(m, h))
    case N.BFlip{} 0n:
      {==}
    case N.BFlip{} 1n:
      {==}
    case N.BFlip{} 2n:
      {==}
    case N.BFlip{} 3n:
      {==}
    case N.BFlip{} 4n++m:
      Empty.absurd(M.Yes(S.has(N.corners(N.BFlip{}), spot(N.BFlip{}, 4n+m))), V.none_below(m, h))
    case N.AFlip{} 0n:
      {==}
    case N.AFlip{} 1n:
      {==}
    case N.AFlip{} 2n:
      {==}
    case N.AFlip{} 3n:
      {==}
    case N.AFlip{} 4n++m:
      Empty.absurd(M.Yes(S.has(N.corners(N.AFlip{}), spot(N.AFlip{}, 4n+m))), V.none_below(m, h))

def spot_no(t: N.Ten, q: Nat, +h: M.Yes(Nat.is_lt(q, 4n))) -> F.OvenNo(G.ovens_of(N.frame(t)), q, as_cell(spot(t, q))):
  match t q:
    case N.ASwap{} 0n:
      {==}
    case N.ASwap{} 1n:
      {==}
    case N.ASwap{} 2n:
      {==}
    case N.ASwap{} 3n:
      {==}
    case N.ASwap{} 4n++m:
      Empty.absurd(F.OvenNo(G.ovens_of(N.frame(N.ASwap{})), 4n+m, as_cell(spot(N.ASwap{}, 4n+m))), V.none_below(m, h))
    case N.BSwap{} 0n:
      {==}
    case N.BSwap{} 1n:
      {==}
    case N.BSwap{} 2n:
      {==}
    case N.BSwap{} 3n:
      {==}
    case N.BSwap{} 4n++m:
      Empty.absurd(F.OvenNo(G.ovens_of(N.frame(N.BSwap{})), 4n+m, as_cell(spot(N.BSwap{}, 4n+m))), V.none_below(m, h))
    case N.CSwap{} 0n:
      {==}
    case N.CSwap{} 1n:
      {==}
    case N.CSwap{} 2n:
      {==}
    case N.CSwap{} 3n:
      {==}
    case N.CSwap{} 4n++m:
      Empty.absurd(F.OvenNo(G.ovens_of(N.frame(N.CSwap{})), 4n+m, as_cell(spot(N.CSwap{}, 4n+m))), V.none_below(m, h))
    case N.BSpin{} 0n:
      {==}
    case N.BSpin{} 1n:
      {==}
    case N.BSpin{} 2n:
      {==}
    case N.BSpin{} 3n:
      {==}
    case N.BSpin{} 4n++m:
      Empty.absurd(F.OvenNo(G.ovens_of(N.frame(N.BSpin{})), 4n+m, as_cell(spot(N.BSpin{}, 4n+m))), V.none_below(m, h))
    case N.ASpin{} 0n:
      {==}
    case N.ASpin{} 1n:
      {==}
    case N.ASpin{} 2n:
      {==}
    case N.ASpin{} 3n:
      {==}
    case N.ASpin{} 4n++m:
      Empty.absurd(F.OvenNo(G.ovens_of(N.frame(N.ASpin{})), 4n+m, as_cell(spot(N.ASpin{}, 4n+m))), V.none_below(m, h))
    case N.ASame{} 0n:
      {==}
    case N.ASame{} 1n:
      {==}
    case N.ASame{} 2n:
      {==}
    case N.ASame{} 3n:
      {==}
    case N.ASame{} 4n++m:
      Empty.absurd(F.OvenNo(G.ovens_of(N.frame(N.ASame{})), 4n+m, as_cell(spot(N.ASame{}, 4n+m))), V.none_below(m, h))
    case N.BSame{} 0n:
      {==}
    case N.BSame{} 1n:
      {==}
    case N.BSame{} 2n:
      {==}
    case N.BSame{} 3n:
      {==}
    case N.BSame{} 4n++m:
      Empty.absurd(F.OvenNo(G.ovens_of(N.frame(N.BSame{})), 4n+m, as_cell(spot(N.BSame{}, 4n+m))), V.none_below(m, h))
    case N.CSame{} 0n:
      {==}
    case N.CSame{} 1n:
      {==}
    case N.CSame{} 2n:
      {==}
    case N.CSame{} 3n:
      {==}
    case N.CSame{} 4n++m:
      Empty.absurd(F.OvenNo(G.ovens_of(N.frame(N.CSame{})), 4n+m, as_cell(spot(N.CSame{}, 4n+m))), V.none_below(m, h))
    case N.BFlip{} 0n:
      {==}
    case N.BFlip{} 1n:
      {==}
    case N.BFlip{} 2n:
      {==}
    case N.BFlip{} 3n:
      {==}
    case N.BFlip{} 4n++m:
      Empty.absurd(F.OvenNo(G.ovens_of(N.frame(N.BFlip{})), 4n+m, as_cell(spot(N.BFlip{}, 4n+m))), V.none_below(m, h))
    case N.AFlip{} 0n:
      {==}
    case N.AFlip{} 1n:
      {==}
    case N.AFlip{} 2n:
      {==}
    case N.AFlip{} 3n:
      {==}
    case N.AFlip{} 4n++m:
      Empty.absurd(F.OvenNo(G.ovens_of(N.frame(N.AFlip{})), 4n+m, as_cell(spot(N.AFlip{}, 4n+m))), V.none_below(m, h))

def every_has(cs: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +c: S.Cell, +m: M.Yes(S.has(cs, c)), +y: M.Yes(S.every(cs, us, p, q))) -> M.Yes(S.corner_at(us, p, q, c)):
  match cs:
    case Nil{}:
      Empty.absurd(M.Yes(S.corner_at(us, p, q, c)), M.clash(m))
    case Con{+b, +r}:
      C.or_do(S.same(b, c), S.has(r, c), M.Yes(S.corner_at(us, p, q, c)), m, +z => (%S.same_eq(b, c, z) : M.Yes(S.corner_at(us, p, q, _))
        M.left(S.corner_at(us, p, q, b), S.every(r, us, p, q), y)), +z => every_has(r, us, p, q, c, z, M.right(S.corner_at(us, p, q, b), S.every(r, us, p, q), y)))

# The block that has its corner there.
def Stands(+us: +List<B.Tile>, +p: Nat, +q: Nat, +c: S.Cell) -> Type:
  &k:Nat -> (&t:B.Tile -> (C.At(us, k, t) & M.Yes(S.corner(t, p, q, c))))

def stands_more(+u: B.Tile, +r: +List<B.Tile>, +p: Nat, +q: Nat, +c: S.Cell, h: Stands(r, p, q, c)) -> Stands(u <> r, p, q, c):
  (k, a) = h
  (1n+k, a)

def stands_go(b: Bool, +u: B.Tile, +r: +List<B.Tile>, +p: Nat, +q: Nat, +c: S.Cell, +e: {S.corner(u, p, q, c) == b : Bool}, y: M.Yes(b || S.corner_at(r, p, q, c)), f: M.Yes(S.corner_at(r, p, q, c)) -> Stands(r, p, q, c)) -> Stands(u <> r, p, q, c):
  match b:
    case True{}:
      (0n, (u, ({==}, e)))
    case False{}:
      stands_more(u, r, p, q, c, f(y))

def stands(us: +List<B.Tile>, +p: Nat, +q: Nat, +c: S.Cell, +y: M.Yes(S.corner_at(us, p, q, c))) -> Stands(us, p, q, c):
  match us:
    case Nil{}:
      Empty.absurd(Stands(Nil{}, p, q, c), M.clash(y))
    case Con{+u, +r}:
      stands_go(S.corner(u, p, q, c), u, r, p, q, c, {==}, y, z => stands(r, p, q, c, z))

# ---- One smelter ----

def oven_of(b: B.Block, +h: M.Yes(PF.smelts(b))) -> {b == B.Smelter{} : B.Block}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({B.Node{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({B.Conveyor{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({B.Titanium{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.Armored{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.Plastanium{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.Junction{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.Bridge{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.Phase{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.Sorter{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.Inverted{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.Router{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.Distributor{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.Overflow{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.Underflow{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.Unloader{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({B.Driver{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.Void{} == B.Smelter{} : B.Block}, M.clash(h))

def good_srv(+v: E.Env, +i: K.Item, +k: Nat, a: Q.Good(v, i, k, Game.East{}, 0n)) -> R.Srv(i, E.foot(v), E.view(v), E.stop(v, C.Stop{k, Game.East{}, 0n})):
  (t, b) = a
  (e, c) = b
  (p, s) = c
  s

def leaves_srv(+v: E.Env, +k: Nat, a: Q.Leaves(v, k, Game.East{}, 0n)) -> R.Srv(K.Sil{}, E.foot(v), E.view(v), E.stop(v, C.Stop{k, Game.East{}, 0n})):
  (e, s) = a
  s

def raw_given(+i: K.Item, +t: N.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +g: Q.Ground(as_env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +rw: M.Yes(K.raw(i)), +k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
    +e: C.At(C.ground(tiles, ins, outs), k, B.Tile{B.Smelter{}, x, y, r, it, to, ls}), +xs: +List<C.Stop>, +b: M.Yes(CL.brought(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, W.item_of(i), k, xs))) -> R.Srv(i, N.foot(t), E.view(as_env(t, tiles, ins, outs)), E.stop(as_env(t, tiles, ins, outs), C.Stop{k, Game.East{}, 0n})):
  +v = {as_env(t, tiles, ins, outs) : E.Env}
  +us = {C.ground(tiles, ins, outs) : +List<B.Tile>}
  +m = {W.item_of(i) : M.Item}
  +a1 = {C.is_first(C.first(xs), k) : Bool}
  +a2 = {CL.enters_at(C.last(xs), B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, m) : Bool}
  +b1 = {CL.route(xs, False{}, us, m) : Bool}
  +b2 = {C.stays(xs, us, List.length(&2, B.Tile, tiles)) : Bool}
  good_srv(v, i, k, raw_list(xs, v, 1n+N.wide(t), 1n+N.high(t), g, i, rw, k, (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, us, k), Some{B.Tile{B.Smelter{}, x, y, r, it, to, ls}}, e) : {Q.void_at(_) == False{} : Bool}
      {==}), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, us, k), Some{B.Tile{B.Smelter{}, x, y, r, it, to, ls}}, e) : M.Yes(C.can_at(_, us, k, m))
      {==}), M.left(a1, a2, M.left(a1 && a2, b1 && b2, b)), ends_at(C.last(xs), w, h, tiles, ins, outs, grid, t, m, M.right(a1, a2, M.left(a1 && a2, b1 && b2, b))),
    M.left(b1, b2, M.right(a1 && a2, b1 && b2, b)), (%len_shift(tiles) : M.Yes(C.stays(xs, us, _))
      M.right(b1, b2, M.right(a1 && a2, b1 && b2, b)))))

def sil_given(+t: N.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +g: Q.Ground(as_env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
    +e: C.At(C.ground(tiles, ins, outs), k, B.Tile{B.Smelter{}, x, y, r, it, to, ls}), +xs: +List<C.Stop>, +b: M.Yes(CL.carried(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k, xs))) -> R.Srv(K.Sil{}, N.foot(t), E.view(as_env(t, tiles, ins, outs)), E.stop(as_env(t, tiles, ins, outs), C.Stop{k, Game.East{}, 0n})):
  +v = {as_env(t, tiles, ins, outs) : E.Env}
  +us = {C.ground(tiles, ins, outs) : +List<B.Tile>}
  +a1 = {C.is_first(C.first(xs), k) : Bool}
  +a2 = {C.leaves_at(C.last(xs), B.Design{B.Layout{w, h, tiles}, ins, outs, grid}) : Bool}
  +b1 = {CL.route(xs, True{}, us, M.Silicon{}) : Bool}
  +b2 = {C.stays(xs, us, List.length(&2, B.Tile, tiles)) : Bool}
  leaves_srv(v, k, sil_list(xs, v, 1n+N.wide(t), 1n+N.high(t), g, k, (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, us, k), Some{B.Tile{B.Smelter{}, x, y, r, it, to, ls}}, e) : M.Yes(Q.poised_at(_, Game.East{}, 0n))
      {==}), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, us, k), Some{B.Tile{B.Smelter{}, x, y, r, it, to, ls}}, e) : M.Yes(C.can_at(_, us, k, M.Silicon{}))
      {==}), M.left(a1, a2, M.left(a1 && a2, b1 && b2, b)), goes_at(C.last(xs), w, h, tiles, ins, outs, grid, t, M.right(a1, a2, M.left(a1 && a2, b1 && b2, b))),
    M.left(b1, b2, M.right(a1 && a2, b1 && b2, b)), (%len_shift(tiles) : M.Yes(C.stays(xs, us, _))
      M.right(b1, b2, M.right(a1 && a2, b1 && b2, b)))))

# Block k of the print, the smelter at x, y: what its lists give.
def item_walk(i: K.Item, +t: N.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +g: Q.Ground(as_env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
    +e: C.At(C.ground(tiles, ins, outs), k, B.Tile{B.Smelter{}, x, y, r, it, to, ls}), c: CL.Chained(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k)) -> R.Srv(i, N.foot(t), E.view(as_env(t, tiles, ins, outs)), E.stop(as_env(t, tiles, ins, outs), C.Stop{k, Game.East{}, 0n})):
  match i:
    case K.Coal{}:
      (co, c1) = c
      (+xs, b) = co
      raw_given(K.Coal{}, t, w, h, tiles, ins, outs, grid, g, {==}, k, x, y, r, it, to, ls, e, xs, b)
    case K.Sand{}:
      (co, c1) = c
      (sa, si) = c1
      (+xs, b) = sa
      raw_given(K.Sand{}, t, w, h, tiles, ins, outs, grid, g, {==}, k, x, y, r, it, to, ls, e, xs, b)
    case K.Sil{}:
      (co, c1) = c
      (sa, si) = c1
      (+xs, b) = si
      sil_given(t, w, h, tiles, ins, outs, grid, g, k, x, y, r, it, to, ls, e, xs, b)

# ---- All of them ----

# What makes the four smelters needed (as Served.served_open).
def Asked(+q: Rate.Request, +d: B.Design, +n: Nat) -> Data:
  M.Both(Y.Wants(q), M.Both(M.Yes(Nat.is_lt(0n, n)), M.Both(Fl.All_needed(q, d, n), M.Both(M.Yes(Bool.not(C.crossed(d))), CL.Worked(q, d, n)))))

def first_of(+d: B.Design, +i: Nat, +ti: B.Tile, s: Se.Served(d, i, ti)) -> CL.Chained(d, i):
  (a, b) = s
  a

def lists_go(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +nc: M.Yes(Bool.not(C.crossed(d))), +wd: CL.Worked(q, d, n), +i: Nat, +ti: B.Tile, +ei: Fl.TileAt(RP.tiles_in(d), i, ti), +si: M.Yes(PF.sm(ti))) -> CL.Chained(d, i):
  first_of(d, i, ti, Se.served_open(q, d, n, want, pn, al, nc, wd, i, ti, ei, si))

def lists_of(+q: Rate.Request, +d: B.Design, +n: Nat, a: Asked(q, d, n), +i: Nat, +ti: B.Tile, +ei: Fl.TileAt(RP.tiles_in(d), i, ti), +si: M.Yes(PF.sm(ti))) -> CL.Chained(d, i):
  (+want, a1) = a
  (+pn, a2) = a1
  (+al, a3) = a2
  (+nc, wd) = a3
  lists_go(q, d, n, want, pn, al, nc, wd, i, ti, ei, si)

def smelter_walk(+q: Rate.Request, +n: Nat, +t: N.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +g: Q.Ground(as_env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +a: Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +i: K.Item, +no: Nat, +c: G.Cell,
    +on: F.OvenNo(G.ovens_of(N.frame(t)), no, c), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(B.shift(tiles), k, B.Tile{b, x, y, r, it, to, ls}), +sm: M.Yes(PF.smelts(b)), +si: T.Sits(B.Tile{b, x, y, r, it, to, ls}, N.left_of(tiles), N.low_of(tiles), c)) ->
    V.Served(N.foot(t), E.view(as_env(t, tiles, ins, outs)), i, no):
  +v = {as_env(t, tiles, ins, outs) : E.Env}
  +d = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
  +eb = {oven_of(b, sm) : {b == B.Smelter{} : B.Block}}
  +e1 = {(%eb : C.At(B.shift(tiles), k, B.Tile{_, x, y, r, it, to, ls})
    e) : C.At(B.shift(tiles), k, B.Tile{B.Smelter{}, x, y, r, it, to, ls})}
  +u = {B.Tile{B.Smelter{}, x, y, r, it, to, ls} : B.Tile}
  +e2 = {C.at_left(B.shift(tiles), k, Z.rest_of(v), u, e1) : C.At(C.ground(tiles, ins, outs), k, u)}
  +fi = {(e2, (C.at_short(B.shift(tiles), k, u, e1), ({==}, (si, on)))) : F.Fired(v, k, u, no, c)}
  %X.stop_oven(v, Q.g_ovens(v, 1n+N.wide(t), 1n+N.high(t), g), k, u, no, c, fi, Game.East{}, 0n) : R.Srv(i, N.foot(t), E.view(v), _)
  item_walk(i, t, w, h, tiles, ins, outs, grid, g, k, x, y, r, it, to, ls, e2, lists_of(q, d, n, a, k, u, e1, {==}))

def sits_of(+c: S.Cell, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +l: Nat, +o: Nat, +h: M.Yes(S.corner(B.Tile{b, x, y, r, it, to, ls}, 3n+l, 3n+o, c))) -> M.Both(M.Yes(PF.smelts(b)), T.Sits(B.Tile{b, x, y, r, it, to, ls}, l, o, as_cell(c))):
  match c:
    case S.Cell{+i, +j}:
      +e = {Nat.is_eq(x, Nat.add(3n+l, i)) && Nat.is_eq(y, Nat.add(3n+o, j)) : Bool}
      +p = {M.right(PF.smelts(b), e, h) : M.Yes(e)}
      (M.left(PF.smelts(b), e, h), (C.nat_true(x, Nat.add(3n+l, i), M.left(Nat.is_eq(x, Nat.add(3n+l, i)), Nat.is_eq(y, Nat.add(3n+o, j)), p)), C.nat_true(y, Nat.add(3n+o, j), M.right(Nat.is_eq(x, Nat.add(3n+l, i)), Nat.is_eq(y, Nat.add(3n+o, j)), p))))

def walk_two(+q: Rate.Request, +n: Nat, +t: N.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +g: Q.Ground(as_env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +a: Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +i: K.Item, +no: Nat, +c: G.Cell,
    +on: F.OvenNo(G.ovens_of(N.frame(t)), no, c), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(B.shift(tiles), k, B.Tile{b, x, y, r, it, to, ls}), s: M.Both(M.Yes(PF.smelts(b)), T.Sits(B.Tile{b, x, y, r, it, to, ls}, N.left_of(tiles), N.low_of(tiles), c))) ->
    V.Served(N.foot(t), E.view(as_env(t, tiles, ins, outs)), i, no):
  (+sm, si) = s
  smelter_walk(q, n, t, w, h, tiles, ins, outs, grid, g, a, i, no, c, on, k, b, x, y, r, it, to, ls, e, sm, si)

def walk_at(u: B.Tile, +q: Rate.Request, +n: Nat, +t: N.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +g: Q.Ground(as_env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +a: Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +i: K.Item, +no: Nat, +c: S.Cell,
    +on: F.OvenNo(G.ovens_of(N.frame(t)), no, as_cell(c)), +k: Nat, +e: C.At(B.shift(tiles), k, u), +co: M.Yes(S.corner(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), c))) -> V.Served(N.foot(t), E.view(as_env(t, tiles, ins, outs)), i, no):
  match u:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      walk_two(q, n, t, w, h, tiles, ins, outs, grid, g, a, i, no, as_cell(c), on, k, b, x, y, r, it, to, ls, e, sits_of(c, b, x, y, r, it, to, ls, N.left_of(tiles), N.low_of(tiles), co))

def walk_st(+q: Rate.Request, +n: Nat, +t: N.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +g: Q.Ground(as_env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +a: Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +i: K.Item, +no: Nat, +c: S.Cell,
    +on: F.OvenNo(G.ovens_of(N.frame(t)), no, as_cell(c)), s: Stands(B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), c)) -> V.Served(N.foot(t), E.view(as_env(t, tiles, ins, outs)), i, no):
  (+k, s1) = s
  (+u, s2) = s1
  (+e, co) = s2
  walk_at(u, q, n, t, w, h, tiles, ins, outs, grid, g, a, i, no, c, on, k, e, co)

def shaped_every(+t: N.Ten, +tiles: +List<B.Tile>, s: N.Shaped(t, tiles)) -> M.Yes(S.every(N.corners(t), B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles))):
  (bx, dr) = s
  %dr : M.Yes(S.every(_, B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles)))
  S.every_gather(S.cells(N.wide(t), N.high(t)), B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), Nil{}, {==})

# The print serves every smelter of the strip.
def works(+q: Rate.Request, +n: Nat, +t: N.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +s: N.Shaped(t, tiles), +al: C.All(tiles, ins, outs), +a: Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n)) -> V.Works(N.foot(t), E.view(as_env(t, tiles, ins, outs))):
  +i => +no => +lt =>
    +c = {spot(t, no) : S.Cell}
    walk_st(q, n, t, w, h, tiles, ins, outs, grid, N.ground(t, tiles, ins, outs, al, s), a, i, no, c, spot_no(t, no, lt), stands(B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), c, every_has(N.corners(t), B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), c, spot_in(t, no, lt), shaped_every(t, tiles, s))))
