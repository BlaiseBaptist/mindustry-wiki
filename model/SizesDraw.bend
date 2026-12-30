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

# The first smelter stands on one of the first m cells.
def starts(m: Nat, cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>) -> Bool:
  match m cs:
    case 0n _:
      True{}
    case 1n+p Nil{}:
      True{}
    case 1n+p Con{+c, +r}:
      scan(r, k, all, w, h, left, [c]) && starts(p, r, k, all, w, h, left)

def drop(m: Nat, cs: +List<S.Cell>) -> +List<S.Cell>:
  match m cs:
    case 0n cs:
      cs
    case 1n+p Nil{}:
      Nil{}
    case 1n+p Con{c, r}:
      drop(p, r)

def first_join(m: Nat, cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +x: Yes(starts(m, cs, k, all, w, h, left)),
    y: Yes(scan(drop(m, cs), k, all, w, h, left, Nil{}))) -> Yes(scan(cs, k, all, w, h, left, Nil{})):
  match m cs:
    case 0n cs:
      y
    case 1n+p Nil{}:
      y
    case 1n+p Con{+c, +r}:
      +a = {scan(r, k, all, w, h, left, [c]) : Bool}
      +b = {scan(r, k, all, w, h, left, Nil{}) : Bool}
      PF.or_r(Bool.not(Nat.is_le(k, Nat.add(1n+S.len(r), 0n))), b && a,
        Pl.and_i(b, a, first_join(p, r, k, all, w, h, left, Pl.and_r(a, starts(p, r, k, all, w, h, left), x), y),
          Pl.and_l(a, starts(p, r, k, all, w, h, left), x)))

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

# The first smelter stands on the first cell. The second one stands on one of the n cells after the
# next m (next_ways), or later (next_rest).
def next_ways(+m: Nat, +n: Nat, cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, +r}:
      ways(n, drop(m, r), k, all, w, h, left, [c])

def next_rest(+m: Nat, cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, +r}:
      scan(drop(m, r), k, all, w, h, left, [c])

def next_add(+m: Nat, +n: Nat, cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +x: Yes(next_ways(0n, m, cs, k, all, w, h, left)), y: Yes(next_ways(m, n, cs, k, all, w, h, left))) -> Yes(next_ways(0n, Nat.add(m, n), cs, k, all, w, h, left)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      ways_add(m, n, r, k, all, w, h, left, [c], x, y)

def next_join(+m: Nat, cs: +List<S.Cell>, +k: Nat, +all: Bool, +w: Nat, +h: Nat, +left: +List<S.Drawing>, +x: Yes(next_ways(0n, m, cs, k, all, w, h, left)), y: Yes(next_rest(m, cs, k, all, w, h, left))) -> Yes(starts(1n, cs, k, all, w, h, left)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      Pl.and_i(scan(r, k, all, w, h, left, [c]), True{}, ways_join(m, r, k, all, w, h, left, [c], x, y), {==})

# These laws are stated for any box, so that the kernel does not go through the
# scan again to compare two ways of writing it.
def box_first(+m: Nat, +w: Nat, +h: Nat, +k: Nat, +all: Bool, +left: +List<S.Drawing>, +x: Yes(starts(m, S.cells(A.pred(w), A.pred(h)), k, all, w, h, left)),
    y: Yes(scan(drop(m, S.cells(A.pred(w), A.pred(h))), k, all, w, h, left, Nil{}))) -> Yes(box_scan(w, h, k, all, left)):
  first_join(m, S.cells(A.pred(w), A.pred(h)), k, all, w, h, left, x, y)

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
