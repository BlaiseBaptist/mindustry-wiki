import Base
import ../Inventory.bend as I
import ./Machine.bend as M
import ./Repeat.bend as Rep
import ./Arith.bend as A
import ./Calm.bend as C
import ./LinkCraft.bend as Craft

# How small a chain in one box can be.
#
# A box of w x h tiles, w and h at least 2 (a 2x2 crafter needs that). A tile is
# empty, or part of a final crafter, a pulverizer, a node, or a port block. A port
# is a side of a port block at the edge of the box; several ports may share a
# block, but not a side. In such a box a tile has at most two sides at the edge.
# So 2 * w * h >= 2 * (crafter tiles + pulverizers + node tiles) + ports.
#
# The node counts with the tiles it has: 1 for a small one, 4 for a large one. So
# the limits hold for both.

type Tile is Data:
  Space{}
  Final{}
  Crush{}
  Node{}
  Port{sides: Nat}

# The sides of the place x of n (in one direction) that are at the edge.
def rims(+x: Nat, n: Nat) -> Nat:
  Nat.add(M.ones(Nat.is_eq(x, 0n)), M.ones(Nat.is_eq(1n+x, n)))

def Fits(x: Nat, y: Nat, w: Nat, h: Nat, t: Tile) -> Data:
  match t:
    case Port{s}:
      I.covers(s, Nat.add(rims(x, w), rims(y, h)))
    case _:
      Unit

# A row from place x on, and rows from place y on; left counts what is to come.
def Row(left: Nat, +x: Nat, +y: Nat, +w: Nat, +h: Nat, ts: +List<Tile>) -> Data:
  match left ts:
    case 0n Nil{}:
      Unit
    case 1n+l Con{t, r}:
      M.Both(Fits(x, y, w, h, t), Row(l, 1n+x, y, w, h, r))
    case _ _:
      Empty

def Rows(left: Nat, +y: Nat, +w: Nat, +h: Nat, rs: +List<+List<Tile>>) -> Data:
  match left rs:
    case 0n Nil{}:
      Unit
    case 1n+l Con{t, r}:
      M.Both(Row(w, 0n, y, w, h, t), Rows(l, 1n+y, w, h, r))
    case _ _:
      Empty

# Twice the tiles of crafters and nodes, and the ports.
def weight(t: Tile) -> Nat:
  match t:
    case Space{}:
      0n
    case Final{}:
      2n
    case Crush{}:
      2n
    case Node{}:
      2n
    case Port{s}:
      s

def row_weight(ts: +List<Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(weight(t), row_weight(r))

def rows_weight(rs: +List<+List<Tile>>) -> Nat:
  match rs:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(row_weight(t), rows_weight(r))

def ones_most(b: Bool) -> I.covers(M.ones(b), 1n):
  match b:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

def last_most(a: Nat) -> I.covers(M.ones(Nat.is_eq(a, 0n)), 1n):
  match a:
    case 0n:
      Unit{}
    case 1n+b:
      Unit{}

def rims_most(x: Nat, n: Nat) -> I.covers(rims(x, 2n+n), 1n):
  match x n:
    case 0n n:
      Unit{}
    case 1n+a 0n:
      last_most(a)
    case 1n+a 1n+m:
      ones_most(Nat.is_eq(a, 1n+m))

def tile_most(+x: Nat, +y: Nat, +w: Nat, +h: Nat, t: Tile, f: Fits(x, y, 2n+w, 2n+h, t)) -> I.covers(weight(t), 2n):
  match t:
    case Space{}:
      Unit{}
    case Final{}:
      Unit{}
    case Crush{}:
      Unit{}
    case Node{}:
      Unit{}
    case Port{+s}:
      Rep.le_trans(s, Nat.add(rims(x, 2n+w), rims(y, 2n+h)), 2n, f, I.combine(rims(x, 2n+w), 1n, rims(y, 2n+h), 1n, rims_most(x, w), rims_most(y, h)))

def row_most(left: Nat, +x: Nat, +y: Nat, +w: Nat, +h: Nat, ts: +List<Tile>, f: Row(left, x, y, 2n+w, 2n+h, ts)) -> I.covers(row_weight(ts), Nat.mul(left, 2n)):
  match left ts:
    case 0n Nil{}:
      Unit{}
    case 0n Con{t, r}:
      match f:
    case 1n+l Nil{}:
      match f:
    case 1n++l Con{+t, +r}:
      (a, b) = f
      I.combine(weight(t), 2n, row_weight(r), Nat.mul(l, 2n), tile_most(x, y, w, h, t, a), row_most(l, 1n+x, y, w, h, r, b))

def rows_most(left: Nat, +y: Nat, +w: Nat, +h: Nat, rs: +List<+List<Tile>>, f: Rows(left, y, 2n+w, 2n+h, rs)) -> I.covers(rows_weight(rs), Nat.mul(left, Nat.mul(2n+w, 2n))):
  match left rs:
    case 0n Nil{}:
      Unit{}
    case 0n Con{t, r}:
      match f:
    case 1n+l Nil{}:
      match f:
    case 1n++l Con{+t, +r}:
      (a, b) = f
      I.combine(row_weight(t), Nat.mul(2n+w, 2n), rows_weight(r), Nat.mul(l, Nat.mul(2n+w, 2n)), row_most(2n+w, 0n, y, w, h, t, a), rows_most(l, 1n+y, w, h, r, b))

# ---- Counting a chain ----

def is_final(t: Tile) -> Nat:
  match t:
    case Final{}:
      1n
    case _:
      0n

def is_crush(t: Tile) -> Nat:
  match t:
    case Crush{}:
      1n
    case _:
      0n

def is_node(t: Tile) -> Nat:
  match t:
    case Node{}:
      1n
    case _:
      0n

def sides_of(t: Tile) -> Nat:
  match t:
    case Port{s}:
      s
    case _:
      0n

def row_sum(~f: Tile -> Nat, ts: +List<Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(f(t), row_sum(~f, r))

def sum(~f: Tile -> Nat, rs: +List<+List<Tile>>) -> Nat:
  match rs:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(row_sum(~f, t), sum(~f, r))

def parts(+a: Nat, +b: Nat, +c: Nat, +s: Nat) -> Nat:
  Nat.add(Nat.mul(2n, Nat.add(a, Nat.add(b, c))), s)

def join_parts(+a: Nat, +b: Nat, +c: Nat, +s: Nat, +a2: Nat, +b2: Nat, +c2: Nat, +s2: Nat, +x: Nat, +y: Nat, h: I.covers(parts(a, b, c, s), x), k: I.covers(parts(a2, b2, c2, s2), y)) ->
    I.covers(parts(Nat.add(a, a2), Nat.add(b, b2), Nat.add(c, c2), Nat.add(s, s2)), Nat.add(x, y)):
  C.lin1([a, b, c, s, a2, b2, c2, s2, x, y],
    C.P{C.P{C.T{2n, C.P{C.V{0n}, C.P{C.V{1n}, C.V{2n}}}}, C.V{3n}}, C.P{C.T{2n, C.P{C.V{4n}, C.P{C.V{5n}, C.V{6n}}}}, C.V{7n}}}, C.P{C.V{8n}, C.V{9n}},
    C.P{C.T{2n, C.P{C.P{C.V{0n}, C.V{4n}}, C.P{C.P{C.V{1n}, C.V{5n}}, C.P{C.V{2n}, C.V{6n}}}}}, C.P{C.V{3n}, C.V{7n}}}, C.P{C.V{8n}, C.V{9n}}, {==},
    I.combine(parts(a, b, c, s), x, parts(a2, b2, c2, s2), y, h, k))

def tile_parts(t: Tile) -> I.covers(parts(is_final(t), is_crush(t), is_node(t), sides_of(t)), weight(t)):
  match t:
    case Space{}:
      Unit{}
    case Final{}:
      Unit{}
    case Crush{}:
      Unit{}
    case Node{}:
      Unit{}
    case Port{+s}:
      Rep.le_refl(s)

def row_parts(ts: +List<Tile>) -> I.covers(parts(row_sum(~is_final, ts), row_sum(~is_crush, ts), row_sum(~is_node, ts), row_sum(~sides_of, ts)), row_weight(ts)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+t, +r}:
      join_parts(is_final(t), is_crush(t), is_node(t), sides_of(t), row_sum(~is_final, r), row_sum(~is_crush, r), row_sum(~is_node, r), row_sum(~sides_of, r),
        weight(t), row_weight(r), tile_parts(t), row_parts(r))

def all_parts(rs: +List<+List<Tile>>) -> I.covers(parts(sum(~is_final, rs), sum(~is_crush, rs), sum(~is_node, rs), sum(~sides_of, rs)), rows_weight(rs)):
  match rs:
    case Nil{}:
      Unit{}
    case Con{+t, +r}:
      join_parts(row_sum(~is_final, t), row_sum(~is_crush, t), row_sum(~is_node, t), row_sum(~sides_of, t), sum(~is_final, r), sum(~is_crush, r), sum(~is_node, r), sum(~sides_of, r),
        row_weight(t), rows_weight(r), row_parts(t), all_parts(r))

# A box with at least f crafter tiles, p pulverizers, a node and s ports.
def Holds(+f: Nat, +p: Nat, +s: Nat, +rs: +List<+List<Tile>>) -> Data:
  M.Both(I.covers(f, sum(~is_final, rs)), M.Both(I.covers(p, sum(~is_crush, rs)), M.Both(I.covers(1n, sum(~is_node, rs)), I.covers(s, sum(~sides_of, rs)))))

def parts_up(+f: Nat, +p: Nat, +s: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, h: M.Both(I.covers(f, a), M.Both(I.covers(p, b), M.Both(I.covers(1n, c), I.covers(s, d))))) ->
    I.covers(parts(f, p, 1n, s), parts(a, b, c, d)):
  (h1, k1) = h
  (h2, k2) = k1
  (h3, h4) = k2
  I.combine(Nat.mul(2n, Nat.add(f, Nat.add(p, 1n))), Nat.mul(2n, Nat.add(a, Nat.add(b, c))), s, d,
    C.scale(2n, Nat.add(f, Nat.add(p, 1n)), Nat.add(a, Nat.add(b, c)), I.combine(f, a, Nat.add(p, 1n), Nat.add(b, c), h1, I.combine(p, b, 1n, c, h2, h3))), h4)

def floor(+f: Nat, +p: Nat, +s: Nat, +w: Nat, +h: Nat, +rs: +List<+List<Tile>>, box: Rows(2n+h, 0n, 2n+w, 2n+h, rs), has: Holds(f, p, s, rs)) ->
    I.covers(parts(f, p, 1n, s), Nat.mul(2n+h, Nat.mul(2n+w, 2n))):
  Rep.le_trans(parts(f, p, 1n, s), rows_weight(rs), Nat.mul(2n+h, Nat.mul(2n+w, 2n)),
    Rep.le_trans(parts(f, p, 1n, s), parts(sum(~is_final, rs), sum(~is_crush, rs), sum(~is_node, rs), sum(~sides_of, rs)), rows_weight(rs),
      parts_up(f, p, s, sum(~is_final, rs), sum(~is_crush, rs), sum(~is_node, rs), sum(~sides_of, rs), has), all_parts(rs)),
    rows_most(2n+h, 0n, w, h, rs, box))

# ---- The three chains ----

def halve(+a: Nat, +w: Nat, +h: Nat, x: I.covers(a, Nat.mul(h, Nat.mul(w, 2n)))) -> I.covers(a, Nat.mul(2n, Nat.mul(h, w))):
  %A.mul_comm(Nat.mul(h, w), 2n) : I.covers(a, _)
  %Equal.sym(Nat, Nat.mul(Nat.mul(h, w), 2n), Nat.mul(h, Nat.mul(w, 2n)), A.mul_assoc(h, w, 2n)) : I.covers(a, _)
  x

# 2 a + 1 <= 2 x gives a + 1 <= x.
def half_by(+a: Nat, +x: Nat, h: I.covers(1n+Nat.mul(2n, a), Nat.mul(2n, x)), w: I.covers(1n+a, x) | I.covers(1n+x, 1n+a)) -> I.covers(1n+a, x):
  match w:
    case Inl{o}:
      o
    case Inr{o}:
      Empty.absurd(I.covers(1n+a, x), Craft.over_self(Nat.mul(2n, a), Rep.le_trans(1n+Nat.mul(2n, a), Nat.mul(2n, x), Nat.mul(2n, a), h, C.scale(2n, x, a, o))))

def half_up(+a: Nat, +x: Nat, h: I.covers(1n+Nat.mul(2n, a), Nat.mul(2n, x))) -> I.covers(1n+a, x):
  half_by(a, x, h, Craft.side(1n+a, x))

# Silicon (2 smelter-fed sand mills) or metaglass above 1.5 a second: 4 crafter
# tiles, 2 pulverizers, and ports for scrap, the other raw item and the product.
def nine(+w: Nat, +h: Nat, +rs: +List<+List<Tile>>, box: Rows(2n+h, 0n, 2n+w, 2n+h, rs), has: Holds(4n, 2n, 3n, rs)) -> I.covers(9n, Nat.mul(2n+h, 2n+w)):
  half_up(8n, Nat.mul(2n+h, 2n+w), halve(17n, 2n+w, 2n+h, floor(4n, 2n, 3n, w, h, rs, box, has)))

# Metaglass up to 1.5 a second: one pulverizer.
def eight(+w: Nat, +h: Nat, +rs: +List<+List<Tile>>, box: Rows(2n+h, 0n, 2n+w, 2n+h, rs), has: Holds(4n, 1n, 3n, rs)) -> I.covers(8n, Nat.mul(2n+h, 2n+w)):
  half_up(7n, Nat.mul(2n+h, 2n+w), halve(15n, 2n+w, 2n+h, floor(4n, 1n, 3n, w, h, rs, box, has)))

# Pyratite up to 0.75 a second: one pulverizer, ports for scrap, coal, lead, pyratite.
def eight_more(+w: Nat, +h: Nat, +rs: +List<+List<Tile>>, box: Rows(2n+h, 0n, 2n+w, 2n+h, rs), has: Holds(4n, 1n, 4n, rs)) -> I.covers(8n, Nat.mul(2n+h, 2n+w)):
  half_up(7n, Nat.mul(2n+h, 2n+w), Rep.le_trans(15n, 16n, Nat.mul(2n, Nat.mul(2n+h, 2n+w)), C.lin([0n], C.K{15n}, C.K{16n}, {==}),
    halve(16n, 2n+w, 2n+h, floor(4n, 1n, 4n, w, h, rs, box, has))))
