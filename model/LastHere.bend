import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastCheck.bend as V
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastRim.bend as D
import ./LastView.bend as W
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./SharedSize.bend as S

# Every block of a print in a box of w by h, whose smelters stand as in a frame, is one of the frame's smelters or on one
# of its seats (LastPlaced.all_here).

def below(+a: Nat, +b: Nat, +h: M.Yes(Nat.is_le(a, b))) -> M.Yes(Nat.is_lt(a, 1n+b)):
  A.le_lt_trans(a, b, 1n+b, h, A.lt_succ(b))

# ---- The table of a frame ----

# e lies under the block of size n with its corner at c.
def beneath(c: S.Cell, e: S.Cell, +n: Nat) -> Bool:
  match c e:
    case S.Cell{+i, +j} S.Cell{+u, +v}:
      M.inside(u, i, n) && M.inside(v, j, n)

def bumps_at(all: +List<S.Cell>, +o: S.Cell, +c: S.Cell, +n: Nat) -> Bool:
  match all:
    case Nil{}:
      False{}
    case Con{+e, r}:
      (S.under(o, e) && beneath(c, e, n)) || bumps_at(r, o, c, n)

# A block of size n at c lies over a smelter.
def bumps(ds: +List<S.Cell>, +all: +List<S.Cell>, +c: S.Cell, +n: Nat) -> Bool:
  match ds:
    case Nil{}:
      False{}
    case Con{+o, r}:
      bumps_at(all, o, c, n) || bumps(r, all, c, n)

def as_cell(c: S.Cell) -> G.Cell:
  match c:
    case S.Cell{i, j}:
      G.Cell{i, j}

def same_cell(a: G.Cell, b: S.Cell) -> Bool:
  match a b:
    case G.Cell{i, j} S.Cell{u, v}:
      Nat.is_eq(u, i) && Nat.is_eq(v, j)

def seat_here(ps: +List<G.Seat>, +n: Nat, +c: S.Cell) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{+p, r}:
      (Nat.is_eq(n, G.size_of(p)) && same_cell(G.at_of(p), c)) || seat_here(r, n, c)

def oven_here(os: +List<G.Cell>, +c: S.Cell) -> Bool:
  match os:
    case Nil{}:
      False{}
    case Con{+o, r}:
      same_cell(o, c) || oven_here(r, c)

# A block goes from c up to k tiles further.
def room(c: S.Cell, +k: Nat, +w: Nat, +h: Nat) -> Bool:
  match c:
    case S.Cell{+i, +j}:
      Nat.is_le(Nat.add(i, k), w) && Nat.is_le(Nat.add(j, k), h)

def fine(+g: G.Frame, +ds: +List<S.Cell>, +w: Nat, +h: Nat, +c: S.Cell, +k: Nat) -> Bool:
  Bool.not(room(c, k, w, h)) || (bumps(ds, S.cells(w, h), c, 1n+k) || seat_here(G.seats_of(g), 1n+k, c))

def all_fine(cs: +List<S.Cell>, +g: G.Frame, +ds: +List<S.Cell>, +w: Nat, +h: Nat) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, r}:
      (fine(g, ds, w, h, c, 0n) && (fine(g, ds, w, h, c, 1n) && fine(g, ds, w, h, c, 2n))) && all_fine(r, g, ds, w, h)

def all_ovens(ds: +List<S.Cell>, +os: +List<G.Cell>) -> Bool:
  match ds:
    case Nil{}:
      True{}
    case Con{+c, r}:
      oven_here(os, c) && all_ovens(r, os)

# The table: ds are the smelters of the drawing.
def table(+g: G.Frame, +ds: +List<S.Cell>, +w: Nat, +h: Nat) -> Bool:
  all_fine(S.cells(w, h), g, ds, w, h) && all_ovens(ds, G.ovens_of(g))

# ---- Reading it ----

def fine_at(cs: +List<S.Cell>, +c: S.Cell, +g: G.Frame, +ds: +List<S.Cell>, +w: Nat, +h: Nat, +m: M.Yes(S.has(cs, c)), +y: M.Yes(all_fine(cs, g, ds, w, h))) -> M.Yes(fine(g, ds, w, h, c, 0n) && (fine(g, ds, w, h, c, 1n) && fine(g, ds, w, h, c, 2n))):
  match cs:
    case Nil{}:
      Empty.absurd(M.Yes(fine(g, ds, w, h, c, 0n) && (fine(g, ds, w, h, c, 1n) && fine(g, ds, w, h, c, 2n))), M.clash(m))
    case Con{+b, +r}:
      +f = {fine(g, ds, w, h, b, 0n) && (fine(g, ds, w, h, b, 1n) && fine(g, ds, w, h, b, 2n)) : Bool}
      C.or_do(S.same(b, c), S.has(r, c), M.Yes(fine(g, ds, w, h, c, 0n) && (fine(g, ds, w, h, c, 1n) && fine(g, ds, w, h, c, 2n))), m,
        +z => (%S.same_eq(b, c, z) : M.Yes(fine(g, ds, w, h, _, 0n) && (fine(g, ds, w, h, _, 1n) && fine(g, ds, w, h, _, 2n)))
          M.left(f, all_fine(r, g, ds, w, h), y)), +z => fine_at(r, c, g, ds, w, h, z, M.right(f, all_fine(r, g, ds, w, h), y)))

def oven_at(ds: +List<S.Cell>, +c: S.Cell, +os: +List<G.Cell>, +m: M.Yes(S.has(ds, c)), +y: M.Yes(all_ovens(ds, os))) -> M.Yes(oven_here(os, c)):
  match ds:
    case Nil{}:
      Empty.absurd(M.Yes(oven_here(os, c)), M.clash(m))
    case Con{+b, +r}:
      C.or_do(S.same(b, c), S.has(r, c), M.Yes(oven_here(os, c)), m,
        +z => (%S.same_eq(b, c, z) : M.Yes(oven_here(os, _))
          M.left(oven_here(os, b), all_ovens(r, os), y)), +z => oven_at(r, c, os, z, M.right(oven_here(os, b), all_ovens(r, os), y)))

def eq_up(+p: Nat, +i: Nat, +j: Nat, +h: M.Yes(Nat.is_eq(i, j))) -> M.Yes(Nat.is_eq(Nat.add(p, i), Nat.add(p, j))):
  %C.nat_true(i, j, h) : M.Yes(Nat.is_eq(Nat.add(p, i), Nat.add(p, _)))
  V.nat_same(Nat.add(p, i))

def cell_up(o: G.Cell, +i: Nat, +j: Nat, +lx: Nat, +ly: Nat, +h: M.Yes(same_cell(o, S.Cell{i, j}))) -> M.Yes(Z.on_cell(Nat.add(3n+lx, i), Nat.add(3n+ly, j), lx, ly, o)):
  match o:
    case G.Cell{+u, +v}:
      M.joined(Nat.is_eq(Nat.add(3n+lx, i), Nat.add(3n+lx, u)), Nat.is_eq(Nat.add(3n+ly, j), Nat.add(3n+ly, v)), eq_up(3n+lx, i, u, M.left(Nat.is_eq(i, u), Nat.is_eq(j, v), h)), eq_up(3n+ly, j, v, M.right(Nat.is_eq(i, u), Nat.is_eq(j, v), h)))

def seat_up(ps: +List<G.Seat>, +n: Nat, +i: Nat, +j: Nat, +lx: Nat, +ly: Nat, +h: M.Yes(seat_here(ps, n, S.Cell{i, j}))) -> M.Yes(Z.some_seat(ps, n, Nat.add(3n+lx, i), Nat.add(3n+ly, j), lx, ly)):
  match ps:
    case Nil{}:
      h
    case Con{+p, +r}:
      +a = {Nat.is_eq(n, G.size_of(p)) : Bool}
      +x = {Nat.add(3n+lx, i) : Nat}
      +y = {Nat.add(3n+ly, j) : Nat}
      C.or_do(a && same_cell(G.at_of(p), S.Cell{i, j}), seat_here(r, n, S.Cell{i, j}), M.Yes(Z.some_seat(p <> r, n, x, y, lx, ly)), h,
        +z => C.or_l(a && Z.on_cell(x, y, lx, ly, G.at_of(p)), Z.some_seat(r, n, x, y, lx, ly), M.joined(a, Z.on_cell(x, y, lx, ly, G.at_of(p)), M.left(a, same_cell(G.at_of(p), S.Cell{i, j}), z), cell_up(G.at_of(p), i, j, lx, ly, M.right(a, same_cell(G.at_of(p), S.Cell{i, j}), z)))),
        +z => C.or_r(a && Z.on_cell(x, y, lx, ly, G.at_of(p)), Z.some_seat(r, n, x, y, lx, ly), seat_up(r, n, i, j, lx, ly, z)))

def oven_up(os: +List<G.Cell>, +i: Nat, +j: Nat, +lx: Nat, +ly: Nat, +h: M.Yes(oven_here(os, S.Cell{i, j}))) -> M.Yes(Z.some_oven(os, Nat.add(3n+lx, i), Nat.add(3n+ly, j), lx, ly)):
  match os:
    case Nil{}:
      h
    case Con{+o, +r}:
      +x = {Nat.add(3n+lx, i) : Nat}
      +y = {Nat.add(3n+ly, j) : Nat}
      C.or_do(same_cell(o, S.Cell{i, j}), oven_here(r, S.Cell{i, j}), M.Yes(Z.some_oven(o <> r, x, y, lx, ly)), h, +z => C.or_l(Z.on_cell(x, y, lx, ly, o), Z.some_oven(r, x, y, lx, ly), cell_up(o, i, j, lx, ly, z)),
        +z => C.or_r(Z.on_cell(x, y, lx, ly, o), Z.some_oven(r, x, y, lx, ly), oven_up(r, i, j, lx, ly, z)))

# ---- A block in the box ----

# x = 3 + l + i, and the block ends k tiles further, within w.
def Along(+l: Nat, +w: Nat, +x: Nat, +k: Nat) -> Type:
  &i:Nat -> M.Both({x == Nat.add(3n+l, i) : Nat}, M.Both(M.Yes(Nat.is_lt(0n, i)), M.Both(M.Yes(Nat.is_le(Nat.add(i, k), w)), M.Yes(True{}))))

def shift_one(+l: Nat, +s: Nat, +x: Nat, +e: {Nat.add(4n+l, s) == x : Nat}) -> {x == Nat.add(3n+l, 1n+s) : Nat}:
  %Equal.sym(Nat, Nat.add(l, 1n+s), 1n+Nat.add(l, s), A.add_succ(l, s)) : {x == 3n+_ : Nat}
  Equal.sym(Nat, Nat.add(4n+l, s), x, e)

def ends_in(+l: Nat, +w: Nat, +i: Nat, +k: Nat, +h: M.Yes(Nat.is_lt(Nat.add(Nat.add(3n+l, i), k), 4n+Nat.add(l, w)))) -> M.Yes(Nat.is_le(Nat.add(i, k), w)):
  S.le_drop(l, Nat.add(i, k), w, (%A.add_assoc(l, i, k) : M.Yes(Nat.is_le(_, Nat.add(l, w)))
    PF.lt_succ_e(Nat.add(Nat.add(l, i), k), Nat.add(l, w), h)))

def along(+l: Nat, +w: Nat, +x: Nat, +k: Nat, +lo: M.Yes(Nat.is_le(4n+l, x)), +hi: M.Yes(Nat.is_lt(Nat.add(x, k), 4n+Nat.add(l, w)))) -> Along(l, w, x, k):
  +s = {Nat.sub(x, 4n+l) : Nat}
  +e = {shift_one(l, s, x, A.add_sub_of_le(4n+l, x, lo)) : {x == Nat.add(3n+l, 1n+s) : Nat}}
  (1n+s, (e, ({==}, (ends_in(l, w, 1n+s, k, (%e : M.Yes(Nat.is_lt(Nat.add(_, k), 4n+Nat.add(l, w)))
    hi)), {==}))))

def inside_low(+x: Nat, +k: Nat) -> M.Yes(M.inside(x, x, 1n+k)):
  M.joined(Nat.is_le(x, x), Nat.is_lt(x, Nat.add(x, 1n+k)), A.le_refl(x), (%Equal.sym(Nat, Nat.add(x, 1n+k), 1n+Nat.add(x, k), A.add_succ(x, k)) : M.Yes(Nat.is_lt(x, _))
    below(x, Nat.add(x, k), A.le_add_r(x, k))))

def inside_high(+x: Nat, +k: Nat) -> M.Yes(M.inside(Nat.add(x, k), x, 1n+k)):
  M.joined(Nat.is_le(x, Nat.add(x, k)), Nat.is_lt(Nat.add(x, k), Nat.add(x, 1n+k)), A.le_add_r(x, k), (%Equal.sym(Nat, Nat.add(x, 1n+k), 1n+Nat.add(x, k), A.add_succ(x, k)) : M.Yes(Nat.is_lt(Nat.add(x, k), _))
    below(Nat.add(x, k), Nat.add(x, k), A.le_refl(Nat.add(x, k)))))

def in_parts(+l: Nat, +o: Nat, +w: Nat, +h: Nat, +u: Nat, +v: Nat, +y: M.Yes(C.in_box(D.box(l, o, w, h), Game.Link{u, v}))) ->
    M.Both(M.Both(M.Yes(Nat.is_le(4n+l, u)), M.Yes(Nat.is_lt(u, 4n+Nat.add(l, w)))), M.Both(M.Yes(Nat.is_le(4n+o, v)), M.Yes(Nat.is_lt(v, 4n+Nat.add(o, h))))):
  +a = {Nat.is_le(4n+l, u) && Nat.is_lt(u, 4n+Nat.add(l, w)) : Bool}
  +b = {Nat.is_le(4n+o, v) && Nat.is_lt(v, 4n+Nat.add(o, h)) : Bool}
  ((M.left(Nat.is_le(4n+l, u), Nat.is_lt(u, 4n+Nat.add(l, w)), M.left(a, b, y)), M.right(Nat.is_le(4n+l, u), Nat.is_lt(u, 4n+Nat.add(l, w)), M.left(a, b, y))),
    (M.left(Nat.is_le(4n+o, v), Nat.is_lt(v, 4n+Nat.add(o, h)), M.right(a, b, y)), M.right(Nat.is_le(4n+o, v), Nat.is_lt(v, 4n+Nat.add(o, h)), M.right(a, b, y))))

# The cell of a block of size 1 + k.
def Spot(+l: Nat, +o: Nat, +w: Nat, +h: Nat, +x: Nat, +y: Nat, +k: Nat) -> Type:
  Along(l, w, x, k) & Along(o, h, y, k)

def spot_of(+l: Nat, +o: Nat, +w: Nat, +h: Nat, +x: Nat, +y: Nat, +k: Nat, a: M.Both(M.Both(M.Yes(Nat.is_le(4n+l, x)), M.Yes(Nat.is_lt(x, 4n+Nat.add(l, w)))), M.Both(M.Yes(Nat.is_le(4n+o, y)), M.Yes(Nat.is_lt(y, 4n+Nat.add(o, h))))),
    b: M.Both(M.Both(M.Yes(Nat.is_le(4n+l, Nat.add(x, k))), M.Yes(Nat.is_lt(Nat.add(x, k), 4n+Nat.add(l, w)))), M.Both(M.Yes(Nat.is_le(4n+o, Nat.add(y, k))), M.Yes(Nat.is_lt(Nat.add(y, k), 4n+Nat.add(o, h)))))) -> Spot(l, o, w, h, x, y, k):
  (a1, a2) = a
  (lx, z1) = a1
  (ly, z2) = a2
  (b1, b2) = b
  (z3, hx) = b1
  (z4, hy) = b2
  (along(l, w, x, k, lx, hx), along(o, h, y, k, ly, hy))

def cover_at(+b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +k: Nat, +sz: {B.size(b) == 1n+k : Nat}, +u: Nat, +v: Nat, +h: M.Yes(M.inside(u, x, 1n+k) && M.inside(v, y, 1n+k))) -> M.Yes(C.over_link(B.Tile{b, x, y, r, i, to, ls}, Game.Link{u, v})):
  %Equal.sym(Nat, B.size(b), 1n+k, sz) : M.Yes(M.inside(u, x, _) && M.inside(v, y, _))
  h

def spot(+tiles: +List<B.Tile>, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +bx: {B.bounds(tiles) == D.box(l, o, w, h) : B.Bounds}, +m: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(B.shift(tiles), m, B.Tile{b, x, y, r, i, to, ls}), +k: Nat,
    +sz: {B.size(b) == 1n+k : Nat}) -> Spot(l, o, w, h, x, y, k):
  spot_of(l, o, w, h, x, y, k, in_parts(l, o, w, h, x, y, (%bx : M.Yes(C.in_box(_, Game.Link{x, y}))
      C.boxed(tiles, m, B.Tile{b, x, y, r, i, to, ls}, Game.Link{x, y}, e, cover_at(b, x, y, r, i, to, ls, k, sz, x, y, M.joined(M.inside(x, x, 1n+k), M.inside(y, y, 1n+k), inside_low(x, k), inside_low(y, k)))))),
    in_parts(l, o, w, h, Nat.add(x, k), Nat.add(y, k), (%bx : M.Yes(C.in_box(_, Game.Link{Nat.add(x, k), Nat.add(y, k)}))
      C.boxed(tiles, m, B.Tile{b, x, y, r, i, to, ls}, Game.Link{Nat.add(x, k), Nat.add(y, k)}, e, cover_at(b, x, y, r, i, to, ls, k, sz, Nat.add(x, k), Nat.add(y, k), M.joined(M.inside(Nat.add(x, k), x, 1n+k), M.inside(Nat.add(y, k), y, 1n+k), inside_high(x, k), inside_high(y, k)))))))

# ---- No block over a smelter ----

def inside_more(p: Nat, +a: Nat, +b: Nat, +n: Nat, y: M.Yes(M.inside(a, b, n))) -> M.Yes(M.inside(Nat.add(p, a), Nat.add(p, b), n)):
  match p:
    case 0n:
      y
    case 1n+q:
      inside_more(q, a, b, n, y)

def off_at(us: +List<B.Tile>, m: Nat, +t: B.Tile, +e: C.At(us, m, t), +x: Nat, +y: Nat, +h: M.Yes(Bool.not(PF.sm(t)) && B.covers(t, x, y))) -> M.Yes(S.off_k(us, False{}, x, y)):
  match us m:
    case Nil{} 0n:
      Empty.absurd(M.Yes(False{}), C.no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd(M.Yes(False{}), C.no_some(t, e))
    case Con{+u, +r} 0n:
      C.or_l(Bool.not(PF.sm(u)) && B.covers(u, x, y), S.off_k(r, False{}, x, y), (%Equal.sym(B.Tile, u, t, C.some_eq(u, t, e)) : M.Yes(Bool.not(PF.sm(_)) && B.covers(_, x, y))
        h))
    case Con{+u, +r} 1n++j:
      C.or_r(Bool.not(PF.sm(u)) && B.covers(u, x, y), S.off_k(r, False{}, x, y), off_at(r, j, t, e, x, y, h))

def corner_in(us: +List<B.Tile>, m: Nat, +t: B.Tile, +e: C.At(us, m, t), +p: Nat, +q: Nat, +c: S.Cell, +h: M.Yes(S.corner(t, p, q, c))) -> M.Yes(S.corner_at(us, p, q, c)):
  match us m:
    case Nil{} 0n:
      Empty.absurd(M.Yes(False{}), C.no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd(M.Yes(False{}), C.no_some(t, e))
    case Con{+u, +r} 0n:
      C.or_l(S.corner(u, p, q, c), S.corner_at(r, p, q, c), (%Equal.sym(B.Tile, u, t, C.some_eq(u, t, e)) : M.Yes(S.corner(_, p, q, c))
        h))
    case Con{+u, +r} 1n++j:
      C.or_r(S.corner(u, p, q, c), S.corner_at(r, p, q, c), corner_in(r, j, t, e, p, q, c, h))

def meet(e: S.Cell, s: S.Cell, +us: +List<B.Tile>, +l: Nat, +o: Nat, +m: Nat, +b: B.Block, +i: Nat, +j: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +k: Nat, +ap: M.Yes(B.apart(us)), +sz: {B.size(b) == 1n+k : Nat}, +ns: M.Yes(Bool.not(PF.smelts(b))),
    +at: C.At(us, m, B.Tile{b, Nat.add(3n+l, i), Nat.add(3n+o, j), r, it, to, ls}), +co: M.Yes(S.corner_at(us, 3n+l, 3n+o, s)), +un: M.Yes(S.under(s, e)), +be: M.Yes(beneath(S.Cell{i, j}, e, 1n+k))) -> Empty:
  match e s:
    case S.Cell{+u, +v} S.Cell{+f, +g}:
      +x = {Nat.add(3n+l, u) : Nat}
      +y = {Nat.add(3n+o, v) : Nat}
      S.one_kind(us, False{}, x, y, ap, S.corner_on(us, 3n+l, 3n+o, f, g, u, v, co, un), off_at(us, m, B.Tile{b, Nat.add(3n+l, i), Nat.add(3n+o, j), r, it, to, ls}, at, x, y,
        M.joined(Bool.not(PF.smelts(b)), B.covers(B.Tile{b, Nat.add(3n+l, i), Nat.add(3n+o, j), r, it, to, ls}, x, y), ns, cover_at(b, Nat.add(3n+l, i), Nat.add(3n+o, j), r, it, to, ls, k, sz, x, y,
          M.joined(M.inside(x, Nat.add(3n+l, i), 1n+k), M.inside(y, Nat.add(3n+o, j), 1n+k), inside_more(3n+l, u, i, 1n+k, M.left(M.inside(u, i, 1n+k), M.inside(v, j, 1n+k), be)), inside_more(3n+o, v, j, 1n+k, M.right(M.inside(u, i, 1n+k), M.inside(v, j, 1n+k), be)))))))

def meet_any(all: +List<S.Cell>, +s: S.Cell, +us: +List<B.Tile>, +l: Nat, +o: Nat, +m: Nat, +b: B.Block, +i: Nat, +j: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +k: Nat, +ap: M.Yes(B.apart(us)), +sz: {B.size(b) == 1n+k : Nat}, +ns: M.Yes(Bool.not(PF.smelts(b))),
    +at: C.At(us, m, B.Tile{b, Nat.add(3n+l, i), Nat.add(3n+o, j), r, it, to, ls}), +co: M.Yes(S.corner_at(us, 3n+l, 3n+o, s)), +h: M.Yes(bumps_at(all, s, S.Cell{i, j}, 1n+k))) -> Empty:
  match all:
    case Nil{}:
      M.clash(h)
    case Con{+e, +rest}:
      C.or_do(S.under(s, e) && beneath(S.Cell{i, j}, e, 1n+k), bumps_at(rest, s, S.Cell{i, j}, 1n+k), Empty, h,
        +z => meet(e, s, us, l, o, m, b, i, j, r, it, to, ls, k, ap, sz, ns, at, co, M.left(S.under(s, e), beneath(S.Cell{i, j}, e, 1n+k), z), M.right(S.under(s, e), beneath(S.Cell{i, j}, e, 1n+k), z)),
        +z => meet_any(rest, s, us, l, o, m, b, i, j, r, it, to, ls, k, ap, sz, ns, at, co, z))

def no_bumps(ds: +List<S.Cell>, +all: +List<S.Cell>, +us: +List<B.Tile>, +l: Nat, +o: Nat, +m: Nat, +b: B.Block, +i: Nat, +j: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +k: Nat, +ap: M.Yes(B.apart(us)), +sz: {B.size(b) == 1n+k : Nat}, +ns: M.Yes(Bool.not(PF.smelts(b))),
    +at: C.At(us, m, B.Tile{b, Nat.add(3n+l, i), Nat.add(3n+o, j), r, it, to, ls}), +ev: M.Yes(S.every(ds, us, 3n+l, 3n+o)), +h: M.Yes(bumps(ds, all, S.Cell{i, j}, 1n+k))) -> Empty:
  match ds:
    case Nil{}:
      M.clash(h)
    case Con{+s, +rest}:
      C.or_do(bumps_at(all, s, S.Cell{i, j}, 1n+k), bumps(rest, all, S.Cell{i, j}, 1n+k), Empty, h,
        +z => meet_any(all, s, us, l, o, m, b, i, j, r, it, to, ls, k, ap, sz, ns, at, M.left(S.corner_at(us, 3n+l, 3n+o, s), S.every(rest, us, 3n+l, 3n+o), ev), z),
        +z => no_bumps(rest, all, us, l, o, m, b, i, j, r, it, to, ls, k, ap, sz, ns, at, M.right(S.corner_at(us, 3n+l, 3n+o, s), S.every(rest, us, 3n+l, 3n+o), ev), z))

# ---- Each block ----

# What the lookup needs of the print. ds: the corners of its smelters, all of them.
def Drawn(+tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>) -> Data:
  M.Both({B.bounds(tiles) == D.box(l, o, 1n+w, 1n+h) : B.Bounds}, M.Both(M.Yes(B.apart(B.shift(tiles))), M.Both({S.gather(S.cells(w, h), B.shift(tiles), 3n+l, 3n+o, Nil{}) == ds : +List<S.Cell>}, M.Yes(table(g, ds, 1n+w, 1n+h)))))

def d_box(+tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>, d: Drawn(tiles, g, l, o, w, h, ds)) -> {B.bounds(tiles) == D.box(l, o, 1n+w, 1n+h) : B.Bounds}:
  (a, b) = d
  a

def d_apart(+tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>, d: Drawn(tiles, g, l, o, w, h, ds)) -> M.Yes(B.apart(B.shift(tiles))):
  (a, b) = d
  (c, e) = b
  c

def d_all(+tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>, d: Drawn(tiles, g, l, o, w, h, ds)) -> {S.gather(S.cells(w, h), B.shift(tiles), 3n+l, 3n+o, Nil{}) == ds : +List<S.Cell>}:
  (a, b) = d
  (c, e) = b
  (f, t) = e
  f

def d_table(+tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>, d: Drawn(tiles, g, l, o, w, h, ds)) -> M.Yes(table(g, ds, 1n+w, 1n+h)):
  (a, b) = d
  (c, e) = b
  (f, t) = e
  t

def d_every(+tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>, +d: Drawn(tiles, g, l, o, w, h, ds)) -> M.Yes(S.every(ds, B.shift(tiles), 3n+l, 3n+o)):
  %d_all(tiles, g, l, o, w, h, ds, d) : M.Yes(S.every(_, B.shift(tiles), 3n+l, 3n+o))
  S.every_gather(S.cells(w, h), B.shift(tiles), 3n+l, 3n+o, Nil{}, {==})

def fine_of(k: Nat, +g: G.Frame, +ds: +List<S.Cell>, +w: Nat, +h: Nat, +c: S.Cell, +sm: M.Yes(Nat.is_lt(k, 3n)), +y: M.Yes(fine(g, ds, w, h, c, 0n) && (fine(g, ds, w, h, c, 1n) && fine(g, ds, w, h, c, 2n)))) -> M.Yes(fine(g, ds, w, h, c, k)):
  match k:
    case 0n:
      M.left(fine(g, ds, w, h, c, 0n), fine(g, ds, w, h, c, 1n) && fine(g, ds, w, h, c, 2n), y)
    case 1n:
      M.left(fine(g, ds, w, h, c, 1n), fine(g, ds, w, h, c, 2n), M.right(fine(g, ds, w, h, c, 0n), fine(g, ds, w, h, c, 1n) && fine(g, ds, w, h, c, 2n), y))
    case 2n:
      M.right(fine(g, ds, w, h, c, 1n), fine(g, ds, w, h, c, 2n), M.right(fine(g, ds, w, h, c, 0n), fine(g, ds, w, h, c, 1n) && fine(g, ds, w, h, c, 2n), y))
    case 3n++n:
      Empty.absurd(M.Yes(fine(g, ds, w, h, c, 3n+n)), V.none_below(n, sm))

def in_all(+w: Nat, +h: Nat, +i: Nat, +j: Nat, +k: Nat, +pi: M.Yes(Nat.is_lt(0n, i)), +pj: M.Yes(Nat.is_lt(0n, j)), +ri: M.Yes(Nat.is_le(Nat.add(i, k), w)), +rj: M.Yes(Nat.is_le(Nat.add(j, k), h))) -> M.Yes(S.has(S.cells(w, h), S.Cell{i, j})):
  S.in_cells(w, h, i, j, pi, A.le_trans(i, Nat.add(i, k), w, A.le_add_r(i, k), ri), pj, A.le_trans(j, Nat.add(j, k), h, A.le_add_r(j, k), rj))

# A block that isn't a smelter is on a seat.
def seat_it(+tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>, +d: Drawn(tiles, g, l, o, w, h, ds), +m: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(B.shift(tiles), m, B.Tile{b, x, y, r, it, to, ls}), +k: Nat,
    +sz: {B.size(b) == 1n+k : Nat}, +sm: M.Yes(Nat.is_lt(k, 3n)), +ns: M.Yes(Bool.not(PF.smelts(b))), s: Spot(l, o, 1n+w, 1n+h, x, y, k)) -> M.Yes(Z.some_seat(G.seats_of(g), 1n+k, x, y, l, o)):
  (a, c) = s
  (+i, a1) = a
  (+ex, a2) = a1
  (+pi, a3) = a2
  (+ri, z1) = a3
  (+j, c1) = c
  (+ey, c2) = c1
  (+pj, c3) = c2
  (+rj, z2) = c3
  +us = {B.shift(tiles) : +List<B.Tile>}
  +cs = {S.cells(1n+w, 1n+h) : +List<S.Cell>}
  +c0 = {S.Cell{i, j} : S.Cell}
  +e1 = {(%ey : C.At(us, m, B.Tile{b, Nat.add(3n+l, i), _, r, it, to, ls})
    (%ex : C.At(us, m, B.Tile{b, _, y, r, it, to, ls})
      e)) : C.At(us, m, B.Tile{b, Nat.add(3n+l, i), Nat.add(3n+o, j), r, it, to, ls})}
  +f = {fine_of(k, g, ds, 1n+w, 1n+h, c0, sm, fine_at(cs, c0, g, ds, 1n+w, 1n+h, in_all(1n+w, 1n+h, i, j, k, pi, pj, ri, rj), M.left(all_fine(cs, g, ds, 1n+w, 1n+h), all_ovens(ds, G.ovens_of(g)), d_table(tiles, g, l, o, w, h, ds, d)))) : M.Yes(fine(g, ds, 1n+w, 1n+h, c0, k))}
  +bs = {bumps(ds, cs, c0, 1n+k) : Bool}
  +sh = {seat_here(G.seats_of(g), 1n+k, c0) : Bool}
  +f2 = {(%M.joined(Nat.is_le(Nat.add(i, k), 1n+w), Nat.is_le(Nat.add(j, k), 1n+h), ri, rj) : M.Yes(Bool.not(_) || (bs || sh))
    f) : M.Yes(bs || sh)}
  %Equal.sym(Nat, x, Nat.add(3n+l, i), ex) : M.Yes(Z.some_seat(G.seats_of(g), 1n+k, _, y, l, o))
  %Equal.sym(Nat, y, Nat.add(3n+o, j), ey) : M.Yes(Z.some_seat(G.seats_of(g), 1n+k, Nat.add(3n+l, i), _, l, o))
  seat_up(G.seats_of(g), 1n+k, i, j, l, o, C.or_do(bs, sh, M.Yes(sh), f2, +z => Empty.absurd(M.Yes(sh), no_bumps(ds, cs, us, l, o, m, b, i, j, r, it, to, ls, k, d_apart(tiles, g, l, o, w, h, ds, d), sz, ns, e1, d_every(tiles, g, l, o, w, h, ds, d), z)), +z => z))

def has_keep(b: Bool, +c: S.Cell, +a: S.Cell, +acc: +List<S.Cell>, +h: M.Yes(S.has(acc, c))) -> M.Yes(S.has(S.keep(b, a, acc), c)):
  match b:
    case True{}:
      C.or_r(S.same(a, c), S.has(acc, c), h)
    case False{}:
      h

def gather_old(cs: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>, +c: S.Cell, +h: M.Yes(S.has(acc, c))) -> M.Yes(S.has(S.gather(cs, us, p, q, acc), c)):
  match cs:
    case Nil{}:
      h
    case Con{+a, +r}:
      gather_old(r, us, p, q, S.keep(S.corner_at(us, p, q, a), a, acc), c, has_keep(S.corner_at(us, p, q, a), c, a, acc, h))

def keep_here(b: Bool, +a: S.Cell, +c: S.Cell, +acc: +List<S.Cell>, +h: M.Yes(b), +s: M.Yes(S.same(a, c))) -> M.Yes(S.has(S.keep(b, a, acc), c)):
  match b:
    case True{}:
      C.or_l(S.same(a, c), S.has(acc, c), s)
    case False{}:
      Empty.absurd(M.Yes(S.has(acc, c)), M.clash(h))

# A corner of a smelter is in the drawing.
def gather_has(cs: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>, +c: S.Cell, +h: M.Yes(S.has(cs, c)), +co: M.Yes(S.corner_at(us, p, q, c))) -> M.Yes(S.has(S.gather(cs, us, p, q, acc), c)):
  match cs:
    case Nil{}:
      Empty.absurd(M.Yes(S.has(acc, c)), M.clash(h))
    case Con{+a, +r}:
      C.or_do(S.same(a, c), S.has(r, c), M.Yes(S.has(S.gather(a <> r, us, p, q, acc), c)), h,
        +z => gather_old(r, us, p, q, S.keep(S.corner_at(us, p, q, a), a, acc), c, keep_here(S.corner_at(us, p, q, a), a, c, acc, (%Equal.sym(S.Cell, a, c, S.same_eq(a, c, z)) : M.Yes(S.corner_at(us, p, q, _))
          co), z)), +z => gather_has(r, us, p, q, S.keep(S.corner_at(us, p, q, a), a, acc), c, z, co))

def one_less(+i: Nat, +w: Nat, +h: M.Yes(Nat.is_le(Nat.add(i, 1n), 1n+w))) -> M.Yes(Nat.is_le(i, w)):
  (%PF.add_one(i) : M.Yes(Nat.is_le(_, 1n+w))
    h)

# A smelter is one of the frame's.
def oven_it(+tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>, +d: Drawn(tiles, g, l, o, w, h, ds), +m: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(B.shift(tiles), m, B.Tile{B.Smelter{}, x, y, r, it, to, ls}), s: Spot(l, o, 1n+w, 1n+h, x, y, 1n)) ->
    M.Yes(Z.some_oven(G.ovens_of(g), x, y, l, o)):
  (a, c) = s
  (+i, a1) = a
  (+ex, a2) = a1
  (+pi, a3) = a2
  (+ri, z1) = a3
  (+j, c1) = c
  (+ey, c2) = c1
  (+pj, c3) = c2
  (+rj, z2) = c3
  +us = {B.shift(tiles) : +List<B.Tile>}
  +c0 = {S.Cell{i, j} : S.Cell}
  +li = {one_less(i, w, ri) : M.Yes(Nat.is_le(i, w))}
  +lj = {one_less(j, h, rj) : M.Yes(Nat.is_le(j, h))}
  +co = {corner_in(us, m, B.Tile{B.Smelter{}, x, y, r, it, to, ls}, e, 3n+l, 3n+o, c0, M.joined(Nat.is_eq(x, Nat.add(3n+l, i)), Nat.is_eq(y, Nat.add(3n+o, j)), (%ex : M.Yes(Nat.is_eq(x, _))
    V.nat_same(x)), (%ey : M.Yes(Nat.is_eq(y, _))
    V.nat_same(y)))) : M.Yes(S.corner_at(us, 3n+l, 3n+o, c0))}
  %Equal.sym(Nat, x, Nat.add(3n+l, i), ex) : M.Yes(Z.some_oven(G.ovens_of(g), _, y, l, o))
  %Equal.sym(Nat, y, Nat.add(3n+o, j), ey) : M.Yes(Z.some_oven(G.ovens_of(g), Nat.add(3n+l, i), _, l, o))
  oven_up(G.ovens_of(g), i, j, l, o, oven_at(ds, c0, G.ovens_of(g), (%d_all(tiles, g, l, o, w, h, ds, d) : M.Yes(S.has(_, c0))
    gather_has(S.cells(w, h), us, 3n+l, 3n+o, Nil{}, c0, S.in_cells(w, h, i, j, pi, li, pj, lj), co)), M.right(all_fine(S.cells(1n+w, 1n+h), g, ds, 1n+w, 1n+h), all_ovens(ds, G.ovens_of(g)), d_table(tiles, g, l, o, w, h, ds, d))))

def block_here(b: B.Block, +tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>, +d: Drawn(tiles, g, l, o, w, h, ds), +m: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(B.shift(tiles), m, B.Tile{b, x, y, r, it, to, ls})) ->
    M.Yes(Z.here(B.Tile{b, x, y, r, it, to, ls}, g, l, o)):
  match b:
    case B.Smelter{}:
      C.or_l(Z.some_oven(G.ovens_of(g), x, y, l, o), False{}, oven_it(tiles, g, l, o, w, h, ds, d, m, x, y, r, it, to, ls, e, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Smelter{}, x, y, r, it, to, ls, e, 1n, {==})))
    case B.Node{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Node{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Node{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Conveyor{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Conveyor{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Conveyor{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Titanium{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Titanium{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Titanium{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Armored{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Armored{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Armored{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Plastanium{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Plastanium{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Plastanium{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Junction{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Junction{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Junction{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Bridge{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Bridge{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Bridge{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Phase{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Phase{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Phase{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Sorter{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Sorter{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Sorter{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Inverted{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Inverted{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Inverted{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Router{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Router{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Router{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Distributor{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Distributor{}, x, y, r, it, to, ls, e, 1n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Distributor{}, x, y, r, it, to, ls, e, 1n, {==}))
    case B.Overflow{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Overflow{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Overflow{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Underflow{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Underflow{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Underflow{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Unloader{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Unloader{}, x, y, r, it, to, ls, e, 0n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Unloader{}, x, y, r, it, to, ls, e, 0n, {==}))
    case B.Driver{}:
      seat_it(tiles, g, l, o, w, h, ds, d, m, B.Driver{}, x, y, r, it, to, ls, e, 2n, {==}, {==}, {==}, spot(tiles, l, o, 1n+w, 1n+h, d_box(tiles, g, l, o, w, h, ds, d), m, B.Driver{}, x, y, r, it, to, ls, e, 2n, {==}))
    case B.Void{}:
      {==}

def tile_here(t: B.Tile, +tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>, +d: Drawn(tiles, g, l, o, w, h, ds), +m: Nat, +e: C.At(B.shift(tiles), m, t)) -> M.Yes(Z.here(t, g, l, o)):
  match t:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      block_here(b, tiles, g, l, o, w, h, ds, d, m, x, y, r, it, to, ls, e)

# ---- All of them ----

def Odd(+ts: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat) -> Type:
  &m:Nat -> (&t:B.Tile -> (C.At(ts, m, t) & {Z.here(t, g, l, o) == False{} : Bool}))

def odd_more(+u: B.Tile, +r: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, h: Odd(r, g, l, o)) -> Odd(u <> r, g, l, o):
  (m, a) = h
  (1n+m, a)

def odd_go(b: Bool, +u: B.Tile, +r: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +h: {Z.here(u, g, l, o) == b : Bool}, s: M.Yes(Z.all_here(r, g, l, o)) | Odd(r, g, l, o)) -> M.Yes(b && Z.all_here(r, g, l, o)) | Odd(u <> r, g, l, o):
  match b s:
    case False{} s:
      Inr{(0n, (u, ({==}, h)))}
    case True{} Inl{a}:
      Inl{a}
    case True{} Inr{a}:
      Inr{odd_more(u, r, g, l, o, a)}

def odd(ts: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat) -> M.Yes(Z.all_here(ts, g, l, o)) | Odd(ts, g, l, o):
  match ts:
    case Nil{}:
      Inl{{==}}
    case Con{+u, +r}:
      odd_go(Z.here(u, g, l, o), u, r, g, l, o, {==}, odd(r, g, l, o))

def none_odd(+tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>, +d: Drawn(tiles, g, l, o, w, h, ds), s: M.Yes(Z.all_here(B.shift(tiles), g, l, o)) | Odd(B.shift(tiles), g, l, o)) -> M.Yes(Z.all_here(B.shift(tiles), g, l, o)):
  match s:
    case Inl{a}:
      a
    case Inr{(+m, (+t, (+e, n)))}:
      Empty.absurd(M.Yes(Z.all_here(B.shift(tiles), g, l, o)), Z.both(Z.here(t, g, l, o), tile_here(t, tiles, g, l, o, w, h, ds, d, m, e), n))

def all_here(+tiles: +List<B.Tile>, +g: G.Frame, +l: Nat, +o: Nat, +w: Nat, +h: Nat, +ds: +List<S.Cell>, +d: Drawn(tiles, g, l, o, w, h, ds)) -> M.Yes(Z.all_here(B.shift(tiles), g, l, o)):
  none_odd(tiles, g, l, o, w, h, ds, d, odd(B.shift(tiles), g, l, o))
