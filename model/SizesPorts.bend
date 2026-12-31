import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S


# ---- Three ports on two cells ----

# SharedSize's scan asks for two free cells on the rim, as a corner of the box
# can hold two ports. Here: if two of the three ports, coal in, sand in and
# silicon out, lie on one cell, that cell is a corner.
def at_corner(+w: Nat, +h: Nat, c: S.Cell) -> Bool:
  match c:
    case S.Cell{+i, +j}:
      (Nat.is_eq(i, 1n) || Nat.is_eq(i, w)) && (Nat.is_eq(j, 1n) || Nat.is_eq(j, h))

def meets(+w: Nat, +h: Nat, +a: S.Cell, +b: S.Cell) -> Bool:
  Bool.not(S.same(a, b)) || at_corner(w, h, a)

# No c of cs goes with a and b, no b and c with a, no three at all.
def no_third(cs: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell, +b: S.Cell) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, r}:
      Bool.not(meets(w, h, a, c) && meets(w, h, b, c)) && no_third(r, w, h, a, b)

def no_pair(cs: +List<S.Cell>, +all: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+b, r}:
      (Bool.not(meets(w, h, a, b)) || no_third(all, w, h, a, b)) && no_pair(r, all, w, h, a)

def no_three(cs: +List<S.Cell>, +all: +List<S.Cell>, +w: Nat, +h: Nat) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+a, r}:
      no_pair(all, all, w, h, a) && no_three(r, all, w, h)

def third_at(cs: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell, +b: S.Cell, +c: S.Cell, y: S.Yes(S.has(cs, c)), +n: S.Yes(no_third(cs, w, h, a, b))) ->
    S.Yes(Bool.not(meets(w, h, a, c) && meets(w, h, b, c))):
  match cs:
    case Nil{}:
      Empty.absurd(S.Yes(Bool.not(meets(w, h, a, c) && meets(w, h, b, c))), A.false_true(y))
    case Con{+u, +r}:
      +g = {Bool.not(meets(w, h, a, u) && meets(w, h, b, u)) : Bool}
      S.either(S.same(u, c), S.has(r, c), S.Yes(Bool.not(meets(w, h, a, c) && meets(w, h, b, c))), y,
        e => (%S.same_eq(u, c, e) : {Bool.not(meets(w, h, a, _) && meets(w, h, b, _)) == True{} : Bool} Pl.and_l(g, no_third(r, w, h, a, b), n)),
        e => third_at(r, w, h, a, b, c, e, Pl.and_r(g, no_third(r, w, h, a, b), n)))

def pair_at(cs: +List<S.Cell>, +all: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell, +b: S.Cell, y: S.Yes(S.has(cs, b)), +n: S.Yes(no_pair(cs, all, w, h, a))) ->
    S.Yes(Bool.not(meets(w, h, a, b)) || no_third(all, w, h, a, b)):
  match cs:
    case Nil{}:
      Empty.absurd(S.Yes(Bool.not(meets(w, h, a, b)) || no_third(all, w, h, a, b)), A.false_true(y))
    case Con{+u, +r}:
      +g = {Bool.not(meets(w, h, a, u)) || no_third(all, w, h, a, u) : Bool}
      S.either(S.same(u, b), S.has(r, b), S.Yes(Bool.not(meets(w, h, a, b)) || no_third(all, w, h, a, b)), y,
        e => (%S.same_eq(u, b, e) : {(Bool.not(meets(w, h, a, _)) || no_third(all, w, h, a, _)) == True{} : Bool} Pl.and_l(g, no_pair(r, all, w, h, a), n)),
        e => pair_at(r, all, w, h, a, b, e, Pl.and_r(g, no_pair(r, all, w, h, a), n)))

def three_at(cs: +List<S.Cell>, +all: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell, y: S.Yes(S.has(cs, a)), +n: S.Yes(no_three(cs, all, w, h))) ->
    S.Yes(no_pair(all, all, w, h, a)):
  match cs:
    case Nil{}:
      Empty.absurd(S.Yes(no_pair(all, all, w, h, a)), A.false_true(y))
    case Con{+u, +r}:
      S.either(S.same(u, a), S.has(r, a), S.Yes(no_pair(all, all, w, h, a)), y,
        e => (%S.same_eq(u, a, e) : {no_pair(all, all, w, h, _) == True{} : Bool} Pl.and_l(no_pair(all, all, w, h, u), no_three(r, all, w, h), n)),
        e => three_at(r, all, w, h, a, e, Pl.and_r(no_pair(all, all, w, h, u), no_three(r, all, w, h), n)))

def three_met(+all: +List<S.Cell>, +w: Nat, +h: Nat, +a: S.Cell, +b: S.Cell, +c: S.Cell, +n: S.Yes(no_three(all, all, w, h)),
    x: S.Yes(S.has(all, a)), y: S.Yes(S.has(all, b)), z: S.Yes(S.has(all, c)), +ab: S.Yes(meets(w, h, a, b)), +ac: S.Yes(meets(w, h, a, c)), +bc: S.Yes(meets(w, h, b, c))) -> Empty:
  Pl.not_yes(meets(w, h, a, c) && meets(w, h, b, c),
    third_at(all, w, h, a, b, c, z, S.second(meets(w, h, a, b), no_third(all, w, h, a, b), pair_at(all, all, w, h, a, b, y, three_at(all, all, w, h, a, x, n)), ab)),
    Pl.and_i(meets(w, h, a, c), meets(w, h, b, c), ac, bc))

# A free cell on the rim is in the list of them.
def kept(b: Bool, +c: S.Cell, +d: S.Cell, +r: +List<S.Cell>, y: S.Yes(b), e: S.Yes(S.same(c, d))) -> S.Yes(S.has(S.keep(b, c, r), d)):
  match b:
    case True{}:
      PF.or_l(S.same(c, d), S.has(r, d), e)
    case False{}:
      Empty.absurd(S.Yes(S.has(r, d)), A.false_true(y))

def kept_more(b: Bool, +c: S.Cell, +d: S.Cell, +r: +List<S.Cell>, y: S.Yes(S.has(r, d))) -> S.Yes(S.has(S.keep(b, c, r), d)):
  match b:
    case True{}:
      PF.or_r(S.same(c, d), S.has(r, d), y)
    case False{}:
      y

def rims_has(cs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +c: S.Cell, y: S.Yes(S.has(cs, c)), +g: S.Yes(S.way(w, h, ss, v, c))) ->
    S.Yes(S.has(S.rims(cs, w, h, ss, v), c)):
  match cs:
    case Nil{}:
      y
    case Con{+b, +r}:
      +rs = {S.rims(r, w, h, ss, v) : +List<S.Cell>}
      S.either(S.same(b, c), S.has(r, c), S.Yes(S.has(S.rims(b <> r, w, h, ss, v), c)), y,
        +e => kept(S.way(w, h, ss, v, b), b, c, rs, S.move_way(w, h, ss, v, b, c, e, g), e),
        e => kept_more(S.way(w, h, ss, v, b), b, c, rs, rims_has(r, w, h, ss, v, c, e, g)))

# A tile with two open sides is a corner.
def must(a: Bool, +n: Nat, +m: Nat, two: S.Yes(Nat.is_le(2n, Nat.add(n, m))), one: S.Yes(Nat.is_le(m, 1n)), none: S.Yes(Bool.not(a)) -> S.Yes(Nat.is_le(n, 0n))) -> S.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(S.Yes(False{}), A.false_true(A.le_trans(2n, Nat.add(n, m), 1n, two, A.add_le_add(n, 0n, m, 1n, none({==}), one))))

# Along one axis, from l to r: a place that is not at an end has no open side.
def middle(+l: Nat, +r: Nat, +x: Nat, +d: Nat, +e: {Nat.add(l, 1n+d) == 1n+x : Nat}, +y: S.Yes(Nat.is_le(l, r)), +z: S.Yes(Nat.is_lt(x, r)),
    +n: S.Yes(Bool.not(Nat.is_eq(1n+d, 1n) || Nat.is_eq(1n+d, Nat.sub(r, l))))) -> S.Yes(Nat.is_le(Nat.add(PF.bit(Nat.is_le(r, 1n+x)), PF.bit(Nat.is_le(x, l))), 0n)):
  +a = {Nat.is_eq(1n+d, 1n) : Bool}
  +b = {Nat.is_eq(1n+d, Nat.sub(r, l)) : Bool}
  A.add_le_add(PF.bit(Nat.is_le(r, 1n+x)), 0n, PF.bit(Nat.is_le(x, l)), 0n,
    PF.bit_le(Nat.is_le(r, 1n+x), 0n, +k => Empty.absurd(S.Yes(Nat.is_le(1n, 0n)), Pl.not_yes(a || b, n, PF.or_r(a, b, S.col_last(l, r, x, d, e, y, z, k))))),
    PF.bit_le(Nat.is_le(x, l), 0n, +k => Empty.absurd(S.Yes(Nat.is_le(1n, 0n)), Pl.not_yes(a || b, n, PF.or_l(a, b, S.col_first(l, x, d, e, k))))))

def one_end(+l: Nat, +r: Nat, +x: Nat, +w: S.Yes(Nat.is_le(2n+l, r))) -> S.Yes(Nat.is_le(Nat.add(PF.bit(Nat.is_le(r, 1n+x)), PF.bit(Nat.is_le(x, l))), 1n)):
  S.not_both(Nat.is_le(r, 1n+x), Nat.is_le(x, l), m => n => S.two_wide(x, l, r, w, m, n))

def low_two(+l: Nat, +r: Nat, w: S.Yes(Nat.is_le(2n+l, r))) -> S.Yes(Nat.is_le(l, r)):
  A.le_trans(l, 2n+l, r, A.le_trans(l, 1n+l, 2n+l, A.le_succ(l), A.le_succ(1n+l)), w)

def corner_open(b: B.Bounds, +x: Nat, +y: Nat, +d: Nat, +e: Nat, +p: {Nat.add(PF.lo(Pl.X{}, b), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, b), 1n+e) == 1n+y : Nat},
    +w: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, b), PF.hi(Pl.X{}, b))), +h: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, b), PF.hi(Pl.Y{}, b))),
    +rx: S.Yes(Nat.is_lt(x, PF.hi(Pl.X{}, b))), +ry: S.Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, b))), +two: S.Yes(Nat.is_le(2n, S.open_sides(b, x, y)))) ->
    S.Yes(at_corner(PF.wide_side(Pl.X{}, b), PF.wide_side(Pl.Y{}, b), S.Cell{1n+d, 1n+e})):
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      +i = {Nat.is_eq(1n+d, 1n) || Nat.is_eq(1n+d, Nat.sub(r, l)) : Bool}
      +j = {Nat.is_eq(1n+e, 1n) || Nat.is_eq(1n+e, Nat.sub(t, o)) : Bool}
      +n = {Nat.add(PF.bit(Nat.is_le(r, 1n+x)), PF.bit(Nat.is_le(x, l))) : Nat}
      +m = {Nat.add(PF.bit(Nat.is_le(t, 1n+y)), PF.bit(Nat.is_le(y, o))) : Nat}
      Pl.and_i(i, j, must(i, n, m, two, one_end(o, t, y, h), +k => middle(l, r, x, d, p, low_two(l, r, w), rx, k)),
        must(j, m, n, (%A.add_comm(n, m) : {Nat.is_le(2n, _) == True{} : Bool} two), one_end(l, r, x, w), +k => middle(o, t, y, e, q, low_two(o, t, h), ry, k)))

# Two ports, at x, y and u, z: on two cells, or on a corner.
def two_ports(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +a: S.Yes(B.apart(PF.ground(tiles, ins, os))),
    +w: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +ok: S.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: S.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +x: Nat, +y: Nat, +u: Nat, +z: Nat, +d: Nat, +e: Nat, +f: Nat, +c: Nat,
    +p: {Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), 1n+e) == 1n+y : Nat},
    +i: {Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), 1n+f) == 1n+u : Nat}, +j: {Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), 1n+c) == 1n+z : Nat},
    +rx: S.Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))), +ry: S.Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    twice: S.Yes(S.at_place(u, z, x, y)) -> S.Yes(Nat.is_le(2n, Nat.add(S.ins_at(ins, x, y), S.outs_at(os, x, y)))),
    s: S.Yes(S.same(S.Cell{1n+d, 1n+e}, S.Cell{1n+f, 1n+c})) | S.Yes(Bool.not(S.same(S.Cell{1n+d, 1n+e}, S.Cell{1n+f, 1n+c})))) ->
    S.Yes(meets(S.box_w(tiles), S.box_h(tiles), S.Cell{1n+d, 1n+e}, S.Cell{1n+f, 1n+c})):
  match s:
    case Inr{n}:
      +b = {B.bounds(tiles) : B.Bounds}
      +l = {Bool.not(S.same(S.Cell{1n+d, 1n+e}, S.Cell{1n+f, 1n+c})) : Bool}
      +r = {at_corner(S.box_w(tiles), S.box_h(tiles), S.Cell{1n+d, 1n+e}) : Bool}
      PF.or_l(l, r, n)
    case Inl{+m}:
      +b = {B.bounds(tiles) : B.Bounds}
      +l = {Bool.not(S.same(S.Cell{1n+d, 1n+e}, S.Cell{1n+f, 1n+c})) : Bool}
      +r = {at_corner(S.box_w(tiles), S.box_h(tiles), S.Cell{1n+d, 1n+e}) : Bool}
      PF.or_r(l, r, corner_open(b, x, y, d, e, p, q, w, h, rx, ry,
        A.le_trans(2n, Nat.add(S.ins_at(ins, x, y), S.outs_at(os, x, y)), S.open_sides(b, x, y),
          twice(S.move_place(x, y, u, z, Pl.and_i(Nat.is_eq(x, u), Nat.is_eq(y, z),
            S.same_place(PF.lo(Pl.X{}, b), x, u, d, f, p, i, PF.same_nat(d, f, Pl.and_l(Nat.is_eq(d, f), Nat.is_eq(e, c), m))),
            S.same_place(PF.lo(Pl.Y{}, b), y, z, e, c, q, j, PF.same_nat(e, c, Pl.and_r(Nat.is_eq(d, f), Nat.is_eq(e, c), m)))))),
          S.ports_sides(tiles, ins, os, a, b, ok, ov, x, y))))

def low_of(-tiles: +List<B.Tile>, -x: Nat, -y: Nat,
    m: (S.Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)) & S.Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles))))) &
      (S.Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)) & S.Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))))) ->
    S.Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))) & S.Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))):
  (gx, gy) = m
  (x1, x2) = gx
  (y1, y2) = gy
  (x2, y2)

# A port's place lies left of and below the far edges.
def port_low(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +sp: S.Yes(S.spot_port(B.find(tiles, 0n, x, y)))) ->
    S.Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))) & S.Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))):
  low_of(tiles, x, y, S.in_parts(B.bounds(tiles), x, y, S.und_in(tiles, B.bounds(tiles), x, y, S.boxed_all(tiles),
    S.off_und(tiles, False{}, x, y, S.spot_off(tiles, 0n, False{}, x, y, sp)))))

# How many of the ports are at a place.
def Two(+ins: +List<P.Inlet>, +os: +List<P.Outlet>, +x: Nat, +y: Nat) -> Data:
  S.Yes(Nat.is_le(2n, Nat.add(S.ins_at(ins, x, y), S.outs_at(os, x, y))))

def in_twice(+ins: +List<P.Inlet>, +os: +List<P.Outlet>, +x: Nat, +y: Nat, c: S.Yes(Nat.is_le(1n, S.item_at(ins, M.Coal{}, x, y))), s: S.Yes(Nat.is_le(1n, S.item_at(ins, M.Sand{}, x, y)))) ->
    Two(ins, os, x, y):
  +i = {S.ins_at(ins, x, y) : Nat}
  +a = {S.item_at(ins, M.Coal{}, x, y) : Nat}
  +b = {S.item_at(ins, M.Sand{}, x, y) : Nat}
  A.le_trans(2n, i, Nat.add(i, S.outs_at(os, x, y)), A.le_trans(2n, Nat.add(a, b), i, A.add_le_add(1n, a, 1n, b, c, s), S.items_le(ins, x, y)), A.le_add_r(i, S.outs_at(os, x, y)))

def coal_in(+ins: +List<P.Inlet>, +x: Nat, +y: Nat, c: S.Yes(Nat.is_le(1n, S.item_at(ins, M.Coal{}, x, y)))) -> S.Yes(Nat.is_le(1n, S.ins_at(ins, x, y))):
  +a = {S.item_at(ins, M.Coal{}, x, y) : Nat}
  +b = {S.item_at(ins, M.Sand{}, x, y) : Nat}
  A.le_trans(1n, a, S.ins_at(ins, x, y), c, A.le_trans(a, Nat.add(a, b), S.ins_at(ins, x, y), A.le_add_r(a, b), S.items_le(ins, x, y)))

def sand_in(+ins: +List<P.Inlet>, +x: Nat, +y: Nat, s: S.Yes(Nat.is_le(1n, S.item_at(ins, M.Sand{}, x, y)))) -> S.Yes(Nat.is_le(1n, S.ins_at(ins, x, y))):
  +a = {S.item_at(ins, M.Coal{}, x, y) : Nat}
  +b = {S.item_at(ins, M.Sand{}, x, y) : Nat}
  A.le_trans(1n, b, S.ins_at(ins, x, y), s, A.le_trans(b, Nat.add(a, b), S.ins_at(ins, x, y),
    (%A.add_comm(b, a) : {Nat.is_le(b, _) == True{} : Bool} A.le_add_r(b, a)), S.items_le(ins, x, y)))

def out_twice(+ins: +List<P.Inlet>, +more: +List<P.Outlet>, +u: Nat, +z: Nat, +d: Game.Rot, +x: Nat, +y: Nat, i: S.Yes(Nat.is_le(1n, S.ins_at(ins, x, y))), e: S.Yes(S.at_place(u, z, x, y))) ->
    Two(ins, P.Outlet{u, z, d} <> more, x, y):
  +os = {P.Outlet{u, z, d} <> more : +List<P.Outlet>}
  A.add_le_add(1n, S.ins_at(ins, x, y), 1n, S.outs_at(os, x, y), i, PF.le_sum(PF.bit(S.at_place(u, z, x, y)), S.outs_at(more, x, y), 1n, Inl{PF.bit_i(S.at_place(u, z, x, y), e)}))

def three_rims(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: S.Yes(B.apart(PF.ground(tiles, ins, os))),
    +w: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +ok: S.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: S.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +x1: Nat, +y1: Nat, +x2: Nat, +y2: Nat, +x3: Nat, +y3: Nat, r1: S.Rim(tiles, v, x1, y1), r2: S.Rim(tiles, v, x2, y2), r3: S.Rim(tiles, v, x3, y3),
    b1: S.Yes(Nat.is_lt(x1, PF.hi(Pl.X{}, B.bounds(tiles)))) & S.Yes(Nat.is_lt(y1, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    b2: S.Yes(Nat.is_lt(x2, PF.hi(Pl.X{}, B.bounds(tiles)))) & S.Yes(Nat.is_lt(y2, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    t12: S.Yes(S.at_place(x2, y2, x1, y1)) -> Two(ins, os, x1, y1), t13: S.Yes(S.at_place(x3, y3, x1, y1)) -> Two(ins, os, x1, y1), t23: S.Yes(S.at_place(x3, y3, x2, y2)) -> Two(ins, os, x2, y2),
    +no: S.Yes(no_three(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.box_w(tiles), S.box_h(tiles)))) -> Empty:
  (+d1, s1) = r1
  (+e1, s2) = s1
  (+p1, s3) = s2
  (+q1, s4) = s3
  (+g1, m1) = s4
  (+d2, t1) = r2
  (+e2, t2) = t1
  (+p2, t3) = t2
  (+q2, t4) = t3
  (+g2, m2) = t4
  (+d3, u1) = r3
  (+e3, u2) = u1
  (+p3, u3) = u2
  (+q3, u4) = u3
  (+g3, m3) = u4
  (+rx1, sy1) = b1
  (rx2, ry2) = b2
  +ry1 = {sy1 : S.Yes(Nat.is_lt(y1, PF.hi(Pl.Y{}, B.bounds(tiles))))}
  +bw = {S.box_w(tiles) : Nat}
  +bh = {S.box_h(tiles) : Nat}
  +ss = {S.drawing(tiles) : +List<S.Cell>}
  +cs = {S.cells(bw, bh) : +List<S.Cell>}
  +c1 = {S.Cell{1n+d1, 1n+e1} : S.Cell}
  +c2 = {S.Cell{1n+d2, 1n+e2} : S.Cell}
  +c3 = {S.Cell{1n+d3, 1n+e3} : S.Cell}
  three_met(S.rims(cs, bw, bh, ss, v), bw, bh, c1, c2, c3, no,
    rims_has(cs, bw, bh, ss, v, c1, m1, g1), rims_has(cs, bw, bh, ss, v, c2, m2, g2), rims_has(cs, bw, bh, ss, v, c3, m3, g3),
    two_ports(tiles, ins, os, a, w, h, ok, ov, x1, y1, x2, y2, d1, e1, d2, e2, p1, q1, p2, q2, rx1, ry1, t12, Pl.decide(S.same(c1, c2))),
    two_ports(tiles, ins, os, a, w, h, ok, ov, x1, y1, x3, y3, d1, e1, d3, e3, p1, q1, p3, q3, rx1, ry1, t13, Pl.decide(S.same(c1, c3))),
    two_ports(tiles, ins, os, a, w, h, ok, ov, x2, y2, x3, y3, d2, e2, d3, e3, p2, q2, p3, q3, rx2, ry2, t23, Pl.decide(S.same(c2, c3))))

def three_mid(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +more: +List<P.Outlet>, p1: P.Inlet, p2: P.Inlet, +x3: Nat, +y3: Nat, +d3: Game.Rot, +v: S.Cell,
    +a: S.Yes(B.apart(PF.ground(tiles, ins, P.Outlet{x3, y3, d3} <> more))), +n: S.Yes(S.node_in(tiles, v)),
    +w: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +ok: S.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: S.Yes(B.outlets_ok(P.Outlet{x3, y3, d3} <> more, tiles, B.bounds(tiles))),
    +c1: S.Yes(M.same_item(PF.item_in(p1), M.Coal{})), +c2: S.Yes(M.same_item(PF.item_in(p2), M.Sand{})), m1: PF.HasIn(p1, ins) & PF.HasIn(p1, ins), m2: PF.Four(p2, ins),
    +no: S.Yes(no_three(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.box_w(tiles), S.box_h(tiles)))) -> Empty:
  match p1 p2:
    case P.Inlet{+x1, +y1, +e1, +i1, +r1} P.Inlet{+x2, +y2, +e2, +i2, +r2}:
      (g1, h1) = m1
      (k1, k2) = m2
      (g2, h2) = k1
      (k3, k4) = k2
      (h3, h4) = k3
      +b = {B.bounds(tiles) : B.Bounds}
      +os = {P.Outlet{x3, y3, d3} <> more : +List<P.Outlet>}
      +f = {P.Inlet{x1, y1, e1, i1, r1} : P.Inlet}
      +g = {P.Inlet{x2, y2, e2, i2, r2} : P.Inlet}
      +o1 = {PF.in_ok(ins, tiles, b, f, g1, ok) : S.Yes(B.inlet_at(B.find(tiles, 0n, x1, y1), b, x1, y1, e1, i1, r1))}
      +o2 = {PF.in_ok(ins, tiles, b, g, g2, ok) : S.Yes(B.inlet_at(B.find(tiles, 0n, x2, y2), b, x2, y2, e2, i2, r2))}
      +o3 = {Pl.and_l(B.outlet_at(B.find(tiles, 0n, x3, y3), b, x3, y3, d3), B.outlets_ok(more, tiles, b), ov) : S.Yes(B.outlet_at(B.find(tiles, 0n, x3, y3), b, x3, y3, d3))}
      +u = {PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a) : S.Yes(B.apart(B.shift(tiles)))}
      +sp1 = {S.in_spot(B.find(tiles, 0n, x1, y1), b, x1, y1, e1, i1, r1, o1) : S.Yes(S.spot_port(B.find(tiles, 0n, x1, y1)))}
      +sp2 = {S.in_spot(B.find(tiles, 0n, x2, y2), b, x2, y2, e2, i2, r2, o2) : S.Yes(S.spot_port(B.find(tiles, 0n, x2, y2)))}
      +coal = {S.item_has(ins, M.Coal{}, x1, y1, f, h1, Pl.and_i(M.same_item(i1, M.Coal{}), S.at_place(x1, y1, x1, y1), c1, S.eq_self(x1, y1))) : S.Yes(Nat.is_le(1n, S.item_at(ins, M.Coal{}, x1, y1)))}
      +sand = {S.item_has(ins, M.Sand{}, x2, y2, g, h3, Pl.and_i(M.same_item(i2, M.Sand{}), S.at_place(x2, y2, x2, y2), c2, S.eq_self(x2, y2))) : S.Yes(Nat.is_le(1n, S.item_at(ins, M.Sand{}, x2, y2)))}
      three_rims(tiles, ins, os, v, a, w, h, ok, ov, x1, y1, x2, y2, x3, y3,
        S.port_rim(tiles, u, v, n, x1, y1, e1, sp1, S.in_looks(B.find(tiles, 0n, x1, y1), b, x1, y1, e1, i1, r1, o1)),
        S.port_rim(tiles, u, v, n, x2, y2, e2, sp2, S.in_looks(B.find(tiles, 0n, x2, y2), b, x2, y2, e2, i2, r2, o2)),
        S.port_rim(tiles, u, v, n, x3, y3, d3, S.out_spot(B.find(tiles, 0n, x3, y3), b, x3, y3, d3, o3), S.out_looks(B.find(tiles, 0n, x3, y3), b, x3, y3, d3, o3)),
        port_low(tiles, x1, y1, sp1), port_low(tiles, x2, y2, sp2),
        +e => in_twice(ins, os, x1, y1, coal, S.item_has(ins, M.Sand{}, x1, y1, g, h2, Pl.and_i(M.same_item(i2, M.Sand{}), S.at_place(x2, y2, x1, y1), c2, e))),
        e => out_twice(ins, more, x3, y3, d3, x1, y1, coal_in(ins, x1, y1, coal), e),
        e => out_twice(ins, more, x3, y3, d3, x2, y2, sand_in(ins, x2, y2, sand), e), no)

def three_from(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, os: +List<P.Outlet>, +v: S.Cell,
    +a: S.Yes(B.apart(PF.ground(tiles, ins, os))), +n: S.Yes(S.node_in(tiles, v)),
    +w: S.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +h: S.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +so: S.Yes(B.some_outlet(os)), +ok: S.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: S.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    c: PF.Picked(ins, M.Coal{}), s: PF.Picked(ins, M.Sand{}),
    +no: S.Yes(no_three(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.box_w(tiles), S.box_h(tiles)))) -> Empty:
  match os:
    case Nil{}:
      A.false_true(so)
    case Con{P.Outlet{+x3, +y3, +d3}, +more}:
      (+p1, r1) = c
      (m1, c1) = r1
      (+p2, r2) = s
      (m2, c2) = r2
      three_mid(tiles, ins, more, p1, p2, x3, y3, d3, v, a, n, w, h, ok, ov, c1, c2, PF.has_dup(p1, ins, m1), PF.four(p2, ins, m2), no)

# ---- Drawings on which three ports find no place ----
