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

# No print that makes metaglass has fewer than 8 tiles. This follows from the
# rules a print must keep (GenLaw.legal) alone: it holds a kiln (2x2), a power
# node of its own (small or large) and an inlet for lead, one for sand and an
# outlet. In a box of fewer than 8 tiles that holds a kiln, one tile is left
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

# ---- The kiln ----

# A kiln stands at kx, ky and covers 2x2 tiles.
def Kiln(+ts: +List<G.Tile>, +kx: Nat, +ky: Nat) -> Type:
  @+x:Nat -> @+y:Nat -> Yes(M.inside(x, kx, 2n) && M.inside(y, ky, 2n)) -> Yes(has(0n, ts, x, y))

def kiln_pick(a: Bool, +n: Nat, c: Bool, d: Bool, e: Bool, +h: Yes((a && (Nat.is_eq(n, 2n) && (c && (Bool.not(Bool.xor(d, True{})) && e)))) || False{})) -> Both({n == 2n : Nat}, Yes(d)):
  match a c d:
    case True{} True{} True{}:
      (A.eq_of_is_eq(n, 2n, left(Nat.is_eq(n, 2n), e, or_out(Nat.is_eq(n, 2n) && e, h))), {==})
    case True{} True{} False{}:
      Empty.absurd(Both({n == 2n : Nat}, Yes(False{})), M.clash(right(Nat.is_eq(n, 2n), False{}, or_out(Nat.is_eq(n, 2n) && False{}, h))))
    case True{} False{} d:
      Empty.absurd(Both({n == 2n : Nat}, Yes(d)), M.clash(right(Nat.is_eq(n, 2n), False{}, or_out(Nat.is_eq(n, 2n) && False{}, h))))
    case False{} c d:
      Empty.absurd(Both({n == 2n : Nat}, Yes(d)), M.clash(h))

def kiln_size(k: G.Maker, h: Yes(L.one_of([Rs.kiln()], k))) -> Both({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k))):
  match k:
    case G.Maker{a0, +a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      kiln_pick(Nat.is_eq(a0, 4n), a1, Nat.is_eq(a2, 120n), a3, Nat.is_eq(a4, 30n) && (U32.is_eq(a5, 17895698) && (U32.is_eq(a6, 536870912) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [1n, 0n, 1n]) && (Nat.is_eq(a10, 1n) && Nat.is_eq(a11, 1n))))))), h)

# A kiln in the print, and that something needs power.
def Fed(+ts: +List<G.Tile>) -> Type:
  Sigma<&2, &1, Nat, x => Sigma<&2, &1, Nat, y => Yes(L.needs_power(ts)) & Kiln(ts, x, y)>>

def kiln_later(t: G.Tile, +r: +List<G.Tile>, f: Fed(r)) -> Fed(t <> r):
  match t:
    case G.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      (+kx, more) = f
      (+ky, rest) = more
      (pw, k) = rest
      (kx, (ky, (or_in(G.uses_power(b), L.needs_power(r), pw), px => py => e => or_in(isa(0n, G.Tile{b, x, y, rot, item, to, links}) && G.covers(G.Tile{b, x, y, rot, item, to, links}, px, py), has(0n, r, px, py), k(px, py, e)))))

def kiln_here(+k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, z: Both({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k)))) ->
    Fed(G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r):
  (+s, pw) = z
  (x, (y, (or_a(G.power_of(k), L.needs_power(r), pw),
    px => py => e => or_a(M.inside(px, x, G.maker_size(k)) && M.inside(py, y, G.maker_size(k)), has(0n, r, px, py),
      %Equal.sym(Nat, G.maker_size(k), 2n, s) : Yes(M.inside(px, x, _) && M.inside(py, y, _))
      e))))

# A legal print holds a kiln.
def kiln_in(ts: +List<G.Tile>, +kn: Yes(L.all_known(ts, Rs.metaglass())), +some: Yes(Nat.is_lt(0n, L.makers(ts)))) -> Fed(ts):
  match ts:
    case Nil{}:
      Empty.absurd(Fed(Nil{}), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_here(k, x, y, rot, item, to, links, r, kiln_size(k, left(L.one_of([Rs.kiln()], k), L.set_ok(item, Rs.metaglass()), left(L.one_of([Rs.kiln()], k) && L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn))))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Node{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Large{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Armored{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Junction{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Phase{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Router{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Driver{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      kiln_later(G.Tile{G.Void{}, x, y, rot, item, to, links}, r, kiln_in(r, right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))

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

def eq_yes(a: Nat, b: Nat, +e: {a == b : Nat}) -> Yes(Nat.is_eq(a, b)):
  %e : Yes(Nat.is_eq(a, _))
  A.is_eq_refl(a)

# In a box w wide and h high: x, y is in it, free of the kiln at kx, ky.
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

# x, y lies in the box l, d, r, t and not on the kiln at kx, ky.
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

# In a box of fewer than 8 tiles with a kiln and a node at gx, gy, all other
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
