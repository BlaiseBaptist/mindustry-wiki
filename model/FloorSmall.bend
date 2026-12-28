# Small prints: the least area for three and four running smelters.
#   three_need_eighteen     no print with three running smelters in 16 or 17 tiles
#   four_need_twenty_two    none with four in 20 or 21 tiles
#   four_not_twenty_three   and none in 23 (four smelters alone do not fit)
#
# Each proof reduces the claim to corner coordinates in a box at the origin
# and lets the kernel run loops over every placement of the smelters and the
# three ports. The kernel gives up on one long run, so the loops are run once
# for each box and each corner of the first smelter (the defs named *_l_*)
# and a table of case splits (*_tab) picks the run for a given print.
#
# This file is put together by explore/fable-floor/small/build.sh: the lemmas
# up to `spot_port` are written by hand, the rest by the scripts there. Names:
# p3, p4 are loops over smelters alone, f3, f4 over smelters and ports.
#
# The one fact about item flow is the argument `routed`: if the print has at
# most three tiles that move items, then coal, sand and silicon pass between
# each running smelter and the ports from tile to touching tile.
import Base
import ./Game.bend as Game
import ./Arith.bend as A
import ./Place.bend as P
import ./Floor.bend as F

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
# Routes over the three ports

# As `path`, but every tile on the way stands on one of p, q, r.
def path3(rest: +List<At>, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat, +mx: Nat,
    +my: Nat, +x: Nat, +y: Nat) -> Bool:
  match rest:
    case Nil{}:
      tm(mx, my, x, y)
    case +p <> more:
      Bool.and(tt(x, y, at_x(p), at_y(p)),
        Bool.and(is3(at_x(p), at_y(p), px, py, qx, qy, rx, ry),
          path3(more, px, py, qx, qy, rx, ry, mx, my, at_x(p), at_y(p))))

def narrow_c(rest: +List<At>, +ps: +List<Game.Tile>, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +few: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),
    +mx: Nat, +my: Nat, +x: Nat, +y: Nat, +w: P.Yes(path(rest, ps, mx, my, x, y))) ->
    P.Yes(path3(rest, P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), mx, my, x, y)):
  match rest:
    case Nil{}:
      w
    case +p <> +more:
      P.and_i(tt(x, y, at_x(p), at_y(p)),
        Bool.and(is3(at_x(p), at_y(p), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o)), path3(more, P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), mx, my, at_x(p), at_y(p))),
        P.and_l(tt(x, y, at_x(p), at_y(p)), Bool.and(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p))), w),
        P.and_i(is3(at_x(p), at_y(p), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o)), path3(more, P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), mx, my, at_x(p), at_y(p)),
          spot_port(ps, c, s, o, at_x(p), at_y(p), kc, ks, ko, apart_ports, ported, few,
            P.and_l(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p)),
              P.and_r(tt(x, y, at_x(p), at_y(p)), Bool.and(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p))), w))),
          narrow_c(more, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, mx, my, at_x(p), at_y(p),
            P.and_r(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p)),
              P.and_r(tt(x, y, at_x(p), at_y(p)), Bool.and(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p))), w)))))

def narrow_s(rest: +List<At>, +ps: +List<Game.Tile>, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +few: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),
    +mx: Nat, +my: Nat, +x: Nat, +y: Nat, +w: P.Yes(path(rest, ps, mx, my, x, y))) ->
    P.Yes(path3(rest, P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, o), P.pos(P.Y{}, o), mx, my, x, y)):
  match rest:
    case Nil{}:
      w
    case +p <> +more:
      P.and_i(tt(x, y, at_x(p), at_y(p)),
        Bool.and(is3(at_x(p), at_y(p), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, o), P.pos(P.Y{}, o)), path3(more, P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, o), P.pos(P.Y{}, o), mx, my, at_x(p), at_y(p))),
        P.and_l(tt(x, y, at_x(p), at_y(p)), Bool.and(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p))), w),
        P.and_i(is3(at_x(p), at_y(p), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, o), P.pos(P.Y{}, o)), path3(more, P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, o), P.pos(P.Y{}, o), mx, my, at_x(p), at_y(p)),
          turn_b(at(at_x(p), at_y(p), c), at(at_x(p), at_y(p), s), at(at_x(p), at_y(p), o),
            spot_port(ps, c, s, o, at_x(p), at_y(p), kc, ks, ko, apart_ports, ported, few,
            P.and_l(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p)),
              P.and_r(tt(x, y, at_x(p), at_y(p)), Bool.and(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p))), w)))),
          narrow_s(more, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, mx, my, at_x(p), at_y(p),
            P.and_r(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p)),
              P.and_r(tt(x, y, at_x(p), at_y(p)), Bool.and(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p))), w)))))

def narrow_o(rest: +List<At>, +ps: +List<Game.Tile>, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +few: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),
    +mx: Nat, +my: Nat, +x: Nat, +y: Nat, +w: P.Yes(path(rest, ps, mx, my, x, y))) ->
    P.Yes(path3(rest, P.pos(P.X{}, o), P.pos(P.Y{}, o), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), mx, my, x, y)):
  match rest:
    case Nil{}:
      w
    case +p <> +more:
      P.and_i(tt(x, y, at_x(p), at_y(p)),
        Bool.and(is3(at_x(p), at_y(p), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s)), path3(more, P.pos(P.X{}, o), P.pos(P.Y{}, o), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), mx, my, at_x(p), at_y(p))),
        P.and_l(tt(x, y, at_x(p), at_y(p)), Bool.and(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p))), w),
        P.and_i(is3(at_x(p), at_y(p), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s)), path3(more, P.pos(P.X{}, o), P.pos(P.Y{}, o), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), mx, my, at_x(p), at_y(p)),
          turn_c(at(at_x(p), at_y(p), o), at(at_x(p), at_y(p), c), at(at_x(p), at_y(p), s),
            spot_port(ps, c, s, o, at_x(p), at_y(p), kc, ks, ko, apart_ports, ported, few,
            P.and_l(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p)),
              P.and_r(tt(x, y, at_x(p), at_y(p)), Bool.and(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p))), w)))),
          narrow_o(more, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, mx, my, at_x(p), at_y(p),
            P.and_r(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p)),
              P.and_r(tt(x, y, at_x(p), at_y(p)), Bool.and(helper(ps, at_x(p), at_y(p)), path(more, ps, mx, my, at_x(p), at_y(p))), w)))))

# Which of the three ports a tile of a route stands on.
type Stop is Data:
  First{}
  Second{}
  Third{}

def sel(v: Stop, a: Nat, b: Nat, c: Nat) -> Nat:
  match v:
    case First{}:
      a
    case Second{}:
      b
    case Third{}:
      c

# The port v is reached from p in at most two steps.
def near(v: Stop, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat) -> Bool:
  match v:
    case First{}:
      True{}
    case Second{}:
      jn(px, py, qx, qy, rx, ry)
    case Third{}:
      jn(px, py, rx, ry, qx, qy)

def step_q(v: Stop, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat, i: P.Yes(near(v, px, py, qx, qy, rx, ry)),
    t: P.Yes(tt(sel(v, px, qx, rx), sel(v, py, qy, ry), qx, qy))) -> P.Yes(jn(px, py, qx, qy, rx, ry)):
  match v:
    case First{}:
      or_l(tt(px, py, qx, qy), Bool.and(tt(px, py, rx, ry), tt(rx, ry, qx, qy)), t)
    case Second{}:
      i
    case Third{}:
      swap(tt(px, py, qx, qy), tt(px, py, rx, ry), tt(qx, qy, rx, ry), tt(rx, ry, qx, qy), i, t)

def step_r(v: Stop, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat, i: P.Yes(near(v, px, py, qx, qy, rx, ry)),
    t: P.Yes(tt(sel(v, px, qx, rx), sel(v, py, qy, ry), rx, ry))) -> P.Yes(jn(px, py, rx, ry, qx, qy)):
  match v:
    case First{}:
      or_l(tt(px, py, rx, ry), Bool.and(tt(px, py, qx, qy), tt(qx, qy, rx, ry)), t)
    case Second{}:
      swap(tt(px, py, rx, ry), tt(px, py, qx, qy), tt(rx, ry, qx, qy), tt(qx, qy, rx, ry), i, t)
    case Third{}:
      i

# A port reached from p that touches the smelter feeds it.
def last(v: Stop, +mx: Nat, +my: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat, i: P.Yes(near(v, px, py, qx, qy, rx, ry)),
    t: P.Yes(tm(mx, my, sel(v, px, qx, rx), sel(v, py, qy, ry)))) ->
    P.Yes(fed(mx, my, px, py, qx, qy, rx, ry)):
  match v:
    case First{}:
      or_l(tm(mx, my, px, py),
        Bool.or(Bool.and(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry)),
          Bool.and(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy))), t)
    case Second{}:
      or_r(tm(mx, my, px, py),
        Bool.or(Bool.and(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry)),
          Bool.and(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy))),
        or_l(Bool.and(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry)),
          Bool.and(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy)),
          P.and_i(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry), t, i)))
    case Third{}:
      or_r(tm(mx, my, px, py),
        Bool.or(Bool.and(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry)),
          Bool.and(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy))),
        or_r(Bool.and(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry)),
          Bool.and(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy)),
          P.and_i(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy), t, i)))

# The next tile (u, z) of a route stands on p, q or r; in each case the step
# from (a, b) to it is a step to that port.
def which(-g: Bool, +a: Nat, +b: Nat, +u: Nat, +z: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat,
    d: P.Yes(eq2(u, z, px, py)) | (P.Yes(eq2(u, z, qx, qy)) | P.Yes(eq2(u, z, rx, ry))),
    +t: P.Yes(tt(a, b, u, z)),
    kp: {u == px : Nat} -> {z == py : Nat} -> P.Yes(g),
    kq: {u == qx : Nat} -> {z == qy : Nat} -> P.Yes(tt(a, b, qx, qy)) -> P.Yes(g),
    kr: {u == rx : Nat} -> {z == ry : Nat} -> P.Yes(tt(a, b, rx, ry)) -> P.Yes(g)) -> P.Yes(g):
  match d:
    case Inl{+e}:
      kp(A.eq_of_is_eq(u, px, P.and_l(Nat.is_eq(u, px), Nat.is_eq(z, py), e)),
        A.eq_of_is_eq(z, py, P.and_r(Nat.is_eq(u, px), Nat.is_eq(z, py), e)))
    case Inr{f}:
      match f:
        case Inl{+e}:
          kq(A.eq_of_is_eq(u, qx, P.and_l(Nat.is_eq(u, qx), Nat.is_eq(z, qy), e)),
            A.eq_of_is_eq(z, qy, P.and_r(Nat.is_eq(u, qx), Nat.is_eq(z, qy), e)),
            (%A.eq_of_is_eq(z, qy, P.and_r(Nat.is_eq(u, qx), Nat.is_eq(z, qy), e)) : P.Yes(tt(a, b, qx, _))
             %A.eq_of_is_eq(u, qx, P.and_l(Nat.is_eq(u, qx), Nat.is_eq(z, qy), e)) : P.Yes(tt(a, b, _, z))
             t))
        case Inr{+e}:
          kr(A.eq_of_is_eq(u, rx, P.and_l(Nat.is_eq(u, rx), Nat.is_eq(z, ry), e)),
            A.eq_of_is_eq(z, ry, P.and_r(Nat.is_eq(u, rx), Nat.is_eq(z, ry), e)),
            (%A.eq_of_is_eq(z, ry, P.and_r(Nat.is_eq(u, rx), Nat.is_eq(z, ry), e)) : P.Yes(tt(a, b, rx, _))
             %A.eq_of_is_eq(u, rx, P.and_l(Nat.is_eq(u, rx), Nat.is_eq(z, ry), e)) : P.Yes(tt(a, b, _, z))
             t))

def or3_e(a: Bool, b: Bool, -c: Bool, e: P.Yes(Bool.or(a, Bool.or(b, c)))) ->
    P.Yes(a) | (P.Yes(b) | P.Yes(c)):
  match a:
    case False{}:
      Inr{or_e(b, c, e)}
    case True{}:
      Inl{{==}}

# A route over the ports that starts on a port reached from p ends on one,
# so the smelter is fed from p.
def walk(rest: +List<At>, +mx: Nat, +my: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat, +v: Stop, +x: Nat, +y: Nat,
    +ex: {x == sel(v, px, qx, rx) : Nat}, +ey: {y == sel(v, py, qy, ry) : Nat},
    +i: P.Yes(near(v, px, py, qx, qy, rx, ry)),
    +w: P.Yes(path3(rest, px, py, qx, qy, rx, ry, mx, my, x, y))) -> P.Yes(fed(mx, my, px, py, qx, qy, rx, ry)):
  match rest:
    case Nil{}:
      last(v, mx, my, px, py, qx, qy, rx, ry, i,
        (%ey : P.Yes(tm(mx, my, sel(v, px, qx, rx), _))
         %ex : P.Yes(tm(mx, my, _, y))
         w))
    case +p <> +more:
      which(fed(mx, my, px, py, qx, qy, rx, ry), sel(v, px, qx, rx), sel(v, py, qy, ry), at_x(p), at_y(p), px, py, qx, qy, rx, ry,
        or3_e(eq2(at_x(p), at_y(p), px, py), eq2(at_x(p), at_y(p), qx, qy), eq2(at_x(p), at_y(p), rx, ry),
          P.and_l(is3(at_x(p), at_y(p), px, py, qx, qy, rx, ry), path3(more, px, py, qx, qy, rx, ry, mx, my, at_x(p), at_y(p)),
            P.and_r(tt(x, y, at_x(p), at_y(p)),
              Bool.and(is3(at_x(p), at_y(p), px, py, qx, qy, rx, ry), path3(more, px, py, qx, qy, rx, ry, mx, my, at_x(p), at_y(p))), w))),
        (%ey : P.Yes(tt(sel(v, px, qx, rx), _, at_x(p), at_y(p)))
         %ex : P.Yes(tt(_, y, at_x(p), at_y(p)))
         P.and_l(tt(x, y, at_x(p), at_y(p)),
           Bool.and(is3(at_x(p), at_y(p), px, py, qx, qy, rx, ry), path3(more, px, py, qx, qy, rx, ry, mx, my, at_x(p), at_y(p))), w)),
        e1 => e2 => walk(more, mx, my, px, py, qx, qy, rx, ry, First{}, at_x(p), at_y(p), e1, e2, {==},
          P.and_r(is3(at_x(p), at_y(p), px, py, qx, qy, rx, ry), path3(more, px, py, qx, qy, rx, ry, mx, my, at_x(p), at_y(p)),
            P.and_r(tt(x, y, at_x(p), at_y(p)),
              Bool.and(is3(at_x(p), at_y(p), px, py, qx, qy, rx, ry), path3(more, px, py, qx, qy, rx, ry, mx, my, at_x(p), at_y(p))), w))),
        e1 => e2 => t => walk(more, mx, my, px, py, qx, qy, rx, ry, Second{}, at_x(p), at_y(p), e1, e2,
          step_q(v, px, py, qx, qy, rx, ry, i, t),
          P.and_r(is3(at_x(p), at_y(p), px, py, qx, qy, rx, ry), path3(more, px, py, qx, qy, rx, ry, mx, my, at_x(p), at_y(p)),
            P.and_r(tt(x, y, at_x(p), at_y(p)),
              Bool.and(is3(at_x(p), at_y(p), px, py, qx, qy, rx, ry), path3(more, px, py, qx, qy, rx, ry, mx, my, at_x(p), at_y(p))), w))),
        e1 => e2 => t => walk(more, mx, my, px, py, qx, qy, rx, ry, Third{}, at_x(p), at_y(p), e1, e2,
          step_r(v, px, py, qx, qy, rx, ry, i, t),
          P.and_r(is3(at_x(p), at_y(p), px, py, qx, qy, rx, ry), path3(more, px, py, qx, qy, rx, ry, mx, my, at_x(p), at_y(p)),
            P.and_r(tt(x, y, at_x(p), at_y(p)),
              Bool.and(is3(at_x(p), at_y(p), px, py, qx, qy, rx, ry), path3(more, px, py, qx, qy, rx, ry, mx, my, at_x(p), at_y(p))), w))))

def found_c(rs: +List<+List<At>>, +ps: +List<Game.Tile>, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +few: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),
    +mx: Nat, +my: Nat, e: P.Yes(finds(rs, ps, mx, my, P.pos(P.X{}, c), P.pos(P.Y{}, c)))) ->
    P.Yes(fed(mx, my, P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o))):
  match rs:
    case Nil{}:
      Empty.absurd(P.Yes(fed(mx, my, P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o))), A.false_true(e))
    case +r <> +more:
      either(fed(mx, my, P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o)), path(r, ps, mx, my, P.pos(P.X{}, c), P.pos(P.Y{}, c)), finds(more, ps, mx, my, P.pos(P.X{}, c), P.pos(P.Y{}, c)),
        or_e(path(r, ps, mx, my, P.pos(P.X{}, c), P.pos(P.Y{}, c)), finds(more, ps, mx, my, P.pos(P.X{}, c), P.pos(P.Y{}, c)), e),
        w => walk(r, mx, my, P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), First{}, P.pos(P.X{}, c), P.pos(P.Y{}, c), {==}, {==}, {==},
          narrow_c(r, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, mx, my, P.pos(P.X{}, c), P.pos(P.Y{}, c), w)),
        f => found_c(more, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, mx, my, f))

def found_s(rs: +List<+List<At>>, +ps: +List<Game.Tile>, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +few: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),
    +mx: Nat, +my: Nat, e: P.Yes(finds(rs, ps, mx, my, P.pos(P.X{}, s), P.pos(P.Y{}, s)))) ->
    P.Yes(fed(mx, my, P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, o), P.pos(P.Y{}, o))):
  match rs:
    case Nil{}:
      Empty.absurd(P.Yes(fed(mx, my, P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, o), P.pos(P.Y{}, o))), A.false_true(e))
    case +r <> +more:
      either(fed(mx, my, P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, o), P.pos(P.Y{}, o)), path(r, ps, mx, my, P.pos(P.X{}, s), P.pos(P.Y{}, s)), finds(more, ps, mx, my, P.pos(P.X{}, s), P.pos(P.Y{}, s)),
        or_e(path(r, ps, mx, my, P.pos(P.X{}, s), P.pos(P.Y{}, s)), finds(more, ps, mx, my, P.pos(P.X{}, s), P.pos(P.Y{}, s)), e),
        w => walk(r, mx, my, P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, o), P.pos(P.Y{}, o), First{}, P.pos(P.X{}, s), P.pos(P.Y{}, s), {==}, {==}, {==},
          narrow_s(r, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, mx, my, P.pos(P.X{}, s), P.pos(P.Y{}, s), w)),
        f => found_s(more, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, mx, my, f))

def found_o(rs: +List<+List<At>>, +ps: +List<Game.Tile>, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +few: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),
    +mx: Nat, +my: Nat, e: P.Yes(finds(rs, ps, mx, my, P.pos(P.X{}, o), P.pos(P.Y{}, o)))) ->
    P.Yes(fed(mx, my, P.pos(P.X{}, o), P.pos(P.Y{}, o), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s))):
  match rs:
    case Nil{}:
      Empty.absurd(P.Yes(fed(mx, my, P.pos(P.X{}, o), P.pos(P.Y{}, o), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s))), A.false_true(e))
    case +r <> +more:
      either(fed(mx, my, P.pos(P.X{}, o), P.pos(P.Y{}, o), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s)), path(r, ps, mx, my, P.pos(P.X{}, o), P.pos(P.Y{}, o)), finds(more, ps, mx, my, P.pos(P.X{}, o), P.pos(P.Y{}, o)),
        or_e(path(r, ps, mx, my, P.pos(P.X{}, o), P.pos(P.Y{}, o)), finds(more, ps, mx, my, P.pos(P.X{}, o), P.pos(P.Y{}, o)), e),
        w => walk(r, mx, my, P.pos(P.X{}, o), P.pos(P.Y{}, o), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), First{}, P.pos(P.X{}, o), P.pos(P.Y{}, o), {==}, {==}, {==},
          narrow_o(r, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, mx, my, P.pos(P.X{}, o), P.pos(P.Y{}, o), w)),
        f => found_o(more, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, mx, my, f))

# With at most three tiles that move items, a smelter joined to each port by
# a route touches a port joined to that port.
def feds_of(+rs: +List<+List<At>>, +ps: +List<Game.Tile>, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +few: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),
    +m: Game.Tile, +e: P.Yes(served1(rs, ps, m, c, s, o))) ->
    P.Yes(feds(P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o))):
  P.and_i(fed(P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o)), Bool.and(fed(P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, o), P.pos(P.Y{}, o)), fed(P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s))),
    found_c(rs, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.and_l(finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, c), P.pos(P.Y{}, c)), Bool.and(finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, s), P.pos(P.Y{}, s)), finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, o), P.pos(P.Y{}, o))), e)),
    P.and_i(fed(P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, o), P.pos(P.Y{}, o)), fed(P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s)),
      found_s(rs, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.and_l(finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, s), P.pos(P.Y{}, s)), finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, o), P.pos(P.Y{}, o)), P.and_r(finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, c), P.pos(P.Y{}, c)), Bool.and(finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, s), P.pos(P.Y{}, s)), finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, o), P.pos(P.Y{}, o))), e))),
      found_o(rs, ps, c, s, o, kc, ks, ko, apart_ports, ported, few, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.and_r(finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, s), P.pos(P.Y{}, s)), finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, o), P.pos(P.Y{}, o)), P.and_r(finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, c), P.pos(P.Y{}, c)), Bool.and(finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, s), P.pos(P.Y{}, s)), finds(rs, ps, P.pos(P.X{}, m), P.pos(P.Y{}, m), P.pos(P.X{}, o), P.pos(P.Y{}, o))), e)))))
# Where the listed tiles lie in the box

def inside4(+lx: Nat, +hx: Nat, +ly: Nat, +hy: Nat, +x: Nat, +y: Nat, +e: Nat) -> Bool:
  Bool.and(Nat.is_le(lx, x), Bool.and(Nat.is_le(Nat.add(x, e), hx),
    Bool.and(Nat.is_le(ly, y), Nat.is_le(Nat.add(y, e), hy))))

# The tile t lies in the box of ps.
def inside(+ps: +List<Game.Tile>, +t: Game.Tile) -> Bool:
  inside4(P.low(ps, P.X{}), P.high(ps, P.X{}), P.low(ps, P.Y{}), P.high(ps, P.Y{}), P.pos(P.X{}, t), P.pos(P.Y{}, t), P.extent(t))

def insides(ts: +List<Game.Tile>, +ps: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> us:
      Bool.and(inside(ps, t), insides(us, ps))

def member_four(+ps: +List<Game.Tile>, +t: Game.Tile, a: P.Has(t, ps) & P.Has(t, ps),
    b: P.Has(t, ps) & P.Has(t, ps)) -> P.Yes(inside(ps, t)):
  (h1, h2) = a
  (h3, h4) = b
  P.and_i(Nat.is_le(P.low(ps, P.X{}), P.pos(P.X{}, t)), Bool.and(Nat.is_le(Nat.add(P.pos(P.X{}, t), P.extent(t)), P.high(ps, P.X{})), Bool.and(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{})))),
    P.floor_at(ps, P.X{}, P.low(ps, P.X{}), t, P.low_floor(ps, P.X{}), h1),
    P.and_i(Nat.is_le(Nat.add(P.pos(P.X{}, t), P.extent(t)), P.high(ps, P.X{})), Bool.and(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{}))),
      P.roof_at(ps, P.X{}, P.high(ps, P.X{}), t, P.high_roof(ps, P.X{}), h2),
      P.and_i(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{})),
        P.floor_at(ps, P.Y{}, P.low(ps, P.Y{}), t, P.low_floor(ps, P.Y{}), h3),
        P.roof_at(ps, P.Y{}, P.high(ps, P.Y{}), t, P.high_roof(ps, P.Y{}), h4))))

def member_two(+ps: +List<Game.Tile>, +t: Game.Tile, a: P.Has(t, ps) & P.Has(t, ps)) ->
    P.Yes(inside(ps, t)):
  (h1, h2) = a
  member_four(ps, t, F.dup(ps, t, h1), F.dup(ps, t, h2))

# A tile of the print lies in its box.
def member_inside(+ps: +List<Game.Tile>, +t: Game.Tile, h: P.Has(t, ps)) -> P.Yes(inside(ps, t)):
  member_two(ps, t, F.dup(ps, t, h))

# A tile with the corner and size of one in the box is in the box.
def moved(-lx: Nat, -hx: Nat, -ly: Nat, -hy: Nat, -x: Nat, -y: Nat, -e: Nat, -x2: Nat, -y2: Nat,
    -e2: Nat, ex: {x2 == x : Nat}, ey: {y2 == y : Nat}, ee: {e2 == e : Nat},
    i: P.Yes(inside4(lx, hx, ly, hy, x2, y2, e2))) -> P.Yes(inside4(lx, hx, ly, hy, x, y, e)):
  %ex : P.Yes(inside4(lx, hx, ly, hy, _, y, e))
  %ey : P.Yes(inside4(lx, hx, ly, hy, x2, _, e))
  %ee : P.Yes(inside4(lx, hx, ly, hy, x2, y2, _))
  i

def run_three(+ps: +List<Game.Tile>, +a: Game.Tile, +m: Game.Tile, hm: P.Has(m, ps),
    sm: P.Yes(F.is_smelter(m)),
    g: P.Yes(F.same(a, m)) & P.Yes(Nat.is_le(1n, F.hits([F.spot(m)], a)))) ->
    P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))):
  (+sa, rest) = g
  P.and_i(F.is_smelter(a), inside(ps, a),
    P.and_l(F.is_smelter(a),
      Bool.and(Nat.is_eq(P.pos(P.X{}, a), P.pos(P.X{}, m)), Nat.is_eq(P.pos(P.Y{}, a), P.pos(P.Y{}, m))), sa),
    moved(P.low(ps, P.X{}), P.high(ps, P.X{}), P.low(ps, P.Y{}), P.high(ps, P.Y{}), P.pos(P.X{}, a), P.pos(P.Y{}, a), P.extent(a), P.pos(P.X{}, m), P.pos(P.Y{}, m), P.extent(m),
      Equal.sym(Nat, P.pos(P.X{}, a), P.pos(P.X{}, m), F.same_x(a, m, sa)),
      Equal.sym(Nat, P.pos(P.Y{}, a), P.pos(P.Y{}, m), F.same_y(a, m, sa)),
      Equal.sym(Nat, P.extent(a), P.extent(m), F.same_extent(a, m, sa, sm)),
      member_inside(ps, m, hm)))

def run_two(+ps: +List<Game.Tile>, +a: Game.Tile, +m: Game.Tile, hm: P.Has(m, ps),
    g: P.Yes(F.is_smelter(m)) & P.Yes(Nat.is_le(1n, F.share(F.Here{}, ps, a, m)))) ->
    P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))):
  (sm, gs) = g
  run_three(ps, a, m, hm, sm, F.gate_pos(F.same(a, m), F.hits([F.spot(m)], a), gs))

def run_one(+ps: +List<Game.Tile>, +a: Game.Tile, w: F.Witness(ps, F.Here{}, ps, a)) ->
    P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))):
  (+m, r) = w
  (hm, gm) = r
  run_two(ps, a, m, hm, F.gate_pos(F.is_smelter(m), F.share(F.Here{}, ps, a, m), gm))

# A running smelter that stands in the print is a smelter in its box.
def run_inside(+ps: +List<Game.Tile>, +a: Game.Tile,
    e: P.Yes(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)))) ->
    P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))):
  run_one(ps, a, F.witness(ps, F.Here{}, ps, a, e))

def port_same(-c: Game.Tile, -t: Game.Tile,
    p: {1n+P.pos(P.X{}, c) == 1n+P.pos(P.X{}, t) : Nat} & {1n+P.pos(P.Y{}, c) == 1n+P.pos(P.Y{}, t) : Nat}) ->
    {P.pos(P.X{}, t) == P.pos(P.X{}, c) : Nat} & {P.pos(P.Y{}, t) == P.pos(P.Y{}, c) : Nat}:
  (e1, e2) = p
  (Equal.sym(Nat, P.pos(P.X{}, c), P.pos(P.X{}, t), A.succ_inj(P.pos(P.X{}, c), P.pos(P.X{}, t), e1)),
   Equal.sym(Nat, P.pos(P.Y{}, c), P.pos(P.Y{}, t), A.succ_inj(P.pos(P.Y{}, c), P.pos(P.Y{}, t), e2)))

def port_three(+ps: +List<Game.Tile>, +c: Game.Tile, +t: Game.Tile, ht: P.Has(t, ps),
    kc: P.Yes(F.is_belt(c)), kt: P.Yes(F.is_belt(t)),
    p: {P.pos(P.X{}, t) == P.pos(P.X{}, c) : Nat} & {P.pos(P.Y{}, t) == P.pos(P.Y{}, c) : Nat}) -> P.Yes(inside(ps, c)):
  (e1, e2) = p
  moved(P.low(ps, P.X{}), P.high(ps, P.X{}), P.low(ps, P.Y{}), P.high(ps, P.Y{}), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.extent(c), P.pos(P.X{}, t), P.pos(P.Y{}, t), P.extent(t), e1, e2,
    Equal.trans(Nat, P.extent(t), 1n, P.extent(c), F.belt_extent(t, kt),
      Equal.sym(Nat, P.extent(c), 1n, F.belt_extent(c, kc))),
    member_inside(ps, t, ht))

def port_two(+ps: +List<Game.Tile>, +c: Game.Tile, +t: Game.Tile, ht: P.Has(t, ps),
    +kc: P.Yes(F.is_belt(c)),
    g: P.Yes(F.is_belt(t)) & P.Yes(Nat.is_le(1n, F.share(F.Port{}, ps, c, t)))) ->
    P.Yes(inside(ps, c)):
  (kt, gs) = g
  port_three(ps, c, t, ht, kc, kt,
    port_same(c, t, F.stands(c, 1n+P.pos(P.X{}, t), 1n+P.pos(P.Y{}, t), kc, spot_on(c, t, gs))))

def port_one(+ps: +List<Game.Tile>, +c: Game.Tile, +kc: P.Yes(F.is_belt(c)),
    w: F.Witness(ps, F.Port{}, ps, c)) -> P.Yes(inside(ps, c)):
  (+t, r) = w
  (ht, gt) = r
  port_two(ps, c, t, ht, kc, F.gate_pos(F.is_belt(t), F.share(F.Port{}, ps, c, t), gt))

# A port tile that stands in the print is in its box.
def port_inside(+ps: +List<Game.Tile>, +c: Game.Tile, +kc: P.Yes(F.is_belt(c)),
    e: P.Yes(Nat.is_le(1n, F.across(ps, F.Port{}, ps, c)))) -> P.Yes(inside(ps, c)):
  port_one(ps, c, kc, F.witness(ps, F.Port{}, ps, c, e))

def floors_x(ts: +List<Game.Tile>, +ps: +List<Game.Tile>, +e: P.Yes(insides(ts, ps))) ->
    P.Yes(P.floor(ts, P.X{}, P.low(ps, P.X{}))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      P.and_i(Nat.is_le(P.low(ps, P.X{}), P.pos(P.X{}, t)), P.floor(us, P.X{}, P.low(ps, P.X{})),
        P.and_l(Nat.is_le(P.low(ps, P.X{}), P.pos(P.X{}, t)), Bool.and(Nat.is_le(Nat.add(P.pos(P.X{}, t), P.extent(t)), P.high(ps, P.X{})), Bool.and(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{})))), P.and_l(inside(ps, t), insides(us, ps), e)),
        floors_x(us, ps, P.and_r(inside(ps, t), insides(us, ps), e)))

def roofs_x(ts: +List<Game.Tile>, +ps: +List<Game.Tile>, +e: P.Yes(insides(ts, ps))) ->
    P.Yes(P.roof(ts, P.X{}, P.high(ps, P.X{}))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      P.and_i(Nat.is_le(Nat.add(P.pos(P.X{}, t), P.extent(t)), P.high(ps, P.X{})), P.roof(us, P.X{}, P.high(ps, P.X{})),
        P.and_l(Nat.is_le(Nat.add(P.pos(P.X{}, t), P.extent(t)), P.high(ps, P.X{})), Bool.and(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{}))), P.and_r(Nat.is_le(P.low(ps, P.X{}), P.pos(P.X{}, t)), Bool.and(Nat.is_le(Nat.add(P.pos(P.X{}, t), P.extent(t)), P.high(ps, P.X{})), Bool.and(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{})))), P.and_l(inside(ps, t), insides(us, ps), e))),
        roofs_x(us, ps, P.and_r(inside(ps, t), insides(us, ps), e)))

def floors_y(ts: +List<Game.Tile>, +ps: +List<Game.Tile>, +e: P.Yes(insides(ts, ps))) ->
    P.Yes(P.floor(ts, P.Y{}, P.low(ps, P.Y{}))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      P.and_i(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), P.floor(us, P.Y{}, P.low(ps, P.Y{})),
        P.and_l(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{})), P.and_r(Nat.is_le(Nat.add(P.pos(P.X{}, t), P.extent(t)), P.high(ps, P.X{})), Bool.and(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{}))), P.and_r(Nat.is_le(P.low(ps, P.X{}), P.pos(P.X{}, t)), Bool.and(Nat.is_le(Nat.add(P.pos(P.X{}, t), P.extent(t)), P.high(ps, P.X{})), Bool.and(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{})))), P.and_l(inside(ps, t), insides(us, ps), e)))),
        floors_y(us, ps, P.and_r(inside(ps, t), insides(us, ps), e)))

def roofs_y(ts: +List<Game.Tile>, +ps: +List<Game.Tile>, +e: P.Yes(insides(ts, ps))) ->
    P.Yes(P.roof(ts, P.Y{}, P.high(ps, P.Y{}))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      P.and_i(Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{})), P.roof(us, P.Y{}, P.high(ps, P.Y{})),
        P.and_r(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{})), P.and_r(Nat.is_le(Nat.add(P.pos(P.X{}, t), P.extent(t)), P.high(ps, P.X{})), Bool.and(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{}))), P.and_r(Nat.is_le(P.low(ps, P.X{}), P.pos(P.X{}, t)), Bool.and(Nat.is_le(Nat.add(P.pos(P.X{}, t), P.extent(t)), P.high(ps, P.X{})), Bool.and(Nat.is_le(P.low(ps, P.Y{}), P.pos(P.Y{}, t)), Nat.is_le(Nat.add(P.pos(P.Y{}, t), P.extent(t)), P.high(ps, P.Y{})))), P.and_l(inside(ps, t), insides(us, ps), e)))),
        roofs_y(us, ps, P.and_r(inside(ps, t), insides(us, ps), e)))

# Counting: a box of 4 k + 4 tiles at most leaves room for three tiles that
# move items (k smelters stand in it and it has a node).
def few(+ps: +List<Game.Tile>, +k: Nat, +apart: P.Yes(P.separate(ps)),
    hs: P.Yes(Nat.is_le(k, F.caps(ps, F.Here{}, ps))),
    hn: P.Yes(Nat.is_le(1n, F.sum(ps, F.Nodes{}, ps))),
    le: P.Yes(Nat.is_le(F.area(ps), Nat.add(Nat.mul(4n, k), 4n)))) ->
    P.Yes(Nat.is_le(Nat.add(Nat.mul(4n, k), Nat.add(F.sum(ps, F.Belts{}, ps), 1n)),
      Nat.add(Nat.mul(4n, k), 4n))):
  A.le_trans(Nat.add(Nat.mul(4n, k), Nat.add(F.sum(ps, F.Belts{}, ps), 1n)), F.area(ps),
    Nat.add(Nat.mul(4n, k), 4n),
    A.le_trans(Nat.add(Nat.mul(4n, k), Nat.add(F.sum(ps, F.Belts{}, ps), 1n)), P.area_sum(ps),
      F.area(ps),
      A.le_trans(Nat.add(Nat.mul(4n, k), Nat.add(F.sum(ps, F.Belts{}, ps), 1n)),
        Nat.add(Nat.mul(4n, F.caps(ps, F.Here{}, ps)),
          Nat.add(F.sum(ps, F.Belts{}, ps), F.sum(ps, F.Nodes{}, ps))),
        P.area_sum(ps),
        A.add_le_add(Nat.mul(4n, k), Nat.mul(4n, F.caps(ps, F.Here{}, ps)),
          Nat.add(F.sum(ps, F.Belts{}, ps), 1n),
          Nat.add(F.sum(ps, F.Belts{}, ps), F.sum(ps, F.Nodes{}, ps)),
          A.mul_le_mul_l(4n, k, F.caps(ps, F.Here{}, ps), hs),
          A.add_le_add(F.sum(ps, F.Belts{}, ps), F.sum(ps, F.Belts{}, ps), 1n,
            F.sum(ps, F.Nodes{}, ps), A.le_refl(F.sum(ps, F.Belts{}, ps)), hn)),
        (%F.plain_sum(ps, ps) : {Nat.is_le(_, P.area_sum(ps)) == True{} : Bool}
         F.plain_census(ps, ps))),
      P.packed(ps, apart)),
    le)
# Three smelters

# p3: the mirrors of P.separate, P.roof and P.floor on the listed tiles.

def p3_apt_1_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ea: Nat, +eb: Nat, +ed: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, dx, dy, ed), True{})

def p3_apt_0_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ea: Nat, +eb: Nat, +ed: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, dx, dy, ed), True{})

def p3_apt_0_1(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ea: Nat, +eb: Nat, +ed: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, bx, by, eb), p3_apt_0_2(ax, ay, bx, by, dx, dy, ea, eb, ed))

def p3_st_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ea: Nat, +eb: Nat, +ed: Nat) -> Bool:
  Bool.and(True{}, True{})

def p3_st_1(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ea: Nat, +eb: Nat, +ed: Nat) -> Bool:
  Bool.and(p3_apt_1_2(ax, ay, bx, by, dx, dy, ea, eb, ed), p3_st_2(ax, ay, bx, by, dx, dy, ea, eb, ed))

def p3_st_0(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ea: Nat, +eb: Nat, +ed: Nat) -> Bool:
  Bool.and(p3_apt_0_1(ax, ay, bx, by, dx, dy, ea, eb, ed), p3_st_1(ax, ay, bx, by, dx, dy, ea, eb, ed))

def p3_rt_3(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +e1: Nat, +e2: Nat, +e3: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x3, e3), r), True{})

def p3_rt_2(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +e1: Nat, +e2: Nat, +e3: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x2, e2), r), p3_rt_3(r, x1, x2, x3, e1, e2, e3))

def p3_rt_1(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +e1: Nat, +e2: Nat, +e3: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x1, e1), r), p3_rt_2(r, x1, x2, x3, e1, e2, e3))

def p3_ft_3(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x3), True{})

def p3_ft_2(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x2), p3_ft_3(l, x1, x2, x3))

def p3_ft_1(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x1), p3_ft_2(l, x1, x2, x3))

# p3: the loops. lp_i(n, ...) says the rest holds for every value below n.

def p3_body_8(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(dy, 2n), h), imp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), False{})))

def p3_lp_8(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), p3_lp_8(m, lo, hi, w, h, ax, ay, bx, by, dx))

def p3_same_8(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -dx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x) == p3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m) : Bool}:
  %e : {p3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x) == p3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, _) : Bool}
  {==}

def p3_use_8(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +x: Nat, +all: P.Yes(p3_lp_8(n, lo, hi, w, h, ax, ay, bx, by, dx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x), p3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), pick(x, m, lt),
        P.and_l(p3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), p3_lp_8(m, lo, hi, w, h, ax, ay, bx, by, dx), all),
        e => p3_same_8(lo, hi, w, h, ax, ay, bx, by, dx, x, m, e),
        y => p3_use_8(m, lo, hi, w, h, ax, ay, bx, by, dx, x, P.and_r(p3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), p3_lp_8(m, lo, hi, w, h, ax, ay, bx, by, dx), all), y))

def p3_body_7(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(dx, 2n), w), p3_lp_8(h, lo, hi, w, h, ax, ay, bx, by, dx))

def p3_lp_7(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p3_body_7(lo, hi, w, h, ax, ay, bx, by, m), p3_lp_7(m, lo, hi, w, h, ax, ay, bx, by))

def p3_same_7(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p3_body_7(lo, hi, w, h, ax, ay, bx, by, x) == p3_body_7(lo, hi, w, h, ax, ay, bx, by, m) : Bool}:
  %e : {p3_body_7(lo, hi, w, h, ax, ay, bx, by, x) == p3_body_7(lo, hi, w, h, ax, ay, bx, by, _) : Bool}
  {==}

def p3_use_7(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +x: Nat, +all: P.Yes(p3_lp_7(n, lo, hi, w, h, ax, ay, bx, by)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p3_body_7(lo, hi, w, h, ax, ay, bx, by, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p3_body_7(lo, hi, w, h, ax, ay, bx, by, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p3_body_7(lo, hi, w, h, ax, ay, bx, by, x), p3_body_7(lo, hi, w, h, ax, ay, bx, by, m), pick(x, m, lt),
        P.and_l(p3_body_7(lo, hi, w, h, ax, ay, bx, by, m), p3_lp_7(m, lo, hi, w, h, ax, ay, bx, by), all),
        e => p3_same_7(lo, hi, w, h, ax, ay, bx, by, x, m, e),
        y => p3_use_7(m, lo, hi, w, h, ax, ay, bx, by, x, P.and_r(p3_body_7(lo, hi, w, h, ax, ay, bx, by, m), p3_lp_7(m, lo, hi, w, h, ax, ay, bx, by), all), y))

def p3_body_6(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(by, 2n), h), imp(nov(ax, ay, 2n, bx, by, 2n), p3_lp_7(w, lo, hi, w, h, ax, ay, bx, by)))

def p3_lp_6(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p3_body_6(lo, hi, w, h, ax, ay, bx, m), p3_lp_6(m, lo, hi, w, h, ax, ay, bx))

def p3_same_6(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p3_body_6(lo, hi, w, h, ax, ay, bx, x) == p3_body_6(lo, hi, w, h, ax, ay, bx, m) : Bool}:
  %e : {p3_body_6(lo, hi, w, h, ax, ay, bx, x) == p3_body_6(lo, hi, w, h, ax, ay, bx, _) : Bool}
  {==}

def p3_use_6(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +x: Nat, +all: P.Yes(p3_lp_6(n, lo, hi, w, h, ax, ay, bx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p3_body_6(lo, hi, w, h, ax, ay, bx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p3_body_6(lo, hi, w, h, ax, ay, bx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p3_body_6(lo, hi, w, h, ax, ay, bx, x), p3_body_6(lo, hi, w, h, ax, ay, bx, m), pick(x, m, lt),
        P.and_l(p3_body_6(lo, hi, w, h, ax, ay, bx, m), p3_lp_6(m, lo, hi, w, h, ax, ay, bx), all),
        e => p3_same_6(lo, hi, w, h, ax, ay, bx, x, m, e),
        y => p3_use_6(m, lo, hi, w, h, ax, ay, bx, x, P.and_r(p3_body_6(lo, hi, w, h, ax, ay, bx, m), p3_lp_6(m, lo, hi, w, h, ax, ay, bx), all), y))

def p3_body_5(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(bx, 2n), w), p3_lp_6(h, lo, hi, w, h, ax, ay, bx))

def p3_lp_5(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p3_body_5(lo, hi, w, h, ax, ay, m), p3_lp_5(m, lo, hi, w, h, ax, ay))

def p3_same_5(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p3_body_5(lo, hi, w, h, ax, ay, x) == p3_body_5(lo, hi, w, h, ax, ay, m) : Bool}:
  %e : {p3_body_5(lo, hi, w, h, ax, ay, x) == p3_body_5(lo, hi, w, h, ax, ay, _) : Bool}
  {==}

def p3_use_5(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +x: Nat, +all: P.Yes(p3_lp_5(n, lo, hi, w, h, ax, ay)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p3_body_5(lo, hi, w, h, ax, ay, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p3_body_5(lo, hi, w, h, ax, ay, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p3_body_5(lo, hi, w, h, ax, ay, x), p3_body_5(lo, hi, w, h, ax, ay, m), pick(x, m, lt),
        P.and_l(p3_body_5(lo, hi, w, h, ax, ay, m), p3_lp_5(m, lo, hi, w, h, ax, ay), all),
        e => p3_same_5(lo, hi, w, h, ax, ay, x, m, e),
        y => p3_use_5(m, lo, hi, w, h, ax, ay, x, P.and_r(p3_body_5(lo, hi, w, h, ax, ay, m), p3_lp_5(m, lo, hi, w, h, ax, ay), all), y))

def p3_body_4(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(ay, 2n), h), p3_lp_5(w, lo, hi, w, h, ax, ay))

# p3: P.roof and P.separate on the listed tiles, with their sizes written out.
def p3_roof(+ps: +List<Game.Tile>, +ax: P.Axis, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +ka: P.Yes(F.is_smelter(a)), +kb: P.Yes(F.is_smelter(b)), +kd: P.Yes(F.is_smelter(d)),
    hi: P.Yes(P.roof([a, b, d], ax, P.high(ps, ax)))) ->
    P.Yes(p3_rt_1(Nat.add(P.low(ps, ax), P.span(ps, ax)), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), 2n, 2n, 2n)):
  %Equal.sym(Nat, Nat.add(P.low(ps, ax), P.span(ps, ax)), P.high(ps, ax), P.box_end(ps, ax)) :
    P.Yes(p3_rt_1(_, P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), 2n, 2n, 2n))
  %F.smelter_extent(a, ka) : P.Yes(p3_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), _, 2n, 2n))
  %F.smelter_extent(b, kb) : P.Yes(p3_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.extent(a), _, 2n))
  %F.smelter_extent(d, kd) : P.Yes(p3_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.extent(a), P.extent(b), _))
  hi

def p3_sep(+a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +ka: P.Yes(F.is_smelter(a)), +kb: P.Yes(F.is_smelter(b)), +kd: P.Yes(F.is_smelter(d)),
    clear: P.Yes(P.separate([a, b, d]))) -> P.Yes(p3_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), 2n, 2n, 2n)):
  %F.smelter_extent(a, ka) : P.Yes(p3_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), _, 2n, 2n))
  %F.smelter_extent(b, kb) : P.Yes(p3_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.extent(a), _, 2n))
  %F.smelter_extent(d, kd) : P.Yes(p3_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.extent(a), P.extent(b), _))
  clear

# f3: the mirrors of P.separate, P.roof and P.floor on the listed tiles.

def f3_apt_4_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(sx, sy, es, ox, oy, eo), True{})

def f3_apt_3_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(cx, cy, ec, ox, oy, eo), True{})

def f3_apt_3_4(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(cx, cy, ec, sx, sy, es), f3_apt_3_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_apt_2_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(dx, dy, ed, ox, oy, eo), True{})

def f3_apt_2_4(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(dx, dy, ed, sx, sy, es), f3_apt_2_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_apt_2_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(dx, dy, ed, cx, cy, ec), f3_apt_2_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_apt_1_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, ox, oy, eo), True{})

def f3_apt_1_4(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, sx, sy, es), f3_apt_1_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_apt_1_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, cx, cy, ec), f3_apt_1_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_apt_1_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, dx, dy, ed), f3_apt_1_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_apt_0_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, ox, oy, eo), True{})

def f3_apt_0_4(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, sx, sy, es), f3_apt_0_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_apt_0_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, cx, cy, ec), f3_apt_0_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_apt_0_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, dx, dy, ed), f3_apt_0_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_apt_0_1(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, bx, by, eb), f3_apt_0_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_st_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(True{}, True{})

def f3_st_4(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(f3_apt_4_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo), f3_st_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_st_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(f3_apt_3_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo), f3_st_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_st_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(f3_apt_2_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo), f3_st_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_st_1(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(f3_apt_1_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo), f3_st_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_st_0(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, ea, eb, ed, ec, es, eo))

def f3_rt_6(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x6, e6), r), True{})

def f3_rt_5(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x5, e5), r), f3_rt_6(r, x1, x2, x3, x4, x5, x6, e1, e2, e3, e4, e5, e6))

def f3_rt_4(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x4, e4), r), f3_rt_5(r, x1, x2, x3, x4, x5, x6, e1, e2, e3, e4, e5, e6))

def f3_rt_3(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x3, e3), r), f3_rt_4(r, x1, x2, x3, x4, x5, x6, e1, e2, e3, e4, e5, e6))

def f3_rt_2(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x2, e2), r), f3_rt_3(r, x1, x2, x3, x4, x5, x6, e1, e2, e3, e4, e5, e6))

def f3_rt_1(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x1, e1), r), f3_rt_2(r, x1, x2, x3, x4, x5, x6, e1, e2, e3, e4, e5, e6))

def f3_ft_6(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x6), True{})

def f3_ft_5(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x5), f3_ft_6(l, x1, x2, x3, x4, x5, x6))

def f3_ft_4(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x4), f3_ft_5(l, x1, x2, x3, x4, x5, x6))

def f3_ft_3(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x3), f3_ft_4(l, x1, x2, x3, x4, x5, x6))

def f3_ft_2(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x2), f3_ft_3(l, x1, x2, x3, x4, x5, x6))

def f3_ft_1(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x1), f3_ft_2(l, x1, x2, x3, x4, x5, x6))

# f3: the loops. lp_i(n, ...) says the rest holds for every value below n.

def f3_body_14(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat) -> Bool:
  imp(nov(ax, ay, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, ox, oy, 1n), imp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{}))))))))

def f3_lp_14(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, m), f3_lp_14(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox))

def f3_same_14(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -dx: Nat, -dy: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -sy: Nat, -ox: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, x) == f3_body_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, m) : Bool}:
  %e : {f3_body_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, x) == f3_body_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, _) : Bool}
  {==}

def f3_use_14(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +x: Nat, +all: P.Yes(f3_lp_14(n, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, x), f3_body_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, m), pick(x, m, lt),
        P.and_l(f3_body_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, m), f3_lp_14(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox), all),
        e => f3_same_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, x, m, e),
        y => f3_use_14(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, x, P.and_r(f3_body_14(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, m), f3_lp_14(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox), all), y))

def f3_body_13(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat) -> Bool:
  f3_lp_14(h, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox)

def f3_lp_13(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, m), f3_lp_13(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy))

def f3_same_13(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -dx: Nat, -dy: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -sy: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, x) == f3_body_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, m) : Bool}:
  %e : {f3_body_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, x) == f3_body_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, _) : Bool}
  {==}

def f3_use_13(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +x: Nat, +all: P.Yes(f3_lp_13(n, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, x), f3_body_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, m), pick(x, m, lt),
        P.and_l(f3_body_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, m), f3_lp_13(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy), all),
        e => f3_same_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, x, m, e),
        y => f3_use_13(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, x, P.and_r(f3_body_13(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, m), f3_lp_13(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy), all), y))

def f3_body_12(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat) -> Bool:
  imp(nov(ax, ay, 2n, sx, sy, 1n), imp(nov(bx, by, 2n, sx, sy, 1n), imp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(cx, cy, 1n, sx, sy, 1n), f3_lp_13(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy)))))

def f3_lp_12(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, m), f3_lp_12(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx))

def f3_same_12(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -dx: Nat, -dy: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, x) == f3_body_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, m) : Bool}:
  %e : {f3_body_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, x) == f3_body_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, _) : Bool}
  {==}

def f3_use_12(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +x: Nat, +all: P.Yes(f3_lp_12(n, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, x), f3_body_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, m), pick(x, m, lt),
        P.and_l(f3_body_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, m), f3_lp_12(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx), all),
        e => f3_same_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, x, m, e),
        y => f3_use_12(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, x, P.and_r(f3_body_12(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, m), f3_lp_12(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx), all), y))

def f3_body_11(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat) -> Bool:
  f3_lp_12(h, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx)

def f3_lp_11(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, m), f3_lp_11(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy))

def f3_same_11(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -dx: Nat, -dy: Nat, -cx: Nat, -cy: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, x) == f3_body_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, m) : Bool}:
  %e : {f3_body_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, x) == f3_body_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, _) : Bool}
  {==}

def f3_use_11(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +x: Nat, +all: P.Yes(f3_lp_11(n, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, x), f3_body_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, m), pick(x, m, lt),
        P.and_l(f3_body_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, m), f3_lp_11(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy), all),
        e => f3_same_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, x, m, e),
        y => f3_use_11(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, x, P.and_r(f3_body_11(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, m), f3_lp_11(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy), all), y))

def f3_body_10(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat) -> Bool:
  imp(nov(ax, ay, 2n, cx, cy, 1n), imp(nov(bx, by, 2n, cx, cy, 1n), imp(nov(dx, dy, 2n, cx, cy, 1n), f3_lp_11(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy))))

def f3_lp_10(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, m), f3_lp_10(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx))

def f3_same_10(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -dx: Nat, -dy: Nat, -cx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, x) == f3_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, m) : Bool}:
  %e : {f3_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, x) == f3_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, _) : Bool}
  {==}

def f3_use_10(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +x: Nat, +all: P.Yes(f3_lp_10(n, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, x), f3_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, m), pick(x, m, lt),
        P.and_l(f3_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, m), f3_lp_10(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx), all),
        e => f3_same_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, x, m, e),
        y => f3_use_10(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, x, P.and_r(f3_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, m), f3_lp_10(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx), all), y))

def f3_body_9(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat) -> Bool:
  f3_lp_10(h, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx)

def f3_lp_9(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, m), f3_lp_9(m, lo, hi, w, h, ax, ay, bx, by, dx, dy))

def f3_same_9(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -dx: Nat, -dy: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x) == f3_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, m) : Bool}:
  %e : {f3_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x) == f3_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, _) : Bool}
  {==}

def f3_use_9(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +x: Nat, +all: P.Yes(f3_lp_9(n, lo, hi, w, h, ax, ay, bx, by, dx, dy)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x), f3_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, m), pick(x, m, lt),
        P.and_l(f3_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, m), f3_lp_9(m, lo, hi, w, h, ax, ay, bx, by, dx, dy), all),
        e => f3_same_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x, m, e),
        y => f3_use_9(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, x, P.and_r(f3_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, m), f3_lp_9(m, lo, hi, w, h, ax, ay, bx, by, dx, dy), all), y))

def f3_body_8(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(dy, 2n), h), imp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), f3_lp_9(w, lo, hi, w, h, ax, ay, bx, by, dx, dy))))

def f3_lp_8(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), f3_lp_8(m, lo, hi, w, h, ax, ay, bx, by, dx))

def f3_same_8(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -dx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x) == f3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m) : Bool}:
  %e : {f3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x) == f3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, _) : Bool}
  {==}

def f3_use_8(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +x: Nat, +all: P.Yes(f3_lp_8(n, lo, hi, w, h, ax, ay, bx, by, dx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x), f3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), pick(x, m, lt),
        P.and_l(f3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), f3_lp_8(m, lo, hi, w, h, ax, ay, bx, by, dx), all),
        e => f3_same_8(lo, hi, w, h, ax, ay, bx, by, dx, x, m, e),
        y => f3_use_8(m, lo, hi, w, h, ax, ay, bx, by, dx, x, P.and_r(f3_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), f3_lp_8(m, lo, hi, w, h, ax, ay, bx, by, dx), all), y))

def f3_body_7(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(dx, 2n), w), f3_lp_8(h, lo, hi, w, h, ax, ay, bx, by, dx))

def f3_lp_7(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_7(lo, hi, w, h, ax, ay, bx, by, m), f3_lp_7(m, lo, hi, w, h, ax, ay, bx, by))

def f3_same_7(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_7(lo, hi, w, h, ax, ay, bx, by, x) == f3_body_7(lo, hi, w, h, ax, ay, bx, by, m) : Bool}:
  %e : {f3_body_7(lo, hi, w, h, ax, ay, bx, by, x) == f3_body_7(lo, hi, w, h, ax, ay, bx, by, _) : Bool}
  {==}

def f3_use_7(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +x: Nat, +all: P.Yes(f3_lp_7(n, lo, hi, w, h, ax, ay, bx, by)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_7(lo, hi, w, h, ax, ay, bx, by, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_7(lo, hi, w, h, ax, ay, bx, by, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_7(lo, hi, w, h, ax, ay, bx, by, x), f3_body_7(lo, hi, w, h, ax, ay, bx, by, m), pick(x, m, lt),
        P.and_l(f3_body_7(lo, hi, w, h, ax, ay, bx, by, m), f3_lp_7(m, lo, hi, w, h, ax, ay, bx, by), all),
        e => f3_same_7(lo, hi, w, h, ax, ay, bx, by, x, m, e),
        y => f3_use_7(m, lo, hi, w, h, ax, ay, bx, by, x, P.and_r(f3_body_7(lo, hi, w, h, ax, ay, bx, by, m), f3_lp_7(m, lo, hi, w, h, ax, ay, bx, by), all), y))

def f3_body_6(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(by, 2n), h), imp(nov(ax, ay, 2n, bx, by, 2n), f3_lp_7(w, lo, hi, w, h, ax, ay, bx, by)))

def f3_lp_6(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_6(lo, hi, w, h, ax, ay, bx, m), f3_lp_6(m, lo, hi, w, h, ax, ay, bx))

def f3_same_6(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_6(lo, hi, w, h, ax, ay, bx, x) == f3_body_6(lo, hi, w, h, ax, ay, bx, m) : Bool}:
  %e : {f3_body_6(lo, hi, w, h, ax, ay, bx, x) == f3_body_6(lo, hi, w, h, ax, ay, bx, _) : Bool}
  {==}

def f3_use_6(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +x: Nat, +all: P.Yes(f3_lp_6(n, lo, hi, w, h, ax, ay, bx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_6(lo, hi, w, h, ax, ay, bx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_6(lo, hi, w, h, ax, ay, bx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_6(lo, hi, w, h, ax, ay, bx, x), f3_body_6(lo, hi, w, h, ax, ay, bx, m), pick(x, m, lt),
        P.and_l(f3_body_6(lo, hi, w, h, ax, ay, bx, m), f3_lp_6(m, lo, hi, w, h, ax, ay, bx), all),
        e => f3_same_6(lo, hi, w, h, ax, ay, bx, x, m, e),
        y => f3_use_6(m, lo, hi, w, h, ax, ay, bx, x, P.and_r(f3_body_6(lo, hi, w, h, ax, ay, bx, m), f3_lp_6(m, lo, hi, w, h, ax, ay, bx), all), y))

def f3_body_5(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(bx, 2n), w), f3_lp_6(h, lo, hi, w, h, ax, ay, bx))

def f3_lp_5(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_5(lo, hi, w, h, ax, ay, m), f3_lp_5(m, lo, hi, w, h, ax, ay))

def f3_same_5(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_5(lo, hi, w, h, ax, ay, x) == f3_body_5(lo, hi, w, h, ax, ay, m) : Bool}:
  %e : {f3_body_5(lo, hi, w, h, ax, ay, x) == f3_body_5(lo, hi, w, h, ax, ay, _) : Bool}
  {==}

def f3_use_5(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +x: Nat, +all: P.Yes(f3_lp_5(n, lo, hi, w, h, ax, ay)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_5(lo, hi, w, h, ax, ay, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_5(lo, hi, w, h, ax, ay, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_5(lo, hi, w, h, ax, ay, x), f3_body_5(lo, hi, w, h, ax, ay, m), pick(x, m, lt),
        P.and_l(f3_body_5(lo, hi, w, h, ax, ay, m), f3_lp_5(m, lo, hi, w, h, ax, ay), all),
        e => f3_same_5(lo, hi, w, h, ax, ay, x, m, e),
        y => f3_use_5(m, lo, hi, w, h, ax, ay, x, P.and_r(f3_body_5(lo, hi, w, h, ax, ay, m), f3_lp_5(m, lo, hi, w, h, ax, ay), all), y))

def f3_body_4(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(ay, 2n), h), f3_lp_5(w, lo, hi, w, h, ax, ay))

# f3: P.roof and P.separate on the listed tiles, with their sizes written out.
def f3_roof(+ps: +List<Game.Tile>, +ax: P.Axis, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile, +ka: P.Yes(F.is_smelter(a)), +kb: P.Yes(F.is_smelter(b)), +kd: P.Yes(F.is_smelter(d)), +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    hi: P.Yes(P.roof([a, b, d, c, s, o], ax, P.high(ps, ax)))) ->
    P.Yes(f3_rt_1(Nat.add(P.low(ps, ax), P.span(ps, ax)), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), 2n, 2n, 2n, 1n, 1n, 1n)):
  %Equal.sym(Nat, Nat.add(P.low(ps, ax), P.span(ps, ax)), P.high(ps, ax), P.box_end(ps, ax)) :
    P.Yes(f3_rt_1(_, P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), 2n, 2n, 2n, 1n, 1n, 1n))
  %F.smelter_extent(a, ka) : P.Yes(f3_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), _, 2n, 2n, 1n, 1n, 1n))
  %F.smelter_extent(b, kb) : P.Yes(f3_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), P.extent(a), _, 2n, 1n, 1n, 1n))
  %F.smelter_extent(d, kd) : P.Yes(f3_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), P.extent(a), P.extent(b), _, 1n, 1n, 1n))
  %F.belt_extent(c, kc) : P.Yes(f3_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), P.extent(a), P.extent(b), P.extent(d), _, 1n, 1n))
  %F.belt_extent(s, ks) : P.Yes(f3_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), P.extent(a), P.extent(b), P.extent(d), P.extent(c), _, 1n))
  %F.belt_extent(o, ko) : P.Yes(f3_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), P.extent(a), P.extent(b), P.extent(d), P.extent(c), P.extent(s), _))
  hi

def f3_sep(+a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile, +ka: P.Yes(F.is_smelter(a)), +kb: P.Yes(F.is_smelter(b)), +kd: P.Yes(F.is_smelter(d)), +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    clear: P.Yes(P.separate([a, b, d, c, s, o]))) -> P.Yes(f3_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), 2n, 2n, 2n, 1n, 1n, 1n)):
  %F.smelter_extent(a, ka) : P.Yes(f3_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), _, 2n, 2n, 1n, 1n, 1n))
  %F.smelter_extent(b, kb) : P.Yes(f3_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.extent(a), _, 2n, 1n, 1n, 1n))
  %F.smelter_extent(d, kd) : P.Yes(f3_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.extent(a), P.extent(b), _, 1n, 1n, 1n))
  %F.belt_extent(c, kc) : P.Yes(f3_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.extent(a), P.extent(b), P.extent(d), _, 1n, 1n))
  %F.belt_extent(s, ks) : P.Yes(f3_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.extent(a), P.extent(b), P.extent(d), P.extent(c), _, 1n))
  %F.belt_extent(o, ko) : P.Yes(f3_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.extent(a), P.extent(b), P.extent(d), P.extent(c), P.extent(s), _))
  clear

# p3_17: the first four loop levels as a table. Each line with {==} is one run of the
# remaining loops in the kernel, for one box and one corner of the first smelter.
def p3_17_w_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 2n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 8n, pick(h, 8n, div_bound(2n, h, 17n, 8n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 7n, pick(h, 7n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 6n, pick(h, 6n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 5n, pick(h, 5n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))))))))

def p3_17_w_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 3n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 5n, pick(h, 5n, div_bound(3n, h, 17n, 5n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))))

def p3_17_w_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 4n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 4n, pick(h, 4n, div_bound(4n, h, 17n, 4n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))))

def p3_17_w_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 5n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 3n, pick(h, 3n, div_bound(5n, h, 17n, 3n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))

def p3_17_w_6(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 6n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(6n, h, 17n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def p3_17_w_7(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 7n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(7n, h, 17n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def p3_17_w_8(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 8n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(8n, h, 17n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def p3_17_w_9(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 9n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(9n, h, 17n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p3_17_w_10(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 10n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(10n, h, 17n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p3_17_w_11(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 11n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(11n, h, 17n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(11n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(11n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p3_17_w_12(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 12n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(12n, h, 17n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(12n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(12n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p3_17_w_13(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 13n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(13n, h, 17n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(13n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(13n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p3_17_w_14(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 14n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(14n, h, 17n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(14n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(14n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p3_17_w_15(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 15n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(15n, h, 17n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(15n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(15n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p3_17_w_16(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 16n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(16n, h, 17n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(16n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(16n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p3_17_w_17(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 17n : Nat}) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(17n, h, 17n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 17n))
       P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)), {==})),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ay, h, rya)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(17n, Nat.mul(17n, _)))
       %ew : P.Yes(Nat.is_le(17n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p3_17_tab(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h))) ->
    P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)):
  branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 17n, pick(w, 17n, lt_succ(w, 17n, A.le_trans(w, Nat.mul(w, h), 17n, A.le_mul_r(w, h, pos2(ay, h, rya)),
      P.and_r(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n), mul)))),
    e => p3_17_w_17(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 16n, pick(w, 16n, lt),
    e => p3_17_w_16(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 15n, pick(w, 15n, lt),
    e => p3_17_w_15(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 14n, pick(w, 14n, lt),
    e => p3_17_w_14(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 13n, pick(w, 13n, lt),
    e => p3_17_w_13(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 12n, pick(w, 12n, lt),
    e => p3_17_w_12(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 11n, pick(w, 11n, lt),
    e => p3_17_w_11(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 10n, pick(w, 10n, lt),
    e => p3_17_w_10(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 9n, pick(w, 9n, lt),
    e => p3_17_w_9(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 8n, pick(w, 8n, lt),
    e => p3_17_w_8(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 7n, pick(w, 7n, lt),
    e => p3_17_w_7(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 6n, pick(w, 6n, lt),
    e => p3_17_w_6(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 5n, pick(w, 5n, lt),
    e => p3_17_w_5(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 4n, pick(w, 4n, lt),
    e => p3_17_w_4(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 3n, pick(w, 3n, lt),
    e => p3_17_w_3(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 2n, pick(w, 2n, lt),
    e => p3_17_w_2(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 1n, pick(w, 1n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ax, w, rxa)))),
    lt => branch(p3_body_4(17n, 17n, w, h, ax, ay), w, 0n, pick(w, 0n, lt),
    e => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ax, w, rxa)))),
    lt => Empty.absurd(P.Yes(p3_body_4(17n, 17n, w, h, ax, ay)), A.not_lt_zero(w, lt))))))))))))))))))))

# p3_17: no placement in a box at the origin passes every test of the loops.
def p3_17_finite(+w: Nat,
    +h: Nat,
    +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat,
    +rx: P.Yes(p3_rt_1(w, ax, bx, dx, 2n, 2n, 2n)),
    +ry: P.Yes(p3_rt_1(h, ay, by, dy, 2n, 2n, 2n)),
    +sep: P.Yes(p3_st_0(ax, ay, bx, by, dx, dy, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n)))) -> Empty:
  A.false_true(mp(nov(bx, by, 2n, dx, dy, 2n), False{}, mp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), False{}), mp(Nat.is_le(Nat.add(dy, 2n), h), imp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), False{})), p3_use_8(h, 17n, 17n, w, h, ax, ay, bx, by, dx, dy, mp(Nat.is_le(Nat.add(dx, 2n), w), p3_lp_8(h, 17n, 17n, w, h, ax, ay, bx, by, dx), p3_use_7(w, 17n, 17n, w, h, ax, ay, bx, by, dx, mp(nov(ax, ay, 2n, bx, by, 2n), p3_lp_7(w, 17n, 17n, w, h, ax, ay, bx, by), mp(Nat.is_le(Nat.add(by, 2n), h), imp(nov(ax, ay, 2n, bx, by, 2n), p3_lp_7(w, 17n, 17n, w, h, ax, ay, bx, by)), p3_use_6(h, 17n, 17n, w, h, ax, ay, bx, by, mp(Nat.is_le(Nat.add(bx, 2n), w), p3_lp_6(h, 17n, 17n, w, h, ax, ay, bx), p3_use_5(w, 17n, 17n, w, h, ax, ay, bx, mp(Nat.is_le(Nat.add(ay, 2n), h), p3_lp_5(w, 17n, 17n, w, h, ax, ay), p3_17_tab(w, h, ax, ay, mul,
    P.and_l(Nat.is_le(Nat.add(ax, 2n), w), p3_rt_2(w, ax, bx, dx, 2n, 2n, 2n), rx),
    P.and_l(Nat.is_le(Nat.add(ay, 2n), h), p3_rt_2(h, ay, by, dy, 2n, 2n, 2n), ry)),
    P.and_l(Nat.is_le(Nat.add(ay, 2n), h), p3_rt_2(h, ay, by, dy, 2n, 2n, 2n), ry)),
    lt2(bx, w, P.and_l(Nat.is_le(Nat.add(bx, 2n), w), p3_rt_3(w, ax, bx, dx, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p3_rt_2(w, ax, bx, dx, 2n, 2n, 2n), rx)))),
    P.and_l(Nat.is_le(Nat.add(bx, 2n), w), p3_rt_3(w, ax, bx, dx, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p3_rt_2(w, ax, bx, dx, 2n, 2n, 2n), rx))),
    lt2(by, h, P.and_l(Nat.is_le(Nat.add(by, 2n), h), p3_rt_3(h, ay, by, dy, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p3_rt_2(h, ay, by, dy, 2n, 2n, 2n), ry)))),
    P.and_l(Nat.is_le(Nat.add(by, 2n), h), p3_rt_3(h, ay, by, dy, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p3_rt_2(h, ay, by, dy, 2n, 2n, 2n), ry))),
    P.and_l(nov(ax, ay, 2n, bx, by, 2n), p3_apt_0_2(ax, ay, bx, by, dx, dy, 2n, 2n, 2n), P.and_l(p3_apt_0_1(ax, ay, bx, by, dx, dy, 2n, 2n, 2n), p3_st_1(ax, ay, bx, by, dx, dy, 2n, 2n, 2n), sep))),
    lt2(dx, w, P.and_l(Nat.is_le(Nat.add(dx, 2n), w), True{}, P.and_r(Nat.is_le(Nat.add(bx, 2n), w), p3_rt_3(w, ax, bx, dx, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p3_rt_2(w, ax, bx, dx, 2n, 2n, 2n), rx))))),
    P.and_l(Nat.is_le(Nat.add(dx, 2n), w), True{}, P.and_r(Nat.is_le(Nat.add(bx, 2n), w), p3_rt_3(w, ax, bx, dx, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p3_rt_2(w, ax, bx, dx, 2n, 2n, 2n), rx)))),
    lt2(dy, h, P.and_l(Nat.is_le(Nat.add(dy, 2n), h), True{}, P.and_r(Nat.is_le(Nat.add(by, 2n), h), p3_rt_3(h, ay, by, dy, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p3_rt_2(h, ay, by, dy, 2n, 2n, 2n), ry))))),
    P.and_l(Nat.is_le(Nat.add(dy, 2n), h), True{}, P.and_r(Nat.is_le(Nat.add(by, 2n), h), p3_rt_3(h, ay, by, dy, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p3_rt_2(h, ay, by, dy, 2n, 2n, 2n), ry)))),
    P.and_l(nov(ax, ay, 2n, dx, dy, 2n), True{}, P.and_r(nov(ax, ay, 2n, bx, by, 2n), p3_apt_0_2(ax, ay, bx, by, dx, dy, 2n, 2n, 2n), P.and_l(p3_apt_0_1(ax, ay, bx, by, dx, dy, 2n, 2n, 2n), p3_st_1(ax, ay, bx, by, dx, dy, 2n, 2n, 2n), sep)))),
    P.and_l(nov(bx, by, 2n, dx, dy, 2n), True{}, P.and_l(p3_apt_1_2(ax, ay, bx, by, dx, dy, 2n, 2n, 2n), p3_st_2(ax, ay, bx, by, dx, dy, 2n, 2n, 2n), P.and_r(p3_apt_0_1(ax, ay, bx, by, dx, dy, 2n, 2n, 2n), p3_st_1(ax, ay, bx, by, dx, dy, 2n, 2n, 2n), sep)))))

# p3_17: the same in a box anywhere, by moving the box down and then left.
def p3_17_peel_y(+ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat,
    +w: Nat,
    +h: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat,
    +fly: P.Yes(p3_ft_1(ly, ay, by, dy)),
    +ry: P.Yes(p3_rt_1(Nat.add(ly, h), ay, by, dy, 2n, 2n, 2n)),
    +rx: P.Yes(p3_rt_1(w, ax, bx, dx, 2n, 2n, 2n)),
    +sep: P.Yes(p3_st_0(ax, ay, bx, by, dx, dy, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n)))) -> Empty:
  match ly ay by dy:
    case 0n _ _ _:
      p3_17_finite(w, h, ax, ay, bx, by, dx, dy, rx, ry, sep, mul)
    case 1n++l 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p3_ft_2(1n+l, 0n, by, dy), fly))
    case 1n++l 1n++ay1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p3_ft_3(1n+l, 1n+ay1, 0n, dy), P.and_r(Nat.is_le(1n+l, 1n+ay1), p3_ft_2(1n+l, 1n+ay1, 0n, dy), fly)))
    case 1n++l 1n++ay1 1n++by1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+by1), p3_ft_3(1n+l, 1n+ay1, 1n+by1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ay1), p3_ft_2(1n+l, 1n+ay1, 1n+by1, 0n), fly))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1:
      p3_17_peel_y(l, ay1, by1, dy1, w, h, ax, bx, dx, fly, ry, rx, sep, mul)

def p3_17_peel_x(+lx: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat,
    +ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat,
    +w: Nat,
    +h: Nat,
    +flx: P.Yes(p3_ft_1(lx, ax, bx, dx)),
    +rx: P.Yes(p3_rt_1(Nat.add(lx, w), ax, bx, dx, 2n, 2n, 2n)),
    +fly: P.Yes(p3_ft_1(ly, ay, by, dy)),
    +ry: P.Yes(p3_rt_1(Nat.add(ly, h), ay, by, dy, 2n, 2n, 2n)),
    +sep: P.Yes(p3_st_0(ax, ay, bx, by, dx, dy, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(17n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 17n)))) -> Empty:
  match lx ax bx dx:
    case 0n _ _ _:
      p3_17_peel_y(ly, ay, by, dy, w, h, ax, bx, dx, fly, ry, rx, sep, mul)
    case 1n++l 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p3_ft_2(1n+l, 0n, bx, dx), flx))
    case 1n++l 1n++ax1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p3_ft_3(1n+l, 1n+ax1, 0n, dx), P.and_r(Nat.is_le(1n+l, 1n+ax1), p3_ft_2(1n+l, 1n+ax1, 0n, dx), flx)))
    case 1n++l 1n++ax1 1n++bx1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+bx1), p3_ft_3(1n+l, 1n+ax1, 1n+bx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ax1), p3_ft_2(1n+l, 1n+ax1, 1n+bx1, 0n), flx))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1:
      p3_17_peel_x(l, ax1, bx1, dx1, ly, ay, by, dy, w, h, flx, rx, fly, ry, sep, mul)

def p3_in_17(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +ra: P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))), +rb: P.Yes(Bool.and(F.is_smelter(b), inside(ps, b))), +rd: P.Yes(Bool.and(F.is_smelter(d), inside(ps, d))),
    distinct: P.Yes(P.separate([a, b, d])), +rng: P.Yes(Bool.and(Nat.is_le(17n, F.area(ps)), Nat.is_le(F.area(ps), 17n)))) -> Empty:
  p3_17_peel_x(P.low(ps, P.X{}), P.pos(P.X{}, a), P.pos(P.X{}, b), P.pos(P.X{}, d), P.low(ps, P.Y{}), P.pos(P.Y{}, a), P.pos(P.Y{}, b), P.pos(P.Y{}, d), P.span(ps, P.X{}), P.span(ps, P.Y{}),
    floors_x([a, b, d], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), True{})), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), True{}), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), True{}, P.and_r(F.is_smelter(d), inside(ps, d), rd),
      {==})))),
    p3_roof(ps, P.X{}, a, b, d, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), roofs_x([a, b, d], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), True{})), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), True{}), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), True{}, P.and_r(F.is_smelter(d), inside(ps, d), rd),
      {==}))))),
    floors_y([a, b, d], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), True{})), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), True{}), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), True{}, P.and_r(F.is_smelter(d), inside(ps, d), rd),
      {==})))),
    p3_roof(ps, P.Y{}, a, b, d, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), roofs_y([a, b, d], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), True{})), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), True{}), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), True{}, P.and_r(F.is_smelter(d), inside(ps, d), rd),
      {==}))))),
    p3_sep(a, b, d, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), distinct),
    rng)

# 3 smelters that stand in a print do not fit into a box of 17 tiles.
def p3_no_17(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile,
    distinct: P.Yes(P.separate([a, b, d])),
    +placed: P.Yes(F.enough([a, b, d], F.Here{}, ps, 1n, ps)), +rng: P.Yes(Bool.and(Nat.is_le(17n, F.area(ps)), Nat.is_le(F.area(ps), 17n)))) -> Empty:
  p3_in_17(ps, a, b, d, run_inside(ps, a, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{})), placed)), run_inside(ps, b, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{})), placed))), run_inside(ps, d, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{}, P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{})), placed)))), distinct, rng)

# f3_16: the first four loop levels as a table. Each line with {==} is one run of the
# remaining loops in the kernel, for one box and one corner of the first smelter.
def f3_16_l_2_8_0_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 8n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 8n, eh) : P.Yes(f3_body_4(16n, 16n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, 0n, _))
  {==}

def f3_16_l_2_8_0_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 8n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 8n, eh) : P.Yes(f3_body_4(16n, 16n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, 0n, _))
  {==}

def f3_16_l_2_8_0_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 8n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 8n, eh) : P.Yes(f3_body_4(16n, 16n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, 0n, _))
  {==}

def f3_16_l_2_8_0_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 8n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 8n, eh) : P.Yes(f3_body_4(16n, 16n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, 0n, _))
  {==}

def f3_16_l_2_8_0_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 8n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 4n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 8n, eh) : P.Yes(f3_body_4(16n, 16n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, _, ay))
  %Equal.sym(Nat, ay, 4n, ey) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, 0n, _))
  {==}

def f3_16_l_2_8_0_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 8n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 5n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 8n, eh) : P.Yes(f3_body_4(16n, 16n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, _, ay))
  %Equal.sym(Nat, ay, 5n, ey) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, 0n, _))
  {==}

def f3_16_l_2_8_0_6(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 8n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 6n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 8n, eh) : P.Yes(f3_body_4(16n, 16n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, _, ay))
  %Equal.sym(Nat, ay, 6n, ey) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, 0n, _))
  {==}

def f3_16_l_2_8_0_7(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 8n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 7n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 8n, eh) : P.Yes(f3_body_4(16n, 16n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, _, ay))
  %Equal.sym(Nat, ay, 7n, ey) : P.Yes(f3_body_4(16n, 16n, 2n, 8n, 0n, _))
  {==}

def f3_16_l_4_4_0_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 0n, _))
  {==}

def f3_16_l_4_4_0_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 0n, _))
  {==}

def f3_16_l_4_4_0_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 0n, _))
  {==}

def f3_16_l_4_4_0_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 0n, _))
  {==}

def f3_16_l_4_4_1_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 1n, _))
  {==}

def f3_16_l_4_4_1_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 1n, _))
  {==}

def f3_16_l_4_4_1_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 1n, _))
  {==}

def f3_16_l_4_4_1_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 1n, _))
  {==}

def f3_16_l_4_4_2_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 2n, _))
  {==}

def f3_16_l_4_4_2_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 2n, _))
  {==}

def f3_16_l_4_4_2_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 2n, _))
  {==}

def f3_16_l_4_4_2_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f3_body_4(16n, 16n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f3_body_4(16n, 16n, 4n, 4n, 2n, _))
  {==}

def f3_16_l_8_2_0_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 0n, _))
  {==}

def f3_16_l_8_2_0_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 0n, _))
  {==}

def f3_16_l_8_2_1_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 1n, _))
  {==}

def f3_16_l_8_2_1_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 1n, _))
  {==}

def f3_16_l_8_2_2_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 2n, _))
  {==}

def f3_16_l_8_2_2_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 2n, _))
  {==}

def f3_16_l_8_2_3_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 3n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 3n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 3n, _))
  {==}

def f3_16_l_8_2_3_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 3n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 3n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 3n, _))
  {==}

def f3_16_l_8_2_4_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 4n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 4n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 4n, _))
  {==}

def f3_16_l_8_2_4_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 4n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 4n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 4n, _))
  {==}

def f3_16_l_8_2_5_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 5n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 5n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 5n, _))
  {==}

def f3_16_l_8_2_5_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 5n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 5n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 5n, _))
  {==}

def f3_16_l_8_2_6_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 6n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 6n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 6n, _))
  {==}

def f3_16_l_8_2_6_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 8n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 6n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 8n, ew) : P.Yes(f3_body_4(16n, 16n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f3_body_4(16n, 16n, 8n, _, ax, ay))
  %Equal.sym(Nat, ax, 6n, ea) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f3_body_4(16n, 16n, 8n, 2n, 6n, _))
  {==}

def f3_16_x_2_8_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 2n : Nat}, +eh: {h == 8n : Nat}, +ea: {ax == 0n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 7n, pick(ay, 7n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f3_16_l_2_8_0_7(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 6n, pick(ay, 6n, lt),
    e => f3_16_l_2_8_0_6(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 5n, pick(ay, 5n, lt),
    e => f3_16_l_2_8_0_5(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 4n, pick(ay, 4n, lt),
    e => f3_16_l_2_8_0_4(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 3n, pick(ay, 3n, lt),
    e => f3_16_l_2_8_0_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f3_16_l_2_8_0_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f3_16_l_2_8_0_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f3_16_l_2_8_0_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))))))))

def f3_16_x_4_4_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 4n : Nat}, +eh: {h == 4n : Nat}, +ea: {ax == 0n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 3n, pick(ay, 3n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f3_16_l_4_4_0_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f3_16_l_4_4_0_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f3_16_l_4_4_0_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f3_16_l_4_4_0_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))))

def f3_16_x_4_4_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 4n : Nat}, +eh: {h == 4n : Nat}, +ea: {ax == 1n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 3n, pick(ay, 3n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f3_16_l_4_4_1_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f3_16_l_4_4_1_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f3_16_l_4_4_1_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f3_16_l_4_4_1_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))))

def f3_16_x_4_4_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 4n : Nat}, +eh: {h == 4n : Nat}, +ea: {ax == 2n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 3n, pick(ay, 3n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f3_16_l_4_4_2_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f3_16_l_4_4_2_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f3_16_l_4_4_2_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f3_16_l_4_4_2_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))))

def f3_16_x_8_2_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 8n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 0n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f3_16_l_8_2_0_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f3_16_l_8_2_0_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f3_16_x_8_2_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 8n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 1n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f3_16_l_8_2_1_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f3_16_l_8_2_1_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f3_16_x_8_2_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 8n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 2n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f3_16_l_8_2_2_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f3_16_l_8_2_2_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f3_16_x_8_2_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 8n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 3n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f3_16_l_8_2_3_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f3_16_l_8_2_3_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f3_16_x_8_2_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 8n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 4n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f3_16_l_8_2_4_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f3_16_l_8_2_4_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f3_16_x_8_2_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 8n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 5n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f3_16_l_8_2_5_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f3_16_l_8_2_5_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f3_16_x_8_2_6(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 8n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 6n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f3_16_l_8_2_6_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f3_16_l_8_2_6_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f3_16_b_2_8(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 2n : Nat}, +eh: {h == 8n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 1n, pick(ax, 1n, (%ew : P.Yes(Nat.is_lt(ax, _))
      lt2(ax, w, rxa))),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(Nat.add(_, 2n), 2n))
       %ew : P.Yes(Nat.is_le(Nat.add(ax, 2n), _))
       rxa))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 0n, pick(ax, 0n, lt),
    e => f3_16_x_2_8_0(w, h, ax, ay, rya, ew, eh, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ax, lt))))

def f3_16_b_4_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 4n : Nat}, +eh: {h == 4n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 3n, pick(ax, 3n, (%ew : P.Yes(Nat.is_lt(ax, _))
      lt2(ax, w, rxa))),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(Nat.add(_, 2n), 4n))
       %ew : P.Yes(Nat.is_le(Nat.add(ax, 2n), _))
       rxa))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 2n, pick(ax, 2n, lt),
    e => f3_16_x_4_4_2(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 1n, pick(ax, 1n, lt),
    e => f3_16_x_4_4_1(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 0n, pick(ax, 0n, lt),
    e => f3_16_x_4_4_0(w, h, ax, ay, rya, ew, eh, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ax, lt))))))

def f3_16_b_8_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 8n : Nat}, +eh: {h == 2n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 7n, pick(ax, 7n, (%ew : P.Yes(Nat.is_lt(ax, _))
      lt2(ax, w, rxa))),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(Nat.add(_, 2n), 8n))
       %ew : P.Yes(Nat.is_le(Nat.add(ax, 2n), _))
       rxa))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 6n, pick(ax, 6n, lt),
    e => f3_16_x_8_2_6(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 5n, pick(ax, 5n, lt),
    e => f3_16_x_8_2_5(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 4n, pick(ax, 4n, lt),
    e => f3_16_x_8_2_4(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 3n, pick(ax, 3n, lt),
    e => f3_16_x_8_2_3(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 2n, pick(ax, 2n, lt),
    e => f3_16_x_8_2_2(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 1n, pick(ax, 1n, lt),
    e => f3_16_x_8_2_1(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), ax, 0n, pick(ax, 0n, lt),
    e => f3_16_x_8_2_0(w, h, ax, ay, rya, ew, eh, e),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(ax, lt))))))))))

def f3_16_w_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 2n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 8n, pick(h, 8n, div_bound(2n, h, 16n, 8n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => f3_16_b_2_8(w, h, ax, ay, rxa, rya, ew, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 7n, pick(h, 7n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 6n, pick(h, 6n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 5n, pick(h, 5n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))))))))

def f3_16_w_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 3n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 5n, pick(h, 5n, div_bound(3n, h, 16n, 5n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))))

def f3_16_w_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 4n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 4n, pick(h, 4n, div_bound(4n, h, 16n, 4n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => f3_16_b_4_4(w, h, ax, ay, rxa, rya, ew, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))))

def f3_16_w_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 5n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 3n, pick(h, 3n, div_bound(5n, h, 16n, 3n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))

def f3_16_w_6(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 6n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(6n, h, 16n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def f3_16_w_7(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 7n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(7n, h, 16n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def f3_16_w_8(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 8n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(8n, h, 16n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => f3_16_b_8_2(w, h, ax, ay, rxa, rya, ew, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def f3_16_w_9(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 9n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(9n, h, 16n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f3_16_w_10(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 10n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(10n, h, 16n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f3_16_w_11(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 11n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(11n, h, 16n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(11n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(11n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f3_16_w_12(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 12n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(12n, h, 16n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(12n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(12n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f3_16_w_13(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 13n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(13n, h, 16n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(13n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(13n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f3_16_w_14(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 14n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(14n, h, 16n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(14n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(14n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f3_16_w_15(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 15n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(15n, h, 16n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(15n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(15n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f3_16_w_16(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 16n : Nat}) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(16n, h, 16n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 16n))
       P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)), {==})),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ay, h, rya)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(16n, Nat.mul(16n, _)))
       %ew : P.Yes(Nat.is_le(16n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f3_16_tab(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h))) ->
    P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)):
  branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 16n, pick(w, 16n, lt_succ(w, 16n, A.le_trans(w, Nat.mul(w, h), 16n, A.le_mul_r(w, h, pos2(ay, h, rya)),
      P.and_r(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n), mul)))),
    e => f3_16_w_16(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 15n, pick(w, 15n, lt),
    e => f3_16_w_15(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 14n, pick(w, 14n, lt),
    e => f3_16_w_14(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 13n, pick(w, 13n, lt),
    e => f3_16_w_13(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 12n, pick(w, 12n, lt),
    e => f3_16_w_12(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 11n, pick(w, 11n, lt),
    e => f3_16_w_11(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 10n, pick(w, 10n, lt),
    e => f3_16_w_10(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 9n, pick(w, 9n, lt),
    e => f3_16_w_9(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 8n, pick(w, 8n, lt),
    e => f3_16_w_8(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 7n, pick(w, 7n, lt),
    e => f3_16_w_7(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 6n, pick(w, 6n, lt),
    e => f3_16_w_6(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 5n, pick(w, 5n, lt),
    e => f3_16_w_5(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 4n, pick(w, 4n, lt),
    e => f3_16_w_4(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 3n, pick(w, 3n, lt),
    e => f3_16_w_3(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 2n, pick(w, 2n, lt),
    e => f3_16_w_2(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 1n, pick(w, 1n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ax, w, rxa)))),
    lt => branch(f3_body_4(16n, 16n, w, h, ax, ay), w, 0n, pick(w, 0n, lt),
    e => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ax, w, rxa)))),
    lt => Empty.absurd(P.Yes(f3_body_4(16n, 16n, w, h, ax, ay)), A.not_lt_zero(w, lt)))))))))))))))))))

# f3_16: no placement in a box at the origin passes every test of the loops.
def f3_16_finite(+w: Nat,
    +h: Nat,
    +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat,
    +rx: P.Yes(f3_rt_1(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n)),
    +ry: P.Yes(f3_rt_1(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +sep: P.Yes(f3_st_0(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +fda: P.Yes(feds(ax, ay, cx, cy, sx, sy, ox, oy)),
    +fdb: P.Yes(feds(bx, by, cx, cy, sx, sy, ox, oy)),
    +fdd: P.Yes(feds(dx, dy, cx, cy, sx, sy, ox, oy)),
    +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n)))) -> Empty:
  A.false_true(mp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{}, mp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{}), mp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{})), mp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{}))), mp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{})))), mp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{}))))), mp(nov(bx, by, 2n, ox, oy, 1n), imp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{})))))), mp(nov(ax, ay, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, ox, oy, 1n), imp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{}))))))), f3_use_14(h, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, f3_use_13(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, mp(nov(cx, cy, 1n, sx, sy, 1n), f3_lp_13(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy), mp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(cx, cy, 1n, sx, sy, 1n), f3_lp_13(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy)), mp(nov(bx, by, 2n, sx, sy, 1n), imp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(cx, cy, 1n, sx, sy, 1n), f3_lp_13(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy))), mp(nov(ax, ay, 2n, sx, sy, 1n), imp(nov(bx, by, 2n, sx, sy, 1n), imp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(cx, cy, 1n, sx, sy, 1n), f3_lp_13(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy)))), f3_use_12(h, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, f3_use_11(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, mp(nov(dx, dy, 2n, cx, cy, 1n), f3_lp_11(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy), mp(nov(bx, by, 2n, cx, cy, 1n), imp(nov(dx, dy, 2n, cx, cy, 1n), f3_lp_11(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy)), mp(nov(ax, ay, 2n, cx, cy, 1n), imp(nov(bx, by, 2n, cx, cy, 1n), imp(nov(dx, dy, 2n, cx, cy, 1n), f3_lp_11(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy))), f3_use_10(h, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, cy, f3_use_9(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, cx, mp(nov(bx, by, 2n, dx, dy, 2n), f3_lp_9(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy), mp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), f3_lp_9(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy)), mp(Nat.is_le(Nat.add(dy, 2n), h), imp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), f3_lp_9(w, 16n, 16n, w, h, ax, ay, bx, by, dx, dy))), f3_use_8(h, 16n, 16n, w, h, ax, ay, bx, by, dx, dy, mp(Nat.is_le(Nat.add(dx, 2n), w), f3_lp_8(h, 16n, 16n, w, h, ax, ay, bx, by, dx), f3_use_7(w, 16n, 16n, w, h, ax, ay, bx, by, dx, mp(nov(ax, ay, 2n, bx, by, 2n), f3_lp_7(w, 16n, 16n, w, h, ax, ay, bx, by), mp(Nat.is_le(Nat.add(by, 2n), h), imp(nov(ax, ay, 2n, bx, by, 2n), f3_lp_7(w, 16n, 16n, w, h, ax, ay, bx, by)), f3_use_6(h, 16n, 16n, w, h, ax, ay, bx, by, mp(Nat.is_le(Nat.add(bx, 2n), w), f3_lp_6(h, 16n, 16n, w, h, ax, ay, bx), f3_use_5(w, 16n, 16n, w, h, ax, ay, bx, mp(Nat.is_le(Nat.add(ay, 2n), h), f3_lp_5(w, 16n, 16n, w, h, ax, ay), f3_16_tab(w, h, ax, ay, mul,
    P.and_l(Nat.is_le(Nat.add(ax, 2n), w), f3_rt_2(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), rx),
    P.and_l(Nat.is_le(Nat.add(ay, 2n), h), f3_rt_2(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), ry)),
    P.and_l(Nat.is_le(Nat.add(ay, 2n), h), f3_rt_2(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), ry)),
    lt2(bx, w, P.and_l(Nat.is_le(Nat.add(bx, 2n), w), f3_rt_3(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f3_rt_2(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), rx)))),
    P.and_l(Nat.is_le(Nat.add(bx, 2n), w), f3_rt_3(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f3_rt_2(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), rx))),
    lt2(by, h, P.and_l(Nat.is_le(Nat.add(by, 2n), h), f3_rt_3(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f3_rt_2(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), ry)))),
    P.and_l(Nat.is_le(Nat.add(by, 2n), h), f3_rt_3(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f3_rt_2(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), ry))),
    P.and_l(nov(ax, ay, 2n, bx, by, 2n), f3_apt_0_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep))),
    lt2(dx, w, P.and_l(Nat.is_le(Nat.add(dx, 2n), w), f3_rt_4(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f3_rt_3(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f3_rt_2(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), rx))))),
    P.and_l(Nat.is_le(Nat.add(dx, 2n), w), f3_rt_4(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f3_rt_3(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f3_rt_2(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), rx)))),
    lt2(dy, h, P.and_l(Nat.is_le(Nat.add(dy, 2n), h), f3_rt_4(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f3_rt_3(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f3_rt_2(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), ry))))),
    P.and_l(Nat.is_le(Nat.add(dy, 2n), h), f3_rt_4(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f3_rt_3(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f3_rt_2(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), ry)))),
    P.and_l(nov(ax, ay, 2n, dx, dy, 2n), f3_apt_0_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), f3_apt_0_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep)))),
    P.and_l(nov(bx, by, 2n, dx, dy, 2n), f3_apt_1_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_1_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep)))),
    lt1(cx, w, P.and_l(Nat.is_le(Nat.add(cx, 1n), w), f3_rt_5(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dx, 2n), w), f3_rt_4(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f3_rt_3(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f3_rt_2(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), rx)))))),
    lt1(cy, h, P.and_l(Nat.is_le(Nat.add(cy, 1n), h), f3_rt_5(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dy, 2n), h), f3_rt_4(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f3_rt_3(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f3_rt_2(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), ry)))))),
    P.and_l(nov(ax, ay, 2n, cx, cy, 1n), f3_apt_0_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, dx, dy, 2n), f3_apt_0_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), f3_apt_0_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep))))),
    P.and_l(nov(bx, by, 2n, cx, cy, 1n), f3_apt_1_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, dx, dy, 2n), f3_apt_1_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_1_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep))))),
    P.and_l(nov(dx, dy, 2n, cx, cy, 1n), f3_apt_2_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_2_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_1_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep))))),
    lt1(sx, w, P.and_l(Nat.is_le(Nat.add(sx, 1n), w), f3_rt_6(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(cx, 1n), w), f3_rt_5(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dx, 2n), w), f3_rt_4(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f3_rt_3(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f3_rt_2(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), rx))))))),
    lt1(sy, h, P.and_l(Nat.is_le(Nat.add(sy, 1n), h), f3_rt_6(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(cy, 1n), h), f3_rt_5(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dy, 2n), h), f3_rt_4(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f3_rt_3(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f3_rt_2(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), ry))))))),
    P.and_l(nov(ax, ay, 2n, sx, sy, 1n), f3_apt_0_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, cx, cy, 1n), f3_apt_0_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, dx, dy, 2n), f3_apt_0_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), f3_apt_0_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))),
    P.and_l(nov(bx, by, 2n, sx, sy, 1n), f3_apt_1_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, cx, cy, 1n), f3_apt_1_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, dx, dy, 2n), f3_apt_1_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_1_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))),
    P.and_l(nov(dx, dy, 2n, sx, sy, 1n), f3_apt_2_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(dx, dy, 2n, cx, cy, 1n), f3_apt_2_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_2_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_1_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))),
    P.and_l(nov(cx, cy, 1n, sx, sy, 1n), f3_apt_3_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_3_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_2_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_1_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))),
    lt1(ox, w, P.and_l(Nat.is_le(Nat.add(ox, 1n), w), True{}, P.and_r(Nat.is_le(Nat.add(sx, 1n), w), f3_rt_6(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(cx, 1n), w), f3_rt_5(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dx, 2n), w), f3_rt_4(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f3_rt_3(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f3_rt_2(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), rx)))))))),
    lt1(oy, h, P.and_l(Nat.is_le(Nat.add(oy, 1n), h), True{}, P.and_r(Nat.is_le(Nat.add(sy, 1n), h), f3_rt_6(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(cy, 1n), h), f3_rt_5(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dy, 2n), h), f3_rt_4(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f3_rt_3(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f3_rt_2(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), ry)))))))),
    P.and_l(nov(ax, ay, 2n, ox, oy, 1n), True{}, P.and_r(nov(ax, ay, 2n, sx, sy, 1n), f3_apt_0_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, cx, cy, 1n), f3_apt_0_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, dx, dy, 2n), f3_apt_0_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), f3_apt_0_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep))))))),
    P.and_l(nov(bx, by, 2n, ox, oy, 1n), True{}, P.and_r(nov(bx, by, 2n, sx, sy, 1n), f3_apt_1_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, cx, cy, 1n), f3_apt_1_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, dx, dy, 2n), f3_apt_1_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_1_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep))))))),
    P.and_l(nov(dx, dy, 2n, ox, oy, 1n), True{}, P.and_r(nov(dx, dy, 2n, sx, sy, 1n), f3_apt_2_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(dx, dy, 2n, cx, cy, 1n), f3_apt_2_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_2_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_1_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep))))))),
    P.and_l(nov(cx, cy, 1n, ox, oy, 1n), True{}, P.and_r(nov(cx, cy, 1n, sx, sy, 1n), f3_apt_3_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f3_apt_3_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_2_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_1_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep))))))),
    P.and_l(nov(sx, sy, 1n, ox, oy, 1n), True{}, P.and_l(f3_apt_4_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_5(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_3_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_4(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_2_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_3(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_1_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_2(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f3_apt_0_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), f3_st_1(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n), sep))))))),
    fda),
    fdb),
    fdd))

# f3_16: the same in a box anywhere, by moving the box down and then left.
def f3_16_peel_y(+ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat, +cy: Nat, +sy: Nat, +oy: Nat,
    +w: Nat,
    +h: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat, +cx: Nat, +sx: Nat, +ox: Nat,
    +fly: P.Yes(f3_ft_1(ly, ay, by, dy, cy, sy, oy)),
    +ry: P.Yes(f3_rt_1(Nat.add(ly, h), ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +rx: P.Yes(f3_rt_1(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n)),
    +sep: P.Yes(f3_st_0(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +fda: P.Yes(feds(ax, ay, cx, cy, sx, sy, ox, oy)),
    +fdb: P.Yes(feds(bx, by, cx, cy, sx, sy, ox, oy)),
    +fdd: P.Yes(feds(dx, dy, cx, cy, sx, sy, ox, oy)),
    +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n)))) -> Empty:
  match ly ay by dy cy sy oy:
    case 0n _ _ _ _ _ _:
      f3_16_finite(w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, rx, ry, sep, fda, fdb, fdd, mul)
    case 1n++l 0n _ _ _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f3_ft_2(1n+l, 0n, by, dy, cy, sy, oy), fly))
    case 1n++l 1n++ay1 0n _ _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f3_ft_3(1n+l, 1n+ay1, 0n, dy, cy, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+ay1), f3_ft_2(1n+l, 1n+ay1, 0n, dy, cy, sy, oy), fly)))
    case 1n++l 1n++ay1 1n++by1 0n _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f3_ft_4(1n+l, 1n+ay1, 1n+by1, 0n, cy, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+by1), f3_ft_3(1n+l, 1n+ay1, 1n+by1, 0n, cy, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+ay1), f3_ft_2(1n+l, 1n+ay1, 1n+by1, 0n, cy, sy, oy), fly))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f3_ft_5(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+dy1), f3_ft_4(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+by1), f3_ft_3(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+ay1), f3_ft_2(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n, sy, oy), fly)))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 1n++cy1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f3_ft_6(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+cy1, 0n, oy), P.and_r(Nat.is_le(1n+l, 1n+cy1), f3_ft_5(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+cy1, 0n, oy), P.and_r(Nat.is_le(1n+l, 1n+dy1), f3_ft_4(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+cy1, 0n, oy), P.and_r(Nat.is_le(1n+l, 1n+by1), f3_ft_3(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+cy1, 0n, oy), P.and_r(Nat.is_le(1n+l, 1n+ay1), f3_ft_2(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+cy1, 0n, oy), fly))))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 1n++cy1 1n++sy1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+sy1), f3_ft_6(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+cy1, 1n+sy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+cy1), f3_ft_5(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+cy1, 1n+sy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+dy1), f3_ft_4(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+cy1, 1n+sy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+by1), f3_ft_3(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+cy1, 1n+sy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ay1), f3_ft_2(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+cy1, 1n+sy1, 0n), fly)))))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 1n++cy1 1n++sy1 1n++oy1:
      f3_16_peel_y(l, ay1, by1, dy1, cy1, sy1, oy1, w, h, ax, bx, dx, cx, sx, ox, fly, ry, rx, sep, fda, fdb, fdd, mul)

def f3_16_peel_x(+lx: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat, +cx: Nat, +sx: Nat, +ox: Nat,
    +ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat, +cy: Nat, +sy: Nat, +oy: Nat,
    +w: Nat,
    +h: Nat,
    +flx: P.Yes(f3_ft_1(lx, ax, bx, dx, cx, sx, ox)),
    +rx: P.Yes(f3_rt_1(Nat.add(lx, w), ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n)),
    +fly: P.Yes(f3_ft_1(ly, ay, by, dy, cy, sy, oy)),
    +ry: P.Yes(f3_rt_1(Nat.add(ly, h), ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +sep: P.Yes(f3_st_0(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +fda: P.Yes(feds(ax, ay, cx, cy, sx, sy, ox, oy)),
    +fdb: P.Yes(feds(bx, by, cx, cy, sx, sy, ox, oy)),
    +fdd: P.Yes(feds(dx, dy, cx, cy, sx, sy, ox, oy)),
    +mul: P.Yes(Bool.and(Nat.is_le(16n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 16n)))) -> Empty:
  match lx ax bx dx cx sx ox:
    case 0n _ _ _ _ _ _:
      f3_16_peel_y(ly, ay, by, dy, cy, sy, oy, w, h, ax, bx, dx, cx, sx, ox, fly, ry, rx, sep, fda, fdb, fdd, mul)
    case 1n++l 0n _ _ _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f3_ft_2(1n+l, 0n, bx, dx, cx, sx, ox), flx))
    case 1n++l 1n++ax1 0n _ _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f3_ft_3(1n+l, 1n+ax1, 0n, dx, cx, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+ax1), f3_ft_2(1n+l, 1n+ax1, 0n, dx, cx, sx, ox), flx)))
    case 1n++l 1n++ax1 1n++bx1 0n _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f3_ft_4(1n+l, 1n+ax1, 1n+bx1, 0n, cx, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+bx1), f3_ft_3(1n+l, 1n+ax1, 1n+bx1, 0n, cx, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+ax1), f3_ft_2(1n+l, 1n+ax1, 1n+bx1, 0n, cx, sx, ox), flx))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f3_ft_5(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+dx1), f3_ft_4(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+bx1), f3_ft_3(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+ax1), f3_ft_2(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n, sx, ox), flx)))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 1n++cx1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f3_ft_6(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+cx1, 0n, ox), P.and_r(Nat.is_le(1n+l, 1n+cx1), f3_ft_5(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+cx1, 0n, ox), P.and_r(Nat.is_le(1n+l, 1n+dx1), f3_ft_4(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+cx1, 0n, ox), P.and_r(Nat.is_le(1n+l, 1n+bx1), f3_ft_3(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+cx1, 0n, ox), P.and_r(Nat.is_le(1n+l, 1n+ax1), f3_ft_2(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+cx1, 0n, ox), flx))))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 1n++cx1 1n++sx1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+sx1), f3_ft_6(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+cx1, 1n+sx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+cx1), f3_ft_5(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+cx1, 1n+sx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+dx1), f3_ft_4(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+cx1, 1n+sx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+bx1), f3_ft_3(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+cx1, 1n+sx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ax1), f3_ft_2(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+cx1, 1n+sx1, 0n), flx)))))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 1n++cx1 1n++sx1 1n++ox1:
      f3_16_peel_x(l, ax1, bx1, dx1, cx1, sx1, ox1, ly, ay, by, dy, cy, sy, oy, w, h, flx, rx, fly, ry, sep, fda, fdb, fdd, mul)

def f3_in(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, c, s, o])),
    +routed: P.Yes(served([a, b, d], rs, ps, c, s, o)),
    +few3: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),
    +ra: P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))), +rb: P.Yes(Bool.and(F.is_smelter(b), inside(ps, b))), +rd: P.Yes(Bool.and(F.is_smelter(d), inside(ps, d))), +nc: P.Yes(inside(ps, c)), +ns: P.Yes(inside(ps, s)), +no: P.Yes(inside(ps, o)),
    +rng: P.Yes(Bool.and(Nat.is_le(16n, F.area(ps)), Nat.is_le(F.area(ps), 16n)))) -> Empty:
  f3_16_peel_x(P.low(ps, P.X{}), P.pos(P.X{}, a), P.pos(P.X{}, b), P.pos(P.X{}, d), P.pos(P.X{}, c), P.pos(P.X{}, s), P.pos(P.X{}, o), P.low(ps, P.Y{}), P.pos(P.Y{}, a), P.pos(P.Y{}, b), P.pos(P.Y{}, d), P.pos(P.Y{}, c), P.pos(P.Y{}, s), P.pos(P.Y{}, o), P.span(ps, P.X{}), P.span(ps, P.Y{}),
    floors_x([a, b, d, c, s, o], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})), nc,
      P.and_i(inside(ps, s), Bool.and(inside(ps, o), True{}), ns,
      P.and_i(inside(ps, o), True{}, no,
      {==}))))))),
    f3_roof(ps, P.X{}, a, b, d, c, s, o, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), roofs_x([a, b, d, c, s, o], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})), nc,
      P.and_i(inside(ps, s), Bool.and(inside(ps, o), True{}), ns,
      P.and_i(inside(ps, o), True{}, no,
      {==})))))))),
    floors_y([a, b, d, c, s, o], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})), nc,
      P.and_i(inside(ps, s), Bool.and(inside(ps, o), True{}), ns,
      P.and_i(inside(ps, o), True{}, no,
      {==}))))))),
    f3_roof(ps, P.Y{}, a, b, d, c, s, o, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), roofs_y([a, b, d, c, s, o], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})), nc,
      P.and_i(inside(ps, s), Bool.and(inside(ps, o), True{}), ns,
      P.and_i(inside(ps, o), True{}, no,
      {==})))))))),
    f3_sep(a, b, d, c, s, o, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), clear),
    feds_of(rs, ps, c, s, o, P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), apart_ports, ported, few3, a,
      P.and_l(served1(rs, ps, a, c, s, o), Bool.and(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), True{})), routed)),
    feds_of(rs, ps, c, s, o, P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), apart_ports, ported, few3, b,
      P.and_l(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), True{}), P.and_r(served1(rs, ps, a, c, s, o), Bool.and(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), True{})), routed))),
    feds_of(rs, ps, c, s, o, P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), apart_ports, ported, few3, d,
      P.and_l(served1(rs, ps, d, c, s, o), True{}, P.and_r(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), True{}), P.and_r(served1(rs, ps, a, c, s, o), Bool.and(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), True{})), routed)))),
    rng)

def f3_few(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, c, s, o])),
    +routed: P.Yes(served([a, b, d], rs, ps, c, s, o)),
    +few3: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)), +rng: P.Yes(Bool.and(Nat.is_le(16n, F.area(ps)), Nat.is_le(F.area(ps), 16n)))) -> Empty:
  f3_in(ps, a, b, d, c, s, o, rs, apart, distinct, apart_ports, placed, ported, lit, limited, grid, belts, clear, routed, few3,
    run_inside(ps, a, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{})), placed)), run_inside(ps, b, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{})), placed))), run_inside(ps, d, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{}, P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), True{})), placed)))),
    port_inside(ps, c, P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(Nat.is_le(1n, F.across(ps, F.Port{}, ps, c)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, s)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{})), ported)), port_inside(ps, s, P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_l(Nat.is_le(1n, F.across(ps, F.Port{}, ps, s)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Port{}, ps, c)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, s)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{})), ported))), port_inside(ps, o, P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_l(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{}, P.and_r(Nat.is_le(1n, F.across(ps, F.Port{}, ps, s)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Port{}, ps, c)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, s)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{})), ported)))),
    rng)

# 3 smelters, three ports and routes between them do not fit into 16 tiles.
def f3_no(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, c, s, o])),
    routed: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)) ->
      P.Yes(served([a, b, d], rs, ps, c, s, o)),
    +le: P.Yes(Nat.is_le(F.area(ps), 16n))) -> Empty:
  f3_few(ps, a, b, d, c, s, o, rs, apart, distinct, apart_ports, placed, ported, lit, limited, grid, belts, clear,
    routed((%A.add_comm(F.sum(ps, F.Belts{}, ps), 1n) : P.Yes(Nat.is_le(_, 4n))
     few(ps, 3n, apart,
       (%A.mul_one(F.number([a, b, d])) : {Nat.is_le(_, F.caps(ps, F.Here{}, ps)) == True{} : Bool}
        F.tallied([a, b, d], F.Here{}, ps, 1n, ps, distinct, placed)),
       F.poles_ge(F.number([a, b, d]), F.caps(ps, F.Power{}, ps), F.sum(ps, F.Spare{}, ps),
         F.sum(ps, F.Nodes{}, ps),
         (%A.mul_one(F.number([a, b, d])) : {Nat.is_le(_, F.caps(ps, F.Power{}, ps)) == True{} : Bool}
          F.tallied([a, b, d], F.Power{}, ps, 1n, ps, distinct, lit)),
         grid, F.power_sum(ps, ps, limited)),
       le))),
    (%A.add_comm(F.sum(ps, F.Belts{}, ps), 1n) : P.Yes(Nat.is_le(_, 4n))
     few(ps, 3n, apart,
       (%A.mul_one(F.number([a, b, d])) : {Nat.is_le(_, F.caps(ps, F.Here{}, ps)) == True{} : Bool}
        F.tallied([a, b, d], F.Here{}, ps, 1n, ps, distinct, placed)),
       F.poles_ge(F.number([a, b, d]), F.caps(ps, F.Power{}, ps), F.sum(ps, F.Spare{}, ps),
         F.sum(ps, F.Nodes{}, ps),
         (%A.mul_one(F.number([a, b, d])) : {Nat.is_le(_, F.caps(ps, F.Power{}, ps)) == True{} : Bool}
          F.tallied([a, b, d], F.Power{}, ps, 1n, ps, distinct, lit)),
         grid, F.power_sum(ps, ps, limited)),
       le)),
    P.and_i(Nat.is_le(16n, F.area(ps)), Nat.is_le(F.area(ps), 16n),
      F.floor_ports(ps, [a, b, d], [c, s, o], apart, distinct, apart_ports, placed, ported, lit,
        limited, grid),
      le))

def three_split(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, c, s, o])),
    routed: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)) ->
      P.Yes(served([a, b, d], rs, ps, c, s, o)),
    le: P.Yes(Nat.is_le(F.area(ps), 17n)),
    dec: P.Yes(Nat.is_le(F.area(ps), 16n)) | P.Yes(Bool.not(Nat.is_le(F.area(ps), 16n)))) -> Empty:
  match dec:
    case Inl{+y}:
      f3_no(ps, a, b, d, c, s, o, rs, apart, distinct, apart_ports, placed, ported, lit, limited, grid, belts, clear, routed, y)
    case Inr{n}:
      p3_no_17(ps, a, b, d, distinct, placed,
        P.and_i(Nat.is_le(17n, F.area(ps)), Nat.is_le(F.area(ps), 17n),
          above(16n, F.area(ps), n), le))

def three_small(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, c, s, o])),
    routed: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)) ->
      P.Yes(served([a, b, d], rs, ps, c, s, o)),
    le: P.Yes(Nat.is_le(F.area(ps), 17n))) -> Empty:
  three_split(ps, a, b, d, c, s, o, rs, apart, distinct, apart_ports, placed, ported, lit, limited, grid, belts, clear, routed, le, P.decide(Nat.is_le(F.area(ps), 16n)))

# A print with three running smelters has an area of at least 18.
def three_need_eighteen(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, c, s, o])),
    routed: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)) ->
      P.Yes(served([a, b, d], rs, ps, c, s, o))) ->
    P.Yes(Nat.is_le(18n, F.area(ps))):
  settle(Nat.is_le(18n, F.area(ps)), P.decide(Nat.is_le(18n, F.area(ps))),
    n => three_small(ps, a, b, d, c, s, o, rs, apart, distinct, apart_ports, placed, ported, lit, limited, grid, belts, clear, routed, below(17n, F.area(ps), n)))

# Four smelters

# p4: the mirrors of P.separate, P.roof and P.floor on the listed tiles.

def p4_apt_2_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat) -> Bool:
  Bool.and(nov(dx, dy, ed, ex, ey, ee), True{})

def p4_apt_1_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, ex, ey, ee), True{})

def p4_apt_1_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, dx, dy, ed), p4_apt_1_3(ax, ay, bx, by, dx, dy, ex, ey, ea, eb, ed, ee))

def p4_apt_0_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, ex, ey, ee), True{})

def p4_apt_0_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, dx, dy, ed), p4_apt_0_3(ax, ay, bx, by, dx, dy, ex, ey, ea, eb, ed, ee))

def p4_apt_0_1(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, bx, by, eb), p4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, ea, eb, ed, ee))

def p4_st_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat) -> Bool:
  Bool.and(True{}, True{})

def p4_st_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat) -> Bool:
  Bool.and(p4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, ea, eb, ed, ee), p4_st_3(ax, ay, bx, by, dx, dy, ex, ey, ea, eb, ed, ee))

def p4_st_1(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat) -> Bool:
  Bool.and(p4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, ea, eb, ed, ee), p4_st_2(ax, ay, bx, by, dx, dy, ex, ey, ea, eb, ed, ee))

def p4_st_0(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat) -> Bool:
  Bool.and(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, ea, eb, ed, ee), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, ea, eb, ed, ee))

def p4_rt_4(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x4, e4), r), True{})

def p4_rt_3(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x3, e3), r), p4_rt_4(r, x1, x2, x3, x4, e1, e2, e3, e4))

def p4_rt_2(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x2, e2), r), p4_rt_3(r, x1, x2, x3, x4, e1, e2, e3, e4))

def p4_rt_1(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x1, e1), r), p4_rt_2(r, x1, x2, x3, x4, e1, e2, e3, e4))

def p4_ft_4(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x4), True{})

def p4_ft_3(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x3), p4_ft_4(l, x1, x2, x3, x4))

def p4_ft_2(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x2), p4_ft_3(l, x1, x2, x3, x4))

def p4_ft_1(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x1), p4_ft_2(l, x1, x2, x3, x4))

# p4: the loops. lp_i(n, ...) says the rest holds for every value below n.

def p4_body_10(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(ey, 2n), h), imp(nov(ax, ay, 2n, ex, ey, 2n), imp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), False{}))))

def p4_lp_10(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p4_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, m), p4_lp_10(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, ex))

def p4_same_10(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -dx: Nat, -dy: Nat, -ex: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p4_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, x) == p4_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, m) : Bool}:
  %e : {p4_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, x) == p4_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, _) : Bool}
  {==}

def p4_use_10(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +x: Nat, +all: P.Yes(p4_lp_10(n, lo, hi, w, h, ax, ay, bx, by, dx, dy, ex)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p4_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p4_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p4_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, x), p4_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, m), pick(x, m, lt),
        P.and_l(p4_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, m), p4_lp_10(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, ex), all),
        e => p4_same_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, x, m, e),
        y => p4_use_10(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, x, P.and_r(p4_body_10(lo, hi, w, h, ax, ay, bx, by, dx, dy, ex, m), p4_lp_10(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, ex), all), y))

def p4_body_9(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(ex, 2n), w), p4_lp_10(h, lo, hi, w, h, ax, ay, bx, by, dx, dy, ex))

def p4_lp_9(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p4_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, m), p4_lp_9(m, lo, hi, w, h, ax, ay, bx, by, dx, dy))

def p4_same_9(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -dx: Nat, -dy: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p4_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x) == p4_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, m) : Bool}:
  %e : {p4_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x) == p4_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, _) : Bool}
  {==}

def p4_use_9(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +x: Nat, +all: P.Yes(p4_lp_9(n, lo, hi, w, h, ax, ay, bx, by, dx, dy)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p4_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p4_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p4_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x), p4_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, m), pick(x, m, lt),
        P.and_l(p4_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, m), p4_lp_9(m, lo, hi, w, h, ax, ay, bx, by, dx, dy), all),
        e => p4_same_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, x, m, e),
        y => p4_use_9(m, lo, hi, w, h, ax, ay, bx, by, dx, dy, x, P.and_r(p4_body_9(lo, hi, w, h, ax, ay, bx, by, dx, dy, m), p4_lp_9(m, lo, hi, w, h, ax, ay, bx, by, dx, dy), all), y))

def p4_body_8(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(dy, 2n), h), imp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), p4_lp_9(w, lo, hi, w, h, ax, ay, bx, by, dx, dy))))

def p4_lp_8(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p4_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), p4_lp_8(m, lo, hi, w, h, ax, ay, bx, by, dx))

def p4_same_8(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -dx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p4_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x) == p4_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m) : Bool}:
  %e : {p4_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x) == p4_body_8(lo, hi, w, h, ax, ay, bx, by, dx, _) : Bool}
  {==}

def p4_use_8(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +x: Nat, +all: P.Yes(p4_lp_8(n, lo, hi, w, h, ax, ay, bx, by, dx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p4_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p4_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p4_body_8(lo, hi, w, h, ax, ay, bx, by, dx, x), p4_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), pick(x, m, lt),
        P.and_l(p4_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), p4_lp_8(m, lo, hi, w, h, ax, ay, bx, by, dx), all),
        e => p4_same_8(lo, hi, w, h, ax, ay, bx, by, dx, x, m, e),
        y => p4_use_8(m, lo, hi, w, h, ax, ay, bx, by, dx, x, P.and_r(p4_body_8(lo, hi, w, h, ax, ay, bx, by, dx, m), p4_lp_8(m, lo, hi, w, h, ax, ay, bx, by, dx), all), y))

def p4_body_7(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(dx, 2n), w), p4_lp_8(h, lo, hi, w, h, ax, ay, bx, by, dx))

def p4_lp_7(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p4_body_7(lo, hi, w, h, ax, ay, bx, by, m), p4_lp_7(m, lo, hi, w, h, ax, ay, bx, by))

def p4_same_7(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -by: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p4_body_7(lo, hi, w, h, ax, ay, bx, by, x) == p4_body_7(lo, hi, w, h, ax, ay, bx, by, m) : Bool}:
  %e : {p4_body_7(lo, hi, w, h, ax, ay, bx, by, x) == p4_body_7(lo, hi, w, h, ax, ay, bx, by, _) : Bool}
  {==}

def p4_use_7(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +x: Nat, +all: P.Yes(p4_lp_7(n, lo, hi, w, h, ax, ay, bx, by)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p4_body_7(lo, hi, w, h, ax, ay, bx, by, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p4_body_7(lo, hi, w, h, ax, ay, bx, by, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p4_body_7(lo, hi, w, h, ax, ay, bx, by, x), p4_body_7(lo, hi, w, h, ax, ay, bx, by, m), pick(x, m, lt),
        P.and_l(p4_body_7(lo, hi, w, h, ax, ay, bx, by, m), p4_lp_7(m, lo, hi, w, h, ax, ay, bx, by), all),
        e => p4_same_7(lo, hi, w, h, ax, ay, bx, by, x, m, e),
        y => p4_use_7(m, lo, hi, w, h, ax, ay, bx, by, x, P.and_r(p4_body_7(lo, hi, w, h, ax, ay, bx, by, m), p4_lp_7(m, lo, hi, w, h, ax, ay, bx, by), all), y))

def p4_body_6(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(by, 2n), h), imp(nov(ax, ay, 2n, bx, by, 2n), p4_lp_7(w, lo, hi, w, h, ax, ay, bx, by)))

def p4_lp_6(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p4_body_6(lo, hi, w, h, ax, ay, bx, m), p4_lp_6(m, lo, hi, w, h, ax, ay, bx))

def p4_same_6(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -bx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p4_body_6(lo, hi, w, h, ax, ay, bx, x) == p4_body_6(lo, hi, w, h, ax, ay, bx, m) : Bool}:
  %e : {p4_body_6(lo, hi, w, h, ax, ay, bx, x) == p4_body_6(lo, hi, w, h, ax, ay, bx, _) : Bool}
  {==}

def p4_use_6(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat, +x: Nat, +all: P.Yes(p4_lp_6(n, lo, hi, w, h, ax, ay, bx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p4_body_6(lo, hi, w, h, ax, ay, bx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p4_body_6(lo, hi, w, h, ax, ay, bx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p4_body_6(lo, hi, w, h, ax, ay, bx, x), p4_body_6(lo, hi, w, h, ax, ay, bx, m), pick(x, m, lt),
        P.and_l(p4_body_6(lo, hi, w, h, ax, ay, bx, m), p4_lp_6(m, lo, hi, w, h, ax, ay, bx), all),
        e => p4_same_6(lo, hi, w, h, ax, ay, bx, x, m, e),
        y => p4_use_6(m, lo, hi, w, h, ax, ay, bx, x, P.and_r(p4_body_6(lo, hi, w, h, ax, ay, bx, m), p4_lp_6(m, lo, hi, w, h, ax, ay, bx), all), y))

def p4_body_5(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +bx: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(bx, 2n), w), p4_lp_6(h, lo, hi, w, h, ax, ay, bx))

def p4_lp_5(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p4_body_5(lo, hi, w, h, ax, ay, m), p4_lp_5(m, lo, hi, w, h, ax, ay))

def p4_same_5(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p4_body_5(lo, hi, w, h, ax, ay, x) == p4_body_5(lo, hi, w, h, ax, ay, m) : Bool}:
  %e : {p4_body_5(lo, hi, w, h, ax, ay, x) == p4_body_5(lo, hi, w, h, ax, ay, _) : Bool}
  {==}

def p4_use_5(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +x: Nat, +all: P.Yes(p4_lp_5(n, lo, hi, w, h, ax, ay)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p4_body_5(lo, hi, w, h, ax, ay, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p4_body_5(lo, hi, w, h, ax, ay, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p4_body_5(lo, hi, w, h, ax, ay, x), p4_body_5(lo, hi, w, h, ax, ay, m), pick(x, m, lt),
        P.and_l(p4_body_5(lo, hi, w, h, ax, ay, m), p4_lp_5(m, lo, hi, w, h, ax, ay), all),
        e => p4_same_5(lo, hi, w, h, ax, ay, x, m, e),
        y => p4_use_5(m, lo, hi, w, h, ax, ay, x, P.and_r(p4_body_5(lo, hi, w, h, ax, ay, m), p4_lp_5(m, lo, hi, w, h, ax, ay), all), y))

def p4_body_4(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(ay, 2n), h), p4_lp_5(w, lo, hi, w, h, ax, ay))

# p4: P.roof and P.separate on the listed tiles, with their sizes written out.
def p4_roof(+ps: +List<Game.Tile>, +ax: P.Axis, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +ka: P.Yes(F.is_smelter(a)), +kb: P.Yes(F.is_smelter(b)), +kd: P.Yes(F.is_smelter(d)), +ke: P.Yes(F.is_smelter(e)),
    hi: P.Yes(P.roof([a, b, d, e], ax, P.high(ps, ax)))) ->
    P.Yes(p4_rt_1(Nat.add(P.low(ps, ax), P.span(ps, ax)), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), 2n, 2n, 2n, 2n)):
  %Equal.sym(Nat, Nat.add(P.low(ps, ax), P.span(ps, ax)), P.high(ps, ax), P.box_end(ps, ax)) :
    P.Yes(p4_rt_1(_, P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), 2n, 2n, 2n, 2n))
  %F.smelter_extent(a, ka) : P.Yes(p4_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), _, 2n, 2n, 2n))
  %F.smelter_extent(b, kb) : P.Yes(p4_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.extent(a), _, 2n, 2n))
  %F.smelter_extent(d, kd) : P.Yes(p4_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.extent(a), P.extent(b), _, 2n))
  %F.smelter_extent(e, ke) : P.Yes(p4_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.extent(a), P.extent(b), P.extent(d), _))
  hi

def p4_sep(+a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +ka: P.Yes(F.is_smelter(a)), +kb: P.Yes(F.is_smelter(b)), +kd: P.Yes(F.is_smelter(d)), +ke: P.Yes(F.is_smelter(e)),
    clear: P.Yes(P.separate([a, b, d, e]))) -> P.Yes(p4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), 2n, 2n, 2n, 2n)):
  %F.smelter_extent(a, ka) : P.Yes(p4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), _, 2n, 2n, 2n))
  %F.smelter_extent(b, kb) : P.Yes(p4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), P.extent(a), _, 2n, 2n))
  %F.smelter_extent(d, kd) : P.Yes(p4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), P.extent(a), P.extent(b), _, 2n))
  %F.smelter_extent(e, ke) : P.Yes(p4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), P.extent(a), P.extent(b), P.extent(d), _))
  clear

# f4: the mirrors of P.separate, P.roof and P.floor on the listed tiles.

def f4_apt_5_6(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(sx, sy, es, ox, oy, eo), True{})

def f4_apt_4_6(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(cx, cy, ec, ox, oy, eo), True{})

def f4_apt_4_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(cx, cy, ec, sx, sy, es), f4_apt_4_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_3_6(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ex, ey, ee, ox, oy, eo), True{})

def f4_apt_3_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ex, ey, ee, sx, sy, es), f4_apt_3_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_3_4(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ex, ey, ee, cx, cy, ec), f4_apt_3_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_2_6(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(dx, dy, ed, ox, oy, eo), True{})

def f4_apt_2_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(dx, dy, ed, sx, sy, es), f4_apt_2_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_2_4(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(dx, dy, ed, cx, cy, ec), f4_apt_2_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_2_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(dx, dy, ed, ex, ey, ee), f4_apt_2_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_1_6(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, ox, oy, eo), True{})

def f4_apt_1_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, sx, sy, es), f4_apt_1_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_1_4(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, cx, cy, ec), f4_apt_1_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_1_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, ex, ey, ee), f4_apt_1_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_1_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(bx, by, eb, dx, dy, ed), f4_apt_1_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_0_6(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, ox, oy, eo), True{})

def f4_apt_0_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, sx, sy, es), f4_apt_0_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_0_4(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, cx, cy, ec), f4_apt_0_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_0_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, ex, ey, ee), f4_apt_0_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_0_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, dx, dy, ed), f4_apt_0_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_apt_0_1(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(nov(ax, ay, ea, bx, by, eb), f4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_st_6(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(True{}, True{})

def f4_st_5(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(f4_apt_5_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo), f4_st_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_st_4(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(f4_apt_4_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo), f4_st_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_st_3(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(f4_apt_3_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo), f4_st_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_st_2(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(f4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo), f4_st_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_st_1(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_st_0(+ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +ea: Nat, +eb: Nat, +ed: Nat, +ee: Nat, +ec: Nat, +es: Nat, +eo: Nat) -> Bool:
  Bool.and(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, ea, eb, ed, ee, ec, es, eo))

def f4_rt_7(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat, +e7: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x7, e7), r), True{})

def f4_rt_6(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat, +e7: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x6, e6), r), f4_rt_7(r, x1, x2, x3, x4, x5, x6, x7, e1, e2, e3, e4, e5, e6, e7))

def f4_rt_5(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat, +e7: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x5, e5), r), f4_rt_6(r, x1, x2, x3, x4, x5, x6, x7, e1, e2, e3, e4, e5, e6, e7))

def f4_rt_4(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat, +e7: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x4, e4), r), f4_rt_5(r, x1, x2, x3, x4, x5, x6, x7, e1, e2, e3, e4, e5, e6, e7))

def f4_rt_3(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat, +e7: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x3, e3), r), f4_rt_4(r, x1, x2, x3, x4, x5, x6, x7, e1, e2, e3, e4, e5, e6, e7))

def f4_rt_2(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat, +e7: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x2, e2), r), f4_rt_3(r, x1, x2, x3, x4, x5, x6, x7, e1, e2, e3, e4, e5, e6, e7))

def f4_rt_1(+r: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat, +e5: Nat, +e6: Nat, +e7: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(x1, e1), r), f4_rt_2(r, x1, x2, x3, x4, x5, x6, x7, e1, e2, e3, e4, e5, e6, e7))

def f4_ft_7(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x7), True{})

def f4_ft_6(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x6), f4_ft_7(l, x1, x2, x3, x4, x5, x6, x7))

def f4_ft_5(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x5), f4_ft_6(l, x1, x2, x3, x4, x5, x6, x7))

def f4_ft_4(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x4), f4_ft_5(l, x1, x2, x3, x4, x5, x6, x7))

def f4_ft_3(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x3), f4_ft_4(l, x1, x2, x3, x4, x5, x6, x7))

def f4_ft_2(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x2), f4_ft_3(l, x1, x2, x3, x4, x5, x6, x7))

def f4_ft_1(+l: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat) -> Bool:
  Bool.and(Nat.is_le(l, x1), f4_ft_2(l, x1, x2, x3, x4, x5, x6, x7))

# f4: the loops. lp_i(n, ...) says the rest holds for every value below n.

def f4_body_16(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(ey, 2n), h), imp(nov(ax, ay, 2n, ex, ey, 2n), imp(nov(ex, ey, 2n, cx, cy, 1n), imp(nov(ex, ey, 2n, sx, sy, 1n), imp(nov(ex, ey, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), imp(feds(ex, ey, cx, cy, sx, sy, ox, oy), False{}))))))))

def f4_lp_16(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, m), f4_lp_16(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex))

def f4_same_16(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -sy: Nat, -ox: Nat, -oy: Nat, -bx: Nat, -by: Nat, -dx: Nat, -dy: Nat, -ex: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, x) == f4_body_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, m) : Bool}:
  %e : {f4_body_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, x) == f4_body_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, _) : Bool}
  {==}

def f4_use_16(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +x: Nat, +all: P.Yes(f4_lp_16(n, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, x), f4_body_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, m), pick(x, m, lt),
        P.and_l(f4_body_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, m), f4_lp_16(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex), all),
        e => f4_same_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, x, m, e),
        y => f4_use_16(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, x, P.and_r(f4_body_16(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, m), f4_lp_16(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex), all), y))

def f4_body_15(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(ex, 2n), w), f4_lp_16(h, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex))

def f4_lp_15(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, m), f4_lp_15(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy))

def f4_same_15(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -sy: Nat, -ox: Nat, -oy: Nat, -bx: Nat, -by: Nat, -dx: Nat, -dy: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, x) == f4_body_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, m) : Bool}:
  %e : {f4_body_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, x) == f4_body_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, _) : Bool}
  {==}

def f4_use_15(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +x: Nat, +all: P.Yes(f4_lp_15(n, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, x), f4_body_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, m), pick(x, m, lt),
        P.and_l(f4_body_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, m), f4_lp_15(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy), all),
        e => f4_same_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, x, m, e),
        y => f4_use_15(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, x, P.and_r(f4_body_15(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, m), f4_lp_15(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy), all), y))

def f4_body_14(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(dy, 2n), h), imp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(dx, dy, 2n, cx, cy, 1n), imp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, dx, dy, 2n), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), f4_lp_15(w, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy))))))))

def f4_lp_14(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat, +dx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, m), f4_lp_14(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx))

def f4_same_14(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -sy: Nat, -ox: Nat, -oy: Nat, -bx: Nat, -by: Nat, -dx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, x) == f4_body_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, m) : Bool}:
  %e : {f4_body_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, x) == f4_body_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, _) : Bool}
  {==}

def f4_use_14(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat, +dx: Nat, +x: Nat, +all: P.Yes(f4_lp_14(n, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, x), f4_body_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, m), pick(x, m, lt),
        P.and_l(f4_body_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, m), f4_lp_14(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx), all),
        e => f4_same_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, x, m, e),
        y => f4_use_14(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, x, P.and_r(f4_body_14(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, m), f4_lp_14(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx), all), y))

def f4_body_13(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat, +dx: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(dx, 2n), w), f4_lp_14(h, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx))

def f4_lp_13(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, m), f4_lp_13(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by))

def f4_same_13(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -sy: Nat, -ox: Nat, -oy: Nat, -bx: Nat, -by: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, x) == f4_body_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, m) : Bool}:
  %e : {f4_body_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, x) == f4_body_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, _) : Bool}
  {==}

def f4_use_13(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat, +x: Nat, +all: P.Yes(f4_lp_13(n, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, x), f4_body_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, m), pick(x, m, lt),
        P.and_l(f4_body_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, m), f4_lp_13(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by), all),
        e => f4_same_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, x, m, e),
        y => f4_use_13(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, x, P.and_r(f4_body_13(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, m), f4_lp_13(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by), all), y))

def f4_body_12(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +by: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(by, 2n), h), imp(nov(ax, ay, 2n, bx, by, 2n), imp(nov(bx, by, 2n, cx, cy, 1n), imp(nov(bx, by, 2n, sx, sy, 1n), imp(nov(bx, by, 2n, ox, oy, 1n), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), f4_lp_13(w, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by)))))))

def f4_lp_12(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, m), f4_lp_12(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx))

def f4_same_12(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -sy: Nat, -ox: Nat, -oy: Nat, -bx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, x) == f4_body_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, m) : Bool}:
  %e : {f4_body_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, x) == f4_body_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, _) : Bool}
  {==}

def f4_use_12(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat, +x: Nat, +all: P.Yes(f4_lp_12(n, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, x), f4_body_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, m), pick(x, m, lt),
        P.and_l(f4_body_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, m), f4_lp_12(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx), all),
        e => f4_same_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, x, m, e),
        y => f4_use_12(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, x, P.and_r(f4_body_12(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, m), f4_lp_12(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx), all), y))

def f4_body_11(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +bx: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(bx, 2n), w), f4_lp_12(h, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx))

def f4_lp_11(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, m), f4_lp_11(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy))

def f4_same_11(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -sy: Nat, -ox: Nat, -oy: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, x) == f4_body_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, m) : Bool}:
  %e : {f4_body_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, x) == f4_body_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, _) : Bool}
  {==}

def f4_use_11(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat, +x: Nat, +all: P.Yes(f4_lp_11(n, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, x), f4_body_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, m), pick(x, m, lt),
        P.and_l(f4_body_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, m), f4_lp_11(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy), all),
        e => f4_same_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, x, m, e),
        y => f4_use_11(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, x, P.and_r(f4_body_11(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy, m), f4_lp_11(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy), all), y))

def f4_body_10(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat) -> Bool:
  imp(edge4(0n, w, 0n, h, ox, oy), imp(nov(ax, ay, 2n, ox, oy, 1n), imp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), f4_lp_11(w, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, oy))))))

def f4_lp_10(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, m), f4_lp_10(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox))

def f4_same_10(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -sy: Nat, -ox: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, x) == f4_body_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, m) : Bool}:
  %e : {f4_body_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, x) == f4_body_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, _) : Bool}
  {==}

def f4_use_10(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +x: Nat, +all: P.Yes(f4_lp_10(n, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, x), f4_body_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, m), pick(x, m, lt),
        P.and_l(f4_body_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, m), f4_lp_10(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox), all),
        e => f4_same_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, x, m, e),
        y => f4_use_10(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, x, P.and_r(f4_body_10(lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox, m), f4_lp_10(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox), all), y))

def f4_body_9(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat) -> Bool:
  f4_lp_10(h, lo, hi, w, h, ax, ay, cx, cy, sx, sy, ox)

def f4_lp_9(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, m), f4_lp_9(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy))

def f4_same_9(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -sy: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, x) == f4_body_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, m) : Bool}:
  %e : {f4_body_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, x) == f4_body_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, _) : Bool}
  {==}

def f4_use_9(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +x: Nat, +all: P.Yes(f4_lp_9(n, lo, hi, w, h, ax, ay, cx, cy, sx, sy)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, x), f4_body_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, m), pick(x, m, lt),
        P.and_l(f4_body_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, m), f4_lp_9(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy), all),
        e => f4_same_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, x, m, e),
        y => f4_use_9(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy, x, P.and_r(f4_body_9(lo, hi, w, h, ax, ay, cx, cy, sx, sy, m), f4_lp_9(m, lo, hi, w, h, ax, ay, cx, cy, sx, sy), all), y))

def f4_body_8(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat) -> Bool:
  imp(edge4(0n, w, 0n, h, sx, sy), imp(nov(ax, ay, 2n, sx, sy, 1n), imp(nov(cx, cy, 1n, sx, sy, 1n), f4_lp_9(w, lo, hi, w, h, ax, ay, cx, cy, sx, sy))))

def f4_lp_8(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_8(lo, hi, w, h, ax, ay, cx, cy, sx, m), f4_lp_8(m, lo, hi, w, h, ax, ay, cx, cy, sx))

def f4_same_8(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -cx: Nat, -cy: Nat, -sx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_8(lo, hi, w, h, ax, ay, cx, cy, sx, x) == f4_body_8(lo, hi, w, h, ax, ay, cx, cy, sx, m) : Bool}:
  %e : {f4_body_8(lo, hi, w, h, ax, ay, cx, cy, sx, x) == f4_body_8(lo, hi, w, h, ax, ay, cx, cy, sx, _) : Bool}
  {==}

def f4_use_8(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +x: Nat, +all: P.Yes(f4_lp_8(n, lo, hi, w, h, ax, ay, cx, cy, sx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_8(lo, hi, w, h, ax, ay, cx, cy, sx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_8(lo, hi, w, h, ax, ay, cx, cy, sx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_8(lo, hi, w, h, ax, ay, cx, cy, sx, x), f4_body_8(lo, hi, w, h, ax, ay, cx, cy, sx, m), pick(x, m, lt),
        P.and_l(f4_body_8(lo, hi, w, h, ax, ay, cx, cy, sx, m), f4_lp_8(m, lo, hi, w, h, ax, ay, cx, cy, sx), all),
        e => f4_same_8(lo, hi, w, h, ax, ay, cx, cy, sx, x, m, e),
        y => f4_use_8(m, lo, hi, w, h, ax, ay, cx, cy, sx, x, P.and_r(f4_body_8(lo, hi, w, h, ax, ay, cx, cy, sx, m), f4_lp_8(m, lo, hi, w, h, ax, ay, cx, cy, sx), all), y))

def f4_body_7(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +sx: Nat) -> Bool:
  f4_lp_8(h, lo, hi, w, h, ax, ay, cx, cy, sx)

def f4_lp_7(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_7(lo, hi, w, h, ax, ay, cx, cy, m), f4_lp_7(m, lo, hi, w, h, ax, ay, cx, cy))

def f4_same_7(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -cx: Nat, -cy: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_7(lo, hi, w, h, ax, ay, cx, cy, x) == f4_body_7(lo, hi, w, h, ax, ay, cx, cy, m) : Bool}:
  %e : {f4_body_7(lo, hi, w, h, ax, ay, cx, cy, x) == f4_body_7(lo, hi, w, h, ax, ay, cx, cy, _) : Bool}
  {==}

def f4_use_7(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat, +x: Nat, +all: P.Yes(f4_lp_7(n, lo, hi, w, h, ax, ay, cx, cy)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_7(lo, hi, w, h, ax, ay, cx, cy, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_7(lo, hi, w, h, ax, ay, cx, cy, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_7(lo, hi, w, h, ax, ay, cx, cy, x), f4_body_7(lo, hi, w, h, ax, ay, cx, cy, m), pick(x, m, lt),
        P.and_l(f4_body_7(lo, hi, w, h, ax, ay, cx, cy, m), f4_lp_7(m, lo, hi, w, h, ax, ay, cx, cy), all),
        e => f4_same_7(lo, hi, w, h, ax, ay, cx, cy, x, m, e),
        y => f4_use_7(m, lo, hi, w, h, ax, ay, cx, cy, x, P.and_r(f4_body_7(lo, hi, w, h, ax, ay, cx, cy, m), f4_lp_7(m, lo, hi, w, h, ax, ay, cx, cy), all), y))

def f4_body_6(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +cy: Nat) -> Bool:
  imp(edge4(0n, w, 0n, h, cx, cy), imp(nov(ax, ay, 2n, cx, cy, 1n), f4_lp_7(w, lo, hi, w, h, ax, ay, cx, cy)))

def f4_lp_6(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_6(lo, hi, w, h, ax, ay, cx, m), f4_lp_6(m, lo, hi, w, h, ax, ay, cx))

def f4_same_6(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -cx: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_6(lo, hi, w, h, ax, ay, cx, x) == f4_body_6(lo, hi, w, h, ax, ay, cx, m) : Bool}:
  %e : {f4_body_6(lo, hi, w, h, ax, ay, cx, x) == f4_body_6(lo, hi, w, h, ax, ay, cx, _) : Bool}
  {==}

def f4_use_6(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat, +x: Nat, +all: P.Yes(f4_lp_6(n, lo, hi, w, h, ax, ay, cx)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_6(lo, hi, w, h, ax, ay, cx, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_6(lo, hi, w, h, ax, ay, cx, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_6(lo, hi, w, h, ax, ay, cx, x), f4_body_6(lo, hi, w, h, ax, ay, cx, m), pick(x, m, lt),
        P.and_l(f4_body_6(lo, hi, w, h, ax, ay, cx, m), f4_lp_6(m, lo, hi, w, h, ax, ay, cx), all),
        e => f4_same_6(lo, hi, w, h, ax, ay, cx, x, m, e),
        y => f4_use_6(m, lo, hi, w, h, ax, ay, cx, x, P.and_r(f4_body_6(lo, hi, w, h, ax, ay, cx, m), f4_lp_6(m, lo, hi, w, h, ax, ay, cx), all), y))

def f4_body_5(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +cx: Nat) -> Bool:
  f4_lp_6(h, lo, hi, w, h, ax, ay, cx)

def f4_lp_5(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f4_body_5(lo, hi, w, h, ax, ay, m), f4_lp_5(m, lo, hi, w, h, ax, ay))

def f4_same_5(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -ay: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f4_body_5(lo, hi, w, h, ax, ay, x) == f4_body_5(lo, hi, w, h, ax, ay, m) : Bool}:
  %e : {f4_body_5(lo, hi, w, h, ax, ay, x) == f4_body_5(lo, hi, w, h, ax, ay, _) : Bool}
  {==}

def f4_use_5(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +x: Nat, +all: P.Yes(f4_lp_5(n, lo, hi, w, h, ax, ay)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f4_body_5(lo, hi, w, h, ax, ay, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f4_body_5(lo, hi, w, h, ax, ay, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f4_body_5(lo, hi, w, h, ax, ay, x), f4_body_5(lo, hi, w, h, ax, ay, m), pick(x, m, lt),
        P.and_l(f4_body_5(lo, hi, w, h, ax, ay, m), f4_lp_5(m, lo, hi, w, h, ax, ay), all),
        e => f4_same_5(lo, hi, w, h, ax, ay, x, m, e),
        y => f4_use_5(m, lo, hi, w, h, ax, ay, x, P.and_r(f4_body_5(lo, hi, w, h, ax, ay, m), f4_lp_5(m, lo, hi, w, h, ax, ay), all), y))

def f4_body_4(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +ay: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(ay, 2n), h), f4_lp_5(w, lo, hi, w, h, ax, ay))

# f4: P.roof and P.separate on the listed tiles, with their sizes written out.
def f4_roof(+ps: +List<Game.Tile>, +ax: P.Axis, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile, +ka: P.Yes(F.is_smelter(a)), +kb: P.Yes(F.is_smelter(b)), +kd: P.Yes(F.is_smelter(d)), +ke: P.Yes(F.is_smelter(e)), +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    hi: P.Yes(P.roof([a, b, d, e, c, s, o], ax, P.high(ps, ax)))) ->
    P.Yes(f4_rt_1(Nat.add(P.low(ps, ax), P.span(ps, ax)), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), 2n, 2n, 2n, 2n, 1n, 1n, 1n)):
  %Equal.sym(Nat, Nat.add(P.low(ps, ax), P.span(ps, ax)), P.high(ps, ax), P.box_end(ps, ax)) :
    P.Yes(f4_rt_1(_, P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), 2n, 2n, 2n, 2n, 1n, 1n, 1n))
  %F.smelter_extent(a, ka) : P.Yes(f4_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), _, 2n, 2n, 2n, 1n, 1n, 1n))
  %F.smelter_extent(b, kb) : P.Yes(f4_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), P.extent(a), _, 2n, 2n, 1n, 1n, 1n))
  %F.smelter_extent(d, kd) : P.Yes(f4_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), P.extent(a), P.extent(b), _, 2n, 1n, 1n, 1n))
  %F.smelter_extent(e, ke) : P.Yes(f4_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), P.extent(a), P.extent(b), P.extent(d), _, 1n, 1n, 1n))
  %F.belt_extent(c, kc) : P.Yes(f4_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), P.extent(a), P.extent(b), P.extent(d), P.extent(e), _, 1n, 1n))
  %F.belt_extent(s, ks) : P.Yes(f4_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), P.extent(a), P.extent(b), P.extent(d), P.extent(e), P.extent(c), _, 1n))
  %F.belt_extent(o, ko) : P.Yes(f4_rt_1(P.high(ps, ax), P.pos(ax, a), P.pos(ax, b), P.pos(ax, d), P.pos(ax, e), P.pos(ax, c), P.pos(ax, s), P.pos(ax, o), P.extent(a), P.extent(b), P.extent(d), P.extent(e), P.extent(c), P.extent(s), _))
  hi

def f4_sep(+a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile, +ka: P.Yes(F.is_smelter(a)), +kb: P.Yes(F.is_smelter(b)), +kd: P.Yes(F.is_smelter(d)), +ke: P.Yes(F.is_smelter(e)), +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    clear: P.Yes(P.separate([a, b, d, e, c, s, o]))) -> P.Yes(f4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), 2n, 2n, 2n, 2n, 1n, 1n, 1n)):
  %F.smelter_extent(a, ka) : P.Yes(f4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), _, 2n, 2n, 2n, 1n, 1n, 1n))
  %F.smelter_extent(b, kb) : P.Yes(f4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.extent(a), _, 2n, 2n, 1n, 1n, 1n))
  %F.smelter_extent(d, kd) : P.Yes(f4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.extent(a), P.extent(b), _, 2n, 1n, 1n, 1n))
  %F.smelter_extent(e, ke) : P.Yes(f4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.extent(a), P.extent(b), P.extent(d), _, 1n, 1n, 1n))
  %F.belt_extent(c, kc) : P.Yes(f4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.extent(a), P.extent(b), P.extent(d), P.extent(e), _, 1n, 1n))
  %F.belt_extent(s, ks) : P.Yes(f4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.extent(a), P.extent(b), P.extent(d), P.extent(e), P.extent(c), _, 1n))
  %F.belt_extent(o, ko) : P.Yes(f4_st_0(P.pos(P.X{}, a), P.pos(P.Y{}, a), P.pos(P.X{}, b), P.pos(P.Y{}, b), P.pos(P.X{}, d), P.pos(P.Y{}, d), P.pos(P.X{}, e), P.pos(P.Y{}, e), P.pos(P.X{}, c), P.pos(P.Y{}, c), P.pos(P.X{}, s), P.pos(P.Y{}, s), P.pos(P.X{}, o), P.pos(P.Y{}, o), P.extent(a), P.extent(b), P.extent(d), P.extent(e), P.extent(c), P.extent(s), _))
  clear

# p4_21: the first four loop levels as a table. Each line with {==} is one run of the
# remaining loops in the kernel, for one box and one corner of the first smelter.
def p4_21_l_3_7_0_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 0n, _))
  {==}

def p4_21_l_3_7_0_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 0n, _))
  {==}

def p4_21_l_3_7_0_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 0n, _))
  {==}

def p4_21_l_3_7_0_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 0n, _))
  {==}

def p4_21_l_3_7_0_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 4n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 4n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 0n, _))
  {==}

def p4_21_l_3_7_0_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 5n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 5n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 0n, _))
  {==}

def p4_21_l_3_7_0_6(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 6n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 6n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 0n, _))
  {==}

def p4_21_l_3_7_1_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 1n, _))
  {==}

def p4_21_l_3_7_1_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 1n, _))
  {==}

def p4_21_l_3_7_1_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 1n, _))
  {==}

def p4_21_l_3_7_1_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 1n, _))
  {==}

def p4_21_l_3_7_1_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 4n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 4n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 1n, _))
  {==}

def p4_21_l_3_7_1_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 5n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 5n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 1n, _))
  {==}

def p4_21_l_3_7_1_6(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 3n : Nat}, eh: {h == 7n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 6n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 3n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 7n, eh) : P.Yes(p4_body_4(21n, 21n, 3n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, _, ay))
  %Equal.sym(Nat, ay, 6n, ey) : P.Yes(p4_body_4(21n, 21n, 3n, 7n, 1n, _))
  {==}

def p4_21_l_7_3_0_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 0n, _))
  {==}

def p4_21_l_7_3_0_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 0n, _))
  {==}

def p4_21_l_7_3_0_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 0n, _))
  {==}

def p4_21_l_7_3_1_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 1n, _))
  {==}

def p4_21_l_7_3_1_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 1n, _))
  {==}

def p4_21_l_7_3_1_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 1n, _))
  {==}

def p4_21_l_7_3_2_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 2n, _))
  {==}

def p4_21_l_7_3_2_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 2n, _))
  {==}

def p4_21_l_7_3_2_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 2n, _))
  {==}

def p4_21_l_7_3_3_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 3n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 3n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 3n, _))
  {==}

def p4_21_l_7_3_3_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 3n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 3n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 3n, _))
  {==}

def p4_21_l_7_3_3_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 3n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 3n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 3n, _))
  {==}

def p4_21_l_7_3_4_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 4n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 4n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 4n, _))
  {==}

def p4_21_l_7_3_4_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 4n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 4n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 4n, _))
  {==}

def p4_21_l_7_3_4_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 4n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 4n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 4n, _))
  {==}

def p4_21_l_7_3_5_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 5n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 5n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 5n, _))
  {==}

def p4_21_l_7_3_5_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 5n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 5n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 5n, _))
  {==}

def p4_21_l_7_3_5_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 7n : Nat}, eh: {h == 3n : Nat},
    ea: {ax == 5n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 7n, ew) : P.Yes(p4_body_4(21n, 21n, _, h, ax, ay))
  %Equal.sym(Nat, h, 3n, eh) : P.Yes(p4_body_4(21n, 21n, 7n, _, ax, ay))
  %Equal.sym(Nat, ax, 5n, ea) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(p4_body_4(21n, 21n, 7n, 3n, 5n, _))
  {==}

def p4_21_x_3_7_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 3n : Nat}, +eh: {h == 7n : Nat}, +ea: {ax == 0n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 6n, pick(ay, 6n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => p4_21_l_3_7_0_6(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 5n, pick(ay, 5n, lt),
    e => p4_21_l_3_7_0_5(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 4n, pick(ay, 4n, lt),
    e => p4_21_l_3_7_0_4(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 3n, pick(ay, 3n, lt),
    e => p4_21_l_3_7_0_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => p4_21_l_3_7_0_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => p4_21_l_3_7_0_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => p4_21_l_3_7_0_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(ay, lt)))))))))

def p4_21_x_3_7_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 3n : Nat}, +eh: {h == 7n : Nat}, +ea: {ax == 1n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 6n, pick(ay, 6n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => p4_21_l_3_7_1_6(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 5n, pick(ay, 5n, lt),
    e => p4_21_l_3_7_1_5(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 4n, pick(ay, 4n, lt),
    e => p4_21_l_3_7_1_4(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 3n, pick(ay, 3n, lt),
    e => p4_21_l_3_7_1_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => p4_21_l_3_7_1_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => p4_21_l_3_7_1_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => p4_21_l_3_7_1_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(ay, lt)))))))))

def p4_21_x_7_3_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 7n : Nat}, +eh: {h == 3n : Nat}, +ea: {ax == 0n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 2n, pick(ay, 2n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => p4_21_l_7_3_0_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => p4_21_l_7_3_0_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => p4_21_l_7_3_0_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(ay, lt)))))

def p4_21_x_7_3_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 7n : Nat}, +eh: {h == 3n : Nat}, +ea: {ax == 1n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 2n, pick(ay, 2n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => p4_21_l_7_3_1_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => p4_21_l_7_3_1_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => p4_21_l_7_3_1_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(ay, lt)))))

def p4_21_x_7_3_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 7n : Nat}, +eh: {h == 3n : Nat}, +ea: {ax == 2n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 2n, pick(ay, 2n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => p4_21_l_7_3_2_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => p4_21_l_7_3_2_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => p4_21_l_7_3_2_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(ay, lt)))))

def p4_21_x_7_3_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 7n : Nat}, +eh: {h == 3n : Nat}, +ea: {ax == 3n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 2n, pick(ay, 2n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => p4_21_l_7_3_3_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => p4_21_l_7_3_3_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => p4_21_l_7_3_3_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(ay, lt)))))

def p4_21_x_7_3_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 7n : Nat}, +eh: {h == 3n : Nat}, +ea: {ax == 4n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 2n, pick(ay, 2n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => p4_21_l_7_3_4_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => p4_21_l_7_3_4_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => p4_21_l_7_3_4_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(ay, lt)))))

def p4_21_x_7_3_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 7n : Nat}, +eh: {h == 3n : Nat}, +ea: {ax == 5n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 2n, pick(ay, 2n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => p4_21_l_7_3_5_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => p4_21_l_7_3_5_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => p4_21_l_7_3_5_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(ay, lt)))))

def p4_21_b_3_7(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 3n : Nat}, +eh: {h == 7n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), ax, 2n, pick(ax, 2n, (%ew : P.Yes(Nat.is_lt(ax, _))
      lt2(ax, w, rxa))),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(Nat.add(_, 2n), 3n))
       %ew : P.Yes(Nat.is_le(Nat.add(ax, 2n), _))
       rxa))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ax, 1n, pick(ax, 1n, lt),
    e => p4_21_x_3_7_1(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ax, 0n, pick(ax, 0n, lt),
    e => p4_21_x_3_7_0(w, h, ax, ay, rya, ew, eh, e),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(ax, lt)))))

def p4_21_b_7_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 7n : Nat}, +eh: {h == 3n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), ax, 6n, pick(ax, 6n, (%ew : P.Yes(Nat.is_lt(ax, _))
      lt2(ax, w, rxa))),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(Nat.add(_, 2n), 7n))
       %ew : P.Yes(Nat.is_le(Nat.add(ax, 2n), _))
       rxa))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ax, 5n, pick(ax, 5n, lt),
    e => p4_21_x_7_3_5(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ax, 4n, pick(ax, 4n, lt),
    e => p4_21_x_7_3_4(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ax, 3n, pick(ax, 3n, lt),
    e => p4_21_x_7_3_3(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ax, 2n, pick(ax, 2n, lt),
    e => p4_21_x_7_3_2(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ax, 1n, pick(ax, 1n, lt),
    e => p4_21_x_7_3_1(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), ax, 0n, pick(ax, 0n, lt),
    e => p4_21_x_7_3_0(w, h, ax, ay, rya, ew, eh, e),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(ax, lt)))))))))

def p4_21_w_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 2n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 10n, pick(h, 10n, div_bound(2n, h, 21n, 10n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 9n, pick(h, 9n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 8n, pick(h, 8n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 7n, pick(h, 7n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 6n, pick(h, 6n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 5n, pick(h, 5n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))))))))))

def p4_21_w_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 3n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 7n, pick(h, 7n, div_bound(3n, h, 21n, 7n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => p4_21_b_3_7(w, h, ax, ay, rxa, rya, ew, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 6n, pick(h, 6n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 5n, pick(h, 5n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))))))

def p4_21_w_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 4n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 5n, pick(h, 5n, div_bound(4n, h, 21n, 5n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))))

def p4_21_w_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 5n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 4n, pick(h, 4n, div_bound(5n, h, 21n, 4n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))))

def p4_21_w_6(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 6n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 3n, pick(h, 3n, div_bound(6n, h, 21n, 3n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))

def p4_21_w_7(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 7n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 3n, pick(h, 3n, div_bound(7n, h, 21n, 3n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => p4_21_b_7_3(w, h, ax, ay, rxa, rya, ew, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))

def p4_21_w_8(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 8n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(8n, h, 21n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def p4_21_w_9(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 9n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(9n, h, 21n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def p4_21_w_10(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 10n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(10n, h, 21n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def p4_21_w_11(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 11n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(11n, h, 21n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(11n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(11n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_21_w_12(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 12n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(12n, h, 21n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(12n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(12n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_21_w_13(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 13n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(13n, h, 21n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(13n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(13n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_21_w_14(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 14n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(14n, h, 21n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(14n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(14n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_21_w_15(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 15n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(15n, h, 21n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(15n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(15n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_21_w_16(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 16n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(16n, h, 21n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(16n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(16n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_21_w_17(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 17n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(17n, h, 21n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(17n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(17n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_21_w_18(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 18n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(18n, h, 21n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(18n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(18n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_21_w_19(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 19n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(19n, h, 21n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(19n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(19n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_21_w_20(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 20n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(20n, h, 21n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(20n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(20n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_21_w_21(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 21n : Nat}) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(21n, h, 21n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 21n))
       P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ay, h, rya)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(21n, Nat.mul(21n, _)))
       %ew : P.Yes(Nat.is_le(21n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_21_tab(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h))) ->
    P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)):
  branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 21n, pick(w, 21n, lt_succ(w, 21n, A.le_trans(w, Nat.mul(w, h), 21n, A.le_mul_r(w, h, pos2(ay, h, rya)),
      P.and_r(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n), mul)))),
    e => p4_21_w_21(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 20n, pick(w, 20n, lt),
    e => p4_21_w_20(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 19n, pick(w, 19n, lt),
    e => p4_21_w_19(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 18n, pick(w, 18n, lt),
    e => p4_21_w_18(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 17n, pick(w, 17n, lt),
    e => p4_21_w_17(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 16n, pick(w, 16n, lt),
    e => p4_21_w_16(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 15n, pick(w, 15n, lt),
    e => p4_21_w_15(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 14n, pick(w, 14n, lt),
    e => p4_21_w_14(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 13n, pick(w, 13n, lt),
    e => p4_21_w_13(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 12n, pick(w, 12n, lt),
    e => p4_21_w_12(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 11n, pick(w, 11n, lt),
    e => p4_21_w_11(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 10n, pick(w, 10n, lt),
    e => p4_21_w_10(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 9n, pick(w, 9n, lt),
    e => p4_21_w_9(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 8n, pick(w, 8n, lt),
    e => p4_21_w_8(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 7n, pick(w, 7n, lt),
    e => p4_21_w_7(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 6n, pick(w, 6n, lt),
    e => p4_21_w_6(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 5n, pick(w, 5n, lt),
    e => p4_21_w_5(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 4n, pick(w, 4n, lt),
    e => p4_21_w_4(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 3n, pick(w, 3n, lt),
    e => p4_21_w_3(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 2n, pick(w, 2n, lt),
    e => p4_21_w_2(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 1n, pick(w, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ax, w, rxa)))),
    lt => branch(p4_body_4(21n, 21n, w, h, ax, ay), w, 0n, pick(w, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ax, w, rxa)))),
    lt => Empty.absurd(P.Yes(p4_body_4(21n, 21n, w, h, ax, ay)), A.not_lt_zero(w, lt))))))))))))))))))))))))

# p4_21: no placement in a box at the origin passes every test of the loops.
def p4_21_finite(+w: Nat,
    +h: Nat,
    +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat,
    +rx: P.Yes(p4_rt_1(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n)),
    +ry: P.Yes(p4_rt_1(h, ay, by, dy, ey, 2n, 2n, 2n, 2n)),
    +sep: P.Yes(p4_st_0(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n)))) -> Empty:
  A.false_true(mp(nov(dx, dy, 2n, ex, ey, 2n), False{}, mp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), False{}), mp(nov(ax, ay, 2n, ex, ey, 2n), imp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), False{})), mp(Nat.is_le(Nat.add(ey, 2n), h), imp(nov(ax, ay, 2n, ex, ey, 2n), imp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), False{}))), p4_use_10(h, 21n, 21n, w, h, ax, ay, bx, by, dx, dy, ex, ey, mp(Nat.is_le(Nat.add(ex, 2n), w), p4_lp_10(h, 21n, 21n, w, h, ax, ay, bx, by, dx, dy, ex), p4_use_9(w, 21n, 21n, w, h, ax, ay, bx, by, dx, dy, ex, mp(nov(bx, by, 2n, dx, dy, 2n), p4_lp_9(w, 21n, 21n, w, h, ax, ay, bx, by, dx, dy), mp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), p4_lp_9(w, 21n, 21n, w, h, ax, ay, bx, by, dx, dy)), mp(Nat.is_le(Nat.add(dy, 2n), h), imp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), p4_lp_9(w, 21n, 21n, w, h, ax, ay, bx, by, dx, dy))), p4_use_8(h, 21n, 21n, w, h, ax, ay, bx, by, dx, dy, mp(Nat.is_le(Nat.add(dx, 2n), w), p4_lp_8(h, 21n, 21n, w, h, ax, ay, bx, by, dx), p4_use_7(w, 21n, 21n, w, h, ax, ay, bx, by, dx, mp(nov(ax, ay, 2n, bx, by, 2n), p4_lp_7(w, 21n, 21n, w, h, ax, ay, bx, by), mp(Nat.is_le(Nat.add(by, 2n), h), imp(nov(ax, ay, 2n, bx, by, 2n), p4_lp_7(w, 21n, 21n, w, h, ax, ay, bx, by)), p4_use_6(h, 21n, 21n, w, h, ax, ay, bx, by, mp(Nat.is_le(Nat.add(bx, 2n), w), p4_lp_6(h, 21n, 21n, w, h, ax, ay, bx), p4_use_5(w, 21n, 21n, w, h, ax, ay, bx, mp(Nat.is_le(Nat.add(ay, 2n), h), p4_lp_5(w, 21n, 21n, w, h, ax, ay), p4_21_tab(w, h, ax, ay, mul,
    P.and_l(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx),
    P.and_l(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry)),
    P.and_l(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry)),
    lt2(bx, w, P.and_l(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx)))),
    P.and_l(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx))),
    lt2(by, h, P.and_l(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry)))),
    P.and_l(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry))),
    P.and_l(nov(ax, ay, 2n, bx, by, 2n), p4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_l(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep))),
    lt2(dx, w, P.and_l(Nat.is_le(Nat.add(dx, 2n), w), p4_rt_4(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx))))),
    P.and_l(Nat.is_le(Nat.add(dx, 2n), w), p4_rt_4(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx)))),
    lt2(dy, h, P.and_l(Nat.is_le(Nat.add(dy, 2n), h), p4_rt_4(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry))))),
    P.and_l(Nat.is_le(Nat.add(dy, 2n), h), p4_rt_4(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry)))),
    P.and_l(nov(ax, ay, 2n, dx, dy, 2n), p4_apt_0_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), p4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_l(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep)))),
    P.and_l(nov(bx, by, 2n, dx, dy, 2n), p4_apt_1_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_l(p4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep)))),
    lt2(ex, w, P.and_l(Nat.is_le(Nat.add(ex, 2n), w), True{}, P.and_r(Nat.is_le(Nat.add(dx, 2n), w), p4_rt_4(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx)))))),
    P.and_l(Nat.is_le(Nat.add(ex, 2n), w), True{}, P.and_r(Nat.is_le(Nat.add(dx, 2n), w), p4_rt_4(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx))))),
    lt2(ey, h, P.and_l(Nat.is_le(Nat.add(ey, 2n), h), True{}, P.and_r(Nat.is_le(Nat.add(dy, 2n), h), p4_rt_4(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry)))))),
    P.and_l(Nat.is_le(Nat.add(ey, 2n), h), True{}, P.and_r(Nat.is_le(Nat.add(dy, 2n), h), p4_rt_4(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry))))),
    P.and_l(nov(ax, ay, 2n, ex, ey, 2n), True{}, P.and_r(nov(ax, ay, 2n, dx, dy, 2n), p4_apt_0_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), p4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_l(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep))))),
    P.and_l(nov(bx, by, 2n, ex, ey, 2n), True{}, P.and_r(nov(bx, by, 2n, dx, dy, 2n), p4_apt_1_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_l(p4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep))))),
    P.and_l(nov(dx, dy, 2n, ex, ey, 2n), True{}, P.and_l(p4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(p4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep))))))

# p4_21: the same in a box anywhere, by moving the box down and then left.
def p4_21_peel_y(+ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat, +ey: Nat,
    +w: Nat,
    +h: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat, +ex: Nat,
    +fly: P.Yes(p4_ft_1(ly, ay, by, dy, ey)),
    +ry: P.Yes(p4_rt_1(Nat.add(ly, h), ay, by, dy, ey, 2n, 2n, 2n, 2n)),
    +rx: P.Yes(p4_rt_1(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n)),
    +sep: P.Yes(p4_st_0(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n)))) -> Empty:
  match ly ay by dy ey:
    case 0n _ _ _ _:
      p4_21_finite(w, h, ax, ay, bx, by, dx, dy, ex, ey, rx, ry, sep, mul)
    case 1n++l 0n _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_2(1n+l, 0n, by, dy, ey), fly))
    case 1n++l 1n++ay1 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_3(1n+l, 1n+ay1, 0n, dy, ey), P.and_r(Nat.is_le(1n+l, 1n+ay1), p4_ft_2(1n+l, 1n+ay1, 0n, dy, ey), fly)))
    case 1n++l 1n++ay1 1n++by1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_4(1n+l, 1n+ay1, 1n+by1, 0n, ey), P.and_r(Nat.is_le(1n+l, 1n+by1), p4_ft_3(1n+l, 1n+ay1, 1n+by1, 0n, ey), P.and_r(Nat.is_le(1n+l, 1n+ay1), p4_ft_2(1n+l, 1n+ay1, 1n+by1, 0n, ey), fly))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+dy1), p4_ft_4(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+by1), p4_ft_3(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ay1), p4_ft_2(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n), fly)))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 1n++ey1:
      p4_21_peel_y(l, ay1, by1, dy1, ey1, w, h, ax, bx, dx, ex, fly, ry, rx, sep, mul)

def p4_21_peel_x(+lx: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat, +ex: Nat,
    +ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat, +ey: Nat,
    +w: Nat,
    +h: Nat,
    +flx: P.Yes(p4_ft_1(lx, ax, bx, dx, ex)),
    +rx: P.Yes(p4_rt_1(Nat.add(lx, w), ax, bx, dx, ex, 2n, 2n, 2n, 2n)),
    +fly: P.Yes(p4_ft_1(ly, ay, by, dy, ey)),
    +ry: P.Yes(p4_rt_1(Nat.add(ly, h), ay, by, dy, ey, 2n, 2n, 2n, 2n)),
    +sep: P.Yes(p4_st_0(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(21n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 21n)))) -> Empty:
  match lx ax bx dx ex:
    case 0n _ _ _ _:
      p4_21_peel_y(ly, ay, by, dy, ey, w, h, ax, bx, dx, ex, fly, ry, rx, sep, mul)
    case 1n++l 0n _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_2(1n+l, 0n, bx, dx, ex), flx))
    case 1n++l 1n++ax1 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_3(1n+l, 1n+ax1, 0n, dx, ex), P.and_r(Nat.is_le(1n+l, 1n+ax1), p4_ft_2(1n+l, 1n+ax1, 0n, dx, ex), flx)))
    case 1n++l 1n++ax1 1n++bx1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_4(1n+l, 1n+ax1, 1n+bx1, 0n, ex), P.and_r(Nat.is_le(1n+l, 1n+bx1), p4_ft_3(1n+l, 1n+ax1, 1n+bx1, 0n, ex), P.and_r(Nat.is_le(1n+l, 1n+ax1), p4_ft_2(1n+l, 1n+ax1, 1n+bx1, 0n, ex), flx))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+dx1), p4_ft_4(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+bx1), p4_ft_3(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ax1), p4_ft_2(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n), flx)))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 1n++ex1:
      p4_21_peel_x(l, ax1, bx1, dx1, ex1, ly, ay, by, dy, ey, w, h, flx, rx, fly, ry, sep, mul)

def p4_in_21(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +ra: P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))), +rb: P.Yes(Bool.and(F.is_smelter(b), inside(ps, b))), +rd: P.Yes(Bool.and(F.is_smelter(d), inside(ps, d))), +re: P.Yes(Bool.and(F.is_smelter(e), inside(ps, e))),
    distinct: P.Yes(P.separate([a, b, d, e])), +rng: P.Yes(Bool.and(Nat.is_le(21n, F.area(ps)), Nat.is_le(F.area(ps), 21n)))) -> Empty:
  p4_21_peel_x(P.low(ps, P.X{}), P.pos(P.X{}, a), P.pos(P.X{}, b), P.pos(P.X{}, d), P.pos(P.X{}, e), P.low(ps, P.Y{}), P.pos(P.Y{}, a), P.pos(P.Y{}, b), P.pos(P.Y{}, d), P.pos(P.Y{}, e), P.span(ps, P.X{}), P.span(ps, P.Y{}),
    floors_x([a, b, d, e], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{}))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{})), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), True{}), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), True{}, P.and_r(F.is_smelter(e), inside(ps, e), re),
      {==}))))),
    p4_roof(ps, P.X{}, a, b, d, e, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_smelter(e), inside(ps, e), re), roofs_x([a, b, d, e], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{}))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{})), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), True{}), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), True{}, P.and_r(F.is_smelter(e), inside(ps, e), re),
      {==})))))),
    floors_y([a, b, d, e], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{}))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{})), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), True{}), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), True{}, P.and_r(F.is_smelter(e), inside(ps, e), re),
      {==}))))),
    p4_roof(ps, P.Y{}, a, b, d, e, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_smelter(e), inside(ps, e), re), roofs_y([a, b, d, e], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{}))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{})), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), True{}), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), True{}, P.and_r(F.is_smelter(e), inside(ps, e), re),
      {==})))))),
    p4_sep(a, b, d, e, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_smelter(e), inside(ps, e), re), distinct),
    rng)

# 4 smelters that stand in a print do not fit into a box of 21 tiles.
def p4_no_21(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile,
    distinct: P.Yes(P.separate([a, b, d, e])),
    +placed: P.Yes(F.enough([a, b, d, e], F.Here{}, ps, 1n, ps)), +rng: P.Yes(Bool.and(Nat.is_le(21n, F.area(ps)), Nat.is_le(F.area(ps), 21n)))) -> Empty:
  p4_in_21(ps, a, b, d, e, run_inside(ps, a, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed)), run_inside(ps, b, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{})), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed))), run_inside(ps, d, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{})), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed)))), run_inside(ps, e, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}, P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{})), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed))))), distinct, rng)

# p4_23: the first four loop levels as a table. Each line with {==} is one run of the
# remaining loops in the kernel, for one box and one corner of the first smelter.
def p4_23_w_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 2n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 11n, pick(h, 11n, div_bound(2n, h, 23n, 11n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 10n, pick(h, 10n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 9n, pick(h, 9n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 8n, pick(h, 8n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 7n, pick(h, 7n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 6n, pick(h, 6n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 5n, pick(h, 5n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))))))))))

def p4_23_w_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 3n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 7n, pick(h, 7n, div_bound(3n, h, 23n, 7n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 6n, pick(h, 6n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 5n, pick(h, 5n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))))))

def p4_23_w_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 4n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 5n, pick(h, 5n, div_bound(4n, h, 23n, 5n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))))

def p4_23_w_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 5n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 4n, pick(h, 4n, div_bound(5n, h, 23n, 4n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))))

def p4_23_w_6(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 6n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 3n, pick(h, 3n, div_bound(6n, h, 23n, 3n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))

def p4_23_w_7(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 7n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 3n, pick(h, 3n, div_bound(7n, h, 23n, 3n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))

def p4_23_w_8(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 8n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(8n, h, 23n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def p4_23_w_9(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 9n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(9n, h, 23n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def p4_23_w_10(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 10n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(10n, h, 23n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def p4_23_w_11(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 11n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(11n, h, 23n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(11n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(11n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(11n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def p4_23_w_12(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 12n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(12n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(12n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(12n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_w_13(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 13n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(13n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(13n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(13n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_w_14(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 14n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(14n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(14n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(14n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_w_15(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 15n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(15n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(15n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(15n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_w_16(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 16n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(16n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(16n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(16n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_w_17(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 17n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(17n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(17n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(17n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_w_18(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 18n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(18n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(18n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(18n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_w_19(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 19n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(19n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(19n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(19n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_w_20(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 20n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(20n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(20n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(20n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_w_21(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 21n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(21n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(21n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(21n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_w_22(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 22n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(22n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(22n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(22n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_w_23(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 23n : Nat}) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(23n, h, 23n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 23n))
       P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)), {==})),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ay, h, rya)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(23n, Nat.mul(23n, _)))
       %ew : P.Yes(Nat.is_le(23n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def p4_23_tab(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h))) ->
    P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)):
  branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 23n, pick(w, 23n, lt_succ(w, 23n, A.le_trans(w, Nat.mul(w, h), 23n, A.le_mul_r(w, h, pos2(ay, h, rya)),
      P.and_r(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n), mul)))),
    e => p4_23_w_23(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 22n, pick(w, 22n, lt),
    e => p4_23_w_22(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 21n, pick(w, 21n, lt),
    e => p4_23_w_21(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 20n, pick(w, 20n, lt),
    e => p4_23_w_20(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 19n, pick(w, 19n, lt),
    e => p4_23_w_19(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 18n, pick(w, 18n, lt),
    e => p4_23_w_18(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 17n, pick(w, 17n, lt),
    e => p4_23_w_17(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 16n, pick(w, 16n, lt),
    e => p4_23_w_16(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 15n, pick(w, 15n, lt),
    e => p4_23_w_15(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 14n, pick(w, 14n, lt),
    e => p4_23_w_14(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 13n, pick(w, 13n, lt),
    e => p4_23_w_13(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 12n, pick(w, 12n, lt),
    e => p4_23_w_12(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 11n, pick(w, 11n, lt),
    e => p4_23_w_11(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 10n, pick(w, 10n, lt),
    e => p4_23_w_10(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 9n, pick(w, 9n, lt),
    e => p4_23_w_9(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 8n, pick(w, 8n, lt),
    e => p4_23_w_8(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 7n, pick(w, 7n, lt),
    e => p4_23_w_7(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 6n, pick(w, 6n, lt),
    e => p4_23_w_6(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 5n, pick(w, 5n, lt),
    e => p4_23_w_5(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 4n, pick(w, 4n, lt),
    e => p4_23_w_4(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 3n, pick(w, 3n, lt),
    e => p4_23_w_3(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 2n, pick(w, 2n, lt),
    e => p4_23_w_2(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 1n, pick(w, 1n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ax, w, rxa)))),
    lt => branch(p4_body_4(23n, 23n, w, h, ax, ay), w, 0n, pick(w, 0n, lt),
    e => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ax, w, rxa)))),
    lt => Empty.absurd(P.Yes(p4_body_4(23n, 23n, w, h, ax, ay)), A.not_lt_zero(w, lt))))))))))))))))))))))))))

# p4_23: no placement in a box at the origin passes every test of the loops.
def p4_23_finite(+w: Nat,
    +h: Nat,
    +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat,
    +rx: P.Yes(p4_rt_1(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n)),
    +ry: P.Yes(p4_rt_1(h, ay, by, dy, ey, 2n, 2n, 2n, 2n)),
    +sep: P.Yes(p4_st_0(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n)))) -> Empty:
  A.false_true(mp(nov(dx, dy, 2n, ex, ey, 2n), False{}, mp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), False{}), mp(nov(ax, ay, 2n, ex, ey, 2n), imp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), False{})), mp(Nat.is_le(Nat.add(ey, 2n), h), imp(nov(ax, ay, 2n, ex, ey, 2n), imp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), False{}))), p4_use_10(h, 23n, 23n, w, h, ax, ay, bx, by, dx, dy, ex, ey, mp(Nat.is_le(Nat.add(ex, 2n), w), p4_lp_10(h, 23n, 23n, w, h, ax, ay, bx, by, dx, dy, ex), p4_use_9(w, 23n, 23n, w, h, ax, ay, bx, by, dx, dy, ex, mp(nov(bx, by, 2n, dx, dy, 2n), p4_lp_9(w, 23n, 23n, w, h, ax, ay, bx, by, dx, dy), mp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), p4_lp_9(w, 23n, 23n, w, h, ax, ay, bx, by, dx, dy)), mp(Nat.is_le(Nat.add(dy, 2n), h), imp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), p4_lp_9(w, 23n, 23n, w, h, ax, ay, bx, by, dx, dy))), p4_use_8(h, 23n, 23n, w, h, ax, ay, bx, by, dx, dy, mp(Nat.is_le(Nat.add(dx, 2n), w), p4_lp_8(h, 23n, 23n, w, h, ax, ay, bx, by, dx), p4_use_7(w, 23n, 23n, w, h, ax, ay, bx, by, dx, mp(nov(ax, ay, 2n, bx, by, 2n), p4_lp_7(w, 23n, 23n, w, h, ax, ay, bx, by), mp(Nat.is_le(Nat.add(by, 2n), h), imp(nov(ax, ay, 2n, bx, by, 2n), p4_lp_7(w, 23n, 23n, w, h, ax, ay, bx, by)), p4_use_6(h, 23n, 23n, w, h, ax, ay, bx, by, mp(Nat.is_le(Nat.add(bx, 2n), w), p4_lp_6(h, 23n, 23n, w, h, ax, ay, bx), p4_use_5(w, 23n, 23n, w, h, ax, ay, bx, mp(Nat.is_le(Nat.add(ay, 2n), h), p4_lp_5(w, 23n, 23n, w, h, ax, ay), p4_23_tab(w, h, ax, ay, mul,
    P.and_l(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx),
    P.and_l(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry)),
    P.and_l(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry)),
    lt2(bx, w, P.and_l(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx)))),
    P.and_l(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx))),
    lt2(by, h, P.and_l(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry)))),
    P.and_l(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry))),
    P.and_l(nov(ax, ay, 2n, bx, by, 2n), p4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_l(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep))),
    lt2(dx, w, P.and_l(Nat.is_le(Nat.add(dx, 2n), w), p4_rt_4(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx))))),
    P.and_l(Nat.is_le(Nat.add(dx, 2n), w), p4_rt_4(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx)))),
    lt2(dy, h, P.and_l(Nat.is_le(Nat.add(dy, 2n), h), p4_rt_4(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry))))),
    P.and_l(Nat.is_le(Nat.add(dy, 2n), h), p4_rt_4(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry)))),
    P.and_l(nov(ax, ay, 2n, dx, dy, 2n), p4_apt_0_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), p4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_l(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep)))),
    P.and_l(nov(bx, by, 2n, dx, dy, 2n), p4_apt_1_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_l(p4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep)))),
    lt2(ex, w, P.and_l(Nat.is_le(Nat.add(ex, 2n), w), True{}, P.and_r(Nat.is_le(Nat.add(dx, 2n), w), p4_rt_4(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx)))))),
    P.and_l(Nat.is_le(Nat.add(ex, 2n), w), True{}, P.and_r(Nat.is_le(Nat.add(dx, 2n), w), p4_rt_4(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), p4_rt_3(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), p4_rt_2(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n), rx))))),
    lt2(ey, h, P.and_l(Nat.is_le(Nat.add(ey, 2n), h), True{}, P.and_r(Nat.is_le(Nat.add(dy, 2n), h), p4_rt_4(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry)))))),
    P.and_l(Nat.is_le(Nat.add(ey, 2n), h), True{}, P.and_r(Nat.is_le(Nat.add(dy, 2n), h), p4_rt_4(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), p4_rt_3(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), p4_rt_2(h, ay, by, dy, ey, 2n, 2n, 2n, 2n), ry))))),
    P.and_l(nov(ax, ay, 2n, ex, ey, 2n), True{}, P.and_r(nov(ax, ay, 2n, dx, dy, 2n), p4_apt_0_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), p4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_l(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep))))),
    P.and_l(nov(bx, by, 2n, ex, ey, 2n), True{}, P.and_r(nov(bx, by, 2n, dx, dy, 2n), p4_apt_1_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_l(p4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep))))),
    P.and_l(nov(dx, dy, 2n, ex, ey, 2n), True{}, P.and_l(p4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_3(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(p4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_2(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), P.and_r(p4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), p4_st_1(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n), sep))))))

# p4_23: the same in a box anywhere, by moving the box down and then left.
def p4_23_peel_y(+ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat, +ey: Nat,
    +w: Nat,
    +h: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat, +ex: Nat,
    +fly: P.Yes(p4_ft_1(ly, ay, by, dy, ey)),
    +ry: P.Yes(p4_rt_1(Nat.add(ly, h), ay, by, dy, ey, 2n, 2n, 2n, 2n)),
    +rx: P.Yes(p4_rt_1(w, ax, bx, dx, ex, 2n, 2n, 2n, 2n)),
    +sep: P.Yes(p4_st_0(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n)))) -> Empty:
  match ly ay by dy ey:
    case 0n _ _ _ _:
      p4_23_finite(w, h, ax, ay, bx, by, dx, dy, ex, ey, rx, ry, sep, mul)
    case 1n++l 0n _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_2(1n+l, 0n, by, dy, ey), fly))
    case 1n++l 1n++ay1 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_3(1n+l, 1n+ay1, 0n, dy, ey), P.and_r(Nat.is_le(1n+l, 1n+ay1), p4_ft_2(1n+l, 1n+ay1, 0n, dy, ey), fly)))
    case 1n++l 1n++ay1 1n++by1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_4(1n+l, 1n+ay1, 1n+by1, 0n, ey), P.and_r(Nat.is_le(1n+l, 1n+by1), p4_ft_3(1n+l, 1n+ay1, 1n+by1, 0n, ey), P.and_r(Nat.is_le(1n+l, 1n+ay1), p4_ft_2(1n+l, 1n+ay1, 1n+by1, 0n, ey), fly))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+dy1), p4_ft_4(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+by1), p4_ft_3(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ay1), p4_ft_2(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n), fly)))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 1n++ey1:
      p4_23_peel_y(l, ay1, by1, dy1, ey1, w, h, ax, bx, dx, ex, fly, ry, rx, sep, mul)

def p4_23_peel_x(+lx: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat, +ex: Nat,
    +ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat, +ey: Nat,
    +w: Nat,
    +h: Nat,
    +flx: P.Yes(p4_ft_1(lx, ax, bx, dx, ex)),
    +rx: P.Yes(p4_rt_1(Nat.add(lx, w), ax, bx, dx, ex, 2n, 2n, 2n, 2n)),
    +fly: P.Yes(p4_ft_1(ly, ay, by, dy, ey)),
    +ry: P.Yes(p4_rt_1(Nat.add(ly, h), ay, by, dy, ey, 2n, 2n, 2n, 2n)),
    +sep: P.Yes(p4_st_0(ax, ay, bx, by, dx, dy, ex, ey, 2n, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(23n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 23n)))) -> Empty:
  match lx ax bx dx ex:
    case 0n _ _ _ _:
      p4_23_peel_y(ly, ay, by, dy, ey, w, h, ax, bx, dx, ex, fly, ry, rx, sep, mul)
    case 1n++l 0n _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_2(1n+l, 0n, bx, dx, ex), flx))
    case 1n++l 1n++ax1 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_3(1n+l, 1n+ax1, 0n, dx, ex), P.and_r(Nat.is_le(1n+l, 1n+ax1), p4_ft_2(1n+l, 1n+ax1, 0n, dx, ex), flx)))
    case 1n++l 1n++ax1 1n++bx1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p4_ft_4(1n+l, 1n+ax1, 1n+bx1, 0n, ex), P.and_r(Nat.is_le(1n+l, 1n+bx1), p4_ft_3(1n+l, 1n+ax1, 1n+bx1, 0n, ex), P.and_r(Nat.is_le(1n+l, 1n+ax1), p4_ft_2(1n+l, 1n+ax1, 1n+bx1, 0n, ex), flx))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+dx1), p4_ft_4(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+bx1), p4_ft_3(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ax1), p4_ft_2(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n), flx)))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 1n++ex1:
      p4_23_peel_x(l, ax1, bx1, dx1, ex1, ly, ay, by, dy, ey, w, h, flx, rx, fly, ry, sep, mul)

def p4_in_23(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +ra: P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))), +rb: P.Yes(Bool.and(F.is_smelter(b), inside(ps, b))), +rd: P.Yes(Bool.and(F.is_smelter(d), inside(ps, d))), +re: P.Yes(Bool.and(F.is_smelter(e), inside(ps, e))),
    distinct: P.Yes(P.separate([a, b, d, e])), +rng: P.Yes(Bool.and(Nat.is_le(23n, F.area(ps)), Nat.is_le(F.area(ps), 23n)))) -> Empty:
  p4_23_peel_x(P.low(ps, P.X{}), P.pos(P.X{}, a), P.pos(P.X{}, b), P.pos(P.X{}, d), P.pos(P.X{}, e), P.low(ps, P.Y{}), P.pos(P.Y{}, a), P.pos(P.Y{}, b), P.pos(P.Y{}, d), P.pos(P.Y{}, e), P.span(ps, P.X{}), P.span(ps, P.Y{}),
    floors_x([a, b, d, e], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{}))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{})), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), True{}), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), True{}, P.and_r(F.is_smelter(e), inside(ps, e), re),
      {==}))))),
    p4_roof(ps, P.X{}, a, b, d, e, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_smelter(e), inside(ps, e), re), roofs_x([a, b, d, e], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{}))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{})), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), True{}), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), True{}, P.and_r(F.is_smelter(e), inside(ps, e), re),
      {==})))))),
    floors_y([a, b, d, e], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{}))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{})), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), True{}), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), True{}, P.and_r(F.is_smelter(e), inside(ps, e), re),
      {==}))))),
    p4_roof(ps, P.Y{}, a, b, d, e, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_smelter(e), inside(ps, e), re), roofs_y([a, b, d, e], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{}))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), True{})), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), True{}), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), True{}, P.and_r(F.is_smelter(e), inside(ps, e), re),
      {==})))))),
    p4_sep(a, b, d, e, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_smelter(e), inside(ps, e), re), distinct),
    rng)

# 4 smelters that stand in a print do not fit into a box of 23 tiles.
def p4_no_23(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile,
    distinct: P.Yes(P.separate([a, b, d, e])),
    +placed: P.Yes(F.enough([a, b, d, e], F.Here{}, ps, 1n, ps)), +rng: P.Yes(Bool.and(Nat.is_le(23n, F.area(ps)), Nat.is_le(F.area(ps), 23n)))) -> Empty:
  p4_in_23(ps, a, b, d, e, run_inside(ps, a, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed)), run_inside(ps, b, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{})), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed))), run_inside(ps, d, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{})), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed)))), run_inside(ps, e, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}, P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{})), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed))))), distinct, rng)

# The area of a print with four running smelters is not 23.
def four_not_twenty_three(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile,
    +distinct: P.Yes(P.separate([a, b, d, e])),
    +placed: P.Yes(F.enough([a, b, d, e], F.Here{}, ps, 1n, ps))) ->
    P.Yes(Bool.not(Nat.is_eq(F.area(ps), 23n))):
  P.not_i(Nat.is_eq(F.area(ps), 23n),
    q => p4_no_23(ps, a, b, d, e, distinct, placed, range_eq(F.area(ps), 23n, q)))

# f4_20: the first four loop levels as a table. Each line with {==} is one run of the
# remaining loops in the kernel, for one box and one corner of the first smelter.
def f4_20_l_2_10_0_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 10n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 10n, eh) : P.Yes(f4_body_4(20n, 20n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, 0n, _))
  {==}

def f4_20_l_2_10_0_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 10n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 10n, eh) : P.Yes(f4_body_4(20n, 20n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, 0n, _))
  {==}

def f4_20_l_2_10_0_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 10n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 10n, eh) : P.Yes(f4_body_4(20n, 20n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, 0n, _))
  {==}

def f4_20_l_2_10_0_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 10n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 10n, eh) : P.Yes(f4_body_4(20n, 20n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, 0n, _))
  {==}

def f4_20_l_2_10_0_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 10n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 4n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 10n, eh) : P.Yes(f4_body_4(20n, 20n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, _, ay))
  %Equal.sym(Nat, ay, 4n, ey) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, 0n, _))
  {==}

def f4_20_l_2_10_0_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 10n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 5n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 10n, eh) : P.Yes(f4_body_4(20n, 20n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, _, ay))
  %Equal.sym(Nat, ay, 5n, ey) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, 0n, _))
  {==}

def f4_20_l_2_10_0_6(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 10n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 6n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 10n, eh) : P.Yes(f4_body_4(20n, 20n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, _, ay))
  %Equal.sym(Nat, ay, 6n, ey) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, 0n, _))
  {==}

def f4_20_l_2_10_0_7(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 10n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 7n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 10n, eh) : P.Yes(f4_body_4(20n, 20n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, _, ay))
  %Equal.sym(Nat, ay, 7n, ey) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, 0n, _))
  {==}

def f4_20_l_2_10_0_8(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 10n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 8n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 10n, eh) : P.Yes(f4_body_4(20n, 20n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, _, ay))
  %Equal.sym(Nat, ay, 8n, ey) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, 0n, _))
  {==}

def f4_20_l_2_10_0_9(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 2n : Nat}, eh: {h == 10n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 9n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 2n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 10n, eh) : P.Yes(f4_body_4(20n, 20n, 2n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, _, ay))
  %Equal.sym(Nat, ay, 9n, ey) : P.Yes(f4_body_4(20n, 20n, 2n, 10n, 0n, _))
  {==}

def f4_20_l_4_5_0_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 0n, _))
  {==}

def f4_20_l_4_5_0_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 0n, _))
  {==}

def f4_20_l_4_5_0_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 0n, _))
  {==}

def f4_20_l_4_5_0_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 0n, _))
  {==}

def f4_20_l_4_5_0_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 4n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 4n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 0n, _))
  {==}

def f4_20_l_4_5_1_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 1n, _))
  {==}

def f4_20_l_4_5_1_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 1n, _))
  {==}

def f4_20_l_4_5_1_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 1n, _))
  {==}

def f4_20_l_4_5_1_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 1n, _))
  {==}

def f4_20_l_4_5_1_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 4n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 4n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 1n, _))
  {==}

def f4_20_l_4_5_2_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 2n, _))
  {==}

def f4_20_l_4_5_2_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 2n, _))
  {==}

def f4_20_l_4_5_2_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 2n, _))
  {==}

def f4_20_l_4_5_2_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 2n, _))
  {==}

def f4_20_l_4_5_2_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 4n : Nat}, eh: {h == 5n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 4n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 4n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 5n, eh) : P.Yes(f4_body_4(20n, 20n, 4n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, _, ay))
  %Equal.sym(Nat, ay, 4n, ey) : P.Yes(f4_body_4(20n, 20n, 4n, 5n, 2n, _))
  {==}

def f4_20_l_5_4_0_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 0n, _))
  {==}

def f4_20_l_5_4_0_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 0n, _))
  {==}

def f4_20_l_5_4_0_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 0n, _))
  {==}

def f4_20_l_5_4_0_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 0n, _))
  {==}

def f4_20_l_5_4_1_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 1n, _))
  {==}

def f4_20_l_5_4_1_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 1n, _))
  {==}

def f4_20_l_5_4_1_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 1n, _))
  {==}

def f4_20_l_5_4_1_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 1n, _))
  {==}

def f4_20_l_5_4_2_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 2n, _))
  {==}

def f4_20_l_5_4_2_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 2n, _))
  {==}

def f4_20_l_5_4_2_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 2n, _))
  {==}

def f4_20_l_5_4_2_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 2n, _))
  {==}

def f4_20_l_5_4_3_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 3n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 3n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 3n, _))
  {==}

def f4_20_l_5_4_3_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 3n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 3n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 3n, _))
  {==}

def f4_20_l_5_4_3_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 3n : Nat}, ey: {ay == 2n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 3n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 2n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 3n, _))
  {==}

def f4_20_l_5_4_3_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 5n : Nat}, eh: {h == 4n : Nat},
    ea: {ax == 3n : Nat}, ey: {ay == 3n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 5n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 4n, eh) : P.Yes(f4_body_4(20n, 20n, 5n, _, ax, ay))
  %Equal.sym(Nat, ax, 3n, ea) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, _, ay))
  %Equal.sym(Nat, ay, 3n, ey) : P.Yes(f4_body_4(20n, 20n, 5n, 4n, 3n, _))
  {==}

def f4_20_l_10_2_0_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 0n, _))
  {==}

def f4_20_l_10_2_0_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 0n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 0n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 0n, _))
  {==}

def f4_20_l_10_2_1_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 1n, _))
  {==}

def f4_20_l_10_2_1_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 1n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 1n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 1n, _))
  {==}

def f4_20_l_10_2_2_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 2n, _))
  {==}

def f4_20_l_10_2_2_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 2n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 2n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 2n, _))
  {==}

def f4_20_l_10_2_3_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 3n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 3n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 3n, _))
  {==}

def f4_20_l_10_2_3_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 3n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 3n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 3n, _))
  {==}

def f4_20_l_10_2_4_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 4n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 4n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 4n, _))
  {==}

def f4_20_l_10_2_4_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 4n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 4n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 4n, _))
  {==}

def f4_20_l_10_2_5_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 5n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 5n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 5n, _))
  {==}

def f4_20_l_10_2_5_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 5n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 5n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 5n, _))
  {==}

def f4_20_l_10_2_6_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 6n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 6n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 6n, _))
  {==}

def f4_20_l_10_2_6_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 6n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 6n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 6n, _))
  {==}

def f4_20_l_10_2_7_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 7n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 7n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 7n, _))
  {==}

def f4_20_l_10_2_7_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 7n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 7n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 7n, _))
  {==}

def f4_20_l_10_2_8_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 8n : Nat}, ey: {ay == 0n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 8n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 0n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 8n, _))
  {==}

def f4_20_l_10_2_8_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, ew: {w == 10n : Nat}, eh: {h == 2n : Nat},
    ea: {ax == 8n : Nat}, ey: {ay == 1n : Nat}) -> P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  %Equal.sym(Nat, w, 10n, ew) : P.Yes(f4_body_4(20n, 20n, _, h, ax, ay))
  %Equal.sym(Nat, h, 2n, eh) : P.Yes(f4_body_4(20n, 20n, 10n, _, ax, ay))
  %Equal.sym(Nat, ax, 8n, ea) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, _, ay))
  %Equal.sym(Nat, ay, 1n, ey) : P.Yes(f4_body_4(20n, 20n, 10n, 2n, 8n, _))
  {==}

def f4_20_x_2_10_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 2n : Nat}, +eh: {h == 10n : Nat}, +ea: {ax == 0n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 9n, pick(ay, 9n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_2_10_0_9(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 8n, pick(ay, 8n, lt),
    e => f4_20_l_2_10_0_8(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 7n, pick(ay, 7n, lt),
    e => f4_20_l_2_10_0_7(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 6n, pick(ay, 6n, lt),
    e => f4_20_l_2_10_0_6(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 5n, pick(ay, 5n, lt),
    e => f4_20_l_2_10_0_5(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 4n, pick(ay, 4n, lt),
    e => f4_20_l_2_10_0_4(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 3n, pick(ay, 3n, lt),
    e => f4_20_l_2_10_0_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f4_20_l_2_10_0_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f4_20_l_2_10_0_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_2_10_0_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))))))))))

def f4_20_x_4_5_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 4n : Nat}, +eh: {h == 5n : Nat}, +ea: {ax == 0n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 4n, pick(ay, 4n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_4_5_0_4(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 3n, pick(ay, 3n, lt),
    e => f4_20_l_4_5_0_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f4_20_l_4_5_0_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f4_20_l_4_5_0_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_4_5_0_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt)))))))

def f4_20_x_4_5_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 4n : Nat}, +eh: {h == 5n : Nat}, +ea: {ax == 1n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 4n, pick(ay, 4n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_4_5_1_4(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 3n, pick(ay, 3n, lt),
    e => f4_20_l_4_5_1_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f4_20_l_4_5_1_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f4_20_l_4_5_1_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_4_5_1_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt)))))))

def f4_20_x_4_5_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 4n : Nat}, +eh: {h == 5n : Nat}, +ea: {ax == 2n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 4n, pick(ay, 4n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_4_5_2_4(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 3n, pick(ay, 3n, lt),
    e => f4_20_l_4_5_2_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f4_20_l_4_5_2_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f4_20_l_4_5_2_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_4_5_2_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt)))))))

def f4_20_x_5_4_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 5n : Nat}, +eh: {h == 4n : Nat}, +ea: {ax == 0n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 3n, pick(ay, 3n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_5_4_0_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f4_20_l_5_4_0_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f4_20_l_5_4_0_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_5_4_0_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))))

def f4_20_x_5_4_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 5n : Nat}, +eh: {h == 4n : Nat}, +ea: {ax == 1n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 3n, pick(ay, 3n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_5_4_1_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f4_20_l_5_4_1_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f4_20_l_5_4_1_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_5_4_1_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))))

def f4_20_x_5_4_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 5n : Nat}, +eh: {h == 4n : Nat}, +ea: {ax == 2n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 3n, pick(ay, 3n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_5_4_2_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f4_20_l_5_4_2_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f4_20_l_5_4_2_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_5_4_2_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))))

def f4_20_x_5_4_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 5n : Nat}, +eh: {h == 4n : Nat}, +ea: {ax == 3n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 3n, pick(ay, 3n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_5_4_3_3(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 2n, pick(ay, 2n, lt),
    e => f4_20_l_5_4_3_2(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, lt),
    e => f4_20_l_5_4_3_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_5_4_3_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))))

def f4_20_x_10_2_0(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 10n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 0n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_10_2_0_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_10_2_0_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f4_20_x_10_2_1(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 10n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 1n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_10_2_1_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_10_2_1_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f4_20_x_10_2_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 10n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 2n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_10_2_2_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_10_2_2_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f4_20_x_10_2_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 10n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 3n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_10_2_3_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_10_2_3_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f4_20_x_10_2_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 10n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 4n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_10_2_4_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_10_2_4_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f4_20_x_10_2_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 10n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 5n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_10_2_5_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_10_2_5_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f4_20_x_10_2_6(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 10n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 6n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_10_2_6_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_10_2_6_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f4_20_x_10_2_7(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 10n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 7n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_10_2_7_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_10_2_7_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f4_20_x_10_2_8(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 10n : Nat}, +eh: {h == 2n : Nat}, +ea: {ax == 8n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 1n, pick(ay, 1n, (%eh : P.Yes(Nat.is_lt(ay, _))
      lt2(ay, h, rya))),
    e => f4_20_l_10_2_8_1(w, h, ax, ay, ew, eh, ea, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ay, 0n, pick(ay, 0n, lt),
    e => f4_20_l_10_2_8_0(w, h, ax, ay, ew, eh, ea, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ay, lt))))

def f4_20_b_2_10(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 2n : Nat}, +eh: {h == 10n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 1n, pick(ax, 1n, (%ew : P.Yes(Nat.is_lt(ax, _))
      lt2(ax, w, rxa))),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(Nat.add(_, 2n), 2n))
       %ew : P.Yes(Nat.is_le(Nat.add(ax, 2n), _))
       rxa))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 0n, pick(ax, 0n, lt),
    e => f4_20_x_2_10_0(w, h, ax, ay, rya, ew, eh, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ax, lt))))

def f4_20_b_4_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 4n : Nat}, +eh: {h == 5n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 3n, pick(ax, 3n, (%ew : P.Yes(Nat.is_lt(ax, _))
      lt2(ax, w, rxa))),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(Nat.add(_, 2n), 4n))
       %ew : P.Yes(Nat.is_le(Nat.add(ax, 2n), _))
       rxa))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 2n, pick(ax, 2n, lt),
    e => f4_20_x_4_5_2(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 1n, pick(ax, 1n, lt),
    e => f4_20_x_4_5_1(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 0n, pick(ax, 0n, lt),
    e => f4_20_x_4_5_0(w, h, ax, ay, rya, ew, eh, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ax, lt))))))

def f4_20_b_5_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 5n : Nat}, +eh: {h == 4n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 4n, pick(ax, 4n, (%ew : P.Yes(Nat.is_lt(ax, _))
      lt2(ax, w, rxa))),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(Nat.add(_, 2n), 5n))
       %ew : P.Yes(Nat.is_le(Nat.add(ax, 2n), _))
       rxa))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 3n, pick(ax, 3n, lt),
    e => f4_20_x_5_4_3(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 2n, pick(ax, 2n, lt),
    e => f4_20_x_5_4_2(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 1n, pick(ax, 1n, lt),
    e => f4_20_x_5_4_1(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 0n, pick(ax, 0n, lt),
    e => f4_20_x_5_4_0(w, h, ax, ay, rya, ew, eh, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ax, lt)))))))

def f4_20_b_10_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)),
    +ew: {w == 10n : Nat}, +eh: {h == 2n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 9n, pick(ax, 9n, (%ew : P.Yes(Nat.is_lt(ax, _))
      lt2(ax, w, rxa))),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(Nat.add(_, 2n), 10n))
       %ew : P.Yes(Nat.is_le(Nat.add(ax, 2n), _))
       rxa))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 8n, pick(ax, 8n, lt),
    e => f4_20_x_10_2_8(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 7n, pick(ax, 7n, lt),
    e => f4_20_x_10_2_7(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 6n, pick(ax, 6n, lt),
    e => f4_20_x_10_2_6(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 5n, pick(ax, 5n, lt),
    e => f4_20_x_10_2_5(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 4n, pick(ax, 4n, lt),
    e => f4_20_x_10_2_4(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 3n, pick(ax, 3n, lt),
    e => f4_20_x_10_2_3(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 2n, pick(ax, 2n, lt),
    e => f4_20_x_10_2_2(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 1n, pick(ax, 1n, lt),
    e => f4_20_x_10_2_1(w, h, ax, ay, rya, ew, eh, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), ax, 0n, pick(ax, 0n, lt),
    e => f4_20_x_10_2_0(w, h, ax, ay, rya, ew, eh, e),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(ax, lt))))))))))))

def f4_20_w_2(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 2n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 10n, pick(h, 10n, div_bound(2n, h, 20n, 10n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => f4_20_b_2_10(w, h, ax, ay, rxa, rya, ew, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 9n, pick(h, 9n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 8n, pick(h, 8n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 7n, pick(h, 7n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 6n, pick(h, 6n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 5n, pick(h, 5n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(2n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))))))))))

def f4_20_w_3(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 3n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 6n, pick(h, 6n, div_bound(3n, h, 20n, 6n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 5n, pick(h, 5n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(3n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))))))

def f4_20_w_4(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 4n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 5n, pick(h, 5n, div_bound(4n, h, 20n, 5n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => f4_20_b_4_5(w, h, ax, ay, rxa, rya, ew, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 4n, pick(h, 4n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(4n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))))

def f4_20_w_5(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 5n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 4n, pick(h, 4n, div_bound(5n, h, 20n, 4n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => f4_20_b_5_4(w, h, ax, ay, rxa, rya, ew, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 3n, pick(h, 3n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(5n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))))

def f4_20_w_6(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 6n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 3n, pick(h, 3n, div_bound(6n, h, 20n, 3n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 2n, pick(h, 2n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(6n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))))

def f4_20_w_7(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 7n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(7n, h, 20n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(7n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def f4_20_w_8(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 8n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(8n, h, 20n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(8n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def f4_20_w_9(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 9n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(9n, h, 20n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(9n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def f4_20_w_10(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 10n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 2n, pick(h, 2n, div_bound(10n, h, 20n, 2n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => f4_20_b_10_2(w, h, ax, ay, rxa, rya, ew, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(10n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt)))))

def f4_20_w_11(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 11n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(11n, h, 20n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(11n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(11n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f4_20_w_12(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 12n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(12n, h, 20n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(12n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(12n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f4_20_w_13(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 13n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(13n, h, 20n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(13n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(13n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f4_20_w_14(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 14n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(14n, h, 20n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(14n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(14n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f4_20_w_15(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 15n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(15n, h, 20n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(15n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(15n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f4_20_w_16(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 16n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(16n, h, 20n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(16n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(16n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f4_20_w_17(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 17n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(17n, h, 20n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(17n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(17n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f4_20_w_18(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 18n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(18n, h, 20n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(18n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(18n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f4_20_w_19(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 19n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(19n, h, 20n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(19n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(19n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f4_20_w_20(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h)), +ew: {w == 20n : Nat}) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 1n, pick(h, 1n, div_bound(20n, h, 20n, 1n,
      (%ew : P.Yes(Nat.is_le(Nat.mul(_, h), 20n))
       P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)), {==})),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ay, h, rya)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), h, 0n, pick(h, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(20n, Nat.mul(20n, _)))
       %ew : P.Yes(Nat.is_le(20n, Nat.mul(_, h)))
       P.and_l(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(h, lt))))

def f4_20_tab(+w: Nat, +h: Nat, +ax: Nat, +ay: Nat, +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n))),
    +rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w)), +rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h))) ->
    P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)):
  branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 20n, pick(w, 20n, lt_succ(w, 20n, A.le_trans(w, Nat.mul(w, h), 20n, A.le_mul_r(w, h, pos2(ay, h, rya)),
      P.and_r(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n), mul)))),
    e => f4_20_w_20(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 19n, pick(w, 19n, lt),
    e => f4_20_w_19(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 18n, pick(w, 18n, lt),
    e => f4_20_w_18(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 17n, pick(w, 17n, lt),
    e => f4_20_w_17(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 16n, pick(w, 16n, lt),
    e => f4_20_w_16(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 15n, pick(w, 15n, lt),
    e => f4_20_w_15(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 14n, pick(w, 14n, lt),
    e => f4_20_w_14(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 13n, pick(w, 13n, lt),
    e => f4_20_w_13(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 12n, pick(w, 12n, lt),
    e => f4_20_w_12(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 11n, pick(w, 11n, lt),
    e => f4_20_w_11(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 10n, pick(w, 10n, lt),
    e => f4_20_w_10(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 9n, pick(w, 9n, lt),
    e => f4_20_w_9(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 8n, pick(w, 8n, lt),
    e => f4_20_w_8(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 7n, pick(w, 7n, lt),
    e => f4_20_w_7(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 6n, pick(w, 6n, lt),
    e => f4_20_w_6(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 5n, pick(w, 5n, lt),
    e => f4_20_w_5(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 4n, pick(w, 4n, lt),
    e => f4_20_w_4(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 3n, pick(w, 3n, lt),
    e => f4_20_w_3(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 2n, pick(w, 2n, lt),
    e => f4_20_w_2(w, h, ax, ay, mul, rxa, rya, e),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 1n, pick(w, 1n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ax, w, rxa)))),
    lt => branch(f4_body_4(20n, 20n, w, h, ax, ay), w, 0n, pick(w, 0n, lt),
    e => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.false_true((%e : P.Yes(Nat.is_le(2n, _))
       two_le(ax, w, rxa)))),
    lt => Empty.absurd(P.Yes(f4_body_4(20n, 20n, w, h, ax, ay)), A.not_lt_zero(w, lt)))))))))))))))))))))))

# f4_20: no placement in a box at the origin passes every test of the loops.
def f4_20_finite(+w: Nat,
    +h: Nat,
    +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +ex: Nat, +ey: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat,
    +rx: P.Yes(f4_rt_1(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n)),
    +ry: P.Yes(f4_rt_1(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n)),
    +sep: P.Yes(f4_st_0(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n)),
    +egc: P.Yes(edge4(0n, w, 0n, h, cx, cy)),
    +egs: P.Yes(edge4(0n, w, 0n, h, sx, sy)),
    +ego: P.Yes(edge4(0n, w, 0n, h, ox, oy)),
    +fda: P.Yes(feds(ax, ay, cx, cy, sx, sy, ox, oy)),
    +fdb: P.Yes(feds(bx, by, cx, cy, sx, sy, ox, oy)),
    +fdd: P.Yes(feds(dx, dy, cx, cy, sx, sy, ox, oy)),
    +fde: P.Yes(feds(ex, ey, cx, cy, sx, sy, ox, oy)),
    +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n)))) -> Empty:
  A.false_true(mp(feds(ex, ey, cx, cy, sx, sy, ox, oy), False{}, mp(nov(dx, dy, 2n, ex, ey, 2n), imp(feds(ex, ey, cx, cy, sx, sy, ox, oy), False{}), mp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), imp(feds(ex, ey, cx, cy, sx, sy, ox, oy), False{})), mp(nov(ex, ey, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), imp(feds(ex, ey, cx, cy, sx, sy, ox, oy), False{}))), mp(nov(ex, ey, 2n, sx, sy, 1n), imp(nov(ex, ey, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), imp(feds(ex, ey, cx, cy, sx, sy, ox, oy), False{})))), mp(nov(ex, ey, 2n, cx, cy, 1n), imp(nov(ex, ey, 2n, sx, sy, 1n), imp(nov(ex, ey, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), imp(feds(ex, ey, cx, cy, sx, sy, ox, oy), False{}))))), mp(nov(ax, ay, 2n, ex, ey, 2n), imp(nov(ex, ey, 2n, cx, cy, 1n), imp(nov(ex, ey, 2n, sx, sy, 1n), imp(nov(ex, ey, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), imp(feds(ex, ey, cx, cy, sx, sy, ox, oy), False{})))))), mp(Nat.is_le(Nat.add(ey, 2n), h), imp(nov(ax, ay, 2n, ex, ey, 2n), imp(nov(ex, ey, 2n, cx, cy, 1n), imp(nov(ex, ey, 2n, sx, sy, 1n), imp(nov(ex, ey, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, ex, ey, 2n), imp(nov(dx, dy, 2n, ex, ey, 2n), imp(feds(ex, ey, cx, cy, sx, sy, ox, oy), False{}))))))), f4_use_16(h, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, ey, mp(Nat.is_le(Nat.add(ex, 2n), w), f4_lp_16(h, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex), f4_use_15(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, ex, mp(feds(dx, dy, cx, cy, sx, sy, ox, oy), f4_lp_15(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy), mp(nov(bx, by, 2n, dx, dy, 2n), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), f4_lp_15(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy)), mp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, dx, dy, 2n), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), f4_lp_15(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy))), mp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, dx, dy, 2n), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), f4_lp_15(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy)))), mp(nov(dx, dy, 2n, cx, cy, 1n), imp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, dx, dy, 2n), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), f4_lp_15(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy))))), mp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(dx, dy, 2n, cx, cy, 1n), imp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, dx, dy, 2n), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), f4_lp_15(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy)))))), mp(Nat.is_le(Nat.add(dy, 2n), h), imp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(dx, dy, 2n, cx, cy, 1n), imp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, dx, dy, 2n), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), f4_lp_15(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy))))))), f4_use_14(h, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, dy, mp(Nat.is_le(Nat.add(dx, 2n), w), f4_lp_14(h, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx), f4_use_13(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, dx, mp(feds(bx, by, cx, cy, sx, sy, ox, oy), f4_lp_13(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by), mp(nov(bx, by, 2n, ox, oy, 1n), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), f4_lp_13(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by)), mp(nov(bx, by, 2n, sx, sy, 1n), imp(nov(bx, by, 2n, ox, oy, 1n), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), f4_lp_13(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by))), mp(nov(bx, by, 2n, cx, cy, 1n), imp(nov(bx, by, 2n, sx, sy, 1n), imp(nov(bx, by, 2n, ox, oy, 1n), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), f4_lp_13(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by)))), mp(nov(ax, ay, 2n, bx, by, 2n), imp(nov(bx, by, 2n, cx, cy, 1n), imp(nov(bx, by, 2n, sx, sy, 1n), imp(nov(bx, by, 2n, ox, oy, 1n), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), f4_lp_13(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by))))), mp(Nat.is_le(Nat.add(by, 2n), h), imp(nov(ax, ay, 2n, bx, by, 2n), imp(nov(bx, by, 2n, cx, cy, 1n), imp(nov(bx, by, 2n, sx, sy, 1n), imp(nov(bx, by, 2n, ox, oy, 1n), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), f4_lp_13(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by)))))), f4_use_12(h, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, by, mp(Nat.is_le(Nat.add(bx, 2n), w), f4_lp_12(h, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx), f4_use_11(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, bx, mp(feds(ax, ay, cx, cy, sx, sy, ox, oy), f4_lp_11(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy), mp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), f4_lp_11(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy)), mp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), f4_lp_11(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy))), mp(nov(ax, ay, 2n, ox, oy, 1n), imp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), f4_lp_11(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy)))), mp(edge4(0n, w, 0n, h, ox, oy), imp(nov(ax, ay, 2n, ox, oy, 1n), imp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), f4_lp_11(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy))))), f4_use_10(h, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, oy, f4_use_9(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, ox, mp(nov(cx, cy, 1n, sx, sy, 1n), f4_lp_9(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy), mp(nov(ax, ay, 2n, sx, sy, 1n), imp(nov(cx, cy, 1n, sx, sy, 1n), f4_lp_9(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy)), mp(edge4(0n, w, 0n, h, sx, sy), imp(nov(ax, ay, 2n, sx, sy, 1n), imp(nov(cx, cy, 1n, sx, sy, 1n), f4_lp_9(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy))), f4_use_8(h, 20n, 20n, w, h, ax, ay, cx, cy, sx, sy, f4_use_7(w, 20n, 20n, w, h, ax, ay, cx, cy, sx, mp(nov(ax, ay, 2n, cx, cy, 1n), f4_lp_7(w, 20n, 20n, w, h, ax, ay, cx, cy), mp(edge4(0n, w, 0n, h, cx, cy), imp(nov(ax, ay, 2n, cx, cy, 1n), f4_lp_7(w, 20n, 20n, w, h, ax, ay, cx, cy)), f4_use_6(h, 20n, 20n, w, h, ax, ay, cx, cy, f4_use_5(w, 20n, 20n, w, h, ax, ay, cx, mp(Nat.is_le(Nat.add(ay, 2n), h), f4_lp_5(w, 20n, 20n, w, h, ax, ay), f4_20_tab(w, h, ax, ay, mul,
    P.and_l(Nat.is_le(Nat.add(ax, 2n), w), f4_rt_2(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), rx),
    P.and_l(Nat.is_le(Nat.add(ay, 2n), h), f4_rt_2(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), ry)),
    P.and_l(Nat.is_le(Nat.add(ay, 2n), h), f4_rt_2(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), ry)),
    lt1(cx, w, P.and_l(Nat.is_le(Nat.add(cx, 1n), w), f4_rt_6(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ex, 2n), w), f4_rt_5(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dx, 2n), w), f4_rt_4(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f4_rt_3(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f4_rt_2(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), rx))))))),
    lt1(cy, h, P.and_l(Nat.is_le(Nat.add(cy, 1n), h), f4_rt_6(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ey, 2n), h), f4_rt_5(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dy, 2n), h), f4_rt_4(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f4_rt_3(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f4_rt_2(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), ry))))))),
    egc),
    P.and_l(nov(ax, ay, 2n, cx, cy, 1n), f4_apt_0_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, ex, ey, 2n), f4_apt_0_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, dx, dy, 2n), f4_apt_0_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), f4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))),
    lt1(sx, w, P.and_l(Nat.is_le(Nat.add(sx, 1n), w), f4_rt_7(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(cx, 1n), w), f4_rt_6(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ex, 2n), w), f4_rt_5(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dx, 2n), w), f4_rt_4(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f4_rt_3(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f4_rt_2(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), rx)))))))),
    lt1(sy, h, P.and_l(Nat.is_le(Nat.add(sy, 1n), h), f4_rt_7(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(cy, 1n), h), f4_rt_6(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ey, 2n), h), f4_rt_5(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dy, 2n), h), f4_rt_4(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f4_rt_3(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f4_rt_2(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), ry)))))))),
    egs),
    P.and_l(nov(ax, ay, 2n, sx, sy, 1n), f4_apt_0_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, cx, cy, 1n), f4_apt_0_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, ex, ey, 2n), f4_apt_0_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, dx, dy, 2n), f4_apt_0_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), f4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep))))))),
    P.and_l(nov(cx, cy, 1n, sx, sy, 1n), f4_apt_4_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_4_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_3_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep))))))),
    lt1(ox, w, P.and_l(Nat.is_le(Nat.add(ox, 1n), w), True{}, P.and_r(Nat.is_le(Nat.add(sx, 1n), w), f4_rt_7(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(cx, 1n), w), f4_rt_6(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ex, 2n), w), f4_rt_5(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dx, 2n), w), f4_rt_4(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f4_rt_3(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f4_rt_2(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), rx))))))))),
    lt1(oy, h, P.and_l(Nat.is_le(Nat.add(oy, 1n), h), True{}, P.and_r(Nat.is_le(Nat.add(sy, 1n), h), f4_rt_7(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(cy, 1n), h), f4_rt_6(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ey, 2n), h), f4_rt_5(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dy, 2n), h), f4_rt_4(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f4_rt_3(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f4_rt_2(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), ry))))))))),
    ego),
    P.and_l(nov(ax, ay, 2n, ox, oy, 1n), True{}, P.and_r(nov(ax, ay, 2n, sx, sy, 1n), f4_apt_0_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, cx, cy, 1n), f4_apt_0_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, ex, ey, 2n), f4_apt_0_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, dx, dy, 2n), f4_apt_0_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), f4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))))),
    P.and_l(nov(cx, cy, 1n, ox, oy, 1n), True{}, P.and_r(nov(cx, cy, 1n, sx, sy, 1n), f4_apt_4_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_4_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_3_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))))),
    P.and_l(nov(sx, sy, 1n, ox, oy, 1n), True{}, P.and_l(f4_apt_5_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_4_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_3_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))))),
    fda),
    lt2(bx, w, P.and_l(Nat.is_le(Nat.add(bx, 2n), w), f4_rt_3(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f4_rt_2(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), rx)))),
    P.and_l(Nat.is_le(Nat.add(bx, 2n), w), f4_rt_3(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f4_rt_2(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), rx))),
    lt2(by, h, P.and_l(Nat.is_le(Nat.add(by, 2n), h), f4_rt_3(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f4_rt_2(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), ry)))),
    P.and_l(Nat.is_le(Nat.add(by, 2n), h), f4_rt_3(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f4_rt_2(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), ry))),
    P.and_l(nov(ax, ay, 2n, bx, by, 2n), f4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep))),
    P.and_l(nov(bx, by, 2n, cx, cy, 1n), f4_apt_1_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, ex, ey, 2n), f4_apt_1_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, dx, dy, 2n), f4_apt_1_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))),
    P.and_l(nov(bx, by, 2n, sx, sy, 1n), f4_apt_1_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, cx, cy, 1n), f4_apt_1_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, ex, ey, 2n), f4_apt_1_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, dx, dy, 2n), f4_apt_1_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep))))))),
    P.and_l(nov(bx, by, 2n, ox, oy, 1n), True{}, P.and_r(nov(bx, by, 2n, sx, sy, 1n), f4_apt_1_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, cx, cy, 1n), f4_apt_1_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, ex, ey, 2n), f4_apt_1_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, dx, dy, 2n), f4_apt_1_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))))),
    fdb),
    lt2(dx, w, P.and_l(Nat.is_le(Nat.add(dx, 2n), w), f4_rt_4(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f4_rt_3(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f4_rt_2(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), rx))))),
    P.and_l(Nat.is_le(Nat.add(dx, 2n), w), f4_rt_4(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f4_rt_3(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f4_rt_2(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), rx)))),
    lt2(dy, h, P.and_l(Nat.is_le(Nat.add(dy, 2n), h), f4_rt_4(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f4_rt_3(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f4_rt_2(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), ry))))),
    P.and_l(Nat.is_le(Nat.add(dy, 2n), h), f4_rt_4(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f4_rt_3(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f4_rt_2(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), ry)))),
    P.and_l(nov(ax, ay, 2n, dx, dy, 2n), f4_apt_0_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), f4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))),
    P.and_l(nov(dx, dy, 2n, cx, cy, 1n), f4_apt_2_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(dx, dy, 2n, ex, ey, 2n), f4_apt_2_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))),
    P.and_l(nov(dx, dy, 2n, sx, sy, 1n), f4_apt_2_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(dx, dy, 2n, cx, cy, 1n), f4_apt_2_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(dx, dy, 2n, ex, ey, 2n), f4_apt_2_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep))))))),
    P.and_l(nov(dx, dy, 2n, ox, oy, 1n), True{}, P.and_r(nov(dx, dy, 2n, sx, sy, 1n), f4_apt_2_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(dx, dy, 2n, cx, cy, 1n), f4_apt_2_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(dx, dy, 2n, ex, ey, 2n), f4_apt_2_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))))),
    P.and_l(nov(bx, by, 2n, dx, dy, 2n), f4_apt_1_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))),
    fdd),
    lt2(ex, w, P.and_l(Nat.is_le(Nat.add(ex, 2n), w), f4_rt_5(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dx, 2n), w), f4_rt_4(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f4_rt_3(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f4_rt_2(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), rx)))))),
    P.and_l(Nat.is_le(Nat.add(ex, 2n), w), f4_rt_5(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dx, 2n), w), f4_rt_4(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(bx, 2n), w), f4_rt_3(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ax, 2n), w), f4_rt_2(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n), rx))))),
    lt2(ey, h, P.and_l(Nat.is_le(Nat.add(ey, 2n), h), f4_rt_5(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dy, 2n), h), f4_rt_4(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f4_rt_3(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f4_rt_2(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), ry)))))),
    P.and_l(Nat.is_le(Nat.add(ey, 2n), h), f4_rt_5(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(dy, 2n), h), f4_rt_4(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(by, 2n), h), f4_rt_3(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(Nat.is_le(Nat.add(ay, 2n), h), f4_rt_2(h, ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), ry))))),
    P.and_l(nov(ax, ay, 2n, ex, ey, 2n), f4_apt_0_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, dx, dy, 2n), f4_apt_0_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ax, ay, 2n, bx, by, 2n), f4_apt_0_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep))))),
    P.and_l(nov(ex, ey, 2n, cx, cy, 1n), f4_apt_3_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_3_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))),
    P.and_l(nov(ex, ey, 2n, sx, sy, 1n), f4_apt_3_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ex, ey, 2n, cx, cy, 1n), f4_apt_3_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_3_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep))))))),
    P.and_l(nov(ex, ey, 2n, ox, oy, 1n), True{}, P.and_r(nov(ex, ey, 2n, sx, sy, 1n), f4_apt_3_6(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(ex, ey, 2n, cx, cy, 1n), f4_apt_3_5(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_3_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep)))))))),
    P.and_l(nov(bx, by, 2n, ex, ey, 2n), f4_apt_1_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(nov(bx, by, 2n, dx, dy, 2n), f4_apt_1_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep))))),
    P.and_l(nov(dx, dy, 2n, ex, ey, 2n), f4_apt_2_4(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_l(f4_apt_2_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_3(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_1_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_2(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), P.and_r(f4_apt_0_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), f4_st_1(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n), sep))))),
    fde))

# f4_20: the same in a box anywhere, by moving the box down and then left.
def f4_20_peel_y(+ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat, +ey: Nat, +cy: Nat, +sy: Nat, +oy: Nat,
    +w: Nat,
    +h: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat, +ex: Nat, +cx: Nat, +sx: Nat, +ox: Nat,
    +fly: P.Yes(f4_ft_1(ly, ay, by, dy, ey, cy, sy, oy)),
    +ry: P.Yes(f4_rt_1(Nat.add(ly, h), ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n)),
    +rx: P.Yes(f4_rt_1(w, ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n)),
    +sep: P.Yes(f4_st_0(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n)),
    +egc: P.Yes(edge4(0n, w, ly, h, cx, cy)),
    +egs: P.Yes(edge4(0n, w, ly, h, sx, sy)),
    +ego: P.Yes(edge4(0n, w, ly, h, ox, oy)),
    +fda: P.Yes(feds(ax, ay, cx, cy, sx, sy, ox, oy)),
    +fdb: P.Yes(feds(bx, by, cx, cy, sx, sy, ox, oy)),
    +fdd: P.Yes(feds(dx, dy, cx, cy, sx, sy, ox, oy)),
    +fde: P.Yes(feds(ex, ey, cx, cy, sx, sy, ox, oy)),
    +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n)))) -> Empty:
  match ly ay by dy ey cy sy oy:
    case 0n _ _ _ _ _ _ _:
      f4_20_finite(w, h, ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, rx, ry, sep, egc, egs, ego, fda, fdb, fdd, fde, mul)
    case 1n++l 0n _ _ _ _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_2(1n+l, 0n, by, dy, ey, cy, sy, oy), fly))
    case 1n++l 1n++ay1 0n _ _ _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_3(1n+l, 1n+ay1, 0n, dy, ey, cy, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+ay1), f4_ft_2(1n+l, 1n+ay1, 0n, dy, ey, cy, sy, oy), fly)))
    case 1n++l 1n++ay1 1n++by1 0n _ _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_4(1n+l, 1n+ay1, 1n+by1, 0n, ey, cy, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+by1), f4_ft_3(1n+l, 1n+ay1, 1n+by1, 0n, ey, cy, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+ay1), f4_ft_2(1n+l, 1n+ay1, 1n+by1, 0n, ey, cy, sy, oy), fly))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 0n _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_5(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n, cy, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+dy1), f4_ft_4(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n, cy, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+by1), f4_ft_3(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n, cy, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+ay1), f4_ft_2(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 0n, cy, sy, oy), fly)))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 1n++ey1 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_6(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 0n, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+ey1), f4_ft_5(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 0n, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+dy1), f4_ft_4(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 0n, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+by1), f4_ft_3(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 0n, sy, oy), P.and_r(Nat.is_le(1n+l, 1n+ay1), f4_ft_2(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 0n, sy, oy), fly))))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 1n++ey1 1n++cy1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_7(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 0n, oy), P.and_r(Nat.is_le(1n+l, 1n+cy1), f4_ft_6(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 0n, oy), P.and_r(Nat.is_le(1n+l, 1n+ey1), f4_ft_5(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 0n, oy), P.and_r(Nat.is_le(1n+l, 1n+dy1), f4_ft_4(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 0n, oy), P.and_r(Nat.is_le(1n+l, 1n+by1), f4_ft_3(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 0n, oy), P.and_r(Nat.is_le(1n+l, 1n+ay1), f4_ft_2(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 0n, oy), fly)))))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 1n++ey1 1n++cy1 1n++sy1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+sy1), f4_ft_7(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 1n+sy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+cy1), f4_ft_6(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 1n+sy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ey1), f4_ft_5(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 1n+sy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+dy1), f4_ft_4(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 1n+sy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+by1), f4_ft_3(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 1n+sy1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ay1), f4_ft_2(1n+l, 1n+ay1, 1n+by1, 1n+dy1, 1n+ey1, 1n+cy1, 1n+sy1, 0n), fly))))))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1 1n++ey1 1n++cy1 1n++sy1 1n++oy1:
      f4_20_peel_y(l, ay1, by1, dy1, ey1, cy1, sy1, oy1, w, h, ax, bx, dx, ex, cx, sx, ox, fly, ry, rx, sep, egc, egs, ego, fda, fdb, fdd, fde, mul)

def f4_20_peel_x(+lx: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat, +ex: Nat, +cx: Nat, +sx: Nat, +ox: Nat,
    +ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat, +ey: Nat, +cy: Nat, +sy: Nat, +oy: Nat,
    +w: Nat,
    +h: Nat,
    +flx: P.Yes(f4_ft_1(lx, ax, bx, dx, ex, cx, sx, ox)),
    +rx: P.Yes(f4_rt_1(Nat.add(lx, w), ax, bx, dx, ex, cx, sx, ox, 2n, 2n, 2n, 2n, 1n, 1n, 1n)),
    +fly: P.Yes(f4_ft_1(ly, ay, by, dy, ey, cy, sy, oy)),
    +ry: P.Yes(f4_rt_1(Nat.add(ly, h), ay, by, dy, ey, cy, sy, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n)),
    +sep: P.Yes(f4_st_0(ax, ay, bx, by, dx, dy, ex, ey, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 2n, 1n, 1n, 1n)),
    +egc: P.Yes(edge4(lx, w, ly, h, cx, cy)),
    +egs: P.Yes(edge4(lx, w, ly, h, sx, sy)),
    +ego: P.Yes(edge4(lx, w, ly, h, ox, oy)),
    +fda: P.Yes(feds(ax, ay, cx, cy, sx, sy, ox, oy)),
    +fdb: P.Yes(feds(bx, by, cx, cy, sx, sy, ox, oy)),
    +fdd: P.Yes(feds(dx, dy, cx, cy, sx, sy, ox, oy)),
    +fde: P.Yes(feds(ex, ey, cx, cy, sx, sy, ox, oy)),
    +mul: P.Yes(Bool.and(Nat.is_le(20n, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), 20n)))) -> Empty:
  match lx ax bx dx ex cx sx ox:
    case 0n _ _ _ _ _ _ _:
      f4_20_peel_y(ly, ay, by, dy, ey, cy, sy, oy, w, h, ax, bx, dx, ex, cx, sx, ox, fly, ry, rx, sep, egc, egs, ego, fda, fdb, fdd, fde, mul)
    case 1n++l 0n _ _ _ _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_2(1n+l, 0n, bx, dx, ex, cx, sx, ox), flx))
    case 1n++l 1n++ax1 0n _ _ _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_3(1n+l, 1n+ax1, 0n, dx, ex, cx, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+ax1), f4_ft_2(1n+l, 1n+ax1, 0n, dx, ex, cx, sx, ox), flx)))
    case 1n++l 1n++ax1 1n++bx1 0n _ _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_4(1n+l, 1n+ax1, 1n+bx1, 0n, ex, cx, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+bx1), f4_ft_3(1n+l, 1n+ax1, 1n+bx1, 0n, ex, cx, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+ax1), f4_ft_2(1n+l, 1n+ax1, 1n+bx1, 0n, ex, cx, sx, ox), flx))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 0n _ _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_5(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n, cx, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+dx1), f4_ft_4(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n, cx, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+bx1), f4_ft_3(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n, cx, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+ax1), f4_ft_2(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 0n, cx, sx, ox), flx)))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 1n++ex1 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_6(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 0n, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+ex1), f4_ft_5(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 0n, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+dx1), f4_ft_4(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 0n, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+bx1), f4_ft_3(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 0n, sx, ox), P.and_r(Nat.is_le(1n+l, 1n+ax1), f4_ft_2(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 0n, sx, ox), flx))))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 1n++ex1 1n++cx1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), f4_ft_7(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 0n, ox), P.and_r(Nat.is_le(1n+l, 1n+cx1), f4_ft_6(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 0n, ox), P.and_r(Nat.is_le(1n+l, 1n+ex1), f4_ft_5(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 0n, ox), P.and_r(Nat.is_le(1n+l, 1n+dx1), f4_ft_4(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 0n, ox), P.and_r(Nat.is_le(1n+l, 1n+bx1), f4_ft_3(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 0n, ox), P.and_r(Nat.is_le(1n+l, 1n+ax1), f4_ft_2(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 0n, ox), flx)))))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 1n++ex1 1n++cx1 1n++sx1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+sx1), f4_ft_7(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 1n+sx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+cx1), f4_ft_6(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 1n+sx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ex1), f4_ft_5(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 1n+sx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+dx1), f4_ft_4(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 1n+sx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+bx1), f4_ft_3(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 1n+sx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ax1), f4_ft_2(1n+l, 1n+ax1, 1n+bx1, 1n+dx1, 1n+ex1, 1n+cx1, 1n+sx1, 0n), flx))))))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1 1n++ex1 1n++cx1 1n++sx1 1n++ox1:
      f4_20_peel_x(l, ax1, bx1, dx1, ex1, cx1, sx1, ox1, ly, ay, by, dy, ey, cy, sy, oy, w, h, flx, rx, fly, ry, sep, egc, egs, ego, fda, fdb, fdd, fde, mul)

def f4_in(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d, e])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d, e], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d, e], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, e, c, s, o])),
    +edged: P.Yes(Bool.and(on_edge(ps, c), Bool.and(on_edge(ps, s), on_edge(ps, o)))),
    +routed: P.Yes(served([a, b, d, e], rs, ps, c, s, o)),
    +few3: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),
    +ra: P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))), +rb: P.Yes(Bool.and(F.is_smelter(b), inside(ps, b))), +rd: P.Yes(Bool.and(F.is_smelter(d), inside(ps, d))), +re: P.Yes(Bool.and(F.is_smelter(e), inside(ps, e))), +nc: P.Yes(inside(ps, c)), +ns: P.Yes(inside(ps, s)), +no: P.Yes(inside(ps, o)),
    +rng: P.Yes(Bool.and(Nat.is_le(20n, F.area(ps)), Nat.is_le(F.area(ps), 20n)))) -> Empty:
  f4_20_peel_x(P.low(ps, P.X{}), P.pos(P.X{}, a), P.pos(P.X{}, b), P.pos(P.X{}, d), P.pos(P.X{}, e), P.pos(P.X{}, c), P.pos(P.X{}, s), P.pos(P.X{}, o), P.low(ps, P.Y{}), P.pos(P.Y{}, a), P.pos(P.Y{}, b), P.pos(P.Y{}, d), P.pos(P.Y{}, e), P.pos(P.Y{}, c), P.pos(P.Y{}, s), P.pos(P.Y{}, o), P.span(ps, P.X{}), P.span(ps, P.Y{}),
    floors_x([a, b, d, e, c, s, o], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))))), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))), P.and_r(F.is_smelter(e), inside(ps, e), re),
      P.and_i(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})), nc,
      P.and_i(inside(ps, s), Bool.and(inside(ps, o), True{}), ns,
      P.and_i(inside(ps, o), True{}, no,
      {==})))))))),
    f4_roof(ps, P.X{}, a, b, d, e, c, s, o, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_smelter(e), inside(ps, e), re), P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), roofs_x([a, b, d, e, c, s, o], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))))), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))), P.and_r(F.is_smelter(e), inside(ps, e), re),
      P.and_i(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})), nc,
      P.and_i(inside(ps, s), Bool.and(inside(ps, o), True{}), ns,
      P.and_i(inside(ps, o), True{}, no,
      {==}))))))))),
    floors_y([a, b, d, e, c, s, o], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))))), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))), P.and_r(F.is_smelter(e), inside(ps, e), re),
      P.and_i(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})), nc,
      P.and_i(inside(ps, s), Bool.and(inside(ps, o), True{}), ns,
      P.and_i(inside(ps, o), True{}, no,
      {==})))))))),
    f4_roof(ps, P.Y{}, a, b, d, e, c, s, o, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_smelter(e), inside(ps, e), re), P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), roofs_y([a, b, d, e, c, s, o], ps, P.and_i(inside(ps, a), Bool.and(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))))), P.and_r(F.is_smelter(a), inside(ps, a), ra),
      P.and_i(inside(ps, b), Bool.and(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))))), P.and_r(F.is_smelter(b), inside(ps, b), rb),
      P.and_i(inside(ps, d), Bool.and(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})))), P.and_r(F.is_smelter(d), inside(ps, d), rd),
      P.and_i(inside(ps, e), Bool.and(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{}))), P.and_r(F.is_smelter(e), inside(ps, e), re),
      P.and_i(inside(ps, c), Bool.and(inside(ps, s), Bool.and(inside(ps, o), True{})), nc,
      P.and_i(inside(ps, s), Bool.and(inside(ps, o), True{}), ns,
      P.and_i(inside(ps, o), True{}, no,
      {==}))))))))),
    f4_sep(a, b, d, e, c, s, o, P.and_l(F.is_smelter(a), inside(ps, a), ra), P.and_l(F.is_smelter(b), inside(ps, b), rb), P.and_l(F.is_smelter(d), inside(ps, d), rd), P.and_l(F.is_smelter(e), inside(ps, e), re), P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), clear),
    P.and_l(on_edge(ps, c), Bool.and(on_edge(ps, s), on_edge(ps, o)), edged),
    P.and_l(on_edge(ps, s), on_edge(ps, o), P.and_r(on_edge(ps, c), Bool.and(on_edge(ps, s), on_edge(ps, o)), edged)),
    P.and_r(on_edge(ps, s), on_edge(ps, o), P.and_r(on_edge(ps, c), Bool.and(on_edge(ps, s), on_edge(ps, o)), edged)),
    feds_of(rs, ps, c, s, o, P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), apart_ports, ported, few3, a,
      P.and_l(served1(rs, ps, a, c, s, o), Bool.and(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), Bool.and(served1(rs, ps, e, c, s, o), True{}))), routed)),
    feds_of(rs, ps, c, s, o, P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), apart_ports, ported, few3, b,
      P.and_l(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), Bool.and(served1(rs, ps, e, c, s, o), True{})), P.and_r(served1(rs, ps, a, c, s, o), Bool.and(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), Bool.and(served1(rs, ps, e, c, s, o), True{}))), routed))),
    feds_of(rs, ps, c, s, o, P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), apart_ports, ported, few3, d,
      P.and_l(served1(rs, ps, d, c, s, o), Bool.and(served1(rs, ps, e, c, s, o), True{}), P.and_r(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), Bool.and(served1(rs, ps, e, c, s, o), True{})), P.and_r(served1(rs, ps, a, c, s, o), Bool.and(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), Bool.and(served1(rs, ps, e, c, s, o), True{}))), routed)))),
    feds_of(rs, ps, c, s, o, P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), apart_ports, ported, few3, e,
      P.and_l(served1(rs, ps, e, c, s, o), True{}, P.and_r(served1(rs, ps, d, c, s, o), Bool.and(served1(rs, ps, e, c, s, o), True{}), P.and_r(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), Bool.and(served1(rs, ps, e, c, s, o), True{})), P.and_r(served1(rs, ps, a, c, s, o), Bool.and(served1(rs, ps, b, c, s, o), Bool.and(served1(rs, ps, d, c, s, o), Bool.and(served1(rs, ps, e, c, s, o), True{}))), routed))))),
    rng)

def f4_few(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d, e])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d, e], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d, e], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, e, c, s, o])),
    +edged: P.Yes(Bool.and(on_edge(ps, c), Bool.and(on_edge(ps, s), on_edge(ps, o)))),
    +routed: P.Yes(served([a, b, d, e], rs, ps, c, s, o)),
    +few3: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)), +rng: P.Yes(Bool.and(Nat.is_le(20n, F.area(ps)), Nat.is_le(F.area(ps), 20n)))) -> Empty:
  f4_in(ps, a, b, d, e, c, s, o, rs, apart, distinct, apart_ports, placed, ported, lit, limited, grid, belts, clear, edged, routed, few3,
    run_inside(ps, a, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed)), run_inside(ps, b, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{})), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed))), run_inside(ps, d, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{})), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed)))), run_inside(ps, e, P.and_l(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}, P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{})), P.and_r(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, b)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, d)), Bool.and(Nat.is_le(1n, F.across(ps, F.Here{}, ps, e)), True{}))), placed))))),
    port_inside(ps, c, P.and_l(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts), P.and_l(Nat.is_le(1n, F.across(ps, F.Port{}, ps, c)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, s)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{})), ported)), port_inside(ps, s, P.and_l(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_l(Nat.is_le(1n, F.across(ps, F.Port{}, ps, s)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Port{}, ps, c)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, s)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{})), ported))), port_inside(ps, o, P.and_r(F.is_belt(s), F.is_belt(o), P.and_r(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)), belts)), P.and_l(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{}, P.and_r(Nat.is_le(1n, F.across(ps, F.Port{}, ps, s)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{}), P.and_r(Nat.is_le(1n, F.across(ps, F.Port{}, ps, c)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, s)), Bool.and(Nat.is_le(1n, F.across(ps, F.Port{}, ps, o)), True{})), ported)))),
    rng)

# 4 smelters, three ports and routes between them do not fit into 20 tiles.
def f4_no(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d, e])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d, e], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d, e], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, e, c, s, o])),
    +edged: P.Yes(Bool.and(on_edge(ps, c), Bool.and(on_edge(ps, s), on_edge(ps, o)))),
    routed: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)) ->
      P.Yes(served([a, b, d, e], rs, ps, c, s, o)),
    +le: P.Yes(Nat.is_le(F.area(ps), 20n))) -> Empty:
  f4_few(ps, a, b, d, e, c, s, o, rs, apart, distinct, apart_ports, placed, ported, lit, limited, grid, belts, clear, edged,
    routed((%A.add_comm(F.sum(ps, F.Belts{}, ps), 1n) : P.Yes(Nat.is_le(_, 4n))
     few(ps, 4n, apart,
       (%A.mul_one(F.number([a, b, d, e])) : {Nat.is_le(_, F.caps(ps, F.Here{}, ps)) == True{} : Bool}
        F.tallied([a, b, d, e], F.Here{}, ps, 1n, ps, distinct, placed)),
       F.poles_ge(F.number([a, b, d, e]), F.caps(ps, F.Power{}, ps), F.sum(ps, F.Spare{}, ps),
         F.sum(ps, F.Nodes{}, ps),
         (%A.mul_one(F.number([a, b, d, e])) : {Nat.is_le(_, F.caps(ps, F.Power{}, ps)) == True{} : Bool}
          F.tallied([a, b, d, e], F.Power{}, ps, 1n, ps, distinct, lit)),
         grid, F.power_sum(ps, ps, limited)),
       le))),
    (%A.add_comm(F.sum(ps, F.Belts{}, ps), 1n) : P.Yes(Nat.is_le(_, 4n))
     few(ps, 4n, apart,
       (%A.mul_one(F.number([a, b, d, e])) : {Nat.is_le(_, F.caps(ps, F.Here{}, ps)) == True{} : Bool}
        F.tallied([a, b, d, e], F.Here{}, ps, 1n, ps, distinct, placed)),
       F.poles_ge(F.number([a, b, d, e]), F.caps(ps, F.Power{}, ps), F.sum(ps, F.Spare{}, ps),
         F.sum(ps, F.Nodes{}, ps),
         (%A.mul_one(F.number([a, b, d, e])) : {Nat.is_le(_, F.caps(ps, F.Power{}, ps)) == True{} : Bool}
          F.tallied([a, b, d, e], F.Power{}, ps, 1n, ps, distinct, lit)),
         grid, F.power_sum(ps, ps, limited)),
       le)),
    P.and_i(Nat.is_le(20n, F.area(ps)), Nat.is_le(F.area(ps), 20n),
      F.floor_ports(ps, [a, b, d, e], [c, s, o], apart, distinct, apart_ports, placed, ported, lit,
        limited, grid),
      le))

def four_split(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d, e])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d, e], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d, e], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, e, c, s, o])),
    +edged: P.Yes(Bool.and(on_edge(ps, c), Bool.and(on_edge(ps, s), on_edge(ps, o)))),
    routed: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)) ->
      P.Yes(served([a, b, d, e], rs, ps, c, s, o)),
    le: P.Yes(Nat.is_le(F.area(ps), 21n)),
    dec: P.Yes(Nat.is_le(F.area(ps), 20n)) | P.Yes(Bool.not(Nat.is_le(F.area(ps), 20n)))) -> Empty:
  match dec:
    case Inl{+y}:
      f4_no(ps, a, b, d, e, c, s, o, rs, apart, distinct, apart_ports, placed, ported, lit, limited, grid, belts, clear, edged, routed, y)
    case Inr{n}:
      p4_no_21(ps, a, b, d, e, distinct, placed,
        P.and_i(Nat.is_le(21n, F.area(ps)), Nat.is_le(F.area(ps), 21n),
          above(20n, F.area(ps), n), le))

def four_small(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d, e])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d, e], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d, e], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, e, c, s, o])),
    +edged: P.Yes(Bool.and(on_edge(ps, c), Bool.and(on_edge(ps, s), on_edge(ps, o)))),
    routed: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)) ->
      P.Yes(served([a, b, d, e], rs, ps, c, s, o)),
    le: P.Yes(Nat.is_le(F.area(ps), 21n))) -> Empty:
  four_split(ps, a, b, d, e, c, s, o, rs, apart, distinct, apart_ports, placed, ported, lit, limited, grid, belts, clear, edged, routed, le, P.decide(Nat.is_le(F.area(ps), 20n)))

# A print with four running smelters has an area of at least 22.
def four_need_twenty_two(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +e: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +rs: +List<+List<At>>,
    +apart: P.Yes(P.separate(ps)),
    +distinct: P.Yes(P.separate([a, b, d, e])),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +placed: P.Yes(F.enough([a, b, d, e], F.Here{}, ps, 1n, ps)),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +lit: P.Yes(F.enough([a, b, d, e], F.Power{}, ps, 1n, ps)),
    +limited: P.Yes(F.capped(ps)),
    +grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps))),
    +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
    +clear: P.Yes(P.separate([a, b, d, e, c, s, o])),
    +edged: P.Yes(Bool.and(on_edge(ps, c), Bool.and(on_edge(ps, s), on_edge(ps, o)))),
    routed: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)) ->
      P.Yes(served([a, b, d, e], rs, ps, c, s, o))) ->
    P.Yes(Nat.is_le(22n, F.area(ps))):
  settle(Nat.is_le(22n, F.area(ps)), P.decide(Nat.is_le(22n, F.area(ps))),
    n => four_small(ps, a, b, d, e, c, s, o, rs, apart, distinct, apart_ports, placed, ported, lit, limited, grid, belts, clear, edged, routed, below(21n, F.area(ps), n)))
