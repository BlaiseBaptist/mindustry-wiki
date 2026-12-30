import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./FloorSite.bend as V
import ./FloorNeed.bend as N
import ./FloorGround.bend as U
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# No block outside a print touches one of its machines: an inlet or outlet lies
# on the rim, and what stands in front of it touches only that block. So a
# machine that something hands to lies beside a carrying tile of the print, and
# the sizes of FloorTouch hold for every design that keeps a request.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- One tile outside, and a machine ----

def plus_one(+a: Nat) -> {Nat.add(a, 1n) == 1n+a : Nat}:
  %Equal.sym(Nat, Nat.add(a, 1n), 1n+Nat.add(a, 0n), A.add_succ(a, 0n)) : {_ == 1n+a : Nat}
  A.succ_cong(Nat.add(a, 0n), a, A.add_zero(a))

def lt_one(+a: Nat, +b: Nat, h: Yes(Nat.is_lt(a, Nat.add(b, 1n)))) -> Yes(Nat.is_le(a, b)):
  A.succ_le_of_lt(a, 1n+b, (%plus_one(b) : Yes(Nat.is_lt(a, _)); h))

def eq_one(+a: Nat, +b: Nat, h: Yes(Nat.is_eq(a, Nat.add(b, 1n)))) -> Yes(Nat.is_eq(a, 1n+b)):
  %plus_one(b) : Yes(Nat.is_eq(a, _))
  h

def no_lt(+a: Nat, +b: Nat, x: Yes(Nat.is_lt(a, b)), y: Yes(Nat.is_le(b, a))) -> Empty:
  A.lt_not_le(a, b, x, y)

# a = b as a bound both ways.
def eq_le(+a: Nat, +b: Nat, e: Yes(Nat.is_eq(a, b))) -> Yes(Nat.is_le(a, b)):
  A.le_of_eq(a, b, A.eq_of_is_eq(a, b, e))

def eq_ge(+a: Nat, +b: Nat, e: Yes(Nat.is_eq(a, b))) -> Yes(Nat.is_le(b, a)):
  A.le_of_eq(b, a, Equal.sym(Nat, a, b, A.eq_of_is_eq(a, b, e)))

def Hit(+a: Nat, +b: Nat, +y: Nat, +q: Nat, +t: Nat) -> Data:
  M.Both(Yes(Nat.is_eq(a, b)), Yes(R.share(y, 1n, q, t)))

# x, y: the tile. p, q, t: the machine. The tile stands left of it: they touch
# only if it is next to it.
def from_left(+x: Nat, +y: Nat, +p: Nat, +q: Nat, +t: Nat, +l: Yes(Nat.is_lt(x, p)), h: Yes(B.is_side(U.way(x, y, 1n, p, q, t)))) -> Hit(p, 1n+x, y, q, t):
  +ox = {R.share(x, 1n, p, t) : Bool}
  +oy = {R.share(y, 1n, q, t) : Bool}
  +e = {Bool.and(oy, Nat.is_eq(p, Nat.add(x, 1n))) : Bool}
  +n = {Bool.and(ox, Nat.is_eq(q, Nat.add(y, 1n))) : Bool}
  +w = {Bool.and(oy, Nat.is_eq(Nat.add(p, t), x)) : Bool}
  +z = {Bool.and(ox, Nat.is_eq(Nat.add(q, t), y)) : Bool}
  T.either(e, Bool.or(n, Bool.or(w, z)), Hit(p, 1n+x, y, q, t), U.toward_e(e, n, w, z, h),
    +a => (eq_one(p, x, R.and_r(oy, Nat.is_eq(p, Nat.add(x, 1n)), a)), R.and_l(oy, Nat.is_eq(p, Nat.add(x, 1n)), a)),
    b => T.either(n, Bool.or(w, z), Hit(p, 1n+x, y, q, t), b,
      a => Empty.absurd(Hit(p, 1n+x, y, q, t), no_lt(x, p, l, lt_one(p, x, R.and_r(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, 1n)), R.and_l(ox, Nat.is_eq(q, Nat.add(y, 1n)), a))))),
      c => T.either(w, z, Hit(p, 1n+x, y, q, t), c,
        a => Empty.absurd(Hit(p, 1n+x, y, q, t), no_lt(x, p, l, A.le_trans(p, Nat.add(p, t), x, A.le_add_r(p, t), eq_le(Nat.add(p, t), x, R.and_r(oy, Nat.is_eq(Nat.add(p, t), x), a))))),
        a => Empty.absurd(Hit(p, 1n+x, y, q, t), no_lt(x, p, l, lt_one(p, x, R.and_r(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, 1n)), R.and_l(ox, Nat.is_eq(Nat.add(q, t), y), a))))))))

def from_right(+x: Nat, +y: Nat, +p: Nat, +q: Nat, +t: Nat, +l: Yes(Nat.is_le(Nat.add(p, t), x)), h: Yes(B.is_side(U.way(x, y, 1n, p, q, t)))) -> Hit(Nat.add(p, t), x, y, q, t):
  +ox = {R.share(x, 1n, p, t) : Bool}
  +oy = {R.share(y, 1n, q, t) : Bool}
  +e = {Bool.and(oy, Nat.is_eq(p, Nat.add(x, 1n))) : Bool}
  +n = {Bool.and(ox, Nat.is_eq(q, Nat.add(y, 1n))) : Bool}
  +w = {Bool.and(oy, Nat.is_eq(Nat.add(p, t), x)) : Bool}
  +z = {Bool.and(ox, Nat.is_eq(Nat.add(q, t), y)) : Bool}
  T.either(e, Bool.or(n, Bool.or(w, z)), Hit(Nat.add(p, t), x, y, q, t), U.toward_e(e, n, w, z, h),
    a => Empty.absurd(Hit(Nat.add(p, t), x, y, q, t), no_lt(x, p, A.lt_of_succ_le(x, p, eq_ge(p, 1n+x, eq_one(p, x, R.and_r(oy, Nat.is_eq(p, Nat.add(x, 1n)), a)))), A.le_trans(p, Nat.add(p, t), x, A.le_add_r(p, t), l))),
    b => T.either(n, Bool.or(w, z), Hit(Nat.add(p, t), x, y, q, t), b,
      a => Empty.absurd(Hit(Nat.add(p, t), x, y, q, t), no_lt(x, Nat.add(p, t), R.and_l(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, 1n)), R.and_l(ox, Nat.is_eq(q, Nat.add(y, 1n)), a)), l)),
      c => T.either(w, z, Hit(Nat.add(p, t), x, y, q, t), c,
        +a => (R.and_r(oy, Nat.is_eq(Nat.add(p, t), x), a), R.and_l(oy, Nat.is_eq(Nat.add(p, t), x), a)),
        a => Empty.absurd(Hit(Nat.add(p, t), x, y, q, t), no_lt(x, Nat.add(p, t), R.and_l(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, 1n)), R.and_l(ox, Nat.is_eq(Nat.add(q, t), y), a)), l)))))

def from_below(+x: Nat, +y: Nat, +p: Nat, +q: Nat, +t: Nat, +l: Yes(Nat.is_lt(y, q)), h: Yes(B.is_side(U.way(x, y, 1n, p, q, t)))) -> Hit(q, 1n+y, x, p, t):
  +ox = {R.share(x, 1n, p, t) : Bool}
  +oy = {R.share(y, 1n, q, t) : Bool}
  +e = {Bool.and(oy, Nat.is_eq(p, Nat.add(x, 1n))) : Bool}
  +n = {Bool.and(ox, Nat.is_eq(q, Nat.add(y, 1n))) : Bool}
  +w = {Bool.and(oy, Nat.is_eq(Nat.add(p, t), x)) : Bool}
  +z = {Bool.and(ox, Nat.is_eq(Nat.add(q, t), y)) : Bool}
  T.either(e, Bool.or(n, Bool.or(w, z)), Hit(q, 1n+y, x, p, t), U.toward_e(e, n, w, z, h),
    a => Empty.absurd(Hit(q, 1n+y, x, p, t), no_lt(y, q, l, lt_one(q, y, R.and_r(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, 1n)), R.and_l(oy, Nat.is_eq(p, Nat.add(x, 1n)), a))))),
    b => T.either(n, Bool.or(w, z), Hit(q, 1n+y, x, p, t), b,
      +a => (eq_one(q, y, R.and_r(ox, Nat.is_eq(q, Nat.add(y, 1n)), a)), R.and_l(ox, Nat.is_eq(q, Nat.add(y, 1n)), a)),
      c => T.either(w, z, Hit(q, 1n+y, x, p, t), c,
        a => Empty.absurd(Hit(q, 1n+y, x, p, t), no_lt(y, q, l, lt_one(q, y, R.and_r(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, 1n)), R.and_l(oy, Nat.is_eq(Nat.add(p, t), x), a))))),
        a => Empty.absurd(Hit(q, 1n+y, x, p, t), no_lt(y, q, l, A.le_trans(q, Nat.add(q, t), y, A.le_add_r(q, t), eq_le(Nat.add(q, t), y, R.and_r(ox, Nat.is_eq(Nat.add(q, t), y), a))))))))

def from_above(+x: Nat, +y: Nat, +p: Nat, +q: Nat, +t: Nat, +l: Yes(Nat.is_le(Nat.add(q, t), y)), h: Yes(B.is_side(U.way(x, y, 1n, p, q, t)))) -> Hit(Nat.add(q, t), y, x, p, t):
  +ox = {R.share(x, 1n, p, t) : Bool}
  +oy = {R.share(y, 1n, q, t) : Bool}
  +e = {Bool.and(oy, Nat.is_eq(p, Nat.add(x, 1n))) : Bool}
  +n = {Bool.and(ox, Nat.is_eq(q, Nat.add(y, 1n))) : Bool}
  +w = {Bool.and(oy, Nat.is_eq(Nat.add(p, t), x)) : Bool}
  +z = {Bool.and(ox, Nat.is_eq(Nat.add(q, t), y)) : Bool}
  T.either(e, Bool.or(n, Bool.or(w, z)), Hit(Nat.add(q, t), y, x, p, t), U.toward_e(e, n, w, z, h),
    a => Empty.absurd(Hit(Nat.add(q, t), y, x, p, t), no_lt(y, Nat.add(q, t), R.and_l(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, 1n)), R.and_l(oy, Nat.is_eq(p, Nat.add(x, 1n)), a)), l)),
    b => T.either(n, Bool.or(w, z), Hit(Nat.add(q, t), y, x, p, t), b,
      a => Empty.absurd(Hit(Nat.add(q, t), y, x, p, t), no_lt(y, q, A.lt_of_succ_le(y, q, eq_ge(q, 1n+y, eq_one(q, y, R.and_r(ox, Nat.is_eq(q, Nat.add(y, 1n)), a)))), A.le_trans(q, Nat.add(q, t), y, A.le_add_r(q, t), l))),
      c => T.either(w, z, Hit(Nat.add(q, t), y, x, p, t), c,
        a => Empty.absurd(Hit(Nat.add(q, t), y, x, p, t), no_lt(y, Nat.add(q, t), R.and_l(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, 1n)), R.and_l(oy, Nat.is_eq(Nat.add(p, t), x), a)), l)),
        +a => (R.and_r(ox, Nat.is_eq(Nat.add(q, t), y), a), R.and_l(ox, Nat.is_eq(Nat.add(q, t), y), a)))))

# ---- The machine doesn't cover a carrying tile ----

def sub_le_sub(l: Nat, a: Nat, b: Nat, +x: Yes(Nat.is_le(l, a)), +y: Yes(Nat.is_le(a, b))) -> Yes(Nat.is_le(Nat.sub(a, l), Nat.sub(b, l))):
  match l a b:
    case 0n +a +b:
      %T.sub_zero(a) : Yes(Nat.is_le(_, Nat.sub(b, 0n)))
      %T.sub_zero(b) : Yes(Nat.is_le(a, _))
      y
    case 1n++p 0n +b:
      Empty.absurd(Yes(Nat.is_le(Nat.sub(0n, 1n+p), Nat.sub(b, 1n+p))), M.clash(x))
    case 1n++p 1n++q 0n:
      Empty.absurd(Yes(Nat.is_le(Nat.sub(1n+q, 1n+p), Nat.sub(0n, 1n+p))), M.clash(y))
    case 1n+p 1n+q 1n+r:
      sub_le_sub(p, q, r, x, y)

def on_sub(+l: Nat, +i: Nat, +x: Nat, +s: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(x, i)), c: Yes(Nat.is_lt(i, Nat.add(x, s)))) -> Yes(R.on(Nat.sub(i, l), Nat.sub(x, l), s)):
  U.on_i(Nat.sub(i, l), Nat.sub(x, l), s, sub_le_sub(l, x, i, a, b), (%U.lt_shift(l, i, x, s, A.le_trans(l, x, i, a, b), a) : Yes(_); c))

def cell(b: B.Bounds, +x: Nat, +y: Nat) -> T.Cell:
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      T.Cell{Nat.sub(x, x0), Nat.sub(y, y0)}

def no_cover(+os: +List<R.Sq>, +t: R.Sq, c: T.Cell, +u: Yes(R.clear(os, t)), +y: Yes(T.held(os, c)), +h: Yes(T.covers(t, c))) -> Empty:
  match c:
    case T.Cell{+i, +j}:
      A.false_true((%R.none(os, t, i, j, h, u) : Yes(Nat.is_lt(0n, _)); y))

# The tile x, y carries, so the machine p, q, t doesn't cover it.
def not_there(b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +x: Nat, +y: Nat, +i: Yes(U.within(b, p, q, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +h: Yes(T.held(os, cell(b, x, y))), +a: Yes(Nat.is_le(p, x)), c: Yes(Nat.is_lt(x, Nat.add(p, G.size(mk)))), +d: Yes(Nat.is_le(q, y)), e: Yes(Nat.is_lt(y, Nat.add(q, G.size(mk))))) -> Empty:
  match b:
    case B.Bounds{+x0, +y0, +x1, +y1}:
      +bb = {B.Bounds{x0, y0, x1, y1} : B.Bounds}
      +s = {G.size(mk) : Nat}
      no_cover(os, R.Sq{Nat.sub(p, x0), Nat.sub(q, y0), s}, T.Cell{Nat.sub(x, x0), Nat.sub(y, y0)}, u, h,
        R.and_i(R.on(Nat.sub(x, x0), Nat.sub(p, x0), s), R.on(Nat.sub(y, y0), Nat.sub(q, y0), s), on_sub(x0, x, p, s, U.box_l(bb, p, q, s, i), a, c), on_sub(y0, y, q, s, U.box_b(bb, p, q, s, i), d, e)))

# ---- In front of an inlet or an outlet ----

def right(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      x1

def top(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      y1

def looks(b: B.Bounds, +x: Nat, +y: Nat, dir: Game.Rot) -> Bool:
  match dir:
    case Game.East{}:
      Nat.is_le(right(b), 1n+x)
    case Game.North{}:
      Nat.is_le(top(b), 1n+y)
    case Game.West{}:
      Nat.is_le(x, U.left(b))
    case Game.South{}:
      Nat.is_le(y, U.low(b))

def far(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat, +h: Yes(U.within(b, x, y, s))) -> M.Both(Yes(Nat.is_le(Nat.add(x, s), right(b))), Yes(Nat.is_le(Nat.add(y, s), top(b)))):
  match b:
    case B.Bounds{+x0, +y0, +x1, +y1}:
      (R.and_r(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1), R.and_l(Bool.and(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1)), Bool.and(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1)), h)),
        R.and_r(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1), R.and_r(Bool.and(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1)), Bool.and(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1)), h)))

def look(b: B.Bounds, +x: Nat, +y: Nat, dir: Game.Rot, h: Yes(B.looks_out(b, x, y, dir))) -> Yes(looks(b, x, y, dir)):
  match b dir:
    case B.Bounds{x0, y0, x1, y1} Game.East{}:
      h
    case B.Bounds{x0, y0, x1, y1} Game.North{}:
      h
    case B.Bounds{x0, y0, x1, y1} Game.West{}:
      h
    case B.Bounds{x0, y0, x1, y1} Game.South{}:
      h

def one_row(+y: Nat, +q: Nat, +t: Nat, +h: Yes(R.share(y, 1n, q, t))) -> M.Both(Yes(Nat.is_le(q, y)), Yes(Nat.is_lt(y, Nat.add(q, t)))):
  (lt_one(q, y, R.and_r(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, 1n)), h)), R.and_l(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, 1n)), h))

# A machine from p on, t long, and a place x with p <= x. The place next to
# the box on the low side is x - 1, or lies further out.
def grow(+p: Nat, t: Nat, pt: Yes(Nat.is_lt(0n, t))) -> Yes(Nat.is_le(1n+p, Nat.add(p, t))):
  match t:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(1n+p, Nat.add(p, 0n))), M.clash(pt))
    case 1n++q:
      %Equal.sym(Nat, Nat.add(p, 1n+q), 1n+Nat.add(p, q), A.add_succ(p, q)) : Yes(Nat.is_le(1n+p, _))
      A.le_add_r(p, q)

def low_1(+p: Nat, +x: Nat, +t: Nat, +pt: Yes(Nat.is_lt(0n, t)), +e: Yes(Nat.is_eq(p, x))) -> M.Both(Yes(Nat.is_le(p, x)), Yes(Nat.is_lt(x, Nat.add(p, t)))):
  (eq_le(p, x, e), A.le_lt_trans(x, p, Nat.add(p, t), eq_ge(p, x, e), A.lt_of_succ_le(p, Nat.add(p, t), grow(p, t, pt))))

def high_1(+p: Nat, +x: Nat, +t: Nat, +pt: Yes(Nat.is_lt(0n, t)), +e: Yes(Nat.is_eq(Nat.add(p, t), 1n+x))) -> M.Both(Yes(Nat.is_le(p, x)), Yes(Nat.is_lt(x, Nat.add(p, t)))):
  (A.le_trans(1n+p, Nat.add(p, t), 1n+x, grow(p, t, pt), eq_le(Nat.add(p, t), 1n+x, e)), A.lt_of_succ_le(x, Nat.add(p, t), eq_ge(Nat.add(p, t), 1n+x, e)))

def both4(+os: +List<R.Sq>, +b: B.Bounds, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +x: Nat, +y: Nat, +i: Yes(U.within(b, p, q, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +h: Yes(T.held(os, cell(b, x, y))), a: M.Both(Yes(Nat.is_le(p, x)), Yes(Nat.is_lt(x, Nat.add(p, G.size(mk))))), c: M.Both(Yes(Nat.is_le(q, y)), Yes(Nat.is_lt(y, Nat.add(q, G.size(mk)))))) -> Empty:
  (a1, a2) = a
  (c1, c2) = c
  not_there(b, os, mk, rot, it, to, ls, p, q, x, y, i, u, h, a1, a2, c1, c2)


def hit_low(+k: Nat, +p: Nat, +x: Nat, +l: Yes(Nat.is_le(x, p)), e: Yes(Nat.is_eq(1n+Nat.add(k, p), x))) -> Empty:
  no_lt(p, x, A.lt_of_succ_le(p, x, A.le_trans(1n+p, 1n+Nat.add(k, p), x, A.le_add_l(k, p), eq_le(1n+Nat.add(k, p), x, e))), l)

def hit_high(+k: Nat, +r: Nat, +x: Nat, +l: Yes(Nat.is_le(r, 1n+x)), e: Yes(Nat.is_eq(r, 2n+Nat.add(k, x)))) -> Empty:
  no_lt(1n+x, r, A.lt_of_succ_le(1n+x, r, A.le_trans(2n+x, 2n+Nat.add(k, x), r, A.le_add_l(k, x), eq_ge(r, 2n+Nat.add(k, x), e))), l)

def west_1(+b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +x: Nat, +y: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +h: Yes(T.held(os, cell(b, x, y))), lk: Yes(Nat.is_le(x, U.left(b))), z: Hit(4n+p, 4n+x, 4n+y, 4n+q, G.size(mk))) -> Empty:
  (e, v) = z
  both4(os, b, mk, rot, it, to, ls, p, q, x, y, i, u, h, low_1(p, x, G.size(mk), pt, e), one_row(y, q, G.size(mk), v))

def south_1(+b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +x: Nat, +y: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +h: Yes(T.held(os, cell(b, x, y))), lk: Yes(Nat.is_le(y, U.low(b))), z: Hit(4n+q, 4n+y, 4n+x, 4n+p, G.size(mk))) -> Empty:
  (e, v) = z
  both4(os, b, mk, rot, it, to, ls, p, q, x, y, i, u, h, one_row(x, p, G.size(mk), v), low_1(q, y, G.size(mk), pt, e))

def east_1(+b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +x: Nat, +y: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +h: Yes(T.held(os, cell(b, x, y))), z: Hit(Nat.add(4n+p, G.size(mk)), 5n+x, 4n+y, 4n+q, G.size(mk))) -> Empty:
  (e, v) = z
  both4(os, b, mk, rot, it, to, ls, p, q, x, y, i, u, h, high_1(p, x, G.size(mk), pt, e), one_row(y, q, G.size(mk), v))

def north_1(+b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +x: Nat, +y: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +h: Yes(T.held(os, cell(b, x, y))), z: Hit(Nat.add(4n+q, G.size(mk)), 5n+y, 4n+x, 4n+p, G.size(mk))) -> Empty:
  (e, v) = z
  both4(os, b, mk, rot, it, to, ls, p, q, x, y, i, u, h, one_row(x, p, G.size(mk), v), high_1(q, y, G.size(mk), pt, e))

def first(-A: Data, -B: Data, z: M.Both(A, B)) -> A:
  M.fst(A, B, z)

# Nothing n = 1, 2 or 3 tiles in front of x, y touches the machine.
def front(n: Nat, dir: Game.Rot, +w: G.Block, +b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +x: Nat, +y: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +h: Yes(T.held(os, cell(b, x, y))),
  +sz: {G.size(w) == 1n : Nat}, +r2: Game.Rot, +t2: Maybe<&2, Game.Link>, +lk: Yes(looks(b, x, y, dir)), +n3: Yes(Bool.and(Nat.is_lt(0n, n), Nat.is_le(n, 3n)))) ->
    Yes(V.off_tile(G.outside(w, B.ahead(4n+x, 4n+y, dir, n), r2, t2), U.moved(G.Tile{mk, p, q, rot, it, to, ls}))):
  match n dir:
    case 0n dir:
      Empty.absurd(Yes(V.off_tile(G.outside(w, B.ahead(4n+x, 4n+y, dir, 0n), r2, t2), U.moved(G.Tile{mk, p, q, rot, it, to, ls}))), M.clash(n3))
    case 1n Game.East{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(5n+x, 4n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(5n+x, 4n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(5n+x, 4n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => east_1(b, os, mk, rot, it, to, ls, p, q, x, y, i, pt, u, h, from_right(5n+x, 4n+y, 4n+p, 4n+q, G.size(mk), A.le_trans(Nat.add(p, G.size(mk)), 1n+x, 1n+x, A.le_trans(Nat.add(p, G.size(mk)), right(b), 1n+x, M.fst(Yes(Nat.is_le(Nat.add(p, G.size(mk)), right(b))), Yes(Nat.is_le(Nat.add(q, G.size(mk)), top(b))), far(b, p, q, G.size(mk), i)), lk), A.le_add_l(0n, 1n+x)), f)))))
    case 1n Game.North{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(4n+x, 5n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(4n+x, 5n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(4n+x, 5n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => north_1(b, os, mk, rot, it, to, ls, p, q, x, y, i, pt, u, h, from_above(4n+x, 5n+y, 4n+p, 4n+q, G.size(mk), A.le_trans(Nat.add(q, G.size(mk)), 1n+y, 1n+y, A.le_trans(Nat.add(q, G.size(mk)), top(b), 1n+y, M.snd(Yes(Nat.is_le(Nat.add(p, G.size(mk)), right(b))), Yes(Nat.is_le(Nat.add(q, G.size(mk)), top(b))), far(b, p, q, G.size(mk), i)), lk), A.le_add_l(0n, 1n+y)), f)))))
    case 1n Game.West{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(3n+x, 4n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(3n+x, 4n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(3n+x, 4n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => west_1(b, os, mk, rot, it, to, ls, p, q, x, y, i, pt, u, h, lk, from_left(3n+x, 4n+y, 4n+p, 4n+q, G.size(mk), A.le_lt_trans(3n+x, 3n+p, 4n+p, A.le_trans(3n+x, 3n+x, 3n+p, A.le_add_l(0n, 3n+x), A.le_trans(x, U.left(b), p, lk, U.box_l(b, p, q, G.size(mk), i))), A.lt_succ(3n+p)), f)))))
    case 1n Game.South{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(4n+x, 3n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(4n+x, 3n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(4n+x, 3n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => south_1(b, os, mk, rot, it, to, ls, p, q, x, y, i, pt, u, h, lk, from_below(4n+x, 3n+y, 4n+p, 4n+q, G.size(mk), A.le_lt_trans(3n+y, 3n+q, 4n+q, A.le_trans(3n+y, 3n+y, 3n+q, A.le_add_l(0n, 3n+y), A.le_trans(y, U.low(b), q, lk, U.box_b(b, p, q, G.size(mk), i))), A.lt_succ(3n+q)), f)))))
    case 2n Game.East{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(6n+x, 4n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(6n+x, 4n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(6n+x, 4n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => hit_high(0n, Nat.add(p, G.size(mk)), x, A.le_trans(Nat.add(p, G.size(mk)), right(b), 1n+x, M.fst(Yes(Nat.is_le(Nat.add(p, G.size(mk)), right(b))), Yes(Nat.is_le(Nat.add(q, G.size(mk)), top(b))), far(b, p, q, G.size(mk), i)), lk), first(Yes(Nat.is_eq(Nat.add(4n+p, G.size(mk)), 6n+x)), Yes(R.share(4n+y, 1n, 4n+q, G.size(mk))), from_right(6n+x, 4n+y, 4n+p, 4n+q, G.size(mk), A.le_trans(Nat.add(p, G.size(mk)), 1n+x, 2n+x, A.le_trans(Nat.add(p, G.size(mk)), right(b), 1n+x, M.fst(Yes(Nat.is_le(Nat.add(p, G.size(mk)), right(b))), Yes(Nat.is_le(Nat.add(q, G.size(mk)), top(b))), far(b, p, q, G.size(mk), i)), lk), A.le_add_l(1n, 1n+x)), f))))))
    case 2n Game.North{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(4n+x, 6n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(4n+x, 6n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(4n+x, 6n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => hit_high(0n, Nat.add(q, G.size(mk)), y, A.le_trans(Nat.add(q, G.size(mk)), top(b), 1n+y, M.snd(Yes(Nat.is_le(Nat.add(p, G.size(mk)), right(b))), Yes(Nat.is_le(Nat.add(q, G.size(mk)), top(b))), far(b, p, q, G.size(mk), i)), lk), first(Yes(Nat.is_eq(Nat.add(4n+q, G.size(mk)), 6n+y)), Yes(R.share(4n+x, 1n, 4n+p, G.size(mk))), from_above(4n+x, 6n+y, 4n+p, 4n+q, G.size(mk), A.le_trans(Nat.add(q, G.size(mk)), 1n+y, 2n+y, A.le_trans(Nat.add(q, G.size(mk)), top(b), 1n+y, M.snd(Yes(Nat.is_le(Nat.add(p, G.size(mk)), right(b))), Yes(Nat.is_le(Nat.add(q, G.size(mk)), top(b))), far(b, p, q, G.size(mk), i)), lk), A.le_add_l(1n, 1n+y)), f))))))
    case 2n Game.West{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(2n+x, 4n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(2n+x, 4n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(2n+x, 4n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => hit_low(0n, p, x, A.le_trans(x, U.left(b), p, lk, U.box_l(b, p, q, G.size(mk), i)), first(Yes(Nat.is_eq(4n+p, 3n+x)), Yes(R.share(4n+y, 1n, 4n+q, G.size(mk))), from_left(2n+x, 4n+y, 4n+p, 4n+q, G.size(mk), A.le_lt_trans(2n+x, 3n+p, 4n+p, A.le_trans(2n+x, 3n+x, 3n+p, A.le_add_l(1n, 2n+x), A.le_trans(x, U.left(b), p, lk, U.box_l(b, p, q, G.size(mk), i))), A.lt_succ(3n+p)), f))))))
    case 2n Game.South{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(4n+x, 2n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(4n+x, 2n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(4n+x, 2n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => hit_low(0n, q, y, A.le_trans(y, U.low(b), q, lk, U.box_b(b, p, q, G.size(mk), i)), first(Yes(Nat.is_eq(4n+q, 3n+y)), Yes(R.share(4n+x, 1n, 4n+p, G.size(mk))), from_below(4n+x, 2n+y, 4n+p, 4n+q, G.size(mk), A.le_lt_trans(2n+y, 3n+q, 4n+q, A.le_trans(2n+y, 3n+y, 3n+q, A.le_add_l(1n, 2n+y), A.le_trans(y, U.low(b), q, lk, U.box_b(b, p, q, G.size(mk), i))), A.lt_succ(3n+q)), f))))))
    case 3n Game.East{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(7n+x, 4n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(7n+x, 4n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(7n+x, 4n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => hit_high(1n, Nat.add(p, G.size(mk)), x, A.le_trans(Nat.add(p, G.size(mk)), right(b), 1n+x, M.fst(Yes(Nat.is_le(Nat.add(p, G.size(mk)), right(b))), Yes(Nat.is_le(Nat.add(q, G.size(mk)), top(b))), far(b, p, q, G.size(mk), i)), lk), first(Yes(Nat.is_eq(Nat.add(4n+p, G.size(mk)), 7n+x)), Yes(R.share(4n+y, 1n, 4n+q, G.size(mk))), from_right(7n+x, 4n+y, 4n+p, 4n+q, G.size(mk), A.le_trans(Nat.add(p, G.size(mk)), 1n+x, 3n+x, A.le_trans(Nat.add(p, G.size(mk)), right(b), 1n+x, M.fst(Yes(Nat.is_le(Nat.add(p, G.size(mk)), right(b))), Yes(Nat.is_le(Nat.add(q, G.size(mk)), top(b))), far(b, p, q, G.size(mk), i)), lk), A.le_add_l(2n, 1n+x)), f))))))
    case 3n Game.North{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(4n+x, 7n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(4n+x, 7n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(4n+x, 7n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => hit_high(1n, Nat.add(q, G.size(mk)), y, A.le_trans(Nat.add(q, G.size(mk)), top(b), 1n+y, M.snd(Yes(Nat.is_le(Nat.add(p, G.size(mk)), right(b))), Yes(Nat.is_le(Nat.add(q, G.size(mk)), top(b))), far(b, p, q, G.size(mk), i)), lk), first(Yes(Nat.is_eq(Nat.add(4n+q, G.size(mk)), 7n+y)), Yes(R.share(4n+x, 1n, 4n+p, G.size(mk))), from_above(4n+x, 7n+y, 4n+p, 4n+q, G.size(mk), A.le_trans(Nat.add(q, G.size(mk)), 1n+y, 3n+y, A.le_trans(Nat.add(q, G.size(mk)), top(b), 1n+y, M.snd(Yes(Nat.is_le(Nat.add(p, G.size(mk)), right(b))), Yes(Nat.is_le(Nat.add(q, G.size(mk)), top(b))), far(b, p, q, G.size(mk), i)), lk), A.le_add_l(2n, 1n+y)), f))))))
    case 3n Game.West{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(1n+x, 4n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(1n+x, 4n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(1n+x, 4n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => hit_low(1n, p, x, A.le_trans(x, U.left(b), p, lk, U.box_l(b, p, q, G.size(mk), i)), first(Yes(Nat.is_eq(4n+p, 2n+x)), Yes(R.share(4n+y, 1n, 4n+q, G.size(mk))), from_left(1n+x, 4n+y, 4n+p, 4n+q, G.size(mk), A.le_lt_trans(1n+x, 3n+p, 4n+p, A.le_trans(1n+x, 3n+x, 3n+p, A.le_add_l(2n, 1n+x), A.le_trans(x, U.left(b), p, lk, U.box_l(b, p, q, G.size(mk), i))), A.lt_succ(3n+p)), f))))))
    case 3n Game.South{}:
      T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way(4n+x, 1n+y, G.size(w), 4n+p, 4n+q, G.size(mk)))),
        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way(4n+x, 1n+y, _, 4n+p, 4n+q, G.size(mk)))));
         T.not_i(B.is_side(U.way(4n+x, 1n+y, 1n, 4n+p, 4n+q, G.size(mk))), f => hit_low(1n, q, y, A.le_trans(y, U.low(b), q, lk, U.box_b(b, p, q, G.size(mk), i)), first(Yes(Nat.is_eq(4n+q, 2n+y)), Yes(R.share(4n+x, 1n, 4n+p, G.size(mk))), from_below(4n+x, 1n+y, 4n+p, 4n+q, G.size(mk), A.le_lt_trans(1n+y, 3n+q, 4n+q, A.le_trans(1n+y, 3n+y, 3n+q, A.le_add_l(2n, 1n+y), A.le_trans(y, U.low(b), q, lk, U.box_b(b, p, q, G.size(mk), i))), A.lt_succ(3n+q)), f))))))
    case 4n+k dir:
      Empty.absurd(Yes(V.off_tile(G.outside(w, B.ahead(4n+x, 4n+y, dir, 4n+k), r2, t2), U.moved(G.Tile{mk, p, q, rot, it, to, ls}))), M.clash(n3))
