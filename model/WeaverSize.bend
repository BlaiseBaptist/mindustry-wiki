import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Timing.bend as T

# No print that makes phase fabric has fewer than 8 tiles. This follows from the
# rules a print must keep (GenLaw.legal) alone: it holds a weaver (2x2), a power
# node of its own (small or large) and an inlet for sand, one for thorium and an
# outlet. In a box of fewer than 8 tiles that holds a weaver, one tile is left
# beside the node, in a corner of the box with two outer sides, and what stands
# outside the three ports would overlap.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def Both(A: Data, B: Data) -> Data:
  M.Both(A, B)

def left(a: Bool, -b: Bool, e: Yes(a && b)) -> Yes(a):
  M.left(a, b, e)

def right(a: Bool, -b: Bool, e: Yes(a && b)) -> Yes(b):
  M.right(a, b, e)

def both(-a: Bool, -b: Bool, x: Yes(a), y: Yes(b)) -> Yes(a && b):
  M.joined(a, b, x, y)

# What can't be true is false.
def never(b: Bool, f: Yes(b) -> Empty) -> No(b):
  match b:
    case True{}:
      Empty.absurd(No(True{}), f({==}))
    case False{}:
      {==}

def yes_no(-b: Bool, x: Yes(b), y: No(b)) -> Empty:
  A.true_false((%x : {_ == False{} : Bool} y))

def eq_yes(a: Nat, b: Nat, +e: {a == b : Nat}) -> Yes(Nat.is_eq(a, b)):
  %e : Yes(Nat.is_eq(a, _))
  A.is_eq_refl(a)

def or_in(a: Bool, +b: Bool, y: Yes(b)) -> Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      y

def or_l(a: Bool, -b: Bool, y: Yes(a)) -> Yes((a && True{}) || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes((False{} && True{}) || b), M.clash(y))

def or_a(a: Bool, -b: Bool, y: Yes(a)) -> Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{} || b), M.clash(y))

def or_out(a: Bool, h: Yes(a || False{})) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      h

# From claude/bend2-floor, FloorGround.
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

# ---- The blocks at a place ----

# 0: a maker, 1: a power node, else: a block that carries items.
def kind(j: Nat, b: G.Block) -> Bool:
  match j:
    case 0n:
      match b:
        case G.Factory{k}:
          True{}
        case o:
          False{}
    case 1n:
      G.is_node(b)
    case 2n+i:
      L.is_port(b)

def one_kind(i: Nat, j: Nat, b: G.Block, d: Yes(Nat.is_lt(i, j)), e: Yes(Nat.is_lt(j, 3n)), x: Yes(kind(i, b)), y: Yes(kind(j, b))) -> Empty:
  match i j:
    case 0n 1n:
      match b:
        case G.Factory{k}:
          M.clash(y)
        case G.Node{}:
          M.clash(x)
        case G.Large{}:
          M.clash(x)
        case G.Conveyor{}:
          M.clash(y)
        case G.Titanium{}:
          M.clash(y)
        case G.Armored{}:
          M.clash(y)
        case G.Plastanium{}:
          M.clash(y)
        case G.Junction{}:
          M.clash(y)
        case G.Bridge{}:
          M.clash(y)
        case G.Phase{}:
          M.clash(y)
        case G.Sorter{}:
          M.clash(y)
        case G.Inverted{}:
          M.clash(y)
        case G.Router{}:
          M.clash(y)
        case G.Distributor{}:
          M.clash(y)
        case G.Overflow{}:
          M.clash(y)
        case G.Underflow{}:
          M.clash(y)
        case G.Unloader{}:
          M.clash(y)
        case G.Driver{}:
          M.clash(y)
        case G.Void{}:
          M.clash(y)
    case 0n 2n:
      match b:
        case G.Factory{k}:
          M.clash(y)
        case G.Node{}:
          M.clash(y)
        case G.Large{}:
          M.clash(y)
        case G.Conveyor{}:
          M.clash(x)
        case G.Titanium{}:
          M.clash(x)
        case G.Armored{}:
          M.clash(x)
        case G.Plastanium{}:
          M.clash(x)
        case G.Junction{}:
          M.clash(x)
        case G.Bridge{}:
          M.clash(x)
        case G.Phase{}:
          M.clash(x)
        case G.Sorter{}:
          M.clash(x)
        case G.Inverted{}:
          M.clash(x)
        case G.Router{}:
          M.clash(x)
        case G.Distributor{}:
          M.clash(x)
        case G.Overflow{}:
          M.clash(x)
        case G.Underflow{}:
          M.clash(x)
        case G.Unloader{}:
          M.clash(x)
        case G.Driver{}:
          M.clash(x)
        case G.Void{}:
          M.clash(y)
    case 1n 2n:
      match b:
        case G.Factory{k}:
          M.clash(y)
        case G.Node{}:
          M.clash(y)
        case G.Large{}:
          M.clash(y)
        case G.Conveyor{}:
          M.clash(x)
        case G.Titanium{}:
          M.clash(x)
        case G.Armored{}:
          M.clash(x)
        case G.Plastanium{}:
          M.clash(x)
        case G.Junction{}:
          M.clash(x)
        case G.Bridge{}:
          M.clash(x)
        case G.Phase{}:
          M.clash(x)
        case G.Sorter{}:
          M.clash(x)
        case G.Inverted{}:
          M.clash(x)
        case G.Router{}:
          M.clash(x)
        case G.Distributor{}:
          M.clash(x)
        case G.Overflow{}:
          M.clash(x)
        case G.Underflow{}:
          M.clash(x)
        case G.Unloader{}:
          M.clash(x)
        case G.Driver{}:
          M.clash(x)
        case G.Void{}:
          M.clash(y)
    case i 0n:
      A.not_lt_zero(i, d)
    case 1n+k 1n:
      A.not_lt_zero(k, d)
    case 2n+k 2n:
      A.not_lt_zero(k, d)
    case i 3n+k:
      A.not_lt_zero(k, e)

def isa(+j: Nat, t: G.Tile) -> Bool:
  kind(j, G.block_of(t))

# Some block of kind j covers x, y.
def has(+j: Nat, ts: +List<G.Tile>, +x: Nat, +y: Nat) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{+t, r}:
      (isa(j, t) && G.covers(t, x, y)) || has(j, r, x, y)

# How many blocks cover x, y.
def cov(ts: +List<G.Tile>, +x: Nat, +y: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(M.ones(G.covers(t, x, y)), cov(r, x, y))

def stretch(+i: Nat, +x: Nat, +s: Nat, +y: Nat, +t: Nat, +a: Yes(M.inside(i, x, s)), +b: Yes(M.inside(i, y, t))) -> Yes(Nat.is_lt(x, Nat.add(y, t))):
  A.le_lt_trans(x, i, Nat.add(y, t), left(Nat.is_le(x, i), Nat.is_lt(i, Nat.add(x, s)), a), right(Nat.is_le(y, i), Nat.is_lt(i, Nat.add(y, t)), b))

# Two blocks over one place overlap.
def meet(p: G.Tile, q: G.Tile, +x: Nat, +y: Nat, +a: Yes(G.covers(p, x, y)), +b: Yes(G.covers(q, x, y))) -> Yes(G.overlap(p, q)):
  match p q:
    case G.Tile{+pb, +px, +py, pr, pi, pt, pl} G.Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
      +s = {G.size(pb) : Nat}
      +t = {G.size(qb) : Nat}
      +ax = {left(M.inside(x, px, s), M.inside(y, py, s), a) : Yes(M.inside(x, px, s))}
      +ay = {right(M.inside(x, px, s), M.inside(y, py, s), a) : Yes(M.inside(y, py, s))}
      +bx = {left(M.inside(x, qx, t), M.inside(y, qy, t), b) : Yes(M.inside(x, qx, t))}
      +by = {right(M.inside(x, qx, t), M.inside(y, qy, t), b) : Yes(M.inside(y, qy, t))}
      both(Nat.is_lt(px, Nat.add(qx, t)) && Nat.is_lt(qx, Nat.add(px, s)), Nat.is_lt(py, Nat.add(qy, t)) && Nat.is_lt(qy, Nat.add(py, s)),
        both(Nat.is_lt(px, Nat.add(qx, t)), Nat.is_lt(qx, Nat.add(px, s)), stretch(x, px, s, qx, t, ax, bx), stretch(x, qx, t, px, s, bx, ax)),
        both(Nat.is_lt(py, Nat.add(qy, t)), Nat.is_lt(qy, Nat.add(py, s)), stretch(y, py, s, qy, t, ay, by), stretch(y, qy, t, py, s, by, ay)))

def not_yes(b: Bool, x: Yes(b), y: Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      M.clash(y)
    case False{}:
      M.clash(x)

def no_ones(b: Bool, e: No(b)) -> {M.ones(b) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({1n == 0n : Nat}, A.true_false(e))
    case False{}:
      {==}

# Where p stands, no block that is clear of it does.
def none_there(qs: +List<G.Tile>, +p: G.Tile, +x: Nat, +y: Nat, +c: Yes(G.clear_of(qs, p)), +a: Yes(G.covers(p, x, y))) -> {cov(qs, x, y) == 0n : Nat}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +n = {left(Bool.not(G.overlap(p, q)), G.clear_of(r, p), c) : Yes(Bool.not(G.overlap(p, q)))}
      +z = {no_ones(G.covers(q, x, y), never(G.covers(q, x, y), b => not_yes(G.overlap(p, q), meet(p, q, x, y, a, b), n))) : {M.ones(G.covers(q, x, y)) == 0n : Nat}}
      %Equal.sym(Nat, M.ones(G.covers(q, x, y)), 0n, z) : {Nat.add(_, cov(r, x, y)) == 0n : Nat}
      none_there(r, p, x, y, right(Bool.not(G.overlap(p, q)), G.clear_of(r, p), c), a)

def one_go(b: Bool, +t: G.Tile, +r: +List<G.Tile>, +x: Nat, +y: Nat, +e: {G.covers(t, x, y) == b : Bool}, +c: Yes(G.clear_of(r, t)), +i: T.Le(cov(r, x, y), 1n)) -> T.Le(Nat.add(M.ones(b), cov(r, x, y)), 1n):
  match b:
    case True{}:
      %Equal.sym(Nat, cov(r, x, y), 0n, none_there(r, t, x, y, c, e)) : T.Le(Nat.add(1n, _), 1n)
      {==}
    case False{}:
      i

# Blocks that are apart: at most one over each place.
def one_there(ts: +List<G.Tile>, +x: Nat, +y: Nat, +h: Yes(G.apart(ts))) -> T.Le(cov(ts, x, y), 1n):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      one_go(G.covers(t, x, y), t, r, x, y, {==}, left(G.clear_of(r, t), G.apart(r), h), one_there(r, x, y, right(G.clear_of(r, t), G.apart(r), h)))

def has_go(a: Bool, c: Bool, h: Bool, +n: Nat, e: Yes((a && c) || h), i: Yes(h) -> T.Le(1n, n)) -> T.Le(1n, Nat.add(M.ones(c), n)):
  match a c:
    case True{} True{}:
      A.zero_le(n)
    case True{} False{}:
      i(e)
    case False{} True{}:
      A.zero_le(n)
    case False{} False{}:
      i(e)

def has_cov(+j: Nat, ts: +List<G.Tile>, +x: Nat, +y: Nat, +h: Yes(has(j, ts, x, y))) -> T.Le(1n, cov(ts, x, y)):
  match ts:
    case Nil{}:
      Empty.absurd(T.Le(1n, 0n), M.clash(h))
    case Con{+t, +r}:
      has_go(isa(j, t), G.covers(t, x, y), has(j, r, x, y), cov(r, x, y), h, u => has_cov(j, r, x, y, u))

def empty(n: Nat, z: {n == 0n : Nat}, h: T.Le(1n, n)) -> Empty:
  match n:
    case 0n:
      M.clash(h)
    case 1n+p:
      A.succ_zero(p, z)

def first_of(a: Bool, b: Bool, h: Yes((a && True{}) || b), n: No(b)) -> Yes(a):
  match a b:
    case True{} b:
      {==}
    case False{} True{}:
      Empty.absurd(Yes(False{}), A.true_false(n))
    case False{} False{}:
      h

def only_r(a: Bool, +b: Bool, h: Yes((a && False{}) || b)) -> Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      h

def kinds_go(b: Bool, +i: Nat, +j: Nat, +t: G.Tile, +r: +List<G.Tile>, +x: Nat, +y: Nat, +e: {G.covers(t, x, y) == b : Bool}, +c: Yes(G.clear_of(r, t)), +d: Yes(Nat.is_lt(i, j)), +d3: Yes(Nat.is_lt(j, 3n)),
  +hi: Yes((isa(i, t) && b) || has(i, r, x, y)), +hj: Yes((isa(j, t) && b) || has(j, r, x, y)), rec: Yes(has(i, r, x, y)) -> Yes(has(j, r, x, y)) -> Empty) -> Empty:
  match b:
    case True{}:
      +z = {none_there(r, t, x, y, c, e) : {cov(r, x, y) == 0n : Nat}}
      one_kind(i, j, G.block_of(t), d, d3, first_of(isa(i, t), has(i, r, x, y), hi, never(has(i, r, x, y), u => empty(cov(r, x, y), z, has_cov(i, r, x, y, u)))),
        first_of(isa(j, t), has(j, r, x, y), hj, never(has(j, r, x, y), u => empty(cov(r, x, y), z, has_cov(j, r, x, y, u)))))
    case False{}:
      rec(only_r(isa(i, t), has(i, r, x, y), hi), only_r(isa(j, t), has(j, r, x, y), hj))

# One place holds one kind of block.
def kinds(+i: Nat, +j: Nat, ts: +List<G.Tile>, +x: Nat, +y: Nat, +h: Yes(G.apart(ts)), +d: Yes(Nat.is_lt(i, j)), +d3: Yes(Nat.is_lt(j, 3n)), +hi: Yes(has(i, ts, x, y)), +hj: Yes(has(j, ts, x, y))) -> Empty:
  match ts:
    case Nil{}:
      M.clash(hi)
    case Con{+t, +r}:
      kinds_go(G.covers(t, x, y), i, j, t, r, x, y, {==}, left(G.clear_of(r, t), G.apart(r), h), d, d3, hi, hj,
        u => v => kinds(i, j, r, x, y, right(G.clear_of(r, t), G.apart(r), h), d, d3, u, v))

# ---- What the rules name ----

def spot_isa(+j: Nat, s: Maybe<&2, G.Spot>) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{G.Spot{k, t}}:
      isa(j, t)

def found_go(c: Bool, +j: Nat, +k: Nat, +t: G.Tile, +r: +List<G.Tile>, +x: Nat, +y: Nat,
  h: Yes(spot_isa(j, G.hit(c, k, t, u => G.find(r, 1n+k, x, y)))), rec: Yes(spot_isa(j, G.find(r, 1n+k, x, y))) -> Yes(has(j, r, x, y))) -> Yes((isa(j, t) && c) || has(j, r, x, y)):
  match c:
    case True{}:
      or_l(isa(j, t), has(j, r, x, y), h)
    case False{}:
      or_in(isa(j, t) && False{}, has(j, r, x, y), rec(h))

# The block that a rule finds at a place is there.
def found(+j: Nat, ts: +List<G.Tile>, +k: Nat, +x: Nat, +y: Nat, h: Yes(spot_isa(j, G.find(ts, k, x, y)))) -> Yes(has(j, ts, x, y)):
  match ts:
    case Nil{}:
      h
    case Con{+t, +r}:
      found_go(G.covers(t, x, y), j, k, t, r, x, y, h, u => found(j, r, 1n+k, x, y, u))

def in_port(s: Maybe<&2, G.Spot>, +r: G.Recipe, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: R.Rate, h: Yes(L.inlet_at(s, r, b, x, y, from, item, rate))) ->
    Both(Yes(spot_isa(2n, s)), Yes(B.looks_out(b, x, y, from))):
  match s:
    case None{}:
      Empty.absurd(Both(Yes(False{}), Yes(B.looks_out(b, x, y, from))), M.clash(h))
    case Some{G.Spot{k, G.Tile{+blk, tx, ty, rot, set, to, links}}}:
      +h2 = h
      (left(L.is_port(blk), B.looks_out(b, x, y, from) && (L.is_input(r, item) && R.is_le(rate, L.carries(blk))), h2),
        left(B.looks_out(b, x, y, from), L.is_input(r, item) && R.is_le(rate, L.carries(blk)), right(L.is_port(blk), B.looks_out(b, x, y, from) && (L.is_input(r, item) && R.is_le(rate, L.carries(blk))), h2)))

def out_port(s: Maybe<&2, G.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +dir: Game.Rot, h: Yes(L.outlet_at(s, b, x, y, dir))) ->
    Both(Yes(spot_isa(2n, s)), Yes(B.looks_out(b, x, y, dir))):
  match s:
    case None{}:
      Empty.absurd(Both(Yes(False{}), Yes(B.looks_out(b, x, y, dir))), M.clash(h))
    case Some{G.Spot{k, G.Tile{+blk, tx, ty, +rot, set, to, links}}}:
      +h2 = h
      (left(L.is_port(blk), B.looks_out(b, x, y, dir) && (Bool.not(G.is_belt(blk)) || P.same_rot(rot, dir)), h2),
        left(B.looks_out(b, x, y, dir), Bool.not(G.is_belt(blk)) || P.same_rot(rot, dir), right(L.is_port(blk), B.looks_out(b, x, y, dir) && (Bool.not(G.is_belt(blk)) || P.same_rot(rot, dir)), h2)))

def node_if(n: Bool, k: Nat, h: Yes(B.is_some(G.spot_if(n, k)))) -> Yes(n):
  match n:
    case True{}:
      {==}
    case False{}:
      h

def node_isa(s: Maybe<&2, G.Spot>, h: Yes(B.is_some(G.is_node_spot(s)))) -> Yes(spot_isa(1n, s)):
  match s:
    case None{}:
      h
    case Some{G.Spot{k, G.Tile{b, x, y, rot, item, to, links}}}:
      node_if(G.is_node(b), k, h)

# ---- The box ----

def cell_in(b: B.Bounds, +x: Nat, +y: Nat) -> Bool:
  match b:
    case B.Bounds{l, d, r, t}:
      (Nat.is_le(l, x) && Nat.is_lt(x, r)) && (Nat.is_le(d, y) && Nat.is_lt(y, t))

def wider(b: B.Bounds, +p: Nat, +q: Nat, +s: Nat, +x: Nat, +y: Nat, +h: Yes(cell_in(b, x, y))) -> Yes(cell_in(B.widen(b, p, q, s), x, y)):
  match b:
    case B.Bounds{+l, +d, +r, +t}:
      +u = {left(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(d, y) && Nat.is_lt(y, t), h) : Yes(Nat.is_le(l, x) && Nat.is_lt(x, r))}
      +v = {right(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(d, y) && Nat.is_lt(y, t), h) : Yes(Nat.is_le(d, y) && Nat.is_lt(y, t))}
      +X0 = {Nat.min(l, p) : Nat}
      +Y0 = {Nat.min(d, q) : Nat}
      +X1 = {Nat.max(r, Nat.add(p, s)) : Nat}
      +Y1 = {Nat.max(t, Nat.add(q, s)) : Nat}
      both(Nat.is_le(X0, x) && Nat.is_lt(x, X1), Nat.is_le(Y0, y) && Nat.is_lt(y, Y1),
        both(Nat.is_le(X0, x), Nat.is_lt(x, X1), A.le_trans(X0, l, x, min_a(l, p), left(Nat.is_le(l, x), Nat.is_lt(x, r), u)), A.lt_le_trans(x, r, X1, right(Nat.is_le(l, x), Nat.is_lt(x, r), u), max_a(r, Nat.add(p, s)))),
        both(Nat.is_le(Y0, y), Nat.is_lt(y, Y1), A.le_trans(Y0, d, y, min_a(d, q), left(Nat.is_le(d, y), Nat.is_lt(y, t), v)), A.lt_le_trans(y, t, Y1, right(Nat.is_le(d, y), Nat.is_lt(y, t), v), max_a(t, Nat.add(q, s)))))

def own(b: B.Bounds, +p: Nat, +q: Nat, +s: Nat, +x: Nat, +y: Nat, +h: Yes(M.inside(x, p, s) && M.inside(y, q, s))) -> Yes(cell_in(B.widen(b, p, q, s), x, y)):
  match b:
    case B.Bounds{+l, +d, +r, +t}:
      +u = {left(M.inside(x, p, s), M.inside(y, q, s), h) : Yes(M.inside(x, p, s))}
      +v = {right(M.inside(x, p, s), M.inside(y, q, s), h) : Yes(M.inside(y, q, s))}
      +X0 = {Nat.min(l, p) : Nat}
      +Y0 = {Nat.min(d, q) : Nat}
      +X1 = {Nat.max(r, Nat.add(p, s)) : Nat}
      +Y1 = {Nat.max(t, Nat.add(q, s)) : Nat}
      both(Nat.is_le(X0, x) && Nat.is_lt(x, X1), Nat.is_le(Y0, y) && Nat.is_lt(y, Y1),
        both(Nat.is_le(X0, x), Nat.is_lt(x, X1), A.le_trans(X0, p, x, min_b(l, p), left(Nat.is_le(p, x), Nat.is_lt(x, Nat.add(p, s)), u)), A.lt_le_trans(x, Nat.add(p, s), X1, right(Nat.is_le(p, x), Nat.is_lt(x, Nat.add(p, s)), u), max_b(r, Nat.add(p, s)))),
        both(Nat.is_le(Y0, y), Nat.is_lt(y, Y1), A.le_trans(Y0, q, y, min_b(d, q), left(Nat.is_le(q, y), Nat.is_lt(y, Nat.add(q, s)), v)), A.lt_le_trans(y, Nat.add(q, s), Y1, right(Nat.is_le(q, y), Nat.is_lt(y, Nat.add(q, s)), v), max_b(t, Nat.add(q, s)))))

def box_go(a: Bool, c: Bool, +hr: Bool, -w: Bool, h: Yes((a && c) || hr), f: Yes(c) -> Yes(w), g: Yes(hr) -> Yes(w)) -> Yes(w):
  match a c:
    case True{} True{}:
      f({==})
    case True{} False{}:
      g(h)
    case False{} True{}:
      g(h)
    case False{} False{}:
      g(h)

# A place that some block covers lies in the box.
def in_box(+j: Nat, ts: +List<G.Tile>, +x: Nat, +y: Nat, +h: Yes(has(j, ts, x, y))) -> Yes(cell_in(L.bounds(ts), x, y)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(cell_in(L.bounds(Nil{}), x, y)), M.clash(h))
    case Con{G.Tile{+k, +p, +q, +rot, +item, +to, +ls}, Nil{}}:
      +s = {G.size(k) : Nat}
      box_go(kind(j, k), M.inside(x, p, s) && M.inside(y, q, s), False{}, cell_in(B.Bounds{p, q, Nat.add(p, s), Nat.add(q, s)}, x, y), h, u => u, v => Empty.absurd(Yes(cell_in(B.Bounds{p, q, Nat.add(p, s), Nat.add(q, s)}, x, y)), M.clash(v)))
    case Con{G.Tile{+k, +p, +q, +rot, +item, +to, +ls}, Con{+u, +r}}:
      +s = {G.size(k) : Nat}
      +b = {L.bounds(u <> r) : B.Bounds}
      box_go(kind(j, k), M.inside(x, p, s) && M.inside(y, q, s), has(j, u <> r, x, y), cell_in(B.widen(b, p, q, s), x, y), h,
        c => own(b, p, q, s, x, y, c), v => wider(b, p, q, s, x, y, in_box(j, u <> r, x, y, v)))

# ---- The weaver ----

def foot(t: G.Tile, +kx: Nat, +ky: Nat) -> Bool:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      Nat.is_eq(G.size(b), 2n) && (Nat.is_eq(x, kx) && Nat.is_eq(y, ky))

# A maker of 2x2 tiles stands at kx, ky.
def stands(ts: +List<G.Tile>, +kx: Nat, +ky: Nat) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{+t, r}:
      (isa(0n, t) && foot(t, kx, ky)) || stands(r, kx, ky)

def foot_there(t: G.Tile, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, +h: Yes(foot(t, kx, ky)), +i: Yes(M.inside(x, kx, 2n) && M.inside(y, ky, 2n))) -> Yes(G.covers(t, x, y)):
  match t:
    case G.Tile{+b, +a, +c, rot, item, to, links}:
      +h2 = {right(Nat.is_eq(G.size(b), 2n), Nat.is_eq(a, kx) && Nat.is_eq(c, ky), h) : Yes(Nat.is_eq(a, kx) && Nat.is_eq(c, ky))}
      %Equal.sym(Nat, G.size(b), 2n, A.eq_of_is_eq(G.size(b), 2n, left(Nat.is_eq(G.size(b), 2n), Nat.is_eq(a, kx) && Nat.is_eq(c, ky), h))) : Yes(M.inside(x, a, _) && M.inside(y, c, _))
      %Equal.sym(Nat, a, kx, A.eq_of_is_eq(a, kx, left(Nat.is_eq(a, kx), Nat.is_eq(c, ky), h2))) : Yes(M.inside(x, _, 2n) && M.inside(y, c, 2n))
      %Equal.sym(Nat, c, ky, A.eq_of_is_eq(c, ky, right(Nat.is_eq(a, kx), Nat.is_eq(c, ky), h2))) : Yes(M.inside(x, kx, 2n) && M.inside(y, _, 2n))
      i

def stand_go(a: Bool, +f: Bool, +s: Bool, +c: Bool, +h: Bool, e: Yes((a && f) || s), u: Yes(f) -> Yes(c), v: Yes(s) -> Yes(h)) -> Yes((a && c) || h):
  match a f:
    case True{} True{}:
      %Equal.sym(Bool, c, True{}, u({==})) : Yes(_ || h)
      {==}
    case True{} False{}:
      or_in(c, h, v(e))
    case False{} True{}:
      v(e)
    case False{} False{}:
      v(e)

# It covers the 2x2 tiles from there on.
def under(ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, +h: Yes(stands(ts, kx, ky)), +i: Yes(M.inside(x, kx, 2n) && M.inside(y, ky, 2n))) -> Yes(has(0n, ts, x, y)):
  match ts:
    case Nil{}:
      h
    case Con{+t, +r}:
      stand_go(isa(0n, t), foot(t, kx, ky), stands(r, kx, ky), G.covers(t, x, y), has(0n, r, x, y), h, e => foot_there(t, kx, ky, x, y, e, i), e => under(r, kx, ky, x, y, e, i))

def weaver_pick(a: Bool, +n: Nat, c: Bool, d: Bool, e: Bool, +h: Yes((a && (Nat.is_eq(n, 2n) && (c && (Bool.not(Bool.xor(d, True{})) && e)))) || False{})) -> Both({n == 2n : Nat}, Yes(d)):
  match a c d:
    case True{} True{} True{}:
      (A.eq_of_is_eq(n, 2n, left(Nat.is_eq(n, 2n), e, or_out(Nat.is_eq(n, 2n) && e, h))), {==})
    case True{} True{} False{}:
      Empty.absurd(Both({n == 2n : Nat}, Yes(False{})), M.clash(right(Nat.is_eq(n, 2n), False{}, or_out(Nat.is_eq(n, 2n) && False{}, h))))
    case True{} False{} d:
      Empty.absurd(Both({n == 2n : Nat}, Yes(d)), M.clash(right(Nat.is_eq(n, 2n), False{}, or_out(Nat.is_eq(n, 2n) && False{}, h))))
    case False{} c d:
      Empty.absurd(Both({n == 2n : Nat}, Yes(d)), M.clash(h))

def weaver_size(k: G.Maker, h: Yes(L.one_of([Rs.phase_weaver()], k))) -> Both({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k))):
  match k:
    case G.Maker{a0, +a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      weaver_pick(Nat.is_eq(a0, 6n), a1, Nat.is_eq(a2, 325n), a3, Nat.is_eq(a4, 120n) && (U32.is_eq(a5, 8947849) && (U32.is_eq(a6, 1073741824) && (Nat.is_eq(a7, 30n) && (Nat.is_eq(a8, 1n) && (L.same_nats(a9, [10n, 4n, 0n]) && (Nat.is_eq(a10, 2n) && Nat.is_eq(a11, 1n))))))), h)

# A weaver in the print, and that something needs power.
def Fed(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Both(Yes(L.needs_power(ts)), Yes(stands(ts, x, y)))>>

def weaver_later(t: G.Tile, +r: +List<G.Tile>, f: Fed(r)) -> Fed(t <> r):
  match t:
    case G.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      (+kx, more) = f
      (+ky, rest) = more
      (pw, k) = rest
      (kx, (ky, (or_in(G.uses_power(b), L.needs_power(r), pw), or_in(isa(0n, G.Tile{b, x, y, rot, item, to, links}) && foot(G.Tile{b, x, y, rot, item, to, links}, kx, ky), stands(r, kx, ky), k))))

def weaver_here(+k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, z: Both({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k)))) ->
    Fed(G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r):
  (+s, pw) = z
  (x, (y, (or_a(G.power_of(k), L.needs_power(r), pw),
    or_a(Nat.is_eq(G.maker_size(k), 2n) && (Nat.is_eq(x, x) && Nat.is_eq(y, y)), stands(r, x, y),
      both(Nat.is_eq(G.maker_size(k), 2n), Nat.is_eq(x, x) && Nat.is_eq(y, y), eq_yes(G.maker_size(k), 2n, s), both(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y)))))))

# A legal print holds a weaver.
def weaver_in(ts: +List<G.Tile>, +kn: Yes(L.all_known(ts, Rs.phase_fabric())), +some: Yes(Nat.is_lt(0n, L.makers(ts)))) -> Fed(ts):
  match ts:
    case Nil{}:
      Empty.absurd(Fed(Nil{}), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_here(k, x, y, rot, item, to, links, r, weaver_size(k, left(L.one_of([Rs.phase_weaver()], k), L.set_ok(item, Rs.phase_fabric()), left(L.one_of([Rs.phase_weaver()], k) && L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn))))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Node{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Large{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Armored{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Junction{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Phase{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Router{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Driver{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      weaver_later(G.Tile{G.Void{}, x, y, rot, item, to, links}, r, weaver_in(r, right(L.set_ok(item, Rs.phase_fabric()), L.all_known(r, Rs.phase_fabric()), kn), some))

# ---- The one free place ----

# In a stretch of 3 that holds a pair from k on: the third.
def third(k: Nat) -> Nat:
  match k:
    case 0n:
      2n
    case 1n+p:
      0n

def beside(k: Nat, h: Nat, x: Nat, y: Nat, a: Yes(Nat.is_lt(1n+k, 3n)), b: Yes(Nat.is_lt(1n+h, 2n)), c: Yes(Nat.is_lt(x, 3n)), d: Yes(Nat.is_lt(y, 2n)),
  n: No(M.inside(x, k, 2n) && M.inside(y, h, 2n))) -> {x == third(k) : Nat}:
  match k h x y:
    case 0n 0n 0n 0n:
      Empty.absurd({0n == third(0n) : Nat}, A.true_false(n))
    case 0n 0n 0n 1n:
      Empty.absurd({0n == third(0n) : Nat}, A.true_false(n))
    case 0n 0n 0n 2n++z:
      Empty.absurd({0n == third(0n) : Nat}, A.not_lt_zero(z, d))
    case 0n 0n 1n 0n:
      Empty.absurd({1n == third(0n) : Nat}, A.true_false(n))
    case 0n 0n 1n 1n:
      Empty.absurd({1n == third(0n) : Nat}, A.true_false(n))
    case 0n 0n 1n 2n++z:
      Empty.absurd({1n == third(0n) : Nat}, A.not_lt_zero(z, d))
    case 0n 0n 2n 0n:
      {==}
    case 0n 0n 2n 1n:
      {==}
    case 0n 0n 2n 2n++z:
      Empty.absurd({2n == third(0n) : Nat}, A.not_lt_zero(z, d))
    case 0n 0n 3n++z y:
      Empty.absurd({3n+z == third(0n) : Nat}, A.not_lt_zero(z, c))
    case 0n 1n++z x y:
      Empty.absurd({x == third(0n) : Nat}, A.not_lt_zero(z, b))
    case 1n 0n 0n 0n:
      {==}
    case 1n 0n 0n 1n:
      {==}
    case 1n 0n 0n 2n++z:
      Empty.absurd({0n == third(1n) : Nat}, A.not_lt_zero(z, d))
    case 1n 0n 1n 0n:
      Empty.absurd({1n == third(1n) : Nat}, A.true_false(n))
    case 1n 0n 1n 1n:
      Empty.absurd({1n == third(1n) : Nat}, A.true_false(n))
    case 1n 0n 1n 2n++z:
      Empty.absurd({1n == third(1n) : Nat}, A.not_lt_zero(z, d))
    case 1n 0n 2n 0n:
      Empty.absurd({2n == third(1n) : Nat}, A.true_false(n))
    case 1n 0n 2n 1n:
      Empty.absurd({2n == third(1n) : Nat}, A.true_false(n))
    case 1n 0n 2n 2n++z:
      Empty.absurd({2n == third(1n) : Nat}, A.not_lt_zero(z, d))
    case 1n 0n 3n++z y:
      Empty.absurd({3n+z == third(1n) : Nat}, A.not_lt_zero(z, c))
    case 1n 1n++z x y:
      Empty.absurd({x == third(1n) : Nat}, A.not_lt_zero(z, b))
    case 2n++z h x y:
      Empty.absurd({x == third(2n+z) : Nat}, A.not_lt_zero(z, a))

def other(y: Nat, a: Nat, b: Nat, cy: Yes(Nat.is_lt(y, 2n)), ca: Yes(Nat.is_lt(a, 2n)), cb: Yes(Nat.is_lt(b, 2n)), na: No(Nat.is_eq(a, y)), nb: No(Nat.is_eq(b, y))) -> {a == b : Nat}:
  match y a b:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n:
      Empty.absurd({0n == 1n : Nat}, A.true_false(na))
    case 0n 0n 2n++z:
      Empty.absurd({0n == 2n+z : Nat}, A.not_lt_zero(z, cb))
    case 0n 1n 0n:
      Empty.absurd({1n == 0n : Nat}, A.true_false(nb))
    case 0n 1n 1n:
      {==}
    case 0n 1n 2n++z:
      Empty.absurd({1n == 2n+z : Nat}, A.not_lt_zero(z, cb))
    case 0n 2n++z b:
      Empty.absurd({2n+z == b : Nat}, A.not_lt_zero(z, ca))
    case 1n 0n 0n:
      {==}
    case 1n 0n 1n:
      Empty.absurd({0n == 1n : Nat}, A.true_false(nb))
    case 1n 0n 2n++z:
      Empty.absurd({0n == 2n+z : Nat}, A.not_lt_zero(z, cb))
    case 1n 1n 0n:
      Empty.absurd({1n == 0n : Nat}, A.true_false(na))
    case 1n 1n 1n:
      {==}
    case 1n 1n 2n++z:
      Empty.absurd({1n == 2n+z : Nat}, A.not_lt_zero(z, cb))
    case 1n 2n++z b:
      Empty.absurd({2n+z == b : Nat}, A.not_lt_zero(z, ca))
    case 2n++z a b:
      Empty.absurd({a == b : Nat}, A.not_lt_zero(z, cy))

def end_x(k: Nat, a: Yes(Nat.is_lt(1n+k, 3n))) -> No(Nat.is_le(3n, 1n+third(k)) && Nat.is_le(third(k), 0n)):
  match k:
    case 0n:
      {==}
    case 1n+p:
      {==}

def end_y(y: Nat, c: Yes(Nat.is_lt(y, 2n))) -> No(Nat.is_le(2n, 1n+y) && Nat.is_le(y, 0n)):
  match y:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n++p:
      Empty.absurd(No(Nat.is_le(2n, 3n+p) && Nat.is_le(2n+p, 0n)), A.not_lt_zero(p, c))

def and_no(a: Bool, -b: Bool, x: Yes(a), n: No(a && b)) -> No(b):
  match a:
    case True{}:
      n
    case False{}:
      Empty.absurd(No(b), M.clash(x))

def flip(a: Bool, b: Bool, n: No(a && b)) -> No(b && a):
  match a b:
    case True{} True{}:
      n
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# In a box w wide and h high: x, y is in it, free of the weaver at kx, ky.
def Free(+w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat) -> Data:
  Both(Both(Yes(Nat.is_lt(x, w)), Yes(Nat.is_lt(y, h))), No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n)))

def in_w(+w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, f: Free(w, h, kx, ky, x, y)) -> Yes(Nat.is_lt(x, w)):
  M.fst(Yes(Nat.is_lt(x, w)), Yes(Nat.is_lt(y, h)), M.fst(Both(Yes(Nat.is_lt(x, w)), Yes(Nat.is_lt(y, h))), No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n)), f))

def in_h(+w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, f: Free(w, h, kx, ky, x, y)) -> Yes(Nat.is_lt(y, h)):
  M.snd(Yes(Nat.is_lt(x, w)), Yes(Nat.is_lt(y, h)), M.fst(Both(Yes(Nat.is_lt(x, w)), Yes(Nat.is_lt(y, h))), No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n)), f))

def clear(+w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, f: Free(w, h, kx, ky, x, y)) -> No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n)):
  M.snd(Both(Yes(Nat.is_lt(x, w)), Yes(Nat.is_lt(y, h))), No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n)), f)

def Off(+gx: Nat, +gy: Nat, +x: Nat, +y: Nat) -> Data:
  No(Nat.is_eq(x, gx) && Nat.is_eq(y, gy))

# Two places are one, and it has at most one outer side across and one up or down.
def Corner(+w: Nat, +h: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat) -> Data:
  Both(Both({px == qx : Nat}, {py == qy : Nat}), Both(No(Nat.is_le(w, 1n+px) && Nat.is_le(px, 0n)), No(Nat.is_le(h, 1n+py) && Nat.is_le(py, 0n))))

def flat(+kx: Nat, +ky: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +a: Yes(Nat.is_lt(1n+kx, 3n)), +b: Yes(Nat.is_lt(1n+ky, 2n)),
  +g: Free(3n, 2n, kx, ky, gx, gy), +p: Free(3n, 2n, kx, ky, px, py), +q: Free(3n, 2n, kx, ky, qx, qy), +u: Off(gx, gy, px, py), +v: Off(gx, gy, qx, qy)) -> Corner(3n, 2n, px, py, qx, qy):
  +g1 = {in_w(3n, 2n, kx, ky, gx, gy, g) : Yes(Nat.is_lt(gx, 3n))}
  +g2 = {in_h(3n, 2n, kx, ky, gx, gy, g) : Yes(Nat.is_lt(gy, 2n))}
  +gn = {clear(3n, 2n, kx, ky, gx, gy, g) : No(M.inside(gx, kx, 2n) && M.inside(gy, ky, 2n))}
  +p1 = {in_w(3n, 2n, kx, ky, px, py, p) : Yes(Nat.is_lt(px, 3n))}
  +p2 = {in_h(3n, 2n, kx, ky, px, py, p) : Yes(Nat.is_lt(py, 2n))}
  +pn = {clear(3n, 2n, kx, ky, px, py, p) : No(M.inside(px, kx, 2n) && M.inside(py, ky, 2n))}
  +q1 = {in_w(3n, 2n, kx, ky, qx, qy, q) : Yes(Nat.is_lt(qx, 3n))}
  +q2 = {in_h(3n, 2n, kx, ky, qx, qy, q) : Yes(Nat.is_lt(qy, 2n))}
  +qn = {clear(3n, 2n, kx, ky, qx, qy, q) : No(M.inside(qx, kx, 2n) && M.inside(qy, ky, 2n))}
  +eg = {beside(kx, ky, gx, gy, a, b, g1, g2, gn) : {gx == third(kx) : Nat}}
  +ep = {beside(kx, ky, px, py, a, b, p1, p2, pn) : {px == third(kx) : Nat}}
  +er = {beside(kx, ky, qx, qy, a, b, q1, q2, qn) : {qx == third(kx) : Nat}}
  +pg = {eq_yes(px, gx, Equal.trans(Nat, px, third(kx), gx, ep, Equal.sym(Nat, gx, third(kx), eg))) : Yes(Nat.is_eq(px, gx))}
  +qg = {eq_yes(qx, gx, Equal.trans(Nat, qx, third(kx), gx, er, Equal.sym(Nat, gx, third(kx), eg))) : Yes(Nat.is_eq(qx, gx))}
  ((Equal.trans(Nat, px, third(kx), qx, ep, Equal.sym(Nat, qx, third(kx), er)),
    other(gy, py, qy, g2, p2, q2, and_no(Nat.is_eq(px, gx), Nat.is_eq(py, gy), pg, u), and_no(Nat.is_eq(qx, gx), Nat.is_eq(qy, gy), qg, v))),
    ((%Equal.sym(Nat, px, third(kx), ep) : No(Nat.is_le(3n, 1n+_) && Nat.is_le(_, 0n)); end_x(kx, a)), end_y(py, p2)))

def turned(+w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, +f: Free(w, h, kx, ky, x, y)) -> Free(h, w, ky, kx, y, x):
  ((in_h(w, h, kx, ky, x, y, f), in_w(w, h, kx, ky, x, y, f)), flip(M.inside(x, kx, 2n), M.inside(y, ky, 2n), clear(w, h, kx, ky, x, y, f)))

def swap(-A: Data, -B: Data, z: Both(A, B)) -> Both(B, A):
  (a, b) = z
  (b, a)

def turned_back(+w: Nat, +h: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, c: Corner(h, w, py, px, qy, qx)) -> Corner(w, h, px, py, qx, qy):
  (i, o) = c
  (swap({py == qy : Nat}, {px == qx : Nat}, i), swap(No(Nat.is_le(h, 1n+py) && Nat.is_le(py, 0n)), No(Nat.is_le(w, 1n+px) && Nat.is_le(px, 0n)), o))

def full2_go(k: Nat, h: Nat, x: Nat, y: Nat, a: Yes(Nat.is_lt(1n+k, 2n)), b: Yes(Nat.is_lt(1n+h, 2n)), c: Yes(Nat.is_lt(x, 2n)), d: Yes(Nat.is_lt(y, 2n)), n: No(M.inside(x, k, 2n) && M.inside(y, h, 2n))) -> Empty:
  match k h x y:
    case 0n 0n 0n 0n:
      A.true_false(n)
    case 0n 0n 0n 1n:
      A.true_false(n)
    case 0n 0n 1n 0n:
      A.true_false(n)
    case 0n 0n 1n 1n:
      A.true_false(n)
    case 1n++z h x y:
      A.not_lt_zero(z, a)
    case 0n 1n++z x y:
      A.not_lt_zero(z, b)
    case 0n 0n 2n++z y:
      A.not_lt_zero(z, c)
    case 0n 0n 0n 2n++z:
      A.not_lt_zero(z, d)
    case 0n 0n 1n 2n++z:
      A.not_lt_zero(z, d)

def full2(+k: Nat, +h: Nat, +x: Nat, +y: Nat, a: Yes(Nat.is_lt(1n+k, 2n)), b: Yes(Nat.is_lt(1n+h, 2n)), +f: Free(2n, 2n, k, h, x, y)) -> Empty:
  full2_go(k, h, x, y, a, b, in_w(2n, 2n, k, h, x, y, f), in_h(2n, 2n, k, h, x, y, f), clear(2n, 2n, k, h, x, y, f))

def big(+w: Nat, +h: Nat, +m: Nat, +n: Nat, +a: Yes(Nat.is_le(m, w)), +b: Yes(Nat.is_le(n, h)), +c: Yes(Nat.is_le(8n, Nat.mul(m, n))), +l: Yes(Nat.is_lt(Nat.mul(w, h), 8n))) -> Empty:
  yes_no(Nat.is_le(8n, Nat.mul(w, h)), A.le_trans(8n, Nat.mul(m, n), Nat.mul(w, h), c, A.mul_le_mul(m, w, n, h, a, b)), never(Nat.is_le(8n, Nat.mul(w, h)), A.lt_not_le(Nat.mul(w, h), 8n, l)))

def shape(w: Nat, h: Nat, +kx: Nat, +ky: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +a: Yes(Nat.is_lt(1n+kx, w)), +b: Yes(Nat.is_lt(1n+ky, h)), +l: Yes(Nat.is_lt(Nat.mul(w, h), 8n)),
  +g: Free(w, h, kx, ky, gx, gy), +p: Free(w, h, kx, ky, px, py), +q: Free(w, h, kx, ky, qx, qy), +u: Off(gx, gy, px, py), +v: Off(gx, gy, qx, qy)) -> Corner(w, h, px, py, qx, qy):
  match w h:
    case 0n +h:
      Empty.absurd(Corner(0n, h, px, py, qx, qy), M.clash(a))
    case 1n +h:
      Empty.absurd(Corner(1n, h, px, py, qx, qy), A.not_lt_zero(kx, a))
    case 2n++i 0n:
      Empty.absurd(Corner(2n+i, 0n, px, py, qx, qy), M.clash(b))
    case 2n++i 1n:
      Empty.absurd(Corner(2n+i, 1n, px, py, qx, qy), A.not_lt_zero(ky, b))
    case 2n 2n:
      Empty.absurd(Corner(2n, 2n, px, py, qx, qy), full2(kx, ky, px, py, a, b, p))
    case 3n 2n:
      flat(kx, ky, gx, gy, px, py, qx, qy, a, b, g, p, q, u, v)
    case 2n 3n:
      turned_back(2n, 3n, px, py, qx, qy, flat(ky, kx, gy, gx, py, px, qy, qx, b, a, turned(2n, 3n, kx, ky, gx, gy, g), turned(2n, 3n, kx, ky, px, py, p), turned(2n, 3n, kx, ky, qx, qy, q),
        flip(Nat.is_eq(px, gx), Nat.is_eq(py, gy), u), flip(Nat.is_eq(qx, gx), Nat.is_eq(qy, gy), v)))
    case 2n 4n++j:
      Empty.absurd(Corner(2n, 4n+j, px, py, qx, qy), big(2n, 4n+j, 2n, 4n, {==}, A.zero_le(j), {==}, l))
    case 4n++i 2n:
      Empty.absurd(Corner(4n+i, 2n, px, py, qx, qy), big(4n+i, 2n, 4n, 2n, A.zero_le(i), {==}, {==}, l))
    case 3n++i 3n++j:
      Empty.absurd(Corner(3n+i, 3n+j, px, py, qx, qy), big(3n+i, 3n+j, 3n, 3n, A.zero_le(i), A.zero_le(j), {==}, l))

# ---- Counted from the corner of the box ----

def sub_none(x: Nat) -> {Nat.sub(x, 0n) == x : Nat}:
  match x:
    case 0n:
      {==}
    case 1n+p:
      {==}

def lt_sub(l: Nat, x: Nat, r: Nat, a: Yes(Nat.is_le(l, x)), b: Yes(Nat.is_lt(x, r))) -> Yes(Nat.is_lt(Nat.sub(x, l), Nat.sub(r, l))):
  match l x r:
    case 0n +x +r:
      %Equal.sym(Nat, Nat.sub(x, 0n), x, sub_none(x)) : Yes(Nat.is_lt(_, Nat.sub(r, 0n)))
      %Equal.sym(Nat, Nat.sub(r, 0n), r, sub_none(r)) : Yes(Nat.is_lt(x, _))
      b
    case 1n++p 0n +r:
      Empty.absurd(Yes(Nat.is_lt(Nat.sub(0n, 1n+p), Nat.sub(r, 1n+p))), M.clash(a))
    case 1n++p 1n++q 0n:
      Empty.absurd(Yes(Nat.is_lt(Nat.sub(1n+q, 1n+p), Nat.sub(0n, 1n+p))), M.clash(b))
    case 1n+p 1n+q 1n+s:
      lt_sub(p, q, s, a, b)

def rim_sub(l: Nat, x: Nat, r: Nat, a: Yes(Nat.is_le(l, x)), b: Yes(Nat.is_le(r, 1n+x))) -> Yes(Nat.is_le(Nat.sub(r, l), 1n+Nat.sub(x, l))):
  match l x r:
    case 0n +x +r:
      %Equal.sym(Nat, Nat.sub(x, 0n), x, sub_none(x)) : Yes(Nat.is_le(Nat.sub(r, 0n), 1n+_))
      %Equal.sym(Nat, Nat.sub(r, 0n), r, sub_none(r)) : Yes(Nat.is_le(_, 1n+x))
      b
    case 1n++p 0n +r:
      Empty.absurd(Yes(Nat.is_le(Nat.sub(r, 1n+p), 1n+Nat.sub(0n, 1n+p))), M.clash(a))
    case 1n++p 1n++q 0n:
      {==}
    case 1n+p 1n+q 1n+s:
      rim_sub(p, q, s, a, b)

def low_sub(l: Nat, x: Nat, b: Yes(Nat.is_le(x, l))) -> Yes(Nat.is_le(Nat.sub(x, l), 0n)):
  match l x:
    case 0n +x:
      %Equal.sym(Nat, Nat.sub(x, 0n), x, sub_none(x)) : Yes(Nat.is_le(_, 0n))
      b
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      low_sub(p, q, b)

def suc_sub(l: Nat, k: Nat, a: Yes(Nat.is_le(l, k))) -> {Nat.sub(1n+k, l) == 1n+Nat.sub(k, l) : Nat}:
  match l k:
    case 0n +k:
      %Equal.sym(Nat, Nat.sub(k, 0n), k, sub_none(k)) : {Nat.sub(1n+k, 0n) == 1n+_ : Nat}
      {==}
    case 1n+p 0n:
      Empty.absurd({Nat.sub(1n, 1n+p) == 1n+Nat.sub(0n, 1n+p) : Nat}, M.clash(a))
    case 1n+p 1n+q:
      suc_sub(p, q, a)

def pair_sub(l: Nat, x: Nat, k: Nat, a: Yes(Nat.is_le(l, x)), b: Yes(Nat.is_le(l, k))) -> {M.inside(x, k, 2n) == M.inside(Nat.sub(x, l), Nat.sub(k, l), 2n) : Bool}:
  match l x k:
    case 0n +x +k:
      %Equal.sym(Nat, Nat.sub(x, 0n), x, sub_none(x)) : {M.inside(x, k, 2n) == M.inside(_, Nat.sub(k, 0n), 2n) : Bool}
      %Equal.sym(Nat, Nat.sub(k, 0n), k, sub_none(k)) : {M.inside(x, k, 2n) == M.inside(x, _, 2n) : Bool}
      {==}
    case 1n++p 0n +k:
      Empty.absurd({M.inside(0n, k, 2n) == M.inside(Nat.sub(0n, 1n+p), Nat.sub(k, 1n+p), 2n) : Bool}, M.clash(a))
    case 1n++p 1n++q 0n:
      Empty.absurd({M.inside(1n+q, 0n, 2n) == M.inside(Nat.sub(1n+q, 1n+p), Nat.sub(0n, 1n+p), 2n) : Bool}, M.clash(b))
    case 1n+p 1n+q 1n+s:
      pair_sub(p, q, s, a, b)

def eq_sub(l: Nat, x: Nat, k: Nat, a: Yes(Nat.is_le(l, x)), b: Yes(Nat.is_le(l, k))) -> {Nat.is_eq(x, k) == Nat.is_eq(Nat.sub(x, l), Nat.sub(k, l)) : Bool}:
  match l x k:
    case 0n +x +k:
      %Equal.sym(Nat, Nat.sub(x, 0n), x, sub_none(x)) : {Nat.is_eq(x, k) == Nat.is_eq(_, Nat.sub(k, 0n)) : Bool}
      %Equal.sym(Nat, Nat.sub(k, 0n), k, sub_none(k)) : {Nat.is_eq(x, k) == Nat.is_eq(x, _) : Bool}
      {==}
    case 1n++p 0n +k:
      Empty.absurd({Nat.is_eq(0n, k) == Nat.is_eq(Nat.sub(0n, 1n+p), Nat.sub(k, 1n+p)) : Bool}, M.clash(a))
    case 1n++p 1n++q 0n:
      Empty.absurd({Nat.is_eq(1n+q, 0n) == Nat.is_eq(Nat.sub(1n+q, 1n+p), Nat.sub(0n, 1n+p)) : Bool}, M.clash(b))
    case 1n+p 1n+q 1n+s:
      eq_sub(p, q, s, a, b)

def back_sub(+l: Nat, +x: Nat, +y: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(l, y)), e: {Nat.sub(x, l) == Nat.sub(y, l) : Nat}) -> {x == y : Nat}:
  A.eq_of_is_eq(x, y, (%Equal.sym(Bool, Nat.is_eq(x, y), Nat.is_eq(Nat.sub(x, l), Nat.sub(y, l)), eq_sub(l, x, y, a, b)) : Yes(_); eq_yes(Nat.sub(x, l), Nat.sub(y, l), e)))

# x, y lies in the box l, d, r, t and not on the weaver at kx, ky.
def Room(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat) -> Data:
  Both(Yes(cell_in(B.Bounds{l, d, r, t}, x, y)), No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n)))

def in_l(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +x: Nat, +y: Nat, h: Yes(cell_in(B.Bounds{l, d, r, t}, x, y))) -> Yes(Nat.is_le(l, x)):
  left(Nat.is_le(l, x), Nat.is_lt(x, r), left(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(d, y) && Nat.is_lt(y, t), h))

def in_r(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +x: Nat, +y: Nat, h: Yes(cell_in(B.Bounds{l, d, r, t}, x, y))) -> Yes(Nat.is_lt(x, r)):
  right(Nat.is_le(l, x), Nat.is_lt(x, r), left(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(d, y) && Nat.is_lt(y, t), h))

def in_d(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +x: Nat, +y: Nat, h: Yes(cell_in(B.Bounds{l, d, r, t}, x, y))) -> Yes(Nat.is_le(d, y)):
  left(Nat.is_le(d, y), Nat.is_lt(y, t), right(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(d, y) && Nat.is_lt(y, t), h))

def in_t(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +x: Nat, +y: Nat, h: Yes(cell_in(B.Bounds{l, d, r, t}, x, y))) -> Yes(Nat.is_lt(y, t)):
  right(Nat.is_le(d, y), Nat.is_lt(y, t), right(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(d, y) && Nat.is_lt(y, t), h))

def room_in(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, z: Room(l, d, r, t, kx, ky, x, y)) -> Yes(cell_in(B.Bounds{l, d, r, t}, x, y)):
  M.fst(Yes(cell_in(B.Bounds{l, d, r, t}, x, y)), No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n)), z)

def freed(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, +k: Yes(cell_in(B.Bounds{l, d, r, t}, kx, ky)), +z: Room(l, d, r, t, kx, ky, x, y)) ->
    Free(Nat.sub(r, l), Nat.sub(t, d), Nat.sub(kx, l), Nat.sub(ky, d), Nat.sub(x, l), Nat.sub(y, d)):
  +i = {room_in(l, d, r, t, kx, ky, x, y, z) : Yes(cell_in(B.Bounds{l, d, r, t}, x, y))}
  ((lt_sub(l, x, r, in_l(l, d, r, t, x, y, i), in_r(l, d, r, t, x, y, i)), lt_sub(d, y, t, in_d(l, d, r, t, x, y, i), in_t(l, d, r, t, x, y, i))),
    (%pair_sub(l, x, kx, in_l(l, d, r, t, x, y, i), in_l(l, d, r, t, kx, ky, k)) : No(_ && M.inside(Nat.sub(y, d), Nat.sub(ky, d), 2n))
     %pair_sub(d, y, ky, in_d(l, d, r, t, x, y, i), in_d(l, d, r, t, kx, ky, k)) : No(M.inside(x, kx, 2n) && _)
     M.snd(Yes(cell_in(B.Bounds{l, d, r, t}, x, y)), No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n)), z)))

def off_sub(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +g: Yes(cell_in(B.Bounds{l, d, r, t}, gx, gy)), +i: Yes(cell_in(B.Bounds{l, d, r, t}, x, y)), +n: Off(gx, gy, x, y)) ->
    Off(Nat.sub(gx, l), Nat.sub(gy, d), Nat.sub(x, l), Nat.sub(y, d)):
  %eq_sub(l, x, gx, in_l(l, d, r, t, x, y, i), in_l(l, d, r, t, gx, gy, g)) : No(_ && Nat.is_eq(Nat.sub(y, d), Nat.sub(gy, d)))
  %eq_sub(d, y, gy, in_d(l, d, r, t, x, y, i), in_d(l, d, r, t, gx, gy, g)) : No(Nat.is_eq(x, gx) && _)
  n

def side_no(+l: Nat, +r: Nat, +x: Nat, +a: Yes(Nat.is_le(l, x)), +n: No(Nat.is_le(Nat.sub(r, l), 1n+Nat.sub(x, l)) && Nat.is_le(Nat.sub(x, l), 0n))) -> No(Nat.is_le(r, 1n+x) && Nat.is_le(x, l)):
  never(Nat.is_le(r, 1n+x) && Nat.is_le(x, l), +h => yes_no(Nat.is_le(Nat.sub(r, l), 1n+Nat.sub(x, l)) && Nat.is_le(Nat.sub(x, l), 0n),
    both(Nat.is_le(Nat.sub(r, l), 1n+Nat.sub(x, l)), Nat.is_le(Nat.sub(x, l), 0n), rim_sub(l, x, r, a, left(Nat.is_le(r, 1n+x), Nat.is_le(x, l), h)), low_sub(l, x, right(Nat.is_le(r, 1n+x), Nat.is_le(x, l), h))), n))

def Port(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat) -> Data:
  Both(Both({px == qx : Nat}, {py == qy : Nat}), Both(No(Nat.is_le(r, 1n+px) && Nat.is_le(px, l)), No(Nat.is_le(t, 1n+py) && Nat.is_le(py, d))))

def port_go(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +ip: Yes(cell_in(B.Bounds{l, d, r, t}, px, py)), +iq: Yes(cell_in(B.Bounds{l, d, r, t}, qx, qy)),
  c: Corner(Nat.sub(r, l), Nat.sub(t, d), Nat.sub(px, l), Nat.sub(py, d), Nat.sub(qx, l), Nat.sub(qy, d))) -> Port(l, d, r, t, px, py, qx, qy):
  (i, o) = c
  +X = {Nat.is_le(Nat.sub(r, l), 1n+Nat.sub(px, l)) && Nat.is_le(Nat.sub(px, l), 0n) : Bool}
  +Y = {Nat.is_le(Nat.sub(t, d), 1n+Nat.sub(py, d)) && Nat.is_le(Nat.sub(py, d), 0n) : Bool}
  +j = {i : Both({Nat.sub(px, l) == Nat.sub(qx, l) : Nat}, {Nat.sub(py, d) == Nat.sub(qy, d) : Nat})}
  +p = {o : Both(No(X), No(Y))}
  ((back_sub(l, px, qx, in_l(l, d, r, t, px, py, ip), in_l(l, d, r, t, qx, qy, iq), M.fst({Nat.sub(px, l) == Nat.sub(qx, l) : Nat}, {Nat.sub(py, d) == Nat.sub(qy, d) : Nat}, j)),
    back_sub(d, py, qy, in_d(l, d, r, t, px, py, ip), in_d(l, d, r, t, qx, qy, iq), M.snd({Nat.sub(px, l) == Nat.sub(qx, l) : Nat}, {Nat.sub(py, d) == Nat.sub(qy, d) : Nat}, j))),
    (side_no(l, r, px, in_l(l, d, r, t, px, py, ip), M.fst(No(X), No(Y), p)), side_no(d, t, py, in_d(l, d, r, t, px, py, ip), M.snd(No(X), No(Y), p))))

# In a box of fewer than 8 tiles with a weaver and a node at gx, gy, all other
# places are one, in a corner.
def port(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat,
  +k: Yes(cell_in(B.Bounds{l, d, r, t}, kx, ky)), +k1: Yes(cell_in(B.Bounds{l, d, r, t}, 1n+kx, 1n+ky)), small: Yes(Nat.is_lt(F.area_of(B.Bounds{l, d, r, t}), 8n)),
  +g: Room(l, d, r, t, kx, ky, gx, gy), +p: Room(l, d, r, t, kx, ky, px, py), +q: Room(l, d, r, t, kx, ky, qx, qy), +u: Off(gx, gy, px, py), +v: Off(gx, gy, qx, qy)) -> Port(l, d, r, t, px, py, qx, qy):
  +ig = {room_in(l, d, r, t, kx, ky, gx, gy, g) : Yes(cell_in(B.Bounds{l, d, r, t}, gx, gy))}
  +ip = {room_in(l, d, r, t, kx, ky, px, py, p) : Yes(cell_in(B.Bounds{l, d, r, t}, px, py))}
  +iq = {room_in(l, d, r, t, kx, ky, qx, qy, q) : Yes(cell_in(B.Bounds{l, d, r, t}, qx, qy))}
  port_go(l, d, r, t, px, py, qx, qy, ip, iq,
    shape(Nat.sub(r, l), Nat.sub(t, d), Nat.sub(kx, l), Nat.sub(ky, d), Nat.sub(gx, l), Nat.sub(gy, d), Nat.sub(px, l), Nat.sub(py, d), Nat.sub(qx, l), Nat.sub(qy, d),
      (%suc_sub(l, kx, in_l(l, d, r, t, kx, ky, k)) : Yes(Nat.is_lt(_, Nat.sub(r, l))); lt_sub(l, 1n+kx, r, in_l(l, d, r, t, 1n+kx, 1n+ky, k1), in_r(l, d, r, t, 1n+kx, 1n+ky, k1))),
      (%suc_sub(d, ky, in_d(l, d, r, t, kx, ky, k)) : Yes(Nat.is_lt(_, Nat.sub(t, d))); lt_sub(d, 1n+ky, t, in_d(l, d, r, t, 1n+kx, 1n+ky, k1), in_t(l, d, r, t, 1n+kx, 1n+ky, k1))),
      small, freed(l, d, r, t, kx, ky, gx, gy, k, g), freed(l, d, r, t, kx, ky, px, py, k, p), freed(l, d, r, t, kx, ky, qx, qy, k, q),
      off_sub(l, d, r, t, gx, gy, px, py, ig, ip, u), off_sub(l, d, r, t, gx, gy, qx, qy, ig, iq, v)))

# ---- What stands outside the ports ----

def at_x(l: Game.Link) -> Nat:
  match l:
    case Game.Link{x, y}:
      x

def at_y(l: Game.Link) -> Nat:
  match l:
    case Game.Link{x, y}:
      y

def cover(+ts: +List<G.Tile>, +z: Game.Link) -> Nat:
  cov(ts, at_x(z), at_y(z))

def over(m: Maybe<&2, G.Tile>, +z: Game.Link) -> Nat:
  match m:
    case None{}:
      0n
    case Some{t}:
      M.ones(G.covers(t, at_x(z), at_y(z)))

def on_belt(s: Maybe<&2, G.Spot>) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{G.Spot{k, G.Tile{b, x, y, rot, item, to, links}}}:
      G.is_belt(b)

# How far outside a port something stands for sure: 1 tile for a belt, 2 for others.
def far(b: Bool) -> Nat:
  match b:
    case True{}:
      1n
    case False{}:
      2n

def reach(e: G.Entry, +n: Nat) -> Bool:
  match e:
    case G.Direct{}:
      Nat.is_eq(n, 1n)
    case G.Pushed{b}:
      Nat.is_eq(G.size(b), 1n) && (Nat.is_eq(n, 1n) || Nat.is_eq(n, 2n))
    case G.Beamed{b}:
      Nat.is_eq(G.size(b), 1n) && (Nat.is_eq(n, 2n) || Nat.is_eq(n, 3n))

def belt_reach(a: Bool, b: G.Block, e: Yes(Nat.is_eq(G.size(b), 1n))) -> Yes(reach(G.belt_entry(a, b), 1n)):
  match a:
    case True{}:
      {==}
    case False{}:
      both(Nat.is_eq(G.size(b), 1n), True{}, e, {==})

def beam_reach(a: Bool, b: G.Block, e: Yes(Nat.is_eq(G.size(b), 1n))) -> Yes(reach(G.bridge_entry(a, b), 2n)):
  match a:
    case True{}:
      both(Nat.is_eq(G.size(b), 1n), True{}, e, {==})
    case False{}:
      {==}

def block_reach(b: G.Block, +a: Bool, +c: Bool, +f: Bool) -> Yes(reach(G.entry_of(b, a, c, f), far(G.is_belt(b)))):
  match b:
    case G.Factory{k}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      belt_reach(a, G.Conveyor{}, {==})
    case G.Titanium{}:
      belt_reach(a, G.Titanium{}, {==})
    case G.Armored{}:
      belt_reach(a, G.Armored{}, {==})
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      beam_reach(c, G.Bridge{}, {==})
    case G.Phase{}:
      beam_reach(c || f, G.Phase{}, {==})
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

def entry_reach(s: Maybe<&2, G.Spot>, +from: Game.Rot, +rate: R.Rate) -> Yes(reach(G.entry_kind(s, from, rate), far(on_belt(s)))):
  match s:
    case None{}:
      {==}
    case Some{G.Spot{k, G.Tile{b, x, y, rot, item, to, links}}}:
      block_reach(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(rate))

def one_in(+x: Nat) -> Yes(M.inside(x, x, 1n)):
  both(Nat.is_le(x, x), Nat.is_lt(x, Nat.add(x, 1n)), A.le_refl(x), (%Equal.sym(Nat, Nat.add(x, 1n), 1n+x, A.add_comm(x, 1n)) : Yes(Nat.is_lt(x, _)); A.lt_succ(x)))

def self(b: G.Block, l: Game.Link, +rot: Game.Rot, +to: Maybe<&2, Game.Link>, e: Yes(Nat.is_eq(G.size(b), 1n))) -> Yes(G.covers(G.outside(b, l, rot, to), at_x(l), at_y(l))):
  match l:
    case Game.Link{+x, +y}:
      +b2 = b
      %Equal.sym(Nat, G.size(b2), 1n, A.eq_of_is_eq(G.size(b2), 1n, e)) : Yes(M.inside(x, x, _) && M.inside(y, y, _))
      both(M.inside(x, x, 1n), M.inside(y, y, 1n), one_in(x), one_in(y))

def ones_yes(b: Bool, e: Yes(b)) -> T.Le(1n, M.ones(b)):
  match b:
    case True{}:
      {==}
    case False{}:
      e

# What one inlet adds outside, over the place z.
def led_cov(l: G.Led, +z: Game.Link) -> Nat:
  match l:
    case G.Led{extra, lead, own}:
      Nat.add(over(extra, z), cover(G.backs([lead]), z))

def back_there(+at: Game.Link, +dir: Game.Rot, +o: Nat) -> T.Le(1n, Nat.add(o, Nat.add(M.ones(G.covers(G.outside(G.Conveyor{}, at, dir, None{}), at_x(at), at_y(at))), 0n))):
  T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}}, [T.Claim{T.K{1n}, T.V{1n}}], [o, M.ones(G.covers(G.outside(G.Conveyor{}, at, dir, None{}), at_x(at), at_y(at)))], (ones_yes(G.covers(G.outside(G.Conveyor{}, at, dir, None{}), at_x(at), at_y(at)), self(G.Conveyor{}, at, dir, None{}, {==})), Unit{}), {==})

def extra_there(+b: G.Block, +at: Game.Link, +dir: Game.Rot, +to: Maybe<&2, Game.Link>, +o: Nat, +e: Yes(Nat.is_eq(G.size(b), 1n))) -> T.Le(1n, Nat.add(M.ones(G.covers(G.outside(b, at, dir, to), at_x(at), at_y(at))), o)):
  T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.V{0n}}], [M.ones(G.covers(G.outside(b, at, dir, to), at_x(at), at_y(at))), o], (ones_yes(G.covers(G.outside(b, at, dir, to), at_x(at), at_y(at)), self(b, at, dir, to, e)), Unit{}), {==})

def led_there(e: G.Entry, n: Nat, +s: Maybe<&2, G.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: R.Rate, +h: Yes(reach(e, n))) -> T.Le(1n, led_cov(G.led(e, s, k, x, y, from, item, rate), B.ahead(x, y, from, n))):
  match e n:
    case G.Direct{} 0n:
      Empty.absurd(T.Le(1n, led_cov(G.led(G.Direct{}, s, k, x, y, from, item, rate), B.ahead(x, y, from, 0n))), M.clash(h))
    case G.Direct{} 1n:
      back_there(B.ahead(x, y, from, 1n), B.back(from), 0n)
    case G.Direct{} 2n+m:
      Empty.absurd(T.Le(1n, led_cov(G.led(G.Direct{}, s, k, x, y, from, item, rate), B.ahead(x, y, from, 2n+m))), M.clash(h))
    case G.Pushed{+b} 0n:
      Empty.absurd(T.Le(1n, led_cov(G.led(G.Pushed{b}, s, k, x, y, from, item, rate), B.ahead(x, y, from, 0n))), M.clash(right(Nat.is_eq(G.size(b), 1n), False{}, h)))
    case G.Pushed{+b} 1n:
      extra_there(b, B.ahead(x, y, from, 1n), B.back(from), None{}, cover(G.backs([G.Lead{item, Some{k}, B.ahead(x, y, from, 2n), B.back(from), rate}]), B.ahead(x, y, from, 1n)), left(Nat.is_eq(G.size(b), 1n), True{}, h))
    case G.Pushed{+b} 2n:
      back_there(B.ahead(x, y, from, 2n), B.back(from), over(Some{G.outside(b, B.ahead(x, y, from, 1n), B.back(from), None{})}, B.ahead(x, y, from, 2n)))
    case G.Pushed{+b} 3n+m:
      Empty.absurd(T.Le(1n, led_cov(G.led(G.Pushed{b}, s, k, x, y, from, item, rate), B.ahead(x, y, from, 3n+m))), M.clash(right(Nat.is_eq(G.size(b), 1n), False{}, h)))
    case G.Beamed{+b} 0n:
      Empty.absurd(T.Le(1n, led_cov(G.led(G.Beamed{b}, s, k, x, y, from, item, rate), B.ahead(x, y, from, 0n))), M.clash(right(Nat.is_eq(G.size(b), 1n), False{}, h)))
    case G.Beamed{+b} 1n:
      Empty.absurd(T.Le(1n, led_cov(G.led(G.Beamed{b}, s, k, x, y, from, item, rate), B.ahead(x, y, from, 1n))), M.clash(right(Nat.is_eq(G.size(b), 1n), False{}, h)))
    case G.Beamed{+b} 2n:
      extra_there(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}}, cover(G.backs([G.Lead{item, Some{k}, B.ahead(x, y, from, 3n), B.back(from), rate}]), B.ahead(x, y, from, 2n)), left(Nat.is_eq(G.size(b), 1n), True{}, h))
    case G.Beamed{+b} 3n:
      back_there(B.ahead(x, y, from, 3n), B.back(from), over(Some{G.outside(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}})}, B.ahead(x, y, from, 3n)))
    case G.Beamed{+b} 4n+m:
      Empty.absurd(T.Le(1n, led_cov(G.led(G.Beamed{b}, s, k, x, y, from, item, rate), B.ahead(x, y, from, 4n+m))), M.clash(right(Nat.is_eq(G.size(b), 1n), False{}, h)))

def cov_append(xs: +List<G.Tile>, +ys: +List<G.Tile>, +z: Game.Link) -> {cover(List.append(&2, G.Tile, xs, ys), z) == Nat.add(cover(xs, z), cover(ys, z)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +c = {M.ones(G.covers(t, at_x(z), at_y(z))) : Nat}
      %Equal.sym(Nat, cover(List.append(&2, G.Tile, r, ys), z), Nat.add(cover(r, z), cover(ys, z)), cov_append(r, ys, z)) : {Nat.add(c, _) == Nat.add(Nat.add(c, cover(r, z)), cover(ys, z)) : Nat}
      Equal.sym(Nat, Nat.add(Nat.add(c, cover(r, z)), cover(ys, z)), Nat.add(c, Nat.add(cover(r, z), cover(ys, z))), A.add_assoc(c, cover(r, z), cover(ys, z)))

# The blocks outside the inlets that cover z.
def fed(l: G.Leads, +z: Game.Link) -> Nat:
  match l:
    case G.Leads{es, ls, gs}:
      Nat.add(cover(es, z), cover(G.backs(ls), z))

def cons_cov(m: Maybe<&2, G.Tile>, +es: +List<G.Tile>, +z: Game.Link) -> {cover(G.cons_tile(m, es), z) == Nat.add(over(m, z), cover(es, z)) : Nat}:
  match m:
    case None{}:
      {==}
    case Some{t}:
      {==}

def lead_cov(l: G.Lead, +ls: +List<G.Lead>, +z: Game.Link) -> {cover(G.backs(l <> ls), z) == Nat.add(cover(G.backs([l]), z), cover(G.backs(ls), z)) : Nat}:
  match l:
    case G.Lead{item, entry, +at, +dir, rate}:
      +c = {M.ones(G.covers(G.outside(G.Conveyor{}, at, dir, None{}), at_x(z), at_y(z))) : Nat}
      %Equal.sym(Nat, Nat.add(c, 0n), c, A.add_zero(c)) : {Nat.add(c, cover(G.backs(ls), z)) == Nat.add(_, cover(G.backs(ls), z)) : Nat}
      {==}

def join_fed(l: G.Led, +k: Nat, rest: G.Leads, +z: Game.Link) -> T.Le(Nat.add(led_cov(l, z), fed(rest, z)), fed(G.join(l, k, rest), z)):
  match l rest:
    case G.Led{+extra, +lead, own} G.Leads{+es, +ls, gs}:
      %Equal.sym(Nat, cover(G.cons_tile(extra, es), z), Nat.add(over(extra, z), cover(es, z)), cons_cov(extra, es, z)) :
        T.Le(Nat.add(Nat.add(over(extra, z), cover(G.backs([lead]), z)), Nat.add(cover(es, z), cover(G.backs(ls), z))), Nat.add(_, cover(G.backs(lead <> ls), z)))
      %Equal.sym(Nat, cover(G.backs(lead <> ls), z), Nat.add(cover(G.backs([lead]), z), cover(G.backs(ls), z)), lead_cov(lead, ls, z)) :
        T.Le(Nat.add(Nat.add(over(extra, z), cover(G.backs([lead]), z)), Nat.add(cover(es, z), cover(G.backs(ls), z))), Nat.add(Nat.add(over(extra, z), cover(es, z)), _))
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{3n}}}}, [], [over(extra, z), cover(G.backs([lead]), z), cover(es, z), cover(G.backs(ls), z)], Unit{}, {==})

# From Chain.bend.
def rot_eq(d: Game.Rot, e: Game.Rot, h: Yes(P.same_rot(d, e))) -> {d == e : Game.Rot}:
  match d e:
    case Game.East{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, M.clash(h))

# The inlet g is for this item and stands at x, y, fed from that side.
def fits(g: G.Inlet, +item: Nat, +x: Nat, +y: Nat, +from: Game.Rot) -> Bool:
  match g:
    case G.Inlet{a, b, f, i, rate}:
      Nat.is_eq(i, item) && (Nat.is_eq(a, x) && (Nat.is_eq(b, y) && P.same_rot(f, from)))

def here(ins: +List<G.Inlet>, +item: Nat, +x: Nat, +y: Nat, +from: Game.Rot) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{g, r}:
      fits(g, item, x, y, from) || here(r, item, x, y, from)

# Where something stands for sure outside the port at x, y.
def spot(+ts: +List<G.Tile>, +x: Nat, +y: Nat, +from: Game.Rot) -> Game.Link:
  B.ahead(4n+x, 4n+y, from, far(on_belt(G.find(ts, 0n, 4n+x, 4n+y))))

def led_of(g: G.Inlet, +ts: +List<G.Tile>, +k: Nat) -> G.Led:
  match g:
    case G.Inlet{+x, +y, +from, item, +rate}:
      G.led(G.entry_kind(G.find(ts, 0n, 4n+x, 4n+y), from, rate), G.find(ts, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate)

def fit_led(g: G.Inlet, +ts: +List<G.Tile>, +k: Nat, +item: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +h: Yes(fits(g, item, x, y, from))) -> T.Le(1n, led_cov(led_of(g, ts, k), spot(ts, x, y, from))):
  match g:
    case G.Inlet{+a, +b, +f, +i, +rate}:
      +h1 = {right(Nat.is_eq(i, item), Nat.is_eq(a, x) && (Nat.is_eq(b, y) && P.same_rot(f, from)), h) : Yes(Nat.is_eq(a, x) && (Nat.is_eq(b, y) && P.same_rot(f, from)))}
      +h2 = {right(Nat.is_eq(a, x), Nat.is_eq(b, y) && P.same_rot(f, from), h1) : Yes(Nat.is_eq(b, y) && P.same_rot(f, from))}
      +G0 = {G.led(G.entry_kind(G.find(ts, 0n, 4n+a, 4n+b), f, rate), G.find(ts, 0n, 4n+a, 4n+b), k, 4n+a, 4n+b, f, i, rate) : G.Led}
      %A.eq_of_is_eq(a, x, left(Nat.is_eq(a, x), Nat.is_eq(b, y) && P.same_rot(f, from), h1)) : T.Le(1n, led_cov(G0, spot(ts, _, y, from)))
      %A.eq_of_is_eq(b, y, left(Nat.is_eq(b, y), P.same_rot(f, from), h2)) : T.Le(1n, led_cov(G0, spot(ts, a, _, from)))
      %rot_eq(f, from, right(Nat.is_eq(b, y), P.same_rot(f, from), h2)) : T.Le(1n, led_cov(G0, spot(ts, a, b, _)))
      led_there(G.entry_kind(G.find(ts, 0n, 4n+a, 4n+b), f, rate), far(on_belt(G.find(ts, 0n, 4n+a, 4n+b))), G.find(ts, 0n, 4n+a, 4n+b), k, 4n+a, 4n+b, f, i, rate, entry_reach(G.find(ts, 0n, 4n+a, 4n+b), f, rate))

def leads_led(g: G.Inlet, +r: +List<G.Inlet>, +ts: +List<G.Tile>, +k: Nat, +z: Game.Link) ->
    T.Le(Nat.add(led_cov(led_of(g, ts, k), z), fed(G.leads(r, ts, G.next(led_of(g, ts, k), k)), z)), fed(G.leads(g <> r, ts, k), z)):
  match g:
    case G.Inlet{+x, +y, +from, +item, +rate}:
      +l = {G.led(G.entry_kind(G.find(ts, 0n, 4n+x, 4n+y), from, rate), G.find(ts, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate) : G.Led}
      join_fed(l, k, G.leads(r, ts, G.next(l, k)), z)

def or_split(a: Bool, b: Bool, -c: Data, h: Yes(a || b), f: Yes(a) -> c, g: Yes(b) -> c) -> c:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(h)

# Something stands outside the inlet for an item.
def one_fed(ins: +List<G.Inlet>, +ts: +List<G.Tile>, +k: Nat, +item: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +h: Yes(here(ins, item, x, y, from))) -> T.Le(1n, fed(G.leads(ins, ts, k), spot(ts, x, y, from))):
  match ins:
    case Nil{}:
      Empty.absurd(T.Le(1n, fed(G.leads(Nil{}, ts, k), spot(ts, x, y, from))), M.clash(h))
    case Con{+g, +r}:
      +z = {spot(ts, x, y, from) : Game.Link}
      +a = {led_cov(led_of(g, ts, k), z) : Nat}
      +b = {fed(G.leads(r, ts, G.next(led_of(g, ts, k), k)), z) : Nat}
      +c = {fed(G.leads(g <> r, ts, k), z) : Nat}
      +s = {leads_led(g, r, ts, k, z) : T.Le(Nat.add(a, b), c)}
      or_split(fits(g, item, x, y, from), here(r, item, x, y, from), T.Le(1n, c), h,
        u => T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}, T.Claim{T.K{1n}, T.V{1n}}], [c, a, b], (s, (fit_led(g, ts, k, item, x, y, from, u), Unit{})), {==}),
        v => T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}, T.Claim{T.K{1n}, T.V{2n}}], [c, a, b], (s, (one_fed(r, ts, G.next(led_of(g, ts, k), k), item, x, y, from, v), Unit{})), {==}))

def two_items(g: G.Inlet, +i: Nat, +j: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +d: No(Nat.is_eq(i, j)), +u: Yes(fits(g, i, x, y, from)), +v: Yes(fits(g, j, x, y, from))) -> Empty:
  match g:
    case G.Inlet{+a, +b, +f, +m, rate}:
      +w = {Nat.is_eq(a, x) && (Nat.is_eq(b, y) && P.same_rot(f, from)) : Bool}
      yes_no(Nat.is_eq(i, j), (%A.eq_of_is_eq(m, i, left(Nat.is_eq(m, i), w, u)) : Yes(Nat.is_eq(_, j)); left(Nat.is_eq(m, j), w, v)), d)

# Two inlets at one place, fed from one side, for different items: two blocks
# stand at the same place outside.
def two_fed(ins: +List<G.Inlet>, +ts: +List<G.Tile>, +k: Nat, +i: Nat, +j: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +d: No(Nat.is_eq(i, j)), +h: Yes(here(ins, i, x, y, from)), +m: Yes(here(ins, j, x, y, from))) ->
    T.Le(2n, fed(G.leads(ins, ts, k), spot(ts, x, y, from))):
  match ins:
    case Nil{}:
      Empty.absurd(T.Le(2n, fed(G.leads(Nil{}, ts, k), spot(ts, x, y, from))), M.clash(h))
    case Con{+g, +r}:
      +z = {spot(ts, x, y, from) : Game.Link}
      +k2 = {G.next(led_of(g, ts, k), k) : Nat}
      +a = {led_cov(led_of(g, ts, k), z) : Nat}
      +b = {fed(G.leads(r, ts, k2), z) : Nat}
      +c = {fed(G.leads(g <> r, ts, k), z) : Nat}
      +s = {leads_led(g, r, ts, k, z) : T.Le(Nat.add(a, b), c)}
      or_split(fits(g, i, x, y, from), here(r, i, x, y, from), T.Le(2n, c), h,
        +u => or_split(fits(g, j, x, y, from), here(r, j, x, y, from), T.Le(2n, c), m,
          v => Empty.absurd(T.Le(2n, c), two_items(g, i, j, x, y, from, d, u, v)),
          v => T.lin(T.Claim{T.K{2n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}, T.Claim{T.K{1n}, T.V{1n}}, T.Claim{T.K{1n}, T.V{2n}}], [c, a, b], (s, (fit_led(g, ts, k, i, x, y, from, u), (one_fed(r, ts, k2, j, x, y, from, v), Unit{}))), {==})),
        +u => or_split(fits(g, j, x, y, from), here(r, j, x, y, from), T.Le(2n, c), m,
          v => T.lin(T.Claim{T.K{2n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}, T.Claim{T.K{1n}, T.V{1n}}, T.Claim{T.K{1n}, T.V{2n}}], [c, a, b], (s, (fit_led(g, ts, k, j, x, y, from, v), (one_fed(r, ts, k2, i, x, y, from, u), Unit{}))), {==}),
          v => T.lin(T.Claim{T.K{2n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}, T.Claim{T.K{2n}, T.V{2n}}], [c, a, b], (s, (two_fed(r, ts, k2, i, j, x, y, from, d, u, v), Unit{})), {==})))

# ---- The outside belts in groups ----

def pick(b: Bool, n: Nat) -> Nat:
  match b:
    case True{}:
      n
    case False{}:
      0n

def keep_cov(yes: Bool, l: G.Lead, +ls: +List<G.Lead>, +z: Game.Link) -> {cover(G.backs(G.keep(yes, l, ls)), z) == Nat.add(pick(yes, cover(G.backs([l]), z)), cover(G.backs(ls), z)) : Nat}:
  match yes:
    case True{}:
      lead_cov(l, ls, z)
    case False{}:
      {==}

def back_append(xs: +List<G.Lead>, +ys: +List<G.Lead>, +z: Game.Link) -> {cover(G.backs(List.append(&2, G.Lead, xs, ys)), z) == Nat.add(cover(G.backs(xs), z), cover(G.backs(ys), z)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      +c = {cover(G.backs([l]), z) : Nat}
      %Equal.sym(Nat, cover(G.backs(l <> r), z), Nat.add(c, cover(G.backs(r), z)), lead_cov(l, r, z)) : {cover(G.backs(l <> List.append(&2, G.Lead, r, ys)), z) == Nat.add(_, cover(G.backs(ys), z)) : Nat}
      %Equal.sym(Nat, cover(G.backs(l <> List.append(&2, G.Lead, r, ys)), z), Nat.add(c, cover(G.backs(List.append(&2, G.Lead, r, ys)), z)), lead_cov(l, List.append(&2, G.Lead, r, ys), z)) : {_ == Nat.add(Nat.add(c, cover(G.backs(r), z)), cover(G.backs(ys), z)) : Nat}
      %Equal.sym(Nat, cover(G.backs(List.append(&2, G.Lead, r, ys)), z), Nat.add(cover(G.backs(r), z), cover(G.backs(ys), z)), back_append(r, ys, z)) : {Nat.add(c, _) == Nat.add(Nat.add(c, cover(G.backs(r), z)), cover(G.backs(ys), z)) : Nat}
      Equal.sym(Nat, Nat.add(Nat.add(c, cover(G.backs(r), z)), cover(G.backs(ys), z)), Nat.add(c, Nat.add(cover(G.backs(r), z), cover(G.backs(ys), z))), A.add_assoc(c, cover(G.backs(r), z), cover(G.backs(ys), z)))

def pick_sum(b: Bool, +c: Nat, +p: Nat, +q: Nat, +s: Nat, i: T.Le(s, Nat.add(p, q))) -> T.Le(Nat.add(c, s), Nat.add(Nat.add(pick(Bool.not(Bool.xor(b, True{})), c), p), Nat.add(pick(Bool.not(Bool.xor(b, False{})), c), q))):
  match b:
    case True{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.K{0n}, T.V{3n}}}}, [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}], [c, s, p, q], (i, Unit{}), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{0n}, T.V{2n}}, T.Plus{T.V{0n}, T.V{3n}}}}, [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}], [c, s, p, q], (i, Unit{}), {==})

def groups(ls: +List<G.Lead>, +item: Nat, +z: Game.Link) -> T.Le(cover(G.backs(ls), z), Nat.add(cover(G.backs(G.group(ls, item, True{})), z), cover(G.backs(G.group(ls, item, False{})), z))):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      +b = {Nat.is_eq(G.lead_item(l), item) : Bool}
      +c = {cover(G.backs([l]), z) : Nat}
      +t = {G.group(r, item, True{}) : +List<G.Lead>}
      +f = {G.group(r, item, False{}) : +List<G.Lead>}
      %Equal.sym(Nat, cover(G.backs(l <> r), z), Nat.add(c, cover(G.backs(r), z)), lead_cov(l, r, z)) : T.Le(_, Nat.add(cover(G.backs(G.keep(Bool.not(Bool.xor(b, True{})), l, t)), z), cover(G.backs(G.keep(Bool.not(Bool.xor(b, False{})), l, f)), z)))
      %Equal.sym(Nat, cover(G.backs(G.keep(Bool.not(Bool.xor(b, True{})), l, t)), z), Nat.add(pick(Bool.not(Bool.xor(b, True{})), c), cover(G.backs(t), z)), keep_cov(Bool.not(Bool.xor(b, True{})), l, t, z)) :
        T.Le(Nat.add(c, cover(G.backs(r), z)), Nat.add(_, cover(G.backs(G.keep(Bool.not(Bool.xor(b, False{})), l, f)), z)))
      %Equal.sym(Nat, cover(G.backs(G.keep(Bool.not(Bool.xor(b, False{})), l, f)), z), Nat.add(pick(Bool.not(Bool.xor(b, False{})), c), cover(G.backs(f), z)), keep_cov(Bool.not(Bool.xor(b, False{})), l, f, z)) :
        T.Le(Nat.add(c, cover(G.backs(r), z)), Nat.add(Nat.add(pick(Bool.not(Bool.xor(b, True{})), c), cover(G.backs(t), z)), _))
      pick_sum(b, c, cover(G.backs(t), z), cover(G.backs(f), z), cover(G.backs(r), z), groups(r, item, z))

# Grouping the outside belts by item loses none.
def grouped_cov(+ls: +List<G.Lead>, +z: Game.Link) -> T.Le(cover(G.backs(ls), z), cover(G.backs(G.grouped(ls)), z)):
  +i = {G.first_item(ls) : Nat}
  %Equal.sym(Nat, cover(G.backs(List.append(&2, G.Lead, G.group(ls, i, True{}), G.group(ls, i, False{}))), z), Nat.add(cover(G.backs(G.group(ls, i, True{})), z), cover(G.backs(G.group(ls, i, False{})), z)), back_append(G.group(ls, i, True{}), G.group(ls, i, False{}), z)) :
    T.Le(cover(G.backs(ls), z), _)
  groups(ls, i, z)

# ---- Outside an outlet ----

def spilt(d: G.Drains, +z: Game.Link) -> Nat:
  match d:
    case G.Drains{es, vs}:
      Nat.add(cover(es, z), cover(vs, z))

def belt_out(s: Maybe<&2, G.Spot>, +dir: Game.Rot, e: Yes(G.faces_out(s, dir))) -> Yes(on_belt(s)):
  match s:
    case None{}:
      e
    case Some{G.Spot{k, G.Tile{b, x, y, rot, item, to, links}}}:
      left(G.is_belt(b), P.same_rot(rot, dir), e)

def self_ones(+b: G.Block, +at: Game.Link, +dir: Game.Rot, +e: Yes(Nat.is_eq(G.size(b), 1n))) -> T.Le(1n, M.ones(G.covers(G.outside(b, at, dir, None{}), at_x(at), at_y(at)))):
  ones_yes(G.covers(G.outside(b, at, dir, None{}), at_x(at), at_y(at)), self(b, at, dir, None{}, e))

def drain_there(direct: Bool, belt: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, rest: G.Drains, e: Yes(direct) -> Yes(belt)) -> T.Le(1n, spilt(G.drain(direct, x, y, dir, rest), B.ahead(x, y, dir, far(belt)))):
  match direct belt rest:
    case True{} True{} G.Drains{+es, +vs}:
      +z = {B.ahead(x, y, dir, 1n) : Game.Link}
      T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{1n}, T.V{1n}}], [cover(es, z), M.ones(G.covers(G.outside(G.Void{}, z, dir, None{}), at_x(z), at_y(z))), cover(vs, z)], (self_ones(G.Void{}, z, dir, {==}), Unit{}), {==})
    case True{} False{} +rest:
      Empty.absurd(T.Le(1n, spilt(G.drain(True{}, x, y, dir, rest), B.ahead(x, y, dir, 2n))), M.clash(e({==})))
    case False{} True{} G.Drains{+es, +vs}:
      +z = {B.ahead(x, y, dir, 1n) : Game.Link}
      +o = {cover(G.outside(G.Void{}, B.ahead(x, y, dir, 2n), dir, None{}) <> vs, z) : Nat}
      T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{1n}, T.V{0n}}], [M.ones(G.covers(G.outside(G.Conveyor{}, z, dir, None{}), at_x(z), at_y(z))), cover(es, z), o], (self_ones(G.Conveyor{}, z, dir, {==}), Unit{}), {==})
    case False{} False{} G.Drains{+es, +vs}:
      +z = {B.ahead(x, y, dir, 2n) : Game.Link}
      +o = {cover(G.outside(G.Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{}) <> es, z) : Nat}
      T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{1n}, T.V{1n}}], [o, M.ones(G.covers(G.outside(G.Void{}, z, dir, None{}), at_x(z), at_y(z))), cover(vs, z)], (self_ones(G.Void{}, z, dir, {==}), Unit{}), {==})

# Something stands outside the first outlet.
def one_out(+x: Nat, +y: Nat, +dir: Game.Rot, +r: +List<P.Outlet>, +ts: +List<G.Tile>) -> T.Le(1n, spilt(G.drains(P.Outlet{x, y, dir} <> r, ts), spot(ts, x, y, dir))):
  +s = {G.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, G.Spot>}
  drain_there(G.faces_out(s, dir), on_belt(s), 4n+x, 4n+y, dir, G.drains(r, ts), e => belt_out(s, dir, e))

# ---- One block a place, outside too ----

def fed_split(ld: G.Leads, +z: Game.Link) -> {fed(ld, z) == Nat.add(cover(G.extra_of(ld), z), cover(G.backs(G.leads_of(ld)), z)) : Nat}:
  match ld:
    case G.Leads{es, ls, gs}:
      {==}

def spilt_split(dr: G.Drains, +z: Game.Link) -> {spilt(dr, z) == Nat.add(cover(G.drain_extra(dr), z), cover(G.voids_of(dr), z)) : Nat}:
  match dr:
    case G.Drains{es, vs}:
      {==}

def five_cov(+a: +List<G.Tile>, +b: +List<G.Tile>, +c: +List<G.Tile>, +d: +List<G.Tile>, +e: +List<G.Tile>, +z: Game.Link) ->
    {cover(List.append(&2, G.Tile, a, List.append(&2, G.Tile, b, List.append(&2, G.Tile, c, List.append(&2, G.Tile, d, e)))), z) == Nat.add(cover(a, z), Nat.add(cover(b, z), Nat.add(cover(c, z), Nat.add(cover(d, z), cover(e, z))))) : Nat}:
  +de = {List.append(&2, G.Tile, d, e) : +List<G.Tile>}
  +cde = {List.append(&2, G.Tile, c, de) : +List<G.Tile>}
  +bcde = {List.append(&2, G.Tile, b, cde) : +List<G.Tile>}
  %cov_append(d, e, z) : {cover(List.append(&2, G.Tile, a, bcde), z) == Nat.add(cover(a, z), Nat.add(cover(b, z), Nat.add(cover(c, z), _))) : Nat}
  %cov_append(c, de, z) : {cover(List.append(&2, G.Tile, a, bcde), z) == Nat.add(cover(a, z), Nat.add(cover(b, z), _)) : Nat}
  %cov_append(b, cde, z) : {cover(List.append(&2, G.Tile, a, bcde), z) == Nat.add(cover(a, z), _) : Nat}
  cov_append(a, bcde, z)

# Outside the ports there is at most one block a place.
def lone(+ts: +List<G.Tile>, +ld: G.Leads, +dr: G.Drains, +grid: +List<Game.Link>, +z: Game.Link, +h: Yes(G.apart(G.places_of(G.site_of(ts, ld, dr, grid))))) -> T.Le(Nat.add(fed(ld, z), spilt(dr, z)), 1n):
  +a = {cover(ts, z) : Nat}
  +b = {cover(G.extra_of(ld), z) : Nat}
  +c = {cover(G.drain_extra(dr), z) : Nat}
  +d = {cover(G.backs(G.leads_of(ld)), z) : Nat}
  +d2 = {cover(G.backs(G.grouped(G.leads_of(ld))), z) : Nat}
  +e = {cover(G.voids_of(dr), z) : Nat}
  +all = {G.places_of(G.site_of(ts, ld, dr, grid)) : +List<G.Tile>}
  %Equal.sym(Nat, fed(ld, z), Nat.add(b, d), fed_split(ld, z)) : T.Le(Nat.add(_, spilt(dr, z)), 1n)
  %Equal.sym(Nat, spilt(dr, z), Nat.add(c, e), spilt_split(dr, z)) : T.Le(Nat.add(Nat.add(b, d), _), 1n)
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.K{1n}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{4n}, T.V{3n}}}}}, T.V{6n}}, T.Claim{T.V{6n}, T.K{1n}}], [b, d, c, e, d2, a, cover(all, z)], (grouped_cov(G.leads_of(ld), z), (A.le_of_eq(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d2, e)))), cover(all, z), Equal.sym(Nat, cover(all, z), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d2, e)))), five_cov(ts, G.extra_of(ld), G.drain_extra(dr), G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr), z))), (one_there(all, at_x(z), at_y(z), h), Unit{}))), {==})

# Two inlets of different items don't share a place and a side.
def no_twins(+ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +ts: +List<G.Tile>, +grid: +List<Game.Link>, +k: Nat, +i: Nat, +j: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +d: No(Nat.is_eq(i, j)),
  +h: Yes(here(ins, i, x, y, from)), +m: Yes(here(ins, j, x, y, from)), +p: Yes(G.apart(G.places_of(G.site_of(ts, G.leads(ins, ts, k), G.drains(outs, ts), grid))))) -> Empty:
  +z = {spot(ts, x, y, from) : Game.Link}
  A.not_lt_zero(0n, T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{2n}, T.V{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [fed(G.leads(ins, ts, k), z), spilt(G.drains(outs, ts), z)], (two_fed(ins, ts, k, i, j, x, y, from, d, h, m), (lone(ts, G.leads(ins, ts, k), G.drains(outs, ts), grid, z, p), Unit{})), {==}))

# Nor do an inlet and the first outlet.
def no_loop(+ins: +List<G.Inlet>, +r: +List<P.Outlet>, +ts: +List<G.Tile>, +grid: +List<Game.Link>, +k: Nat, +i: Nat, +x: Nat, +y: Nat, +from: Game.Rot,
  +h: Yes(here(ins, i, x, y, from)), +p: Yes(G.apart(G.places_of(G.site_of(ts, G.leads(ins, ts, k), G.drains(P.Outlet{x, y, from} <> r, ts), grid))))) -> Empty:
  +z = {spot(ts, x, y, from) : Game.Link}
  A.not_lt_zero(0n, T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.K{1n}, T.V{1n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}], [fed(G.leads(ins, ts, k), z), spilt(G.drains(P.Outlet{x, y, from} <> r, ts), z)], (one_fed(ins, ts, k, i, x, y, from, h), (one_out(x, y, from, r, ts), (lone(ts, G.leads(ins, ts, k), G.drains(P.Outlet{x, y, from} <> r, ts), grid, z, p), Unit{}))), {==}))

# ---- The inlets a request needs ----

# An inlet for the item, on a block that carries, on the rim.
def Source(+ins: +List<G.Inlet>, +ts: +List<G.Tile>, +b: B.Bounds, +item: Nat) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Sigma<&2, &2, Game.Rot, f => Both(Yes(here(ins, item, x, y, f)), Both(Yes(has(2n, ts, x, y)), Yes(B.looks_out(b, x, y, f))))>>>

def source_later(+g: G.Inlet, +r: +List<G.Inlet>, +ts: +List<G.Tile>, +b: B.Bounds, +item: Nat, s: Source(r, ts, b, item)) -> Source(g <> r, ts, b, item):
  (+x, s1) = s
  (+y, s2) = s1
  (+f, s3) = s2
  (h, o) = s3
  (x, (y, (f, (or_in(fits(g, item, x, y, f), here(r, item, x, y, f), h), o))))

def rot_self(f: Game.Rot) -> Yes(P.same_rot(f, f)):
  match f:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def source_here(+x: Nat, +y: Nat, +f: Game.Rot, +i: Nat, +rate: R.Rate, +r: +List<G.Inlet>, +rec: G.Recipe, +ts: +List<G.Tile>, +b: B.Bounds, +item: Nat, +e: Yes(Nat.is_eq(i, item)),
  +h: Yes(L.inlet_at(G.find(ts, 0n, x, y), rec, b, x, y, f, i, rate))) -> Source(G.Inlet{x, y, f, i, rate} <> r, ts, b, item):
  +z = {in_port(G.find(ts, 0n, x, y), rec, b, x, y, f, i, rate, h) : Both(Yes(spot_isa(2n, G.find(ts, 0n, x, y))), Yes(B.looks_out(b, x, y, f)))}
  (x, (y, (f, (or_a(fits(G.Inlet{x, y, f, i, rate}, item, x, y, f), here(r, item, x, y, f),
      both(Nat.is_eq(i, item), Nat.is_eq(x, x) && (Nat.is_eq(y, y) && P.same_rot(f, f)), e, both(Nat.is_eq(x, x), Nat.is_eq(y, y) && P.same_rot(f, f), A.is_eq_refl(x), both(Nat.is_eq(y, y), P.same_rot(f, f), A.is_eq_refl(y), rot_self(f))))),
    (found(2n, ts, 0n, x, y, M.fst(Yes(spot_isa(2n, G.find(ts, 0n, x, y))), Yes(B.looks_out(b, x, y, f)), z)), M.snd(Yes(spot_isa(2n, G.find(ts, 0n, x, y))), Yes(B.looks_out(b, x, y, f)), z))))))

def source_go(c: Bool, +x: Nat, +y: Nat, +f: Game.Rot, +i: Nat, +rate: R.Rate, +r: +List<G.Inlet>, +rec: G.Recipe, +ts: +List<G.Tile>, +b: B.Bounds, +item: Nat, +e: {Nat.is_eq(i, item) == c : Bool},
  +h: Yes(L.inlet_at(G.find(ts, 0n, x, y), rec, b, x, y, f, i, rate)), n: Yes(Nat.is_lt(0n, R.num(P.counted(c, rate, L.total(r, item))))), later: Yes(Nat.is_lt(0n, R.num(L.total(r, item)))) -> Source(r, ts, b, item)) ->
    Source(G.Inlet{x, y, f, i, rate} <> r, ts, b, item):
  match c:
    case True{}:
      source_here(x, y, f, i, rate, r, rec, ts, b, item, e, h)
    case False{}:
      source_later(G.Inlet{x, y, f, i, rate}, r, ts, b, item, later(n))

def source(ins: +List<G.Inlet>, +rec: G.Recipe, +ts: +List<G.Tile>, +b: B.Bounds, +item: Nat, +ok: Yes(L.inlets_ok(ins, rec, ts, b)), +n: Yes(Nat.is_lt(0n, R.num(L.total(ins, item))))) -> Source(ins, ts, b, item):
  match ins:
    case Nil{}:
      Empty.absurd(Source(Nil{}, ts, b, item), M.clash(n))
    case Con{G.Inlet{+x, +y, +f, +i, +rate}, +r}:
      +a = {L.inlet_at(G.find(ts, 0n, x, y), rec, b, x, y, f, i, rate) : Bool}
      source_go(Nat.is_eq(i, item), x, y, f, i, rate, r, rec, ts, b, item, {==}, left(a, L.inlets_ok(r, rec, ts, b), ok), n, u => source(r, rec, ts, b, item, right(a, L.inlets_ok(r, rec, ts, b), ok), u))

# A total that is as much as something isn't nothing.
def some_total(u: R.Rate, t: R.Rate, +p: Yes(Nat.is_lt(0n, R.num(u))), +h: Yes(R.is_le(u, t))) -> Yes(Nat.is_lt(0n, R.num(t))):
  match u t:
    case R.Rate{+n, +a} R.Rate{0n, +b}:
      Empty.absurd(Yes(Nat.is_lt(0n, 0n)), A.not_lt_zero(0n, A.lt_le_trans(0n, Nat.mul(n, 1n+b), 0n, A.mul_pos(n, 1n+b, p, {==}), h)))
    case R.Rate{n, a} R.Rate{1n+m, b}:
      {==}

# ---- Together ----

# How a side lies: across (east, west) or not.
def across(f: Game.Rot) -> Bool:
  match f:
    case Game.East{}:
      True{}
    case Game.West{}:
      True{}
    case o:
      False{}

# In a corner two outer sides that lie the same way are one side.
def one_side(f: Game.Rot, g: Game.Rot, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +x: Nat, +y: Nat, +m: No(Nat.is_le(r, 1n+x) && Nat.is_le(x, l)), +n: No(Nat.is_le(t, 1n+y) && Nat.is_le(y, d)),
  +a: Yes(B.looks_out(B.Bounds{l, d, r, t}, x, y, f)), +b: Yes(B.looks_out(B.Bounds{l, d, r, t}, x, y, g)), +e: {across(f) == across(g) : Bool}) -> {f == g : Game.Rot}:
  match f g:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, A.true_false(e))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, yes_no(Nat.is_le(r, 1n+x) && Nat.is_le(x, l), both(Nat.is_le(r, 1n+x), Nat.is_le(x, l), a, b), m))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, A.true_false(e))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, A.false_true(e))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, A.false_true(e))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, yes_no(Nat.is_le(t, 1n+y) && Nat.is_le(y, d), both(Nat.is_le(t, 1n+y), Nat.is_le(y, d), a, b), n))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, yes_no(Nat.is_le(r, 1n+x) && Nat.is_le(x, l), both(Nat.is_le(r, 1n+x), Nat.is_le(x, l), b, a), m))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, A.true_false(e))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, A.true_false(e))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, yes_no(Nat.is_le(t, 1n+y) && Nat.is_le(y, d), both(Nat.is_le(t, 1n+y), Nat.is_le(y, d), b, a), n))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.South{}:
      {==}

def two_alike(a: Bool, b: Bool, c: Bool, f: {a == b : Bool} -> Empty, g: {a == c : Bool} -> Empty, h: {b == c : Bool} -> Empty) -> Empty:
  match a b c:
    case True{} True{} c:
      f({==})
    case True{} False{} True{}:
      g({==})
    case True{} False{} False{}:
      h({==})
    case False{} True{} True{}:
      h({==})
    case False{} True{} False{}:
      g({==})
    case False{} False{} c:
      f({==})

# A port of the print: in the box, not on the weaver, not on the node, on the rim.
def Gate(+b: B.Bounds, +kx: Nat, +ky: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot) -> Data:
  Both(Both(Yes(cell_in(b, x, y)), No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n))), Both(Off(gx, gy, x, y), Yes(B.looks_out(b, x, y, f))))

def Site(+b: B.Bounds, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat) -> Data:
  Both(Yes(cell_in(b, x, y)), No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n)))

def gate_site(+b: B.Bounds, +kx: Nat, +ky: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, z: Gate(b, kx, ky, gx, gy, x, y, f)) -> Site(b, kx, ky, x, y):
  M.fst(Site(b, kx, ky, x, y), Both(Off(gx, gy, x, y), Yes(B.looks_out(b, x, y, f))), z)

def gate_off(+b: B.Bounds, +kx: Nat, +ky: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, z: Gate(b, kx, ky, gx, gy, x, y, f)) -> Off(gx, gy, x, y):
  M.fst(Off(gx, gy, x, y), Yes(B.looks_out(b, x, y, f)), M.snd(Site(b, kx, ky, x, y), Both(Off(gx, gy, x, y), Yes(B.looks_out(b, x, y, f))), z))

def gate_out(+b: B.Bounds, +kx: Nat, +ky: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, z: Gate(b, kx, ky, gx, gy, x, y, f)) -> Yes(B.looks_out(b, x, y, f)):
  M.snd(Off(gx, gy, x, y), Yes(B.looks_out(b, x, y, f)), M.snd(Site(b, kx, ky, x, y), Both(Off(gx, gy, x, y), Yes(B.looks_out(b, x, y, f))), z))

def Twins(+x: Nat, +y: Nat, +f: Game.Rot, +p: Nat, +q: Nat, +g: Game.Rot) -> Type:
  {x == p : Nat} -> {y == q : Nat} -> {f == g : Game.Rot} -> Empty

# Three ports with different places or sides don't fit.
def no_three(b: B.Bounds, +kx: Nat, +ky: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +p: Nat, +q: Nat, +g: Game.Rot, +u: Nat, +v: Nat, +h: Game.Rot,
  +k: Yes(cell_in(b, kx, ky)), +k1: Yes(cell_in(b, 1n+kx, 1n+ky)), +small: Yes(Nat.is_lt(F.area_of(b), 8n)), +n: Site(b, kx, ky, gx, gy),
  +a: Gate(b, kx, ky, gx, gy, x, y, f), +c: Gate(b, kx, ky, gx, gy, p, q, g), +e: Gate(b, kx, ky, gx, gy, u, v, h),
  t: Twins(x, y, f, p, q, g), t2: Twins(x, y, f, u, v, h), t3: Twins(p, q, g, u, v, h)) -> Empty:
  match b:
    case B.Bounds{+l, +d, +r, +w}:
      +bb = {B.Bounds{l, d, r, w} : B.Bounds}
      +z = {port(l, d, r, w, kx, ky, gx, gy, x, y, p, q, k, k1, small, n, gate_site(bb, kx, ky, gx, gy, x, y, f, a), gate_site(bb, kx, ky, gx, gy, p, q, g, c), gate_off(bb, kx, ky, gx, gy, x, y, f, a), gate_off(bb, kx, ky, gx, gy, p, q, g, c)) : Port(l, d, r, w, x, y, p, q)}
      +z2 = {port(l, d, r, w, kx, ky, gx, gy, x, y, u, v, k, k1, small, n, gate_site(bb, kx, ky, gx, gy, x, y, f, a), gate_site(bb, kx, ky, gx, gy, u, v, h, e), gate_off(bb, kx, ky, gx, gy, x, y, f, a), gate_off(bb, kx, ky, gx, gy, u, v, h, e)) : Port(l, d, r, w, x, y, u, v)}
      +X = {Nat.is_le(r, 1n+x) && Nat.is_le(x, l) : Bool}
      +Y = {Nat.is_le(w, 1n+y) && Nat.is_le(y, d) : Bool}
      +same = {M.fst(Both({x == p : Nat}, {y == q : Nat}), Both(No(X), No(Y)), z) : Both({x == p : Nat}, {y == q : Nat})}
      +same2 = {M.fst(Both({x == u : Nat}, {y == v : Nat}), Both(No(X), No(Y)), z2) : Both({x == u : Nat}, {y == v : Nat})}
      +xp = {M.fst({x == p : Nat}, {y == q : Nat}, same) : {x == p : Nat}}
      +yq = {M.snd({x == p : Nat}, {y == q : Nat}, same) : {y == q : Nat}}
      +xu = {M.fst({x == u : Nat}, {y == v : Nat}, same2) : {x == u : Nat}}
      +yv = {M.snd({x == u : Nat}, {y == v : Nat}, same2) : {y == v : Nat}}
      +ends = {M.snd(Both({x == p : Nat}, {y == q : Nat}), Both(No(X), No(Y)), z) : Both(No(X), No(Y))}
      +m1 = {M.fst(No(X), No(Y), ends) : No(X)}
      +m2 = {M.snd(No(X), No(Y), ends) : No(Y)}
      +o1 = {gate_out(bb, kx, ky, gx, gy, x, y, f, a) : Yes(B.looks_out(bb, x, y, f))}
      +o2 = {(%Equal.sym(Nat, x, p, xp) : Yes(B.looks_out(bb, _, y, g)); %Equal.sym(Nat, y, q, yq) : Yes(B.looks_out(bb, p, _, g)); gate_out(bb, kx, ky, gx, gy, p, q, g, c)) : Yes(B.looks_out(bb, x, y, g))}
      +o3 = {(%Equal.sym(Nat, x, u, xu) : Yes(B.looks_out(bb, _, y, h)); %Equal.sym(Nat, y, v, yv) : Yes(B.looks_out(bb, u, _, h)); gate_out(bb, kx, ky, gx, gy, u, v, h, e)) : Yes(B.looks_out(bb, x, y, h))}
      two_alike(across(f), across(g), across(h),
        s => t(xp, yq, one_side(f, g, l, d, r, w, x, y, m1, m2, o1, o2, s)),
        s => t2(xu, yv, one_side(f, h, l, d, r, w, x, y, m1, m2, o1, o3, s)),
        s => t3(Equal.trans(Nat, p, x, u, Equal.sym(Nat, x, p, xp), xu), Equal.trans(Nat, q, y, v, Equal.sym(Nat, y, q, yq), yv), one_side(g, h, l, d, r, w, x, y, m1, m2, o2, o3, s)))

# ---- The print as it is placed ----

def has_moved(+j: Nat, ts: +List<G.Tile>, +x: Nat, +y: Nat, h: Yes(has(j, ts, x, y))) -> Yes(has(j, G.shift(ts), 4n+x, 4n+y)):
  match ts:
    case Nil{}:
      h
    case Con{G.Tile{+b, +a, +c, rot, item, to, links}, +r}:
      stand_go(kind(j, b), M.inside(x, a, G.size(b)) && M.inside(y, c, G.size(b)), has(j, r, x, y), M.inside(x, a, G.size(b)) && M.inside(y, c, G.size(b)), has(j, G.shift(r), 4n+x, 4n+y), h, e => e, e => has_moved(j, r, x, y, e))

def clear_front(xs: +List<G.Tile>, -ys: +List<G.Tile>, +t: G.Tile, +h: Yes(G.clear_of(List.append(&2, G.Tile, xs, ys), t))) -> Yes(G.clear_of(xs, t)):
  match xs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      both(Bool.not(G.overlap(t, q)), G.clear_of(r, t), left(Bool.not(G.overlap(t, q)), G.clear_of(List.append(&2, G.Tile, r, ys), t), h), clear_front(r, ys, t, right(Bool.not(G.overlap(t, q)), G.clear_of(List.append(&2, G.Tile, r, ys), t), h)))

def apart_front(xs: +List<G.Tile>, +ys: +List<G.Tile>, +h: Yes(G.apart(List.append(&2, G.Tile, xs, ys)))) -> Yes(G.apart(xs)):
  match xs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      both(G.clear_of(r, t), G.apart(r), clear_front(r, ys, t, left(G.clear_of(List.append(&2, G.Tile, r, ys), t), G.apart(List.append(&2, G.Tile, r, ys)), h)), apart_front(r, ys, right(G.clear_of(List.append(&2, G.Tile, r, ys), t), G.apart(List.append(&2, G.Tile, r, ys)), h)))

# Different kinds aren't at one place of a print whose blocks are apart.
def not_there(+i: Nat, +j: Nat, +ts: +List<G.Tile>, +x: Nat, +y: Nat, +h: Yes(G.apart(G.shift(ts))), +d: Yes(Nat.is_lt(i, j)), +d3: Yes(Nat.is_lt(j, 3n)), +a: Yes(has(i, ts, x, y)), +b: Yes(has(j, ts, x, y))) -> Empty:
  kinds(i, j, G.shift(ts), 4n+x, 4n+y, h, d, d3, has_moved(i, ts, x, y, a), has_moved(j, ts, x, y, b))

def site_at(+j: Nat, +ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, +h: Yes(G.apart(G.shift(ts))), +d: Yes(Nat.is_lt(0n, j)), +d3: Yes(Nat.is_lt(j, 3n)), +k: Yes(stands(ts, kx, ky)), +a: Yes(has(j, ts, x, y))) ->
    Site(L.bounds(ts), kx, ky, x, y):
  (in_box(j, ts, x, y, a), never(M.inside(x, kx, 2n) && M.inside(y, ky, 2n), i => not_there(0n, j, ts, x, y, h, d, d3, under(ts, kx, ky, x, y, k, i), a)))

def gate_at(+ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +h: Yes(G.apart(G.shift(ts))), +k: Yes(stands(ts, kx, ky)), +g: Yes(has(1n, ts, gx, gy)), +a: Yes(has(2n, ts, x, y)),
  o: Yes(B.looks_out(L.bounds(ts), x, y, f))) -> Gate(L.bounds(ts), kx, ky, gx, gy, x, y, f):
  (site_at(2n, ts, kx, ky, x, y, h, {==}, {==}, k, a), (never(Nat.is_eq(x, gx) && Nat.is_eq(y, gy), +e => not_there(1n, 2n, ts, x, y, h, {==}, {==},
    (%Equal.sym(Nat, x, gx, A.eq_of_is_eq(x, gx, left(Nat.is_eq(x, gx), Nat.is_eq(y, gy), e))) : Yes(has(1n, ts, _, y)); %Equal.sym(Nat, y, gy, A.eq_of_is_eq(y, gy, right(Nat.is_eq(x, gx), Nat.is_eq(y, gy), e))) : Yes(has(1n, ts, gx, _)); g), a)), o))

def corner_in(+x: Nat) -> Yes(M.inside(1n+x, x, 2n)):
  both(Nat.is_le(x, 1n+x), Nat.is_lt(1n+x, Nat.add(x, 2n)), A.le_succ(x), (%A.add_comm(2n, x) : Yes(Nat.is_lt(1n+x, _)); A.lt_succ(1n+x)))

def first_in(+x: Nat) -> Yes(M.inside(x, x, 2n)):
  both(Nat.is_le(x, x), Nat.is_lt(x, Nat.add(x, 2n)), A.le_refl(x), (%A.add_comm(2n, x) : Yes(Nat.is_lt(x, _)); A.lt_trans(x, 1n+x, 2n+x, A.lt_succ(x), A.lt_succ(1n+x))))

def here_as(+ins: +List<G.Inlet>, +i: Nat, +p: Nat, +q: Nat, +e: Game.Rot, +x: Nat, +y: Nat, +f: Game.Rot, a: {x == p : Nat}, b: {y == q : Nat}, c: {f == e : Game.Rot}, h: Yes(here(ins, i, p, q, e))) -> Yes(here(ins, i, x, y, f)):
  %Equal.sym(Nat, x, p, a) : Yes(here(ins, i, _, y, f))
  %Equal.sym(Nat, y, q, b) : Yes(here(ins, i, p, _, f))
  %Equal.sym(Game.Rot, f, e, c) : Yes(here(ins, i, p, q, _))
  h

# The site of a print, spelled out.
def plot(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) -> +List<G.Tile>:
  G.places_of(G.site_of(G.shift(ts), G.leads(ins, G.shift(ts), G.tlen(G.shift(ts))), G.drains(outs, G.shift(ts)), grid))

def apart_print(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +h: Yes(G.apart(plot(ts, ins, outs, grid)))) -> Yes(G.apart(G.shift(ts))):
  +ld = {G.leads(ins, G.shift(ts), G.tlen(G.shift(ts))) : G.Leads}
  +dr = {G.drains(outs, G.shift(ts)) : G.Drains}
  apart_front(G.shift(ts), List.append(&2, G.Tile, G.extra_of(ld), List.append(&2, G.Tile, G.drain_extra(dr), List.append(&2, G.Tile, G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr)))), h)

def crowded(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +u: Nat, +v: Nat, +dir: Game.Rot, +r: +List<P.Outlet>, +grid: +List<Game.Link>, +gx: Nat, +gy: Nat, fed: Fed(ts), lead: Source(ins, ts, L.bounds(ts), 0n), sand: Source(ins, ts, L.bounds(ts), 1n),
  +h: Yes(G.apart(plot(ts, ins, P.Outlet{u, v, dir} <> r, grid))), +g: Yes(has(1n, ts, gx, gy)), +o: Yes(has(2n, ts, u, v)), +lo: Yes(B.looks_out(L.bounds(ts), u, v, dir)), +small: Yes(Nat.is_lt(F.area_of(L.bounds(ts)), 8n))) -> Empty:
  (+kx, fed1) = fed
  (+ky, fed2) = fed1
  (pw, +k) = fed2
  (+x, a1) = lead
  (+y, a2) = a1
  (+f, a3) = a2
  (+p, b1) = sand
  (+q, b2) = b1
  (+e, b3) = b2
  +w1 = {a3 : Both(Yes(here(ins, 0n, x, y, f)), Both(Yes(has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f))))}
  +h1 = {M.fst(Yes(here(ins, 0n, x, y, f)), Both(Yes(has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f))), w1) : Yes(here(ins, 0n, x, y, f))}
  +v1 = {M.snd(Yes(here(ins, 0n, x, y, f)), Both(Yes(has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f))), w1) : Both(Yes(has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f)))}
  +c1 = {M.fst(Yes(has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f)), v1) : Yes(has(2n, ts, x, y))}
  +l1 = {M.snd(Yes(has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f)), v1) : Yes(B.looks_out(L.bounds(ts), x, y, f))}
  +w2 = {b3 : Both(Yes(here(ins, 1n, p, q, e)), Both(Yes(has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e))))}
  +h2 = {M.fst(Yes(here(ins, 1n, p, q, e)), Both(Yes(has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e))), w2) : Yes(here(ins, 1n, p, q, e))}
  +v2 = {M.snd(Yes(here(ins, 1n, p, q, e)), Both(Yes(has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e))), w2) : Both(Yes(has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e)))}
  +c2 = {M.fst(Yes(has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e)), v2) : Yes(has(2n, ts, p, q))}
  +l2 = {M.snd(Yes(has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e)), v2) : Yes(B.looks_out(L.bounds(ts), p, q, e))}
  +us = {P.Outlet{u, v, dir} <> r : +List<P.Outlet>}
  +n = {G.tlen(G.shift(ts)) : Nat}
  +ap = {apart_print(ts, ins, us, grid, h) : Yes(G.apart(G.shift(ts)))}
  no_three(L.bounds(ts), kx, ky, gx, gy, x, y, f, p, q, e, u, v, dir,
    in_box(0n, ts, kx, ky, under(ts, kx, ky, kx, ky, k, both(M.inside(kx, kx, 2n), M.inside(ky, ky, 2n), first_in(kx), first_in(ky)))),
    in_box(0n, ts, 1n+kx, 1n+ky, under(ts, kx, ky, 1n+kx, 1n+ky, k, both(M.inside(1n+kx, kx, 2n), M.inside(1n+ky, ky, 2n), corner_in(kx), corner_in(ky)))),
    small, site_at(1n, ts, kx, ky, gx, gy, ap, {==}, {==}, k, g),
    gate_at(ts, kx, ky, gx, gy, x, y, f, ap, k, g, c1, l1), gate_at(ts, kx, ky, gx, gy, p, q, e, ap, k, g, c2, l2), gate_at(ts, kx, ky, gx, gy, u, v, dir, ap, k, g, o, lo),
    i => j => m => no_twins(ins, us, G.shift(ts), grid, n, 0n, 1n, x, y, f, {==}, h1, here_as(ins, 1n, p, q, e, x, y, f, i, j, m, h2), h),
    i => j => m => no_loop(ins, r, G.shift(ts), grid, n, 0n, u, v, dir, here_as(ins, 0n, x, y, f, u, v, dir, Equal.sym(Nat, x, u, i), Equal.sym(Nat, y, v, j), Equal.sym(Game.Rot, f, dir, m), h1), h),
    i => j => m => no_loop(ins, r, G.shift(ts), grid, n, 1n, u, v, dir, here_as(ins, 1n, p, q, e, u, v, dir, Equal.sym(Nat, p, u, i), Equal.sym(Nat, q, v, j), Equal.sym(Game.Rot, e, dir, m), h2), h))

def ended(b: Bool, +n: Nat, e: {Nat.is_le(8n, n) == b : Bool}, f: Yes(Nat.is_lt(n, 8n)) -> Empty) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), f(A.lt_of_le_false(8n, n, e)))

def supply(+ins: +List<G.Inlet>, +ts: +List<G.Tile>, +q: L.Request, +item: Nat, +ok: Yes(L.inlets_ok(ins, L.recipe_of(q), ts, L.bounds(ts))), +p: Yes(Nat.is_lt(0n, R.num(L.use(q, item)))),
  +s: Yes(L.within(ins, item, S.nth_rate(L.budget_of(q), item)) && L.enough(ins, item, L.use(q, item)))) -> Source(ins, ts, L.bounds(ts), item):
  source(ins, L.recipe_of(q), ts, L.bounds(ts), item, ok,
    some_total(L.use(q, item), L.total(ins, item), p,
      left(R.is_le(L.use(q, item), L.total(ins, item)), B.minimal(L.inlets_of(ins, item), L.use(q, item)) && Nat.is_le(L.slack(ins, item), 1n),
        right(L.within(ins, item, S.nth_rate(L.budget_of(q), item)), L.enough(ins, item, L.use(q, item)), s))))

def used(+k: Nat, w: R.Rate, +h: Yes(Nat.is_lt(0n, R.num(w)))) -> Yes(Nat.is_lt(0n, R.num(L.times(R.Rate{1n+k, 0n}, w)))):
  match w:
    case R.Rate{n, p}:
      match n:
        case 0n:
          Empty.absurd(Yes(Nat.is_lt(0n, R.num(L.times(R.Rate{1n+k, 0n}, R.Rate{0n, p})))), M.clash(h))
        case 1n+m:
          {==}

def granted(g: Bool, u: Bool, +hu: Yes(u), h: Yes(g || Bool.not(u))) -> Yes(g):
  match g u:
    case True{} u:
      {==}
    case False{} True{}:
      h
    case False{} False{}:
      hu

def linked(gs: +List<Game.Link>, +ts: +List<G.Tile>, a: Yes(B.some_link(gs)), +n: Yes(L.all_nodes(gs, ts))) -> Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Yes(has(1n, ts, x, y))>>:
  match gs:
    case Nil{}:
      Empty.absurd(Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Yes(has(1n, ts, x, y))>>, M.clash(a))
    case Con{Game.Link{+x, +y}, +r}:
      (x, (y, found(1n, ts, 0n, x, y, node_isa(G.find(ts, 0n, x, y), left(B.is_some(G.is_node_spot(G.find(ts, 0n, x, y))), L.all_nodes(r, ts), n)))))

def powered(+ts: +List<G.Tile>, f: Fed(ts)) -> Yes(L.needs_power(ts)):
  (x, g) = f
  (y, h) = g
  (p, k) = h
  p

def final(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, outs: +List<P.Outlet>, +grid: +List<Game.Link>, so: Yes(B.some_outlet(outs)), node: Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Yes(has(1n, ts, x, y))>>, fed: Fed(ts),
  lead: Source(ins, ts, L.bounds(ts), 0n), sand: Source(ins, ts, L.bounds(ts), 1n), +ok: Yes(L.outlets_ok(outs, ts, L.bounds(ts))), +h: Yes(G.apart(plot(ts, ins, outs, grid))), small: Yes(Nat.is_lt(F.area_of(L.bounds(ts)), 8n))) -> Empty:
  match outs:
    case Nil{}:
      M.clash(so)
    case Con{P.Outlet{+u, +v, +dir}, +r}:
      (+gx, n1) = node
      (+gy, g) = n1
      +b = {L.bounds(ts) : B.Bounds}
      +s = {G.find(ts, 0n, u, v) : Maybe<&2, G.Spot>}
      +z = {out_port(s, b, u, v, dir, left(L.outlet_at(s, b, u, v, dir), L.outlets_ok(r, ts, b), ok)) : Both(Yes(spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)))}
      crowded(ts, ins, u, v, dir, r, grid, gx, gy, fed, lead, sand, h, g, found(2n, ts, 0n, u, v, M.fst(Yes(spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)), z)), M.snd(Yes(spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)), z), small)

# EVERY PRINT THAT MAKES PHASE FABRIC HAS 8 TILES OR MORE. d: a design that keeps
# the rules for one copy's share w of the phase fabric and any budget bs, w not
# zero. How well it keeps up plays no part. Small and large nodes are allowed.
law eight:
  for +d: G.Design
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Yes(Nat.is_lt(0n, R.num(w)))
  for +h: Yes(L.legal(d, L.Request{Rs.phase_fabric(), w, bs}))
  Yes(Nat.is_le(8n, F.area_of(L.bounds(G.tiles_of(d)))))

def eight(d, w, bs, want, h):
  match d:
    case G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}:
      +d1 = {G.Design{G.Layout{wide, high, ts}, ins, outs, grid} : G.Design}
      +rec = {Rs.phase_fabric() : G.Recipe}
      +q = {L.Request{Rs.phase_fabric(), w, bs} : L.Request}
      +b = {L.bounds(ts) : B.Bounds}
      +front = {left(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(3n, 0n, ins, q), h) : Yes(L.all_known(ts, rec) && G.placed(d1))}
      +rest = {right(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(3n, 0n, ins, q), h) : Yes(L.ports_ok(d1, q) && L.supplied_ok(3n, 0n, ins, q))}
      +sup = {right(L.ports_ok(d1, q), L.supplied_ok(3n, 0n, ins, q), rest) : Yes(L.supplied_ok(3n, 0n, ins, q))}
      +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
      +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
      +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
      +G2 = {L.inlets_ok(ins, rec, ts, b) && G3 : Bool}
      +G1 = {B.some_outlet(outs) && G2 : Bool}
      +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
      +p0 = {right(B.box_ok(b), G0, left(L.ports_ok(d1, q), L.supplied_ok(3n, 0n, ins, q), rest)) : Yes(G0)}
      +p1 = {right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
      +p2 = {right(B.some_outlet(outs), G2, p1) : Yes(G2)}
      +p3 = {right(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(G3)}
      +p4 = {right(L.outlets_ok(outs, ts, b), G4, p3) : Yes(G4)}
      +p5 = {right(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4) : Yes(G5)}
      +ok = {left(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(L.inlets_ok(ins, rec, ts, b))}
      +fed = {weaver_in(ts, left(L.all_known(ts, rec), G.placed(d1), front), left(Nat.is_lt(0n, L.makers(ts)), G1, p0)) : Fed(ts)}
      +one = {L.within(ins, 0n, S.nth_rate(bs, 0n)) && L.enough(ins, 0n, L.use(q, 0n)) : Bool}
      +two = {L.within(ins, 1n, S.nth_rate(bs, 1n)) && L.enough(ins, 1n, L.use(q, 1n)) : Bool}
      ended(Nat.is_le(8n, F.area_of(b)), F.area_of(b), {==}, small =>
        final(ts, ins, outs, grid, left(B.some_outlet(outs), G2, p1),
          linked(grid, ts, granted(B.some_link(grid), L.needs_power(ts), powered(ts, fed), left(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4)), right(P.distinct(grid), L.all_nodes(grid, ts), p5)),
          fed, supply(ins, ts, q, 0n, ok, used(9n, w, want), left(one, two && True{}, sup)), supply(ins, ts, q, 1n, ok, used(3n, w, want), left(two, True{}, right(one, two && True{}, sup))),
          left(L.outlets_ok(outs, ts, b), G4, p3), right(G.all_modelled(ts), G.apart(G.places_of(G.site(d1))), right(L.all_known(ts, rec), G.placed(d1), front)), small))
