import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./SharedSize.bend as S

# Every way to stand k smelters and one more 2x2 block in a small box, when with
# just k smelters each of them must touch a cell of the box that is neither a
# smelter's nor the block's. In the boxes of fewer than 8, 12, 18, 24 and 28
# tiles there is none for 1, 2, 3, 4 and 5 smelters (seen_1 .. seen_5).
# The cells and drawings are SharedSize's.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The block ----

# c: its lower left cell.
def right(c: S.Cell) -> S.Cell:
  match c:
    case S.Cell{i, j}:
      S.Cell{1n+i, j}

def above(c: S.Cell) -> S.Cell:
  match c:
    case S.Cell{i, j}:
      S.Cell{i, 1n+j}

# It stands on a smelter.
def over(+ss: +List<S.Cell>, +c: S.Cell) -> Bool:
  (S.taken(ss, c) || S.taken(ss, right(c))) || (S.taken(ss, above(c)) || S.taken(ss, right(above(c))))

# A cell of the box with nothing of the kind on it.
def open(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +c: S.Cell, +x: S.Cell) -> Bool:
  S.in_box(w, h, x) && (Bool.not(S.taken(ss, x)) &&
    (Bool.not(S.same(c, x)) && (Bool.not(S.same(right(c), x)) && (Bool.not(S.same(above(c), x)) && Bool.not(S.same(right(above(c)), x))))))

def some_open(xs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +c: S.Cell) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      open(w, h, ss, c, x) || some_open(r, w, h, ss, c)

# Each of the smelters qs touches such a cell.
def all_open(qs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +c: S.Cell) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{s, r}:
      some_open(S.ring(s), w, h, ss, c) && all_open(r, w, h, ss, c)

# ---- The scan ----

def shut(+k: Nat, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +c: S.Cell) -> Bool:
  over(ss, c) || (Nat.is_le(S.len(ss), k) && Bool.not(all_open(ss, w, h, ss, c)))

def all_shut(cs: +List<S.Cell>, +k: Nat, +w: Nat, +h: Nat, +ss: +List<S.Cell>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      shut(k, w, h, ss, c) && all_shut(r, k, w, h, ss)

def leaf(+k: Nat, +w: Nat, +h: Nat, +ss: +List<S.Cell>) -> Bool:
  all_shut(S.cells(A.pred(w), A.pred(h)), k, w, h, ss)

# As SharedSize.scan, with another test at the end.
def scan(cs: +List<S.Cell>, +k: Nat, +w: Nat, +h: Nat, +acc: +List<S.Cell>) -> Bool:
  match cs:
    case Nil{}:
      Bool.not(Nat.is_le(k, S.len(acc))) || leaf(k, w, h, acc)
    case Con{+c, +r}:
      Bool.not(Nat.is_le(k, Nat.add(1n+S.len(r), S.len(acc)))) ||
        (scan(r, k, w, h, acc) && (S.crosses(acc, c) || scan(r, k, w, h, c <> acc)))

def box_shut(+w: Nat, +h: Nat, +k: Nat) -> Bool:
  scan(S.cells(A.pred(w), A.pred(h)), k, w, h, Nil{})

def boxes(bs: +List<S.Cell>, +g: Nat, +k: Nat) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{S.Cell{+w, +h}, r}:
      (Bool.not(Nat.is_lt(Nat.mul(w, h), g)) || box_shut(w, h, k)) && boxes(r, g, k)

# No box of fewer than g tiles and up to top x top takes them.
def Clean(+top: Nat, +k: Nat, +g: Nat) -> Data:
  Yes(boxes(S.cells(top, top), g, k))

def seen_1() -> Clean(13n, 1n, 8n):
  {==}

def seen_2() -> Clean(13n, 2n, 12n):
  {==}

def seen_3() -> Clean(13n, 3n, 18n):
  {==}

def seen_4() -> Clean(13n, 4n, 24n):
  {==}

def seen_5() -> Clean(13n, 5n, 28n):
  {==}

# ---- What the scan says of a drawing ----

def shut_at(cs: +List<S.Cell>, +k: Nat, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +c: S.Cell, y: Yes(S.has(cs, c)), +e: Yes(all_shut(cs, k, w, h, ss))) -> Yes(shut(k, w, h, ss, c)):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(shut(k, w, h, ss, c)), A.false_true(y))
    case Con{+b, +r}:
      S.either(S.same(b, c), S.has(r, c), Yes(shut(k, w, h, ss, c)), y,
        +z => (%S.same_eq(b, c, z) : Yes(shut(k, w, h, ss, _)) Pl.and_l(shut(k, w, h, ss, b), all_shut(r, k, w, h, ss), e)),
        z => shut_at(r, k, w, h, ss, c, z, Pl.and_r(shut(k, w, h, ss, b), all_shut(r, k, w, h, ss), e)))

def scan_step(b: Bool, +c: S.Cell, +r: +List<S.Cell>, +k: Nat, +w: Nat, +h: Nat, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>,
    +e: {S.corner_at(us, p, q, c) == b : Bool}, +y: Yes(scan(r, k, w, h, acc) && (S.crosses(acc, c) || scan(r, k, w, h, c <> acc))),
    no: Yes(b) -> Yes(S.crosses(acc, c)) -> Empty) -> Yes(scan(r, k, w, h, S.keep(b, c, acc))):
  match b:
    case True{}:
      PF.or_no(S.crosses(acc, c), scan(r, k, w, h, c <> acc), Pl.not_i(S.crosses(acc, c), no({==})),
        Pl.and_r(scan(r, k, w, h, acc), S.crosses(acc, c) || scan(r, k, w, h, c <> acc), y))
    case False{}:
      Pl.and_l(scan(r, k, w, h, acc), S.crosses(acc, c) || scan(r, k, w, h, c <> acc), y)

def scan_sound(cs: +List<S.Cell>, +k: Nat, +w: Nat, +h: Nat, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>,
    +a: Yes(B.apart(us)), +e: Yes(S.every(acc, us, p, q)), +y: Yes(scan(cs, k, w, h, acc)), +n: Yes(Nat.is_le(k, Nat.add(S.cnt(cs, us, p, q), S.len(acc))))) ->
    Yes(leaf(k, w, h, S.gather(cs, us, p, q, acc))):
  match cs:
    case Nil{}:
      S.second(Nat.is_le(k, S.len(acc)), leaf(k, w, h, acc), y, n)
    case Con{+c, +r}:
      +b = {S.corner_at(us, p, q, c) : Bool}
      +rest = {scan(r, k, w, h, acc) && (S.crosses(acc, c) || scan(r, k, w, h, c <> acc)) : Bool}
      scan_sound(r, k, w, h, us, p, q, S.keep(b, c, acc), a, S.every_keep(b, c, acc, us, p, q, {==}, e),
        scan_step(b, c, r, k, w, h, us, p, q, acc, {==},
          S.second(Nat.is_le(k, Nat.add(1n+S.len(r), S.len(acc))), rest, y, A.le_trans(k, Nat.add(S.cnt(c <> r, us, p, q), S.len(acc)), Nat.add(1n+S.len(r), S.len(acc)), n,
            A.add_le_add_r(S.cnt(c <> r, us, p, q), 1n+S.len(r), S.len(acc), S.cnt_le(c <> r, us, p, q)))),
          z => x => S.cell_cross(c, acc, us, p, q, a, e, z, x)),
        (%S.len_keep(b, c, S.cnt(r, us, p, q), acc) : {Nat.is_le(k, _) == True{} : Bool} n))

def boxes_at(bs: +List<S.Cell>, +g: Nat, +k: Nat, +w: Nat, +h: Nat, y: Yes(S.has(bs, S.Cell{w, h})), +m: Yes(Nat.is_lt(Nat.mul(w, h), g)), +n: Yes(boxes(bs, g, k))) -> Yes(box_shut(w, h, k)):
  match bs:
    case Nil{}:
      Empty.absurd(Yes(box_shut(w, h, k)), A.false_true(y))
    case Con{S.Cell{+a, +b}, +r}:
      +t = {Bool.not(Nat.is_lt(Nat.mul(a, b), g)) || box_shut(a, b, k) : Bool}
      S.either(S.same(S.Cell{a, b}, S.Cell{w, h}), S.has(r, S.Cell{w, h}), Yes(box_shut(w, h, k)), y,
        +e => S.second(Nat.is_lt(Nat.mul(w, h), g), box_shut(w, h, k),
          (%PF.same_nat(a, w, Pl.and_l(Nat.is_eq(a, w), Nat.is_eq(b, h), e)) : Yes(Bool.not(Nat.is_lt(Nat.mul(_, h), g)) || box_shut(_, h, k))
           %PF.same_nat(b, h, Pl.and_r(Nat.is_eq(a, w), Nat.is_eq(b, h), e)) : Yes(Bool.not(Nat.is_lt(Nat.mul(a, _), g)) || box_shut(a, _, k))
           Pl.and_l(t, boxes(r, g, k), n)), m),
        e => boxes_at(r, g, k, w, h, e, m, Pl.and_r(t, boxes(r, g, k), n)))

# With at least k smelters in fewer than g tiles, the drawing and any place c of
# the block are shut. The first half is SharedSize.box_met.
def box_met(+tiles: +List<B.Tile>, +top: Nat, +tt: Yes(Nat.is_le(13n, top)), +g: Nat, +k: Nat, c: Clean(top, k, g), +gg: Yes(Nat.is_le(g, 28n)),
    +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +a: Yes(B.apart(B.shift(tiles))), +n: Yes(Nat.is_le(k, PF.smelter_count(tiles))),
    +z: Yes(Nat.is_lt(PF.area_of(B.bounds(tiles)), g))) -> Yes(leaf(k, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles))):
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +b = {B.bounds(tiles) : B.Bounds}
  +us = {B.shift(tiles) : +List<B.Tile>}
  +cs = {S.cells(A.pred(w), A.pred(h)) : +List<S.Cell>}
  +w2 = {S.two_side(b, Pl.X{}, wx) : Yes(Nat.is_le(2n, w))}
  +h2 = {S.two_side(b, Pl.Y{}, wy) : Yes(Nat.is_le(2n, h))}
  +m = {(%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : Yes(Nat.is_lt(_, g)) z) : Yes(Nat.is_lt(Nat.mul(w, h), g))}
  +s = {A.succ_le_of_lt(Nat.mul(w, h), 28n, A.lt_le_trans(Nat.mul(w, h), g, 28n, m, gg)) : Yes(Nat.is_le(Nat.mul(w, h), 27n))}
  +s2 = {(%A.mul_comm(w, h) : Yes(Nat.is_le(_, 27n)) s) : Yes(Nat.is_le(Nat.mul(h, w), 27n))}
  scan_sound(cs, k, w, h, us, S.base_x(tiles), S.base_y(tiles), Nil{}, a, {==},
    boxes_at(S.cells(top, top), g, k, w, h,
      S.in_cells(top, top, w, h, A.lt_le_trans(0n, 2n, w, {==}, w2), A.le_trans(w, 13n, top, S.side_small(w, h, s, h2, A.le_or_gt(w, 13n)), tt),
        A.lt_le_trans(0n, 2n, h, {==}, h2), A.le_trans(h, 13n, top, S.side_small(h, w, s2, w2, A.le_or_gt(h, 13n)), tt)),
      m, c),
    (%Equal.sym(Nat, Nat.add(S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), 0n), S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), A.add_zero(S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)))) :
        Yes(Nat.is_le(k, _))
     A.le_trans(k, PF.smelter_count(us), S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)),
       (%Equal.sym(Nat, PF.smelter_count(us), PF.smelter_count(tiles), S.count_shift(tiles)) : Yes(Nat.is_le(k, _)) n),
       S.cnt_all(us, cs, S.base_x(tiles), S.base_y(tiles), a, S.fits_all(tiles, b, S.boxed_all(tiles))))))

# ---- As many smelters in the drawing as in the tiles ----

def len_gather(cs: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>) -> {Nat.add(S.cnt(cs, us, p, q), S.len(acc)) == S.len(S.gather(cs, us, p, q, acc)) : Nat}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +b = {S.corner_at(us, p, q, c) : Bool}
      Equal.trans(Nat, Nat.add(Nat.add(PF.bit(b), S.cnt(r, us, p, q)), S.len(acc)), Nat.add(S.cnt(r, us, p, q), S.len(S.keep(b, c, acc))), S.len(S.gather(r, us, p, q, S.keep(b, c, acc))),
        S.len_keep(b, c, S.cnt(r, us, p, q), acc), len_gather(r, us, p, q, S.keep(b, c, acc)))

def drawn_all(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles)))) -> Yes(Nat.is_le(PF.smelter_count(tiles), S.len(S.drawing(tiles)))):
  +us = {B.shift(tiles) : +List<B.Tile>}
  +cs = {S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))) : +List<S.Cell>}
  %len_gather(cs, us, S.base_x(tiles), S.base_y(tiles), Nil{}) : Yes(Nat.is_le(PF.smelter_count(tiles), _))
  %Equal.sym(Nat, Nat.add(S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), 0n), S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), A.add_zero(S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)))) :
    Yes(Nat.is_le(PF.smelter_count(tiles), _))
  %S.count_shift(tiles) : Yes(Nat.is_le(_, S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles))))
  S.cnt_all(us, cs, S.base_x(tiles), S.base_y(tiles), a, S.fits_all(tiles, B.bounds(tiles), S.boxed_all(tiles)))
