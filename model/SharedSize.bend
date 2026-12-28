import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorTight.bend as F
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate

# The least area of a working print with 1 to 5 smelters, when one block may be
# several ports. PortFacts.floor_shared leaves a handful of areas open. Here the
# kernel goes through every way to stand the smelters in every box of those
# areas (`boxes`), and `sound` proves that this covers every legal design.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Drawings: smelters and one node in a box ----

# Column i and row j of a box, both from 1. For a smelter: its lower left cell.
type Cell is Data:
  Cell{i: Nat, j: Nat}

def same(a: Cell, b: Cell) -> Bool:
  match a b:
    case Cell{i, j} Cell{p, q}:
      Nat.is_eq(i, p) && Nat.is_eq(j, q)

# The smelter at s covers c.
def under(s: Cell, c: Cell) -> Bool:
  match s c:
    case Cell{i, j} Cell{p, q}:
      M.inside(p, i, 2n) && M.inside(q, j, 2n)

def taken(ss: +List<Cell>, +c: Cell) -> Bool:
  match ss:
    case Nil{}:
      False{}
    case Con{s, r}:
      under(s, c) || taken(r, c)

def has(cs: +List<Cell>, +c: Cell) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case Con{b, r}:
      same(b, c) || has(r, c)

def len(cs: +List<Cell>) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{c, r}:
      1n+len(r)

def in_box(+w: Nat, +h: Nat, c: Cell) -> Bool:
  match c:
    case Cell{+i, +j}:
      (Nat.is_lt(0n, i) && Nat.is_le(i, w)) && (Nat.is_lt(0n, j) && Nat.is_le(j, h))

# A cell of the box that is no smelter's and not the node v.
def free(+w: Nat, +h: Nat, +ss: +List<Cell>, +v: Cell, +c: Cell) -> Bool:
  in_box(w, h, c) && (Bool.not(taken(ss, c)) && Bool.not(same(v, c)))

def keep(yes: Bool, c: Cell, r: +List<Cell>) -> +List<Cell>:
  match yes:
    case True{}:
      c <> r
    case False{}:
      r

def frees(cs: +List<Cell>, +w: Nat, +h: Nat, +ss: +List<Cell>, +v: Cell) -> +List<Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      keep(free(w, h, ss, v, c), c, frees(r, w, h, ss, v))

# The eight cells a smelter touches, and the four a cell touches.
def ring(s: Cell) -> +List<Cell>:
  match s:
    case Cell{+i, +j}:
      [Cell{A.pred(i), j}, Cell{A.pred(i), 1n+j}, Cell{2n+i, j}, Cell{2n+i, 1n+j},
        Cell{i, A.pred(j)}, Cell{1n+i, A.pred(j)}, Cell{i, 2n+j}, Cell{1n+i, 2n+j}]

def around(c: Cell) -> +List<Cell>:
  match c:
    case Cell{+i, +j}:
      [Cell{A.pred(i), j}, Cell{1n+i, j}, Cell{i, A.pred(j)}, Cell{i, 1n+j}]

def some(cs: +List<Cell>) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case Con{c, r}:
      True{}

# fs: the free cells a smelter touches. There is one, and if there is only one
# it touches another free cell or is in full.
def settled(fs: +List<Cell>, +w: Nat, +h: Nat, +ss: +List<Cell>, +v: Cell, +full: +List<Cell>) -> Bool:
  match fs:
    case Nil{}:
      False{}
    case Con{+c, Nil{}}:
      some(frees(around(c), w, h, ss, v)) || has(full, c)
    case Con{c, Con{d, r}}:
      True{}

def all_settled(qs: +List<Cell>, +w: Nat, +h: Nat, +ss: +List<Cell>, +v: Cell, +full: +List<Cell>) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{s, r}:
      settled(frees(ring(s), w, h, ss, v), w, h, ss, v, full) && all_settled(r, w, h, ss, v, full)

def on_rim(+w: Nat, +h: Nat, c: Cell) -> Bool:
  match c:
    case Cell{+i, +j}:
      (Nat.is_eq(i, 1n) || Nat.is_eq(i, w)) || (Nat.is_eq(j, 1n) || Nat.is_eq(j, h))

def rims(cs: +List<Cell>, +w: Nat, +h: Nat, +ss: +List<Cell>, +v: Cell) -> +List<Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      keep(free(w, h, ss, v, c) && on_rim(w, h, c), c, rims(r, w, h, ss, v))

def row(i: Nat, +j: Nat, rest: +List<Cell>) -> +List<Cell>:
  match i:
    case 0n:
      rest
    case 1n++p:
      Cell{1n+p, j} <> row(p, j, rest)

def cells(+w: Nat, h: Nat) -> +List<Cell>:
  match h:
    case 0n:
      Nil{}
    case 1n++p:
      row(w, 1n+p, cells(w, p))

# ---- Every way to stand k smelters ----

# flow: also ask that each smelter is settled. Two free cells on the rim are always asked.
def good(flow: Bool, +w: Nat, +h: Nat, +ss: +List<Cell>, +v: Cell) -> Bool:
  Nat.is_le(2n, len(rims(cells(w, h), w, h, ss, v))) && (Bool.not(flow) || all_settled(ss, w, h, ss, v, Nil{}))

def none_good(vs: +List<Cell>, +flow: Bool, +w: Nat, +h: Nat, +ss: +List<Cell>) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      (taken(ss, v) || Bool.not(good(flow, w, h, ss, v))) && none_good(r, flow, w, h, ss)

# Two smelters that would overlap.
def crossing(a: Cell, b: Cell) -> Bool:
  match a b:
    case Cell{+i, +j} Cell{+p, +q}:
      (Nat.is_lt(i, Nat.add(p, 2n)) && Nat.is_lt(p, Nat.add(i, 2n))) && (Nat.is_lt(j, Nat.add(q, 2n)) && Nat.is_lt(q, Nat.add(j, 2n)))

def crosses(ss: +List<Cell>, +c: Cell) -> Bool:
  match ss:
    case Nil{}:
      False{}
    case Con{+s, r}:
      (crossing(s, c) && Bool.not(same(s, c))) || crosses(r, c)

type Drawing is Data:
  Drawing{smelters: +List<Cell>}

def same_cells(a: +List<Cell>, b: +List<Cell>) -> Bool:
  match a b:
    case Nil{} Nil{}:
      True{}
    case Con{c, r} Con{d, s}:
      same(c, d) && same_cells(r, s)
    case _ _:
      False{}

def listed(ds: +List<Drawing>, +ss: +List<Cell>) -> Bool:
  match ds:
    case Nil{}:
      False{}
    case Con{Drawing{cs}, r}:
      same_cells(cs, ss) || listed(r, ss)

# cs: where smelters may still go. acc: those that stand. spare: drawings let through.
def scan(cs: +List<Cell>, +k: Nat, +flow: Bool, +w: Nat, +h: Nat, +spare: +List<Drawing>, +acc: +List<Cell>) -> Bool:
  match cs:
    case Nil{}:
      Bool.not(Nat.is_le(k, len(acc))) || (none_good(cells(w, h), flow, w, h, acc) || listed(spare, acc))
    case Con{+c, +r}:
      Bool.not(Nat.is_le(k, Nat.add(1n+len(r), len(acc)))) ||
        (scan(r, k, flow, w, h, spare, acc) && (crosses(acc, c) || scan(r, k, flow, w, h, spare, c <> acc)))

def boxes(bs: +List<Cell>, +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<Drawing>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{Cell{+w, +h}, r}:
      (Bool.not(B.has_nat(areas, Nat.mul(w, h))) || scan(cells(A.pred(w), A.pred(h)), k, flow, w, h, spare, Nil{})) &&
        boxes(r, areas, k, flow, spare)

# In the boxes of these areas (up to top x top) k smelters, a node and two ports
# only fit as in the spare drawings.
def Clean(+top: Nat, +k: Nat, +flow: Bool, +areas: +List<Nat>, +spare: +List<Drawing>) -> Data:
  Yes(boxes(cells(top, top), areas, k, flow, spare))

# ---- From the tiles to a drawing ----

def either(a: Bool, b: Bool, -r: Type, y: Yes(a || b), f: Yes(a) -> r, g: Yes(b) -> r) -> r:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(y)

# us: the tiles on the site. The cell i, j of the box lies at p + i, q + j.

def corner(t: B.Tile, +p: Nat, +q: Nat, c: Cell) -> Bool:
  match t c:
    case B.Tile{b, x, y, r, s, o, ls} Cell{i, j}:
      PF.smelts(b) && (Nat.is_eq(x, Nat.add(p, i)) && Nat.is_eq(y, Nat.add(q, j)))

# A smelter has its lower left cell at c.
def corner_at(us: +List<B.Tile>, +p: Nat, +q: Nat, +c: Cell) -> Bool:
  match us:
    case Nil{}:
      False{}
    case Con{t, r}:
      corner(t, p, q, c) || corner_at(r, p, q, c)

def gather(cs: +List<Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<Cell>) -> +List<Cell>:
  match cs:
    case Nil{}:
      acc
    case Con{+c, +r}:
      gather(r, us, p, q, keep(corner_at(us, p, q, c), c, acc))

# node: a node, else a smelter.
def is_k(node: Bool, t: B.Tile) -> Bool:
  match node:
    case True{}:
      PF.nd(t)
    case False{}:
      PF.sm(t)

def on_k(us: +List<B.Tile>, +node: Bool, +x: Nat, +y: Nat) -> Bool:
  match us:
    case Nil{}:
      False{}
    case Con{+t, r}:
      (is_k(node, t) && B.covers(t, x, y)) || on_k(r, node, x, y)

def off_k(us: +List<B.Tile>, +node: Bool, +x: Nat, +y: Nat) -> Bool:
  match us:
    case Nil{}:
      False{}
    case Con{+t, r}:
      (Bool.not(is_k(node, t)) && B.covers(t, x, y)) || off_k(r, node, x, y)

def split_bit(k: Bool, +a: Bool) -> {Nat.add(PF.bit(k && a), PF.bit(Bool.not(k) && a)) == PF.bit(a) : Nat}:
  match k:
    case True{}:
      A.add_zero(PF.bit(a))
    case False{}:
      {==}

def split_cover(us: +List<B.Tile>, +node: Bool, +x: Nat, +y: Nat) ->
    Yes(Nat.is_le(Nat.add(PF.bit(on_k(us, node, x, y)), PF.bit(off_k(us, node, x, y))), PF.cover(us, x, y))):
  match us:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +a = {is_k(node, t) && B.covers(t, x, y) : Bool}
      +b = {Bool.not(is_k(node, t)) && B.covers(t, x, y) : Bool}
      +c = {on_k(r, node, x, y) : Bool}
      +d = {off_k(r, node, x, y) : Bool}
      A.le_trans(Nat.add(PF.bit(a || c), PF.bit(b || d)), Nat.add(Nat.add(PF.bit(a), PF.bit(c)), Nat.add(PF.bit(b), PF.bit(d))), PF.cover(t <> r, x, y),
        A.add_le_add(PF.bit(a || c), Nat.add(PF.bit(a), PF.bit(c)), PF.bit(b || d), Nat.add(PF.bit(b), PF.bit(d)), PF.bit_or(a, c), PF.bit_or(b, d)),
        (%Pl.swap4(PF.bit(a), PF.bit(b), PF.bit(c), PF.bit(d)) : {Nat.is_le(_, PF.cover(t <> r, x, y)) == True{} : Bool}
         %Equal.sym(Nat, Nat.add(PF.bit(a), PF.bit(b)), PF.bit(B.covers(t, x, y)), split_bit(is_k(node, t), B.covers(t, x, y))) :
           {Nat.is_le(Nat.add(_, Nat.add(PF.bit(c), PF.bit(d))), PF.cover(t <> r, x, y)) == True{} : Bool}
         A.add_le_add_l(PF.bit(B.covers(t, x, y)), Nat.add(PF.bit(c), PF.bit(d)), PF.cover(r, x, y), split_cover(r, node, x, y))))

# No tile lies under two kinds of block.
def one_kind(+us: +List<B.Tile>, +node: Bool, +x: Nat, +y: Nat, +a: Yes(B.apart(us)), +n: Yes(on_k(us, node, x, y)), +f: Yes(off_k(us, node, x, y))) -> Empty:
  +c = {PF.cover(us, x, y) : Nat}
  PF.two_one(c, A.le_trans(2n, Nat.add(PF.bit(on_k(us, node, x, y)), PF.bit(off_k(us, node, x, y))), c,
    A.add_le_add(1n, PF.bit(on_k(us, node, x, y)), 1n, PF.bit(off_k(us, node, x, y)), PF.bit_i(on_k(us, node, x, y), n), PF.bit_i(off_k(us, node, x, y), f)),
    split_cover(us, node, x, y)), PF.cover_one(us, x, y, a))

def smelt_size(b: B.Block, y: Yes(PF.smelts(b))) -> {B.size(b) == 2n : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({B.size(B.Node{}) == 2n : Nat}, A.false_true(y))
    case B.Conveyor{}:
      Empty.absurd({B.size(B.Conveyor{}) == 2n : Nat}, A.false_true(y))
    case B.Titanium{}:
      Empty.absurd({B.size(B.Titanium{}) == 2n : Nat}, A.false_true(y))
    case B.Armored{}:
      Empty.absurd({B.size(B.Armored{}) == 2n : Nat}, A.false_true(y))
    case B.Plastanium{}:
      Empty.absurd({B.size(B.Plastanium{}) == 2n : Nat}, A.false_true(y))
    case B.Junction{}:
      Empty.absurd({B.size(B.Junction{}) == 2n : Nat}, A.false_true(y))
    case B.Bridge{}:
      Empty.absurd({B.size(B.Bridge{}) == 2n : Nat}, A.false_true(y))
    case B.Phase{}:
      Empty.absurd({B.size(B.Phase{}) == 2n : Nat}, A.false_true(y))
    case B.Sorter{}:
      Empty.absurd({B.size(B.Sorter{}) == 2n : Nat}, A.false_true(y))
    case B.Inverted{}:
      Empty.absurd({B.size(B.Inverted{}) == 2n : Nat}, A.false_true(y))
    case B.Router{}:
      Empty.absurd({B.size(B.Router{}) == 2n : Nat}, A.false_true(y))
    case B.Distributor{}:
      Empty.absurd({B.size(B.Distributor{}) == 2n : Nat}, A.false_true(y))
    case B.Overflow{}:
      Empty.absurd({B.size(B.Overflow{}) == 2n : Nat}, A.false_true(y))
    case B.Underflow{}:
      Empty.absurd({B.size(B.Underflow{}) == 2n : Nat}, A.false_true(y))
    case B.Unloader{}:
      Empty.absurd({B.size(B.Unloader{}) == 2n : Nat}, A.false_true(y))
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == 2n : Nat}, A.false_true(y))
    case B.Void{}:
      Empty.absurd({B.size(B.Void{}) == 2n : Nat}, A.false_true(y))

def inside_up(p: Nat, +a: Nat, +b: Nat, y: Yes(M.inside(a, b, 2n))) -> Yes(M.inside(Nat.add(p, a), Nat.add(p, b), 2n)):
  match p:
    case 0n:
      y
    case 1n+n:
      inside_up(n, a, b, y)

def lt_up(p: Nat, +a: Nat, +b: Nat, y: Yes(Nat.is_lt(a, Nat.add(b, 2n)))) -> Yes(Nat.is_lt(Nat.add(p, a), Nat.add(Nat.add(p, b), 2n))):
  match p:
    case 0n:
      y
    case 1n+n:
      lt_up(n, a, b, y)

# The parts of corner.
def corner_x(b: Bool, +x: Nat, +u: Nat, -c: Bool, y: Yes(b && (Nat.is_eq(x, u) && c))) -> {x == u : Nat}:
  PF.same_nat(x, u, Pl.and_l(Nat.is_eq(x, u), c, Pl.and_r(b, Nat.is_eq(x, u) && c, y)))

def corner_y(b: Bool, a: Bool, +x: Nat, +u: Nat, y: Yes(b && (a && Nat.is_eq(x, u)))) -> {x == u : Nat}:
  PF.same_nat(x, u, Pl.and_r(a, Nat.is_eq(x, u), Pl.and_r(b, a && Nat.is_eq(x, u), y)))

def corner_covers(t: B.Tile, +p: Nat, +q: Nat, +i: Nat, +j: Nat, +u: Nat, +v: Nat, +y: Yes(corner(t, p, q, Cell{i, j})), +z: Yes(under(Cell{i, j}, Cell{u, v}))) ->
    Yes(PF.sm(t) && B.covers(t, Nat.add(p, u), Nat.add(q, v))):
  match t:
    case B.Tile{+b, +x, +w, r, s, o, ls}:
      +e = {Nat.is_eq(x, Nat.add(p, i)) : Bool}
      +f = {Nat.is_eq(w, Nat.add(q, j)) : Bool}
      +m = {Pl.and_l(PF.smelts(b), e && f, y) : Yes(PF.smelts(b))}
      Pl.and_i(PF.smelts(b), M.inside(Nat.add(p, u), x, B.size(b)) && M.inside(Nat.add(q, v), w, B.size(b)), m,
        (%Equal.sym(Nat, B.size(b), 2n, smelt_size(b, m)) : {(M.inside(Nat.add(p, u), x, _) && M.inside(Nat.add(q, v), w, _)) == True{} : Bool}
         %Equal.sym(Nat, x, Nat.add(p, i), corner_x(PF.smelts(b), x, Nat.add(p, i), f, y)) : {(M.inside(Nat.add(p, u), _, 2n) && M.inside(Nat.add(q, v), w, 2n)) == True{} : Bool}
         %Equal.sym(Nat, w, Nat.add(q, j), corner_y(PF.smelts(b), e, w, Nat.add(q, j), y)) :
           {(M.inside(Nat.add(p, u), Nat.add(p, i), 2n) && M.inside(Nat.add(q, v), _, 2n)) == True{} : Bool}
         Pl.and_i(M.inside(Nat.add(p, u), Nat.add(p, i), 2n), M.inside(Nat.add(q, v), Nat.add(q, j), 2n),
           inside_up(p, u, i, Pl.and_l(M.inside(u, i, 2n), M.inside(v, j, 2n), z)), inside_up(q, v, j, Pl.and_r(M.inside(u, i, 2n), M.inside(v, j, 2n), z)))))

def corner_on(us: +List<B.Tile>, +p: Nat, +q: Nat, +i: Nat, +j: Nat, +u: Nat, +v: Nat, y: Yes(corner_at(us, p, q, Cell{i, j})), +z: Yes(under(Cell{i, j}, Cell{u, v}))) ->
    Yes(on_k(us, False{}, Nat.add(p, u), Nat.add(q, v))):
  match us:
    case Nil{}:
      y
    case Con{+t, +r}:
      +rest = {on_k(r, False{}, Nat.add(p, u), Nat.add(q, v)) : Bool}
      either(corner(t, p, q, Cell{i, j}), corner_at(r, p, q, Cell{i, j}), Yes(on_k(t <> r, False{}, Nat.add(p, u), Nat.add(q, v))), y,
        +a => PF.or_l(PF.sm(t) && B.covers(t, Nat.add(p, u), Nat.add(q, v)), rest, corner_covers(t, p, q, i, j, u, v, a, z)),
        b => PF.or_r(PF.sm(t) && B.covers(t, Nat.add(p, u), Nat.add(q, v)), rest, corner_on(r, p, q, i, j, u, v, b, z)))

# Smelters whose corners are that close overlap.
def corners_meet(t: B.Tile, s: B.Tile, +p: Nat, +q: Nat, +i: Nat, +j: Nat, +u: Nat, +v: Nat, +y: Yes(corner(t, p, q, Cell{i, j})), +z: Yes(corner(s, p, q, Cell{u, v})),
    +c: Yes(crossing(Cell{i, j}, Cell{u, v}))) -> Yes(B.overlap(t, s)):
  match t:
    case B.Tile{+b, +x, +w, r, s1, o, ls}:
      match s:
        case B.Tile{+b2, +x2, +w2, r2, s2, o2, ls2}:
          +pi = {Nat.add(p, i) : Nat}
          +pu = {Nat.add(p, u) : Nat}
          +qj = {Nat.add(q, j) : Nat}
          +qv = {Nat.add(q, v) : Nat}
          +l1 = {Nat.is_lt(i, Nat.add(u, 2n)) : Bool}
          +l2 = {Nat.is_lt(u, Nat.add(i, 2n)) : Bool}
          +l3 = {Nat.is_lt(j, Nat.add(v, 2n)) : Bool}
          +l4 = {Nat.is_lt(v, Nat.add(j, 2n)) : Bool}
          +c1 = {Pl.and_l(l1 && l2, l3 && l4, c) : Yes(l1 && l2)}
          +c2 = {Pl.and_r(l1 && l2, l3 && l4, c) : Yes(l3 && l4)}
          %Equal.sym(Nat, B.size(b), 2n, smelt_size(b, Pl.and_l(PF.smelts(b), Nat.is_eq(x, pi) && Nat.is_eq(w, qj), y))) :
            {((Nat.is_lt(x, Nat.add(x2, B.size(b2))) && Nat.is_lt(x2, Nat.add(x, _))) && (Nat.is_lt(w, Nat.add(w2, B.size(b2))) && Nat.is_lt(w2, Nat.add(w, _)))) == True{} : Bool}
          %Equal.sym(Nat, B.size(b2), 2n, smelt_size(b2, Pl.and_l(PF.smelts(b2), Nat.is_eq(x2, pu) && Nat.is_eq(w2, qv), z))) :
            {((Nat.is_lt(x, Nat.add(x2, _)) && Nat.is_lt(x2, Nat.add(x, 2n))) && (Nat.is_lt(w, Nat.add(w2, _)) && Nat.is_lt(w2, Nat.add(w, 2n)))) == True{} : Bool}
          %Equal.sym(Nat, x, pi, corner_x(PF.smelts(b), x, pi, Nat.is_eq(w, qj), y)) :
            {((Nat.is_lt(_, Nat.add(x2, 2n)) && Nat.is_lt(x2, Nat.add(_, 2n))) && (Nat.is_lt(w, Nat.add(w2, 2n)) && Nat.is_lt(w2, Nat.add(w, 2n)))) == True{} : Bool}
          %Equal.sym(Nat, x2, pu, corner_x(PF.smelts(b2), x2, pu, Nat.is_eq(w2, qv), z)) :
            {((Nat.is_lt(pi, Nat.add(_, 2n)) && Nat.is_lt(_, Nat.add(pi, 2n))) && (Nat.is_lt(w, Nat.add(w2, 2n)) && Nat.is_lt(w2, Nat.add(w, 2n)))) == True{} : Bool}
          %Equal.sym(Nat, w, qj, corner_y(PF.smelts(b), Nat.is_eq(x, pi), w, qj, y)) :
            {((Nat.is_lt(pi, Nat.add(pu, 2n)) && Nat.is_lt(pu, Nat.add(pi, 2n))) && (Nat.is_lt(_, Nat.add(w2, 2n)) && Nat.is_lt(w2, Nat.add(_, 2n)))) == True{} : Bool}
          %Equal.sym(Nat, w2, qv, corner_y(PF.smelts(b2), Nat.is_eq(x2, pu), w2, qv, z)) :
            {((Nat.is_lt(pi, Nat.add(pu, 2n)) && Nat.is_lt(pu, Nat.add(pi, 2n))) && (Nat.is_lt(qj, Nat.add(_, 2n)) && Nat.is_lt(_, Nat.add(qj, 2n)))) == True{} : Bool}
          Pl.and_i(Nat.is_lt(pi, Nat.add(pu, 2n)) && Nat.is_lt(pu, Nat.add(pi, 2n)), Nat.is_lt(qj, Nat.add(qv, 2n)) && Nat.is_lt(qv, Nat.add(qj, 2n)),
            Pl.and_i(Nat.is_lt(pi, Nat.add(pu, 2n)), Nat.is_lt(pu, Nat.add(pi, 2n)), lt_up(p, i, u, Pl.and_l(l1, l2, c1)), lt_up(p, u, i, Pl.and_r(l1, l2, c1))),
            Pl.and_i(Nat.is_lt(qj, Nat.add(qv, 2n)), Nat.is_lt(qv, Nat.add(qj, 2n)), lt_up(q, j, v, Pl.and_l(l3, l4, c2)), lt_up(q, v, j, Pl.and_r(l3, l4, c2))))

def far_corner(us: +List<B.Tile>, +t: B.Tile, +p: Nat, +q: Nat, +i: Nat, +j: Nat, +u: Nat, +v: Nat, +a: Yes(B.clear_of(us, t)), +y: Yes(corner(t, p, q, Cell{i, j})),
    z: Yes(corner_at(us, p, q, Cell{u, v})), +c: Yes(crossing(Cell{i, j}, Cell{u, v}))) -> Empty:
  match us:
    case Nil{}:
      A.false_true(z)
    case Con{+s, +r}:
      either(corner(s, p, q, Cell{u, v}), corner_at(r, p, q, Cell{u, v}), Empty, z,
        +m => Pl.not_yes(B.overlap(t, s), Pl.and_l(Bool.not(B.overlap(t, s)), B.clear_of(r, t), a), corners_meet(t, s, p, q, i, j, u, v, y, m, c)),
        m => far_corner(r, t, p, q, i, j, u, v, Pl.and_r(Bool.not(B.overlap(t, s)), B.clear_of(r, t), a), y, m, c))

def flip(a: Bool, b: Bool, y: Yes(a && b)) -> Yes(b && a):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      y
    case False{} _:
      Empty.absurd(Yes(b && False{}), A.false_true(y))

def cross_flip(+i: Nat, +j: Nat, +u: Nat, +v: Nat, +c: Yes(crossing(Cell{i, j}, Cell{u, v}))) -> Yes(crossing(Cell{u, v}, Cell{i, j})):
  +l1 = {Nat.is_lt(i, Nat.add(u, 2n)) : Bool}
  +l2 = {Nat.is_lt(u, Nat.add(i, 2n)) : Bool}
  +l3 = {Nat.is_lt(j, Nat.add(v, 2n)) : Bool}
  +l4 = {Nat.is_lt(v, Nat.add(j, 2n)) : Bool}
  Pl.and_i(l2 && l1, l4 && l3, flip(l1, l2, Pl.and_l(l1 && l2, l3 && l4, c)), flip(l3, l4, Pl.and_r(l1 && l2, l3 && l4, c)))

def cross_self(+i: Nat, +j: Nat) -> Yes(crossing(Cell{i, j}, Cell{i, j})):
  +a = {Pl.add_pos(i, 2n, {==}) : Yes(Nat.is_lt(i, Nat.add(i, 2n)))}
  +b = {Pl.add_pos(j, 2n, {==}) : Yes(Nat.is_lt(j, Nat.add(j, 2n)))}
  Pl.and_i(Nat.is_lt(i, Nat.add(i, 2n)) && Nat.is_lt(i, Nat.add(i, 2n)), Nat.is_lt(j, Nat.add(j, 2n)) && Nat.is_lt(j, Nat.add(j, 2n)),
    Pl.and_i(Nat.is_lt(i, Nat.add(i, 2n)), Nat.is_lt(i, Nat.add(i, 2n)), a, a), Pl.and_i(Nat.is_lt(j, Nat.add(j, 2n)), Nat.is_lt(j, Nat.add(j, 2n)), b, b))

def joined(-x: Nat, +p: Nat, +i: Nat, +u: Nat, e: {x == Nat.add(p, i) : Nat}, f: {x == Nat.add(p, u) : Nat}) -> Yes(Nat.is_eq(i, u)):
  A.is_eq_of_eq(i, u, A.add_cancel_l(p, i, u, Equal.trans(Nat, Nat.add(p, i), x, Nat.add(p, u), Equal.sym(Nat, x, Nat.add(p, i), e), f)))

def one_tile(t: B.Tile, +p: Nat, +q: Nat, +i: Nat, +j: Nat, +u: Nat, +v: Nat, +y: Yes(corner(t, p, q, Cell{i, j})), +z: Yes(corner(t, p, q, Cell{u, v}))) ->
    Yes(same(Cell{i, j}, Cell{u, v})):
  match t:
    case B.Tile{+b, +x, +w, r, s, o, ls}:
      Pl.and_i(Nat.is_eq(i, u), Nat.is_eq(j, v),
        joined(x, p, i, u, corner_x(PF.smelts(b), x, Nat.add(p, i), Nat.is_eq(w, Nat.add(q, j)), y), corner_x(PF.smelts(b), x, Nat.add(p, u), Nat.is_eq(w, Nat.add(q, v)), z)),
        joined(w, q, j, v, corner_y(PF.smelts(b), Nat.is_eq(x, Nat.add(p, i)), w, Nat.add(q, j), y), corner_y(PF.smelts(b), Nat.is_eq(x, Nat.add(p, u)), w, Nat.add(q, v), z)))

# Two corners that close are one.
def one_corner(us: +List<B.Tile>, +p: Nat, +q: Nat, +i: Nat, +j: Nat, +u: Nat, +v: Nat, +a: Yes(B.apart(us)), y: Yes(corner_at(us, p, q, Cell{i, j})),
    +z: Yes(corner_at(us, p, q, Cell{u, v})), +c: Yes(crossing(Cell{i, j}, Cell{u, v}))) -> Yes(same(Cell{i, j}, Cell{u, v})):
  match us:
    case Nil{}:
      Empty.absurd(Yes(same(Cell{i, j}, Cell{u, v})), A.false_true(y))
    case Con{+t, +r}:
      +k = {Pl.and_l(B.clear_of(r, t), B.apart(r), a) : Yes(B.clear_of(r, t))}
      either(corner(t, p, q, Cell{i, j}), corner_at(r, p, q, Cell{i, j}), Yes(same(Cell{i, j}, Cell{u, v})), y,
        +m => either(corner(t, p, q, Cell{u, v}), corner_at(r, p, q, Cell{u, v}), Yes(same(Cell{i, j}, Cell{u, v})), z,
          +n => one_tile(t, p, q, i, j, u, v, m, n),
          n => Empty.absurd(Yes(same(Cell{i, j}, Cell{u, v})), far_corner(r, t, p, q, i, j, u, v, k, m, n, c))),
        +m => either(corner(t, p, q, Cell{u, v}), corner_at(r, p, q, Cell{u, v}), Yes(same(Cell{i, j}, Cell{u, v})), z,
          +n => Empty.absurd(Yes(same(Cell{i, j}, Cell{u, v})), far_corner(r, t, p, q, u, v, i, j, k, n, m, cross_flip(i, j, u, v, c))),
          n => one_corner(r, p, q, i, j, u, v, Pl.and_r(B.clear_of(r, t), B.apart(r), a), m, n, c)))

# ---- The scan meets every drawing ----

def every(ss: +List<Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{+s, r}:
      corner_at(us, p, q, s) && every(r, us, p, q)

def no_cross(acc: +List<Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +u: Nat, +v: Nat, +a: Yes(B.apart(us)), +e: Yes(every(acc, us, p, q)),
    +z: Yes(corner_at(us, p, q, Cell{u, v})), y: Yes(crosses(acc, Cell{u, v}))) -> Empty:
  match acc:
    case Nil{}:
      A.false_true(y)
    case Con{Cell{+i, +j}, +r}:
      +c = {crossing(Cell{i, j}, Cell{u, v}) : Bool}
      +s = {same(Cell{i, j}, Cell{u, v}) : Bool}
      either(c && Bool.not(s), crosses(r, Cell{u, v}), Empty, y,
        +m => Pl.not_yes(s, Pl.and_r(c, Bool.not(s), m), one_corner(us, p, q, i, j, u, v, a, Pl.and_l(corner_at(us, p, q, Cell{i, j}), every(r, us, p, q), e), z,
          Pl.and_l(c, Bool.not(s), m))),
        m => no_cross(r, us, p, q, u, v, a, Pl.and_r(corner_at(us, p, q, Cell{i, j}), every(r, us, p, q), e), z, m))

def every_keep(b: Bool, -c: Cell, -acc: +List<Cell>, -us: +List<B.Tile>, -p: Nat, -q: Nat, h: {corner_at(us, p, q, c) == b : Bool}, e: Yes(every(acc, us, p, q))) ->
    Yes(every(keep(b, c, acc), us, p, q)):
  match b:
    case True{}:
      %Equal.sym(Bool, corner_at(us, p, q, c), True{}, h) : {(_ && every(acc, us, p, q)) == True{} : Bool}
      e
    case False{}:
      e

def every_gather(cs: +List<Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<Cell>, +e: Yes(every(acc, us, p, q))) ->
    Yes(every(gather(cs, us, p, q, acc), us, p, q)):
  match cs:
    case Nil{}:
      e
    case Con{+c, +r}:
      every_gather(r, us, p, q, keep(corner_at(us, p, q, c), c, acc), every_keep(corner_at(us, p, q, c), c, acc, us, p, q, {==}, e))

# How many of these cells are corners.
def cnt(cs: +List<Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{+c, r}:
      Nat.add(PF.bit(corner_at(us, p, q, c)), cnt(r, us, p, q))

def bit_one(b: Bool) -> Yes(Nat.is_le(PF.bit(b), 1n)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def cnt_le(cs: +List<Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat) -> Yes(Nat.is_le(cnt(cs, us, p, q), len(cs))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      A.add_le_add(PF.bit(corner_at(us, p, q, c)), 1n, cnt(r, us, p, q), len(r), bit_one(corner_at(us, p, q, c)), cnt_le(r, us, p, q))

def leaf(+w: Nat, +h: Nat, +flow: Bool, +spare: +List<Drawing>, +ss: +List<Cell>) -> Bool:
  none_good(cells(w, h), flow, w, h, ss) || listed(spare, ss)

def second(a: Bool, -b: Bool, y: Yes(Bool.not(a) || b), z: Yes(a)) -> Yes(b):
  match a:
    case True{}:
      y
    case False{}:
      Empty.absurd(Yes(b), A.false_true(z))

def scan_step(b: Bool, +c: Cell, +r: +List<Cell>, +k: Nat, +flow: Bool, +w: Nat, +h: Nat, +spare: +List<Drawing>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<Cell>,
    +e: {corner_at(us, p, q, c) == b : Bool}, +y: Yes(scan(r, k, flow, w, h, spare, acc) && (crosses(acc, c) || scan(r, k, flow, w, h, spare, c <> acc))),
    no: Yes(b) -> Yes(crosses(acc, c)) -> Empty) -> Yes(scan(r, k, flow, w, h, spare, keep(b, c, acc))):
  match b:
    case True{}:
      PF.or_no(crosses(acc, c), scan(r, k, flow, w, h, spare, c <> acc), Pl.not_i(crosses(acc, c), no({==})),
        Pl.and_r(scan(r, k, flow, w, h, spare, acc), crosses(acc, c) || scan(r, k, flow, w, h, spare, c <> acc), y))
    case False{}:
      Pl.and_l(scan(r, k, flow, w, h, spare, acc), crosses(acc, c) || scan(r, k, flow, w, h, spare, c <> acc), y)

def len_keep(b: Bool, -c: Cell, +n: Nat, +acc: +List<Cell>) -> {Nat.add(Nat.add(PF.bit(b), n), len(acc)) == Nat.add(n, len(keep(b, c, acc))) : Nat}:
  match b:
    case True{}:
      Equal.sym(Nat, Nat.add(n, 1n+len(acc)), 1n+Nat.add(n, len(acc)), A.add_succ(n, len(acc)))
    case False{}:
      {==}

def cell_cross(c: Cell, +acc: +List<Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +a: Yes(B.apart(us)), +e: Yes(every(acc, us, p, q)),
    z: Yes(corner_at(us, p, q, c)), y: Yes(crosses(acc, c))) -> Empty:
  match c:
    case Cell{+u, +v}:
      no_cross(acc, us, p, q, u, v, a, e, z, y)

def scan_sound(cs: +List<Cell>, +k: Nat, +flow: Bool, +w: Nat, +h: Nat, +spare: +List<Drawing>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<Cell>,
    +a: Yes(B.apart(us)), +e: Yes(every(acc, us, p, q)), +y: Yes(scan(cs, k, flow, w, h, spare, acc)), +n: Yes(Nat.is_le(k, Nat.add(cnt(cs, us, p, q), len(acc))))) ->
    Yes(leaf(w, h, flow, spare, gather(cs, us, p, q, acc))):
  match cs:
    case Nil{}:
      second(Nat.is_le(k, len(acc)), leaf(w, h, flow, spare, acc), y, n)
    case Con{+c, +r}:
      +b = {corner_at(us, p, q, c) : Bool}
      +rest = {scan(r, k, flow, w, h, spare, acc) && (crosses(acc, c) || scan(r, k, flow, w, h, spare, c <> acc)) : Bool}
      scan_sound(r, k, flow, w, h, spare, us, p, q, keep(b, c, acc), a, every_keep(b, c, acc, us, p, q, {==}, e),
        scan_step(b, c, r, k, flow, w, h, spare, us, p, q, acc, {==},
          second(Nat.is_le(k, Nat.add(1n+len(r), len(acc))), rest, y, A.le_trans(k, Nat.add(cnt(c <> r, us, p, q), len(acc)), Nat.add(1n+len(r), len(acc)), n,
            A.add_le_add_r(cnt(c <> r, us, p, q), 1n+len(r), len(acc), cnt_le(c <> r, us, p, q)))),
          z => x => cell_cross(c, acc, us, p, q, a, e, z, x)),
        (%len_keep(b, c, cnt(r, us, p, q), acc) : {Nat.is_le(k, _) == True{} : Bool} n))

# ---- Every smelter has its corner in the box ----

def seated(cs: +List<Cell>, +t: B.Tile, +p: Nat, +q: Nat) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case Con{+c, r}:
      corner(t, p, q, c) || seated(r, t, p, q)

def fits(us: +List<B.Tile>, +cs: +List<Cell>, +p: Nat, +q: Nat) -> Bool:
  match us:
    case Nil{}:
      True{}
    case Con{+t, r}:
      (Bool.not(PF.sm(t)) || seated(cs, t, p, q)) && fits(r, cs, p, q)

def cnt1(cs: +List<Cell>, +t: B.Tile, +p: Nat, +q: Nat) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{+c, r}:
      Nat.add(PF.bit(corner(t, p, q, c)), cnt1(r, t, p, q))

def seated_one(cs: +List<Cell>, +t: B.Tile, +p: Nat, +q: Nat, y: Yes(seated(cs, t, p, q))) -> Yes(Nat.is_le(1n, cnt1(cs, t, p, q))):
  match cs:
    case Nil{}:
      y
    case Con{+c, +r}:
      either(corner(t, p, q, c), seated(r, t, p, q), Yes(Nat.is_le(1n, cnt1(c <> r, t, p, q))), y,
        m => PF.le_sum(PF.bit(corner(t, p, q, c)), cnt1(r, t, p, q), 1n, Inl{PF.bit_i(corner(t, p, q, c), m)}),
        m => PF.le_sum(PF.bit(corner(t, p, q, c)), cnt1(r, t, p, q), 1n, Inr{seated_one(r, t, p, q, m)}))

def bit_sum(a: Bool, b: Bool, no: Yes(a) -> Yes(b) -> Empty) -> Yes(Nat.is_le(Nat.add(PF.bit(a), PF.bit(b)), PF.bit(a || b))):
  match a b:
    case True{} True{}:
      Empty.absurd(Yes(Nat.is_le(2n, 1n)), no({==}, {==}))
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def apart_corner(c: Cell, +t: B.Tile, +r: +List<B.Tile>, +p: Nat, +q: Nat, +a: Yes(B.clear_of(r, t)), y: Yes(corner(t, p, q, c)), z: Yes(corner_at(r, p, q, c))) -> Empty:
  match c:
    case Cell{+i, +j}:
      far_corner(r, t, p, q, i, j, i, j, a, y, z, cross_self(i, j))

def cnt_add(cs: +List<Cell>, +t: B.Tile, +r: +List<B.Tile>, +p: Nat, +q: Nat, +a: Yes(B.clear_of(r, t))) ->
    Yes(Nat.is_le(Nat.add(cnt1(cs, t, p, q), cnt(cs, r, p, q)), cnt(cs, t <> r, p, q))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +rest}:
      +x = {corner(t, p, q, c) : Bool}
      +z = {corner_at(r, p, q, c) : Bool}
      %Pl.swap4(PF.bit(x), PF.bit(z), cnt1(rest, t, p, q), cnt(rest, r, p, q)) : {Nat.is_le(_, cnt(c <> rest, t <> r, p, q)) == True{} : Bool}
      A.add_le_add(Nat.add(PF.bit(x), PF.bit(z)), PF.bit(x || z), Nat.add(cnt1(rest, t, p, q), cnt(rest, r, p, q)), cnt(rest, t <> r, p, q),
        bit_sum(x, z, m => n => apart_corner(c, t, r, p, q, a, m, n)), cnt_add(rest, t, r, p, q, a))

# As many corners as smelters.
def cnt_all(us: +List<B.Tile>, +cs: +List<Cell>, +p: Nat, +q: Nat, +a: Yes(B.apart(us)), +f: Yes(fits(us, cs, p, q))) ->
    Yes(Nat.is_le(PF.smelter_count(us), cnt(cs, us, p, q))):
  match us:
    case Nil{}:
      A.zero_le(cnt(cs, Nil{}, p, q))
    case Con{+t, +r}:
      +g = {Bool.not(PF.sm(t)) || seated(cs, t, p, q) : Bool}
      A.le_trans(Nat.add(PF.bit(PF.sm(t)), PF.smelter_count(r)), Nat.add(cnt1(cs, t, p, q), cnt(cs, r, p, q)), cnt(cs, t <> r, p, q),
        A.add_le_add(PF.bit(PF.sm(t)), cnt1(cs, t, p, q), PF.smelter_count(r), cnt(cs, r, p, q),
          PF.bit_le(PF.sm(t), cnt1(cs, t, p, q), m => seated_one(cs, t, p, q, second(PF.sm(t), seated(cs, t, p, q), Pl.and_l(g, fits(r, cs, p, q), f), m))),
          cnt_all(r, cs, p, q, Pl.and_r(B.clear_of(r, t), B.apart(r), a), Pl.and_r(g, fits(r, cs, p, q), f))),
        cnt_add(cs, t, r, p, q, Pl.and_l(B.clear_of(r, t), B.apart(r), a)))

# ---- Cells ----

def row_go(+m: Nat, +i: Nat, +j: Nat, +rest: +List<Cell>, +y: Yes(Nat.is_le(i, 1n+m)), d: Yes(Nat.is_le(i, m)) | Yes(Nat.is_lt(m, i)),
    f: Yes(Nat.is_le(i, m)) -> Yes(has(row(m, j, rest), Cell{i, j}))) -> Yes(has(row(1n+m, j, rest), Cell{i, j})):
  match d:
    case Inl{z}:
      PF.or_r(same(Cell{1n+m, j}, Cell{i, j}), has(row(m, j, rest), Cell{i, j}), f(z))
    case Inr{z}:
      PF.or_l(same(Cell{1n+m, j}, Cell{i, j}), has(row(m, j, rest), Cell{i, j}),
        Pl.and_i(Nat.is_eq(1n+m, i), Nat.is_eq(j, j), A.is_eq_of_eq(1n+m, i, A.le_antisym(1n+m, i, A.succ_le_of_lt(m, i, z), y)), A.is_eq_refl(j)))

def has_row(n: Nat, +i: Nat, +j: Nat, +rest: +List<Cell>, +x: Yes(Nat.is_lt(0n, i)), +y: Yes(Nat.is_le(i, n))) -> Yes(has(row(n, j, rest), Cell{i, j})):
  match n:
    case 0n:
      Empty.absurd(Yes(has(rest, Cell{i, j})), A.false_true(A.lt_le_trans(0n, i, 0n, x, y)))
    case 1n++m:
      row_go(m, i, j, rest, y, A.le_or_gt(i, m), z => has_row(m, i, j, rest, x, z))

def row_rest(n: Nat, +j: Nat, +rest: +List<Cell>, +c: Cell, y: Yes(has(rest, c))) -> Yes(has(row(n, j, rest), c)):
  match n:
    case 0n:
      y
    case 1n++m:
      PF.or_r(same(Cell{1n+m, j}, c), has(row(m, j, rest), c), row_rest(m, j, rest, c, y))

def cells_go(+w: Nat, +m: Nat, +i: Nat, +j: Nat, +x: Yes(Nat.is_lt(0n, i)), +y: Yes(Nat.is_le(i, w)), +z: Yes(Nat.is_le(j, 1n+m)), d: Yes(Nat.is_le(j, m)) | Yes(Nat.is_lt(m, j)),
    f: Yes(Nat.is_le(j, m)) -> Yes(has(cells(w, m), Cell{i, j}))) -> Yes(has(cells(w, 1n+m), Cell{i, j})):
  match d:
    case Inl{k}:
      row_rest(w, 1n+m, cells(w, m), Cell{i, j}, f(k))
    case Inr{k}:
      %Equal.sym(Nat, j, 1n+m, A.le_antisym(j, 1n+m, z, A.succ_le_of_lt(m, j, k))) : {has(row(w, 1n+m, cells(w, m)), Cell{i, _}) == True{} : Bool}
      has_row(w, i, 1n+m, cells(w, m), x, y)

def in_cells(+w: Nat, h: Nat, +i: Nat, +j: Nat, +x: Yes(Nat.is_lt(0n, i)), +y: Yes(Nat.is_le(i, w)), +u: Yes(Nat.is_lt(0n, j)), +v: Yes(Nat.is_le(j, h))) ->
    Yes(has(cells(w, h), Cell{i, j})):
  match h:
    case 0n:
      Empty.absurd(Yes(False{}), A.false_true(A.lt_le_trans(0n, j, 0n, u, v)))
    case 1n++m:
      cells_go(w, m, i, j, x, y, v, A.le_or_gt(j, m), z => in_cells(w, m, i, j, x, y, u, z))

def same_eq(a: Cell, b: Cell, +y: Yes(same(a, b))) -> {a == b : Cell}:
  match a b:
    case Cell{+i, +j} Cell{+p, +q}:
      %PF.same_nat(i, p, Pl.and_l(Nat.is_eq(i, p), Nat.is_eq(j, q), y)) : {Cell{i, j} == Cell{_, q} : Cell}
      %PF.same_nat(j, q, Pl.and_r(Nat.is_eq(i, p), Nat.is_eq(j, q), y)) : {Cell{i, j} == Cell{i, _} : Cell}
      {==}

# Whether c is free and on the rim.
def way(+w: Nat, +h: Nat, +ss: +List<Cell>, +v: Cell, +c: Cell) -> Bool:
  free(w, h, ss, v, c) && on_rim(w, h, c)

def move_way(+w: Nat, +h: Nat, +ss: +List<Cell>, +v: Cell, +b: Cell, +c: Cell, e: Yes(same(b, c)), y: Yes(way(w, h, ss, v, c))) -> Yes(way(w, h, ss, v, b)):
  %Equal.sym(Cell, b, c, same_eq(b, c, e)) : {way(w, h, ss, v, _) == True{} : Bool}
  y

def keep_one(b: Bool, -c: Cell, +r: +List<Cell>, y: Yes(b)) -> Yes(Nat.is_le(1n, len(keep(b, c, r)))):
  match b:
    case True{}:
      A.zero_le(len(r))
    case False{}:
      Empty.absurd(Yes(Nat.is_le(1n, len(r))), A.false_true(y))

def keep_more(b: Bool, -c: Cell, +n: Nat, +r: +List<Cell>, y: Yes(Nat.is_le(n, len(r)))) -> Yes(Nat.is_le(n, len(keep(b, c, r)))):
  match b:
    case True{}:
      A.le_trans(n, len(r), 1n+len(r), y, A.le_succ(len(r)))
    case False{}:
      y

def keep_two(b: Bool, -c: Cell, +r: +List<Cell>, z: Yes(Nat.is_le(1n, len(r))), y: Yes(b)) -> Yes(Nat.is_le(2n, len(keep(b, c, r)))):
  match b:
    case True{}:
      z
    case False{}:
      Empty.absurd(Yes(Nat.is_le(2n, len(r))), A.false_true(y))

def rim_one(cs: +List<Cell>, +w: Nat, +h: Nat, +ss: +List<Cell>, +v: Cell, +c: Cell, y: Yes(has(cs, c)), +g: Yes(way(w, h, ss, v, c))) ->
    Yes(Nat.is_le(1n, len(rims(cs, w, h, ss, v)))):
  match cs:
    case Nil{}:
      y
    case Con{+b, +r}:
      either(same(b, c), has(r, c), Yes(Nat.is_le(1n, len(rims(b <> r, w, h, ss, v)))), y,
        e => keep_one(way(w, h, ss, v, b), b, rims(r, w, h, ss, v), move_way(w, h, ss, v, b, c, e, g)),
        e => keep_more(way(w, h, ss, v, b), b, 1n, rims(r, w, h, ss, v), rim_one(r, w, h, ss, v, c, e, g)))

def one_same(b: Cell, c: Cell, +d: Cell, x: Yes(same(b, c)), y: Yes(same(b, d))) -> Yes(same(c, d)):
  %same_eq(b, c, x) : {same(_, d) == True{} : Bool}
  y

def rim_two(cs: +List<Cell>, +w: Nat, +h: Nat, +ss: +List<Cell>, +v: Cell, +c: Cell, +d: Cell, +y: Yes(has(cs, c)), +z: Yes(has(cs, d)), +n: Yes(Bool.not(same(c, d))),
    +g: Yes(way(w, h, ss, v, c)), +k: Yes(way(w, h, ss, v, d))) -> Yes(Nat.is_le(2n, len(rims(cs, w, h, ss, v)))):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case Con{+b, +r}:
      +rs = {rims(r, w, h, ss, v) : +List<Cell>}
      either(same(b, c), has(r, c), Yes(Nat.is_le(2n, len(rims(b <> r, w, h, ss, v)))), y,
        +e => keep_two(way(w, h, ss, v, b), b, rs,
          rim_one(r, w, h, ss, v, d, PF.or_no(same(b, d), has(r, d), Pl.not_i(same(b, d), m => Pl.not_yes(same(c, d), n, one_same(b, c, d, e, m))), z), k),
          move_way(w, h, ss, v, b, c, e, g)),
        +e => either(same(b, d), has(r, d), Yes(Nat.is_le(2n, len(rims(b <> r, w, h, ss, v)))), z,
          m => keep_two(way(w, h, ss, v, b), b, rs, rim_one(r, w, h, ss, v, c, e, g), move_way(w, h, ss, v, b, d, m, k)),
          m => keep_more(way(w, h, ss, v, b), b, 2n, rs, rim_two(r, w, h, ss, v, c, d, e, m, n, g, k))))

def none_at(vs: +List<Cell>, +flow: Bool, +w: Nat, +h: Nat, +ss: +List<Cell>, +v: Cell, y: Yes(has(vs, v)), +n: Yes(none_good(vs, flow, w, h, ss))) ->
    Yes(taken(ss, v) || Bool.not(good(flow, w, h, ss, v))):
  match vs:
    case Nil{}:
      Empty.absurd(Yes(taken(ss, v) || Bool.not(good(flow, w, h, ss, v))), A.false_true(y))
    case Con{+b, +r}:
      +g = {taken(ss, b) || Bool.not(good(flow, w, h, ss, b)) : Bool}
      either(same(b, v), has(r, v), Yes(taken(ss, v) || Bool.not(good(flow, w, h, ss, v))), y,
        e => (%same_eq(b, v, e) : {(taken(ss, _) || Bool.not(good(flow, w, h, ss, _))) == True{} : Bool} Pl.and_l(g, none_good(r, flow, w, h, ss), n)),
        e => none_at(r, flow, w, h, ss, v, e, Pl.and_r(g, none_good(r, flow, w, h, ss), n)))

# A cell under a smelter of the drawing is under a smelter.
def taken_on(ss: +List<Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +u: Nat, +v: Nat, +e: Yes(every(ss, us, p, q)), y: Yes(taken(ss, Cell{u, v}))) ->
    Yes(on_k(us, False{}, Nat.add(p, u), Nat.add(q, v))):
  match ss:
    case Nil{}:
      Empty.absurd(Yes(on_k(us, False{}, Nat.add(p, u), Nat.add(q, v))), A.false_true(y))
    case Con{Cell{+i, +j}, +r}:
      +c = {corner_at(us, p, q, Cell{i, j}) : Bool}
      either(under(Cell{i, j}, Cell{u, v}), taken(r, Cell{u, v}), Yes(on_k(us, False{}, Nat.add(p, u), Nat.add(q, v))), y,
        +m => corner_on(us, p, q, i, j, u, v, Pl.and_l(c, every(r, us, p, q), e), m),
        m => taken_on(r, us, p, q, u, v, Pl.and_r(c, every(r, us, p, q), e), m))

def box_clean(b: Cell, +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<Drawing>) -> Bool:
  match b:
    case Cell{+w, +h}:
      Bool.not(B.has_nat(areas, Nat.mul(w, h))) || scan(cells(A.pred(w), A.pred(h)), k, flow, w, h, spare, Nil{})

def move_box(+a: Nat, +b: Nat, +w: Nat, +h: Nat, +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<Drawing>, e: Yes(same(Cell{a, b}, Cell{w, h})),
    y: Yes(box_clean(Cell{a, b}, areas, k, flow, spare))) -> Yes(box_clean(Cell{w, h}, areas, k, flow, spare)):
  %same_eq(Cell{a, b}, Cell{w, h}, e) : {box_clean(_, areas, k, flow, spare) == True{} : Bool}
  y

def boxes_at(bs: +List<Cell>, +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<Drawing>, +w: Nat, +h: Nat, y: Yes(has(bs, Cell{w, h})),
    +m: Yes(B.has_nat(areas, Nat.mul(w, h))), +n: Yes(boxes(bs, areas, k, flow, spare))) -> Yes(scan(cells(A.pred(w), A.pred(h)), k, flow, w, h, spare, Nil{})):
  match bs:
    case Nil{}:
      Empty.absurd(Yes(scan(cells(A.pred(w), A.pred(h)), k, flow, w, h, spare, Nil{})), A.false_true(y))
    case Con{Cell{+a, +b}, +r}:
      +g = {Bool.not(B.has_nat(areas, Nat.mul(a, b))) || scan(cells(A.pred(a), A.pred(b)), k, flow, a, b, spare, Nil{}) : Bool}
      either(same(Cell{a, b}, Cell{w, h}), has(r, Cell{w, h}), Yes(scan(cells(A.pred(w), A.pred(h)), k, flow, w, h, spare, Nil{})), y,
        e => second(B.has_nat(areas, Nat.mul(w, h)), scan(cells(A.pred(w), A.pred(h)), k, flow, w, h, spare, Nil{}),
          move_box(a, b, w, h, areas, k, flow, spare, e, Pl.and_l(g, boxes(r, areas, k, flow, spare), n)), m),
        e => boxes_at(r, areas, k, flow, spare, w, h, e, m, Pl.and_r(g, boxes(r, areas, k, flow, spare), n)))

# ---- One block as several ports ----

def at_place(+u: Nat, +v: Nat, +x: Nat, +y: Nat) -> Bool:
  Nat.is_eq(u, x) && Nat.is_eq(v, y)

# The inlets and the outlets on the tile x, y.
def ins_at(ins: +List<P.Inlet>, +x: Nat, +y: Nat) -> Nat:
  match ins:
    case Nil{}:
      0n
    case Con{P.Inlet{+u, +v, d, i, q}, r}:
      Nat.add(PF.bit(at_place(u, v, x, y)), ins_at(r, x, y))

def outs_at(os: +List<P.Outlet>, +x: Nat, +y: Nat) -> Nat:
  match os:
    case Nil{}:
      0n
    case Con{P.Outlet{+u, +v, d}, r}:
      Nat.add(PF.bit(at_place(u, v, x, y)), outs_at(r, x, y))

# The sides of the tile that lie outside the box.
def open_sides(+b: B.Bounds, +x: Nat, +y: Nat) -> Nat:
  Nat.add(Nat.add(PF.bit(B.looks_out(b, x, y, Game.East{})), PF.bit(B.looks_out(b, x, y, Game.West{}))),
    Nat.add(PF.bit(B.looks_out(b, x, y, Game.North{})), PF.bit(B.looks_out(b, x, y, Game.South{}))))

def ins_to(ins: +List<P.Inlet>, +x: Nat, +y: Nat, +d: Game.Rot) -> Nat:
  match ins:
    case Nil{}:
      0n
    case Con{P.Inlet{+u, +v, e, i, q}, r}:
      Nat.add(PF.bit(at_place(u, v, x, y) && P.same_rot(e, d)), ins_to(r, x, y, d))

def outs_to(os: +List<P.Outlet>, +x: Nat, +y: Nat, +d: Game.Rot) -> Nat:
  match os:
    case Nil{}:
      0n
    case Con{P.Outlet{+u, +v, e}, r}:
      Nat.add(PF.bit(at_place(u, v, x, y) && P.same_rot(e, d)), outs_to(r, x, y, d))

def four(a: Nat, b: Nat, c: Nat, d: Nat) -> Nat:
  Nat.add(Nat.add(a, b), Nat.add(c, d))

def four_add(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat, +g: Nat, +h: Nat) ->
    {Nat.add(four(a, b, c, d), four(e, f, g, h)) == four(Nat.add(a, e), Nat.add(b, f), Nat.add(c, g), Nat.add(d, h)) : Nat}:
  %Pl.swap4(a, b, e, f) : {Nat.add(four(a, b, c, d), four(e, f, g, h)) == Nat.add(_, Nat.add(Nat.add(c, g), Nat.add(d, h))) : Nat}
  %Pl.swap4(c, d, g, h) : {Nat.add(four(a, b, c, d), four(e, f, g, h)) == Nat.add(Nat.add(Nat.add(a, b), Nat.add(e, f)), _) : Nat}
  Pl.swap4(Nat.add(a, b), Nat.add(c, d), Nat.add(e, f), Nat.add(g, h))

def one_side(a: Bool, e: Game.Rot) -> Yes(Nat.is_le(PF.bit(a), four(PF.bit(a && P.same_rot(e, Game.East{})), PF.bit(a && P.same_rot(e, Game.West{})),
    PF.bit(a && P.same_rot(e, Game.North{})), PF.bit(a && P.same_rot(e, Game.South{}))))):
  match a e:
    case False{} _:
      {==}
    case True{} Game.East{}:
      {==}
    case True{} Game.West{}:
      {==}
    case True{} Game.North{}:
      {==}
    case True{} Game.South{}:
      {==}

def ins_split(ins: +List<P.Inlet>, +x: Nat, +y: Nat) ->
    Yes(Nat.is_le(ins_at(ins, x, y), four(ins_to(ins, x, y, Game.East{}), ins_to(ins, x, y, Game.West{}), ins_to(ins, x, y, Game.North{}), ins_to(ins, x, y, Game.South{})))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+u, +v, +e, +i, +q}, +r}:
      +a = {at_place(u, v, x, y) : Bool}
      +f = {four(PF.bit(a && P.same_rot(e, Game.East{})), PF.bit(a && P.same_rot(e, Game.West{})), PF.bit(a && P.same_rot(e, Game.North{})), PF.bit(a && P.same_rot(e, Game.South{}))) : Nat}
      %four_add(PF.bit(a && P.same_rot(e, Game.East{})), PF.bit(a && P.same_rot(e, Game.West{})), PF.bit(a && P.same_rot(e, Game.North{})), PF.bit(a && P.same_rot(e, Game.South{})),
          ins_to(r, x, y, Game.East{}), ins_to(r, x, y, Game.West{}), ins_to(r, x, y, Game.North{}), ins_to(r, x, y, Game.South{})) :
        {Nat.is_le(ins_at(P.Inlet{u, v, e, i, q} <> r, x, y), _) == True{} : Bool}
      A.add_le_add(PF.bit(a), f, ins_at(r, x, y), four(ins_to(r, x, y, Game.East{}), ins_to(r, x, y, Game.West{}), ins_to(r, x, y, Game.North{}), ins_to(r, x, y, Game.South{})),
        one_side(a, e), ins_split(r, x, y))

def outs_split(os: +List<P.Outlet>, +x: Nat, +y: Nat) ->
    Yes(Nat.is_le(outs_at(os, x, y), four(outs_to(os, x, y, Game.East{}), outs_to(os, x, y, Game.West{}), outs_to(os, x, y, Game.North{}), outs_to(os, x, y, Game.South{})))):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+u, +v, +e}, +r}:
      +a = {at_place(u, v, x, y) : Bool}
      +f = {four(PF.bit(a && P.same_rot(e, Game.East{})), PF.bit(a && P.same_rot(e, Game.West{})), PF.bit(a && P.same_rot(e, Game.North{})), PF.bit(a && P.same_rot(e, Game.South{}))) : Nat}
      %four_add(PF.bit(a && P.same_rot(e, Game.East{})), PF.bit(a && P.same_rot(e, Game.West{})), PF.bit(a && P.same_rot(e, Game.North{})), PF.bit(a && P.same_rot(e, Game.South{})),
          outs_to(r, x, y, Game.East{}), outs_to(r, x, y, Game.West{}), outs_to(r, x, y, Game.North{}), outs_to(r, x, y, Game.South{})) :
        {Nat.is_le(outs_at(P.Outlet{u, v, e} <> r, x, y), _) == True{} : Bool}
      A.add_le_add(PF.bit(a), f, outs_at(r, x, y), four(outs_to(r, x, y, Game.East{}), outs_to(r, x, y, Game.West{}), outs_to(r, x, y, Game.North{}), outs_to(r, x, y, Game.South{})),
        one_side(a, e), outs_split(r, x, y))

def rot_eq(a: Game.Rot, b: Game.Rot, y: Yes(P.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, A.false_true(y))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, A.false_true(y))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, A.false_true(y))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, A.false_true(y))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, A.false_true(y))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, A.false_true(y))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, A.false_true(y))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, A.false_true(y))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, A.false_true(y))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, A.false_true(y))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, A.false_true(y))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, A.false_true(y))
    case Game.South{} Game.South{}:
      {==}

# A port here on side d has its outside block at that side's mark.
def aims_here(+ts: +List<B.Tile>, +u: Nat, +v: Nat, +e: Game.Rot, +x: Nat, +y: Nat, +d: Game.Rot, +h: Yes(at_place(u, v, x, y) && P.same_rot(e, d))) ->
    Yes(PF.aims(ts, u, v, e, PF.link_x(PF.mark(ts, x, y, d)), PF.link_y(PF.mark(ts, x, y, d)))):
  +a = {Pl.and_l(at_place(u, v, x, y), P.same_rot(e, d), h) : Yes(at_place(u, v, x, y))}
  PF.same_mark(ts, x, y, d, u, v, e, PF.same_nat(u, x, Pl.and_l(Nat.is_eq(u, x), Nat.is_eq(v, y), a)), PF.same_nat(v, y, Pl.and_r(Nat.is_eq(u, x), Nat.is_eq(v, y), a)),
    rot_eq(e, d, Pl.and_r(at_place(u, v, x, y), P.same_rot(e, d), h)))

def ins_aim(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +x: Nat, +y: Nat, +d: Game.Rot) ->
    Yes(Nat.is_le(ins_to(ins, x, y, d), PF.aim_in(ins, ts, PF.link_x(PF.mark(ts, x, y, d)), PF.link_y(PF.mark(ts, x, y, d))))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+u, +v, +e, i, q}, +r}:
      +a = {at_place(u, v, x, y) && P.same_rot(e, d) : Bool}
      +k = {PF.aims(ts, u, v, e, PF.link_x(PF.mark(ts, x, y, d)), PF.link_y(PF.mark(ts, x, y, d))) : Bool}
      A.add_le_add(PF.bit(a), PF.bit(k), ins_to(r, x, y, d), PF.aim_in(r, ts, PF.link_x(PF.mark(ts, x, y, d)), PF.link_y(PF.mark(ts, x, y, d))),
        PF.bit_le(a, PF.bit(k), +h => PF.bit_i(k, aims_here(ts, u, v, e, x, y, d, h))), ins_aim(r, ts, x, y, d))

def outs_aim(os: +List<P.Outlet>, +ts: +List<B.Tile>, +x: Nat, +y: Nat, +d: Game.Rot) ->
    Yes(Nat.is_le(outs_to(os, x, y, d), PF.aim_out(os, ts, PF.link_x(PF.mark(ts, x, y, d)), PF.link_y(PF.mark(ts, x, y, d))))):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+u, +v, +e}, +r}:
      +a = {at_place(u, v, x, y) && P.same_rot(e, d) : Bool}
      +k = {PF.aims(ts, u, v, e, PF.link_x(PF.mark(ts, x, y, d)), PF.link_y(PF.mark(ts, x, y, d))) : Bool}
      A.add_le_add(PF.bit(a), PF.bit(k), outs_to(r, x, y, d), PF.aim_out(r, ts, PF.link_x(PF.mark(ts, x, y, d)), PF.link_y(PF.mark(ts, x, y, d))),
        PF.bit_le(a, PF.bit(k), +h => PF.bit_i(k, aims_here(ts, u, v, e, x, y, d, h))), outs_aim(r, ts, x, y, d))

def in_looks(s: Maybe<&2, B.Spot>, +b: B.Bounds, +u: Nat, +v: Nat, +e: Game.Rot, +i: M.Item, +q: Rate.Rate, y: Yes(B.inlet_at(s, b, u, v, e, i, q))) -> Yes(B.looks_out(b, u, v, e)):
  match s:
    case None{}:
      Empty.absurd(Yes(B.looks_out(b, u, v, e)), A.false_true(y))
    case Some{B.Spot{k, B.Tile{+c, x, z, r, g, o, ls}}}:
      Pl.and_l(B.looks_out(b, u, v, e), B.is_input(i) && Rate.is_le(q, B.carries(c)), Pl.and_r(B.is_port(c), B.looks_out(b, u, v, e) && (B.is_input(i) && Rate.is_le(q, B.carries(c))), y))

def out_looks(s: Maybe<&2, B.Spot>, +b: B.Bounds, +u: Nat, +v: Nat, +e: Game.Rot, y: Yes(B.outlet_at(s, b, u, v, e))) -> Yes(B.looks_out(b, u, v, e)):
  match s:
    case None{}:
      Empty.absurd(Yes(B.looks_out(b, u, v, e)), A.false_true(y))
    case Some{B.Spot{k, B.Tile{+c, x, z, +r, g, o, ls}}}:
      Pl.and_l(B.looks_out(b, u, v, e), Bool.not(B.is_belt(c)) || P.same_rot(r, e), Pl.and_r(B.is_port(c), B.looks_out(b, u, v, e) && (Bool.not(B.is_belt(c)) || P.same_rot(r, e)), y))

def move_looks(+b: B.Bounds, +u: Nat, +v: Nat, +e: Game.Rot, +x: Nat, +y: Nat, +d: Game.Rot, +h: Yes(at_place(u, v, x, y) && P.same_rot(e, d)), l: Yes(B.looks_out(b, u, v, e))) ->
    Yes(B.looks_out(b, x, y, d)):
  +a = {Pl.and_l(at_place(u, v, x, y), P.same_rot(e, d), h) : Yes(at_place(u, v, x, y))}
  %PF.same_nat(u, x, Pl.and_l(Nat.is_eq(u, x), Nat.is_eq(v, y), a)) : {B.looks_out(b, _, y, d) == True{} : Bool}
  %PF.same_nat(v, y, Pl.and_r(Nat.is_eq(u, x), Nat.is_eq(v, y), a)) : {B.looks_out(b, u, _, d) == True{} : Bool}
  %rot_eq(e, d, Pl.and_r(at_place(u, v, x, y), P.same_rot(e, d), h)) : {B.looks_out(b, u, v, _) == True{} : Bool}
  l

# No port looks at a side that is not open.
def ins_dark(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +b: B.Bounds, +x: Nat, +y: Nat, +d: Game.Rot, +ok: Yes(B.inlets_ok(ins, tiles, b)), +n: Yes(Bool.not(B.looks_out(b, x, y, d)))) ->
    Yes(Nat.is_le(ins_to(ins, x, y, d), 0n)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+u, +v, +e, +i, +q}, +r}:
      +a = {at_place(u, v, x, y) && P.same_rot(e, d) : Bool}
      +k = {B.inlet_at(B.find(tiles, 0n, u, v), b, u, v, e, i, q) : Bool}
      A.add_le_add(PF.bit(a), 0n, ins_to(r, x, y, d), 0n,
        PF.bit_le(a, 0n, +h => Empty.absurd(Yes(Nat.is_le(1n, 0n)), Pl.not_yes(B.looks_out(b, x, y, d), n,
          move_looks(b, u, v, e, x, y, d, h, in_looks(B.find(tiles, 0n, u, v), b, u, v, e, i, q, Pl.and_l(k, B.inlets_ok(r, tiles, b), ok)))))),
        ins_dark(r, tiles, b, x, y, d, Pl.and_r(k, B.inlets_ok(r, tiles, b), ok), n))

def outs_dark(os: +List<P.Outlet>, +tiles: +List<B.Tile>, +b: B.Bounds, +x: Nat, +y: Nat, +d: Game.Rot, +ok: Yes(B.outlets_ok(os, tiles, b)), +n: Yes(Bool.not(B.looks_out(b, x, y, d)))) ->
    Yes(Nat.is_le(outs_to(os, x, y, d), 0n)):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+u, +v, +e}, +r}:
      +a = {at_place(u, v, x, y) && P.same_rot(e, d) : Bool}
      +k = {B.outlet_at(B.find(tiles, 0n, u, v), b, u, v, e) : Bool}
      A.add_le_add(PF.bit(a), 0n, outs_to(r, x, y, d), 0n,
        PF.bit_le(a, 0n, +h => Empty.absurd(Yes(Nat.is_le(1n, 0n)), Pl.not_yes(B.looks_out(b, x, y, d), n,
          move_looks(b, u, v, e, x, y, d, h, out_looks(B.find(tiles, 0n, u, v), b, u, v, e, Pl.and_l(k, B.outlets_ok(r, tiles, b), ok)))))),
        outs_dark(r, tiles, b, x, y, d, Pl.and_r(k, B.outlets_ok(r, tiles, b), ok), n))

def side_go(g: Bool, -s: Nat, one: Yes(Nat.is_le(s, 1n)), none: Yes(Bool.not(g)) -> Yes(Nat.is_le(s, 0n))) -> Yes(Nat.is_le(s, PF.bit(g))):
  match g:
    case True{}:
      one
    case False{}:
      none({==})

# On a side stands at most one port, and only where it is open.
def side_one(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +b: B.Bounds,
    +ok: Yes(B.inlets_ok(ins, tiles, b)), +ov: Yes(B.outlets_ok(os, tiles, b)), +x: Nat, +y: Nat, +d: Game.Rot) ->
    Yes(Nat.is_le(Nat.add(ins_to(ins, x, y, d), outs_to(os, x, y, d)), PF.bit(B.looks_out(b, x, y, d)))):
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +u = {PF.link_x(PF.mark(ts, x, y, d)) : Nat}
  +v = {PF.link_y(PF.mark(ts, x, y, d)) : Nat}
  side_go(B.looks_out(b, x, y, d), Nat.add(ins_to(ins, x, y, d), outs_to(os, x, y, d)),
    A.le_trans(Nat.add(ins_to(ins, x, y, d), outs_to(os, x, y, d)), Nat.add(PF.aim_in(ins, ts, u, v), PF.aim_out(os, ts, u, v)), 1n,
      A.add_le_add(ins_to(ins, x, y, d), PF.aim_in(ins, ts, u, v), outs_to(os, x, y, d), PF.aim_out(os, ts, u, v), ins_aim(ins, ts, x, y, d), outs_aim(os, ts, x, y, d)),
      PF.aim_one(tiles, ins, os, a, u, v)),
    +n => A.add_le_add(ins_to(ins, x, y, d), 0n, outs_to(os, x, y, d), 0n, ins_dark(ins, tiles, b, x, y, d, ok, n), outs_dark(os, tiles, b, x, y, d, ov, n)))

def four_le(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat, +g: Nat, +h: Nat, x: Yes(Nat.is_le(a, e)), y: Yes(Nat.is_le(b, f)), z: Yes(Nat.is_le(c, g)), w: Yes(Nat.is_le(d, h))) ->
    Yes(Nat.is_le(four(a, b, c, d), four(e, f, g, h))):
  A.add_le_add(Nat.add(a, b), Nat.add(e, f), Nat.add(c, d), Nat.add(g, h), A.add_le_add(a, e, b, f, x, y), A.add_le_add(c, g, d, h, z, w))

# A tile holds no more ports than it has open sides.
def ports_sides(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +b: B.Bounds,
    +ok: Yes(B.inlets_ok(ins, tiles, b)), +ov: Yes(B.outlets_ok(os, tiles, b)), +x: Nat, +y: Nat) ->
    Yes(Nat.is_le(Nat.add(ins_at(ins, x, y), outs_at(os, x, y)), open_sides(b, x, y))):
  +ie = {ins_to(ins, x, y, Game.East{}) : Nat}
  +iw = {ins_to(ins, x, y, Game.West{}) : Nat}
  +im = {ins_to(ins, x, y, Game.North{}) : Nat}
  +iz = {ins_to(ins, x, y, Game.South{}) : Nat}
  +oe = {outs_to(os, x, y, Game.East{}) : Nat}
  +ow = {outs_to(os, x, y, Game.West{}) : Nat}
  +on = {outs_to(os, x, y, Game.North{}) : Nat}
  +oz = {outs_to(os, x, y, Game.South{}) : Nat}
  A.le_trans(Nat.add(ins_at(ins, x, y), outs_at(os, x, y)), Nat.add(four(ie, iw, im, iz), four(oe, ow, on, oz)), open_sides(b, x, y),
    A.add_le_add(ins_at(ins, x, y), four(ie, iw, im, iz), outs_at(os, x, y), four(oe, ow, on, oz), ins_split(ins, x, y), outs_split(os, x, y)),
    (%Equal.sym(Nat, Nat.add(four(ie, iw, im, iz), four(oe, ow, on, oz)), four(Nat.add(ie, oe), Nat.add(iw, ow), Nat.add(im, on), Nat.add(iz, oz)), four_add(ie, iw, im, iz, oe, ow, on, oz)) :
       {Nat.is_le(_, open_sides(b, x, y)) == True{} : Bool}
     four_le(Nat.add(ie, oe), Nat.add(iw, ow), Nat.add(im, on), Nat.add(iz, oz), PF.bit(B.looks_out(b, x, y, Game.East{})), PF.bit(B.looks_out(b, x, y, Game.West{})),
       PF.bit(B.looks_out(b, x, y, Game.North{})), PF.bit(B.looks_out(b, x, y, Game.South{})),
       side_one(tiles, ins, os, a, b, ok, ov, x, y, Game.East{}), side_one(tiles, ins, os, a, b, ok, ov, x, y, Game.West{}),
       side_one(tiles, ins, os, a, b, ok, ov, x, y, Game.North{}), side_one(tiles, ins, os, a, b, ok, ov, x, y, Game.South{}))))

def not_both(a: Bool, b: Bool, no: Yes(a) -> Yes(b) -> Empty) -> Yes(Nat.is_le(Nat.add(PF.bit(a), PF.bit(b)), 1n)):
  match a b:
    case True{} True{}:
      Empty.absurd(Yes(Nat.is_le(2n, 1n)), no({==}, {==}))
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def two_wide(+x: Nat, +l: Nat, +r: Nat, w: Yes(Nat.is_le(2n+l, r)), y: Yes(Nat.is_le(r, 1n+x)), z: Yes(Nat.is_le(x, l))) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, Nat.is_le(1n+l, l), True{}, Equal.sym(Bool, Nat.is_le(1n+l, l), False{}, PF.no_self(l)),
    A.le_trans(1n+l, x, l, A.le_trans(2n+l, r, 1n+x, w, y), z)))

# In a box two tiles wide and high a tile has at most two open sides.
def sides_two(b: B.Bounds, +x: Nat, +y: Nat, +w: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, b), PF.hi(Pl.X{}, b))), +h: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, b), PF.hi(Pl.Y{}, b)))) ->
    Yes(Nat.is_le(open_sides(b, x, y), 2n)):
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      A.add_le_add(Nat.add(PF.bit(Nat.is_le(r, 1n+x)), PF.bit(Nat.is_le(x, l))), 1n, Nat.add(PF.bit(Nat.is_le(t, 1n+y)), PF.bit(Nat.is_le(y, o))), 1n,
        not_both(Nat.is_le(r, 1n+x), Nat.is_le(x, l), m => n => two_wide(x, l, r, w, m, n)),
        not_both(Nat.is_le(t, 1n+y), Nat.is_le(y, o), m => n => two_wide(y, o, t, h, m, n)))

# Coal inlets and sand inlets on a tile.
def item_at(ins: +List<P.Inlet>, +item: M.Item, +x: Nat, +y: Nat) -> Nat:
  match ins:
    case Nil{}:
      0n
    case Con{P.Inlet{+u, +v, d, i, q}, r}:
      Nat.add(PF.bit(M.same_item(i, item) && at_place(u, v, x, y)), item_at(r, item, x, y))

def one_item(i: M.Item, +a: Bool) -> Yes(Nat.is_le(Nat.add(PF.bit(M.same_item(i, M.Coal{}) && a), PF.bit(M.same_item(i, M.Sand{}) && a)), PF.bit(a))):
  match i:
    case M.Coal{}:
      %Equal.sym(Nat, Nat.add(PF.bit(a), 0n), PF.bit(a), A.add_zero(PF.bit(a))) : {Nat.is_le(_, PF.bit(a)) == True{} : Bool}
      A.le_refl(PF.bit(a))
    case M.Sand{}:
      A.le_refl(PF.bit(a))
    case M.Silicon{}:
      A.zero_le(PF.bit(a))

def items_le(ins: +List<P.Inlet>, +x: Nat, +y: Nat) -> Yes(Nat.is_le(Nat.add(item_at(ins, M.Coal{}, x, y), item_at(ins, M.Sand{}, x, y)), ins_at(ins, x, y))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+u, +v, +d, +i, +q}, +r}:
      +a = {at_place(u, v, x, y) : Bool}
      +c = {PF.bit(M.same_item(i, M.Coal{}) && a) : Nat}
      +s = {PF.bit(M.same_item(i, M.Sand{}) && a) : Nat}
      %Pl.swap4(c, s, item_at(r, M.Coal{}, x, y), item_at(r, M.Sand{}, x, y)) : {Nat.is_le(_, ins_at(P.Inlet{u, v, d, i, q} <> r, x, y)) == True{} : Bool}
      A.add_le_add(Nat.add(c, s), PF.bit(a), Nat.add(item_at(r, M.Coal{}, x, y), item_at(r, M.Sand{}, x, y)), ins_at(r, x, y), one_item(i, a), items_le(r, x, y))

# The tile takes coal and sand in and lets silicon out.
def triple(+ins: +List<P.Inlet>, +os: +List<P.Outlet>, +x: Nat, +y: Nat) -> Bool:
  Nat.is_le(1n, item_at(ins, M.Coal{}, x, y)) && (Nat.is_le(1n, item_at(ins, M.Sand{}, x, y)) && Nat.is_le(1n, outs_at(os, x, y)))

def no_triple(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +b: B.Bounds,
    +ok: Yes(B.inlets_ok(ins, tiles, b)), +ov: Yes(B.outlets_ok(os, tiles, b)), +w: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, b), PF.hi(Pl.X{}, b))), +h: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, b), PF.hi(Pl.Y{}, b))),
    +x: Nat, +y: Nat, +t: Yes(triple(ins, os, x, y))) -> Empty:
  +c = {item_at(ins, M.Coal{}, x, y) : Nat}
  +s = {item_at(ins, M.Sand{}, x, y) : Nat}
  +o = {outs_at(os, x, y) : Nat}
  +t2 = {Pl.and_r(Nat.is_le(1n, c), Nat.is_le(1n, s) && Nat.is_le(1n, o), t) : Yes(Nat.is_le(1n, s) && Nat.is_le(1n, o))}
  +i = {ins_at(ins, x, y) : Nat}
  A.false_true(A.le_trans(3n, Nat.add(i, o), 2n,
    A.add_le_add(2n, i, 1n, o, A.le_trans(2n, Nat.add(c, s), i, A.add_le_add(1n, c, 1n, s, Pl.and_l(Nat.is_le(1n, c), Nat.is_le(1n, s) && Nat.is_le(1n, o), t), Pl.and_l(Nat.is_le(1n, s), Nat.is_le(1n, o), t2)),
      items_le(ins, x, y)), Pl.and_r(Nat.is_le(1n, s), Nat.is_le(1n, o), t2)),
    A.le_trans(Nat.add(i, o), open_sides(b, x, y), 2n, ports_sides(tiles, ins, os, a, b, ok, ov, x, y), sides_two(b, x, y, w, h))))

# ---- Where the blocks stand in the box ----

def in_bounds(b: B.Bounds, +x: Nat, +y: Nat) -> Bool:
  match b:
    case B.Bounds{l, o, r, t}:
      (Nat.is_le(l, x) && Nat.is_lt(x, r)) && (Nat.is_le(o, y) && Nat.is_lt(y, t))

# The lower left and the upper right tile of a block.
def tile_in(+b: B.Bounds, t: B.Tile) -> Bool:
  match t:
    case B.Tile{+c, +x, +y, r, i, o, ls}:
      in_bounds(b, x, y) && in_bounds(b, Nat.add(x, A.pred(B.size(c))), Nat.add(y, A.pred(B.size(c))))

def boxed(ts: +List<B.Tile>, +b: B.Bounds) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      tile_in(b, t) && boxed(r, b)

def wide_old(+l: Nat, +r: Nat, +x: Nat, +u: Nat, +e: Nat, +y: Yes(Nat.is_le(l, x) && Nat.is_lt(x, r))) -> Yes(Nat.is_le(Nat.min(l, u), x) && Nat.is_lt(x, Nat.max(r, e))):
  Pl.and_i(Nat.is_le(Nat.min(l, u), x), Nat.is_lt(x, Nat.max(r, e)), A.le_trans(Nat.min(l, u), l, x, Pl.min_le_l(l, u), Pl.and_l(Nat.is_le(l, x), Nat.is_lt(x, r), y)),
    A.lt_le_trans(x, r, Nat.max(r, e), Pl.and_r(Nat.is_le(l, x), Nat.is_lt(x, r), y), Pl.max_ge_l(r, e)))

def wide_new(+l: Nat, +r: Nat, +x: Nat, +u: Nat, +e: Nat, y: Yes(Nat.is_le(u, x)), z: Yes(Nat.is_lt(x, e))) -> Yes(Nat.is_le(Nat.min(l, u), x) && Nat.is_lt(x, Nat.max(r, e))):
  Pl.and_i(Nat.is_le(Nat.min(l, u), x), Nat.is_lt(x, Nat.max(r, e)), A.le_trans(Nat.min(l, u), u, x, Pl.min_le_r(l, u), y),
    A.lt_le_trans(x, e, Nat.max(r, e), z, Pl.max_ge_r(r, e)))

def widen_old(b: B.Bounds, +u: Nat, +v: Nat, +s: Nat, +x: Nat, +y: Nat, +h: Yes(in_bounds(b, x, y))) -> Yes(in_bounds(B.widen(b, u, v, s), x, y)):
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      +a = {Nat.is_le(l, x) && Nat.is_lt(x, r) : Bool}
      +c = {Nat.is_le(o, y) && Nat.is_lt(y, t) : Bool}
      Pl.and_i(Nat.is_le(Nat.min(l, u), x) && Nat.is_lt(x, Nat.max(r, Nat.add(u, s))), Nat.is_le(Nat.min(o, v), y) && Nat.is_lt(y, Nat.max(t, Nat.add(v, s))),
        wide_old(l, r, x, u, Nat.add(u, s), Pl.and_l(a, c, h)), wide_old(o, t, y, v, Nat.add(v, s), Pl.and_r(a, c, h)))

def widen_new(b: B.Bounds, +u: Nat, +v: Nat, +s: Nat, +x: Nat, +y: Nat, +h: Yes(M.inside(x, u, s) && M.inside(y, v, s))) -> Yes(in_bounds(B.widen(b, u, v, s), x, y)):
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      +a = {Pl.and_l(M.inside(x, u, s), M.inside(y, v, s), h) : Yes(M.inside(x, u, s))}
      +c = {Pl.and_r(M.inside(x, u, s), M.inside(y, v, s), h) : Yes(M.inside(y, v, s))}
      Pl.and_i(Nat.is_le(Nat.min(l, u), x) && Nat.is_lt(x, Nat.max(r, Nat.add(u, s))), Nat.is_le(Nat.min(o, v), y) && Nat.is_lt(y, Nat.max(t, Nat.add(v, s))),
        wide_new(l, r, x, u, Nat.add(u, s), Pl.and_l(Nat.is_le(u, x), Nat.is_lt(x, Nat.add(u, s)), a), Pl.and_r(Nat.is_le(u, x), Nat.is_lt(x, Nat.add(u, s)), a)),
        wide_new(o, t, y, v, Nat.add(v, s), Pl.and_l(Nat.is_le(v, y), Nat.is_lt(y, Nat.add(v, s)), c), Pl.and_r(Nat.is_le(v, y), Nat.is_lt(y, Nat.add(v, s)), c)))

def boxed_widen(ts: +List<B.Tile>, +b: B.Bounds, +u: Nat, +v: Nat, +s: Nat, +h: Yes(boxed(ts, b))) -> Yes(boxed(ts, B.widen(b, u, v, s))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+c, +x, +y, r, i, o, ls}, +rest}:
      +e = {A.pred(B.size(c)) : Nat}
      +k = {in_bounds(b, x, y) && in_bounds(b, Nat.add(x, e), Nat.add(y, e)) : Bool}
      +m = {Pl.and_l(k, boxed(rest, b), h) : Yes(k)}
      Pl.and_i(in_bounds(B.widen(b, u, v, s), x, y) && in_bounds(B.widen(b, u, v, s), Nat.add(x, e), Nat.add(y, e)), boxed(rest, B.widen(b, u, v, s)),
        Pl.and_i(in_bounds(B.widen(b, u, v, s), x, y), in_bounds(B.widen(b, u, v, s), Nat.add(x, e), Nat.add(y, e)),
          widen_old(b, u, v, s, x, y, Pl.and_l(in_bounds(b, x, y), in_bounds(b, Nat.add(x, e), Nat.add(y, e)), m)),
          widen_old(b, u, v, s, Nat.add(x, e), Nat.add(y, e), Pl.and_r(in_bounds(b, x, y), in_bounds(b, Nat.add(x, e), Nat.add(y, e)), m))),
        boxed_widen(rest, b, u, v, s, Pl.and_r(k, boxed(rest, b), h)))

def last_go(x: Nat, +n: Nat) -> Yes(M.inside(x, x, 1n+n) && M.inside(Nat.add(x, n), x, 1n+n)):
  match x:
    case 0n:
      Pl.and_i(Nat.is_le(0n, n), Nat.is_lt(n, 1n+n), A.zero_le(n), A.lt_succ(n))
    case 1n+m:
      last_go(m, n)

def last_in(c: B.Block, +x: Nat) -> Yes(M.inside(x, x, B.size(c)) && M.inside(Nat.add(x, A.pred(B.size(c))), x, B.size(c))):
  match c:
    case B.Smelter{}:
      last_go(x, 1n)
    case B.Node{}:
      last_go(x, 0n)
    case B.Conveyor{}:
      last_go(x, 0n)
    case B.Titanium{}:
      last_go(x, 0n)
    case B.Armored{}:
      last_go(x, 0n)
    case B.Plastanium{}:
      last_go(x, 0n)
    case B.Junction{}:
      last_go(x, 0n)
    case B.Bridge{}:
      last_go(x, 0n)
    case B.Phase{}:
      last_go(x, 0n)
    case B.Sorter{}:
      last_go(x, 0n)
    case B.Inverted{}:
      last_go(x, 0n)
    case B.Router{}:
      last_go(x, 0n)
    case B.Distributor{}:
      last_go(x, 1n)
    case B.Overflow{}:
      last_go(x, 0n)
    case B.Underflow{}:
      last_go(x, 0n)
    case B.Unloader{}:
      last_go(x, 0n)
    case B.Driver{}:
      last_go(x, 2n)
    case B.Void{}:
      last_go(x, 0n)

def head_in(+c: B.Block, +x: Nat, +y: Nat, +l: B.Bounds) ->
    Yes(in_bounds(B.widen(l, x, y, B.size(c)), x, y) && in_bounds(B.widen(l, x, y, B.size(c)), Nat.add(x, A.pred(B.size(c))), Nat.add(y, A.pred(B.size(c))))):
  +s = {B.size(c) : Nat}
  +e = {A.pred(s) : Nat}
  +w = {B.widen(l, x, y, s) : B.Bounds}
  +a = {last_in(c, x) : Yes(M.inside(x, x, s) && M.inside(Nat.add(x, e), x, s))}
  +b = {last_in(c, y) : Yes(M.inside(y, y, s) && M.inside(Nat.add(y, e), y, s))}
  Pl.and_i(in_bounds(w, x, y), in_bounds(w, Nat.add(x, e), Nat.add(y, e)),
    widen_new(l, x, y, s, x, y, Pl.and_i(M.inside(x, x, s), M.inside(y, y, s), Pl.and_l(M.inside(x, x, s), M.inside(Nat.add(x, e), x, s), a), Pl.and_l(M.inside(y, y, s), M.inside(Nat.add(y, e), y, s), b))),
    widen_new(l, x, y, s, Nat.add(x, e), Nat.add(y, e), Pl.and_i(M.inside(Nat.add(x, e), x, s), M.inside(Nat.add(y, e), y, s),
      Pl.and_r(M.inside(x, x, s), M.inside(Nat.add(x, e), x, s), a), Pl.and_r(M.inside(y, y, s), M.inside(Nat.add(y, e), y, s), b))))

def least_self(x: Nat) -> {Nat.min(x, x) == x : Nat}:
  match x:
    case 0n:
      {==}
    case 1n+n:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.min(n, n), n, least_self(n))

def most_self(x: Nat) -> {Nat.max(x, x) == x : Nat}:
  match x:
    case 0n:
      {==}
    case 1n+n:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.max(n, n), n, most_self(n))

# One block alone: the box widened by itself.
def alone(+x: Nat, +y: Nat, +s: Nat) -> {B.widen(B.Bounds{x, y, Nat.add(x, s), Nat.add(y, s)}, x, y, s) == B.Bounds{x, y, Nat.add(x, s), Nat.add(y, s)} : B.Bounds}:
  +r = {Nat.add(x, s) : Nat}
  +t = {Nat.add(y, s) : Nat}
  %Equal.sym(Nat, Nat.min(x, x), x, least_self(x)) : {B.Bounds{_, Nat.min(y, y), Nat.max(r, r), Nat.max(t, t)} == B.Bounds{x, y, r, t} : B.Bounds}
  %Equal.sym(Nat, Nat.min(y, y), y, least_self(y)) : {B.Bounds{x, _, Nat.max(r, r), Nat.max(t, t)} == B.Bounds{x, y, r, t} : B.Bounds}
  %Equal.sym(Nat, Nat.max(r, r), r, most_self(r)) : {B.Bounds{x, y, _, Nat.max(t, t)} == B.Bounds{x, y, r, t} : B.Bounds}
  %Equal.sym(Nat, Nat.max(t, t), t, most_self(t)) : {B.Bounds{x, y, r, _} == B.Bounds{x, y, r, t} : B.Bounds}
  {==}

def boxed_all(ts: +List<B.Tile>) -> Yes(boxed(ts, B.bounds(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+c, +x, +y, r, i, o, ls}, Nil{}}:
      +s = {B.size(c) : Nat}
      +e = {A.pred(s) : Nat}
      +l = {B.Bounds{x, y, Nat.add(x, s), Nat.add(y, s)} : B.Bounds}
      Pl.and_i(in_bounds(l, x, y) && in_bounds(l, Nat.add(x, e), Nat.add(y, e)), True{},
        (%alone(x, y, s) : {(in_bounds(_, x, y) && in_bounds(_, Nat.add(x, e), Nat.add(y, e))) == True{} : Bool} head_in(c, x, y, l)), {==})
    case Con{B.Tile{+c, +x, +y, r, i, o, ls}, Con{+u, +us}}:
      +s = {B.size(c) : Nat}
      +e = {A.pred(s) : Nat}
      +l = {B.bounds(u <> us) : B.Bounds}
      Pl.and_i(in_bounds(B.widen(l, x, y, s), x, y) && in_bounds(B.widen(l, x, y, s), Nat.add(x, e), Nat.add(y, e)), boxed(u <> us, B.widen(l, x, y, s)),
        head_in(c, x, y, l), boxed_widen(u <> us, l, x, y, s, boxed_all(u <> us)))

# Every tile under a block is in the box.
def und(ts: +List<B.Tile>, +x: Nat, +y: Nat) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      B.covers(t, x, y) || und(r, x, y)

def lt_last(x: Nat, +u: Nat, +s: Nat, y: Yes(Nat.is_lt(x, Nat.add(u, s)))) -> Yes(Nat.is_le(x, Nat.add(u, A.pred(s)))):
  match s:
    case 0n:
      A.lt_le(x, Nat.add(u, 0n), y)
    case 1n++e:
      PF.lt_succ_e(x, Nat.add(u, e), (%A.add_succ(u, e) : {Nat.is_lt(x, _) == True{} : Bool} y))

def span_in(+l: Nat, +r: Nat, +x: Nat, +u: Nat, +s: Nat, +y: Yes(M.inside(x, u, s)), a: Yes(Nat.is_le(l, u)), b: Yes(Nat.is_lt(Nat.add(u, A.pred(s)), r))) -> Yes(Nat.is_le(l, x) && Nat.is_lt(x, r)):
  Pl.and_i(Nat.is_le(l, x), Nat.is_lt(x, r), A.le_trans(l, u, x, a, Pl.and_l(Nat.is_le(u, x), Nat.is_lt(x, Nat.add(u, s)), y)),
    A.le_lt_trans(x, Nat.add(u, A.pred(s)), r, lt_last(x, u, s, Pl.and_r(Nat.is_le(u, x), Nat.is_lt(x, Nat.add(u, s)), y)), b))

def cover_in(b: B.Bounds, t: B.Tile, +x: Nat, +y: Nat, +m: Yes(tile_in(b, t)), +c: Yes(B.covers(t, x, y))) -> Yes(in_bounds(b, x, y)):
  match b:
    case B.Bounds{+l, +o, +r, +h}:
      match t:
        case B.Tile{+k, +u, +v, rt, i, ot, ls}:
          +s = {B.size(k) : Nat}
          +e = {A.pred(s) : Nat}
          +bb = {B.Bounds{l, o, r, h} : B.Bounds}
          +m1 = {Pl.and_l(in_bounds(bb, u, v), in_bounds(bb, Nat.add(u, e), Nat.add(v, e)), m) : Yes(in_bounds(bb, u, v))}
          +m2 = {Pl.and_r(in_bounds(bb, u, v), in_bounds(bb, Nat.add(u, e), Nat.add(v, e)), m) : Yes(in_bounds(bb, Nat.add(u, e), Nat.add(v, e)))}
          +ue = {Nat.add(u, e) : Nat}
          +ve = {Nat.add(v, e) : Nat}
          Pl.and_i(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(o, y) && Nat.is_lt(y, h),
            span_in(l, r, x, u, s, Pl.and_l(M.inside(x, u, s), M.inside(y, v, s), c),
              Pl.and_l(Nat.is_le(l, u), Nat.is_lt(u, r), Pl.and_l(Nat.is_le(l, u) && Nat.is_lt(u, r), Nat.is_le(o, v) && Nat.is_lt(v, h), m1)),
              Pl.and_r(Nat.is_le(l, ue), Nat.is_lt(ue, r), Pl.and_l(Nat.is_le(l, ue) && Nat.is_lt(ue, r), Nat.is_le(o, ve) && Nat.is_lt(ve, h), m2))),
            span_in(o, h, y, v, s, Pl.and_r(M.inside(x, u, s), M.inside(y, v, s), c),
              Pl.and_l(Nat.is_le(o, v), Nat.is_lt(v, h), Pl.and_r(Nat.is_le(l, u) && Nat.is_lt(u, r), Nat.is_le(o, v) && Nat.is_lt(v, h), m1)),
              Pl.and_r(Nat.is_le(o, ve), Nat.is_lt(ve, h), Pl.and_r(Nat.is_le(l, ue) && Nat.is_lt(ue, r), Nat.is_le(o, ve) && Nat.is_lt(ve, h), m2))))

def und_in(ts: +List<B.Tile>, +b: B.Bounds, +x: Nat, +y: Nat, +m: Yes(boxed(ts, b)), c: Yes(und(ts, x, y))) -> Yes(in_bounds(b, x, y)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(in_bounds(b, x, y)), A.false_true(c))
    case Con{+t, +r}:
      either(B.covers(t, x, y), und(r, x, y), Yes(in_bounds(b, x, y)), c,
        +a => cover_in(b, t, x, y, Pl.and_l(tile_in(b, t), boxed(r, b), m), a),
        a => und_in(r, b, x, y, Pl.and_r(tile_in(b, t), boxed(r, b), m), a))

def on_und(ts: +List<B.Tile>, +node: Bool, +x: Nat, +y: Nat, c: Yes(on_k(ts, node, x, y))) -> Yes(und(ts, x, y)):
  match ts:
    case Nil{}:
      c
    case Con{+t, +r}:
      either(is_k(node, t) && B.covers(t, x, y), on_k(r, node, x, y), Yes(und(t <> r, x, y)), c,
        a => PF.or_l(B.covers(t, x, y), und(r, x, y), Pl.and_r(is_k(node, t), B.covers(t, x, y), a)),
        a => PF.or_r(B.covers(t, x, y), und(r, x, y), on_und(r, node, x, y, a)))

def off_und(ts: +List<B.Tile>, +node: Bool, +x: Nat, +y: Nat, c: Yes(off_k(ts, node, x, y))) -> Yes(und(ts, x, y)):
  match ts:
    case Nil{}:
      c
    case Con{+t, +r}:
      either(Bool.not(is_k(node, t)) && B.covers(t, x, y), off_k(r, node, x, y), Yes(und(t <> r, x, y)), c,
        a => PF.or_l(B.covers(t, x, y), und(r, x, y), Pl.and_r(Bool.not(is_k(node, t)), B.covers(t, x, y), a)),
        a => PF.or_r(B.covers(t, x, y), und(r, x, y), off_und(r, node, x, y, a)))

# The same on the site, where everything stands 4 further.
def kind_shift(node: Bool, -c: B.Block, -x: Nat, -y: Nat, -r: Game.Rot, -i: Maybe<&2, M.Item>, -o: Maybe<&2, Game.Link>, -ls: +List<Game.Link>) ->
    {is_k(node, B.Tile{c, 4n+x, 4n+y, r, i, B.shift_to(o), B.shift_links(ls)}) == is_k(node, B.Tile{c, x, y, r, i, o, ls}) : Bool}:
  match node:
    case True{}:
      {==}
    case False{}:
      {==}

def on_shift(ts: +List<B.Tile>, +node: Bool, +x: Nat, +y: Nat) -> {on_k(B.shift(ts), node, 4n+x, 4n+y) == on_k(ts, node, x, y) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+c, +u, +v, +r, +i, +o, +ls}, +rest}:
      +t = {B.Tile{c, u, v, r, i, o, ls} : B.Tile}
      +s = {B.Tile{c, 4n+u, 4n+v, r, i, B.shift_to(o), B.shift_links(ls)} : B.Tile}
      %Equal.sym(Bool, is_k(node, s), is_k(node, t), kind_shift(node, c, u, v, r, i, o, ls)) :
        {((_ && B.covers(t, x, y)) || on_k(B.shift(rest), node, 4n+x, 4n+y)) == on_k(t <> rest, node, x, y) : Bool}
      Equal.cong(Bool, Bool, z => (is_k(node, t) && B.covers(t, x, y)) || z, on_k(B.shift(rest), node, 4n+x, 4n+y), on_k(rest, node, x, y), on_shift(rest, node, x, y))

def off_shift(ts: +List<B.Tile>, +node: Bool, +x: Nat, +y: Nat) -> {off_k(B.shift(ts), node, 4n+x, 4n+y) == off_k(ts, node, x, y) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+c, +u, +v, +r, +i, +o, +ls}, +rest}:
      +t = {B.Tile{c, u, v, r, i, o, ls} : B.Tile}
      +s = {B.Tile{c, 4n+u, 4n+v, r, i, B.shift_to(o), B.shift_links(ls)} : B.Tile}
      %Equal.sym(Bool, is_k(node, s), is_k(node, t), kind_shift(node, c, u, v, r, i, o, ls)) :
        {((Bool.not(_) && B.covers(t, x, y)) || off_k(B.shift(rest), node, 4n+x, 4n+y)) == off_k(t <> rest, node, x, y) : Bool}
      Equal.cong(Bool, Bool, z => (Bool.not(is_k(node, t)) && B.covers(t, x, y)) || z, off_k(B.shift(rest), node, 4n+x, 4n+y), off_k(rest, node, x, y), off_shift(rest, node, x, y))

def node_cold(b: B.Block, y: Yes(B.is_node(b))) -> Yes(Bool.not(PF.smelts(b))):
  match b:
    case B.Smelter{}:
      y
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def kind_of(node: Bool, b: B.Block) -> Bool:
  match node:
    case True{}:
      B.is_node(b)
    case False{}:
      PF.smelts(b)

def port_kind(b: B.Block, node: Bool, y: Yes(B.is_port(b))) -> Yes(Bool.not(kind_of(node, b))):
  match b node:
    case B.Smelter{} True{}:
      {==}
    case B.Smelter{} False{}:
      y
    case B.Node{} True{}:
      y
    case B.Node{} False{}:
      {==}
    case B.Conveyor{} True{}:
      {==}
    case B.Conveyor{} False{}:
      {==}
    case B.Titanium{} True{}:
      {==}
    case B.Titanium{} False{}:
      {==}
    case B.Armored{} True{}:
      {==}
    case B.Armored{} False{}:
      {==}
    case B.Plastanium{} True{}:
      {==}
    case B.Plastanium{} False{}:
      {==}
    case B.Junction{} True{}:
      {==}
    case B.Junction{} False{}:
      {==}
    case B.Bridge{} True{}:
      {==}
    case B.Bridge{} False{}:
      {==}
    case B.Phase{} True{}:
      {==}
    case B.Phase{} False{}:
      {==}
    case B.Sorter{} True{}:
      {==}
    case B.Sorter{} False{}:
      {==}
    case B.Inverted{} True{}:
      {==}
    case B.Inverted{} False{}:
      {==}
    case B.Router{} True{}:
      {==}
    case B.Router{} False{}:
      {==}
    case B.Distributor{} True{}:
      {==}
    case B.Distributor{} False{}:
      {==}
    case B.Overflow{} True{}:
      {==}
    case B.Overflow{} False{}:
      {==}
    case B.Underflow{} True{}:
      {==}
    case B.Underflow{} False{}:
      {==}
    case B.Unloader{} True{}:
      {==}
    case B.Unloader{} False{}:
      {==}
    case B.Driver{} True{}:
      {==}
    case B.Driver{} False{}:
      {==}
    case B.Void{} True{}:
      {==}
    case B.Void{} False{}:
      {==}

def port_off(t: B.Tile, node: Bool, y: Yes(B.is_port(B.block_of(t)))) -> Yes(Bool.not(is_k(node, t))):
  match t node:
    case B.Tile{b, u, v, r, i, o, ls} True{}:
      port_kind(b, True{}, y)
    case B.Tile{b, u, v, r, i, o, ls} False{}:
      port_kind(b, False{}, y)

# A node stands on no smelter's tile.
def node_off(ts: +List<B.Tile>, +x: Nat, +y: Nat, c: Yes(on_k(ts, True{}, x, y))) -> Yes(off_k(ts, False{}, x, y)):
  match ts:
    case Nil{}:
      c
    case Con{+t, +r}:
      +a = {Bool.not(PF.sm(t)) && B.covers(t, x, y) : Bool}
      either(PF.nd(t) && B.covers(t, x, y), on_k(r, True{}, x, y), Yes(off_k(t <> r, False{}, x, y)), c,
        +m => PF.or_l(a, off_k(r, False{}, x, y), Pl.and_i(Bool.not(PF.sm(t)), B.covers(t, x, y), node_cold(B.block_of(t), Pl.and_l(PF.nd(t), B.covers(t, x, y), m)),
          Pl.and_r(PF.nd(t), B.covers(t, x, y), m))),
        m => PF.or_r(a, off_k(r, False{}, x, y), node_off(r, x, y, m)))

# The block of a port is neither smelter nor node.
def spot_port(s: Maybe<&2, B.Spot>) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{B.Spot{k, t}}:
      B.is_port(B.block_of(t))

def spot_go(c: Bool, +t: B.Tile, +k: Nat, +rest: Bool, +node: Bool, +x: Nat, +y: Nat, -f: Unit -> Maybe<&2, B.Spot>, e: {B.covers(t, x, y) == c : Bool},
    p: Yes(spot_port(B.hit(c, k, t, f))), g: Yes(spot_port(f(Unit{}))) -> Yes(rest)) -> Yes((Bool.not(is_k(node, t)) && B.covers(t, x, y)) || rest):
  match c:
    case True{}:
      PF.or_l(Bool.not(is_k(node, t)) && B.covers(t, x, y), rest, Pl.and_i(Bool.not(is_k(node, t)), B.covers(t, x, y), port_off(t, node, p), e))
    case False{}:
      PF.or_r(Bool.not(is_k(node, t)) && B.covers(t, x, y), rest, g(p))

def spot_off(ts: +List<B.Tile>, +k: Nat, +node: Bool, +x: Nat, +y: Nat, p: Yes(spot_port(B.find(ts, k, x, y)))) -> Yes(off_k(ts, node, x, y)):
  match ts:
    case Nil{}:
      p
    case Con{+t, +r}:
      spot_go(B.covers(t, x, y), t, k, off_k(r, node, x, y), node, x, y, u => B.find(r, 1n+k, x, y), {==}, p, z => spot_off(r, 1n+k, node, x, y, z))

def in_spot(s: Maybe<&2, B.Spot>, +b: B.Bounds, +u: Nat, +v: Nat, +e: Game.Rot, +i: M.Item, +q: Rate.Rate, y: Yes(B.inlet_at(s, b, u, v, e, i, q))) -> Yes(spot_port(s)):
  match s:
    case None{}:
      y
    case Some{B.Spot{k, B.Tile{+c, x, z, r, g, o, ls}}}:
      Pl.and_l(B.is_port(c), B.looks_out(b, u, v, e) && (B.is_input(i) && Rate.is_le(q, B.carries(c))), y)

def out_spot(s: Maybe<&2, B.Spot>, +b: B.Bounds, +u: Nat, +v: Nat, +e: Game.Rot, y: Yes(B.outlet_at(s, b, u, v, e))) -> Yes(spot_port(s)):
  match s:
    case None{}:
      y
    case Some{B.Spot{k, B.Tile{+c, x, z, +r, g, o, ls}}}:
      Pl.and_l(B.is_port(c), B.looks_out(b, u, v, e) && (Bool.not(B.is_belt(c)) || P.same_rot(r, e)), y)

# ---- From places to cells ----

def le_drop(l: Nat, +a: Nat, +b: Nat, y: Yes(Nat.is_le(Nat.add(l, a), Nat.add(l, b)))) -> Yes(Nat.is_le(a, b)):
  match l:
    case 0n:
      y
    case 1n+n:
      le_drop(n, a, b, y)

# Place x is column 1 + d of a box from l to r.
def At(-l: Nat, -x: Nat) -> Type:
  &d: Nat -> {Nat.add(l, 1n+d) == 1n+x : Nat}

def at_go(+l: Nat, +x: Nat, s: (&d: Nat -> {Nat.add(l, d) == x : Nat})) -> At(l, x):
  (+d, e) = s
  (d, Equal.trans(Nat, Nat.add(l, 1n+d), 1n+Nat.add(l, d), 1n+x, A.add_succ(l, d), A.succ_cong(Nat.add(l, d), x, e)))

def at_col(+l: Nat, +x: Nat, y: Yes(Nat.is_le(l, x))) -> At(l, x):
  at_go(l, x, A.le_diff(l, x, y))

def col_le(+l: Nat, +r: Nat, +x: Nat, +d: Nat, +e: {Nat.add(l, 1n+d) == 1n+x : Nat}, y: Yes(Nat.is_le(l, r)), z: Yes(Nat.is_lt(x, r))) -> Yes(Nat.is_le(1n+d, Nat.sub(r, l))):
  le_drop(l, 1n+d, Nat.sub(r, l),
    (%Equal.sym(Nat, Nat.add(l, Nat.sub(r, l)), r, A.add_sub_of_le(l, r, y)) : {Nat.is_le(Nat.add(l, 1n+d), _) == True{} : Bool}
     %Equal.sym(Nat, Nat.add(l, 1n+d), 1n+x, e) : {Nat.is_le(_, r) == True{} : Bool}
     A.succ_le_of_lt(x, r, z)))

def col_low(+l: Nat, +r: Nat, +x: Nat, +d: Nat, +e: {Nat.add(l, 1n+d) == 1n+x : Nat}, y: Yes(Nat.is_le(l, r)), z: Yes(Nat.is_lt(1n+x, r))) -> Yes(Nat.is_le(2n+d, Nat.sub(r, l))):
  le_drop(l, 2n+d, Nat.sub(r, l),
    (%Equal.sym(Nat, Nat.add(l, Nat.sub(r, l)), r, A.add_sub_of_le(l, r, y)) : {Nat.is_le(Nat.add(l, 2n+d), _) == True{} : Bool}
     %Equal.sym(Nat, Nat.add(l, 2n+d), 1n+Nat.add(l, 1n+d), A.add_succ(l, 1n+d)) : {Nat.is_le(_, r) == True{} : Bool}
     %Equal.sym(Nat, Nat.add(l, 1n+d), 1n+x, e) : {Nat.is_le(1n+_, r) == True{} : Bool}
     A.succ_le_of_lt(1n+x, r, z)))

def col_last(+l: Nat, +r: Nat, +x: Nat, +d: Nat, +e: {Nat.add(l, 1n+d) == 1n+x : Nat}, +y: Yes(Nat.is_le(l, r)), z: Yes(Nat.is_lt(x, r)), q: Yes(Nat.is_le(r, 1n+x))) ->
    Yes(Nat.is_eq(1n+d, Nat.sub(r, l))):
  A.is_eq_of_eq(1n+d, Nat.sub(r, l), A.le_antisym(1n+d, Nat.sub(r, l), col_le(l, r, x, d, e, y, z),
    le_drop(l, Nat.sub(r, l), 1n+d,
      (%Equal.sym(Nat, Nat.add(l, Nat.sub(r, l)), r, A.add_sub_of_le(l, r, y)) : {Nat.is_le(_, Nat.add(l, 1n+d)) == True{} : Bool}
       %Equal.sym(Nat, Nat.add(l, 1n+d), 1n+x, e) : {Nat.is_le(r, _) == True{} : Bool}
       q))))

def col_first(+l: Nat, +x: Nat, +d: Nat, +e: {Nat.add(l, 1n+d) == 1n+x : Nat}, q: Yes(Nat.is_le(x, l))) -> Yes(Nat.is_eq(1n+d, 1n)):
  A.is_eq_of_eq(1n+d, 1n, A.le_antisym(1n+d, 1n, le_drop(l, 1n+d, 1n,
      (%Equal.sym(Nat, Nat.add(l, 1n+d), 1n+x, e) : {Nat.is_le(_, Nat.add(l, 1n)) == True{} : Bool}
       %Equal.sym(Nat, Nat.add(l, 1n), 1n+l, PF.add_one(l)) : {Nat.is_le(1n+x, _) == True{} : Bool}
       q)), A.zero_le(d)))

def rim_at(+l: Nat, +o: Nat, +r: Nat, +t: Nat, +x: Nat, +y: Nat, +d: Nat, +e: Nat, +p: {Nat.add(l, 1n+d) == 1n+x : Nat}, +q: {Nat.add(o, 1n+e) == 1n+y : Nat}, side: Game.Rot,
    +lx: Yes(Nat.is_le(l, r)), +ly: Yes(Nat.is_le(o, t)), +rx: Yes(Nat.is_lt(x, r)), +ry: Yes(Nat.is_lt(y, t)), k: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, side))) ->
    Yes(on_rim(Nat.sub(r, l), Nat.sub(t, o), Cell{1n+d, 1n+e})):
  match side:
    case Game.East{}:
      PF.or_l(Nat.is_eq(1n+d, 1n) || Nat.is_eq(1n+d, Nat.sub(r, l)), Nat.is_eq(1n+e, 1n) || Nat.is_eq(1n+e, Nat.sub(t, o)), PF.or_r(Nat.is_eq(1n+d, 1n), Nat.is_eq(1n+d, Nat.sub(r, l)), col_last(l, r, x, d, p, lx, rx, k)))
    case Game.North{}:
      PF.or_r(Nat.is_eq(1n+d, 1n) || Nat.is_eq(1n+d, Nat.sub(r, l)), Nat.is_eq(1n+e, 1n) || Nat.is_eq(1n+e, Nat.sub(t, o)), PF.or_r(Nat.is_eq(1n+e, 1n), Nat.is_eq(1n+e, Nat.sub(t, o)), col_last(o, t, y, e, q, ly, ry, k)))
    case Game.West{}:
      PF.or_l(Nat.is_eq(1n+d, 1n) || Nat.is_eq(1n+d, Nat.sub(r, l)), Nat.is_eq(1n+e, 1n) || Nat.is_eq(1n+e, Nat.sub(t, o)), PF.or_l(Nat.is_eq(1n+d, 1n), Nat.is_eq(1n+d, Nat.sub(r, l)), col_first(l, x, d, p, k)))
    case Game.South{}:
      PF.or_r(Nat.is_eq(1n+d, 1n) || Nat.is_eq(1n+d, Nat.sub(r, l)), Nat.is_eq(1n+e, 1n) || Nat.is_eq(1n+e, Nat.sub(t, o)), PF.or_l(Nat.is_eq(1n+e, 1n), Nat.is_eq(1n+e, Nat.sub(t, o)), col_first(o, y, e, q, k)))

# ---- The drawing of a design ----

def box_w(+tiles: +List<B.Tile>) -> Nat:
  PF.wide_side(Pl.X{}, B.bounds(tiles))

def box_h(+tiles: +List<B.Tile>) -> Nat:
  PF.wide_side(Pl.Y{}, B.bounds(tiles))

# The site place just left of the box, and just below it.
def base_x(+tiles: +List<B.Tile>) -> Nat:
  3n+PF.lo(Pl.X{}, B.bounds(tiles))

def base_y(+tiles: +List<B.Tile>) -> Nat:
  3n+PF.lo(Pl.Y{}, B.bounds(tiles))

# The cells where smelters have their lower left tile.
def drawing(+tiles: +List<B.Tile>) -> +List<Cell>:
  gather(cells(A.pred(box_w(tiles)), A.pred(box_h(tiles))), B.shift(tiles), base_x(tiles), base_y(tiles), Nil{})

def node_in(+tiles: +List<B.Tile>, c: Cell) -> Bool:
  match c:
    case Cell{i, j}:
      on_k(B.shift(tiles), True{}, Nat.add(base_x(tiles), i), Nat.add(base_y(tiles), j))

def triple_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, c: Cell) -> Bool:
  match c:
    case Cell{i, j}:
      triple(ins, os, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), i)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), j)))

def triples(cs: +List<Cell>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> +List<Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      keep(triple_in(tiles, ins, os, c), c, triples(r, tiles, ins, os))

def touch_each(vs: +List<Cell>, +tiles: +List<B.Tile>, +full: +List<Cell>) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      (Bool.not(node_in(tiles, v)) || all_settled(drawing(tiles), box_w(tiles), box_h(tiles), drawing(tiles), v, full)) && touch_each(r, tiles, full)

# The flow fact. For every node v: each smelter touches a tile that is neither
# smelter nor v, and if it touches only one, that tile touches another such
# tile or takes coal and sand in and lets silicon out all by itself.
def touches(d: B.Design) -> Bool:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, +ins, +os, grid}:
      touch_each(cells(box_w(tiles), box_h(tiles)), tiles, triples(cells(box_w(tiles), box_h(tiles)), tiles, ins, os))

def touch_at(vs: +List<Cell>, +tiles: +List<B.Tile>, +full: +List<Cell>, +v: Cell, +n: Yes(node_in(tiles, v)), y: Yes(has(vs, v)), +t: Yes(touch_each(vs, tiles, full))) ->
    Yes(all_settled(drawing(tiles), box_w(tiles), box_h(tiles), drawing(tiles), v, full)):
  match vs:
    case Nil{}:
      Empty.absurd(Yes(all_settled(drawing(tiles), box_w(tiles), box_h(tiles), drawing(tiles), v, full)), A.false_true(y))
    case Con{+b, +r}:
      +g = {Bool.not(node_in(tiles, b)) || all_settled(drawing(tiles), box_w(tiles), box_h(tiles), drawing(tiles), b, full) : Bool}
      either(same(b, v), has(r, v), Yes(all_settled(drawing(tiles), box_w(tiles), box_h(tiles), drawing(tiles), v, full)), y,
        e => second(node_in(tiles, v), all_settled(drawing(tiles), box_w(tiles), box_h(tiles), drawing(tiles), v, full),
          (%same_eq(b, v, e) : {(Bool.not(node_in(tiles, _)) || all_settled(drawing(tiles), box_w(tiles), box_h(tiles), drawing(tiles), _, full)) == True{} : Bool}
           Pl.and_l(g, touch_each(r, tiles, full), t)), n),
        e => touch_at(r, tiles, full, v, n, e, Pl.and_r(g, touch_each(r, tiles, full), t)))

def no_keep(b: Bool, -c: Cell, -r: +List<Cell>, no: Yes(b) -> Empty) -> {keep(b, c, r) == r : +List<Cell>}:
  match b:
    case True{}:
      Empty.absurd({c <> r == r : +List<Cell>}, no({==}))
    case False{}:
      {==}

def triple_no(c: Cell, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +w: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +y: Yes(triple_in(tiles, ins, os, c))) -> Empty:
  match c:
    case Cell{+i, +j}:
      no_triple(tiles, ins, os, a, B.bounds(tiles), ok, ov, w, h, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), i)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), j)), y)

def triples_nil(cs: +List<Cell>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +w: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles))))) ->
    {triples(cs, tiles, ins, os) == Nil{} : +List<Cell>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      Equal.trans(+List<Cell>, keep(triple_in(tiles, ins, os, c), c, triples(r, tiles, ins, os)), triples(r, tiles, ins, os), Nil{},
        no_keep(triple_in(tiles, ins, os, c), c, triples(r, tiles, ins, os), +y => triple_no(c, tiles, ins, os, a, ok, ov, w, h, y)), triples_nil(r, tiles, ins, os, a, ok, ov, w, h))

# ---- A port has a free cell on the rim ----

def Rim(-tiles: +List<B.Tile>, -v: Cell, -x: Nat, -y: Nat) -> Type:
  &d: Nat -> (&e: Nat -> ({Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), 1n+d) == 1n+x : Nat} & ({Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), 1n+e) == 1n+y : Nat} &
    (Yes(way(box_w(tiles), box_h(tiles), drawing(tiles), v, Cell{1n+d, 1n+e})) & Yes(has(cells(box_w(tiles), box_h(tiles)), Cell{1n+d, 1n+e}))))))

def off_site(+tiles: +List<B.Tile>, +l: Nat, +o: Nat, +node: Bool, +x: Nat, +y: Nat, +i: Nat, +j: Nat, p: {Nat.add(l, i) == 1n+x : Nat}, q: {Nat.add(o, j) == 1n+y : Nat},
    f: Yes(off_k(tiles, node, x, y))) -> Yes(off_k(B.shift(tiles), node, Nat.add(3n+l, i), Nat.add(3n+o, j))):
  %Equal.sym(Nat, Nat.add(l, i), 1n+x, p) : {off_k(B.shift(tiles), node, 3n+_, 3n+Nat.add(o, j)) == True{} : Bool}
  %Equal.sym(Nat, Nat.add(o, j), 1n+y, q) : {off_k(B.shift(tiles), node, 4n+x, 3n+_) == True{} : Bool}
  PF.fro(off_k(B.shift(tiles), node, 4n+x, 4n+y), off_k(tiles, node, x, y), off_shift(tiles, node, x, y), f)

def on_site(+tiles: +List<B.Tile>, +l: Nat, +o: Nat, +node: Bool, +x: Nat, +y: Nat, +i: Nat, +j: Nat, p: {Nat.add(l, i) == 1n+x : Nat}, q: {Nat.add(o, j) == 1n+y : Nat},
    f: Yes(on_k(tiles, node, x, y))) -> Yes(on_k(B.shift(tiles), node, Nat.add(3n+l, i), Nat.add(3n+o, j))):
  %Equal.sym(Nat, Nat.add(l, i), 1n+x, p) : {on_k(B.shift(tiles), node, 3n+_, 3n+Nat.add(o, j)) == True{} : Bool}
  %Equal.sym(Nat, Nat.add(o, j), 1n+y, q) : {on_k(B.shift(tiles), node, 4n+x, 3n+_) == True{} : Bool}
  PF.fro(on_k(B.shift(tiles), node, 4n+x, 4n+y), on_k(tiles, node, x, y), on_shift(tiles, node, x, y), f)

def drawn(+tiles: +List<B.Tile>) -> Yes(every(drawing(tiles), B.shift(tiles), base_x(tiles), base_y(tiles))):
  every_gather(cells(A.pred(box_w(tiles)), A.pred(box_h(tiles))), B.shift(tiles), base_x(tiles), base_y(tiles), Nil{}, {==})

def lt_ends(+l: Nat, +x: Nat, +r: Nat, y: Yes(Nat.is_le(l, x)), z: Yes(Nat.is_lt(x, r))) -> Yes(Nat.is_le(l, r)):
  A.lt_le(l, r, A.le_lt_trans(l, x, r, y, z))

def in_parts(b: B.Bounds, +x: Nat, +y: Nat, +m: Yes(in_bounds(b, x, y))) ->
    (Yes(Nat.is_le(PF.lo(Pl.X{}, b), x)) & Yes(Nat.is_lt(x, PF.hi(Pl.X{}, b)))) & (Yes(Nat.is_le(PF.lo(Pl.Y{}, b), y)) & Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, b)))):
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      +a = {Pl.and_l(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(o, y) && Nat.is_lt(y, t), m) : Yes(Nat.is_le(l, x) && Nat.is_lt(x, r))}
      +c = {Pl.and_r(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(o, y) && Nat.is_lt(y, t), m) : Yes(Nat.is_le(o, y) && Nat.is_lt(y, t))}
      ((Pl.and_l(Nat.is_le(l, x), Nat.is_lt(x, r), a), Pl.and_r(Nat.is_le(l, x), Nat.is_lt(x, r), a)), (Pl.and_l(Nat.is_le(o, y), Nat.is_lt(y, t), c), Pl.and_r(Nat.is_le(o, y), Nat.is_lt(y, t), c)))

def rim_box(b: B.Bounds, +x: Nat, +y: Nat, +d: Nat, +e: Nat, +side: Game.Rot, +p: {Nat.add(PF.lo(Pl.X{}, b), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, b), 1n+e) == 1n+y : Nat},
    +lx: Yes(Nat.is_le(PF.lo(Pl.X{}, b), PF.hi(Pl.X{}, b))), +ly: Yes(Nat.is_le(PF.lo(Pl.Y{}, b), PF.hi(Pl.Y{}, b))), +rx: Yes(Nat.is_lt(x, PF.hi(Pl.X{}, b))), +ry: Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, b))),
    k: Yes(B.looks_out(b, x, y, side))) -> Yes(on_rim(PF.wide_side(Pl.X{}, b), PF.wide_side(Pl.Y{}, b), Cell{1n+d, 1n+e})):
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      rim_at(l, o, r, t, x, y, d, e, p, q, side, lx, ly, rx, ry, k)

def port_go(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +v: Cell, +n: Yes(node_in(tiles, v)), +x: Nat, +y: Nat, +side: Game.Rot,
    +f0: Yes(off_k(tiles, False{}, x, y)), +f1: Yes(off_k(tiles, True{}, x, y)), +k: Yes(B.looks_out(B.bounds(tiles), x, y, side)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +d: Nat, +e: Nat, +p: {Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), 1n+e) == 1n+y : Nat}) -> Rim(tiles, v, x, y):
  +b = {B.bounds(tiles) : B.Bounds}
  +l = {PF.lo(Pl.X{}, b) : Nat}
  +o = {PF.lo(Pl.Y{}, b) : Nat}
  +r = {PF.hi(Pl.X{}, b) : Nat}
  +t = {PF.hi(Pl.Y{}, b) : Nat}
  +us = {B.shift(tiles) : +List<B.Tile>}
  +lx = {lt_ends(l, x, r, x1, x2) : Yes(Nat.is_le(l, r))}
  +ly = {lt_ends(o, y, t, y1, y2) : Yes(Nat.is_le(o, t))}
  +c = {Cell{1n+d, 1n+e} : Cell}
  +ss = {drawing(tiles) : +List<Cell>}
  +w = {box_w(tiles) : Nat}
  +h = {box_h(tiles) : Nat}
  +dw = {col_le(l, r, x, d, p, lx, x2) : Yes(Nat.is_le(1n+d, w))}
  +eh = {col_le(o, t, y, e, q, ly, y2) : Yes(Nat.is_le(1n+e, h))}
  +g0 = {off_site(tiles, l, o, False{}, x, y, 1n+d, 1n+e, p, q, f0) : Yes(off_k(us, False{}, Nat.add(3n+l, 1n+d), Nat.add(3n+o, 1n+e)))}
  +g1 = {off_site(tiles, l, o, True{}, x, y, 1n+d, 1n+e, p, q, f1) : Yes(off_k(us, True{}, Nat.add(3n+l, 1n+d), Nat.add(3n+o, 1n+e)))}
  (d, (e, (p, (q, (Pl.and_i(free(w, h, ss, v, c), on_rim(w, h, c),
      Pl.and_i(in_box(w, h, c), Bool.not(taken(ss, c)) && Bool.not(same(v, c)),
        Pl.and_i(Nat.is_lt(0n, 1n+d) && Nat.is_le(1n+d, w), Nat.is_lt(0n, 1n+e) && Nat.is_le(1n+e, h), dw, eh),
        Pl.and_i(Bool.not(taken(ss, c)), Bool.not(same(v, c)),
          Pl.not_i(taken(ss, c), m => one_kind(us, False{}, Nat.add(3n+l, 1n+d), Nat.add(3n+o, 1n+e), a, taken_on(ss, us, 3n+l, 3n+o, 1n+d, 1n+e, drawn(tiles), m), g0)),
          Pl.not_i(same(v, c), m => one_kind(us, True{}, Nat.add(3n+l, 1n+d), Nat.add(3n+o, 1n+e), a,
            (%same_eq(v, c, m) : {node_in(tiles, _) == True{} : Bool} n), g1)))),
      rim_box(b, x, y, d, e, side, p, q, lx, ly, x2, y2, k)),
    in_cells(w, h, 1n+d, 1n+e, {==}, dw, {==}, eh))))))

def port_cols(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +v: Cell, +n: Yes(node_in(tiles, v)), +x: Nat, +y: Nat, +side: Game.Rot,
    +f0: Yes(off_k(tiles, False{}, x, y)), +f1: Yes(off_k(tiles, True{}, x, y)), +k: Yes(B.looks_out(B.bounds(tiles), x, y, side)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    c1: At(PF.lo(Pl.X{}, B.bounds(tiles)), x), c2: At(PF.lo(Pl.Y{}, B.bounds(tiles)), y)) -> Rim(tiles, v, x, y):
  (+d, p) = c1
  (+e, q) = c2
  port_go(tiles, a, v, n, x, y, side, f0, f1, k, x1, x2, y1, y2, d, e, p, q)

def port_in(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +v: Cell, +n: Yes(node_in(tiles, v)), +x: Nat, +y: Nat, +side: Game.Rot,
    +f0: Yes(off_k(tiles, False{}, x, y)), +f1: Yes(off_k(tiles, True{}, x, y)), +k: Yes(B.looks_out(B.bounds(tiles), x, y, side)),
    m: (Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)) & Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles))))) &
      (Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)) & Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))))) -> Rim(tiles, v, x, y):
  (gx, gy) = m
  (+x1, x2) = gx
  (+y1, y2) = gy
  port_cols(tiles, a, v, n, x, y, side, f0, f1, k, x1, x2, y1, y2, at_col(PF.lo(Pl.X{}, B.bounds(tiles)), x, x1), at_col(PF.lo(Pl.Y{}, B.bounds(tiles)), y, y1))

def port_rim(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +v: Cell, +n: Yes(node_in(tiles, v)), +x: Nat, +y: Nat, +side: Game.Rot,
    +sp: Yes(spot_port(B.find(tiles, 0n, x, y))), +k: Yes(B.looks_out(B.bounds(tiles), x, y, side))) -> Rim(tiles, v, x, y):
  +f0 = {spot_off(tiles, 0n, False{}, x, y, sp) : Yes(off_k(tiles, False{}, x, y))}
  port_in(tiles, a, v, n, x, y, side, f0, spot_off(tiles, 0n, True{}, x, y, sp), k,
    in_parts(B.bounds(tiles), x, y, und_in(tiles, B.bounds(tiles), x, y, boxed_all(tiles), off_und(tiles, False{}, x, y, f0))))

def same_place(+l: Nat, +x: Nat, +u: Nat, +d: Nat, +f: Nat, p: {Nat.add(l, 1n+d) == 1n+x : Nat}, q: {Nat.add(l, 1n+f) == 1n+u : Nat}, +e: {d == f : Nat}) -> Yes(Nat.is_eq(x, u)):
  A.is_eq_of_eq(x, u, A.succ_inj(x, u, Equal.trans(Nat, 1n+x, Nat.add(l, 1n+d), 1n+u, Equal.sym(Nat, Nat.add(l, 1n+d), 1n+x, p),
    Equal.trans(Nat, Nat.add(l, 1n+d), Nat.add(l, 1n+f), 1n+u, Equal.cong(Nat, Nat, z => Nat.add(l, 1n+z), d, f, e), q))))

# Ports on two tiles give two cells.
def rims_two(+tiles: +List<B.Tile>, +v: Cell, +x: Nat, +y: Nat, +u: Nat, +z: Nat, +n: Yes(Bool.not(at_place(x, y, u, z))), r1: Rim(tiles, v, x, y), r2: Rim(tiles, v, u, z)) ->
    Yes(Nat.is_le(2n, len(rims(cells(box_w(tiles), box_h(tiles)), box_w(tiles), box_h(tiles), drawing(tiles), v)))):
  (+d, s1) = r1
  (+e, s2) = s1
  (+p, s3) = s2
  (+q, s4) = s3
  (+g, m) = s4
  (+f, t1) = r2
  (+c, t2) = t1
  (+i, t3) = t2
  (+j, t4) = t3
  (+k, o) = t4
  rim_two(cells(box_w(tiles), box_h(tiles)), box_w(tiles), box_h(tiles), drawing(tiles), v, Cell{1n+d, 1n+e}, Cell{1n+f, 1n+c}, m, o,
    Pl.not_i(same(Cell{1n+d, 1n+e}, Cell{1n+f, 1n+c}), +s => Pl.not_yes(at_place(x, y, u, z), n, Pl.and_i(Nat.is_eq(x, u), Nat.is_eq(y, z),
      same_place(PF.lo(Pl.X{}, B.bounds(tiles)), x, u, d, f, p, i, PF.same_nat(d, f, Pl.and_l(Nat.is_eq(d, f), Nat.is_eq(e, c), s))),
      same_place(PF.lo(Pl.Y{}, B.bounds(tiles)), y, z, e, c, q, j, PF.same_nat(e, c, Pl.and_r(Nat.is_eq(d, f), Nat.is_eq(e, c), s)))))), g, k)

# ---- The smelters of a design fit its cells ----

def seat_has(cs: +List<Cell>, +t: B.Tile, +p: Nat, +q: Nat, +c: Cell, y: Yes(has(cs, c)), +k: Yes(corner(t, p, q, c))) -> Yes(seated(cs, t, p, q)):
  match cs:
    case Nil{}:
      y
    case Con{+b, +r}:
      either(same(b, c), has(r, c), Yes(seated(b <> r, t, p, q)), y,
        e => PF.or_l(corner(t, p, q, b), seated(r, t, p, q), (%Equal.sym(Cell, b, c, same_eq(b, c, e)) : {corner(t, p, q, _) == True{} : Bool} k)),
        e => PF.or_r(corner(t, p, q, b), seated(r, t, p, q), seat_has(r, t, p, q, c, e, k)))

def low_le(+d: Nat, w: Nat, y: Yes(Nat.is_le(2n+d, w))) -> Yes(Nat.is_le(1n+d, A.pred(w))):
  match w:
    case 0n:
      y
    case 1n+n:
      y

def smelt_seat(+b: B.Bounds, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +o: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +c: B.Block, +s: Yes(PF.smelts(c)),
    +lx: Yes(Nat.is_le(PF.lo(Pl.X{}, b), PF.hi(Pl.X{}, b))), +ly: Yes(Nat.is_le(PF.lo(Pl.Y{}, b), PF.hi(Pl.Y{}, b))),
    +rx: Yes(Nat.is_lt(1n+x, PF.hi(Pl.X{}, b))), +ry: Yes(Nat.is_lt(1n+y, PF.hi(Pl.Y{}, b))), +d: Nat, +e: Nat,
    +p: {Nat.add(PF.lo(Pl.X{}, b), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, b), 1n+e) == 1n+y : Nat}) ->
    Yes(seated(cells(A.pred(PF.wide_side(Pl.X{}, b)), A.pred(PF.wide_side(Pl.Y{}, b))), B.Tile{c, 4n+x, 4n+y, r, i, o, ls}, 3n+PF.lo(Pl.X{}, b), 3n+PF.lo(Pl.Y{}, b))):
  +l = {PF.lo(Pl.X{}, b) : Nat}
  +m = {PF.lo(Pl.Y{}, b) : Nat}
  +w = {A.pred(PF.wide_side(Pl.X{}, b)) : Nat}
  +h = {A.pred(PF.wide_side(Pl.Y{}, b)) : Nat}
  seat_has(cells(w, h), B.Tile{c, 4n+x, 4n+y, r, i, o, ls}, 3n+l, 3n+m, Cell{1n+d, 1n+e},
    in_cells(w, h, 1n+d, 1n+e, {==}, low_le(d, PF.wide_side(Pl.X{}, b), col_low(l, PF.hi(Pl.X{}, b), x, d, p, lx, rx)),
      {==}, low_le(e, PF.wide_side(Pl.Y{}, b), col_low(m, PF.hi(Pl.Y{}, b), y, e, q, ly, ry))),
    Pl.and_i(PF.smelts(c), Nat.is_eq(1n+x, Nat.add(l, 1n+d)) && Nat.is_eq(1n+y, Nat.add(m, 1n+e)), s,
      Pl.and_i(Nat.is_eq(1n+x, Nat.add(l, 1n+d)), Nat.is_eq(1n+y, Nat.add(m, 1n+e)),
        A.is_eq_of_eq(1n+x, Nat.add(l, 1n+d), Equal.sym(Nat, Nat.add(l, 1n+d), 1n+x, p)), A.is_eq_of_eq(1n+y, Nat.add(m, 1n+e), Equal.sym(Nat, Nat.add(m, 1n+e), 1n+y, q)))))

def smelt_cols(+b: B.Bounds, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +o: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +c: B.Block, +s: Yes(PF.smelts(c)),
    +lx: Yes(Nat.is_le(PF.lo(Pl.X{}, b), PF.hi(Pl.X{}, b))), +ly: Yes(Nat.is_le(PF.lo(Pl.Y{}, b), PF.hi(Pl.Y{}, b))),
    +rx: Yes(Nat.is_lt(1n+x, PF.hi(Pl.X{}, b))), +ry: Yes(Nat.is_lt(1n+y, PF.hi(Pl.Y{}, b))), c1: At(PF.lo(Pl.X{}, b), x), c2: At(PF.lo(Pl.Y{}, b), y)) ->
    Yes(seated(cells(A.pred(PF.wide_side(Pl.X{}, b)), A.pred(PF.wide_side(Pl.Y{}, b))), B.Tile{c, 4n+x, 4n+y, r, i, o, ls}, 3n+PF.lo(Pl.X{}, b), 3n+PF.lo(Pl.Y{}, b))):
  (+d, p) = c1
  (+e, q) = c2
  smelt_seat(b, x, y, r, i, o, ls, c, s, lx, ly, rx, ry, d, e, p, q)

def Inside(-b: B.Bounds, -x: Nat, -y: Nat) -> Type:
  (Yes(Nat.is_le(PF.lo(Pl.X{}, b), x)) & Yes(Nat.is_lt(x, PF.hi(Pl.X{}, b)))) & (Yes(Nat.is_le(PF.lo(Pl.Y{}, b), y)) & Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, b))))

def smelt_in(+b: B.Bounds, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +o: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +c: B.Block, +s: Yes(PF.smelts(c)),
    m: Inside(b, x, y), n: Inside(b, 1n+x, 1n+y)) ->
    Yes(seated(cells(A.pred(PF.wide_side(Pl.X{}, b)), A.pred(PF.wide_side(Pl.Y{}, b))), B.Tile{c, 4n+x, 4n+y, r, i, o, ls}, 3n+PF.lo(Pl.X{}, b), 3n+PF.lo(Pl.Y{}, b))):
  (m1, m2) = m
  (+x1, x2) = m1
  (+y1, y2) = m2
  (n1, n2) = n
  (x3, x4) = n1
  (y3, y4) = n2
  smelt_cols(b, x, y, r, i, o, ls, c, s, lt_ends(PF.lo(Pl.X{}, b), x, PF.hi(Pl.X{}, b), x1, x2), lt_ends(PF.lo(Pl.Y{}, b), y, PF.hi(Pl.Y{}, b), y1, y2), x4, y4,
    at_col(PF.lo(Pl.X{}, b), x, x1), at_col(PF.lo(Pl.Y{}, b), y, y1))

def at_corner(+b: B.Bounds, +x: Nat, +y: Nat, +e: Nat) -> Bool:
  in_bounds(b, Nat.add(x, e), Nat.add(y, e))

def when(a: Bool, -b: Bool, f: Yes(a) -> Yes(b)) -> Yes(Bool.not(a) || b):
  match a:
    case True{}:
      f({==})
    case False{}:
      {==}

def smelt_top(+b: B.Bounds, +c: B.Block, +x: Nat, +y: Nat, s: Yes(PF.smelts(c)), h: Yes(in_bounds(b, Nat.add(x, A.pred(B.size(c))), Nat.add(y, A.pred(B.size(c)))))) -> Yes(in_bounds(b, 1n+x, 1n+y)):
  %PF.add_one(x) : {in_bounds(b, _, 1n+y) == True{} : Bool}
  %PF.add_one(y) : {in_bounds(b, Nat.add(x, 1n), _) == True{} : Bool}
  PF.to(in_bounds(b, Nat.add(x, A.pred(B.size(c))), Nat.add(y, A.pred(B.size(c)))), in_bounds(b, Nat.add(x, 1n), Nat.add(y, 1n)),
    Equal.cong(Nat, Bool, z => at_corner(b, x, y, A.pred(z)), B.size(c), 2n, smelt_size(c, s)), h)

def fits_all(ts: +List<B.Tile>, +b: B.Bounds, +m: Yes(boxed(ts, b))) ->
    Yes(fits(B.shift(ts), cells(A.pred(PF.wide_side(Pl.X{}, b)), A.pred(PF.wide_side(Pl.Y{}, b))), 3n+PF.lo(Pl.X{}, b), 3n+PF.lo(Pl.Y{}, b))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+c, +x, +y, +r, +i, +o, +ls}, +rest}:
      +cs = {cells(A.pred(PF.wide_side(Pl.X{}, b)), A.pred(PF.wide_side(Pl.Y{}, b))) : +List<Cell>}
      +p = {3n+PF.lo(Pl.X{}, b) : Nat}
      +q = {3n+PF.lo(Pl.Y{}, b) : Nat}
      +e = {A.pred(B.size(c)) : Nat}
      +k1 = {in_bounds(b, x, y) : Bool}
      +k2 = {in_bounds(b, Nat.add(x, e), Nat.add(y, e)) : Bool}
      +g = {Pl.and_l(k1 && k2, boxed(rest, b), m) : Yes(k1 && k2)}
      +st = {B.Tile{c, 4n+x, 4n+y, r, i, B.shift_to(o), B.shift_links(ls)} : B.Tile}
      Pl.and_i(Bool.not(PF.smelts(c)) || seated(cs, st, p, q), fits(B.shift(rest), cs, p, q),
        when(PF.smelts(c), seated(cs, st, p, q), +s => smelt_in(b, x, y, r, i, B.shift_to(o), B.shift_links(ls), c, s, in_parts(b, x, y, Pl.and_l(k1, k2, g)),
          in_parts(b, 1n+x, 1n+y, smelt_top(b, c, x, y, s, Pl.and_r(k1, k2, g))))),
        fits_all(rest, b, Pl.and_r(k1 && k2, boxed(rest, b), m)))

def count_shift(ts: +List<B.Tile>) -> {PF.smelter_count(B.shift(ts)) == PF.smelter_count(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, x, y, r, i, o, ls}, +rest}:
      Equal.cong(Nat, Nat, z => Nat.add(PF.bit(PF.smelts(b)), z), PF.smelter_count(B.shift(rest)), PF.smelter_count(rest), count_shift(rest))

# ---- Power ----

def ovens_count(ts: +List<B.Tile>) -> {PF.ovens4(ts) == Nat.mul(4n, PF.smelter_count(ts)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Nat, Nat.mul(4n, Nat.add(PF.bit(PF.sm(t)), PF.smelter_count(r))), Nat.add(Nat.mul(4n, PF.bit(PF.sm(t))), Nat.mul(4n, PF.smelter_count(r))),
        A.mul_add(4n, PF.bit(PF.sm(t)), PF.smelter_count(r))) : {Nat.add(Nat.mul(4n, PF.bit(PF.sm(t))), PF.ovens4(r)) == _ : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(4n, PF.bit(PF.sm(t))), z), PF.ovens4(r), Nat.mul(4n, PF.smelter_count(r)), ovens_count(r))

def more4(+s: Nat, +p: Nat, y: Yes(Nat.is_le(1n+s, p))) -> Yes(Nat.is_le(1n+Nat.mul(4n, s), Nat.mul(4n, p))):
  A.le_trans(1n+Nat.mul(4n, s), Nat.mul(4n, 1n+s), Nat.mul(4n, p),
    (%Equal.sym(Nat, Nat.mul(4n, 1n+s), Nat.add(4n, Nat.mul(4n, s)), A.mul_succ(4n, s)) : {Nat.is_le(1n+Nat.mul(4n, s), _) == True{} : Bool} A.le_add_l(3n, Nat.mul(4n, s))),
    A.mul_le_mul_l(4n, 1n+s, p, y))

def quarter(+p: Nat, +s: Nat, +y: Yes(Nat.is_le(Nat.mul(4n, p), Nat.mul(4n, s))), d: Yes(Nat.is_le(p, s)) | Yes(Nat.is_lt(s, p))) -> Yes(Nat.is_le(p, s)):
  match d:
    case Inl{z}:
      z
    case Inr{+z}:
      Empty.absurd(Yes(Nat.is_le(p, s)), A.false_true(Equal.trans(Bool, False{}, Nat.is_le(1n+Nat.mul(4n, s), Nat.mul(4n, s)), True{},
        Equal.sym(Bool, Nat.is_le(1n+Nat.mul(4n, s), Nat.mul(4n, s)), False{}, PF.no_self(Nat.mul(4n, s))),
        A.le_trans(1n+Nat.mul(4n, s), Nat.mul(4n, p), Nat.mul(4n, s), more4(s, p, A.succ_le_of_lt(s, p, z)), y))))

# Every powered smelter is one of the print's.
def powered_count(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>) ->
    Yes(Nat.is_le(PF.powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), PF.smelter_count(tiles))):
  +p = {PF.powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}) : Nat}
  +l = {PF.lit_up(tiles, ins, os, grid) : Nat}
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +us = {PF.outer(ins, os, ts) : +List<B.Tile>}
  +s = {PF.smelter_count(tiles) : Nat}
  +on = {PF.current(PF.plus(ts, us), B.grid_nodes(grid, ts), B.grid_of(B.leads(ins, ts, B.tlen(ts)))) : +List<Bool>}
  quarter(p, s,
    (%ovens_count(tiles) : {Nat.is_le(Nat.mul(4n, p), _) == True{} : Bool}
     %PF.ovens_shift(tiles) : {Nat.is_le(Nat.mul(4n, p), _) == True{} : Bool}
     A.le_trans(Nat.mul(4n, p), Nat.mul(4n, l), PF.ovens4(ts), A.mul_le_mul_l(4n, p, l, PF.powered_lit(w, h, tiles, ins, os, grid)),
       PF.lights4(ts, us, 0n, on, PF.outer_light(ins, os, ts)))), A.le_or_gt(p, s))

# Where a smelter has power the print has a node.
def node_some(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +m: Yes(Nat.is_lt(0n, PF.powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid})))) -> Yes(Nat.is_le(1n, PF.nodes(tiles))):
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +us = {PF.outer(ins, os, ts) : +List<B.Tile>}
  +ns = {B.grid_nodes(grid, ts) : +List<Nat>}
  +own = {B.grid_of(B.leads(ins, ts, B.tlen(ts))) : +List<Nat>}
  +p = {PF.powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}) : Nat}
  +l = {PF.lit_up(tiles, ins, os, grid) : Nat}
  +dark = {PF.outer_light(ins, os, ts) : Yes(PF.light(us))}
  %PF.nodes_shift(tiles) : {Nat.is_le(1n, _) == True{} : Bool}
  %PF.nodes_plus(ts, us, dark) : {Nat.is_le(1n, _) == True{} : Bool}
  PF.poles_up(0n, l, PF.nodes(PF.plus(ts, us)), A.zero_le(l), PF.reach_most(PF.plus(ts, us), ns, own, a, PF.grid_nodes_ok(grid, ts, us),
    PF.own_light(ins, ts, B.tlen(ts), us, dark, A.le_refl(B.tlen(ts))), PF.one_le(l, A.lt_le_trans(0n, p, l, m, PF.powered_lit(w, h, tiles, ins, os, grid)))))

def Node(-ts: +List<B.Tile>) -> Type:
  &x: Nat -> (&y: Nat -> Yes(on_k(ts, True{}, x, y)))

def node_more(+t: B.Tile, +r: +List<B.Tile>, s: Node(r)) -> Node(t <> r):
  (+x, s1) = s
  (+y, k) = s1
  (x, (y, PF.or_r(PF.nd(t) && B.covers(t, x, y), on_k(r, True{}, x, y), k)))

def node_go(b: Bool, +c: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +o: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +rest: +List<B.Tile>, e: {B.is_node(c) == b : Bool},
    n: Yes(Nat.is_le(1n, Nat.add(PF.bit(b), PF.nodes(rest)))), f: Yes(Nat.is_le(1n, PF.nodes(rest))) -> Node(rest)) -> Node(B.Tile{c, x, y, r, i, o, ls} <> rest):
  match b:
    case True{}:
      (x, (y, PF.or_l(B.is_node(c) && (M.inside(x, x, B.size(c)) && M.inside(y, y, B.size(c))), on_k(rest, True{}, x, y),
        Pl.and_i(B.is_node(c), M.inside(x, x, B.size(c)) && M.inside(y, y, B.size(c)), e, Pl.and_i(M.inside(x, x, B.size(c)), M.inside(y, y, B.size(c)),
          Pl.and_l(M.inside(x, x, B.size(c)), M.inside(Nat.add(x, A.pred(B.size(c))), x, B.size(c)), last_in(c, x)),
          Pl.and_l(M.inside(y, y, B.size(c)), M.inside(Nat.add(y, A.pred(B.size(c))), y, B.size(c)), last_in(c, y)))))))
    case False{}:
      node_more(B.Tile{c, x, y, r, i, o, ls}, rest, f(n))

def node_find(ts: +List<B.Tile>, n: Yes(Nat.is_le(1n, PF.nodes(ts)))) -> Node(ts):
  match ts:
    case Nil{}:
      Empty.absurd(Node(Nil{}), A.false_true(n))
    case Con{B.Tile{+c, +x, +y, +r, +i, +o, +ls}, +rest}:
      node_go(B.is_node(c), c, x, y, r, i, o, ls, rest, {==}, n, z => node_find(rest, z))

# ---- What B.legal gives ----

def Facts(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>) -> Type:
  Yes(Nat.is_lt(0n, B.smelters(tiles))) & (Yes(B.some_outlet(os)) & (Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))) & (Yes(B.outlets_ok(os, tiles, B.bounds(tiles))) &
    (Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))) & Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))))))

def parts(+a: Bool, +b: Bool, +c: Bool, +d: Bool, +e: Bool, +f: Bool, +g: Bool, +h: Bool, +i: Bool, +j: Bool,
    +y: Yes(a && (b && (c && (d && (e && (f && (g && (h && (i && j)))))))))) -> Yes(b) & (Yes(c) & (Yes(d) & (Yes(e) & (Yes(h) & Yes(i))))):
  +y1 = {Pl.and_r(a, b && (c && (d && (e && (f && (g && (h && (i && j))))))), y) : Yes(b && (c && (d && (e && (f && (g && (h && (i && j))))))))}
  +y2 = {Pl.and_r(b, c && (d && (e && (f && (g && (h && (i && j)))))), y1) : Yes(c && (d && (e && (f && (g && (h && (i && j)))))))}
  +y3 = {Pl.and_r(c, d && (e && (f && (g && (h && (i && j))))), y2) : Yes(d && (e && (f && (g && (h && (i && j))))))}
  +y4 = {Pl.and_r(d, e && (f && (g && (h && (i && j)))), y3) : Yes(e && (f && (g && (h && (i && j)))))}
  +y5 = {Pl.and_r(e, f && (g && (h && (i && j))), y4) : Yes(f && (g && (h && (i && j))))}
  +y6 = {Pl.and_r(f, g && (h && (i && j)), y5) : Yes(g && (h && (i && j)))}
  +y7 = {Pl.and_r(g, h && (i && j), y6) : Yes(h && (i && j))}
  (Pl.and_l(b, c && (d && (e && (f && (g && (h && (i && j)))))), y1), (Pl.and_l(c, d && (e && (f && (g && (h && (i && j))))), y2),
    (Pl.and_l(d, e && (f && (g && (h && (i && j)))), y3), (Pl.and_l(e, f && (g && (h && (i && j))), y4), (Pl.and_l(h, i && j, y7), Pl.and_l(i, j, Pl.and_r(h, i && j, y7)))))))

def some_ports(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, -coal: Rate.Rate, -sand: Rate.Rate,
    f: Yes(Nat.is_lt(0n, B.smelters(tiles))) & (Yes(B.some_outlet(os)) & (Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))) & (Yes(B.outlets_ok(os, tiles, B.bounds(tiles))) &
      (Yes(B.minimal(B.inlets_of(ins, M.Coal{}), coal)) & Yes(B.minimal(B.inlets_of(ins, M.Sand{}), sand))))))) -> Facts(tiles, ins, os):
  (a, f1) = f
  (b, f2) = f1
  (c, f3) = f2
  (d, f4) = f3
  (e, g) = f4
  (a, (b, (c, (d, (PF.minimal_some(B.inlets_of(ins, M.Coal{}), coal, e), PF.minimal_some(B.inlets_of(ins, M.Sand{}), sand, g))))))

def facts(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, q: Rate.Request,
    +y: Yes(B.ports_ok(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q))) -> Facts(tiles, ins, os):
  match q:
    case Rate.Request{wanted, +coal, +sand}:
      some_ports(tiles, ins, os, coal, sand, parts(B.box_ok(B.bounds(tiles)), Nat.is_lt(0n, B.smelters(tiles)), B.some_outlet(os), B.inlets_ok(ins, tiles, B.bounds(tiles)), B.outlets_ok(os, tiles, B.bounds(tiles)),
        Rate.is_le(P.total(ins, M.Coal{}), coal), Rate.is_le(P.total(ins, M.Sand{}), sand), B.minimal(B.inlets_of(ins, M.Coal{}), coal), B.minimal(B.inlets_of(ins, M.Sand{}), sand),
        B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)), y))

# ---- Two ports on two tiles ----

def eq_self(+x: Nat, +y: Nat) -> Yes(at_place(x, y, x, y)):
  Pl.and_i(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y))

def hits(p: P.Inlet, +item: M.Item, +x: Nat, +y: Nat) -> Bool:
  match p:
    case P.Inlet{u, v, d, i, q}:
      M.same_item(i, item) && at_place(u, v, x, y)

def item_has(ins: +List<P.Inlet>, +item: M.Item, +x: Nat, +y: Nat, +p: P.Inlet, m: PF.HasIn(p, ins), +h: Yes(hits(p, item, x, y))) -> Yes(Nat.is_le(1n, item_at(ins, item, x, y))):
  match ins:
    case Nil{}:
      Empty.absurd(Yes(False{}), m)
    case Con{P.Inlet{+u, +v, +d, +i, +q}, +r}:
      match m:
        case Inl{e}:
          +b = {M.same_item(i, item) && at_place(u, v, x, y) : Bool}
          PF.le_sum(PF.bit(b), item_at(r, item, x, y), 1n, Inl{PF.bit_i(b,
            PF.to(hits(p, item, x, y), b, Equal.cong(P.Inlet, Bool, z => hits(z, item, x, y), p, P.Inlet{u, v, d, i, q}, e), h))})
        case Inr{n}:
          +b = {M.same_item(i, item) && at_place(u, v, x, y) : Bool}
          PF.le_sum(PF.bit(b), item_at(r, item, x, y), 1n, Inr{item_has(r, item, x, y, p, n, h)})

def move_place(+x: Nat, +y: Nat, +u: Nat, +v: Nat, +e: Yes(at_place(x, y, u, v))) -> Yes(at_place(u, v, x, y)):
  Pl.and_i(Nat.is_eq(u, x), Nat.is_eq(v, y), A.is_eq_of_eq(u, x, Equal.sym(Nat, x, u, PF.same_nat(x, u, Pl.and_l(Nat.is_eq(x, u), Nat.is_eq(y, v), e)))),
    A.is_eq_of_eq(v, y, Equal.sym(Nat, y, v, PF.same_nat(y, v, Pl.and_r(Nat.is_eq(x, u), Nat.is_eq(y, v), e)))))

# Coal in, sand in and silicon out are not all on one tile, so two tiles hold ports.
def rims_pick(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +more: +List<P.Outlet>, +x1: Nat, +y1: Nat, +x2: Nat, +y2: Nat, +x3: Nat, +y3: Nat, +d3: Game.Rot, +v: Cell,
    r1: Rim(tiles, v, x1, y1), r2: Rim(tiles, v, x2, y2), r3: Rim(tiles, v, x3, y3), no: Yes(triple(ins, P.Outlet{x3, y3, d3} <> more, x1, y1)) -> Empty,
    c: Yes(Nat.is_le(1n, item_at(ins, M.Coal{}, x1, y1))), s: Yes(at_place(x2, y2, x1, y1)) -> Yes(Nat.is_le(1n, item_at(ins, M.Sand{}, x1, y1))),
    a: Yes(at_place(x1, y1, x2, y2)) | Yes(Bool.not(at_place(x1, y1, x2, y2))), b: Yes(at_place(x1, y1, x3, y3)) | Yes(Bool.not(at_place(x1, y1, x3, y3)))) ->
    Yes(Nat.is_le(2n, len(rims(cells(box_w(tiles), box_h(tiles)), box_w(tiles), box_h(tiles), drawing(tiles), v)))):
  match a b:
    case Inr{n} _:
      rims_two(tiles, v, x1, y1, x2, y2, n, r1, r2)
    case Inl{e} Inr{n}:
      rims_two(tiles, v, x1, y1, x3, y3, n, r1, r3)
    case Inl{+e} Inl{+f}:
      +os = {P.Outlet{x3, y3, d3} <> more : +List<P.Outlet>}
      Empty.absurd(Yes(Nat.is_le(2n, len(rims(cells(box_w(tiles), box_h(tiles)), box_w(tiles), box_h(tiles), drawing(tiles), v)))),
        no(Pl.and_i(Nat.is_le(1n, item_at(ins, M.Coal{}, x1, y1)), Nat.is_le(1n, item_at(ins, M.Sand{}, x1, y1)) && Nat.is_le(1n, outs_at(os, x1, y1)), c,
          Pl.and_i(Nat.is_le(1n, item_at(ins, M.Sand{}, x1, y1)), Nat.is_le(1n, outs_at(os, x1, y1)), s(move_place(x1, y1, x2, y2, e)),
            PF.le_sum(PF.bit(at_place(x3, y3, x1, y1)), outs_at(more, x1, y1), 1n, Inl{PF.bit_i(at_place(x3, y3, x1, y1), move_place(x1, y1, x3, y3, f))})))))

def rims_mid(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +more: +List<P.Outlet>, p1: P.Inlet, p2: P.Inlet, +x3: Nat, +y3: Nat, +d3: Game.Rot, +v: Cell,
    +a: Yes(B.apart(PF.ground(tiles, ins, P.Outlet{x3, y3, d3} <> more))), +n: Yes(node_in(tiles, v)),
    +w: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: Yes(B.outlets_ok(P.Outlet{x3, y3, d3} <> more, tiles, B.bounds(tiles))),
    +c1: Yes(M.same_item(PF.item_in(p1), M.Coal{})), +c2: Yes(M.same_item(PF.item_in(p2), M.Sand{})), m1: PF.HasIn(p1, ins) & PF.HasIn(p1, ins), m2: PF.HasIn(p2, ins) & PF.HasIn(p2, ins)) ->
    Yes(Nat.is_le(2n, len(rims(cells(box_w(tiles), box_h(tiles)), box_w(tiles), box_h(tiles), drawing(tiles), v)))):
  match p1 p2:
    case P.Inlet{+x1, +y1, +e1, +i1, +q1} P.Inlet{+x2, +y2, +e2, +i2, +q2}:
      (g1, h1) = m1
      (g2, h2) = m2
      +b = {B.bounds(tiles) : B.Bounds}
      +os = {P.Outlet{x3, y3, d3} <> more : +List<P.Outlet>}
      +f = {P.Inlet{x1, y1, e1, i1, q1} : P.Inlet}
      +g = {P.Inlet{x2, y2, e2, i2, q2} : P.Inlet}
      +o1 = {PF.in_ok(ins, tiles, b, f, g1, ok) : Yes(B.inlet_at(B.find(tiles, 0n, x1, y1), b, x1, y1, e1, i1, q1))}
      +o2 = {PF.in_ok(ins, tiles, b, g, g2, ok) : Yes(B.inlet_at(B.find(tiles, 0n, x2, y2), b, x2, y2, e2, i2, q2))}
      +o3 = {Pl.and_l(B.outlet_at(B.find(tiles, 0n, x3, y3), b, x3, y3, d3), B.outlets_ok(more, tiles, b), ov) : Yes(B.outlet_at(B.find(tiles, 0n, x3, y3), b, x3, y3, d3))}
      +u = {PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a) : Yes(B.apart(B.shift(tiles)))}
      rims_pick(tiles, ins, more, x1, y1, x2, y2, x3, y3, d3, v,
        port_rim(tiles, u, v, n, x1, y1, e1, in_spot(B.find(tiles, 0n, x1, y1), b, x1, y1, e1, i1, q1, o1), in_looks(B.find(tiles, 0n, x1, y1), b, x1, y1, e1, i1, q1, o1)),
        port_rim(tiles, u, v, n, x2, y2, e2, in_spot(B.find(tiles, 0n, x2, y2), b, x2, y2, e2, i2, q2, o2), in_looks(B.find(tiles, 0n, x2, y2), b, x2, y2, e2, i2, q2, o2)),
        port_rim(tiles, u, v, n, x3, y3, d3, out_spot(B.find(tiles, 0n, x3, y3), b, x3, y3, d3, o3), out_looks(B.find(tiles, 0n, x3, y3), b, x3, y3, d3, o3)),
        +t => no_triple(tiles, ins, os, a, b, ok, ov, w, h, x1, y1, t),
        item_has(ins, M.Coal{}, x1, y1, f, h1, Pl.and_i(M.same_item(i1, M.Coal{}), at_place(x1, y1, x1, y1), c1, eq_self(x1, y1))),
        e => item_has(ins, M.Sand{}, x1, y1, g, h2, Pl.and_i(M.same_item(i2, M.Sand{}), at_place(x2, y2, x1, y1), c2, e)),
        Pl.decide(at_place(x1, y1, x2, y2)), Pl.decide(at_place(x1, y1, x3, y3)))

def rims_from(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +more: +List<P.Outlet>, +x3: Nat, +y3: Nat, +d3: Game.Rot, +v: Cell,
    +a: Yes(B.apart(PF.ground(tiles, ins, P.Outlet{x3, y3, d3} <> more))), +n: Yes(node_in(tiles, v)),
    +w: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: Yes(B.outlets_ok(P.Outlet{x3, y3, d3} <> more, tiles, B.bounds(tiles))),
    c: PF.Picked(ins, M.Coal{}), s: PF.Picked(ins, M.Sand{})) ->
    Yes(Nat.is_le(2n, len(rims(cells(box_w(tiles), box_h(tiles)), box_w(tiles), box_h(tiles), drawing(tiles), v)))):
  (+p1, r1) = c
  (m1, c1) = r1
  (+p2, r2) = s
  (m2, c2) = r2
  rims_mid(tiles, ins, more, p1, p2, x3, y3, d3, v, a, n, w, h, ok, ov, c1, c2, PF.has_dup(p1, ins, m1), PF.has_dup(p2, ins, m2))

def rims_all(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, os: +List<P.Outlet>, +v: Cell,
    +a: Yes(B.apart(PF.ground(tiles, ins, os))), +n: Yes(node_in(tiles, v)),
    +w: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +so: Yes(B.some_outlet(os)), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +c: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +s: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))) ->
    Yes(Nat.is_le(2n, len(rims(cells(box_w(tiles), box_h(tiles)), box_w(tiles), box_h(tiles), drawing(tiles), v)))):
  match os:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(2n, len(rims(cells(box_w(tiles), box_h(tiles)), box_w(tiles), box_h(tiles), drawing(tiles), v)))), A.false_true(so))
    case Con{P.Outlet{+x, +y, +d}, +more}:
      rims_from(tiles, ins, more, x, y, d, v, a, n, w, h, ok, ov, PF.pick(ins, M.Coal{}, c), PF.pick(ins, M.Sand{}, s))

# ---- A design whose drawing the scan has met ----

def NodeCell(-tiles: +List<B.Tile>) -> Type:
  &v: Cell -> (Yes(node_in(tiles, v)) & Yes(has(cells(box_w(tiles), box_h(tiles)), v)))

def node_made(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k: Yes(on_k(tiles, True{}, x, y)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +d: Nat, +e: Nat, +p: {Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), 1n+e) == 1n+y : Nat}) -> NodeCell(tiles):
  +b = {B.bounds(tiles) : B.Bounds}
  +l = {PF.lo(Pl.X{}, b) : Nat}
  +o = {PF.lo(Pl.Y{}, b) : Nat}
  +r = {PF.hi(Pl.X{}, b) : Nat}
  +t = {PF.hi(Pl.Y{}, b) : Nat}
  (Cell{1n+d, 1n+e}, (on_site(tiles, l, o, True{}, x, y, 1n+d, 1n+e, p, q, k),
    in_cells(box_w(tiles), box_h(tiles), 1n+d, 1n+e, {==}, col_le(l, r, x, d, p, lt_ends(l, x, r, x1, x2), x2), {==}, col_le(o, t, y, e, q, lt_ends(o, y, t, y1, y2), y2))))

def node_cols(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k: Yes(on_k(tiles, True{}, x, y)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    c1: At(PF.lo(Pl.X{}, B.bounds(tiles)), x), c2: At(PF.lo(Pl.Y{}, B.bounds(tiles)), y)) -> NodeCell(tiles):
  (+d, p) = c1
  (+e, q) = c2
  node_made(tiles, x, y, k, x1, x2, y1, y2, d, e, p, q)

def node_place(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k: Yes(on_k(tiles, True{}, x, y)), m: Inside(B.bounds(tiles), x, y)) -> NodeCell(tiles):
  (m1, m2) = m
  (+x1, x2) = m1
  (+y1, y2) = m2
  node_cols(tiles, x, y, k, x1, x2, y1, y2, at_col(PF.lo(Pl.X{}, B.bounds(tiles)), x, x1), at_col(PF.lo(Pl.Y{}, B.bounds(tiles)), y, y1))

def node_there(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +k: Yes(on_k(tiles, True{}, x, y))) -> NodeCell(tiles):
  node_place(tiles, x, y, k, in_parts(B.bounds(tiles), x, y, und_in(tiles, B.bounds(tiles), x, y, boxed_all(tiles), on_und(tiles, True{}, x, y, k))))

def node_cell(+tiles: +List<B.Tile>, n: Node(tiles)) -> NodeCell(tiles):
  (+x, s) = n
  (+y, k) = s
  node_there(tiles, x, y, k)

def node_free(+tiles: +List<B.Tile>, v: Cell, +a: Yes(B.apart(B.shift(tiles))), +n: Yes(node_in(tiles, v)), y: Yes(taken(drawing(tiles), v))) -> Empty:
  match v:
    case Cell{+i, +j}:
      +us = {B.shift(tiles) : +List<B.Tile>}
      one_kind(us, False{}, Nat.add(base_x(tiles), i), Nat.add(base_y(tiles), j), a, taken_on(drawing(tiles), us, base_x(tiles), base_y(tiles), i, j, drawn(tiles), y),
        node_off(us, Nat.add(base_x(tiles), i), Nat.add(base_y(tiles), j), n))

def flow_or(flow: Bool, -t: Bool, -s: Bool, y: Yes(Bool.not(flow) || t), f: Yes(t) -> Yes(s)) -> Yes(Bool.not(flow) || s):
  match flow:
    case True{}:
      f(y)
    case False{}:
      {==}

def met(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +flow: Bool, +spare: +List<Drawing>, +v: Cell, +n: Yes(node_in(tiles, v)), +i: Yes(has(cells(box_w(tiles), box_h(tiles)), v)),
    +a: Yes(B.apart(B.shift(tiles))), +two: Yes(Nat.is_le(2n, len(rims(cells(box_w(tiles), box_h(tiles)), box_w(tiles), box_h(tiles), drawing(tiles), v)))),
    +full: {triples(cells(box_w(tiles), box_h(tiles)), tiles, ins, os) == Nil{} : +List<Cell>},
    +t: Yes(Bool.not(flow) || touch_each(cells(box_w(tiles), box_h(tiles)), tiles, triples(cells(box_w(tiles), box_h(tiles)), tiles, ins, os))),
    y: Yes(leaf(box_w(tiles), box_h(tiles), flow, spare, drawing(tiles)))) -> Yes(listed(spare, drawing(tiles))):
  +w = {box_w(tiles) : Nat}
  +h = {box_h(tiles) : Nat}
  +ss = {drawing(tiles) : +List<Cell>}
  +cs = {cells(w, h) : +List<Cell>}
  +tr = {triples(cs, tiles, ins, os) : +List<Cell>}
  PF.or_no(none_good(cs, flow, w, h, ss), listed(spare, ss), Pl.not_i(none_good(cs, flow, w, h, ss), +z =>
    either(taken(ss, v), Bool.not(good(flow, w, h, ss, v)), Empty, none_at(cs, flow, w, h, ss, v, i, z), m => node_free(tiles, v, a, n, m),
      m => Pl.not_yes(good(flow, w, h, ss, v), m, Pl.and_i(Nat.is_le(2n, len(rims(cs, w, h, ss, v))), Bool.not(flow) || all_settled(ss, w, h, ss, v, Nil{}), two,
        flow_or(flow, touch_each(cs, tiles, tr), all_settled(ss, w, h, ss, v, Nil{}), t,
          +k => (%full : {all_settled(ss, w, h, ss, v, _) == True{} : Bool} touch_at(cs, tiles, tr, v, n, i, k))))))), y)

def two_side(+b: B.Bounds, +a: Pl.Axis, +w: Yes(Nat.is_le(2n+PF.lo(a, b), PF.hi(a, b)))) -> Yes(Nat.is_le(2n, PF.wide_side(a, b))):
  +l = {PF.lo(a, b) : Nat}
  +r = {PF.hi(a, b) : Nat}
  le_drop(l, 2n, Nat.sub(r, l),
    (%Equal.sym(Nat, Nat.add(l, Nat.sub(r, l)), r, A.add_sub_of_le(l, r, A.le_trans(l, 2n+l, r, A.le_add_l(2n, l), w))) : {Nat.is_le(Nat.add(l, 2n), _) == True{} : Bool}
     %A.add_comm(2n, l) : {Nat.is_le(_, r) == True{} : Bool} w))

def side_small(+w: Nat, +h: Nat, +y: Yes(Nat.is_le(Nat.mul(w, h), 27n)), +k: Yes(Nat.is_le(2n, h)), d: Yes(Nat.is_le(w, 13n)) | Yes(Nat.is_lt(13n, w))) -> Yes(Nat.is_le(w, 13n)):
  match d:
    case Inl{z}:
      z
    case Inr{z}:
      Empty.absurd(Yes(Nat.is_le(w, 13n)), A.false_true(A.le_trans(28n, Nat.mul(w, h), 27n, A.mul_le_mul(14n, w, 2n, h, A.succ_le_of_lt(13n, w, z), k), y)))

def box_met(+tiles: +List<B.Tile>, +top: Nat, +tt: Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<Drawing>, c: Clean(top, k, flow, areas, spare),
    +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +a: Yes(B.apart(B.shift(tiles))), +n: Yes(Nat.is_le(k, PF.smelter_count(tiles))),
    +m: Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 27n))) -> Yes(leaf(box_w(tiles), box_h(tiles), flow, spare, drawing(tiles))):
  +w = {box_w(tiles) : Nat}
  +h = {box_h(tiles) : Nat}
  +b = {B.bounds(tiles) : B.Bounds}
  +us = {B.shift(tiles) : +List<B.Tile>}
  +cs = {cells(A.pred(w), A.pred(h)) : +List<Cell>}
  +w2 = {two_side(b, Pl.X{}, wx) : Yes(Nat.is_le(2n, w))}
  +h2 = {two_side(b, Pl.Y{}, wy) : Yes(Nat.is_le(2n, h))}
  +ar = {(%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {Nat.is_le(_, 27n) == True{} : Bool} z) : Yes(Nat.is_le(Nat.mul(w, h), 27n))}
  scan_sound(cs, k, flow, w, h, spare, us, base_x(tiles), base_y(tiles), Nil{}, a, {==},
    boxes_at(cells(top, top), areas, k, flow, spare, w, h,
      in_cells(top, top, w, h, A.lt_le_trans(0n, 2n, w, {==}, w2), A.le_trans(w, 13n, top, side_small(w, h, ar, h2, A.le_or_gt(w, 13n)), tt), A.lt_le_trans(0n, 2n, h, {==}, h2),
        A.le_trans(h, 13n, top, side_small(h, w, (%A.mul_comm(w, h) : {Nat.is_le(_, 27n) == True{} : Bool} ar), w2, A.le_or_gt(h, 13n)), tt)),
      (%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {B.has_nat(areas, _) == True{} : Bool} m), c),
    (%Equal.sym(Nat, Nat.add(cnt(cs, us, base_x(tiles), base_y(tiles)), 0n), cnt(cs, us, base_x(tiles), base_y(tiles)), A.add_zero(cnt(cs, us, base_x(tiles), base_y(tiles)))) :
       {Nat.is_le(k, _) == True{} : Bool}
     A.le_trans(k, PF.smelter_count(us), cnt(cs, us, base_x(tiles), base_y(tiles)), (%Equal.sym(Nat, PF.smelter_count(us), PF.smelter_count(tiles), count_shift(tiles)) : {Nat.is_le(k, _) == True{} : Bool} n),
       cnt_all(us, cs, base_x(tiles), base_y(tiles), a, fits_all(tiles, b, boxed_all(tiles))))))

def met_node(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +flow: Bool, +spare: +List<Drawing>, +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +so: Yes(B.some_outlet(os)), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +c: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +s: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{}))),
    +t: Yes(Bool.not(flow) || touch_each(cells(box_w(tiles), box_h(tiles)), tiles, triples(cells(box_w(tiles), box_h(tiles)), tiles, ins, os))),
    y: Yes(leaf(box_w(tiles), box_h(tiles), flow, spare, drawing(tiles))), v: NodeCell(tiles)) -> Yes(listed(spare, drawing(tiles))):
  (+u, r) = v
  (+n, i) = r
  met(tiles, ins, os, flow, spare, u, n, i, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), rims_all(tiles, ins, os, u, a, n, wx, wy, so, ok, ov, c, s),
    triples_nil(cells(box_w(tiles), box_h(tiles)), tiles, ins, os, a, ok, ov, wx, wy), t, y)

def met_box(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +top: Nat, +tt: Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<Drawing>, c: Clean(top, k, flow, areas, spare),
    +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +n: Yes(Nat.is_le(k, PF.smelter_count(tiles))), +m: Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 27n)),
    +t: Yes(Bool.not(flow) || touch_each(cells(box_w(tiles), box_h(tiles)), tiles, triples(cells(box_w(tiles), box_h(tiles)), tiles, ins, os))), v: NodeCell(tiles),
    so: Yes(B.some_outlet(os)), ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    cc: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), cs: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))) -> Yes(listed(spare, drawing(tiles))):
  met_node(tiles, ins, os, flow, spare, a, wx, wy, so, ok, ov, cc, cs, t,
    box_met(tiles, top, tt, areas, k, flow, spare, c, wx, wy, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), n, m, z), v)

def wide_two(+tiles: +List<B.Tile>, +a: Pl.Axis, n: Yes(Nat.is_lt(0n, B.smelters(tiles)))) -> Yes(Nat.is_le(2n+PF.lo(a, B.bounds(tiles)), PF.hi(a, B.bounds(tiles)))):
  PF.roomy(tiles, a, PF.lo(a, B.bounds(tiles)), PF.hi(a, B.bounds(tiles)), PF.box_floor(tiles, a), PF.box_roof(tiles, a),
    PF.to(Nat.is_lt(0n, B.smelters(tiles)), Nat.is_lt(0n, PF.smelter_count(tiles)), Equal.cong(Nat, Bool, z => Nat.is_lt(0n, z), B.smelters(tiles), PF.smelter_count(tiles), PF.smelters_are(tiles)), n))

def met_facts(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +top: Nat, +tt: Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<Drawing>, c: Clean(top, k, flow, areas, spare),
    +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +n: Yes(Nat.is_le(k, PF.smelter_count(tiles))), +m: Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 27n)),
    +t: Yes(Bool.not(flow) || touch_each(cells(box_w(tiles), box_h(tiles)), tiles, triples(cells(box_w(tiles), box_h(tiles)), tiles, ins, os))), v: NodeCell(tiles),
    f: Facts(tiles, ins, os)) -> Yes(listed(spare, drawing(tiles))):
  (+sm, f1) = f
  (so, f2) = f1
  (ok, f3) = f2
  (ov, f4) = f3
  (cc, cs) = f4
  met_box(tiles, ins, os, top, tt, areas, k, flow, spare, c, a, wide_two(tiles, Pl.X{}, sm), wide_two(tiles, Pl.Y{}, sm), n, m, z, t, v, so, ok, ov, cc, cs)

def drawing_of(d: B.Design) -> +List<Cell>:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      drawing(tiles)

def smelters_of(d: B.Design) -> Nat:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      B.smelters(tiles)

# From B.legal alone: with k smelters, some of them powered, and one of these
# areas, a design is one of the spare drawings.
def legal_met(+d: B.Design, +q: Rate.Request, +top: Nat, +tt: Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +k: Nat, +flow: Bool, +spare: +List<Drawing>, c: Clean(top, k, flow, areas, spare),
    +y: Yes(B.legal(d, q)), +p: Yes(Nat.is_lt(0n, PF.powered(d))), +n: Yes(Nat.is_le(k, smelters_of(d))), +m: Yes(B.has_nat(areas, PF.area(d))),
    +z: Yes(Nat.is_le(PF.area(d), 27n)), +t: Yes(Bool.not(flow) || touches(d))) -> Yes(listed(spare, drawing_of(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      +a = {Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), y)) : Yes(B.apart(PF.ground(tiles, ins, os)))}
      met_facts(tiles, ins, os, top, tt, areas, k, flow, spare, c, a, (%PF.smelters_are(tiles) : {Nat.is_le(k, _) == True{} : Bool} n), m, z, t,
        node_cell(tiles, node_find(tiles, node_some(w, h, tiles, ins, os, grid, a, p))), facts(w, h, tiles, ins, os, grid, q, Pl.and_r(B.placed(e), B.ports_ok(e, q), y)))

# ==== Law 1: ports share a tile only by its open sides ====

def ports_on(d: B.Design, +x: Nat, +y: Nat) -> Nat:
  match d:
    case B.Design{l, ins, os, grid}:
      Nat.add(ins_at(ins, x, y), outs_at(os, x, y))

def box_of(d: B.Design) -> B.Bounds:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      B.bounds(tiles)

def tile_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +x: Nat, +y: Nat, f: Facts(tiles, ins, os)) ->
    Yes(Nat.is_le(Nat.add(ins_at(ins, x, y), outs_at(os, x, y)), open_sides(B.bounds(tiles), x, y))) & Yes(Nat.is_le(open_sides(B.bounds(tiles), x, y), 2n)):
  (+sm, f1) = f
  (so, f2) = f1
  (ok, f3) = f2
  (ov, f4) = f3
  (ports_sides(tiles, ins, os, a, B.bounds(tiles), ok, ov, x, y), sides_two(B.bounds(tiles), x, y, wide_two(tiles, Pl.X{}, sm), wide_two(tiles, Pl.Y{}, sm)))

# The tile x, y holds at most as many ports as it has sides that look out of
# the box, and at most two: every legal box is two tiles wide and high.
def tile_ports(+d: B.Design, +q: Rate.Request, +y: Yes(B.legal(d, q)), +u: Nat, +v: Nat) ->
    Yes(Nat.is_le(ports_on(d, u, v), open_sides(box_of(d), u, v))) & Yes(Nat.is_le(open_sides(box_of(d), u, v), 2n)):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      tile_go(tiles, ins, os, Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), y)), u, v,
        facts(w, h, tiles, ins, os, grid, q, Pl.and_r(B.placed(e), B.ports_ok(e, q), y)))

# ==== Law 2: the least areas ====

def powered_some(+d: B.Design) -> Yes(Nat.is_le(PF.powered(d), smelters_of(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      %Equal.sym(Nat, B.smelters(tiles), PF.smelter_count(tiles), PF.smelters_are(tiles)) : {Nat.is_le(PF.powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), _) == True{} : Bool}
      powered_count(w, h, tiles, ins, os, grid)

def poles_one(+n: Nat, y: Yes(Nat.is_le(1n, Nat.mul(n, 14n)))) -> Yes(Nat.is_le(3n, Nat.add(2n, n))):
  match n:
    case 0n:
      y
    case 1n+m:
      A.zero_le(m)

# PortFacts' floor for at least k powered smelters. y: the design is legal.
def at_least(+c: Rate.Request, +d: B.Design, +k: Nat, +s: Yes(Nat.is_le(1n, k)), +p: Yes(Nat.is_le(k, PF.powered(d))), +y: Yes(B.legal(d, c))) ->
    Yes(Nat.is_le(Nat.add(Nat.mul(4n, k), 3n), PF.area(d))):
  +m = {PF.powered(d) : Nat}
  A.le_trans(Nat.add(Nat.mul(4n, k), 3n), PF.floor(m, 2n), PF.area(d),
    A.add_le_add(Nat.mul(4n, k), Nat.mul(4n, m), 3n, Nat.add(2n, F.poles(m)), A.mul_le_mul_l(4n, k, m, p), poles_one(F.poles(m), A.le_trans(1n, 1n+m, Nat.mul(F.poles(m), 14n), A.zero_le(m), PF.poles_enough(m)))),
    PF.second_law(d, PF.laws(d, c, A.lt_le_trans(0n, 1n, m, {==}, A.le_trans(1n, k, m, s, p)), y)))

# The len numbers from n on.
def upto(len: Nat, +n: Nat) -> +List<Nat>:
  match len:
    case 0n:
      Nil{}
    case 1n+l:
      n <> upto(l, 1n+n)

def upto_go(+n: Nat, +a: Nat, +l: Nat, +x: Yes(Nat.is_le(n, a)), d: Yes(Nat.is_le(1n+n, a)) | Yes(Nat.is_lt(a, 1n+n)), f: Yes(Nat.is_le(1n+n, a)) -> Yes(B.has_nat(upto(l, 1n+n), a))) ->
    Yes(B.has_nat(upto(1n+l, n), a)):
  match d:
    case Inl{z}:
      PF.or_r(Nat.is_eq(n, a), B.has_nat(upto(l, 1n+n), a), f(z))
    case Inr{z}:
      PF.or_l(Nat.is_eq(n, a), B.has_nat(upto(l, 1n+n), a), A.is_eq_of_eq(n, a, A.le_antisym(n, a, x, PF.lt_succ_e(a, n, z))))

def upto_has(len: Nat, +n: Nat, +a: Nat, +x: Yes(Nat.is_le(n, a)), +y: Yes(Nat.is_lt(a, Nat.add(n, len)))) -> Yes(B.has_nat(upto(len, n), a)):
  match len:
    case 0n:
      Empty.absurd(Yes(False{}), A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(n, n), True{}, Equal.sym(Bool, Nat.is_lt(n, n), False{}, A.lt_irrefl(n)),
        A.le_lt_trans(n, a, n, x, (%A.add_zero(n) : {Nat.is_lt(a, _) == True{} : Bool} y)))))
    case 1n++l:
      upto_go(n, a, l, x, A.le_or_gt(1n+n, a), z => upto_has(l, 1n+n, a, z, (%A.add_succ(n, l) : {Nat.is_lt(a, _) == True{} : Bool} y)))

def gap_go(+c: Rate.Request, +d: B.Design, +k: Nat, +flow: Bool, +top: Nat, +tt: Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<Drawing>,
    c1: Clean(top, k, flow, areas, spare), c2: Clean(top, 1n+k, False{}, areas, Nil{}), +y: Yes(B.legal(d, c)), +p: Yes(Nat.is_lt(0n, PF.powered(d))),
    +s: Yes(Nat.is_le(k, smelters_of(d))), +m: Yes(B.has_nat(areas, PF.area(d))), +z: Yes(Nat.is_le(PF.area(d), 27n)),
    t: Yes(Nat.is_eq(smelters_of(d), k)) -> Yes(Bool.not(flow) || touches(d)), e: Yes(Nat.is_le(1n+k, smelters_of(d))) | Yes(Nat.is_lt(smelters_of(d), 1n+k))) ->
    Yes(listed(spare, drawing_of(d))):
  match e:
    case Inl{g}:
      Empty.absurd(Yes(listed(spare, drawing_of(d))), A.false_true(legal_met(d, c, top, tt, areas, 1n+k, False{}, Nil{}, c2, y, p, g, m, z, {==})))
    case Inr{g}:
      legal_met(d, c, top, tt, areas, k, flow, spare, c1, y, p, s, m, z,
        t(A.is_eq_of_eq(smelters_of(d), k, A.le_antisym(smelters_of(d), k, PF.lt_succ_e(smelters_of(d), k, g), s))))

# With at least k powered smelters and one of these areas, the design is one of the
# spare drawings. t is asked only of a design with exactly k smelters.
def met_area(+c: Rate.Request, +d: B.Design, +k: Nat, +flow: Bool, +top: Nat, +tt: Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<Drawing>,
    c1: Clean(top, k, flow, areas, spare), c2: Clean(top, 1n+k, False{}, areas, Nil{}), +o: Yes(Nat.is_le(1n, k)), +p: Yes(Nat.is_le(k, PF.powered(d))), +y: Yes(B.legal(d, c)),
    +m: Yes(B.has_nat(areas, PF.area(d))), +z: Yes(Nat.is_le(PF.area(d), 27n)), t: Yes(Nat.is_eq(smelters_of(d), k)) -> Yes(Bool.not(flow) || touches(d))) ->
    Yes(listed(spare, drawing_of(d))):
  gap_go(c, d, k, flow, top, tt, areas, spare, c1, c2, y, A.lt_le_trans(0n, 1n, PF.powered(d), {==}, A.le_trans(1n, k, PF.powered(d), o, p)),
    A.le_trans(k, PF.powered(d), smelters_of(d), p, powered_some(d)), m, z, t, A.le_or_gt(1n+k, smelters_of(d)))

def Asked(-d: B.Design, -k: Nat, -flow: Bool) -> Type:
  Yes(Nat.is_eq(smelters_of(d), k)) -> Yes(Bool.not(flow) || touches(d))

def least_go(+c: Rate.Request, +d: B.Design, +k: Nat, +flow: Bool, +len: Nat, +spare: +List<Drawing>, +top: Nat, +tt: Yes(Nat.is_le(13n, top)),
    c1: Clean(top, k, flow, upto(len, Nat.add(Nat.mul(4n, k), 3n)), spare), c2: Clean(top, 1n+k, False{}, upto(len, Nat.add(Nat.mul(4n, k), 3n)), Nil{}),
    +o: Yes(Nat.is_le(1n, k)), +z: Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), 28n)), +p: Yes(Nat.is_le(k, PF.powered(d))), +y: Yes(B.legal(d, c)),
    +lo: Yes(Nat.is_le(Nat.add(Nat.mul(4n, k), 3n), PF.area(d))),
    t: Asked(d, k, flow), last: Yes(listed(spare, drawing_of(d))) -> Empty,
    e: Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), PF.area(d))) | Yes(Nat.is_lt(PF.area(d), Nat.add(Nat.add(Nat.mul(4n, k), 3n), len)))) ->
    Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), PF.area(d))):
  match e:
    case Inl{r}:
      r
    case Inr{+r}:
      Empty.absurd(Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), PF.area(d))),
        last(met_area(c, d, k, flow, top, tt, upto(len, Nat.add(Nat.mul(4n, k), 3n)), spare, c1, c2, o, p, y,
          upto_has(len, Nat.add(Nat.mul(4n, k), 3n), PF.area(d), lo, r),
          PF.lt_succ_e(PF.area(d), 27n, A.lt_le_trans(PF.area(d), Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), 28n, r, z)), t)))

# At least 4 k + 3 + len tiles, once the scan has met the len areas from 4 k + 3 on.
def least(+c: Rate.Request, +d: B.Design, +k: Nat, +flow: Bool, +len: Nat, +spare: +List<Drawing>, +top: Nat, +tt: Yes(Nat.is_le(13n, top)),
    c1: Clean(top, k, flow, upto(len, Nat.add(Nat.mul(4n, k), 3n)), spare), c2: Clean(top, 1n+k, False{}, upto(len, Nat.add(Nat.mul(4n, k), 3n)), Nil{}),
    +o: Yes(Nat.is_le(1n, k)), +z: Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), 28n)), +p: Yes(Nat.is_le(k, PF.powered(d))), +y: Yes(B.legal(d, c)),
    t: Asked(d, k, flow), last: Yes(listed(spare, drawing_of(d))) -> Empty) -> Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), PF.area(d))):
  least_go(c, d, k, flow, len, spare, top, tt, c1, c2, o, z, p, y, at_least(c, d, k, o, p, y), t, last,
    A.le_or_gt(Nat.add(Nat.add(Nat.mul(4n, k), 3n), len), PF.area(d)))

# ---- The kernel goes through the boxes ----

# The ways of four smelters in 22 tiles, 11 x 2 or 2 x 11, that the scan lets through.
def left_22() -> +List<Drawing>:
  [Drawing{[Cell{1n, 1n}, Cell{1n, 4n}, Cell{1n, 6n}, Cell{1n, 9n}]},
    Drawing{[Cell{1n, 1n}, Cell{1n, 4n}, Cell{1n, 6n}, Cell{1n, 10n}]},
    Drawing{[Cell{1n, 1n}, Cell{1n, 4n}, Cell{1n, 7n}, Cell{1n, 10n}]},
    Drawing{[Cell{1n, 1n}, Cell{1n, 5n}, Cell{1n, 7n}, Cell{1n, 10n}]},
    Drawing{[Cell{1n, 2n}, Cell{1n, 5n}, Cell{1n, 7n}, Cell{1n, 10n}]},
    Drawing{[Cell{1n, 1n}, Cell{4n, 1n}, Cell{6n, 1n}, Cell{9n, 1n}]},
    Drawing{[Cell{1n, 1n}, Cell{4n, 1n}, Cell{6n, 1n}, Cell{10n, 1n}]},
    Drawing{[Cell{1n, 1n}, Cell{4n, 1n}, Cell{7n, 1n}, Cell{10n, 1n}]},
    Drawing{[Cell{1n, 1n}, Cell{5n, 1n}, Cell{7n, 1n}, Cell{10n, 1n}]},
    Drawing{[Cell{2n, 1n}, Cell{5n, 1n}, Cell{7n, 1n}, Cell{10n, 1n}]}]

def seen_1() -> Clean(13n, 1n, False{}, upto(1n, 7n), Nil{}):
  {==}

def seen_1_more() -> Clean(13n, 2n, False{}, upto(1n, 7n), Nil{}):
  {==}

def seen_2() -> Clean(13n, 2n, False{}, upto(1n, 11n), Nil{}):
  {==}

def seen_2_more() -> Clean(13n, 3n, False{}, upto(1n, 11n), Nil{}):
  {==}

def seen_3() -> Clean(13n, 3n, True{}, upto(3n, 15n), Nil{}):
  {==}

def seen_3_more() -> Clean(13n, 4n, False{}, upto(3n, 15n), Nil{}):
  {==}

def seen_4() -> Clean(13n, 4n, True{}, upto(5n, 19n), left_22()):
  {==}

def seen_4_more() -> Clean(13n, 5n, False{}, upto(5n, 19n), Nil{}):
  {==}

def seen_5() -> Clean(13n, 5n, True{}, upto(5n, 23n), Nil{}):
  {==}

def seen_5_more() -> Clean(13n, 6n, False{}, upto(5n, 23n), Nil{}):
  {==}

def seen_3_odd_more() -> Clean(13n, 4n, False{}, [15n, 17n], Nil{}):
  {==}

def seen_3_odd() -> Clean(13n, 3n, False{}, [15n, 17n], Nil{}):
  {==}

def seen_4_odd_more() -> Clean(13n, 5n, False{}, [19n, 21n, 23n], Nil{}):
  {==}

def seen_4_odd() -> Clean(13n, 4n, False{}, [19n, 21n, 23n], Nil{}):
  {==}

def seen_5_odd_more() -> Clean(13n, 6n, False{}, [23n, 25n, 27n], Nil{}):
  {==}

def seen_5_odd() -> Clean(13n, 5n, False{}, [23n, 25n, 27n], Nil{}):
  {==}

# ---- For every design that works, whatever its ports and routes ----

def none_left(-d: B.Design, y: Yes(listed(Nil{}, drawing_of(d)))) -> Empty:
  A.false_true(y)

# A powered smelter needs 8 tiles, two need 12. The 4x2 and the 4x3 have them.
def shared_one(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Yes(Nat.is_le(1n, PF.powered(d))), w: L.works(q, d, n)) -> Yes(Nat.is_le(8n, PF.area(d))):
  least(M.split(q, Nat.sub(n, 1n)), d, 1n, False{}, 1n, Nil{}, 13n, {==}, seen_1(), seen_1_more(), {==}, {==}, p, PF.works_legal(q, d, n, w), e => {==}, y => none_left(d, y))

def shared_two(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Yes(Nat.is_le(2n, PF.powered(d))), w: L.works(q, d, n)) -> Yes(Nat.is_le(12n, PF.area(d))):
  least(M.split(q, Nat.sub(n, 1n)), d, 2n, False{}, 1n, Nil{}, 13n, {==}, seen_2(), seen_2_more(), {==}, {==}, p, PF.works_legal(q, d, n, w), e => {==}, y => none_left(d, y))

# Areas that no working design with so many powered smelters has.
def odd_three(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Yes(Nat.is_le(3n, PF.powered(d))), w: L.works(q, d, n), +m: Yes(B.has_nat([15n, 17n], PF.area(d))), +z: Yes(Nat.is_le(PF.area(d), 27n))) -> Empty:
  A.false_true(met_area(M.split(q, Nat.sub(n, 1n)), d, 3n, False{}, 13n, {==}, [15n, 17n], Nil{}, seen_3_odd(), seen_3_odd_more(), {==}, p, PF.works_legal(q, d, n, w), m, z, e => {==}))

def odd_four(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Yes(Nat.is_le(4n, PF.powered(d))), w: L.works(q, d, n), +m: Yes(B.has_nat([19n, 21n, 23n], PF.area(d))), +z: Yes(Nat.is_le(PF.area(d), 27n))) -> Empty:
  A.false_true(met_area(M.split(q, Nat.sub(n, 1n)), d, 4n, False{}, 13n, {==}, [19n, 21n, 23n], Nil{}, seen_4_odd(), seen_4_odd_more(), {==}, p, PF.works_legal(q, d, n, w), m, z, e => {==}))

def odd_five(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Yes(Nat.is_le(5n, PF.powered(d))), w: L.works(q, d, n), +m: Yes(B.has_nat([23n, 25n, 27n], PF.area(d))), +z: Yes(Nat.is_le(PF.area(d), 27n))) -> Empty:
  A.false_true(met_area(M.split(q, Nat.sub(n, 1n)), d, 5n, False{}, 13n, {==}, [23n, 25n, 27n], Nil{}, seen_5_odd(), seen_5_odd_more(), {==}, p, PF.works_legal(q, d, n, w), m, z, e => {==}))

# ---- With the flow fact as an argument ----
# flow: if the print has exactly k smelters, it touches (see touches). It holds
# where the request needs all k; a print with idle smelters need not touch.

def shared_three(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Yes(Nat.is_le(3n, PF.powered(d))), w: L.works(q, d, n),
    flow: Yes(Nat.is_eq(smelters_of(d), 3n)) -> Yes(touches(d))) -> Yes(Nat.is_le(18n, PF.area(d))):
  least(M.split(q, Nat.sub(n, 1n)), d, 3n, True{}, 3n, Nil{}, 13n, {==}, seen_3(), seen_3_more(), {==}, {==}, p, PF.works_legal(q, d, n, w), flow, y => none_left(d, y))

# last: none of the ten drawings of left_22 is a print that works.
def shared_four(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Yes(Nat.is_le(4n, PF.powered(d))), w: L.works(q, d, n),
    flow: Yes(Nat.is_eq(smelters_of(d), 4n)) -> Yes(touches(d)), last: Yes(listed(left_22(), drawing_of(d))) -> Empty) -> Yes(Nat.is_le(24n, PF.area(d))):
  least(M.split(q, Nat.sub(n, 1n)), d, 4n, True{}, 5n, left_22(), 13n, {==}, seen_4(), seen_4_more(), {==}, {==}, p, PF.works_legal(q, d, n, w), flow, last)

def shared_five(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Yes(Nat.is_le(5n, PF.powered(d))), w: L.works(q, d, n),
    flow: Yes(Nat.is_eq(smelters_of(d), 5n)) -> Yes(touches(d))) -> Yes(Nat.is_le(28n, PF.area(d))):
  least(M.split(q, Nat.sub(n, 1n)), d, 5n, True{}, 5n, Nil{}, 13n, {==}, seen_5(), seen_5_more(), {==}, {==}, p, PF.works_legal(q, d, n, w), flow, y => none_left(d, y))
