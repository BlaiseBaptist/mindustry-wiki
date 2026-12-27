import Base
import ./Game.bend as Game
import ./Arith.bend as A
import ./Bytes.bend as Y
import ./Place.bend as P
import ./Price.bend as Price
import ./Schematic.bend as S
import ./Zlib.bend as Z
import ./Lift.bend as Lift
import ./Overlap.bend as O
import ./Msch.bend as M
import ../Objective.bend as Laws
import ../Generate.bend as G
import ../Inventory.bend as I
import ../Optimize.bend as Opt

# Msch.generate_all without its bound on the seed's area.
#
# Msch searches layouts whose tight box fits 128 by 128, and a rival that
# builds a longer box loses only to a seed of total area at most 128. Here the
# normal form may be long too. Its header is the tight box cut down to 128 per
# side, which the reader accepts, and its tiles sit past the header, as the
# game allows. The file stores each coordinate less 2^15, so a box up to 2^16
# per side fits the signed shorts of Point2. No file holds more: every tile of
# a file is a short, so its tiles lie within 2^16 of each other (`band`). Every
# file that decodes and holds a block therefore builds a `valid` layout, and
# `generate_all` needs no `small`.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# Big constants
# -------------
#
# Nothing here names 2^15 or 2^16 as a number: the checker would expand it in
# unary. Bounds are Y.fit tests, which halve, and the file's shift is computed
# from the layout.

# Signed arithmetic
# -----------------

def cancel_r(+a: Nat, +b: Nat, +c: Nat, e: {Nat.add(a, c) == Nat.add(b, c) : Nat}) -> {a == b : Nat}:
  A.add_cancel_l(c, a, b,
    Equal.trans(Nat, Nat.add(c, a), Nat.add(a, c), Nat.add(c, b), A.add_comm(c, a),
      Equal.trans(Nat, Nat.add(a, c), Nat.add(b, c), Nat.add(c, b), e, A.add_comm(b, c))))

def neg_rel_le(d: Nat, +x: Nat) -> Yes(Nat.is_le(S.neg(S.rel(d, x)), d)):
  match d:
    case 0n:
      {==}
    case 1n++p:
      match x:
        case 0n:
          A.le_refl(p)
        case 1n++q:
          A.le_trans(S.neg(S.rel(p, q)), p, 1n+p, neg_rel_le(p, q), A.le_succ(p))

def neg_rel_zero(d: Nat) -> {d == S.neg(S.rel(d, 0n)) : Nat}:
  match d:
    case 0n:
      {==}
    case 1n+p:
      {==}

# Sliding back by d undoes rel(d, x).
def slide_rel(+d: Nat, +x: Nat) -> {x == S.slide(d, S.rel(d, x)) : Nat}:
  +s = S.rel(d, x)
  Equal.sym(Nat, S.slide(d, s), x, cancel_r(S.slide(d, s), x, S.neg(s),
    Equal.trans(Nat, Nat.add(S.slide(d, s), S.neg(s)), Nat.add(d, S.pos(s)), Nat.add(x, S.neg(s)),
      S.slide_value(d, s, neg_rel_le(d, x)),
      Equal.trans(Nat, Nat.add(d, S.pos(s)), Nat.add(S.pos(s), d), Nat.add(x, S.neg(s)),
        A.add_comm(d, S.pos(s)), S.rel_value(d, x)))))

# (p1 + p2) + d = u + (n1 + n2), from p1 + d = x + n1 and p2 + x = u + n2.
def plus_sum(+p1: Nat, +n1: Nat, +p2: Nat, +n2: Nat, +d: Nat, +x: Nat, +u: Nat,
    e1: {Nat.add(p1, d) == Nat.add(x, n1) : Nat}, e2: {Nat.add(p2, x) == Nat.add(u, n2) : Nat}) ->
    {Nat.add(Nat.add(p1, p2), d) == Nat.add(u, Nat.add(n1, n2)) : Nat}:
  %A.add_comm(p2, p1) : {Nat.add(_, d) == Nat.add(u, Nat.add(n1, n2)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(p2, p1), d), Nat.add(p2, Nat.add(p1, d)), A.add_assoc(p2, p1, d)) :
    {_ == Nat.add(u, Nat.add(n1, n2)) : Nat}
  %Equal.sym(Nat, Nat.add(p1, d), Nat.add(x, n1), e1) : {Nat.add(p2, _) == Nat.add(u, Nat.add(n1, n2)) : Nat}
  %A.add_assoc(p2, x, n1) : {_ == Nat.add(u, Nat.add(n1, n2)) : Nat}
  %Equal.sym(Nat, Nat.add(p2, x), Nat.add(u, n2), e2) : {Nat.add(_, n1) == Nat.add(u, Nat.add(n1, n2)) : Nat}
  %A.add_comm(n2, n1) : {Nat.add(Nat.add(u, n2), n1) == Nat.add(u, _) : Nat}
  A.add_assoc(u, n2, n1)

# (x - d) + (u - x) = u - d
def plus_rels(+d: Nat, +x: Nat, +u: Nat) -> {S.rel(d, u) == S.plus(S.rel(d, x), S.rel(x, u)) : Y.Signed}:
  +s = S.rel(d, x)
  +t = S.rel(x, u)
  Equal.sym(Y.Signed, S.plus(s, t), S.rel(d, u),
    S.rel_cross(Nat.add(S.neg(s), S.neg(t)), Nat.add(S.pos(s), S.pos(t)), d, u,
      plus_sum(S.pos(s), S.neg(s), S.pos(t), S.neg(t), d, x, u, S.rel_value(d, x), S.rel_value(x, u))))

# a + c < b + c gives a < b.
def lt_cancel_by(+a: Nat, +b: Nat, +c: Nat, o: Yes(Nat.is_lt(a, b)) | Yes(Nat.is_le(b, a)),
    e: Yes(Nat.is_lt(Nat.add(a, c), Nat.add(b, c)))) -> Yes(Nat.is_lt(a, b)):
  match o:
    case Inl{lt}:
      lt
    case Inr{ge}:
      Empty.absurd(Yes(Nat.is_lt(a, b)),
        A.lt_not_le(Nat.add(a, c), Nat.add(b, c), e, A.add_le_add_r(b, a, c, ge)))

def lt_cancel_r(+a: Nat, +b: Nat, +c: Nat, e: Yes(Nat.is_lt(Nat.add(a, c), Nat.add(b, c)))) ->
    Yes(Nat.is_lt(a, b)):
  lt_cancel_by(a, b, c, A.lt_or_ge(a, b), e)

def rel_self(x: Nat) -> {Y.Plus{0n} == S.rel(x, x) : Y.Signed}:
  match x:
    case 0n:
      {==}
    case 1n+p:
      rel_self(p)

def le_cancel_by(+a: Nat, +b: Nat, +c: Nat, o: Yes(Nat.is_le(a, b)) | Yes(Nat.is_lt(b, a)),
    e: Yes(Nat.is_le(Nat.add(a, c), Nat.add(b, c)))) -> Yes(Nat.is_le(a, b)):
  match o:
    case Inl{le}:
      le
    case Inr{gt}:
      Empty.absurd(Yes(Nat.is_le(a, b)),
        A.lt_not_le(Nat.add(b, c), Nat.add(a, c), A.add_lt_add_r(b, a, c, gt), e))

def le_cancel_r(+a: Nat, +b: Nat, +c: Nat, e: Yes(Nat.is_le(Nat.add(a, c), Nat.add(b, c)))) ->
    Yes(Nat.is_le(a, b)):
  le_cancel_by(a, b, c, A.le_or_gt(a, b), e)

# Halves
# ------

# floor(m / 2) + ceil(m / 2) = m
def half_sum(m: Nat) -> {Nat.add(Y.half(m), Y.half(1n+m)) == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      match p:
        case 0n:
          {==}
        case 1n++q:
          %Equal.sym(Nat, Nat.add(Y.half(q), 1n+Y.half(1n+q)), 1n+Nat.add(Y.half(q), Y.half(1n+q)),
            A.add_succ(Y.half(q), Y.half(1n+q))) : {1n+_ == 2n+q : Nat}
          Equal.cong(Nat, Nat, z => 2n+z, Nat.add(Y.half(q), Y.half(1n+q)), q, half_sum(q))

def half_succ(m: Nat) -> Yes(Nat.is_le(Y.half(1n+m), 1n+Y.half(m))):
  match m:
    case 0n:
      {==}
    case 1n+p:
      match p:
        case 0n:
          {==}
        case 1n+q:
          half_succ(q)

# The file's coordinates
# ----------------------

# With c = ceil(m / 2), every x <= m less c is a short when m < 2^16.
def short_at(s: Y.Signed, +m: Nat, +x: Nat,
    e: {Nat.add(S.pos(s), Y.half(1n+m)) == Nat.add(x, S.neg(s)) : Nat},
    le: Yes(Nat.is_le(x, m)), ok: Yes(Y.fit(16n, m))) -> Yes(S.short_fits(s)):
  match s:
    case Y.Plus{+n}:
      Y.fits_le(15n, n, Y.half(m),
        le_cancel_r(n, Y.half(m), Y.half(1n+m),
          %Equal.sym(Nat, Nat.add(Y.half(m), Y.half(1n+m)), m, half_sum(m)) :
            Yes(Nat.is_le(Nat.add(n, Y.half(1n+m)), _))
          %Equal.sym(Nat, Nat.add(n, Y.half(1n+m)), x,
            Equal.trans(Nat, Nat.add(n, Y.half(1n+m)), Nat.add(x, 0n), x, e, A.add_zero(x))) :
            Yes(Nat.is_le(_, m))
          le),
        ok)
    case Y.Minus{+n}:
      Y.fits_le(15n, n, Y.half(m),
        A.le_trans(1n+n, Y.half(1n+m), 1n+Y.half(m),
          %Equal.sym(Nat, Y.half(1n+m), Nat.add(x, 1n+n), e) : Yes(Nat.is_le(1n+n, _))
          A.le_add_l(x, 1n+n),
          half_succ(m)),
        ok)

def short_mid(+m: Nat, +x: Nat, le: Yes(Nat.is_le(x, m)), ok: Yes(Y.fit(16n, m))) ->
    Yes(S.short_fits(S.rel(Y.half(1n+m), x))):
  short_at(S.rel(Y.half(1n+m), x), m, x, S.rel_value(Y.half(1n+m), x), le, ok)

# Tiles and their bounds
# ----------------------

# The last start of a tile on axis a; 0 for none.
def top(ts: +List<Game.Tile>, +a: P.Axis) -> Nat:
  match ts:
    case Nil{}:
      0n
    case +t <> us:
      Nat.max(P.pos(a, t), top(us, a))

# Every tile starts at m or earlier.
def atmost(ts: +List<Game.Tile>, +a: P.Axis, +m: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> us:
      Bool.and(Nat.is_le(P.pos(a, t), m), atmost(us, a, m))

# Every tile starts within 2^16 of the origin.
def fits16(ts: +List<Game.Tile>, +a: P.Axis) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> us:
      Bool.and(Y.fit(16n, P.pos(a, t)), fits16(us, a))

# Every tile starts within 2^16 of b.
def near(ts: +List<Game.Tile>, +a: P.Axis, +b: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> us:
      Bool.and(Y.fit(16n, Nat.sub(P.pos(a, t), b)), near(us, a, b))

# The links of a tile as a file holds them: Msch.wired, and each a short away.
def aims(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{b, +x, +y, r, ls}:
      S.aims_ok(b, S.offsets(x, y, ls))

def all_aims(ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case t <> us:
      Bool.and(aims(t), all_aims(us))

def atmost_up(ts: +List<Game.Tile>, +a: P.Axis, +m: Nat, +n: Nat, +le: Yes(Nat.is_le(m, n)),
    +e: Yes(atmost(ts, a, m))) -> Yes(atmost(ts, a, n)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      Y.both(Nat.is_le(P.pos(a, t), n), atmost(us, a, n),
        A.le_trans(P.pos(a, t), m, n, Y.and_left(Nat.is_le(P.pos(a, t), m), atmost(us, a, m), e), le),
        atmost_up(us, a, m, n, le, Y.and_right(Nat.is_le(P.pos(a, t), m), atmost(us, a, m), e)))

def top_atmost(ts: +List<Game.Tile>, +a: P.Axis) -> Yes(atmost(ts, a, top(ts, a))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      Y.both(Nat.is_le(P.pos(a, t), top(t <> us, a)), atmost(us, a, top(t <> us, a)),
        P.max_ge_l(P.pos(a, t), top(us, a)),
        atmost_up(us, a, top(us, a), Nat.max(P.pos(a, t), top(us, a)), P.max_ge_r(P.pos(a, t), top(us, a)),
          top_atmost(us, a)))

def fit_max(+k: Nat, +a: Nat, +b: Nat, c: {Nat.max(a, b) == a : Nat} | {Nat.max(a, b) == b : Nat},
    x: Yes(Y.fit(k, a)), y: Yes(Y.fit(k, b))) -> Yes(Y.fit(k, Nat.max(a, b))):
  match c:
    case Inl{e}:
      %Equal.sym(Nat, Nat.max(a, b), a, e) : Yes(Y.fit(k, _))
      x
    case Inr{e}:
      %Equal.sym(Nat, Nat.max(a, b), b, e) : Yes(Y.fit(k, _))
      y

def top_fits(ts: +List<Game.Tile>, +a: P.Axis, +e: Yes(fits16(ts, a))) -> Yes(Y.fit(16n, top(ts, a))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      fit_max(16n, P.pos(a, t), top(us, a), P.max_is(P.pos(a, t), top(us, a)),
        Y.and_left(Y.fit(16n, P.pos(a, t)), fits16(us, a), e),
        top_fits(us, a, Y.and_right(Y.fit(16n, P.pos(a, t)), fits16(us, a), e)))

# The encoding
# ------------

# Half of the last start, rounded up: the file stores each coordinate less it.
def mid(+ts: +List<Game.Tile>, +a: P.Axis) -> Nat:
  Y.half(1n+top(ts, a))

def wmark(+mx: Nat, +my: Nat, t: Game.Tile) -> S.Mark:
  match t:
    case Game.Tile{b, +x, +y, r, ls}:
      S.Mark{b, Y.Two{S.rel(mx, x), S.rel(my, y)}, r, S.offsets(x, y, ls)}

def wmarks(+mx: Nat, +my: Nat, ts: +List<Game.Tile>) -> +List<S.Mark>:
  match ts:
    case Nil{}:
      Nil{}
    case t <> more:
      wmark(mx, my, t) <> wmarks(mx, my, more)

def wprint(l: Game.Layout) -> S.Print:
  match l:
    case Game.Layout{w, h, +ts}:
      S.Print{w, h, wmarks(mid(ts, P.X{}), mid(ts, P.Y{}), ts)}

# Like Msch.encode, with the coordinates of wprint.
def wencode(l: Game.Layout) -> +List<U32>:
  Y.cat(M.magic(), 1 <> Z.stored(S.write_print(wprint(l))))

# The layouts wencode writes back exactly: the header within 128, every tile
# within 2^16 of the origin and some at 0 on each axis, links as in a file, no
# overlap.
def wfits(+l: Game.Layout) -> Bool:
  match l:
    case Game.Layout{+w, +h, +ts}:
      Bool.and(Nat.is_le(w, 128n), Bool.and(Nat.is_le(h, 128n), Bool.and(S.few(S.many(Game.Tile, ts)),
      Bool.and(all_aims(ts), Bool.and(fits16(ts, P.X{}), Bool.and(fits16(ts, P.Y{}),
      Bool.and(P.filled(ts), Bool.and(Nat.is_eq(P.low(ts, P.X{}), 0n), Bool.and(Nat.is_eq(P.low(ts, P.Y{}), 0n),
        P.separate(ts))))))))))

# The marks are in range
# ----------------------

def wmarks_many(+mx: Nat, +my: Nat, ts: +List<Game.Tile>) ->
    {S.many(S.Mark, wmarks(mx, my, ts)) == S.many(Game.Tile, ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case t <> +more:
      A.succ_cong(S.many(S.Mark, wmarks(mx, my, more)), S.many(Game.Tile, more), wmarks_many(mx, my, more))

def wmarks_ok(us: +List<Game.Tile>, +mx: Nat, +my: Nat, +ax: Yes(atmost(us, P.X{}, mx)),
    +ay: Yes(atmost(us, P.Y{}, my)), +fx: Yes(Y.fit(16n, mx)), +fy: Yes(Y.fit(16n, my)),
    +am: Yes(all_aims(us))) ->
    Yes(S.marks_ok(wmarks(Y.half(1n+mx), Y.half(1n+my), us))):
  match us:
    case Nil{}:
      {==}
    case Game.Tile{+b, +x, +y, +r, +ls} <> +more:
      +cx = Y.half(1n+mx)
      +cy = Y.half(1n+my)
      +o = S.offsets(x, y, ls)
      Y.both(S.mark_ok(S.Mark{b, Y.Two{S.rel(cx, x), S.rel(cy, y)}, r, o}), S.marks_ok(wmarks(cx, cy, more)),
        Y.both(S.point_fits(Y.Two{S.rel(cx, x), S.rel(cy, y)}), S.aims_ok(b, o),
          Y.both(S.short_fits(S.rel(cx, x)), S.short_fits(S.rel(cy, y)),
            short_mid(mx, x, Y.and_left(Nat.is_le(x, mx), atmost(more, P.X{}, mx), ax), fx),
            short_mid(my, y, Y.and_left(Nat.is_le(y, my), atmost(more, P.Y{}, my), ay), fy)),
          Y.and_left(S.aims_ok(b, o), all_aims(more), am)),
        wmarks_ok(more, mx, my, Y.and_right(Nat.is_le(x, mx), atmost(more, P.X{}, mx), ax),
          Y.and_right(Nat.is_le(y, my), atmost(more, P.Y{}, my), ay), fx, fy,
          Y.and_right(S.aims_ok(b, o), all_aims(more), am)))

# Settling finds the shift again
# ------------------------------

def links_clear_x(+m: Nat, +ay: Y.Signed, +x: Nat, +y: Nat, ls: +List<Game.Link>) ->
    Yes(S.links_clear(S.X{}, m, Y.Two{S.rel(m, x), ay}, S.offsets(x, y, ls))):
  match ls:
    case Nil{}:
      {==}
    case Game.Link{+u, +v} <> +t:
      +rest = S.links_clear(S.X{}, m, Y.Two{S.rel(m, x), ay}, S.offsets(x, y, t))
      %plus_rels(m, x, u) : Yes(Bool.and(Nat.is_le(S.neg(_), m), rest))
      Y.both(Nat.is_le(S.neg(S.rel(m, u)), m), rest, neg_rel_le(m, u), links_clear_x(m, ay, x, y, t))

def links_clear_y(+m: Nat, +ax: Y.Signed, +x: Nat, +y: Nat, ls: +List<Game.Link>) ->
    Yes(S.links_clear(S.Y{}, m, Y.Two{ax, S.rel(m, y)}, S.offsets(x, y, ls))):
  match ls:
    case Nil{}:
      {==}
    case Game.Link{+u, +v} <> +t:
      +rest = S.links_clear(S.Y{}, m, Y.Two{ax, S.rel(m, y)}, S.offsets(x, y, t))
      %plus_rels(m, y, v) : Yes(Bool.and(Nat.is_le(S.neg(_), m), rest))
      Y.both(Nat.is_le(S.neg(S.rel(m, v)), m), rest, neg_rel_le(m, v), links_clear_y(m, ax, x, y, t))

def clear_x(+mx: Nat, +my: Nat, ts: +List<Game.Tile>) -> Yes(S.clear(S.X{}, mx, wmarks(mx, my, ts))):
  match ts:
    case Nil{}:
      {==}
    case Game.Tile{+b, +x, +y, +r, +ls} <> +more:
      +at = {Y.Two{S.rel(mx, x), S.rel(my, y)} : Y.Two<Y.Signed>}
      +links = S.links_clear(S.X{}, mx, at, S.offsets(x, y, ls))
      Y.both(Bool.and(Nat.is_le(S.neg(S.rel(mx, x)), mx), links), S.clear(S.X{}, mx, wmarks(mx, my, more)),
        Y.both(Nat.is_le(S.neg(S.rel(mx, x)), mx), links, neg_rel_le(mx, x),
          links_clear_x(mx, S.rel(my, y), x, y, ls)),
        clear_x(mx, my, more))

def clear_y(+mx: Nat, +my: Nat, ts: +List<Game.Tile>) -> Yes(S.clear(S.Y{}, my, wmarks(mx, my, ts))):
  match ts:
    case Nil{}:
      {==}
    case Game.Tile{+b, +x, +y, +r, +ls} <> +more:
      +at = {Y.Two{S.rel(mx, x), S.rel(my, y)} : Y.Two<Y.Signed>}
      +links = S.links_clear(S.Y{}, my, at, S.offsets(x, y, ls))
      Y.both(Bool.and(Nat.is_le(S.neg(S.rel(my, y)), my), links), S.clear(S.Y{}, my, wmarks(mx, my, more)),
        Y.both(Nat.is_le(S.neg(S.rel(my, y)), my), links, neg_rel_le(my, y),
          links_clear_y(my, S.rel(mx, x), x, y, ls)),
        clear_y(mx, my, more))

def depth_has(+a: S.Axis, +mx: Nat, +my: Nat, ts: +List<Game.Tile>, +t: Game.Tile, h: P.Has(t, ts)) ->
    Yes(Nat.is_le(S.mark_depth(a, wmark(mx, my, t)), S.depth(a, wmarks(mx, my, ts)))):
  match ts:
    case Nil{}:
      match h:
    case +u <> +us:
      match h:
        case Inl{e}:
          +rest = S.depth(a, wmarks(mx, my, us))
          %Equal.sym(Game.Tile, t, u, e) : Yes(Nat.is_le(S.mark_depth(a, wmark(mx, my, _)), Nat.max(S.mark_depth(a, wmark(mx, my, u)), rest)))
          S.le_max_l(S.mark_depth(a, wmark(mx, my, u)), rest)
        case Inr{n}:
          +rest = S.depth(a, wmarks(mx, my, us))
          A.le_trans(S.mark_depth(a, wmark(mx, my, t)), rest, Nat.max(S.mark_depth(a, wmark(mx, my, u)), rest),
            depth_has(a, mx, my, us, t, n), S.le_max_r(S.mark_depth(a, wmark(mx, my, u)), rest))

def mark_neg_x(+mx: Nat, +my: Nat, t: Game.Tile) ->
    Yes(Nat.is_le(S.neg(S.rel(mx, P.pos(P.X{}, t))), S.mark_depth(S.X{}, wmark(mx, my, t)))):
  match t:
    case Game.Tile{b, +x, +y, r, +ls}:
      S.le_max_l(S.neg(S.rel(mx, x)),
        S.links_depth(S.X{}, Y.Two{S.rel(mx, x), S.rel(my, y)}, S.offsets(x, y, ls)))

def mark_neg_y(+mx: Nat, +my: Nat, t: Game.Tile) ->
    Yes(Nat.is_le(S.neg(S.rel(my, P.pos(P.Y{}, t))), S.mark_depth(S.Y{}, wmark(mx, my, t)))):
  match t:
    case Game.Tile{b, +x, +y, r, +ls}:
      S.le_max_l(S.neg(S.rel(my, y)),
        S.links_depth(S.Y{}, Y.Two{S.rel(mx, x), S.rel(my, y)}, S.offsets(x, y, ls)))

# A tile at 0 sets the depth to the whole shift.
def depth_x_at(+mx: Nat, +my: Nat, +ts: +List<Game.Tile>, lt: P.LowTouch(ts, P.X{}, P.low(ts, P.X{})),
    z: {P.low(ts, P.X{}) == 0n : Nat}) -> {mx == S.depth(S.X{}, wmarks(mx, my, ts)) : Nat}:
  (+t, (h, e)) = lt
  +d = S.depth(S.X{}, wmarks(mx, my, ts))
  +md = S.mark_depth(S.X{}, wmark(mx, my, t))
  A.le_antisym(mx, d,
    A.le_trans(mx, md, d,
      %Equal.sym(Nat, mx, S.neg(S.rel(mx, 0n)), neg_rel_zero(mx)) : Yes(Nat.is_le(_, md))
      %Equal.trans(Nat, P.pos(P.X{}, t), P.low(ts, P.X{}), 0n, e, z) : Yes(Nat.is_le(S.neg(S.rel(mx, _)), md))
      mark_neg_x(mx, my, t),
      depth_has(S.X{}, mx, my, ts, t, h)),
    S.depth_least(S.X{}, mx, wmarks(mx, my, ts), clear_x(mx, my, ts)))

def depth_x(+mx: Nat, +my: Nat, +ts: +List<Game.Tile>, f: Yes(P.filled(ts)),
    z: {P.low(ts, P.X{}) == 0n : Nat}) -> {mx == S.depth(S.X{}, wmarks(mx, my, ts)) : Nat}:
  depth_x_at(mx, my, ts, P.low_touch(ts, P.X{}, f), z)

def depth_y_at(+mx: Nat, +my: Nat, +ts: +List<Game.Tile>, lt: P.LowTouch(ts, P.Y{}, P.low(ts, P.Y{})),
    z: {P.low(ts, P.Y{}) == 0n : Nat}) -> {my == S.depth(S.Y{}, wmarks(mx, my, ts)) : Nat}:
  (+t, (h, e)) = lt
  +d = S.depth(S.Y{}, wmarks(mx, my, ts))
  +md = S.mark_depth(S.Y{}, wmark(mx, my, t))
  A.le_antisym(my, d,
    A.le_trans(my, md, d,
      %Equal.sym(Nat, my, S.neg(S.rel(my, 0n)), neg_rel_zero(my)) : Yes(Nat.is_le(_, md))
      %Equal.trans(Nat, P.pos(P.Y{}, t), P.low(ts, P.Y{}), 0n, e, z) : Yes(Nat.is_le(S.neg(S.rel(my, _)), md))
      mark_neg_y(mx, my, t),
      depth_has(S.Y{}, mx, my, ts, t, h)),
    S.depth_least(S.Y{}, my, wmarks(mx, my, ts), clear_y(mx, my, ts)))

def depth_y(+mx: Nat, +my: Nat, +ts: +List<Game.Tile>, f: Yes(P.filled(ts)),
    z: {P.low(ts, P.Y{}) == 0n : Nat}) -> {my == S.depth(S.Y{}, wmarks(mx, my, ts)) : Nat}:
  depth_y_at(mx, my, ts, P.low_touch(ts, P.Y{}, f), z)

def links_back(+mx: Nat, +my: Nat, +x: Nat, +y: Nat, ls: +List<Game.Link>) ->
    {S.settle_links(mx, my, Y.Two{S.rel(mx, x), S.rel(my, y)}, S.offsets(x, y, ls)) == ls : +List<Game.Link>}:
  match ls:
    case Nil{}:
      {==}
    case Game.Link{+u, +v} <> +t:
      +at = {Y.Two{S.rel(mx, x), S.rel(my, y)} : Y.Two<Y.Signed>}
      +tail = S.settle_links(mx, my, at, S.offsets(x, y, t))
      %plus_rels(mx, x, u) :
        {Game.Link{S.slide(mx, _), S.slide(my, S.plus(S.rel(my, y), S.rel(y, v)))} <> tail ==
          Game.Link{u, v} <> t : +List<Game.Link>}
      %plus_rels(my, y, v) :
        {Game.Link{S.slide(mx, S.rel(mx, u)), S.slide(my, _)} <> tail == Game.Link{u, v} <> t : +List<Game.Link>}
      %slide_rel(mx, u) : {Game.Link{_, S.slide(my, S.rel(my, v))} <> tail == Game.Link{u, v} <> t : +List<Game.Link>}
      %slide_rel(my, v) : {Game.Link{u, _} <> tail == Game.Link{u, v} <> t : +List<Game.Link>}
      Equal.cong(+List<Game.Link>, +List<Game.Link>, k => Game.Link{u, v} <> k, tail, t, links_back(mx, my, x, y, t))

def tile_back(+mx: Nat, +my: Nat, t: Game.Tile) -> {S.settle_mark(mx, my, wmark(mx, my, t)) == t : Game.Tile}:
  match t:
    case Game.Tile{+b, +x, +y, +r, +ls}:
      +at = {Y.Two{S.rel(mx, x), S.rel(my, y)} : Y.Two<Y.Signed>}
      +k = S.settle_links(mx, my, at, S.offsets(x, y, ls))
      %slide_rel(mx, x) : {Game.Tile{b, _, S.slide(my, S.rel(my, y)), r, k} == Game.Tile{b, x, y, r, ls} : Game.Tile}
      %slide_rel(my, y) : {Game.Tile{b, x, _, r, k} == Game.Tile{b, x, y, r, ls} : Game.Tile}
      Equal.cong(+List<Game.Link>, Game.Tile, z => Game.Tile{b, x, y, r, z}, k, ls, links_back(mx, my, x, y, ls))

def tiles_back(+mx: Nat, +my: Nat, ts: +List<Game.Tile>) ->
    {S.settle_marks(mx, my, wmarks(mx, my, ts)) == ts : +List<Game.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +more:
      %Equal.sym(Game.Tile, S.settle_mark(mx, my, wmark(mx, my, t)), t, tile_back(mx, my, t)) :
        {_ <> S.settle_marks(mx, my, wmarks(mx, my, more)) == t <> more : +List<Game.Tile>}
      Equal.cong(+List<Game.Tile>, +List<Game.Tile>, k => t <> k, S.settle_marks(mx, my, wmarks(mx, my, more)), more,
        tiles_back(mx, my, more))

def settle_back(+w: Nat, +h: Nat, +mx: Nat, +my: Nat, +ts: +List<Game.Tile>, +f: Yes(P.filled(ts)),
    zx: {P.low(ts, P.X{}) == 0n : Nat}, zy: {P.low(ts, P.Y{}) == 0n : Nat}) ->
    {S.settle(S.Print{w, h, wmarks(mx, my, ts)}) == Game.Layout{w, h, ts} : Game.Layout}:
  +ms = wmarks(mx, my, ts)
  %depth_x(mx, my, ts, f, zx) :
    {Game.Layout{w, h, S.settle_marks(_, S.depth(S.Y{}, ms), ms)} == Game.Layout{w, h, ts} : Game.Layout}
  %depth_y(mx, my, ts, f, zy) : {Game.Layout{w, h, S.settle_marks(mx, _, ms)} == Game.Layout{w, h, ts} : Game.Layout}
  Equal.cong(+List<Game.Tile>, Game.Layout, k => Game.Layout{w, h, k}, S.settle_marks(mx, my, ms), ts,
    tiles_back(mx, my, ts))

# Conjunctions
# ------------

def unpack4(+b1: Bool, +b2: Bool, +b3: Bool, -b4: Bool,
    +e: Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, b4))))) ->
    Yes(b1) & (Yes(b2) & (Yes(b3) & Yes(b4))):
  P.conj(b1, Bool.and(b2, Bool.and(b3, b4)),
    Yes(b2) & (Yes(b3) & Yes(b4)), e, +e1 =>
  P.conj(b2, Bool.and(b3, b4),
    Yes(b3) & Yes(b4), e1, +e2 =>
  P.conj(b3, b4, Yes(b4), e2, z => z)))

def pack4(b1: Bool, b2: Bool, b3: Bool, -b4: Bool,
    e: Yes(b1) & (Yes(b2) & (Yes(b3) & Yes(b4)))) ->
    Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, b4)))):
  (x1, x2, x3, x4) = e
  P.and_i(b1, Bool.and(b2, Bool.and(b3, b4)), x1,
    P.and_i(b2, Bool.and(b3, b4), x2,
    P.and_i(b3, b4, x3,
    x4)))

def unpack7(+b1: Bool, +b2: Bool, +b3: Bool, +b4: Bool, +b5: Bool, +b6: Bool, -b7: Bool,
    +e: Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7)))))))) ->
    Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & Yes(b7)))))):
  P.conj(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7))))),
    Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & Yes(b7))))), e, +e1 =>
  P.conj(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7)))),
    Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & Yes(b7)))), e1, +e2 =>
  P.conj(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7))),
    Yes(b4) & (Yes(b5) & (Yes(b6) & Yes(b7))), e2, +e3 =>
  P.conj(b4, Bool.and(b5, Bool.and(b6, b7)),
    Yes(b5) & (Yes(b6) & Yes(b7)), e3, +e4 =>
  P.conj(b5, Bool.and(b6, b7),
    Yes(b6) & Yes(b7), e4, +e5 =>
  P.conj(b6, b7, Yes(b7), e5, z => z))))))

def pack7(b1: Bool, b2: Bool, b3: Bool, b4: Bool, b5: Bool, b6: Bool, -b7: Bool,
    e: Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & Yes(b7))))))) ->
    Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7))))))):
  (x1, x2, x3, x4, x5, x6, x7) = e
  P.and_i(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7))))), x1,
    P.and_i(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7)))), x2,
    P.and_i(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7))), x3,
    P.and_i(b4, Bool.and(b5, Bool.and(b6, b7)), x4,
    P.and_i(b5, Bool.and(b6, b7), x5,
    P.and_i(b6, b7, x6,
    x7))))))

def unpack10(+b1: Bool, +b2: Bool, +b3: Bool, +b4: Bool, +b5: Bool, +b6: Bool, +b7: Bool, +b8: Bool, +b9: Bool, -b10: Bool,
    +e: Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))))))))))) ->
    Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10))))))))):
  P.conj(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))))))),
    Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10)))))))), e, +e1 =>
  P.conj(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))))))),
    Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10))))))), e1, +e2 =>
  P.conj(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))))),
    Yes(b4) & (Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10)))))), e2, +e3 =>
  P.conj(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))))),
    Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10))))), e3, +e4 =>
  P.conj(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))),
    Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10)))), e4, +e5 =>
  P.conj(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))),
    Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10))), e5, +e6 =>
  P.conj(b7, Bool.and(b8, Bool.and(b9, b10)),
    Yes(b8) & (Yes(b9) & Yes(b10)), e6, +e7 =>
  P.conj(b8, Bool.and(b9, b10),
    Yes(b9) & Yes(b10), e7, +e8 =>
  P.conj(b9, b10, Yes(b10), e8, z => z)))))))))

def pack10(b1: Bool, b2: Bool, b3: Bool, b4: Bool, b5: Bool, b6: Bool, b7: Bool, b8: Bool, b9: Bool, -b10: Bool,
    e: Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10)))))))))) ->
    Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))))))))):
  (x1, x2, x3, x4, x5, x6, x7, x8, x9, x10) = e
  P.and_i(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))))))), x1,
    P.and_i(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))))))), x2,
    P.and_i(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))))), x3,
    P.and_i(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))))), x4,
    P.and_i(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))), x5,
    P.and_i(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))), x6,
    P.and_i(b7, Bool.and(b8, Bool.and(b9, b10)), x7,
    P.and_i(b8, Bool.and(b9, b10), x8,
    P.and_i(b9, b10, x9,
    x10)))))))))


# The round trip
# --------------

def split(+a: Bool, -b: Bool, +e: Yes(Bool.and(a, b))) -> Yes(a) & Yes(b):
  (P.and_l(a, b, e), P.and_r(a, b, e))

def print_fits(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +sw: Yes(Nat.is_le(w, 128n)), +sh: Yes(Nat.is_le(h, 128n)),
    +few: Yes(S.few(S.many(Game.Tile, ts))), +am: Yes(all_aims(ts)), +fx: Yes(fits16(ts, P.X{})),
    +fy: Yes(fits16(ts, P.Y{}))) ->
    Yes(S.print_ok(S.Print{w, h, wmarks(mid(ts, P.X{}), mid(ts, P.Y{}), ts)})):
  +ms = wmarks(mid(ts, P.X{}), mid(ts, P.Y{}), ts)
  Y.both(Nat.is_le(w, 128n), Bool.and(Nat.is_le(h, 128n), Bool.and(S.few(S.many(S.Mark, ms)), S.marks_ok(ms))), sw,
    Y.both(Nat.is_le(h, 128n), Bool.and(S.few(S.many(S.Mark, ms)), S.marks_ok(ms)), sh,
      Y.both(S.few(S.many(S.Mark, ms)), S.marks_ok(ms),
        %Equal.sym(Nat, S.many(S.Mark, ms), S.many(Game.Tile, ts), wmarks_many(mid(ts, P.X{}), mid(ts, P.Y{}), ts)) :
          Yes(S.few(_))
        few,
        wmarks_ok(ts, top(ts, P.X{}), top(ts, P.Y{}), top_atmost(ts, P.X{}), top_atmost(ts, P.Y{}),
          top_fits(ts, P.X{}, fx), top_fits(ts, P.Y{}, fy), am))))

def round_parts(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +ok: Yes(S.print_ok(S.Print{w, h, wmarks(mid(ts, P.X{}), mid(ts, P.Y{}), ts)})),
    +f: Yes(P.filled(ts)), zx: {P.low(ts, P.X{}) == 0n : Nat}, zy: {P.low(ts, P.Y{}) == 0n : Nat},
    +s: Yes(P.separate(ts))) ->
    {M.seen(wencode(Game.Layout{w, h, ts})) == Some{Game.Layout{w, h, ts}} : M.Print()}:
  +p = {S.Print{w, h, wmarks(mid(ts, P.X{}), mid(ts, P.Y{}), ts)} : S.Print}
  +xs = S.write_print(p)
  +l = {Game.Layout{w, h, ts} : Game.Layout}
  %Equal.sym(Maybe<&2, +List<U32>>, Z.inflate(Z.stored(xs)), Some{xs}, Z.round_trip(xs, M.raw_bytes(xs, S.print_raw(p)))) :
    {M.laid(M.unpacked(False{}, _)) == Some{l} : M.Print()}
  %Equal.sym(Maybe<&2, S.Print>, S.read_print(xs), Some{p}, S.print_write(p, ok)) :
    {M.laid(S.settled(_)) == Some{l} : M.Print()}
  %Equal.sym(Game.Layout, S.settle(p), l, settle_back(w, h, mid(ts, P.X{}), mid(ts, P.Y{}), ts, f, zx, zy)) :
    {Some{O.built(_)} == Some{l} : M.Print()}
  Equal.cong(Game.Layout, M.Print(), k => Some{k}, O.built(l), l, O.built_same(l, s))

def wround_at(+w: Nat, +h: Nat, +ts: +List<Game.Tile>,
    f: Yes(Nat.is_le(w, 128n)) & (Yes(Nat.is_le(h, 128n)) & (Yes(S.few(S.many(Game.Tile, ts))) &
      (Yes(all_aims(ts)) & (Yes(fits16(ts, P.X{})) & (Yes(fits16(ts, P.Y{})) & (Yes(P.filled(ts)) &
      (Yes(Nat.is_eq(P.low(ts, P.X{}), 0n)) & (Yes(Nat.is_eq(P.low(ts, P.Y{}), 0n)) & Yes(P.separate(ts))))))))))) ->
    {M.seen(wencode(Game.Layout{w, h, ts})) == Some{Game.Layout{w, h, ts}} : M.Print()}:
  (sw, sh, few, am, fx, fy, g, zx, zy, s) = f
  round_parts(w, h, ts, print_fits(w, h, ts, sw, sh, few, am, fx, fy), g,
    A.eq_of_is_eq(P.low(ts, P.X{}), 0n, zx), A.eq_of_is_eq(P.low(ts, P.Y{}), 0n, zy), s)

law wround:
  for +l: Game.Layout
  for +ok: Yes(wfits(l))
  {M.seen(wencode(l)) == Some{l} : M.Print()}

def wround(l, ok):
  match l:
    case Game.Layout{+w, +h, +ts}:
      wround_at(w, h, ts, unpack10(Nat.is_le(w, 128n), Nat.is_le(h, 128n), S.few(S.many(Game.Tile, ts)),
        all_aims(ts), fits16(ts, P.X{}), fits16(ts, P.Y{}), P.filled(ts), Nat.is_eq(P.low(ts, P.X{}), 0n),
        Nat.is_eq(P.low(ts, P.Y{}), 0n), P.separate(ts), ok))

def unpack6(+b1: Bool, +b2: Bool, +b3: Bool, +b4: Bool, +b5: Bool, -b6: Bool,
    +e: Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6))))))) ->
    Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & Yes(b6))))):
  P.conj(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6)))),
    Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & Yes(b6)))), e, +e1 =>
  P.conj(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6))),
    Yes(b3) & (Yes(b4) & (Yes(b5) & Yes(b6))), e1, +e2 =>
  P.conj(b3, Bool.and(b4, Bool.and(b5, b6)),
    Yes(b4) & (Yes(b5) & Yes(b6)), e2, +e3 =>
  P.conj(b4, Bool.and(b5, b6),
    Yes(b5) & Yes(b6), e3, +e4 =>
  P.conj(b5, b6, Yes(b6), e4, z => z)))))

def pack6(b1: Bool, b2: Bool, b3: Bool, b4: Bool, b5: Bool, -b6: Bool,
    e: Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & Yes(b6)))))) ->
    Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6)))))):
  (x1, x2, x3, x4, x5, x6) = e
  P.and_i(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6)))), x1,
    P.and_i(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6))), x2,
    P.and_i(b3, Bool.and(b4, Bool.and(b5, b6)), x3,
    P.and_i(b4, Bool.and(b5, b6), x4,
    P.and_i(b5, b6, x5,
    x6)))))


# The band of a file
# ------------------
#
# A file stores shorts, and settle adds the same d to each. So every
# position p has d - p <= 2^15 and p - d < 2^15, and any two positions lie
# within 2^16 of each other.

def band1(+p: Nat, +d: Nat) -> Bool:
  Bool.and(S.upto(15n, Nat.sub(d, p)), Y.fit(15n, Nat.sub(p, d)))

def band(ts: +List<Game.Tile>, +a: P.Axis, +d: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> us:
      Bool.and(band1(P.pos(a, t), d), band(us, a, d))

def sub_bound(p: Nat, q: Nat, +c: Nat, e: Yes(Nat.is_le(p, Nat.add(q, c)))) -> Yes(Nat.is_le(Nat.sub(p, q), c)):
  match p q:
    case 0n _:
      A.zero_le(c)
    case 1n+a 0n:
      e
    case 1n+a 1n+b:
      sub_bound(a, b, c, e)

def le_sub_add(p: Nat, d: Nat) -> Yes(Nat.is_le(p, Nat.add(d, Nat.sub(p, d)))):
  match p d:
    case 0n +e:
      A.zero_le(Nat.add(e, 0n))
    case 1n++a 0n:
      A.le_refl(1n+a)
    case 1n+a 1n+b:
      le_sub_add(a, b)

def pos_fit(s: Y.Signed, ok: Yes(S.short_fits(s))) -> Yes(Y.fit(15n, S.pos(s))):
  match s:
    case Y.Plus{n}:
      ok
    case Y.Minus{n}:
      S.zero_fits(15n)

def slide_lo(+d: Nat, +s: Y.Signed, v: {Nat.add(S.slide(d, s), S.neg(s)) == Nat.add(d, S.pos(s)) : Nat}) ->
    Yes(Nat.is_le(d, Nat.add(S.slide(d, s), S.neg(s)))):
  %Equal.sym(Nat, Nat.add(S.slide(d, s), S.neg(s)), Nat.add(d, S.pos(s)), v) : Yes(Nat.is_le(d, _))
  A.le_add_r(d, S.pos(s))

def slide_hi(+d: Nat, +s: Y.Signed, v: {Nat.add(S.slide(d, s), S.neg(s)) == Nat.add(d, S.pos(s)) : Nat}) ->
    Yes(Nat.is_le(S.slide(d, s), Nat.add(d, S.pos(s)))):
  %v : Yes(Nat.is_le(S.slide(d, s), _))
  A.le_add_r(S.slide(d, s), S.neg(s))

def band_slide(+d: Nat, +s: Y.Signed, +le: Yes(Nat.is_le(S.neg(s), d)), +ok: Yes(S.short_fits(s))) ->
    Yes(band1(S.slide(d, s), d)):
  +p = S.slide(d, s)
  +v = S.slide_value(d, s, le)
  Y.both(S.upto(15n, Nat.sub(d, p)), Y.fit(15n, Nat.sub(p, d)),
    S.upto_le(15n, Nat.sub(d, p), S.neg(s), sub_bound(d, p, S.neg(s), slide_lo(d, s, v)), S.neg_upto(s, ok)),
    Y.fits_le(15n, Nat.sub(p, d), S.pos(s), sub_bound(p, d, S.pos(s), slide_hi(d, s, v)), pos_fit(s, ok)))

# b <= 2^k and a < 2^k give b + a < 2^(k+1).
def uf_add(+k: Nat, b: Nat, +a: Nat, y: Yes(S.upto(k, b)), x: Yes(Y.fit(k, a))) ->
    Yes(Y.fit(1n+k, Nat.add(b, a))):
  match b:
    case 0n:
      S.fit_wider(k, a, x)
    case 1n++q:
      S.fits_add(k, q, a, y, x)

def pair_le(+p: Nat, +q: Nat, +d: Nat) ->
    Yes(Nat.is_le(Nat.add(d, Nat.sub(p, d)), Nat.add(q, Nat.add(Nat.sub(d, q), Nat.sub(p, d))))):
  +u = Nat.sub(p, d)
  +v = Nat.sub(d, q)
  %A.add_assoc(q, v, u) : Yes(Nat.is_le(Nat.add(d, u), _))
  A.add_le_add_r(d, Nat.add(q, v), u, le_sub_add(d, q))

def pair_near(+p: Nat, +q: Nat, +d: Nat, +bp: Yes(band1(p, d)), +bq: Yes(band1(q, d))) ->
    Yes(Y.fit(16n, Nat.sub(p, q))):
  +u = Nat.sub(p, d)
  +v = Nat.sub(d, q)
  Y.fits_le(16n, Nat.sub(p, q), Nat.add(v, u),
    sub_bound(p, q, Nat.add(v, u),
      A.le_trans(p, Nat.add(d, u), Nat.add(q, Nat.add(v, u)), le_sub_add(p, d), pair_le(p, q, d))),
    uf_add(15n, v, u, Y.and_left(S.upto(15n, v), Y.fit(15n, Nat.sub(q, d)), bq),
      Y.and_right(S.upto(15n, Nat.sub(d, p)), Y.fit(15n, u), bp)))

def mark_band_x(+dx: Nat, +dy: Nat, m: S.Mark, +c: Yes(S.mark_clear(S.X{}, dx, m)), +ok: Yes(S.mark_ok(m))) ->
    Yes(band1(P.pos(P.X{}, S.settle_mark(dx, dy, m)), dx)):
  match m:
    case S.Mark{+b, +at, r, +ls}:
      +s = S.along(S.X{}, at)
      band_slide(dx, s, Y.and_left(Nat.is_le(S.neg(s), dx), S.links_clear(S.X{}, dx, at, ls), c),
        S.along_fits(S.X{}, at, Y.and_left(S.point_fits(at), S.aims_ok(b, ls), ok)))

def mark_band_y(+dx: Nat, +dy: Nat, m: S.Mark, +c: Yes(S.mark_clear(S.Y{}, dy, m)), +ok: Yes(S.mark_ok(m))) ->
    Yes(band1(P.pos(P.Y{}, S.settle_mark(dx, dy, m)), dy)):
  match m:
    case S.Mark{+b, +at, r, +ls}:
      +s = S.along(S.Y{}, at)
      band_slide(dy, s, Y.and_left(Nat.is_le(S.neg(s), dy), S.links_clear(S.Y{}, dy, at, ls), c),
        S.along_fits(S.Y{}, at, Y.and_left(S.point_fits(at), S.aims_ok(b, ls), ok)))

def marks_band_x(+dx: Nat, +dy: Nat, ms: +List<S.Mark>, +c: Yes(S.clear(S.X{}, dx, ms)), +ok: Yes(S.marks_ok(ms))) ->
    Yes(band(S.settle_marks(dx, dy, ms), P.X{}, dx)):
  match ms:
    case Nil{}:
      {==}
    case +m <> +t:
      Y.both(band1(P.pos(P.X{}, S.settle_mark(dx, dy, m)), dx), band(S.settle_marks(dx, dy, t), P.X{}, dx),
        mark_band_x(dx, dy, m, Y.and_left(S.mark_clear(S.X{}, dx, m), S.clear(S.X{}, dx, t), c),
          Y.and_left(S.mark_ok(m), S.marks_ok(t), ok)),
        marks_band_x(dx, dy, t, Y.and_right(S.mark_clear(S.X{}, dx, m), S.clear(S.X{}, dx, t), c),
          Y.and_right(S.mark_ok(m), S.marks_ok(t), ok)))

def marks_band_y(+dx: Nat, +dy: Nat, ms: +List<S.Mark>, +c: Yes(S.clear(S.Y{}, dy, ms)), +ok: Yes(S.marks_ok(ms))) ->
    Yes(band(S.settle_marks(dx, dy, ms), P.Y{}, dy)):
  match ms:
    case Nil{}:
      {==}
    case +m <> +t:
      Y.both(band1(P.pos(P.Y{}, S.settle_mark(dx, dy, m)), dy), band(S.settle_marks(dx, dy, t), P.Y{}, dy),
        mark_band_y(dx, dy, m, Y.and_left(S.mark_clear(S.Y{}, dy, m), S.clear(S.Y{}, dy, t), c),
          Y.and_left(S.mark_ok(m), S.marks_ok(t), ok)),
        marks_band_y(dx, dy, t, Y.and_right(S.mark_clear(S.Y{}, dy, m), S.clear(S.Y{}, dy, t), c),
          Y.and_right(S.mark_ok(m), S.marks_ok(t), ok)))

# Some shift for each axis that bands every tile.
def Banded(ts: +List<Game.Tile>) -> Type:
  &dx: Nat -> &dy: Nat -> (Yes(band(ts, P.X{}, dx)) & Yes(band(ts, P.Y{}, dy)))

def settle_band(p: S.Print, +ok: Yes(S.print_ok(p))) -> Banded(P.tiles(S.settle(p))):
  match p:
    case S.Print{+w, +h, +ms}:
      +mo = M.fourth(Yes(Nat.is_le(w, 128n)), Yes(Nat.is_le(h, 128n)), Yes(S.few(S.many(S.Mark, ms))),
        Yes(S.marks_ok(ms)), S.four_parts(Nat.is_le(w, 128n), Nat.is_le(h, 128n), S.few(S.many(S.Mark, ms)),
          S.marks_ok(ms), ok))
      +dx = S.depth(S.X{}, ms)
      +dy = S.depth(S.Y{}, ms)
      (dx, dy, marks_band_x(dx, dy, ms, S.depth_clear(S.X{}, ms), mo),
        marks_band_y(dx, dy, ms, S.depth_clear(S.Y{}, ms), mo))

def band_part(ts: +List<Game.Tile>, -us: +List<Game.Tile>, p: O.Part(ts, us), +a: P.Axis, +d: Nat,
    +f: Yes(band(ts, a, d))) -> Yes(band(us, a, d)):
  match ts:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, us, Nil{}, p) : Yes(band(_, a, d))
      {==}
    case +t <> +r:
      match p:
        case Inl{q}:
          band_part(r, us, q, a, d, Y.and_right(band1(P.pos(a, t), d), band(r, a, d), f))
        case Inr{(vs, e, q)}:
          %Equal.sym(+List<Game.Tile>, us, t <> vs, e) : Yes(band(_, a, d))
          Y.both(band1(P.pos(a, t), d), band(vs, a, d), Y.and_left(band1(P.pos(a, t), d), band(r, a, d), f),
            band_part(r, vs, q, a, d, Y.and_right(band1(P.pos(a, t), d), band(r, a, d), f)))

def band_has(ts: +List<Game.Tile>, +a: P.Axis, +d: Nat, -t: Game.Tile, h: P.Has(t, ts),
    +f: Yes(band(ts, a, d))) -> Yes(band1(P.pos(a, t), d)):
  match ts:
    case Nil{}:
      match h:
    case +u <> +us:
      match h:
        case Inl{e}:
          %Equal.sym(Game.Tile, t, u, e) : Yes(band1(P.pos(a, _), d))
          Y.and_left(band1(P.pos(a, u), d), band(us, a, d), f)
        case Inr{n}:
          band_has(us, a, d, t, n, Y.and_right(band1(P.pos(a, u), d), band(us, a, d), f))

def band_near(ts: +List<Game.Tile>, +a: P.Axis, +d: Nat, +b: Nat, +bb: Yes(band1(b, d)),
    +f: Yes(band(ts, a, d))) -> Yes(near(ts, a, b)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      Y.both(Y.fit(16n, Nat.sub(P.pos(a, t), b)), near(r, a, b),
        pair_near(P.pos(a, t), b, d, Y.and_left(band1(P.pos(a, t), d), band(r, a, d), f), bb),
        band_near(r, a, d, b, bb, Y.and_right(band1(P.pos(a, t), d), band(r, a, d), f)))

def low_near(+ts: +List<Game.Tile>, +a: P.Axis, +d: Nat, lt: P.LowTouch(ts, a, P.low(ts, a)),
    +f: Yes(band(ts, a, d))) -> Yes(near(ts, a, P.low(ts, a))):
  (+t, (h, e)) = lt
  band_near(ts, a, d, P.low(ts, a),
    %e : Yes(band1(_, d))
    band_has(ts, a, d, t, h, f),
    f)

# Valid layouts, long ones included
# ---------------------------------

def many_part(ts: +List<Game.Tile>, +us: +List<Game.Tile>, p: O.Part(ts, us)) ->
    Yes(Nat.is_le(S.many(Game.Tile, us), S.many(Game.Tile, ts))):
  match ts:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, us, Nil{}, p) : Yes(Nat.is_le(S.many(Game.Tile, _), 0n))
      {==}
    case +t <> +r:
      match p:
        case Inl{q}:
          A.le_trans(S.many(Game.Tile, us), S.many(Game.Tile, r), 1n+S.many(Game.Tile, r),
            many_part(r, us, q), A.le_succ(S.many(Game.Tile, r)))
        case Inr{(+vs, e, q)}:
          %Equal.sym(+List<Game.Tile>, us, t <> vs, e) : Yes(Nat.is_le(S.many(Game.Tile, _), 1n+S.many(Game.Tile, r)))
          many_part(r, vs, q)

def aims_part(ts: +List<Game.Tile>, -us: +List<Game.Tile>, p: O.Part(ts, us), +f: Yes(all_aims(ts))) ->
    Yes(all_aims(us)):
  match ts:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, us, Nil{}, p) : Yes(all_aims(_))
      {==}
    case +t <> +r:
      match p:
        case Inl{q}:
          aims_part(r, us, q, Y.and_right(aims(t), all_aims(r), f))
        case Inr{(vs, e, q)}:
          %Equal.sym(+List<Game.Tile>, us, t <> vs, e) : Yes(all_aims(_))
          Y.both(aims(t), all_aims(vs), Y.and_left(aims(t), all_aims(r), f),
            aims_part(r, vs, q, Y.and_right(aims(t), all_aims(r), f)))

def tile_aims(+k: Nat, t: Game.Tile, +e: Yes(S.tile_within(k, t))) -> Yes(aims(t)):
  match t:
    case Game.Tile{+b, +x, +y, r, +ls}:
      Y.and_right(Y.fit(k, y), S.aims_ok(b, S.offsets(x, y, ls)),
        Y.and_right(Y.fit(k, x), Bool.and(Y.fit(k, y), S.aims_ok(b, S.offsets(x, y, ls))), e))

def within_aims(+k: Nat, ts: +List<Game.Tile>, +e: Yes(S.tiles_within(k, ts))) -> Yes(all_aims(ts)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      Y.both(aims(t), all_aims(r), tile_aims(k, t, Y.and_left(S.tile_within(k, t), S.tiles_within(k, r), e)),
        within_aims(k, r, Y.and_right(S.tile_within(k, t), S.tiles_within(k, r), e)))

# Msch.valid without the header: the tiles may run past it, each within 2^16
# of the lowest along each axis. The links are those a file can hold.
def wvalid_tiles(+ts: +List<Game.Tile>) -> Bool:
  Bool.and(P.filled(ts), Bool.and(P.separate(ts), Bool.and(S.few(S.many(Game.Tile, ts)),
    Bool.and(all_aims(ts), Bool.and(near(ts, P.X{}, P.low(ts, P.X{})), near(ts, P.Y{}, P.low(ts, P.Y{})))))))

def wvalid(+l: Game.Layout) -> Bool:
  wvalid_tiles(P.tiles(l))

def third(-T: Type, -U: Type, -V: Type, -W: Type, x: T & (U & (V & W))) -> V:
  (a, b, c, d) = x
  c

def built_wvalid(l: Game.Layout, +wi: Yes(S.within(17n, l)), bd: Banded(P.tiles(l)), +some: Yes(P.filled(P.tiles(l)))) ->
    Yes(wvalid(O.built(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      (+dx, +dy, bx, by) = bd
      +l0 = {Game.Layout{w, h, ts} : Game.Layout}
      +us = P.tiles(O.built(l0))
      +fu = O.built_filled(l0, some)
      pack6(P.filled(us), P.separate(us), S.few(S.many(Game.Tile, us)), all_aims(us),
        near(us, P.X{}, P.low(us, P.X{})), near(us, P.Y{}, P.low(us, P.Y{})),
        (fu, O.built_separate(l0),
          S.upto_le(14n, S.many(Game.Tile, us), S.many(Game.Tile, ts), many_part(ts, us, O.built_part(l0)),
            third(Yes(Nat.is_le(w, 128n)), Yes(Nat.is_le(h, 128n)), Yes(S.few(S.many(Game.Tile, ts))),
              Yes(S.tiles_within(17n, ts)), S.range_parts(17n, w, h, ts, wi))),
          aims_part(ts, us, O.built_part(l0), within_aims(17n, ts,
            M.fourth(Yes(Nat.is_le(w, 128n)), Yes(Nat.is_le(h, 128n)), Yes(S.few(S.many(Game.Tile, ts))),
              Yes(S.tiles_within(17n, ts)), S.range_parts(17n, w, h, ts, wi)))),
          low_near(us, P.X{}, dx, P.low_touch(us, P.X{}, fu), band_part(ts, us, O.built_part(l0), P.X{}, dx, bx)),
          low_near(us, P.Y{}, dy, P.low_touch(us, P.Y{}, fu), band_part(ts, us, O.built_part(l0), P.Y{}, dy, by))))

# What a decoded print carries: Schematic's range, and a band.
def Dec(m: M.Print()) -> Type:
  match m:
    case None{}:
      Unit
    case Some{l}:
      Yes(S.within(17n, l)) & Banded(P.tiles(l))

def settled_some(+p: S.Print, +x: Yes(S.print_ok(p))) -> Dec(Some{S.settle(p)}):
  (S.settle_range(p, x), settle_band(p, x))

def settled_dec(m: Maybe<&2, S.Print>, x: S.Ranged(m)) -> Dec(S.settled(m)):
  match m:
    case None{}:
      Unit{}
    case Some{+p}:
      settled_some(p, x)

def body_dec(+xs: +List<U32>) -> Dec(S.body(xs)):
  settled_dec(S.read_print(xs), S.finish_ranged(S.read_all(False{}, xs), S.all_holds(False{}, xs)))

def body_v0_dec(+xs: +List<U32>) -> Dec(S.body_v0(xs)):
  settled_dec(S.read_print_v0(xs), S.finish_ranged(S.read_all(True{}, xs), S.all_holds(True{}, xs)))

def unpacked_dec(old: Bool, m: Maybe<&2, +List<U32>>) -> Dec(M.unpacked(old, m)):
  match old m:
    case True{} None{}:
      Unit{}
    case False{} None{}:
      Unit{}
    case True{} Some{+xs}:
      body_v0_dec(xs)
    case False{} Some{+xs}:
      body_dec(xs)

def versioned_dec(zero: Bool, one: Bool, +rest: +List<U32>) -> Dec(M.versioned(zero, one, rest)):
  match zero one:
    case True{} _:
      unpacked_dec(True{}, Z.inflate(rest))
    case False{} True{}:
      unpacked_dec(False{}, Z.inflate(rest))
    case False{} False{}:
      Unit{}

def opened_dec(r: Y.Read(Unit)) -> Dec(M.opened(r)):
  match r:
    case None{}:
      Unit{}
    case Some{(u, rest)}:
      match rest:
        case Nil{}:
          Unit{}
        case +v <> +t:
          versioned_dec(Y.same(v, 0), Y.same(v, 1), t)

def rival_valid(m: M.Print(), d: Dec(m), e: Lift.holds(Game.Layout, l => Yes(M.some_block(l)), m)) ->
    Lift.holds(Game.Layout, l => Yes(wvalid(l)), M.laid(m)):
  match m:
    case None{}:
      e
    case Some{+l}:
      (wi, bd) = d
      built_wvalid(l, wi, bd, e)

# No rival is lost: every file that decodes and holds a block builds a
# `wvalid` layout, however far apart its tiles.
law placed_wide:
  for +x: +List<U32>
  for e: Lift.placed(Game.Layout, M.decode, l => M.some_block(l), x)
  Lift.placed(Game.Layout, M.seen, l => wvalid(l), x)

def placed_wide(x, e):
  rival_valid(M.decode(x), opened_dec(Y.read_literal(M.magic(), x)), e)

def wfilled(+ts: +List<Game.Tile>, +e: Yes(wvalid_tiles(ts))) -> Yes(P.filled(ts)):
  Y.and_left(P.filled(ts), Bool.and(P.separate(ts), Bool.and(S.few(S.many(Game.Tile, ts)),
    Bool.and(all_aims(ts), Bool.and(near(ts, P.X{}, P.low(ts, P.X{})), near(ts, P.Y{}, P.low(ts, P.Y{})))))), e)

def wvalid_some(l: Game.Layout, +e: Yes(wvalid(O.built(l)))) -> Yes(M.some_block(l)):
  match l:
    case Game.Layout{+w, +h, +ts}:
      M.holds_some(ts, wfilled(O.survivors(ts), e))

# And the answer is such a file.
def legal_wide(m: M.Print(), e: Lift.holds(Game.Layout, l => Yes(wvalid(l)), M.laid(m))) ->
    Lift.holds(Game.Layout, l => Yes(M.some_block(l)), m):
  match m:
    case None{}:
      e
    case Some{+l}:
      wvalid_some(l, e)

# The normal form
# ---------------
#
# Msch.norm, then the header cut to 128 a side. On a layout Msch.valid takes,
# the cut changes nothing.

def clamp(+m: Game.Layout) -> Game.Layout:
  Game.Layout{Nat.min(P.w(m), 128n), Nat.min(P.h(m), 128n), P.tiles(m)}

def wnorm(+l: Game.Layout) -> Game.Layout:
  clamp(M.norm(l))

# The header is the tight box cut to 128, and the box is at the origin.
def wtight(+l: Game.Layout) -> Bool:
  Bool.and(Nat.is_eq(P.header(P.X{}, l), Nat.min(P.w(l), 128n)),
    Bool.and(Nat.is_eq(P.header(P.Y{}, l), Nat.min(P.h(l), 128n)),
      Bool.and(Nat.is_eq(P.low(P.tiles(l), P.X{}), 0n), Nat.is_eq(P.low(P.tiles(l), P.Y{}), 0n))))

# What a search may assume.
def wnormal(+l: Game.Layout) -> Bool:
  Bool.and(wvalid(l), Bool.and(wtight(l), M.neat(P.tiles(l), P.tiles(l))))

# Offsets of links kept
# ---------------------

def points_keep(b: Bool, -k: Game.Link, -rest: +List<Game.Link>, +x: Nat, +y: Nat,
    +pk: Yes(S.point_fits(S.offset(x, y, k))), +pr: Yes(S.points_fit(S.offsets(x, y, rest)))) ->
    Yes(S.points_fit(S.offsets(x, y, P.keep_link(b, k, rest)))):
  match b:
    case True{}:
      Y.both(S.point_fits(S.offset(x, y, k)), S.points_fit(S.offsets(x, y, rest)), pk, pr)
    case False{}:
      pr

def points_picked(ks: +List<Game.Link>, +x: Nat, +y: Nat, +c: +List<Game.Tile>,
    +e: Yes(S.points_fit(S.offsets(x, y, ks)))) -> Yes(S.points_fit(S.offsets(x, y, M.picked(c, ks)))):
  match ks:
    case Nil{}:
      {==}
    case +k <> +r:
      points_keep(M.hit(c, k), k, M.picked(c, r), x, y,
        Y.and_left(S.point_fits(S.offset(x, y, k)), S.points_fit(S.offsets(x, y, r)), e),
        points_picked(r, x, y, c, Y.and_right(S.point_fits(S.offset(x, y, k)), S.points_fit(S.offsets(x, y, r)), e)))

def self_fits(+x: Nat) -> Yes(S.short_fits(S.rel(x, x))):
  %rel_self(x) : Yes(S.short_fits(_))
  S.zero_fits(15n)

def points_wire(ls: +List<Game.Link>, kept: +List<Game.Link>, +x: Nat, +y: Nat,
    pk: Yes(S.points_fit(S.offsets(x, y, kept)))) ->
    Yes(S.points_fit(S.offsets(x, y, M.wire(ls, kept, Game.Link{x, y})))):
  match ls:
    case Nil{}:
      {==}
    case l <> r:
      match kept:
        case Nil{}:
          Y.both(S.point_fits(S.offset(x, y, Game.Link{x, y})), True{},
            Y.both(S.short_fits(S.rel(x, x)), S.short_fits(S.rel(y, y)), self_fits(x), self_fits(y)), {==})
        case k <> more:
          pk

def rel_sub(+d: Nat, +x: Nat, +i: Nat, +lx: Yes(Nat.is_le(d, x)), +li: Yes(Nat.is_le(d, i))) ->
    {S.rel(Nat.sub(x, d), Nat.sub(i, d)) == S.rel(x, i) : Y.Signed}:
  %Equal.sym(Y.Signed, S.rel(Nat.sub(x, d), Nat.sub(i, d)), S.rel(Nat.add(d, Nat.sub(x, d)), Nat.add(d, Nat.sub(i, d))),
    S.rel_shift(d, Nat.sub(x, d), Nat.sub(i, d))) : {_ == S.rel(x, i) : Y.Signed}
  %Equal.sym(Nat, Nat.add(d, Nat.sub(x, d)), x, A.add_sub_of_le(d, x, lx)) :
    {S.rel(_, Nat.add(d, Nat.sub(i, d))) == S.rel(x, i) : Y.Signed}
  %Equal.sym(Nat, Nat.add(d, Nat.sub(i, d)), i, A.add_sub_of_le(d, i, li)) :
    {S.rel(x, _) == S.rel(x, i) : Y.Signed}
  {==}

def point_shift(+x: Nat, +y: Nat, +dx: Nat, +dy: Nat, k: Game.Link, +lx: Yes(Nat.is_le(dx, x)),
    +ly: Yes(Nat.is_le(dy, y)), +kept: Yes(P.link_kept(dx, dy, k)), +e: Yes(S.point_fits(S.offset(x, y, k)))) ->
    Yes(S.point_fits(S.offset(Nat.sub(x, dx), Nat.sub(y, dy), P.shift_link(k, dx, dy)))):
  match k:
    case Game.Link{+i, +j}:
      %Equal.sym(Y.Signed, S.rel(Nat.sub(x, dx), Nat.sub(i, dx)), S.rel(x, i),
        rel_sub(dx, x, i, lx, P.and_l(Nat.is_le(dx, i), Nat.is_le(dy, j), kept))) :
        Yes(Bool.and(S.short_fits(_), S.short_fits(S.rel(Nat.sub(y, dy), Nat.sub(j, dy)))))
      %Equal.sym(Y.Signed, S.rel(Nat.sub(y, dy), Nat.sub(j, dy)), S.rel(y, j),
        rel_sub(dy, y, j, ly, P.and_r(Nat.is_le(dx, i), Nat.is_le(dy, j), kept))) :
        Yes(Bool.and(S.short_fits(S.rel(x, i)), S.short_fits(_)))
      e

def points_kept(b: Bool, +k: Game.Link, +r: +List<Game.Link>, +x: Nat, +y: Nat, +dx: Nat, +dy: Nat,
    +lx: Yes(Nat.is_le(dx, x)), +ly: Yes(Nat.is_le(dy, y)), e: {P.link_kept(dx, dy, k) == b : Bool},
    +pk: Yes(S.point_fits(S.offset(x, y, k))),
    +pr: Yes(S.points_fit(S.offsets(Nat.sub(x, dx), Nat.sub(y, dy), P.shift_links(r, dx, dy))))) ->
    Yes(S.points_fit(S.offsets(Nat.sub(x, dx), Nat.sub(y, dy), P.keep_link(b, P.shift_link(k, dx, dy), P.shift_links(r, dx, dy))))):
  match b:
    case True{}:
      Y.both(S.point_fits(S.offset(Nat.sub(x, dx), Nat.sub(y, dy), P.shift_link(k, dx, dy))),
        S.points_fit(S.offsets(Nat.sub(x, dx), Nat.sub(y, dy), P.shift_links(r, dx, dy))),
        point_shift(x, y, dx, dy, k, lx, ly, e, pk), pr)
    case False{}:
      pr

def points_shift(ls: +List<Game.Link>, +x: Nat, +y: Nat, +dx: Nat, +dy: Nat, +lx: Yes(Nat.is_le(dx, x)),
    +ly: Yes(Nat.is_le(dy, y)), +e: Yes(S.points_fit(S.offsets(x, y, ls)))) ->
    Yes(S.points_fit(S.offsets(Nat.sub(x, dx), Nat.sub(y, dy), P.shift_links(ls, dx, dy)))):
  match ls:
    case Nil{}:
      {==}
    case +k <> +r:
      points_kept(P.link_kept(dx, dy, k), k, r, x, y, dx, dy, lx, ly, {==},
        Y.and_left(S.point_fits(S.offset(x, y, k)), S.points_fit(S.offsets(x, y, r)), e),
        points_shift(r, x, y, dx, dy, lx, ly, Y.and_right(S.point_fits(S.offset(x, y, k)), S.points_fit(S.offsets(x, y, r)), e)))

def node_fit_of(+x: Nat, +y: Nat, +ls: +List<Game.Link>, e: Yes(Y.fit(8n, S.many(Y.Two<Y.Signed>, S.offsets(x, y, ls))))) ->
    Yes(Y.fit(8n, S.many(Game.Link, ls))):
  %M.offsets_many(x, y, ls) : Yes(Y.fit(8n, _))
  e

def node_fit(+x: Nat, +y: Nat, +x0: Nat, +y0: Nat, +ls: +List<Game.Link>, +ws: +List<Game.Link>,
    le: Yes(Nat.is_le(S.many(Game.Link, ws), S.many(Game.Link, ls))),
    e: Yes(Y.fit(8n, S.many(Y.Two<Y.Signed>, S.offsets(x0, y0, ls))))) ->
    Yes(Y.fit(8n, S.many(Y.Two<Y.Signed>, S.offsets(x, y, ws)))):
  %Equal.sym(Nat, S.many(Y.Two<Y.Signed>, S.offsets(x, y, ws)), S.many(Game.Link, ws), M.offsets_many(x, y, ws)) :
    Yes(Y.fit(8n, _))
  Y.fits_le(8n, S.many(Game.Link, ws), S.many(Game.Link, ls), le, node_fit_of(x0, y0, ls, e))

def aims_trim(+ts: +List<Game.Tile>, t: Game.Tile, +e: Yes(aims(t))) -> Yes(aims(M.trim(ts, t))):
  match t:
    case Game.Tile{b, +x, +y, +r, +ls}:
      match b:
        case Game.Node{}:
          +c = M.around(Game.Node{}, x, y, r, ts)
          +ws = M.wire(ls, M.picked(c, ls), Game.Link{x, y})
          +o = S.offsets(x, y, ls)
          Y.both(Y.fit(8n, S.many(Y.Two<Y.Signed>, S.offsets(x, y, ws))), S.points_fit(S.offsets(x, y, ws)),
            node_fit(x, y, x, y, ls, ws, M.wire_fewer(ls, M.picked(c, ls), Game.Link{x, y}, M.picked_fewer(ls, c)),
              Y.and_left(Y.fit(8n, S.many(Y.Two<Y.Signed>, o)), S.points_fit(o), e)),
            points_wire(ls, M.picked(c, ls), x, y,
              points_picked(ls, x, y, c, Y.and_right(Y.fit(8n, S.many(Y.Two<Y.Signed>, o)), S.points_fit(o), e))))
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}

def aims_trims(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +e: Yes(all_aims(us))) ->
    Yes(all_aims(M.trim_all(ts, us))):
  match us:
    case Nil{}:
      {==}
    case +t <> +r:
      Y.both(aims(M.trim(ts, t)), all_aims(M.trim_all(ts, r)),
        aims_trim(ts, t, Y.and_left(aims(t), all_aims(r), e)),
        aims_trims(r, ts, Y.and_right(aims(t), all_aims(r), e)))

def bare_shift(ls: +List<Game.Link>, -x: Nat, -y: Nat, -i: Nat, -j: Nat, +dx: Nat, +dy: Nat,
    e: Yes(S.no_links(S.offsets(x, y, ls)))) -> Yes(S.no_links(S.offsets(i, j, P.shift_links(ls, dx, dy)))):
  match ls:
    case Nil{}:
      {==}
    case k <> r:
      Empty.absurd(Yes(S.no_links(S.offsets(i, j, P.shift_links(k <> r, dx, dy)))), A.false_true(e))

def aims_shift(t: Game.Tile, +dx: Nat, +dy: Nat, +lx: Yes(Nat.is_le(dx, P.pos(P.X{}, t))),
    +ly: Yes(Nat.is_le(dy, P.pos(P.Y{}, t))), +e: Yes(aims(t))) -> Yes(aims(P.shift(t, dx, dy))):
  match t:
    case Game.Tile{b, +x, +y, r, +ls}:
      match b:
        case Game.Node{}:
          +ws = P.shift_links(ls, dx, dy)
          +o = S.offsets(x, y, ls)
          +i = Nat.sub(x, dx)
          +j = Nat.sub(y, dy)
          Y.both(Y.fit(8n, S.many(Y.Two<Y.Signed>, S.offsets(i, j, ws))), S.points_fit(S.offsets(i, j, ws)),
            node_fit(i, j, x, y, ls, ws, M.shift_fewer(ls, dx, dy),
              Y.and_left(Y.fit(8n, S.many(Y.Two<Y.Signed>, o)), S.points_fit(o), e)),
            points_shift(ls, x, y, dx, dy, lx, ly, Y.and_right(Y.fit(8n, S.many(Y.Two<Y.Signed>, o)), S.points_fit(o), e)))
        case Game.Smelter{}:
          bare_shift(ls, x, y, Nat.sub(x, dx), Nat.sub(y, dy), dx, dy, e)
        case Game.Conveyor{}:
          bare_shift(ls, x, y, Nat.sub(x, dx), Nat.sub(y, dy), dx, dy, e)
        case Game.Titanium{}:
          bare_shift(ls, x, y, Nat.sub(x, dx), Nat.sub(y, dy), dx, dy, e)

def aims_shifts(us: +List<Game.Tile>, +dx: Nat, +dy: Nat, +fx: Yes(P.floor(us, P.X{}, dx)),
    +fy: Yes(P.floor(us, P.Y{}, dy)), +e: Yes(all_aims(us))) -> Yes(all_aims(P.shift_all(us, dx, dy))):
  match us:
    case Nil{}:
      {==}
    case +t <> +r:
      Y.both(aims(P.shift(t, dx, dy)), all_aims(P.shift_all(r, dx, dy)),
        aims_shift(t, dx, dy, P.and_l(Nat.is_le(dx, P.pos(P.X{}, t)), P.floor(r, P.X{}, dx), fx),
          P.and_l(Nat.is_le(dy, P.pos(P.Y{}, t)), P.floor(r, P.Y{}, dy), fy), Y.and_left(aims(t), all_aims(r), e)),
        aims_shifts(r, dx, dy, P.and_r(Nat.is_le(dx, P.pos(P.X{}, t)), P.floor(r, P.X{}, dx), fx),
          P.and_r(Nat.is_le(dy, P.pos(P.Y{}, t)), P.floor(r, P.Y{}, dy), fy), Y.and_right(aims(t), all_aims(r), e)))

def many_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>) ->
    {S.many(Game.Tile, M.trim_all(ts, us)) == S.many(Game.Tile, us) : Nat}:
  match us:
    case Nil{}:
      {==}
    case t <> +r:
      A.succ_cong(S.many(Game.Tile, M.trim_all(ts, r)), S.many(Game.Tile, r), many_trim(r, ts))

def many_shift(us: +List<Game.Tile>, +dx: Nat, +dy: Nat) ->
    {S.many(Game.Tile, P.shift_all(us, dx, dy)) == S.many(Game.Tile, us) : Nat}:
  match us:
    case Nil{}:
      {==}
    case t <> +r:
      A.succ_cong(S.many(Game.Tile, P.shift_all(r, dx, dy)), S.many(Game.Tile, r), many_shift(r, dx, dy))

def near_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +a: P.Axis, +b: Nat) ->
    {near(M.trim_all(ts, us), a, b) == near(us, a, b) : Bool}:
  match us:
    case Nil{}:
      {==}
    case Game.Tile{c, +x, +y, r, ls} <> +more:
      Equal.cong(Bool, Bool, z => Bool.and(Y.fit(16n, Nat.sub(P.pick(a, x, y), b)), z),
        near(M.trim_all(ts, more), a, b), near(more, a, b), near_trim(more, ts, a, b))

# After the move every tile is within 2^16 of the origin.
def near_shift(us: +List<Game.Tile>, +a: P.Axis, +dx: Nat, +dy: Nat, +e: Yes(near(us, a, P.pick(a, dx, dy)))) ->
    Yes(near(P.shift_all(us, dx, dy), a, 0n)):
  match us:
    case Nil{}:
      {==}
    case +t <> +r:
      +q = Nat.sub(P.pos(a, t), P.pick(a, dx, dy))
      %Equal.sym(Nat, P.pos(a, P.shift(t, dx, dy)), q, P.pos_shift(a, t, dx, dy)) :
        Yes(Bool.and(Y.fit(16n, Nat.sub(_, 0n)), near(P.shift_all(r, dx, dy), a, 0n)))
      %Equal.sym(Nat, Nat.sub(q, 0n), q, P.sub_zero(q)) :
        Yes(Bool.and(Y.fit(16n, _), near(P.shift_all(r, dx, dy), a, 0n)))
      Y.both(Y.fit(16n, q), near(P.shift_all(r, dx, dy), a, 0n), Y.and_left(Y.fit(16n, q), near(r, a, P.pick(a, dx, dy)), e),
        near_shift(r, a, dx, dy, Y.and_right(Y.fit(16n, q), near(r, a, P.pick(a, dx, dy)), e)))

def yes_eq(+a: Bool, -b: Bool, e: {a == b : Bool}, ok: Yes(b)) -> Yes(a):
  Equal.trans(Bool, a, b, True{}, e, ok)

def few_eq(+m: Nat, +n: Nat, e: {m == n : Nat}, ok: Yes(S.few(n))) -> Yes(S.few(m)):
  %Equal.sym(Nat, m, n, e) : Yes(S.few(_))
  ok

def near_low(+ts: +List<Game.Tile>, +a: P.Axis, -b: Nat, e: {P.low(ts, a) == b : Nat}, ok: Yes(near(ts, a, b))) ->
    Yes(near(ts, a, P.low(ts, a))):
  %Equal.sym(Nat, P.low(ts, a), b, e) : Yes(near(ts, a, _))
  ok

def Six(+ts: +List<Game.Tile>) -> Type:
  Yes(P.filled(ts)) & (Yes(P.separate(ts)) & (Yes(S.few(S.many(Game.Tile, ts))) & (Yes(all_aims(ts)) &
    (Yes(near(ts, P.X{}, P.low(ts, P.X{}))) & Yes(near(ts, P.Y{}, P.low(ts, P.Y{})))))))

def six(+ts: +List<Game.Tile>, +e: Yes(wvalid_tiles(ts))) -> Six(ts):
  unpack6(P.filled(ts), P.separate(ts), S.few(S.many(Game.Tile, ts)), all_aims(ts),
    near(ts, P.X{}, P.low(ts, P.X{})), near(ts, P.Y{}, P.low(ts, P.Y{})), e)

def unsix(+ts: +List<Game.Tile>, e: Six(ts)) -> Yes(wvalid_tiles(ts)):
  pack6(P.filled(ts), P.separate(ts), S.few(S.many(Game.Tile, ts)), all_aims(ts),
    near(ts, P.X{}, P.low(ts, P.X{})), near(ts, P.Y{}, P.low(ts, P.Y{})), e)

def trimmed_at(+ts: +List<Game.Tile>, p: Six(ts)) -> Six(M.trim_all(ts, ts)):
  (f, s, fw, am, nx, ny) = p
  +vs = M.trim_all(ts, ts)
  +lx = P.low(ts, P.X{})
  +ly = P.low(ts, P.Y{})
  (yes_eq(P.filled(vs), P.filled(ts), M.filled_trim(ts, ts), f),
    yes_eq(P.separate(vs), P.separate(ts), M.separate_trim(ts, ts), s),
    few_eq(S.many(Game.Tile, vs), S.many(Game.Tile, ts), many_trim(ts, ts), fw),
    aims_trims(ts, ts, am),
    near_low(vs, P.X{}, lx, M.low_trim(ts, ts, P.X{}),
      yes_eq(near(vs, P.X{}, lx), near(ts, P.X{}, lx), near_trim(ts, ts, P.X{}, lx), nx)),
    near_low(vs, P.Y{}, ly, M.low_trim(ts, ts, P.Y{}),
      yes_eq(near(vs, P.Y{}, ly), near(ts, P.Y{}, ly), near_trim(ts, ts, P.Y{}, ly), ny)))

def moved_at(+vs: +List<Game.Tile>, p: Six(vs)) -> Six(P.moved(vs)):
  (f, s, fw, am, nx, ny) = p
  +dx = P.low(vs, P.X{})
  +dy = P.low(vs, P.Y{})
  +us = P.shift_all(vs, dx, dy)
  (yes_eq(P.filled(us), P.filled(vs), P.filled_shift(vs, dx, dy), f),
    yes_eq(P.separate(us), P.separate(vs), P.separate_shift(vs, dx, dy, P.low_floor(vs, P.X{}), P.low_floor(vs, P.Y{})), s),
    few_eq(S.many(Game.Tile, us), S.many(Game.Tile, vs), many_shift(vs, dx, dy), fw),
    aims_shifts(vs, dx, dy, P.low_floor(vs, P.X{}), P.low_floor(vs, P.Y{}), am),
    near_low(us, P.X{}, 0n, P.moved_low(vs, P.X{}), near_shift(vs, P.X{}, dx, dy, nx)),
    near_low(us, P.Y{}, 0n, P.moved_low(vs, P.Y{}), near_shift(vs, P.Y{}, dx, dy, ny)))

def norm_six(l: Game.Layout, +e: Yes(wvalid(l))) -> Six(P.tiles(wnorm(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      moved_at(M.trim_all(ts, ts), trimmed_at(ts, six(ts, e)))

def keep_valid_at(l: Game.Layout, +e: Yes(wvalid(l))) -> Yes(wvalid(wnorm(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      +l0 = {Game.Layout{w, h, ts} : Game.Layout}
      unsix(P.tiles(wnorm(l0)), norm_six(l0, e))

def wnormal_at(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +e: Yes(wvalid(Game.Layout{w, h, ts}))) ->
    Yes(wnormal(wnorm(Game.Layout{w, h, ts}))):
  +l0 = {Game.Layout{w, h, ts} : Game.Layout}
  +n = M.norm(l0)
  +m = wnorm(l0)
  +vs = M.trim_all(ts, ts)
  +dx = P.low(vs, P.X{})
  +dy = P.low(vs, P.Y{})
  +a = Nat.is_eq(P.header(P.X{}, m), Nat.min(P.w(m), 128n))
  +b = Nat.is_eq(P.header(P.Y{}, m), Nat.min(P.h(m), 128n))
  +c = Nat.is_eq(P.low(P.tiles(m), P.X{}), 0n)
  +d = Nat.is_eq(P.low(P.tiles(m), P.Y{}), 0n)
  +nt = M.neat(P.tiles(m), P.tiles(m))
  P.and_i(wvalid(m), Bool.and(wtight(m), nt), keep_valid_at(l0, e),
    P.and_i(wtight(m), nt,
      P.and_i(a, Bool.and(b, Bool.and(c, d)), A.is_eq_of_eq(Nat.min(P.w(m), 128n), Nat.min(P.w(m), 128n), {==}),
        P.and_i(b, Bool.and(c, d), A.is_eq_of_eq(Nat.min(P.h(m), 128n), Nat.min(P.h(m), 128n), {==}),
          P.and_i(c, d, A.is_eq_of_eq(P.low(P.tiles(m), P.X{}), 0n, P.normal_low(P.X{}, M.cull(l0))),
            A.is_eq_of_eq(P.low(P.tiles(m), P.Y{}), 0n, P.normal_low(P.Y{}, M.cull(l0)))))),
      M.shifts_neat(vs, vs, dx, dy, P.low_floor(vs, P.X{}), P.low_floor(vs, P.Y{}), P.low_floor(vs, P.X{}),
        P.low_floor(vs, P.Y{}), M.cull_neat(l0))))

def is_normal_at(l: Game.Layout, +e: Yes(wvalid(l))) -> Yes(wnormal(wnorm(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      wnormal_at(w, h, ts, e)

def near_fits(us: +List<Game.Tile>, +a: P.Axis, +e: Yes(near(us, a, 0n))) -> Yes(fits16(us, a)):
  match us:
    case Nil{}:
      {==}
    case +t <> +r:
      +p = P.pos(a, t)
      Y.both(Y.fit(16n, p), fits16(r, a),
        %P.sub_zero(p) : Yes(Y.fit(16n, _))
        Y.and_left(Y.fit(16n, Nat.sub(p, 0n)), near(r, a, 0n), e),
        near_fits(r, a, Y.and_right(Y.fit(16n, Nat.sub(p, 0n)), near(r, a, 0n), e)))

def near_zero(+us: +List<Game.Tile>, +a: P.Axis, z: {P.low(us, a) == 0n : Nat}, e: Yes(near(us, a, P.low(us, a)))) ->
    Yes(near(us, a, 0n)):
  %z : Yes(near(us, a, _))
  e

def wfits_of(+w: Nat, +h: Nat, +us: +List<Game.Tile>, lw: Yes(Nat.is_le(w, 128n)), lh: Yes(Nat.is_le(h, 128n)),
    p: Six(us), +zx: {P.low(us, P.X{}) == 0n : Nat}, +zy: {P.low(us, P.Y{}) == 0n : Nat}) ->
    Yes(wfits(Game.Layout{w, h, us})):
  (f, s, fw, am, nx, ny) = p
  pack10(Nat.is_le(w, 128n), Nat.is_le(h, 128n), S.few(S.many(Game.Tile, us)), all_aims(us), fits16(us, P.X{}),
    fits16(us, P.Y{}), P.filled(us), Nat.is_eq(P.low(us, P.X{}), 0n), Nat.is_eq(P.low(us, P.Y{}), 0n), P.separate(us),
    (lw, lh, fw, am, near_fits(us, P.X{}, near_zero(us, P.X{}, zx, nx)), near_fits(us, P.Y{}, near_zero(us, P.Y{}, zy, ny)),
      f, A.is_eq_of_eq(P.low(us, P.X{}), 0n, zx), A.is_eq_of_eq(P.low(us, P.Y{}), 0n, zy), s))

def norm_fits_at(l: Game.Layout, +e: Yes(wvalid(l))) -> Yes(wfits(wnorm(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      +l0 = {Game.Layout{w, h, ts} : Game.Layout}
      +n = M.norm(l0)
      wfits_of(Nat.min(P.w(n), 128n), Nat.min(P.h(n), 128n), P.tiles(n), P.min_le_r(P.w(n), 128n),
        P.min_le_r(P.h(n), 128n), norm_six(l0, e), P.normal_low(P.X{}, M.cull(l0)), P.normal_low(P.Y{}, M.cull(l0)))

# The rest of what Lift.generate asks
# -----------------------------------

def keep_w_at(l: Game.Layout) -> {P.w(wnorm(l)) == P.w(l) : Nat}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      M.keep_w(Game.Layout{w, h, ts})

def keep_h_at(l: Game.Layout) -> {P.h(wnorm(l)) == P.h(l) : Nat}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      M.keep_h(Game.Layout{w, h, ts})

def keep_items_at(l: Game.Layout) -> {P.items(wnorm(l)) == P.items(l) : Nat}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      M.keep_items(Game.Layout{w, h, ts})

def six_separate(-ts: +List<Game.Tile>, p: Six(ts)) -> Yes(P.separate(ts)):
  (f, s, fw, am, nx, ny) = p
  s

# Every tile costs at most 14 items a cell, and separate tiles fit their box.
def per_tile_at(l: Game.Layout, +e: Yes(wvalid(l))) -> Yes(Nat.is_le(P.items(l), Nat.mul(14n, Nat.mul(P.w(l), P.h(l))))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      +sx = P.span(ts, P.X{})
      +sy = P.span(ts, P.Y{})
      M.paid(P.cost_sum(ts), sx, sy, 14n,
        Price.widen(P.cost_sum(ts), P.area_sum(ts), Nat.mul(sx, sy), 14n, Price.tiles_price(~14n, ~Price.per_tile, ts),
          P.packed(ts, six_separate(ts, six(ts, e)))))

def round_at(l: Game.Layout, +ok: Yes(wfits(l))) -> {M.seen(wencode(l)) == Some{l} : M.Print()}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      wround(Game.Layout{w, h, ts}, ok)

# Lift.generate with the wide forms
# ---------------------------------

law wgenerate:
  for ~R: Data
  for ~runs: R -> Game.Layout -> Nat -> Type
  for ~keep: @r:R -> @l:Game.Layout -> @n:Nat -> Yes(wvalid(l)) -> runs(r, l, n) -> runs(r, wnorm(l), n)
  for ~search: @r:R -> @a:Nat -> @c:Nat ->
    G.decide(Lift.found(Game.Layout, R, l => wnormal(l), l => wvalid(l), runs, P.w, P.h, P.items, r, a, c))
  for +r: R
  for +area: Nat
  for +cost: Nat
  for positive: Yes(Nat.is_lt(0n, area))
  for start: Lift.possible(Game.Layout, R, l => wvalid(l), runs, P.w, P.h, P.items, r, area, cost)
  Opt.result(R, r, x => Lift.placed(Game.Layout, M.seen, l => wvalid(l), x),
    r => x => n => Lift.serves(Game.Layout, R, M.seen, runs, r, x, n),
    x => Lift.tally(Game.Layout, M.seen, P.w, 0n, x), x => Lift.tally(Game.Layout, M.seen, P.h, 0n, x),
    x => Lift.tally(Game.Layout, M.seen, P.items, 0n, x))

def wgenerate(R, runs, keep, search, r, area, cost, positive, start):
  Lift.generate(~Game.Layout, ~R, ~M.seen, ~wencode, ~(+l => wfits(l)), ~(l => +ok => round_at(l, ok)),
    ~(+l => wvalid(l)), ~runs, ~P.w, ~P.h, ~P.items, ~(+l => wnorm(l)), ~(+l => wnormal(l)),
    ~(l => +ok => is_normal_at(l, ok)), ~(l => +ok => norm_fits_at(l, ok)), ~(l => +ok => keep_valid_at(l, ok)),
    ~keep, ~(l => ok => keep_w_at(l)), ~(l => ok => keep_h_at(l)), ~(l => ok => keep_items_at(l)), ~14n,
    ~(l => +ok => per_tile_at(l, ok)), ~search, r, area, cost, positive, start)

# From wide-valid files to every file
# -----------------------------------

def lift_legal(+y: +List<U32>,
    legal: Lift.placed(Game.Layout, M.decode, l => M.some_block(l), y) & M.Full(M.seen(y))) ->
    Lift.placed(Game.Layout, M.seen, l => wvalid(l), y) & M.Full(M.seen(y)):
  (some, full) = legal
  (placed_wide(y, some), full)

def wwiden(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R,
    e: M.Best(R, r, x => Lift.placed(Game.Layout, M.seen, l => wvalid(l), x), runs)) -> M.Real(R, r, runs):
  (+x, +n, pos, (ok, full), works, space, best) = e
  (x, n, pos, (legal_wide(M.decode(x), ok), full), works, space,
    +y => +k => +copies => legal => works_y => best(y, k, copies, lift_legal(y, legal), works_y))

# The whole theorem: the answer beats every file that decodes and holds a
# block, each judged on what it builds, for a first blueprint of any area.
law generate_all:
  for ~R: Data
  for ~runs: R -> Game.Layout -> Nat -> Type
  for ~keep: @r:R -> @l:Game.Layout -> @n:Nat -> Yes(wvalid(l)) -> runs(r, l, n) -> runs(r, wnorm(l), n)
  for ~search: @r:R -> @a:Nat -> @c:Nat ->
    G.decide(Lift.found(Game.Layout, R, l => wnormal(l), l => wvalid(l), runs, P.w, P.h, P.items, r, a, c))
  for +r: R
  for +area: Nat
  for +cost: Nat
  for positive: Yes(Nat.is_lt(0n, area))
  for start: Lift.possible(Game.Layout, R, l => wvalid(l), runs, P.w, P.h, P.items, r, area, cost)
  Opt.result(R, r, x => Lift.placed(Game.Layout, M.decode, l => M.some_block(l), x),
    r => x => n => Lift.serves(Game.Layout, R, M.seen, runs, r, x, n),
    x => Lift.tally(Game.Layout, M.seen, P.w, 0n, x), x => Lift.tally(Game.Layout, M.seen, P.h, 0n, x),
    x => Lift.tally(Game.Layout, M.seen, P.items, 0n, x))

def generate_all(R, runs, keep, search, r, area, cost, positive, start):
  wwiden(R, runs, r, wgenerate(~R, ~runs, ~keep, ~search, r, area, cost, positive, start))

# The kernel checks a template only where something instantiates it. Nothing
# runs in this smallest model, so the search is empty and no seed exists.
def idle_search(-r: Unit, -a: Nat, -c: Nat,
    e: Lift.found(Game.Layout, Unit, l => wnormal(l), l => wvalid(l), M.idle, P.w, P.h, P.items, r, a, c)) -> Empty:
  (l, in, n, pos, ok, works, rest) = e
  works

def nothing(+area: Nat, +cost: Nat, positive: Yes(Nat.is_lt(0n, area)),
    start: Lift.possible(Game.Layout, Unit, l => wvalid(l), M.idle, P.w, P.h, P.items, Unit{}, area, cost)) ->
    M.Real(Unit, Unit{}, M.idle):
  generate_all(~Unit, ~M.idle, ~(r => l => n => ok => works => Empty.absurd(Empty, works)),
    ~(r => a => c => Inr{e => idle_search(r, a, c, e)}), Unit{}, area, cost, positive, start)
