import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Reach.bend as Re
import ./SharedSize.bend as S

# The node that Reach finds for a smelter, as a cell of the box (SharedSize counts them from 1 at the lower left
# corner). `near` is a test on two cells alone.

def Yes(b: Bool) -> Data:
  M.Yes(b)

def plain(+b: B.Block, +x: Nat, +y: Nat) -> B.Tile:
  B.Tile{b, x, y, Game.East{}, None{}, None{}, Nil{}}

# A node at x, y touches a smelter with its lower left tile at u, v, or has it in its laser.
def shines(+x: Nat, +y: Nat, +u: Nat, +v: Nat) -> Bool:
  B.laser(plain(B.Node{}, x, y), plain(B.Smelter{}, u, v)) || PF.side(plain(B.Node{}, x, y), plain(B.Smelter{}, u, v))

# The node's cell and the lower left cell of the smelter.
def near(v: S.Cell, c: S.Cell) -> Bool:
  match v c:
    case S.Cell{i, j} S.Cell{g, l}:
      shines(i, j, g, l)

# ---- Only the distance counts ----

def twice(+a: Nat) -> {Nat.mul(2n, 1n+a) == 2n+Nat.mul(2n, a) : Nat}:
  Equal.cong(Nat, Nat, z => 1n+z, Nat.add(a, 1n+Nat.add(a, 0n)), 1n+Nat.add(a, Nat.add(a, 0n)), A.add_succ(a, Nat.add(a, 0n)))

def gap_up(+c: Nat, +o: Nat, +s: Nat) -> {B.gap(Nat.add(Nat.mul(2n, 1n+c), 1n), 1n+o, s) == B.gap(Nat.add(Nat.mul(2n, c), 1n), o, s) : Nat}:
  %Equal.sym(Nat, Nat.mul(2n, 1n+c), 2n+Nat.mul(2n, c), twice(c)) : {B.gap(Nat.add(_, 1n), 1n+o, s) == B.gap(Nat.add(Nat.mul(2n, c), 1n), o, s) : Nat}
  %Equal.sym(Nat, Nat.mul(2n, 1n+o), 2n+Nat.mul(2n, o), twice(o)) : {Nat.add(Nat.sub(_, 2n+Nat.add(Nat.mul(2n, c), 1n)), Nat.sub(2n+Nat.add(Nat.mul(2n, c), 1n), Nat.mul(2n, 1n+Nat.add(o, s)))) == B.gap(Nat.add(Nat.mul(2n, c), 1n), o, s) : Nat}
  %Equal.sym(Nat, Nat.mul(2n, 1n+Nat.add(o, s)), 2n+Nat.mul(2n, Nat.add(o, s)), twice(Nat.add(o, s))) : {Nat.add(Nat.sub(2n+Nat.mul(2n, o), 2n+Nat.add(Nat.mul(2n, c), 1n)), Nat.sub(2n+Nat.add(Nat.mul(2n, c), 1n), _)) == B.gap(Nat.add(Nat.mul(2n, c), 1n), o, s) : Nat}
  {==}

def gap_low(p: Nat, +i: Nat, +g: Nat, +s: Nat) -> {B.gap(Nat.add(Nat.mul(2n, Nat.add(p, i)), 1n), Nat.add(p, g), s) == B.gap(Nat.add(Nat.mul(2n, i), 1n), g, s) : Nat}:
  match p:
    case 0n:
      {==}
    case 1n++k:
      Equal.trans(Nat, B.gap(Nat.add(Nat.mul(2n, 1n+Nat.add(k, i)), 1n), 1n+Nat.add(k, g), s), B.gap(Nat.add(Nat.mul(2n, Nat.add(k, i)), 1n), Nat.add(k, g), s), B.gap(Nat.add(Nat.mul(2n, i), 1n), g, s),
        gap_up(Nat.add(k, i), Nat.add(k, g), s), gap_low(k, i, g, s))

def laser_low(+p: Nat, +q: Nat, +i: Nat, +j: Nat, +g: Nat, +l: Nat) -> {B.laser(plain(B.Node{}, Nat.add(p, i), Nat.add(q, j)), plain(B.Smelter{}, Nat.add(p, g), Nat.add(q, l))) == B.laser(plain(B.Node{}, i, j), plain(B.Smelter{}, g, l)) : Bool}:
  +a = B.gap(Nat.add(Nat.mul(2n, i), 1n), g, 2n)
  +b = B.gap(Nat.add(Nat.mul(2n, j), 1n), l, 2n)
  %Equal.sym(Nat, B.gap(Nat.add(Nat.mul(2n, Nat.add(p, i)), 1n), Nat.add(p, g), 2n), a, gap_low(p, i, g, 2n)) :
    {Nat.is_lt(Nat.add(B.square(_), B.square(B.gap(Nat.add(Nat.mul(2n, Nat.add(q, j)), 1n), Nat.add(q, l), 2n))), 144n) == Nat.is_lt(Nat.add(B.square(a), B.square(b)), 144n) : Bool}
  %Equal.sym(Nat, B.gap(Nat.add(Nat.mul(2n, Nat.add(q, j)), 1n), Nat.add(q, l), 2n), b, gap_low(q, j, l, 2n)) :
    {Nat.is_lt(Nat.add(B.square(a), B.square(_)), 144n) == Nat.is_lt(Nat.add(B.square(a), B.square(b)), 144n) : Bool}
  {==}

def side_x(p: Nat, +y: Nat, +v: Nat, +i: Nat, +g: Nat) -> {PF.side(plain(B.Node{}, Nat.add(p, i), y), plain(B.Smelter{}, Nat.add(p, g), v)) == PF.side(plain(B.Node{}, i, y), plain(B.Smelter{}, g, v)) : Bool}:
  match p:
    case 0n:
      {==}
    case 1n+k:
      side_x(k, y, v, i, g)

def side_y(q: Nat, +x: Nat, +u: Nat, +j: Nat, +l: Nat) -> {PF.side(plain(B.Node{}, x, Nat.add(q, j)), plain(B.Smelter{}, u, Nat.add(q, l))) == PF.side(plain(B.Node{}, x, j), plain(B.Smelter{}, u, l)) : Bool}:
  match q:
    case 0n:
      {==}
    case 1n+k:
      side_y(k, x, u, j, l)

def shines_low(+p: Nat, +q: Nat, +i: Nat, +j: Nat, +g: Nat, +l: Nat, h: Yes(shines(Nat.add(p, i), Nat.add(q, j), Nat.add(p, g), Nat.add(q, l)))) -> Yes(shines(i, j, g, l)):
  %laser_low(p, q, i, j, g, l) : Yes(_ || PF.side(plain(B.Node{}, i, j), plain(B.Smelter{}, g, l)))
  %side_y(q, i, g, j, l) : Yes(B.laser(plain(B.Node{}, Nat.add(p, i), Nat.add(q, j)), plain(B.Smelter{}, Nat.add(p, g), Nat.add(q, l))) || _)
  %side_x(p, Nat.add(q, j), Nat.add(q, l), i, g) : Yes(B.laser(plain(B.Node{}, Nat.add(p, i), Nat.add(q, j)), plain(B.Smelter{}, Nat.add(p, g), Nat.add(q, l))) || _)
  h

# ---- The node's place ----

# A node of the print at x, y that lights the tile t of the site.
def Spot(-ts: +List<B.Tile>, -t: B.Tile) -> Type:
  &x: Nat -> (&y: Nat -> (Yes(S.on_k(ts, True{}, x, y)) & Yes(Re.lights(plain(B.Node{}, 4n+x, 4n+y), t))))

def spot_next(+u: B.Tile, +r: +List<B.Tile>, -t: B.Tile, h: Spot(r, t)) -> Spot(u <> r, t):
  (+x, a) = h
  (+y, b) = a
  (k, z) = b
  (x, (y, (PF.or_r(PF.nd(u) && B.covers(u, x, y), S.on_k(r, True{}, x, y), k), z)))

def self(a: Nat) -> Yes(Nat.is_le(a, a) && Nat.is_lt(a, Nat.add(a, 1n))):
  match a:
    case 0n:
      {==}
    case 1n+k:
      self(k)

def lit_plain(+b: B.Block, +x: Nat, +y: Nat, -r: Game.Rot, -i: Maybe<&2, M.Item>, -o: Maybe<&2, Game.Link>, -ls: +List<Game.Link>, t: B.Tile, h: Yes(Re.lights(B.Tile{b, x, y, r, i, o, ls}, t))) -> Yes(Re.lights(plain(b, x, y), t)):
  match t:
    case B.Tile{c, u, v, r2, i2, o2, l2}:
      h

def node_block(b: B.Block, n: Yes(B.is_node(b))) -> {b == B.Node{} : B.Block}:
  match b:
    case B.Node{}:
      {==}
    case B.Smelter{}:
      Empty.absurd({B.Smelter{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Conveyor{}:
      Empty.absurd({B.Conveyor{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Titanium{}:
      Empty.absurd({B.Titanium{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Armored{}:
      Empty.absurd({B.Armored{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Plastanium{}:
      Empty.absurd({B.Plastanium{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Junction{}:
      Empty.absurd({B.Junction{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Bridge{}:
      Empty.absurd({B.Bridge{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Phase{}:
      Empty.absurd({B.Phase{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Sorter{}:
      Empty.absurd({B.Sorter{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Inverted{}:
      Empty.absurd({B.Inverted{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Router{}:
      Empty.absurd({B.Router{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Distributor{}:
      Empty.absurd({B.Distributor{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Overflow{}:
      Empty.absurd({B.Overflow{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Underflow{}:
      Empty.absurd({B.Underflow{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Unloader{}:
      Empty.absurd({B.Unloader{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Driver{}:
      Empty.absurd({B.Driver{} == B.Node{} : B.Block}, A.false_true(n))
    case B.Void{}:
      Empty.absurd({B.Void{} == B.Node{} : B.Block}, A.false_true(n))

def spot_here(+b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +o: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +rest: +List<B.Tile>, +t: B.Tile, +h: Yes(Re.lights(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(o), B.shift_links(ls)}, t))) -> Spot(B.Tile{b, x, y, r, i, o, ls} <> rest, t):
  +q = {B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(o), B.shift_links(ls)} : B.Tile}
  +n = {Pl.and_l(B.is_node(b), B.laser(q, t) || PF.side(q, t), h) : Yes(B.is_node(b))}
  +e = {node_block(b, n) : {b == B.Node{} : B.Block}}
  (x, (y, (PF.or_l(B.is_node(b) && B.covers(B.Tile{b, x, y, r, i, o, ls}, x, y), S.on_k(rest, True{}, x, y), M.joined(B.is_node(b), B.covers(B.Tile{b, x, y, r, i, o, ls}, x, y), n,
      (%Equal.sym(B.Block, b, B.Node{}, e) : Yes(B.covers(B.Tile{_, x, y, r, i, o, ls}, x, y)) M.joined(Nat.is_le(x, x) && Nat.is_lt(x, Nat.add(x, 1n)), Nat.is_le(y, y) && Nat.is_lt(y, Nat.add(y, 1n)), self(x), self(y))))),
    (%e : Yes(Re.lights(plain(_, 4n+x, 4n+y), t)) lit_plain(b, 4n+x, 4n+y, r, i, B.shift_to(o), B.shift_links(ls), t, h)))))

def spot(ts: +List<B.Tile>, +t: B.Tile, h: Yes(Re.some_node(B.shift(ts), t))) -> Spot(ts, t):
  match ts:
    case Nil{}:
      Empty.absurd(Spot(Nil{}, t), A.false_true(h))
    case Con{B.Tile{+b, +x, +y, +r, +i, +o, +ls}, +rest}:
      S.either(Re.lights(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(o), B.shift_links(ls)}, t), Re.some_node(B.shift(rest), t), Spot(B.Tile{b, x, y, r, i, o, ls} <> rest, t), h,
        +z => spot_here(b, x, y, r, i, o, ls, rest, t, z), z => spot_next(B.Tile{b, x, y, r, i, o, ls}, rest, t, spot(rest, t, z)))

# ---- Its cell ----

# A cell of the box where a node stands that lights the smelter at c.
def Lamp(-tiles: +List<B.Tile>, -c: S.Cell) -> Type:
  &v: S.Cell -> (Yes(S.node_in(tiles, v)) & (Yes(S.has(S.cells(S.box_w(tiles), S.box_h(tiles)), v)) & Yes(near(v, c))))

# A smelter's settings don't matter, nor what else the tile holds.
def smelter_lit(b: B.Block, +x: Nat, +y: Nat, -r: Game.Rot, -i: Maybe<&2, M.Item>, -o: Maybe<&2, Game.Link>, -ls: +List<Game.Link>, +p: Nat, +q: Nat, s: Yes(PF.smelts(b)), h: Yes(Re.lights(plain(B.Node{}, p, q), B.Tile{b, x, y, r, i, o, ls}))) -> Yes(shines(p, q, x, y)):
  match b:
    case B.Smelter{}:
      h
    case B.Node{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Conveyor{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Titanium{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Armored{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Plastanium{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Junction{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Bridge{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Phase{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Sorter{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Inverted{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Router{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Distributor{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Overflow{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Underflow{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Unloader{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Driver{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))
    case B.Void{}:
      Empty.absurd(Yes(shines(p, q, x, y)), A.false_true(s))

def corner_lit(t: B.Tile, +p: Nat, +q: Nat, +i: Nat, +j: Nat, +g: Nat, +l: Nat, +k: Yes(S.corner(t, p, q, S.Cell{g, l})), h: Yes(Re.lights(plain(B.Node{}, Nat.add(p, i), Nat.add(q, j)), t))) -> Yes(shines(i, j, g, l)):
  match t:
    case B.Tile{+b, +x, +y, r, s, o, ls}:
      +z = {Pl.and_r(PF.smelts(b), Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)), k) : Yes(Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)))}
      shines_low(p, q, i, j, g, l,
        (%PF.same_nat(x, Nat.add(p, g), Pl.and_l(Nat.is_eq(x, Nat.add(p, g)), Nat.is_eq(y, Nat.add(q, l)), z)) : Yes(shines(Nat.add(p, i), Nat.add(q, j), _, Nat.add(q, l)))
         %PF.same_nat(y, Nat.add(q, l), Pl.and_r(Nat.is_eq(x, Nat.add(p, g)), Nat.is_eq(y, Nat.add(q, l)), z)) : Yes(shines(Nat.add(p, i), Nat.add(q, j), x, _))
         smelter_lit(b, x, y, r, s, o, ls, Nat.add(p, i), Nat.add(q, j), Pl.and_l(PF.smelts(b), Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)), k), h)))

def lamp_made(+tiles: +List<B.Tile>, +t: B.Tile, +g: Nat, +l: Nat, +kc: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +x: Nat, +y: Nat, +k: Yes(S.on_k(tiles, True{}, x, y)), +z: Yes(Re.lights(plain(B.Node{}, 4n+x, 4n+y), t)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +d: Nat, +e: Nat, +p: {Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), 1n+e) == 1n+y : Nat}) -> Lamp(tiles, S.Cell{g, l}):
  +b = {B.bounds(tiles) : B.Bounds}
  +lx = {PF.lo(Pl.X{}, b) : Nat}
  +ly = {PF.lo(Pl.Y{}, b) : Nat}
  +hx = {PF.hi(Pl.X{}, b) : Nat}
  +hy = {PF.hi(Pl.Y{}, b) : Nat}
  (S.Cell{1n+d, 1n+e}, (S.on_site(tiles, lx, ly, True{}, x, y, 1n+d, 1n+e, p, q, k),
    (S.in_cells(S.box_w(tiles), S.box_h(tiles), 1n+d, 1n+e, {==}, S.col_le(lx, hx, x, d, p, S.lt_ends(lx, x, hx, x1, x2), x2), {==}, S.col_le(ly, hy, y, e, q, S.lt_ends(ly, y, hy, y1, y2), y2)),
      corner_lit(t, S.base_x(tiles), S.base_y(tiles), 1n+d, 1n+e, g, l, kc,
        (%Equal.sym(Nat, Nat.add(lx, 1n+d), 1n+x, p) : Yes(Re.lights(plain(B.Node{}, 3n+_, 3n+Nat.add(ly, 1n+e)), t))
         %Equal.sym(Nat, Nat.add(ly, 1n+e), 1n+y, q) : Yes(Re.lights(plain(B.Node{}, 4n+x, 3n+_), t))
         z)))))

def lamp_cols(+tiles: +List<B.Tile>, +t: B.Tile, +g: Nat, +l: Nat, +kc: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +x: Nat, +y: Nat, +k: Yes(S.on_k(tiles, True{}, x, y)), +z: Yes(Re.lights(plain(B.Node{}, 4n+x, 4n+y), t)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    c1: S.At(PF.lo(Pl.X{}, B.bounds(tiles)), x), c2: S.At(PF.lo(Pl.Y{}, B.bounds(tiles)), y)) -> Lamp(tiles, S.Cell{g, l}):
  (+d, p) = c1
  (+e, q) = c2
  lamp_made(tiles, t, g, l, kc, x, y, k, z, x1, x2, y1, y2, d, e, p, q)

def lamp_in(+tiles: +List<B.Tile>, +t: B.Tile, +g: Nat, +l: Nat, +kc: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +x: Nat, +y: Nat, +k: Yes(S.on_k(tiles, True{}, x, y)), +z: Yes(Re.lights(plain(B.Node{}, 4n+x, 4n+y), t)), m: S.Inside(B.bounds(tiles), x, y)) -> Lamp(tiles, S.Cell{g, l}):
  (m1, m2) = m
  (+x1, x2) = m1
  (+y1, y2) = m2
  lamp_cols(tiles, t, g, l, kc, x, y, k, z, x1, x2, y1, y2, S.at_col(PF.lo(Pl.X{}, B.bounds(tiles)), x, x1), S.at_col(PF.lo(Pl.Y{}, B.bounds(tiles)), y, y1))

def lamp_at(+tiles: +List<B.Tile>, +t: B.Tile, +g: Nat, +l: Nat, +kc: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +x: Nat, +y: Nat, +k: Yes(S.on_k(tiles, True{}, x, y)), +z: Yes(Re.lights(plain(B.Node{}, 4n+x, 4n+y), t))) -> Lamp(tiles, S.Cell{g, l}):
  lamp_in(tiles, t, g, l, kc, x, y, k, z, S.in_parts(B.bounds(tiles), x, y, S.und_in(tiles, B.bounds(tiles), x, y, S.boxed_all(tiles), S.on_und(tiles, True{}, x, y, k))))

def lamp_spot(+tiles: +List<B.Tile>, +t: B.Tile, +g: Nat, +l: Nat, +kc: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), s: Spot(tiles, t)) -> Lamp(tiles, S.Cell{g, l}):
  (+x, a) = s
  (+y, b) = a
  (k, z) = b
  lamp_at(tiles, t, g, l, kc, x, y, k, z)

# t: a smelter of the print with its lower left tile on the cell g, l. If a node of the print touches it or has it in its
# laser, some cell of the box holds a node, and the two cells are near.
law lamp:
  for +tiles: +List<B.Tile>
  for +t: B.Tile
  for +g: Nat
  for +l: Nat
  for +kc: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l}))
  for h: Yes(Re.some_node(B.shift(tiles), t))
  Lamp(tiles, S.Cell{g, l})

def lamp(tiles, t, g, l, kc, h):
  lamp_spot(tiles, t, g, l, kc, spot(tiles, t, h))
