import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastEnds.bend as N
import ./LastFire.bend as F
import ./LastGive.bend as I
import ./LastHop.bend as J
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastRim.bend as D
import ./LastSeat.bend as S
import ./LastShape.bend as SH
import ./LastSort.bend as L
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStrip.bend as Q
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./Machine.bend as M
import ./Ports.bend as P

# A bridge end of the print hands nothing to the side its link comes from, so on the strip no item leaves a tile where
# LastSort.bar shuts it (opened).

# ---- A link to the bridge outside an inlet ----

# The places of a frame lie in its box.
def inside_one(c: G.Cell, +w: Nat, +h: Nat) -> Bool:
  match c:
    case G.Cell{+i, +j}:
      (Nat.is_le(1n, i) && Nat.is_le(i, w)) && (Nat.is_le(1n, j) && Nat.is_le(j, h))

def inside(cs: +List<G.Cell>, +w: Nat, +h: Nat) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, r}:
      inside_one(c, w, h) && inside(r, w, h)

def up(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +h: M.Yes(Nat.is_le(Nat.add(a, b), c)), +i: Nat, +y: M.Yes(Nat.is_le(i, b))) -> M.Yes(Nat.is_le(Nat.add(a, i), c)):
  A.le_trans(Nat.add(a, i), Nat.add(a, b), c, A.add_le_add_l(a, i, b, y), h)

def no_lt(+a: Nat, +b: Nat, +h: M.Yes(Nat.is_le(b, a))) -> {Nat.is_lt(a, b) == False{} : Bool}:
  N.not_if(Nat.is_lt(a, b), +e => A.lt_not_le(a, b, e, h))

def eq_no_lt(+a: Nat, +b: Nat, +h: {a == b : Nat}) -> {Nat.is_lt(a, b) == False{} : Bool}:
  %h : {Nat.is_lt(a, _) == False{} : Bool}
  A.lt_irrefl(a)

def eq_no(+a: Nat, +b: Nat, +h: M.Yes(Nat.is_lt(a, b))) -> {Nat.is_eq(a, b) == False{} : Bool}:
  N.not_if(Nat.is_eq(a, b), +e => A.lt_not_le(a, b, h, A.le_of_eq(b, a, Equal.sym(Nat, a, b, S.num_true(a, b, e)))))

def eq_no_back(+a: Nat, +b: Nat, +h: M.Yes(Nat.is_lt(a, b))) -> {Nat.is_eq(b, a) == False{} : Bool}:
  N.not_if(Nat.is_eq(b, a), +e => A.lt_not_le(a, b, h, A.le_of_eq(b, a, S.num_true(b, a, e))))

def other(a: Bool, -b: Bool, h: M.Yes(a || b), n: {a == False{} : Bool}) -> M.Yes(b):
  match a:
    case True{}:
      Empty.absurd(M.Yes(b), M.clash(Equal.sym(Bool, True{}, False{}, n)))
    case False{}:
      h

def one_of(a: Bool, h: M.Yes(a || False{})) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def one(+a: Bool, -b: Bool, h: M.Yes(a || b), n: {b == False{} : Bool}) -> M.Yes(a):
  one_of(a, (%n : M.Yes(a || _)
    h))

def dir_to(+x: Nat, +y: Nat, l: Game.Link) -> Game.Rot:
  match l:
    case Game.Link{+tx, +ty}:
      B.link_dir(x, y, tx, ty)

def lined(+x: Nat, +y: Nat, l: Game.Link) -> Bool:
  match l:
    case Game.Link{+tx, +ty}:
      Nat.is_eq(x, tx) || Nat.is_eq(y, ty)

def turned(-e: Bool, -n: Bool, -w: Bool, -r: Game.Rot, +a: Bool, +b: Bool, +c: Bool, ea: {e == a : Bool}, eb: {n == b : Bool}, ec: {w == c : Bool}, h: {B.rot_or(M.toward(a, b, c, True{})) == r : Game.Rot}) -> {B.rot_or(M.toward(e, n, w, True{})) == r : Game.Rot}:
  %Equal.sym(Bool, e, a, ea) : {B.rot_or(M.toward(_, n, w, True{})) == r : Game.Rot}
  %Equal.sym(Bool, n, b, eb) : {B.rot_or(M.toward(a, _, w, True{})) == r : Game.Rot}
  %Equal.sym(Bool, w, c, ec) : {B.rot_or(M.toward(a, b, _, True{})) == r : Game.Rot}
  h

def go_east(n: Bool, w: Bool) -> {B.rot_or(M.toward(True{}, n, w, True{})) == Game.East{} : Game.Rot}:
  match n w:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def go_north(w: Bool) -> {B.rot_or(M.toward(False{}, True{}, w, True{})) == Game.North{} : Game.Rot}:
  match w:
    case True{}:
      {==}
    case False{}:
      {==}

# A place in the box and the one two steps out from the edge: if they are in line, the way from the first goes out there.
def way_out(s: Game.Rot, +lx: Nat, +ly: Nat, +w: Nat, +h: Nat, +x: Nat, +y: Nat, +i: Nat, +j: Nat, +i1: M.Yes(Nat.is_le(1n, i)), +iw: M.Yes(Nat.is_le(i, w)), +j1: M.Yes(Nat.is_le(1n, j)), +jh: M.Yes(Nat.is_le(j, h)), +lo: M.Yes(B.looks_out(D.box(lx, ly, w, h), x, y, s)),
    +al: M.Yes(lined(Nat.add(3n+lx, i), Nat.add(3n+ly, j), B.ahead(4n+x, 4n+y, s, 2n)))) -> {dir_to(Nat.add(3n+lx, i), Nat.add(3n+ly, j), B.ahead(4n+x, 4n+y, s, 2n)) == s : Game.Rot}:
  match s:
    case Game.East{}:
      +a = {A.lt_of_succ_le(Nat.add(3n+lx, i), 6n+x, A.le_trans(Nat.add(lx, i), 1n+x, 2n+x, up(lx, w, 1n+x, x, lo, i, iw), A.le_succ(1n+x))) : M.Yes(Nat.is_lt(Nat.add(3n+lx, i), 6n+x))}
      %Equal.sym(Bool, Nat.is_lt(Nat.add(3n+lx, i), 6n+x), True{}, a) : {B.rot_or(M.toward(_, Nat.is_lt(Nat.add(3n+ly, j), 4n+y), Nat.is_lt(6n+x, Nat.add(3n+lx, i)), True{})) == Game.East{} : Game.Rot}
      go_east(Nat.is_lt(Nat.add(3n+ly, j), 4n+y), Nat.is_lt(6n+x, Nat.add(3n+lx, i)))
    case Game.North{}:
      +a = {A.lt_of_succ_le(Nat.add(3n+ly, j), 6n+y, A.le_trans(Nat.add(ly, j), 1n+y, 2n+y, up(ly, h, 1n+y, y, lo, j, jh), A.le_succ(1n+y))) : M.Yes(Nat.is_lt(Nat.add(3n+ly, j), 6n+y))}
      +b = {C.nat_true(Nat.add(3n+lx, i), 4n+x, one(Nat.is_eq(Nat.add(3n+lx, i), 4n+x), Nat.is_eq(Nat.add(3n+ly, j), 6n+y), al, eq_no(Nat.add(3n+ly, j), 6n+y, a))) : {Nat.add(3n+lx, i) == 4n+x : Nat}}
      %Equal.sym(Bool, Nat.is_lt(Nat.add(3n+lx, i), 4n+x), False{}, eq_no_lt(Nat.add(3n+lx, i), 4n+x, b)) : {B.rot_or(M.toward(_, Nat.is_lt(Nat.add(3n+ly, j), 6n+y), Nat.is_lt(4n+x, Nat.add(3n+lx, i)), True{})) == Game.North{} : Game.Rot}
      %Equal.sym(Bool, Nat.is_lt(Nat.add(3n+ly, j), 6n+y), True{}, a) : {B.rot_or(M.toward(False{}, _, Nat.is_lt(4n+x, Nat.add(3n+lx, i)), True{})) == Game.North{} : Game.Rot}
      go_north(Nat.is_lt(4n+x, Nat.add(3n+lx, i)))
    case Game.West{}:
      +a = {A.lt_of_succ_le(2n+x, Nat.add(3n+lx, i), A.le_trans(x, lx, Nat.add(lx, i), lo, A.le_add_r(lx, i))) : M.Yes(Nat.is_lt(2n+x, Nat.add(3n+lx, i)))}
      +n = {eq_no_back(2n+x, Nat.add(3n+lx, i), a) : {Nat.is_eq(Nat.add(3n+lx, i), 2n+x) == False{} : Bool}}
      +b = {C.nat_true(Nat.add(3n+ly, j), 4n+y, other(Nat.is_eq(Nat.add(3n+lx, i), 2n+x), Nat.is_eq(Nat.add(3n+ly, j), 4n+y), al, n)) : {Nat.add(3n+ly, j) == 4n+y : Nat}}
      turned(Nat.is_lt(Nat.add(3n+lx, i), 2n+x), Nat.is_lt(Nat.add(3n+ly, j), 4n+y), Nat.is_lt(2n+x, Nat.add(3n+lx, i)), Game.West{}, False{}, False{}, True{}, no_lt(Nat.add(3n+lx, i), 2n+x, A.lt_le(2n+x, Nat.add(3n+lx, i), a)), eq_no_lt(Nat.add(3n+ly, j), 4n+y, b), a, {==})
    case Game.South{}:
      +a = {A.lt_of_succ_le(2n+y, Nat.add(3n+ly, j), A.le_trans(y, ly, Nat.add(ly, j), lo, A.le_add_r(ly, j))) : M.Yes(Nat.is_lt(2n+y, Nat.add(3n+ly, j)))}
      +n = {eq_no_back(2n+y, Nat.add(3n+ly, j), a) : {Nat.is_eq(Nat.add(3n+ly, j), 2n+y) == False{} : Bool}}
      +b = {C.nat_true(Nat.add(3n+lx, i), 4n+x, one(Nat.is_eq(Nat.add(3n+lx, i), 4n+x), Nat.is_eq(Nat.add(3n+ly, j), 2n+y), al, n)) : {Nat.add(3n+lx, i) == 4n+x : Nat}}
      turned(Nat.is_lt(Nat.add(3n+lx, i), 4n+x), Nat.is_lt(Nat.add(3n+ly, j), 2n+y), Nat.is_lt(4n+x, Nat.add(3n+lx, i)), Game.South{}, False{}, False{}, False{}, eq_no_lt(Nat.add(3n+lx, i), 4n+x, b), no_lt(Nat.add(3n+ly, j), 2n+y, A.lt_le(2n+y, Nat.add(3n+ly, j), a)), eq_no_lt(4n+x, Nat.add(3n+lx, i), Equal.sym(Nat, Nat.add(3n+lx, i), 4n+x, b)), {==})

# ---- A bridge end, and a bridge that is linked ----

def tray_none(b: Bool, +r: Game.Rot, +q: K.Q, +h: M.Yes(K.ask(q, W.tray_if(b, r))), +y: {K.ask(q, K.Load{r}) == False{} : Bool}, +z: {K.ask(q, K.Tray{}) == False{} : Bool}) -> Empty:
  match b:
    case True{}:
      M.clash((%y : M.Yes(_)
        h))
    case False{}:
      M.clash((%z : M.Yes(_)
        h))

# An end hands an item only to a side from which no link comes.
def end_opens(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +d: Game.Rot, +o: Game.Rot, +it: M.Item, +he: M.Yes(K.ask(K.Ends{}, W.kind(t, k, g, lx, ly, ts, n))), +cl: M.Yes(C.gives(t, ts, k, d, o, it) || B.stack_block(B.block_of(t)))) -> M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.block_of(t))):
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Smelter{})), M.clash(he))
        case B.Node{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Node{})), M.clash(he))
        case B.Conveyor{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Conveyor{})), M.clash(he))
        case B.Titanium{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Titanium{})), M.clash(he))
        case B.Armored{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Armored{})), M.clash(he))
        case B.Plastanium{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Plastanium{})), tray_none(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), K.Ends{}, he, {==}, {==}))
        case B.Junction{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Junction{})), M.clash(he))
        case B.Bridge{}:
          (M.right(C.no_way(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, i, to, ls})), B.bit(B.open_sides(ts, k), o), one(C.no_way(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, i, to, ls})) && B.bit(B.open_sides(ts, k), o), False{}, cl, {==})), {==})
        case B.Phase{}:
          (M.right(C.no_way(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, i, to, ls})), B.bit(B.open_sides(ts, k), o), one(C.no_way(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, i, to, ls})) && B.bit(B.open_sides(ts, k), o), False{}, cl, {==})), {==})
        case B.Sorter{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Sorter{})), M.clash(he))
        case B.Inverted{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Inverted{})), M.clash(he))
        case B.Router{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Router{})), M.clash(he))
        case B.Distributor{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Distributor{})), M.clash(he))
        case B.Overflow{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Overflow{})), M.clash(he))
        case B.Underflow{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Underflow{})), M.clash(he))
        case B.Unloader{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Unloader{})), M.clash(he))
        case B.Driver{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Driver{})), M.clash(he))
        case B.Void{}:
          Empty.absurd(M.Yes(B.bit(B.open_sides(ts, k), o)) & M.Yes(C.is_span(B.Void{})), M.clash(he))

# The bridge t2 is linked to block k, in direction e, and on the strip that is place j and direction a.
def Aimed(+ts: +List<B.Tile>, +n: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +t2: B.Tile, +j: Nat, +a: Game.Rot) -> Type:
  &k:Nat -> (&e:Game.Rot -> ({B.link_way(ts, t2) == Some{B.Way{k, e}} : Maybe<&2, B.Way>} & ({W.no_of(G.cells_of(g), lx, ly, W.spot_of(List.get(&2, B.Tile, ts, k), Nat.is_lt(k, n))) == j : Nat} & {G.tn(G.turn_of(g), e) == a : Game.Rot})))

def aim_of(m: Maybe<&2, B.Way>, +ts: +List<B.Tile>, +n: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +t2: B.Tile, +j: Nat, +a: Game.Rot, +e: {B.link_way(ts, t2) == m : Maybe<&2, B.Way>}, +h: M.Yes(K.ask(K.From{j, a}, W.link_kind(m, g, lx, ly, ts, n)))) -> Aimed(ts, n, g, lx, ly, t2, j, a):
  match m:
    case None{}:
      Empty.absurd(Aimed(ts, n, g, lx, ly, t2, j, a), M.clash(h))
    case Some{B.Way{+k, +d}}:
      +u = {W.no_of(G.cells_of(g), lx, ly, W.spot_of(List.get(&2, B.Tile, ts, k), Nat.is_lt(k, n))) : Nat}
      +y = {G.tn(G.turn_of(g), d) : Game.Rot}
      (k, (d, (e, (S.num_true(u, j, M.left(Nat.is_eq(u, j), K.rot(y, a), h)), V.rot_true(y, a, M.right(Nat.is_eq(u, j), K.rot(y, a), h))))))

def from_way(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +j: Nat, +a: Game.Rot, +h: M.Yes(K.ask(K.From{j, a}, W.kind(t, k, g, lx, ly, ts, n)))) -> Aimed(ts, n, g, lx, ly, t, j, a):
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Smelter{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Node{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Node{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Conveyor{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Conveyor{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Titanium{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Titanium{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Armored{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Armored{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Plastanium{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Plastanium{}, x, y, r, i, to, ls}, j, a), tray_none(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), K.From{j, a}, h, {==}, {==}))
        case B.Junction{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Junction{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Bridge{}:
          aim_of(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, i, to, ls}), ts, n, g, lx, ly, B.Tile{B.Bridge{}, x, y, r, i, to, ls}, j, a, {==}, h)
        case B.Phase{}:
          aim_of(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, i, to, ls}), ts, n, g, lx, ly, B.Tile{B.Phase{}, x, y, r, i, to, ls}, j, a, {==}, h)
        case B.Sorter{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Sorter{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Inverted{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Inverted{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Router{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Router{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Distributor{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Distributor{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Overflow{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Overflow{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Underflow{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Underflow{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Unloader{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Unloader{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Driver{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Driver{}, x, y, r, i, to, ls}, j, a), M.clash(h))
        case B.Void{}:
          Empty.absurd(Aimed(ts, n, g, lx, ly, B.Tile{B.Void{}, x, y, r, i, to, ls}, j, a), M.clash(h))

# ---- The strip's tiles ----

# Some place of the frame has a bridge on it that is linked to place j in direction a.
def Linker(+cs: +List<G.Cell>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +w: Nat, +h: Nat, +j: Nat, +a: Game.Rot) -> Type:
  &c:G.Cell -> (M.Yes(inside_one(c, w, h)) & M.Yes(K.ask(K.From{j, a}, W.kind_at(B.find(ts, 0n, G.sx(lx, c), G.sy(ly, c)), g, lx, ly, ts, n))))

def linker_more(-c: G.Cell, +r: +List<G.Cell>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +w: Nat, +h: Nat, +j: Nat, +a: Game.Rot, l: Linker(r, g, lx, ly, ts, n, w, h, j, a)) -> Linker(c <> r, g, lx, ly, ts, n, w, h, j, a):
  l

def linker(cs: +List<G.Cell>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +w: Nat, +h: Nat, +j: Nat, +a: Game.Rot, +ci: M.Yes(inside(cs, w, h)), +e: M.Yes(L.one_from(V.single(W.view(cs, g, lx, ly, ts, n, ins, os)), j, a))) -> Linker(cs, g, lx, ly, ts, n, w, h, j, a):
  match cs:
    case Nil{}:
      Empty.absurd(Linker(Nil{}, g, lx, ly, ts, n, w, h, j, a), M.clash(e))
    case Con{+c, +r}:
      +q = {K.ask(K.From{j, a}, W.kind_at(B.find(ts, 0n, G.sx(lx, c), G.sy(ly, c)), g, lx, ly, ts, n)) : Bool}
      C.or_do(q && True{}, L.one_from(V.single(W.view(r, g, lx, ly, ts, n, ins, os)), j, a), Linker(c <> r, g, lx, ly, ts, n, w, h, j, a), e,
        +y => (c, (M.left(inside_one(c, w, h), inside(r, w, h), ci), M.left(q, True{}, y))),
        +y => linker_more(c, r, g, lx, ly, ts, n, w, h, j, a, linker(r, g, lx, ly, ts, n, ins, os, w, h, j, a, M.right(inside_one(c, w, h), inside(r, w, h), ci), y)))

def corner(t: B.Tile) -> Game.Link:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      Game.Link{x, y}

def x_of(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      x

def y_of(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      y

def OverSpot(m: Maybe<&2, B.Spot>, +x: Nat, +y: Nat) -> Data:
  match m:
    case None{}:
      Unit
    case Some{B.Spot{k, t}}:
      M.Yes(B.covers(t, x, y))

def over_hit(b: Bool, +k: Nat, +t: B.Tile, +x: Nat, +y: Nat, -rest: Unit -> Maybe<&2, B.Spot>, +e: {B.covers(t, x, y) == b : Bool}, +r: OverSpot(rest(Unit{}), x, y)) -> OverSpot(B.hit(b, k, t, rest), x, y):
  match b:
    case True{}:
      e
    case False{}:
      r

def over_find(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) -> OverSpot(B.find(ts, k, x, y), x, y):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+t, +r}:
      over_hit(B.covers(t, x, y), k, t, x, y, u => B.find(r, 1n+k, x, y), {==}, over_find(r, 1n+k, x, y))

# What link_way says: the block at the far end stands with its corner on the place of the link, in line with the bridge.
def Reached(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +k: Nat, +e: Game.Rot) -> Type:
  &q:B.Tile -> (C.At(ts, k, q) & (M.Yes(lined(x, y, corner(q))) & {dir_to(x, y, corner(q)) == e : Game.Rot}))

def way_k(m: Maybe<&2, B.Way>) -> Nat:
  match m:
    case None{}:
      0n
    case Some{B.Way{k, d}}:
      k

def way_d(m: Maybe<&2, B.Way>) -> Game.Rot:
  match m:
    case None{}:
      Game.East{}
    case Some{B.Way{k, d}}:
      d

def way_eq(+k: Nat, +d: Game.Rot, +j: Nat, +e: Game.Rot, +h: {Some{B.Way{k, d}} == Some{B.Way{j, e}} : Maybe<&2, B.Way>}) -> M.Both({k == j : Nat}, {d == e : Game.Rot}):
  (Equal.cong(Maybe<&2, B.Way>, Nat, way_k, Some{B.Way{k, d}}, Some{B.Way{j, e}}, h), Equal.cong(Maybe<&2, B.Way>, Game.Rot, way_d, Some{B.Way{k, d}}, Some{B.Way{j, e}}, h))

def hit_parts(yes: Bool, -a: Bool, +w: B.Way, +j: Nat, +e: Game.Rot, +ea: M.Yes(Bool.not(yes) || a), +h: {B.way_or(yes, w) == Some{B.Way{j, e}} : Maybe<&2, B.Way>}) -> M.Both(M.Yes(a), {Some{w} == Some{B.Way{j, e}} : Maybe<&2, B.Way>}):
  match yes:
    case True{}:
      (ea, h)
    case False{}:
      Empty.absurd(M.Both(M.Yes(a), {Some{w} == Some{B.Way{j, e}} : Maybe<&2, B.Way>}), C.no_way_some(B.Way{j, e}, h))

def picks(a: Bool, b: Bool, c: Bool, d: Bool, e: Bool) -> M.Yes(Bool.not(a && (b && (c && (d && e)))) || (b && (c && d))):
  match a b c d e:
    case True{} True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} True{} False{}:
      {==}
    case True{} True{} True{} False{} True{}:
      {==}
    case True{} True{} True{} False{} False{}:
      {==}
    case True{} True{} False{} True{} True{}:
      {==}
    case True{} True{} False{} True{} False{}:
      {==}
    case True{} True{} False{} False{} True{}:
      {==}
    case True{} True{} False{} False{} False{}:
      {==}
    case True{} False{} True{} True{} True{}:
      {==}
    case True{} False{} True{} True{} False{}:
      {==}
    case True{} False{} True{} False{} True{}:
      {==}
    case True{} False{} True{} False{} False{}:
      {==}
    case True{} False{} False{} True{} True{}:
      {==}
    case True{} False{} False{} True{} False{}:
      {==}
    case True{} False{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{} True{}:
      {==}
    case False{} True{} True{} True{} False{}:
      {==}
    case False{} True{} True{} False{} True{}:
      {==}
    case False{} True{} True{} False{} False{}:
      {==}
    case False{} True{} False{} True{} True{}:
      {==}
    case False{} True{} False{} True{} False{}:
      {==}
    case False{} True{} False{} False{} True{}:
      {==}
    case False{} True{} False{} False{} False{}:
      {==}
    case False{} False{} True{} True{} True{}:
      {==}
    case False{} False{} True{} True{} False{}:
      {==}
    case False{} False{} True{} False{} True{}:
      {==}
    case False{} False{} True{} False{} False{}:
      {==}
    case False{} False{} False{} True{} True{}:
      {==}
    case False{} False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{} False{}:
      {==}

def reach_done(q: B.Tile, +ts: +List<B.Tile>, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +j: Nat, +k: Nat, +e: Game.Rot, +at: C.At(ts, j, q), +h: M.Both(M.Yes(Nat.is_eq(x_of(q), tx) && (Nat.is_eq(y_of(q), ty) && (Nat.is_eq(x, tx) || Nat.is_eq(y, ty)))), {Some{B.Way{j, B.link_dir(x, y, tx, ty)}} == Some{B.Way{k, e}} : Maybe<&2, B.Way>})) -> Reached(ts, x, y, k, e):
  match q:
    case B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}:
      (+p, +w) = h
      +c1 = {Nat.is_eq(qx, tx) : Bool}
      +c2 = {Nat.is_eq(qy, ty) : Bool}
      +c3 = {Nat.is_eq(x, tx) || Nat.is_eq(y, ty) : Bool}
      +ex = {Equal.sym(Nat, qx, tx, C.nat_true(qx, tx, M.left(c1, c2 && c3, p))) : {tx == qx : Nat}}
      +ey = {Equal.sym(Nat, qy, ty, C.nat_true(qy, ty, M.left(c2, c3, M.right(c1, c2 && c3, p)))) : {ty == qy : Nat}}
      +z = {way_eq(j, B.link_dir(x, y, tx, ty), k, e, w) : M.Both({j == k : Nat}, {B.link_dir(x, y, tx, ty) == e : Game.Rot})}
      (B.Tile{qb, qx, qy, qr, qi, qt, ql}, ((%S.fst({j == k : Nat}, {B.link_dir(x, y, tx, ty) == e : Game.Rot}, z) : C.At(ts, _, B.Tile{qb, qx, qy, qr, qi, qt, ql})
        at), ((%ex : M.Yes(Nat.is_eq(x, _) || Nat.is_eq(y, qy))
          (%ey : M.Yes(Nat.is_eq(x, tx) || Nat.is_eq(y, _))
            M.right(c2, c3, M.right(c1, c2 && c3, p)))), (%ex : {B.link_dir(x, y, _, qy) == e : Game.Rot}
          (%ey : {B.link_dir(x, y, tx, _) == e : Game.Rot}
            S.snd({j == k : Nat}, {B.link_dir(x, y, tx, ty) == e : Game.Rot}, z))))))

def reach_hit(m: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +k: Nat, +e: Game.Rot, +sp: C.Spotted(ts, m), +h: {B.link_hit(m, b, x, y, tx, ty) == Some{B.Way{k, e}} : Maybe<&2, B.Way>}) -> Reached(ts, x, y, k, e):
  match m:
    case None{}:
      Empty.absurd(Reached(ts, x, y, k, e), C.no_way_some(B.Way{k, e}, h))
    case Some{B.Spot{+j, B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}}}:
      +a = {B.same_span(b, qb) : Bool}
      +c1 = {Nat.is_eq(qx, tx) : Bool}
      +c2 = {Nat.is_eq(qy, ty) : Bool}
      +c3 = {Nat.is_eq(x, tx) || Nat.is_eq(y, ty) : Bool}
      +c4 = {Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qt, x, y))) : Bool}
      reach_done(B.Tile{qb, qx, qy, qr, qi, qt, ql}, ts, x, y, tx, ty, j, k, e, sp, hit_parts(a && (c1 && (c2 && (c3 && c4))), c1 && (c2 && c3), B.Way{j, B.link_dir(x, y, tx, ty)}, k, e, picks(a, c1, c2, c3, c4), h))

def ReachedBy(t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +e: Game.Rot) -> Type:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      Reached(ts, x, y, k, e)

def reach_way(+ts: +List<B.Tile>, t: B.Tile, +k: Nat, +e: Game.Rot, +h: {B.link_way(ts, t) == Some{B.Way{k, e}} : Maybe<&2, B.Way>}) -> ReachedBy(t, ts, k, e):
  match t:
    case B.Tile{b, x, y, r, i, None{}, ls}:
      Empty.absurd(Reached(ts, x, y, k, e), C.no_way_some(B.Way{k, e}, h))
    case B.Tile{+b, +x, +y, r, i, Some{Game.Link{+tx, +ty}}, ls}:
      reach_hit(B.find(ts, 0n, tx, ty), ts, b, x, y, tx, ty, k, e, C.spotted(ts, 0n, ts, tx, ty, {==}), h)

# ---- The link goes to the end itself ----

def reached_out(l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>) -> {corner(B.outside(b, l, r, to)) == l : Game.Link}:
  match l:
    case Game.Link{x, y}:
      {==}

def any_come(ts: +List<B.Tile>, +all: +List<B.Tile>, +i: Nat, +d: Game.Rot, j: Nat, +t: B.Tile, +e: C.At(ts, j, t), +y: M.Yes(B.comes(B.link_way(all, t), i, d))) -> M.Yes(B.any_comes(ts, all, i, d)):
  match ts j:
    case Nil{} 0n:
      Empty.absurd(M.Yes(B.any_comes(Nil{}, all, i, d)), C.no_some(t, e))
    case Nil{} 1n+m:
      Empty.absurd(M.Yes(B.any_comes(Nil{}, all, i, d)), C.no_some(t, e))
    case Con{+u, +r} 0n:
      C.or_l(B.comes(B.link_way(all, u), i, d), B.any_comes(r, all, i, d), (%Equal.sym(B.Tile, u, t, C.some_eq(u, t, e)) : M.Yes(B.comes(B.link_way(all, _), i, d))
        y))
    case Con{+u, +r} 1n++m:
      C.or_r(B.comes(B.link_way(all, u), i, d), B.any_comes(r, all, i, d), any_come(r, all, i, d, m, t, e, y))

def bit_shut(+ts: +List<B.Tile>, +k: Nat, o: Game.Rot, +a: M.Yes(B.any_comes(ts, ts, k, o)), +h: M.Yes(B.bit(B.open_sides(ts, k), o))) -> Empty:
  match o:
    case Game.East{}:
      V.not_both(B.any_comes(ts, ts, k, Game.East{}), a, h)
    case Game.North{}:
      V.not_both(B.any_comes(ts, ts, k, Game.North{}), a, h)
    case Game.West{}:
      V.not_both(B.any_comes(ts, ts, k, Game.West{}), a, h)
    case Game.South{}:
      V.not_both(B.any_comes(ts, ts, k, Game.South{}), a, h)

def back_two(o: Game.Rot) -> M.Yes(P.same_rot(B.back(B.back(o)), o)):
  match o:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def tn_one(+t: G.Turn, +a: Game.Rot, +b: Game.Rot, h: {G.tn(t, a) == G.tn(t, b) : Game.Rot}) -> {a == b : Game.Rot}:
  %I.un_tn(t, a) : {_ == b : Game.Rot}
  %I.un_tn(t, b) : {G.un(t, G.tn(t, a)) == _ : Game.Rot}
  Equal.cong(Game.Rot, Game.Rot, z => G.un(t, z), G.tn(t, a), G.tn(t, b), h)

# Which place of the frame has number j, for a block that covers it.
def Under(+v: E.Env, +t: B.Tile, +j: Nat) -> Type:
  &e:G.Cell -> ({List.get(&2, G.Cell, G.cells_of(E.frame(v)), j) == Some{e} : Maybe<&2, G.Cell>} & M.Yes(C.over_link(t, Game.Link{G.sx(E.left(v), e), G.sy(E.low(v), e)})))

def cover_in(js: +List<Nat>, +cs: +List<G.Cell>, +s: Nat, +c: G.Cell, +j: Nat, +y: G.Yes(G.cover_all(js, cs, s, c)), +m: G.Yes(G.has_no(js, j))) -> G.Yes(G.covers_no(List.get(&2, G.Cell, cs, j), s, c)):
  match js:
    case Nil{}:
      S.false_yes(G.Yes(G.covers_no(List.get(&2, G.Cell, cs, j), s, c)), m)
    case Con{+k, +r}:
      +a = {G.covers_no(List.get(&2, G.Cell, cs, k), s, c) : Bool}
      S.either(Nat.is_eq(k, j), G.has_no(r, j), G.Yes(G.covers_no(List.get(&2, G.Cell, cs, j), s, c)), m, +e => (%S.num_true(k, j, e) : G.Yes(G.covers_no(List.get(&2, G.Cell, cs, _), s, c))
        S.both_l(a, G.cover_all(r, cs, s, c), y)), +e => cover_in(r, cs, s, c, j, S.both_r(a, G.cover_all(r, cs, s, c), y), e))

def under_go(m: Maybe<&2, G.Cell>, +v: E.Env, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +j: Nat, +em: {List.get(&2, G.Cell, G.cells_of(E.frame(v)), j) == m : Maybe<&2, G.Cell>}, +y: G.Yes(G.covers_no(m, G.size_of(p), G.at_of(p)))) -> Under(v, t, j):
  match m:
    case None{}:
      S.false_yes(Under(v, t, j), y)
    case Some{+e}:
      (e, (em, T.sits_over(t, E.left(v), E.low(v), G.size_of(p), G.at_of(p), e, E.s_sits(v, k, t, s, p, h), E.s_size(v, k, t, s, p, h), T.cover_low(E.left(v), E.low(v), G.size_of(p), G.at_of(p), e, y))))

def under(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j))) -> Under(v, t, j):
  under_go(List.get(&2, G.Cell, G.cells_of(E.frame(v)), j), v, k, t, s, p, h, j, {==}, cover_in(G.js_of(p), G.cells_of(E.frame(v)), G.size_of(p), G.at_of(p), j, T.covers_of(p, E.frame(v), E.foot(v), E.has_of(v, fa, k, t, s, p, h)), mj))

def cell_or(m: Maybe<&2, G.Cell>) -> G.Cell:
  match m:
    case None{}:
      G.Cell{0n, 0n}
    case Some{c}:
      c

# Two own blocks over one place of the strip are one block.
def one_block(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +i: Nat, +q: B.Tile, +ek: C.At(E.site(v), k, t), +ei: C.At(E.site(v), i, q), +j: Nat, a: Under(v, t, j), b: Under(v, q, j)) -> {i == k : Nat}:
  (+c, a1) = a
  (+ec, oc) = a1
  (+d, b1) = b
  (+ed, od) = b1
  +cd = {Equal.cong(Maybe<&2, G.Cell>, G.Cell, cell_or, Some{d}, Some{c}, Equal.trans(Maybe<&2, G.Cell>, Some{d}, List.get(&2, G.Cell, G.cells_of(E.frame(v)), j), Some{c}, Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells_of(E.frame(v)), j), Some{d}, ed), ec)) : {d == c : G.Cell}}
  +l = {Game.Link{G.sx(E.left(v), c), G.sy(E.low(v), c)} : Game.Link}
  +od1 = {(%cd : M.Yes(C.over_link(q, Game.Link{G.sx(E.left(v), _), G.sy(E.low(v), _)}))
    od) : M.Yes(C.over_link(q, l))}
  Equal.cong(Maybe<&2, B.Spot>, Nat, C.spot_no, Some{B.Spot{i, q}}, Some{B.Spot{k, t}}, Equal.trans(Maybe<&2, B.Spot>, Some{B.Spot{i, q}}, C.find_at(E.site(v), l, 0n), Some{B.Spot{k, t}},
    Equal.sym(Maybe<&2, B.Spot>, C.find_at(E.site(v), l, 0n), Some{B.Spot{i, q}}, C.found_at(E.site(v), i, q, l, ei, od1, E.apart_of(v, fa))), C.found_at(E.site(v), k, t, l, ek, oc, E.apart_of(v, fa))))

# ---- The main step ----

def port_q(p: K.Port) -> K.R:
  match p:
    case K.Shut{}:
      K.Shuts{}
    case K.In{i}:
      K.Ins{}
    case K.Way{}:
      K.Outs{}

def port_yes(p: K.Port) -> M.Yes(K.ask_port(port_q(p), p)):
  match p:
    case K.Shut{}:
      {==}
    case K.In{i}:
      {==}
    case K.Way{}:
      {==}

def rim_of(+v: E.Env, +fa: E.Facts(v), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: E.Seated(v, l, u, z, q), +one1: {B.size(B.block_of(u)) == 1n : Nat}, +s: Game.Rot, +r: K.R, h: D.Rimmed(v, G.js_of(q), s, r)) -> {K.side(E.foot(v), T.num_of(u, E.frame(v), E.left(v), E.low(v)), G.tn(G.turn_of(E.frame(v)), s)) == K.Rim{} : K.Side}:
  (+j, h1) = h
  (+mj, h2) = h1
  (+si, h3) = h2
  +nu = {G.number_of(G.cells_of(E.frame(v)), G.at_of(q)) : Nat}
  +al = {S.either(T.all_num(G.js_of(q), nu), Nat.is_eq(G.size_of(q), 2n), G.Yes(T.all_num(G.js_of(q), nu)), T.ones_at(G.seats_of(E.frame(v)), q, G.cells_of(E.frame(v)), E.s_in(v, l, u, z, q, st), E.ones_of(v, fa)), +e => e,
    +e => S.false_yes(G.Yes(T.all_num(G.js_of(q), nu)), (%one1 : G.Yes(Nat.is_eq(_, 2n))
      (%Equal.sym(Nat, B.size(B.block_of(u)), G.size_of(q), E.s_size(v, l, u, z, q, st)) : G.Yes(Nat.is_eq(_, 2n))
        e)))) : G.Yes(T.all_num(G.js_of(q), nu))}
  +ej = {Equal.trans(Nat, T.num_of(u, E.frame(v), E.left(v), E.low(v)), nu, j, T.num_sits(u, E.frame(v), E.left(v), E.low(v), G.at_of(q), E.s_sits(v, l, u, z, q, st)), T.all_num_at(G.js_of(q), nu, j, al, mj)) : {T.num_of(u, E.frame(v), E.left(v), E.low(v)) == j : Nat}}
  %Equal.sym(Nat, T.num_of(u, E.frame(v), E.left(v), E.low(v)), j, ej) : {K.side(E.foot(v), _, G.tn(G.turn_of(E.frame(v)), s)) == K.Rim{} : K.Side}
  si

def in_line(c: G.Cell, +s: Game.Rot, +lx: Nat, +ly: Nat, +w: Nat, +h: Nat, +x: Nat, +y: Nat, +ci: M.Yes(inside_one(c, w, h)), +lo: M.Yes(B.looks_out(D.box(lx, ly, w, h), x, y, s)), +al: M.Yes(lined(G.sx(lx, c), G.sy(ly, c), B.ahead(4n+x, 4n+y, s, 2n)))) -> {dir_to(G.sx(lx, c), G.sy(ly, c), B.ahead(4n+x, 4n+y, s, 2n)) == s : Game.Rot}:
  match c:
    case G.Cell{+i, +j}:
      +a = {Nat.is_le(1n, i) && Nat.is_le(i, w) : Bool}
      +b = {Nat.is_le(1n, j) && Nat.is_le(j, h) : Bool}
      way_out(s, lx, ly, w, h, x, y, i, j, M.left(Nat.is_le(1n, i), Nat.is_le(i, w), M.left(a, b, ci)), M.right(Nat.is_le(1n, i), Nat.is_le(i, w), M.left(a, b, ci)), M.left(Nat.is_le(1n, j), Nat.is_le(j, h), M.right(a, b, ci)), M.right(Nat.is_le(1n, j), Nat.is_le(j, h), M.right(a, b, ci)), lo, al)

# The bridge on place c of the frame is linked to the bridge outside an inlet: then the side of the end where that link
# would come in is the edge.
def out_rim(+v: E.Env, +w: Nat, +h: Nat, +g: Q.Ground(v, w, h), +c: G.Cell, +ci: M.Yes(inside_one(c, w, h)), +i: Nat, +q: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +p: G.Seat, +o: X.Outer(v, i, q, b, x, y, s, l, u, z, p), +e: Game.Rot,
    +li: M.Yes(lined(G.sx(E.left(v), c), G.sy(E.low(v), c), corner(q))), +di: {dir_to(G.sx(E.left(v), c), G.sy(E.low(v), c), corner(q)) == e : Game.Rot}, +j: Nat, +ej: {T.num_of(u, E.frame(v), E.left(v), E.low(v)) == j : Nat}) -> {K.side(E.foot(v), j, G.tn(G.turn_of(E.frame(v)), e)) == K.Rim{} : K.Side}:
  +fa = {Q.g_facts(v, w, h, g) : E.Facts(v)}
  +cx = {G.sx(E.left(v), c) : Nat}
  +cy = {G.sy(E.low(v), c) : Nat}
  +a = {B.ahead(4n+x, 4n+y, s, 2n) : Game.Link}
  +co = {(%X.o_is(v, i, q, b, x, y, s, l, u, z, p, o) : {corner(_) == a : Game.Link}
    reached_out(C.spot_out(x, y, s, C.G2{}), b, B.back(s), Some{C.port_cell(x, y)})) : {corner(q) == a : Game.Link}}
  +eye = {X.o_eye(v, i, q, b, x, y, s, l, u, z, p, o) : M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), x, y, s))}
  +es = {in_line(c, s, E.left(v), E.low(v), w, h, x, y, ci, (%N.e_box(v, w, h, Q.g_edges(v, w, h, g)) : M.Yes(B.looks_out(_, x, y, s))
    eye), (%co : M.Yes(lined(cx, cy, _))
    li)) : {dir_to(cx, cy, a) == s : Game.Rot}}
  +se = {Equal.trans(Game.Rot, s, dir_to(cx, cy, a), e, Equal.sym(Game.Rot, dir_to(cx, cy, a), s, es), (%co : {dir_to(cx, cy, _) == e : Game.Rot}
    di)) : {s == e : Game.Rot}}
  +st = {X.o_seat(v, i, q, b, x, y, s, l, u, z, p, o) : E.Seated(v, l, u, z, p)}
  +po = {W.port(E.ins_of(v), E.outs_of(v), 4n+x, 4n+y, s) : K.Port}
  %se : {K.side(E.foot(v), j, G.tn(G.turn_of(E.frame(v)), _)) == K.Rim{} : K.Side}
  %ej : {K.side(E.foot(v), _, G.tn(G.turn_of(E.frame(v)), s)) == K.Rim{} : K.Side}
  rim_of(v, fa, l, u, z, p, st, X.span_size(B.block_of(u), X.o_span(v, i, q, b, x, y, s, l, u, z, p, o)), s, port_q(po),
    N.at_edge(v, w, h, Q.g_edges(v, w, h, g), l, u, z, p, st, x, y, s, port_q(po), X.o_over(v, i, q, b, x, y, s, l, u, z, p, o), eye, port_yes(po)))

def rim_yes(-s: K.Side, h: {s == K.Rim{} : K.Side}) -> M.Yes(K.is_rim(s)):
  %Equal.sym(K.Side, s, K.Rim{}, h) : M.Yes(K.is_rim(_))
  {==}

def far_spot(l: Game.Link, +b: B.Block, +r: Game.Rot, +m: Game.Link) -> {W.spot_of(Some{B.outside(b, l, r, Some{m})}, False{}) == m : Game.Link}:
  match l:
    case Game.Link{x, y}:
      {==}

def far_no(t: B.Tile, +v: E.Env, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, e: {C.far_tile(b, x, y, s) == t : B.Tile}) -> {W.spot_of(Some{t}, False{}) == C.port_cell(x, y) : Game.Link}:
  %e : {W.spot_of(Some{_}, False{}) == C.port_cell(x, y) : Game.Link}
  far_spot(C.spot_out(x, y, s, C.G2{}), b, B.back(s), C.port_cell(x, y))

def own_spot(q: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat) -> {W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{q}, True{})) == T.num_of(q, g, lx, ly) : Nat}:
  match q:
    case B.Tile{b, x, y, r, i, None{}, ls}:
      {==}
    case B.Tile{b, x, y, r, i, Some{to}, ls}:
      {==}

def own_no(+v: E.Env, +i: Nat, +q: B.Tile, +atq: C.At(E.site(v), i, q), +lt: M.Yes(Nat.is_lt(i, E.own(v))), +j: Nat, +no: {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(List.get(&2, B.Tile, E.site(v), i), Nat.is_lt(i, E.own(v)))) == j : Nat}) -> {T.num_of(q, E.frame(v), E.left(v), E.low(v)) == j : Nat}:
  %own_spot(q, E.frame(v), E.left(v), E.low(v)) : {_ == j : Nat}
  %lt : {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(Some{q}, _)) == j : Nat}
  %atq : {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(_, Nat.is_lt(i, E.own(v)))) == j : Nat}
  no

def out_no(+v: E.Env, +i: Nat, +q: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +p: G.Seat, +o: X.Outer(v, i, q, b, x, y, s, l, u, z, p), +j: Nat, +no: {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(List.get(&2, B.Tile, E.site(v), i), Nat.is_lt(i, E.own(v)))) == j : Nat}) -> {T.num_of(u, E.frame(v), E.left(v), E.low(v)) == j : Nat}:
  %X.o_goal(v, i, q, b, x, y, s, l, u, z, p, o) : {_ == j : Nat}
  %far_no(q, v, b, x, y, s, X.o_is(v, i, q, b, x, y, s, l, u, z, p, o)) : {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), _) == j : Nat}
  %X.o_lt(v, i, q, b, x, y, s, l, u, z, p, o) : {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(Some{q}, _)) == j : Nat}
  %X.o_at(v, i, q, b, x, y, s, l, u, z, p, o) : {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(_, Nat.is_lt(i, E.own(v)))) == j : Nat}
  no

# What is left when the bar would hold: a bridge on place c, linked to block i in direction e, and an end on block k.
def shut_no(w0: X.Spot, +v: E.Env, +w: Nat, +h: Nat, +g: Q.Ground(v, w, h), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +st: E.Seated(v, k, t, s, p), +o: Game.Rot, +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j)), +c: G.Cell, +ci: M.Yes(inside_one(c, w, h)), +k2: Nat, +t2: B.Tile, +at2: C.At(E.site(v), k2, t2), +i: Nat, +e: Game.Rot,
    +wy: {B.link_way(E.site(v), t2) == Some{B.Way{i, e}} : Maybe<&2, B.Way>}, +no: {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(List.get(&2, B.Tile, E.site(v), i), Nat.is_lt(i, E.own(v)))) == j : Nat}, +tu: {G.tn(G.turn_of(E.frame(v)), e) == K.back(G.tn(G.turn_of(E.frame(v)), o)) : Game.Rot}, +q: B.Tile, +atq: C.At(E.site(v), i, q),
    +sq: M.Yes(C.is_span(B.block_of(q))), +li: M.Yes(lined(G.sx(E.left(v), c), G.sy(E.low(v), c), corner(q))), +di: {dir_to(G.sx(E.left(v), c), G.sy(E.low(v), c), corner(q)) == e : Game.Rot}, +hr: M.Yes(Bool.not(K.is_rim(K.side(E.foot(v), j, K.back(G.tn(G.turn_of(E.frame(v)), o)))))), +op: M.Yes(B.bit(B.open_sides(E.site(v), k), o)), +gd: X.Good(v, i, q, w0)) -> Empty:
  match w0:
    case X.Sit{+z, +r}:
      +fa = {Q.g_facts(v, w, h, g) : E.Facts(v)}
      +tt = {G.turn_of(E.frame(v)) : G.Turn}
      +nn = {own_no(v, i, q, atq, E.s_lt(v, i, q, z, r, gd), j, no) : {T.num_of(q, E.frame(v), E.left(v), E.low(v)) == j : Nat}}
      +ik = {one_block(v, fa, k, t, i, q, E.s_at(v, k, t, s, p, st), atq, j, under(v, fa, k, t, s, p, st, j, mj), under(v, fa, i, q, z, r, gd, j, (%nn : G.Yes(G.has_no(G.js_of(r), _))
        E.num_js(v, fa, i, q, z, r, gd)))) : {i == k : Nat}}
      +eb = {tn_one(tt, e, B.back(o), Equal.trans(Game.Rot, G.tn(tt, e), K.back(G.tn(tt, o)), G.tn(tt, B.back(o)), tu, I.back_tn(tt, o))) : {e == B.back(o) : Game.Rot}}
      bit_shut(E.site(v), k, o, any_come(E.site(v), E.site(v), k, o, k2, t2, at2, (%Equal.sym(Maybe<&2, B.Way>, B.link_way(E.site(v), t2), Some{B.Way{i, e}}, wy) : M.Yes(B.comes(_, k, o))
        (%Equal.sym(Nat, i, k, ik) : M.Yes(Nat.is_eq(_, k) && P.same_rot(B.back(e), o))
          (%Equal.sym(Game.Rot, e, B.back(o), eb) : M.Yes(Nat.is_eq(k, k) && P.same_rot(B.back(_), o))
            M.joined(Nat.is_eq(k, k), P.same_rot(B.back(B.back(o)), o), S.num_same(k), back_two(o)))))), op)
    case X.Oven{+z, +r}:
      F.oven_span(B.block_of(q), F.f_is(v, i, q, z, r, gd), sq)
    case X.Out{+b, +x, +y, +a, +l, +u, +z, +r}:
      +nn = {out_no(v, i, q, b, x, y, a, l, u, z, r, gd, j, no) : {T.num_of(u, E.frame(v), E.left(v), E.low(v)) == j : Nat}}
      V.not_both(K.is_rim(K.side(E.foot(v), j, K.back(G.tn(G.turn_of(E.frame(v)), o)))), rim_yes(K.side(E.foot(v), j, K.back(G.tn(G.turn_of(E.frame(v)), o))), (%tu : {K.side(E.foot(v), j, _) == K.Rim{} : K.Side}
        out_rim(v, w, h, g, c, ci, i, q, b, x, y, a, l, u, z, r, gd, e, li, di, j, nn))), hr)

def all_one(vs: +List<V.View>, j: Nat, +k: K.K, +q: K.Q, +e: R.Is(vs, j, k), h: M.Yes(K.all(q, K.kinds(V.single(vs), j)))) -> M.Yes(K.ask(q, k)):
  match vs j:
    case Nil{} j:
      R.no_k(k, M.Yes(K.ask(q, k)), e)
    case Con{V.View{+l, x, n, w, s}, r} 0n:
      (%R.some_k(l, k, e) : M.Yes(K.ask(q, _))
        M.left(K.ask(q, l), True{}, h))
    case Con{V.View{l, x, n, w, s}, r} 1n+i:
      all_one(r, i, k, q, e, h)

def span_no_void(b: B.Block, +h: M.Yes(C.is_span(b))) -> {C.is_void(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      Empty.absurd({C.is_void(B.Void{}) == False{} : Bool}, M.clash(h))

# From here on, one thing after the other is taken apart.
def shut_found(+v: E.Env, +w: Nat, +h: Nat, +g: Q.Ground(v, w, h), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +st: E.Seated(v, k, t, s, p), +o: Game.Rot, +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j)), +c: G.Cell, +ci: M.Yes(inside_one(c, w, h)), +k2: Nat, +t2: B.Tile, +at2: C.At(E.site(v), k2, t2), +i: Nat, +e: Game.Rot,
    +wy: {B.link_way(E.site(v), t2) == Some{B.Way{i, e}} : Maybe<&2, B.Way>}, +no: {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(List.get(&2, B.Tile, E.site(v), i), Nat.is_lt(i, E.own(v)))) == j : Nat}, +tu: {G.tn(G.turn_of(E.frame(v)), e) == K.back(G.tn(G.turn_of(E.frame(v)), o)) : Game.Rot}, +q: B.Tile, +atq: C.At(E.site(v), i, q),
    +sq: M.Yes(C.is_span(B.block_of(q))), +li: M.Yes(lined(G.sx(E.left(v), c), G.sy(E.low(v), c), corner(q))), +di: {dir_to(G.sx(E.left(v), c), G.sy(E.low(v), c), corner(q)) == e : Game.Rot}, +hr: M.Yes(Bool.not(K.is_rim(K.side(E.foot(v), j, K.back(G.tn(G.turn_of(E.frame(v)), o)))))), +op: M.Yes(B.bit(B.open_sides(E.site(v), k), o)), fo: Z.Found(v, i, q)) -> Empty:
  (+gw, gd) = fo
  shut_no(gw, v, w, h, g, k, t, s, p, st, o, j, mj, c, ci, k2, t2, at2, i, e, wy, no, tu, q, atq, sq, li, di, hr, op, gd)

def shut_way(m: Maybe<&2, B.Tile>, +v: E.Env, +w: Nat, +h: Nat, +g: Q.Ground(v, w, h), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +st: E.Seated(v, k, t, s, p), +o: Game.Rot, +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j)), +c: G.Cell, +ci: M.Yes(inside_one(c, w, h)), +k2: Nat, +t2: B.Tile, +at2: C.At(E.site(v), k2, t2),
    +hr: M.Yes(Bool.not(K.is_rim(K.side(E.foot(v), j, K.back(G.tn(G.turn_of(E.frame(v)), o)))))), +op: M.Yes(B.bit(B.open_sides(E.site(v), k), o)), +i: Nat, +e: Game.Rot, +em: {List.get(&2, B.Tile, E.site(v), i) == m : Maybe<&2, B.Tile>}, +sq: M.Yes(C.span_at(m)),
    +wy: {B.link_way(E.site(v), t2) == Some{B.Way{i, e}} : Maybe<&2, B.Way>}, +no: {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(List.get(&2, B.Tile, E.site(v), i), Nat.is_lt(i, E.own(v)))) == j : Nat}, +tu: {G.tn(G.turn_of(E.frame(v)), e) == K.back(G.tn(G.turn_of(E.frame(v)), o)) : Game.Rot},
    r: Reached(E.site(v), G.sx(E.left(v), c), G.sy(E.low(v), c), i, e)) -> Empty:
  match m:
    case None{}:
      M.clash(sq)
    case Some{+q0}:
      (+q, r1) = r
      (+atq, r2) = r1
      (+li, di) = r2
      +qq = {C.at_same(E.site(v), i, q0, q, em, atq) : {q0 == q : B.Tile}}
      +sp = {(%qq : M.Yes(C.is_span(B.block_of(_)))
        sq) : M.Yes(C.is_span(B.block_of(q)))}
      shut_found(v, w, h, g, k, t, s, p, st, o, j, mj, c, ci, k2, t2, at2, i, e, wy, no, tu, q, atq, sp, li, di, hr, op, Z.place(v, Q.g_laid(v, w, h, g), i, q, atq, C.or_r(Nat.is_lt(i, E.own(v)), C.span_at(List.get(&2, B.Tile, E.site(v), i)), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), i), Some{q}, atq) : M.Yes(C.span_at(_))
        sp)), span_no_void(B.block_of(q), sp)))

def bridge_at(t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +e: Game.Rot, +x: Nat, +y: Nat, +cv: M.Yes(B.covers(t, x, y)), +sp: M.Yes(C.is_span(B.block_of(t))), r: ReachedBy(t, ts, k, e)) -> Reached(ts, x, y, k, e):
  match t:
    case B.Tile{+b, +u, +v, d, i, to, ls}:
      +one1 = {X.span_size(b, sp) : {B.size(b) == 1n : Nat}}
      +cv1 = {(%one1 : M.Yes(M.inside(x, u, _) && M.inside(y, v, _))
        cv) : M.Yes(M.inside(x, u, 1n) && M.inside(y, v, 1n))}
      %Equal.sym(Nat, x, u, D.one_in(u, x, M.left(M.inside(x, u, 1n), M.inside(y, v, 1n), cv1))) : Reached(ts, _, y, k, e)
      %Equal.sym(Nat, y, v, D.one_in(v, y, M.right(M.inside(x, u, 1n), M.inside(y, v, 1n), cv1))) : Reached(ts, u, _, k, e)
      r

def way_span(+t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +e: Game.Rot, +wy: {B.link_way(ts, t) == Some{B.Way{k, e}} : Maybe<&2, B.Way>}) -> M.Yes(C.is_span(B.block_of(t))):
  C.link_owner(t, ts, C.body(k), (%Equal.sym(Maybe<&2, B.Way>, B.link_way(ts, t), Some{B.Way{k, e}}, wy) : M.Yes(C.by_link(_, C.body(k)))
    C.stop_same(C.body(k))))

def shut_aim(+v: E.Env, +w: Nat, +h: Nat, +g: Q.Ground(v, w, h), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +st: E.Seated(v, k, t, s, p), +o: Game.Rot, +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j)), +c: G.Cell, +ci: M.Yes(inside_one(c, w, h)), +k2: Nat, +t2: B.Tile, +sp: C.At(E.site(v), k2, t2), +ov: M.Yes(B.covers(t2, G.sx(E.left(v), c), G.sy(E.low(v), c))),
    +hr: M.Yes(Bool.not(K.is_rim(K.side(E.foot(v), j, K.back(G.tn(G.turn_of(E.frame(v)), o)))))), +op: M.Yes(B.bit(B.open_sides(E.site(v), k), o)), x: Aimed(E.site(v), E.own(v), E.frame(v), E.left(v), E.low(v), t2, j, K.back(G.tn(G.turn_of(E.frame(v)), o)))) -> Empty:
  (+i, a1) = x
  (+e, a2) = a1
  (+wy, a3) = a2
  (+no, tu) = a3
  shut_way(List.get(&2, B.Tile, E.site(v), i), v, w, h, g, k, t, s, p, st, o, j, mj, c, ci, k2, t2, sp, hr, op, i, e, {==}, C.link_target(E.site(v), t2, i, e, wy), wy, no, tu, bridge_at(t2, E.site(v), i, e, G.sx(E.left(v), c), G.sy(E.low(v), c), ov, way_span(t2, E.site(v), i, e, wy), reach_way(E.site(v), t2, i, e, wy)))

def shut_spot(m: Maybe<&2, B.Spot>, +v: E.Env, +w: Nat, +h: Nat, +g: Q.Ground(v, w, h), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +st: E.Seated(v, k, t, s, p), +o: Game.Rot, +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j)), +c: G.Cell, +ci: M.Yes(inside_one(c, w, h)), +sp: C.Spotted(E.site(v), m), +ov: OverSpot(m, G.sx(E.left(v), c), G.sy(E.low(v), c)),
    +hr: M.Yes(Bool.not(K.is_rim(K.side(E.foot(v), j, K.back(G.tn(G.turn_of(E.frame(v)), o)))))), +op: M.Yes(B.bit(B.open_sides(E.site(v), k), o)), +a: M.Yes(K.ask(K.From{j, K.back(G.tn(G.turn_of(E.frame(v)), o))}, W.kind_at(m, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v))))) -> Empty:
  match m:
    case None{}:
      M.clash(a)
    case Some{B.Spot{+k2, +t2}}:
      shut_aim(v, w, h, g, k, t, s, p, st, o, j, mj, c, ci, k2, t2, sp, ov, hr, op, from_way(t2, k2, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), j, K.back(G.tn(G.turn_of(E.frame(v)), o)), a))

def shut_at(+v: E.Env, +w: Nat, +h: Nat, +g: Q.Ground(v, w, h), +ci: M.Yes(inside(G.cells_of(E.frame(v)), w, h)), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +st: E.Seated(v, k, t, s, p), +o: Game.Rot, +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j)),
    +hr: M.Yes(Bool.not(K.is_rim(K.side(E.foot(v), j, K.back(G.tn(G.turn_of(E.frame(v)), o)))))), +op: M.Yes(B.bit(B.open_sides(E.site(v), k), o)), l: Linker(G.cells_of(E.frame(v)), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), w, h, j, K.back(G.tn(G.turn_of(E.frame(v)), o)))) -> Empty:
  (+c, l1) = l
  (+cc, a) = l1
  shut_spot(B.find(E.site(v), 0n, G.sx(E.left(v), c), G.sy(E.low(v), c)), v, w, h, g, k, t, s, p, st, o, j, mj, c, cc, C.spotted(E.site(v), 0n, E.site(v), G.sx(E.left(v), c), G.sy(E.low(v), c), {==}), over_find(E.site(v), 0n, G.sx(E.left(v), c), G.sy(E.low(v), c)), hr, op, a)

def bar_open(+v: E.Env, +w: Nat, +h: Nat, +g: Q.Ground(v, w, h), +ci: M.Yes(inside(G.cells_of(E.frame(v)), w, h)), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +st: E.Seated(v, k, t, s, p), +o: Game.Rot, +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j)),
    +hr: M.Yes(Bool.not(K.is_rim(K.side(E.foot(v), j, K.back(G.tn(G.turn_of(E.frame(v)), o)))))), l: Linker(G.cells_of(E.frame(v)), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), w, h, j, K.back(G.tn(G.turn_of(E.frame(v)), o))), x: M.Yes(B.bit(B.open_sides(E.site(v), k), o)) & M.Yes(C.is_span(B.block_of(t)))) -> Empty:
  (+op, sp) = x
  shut_at(v, w, h, g, ci, k, t, s, p, st, o, j, mj, hr, op, l)

def bar_parts(+v: E.Env, +w: Nat, +h: Nat, +g: Q.Ground(v, w, h), +ci: M.Yes(inside(G.cells_of(E.frame(v)), w, h)), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +st: E.Seated(v, k, t, s, p), +d: Game.Rot, +o: Game.Rot, +it: M.Item, +cl: M.Yes(C.gives(t, E.site(v), k, d, o, it) || B.stack_block(B.block_of(t))), +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j)),
    +b: M.Yes(L.bar(E.foot(v), V.single(E.view(v)), j, G.tn(G.turn_of(E.frame(v)), o)))) -> Empty:
  +x = {K.back(G.tn(G.turn_of(E.frame(v)), o)) : Game.Rot}
  +ea = {K.all(K.Ends{}, K.kinds(V.single(E.view(v)), j)) : Bool}
  +eb = {Bool.not(K.is_rim(K.side(E.foot(v), j, x))) : Bool}
  +ec = {L.one_from(V.single(E.view(v)), j, x) : Bool}
  +ia = {R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), j, E.are_of(v, Q.g_facts(v, w, h, g), k, t, s, p, st), mj) : R.Is(E.view(v), j, E.kind(v, t, k))}
  bar_open(v, w, h, g, ci, k, t, s, p, st, o, j, mj, M.left(eb, ec, M.right(ea, eb && ec, b)), linker(G.cells_of(E.frame(v)), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), E.ins_of(v), E.outs_of(v), w, h, j, x, ci, M.right(eb, ec, M.right(ea, eb && ec, b))), end_opens(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), d, o, it, all_one(E.view(v), j, E.kind(v, t, k), K.Ends{}, ia, M.left(ea, eb && ec, b)), cl))

def off_yes(b: Bool, f: M.Yes(b) -> Empty) -> M.Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(Bool.not(True{})), f({==}))
    case False{}:
      {==}

# Where a block hands an item over, the side isn't barred on the strip.
law opened:
  for +v: E.Env
  for +w: Nat
  for +h: Nat
  for +g: Q.Ground(v, w, h)
  for +ci: M.Yes(inside(G.cells_of(E.frame(v)), w, h))
  for +k: Nat
  for +t: B.Tile
  for +s: Nat
  for +p: G.Seat
  for +st: E.Seated(v, k, t, s, p)
  for +d: Game.Rot
  for +o: Game.Rot
  for +it: M.Item
  for +cl: M.Yes(C.gives(t, E.site(v), k, d, o, it) || B.stack_block(B.block_of(t)))
  for +j: Nat
  for +mj: G.Yes(G.has_no(G.js_of(p), j))
  M.Yes(Bool.not(L.bar(E.foot(v), V.single(E.view(v)), j, G.tn(G.turn_of(E.frame(v)), o))))

def opened(v, w, h, g, ci, k, t, s, p, st, d, o, it, cl, j, mj):
  off_yes(L.bar(E.foot(v), V.single(E.view(v)), j, G.tn(G.turn_of(E.frame(v)), o)), b => bar_parts(v, w, h, g, ci, k, t, s, p, st, d, o, it, cl, j, mj, b))

# The ground of a walk, with the places in their box.
def Grounds(+v: E.Env, +w: Nat, +h: Nat) -> Data:
  M.Both(Q.Ground(v, w, h), M.Yes(inside(G.cells_of(E.frame(v)), w, h)))

def the_ground(+v: E.Env, +w: Nat, +h: Nat, g: Grounds(v, w, h)) -> Q.Ground(v, w, h):
  (a, b) = g
  a

def the_places(+v: E.Env, +w: Nat, +h: Nat, g: Grounds(v, w, h)) -> M.Yes(inside(G.cells_of(E.frame(v)), w, h)):
  (a, b) = g
  b

def places(t: SH.Ten) -> M.Yes(inside(G.cells_of(SH.frame(t)), 1n+SH.wide(t), 1n+SH.high(t))):
  match t:
    case SH.ASwap{}:
      {==}
    case SH.BSwap{}:
      {==}
    case SH.CSwap{}:
      {==}
    case SH.BSpin{}:
      {==}
    case SH.ASpin{}:
      {==}
    case SH.ASame{}:
      {==}
    case SH.BSame{}:
      {==}
    case SH.CSame{}:
      {==}
    case SH.BFlip{}:
      {==}
    case SH.AFlip{}:
      {==}
