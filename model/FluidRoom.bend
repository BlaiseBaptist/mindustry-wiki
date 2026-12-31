import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./FloorRoom.bend as R
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenPour.bend as Gp
import ./GenWet.bend as Wet
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./Timing.bend as T

# How many tiles a print with pipes takes at least: its makers, nodes, carrying
# blocks and pipes don't overlap and all lie in its box, so the tiles they cover
# add up. Written by explore/fluids/proof/pre.py from room.src. The part about
# boxes is from FloorGround of claude/bend2-floor (e92e5fc3), which needs more
# files than this one.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- From FloorGround: a tile as a square of its box ----

def sub_zero(w: Nat) -> {w == Nat.sub(w, 0n) : Nat}:
  match w:
    case 0n:
      {==}
    case 1n+p:
      {==}

def lt_shift(l: Nat, x: Nat, y: Nat, +s: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(l, y))) -> {Nat.is_lt(x, Nat.add(y, s)) == Nat.is_lt(Nat.sub(x, l), Nat.add(Nat.sub(y, l), s)) : Bool}:
  match l x y:
    case 0n +x +y:
      %sub_zero(x) : {Nat.is_lt(x, Nat.add(y, s)) == Nat.is_lt(_, Nat.add(Nat.sub(y, 0n), s)) : Bool}
      %sub_zero(y) : {Nat.is_lt(x, Nat.add(y, s)) == Nat.is_lt(x, Nat.add(_, s)) : Bool}
      {==}
    case 1n++p 0n +y:
      Empty.absurd({Nat.is_lt(0n, Nat.add(y, s)) == Nat.is_lt(Nat.sub(0n, 1n+p), Nat.add(Nat.sub(y, 1n+p), s)) : Bool}, M.clash(a))
    case 1n++p 1n++q 0n:
      Empty.absurd({Nat.is_lt(1n+q, Nat.add(0n, s)) == Nat.is_lt(Nat.sub(1n+q, 1n+p), Nat.add(Nat.sub(0n, 1n+p), s)) : Bool}, M.clash(b))
    case 1n+p 1n+q 1n+r:
      lt_shift(p, q, r, s, a, b)

def le_shift(l: Nat, x: Nat, r: Nat, +s: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(Nat.add(x, s), r))) -> Yes(Nat.is_le(Nat.add(Nat.sub(x, l), s), Nat.sub(r, l))):
  match l x r:
    case 0n +x +r:
      %sub_zero(x) : Yes(Nat.is_le(Nat.add(_, s), Nat.sub(r, 0n)))
      %sub_zero(r) : Yes(Nat.is_le(Nat.add(x, s), _))
      b
    case 1n++p 0n +r:
      Empty.absurd(Yes(Nat.is_le(Nat.add(Nat.sub(0n, 1n+p), s), Nat.sub(r, 1n+p))), M.clash(a))
    case 1n++p 1n++q 0n:
      Empty.absurd(Yes(Nat.is_le(Nat.add(Nat.sub(1n+q, 1n+p), s), Nat.sub(0n, 1n+p))), M.clash(b))
    case 1n+p 1n+q 1n+t:
      le_shift(p, q, t, s, a, b)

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

def sq(b: B.Bounds, t: G.Tile) -> R.Sq:
  match b t:
    case B.Bounds{x0, y0, x1, y1} G.Tile{k, x, y, rot, item, to, links}:
      R.Sq{Nat.sub(x, x0), Nat.sub(y, y0), G.size(k)}

def moved(t: G.Tile) -> G.Tile:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      G.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}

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

# ---- The squares of a list of tiles ----

def squares(ts: +List<G.Tile>, +b: B.Bounds) -> +List<R.Sq>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      sq(b, t) <> squares(r, b)

def app(a: +List<G.Tile>, b: +List<G.Tile>) -> +List<G.Tile>:
  List.append(&2, G.Tile, a, b)

def shift_app(a: +List<G.Tile>, +b: +List<G.Tile>) -> {G.shift(app(a, b)) == app(G.shift(a), G.shift(b)) : +List<G.Tile>}:
  match a:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, +r}:
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => moved(G.Tile{k, x, y, rot, item, to, links}) <> z, G.shift(app(r, b)), app(G.shift(r), G.shift(b)), shift_app(r, b))

def app_app(a: +List<G.Tile>, +b: +List<G.Tile>, +c: +List<G.Tile>) -> {app(app(a, b), c) == app(a, app(b, c)) : +List<G.Tile>}:
  match a:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => t <> z, app(app(r, b), c), app(r, app(b, c)), app_app(r, b, c))

def all_app(a: +List<G.Tile>, +c: +List<G.Tile>, +b: B.Bounds, +x: Yes(all_in(a, b)), +y: Yes(all_in(c, b))) -> Yes(all_in(app(a, c), b)):
  match a:
    case Nil{}:
      y
    case Con{+t, +r}:
      R.and_i(in_box(b, t), all_in(app(r, c), b), R.and_l(in_box(b, t), all_in(r, b), x), all_app(r, c, b, R.and_r(in_box(b, t), all_in(r, b), x), y))

def clear_sq(ts: +List<G.Tile>, +t: G.Tile, +b: B.Bounds, +h: Yes(in_box(b, t)), +i: Yes(all_in(ts, b)), +c: Yes(G.clear_of(G.shift(ts), moved(t)))) -> Yes(R.clear(squares(ts, b), sq(b, t))):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, +r}:
      +u = {G.Tile{k, x, y, rot, item, to, links} : G.Tile}
      +o = {Bool.not(G.overlap(moved(t), moved(u))) : Bool}
      R.and_i(Bool.not(R.meets(sq(b, t), sq(b, u))), R.clear(squares(r, b), sq(b, t)),
        (%meets_same(b, t, u, h, R.and_l(in_box(b, u), all_in(r, b), i)) : Yes(Bool.not(_)); R.and_l(o, G.clear_of(G.shift(r), moved(t)), c)),
        clear_sq(r, t, b, h, R.and_r(in_box(b, u), all_in(r, b), i), R.and_r(o, G.clear_of(G.shift(r), moved(t)), c)))

def apart_sq(ts: +List<G.Tile>, +b: B.Bounds, +i: Yes(all_in(ts, b)), +c: Yes(G.apart(G.shift(ts)))) -> Yes(R.apart(squares(ts, b))):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, +r}:
      +u = {G.Tile{k, x, y, rot, item, to, links} : G.Tile}
      +n = {G.clear_of(G.shift(r), moved(u)) : Bool}
      R.and_i(R.clear(squares(r, b), sq(b, u)), R.apart(squares(r, b)),
        clear_sq(r, u, b, R.and_l(in_box(b, u), all_in(r, b), i), R.and_r(in_box(b, u), all_in(r, b), i), R.and_l(n, G.apart(G.shift(r)), c)),
        apart_sq(r, b, R.and_r(in_box(b, u), all_in(r, b), i), R.and_r(n, G.apart(G.shift(r)), c)))

def inside_sq(ts: +List<G.Tile>, +b: B.Bounds, +i: Yes(all_in(ts, b))) -> Yes(R.inside(squares(ts, b), wide(b), high(b))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      R.and_i(R.lies(sq(b, t), wide(b), high(b)), R.inside(squares(r, b), wide(b), high(b)), sq_lies(b, t, R.and_l(in_box(b, t), all_in(r, b), i)), inside_sq(r, b, R.and_r(in_box(b, t), all_in(r, b), i)))

# ---- The tiles that blocks cover ----

def mass(ts: +List<G.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{G.Tile{+k, x, y, rot, item, to, links}, r}:
      Nat.add(Nat.mul(G.size(k), G.size(k)), mass(r))

def mass_sq(ts: +List<G.Tile>, b: B.Bounds) -> {R.area(squares(ts, b)) == mass(ts) : Nat}:
  match ts b:
    case Nil{} b:
      {==}
    case Con{G.Tile{+k, x, y, rot, item, to, links}, +r} B.Bounds{+x0, +y0, +x1, +y1}:
      Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(G.size(k), G.size(k)), z), R.area(squares(r, B.Bounds{x0, y0, x1, y1})), mass(r), mass_sq(r, B.Bounds{x0, y0, x1, y1}))

def mass_app(a: +List<G.Tile>, +b: +List<G.Tile>) -> {mass(app(a, b)) == Nat.add(mass(a), mass(b)) : Nat}:
  match a:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, x, y, rot, item, to, links}, +r}:
      +s = {Nat.mul(G.size(k), G.size(k)) : Nat}
      %Equal.sym(Nat, mass(app(r, b)), Nat.add(mass(r), mass(b)), mass_app(r, b)) : {Nat.add(s, _) == Nat.add(Nat.add(s, mass(r)), mass(b)) : Nat}
      Equal.sym(Nat, Nat.add(Nat.add(s, mass(r)), mass(b)), Nat.add(s, Nat.add(mass(r), mass(b))), A.add_assoc(s, mass(r), mass(b)))

# Blocks that don't overlap cover no more tiles than their box has.
def fits(+ts: +List<G.Tile>, +b: B.Bounds, +i: Yes(all_in(ts, b)), +c: Yes(G.apart(G.shift(ts)))) -> T.Le(mass(ts), Nat.mul(wide(b), high(b))):
  +w = {wide(b) : Nat}
  +h = {high(b) : Nat}
  +qs = {squares(ts, b) : +List<R.Sq>}
  %mass_sq(ts, b) : T.Le(_, Nat.mul(w, h))
  %R.weigh_ones(qs, w, h, inside_sq(ts, b, i)) : T.Le(_, Nat.mul(w, h))
  %R.total_ones(w) : T.Le(R.weigh(qs, R.ones(w), R.ones(h)), Nat.mul(_, h))
  %R.total_ones(h) : T.Le(R.weigh(qs, R.ones(w), R.ones(h)), Nat.mul(R.total(R.ones(w)), _))
  R.packed(qs, R.ones(w), R.ones(h), apart_sq(ts, b, i, c))

def area_is(b: B.Bounds) -> {Nat.mul(wide(b), high(b)) == F.area_of(b) : Nat}:
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      {==}

# ---- A print and its pipes ----

def tiles_in(ps: +List<W.Pipes>, +ts: +List<G.Tile>, +b: B.Bounds, +h: Yes(all_in(ts, b))) -> Yes(all_in(ts, W.around_all(ps, b))):
  match ps:
    case Nil{}:
      h
    case Con{W.Laid{+k, +x, +y, +rot, +to}, +r}:
      all_wider(ts, W.around_all(r, b), x, y, G.size(W.foot_block(k)), tiles_in(r, ts, b, h))

def feet_in(ps: +List<W.Pipes>, +b: B.Bounds) -> Yes(all_in(W.feet(ps), W.around_all(ps, b))):
  match ps:
    case Nil{}:
      {==}
    case Con{W.Laid{+k, +x, +y, +rot, +to}, +r}:
      +c = {W.around_all(r, b) : B.Bounds}
      +s = {G.size(W.foot_block(k)) : Nat}
      R.and_i(within(B.widen(c, x, y, s), x, y, s), all_in(W.feet(r), B.widen(c, x, y, s)), within_new(c, x, y, s), all_wider(W.feet(r), c, x, y, s, feet_in(r, b)))

# The pipes and the blocks of a print whose pipes are laid as they should.
def whole(+ps: +List<W.Pipes>, +ts: +List<G.Tile>, +more: +List<G.Tile>, +h: Yes(G.apart(app(G.shift(W.feet(ps)), app(G.shift(ts), more))))) -> T.Le(Nat.add(mass(W.feet(ps)), mass(ts)), F.area_of(W.around_all(ps, L.bounds(ts)))):
  +fs = {W.feet(ps) : +List<G.Tile>}
  +b = {W.around_all(ps, L.bounds(ts)) : B.Bounds}
  %mass_app(fs, ts) : T.Le(_, F.area_of(b))
  %area_is(b) : T.Le(mass(app(fs, ts)), _)
  fits(app(fs, ts), b, all_app(fs, ts, b, feet_in(ps, L.bounds(ts)), tiles_in(ps, ts, L.bounds(ts), in_bounds(ts))),
    (%Equal.sym(+List<G.Tile>, G.shift(app(fs, ts)), app(G.shift(fs), G.shift(ts)), shift_app(fs, ts)) : Yes(G.apart(_))
      Z.apart_front(app(G.shift(fs), G.shift(ts)), more, (%Equal.sym(+List<G.Tile>, app(app(G.shift(fs), G.shift(ts)), more), app(G.shift(fs), app(G.shift(ts), more)), app_app(G.shift(fs), G.shift(ts), more)) : Yes(G.apart(_))
        h))))

def pipe_side(k: W.Pipe) -> T.Le(1n, Nat.mul(G.size(W.foot_block(k)), G.size(W.foot_block(k)))):
  match k:
    case W.Box{}:
      {==}
    case W.Tank{}:
      {==}
    case W.Conduit{}:
      {==}
    case W.Pulse{}:
      {==}
    case W.Plated{}:
      {==}
    case W.Near{}:
      {==}
    case W.Far{}:
      {==}
    case W.Hub{}:
      {==}
    case W.Cross{}:
      {==}

# A print with a pipe has a tile for it.
def one_pipe(ps: +List<W.Pipes>, +some: Yes(Nat.is_lt(0n, List.length(&2, W.Pipes, ps)))) -> T.Le(1n, mass(W.feet(ps))):
  match ps:
    case Nil{}:
      Empty.absurd(T.Le(1n, 0n), M.clash(some))
    case Con{W.Laid{+k, +x, +y, +rot, +to}, +r}:
      +a = {Nat.mul(G.size(W.foot_block(k)), G.size(W.foot_block(k))) : Nat}
      A.le_trans(1n, a, Nat.add(a, mass(W.feet(r))), pipe_side(k), A.le_add_r(a, mass(W.feet(r))))

# ---- What stands in the print ----

# Every maker has s tiles a side.
def sided(b: G.Block, +s: Nat) -> Bool:
  match b:
    case G.Factory{k}:
      Nat.is_eq(G.maker_size(k), s)
    case o:
      True{}

def all_sided(ts: +List<G.Tile>, +s: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{G.Tile{k, x, y, rot, item, to, links}, r}:
      sided(k, s) && all_sided(r, s)

# Blocks of kind j (KilnSize.kind: 0 makers, 1 nodes, 2 carrying blocks).
def held(+j: Nat, ts: +List<G.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{G.Tile{k, x, y, rot, item, to, links}, r}:
      Nat.add(M.ones(Z.kind(j, k)), held(j, r))

def own(+s: Nat, +b: G.Block) -> Nat:
  Nat.add(Nat.mul(M.ones(Z.kind(0n, b)), Nat.mul(s, s)), Nat.add(M.ones(Z.kind(1n, b)), M.ones(Z.kind(2n, b))))

def own_most(+s: Nat, b: G.Block, +y: Yes(sided(b, s))) -> T.Le(own(s, b), Nat.mul(G.size(b), G.size(b))):
  match b:
    case G.Factory{+k}:
      %Equal.sym(Nat, G.maker_size(k), s, A.eq_of_is_eq(G.maker_size(k), s, y)) : T.Le(Nat.add(Nat.mul(1n, Nat.mul(s, s)), 0n), Nat.mul(_, _))
      T.lin(T.Claim{T.Plus{T.Times{1n, T.V{0n}}, T.K{0n}}, T.V{0n}}, [], [Nat.mul(s, s)], Unit{}, {==})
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

def counted(ts: +List<G.Tile>, +s: Nat, +y: Yes(all_sided(ts, s))) -> T.Le(Nat.add(Nat.mul(held(0n, ts), Nat.mul(s, s)), Nat.add(held(1n, ts), held(2n, ts))), mass(ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y2, +rot, +item, +to, +links}, +r}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{7n}, T.V{8n}}}, T.Claim{T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.V{3n}}}, T.V{5n}}, T.Claim{T.Plus{T.V{8n}, T.Plus{T.V{2n}, T.V{4n}}}, T.V{6n}}], [Nat.mul(Nat.add(M.ones(Z.kind(0n, k)), held(0n, r)), Nat.mul(s, s)), M.ones(Z.kind(1n, k)), held(1n, r), M.ones(Z.kind(2n, k)), held(2n, r), Nat.mul(G.size(k), G.size(k)), mass(r), Nat.mul(M.ones(Z.kind(0n, k)), Nat.mul(s, s)), Nat.mul(held(0n, r), Nat.mul(s, s))], (A.le_of_eq(Nat.mul(Nat.add(M.ones(Z.kind(0n, k)), held(0n, r)), Nat.mul(s, s)), Nat.add(Nat.mul(M.ones(Z.kind(0n, k)), Nat.mul(s, s)), Nat.mul(held(0n, r), Nat.mul(s, s))), A.add_mul(M.ones(Z.kind(0n, k)), held(0n, r), Nat.mul(s, s))), (own_most(s, k, M.left(sided(k, s), all_sided(r, s), y)), (counted(r, s, M.right(sided(k, s), all_sided(r, s), y)), Unit{}))), {==})

# What covers a place is counted.
def there_go(a: Bool, c: Bool, +j: Nat, +r: +List<G.Tile>, +x: Nat, +y: Nat, h: Yes((a && c) || Z.has(j, r, x, y)), rec: Yes(Z.has(j, r, x, y)) -> T.Le(1n, held(j, r))) -> T.Le(1n, Nat.add(M.ones(a), held(j, r))):
  match a c:
    case True{} c:
      A.zero_le(held(j, r))
    case False{} c:
      rec(h)

def there(ts: +List<G.Tile>, +j: Nat, +x: Nat, +y: Nat, +h: Yes(Z.has(j, ts, x, y))) -> T.Le(1n, held(j, ts)):
  match ts:
    case Nil{}:
      Empty.absurd(T.Le(1n, 0n), M.clash(h))
    case Con{G.Tile{+k, +p, +q, +rot, +item, +to, +links}, +r}:
      there_go(Z.kind(j, k), G.covers(G.Tile{k, p, q, rot, item, to, links}, x, y), j, r, x, y, h, u => there(r, j, x, y, u))
