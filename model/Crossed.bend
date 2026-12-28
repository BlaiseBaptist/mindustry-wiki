import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Final.bend as F
import ./Game.bend as Game
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T
import ./Yield.bend as Yield

# The lists of blocks of every maker, for every design that works, crossed inlets too.

# ---- The cell of the box that is next to a cell ----

# x, moved into lo .. lo + w.
def cl(x: Nat, lo: Nat, w: Nat) -> Nat:
  match x lo w:
    case x 0n 0n:
      0n
    case 0n 0n 1n+w:
      0n
    case 1n+x 0n 1n+w:
      1n+cl(x, 0n, w)
    case 0n 1n+lo w:
      1n+lo
    case 1n+x 1n+lo w:
      1n+cl(x, lo, w)

def cl_zero(lo: Nat, w: Nat) -> {cl(0n, lo, w) == lo : Nat}:
  match lo w:
    case 0n 0n:
      {==}
    case 0n 1n+w:
      {==}
    case 1n+lo w:
      {==}

def One(-a: Nat, -b: Nat) -> Type:
  {b == a : Nat} | {b == 1n+a : Nat}

def one_up(-a: Nat, -b: Nat, h: One(a, b)) -> One(1n+a, 1n+b):
  match h:
    case Inl{e}:
      Inl{Equal.cong(Nat, Nat, z => 1n+z, b, a, e)}
    case Inr{e}:
      Inr{Equal.cong(Nat, Nat, z => 1n+z, b, 1n+a, e)}

def cl_first(lo: Nat, w: Nat) -> One(cl(0n, lo, w), cl(1n, lo, w)):
  match lo w:
    case 0n 0n:
      Inl{{==}}
    case 0n 1n+w:
      Inr{Equal.cong(Nat, Nat, z => 1n+z, cl(0n, 0n, w), 0n, cl_zero(0n, w))}
    case 1n+lo w:
      Inl{Equal.cong(Nat, Nat, z => 1n+z, cl(0n, lo, w), lo, cl_zero(lo, w))}

def cl_step(x: Nat, lo: Nat, w: Nat) -> One(cl(x, lo, w), cl(1n+x, lo, w)):
  match x lo w:
    case 0n +lo +w:
      cl_first(lo, w)
    case 1n+x 0n 0n:
      Inl{{==}}
    case 1n++x 0n 1n++w:
      one_up(cl(x, 0n, w), cl(1n+x, 0n, w), cl_step(x, 0n, w))
    case 1n++x 1n++lo +w:
      one_up(cl(x, lo, w), cl(1n+x, lo, w), cl_step(x, lo, w))

def cl_low(x: Nat, lo: Nat, w: Nat, +h: M.Yes(Nat.is_le(x, lo))) -> {cl(x, lo, w) == lo : Nat}:
  match x lo w:
    case 0n +lo +w:
      cl_zero(lo, w)
    case 1n+x 0n w:
      Empty.absurd({cl(1n+x, 0n, w) == 0n : Nat}, M.clash(h))
    case 1n++x 1n++lo +w:
      Equal.cong(Nat, Nat, z => 1n+z, cl(x, lo, w), lo, cl_low(x, lo, w, h))

def cl_high(x: Nat, lo: Nat, w: Nat, +h: M.Yes(Nat.is_le(Nat.add(lo, w), x))) -> {cl(x, lo, w) == Nat.add(lo, w) : Nat}:
  match x lo w:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n+w:
      Empty.absurd({0n == 1n+w : Nat}, M.clash(h))
    case 0n 1n+lo w:
      Empty.absurd({1n+lo == 1n+Nat.add(lo, w) : Nat}, M.clash(h))
    case 1n+x 0n 0n:
      {==}
    case 1n++x 0n 1n++w:
      Equal.cong(Nat, Nat, z => 1n+z, cl(x, 0n, w), w, cl_high(x, 0n, w, h))
    case 1n++x 1n++lo +w:
      Equal.cong(Nat, Nat, z => 1n+z, cl(x, lo, w), Nat.add(lo, w), cl_high(x, lo, w, h))

def cl_in(x: Nat, lo: Nat, w: Nat, +h: M.Yes(Nat.is_le(lo, x)), +g: M.Yes(Nat.is_le(x, Nat.add(lo, w)))) -> {cl(x, lo, w) == x : Nat}:
  match x lo w:
    case 0n 0n +w:
      cl_zero(0n, w)
    case 0n 1n+lo w:
      Empty.absurd({1n+lo == 0n : Nat}, M.clash(h))
    case 1n+x 0n 0n:
      Empty.absurd({0n == 1n+x : Nat}, M.clash(g))
    case 1n++x 0n 1n++w:
      Equal.cong(Nat, Nat, z => 1n+z, cl(x, 0n, w), x, cl_in(x, 0n, w, A.zero_le(x), g))
    case 1n++x 1n++lo +w:
      Equal.cong(Nat, Nat, z => 1n+z, cl(x, lo, w), x, cl_in(x, lo, w, h, g))

# The columns l .. r - 1 of the print, on the site.
def ax(+l: Nat, +r: Nat, x: Nat) -> Nat:
  cl(x, 4n+l, Nat.sub(A.pred(r), l))

def ax_top(+l: Nat, +r: Nat, +h: M.Yes(Nat.is_le(l, A.pred(r)))) -> {Nat.add(4n+l, Nat.sub(A.pred(r), l)) == 4n+A.pred(r) : Nat}:
  Equal.cong(Nat, Nat, z => 4n+z, Nat.add(l, Nat.sub(A.pred(r), l)), A.pred(r), A.add_sub_of_le(l, A.pred(r), h))

def pred_ge(+x: Nat, r: Nat, +h: M.Yes(Nat.is_lt(x, r))) -> M.Yes(Nat.is_le(x, A.pred(r))):
  match r:
    case 0n:
      Empty.absurd(M.Yes(Nat.is_le(x, 0n)), A.not_lt_zero(x, h))
    case 1n++r:
      PF.lt_succ_e(x, r, h)

def pred_le(+x: Nat, r: Nat, +h: M.Yes(Nat.is_le(r, 1n+x))) -> M.Yes(Nat.is_le(A.pred(r), x)):
  match r:
    case 0n:
      A.zero_le(x)
    case 1n+r:
      h

def ax_in(+l: Nat, +r: Nat, +x: Nat, +a: M.Yes(Nat.is_le(l, x)), +b: M.Yes(Nat.is_lt(x, r))) -> {ax(l, r, 4n+x) == 4n+x : Nat}:
  cl_in(4n+x, 4n+l, Nat.sub(A.pred(r), l), a, (%Equal.sym(Nat, Nat.add(4n+l, Nat.sub(A.pred(r), l)), 4n+A.pred(r), ax_top(l, r, A.le_trans(l, x, A.pred(r), a, pred_ge(x, r, b)))) : M.Yes(Nat.is_le(4n+x, _))
    pred_ge(x, r, b)))

# m more than the last column.
def ax_past(+l: Nat, +r: Nat, +x: Nat, +m: Nat, +a: M.Yes(Nat.is_le(l, x)), +b: M.Yes(Nat.is_lt(x, r)), +c: M.Yes(Nat.is_le(r, 1n+x))) -> {ax(l, r, Nat.add(m, 4n+x)) == 4n+x : Nat}:
  +pr = {A.le_antisym(A.pred(r), x, pred_le(x, r, c), pred_ge(x, r, b)) : {A.pred(r) == x : Nat}}
  +tp = {Equal.trans(Nat, Nat.add(4n+l, Nat.sub(A.pred(r), l)), 4n+A.pred(r), 4n+x, ax_top(l, r, A.le_trans(l, x, A.pred(r), a, pred_ge(x, r, b))), Equal.cong(Nat, Nat, z => 4n+z, A.pred(r), x, pr)) : {Nat.add(4n+l, Nat.sub(A.pred(r), l)) == 4n+x : Nat}}
  Equal.trans(Nat, ax(l, r, Nat.add(m, 4n+x)), Nat.add(4n+l, Nat.sub(A.pred(r), l)), 4n+x, cl_high(Nat.add(m, 4n+x), 4n+l, Nat.sub(A.pred(r), l), (%Equal.sym(Nat, Nat.add(4n+l, Nat.sub(A.pred(r), l)), 4n+x, tp) : M.Yes(Nat.is_le(_, Nat.add(m, 4n+x)))
    A.le_add_l(m, 4n+x))), tp)

def ax_low(+l: Nat, +r: Nat, +x: Nat, +y: Nat, +a: M.Yes(Nat.is_le(l, x)), +c: M.Yes(Nat.is_le(x, l)), +h: M.Yes(Nat.is_le(y, 4n+x))) -> {ax(l, r, y) == 4n+x : Nat}:
  Equal.trans(Nat, ax(l, r, y), 4n+l, 4n+x, cl_low(y, 4n+l, Nat.sub(A.pred(r), l), A.le_trans(y, 4n+x, 4n+l, h, c)), Equal.cong(Nat, Nat, z => 4n+z, l, x, A.le_antisym(l, x, a, c)))

def home(b: B.Bounds, l: Game.Link) -> Game.Link:
  match b l:
    case B.Bounds{+l, +bo, +r, +t} Game.Link{+u, +v}:
      Game.Link{ax(l, r, u), ax(bo, t, v)}

def link_two(-a: Nat, -b: Nat, -c: Nat, -d: Nat, e: {a == c : Nat}, f: {b == d : Nat}) -> {Game.Link{a, b} == Game.Link{c, d} : Game.Link}:
  %e : {Game.Link{a, b} == Game.Link{_, d} : Game.Link}
  %f : {Game.Link{a, b} == Game.Link{a, _} : Game.Link}
  {==}

# Every spot in front of a port has the port's cell as its nearest in the box.
def home_spot(b: B.Bounds, s: Game.Rot, +g: C.Gap, +x: Nat, +y: Nat, +o: M.Yes(B.looks_out(b, x, y, s)), +h: M.Yes(C.in_box(b, C.port_cell(x, y)))) -> {home(b, C.spot_out(x, y, s, g)) == C.port_cell(x, y) : Game.Link}:
  match b s:
    case B.Bounds{+l, +bo, +r, +t} Game.East{}:
      link_two(ax(l, r, Nat.add(C.gap(g), 4n+x)), ax(bo, t, 4n+y), 4n+x, 4n+y, ax_past(l, r, x, C.gap(g), M.left(Nat.is_le(4n+l, 4n+x), Nat.is_lt(4n+x, 4n+r), M.left(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), M.right(Nat.is_le(4n+l, 4n+x), Nat.is_lt(4n+x, 4n+r), M.left(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o), ax_in(bo, t, y, M.left(Nat.is_le(4n+bo, 4n+y), Nat.is_lt(4n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), M.right(Nat.is_le(4n+bo, 4n+y), Nat.is_lt(4n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h))))
    case B.Bounds{+l, +bo, +r, +t} Game.North{}:
      link_two(ax(l, r, 4n+x), ax(bo, t, Nat.add(C.gap(g), 4n+y)), 4n+x, 4n+y, ax_in(l, r, x, M.left(Nat.is_le(4n+l, 4n+x), Nat.is_lt(4n+x, 4n+r), M.left(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), M.right(Nat.is_le(4n+l, 4n+x), Nat.is_lt(4n+x, 4n+r), M.left(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h))), ax_past(bo, t, y, C.gap(g), M.left(Nat.is_le(4n+bo, 4n+y), Nat.is_lt(4n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), M.right(Nat.is_le(4n+bo, 4n+y), Nat.is_lt(4n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{}:
      link_two(ax(l, r, Nat.sub(4n+x, C.gap(g))), ax(bo, t, 4n+y), 4n+x, 4n+y, ax_low(l, r, x, Nat.sub(4n+x, C.gap(g)), M.left(Nat.is_le(4n+l, 4n+x), Nat.is_lt(4n+x, 4n+r), M.left(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o, Pl.sub_le(4n+x, C.gap(g))), ax_in(bo, t, y, M.left(Nat.is_le(4n+bo, 4n+y), Nat.is_lt(4n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), M.right(Nat.is_le(4n+bo, 4n+y), Nat.is_lt(4n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h))))
    case B.Bounds{+l, +bo, +r, +t} Game.South{}:
      link_two(ax(l, r, 4n+x), ax(bo, t, Nat.sub(4n+y, C.gap(g))), 4n+x, 4n+y, ax_in(l, r, x, M.left(Nat.is_le(4n+l, 4n+x), Nat.is_lt(4n+x, 4n+r), M.left(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), M.right(Nat.is_le(4n+l, 4n+x), Nat.is_lt(4n+x, 4n+r), M.left(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h))), ax_low(bo, t, y, Nat.sub(4n+y, C.gap(g)), M.left(Nat.is_le(4n+bo, 4n+y), Nat.is_lt(4n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o, Pl.sub_le(4n+y, C.gap(g))))

def Near(-a: Game.Link, -b: Game.Link) -> Type:
  {b == a : Game.Link} | (&o:Game.Rot -> {b == C.step_link(a, o) : Game.Link})

def near_hi_x(-a: Nat, -b: Nat, -y: Nat, h: One(a, b)) -> Near(Game.Link{a, y}, Game.Link{b, y}):
  match h:
    case Inl{e}:
      Inl{link_two(b, y, a, y, e, {==})}
    case Inr{e}:
      Inr{(Game.East{}, link_two(b, y, 1n+a, y, e, {==}))}

def near_hi_y(-a: Nat, -b: Nat, -x: Nat, h: One(a, b)) -> Near(Game.Link{x, a}, Game.Link{x, b}):
  match h:
    case Inl{e}:
      Inl{link_two(x, b, x, a, {==}, e)}
    case Inr{e}:
      Inr{(Game.North{}, link_two(x, b, x, 1n+a, {==}, e))}

def near_lo_x(-a: Nat, -b: Nat, -y: Nat, h: One(b, a)) -> Near(Game.Link{a, y}, Game.Link{b, y}):
  match h:
    case Inl{e}:
      Inl{link_two(b, y, a, y, Equal.sym(Nat, a, b, e), {==})}
    case Inr{e}:
      Inr{(Game.West{}, link_two(b, y, A.pred(a), y, Equal.sym(Nat, A.pred(a), b, Equal.cong(Nat, Nat, z => A.pred(z), a, 1n+b, e)), {==}))}

def near_lo_y(-a: Nat, -b: Nat, -x: Nat, h: One(b, a)) -> Near(Game.Link{x, a}, Game.Link{x, b}):
  match h:
    case Inl{e}:
      Inl{link_two(x, b, x, a, {==}, Equal.sym(Nat, a, b, e))}
    case Inr{e}:
      Inr{(Game.South{}, link_two(x, b, x, A.pred(a), {==}, Equal.sym(Nat, A.pred(a), b, Equal.cong(Nat, Nat, z => A.pred(z), a, 1n+b, e))))}

def ax_back(+l: Nat, +r: Nat, u: Nat) -> One(ax(l, r, A.pred(u)), ax(l, r, u)):
  match u:
    case 0n:
      Inl{{==}}
    case 1n++u:
      cl_step(u, 4n+l, Nat.sub(A.pred(r), l))

# A step moves the nearest cell by at most one.
def home_step(b: B.Bounds, l: Game.Link, o: Game.Rot) -> Near(home(b, l), home(b, C.step_link(l, o))):
  match b l o:
    case B.Bounds{+l, +bo, +r, +t} Game.Link{+u, +v} Game.East{}:
      near_hi_x(ax(l, r, u), ax(l, r, 1n+u), ax(bo, t, v), cl_step(u, 4n+l, Nat.sub(A.pred(r), l)))
    case B.Bounds{+l, +bo, +r, +t} Game.Link{+u, +v} Game.North{}:
      near_hi_y(ax(bo, t, v), ax(bo, t, 1n+v), ax(l, r, u), cl_step(v, 4n+bo, Nat.sub(A.pred(t), bo)))
    case B.Bounds{+l, +bo, +r, +t} Game.Link{+u, +v} Game.West{}:
      near_lo_x(ax(l, r, u), ax(l, r, A.pred(u)), ax(bo, t, v), ax_back(l, r, u))
    case B.Bounds{+l, +bo, +r, +t} Game.Link{+u, +v} Game.South{}:
      near_lo_y(ax(bo, t, v), ax(bo, t, A.pred(v)), ax(l, r, u), ax_back(bo, t, v))

# ---- One more step, for crossed inlets ----
# A phase conveyor on an inlet for more than 11/s whose own link points at the phase conveyor outside
# (Chain's `crossed`) has nothing from it: each refuses the other's link. The outside one, without a
# link, hands to the sides: to what stands outside the port beside it, and so to that port's block.
# For the lists this is a step from the crossed inlet's block (or from the phase conveyor outside,
# if the item came over a link) to a block that covers the cell of that inlet or one beside it.

def beside(+t: B.Tile, +c: Game.Link) -> Bool:
  C.over_link(t, c) || (C.over_link(t, C.step_link(c, Game.East{})) || (C.over_link(t, C.step_link(c, Game.North{})) || (C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{})))))

def is_here(m: Maybe<&2, B.Spot>, +k: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{B.Spot{i, t}}:
      Nat.is_eq(i, k)

# Block i is the one on the crossed inlet at x, y, or the phase conveyor outside it; q is beside.
def leap_at(+x: Nat, +y: Nat, +s: Game.Rot, +rate: Rate.Rate, +ts: +List<B.Tile>, +i: Nat, +q: B.Tile) -> Bool:
  C.crossed_at(C.find_at(ts, C.port_cell(x, y), 0n), x, y, s, rate) && ((is_here(C.find_at(ts, C.port_cell(x, y), 0n), i) || is_here(C.find_at(ts, C.spot_out(x, y, s, C.G2{}), 0n), i)) && beside(q, C.port_cell(x, y)))

def leap_in(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +i: Nat, +q: B.Tile) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{P.Inlet{+x, +y, +s, it, +rate}, r}:
      leap_at(x, y, s, rate, ts, i, q) || leap_in(r, ts, i, q)

def leaps(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +i: Nat, q: Maybe<&2, B.Tile>) -> Bool:
  match q:
    case None{}:
      False{}
    case Some{+q}:
      leap_in(ins, ts, i, q)

def meets2(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +j: Nat) -> Bool:
  C.joined_at(List.get(&2, B.Tile, ts, i), List.get(&2, B.Tile, ts, j), ts, item, i, j) || leaps(ins, ts, i, List.get(&2, B.Tile, ts, j))

def hands2(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +i: Nat, +j: Nat) -> Bool:
  meets2(ins, ts, item, i, j) && C.suits(C.letter(i, n, ts), C.letter(j, n, ts))

def hands_on2(on: Bool, +ins: +List<P.Inlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +i: Nat, +j: Nat) -> Bool:
  match on:
    case True{}:
      hands2(ins, ts, n, item, i, j)
    case False{}:
      hands2(ins, ts, n, item, j, i)

# A crossed inlet has q beside it.
def crossed_by(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +q: B.Tile) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{P.Inlet{+x, +y, +s, it, +rate}, r}:
      (C.crossed_at(C.find_at(ts, C.port_cell(x, y), 0n), x, y, s, rate) && beside(q, C.port_cell(x, y))) || crossed_by(r, ts, q)

def crossed_near(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, q: Maybe<&2, B.Tile>) -> Bool:
  match q:
    case None{}:
      False{}
    case Some{+q}:
      crossed_by(ins, ts, q)

# Block k stands on an outlet.
def outlet_on(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +k: Nat) -> Bool:
  match outs:
    case Nil{}:
      False{}
    case Con{P.Outlet{+x, +y, s}, r}:
      is_here(C.find_at(ts, C.port_cell(x, y), 0n), k) || outlet_on(r, ts, k)

# Coal and sand end on an inlet for them. Silicon ends on an outlet that gets it from block k, or,
# past a crossed inlet beside it, from outside.
def port2(on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +item: M.Item, +k: Nat) -> Bool:
  match on:
    case True{}:
      C.out_block_at(outs, ts, k) || (outlet_on(outs, ts, k) && crossed_near(ins, ts, List.get(&2, B.Tile, ts, k)))
    case False{}:
      C.in_block_at(ins, ts, item, k)

# ---- Lists with that step ----

# No repeats; each hands on to the next (on: the way the item goes; else the next to it); the last is
# a mover on a port.
def good2(ks: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{+a, r}:
      match r:
        case Nil{}:
          port2(on, ins, outs, ts, item, a) && C.is_mover(C.letter(a, n, ts))
        case Con{+b, +s}:
          (hands_on2(on, ins, ts, n, item, a, b) && C.alive(C.letter(a, n, ts))) && (Bool.not(C.among(b <> s, a)) && good2(b <> s, on, ins, outs, ts, n, item))

def Good2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: Nat) -> Type:
  &ks:+List<Nat> -> M.Yes(good2(a <> ks, on, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))

def good_from2(ks: +List<Nat>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: Nat, +h: M.Yes(good2(ks, on, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item)), +m: M.Yes(C.among(ks, a))) -> Good2(tiles, ins, outs, on, item, a):
  match ks:
    case Nil{}:
      Empty.absurd(Good2(tiles, ins, outs, on, item, a), M.clash(h))
    case Con{+b, r}:
      match r:
        case Nil{}:
          (Nil{}, (%C.nat_true(b, a, PF.or_false(Nat.is_eq(b, a), m)) : M.Yes(good2(_ <> Nil{}, on, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))
            h))
        case Con{+c, +s}:
          +x = hands_on2(on, ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, b, c) && C.alive(C.letter(b, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))
          +y = Bool.not(C.among(c <> s, b)) && good2(c <> s, on, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item)
          C.or_do(Nat.is_eq(b, a), C.among(c <> s, a), Good2(tiles, ins, outs, on, item, a), m, +e => (c <> s, (%C.nat_true(b, a, e) : M.Yes(good2(_ <> (c <> s), on, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))
            h)), +e => good_from2(c <> s, tiles, ins, outs, on, item, a, M.right(Bool.not(C.among(c <> s, b)), good2(c <> s, on, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item), M.right(x, y, h)), e))

def good_new2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: Nat, +b: Nat, +ks: +List<Nat>, seen: Bool, +e: {C.among(b <> ks, a) == seen : Bool}, +p: M.Yes(hands_on2(on, ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, a, b)), +l: M.Yes(C.alive(C.letter(a, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))), +h: M.Yes(good2(b <> ks, on, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))) -> Good2(tiles, ins, outs, on, item, a):
  match seen:
    case True{}:
      good_from2(b <> ks, tiles, ins, outs, on, item, a, h, e)
    case False{}:
      (b <> ks, M.joined(hands_on2(on, ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, a, b) && C.alive(C.letter(a, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))), Bool.not(C.among(b <> ks, a)) && good2(b <> ks, on, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item), M.joined(hands_on2(on, ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, a, b), C.alive(C.letter(a, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))), p, l),
        M.joined(Bool.not(C.among(b <> ks, a)), good2(b <> ks, on, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item), (%Equal.sym(Bool, C.among(b <> ks, a), False{}, e) : M.Yes(Bool.not(_))
          {==}), h)))

def good_cons2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +a: Nat, +b: Nat, +p: M.Yes(hands_on2(on, ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, a, b)), +l: M.Yes(C.alive(C.letter(a, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))), f: Good2(tiles, ins, outs, on, item, b)) -> Good2(tiles, ins, outs, on, item, a):
  (+ks, h) = f
  good_new2(tiles, ins, outs, on, item, a, b, ks, C.among(b <> ks, a), {==}, p, l, h)

def good_apart2(ks: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +h: M.Yes(good2(ks, on, ins, outs, ts, n, item))) -> M.Yes(C.apart_all(ks)):
  match ks:
    case Nil{}:
      {==}
    case Con{+a, r}:
      match r:
        case Nil{}:
          {==}
        case Con{+b, +s}:
          +x = hands_on2(on, ins, ts, n, item, a, b) && C.alive(C.letter(a, n, ts))
          +y = {M.right(x, Bool.not(C.among(b <> s, a)) && good2(b <> s, on, ins, outs, ts, n, item), h) : M.Yes(Bool.not(C.among(b <> s, a)) && good2(b <> s, on, ins, outs, ts, n, item))}
          M.joined(Bool.not(C.among(b <> s, a)), C.apart_all(b <> s), M.left(Bool.not(C.among(b <> s, a)), good2(b <> s, on, ins, outs, ts, n, item), y), good_apart2(b <> s, on, ins, outs, ts, n, item, M.right(Bool.not(C.among(b <> s, a)), good2(b <> s, on, ins, outs, ts, n, item), y)))

# A good list has at most as many movers as the print.
def good_tally2(+ks: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +h: M.Yes(good2(ks, on, ins, outs, ts, n, item))) -> M.Yes(Nat.is_le(C.tally(ks, n, ts), C.movers_to(n, n, ts))):
  %Equal.sym(Nat, C.tally(ks, n, ts), C.below(ks, n, n, ts), C.tally_below(ks, n, ts)) : M.Yes(Nat.is_le(_, C.movers_to(n, n, ts)))
  C.below_all(n, ks, n, ts, good_apart2(ks, on, ins, outs, ts, n, item, h))

def good_head2(+b: Nat, s: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +h: M.Yes(good2(b <> s, on, ins, outs, ts, n, item))) -> M.Yes(C.alive(C.letter(b, n, ts))):
  match s:
    case Nil{}:
      C.mover_alive(C.letter(b, n, ts), M.right(port2(on, ins, outs, ts, item, b), C.is_mover(C.letter(b, n, ts)), h))
    case Con{+c, +r}:
      M.right(hands_on2(on, ins, ts, n, item, b, c), C.alive(C.letter(b, n, ts)), M.left(hands_on2(on, ins, ts, n, item, b, c) && C.alive(C.letter(b, n, ts)), Bool.not(C.among(c <> r, b)) && good2(c <> r, on, ins, outs, ts, n, item), h))

def on_mover2(on: Bool, +ins: +List<P.Inlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +a: Nat, +b: Nat, +h: M.Yes(hands_on2(on, ins, ts, n, item, a, b)), +la: M.Yes(C.alive(C.letter(a, n, ts))), +lb: M.Yes(C.alive(C.letter(b, n, ts)))) -> M.Yes(C.is_mover(C.letter(a, n, ts)) || C.is_mover(C.letter(b, n, ts))):
  match on:
    case True{}:
      C.suits_mover(C.letter(a, n, ts), C.letter(b, n, ts), M.right(meets2(ins, ts, item, a, b), C.suits(C.letter(a, n, ts), C.letter(b, n, ts)), h), lb)
    case False{}:
      C.swap_or(C.is_mover(C.letter(b, n, ts)), C.is_mover(C.letter(a, n, ts)), C.suits_mover(C.letter(b, n, ts), C.letter(a, n, ts), M.right(meets2(ins, ts, item, b, a), C.suits(C.letter(b, n, ts), C.letter(a, n, ts)), h), la))

def good_wordy2(ks: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +h: M.Yes(good2(ks, on, ins, outs, ts, n, item))) -> M.Yes(C.wordy(C.word(ks, n, ts))):
  match ks:
    case Nil{}:
      h
    case Con{+a, r}:
      match r:
        case Nil{}:
          M.right(port2(on, ins, outs, ts, item, a), C.is_mover(C.letter(a, n, ts)), h)
        case Con{+b, +s}:
          +g = good2(b <> s, on, ins, outs, ts, n, item)
          +x = hands_on2(on, ins, ts, n, item, a, b) && C.alive(C.letter(a, n, ts))
          +hx = {M.left(x, Bool.not(C.among(b <> s, a)) && g, h) : M.Yes(x)}
          +hg = {M.right(Bool.not(C.among(b <> s, a)), g, M.right(x, Bool.not(C.among(b <> s, a)) && g, h)) : M.Yes(g)}
          +la = {M.right(hands_on2(on, ins, ts, n, item, a, b), C.alive(C.letter(a, n, ts)), hx) : M.Yes(C.alive(C.letter(a, n, ts)))}
          M.joined(C.alive(C.letter(a, n, ts)) && (C.is_mover(C.letter(a, n, ts)) || C.is_mover(C.letter(b, n, ts))), C.wordy(C.word(b <> s, n, ts)), M.joined(C.alive(C.letter(a, n, ts)), C.is_mover(C.letter(a, n, ts)) || C.is_mover(C.letter(b, n, ts)), la,
            on_mover2(on, ins, ts, n, item, a, b, M.left(hands_on2(on, ins, ts, n, item, a, b), C.alive(C.letter(a, n, ts)), hx), la, good_head2(b, s, on, ins, outs, ts, n, item, hg))), good_wordy2(b <> s, on, ins, outs, ts, n, item, hg))

# A list of a print with at most three movers has one of the thirteen shapes.
def good_shaped2(+i: Nat, +ks: +List<Nat>, +on: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +h: M.Yes(good2(i <> ks, on, ins, outs, ts, n, item)), +ov: {C.letter(i, n, ts) == C.Oven{} : C.Letter}, +few: M.Yes(Nat.is_le(C.movers_to(n, n, ts), 3n))) -> M.Yes(C.one_of(C.word(ks, n, ts), C.shapes())):
  C.shaped(C.word(ks, n, ts), (%ov : M.Yes(C.wordy(_ <> C.word(ks, n, ts)))
    good_wordy2(i <> ks, on, ins, outs, ts, n, item, h)), (%Equal.sym(Nat, C.moving(C.word(ks, n, ts)), C.tally(ks, n, ts), C.moving_word(ks, n, ts)) : M.Yes(Nat.is_le(_, 3n))
      (%ov : M.Yes(Nat.is_le(Nat.add(M.ones(C.is_mover(_)), C.tally(ks, n, ts)), 3n))
        A.le_trans(C.tally(i <> ks, n, ts), C.movers_to(n, n, ts), 3n, good_tally2(i <> ks, on, ins, outs, ts, n, item, h), few))))

# ---- The cells of what stands outside ----

def corner(t: B.Tile) -> Game.Link:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      Game.Link{x, y}

# The cell of the box next to a tile.
def nook(+tiles: +List<B.Tile>, +t: B.Tile) -> Game.Link:
  home(B.bounds(tiles), corner(t))

def corner_out(l: Game.Link, -b: B.Block, -r: Game.Rot, -to: Maybe<&2, Game.Link>) -> {corner(B.outside(b, l, r, to)) == l : Game.Link}:
  match l:
    case Game.Link{x, y}:
      {==}

def over_one(a: Game.Link, l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +one: {B.size(b) == 1n : Nat}, +h: M.Yes(C.over_link(B.outside(b, a, r, to), l))) -> {a == l : Game.Link}:
  match a l:
    case Game.Link{+x, +y} Game.Link{+u, +v}:
      +g = {(%one : M.Yes(M.inside(u, x, _) && M.inside(v, y, _))
        h) : M.Yes(M.inside(u, x, 1n) && M.inside(v, y, 1n))}
      link_two(x, y, u, v, C.nat_true(x, u, C.one_cell(u, x, M.left(M.inside(u, x, 1n), M.inside(v, y, 1n), g))), C.nat_true(y, v, C.one_cell(v, y, M.right(M.inside(u, x, 1n), M.inside(v, y, 1n), g))))

# A block of one cell at a spot in front of a port.
def Posted(+tiles: +List<B.Tile>, -t: B.Tile) -> Type:
  &x:Nat -> (&y:Nat -> (&s:Game.Rot -> (&g:C.Gap -> (&b:B.Block -> (&r:Game.Rot -> (&to:Maybe<&2, Game.Link> -> ({B.outside(b, C.spot_out(x, y, s, g), r, to) == t : B.Tile} & ({B.size(b) == 1n : Nat} & {nook(tiles, t) == C.port_cell(x, y) : Game.Link}))))))))

def stand_box(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +x: Nat, +y: Nat, -s: Game.Rot, h: C.Stand(tiles, ins, outs, x, y, s)) -> M.Yes(C.in_box(B.bounds(tiles), C.port_cell(x, y))):
  (+i, h1) = h
  (+u, h2) = h1
  (+eu, h3) = h2
  (eg, h4) = h3
  (+c, h5) = h4
  C.boxed(tiles, i, u, C.port_cell(x, y), eu, c)

def nook_at(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +s: Game.Rot, +lo: M.Yes(B.looks_out(B.bounds(tiles), x, y, s)), +bx: M.Yes(C.in_box(B.bounds(tiles), C.port_cell(x, y))), +g: C.Gap, -b: B.Block, -r: Game.Rot, -to: Maybe<&2, Game.Link>, +t: B.Tile, +e: {B.outside(b, C.spot_out(x, y, s, g), r, to) == t : B.Tile}) -> {nook(tiles, t) == C.port_cell(x, y) : Game.Link}:
  %e : {nook(tiles, _) == C.port_cell(x, y) : Game.Link}
  %Equal.sym(Game.Link, corner(B.outside(b, C.spot_out(x, y, s, g), r, to)), C.spot_out(x, y, s, g), corner_out(C.spot_out(x, y, s, g), b, r, to)) : {home(B.bounds(tiles), _) == C.port_cell(x, y) : Game.Link}
  home_spot(B.bounds(tiles), s, g, x, y, lo, bx)

def in_looks(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +e: C.InAt(ins, n, p)) -> M.Yes(B.looks_out(B.bounds(tiles), C.in_x(p), C.in_y(p), C.in_side(p))):
  C.looks(tiles, ins, outs, C.in_x(p), C.in_y(p), C.in_side(p), C.stand_in(tiles, ins, outs, w, n, p, e))

def in_boxed(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +e: C.InAt(ins, n, p)) -> M.Yes(C.in_box(B.bounds(tiles), C.port_cell(C.in_x(p), C.in_y(p)))):
  stand_box(tiles, ins, outs, C.in_x(p), C.in_y(p), C.in_side(p), C.stand_in(tiles, ins, outs, w, n, p, e))

def nook_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +g: C.Gap, -b: B.Block, -r: Game.Rot, -to: Maybe<&2, Game.Link>, +t: B.Tile, +e: {B.outside(b, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), g), r, to) == t : B.Tile}) -> {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}:
  nook_at(tiles, C.in_x(p), C.in_y(p), C.in_side(p), in_looks(tiles, ins, outs, w, n, p, ep), in_boxed(tiles, ins, outs, w, n, p, ep), g, b, r, to, t, e)

def nook_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +o: P.Outlet, +eo: C.OutAt(outs, n, o), +g: C.Gap, -b: B.Block, -r: Game.Rot, -to: Maybe<&2, Game.Link>, +t: B.Tile, +e: {B.outside(b, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), r, to) == t : B.Tile}) -> {nook(tiles, t) == C.port_cell(C.out_x(o), C.out_y(o)) : Game.Link}:
  nook_at(tiles, C.out_x(o), C.out_y(o), C.out_side(o), C.looks(tiles, ins, outs, C.out_x(o), C.out_y(o), C.out_side(o), C.stand_out(tiles, ins, outs, w, n, o, eo)), stand_box(tiles, ins, outs, C.out_x(o), C.out_y(o), C.out_side(o), C.stand_out(tiles, ins, outs, w, n, o, eo)), g, b, r, to, t, e)

def post_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +g: C.Gap, +b: B.Block, +one: {B.size(b) == 1n : Nat}, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +t: B.Tile, +e: {B.outside(b, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), g), r, to) == t : B.Tile}) -> Posted(tiles, t):
  (C.in_x(p), (C.in_y(p), (C.in_side(p), (g, (b, (r, (to, (e, (one, nook_in(tiles, ins, outs, w, n, p, ep, g, b, r, to, t, e))))))))))

def post_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +o: P.Outlet, +eo: C.OutAt(outs, n, o), +g: C.Gap, +b: B.Block, +one: {B.size(b) == 1n : Nat}, +t: B.Tile, +e: {B.outside(b, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}) == t : B.Tile}) -> Posted(tiles, t):
  (C.out_x(o), (C.out_y(o), (C.out_side(o), (g, (b, (C.out_side(o), (None{}, (e, (one, nook_out(tiles, ins, outs, w, n, o, eo, g, b, C.out_side(o), None{}, t, e))))))))))

# If a posted block covers a cell, that cell is its corner.
def posted_over(+tiles: +List<B.Tile>, +t: B.Tile, +l: Game.Link, h: Posted(tiles, t), +o: M.Yes(C.over_link(t, l))) -> {corner(t) == l : Game.Link}:
  (+x, h1) = h
  (+y, h2) = h1
  (+s, h3) = h2
  (+g, h4) = h3
  (+b, h5) = h4
  (+r, h6) = h5
  (+to, h7) = h6
  (+e, h8) = h7
  (+one, nk) = h8
  %e : {corner(_) == l : Game.Link}
  Equal.trans(Game.Link, corner(B.outside(b, C.spot_out(x, y, s, g), r, to)), C.spot_out(x, y, s, g), l, corner_out(C.spot_out(x, y, s, g), b, r, to), over_one(C.spot_out(x, y, s, g), l, b, r, to, one, (%Equal.sym(B.Tile, B.outside(b, C.spot_out(x, y, s, g), r, to), t, e) : M.Yes(C.over_link(_, l))
    o)))

# ---- What a block of the site is ----

def Dead(+outs: +List<P.Outlet>, +ts: +List<B.Tile>, -t: B.Tile) -> Type:
  C.BeltOut(outs, ts, t) | C.Voided(outs, t)

def Rest(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, -q: B.Tile) -> Type:
  (M.Yes(Nat.is_lt(j, C.low(tiles, ins, outs))) & C.ExtraOf(ins, B.shift(tiles), q)) | (Dead(outs, C.ground(tiles, ins, outs), q) | (M.Yes(Nat.is_le(C.low(tiles, ins, outs), j)) & C.Supply(ins, B.shift(tiles), C.ground(tiles, ins, outs), C.low(tiles, ins, outs), q)))

def Sort(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, -q: B.Tile) -> Type:
  C.At(B.shift(tiles), j, q) | (M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)) & Rest(tiles, ins, outs, j, q))

def kind_drain(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +q: B.Tile, +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), x: C.Drained(outs, C.sinks(tiles, outs), q)) -> Sort(tiles, ins, outs, j, q):
  (n, a) = x
  (+o, b) = a
  (e, c) = b
  (h, d) = c
  (+v, i) = d
  +us = B.shift(tiles)
  +bs = B.backs(C.back_leads(tiles, ins))
  +vs = C.sinks(tiles, outs)
  +k = Nat.add(B.tlen(us), Nat.add(B.tlen(C.extras(tiles, ins)), Nat.add(B.tlen(C.drawn_out(tiles, outs)), Nat.add(B.tlen(bs), v))))
  Inr{(ge, Inr{Inl{Inl{(n, (o, (e, (h, (k, C.at_right(us, List.append(&2, B.Tile, C.extras(tiles, ins), List.append(&2, B.Tile, C.drawn_out(tiles, outs), List.append(&2, B.Tile, bs, vs))), Nat.add(B.tlen(C.extras(tiles, ins)), Nat.add(B.tlen(C.drawn_out(tiles, outs)), Nat.add(B.tlen(bs), v))), C.void_tile(o, C.G2{}),
    C.at_right(C.extras(tiles, ins), List.append(&2, B.Tile, C.drawn_out(tiles, outs), List.append(&2, B.Tile, bs, vs)), Nat.add(B.tlen(C.drawn_out(tiles, outs)), Nat.add(B.tlen(bs), v)), C.void_tile(o, C.G2{}),
      C.at_right(C.drawn_out(tiles, outs), List.append(&2, B.Tile, bs, vs), Nat.add(B.tlen(bs), v), C.void_tile(o, C.G2{}), C.at_right(bs, vs, v, C.void_tile(o, C.G2{}), i)))))))))}}})}

def kind_back(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +q: B.Tile, +w: C.World(tiles, ins, outs), +hi: M.Yes(Nat.is_le(C.low(tiles, ins, outs), j)), +l: B.Lead, +h: {PF.back_tile(l) == q : B.Tile}, f: C.Fed(tiles, ins, outs, l)) -> Sort(tiles, ins, outs, j, q):
  (+n, a) = f
  (+p, b) = a
  (+c, d) = b
  (+e, g) = d
  (+k, m) = g
  +us = B.shift(tiles)
  +en = C.entry_in(us, p)
  +t1 = Equal.trans(B.Tile, C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(en)), PF.back_tile(C.lead_in(us, p, c)), q, Equal.sym(B.Tile, PF.back_tile(C.lead_in(us, p, c)), C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(en)), C.back_is(p, us, c)),
    (%k : {PF.back_tile(_) == q : B.Tile}
      h))
  Inr{(A.le_trans(B.tlen(B.shift(tiles)), C.low(tiles, ins, outs), j, C.low_high(tiles, ins, outs), hi), Inr{Inr{(hi, (n, (p, (e, (t1, C.ahead_go(en, C.find_at(us, C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.ground(tiles, ins, outs), C.low(tiles, ins, outs), C.in_x(p), C.in_y(p), C.in_side(p), c, C.entry_in_ok(p, us),
    C.own_ahead(tiles, ins, outs, B.bounds(tiles), C.in_x(p), C.in_y(p), C.in_side(p), C.in_port(ins, n, tiles, B.bounds(tiles), p, e, C.world_ins(tiles, ins, outs, w))),
    +u => +z => C.fits_get(C.ext_in(us, p), C.ground(tiles, ins, outs), B.tlen(us), C.low(tiles, ins, outs), c, u, Equal.trans(Maybe<&2, B.Tile>, C.ext_in(us, p), C.ext(en, C.in_x(p), C.in_y(p), C.in_side(p)), Some{u}, C.ext_is(p, us), z), m)))))))}})}

def kind_backs(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +q: B.Tile, +w: C.World(tiles, ins, outs), +hi: M.Yes(Nat.is_le(C.low(tiles, ins, outs), j)), x: &n:Nat -> (&l:B.Lead -> (C.LeadAt(C.back_leads(tiles, ins), n, l) & {PF.back_tile(l) == q : B.Tile}))) -> Sort(tiles, ins, outs, j, q):
  (+n, a) = x
  (+l, b) = a
  (+e, +h) = b
  kind_back(tiles, ins, outs, j, q, w, hi, l, h, C.lead_fed(tiles, ins, outs, n, l, e))

def kind(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +j: Nat, +q: B.Tile, +e: C.At(C.ground(tiles, ins, outs), j, q)) -> Sort(tiles, ins, outs, j, q):
  +us = B.shift(tiles)
  +ex = C.extras(tiles, ins)
  +de = C.drawn_out(tiles, outs)
  +bs = B.backs(C.back_leads(tiles, ins))
  +vs = C.sinks(tiles, outs)
  +n = B.tlen(us)
  +lo = C.low(tiles, ins, outs)
  C.split_at(us, j, List.append(&2, B.Tile, ex, List.append(&2, B.Tile, de, List.append(&2, B.Tile, bs, vs))), q, i => Sort(tiles, ins, outs, i, q), e, u => +a => Inl{a},
    +j1 => +e1 => +q1 => (%q1 : Sort(tiles, ins, outs, _, q)
      C.split_at(ex, j1, List.append(&2, B.Tile, de, List.append(&2, B.Tile, bs, vs)), q, i => Sort(tiles, ins, outs, Nat.add(n, i), q), e1, u => +a => Inr{(A.le_add_r(n, j1), Inl{(C.extra_low(tiles, ins, outs, j1, q, a), C.extra_at(ins, us, n, j1, q, a))})},
        +j2 => +e2 => +q2 => (%q2 : Sort(tiles, ins, outs, Nat.add(n, _), q)
          C.split_at(de, j2, List.append(&2, B.Tile, bs, vs), q, i => Sort(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), i)), q), e2, u => +a => kind_drain(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), j2)), q, A.le_add_r(n, Nat.add(B.tlen(ex), j2)), C.drain_at(outs, us, j2, q, a)),
            +j3 => +e3 => +q3 => (%q3 : Sort(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), _)), q)
              C.split_at(bs, j3, vs, q, i => Sort(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), Nat.add(B.tlen(de), i))), q), e3,
                u => +a => kind_backs(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), Nat.add(B.tlen(de), j3))), q, w, C.back_high(n, B.tlen(ex), B.tlen(de), j3), C.backs_at(C.back_leads(tiles, ins), j3, q, a)),
                +j4 => +e4 => +q4 => (%q4 : Sort(tiles, ins, outs, Nat.add(n, Nat.add(B.tlen(ex), Nat.add(B.tlen(de), _))), q)
                  Inr{(A.le_add_r(n, Nat.add(B.tlen(ex), Nat.add(B.tlen(de), Nat.add(B.tlen(bs), j4)))), Inr{Inl{Inr{C.voids_at(outs, us, j4, q, e4)}}})}))))))))

def void_is(+o: P.Outlet, +g: C.Gap, -t: B.Tile, +e: {C.void_tile(o, g) == t : B.Tile}) -> {B.outside(B.Void{}, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}) == t : B.Tile}:
  %C.void_same(o, g) : {_ == t : B.Tile}
  e

def belt_is(+o: P.Outlet, -t: B.Tile, +e: {C.out_tile(o) == t : B.Tile}) -> {B.outside(B.Conveyor{}, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), C.G1{}), C.out_side(o), None{}) == t : B.Tile}:
  %C.out_same(o) : {_ == t : B.Tile}
  e

def post_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +t: B.Tile, x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), t)) -> Posted(tiles, t):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (+k, +e) = z1
      post_in(tiles, ins, outs, w, n, p, ep, C.G1{}, b, C.belt_one(b, k), B.back(C.in_side(p)), None{}, t, e)
    case Inr{z}:
      (+b, z1) = z
      (+k, +e) = z1
      post_in(tiles, ins, outs, w, n, p, ep, C.G2{}, b, C.span_one(b, k), B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, t, e)

def posted(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +j: Nat, +t: B.Tile, x: Rest(tiles, ins, outs, j, t)) -> Posted(tiles, t):
  match x:
    case Inl{z}:
      (lt, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, +e) = z2
      post_ext(tiles, ins, outs, w, n, p, ep, t, C.ext_ways(p, B.shift(tiles), t, e))
    case Inr{Inl{Inl{z}}}:
      (+n, z1) = z
      (+o, z2) = z1
      (+eo, z3) = z2
      (+e, z4) = z3
      post_out(tiles, ins, outs, w, n, o, eo, C.G1{}, B.Conveyor{}, {==}, t, belt_is(o, t, e))
    case Inr{Inl{Inr{z}}}:
      (+n, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (+eo, +e) = z3
      post_out(tiles, ins, outs, w, n, o, eo, g, B.Void{}, {==}, t, void_is(o, g, t, e))
    case Inr{Inr{z}}:
      (hi, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, z3) = z2
      (+e, z4) = z3
      post_in(tiles, ins, outs, w, n, p, ep, C.gap_of(C.entry_in(B.shift(tiles), p)), B.Conveyor{}, {==}, B.back(C.in_side(p)), None{}, t, e)

# ---- A crossed phase conveyor outside has no link ----

def last_shut(a: Bool, b: Bool, c: Bool, d: Bool, e: Bool, -p: Bool, -w: B.Way, +h: M.Yes(p)) -> {B.way_or(a && (b && (c && (d && (e && Bool.not(p))))), w) == None{} : Maybe<&2, B.Way>}:
  match a b c d e:
    case False{} b c d e:
      {==}
    case True{} False{} c d e:
      {==}
    case True{} True{} False{} d e:
      {==}
    case True{} True{} True{} False{} e:
      {==}
    case True{} True{} True{} True{} False{}:
      {==}
    case True{} True{} True{} True{} True{}:
      %Equal.sym(Bool, p, True{}, h) : {B.way_or(Bool.not(_), w) == None{} : Maybe<&2, B.Way>}
      {==}

def barred(s: Game.Rot, +x: Nat, +y: Nat, +qx: Nat, +qy: Nat, +to: Maybe<&2, Game.Link>, +i: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +f: {C.find_at(ts, C.port_cell(x, y), 0n) == Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}} : Maybe<&2, B.Spot>},
  +h: M.Yes(C.aims(to, C.spot_out(x, y, s, C.G2{})))) -> {B.link_way(ts, C.far_tile(B.Phase{}, x, y, s)) == None{} : Maybe<&2, B.Way>}:
  match s:
    case Game.East{}:
      %Equal.sym(Maybe<&2, B.Spot>, C.find_at(ts, C.port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}}, f) : {B.link_hit(_, B.Phase{}, 6n+x, 4n+y, 4n+x, 4n+y) == None{} : Maybe<&2, B.Way>}
      last_shut(Nat.is_eq(qx, 4n+x), Nat.is_eq(qy, 4n+y), Nat.is_eq(6n+x, 4n+x) || Nat.is_eq(4n+y, 4n+y), Nat.is_le(B.dist(6n+x, 4n+x), B.reach(B.Phase{})), Nat.is_le(B.dist(4n+y, 4n+y), B.reach(B.Phase{})), B.points_at(to, 6n+x, 4n+y), B.Way{i, B.link_dir(6n+x, 4n+y, 4n+x, 4n+y)}, h)
    case Game.North{}:
      %Equal.sym(Maybe<&2, B.Spot>, C.find_at(ts, C.port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}}, f) : {B.link_hit(_, B.Phase{}, 4n+x, 6n+y, 4n+x, 4n+y) == None{} : Maybe<&2, B.Way>}
      last_shut(Nat.is_eq(qx, 4n+x), Nat.is_eq(qy, 4n+y), Nat.is_eq(4n+x, 4n+x) || Nat.is_eq(6n+y, 4n+y), Nat.is_le(B.dist(4n+x, 4n+x), B.reach(B.Phase{})), Nat.is_le(B.dist(6n+y, 4n+y), B.reach(B.Phase{})), B.points_at(to, 4n+x, 6n+y), B.Way{i, B.link_dir(4n+x, 6n+y, 4n+x, 4n+y)}, h)
    case Game.West{}:
      %Equal.sym(Maybe<&2, B.Spot>, C.find_at(ts, C.port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}}, f) : {B.link_hit(_, B.Phase{}, 2n+x, 4n+y, 4n+x, 4n+y) == None{} : Maybe<&2, B.Way>}
      last_shut(Nat.is_eq(qx, 4n+x), Nat.is_eq(qy, 4n+y), Nat.is_eq(2n+x, 4n+x) || Nat.is_eq(4n+y, 4n+y), Nat.is_le(B.dist(2n+x, 4n+x), B.reach(B.Phase{})), Nat.is_le(B.dist(4n+y, 4n+y), B.reach(B.Phase{})), B.points_at(to, 2n+x, 4n+y), B.Way{i, B.link_dir(2n+x, 4n+y, 4n+x, 4n+y)}, h)
    case Game.South{}:
      %Equal.sym(Maybe<&2, B.Spot>, C.find_at(ts, C.port_cell(x, y), 0n), Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}}, f) : {B.link_hit(_, B.Phase{}, 4n+x, 2n+y, 4n+x, 4n+y) == None{} : Maybe<&2, B.Way>}
      last_shut(Nat.is_eq(qx, 4n+x), Nat.is_eq(qy, 4n+y), Nat.is_eq(4n+x, 4n+x) || Nat.is_eq(2n+y, 4n+y), Nat.is_le(B.dist(4n+x, 4n+x), B.reach(B.Phase{})), Nat.is_le(B.dist(2n+y, 4n+y), B.reach(B.Phase{})), B.points_at(to, 4n+x, 2n+y), B.Way{i, B.link_dir(4n+x, 2n+y, 4n+x, 4n+y)}, h)

def Shut(-ts: +List<B.Tile>, -x: Nat, -y: Nat, -s: Game.Rot, -q: B.Tile) -> Data:
  M.Both({C.far_tile(B.Phase{}, x, y, s) == q : B.Tile}, {B.link_way(ts, C.far_tile(B.Phase{}, x, y, s)) == None{} : Maybe<&2, B.Way>})

def shut_fast(fa: Bool, to: Maybe<&2, Game.Link>, +x: Nat, +y: Nat, +s: Game.Rot, +qx: Nat, +qy: Nat, +i: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +q: B.Tile, +f: {C.find_at(ts, C.port_cell(x, y), 0n) == Some{B.Spot{i, B.Tile{B.Phase{}, qx, qy, rot, set, to, ls}}} : Maybe<&2, B.Spot>},
  +c: M.Yes(fa && C.aims(to, C.spot_out(x, y, s, C.G2{}))), +h: {C.ext(B.bridge_entry(B.no_link(to) || fa, B.Phase{}), x, y, s) == Some{q} : Maybe<&2, B.Tile>}) -> Shut(ts, x, y, s, q):
  match fa to:
    case False{} to:
      Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
    case True{} None{}:
      (C.some_eq(C.far_tile(B.Phase{}, x, y, s), q, h), barred(s, x, y, qx, qy, None{}, i, rot, set, ls, ts, f, c))
    case True{} Some{+l}:
      (C.some_eq(C.far_tile(B.Phase{}, x, y, s), q, h), barred(s, x, y, qx, qy, Some{l}, i, rot, set, ls, ts, f, c))

def shut_ext(t: B.Tile, +i: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +rate: Rate.Rate, +ts: +List<B.Tile>, +q: B.Tile, +f: {C.find_at(ts, C.port_cell(x, y), 0n) == Some{B.Spot{i, t}} : Maybe<&2, B.Spot>}, +c: M.Yes(C.crossed_at(Some{B.Spot{i, t}}, x, y, s, rate)),
  +h: {C.ext(B.entry_kind(Some{B.Spot{i, t}}, s, rate), x, y, s) == Some{q} : Maybe<&2, B.Tile>}) -> Shut(ts, x, y, s, q):
  match t:
    case B.Tile{b, +qx, +qy, +rot, +set, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Node{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Conveyor{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Titanium{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Armored{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Plastanium{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Junction{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Bridge{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Sorter{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Inverted{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Router{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Distributor{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Overflow{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Underflow{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Unloader{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Driver{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Void{}:
          Empty.absurd(Shut(ts, x, y, s, q), M.clash(c))
        case B.Phase{}:
          shut_fast(B.fast(rate), to, x, y, s, qx, qy, i, rot, set, ls, ts, q, f, c, h)

def shut_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot, +it: M.Item, +rate: Rate.Rate, +q: B.Tile, +h: {C.ext_in(B.shift(tiles), P.Inlet{x, y, s, it, rate}) == Some{q} : Maybe<&2, B.Tile>}, +c: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(x, y), 0n), x, y, s, rate)), st: C.Stand(tiles, ins, outs, x, y, s)) -> Shut(C.ground(tiles, ins, outs), x, y, s, q):
  (+i, h1) = st
  (+u, h2) = h1
  (eu, h3) = h2
  (eg, h4) = h3
  (o, h5) = h4
  (lt, h6) = h5
  (lo, h7) = h6
  (+fu, fz) = h7
  +fg = {fz : {C.find_at(C.ground(tiles, ins, outs), C.port_cell(x, y), 0n) == Some{B.Spot{i, u}} : Maybe<&2, B.Spot>}}
  shut_ext(u, i, x, y, s, rate, C.ground(tiles, ins, outs), q, fg, (%fg : M.Yes(C.crossed_at(_, x, y, s, rate))
    c), (%fu : {C.ext(B.entry_kind(_, s, rate), x, y, s) == Some{q} : Maybe<&2, B.Tile>}
      h))

def linkless(+a: Bool, w: Maybe<&2, B.Way>, -v: C.Stop, +e: {w == None{} : Maybe<&2, B.Way>}, +h: M.Yes(a || (C.by_link(w, v) || False{}))) -> M.Yes(a):
  match w:
    case None{}:
      PF.or_false(a, h)
    case Some{+z}:
      Empty.absurd(M.Yes(a), M.clash(Equal.cong(Maybe<&2, B.Way>, Bool, C.no_way, Some{z}, None{}, e)))

# So it hands to its sides only.
def far_sides(l: Game.Link, b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +t: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +j: Nat, +v: C.Stop, +k: M.Yes(C.is_span(b)), +no: {B.link_way(ts, B.outside(b, l, r, to)) == None{} : Maybe<&2, B.Way>}, +h: M.Yes(C.hopped(B.outside(b, l, r, to), t, ts, item, a, j, v))) -> M.Yes(C.by_side(B.touching(B.outside(b, l, r, to), t), B.outside(b, l, r, to), t, ts, item, a, j, v)):
  match l b:
    case Game.Link{+x, +y} B.Smelter{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Smelter{}, Game.Link{x, y}, r, to), t), B.outside(B.Smelter{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Node{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Node{}, Game.Link{x, y}, r, to), t), B.outside(B.Node{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Conveyor{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Conveyor{}, Game.Link{x, y}, r, to), t), B.outside(B.Conveyor{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Titanium{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Titanium{}, Game.Link{x, y}, r, to), t), B.outside(B.Titanium{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Armored{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Armored{}, Game.Link{x, y}, r, to), t), B.outside(B.Armored{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Plastanium{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Plastanium{}, Game.Link{x, y}, r, to), t), B.outside(B.Plastanium{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Junction{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Junction{}, Game.Link{x, y}, r, to), t), B.outside(B.Junction{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Bridge{}:
      linkless(C.by_side(B.touching(B.Tile{B.Bridge{}, x, y, r, None{}, to, Nil{}}, t), B.Tile{B.Bridge{}, x, y, r, None{}, to, Nil{}}, t, ts, item, a, j, v), B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, None{}, to, Nil{}}), v, no, h)
    case Game.Link{+x, +y} B.Phase{}:
      linkless(C.by_side(B.touching(B.Tile{B.Phase{}, x, y, r, None{}, to, Nil{}}, t), B.Tile{B.Phase{}, x, y, r, None{}, to, Nil{}}, t, ts, item, a, j, v), B.link_way(ts, B.Tile{B.Phase{}, x, y, r, None{}, to, Nil{}}), v, no, h)
    case Game.Link{+x, +y} B.Sorter{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Sorter{}, Game.Link{x, y}, r, to), t), B.outside(B.Sorter{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Inverted{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Inverted{}, Game.Link{x, y}, r, to), t), B.outside(B.Inverted{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Router{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Router{}, Game.Link{x, y}, r, to), t), B.outside(B.Router{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Distributor{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Distributor{}, Game.Link{x, y}, r, to), t), B.outside(B.Distributor{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Overflow{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Overflow{}, Game.Link{x, y}, r, to), t), B.outside(B.Overflow{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Underflow{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Underflow{}, Game.Link{x, y}, r, to), t), B.outside(B.Underflow{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Unloader{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Unloader{}, Game.Link{x, y}, r, to), t), B.outside(B.Unloader{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Driver{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Driver{}, Game.Link{x, y}, r, to), t), B.outside(B.Driver{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))
    case Game.Link{+x, +y} B.Void{}:
      Empty.absurd(M.Yes(C.by_side(B.touching(B.outside(B.Void{}, Game.Link{x, y}, r, to), t), B.outside(B.Void{}, Game.Link{x, y}, r, to), t, ts, item, a, j, v)), M.clash(k))

def turn_same(d: Game.Rot) -> M.Yes(P.same_rot(d, d)):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def OnSide(-m: Maybe<&2, Game.Rot>) -> Type:
  &d:Game.Rot -> M.Yes(H.on_side(m, d))

def side_some(m: Maybe<&2, Game.Rot>, -p: B.Tile, -t: B.Tile, -ts: +List<B.Tile>, -item: M.Item, -a: C.Stop, -j: Nat, -v: C.Stop, +h: M.Yes(C.by_side(m, p, t, ts, item, a, j, v))) -> OnSide(m):
  match m:
    case None{}:
      Empty.absurd(OnSide(None{}), M.clash(h))
    case Some{+d}:
      (d, turn_same(d))

# ---- What an outside block hands on to ----

# u is in the print, on the cell next to t, and takes the item from t.
def Lands(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +k: Nat, +t: B.Tile, +j: Nat, -u: B.Tile) -> Type:
  C.At(B.shift(tiles), j, u) & (M.Yes(C.over_link(u, nook(tiles, t))) & ({C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter} & (M.Yes(C.is_span(B.block_of(u)) || C.takes(u, C.ground(tiles, ins, outs), B.rot_of(t), True{}, item)) | M.Yes(Nat.is_le(C.low(tiles, ins, outs), k)))))

# t is what feeds an inlet, u is outside at the same inlet's cell.
def Slides(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile, +j: Nat, -u: B.Tile) -> Type:
  (M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)) & Rest(tiles, ins, outs, j, u)) & ({nook(tiles, u) == nook(tiles, t) : Game.Link} & M.Yes(Nat.is_le(C.low(tiles, ins, outs), k)))

# t is the phase conveyor outside a crossed inlet, u is outside at the same cell or one beside it.
def Leaps(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile, +j: Nat, -u: B.Tile) -> Type:
  &n:Nat -> (&p:P.Inlet -> (C.InAt(ins, n, p) & (M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))) & (M.Yes(is_here(C.find_at(C.ground(tiles, ins, outs), C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), 0n), k)) &
    ({nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link} & ((M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)) & Rest(tiles, ins, outs, j, u)) & Near(nook(tiles, t), nook(tiles, u))))))))

def Moves(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +k: Nat, +t: B.Tile, +j: Nat, -u: B.Tile) -> Type:
  Lands(tiles, ins, outs, item, k, t, j, u) | (Slides(tiles, ins, outs, k, t, j, u) | Leaps(tiles, ins, outs, k, t, j, u))

def rim_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +g: C.Gap, +g1: {C.is_g1(g) == False{} : Bool}, +d: Game.Rot, +j: Nat, +u: B.Tile, +eu: C.At(B.shift(tiles), j, u), +o: M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), g), B.back(d))))) -> Empty:
  M.clash((%g1 : M.Yes(_)
    M.right(P.same_rot(d, C.in_side(p)), C.is_g1(g), C.rim(B.bounds(tiles), C.in_side(p), g, d, C.in_x(p), C.in_y(p), in_looks(tiles, ins, outs, w, n, p, ep), C.boxed(tiles, j, u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), g), B.back(d)), eu, o)))))

def back_twice(d: Game.Rot) -> {B.back(B.back(d)) == d : Game.Rot}:
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def rest_post(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +j: Nat, +t: B.Tile, x: Rest(tiles, ins, outs, j, t)) -> Rest(tiles, ins, outs, j, t) & Posted(tiles, t):
  match x:
    case Inl{z}:
      (lt, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, +e) = z2
      (Inl{(lt, (n, (p, (ep, e))))}, post_ext(tiles, ins, outs, w, n, p, ep, t, C.ext_ways(p, B.shift(tiles), t, e)))
    case Inr{Inl{Inl{z}}}:
      (+n, z1) = z
      (+o, z2) = z1
      (+eo, z3) = z2
      (+e, z4) = z3
      (Inr{Inl{Inl{(n, (o, (eo, (e, z4))))}}}, post_out(tiles, ins, outs, w, n, o, eo, C.G1{}, B.Conveyor{}, {==}, t, belt_is(o, t, e)))
    case Inr{Inl{Inr{z}}}:
      (+n, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (+eo, +e) = z3
      (Inr{Inl{Inr{(n, (o, (g, (eo, e))))}}}, post_out(tiles, ins, outs, w, n, o, eo, g, B.Void{}, {==}, t, void_is(o, g, t, e)))
    case Inr{Inr{z}}:
      (hi, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, z3) = z2
      (+e, z4) = z3
      (Inr{Inr{(hi, (n, (p, (ep, (e, z4)))))}}, post_in(tiles, ins, outs, w, n, p, ep, C.gap_of(C.entry_in(B.shift(tiles), p)), B.Conveyor{}, {==}, B.back(C.in_side(p)), None{}, t, e))

def shifted_near(+tiles: +List<B.Tile>, +t: B.Tile, +u: B.Tile, +l: Game.Link, +d: Game.Rot, +et: {corner(t) == l : Game.Link}, +eu: {corner(u) == C.step_link(l, d) : Game.Link}) -> Near(nook(tiles, t), nook(tiles, u)):
  %Equal.sym(Game.Link, corner(t), l, et) : Near(home(B.bounds(tiles), _), nook(tiles, u))
  %Equal.sym(Game.Link, corner(u), C.step_link(l, d), eu) : Near(home(B.bounds(tiles), l), home(B.bounds(tiles), _))
  home_step(B.bounds(tiles), l, d)

def here_at(+ts: +List<B.Tile>, +k: Nat, +t: B.Tile, +l: Game.Link, +e: C.At(ts, k, t), +o: M.Yes(C.over_link(t, l)), +ap: M.Yes(B.apart(ts))) -> M.Yes(is_here(C.find_at(ts, l, 0n), k)):
  %Equal.sym(Maybe<&2, B.Spot>, C.find_at(ts, l, 0n), Some{B.Spot{k, t}}, C.found_at(ts, k, t, l, e, o, ap)) : M.Yes(is_here(_, k))
  C.nat_same(k)

def leap_done(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +et0: {C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, +j: Nat, +u: B.Tile,
  +d: Game.Rot, +o: M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), d))), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), x: Rest(tiles, ins, outs, j, u) & Posted(tiles, u)) -> Moves(tiles, ins, outs, item, k, t, j, u):
  (x1, x2) = x
  +sp = C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{})
  Inr{Inr{(n, (p, (ep, (cr, (here_at(C.ground(tiles, ins, outs), k, t, sp, et, (%et0 : M.Yes(C.over_link(_, sp))
    C.self_over(sp, B.Phase{}, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, {==})), C.world_apart(tiles, ins, outs, w)), (nook_in(tiles, ins, outs, w, n, p, ep, C.G2{}, B.Phase{}, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, t, et0), ((ge, x1),
      shifted_near(tiles, t, u, sp, d, (%et0 : {corner(_) == sp : Game.Link}
        corner_out(sp, B.Phase{}, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))})), posted_over(tiles, u, C.step_link(sp, d), x2, o)))))))))}}

def leap_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +et0: {C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, +j: Nat, +u: B.Tile,
  +d: Game.Rot, +o: M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), d))), x: Sort(tiles, ins, outs, j, u)) -> Moves(tiles, ins, outs, item, k, t, j, u):
  match x:
    case Inl{+eu}:
      Empty.absurd(Moves(tiles, ins, outs, item, k, t, j, u), rim_no(tiles, ins, outs, w, n, p, ep, C.G2{}, {==}, B.back(d), j, u, eu, (%Equal.sym(Game.Rot, B.back(B.back(d)), d, back_twice(d)) : M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), _)))
        o)))
    case Inr{z}:
      (+ge, y) = z
      leap_done(tiles, ins, outs, w, item, k, t, et, n, p, ep, cr, et0, j, u, d, o, ge, rest_post(tiles, ins, outs, w, j, u, y))

def leap_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +et0: {C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, +j: Nat, +u: B.Tile,
  +eu: C.At(C.ground(tiles, ins, outs), j, u), h: OnSide(B.touching(C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p)), u))) -> Moves(tiles, ins, outs, item, k, t, j, u):
  (+d, o) = h
  leap_go(tiles, ins, outs, w, item, k, t, et, n, p, ep, cr, et0, j, u, d, C.fronts(C.in_side(p), C.G2{}, C.in_x(p), C.in_y(p), d, u, B.Phase{}, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, {==}, o), kind(tiles, ins, outs, w, j, u, eu))

def leap_shut(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +j: Nat, +v: C.Stop, +u: B.Tile,
  +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), x: Shut(C.ground(tiles, ins, outs), C.in_x(p), C.in_y(p), C.in_side(p), t)) -> Moves(tiles, ins, outs, item, k, t, j, u):
  (+et0, nz) = x
  +no = {nz : {B.link_way(C.ground(tiles, ins, outs), C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p))) == None{} : Maybe<&2, B.Way>}}
  +far = {C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}
  leap_side(tiles, ins, outs, w, item, k, t, et, n, p, ep, cr, et0, j, u, eu, side_some(B.touching(far, u), far, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v,
    far_sides(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), B.Phase{}, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v, {==}, no, (%Equal.sym(B.Tile, far, t, et0) : M.Yes(C.hopped(_, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v))
      h))))

def shut_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, p: P.Inlet, +ep: C.InAt(ins, n, p), +q: B.Tile, +h: {C.ext_in(B.shift(tiles), p) == Some{q} : Maybe<&2, B.Tile>}, +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)))) -> Shut(C.ground(tiles, ins, outs), C.in_x(p), C.in_y(p), C.in_side(p), q):
  match p:
    case P.Inlet{+x, +y, +s, +it, +rate}:
      shut_in(tiles, ins, outs, x, y, s, it, rate, q, h, cr, C.stand_in(tiles, ins, outs, w, n, P.Inlet{x, y, s, it, rate}, ep))

def linked_by(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, p: P.Inlet, +ep: C.InAt(ins, n, p), +q: B.Tile, +h: {C.ext_in(B.shift(tiles), p) == Some{q} : Maybe<&2, B.Tile>}, +cr: {C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == False{} : Bool}) -> M.Yes(C.linked_at(q, C.ground(tiles, ins, outs))):
  match p:
    case P.Inlet{+x, +y, +s, +it, +rate}:
      C.ext_linked(tiles, ins, outs, x, y, s, it, rate, q, h, (%Equal.sym(Bool, C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(x, y), 0n), x, y, s, rate), False{}, cr) : M.Yes(Bool.not(_))
        {==}), C.stand_in(tiles, ins, outs, w, n, P.Inlet{x, y, s, it, rate}, ep))

def port_moves(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +x: Nat, +y: Nat, -s: Game.Rot, +j: Nat, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +o: M.Yes(C.over_link(u, C.port_cell(x, y))), P_: C.Port(B.shift(tiles), B.bounds(tiles), x, y, s)) -> {C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter}:
  (+i, h1) = P_
  (+t, h2) = h1
  (+e, h3) = h2
  (+c, h4) = h3
  (+ip, lo) = h4
  %C.one_block(C.ground(tiles, ins, outs), i, j, t, u, C.port_cell(x, y), C.in_site(tiles, ins, outs, i, t, e), eu, c, o, C.world_apart(tiles, ins, outs, w)) : {C.letter(_, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter}
  Equal.trans(C.Letter, C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.block_letter(B.block_of(t)), C.Mover{}, C.own_letter(tiles, ins, outs, i, t, e), C.port_mover(B.block_of(t), ip))

def lands(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +t: B.Tile, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +j: Nat, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +o: M.Yes(C.over_link(u, C.port_cell(C.in_x(p), C.in_y(p)))),
  c: M.Yes(C.is_span(B.block_of(u)) || C.takes(u, C.ground(tiles, ins, outs), B.rot_of(t), True{}, item)) | M.Yes(Nat.is_le(C.low(tiles, ins, outs), k))) -> Moves(tiles, ins, outs, item, k, t, j, u):
  Inl{(C.low_at(B.shift(tiles), j, C.rim_of(tiles, ins, outs), u, eu, C.is_own(tiles, ins, outs, w, C.in_x(p), C.in_y(p), C.in_side(p), j, u, eu, o, C.stand_in(tiles, ins, outs, w, n, p, ep))), ((%Equal.sym(Game.Link, nook(tiles, t), C.port_cell(C.in_x(p), C.in_y(p)), nk) : M.Yes(C.over_link(u, _))
    o), (port_moves(tiles, ins, outs, w, C.in_x(p), C.in_y(p), C.in_side(p), j, u, eu, o, C.in_port(ins, n, tiles, B.bounds(tiles), p, ep, C.world_ins(tiles, ins, outs, w))), c)))}

def rot_out(l: Game.Link, -b: B.Block, -r: Game.Rot, -to: Maybe<&2, Game.Link>) -> {B.rot_of(B.outside(b, l, r, to)) == r : Game.Rot}:
  match l:
    case Game.Link{x, y}:
      {==}

def move_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +b: B.Block, +kb: M.Yes(B.is_belt(b)), +e: {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, +j: Nat, +v: C.Stop, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u),
  h: C.FromBelt(u, C.ground(tiles, ins, outs), item, n1, j, v, C.in_x(p), C.in_y(p), C.in_side(p))) -> Moves(tiles, ins, outs, item, k, t, j, u):
  (+o, r) = h
  (+tk, r2) = r
  lands(tiles, ins, outs, w, item, k, t, n, p, ep, nook_in(tiles, ins, outs, w, n, p, ep, C.G1{}, b, B.back(C.in_side(p)), None{}, t, e), j, u, eu, o, Inl{C.or_r(C.is_span(B.block_of(u)), C.takes(u, C.ground(tiles, ins, outs), B.rot_of(t), True{}, item), (%e : M.Yes(C.takes(u, C.ground(tiles, ins, outs), B.rot_of(_), True{}, item))
    (%Equal.sym(Game.Rot, B.rot_of(C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p))), B.back(C.in_side(p)), rot_out(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}), b, B.back(C.in_side(p)), None{})) : M.Yes(C.takes(u, C.ground(tiles, ins, outs), _, True{}, item))
      tk)))})

def move_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +t: B.Tile, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +b: B.Block, +kb: M.Yes(C.is_span(b)), +e: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, +j: Nat, +v: C.Stop, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u),
  h: C.FromSpan(tiles, ins, outs, u, j, v, C.in_x(p), C.in_y(p))) -> Moves(tiles, ins, outs, item, k, t, j, u):
  (+sp, r) = h
  (st, r2) = r
  (+o, lt) = r2
  lands(tiles, ins, outs, w, item, k, t, n, p, ep, nook_in(tiles, ins, outs, w, n, p, ep, C.G2{}, b, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, t, e), j, u, eu, o, Inl{C.or_l(C.is_span(B.block_of(u)), C.takes(u, C.ground(tiles, ins, outs), B.rot_of(t), True{}, item), sp)})

def span_moves(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +ex: {C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>}, +b: B.Block, +kb: M.Yes(C.is_span(b)), +e: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile},
  +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)),
  c: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))) | {C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == False{} : Bool}) -> Moves(tiles, ins, outs, item, k, t, j, u):
  match c:
    case Inl{+cr}:
      leap_shut(tiles, ins, outs, w, item, k, d, n1, t, et, n, p, ep, cr, j, v, u, eu, h, shut_at(tiles, ins, outs, w, n, p, ep, t, ex, cr))
    case Inr{+cr}:
      +sp = C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{})
      +far = {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}
      move_span(tiles, ins, outs, w, item, k, t, n, p, ep, b, kb, e, j, v, u, eu, C.span_go(tiles, ins, outs, b, C.in_x(p), C.in_y(p), C.in_side(p), u, item, j, v, eu, ev, C.span_step(sp, b, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, u, C.ground(tiles, ins, outs), item, k, d, n1, j, v, kb,
        (%Equal.sym(B.Tile, far, t, e) : M.Yes(Bool.not(C.no_way(B.link_way(C.ground(tiles, ins, outs), _))))
          C.link_sure(t, C.ground(tiles, ins, outs), C.is_span(B.block_of(t)), {==}, C.far_spans(b, kb, C.in_x(p), C.in_y(p), C.in_side(p), t, e), linked_by(tiles, ins, outs, w, n, p, ep, t, ex, cr))), (%Equal.sym(B.Tile, far, t, e) : M.Yes(C.hopped(_, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v))
            h)), C.stand_in(tiles, ins, outs, w, n, p, ep)))

def ext_moves(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +ex: {C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>},
  +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), t)) -> Moves(tiles, ins, outs, item, k, t, j, u):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (+kb, +e) = z1
      +far = {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}
      move_belt(tiles, ins, outs, w, item, k, d, n1, t, n, p, ep, b, kb, e, j, v, u, eu, C.from_belt(b, kb, C.in_x(p), C.in_y(p), C.in_side(p), u, C.ground(tiles, ins, outs), item, k, d, n1, j, v, (%Equal.sym(B.Tile, far, t, e) : M.Yes(C.hopped(_, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v))
        h)))
    case Inr{z}:
      (+b, z1) = z
      (+kb, +e) = z1
      span_moves(tiles, ins, outs, w, item, k, d, n1, t, et, n, p, ep, ex, b, kb, e, j, v, ev, u, eu, h, C.bool_or(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))))

def closer(g: C.Gap) -> C.Gap:
  match g:
    case C.G3{}:
      C.G2{}
    case o:
      C.G1{}

def rear_home(g: C.Gap, +tiles: +List<B.Tile>, +x: Nat, +y: Nat, +s: Game.Rot, +lo: M.Yes(B.looks_out(B.bounds(tiles), x, y, s)), +bx: M.Yes(C.in_box(B.bounds(tiles), C.port_cell(x, y))), +g1: {C.is_g1(g) == False{} : Bool}) -> {home(B.bounds(tiles), C.step_link(C.spot_out(x, y, s, g), B.back(s))) == C.port_cell(x, y) : Game.Link}:
  match g:
    case C.G1{}:
      Empty.absurd({home(B.bounds(tiles), C.step_link(C.spot_out(x, y, s, C.G1{}), B.back(s))) == C.port_cell(x, y) : Game.Link}, M.clash(Equal.sym(Bool, True{}, False{}, g1)))
    case C.G2{}:
      %Equal.sym(Game.Link, C.step_link(C.spot_out(x, y, s, C.G2{}), B.back(s)), C.spot_out(x, y, s, C.G1{}), C.mid_cell(s, x, y)) : {home(B.bounds(tiles), _) == C.port_cell(x, y) : Game.Link}
      home_spot(B.bounds(tiles), s, C.G1{}, x, y, lo, bx)
    case C.G3{}:
      %Equal.sym(Game.Link, C.step_link(C.spot_out(x, y, s, C.G3{}), B.back(s)), C.spot_out(x, y, s, C.G2{}), C.far_cell(s, x, y)) : {home(B.bounds(tiles), _) == C.port_cell(x, y) : Game.Link}
      home_spot(B.bounds(tiles), s, C.G2{}, x, y, lo, bx)

def slide_done(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +hi: M.Yes(Nat.is_le(C.low(tiles, ins, outs), k)), +t: B.Tile, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +g: C.Gap, +g1: {C.is_g1(g) == False{} : Bool}, +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +j: Nat, +u: B.Tile,
  +o: M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), g), B.back(C.in_side(p))))), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), x: Rest(tiles, ins, outs, j, u) & Posted(tiles, u)) -> Moves(tiles, ins, outs, item, k, t, j, u):
  (x1, x2) = x
  +l = C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), g), B.back(C.in_side(p)))
  Inr{Inl{((ge, x1), ((%Equal.sym(Game.Link, nook(tiles, t), C.port_cell(C.in_x(p), C.in_y(p)), nk) : {nook(tiles, u) == _ : Game.Link}
    (%Equal.sym(Game.Link, corner(u), l, posted_over(tiles, u, l, x2, o)) : {home(B.bounds(tiles), _) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}
      rear_home(g, tiles, C.in_x(p), C.in_y(p), C.in_side(p), in_looks(tiles, ins, outs, w, n, p, ep), in_boxed(tiles, ins, outs, w, n, p, ep), g1))), hi))}}

def slide_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +hi: M.Yes(Nat.is_le(C.low(tiles, ins, outs), k)), +t: B.Tile, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +g: C.Gap, +g1: {C.is_g1(g) == False{} : Bool}, +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +j: Nat, +u: B.Tile,
  +o: M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), g), B.back(C.in_side(p))))), x: Sort(tiles, ins, outs, j, u)) -> Moves(tiles, ins, outs, item, k, t, j, u):
  match x:
    case Inl{+eu}:
      Empty.absurd(Moves(tiles, ins, outs, item, k, t, j, u), rim_no(tiles, ins, outs, w, n, p, ep, g, g1, C.in_side(p), j, u, eu, o))
    case Inr{z}:
      (+ge, y) = z
      slide_done(tiles, ins, outs, w, item, k, hi, t, n, p, ep, g, g1, nk, j, u, o, ge, rest_post(tiles, ins, outs, w, j, u, y))

def back_moves(g: C.Gap, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +hi: M.Yes(Nat.is_le(C.low(tiles, ins, outs), k)), +t: B.Tile, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +j: Nat, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u),
  +o: M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), g), B.back(C.in_side(p)))))) -> Moves(tiles, ins, outs, item, k, t, j, u):
  match g:
    case C.G1{}:
      lands(tiles, ins, outs, w, item, k, t, n, p, ep, nk, j, u, eu, (%C.near_cell(C.in_side(p), C.in_x(p), C.in_y(p)) : M.Yes(C.over_link(u, _))
        o), Inr{hi})
    case C.G2{}:
      slide_go(tiles, ins, outs, w, item, k, hi, t, n, p, ep, C.G2{}, {==}, nk, j, u, o, kind(tiles, ins, outs, w, j, u, eu))
    case C.G3{}:
      slide_go(tiles, ins, outs, w, item, k, hi, t, n, p, ep, C.G3{}, {==}, nk, j, u, o, kind(tiles, ins, outs, w, j, u, eu))

# Where an item goes from an outside block that is no part of an outlet.
def moves(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)),
  x: (M.Yes(Nat.is_lt(k, C.low(tiles, ins, outs))) & C.ExtraOf(ins, B.shift(tiles), t)) | (M.Yes(Nat.is_le(C.low(tiles, ins, outs), k)) & C.Supply(ins, B.shift(tiles), C.ground(tiles, ins, outs), C.low(tiles, ins, outs), t))) -> Moves(tiles, ins, outs, item, k, t, j, u):
  match x:
    case Inl{z}:
      (lt, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, +ex) = z2
      ext_moves(tiles, ins, outs, w, item, k, d, n1, t, et, n, p, ep, ex, j, v, ev, u, eu, h, C.ext_ways(p, B.shift(tiles), t, ex))
    case Inr{z}:
      (+hi, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, z3) = z2
      (+e, z4) = z3
      +g = C.gap_of(C.entry_in(B.shift(tiles), p))
      back_moves(g, tiles, ins, outs, w, item, k, hi, t, n, p, ep, nook_in(tiles, ins, outs, w, n, p, ep, g, B.Conveyor{}, B.back(C.in_side(p)), None{}, t, e), j, u, eu, C.ahead_belt(C.in_x(p), C.in_y(p), C.in_side(p), g, B.back(C.in_side(p)), u, C.ground(tiles, ins, outs), item, k, d, n1, j, v, (%Equal.sym(B.Tile, C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), g), t, e) : M.Yes(C.hopped(_, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v))
        h)))

# ---- The block of the print at a port ----

# Block i of the print is at cell l and is a mover.
def Host(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +l: Game.Link, +i: Nat, +t: B.Tile) -> Data:
  M.Both({List.get(&2, B.Tile, B.shift(tiles), i) == Some{t} : Maybe<&2, B.Tile>}, M.Both(M.Yes(C.over_link(t, l)), {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter}))

def Hosted(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +l: Game.Link) -> Type:
  &i:Nat -> (&t:B.Tile -> Host(tiles, ins, outs, l, i, t))

def host_port(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +x: Nat, +y: Nat, -s: Game.Rot, P_: C.Port(B.shift(tiles), B.bounds(tiles), x, y, s)) -> Hosted(tiles, ins, outs, C.port_cell(x, y)):
  (+i, h1) = P_
  (+t, h2) = h1
  (+e, h3) = h2
  (+c, h4) = h3
  (+ip, lo) = h4
  (i, (t, (e, (c, Equal.trans(C.Letter, C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.block_letter(B.block_of(t)), C.Mover{}, C.own_letter(tiles, ins, outs, i, t, e), C.port_mover(B.block_of(t), ip))))))

def host_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +l: Game.Link, +nk: {l == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}) -> Hosted(tiles, ins, outs, l):
  %Equal.sym(Game.Link, l, C.port_cell(C.in_x(p), C.in_y(p)), nk) : Hosted(tiles, ins, outs, _)
  host_port(tiles, ins, outs, C.in_x(p), C.in_y(p), C.in_side(p), C.in_port(ins, n, tiles, B.bounds(tiles), p, ep, C.world_ins(tiles, ins, outs, w)))

def host_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +o: P.Outlet, +eo: C.OutAt(outs, n, o), +l: Game.Link, +nk: {l == C.port_cell(C.out_x(o), C.out_y(o)) : Game.Link}) -> Hosted(tiles, ins, outs, l):
  %Equal.sym(Game.Link, l, C.port_cell(C.out_x(o), C.out_y(o)), nk) : Hosted(tiles, ins, outs, _)
  host_port(tiles, ins, outs, C.out_x(o), C.out_y(o), C.out_side(o), C.out_port(outs, n, tiles, B.bounds(tiles), o, eo, C.world_outs(tiles, ins, outs, w)))

def host_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +t: B.Tile, x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), t)) -> Hosted(tiles, ins, outs, nook(tiles, t)):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (kb, +e) = z1
      host_in(tiles, ins, outs, w, n, p, ep, nook(tiles, t), nook_in(tiles, ins, outs, w, n, p, ep, C.G1{}, b, B.back(C.in_side(p)), None{}, t, e))
    case Inr{z}:
      (+b, z1) = z
      (kb, +e) = z1
      host_in(tiles, ins, outs, w, n, p, ep, nook(tiles, t), nook_in(tiles, ins, outs, w, n, p, ep, C.G2{}, b, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, t, e))

def host(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +j: Nat, +t: B.Tile, x: Rest(tiles, ins, outs, j, t)) -> Hosted(tiles, ins, outs, nook(tiles, t)):
  match x:
    case Inl{z}:
      (lt, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, +e) = z2
      host_ext(tiles, ins, outs, w, n, p, ep, t, C.ext_ways(p, B.shift(tiles), t, e))
    case Inr{Inl{Inl{z}}}:
      (+n, z1) = z
      (+o, z2) = z1
      (+eo, z3) = z2
      (+e, z4) = z3
      host_out(tiles, ins, outs, w, n, o, eo, nook(tiles, t), nook_out(tiles, ins, outs, w, n, o, eo, C.G1{}, B.Conveyor{}, C.out_side(o), None{}, t, belt_is(o, t, e)))
    case Inr{Inl{Inr{z}}}:
      (+n, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (+eo, +e) = z3
      host_out(tiles, ins, outs, w, n, o, eo, nook(tiles, t), nook_out(tiles, ins, outs, w, n, o, eo, g, B.Void{}, C.out_side(o), None{}, t, void_is(o, g, t, e)))
    case Inr{Inr{z}}:
      (hi, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, z3) = z2
      (+e, z4) = z3
      host_in(tiles, ins, outs, w, n, p, ep, nook(tiles, t), nook_in(tiles, ins, outs, w, n, p, ep, C.gap_of(C.entry_in(B.shift(tiles), p)), B.Conveyor{}, B.back(C.in_side(p)), None{}, t, e))

# The host at cell l has a list.
def Stay(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +on: Bool, +item: M.Item, +l: Game.Link) -> Type:
  &i:Nat -> (&t:B.Tile -> (Host(tiles, ins, outs, l, i, t) & Good2(tiles, ins, outs, on, item, i)))

def host_same(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +l: Game.Link, +i: Nat, +t: B.Tile, +j: Nat, +u: B.Tile, +a: Host(tiles, ins, outs, l, i, t), +eu: C.At(C.ground(tiles, ins, outs), j, u), +o: M.Yes(C.over_link(u, l))) -> {i == j : Nat}:
  (+e, r) = a
  (+c, m) = r
  C.one_block(C.ground(tiles, ins, outs), i, j, t, u, l, C.in_site(tiles, ins, outs, i, t, e), eu, c, o, C.world_apart(tiles, ins, outs, w))

def stay_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +on: Bool, +item: M.Item, +l: Game.Link, +j: Nat, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +o: M.Yes(C.over_link(u, l)), h: Stay(tiles, ins, outs, on, item, l)) -> Good2(tiles, ins, outs, on, item, j):
  (+i, h1) = h
  (+t, h2) = h1
  (+a, g) = h2
  %host_same(tiles, ins, outs, w, l, i, t, j, u, a, eu, o) : Good2(tiles, ins, outs, on, item, _)
  g

def stay_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +on: Bool, +item: M.Item, +l: Game.Link, +j: Nat, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +o: M.Yes(C.over_link(u, l)), g: Good2(tiles, ins, outs, on, item, j), h: Hosted(tiles, ins, outs, l)) -> Stay(tiles, ins, outs, on, item, l):
  (+i, h1) = h
  (+t, a0) = h1
  +a = {a0 : Host(tiles, ins, outs, l, i, t)}
  (i, (t, (a, (%Equal.sym(Nat, i, j, host_same(tiles, ins, outs, w, l, i, t, j, u, a, eu, o)) : Good2(tiles, ins, outs, on, item, _)
    g))))

# ---- Steps between listed blocks ----

def meet_hop(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +p: B.Tile, +ep: C.At(C.ground(tiles, ins, outs), i, p), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, outs), j, q), +h: M.Yes(C.hopped(p, q, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))) -> M.Yes(meets2(ins, C.ground(tiles, ins, outs), item, i, j)):
  C.or_l(C.joined_at(List.get(&2, B.Tile, C.ground(tiles, ins, outs), i), List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), C.ground(tiles, ins, outs), item, i, j), leaps(ins, C.ground(tiles, ins, outs), i, List.get(&2, B.Tile, C.ground(tiles, ins, outs), j)), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, C.ground(tiles, ins, outs), i), Some{p}, ep) : M.Yes(C.joined_at(_, List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), C.ground(tiles, ins, outs), item, i, j))
    (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), Some{q}, eq) : M.Yes(C.joined_at(Some{p}, _, C.ground(tiles, ins, outs), item, i, j))
      C.hop_joins(p, q, C.ground(tiles, ins, outs), item, i, d, n, j, v, ev, h))))

def leap_of(ins: +List<P.Inlet>, n: Nat, +ts: +List<B.Tile>, +i: Nat, +q: B.Tile, +p: P.Inlet, +e: C.InAt(ins, n, p), +h: M.Yes(leap_at(C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p), ts, i, q))) -> M.Yes(leap_in(ins, ts, i, q)):
  match ins n:
    case Nil{} +n:
      Empty.absurd(M.Yes(leap_in(Nil{}, ts, i, q)), C.no_in(n, p, e))
    case Con{P.Inlet{+x, +y, +s, +it, +rate}, +r} 0n:
      C.or_l(leap_at(x, y, s, rate, ts, i, q), leap_in(r, ts, i, q), (%Equal.sym(P.Inlet, P.Inlet{x, y, s, it, rate}, p, C.inlet_eq(P.Inlet{x, y, s, it, rate}, p, e)) : M.Yes(leap_at(C.in_x(_), C.in_y(_), C.in_side(_), C.in_rate(_), ts, i, q))
        h))
    case Con{P.Inlet{+x, +y, +s, +it, +rate}, +r} 1n++m:
      C.or_r(leap_at(x, y, s, rate, ts, i, q), leap_in(r, ts, i, q), leap_of(r, m, ts, i, q, p, e, h))

def crossed_of(ins: +List<P.Inlet>, n: Nat, +ts: +List<B.Tile>, +q: B.Tile, +p: P.Inlet, +e: C.InAt(ins, n, p), +h: M.Yes(C.crossed_at(C.find_at(ts, C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) && beside(q, C.port_cell(C.in_x(p), C.in_y(p))))) -> M.Yes(crossed_by(ins, ts, q)):
  match ins n:
    case Nil{} +n:
      Empty.absurd(M.Yes(crossed_by(Nil{}, ts, q)), C.no_in(n, p, e))
    case Con{P.Inlet{+x, +y, +s, +it, +rate}, +r} 0n:
      C.or_l(C.crossed_at(C.find_at(ts, C.port_cell(x, y), 0n), x, y, s, rate) && beside(q, C.port_cell(x, y)), crossed_by(r, ts, q), (%Equal.sym(P.Inlet, P.Inlet{x, y, s, it, rate}, p, C.inlet_eq(P.Inlet{x, y, s, it, rate}, p, e)) : M.Yes(C.crossed_at(C.find_at(ts, C.port_cell(C.in_x(_), C.in_y(_)), 0n), C.in_x(_), C.in_y(_), C.in_side(_), C.in_rate(_)) && beside(q, C.port_cell(C.in_x(_), C.in_y(_))))
        h))
    case Con{P.Inlet{+x, +y, +s, +it, +rate}, +r} 1n++m:
      C.or_r(C.crossed_at(C.find_at(ts, C.port_cell(x, y), 0n), x, y, s, rate) && beside(q, C.port_cell(x, y)), crossed_by(r, ts, q), crossed_of(r, m, ts, q, p, e, h))

def beside_turn(o: Game.Rot, +t: B.Tile, +c: Game.Link, +h: M.Yes(C.over_link(t, C.step_link(c, o)))) -> M.Yes(beside(t, c)):
  match o:
    case Game.East{}:
      C.or_r(C.over_link(t, c), C.over_link(t, C.step_link(c, Game.East{})) || (C.over_link(t, C.step_link(c, Game.North{})) || (C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{})))), C.or_l(C.over_link(t, C.step_link(c, Game.East{})), C.over_link(t, C.step_link(c, Game.North{})) || (C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{}))), h))
    case Game.North{}:
      C.or_r(C.over_link(t, c), C.over_link(t, C.step_link(c, Game.East{})) || (C.over_link(t, C.step_link(c, Game.North{})) || (C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{})))), C.or_r(C.over_link(t, C.step_link(c, Game.East{})), C.over_link(t, C.step_link(c, Game.North{})) || (C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{}))), C.or_l(C.over_link(t, C.step_link(c, Game.North{})), C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{})), h)))
    case Game.West{}:
      C.or_r(C.over_link(t, c), C.over_link(t, C.step_link(c, Game.East{})) || (C.over_link(t, C.step_link(c, Game.North{})) || (C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{})))), C.or_r(C.over_link(t, C.step_link(c, Game.East{})), C.over_link(t, C.step_link(c, Game.North{})) || (C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{}))), C.or_r(C.over_link(t, C.step_link(c, Game.North{})), C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{})), C.or_l(C.over_link(t, C.step_link(c, Game.West{})), C.over_link(t, C.step_link(c, Game.South{})), h))))
    case Game.South{}:
      C.or_r(C.over_link(t, c), C.over_link(t, C.step_link(c, Game.East{})) || (C.over_link(t, C.step_link(c, Game.North{})) || (C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{})))), C.or_r(C.over_link(t, C.step_link(c, Game.East{})), C.over_link(t, C.step_link(c, Game.North{})) || (C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{}))), C.or_r(C.over_link(t, C.step_link(c, Game.North{})), C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{})), C.or_r(C.over_link(t, C.step_link(c, Game.West{})), C.over_link(t, C.step_link(c, Game.South{})), h))))

def beside_near(+t: B.Tile, +c: Game.Link, +l: Game.Link, +o: M.Yes(C.over_link(t, l)), h: Near(c, l)) -> M.Yes(beside(t, c)):
  match h:
    case Inl{+e}:
      C.or_l(C.over_link(t, c), C.over_link(t, C.step_link(c, Game.East{})) || (C.over_link(t, C.step_link(c, Game.North{})) || (C.over_link(t, C.step_link(c, Game.West{})) || C.over_link(t, C.step_link(c, Game.South{})))), (%e : M.Yes(C.over_link(t, _))
        o))
    case Inr{z}:
      (+d, e) = z
      beside_turn(d, t, c, (%e : M.Yes(C.over_link(t, _))
        o))

# The facts of a crossed inlet p for a leap from its block i, or from the block k outside.
def Cross(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +n: Nat, +p: P.Inlet, +k: Nat) -> Data:
  M.Both({List.get(&2, P.Inlet, ins, n) == Some{p} : Maybe<&2, P.Inlet>}, M.Both(M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), M.Yes(is_here(C.find_at(C.ground(tiles, ins, outs), C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), 0n), k))))

def leap_far(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +n: Nat, +p: P.Inlet, +k: Nat, +c: Cross(tiles, ins, outs, n, p, k), +q: B.Tile, +b: M.Yes(beside(q, C.port_cell(C.in_x(p), C.in_y(p))))) -> M.Yes(leap_in(ins, C.ground(tiles, ins, outs), k, q)):
  (+ep, r) = c
  (+cr, +hk) = r
  +y1 = is_here(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), k)
  +y2 = is_here(C.find_at(C.ground(tiles, ins, outs), C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), 0n), k)
  leap_of(ins, n, C.ground(tiles, ins, outs), k, q, p, ep, M.joined(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)), (y1 || y2) && beside(q, C.port_cell(C.in_x(p), C.in_y(p))), cr, M.joined(y1 || y2, beside(q, C.port_cell(C.in_x(p), C.in_y(p))), C.or_r(y1, y2, hk), b)))

def host_here(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +l: Game.Link, +i: Nat, +t: B.Tile, +a: Host(tiles, ins, outs, l, i, t)) -> M.Yes(is_here(C.find_at(C.ground(tiles, ins, outs), l, 0n), i)):
  (+e, r) = a
  (+c, m) = r
  here_at(C.ground(tiles, ins, outs), i, t, l, C.in_site(tiles, ins, outs, i, t, e), c, C.world_apart(tiles, ins, outs, w))

def leap_near(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +k: Nat, +c: Cross(tiles, ins, outs, n, p, k), +i: Nat, +t: B.Tile, +a: Host(tiles, ins, outs, C.port_cell(C.in_x(p), C.in_y(p)), i, t), +q: B.Tile, +b: M.Yes(beside(q, C.port_cell(C.in_x(p), C.in_y(p))))) -> M.Yes(leap_in(ins, C.ground(tiles, ins, outs), i, q)):
  (+ep, r) = c
  (+cr, hk) = r
  +y1 = is_here(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), i)
  +y2 = is_here(C.find_at(C.ground(tiles, ins, outs), C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), 0n), i)
  leap_of(ins, n, C.ground(tiles, ins, outs), i, q, p, ep, M.joined(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)), (y1 || y2) && beside(q, C.port_cell(C.in_x(p), C.in_y(p))), cr, M.joined(y1 || y2, beside(q, C.port_cell(C.in_x(p), C.in_y(p))), C.or_l(y1, y2, host_here(tiles, ins, outs, w, C.port_cell(C.in_x(p), C.in_y(p)), i, t, a)), b)))

# A leap is a step of the lists.
def leap_meets(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +i: Nat, +j: Nat, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, outs), j, q), +h: M.Yes(leap_in(ins, C.ground(tiles, ins, outs), i, q))) -> M.Yes(meets2(ins, C.ground(tiles, ins, outs), item, i, j)):
  C.or_r(C.joined_at(List.get(&2, B.Tile, C.ground(tiles, ins, outs), i), List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), C.ground(tiles, ins, outs), item, i, j), leaps(ins, C.ground(tiles, ins, outs), i, List.get(&2, B.Tile, C.ground(tiles, ins, outs), j)), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), Some{q}, eq) : M.Yes(leaps(ins, C.ground(tiles, ins, outs), i, _))
    h))

def mover_alive_at(+k: Nat, +n: Nat, +ts: +List<B.Tile>, +e: {C.letter(k, n, ts) == C.Mover{} : C.Letter}) -> M.Yes(C.alive(C.letter(k, n, ts))):
  %Equal.sym(C.Letter, C.letter(k, n, ts), C.Mover{}, e) : M.Yes(C.alive(_))
  {==}

def far_alive_at(+k: Nat, +n: Nat, +ts: +List<B.Tile>, +e: {C.letter(k, n, ts) == C.Far{} : C.Letter}) -> M.Yes(C.alive(C.letter(k, n, ts))):
  %Equal.sym(C.Letter, C.letter(k, n, ts), C.Far{}, e) : M.Yes(C.alive(_))
  {==}

def mover_suits(+i: Nat, +j: Nat, +n: Nat, +ts: +List<B.Tile>, +e: {C.letter(i, n, ts) == C.Mover{} : C.Letter}) -> M.Yes(C.suits(C.letter(i, n, ts), C.letter(j, n, ts))):
  %Equal.sym(C.Letter, C.letter(i, n, ts), C.Mover{}, e) : M.Yes(C.suits(_, C.letter(j, n, ts)))
  {==}

def far_suits_mover(+i: Nat, +j: Nat, +n: Nat, +ts: +List<B.Tile>, +e: {C.letter(i, n, ts) == C.Far{} : C.Letter}, +f: {C.letter(j, n, ts) == C.Mover{} : C.Letter}) -> M.Yes(C.suits(C.letter(i, n, ts), C.letter(j, n, ts))):
  %Equal.sym(C.Letter, C.letter(i, n, ts), C.Far{}, e) : M.Yes(C.suits(_, C.letter(j, n, ts)))
  %Equal.sym(C.Letter, C.letter(j, n, ts), C.Mover{}, f) : M.Yes(C.suits(C.Far{}, _))
  {==}

def hands_of(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +i: Nat, +j: Nat, +m: M.Yes(meets2(ins, ts, item, i, j)), +s: M.Yes(C.suits(C.letter(i, n, ts), C.letter(j, n, ts)))) -> M.Yes(hands2(ins, ts, n, item, i, j)):
  M.joined(meets2(ins, ts, item, i, j), C.suits(C.letter(i, n, ts), C.letter(j, n, ts)), m, s)

# Among a list's own blocks and the phase conveyors outside, letters suit.
def own_own_suits(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +p: B.Tile, +ep: C.At(B.shift(tiles), i, p), +j: Nat, +v: C.Stop, +q: B.Tile, +eq: C.At(B.shift(tiles), j, q), +h: M.Yes(C.hopped(p, q, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))) -> M.Yes(C.suits(C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))):
  %Equal.sym(C.Letter, C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.block_letter(B.block_of(p)), C.own_letter(tiles, ins, outs, i, p, ep)) : M.Yes(C.suits(_, C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))))
  %Equal.sym(C.Letter, C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.block_letter(B.block_of(q)), C.own_letter(tiles, ins, outs, j, q, eq)) : M.Yes(C.suits(C.block_letter(B.block_of(p)), _))
  C.own_suits(p, q, C.ground(tiles, ins, outs), item, i, d, n, j, v, h)

def own_far_suits(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +p: B.Tile, +ep: C.At(B.shift(tiles), i, p), +j: Nat, +v: C.Stop, +q: B.Tile, +eq: C.At(C.ground(tiles, ins, outs), j, q), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +n0: Nat, +pi: P.Inlet, +ei: C.InAt(ins, n0, pi), +b: B.Block, +k: M.Yes(C.is_span(b)), +e: {C.far_tile(b, C.in_x(pi), C.in_y(pi), C.in_side(pi)) == q : B.Tile},
  +h: M.Yes(C.hopped(p, q, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))) -> M.Yes(C.suits(C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))):
  %Equal.sym(C.Letter, C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.block_letter(B.block_of(p)), C.own_letter(tiles, ins, outs, i, p, ep)) : M.Yes(C.suits(_, C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))))
  %Equal.sym(C.Letter, C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.Far{}, C.far_letter(tiles, ins, outs, j, q, eq, ge)) : M.Yes(C.suits(C.block_letter(B.block_of(p)), _))
  C.far_suits(tiles, ins, outs, w, p, i, ep, n0, pi, ei, b, k, item, d, n, j, v, (%Equal.sym(B.Tile, C.far_tile(b, C.in_x(pi), C.in_y(pi), C.in_side(pi)), q, e) : M.Yes(C.hopped(p, _, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, j, v))
    h))

# ---- Coal and sand, from the inlet on ----

# t is what an inlet for the item puts outside first.
def New(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +k: Nat, +t: B.Tile) -> Type:
  M.Yes(Nat.is_lt(k, C.low(tiles, ins, outs))) & (&n:Nat -> (&p:P.Inlet -> (C.InAt(ins, n, p) & (M.Yes(M.same_item(C.in_item(p), item)) & C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), t)))))

# What is known of an outside block that the item reaches: it is new there, or the block of the print
# next to it has a list back to an inlet, or the outside block has.
def Known(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +k: Nat, +t: B.Tile) -> Type:
  New(tiles, ins, outs, item, k, t) | (Stay(tiles, ins, outs, False{}, item, nook(tiles, t)) | (M.Yes(Nat.is_lt(k, C.low(tiles, ins, outs))) & Good2(tiles, ins, outs, False{}, item, k)))

def Coming(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +k: Nat, +t: B.Tile) -> Type:
  (C.At(B.shift(tiles), k, t) & (@h:M.Yes(C.alive(C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))) -> Good2(tiles, ins, outs, False{}, item, k))) | (M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)) & (Dead(outs, C.ground(tiles, ins, outs), t) | Known(tiles, ins, outs, item, k, t)))

def coming_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +k: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), k, t), g: Good2(tiles, ins, outs, False{}, item, k)) -> Coming(tiles, ins, outs, item, k, t):
  (+ks, h) = g
  +h2 = {h : M.Yes(good2(k <> ks, False{}, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))}
  Inl{(e, x => (ks, h2))}

def in_block_from(ins: +List<P.Inlet>, n: Nat, +p: P.Inlet, +ts: +List<B.Tile>, +item: M.Item, +k: Nat, +e: C.InAt(ins, n, p), +h: M.Yes(M.same_item(C.in_item(p), item) && C.in_here(C.find_at(ts, C.port_cell(C.in_x(p), C.in_y(p)), 0n), ts, B.back(C.in_side(p)), item, k))) -> M.Yes(C.in_block_at(ins, ts, item, k)):
  match ins n:
    case Nil{} +n:
      Empty.absurd(M.Yes(C.in_block_at(Nil{}, ts, item, k)), C.no_in(n, p, e))
    case Con{P.Inlet{+x, +y, +s, +it, +rate}, +r} 0n:
      C.or_l(M.same_item(it, item) && C.in_here(C.find_at(ts, C.port_cell(x, y), 0n), ts, B.back(s), item, k), C.in_block_at(r, ts, item, k), (%Equal.sym(P.Inlet, P.Inlet{x, y, s, it, rate}, p, C.inlet_eq(P.Inlet{x, y, s, it, rate}, p, e)) : M.Yes(M.same_item(C.in_item(_), item) && C.in_here(C.find_at(ts, C.port_cell(C.in_x(_), C.in_y(_)), 0n), ts, B.back(C.in_side(_)), item, k))
        h))
    case Con{P.Inlet{+x, +y, +s, +it, +rate}, +r} 1n++m:
      C.or_r(M.same_item(it, item) && C.in_here(C.find_at(ts, C.port_cell(x, y), 0n), ts, B.back(s), item, k), C.in_block_at(r, ts, item, k), in_block_from(r, m, p, ts, item, k, e, h))

def ext_rot(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +t: B.Tile, x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), t)) -> M.Both({nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, {B.rot_of(t) == B.back(C.in_side(p)) : Game.Rot}):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (kb, +e) = z1
      (nook_in(tiles, ins, outs, w, n, p, ep, C.G1{}, b, B.back(C.in_side(p)), None{}, t, e), (%e : {B.rot_of(_) == B.back(C.in_side(p)) : Game.Rot}
        rot_out(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}), b, B.back(C.in_side(p)), None{})))
    case Inr{z}:
      (+b, z1) = z
      (kb, +e) = z1
      (nook_in(tiles, ins, outs, w, n, p, ep, C.G2{}, b, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, t, e), (%e : {B.rot_of(_) == B.back(C.in_side(p)) : Game.Rot}
        rot_out(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), b, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))})))

# The first block of the print has a list of its own.
def first_good(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +j: Nat, +u: B.Tile, +eu: C.At(B.shift(tiles), j, u), +o: M.Yes(C.over_link(u, C.port_cell(C.in_x(p), C.in_y(p)))), +m: {C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter},
  +c: M.Yes(C.is_span(B.block_of(u)) || C.takes(u, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item))) -> Good2(tiles, ins, outs, False{}, item, j):
  (Nil{}, M.joined(C.in_block_at(ins, C.ground(tiles, ins, outs), item, j), C.is_mover(C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))), in_block_from(ins, n, p, C.ground(tiles, ins, outs), item, j, ep, M.joined(M.same_item(C.in_item(p), item), C.in_here(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.ground(tiles, ins, outs), B.back(C.in_side(p)), item, j), si,
    (%Equal.sym(Maybe<&2, B.Spot>, C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), Some{B.Spot{j, u}}, C.found_at(C.ground(tiles, ins, outs), j, u, C.port_cell(C.in_x(p), C.in_y(p)), C.in_site(tiles, ins, outs, j, u, eu), o, C.world_apart(tiles, ins, outs, w))) : M.Yes(C.in_here(_, C.ground(tiles, ins, outs), B.back(C.in_side(p)), item, j))
      M.joined(Nat.is_eq(j, j), C.is_span(B.block_of(u)) || C.takes(u, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item), C.nat_same(j), c)))), (%Equal.sym(C.Letter, C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.Mover{}, m) : M.Yes(C.is_mover(_))
        {==})))

def first_lands(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +lt: M.Yes(Nat.is_lt(k, C.low(tiles, ins, outs))), +t: B.Tile, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +j: Nat, +u: B.Tile, +eu: C.At(B.shift(tiles), j, u), +o: M.Yes(C.over_link(u, nook(tiles, t))), +m: {C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter},
  c: M.Yes(C.is_span(B.block_of(u)) || C.takes(u, C.ground(tiles, ins, outs), B.rot_of(t), True{}, item)) | M.Yes(Nat.is_le(C.low(tiles, ins, outs), k)), x: M.Both({nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, {B.rot_of(t) == B.back(C.in_side(p)) : Game.Rot})) -> Good2(tiles, ins, outs, False{}, item, j):
  match c:
    case Inl{+tk}:
      (+nk, ro) = x
      first_good(tiles, ins, outs, w, item, n, p, ep, si, j, u, eu, (%nk : M.Yes(C.over_link(u, _))
        o), m, (%ro : M.Yes(C.is_span(B.block_of(u)) || C.takes(u, C.ground(tiles, ins, outs), _, True{}, item))
          tk))
    case Inr{+hi}:
      C.off(k, C.low(tiles, ins, outs), Good2(tiles, ins, outs, False{}, item, j), lt, hi)

# From an outside block into the print.
def in_lands(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)),
  q: Known(tiles, ins, outs, item, k, t), +eu: C.At(B.shift(tiles), j, u), +o: M.Yes(C.over_link(u, nook(tiles, t))), +m: {C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter}, c: M.Yes(C.is_span(B.block_of(u)) || C.takes(u, C.ground(tiles, ins, outs), B.rot_of(t), True{}, item)) | M.Yes(Nat.is_le(C.low(tiles, ins, outs), k))) -> Good2(tiles, ins, outs, False{}, item, j):
  match q:
    case Inl{z}:
      (+lt, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, z3) = z2
      (+si, x) = z3
      first_lands(tiles, ins, outs, w, item, k, lt, t, n, p, ep, si, j, u, eu, o, m, c, ext_rot(tiles, ins, outs, w, n, p, ep, t, x))
    case Inr{Inl{z}}:
      stay_at(tiles, ins, outs, w, False{}, item, nook(tiles, t), j, u, C.in_site(tiles, ins, outs, j, u, eu), o, z)
    case Inr{Inr{z}}:
      (lt, g) = z
      good_cons2(tiles, ins, outs, False{}, item, j, k, hands_of(ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, k, j, meet_hop(tiles, ins, outs, w, item, k, d, n1, t, et, j, v, ev, u, C.in_site(tiles, ins, outs, j, u, eu), h), far_suits_mover(k, j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), C.far_letter(tiles, ins, outs, k, t, et, ge), m)), mover_alive_at(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), m), g)

# From the feed on to the first outside block of the same inlet.
def in_slides(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +k: Nat, +t: B.Tile, +j: Nat, +u: B.Tile, +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +nk: {nook(tiles, u) == nook(tiles, t) : Game.Link}, +hi: M.Yes(Nat.is_le(C.low(tiles, ins, outs), k)), q: Known(tiles, ins, outs, item, k, t)) -> Coming(tiles, ins, outs, item, j, u):
  match q:
    case Inl{z}:
      (+lt, z0) = z
      C.off(k, C.low(tiles, ins, outs), Coming(tiles, ins, outs, item, j, u), lt, hi)
    case Inr{Inl{z}}:
      Inr{(ge, Inr{Inr{Inl{(%Equal.sym(Game.Link, nook(tiles, u), nook(tiles, t), nk) : Stay(tiles, ins, outs, False{}, item, _)
        z)}}})}
    case Inr{Inr{z}}:
      (+lt, g) = z
      C.off(k, C.low(tiles, ins, outs), Coming(tiles, ins, outs, item, j, u), lt, hi)

def crossed_spans(t: B.Tile, -k: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +rate: Rate.Rate, +h: M.Yes(C.crossed_at(Some{B.Spot{k, t}}, x, y, s, rate))) -> M.Yes(C.is_span(B.block_of(t))):
  match t:
    case B.Tile{b, tx, ty, rot, set, +to, ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(M.Yes(C.is_span(B.Smelter{})), M.clash(h))
        case B.Node{}:
          Empty.absurd(M.Yes(C.is_span(B.Node{})), M.clash(h))
        case B.Conveyor{}:
          Empty.absurd(M.Yes(C.is_span(B.Conveyor{})), M.clash(h))
        case B.Titanium{}:
          Empty.absurd(M.Yes(C.is_span(B.Titanium{})), M.clash(h))
        case B.Armored{}:
          Empty.absurd(M.Yes(C.is_span(B.Armored{})), M.clash(h))
        case B.Plastanium{}:
          Empty.absurd(M.Yes(C.is_span(B.Plastanium{})), M.clash(h))
        case B.Junction{}:
          Empty.absurd(M.Yes(C.is_span(B.Junction{})), M.clash(h))
        case B.Bridge{}:
          Empty.absurd(M.Yes(C.is_span(B.Bridge{})), M.clash(h))
        case B.Sorter{}:
          Empty.absurd(M.Yes(C.is_span(B.Sorter{})), M.clash(h))
        case B.Inverted{}:
          Empty.absurd(M.Yes(C.is_span(B.Inverted{})), M.clash(h))
        case B.Router{}:
          Empty.absurd(M.Yes(C.is_span(B.Router{})), M.clash(h))
        case B.Distributor{}:
          Empty.absurd(M.Yes(C.is_span(B.Distributor{})), M.clash(h))
        case B.Overflow{}:
          Empty.absurd(M.Yes(C.is_span(B.Overflow{})), M.clash(h))
        case B.Underflow{}:
          Empty.absurd(M.Yes(C.is_span(B.Underflow{})), M.clash(h))
        case B.Unloader{}:
          Empty.absurd(M.Yes(C.is_span(B.Unloader{})), M.clash(h))
        case B.Driver{}:
          Empty.absurd(M.Yes(C.is_span(B.Driver{})), M.clash(h))
        case B.Void{}:
          Empty.absurd(M.Yes(C.is_span(B.Void{})), M.clash(h))
        case B.Phase{}:
          {==}

def cross_spans(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +k: Nat, +c: Cross(tiles, ins, outs, n, p, k), +i: Nat, +t: B.Tile, +a: Host(tiles, ins, outs, C.port_cell(C.in_x(p), C.in_y(p)), i, t)) -> M.Yes(C.is_span(B.block_of(t))):
  (ep, r) = c
  (+cr, hk) = r
  (+e, r1) = a
  (+o, m) = r1
  crossed_spans(t, i, C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p), (%C.found_at(C.ground(tiles, ins, outs), i, t, C.port_cell(C.in_x(p), C.in_y(p)), C.in_site(tiles, ins, outs, i, t, e), o, C.world_apart(tiles, ins, outs, w)) : M.Yes(C.crossed_at(_, C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)))
    cr))

# The host of a crossed inlet has a list when the item is outside it, unless only the outside block has.
def cross_good(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +n: Nat, +p: P.Inlet, +k: Nat, +c: Cross(tiles, ins, outs, n, p, k), +n0: Nat, +p0: P.Inlet, +ep: C.InAt(ins, n0, p0), +si: M.Yes(M.same_item(C.in_item(p0), item)), +same: {C.port_cell(C.in_x(p0), C.in_y(p0)) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +i: Nat, +t: B.Tile, +a: Host(tiles, ins, outs, C.port_cell(C.in_x(p), C.in_y(p)), i, t)) -> Good2(tiles, ins, outs, False{}, item, i):
  (+e, r1) = a
  (+o, +m) = r1
  first_good(tiles, ins, outs, w, item, n0, p0, ep, si, i, t, e, (%Equal.sym(Game.Link, C.port_cell(C.in_x(p0), C.in_y(p0)), C.port_cell(C.in_x(p), C.in_y(p)), same) : M.Yes(C.over_link(t, _))
    o), m, C.or_l(C.is_span(B.block_of(t)), C.takes(t, C.ground(tiles, ins, outs), B.back(C.in_side(p0)), True{}, item), cross_spans(tiles, ins, outs, w, n, p, k, c, i, t, (e, (o, m)))))

# Host j, beside a crossed inlet p, has the item from p's host i, or from the block k outside p.
def leap_host(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +n: Nat, +p: P.Inlet, +k: Nat, +c: Cross(tiles, ins, outs, n, p, k), +j: Nat, +u: B.Tile, +l: Game.Link, +b: Host(tiles, ins, outs, l, j, u), +bs: M.Yes(beside(u, C.port_cell(C.in_x(p), C.in_y(p)))), +i: Nat, +t: B.Tile, +a: Host(tiles, ins, outs, C.port_cell(C.in_x(p), C.in_y(p)), i, t), g: Good2(tiles, ins, outs, False{}, item, i)) -> Good2(tiles, ins, outs, False{}, item, j):
  (+eu, r) = b
  (o, +m) = r
  (e, r1) = a
  (o1, +m1) = r1
  good_cons2(tiles, ins, outs, False{}, item, j, i, hands_of(ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, i, j, leap_meets(tiles, ins, outs, item, i, j, u, C.in_site(tiles, ins, outs, j, u, eu), leap_near(tiles, ins, outs, w, n, p, k, c, i, t, (e, (o1, m1)), u, bs)), mover_suits(i, j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), m1)), mover_alive_at(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), m), g)

def leap_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +n: Nat, +p: P.Inlet, +k: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +c: Cross(tiles, ins, outs, n, p, k), +j: Nat, +u: B.Tile, +l: Game.Link, +b: Host(tiles, ins, outs, l, j, u), +bs: M.Yes(beside(u, C.port_cell(C.in_x(p), C.in_y(p)))), g: Good2(tiles, ins, outs, False{}, item, k)) -> Good2(tiles, ins, outs, False{}, item, j):
  (+eu, r) = b
  (o, +m) = r
  good_cons2(tiles, ins, outs, False{}, item, j, k, hands_of(ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, k, j, leap_meets(tiles, ins, outs, item, k, j, u, C.in_site(tiles, ins, outs, j, u, eu), leap_far(tiles, ins, outs, n, p, k, c, u, bs)), far_suits_mover(k, j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), C.far_letter(tiles, ins, outs, k, t, et, ge), m)), mover_alive_at(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), m), g)

def leap_first(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +n: Nat, +p: P.Inlet, +k: Nat, +c: Cross(tiles, ins, outs, n, p, k), +j: Nat, +u: B.Tile, +l: Game.Link, +b: Host(tiles, ins, outs, l, j, u), +bs: M.Yes(beside(u, C.port_cell(C.in_x(p), C.in_y(p)))), +n0: Nat, +p0: P.Inlet, +ep: C.InAt(ins, n0, p0), +si: M.Yes(M.same_item(C.in_item(p0), item)), +same: {C.port_cell(C.in_x(p0), C.in_y(p0)) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link},
  x: Hosted(tiles, ins, outs, C.port_cell(C.in_x(p), C.in_y(p)))) -> Good2(tiles, ins, outs, False{}, item, j):
  (+i, x1) = x
  (+t, a0) = x1
  +a = {a0 : Host(tiles, ins, outs, C.port_cell(C.in_x(p), C.in_y(p)), i, t)}
  leap_host(tiles, ins, outs, w, item, n, p, k, c, j, u, l, b, bs, i, t, a, cross_good(tiles, ins, outs, w, item, n, p, k, c, n0, p0, ep, si, same, i, t, a))

def leap_new(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +n: Nat, +p: P.Inlet, +ep1: C.InAt(ins, n, p), +k: Nat, +t: B.Tile, +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +c: Cross(tiles, ins, outs, n, p, k), +j: Nat, +u: B.Tile, +l: Game.Link, +b: Host(tiles, ins, outs, l, j, u), +bs: M.Yes(beside(u, C.port_cell(C.in_x(p), C.in_y(p)))), +n0: Nat, +p0: P.Inlet, +ep: C.InAt(ins, n0, p0), +si: M.Yes(M.same_item(C.in_item(p0), item)),
  x: M.Both({nook(tiles, t) == C.port_cell(C.in_x(p0), C.in_y(p0)) : Game.Link}, {B.rot_of(t) == B.back(C.in_side(p0)) : Game.Rot})) -> Good2(tiles, ins, outs, False{}, item, j):
  (+nk0, ro) = x
  leap_first(tiles, ins, outs, w, item, n, p, k, c, j, u, l, b, bs, n0, p0, ep, si, (%nk0 : {_ == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}
    nk), host_in(tiles, ins, outs, w, n, p, ep1, C.port_cell(C.in_x(p), C.in_y(p)), {==}))

def leap_stay(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +n: Nat, +p: P.Inlet, +k: Nat, +c: Cross(tiles, ins, outs, n, p, k), +j: Nat, +u: B.Tile, +l: Game.Link, +b: Host(tiles, ins, outs, l, j, u), +bs: M.Yes(beside(u, C.port_cell(C.in_x(p), C.in_y(p)))), h: Stay(tiles, ins, outs, False{}, item, C.port_cell(C.in_x(p), C.in_y(p)))) -> Good2(tiles, ins, outs, False{}, item, j):
  (+i, h1) = h
  (+t, h2) = h1
  (+a, g) = h2
  leap_host(tiles, ins, outs, w, item, n, p, k, c, j, u, l, b, bs, i, t, a, g)

def leap_known(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +n: Nat, +p: P.Inlet, +ep1: C.InAt(ins, n, p), +k: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +c: Cross(tiles, ins, outs, n, p, k), +j: Nat, +u: B.Tile, +l: Game.Link, +b: Host(tiles, ins, outs, l, j, u), +bs: M.Yes(beside(u, C.port_cell(C.in_x(p), C.in_y(p)))), q: Known(tiles, ins, outs, item, k, t)) -> Good2(tiles, ins, outs, False{}, item, j):
  match q:
    case Inl{z}:
      (lt, z0) = z
      (+n0, z1) = z0
      (+p0, z2) = z1
      (+ep, z3) = z2
      (+si, x) = z3
      leap_new(tiles, ins, outs, w, item, n, p, ep1, k, t, nk, c, j, u, l, b, bs, n0, p0, ep, si, ext_rot(tiles, ins, outs, w, n0, p0, ep, t, x))
    case Inr{Inl{z}}:
      leap_stay(tiles, ins, outs, w, item, n, p, k, c, j, u, l, b, bs, (%nk : Stay(tiles, ins, outs, False{}, item, _)
        z))
    case Inr{Inr{z}}:
      (lt, g) = z
      leap_out(tiles, ins, outs, w, item, n, p, k, t, et, ge, c, j, u, l, b, bs, g)

def host_over(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +l: Game.Link, +i: Nat, +t: B.Tile, a: Host(tiles, ins, outs, l, i, t)) -> M.Yes(C.over_link(t, l)):
  (e, r) = a
  (o, m) = r
  o

def in_leaps(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +n: Nat, +p: P.Inlet, +ep1: C.InAt(ins, n, p), +k: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +c: Cross(tiles, ins, outs, n, p, k), +j: Nat, +gj: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +u: B.Tile,
  near: Near(nook(tiles, t), nook(tiles, u)), q: Known(tiles, ins, outs, item, k, t), x: Hosted(tiles, ins, outs, nook(tiles, u))) -> Coming(tiles, ins, outs, item, j, u):
  (+i, x1) = x
  (+z, a0) = x1
  +a = {a0 : Host(tiles, ins, outs, nook(tiles, u), i, z)}
  Inr{(gj, Inr{Inr{Inl{(i, (z, (a, leap_known(tiles, ins, outs, w, item, n, p, ep1, k, t, et, ge, nk, c, i, z, nook(tiles, u), a, beside_near(z, C.port_cell(C.in_x(p), C.in_y(p)), nook(tiles, u), host_over(tiles, ins, outs, nook(tiles, u), i, z, a), (%nk : Near(_, nook(tiles, u))
    near)), q))))}}})}

def in_moves(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), q: Known(tiles, ins, outs, item, k, t), m: Moves(tiles, ins, outs, item, k, t, j, u)) -> Coming(tiles, ins, outs, item, j, u):
  match m:
    case Inl{z}:
      (+eu, z1) = z
      (+o, z2) = z1
      (+ml, c) = z2
      coming_own(tiles, ins, outs, item, j, u, eu, in_lands(tiles, ins, outs, w, item, k, d, n1, t, et, ge, j, v, ev, u, h, q, eu, o, ml, c))
    case Inr{Inl{z}}:
      (x, z1) = z
      (gj, y) = x
      (+nk, hi) = z1
      in_slides(tiles, ins, outs, item, k, t, j, u, gj, nk, hi, q)
    case Inr{Inr{z}}:
      (+n, z1) = z
      (+p, z2) = z1
      (+ep, z3) = z2
      (+cr, z4) = z3
      (+hk, z5) = z4
      (+nk, z6) = z5
      (x, near) = z6
      (gj, y) = x
      in_leaps(tiles, ins, outs, w, item, n, p, ep, k, t, et, ge, nk, (ep, (cr, hk)), j, gj, u, near, q, host(tiles, ins, outs, w, j, u, y))

def void_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +t: B.Tile, +h: M.Yes(C.is_void(B.block_of(t))), +x: Nat, +y: Nat, +d: Game.Rot, z: C.Ext(x, y, d, t)) -> Empty:
  match z:
    case Inl{z}:
      (+b, z1) = z
      (+k, e) = z1
      C.not_void(C.is_void(B.block_of(t)), C.in_solid(b, k, x, y, d, t, e), h)
    case Inr{z}:
      (+b, z1) = z
      (+k, e) = z1
      C.not_void(C.is_void(B.block_of(t)), C.far_solid(b, k, x, y, d, t, e), h)

def void_rest(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +j: Nat, +t: B.Tile, +h: M.Yes(C.is_void(B.block_of(t))), x: Rest(tiles, ins, outs, j, t)) -> Dead(outs, C.ground(tiles, ins, outs), t):
  match x:
    case Inl{z}:
      (lt, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (ep, +e) = z2
      Empty.absurd(Dead(outs, C.ground(tiles, ins, outs), t), void_ext(tiles, ins, outs, t, h, C.in_x(p), C.in_y(p), C.in_side(p), C.ext_ways(p, B.shift(tiles), t, e)))
    case Inr{Inl{z}}:
      z
    case Inr{Inr{z}}:
      (hi, z0) = z
      Empty.absurd(Dead(outs, C.ground(tiles, ins, outs), t), C.not_void(C.is_void(B.block_of(t)), C.is_conveyor_supply(t, tiles, ins, outs, z0), h))

# What is void outside belongs to an outlet.
def void_dead(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +j: Nat, +u: B.Tile, +h: M.Yes(C.is_void(B.block_of(u))), x: Sort(tiles, ins, outs, j, u)) -> M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)) & Dead(outs, C.ground(tiles, ins, outs), u):
  match x:
    case Inl{+e}:
      Empty.absurd(M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)) & Dead(outs, C.ground(tiles, ins, outs), u), C.own_sink(tiles, ins, outs, w, j, u, e, h))
    case Inr{z}:
      (ge, y) = z
      (ge, void_rest(tiles, ins, outs, w, j, u, h, y))

def in_own_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +k: Nat, +j: Nat, +u: B.Tile, +eu: C.At(B.shift(tiles), j, u), +hs: M.Yes(hands2(ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, k, j)), g: Good2(tiles, ins, outs, False{}, item, k)) -> Coming(tiles, ins, outs, item, j, u):
  (+ks, h) = g
  +h2 = {h : M.Yes(good2(k <> ks, False{}, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))}
  Inl{(eu, x => good_cons2(tiles, ins, outs, False{}, item, j, k, hs, x, (ks, h2)))}

def pushed_over(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +eo: C.At(B.shift(tiles), k, t), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +b: B.Block, +kb: M.Yes(B.is_belt(b)), +e: {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == u : B.Tile},
  +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v))) -> C.Pushes(t, C.in_x(p), C.in_y(p), C.G1{}):
  +far = {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}
  C.push_of(tiles, ins, outs, w, k, d, n1, t, eo, item, n, p, ep, b, kb, v, (%Equal.sym(Nat, C.at_of(v), j, ev) : C.At(C.ground(tiles, ins, outs), _, far)
    (%Equal.sym(B.Tile, far, u, e) : C.At(C.ground(tiles, ins, outs), j, _)
      eu)), (%Equal.sym(Nat, C.at_of(v), j, ev) : M.Yes(C.hopped(t, far, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, _, v))
    (%Equal.sym(B.Tile, far, u, e) : M.Yes(C.hopped(t, _, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v))
      h)))

def in_push(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +t: B.Tile, +eo: C.At(B.shift(tiles), k, t), la: @h:M.Yes(C.alive(C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))) -> Good2(tiles, ins, outs, False{}, item, k), +j: Nat, +gj: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +u: B.Tile, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +nk: {nook(tiles, u) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, x: C.Pushes(t, C.in_x(p), C.in_y(p), C.G1{})) -> Coming(tiles, ins, outs, item, j, u):
  (a, r) = x
  (b, o0) = r
  +o = {o0 : M.Yes(C.over_link(t, C.port_cell(C.in_x(p), C.in_y(p))))}
  Inr{(gj, Inr{Inr{Inl{stay_go(tiles, ins, outs, w, False{}, item, nook(tiles, u), k, t, C.in_site(tiles, ins, outs, k, t, eo), (%Equal.sym(Game.Link, nook(tiles, u), C.port_cell(C.in_x(p), C.in_y(p)), nk) : M.Yes(C.over_link(t, _))
    o), la(mover_alive_at(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), port_moves(tiles, ins, outs, w, C.in_x(p), C.in_y(p), C.in_side(p), k, t, C.in_site(tiles, ins, outs, k, t, eo), o, C.in_port(ins, n, tiles, B.bounds(tiles), p, ep, C.world_ins(tiles, ins, outs, w))))), host_in(tiles, ins, outs, w, n, p, ep, nook(tiles, u), nk))}}})}

def in_own_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +eo: C.At(B.shift(tiles), k, t), la: @h:M.Yes(C.alive(C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))) -> Good2(tiles, ins, outs, False{}, item, k), +j: Nat, +lj: M.Yes(Nat.is_lt(j, C.low(tiles, ins, outs))), +gj: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u),
  +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), u)) -> Coming(tiles, ins, outs, item, j, u):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (+kb, +e) = z1
      in_push(tiles, ins, outs, w, item, k, t, eo, la, j, gj, u, n, p, ep, nook_in(tiles, ins, outs, w, n, p, ep, C.G1{}, b, B.back(C.in_side(p)), None{}, u, e), pushed_over(tiles, ins, outs, w, item, k, d, n1, t, eo, j, v, ev, u, eu, n, p, ep, b, kb, e, h))
    case Inr{z}:
      (+b, z1) = z
      (+kb, +e) = z1
      +su = {own_far_suits(tiles, ins, outs, w, item, k, d, n1, t, eo, j, v, u, eu, gj, n, p, ep, b, kb, e, h) : M.Yes(C.suits(C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))))}
      Inr{(gj, Inr{Inr{Inr{(lj, good_cons2(tiles, ins, outs, False{}, item, j, k, hands_of(ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, k, j, meet_hop(tiles, ins, outs, w, item, k, d, n1, t, C.in_site(tiles, ins, outs, k, t, eo), j, v, ev, u, eu, h), su), far_alive_at(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), C.far_letter(tiles, ins, outs, j, u, eu, gj)), la(C.giver_alive(C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), su))))}}})}

def in_own_rest(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +eo: C.At(B.shift(tiles), k, t), la: @h:M.Yes(C.alive(C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))) -> Good2(tiles, ins, outs, False{}, item, k), +j: Nat, +gj: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u),
  +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), x: Rest(tiles, ins, outs, j, u)) -> Coming(tiles, ins, outs, item, j, u):
  match x:
    case Inl{z}:
      (+lj, z0) = z
      (+n, z1) = z0
      (+p, z2) = z1
      (+ep, +e) = z2
      in_own_ext(tiles, ins, outs, w, item, k, d, n1, t, eo, la, j, lj, gj, v, ev, u, eu, h, n, p, ep, C.ext_ways(p, B.shift(tiles), u, e))
    case Inr{Inl{z}}:
      Inr{(gj, Inl{z})}
    case Inr{Inr{z}}:
      (hi, z0) = z
      Empty.absurd(Coming(tiles, ins, outs, item, j, u), C.own_supply(tiles, ins, outs, w, k, t, eo, u, z0, item, d, n1, j, v, eu, ev, h))

def in_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +eo: C.At(B.shift(tiles), k, t), la: @h:M.Yes(C.alive(C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))) -> Good2(tiles, ins, outs, False{}, item, k), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u),
  +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), x: Sort(tiles, ins, outs, j, u)) -> Coming(tiles, ins, outs, item, j, u):
  match x:
    case Inl{+e}:
      +su = {own_own_suits(tiles, ins, outs, item, k, d, n1, t, eo, j, v, u, e, h) : M.Yes(C.suits(C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))))}
      in_own_own(tiles, ins, outs, item, k, j, u, e, hands_of(ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, k, j, meet_hop(tiles, ins, outs, w, item, k, d, n1, t, C.in_site(tiles, ins, outs, k, t, eo), j, v, ev, u, eu, h), su), la(C.giver_alive(C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), su)))
    case Inr{z}:
      (+gj, y) = z
      in_own_rest(tiles, ins, outs, w, item, k, d, n1, t, eo, la, j, gj, v, ev, u, eu, h, y)

def dead_come(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +j: Nat, +u: B.Tile, x: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)) & Dead(outs, C.ground(tiles, ins, outs), u)) -> Coming(tiles, ins, outs, item, j, u):
  (ge, y) = x
  Inr{(ge, Inl{y})}

# Behind an outlet nothing comes back.
def dead_next(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +j: Nat, +v: C.Stop, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), q: Dead(outs, C.ground(tiles, ins, outs), t), x: Sort(tiles, ins, outs, j, u)) -> Coming(tiles, ins, outs, item, j, u):
  match q:
    case Inl{z}:
      dead_come(tiles, ins, outs, item, j, u, void_dead(tiles, ins, outs, w, j, u, C.from_out_belt(tiles, ins, outs, w, t, z, item, k, d, n1, j, v, u, eu, h), x))
    case Inr{z}:
      Empty.absurd(Coming(tiles, ins, outs, item, j, u), C.from_void(t, C.ground(tiles, ins, outs), outs, z, item, k, d, n1, j, v, u, h))

def in_rest_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), q: Known(tiles, ins, outs, item, k, t), r: Rest(tiles, ins, outs, k, t)) -> Coming(tiles, ins, outs, item, j, u):
  match r:
    case Inl{y}:
      in_moves(tiles, ins, outs, w, item, k, d, n1, t, et, ge, j, v, ev, u, h, q, moves(tiles, ins, outs, w, item, k, d, n1, t, et, j, v, ev, u, eu, h, Inl{y}))
    case Inr{Inl{y}}:
      dead_next(tiles, ins, outs, w, item, k, d, n1, t, j, v, u, eu, h, y, kind(tiles, ins, outs, w, j, u, eu))
    case Inr{Inr{y}}:
      in_moves(tiles, ins, outs, w, item, k, d, n1, t, et, ge, j, v, ev, u, h, q, moves(tiles, ins, outs, w, item, k, d, n1, t, et, j, v, ev, u, eu, h, Inr{y}))

def in_rest(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), q: Known(tiles, ins, outs, item, k, t), x: Sort(tiles, ins, outs, k, t)) -> Coming(tiles, ins, outs, item, j, u):
  match x:
    case Inl{+e}:
      C.off(k, B.tlen(B.shift(tiles)), Coming(tiles, ins, outs, item, j, u), C.at_short(B.shift(tiles), k, t, e), ge)
    case Inr{y}:
      (g0, r) = y
      in_rest_go(tiles, ins, outs, w, item, k, d, n1, t, et, ge, j, v, ev, u, eu, h, q, r)

def in_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), q: Dead(outs, C.ground(tiles, ins, outs), t) | Known(tiles, ins, outs, item, k, t)) -> Coming(tiles, ins, outs, item, j, u):
  match q:
    case Inl{z}:
      dead_next(tiles, ins, outs, w, item, k, d, n1, t, j, v, u, eu, h, z, kind(tiles, ins, outs, w, j, u, eu))
    case Inr{z}:
      in_rest(tiles, ins, outs, w, item, k, d, n1, t, et, ge, j, v, ev, u, eu, h, z, kind(tiles, ins, outs, w, k, t, et))

# One step of coal or sand.
def in_step(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), q: Coming(tiles, ins, outs, item, k, t)) -> Coming(tiles, ins, outs, item, j, u):
  match q:
    case Inl{z}:
      (+eo, la) = z
      in_own(tiles, ins, outs, w, item, k, d, n1, t, eo, la, j, v, ev, u, eu, h, kind(tiles, ins, outs, w, j, u, eu))
    case Inr{z}:
      (+ge, y) = z
      in_out(tiles, ins, outs, w, item, k, d, n1, t, et, ge, j, v, ev, u, eu, h, y)

def in_first(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +b: C.Stop, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), C.at_of(b), t), h: C.Fresh(tiles, ins, outs, item, b)) -> Coming(tiles, ins, outs, item, C.at_of(b), t):
  (+n, h1) = h
  (+p, h2) = h1
  (+c, h3) = h2
  (+q, h4) = h3
  (+e, h5) = h4
  (+si, h6) = h5
  (+eq, h7) = h6
  (+a, h8) = h7
  (+lt, h9) = h8
  (+ge, s0) = h9
  +sa = {s0 : M.Yes(C.same_stop(C.arrive(B.block_of(q), c, B.back(C.in_side(p)), 0n), b))}
  +cb = {C.stop_at(B.block_of(q), c, B.back(C.in_side(p)), 0n, b, sa) : {C.at_of(b) == c : Nat}}
  +qt = {C.at_same(C.ground(tiles, ins, outs), c, q, t, a, (%cb : C.At(C.ground(tiles, ins, outs), _, t)
    et)) : {q == t : B.Tile}}
  %Equal.sym(Nat, C.at_of(b), c, cb) : Coming(tiles, ins, outs, item, _, t)
  Inr{(ge, Inr{Inl{(lt, (n, (p, (e, (si, C.ext_ways(p, B.shift(tiles), t, (%qt : {C.ext_in(B.shift(tiles), p) == Some{_} : Maybe<&2, B.Tile>}
    eq)))))))}})}

def in_start(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +b: C.Stop, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), C.at_of(b), t), h: C.Begin(tiles, ins, outs, item, b)) -> Coming(tiles, ins, outs, item, C.at_of(b), t):
  match h:
    case Inl{z}:
      (+en, l0) = z
      +lt = {l0 : M.Yes(Nat.is_lt(C.at_of(b), B.tlen(B.shift(tiles))))}
      Inl{(C.low_at(B.shift(tiles), C.at_of(b), C.rim_of(tiles, ins, outs), t, et, lt), x => (Nil{}, C.good_end(False{}, tiles, ins, outs, w, item, b, en)))}
    case Inr{f}:
      in_first(tiles, ins, outs, item, b, t, et, f)

def in_walk(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +l: C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, r)) -> Coming(tiles, ins, outs, item, i, t):
  match r:
    case Nil{}:
      in_start(tiles, ins, outs, w, item, C.Stop{i, d, n}, t, e, C.begins(tiles, ins, outs, w, item, C.Stop{i, d, n}, l))
    case Con{C.Stop{+j, +d2, +n2}, +r1}:
      +a = {C.Stop{i, d, n} : C.Stop}
      +b = {C.Stop{j, d2, n2} : C.Stop}
      +h = {C.live_step(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, b, r1, l) : M.Yes(C.step(C.ground(tiles, ins, outs), item, b, a))}
      +lb = {C.live_rest(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, b, r1, l) : C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, b, r1)}
      C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), C.ground(tiles, ins, outs), j, item, {==}, C.step_from(C.ground(tiles, ins, outs), item, b, a, h), Coming(tiles, ins, outs, item, i, t), +q => +eq => in_step(tiles, ins, outs, w, item, j, d2, n2, q, eq, i, a, {==}, t, e, C.step_hop(C.ground(tiles, ins, outs), item, b, a, q, t, eq, e, h), in_walk(r1, tiles, ins, outs, w, item, j, d2, n2, q, eq, lb)))

# ---- Silicon, from the outlet back ----

# t is at an outlet's cell and hands on to nothing in the print.
def End(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile) -> Type:
  &n:Nat -> (&o:P.Outlet -> (C.OutAt(outs, n, o) & ({nook(tiles, t) == C.port_cell(C.out_x(o), C.out_y(o)) : Game.Link} & (Dead(outs, C.ground(tiles, ins, outs), t) | M.Yes(Nat.is_le(C.low(tiles, ins, outs), k))))))

# What is known of a block that the silicon has reached: the outlet is behind it, or the block of the
# print next to it has a list to an outlet, and so has it, if it is a bridge.
def Passing(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile) -> Type:
  End(tiles, ins, outs, k, t) | (Stay(tiles, ins, outs, True{}, M.Silicon{}, nook(tiles, t)) & (Good2(tiles, ins, outs, True{}, M.Silicon{}, k) | ({C.is_span(B.block_of(t)) == False{} : Bool} | M.Yes(Nat.is_le(C.low(tiles, ins, outs), k)))))

def Going(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile) -> Type:
  (C.At(B.shift(tiles), k, t) & Good2(tiles, ins, outs, True{}, M.Silicon{}, k)) | (M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)) & Passing(tiles, ins, outs, k, t))

def dead_end(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +t: B.Tile, x: Dead(outs, C.ground(tiles, ins, outs), t)) -> End(tiles, ins, outs, k, t):
  match x:
    case Inl{z}:
      (+n, z1) = z
      (+o, z2) = z1
      (+eo, z3) = z2
      (+e, z4) = z3
      (n, (o, (eo, (nook_out(tiles, ins, outs, w, n, o, eo, C.G1{}, B.Conveyor{}, C.out_side(o), None{}, t, belt_is(o, t, e)), Inl{Inl{(n, (o, (eo, (e, z4))))}}))))
    case Inr{z}:
      (+n, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (+eo, e0) = z3
      +e = {e0 : {C.void_tile(o, g) == t : B.Tile}}
      (n, (o, (eo, (nook_out(tiles, ins, outs, w, n, o, eo, g, B.Void{}, C.out_side(o), None{}, t, void_is(o, g, t, e)), Inl{Inr{(n, (o, (g, (eo, e))))}}))))

def last_good(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +a: C.Stop, +g: M.Yes(C.leaves(outs, C.ground(tiles, ins, outs), a))) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, C.at_of(a)):
  +x = {C.good_end(True{}, tiles, ins, outs, w, M.Silicon{}, a, g) : M.Yes(C.out_block_at(outs, C.ground(tiles, ins, outs), C.at_of(a)) && C.is_mover(C.letter(C.at_of(a), B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))))}
  (Nil{}, M.joined(port2(True{}, ins, outs, C.ground(tiles, ins, outs), M.Silicon{}, C.at_of(a)), C.is_mover(C.letter(C.at_of(a), B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))), C.or_l(C.out_block_at(outs, C.ground(tiles, ins, outs), C.at_of(a)), outlet_on(outs, C.ground(tiles, ins, outs), C.at_of(a)) && crossed_near(ins, C.ground(tiles, ins, outs), List.get(&2, B.Tile, C.ground(tiles, ins, outs), C.at_of(a))), M.left(C.out_block_at(outs, C.ground(tiles, ins, outs), C.at_of(a)), C.is_mover(C.letter(C.at_of(a), B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))), x)),
    M.right(C.out_block_at(outs, C.ground(tiles, ins, outs), C.at_of(a)), C.is_mover(C.letter(C.at_of(a), B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))), x)))

def let_leaves(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +n0: Nat, +o: P.Outlet, +eo: C.OutAt(outs, n0, o), h: C.Lets(t, C.ground(tiles, ins, outs), M.Silicon{}, i, d, C.out_x(o), C.out_y(o), C.out_side(o))) -> M.Yes(C.leaves(outs, C.ground(tiles, ins, outs), C.Stop{i, d, n})):
  (+g, v) = h
  C.leaves_from(outs, n0, o, C.ground(tiles, ins, outs), C.Stop{i, d, n}, eo, (%Equal.sym(Maybe<&2, B.Spot>, C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.out_x(o), C.out_y(o)), 0n), Some{B.Spot{i, t}}, C.found_at(C.ground(tiles, ins, outs), i, t, C.port_cell(C.out_x(o), C.out_y(o)), C.in_site(tiles, ins, outs, i, t, e), v, C.world_apart(tiles, ins, outs, w))) : M.Yes(C.let_out(_, C.ground(tiles, ins, outs), C.out_side(o), C.Stop{i, d, n}))
    M.joined(Nat.is_eq(i, i), C.gives(t, C.ground(tiles, ins, outs), i, d, C.out_side(o), M.Silicon{}), C.nat_same(i), g)))

def leaves_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +n0: Nat, +o: P.Outlet, +eo: C.OutAt(outs, n0, o), +g: C.Gap, +b0: B.Block, +one: {B.size(b0) == 1n : Nat}, +nu: M.Yes(Bool.not(C.is_unloader(b0))), +ns: {C.is_span(b0) == False{} : Bool}, +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u),
  +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), +qe: {B.outside(b0, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}) == u : B.Tile}) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  +q = {B.outside(b0, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}) : B.Tile}
  last_good(tiles, ins, outs, w, C.Stop{i, d, n}, let_leaves(tiles, ins, outs, w, i, d, n, t, e, n0, o, eo, C.let_go(tiles, C.ground(tiles, ins, outs), i, t, e, C.out_x(o), C.out_y(o), C.out_side(o), g, b0, C.out_side(o), one, nu, M.Silicon{}, d, C.looks(tiles, ins, outs, C.out_x(o), C.out_y(o), C.out_side(o), C.stand_out(tiles, ins, outs, w, n0, o, eo)),
    C.touch_ways(t, q, C.ground(tiles, ins, outs), M.Silicon{}, i, d, n, j, v, (%Equal.sym(B.Tile, q, u, qe) : C.At(C.ground(tiles, ins, outs), j, _)
      eu), ev, (%Equal.sym(B.Block, B.block_of(q), b0, C.outside_block(C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), b0, C.out_side(o), None{})) : {C.is_span(_) == False{} : Bool}
        ns), (%Equal.sym(B.Tile, q, u, qe) : M.Yes(C.hopped(t, _, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v))
      h)))))

def own_leaves(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), x: Dead(outs, C.ground(tiles, ins, outs), u)) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  match x:
    case Inl{z}:
      (+n0, z1) = z
      (+o, z2) = z1
      (+eo, z3) = z2
      (+eq, z4) = z3
      leaves_at(tiles, ins, outs, w, i, d, n, t, e, n0, o, eo, C.G1{}, B.Conveyor{}, {==}, {==}, {==}, j, v, ev, u, eu, h, belt_is(o, u, eq))
    case Inr{z}:
      (+n0, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (+eo, eq) = z3
      leaves_at(tiles, ins, outs, w, i, d, n, t, e, n0, o, eo, g, B.Void{}, {==}, {==}, {==}, j, v, ev, u, eu, h, void_is(o, g, u, eq))

def out_cons(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), i, t), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), +su: M.Yes(C.suits(C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))), g: Good2(tiles, ins, outs, True{}, M.Silicon{}, j)) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  good_cons2(tiles, ins, outs, True{}, M.Silicon{}, i, j, hands_of(ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), M.Silicon{}, i, j, meet_hop(tiles, ins, outs, w, M.Silicon{}, i, d, n, t, et, j, v, ev, u, eu, h), su), C.giver_alive(C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), su), g)

def out_end2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +j: Nat, +lj: M.Yes(Nat.is_lt(j, C.low(tiles, ins, outs))), +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), x: Dead(outs, C.ground(tiles, ins, outs), u) | M.Yes(Nat.is_le(C.low(tiles, ins, outs), j))) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  match x:
    case Inl{y}:
      own_leaves(tiles, ins, outs, w, i, d, n, t, e, j, v, ev, u, eu, h, y)
    case Inr{+hi}:
      C.off(j, C.low(tiles, ins, outs), Good2(tiles, ins, outs, True{}, M.Silicon{}, i), lj, hi)

def push_over(+t: B.Tile, +x: Nat, +y: Nat, h: C.Pushes(t, x, y, C.G1{})) -> M.Yes(C.over_link(t, C.port_cell(x, y))):
  (a, r) = h
  (b, o) = r
  o

def out_far_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +j: Nat, +lj: M.Yes(Nat.is_lt(j, C.low(tiles, ins, outs))), +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), +sp: M.Yes(C.is_span(B.block_of(u))), +su: M.Yes(C.suits(C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))),
  y: Good2(tiles, ins, outs, True{}, M.Silicon{}, j) | ({C.is_span(B.block_of(u)) == False{} : Bool} | M.Yes(Nat.is_le(C.low(tiles, ins, outs), j)))) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  match y:
    case Inl{g}:
      out_cons(tiles, ins, outs, w, i, d, n, t, C.in_site(tiles, ins, outs, i, t, e), j, v, ev, u, eu, h, su, g)
    case Inr{Inl{+f}}:
      Empty.absurd(Good2(tiles, ins, outs, True{}, M.Silicon{}, i), C.not_void(C.is_span(B.block_of(u)), f, sp))
    case Inr{Inr{+hi}}:
      C.off(j, C.low(tiles, ins, outs), Good2(tiles, ins, outs, True{}, M.Silicon{}, i), lj, hi)

# From a block of the print to an outside block at an inlet.
def out_push(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +j: Nat, +lj: M.Yes(Nat.is_lt(j, C.low(tiles, ins, outs))), +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), +o: M.Yes(C.over_link(t, nook(tiles, u))), q: Passing(tiles, ins, outs, j, u)) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  match q:
    case Inl{z}:
      (n0, z1) = z
      (o0, z2) = z1
      (eo, z3) = z2
      (nk, x) = z3
      out_end2(tiles, ins, outs, w, i, d, n, t, e, j, lj, v, ev, u, eu, h, x)
    case Inr{z}:
      (st, y) = z
      stay_at(tiles, ins, outs, w, True{}, M.Silicon{}, nook(tiles, u), i, t, C.in_site(tiles, ins, outs, i, t, e), o, st)

def out_far(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +j: Nat, +lj: M.Yes(Nat.is_lt(j, C.low(tiles, ins, outs))), +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), +sp: M.Yes(C.is_span(B.block_of(u))), +su: M.Yes(C.suits(C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)))), q: Passing(tiles, ins, outs, j, u)) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  match q:
    case Inl{z}:
      (n0, z1) = z
      (o0, z2) = z1
      (eo, z3) = z2
      (nk, x) = z3
      out_end2(tiles, ins, outs, w, i, d, n, t, e, j, lj, v, ev, u, eu, h, x)
    case Inr{z}:
      (st, y) = z
      out_far_go(tiles, ins, outs, w, i, d, n, t, e, j, lj, v, ev, u, eu, h, sp, su, y)

def out_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +j: Nat, +lj: M.Yes(Nat.is_lt(j, C.low(tiles, ins, outs))), +gj: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), q: Passing(tiles, ins, outs, j, u),
  +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), u)) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (+kb, +eq) = z1
      out_push(tiles, ins, outs, w, i, d, n, t, e, j, lj, v, ev, u, eu, h, (%Equal.sym(Game.Link, nook(tiles, u), C.port_cell(C.in_x(p), C.in_y(p)), nook_in(tiles, ins, outs, w, n0, p, ep, C.G1{}, b, B.back(C.in_side(p)), None{}, u, eq)) : M.Yes(C.over_link(t, _))
        push_over(t, C.in_x(p), C.in_y(p), pushed_over(tiles, ins, outs, w, M.Silicon{}, i, d, n, t, e, j, v, ev, u, eu, n0, p, ep, b, kb, eq, h))), q)
    case Inr{z}:
      (+b, z1) = z
      (+kb, +eq) = z1
      out_far(tiles, ins, outs, w, i, d, n, t, e, j, lj, v, ev, u, eu, h, C.far_spans(b, kb, C.in_x(p), C.in_y(p), C.in_side(p), u, eq), own_far_suits(tiles, ins, outs, w, M.Silicon{}, i, d, n, t, e, j, v, u, eu, gj, n0, p, ep, b, kb, eq, h), q)

def out_own_rest(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +j: Nat, +gj: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), q: Passing(tiles, ins, outs, j, u), x: Rest(tiles, ins, outs, j, u)) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  match x:
    case Inl{z}:
      (+lj, z0) = z
      (+n0, z1) = z0
      (+p, z2) = z1
      (+ep, +eq) = z2
      out_ext(tiles, ins, outs, w, i, d, n, t, e, j, lj, gj, v, ev, u, eu, h, q, n0, p, ep, C.ext_ways(p, B.shift(tiles), u, eq))
    case Inr{Inl{z}}:
      own_leaves(tiles, ins, outs, w, i, d, n, t, e, j, v, ev, u, eu, h, z)
    case Inr{Inr{z}}:
      (hi, z0) = z
      Empty.absurd(Good2(tiles, ins, outs, True{}, M.Silicon{}, i), C.own_supply(tiles, ins, outs, w, i, t, e, u, z0, M.Silicon{}, d, n, j, v, eu, ev, h))

def out_own_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), +e2: C.At(B.shift(tiles), j, u), q: Going(tiles, ins, outs, j, u)) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  match q:
    case Inl{z}:
      (e0, g) = z
      out_cons(tiles, ins, outs, w, i, d, n, t, C.in_site(tiles, ins, outs, i, t, e), j, v, ev, u, eu, h, own_own_suits(tiles, ins, outs, M.Silicon{}, i, d, n, t, e, j, v, u, e2, h), g)
    case Inr{z}:
      (+gj, r) = z
      C.off(j, B.tlen(B.shift(tiles)), Good2(tiles, ins, outs, True{}, M.Silicon{}, i), C.at_short(B.shift(tiles), j, u, e2), gj)

def out_own_off(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), +gj: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), r: Rest(tiles, ins, outs, j, u), q: Going(tiles, ins, outs, j, u)) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  match q:
    case Inl{z}:
      (+e2, g) = z
      C.off(j, B.tlen(B.shift(tiles)), Good2(tiles, ins, outs, True{}, M.Silicon{}, i), C.at_short(B.shift(tiles), j, u, e2), gj)
    case Inr{z}:
      (g0, pq) = z
      out_own_rest(tiles, ins, outs, w, i, d, n, t, e, j, gj, v, ev, u, eu, h, pq, r)

def out_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), q: Going(tiles, ins, outs, j, u), x: Sort(tiles, ins, outs, j, u)) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  match x:
    case Inl{+e2}:
      out_own_in(tiles, ins, outs, w, i, d, n, t, e, j, v, ev, u, eu, h, e2, q)
    case Inr{y}:
      (+gj, r) = y
      out_own_off(tiles, ins, outs, w, i, d, n, t, e, j, v, ev, u, eu, h, gj, r, q)

# From an outside block into the print.
def out_two(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +e: C.At(B.shift(tiles), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{k, d, n}, j, v)), +o: M.Yes(C.over_link(u, nook(tiles, t))), +m: {C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter}, g: Good2(tiles, ins, outs, True{}, M.Silicon{}, j)) -> Going(tiles, ins, outs, k, t):
  (+ks, g0) = g
  +g1 = {g0 : M.Yes(good2(j <> ks, True{}, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), M.Silicon{}))}
  Inr{(ge, Inr{((j, (u, ((e, (o, m)), (ks, g1)))), Inl{out_cons(tiles, ins, outs, w, k, d, n, t, et, j, v, ev, u, C.in_site(tiles, ins, outs, j, u, e), h, far_suits_mover(k, j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), C.far_letter(tiles, ins, outs, k, t, et, ge), m), (ks, g1))})})}

def out_lands(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +e: C.At(B.shift(tiles), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{k, d, n}, j, v)), +o: M.Yes(C.over_link(u, nook(tiles, t))), +m: {C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter}, q: Going(tiles, ins, outs, j, u)) -> Going(tiles, ins, outs, k, t):
  match q:
    case Inl{z}:
      (e0, g) = z
      out_two(tiles, ins, outs, w, k, d, n, t, et, ge, j, v, ev, u, e, h, o, m, g)
    case Inr{z}:
      (+gj, r) = z
      C.off(j, B.tlen(B.shift(tiles)), Going(tiles, ins, outs, k, t), C.at_short(B.shift(tiles), j, u, e), gj)

def slide_pass(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile, +j: Nat, +u: B.Tile, +nk: {nook(tiles, u) == nook(tiles, t) : Game.Link}, +hi: M.Yes(Nat.is_le(C.low(tiles, ins, outs), k)), r: Passing(tiles, ins, outs, j, u)) -> Passing(tiles, ins, outs, k, t):
  match r:
    case Inl{z}:
      (+n, z1) = z
      (+o, z2) = z1
      (+eo, z3) = z2
      (+nu, x) = z3
      Inl{(n, (o, (eo, ((%nk : {_ == C.port_cell(C.out_x(o), C.out_y(o)) : Game.Link}
        nu), Inr{hi}))))}
    case Inr{z}:
      (st, y) = z
      Inr{((%nk : Stay(tiles, ins, outs, True{}, M.Silicon{}, _)
        st), Inr{Inr{hi}})}

def out_slides(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +k: Nat, +t: B.Tile, +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +j: Nat, +u: B.Tile, +gj: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +nk: {nook(tiles, u) == nook(tiles, t) : Game.Link}, +hi: M.Yes(Nat.is_le(C.low(tiles, ins, outs), k)), q: Going(tiles, ins, outs, j, u)) -> Going(tiles, ins, outs, k, t):
  match q:
    case Inl{z}:
      (+e, g) = z
      C.off(j, B.tlen(B.shift(tiles)), Going(tiles, ins, outs, k, t), C.at_short(B.shift(tiles), j, u, e), gj)
    case Inr{z}:
      (g0, r) = z
      Inr{(ge, slide_pass(tiles, ins, outs, k, t, j, u, nk, hi, r))}

def host_moves(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +l: Game.Link, +i: Nat, +t: B.Tile, a: Host(tiles, ins, outs, l, i, t)) -> {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter}:
  (e, r) = a
  (o, m) = r
  m

def host_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +l: Game.Link, +i: Nat, +t: B.Tile, a: Host(tiles, ins, outs, l, i, t)) -> C.At(B.shift(tiles), i, t):
  (e, r) = a
  e

# The list of the host beside a crossed inlet gives lists for its own host and for the block outside.
def leap_pair(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +n: Nat, +p: P.Inlet, +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +c: Cross(tiles, ins, outs, n, p, k), +j: Nat, +u: B.Tile, +l: Game.Link, +b: Host(tiles, ins, outs, l, j, u), +bs: M.Yes(beside(u, C.port_cell(C.in_x(p), C.in_y(p)))), g: Good2(tiles, ins, outs, True{}, M.Silicon{}, j), x: Hosted(tiles, ins, outs, C.port_cell(C.in_x(p), C.in_y(p)))) -> Going(tiles, ins, outs, k, t):
  (+ks, g0) = g
  (+i, x1) = x
  (+z, a0) = x1
  +g1 = {g0 : M.Yes(good2(j <> ks, True{}, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), M.Silicon{}))}
  +a = {a0 : Host(tiles, ins, outs, C.port_cell(C.in_x(p), C.in_y(p)), i, z)}
  +mi = {host_moves(tiles, ins, outs, C.port_cell(C.in_x(p), C.in_y(p)), i, z, a) : {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter}}
  +mj = {host_moves(tiles, ins, outs, l, j, u, b) : {C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter}}
  +ej = {C.in_site(tiles, ins, outs, j, u, host_at(tiles, ins, outs, l, j, u, b)) : C.At(C.ground(tiles, ins, outs), j, u)}
  +fk = {C.far_letter(tiles, ins, outs, k, t, et, ge) : {C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Far{} : C.Letter}}
  Inr{(ge, Inr{((%Equal.sym(Game.Link, nook(tiles, t), C.port_cell(C.in_x(p), C.in_y(p)), nk) : Stay(tiles, ins, outs, True{}, M.Silicon{}, _)
    (i, (z, (a, good_cons2(tiles, ins, outs, True{}, M.Silicon{}, i, j, hands_of(ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), M.Silicon{}, i, j, leap_meets(tiles, ins, outs, M.Silicon{}, i, j, u, ej, leap_near(tiles, ins, outs, w, n, p, k, c, i, z, a, u, bs)), mover_suits(i, j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), mi)), mover_alive_at(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), mi), (ks, g1)))))),
      Inl{good_cons2(tiles, ins, outs, True{}, M.Silicon{}, k, j, hands_of(ins, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), M.Silicon{}, k, j, leap_meets(tiles, ins, outs, M.Silicon{}, k, j, u, ej, leap_far(tiles, ins, outs, n, p, k, c, u, bs)), far_suits_mover(k, j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), fk, mj)), far_alive_at(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs), fk), (ks, g1))})})}

def outlet_from(outs: +List<P.Outlet>, n: Nat, +o: P.Outlet, +ts: +List<B.Tile>, +k: Nat, +e: C.OutAt(outs, n, o), +h: M.Yes(is_here(C.find_at(ts, C.port_cell(C.out_x(o), C.out_y(o)), 0n), k))) -> M.Yes(outlet_on(outs, ts, k)):
  match outs n:
    case Nil{} +n:
      Empty.absurd(M.Yes(outlet_on(Nil{}, ts, k)), C.no_out(n, o, e))
    case Con{P.Outlet{+x, +y, +s}, +r} 0n:
      C.or_l(is_here(C.find_at(ts, C.port_cell(x, y), 0n), k), outlet_on(r, ts, k), (%Equal.sym(P.Outlet, P.Outlet{x, y, s}, o, C.outlet_eq(P.Outlet{x, y, s}, o, e)) : M.Yes(is_here(C.find_at(ts, C.port_cell(C.out_x(_), C.out_y(_)), 0n), k))
        h))
    case Con{P.Outlet{+x, +y, +s}, +r} 1n++m:
      C.or_r(is_here(C.find_at(ts, C.port_cell(x, y), 0n), k), outlet_on(r, ts, k), outlet_from(r, m, o, ts, k, e, h))

# The host of an outlet beside a crossed inlet: the silicon leaves there, from outside.
def beside_last(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n0: Nat, +o: P.Outlet, +eo: C.OutAt(outs, n0, o), +n: Nat, +p: P.Inlet, +k: Nat, +c: Cross(tiles, ins, outs, n, p, k), +j: Nat, +u: B.Tile, +b: Host(tiles, ins, outs, C.port_cell(C.out_x(o), C.out_y(o)), j, u), +bs: M.Yes(beside(u, C.port_cell(C.in_x(p), C.in_y(p))))) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, j):
  (+ep, r) = c
  (+cr, hk) = r
  +mj = {host_moves(tiles, ins, outs, C.port_cell(C.out_x(o), C.out_y(o)), j, u, b) : {C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter}}
  +ej = {C.in_site(tiles, ins, outs, j, u, host_at(tiles, ins, outs, C.port_cell(C.out_x(o), C.out_y(o)), j, u, b)) : C.At(C.ground(tiles, ins, outs), j, u)}
  +y1 = outlet_on(outs, C.ground(tiles, ins, outs), j)
  +y2 = crossed_near(ins, C.ground(tiles, ins, outs), List.get(&2, B.Tile, C.ground(tiles, ins, outs), j))
  (Nil{}, M.joined(port2(True{}, ins, outs, C.ground(tiles, ins, outs), M.Silicon{}, j), C.is_mover(C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))), C.or_r(C.out_block_at(outs, C.ground(tiles, ins, outs), j), y1 && y2, M.joined(y1, y2, outlet_from(outs, n0, o, C.ground(tiles, ins, outs), j, eo, host_here(tiles, ins, outs, w, C.port_cell(C.out_x(o), C.out_y(o)), j, u, b)), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), Some{u}, ej) : M.Yes(crossed_near(ins, C.ground(tiles, ins, outs), _))
    crossed_of(ins, n, C.ground(tiles, ins, outs), u, p, ep, M.joined(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)), beside(u, C.port_cell(C.in_x(p), C.in_y(p))), cr, bs))))), (%Equal.sym(C.Letter, C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.Mover{}, mj) : M.Yes(C.is_mover(_))
      {==})))

def leap_last(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +c: Cross(tiles, ins, outs, n, p, k), +u: B.Tile, near: Near(C.port_cell(C.in_x(p), C.in_y(p)), nook(tiles, u)), +n0: Nat, +o: P.Outlet, +eo: C.OutAt(outs, n0, o), +nu: {nook(tiles, u) == C.port_cell(C.out_x(o), C.out_y(o)) : Game.Link},
  x: Hosted(tiles, ins, outs, C.port_cell(C.out_x(o), C.out_y(o)))) -> Going(tiles, ins, outs, k, t):
  (+j, x1) = x
  (+z, b0) = x1
  +l = C.port_cell(C.out_x(o), C.out_y(o))
  +b = {b0 : Host(tiles, ins, outs, l, j, z)}
  +bs = {beside_near(z, C.port_cell(C.in_x(p), C.in_y(p)), l, host_over(tiles, ins, outs, l, j, z, b), (%nu : Near(C.port_cell(C.in_x(p), C.in_y(p)), _)
    near)) : M.Yes(beside(z, C.port_cell(C.in_x(p), C.in_y(p))))}
  leap_pair(tiles, ins, outs, w, k, t, et, ge, n, p, nk, c, j, z, l, b, bs, beside_last(tiles, ins, outs, w, n0, o, eo, n, p, k, c, j, z, b, bs), host_in(tiles, ins, outs, w, n, p, ep, C.port_cell(C.in_x(p), C.in_y(p)), {==}))

def leap_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +c: Cross(tiles, ins, outs, n, p, k), +u: B.Tile, near: Near(C.port_cell(C.in_x(p), C.in_y(p)), nook(tiles, u)), h: Stay(tiles, ins, outs, True{}, M.Silicon{}, nook(tiles, u))) -> Going(tiles, ins, outs, k, t):
  (+j, h1) = h
  (+z, h2) = h1
  (b0, g) = h2
  +l = nook(tiles, u)
  +b = {b0 : Host(tiles, ins, outs, l, j, z)}
  leap_pair(tiles, ins, outs, w, k, t, et, ge, n, p, nk, c, j, z, l, b, beside_near(z, C.port_cell(C.in_x(p), C.in_y(p)), l, host_over(tiles, ins, outs, l, j, z, b), near), g, host_in(tiles, ins, outs, w, n, p, ep, C.port_cell(C.in_x(p), C.in_y(p)), {==}))

def out_leap_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +c: Cross(tiles, ins, outs, n, p, k), +j: Nat, +u: B.Tile, near: Near(C.port_cell(C.in_x(p), C.in_y(p)), nook(tiles, u)), r: Passing(tiles, ins, outs, j, u)) -> Going(tiles, ins, outs, k, t):
  match r:
    case Inl{z}:
      (+n0, z1) = z
      (+o, z2) = z1
      (+eo, z3) = z2
      (+nu, x) = z3
      leap_last(tiles, ins, outs, w, k, t, et, ge, n, p, ep, nk, c, u, near, n0, o, eo, nu, host_out(tiles, ins, outs, w, n0, o, eo, C.port_cell(C.out_x(o), C.out_y(o)), {==}))
    case Inr{z}:
      (st, y) = z
      leap_on(tiles, ins, outs, w, k, t, et, ge, n, p, ep, nk, c, u, near, st)

def out_leaps(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +nk: {nook(tiles, t) == C.port_cell(C.in_x(p), C.in_y(p)) : Game.Link}, +c: Cross(tiles, ins, outs, n, p, k), +j: Nat, +gj: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +u: B.Tile, near: Near(C.port_cell(C.in_x(p), C.in_y(p)), nook(tiles, u)), q: Going(tiles, ins, outs, j, u)) -> Going(tiles, ins, outs, k, t):
  match q:
    case Inl{z}:
      (+e, g) = z
      C.off(j, B.tlen(B.shift(tiles)), Going(tiles, ins, outs, k, t), C.at_short(B.shift(tiles), j, u, e), gj)
    case Inr{z}:
      (g0, r) = z
      out_leap_go(tiles, ins, outs, w, k, t, et, ge, n, p, ep, nk, c, j, u, near, r)

def out_moves(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{k, d, n1}, j, v)), q: Going(tiles, ins, outs, j, u), m: Moves(tiles, ins, outs, M.Silicon{}, k, t, j, u)) -> Going(tiles, ins, outs, k, t):
  match m:
    case Inl{z}:
      (+eu, z1) = z
      (+o, z2) = z1
      (+ml, c) = z2
      out_lands(tiles, ins, outs, w, k, d, n1, t, et, ge, j, v, ev, u, eu, h, o, ml, q)
    case Inr{Inl{z}}:
      (x, z1) = z
      (gj, y) = x
      (+nk, hi) = z1
      out_slides(tiles, ins, outs, k, t, ge, j, u, gj, nk, hi, q)
    case Inr{Inr{z}}:
      (+n, z1) = z
      (+p, z2) = z1
      (+ep, z3) = z2
      (+cr, z4) = z3
      (+hk, z5) = z4
      (+nk, z6) = z5
      (x, near) = z6
      (gj, y) = x
      out_leaps(tiles, ins, outs, w, k, t, et, ge, n, p, ep, nk, (ep, (cr, hk)), j, gj, u, (%nk : Near(_, nook(tiles, u))
        near), q)

def out_rest(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{k, d, n1}, j, v)), q: Going(tiles, ins, outs, j, u), x: Rest(tiles, ins, outs, k, t)) -> Going(tiles, ins, outs, k, t):
  match x:
    case Inl{y}:
      out_moves(tiles, ins, outs, w, k, d, n1, t, et, ge, j, v, ev, u, h, q, moves(tiles, ins, outs, w, M.Silicon{}, k, d, n1, t, et, j, v, ev, u, eu, h, Inl{y}))
    case Inr{Inl{y}}:
      Inr{(ge, Inl{dead_end(tiles, ins, outs, w, k, t, y)})}
    case Inr{Inr{y}}:
      out_moves(tiles, ins, outs, w, k, d, n1, t, et, ge, j, v, ev, u, h, q, moves(tiles, ins, outs, w, M.Silicon{}, k, d, n1, t, et, j, v, ev, u, eu, h, Inr{y}))

# One step of the silicon.
def out_step(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{k, d, n1}, j, v)), q: Going(tiles, ins, outs, j, u), x: Sort(tiles, ins, outs, k, t)) -> Going(tiles, ins, outs, k, t):
  match x:
    case Inl{+e}:
      Inl{(e, out_own(tiles, ins, outs, w, k, d, n1, t, e, j, v, ev, u, eu, h, q, kind(tiles, ins, outs, w, j, u, eu)))}
    case Inr{z}:
      (+ge, y) = z
      out_rest(tiles, ins, outs, w, k, d, n1, t, et, ge, j, v, ev, u, eu, h, q, y)

def out_start(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +k: Nat, +t: B.Tile, x: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)) & Dead(outs, C.ground(tiles, ins, outs), t)) -> Going(tiles, ins, outs, k, t):
  (ge, y) = x
  Inr{(ge, Inl{dead_end(tiles, ins, outs, w, k, t, y)})}

def out_walk2(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +l: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, r)) -> Going(tiles, ins, outs, i, t):
  match r:
    case Nil{}:
      out_start(tiles, ins, outs, w, i, t, void_dead(tiles, ins, outs, w, i, t, C.ends_void(tiles, ins, outs, C.Stop{i, d, n}, t, e, l), kind(tiles, ins, outs, w, i, t, e)))
    case Con{C.Stop{+j, +d2, +n2}, +r1}:
      +a = {C.Stop{i, d, n} : C.Stop}
      +b = {C.Stop{j, d2, n2} : C.Stop}
      +h = {C.live_step(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, a, b, r1, l) : M.Yes(C.step(C.ground(tiles, ins, outs), M.Silicon{}, a, b))}
      +lb = {C.live_rest(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, a, b, r1, l) : C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, b, r1)}
      C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), C.ground(tiles, ins, outs), j, M.Silicon{}, {==}, C.step_into(C.ground(tiles, ins, outs), M.Silicon{}, a, b, h), Going(tiles, ins, outs, i, t), +q => +eq => out_step(tiles, ins, outs, w, i, d, n, t, e, j, b, {==}, q, eq, C.step_hop(C.ground(tiles, ins, outs), M.Silicon{}, a, b, t, q, e, eq, h), out_walk2(r1, tiles, ins, outs, w, j, d2, n2, q, eq, lb), kind(tiles, ins, outs, w, i, t, e)))

# ---- For designs ----

def short2(+d: B.Design, +on: Bool, +item: M.Item, +i: Nat, +ks: +List<Nat>) -> Bool:
  C.heads(ks, i) && good2(ks, on, L.inlets(d), C.outlets(d), C.places(d), C.own(d), item)

# The three lists of maker i: coal, sand, silicon.
def Lists(+d: B.Design, +i: Nat) -> Type:
  (&ks:+List<Nat> -> M.Yes(short2(d, False{}, M.Coal{}, i, ks))) & ((&ks:+List<Nat> -> M.Yes(short2(d, False{}, M.Sand{}, i, ks))) & (&ks:+List<Nat> -> M.Yes(short2(d, True{}, M.Silicon{}, i, ks))))

def Few2(+d: B.Design, +on: Bool, +item: M.Item, +i: Nat) -> Type:
  &ks:+List<Nat> -> M.Both(M.Yes(short2(d, on, item, i, ks)), M.Yes(C.one_of(C.word(C.tail(ks), C.own(d), C.places(d)), C.shapes())))

def FewLists(+d: B.Design, +i: Nat) -> Type:
  Few2(d, False{}, M.Coal{}, i) & (Few2(d, False{}, M.Sand{}, i) & Few2(d, True{}, M.Silicon{}, i))

def Goods2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i: Nat) -> Type:
  Good2(tiles, ins, outs, False{}, M.Coal{}, i) & (Good2(tiles, ins, outs, False{}, M.Sand{}, i) & Good2(tiles, ins, outs, True{}, M.Silicon{}, i))

def come_good(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +i: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +ov: M.Yes(C.is_oven_block(B.block_of(t))), q: Coming(tiles, ins, outs, item, i, t)) -> Good2(tiles, ins, outs, False{}, item, i):
  match q:
    case Inl{z}:
      (e0, la) = z
      la((%Equal.sym(C.Letter, C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.block_letter(B.block_of(t)), C.own_letter(tiles, ins, outs, i, t, e)) : M.Yes(C.alive(_))
        C.oven_alive(B.block_of(t), ov)))
    case Inr{z}:
      (+ge, y) = z
      C.off(i, B.tlen(B.shift(tiles)), Good2(tiles, ins, outs, False{}, item, i), C.at_short(B.shift(tiles), i, t, e), ge)

def go_good(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), q: Going(tiles, ins, outs, i, t)) -> Good2(tiles, ins, outs, True{}, M.Silicon{}, i):
  match q:
    case Inl{z}:
      (e0, g) = z
      g
    case Inr{z}:
      (+ge, y) = z
      C.off(i, B.tlen(B.shift(tiles)), Good2(tiles, ins, outs, True{}, M.Silicon{}, i), C.at_short(B.shift(tiles), i, t, e), ge)

def goods2_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +ov: M.Yes(C.is_oven_block(B.block_of(t))), +cs: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Coal{}, C.body(i), cs), +ss: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Sand{}, C.body(i), ss), +os: +List<C.Stop>, +lo: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, C.body(i), os)) -> Goods2(tiles, ins, outs, i):
  +eg = {C.in_site(tiles, ins, outs, i, t, e) : C.At(C.ground(tiles, ins, outs), i, t)}
  (come_good(tiles, ins, outs, M.Coal{}, i, t, e, ov, in_walk(cs, tiles, ins, outs, w, M.Coal{}, i, Game.East{}, 0n, t, eg, lc)), (come_good(tiles, ins, outs, M.Sand{}, i, t, e, ov, in_walk(ss, tiles, ins, outs, w, M.Sand{}, i, Game.East{}, 0n, t, eg, ls)), go_good(tiles, ins, outs, i, t, e, out_walk2(os, tiles, ins, outs, w, i, Game.East{}, 0n, t, eg, lo))))

def own_oven(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +w: C.World(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: C.At(C.ground(tiles, ins, outs), i, t), +lt: M.Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}), i)))) -> C.At(B.shift(tiles), i, t):
  C.oven_own(tiles, ins, outs, i, t, C.maker_oven(wd, h, tiles, ins, outs, grid, i, t, e, lt), C.role(tiles, ins, outs, w, i, t, e))

def goods2_at(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +w: C.World(tiles, ins, outs), +i: Nat, +lt: M.Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}), i))), +cs: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Coal{}, C.body(i), cs), +ss: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Sand{}, C.body(i), ss),
  +os: +List<C.Stop>, +lo: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, C.body(i), os)) -> Goods2(tiles, ins, outs, i):
  C.stands(cs, tiles, ins, outs, M.Coal{}, C.body(i), lc, Goods2(tiles, ins, outs, i), +t => +e => goods2_of(tiles, ins, outs, w, i, t, own_oven(wd, h, tiles, ins, outs, grid, w, i, t, e, lt), C.maker_oven(wd, h, tiles, ins, outs, grid, i, t, e, lt), cs, lc, ss, ls, os, lo))

def goods2_go(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +w: C.World(tiles, ins, outs), +i: Nat, +lt: M.Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}), i))), x: C.Trailed(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}, i)) -> Goods2(tiles, ins, outs, i):
  (a, r) = x
  (+cs, lc) = a
  (b, c) = r
  (+ss, ls) = b
  (+os, lo) = c
  goods2_at(wd, h, tiles, ins, outs, grid, w, i, lt, cs, lc, ss, ls, os, lo)

def as_short2(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +on: Bool, +item: M.Item, +i: Nat, g: Good2(tiles, ins, outs, on, item, i)) -> (&ks:+List<Nat> -> M.Yes(short2(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}, on, item, i, ks))):
  (+ks, x) = g
  (i <> ks, M.joined(C.heads(i <> ks, i), good2(i <> ks, on, ins, outs, C.ground(tiles, ins, outs), C.own(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}), item), C.nat_same(i), (%C.shift_len(tiles) : M.Yes(good2(i <> ks, on, ins, outs, C.ground(tiles, ins, outs), _, item))
    x)))

def as_lists(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, g: Goods2(tiles, ins, outs, i)) -> Lists(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}, i):
  (a, r) = g
  (b, c) = r
  (as_short2(wd, h, tiles, ins, outs, grid, False{}, M.Coal{}, i, a), (as_short2(wd, h, tiles, ins, outs, grid, False{}, M.Sand{}, i, b), as_short2(wd, h, tiles, ins, outs, grid, True{}, M.Silicon{}, i, c)))

# Every maker of every legal design has its three lists.
def lists_legal(d: B.Design, +q: Rate.Request, +i: Nat, +lg: M.Yes(B.legal(d, q)), +m: M.Yes(C.maker(d, i))) -> Lists(d, i):
  match d:
    case B.Design{B.Layout{+wd, +h, +tiles}, +ins, +outs, +grid}:
      +d0 = {B.Design{B.Layout{wd, h, tiles}, ins, outs, grid} : B.Design}
      as_lists(wd, h, tiles, ins, outs, grid, i, goods2_go(wd, h, tiles, ins, outs, grid, C.world_of(wd, h, tiles, ins, outs, grid, q, lg), i, C.maker_lit(d0, i, m), C.trailed(d0, i, m)))

def few2_list(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +on: Bool, +item: M.Item, +i: Nat, +ov: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, +few: M.Yes(Nat.is_le(C.movers_to(B.tlen(B.shift(tiles)), B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), 3n)), +ks: +List<Nat>, +x: M.Yes(good2(i <> ks, on, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item))) -> Few2(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}, on, item, i):
  (i <> ks, (M.joined(C.heads(i <> ks, i), good2(i <> ks, on, ins, outs, C.ground(tiles, ins, outs), C.own(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}), item), C.nat_same(i), (%C.shift_len(tiles) : M.Yes(good2(i <> ks, on, ins, outs, C.ground(tiles, ins, outs), _, item))
    x)), (%C.shift_len(tiles) : M.Yes(C.one_of(C.word(ks, _, C.ground(tiles, ins, outs)), C.shapes()))
    good_shaped2(i, ks, on, ins, outs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), item, x, ov, few))))

def as_few2(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +on: Bool, +item: M.Item, +i: Nat, +ov: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, +few: M.Yes(Nat.is_le(C.movers_to(B.tlen(B.shift(tiles)), B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), 3n)), g: Good2(tiles, ins, outs, on, item, i)) -> Few2(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}, on, item, i):
  (+ks, x) = g
  few2_list(wd, h, tiles, ins, outs, grid, on, item, i, ov, few, ks, x)

def as_fewlists(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +ov: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, +few: M.Yes(Nat.is_le(C.movers_to(B.tlen(B.shift(tiles)), B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), 3n)), g: Goods2(tiles, ins, outs, i)) -> FewLists(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}, i):
  (a, r) = g
  (b, c) = r
  (as_few2(wd, h, tiles, ins, outs, grid, False{}, M.Coal{}, i, ov, few, a), (as_few2(wd, h, tiles, ins, outs, grid, False{}, M.Sand{}, i, ov, few, b), as_few2(wd, h, tiles, ins, outs, grid, True{}, M.Silicon{}, i, ov, few, c)))

def fewlists_at(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +w: C.World(tiles, ins, outs), +i: Nat, +lt: M.Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}), i))), +few: M.Yes(Nat.is_le(C.movers_to(B.tlen(B.shift(tiles)), B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), 3n)), +cs: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Coal{}, C.body(i), cs), g: Goods2(tiles, ins, outs, i)) -> FewLists(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}, i):
  C.stands(cs, tiles, ins, outs, M.Coal{}, C.body(i), lc, FewLists(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}, i), +t => +e => as_fewlists(wd, h, tiles, ins, outs, grid, i, C.oven_at(tiles, ins, outs, i, t, own_oven(wd, h, tiles, ins, outs, grid, w, i, t, e, lt), C.maker_oven(wd, h, tiles, ins, outs, grid, i, t, e, lt)), few, g))

def fewlists_go(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +w: C.World(tiles, ins, outs), +i: Nat, +lt: M.Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}), i))), +few: M.Yes(Nat.is_le(C.movers_to(B.tlen(B.shift(tiles)), B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), 3n)), x: C.Trailed(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}, i), g: Goods2(tiles, ins, outs, i)) -> FewLists(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}, i):
  (a, r) = x
  (+cs, lc) = a
  fewlists_at(wd, h, tiles, ins, outs, grid, w, i, lt, few, cs, lc, g)

# With at most three movers, each list has one of the thirteen shapes.
def fewlists_legal(d: B.Design, +q: Rate.Request, +i: Nat, +lg: M.Yes(B.legal(d, q)), +few: M.Yes(Nat.is_le(C.movers(d), 3n)), +m: M.Yes(C.maker(d, i))) -> FewLists(d, i):
  match d:
    case B.Design{B.Layout{+wd, +h, +tiles}, +ins, +outs, +grid}:
      +d0 = {B.Design{B.Layout{wd, h, tiles}, ins, outs, grid} : B.Design}
      +w = {C.world_of(wd, h, tiles, ins, outs, grid, q, lg) : C.World(tiles, ins, outs)}
      +lt = {C.maker_lit(d0, i, m) : M.Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}), i)))}
      fewlists_go(wd, h, tiles, ins, outs, grid, w, i, lt, (%Equal.sym(Nat, B.tlen(B.shift(tiles)), C.own(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}), C.shift_len(tiles)) : M.Yes(Nat.is_le(C.movers_to(_, _, C.ground(tiles, ins, outs)), 3n))
        few), C.trailed(d0, i, m), goods2_go(wd, h, tiles, ins, outs, grid, w, i, lt, C.trailed(d0, i, m)))

# ---- For the size laws ----

def share_makers_at(+a: Nat, +p: Nat, +cb: Rate.Rate, +sb: Rate.Rate, +k: Nat, +m: Nat, +e: Yield.Enough(F.ask(a, p, cb, sb), Nat.mul(1n+k, m))) -> M.Yes(Nat.is_le(F.share_needs(F.ask(a, p, cb, sb), 1n+k), m)):
  +K = {F.needed(F.ask(a, p, cb, sb)) : Nat}
  %Equal.sym(Nat, F.share_needs(F.ask(a, p, cb, sb), 1n+k), F.ceil(K, k), F.share_exact(a, p, cb, sb, k)) : M.Yes(Nat.is_le(_, m))
  F.ceil_least(K, k, m, F.hold_of(a, p, cb, sb, m, 1n+k, e))

def share_makers_for(q: Rate.Request, n: Nat, +m: Nat, +want: Yield.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +e: Yield.Enough(q, Nat.mul(n, m))) -> M.Yes(Nat.is_le(F.share_needs(q, n), m)):
  match q n:
    case Rate.Request{Rate.Rate{0n, +p}, +cb, +sb} +n:
      Empty.absurd(M.Yes(Nat.is_le(F.share_needs(Rate.Request{Rate.Rate{0n, p}, cb, sb}, n), m)), A.false_true(want))
    case Rate.Request{Rate.Rate{1n++a, +p}, +cb, +sb} 0n:
      Empty.absurd(M.Yes(Nat.is_le(F.share_needs(Rate.Request{Rate.Rate{1n+a, p}, cb, sb}, 0n), m)), A.false_true(pn))
    case Rate.Request{Rate.Rate{1n++a, +p}, +cb, +sb} 1n++k:
      share_makers_at(a, p, cb, sb, k, m, e)

# A design that works has a maker for each smelter that one copy's share needs.
def share_makers(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Yield.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n)) -> M.Yes(Nat.is_le(F.share_needs(q, n), C.makers(d))):
  share_makers_for(q, n, C.makers(d), want, pn, C.yield()(q)(d)(n)(want)(pn)(w))

def lists_open(+q: Rate.Request, +d: B.Design, +n: Nat, +w: C.Worked(q, d, n), +i: Nat, +m: M.Yes(C.maker(d, i))) -> Lists(d, i):
  lists_legal(d, M.split(q, Nat.sub(n, 1n)), i, C.legal_of(q, d, n, w), m)

def fewlists_open(+q: Rate.Request, +d: B.Design, +n: Nat, +few: M.Yes(Nat.is_le(C.movers(d), 3n)), +w: C.Worked(q, d, n), +i: Nat, +m: M.Yes(C.maker(d, i))) -> FewLists(d, i):
  fewlists_legal(d, M.split(q, Nat.sub(n, 1n)), i, C.legal_of(q, d, n, w), few, m)

def lists(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n), +i: Nat, +m: M.Yes(C.maker(d, i))) -> Lists(d, i):
  lists_open(q, d, n, C.worked(q, d, n, w), i, m)

def fewlists(+q: Rate.Request, +d: B.Design, +n: Nat, +few: M.Yes(Nat.is_le(C.movers(d), 3n)), w: L.works(q, d, n), +i: Nat, +m: M.Yes(C.maker(d, i))) -> FewLists(d, i):
  fewlists_open(q, d, n, few, C.worked(q, d, n, w), i, m)

# ---- The movers that touch a maker ----

def is_turn(m: Maybe<&2, Game.Rot>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{d}:
      True{}

# A mover of the print that touches t, seen from the block that hands on: into t, or out of t.
def Feeder(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +t: B.Tile) -> Type:
  &k:Nat -> (&u:B.Tile -> (C.At(B.shift(tiles), k, u) & ({C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter} & M.Yes(is_turn(B.touching(u, t))))))

def Taker(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +t: B.Tile) -> Type:
  &k:Nat -> (&u:B.Tile -> (C.At(B.shift(tiles), k, u) & ({C.letter(k, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter} & M.Yes(is_turn(B.touching(t, u))))))

def Touched(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i: Nat) -> Type:
  &t:B.Tile -> (C.At(B.shift(tiles), i, t) & (Feeder(tiles, ins, outs, t) & (Feeder(tiles, ins, outs, t) & Taker(tiles, ins, outs, t))))

def oven_span(+b: B.Block, +o: M.Yes(C.is_oven_block(b)), +s: M.Yes(C.is_span(b))) -> Empty:
  M.clash(Equal.cong(C.Letter, Bool, C.is_mover, C.Oven{}, C.Mover{}, Equal.trans(C.Letter, C.Oven{}, C.block_letter(b), C.Mover{}, Equal.sym(C.Letter, C.block_letter(b), C.Oven{}, C.oven_letter(b, o)), C.span_mover(b, s))))

def oven_moves(+l: C.Letter, +o: {l == C.Oven{} : C.Letter}, +m: {l == C.Mover{} : C.Letter}) -> Empty:
  M.clash(Equal.cong(C.Letter, Bool, C.is_mover, C.Oven{}, C.Mover{}, Equal.trans(C.Letter, C.Oven{}, l, C.Mover{}, Equal.sym(C.Letter, l, C.Oven{}, o), m)))

def side_turn(m: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +j: Nat, +v: C.Stop, +h: M.Yes(C.by_side(m, p, q, ts, item, a, j, v))) -> M.Yes(is_turn(m)):
  match m:
    case None{}:
      h
    case Some{d}:
      {==}

def on_turn(m: Maybe<&2, Game.Rot>, +d: Game.Rot, +h: M.Yes(H.on_side(m, d))) -> M.Yes(is_turn(m)):
  match m:
    case None{}:
      h
    case Some{e}:
      {==}

def hit_same(+ts: +List<B.Tile>, +k: Nat, +t: B.Tile, +v: C.Stop, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +ev: {C.at_of(v) == j : Nat}, +s: C.At(ts, k, t), z: M.Both(M.Yes(C.is_span(B.block_of(t))), M.Yes(C.same_stop(C.body(k), v)))) -> M.Yes(C.is_span(B.block_of(q))):
  (+sp, +sa) = z
  +kj = {Equal.trans(Nat, k, C.at_of(v), j, Equal.cong(C.Stop, Nat, C.at_of, C.body(k), v, C.stop_true(C.body(k), v, sa)), ev) : {k == j : Nat}}
  (%C.at_same(ts, j, t, q, (%kj : C.At(ts, _, t)
    s), eq) : M.Yes(C.is_span(B.block_of(_)))
    sp)

def hit_lands(m: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +v: C.Stop, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +ev: {C.at_of(v) == j : Nat}, s: C.Spotted(ts, m), +h: M.Yes(C.by_link(B.link_hit(m, b, x, y, tx, ty), v))) -> M.Yes(C.is_span(B.block_of(q))):
  match m:
    case None{}:
      Empty.absurd(M.Yes(C.is_span(B.block_of(q))), M.clash(h))
    case Some{B.Spot{+k, +t}}:
      hit_same(ts, k, t, v, j, q, eq, ev, s, C.hit_span(b, x, y, tx, ty, k, t, v, h))

def link_lands(p: B.Tile, +ts: +List<B.Tile>, +v: C.Stop, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +ev: {C.at_of(v) == j : Nat}, +h: M.Yes(C.by_link(B.link_way(ts, p), v))) -> M.Yes(C.is_span(B.block_of(q))):
  match p:
    case B.Tile{+b, +x, +y, r, i, to, ls}:
      match to:
        case None{}:
          Empty.absurd(M.Yes(C.is_span(B.block_of(q))), M.clash(h))
        case Some{Game.Link{+tx, +ty}}:
          hit_lands(B.find(ts, 0n, tx, ty), ts, b, x, y, tx, ty, v, j, q, eq, ev, C.spotted(ts, 0n, ts, tx, ty, {==}), h)

def link_oven(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +v: C.Stop, +j: Nat, +eq: C.At(ts, j, q), +ev: {C.at_of(v) == j : Nat}, +h: M.Yes(C.by_link(B.link_way(ts, p), v)), o: M.Yes(C.is_oven_block(B.block_of(p))) | M.Yes(C.is_oven_block(B.block_of(q)))) -> Empty:
  match o:
    case Inl{+a}:
      oven_span(B.block_of(p), a, C.link_owner(p, ts, v, h))
    case Inr{+a}:
      oven_span(B.block_of(q), a, link_lands(p, ts, v, j, q, eq, ev, h))

# What a smelter hands on, or gets, goes over a side.
def hop_touch(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +j: Nat, +v: C.Stop, +eq: C.At(ts, j, q), +ev: {C.at_of(v) == j : Nat}, +h: M.Yes(C.hopped(p, q, ts, item, a, j, v)), o: M.Yes(C.is_oven_block(B.block_of(p))) | M.Yes(C.is_oven_block(B.block_of(q)))) -> M.Yes(is_turn(B.touching(p, q))):
  C.or_do(C.by_side(B.touching(p, q), p, q, ts, item, a, j, v), C.by_link(B.link_way(ts, p), v) || C.by_stack(p, ts, j, v), M.Yes(is_turn(B.touching(p, q))), h, +x => side_turn(B.touching(p, q), p, q, ts, item, a, j, v, x),
    +y => C.or_do(C.by_link(B.link_way(ts, p), v), C.by_stack(p, ts, j, v), M.Yes(is_turn(B.touching(p, q))), y, +x => Empty.absurd(M.Yes(is_turn(B.touching(p, q))), link_oven(p, q, ts, v, j, eq, ev, x, o)),
      +x => on_turn(B.touching(p, q), B.rot_of(p), C.stack_touch(C.ahead_of(ts, p), p, q, ts, j, eq, C.near_side(ts, p, B.rot_of(p)), M.right(B.stack_block(B.block_of(p)), B.is_place(C.ahead_of(ts, p), j), M.left(B.stack_block(B.block_of(p)) && B.is_place(C.ahead_of(ts, p), j), C.same_stop(C.Stop{j, Game.East{}, 0n}, v), x))))))

def into_oven(a: C.Letter, +h: M.Yes(C.suits(a, C.Oven{}))) -> {a == C.Mover{} : C.Letter}:
  match a:
    case C.Mover{}:
      {==}
    case C.Oven{}:
      Empty.absurd({C.Oven{} == C.Mover{} : C.Letter}, M.clash(h))
    case C.Far{}:
      Empty.absurd({C.Far{} == C.Mover{} : C.Letter}, M.clash(h))
    case C.Idle{}:
      Empty.absurd({C.Idle{} == C.Mover{} : C.Letter}, M.clash(h))

# ---- What feeds a maker ----

def fed_moves(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +j: Nat, +u: B.Tile, +i: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +o: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, m: Moves(tiles, ins, outs, item, j, u, i, t)) -> Empty:
  match m:
    case Inl{z}:
      (e0, z1) = z
      (o0, z2) = z1
      (+ml, c) = z2
      oven_moves(C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), o, ml)
    case Inr{Inl{z}}:
      (x, z1) = z
      (+gj, y) = x
      C.off(i, B.tlen(B.shift(tiles)), Empty, C.at_short(B.shift(tiles), i, t, e), gj)
    case Inr{Inr{z}}:
      (n, z1) = z
      (p, z2) = z1
      (ep, z3) = z2
      (cr, z4) = z3
      (hk, z5) = z4
      (nk, z6) = z5
      (x, near) = z6
      (+gj, y) = x
      C.off(i, B.tlen(B.shift(tiles)), Empty, C.at_short(B.shift(tiles), i, t, e), gj)

def fed_far(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +i: Nat, +v: C.Stop, +ev: {C.at_of(v) == i : Nat}, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +o: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, +h: M.Yes(C.hopped(u, t, C.ground(tiles, ins, outs), item, C.Stop{j, d, n1}, i, v)), x: Rest(tiles, ins, outs, j, u)) -> Empty:
  match x:
    case Inl{y}:
      fed_moves(tiles, ins, outs, item, j, u, i, t, e, o, moves(tiles, ins, outs, w, item, j, d, n1, u, eu, i, v, ev, t, C.in_site(tiles, ins, outs, i, t, e), h, Inl{y}))
    case Inr{Inl{Inl{z}}}:
      C.own_sink(tiles, ins, outs, w, i, t, e, C.from_out_belt(tiles, ins, outs, w, u, z, item, j, d, n1, i, v, t, C.in_site(tiles, ins, outs, i, t, e), h))
    case Inr{Inl{Inr{z}}}:
      C.from_void(u, C.ground(tiles, ins, outs), outs, z, item, j, d, n1, i, v, t, h)
    case Inr{Inr{y}}:
      fed_moves(tiles, ins, outs, item, j, u, i, t, e, o, moves(tiles, ins, outs, w, item, j, d, n1, u, eu, i, v, ev, t, C.in_site(tiles, ins, outs, i, t, e), h, Inr{y}))

def fed_by(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +j: Nat, +d: Game.Rot, +n1: Nat, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +i: Nat, +v: C.Stop, +ev: {C.at_of(v) == i : Nat}, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +ov: M.Yes(C.is_oven_block(B.block_of(t))), +o: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, +h: M.Yes(C.hopped(u, t, C.ground(tiles, ins, outs), item, C.Stop{j, d, n1}, i, v)), x: Sort(tiles, ins, outs, j, u)) -> Feeder(tiles, ins, outs, t):
  match x:
    case Inl{+e2}:
      (j, (u, (e2, (into_oven(C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), (%o : M.Yes(C.suits(C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), _))
        own_own_suits(tiles, ins, outs, item, j, d, n1, u, e2, i, v, t, e, h))), hop_touch(u, t, C.ground(tiles, ins, outs), item, C.Stop{j, d, n1}, i, v, C.in_site(tiles, ins, outs, i, t, e), ev, h, Inr{ov})))))
    case Inr{z}:
      (ge, y) = z
      Empty.absurd(Feeder(tiles, ins, outs, t), fed_far(tiles, ins, outs, w, item, j, d, n1, u, eu, i, v, ev, t, e, o, h, y))

def fed_first(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +o: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, h: C.Begin(tiles, ins, outs, item, C.Stop{i, d, n})) -> Empty:
  match h:
    case Inl{z}:
      (+en, l0) = z
      oven_moves(C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), o, C.in_letter(tiles, ins, outs, w, item, C.Stop{i, d, n}, C.enters_by(ins, C.ground(tiles, ins, outs), item, C.Stop{i, d, n}, en)))
    case Inr{f}:
      (n0, h1) = f
      (+p, h2) = h1
      (+c, h3) = h2
      (+q, h4) = h3
      (e0, h5) = h4
      (si, h6) = h5
      (eq, h7) = h6
      (a, h8) = h7
      (lt, h9) = h8
      (+ge, s0) = h9
      +sa = {s0 : M.Yes(C.same_stop(C.arrive(B.block_of(q), c, B.back(C.in_side(p)), 0n), C.Stop{i, d, n}))}
      C.off(i, B.tlen(B.shift(tiles)), Empty, C.at_short(B.shift(tiles), i, t, e), (%Equal.sym(Nat, i, c, C.stop_at(B.block_of(q), c, B.back(C.in_side(p)), 0n, C.Stop{i, d, n}, sa)) : M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), _))
        ge))

def fed_walk(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +i: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +ov: M.Yes(C.is_oven_block(B.block_of(t))), +o: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, +l: C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, C.body(i), r)) -> Feeder(tiles, ins, outs, t):
  match r:
    case Nil{}:
      Empty.absurd(Feeder(tiles, ins, outs, t), fed_first(tiles, ins, outs, w, item, i, Game.East{}, 0n, t, e, o, C.begins(tiles, ins, outs, w, item, C.body(i), l)))
    case Con{C.Stop{+j, +d2, +n2}, +r1}:
      +a = {C.body(i) : C.Stop}
      +b = {C.Stop{j, d2, n2} : C.Stop}
      +et = {C.in_site(tiles, ins, outs, i, t, e) : C.At(C.ground(tiles, ins, outs), i, t)}
      +h = {C.live_step(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, b, r1, l) : M.Yes(C.step(C.ground(tiles, ins, outs), item, b, a))}
      C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), C.ground(tiles, ins, outs), j, item, {==}, C.step_from(C.ground(tiles, ins, outs), item, b, a, h), Feeder(tiles, ins, outs, t), +q => +eq => fed_by(tiles, ins, outs, w, item, j, d2, n2, q, eq, i, a, {==}, t, e, ov, o, C.step_hop(C.ground(tiles, ins, outs), item, b, a, q, t, eq, et, h), kind(tiles, ins, outs, w, j, q, eq)))

# ---- What takes the silicon of a maker ----

def is_idle(a: C.Letter) -> Bool:
  match a:
    case C.Idle{}:
      True{}
    case C.Mover{}:
      False{}
    case C.Oven{}:
      False{}
    case C.Far{}:
      False{}

def node_shut(m: Maybe<&2, Game.Rot>, +p: B.Tile, q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +d: Game.Rot, +n: Nat, +j: Nat, +v: C.Stop, +z: {C.block_letter(B.block_of(q)) == C.Idle{} : C.Letter}, +h: M.Yes(C.by_side(m, p, q, ts, item, C.Stop{i, d, n}, j, v))) -> Empty:
  match m q:
    case None{} q:
      M.clash(h)
    case Some{+out} B.Tile{b, +x, +y, +r, +set, +to, +ls}:
      match b:
        case B.Smelter{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Smelter{}), C.Idle{}, z))
        case B.Conveyor{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Conveyor{}), C.Idle{}, z))
        case B.Titanium{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Titanium{}), C.Idle{}, z))
        case B.Armored{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Armored{}), C.Idle{}, z))
        case B.Plastanium{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Plastanium{}), C.Idle{}, z))
        case B.Junction{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Junction{}), C.Idle{}, z))
        case B.Bridge{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Bridge{}), C.Idle{}, z))
        case B.Phase{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Phase{}), C.Idle{}, z))
        case B.Sorter{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Sorter{}), C.Idle{}, z))
        case B.Inverted{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Inverted{}), C.Idle{}, z))
        case B.Router{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Router{}), C.Idle{}, z))
        case B.Distributor{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Distributor{}), C.Idle{}, z))
        case B.Overflow{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Overflow{}), C.Idle{}, z))
        case B.Underflow{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Underflow{}), C.Idle{}, z))
        case B.Unloader{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Unloader{}), C.Idle{}, z))
        case B.Driver{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Driver{}), C.Idle{}, z))
        case B.Void{}:
          M.clash(Equal.cong(C.Letter, Bool, is_idle, C.block_letter(B.Void{}), C.Idle{}, z))
        case B.Node{}:
          +q = {B.Tile{B.Node{}, x, y, r, set, to, ls} : B.Tile}
          C.or_do(C.gives(p, ts, i, d, out, item) && False{}, C.draws(B.block_of(p), q, item), Empty, M.right(C.same_stop(C.arrive(B.Node{}, j, out, n), v) && C.shallow(v), (C.gives(p, ts, i, d, out, item) && False{}) || C.draws(B.block_of(p), q, item), h), +x1 => M.clash(M.right(C.gives(p, ts, i, d, out, item), False{}, x1)), +x1 => M.clash(x1))

def oven_flat(b: B.Block, +o: M.Yes(C.is_oven_block(b))) -> {C.is_span(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Conveyor{}:
      Empty.absurd({C.is_span(B.Conveyor{}) == False{} : Bool}, M.clash(o))
    case B.Titanium{}:
      Empty.absurd({C.is_span(B.Titanium{}) == False{} : Bool}, M.clash(o))
    case B.Armored{}:
      Empty.absurd({C.is_span(B.Armored{}) == False{} : Bool}, M.clash(o))
    case B.Plastanium{}:
      Empty.absurd({C.is_span(B.Plastanium{}) == False{} : Bool}, M.clash(o))
    case B.Junction{}:
      Empty.absurd({C.is_span(B.Junction{}) == False{} : Bool}, M.clash(o))
    case B.Bridge{}:
      Empty.absurd({C.is_span(B.Bridge{}) == False{} : Bool}, M.clash(o))
    case B.Phase{}:
      Empty.absurd({C.is_span(B.Phase{}) == False{} : Bool}, M.clash(o))
    case B.Sorter{}:
      Empty.absurd({C.is_span(B.Sorter{}) == False{} : Bool}, M.clash(o))
    case B.Inverted{}:
      Empty.absurd({C.is_span(B.Inverted{}) == False{} : Bool}, M.clash(o))
    case B.Router{}:
      Empty.absurd({C.is_span(B.Router{}) == False{} : Bool}, M.clash(o))
    case B.Distributor{}:
      Empty.absurd({C.is_span(B.Distributor{}) == False{} : Bool}, M.clash(o))
    case B.Overflow{}:
      Empty.absurd({C.is_span(B.Overflow{}) == False{} : Bool}, M.clash(o))
    case B.Underflow{}:
      Empty.absurd({C.is_span(B.Underflow{}) == False{} : Bool}, M.clash(o))
    case B.Unloader{}:
      Empty.absurd({C.is_span(B.Unloader{}) == False{} : Bool}, M.clash(o))
    case B.Driver{}:
      Empty.absurd({C.is_span(B.Driver{}) == False{} : Bool}, M.clash(o))
    case B.Void{}:
      Empty.absurd({C.is_span(B.Void{}) == False{} : Bool}, M.clash(o))
    case B.Node{}:
      Empty.absurd({C.is_span(B.Node{}) == False{} : Bool}, M.clash(o))

def oven_loose(b: B.Block, +o: M.Yes(C.is_oven_block(b))) -> {B.stack_block(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Conveyor{}:
      Empty.absurd({B.stack_block(B.Conveyor{}) == False{} : Bool}, M.clash(o))
    case B.Titanium{}:
      Empty.absurd({B.stack_block(B.Titanium{}) == False{} : Bool}, M.clash(o))
    case B.Armored{}:
      Empty.absurd({B.stack_block(B.Armored{}) == False{} : Bool}, M.clash(o))
    case B.Plastanium{}:
      Empty.absurd({B.stack_block(B.Plastanium{}) == False{} : Bool}, M.clash(o))
    case B.Junction{}:
      Empty.absurd({B.stack_block(B.Junction{}) == False{} : Bool}, M.clash(o))
    case B.Bridge{}:
      Empty.absurd({B.stack_block(B.Bridge{}) == False{} : Bool}, M.clash(o))
    case B.Phase{}:
      Empty.absurd({B.stack_block(B.Phase{}) == False{} : Bool}, M.clash(o))
    case B.Sorter{}:
      Empty.absurd({B.stack_block(B.Sorter{}) == False{} : Bool}, M.clash(o))
    case B.Inverted{}:
      Empty.absurd({B.stack_block(B.Inverted{}) == False{} : Bool}, M.clash(o))
    case B.Router{}:
      Empty.absurd({B.stack_block(B.Router{}) == False{} : Bool}, M.clash(o))
    case B.Distributor{}:
      Empty.absurd({B.stack_block(B.Distributor{}) == False{} : Bool}, M.clash(o))
    case B.Overflow{}:
      Empty.absurd({B.stack_block(B.Overflow{}) == False{} : Bool}, M.clash(o))
    case B.Underflow{}:
      Empty.absurd({B.stack_block(B.Underflow{}) == False{} : Bool}, M.clash(o))
    case B.Unloader{}:
      Empty.absurd({B.stack_block(B.Unloader{}) == False{} : Bool}, M.clash(o))
    case B.Driver{}:
      Empty.absurd({B.stack_block(B.Driver{}) == False{} : Bool}, M.clash(o))
    case B.Void{}:
      Empty.absurd({B.stack_block(B.Void{}) == False{} : Bool}, M.clash(o))
    case B.Node{}:
      Empty.absurd({B.stack_block(B.Node{}) == False{} : Bool}, M.clash(o))

def goes_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +n0: Nat, +o: P.Outlet, +eo: C.OutAt(outs, n0, o), +g: C.Gap, +b0: B.Block, +one: {B.size(b0) == 1n : Nat}, +nu: M.Yes(Bool.not(C.is_unloader(b0))), +ns: {C.is_span(b0) == False{} : Bool}, +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u),
  +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), +qe: {B.outside(b0, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}) == u : B.Tile}) -> M.Yes(C.leaves(outs, C.ground(tiles, ins, outs), C.Stop{i, d, n})):
  +q = {B.outside(b0, C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), C.out_side(o), None{}) : B.Tile}
  let_leaves(tiles, ins, outs, w, i, d, n, t, e, n0, o, eo, C.let_go(tiles, C.ground(tiles, ins, outs), i, t, e, C.out_x(o), C.out_y(o), C.out_side(o), g, b0, C.out_side(o), one, nu, M.Silicon{}, d, C.looks(tiles, ins, outs, C.out_x(o), C.out_y(o), C.out_side(o), C.stand_out(tiles, ins, outs, w, n0, o, eo)),
    C.touch_ways(t, q, C.ground(tiles, ins, outs), M.Silicon{}, i, d, n, j, v, (%Equal.sym(B.Tile, q, u, qe) : C.At(C.ground(tiles, ins, outs), j, _)
      eu), ev, (%Equal.sym(B.Block, B.block_of(q), b0, C.outside_block(C.spot_out(C.out_x(o), C.out_y(o), C.out_side(o), g), b0, C.out_side(o), None{})) : {C.is_span(_) == False{} : Bool}
        ns), (%Equal.sym(B.Tile, q, u, qe) : M.Yes(C.hopped(t, _, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v))
      h))))

def goes_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), x: Dead(outs, C.ground(tiles, ins, outs), u)) -> M.Yes(C.leaves(outs, C.ground(tiles, ins, outs), C.Stop{i, d, n})):
  match x:
    case Inl{z}:
      (+n0, z1) = z
      (+o, z2) = z1
      (+eo, z3) = z2
      (+eq, z4) = z3
      goes_at(tiles, ins, outs, w, i, d, n, t, e, n0, o, eo, C.G1{}, B.Conveyor{}, {==}, {==}, {==}, j, v, ev, u, eu, h, belt_is(o, u, eq))
    case Inr{z}:
      (+n0, z1) = z
      (+o, z2) = z1
      (+g, z3) = z2
      (+eo, eq) = z3
      goes_at(tiles, ins, outs, w, i, d, n, t, e, n0, o, eo, g, B.Void{}, {==}, {==}, {==}, j, v, ev, u, eu, h, void_is(o, g, u, eq))

def out_oven(a: C.Letter, +h: M.Yes(C.suits(C.Oven{}, a))) -> {a == C.Mover{} : C.Letter} | {a == C.Idle{} : C.Letter}:
  match a:
    case C.Mover{}:
      Inl{{==}}
    case C.Oven{}:
      Empty.absurd({C.Oven{} == C.Mover{} : C.Letter} | {C.Oven{} == C.Idle{} : C.Letter}, M.clash(h))
    case C.Far{}:
      Empty.absurd({C.Far{} == C.Mover{} : C.Letter} | {C.Far{} == C.Idle{} : C.Letter}, M.clash(h))
    case C.Idle{}:
      Inr{{==}}

def port_oven(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +o: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, +l: Game.Link, +ol: M.Yes(C.over_link(t, l)), h: Hosted(tiles, ins, outs, l)) -> Empty:
  (+k, h1) = h
  (+u, a0) = h1
  +a = {a0 : Host(tiles, ins, outs, l, k, u)}
  +f = {(%C.found_at(C.ground(tiles, ins, outs), i, t, l, C.in_site(tiles, ins, outs, i, t, e), ol, C.world_apart(tiles, ins, outs, w)) : M.Yes(is_here(_, k))
    host_here(tiles, ins, outs, w, l, k, u, a)) : M.Yes(Nat.is_eq(i, k))}
  oven_moves(C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), o, (%Equal.sym(Nat, i, k, C.nat_true(i, k, f)) : {C.letter(_, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter}
    host_moves(tiles, ins, outs, l, k, u, a)))

def take_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +o: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, +j: Nat, +gj: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), +n0: Nat, +p: P.Inlet, +ep: C.InAt(ins, n0, p), x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), u)) -> Empty:
  match x:
    case Inl{z}:
      (+b, z1) = z
      (+kb, +eq) = z1
      port_oven(tiles, ins, outs, w, i, t, e, o, C.port_cell(C.in_x(p), C.in_y(p)), push_over(t, C.in_x(p), C.in_y(p), pushed_over(tiles, ins, outs, w, M.Silicon{}, i, d, n, t, e, j, v, ev, u, eu, n0, p, ep, b, kb, eq, h)), host_in(tiles, ins, outs, w, n0, p, ep, C.port_cell(C.in_x(p), C.in_y(p)), {==}))
    case Inr{z}:
      (+b, z1) = z
      (+kb, +eq) = z1
      M.clash((%o : M.Yes(C.suits(_, C.Far{}))
        (%C.far_letter(tiles, ins, outs, j, u, eu, gj) : M.Yes(C.suits(C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), _))
          own_far_suits(tiles, ins, outs, w, M.Silicon{}, i, d, n, t, e, j, v, u, eu, gj, n0, p, ep, b, kb, eq, h))))

def take_far(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +o: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, +j: Nat, +gj: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), x: Rest(tiles, ins, outs, j, u)) -> Empty:
  match x:
    case Inl{z}:
      (lj, z0) = z
      (+n0, z1) = z0
      (+p, z2) = z1
      (+ep, +eq) = z2
      take_ext(tiles, ins, outs, w, i, d, n, t, e, o, j, gj, v, ev, u, eu, h, n0, p, ep, C.ext_ways(p, B.shift(tiles), u, eq))
    case Inr{Inl{z}}:
      oven_moves(C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), o, C.out_letter(tiles, ins, outs, w, C.Stop{i, d, n}, C.leaves_by(outs, C.ground(tiles, ins, outs), C.Stop{i, d, n}, goes_out(tiles, ins, outs, w, i, d, n, t, e, j, v, ev, u, eu, h, z))))
    case Inr{Inr{z}}:
      (hi, z0) = z
      C.own_supply(tiles, ins, outs, w, i, t, e, u, z0, M.Silicon{}, d, n, j, v, eu, ev, h)

def take_own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +ov: M.Yes(C.is_oven_block(B.block_of(t))), +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(B.shift(tiles), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), y: {C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Mover{} : C.Letter} | {C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Idle{} : C.Letter}) -> Taker(tiles, ins, outs, t):
  match y:
    case Inl{+m}:
      (j, (u, (eu, (m, hop_touch(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v, C.in_site(tiles, ins, outs, j, u, eu), ev, h, Inl{ov})))))
    case Inr{+m}:
      Empty.absurd(Taker(tiles, ins, outs, t), node_shut(B.touching(t, u), t, u, C.ground(tiles, ins, outs), M.Silicon{}, i, d, n, j, v, Equal.trans(C.Letter, C.block_letter(B.block_of(u)), C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.Idle{}, Equal.sym(C.Letter, C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), C.block_letter(B.block_of(u)), C.own_letter(tiles, ins, outs, j, u, eu)), m),
        C.only_side(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v, oven_flat(B.block_of(t), ov), oven_loose(B.block_of(t), ov), h)))

def take_by(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +ov: M.Yes(C.is_oven_block(B.block_of(t))), +o: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, +j: Nat, +v: C.Stop, +ev: {C.at_of(v) == j : Nat}, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), M.Silicon{}, C.Stop{i, d, n}, j, v)), x: Sort(tiles, ins, outs, j, u)) -> Taker(tiles, ins, outs, t):
  match x:
    case Inl{+e2}:
      take_own(tiles, ins, outs, i, d, n, t, e, ov, j, v, ev, u, e2, h, out_oven(C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)), (%o : M.Yes(C.suits(_, C.letter(j, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs))))
        own_own_suits(tiles, ins, outs, M.Silicon{}, i, d, n, t, e, j, v, u, e2, h))))
    case Inr{z}:
      (+gj, y) = z
      Empty.absurd(Taker(tiles, ins, outs, t), take_far(tiles, ins, outs, w, i, d, n, t, e, o, j, gj, v, ev, u, eu, h, y))

def take_walk(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +ov: M.Yes(C.is_oven_block(B.block_of(t))), +o: {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}, +l: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, C.body(i), r)) -> Taker(tiles, ins, outs, t):
  match r:
    case Nil{}:
      Empty.absurd(Taker(tiles, ins, outs, t), C.own_sink(tiles, ins, outs, w, i, t, e, C.ends_void(tiles, ins, outs, C.body(i), t, C.in_site(tiles, ins, outs, i, t, e), l)))
    case Con{C.Stop{+j, +d2, +n2}, +r1}:
      +a = {C.body(i) : C.Stop}
      +b = {C.Stop{j, d2, n2} : C.Stop}
      +et = {C.in_site(tiles, ins, outs, i, t, e) : C.At(C.ground(tiles, ins, outs), i, t)}
      +h = {C.live_step(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, a, b, r1, l) : M.Yes(C.step(C.ground(tiles, ins, outs), M.Silicon{}, a, b))}
      C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), j), C.ground(tiles, ins, outs), j, M.Silicon{}, {==}, C.step_into(C.ground(tiles, ins, outs), M.Silicon{}, a, b, h), Taker(tiles, ins, outs, t), +q => +eq => take_by(tiles, ins, outs, w, i, Game.East{}, 0n, t, e, ov, o, j, b, {==}, q, eq, C.step_hop(C.ground(tiles, ins, outs), M.Silicon{}, a, b, t, q, et, eq, h), kind(tiles, ins, outs, w, j, q, eq)))

# ---- For designs ----

def touched_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +i: Nat, +t: B.Tile, +e: C.At(B.shift(tiles), i, t), +ov: M.Yes(C.is_oven_block(B.block_of(t))), +cs: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Coal{}, C.body(i), cs), +ss: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Sand{}, C.body(i), ss), +os: +List<C.Stop>, +lo: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, C.body(i), os)) -> Touched(tiles, ins, outs, i):
  +o = {C.oven_at(tiles, ins, outs, i, t, e, ov) : {C.letter(i, B.tlen(B.shift(tiles)), C.ground(tiles, ins, outs)) == C.Oven{} : C.Letter}}
  (t, (e, (fed_walk(cs, tiles, ins, outs, w, M.Coal{}, i, t, e, ov, o, lc), (fed_walk(ss, tiles, ins, outs, w, M.Sand{}, i, t, e, ov, o, ls), take_walk(os, tiles, ins, outs, w, i, t, e, ov, o, lo)))))

def touched_at(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +w: C.World(tiles, ins, outs), +i: Nat, +lt: M.Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}), i))), +cs: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Coal{}, C.body(i), cs), +ss: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), M.Sand{}, C.body(i), ss),
  +os: +List<C.Stop>, +lo: C.Lives(True{}, C.no_feeds(), C.ground(tiles, ins, outs), M.Silicon{}, C.body(i), os)) -> Touched(tiles, ins, outs, i):
  C.stands(cs, tiles, ins, outs, M.Coal{}, C.body(i), lc, Touched(tiles, ins, outs, i), +t => +e => touched_of(tiles, ins, outs, w, i, t, own_oven(wd, h, tiles, ins, outs, grid, w, i, t, e, lt), C.maker_oven(wd, h, tiles, ins, outs, grid, i, t, e, lt), cs, lc, ss, ls, os, lo))

def touched_go(+wd: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +w: C.World(tiles, ins, outs), +i: Nat, +lt: M.Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}), i))), x: C.Trailed(B.Design{B.Layout{wd, h, tiles}, ins, outs, grid}, i)) -> Touched(tiles, ins, outs, i):
  (a, r) = x
  (+cs, lc) = a
  (b, c) = r
  (+ss, ls) = b
  (+os, lo) = c
  touched_at(wd, h, tiles, ins, outs, grid, w, i, lt, cs, lc, ss, ls, os, lo)

# A maker of a legal design is touched by a mover of the print that hands it coal, by one that
# hands it sand and by one that takes its silicon. They can be the same.
def Contacts(+d: B.Design, +i: Nat) -> Type:
  Touched(B.tiles_of(d), L.inlets(d), C.outlets(d), i)

def contacts_legal(d: B.Design, +q: Rate.Request, +i: Nat, +lg: M.Yes(B.legal(d, q)), +m: M.Yes(C.maker(d, i))) -> Contacts(d, i):
  match d:
    case B.Design{B.Layout{+wd, +h, +tiles}, +ins, +outs, +grid}:
      +d0 = {B.Design{B.Layout{wd, h, tiles}, ins, outs, grid} : B.Design}
      touched_go(wd, h, tiles, ins, outs, grid, C.world_of(wd, h, tiles, ins, outs, grid, q, lg), i, C.maker_lit(d0, i, m), C.trailed(d0, i, m))

def contacts_open(+q: Rate.Request, +d: B.Design, +n: Nat, +w: C.Worked(q, d, n), +i: Nat, +m: M.Yes(C.maker(d, i))) -> Contacts(d, i):
  contacts_legal(d, M.split(q, Nat.sub(n, 1n)), i, C.legal_of(q, d, n, w), m)

def contacts(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n), +i: Nat, +m: M.Yes(C.maker(d, i))) -> Contacts(d, i):
  contacts_open(q, d, n, C.worked(q, d, n, w), i, m)

# With no more smelters (or anything else counted by s) than the share needs, there are as many makers.
def all_needed(+q: Rate.Request, +d: B.Design, +n: Nat, +s: Nat, +want: Yield.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n), +h: M.Yes(Nat.is_le(s, F.share_needs(q, n)))) -> M.Yes(Nat.is_le(s, C.makers(d))):
  A.le_trans(s, F.share_needs(q, n), C.makers(d), h, share_makers(q, d, n, want, pn, w))
