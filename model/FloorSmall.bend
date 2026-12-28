# Small prints: no box of 16 or 17 tiles holds a print with three running
# smelters, so 18 is least (three_need_eighteen at the end of the file).
#
# The proof reduces the claim to corner coordinates in a box at the origin and
# lets the kernel run loops over every placement of the smelters and the three
# ports. This file is put together by explore/fable-floor/small/build.sh: the
# lemmas up to `spot_port` are written by hand, the rest by the scripts there
# (p3: three smelters alone, f3: three smelters and the ports).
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

def p3_lp_4(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p3_body_4(lo, hi, w, h, ax, m), p3_lp_4(m, lo, hi, w, h, ax))

def p3_same_4(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p3_body_4(lo, hi, w, h, ax, x) == p3_body_4(lo, hi, w, h, ax, m) : Bool}:
  %e : {p3_body_4(lo, hi, w, h, ax, x) == p3_body_4(lo, hi, w, h, ax, _) : Bool}
  {==}

def p3_use_4(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +x: Nat, +all: P.Yes(p3_lp_4(n, lo, hi, w, h, ax)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p3_body_4(lo, hi, w, h, ax, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p3_body_4(lo, hi, w, h, ax, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p3_body_4(lo, hi, w, h, ax, x), p3_body_4(lo, hi, w, h, ax, m), pick(x, m, lt),
        P.and_l(p3_body_4(lo, hi, w, h, ax, m), p3_lp_4(m, lo, hi, w, h, ax), all),
        e => p3_same_4(lo, hi, w, h, ax, x, m, e),
        y => p3_use_4(m, lo, hi, w, h, ax, x, P.and_r(p3_body_4(lo, hi, w, h, ax, m), p3_lp_4(m, lo, hi, w, h, ax), all), y))

def p3_body_3(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(ax, 2n), w), p3_lp_4(h, lo, hi, w, h, ax))

def p3_lp_3(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p3_body_3(lo, hi, w, h, m), p3_lp_3(m, lo, hi, w, h))

def p3_same_3(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p3_body_3(lo, hi, w, h, x) == p3_body_3(lo, hi, w, h, m) : Bool}:
  %e : {p3_body_3(lo, hi, w, h, x) == p3_body_3(lo, hi, w, h, _) : Bool}
  {==}

def p3_use_3(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +x: Nat, +all: P.Yes(p3_lp_3(n, lo, hi, w, h)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p3_body_3(lo, hi, w, h, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p3_body_3(lo, hi, w, h, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p3_body_3(lo, hi, w, h, x), p3_body_3(lo, hi, w, h, m), pick(x, m, lt),
        P.and_l(p3_body_3(lo, hi, w, h, m), p3_lp_3(m, lo, hi, w, h), all),
        e => p3_same_3(lo, hi, w, h, x, m, e),
        y => p3_use_3(m, lo, hi, w, h, x, P.and_r(p3_body_3(lo, hi, w, h, m), p3_lp_3(m, lo, hi, w, h), all), y))

def p3_body_2(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat) -> Bool:
  imp(Bool.and(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi)), p3_lp_3(w, lo, hi, w, h))

def p3_lp_2(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p3_body_2(lo, hi, w, m), p3_lp_2(m, lo, hi, w))

def p3_same_2(-lo: Nat, -hi: Nat, -w: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p3_body_2(lo, hi, w, x) == p3_body_2(lo, hi, w, m) : Bool}:
  %e : {p3_body_2(lo, hi, w, x) == p3_body_2(lo, hi, w, _) : Bool}
  {==}

def p3_use_2(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +x: Nat, +all: P.Yes(p3_lp_2(n, lo, hi, w)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p3_body_2(lo, hi, w, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p3_body_2(lo, hi, w, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p3_body_2(lo, hi, w, x), p3_body_2(lo, hi, w, m), pick(x, m, lt),
        P.and_l(p3_body_2(lo, hi, w, m), p3_lp_2(m, lo, hi, w), all),
        e => p3_same_2(lo, hi, w, x, m, e),
        y => p3_use_2(m, lo, hi, w, x, P.and_r(p3_body_2(lo, hi, w, m), p3_lp_2(m, lo, hi, w), all), y))

def p3_body_1(+lo: Nat, +hi: Nat, +w: Nat) -> Bool:
  p3_lp_2(1n+hi, lo, hi, w)

def p3_lp_1(+n: Nat, +lo: Nat, +hi: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(p3_body_1(lo, hi, m), p3_lp_1(m, lo, hi))

def p3_same_1(-lo: Nat, -hi: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {p3_body_1(lo, hi, x) == p3_body_1(lo, hi, m) : Bool}:
  %e : {p3_body_1(lo, hi, x) == p3_body_1(lo, hi, _) : Bool}
  {==}

def p3_use_1(+n: Nat, +lo: Nat, +hi: Nat, +x: Nat, +all: P.Yes(p3_lp_1(n, lo, hi)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(p3_body_1(lo, hi, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(p3_body_1(lo, hi, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, p3_body_1(lo, hi, x), p3_body_1(lo, hi, m), pick(x, m, lt),
        P.and_l(p3_body_1(lo, hi, m), p3_lp_1(m, lo, hi), all),
        e => p3_same_1(lo, hi, x, m, e),
        y => p3_use_1(m, lo, hi, x, P.and_r(p3_body_1(lo, hi, m), p3_lp_1(m, lo, hi), all), y))

# p3: no placement in a box at the origin passes every test of the loops.
def p3_finite(+lo: Nat,
    +hi: Nat,
    +w: Nat,
    +h: Nat,
    +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat,
    +all: P.Yes(p3_lp_1(1n+hi, lo, hi)),
    +rx: P.Yes(p3_rt_1(w, ax, bx, dx, 2n, 2n, 2n)),
    +ry: P.Yes(p3_rt_1(h, ay, by, dy, 2n, 2n, 2n)),
    +sep: P.Yes(p3_st_0(ax, ay, bx, by, dx, dy, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi)))) -> Empty:
  A.false_true(mp(nov(bx, by, 2n, dx, dy, 2n), False{}, mp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), False{}), mp(Nat.is_le(Nat.add(dy, 2n), h), imp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), False{})), p3_use_8(h, lo, hi, w, h, ax, ay, bx, by, dx, dy, mp(Nat.is_le(Nat.add(dx, 2n), w), p3_lp_8(h, lo, hi, w, h, ax, ay, bx, by, dx), p3_use_7(w, lo, hi, w, h, ax, ay, bx, by, dx, mp(nov(ax, ay, 2n, bx, by, 2n), p3_lp_7(w, lo, hi, w, h, ax, ay, bx, by), mp(Nat.is_le(Nat.add(by, 2n), h), imp(nov(ax, ay, 2n, bx, by, 2n), p3_lp_7(w, lo, hi, w, h, ax, ay, bx, by)), p3_use_6(h, lo, hi, w, h, ax, ay, bx, by, mp(Nat.is_le(Nat.add(bx, 2n), w), p3_lp_6(h, lo, hi, w, h, ax, ay, bx), p3_use_5(w, lo, hi, w, h, ax, ay, bx, mp(Nat.is_le(Nat.add(ay, 2n), h), p3_lp_5(w, lo, hi, w, h, ax, ay), p3_use_4(h, lo, hi, w, h, ax, ay, mp(Nat.is_le(Nat.add(ax, 2n), w), p3_lp_4(h, lo, hi, w, h, ax), p3_use_3(w, lo, hi, w, h, ax, mp(Bool.and(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi)), p3_lp_3(w, lo, hi, w, h), p3_use_2(1n+hi, lo, hi, w, h, p3_use_1(1n+hi, lo, hi, w, all,
    lt_succ(w, hi, A.le_trans(w, Nat.mul(w, h), hi, A.le_mul_r(w, h, pos2(ay, h, P.and_l(Nat.is_le(Nat.add(ay, 2n), h), p3_rt_2(h, ay, by, dy, 2n, 2n, 2n), ry))), P.and_r(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi), mul)))),
    lt_succ(h, hi, A.le_trans(h, Nat.mul(w, h), hi, A.le_mul_l(w, h, pos2(ax, w, P.and_l(Nat.is_le(Nat.add(ax, 2n), w), p3_rt_2(w, ax, bx, dx, 2n, 2n, 2n), rx))), P.and_r(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi), mul)))),
    mul),
    lt2(ax, w, P.and_l(Nat.is_le(Nat.add(ax, 2n), w), p3_rt_2(w, ax, bx, dx, 2n, 2n, 2n), rx))),
    P.and_l(Nat.is_le(Nat.add(ax, 2n), w), p3_rt_2(w, ax, bx, dx, 2n, 2n, 2n), rx)),
    lt2(ay, h, P.and_l(Nat.is_le(Nat.add(ay, 2n), h), p3_rt_2(h, ay, by, dy, 2n, 2n, 2n), ry))),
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

# p3: the same in a box anywhere, by moving the box down and then left.
def p3_peel_y(+ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat,
    +lo: Nat,
    +hi: Nat,
    +w: Nat,
    +h: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat,
    +all: P.Yes(p3_lp_1(1n+hi, lo, hi)),
    +fly: P.Yes(p3_ft_1(ly, ay, by, dy)),
    +ry: P.Yes(p3_rt_1(Nat.add(ly, h), ay, by, dy, 2n, 2n, 2n)),
    +rx: P.Yes(p3_rt_1(w, ax, bx, dx, 2n, 2n, 2n)),
    +sep: P.Yes(p3_st_0(ax, ay, bx, by, dx, dy, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi)))) -> Empty:
  match ly ay by dy:
    case 0n _ _ _:
      p3_finite(lo, hi, w, h, ax, ay, bx, by, dx, dy, all, rx, ry, sep, mul)
    case 1n++l 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p3_ft_2(1n+l, 0n, by, dy), fly))
    case 1n++l 1n++ay1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p3_ft_3(1n+l, 1n+ay1, 0n, dy), P.and_r(Nat.is_le(1n+l, 1n+ay1), p3_ft_2(1n+l, 1n+ay1, 0n, dy), fly)))
    case 1n++l 1n++ay1 1n++by1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+by1), p3_ft_3(1n+l, 1n+ay1, 1n+by1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ay1), p3_ft_2(1n+l, 1n+ay1, 1n+by1, 0n), fly))))
    case 1n++l 1n++ay1 1n++by1 1n++dy1:
      p3_peel_y(l, ay1, by1, dy1, lo, hi, w, h, ax, bx, dx, all, fly, ry, rx, sep, mul)

def p3_peel_x(+lx: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat,
    +ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat,
    +lo: Nat,
    +hi: Nat,
    +w: Nat,
    +h: Nat,
    +all: P.Yes(p3_lp_1(1n+hi, lo, hi)),
    +flx: P.Yes(p3_ft_1(lx, ax, bx, dx)),
    +rx: P.Yes(p3_rt_1(Nat.add(lx, w), ax, bx, dx, 2n, 2n, 2n)),
    +fly: P.Yes(p3_ft_1(ly, ay, by, dy)),
    +ry: P.Yes(p3_rt_1(Nat.add(ly, h), ay, by, dy, 2n, 2n, 2n)),
    +sep: P.Yes(p3_st_0(ax, ay, bx, by, dx, dy, 2n, 2n, 2n)),
    +mul: P.Yes(Bool.and(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi)))) -> Empty:
  match lx ax bx dx:
    case 0n _ _ _:
      p3_peel_y(ly, ay, by, dy, lo, hi, w, h, ax, bx, dx, all, fly, ry, rx, sep, mul)
    case 1n++l 0n _ _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p3_ft_2(1n+l, 0n, bx, dx), flx))
    case 1n++l 1n++ax1 0n _:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), p3_ft_3(1n+l, 1n+ax1, 0n, dx), P.and_r(Nat.is_le(1n+l, 1n+ax1), p3_ft_2(1n+l, 1n+ax1, 0n, dx), flx)))
    case 1n++l 1n++ax1 1n++bx1 0n:
      A.false_true(P.and_l(Nat.is_le(1n+l, 0n), True{}, P.and_r(Nat.is_le(1n+l, 1n+bx1), p3_ft_3(1n+l, 1n+ax1, 1n+bx1, 0n), P.and_r(Nat.is_le(1n+l, 1n+ax1), p3_ft_2(1n+l, 1n+ax1, 1n+bx1, 0n), flx))))
    case 1n++l 1n++ax1 1n++bx1 1n++dx1:
      p3_peel_x(l, ax1, bx1, dx1, ly, ay, by, dy, lo, hi, w, h, all, flx, rx, fly, ry, sep, mul)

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

def f3_lp_4(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_4(lo, hi, w, h, ax, m), f3_lp_4(m, lo, hi, w, h, ax))

def f3_same_4(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -ax: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_4(lo, hi, w, h, ax, x) == f3_body_4(lo, hi, w, h, ax, m) : Bool}:
  %e : {f3_body_4(lo, hi, w, h, ax, x) == f3_body_4(lo, hi, w, h, ax, _) : Bool}
  {==}

def f3_use_4(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat, +x: Nat, +all: P.Yes(f3_lp_4(n, lo, hi, w, h, ax)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_4(lo, hi, w, h, ax, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_4(lo, hi, w, h, ax, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_4(lo, hi, w, h, ax, x), f3_body_4(lo, hi, w, h, ax, m), pick(x, m, lt),
        P.and_l(f3_body_4(lo, hi, w, h, ax, m), f3_lp_4(m, lo, hi, w, h, ax), all),
        e => f3_same_4(lo, hi, w, h, ax, x, m, e),
        y => f3_use_4(m, lo, hi, w, h, ax, x, P.and_r(f3_body_4(lo, hi, w, h, ax, m), f3_lp_4(m, lo, hi, w, h, ax), all), y))

def f3_body_3(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +ax: Nat) -> Bool:
  imp(Nat.is_le(Nat.add(ax, 2n), w), f3_lp_4(h, lo, hi, w, h, ax))

def f3_lp_3(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_3(lo, hi, w, h, m), f3_lp_3(m, lo, hi, w, h))

def f3_same_3(-lo: Nat, -hi: Nat, -w: Nat, -h: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_3(lo, hi, w, h, x) == f3_body_3(lo, hi, w, h, m) : Bool}:
  %e : {f3_body_3(lo, hi, w, h, x) == f3_body_3(lo, hi, w, h, _) : Bool}
  {==}

def f3_use_3(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +h: Nat, +x: Nat, +all: P.Yes(f3_lp_3(n, lo, hi, w, h)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_3(lo, hi, w, h, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_3(lo, hi, w, h, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_3(lo, hi, w, h, x), f3_body_3(lo, hi, w, h, m), pick(x, m, lt),
        P.and_l(f3_body_3(lo, hi, w, h, m), f3_lp_3(m, lo, hi, w, h), all),
        e => f3_same_3(lo, hi, w, h, x, m, e),
        y => f3_use_3(m, lo, hi, w, h, x, P.and_r(f3_body_3(lo, hi, w, h, m), f3_lp_3(m, lo, hi, w, h), all), y))

def f3_body_2(+lo: Nat, +hi: Nat, +w: Nat, +h: Nat) -> Bool:
  imp(Bool.and(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi)), f3_lp_3(w, lo, hi, w, h))

def f3_lp_2(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_2(lo, hi, w, m), f3_lp_2(m, lo, hi, w))

def f3_same_2(-lo: Nat, -hi: Nat, -w: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_2(lo, hi, w, x) == f3_body_2(lo, hi, w, m) : Bool}:
  %e : {f3_body_2(lo, hi, w, x) == f3_body_2(lo, hi, w, _) : Bool}
  {==}

def f3_use_2(+n: Nat, +lo: Nat, +hi: Nat, +w: Nat, +x: Nat, +all: P.Yes(f3_lp_2(n, lo, hi, w)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_2(lo, hi, w, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_2(lo, hi, w, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_2(lo, hi, w, x), f3_body_2(lo, hi, w, m), pick(x, m, lt),
        P.and_l(f3_body_2(lo, hi, w, m), f3_lp_2(m, lo, hi, w), all),
        e => f3_same_2(lo, hi, w, x, m, e),
        y => f3_use_2(m, lo, hi, w, x, P.and_r(f3_body_2(lo, hi, w, m), f3_lp_2(m, lo, hi, w), all), y))

def f3_body_1(+lo: Nat, +hi: Nat, +w: Nat) -> Bool:
  f3_lp_2(1n+hi, lo, hi, w)

def f3_lp_1(+n: Nat, +lo: Nat, +hi: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(f3_body_1(lo, hi, m), f3_lp_1(m, lo, hi))

def f3_same_1(-lo: Nat, -hi: Nat, -x: Nat, -m: Nat, e: {x == m : Nat}) -> {f3_body_1(lo, hi, x) == f3_body_1(lo, hi, m) : Bool}:
  %e : {f3_body_1(lo, hi, x) == f3_body_1(lo, hi, _) : Bool}
  {==}

def f3_use_1(+n: Nat, +lo: Nat, +hi: Nat, +x: Nat, +all: P.Yes(f3_lp_1(n, lo, hi)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(f3_body_1(lo, hi, x)):
  match n:
    case 0n:
      Empty.absurd(P.Yes(f3_body_1(lo, hi, x)), A.not_lt_zero(x, lt))
    case 1n++m:
      fork(x, m, f3_body_1(lo, hi, x), f3_body_1(lo, hi, m), pick(x, m, lt),
        P.and_l(f3_body_1(lo, hi, m), f3_lp_1(m, lo, hi), all),
        e => f3_same_1(lo, hi, x, m, e),
        y => f3_use_1(m, lo, hi, x, P.and_r(f3_body_1(lo, hi, m), f3_lp_1(m, lo, hi), all), y))

# f3: no placement in a box at the origin passes every test of the loops.
def f3_finite(+lo: Nat,
    +hi: Nat,
    +w: Nat,
    +h: Nat,
    +ax: Nat, +ay: Nat, +bx: Nat, +by: Nat, +dx: Nat, +dy: Nat, +cx: Nat, +cy: Nat, +sx: Nat, +sy: Nat, +ox: Nat, +oy: Nat,
    +all: P.Yes(f3_lp_1(1n+hi, lo, hi)),
    +rx: P.Yes(f3_rt_1(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n)),
    +ry: P.Yes(f3_rt_1(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +sep: P.Yes(f3_st_0(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +fda: P.Yes(feds(ax, ay, cx, cy, sx, sy, ox, oy)),
    +fdb: P.Yes(feds(bx, by, cx, cy, sx, sy, ox, oy)),
    +fdd: P.Yes(feds(dx, dy, cx, cy, sx, sy, ox, oy)),
    +mul: P.Yes(Bool.and(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi)))) -> Empty:
  A.false_true(mp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{}, mp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{}), mp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{})), mp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{}))), mp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{})))), mp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{}))))), mp(nov(bx, by, 2n, ox, oy, 1n), imp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{})))))), mp(nov(ax, ay, 2n, ox, oy, 1n), imp(nov(bx, by, 2n, ox, oy, 1n), imp(nov(dx, dy, 2n, ox, oy, 1n), imp(nov(cx, cy, 1n, ox, oy, 1n), imp(nov(sx, sy, 1n, ox, oy, 1n), imp(feds(ax, ay, cx, cy, sx, sy, ox, oy), imp(feds(bx, by, cx, cy, sx, sy, ox, oy), imp(feds(dx, dy, cx, cy, sx, sy, ox, oy), False{}))))))), f3_use_14(h, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, f3_use_13(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, mp(nov(cx, cy, 1n, sx, sy, 1n), f3_lp_13(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy), mp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(cx, cy, 1n, sx, sy, 1n), f3_lp_13(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy)), mp(nov(bx, by, 2n, sx, sy, 1n), imp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(cx, cy, 1n, sx, sy, 1n), f3_lp_13(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy))), mp(nov(ax, ay, 2n, sx, sy, 1n), imp(nov(bx, by, 2n, sx, sy, 1n), imp(nov(dx, dy, 2n, sx, sy, 1n), imp(nov(cx, cy, 1n, sx, sy, 1n), f3_lp_13(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy)))), f3_use_12(h, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, f3_use_11(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, mp(nov(dx, dy, 2n, cx, cy, 1n), f3_lp_11(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy), mp(nov(bx, by, 2n, cx, cy, 1n), imp(nov(dx, dy, 2n, cx, cy, 1n), f3_lp_11(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy)), mp(nov(ax, ay, 2n, cx, cy, 1n), imp(nov(bx, by, 2n, cx, cy, 1n), imp(nov(dx, dy, 2n, cx, cy, 1n), f3_lp_11(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy))), f3_use_10(h, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, f3_use_9(w, lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, mp(nov(bx, by, 2n, dx, dy, 2n), f3_lp_9(w, lo, hi, w, h, ax, ay, bx, by, dx, dy), mp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), f3_lp_9(w, lo, hi, w, h, ax, ay, bx, by, dx, dy)), mp(Nat.is_le(Nat.add(dy, 2n), h), imp(nov(ax, ay, 2n, dx, dy, 2n), imp(nov(bx, by, 2n, dx, dy, 2n), f3_lp_9(w, lo, hi, w, h, ax, ay, bx, by, dx, dy))), f3_use_8(h, lo, hi, w, h, ax, ay, bx, by, dx, dy, mp(Nat.is_le(Nat.add(dx, 2n), w), f3_lp_8(h, lo, hi, w, h, ax, ay, bx, by, dx), f3_use_7(w, lo, hi, w, h, ax, ay, bx, by, dx, mp(nov(ax, ay, 2n, bx, by, 2n), f3_lp_7(w, lo, hi, w, h, ax, ay, bx, by), mp(Nat.is_le(Nat.add(by, 2n), h), imp(nov(ax, ay, 2n, bx, by, 2n), f3_lp_7(w, lo, hi, w, h, ax, ay, bx, by)), f3_use_6(h, lo, hi, w, h, ax, ay, bx, by, mp(Nat.is_le(Nat.add(bx, 2n), w), f3_lp_6(h, lo, hi, w, h, ax, ay, bx), f3_use_5(w, lo, hi, w, h, ax, ay, bx, mp(Nat.is_le(Nat.add(ay, 2n), h), f3_lp_5(w, lo, hi, w, h, ax, ay), f3_use_4(h, lo, hi, w, h, ax, ay, mp(Nat.is_le(Nat.add(ax, 2n), w), f3_lp_4(h, lo, hi, w, h, ax), f3_use_3(w, lo, hi, w, h, ax, mp(Bool.and(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi)), f3_lp_3(w, lo, hi, w, h), f3_use_2(1n+hi, lo, hi, w, h, f3_use_1(1n+hi, lo, hi, w, all,
    lt_succ(w, hi, A.le_trans(w, Nat.mul(w, h), hi, A.le_mul_r(w, h, pos2(ay, h, P.and_l(Nat.is_le(Nat.add(ay, 2n), h), f3_rt_2(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), ry))), P.and_r(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi), mul)))),
    lt_succ(h, hi, A.le_trans(h, Nat.mul(w, h), hi, A.le_mul_l(w, h, pos2(ax, w, P.and_l(Nat.is_le(Nat.add(ax, 2n), w), f3_rt_2(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), rx))), P.and_r(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi), mul)))),
    mul),
    lt2(ax, w, P.and_l(Nat.is_le(Nat.add(ax, 2n), w), f3_rt_2(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), rx))),
    P.and_l(Nat.is_le(Nat.add(ax, 2n), w), f3_rt_2(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n), rx)),
    lt2(ay, h, P.and_l(Nat.is_le(Nat.add(ay, 2n), h), f3_rt_2(h, ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n), ry))),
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

# f3: the same in a box anywhere, by moving the box down and then left.
def f3_peel_y(+ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat, +cy: Nat, +sy: Nat, +oy: Nat,
    +lo: Nat,
    +hi: Nat,
    +w: Nat,
    +h: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat, +cx: Nat, +sx: Nat, +ox: Nat,
    +all: P.Yes(f3_lp_1(1n+hi, lo, hi)),
    +fly: P.Yes(f3_ft_1(ly, ay, by, dy, cy, sy, oy)),
    +ry: P.Yes(f3_rt_1(Nat.add(ly, h), ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +rx: P.Yes(f3_rt_1(w, ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n)),
    +sep: P.Yes(f3_st_0(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +fda: P.Yes(feds(ax, ay, cx, cy, sx, sy, ox, oy)),
    +fdb: P.Yes(feds(bx, by, cx, cy, sx, sy, ox, oy)),
    +fdd: P.Yes(feds(dx, dy, cx, cy, sx, sy, ox, oy)),
    +mul: P.Yes(Bool.and(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi)))) -> Empty:
  match ly ay by dy cy sy oy:
    case 0n _ _ _ _ _ _:
      f3_finite(lo, hi, w, h, ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, all, rx, ry, sep, fda, fdb, fdd, mul)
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
      f3_peel_y(l, ay1, by1, dy1, cy1, sy1, oy1, lo, hi, w, h, ax, bx, dx, cx, sx, ox, all, fly, ry, rx, sep, fda, fdb, fdd, mul)

def f3_peel_x(+lx: Nat,
    +ax: Nat, +bx: Nat, +dx: Nat, +cx: Nat, +sx: Nat, +ox: Nat,
    +ly: Nat,
    +ay: Nat, +by: Nat, +dy: Nat, +cy: Nat, +sy: Nat, +oy: Nat,
    +lo: Nat,
    +hi: Nat,
    +w: Nat,
    +h: Nat,
    +all: P.Yes(f3_lp_1(1n+hi, lo, hi)),
    +flx: P.Yes(f3_ft_1(lx, ax, bx, dx, cx, sx, ox)),
    +rx: P.Yes(f3_rt_1(Nat.add(lx, w), ax, bx, dx, cx, sx, ox, 2n, 2n, 2n, 1n, 1n, 1n)),
    +fly: P.Yes(f3_ft_1(ly, ay, by, dy, cy, sy, oy)),
    +ry: P.Yes(f3_rt_1(Nat.add(ly, h), ay, by, dy, cy, sy, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +sep: P.Yes(f3_st_0(ax, ay, bx, by, dx, dy, cx, cy, sx, sy, ox, oy, 2n, 2n, 2n, 1n, 1n, 1n)),
    +fda: P.Yes(feds(ax, ay, cx, cy, sx, sy, ox, oy)),
    +fdb: P.Yes(feds(bx, by, cx, cy, sx, sy, ox, oy)),
    +fdd: P.Yes(feds(dx, dy, cx, cy, sx, sy, ox, oy)),
    +mul: P.Yes(Bool.and(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi)))) -> Empty:
  match lx ax bx dx cx sx ox:
    case 0n _ _ _ _ _ _:
      f3_peel_y(ly, ay, by, dy, cy, sy, oy, lo, hi, w, h, ax, bx, dx, cx, sx, ox, all, fly, ry, rx, sep, fda, fdb, fdd, mul)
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
      f3_peel_x(l, ax1, bx1, dx1, cx1, sx1, ox1, ly, ay, by, dy, cy, sy, oy, lo, hi, w, h, all, flx, rx, fly, ry, sep, fda, fdb, fdd, mul)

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

def p3_top_17() -> P.Yes(p3_lp_1(18n, 17n, 17n)):
  {==}

def p3_in_17(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile, +ra: P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))), +rb: P.Yes(Bool.and(F.is_smelter(b), inside(ps, b))), +rd: P.Yes(Bool.and(F.is_smelter(d), inside(ps, d))),
    distinct: P.Yes(P.separate([a, b, d])), +rng: P.Yes(Bool.and(Nat.is_le(17n, F.area(ps)), Nat.is_le(F.area(ps), 17n)))) -> Empty:
  p3_peel_x(P.low(ps, P.X{}), P.pos(P.X{}, a), P.pos(P.X{}, b), P.pos(P.X{}, d), P.low(ps, P.Y{}), P.pos(P.Y{}, a), P.pos(P.Y{}, b), P.pos(P.Y{}, d), 17n, 17n, P.span(ps, P.X{}), P.span(ps, P.Y{}), p3_top_17(),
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

def f3_top() -> P.Yes(f3_lp_1(17n, 16n, 16n)):
  {==}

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
  f3_peel_x(P.low(ps, P.X{}), P.pos(P.X{}, a), P.pos(P.X{}, b), P.pos(P.X{}, d), P.pos(P.X{}, c), P.pos(P.X{}, s), P.pos(P.X{}, o), P.low(ps, P.Y{}), P.pos(P.Y{}, a), P.pos(P.Y{}, b), P.pos(P.Y{}, d), P.pos(P.Y{}, c), P.pos(P.Y{}, s), P.pos(P.Y{}, o), 16n, 16n, P.span(ps, P.X{}), P.span(ps, P.Y{}), f3_top(),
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
