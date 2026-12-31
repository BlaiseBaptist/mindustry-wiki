import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./SharedSize.bend as S
import ./SizesPorts.bend as Po

# The ways to stand smelters in a box, once more: SharedSize's scan with a stronger last test. Every
# smelter needs a node of its own choice that the laser reaches, on a free cell which leaves room for the
# belts and for three ports.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- One node ----

# A node on cell v reaches a smelter with its corner on s: less than 6 tiles, counted in halves.
def near(v: S.Cell, s: S.Cell) -> Bool:
  match v s:
    case S.Cell{i, j} S.Cell{g, l}:
      Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, i), 1n), g, 2n)), B.square(B.gap(Nat.add(Nat.mul(2n, j), 1n), l, 2n))), 144n)

# These four are Tight.bend's and Flow.bend's, said again so that the files of the scan need less.
def outer_sides(+w: Nat, +h: Nat, c: S.Cell) -> Nat:
  match c:
    case S.Cell{+i, +j}:
      Nat.add(Nat.add(PF.bit(Nat.is_le(w, i)), PF.bit(Nat.is_le(i, 1n))), Nat.add(PF.bit(Nat.is_le(h, j)), PF.bit(Nat.is_le(j, 1n))))

def beside(ts: +List<S.Cell>, +s: S.Cell, +c: S.Cell) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{+t, r}:
      (Bool.not(S.same(t, s)) && S.has(S.ring(t), c)) || beside(r, s, c)

def narrow(ts: +List<S.Cell>, +s: S.Cell, +c: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, r}:
      (S.same(t, s) || (Bool.not(S.has(S.ring(t), c)) || Nat.is_le(S.len(S.frees(S.ring(t), w, h, ss, v)), 3n))) && narrow(r, s, c, w, h, ss, v)

def settled(fs: +List<S.Cell>, +s: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match fs:
    case Nil{}:
      False{}
    case Con{+c, Nil{}}:
      S.some(S.frees(S.around(c), w, h, ss, v)) || ((Nat.is_le(2n, outer_sides(w, h, c)) && beside(ss, s, c)) || Bool.not(narrow(ss, s, c, w, h, ss, v)))
    case Con{c, Con{d, r}}:
      True{}

def all_settled(qs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+s, r}:
      settled(S.frees(S.ring(s), w, h, ss, v), s, w, h, ss, v) && all_settled(r, w, h, ss, v)

def two_rims(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  Nat.is_le(2n, S.len(S.rims(S.cells(w, h), w, h, ss, v)))

def three_open(rs: +List<S.Cell>, +w: Nat, +h: Nat) -> Bool:
  +r = rs
  Bool.not(Po.no_three(r, r, w, h))

# The node may stand on v: the cell is free, three ports fit, and no smelter is shut in.
def fits(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  Bool.not(S.taken(ss, v)) && (two_rims(w, h, ss, v) && (all_settled(ss, w, h, ss, v) && three_open(S.rims(S.cells(w, h), w, h, ss, v), w, h)))

def spots(vs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>) -> +List<S.Cell>:
  match vs:
    case Nil{}:
      Nil{}
    case Con{+v, r}:
      S.keep(fits(w, h, ss, v), v, spots(r, w, h, ss))

def one_near(vs: +List<S.Cell>, +s: S.Cell) -> Bool:
  match vs:
    case Nil{}:
      False{}
    case Con{v, r}:
      near(v, s) || one_near(r, s)

# Every smelter of qs has one of the spots vs in reach.
def each_near(qs: +List<S.Cell>, +vs: +List<S.Cell>) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+s, r}:
      one_near(vs, s) && each_near(r, vs)

# ---- One smelter too many ----

# No free cell beside the smelter: it can't be fed.
def lonely(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +s: S.Cell) -> Bool:
  Bool.not(S.some(S.frees(S.ring(s), w, h, ss, v)))

# Such a smelter other than s.
def lonely_too(qs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +s: S.Cell) -> Bool:
  match qs:
    case Nil{}:
      False{}
    case Con{+t, r}:
      (Bool.not(S.same(s, t)) && lonely(w, h, ss, v, t)) || lonely_too(r, w, h, ss, v, s)

def two_lonely(qs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match qs:
    case Nil{}:
      False{}
    case Con{+s, r}:
      (lonely(w, h, ss, v, s) && lonely_too(ss, w, h, ss, v, s)) || two_lonely(r, w, h, ss, v)

# The node may stand on v though more than k smelters stand: two ports fit, and there are two too many,
# or no two that can't be fed.
def spare_fits(+k: Nat, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  Bool.not(S.taken(ss, v)) && (two_rims(w, h, ss, v) && (Nat.is_le(1n+k, S.len(ss)) || Bool.not(two_lonely(ss, w, h, ss, v))))

def no_spare(vs: +List<S.Cell>, +k: Nat, +w: Nat, +h: Nat, +ss: +List<S.Cell>) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      Bool.not(spare_fits(k, w, h, ss, v)) && no_spare(r, k, w, h, ss)

# ---- The scan ----

# all: k smelters stand and each of them works. Otherwise k is one more than have to work.
def leaf(all: Bool, +k: Nat, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +ss: +List<S.Cell>) -> Bool:
  match all:
    case True{}:
      Bool.not(each_near(ss, spots(S.cells(w, h), w, h, ss))) || S.listed(left, ss)
    case False{}:
      no_spare(S.cells(w, h), k, w, h, ss) || S.listed(left, ss)

def scan(cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +acc: +List<S.Cell>) -> Bool:
  match cs:
    case Nil{}:
      Bool.not(Nat.is_le(k, S.len(acc))) || leaf(all, k, w, h, left, acc)
    case Con{+c, +r}:
      Bool.not(Nat.is_le(k, Nat.add(1n+S.len(r), S.len(acc)))) ||
        (scan(r, k, all, w, h, left, acc) && (S.crosses(acc, c) || scan(r, k, all, w, h, left, c <> acc)))

# ---- The scan in pieces ----

# Each {==} below goes through one box, or through the ways in which the first
# smelter stands on some of its cells, so that none needs much of the kernel's fuel.
def box_scan(+w: Nat, +h: Nat, +k: Nat, +all: Bool, +left: +List<S.Drawing>) -> Bool:
  scan(S.cells(A.pred(w), A.pred(h)), k, all, w, h, left, Nil{})

def drop(m: Nat, cs: +List<S.Cell>) -> +List<S.Cell>:
  match m cs:
    case 0n cs:
      cs
    case 1n+p Nil{}:
      Nil{}
    case 1n+p Con{c, r}:
      drop(p, r)

# The same with smelters that stand already: the next one stands on one of the first m cells.
def ways(m: Nat, cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +acc: +List<S.Cell>) -> Bool:
  match m cs:
    case 0n _:
      True{}
    case 1n+p Nil{}:
      True{}
    case 1n+p Con{+c, +r}:
      (S.crosses(acc, c) || scan(r, k, all, w, h, left, c <> acc)) && ways(p, r, k, all, w, h, left, acc)

def ways_join(m: Nat, cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +acc: +List<S.Cell>, +x: Yes(ways(m, cs, k, all, w, h, left, acc)),
    y: Yes(scan(drop(m, cs), k, all, w, h, left, acc))) -> Yes(scan(cs, k, all, w, h, left, acc)):
  match m cs:
    case 0n cs:
      y
    case 1n+p Nil{}:
      y
    case 1n+p Con{+c, +r}:
      +a = {S.crosses(acc, c) || scan(r, k, all, w, h, left, c <> acc) : Bool}
      +b = {scan(r, k, all, w, h, left, acc) : Bool}
      PF.or_r(Bool.not(Nat.is_le(k, Nat.add(1n+S.len(r), S.len(acc)))), b && a,
        Pl.and_i(b, a, ways_join(p, r, k, all, w, h, left, acc, Pl.and_r(a, ways(p, r, k, all, w, h, left, acc), x), y),
          Pl.and_l(a, ways(p, r, k, all, w, h, left, acc), x)))

def ways_add(m: Nat, +n: Nat, cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +acc: +List<S.Cell>, +x: Yes(ways(m, cs, k, all, w, h, left, acc)),
    y: Yes(ways(n, drop(m, cs), k, all, w, h, left, acc))) -> Yes(ways(Nat.add(m, n), cs, k, all, w, h, left, acc)):
  match m cs:
    case 0n cs:
      y
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{+c, +r}:
      +a = {S.crosses(acc, c) || scan(r, k, all, w, h, left, c <> acc) : Bool}
      Pl.and_i(a, ways(Nat.add(p, n), r, k, all, w, h, left, acc), Pl.and_l(a, ways(p, r, k, all, w, h, left, acc), x),
        ways_add(p, n, r, k, all, w, h, left, acc, Pl.and_r(a, ways(p, r, k, all, w, h, left, acc), x), y))

# The smelters that stand are given by a path: how many cells are passed over before each. What is left to
# do there: all ways to go on after the first m cells, or only those with the next smelter on one of the n
# cells after them.
type Task is Data:
  Rest{m: Nat}
  Next{m: Nat, n: Nat}

def do_task(t: Task, cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +acc: +List<S.Cell>) -> Bool:
  match t:
    case Rest{m}:
      scan(drop(m, cs), k, all, w, h, left, acc)
    case Next{m, n}:
      ways(n, drop(m, cs), k, all, w, h, left, acc)

def head_or(cs: +List<S.Cell>, +c: S.Cell) -> S.Cell:
  match cs:
    case Nil{}:
      c
    case Con{+b, r}:
      b

def tail(cs: +List<S.Cell>) -> +List<S.Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{b, +r}:
      r

def is_end(cs: +List<S.Cell>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{b, r}:
      False{}

def walk(ms: +List<Nat>, +t: Task, +cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +acc: +List<S.Cell>) -> Bool:
  match ms:
    case Nil{}:
      do_task(t, cs, k, all, w, h, left, acc)
    case Con{+m, +r}:
      +ds = drop(m, cs)
      +c = head_or(ds, S.Cell{0n, 0n})
      is_end(ds) || (S.crosses(acc, c) || walk(r, t, tail(ds), k, all, w, h, left, c <> acc))

def snoc(ms: +List<Nat>, +m: Nat) -> +List<Nat>:
  match ms:
    case Nil{}:
      [m]
    case Con{+a, +r}:
      a <> snoc(r, m)

def or_map(a: Bool, -b: Bool, -c: Bool, x: Yes(a || b), f: Yes(b) -> Yes(c)) -> Yes(a || c):
  match a:
    case True{}:
      {==}
    case False{}:
      f(x)

def or_two(a: Bool, -b: Bool, -c: Bool, -d: Bool, x: Yes(a || b), y: Yes(a || c), f: Yes(b) -> Yes(c) -> Yes(d)) -> Yes(a || d):
  match a:
    case True{}:
      {==}
    case False{}:
      f(x)(y)

# What follows the first m cells, and the smelter on one of them: all.
def walk_join(ms: +List<Nat>, +m: Nat, +cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +acc: +List<S.Cell>, x: Yes(walk(ms, Next{0n, m}, cs, k, all, w, h, left, acc)), y: Yes(walk(ms, Rest{m}, cs, k, all, w, h, left, acc))) ->
    Yes(walk(ms, Rest{0n}, cs, k, all, w, h, left, acc)):
  match ms:
    case Nil{}:
      ways_join(m, cs, k, all, w, h, left, acc, x, y)
    case Con{+a, +r}:
      +ds = {drop(a, cs) : +List<S.Cell>}
      +c = {head_or(ds, S.Cell{0n, 0n}) : S.Cell}
      +wx = {walk(r, Next{0n, m}, tail(ds), k, all, w, h, left, c <> acc) : Bool}
      +wy = {walk(r, Rest{m}, tail(ds), k, all, w, h, left, c <> acc) : Bool}
      +wz = {walk(r, Rest{0n}, tail(ds), k, all, w, h, left, c <> acc) : Bool}
      or_two(is_end(ds), S.crosses(acc, c) || wx, S.crosses(acc, c) || wy, S.crosses(acc, c) || wz, x, y,
        u => v => or_two(S.crosses(acc, c), wx, wy, wz, u, v, i => j => walk_join(r, m, tail(ds), k, all, w, h, left, c <> acc, i, j)))

def walk_add(ms: +List<Nat>, +m: Nat, +n: Nat, +cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +acc: +List<S.Cell>, x: Yes(walk(ms, Next{0n, m}, cs, k, all, w, h, left, acc)), y: Yes(walk(ms, Next{m, n}, cs, k, all, w, h, left, acc))) ->
    Yes(walk(ms, Next{0n, Nat.add(m, n)}, cs, k, all, w, h, left, acc)):
  match ms:
    case Nil{}:
      ways_add(m, n, cs, k, all, w, h, left, acc, x, y)
    case Con{+a, +r}:
      +ds = {drop(a, cs) : +List<S.Cell>}
      +c = {head_or(ds, S.Cell{0n, 0n}) : S.Cell}
      +wx = {walk(r, Next{0n, m}, tail(ds), k, all, w, h, left, c <> acc) : Bool}
      +wy = {walk(r, Next{m, n}, tail(ds), k, all, w, h, left, c <> acc) : Bool}
      +wz = {walk(r, Next{0n, Nat.add(m, n)}, tail(ds), k, all, w, h, left, c <> acc) : Bool}
      or_two(is_end(ds), S.crosses(acc, c) || wx, S.crosses(acc, c) || wy, S.crosses(acc, c) || wz, x, y,
        u => v => or_two(S.crosses(acc, c), wx, wy, wz, u, v, i => j => walk_add(r, m, n, tail(ds), k, all, w, h, left, c <> acc, i, j)))

def one_way(ds: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +acc: +List<S.Cell>, x: Yes(is_end(ds) || (S.crosses(acc, head_or(ds, S.Cell{0n, 0n})) || scan(tail(ds), k, all, w, h, left, head_or(ds, S.Cell{0n, 0n}) <> acc)))) -> Yes(ways(1n, ds, k, all, w, h, left, acc)):
  match ds:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      Pl.and_i(S.crosses(acc, c) || scan(r, k, all, w, h, left, c <> acc), True{}, x, {==})

# One place for the next smelter, from a longer path.
def walk_one(ms: +List<Nat>, +m: Nat, +cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +acc: +List<S.Cell>, x: Yes(walk(snoc(ms, m), Rest{0n}, cs, k, all, w, h, left, acc))) -> Yes(walk(ms, Next{m, 1n}, cs, k, all, w, h, left, acc)):
  match ms:
    case Nil{}:
      one_way(drop(m, cs), k, all, w, h, left, acc, x)
    case Con{+a, +r}:
      +ds = {drop(a, cs) : +List<S.Cell>}
      +c = {head_or(ds, S.Cell{0n, 0n}) : S.Cell}
      +wx = {walk(snoc(r, m), Rest{0n}, tail(ds), k, all, w, h, left, c <> acc) : Bool}
      +wz = {walk(r, Next{m, 1n}, tail(ds), k, all, w, h, left, c <> acc) : Bool}
      or_map(is_end(ds), S.crosses(acc, c) || wx, S.crosses(acc, c) || wz, x, u => or_map(S.crosses(acc, c), wx, wz, u, v => walk_one(r, m, tail(ds), k, all, w, h, left, c <> acc, v)))

# These laws are stated for any box, so that the kernel does not go through the scan again to compare two
# ways of writing it.
def path(+ms: +List<Nat>, +t: Task, +w: Nat, +h: Nat, +k: Nat, +all: Bool, +left: +List<S.Drawing>) -> Bool:
  walk(ms, t, S.cells(A.pred(w), A.pred(h)), k, all, w, h, left, Nil{})

def path_join(+ms: +List<Nat>, +m: Nat, +w: Nat, +h: Nat, +k: Nat, +all: Bool, +left: +List<S.Drawing>, x: Yes(path(ms, Next{0n, m}, w, h, k, all, left)), y: Yes(path(ms, Rest{m}, w, h, k, all, left))) -> Yes(path(ms, Rest{0n}, w, h, k, all, left)):
  walk_join(ms, m, S.cells(A.pred(w), A.pred(h)), k, all, w, h, left, Nil{}, x, y)

def path_add(+ms: +List<Nat>, +m: Nat, +n: Nat, +w: Nat, +h: Nat, +k: Nat, +all: Bool, +left: +List<S.Drawing>, x: Yes(path(ms, Next{0n, m}, w, h, k, all, left)), y: Yes(path(ms, Next{m, n}, w, h, k, all, left))) -> Yes(path(ms, Next{0n, Nat.add(m, n)}, w, h, k, all, left)):
  walk_add(ms, m, n, S.cells(A.pred(w), A.pred(h)), k, all, w, h, left, Nil{}, x, y)

def path_one(+ms: +List<Nat>, +m: Nat, +w: Nat, +h: Nat, +k: Nat, +all: Bool, +left: +List<S.Drawing>, x: Yes(path(snoc(ms, m), Rest{0n}, w, h, k, all, left))) -> Yes(path(ms, Next{m, 1n}, w, h, k, all, left)):
  walk_one(ms, m, S.cells(A.pred(w), A.pred(h)), k, all, w, h, left, Nil{}, x)

def path_box(+w: Nat, +h: Nat, +k: Nat, +all: Bool, +left: +List<S.Drawing>, x: Yes(path(Nil{}, Rest{0n}, w, h, k, all, left))) -> Yes(box_scan(w, h, k, all, left)):
  x

def boxes(bs: +List<S.Cell>, +areas: +List<Nat>, +k: Nat, +all: Bool, +left: +List<S.Drawing>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{S.Cell{+w, +h}, r}:
      (Bool.not(B.has_nat(areas, Nat.mul(w, h))) || box_scan(w, h, k, all, left)) && boxes(r, areas, k, all, left)

def Clean(+top: Nat, +k: Nat, +all: Bool, +areas: +List<Nat>, +left: +List<S.Drawing>) -> Data:
  Yes(boxes(S.cells(top, top), areas, k, all, left))

# All these boxes are gone through.
def each_box(ks: +List<S.Cell>, +k: Nat, +all: Bool, +left: +List<S.Drawing>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{S.Cell{+w, +h}, r}:
      box_scan(w, h, k, all, left) && each_box(r, k, all, left)

def add_box(+w: Nat, +h: Nat, +r: +List<S.Cell>, +k: Nat, +all: Bool, +left: +List<S.Drawing>, x: Yes(box_scan(w, h, k, all, left)), y: Yes(each_box(r, k, all, left))) ->
    Yes(each_box(S.Cell{w, h} <> r, k, all, left)):
  Pl.and_i(box_scan(w, h, k, all, left), each_box(r, k, all, left), x, y)

def box_of(b: S.Cell, +k: Nat, +all: Bool, +left: +List<S.Drawing>) -> Bool:
  match b:
    case S.Cell{+w, +h}:
      box_scan(w, h, k, all, left)

def each_at(ks: +List<S.Cell>, +k: Nat, +all: Bool, +left: +List<S.Drawing>, +w: Nat, +h: Nat, i: Yes(S.has(ks, S.Cell{w, h})), +y: Yes(each_box(ks, k, all, left))) ->
    Yes(box_scan(w, h, k, all, left)):
  match ks:
    case Nil{}:
      Empty.absurd(Yes(box_scan(w, h, k, all, left)), A.false_true(i))
    case Con{S.Cell{+a, +b}, +r}:
      S.either(S.same(S.Cell{a, b}, S.Cell{w, h}), S.has(r, S.Cell{w, h}), Yes(box_scan(w, h, k, all, left)), i,
        e => (%S.same_eq(S.Cell{a, b}, S.Cell{w, h}, e) : Yes(box_of(_, k, all, left)) Pl.and_l(box_scan(a, b, k, all, left), each_box(r, k, all, left), y)),
        e => each_at(r, k, all, left, w, h, e, Pl.and_r(box_scan(a, b, k, all, left), each_box(r, k, all, left), y)))

# Every box of one of the areas is in ks.
def covered(bs: +List<S.Cell>, +areas: +List<Nat>, +ks: +List<S.Cell>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{S.Cell{+w, +h}, r}:
      (Bool.not(B.has_nat(areas, Nat.mul(w, h))) || S.has(ks, S.Cell{w, h})) && covered(r, areas, ks)

def either_box(b: Bool, -c: Bool, -d: Bool, y: Yes(Bool.not(b) || c), f: Yes(c) -> Yes(d)) -> Yes(Bool.not(b) || d):
  match b:
    case True{}:
      f(y)
    case False{}:
      {==}

def boxes_from(bs: +List<S.Cell>, +areas: +List<Nat>, +k: Nat, +all: Bool, +left: +List<S.Drawing>, +ks: +List<S.Cell>, +c: Yes(covered(bs, areas, ks)),
    +y: Yes(each_box(ks, k, all, left))) -> Yes(boxes(bs, areas, k, all, left)):
  match bs:
    case Nil{}:
      {==}
    case Con{S.Cell{+w, +h}, +r}:
      +n = {B.has_nat(areas, Nat.mul(w, h)) : Bool}
      +i = {S.has(ks, S.Cell{w, h}) : Bool}
      Pl.and_i(Bool.not(n) || box_scan(w, h, k, all, left), boxes(r, areas, k, all, left),
        either_box(n, i, box_scan(w, h, k, all, left), Pl.and_l(Bool.not(n) || i, covered(r, areas, ks), c), e => each_at(ks, k, all, left, w, h, e, y)),
        boxes_from(r, areas, k, all, left, ks, Pl.and_r(Bool.not(n) || i, covered(r, areas, ks), c), y))

def clean_from(+top: Nat, +k: Nat, +all: Bool, +areas: +List<Nat>, +left: +List<S.Drawing>, +ks: +List<S.Cell>, +c: Yes(covered(S.cells(top, top), areas, ks)),
    +y: Yes(each_box(ks, k, all, left))) -> Clean(top, k, all, areas, left):
  boxes_from(S.cells(top, top), areas, k, all, left, ks, c, y)
