import Base
import ./Game.bend as Game
import ./Arith.bend as A
import ./Place.bend as P
import ./FloorTight.bend as F

# Small logic

def imp(g: Bool, b: Bool) -> Bool:
  match g:
    case False{}:
      True{}
    case True{}:
      b

def mp(g: Bool, -b: Bool, e: P.Yes(imp(g, b)), y: P.Yes(g)) -> P.Yes(b):
  match g:
    case False{}:
      Empty.absurd(P.Yes(b), A.false_true(y))
    case True{}:
      e

def or_l(a: Bool, -b: Bool, x: P.Yes(a)) -> P.Yes(Bool.or(a, b)):
  match a:
    case False{}:
      Empty.absurd(P.Yes(b), A.false_true(x))
    case True{}:
      {==}

def or_r(a: Bool, -b: Bool, y: P.Yes(b)) -> P.Yes(Bool.or(a, b)):
  match a:
    case False{}:
      y
    case True{}:
      {==}

def or_e(a: Bool, -b: Bool, e: P.Yes(Bool.or(a, b))) -> P.Yes(a) | P.Yes(b):
  match a:
    case False{}:
      Inr{e}
    case True{}:
      Inl{{==}}

def nor_l(a: Bool, -b: Bool, n: P.Yes(Bool.not(Bool.or(a, b)))) -> P.Yes(Bool.not(a)):
  match a:
    case False{}:
      {==}
    case True{}:
      n

def nor_r(a: Bool, -b: Bool, n: P.Yes(Bool.not(Bool.or(a, b)))) -> P.Yes(Bool.not(b)):
  match a:
    case False{}:
      n
    case True{}:
      Empty.absurd(P.Yes(Bool.not(b)), A.false_true(n))

def either(-g: Bool, -a: Bool, -b: Bool, d: P.Yes(a) | P.Yes(b), ka: P.Yes(a) -> P.Yes(g),
    kb: P.Yes(b) -> P.Yes(g)) -> P.Yes(g):
  match d:
    case Inl{x}:
      ka(x)
    case Inr{y}:
      kb(y)

def settle(-b: Bool, d: P.Yes(b) | P.Yes(Bool.not(b)), no: P.Yes(Bool.not(b)) -> Empty) -> P.Yes(b):
  match d:
    case Inl{y}:
      y
    case Inr{n}:
      Empty.absurd(P.Yes(b), no(n))

# or(a, or(b, c)) in the two other orders.
def turn_b(a: Bool, b: Bool, -c: Bool, e: P.Yes(Bool.or(a, Bool.or(b, c)))) ->
    P.Yes(Bool.or(b, Bool.or(a, c))):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      e

def turn_c(c: Bool, a: Bool, b: Bool, e: P.Yes(Bool.or(a, Bool.or(b, c)))) ->
    P.Yes(Bool.or(c, Bool.or(a, b))):
  match c a b:
    case True{} _ _:
      {==}
    case False{} True{} _:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      e

def swap(a: Bool, b: Bool, -c: Bool, d: Bool, i: P.Yes(Bool.or(b, Bool.and(a, c))), t: P.Yes(d)) ->
    P.Yes(Bool.or(a, Bool.and(b, d))):
  match a b d:
    case True{} _ _:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      t
    case False{} False{} _:
      i

# Small arithmetic

def below_pick(+n: Nat, +x: Nat, e: P.Yes(Bool.not(Nat.is_le(1n+n, x))),
    d: {Nat.is_le(x, n) == True{} : Bool} | {Nat.is_lt(n, x) == True{} : Bool}) ->
    P.Yes(Nat.is_le(x, n)):
  match d:
    case Inl{y}:
      y
    case Inr{g}:
      Empty.absurd(P.Yes(Nat.is_le(x, n)), P.not_yes(Nat.is_le(1n+n, x), e,
        (%A.lt_succ_le(n, x) : {_ == True{} : Bool}
         g)))

# Not 1 + n or more is n or less.
def below(+n: Nat, +x: Nat, e: P.Yes(Bool.not(Nat.is_le(1n+n, x)))) -> P.Yes(Nat.is_le(x, n)):
  below_pick(n, x, e, A.le_or_gt(x, n))

def above_pick(+m: Nat, +x: Nat, n: P.Yes(Bool.not(Nat.is_le(x, m))),
    d: {Nat.is_lt(m, x) == True{} : Bool} | {Nat.is_le(x, m) == True{} : Bool}) ->
    P.Yes(Nat.is_le(1n+m, x)):
  match d:
    case Inl{g}:
      %A.lt_succ_le(m, x) : {_ == True{} : Bool}
      g
    case Inr{y}:
      Empty.absurd(P.Yes(Nat.is_le(1n+m, x)), P.not_yes(Nat.is_le(x, m), n, y))

# Not m or less is 1 + m or more.
def above(+m: Nat, +x: Nat, n: P.Yes(Bool.not(Nat.is_le(x, m)))) -> P.Yes(Nat.is_le(1n+m, x)):
  above_pick(m, x, n, A.lt_or_ge(m, x))

def lt_succ(+x: Nat, +n: Nat, e: P.Yes(Nat.is_le(x, n))) -> P.Yes(Nat.is_lt(x, 1n+n)):
  %Equal.sym(Bool, Nat.is_lt(x, 1n+n), Nat.is_le(1n+x, 1n+n), A.lt_succ_le(x, 1n+n)) : {_ == True{} : Bool}
  e

def lt1(+x: Nat, +w: Nat, e: P.Yes(Nat.is_le(Nat.add(x, 1n), w))) -> P.Yes(Nat.is_lt(x, w)):
  match x w:
    case 0n 0n:
      e
    case 0n 1n++q:
      {==}
    case 1n++p 0n:
      e
    case 1n++p 1n++q:
      lt1(p, q, e)

def lt2(+x: Nat, +w: Nat, e: P.Yes(Nat.is_le(Nat.add(x, 2n), w))) -> P.Yes(Nat.is_lt(x, w)):
  match x w:
    case 0n 0n:
      e
    case 0n 1n++q:
      {==}
    case 1n++p 0n:
      e
    case 1n++p 1n++q:
      lt2(p, q, e)

def pos2(+x: Nat, +w: Nat, e: P.Yes(Nat.is_le(Nat.add(x, 2n), w))) -> P.Yes(Nat.is_lt(0n, w)):
  match x w:
    case 0n 0n:
      e
    case 0n 1n++q:
      {==}
    case 1n++p 0n:
      e
    case 1n++p 1n++q:
      {==}

def lt_one(+x: Nat) -> P.Yes(Nat.is_lt(x, Nat.add(x, 1n))):
  match x:
    case 0n:
      {==}
    case 1n++p:
      lt_one(p)

def lift(-p: Nat, -q: Nat, d: {p == q : Nat} | P.Yes(Nat.is_lt(p, q))) ->
    {1n+p == 1n+q : Nat} | P.Yes(Nat.is_lt(1n+p, 1n+q)):
  match d:
    case Inl{e}:
      Inl{A.succ_cong(p, q, e)}
    case Inr{y}:
      Inr{y}

# Below 1 + m is m itself or below m.
def pick(+x: Nat, +m: Nat, lt: P.Yes(Nat.is_lt(x, 1n+m))) -> {x == m : Nat} | P.Yes(Nat.is_lt(x, m)):
  match x m:
    case 0n 0n:
      Inl{{==}}
    case 0n 1n++q:
      Inr{{==}}
    case 1n++p 0n:
      Empty.absurd({1n+p == 0n : Nat} | P.Yes(Nat.is_lt(1n+p, 0n)), A.not_lt_zero(p, lt))
    case 1n++p 1n++q:
      lift(p, q, pick(p, q, lt))

def fork(-x: Nat, -m: Nat, -q: Bool, -p: Bool, d: {x == m : Nat} | P.Yes(Nat.is_lt(x, m)),
    here: P.Yes(p), same: {x == m : Nat} -> {q == p : Bool},
    rec: P.Yes(Nat.is_lt(x, m)) -> P.Yes(q)) -> P.Yes(q):
  match d:
    case Inl{e}:
      Equal.trans(Bool, q, p, True{}, same(e), here)
    case Inr{y}:
      rec(y)

def branch(-g: Bool, -x: Nat, -m: Nat, d: {x == m : Nat} | P.Yes(Nat.is_lt(x, m)),
    here: {x == m : Nat} -> P.Yes(g), rec: P.Yes(Nat.is_lt(x, m)) -> P.Yes(g)) -> P.Yes(g):
  match d:
    case Inl{e}:
      here(e)
    case Inr{y}:
      rec(y)

def two_le(+x: Nat, +w: Nat, e: P.Yes(Nat.is_le(Nat.add(x, 2n), w))) -> P.Yes(Nat.is_le(2n, w)):
  A.le_trans(2n, Nat.add(x, 2n), w, A.le_add_l(x, 2n), e)

def div_pick(+w: Nat, +h: Nat, +hi: Nat, +b: Nat, e: P.Yes(Nat.is_le(Nat.mul(w, h), hi)),
    g: P.Yes(Nat.is_lt(hi, Nat.mul(w, 1n+b))),
    d: {Nat.is_lt(h, 1n+b) == True{} : Bool} | {Nat.is_le(1n+b, h) == True{} : Bool}) ->
    P.Yes(Nat.is_lt(h, 1n+b)):
  match d:
    case Inl{y}:
      y
    case Inr{ge}:
      Empty.absurd(P.Yes(Nat.is_lt(h, 1n+b)), A.lt_not_le(hi, Nat.mul(w, 1n+b), g,
        A.le_trans(Nat.mul(w, 1n+b), Nat.mul(w, h), hi, A.mul_le_mul_l(w, 1n+b, h, ge), e)))

# w h is at most hi and w (1 + b) is more, so h is at most b.
def div_bound(+w: Nat, +h: Nat, +hi: Nat, +b: Nat, e: P.Yes(Nat.is_le(Nat.mul(w, h), hi)),
    g: P.Yes(Nat.is_lt(hi, Nat.mul(w, 1n+b)))) -> P.Yes(Nat.is_lt(h, 1n+b)):
  div_pick(w, h, hi, b, e, g, A.lt_or_ge(h, 1n+b))

# x is n, so it is n or more and n or less.
def range_eq(+x: Nat, +n: Nat, +e: P.Yes(Nat.is_eq(x, n))) ->
    P.Yes(Bool.and(Nat.is_le(n, x), Nat.is_le(x, n))):
  %Equal.sym(Nat, x, n, A.eq_of_is_eq(x, n, e)) : P.Yes(Bool.and(Nat.is_le(n, x), Nat.is_le(_, n)))
  %Equal.sym(Nat, x, n, A.eq_of_is_eq(x, n, e)) : P.Yes(Bool.and(Nat.is_le(n, _), Nat.is_le(n, n)))
  P.and_i(Nat.is_le(n, n), Nat.is_le(n, n), A.le_refl(n), A.le_refl(n))

# Geometry on corner coordinates. A smelter has its lower left corner at
# (mx, my) and is 2 by 2; every other tile here is 1 by 1.

# The two squares, of sides e1 and e2, share no cell.
def nov(+x1: Nat, +y1: Nat, +e1: Nat, +x2: Nat, +y2: Nat, +e2: Nat) -> Bool:
  Bool.not(Bool.and(P.crosses(x1, e1, x2, e2), P.crosses(y1, e1, y2, e2)))

# The tile at (tx, ty) shares an edge with the smelter at (mx, my).
def tm(+mx: Nat, +my: Nat, +tx: Nat, +ty: Nat) -> Bool:
  Bool.or(
    Bool.and(Bool.or(Nat.is_eq(Nat.add(tx, 1n), mx), Nat.is_eq(tx, Nat.add(mx, 2n))),
      Bool.and(Nat.is_le(my, ty), Nat.is_le(ty, Nat.add(my, 1n)))),
    Bool.and(Bool.or(Nat.is_eq(Nat.add(ty, 1n), my), Nat.is_eq(ty, Nat.add(my, 2n))),
      Bool.and(Nat.is_le(mx, tx), Nat.is_le(tx, Nat.add(mx, 1n)))))

# The tiles at (x1, y1) and (x2, y2) share an edge.
def tt(+x1: Nat, +y1: Nat, +x2: Nat, +y2: Nat) -> Bool:
  Bool.or(
    Bool.and(Nat.is_eq(y1, y2), Bool.or(Nat.is_eq(Nat.add(x1, 1n), x2), Nat.is_eq(Nat.add(x2, 1n), x1))),
    Bool.and(Nat.is_eq(x1, x2), Bool.or(Nat.is_eq(Nat.add(y1, 1n), y2), Nat.is_eq(Nat.add(y2, 1n), y1))))

# From p to q in one step, or in two over r.
def jn(+px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat) -> Bool:
  Bool.or(tt(px, py, qx, qy), Bool.and(tt(px, py, rx, ry), tt(rx, ry, qx, qy)))

# The smelter m touches p, or touches q or r and that one is reached from p.
def fed(+mx: Nat, +my: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat) -> Bool:
  Bool.or(tm(mx, my, px, py),
    Bool.or(Bool.and(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry)),
      Bool.and(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy))))

# The same for each of the three ports c, s, o.
def feds(+mx: Nat, +my: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat) -> Bool:
  Bool.and(fed(mx, my, cx, cy, sx, sy, ox, oy),
    Bool.and(fed(mx, my, sx, sy, cx, cy, ox, oy), fed(mx, my, ox, oy, cx, cy, sx, sy)))

# (x, y) is in the first or last column or row of the box that starts at
# (lx, ly) and is w wide and h high.
def edge4(+lx: Nat, +w: Nat, +ly: Nat, +h: Nat, +x: Nat, +y: Nat) -> Bool:
  Bool.or(Nat.is_eq(x, lx), Bool.or(Nat.is_eq(Nat.add(x, 1n), Nat.add(lx, w)),
    Bool.or(Nat.is_eq(y, ly), Nat.is_eq(Nat.add(y, 1n), Nat.add(ly, h)))))

def eq2(+u: Nat, +z: Nat, +x: Nat, +y: Nat) -> Bool:
  Bool.and(Nat.is_eq(u, x), Nat.is_eq(z, y))

def is3(+u: Nat, +z: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat) -> Bool:
  Bool.or(eq2(u, z, px, py), Bool.or(eq2(u, z, qx, qy), eq2(u, z, rx, ry)))

# Tiles of the print

# The corner of t is (x, y).
def at(+x: Nat, +y: Nat, +t: Game.Tile) -> Bool:
  eq2(x, y, P.pos(P.X{}, t), P.pos(P.Y{}, t))

# The tile t stands in the first or last column or row of the box of ps.
def on_edge(+ps: +List<Game.Tile>, +t: Game.Tile) -> Bool:
  edge4(P.low(ps, P.X{}), P.span(ps, P.X{}), P.low(ps, P.Y{}), P.span(ps, P.Y{}),
    P.pos(P.X{}, t), P.pos(P.Y{}, t))

# Some tile of ts that moves items has its corner at (x, y).
def helper(ts: +List<Game.Tile>, +x: Nat, +y: Nat) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case +t <> us:
      Bool.or(Bool.and(F.is_belt(t), at(x, y, t)), helper(us, x, y))

# A place on a route: the corner of a tile.
type At is Data:
  At{x: Nat, y: Nat}

def at_x(p: At) -> Nat:
  match p:
    case At{x, y}:
      x

def at_y(p: At) -> Nat:
  match p:
    case At{x, y}:
      y

# The item is at the tile (x, y). It is handed on along `rest`, each time to
# a tile of ps that moves items and touches the one before; the last tile
# touches the smelter at (mx, my).
def path(rest: +List<At>, +ps: +List<Game.Tile>, +mx: Nat, +my: Nat, +x: Nat, +y: Nat) -> Bool:
  match rest:
    case Nil{}:
      tm(mx, my, x, y)
    case +p <> more:
      Bool.and(tt(x, y, at_x(p), at_y(p)),
        Bool.and(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p))))

# One of the routes rs is a path from the tile (px, py) to the smelter.
def finds(rs: +List<+List<At>>, +ps: +List<Game.Tile>, +mx: Nat, +my: Nat, +px: Nat, +py: Nat) -> Bool:
  match rs:
    case Nil{}:
      False{}
    case +r <> more:
      Bool.or(path(r, ps, mx, my, px, py), finds(more, ps, mx, my, px, py))

# The smelter m is joined by a route to each of the ports c, s, o.
def served1(+rs: +List<+List<At>>, +ps: +List<Game.Tile>, +m: Game.Tile, +c: Game.Tile,
    +s: Game.Tile, +o: Game.Tile) -> Bool:
  Bool.and(finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, c), P.pos(P.Y{}, c)),
    Bool.and(finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, s), P.pos(P.Y{}, s)),
      finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, o), P.pos(P.Y{}, o))))

# The flow fact. Coal reaches every running smelter from the coal inlet c,
# sand from the sand inlet s, and its silicon reaches the outlet o, each time
# handed from tile to touching tile along one of the routes rs (for silicon
# the route is read from the outlet back to the smelter).
def served(runs: +List<Game.Tile>, +rs: +List<+List<At>>, +ps: +List<Game.Tile>, +c: Game.Tile,
    +s: Game.Tile, +o: Game.Tile) -> Bool:
  match runs:
    case Nil{}:
      True{}
    case +m <> rest:
      Bool.and(served1(rs, ps, m, c, s, o), served(rest, rs, ps, c, s, o))

# With three tiles that move items, every such tile is a port

# A belt drawn at (x, y), to count that place as a fourth port.
def shadow(x: Nat, y: Nat) -> Game.Tile:
  Game.Tile{Game.Conveyor{}, x, y, Game.East{}, []}

def cross_eq(+p: Nat, +q: Nat, e: P.Yes(P.crosses(p, 1n, q, 1n))) -> P.Yes(Nat.is_eq(p, q)):
  match p q:
    case 0n 0n:
      {==}
    case 0n 1n++b:
      Empty.absurd(P.Yes(Nat.is_eq(0n, 1n+b)), A.not_lt_zero(b, e))
    case 1n++a 0n:
      Empty.absurd(P.Yes(Nat.is_eq(1n+a, 0n)), A.not_lt_zero(a,
        P.and_l(Nat.is_lt(1n+a, Nat.add(0n, 1n)), Nat.is_lt(0n, Nat.add(1n+a, 1n)), e)))
    case 1n++a 1n++b:
      cross_eq(a, b, e)

def unit_cross(+ax: P.Axis, +x: Nat, +t: Game.Tile, kt: P.Yes(F.is_belt(t)),
    e: P.Yes(P.crosses(x, 1n, P.pos(ax, t), P.extent(t)))) -> P.Yes(Nat.is_eq(x, P.pos(ax, t))):
  cross_eq(x, P.pos(ax, t),
    (%F.belt_extent(t, kt) : P.Yes(P.crosses(x, 1n, P.pos(ax, t), _))
     e))

def off_no(+x: Nat, +y: Nat, +t: Game.Tile, +kt: P.Yes(F.is_belt(t)), n: P.Yes(Bool.not(at(x, y, t))),
    +ov: P.Yes(P.overlap(shadow(x, y), t))) -> Empty:
  P.not_yes(at(x, y, t), n,
    P.and_i(Nat.is_eq(x, P.pos(P.X{}, t)), Nat.is_eq(y, P.pos(P.Y{}, t)),
      unit_cross(P.X{}, x, t, kt,
        P.and_l(P.cross(P.X{}, shadow(x, y), t), P.cross(P.Y{}, shadow(x, y), t), ov)),
      unit_cross(P.Y{}, y, t, kt,
        P.and_r(P.cross(P.X{}, shadow(x, y), t), P.cross(P.Y{}, shadow(x, y), t), ov))))

# A belt at another corner than the unit tile t does not overlap t.
def off(+x: Nat, +y: Nat, +t: Game.Tile, +kt: P.Yes(F.is_belt(t)), n: P.Yes(Bool.not(at(x, y, t)))) ->
    P.Yes(Bool.not(P.overlap(shadow(x, y), t))):
  P.not_i(P.overlap(shadow(x, y), t), ov => off_no(x, y, t, kt, n, ov))

def within_one(+x: Nat) -> P.Yes(P.within(x, x, 1n)):
  P.within_i(x, x, 1n, A.le_refl(x), lt_one(x))

def one_hit(w: Bool, y: P.Yes(w)) -> P.Yes(Nat.is_le(1n, Nat.add(P.bit(w), 0n))):
  match w:
    case False{}:
      Empty.absurd(P.Yes(Nat.is_le(1n, 0n)), A.false_true(y))
    case True{}:
      {==}

def hit_one(w: Bool, e: P.Yes(Nat.is_le(1n, Nat.add(P.bit(w), 0n)))) -> P.Yes(w):
  match w:
    case False{}:
      e
    case True{}:
      {==}

# A smelter or belt s that covers the cell of t is counted on t, and back.
def spot_hit(+s: Game.Tile, t: Game.Tile,
    e: P.Yes(F.on(s, 1n+P.pos(P.X{}, t), 1n+P.pos(P.Y{}, t)))) ->
    P.Yes(Nat.is_le(1n, F.hits([F.spot(t)], s))):
  match t:
    case Game.Tile{b, tx, ty, r, ls}:
      one_hit(F.on(s, 1n+tx, 1n+ty), e)

def spot_on(+s: Game.Tile, t: Game.Tile, g: P.Yes(Nat.is_le(1n, F.hits([F.spot(t)], s)))) ->
    P.Yes(F.on(s, 1n+P.pos(P.X{}, t), 1n+P.pos(P.Y{}, t))):
  match t:
    case Game.Tile{b, tx, ty, r, ls}:
      hit_one(F.on(s, 1n+tx, 1n+ty), g)

# A tile that moves items at (x, y) counts for the belt drawn there.
def own(+ps: +List<Game.Tile>, +x: Nat, +y: Nat, +t: Game.Tile,
    +e: P.Yes(Bool.and(F.is_belt(t), at(x, y, t)))) ->
    P.Yes(Nat.is_le(1n, F.weight(F.Port{}, ps, shadow(x, y), t))):
  F.gate_i(F.is_belt(t), F.share(F.Port{}, ps, shadow(x, y), t),
    P.and_l(F.is_belt(t), at(x, y, t), e),
    spot_hit(shadow(x, y), t,
      P.and_i(P.within(1n+x, 1n+P.pos(P.X{}, t), 1n), P.within(1n+y, 1n+P.pos(P.Y{}, t), 1n),
        (%A.eq_of_is_eq(x, P.pos(P.X{}, t),
            P.and_l(Nat.is_eq(x, P.pos(P.X{}, t)), Nat.is_eq(y, P.pos(P.Y{}, t)),
              P.and_r(F.is_belt(t), at(x, y, t), e))) :
           P.Yes(P.within(1n+x, 1n+_, 1n))
         within_one(1n+x)),
        (%A.eq_of_is_eq(y, P.pos(P.Y{}, t),
            P.and_r(Nat.is_eq(x, P.pos(P.X{}, t)), Nat.is_eq(y, P.pos(P.Y{}, t)),
              P.and_r(F.is_belt(t), at(x, y, t), e))) :
           P.Yes(P.within(1n+y, 1n+_, 1n))
         within_one(1n+y)))))

def counts_step(+t: Game.Tile, +us: +List<Game.Tile>, +ps: +List<Game.Tile>, +x: Nat, +y: Nat,
    d: P.Yes(Bool.and(F.is_belt(t), at(x, y, t))) | P.Yes(helper(us, x, y)),
    rec: P.Yes(helper(us, x, y)) -> P.Yes(Nat.is_le(1n, F.across(us, F.Port{}, ps, shadow(x, y))))) ->
    P.Yes(Nat.is_le(1n, Nat.add(F.weight(F.Port{}, ps, shadow(x, y), t),
      F.across(us, F.Port{}, ps, shadow(x, y))))):
  match d:
    case Inl{+e}:
      A.le_trans(1n, F.weight(F.Port{}, ps, shadow(x, y), t),
        Nat.add(F.weight(F.Port{}, ps, shadow(x, y), t), F.across(us, F.Port{}, ps, shadow(x, y))),
        own(ps, x, y, t, e),
        A.le_add_r(F.weight(F.Port{}, ps, shadow(x, y), t), F.across(us, F.Port{}, ps, shadow(x, y))))
    case Inr{h}:
      A.le_trans(1n, F.across(us, F.Port{}, ps, shadow(x, y)),
        Nat.add(F.weight(F.Port{}, ps, shadow(x, y), t), F.across(us, F.Port{}, ps, shadow(x, y))),
        rec(h),
        A.le_add_l(F.weight(F.Port{}, ps, shadow(x, y), t), F.across(us, F.Port{}, ps, shadow(x, y))))

# A place with a tile that moves items counts as a port of its own.
def counts(ts: +List<Game.Tile>, +ps: +List<Game.Tile>, +x: Nat, +y: Nat,
    h: P.Yes(helper(ts, x, y))) ->
    P.Yes(Nat.is_le(1n, F.across(ts, F.Port{}, ps, shadow(x, y)))):
  match ts:
    case Nil{}:
      Empty.absurd(P.Yes(Nat.is_le(1n, 0n)), A.false_true(h))
    case +t <> +us:
      counts_step(t, us, ps, x, y,
        or_e(Bool.and(F.is_belt(t), at(x, y, t)), helper(us, x, y), h),
        g => counts(us, ps, x, y, g))

# Four different places with tiles that move items, but only three such tiles.
def crowd(+ps: +List<Game.Tile>, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile, +x: Nat, +y: Nat,
    +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +few: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),
    h: P.Yes(helper(ps, x, y)),
    +n: P.Yes(Bool.not(Bool.or(at(x, y, c), Bool.or(at(x, y, s), at(x, y, o)))))) -> Empty:
  A.false_true(
    A.le_trans(4n, F.sum(ps, F.Belts{}, ps), 3n,
      (%F.port_belts(ps, ps) : P.Yes(Nat.is_le(4n, _))
       F.tallied([shadow(x, y), c, s, o], F.Port{}, ps, 1n, ps,
         P.and_i(P.apart([c, s, o], shadow(x, y)), P.separate([c, s, o]),
           P.and_i(Bool.not(P.overlap(shadow(x, y), c)), P.apart([s, o], shadow(x, y)),
             off(x, y, c, kc, nor_l(at(x, y, c), Bool.or(at(x, y, s), at(x, y, o)), n)),
             P.and_i(Bool.not(P.overlap(shadow(x, y), s)), P.apart([o], shadow(x, y)),
               off(x, y, s, ks, nor_l(at(x, y, s), at(x, y, o),
                 nor_r(at(x, y, c), Bool.or(at(x, y, s), at(x, y, o)), n))),
               P.and_i(Bool.not(P.overlap(shadow(x, y), o)), True{},
                 off(x, y, o, ko, nor_r(at(x, y, s), at(x, y, o),
                   nor_r(at(x, y, c), Bool.or(at(x, y, s), at(x, y, o)), n))),
                 {==}))),
           apart_ports),
         P.and_i(Nat.is_le(1n, F.across(ps, F.Port{}, ps, shadow(x, y))),
           F.enough([c, s, o], F.Port{}, ps, 1n, ps),
           counts(ps, ps, x, y, h), ported))),
      few))

# If the print has at most three tiles that move items and c, s, o are three
# of them, a tile that moves items stands where c, s or o stands.
def spot_port(+ps: +List<Game.Tile>, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile, +x: Nat, +y: Nat,
    +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +few: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),
    h: P.Yes(helper(ps, x, y))) ->
    P.Yes(Bool.or(at(x, y, c), Bool.or(at(x, y, s), at(x, y, o)))):
  settle(Bool.or(at(x, y, c), Bool.or(at(x, y, s), at(x, y, o))),
    P.decide(Bool.or(at(x, y, c), Bool.or(at(x, y, s), at(x, y, o)))),
    n => crowd(ps, c, s, o, x, y, kc, ks, ko, apart_ports, ported, few, h, n))
