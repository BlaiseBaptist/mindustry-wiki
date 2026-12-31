import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./FloorSite.bend as V
import ./FloorNeed.bend as N
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# From a design (GenBlocks) to the squares of FloorTouch: its tiles in its own
# box, the machines beside a carrying block, its nodes and its carrying blocks.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Moving the box to the corner ----

def lt_shift(l: Nat, x: Nat, y: Nat, +s: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(l, y))) -> {Nat.is_lt(x, Nat.add(y, s)) == Nat.is_lt(Nat.sub(x, l), Nat.add(Nat.sub(y, l), s)) : Bool}:
  match l x y:
    case 0n +x +y:
      %T.sub_zero(x) : {Nat.is_lt(x, Nat.add(y, s)) == Nat.is_lt(_, Nat.add(Nat.sub(y, 0n), s)) : Bool}
      %T.sub_zero(y) : {Nat.is_lt(x, Nat.add(y, s)) == Nat.is_lt(x, Nat.add(_, s)) : Bool}
      {==}
    case 1n++p 0n +y:
      Empty.absurd({Nat.is_lt(0n, Nat.add(y, s)) == Nat.is_lt(Nat.sub(0n, 1n+p), Nat.add(Nat.sub(y, 1n+p), s)) : Bool}, M.clash(a))
    case 1n++p 1n++q 0n:
      Empty.absurd({Nat.is_lt(1n+q, Nat.add(0n, s)) == Nat.is_lt(Nat.sub(1n+q, 1n+p), Nat.add(Nat.sub(0n, 1n+p), s)) : Bool}, M.clash(b))
    case 1n+p 1n+q 1n+r:
      lt_shift(p, q, r, s, a, b)

def eq_shift(l: Nat, x: Nat, y: Nat, +s: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(l, y))) -> {Nat.is_eq(x, Nat.add(y, s)) == Nat.is_eq(Nat.sub(x, l), Nat.add(Nat.sub(y, l), s)) : Bool}:
  match l x y:
    case 0n +x +y:
      %T.sub_zero(x) : {Nat.is_eq(x, Nat.add(y, s)) == Nat.is_eq(_, Nat.add(Nat.sub(y, 0n), s)) : Bool}
      %T.sub_zero(y) : {Nat.is_eq(x, Nat.add(y, s)) == Nat.is_eq(x, Nat.add(_, s)) : Bool}
      {==}
    case 1n++p 0n +y:
      Empty.absurd({Nat.is_eq(0n, Nat.add(y, s)) == Nat.is_eq(Nat.sub(0n, 1n+p), Nat.add(Nat.sub(y, 1n+p), s)) : Bool}, M.clash(a))
    case 1n++p 1n++q 0n:
      Empty.absurd({Nat.is_eq(1n+q, Nat.add(0n, s)) == Nat.is_eq(Nat.sub(1n+q, 1n+p), Nat.add(Nat.sub(0n, 1n+p), s)) : Bool}, M.clash(b))
    case 1n+p 1n+q 1n+r:
      eq_shift(p, q, r, s, a, b)

# x + s <= r: also from the corner l.
def le_shift(l: Nat, x: Nat, r: Nat, +s: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(Nat.add(x, s), r))) -> Yes(Nat.is_le(Nat.add(Nat.sub(x, l), s), Nat.sub(r, l))):
  match l x r:
    case 0n +x +r:
      %T.sub_zero(x) : Yes(Nat.is_le(Nat.add(_, s), Nat.sub(r, 0n)))
      %T.sub_zero(r) : Yes(Nat.is_le(Nat.add(x, s), _))
      b
    case 1n++p 0n +r:
      Empty.absurd(Yes(Nat.is_le(Nat.add(Nat.sub(0n, 1n+p), s), Nat.sub(r, 1n+p))), M.clash(a))
    case 1n++p 1n++q 0n:
      Empty.absurd(Yes(Nat.is_le(Nat.add(Nat.sub(1n+q, 1n+p), s), Nat.sub(0n, 1n+p))), M.clash(b))
    case 1n+p 1n+q 1n+t:
      le_shift(p, q, t, s, a, b)

# ---- The box of a design ----

def left(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      x0

def low(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      y0

def wide(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      Nat.sub(x1, x0)

def high(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      Nat.sub(y1, y0)

# How many tiles the print takes: width times height.
def area(d: G.Design) -> Nat:
  +b = {L.bounds(G.tiles_of(d)) : B.Bounds}
  Nat.mul(wide(b), high(b))

# The square x, y, s lies in the box b.
def within(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat) -> Bool:
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      Bool.and(Bool.and(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1)), Bool.and(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1)))

def in_box(b: B.Bounds, t: G.Tile) -> Bool:
  match t:
    case G.Tile{k, +x, +y, rot, item, to, links}:
      within(b, x, y, G.size(k))

def all_in(ts: +List<G.Tile>, +b: B.Bounds) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(in_box(b, t), all_in(r, b))

def min_a(a: Nat, b: Nat) -> Yes(Nat.is_le(Nat.min(a, b), a)):
  match a b:
    case 0n b:
      {==}
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      min_a(p, q)

def min_b(a: Nat, b: Nat) -> Yes(Nat.is_le(Nat.min(a, b), b)):
  match a b:
    case 0n +b:
      A.zero_le(b)
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      min_b(p, q)

def max_a(a: Nat, b: Nat) -> Yes(Nat.is_le(a, Nat.max(a, b))):
  match a b:
    case 0n +b:
      A.zero_le(Nat.max(0n, b))
    case 1n++p 0n:
      A.le_refl(p)
    case 1n+p 1n+q:
      max_a(p, q)

def max_b(a: Nat, b: Nat) -> Yes(Nat.is_le(b, Nat.max(a, b))):
  match a b:
    case 0n +b:
      A.le_refl(b)
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      max_b(p, q)

def within_i(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +z: Nat, +h: Yes(within(b, x, y, s))) -> Yes(within(B.widen(b, p, q, z), x, y, s)):
  match b:
    case B.Bounds{+x0, +y0, +x1, +y1}:
      +a1 = {Nat.is_le(x0, x) : Bool}
      +a2 = {Nat.is_le(Nat.add(x, s), x1) : Bool}
      +a3 = {Nat.is_le(y0, y) : Bool}
      +a4 = {Nat.is_le(Nat.add(y, s), y1) : Bool}
      +u = {R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), h) : Yes(Bool.and(a1, a2))}
      +v = {R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), h) : Yes(Bool.and(a3, a4))}
      +X0 = {Nat.min(x0, p) : Nat}
      +Y0 = {Nat.min(y0, q) : Nat}
      +X1 = {Nat.max(x1, Nat.add(p, z)) : Nat}
      +Y1 = {Nat.max(y1, Nat.add(q, z)) : Nat}
      R.and_i(Bool.and(Nat.is_le(X0, x), Nat.is_le(Nat.add(x, s), X1)), Bool.and(Nat.is_le(Y0, y), Nat.is_le(Nat.add(y, s), Y1)),
        R.and_i(Nat.is_le(X0, x), Nat.is_le(Nat.add(x, s), X1), A.le_trans(X0, x0, x, min_a(x0, p), R.and_l(a1, a2, u)), A.le_trans(Nat.add(x, s), x1, X1, R.and_r(a1, a2, u), max_a(x1, Nat.add(p, z)))),
        R.and_i(Nat.is_le(Y0, y), Nat.is_le(Nat.add(y, s), Y1), A.le_trans(Y0, y0, y, min_a(y0, q), R.and_l(a3, a4, v)), A.le_trans(Nat.add(y, s), y1, Y1, R.and_r(a3, a4, v), max_a(y1, Nat.add(q, z)))))

def within_new(b: B.Bounds, +p: Nat, +q: Nat, +z: Nat) -> Yes(within(B.widen(b, p, q, z), p, q, z)):
  match b:
    case B.Bounds{+x0, +y0, +x1, +y1}:
      +X0 = {Nat.min(x0, p) : Nat}
      +Y0 = {Nat.min(y0, q) : Nat}
      +X1 = {Nat.max(x1, Nat.add(p, z)) : Nat}
      +Y1 = {Nat.max(y1, Nat.add(q, z)) : Nat}
      R.and_i(Bool.and(Nat.is_le(X0, p), Nat.is_le(Nat.add(p, z), X1)), Bool.and(Nat.is_le(Y0, q), Nat.is_le(Nat.add(q, z), Y1)),
        R.and_i(Nat.is_le(X0, p), Nat.is_le(Nat.add(p, z), X1), min_b(x0, p), max_b(x1, Nat.add(p, z))),
        R.and_i(Nat.is_le(Y0, q), Nat.is_le(Nat.add(q, z), Y1), min_b(y0, q), max_b(y1, Nat.add(q, z))))

def all_wider(ts: +List<G.Tile>, +b: B.Bounds, +p: Nat, +q: Nat, +z: Nat, +h: Yes(all_in(ts, b))) -> Yes(all_in(ts, B.widen(b, p, q, z))):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, rot, item, to, links}, +r}:
      R.and_i(within(B.widen(b, p, q, z), x, y, G.size(k)), all_in(r, B.widen(b, p, q, z)),
        within_i(b, x, y, G.size(k), p, q, z, R.and_l(within(b, x, y, G.size(k)), all_in(r, b), h)), all_wider(r, b, p, q, z, R.and_r(within(b, x, y, G.size(k)), all_in(r, b), h)))

def in_bounds(ts: +List<G.Tile>) -> Yes(all_in(ts, L.bounds(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, rot, item, to, links}, Nil{}}:
      +s = {G.size(k) : Nat}
      R.and_i(within(B.Bounds{x, y, Nat.add(x, s), Nat.add(y, s)}, x, y, s), True{},
        R.and_i(Bool.and(Nat.is_le(x, x), Nat.is_le(Nat.add(x, s), Nat.add(x, s))), Bool.and(Nat.is_le(y, y), Nat.is_le(Nat.add(y, s), Nat.add(y, s))),
          R.and_i(Nat.is_le(x, x), Nat.is_le(Nat.add(x, s), Nat.add(x, s)), A.le_refl(x), A.le_refl(Nat.add(x, s))), R.and_i(Nat.is_le(y, y), Nat.is_le(Nat.add(y, s), Nat.add(y, s)), A.le_refl(y), A.le_refl(Nat.add(y, s)))), {==})
    case Con{G.Tile{+k, +x, +y, rot, item, to, links}, Con{+u, +r}}:
      +b = {L.bounds(u <> r) : B.Bounds}
      R.and_i(within(B.widen(b, x, y, G.size(k)), x, y, G.size(k)), all_in(u <> r, B.widen(b, x, y, G.size(k))), within_new(b, x, y, G.size(k)), all_wider(u <> r, b, x, y, G.size(k), in_bounds(u <> r)))

# ---- Squares ----

# A tile as a square, from the corner of b.
def sq(b: B.Bounds, t: G.Tile) -> R.Sq:
  match b t:
    case B.Bounds{x0, y0, x1, y1} G.Tile{k, x, y, rot, item, to, links}:
      R.Sq{Nat.sub(x, x0), Nat.sub(y, y0), G.size(k)}

def corner(b: B.Bounds, t: G.Tile) -> T.Cell:
  match b t:
    case B.Bounds{x0, y0, x1, y1} G.Tile{k, x, y, rot, item, to, links}:
      T.Cell{Nat.sub(x, x0), Nat.sub(y, y0)}

def moved(t: G.Tile) -> G.Tile:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      G.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}

type Sort is Data:
  Fed{}
  Nodes{}
  Ports{}

# ps: everything placed, moved as in GenBlocks.site.
def takes(k: Sort, +t: G.Tile, +ps: +List<G.Tile>) -> Bool:
  match k:
    case Fed{}:
      V.fed_one(moved(t), ps)
    case Nodes{}:
      G.is_node(G.block_of(t))
    case Ports{}:
      L.is_port(G.block_of(t))

def add_if(yes: Bool, t: R.Sq, r: +List<R.Sq>) -> +List<R.Sq>:
  match yes:
    case True{}:
      t <> r
    case False{}:
      r

# The squares of the tiles of one kind.
def picked(ts: +List<G.Tile>, +k: Sort, +ps: +List<G.Tile>, +b: B.Bounds) -> +List<R.Sq>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      add_if(takes(k, t, ps), sq(b, t), picked(r, k, ps, b))

# ---- They lie in the box ----

def sq_lies(b: B.Bounds, t: G.Tile, +h: Yes(in_box(b, t))) -> Yes(R.lies(sq(b, t), wide(b), high(b))):
  match b t:
    case B.Bounds{+x0, +y0, +x1, +y1} G.Tile{+k, +x, +y, rot, item, to, links}:
      +s = {G.size(k) : Nat}
      +a1 = {Nat.is_le(x0, x) : Bool}
      +a2 = {Nat.is_le(Nat.add(x, s), x1) : Bool}
      +a3 = {Nat.is_le(y0, y) : Bool}
      +a4 = {Nat.is_le(Nat.add(y, s), y1) : Bool}
      +u = {R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), h) : Yes(Bool.and(a1, a2))}
      +v = {R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), h) : Yes(Bool.and(a3, a4))}
      R.and_i(Nat.is_le(Nat.add(Nat.sub(x, x0), s), Nat.sub(x1, x0)), Nat.is_le(Nat.add(Nat.sub(y, y0), s), Nat.sub(y1, y0)),
        le_shift(x0, x, x1, s, R.and_l(a1, a2, u), R.and_r(a1, a2, u)), le_shift(y0, y, y1, s, R.and_l(a3, a4, v), R.and_r(a3, a4, v)))

def add_lies(yes: Bool, +t: R.Sq, +r: +List<R.Sq>, +w: Nat, +h: Nat, a: Yes(R.lies(t, w, h)), +y: Yes(R.inside(r, w, h))) -> Yes(R.inside(add_if(yes, t, r), w, h)):
  match yes:
    case True{}:
      R.and_i(R.lies(t, w, h), R.inside(r, w, h), a, y)
    case False{}:
      y

def picked_lies(ts: +List<G.Tile>, +k: Sort, +ps: +List<G.Tile>, +b: B.Bounds, +h: Yes(all_in(ts, b))) -> Yes(R.inside(picked(ts, k, ps, b), wide(b), high(b))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      add_lies(takes(k, t, ps), sq(b, t), picked(r, k, ps, b), wide(b), high(b), sq_lies(b, t, R.and_l(in_box(b, t), all_in(r, b), h)), picked_lies(r, k, ps, b, R.and_r(in_box(b, t), all_in(r, b), h)))

def join_lies(ms: +List<R.Sq>, +os: +List<R.Sq>, +w: Nat, +h: Nat, +x: Yes(R.inside(ms, w, h)), +y: Yes(R.inside(os, w, h))) -> Yes(R.inside(R.join(ms, os), w, h)):
  match ms:
    case Nil{}:
      y
    case Con{+t, +r}:
      R.and_i(R.lies(t, w, h), R.inside(R.join(r, os), w, h), R.and_l(R.lies(t, w, h), R.inside(r, w, h), x), join_lies(r, os, w, h, R.and_r(R.lies(t, w, h), R.inside(r, w, h), x), y))

# ---- They don't overlap ----

def meets_same(b: B.Bounds, p: G.Tile, q: G.Tile, +h: Yes(in_box(b, p)), +i: Yes(in_box(b, q))) -> {G.overlap(moved(p), moved(q)) == R.meets(sq(b, p), sq(b, q)) : Bool}:
  match b p q:
    case B.Bounds{+x0, +y0, +x1, +y1} G.Tile{+k, +x, +y, rot, item, to, links} G.Tile{+k2, +p2, +q2, rot2, item2, to2, links2}:
      +s = {G.size(k) : Nat}
      +t = {G.size(k2) : Nat}
      +a = {R.and_l(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1), R.and_l(Bool.and(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1)), Bool.and(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1)), h)) : Yes(Nat.is_le(x0, x))}
      +c = {R.and_l(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1), R.and_r(Bool.and(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1)), Bool.and(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1)), h)) : Yes(Nat.is_le(y0, y))}
      +d = {R.and_l(Nat.is_le(x0, p2), Nat.is_le(Nat.add(p2, t), x1), R.and_l(Bool.and(Nat.is_le(x0, p2), Nat.is_le(Nat.add(p2, t), x1)), Bool.and(Nat.is_le(y0, q2), Nat.is_le(Nat.add(q2, t), y1)), i)) : Yes(Nat.is_le(x0, p2))}
      +e = {R.and_l(Nat.is_le(y0, q2), Nat.is_le(Nat.add(q2, t), y1), R.and_r(Bool.and(Nat.is_le(x0, p2), Nat.is_le(Nat.add(p2, t), x1)), Bool.and(Nat.is_le(y0, q2), Nat.is_le(Nat.add(q2, t), y1)), i)) : Yes(Nat.is_le(y0, q2))}
      %lt_shift(x0, x, p2, t, a, d) : {Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(Nat.is_lt(y, Nat.add(q2, t)), Nat.is_lt(q2, Nat.add(y, s)))) ==
        Bool.and(Bool.and(_, Nat.is_lt(Nat.sub(p2, x0), Nat.add(Nat.sub(x, x0), s))), Bool.and(Nat.is_lt(Nat.sub(y, y0), Nat.add(Nat.sub(q2, y0), t)), Nat.is_lt(Nat.sub(q2, y0), Nat.add(Nat.sub(y, y0), s)))) : Bool}
      %lt_shift(x0, p2, x, s, d, a) : {Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(Nat.is_lt(y, Nat.add(q2, t)), Nat.is_lt(q2, Nat.add(y, s)))) ==
        Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), _), Bool.and(Nat.is_lt(Nat.sub(y, y0), Nat.add(Nat.sub(q2, y0), t)), Nat.is_lt(Nat.sub(q2, y0), Nat.add(Nat.sub(y, y0), s)))) : Bool}
      %lt_shift(y0, y, q2, t, c, e) : {Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(Nat.is_lt(y, Nat.add(q2, t)), Nat.is_lt(q2, Nat.add(y, s)))) ==
        Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(_, Nat.is_lt(Nat.sub(q2, y0), Nat.add(Nat.sub(y, y0), s)))) : Bool}
      %lt_shift(y0, q2, y, s, e, c) : {Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(Nat.is_lt(y, Nat.add(q2, t)), Nat.is_lt(q2, Nat.add(y, s)))) ==
        Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(Nat.is_lt(y, Nat.add(q2, t)), _)) : Bool}
      {==}

def clear_ins(ms: +List<R.Sq>, +t: R.Sq, +os: +List<R.Sq>, +a: R.Sq, +h: Yes(R.clear(R.join(ms, os), a)), +n: Yes(Bool.not(R.meets(a, t)))) -> Yes(R.clear(R.join(ms, t <> os), a)):
  match ms:
    case Nil{}:
      R.and_i(Bool.not(R.meets(a, t)), R.clear(os, a), n, h)
    case Con{+m, +r}:
      R.and_i(Bool.not(R.meets(a, m)), R.clear(R.join(r, t <> os), a), R.and_l(Bool.not(R.meets(a, m)), R.clear(R.join(r, os), a), h), clear_ins(r, t, os, a, R.and_r(Bool.not(R.meets(a, m)), R.clear(R.join(r, os), a), h), n))

def not_flip(+a: R.Sq, +b: R.Sq, +n: Yes(Bool.not(R.meets(a, b)))) -> Yes(Bool.not(R.meets(b, a))):
  T.not_i(R.meets(b, a), y => R.not_both(R.meets(a, b), T.meets_flip(b, a, y), n))

def apart_ins(ms: +List<R.Sq>, +t: R.Sq, +os: +List<R.Sq>, +h: Yes(R.apart(R.join(ms, os))), +c: Yes(R.clear(R.join(ms, os), t))) -> Yes(R.apart(R.join(ms, t <> os))):
  match ms:
    case Nil{}:
      R.and_i(R.clear(os, t), R.apart(os), c, h)
    case Con{+m, +r}:
      +x = {Bool.not(R.meets(t, m)) : Bool}
      R.and_i(R.clear(R.join(r, t <> os), m), R.apart(R.join(r, t <> os)),
        clear_ins(r, t, os, m, R.and_l(R.clear(R.join(r, os), m), R.apart(R.join(r, os)), h), not_flip(t, m, R.and_l(x, R.clear(R.join(r, os), t), c))),
        apart_ins(r, t, os, R.and_r(R.clear(R.join(r, os), m), R.apart(R.join(r, os)), h), R.and_r(x, R.clear(R.join(r, os), t), c)))

def join_two(a: +List<R.Sq>, -b: +List<R.Sq>, -c: +List<R.Sq>) -> {R.join(R.join(a, b), c) == R.join(a, R.join(b, c)) : +List<R.Sq>}:
  match a:
    case Nil{}:
      {==}
    case Con{t, r}:
      Equal.cong(+List<R.Sq>, +List<R.Sq>, z => t <> z, R.join(R.join(r, b), c), R.join(r, R.join(b, c)), join_two(r, b, c))

def not_two(f: Bool, n: Bool, o: Bool) -> Bool:
  match f n o:
    case True{} True{} o:
      False{}
    case True{} False{} o:
      Bool.not(o)
    case False{} True{} o:
      Bool.not(o)
    case False{} False{} o:
      True{}

# One more tile that is clear of the three lists, put into at most one of them.
def three_apart(f: Bool, n: Bool, o: Bool, +t: R.Sq, +a: +List<R.Sq>, +b: +List<R.Sq>, +c: +List<R.Sq>, e: Yes(not_two(f, n, o)), +h: Yes(R.apart(R.join(a, R.join(b, c)))), +y: Yes(R.clear(R.join(a, R.join(b, c)), t))) ->
    Yes(R.apart(R.join(add_if(f, t, a), R.join(add_if(n, t, b), add_if(o, t, c))))):
  match f n o:
    case True{} True{} o:
      Empty.absurd(Yes(R.apart(R.join(t <> a, R.join(t <> b, add_if(o, t, c))))), M.clash(e))
    case True{} False{} True{}:
      Empty.absurd(Yes(R.apart(R.join(t <> a, R.join(b, t <> c)))), M.clash(e))
    case True{} False{} False{}:
      R.and_i(R.clear(R.join(a, R.join(b, c)), t), R.apart(R.join(a, R.join(b, c))), y, h)
    case False{} True{} True{}:
      Empty.absurd(Yes(R.apart(R.join(a, R.join(t <> b, t <> c)))), M.clash(e))
    case False{} True{} False{}:
      apart_ins(a, t, R.join(b, c), h, y)
    case False{} False{} True{}:
      %join_two(a, b, t <> c) : Yes(R.apart(_))
      apart_ins(R.join(a, b), t, c, (%Equal.sym(+List<R.Sq>, R.join(R.join(a, b), c), R.join(a, R.join(b, c)), join_two(a, b, c)) : Yes(R.apart(_)); h),
        (%Equal.sym(+List<R.Sq>, R.join(R.join(a, b), c), R.join(a, R.join(b, c)), join_two(a, b, c)) : Yes(R.clear(_, t)); y))
    case False{} False{} False{}:
      h

def clear_add(f: Bool, +t: R.Sq, +a: +List<R.Sq>, +os: +List<R.Sq>, +q: R.Sq, m: Yes(Bool.not(R.meets(q, t))), +y: Yes(R.clear(R.join(a, os), q))) -> Yes(R.clear(R.join(add_if(f, t, a), os), q)):
  match f:
    case True{}:
      R.and_i(Bool.not(R.meets(q, t)), R.clear(R.join(a, os), q), m, y)
    case False{}:
      y

def clear_mid(o: Bool, +a: +List<R.Sq>, +t: R.Sq, +c: +List<R.Sq>, +q: R.Sq, +m: Yes(Bool.not(R.meets(q, t))), +y: Yes(R.clear(R.join(a, c), q))) -> Yes(R.clear(R.join(a, add_if(o, t, c)), q)):
  match o:
    case True{}:
      clear_ins(a, t, c, q, y, m)
    case False{}:
      y

def clear_in(n: Bool, +a: +List<R.Sq>, +t: R.Sq, +b: +List<R.Sq>, +c: +List<R.Sq>, +q: R.Sq, +m: Yes(Bool.not(R.meets(q, t))), +y: Yes(R.clear(R.join(a, R.join(b, c)), q))) -> Yes(R.clear(R.join(a, R.join(add_if(n, t, b), c)), q)):
  match n:
    case True{}:
      clear_ins(a, t, R.join(b, c), q, y, m)
    case False{}:
      y

def three_clear(f: Bool, +n: Bool, +o: Bool, +t: R.Sq, +a: +List<R.Sq>, +b: +List<R.Sq>, +c: +List<R.Sq>, +q: R.Sq, +m: Yes(Bool.not(R.meets(q, t))), +y: Yes(R.clear(R.join(a, R.join(b, c)), q))) ->
    Yes(R.clear(R.join(add_if(f, t, a), R.join(add_if(n, t, b), add_if(o, t, c))), q)):
  clear_add(f, t, a, R.join(add_if(n, t, b), add_if(o, t, c)), q, m,
    (%join_two(a, add_if(n, t, b), add_if(o, t, c)) : Yes(R.clear(_, q));
     clear_mid(o, R.join(a, add_if(n, t, b)), t, c, q, m,
      (%Equal.sym(+List<R.Sq>, R.join(R.join(a, add_if(n, t, b)), c), R.join(a, R.join(add_if(n, t, b), c)), join_two(a, add_if(n, t, b), c)) : Yes(R.clear(_, q));
       clear_in(n, a, t, b, c, q, m, y)))))

def fac_kind(fd: Bool) -> Yes(not_two(fd, False{}, False{})):
  match fd:
    case True{}:
      {==}
    case False{}:
      {==}

def one_kind(b: G.Block, +fd: Bool) -> Yes(not_two(Bool.and(V.is_fac(b), fd), G.is_node(b), L.is_port(b))):
  match b:
    case G.Factory{mk}:
      fac_kind(fd)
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

# What GenBlocks.apart says, tile by tile.
def tile_clear(+b: B.Bounds, +t: G.Tile, ts: +List<G.Tile>, +ps: +List<G.Tile>, +h: Yes(in_box(b, t)), +i: Yes(all_in(ts, b)), +c: Yes(G.clear_of(G.shift(ts), moved(t)))) ->
    Yes(R.clear(R.join(picked(ts, Fed{}, ps, b), R.join(picked(ts, Nodes{}, ps, b), picked(ts, Ports{}, ps, b))), sq(b, t))):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, +r}:
      +q = {G.Tile{k, x, y, rot, item, to, links} : G.Tile}
      +n = {Bool.not(G.overlap(moved(t), moved(q))) : Bool}
      three_clear(takes(Fed{}, q, ps), takes(Nodes{}, q, ps), takes(Ports{}, q, ps), sq(b, q), picked(r, Fed{}, ps, b), picked(r, Nodes{}, ps, b), picked(r, Ports{}, ps, b), sq(b, t),
        (%meets_same(b, t, q, h, R.and_l(in_box(b, q), all_in(r, b), i)) : Yes(Bool.not(_)); R.and_l(n, G.clear_of(G.shift(r), moved(t)), c)),
        tile_clear(b, t, r, ps, h, R.and_r(in_box(b, q), all_in(r, b), i), R.and_r(n, G.clear_of(G.shift(r), moved(t)), c)))

def print_apart(+b: B.Bounds, ts: +List<G.Tile>, +ps: +List<G.Tile>, +i: Yes(all_in(ts, b)), +c: Yes(G.apart(G.shift(ts)))) ->
    Yes(R.apart(R.join(picked(ts, Fed{}, ps, b), R.join(picked(ts, Nodes{}, ps, b), picked(ts, Ports{}, ps, b))))):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, +r}:
      +q = {G.Tile{k, x, y, rot, item, to, links} : G.Tile}
      three_apart(takes(Fed{}, q, ps), takes(Nodes{}, q, ps), takes(Ports{}, q, ps), sq(b, q), picked(r, Fed{}, ps, b), picked(r, Nodes{}, ps, b), picked(r, Ports{}, ps, b),
        one_kind(k, Bool.not(V.clear(ps, moved(q)))),
        print_apart(b, r, ps, R.and_r(in_box(b, q), all_in(r, b), i), R.and_r(G.clear_of(G.shift(r), moved(q)), G.apart(G.shift(r)), c)),
        tile_clear(b, q, r, ps, R.and_l(in_box(b, q), all_in(r, b), i), R.and_r(in_box(b, q), all_in(r, b), i), R.and_l(G.clear_of(G.shift(r), moved(q)), G.apart(G.shift(r)), c)))

# ---- A stretch of tiles ----

def on_i(i: Nat, x: Nat, s: Nat, +a: Yes(Nat.is_le(x, i)), +b: Yes(Nat.is_lt(i, Nat.add(x, s)))) -> Yes(R.on(i, x, s)):
  match i x s:
    case 0n 0n 0n:
      b
    case 0n 0n 1n+q:
      {==}
    case 0n 1n+p s:
      a
    case 1n++k 0n 0n:
      b
    case 1n++k 0n 1n+q:
      on_i(k, 0n, q, A.zero_le(k), b)
    case 1n++k 1n+p s:
      on_i(k, p, s, a, b)

def max_lt(a: Nat, b: Nat, m: Nat, +x: Yes(Nat.is_lt(a, m)), +y: Yes(Nat.is_lt(b, m))) -> Yes(Nat.is_lt(Nat.max(a, b), m)):
  match a b m:
    case 0n b m:
      y
    case 1n+p 0n m:
      x
    case 1n++p 1n++q 0n:
      Empty.absurd(Yes(Nat.is_lt(Nat.max(1n+p, 1n+q), 0n)), A.not_lt_zero(1n+p, x))
    case 1n+p 1n+q 1n+n:
      max_lt(p, q, n, x, y)

# Two stretches that share a place share the later start.
def share_on(+a: Nat, sa: Nat, +b: Nat, sb: Nat, +pa: Yes(Nat.is_lt(0n, sa)), +pb: Yes(Nat.is_lt(0n, sb)), +h: Yes(R.share(a, sa, b, sb))) -> M.Both(Yes(R.on(Nat.max(a, b), a, sa)), Yes(R.on(Nat.max(a, b), b, sb))):
  match sa sb:
    case 0n +sb:
      Empty.absurd(M.Both(Yes(R.on(Nat.max(a, b), a, 0n)), Yes(R.on(Nat.max(a, b), b, sb))), M.clash(pa))
    case 1n++p 0n:
      Empty.absurd(M.Both(Yes(R.on(Nat.max(a, b), a, 1n+p)), Yes(R.on(Nat.max(a, b), b, 0n))), M.clash(pb))
    case 1n++p 1n++q:
      +m = {Nat.max(a, b) : Nat}
      +x = {R.and_l(Nat.is_lt(a, Nat.add(b, 1n+q)), Nat.is_lt(b, Nat.add(a, 1n+p)), h) : Yes(Nat.is_lt(a, Nat.add(b, 1n+q)))}
      +y = {R.and_r(Nat.is_lt(a, Nat.add(b, 1n+q)), Nat.is_lt(b, Nat.add(a, 1n+p)), h) : Yes(Nat.is_lt(b, Nat.add(a, 1n+p)))}
      (on_i(m, a, 1n+p, max_a(a, b), max_lt(a, b, Nat.add(a, 1n+p), T.past(a, p), y)), on_i(m, b, 1n+q, max_b(a, b), max_lt(a, b, Nat.add(b, 1n+q), x, T.past(b, q))))

# ---- Touching ----

# GenBlocks.touching, from the corners and the sides.
def way(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat) -> Maybe<&2, Game.Rot>:
  +ox = {Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))) : Bool}
  +oy = {Bool.and(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, s))) : Bool}
  M.toward(Bool.and(oy, Nat.is_eq(p, Nat.add(x, s))), Bool.and(ox, Nat.is_eq(q, Nat.add(y, s))), Bool.and(oy, Nat.is_eq(Nat.add(p, t), x)), Bool.and(ox, Nat.is_eq(Nat.add(q, t), y)))

def toward_e(e: Bool, n: Bool, w: Bool, s: Bool, y: Yes(B.is_side(M.toward(e, n, w, s)))) -> Yes(Bool.or(e, Bool.or(n, Bool.or(w, s)))):
  match e n w s:
    case True{} n w s:
      {==}
    case False{} True{} w s:
      {==}
    case False{} False{} True{} s:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{}:
      y

# ax, ay, sa touches g on some side: a tile of the first lies beside g.
def Meet(+ax: Nat, +ay: Nat, +sa: Nat, +g: T.Cell, +s: Nat) -> Data:
  Sigma<&2, &2, T.Cell, c => M.Both(Yes(T.covers(R.Sq{ax, ay, sa}, c)), Yes(T.beside(g, s, c)))>

def last_on(+a: Nat, sa: Nat, +pa: Yes(Nat.is_lt(0n, sa)), +b: Nat, e: Yes(Nat.is_eq(b, Nat.add(a, sa)))) -> Sigma<&2, &2, Nat, i => M.Both(Yes(R.on(i, a, sa)), Yes(T.next(i, b)))>:
  match sa:
    case 0n:
      Empty.absurd(Sigma<&2, &2, Nat, i => M.Both(Yes(R.on(i, a, 0n)), Yes(T.next(i, b)))>, M.clash(pa))
    case 1n++p:
      (Nat.add(a, p), (on_i(Nat.add(a, p), a, 1n+p, A.le_add_r(a, p), A.add_lt_add_l(a, p, 1n+p, A.lt_succ(p))),
        (%A.add_succ(a, p) : Yes(Nat.is_eq(_, b)); %Equal.sym(Nat, b, Nat.add(a, 1n+p), A.eq_of_is_eq(b, Nat.add(a, 1n+p), e)) : Yes(Nat.is_eq(Nat.add(a, 1n+p), _)); A.is_eq_refl(Nat.add(a, 1n+p)))))

def first_on(+a: Nat, sa: Nat, +pa: Yes(Nat.is_lt(0n, sa))) -> Yes(R.on(a, a, sa)):
  match sa:
    case 0n:
      Empty.absurd(Yes(R.on(a, a, 0n)), M.clash(pa))
    case 1n++p:
      on_i(a, a, 1n+p, A.le_refl(a), T.past(a, p))

def eq_flip(+a: Nat, +b: Nat, e: Yes(Nat.is_eq(a, b))) -> Yes(Nat.is_eq(b, a)):
  %Equal.sym(Nat, a, b, A.eq_of_is_eq(a, b, e)) : Yes(Nat.is_eq(b, _))
  A.is_eq_refl(b)

# i lies beside g's columns, m on a row of g.
def by_col(+i: Nat, +m: Nat, +x: Nat, +y: Nat, +s: Nat, a: Yes(Bool.or(T.next(i, x), Nat.is_eq(i, Nat.add(x, s)))), b: Yes(R.on(m, y, s))) -> Yes(T.beside(T.Cell{x, y}, s, T.Cell{i, m})):
  T.or_l(Bool.and(Bool.or(T.next(i, x), Nat.is_eq(i, Nat.add(x, s))), R.on(m, y, s)), Bool.and(Bool.or(T.next(m, y), Nat.is_eq(m, Nat.add(y, s))), R.on(i, x, s)),
    R.and_i(Bool.or(T.next(i, x), Nat.is_eq(i, Nat.add(x, s))), R.on(m, y, s), a, b))

def by_row(+i: Nat, +m: Nat, +x: Nat, +y: Nat, +s: Nat, a: Yes(Bool.or(T.next(m, y), Nat.is_eq(m, Nat.add(y, s)))), b: Yes(R.on(i, x, s))) -> Yes(T.beside(T.Cell{x, y}, s, T.Cell{i, m})):
  T.or_r(Bool.and(Bool.or(T.next(i, x), Nat.is_eq(i, Nat.add(x, s))), R.on(m, y, s)), Bool.and(Bool.or(T.next(m, y), Nat.is_eq(m, Nat.add(y, s))), R.on(i, x, s)),
    R.and_i(Bool.or(T.next(m, y), Nat.is_eq(m, Nat.add(y, s))), R.on(i, x, s), a, b))

def meet_e(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +ps: Yes(Nat.is_lt(0n, s)), +pt: Yes(Nat.is_lt(0n, t)), ab: M.Both(Yes(R.on(Nat.max(y, q), y, s)), Yes(R.on(Nat.max(y, q), q, t))), iz: Sigma<&2, &2, Nat, i => M.Both(Yes(R.on(i, x, s)), Yes(T.next(i, p)))>) -> Meet(x, y, s, T.Cell{p, q}, t):
  (a, b) = ab
  (+i, z) = iz
  (c, d) = z
  +m = {Nat.max(y, q) : Nat}
  (T.Cell{i, m}, (R.and_i(R.on(i, x, s), R.on(m, y, s), c, a), by_col(i, m, p, q, t, T.or_l(T.next(i, p), Nat.is_eq(i, Nat.add(p, t)), d), b)))

def meet_w(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +ps: Yes(Nat.is_lt(0n, s)), +pt: Yes(Nat.is_lt(0n, t)), ab: M.Both(Yes(R.on(Nat.max(y, q), y, s)), Yes(R.on(Nat.max(y, q), q, t))), e: Yes(Nat.is_eq(Nat.add(p, t), x))) -> Meet(x, y, s, T.Cell{p, q}, t):
  (a, b) = ab
  +m = {Nat.max(y, q) : Nat}
  (T.Cell{x, m}, (R.and_i(R.on(x, x, s), R.on(m, y, s), first_on(x, s, ps), a), by_col(x, m, p, q, t, T.or_r(T.next(x, p), Nat.is_eq(x, Nat.add(p, t)), eq_flip(Nat.add(p, t), x, e)), b)))

def meet_n(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +ps: Yes(Nat.is_lt(0n, s)), +pt: Yes(Nat.is_lt(0n, t)), ab: M.Both(Yes(R.on(Nat.max(x, p), x, s)), Yes(R.on(Nat.max(x, p), p, t))), iz: Sigma<&2, &2, Nat, i => M.Both(Yes(R.on(i, y, s)), Yes(T.next(i, q)))>) -> Meet(x, y, s, T.Cell{p, q}, t):
  (a, b) = ab
  (+i, z) = iz
  (c, d) = z
  +m = {Nat.max(x, p) : Nat}
  (T.Cell{m, i}, (R.and_i(R.on(m, x, s), R.on(i, y, s), a, c), by_row(m, i, p, q, t, T.or_l(T.next(i, q), Nat.is_eq(i, Nat.add(q, t)), d), b)))

def meet_s(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +ps: Yes(Nat.is_lt(0n, s)), +pt: Yes(Nat.is_lt(0n, t)), ab: M.Both(Yes(R.on(Nat.max(x, p), x, s)), Yes(R.on(Nat.max(x, p), p, t))), e: Yes(Nat.is_eq(Nat.add(q, t), y))) -> Meet(x, y, s, T.Cell{p, q}, t):
  (a, b) = ab
  +m = {Nat.max(x, p) : Nat}
  (T.Cell{m, y}, (R.and_i(R.on(m, x, s), R.on(y, y, s), a, first_on(y, s, ps)), by_row(m, y, p, q, t, T.or_r(T.next(y, q), Nat.is_eq(y, Nat.add(q, t)), eq_flip(Nat.add(q, t), y, e)), b)))

def way_meet(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +ps: Yes(Nat.is_lt(0n, s)), +pt: Yes(Nat.is_lt(0n, t)), h: Yes(B.is_side(way(x, y, s, p, q, t)))) -> Meet(x, y, s, T.Cell{p, q}, t):
  +ox = {R.share(x, s, p, t) : Bool}
  +oy = {R.share(y, s, q, t) : Bool}
  +e = {Bool.and(oy, Nat.is_eq(p, Nat.add(x, s))) : Bool}
  +n = {Bool.and(ox, Nat.is_eq(q, Nat.add(y, s))) : Bool}
  +w = {Bool.and(oy, Nat.is_eq(Nat.add(p, t), x)) : Bool}
  +z = {Bool.and(ox, Nat.is_eq(Nat.add(q, t), y)) : Bool}
  T.either(e, Bool.or(n, Bool.or(w, z)), Meet(x, y, s, T.Cell{p, q}, t), toward_e(e, n, w, z, h),
    +a => meet_e(x, y, s, p, q, t, ps, pt, share_on(y, s, q, t, ps, pt, R.and_l(oy, Nat.is_eq(p, Nat.add(x, s)), a)), last_on(x, s, ps, p, R.and_r(oy, Nat.is_eq(p, Nat.add(x, s)), a))),
    b => T.either(n, Bool.or(w, z), Meet(x, y, s, T.Cell{p, q}, t), b,
      +a => meet_n(x, y, s, p, q, t, ps, pt, share_on(x, s, p, t, ps, pt, R.and_l(ox, Nat.is_eq(q, Nat.add(y, s)), a)), last_on(y, s, ps, q, R.and_r(ox, Nat.is_eq(q, Nat.add(y, s)), a))),
      c => T.either(w, z, Meet(x, y, s, T.Cell{p, q}, t), c,
        +a => meet_w(x, y, s, p, q, t, ps, pt, share_on(y, s, q, t, ps, pt, R.and_l(oy, Nat.is_eq(Nat.add(p, t), x), a)), R.and_r(oy, Nat.is_eq(Nat.add(p, t), x), a)),
        +a => meet_s(x, y, s, p, q, t, ps, pt, share_on(x, s, p, t, ps, pt, R.and_l(ox, Nat.is_eq(Nat.add(q, t), y), a)), R.and_r(ox, Nat.is_eq(Nat.add(q, t), y), a)))))

# ---- Moving a touch to the corner ----

def eq_shift2(l: Nat, x: Nat, y: Nat, +s: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(l, y))) -> {Nat.is_eq(Nat.add(y, s), x) == Nat.is_eq(Nat.add(Nat.sub(y, l), s), Nat.sub(x, l)) : Bool}:
  match l x y:
    case 0n +x +y:
      %T.sub_zero(x) : {Nat.is_eq(Nat.add(y, s), x) == Nat.is_eq(Nat.add(Nat.sub(y, 0n), s), _) : Bool}
      %T.sub_zero(y) : {Nat.is_eq(Nat.add(y, s), x) == Nat.is_eq(Nat.add(_, s), x) : Bool}
      {==}
    case 1n++p 0n +y:
      Empty.absurd({Nat.is_eq(Nat.add(y, s), 0n) == Nat.is_eq(Nat.add(Nat.sub(y, 1n+p), s), Nat.sub(0n, 1n+p)) : Bool}, M.clash(a))
    case 1n++p 1n++q 0n:
      Empty.absurd({Nat.is_eq(Nat.add(0n, s), 1n+q) == Nat.is_eq(Nat.add(Nat.sub(0n, 1n+p), s), Nat.sub(1n+q, 1n+p)) : Bool}, M.clash(b))
    case 1n+p 1n+q 1n+r:
      eq_shift2(p, q, r, s, a, b)

def way_shift(+l: Nat, +o: Nat, +x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(o, y)), +c: Yes(Nat.is_le(l, p)), +d: Yes(Nat.is_le(o, q))) ->
    {way(x, y, s, p, q, t) == way(Nat.sub(x, l), Nat.sub(y, o), s, Nat.sub(p, l), Nat.sub(q, o), t) : Maybe<&2, Game.Rot>}:
  %lt_shift(l, x, p, t, a, c) : {way(x, y, s, p, q, t) == M.toward(Bool.and(Bool.and(Nat.is_lt(Nat.sub(y, o), Nat.add(Nat.sub(q, o), t)), Nat.is_lt(Nat.sub(q, o), Nat.add(Nat.sub(y, o), s))), Nat.is_eq(Nat.sub(p, l), Nat.add(Nat.sub(x, l), s))), Bool.and(Bool.and(_, Nat.is_lt(Nat.sub(p, l), Nat.add(Nat.sub(x, l), s))), Nat.is_eq(Nat.sub(q, o), Nat.add(Nat.sub(y, o), s))), Bool.and(Bool.and(Nat.is_lt(Nat.sub(y, o), Nat.add(Nat.sub(q, o), t)), Nat.is_lt(Nat.sub(q, o), Nat.add(Nat.sub(y, o), s))), Nat.is_eq(Nat.add(Nat.sub(p, l), t), Nat.sub(x, l))), Bool.and(Bool.and(_, Nat.is_lt(Nat.sub(p, l), Nat.add(Nat.sub(x, l), s))), Nat.is_eq(Nat.add(Nat.sub(q, o), t), Nat.sub(y, o)))) : Maybe<&2, Game.Rot>}
  %lt_shift(l, p, x, s, c, a) : {way(x, y, s, p, q, t) == M.toward(Bool.and(Bool.and(Nat.is_lt(Nat.sub(y, o), Nat.add(Nat.sub(q, o), t)), Nat.is_lt(Nat.sub(q, o), Nat.add(Nat.sub(y, o), s))), Nat.is_eq(Nat.sub(p, l), Nat.add(Nat.sub(x, l), s))), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), _), Nat.is_eq(Nat.sub(q, o), Nat.add(Nat.sub(y, o), s))), Bool.and(Bool.and(Nat.is_lt(Nat.sub(y, o), Nat.add(Nat.sub(q, o), t)), Nat.is_lt(Nat.sub(q, o), Nat.add(Nat.sub(y, o), s))), Nat.is_eq(Nat.add(Nat.sub(p, l), t), Nat.sub(x, l))), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), _), Nat.is_eq(Nat.add(Nat.sub(q, o), t), Nat.sub(y, o)))) : Maybe<&2, Game.Rot>}
  %lt_shift(o, y, q, t, b, d) : {way(x, y, s, p, q, t) == M.toward(Bool.and(Bool.and(_, Nat.is_lt(Nat.sub(q, o), Nat.add(Nat.sub(y, o), s))), Nat.is_eq(Nat.sub(p, l), Nat.add(Nat.sub(x, l), s))), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), Nat.is_eq(Nat.sub(q, o), Nat.add(Nat.sub(y, o), s))), Bool.and(Bool.and(_, Nat.is_lt(Nat.sub(q, o), Nat.add(Nat.sub(y, o), s))), Nat.is_eq(Nat.add(Nat.sub(p, l), t), Nat.sub(x, l))), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), Nat.is_eq(Nat.add(Nat.sub(q, o), t), Nat.sub(y, o)))) : Maybe<&2, Game.Rot>}
  %lt_shift(o, q, y, s, d, b) : {way(x, y, s, p, q, t) == M.toward(Bool.and(Bool.and(Nat.is_lt(y, Nat.add(q, t)), _), Nat.is_eq(Nat.sub(p, l), Nat.add(Nat.sub(x, l), s))), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), Nat.is_eq(Nat.sub(q, o), Nat.add(Nat.sub(y, o), s))), Bool.and(Bool.and(Nat.is_lt(y, Nat.add(q, t)), _), Nat.is_eq(Nat.add(Nat.sub(p, l), t), Nat.sub(x, l))), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), Nat.is_eq(Nat.add(Nat.sub(q, o), t), Nat.sub(y, o)))) : Maybe<&2, Game.Rot>}
  %eq_shift(l, p, x, s, c, a) : {way(x, y, s, p, q, t) == M.toward(Bool.and(Bool.and(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, s))), _), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), Nat.is_eq(Nat.sub(q, o), Nat.add(Nat.sub(y, o), s))), Bool.and(Bool.and(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, s))), Nat.is_eq(Nat.add(Nat.sub(p, l), t), Nat.sub(x, l))), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), Nat.is_eq(Nat.add(Nat.sub(q, o), t), Nat.sub(y, o)))) : Maybe<&2, Game.Rot>}
  %eq_shift(o, q, y, s, d, b) : {way(x, y, s, p, q, t) == M.toward(Bool.and(Bool.and(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, s))), Nat.is_eq(p, Nat.add(x, s))), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), _), Bool.and(Bool.and(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, s))), Nat.is_eq(Nat.add(Nat.sub(p, l), t), Nat.sub(x, l))), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), Nat.is_eq(Nat.add(Nat.sub(q, o), t), Nat.sub(y, o)))) : Maybe<&2, Game.Rot>}
  %eq_shift2(l, x, p, t, a, c) : {way(x, y, s, p, q, t) == M.toward(Bool.and(Bool.and(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, s))), Nat.is_eq(p, Nat.add(x, s))), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), Nat.is_eq(q, Nat.add(y, s))), Bool.and(Bool.and(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, s))), _), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), Nat.is_eq(Nat.add(Nat.sub(q, o), t), Nat.sub(y, o)))) : Maybe<&2, Game.Rot>}
  %eq_shift2(o, y, q, t, b, d) : {way(x, y, s, p, q, t) == M.toward(Bool.and(Bool.and(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, s))), Nat.is_eq(p, Nat.add(x, s))), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), Nat.is_eq(q, Nat.add(y, s))), Bool.and(Bool.and(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, s))), Nat.is_eq(Nat.add(p, t), x)), Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))), _)) : Maybe<&2, Game.Rot>}
  {==}

# ---- A block of the print beside a machine ----

def port_pos(b: G.Block, y: Yes(L.is_port(b))) -> Yes(Nat.is_lt(0n, G.size(b))):
  match b:
    case G.Factory{mk}:
      Empty.absurd(Yes(Nat.is_lt(0n, G.maker_size(mk))), M.clash(y))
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

def box_l(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat, +h: Yes(within(b, x, y, s))) -> Yes(Nat.is_le(left(b), x)):
  match b:
    case B.Bounds{+x0, +y0, +x1, +y1}:
      R.and_l(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1), R.and_l(Bool.and(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1)), Bool.and(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1)), h))

def box_b(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat, +h: Yes(within(b, x, y, s))) -> Yes(Nat.is_le(low(b), y)):
  match b:
    case B.Bounds{+x0, +y0, +x1, +y1}:
      R.and_l(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1), R.and_r(Bool.and(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1)), Bool.and(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1)), h))

def tile_side(t: G.Tile) -> Nat:
  G.size(G.block_of(t))

# A tile of the squares os lies beside the tile t.
def Near(+os: +List<R.Sq>, +g: T.Cell, +s: Nat) -> Data:
  Sigma<&2, &2, T.Cell, c => M.Both(Yes(T.held(os, c)), Yes(T.beside(g, s, c)))>

def covers_sq(b: B.Bounds, q: G.Tile) -> R.Sq:
  sq(b, q)

def touch_meet(b: B.Bounds, q: G.Tile, t: G.Tile, +iq: Yes(in_box(b, q)), +it: Yes(in_box(b, t)), +pq: Yes(Nat.is_lt(0n, tile_side(q))), +pt: Yes(Nat.is_lt(0n, tile_side(t))), h: Yes(B.is_side(G.touching(moved(q), moved(t))))) ->
    Sigma<&2, &2, T.Cell, c => M.Both(Yes(T.covers(sq(b, q), c)), Yes(T.beside(corner(b, t), tile_side(t), c)))>:
  match b q t:
    case B.Bounds{+x0, +y0, +x1, +y1} G.Tile{+k, +x, +y, rot, item, to, links} G.Tile{+k2, +p2, +q2, rot2, item2, to2, links2}:
      +bb = {B.Bounds{x0, y0, x1, y1} : B.Bounds}
      way_meet(Nat.sub(x, x0), Nat.sub(y, y0), G.size(k), Nat.sub(p2, x0), Nat.sub(q2, y0), G.size(k2), pq, pt,
        (%way_shift(x0, y0, x, y, G.size(k), p2, q2, G.size(k2), box_l(bb, x, y, G.size(k), iq), box_b(bb, x, y, G.size(k), iq), box_l(bb, p2, q2, G.size(k2), it), box_b(bb, p2, q2, G.size(k2), it)) : Yes(B.is_side(_));
         h))

def held_cons(+t: R.Sq, +os: +List<R.Sq>, +c: T.Cell, y: Yes(T.covers(t, c))) -> Yes(T.held(t <> os, c)):
  %Equal.sym(Nat, T.times(t <> os, c), Nat.add(R.bit(T.covers(t, c)), T.times(os, c)), T.times_cons(t, os, c)) : Yes(Nat.is_lt(0n, _))
  T.pos_l(R.bit(T.covers(t, c)), T.times(os, c), T.bit_pos(T.covers(t, c), y))

def held_more(yes: Bool, +t: R.Sq, +os: +List<R.Sq>, +c: T.Cell, +y: Yes(T.held(os, c))) -> Yes(T.held(add_if(yes, t, os), c)):
  match yes:
    case True{}:
      %Equal.sym(Nat, T.times(t <> os, c), Nat.add(R.bit(T.covers(t, c)), T.times(os, c)), T.times_cons(t, os, c)) : Yes(Nat.is_lt(0n, _))
      T.pos_r(R.bit(T.covers(t, c)), T.times(os, c), y)
    case False{}:
      y

def near_more(+yes: Bool, +q: R.Sq, +os: +List<R.Sq>, +g: T.Cell, +s: Nat, n: Near(os, g, s)) -> Near(add_if(yes, q, os), g, s):
  (+c, z) = n
  (a, b) = z
  (c, (held_more(yes, q, os, c, a), b))

def near_first(+q: R.Sq, +os: +List<R.Sq>, +g: T.Cell, +s: Nat, n: Sigma<&2, &2, T.Cell, c => M.Both(Yes(T.covers(q, c)), Yes(T.beside(g, s, c)))>) -> Near(q <> os, g, s):
  (+c, z) = n
  (a, b) = z
  (c, (held_cons(q, os, c, a), b))

def not_or(p: Bool, m: Bool, y: Yes(Bool.not(Bool.or(Bool.not(p), Bool.not(m))))) -> M.Both(Yes(p), Yes(m)):
  match p m:
    case True{} True{}:
      ({==}, {==})
    case True{} False{}:
      Empty.absurd(M.Both(Yes(True{}), Yes(False{})), M.clash(y))
    case False{} m:
      Empty.absurd(M.Both(Yes(False{}), Yes(m)), M.clash(y))

def not_and_e(a: Bool, b: Bool, y: Yes(Bool.not(Bool.and(a, b)))) -> Yes(Bool.or(Bool.not(a), Bool.not(b))):
  match a b:
    case True{} b:
      y
    case False{} b:
      {==}

# If some carrying tile of the print touches t, one of its tiles lies beside t.
def port_near(b0: Bool, +b: B.Bounds, +q: G.Tile, +os: +List<R.Sq>, +t: G.Tile, e: {L.is_port(G.block_of(q)) == b0 : Bool}, +iq: Yes(in_box(b, q)), +it: Yes(in_box(b, t)), +pt: Yes(Nat.is_lt(0n, tile_side(t))), y: Yes(b0), h: Yes(B.is_side(G.touching(moved(q), moved(t))))) ->
    Near(add_if(b0, sq(b, q), os), corner(b, t), tile_side(t)):
  match b0:
    case True{}:
      near_first(sq(b, q), os, corner(b, t), tile_side(t), touch_meet(b, q, t, iq, it, port_pos(G.block_of(q), e), pt, h))
    case False{}:
      Empty.absurd(Near(os, corner(b, t), tile_side(t)), M.clash(y))

def port_go(+b: B.Bounds, +q: G.Tile, +os: +List<R.Sq>, +t: G.Tile, +iq: Yes(in_box(b, q)), +it: Yes(in_box(b, t)), +pt: Yes(Nat.is_lt(0n, tile_side(t))), z: M.Both(Yes(L.is_port(G.block_of(q))), Yes(B.is_side(G.touching(moved(q), moved(t)))))) ->
    Near(add_if(L.is_port(G.block_of(q)), sq(b, q), os), corner(b, t), tile_side(t)):
  (y, h) = z
  port_near(L.is_port(G.block_of(q)), b, q, os, t, {==}, iq, it, pt, y, h)

def near_of(qs: +List<G.Tile>, +b: B.Bounds, +ps: +List<G.Tile>, +t: G.Tile, +i: Yes(all_in(qs, b)), +it: Yes(in_box(b, t)), +pt: Yes(Nat.is_lt(0n, tile_side(t))), n: Yes(Bool.not(V.clear(G.shift(qs), moved(t))))) ->
    Near(picked(qs, Ports{}, ps, b), corner(b, t), tile_side(t)):
  match qs:
    case Nil{}:
      Empty.absurd(Near(Nil{}, corner(b, t), tile_side(t)), M.clash(n))
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, +r}:
      +q = {G.Tile{k, x, y, rot, item, to, links} : G.Tile}
      +m = {V.off_tile(moved(q), moved(t)) : Bool}
      T.either(Bool.not(m), Bool.not(V.clear(G.shift(r), moved(t))), Near(picked(q <> r, Ports{}, ps, b), corner(b, t), tile_side(t)), not_and_e(m, V.clear(G.shift(r), moved(t)), n),
        a => port_go(b, q, picked(r, Ports{}, ps, b), t, R.and_l(in_box(b, q), all_in(r, b), i), it, pt, not_or(L.is_port(k), B.is_side(G.touching(moved(q), moved(t))), a)),
        a => near_more(L.is_port(k), sq(b, q), picked(r, Ports{}, ps, b), corner(b, t), tile_side(t), near_of(r, b, ps, t, R.and_r(in_box(b, q), all_in(r, b), i), it, pt, a)))
