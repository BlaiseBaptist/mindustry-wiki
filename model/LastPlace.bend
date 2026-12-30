import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./Machine.bend as M

# Reading the six free tiles off a design with one of the ten drawings.
#
# A frame is a drawing: where its four smelters stand, where its six tiles are, in the order of the
# strip of LastBoard, and how the design is turned against that strip. The two tiles of a column
# and, where a column is two wide, a distributor over all four are its seats. Cells count from 1
# at the lower left corner of the box, as in SharedSize.

# A cell of the box (as SharedSize.Cell).
type Cell is Data:
  Cell{i: Nat, j: Nat}

type Turn is Data:
  Same{}
  Flip{}
  Swap{}
  Spin{}

# size: 1, or 2 for a distributor. js: the tiles of the strip that it takes.
type Seat is Data:
  Seat{size: Nat, at: Cell, js: +List<Nat>}

type Frame is Data:
  Frame{turn: Turn, ovens: +List<Cell>, cells: +List<Cell>, seats: +List<Seat>}

# From a direction in the design to one on the strip.
def tn(t: Turn, d: Game.Rot) -> Game.Rot:
  match t d:
    case Same{} d:
      d
    case Flip{} Game.East{}:
      Game.West{}
    case Flip{} Game.North{}:
      Game.North{}
    case Flip{} Game.West{}:
      Game.East{}
    case Flip{} Game.South{}:
      Game.South{}
    case Swap{} Game.East{}:
      Game.North{}
    case Swap{} Game.North{}:
      Game.East{}
    case Swap{} Game.West{}:
      Game.South{}
    case Swap{} Game.South{}:
      Game.West{}
    case Spin{} Game.East{}:
      Game.North{}
    case Spin{} Game.North{}:
      Game.West{}
    case Spin{} Game.West{}:
      Game.South{}
    case Spin{} Game.South{}:
      Game.East{}

# And back.
def un(t: Turn, d: Game.Rot) -> Game.Rot:
  match t d:
    case Same{} d:
      d
    case Flip{} d:
      tn(Flip{}, d)
    case Swap{} d:
      tn(Swap{}, d)
    case Spin{} Game.East{}:
      Game.South{}
    case Spin{} Game.North{}:
      Game.East{}
    case Spin{} Game.West{}:
      Game.North{}
    case Spin{} Game.South{}:
      Game.West{}

def turn_of(g: Frame) -> Turn:
  match g:
    case Frame{t, os, cs, ss}:
      t

def ovens_of(g: Frame) -> +List<Cell>:
  match g:
    case Frame{t, os, cs, ss}:
      os

def cells_of(g: Frame) -> +List<Cell>:
  match g:
    case Frame{t, os, cs, ss}:
      cs

def seats_of(g: Frame) -> +List<Seat>:
  match g:
    case Frame{t, os, cs, ss}:
      ss

# ---- Places on the site ----

# The site place of a cell, if the box starts lx, ly from the design's origin.
def sx(+lx: Nat, c: Cell) -> Nat:
  match c:
    case Cell{i, j}:
      Nat.add(3n+lx, i)

def sy(+ly: Nat, c: Cell) -> Nat:
  match c:
    case Cell{i, j}:
      Nat.add(3n+ly, j)

# On which side a block of size s at x, y touches one of size r at u, v (Blocks.touching).
def touch(+s: Nat, +x: Nat, +y: Nat, +r: Nat, +u: Nat, +v: Nat) -> Maybe<&2, Game.Rot>:
  +ox = Nat.is_lt(x, Nat.add(u, r)) && Nat.is_lt(u, Nat.add(x, s))
  +oy = Nat.is_lt(y, Nat.add(v, r)) && Nat.is_lt(v, Nat.add(y, s))
  M.toward(oy && Nat.is_eq(u, Nat.add(x, s)), ox && Nat.is_eq(v, Nat.add(y, s)), oy && Nat.is_eq(Nat.add(u, r), x), ox && Nat.is_eq(Nat.add(v, r), y))

def touch_at(+lx: Nat, +ly: Nat, +s: Nat, +c: Cell, +r: Nat, +e: Cell) -> Maybe<&2, Game.Rot>:
  touch(s, sx(lx, c), sy(ly, c), r, sx(lx, e), sy(ly, e))

def num_or(yes: Bool, a: Nat, b: Nat) -> Nat:
  match yes:
    case True{}:
      a
    case False{}:
      b

# Which of the cells stands at x, y; 9 if none.
def cell_no(cs: +List<Cell>, +lx: Nat, +ly: Nat, +x: Nat, +y: Nat, +k: Nat) -> Nat:
  match cs:
    case Nil{}:
      9n
    case Con{+c, r}:
      num_or(Nat.is_eq(x, sx(lx, c)) && Nat.is_eq(y, sy(ly, c)), k, cell_no(r, lx, ly, x, y, 1n+k))

# ---- The ten frames ----

# The strips of LastTreesA, B and C, as they are, mirrored, and standing.
def a_same() -> Frame:
  Frame{Same{}, [Cell{1n, 1n}, Cell{4n, 1n}, Cell{6n, 1n}, Cell{9n, 1n}], [Cell{3n, 1n}, Cell{3n, 2n}, Cell{8n, 1n}, Cell{8n, 2n}, Cell{11n, 1n}, Cell{11n, 2n}],
    [Seat{1n, Cell{3n, 1n}, [0n]}, Seat{1n, Cell{3n, 2n}, [1n]}, Seat{1n, Cell{8n, 1n}, [2n]}, Seat{1n, Cell{8n, 2n}, [3n]}, Seat{1n, Cell{11n, 1n}, [4n]}, Seat{1n, Cell{11n, 2n}, [5n]}]}

def b_same() -> Frame:
  Frame{Same{}, [Cell{1n, 1n}, Cell{4n, 1n}, Cell{6n, 1n}, Cell{10n, 1n}], [Cell{3n, 1n}, Cell{3n, 2n}, Cell{8n, 1n}, Cell{8n, 2n}, Cell{9n, 1n}, Cell{9n, 2n}],
    [Seat{1n, Cell{3n, 1n}, [0n]}, Seat{1n, Cell{3n, 2n}, [1n]}, Seat{1n, Cell{8n, 1n}, [2n]}, Seat{1n, Cell{8n, 2n}, [3n]}, Seat{1n, Cell{9n, 1n}, [4n]}, Seat{1n, Cell{9n, 2n}, [5n]}, Seat{2n, Cell{8n, 1n}, [2n, 3n, 4n, 5n]}]}

def c_same() -> Frame:
  Frame{Same{}, [Cell{1n, 1n}, Cell{4n, 1n}, Cell{7n, 1n}, Cell{10n, 1n}], [Cell{3n, 1n}, Cell{3n, 2n}, Cell{6n, 1n}, Cell{6n, 2n}, Cell{9n, 1n}, Cell{9n, 2n}],
    [Seat{1n, Cell{3n, 1n}, [0n]}, Seat{1n, Cell{3n, 2n}, [1n]}, Seat{1n, Cell{6n, 1n}, [2n]}, Seat{1n, Cell{6n, 2n}, [3n]}, Seat{1n, Cell{9n, 1n}, [4n]}, Seat{1n, Cell{9n, 2n}, [5n]}]}

def b_flip() -> Frame:
  Frame{Flip{}, [Cell{10n, 1n}, Cell{7n, 1n}, Cell{5n, 1n}, Cell{1n, 1n}], [Cell{9n, 1n}, Cell{9n, 2n}, Cell{4n, 1n}, Cell{4n, 2n}, Cell{3n, 1n}, Cell{3n, 2n}],
    [Seat{1n, Cell{9n, 1n}, [0n]}, Seat{1n, Cell{9n, 2n}, [1n]}, Seat{1n, Cell{4n, 1n}, [2n]}, Seat{1n, Cell{4n, 2n}, [3n]}, Seat{1n, Cell{3n, 1n}, [4n]}, Seat{1n, Cell{3n, 2n}, [5n]}, Seat{2n, Cell{3n, 1n}, [2n, 3n, 4n, 5n]}]}

def a_flip() -> Frame:
  Frame{Flip{}, [Cell{10n, 1n}, Cell{7n, 1n}, Cell{5n, 1n}, Cell{2n, 1n}], [Cell{9n, 1n}, Cell{9n, 2n}, Cell{4n, 1n}, Cell{4n, 2n}, Cell{1n, 1n}, Cell{1n, 2n}],
    [Seat{1n, Cell{9n, 1n}, [0n]}, Seat{1n, Cell{9n, 2n}, [1n]}, Seat{1n, Cell{4n, 1n}, [2n]}, Seat{1n, Cell{4n, 2n}, [3n]}, Seat{1n, Cell{1n, 1n}, [4n]}, Seat{1n, Cell{1n, 2n}, [5n]}]}

def a_swap() -> Frame:
  Frame{Swap{}, [Cell{1n, 1n}, Cell{1n, 4n}, Cell{1n, 6n}, Cell{1n, 9n}], [Cell{1n, 3n}, Cell{2n, 3n}, Cell{1n, 8n}, Cell{2n, 8n}, Cell{1n, 11n}, Cell{2n, 11n}],
    [Seat{1n, Cell{1n, 3n}, [0n]}, Seat{1n, Cell{2n, 3n}, [1n]}, Seat{1n, Cell{1n, 8n}, [2n]}, Seat{1n, Cell{2n, 8n}, [3n]}, Seat{1n, Cell{1n, 11n}, [4n]}, Seat{1n, Cell{2n, 11n}, [5n]}]}

def b_swap() -> Frame:
  Frame{Swap{}, [Cell{1n, 1n}, Cell{1n, 4n}, Cell{1n, 6n}, Cell{1n, 10n}], [Cell{1n, 3n}, Cell{2n, 3n}, Cell{1n, 8n}, Cell{2n, 8n}, Cell{1n, 9n}, Cell{2n, 9n}],
    [Seat{1n, Cell{1n, 3n}, [0n]}, Seat{1n, Cell{2n, 3n}, [1n]}, Seat{1n, Cell{1n, 8n}, [2n]}, Seat{1n, Cell{2n, 8n}, [3n]}, Seat{1n, Cell{1n, 9n}, [4n]}, Seat{1n, Cell{2n, 9n}, [5n]}, Seat{2n, Cell{1n, 8n}, [2n, 3n, 4n, 5n]}]}

def c_swap() -> Frame:
  Frame{Swap{}, [Cell{1n, 1n}, Cell{1n, 4n}, Cell{1n, 7n}, Cell{1n, 10n}], [Cell{1n, 3n}, Cell{2n, 3n}, Cell{1n, 6n}, Cell{2n, 6n}, Cell{1n, 9n}, Cell{2n, 9n}],
    [Seat{1n, Cell{1n, 3n}, [0n]}, Seat{1n, Cell{2n, 3n}, [1n]}, Seat{1n, Cell{1n, 6n}, [2n]}, Seat{1n, Cell{2n, 6n}, [3n]}, Seat{1n, Cell{1n, 9n}, [4n]}, Seat{1n, Cell{2n, 9n}, [5n]}]}

def b_spin() -> Frame:
  Frame{Spin{}, [Cell{1n, 10n}, Cell{1n, 7n}, Cell{1n, 5n}, Cell{1n, 1n}], [Cell{1n, 9n}, Cell{2n, 9n}, Cell{1n, 4n}, Cell{2n, 4n}, Cell{1n, 3n}, Cell{2n, 3n}],
    [Seat{1n, Cell{1n, 9n}, [0n]}, Seat{1n, Cell{2n, 9n}, [1n]}, Seat{1n, Cell{1n, 4n}, [2n]}, Seat{1n, Cell{2n, 4n}, [3n]}, Seat{1n, Cell{1n, 3n}, [4n]}, Seat{1n, Cell{2n, 3n}, [5n]}, Seat{2n, Cell{1n, 3n}, [2n, 3n, 4n, 5n]}]}

def a_spin() -> Frame:
  Frame{Spin{}, [Cell{1n, 10n}, Cell{1n, 7n}, Cell{1n, 5n}, Cell{1n, 2n}], [Cell{1n, 9n}, Cell{2n, 9n}, Cell{1n, 4n}, Cell{2n, 4n}, Cell{1n, 1n}, Cell{2n, 1n}],
    [Seat{1n, Cell{1n, 9n}, [0n]}, Seat{1n, Cell{2n, 9n}, [1n]}, Seat{1n, Cell{1n, 4n}, [2n]}, Seat{1n, Cell{2n, 4n}, [3n]}, Seat{1n, Cell{1n, 1n}, [4n]}, Seat{1n, Cell{2n, 1n}, [5n]}]}

# ---- Shifting the box ----

def touch_x(lx: Nat, +ly: Nat, +s: Nat, +i: Nat, +j: Nat, +r: Nat, +u: Nat, +v: Nat) -> {touch_at(lx, ly, s, Cell{i, j}, r, Cell{u, v}) == touch_at(0n, ly, s, Cell{i, j}, r, Cell{u, v}) : Maybe<&2, Game.Rot>}:
  match lx:
    case 0n:
      {==}
    case 1n+k:
      touch_x(k, ly, s, i, j, r, u, v)

def touch_y(ly: Nat, +s: Nat, +i: Nat, +j: Nat, +r: Nat, +u: Nat, +v: Nat) -> {touch_at(0n, ly, s, Cell{i, j}, r, Cell{u, v}) == touch_at(0n, 0n, s, Cell{i, j}, r, Cell{u, v}) : Maybe<&2, Game.Rot>}:
  match ly:
    case 0n:
      {==}
    case 1n+k:
      touch_y(k, s, i, j, r, u, v)

def touch_low(+lx: Nat, +ly: Nat, +s: Nat, +c: Cell, +r: Nat, +e: Cell) -> {touch_at(lx, ly, s, c, r, e) == touch_at(0n, 0n, s, c, r, e) : Maybe<&2, Game.Rot>}:
  match c e:
    case Cell{+i, +j} Cell{+u, +v}:
      Equal.trans(Maybe<&2, Game.Rot>, touch_at(lx, ly, s, Cell{i, j}, r, Cell{u, v}), touch_at(0n, ly, s, Cell{i, j}, r, Cell{u, v}), touch_at(0n, 0n, s, Cell{i, j}, r, Cell{u, v}),
        touch_x(lx, ly, s, i, j, r, u, v), touch_y(ly, s, i, j, r, u, v))

# ---- Neighbours in the design are neighbours on the strip ----

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def has_no(js: +List<Nat>, +j: Nat) -> Bool:
  match js:
    case Nil{}:
      False{}
    case Con{+k, r}:
      Nat.is_eq(k, j) || has_no(r, j)

def is_side(s: K.Side, t: K.Side) -> Bool:
  match s t:
    case K.Rim{} K.Rim{}:
      True{}
    case K.By{j} K.By{k}:
      Nat.is_eq(j, k)
    case K.Fire{p} K.Fire{q}:
      Nat.is_eq(p, q)
    case _ _:
      False{}

# Tile k is on side x of tile j, and j on the other side of k.
def mutual(+f: +List<K.Sides>, +x: Game.Rot, +j: Nat, +k: Nat) -> Bool:
  is_side(K.side(f, j, x), K.By{k}) && is_side(K.side(f, k, K.back(x)), K.By{j})

def some_k(ks: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot, +j: Nat) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{+k, r}:
      mutual(f, x, j, k) || some_k(r, f, x, j)

def some_jk(js: +List<Nat>, +ks: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot) -> Bool:
  match js:
    case Nil{}:
      False{}
    case Con{+j, r}:
      some_k(ks, f, x, j) || some_jk(r, ks, f, x)

def some_fire(js: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot, +q: Nat) -> Bool:
  match js:
    case Nil{}:
      False{}
    case Con{+j, r}:
      is_side(K.side(f, j, x), K.Fire{q}) || some_fire(r, f, x, q)

def size_of(p: Seat) -> Nat:
  match p:
    case Seat{s, c, js}:
      s

def at_of(p: Seat) -> Cell:
  match p:
    case Seat{s, c, js}:
      c

def js_of(p: Seat) -> +List<Nat>:
  match p:
    case Seat{s, c, js}:
      js

def meets(m: Maybe<&2, Game.Rot>, +t: Turn, +f: +List<K.Sides>, +js: +List<Nat>, +ks: +List<Nat>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{d}:
      some_jk(js, ks, f, tn(t, d))

def drops(m: Maybe<&2, Game.Rot>, +t: Turn, +f: +List<K.Sides>, +js: +List<Nat>, +q: Nat) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{d}:
      some_fire(js, f, tn(t, d), q)

def lifts(m: Maybe<&2, Game.Rot>, +t: Turn, +f: +List<K.Sides>, +js: +List<Nat>, +q: Nat) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{d}:
      some_fire(js, f, K.back(tn(t, d)), q)

# p touches each seat, and each smelter from number q on, as on the strip.
def seat_seats(qs: +List<Seat>, +p: Seat, +t: Turn, +f: +List<K.Sides>) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+q, r}:
      meets(touch_at(0n, 0n, size_of(p), at_of(p), size_of(q), at_of(q)), t, f, js_of(p), js_of(q)) && seat_seats(r, p, t, f)

def seat_ovens(os: +List<Cell>, +q: Nat, +p: Seat, +t: Turn, +f: +List<K.Sides>) -> Bool:
  match os:
    case Nil{}:
      True{}
    case Con{+o, r}:
      (drops(touch_at(0n, 0n, size_of(p), at_of(p), 2n, o), t, f, js_of(p), q) && lifts(touch_at(0n, 0n, 2n, o, size_of(p), at_of(p)), t, f, js_of(p), q)) && seat_ovens(r, 1n+q, p, t, f)

def beside_ok(ps: +List<Seat>, +g: Frame, +f: +List<K.Sides>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      (seat_seats(seats_of(g), p, turn_of(g), f) && seat_ovens(ovens_of(g), 0n, p, turn_of(g), f)) && beside_ok(r, g, f)

# ---- Which tiles a seat takes ----

# A block of size s at the place x, y covers u, v (Blocks.covers).
def cover(+s: Nat, +x: Nat, +y: Nat, +u: Nat, +v: Nat) -> Bool:
  M.inside(u, x, s) && M.inside(v, y, s)

def cover_at(+lx: Nat, +ly: Nat, +s: Nat, +c: Cell, +e: Cell) -> Bool:
  cover(s, sx(lx, c), sy(ly, c), sx(lx, e), sy(ly, e))

def covers_no(m: Maybe<&2, Cell>, +s: Nat, +c: Cell) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{e}:
      cover_at(0n, 0n, s, c, e)

def cover_all(js: +List<Nat>, +cs: +List<Cell>, +s: Nat, +c: Cell) -> Bool:
  match js:
    case Nil{}:
      True{}
    case Con{+j, r}:
      covers_no(List.get(&2, Cell, cs, j), s, c) && cover_all(r, cs, s, c)

# On the strip a distributor is four routers: from each of them an item gets to each other.
def near_two(+f: +List<K.Sides>, +j: Nat, +k: Nat) -> Bool:
  (mutual(f, Game.East{}, j, k) || mutual(f, Game.North{}, j, k)) || (mutual(f, Game.West{}, j, k) || mutual(f, Game.South{}, j, k))

def over_two(ms: +List<Nat>, +f: +List<K.Sides>, +j: Nat, +k: Nat) -> Bool:
  match ms:
    case Nil{}:
      False{}
    case Con{+m, r}:
      (near_two(f, j, m) && near_two(f, m, k)) || over_two(r, f, j, k)

def paths_from(ks: +List<Nat>, +js: +List<Nat>, +f: +List<K.Sides>, +j: Nat) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{+k, r}:
      (Nat.is_eq(j, k) || (near_two(f, j, k) || over_two(js, f, j, k))) && paths_from(r, js, f, j)

def paths(hs: +List<Nat>, +js: +List<Nat>, +f: +List<K.Sides>) -> Bool:
  match hs:
    case Nil{}:
      True{}
    case Con{+i, r}:
      paths_from(js, js, f, i) && paths(r, js, f)

def number_of(cs: +List<Cell>, +c: Cell) -> Nat:
  cell_no(cs, 0n, 0n, sx(0n, c), sy(0n, c), 0n)

def seats_ok(ps: +List<Seat>, +g: Frame, +f: +List<K.Sides>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      (has_no(js_of(p), number_of(cells_of(g), at_of(p))) && (cover_all(js_of(p), cells_of(g), size_of(p), at_of(p)) && paths(js_of(p), js_of(p), f))) && seats_ok(r, g, f)

# Cell number k, k + 1, ... is found under its number.
def numbered(cs: +List<Cell>, +all: +List<Cell>, +k: Nat) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, r}:
      Nat.is_eq(number_of(all, c), k) && numbered(r, all, 1n+k)

# ---- Each block has a seat ----

def under_any(os: +List<Cell>, +c: Cell) -> Bool:
  match os:
    case Nil{}:
      False{}
    case Con{+o, r}:
      cover_at(0n, 0n, 2n, o, c) || under_any(r, c)

def same_cell(a: Cell, b: Cell) -> Bool:
  match a b:
    case Cell{i, j} Cell{u, v}:
      Nat.is_eq(i, u) && Nat.is_eq(j, v)

def seat_for(ps: +List<Seat>, +s: Nat, +c: Cell) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{+p, r}:
      (Nat.is_eq(size_of(p), s) && same_cell(at_of(p), c)) || seat_for(r, s, c)
