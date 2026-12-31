import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Last.bend as La
import ./LastBoard.bend as K
import ./LastCheck.bend as V
import ./LastEnds.bend as N
import ./LastHere.bend as H
import ./LastPlace.bend as G
import ./LastRim.bend as D
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStripTrail.bend as R
import ./LastTreesA.bend as TA
import ./LastTreesB.bend as TB
import ./LastTreesC.bend as TC
import ./LastWalk.bend as X
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S

# A listed print of 22 tiles has one of the ten shapes: its box is 11 by 2 or 2 by 11, and its smelters stand as in
# the frame of the shape. With that, all that LastTrail needs of a print.

type Ten is Data:
  ASwap{}
  BSwap{}
  CSwap{}
  BSpin{}
  ASpin{}
  ASame{}
  BSame{}
  CSame{}
  BFlip{}
  AFlip{}

def frame(t: Ten) -> G.Frame:
  match t:
    case ASwap{}:
      G.a_swap()
    case BSwap{}:
      G.b_swap()
    case CSwap{}:
      G.c_swap()
    case BSpin{}:
      G.b_spin()
    case ASpin{}:
      G.a_spin()
    case ASame{}:
      G.a_same()
    case BSame{}:
      G.b_same()
    case CSame{}:
      G.c_same()
    case BFlip{}:
      G.b_flip()
    case AFlip{}:
      G.a_flip()

def foot(t: Ten) -> +List<K.Sides>:
  match t:
    case ASwap{}:
      TA.foot()
    case BSwap{}:
      TB.foot()
    case CSwap{}:
      TC.foot()
    case BSpin{}:
      TB.foot()
    case ASpin{}:
      TA.foot()
    case ASame{}:
      TA.foot()
    case BSame{}:
      TB.foot()
    case CSame{}:
      TC.foot()
    case BFlip{}:
      TB.foot()
    case AFlip{}:
      TA.foot()

# One less than the sides of the box.
def wide(t: Ten) -> Nat:
  match t:
    case ASwap{}:
      1n
    case BSwap{}:
      1n
    case CSwap{}:
      1n
    case BSpin{}:
      1n
    case ASpin{}:
      1n
    case ASame{}:
      10n
    case BSame{}:
      10n
    case CSame{}:
      10n
    case BFlip{}:
      10n
    case AFlip{}:
      10n

def high(t: Ten) -> Nat:
  match t:
    case ASwap{}:
      10n
    case BSwap{}:
      10n
    case CSwap{}:
      10n
    case BSpin{}:
      10n
    case ASpin{}:
      10n
    case ASame{}:
      1n
    case BSame{}:
      1n
    case CSame{}:
      1n
    case BFlip{}:
      1n
    case AFlip{}:
      1n

# The corners of the smelters.
def corners(t: Ten) -> +List<S.Cell>:
  match t:
    case ASwap{}:
      [S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 9n}]
    case BSwap{}:
      [S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 10n}]
    case CSwap{}:
      [S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]
    case BSpin{}:
      [S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]
    case ASpin{}:
      [S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]
    case ASame{}:
      [S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}]
    case BSame{}:
      [S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}]
    case CSame{}:
      [S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]
    case BFlip{}:
      [S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]
    case AFlip{}:
      [S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]

def last_corner(t: Ten) -> S.Cell:
  match t:
    case ASwap{}:
      S.Cell{1n, 9n}
    case BSwap{}:
      S.Cell{1n, 10n}
    case CSwap{}:
      S.Cell{1n, 10n}
    case BSpin{}:
      S.Cell{1n, 10n}
    case ASpin{}:
      S.Cell{1n, 10n}
    case ASame{}:
      S.Cell{9n, 1n}
    case BSame{}:
      S.Cell{10n, 1n}
    case CSame{}:
      S.Cell{10n, 1n}
    case BFlip{}:
      S.Cell{10n, 1n}
    case AFlip{}:
      S.Cell{10n, 1n}

# ---- Which one ----

def Is(+ss: +List<S.Cell>) -> Type:
  &t:Ten -> {ss == corners(t) : +List<S.Cell>}

def is_one(+t: Ten, +ss: +List<S.Cell>, +h: M.Yes(S.same_cells(corners(t), ss))) -> Is(ss):
  (t, Equal.sym(+List<S.Cell>, corners(t), ss, La.same_all(corners(t), ss, h)))

def ten_of(+ss: +List<S.Cell>, +e: M.Yes(S.listed(S.left_22(), ss))) -> Is(ss):
  C.or_do(S.same_cells(corners(ASwap{}), ss), S.listed([S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 10n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]}, S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}], ss), Is(ss), e, +y => is_one(ASwap{}, ss, y), +z1 =>
    C.or_do(S.same_cells(corners(BSwap{}), ss), S.listed([S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]}, S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}], ss), Is(ss), z1, +y => is_one(BSwap{}, ss, y), +z2 =>
    C.or_do(S.same_cells(corners(CSwap{}), ss), S.listed([S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]}, S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}], ss), Is(ss), z2, +y => is_one(CSwap{}, ss, y), +z3 =>
    C.or_do(S.same_cells(corners(BSpin{}), ss), S.listed([S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}], ss), Is(ss), z3, +y => is_one(BSpin{}, ss, y), +z4 =>
    C.or_do(S.same_cells(corners(ASpin{}), ss), S.listed([S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}], ss), Is(ss), z4, +y => is_one(ASpin{}, ss, y), +z5 =>
    C.or_do(S.same_cells(corners(ASame{}), ss), S.listed([S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}], ss), Is(ss), z5, +y => is_one(ASame{}, ss, y), +z6 =>
    C.or_do(S.same_cells(corners(BSame{}), ss), S.listed([S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}], ss), Is(ss), z6, +y => is_one(BSame{}, ss, y), +z7 =>
    C.or_do(S.same_cells(corners(CSame{}), ss), S.listed([S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}, S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}], ss), Is(ss), z7, +y => is_one(CSame{}, ss, y), +z8 =>
    C.or_do(S.same_cells(corners(BFlip{}), ss), S.listed([S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]}], ss), Is(ss), z8, +y => is_one(BFlip{}, ss, y), +z9 =>
    C.or_do(S.same_cells(corners(AFlip{}), ss), S.listed(Nil{}, ss), Is(ss), z9, +y => is_one(AFlip{}, ss, y), +z10 =>
    Empty.absurd(Is(ss), M.clash(z10))))))))))))

def has_kept(b: Bool, +a: S.Cell, +acc: +List<S.Cell>, +c: S.Cell, +h: M.Yes(S.has(S.keep(b, a, acc), c))) -> M.Yes(S.same(a, c) || S.has(acc, c)):
  match b:
    case True{}:
      h
    case False{}:
      C.or_r(S.same(a, c), S.has(acc, c), h)

# A corner of the drawing is one of the cells looked at.
def gather_sub(cs: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>, +c: S.Cell, +h: M.Yes(S.has(S.gather(cs, us, p, q, acc), c))) -> M.Yes(S.has(cs, c) || S.has(acc, c)):
  match cs:
    case Nil{}:
      h
    case Con{+a, +r}:
      +k = {S.keep(S.corner_at(us, p, q, a), a, acc) : +List<S.Cell>}
      C.or_do(S.has(r, c), S.has(k, c), M.Yes((S.same(a, c) || S.has(r, c)) || S.has(acc, c)), gather_sub(r, us, p, q, k, c, h), +z => C.or_l(S.same(a, c) || S.has(r, c), S.has(acc, c), C.or_r(S.same(a, c), S.has(r, c), z)),
        +z => C.or_do(S.same(a, c), S.has(acc, c), M.Yes((S.same(a, c) || S.has(r, c)) || S.has(acc, c)), has_kept(S.corner_at(us, p, q, a), a, acc, c, z), +y => C.or_l(S.same(a, c) || S.has(r, c), S.has(acc, c), C.or_l(S.same(a, c), S.has(r, c), y)),
          +y => C.or_r(S.same(a, c) || S.has(r, c), S.has(acc, c), y)))

def last_has(t: Ten) -> M.Yes(S.has(corners(t), last_corner(t))):
  match t:
    case ASwap{}:
      {==}
    case BSwap{}:
      {==}
    case CSwap{}:
      {==}
    case BSpin{}:
      {==}
    case ASpin{}:
      {==}
    case ASame{}:
      {==}
    case BSame{}:
      {==}
    case CSame{}:
      {==}
    case BFlip{}:
      {==}
    case AFlip{}:
      {==}

# ---- The box ----

def fits(+t: Ten, +a: Nat, +b: Nat) -> Bool:
  Bool.not(S.has(S.cells(a, b), last_corner(t))) || (Nat.is_eq(a, wide(t)) && Nat.is_eq(b, high(t)))

def fits_0_21(t: Ten) -> M.Yes(fits(t, 0n, 21n)):
  match t:
    case ASwap{}:
      {==}
    case BSwap{}:
      {==}
    case CSwap{}:
      {==}
    case BSpin{}:
      {==}
    case ASpin{}:
      {==}
    case ASame{}:
      {==}
    case BSame{}:
      {==}
    case CSame{}:
      {==}
    case BFlip{}:
      {==}
    case AFlip{}:
      {==}

def fits_1_10(t: Ten) -> M.Yes(fits(t, 1n, 10n)):
  match t:
    case ASwap{}:
      {==}
    case BSwap{}:
      {==}
    case CSwap{}:
      {==}
    case BSpin{}:
      {==}
    case ASpin{}:
      {==}
    case ASame{}:
      {==}
    case BSame{}:
      {==}
    case CSame{}:
      {==}
    case BFlip{}:
      {==}
    case AFlip{}:
      {==}

def fits_10_1(t: Ten) -> M.Yes(fits(t, 10n, 1n)):
  match t:
    case ASwap{}:
      {==}
    case BSwap{}:
      {==}
    case CSwap{}:
      {==}
    case BSpin{}:
      {==}
    case ASpin{}:
      {==}
    case ASame{}:
      {==}
    case BSame{}:
      {==}
    case CSame{}:
      {==}
    case BFlip{}:
      {==}
    case AFlip{}:
      {==}

def fits_21_0(t: Ten) -> M.Yes(fits(t, 21n, 0n)):
  match t:
    case ASwap{}:
      {==}
    case BSwap{}:
      {==}
    case CSwap{}:
      {==}
    case BSpin{}:
      {==}
    case ASpin{}:
      {==}
    case ASame{}:
      {==}
    case BSame{}:
      {==}
    case CSame{}:
      {==}
    case BFlip{}:
      {==}
    case AFlip{}:
      {==}

# The sides of a box of 22 tiles.
def sides(+a: Nat, +b: Nat) -> Bool:
  (Nat.is_eq(a, 1n) && Nat.is_eq(b, 22n)) || ((Nat.is_eq(a, 2n) && Nat.is_eq(b, 11n)) || ((Nat.is_eq(a, 11n) && Nat.is_eq(b, 2n)) || (Nat.is_eq(a, 22n) && Nat.is_eq(b, 1n))))

def good_pair(+a: Nat, +b: Nat) -> Bool:
  Bool.not(Nat.is_eq(Nat.mul(a, b), 22n)) || sides(a, b)

def row_ok(+a: Nat, n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++k:
      good_pair(a, k) && row_ok(a, k)

def rows_ok(n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++k:
      row_ok(k, 23n) && rows_ok(k)

def row_at(n: Nat, +a: Nat, +b: Nat, +h: M.Yes(Nat.is_lt(b, n)), +y: M.Yes(row_ok(a, n))) -> M.Yes(good_pair(a, b)):
  match n:
    case 0n:
      Empty.absurd(M.Yes(good_pair(a, b)), V.none_below(b, h))
    case 1n++k:
      V.or_near(b, k, z => M.Yes(good_pair(a, z)), V.below(b, k, h), M.left(good_pair(a, k), row_ok(a, k), y), l => row_at(k, a, b, l, M.right(good_pair(a, k), row_ok(a, k), y)))

def rows_at(n: Nat, +a: Nat, +b: Nat, +h: M.Yes(Nat.is_lt(a, n)), +hb: M.Yes(Nat.is_lt(b, 23n)), +y: M.Yes(rows_ok(n))) -> M.Yes(good_pair(a, b)):
  match n:
    case 0n:
      Empty.absurd(M.Yes(good_pair(a, b)), V.none_below(a, h))
    case 1n++k:
      V.or_near(a, k, z => M.Yes(good_pair(z, b)), V.below(a, k, h), row_at(23n, k, b, hb, M.left(row_ok(k, 23n), rows_ok(k), y)), l => rows_at(k, a, b, l, hb, M.right(row_ok(k, 23n), rows_ok(k), y)))

def rows_seen() -> M.Yes(rows_ok(23n)):
  {==}

def some_of(b: Nat, +a: Nat, +h: {Nat.mul(a, b) == 22n : Nat}) -> M.Yes(Nat.is_le(1n, b)):
  match b:
    case 0n:
      Empty.absurd(M.Yes(False{}), M.clash((%Equal.trans(Nat, 22n, Nat.mul(a, 0n), 0n, Equal.sym(Nat, Nat.mul(a, 0n), 22n, h), A.mul_zero(a)) : {Nat.is_eq(22n, _) == True{} : Bool}
        {==})))
    case 1n+k:
      A.zero_le(k)

def small_side(+a: Nat, +b: Nat, +h: {Nat.mul(a, b) == 22n : Nat}) -> M.Yes(Nat.is_lt(a, 23n)):
  H.below(a, 22n, (%h : M.Yes(Nat.is_le(a, _))
    (%A.mul_one(a) : M.Yes(Nat.is_le(_, Nat.mul(a, b)))
      A.mul_le_mul_l(a, 1n, b, some_of(b, a, h)))))

def sides_of(+a: Nat, +b: Nat, +h: {Nat.mul(a, b) == 22n : Nat}) -> M.Yes(sides(a, b)):
  +g = {rows_at(23n, a, b, small_side(a, b, h), small_side(b, a, Equal.trans(Nat, Nat.mul(b, a), Nat.mul(a, b), 22n, A.mul_comm(b, a), h)), rows_seen()) : M.Yes(good_pair(a, b))}
  (%h : M.Yes(Bool.not(Nat.is_eq(_, 22n)) || sides(a, b))
    g)

def Sides(+t: Ten, +a: Nat, +b: Nat) -> Data:
  M.Both({a == 1n+wide(t) : Nat}, {b == 1n+high(t) : Nat})

def side_go(+t: Ten, +a: Nat, +b: Nat, +x: Nat, +y: Nat, +ab: M.Yes(Nat.is_eq(a, 1n+x) && Nat.is_eq(b, 1n+y)), +f: M.Yes(fits(t, x, y)), +h: M.Yes(S.has(S.cells(A.pred(a), A.pred(b)), last_corner(t)))) -> Sides(t, a, b):
  +ea = {C.nat_true(a, 1n+x, M.left(Nat.is_eq(a, 1n+x), Nat.is_eq(b, 1n+y), ab)) : {a == 1n+x : Nat}}
  +eb = {C.nat_true(b, 1n+y, M.right(Nat.is_eq(a, 1n+x), Nat.is_eq(b, 1n+y), ab)) : {b == 1n+y : Nat}}
  +h1 = {(%ea : M.Yes(S.has(S.cells(A.pred(_), y), last_corner(t)))
    (%eb : M.Yes(S.has(S.cells(A.pred(a), A.pred(_)), last_corner(t)))
      h)) : M.Yes(S.has(S.cells(x, y), last_corner(t)))}
  +g = {(%h1 : M.Yes(Bool.not(_) || (Nat.is_eq(x, wide(t)) && Nat.is_eq(y, high(t))))
    f) : M.Yes(Nat.is_eq(x, wide(t)) && Nat.is_eq(y, high(t)))}
  (Equal.trans(Nat, a, 1n+x, 1n+wide(t), ea, Equal.cong(Nat, Nat, z => 1n+z, x, wide(t), C.nat_true(x, wide(t), M.left(Nat.is_eq(x, wide(t)), Nat.is_eq(y, high(t)), g)))),
    Equal.trans(Nat, b, 1n+y, 1n+high(t), eb, Equal.cong(Nat, Nat, z => 1n+z, y, high(t), C.nat_true(y, high(t), M.right(Nat.is_eq(x, wide(t)), Nat.is_eq(y, high(t)), g)))))

def side_is(+t: Ten, +a: Nat, +b: Nat, +s: M.Yes(sides(a, b)), +h: M.Yes(S.has(S.cells(A.pred(a), A.pred(b)), last_corner(t)))) -> Sides(t, a, b):
  +p1 = {Nat.is_eq(a, 1n) && Nat.is_eq(b, 22n) : Bool}
  +p2 = {Nat.is_eq(a, 2n) && Nat.is_eq(b, 11n) : Bool}
  +p3 = {Nat.is_eq(a, 11n) && Nat.is_eq(b, 2n) : Bool}
  +p4 = {Nat.is_eq(a, 22n) && Nat.is_eq(b, 1n) : Bool}
  C.or_do(p1, p2 || (p3 || p4), Sides(t, a, b), s, +z => side_go(t, a, b, 0n, 21n, z, fits_0_21(t), h),
    +s2 => C.or_do(p2, p3 || p4, Sides(t, a, b), s2, +z => side_go(t, a, b, 1n, 10n, z, fits_1_10(t), h),
      +s3 => C.or_do(p3, p4, Sides(t, a, b), s3, +z => side_go(t, a, b, 10n, 1n, z, fits_10_1(t), h), +z => side_go(t, a, b, 21n, 0n, z, fits_21_0(t), h))))

def sub_back(r: Nat, l: Nat, +n: Nat, +h: {Nat.sub(r, l) == 1n+n : Nat}) -> {r == Nat.add(l, 1n+n) : Nat}:
  match r l:
    case +r 0n:
      h
    case 0n 1n+k:
      Empty.absurd({0n == 1n+Nat.add(k, 1n+n) : Nat}, M.clash((%h : {Nat.is_eq(0n, _) == True{} : Bool}
        {==})))
    case 1n++q 1n++k:
      Equal.cong(Nat, Nat, z => 1n+z, q, Nat.add(k, 1n+n), sub_back(q, k, n, h))

def left_of(+tiles: +List<B.Tile>) -> Nat:
  PF.lo(Pl.X{}, B.bounds(tiles))

def low_of(+tiles: +List<B.Tile>) -> Nat:
  PF.lo(Pl.Y{}, B.bounds(tiles))

def box_of(b: B.Bounds, +w: Nat, +h: Nat, +x: {PF.wide_side(Pl.X{}, b) == 1n+w : Nat}, +y: {PF.wide_side(Pl.Y{}, b) == 1n+h : Nat}) -> {b == D.box(PF.lo(Pl.X{}, b), PF.lo(Pl.Y{}, b), 1n+w, 1n+h) : B.Bounds}:
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      %Equal.sym(Nat, r, Nat.add(l, 1n+w), sub_back(r, l, w, x)) : {B.Bounds{l, o, _, t} == B.Bounds{l, o, Nat.add(l, 1n+w), Nat.add(o, 1n+h)} : B.Bounds}
      %Equal.sym(Nat, t, Nat.add(o, 1n+h), sub_back(t, o, h, y)) : {B.Bounds{l, o, Nat.add(l, 1n+w), _} == B.Bounds{l, o, Nat.add(l, 1n+w), Nat.add(o, 1n+h)} : B.Bounds}
      {==}

# ---- All that is needed ----

def table_ok(t: Ten) -> M.Yes(H.table(frame(t), corners(t), 1n+wide(t), 1n+high(t))):
  match t:
    case ASwap{}:
      {==}
    case BSwap{}:
      {==}
    case CSwap{}:
      {==}
    case BSpin{}:
      {==}
    case ASpin{}:
      {==}
    case ASame{}:
      {==}
    case BSame{}:
      {==}
    case CSame{}:
      {==}
    case BFlip{}:
      {==}
    case AFlip{}:
      {==}

# The tables of LastFrames and LastRim for one shape.
def tables(+t: Ten) -> Bool:
  (G.beside_ok(G.seats_of(frame(t)), frame(t), foot(t)) && (G.seats_ok(G.seats_of(frame(t)), frame(t), foot(t)) && T.ones(G.seats_of(frame(t)), G.cells_of(frame(t))))) &&
    (G.numbered(G.ovens_of(frame(t)), G.ovens_of(frame(t)), 0n) && D.rims(G.seats_of(frame(t)), frame(t), foot(t), 1n+wide(t), 1n+high(t)))

def tables_ok(t: Ten) -> M.Yes(tables(t)):
  match t:
    case ASwap{}:
      {==}
    case BSwap{}:
      {==}
    case CSwap{}:
      {==}
    case BSpin{}:
      {==}
    case ASpin{}:
      {==}
    case ASame{}:
      {==}
    case BSame{}:
      {==}
    case CSame{}:
      {==}
    case BFlip{}:
      {==}
    case AFlip{}:
      {==}

def env(+t: Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> E.Env:
  E.Env{frame(t), foot(t), left_of(tiles), low_of(tiles), tiles, ins, outs}

# A print of the shape t.
def Shaped(+t: Ten, +tiles: +List<B.Tile>) -> Data:
  M.Both({B.bounds(tiles) == D.box(left_of(tiles), low_of(tiles), 1n+wide(t), 1n+high(t)) : B.Bounds}, {S.gather(S.cells(wide(t), high(t)), B.shift(tiles), 3n+left_of(tiles), 3n+low_of(tiles), Nil{}) == corners(t) : +List<S.Cell>})

def shape_two(+t: Ten, +tiles: +List<B.Tile>, +dr: {S.drawing(tiles) == corners(t) : +List<S.Cell>}, +a: {S.box_w(tiles) == 1n+wide(t) : Nat}, +b: {S.box_h(tiles) == 1n+high(t) : Nat}) -> Shaped(t, tiles):
  (box_of(B.bounds(tiles), wide(t), high(t), a, b), (%b : {S.gather(S.cells(wide(t), A.pred(_)), B.shift(tiles), 3n+left_of(tiles), 3n+low_of(tiles), Nil{}) == corners(t) : +List<S.Cell>}
    (%a : {S.gather(S.cells(A.pred(_), A.pred(S.box_h(tiles))), B.shift(tiles), 3n+left_of(tiles), 3n+low_of(tiles), Nil{}) == corners(t) : +List<S.Cell>}
      dr)))

def shape_go(+t: Ten, +tiles: +List<B.Tile>, +dr: {S.drawing(tiles) == corners(t) : +List<S.Cell>}, s: Sides(t, S.box_w(tiles), S.box_h(tiles))) -> Shaped(t, tiles):
  (+a, b) = s
  shape_two(t, tiles, dr, a, b)

def Shape(+tiles: +List<B.Tile>) -> Type:
  &t:Ten -> Shaped(t, tiles)

def shape_at(+tiles: +List<B.Tile>, +ar: {Nat.mul(S.box_w(tiles), S.box_h(tiles)) == 22n : Nat}, +t: Ten, +dr: {S.drawing(tiles) == corners(t) : +List<S.Cell>}) -> Shape(tiles):
  +cs = {S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))) : +List<S.Cell>}
  +lc = {last_corner(t) : S.Cell}
  +m = {C.or_do(S.has(cs, lc), False{}, M.Yes(S.has(cs, lc)), gather_sub(cs, B.shift(tiles), 3n+left_of(tiles), 3n+low_of(tiles), Nil{}, lc, (%Equal.sym(+List<S.Cell>, S.drawing(tiles), corners(t), dr) : M.Yes(S.has(_, lc))
    last_has(t))), +z => z, +z => Empty.absurd(M.Yes(S.has(cs, lc)), M.clash(z))) : M.Yes(S.has(cs, lc))}
  (t, shape_go(t, tiles, dr, side_is(t, S.box_w(tiles), S.box_h(tiles), sides_of(S.box_w(tiles), S.box_h(tiles), ar), m)))

def shape_from(+tiles: +List<B.Tile>, +ar: {Nat.mul(S.box_w(tiles), S.box_h(tiles)) == 22n : Nat}, i: Is(S.drawing(tiles))) -> Shape(tiles):
  (+t, dr) = i
  shape_at(tiles, ar, t, dr)

def shape_of(+tiles: +List<B.Tile>, +ar: {PF.area_of(B.bounds(tiles)) == 22n : Nat}, +e: M.Yes(S.listed(S.left_22(), S.drawing(tiles)))) -> Shape(tiles):
  shape_from(tiles, Equal.trans(Nat, Nat.mul(S.box_w(tiles), S.box_h(tiles)), PF.area_of(B.bounds(tiles)), 22n, PF.area_sides(B.bounds(tiles)), ar), ten_of(S.drawing(tiles), e))

# A shaped, legal print has all that the walks need.
def ground(+t: Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +a: C.All(tiles, ins, outs), s: Shaped(t, tiles)) -> R.Ground(env(t, tiles, ins, outs), 1n+wide(t), 1n+high(t)):
  (+bx, dr) = s
  +v = {env(t, tiles, ins, outs) : E.Env}
  +g = {frame(t) : G.Frame}
  +f = {foot(t) : +List<K.Sides>}
  +w = {C.world(tiles, ins, outs, a) : C.World(tiles, ins, outs)}
  +ap = {C.world_apart(tiles, ins, outs, w) : M.Yes(B.apart(C.ground(tiles, ins, outs)))}
  +b1 = {G.beside_ok(G.seats_of(g), g, f) : Bool}
  +b2 = {G.seats_ok(G.seats_of(g), g, f) : Bool}
  +b3 = {T.ones(G.seats_of(g), G.cells_of(g)) : Bool}
  +b4 = {G.numbered(G.ovens_of(g), G.ovens_of(g), 0n) : Bool}
  +b5 = {D.rims(G.seats_of(g), g, f, 1n+wide(t), 1n+high(t)) : Bool}
  +l = {M.left(b1 && (b2 && b3), b4 && b5, tables_ok(t)) : M.Yes(b1 && (b2 && b3))}
  +r = {M.right(b1 && (b2 && b3), b4 && b5, tables_ok(t)) : M.Yes(b4 && b5)}
  ((ap, (M.left(b1, b2 && b3, l), (M.left(b2, b3, M.right(b1, b2 && b3, l)), M.right(b2, b3, M.right(b1, b2 && b3, l))))),
    (M.left(b4, b5, r), ((a, H.all_here(tiles, g, left_of(tiles), low_of(tiles), wide(t), high(t), corners(t), (bx, (C.apart_left(B.shift(tiles), C.rim_of(tiles, ins, outs), ap), (dr, table_ok(t)))))),
      (bx, (M.right(b4, b5, r), w)))))
