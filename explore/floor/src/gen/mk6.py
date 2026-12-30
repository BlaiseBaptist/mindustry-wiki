S='/tmp/claude-0/s/185001171811/scratchpad/'
s='''import Base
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
'''
# direction lemmas
s=s.replace("def far(","""def right(b: B.Bounds) -> Nat:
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

def far(""",1)
s+='''
# A machine from p on, t long, and a place x with p <= x. The place next to
# the box on the low side is x - 1, or lies further out.
def low_1(+p: Nat, +x: Nat, +t: Nat, +pt: Yes(Nat.is_lt(0n, t)), +e: Yes(Nat.is_eq(p, x))) -> M.Both(Yes(Nat.is_le(p, x)), Yes(Nat.is_lt(x, Nat.add(p, t)))):
  (eq_le(p, x, e), A.le_lt_trans(x, p, Nat.add(p, t), eq_ge(p, x, e), A.lt_of_succ_le(p, Nat.add(p, t), grow(p, t, pt))))

def high_1(+p: Nat, +x: Nat, +t: Nat, +pt: Yes(Nat.is_lt(0n, t)), +e: Yes(Nat.is_eq(Nat.add(p, t), 1n+x))) -> M.Both(Yes(Nat.is_le(p, x)), Yes(Nat.is_lt(x, Nat.add(p, t)))):
  (A.le_trans(1n+p, Nat.add(p, t), 1n+x, grow(p, t, pt), eq_le(Nat.add(p, t), 1n+x, e)), A.lt_of_succ_le(x, Nat.add(p, t), eq_ge(Nat.add(p, t), 1n+x, e)))

def both4(+os: +List<R.Sq>, +b: B.Bounds, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +x: Nat, +y: Nat, +i: Yes(U.within(b, p, q, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +h: Yes(T.held(os, cell(b, x, y))), a: M.Both(Yes(Nat.is_le(p, x)), Yes(Nat.is_lt(x, Nat.add(p, G.size(mk))))), c: M.Both(Yes(Nat.is_le(q, y)), Yes(Nat.is_lt(y, Nat.add(q, G.size(mk)))))) -> Empty:
  (a1, a2) = a
  (c1, c2) = c
  not_there(b, os, mk, rot, it, to, ls, p, q, x, y, i, u, h, a1, a2, c1, c2)

'''
s=s.replace("def low_1(","""def grow(+p: Nat, t: Nat, pt: Yes(Nat.is_lt(0n, t))) -> Yes(Nat.is_le(1n+p, Nat.add(p, t))):
  match t:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(1n+p, Nat.add(p, 0n))), M.clash(pt))
    case 1n++q:
      %Equal.sym(Nat, Nat.add(p, 1n+q), 1n+Nat.add(p, q), A.add_succ(p, q)) : Yes(Nat.is_le(1n+p, _))
      A.le_add_r(p, q)

def low_1(""",1)
ARGS="b, os, mk, rot, it, to, ls, p, q, x, y, i, pt, u, h, lk"
SIG="+b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +x: Nat, +y: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),\n  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +h: Yes(T.held(os, cell(b, x, y)))"
B4="both4(os, b, mk, rot, it, to, ls, p, q, x, y, i, u, h, "
s+=f'''
def hit_low(+k: Nat, +p: Nat, +x: Nat, +l: Yes(Nat.is_le(x, p)), e: Yes(Nat.is_eq(1n+Nat.add(k, p), x))) -> Empty:
  no_lt(p, x, A.lt_of_succ_le(p, x, A.le_trans(1n+p, 1n+Nat.add(k, p), x, A.le_add_l(k, p), eq_le(1n+Nat.add(k, p), x, e))), l)

def hit_high(+k: Nat, +r: Nat, +x: Nat, +l: Yes(Nat.is_le(r, 1n+x)), e: Yes(Nat.is_eq(r, 2n+Nat.add(k, x)))) -> Empty:
  no_lt(1n+x, r, A.lt_of_succ_le(1n+x, r, A.le_trans(2n+x, 2n+Nat.add(k, x), r, A.le_add_l(k, x), eq_ge(r, 2n+Nat.add(k, x), e))), l)

def west_1({SIG}, lk: Yes(Nat.is_le(x, U.left(b))), z: Hit(4n+p, 4n+x, 4n+y, 4n+q, G.size(mk))) -> Empty:
  (e, v) = z
  {B4}low_1(p, x, G.size(mk), pt, e), one_row(y, q, G.size(mk), v))

def south_1({SIG}, lk: Yes(Nat.is_le(y, U.low(b))), z: Hit(4n+q, 4n+y, 4n+x, 4n+p, G.size(mk))) -> Empty:
  (e, v) = z
  {B4}one_row(x, p, G.size(mk), v), low_1(q, y, G.size(mk), pt, e))

def east_1({SIG}, z: Hit(Nat.add(4n+p, G.size(mk)), 5n+x, 4n+y, 4n+q, G.size(mk))) -> Empty:
  (e, v) = z
  {B4}high_1(p, x, G.size(mk), pt, e), one_row(y, q, G.size(mk), v))

def north_1({SIG}, z: Hit(Nat.add(4n+q, G.size(mk)), 5n+y, 4n+x, 4n+p, G.size(mk))) -> Empty:
  (e, v) = z
  {B4}one_row(x, p, G.size(mk), v), high_1(q, y, G.size(mk), pt, e))

def first(-A: Data, -B: Data, z: M.Both(A, B)) -> A:
  M.fst(A, B, z)

# Nothing n = 1, 2 or 3 tiles in front of x, y touches the machine.
def front(n: Nat, dir: Game.Rot, +w: G.Block, {SIG},
  +sz: {{G.size(w) == 1n : Nat}}, +r2: Game.Rot, +t2: Maybe<&2, Game.Link>, +lk: Yes(looks(b, x, y, dir)), +n3: Yes(Bool.and(Nat.is_lt(0n, n), Nat.is_le(n, 3n)))) ->
    Yes(V.off_tile(G.outside(w, B.ahead(4n+x, 4n+y, dir, n), r2, t2), U.moved(G.Tile{{mk, p, q, rot, it, to, ls}}))):
  match n dir:
'''
def body(dir,n):
    X={'East':f"{n+4}n+x",'West':f"{4-n}n+x",'North':"4n+x",'South':"4n+x"}[dir]; Y={'North':f"{n+4}n+y",'South':f"{4-n}n+y",'East':"4n+y",'West':"4n+y"}[dir]
    s0="G.size(mk)"
    a=f"T.or_r(Bool.not(L.is_port(w)), Bool.not(B.is_side(U.way({X}, {Y}, G.size(w), 4n+p, 4n+q, {s0}))),\n        (%Equal.sym(Nat, G.size(w), 1n, sz) : Yes(Bool.not(B.is_side(U.way({X}, {Y}, _, 4n+p, 4n+q, {s0}))));\n         T.not_i(B.is_side(U.way({X}, {Y}, 1n, 4n+p, 4n+q, {s0})), f => "
    fa="far(b, p, q, G.size(mk), i)"
    FA=f"M.fst(Yes(Nat.is_le(Nat.add(p, {s0}), right(b))), Yes(Nat.is_le(Nat.add(q, {s0}), top(b))), {fa})"
    FB=f"M.snd(Yes(Nat.is_le(Nat.add(p, {s0}), right(b))), Yes(Nat.is_le(Nat.add(q, {s0}), top(b))), {fa})"
    if dir=='West':
        le=f"A.le_trans(x, U.left(b), p, lk, U.box_l(b, p, q, {s0}, i))"
        lt=f"A.le_lt_trans({4-n}n+x, 3n+p, 4n+p, A.le_trans({4-n}n+x, 3n+x, 3n+p, A.le_add_l({n-1}n, {4-n}n+x), {le}), A.lt_succ(3n+p))"
        h=f"from_left({X}, {Y}, 4n+p, 4n+q, {s0}, {lt}, f)"
        r=f"west_1({ARGS}, {h})" if n==1 else f"hit_low({n-2}n, p, x, {le}, first(Yes(Nat.is_eq(4n+p, {5-n}n+x)), Yes(R.share(4n+y, 1n, 4n+q, {s0})), {h}))"
    if dir=='South':
        le=f"A.le_trans(y, U.low(b), q, lk, U.box_b(b, p, q, {s0}, i))"
        lt=f"A.le_lt_trans({4-n}n+y, 3n+q, 4n+q, A.le_trans({4-n}n+y, 3n+y, 3n+q, A.le_add_l({n-1}n, {4-n}n+y), {le}), A.lt_succ(3n+q))"
        h=f"from_below({X}, {Y}, 4n+p, 4n+q, {s0}, {lt}, f)"
        r=f"south_1({ARGS}, {h})" if n==1 else f"hit_low({n-2}n, q, y, {le}, first(Yes(Nat.is_eq(4n+q, {5-n}n+y)), Yes(R.share(4n+x, 1n, 4n+p, {s0})), {h}))"
    if dir=='East':
        le=f"A.le_trans(Nat.add(p, {s0}), right(b), 1n+x, {FA}, lk)"
        l2=f"A.le_trans(Nat.add(p, {s0}), 1n+x, {n}n+x, {le}, A.le_add_l({n-1}n, 1n+x))"
        h=f"from_right({X}, {Y}, 4n+p, 4n+q, {s0}, {l2}, f)"
        r=f"east_1({ARGS[:-4]}, {h})" if n==1 else f"hit_high({n-2}n, Nat.add(p, {s0}), x, {le}, first(Yes(Nat.is_eq(Nat.add(4n+p, {s0}), {X})), Yes(R.share(4n+y, 1n, 4n+q, {s0})), {h}))"
    if dir=='North':
        le=f"A.le_trans(Nat.add(q, {s0}), top(b), 1n+y, {FB}, lk)"
        l2=f"A.le_trans(Nat.add(q, {s0}), 1n+y, {n}n+y, {le}, A.le_add_l({n-1}n, 1n+y))"
        h=f"from_above({X}, {Y}, 4n+p, 4n+q, {s0}, {l2}, f)"
        r=f"north_1({ARGS[:-4]}, {h})" if n==1 else f"hit_high({n-2}n, Nat.add(q, {s0}), y, {le}, first(Yes(Nat.is_eq(Nat.add(4n+q, {s0}), {Y})), Yes(R.share(4n+x, 1n, 4n+p, {s0})), {h}))"
    return a+r+")))"
DIRS=['East','North','West','South']
s+=f"    case 0n dir:\n      Empty.absurd(Yes(V.off_tile(G.outside(w, B.ahead(4n+x, 4n+y, dir, 0n), r2, t2), U.moved(G.Tile{{mk, p, q, rot, it, to, ls}}))), M.clash(n3))\n"
for n in(1,2,3):
    for d in DIRS:
        s+=f"    case {n}n Game.{d}{{}}:\n      {body(d,n)}\n"
s+=f"    case 4n+k dir:\n      Empty.absurd(Yes(V.off_tile(G.outside(w, B.ahead(4n+x, 4n+y, dir, 4n+k), r2, t2), U.moved(G.Tile{{mk, p, q, rot, it, to, ls}}))), M.clash(n3))\n"
open('/home/user/mindustry-wiki/explore/floor/src/FloorRim.src','w').write(s)
