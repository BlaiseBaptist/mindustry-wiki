import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastGive.bend as I
import ./LastPlace.bend as G
import ./LastSeat.bend as S
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# A block of the design on its seat: the tiles that it takes on the strip, and what stands there.

# ---- The view, tile by tile ----

def cell_of(m: Maybe<&2, G.Cell>) -> G.Cell:
  match m:
    case None{}:
      G.Cell{0n, 0n}
    case Some{c}:
      c

def has_cell(m: Maybe<&2, G.Cell>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{c}:
      True{}

def some_cell(+a: G.Cell, +b: G.Cell, e: {Some{a} == Some{b} : Maybe<&2, G.Cell>}) -> {a == b : G.Cell}:
  Equal.cong(Maybe<&2, G.Cell>, G.Cell, cell_of, Some{a}, Some{b}, e)

def no_cell(-a: G.Cell, -Z: Type, e: {None{} == Some{a} : Maybe<&2, G.Cell>}) -> Z:
  S.false_yes(Z, (%e : {has_cell(None{}) == has_cell(_) : Bool}
    {==}))

def look_view(cs: +List<G.Cell>, j: Nat, +c: G.Cell, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +e: {List.get(&2, G.Cell, cs, j) == Some{c} : Maybe<&2, G.Cell>}) ->
    R.Is(W.view(cs, g, lx, ly, ts, n, ins, os), j, W.kind_at(B.find(ts, 0n, G.sx(lx, c), G.sy(ly, c)), g, lx, ly, ts, n)):
  match cs j:
    case Nil{} 0n:
      no_cell(c, R.Is(Nil{}, 0n, W.kind_at(B.find(ts, 0n, G.sx(lx, c), G.sy(ly, c)), g, lx, ly, ts, n)), e)
    case Nil{} 1n+i:
      no_cell(c, R.Is(Nil{}, 1n+i, W.kind_at(B.find(ts, 0n, G.sx(lx, c), G.sy(ly, c)), g, lx, ly, ts, n)), e)
    case Con{+b, r} 0n:
      %some_cell(b, c, e) : R.Is(W.view(b <> r, g, lx, ly, ts, n, ins, os), 0n, W.kind_at(B.find(ts, 0n, G.sx(lx, _), G.sy(ly, _)), g, lx, ly, ts, n))
      {==}
    case Con{b, +r} 1n+i:
      look_view(r, i, c, g, lx, ly, ts, n, ins, os, e)

# ---- Covering, wherever the box stands ----

def in_low(l: Nat, +u: Nat, +i: Nat, +s: Nat) -> {M.inside(Nat.add(3n+l, u), Nat.add(3n+l, i), s) == M.inside(Nat.add(3n, u), Nat.add(3n, i), s) : Bool}:
  match l:
    case 0n:
      {==}
    case 1n+m:
      in_low(m, u, i, s)

def cover_low(+lx: Nat, +ly: Nat, +s: Nat, c: G.Cell, e: G.Cell, h: G.Yes(G.cover_at(0n, 0n, s, c, e))) -> G.Yes(G.cover_at(lx, ly, s, c, e)):
  match c e:
    case G.Cell{+i, +j} G.Cell{+u, +v}:
      %Equal.sym(Bool, M.inside(Nat.add(3n+lx, u), Nat.add(3n+lx, i), s), M.inside(Nat.add(3n, u), Nat.add(3n, i), s), in_low(lx, u, i, s)) : G.Yes(_ && M.inside(Nat.add(3n+ly, v), Nat.add(3n+ly, j), s))
      %Equal.sym(Bool, M.inside(Nat.add(3n+ly, v), Nat.add(3n+ly, j), s), M.inside(Nat.add(3n, v), Nat.add(3n, j), s), in_low(ly, v, j, s)) : G.Yes(M.inside(Nat.add(3n, u), Nat.add(3n, i), s) && _)
      h

# ---- A block that sits at a cell ----

# Its lower left corner is at the cell c.
def Sits(t: B.Tile, +lx: Nat, +ly: Nat, +c: G.Cell) -> Data:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      M.Both({x == G.sx(lx, c) : Nat}, {y == G.sy(ly, c) : Nat})

def sits_over(t: B.Tile, +lx: Nat, +ly: Nat, +s: Nat, +c: G.Cell, +e: G.Cell, h: Sits(t, lx, ly, c), z: {B.size(B.block_of(t)) == s : Nat}, +k: G.Yes(G.cover_at(lx, ly, s, c, e))) -> M.Yes(C.over_link(t, Game.Link{G.sx(lx, e), G.sy(ly, e)})):
  match t:
    case B.Tile{+b, +x, +y, r, i, to, ls}:
      (hx, hy) = h
      %Equal.sym(Nat, x, G.sx(lx, c), hx) : M.Yes(M.inside(G.sx(lx, e), _, B.size(b)) && M.inside(G.sy(ly, e), y, B.size(b)))
      %Equal.sym(Nat, y, G.sy(ly, c), hy) : M.Yes(M.inside(G.sx(lx, e), G.sx(lx, c), B.size(b)) && M.inside(G.sy(ly, e), _, B.size(b)))
      %Equal.sym(Nat, B.size(b), s, z) : M.Yes(M.inside(G.sx(lx, e), G.sx(lx, c), _) && M.inside(G.sy(ly, e), G.sy(ly, c), _))
      k

def find_link(+ts: +List<B.Tile>, +x: Nat, +y: Nat) -> {C.find_at(ts, Game.Link{x, y}, 0n) == B.find(ts, 0n, x, y) : Maybe<&2, B.Spot>}:
  {==}

# Tile number j lies under the block: its kind stands there.
def tile_kind(m: Maybe<&2, G.Cell>, +j: Nat, +t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +s: Nat, +c: G.Cell, +et: C.At(ts, k, t), +ap: M.Yes(B.apart(ts)),
    +h: Sits(t, lx, ly, c), +z: {B.size(B.block_of(t)) == s : Nat}, e: {List.get(&2, G.Cell, G.cells_of(g), j) == m : Maybe<&2, G.Cell>}, y: G.Yes(G.covers_no(m, s, c))) -> R.Is(W.view(G.cells_of(g), g, lx, ly, ts, n, ins, os), j, W.kind(t, k, g, lx, ly, ts, n)):
  match m:
    case None{}:
      S.false_yes(R.Is(W.view(G.cells_of(g), g, lx, ly, ts, n, ins, os), j, W.kind(t, k, g, lx, ly, ts, n)), y)
    case Some{+d}:
      %C.found_at(ts, k, t, Game.Link{G.sx(lx, d), G.sy(ly, d)}, et, sits_over(t, lx, ly, s, c, d, h, z, cover_low(lx, ly, s, c, d, y)), ap) : R.Is(W.view(G.cells_of(g), g, lx, ly, ts, n, ins, os), j, W.kind_at(_, g, lx, ly, ts, n))
      look_view(G.cells_of(g), j, d, g, lx, ly, ts, n, ins, os, e)

def tiles_kind(js: +List<Nat>, +t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +s: Nat, +c: G.Cell, +et: C.At(ts, k, t), +ap: M.Yes(B.apart(ts)),
    +h: Sits(t, lx, ly, c), +z: {B.size(B.block_of(t)) == s : Nat}, +y: G.Yes(G.cover_all(js, G.cells_of(g), s, c))) -> R.Are(js, W.view(G.cells_of(g), g, lx, ly, ts, n, ins, os), W.kind(t, k, g, lx, ly, ts, n)):
  match js:
    case Nil{}:
      Unit{}
    case Con{+j, +r}:
      +a = {G.covers_no(List.get(&2, G.Cell, G.cells_of(g), j), s, c) : Bool}
      (tile_kind(List.get(&2, G.Cell, G.cells_of(g), j), j, t, k, g, lx, ly, ts, n, ins, os, s, c, et, ap, h, z, {==}, S.both_l(a, G.cover_all(r, G.cells_of(g), s, c), y)),
        tiles_kind(r, t, k, g, lx, ly, ts, n, ins, os, s, c, et, ap, h, z, S.both_r(a, G.cover_all(r, G.cells_of(g), s, c), y)))

# ---- What the tables say of one seat ----

def SeatHas(+p: G.Seat, +g: G.Frame, +f: +List<K.Sides>) -> Data:
  M.Both(G.Yes(G.has_no(G.js_of(p), G.number_of(G.cells_of(g), G.at_of(p)))), M.Both(G.Yes(G.cover_all(G.js_of(p), G.cells_of(g), G.size_of(p), G.at_of(p))), G.Yes(G.paths(G.js_of(p), G.js_of(p), f))))

def seat_has(ps: +List<G.Seat>, +p: G.Seat, +g: G.Frame, +f: +List<K.Sides>, w: S.SeatIn(ps, p), +h: G.Yes(G.seats_ok(ps, g, f))) -> SeatHas(p, g, f):
  match ps w:
    case Nil{} w:
      Empty.absurd(SeatHas(p, g, f), w)
    case Con{+q, +r} Inl{e}:
      +a = {G.has_no(G.js_of(q), G.number_of(G.cells_of(g), G.at_of(q))) : Bool}
      +b = {G.cover_all(G.js_of(q), G.cells_of(g), G.size_of(q), G.at_of(q)) : Bool}
      +c = {G.paths(G.js_of(q), G.js_of(q), f) : Bool}
      +u = {S.both_l(a && (b && c), G.seats_ok(r, g, f), h) : G.Yes(a && (b && c))}
      (%e : SeatHas(_, g, f)
        (S.both_l(a, b && c, u), (S.both_l(b, c, S.both_r(a, b && c, u)), S.both_r(b, c, S.both_r(a, b && c, u)))))
    case Con{+q, +r} Inr{v}:
      seat_has(r, p, g, f, v, S.both_r(G.has_no(G.js_of(q), G.number_of(G.cells_of(g), G.at_of(q))) && (G.cover_all(G.js_of(q), G.cells_of(g), G.size_of(q), G.at_of(q)) && G.paths(G.js_of(q), G.js_of(q), f)), G.seats_ok(r, g, f), h))

# All of js are the number a.
def all_num(js: +List<Nat>, +a: Nat) -> Bool:
  match js:
    case Nil{}:
      True{}
    case Con{+j, r}:
      Nat.is_eq(a, j) && all_num(r, a)

def all_num_at(js: +List<Nat>, +a: Nat, +j: Nat, +h: G.Yes(all_num(js, a)), +m: G.Yes(G.has_no(js, j))) -> {a == j : Nat}:
  match js:
    case Nil{}:
      S.false_yes({a == j : Nat}, m)
    case Con{+k, +r}:
      S.either(Nat.is_eq(k, j), G.has_no(r, j), {a == j : Nat}, m, +e => (%S.num_true(k, j, e) : {a == _ : Nat}
        S.num_true(a, k, S.both_l(Nat.is_eq(a, k), all_num(r, a), h))), +e => all_num_at(r, a, j, S.both_r(Nat.is_eq(a, k), all_num(r, a), h), e))

# A seat is one tile, or it is for a block of size 2.
def ones(ps: +List<G.Seat>, +cs: +List<G.Cell>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      (all_num(G.js_of(p), G.number_of(cs, G.at_of(p))) || Nat.is_eq(G.size_of(p), 2n)) && ones(r, cs)

def ones_at(ps: +List<G.Seat>, +p: G.Seat, +cs: +List<G.Cell>, w: S.SeatIn(ps, p), +h: G.Yes(ones(ps, cs))) -> G.Yes(all_num(G.js_of(p), G.number_of(cs, G.at_of(p))) || Nat.is_eq(G.size_of(p), 2n)):
  match ps w:
    case Nil{} w:
      Empty.absurd(G.Yes(all_num(G.js_of(p), G.number_of(cs, G.at_of(p))) || Nat.is_eq(G.size_of(p), 2n)), w)
    case Con{+q, +r} Inl{e}:
      (%e : G.Yes(all_num(G.js_of(_), G.number_of(cs, G.at_of(_))) || Nat.is_eq(G.size_of(_), 2n))
        S.both_l(all_num(G.js_of(q), G.number_of(cs, G.at_of(q))) || Nat.is_eq(G.size_of(q), 2n), ones(r, cs), h))
    case Con{+q, +r} Inr{v}:
      ones_at(r, p, cs, v, S.both_r(all_num(G.js_of(q), G.number_of(cs, G.at_of(q))) || Nat.is_eq(G.size_of(q), 2n), ones(r, cs), h))

# ---- Its number ----

def num_of(t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat) -> Nat:
  match t:
    case B.Tile{b, +x, +y, r, i, to, ls}:
      G.cell_no(G.cells_of(g), lx, ly, x, y, 0n)

def num_low(+cs: +List<G.Cell>, +lx: Nat, +ly: Nat, c: G.Cell) -> {G.cell_no(cs, lx, ly, G.sx(lx, c), G.sy(ly, c), 0n) == G.number_of(cs, c) : Nat}:
  match c:
    case G.Cell{+i, +j}:
      S.no_low(cs, lx, ly, i, j, 0n)

def num_sits(t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat, +c: G.Cell, h: Sits(t, lx, ly, c)) -> {num_of(t, g, lx, ly) == G.number_of(G.cells_of(g), c) : Nat}:
  match t:
    case B.Tile{b, +x, +y, r, i, to, ls}:
      (hx, hy) = h
      %Equal.sym(Nat, x, G.sx(lx, c), hx) : {G.cell_no(G.cells_of(g), lx, ly, _, y, 0n) == G.number_of(G.cells_of(g), c) : Nat}
      %Equal.sym(Nat, y, G.sy(ly, c), hy) : {G.cell_no(G.cells_of(g), lx, ly, G.sx(lx, c), _, 0n) == G.number_of(G.cells_of(g), c) : Nat}
      num_low(G.cells_of(g), lx, ly, c)

def spot_num(t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat) -> {W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{t}, True{})) == num_of(t, g, lx, ly) : Nat}:
  match t:
    case B.Tile{b, +x, +y, r, i, None{}, ls}:
      {==}
    case B.Tile{b, +x, +y, r, i, Some{l}, ls}:
      {==}

# The stop on the strip of a stop at an own block that is no smelter.
def at_own(+t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat, +d: Game.Rot, +n: Nat) -> K.Stop:
  K.At{num_of(t, g, lx, ly), W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n}

def stop_own(+ts: +List<B.Tile>, +m: Nat, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat, +e: C.At(ts, i, t), +lt: M.Yes(Nat.is_lt(i, m)), +no: {W.is_oven(B.block_of(t)) == False{} : Bool}) -> {W.stop(g, lx, ly, ts, m, C.Stop{i, d, n}) == at_own(t, g, lx, ly, d, n) : K.Stop}:
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, i), Some{t}, e) : {W.stop_in(_, Nat.is_lt(i, m), g, lx, ly, d, n) == at_own(t, g, lx, ly, d, n) : K.Stop}
  %Equal.sym(Bool, Nat.is_lt(i, m), True{}, lt) : {W.stop_in(Some{t}, _, g, lx, ly, d, n) == at_own(t, g, lx, ly, d, n) : K.Stop}
  %Equal.sym(Bool, W.is_oven(B.block_of(t)), False{}, no) : {W.stop_if(_, W.no_of(G.ovens_of(g), lx, ly, W.spot_of(Some{t}, True{})), K.At{W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{t}, True{})), W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n}) == at_own(t, g, lx, ly, d, n) : K.Stop}
  %Equal.sym(Nat, W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{t}, True{})), num_of(t, g, lx, ly), spot_num(t, g, lx, ly)) : {K.At{_, W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n} == at_own(t, g, lx, ly, d, n) : K.Stop}
  {==}

# ---- Within a block ----

def east_is(d: Game.Rot, n: Nat, h: M.Yes(K.east(d, n))) -> M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat}):
  match d n:
    case Game.East{} 0n:
      ({==}, {==})
    case Game.East{} 1n+m:
      S.false_yes(M.Both({Game.East{} == Game.East{} : Game.Rot}, {0n == 1n+m : Nat}), h)
    case Game.North{} n:
      S.false_yes(M.Both({Game.East{} == Game.North{} : Game.Rot}, {0n == n : Nat}), h)
    case Game.West{} n:
      S.false_yes(M.Both({Game.East{} == Game.West{} : Game.Rot}, {0n == n : Nat}), h)
    case Game.South{} n:
      S.false_yes(M.Both({Game.East{} == Game.South{} : Game.Rot}, {0n == n : Nat}), h)

# A block of size 2 that is no smelter is a distributor.
def Large(+t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +d: Game.Rot, +n: Nat) -> Data:
  M.Both({W.kind(t, k, g, lx, ly, ts, m) == K.Hub{} : K.K}, M.Both({W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)) == Game.East{} : Game.Rot}, {0n == n : Nat}))

def large(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +d: Game.Rot, +n: Nat, +no: {W.is_oven(B.block_of(t)) == False{} : Bool}, +z: M.Yes(Nat.is_eq(B.size(B.block_of(t)), 2n)), +p: M.Yes(I.poised(B.block_of(t), d, n))) -> Large(t, k, g, lx, ly, ts, m, d, n):
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          S.false_yes(Large(B.Tile{B.Smelter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), Equal.sym(Bool, True{}, False{}, no))
        case B.Node{}:
          S.false_yes(Large(B.Tile{B.Node{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Conveyor{}:
          S.false_yes(Large(B.Tile{B.Conveyor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Titanium{}:
          S.false_yes(Large(B.Tile{B.Titanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Armored{}:
          S.false_yes(Large(B.Tile{B.Armored{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Plastanium{}:
          S.false_yes(Large(B.Tile{B.Plastanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Junction{}:
          S.false_yes(Large(B.Tile{B.Junction{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Bridge{}:
          S.false_yes(Large(B.Tile{B.Bridge{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Phase{}:
          S.false_yes(Large(B.Tile{B.Phase{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Sorter{}:
          S.false_yes(Large(B.Tile{B.Sorter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Inverted{}:
          S.false_yes(Large(B.Tile{B.Inverted{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Router{}:
          S.false_yes(Large(B.Tile{B.Router{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Distributor{}:
          ({==}, ({==}, S.snd({Game.East{} == d : Game.Rot}, {0n == n : Nat}, east_is(d, n, p))))
        case B.Overflow{}:
          S.false_yes(Large(B.Tile{B.Overflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Underflow{}:
          S.false_yes(Large(B.Tile{B.Underflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Unloader{}:
          S.false_yes(Large(B.Tile{B.Unloader{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Driver{}:
          S.false_yes(Large(B.Tile{B.Driver{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)
        case B.Void{}:
          S.false_yes(Large(B.Tile{B.Void{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, m, d, n), z)

def within_big(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +js: +List<Nat>, +j: Nat, +k: Nat, +d: Game.Rot, +n: Nat, +q: K.K, +a: R.Are(js, vs, q), +h: G.Yes(G.paths(js, js, f)), +mj: G.Yes(G.has_no(js, j)), +mk: G.Yes(G.has_no(js, k)),
    +hub: {q == K.Hub{} : K.K}, +e: {d == Game.East{} : Game.Rot}, +z: {0n == n : Nat}) -> R.Carry(i, f, vs, K.At{j, d, n}, K.At{k, d, n}):
  %z : R.Carry(i, f, vs, K.At{j, d, _}, K.At{k, d, _})
  %Equal.sym(Game.Rot, d, Game.East{}, e) : R.Carry(i, f, vs, K.At{j, _, 0n}, K.At{k, _, 0n})
  R.hubs(i, f, vs, js, j, k, (%hub : R.Are(js, vs, _)
    a), h, mj, mk)

def within_large(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +js: +List<Nat>, +j: Nat, +k: Nat, +d: Game.Rot, +n: Nat, +q: K.K, +a: R.Are(js, vs, q), +h: G.Yes(G.paths(js, js, f)), +mj: G.Yes(G.has_no(js, j)), +mk: G.Yes(G.has_no(js, k)),
    l: M.Both({q == K.Hub{} : K.K}, M.Both({d == Game.East{} : Game.Rot}, {0n == n : Nat}))) -> R.Carry(i, f, vs, K.At{j, d, n}, K.At{k, d, n}):
  (hub, r) = l
  (e, z) = r
  within_big(i, f, vs, js, j, k, d, n, q, a, h, mj, mk, hub, e, z)

def paths_of(+p: G.Seat, +g: G.Frame, +f: +List<K.Sides>, h: SeatHas(p, g, f)) -> G.Yes(G.paths(G.js_of(p), G.js_of(p), f)):
  (a, r) = h
  (b, c) = r
  c

def covers_of(+p: G.Seat, +g: G.Frame, +f: +List<K.Sides>, h: SeatHas(p, g, f)) -> G.Yes(G.cover_all(G.js_of(p), G.cells_of(g), G.size_of(p), G.at_of(p))):
  (a, r) = h
  (b, c) = r
  b

def number_in(+p: G.Seat, +g: G.Frame, +f: +List<K.Sides>, h: SeatHas(p, g, f)) -> G.Yes(G.has_no(G.js_of(p), G.number_of(G.cells_of(g), G.at_of(p)))):
  (a, r) = h
  a

# An item that is in the block at one of its tiles is there at each.
def within(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +p: G.Seat, +j: Nat, +k: Nat, +t: B.Tile, +at: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +d: Game.Rot, +n: Nat,
    +one: G.Yes(all_num(G.js_of(p), G.number_of(G.cells_of(g), G.at_of(p))) || Nat.is_eq(G.size_of(p), 2n)), +has: SeatHas(p, g, f), +a: R.Are(G.js_of(p), vs, W.kind(t, at, g, lx, ly, ts, m)), +no: {W.is_oven(B.block_of(t)) == False{} : Bool}, +z: {B.size(B.block_of(t)) == G.size_of(p) : Nat},
    +po: M.Yes(I.poised(B.block_of(t), d, n)), +mj: G.Yes(G.has_no(G.js_of(p), j)), +mk: G.Yes(G.has_no(G.js_of(p), k))) ->
    R.Carry(i, f, vs, K.At{j, W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n}, K.At{k, W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n}):
  +dd = {W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)) : Game.Rot}
  +c = {G.number_of(G.cells_of(g), G.at_of(p)) : Nat}
  S.either(all_num(G.js_of(p), c), Nat.is_eq(G.size_of(p), 2n), R.Carry(i, f, vs, K.At{j, dd, n}, K.At{k, dd, n}), one,
    +e => (%all_num_at(G.js_of(p), c, j, e, mj) : R.Carry(i, f, vs, K.At{_, dd, n}, K.At{k, dd, n})
      (%all_num_at(G.js_of(p), c, k, e, mk) : R.Carry(i, f, vs, K.At{c, dd, n}, K.At{_, dd, n})
        R.stay(i, f, vs, K.At{c, dd, n}))),
    +e => within_large(i, f, vs, G.js_of(p), j, k, dd, n, W.kind(t, at, g, lx, ly, ts, m), a, paths_of(p, g, f, has), mj, mk, large(t, at, g, lx, ly, ts, m, d, n, no, (%Equal.sym(Nat, B.size(B.block_of(t)), G.size_of(p), z) : M.Yes(Nat.is_eq(_, 2n))
      e), po)))
