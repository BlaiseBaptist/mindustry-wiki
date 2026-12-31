import Base
import ./Arith.bend as A

# How many squares fit in a box, for blocks of any size: the part of a size
# limit that is geometry alone. It says nothing about a game or a recipe.
#
# Give every column and every row of the box a weight. Squares that don't
# overlap and lie in the box then have a total weight (columns times rows) of at
# most that of the box (`packed`). With weight 1 everywhere this counts tiles.
# With weight 1 on every s-th column and row it counts squares of side s: each
# has exactly one such crossing.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# A square block: its lower left tile, from 0, and its side.
type Sq is Data:
  Sq{x: Nat, y: Nat, s: Nat}

# ---- A stretch of tiles ----

# i is one of the s places from x on.
def on(i: Nat, x: Nat, s: Nat) -> Bool:
  match i x s:
    case _ 0n 0n:
      False{}
    case 0n 0n 1n+q:
      True{}
    case 0n 1n+p s:
      False{}
    case 1n+k 0n 1n+q:
      on(k, 0n, q)
    case 1n+k 1n+p s:
      on(k, p, s)

def bit(b: Bool) -> Nat:
  match b:
    case True{}:
      1n
    case False{}:
      0n

def total(gs: +List<Nat>) -> Nat:
  match gs:
    case Nil{}:
      0n
    case Con{g, r}:
      Nat.add(g, total(r))

# The weight of the s places from x on.
def win(gs: +List<Nat>, x: Nat, s: Nat) -> Nat:
  match gs x s:
    case Nil{} x s:
      0n
    case Con{g, r} 0n 0n:
      0n
    case Con{g, r} 0n 1n+q:
      Nat.add(g, win(r, 0n, q))
    case Con{g, r} 1n+p s:
      win(r, p, s)

# The same as a sum over all places, the first of which is number k.
def sift(gs: +List<Nat>, +k: Nat, +x: Nat, +s: Nat) -> Nat:
  match gs:
    case Nil{}:
      0n
    case Con{g, r}:
      Nat.add(Nat.mul(g, bit(on(k, x, s))), sift(r, 1n+k, x, s))

def on_none(k: Nat) -> {on(k, 0n, 0n) == False{} : Bool}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      {==}

def sift_none(gs: +List<Nat>, +k: Nat) -> {sift(gs, k, 0n, 0n) == 0n : Nat}:
  match gs:
    case Nil{}:
      {==}
    case Con{+g, +r}:
      %Equal.sym(Bool, on(k, 0n, 0n), False{}, on_none(k)) : {Nat.add(Nat.mul(g, bit(_)), sift(r, 1n+k, 0n, 0n)) == 0n : Nat}
      %Equal.sym(Nat, Nat.mul(g, 0n), 0n, A.mul_zero(g)) : {Nat.add(_, sift(r, 1n+k, 0n, 0n)) == 0n : Nat}
      sift_none(r, 1n+k)

def sift_step(gs: +List<Nat>, +k: Nat, +x: Nat, +s: Nat) -> {sift(gs, 1n+k, 1n+x, s) == sift(gs, k, x, s) : Nat}:
  match gs:
    case Nil{}:
      {==}
    case Con{+g, +r}:
      %sift_step(r, 1n+k, x, s) : {Nat.add(Nat.mul(g, bit(on(k, x, s))), sift(r, 2n+k, 1n+x, s)) == Nat.add(Nat.mul(g, bit(on(k, x, s))), _) : Nat}
      {==}

def sift_less(gs: +List<Nat>, +k: Nat, +q: Nat) -> {sift(gs, 1n+k, 0n, 1n+q) == sift(gs, k, 0n, q) : Nat}:
  match gs:
    case Nil{}:
      {==}
    case Con{+g, +r}:
      %sift_less(r, 1n+k, q) : {Nat.add(Nat.mul(g, bit(on(k, 0n, q))), sift(r, 2n+k, 0n, 1n+q)) == Nat.add(Nat.mul(g, bit(on(k, 0n, q))), _) : Nat}
      {==}

def sift_win(gs: +List<Nat>, +x: Nat, +s: Nat) -> {sift(gs, 0n, x, s) == win(gs, x, s) : Nat}:
  match gs x s:
    case Nil{} +x +s:
      {==}
    case Con{+g, +r} 0n 0n:
      sift_none(g <> r, 0n)
    case Con{+g, +r} 0n 1n++q:
      %sift_win(r, 0n, q) : {Nat.add(Nat.mul(g, 1n), sift(r, 1n, 0n, 1n+q)) == Nat.add(g, _) : Nat}
      %Equal.sym(Nat, sift(r, 1n, 0n, 1n+q), sift(r, 0n, 0n, q), sift_less(r, 0n, q)) : {Nat.add(Nat.mul(g, 1n), _) == Nat.add(g, sift(r, 0n, 0n, q)) : Nat}
      %Equal.sym(Nat, Nat.mul(g, 1n), g, A.mul_one(g)) : {Nat.add(_, sift(r, 0n, 0n, q)) == Nat.add(g, sift(r, 0n, 0n, q)) : Nat}
      {==}
    case Con{+g, +r} 1n++p +s:
      %sift_win(r, p, s) : {Nat.add(Nat.mul(g, 0n), sift(r, 1n, 1n+p, s)) == _ : Nat}
      %Equal.sym(Nat, sift(r, 1n, 1n+p, s), sift(r, 0n, p, s), sift_step(r, 0n, p, s)) : {Nat.add(Nat.mul(g, 0n), _) == sift(r, 0n, p, s) : Nat}
      %Equal.sym(Nat, Nat.mul(g, 0n), 0n, A.mul_zero(g)) : {Nat.add(_, sift(r, 0n, p, s)) == sift(r, 0n, p, s) : Nat}
      {==}

# ---- Squares that don't overlap cover a tile once ----

def covers(t: Sq, +i: Nat, +j: Nat) -> Bool:
  match t:
    case Sq{x, y, +s}:
      Bool.and(on(i, x, s), on(j, y, s))

def cover(ts: +List<Sq>, +i: Nat, +j: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(bit(covers(t, i, j)), cover(r, i, j))

# The s places from x on and the t places from y on have one in common.
def share(+x: Nat, +s: Nat, +y: Nat, +t: Nat) -> Bool:
  Bool.and(Nat.is_lt(x, Nat.add(y, t)), Nat.is_lt(y, Nat.add(x, s)))

def meets(a: Sq, b: Sq) -> Bool:
  match a b:
    case Sq{x, y, +s} Sq{p, q, +t}:
      Bool.and(share(x, s, p, t), share(y, s, q, t))

def clear(ts: +List<Sq>, +a: Sq) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(Bool.not(meets(a, t)), clear(r, a))

def apart(ts: +List<Sq>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, +r}:
      Bool.and(clear(r, t), apart(r))

def and_l(a: Bool, -b: Bool, e: Yes(Bool.and(a, b))) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def and_r(a: Bool, -b: Bool, e: Yes(Bool.and(a, b))) -> Yes(b):
  match a:
    case True{}:
      e
    case False{}:
      Empty.absurd(Yes(b), A.false_true(e))

def and_i(a: Bool, -b: Bool, x: Yes(a), y: Yes(b)) -> Yes(Bool.and(a, b)):
  match a:
    case True{}:
      y
    case False{}:
      x

def on_from(i: Nat, x: Nat, s: Nat, e: Yes(on(i, x, s))) -> Yes(Nat.is_le(x, i)):
  match i x s:
    case i 0n s:
      A.zero_le(i)
    case 0n 1n+p s:
      e
    case 1n+k 1n+p s:
      on_from(k, p, s, e)

def on_to(i: Nat, x: Nat, s: Nat, e: Yes(on(i, x, s))) -> Yes(Nat.is_lt(i, Nat.add(x, s))):
  match i x s:
    case i 0n 0n:
      Empty.absurd(Yes(Nat.is_lt(i, 0n)), A.false_true((%on_none(i) : Yes(_) e)))
    case 0n 0n 1n+q:
      {==}
    case 0n 1n+p s:
      {==}
    case 1n+k 0n 1n+q:
      on_to(k, 0n, q, e)
    case 1n+k 1n+p s:
      on_to(k, p, s, e)

def on_share(+i: Nat, +x: Nat, +s: Nat, +y: Nat, +t: Nat, +a: Yes(on(i, x, s)), +b: Yes(on(i, y, t))) -> Yes(share(x, s, y, t)):
  and_i(Nat.is_lt(x, Nat.add(y, t)), Nat.is_lt(y, Nat.add(x, s)),
    A.le_lt_trans(x, i, Nat.add(y, t), on_from(i, x, s, a), on_to(i, y, t, b)),
    A.le_lt_trans(y, i, Nat.add(x, s), on_from(i, y, t, b), on_to(i, x, s, a)))

def both_meet(a: Sq, b: Sq, +i: Nat, +j: Nat, +e: Yes(covers(a, i, j)), +f: Yes(covers(b, i, j))) -> Yes(meets(a, b)):
  match a b:
    case Sq{+x, +y, +s} Sq{+p, +q, +t}:
      and_i(share(x, s, p, t), share(y, s, q, t),
        on_share(i, x, s, p, t, and_l(on(i, x, s), on(j, y, s), e), and_l(on(i, p, t), on(j, q, t), f)),
        on_share(j, y, s, q, t, and_r(on(i, x, s), on(j, y, s), e), and_r(on(i, p, t), on(j, q, t), f)))

def not_both(b: Bool, x: Yes(b), y: Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      A.false_true(y)
    case False{}:
      A.false_true(x)

def none_go(c: Bool, +a: Sq, +t: Sq, +i: Nat, +j: Nat, +n: Nat, +m: {covers(t, i, j) == c : Bool}, e: Yes(covers(a, i, j)), f: Yes(Bool.not(meets(a, t))), z: {n == 0n : Nat}) ->
    {Nat.add(bit(c), n) == 0n : Nat}:
  match c:
    case True{}:
      Empty.absurd({1n+n == 0n : Nat}, not_both(meets(a, t), both_meet(a, t, i, j, e, m), f))
    case False{}:
      z

# Where a stands, nothing clear of a stands.
def none(ts: +List<Sq>, +a: Sq, +i: Nat, +j: Nat, +e: Yes(covers(a, i, j)), +f: Yes(clear(ts, a))) -> {cover(ts, i, j) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      none_go(covers(t, i, j), a, t, i, j, cover(r, i, j), {==}, e, and_l(Bool.not(meets(a, t)), clear(r, a), f),
        none(r, a, i, j, e, and_r(Bool.not(meets(a, t)), clear(r, a), f)))

def once_go(c: Bool, +t: Sq, +r: +List<Sq>, +i: Nat, +j: Nat, m: {covers(t, i, j) == c : Bool}, f: Yes(clear(r, t)), h: Yes(Nat.is_le(cover(r, i, j), 1n))) ->
    Yes(Nat.is_le(Nat.add(bit(c), cover(r, i, j)), 1n)):
  match c:
    case True{}:
      %Equal.sym(Nat, cover(r, i, j), 0n, none(r, t, i, j, m, f)) : Yes(Nat.is_le(1n+_, 1n))
      {==}
    case False{}:
      h

def once(ts: +List<Sq>, +i: Nat, +j: Nat, +e: Yes(apart(ts))) -> Yes(Nat.is_le(cover(ts, i, j), 1n)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      once_go(covers(t, i, j), t, r, i, j, {==}, and_l(clear(r, t), apart(r), e), once(r, i, j, and_r(clear(r, t), apart(r), e)))

# ---- The box, tile by tile ----

# Column i: the weight of its rows from number j on, each as often as it is covered.
def line(hs: +List<Nat>, +j: Nat, +i: Nat, +ts: +List<Sq>) -> Nat:
  match hs:
    case Nil{}:
      0n
    case Con{h, r}:
      Nat.add(Nat.mul(h, cover(ts, i, j)), line(r, 1n+j, i, ts))

def plane(gs: +List<Nat>, +i: Nat, +hs: +List<Nat>, +ts: +List<Sq>) -> Nat:
  match gs:
    case Nil{}:
      0n
    case Con{g, r}:
      Nat.add(Nat.mul(g, line(hs, 0n, i, ts)), plane(r, 1n+i, hs, ts))

def times_le(+g: Nat, +n: Nat, +m: Nat, h: Yes(Nat.is_le(n, m))) -> Yes(Nat.is_le(Nat.mul(g, n), Nat.mul(g, m))):
  A.mul_le_mul_l(g, n, m, h)

def line_le(hs: +List<Nat>, +j: Nat, +i: Nat, +ts: +List<Sq>, +e: Yes(apart(ts))) -> Yes(Nat.is_le(line(hs, j, i, ts), total(hs))):
  match hs:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      A.add_le_add(Nat.mul(h, cover(ts, i, j)), h, line(r, 1n+j, i, ts), total(r),
        (%A.mul_one(h) : Yes(Nat.is_le(Nat.mul(h, cover(ts, i, j)), _)) times_le(h, cover(ts, i, j), 1n, once(ts, i, j, e))),
        line_le(r, 1n+j, i, ts, e))

def plane_le(gs: +List<Nat>, +i: Nat, +hs: +List<Nat>, +ts: +List<Sq>, +e: Yes(apart(ts))) ->
    Yes(Nat.is_le(plane(gs, i, hs, ts), Nat.mul(total(gs), total(hs)))):
  match gs:
    case Nil{}:
      {==}
    case Con{+g, +r}:
      %Equal.sym(Nat, Nat.mul(Nat.add(g, total(r)), total(hs)), Nat.add(Nat.mul(g, total(hs)), Nat.mul(total(r), total(hs))), A.add_mul(g, total(r), total(hs))) :
        Yes(Nat.is_le(Nat.add(Nat.mul(g, line(hs, 0n, i, ts)), plane(r, 1n+i, hs, ts)), _))
      A.add_le_add(Nat.mul(g, line(hs, 0n, i, ts)), Nat.mul(g, total(hs)), plane(r, 1n+i, hs, ts), Nat.mul(total(r), total(hs)),
        times_le(g, line(hs, 0n, i, ts), total(hs), line_le(hs, 0n, i, ts, e)), plane_le(r, 1n+i, hs, ts, e))

# (a + b) + (c + d) = (a + c) + (b + d)
def swap(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Nat.add(Nat.add(a, b), Nat.add(c, d)) == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(a, Nat.add(b, Nat.add(c, d))), A.add_assoc(a, b, Nat.add(c, d))) :
    {_ == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(a, c), Nat.add(b, d)), Nat.add(a, Nat.add(c, Nat.add(b, d))), A.add_assoc(a, c, Nat.add(b, d))) :
    {Nat.add(a, Nat.add(b, Nat.add(c, d))) == _ : Nat}
  %A.add_left_comm(b, c, d) : {Nat.add(a, Nat.add(b, Nat.add(c, d))) == Nat.add(a, _) : Nat}
  {==}

def mix(a: Bool, +b: Nat, +h: Nat, +c: Nat, +S: Nat, +L: Nat, +ab: Bool, e: {bit(Bool.and(a, ab)) == Nat.mul(bit(a), b) : Nat}) ->
    {Nat.add(Nat.mul(h, Nat.add(bit(Bool.and(a, ab)), c)), Nat.add(Nat.mul(bit(a), S), L)) == Nat.add(Nat.mul(bit(a), Nat.add(Nat.mul(h, b), S)), Nat.add(Nat.mul(h, c), L)) : Nat}:
  match a:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Nat, bit(ab), Nat.mul(1n, b), e) : {Nat.add(Nat.mul(h, Nat.add(_, c)), Nat.add(Nat.mul(1n, S), L)) == Nat.add(Nat.mul(1n, Nat.add(Nat.mul(h, b), S)), Nat.add(Nat.mul(h, c), L)) : Nat}
      %Equal.sym(Nat, Nat.mul(1n, b), b, A.one_mul(b)) : {Nat.add(Nat.mul(h, Nat.add(_, c)), Nat.add(Nat.mul(1n, S), L)) == Nat.add(Nat.mul(1n, Nat.add(Nat.mul(h, b), S)), Nat.add(Nat.mul(h, c), L)) : Nat}
      %Equal.sym(Nat, Nat.mul(1n, S), S, A.one_mul(S)) : {Nat.add(Nat.mul(h, Nat.add(b, c)), Nat.add(_, L)) == Nat.add(Nat.mul(1n, Nat.add(Nat.mul(h, b), S)), Nat.add(Nat.mul(h, c), L)) : Nat}
      %Equal.sym(Nat, Nat.mul(1n, Nat.add(Nat.mul(h, b), S)), Nat.add(Nat.mul(h, b), S), A.one_mul(Nat.add(Nat.mul(h, b), S))) : {Nat.add(Nat.mul(h, Nat.add(b, c)), Nat.add(S, L)) == Nat.add(_, Nat.add(Nat.mul(h, c), L)) : Nat}
      %Equal.sym(Nat, Nat.mul(h, Nat.add(b, c)), Nat.add(Nat.mul(h, b), Nat.mul(h, c)), A.mul_add(h, b, c)) : {Nat.add(_, Nat.add(S, L)) == Nat.add(Nat.add(Nat.mul(h, b), S), Nat.add(Nat.mul(h, c), L)) : Nat}
      swap(Nat.mul(h, b), Nat.mul(h, c), S, L)

def bit_and(a: Bool, +b: Bool) -> {bit(Bool.and(a, b)) == Nat.mul(bit(a), bit(b)) : Nat}:
  match a:
    case False{}:
      {==}
    case True{}:
      Equal.sym(Nat, Nat.mul(1n, bit(b)), bit(b), A.one_mul(bit(b)))

def nil_line(a: Nat) -> {0n == Nat.add(Nat.mul(a, 0n), 0n) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      nil_line(p)

def line_add(hs: +List<Nat>, +j: Nat, +i: Nat, +x: Nat, +y: Nat, +s: Nat, +ts: +List<Sq>) ->
    {line(hs, j, i, Sq{x, y, s} <> ts) == Nat.add(Nat.mul(bit(on(i, x, s)), sift(hs, j, y, s)), line(hs, j, i, ts)) : Nat}:
  match hs:
    case Nil{}:
      nil_line(bit(on(i, x, s)))
    case Con{+h, +r}:
      %Equal.sym(Nat, line(r, 1n+j, i, Sq{x, y, s} <> ts), Nat.add(Nat.mul(bit(on(i, x, s)), sift(r, 1n+j, y, s)), line(r, 1n+j, i, ts)), line_add(r, 1n+j, i, x, y, s, ts)) :
        {Nat.add(Nat.mul(h, Nat.add(bit(Bool.and(on(i, x, s), on(j, y, s))), cover(ts, i, j))), _) ==
          Nat.add(Nat.mul(bit(on(i, x, s)), Nat.add(Nat.mul(h, bit(on(j, y, s))), sift(r, 1n+j, y, s))), Nat.add(Nat.mul(h, cover(ts, i, j)), line(r, 1n+j, i, ts))) : Nat}
      mix(on(i, x, s), bit(on(j, y, s)), h, cover(ts, i, j), sift(r, 1n+j, y, s), line(r, 1n+j, i, ts), on(j, y, s), bit_and(on(i, x, s), on(j, y, s)))

# g (a W + L) + (P W + Q) = (g a + P) W + (g L + Q)
def fold(+g: Nat, +a: Nat, +W: Nat, +L: Nat, +P: Nat, +Q: Nat) ->
    {Nat.add(Nat.mul(g, Nat.add(Nat.mul(a, W), L)), Nat.add(Nat.mul(P, W), Q)) == Nat.add(Nat.mul(Nat.add(Nat.mul(g, a), P), W), Nat.add(Nat.mul(g, L), Q)) : Nat}:
  %Equal.sym(Nat, Nat.mul(g, Nat.add(Nat.mul(a, W), L)), Nat.add(Nat.mul(g, Nat.mul(a, W)), Nat.mul(g, L)), A.mul_add(g, Nat.mul(a, W), L)) :
    {Nat.add(_, Nat.add(Nat.mul(P, W), Q)) == Nat.add(Nat.mul(Nat.add(Nat.mul(g, a), P), W), Nat.add(Nat.mul(g, L), Q)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(g, a), P), W), Nat.add(Nat.mul(Nat.mul(g, a), W), Nat.mul(P, W)), A.add_mul(Nat.mul(g, a), P, W)) :
    {Nat.add(Nat.add(Nat.mul(g, Nat.mul(a, W)), Nat.mul(g, L)), Nat.add(Nat.mul(P, W), Q)) == Nat.add(_, Nat.add(Nat.mul(g, L), Q)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(g, a), W), Nat.mul(g, Nat.mul(a, W)), A.mul_assoc(g, a, W)) :
    {Nat.add(Nat.add(Nat.mul(g, Nat.mul(a, W)), Nat.mul(g, L)), Nat.add(Nat.mul(P, W), Q)) == Nat.add(Nat.add(_, Nat.mul(P, W)), Nat.add(Nat.mul(g, L), Q)) : Nat}
  swap(Nat.mul(g, Nat.mul(a, W)), Nat.mul(g, L), Nat.mul(P, W), Q)

def plane_add(gs: +List<Nat>, +i: Nat, +hs: +List<Nat>, +x: Nat, +y: Nat, +s: Nat, +ts: +List<Sq>) ->
    {plane(gs, i, hs, Sq{x, y, s} <> ts) == Nat.add(Nat.mul(sift(gs, i, x, s), sift(hs, 0n, y, s)), plane(gs, i, hs, ts)) : Nat}:
  match gs:
    case Nil{}:
      {==}
    case Con{+g, +r}:
      %Equal.sym(Nat, plane(r, 1n+i, hs, Sq{x, y, s} <> ts), Nat.add(Nat.mul(sift(r, 1n+i, x, s), sift(hs, 0n, y, s)), plane(r, 1n+i, hs, ts)), plane_add(r, 1n+i, hs, x, y, s, ts)) :
        {Nat.add(Nat.mul(g, line(hs, 0n, i, Sq{x, y, s} <> ts)), _) == Nat.add(Nat.mul(Nat.add(Nat.mul(g, bit(on(i, x, s))), sift(r, 1n+i, x, s)), sift(hs, 0n, y, s)), Nat.add(Nat.mul(g, line(hs, 0n, i, ts)), plane(r, 1n+i, hs, ts))) : Nat}
      %Equal.sym(Nat, line(hs, 0n, i, Sq{x, y, s} <> ts), Nat.add(Nat.mul(bit(on(i, x, s)), sift(hs, 0n, y, s)), line(hs, 0n, i, ts)), line_add(hs, 0n, i, x, y, s, ts)) :
        {Nat.add(Nat.mul(g, _), Nat.add(Nat.mul(sift(r, 1n+i, x, s), sift(hs, 0n, y, s)), plane(r, 1n+i, hs, ts))) == Nat.add(Nat.mul(Nat.add(Nat.mul(g, bit(on(i, x, s))), sift(r, 1n+i, x, s)), sift(hs, 0n, y, s)), Nat.add(Nat.mul(g, line(hs, 0n, i, ts)), plane(r, 1n+i, hs, ts))) : Nat}
      fold(g, bit(on(i, x, s)), sift(hs, 0n, y, s), line(hs, 0n, i, ts), sift(r, 1n+i, x, s), plane(r, 1n+i, hs, ts))

# ---- The weight of the squares ----

def weigh(ts: +List<Sq>, +gs: +List<Nat>, +hs: +List<Nat>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{Sq{x, y, +s}, r}:
      Nat.add(Nat.mul(win(gs, x, s), win(hs, y, s)), weigh(r, gs, hs))

def plane_none(gs: +List<Nat>, +i: Nat, +hs: +List<Nat>) -> Yes(Nat.is_le(0n, plane(gs, i, hs, Nil{}))):
  A.zero_le(plane(gs, i, hs, Nil{}))

def weigh_plane(ts: +List<Sq>, +gs: +List<Nat>, +hs: +List<Nat>) -> Yes(Nat.is_le(weigh(ts, gs, hs), plane(gs, 0n, hs, ts))):
  match ts:
    case Nil{}:
      plane_none(gs, 0n, hs)
    case Con{Sq{+x, +y, +s}, +r}:
      %Equal.sym(Nat, plane(gs, 0n, hs, Sq{x, y, s} <> r), Nat.add(Nat.mul(sift(gs, 0n, x, s), sift(hs, 0n, y, s)), plane(gs, 0n, hs, r)), plane_add(gs, 0n, hs, x, y, s, r)) :
        Yes(Nat.is_le(Nat.add(Nat.mul(win(gs, x, s), win(hs, y, s)), weigh(r, gs, hs)), _))
      %Equal.sym(Nat, sift(gs, 0n, x, s), win(gs, x, s), sift_win(gs, x, s)) :
        Yes(Nat.is_le(Nat.add(Nat.mul(win(gs, x, s), win(hs, y, s)), weigh(r, gs, hs)), Nat.add(Nat.mul(_, sift(hs, 0n, y, s)), plane(gs, 0n, hs, r))))
      %Equal.sym(Nat, sift(hs, 0n, y, s), win(hs, y, s), sift_win(hs, y, s)) :
        Yes(Nat.is_le(Nat.add(Nat.mul(win(gs, x, s), win(hs, y, s)), weigh(r, gs, hs)), Nat.add(Nat.mul(win(gs, x, s), _), plane(gs, 0n, hs, r))))
      A.add_le_add_l(Nat.mul(win(gs, x, s), win(hs, y, s)), weigh(r, gs, hs), plane(gs, 0n, hs, r), weigh_plane(r, gs, hs))

# Squares that don't overlap weigh at most as much as the box.
law packed:
  for +ts: +List<Sq>
  for +gs: +List<Nat>
  for +hs: +List<Nat>
  for +e: Yes(apart(ts))
  Yes(Nat.is_le(weigh(ts, gs, hs), Nat.mul(total(gs), total(hs))))

def packed(ts, gs, hs, e):
  A.le_trans(weigh(ts, gs, hs), plane(gs, 0n, hs, ts), Nat.mul(total(gs), total(hs)), weigh_plane(ts, gs, hs), plane_le(gs, 0n, hs, ts, e))

# ---- Two ways to weigh ----

def ones(n: Nat) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+p:
      1n <> ones(p)

def total_ones(n: Nat) -> {total(ones(n)) == n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      A.succ_cong(total(ones(p)), p, total_ones(p))

def win_ones(n: Nat, x: Nat, s: Nat, h: Yes(Nat.is_le(Nat.add(x, s), n))) -> {win(ones(n), x, s) == s : Nat}:
  match n x s:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n+q:
      Empty.absurd({0n == 1n+q : Nat}, A.false_true(h))
    case 0n 1n+p s:
      Empty.absurd({0n == s : Nat}, A.false_true(h))
    case 1n+m 0n 0n:
      {==}
    case 1n+m 0n 1n+q:
      A.succ_cong(win(ones(m), 0n, q), q, win_ones(m, 0n, q, h))
    case 1n+m 1n+p s:
      win_ones(m, p, s, h)

# n places: k without weight, one with weight 1, then q without and one with, again and again.
def comb(n: Nat, k: Nat, +q: Nat) -> +List<Nat>:
  match n k:
    case 0n k:
      Nil{}
    case 1n+m 0n:
      1n <> comb(m, q, q)
    case 1n+m 1n+j:
      0n <> comb(m, j, q)

# How many squares of side 1 + q stand side by side in n tiles: n / (1 + q), rounded down.
def teeth(n: Nat, +q: Nat) -> Nat:
  total(comb(n, q, q))

def before(n: Nat, k: Nat, +q: Nat, m: Nat, h: Yes(Nat.is_le(m, k))) -> {win(comb(n, k, q), 0n, m) == 0n : Nat}:
  match n k m:
    case 0n k m:
      {==}
    case 1n+n 0n 0n:
      {==}
    case 1n+n 0n 1n+m:
      Empty.absurd({win(comb(1n+n, 0n, q), 0n, 1n+m) == 0n : Nat}, A.false_true(h))
    case 1n+n 1n+k 0n:
      {==}
    case 1n+n 1n+k 1n+m:
      before(n, k, q, m, h)

def first_tooth(n: Nat, k: Nat, +q: Nat, +r: Nat, a: Yes(Nat.is_le(1n+Nat.add(k, r), n)), +b: Yes(Nat.is_le(r, q))) ->
    {win(comb(n, k, q), 0n, 1n+Nat.add(k, r)) == 1n : Nat}:
  match n k:
    case 0n k:
      Empty.absurd({0n == 1n : Nat}, A.false_true(a))
    case 1n++n 0n:
      A.succ_cong(win(comb(n, q, q), 0n, r), 0n, before(n, q, q, r, b))
    case 1n+n 1n+k:
      first_tooth(n, k, q, r, a, b)

def any_tooth(n: Nat, k: Nat, +q: Nat, x: Nat, +a: Yes(Nat.is_le(Nat.add(x, 1n+q), n)), b: Yes(Nat.is_le(k, q))) ->
    {win(comb(n, k, q), x, 1n+q) == 1n : Nat}:
  match n k x:
    case +n +k 0n:
      +r = Nat.sub(q, k)
      +e = {A.add_sub_of_le(k, q, b) : {Nat.add(k, Nat.sub(q, k)) == q : Nat}}
      %e : {win(comb(n, k, q), 0n, 1n+_) == 1n : Nat}
      first_tooth(n, k, q, Nat.sub(q, k), (%Equal.sym(Nat, Nat.add(k, Nat.sub(q, k)), q, e) : Yes(Nat.is_le(1n+_, n)) a),
        (%e : Yes(Nat.is_le(Nat.sub(q, k), _)) A.le_add_l(k, Nat.sub(q, k))))
    case 0n k 1n+p:
      Empty.absurd({0n == 1n : Nat}, A.false_true(a))
    case 1n+n 0n 1n+p:
      any_tooth(n, q, q, p, a, A.le_refl(q))
    case 1n+n 1n+k 1n++p:
      any_tooth(n, k, q, p, a, A.le_trans(k, 1n+k, q, A.le_succ(k), b))

# ---- Machines of one size and other blocks in a box ----

def lies(t: Sq, +w: Nat, +h: Nat) -> Bool:
  match t:
    case Sq{x, y, +s}:
      Bool.and(Nat.is_le(Nat.add(x, s), w), Nat.is_le(Nat.add(y, s), h))

def inside(ts: +List<Sq>, +w: Nat, +h: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(lies(t, w, h), inside(r, w, h))

def area(ts: +List<Sq>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{Sq{x, y, +s}, r}:
      Nat.add(Nat.mul(s, s), area(r))

def len(ts: +List<Sq>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      1n+len(r)

def side_is(t: Sq, +s: Nat) -> Bool:
  match t:
    case Sq{x, y, z}:
      Nat.is_eq(z, s)

def all_side(ts: +List<Sq>, +s: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(side_is(t, s), all_side(r, s))

def join(ms: +List<Sq>, os: +List<Sq>) -> +List<Sq>:
  match ms:
    case Nil{}:
      os
    case Con{t, r}:
      t <> join(r, os)

def area_join(ms: +List<Sq>, +os: +List<Sq>, +s: Nat, +e: Yes(all_side(ms, s))) ->
    {area(join(ms, os)) == Nat.add(Nat.mul(len(ms), Nat.mul(s, s)), area(os)) : Nat}:
  match ms:
    case Nil{}:
      {==}
    case Con{Sq{+x, +y, +z}, +r}:
      %Equal.sym(Nat, area(join(r, os)), Nat.add(Nat.mul(len(r), Nat.mul(s, s)), area(os)), area_join(r, os, s, and_r(Nat.is_eq(z, s), all_side(r, s), e))) :
        {Nat.add(Nat.mul(z, z), _) == Nat.add(Nat.add(Nat.mul(s, s), Nat.mul(len(r), Nat.mul(s, s))), area(os)) : Nat}
      %Equal.sym(Nat, z, s, A.eq_of_is_eq(z, s, and_l(Nat.is_eq(z, s), all_side(r, s), e))) :
        {Nat.add(Nat.mul(_, _), Nat.add(Nat.mul(len(r), Nat.mul(s, s)), area(os))) == Nat.add(Nat.add(Nat.mul(s, s), Nat.mul(len(r), Nat.mul(s, s))), area(os)) : Nat}
      Equal.sym(Nat, Nat.add(Nat.add(Nat.mul(s, s), Nat.mul(len(r), Nat.mul(s, s))), area(os)), Nat.add(Nat.mul(s, s), Nat.add(Nat.mul(len(r), Nat.mul(s, s)), area(os))),
        A.add_assoc(Nat.mul(s, s), Nat.mul(len(r), Nat.mul(s, s)), area(os)))

def weigh_ones(ts: +List<Sq>, +w: Nat, +h: Nat, +e: Yes(inside(ts, w, h))) -> {weigh(ts, ones(w), ones(h)) == area(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Sq{+x, +y, +s}, +r}:
      +i = {and_l(lies(Sq{x, y, s}, w, h), inside(r, w, h), e) : Yes(lies(Sq{x, y, s}, w, h))}
      %Equal.sym(Nat, win(ones(w), x, s), s, win_ones(w, x, s, and_l(Nat.is_le(Nat.add(x, s), w), Nat.is_le(Nat.add(y, s), h), i))) :
        {Nat.add(Nat.mul(_, win(ones(h), y, s)), weigh(r, ones(w), ones(h))) == Nat.add(Nat.mul(s, s), area(r)) : Nat}
      %Equal.sym(Nat, win(ones(h), y, s), s, win_ones(h, y, s, and_r(Nat.is_le(Nat.add(x, s), w), Nat.is_le(Nat.add(y, s), h), i))) :
        {Nat.add(Nat.mul(s, _), weigh(r, ones(w), ones(h))) == Nat.add(Nat.mul(s, s), area(r)) : Nat}
      %Equal.sym(Nat, weigh(r, ones(w), ones(h)), area(r), weigh_ones(r, w, h, and_r(lies(Sq{x, y, s}, w, h), inside(r, w, h), e))) :
        {Nat.add(Nat.mul(s, s), _) == Nat.add(Nat.mul(s, s), area(r)) : Nat}
      {==}

def weigh_comb(ms: +List<Sq>, +os: +List<Sq>, +w: Nat, +h: Nat, +q: Nat, +e: Yes(inside(join(ms, os), w, h)), +f: Yes(all_side(ms, 1n+q))) ->
    Yes(Nat.is_le(len(ms), weigh(join(ms, os), comb(w, q, q), comb(h, q, q)))):
  match ms:
    case Nil{}:
      A.zero_le(weigh(os, comb(w, q, q), comb(h, q, q)))
    case Con{Sq{+x, +y, +z}, +r}:
      +i = {and_l(lies(Sq{x, y, z}, w, h), inside(join(r, os), w, h), e) : Yes(lies(Sq{x, y, z}, w, h))}
      +g = {A.eq_of_is_eq(z, 1n+q, and_l(Nat.is_eq(z, 1n+q), all_side(r, 1n+q), f)) : {z == 1n+q : Nat}}
      +a = {(%g : Yes(Nat.is_le(Nat.add(x, _), w)) and_l(Nat.is_le(Nat.add(x, z), w), Nat.is_le(Nat.add(y, z), h), i)) : Yes(Nat.is_le(Nat.add(x, 1n+q), w))}
      +b = {(%g : Yes(Nat.is_le(Nat.add(y, _), h)) and_r(Nat.is_le(Nat.add(x, z), w), Nat.is_le(Nat.add(y, z), h), i)) : Yes(Nat.is_le(Nat.add(y, 1n+q), h))}
      %Equal.sym(Nat, z, 1n+q, g) : Yes(Nat.is_le(1n+len(r), Nat.add(Nat.mul(win(comb(w, q, q), x, _), win(comb(h, q, q), y, _)), weigh(join(r, os), comb(w, q, q), comb(h, q, q)))))
      %Equal.sym(Nat, win(comb(w, q, q), x, 1n+q), 1n, any_tooth(w, q, q, x, a, A.le_refl(q))) :
        Yes(Nat.is_le(1n+len(r), Nat.add(Nat.mul(_, win(comb(h, q, q), y, 1n+q)), weigh(join(r, os), comb(w, q, q), comb(h, q, q)))))
      %Equal.sym(Nat, win(comb(h, q, q), y, 1n+q), 1n, any_tooth(h, q, q, y, b, A.le_refl(q))) :
        Yes(Nat.is_le(1n+len(r), Nat.add(Nat.mul(1n, _), weigh(join(r, os), comb(w, q, q), comb(h, q, q)))))
      weigh_comb(r, os, w, h, q, and_r(lies(Sq{x, y, z}, w, h), inside(join(r, os), w, h), e), and_r(Nat.is_eq(z, 1n+q), all_side(r, 1n+q), f))

# A w by h box can hold n machines of side 1 + q and e more tiles, as far as
# these two counts tell.
def fits(+w: Nat, +h: Nat, +q: Nat, +n: Nat, +e: Nat) -> Bool:
  Bool.and(Nat.is_le(n, Nat.mul(teeth(w, q), teeth(h, q))), Nat.is_le(Nat.add(Nat.mul(n, Nat.mul(1n+q, 1n+q)), e), Nat.mul(w, h)))

# THE ROOM. ms: the machines, all of side 1 + q. os: the other blocks.
law room:
  for +ms: +List<Sq>
  for +os: +List<Sq>
  for +w: Nat
  for +h: Nat
  for +q: Nat
  for +n: Nat
  for +e: Nat
  for +a: Yes(apart(join(ms, os)))
  for +b: Yes(inside(join(ms, os), w, h))
  for +c: Yes(all_side(ms, 1n+q))
  for +hn: Yes(Nat.is_le(n, len(ms)))
  for he: Yes(Nat.is_le(e, area(os)))
  Yes(fits(w, h, q, n, e))

def room(ms, os, w, h, q, n, e, a, b, c, hn, he):
  +ts = {join(ms, os) : +List<Sq>}
  +s = {Nat.mul(1n+q, 1n+q) : Nat}
  and_i(Nat.is_le(n, Nat.mul(teeth(w, q), teeth(h, q))), Nat.is_le(Nat.add(Nat.mul(n, s), e), Nat.mul(w, h)),
    A.le_trans(n, len(ms), Nat.mul(teeth(w, q), teeth(h, q)), hn,
      A.le_trans(len(ms), weigh(ts, comb(w, q, q), comb(h, q, q)), Nat.mul(teeth(w, q), teeth(h, q)), weigh_comb(ms, os, w, h, q, b, c),
        packed(ts, comb(w, q, q), comb(h, q, q), a))),
    A.le_trans(Nat.add(Nat.mul(n, s), e), Nat.add(Nat.mul(len(ms), s), area(os)), Nat.mul(w, h),
      A.add_le_add(Nat.mul(n, s), Nat.mul(len(ms), s), e, area(os), A.mul_le_mul_r(n, len(ms), s, hn), he),
      (%area_join(ms, os, 1n+q, c) : Yes(Nat.is_le(_, Nat.mul(w, h)))
       %weigh_ones(ts, w, h, b) : Yes(Nat.is_le(_, Nat.mul(w, h)))
       %total_ones(w) : Yes(Nat.is_le(weigh(ts, ones(w), ones(h)), Nat.mul(_, h)))
       %total_ones(h) : Yes(Nat.is_le(weigh(ts, ones(w), ones(h)), Nat.mul(total(ones(w)), _)))
       packed(ts, ones(w), ones(h), a))))

# ---- The least box ----

def shut(+w: Nat, +h: Nat, +q: Nat, +n: Nat, +e: Nat, +a: Nat) -> Bool:
  Bool.or(Nat.is_le(a, Nat.mul(w, h)), Bool.not(fits(w, h, q, n, e)))

def shut_row(h: Nat, +w: Nat, +q: Nat, +n: Nat, +e: Nat, +a: Nat) -> Bool:
  match h:
    case 0n:
      shut(w, 0n, q, n, e, a)
    case 1n++p:
      Bool.and(shut(w, 1n+p, q, n, e, a), shut_row(p, w, q, n, e, a))

def shut_all(w: Nat, +top: Nat, +q: Nat, +n: Nat, +e: Nat, +a: Nat) -> Bool:
  match w:
    case 0n:
      shut_row(top, 0n, q, n, e, a)
    case 1n++p:
      Bool.and(shut_row(top, 1n+p, q, n, e, a), shut_all(p, top, q, n, e, a))

# No box of less than a tiles holds n machines of side 1 + q and e tiles more.
def None_below(+a: Nat, +q: Nat, +n: Nat, +e: Nat) -> Data:
  Yes(shut_all(a, a, q, n, e, a))

def less(+h: Nat, +p: Nat, l: Yes(Nat.is_le(h, 1n+p)), y: {h == 1n+p : Nat} -> Empty) -> Yes(Nat.is_le(h, p)):
  match h p:
    case 0n p:
      A.zero_le(p)
    case 1n++k 0n:
      Empty.absurd(Yes(Nat.is_le(1n+k, 0n)), y(A.succ_cong(k, 0n, A.le_zero(k, l))))
    case 1n++k 1n++p:
      less(k, p, l, z => y(A.succ_cong(k, 1n+p, z)))

def row_at(t: Nat, +h: Nat, +w: Nat, +q: Nat, +n: Nat, +e: Nat, +a: Nat, +l: Yes(Nat.is_le(h, t)), +c: Yes(shut_row(t, w, q, n, e, a)), o: {h == t : Nat} | ({h == t : Nat} -> Empty)) ->
    Yes(shut(w, h, q, n, e, a)):
  match t o:
    case 0n o:
      %Equal.sym(Nat, h, 0n, A.le_zero(h, l)) : Yes(shut(w, _, q, n, e, a))
      c
    case 1n++p Inl{x}:
      %Equal.sym(Nat, h, 1n+p, x) : Yes(shut(w, _, q, n, e, a))
      and_l(shut(w, 1n+p, q, n, e, a), shut_row(p, w, q, n, e, a), c)
    case 1n++p Inr{y}:
      row_at(p, h, w, q, n, e, a, less(h, p, l, y), and_r(shut(w, 1n+p, q, n, e, a), shut_row(p, w, q, n, e, a), c), A.dec_eq(h, p))

def grid_at(t: Nat, +w: Nat, +h: Nat, +top: Nat, +q: Nat, +n: Nat, +e: Nat, +a: Nat, +l: Yes(Nat.is_le(w, t)), +m: Yes(Nat.is_le(h, top)), +c: Yes(shut_all(t, top, q, n, e, a)),
    o: {w == t : Nat} | ({w == t : Nat} -> Empty)) -> Yes(shut(w, h, q, n, e, a)):
  match t o:
    case 0n o:
      row_at(top, h, w, q, n, e, a, m, (%Equal.sym(Nat, w, 0n, A.le_zero(w, l)) : Yes(shut_row(top, _, q, n, e, a)) c), A.dec_eq(h, top))
    case 1n++p Inl{x}:
      row_at(top, h, w, q, n, e, a, m, (%Equal.sym(Nat, w, 1n+p, x) : Yes(shut_row(top, _, q, n, e, a)) and_l(shut_row(top, 1n+p, q, n, e, a), shut_all(p, top, q, n, e, a), c)), A.dec_eq(h, top))
    case 1n++p Inr{y}:
      grid_at(p, w, h, top, q, n, e, a, less(w, p, l, y), m, and_r(shut_row(top, 1n+p, q, n, e, a), shut_all(p, top, q, n, e, a), c), A.dec_eq(w, p))

def open_big(b: Bool, c: Bool, x: Yes(Bool.or(b, Bool.not(c))), y: Yes(c)) -> Yes(b):
  match b c:
    case True{} c:
      {==}
    case False{} True{}:
      x
    case False{} False{}:
      y

# A box that holds something has no empty side.
def has_sides(+w: Nat, +h: Nat, +q: Nat, +n: Nat, +e: Nat, f: Yes(fits(w, h, q, 1n+n, e))) -> Yes(Nat.is_lt(0n, Nat.mul(w, h))):
  A.lt_le_trans(0n, Nat.add(Nat.mul(1n+n, Nat.mul(1n+q, 1n+q)), e), Nat.mul(w, h), {==},
    and_r(Nat.is_le(1n+n, Nat.mul(teeth(w, q), teeth(h, q))), Nat.is_le(Nat.add(Nat.mul(1n+n, Nat.mul(1n+q, 1n+q)), e), Nat.mul(w, h)), f))

def least_go(+w: Nat, +h: Nat, +q: Nat, +n: Nat, +e: Nat, +a: Nat, c: None_below(a, q, 1n+n, e), +f: Yes(fits(w, h, q, 1n+n, e)),
    o: Yes(Nat.is_le(a, Nat.mul(w, h))) | Yes(Nat.is_lt(Nat.mul(w, h), a))) -> Yes(Nat.is_le(a, Nat.mul(w, h))):
  match o:
    case Inl{x}:
      x
    case Inr{+x}:
      +p = {has_sides(w, h, q, n, e, f) : Yes(Nat.is_lt(0n, Nat.mul(w, h)))}
      +z = {A.lt_le(Nat.mul(w, h), a, x) : Yes(Nat.is_le(Nat.mul(w, h), a))}
      open_big(Nat.is_le(a, Nat.mul(w, h)), fits(w, h, q, 1n+n, e),
        grid_at(a, w, h, a, q, 1n+n, e, a, A.le_trans(w, Nat.mul(w, h), a, A.factor_le_l(w, h, p), z), A.le_trans(h, Nat.mul(w, h), a, A.factor_le_r(w, h, p), z), c, A.dec_eq(w, a)), f)

# THE LEAST BOX. The kernel has gone through all boxes of less than a tiles (c):
# then a box with n machines of side 1 + q and e tiles more has at least a.
law least:
  for +ms: +List<Sq>
  for +os: +List<Sq>
  for +w: Nat
  for +h: Nat
  for +q: Nat
  for +n: Nat
  for +e: Nat
  for +a: Nat
  for c: None_below(a, q, 1n+n, e)
  for +ap: Yes(apart(join(ms, os)))
  for +ins: Yes(inside(join(ms, os), w, h))
  for +all: Yes(all_side(ms, 1n+q))
  for +hn: Yes(Nat.is_le(1n+n, len(ms)))
  for +he: Yes(Nat.is_le(e, area(os)))
  Yes(Nat.is_le(a, Nat.mul(w, h)))

def least(ms, os, w, h, q, n, e, a, c, ap, ins, all, hn, he):
  least_go(w, h, q, n, e, a, c, room(ms, os, w, h, q, 1n+n, e, ap, ins, all, hn, he), A.le_or_gt(a, Nat.mul(w, h)))
