import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCheck.bend as V
import ./LastEnds.bend as EN
import ./LastFire.bend as F
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastRim.bend as D
import ./LastSeat.bend as S
import ./LastShape.bend as N
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as Y
import ./LastStripTrail.bend as Q
import ./LastTreesA.bend as TA
import ./LastTreesB.bend as TB
import ./LastTreesC.bend as TC
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P

# The view of a shaped print fits the board that the trees of LastTreesA, B and C start from (LastCheck.Fits).

# ---- What each place of the strip may hold ----

def plain() -> +List<K.K>:
  [K.Inert{}, K.Hub{}, K.Cross{}, K.Gate{}, K.Tray{}, K.End{}, K.Load{Game.East{}}, K.Belt{Game.East{}}, K.Arm{Game.East{}}, K.Load{Game.North{}}, K.Belt{Game.North{}}, K.Arm{Game.North{}}, K.Load{Game.West{}}, K.Belt{Game.West{}}, K.Arm{Game.West{}}, K.Load{Game.South{}}, K.Belt{Game.South{}}, K.Arm{Game.South{}}, K.Sort{True{}, True{}, True{}}, K.Sort{True{}, True{}, False{}}, K.Sort{True{}, False{}, True{}}, K.Sort{True{}, False{}, False{}}, K.Sort{False{}, True{}, True{}}, K.Sort{False{}, True{}, False{}}, K.Sort{False{}, False{}, True{}}, K.Sort{False{}, False{}, False{}}, K.Unl{True{}, False{}, False{}}, K.Unl{False{}, True{}, False{}}, K.Unl{False{}, False{}, True{}}, K.Unl{True{}, True{}, True{}}]

def full(t: N.Ten) -> +List<K.Mask>:
  match t:
    case N.ASwap{}:
      TA.full()
    case N.BSwap{}:
      TB.full()
    case N.CSwap{}:
      TC.full()
    case N.BSpin{}:
      TB.full()
    case N.ASpin{}:
      TA.full()
    case N.ASame{}:
      TA.full()
    case N.BSame{}:
      TB.full()
    case N.CSame{}:
      TC.full()
    case N.BFlip{}:
      TB.full()
    case N.AFlip{}:
      TA.full()

def kinds_of(m: K.Mask) -> +List<K.K>:
  match m:
    case K.Mask{ks, e, n, w, s}:
      ks

# ---- Straight lines do not change when the print is moved ----

def lt_low(l: Nat, +p: Nat, +r: Nat, +i: Nat, +j: Nat) -> {Nat.is_lt(Nat.add(p, Nat.add(l, i)), Nat.add(r, Nat.add(l, j))) == Nat.is_lt(Nat.add(p, i), Nat.add(r, j)) : Bool}:
  match l:
    case 0n:
      {==}
    case 1n++m:
      %Equal.sym(Nat, Nat.add(p, 1n+Nat.add(m, i)), 1n+Nat.add(p, Nat.add(m, i)), A.add_succ(p, Nat.add(m, i))) : {Nat.is_lt(_, Nat.add(r, 1n+Nat.add(m, j))) == Nat.is_lt(Nat.add(p, i), Nat.add(r, j)) : Bool}
      %Equal.sym(Nat, Nat.add(r, 1n+Nat.add(m, j)), 1n+Nat.add(r, Nat.add(m, j)), A.add_succ(r, Nat.add(m, j))) : {Nat.is_lt(1n+Nat.add(p, Nat.add(m, i)), _) == Nat.is_lt(Nat.add(p, i), Nat.add(r, j)) : Bool}
      lt_low(m, p, r, i, j)

def eq_low(l: Nat, +p: Nat, +r: Nat, +i: Nat, +j: Nat) -> {Nat.is_eq(Nat.add(p, Nat.add(l, i)), Nat.add(r, Nat.add(l, j))) == Nat.is_eq(Nat.add(p, i), Nat.add(r, j)) : Bool}:
  match l:
    case 0n:
      {==}
    case 1n++m:
      %Equal.sym(Nat, Nat.add(p, 1n+Nat.add(m, i)), 1n+Nat.add(p, Nat.add(m, i)), A.add_succ(p, Nat.add(m, i))) : {Nat.is_eq(_, Nat.add(r, 1n+Nat.add(m, j))) == Nat.is_eq(Nat.add(p, i), Nat.add(r, j)) : Bool}
      %Equal.sym(Nat, Nat.add(r, 1n+Nat.add(m, j)), 1n+Nat.add(r, Nat.add(m, j)), A.add_succ(r, Nat.add(m, j))) : {Nat.is_eq(1n+Nat.add(p, Nat.add(m, i)), _) == Nat.is_eq(Nat.add(p, i), Nat.add(r, j)) : Bool}
      eq_low(m, p, r, i, j)

# The point p + i, r + j, moved by lx and ly.
type Spot is Data:
  Spot{p: Nat, i: Nat, r: Nat, j: Nat}

def px(lx: Nat, s: Spot) -> Nat:
  match s:
    case Spot{p, i, r, j}:
      Nat.add(p, Nat.add(lx, i))

def py(ly: Nat, s: Spot) -> Nat:
  match s:
    case Spot{p, i, r, j}:
      Nat.add(r, Nat.add(ly, j))

def straight(+x: Nat, +y: Nat, +tx: Nat, +ty: Nat) -> Bool:
  Nat.is_eq(x, tx) || Nat.is_eq(y, ty)

def straight_low(+lx: Nat, +ly: Nat, a: Spot, b: Spot) -> {straight(px(lx, a), py(ly, a), px(lx, b), py(ly, b)) == straight(px(0n, a), py(0n, a), px(0n, b), py(0n, b)) : Bool}:
  match a b:
    case Spot{+p, +i, +r, +j} Spot{+q, +u, +s, +v}:
      %eq_low(lx, p, q, i, u) : {(Nat.is_eq(Nat.add(p, Nat.add(lx, i)), Nat.add(q, Nat.add(lx, u))) || Nat.is_eq(Nat.add(r, Nat.add(ly, j)), Nat.add(s, Nat.add(ly, v)))) == (_ || Nat.is_eq(Nat.add(r, j), Nat.add(s, v))) : Bool}
      %eq_low(ly, r, s, j, v) : {(Nat.is_eq(Nat.add(p, Nat.add(lx, i)), Nat.add(q, Nat.add(lx, u))) || Nat.is_eq(Nat.add(r, Nat.add(ly, j)), Nat.add(s, Nat.add(ly, v)))) == (Nat.is_eq(Nat.add(p, Nat.add(lx, i)), Nat.add(q, Nat.add(lx, u))) || _) : Bool}
      {==}

def dir_low(+lx: Nat, +ly: Nat, a: Spot, b: Spot) -> {B.link_dir(px(lx, a), py(ly, a), px(lx, b), py(ly, b)) == B.link_dir(px(0n, a), py(0n, a), px(0n, b), py(0n, b)) : Game.Rot}:
  match a b:
    case Spot{+p, +i, +r, +j} Spot{+q, +u, +s, +v}:
      +x = {Nat.add(p, Nat.add(lx, i)) : Nat}
      +tx = {Nat.add(q, Nat.add(lx, u)) : Nat}
      +y = {Nat.add(r, Nat.add(ly, j)) : Nat}
      +ty = {Nat.add(s, Nat.add(ly, v)) : Nat}
      %lt_low(lx, p, q, i, u) : {B.link_dir(x, y, tx, ty) == B.rot_or(M.toward(_, Nat.is_lt(Nat.add(r, j), Nat.add(s, v)), Nat.is_lt(Nat.add(q, u), Nat.add(p, i)), True{})) : Game.Rot}
      %lt_low(ly, r, s, j, v) : {B.link_dir(x, y, tx, ty) == B.rot_or(M.toward(Nat.is_lt(x, tx), _, Nat.is_lt(Nat.add(q, u), Nat.add(p, i)), True{})) : Game.Rot}
      %lt_low(lx, q, p, u, i) : {B.link_dir(x, y, tx, ty) == B.rot_or(M.toward(Nat.is_lt(x, tx), Nat.is_lt(y, ty), _, True{})) : Game.Rot}
      {==}

# ---- The table of a shape ----

def here(c: G.Cell) -> Spot:
  match c:
    case G.Cell{i, j}:
      Spot{3n, i, 3n, j}

# Two tiles outside the side s of the cell.
def beyond(c: G.Cell, s: Game.Rot) -> Spot:
  match c s:
    case G.Cell{i, j} Game.East{}:
      Spot{5n, i, 3n, j}
    case G.Cell{i, j} Game.North{}:
      Spot{3n, i, 5n, j}
    case G.Cell{i, j} Game.West{}:
      Spot{1n, i, 3n, j}
    case G.Cell{i, j} Game.South{}:
      Spot{3n, i, 1n, j}

# A link from a to b, seen as one to place k, is among ks.
def joins(+ks: +List<K.K>, +t: G.Turn, +a: Spot, +b: Spot, +k: Nat) -> Bool:
  Bool.not(straight(px(0n, a), py(0n, a), px(0n, b), py(0n, b))) || K.has(ks, K.Link{k, G.tn(t, B.link_dir(px(0n, a), py(0n, a), px(0n, b), py(0n, b)))})

def joins_out(+ks: +List<K.K>, +t: G.Turn, +a: Spot, +e: G.Cell, +k: Nat, +w: Nat, +h: Nat, +s: Game.Rot) -> Bool:
  Bool.not(D.edge(w, h, e, s)) || joins(ks, t, a, beyond(e, s), k)

def seat_joins(+ks: +List<K.K>, +g: G.Frame, +a: Spot, +e: G.Cell, +w: Nat, +h: Nat) -> Bool:
  joins(ks, G.turn_of(g), a, here(e), G.number_of(G.cells_of(g), e)) && ((joins_out(ks, G.turn_of(g), a, e, G.number_of(G.cells_of(g), e), w, h, Game.East{}) && joins_out(ks, G.turn_of(g), a, e, G.number_of(G.cells_of(g), e), w, h, Game.North{})) &&
    (joins_out(ks, G.turn_of(g), a, e, G.number_of(G.cells_of(g), e), w, h, Game.West{}) && joins_out(ks, G.turn_of(g), a, e, G.number_of(G.cells_of(g), e), w, h, Game.South{})))

def all_join(ps: +List<G.Seat>, +ks: +List<K.K>, +g: G.Frame, +a: Spot, +w: Nat, +h: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      (Bool.not(Nat.is_eq(G.size_of(p), 1n)) || seat_joins(ks, g, a, G.at_of(p), w, h)) && all_join(r, ks, g, a, w, h)

def any_port(+ps: +List<K.Port>) -> Bool:
  K.has_port(ps, K.Shut{}) && (K.has_port(ps, K.Way{}) && (K.has_port(ps, K.In{K.Coal{}}) && K.has_port(ps, K.In{K.Sand{}})))

# s: the side of the print.
def port_fine(+ps: +List<K.Port>, +w: Nat, +h: Nat, +c: G.Cell, +s: Game.Rot) -> Bool:
  K.has_port(ps, K.Shut{}) && (Bool.not(D.edge(w, h, c, s)) || any_port(ps))

def cell_fine(m: K.Mask, +g: G.Frame, +c: G.Cell, +w: Nat, +h: Nat) -> Bool:
  match m:
    case K.Mask{+ks, +e, +n, +a, +s}:
      +u = {G.turn_of(g) : G.Turn}
      (K.sub(plain(), ks) && all_join(G.seats_of(g), ks, g, here(c), w, h)) && ((port_fine(e, w, h, c, G.un(u, Game.East{})) && port_fine(n, w, h, c, G.un(u, Game.North{}))) && (port_fine(a, w, h, c, G.un(u, Game.West{})) && port_fine(s, w, h, c, G.un(u, Game.South{}))))

def cells_fine(ms: +List<K.Mask>, cs: +List<G.Cell>, +g: G.Frame, +w: Nat, +h: Nat) -> Bool:
  match ms cs:
    case Nil{} Nil{}:
      True{}
    case Con{+m, r} Con{+c, q}:
      cell_fine(m, g, c, w, h) && cells_fine(r, q, g, w, h)
    case _ _:
      False{}

def board_ok(t: N.Ten) -> M.Yes(cells_fine(full(t), G.cells_of(N.frame(t)), N.frame(t), 1n+N.wide(t), 1n+N.high(t))):
  match t:
    case N.ASwap{}:
      {==}
    case N.BSwap{}:
      {==}
    case N.CSwap{}:
      {==}
    case N.BSpin{}:
      {==}
    case N.ASpin{}:
      {==}
    case N.ASame{}:
      {==}
    case N.BSame{}:
      {==}
    case N.CSame{}:
      {==}
    case N.BFlip{}:
      {==}
    case N.AFlip{}:
      {==}

# ---- Blocks that are no bridge ----

def has_load(r: Game.Rot) -> M.Yes(K.has(plain(), K.Load{r})):
  match r:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def has_belt(r: Game.Rot) -> M.Yes(K.has(plain(), K.Belt{r})):
  match r:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def has_arm(r: Game.Rot) -> M.Yes(K.has(plain(), K.Arm{r})):
  match r:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def has_tray(b: Bool, +r: Game.Rot) -> M.Yes(K.has(plain(), W.tray_if(b, r))):
  match b:
    case True{}:
      has_load(r)
    case False{}:
      {==}

def has_sort(a: Bool, b: Bool, c: Bool) -> M.Yes(K.has(plain(), K.Sort{a, b, c})):
  match a b c:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

def has_unl(i: Maybe<&2, M.Item>) -> M.Yes(K.has(plain(), K.Unl{H.lets(i, M.Coal{}), H.lets(i, M.Sand{}), H.lets(i, M.Silicon{})})):
  match i:
    case None{}:
      {==}
    case Some{M.Coal{}}:
      {==}
    case Some{M.Sand{}}:
      {==}
    case Some{M.Silicon{}}:
      {==}

# ---- Bridges ----

def not_yes(b: Bool, -c: Bool, +y: M.Yes(b), +h: M.Yes(Bool.not(b) || c)) -> M.Yes(c):
  match b:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.Yes(c), M.clash(y))

def link_in(+ks: +List<K.K>, +g: G.Frame, +lx: Nat, +ly: Nat, +a: Spot, +b: Spot, +k: Nat, +st: M.Yes(straight(px(lx, a), py(ly, a), px(lx, b), py(ly, b))), +h: M.Yes(joins(ks, G.turn_of(g), a, b, k))) -> M.Yes(K.has(ks, K.Link{k, G.tn(G.turn_of(g), B.link_dir(px(lx, a), py(ly, a), px(lx, b), py(ly, b)))})):
  %Equal.sym(Game.Rot, B.link_dir(px(lx, a), py(ly, a), px(lx, b), py(ly, b)), B.link_dir(px(0n, a), py(0n, a), px(0n, b), py(0n, b)), dir_low(lx, ly, a, b)) : M.Yes(K.has(ks, K.Link{k, G.tn(G.turn_of(g), _)}))
  not_yes(straight(px(0n, a), py(0n, a), px(0n, b), py(0n, b)), K.has(ks, K.Link{k, G.tn(G.turn_of(g), B.link_dir(px(0n, a), py(0n, a), px(0n, b), py(0n, b)))}), (%straight_low(lx, ly, a, b) : M.Yes(_)
    st), h)

def join_at(ps: +List<G.Seat>, +p: G.Seat, +ks: +List<K.K>, +g: G.Frame, +a: Spot, +w: Nat, +h: Nat, m: S.SeatIn(ps, p), +one: {G.size_of(p) == 1n : Nat}, +y: M.Yes(all_join(ps, ks, g, a, w, h))) -> M.Yes(seat_joins(ks, g, a, G.at_of(p), w, h)):
  match ps m:
    case Nil{} m:
      Empty.absurd(M.Yes(seat_joins(ks, g, a, G.at_of(p), w, h)), m)
    case Con{+q, +r} Inl{+e}:
      +z = {M.left(Bool.not(Nat.is_eq(G.size_of(q), 1n)) || seat_joins(ks, g, a, G.at_of(q), w, h), all_join(r, ks, g, a, w, h), y) : M.Yes(Bool.not(Nat.is_eq(G.size_of(q), 1n)) || seat_joins(ks, g, a, G.at_of(q), w, h))}
      +z1 = {(%e : M.Yes(Bool.not(Nat.is_eq(G.size_of(_), 1n)) || seat_joins(ks, g, a, G.at_of(_), w, h))
        z) : M.Yes(Bool.not(Nat.is_eq(G.size_of(p), 1n)) || seat_joins(ks, g, a, G.at_of(p), w, h))}
      (%one : M.Yes(Bool.not(Nat.is_eq(_, 1n)) || seat_joins(ks, g, a, G.at_of(p), w, h))
        z1)
    case Con{+q, +r} Inr{n}:
      join_at(r, p, ks, g, a, w, h, n, one, M.right(Bool.not(Nat.is_eq(G.size_of(q), 1n)) || seat_joins(ks, g, a, G.at_of(q), w, h), all_join(r, ks, g, a, w, h), y))

def out_pick(s: Game.Rot, +ks: +List<K.K>, +t: G.Turn, +a: Spot, +e: G.Cell, +k: Nat, +w: Nat, +h: Nat, +y: M.Yes((joins_out(ks, t, a, e, k, w, h, Game.East{}) && joins_out(ks, t, a, e, k, w, h, Game.North{})) && (joins_out(ks, t, a, e, k, w, h, Game.West{}) && joins_out(ks, t, a, e, k, w, h, Game.South{})))) -> M.Yes(joins_out(ks, t, a, e, k, w, h, s)):
  match s:
    case Game.East{}:
      M.left(joins_out(ks, t, a, e, k, w, h, Game.East{}), joins_out(ks, t, a, e, k, w, h, Game.North{}), M.left(joins_out(ks, t, a, e, k, w, h, Game.East{}) && joins_out(ks, t, a, e, k, w, h, Game.North{}), joins_out(ks, t, a, e, k, w, h, Game.West{}) && joins_out(ks, t, a, e, k, w, h, Game.South{}), y))
    case Game.North{}:
      M.right(joins_out(ks, t, a, e, k, w, h, Game.East{}), joins_out(ks, t, a, e, k, w, h, Game.North{}), M.left(joins_out(ks, t, a, e, k, w, h, Game.East{}) && joins_out(ks, t, a, e, k, w, h, Game.North{}), joins_out(ks, t, a, e, k, w, h, Game.West{}) && joins_out(ks, t, a, e, k, w, h, Game.South{}), y))
    case Game.West{}:
      M.left(joins_out(ks, t, a, e, k, w, h, Game.West{}), joins_out(ks, t, a, e, k, w, h, Game.South{}), M.right(joins_out(ks, t, a, e, k, w, h, Game.East{}) && joins_out(ks, t, a, e, k, w, h, Game.North{}), joins_out(ks, t, a, e, k, w, h, Game.West{}) && joins_out(ks, t, a, e, k, w, h, Game.South{}), y))
    case Game.South{}:
      M.right(joins_out(ks, t, a, e, k, w, h, Game.West{}), joins_out(ks, t, a, e, k, w, h, Game.South{}), M.right(joins_out(ks, t, a, e, k, w, h, Game.East{}) && joins_out(ks, t, a, e, k, w, h, Game.North{}), joins_out(ks, t, a, e, k, w, h, Game.West{}) && joins_out(ks, t, a, e, k, w, h, Game.South{}), y))

# The bridge stands at a cell a; the link leads to u, at the place tx, ty.
def Aim(+v: E.Env, +ks: +List<K.K>, +a: Spot, +k: Nat, +tx: Nat, +ty: Nat) -> Data:
  M.Yes(K.has(ks, K.Link{W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(List.get(&2, B.Tile, E.site(v), k), Nat.is_lt(k, E.own(v)))), G.tn(G.turn_of(E.frame(v)), B.link_dir(px(E.left(v), a), py(E.low(v), a), tx, ty))}))

def span_one(b: B.Block, +h: M.Yes(C.is_span(b)), +s: Nat, +e: {B.size(b) == s : Nat}) -> {s == 1n : Nat}:
  Equal.trans(Nat, s, B.size(b), 1n, Equal.sym(Nat, B.size(b), s, e), X.span_size(b, h))

def spot_here(c: G.Cell, +lx: Nat, +ly: Nat) -> M.Both({G.sx(lx, c) == px(lx, here(c)) : Nat}, {G.sy(ly, c) == py(ly, here(c)) : Nat}):
  match c:
    case G.Cell{i, j}:
      ({==}, {==})

def tile_x(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      x

def tile_y(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      y

def aim_to(+v: E.Env, +ks: +List<K.K>, +a: Spot, +b: Spot, +k: Nat, +no: Nat, +tx: Nat, +ty: Nat, +ex: {tx == px(E.left(v), b) : Nat}, +ey: {ty == py(E.low(v), b) : Nat}, +en: {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(List.get(&2, B.Tile, E.site(v), k), Nat.is_lt(k, E.own(v)))) == no : Nat},
    +st: M.Yes(straight(px(E.left(v), a), py(E.low(v), a), tx, ty)), +j: M.Yes(joins(ks, G.turn_of(E.frame(v)), a, b, no))) -> Aim(v, ks, a, k, tx, ty):
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +g = {E.frame(v) : G.Frame}
  %Equal.sym(Nat, W.no_of(G.cells_of(g), lx, ly, W.spot_of(List.get(&2, B.Tile, E.site(v), k), Nat.is_lt(k, E.own(v)))), no, en) : M.Yes(K.has(ks, K.Link{_, G.tn(G.turn_of(g), B.link_dir(px(lx, a), py(ly, a), tx, ty))}))
  %Equal.sym(Nat, tx, px(lx, b), ex) : M.Yes(K.has(ks, K.Link{no, G.tn(G.turn_of(g), B.link_dir(px(lx, a), py(ly, a), _, ty))}))
  %Equal.sym(Nat, ty, py(ly, b), ey) : M.Yes(K.has(ks, K.Link{no, G.tn(G.turn_of(g), B.link_dir(px(lx, a), py(ly, a), px(lx, b), _))}))
  link_in(ks, g, lx, ly, a, b, no, (%ex : M.Yes(straight(px(lx, a), py(ly, a), _, py(ly, b)))
    (%ey : M.Yes(straight(px(lx, a), py(ly, a), tx, _))
      st)), j)

def sits_x(+c: G.Cell, +lx: Nat, +ly: Nat, +qb: B.Block, +tx: Nat, +ty: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, s: T.Sits(B.Tile{qb, tx, ty, qr, qi, qt, ql}, lx, ly, c)) -> M.Both({tx == px(lx, here(c)) : Nat}, {ty == py(ly, here(c)) : Nat}):
  match c:
    case G.Cell{i, j}:
      s

def aim_sit(+v: E.Env, +ks: +List<K.K>, +a: Spot, +w: Nat, +h: Nat, +k: Nat, +qb: B.Block, +tx: Nat, +ty: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +s: Nat, +p: G.Seat, +se: E.Seated(v, k, B.Tile{qb, tx, ty, qr, qi, qt, ql}, s, p), +sp: M.Yes(C.is_span(qb)), +st: M.Yes(straight(px(E.left(v), a), py(E.low(v), a), tx, ty)),
    +al: M.Yes(all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h))) -> Aim(v, ks, a, k, tx, ty):
  +u = {B.Tile{qb, tx, ty, qr, qi, qt, ql} : B.Tile}
  +g = {E.frame(v) : G.Frame}
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +e = {G.at_of(p) : G.Cell}
  +no = {G.number_of(G.cells_of(g), e) : Nat}
  +si = {E.s_sits(v, k, u, s, p, se) : T.Sits(u, lx, ly, e)}
  +xy = {sits_x(e, lx, ly, qb, tx, ty, qr, qi, qt, ql, si) : M.Both({tx == px(lx, here(e)) : Nat}, {ty == py(ly, here(e)) : Nat})}
  +sj = {join_at(G.seats_of(g), p, ks, g, a, w, h, E.s_in(v, k, u, s, p, se), span_one(qb, sp, G.size_of(p), E.s_size(v, k, u, s, p, se)), al) : M.Yes(seat_joins(ks, g, a, e, w, h))}
  aim_to(v, ks, a, here(e), k, no, tx, ty, X.fst({tx == px(lx, here(e)) : Nat}, {ty == py(ly, here(e)) : Nat}, xy), X.snd({tx == px(lx, here(e)) : Nat}, {ty == py(ly, here(e)) : Nat}, xy),
    (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), k), Some{u}, E.s_at(v, k, u, s, p, se)) : {W.no_of(G.cells_of(g), lx, ly, W.spot_of(_, Nat.is_lt(k, E.own(v)))) == no : Nat}
      %Equal.sym(Bool, Nat.is_lt(k, E.own(v)), True{}, E.s_lt(v, k, u, s, p, se)) : {W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{u}, _)) == no : Nat}
      Equal.trans(Nat, W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{u}, True{})), T.num_of(u, g, lx, ly), no, T.spot_num(u, g, lx, ly), T.num_sits(u, g, lx, ly, e, si))), st,
    M.left(joins(ks, G.turn_of(g), a, here(e), no), (joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.East{}) && joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.North{})) && (joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.West{}) && joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.South{})), sj))

# The bridge outside the port at x, y of the cell e.
def far_x(s: Game.Rot, +b: B.Block, +x: Nat, +y: Nat, +lx: Nat, +i: Nat, +j: Nat, +ex: {4n+x == Nat.add(3n+lx, i) : Nat}) -> {tile_x(C.far_tile(b, x, y, s)) == px(lx, beyond(G.Cell{i, j}, s)) : Nat}:
  match s:
    case Game.East{}:
      Equal.cong(Nat, Nat, z => 2n+z, 4n+x, Nat.add(3n+lx, i), ex)
    case Game.North{}:
      ex
    case Game.West{}:
      Equal.cong(Nat, Nat, z => 1n+z, 1n+x, Nat.add(lx, i), D.down(x, Nat.add(lx, i), ex))
    case Game.South{}:
      ex

def far_y(s: Game.Rot, +b: B.Block, +x: Nat, +y: Nat, +ly: Nat, +i: Nat, +j: Nat, +ey: {4n+y == Nat.add(3n+ly, j) : Nat}) -> {tile_y(C.far_tile(b, x, y, s)) == py(ly, beyond(G.Cell{i, j}, s)) : Nat}:
  match s:
    case Game.East{}:
      ey
    case Game.North{}:
      Equal.cong(Nat, Nat, z => 2n+z, 4n+y, Nat.add(3n+ly, j), ey)
    case Game.West{}:
      ey
    case Game.South{}:
      Equal.cong(Nat, Nat, z => 1n+z, 1n+y, Nat.add(ly, j), D.down(y, Nat.add(ly, j), ey))

# A block of one tile over the port stands there.
def over_one(u: B.Tile, +lx: Nat, +ly: Nat, +c: G.Cell, +x: Nat, +y: Nat, +s: T.Sits(u, lx, ly, c), +one: {B.size(B.block_of(u)) == 1n : Nat}, +o: M.Yes(C.over_link(u, C.port_cell(x, y)))) -> M.Both({4n+x == G.sx(lx, c) : Nat}, {4n+y == G.sy(ly, c) : Nat}):
  +g = {(%one : M.Yes(M.inside(4n+x, G.sx(lx, c), _) && M.inside(4n+y, G.sy(ly, c), _))
    EN.covers_at(u, lx, ly, c, x, y, s, o)) : M.Yes(M.inside(4n+x, G.sx(lx, c), 1n) && M.inside(4n+y, G.sy(ly, c), 1n))}
  (D.one_in(G.sx(lx, c), 4n+x, M.left(M.inside(4n+x, G.sx(lx, c), 1n), M.inside(4n+y, G.sy(ly, c), 1n), g)), D.one_in(G.sy(ly, c), 4n+y, M.right(M.inside(4n+x, G.sx(lx, c), 1n), M.inside(4n+y, G.sy(ly, c), 1n), g)))

def aim_far(e: G.Cell, +v: E.Env, +ks: +List<K.K>, +a: Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +k: Nat, +no: Nat, +qb: B.Block, +tx: Nat, +ty: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +eq: {C.far_tile(b, x, y, s) == B.Tile{qb, tx, ty, qr, qi, qt, ql} : B.Tile},
    +at: M.Both({4n+x == G.sx(E.left(v), e) : Nat}, {4n+y == G.sy(E.low(v), e) : Nat}), +eye: M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), x, y, s)), +en: {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(List.get(&2, B.Tile, E.site(v), k), Nat.is_lt(k, E.own(v)))) == no : Nat},
    +st: M.Yes(straight(px(E.left(v), a), py(E.low(v), a), tx, ty)), +j: M.Yes(joins_out(ks, G.turn_of(E.frame(v)), a, e, no, w, h, s))) -> Aim(v, ks, a, k, tx, ty):
  match e:
    case G.Cell{+i, +f}:
      +lx = {E.left(v) : Nat}
      +ly = {E.low(v) : Nat}
      +ex = {X.fst({4n+x == Nat.add(3n+lx, i) : Nat}, {4n+y == Nat.add(3n+ly, f) : Nat}, at) : {4n+x == Nat.add(3n+lx, i) : Nat}}
      +ey = {X.snd({4n+x == Nat.add(3n+lx, i) : Nat}, {4n+y == Nat.add(3n+ly, f) : Nat}, at) : {4n+y == Nat.add(3n+ly, f) : Nat}}
      +c = {G.Cell{i, f} : G.Cell}
      aim_to(v, ks, a, beyond(c, s), k, no, tx, ty, (%eq : {tile_x(_) == px(lx, beyond(c, s)) : Nat}
        far_x(s, b, x, y, lx, i, f, ex)), (%eq : {tile_y(_) == py(ly, beyond(c, s)) : Nat}
        far_y(s, b, x, y, ly, i, f, ey)), en, st, not_yes(D.edge(w, h, c, s), joins(ks, G.turn_of(E.frame(v)), a, beyond(c, s), no), D.edge_of(s, w, h, lx, ly, i, f, x, y, ex, ey, (%bx : M.Yes(B.looks_out(_, x, y, s))
          eye)), j))

def aim_out(+v: E.Env, +ks: +List<K.K>, +a: Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +k: Nat, +qb: B.Block, +tx: Nat, +ty: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +ou: X.Outer(v, k, B.Tile{qb, tx, ty, qr, qi, qt, ql}, b, x, y, s, l, u, z, q),
    +st: M.Yes(straight(px(E.left(v), a), py(E.low(v), a), tx, ty)), +al: M.Yes(all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h))) -> Aim(v, ks, a, k, tx, ty):
  +t = {B.Tile{qb, tx, ty, qr, qi, qt, ql} : B.Tile}
  +g = {E.frame(v) : G.Frame}
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +e = {G.at_of(q) : G.Cell}
  +no = {G.number_of(G.cells_of(g), e) : Nat}
  +se = {X.o_seat(v, k, t, b, x, y, s, l, u, z, q, ou) : E.Seated(v, l, u, z, q)}
  +si = {E.s_sits(v, l, u, z, q, se) : T.Sits(u, lx, ly, e)}
  +su = {X.o_span(v, k, t, b, x, y, s, l, u, z, q, ou) : M.Yes(C.is_span(B.block_of(u)))}
  +eq = {X.o_is(v, k, t, b, x, y, s, l, u, z, q, ou) : {C.far_tile(b, x, y, s) == t : B.Tile}}
  +sj = {join_at(G.seats_of(g), q, ks, g, a, w, h, E.s_in(v, l, u, z, q, se), span_one(B.block_of(u), su, G.size_of(q), E.s_size(v, l, u, z, q, se)), al) : M.Yes(seat_joins(ks, g, a, e, w, h))}
  +n0 = {(%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), k), Some{t}, X.o_at(v, k, t, b, x, y, s, l, u, z, q, ou)) : {W.no_of(G.cells_of(g), lx, ly, W.spot_of(_, Nat.is_lt(k, E.own(v)))) == no : Nat}
    %Equal.sym(Bool, Nat.is_lt(k, E.own(v)), False{}, X.o_lt(v, k, t, b, x, y, s, l, u, z, q, ou)) : {W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{t}, _)) == no : Nat}
    %eq : {W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{_}, False{})) == no : Nat}
    %Equal.sym(Game.Link, W.spot_of(Some{C.far_tile(b, x, y, s)}, False{}), C.port_cell(x, y), Y.far_spot(b, C.spot_out(x, y, s, C.G2{}), B.back(s), C.port_cell(x, y))) : {W.no_of(G.cells_of(g), lx, ly, _) == no : Nat}
    Equal.trans(Nat, W.no_of(G.cells_of(g), lx, ly, C.port_cell(x, y)), T.num_of(u, g, lx, ly), no, X.o_goal(v, k, t, b, x, y, s, l, u, z, q, ou), T.num_sits(u, g, lx, ly, e, si))) :
      {W.no_of(G.cells_of(g), lx, ly, W.spot_of(List.get(&2, B.Tile, E.site(v), k), Nat.is_lt(k, E.own(v)))) == no : Nat}}
  aim_far(e, v, ks, a, w, h, bx, k, no, qb, tx, ty, qr, qi, qt, ql, b, x, y, s, eq, over_one(u, lx, ly, e, x, y, si, X.span_size(B.block_of(u), su), X.o_over(v, k, t, b, x, y, s, l, u, z, q, ou)), X.o_eye(v, k, t, b, x, y, s, l, u, z, q, ou), n0, st,
    out_pick(s, ks, G.turn_of(g), a, e, no, w, h, M.right(joins(ks, G.turn_of(g), a, here(e), no), (joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.East{}) && joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.North{})) && (joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.West{}) && joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.South{})), sj)))

def no_span_oven(b: B.Block, +s: M.Yes(C.is_span(b)), +o: {W.is_oven(b) == True{} : Bool}) -> Empty:
  match b:
    case B.Smelter{}:
      M.clash(s)
    case B.Node{}:
      M.clash(s)
    case B.Conveyor{}:
      M.clash(s)
    case B.Titanium{}:
      M.clash(s)
    case B.Armored{}:
      M.clash(s)
    case B.Plastanium{}:
      M.clash(s)
    case B.Junction{}:
      M.clash(s)
    case B.Bridge{}:
      M.clash(o)
    case B.Phase{}:
      M.clash(o)
    case B.Sorter{}:
      M.clash(s)
    case B.Inverted{}:
      M.clash(s)
    case B.Router{}:
      M.clash(s)
    case B.Distributor{}:
      M.clash(s)
    case B.Overflow{}:
      M.clash(s)
    case B.Underflow{}:
      M.clash(s)
    case B.Unloader{}:
      M.clash(s)
    case B.Driver{}:
      M.clash(s)
    case B.Void{}:
      M.clash(s)

def no_span_void(b: B.Block, +s: M.Yes(C.is_span(b))) -> {C.is_void(b) == False{} : Bool}:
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
      Empty.absurd({C.is_void(B.Void{}) == False{} : Bool}, M.clash(s))

def aim_found(+v: E.Env, +ks: +List<K.K>, +a: Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +k: Nat, +qb: B.Block, +tx: Nat, +ty: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +sp: M.Yes(C.is_span(qb)),
    +st: M.Yes(straight(px(E.left(v), a), py(E.low(v), a), tx, ty)), +al: M.Yes(all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h)), wh: X.Spot, go: X.Good(v, k, B.Tile{qb, tx, ty, qr, qi, qt, ql}, wh)) -> Aim(v, ks, a, k, tx, ty):
  match wh:
    case X.Sit{+s, +p}:
      aim_sit(v, ks, a, w, h, k, qb, tx, ty, qr, qi, qt, ql, s, p, go, sp, st, al)
    case X.Oven{+q, +c}:
      Empty.absurd(Aim(v, ks, a, k, tx, ty), no_span_oven(qb, sp, F.f_is(v, k, B.Tile{qb, tx, ty, qr, qi, qt, ql}, q, c, go)))
    case X.Out{+b, +x, +y, +s, +l, +u, +z, +q}:
      aim_out(v, ks, a, w, h, bx, k, qb, tx, ty, qr, qi, qt, ql, b, x, y, s, l, u, z, q, go, st, al)

def aim_open(+v: E.Env, +ks: +List<K.K>, +a: Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +k: Nat, +qb: B.Block, +tx: Nat, +ty: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +sp: M.Yes(C.is_span(qb)),
    +st: M.Yes(straight(px(E.left(v), a), py(E.low(v), a), tx, ty)), +al: M.Yes(all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h)), f: Z.Found(v, k, B.Tile{qb, tx, ty, qr, qi, qt, ql})) -> Aim(v, ks, a, k, tx, ty):
  (wh, go) = f
  aim_found(v, ks, a, w, h, bx, k, qb, tx, ty, qr, qi, qt, ql, sp, st, al, wh, go)

def same_kind(a: B.Block, b: B.Block, +h: M.Yes(B.same_span(a, b))) -> M.Yes(C.is_span(b)):
  match a b:
    case B.Bridge{} B.Bridge{}:
      {==}
    case B.Phase{} B.Phase{}:
      {==}
    case B.Smelter{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Node{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Conveyor{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Titanium{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Armored{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Plastanium{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Junction{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Sorter{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Inverted{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Router{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Distributor{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Overflow{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Underflow{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Unloader{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Driver{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Void{} q:
      Empty.absurd(M.Yes(C.is_span(q)), M.clash(h))
    case B.Bridge{} B.Smelter{}:
      Empty.absurd(M.Yes(C.is_span(B.Smelter{})), M.clash(h))
    case B.Bridge{} B.Node{}:
      Empty.absurd(M.Yes(C.is_span(B.Node{})), M.clash(h))
    case B.Bridge{} B.Conveyor{}:
      Empty.absurd(M.Yes(C.is_span(B.Conveyor{})), M.clash(h))
    case B.Bridge{} B.Titanium{}:
      Empty.absurd(M.Yes(C.is_span(B.Titanium{})), M.clash(h))
    case B.Bridge{} B.Armored{}:
      Empty.absurd(M.Yes(C.is_span(B.Armored{})), M.clash(h))
    case B.Bridge{} B.Plastanium{}:
      Empty.absurd(M.Yes(C.is_span(B.Plastanium{})), M.clash(h))
    case B.Bridge{} B.Junction{}:
      Empty.absurd(M.Yes(C.is_span(B.Junction{})), M.clash(h))
    case B.Bridge{} B.Phase{}:
      Empty.absurd(M.Yes(C.is_span(B.Phase{})), M.clash(h))
    case B.Bridge{} B.Sorter{}:
      Empty.absurd(M.Yes(C.is_span(B.Sorter{})), M.clash(h))
    case B.Bridge{} B.Inverted{}:
      Empty.absurd(M.Yes(C.is_span(B.Inverted{})), M.clash(h))
    case B.Bridge{} B.Router{}:
      Empty.absurd(M.Yes(C.is_span(B.Router{})), M.clash(h))
    case B.Bridge{} B.Distributor{}:
      Empty.absurd(M.Yes(C.is_span(B.Distributor{})), M.clash(h))
    case B.Bridge{} B.Overflow{}:
      Empty.absurd(M.Yes(C.is_span(B.Overflow{})), M.clash(h))
    case B.Bridge{} B.Underflow{}:
      Empty.absurd(M.Yes(C.is_span(B.Underflow{})), M.clash(h))
    case B.Bridge{} B.Unloader{}:
      Empty.absurd(M.Yes(C.is_span(B.Unloader{})), M.clash(h))
    case B.Bridge{} B.Driver{}:
      Empty.absurd(M.Yes(C.is_span(B.Driver{})), M.clash(h))
    case B.Bridge{} B.Void{}:
      Empty.absurd(M.Yes(C.is_span(B.Void{})), M.clash(h))
    case B.Phase{} B.Smelter{}:
      Empty.absurd(M.Yes(C.is_span(B.Smelter{})), M.clash(h))
    case B.Phase{} B.Node{}:
      Empty.absurd(M.Yes(C.is_span(B.Node{})), M.clash(h))
    case B.Phase{} B.Conveyor{}:
      Empty.absurd(M.Yes(C.is_span(B.Conveyor{})), M.clash(h))
    case B.Phase{} B.Titanium{}:
      Empty.absurd(M.Yes(C.is_span(B.Titanium{})), M.clash(h))
    case B.Phase{} B.Armored{}:
      Empty.absurd(M.Yes(C.is_span(B.Armored{})), M.clash(h))
    case B.Phase{} B.Plastanium{}:
      Empty.absurd(M.Yes(C.is_span(B.Plastanium{})), M.clash(h))
    case B.Phase{} B.Junction{}:
      Empty.absurd(M.Yes(C.is_span(B.Junction{})), M.clash(h))
    case B.Phase{} B.Bridge{}:
      Empty.absurd(M.Yes(C.is_span(B.Bridge{})), M.clash(h))
    case B.Phase{} B.Sorter{}:
      Empty.absurd(M.Yes(C.is_span(B.Sorter{})), M.clash(h))
    case B.Phase{} B.Inverted{}:
      Empty.absurd(M.Yes(C.is_span(B.Inverted{})), M.clash(h))
    case B.Phase{} B.Router{}:
      Empty.absurd(M.Yes(C.is_span(B.Router{})), M.clash(h))
    case B.Phase{} B.Distributor{}:
      Empty.absurd(M.Yes(C.is_span(B.Distributor{})), M.clash(h))
    case B.Phase{} B.Overflow{}:
      Empty.absurd(M.Yes(C.is_span(B.Overflow{})), M.clash(h))
    case B.Phase{} B.Underflow{}:
      Empty.absurd(M.Yes(C.is_span(B.Underflow{})), M.clash(h))
    case B.Phase{} B.Unloader{}:
      Empty.absurd(M.Yes(C.is_span(B.Unloader{})), M.clash(h))
    case B.Phase{} B.Driver{}:
      Empty.absurd(M.Yes(C.is_span(B.Driver{})), M.clash(h))
    case B.Phase{} B.Void{}:
      Empty.absurd(M.Yes(C.is_span(B.Void{})), M.clash(h))

# ---- The kind of a bridge ----

def way_kind(c: Bool, +v: E.Env, +ks: +List<K.K>, +a: Spot, +k: Nat, +tx: Nat, +ty: Nat, +pl: M.Yes(K.sub(plain(), ks)), f: M.Yes(c) -> Aim(v, ks, a, k, tx, ty)) ->
    M.Yes(K.has(ks, W.link_kind(B.way_or(c, B.Way{k, B.link_dir(px(E.left(v), a), py(E.low(v), a), tx, ty)}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))):
  match c:
    case True{}:
      f({==})
    case False{}:
      V.sub_has(plain(), ks, K.End{}, pl, {==})

def aim_of(+v: E.Env, +ks: +List<K.K>, +a: Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Z.Laid(v), +b: B.Block, +gx: Nat, +gy: Nat, +k: Nat, +qb: B.Block, +tx: Nat, +ty: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +at: C.At(E.site(v), k, B.Tile{qb, tx, ty, qr, qi, qt, ql}), +al: M.Yes(all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h)),
    +r1: Bool, +r2: Bool, +c: M.Yes(B.same_span(b, qb) && (Nat.is_eq(tx, gx) && (Nat.is_eq(ty, gy) && (straight(px(E.left(v), a), py(E.low(v), a), gx, gy) && (r1 && r2)))))) -> Aim(v, ks, a, k, gx, gy):
  +ax = {px(E.left(v), a) : Nat}
  +ay = {py(E.low(v), a) : Nat}
  +l1 = {B.same_span(b, qb) : Bool}
  +l2 = {Nat.is_eq(tx, gx) : Bool}
  +l3 = {Nat.is_eq(ty, gy) : Bool}
  +l4 = {straight(ax, ay, gx, gy) : Bool}
  +m1 = {M.right(l1, l2 && (l3 && (l4 && (r1 && r2))), c) : M.Yes(l2 && (l3 && (l4 && (r1 && r2))))}
  +m2 = {M.right(l2, l3 && (l4 && (r1 && r2)), m1) : M.Yes(l3 && (l4 && (r1 && r2)))}
  +ex = {C.nat_true(tx, gx, M.left(l2, l3 && (l4 && (r1 && r2)), m1)) : {tx == gx : Nat}}
  +ey = {C.nat_true(ty, gy, M.left(l3, l4 && (r1 && r2), m2)) : {ty == gy : Nat}}
  +sp = {same_kind(b, qb, M.left(l1, l2 && (l3 && (l4 && (r1 && r2))), c)) : M.Yes(C.is_span(qb))}
  %ex : Aim(v, ks, a, k, _, gy)
  %ey : Aim(v, ks, a, k, tx, _)
  aim_open(v, ks, a, w, h, bx, k, qb, tx, ty, qr, qi, qt, ql, sp, (%Equal.sym(Nat, tx, gx, ex) : M.Yes(straight(ax, ay, _, ty))
    (%Equal.sym(Nat, ty, gy, ey) : M.Yes(straight(ax, ay, gx, _))
      M.left(l4, r1 && r2, M.right(l3, l4 && (r1 && r2), m2)))), al, Z.place(v, la, k, B.Tile{qb, tx, ty, qr, qi, qt, ql}, at, C.or_r(Nat.is_lt(k, E.own(v)), C.span_at(List.get(&2, B.Tile, E.site(v), k)), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), k), Some{B.Tile{qb, tx, ty, qr, qi, qt, ql}}, at) : M.Yes(C.span_at(_))
        sp)), no_span_void(qb, sp)))

def hit_kind(m: Maybe<&2, B.Spot>, +v: E.Env, +ks: +List<K.K>, +a: Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Z.Laid(v), +pl: M.Yes(K.sub(plain(), ks)), +al: M.Yes(all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h)), +b: B.Block, +gx: Nat, +gy: Nat, fo: PF.Found(E.site(v), m, gx, gy)) ->
    M.Yes(K.has(ks, W.link_kind(B.link_hit(m, b, px(E.left(v), a), py(E.low(v), a), gx, gy), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))):
  match m:
    case None{}:
      V.sub_has(plain(), ks, K.End{}, pl, {==})
    case Some{B.Spot{+k, B.Tile{+qb, +tx, +ty, +qr, +qi, +qt, +ql}}}:
      (+at, cv) = fo
      +ax = {px(E.left(v), a) : Nat}
      +ay = {py(E.low(v), a) : Nat}
      +r1 = {Nat.is_le(B.dist(ax, gx), B.reach(b)) : Bool}
      +r2 = {Nat.is_le(B.dist(ay, gy), B.reach(b)) && Bool.not(B.points_at(qt, ax, ay)) : Bool}
      way_kind(B.same_span(b, qb) && (Nat.is_eq(tx, gx) && (Nat.is_eq(ty, gy) && (straight(ax, ay, gx, gy) && (r1 && r2)))), v, ks, a, k, gx, gy, pl,
        c => aim_of(v, ks, a, w, h, bx, la, b, gx, gy, k, qb, tx, ty, qr, qi, qt, ql, at, al, r1, r2, c))

def bridge_kind(to: Maybe<&2, Game.Link>, +v: E.Env, +ks: +List<K.K>, +a: Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Z.Laid(v), +pl: M.Yes(K.sub(plain(), ks)), +al: M.Yes(all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h)), +b: B.Block, +r: Game.Rot, +i: Maybe<&2, M.Item>, +ls: +List<Game.Link>) ->
    M.Yes(K.has(ks, W.link_kind(B.link_way(E.site(v), B.Tile{b, px(E.left(v), a), py(E.low(v), a), r, i, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))):
  match to:
    case None{}:
      V.sub_has(plain(), ks, K.End{}, pl, {==})
    case Some{Game.Link{+gx, +gy}}:
      hit_kind(B.find(E.site(v), 0n, gx, gy), v, ks, a, w, h, bx, la, pl, al, b, gx, gy, PF.found(E.site(v), 0n, E.site(v), gx, gy, {==}))
