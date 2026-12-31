import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorGround.bend as U
import ./FloorLimit.bend as Li
import ./FloorPrint.bend as W
import ./FloorRim.bend as Q
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorSums.bend as Sm
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./AnySupply.bend as S
import ./KilnSize.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# HOW MANY SIDES ON THE RIM A PRINT NEEDS FOR ITS PORTS. Each item that comes from
# outside has an inlet, and the goal an outlet. Each looks out of the box through
# a side of a carrying tile, and no two through the same side, as what stands
# outside them would overlap (KilnSize.no_twins, no_loop). With that,
# FloorLimit.ground holds for the scan that also counts sides (ground_doors).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def not_i(b: Bool, f: Yes(b) -> Empty) -> Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(Yes(Bool.not(True{})), f({==}))
    case False{}:
      {==}

# ---- Doors ----

# An inlet or outlet at x, y that looks out to the side f.
type Door is Data:
  Door{x: Nat, y: Nat, f: Game.Rot}

def count(ds: +List<Door>) -> Nat:
  match ds:
    case Nil{}:
      0n
    case Con{d, r}:
      1n+count(r)

def spotted(d: Door, +b: B.Bounds, +c: T.Cell, +f: Game.Rot) -> Bool:
  match d:
    case Door{+x, +y, g}:
      Bool.and(T.same(Q.cell(b, x, y), c), P.same_rot(g, f))

def hits(ds: +List<Door>, +b: B.Bounds, +c: T.Cell, +f: Game.Rot) -> Nat:
  match ds:
    case Nil{}:
      0n
    case Con{d, r}:
      Nat.add(R.bit(spotted(d, b, c, f)), hits(r, b, c, f))

def fine(d: Door, +b: B.Bounds, +os: +List<R.Sq>) -> Bool:
  match d:
    case Door{+x, +y, +f}:
      Bool.and(W.gate(b, os, x, y, f), K.cell_in(b, x, y))

def good(ds: +List<Door>, +b: B.Bounds, +os: +List<R.Sq>) -> Bool:
  match ds:
    case Nil{}:
      True{}
    case Con{d, r}:
      Bool.and(fine(d, b, os), good(r, b, os))

def alike(d: Door, e: Door) -> Bool:
  match d e:
    case Door{x, y, f} Door{p, q, g}:
      Bool.and(Nat.is_eq(x, p), Bool.and(Nat.is_eq(y, q), P.same_rot(f, g)))

def other(ds: +List<Door>, +d: Door) -> Bool:
  match ds:
    case Nil{}:
      True{}
    case Con{e, r}:
      Bool.and(Bool.not(alike(d, e)), other(r, d))

def differ(ds: +List<Door>) -> Bool:
  match ds:
    case Nil{}:
      True{}
    case Con{+d, +r}:
      Bool.and(other(r, d), differ(r))

# The side f of c is on the rim.
def opens(c: T.Cell, f: Game.Rot, +w: Nat, +h: Nat) -> Bool:
  match c f:
    case T.Cell{+i, +j} Game.East{}:
      T.next(i, w)
    case T.Cell{+i, +j} Game.North{}:
      T.next(j, h)
    case T.Cell{+i, +j} Game.West{}:
      Nat.is_eq(i, 0n)
    case T.Cell{+i, +j} Game.South{}:
      Nat.is_eq(j, 0n)

def same_eq(a: T.Cell, c: T.Cell, y: Yes(T.same(a, c))) -> {a == c : T.Cell}:
  match a c:
    case T.Cell{+i, +j} T.Cell{+p, +q}:
      +z = {y : Yes(Bool.and(Nat.is_eq(i, p), Nat.is_eq(j, q)))}
      %A.eq_of_is_eq(i, p, R.and_l(Nat.is_eq(i, p), Nat.is_eq(j, q), z)) : {T.Cell{i, j} == T.Cell{_, q} : T.Cell}
      Equal.cong(Nat, T.Cell, k => T.Cell{i, k}, j, q, A.eq_of_is_eq(j, q, R.and_r(Nat.is_eq(i, p), Nat.is_eq(j, q), z)))

def same_self(a: T.Cell) -> Yes(T.same(a, a)):
  match a:
    case T.Cell{+i, +j}:
      R.and_i(Nat.is_eq(i, i), Nat.is_eq(j, j), A.is_eq_refl(i), A.is_eq_refl(j))

def end_eq(+l: Nat, +x: Nat, +r: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_lt(x, r)), +c: Yes(Nat.is_le(r, 1n+x))) -> Yes(T.next(Nat.sub(x, l), Nat.sub(r, l))):
  %A.le_antisym(1n+Nat.sub(x, l), Nat.sub(r, l), A.succ_le_of_lt(Nat.sub(x, l), Nat.sub(r, l), K.lt_sub(l, x, r, a, b)), K.rim_sub(l, x, r, a, c)) : Yes(Nat.is_eq(1n+Nat.sub(x, l), _))
  A.is_eq_refl(1n+Nat.sub(x, l))

def low_eq(+l: Nat, +x: Nat, +c: Yes(Nat.is_le(x, l))) -> Yes(Nat.is_eq(Nat.sub(x, l), 0n)):
  %Equal.sym(Nat, Nat.sub(x, l), 0n, A.le_zero(Nat.sub(x, l), K.low_sub(l, x, c))) : Yes(Nat.is_eq(_, 0n))
  {==}

def way_out(b: B.Bounds, +x: Nat, +y: Nat, f: Game.Rot, +o: Yes(B.looks_out(b, x, y, f)), +i: Yes(K.cell_in(b, x, y))) -> Yes(opens(Q.cell(b, x, y), f, U.wide(b), U.high(b))):
  match b f:
    case B.Bounds{+l, +d, +r, +t} Game.East{}:
      end_eq(l, x, r, K.in_l(l, d, r, t, x, y, i), K.in_r(l, d, r, t, x, y, i), o)
    case B.Bounds{+l, +d, +r, +t} Game.North{}:
      end_eq(d, y, t, K.in_d(l, d, r, t, x, y, i), K.in_t(l, d, r, t, x, y, i), o)
    case B.Bounds{+l, +d, +r, +t} Game.West{}:
      low_eq(l, x, o)
    case B.Bounds{+l, +d, +r, +t} Game.South{}:
      low_eq(d, y, o)

def there(d: Door, +b: B.Bounds, +os: +List<R.Sq>, +c: T.Cell, +f: Game.Rot, +g: Yes(fine(d, b, os)), +s: Yes(spotted(d, b, c, f))) -> Yes(Bool.and(T.held(os, c), opens(c, f, U.wide(b), U.high(b)))):
  match d:
    case Door{+x, +y, +e}:
      +v = {Q.cell(b, x, y) : T.Cell}
      +g1 = {R.and_l(W.gate(b, os, x, y, e), K.cell_in(b, x, y), g) : Yes(W.gate(b, os, x, y, e))}
      +i = {R.and_r(W.gate(b, os, x, y, e), K.cell_in(b, x, y), g) : Yes(K.cell_in(b, x, y))}
      %same_eq(v, c, R.and_l(T.same(v, c), P.same_rot(e, f), s)) : Yes(Bool.and(T.held(os, _), opens(_, f, U.wide(b), U.high(b))))
      %K.rot_eq(e, f, R.and_r(T.same(v, c), P.same_rot(e, f), s)) : Yes(Bool.and(T.held(os, v), opens(v, _, U.wide(b), U.high(b))))
      R.and_i(T.held(os, v), opens(v, e, U.wide(b), U.high(b)), R.and_r(B.looks_out(b, x, y, e), T.held(os, v), g1), way_out(b, x, y, e, R.and_l(B.looks_out(b, x, y, e), T.held(os, v), g1), i))

def cells_eq(b: B.Bounds, +x: Nat, +y: Nat, +p: Nat, +q: Nat, +i: Yes(K.cell_in(b, x, y)), +j: Yes(K.cell_in(b, p, q)), +e: Yes(T.same(Q.cell(b, x, y), Q.cell(b, p, q)))) -> M.Both(Yes(Nat.is_eq(x, p)), Yes(Nat.is_eq(y, q))):
  match b:
    case B.Bounds{+l, +d, +r, +t}:
      +e1 = {Nat.is_eq(Nat.sub(x, l), Nat.sub(p, l)) : Bool}
      +e2 = {Nat.is_eq(Nat.sub(y, d), Nat.sub(q, d)) : Bool}
      (K.eq_yes(x, p, K.back_sub(l, x, p, K.in_l(l, d, r, t, x, y, i), K.in_l(l, d, r, t, p, q, j), A.eq_of_is_eq(Nat.sub(x, l), Nat.sub(p, l), R.and_l(e1, e2, e)))),
        K.eq_yes(y, q, K.back_sub(d, y, q, K.in_d(l, d, r, t, x, y, i), K.in_d(l, d, r, t, p, q, j), A.eq_of_is_eq(Nat.sub(y, d), Nat.sub(q, d), R.and_r(e1, e2, e)))))

# Two doors at the same side are the same.
def twins(d: Door, e: Door, +b: B.Bounds, +os: +List<R.Sq>, +c: T.Cell, +f: Game.Rot, +g: Yes(fine(d, b, os)), +k: Yes(fine(e, b, os)), +s: Yes(spotted(d, b, c, f)), +z: Yes(spotted(e, b, c, f))) -> Yes(alike(d, e)):
  match d e:
    case Door{+x, +y, +u} Door{+p, +q, +v}:
      +a1 = {Q.cell(b, x, y) : T.Cell}
      +a2 = {Q.cell(b, p, q) : T.Cell}
      +sm = {(%Equal.sym(T.Cell, a2, c, same_eq(a2, c, R.and_l(T.same(a2, c), P.same_rot(v, f), z))) : Yes(T.same(a1, _)); R.and_l(T.same(a1, c), P.same_rot(u, f), s)) : Yes(T.same(a1, a2))}
      +w = {cells_eq(b, x, y, p, q, R.and_r(W.gate(b, os, x, y, u), K.cell_in(b, x, y), g), R.and_r(W.gate(b, os, p, q, v), K.cell_in(b, p, q), k), sm) : M.Both(Yes(Nat.is_eq(x, p)), Yes(Nat.is_eq(y, q)))}
      R.and_i(Nat.is_eq(x, p), Bool.and(Nat.is_eq(y, q), P.same_rot(u, v)), M.fst(Yes(Nat.is_eq(x, p)), Yes(Nat.is_eq(y, q)), w),
        R.and_i(Nat.is_eq(y, q), P.same_rot(u, v), M.snd(Yes(Nat.is_eq(x, p)), Yes(Nat.is_eq(y, q)), w),
          (%Equal.sym(Game.Rot, v, f, K.rot_eq(v, f, R.and_r(T.same(a2, c), P.same_rot(v, f), z))) : Yes(P.same_rot(u, _)); R.and_r(T.same(a1, c), P.same_rot(u, f), s))))

def bit_no(b: Bool, y: Yes(Bool.not(b))) -> {R.bit(b) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({R.bit(True{}) == 0n : Nat}, M.clash(y))
    case False{}:
      {==}

def bit_yes(b: Bool, y: Yes(b)) -> Le(1n, R.bit(b)):
  match b:
    case True{}:
      {==}
    case False{}:
      y

def not_both(b: Bool, x: Yes(b), y: Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      M.clash(y)
    case False{}:
      M.clash(x)

def no_more(ds: +List<Door>, +d: Door, +b: B.Bounds, +os: +List<R.Sq>, +c: T.Cell, +f: Game.Rot, +g: Yes(fine(d, b, os)), +s: Yes(spotted(d, b, c, f)), +k: Yes(good(ds, b, os)), +o: Yes(other(ds, d))) -> {hits(ds, b, c, f) == 0n : Nat}:
  match ds:
    case Nil{}:
      {==}
    case Con{+e, +r}:
      +n = {not_i(spotted(e, b, c, f), +z => not_both(alike(d, e), twins(d, e, b, os, c, f, g, R.and_l(fine(e, b, os), good(r, b, os), k), s, z), R.and_l(Bool.not(alike(d, e)), other(r, d), o))) : Yes(Bool.not(spotted(e, b, c, f)))}
      %Equal.sym(Nat, R.bit(spotted(e, b, c, f)), 0n, bit_no(spotted(e, b, c, f), n)) : {Nat.add(_, hits(r, b, c, f)) == 0n : Nat}
      no_more(r, d, b, os, c, f, g, s, R.and_r(fine(e, b, os), good(r, b, os), k), R.and_r(Bool.not(alike(d, e)), other(r, d), o))

def once_go(s: Bool, +n: Nat, +o: Bool, e: Yes(s) -> {n == 0n : Nat}, y: Yes(s) -> Yes(o), i: Le(n, R.bit(o))) -> Le(Nat.add(R.bit(s), n), R.bit(o)):
  match s:
    case True{}:
      %Equal.sym(Nat, n, 0n, e({==})) : Le(1n+_, R.bit(o))
      bit_yes(o, y({==}))
    case False{}:
      i

# No side of a tile is looked through twice, and only sides on the rim of carrying tiles are.
def once(ds: +List<Door>, +b: B.Bounds, +os: +List<R.Sq>, +c: T.Cell, +f: Game.Rot, +k: Yes(good(ds, b, os)), +o: Yes(differ(ds))) -> Le(hits(ds, b, c, f), R.bit(Bool.and(T.held(os, c), opens(c, f, U.wide(b), U.high(b))))):
  match ds:
    case Nil{}:
      A.zero_le(R.bit(Bool.and(T.held(os, c), opens(c, f, U.wide(b), U.high(b)))))
    case Con{+d, +r}:
      +g = {R.and_l(fine(d, b, os), good(r, b, os), k) : Yes(fine(d, b, os))}
      +k2 = {R.and_r(fine(d, b, os), good(r, b, os), k) : Yes(good(r, b, os))}
      once_go(spotted(d, b, c, f), hits(r, b, c, f), Bool.and(T.held(os, c), opens(c, f, U.wide(b), U.high(b))),
        +s => no_more(r, d, b, os, c, f, g, s, k2, R.and_l(other(r, d), differ(r), o)), +s => there(d, b, os, c, f, g, s), once(r, b, os, c, f, k2, R.and_r(other(r, d), differ(r), o)))

# ---- All sides of all tiles ----

def four(+ds: +List<Door>, +b: B.Bounds, +c: T.Cell) -> Nat:
  Nat.add(Nat.add(hits(ds, b, c, Game.West{}), hits(ds, b, c, Game.East{})), Nat.add(hits(ds, b, c, Game.South{}), hits(ds, b, c, Game.North{})))

def whole(+ds: +List<Door>, +b: B.Bounds, cs: +List<T.Cell>) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{+c, r}:
      Nat.add(four(ds, b, c), whole(ds, b, r))

def pick(h: Bool, n: Nat) -> Nat:
  match h:
    case True{}:
      n
    case False{}:
      0n

def bits(h: Bool, +p: Bool, +q: Bool, +r: Bool, +s: Bool) -> Le(Nat.add(Nat.add(R.bit(Bool.and(h, p)), R.bit(Bool.and(h, q))), Nat.add(R.bit(Bool.and(h, r)), R.bit(Bool.and(h, s)))), pick(h, Nat.add(Nat.add(R.bit(p), R.bit(q)), Nat.add(R.bit(r), R.bit(s))))):
  match h:
    case True{}:
      A.le_refl(Nat.add(Nat.add(R.bit(p), R.bit(q)), Nat.add(R.bit(r), R.bit(s))))
    case False{}:
      {==}

def outer_is(c: T.Cell, +w: Nat, +h: Nat) -> {Nat.add(Nat.add(R.bit(opens(c, Game.West{}, w, h)), R.bit(opens(c, Game.East{}, w, h))), Nat.add(R.bit(opens(c, Game.South{}, w, h)), R.bit(opens(c, Game.North{}, w, h)))) == T.outer(c, w, h) : Nat}:
  match c:
    case T.Cell{+i, +j}:
      {==}

def four_le(+ds: +List<Door>, +b: B.Bounds, +os: +List<R.Sq>, +c: T.Cell, +k: Yes(good(ds, b, os)), +o: Yes(differ(ds))) -> Le(four(ds, b, c), pick(T.held(os, c), T.outer(c, U.wide(b), U.high(b)))):
  +w = {U.wide(b) : Nat}
  +h = {U.high(b) : Nat}
  +e = {T.held(os, c) : Bool}
  +pw = {opens(c, Game.West{}, w, h) : Bool}
  +pe = {opens(c, Game.East{}, w, h) : Bool}
  +ps = {opens(c, Game.South{}, w, h) : Bool}
  +pn = {opens(c, Game.North{}, w, h) : Bool}
  %outer_is(c, w, h) : Le(four(ds, b, c), pick(e, _))
  A.le_trans(four(ds, b, c), Nat.add(Nat.add(R.bit(Bool.and(e, pw)), R.bit(Bool.and(e, pe))), Nat.add(R.bit(Bool.and(e, ps)), R.bit(Bool.and(e, pn)))), pick(e, Nat.add(Nat.add(R.bit(pw), R.bit(pe)), Nat.add(R.bit(ps), R.bit(pn)))),
    A.add_le_add(Nat.add(hits(ds, b, c, Game.West{}), hits(ds, b, c, Game.East{})), Nat.add(R.bit(Bool.and(e, pw)), R.bit(Bool.and(e, pe))), Nat.add(hits(ds, b, c, Game.South{}), hits(ds, b, c, Game.North{})), Nat.add(R.bit(Bool.and(e, ps)), R.bit(Bool.and(e, pn))),
      A.add_le_add(hits(ds, b, c, Game.West{}), R.bit(Bool.and(e, pw)), hits(ds, b, c, Game.East{}), R.bit(Bool.and(e, pe)), once(ds, b, os, c, Game.West{}, k, o), once(ds, b, os, c, Game.East{}, k, o)),
      A.add_le_add(hits(ds, b, c, Game.South{}), R.bit(Bool.and(e, ps)), hits(ds, b, c, Game.North{}), R.bit(Bool.and(e, pn)), once(ds, b, os, c, Game.South{}, k, o), once(ds, b, os, c, Game.North{}, k, o))),
    bits(e, pw, pe, ps, pn))

def keep_sum(e: Bool, +c: T.Cell, +r: +List<T.Cell>, +w: Nat, +h: Nat) -> {T.rim(T.keep(e, c, r), w, h) == Nat.add(pick(e, T.outer(c, w, h)), T.rim(r, w, h)) : Nat}:
  match e:
    case True{}:
      {==}
    case False{}:
      {==}

def whole_le(cs: +List<T.Cell>, +ds: +List<Door>, +b: B.Bounds, +os: +List<R.Sq>, +k: Yes(good(ds, b, os)), +o: Yes(differ(ds))) -> Le(whole(ds, b, cs), T.rim(T.carried(cs, os), U.wide(b), U.high(b))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +w = {U.wide(b) : Nat}
      +h = {U.high(b) : Nat}
      %Equal.sym(Nat, T.rim(T.keep(T.held(os, c), c, T.carried(r, os)), w, h), Nat.add(pick(T.held(os, c), T.outer(c, w, h)), T.rim(T.carried(r, os), w, h)), keep_sum(T.held(os, c), c, T.carried(r, os), w, h)) : Le(Nat.add(four(ds, b, c), whole(ds, b, r)), _)
      A.add_le_add(four(ds, b, c), pick(T.held(os, c), T.outer(c, w, h)), whole(ds, b, r), T.rim(T.carried(r, os), w, h), four_le(ds, b, os, c, k, o), whole_le(r, ds, b, os, k, o))

# ---- Every door is seen ----

def by_side(k: Game.Rot, a: Nat, c: Nat, d: Nat, e: Nat) -> Nat:
  match k:
    case Game.West{}:
      a
    case Game.East{}:
      c
    case Game.South{}:
      d
    case Game.North{}:
      e

def sum4(+a: Nat, +c: Nat, +d: Nat, +e: Nat, k: Game.Rot, y: Le(1n, by_side(k, a, c, d, e))) -> Le(1n, Nat.add(Nat.add(Nat.add(a, 0n), Nat.add(c, 0n)), Nat.add(Nat.add(d, 0n), Nat.add(e, 0n)))):
  match k:
    case Game.West{}:
      A.le_trans(1n, a, Nat.add(Nat.add(Nat.add(a, 0n), Nat.add(c, 0n)), Nat.add(Nat.add(d, 0n), Nat.add(e, 0n))), y, Sm.plain([a, c, d, e], Sm.V{0n}, Sm.P{Sm.P{Sm.P{Sm.V{0n}, Sm.O{}}, Sm.P{Sm.V{1n}, Sm.O{}}}, Sm.P{Sm.P{Sm.V{2n}, Sm.O{}}, Sm.P{Sm.V{3n}, Sm.O{}}}}, {==}))
    case Game.East{}:
      A.le_trans(1n, c, Nat.add(Nat.add(Nat.add(a, 0n), Nat.add(c, 0n)), Nat.add(Nat.add(d, 0n), Nat.add(e, 0n))), y, Sm.plain([a, c, d, e], Sm.V{1n}, Sm.P{Sm.P{Sm.P{Sm.V{0n}, Sm.O{}}, Sm.P{Sm.V{1n}, Sm.O{}}}, Sm.P{Sm.P{Sm.V{2n}, Sm.O{}}, Sm.P{Sm.V{3n}, Sm.O{}}}}, {==}))
    case Game.South{}:
      A.le_trans(1n, d, Nat.add(Nat.add(Nat.add(a, 0n), Nat.add(c, 0n)), Nat.add(Nat.add(d, 0n), Nat.add(e, 0n))), y, Sm.plain([a, c, d, e], Sm.V{2n}, Sm.P{Sm.P{Sm.P{Sm.V{0n}, Sm.O{}}, Sm.P{Sm.V{1n}, Sm.O{}}}, Sm.P{Sm.P{Sm.V{2n}, Sm.O{}}, Sm.P{Sm.V{3n}, Sm.O{}}}}, {==}))
    case Game.North{}:
      A.le_trans(1n, e, Nat.add(Nat.add(Nat.add(a, 0n), Nat.add(c, 0n)), Nat.add(Nat.add(d, 0n), Nat.add(e, 0n))), y, Sm.plain([a, c, d, e], Sm.V{3n}, Sm.P{Sm.P{Sm.P{Sm.V{0n}, Sm.O{}}, Sm.P{Sm.V{1n}, Sm.O{}}}, Sm.P{Sm.P{Sm.V{2n}, Sm.O{}}, Sm.P{Sm.V{3n}, Sm.O{}}}}, {==}))

def side_there(e: Bool, k: Game.Rot, y: Yes(e)) -> Le(1n, by_side(k, R.bit(Bool.and(e, P.same_rot(k, Game.West{}))), R.bit(Bool.and(e, P.same_rot(k, Game.East{}))), R.bit(Bool.and(e, P.same_rot(k, Game.South{}))), R.bit(Bool.and(e, P.same_rot(k, Game.North{}))))):
  match e k:
    case True{} Game.West{}:
      {==}
    case True{} Game.East{}:
      {==}
    case True{} Game.South{}:
      {==}
    case True{} Game.North{}:
      {==}
    case False{} k:
      Empty.absurd(Le(1n, by_side(k, 0n, 0n, 0n, 0n)), M.clash(y))

def own_side(+x: Nat, +y: Nat, +f: Game.Rot, +b: B.Bounds) -> Le(1n, four([Door{x, y, f}], b, Q.cell(b, x, y))):
  +v = {Q.cell(b, x, y) : T.Cell}
  +e = {T.same(v, v) : Bool}
  sum4(R.bit(Bool.and(e, P.same_rot(f, Game.West{}))), R.bit(Bool.and(e, P.same_rot(f, Game.East{}))), R.bit(Bool.and(e, P.same_rot(f, Game.South{}))), R.bit(Bool.and(e, P.same_rot(f, Game.North{}))), f, side_there(e, f, same_self(v)))

def seen_one(cs: +List<T.Cell>, +x: Nat, +y: Nat, +f: Game.Rot, +b: B.Bounds, h: Yes(T.has(cs, Q.cell(b, x, y)))) -> Le(1n, whole([Door{x, y, f}], b, cs)):
  match cs:
    case Nil{}:
      Empty.absurd(Le(1n, 0n), M.clash(h))
    case Con{+c, +r}:
      +v = {Q.cell(b, x, y) : T.Cell}
      +ds = {[Door{x, y, f}] : +List<Door>}
      T.either(T.same(c, v), T.has(r, v), Le(1n, Nat.add(four(ds, b, c), whole(ds, b, r))), h,
        z => A.le_trans(1n, four(ds, b, c), Nat.add(four(ds, b, c), whole(ds, b, r)), (%Equal.sym(T.Cell, c, v, same_eq(c, v, z)) : Le(1n, four(ds, b, _)); own_side(x, y, f, b)), A.le_add_r(four(ds, b, c), whole(ds, b, r))),
        z => A.le_trans(1n, whole(ds, b, r), Nat.add(four(ds, b, c), whole(ds, b, r)), seen_one(r, x, y, f, b, z), A.le_add_l(four(ds, b, c), whole(ds, b, r))))

def four_cons(+d: Door, +r: +List<Door>, +b: B.Bounds, +c: T.Cell) -> Le(Nat.add(four([d], b, c), four(r, b, c)), four(d <> r, b, c)):
  Sm.plain([R.bit(spotted(d, b, c, Game.West{})), R.bit(spotted(d, b, c, Game.East{})), R.bit(spotted(d, b, c, Game.South{})), R.bit(spotted(d, b, c, Game.North{})),
      hits(r, b, c, Game.West{}), hits(r, b, c, Game.East{}), hits(r, b, c, Game.South{}), hits(r, b, c, Game.North{})],
    Sm.P{Sm.P{Sm.P{Sm.P{Sm.V{0n}, Sm.O{}}, Sm.P{Sm.V{1n}, Sm.O{}}}, Sm.P{Sm.P{Sm.V{2n}, Sm.O{}}, Sm.P{Sm.V{3n}, Sm.O{}}}}, Sm.P{Sm.P{Sm.V{4n}, Sm.V{5n}}, Sm.P{Sm.V{6n}, Sm.V{7n}}}},
    Sm.P{Sm.P{Sm.P{Sm.V{0n}, Sm.V{4n}}, Sm.P{Sm.V{1n}, Sm.V{5n}}}, Sm.P{Sm.P{Sm.V{2n}, Sm.V{6n}}, Sm.P{Sm.V{3n}, Sm.V{7n}}}}, {==})

def whole_cons(cs: +List<T.Cell>, +d: Door, +r: +List<Door>, +b: B.Bounds) -> Le(Nat.add(whole([d], b, cs), whole(r, b, cs)), whole(d <> r, b, cs)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +t}:
      +p = {four([d], b, c) : Nat}
      +q = {whole([d], b, t) : Nat}
      +u = {four(r, b, c) : Nat}
      +v = {whole(r, b, t) : Nat}
      A.le_trans(Nat.add(Nat.add(p, q), Nat.add(u, v)), Nat.add(Nat.add(p, u), Nat.add(q, v)), Nat.add(four(d <> r, b, c), whole(d <> r, b, t)),
        Sm.plain([p, q, u, v], Sm.P{Sm.P{Sm.V{0n}, Sm.V{1n}}, Sm.P{Sm.V{2n}, Sm.V{3n}}}, Sm.P{Sm.P{Sm.V{0n}, Sm.V{2n}}, Sm.P{Sm.V{1n}, Sm.V{3n}}}, {==}),
        A.add_le_add(Nat.add(p, u), four(d <> r, b, c), Nat.add(q, v), whole(d <> r, b, t), four_cons(d, r, b, c), whole_cons(t, d, r, b)))

def held_fine(d: Door, +b: B.Bounds, +os: +List<R.Sq>, +l: Yes(R.inside(os, U.wide(b), U.high(b))), +g: Yes(fine(d, b, os))) -> Le(1n, whole([d], b, T.cells(U.wide(b), U.high(b)))):
  match d:
    case Door{+x, +y, +f}:
      seen_one(T.cells(U.wide(b), U.high(b)), x, y, f, b, T.held_in(os, Q.cell(b, x, y), U.wide(b), U.high(b), l,
        R.and_r(B.looks_out(b, x, y, f), T.held(os, Q.cell(b, x, y)), R.and_l(W.gate(b, os, x, y, f), K.cell_in(b, x, y), g))))

def all_seen(ds: +List<Door>, +b: B.Bounds, +os: +List<R.Sq>, +l: Yes(R.inside(os, U.wide(b), U.high(b))), +k: Yes(good(ds, b, os))) -> Le(count(ds), whole(ds, b, T.cells(U.wide(b), U.high(b)))):
  match ds:
    case Nil{}:
      A.zero_le(whole(Nil{}, b, T.cells(U.wide(b), U.high(b))))
    case Con{+d, +r}:
      +cs = {T.cells(U.wide(b), U.high(b)) : +List<T.Cell>}
      A.le_trans(1n+count(r), Nat.add(whole([d], b, cs), whole(r, b, cs)), whole(d <> r, b, cs),
        A.add_le_add(1n, whole([d], b, cs), count(r), whole(r, b, cs), held_fine(d, b, os, l, R.and_l(fine(d, b, os), good(r, b, os), k)), all_seen(r, b, os, l, R.and_r(fine(d, b, os), good(r, b, os), k))),
        whole_cons(cs, d, r, b))

# THE DOORS TAKE THAT MANY SIDES ON THE RIM.
law doors_rim:
  for +ds: +List<Door>
  for +b: B.Bounds
  for +os: +List<R.Sq>
  for +l: Yes(R.inside(os, U.wide(b), U.high(b)))
  for +k: Yes(good(ds, b, os))
  for +o: Yes(differ(ds))
  Le(count(ds), T.rim(T.carried(T.cells(U.wide(b), U.high(b)), os), U.wide(b), U.high(b)))

def doors_rim(ds, b, os, l, k, o):
  +cs = {T.cells(U.wide(b), U.high(b)) : +List<T.Cell>}
  A.le_trans(count(ds), whole(ds, b, cs), T.rim(T.carried(cs, os), U.wide(b), U.high(b)), all_seen(ds, b, os, l, k), whole_le(cs, ds, b, os, k, o))

# ---- The doors of a legal design ----

def len_of(its: +List<Nat>) -> Nat:
  match its:
    case Nil{}:
      0n
    case Con{i, r}:
      1n+len_of(r)

# i is none of the items its.
def fresh(+i: Nat, its: +List<Nat>) -> Bool:
  match its:
    case Nil{}:
      True{}
    case Con{j, r}:
      Bool.and(Bool.not(Nat.is_eq(i, j)), fresh(i, r))

# Different items of the recipe that come from outside.
def inputs(its: +List<Nat>, +r: G.Recipe) -> Bool:
  match its:
    case Nil{}:
      True{}
    case Con{+i, +rest}:
      Bool.and(Bool.and(L.is_input(r, i), Nat.is_lt(i, G.kinds_of(r))), Bool.and(fresh(i, rest), inputs(rest, r)))

def at_door(d: Door, +i: Nat, +ins: +List<G.Inlet>) -> Bool:
  match d:
    case Door{+x, +y, +f}:
      K.here(ins, i, x, y, f)

# The doors ds are inlets for the items its, in order.
def led(its: +List<Nat>, ds: +List<Door>, +ins: +List<G.Inlet>) -> Bool:
  match its ds:
    case Nil{} Nil{}:
      True{}
    case Con{i, r} Con{d, e}:
      Bool.and(at_door(d, i, ins), led(r, e, ins))
    case Nil{} Con{d, e}:
      False{}
    case Con{i, r} Nil{}:
      False{}

def led_count(its: +List<Nat>, ds: +List<Door>, +ins: +List<G.Inlet>, y: Yes(led(its, ds, ins))) -> {count(ds) == len_of(its) : Nat}:
  match its ds:
    case Nil{} Nil{}:
      {==}
    case Con{+i, +r} Con{+d, +e}:
      A.succ_cong(count(e), len_of(r), led_count(r, e, ins, R.and_r(at_door(d, i, ins), led(r, e, ins), y)))
    case Nil{} Con{+d, +e}:
      Empty.absurd({1n+count(e) == 0n : Nat}, M.clash(y))
    case Con{+i, +r} Nil{}:
      Empty.absurd({0n == 1n+len_of(r) : Nat}, M.clash(y))

def Placed(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) -> Data:
  Yes(G.apart(K.plot(ts, ins, outs, grid)))

def no_of(b: Bool, y: Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(y))
    case False{}:
      {==}

def not_alike(d: Door, e: Door, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +j: Nat, +pl: Placed(ts, ins, outs, grid), +n: Yes(Bool.not(Nat.is_eq(i, j))),
  +a: Yes(at_door(d, i, ins)), +c: Yes(at_door(e, j, ins))) -> Yes(Bool.not(alike(d, e))):
  match d e:
    case Door{+x, +y, +f} Door{+p, +q, +g}:
      not_i(alike(Door{x, y, f}, Door{p, q, g}), +z => K.no_twins(ins, outs, G.shift(ts), grid, G.tlen(G.shift(ts)), i, j, x, y, f, no_of(Nat.is_eq(i, j), n), a,
        K.here_as(ins, j, p, q, g, x, y, f, A.eq_of_is_eq(x, p, R.and_l(Nat.is_eq(x, p), Bool.and(Nat.is_eq(y, q), P.same_rot(f, g)), z)), A.eq_of_is_eq(y, q, R.and_l(Nat.is_eq(y, q), P.same_rot(f, g), R.and_r(Nat.is_eq(x, p), Bool.and(Nat.is_eq(y, q), P.same_rot(f, g)), z))), K.rot_eq(f, g, R.and_r(Nat.is_eq(y, q), P.same_rot(f, g), R.and_r(Nat.is_eq(x, p), Bool.and(Nat.is_eq(y, q), P.same_rot(f, g)), z))), c), pl))

def others(its: +List<Nat>, ds: +List<Door>, +d: Door, +i: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +pl: Placed(ts, ins, outs, grid), +n: Yes(fresh(i, its)), +a: Yes(at_door(d, i, ins)), +y: Yes(led(its, ds, ins))) -> Yes(other(ds, d)):
  match its ds:
    case Nil{} Nil{}:
      {==}
    case Con{+j, +r} Con{+e, +w}:
      R.and_i(Bool.not(alike(d, e)), other(w, d),
        not_alike(d, e, ts, ins, outs, grid, i, j, pl, R.and_l(Bool.not(Nat.is_eq(i, j)), fresh(i, r), n), a, R.and_l(at_door(e, j, ins), led(r, w, ins), y)),
        others(r, w, d, i, ts, ins, outs, grid, pl, R.and_r(Bool.not(Nat.is_eq(i, j)), fresh(i, r), n), a, R.and_r(at_door(e, j, ins), led(r, w, ins), y)))
    case Nil{} Con{+e, +w}:
      Empty.absurd(Yes(other(e <> w, d)), M.clash(y))
    case Con{+j, +r} Nil{}:
      {==}

def all_differ(its: +List<Nat>, ds: +List<Door>, +rec: G.Recipe, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +pl: Placed(ts, ins, outs, grid), +n: Yes(inputs(its, rec)), +y: Yes(led(its, ds, ins))) -> Yes(differ(ds)):
  match its ds:
    case Nil{} Nil{}:
      {==}
    case Con{+j, +r} Con{+e, +w}:
      +n2 = {R.and_r(Bool.and(L.is_input(rec, j), Nat.is_lt(j, G.kinds_of(rec))), Bool.and(fresh(j, r), inputs(r, rec)), n) : Yes(Bool.and(fresh(j, r), inputs(r, rec)))}
      +y2 = {R.and_r(at_door(e, j, ins), led(r, w, ins), y) : Yes(led(r, w, ins))}
      R.and_i(other(w, e), differ(w), others(r, w, e, j, ts, ins, outs, grid, pl, R.and_l(fresh(j, r), inputs(r, rec), n2), R.and_l(at_door(e, j, ins), led(r, w, ins), y), y2),
        all_differ(r, w, rec, ts, ins, outs, grid, pl, R.and_r(fresh(j, r), inputs(r, rec), n2), y2))
    case Nil{} Con{+e, +w}:
      Empty.absurd(Yes(differ(e <> w)), M.clash(y))
    case Con{+j, +r} Nil{}:
      {==}

def not_out(d: Door, +u: Nat, +v: Nat, +g: Game.Rot, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +rest: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +pl: Placed(ts, ins, P.Outlet{u, v, g} <> rest, grid), +a: Yes(at_door(d, i, ins))) -> Yes(Bool.not(alike(Door{u, v, g}, d))):
  match d:
    case Door{+p, +q, +e}:
      not_i(alike(Door{u, v, g}, Door{p, q, e}), +z => K.no_loop(ins, rest, G.shift(ts), grid, G.tlen(G.shift(ts)), i, u, v, g,
        K.here_as(ins, i, p, q, e, u, v, g, A.eq_of_is_eq(u, p, R.and_l(Nat.is_eq(u, p), Bool.and(Nat.is_eq(v, q), P.same_rot(g, e)), z)), A.eq_of_is_eq(v, q, R.and_l(Nat.is_eq(v, q), P.same_rot(g, e), R.and_r(Nat.is_eq(u, p), Bool.and(Nat.is_eq(v, q), P.same_rot(g, e)), z))), K.rot_eq(g, e, R.and_r(Nat.is_eq(v, q), P.same_rot(g, e), R.and_r(Nat.is_eq(u, p), Bool.and(Nat.is_eq(v, q), P.same_rot(g, e)), z))), a), pl))

def out_others(its: +List<Nat>, ds: +List<Door>, +u: Nat, +v: Nat, +g: Game.Rot, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +rest: +List<P.Outlet>, +grid: +List<Game.Link>, +pl: Placed(ts, ins, P.Outlet{u, v, g} <> rest, grid), +y: Yes(led(its, ds, ins))) -> Yes(other(ds, Door{u, v, g})):
  match its ds:
    case Nil{} Nil{}:
      {==}
    case Con{+j, +r} Con{+e, +w}:
      R.and_i(Bool.not(alike(Door{u, v, g}, e)), other(w, Door{u, v, g}), not_out(e, u, v, g, ts, ins, rest, grid, j, pl, R.and_l(at_door(e, j, ins), led(r, w, ins), y)),
        out_others(r, w, u, v, g, ts, ins, rest, grid, pl, R.and_r(at_door(e, j, ins), led(r, w, ins), y)))
    case Nil{} Con{+e, +w}:
      Empty.absurd(Yes(other(e <> w, Door{u, v, g})), M.clash(y))
    case Con{+j, +r} Nil{}:
      {==}

# ---- Every item from outside has an inlet ----

def Right(+q: L.Request, +i: Nat, +ins: +List<G.Inlet>) -> Bool:
  Bool.and(L.within(ins, i, S.nth_rate(L.budget_of(q), i)), L.enough(ins, i, L.use(q, i)))

def granted(a: Bool, b: Bool, x: Yes(a), h: Yes(Bool.or(Bool.not(a), b))) -> Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd(Yes(b), M.clash(x))

def item_ok(n: Nat, k: Nat, +i: Nat, +ins: +List<G.Inlet>, +q: L.Request, l: Yes(Nat.is_lt(k, n)), +u: Yes(L.is_input(L.recipe_of(q), Nat.add(k, i))), +h: Yes(L.supplied_ok(n, i, ins, q))) -> Yes(Right(q, Nat.add(k, i), ins)):
  match n k:
    case 0n k:
      Empty.absurd(Yes(Right(q, Nat.add(k, i), ins)), A.not_lt_zero(k, l))
    case 1n++m 0n:
      granted(L.is_input(L.recipe_of(q), i), Right(q, i, ins), u, R.and_l(Bool.or(Bool.not(L.is_input(L.recipe_of(q), i)), Right(q, i, ins)), L.supplied_ok(m, 1n+i, ins, q), h))
    case 1n++m 1n++p:
      %A.add_succ(p, i) : Yes(Right(q, _, ins))
      item_ok(m, p, 1n+i, ins, q, l, (%Equal.sym(Nat, Nat.add(p, 1n+i), 1n+Nat.add(p, i), A.add_succ(p, i)) : Yes(L.is_input(L.recipe_of(q), _)); u), R.and_r(Bool.or(Bool.not(L.is_input(L.recipe_of(q), i)), Right(q, i, ins)), L.supplied_ok(m, 1n+i, ins, q), h))

def times_pos(a: Rate.Rate, b: Rate.Rate, x: Yes(Nat.is_lt(0n, Rate.num(a))), y: Yes(Nat.is_lt(0n, Rate.num(b)))) -> Yes(Nat.is_lt(0n, Rate.num(L.times(a, b)))):
  match a b:
    case Rate.Rate{+n, +p} Rate.Rate{+m, +q}:
      A.mul_pos(n, m, x, y)

def use_pos(q: L.Request, +i: Nat, u: Yes(L.is_input(L.recipe_of(q), i)), w: Yes(Nat.is_lt(0n, Rate.num(L.wanted_of(q))))) -> Yes(Nat.is_lt(0n, Rate.num(L.use(q, i)))):
  match q:
    case L.Request{+r, +v, +b}:
      times_pos(S.nth_rate(G.uses_of(r), i), v, u, w)

def gate_as(+b: B.Bounds, +os: +List<R.Sq>, +p: Nat, +q: Nat, +e: Game.Rot, +x: Nat, +y: Nat, +f: Game.Rot, +z: Yes(Bool.and(Nat.is_eq(p, x), Bool.and(Nat.is_eq(q, y), P.same_rot(e, f)))), g: Yes(W.gate(b, os, p, q, e))) -> Yes(W.gate(b, os, x, y, f)):
  %A.eq_of_is_eq(p, x, R.and_l(Nat.is_eq(p, x), Bool.and(Nat.is_eq(q, y), P.same_rot(e, f)), z)) : Yes(W.gate(b, os, _, y, f))
  %A.eq_of_is_eq(q, y, R.and_l(Nat.is_eq(q, y), P.same_rot(e, f), R.and_r(Nat.is_eq(p, x), Bool.and(Nat.is_eq(q, y), P.same_rot(e, f)), z))) : Yes(W.gate(b, os, p, _, f))
  %K.rot_eq(e, f, R.and_r(Nat.is_eq(q, y), P.same_rot(e, f), R.and_r(Nat.is_eq(p, x), Bool.and(Nat.is_eq(q, y), P.same_rot(e, f)), z))) : Yes(W.gate(b, os, p, q, _))
  g

def here_gate(ins: +List<G.Inlet>, +b: B.Bounds, +os: +List<R.Sq>, +i: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +h: Yes(K.here(ins, i, x, y, f)), +g: Yes(W.in_gates(ins, b, os))) -> Yes(W.gate(b, os, x, y, f)):
  match ins:
    case Nil{}:
      Empty.absurd(Yes(W.gate(b, os, x, y, f)), M.clash(h))
    case Con{G.Inlet{+p, +q, +e, +j, +rate}, +r}:
      T.either(K.fits(G.Inlet{p, q, e, j, rate}, i, x, y, f), K.here(r, i, x, y, f), Yes(W.gate(b, os, x, y, f)), h,
        +z => gate_as(b, os, p, q, e, x, y, f, R.and_r(Nat.is_eq(j, i), Bool.and(Nat.is_eq(p, x), Bool.and(Nat.is_eq(q, y), P.same_rot(e, f))), z), R.and_l(W.gate(b, os, p, q, e), W.in_gates(r, b, os), g)),
        z => here_gate(r, b, os, i, x, y, f, z, R.and_r(W.gate(b, os, p, q, e), W.in_gates(r, b, os), g)))

def Doors(+its: +List<Nat>, +ins: +List<G.Inlet>, +b: B.Bounds, +os: +List<R.Sq>) -> Data:
  Sigma<&2, &2, +List<Door>, ds => M.Both(Yes(led(its, ds, ins)), Yes(good(ds, b, os)))>

def add_door(+i: Nat, +r: +List<Nat>, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +b: B.Bounds, +os: +List<R.Sq>, +e: {b == L.bounds(ts) : B.Bounds}, +g: Yes(W.in_gates(ins, b, os)), s: K.Source(ins, ts, b, i), t: Doors(r, ins, b, os)) -> Doors(i <> r, ins, b, os):
  (+x, s1) = s
  (+y, s2) = s1
  (+f, s3) = s2
  (+h, s4) = s3
  (+a, o) = s4
  (+ds, t1) = t
  (+l, +k) = t1
  +c = {(%Equal.sym(B.Bounds, b, L.bounds(ts), e) : Yes(K.cell_in(_, x, y)); K.in_box(2n, ts, x, y, a)) : Yes(K.cell_in(b, x, y))}
  (Door{x, y, f} <> ds, (R.and_i(K.here(ins, i, x, y, f), led(r, ds, ins), h, l), R.and_i(Bool.and(W.gate(b, os, x, y, f), K.cell_in(b, x, y)), good(ds, b, os), R.and_i(W.gate(b, os, x, y, f), K.cell_in(b, x, y), here_gate(ins, b, os, i, x, y, f, h, g), c), k)))

def doors(its: +List<Nat>, +q: L.Request, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +os: +List<R.Sq>, +g: Yes(W.in_gates(ins, L.bounds(ts), os)), +w: Yes(Nat.is_lt(0n, Rate.num(L.wanted_of(q)))), +n: Yes(inputs(its, L.recipe_of(q))),
  +ok: Yes(L.inlets_ok(ins, L.recipe_of(q), ts, L.bounds(ts))), +su: Yes(L.supplied_ok(G.kinds_of(L.recipe_of(q)), 0n, ins, q))) -> Doors(its, ins, L.bounds(ts), os):
  match its:
    case Nil{}:
      (Nil{}, ({==}, {==}))
    case Con{+i, +r}:
      +rec = {L.recipe_of(q) : G.Recipe}
      +c1 = {Bool.and(L.is_input(rec, i), Nat.is_lt(i, G.kinds_of(rec))) : Bool}
      +c2 = {Bool.and(fresh(i, r), inputs(r, rec)) : Bool}
      +u = {R.and_l(L.is_input(rec, i), Nat.is_lt(i, G.kinds_of(rec)), R.and_l(c1, c2, n)) : Yes(L.is_input(rec, i))}
      +ri = {(%A.add_zero(i) : Yes(Right(q, _, ins)); item_ok(G.kinds_of(rec), i, 0n, ins, q, R.and_r(L.is_input(rec, i), Nat.is_lt(i, G.kinds_of(rec)), R.and_l(c1, c2, n)), (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : Yes(L.is_input(rec, _)); u), su)) : Yes(Right(q, i, ins))}
      add_door(i, r, ts, ins, L.bounds(ts), os, {==}, g, K.supply(ins, ts, q, i, ok, use_pos(q, i, u, w), ri), doors(r, q, ts, ins, os, g, w, R.and_r(fresh(i, r), inputs(r, rec), R.and_r(c1, c2, n)), ok, su))

# The inlets for its and the outlet take a side on the rim each.
def ports_rim(+its: +List<Nat>, +q: L.Request, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +os: +List<R.Sq>, dd: Doors(its, ins, L.bounds(ts), os), outs: +List<P.Outlet>, +grid: +List<Game.Link>, +g: Yes(W.in_gates(ins, L.bounds(ts), os)), +g2: Yes(W.out_gates(outs, L.bounds(ts), os)),
  +w: Yes(Nat.is_lt(0n, Rate.num(L.wanted_of(q)))), +n: Yes(inputs(its, L.recipe_of(q))), +ok: Yes(L.inlets_ok(ins, L.recipe_of(q), ts, L.bounds(ts))), +su: Yes(L.supplied_ok(G.kinds_of(L.recipe_of(q)), 0n, ins, q)),
  +so: Yes(B.some_outlet(outs)), +oo: Yes(L.outlets_ok(outs, ts, L.bounds(ts))), +pl: Placed(ts, ins, outs, grid), +l: Yes(R.inside(os, U.wide(L.bounds(ts)), U.high(L.bounds(ts))))) ->
    Le(1n+len_of(its), T.rim(T.carried(T.cells(U.wide(L.bounds(ts)), U.high(L.bounds(ts))), os), U.wide(L.bounds(ts)), U.high(L.bounds(ts)))):
  (+ds, t1) = dd
  (+ld, +k) = t1
  match outs:
    case Nil{}:
      Empty.absurd(Le(1n+len_of(its), T.rim(T.carried(T.cells(U.wide(L.bounds(ts)), U.high(L.bounds(ts))), os), U.wide(L.bounds(ts)), U.high(L.bounds(ts)))), M.clash(so))
    case Con{P.Outlet{+u, +v, +f}, +rest}:
      +b = {L.bounds(ts) : B.Bounds}
      +o1 = {L.outlet_at(G.find(ts, 0n, u, v), b, u, v, f) : Bool}
      +sp = {K.found(2n, ts, 0n, u, v, M.fst(Yes(K.spot_isa(2n, G.find(ts, 0n, u, v))), Yes(B.looks_out(b, u, v, f)), K.out_port(G.find(ts, 0n, u, v), b, u, v, f, R.and_l(o1, L.outlets_ok(rest, ts, b), oo)))) : Yes(K.has(2n, ts, u, v))}
      +fi = {R.and_i(W.gate(b, os, u, v, f), K.cell_in(b, u, v), R.and_l(W.gate(b, os, u, v, f), W.out_gates(rest, b, os), g2), K.in_box(2n, ts, u, v, sp)) : Yes(fine(Door{u, v, f}, b, os))}
      %led_count(its, ds, ins, ld) : Le(1n+_, T.rim(T.carried(T.cells(U.wide(b), U.high(b)), os), U.wide(b), U.high(b)))
      doors_rim(Door{u, v, f} <> ds, b, os, l, R.and_i(fine(Door{u, v, f}, b, os), good(ds, b, os), fi, k),
        R.and_i(other(ds, Door{u, v, f}), differ(ds), out_others(its, ds, u, v, f, ts, ins, rest, grid, pl, ld), all_differ(its, ds, L.recipe_of(q), ts, ins, P.Outlet{u, v, f} <> rest, grid, pl, n, ld)))

# ---- The least ground, with the ports ----

def any_one(ys: +List<T.Cell>, +all: +List<T.Cell>, +p: Nat, +g: T.Cell, +s: Nat, +w: Nat, +h: Nat) -> {T.reached(ys, all, False{}, 0n, g, s, w, h) == T.reached(ys, all, False{}, p, g, s, w, h) : Bool}:
  match ys:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      Equal.cong(Bool, Bool, z => Bool.or(Bool.and(T.beside(g, s, c), True{}), z), T.reached(r, all, False{}, 0n, g, s, w, h), T.reached(r, all, False{}, p, g, s, w, h), any_one(r, all, p, g, s, w, h))

def any_ports(gs: +List<T.Cell>, +xs: +List<T.Cell>, +p: Nat, +s: Nat, +w: Nat, +h: Nat, +y: Yes(T.all_reached(gs, xs, False{}, 0n, s, w, h))) -> Yes(T.all_reached(gs, xs, False{}, p, s, w, h)):
  match gs:
    case Nil{}:
      {==}
    case Con{+g, +r}:
      +a = {T.reached(xs, xs, False{}, 0n, g, s, w, h) : Bool}
      R.and_i(T.reached(xs, xs, False{}, p, g, s, w, h), T.all_reached(r, xs, False{}, p, s, w, h), (%any_one(xs, xs, p, g, s, w, h) : Yes(_); R.and_l(a, T.all_reached(r, xs, False{}, 0n, s, w, h), y)),
        any_ports(r, xs, p, s, w, h, R.and_r(a, T.all_reached(r, xs, False{}, 0n, s, w, h), y)))

# THE LEAST GROUND WITH THE PORTS COUNTED. As FloorLimit.ground; its: items the
# recipe takes from outside. c: no box under a tiles has room for 1+n machines
# that each lie beside a carrying tile, with a node if they use power, and
# leaves the carrying tiles a side on the rim for each of its and one more.
law ground_doors:
  for +its: +List<Nat>
  for q: L.Request
  for d: G.Design
  for +u: Nat
  for +power: Bool
  for +n: Nat
  for +a: Nat
  for c: T.Clean(T.Job{u, power, 1n+len_of(its), False{}}, 1n+n, a)
  for +z: Yes(Li.alike(G.makers_of(L.recipe_of(q)), 1n+u, power))
  for +h: Yes(L.legal(d, q))
  for +m: Yes(Nat.is_le(1n+n, V.touched(d)))
  for +w: Yes(Nat.is_lt(0n, Rate.num(L.wanted_of(q))))
  for +iy: Yes(inputs(its, L.recipe_of(q)))
  Yes(Nat.is_le(a, U.area(d)))

def ground_doors(its, q, d, u, power, n, a, c, z, h, m, w, iy):
  match q d:
    case L.Request{+rr, +ww, +bb} G.Design{G.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +q = {L.Request{rr, ww, bb} : L.Request}
      +d = {G.Design{G.Layout{lw, lh, ts}, ins, outs, grid} : G.Design}
      +b = {L.bounds(ts) : B.Bounds}
      +ps = {V.app(G.shift(ts), V.around(ins, outs, G.shift(ts))) : +List<G.Tile>}
      +fs = {U.picked(ts, U.Fed{}, ps, b) : +List<R.Sq>}
      +ns = {U.picked(ts, U.Nodes{}, ps, b) : +List<R.Sq>}
      +os = {U.picked(ts, U.Ports{}, ps, b) : +List<R.Sq>}
      +gs = {Li.spots(ts, ps, b) : +List<T.Cell>}
      +i = {U.in_bounds(ts) : Yes(U.all_in(ts, b))}
      +kp = {L.all_known(ts, rr) && G.placed(d) : Bool}
      +po = {L.ports_ok(d, q) : Bool}
      +su = {L.supplied_ok(G.kinds_of(rr), 0n, ins, q) : Bool}
      +h1 = {M.left(kp, po && su, h) : Yes(kp)}
      +k = {M.left(L.all_known(ts, rr), G.placed(d), h1) : Yes(L.all_known(ts, rr))}
      +pl = {M.right(G.all_modelled(ts), G.apart(ps), M.right(L.all_known(ts, rr), G.placed(d), h1)) : Yes(G.apart(ps))}
      +p0 = {M.left(po, su, M.right(kp, po && su, h)) : Yes(po)}
      +c7 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
      +c6 = {B.some_link(grid) || Bool.not(L.needs_power(ts)) : Bool}
      +c5 = {L.outlets_ok(outs, ts, b) : Bool}
      +c4 = {L.inlets_ok(ins, rr, ts, b) : Bool}
      +c3 = {B.some_outlet(outs) : Bool}
      +c2 = {Nat.is_lt(0n, L.makers(ts)) : Bool}
      +p1 = {M.right(B.box_ok(b), c2 && (c3 && (c4 && (c5 && (c6 && c7)))), p0) : Yes(c2 && (c3 && (c4 && (c5 && (c6 && c7)))))}
      +p2 = {M.right(c2, c3 && (c4 && (c5 && (c6 && c7))), p1) : Yes(c3 && (c4 && (c5 && (c6 && c7))))}
      +p3 = {M.right(c3, c4 && (c5 && (c6 && c7)), p2) : Yes(c4 && (c5 && (c6 && c7)))}
      +p4 = {M.right(c4, c5 && (c6 && c7), p3) : Yes(c5 && (c6 && c7))}
      +p5 = {M.right(c5, c6 && c7, p4) : Yes(c6 && c7)}
      +nd = {M.right(P.distinct(grid), L.all_nodes(grid, ts), M.right(c6, c7, p5)) : Yes(L.all_nodes(grid, ts))}
      +ap = {U.print_apart(b, ts, ps, i, Li.apart_app(G.shift(ts), V.around(ins, outs, G.shift(ts)), pl)) : Yes(R.apart(R.join(fs, R.join(ns, os))))}
      +lo = {U.picked_lies(ts, U.Ports{}, ps, b, i) : Yes(R.inside(os, U.wide(b), U.high(b)))}
      +li = {U.join_lies(fs, R.join(ns, os), U.wide(b), U.high(b), U.picked_lies(ts, U.Fed{}, ps, b, i), U.join_lies(ns, os, U.wide(b), U.high(b), U.picked_lies(ts, U.Nodes{}, ps, b, i), lo)) : Yes(R.inside(R.join(fs, R.join(ns, os)), U.wide(b), U.high(b)))}
      +sm = {Li.same_squares(ts, ps, b, rr, 1n+u, power, z, k) : {fs == T.squares(gs, 1n+u) : +List<R.Sq>}}
      +ln = {(%Li.counted(ts, ps, b) : Yes(Nat.is_le(1n+n, _)); m) : Yes(Nat.is_le(1n+n, T.len(gs)))}
      +ig = {W.in_gates_ok(ins, rr, ts, ps, b, i, M.left(c4, c5 && (c6 && c7), p3)) : Yes(W.in_gates(ins, b, os))}
      +og = {W.out_gates_ok(outs, ts, ps, b, i, M.left(c5, c6 && c7, p4)) : Yes(W.out_gates(outs, b, os))}
      T.limit(T.Job{u, power, 1n+len_of(its), False{}}, n, a, c, gs, ns, os, Li.tap_at(grid, b), U.wide(b), U.high(b),
        (%sm : Yes(R.apart(R.join(_, R.join(ns, os)))); ap), (%sm : Yes(R.inside(R.join(_, R.join(ns, os)), U.wide(b), U.high(b))); li), ln,
        Li.has_tap(power, L.needs_power(ts), grid, ts, ps, b, i, Li.some_power(ts, ps, b, rr, 1n+u, power, z, k, A.lt_of_succ_le(0n, T.len(gs), A.le_trans(1n, 1n+n, T.len(gs), A.zero_le(n), ln))), M.left(c6, c7, p5), nd),
        R.and_i(Nat.is_le(1n+len_of(its), T.rim(T.carried(T.cells(U.wide(b), U.high(b)), os), U.wide(b), U.high(b))), T.all_reached(gs, T.carried(T.cells(U.wide(b), U.high(b)), os), False{}, 1n+len_of(its), 1n+u, U.wide(b), U.high(b)),
          ports_rim(its, q, ts, ins, os, doors(its, q, ts, ins, os, ig, w, iy, M.left(c4, c5 && (c6 && c7), p3), M.right(po, su, M.right(kp, po && su, h))), outs, grid, ig, og, w, iy, M.left(c4, c5 && (c6 && c7), p3), M.right(po, su, M.right(kp, po && su, h)), M.left(c3, c4 && (c5 && (c6 && c7)), p2), M.left(c5, c6 && c7, p4),
            M.right(G.all_modelled(ts), G.apart(ps), M.right(L.all_known(ts, rr), G.placed(d), h1)), lo),
          any_ports(gs, T.carried(T.cells(U.wide(b), U.high(b)), os), 1n+len_of(its), 1n+u, U.wide(b), U.high(b),
            Li.all_beside(ts, ts, ins, outs, b, ns, ps, rr, u, power, {==}, z, k, i, i, W.in_gates_ok(ins, rr, ts, ps, b, i, M.left(c4, c5 && (c6 && c7), p3)), W.out_gates_ok(outs, ts, ps, b, i, M.left(c5, c6 && c7, p4)), ap))))
