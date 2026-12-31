import Base
import ./Arith.bend as A
import ./FloorRoom.bend as R

# Which boxes hold n machines that all reach a carrying block, for machines of
# any size. FloorRoom counts tiles; here the kernel goes through every way to
# stand the machines and a power node in every small box (`Clean`), and `limit`
# proves that this covers every print.
#
# A print is three lists of squares: ms the machines (side s), ns the power
# nodes, os the blocks that carry items. What the rules of the game must give
# is about the tiles of os alone (`carried`):
#   - every machine lies beside one of them (touch). With `deep`, such a tile
#     isn't alone: the machine or that tile lies beside another one, or that tile
#     has an outer side for every port;
#   - they have an outer side of the box for each port.
# A node of 2x2 tiles only takes more room than one of 1x1: for the scan one of its
# tiles is the node and the others count as if they could carry, so the limits
# hold with small and large nodes.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

type Cell is Data:
  Cell{i: Nat, j: Nat}

# side: 1 + q tiles. ports: how many sides on the rim the ports need.
type Job is Data:
  Job{q: Nat, power: Bool, ports: Nat, deep: Bool}

# ---- Lists of cells ----

def same(a: Cell, b: Cell) -> Bool:
  match a b:
    case Cell{i, j} Cell{p, q}:
      Bool.and(Nat.is_eq(i, p), Nat.is_eq(j, q))

def has(cs: +List<Cell>, +c: Cell) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case Con{b, r}:
      Bool.or(same(b, c), has(r, c))

def len(cs: +List<Cell>) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{c, r}:
      1n+len(r)

def col(+i: Nat, h: Nat, +rest: +List<Cell>) -> +List<Cell>:
  match h:
    case 0n:
      rest
    case 1n++p:
      Cell{i, p} <> col(i, p, rest)

def cells(w: Nat, +h: Nat) -> +List<Cell>:
  match w:
    case 0n:
      Nil{}
    case 1n++p:
      col(p, h, cells(p, h))

def keep(yes: Bool, c: Cell, r: +List<Cell>) -> +List<Cell>:
  match yes:
    case True{}:
      c <> r
    case False{}:
      r

# ---- What a scan asks of a drawing ----

def next(+a: Nat, +b: Nat) -> Bool:
  Nat.is_eq(1n+a, b)

# c lies beside the square of side s with its lower left tile at g.
def beside(g: Cell, +s: Nat, c: Cell) -> Bool:
  match g c:
    case Cell{+x, +y} Cell{+i, +j}:
      Bool.or(Bool.and(Bool.or(next(i, x), Nat.is_eq(i, Nat.add(x, s))), R.on(j, y, s)),
        Bool.and(Bool.or(next(j, y), Nat.is_eq(j, Nat.add(y, s))), R.on(i, x, s)))

# The sides of c on the rim of the box.
def outer(c: Cell, +w: Nat, +h: Nat) -> Nat:
  match c:
    case Cell{+i, +j}:
      Nat.add(Nat.add(R.bit(Nat.is_eq(i, 0n)), R.bit(next(i, w))), Nat.add(R.bit(Nat.is_eq(j, 0n)), R.bit(next(j, h))))

# Another of the cells xs that lies beside the machine g or beside c.
def mate(xs: +List<Cell>, +g: Cell, +s: Nat, +c: Cell) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{+b, r}:
      Bool.or(Bool.and(Bool.not(same(c, b)), Bool.or(beside(g, s, b), beside(c, 1n, b))), mate(r, g, s, c))

def company(deep: Bool, +ports: Nat, +xs: +List<Cell>, +g: Cell, +s: Nat, +c: Cell, +w: Nat, +h: Nat) -> Bool:
  match deep:
    case False{}:
      True{}
    case True{}:
      Bool.or(Nat.is_le(ports, outer(c, w, h)), mate(xs, g, s, c))

# all: the same cells as ys, kept whole while ys is gone through.
def reached(ys: +List<Cell>, +all: +List<Cell>, +deep: Bool, +ports: Nat, +g: Cell, +s: Nat, +w: Nat, +h: Nat) -> Bool:
  match ys:
    case Nil{}:
      False{}
    case Con{+c, r}:
      Bool.or(Bool.and(beside(g, s, c), company(deep, ports, all, g, s, c, w, h)), reached(r, all, deep, ports, g, s, w, h))

def all_reached(gs: +List<Cell>, +xs: +List<Cell>, +deep: Bool, +ports: Nat, +s: Nat, +w: Nat, +h: Nat) -> Bool:
  match gs:
    case Nil{}:
      True{}
    case Con{+g, r}:
      Bool.and(reached(xs, xs, deep, ports, g, s, w, h), all_reached(r, xs, deep, ports, s, w, h))

def rim(xs: +List<Cell>, +w: Nat, +h: Nat) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{c, r}:
      Nat.add(outer(c, w, h), rim(r, w, h))

def at_sq(c: Cell, s: Nat) -> R.Sq:
  match c:
    case Cell{i, j}:
      R.Sq{i, j, s}

def covers(t: R.Sq, c: Cell) -> Bool:
  match c:
    case Cell{+i, +j}:
      R.covers(t, i, j)

def under(gs: +List<Cell>, +s: Nat, +c: Cell) -> Bool:
  match gs:
    case Nil{}:
      False{}
    case Con{g, r}:
      Bool.or(covers(at_sq(g, s), c), under(r, s, c))

def is_node(v: Maybe<&2, Cell>, +c: Cell) -> Bool:
  match v:
    case None{}:
      False{}
    case Some{b}:
      same(b, c)

def free(+gs: +List<Cell>, +v: Maybe<&2, Cell>, +s: Nat, +c: Cell) -> Bool:
  Bool.and(Bool.not(under(gs, s, c)), Bool.not(is_node(v, c)))

def frees(cs: +List<Cell>, +gs: +List<Cell>, +v: Maybe<&2, Cell>, +s: Nat) -> +List<Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      keep(free(gs, v, s, c), c, frees(r, gs, v, s))

# xs: the cells that may carry.
def good.go(+xs: +List<Cell>, j: Job, +gs: +List<Cell>, +w: Nat, +h: Nat) -> Bool:
  match j:
    case Job{+q, power, +ports, +deep}:
      Bool.and(Nat.is_le(ports, rim(xs, w, h)), all_reached(gs, xs, deep, ports, 1n+q, w, h))

def side(j: Job) -> Nat:
  match j:
    case Job{q, power, ports, deep}:
      1n+q

def good(+j: Job, +gs: +List<Cell>, +v: Maybe<&2, Cell>, +w: Nat, +h: Nat) -> Bool:
  good.go(frees(cells(w, h), gs, v, side(j)), j, gs, w, h)

def no_node(vs: +List<Cell>, +j: Job, +gs: +List<Cell>, +w: Nat, +h: Nat) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      Bool.and(Bool.or(under(gs, side(j), v), Bool.not(good(j, gs, Some{v}, w, h))), no_node(r, j, gs, w, h))

def powered(j: Job) -> Bool:
  match j:
    case Job{q, power, ports, deep}:
      power

def bad.go(power: Bool, +j: Job, +gs: +List<Cell>, +w: Nat, +h: Nat) -> Bool:
  match power:
    case True{}:
      no_node(cells(w, h), j, gs, w, h)
    case False{}:
      Bool.not(good(j, gs, None{}, w, h))

def bad(+j: Job, +gs: +List<Cell>, +w: Nat, +h: Nat) -> Bool:
  bad.go(powered(j), j, gs, w, h)

# ---- Every way to stand k machines ----

# A machine at c would overlap one of gs, other than one at c itself.
def hits(gs: +List<Cell>, +s: Nat, +c: Cell) -> Bool:
  match gs:
    case Nil{}:
      False{}
    case Con{+g, r}:
      Bool.or(Bool.and(Bool.not(same(g, c)), R.meets(at_sq(g, s), at_sq(c, s))), hits(r, s, c))

def scan(cs: +List<Cell>, +k: Nat, +j: Job, +w: Nat, +h: Nat, +gs: +List<Cell>) -> Bool:
  match cs:
    case Nil{}:
      Bool.or(Bool.not(Nat.is_le(k, len(gs))), bad(j, gs, w, h))
    case Con{+c, +r}:
      Bool.and(scan(r, k, j, w, h, gs), Bool.or(hits(gs, side(j), c), scan(r, k, j, w, h, c <> gs)))

def spots(j: Job, +w: Nat, +h: Nat) -> +List<Cell>:
  match j:
    case Job{+q, power, ports, deep}:
      cells(Nat.sub(w, q), Nat.sub(h, q))

def room(j: Job, +k: Nat, +w: Nat, +h: Nat) -> Bool:
  match j:
    case Job{+q, power, ports, deep}:
      R.fits(w, h, q, k, R.bit(power))

def shut(+j: Job, +k: Nat, +a: Nat, +w: Nat, +h: Nat) -> Bool:
  Bool.or(Nat.is_le(a, Nat.mul(w, h)), Bool.or(Bool.not(room(j, k, w, h)), scan(spots(j, w, h), k, j, w, h, Nil{})))

def shut_row(h: Nat, +w: Nat, +j: Job, +k: Nat, +a: Nat) -> Bool:
  match h:
    case 0n:
      shut(j, k, a, w, 0n)
    case 1n++p:
      Bool.and(shut(j, k, a, w, 1n+p), shut_row(p, w, j, k, a))

def shut_all(w: Nat, +top: Nat, +j: Job, +k: Nat, +a: Nat) -> Bool:
  match w:
    case 0n:
      shut_row(top, 0n, j, k, a)
    case 1n++p:
      Bool.and(shut_row(top, 1n+p, j, k, a), shut_all(p, top, j, k, a))

# In no box of less than a tiles do k machines stand as the job asks.
def Clean(+j: Job, +k: Nat, +a: Nat) -> Data:
  Yes(shut_all(a, a, j, k, a))

# ---- A print ----

# The machines, from their lower left tiles.
def squares(gs: +List<Cell>, +s: Nat) -> +List<R.Sq>:
  match gs:
    case Nil{}:
      Nil{}
    case Con{g, r}:
      at_sq(g, s) <> squares(r, s)

def times(ts: +List<R.Sq>, c: Cell) -> Nat:
  match c:
    case Cell{+i, +j}:
      R.cover(ts, i, j)

# The tiles of the blocks os, out of the cells cs.
def held(+os: +List<R.Sq>, +c: Cell) -> Bool:
  Nat.is_lt(0n, times(os, c))

def carried(cs: +List<Cell>, +os: +List<R.Sq>) -> +List<Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      keep(held(os, c), c, carried(r, os))

def has_node(ns: +List<R.Sq>) -> Bool:
  match ns:
    case Nil{}:
      False{}
    case Con{R.Sq{x, y, s}, r}:
      Bool.or(Nat.is_lt(0n, s), has_node(r))

# ---- Small facts ----

def or_e(a: Bool, -b: Bool, y: Yes(Bool.or(a, b))) -> Yes(a) | Yes(b):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{y}

def or_l(a: Bool, -b: Bool, y: Yes(a)) -> Yes(Bool.or(a, b)):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(b), A.false_true(y))

def or_r(a: Bool, -b: Bool, y: Yes(b)) -> Yes(Bool.or(a, b)):
  match a:
    case True{}:
      {==}
    case False{}:
      y

# From a or b, and not a: b.
def or_no(a: Bool, -b: Bool, y: Yes(Bool.or(a, b)), n: Yes(Bool.not(a))) -> Yes(b):
  match a:
    case True{}:
      Empty.absurd(Yes(b), A.false_true(n))
    case False{}:
      y

def not_i(b: Bool, f: Yes(b) -> Empty) -> Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(Yes(False{}), f({==}))
    case False{}:
      {==}

def twice_not(b: Bool, y: Yes(b)) -> Yes(Bool.not(Bool.not(b))):
  match b:
    case True{}:
      {==}
    case False{}:
      y

def same_eq(a: Cell, b: Cell, +y: Yes(same(a, b))) -> {a == b : Cell}:
  match a b:
    case Cell{+i, +j} Cell{+p, +q}:
      %A.eq_of_is_eq(i, p, R.and_l(Nat.is_eq(i, p), Nat.is_eq(j, q), y)) : {Cell{i, j} == Cell{_, q} : Cell}
      %A.eq_of_is_eq(j, q, R.and_r(Nat.is_eq(i, p), Nat.is_eq(j, q), y)) : {Cell{i, j} == Cell{i, _} : Cell}
      {==}

def same_refl(a: Cell) -> Yes(same(a, a)):
  match a:
    case Cell{+i, +j}:
      R.and_i(Nat.is_eq(i, i), Nat.is_eq(j, j), A.is_eq_refl(i), A.is_eq_refl(j))

def has_go(-b: Cell, -c: Cell, -r: +List<Cell>, e: {b == c : Cell}, f: Yes(same(b, b))) -> Yes(same(b, c)):
  %e : Yes(same(b, _))
  f

# ---- Every cell of the box is in cells(w, h) ----

def col_rest(h: Nat, +i: Nat, +rest: +List<Cell>, +c: Cell, y: Yes(has(rest, c))) -> Yes(has(col(i, h, rest), c)):
  match h:
    case 0n:
      y
    case 1n++p:
      or_r(same(Cell{i, p}, c), has(col(i, p, rest), c), col_rest(p, i, rest, c, y))

def col_has(h: Nat, +i: Nat, +j: Nat, +rest: +List<Cell>, +l: Yes(Nat.is_lt(j, h)), o: {1n+j == h : Nat} | ({1n+j == h : Nat} -> Empty)) -> Yes(has(col(i, h, rest), Cell{i, j})):
  match h o:
    case 0n o:
      Empty.absurd(Yes(has(rest, Cell{i, j})), A.not_lt_zero(j, l))
    case 1n++p Inl{e}:
      or_l(same(Cell{i, p}, Cell{i, j}), has(col(i, p, rest), Cell{i, j}),
        (%A.succ_inj(j, p, e) : Yes(same(Cell{i, _}, Cell{i, j}))
         same_refl(Cell{i, j})))
    case 1n++p Inr{f}:
      or_r(same(Cell{i, p}, Cell{i, j}), has(col(i, p, rest), Cell{i, j}),
        col_has(p, i, j, rest, A.lt_of_succ_le(j, p, R.less(1n+j, p, A.succ_le_of_lt(j, 1n+p, l), f)), A.dec_eq(1n+j, p)))

def cells_has(w: Nat, +h: Nat, +i: Nat, +j: Nat, +l: Yes(Nat.is_lt(i, w)), +m: Yes(Nat.is_lt(j, h)), o: {1n+i == w : Nat} | ({1n+i == w : Nat} -> Empty)) ->
    Yes(has(cells(w, h), Cell{i, j})):
  match w o:
    case 0n o:
      Empty.absurd(Yes(False{}), A.not_lt_zero(i, l))
    case 1n++p Inl{e}:
      %A.succ_inj(i, p, e) : Yes(has(col(_, h, cells(_, h)), Cell{i, j}))
      col_has(h, i, j, cells(i, h), m, A.dec_eq(1n+j, h))
    case 1n++p Inr{f}:
      col_rest(h, p, cells(p, h), Cell{i, j},
        cells_has(p, h, i, j, A.lt_of_succ_le(i, p, R.less(1n+i, p, A.succ_le_of_lt(i, 1n+p, l), f)), m, A.dec_eq(1n+i, p)))

# ---- Two machines don't meet ----

def flip(a: Bool, b: Bool, y: Yes(Bool.and(a, b))) -> Yes(Bool.and(b, a)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      y
    case False{} b:
      Empty.absurd(Yes(Bool.and(b, False{})), A.false_true(y))

def meets_flip(a: R.Sq, b: R.Sq, +y: Yes(R.meets(a, b))) -> Yes(R.meets(b, a)):
  match a b:
    case R.Sq{+x, +y1, +s} R.Sq{+p, +q, +t}:
      +e = {R.share(x, s, p, t) : Bool}
      +f = {R.share(y1, s, q, t) : Bool}
      R.and_i(R.share(p, t, x, s), R.share(q, t, y1, s),
        flip(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s)), R.and_l(e, f, y)),
        flip(Nat.is_lt(y1, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y1, s)), R.and_r(e, f, y)))

def either(a: Bool, -b: Bool, -r: Type, y: Yes(Bool.or(a, b)), f: Yes(a) -> r, g: Yes(b) -> r) -> r:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(y)

def clear_at(gs: +List<Cell>, +s: Nat, +t: R.Sq, +c: Cell, +a: Yes(R.clear(squares(gs, s), t)), h: Yes(has(gs, c)), +m: Yes(R.meets(t, at_sq(c, s)))) -> Empty:
  match gs:
    case Nil{}:
      A.false_true(h)
    case Con{+g, +r}:
      either(same(g, c), has(r, c), Empty, h,
        +y => R.not_both(R.meets(t, at_sq(g, s)), (%Equal.sym(Cell, g, c, same_eq(g, c, y)) : Yes(R.meets(t, at_sq(_, s))) m),
          R.and_l(Bool.not(R.meets(t, at_sq(g, s))), R.clear(squares(r, s), t), a)),
        y => clear_at(r, s, t, c, R.and_r(Bool.not(R.meets(t, at_sq(g, s))), R.clear(squares(r, s), t), a), y, m))

# Two machines in different places don't meet.
def far(gs: +List<Cell>, +s: Nat, +b: Cell, +c: Cell, +a: Yes(R.apart(squares(gs, s))), h: Yes(has(gs, b)), +k: Yes(has(gs, c)), +d: Yes(Bool.not(same(b, c))),
    +m: Yes(R.meets(at_sq(b, s), at_sq(c, s)))) -> Empty:
  match gs:
    case Nil{}:
      A.false_true(h)
    case Con{+g, +r}:
      +cl = {R.and_l(R.clear(squares(r, s), at_sq(g, s)), R.apart(squares(r, s)), a) : Yes(R.clear(squares(r, s), at_sq(g, s)))}
      either(same(g, b), has(r, b), Empty, h,
        +y => either(same(g, c), has(r, c), Empty, k,
          +z => R.not_both(same(b, c), (%same_eq(g, b, y) : Yes(same(_, c)) z), d),
          z => clear_at(r, s, at_sq(g, s), c, cl, z, (%Equal.sym(Cell, g, b, same_eq(g, b, y)) : Yes(R.meets(at_sq(_, s), at_sq(c, s))) m))),
        +y => either(same(g, c), has(r, c), Empty, k,
          +z => clear_at(r, s, at_sq(g, s), b, cl, y, (%Equal.sym(Cell, g, c, same_eq(g, c, z)) : Yes(R.meets(at_sq(_, s), at_sq(b, s))) meets_flip(at_sq(b, s), at_sq(c, s), m))),
          +z => far(r, s, b, c, R.and_r(R.clear(squares(r, s), at_sq(g, s)), R.apart(squares(r, s)), a), y, z, d, m)))

# ---- The scan meets every print ----

def all_in(xs: +List<Cell>, +ys: +List<Cell>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, r}:
      Bool.and(has(ys, x), all_in(r, ys))

def in_at(xs: +List<Cell>, +ys: +List<Cell>, +c: Cell, +a: Yes(all_in(xs, ys)), h: Yes(has(xs, c))) -> Yes(has(ys, c)):
  match xs:
    case Nil{}:
      Empty.absurd(Yes(has(ys, c)), A.false_true(h))
    case Con{+x, +r}:
      either(same(x, c), has(r, c), Yes(has(ys, c)), h,
        +y => (%same_eq(x, c, y) : Yes(has(ys, _)) R.and_l(has(ys, x), all_in(r, ys), a)),
        y => in_at(r, ys, c, R.and_r(has(ys, x), all_in(r, ys), a), y))

def no_hits(acc: +List<Cell>, +gs: +List<Cell>, +s: Nat, +c: Cell, +a: Yes(R.apart(squares(gs, s))), +i: Yes(all_in(acc, gs)), +h: Yes(has(gs, c)), y: Yes(hits(acc, s, c))) -> Empty:
  match acc:
    case Nil{}:
      A.false_true(y)
    case Con{+g, +r}:
      either(Bool.and(Bool.not(same(g, c)), R.meets(at_sq(g, s), at_sq(c, s))), hits(r, s, c), Empty, y,
        +z => far(gs, s, g, c, a, R.and_l(has(gs, g), all_in(r, gs), i), h, R.and_l(Bool.not(same(g, c)), R.meets(at_sq(g, s), at_sq(c, s)), z), R.and_r(Bool.not(same(g, c)), R.meets(at_sq(g, s), at_sq(c, s)), z)),
        z => no_hits(r, gs, s, c, a, R.and_r(has(gs, g), all_in(r, gs), i), h, z))

# The machines gs in the order of the scan.
def gather(cs: +List<Cell>, +gs: +List<Cell>, +acc: +List<Cell>) -> +List<Cell>:
  match cs:
    case Nil{}:
      acc
    case Con{+c, +r}:
      gather(r, gs, keep(has(gs, c), c, acc))

def keep_in(b: Bool, +c: Cell, +acc: +List<Cell>, +gs: +List<Cell>, e: {has(gs, c) == b : Bool}, i: Yes(all_in(acc, gs))) -> Yes(all_in(keep(b, c, acc), gs)):
  match b:
    case True{}:
      R.and_i(has(gs, c), all_in(acc, gs), e, i)
    case False{}:
      i

def gather_in(cs: +List<Cell>, +gs: +List<Cell>, +acc: +List<Cell>, i: Yes(all_in(acc, gs))) -> Yes(all_in(gather(cs, gs, acc), gs)):
  match cs:
    case Nil{}:
      i
    case Con{+c, +r}:
      gather_in(r, gs, keep(has(gs, c), c, acc), keep_in(has(gs, c), c, acc, gs, {==}, i))

def leaf(+k: Nat, +j: Job, +w: Nat, +h: Nat, +gs: +List<Cell>) -> Bool:
  Bool.or(Bool.not(Nat.is_le(k, len(gs))), bad(j, gs, w, h))

def met_go(b: Bool, +r: +List<Cell>, +k: Nat, +j: Job, +w: Nat, +h: Nat, +c: Cell, +acc: +List<Cell>, +gs: +List<Cell>, +a: Yes(R.apart(squares(gs, side(j)))), +i: Yes(all_in(acc, gs)), e: {has(gs, c) == b : Bool},
    +y: Yes(Bool.and(scan(r, k, j, w, h, acc), Bool.or(hits(acc, side(j), c), scan(r, k, j, w, h, c <> acc))))) -> Yes(scan(r, k, j, w, h, keep(b, c, acc))):
  match b:
    case True{}:
      either(hits(acc, side(j), c), scan(r, k, j, w, h, c <> acc), Yes(scan(r, k, j, w, h, c <> acc)),
        R.and_r(scan(r, k, j, w, h, acc), Bool.or(hits(acc, side(j), c), scan(r, k, j, w, h, c <> acc)), y),
        z => Empty.absurd(Yes(scan(r, k, j, w, h, c <> acc)), no_hits(acc, gs, side(j), c, a, i, e, z)),
        z => z)
    case False{}:
      R.and_l(scan(r, k, j, w, h, acc), Bool.or(hits(acc, side(j), c), scan(r, k, j, w, h, c <> acc)), y)

def met(cs: +List<Cell>, +k: Nat, +j: Job, +w: Nat, +h: Nat, +acc: +List<Cell>, +gs: +List<Cell>, +a: Yes(R.apart(squares(gs, side(j)))), +i: Yes(all_in(acc, gs)), +y: Yes(scan(cs, k, j, w, h, acc))) ->
    Yes(leaf(k, j, w, h, gather(cs, gs, acc))):
  match cs:
    case Nil{}:
      y
    case Con{+c, +r}:
      met(r, k, j, w, h, keep(has(gs, c), c, acc), gs, a, keep_in(has(gs, c), c, acc, gs, {==}, i), met_go(has(gs, c), r, k, j, w, h, c, acc, gs, a, i, {==}, y))

# ---- As many machines as before ----

def keep_len(b: Bool, d: Bool, c: Cell, +x: +List<Cell>, +y: +List<Cell>, f: Yes(b) -> Yes(d), h: Yes(Nat.is_le(len(x), len(y)))) -> Yes(Nat.is_le(len(keep(b, c, x)), len(keep(d, c, y)))):
  match b d:
    case True{} True{}:
      h
    case True{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n+len(x), len(y))), A.false_true(f({==})))
    case False{} True{}:
      A.le_trans(len(x), len(y), 1n+len(y), h, A.le_succ(len(y)))
    case False{} False{}:
      h

def more(cs: +List<Cell>, +g: Cell, +gs: +List<Cell>, +x: +List<Cell>, +y: +List<Cell>, h: Yes(Nat.is_le(len(x), len(y)))) -> Yes(Nat.is_le(len(gather(cs, gs, x)), len(gather(cs, g <> gs, y)))):
  match cs:
    case Nil{}:
      h
    case Con{+c, +r}:
      more(r, g, gs, keep(has(gs, c), c, x), keep(has(g <> gs, c), c, y),
        keep_len(has(gs, c), has(g <> gs, c), c, x, y, z => or_r(same(g, c), has(gs, c), z), h))

def keep_more(b: Bool, d: Bool, c: Cell, +x: +List<Cell>, +y: +List<Cell>, f: Yes(b) -> Yes(d), h: Yes(Nat.is_le(1n+len(x), len(y)))) -> Yes(Nat.is_le(1n+len(keep(b, c, x)), len(keep(d, c, y)))):
  match b d:
    case True{} True{}:
      h
    case True{} False{}:
      Empty.absurd(Yes(Nat.is_le(2n+len(x), len(y))), A.false_true(f({==})))
    case False{} True{}:
      A.le_trans(1n+len(x), len(y), 1n+len(y), h, A.le_succ(len(y)))
    case False{} False{}:
      h

def grown(cs: +List<Cell>, +g: Cell, +gs: +List<Cell>, +x: +List<Cell>, +y: +List<Cell>, h: Yes(Nat.is_le(1n+len(x), len(y)))) -> Yes(Nat.is_le(1n+len(gather(cs, gs, x)), len(gather(cs, g <> gs, y)))):
  match cs:
    case Nil{}:
      h
    case Con{+c, +r}:
      grown(r, g, gs, keep(has(gs, c), c, x), keep(has(g <> gs, c), c, y), keep_more(has(gs, c), has(g <> gs, c), c, x, y, z => or_r(same(g, c), has(gs, c), z), h))

def not_true(b: Bool, n: Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(n))
    case False{}:
      {==}

def here_more(+r: +List<Cell>, +c: Cell, +g: Cell, +gs: +List<Cell>, +x: +List<Cell>, +y: +List<Cell>, h: Yes(Nat.is_le(len(x), len(y))), +e: {c == g : Cell}, +n: Yes(Bool.not(has(gs, g)))) ->
    Yes(Nat.is_le(1n+len(gather(r, gs, keep(has(gs, c), c, x))), len(gather(r, g <> gs, keep(has(g <> gs, c), c, y))))):
  %Equal.sym(Cell, c, g, e) : Yes(Nat.is_le(1n+len(gather(r, gs, keep(has(gs, _), _, x))), len(gather(r, g <> gs, keep(has(g <> gs, _), _, y)))))
  %Equal.sym(Bool, has(gs, g), False{}, not_true(has(gs, g), n)) : Yes(Nat.is_le(1n+len(gather(r, gs, keep(_, g, x))), len(gather(r, g <> gs, keep(has(g <> gs, g), g, y)))))
  %Equal.sym(Bool, has(g <> gs, g), True{}, or_l(same(g, g), has(gs, g), same_refl(g))) : Yes(Nat.is_le(1n+len(gather(r, gs, x)), len(gather(r, g <> gs, keep(_, g, y)))))
  grown(r, g, gs, x, g <> y, h)

def one_more(cs: +List<Cell>, +g: Cell, +gs: +List<Cell>, +x: +List<Cell>, +y: +List<Cell>, +h: Yes(Nat.is_le(len(x), len(y))), i: Yes(has(cs, g)), +n: Yes(Bool.not(has(gs, g)))) ->
    Yes(Nat.is_le(1n+len(gather(cs, gs, x)), len(gather(cs, g <> gs, y)))):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(1n+len(x), len(y))), A.false_true(i))
    case Con{+c, +r}:
      either(same(c, g), has(r, g), Yes(Nat.is_le(1n+len(gather(c <> r, gs, x)), len(gather(c <> r, g <> gs, y)))), i,
        +z => here_more(r, c, g, gs, x, y, h, same_eq(c, g, z), n),
        z => one_more(r, g, gs, keep(has(gs, c), c, x), keep(has(g <> gs, c), c, y),
          keep_len(has(gs, c), has(g <> gs, c), c, x, y, z => or_r(same(g, c), has(gs, c), z), h), z, n))

# ---- What covers a tile ----

def times_cons(+t: R.Sq, +r: +List<R.Sq>, c: Cell) -> {times(t <> r, c) == Nat.add(R.bit(covers(t, c)), times(r, c)) : Nat}:
  match c:
    case Cell{+i, +j}:
      {==}

def times_nil(c: Cell) -> {times(Nil{}, c) == 0n : Nat}:
  match c:
    case Cell{i, j}:
      {==}

def times_join(ms: +List<R.Sq>, +os: +List<R.Sq>, +c: Cell) -> {times(R.join(ms, os), c) == Nat.add(times(ms, c), times(os, c)) : Nat}:
  match ms:
    case Nil{}:
      %Equal.sym(Nat, times(Nil{}, c), 0n, times_nil(c)) : {times(os, c) == Nat.add(_, times(os, c)) : Nat}
      {==}
    case Con{+t, +r}:
      %Equal.sym(Nat, times(t <> R.join(r, os), c), Nat.add(R.bit(covers(t, c)), times(R.join(r, os), c)), times_cons(t, R.join(r, os), c)) :
        {_ == Nat.add(times(t <> r, c), times(os, c)) : Nat}
      %Equal.sym(Nat, times(t <> r, c), Nat.add(R.bit(covers(t, c)), times(r, c)), times_cons(t, r, c)) :
        {Nat.add(R.bit(covers(t, c)), times(R.join(r, os), c)) == Nat.add(_, times(os, c)) : Nat}
      %Equal.sym(Nat, times(R.join(r, os), c), Nat.add(times(r, c), times(os, c)), times_join(r, os, c)) :
        {Nat.add(R.bit(covers(t, c)), _) == Nat.add(Nat.add(R.bit(covers(t, c)), times(r, c)), times(os, c)) : Nat}
      Equal.sym(Nat, Nat.add(Nat.add(R.bit(covers(t, c)), times(r, c)), times(os, c)), Nat.add(R.bit(covers(t, c)), Nat.add(times(r, c), times(os, c))),
        A.add_assoc(R.bit(covers(t, c)), times(r, c), times(os, c)))

def times_once(+ts: +List<R.Sq>, c: Cell, a: Yes(R.apart(ts))) -> Yes(Nat.is_le(times(ts, c), 1n)):
  match c:
    case Cell{+i, +j}:
      R.once(ts, i, j, a)

def pos_l(+x: Nat, +y: Nat, h: Yes(Nat.is_lt(0n, x))) -> Yes(Nat.is_lt(0n, Nat.add(x, y))):
  A.lt_le_trans(0n, x, Nat.add(x, y), h, A.le_add_r(x, y))

def pos_r(+x: Nat, +y: Nat, h: Yes(Nat.is_lt(0n, y))) -> Yes(Nat.is_lt(0n, Nat.add(x, y))):
  A.lt_le_trans(0n, y, Nat.add(x, y), h, A.le_add_l(x, y))

# A tile isn't covered by two lists of blocks that lie apart.
def clash(+ms: +List<R.Sq>, +os: +List<R.Sq>, +c: Cell, a: Yes(R.apart(R.join(ms, os))), x: Yes(Nat.is_lt(0n, times(ms, c))), y: Yes(Nat.is_lt(0n, times(os, c)))) -> Empty:
  A.false_true(A.le_trans(2n, Nat.add(times(ms, c), times(os, c)), 1n,
    A.add_le_add(1n, times(ms, c), 1n, times(os, c), A.succ_le_of_lt(0n, times(ms, c), x), A.succ_le_of_lt(0n, times(os, c), y)),
    (%times_join(ms, os, c) : Yes(Nat.is_le(_, 1n)) times_once(R.join(ms, os), c, a))))

def held_l(+ns: +List<R.Sq>, +os: +List<R.Sq>, +c: Cell, h: Yes(held(ns, c))) -> Yes(held(R.join(ns, os), c)):
  %Equal.sym(Nat, times(R.join(ns, os), c), Nat.add(times(ns, c), times(os, c)), times_join(ns, os, c)) : Yes(Nat.is_lt(0n, _))
  pos_l(times(ns, c), times(os, c), h)

def held_r(+ns: +List<R.Sq>, +os: +List<R.Sq>, +c: Cell, h: Yes(held(os, c))) -> Yes(held(R.join(ns, os), c)):
  %Equal.sym(Nat, times(R.join(ns, os), c), Nat.add(times(ns, c), times(os, c)), times_join(ns, os, c)) : Yes(Nat.is_lt(0n, _))
  pos_r(times(ns, c), times(os, c), h)

def bit_pos(b: Bool, y: Yes(b)) -> Yes(Nat.is_lt(0n, R.bit(b))):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), A.false_true(y))

def pos_bit(b: Bool, y: Yes(Nat.is_lt(0n, R.bit(b)))) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      y

def under_times(gs: +List<Cell>, +s: Nat, +c: Cell, y: Yes(under(gs, s, c))) -> Yes(Nat.is_lt(0n, times(squares(gs, s), c))):
  match gs:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_lt(0n, times(Nil{}, c))), A.false_true(y))
    case Con{+g, +r}:
      %Equal.sym(Nat, times(at_sq(g, s) <> squares(r, s), c), Nat.add(R.bit(covers(at_sq(g, s), c)), times(squares(r, s), c)), times_cons(at_sq(g, s), squares(r, s), c)) :
        Yes(Nat.is_lt(0n, _))
      either(covers(at_sq(g, s), c), under(r, s, c), Yes(Nat.is_lt(0n, Nat.add(R.bit(covers(at_sq(g, s), c)), times(squares(r, s), c)))), y,
        z => pos_l(R.bit(covers(at_sq(g, s), c)), times(squares(r, s), c), bit_pos(covers(at_sq(g, s), c), z)),
        z => pos_r(R.bit(covers(at_sq(g, s), c)), times(squares(r, s), c), under_times(r, s, c, z)))

def under_at(gs: +List<Cell>, +s: Nat, +c: Cell, +g: Cell, h: Yes(has(gs, g)), +y: Yes(covers(at_sq(g, s), c))) -> Yes(under(gs, s, c)):
  match gs:
    case Nil{}:
      h
    case Con{+b, +r}:
      either(same(b, g), has(r, g), Yes(under(b <> r, s, c)), h,
        +z => or_l(covers(at_sq(b, s), c), under(r, s, c), (%Equal.sym(Cell, b, g, same_eq(b, g, z)) : Yes(covers(at_sq(_, s), c)) y)),
        z => or_r(covers(at_sq(b, s), c), under(r, s, c), under_at(r, s, c, g, z, y)))

def under_up(ps: +List<Cell>, +gs: +List<Cell>, +s: Nat, +c: Cell, +i: Yes(all_in(ps, gs)), y: Yes(under(ps, s, c))) -> Yes(under(gs, s, c)):
  match ps:
    case Nil{}:
      Empty.absurd(Yes(under(gs, s, c)), A.false_true(y))
    case Con{+g, +r}:
      either(covers(at_sq(g, s), c), under(r, s, c), Yes(under(gs, s, c)), y,
        z => under_at(gs, s, c, g, R.and_l(has(gs, g), all_in(r, gs), i), z),
        z => under_up(r, gs, s, c, R.and_r(has(gs, g), all_in(r, gs), i), z))

# ---- More cells that may carry do no harm ----

def mate_at(ys: +List<Cell>, +g: Cell, +s: Nat, +c: Cell, +b: Cell, h: Yes(has(ys, b)), +y: Yes(Bool.and(Bool.not(same(c, b)), Bool.or(beside(g, s, b), beside(c, 1n, b))))) -> Yes(mate(ys, g, s, c)):
  match ys:
    case Nil{}:
      h
    case Con{+x, +r}:
      either(same(x, b), has(r, b), Yes(mate(x <> r, g, s, c)), h,
        +z => or_l(Bool.and(Bool.not(same(c, x)), Bool.or(beside(g, s, x), beside(c, 1n, x))), mate(r, g, s, c),
          (%Equal.sym(Cell, x, b, same_eq(x, b, z)) : Yes(Bool.and(Bool.not(same(c, _)), Bool.or(beside(g, s, _), beside(c, 1n, _)))) y)),
        z => or_r(Bool.and(Bool.not(same(c, x)), Bool.or(beside(g, s, x), beside(c, 1n, x))), mate(r, g, s, c), mate_at(r, g, s, c, b, z, y)))

def mate_up(xs: +List<Cell>, +ys: +List<Cell>, +g: Cell, +s: Nat, +c: Cell, +i: Yes(all_in(xs, ys)), y: Yes(mate(xs, g, s, c))) -> Yes(mate(ys, g, s, c)):
  match xs:
    case Nil{}:
      Empty.absurd(Yes(mate(ys, g, s, c)), A.false_true(y))
    case Con{+b, +r}:
      either(Bool.and(Bool.not(same(c, b)), Bool.or(beside(g, s, b), beside(c, 1n, b))), mate(r, g, s, c), Yes(mate(ys, g, s, c)), y,
        z => mate_at(ys, g, s, c, b, R.and_l(has(ys, b), all_in(r, ys), i), z),
        z => mate_up(r, ys, g, s, c, R.and_r(has(ys, b), all_in(r, ys), i), z))

def company_up(deep: Bool, +ports: Nat, +xs: +List<Cell>, +ys: +List<Cell>, +g: Cell, +s: Nat, +c: Cell, +w: Nat, +h: Nat, +i: Yes(all_in(xs, ys)), y: Yes(company(deep, ports, xs, g, s, c, w, h))) ->
    Yes(company(deep, ports, ys, g, s, c, w, h)):
  match deep:
    case False{}:
      {==}
    case True{}:
      either(Nat.is_le(ports, outer(c, w, h)), mate(xs, g, s, c), Yes(company(True{}, ports, ys, g, s, c, w, h)), y,
        z => or_l(Nat.is_le(ports, outer(c, w, h)), mate(ys, g, s, c), z),
        z => or_r(Nat.is_le(ports, outer(c, w, h)), mate(ys, g, s, c), mate_up(xs, ys, g, s, c, i, z)))

def reached_at(rs: +List<Cell>, +ys: +List<Cell>, +deep: Bool, +ports: Nat, +g: Cell, +s: Nat, +w: Nat, +h: Nat, +c: Cell, m: Yes(has(rs, c)),
    +y: Yes(Bool.and(beside(g, s, c), company(deep, ports, ys, g, s, c, w, h)))) -> Yes(reached(rs, ys, deep, ports, g, s, w, h)):
  match rs:
    case Nil{}:
      m
    case Con{+x, +r}:
      either(same(x, c), has(r, c), Yes(reached(x <> r, ys, deep, ports, g, s, w, h)), m,
        +z => or_l(Bool.and(beside(g, s, x), company(deep, ports, ys, g, s, x, w, h)), reached(r, ys, deep, ports, g, s, w, h),
          (%Equal.sym(Cell, x, c, same_eq(x, c, z)) : Yes(Bool.and(beside(g, s, _), company(deep, ports, ys, g, s, _, w, h))) y)),
        z => or_r(Bool.and(beside(g, s, x), company(deep, ports, ys, g, s, x, w, h)), reached(r, ys, deep, ports, g, s, w, h), reached_at(r, ys, deep, ports, g, s, w, h, c, z, y)))

def reached_up(rs: +List<Cell>, +xs: +List<Cell>, +ys: +List<Cell>, +deep: Bool, +ports: Nat, +g: Cell, +s: Nat, +w: Nat, +h: Nat, +k: Yes(all_in(rs, ys)), +i: Yes(all_in(xs, ys)),
    y: Yes(reached(rs, xs, deep, ports, g, s, w, h))) -> Yes(reached(ys, ys, deep, ports, g, s, w, h)):
  match rs:
    case Nil{}:
      Empty.absurd(Yes(reached(ys, ys, deep, ports, g, s, w, h)), A.false_true(y))
    case Con{+c, +r}:
      either(Bool.and(beside(g, s, c), company(deep, ports, xs, g, s, c, w, h)), reached(r, xs, deep, ports, g, s, w, h), Yes(reached(ys, ys, deep, ports, g, s, w, h)), y,
        +z => reached_at(ys, ys, deep, ports, g, s, w, h, c, R.and_l(has(ys, c), all_in(r, ys), k),
          R.and_i(beside(g, s, c), company(deep, ports, ys, g, s, c, w, h), R.and_l(beside(g, s, c), company(deep, ports, xs, g, s, c, w, h), z),
            company_up(deep, ports, xs, ys, g, s, c, w, h, i, R.and_r(beside(g, s, c), company(deep, ports, xs, g, s, c, w, h), z)))),
        z => reached_up(r, xs, ys, deep, ports, g, s, w, h, R.and_r(has(ys, c), all_in(r, ys), k), i, z))

def one_reached(gs: +List<Cell>, +xs: +List<Cell>, +deep: Bool, +ports: Nat, +s: Nat, +w: Nat, +h: Nat, +g: Cell, m: Yes(has(gs, g)), +y: Yes(all_reached(gs, xs, deep, ports, s, w, h))) ->
    Yes(reached(xs, xs, deep, ports, g, s, w, h)):
  match gs:
    case Nil{}:
      Empty.absurd(Yes(reached(xs, xs, deep, ports, g, s, w, h)), A.false_true(m))
    case Con{+b, +r}:
      either(same(b, g), has(r, g), Yes(reached(xs, xs, deep, ports, g, s, w, h)), m,
        +z => (%same_eq(b, g, z) : Yes(reached(xs, xs, deep, ports, _, s, w, h)) R.and_l(reached(xs, xs, deep, ports, b, s, w, h), all_reached(r, xs, deep, ports, s, w, h), y)),
        z => one_reached(r, xs, deep, ports, s, w, h, g, z, R.and_r(reached(xs, xs, deep, ports, b, s, w, h), all_reached(r, xs, deep, ports, s, w, h), y)))

def all_up(ps: +List<Cell>, +gs: +List<Cell>, +xs: +List<Cell>, +ys: +List<Cell>, +deep: Bool, +ports: Nat, +s: Nat, +w: Nat, +h: Nat, +p: Yes(all_in(ps, gs)), +i: Yes(all_in(xs, ys)),
    +y: Yes(all_reached(gs, xs, deep, ports, s, w, h))) -> Yes(all_reached(ps, ys, deep, ports, s, w, h)):
  match ps:
    case Nil{}:
      {==}
    case Con{+g, +r}:
      R.and_i(reached(ys, ys, deep, ports, g, s, w, h), all_reached(r, ys, deep, ports, s, w, h),
        reached_up(xs, xs, ys, deep, ports, g, s, w, h, i, i, one_reached(gs, xs, deep, ports, s, w, h, g, R.and_l(has(gs, g), all_in(r, gs), p), y)),
        all_up(r, gs, xs, ys, deep, ports, s, w, h, R.and_r(has(gs, g), all_in(r, gs), p), i, y))

# ---- The tiles that carry are free in the drawing ----

def wider(xs: +List<Cell>, +c: Cell, +ys: +List<Cell>, +i: Yes(all_in(xs, ys))) -> Yes(all_in(xs, c <> ys)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      R.and_i(has(c <> ys, x), all_in(r, c <> ys), or_r(same(c, x), has(ys, x), R.and_l(has(ys, x), all_in(r, ys), i)), wider(r, c, ys, R.and_r(has(ys, x), all_in(r, ys), i)))

def keep_all(b: Bool, d: Bool, +c: Cell, +x: +List<Cell>, +y: +List<Cell>, f: Yes(b) -> Yes(d), +i: Yes(all_in(x, y))) -> Yes(all_in(keep(b, c, x), keep(d, c, y))):
  match b d:
    case True{} True{}:
      R.and_i(has(c <> y, c), all_in(x, c <> y), or_l(same(c, c), has(y, c), same_refl(c)), wider(x, c, y, i))
    case True{} False{}:
      Empty.absurd(Yes(all_in(c <> x, y)), A.false_true(f({==})))
    case False{} True{}:
      wider(x, c, y, i)
    case False{} False{}:
      i

def keep_rim(b: Bool, d: Bool, +c: Cell, +x: +List<Cell>, +y: +List<Cell>, +w: Nat, +h: Nat, f: Yes(b) -> Yes(d), i: Yes(Nat.is_le(rim(x, w, h), rim(y, w, h)))) ->
    Yes(Nat.is_le(rim(keep(b, c, x), w, h), rim(keep(d, c, y), w, h))):
  match b d:
    case True{} True{}:
      A.add_le_add_l(outer(c, w, h), rim(x, w, h), rim(y, w, h), i)
    case True{} False{}:
      Empty.absurd(Yes(Nat.is_le(rim(c <> x, w, h), rim(y, w, h))), A.false_true(f({==})))
    case False{} True{}:
      A.le_trans(rim(x, w, h), rim(y, w, h), Nat.add(outer(c, w, h), rim(y, w, h)), i, A.le_add_l(outer(c, w, h), rim(y, w, h)))
    case False{} False{}:
      i

# The node of the drawing is a tile of a node of the print.
def on_node(v: Maybe<&2, Cell>, +ns: +List<R.Sq>) -> Bool:
  match v:
    case None{}:
      True{}
    case Some{c}:
      held(ns, c)

def node_held(v: Maybe<&2, Cell>, +ns: +List<R.Sq>, +c: Cell, +o: Yes(on_node(v, ns)), y: Yes(is_node(v, c))) -> Yes(held(ns, c)):
  match v:
    case None{}:
      Empty.absurd(Yes(held(ns, c)), A.false_true(y))
    case Some{+b}:
      %same_eq(b, c, y) : Yes(held(ns, _))
      o

def tail_apart(ms: +List<R.Sq>, +os: +List<R.Sq>, +a: Yes(R.apart(R.join(ms, os)))) -> Yes(R.apart(os)):
  match ms:
    case Nil{}:
      a
    case Con{+t, +r}:
      tail_apart(r, os, R.and_r(R.clear(R.join(r, os), t), R.apart(R.join(r, os)), a))

def carries_free(+ps: +List<Cell>, +gs: +List<Cell>, +v: Maybe<&2, Cell>, +s: Nat, +ns: +List<R.Sq>, +os: +List<R.Sq>, +c: Cell, +a: Yes(R.apart(R.join(squares(gs, s), R.join(ns, os)))),
    +p: Yes(all_in(ps, gs)), +o: Yes(on_node(v, ns)), +y: Yes(held(os, c))) -> Yes(free(ps, v, s, c)):
  R.and_i(Bool.not(under(ps, s, c)), Bool.not(is_node(v, c)),
    not_i(under(ps, s, c), z => clash(squares(gs, s), R.join(ns, os), c, a, under_times(gs, s, c, under_up(ps, gs, s, c, p, z)), held_r(ns, os, c, y))),
    not_i(is_node(v, c), z => clash(ns, os, c, tail_apart(squares(gs, s), R.join(ns, os), a), node_held(v, ns, c, o, z), y)))

def carried_in(cs: +List<Cell>, +ps: +List<Cell>, +gs: +List<Cell>, +v: Maybe<&2, Cell>, +s: Nat, +ns: +List<R.Sq>, +os: +List<R.Sq>, +a: Yes(R.apart(R.join(squares(gs, s), R.join(ns, os)))),
    +p: Yes(all_in(ps, gs)), +o: Yes(on_node(v, ns))) -> Yes(all_in(carried(cs, os), frees(cs, ps, v, s))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      keep_all(held(os, c), free(ps, v, s, c), c, carried(r, os), frees(r, ps, v, s), +y => carries_free(ps, gs, v, s, ns, os, c, a, p, o, y), carried_in(r, ps, gs, v, s, ns, os, a, p, o))

def carried_rim(cs: +List<Cell>, +ps: +List<Cell>, +gs: +List<Cell>, +v: Maybe<&2, Cell>, +s: Nat, +ns: +List<R.Sq>, +os: +List<R.Sq>, +w: Nat, +h: Nat, +a: Yes(R.apart(R.join(squares(gs, s), R.join(ns, os)))),
    +p: Yes(all_in(ps, gs)), +o: Yes(on_node(v, ns))) -> Yes(Nat.is_le(rim(carried(cs, os), w, h), rim(frees(cs, ps, v, s), w, h))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      keep_rim(held(os, c), free(ps, v, s, c), c, carried(r, os), frees(r, ps, v, s), w, h, +y => carries_free(ps, gs, v, s, ns, os, c, a, p, o, y), carried_rim(r, ps, gs, v, s, ns, os, w, h, a, p, o))

# What the rules must give: see the head of this file.
def Carries(+j: Job, +gs: +List<Cell>, +os: +List<R.Sq>, +w: Nat, +h: Nat) -> Data:
  Yes(good.go(carried(cells(w, h), os), j, gs, w, h))

def good_up(j: Job, +xs: +List<Cell>, +ys: +List<Cell>, +ps: +List<Cell>, +gs: +List<Cell>, +w: Nat, +h: Nat, +p: Yes(all_in(ps, gs)), +i: Yes(all_in(xs, ys)), +m: Yes(Nat.is_le(rim(xs, w, h), rim(ys, w, h))),
    +y: Yes(good.go(xs, j, gs, w, h))) -> Yes(good.go(ys, j, ps, w, h)):
  match j:
    case Job{+q, power, +ports, +deep}:
      +b = {all_reached(gs, xs, deep, ports, 1n+q, w, h) : Bool}
      R.and_i(Nat.is_le(ports, rim(ys, w, h)), all_reached(ps, ys, deep, ports, 1n+q, w, h),
        A.le_trans(ports, rim(xs, w, h), rim(ys, w, h), R.and_l(Nat.is_le(ports, rim(xs, w, h)), b, y), m),
        all_up(ps, gs, xs, ys, deep, ports, 1n+q, w, h, p, i, R.and_r(Nat.is_le(ports, rim(xs, w, h)), b, y)))

def print_good(+j: Job, +ps: +List<Cell>, +gs: +List<Cell>, +v: Maybe<&2, Cell>, +ns: +List<R.Sq>, +os: +List<R.Sq>, +w: Nat, +h: Nat, +a: Yes(R.apart(R.join(squares(gs, side(j)), R.join(ns, os)))),
    +p: Yes(all_in(ps, gs)), +o: Yes(on_node(v, ns)), y: Carries(j, gs, os, w, h)) -> Yes(good(j, ps, v, w, h)):
  good_up(j, carried(cells(w, h), os), frees(cells(w, h), ps, v, side(j)), ps, gs, w, h, p,
    carried_in(cells(w, h), ps, gs, v, side(j), ns, os, a, p, o), carried_rim(cells(w, h), ps, gs, v, side(j), ns, os, w, h, a, p, o), y)

# ---- The box is one of those gone through ----

def no_node_at(vs: +List<Cell>, +j: Job, +ps: +List<Cell>, +w: Nat, +h: Nat, +v: Cell, m: Yes(has(vs, v)), +y: Yes(no_node(vs, j, ps, w, h))) ->
    Yes(Bool.or(under(ps, side(j), v), Bool.not(good(j, ps, Some{v}, w, h)))):
  match vs:
    case Nil{}:
      Empty.absurd(Yes(Bool.or(under(ps, side(j), v), Bool.not(good(j, ps, Some{v}, w, h)))), A.false_true(m))
    case Con{+b, +r}:
      either(same(b, v), has(r, v), Yes(Bool.or(under(ps, side(j), v), Bool.not(good(j, ps, Some{v}, w, h)))), m,
        +z => (%same_eq(b, v, z) : Yes(Bool.or(under(ps, side(j), _), Bool.not(good(j, ps, Some{_}, w, h))))
          R.and_l(Bool.or(under(ps, side(j), b), Bool.not(good(j, ps, Some{b}, w, h))), no_node(r, j, ps, w, h), y)),
        z => no_node_at(r, j, ps, w, h, v, z, R.and_r(Bool.or(under(ps, side(j), b), Bool.not(good(j, ps, Some{b}, w, h))), no_node(r, j, ps, w, h), y)))

def not_bad(power: Bool, +j: Job, +ps: +List<Cell>, +gs: +List<Cell>, +v: Cell, +ns: +List<R.Sq>, +os: +List<R.Sq>, +w: Nat, +h: Nat, +a: Yes(R.apart(R.join(squares(gs, side(j)), R.join(ns, os)))),
    +p: Yes(all_in(ps, gs)), +o: Yes(Bool.or(Bool.not(power), held(ns, v))), +u: Yes(Bool.or(Bool.not(power), has(cells(w, h), v))), +y: Carries(j, gs, os, w, h), b: Yes(bad.go(power, j, ps, w, h))) -> Empty:
  match power:
    case True{}:
      either(under(ps, side(j), v), Bool.not(good(j, ps, Some{v}, w, h)), Empty, no_node_at(cells(w, h), j, ps, w, h, v, u, b),
        z => clash(squares(gs, side(j)), R.join(ns, os), v, a, under_times(gs, side(j), v, under_up(ps, gs, side(j), v, p, z)), held_l(ns, os, v, o)),
        z => R.not_both(good(j, ps, Some{v}, w, h), print_good(j, ps, gs, Some{v}, ns, os, w, h, a, p, o, y), z))
    case False{}:
      R.not_both(good(j, ps, None{}, w, h), print_good(j, ps, gs, None{}, ns, os, w, h, a, p, {==}, y), b)

# ---- Every machine has its place in the scan ----

def past(+i: Nat, +q: Nat) -> Yes(Nat.is_lt(i, Nat.add(i, 1n+q))):
  %Equal.sym(Nat, Nat.add(i, 1n+q), 1n+Nat.add(i, q), A.add_succ(i, q)) : Yes(Nat.is_lt(i, _))
  A.lt_of_succ_le(i, 1n+Nat.add(i, q), A.le_add_r(i, q))

def self_meets(c: Cell, +q: Nat) -> Yes(R.meets(at_sq(c, 1n+q), at_sq(c, 1n+q))):
  match c:
    case Cell{+i, +j}:
      +x = {R.and_i(Nat.is_lt(i, Nat.add(i, 1n+q)), Nat.is_lt(i, Nat.add(i, 1n+q)), past(i, q), past(i, q)) : Yes(R.share(i, 1n+q, i, 1n+q))}
      +y = {R.and_i(Nat.is_lt(j, Nat.add(j, 1n+q)), Nat.is_lt(j, Nat.add(j, 1n+q)), past(j, q), past(j, q)) : Yes(R.share(j, 1n+q, j, 1n+q))}
      R.and_i(R.share(i, 1n+q, i, 1n+q), R.share(j, 1n+q, j, 1n+q), x, y)

def all_there(gs: +List<Cell>, +cs: +List<Cell>, +q: Nat, +a: Yes(R.apart(squares(gs, 1n+q))), +i: Yes(all_in(gs, cs))) -> Yes(Nat.is_le(len(gs), len(gather(cs, gs, Nil{})))):
  match gs:
    case Nil{}:
      A.zero_le(len(gather(cs, Nil{}, Nil{})))
    case Con{+g, +r}:
      A.le_trans(1n+len(r), 1n+len(gather(cs, r, Nil{})), len(gather(cs, g <> r, Nil{})),
        all_there(r, cs, q, R.and_r(R.clear(squares(r, 1n+q), at_sq(g, 1n+q)), R.apart(squares(r, 1n+q)), a), R.and_r(has(cs, g), all_in(r, cs), i)),
        one_more(cs, g, r, Nil{}, Nil{}, {==}, R.and_l(has(cs, g), all_in(r, cs), i),
          not_i(has(r, g), z => clear_at(r, 1n+q, at_sq(g, 1n+q), g, R.and_l(R.clear(squares(r, 1n+q), at_sq(g, 1n+q)), R.apart(squares(r, 1n+q)), a), z, self_meets(g, q)))))

def sub_zero(w: Nat) -> {w == Nat.sub(w, 0n) : Nat}:
  match w:
    case 0n:
      {==}
    case 1n+p:
      {==}

def lt_sub(+x: Nat, q: Nat, +w: Nat, y: Yes(Nat.is_le(Nat.add(x, 1n+q), w))) -> Yes(Nat.is_lt(x, Nat.sub(w, q))):
  match q w:
    case 0n +w:
      %sub_zero(w) : Yes(Nat.is_lt(x, _))
      A.lt_of_succ_le(x, w, (%Equal.trans(Nat, Nat.add(x, 1n), 1n+Nat.add(x, 0n), 1n+x, A.add_succ(x, 0n), A.succ_cong(Nat.add(x, 0n), x, A.add_zero(x))) : Yes(Nat.is_le(_, w)) y))
    case 1n++p 0n:
      Empty.absurd(Yes(Nat.is_lt(x, 0n)), A.false_true((%A.add_succ(x, 1n+p) : Yes(Nat.is_le(_, 0n)) y)))
    case 1n++p 1n++n:
      lt_sub(x, p, n, (%A.add_succ(x, 1n+p) : Yes(Nat.is_le(_, 1n+n)) y))

def spot_go(g: Cell, +q: Nat, +w: Nat, +h: Nat, +y: Yes(R.lies(at_sq(g, 1n+q), w, h))) -> Yes(has(cells(Nat.sub(w, q), Nat.sub(h, q)), g)):
  match g:
    case Cell{+i, +j}:
      cells_has(Nat.sub(w, q), Nat.sub(h, q), i, j,
        lt_sub(i, q, w, R.and_l(Nat.is_le(Nat.add(i, 1n+q), w), Nat.is_le(Nat.add(j, 1n+q), h), y)),
        lt_sub(j, q, h, R.and_r(Nat.is_le(Nat.add(i, 1n+q), w), Nat.is_le(Nat.add(j, 1n+q), h), y)), A.dec_eq(1n+i, Nat.sub(w, q)))

def in_spots(gs: +List<Cell>, +os: +List<R.Sq>, +q: Nat, +w: Nat, +h: Nat, +y: Yes(R.inside(R.join(squares(gs, 1n+q), os), w, h))) -> Yes(all_in(gs, cells(Nat.sub(w, q), Nat.sub(h, q)))):
  match gs:
    case Nil{}:
      {==}
    case Con{+g, +r}:
      R.and_i(has(cells(Nat.sub(w, q), Nat.sub(h, q)), g), all_in(r, cells(Nat.sub(w, q), Nat.sub(h, q))),
        spot_go(g, q, w, h, R.and_l(R.lies(at_sq(g, 1n+q), w, h), R.inside(R.join(squares(r, 1n+q), os), w, h), y)),
        in_spots(r, os, q, w, h, R.and_r(R.lies(at_sq(g, 1n+q), w, h), R.inside(R.join(squares(r, 1n+q), os), w, h), y)))

def head_clear(ms: +List<R.Sq>, +os: +List<R.Sq>, +t: R.Sq, +a: Yes(R.clear(R.join(ms, os), t))) -> Yes(R.clear(ms, t)):
  match ms:
    case Nil{}:
      {==}
    case Con{+b, +r}:
      R.and_i(Bool.not(R.meets(t, b)), R.clear(r, t), R.and_l(Bool.not(R.meets(t, b)), R.clear(R.join(r, os), t), a), head_clear(r, os, t, R.and_r(Bool.not(R.meets(t, b)), R.clear(R.join(r, os), t), a)))

def head_apart(ms: +List<R.Sq>, +os: +List<R.Sq>, +a: Yes(R.apart(R.join(ms, os)))) -> Yes(R.apart(ms)):
  match ms:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      R.and_i(R.clear(r, t), R.apart(r), head_clear(r, os, t, R.and_l(R.clear(R.join(r, os), t), R.apart(R.join(r, os)), a)), head_apart(r, os, R.and_r(R.clear(R.join(r, os), t), R.apart(R.join(r, os)), a)))

def tail_inside(ms: +List<R.Sq>, +os: +List<R.Sq>, +w: Nat, +h: Nat, +a: Yes(R.inside(R.join(ms, os), w, h))) -> Yes(R.inside(os, w, h)):
  match ms:
    case Nil{}:
      a
    case Con{+t, +r}:
      tail_inside(r, os, w, h, R.and_r(R.lies(t, w, h), R.inside(R.join(r, os), w, h), a))

# ---- A tile under a block lies in the box ----

def cover_in(t: R.Sq, c: Cell, +w: Nat, +h: Nat, +l: Yes(R.lies(t, w, h)), +y: Yes(covers(t, c))) -> Yes(has(cells(w, h), c)):
  match t c:
    case R.Sq{+x, +z, +s} Cell{+i, +j}:
      cells_has(w, h, i, j,
        A.lt_le_trans(i, Nat.add(x, s), w, R.on_to(i, x, s, R.and_l(R.on(i, x, s), R.on(j, z, s), y)), R.and_l(Nat.is_le(Nat.add(x, s), w), Nat.is_le(Nat.add(z, s), h), l)),
        A.lt_le_trans(j, Nat.add(z, s), h, R.on_to(j, z, s, R.and_r(R.on(i, x, s), R.on(j, z, s), y)), R.and_r(Nat.is_le(Nat.add(x, s), w), Nat.is_le(Nat.add(z, s), h), l)), A.dec_eq(1n+i, w))

def pos_or(+x: Nat, +y: Nat, h: Yes(Nat.is_lt(0n, Nat.add(x, y)))) -> Yes(Bool.or(Nat.is_lt(0n, x), Nat.is_lt(0n, y))):
  match x:
    case 0n:
      h
    case 1n+p:
      {==}

def held_in(ts: +List<R.Sq>, +c: Cell, +w: Nat, +h: Nat, +l: Yes(R.inside(ts, w, h)), y: Yes(held(ts, c))) -> Yes(has(cells(w, h), c)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(has(cells(w, h), c)), A.false_true((%times_nil(c) : Yes(Nat.is_lt(0n, _)) y)))
    case Con{+t, +r}:
      either(Nat.is_lt(0n, R.bit(covers(t, c))), Nat.is_lt(0n, times(r, c)), Yes(has(cells(w, h), c)),
        pos_or(R.bit(covers(t, c)), times(r, c), (%times_cons(t, r, c) : Yes(Nat.is_lt(0n, _)) y)),
        z => cover_in(t, c, w, h, R.and_l(R.lies(t, w, h), R.inside(r, w, h), l), pos_bit(covers(t, c), z)),
        z => held_in(r, c, w, h, R.and_r(R.lies(t, w, h), R.inside(r, w, h), l), z))

def empty_on(i: Nat, x: Nat, y: Yes(R.on(i, x, 0n))) -> Empty:
  match i x:
    case 0n 0n:
      A.false_true(y)
    case 0n 1n+p:
      A.false_true(y)
    case 1n+k 0n:
      A.false_true(y)
    case 1n+k 1n+p:
      empty_on(k, p, y)

# A block over a tile isn't empty.
def side_pos(t: R.Sq, c: Cell, +r: +List<R.Sq>, +y: Yes(covers(t, c))) -> Yes(Nat.is_le(1n, R.area(t <> r))):
  match t c:
    case R.Sq{+x, +z, 0n} Cell{+i, +j}:
      Empty.absurd(Yes(Nat.is_le(1n, R.area(r))), empty_on(i, x, R.and_l(R.on(i, x, 0n), R.on(j, z, 0n), y)))
    case R.Sq{x, z, 1n++s} Cell{i, j}:
      A.zero_le(Nat.add(Nat.add(s, Nat.mul(s, 1n+s)), R.area(r)))

def area_cons(t: R.Sq, +r: +List<R.Sq>) -> Yes(Nat.is_le(R.area(r), R.area(t <> r))):
  match t:
    case R.Sq{x, y, +s}:
      A.le_add_l(Nat.mul(s, s), R.area(r))

def held_area(ts: +List<R.Sq>, +c: Cell, y: Yes(held(ts, c))) -> Yes(Nat.is_le(1n, R.area(ts))):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true((%times_nil(c) : Yes(Nat.is_lt(0n, _)) y)))
    case Con{+t, +r}:
      either(Nat.is_lt(0n, R.bit(covers(t, c))), Nat.is_lt(0n, times(r, c)), Yes(Nat.is_le(1n, R.area(t <> r))),
        pos_or(R.bit(covers(t, c)), times(r, c), (%times_cons(t, r, c) : Yes(Nat.is_lt(0n, _)) y)),
        z => side_pos(t, c, r, pos_bit(covers(t, c), z)),
        z => A.le_trans(1n, R.area(r), R.area(t <> r), held_area(r, c, z), area_cons(t, r)))

# ---- The least box ----

def same_len(gs: +List<Cell>, +s: Nat) -> {len(gs) == R.len(squares(gs, s)) : Nat}:
  match gs:
    case Nil{}:
      {==}
    case Con{g, +r}:
      A.succ_cong(len(r), R.len(squares(r, s)), same_len(r, s))

def side_at(g: Cell, +s: Nat) -> Yes(R.side_is(at_sq(g, s), s)):
  match g:
    case Cell{i, j}:
      A.is_eq_refl(s)

def sides(gs: +List<Cell>, +s: Nat) -> Yes(R.all_side(squares(gs, s), s)):
  match gs:
    case Nil{}:
      {==}
    case Con{+g, +r}:
      R.and_i(R.side_is(at_sq(g, s), s), R.all_side(squares(r, s), s), side_at(g, s), sides(r, s))

def row_at(t: Nat, +h: Nat, +w: Nat, +j: Job, +k: Nat, +a: Nat, +l: Yes(Nat.is_le(h, t)), +c: Yes(shut_row(t, w, j, k, a)), o: {h == t : Nat} | ({h == t : Nat} -> Empty)) -> Yes(shut(j, k, a, w, h)):
  match t o:
    case 0n o:
      %Equal.sym(Nat, h, 0n, A.le_zero(h, l)) : Yes(shut(j, k, a, w, _))
      c
    case 1n++p Inl{x}:
      %Equal.sym(Nat, h, 1n+p, x) : Yes(shut(j, k, a, w, _))
      R.and_l(shut(j, k, a, w, 1n+p), shut_row(p, w, j, k, a), c)
    case 1n++p Inr{y}:
      row_at(p, h, w, j, k, a, R.less(h, p, l, y), R.and_r(shut(j, k, a, w, 1n+p), shut_row(p, w, j, k, a), c), A.dec_eq(h, p))

def grid_at(t: Nat, +w: Nat, +h: Nat, +top: Nat, +j: Job, +k: Nat, +a: Nat, +l: Yes(Nat.is_le(w, t)), +m: Yes(Nat.is_le(h, top)), +c: Yes(shut_all(t, top, j, k, a)),
    o: {w == t : Nat} | ({w == t : Nat} -> Empty)) -> Yes(shut(j, k, a, w, h)):
  match t o:
    case 0n o:
      row_at(top, h, w, j, k, a, m, (%Equal.sym(Nat, w, 0n, A.le_zero(w, l)) : Yes(shut_row(top, _, j, k, a)) c), A.dec_eq(h, top))
    case 1n++p Inl{x}:
      row_at(top, h, w, j, k, a, m, (%Equal.sym(Nat, w, 1n+p, x) : Yes(shut_row(top, _, j, k, a)) R.and_l(shut_row(top, 1n+p, j, k, a), shut_all(p, top, j, k, a), c)), A.dec_eq(h, top))
    case 1n++p Inr{y}:
      grid_at(p, w, h, top, j, k, a, R.less(w, p, l, y), m, R.and_r(shut_row(top, 1n+p, j, k, a), shut_all(p, top, j, k, a), c), A.dec_eq(w, p))

def small(+w: Nat, +h: Nat, +j: Job, +k: Nat, +a: Nat, +p: Yes(Nat.is_lt(0n, Nat.mul(w, h))), c: Clean(j, k, a), o: Yes(Nat.is_le(a, Nat.mul(w, h))) | Yes(Nat.is_lt(Nat.mul(w, h), a))) -> Yes(shut(j, k, a, w, h)):
  match o:
    case Inl{x}:
      or_l(Nat.is_le(a, Nat.mul(w, h)), Bool.or(Bool.not(room(j, k, w, h)), scan(spots(j, w, h), k, j, w, h, Nil{})), x)
    case Inr{+x}:
      +z = {A.lt_le(Nat.mul(w, h), a, x) : Yes(Nat.is_le(Nat.mul(w, h), a))}
      grid_at(a, w, h, a, j, k, a, A.le_trans(w, Nat.mul(w, h), a, A.factor_le_l(w, h, p), z), A.le_trans(h, Nat.mul(w, h), a, A.factor_le_r(w, h, p), z), c, A.dec_eq(w, a))

def need(power: Bool, +ns: +List<R.Sq>, +os: +List<R.Sq>, +v: Cell, o: Yes(Bool.or(Bool.not(power), held(ns, v)))) -> Yes(Nat.is_le(R.bit(power), R.area(R.join(ns, os)))):
  match power:
    case True{}:
      held_area(R.join(ns, os), v, held_l(ns, os, v, o))
    case False{}:
      A.zero_le(R.area(R.join(ns, os)))

def tap_in(power: Bool, +ns: +List<R.Sq>, +os: +List<R.Sq>, +v: Cell, +w: Nat, +h: Nat, +l: Yes(R.inside(R.join(ns, os), w, h)), o: Yes(Bool.or(Bool.not(power), held(ns, v)))) ->
    Yes(Bool.or(Bool.not(power), has(cells(w, h), v))):
  match power:
    case True{}:
      held_in(R.join(ns, os), v, w, h, l, held_l(ns, os, v, o))
    case False{}:
      {==}

# THE LIMIT. gs: the lower left tiles of the machines; ns: the power nodes; os: the
# blocks that carry items; v: a tile of a node, if the machines need power (tap).
# The kernel has gone through all boxes of less than a tiles (c).
law limit:
  for j: Job
  for +n: Nat
  for +a: Nat
  for c: Clean(j, 1n+n, a)
  for +gs: +List<Cell>
  for +ns: +List<R.Sq>
  for +os: +List<R.Sq>
  for +v: Cell
  for +w: Nat
  for +h: Nat
  for +ap: Yes(R.apart(R.join(squares(gs, side(j)), R.join(ns, os))))
  for +ins: Yes(R.inside(R.join(squares(gs, side(j)), R.join(ns, os)), w, h))
  for +hn: Yes(Nat.is_le(1n+n, len(gs)))
  for +tap: Yes(Bool.or(Bool.not(powered(j)), held(ns, v)))
  for +ca: Carries(j, gs, os, w, h)
  Yes(Nat.is_le(a, Nat.mul(w, h)))

def limit(j, n, a, c, gs, ns, os, v, w, h, ap, ins, hn, tap, ca):
  match j:
    case Job{+q, +power, +ports, +deep}:
      +k = {1n+n : Nat}
      +s = {1n+q : Nat}
      +j = {Job{q, power, ports, deep} : Job}
      +sp = {cells(Nat.sub(w, q), Nat.sub(h, q)) : +List<Cell>}
      +ps = {gather(sp, gs, Nil{}) : +List<Cell>}
      +f = {R.room(squares(gs, s), R.join(ns, os), w, h, q, k, R.bit(power), ap, ins, sides(gs, s), (%same_len(gs, s) : Yes(Nat.is_le(k, _)) hn), need(power, ns, os, v, tap)) :
        Yes(R.fits(w, h, q, k, R.bit(power)))}
      +sh = {small(w, h, j, k, a, R.has_sides(w, h, q, n, R.bit(power), f), c, A.le_or_gt(a, Nat.mul(w, h))) : Yes(shut(j, k, a, w, h))}
      +ma = {head_apart(squares(gs, s), R.join(ns, os), ap) : Yes(R.apart(squares(gs, s)))}
      either(Nat.is_le(a, Nat.mul(w, h)), Bool.or(Bool.not(R.fits(w, h, q, k, R.bit(power))), scan(sp, k, j, w, h, Nil{})), Yes(Nat.is_le(a, Nat.mul(w, h))), sh,
        x => x,
        x => Empty.absurd(Yes(Nat.is_le(a, Nat.mul(w, h))),
          not_bad(power, j, ps, gs, v, ns, os, w, h, ap, gather_in(sp, gs, Nil{}, {==}), tap, tap_in(power, ns, os, v, w, h, tail_inside(squares(gs, s), R.join(ns, os), w, h, ins), tap), ca,
            or_no(Bool.not(Nat.is_le(k, len(ps))), bad(j, ps, w, h),
              met(sp, k, j, w, h, Nil{}, gs, ma, {==}, or_no(Bool.not(R.fits(w, h, q, k, R.bit(power))), scan(sp, k, j, w, h, Nil{}), x, twice_not(R.fits(w, h, q, k, R.bit(power)), f))),
              twice_not(Nat.is_le(k, len(ps)), A.le_trans(k, len(gs), len(ps), hn, all_there(gs, sp, q, ma, in_spots(gs, R.join(ns, os), q, w, h, ins))))))))
