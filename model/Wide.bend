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
