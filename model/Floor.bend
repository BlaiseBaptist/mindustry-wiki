import Base
import ./Game.bend as Game
import ./Arith.bend as A
import ./Place.bend as P

# A lower bound on the area of a print with k running smelters, by counting
# tiles: `floor`, the last def of this file. The facts about item flow and
# power are its arguments; this file proves only the counting and the
# geometry. explore/fable-floor/FLOOR.md has the proof on paper and says
# where each argument comes from in the port rules.

def Yes(b: Bool) -> Data:
  P.Yes(b)

# Tiles

def is_smelter(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{Game.Smelter{}, x, y, r, ls}:
      True{}
    case Game.Tile{b, x, y, r, ls}:
      False{}

def is_belt(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{Game.Conveyor{}, x, y, r, ls}:
      True{}
    case Game.Tile{Game.Titanium{}, x, y, r, ls}:
      True{}
    case Game.Tile{b, x, y, r, ls}:
      False{}

def is_node(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{Game.Node{}, x, y, r, ls}:
      True{}
    case Game.Tile{b, x, y, r, ls}:
      False{}

def rot(t: Game.Tile) -> Game.Rot:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      r

def links(t: Game.Tile) -> +List<Game.Link>:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      ls

def bit(b: Bool) -> Nat:
  P.bit(b)

# n if b, else nothing.
def gate(b: Bool, n: Nat) -> Nat:
  match b:
    case False{}:
      0n
    case True{}:
      n

# Cells around a tile. A cell is named one right and one up of where it is,
# so the cells around (x, y) are (dx + x, dy + y) with dx and dy from 0 to 2
# and nothing is subtracted. (1 + x, 1 + y) is the cell (x, y) itself.

# Whether s covers the cell named (i, j).
def box(x: Nat, y: Nat, +e: Nat, i: Nat, j: Nat) -> Bool:
  Bool.and(P.within(1n+x, i, e), P.within(1n+y, j, e))

def on(+s: Game.Tile, i: Nat, j: Nat) -> Bool:
  box(P.pos(P.X{}, s), P.pos(P.Y{}, s), P.extent(s), i, j)

# The step a belt turned r pushes its items, as dx and dy.
def dx(r: Game.Rot) -> Nat:
  match r:
    case Game.East{}:
      2n
    case Game.North{}:
      1n
    case Game.West{}:
      0n
    case Game.South{}:
      1n

def dy(r: Game.Rot) -> Nat:
  match r:
    case Game.East{}:
      1n
    case Game.North{}:
      2n
    case Game.West{}:
      1n
    case Game.South{}:
      0n

def back(r: Game.Rot) -> Game.Rot:
  match r:
    case Game.East{}:
      Game.West{}
    case Game.North{}:
      Game.South{}
    case Game.West{}:
      Game.East{}
    case Game.South{}:
      Game.North{}

def left(r: Game.Rot) -> Game.Rot:
  match r:
    case Game.East{}:
      Game.North{}
    case Game.North{}:
      Game.West{}
    case Game.West{}:
      Game.South{}
    case Game.South{}:
      Game.East{}

def right(r: Game.Rot) -> Game.Rot:
  back(left(r))

# The cell next to t on the side r.
def at_x(r: Game.Rot, t: Game.Tile) -> Nat:
  Nat.add(dx(r), P.pos(P.X{}, t))

def at_y(r: Game.Rot, t: Game.Tile) -> Nat:
  Nat.add(dy(r), P.pos(P.Y{}, t))

# Whether s covers the cell next to t on the side r.
def beside(+r: Game.Rot, +t: Game.Tile, s: Game.Tile) -> Bool:
  on(s, at_x(r, t), at_y(r, t))

def opposed(q: Game.Rot, r: Game.Rot) -> Bool:
  match q r:
    case Game.East{} Game.West{}:
      True{}
    case Game.North{} Game.South{}:
      True{}
    case Game.West{} Game.East{}:
      True{}
    case Game.South{} Game.North{}:
      True{}
    case _ _:
      False{}

# Where a belt's items go

# The belt stands on the edge of the tight box of ts and points out of it.
def exits(r: Game.Rot, +ts: +List<Game.Tile>, t: Game.Tile) -> Bool:
  match r:
    case Game.East{}:
      Nat.is_le(P.high(ts, P.X{}), 1n+P.pos(P.X{}, t))
    case Game.North{}:
      Nat.is_le(P.high(ts, P.Y{}), 1n+P.pos(P.Y{}, t))
    case Game.West{}:
      Nat.is_le(P.pos(P.X{}, t), P.low(ts, P.X{}))
    case Game.South{}:
      Nat.is_le(P.pos(P.Y{}, t), P.low(ts, P.Y{}))

def leaves(+ts: +List<Game.Tile>, +t: Game.Tile) -> Bool:
  exits(rot(t), ts, t)

type Seen is Data:
  Gap{}
  Hit{t: Game.Tile}

def pick(hit: Bool, t: Game.Tile, rest: Seen) -> Seen:
  match hit:
    case False{}:
      rest
    case True{}:
      Hit{t}

# The first tile of ts that covers the cell named (i, j).
def find(ts: +List<Game.Tile>, +i: Nat, +j: Nat) -> Seen:
  match ts:
    case Nil{}:
      Gap{}
    case +t <> us:
      pick(on(t, i, j), t, find(us, i, j))

# Where items end: outside the box, in the smelter covering the cell named
# (i, j), or nowhere.
type End is Data:
  Out{}
  Into{i: Nat, j: Nat}
  Stuck{}

type Flow is Data:
  At{t: Game.Tile}
  Over{e: End}

def ride(head_on: Bool, u: Game.Tile) -> Flow:
  match head_on:
    case False{}:
      At{u}
    case True{}:
      Over{Stuck{}}

# Items pushed by a belt turned r into the cell named (i, j), where u stands.
# A smelter takes them, a node does not, and a belt takes them unless it
# points back at the pusher (MACHINE.md: "Head-on: never").
def meet(u: Game.Tile, r: Game.Rot, i: Nat, j: Nat) -> Flow:
  match u:
    case Game.Tile{Game.Smelter{}, x, y, q, ls}:
      Over{Into{i, j}}
    case Game.Tile{Game.Node{}, x, y, q, ls}:
      Over{Stuck{}}
    case Game.Tile{Game.Conveyor{}, x, y, +q, ls}:
      ride(opposed(q, r), Game.Tile{Game.Conveyor{}, x, y, q, ls})
    case Game.Tile{Game.Titanium{}, x, y, +q, ls}:
      ride(opposed(q, r), Game.Tile{Game.Titanium{}, x, y, q, ls})

def look(seen: Seen, r: Game.Rot, i: Nat, j: Nat) -> Flow:
  match seen:
    case Gap{}:
      Over{Stuck{}}
    case Hit{u}:
      meet(u, r, i, j)

# A belt pushes only into the cell it faces.
def push(out: Bool, +ts: +List<Game.Tile>, +t: Game.Tile) -> Flow:
  match out:
    case False{}:
      look(find(ts, at_x(rot(t), t), at_y(rot(t), t)), rot(t), at_x(rot(t), t), at_y(rot(t), t))
    case True{}:
      Over{Out{}}

def step(+ts: +List<Game.Tile>, f: Flow) -> Flow:
  match f:
    case At{+t}:
      push(leaves(ts, t), ts, t)
    case Over{e}:
      Over{e}

def run(n: Nat, +ts: +List<Game.Tile>, f: Flow) -> Flow:
  match n:
    case 0n:
      f
    case 1n+p:
      run(p, ts, step(ts, f))

def end(f: Flow) -> End:
  match f:
    case At{t}:
      Stuck{}
    case Over{e}:
      e

# Follow the belts from t for as many steps as the print has tiles. A chain
# that has not ended by then goes round in a circle.
def sink(+ts: +List<Game.Tile>, t: Game.Tile) -> End:
  end(run(List.length(&2, Game.Tile, ts), ts, At{t}))

def is_out(e: End) -> Bool:
  match e:
    case Out{}:
      True{}
    case Into{i, j}:
      False{}
    case Stuck{}:
      False{}

def is_into(e: End) -> Bool:
  match e:
    case Out{}:
      False{}
    case Into{i, j}:
      True{}
    case Stuck{}:
      False{}

# What is counted

type Cell is Data:
  Cell{i: Nat, j: Nat}

# How many of the cells s covers.
def hits(cs: +List<Cell>, +s: Game.Tile) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Cell{i, j} <> r:
      Nat.add(bit(on(s, i, j)), hits(r, s))

# The cell where t stands, for a block of one tile.
def spot(t: Game.Tile) -> Cell:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      Cell{1n+x, 1n+y}

# The cell next to (x, y) on the side r.
def near_xy(+r: Game.Rot, x: Nat, y: Nat) -> Cell:
  Cell{Nat.add(dx(r), x), Nat.add(dy(r), y)}

# The cell next to t on the side r.
def near(r: Game.Rot, +t: Game.Tile) -> Cell:
  near_xy(r, P.pos(P.X{}, t), P.pos(P.Y{}, t))

def mix(p: Nat, q: Nat) -> Nat:
  match p:
    case 0n:
      0n
    case 1n+m:
      match m:
        case 0n:
          q
        case 1n+n:
          2n

# The cell diagonally next to (x, y), on the sides a and b.
def diag_xy(+a: Game.Rot, +b: Game.Rot, x: Nat, y: Nat) -> Cell:
  Cell{Nat.add(mix(dx(a), dx(b)), x), Nat.add(mix(dy(a), dy(b)), y)}

# The cells the links point at.
def aim(ls: +List<Game.Link>) -> +List<Cell>:
  match ls:
    case Nil{}:
      Nil{}
    case Game.Link{x, y} <> r:
      Cell{1n+x, 1n+y} <> aim(r)

# The cell of the smelter the items end in, if they do.
def target(e: End) -> +List<Cell>:
  match e:
    case Out{}:
      Nil{}
    case Into{i, j}:
      [Cell{i, j}]
    case Stuck{}:
      Nil{}

# The three cells a belt takes items from: behind it and on both sides.
def taps_xy(+r: Game.Rot, +x: Nat, +y: Nat) -> +List<Cell>:
  [near_xy(back(r), x, y), near_xy(left(r), x, y), near_xy(right(r), x, y)]

def taps(r: Game.Rot, +t: Game.Tile) -> +List<Cell>:
  taps_xy(r, P.pos(P.X{}, t), P.pos(P.Y{}, t))

# The two cells diagonally behind a belt.
def slots_xy(+r: Game.Rot, +x: Nat, +y: Nat) -> +List<Cell>:
  [diag_xy(back(r), left(r), x, y), diag_xy(back(r), right(r), x, y)]

def slots(r: Game.Rot, +t: Game.Tile) -> +List<Cell>:
  slots_xy(r, P.pos(P.X{}, t), P.pos(P.Y{}, t))

# The four cells a node touches, and the cells its links point at.
def reach(+t: Game.Tile) -> +List<Cell>:
  near(Game.East{}, t) <> near(Game.North{}, t) <> near(Game.West{}, t) <>
    near(Game.South{}, t) <> aim(links(t))

# Each count pairs running smelters s with tiles t of the print.
#   Here:  s is the smelter t.
#   Feed:  the items of belt t end in s.
#   Tap:   belt t leads out of the box and can take silicon from s, because s
#          is behind or beside it.
#   Slot:  belt t leads out of the box and s covers a cell diagonally behind it.
#   Power: node t touches s or lists a link to it, once per side and link.
#   Help:  t is a tile of some block that moves items, and s touches it.
#   Serve: the same, but not on the side t is turned to.
#   Port:  t is a tile of some block that moves items, and s stands on it.
type Count is Data:
  Here{}
  Feed{}
  Tap{}
  Slot{}
  Power{}
  Help{}
  Serve{}
  Port{}

# s is a smelter standing where t stands.
def same(+s: Game.Tile, +t: Game.Tile) -> Bool:
  Bool.and(is_smelter(s),
    Bool.and(Nat.is_eq(P.pos(P.X{}, s), P.pos(P.X{}, t)),
      Nat.is_eq(P.pos(P.Y{}, s), P.pos(P.Y{}, t))))

# Whether t can count at all.
def open(k: Count, +ps: +List<Game.Tile>, +t: Game.Tile) -> Bool:
  match k:
    case Here{}:
      is_smelter(t)
    case Feed{}:
      is_belt(t)
    case Tap{}:
      Bool.and(is_belt(t), is_out(sink(ps, t)))
    case Slot{}:
      Bool.and(is_belt(t), is_out(sink(ps, t)))
    case Power{}:
      is_node(t)
    case Help{}:
      is_belt(t)
    case Serve{}:
      is_belt(t)
    case Port{}:
      is_belt(t)

# The cells of t that a smelter must cover to count.
def cells(k: Count, +ps: +List<Game.Tile>, +t: Game.Tile) -> +List<Cell>:
  match k:
    case Here{}:
      [spot(t)]
    case Feed{}:
      target(sink(ps, t))
    case Tap{}:
      taps(rot(t), t)
    case Slot{}:
      slots(rot(t), t)
    case Power{}:
      reach(t)
    case Help{}:
      [near(Game.East{}, t), near(Game.North{}, t), near(Game.West{}, t), near(Game.South{}, t)]
    case Serve{}:
      taps(rot(t), t)
    case Port{}:
      [spot(t)]

def fit(k: Count, s: Game.Tile, t: Game.Tile) -> Bool:
  match k:
    case Here{}:
      same(s, t)
    case Feed{}:
      True{}
    case Tap{}:
      True{}
    case Slot{}:
      True{}
    case Power{}:
      True{}
    case Help{}:
      True{}
    case Serve{}:
      True{}
    case Port{}:
      True{}

# How much t counts for s, if it counts.
def share(+k: Count, +ps: +List<Game.Tile>, +s: Game.Tile, +t: Game.Tile) -> Nat:
  gate(fit(k, s, t), hits(cells(k, ps, t), s))

# The most that all running smelters together can count on t.
def limit(k: Count, +ps: +List<Game.Tile>, +t: Game.Tile) -> Nat:
  List.length(&2, Cell, cells(k, ps, t))

def weight(+k: Count, +ps: +List<Game.Tile>, s: Game.Tile, +t: Game.Tile) -> Nat:
  gate(open(k, ps, t), share(k, ps, s, t))

def cap(+k: Count, +ps: +List<Game.Tile>, +t: Game.Tile) -> Nat:
  gate(open(k, ps, t), limit(k, ps, t))

# What the tiles ts count for one running smelter s.
def across(ts: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +s: Game.Tile) -> Nat:
  match ts:
    case Nil{}:
      0n
    case +t <> us:
      Nat.add(weight(k, ps, s, t), across(us, k, ps, s))

# What one tile t counts for the smelters ss.
def shares(ss: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +t: Game.Tile) -> Nat:
  match ss:
    case Nil{}:
      0n
    case +s <> r:
      Nat.add(share(k, ps, s, t), shares(r, k, ps, t))

def down(+k: Count, +ps: +List<Game.Tile>, ss: +List<Game.Tile>, +t: Game.Tile) -> Nat:
  gate(open(k, ps, t), shares(ss, k, ps, t))

def by_rows(ss: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +ts: +List<Game.Tile>) -> Nat:
  match ss:
    case Nil{}:
      0n
    case +s <> r:
      Nat.add(across(ts, k, ps, s), by_rows(r, k, ps, ts))

def by_cols(ts: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +ss: +List<Game.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case +t <> us:
      Nat.add(down(k, ps, ss, t), by_cols(us, k, ps, ss))

# What a tile adds to a total over the print.
#   Cap{k}: the most it counts in the count k.
#   Outs:   1 for a belt whose items leave the box.
#   Nodes:  1 for a node.
#   Spare:  the link slots a node has left, out of 10.
#   Belts:  1 for a belt.
type Measure is Data:
  Cap{k: Count}
  Belts{}
  Outs{}
  Nodes{}
  Spare{}
  Plus{a: Measure, b: Measure}
  Times{c: Nat, m: Measure}

def val(m: Measure, +ps: +List<Game.Tile>, +t: Game.Tile) -> Nat:
  match m:
    case Cap{k}:
      cap(k, ps, t)
    case Belts{}:
      gate(is_belt(t), 1n)
    case Outs{}:
      gate(Bool.and(is_belt(t), is_out(sink(ps, t))), 1n)
    case Nodes{}:
      gate(is_node(t), 1n)
    case Spare{}:
      gate(is_node(t), Nat.sub(10n, List.length(&2, Game.Link, links(t))))
    case Plus{a, b}:
      Nat.add(val(a, ps, t), val(b, ps, t))
    case Times{c, m}:
      Nat.mul(c, val(m, ps, t))

def sum(ts: +List<Game.Tile>, +m: Measure, +ps: +List<Game.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case +t <> us:
      Nat.add(val(m, ps, t), sum(us, m, ps))

def caps(ts: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>) -> Nat:
  sum(ts, Cap{k}, ps)

# Every smelter of ss counts at least r on the tiles ts.
def enough(ss: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +r: Nat,
    +ts: +List<Game.Tile>) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case +s <> rest:
      Bool.and(Nat.is_le(r, across(ts, k, ps, s)), enough(rest, k, ps, r, ts))

# Counting in two orders

def gate_zero(b: Bool) -> {gate(b, 0n) == 0n : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      {==}

def gate_add(b: Bool, -x: Nat, -y: Nat) ->
    {gate(b, Nat.add(x, y)) == Nat.add(gate(b, x), gate(b, y)) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      {==}

def gate_le(b: Bool, -x: Nat, -y: Nat, e: Yes(Nat.is_le(x, y))) ->
    Yes(Nat.is_le(gate(b, x), gate(b, y))):
  match b:
    case False{}:
      {==}
    case True{}:
      e

def gate_below(b: Bool, +x: Nat) -> Yes(Nat.is_le(gate(b, x), x)):
  match b:
    case False{}:
      A.zero_le(x)
    case True{}:
      A.le_refl(x)

def cols_nil(ts: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>) ->
    {by_cols(ts, k, ps, Nil{}) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> us:
      %Equal.sym(Nat, gate(open(k, ps, t), 0n), 0n, gate_zero(open(k, ps, t))) :
        {Nat.add(_, by_cols(us, k, ps, Nil{})) == 0n : Nat}
      cols_nil(us, k, ps)

def cols_cons(ts: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +s: Game.Tile,
    +ss: +List<Game.Tile>) ->
    {by_cols(ts, k, ps, s <> ss) == Nat.add(across(ts, k, ps, s), by_cols(ts, k, ps, ss)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Nat, by_cols(us, k, ps, s <> ss),
        Nat.add(across(us, k, ps, s), by_cols(us, k, ps, ss)), cols_cons(us, k, ps, s, ss)) :
        {Nat.add(gate(open(k, ps, t), Nat.add(share(k, ps, s, t), shares(ss, k, ps, t))), _) ==
          Nat.add(Nat.add(weight(k, ps, s, t), across(us, k, ps, s)),
            Nat.add(down(k, ps, ss, t), by_cols(us, k, ps, ss))) : Nat}
      %Equal.sym(Nat, gate(open(k, ps, t), Nat.add(share(k, ps, s, t), shares(ss, k, ps, t))),
        Nat.add(weight(k, ps, s, t), down(k, ps, ss, t)),
        gate_add(open(k, ps, t), share(k, ps, s, t), shares(ss, k, ps, t))) :
        {Nat.add(_, Nat.add(across(us, k, ps, s), by_cols(us, k, ps, ss))) ==
          Nat.add(Nat.add(weight(k, ps, s, t), across(us, k, ps, s)),
            Nat.add(down(k, ps, ss, t), by_cols(us, k, ps, ss))) : Nat}
      P.swap4(weight(k, ps, s, t), down(k, ps, ss, t), across(us, k, ps, s), by_cols(us, k, ps, ss))

# Summing by smelter or by tile gives the same total.
def swap(ss: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +ts: +List<Game.Tile>) ->
    {by_rows(ss, k, ps, ts) == by_cols(ts, k, ps, ss) : Nat}:
  match ss:
    case Nil{}:
      Equal.sym(Nat, by_cols(ts, k, ps, Nil{}), 0n, cols_nil(ts, k, ps))
    case +s <> +r:
      %Equal.sym(Nat, by_rows(r, k, ps, ts), by_cols(ts, k, ps, r), swap(r, k, ps, ts)) :
        {Nat.add(across(ts, k, ps, s), _) == by_cols(ts, k, ps, s <> r) : Nat}
      Equal.sym(Nat, by_cols(ts, k, ps, s <> r),
        Nat.add(across(ts, k, ps, s), by_cols(ts, k, ps, r)), cols_cons(ts, k, ps, s, r))

def rows_ge(ss: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +r: Nat,
    +ts: +List<Game.Tile>, +e: Yes(enough(ss, k, ps, r, ts))) ->
    Yes(Nat.is_le(Nat.mul(List.length(&2, Game.Tile, ss), r), by_rows(ss, k, ps, ts))):
  match ss:
    case Nil{}:
      {==}
    case +s <> +rest:
      A.add_le_add(r, across(ts, k, ps, s),
        Nat.mul(List.length(&2, Game.Tile, rest), r), by_rows(rest, k, ps, ts),
        P.and_l(Nat.is_le(r, across(ts, k, ps, s)), enough(rest, k, ps, r, ts), e),
        rows_ge(rest, k, ps, r, ts,
          P.and_r(Nat.is_le(r, across(ts, k, ps, s)), enough(rest, k, ps, r, ts), e)))

# One smelter per cell

# How many tiles of ss cover the cell named (i, j).
def tally(ss: +List<Game.Tile>, +i: Nat, +j: Nat) -> Nat:
  match ss:
    case Nil{}:
      0n
    case +s <> r:
      Nat.add(bit(on(s, i, j)), tally(r, i, j))

def on_overlap(+t: Game.Tile, +u: Game.Tile, +i: Nat, +j: Nat, +x: Yes(on(t, i, j)),
    +y: Yes(on(u, i, j))) -> Yes(P.overlap(t, u)):
  P.and_i(P.cross(P.X{}, t, u), P.cross(P.Y{}, t, u),
    P.crosses_shared(1n+P.pos(P.X{}, t), P.extent(t), 1n+P.pos(P.X{}, u), P.extent(u), i,
      P.and_l(P.within(1n+P.pos(P.X{}, t), i, P.extent(t)),
        P.within(1n+P.pos(P.Y{}, t), j, P.extent(t)), x),
      P.and_l(P.within(1n+P.pos(P.X{}, u), i, P.extent(u)),
        P.within(1n+P.pos(P.Y{}, u), j, P.extent(u)), y)),
    P.crosses_shared(1n+P.pos(P.Y{}, t), P.extent(t), 1n+P.pos(P.Y{}, u), P.extent(u), j,
      P.and_r(P.within(1n+P.pos(P.X{}, t), i, P.extent(t)),
        P.within(1n+P.pos(P.Y{}, t), j, P.extent(t)), x),
      P.and_r(P.within(1n+P.pos(P.X{}, u), i, P.extent(u)),
        P.within(1n+P.pos(P.Y{}, u), j, P.extent(u)), y)))

def tally_none(us: +List<Game.Tile>, +t: Game.Tile, +i: Nat, +j: Nat, +e: Yes(P.apart(us, t)),
    +x: Yes(on(t, i, j))) -> {tally(us, i, j) == 0n : Nat}:
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      %Equal.sym(Bool, on(u, i, j), False{}, P.refute(on(u, i, j), y =>
        P.not_yes(P.overlap(t, u), P.and_l(Bool.not(P.overlap(t, u)), P.apart(r, t), e),
          on_overlap(t, u, i, j, x, y)))) :
        {Nat.add(bit(_), tally(r, i, j)) == 0n : Nat}
      tally_none(r, t, i, j, P.and_r(Bool.not(P.overlap(t, u)), P.apart(r, t), e), x)

# Tiles that do not overlap cover a cell at most once.
def tally_one(ss: +List<Game.Tile>, +i: Nat, +j: Nat, +e: Yes(P.separate(ss))) ->
    Yes(Nat.is_le(tally(ss, i, j), 1n)):
  match ss:
    case Nil{}:
      {==}
    case +s <> +r:
      P.cover_step(on(s, i, j), tally(r, i, j),
        +x => tally_none(r, s, i, j, P.and_l(P.apart(r, s), P.separate(r), e), x),
        tally_one(r, i, j, P.and_r(P.apart(r, s), P.separate(r), e)))

# How often the smelters ss cover the cells cs.
def strike(ss: +List<Game.Tile>, +cs: +List<Cell>) -> Nat:
  match ss:
    case Nil{}:
      0n
    case +s <> r:
      Nat.add(hits(cs, s), strike(r, cs))

def strike_nil(ss: +List<Game.Tile>) -> {strike(ss, Nil{}) == 0n : Nat}:
  match ss:
    case Nil{}:
      {==}
    case s <> r:
      strike_nil(r)

def strike_cons(ss: +List<Game.Tile>, +i: Nat, +j: Nat, +cs: +List<Cell>) ->
    {strike(ss, Cell{i, j} <> cs) == Nat.add(tally(ss, i, j), strike(ss, cs)) : Nat}:
  match ss:
    case Nil{}:
      {==}
    case +s <> +r:
      %Equal.sym(Nat, strike(r, Cell{i, j} <> cs), Nat.add(tally(r, i, j), strike(r, cs)),
        strike_cons(r, i, j, cs)) :
        {Nat.add(Nat.add(bit(on(s, i, j)), hits(cs, s)), _) ==
          Nat.add(Nat.add(bit(on(s, i, j)), tally(r, i, j)),
            Nat.add(hits(cs, s), strike(r, cs))) : Nat}
      P.swap4(bit(on(s, i, j)), hits(cs, s), tally(r, i, j), strike(r, cs))

# Each cell is covered at most once.
def strike_le(cs: +List<Cell>, +ss: +List<Game.Tile>, +e: Yes(P.separate(ss))) ->
    Yes(Nat.is_le(strike(ss, cs), List.length(&2, Cell, cs))):
  match cs:
    case Nil{}:
      %Equal.sym(Nat, strike(ss, Nil{}), 0n, strike_nil(ss)) :
        {Nat.is_le(_, 0n) == True{} : Bool}
      {==}
    case Cell{+i, +j} <> +r:
      %Equal.sym(Nat, strike(ss, Cell{i, j} <> r), Nat.add(tally(ss, i, j), strike(ss, r)),
        strike_cons(ss, i, j, r)) :
        {Nat.is_le(_, 1n+List.length(&2, Cell, r)) == True{} : Bool}
      A.add_le_add(tally(ss, i, j), 1n, strike(ss, r), List.length(&2, Cell, r),
        tally_one(ss, i, j, e), strike_le(r, ss, e))

def shares_le(ss: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +t: Game.Tile) ->
    Yes(Nat.is_le(shares(ss, k, ps, t), strike(ss, cells(k, ps, t)))):
  match ss:
    case Nil{}:
      {==}
    case +s <> +r:
      A.add_le_add(share(k, ps, s, t), hits(cells(k, ps, t), s),
        shares(r, k, ps, t), strike(r, cells(k, ps, t)),
        gate_below(fit(k, s, t), hits(cells(k, ps, t), s)), shares_le(r, k, ps, t))

# No tile counts for more smelters than its limit.
def fair(+ss: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +t: Game.Tile,
    +e: Yes(P.separate(ss))) -> Yes(Nat.is_le(shares(ss, k, ps, t), limit(k, ps, t))):
  A.le_trans(shares(ss, k, ps, t), strike(ss, cells(k, ps, t)), limit(k, ps, t),
    shares_le(ss, k, ps, t), strike_le(cells(k, ps, t), ss, e))

def cols_le(ts: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +ss: +List<Game.Tile>,
    +e: Yes(P.separate(ss))) -> Yes(Nat.is_le(by_cols(ts, k, ps, ss), caps(ts, k, ps))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      A.add_le_add(down(k, ps, ss, t), cap(k, ps, t), by_cols(us, k, ps, ss), caps(us, k, ps),
        gate_le(open(k, ps, t), shares(ss, k, ps, t), limit(k, ps, t), fair(ss, k, ps, t, e)),
        cols_le(us, k, ps, ss, e))

# If every smelter of ss counts r on the print, r times their number is at
# most what the print's tiles allow.
def tallied(+ss: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +r: Nat,
    +ts: +List<Game.Tile>, +sep: Yes(P.separate(ss)), +e: Yes(enough(ss, k, ps, r, ts))) ->
    Yes(Nat.is_le(Nat.mul(List.length(&2, Game.Tile, ss), r), caps(ts, k, ps))):
  A.le_trans(Nat.mul(List.length(&2, Game.Tile, ss), r), by_rows(ss, k, ps, ts), caps(ts, k, ps),
    rows_ge(ss, k, ps, r, ts, e),
    (%Equal.sym(Nat, by_rows(ss, k, ps, ts), by_cols(ts, k, ps, ss), swap(ss, k, ps, ts)) :
       {Nat.is_le(_, caps(ts, k, ps)) == True{} : Bool}
     cols_le(ts, k, ps, ss, sep)))

# Totals over the print

def sum_plus(ts: +List<Game.Tile>, +a: Measure, +b: Measure, +ps: +List<Game.Tile>) ->
    {sum(ts, Plus{a, b}, ps) == Nat.add(sum(ts, a, ps), sum(ts, b, ps)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Nat, sum(us, Plus{a, b}, ps), Nat.add(sum(us, a, ps), sum(us, b, ps)),
        sum_plus(us, a, b, ps)) :
        {Nat.add(Nat.add(val(a, ps, t), val(b, ps, t)), _) ==
          Nat.add(Nat.add(val(a, ps, t), sum(us, a, ps)),
            Nat.add(val(b, ps, t), sum(us, b, ps))) : Nat}
      P.swap4(val(a, ps, t), val(b, ps, t), sum(us, a, ps), sum(us, b, ps))

def sum_times(ts: +List<Game.Tile>, +c: Nat, +m: Measure, +ps: +List<Game.Tile>) ->
    {sum(ts, Times{c, m}, ps) == Nat.mul(c, sum(ts, m, ps)) : Nat}:
  match ts:
    case Nil{}:
      Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c))
    case +t <> +us:
      %Equal.sym(Nat, sum(us, Times{c, m}, ps), Nat.mul(c, sum(us, m, ps)),
        sum_times(us, c, m, ps)) :
        {Nat.add(Nat.mul(c, val(m, ps, t)), _) ==
          Nat.mul(c, Nat.add(val(m, ps, t), sum(us, m, ps))) : Nat}
      Equal.sym(Nat, Nat.mul(c, Nat.add(val(m, ps, t), sum(us, m, ps))),
        Nat.add(Nat.mul(c, val(m, ps, t)), Nat.mul(c, sum(us, m, ps))),
        A.mul_add(c, val(m, ps, t), sum(us, m, ps)))

# The tiles of a print, by what they are for: 4 for a smelter, 1 for a belt
# that ends in a smelter, 1 for a belt that leads out, 1 for a node.
def bill() -> Measure:
  Plus{Times{4n, Cap{Here{}}}, Plus{Cap{Feed{}}, Plus{Outs{}, Nodes{}}}}

# A belt's items end in a smelter or outside, not both.
def ends(e: End) ->
    Yes(Nat.is_le(Nat.add(List.length(&2, Cell, target(e)), Nat.add(gate(is_out(e), 1n), 0n)), 1n)):
  match e:
    case Out{}:
      {==}
    case Into{i, j}:
      {==}
    case Stuck{}:
      {==}

def bill_le(+ps: +List<Game.Tile>, t: Game.Tile) ->
    Yes(Nat.is_le(val(bill(), ps, t), Nat.mul(P.extent(t), P.extent(t)))):
  match t:
    case Game.Tile{Game.Smelter{}, x, y, r, ls}:
      {==}
    case Game.Tile{Game.Conveyor{}, x, y, r, ls}:
      ends(sink(ps, Game.Tile{Game.Conveyor{}, x, y, r, ls}))
    case Game.Tile{Game.Titanium{}, x, y, r, ls}:
      ends(sink(ps, Game.Tile{Game.Titanium{}, x, y, r, ls}))
    case Game.Tile{Game.Node{}, x, y, r, ls}:
      {==}

# No tile is billed for more than its footprint.
def census(ts: +List<Game.Tile>, +ps: +List<Game.Tile>) ->
    Yes(Nat.is_le(sum(ts, bill(), ps), P.area_sum(ts))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      A.add_le_add(val(bill(), ps, t), Nat.mul(P.extent(t), P.extent(t)),
        sum(us, bill(), ps), P.area_sum(us), bill_le(ps, t), census(us, ps))

def bill_sum(+ts: +List<Game.Tile>, +ps: +List<Game.Tile>) ->
    {sum(ts, bill(), ps) ==
      Nat.add(Nat.mul(4n, caps(ts, Here{}, ps)),
        Nat.add(caps(ts, Feed{}, ps), Nat.add(sum(ts, Outs{}, ps), sum(ts, Nodes{}, ps)))) : Nat}:
  %sum_plus(ts, Outs{}, Nodes{}, ps) :
    {sum(ts, bill(), ps) ==
      Nat.add(Nat.mul(4n, caps(ts, Here{}, ps)), Nat.add(caps(ts, Feed{}, ps), _)) : Nat}
  %sum_plus(ts, Cap{Feed{}}, Plus{Outs{}, Nodes{}}, ps) :
    {sum(ts, bill(), ps) == Nat.add(Nat.mul(4n, caps(ts, Here{}, ps)), _) : Nat}
  %sum_times(ts, 4n, Cap{Here{}}, ps) :
    {sum(ts, bill(), ps) ==
      Nat.add(_, sum(ts, Plus{Cap{Feed{}}, Plus{Outs{}, Nodes{}}}, ps)) : Nat}
  sum_plus(ts, Times{4n, Cap{Here{}}}, Plus{Cap{Feed{}}, Plus{Outs{}, Nodes{}}}, ps)

# A belt that leads out counts for at most three smelters as a tap, and for
# at most two by the cells diagonally behind it.

def triple(b: Bool) -> {gate(b, 3n) == Nat.mul(3n, gate(b, 1n)) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      {==}

def double(b: Bool) -> {gate(b, 2n) == Nat.mul(2n, gate(b, 1n)) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      {==}

def tap_outs(ts: +List<Game.Tile>, +ps: +List<Game.Tile>) ->
    {caps(ts, Tap{}, ps) == Nat.mul(3n, sum(ts, Outs{}, ps)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Nat, Nat.mul(3n, Nat.add(val(Outs{}, ps, t), sum(us, Outs{}, ps))),
        Nat.add(Nat.mul(3n, val(Outs{}, ps, t)), Nat.mul(3n, sum(us, Outs{}, ps))),
        A.mul_add(3n, val(Outs{}, ps, t), sum(us, Outs{}, ps))) :
        {Nat.add(gate(Bool.and(is_belt(t), is_out(sink(ps, t))), 3n), caps(us, Tap{}, ps)) ==
          _ : Nat}
      %Equal.sym(Nat, caps(us, Tap{}, ps), Nat.mul(3n, sum(us, Outs{}, ps)), tap_outs(us, ps)) :
        {Nat.add(gate(Bool.and(is_belt(t), is_out(sink(ps, t))), 3n), _) ==
          Nat.add(Nat.mul(3n, val(Outs{}, ps, t)), Nat.mul(3n, sum(us, Outs{}, ps))) : Nat}
      %Equal.sym(Nat, gate(Bool.and(is_belt(t), is_out(sink(ps, t))), 3n),
        Nat.mul(3n, val(Outs{}, ps, t)), triple(Bool.and(is_belt(t), is_out(sink(ps, t))))) :
        {Nat.add(_, Nat.mul(3n, sum(us, Outs{}, ps))) ==
          Nat.add(Nat.mul(3n, val(Outs{}, ps, t)), Nat.mul(3n, sum(us, Outs{}, ps))) : Nat}
      {==}

def slot_outs(ts: +List<Game.Tile>, +ps: +List<Game.Tile>) ->
    {caps(ts, Slot{}, ps) == Nat.mul(2n, sum(ts, Outs{}, ps)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Nat, Nat.mul(2n, Nat.add(val(Outs{}, ps, t), sum(us, Outs{}, ps))),
        Nat.add(Nat.mul(2n, val(Outs{}, ps, t)), Nat.mul(2n, sum(us, Outs{}, ps))),
        A.mul_add(2n, val(Outs{}, ps, t), sum(us, Outs{}, ps))) :
        {Nat.add(gate(Bool.and(is_belt(t), is_out(sink(ps, t))), 2n), caps(us, Slot{}, ps)) ==
          _ : Nat}
      %Equal.sym(Nat, caps(us, Slot{}, ps), Nat.mul(2n, sum(us, Outs{}, ps)), slot_outs(us, ps)) :
        {Nat.add(gate(Bool.and(is_belt(t), is_out(sink(ps, t))), 2n), _) ==
          Nat.add(Nat.mul(2n, val(Outs{}, ps, t)), Nat.mul(2n, sum(us, Outs{}, ps))) : Nat}
      %Equal.sym(Nat, gate(Bool.and(is_belt(t), is_out(sink(ps, t))), 2n),
        Nat.mul(2n, val(Outs{}, ps, t)), double(Bool.and(is_belt(t), is_out(sink(ps, t))))) :
        {Nat.add(_, Nat.mul(2n, sum(us, Outs{}, ps))) ==
          Nat.add(Nat.mul(2n, val(Outs{}, ps, t)), Nat.mul(2n, sum(us, Outs{}, ps))) : Nat}
      {==}

# Nodes: four sides and ten link slots each

def aim_length(ls: +List<Game.Link>) ->
    {List.length(&2, Cell, aim(ls)) == List.length(&2, Game.Link, ls) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Game.Link{x, y} <> r:
      A.succ_cong(List.length(&2, Cell, aim(r)), List.length(&2, Game.Link, r), aim_length(r))

# A node lists at most 10 links.
def roomy(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{Game.Node{}, x, y, r, ls}:
      Nat.is_le(List.length(&2, Game.Link, ls), 10n)
    case Game.Tile{b, x, y, r, ls}:
      True{}

def capped(ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case t <> us:
      Bool.and(roomy(t), capped(us))

# What a node can reach and the slots it has left make 14.
def node_slots(+ps: +List<Game.Tile>, t: Game.Tile, e: Yes(roomy(t))) ->
    {Nat.add(cap(Power{}, ps, t), val(Spare{}, ps, t)) == Nat.mul(14n, val(Nodes{}, ps, t)) : Nat}:
  match t:
    case Game.Tile{Game.Smelter{}, x, y, r, ls}:
      {==}
    case Game.Tile{Game.Conveyor{}, x, y, r, ls}:
      {==}
    case Game.Tile{Game.Titanium{}, x, y, r, ls}:
      {==}
    case Game.Tile{Game.Node{}, x, y, r, +ls}:
      %Equal.sym(Nat, List.length(&2, Cell, aim(ls)), List.length(&2, Game.Link, ls),
        aim_length(ls)) :
        {4n+Nat.add(_, Nat.sub(10n, List.length(&2, Game.Link, ls))) == 14n : Nat}
      Equal.cong(Nat, Nat, n => 4n+n,
        Nat.add(List.length(&2, Game.Link, ls), Nat.sub(10n, List.length(&2, Game.Link, ls))), 10n,
        A.add_sub_of_le(List.length(&2, Game.Link, ls), 10n, e))

def power_sum(ts: +List<Game.Tile>, +ps: +List<Game.Tile>, +e: Yes(capped(ts))) ->
    {Nat.add(caps(ts, Power{}, ps), sum(ts, Spare{}, ps)) ==
      Nat.mul(14n, sum(ts, Nodes{}, ps)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Nat, Nat.mul(14n, Nat.add(val(Nodes{}, ps, t), sum(us, Nodes{}, ps))),
        Nat.add(Nat.mul(14n, val(Nodes{}, ps, t)), Nat.mul(14n, sum(us, Nodes{}, ps))),
        A.mul_add(14n, val(Nodes{}, ps, t), sum(us, Nodes{}, ps))) :
        {Nat.add(Nat.add(cap(Power{}, ps, t), caps(us, Power{}, ps)),
          Nat.add(val(Spare{}, ps, t), sum(us, Spare{}, ps))) == _ : Nat}
      %power_sum(us, ps, P.and_r(roomy(t), capped(us), e)) :
        {Nat.add(Nat.add(cap(Power{}, ps, t), caps(us, Power{}, ps)),
          Nat.add(val(Spare{}, ps, t), sum(us, Spare{}, ps))) ==
          Nat.add(Nat.mul(14n, val(Nodes{}, ps, t)), _) : Nat}
      %node_slots(ps, t, P.and_l(roomy(t), capped(us), e)) :
        {Nat.add(Nat.add(cap(Power{}, ps, t), caps(us, Power{}, ps)),
          Nat.add(val(Spare{}, ps, t), sum(us, Spare{}, ps))) ==
          Nat.add(_, Nat.add(caps(us, Power{}, ps), sum(us, Spare{}, ps))) : Nat}
      P.swap4(cap(Power{}, ps, t), caps(us, Power{}, ps), val(Spare{}, ps, t), sum(us, Spare{}, ps))

# Rounding up

# a / (1 + d) rounded up, when r of the current group is still free.
def groups(a: Nat, +d: Nat, r: Nat) -> Nat:
  match a:
    case 0n:
      0n
    case 1n+p:
      match r:
        case 0n:
          1n+groups(p, d, d)
        case 1n+q:
          groups(p, d, q)

def groups_le(a: Nat, +d: Nat, r: Nat, n: Nat,
    e: Yes(Nat.is_le(a, Nat.add(Nat.mul(n, 1n+d), r)))) -> Yes(Nat.is_le(groups(a, d, r), n)):
  match a r n:
    case 0n _ +n:
      A.zero_le(n)
    case 1n++p 0n 0n:
      e
    case 1n++p 0n 1n++m:
      groups_le(p, d, d, m,
        (%Equal.trans(Nat, Nat.add(Nat.add(d, Nat.mul(m, 1n+d)), 0n),
            Nat.add(d, Nat.mul(m, 1n+d)), Nat.add(Nat.mul(m, 1n+d), d),
            A.add_zero(Nat.add(d, Nat.mul(m, 1n+d))), A.add_comm(d, Nat.mul(m, 1n+d))) :
           {Nat.is_le(p, _) == True{} : Bool}
         e))
    case 1n++p 1n++q +n:
      groups_le(p, d, q, n,
        (%A.add_succ(Nat.mul(n, 1n+d), q) : {Nat.is_le(1n+p, _) == True{} : Bool}
         e))

# The floor

# The fewest belts that lead out when each serves at most 1 + d smelters.
def outlets(k: Nat, d: Nat) -> Nat:
  groups(k, d, 0n)

# The fewest nodes: one link slot stays free for the grid, so n nodes reach
# at most 14 * n - 1 smelters.
def poles(k: Nat) -> Nat:
  groups(1n+k, 13n, 0n)

# 4 k tiles of smelters, 2 k inlet belts, outlets and nodes.
def floor_with(+d: Nat, +k: Nat) -> Nat:
  Nat.add(Nat.mul(4n, k), Nat.add(Nat.mul(k, 2n), Nat.add(outlets(k, d), poles(k))))

def outs_ge(+k: Nat, +d: Nat, +o: Nat, e: Yes(Nat.is_le(k, Nat.mul(1n+d, o)))) ->
    Yes(Nat.is_le(outlets(k, d), o)):
  groups_le(k, d, 0n, o,
    (%Equal.trans(Nat, Nat.mul(1n+d, o), Nat.mul(o, 1n+d), Nat.add(Nat.mul(o, 1n+d), 0n),
        A.mul_comm(1n+d, o),
        Equal.sym(Nat, Nat.add(Nat.mul(o, 1n+d), 0n), Nat.mul(o, 1n+d),
          A.add_zero(Nat.mul(o, 1n+d)))) :
       {Nat.is_le(k, _) == True{} : Bool}
     e))

def poles_ge(+k: Nat, +c: Nat, +spare: Nat, +n: Nat, hk: Yes(Nat.is_le(k, c)),
    hg: Yes(Nat.is_le(1n, spare)), e: {Nat.add(c, spare) == Nat.mul(14n, n) : Nat}) ->
    Yes(Nat.is_le(poles(k), n)):
  groups_le(1n+k, 13n, 0n, n,
    (%Equal.trans(Nat, Nat.add(spare, c), Nat.mul(14n, n), Nat.add(Nat.mul(n, 14n), 0n),
        Equal.trans(Nat, Nat.add(spare, c), Nat.add(c, spare), Nat.mul(14n, n),
          A.add_comm(spare, c), e),
        Equal.trans(Nat, Nat.mul(14n, n), Nat.mul(n, 14n), Nat.add(Nat.mul(n, 14n), 0n),
          A.mul_comm(14n, n),
          Equal.sym(Nat, Nat.add(Nat.mul(n, 14n), 0n), Nat.mul(n, 14n),
            A.add_zero(Nat.mul(n, 14n))))) :
       {Nat.is_le(1n+k, _) == True{} : Bool}
     A.add_le_add(1n, spare, k, c, hg, hk)))

# Add up the four counts.
def settle(+d: Nat, +k: Nat, +s: Nat, +i: Nat, +o: Nat, +n: Nat, +a: Nat,
    hs: Yes(Nat.is_le(k, s)), hi: Yes(Nat.is_le(Nat.mul(k, 2n), i)),
    ho: Yes(Nat.is_le(outlets(k, d), o)), hn: Yes(Nat.is_le(poles(k), n)),
    all: Yes(Nat.is_le(Nat.add(Nat.mul(4n, s), Nat.add(i, Nat.add(o, n))), a))) ->
    Yes(Nat.is_le(floor_with(d, k), a)):
  A.le_trans(floor_with(d, k), Nat.add(Nat.mul(4n, s), Nat.add(i, Nat.add(o, n))), a,
    A.add_le_add(Nat.mul(4n, k), Nat.mul(4n, s),
      Nat.add(Nat.mul(k, 2n), Nat.add(outlets(k, d), poles(k))), Nat.add(i, Nat.add(o, n)),
      A.mul_le_mul_l(4n, k, s, hs),
      A.add_le_add(Nat.mul(k, 2n), i, Nat.add(outlets(k, d), poles(k)), Nat.add(o, n), hi,
        A.add_le_add(outlets(k, d), o, poles(k), n, ho, hn))),
    all)

# The area of the tight box.
def area(+ps: +List<Game.Tile>) -> Nat:
  Nat.mul(P.span(ps, P.X{}), P.span(ps, P.Y{}))

def number(ss: +List<Game.Tile>) -> Nat:
  List.length(&2, Game.Tile, ss)

# The bound with each outgoing belt shared by up to three smelters. Its
# arguments are those of `floor` at the end of the file, which is stronger.
def floor_tap(+ps: +List<Game.Tile>, +runs: +List<Game.Tile>, +apart: Yes(P.separate(ps)),
    +distinct: Yes(P.separate(runs)),
    +placed: Yes(enough(runs, Here{}, ps, 1n, ps)),
    +fed: Yes(enough(runs, Feed{}, ps, 2n, ps)),
    +tapped: Yes(enough(runs, Tap{}, ps, 1n, ps)),
    +lit: Yes(enough(runs, Power{}, ps, 1n, ps)),
    +limited: Yes(capped(ps)),
    +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
    Yes(Nat.is_le(floor_with(2n, number(runs)), area(ps))):
  A.le_trans(floor_with(2n, number(runs)), P.area_sum(ps), area(ps),
    settle(2n, number(runs), caps(ps, Here{}, ps), caps(ps, Feed{}, ps), sum(ps, Outs{}, ps),
      sum(ps, Nodes{}, ps), P.area_sum(ps),
      (%A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Here{}, ps)) == True{} : Bool}
       tallied(runs, Here{}, ps, 1n, ps, distinct, placed)),
      tallied(runs, Feed{}, ps, 2n, ps, distinct, fed),
      outs_ge(number(runs), 2n, sum(ps, Outs{}, ps),
        (%tap_outs(ps, ps) : {Nat.is_le(number(runs), _) == True{} : Bool}
         %A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Tap{}, ps)) == True{} : Bool}
         tallied(runs, Tap{}, ps, 1n, ps, distinct, tapped))),
      poles_ge(number(runs), caps(ps, Power{}, ps), sum(ps, Spare{}, ps), sum(ps, Nodes{}, ps),
        (%A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Power{}, ps)) == True{} : Bool}
         tallied(runs, Power{}, ps, 1n, ps, distinct, lit)),
        grid, power_sum(ps, ps, limited)),
      (%bill_sum(ps, ps) : {Nat.is_le(_, P.area_sum(ps)) == True{} : Bool}
       census(ps, ps))),
    P.packed(ps, apart))

# Two smelters per outgoing belt
#
# Every smelter beside or behind a belt that leads out covers a cell
# diagonally behind some belt that leads out: that belt itself, or the next
# belt down the line. So `tapped` gives the Slot count, and each outgoing belt
# has only two such cells.

def covers(+s: Game.Tile, c: Cell) -> Bool:
  match c:
    case Cell{i, j}:
      on(s, i, j)

# The left or right side of a belt turned r.
def side(+r: Game.Rot, lefts: Bool) -> Game.Rot:
  match lefts:
    case False{}:
      right(r)
    case True{}:
      left(r)

def not_false(b: Bool, n: Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Equal.sym(Bool, False{}, True{}, n)

def no_lt_zero(q: Nat, e: Yes(Nat.is_lt(q, 0n))) -> Empty:
  match q:
    case 0n:
      A.false_true(e)
    case 1n+p:
      A.false_true(e)

def gate_pos(b: Bool, -n: Nat, e: Yes(Nat.is_le(1n, gate(b, n)))) -> Yes(b) & Yes(Nat.is_le(1n, n)):
  match b:
    case False{}:
      Empty.absurd(Yes(False{}) & Yes(Nat.is_le(1n, n)), A.false_true(e))
    case True{}:
      ({==}, e)

def gate_i(b: Bool, -n: Nat, y: Yes(b), e: Yes(Nat.is_le(1n, n))) -> Yes(Nat.is_le(1n, gate(b, n))):
  match b:
    case False{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(y))
    case True{}:
      e

def split_pos(a: Nat, -b: Nat, e: Yes(Nat.is_le(1n, Nat.add(a, b)))) ->
    Yes(Nat.is_le(1n, a)) | Yes(Nat.is_le(1n, b)):
  match a:
    case 0n:
      Inr{e}
    case 1n++p:
      Inl{A.zero_le(p)}

def bit_first(a: Bool, b: Bool, e: Yes(a)) ->
    Yes(Nat.is_le(1n, Nat.add(bit(a), Nat.add(bit(b), 0n)))):
  match a b:
    case False{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(e))
    case False{} True{}:
      {==}
    case True{} False{}:
      {==}
    case True{} True{}:
      {==}

def bit_second(a: Bool, b: Bool, e: Yes(b)) ->
    Yes(Nat.is_le(1n, Nat.add(bit(a), Nat.add(bit(b), 0n)))):
  match a b:
    case False{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(e))
    case False{} True{}:
      {==}
    case True{} False{}:
      {==}
    case True{} True{}:
      {==}

def three(a: Bool, b: Bool, c: Bool,
    e: Yes(Nat.is_le(1n, Nat.add(bit(a), Nat.add(bit(b), Nat.add(bit(c), 0n)))))) ->
    Yes(a) | (Yes(b) | Yes(c)):
  match a b c:
    case True{} _ _:
      Inl{{==}}
    case False{} True{} _:
      Inr{Inl{{==}}}
    case False{} False{} True{}:
      Inr{Inr{{==}}}
    case False{} False{} False{}:
      Empty.absurd(Yes(False{}) | (Yes(False{}) | Yes(False{})), A.false_true(e))

# s covers the first or the second of two cells.
def first(+s: Game.Tile, a: Cell, b: Cell, e: Yes(covers(s, a))) ->
    Yes(Nat.is_le(1n, hits([a, b], s))):
  match a b:
    case Cell{i, j} Cell{k, l}:
      bit_first(on(s, i, j), on(s, k, l), e)

def second(+s: Game.Tile, a: Cell, b: Cell, e: Yes(covers(s, b))) ->
    Yes(Nat.is_le(1n, hits([a, b], s))):
  match a b:
    case Cell{i, j} Cell{k, l}:
      bit_second(on(s, i, j), on(s, k, l), e)

def either(+s: Game.Tile, +a: Cell, +b: Cell, d: Yes(covers(s, a)) | Yes(covers(s, b))) ->
    Yes(Nat.is_le(1n, hits([a, b], s))):
  match d:
    case Inl{e}:
      first(s, a, b, e)
    case Inr{e}:
      second(s, a, b, e)

def either_r(+s: Game.Tile, +a: Cell, +b: Cell, d: Yes(covers(s, b)) | Yes(covers(s, a))) ->
    Yes(Nat.is_le(1n, hits([a, b], s))):
  match d:
    case Inl{e}:
      second(s, a, b, e)
    case Inr{e}:
      first(s, a, b, e)

def on_x(+s: Game.Tile, +i: Nat, +j: Nat, e: Yes(on(s, i, j))) ->
    Yes(P.within(1n+P.pos(P.X{}, s), i, P.extent(s))):
  P.and_l(P.within(1n+P.pos(P.X{}, s), i, P.extent(s)),
    P.within(1n+P.pos(P.Y{}, s), j, P.extent(s)), e)

def on_y(+s: Game.Tile, +i: Nat, +j: Nat, e: Yes(on(s, i, j))) ->
    Yes(P.within(1n+P.pos(P.Y{}, s), j, P.extent(s))):
  P.and_r(P.within(1n+P.pos(P.X{}, s), i, P.extent(s)),
    P.within(1n+P.pos(P.Y{}, s), j, P.extent(s)), e)

# A smelter is two wide: if it covers a cell, it covers the cell before it
# or the cell after it.

def smelter_extent(s: Game.Tile, sm: Yes(is_smelter(s))) -> {P.extent(s) == 2n : Nat}:
  match s:
    case Game.Tile{Game.Smelter{}, x, y, r, ls}:
      {==}
    case Game.Tile{Game.Conveyor{}, x, y, r, ls}:
      Empty.absurd({1n == 2n : Nat}, A.false_true(sm))
    case Game.Tile{Game.Titanium{}, x, y, r, ls}:
      Empty.absurd({1n == 2n : Nat}, A.false_true(sm))
    case Game.Tile{Game.Node{}, x, y, r, ls}:
      Empty.absurd({1n == 2n : Nat}, A.false_true(sm))

def lean(a: Nat, i: Nat, e: Yes(P.within(a, 1n+i, 2n))) ->
    Yes(P.within(a, 2n+i, 2n)) | Yes(P.within(a, i, 2n)):
  match a i:
    case 0n 0n:
      Inr{{==}}
    case 0n 1n+q:
      Empty.absurd(Yes(P.within(0n, 3n+q, 2n)) | Yes(P.within(0n, 1n+q, 2n)), no_lt_zero(q, e))
    case 1n 0n:
      Inl{{==}}
    case 2n+p 0n:
      Empty.absurd(Yes(P.within(2n+p, 2n, 2n)) | Yes(P.within(2n+p, 0n, 2n)), A.false_true(e))
    case 1n+p 1n+q:
      lean(p, q, e)

def lean_and(a: Bool, b: Bool, c: Bool, d: Yes(a) | Yes(b), y: Yes(c)) ->
    Yes(Bool.and(a, c)) | Yes(Bool.and(b, c)):
  match d:
    case Inl{x}:
      Inl{P.and_i(a, c, x, y)}
    case Inr{x}:
      Inr{P.and_i(b, c, x, y)}

def and_lean(c: Bool, a: Bool, b: Bool, y: Yes(c), d: Yes(a) | Yes(b)) ->
    Yes(Bool.and(c, a)) | Yes(Bool.and(c, b)):
  match d:
    case Inl{x}:
      Inl{P.and_i(c, a, y, x)}
    case Inr{x}:
      Inr{P.and_i(c, b, y, x)}

def lean_box_x(+x: Nat, +y: Nat, +i: Nat, +j: Nat, +e: Yes(box(x, y, 2n, 1n+i, j))) ->
    Yes(box(x, y, 2n, 2n+i, j)) | Yes(box(x, y, 2n, i, j)):
  lean_and(P.within(1n+x, 2n+i, 2n), P.within(1n+x, i, 2n), P.within(1n+y, j, 2n),
    lean(1n+x, i, P.and_l(P.within(1n+x, 1n+i, 2n), P.within(1n+y, j, 2n), e)),
    P.and_r(P.within(1n+x, 1n+i, 2n), P.within(1n+y, j, 2n), e))

def lean_box_y(+x: Nat, +y: Nat, +i: Nat, +j: Nat, +e: Yes(box(x, y, 2n, i, 1n+j))) ->
    Yes(box(x, y, 2n, i, 2n+j)) | Yes(box(x, y, 2n, i, j)):
  and_lean(P.within(1n+x, i, 2n), P.within(1n+y, 2n+j, 2n), P.within(1n+y, j, 2n),
    P.and_l(P.within(1n+x, i, 2n), P.within(1n+y, 1n+j, 2n), e),
    lean(1n+y, j, P.and_r(P.within(1n+x, i, 2n), P.within(1n+y, 1n+j, 2n), e)))

def lean_x(+s: Game.Tile, +i: Nat, +j: Nat, +sm: Yes(is_smelter(s)), +e: Yes(on(s, 1n+i, j))) ->
    Yes(on(s, 2n+i, j)) | Yes(on(s, i, j)):
  %Equal.sym(Nat, P.extent(s), 2n, smelter_extent(s, sm)) :
    Yes(box(P.pos(P.X{}, s), P.pos(P.Y{}, s), _, 2n+i, j)) |
      Yes(box(P.pos(P.X{}, s), P.pos(P.Y{}, s), _, i, j))
  lean_box_x(P.pos(P.X{}, s), P.pos(P.Y{}, s), i, j,
    (%smelter_extent(s, sm) : Yes(box(P.pos(P.X{}, s), P.pos(P.Y{}, s), _, 1n+i, j))
     e))

def lean_y(+s: Game.Tile, +i: Nat, +j: Nat, +sm: Yes(is_smelter(s)), +e: Yes(on(s, i, 1n+j))) ->
    Yes(on(s, i, 2n+j)) | Yes(on(s, i, j)):
  %Equal.sym(Nat, P.extent(s), 2n, smelter_extent(s, sm)) :
    Yes(box(P.pos(P.X{}, s), P.pos(P.Y{}, s), _, i, 2n+j)) |
      Yes(box(P.pos(P.X{}, s), P.pos(P.Y{}, s), _, i, j))
  lean_box_y(P.pos(P.X{}, s), P.pos(P.Y{}, s), i, j,
    (%smelter_extent(s, sm) : Yes(box(P.pos(P.X{}, s), P.pos(P.Y{}, s), _, i, 1n+j))
     e))

# A tile of the print does not reach past the tight box, so it covers no
# cell in front of a belt that points out of the box.

def exit_hi(+a: P.Axis, +ps: +List<Game.Tile>, +s: Game.Tile, m: P.Has(s, ps), +v: Nat,
    e: Yes(P.within(1n+P.pos(a, s), 2n+v, P.extent(s))),
    ex: Yes(Nat.is_le(P.high(ps, a), 1n+v))) -> Empty:
  A.lt_not_le(1n+v, P.edge(a, s), P.within_hi(1n+P.pos(a, s), 2n+v, P.extent(s), e),
    A.le_trans(P.edge(a, s), P.high(ps, a), 1n+v,
      P.roof_at(ps, a, P.high(ps, a), s, P.high_roof(ps, a), m), ex))

def exit_lo(+a: P.Axis, +ps: +List<Game.Tile>, +s: Game.Tile, m: P.Has(s, ps), +v: Nat,
    e: Yes(P.within(1n+P.pos(a, s), v, P.extent(s))),
    ex: Yes(Nat.is_le(v, P.low(ps, a)))) -> Empty:
  A.lt_not_le(P.pos(a, s), v,
    A.lt_of_succ_le(P.pos(a, s), v, P.within_lo(1n+P.pos(a, s), v, P.extent(s), e)),
    A.le_trans(v, P.low(ps, a), P.pos(a, s), ex,
      P.floor_at(ps, a, P.low(ps, a), s, P.low_floor(ps, a), m)))

# Following a belt one step

def over_stays(n: Nat, +ps: +List<Game.Tile>, -e: End) -> {run(n, ps, Over{e}) == Over{e} : Flow}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      over_stays(p, ps, e)

# Once the items have ended somewhere, that is where they end.
def done(+n: Nat, +ps: +List<Game.Tile>, -e: End, out: Yes(is_out(end(run(n, ps, Over{e}))))) ->
    Yes(is_out(e)):
  %over_stays(n, ps, e) : Yes(is_out(end(_)))
  out

# Items that are out after p steps are out after one more.
def longer(p: Nat, +ps: +List<Game.Tile>, f: Flow, out: Yes(is_out(end(run(p, ps, f))))) ->
    Yes(is_out(end(run(1n+p, ps, f)))):
  match p f:
    case 0n At{t}:
      Empty.absurd(Yes(is_out(end(run(1n, ps, At{t})))), A.false_true(out))
    case 0n Over{e}:
      out
    case 1n+q f:
      longer(q, ps, step(ps, f), out)

# The belt u takes the items, and they leave the box from there.
def Rides(-u: Game.Tile, -r: Game.Rot, -p: Nat, -ps: +List<Game.Tile>) -> Type:
  Yes(is_belt(u)) & (Yes(Bool.not(opposed(rot(u), r))) & Yes(is_out(end(run(p, ps, At{u})))))

def ride_out(head_on: Bool, -u: Game.Tile, +p: Nat, +ps: +List<Game.Tile>,
    out: Yes(is_out(end(run(p, ps, ride(head_on, u)))))) ->
    Yes(Bool.not(head_on)) & Yes(is_out(end(run(p, ps, At{u})))):
  match head_on:
    case False{}:
      ({==}, out)
    case True{}:
      Empty.absurd(Yes(False{}) & Yes(is_out(end(run(p, ps, At{u})))),
        A.false_true(done(p, ps, Stuck{}, out)))

def meet_out(u: Game.Tile, +r: Game.Rot, -i: Nat, -j: Nat, +p: Nat, +ps: +List<Game.Tile>,
    out: Yes(is_out(end(run(p, ps, meet(u, r, i, j)))))) -> Rides(u, r, p, ps):
  match u:
    case Game.Tile{Game.Smelter{}, x, y, q, ls}:
      Empty.absurd(Rides(Game.Tile{Game.Smelter{}, x, y, q, ls}, r, p, ps),
        A.false_true(done(p, ps, Into{i, j}, out)))
    case Game.Tile{Game.Node{}, x, y, q, ls}:
      Empty.absurd(Rides(Game.Tile{Game.Node{}, x, y, q, ls}, r, p, ps),
        A.false_true(done(p, ps, Stuck{}, out)))
    case Game.Tile{Game.Conveyor{}, x, y, +q, ls}:
      ({==}, ride_out(opposed(q, r), Game.Tile{Game.Conveyor{}, x, y, q, ls}, p, ps, out))
    case Game.Tile{Game.Titanium{}, x, y, +q, ls}:
      ({==}, ride_out(opposed(q, r), Game.Tile{Game.Titanium{}, x, y, q, ls}, p, ps, out))

# A belt u of ts stands on the cell named (i, j), takes the items of a belt
# turned r, and after p more steps they are out.
def Next(-ts: +List<Game.Tile>, -ps: +List<Game.Tile>, -p: Nat, -r: Game.Rot, -i: Nat,
    -j: Nat) -> Type:
  &u: Game.Tile -> (P.Has(u, ts) & (Yes(on(u, i, j)) & Rides(u, r, p, ps)))

def next_tail(-t: Game.Tile, -us: +List<Game.Tile>, -ps: +List<Game.Tile>, -p: Nat, -r: Game.Rot,
    -i: Nat, -j: Nat, x: Next(us, ps, p, r, i, j)) -> Next(t <> us, ps, p, r, i, j):
  (u, w) = x
  (m, z) = w
  (u, (Inr{m}, z))

def pick_out(+t: Game.Tile, -us: +List<Game.Tile>, +i: Nat, +j: Nat, +r: Game.Rot, +p: Nat,
    +ps: +List<Game.Tile>, d: Yes(on(t, i, j)) | Yes(Bool.not(on(t, i, j))),
    out: Yes(is_out(end(run(p, ps, look(pick(on(t, i, j), t, find(us, i, j)), r, i, j))))),
    rest: Yes(is_out(end(run(p, ps, look(find(us, i, j), r, i, j))))) -> Next(us, ps, p, r, i, j)) ->
    Next(t <> us, ps, p, r, i, j):
  match d:
    case Inl{+y}:
      (t, (Inl{{==}}, (y, meet_out(t, r, i, j, p, ps,
        (%y : Yes(is_out(end(run(p, ps, look(pick(_, t, find(us, i, j)), r, i, j)))))
         out)))))
    case Inr{n}:
      next_tail(t, us, ps, p, r, i, j, rest(
        (%not_false(on(t, i, j), n) :
           Yes(is_out(end(run(p, ps, look(pick(_, t, find(us, i, j)), r, i, j)))))
         out)))

def find_out(ts: +List<Game.Tile>, +i: Nat, +j: Nat, +r: Game.Rot, +p: Nat,
    +ps: +List<Game.Tile>, out: Yes(is_out(end(run(p, ps, look(find(ts, i, j), r, i, j)))))) ->
    Next(ts, ps, p, r, i, j):
  match ts:
    case Nil{}:
      Empty.absurd(Next(Nil{}, ps, p, r, i, j), A.false_true(done(p, ps, Stuck{}, out)))
    case +t <> +us:
      pick_out(t, us, i, j, r, p, ps, P.decide(on(t, i, j)), out,
        o => find_out(us, i, j, r, p, ps, o))

def next_longer(-ts: +List<Game.Tile>, +ps: +List<Game.Tile>, +p: Nat, -r: Game.Rot, -i: Nat,
    -j: Nat, x: Next(ts, ps, p, r, i, j)) -> Next(ts, ps, 1n+p, r, i, j):
  (+u, a) = x
  (m, b) = a
  (c, d) = b
  (belt, f) = d
  (turn, out) = f
  (u, (m, (c, (belt, (turn, longer(p, ps, At{u}, out))))))

# A belt that leads out but does not point out of the box hands its items to
# a belt in front of it, which leads out too.
def ahead(n: Nat, +ps: +List<Game.Tile>, +t: Game.Tile, stay: {leaves(ps, t) == False{} : Bool},
    out: Yes(is_out(end(run(n, ps, At{t}))))) ->
    Next(ps, ps, n, rot(t), at_x(rot(t), t), at_y(rot(t), t)):
  match n:
    case 0n:
      Empty.absurd(Next(ps, ps, 0n, rot(t), at_x(rot(t), t), at_y(rot(t), t)), A.false_true(out))
    case 1n++p:
      next_longer(ps, ps, p, rot(t), at_x(rot(t), t), at_y(rot(t), t),
        find_out(ps, at_x(rot(t), t), at_y(rot(t), t), rot(t), p, ps,
          (%stay : Yes(is_out(end(run(p, ps, push(_, ps, t)))))
           out)))

# A tile of the print is the one `find` returns for each cell it covers.

def both_tail(-t: Game.Tile, -u: Game.Tile, -us: +List<Game.Tile>,
    x: P.Has(t, us) & P.Has(t, us)) -> P.Has(t, u <> us) & P.Has(t, u <> us):
  (a, b) = x
  (Inr{a}, Inr{b})

def dup(ts: +List<Game.Tile>, -t: Game.Tile, m: P.Has(t, ts)) -> P.Has(t, ts) & P.Has(t, ts):
  match ts:
    case Nil{}:
      match m:
    case u <> us:
      match m:
        case Inl{+i}:
          (Inl{i}, Inl{i})
        case Inr{n}:
          both_tail(t, u, us, dup(us, t, n))

def find_step(+u: Game.Tile, +us: +List<Game.Tile>, +i: Nat, +j: Nat, +s: Game.Tile,
    both: P.Has(s, us) & P.Has(s, us), +e: Yes(on(s, i, j)), +ap: Yes(P.apart(us, u)),
    rest: P.Has(s, us) -> {find(us, i, j) == Hit{s} : Seen}) ->
    {find(u <> us, i, j) == Hit{s} : Seen}:
  (n1, n2) = both
  %Equal.sym(Bool, on(u, i, j), False{}, P.refute(on(u, i, j), y =>
      P.not_yes(P.overlap(u, s), P.apart_at(us, u, s, ap, n1), on_overlap(u, s, i, j, y, e)))) :
    {pick(_, u, find(us, i, j)) == Hit{s} : Seen}
  rest(n2)

def find_is(ts: +List<Game.Tile>, +i: Nat, +j: Nat, +s: Game.Tile, m: P.Has(s, ts),
    +e: Yes(on(s, i, j)), +sep: Yes(P.separate(ts))) -> {find(ts, i, j) == Hit{s} : Seen}:
  match ts:
    case Nil{}:
      match m:
    case +u <> +us:
      match m:
        case Inl{+eq}:
          %Equal.sym(Game.Tile, s, u, eq) :
            {pick(on(u, i, j), u, find(us, i, j)) == Hit{_} : Seen}
          %Equal.sym(Bool, on(u, i, j), True{},
            (%eq : Yes(on(_, i, j))
             e)) :
            {pick(_, u, find(us, i, j)) == Hit{u} : Seen}
          {==}
        case Inr{n}:
          find_step(u, us, i, j, s, dup(us, s, n), e,
            P.and_l(P.apart(us, u), P.separate(us), sep),
            k => find_is(us, i, j, s, k, e, P.and_r(P.apart(us, u), P.separate(us), sep)))

def meet_smelter(s: Game.Tile, -r: Game.Rot, -i: Nat, -j: Nat, sm: Yes(is_smelter(s))) ->
    {meet(s, r, i, j) == Over{Into{i, j}} : Flow}:
  match s:
    case Game.Tile{Game.Smelter{}, x, y, q, ls}:
      {==}
    case Game.Tile{Game.Conveyor{}, x, y, q, ls}:
      Empty.absurd({meet(Game.Tile{Game.Conveyor{}, x, y, q, ls}, r, i, j) == Over{Into{i, j}} : Flow},
        A.false_true(sm))
    case Game.Tile{Game.Titanium{}, x, y, q, ls}:
      Empty.absurd({meet(Game.Tile{Game.Titanium{}, x, y, q, ls}, r, i, j) == Over{Into{i, j}} : Flow},
        A.false_true(sm))
    case Game.Tile{Game.Node{}, x, y, q, ls}:
      Empty.absurd({meet(Game.Tile{Game.Node{}, x, y, q, ls}, r, i, j) == Over{Into{i, j}} : Flow},
        A.false_true(sm))

# A belt that faces a smelter of the print does not lead out.
def eats(n: Nat, +ps: +List<Game.Tile>, +u: Game.Tile, +s: Game.Tile, m: P.Has(s, ps),
    sm: Yes(is_smelter(s)), +sep: Yes(P.separate(ps)),
    +e: Yes(on(s, at_x(rot(u), u), at_y(rot(u), u))), stay: {leaves(ps, u) == False{} : Bool},
    out: Yes(is_out(end(run(n, ps, At{u}))))) -> Empty:
  match n:
    case 0n:
      A.false_true(out)
    case 1n++p:
      A.false_true(done(p, ps, Into{at_x(rot(u), u), at_y(rot(u), u)},
        (%meet_smelter(s, rot(u), at_x(rot(u), u), at_y(rot(u), u), sm) :
           Yes(is_out(end(run(p, ps, _))))
         %find_is(ps, at_x(rot(u), u), at_y(rot(u), u), s, m, e, sep) :
           Yes(is_out(end(run(p, ps, look(_, rot(u), at_x(rot(u), u), at_y(rot(u), u))))))
         %stay : Yes(is_out(end(run(p, ps, push(_, ps, u)))))
         out)))

# A belt covers exactly the cell it stands on.

def unit(a: Nat, i: Nat, e: Yes(P.within(a, i, 1n))) -> {a == i : Nat}:
  match a i:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd({0n == 1n+q : Nat}, no_lt_zero(q, e))
    case 1n+p 0n:
      Empty.absurd({1n+p == 0n : Nat}, A.false_true(e))
    case 1n+p 1n+q:
      A.succ_cong(p, q, unit(p, q, e))

def belt_extent(t: Game.Tile, b: Yes(is_belt(t))) -> {P.extent(t) == 1n : Nat}:
  match t:
    case Game.Tile{Game.Smelter{}, x, y, r, ls}:
      Empty.absurd({2n == 1n : Nat}, A.false_true(b))
    case Game.Tile{Game.Conveyor{}, x, y, r, ls}:
      {==}
    case Game.Tile{Game.Titanium{}, x, y, r, ls}:
      {==}
    case Game.Tile{Game.Node{}, x, y, r, ls}:
      Empty.absurd({1n == 1n : Nat}, A.false_true(b))

def stands(+u: Game.Tile, +i: Nat, +j: Nat, +b: Yes(is_belt(u)), +e: Yes(on(u, i, j))) ->
    {1n+P.pos(P.X{}, u) == i : Nat} & {1n+P.pos(P.Y{}, u) == j : Nat}:
  (unit(1n+P.pos(P.X{}, u), i,
     (%belt_extent(u, b) : Yes(P.within(1n+P.pos(P.X{}, u), i, _))
      on_x(u, i, j, e))),
   unit(1n+P.pos(P.Y{}, u), j,
     (%belt_extent(u, b) : Yes(P.within(1n+P.pos(P.Y{}, u), j, _))
      on_y(u, i, j, e))))

# Where the cells around a belt lie, turn by turn

# A smelter behind a belt covers a cell diagonally behind it.
def slot_back(r: Game.Rot, +s: Game.Tile, +x: Nat, +y: Nat, +sm: Yes(is_smelter(s)),
    +e: Yes(covers(s, near_xy(back(r), x, y)))) -> Yes(Nat.is_le(1n, hits(slots_xy(r, x, y), s))):
  match r:
    case Game.East{}:
      either(s, Cell{x, 2n+y}, Cell{x, y}, lean_y(s, x, y, sm, e))
    case Game.North{}:
      either_r(s, Cell{x, y}, Cell{2n+x, y}, lean_x(s, x, y, sm, e))
    case Game.West{}:
      either_r(s, Cell{2n+x, y}, Cell{2n+x, 2n+y}, lean_y(s, 2n+x, y, sm, e))
    case Game.South{}:
      either(s, Cell{2n+x, 2n+y}, Cell{x, 2n+y}, lean_x(s, x, 2n+y, sm, e))

def front_first(+s: Game.Tile, -f: Cell, +a: Cell, +b: Cell,
    d: Yes(covers(s, f)) | Yes(covers(s, a))) ->
    Yes(covers(s, f)) | Yes(Nat.is_le(1n, hits([a, b], s))):
  match d:
    case Inl{e}:
      Inl{e}
    case Inr{e}:
      Inr{first(s, a, b, e)}

def front_second(+s: Game.Tile, -f: Cell, +a: Cell, +b: Cell,
    d: Yes(covers(s, f)) | Yes(covers(s, b))) ->
    Yes(covers(s, f)) | Yes(Nat.is_le(1n, hits([a, b], s))):
  match d:
    case Inl{e}:
      Inl{e}
    case Inr{e}:
      Inr{second(s, a, b, e)}

def first_front(+s: Game.Tile, -f: Cell, +a: Cell, +b: Cell,
    d: Yes(covers(s, a)) | Yes(covers(s, f))) ->
    Yes(covers(s, f)) | Yes(Nat.is_le(1n, hits([a, b], s))):
  match d:
    case Inl{e}:
      Inr{first(s, a, b, e)}
    case Inr{e}:
      Inl{e}

def second_front(+s: Game.Tile, -f: Cell, +a: Cell, +b: Cell,
    d: Yes(covers(s, b)) | Yes(covers(s, f))) ->
    Yes(covers(s, f)) | Yes(Nat.is_le(1n, hits([a, b], s))):
  match d:
    case Inl{e}:
      Inr{second(s, a, b, e)}
    case Inr{e}:
      Inl{e}

# A smelter beside a belt covers the cell diagonally in front of the belt on
# that side, or a cell diagonally behind it.
def slot_side(r: Game.Rot, lefts: Bool, +s: Game.Tile, +x: Nat, +y: Nat, +sm: Yes(is_smelter(s)),
    +e: Yes(covers(s, near_xy(side(r, lefts), x, y)))) ->
    Yes(covers(s, diag_xy(r, side(r, lefts), x, y))) |
      Yes(Nat.is_le(1n, hits(slots_xy(r, x, y), s))):
  match r lefts:
    case Game.East{} True{}:
      front_first(s, Cell{2n+x, 2n+y}, Cell{x, 2n+y}, Cell{x, y}, lean_x(s, x, 2n+y, sm, e))
    case Game.East{} False{}:
      front_second(s, Cell{2n+x, y}, Cell{x, 2n+y}, Cell{x, y}, lean_x(s, x, y, sm, e))
    case Game.North{} True{}:
      front_first(s, Cell{x, 2n+y}, Cell{x, y}, Cell{2n+x, y}, lean_y(s, x, y, sm, e))
    case Game.North{} False{}:
      front_second(s, Cell{2n+x, 2n+y}, Cell{x, y}, Cell{2n+x, y}, lean_y(s, 2n+x, y, sm, e))
    case Game.West{} True{}:
      first_front(s, Cell{x, y}, Cell{2n+x, y}, Cell{2n+x, 2n+y}, lean_x(s, x, y, sm, e))
    case Game.West{} False{}:
      second_front(s, Cell{x, 2n+y}, Cell{2n+x, y}, Cell{2n+x, 2n+y}, lean_x(s, x, 2n+y, sm, e))
    case Game.South{} True{}:
      first_front(s, Cell{2n+x, y}, Cell{2n+x, 2n+y}, Cell{x, 2n+y}, lean_y(s, 2n+x, y, sm, e))
    case Game.South{} False{}:
      second_front(s, Cell{x, y}, Cell{2n+x, 2n+y}, Cell{x, 2n+y}, lean_y(s, x, y, sm, e))

# A smelter of the print covers no cell in front of a belt that points out
# of the box.
def no_exit_near(r: Game.Rot, +ps: +List<Game.Tile>, +s: Game.Tile, m: P.Has(s, ps),
    +t: Game.Tile, e: Yes(covers(s, near_xy(r, P.pos(P.X{}, t), P.pos(P.Y{}, t)))),
    ex: Yes(exits(r, ps, t))) -> Empty:
  match r:
    case Game.East{}:
      exit_hi(P.X{}, ps, s, m, P.pos(P.X{}, t), on_x(s, 2n+P.pos(P.X{}, t), 1n+P.pos(P.Y{}, t), e), ex)
    case Game.North{}:
      exit_hi(P.Y{}, ps, s, m, P.pos(P.Y{}, t), on_y(s, 1n+P.pos(P.X{}, t), 2n+P.pos(P.Y{}, t), e), ex)
    case Game.West{}:
      exit_lo(P.X{}, ps, s, m, P.pos(P.X{}, t), on_x(s, P.pos(P.X{}, t), 1n+P.pos(P.Y{}, t), e), ex)
    case Game.South{}:
      exit_lo(P.Y{}, ps, s, m, P.pos(P.Y{}, t), on_y(s, 1n+P.pos(P.X{}, t), P.pos(P.Y{}, t), e), ex)

def no_exit_diag(r: Game.Rot, lefts: Bool, +ps: +List<Game.Tile>, +s: Game.Tile,
    m: P.Has(s, ps), +t: Game.Tile,
    e: Yes(covers(s, diag_xy(r, side(r, lefts), P.pos(P.X{}, t), P.pos(P.Y{}, t)))),
    ex: Yes(exits(r, ps, t))) -> Empty:
  match r lefts:
    case Game.East{} True{}:
      exit_hi(P.X{}, ps, s, m, P.pos(P.X{}, t), on_x(s, 2n+P.pos(P.X{}, t), 2n+P.pos(P.Y{}, t), e), ex)
    case Game.East{} False{}:
      exit_hi(P.X{}, ps, s, m, P.pos(P.X{}, t), on_x(s, 2n+P.pos(P.X{}, t), P.pos(P.Y{}, t), e), ex)
    case Game.North{} True{}:
      exit_hi(P.Y{}, ps, s, m, P.pos(P.Y{}, t), on_y(s, P.pos(P.X{}, t), 2n+P.pos(P.Y{}, t), e), ex)
    case Game.North{} False{}:
      exit_hi(P.Y{}, ps, s, m, P.pos(P.Y{}, t), on_y(s, 2n+P.pos(P.X{}, t), 2n+P.pos(P.Y{}, t), e), ex)
    case Game.West{} True{}:
      exit_lo(P.X{}, ps, s, m, P.pos(P.X{}, t), on_x(s, P.pos(P.X{}, t), P.pos(P.Y{}, t), e), ex)
    case Game.West{} False{}:
      exit_lo(P.X{}, ps, s, m, P.pos(P.X{}, t), on_x(s, P.pos(P.X{}, t), 2n+P.pos(P.Y{}, t), e), ex)
    case Game.South{} True{}:
      exit_lo(P.Y{}, ps, s, m, P.pos(P.Y{}, t), on_y(s, 2n+P.pos(P.X{}, t), P.pos(P.Y{}, t), e), ex)
    case Game.South{} False{}:
      exit_lo(P.Y{}, ps, s, m, P.pos(P.Y{}, t), on_y(s, P.pos(P.X{}, t), P.pos(P.Y{}, t), e), ex)

# The belt t at (tx, ty), turned r, pushes into the belt u at (ux, uy). Both
# are written from one base point, so that neither needs a subtraction.
def tx(r: Game.Rot, b: Nat) -> Nat:
  match r:
    case Game.East{}:
      b
    case Game.North{}:
      b
    case Game.West{}:
      1n+b
    case Game.South{}:
      b

def ty(r: Game.Rot, b: Nat) -> Nat:
  match r:
    case Game.East{}:
      b
    case Game.North{}:
      b
    case Game.West{}:
      b
    case Game.South{}:
      1n+b

def ux(r: Game.Rot, b: Nat) -> Nat:
  match r:
    case Game.East{}:
      1n+b
    case Game.North{}:
      b
    case Game.West{}:
      b
    case Game.South{}:
      b

def uy(r: Game.Rot, b: Nat) -> Nat:
  match r:
    case Game.East{}:
      b
    case Game.North{}:
      1n+b
    case Game.West{}:
      b
    case Game.South{}:
      b

# What a smelter s beside t and diagonally in front of it means for the next
# belt, turned q at (x, y): it points back at t, or it faces s, or s covers a
# cell diagonally behind it.
def Turn(-q: Game.Rot, -r: Game.Rot, -s: Game.Tile, -x: Nat, -y: Nat) -> Type:
  Yes(opposed(q, r)) | (Yes(covers(s, near_xy(q, x, y))) |
    Yes(Nat.is_le(1n, hits(slots_xy(q, x, y), s))))

def turn_b(r: Game.Rot, lefts: Bool, q: Game.Rot, +s: Game.Tile, +x: Nat, +y: Nat,
    h1: Yes(covers(s, near_xy(side(r, lefts), tx(r, x), ty(r, y)))),
    h2: Yes(covers(s, diag_xy(r, side(r, lefts), tx(r, x), ty(r, y))))) ->
    Turn(q, r, s, ux(r, x), uy(r, y)):
  match r lefts q:
    case Game.East{} True{} Game.East{}:
      Inr{Inr{first(s, Cell{1n+x, 2n+y}, Cell{1n+x, y}, h1)}}
    case Game.East{} True{} Game.North{}:
      Inr{Inl{h2}}
    case Game.East{} True{} Game.West{}:
      Inl{{==}}
    case Game.East{} True{} Game.South{}:
      Inr{Inr{second(s, Cell{3n+x, 2n+y}, Cell{1n+x, 2n+y}, h1)}}
    case Game.East{} False{} Game.East{}:
      Inr{Inr{second(s, Cell{1n+x, 2n+y}, Cell{1n+x, y}, h1)}}
    case Game.East{} False{} Game.North{}:
      Inr{Inr{first(s, Cell{1n+x, y}, Cell{3n+x, y}, h1)}}
    case Game.East{} False{} Game.West{}:
      Inl{{==}}
    case Game.East{} False{} Game.South{}:
      Inr{Inl{h2}}
    case Game.North{} True{} Game.East{}:
      Inr{Inr{second(s, Cell{x, 3n+y}, Cell{x, 1n+y}, h1)}}
    case Game.North{} True{} Game.North{}:
      Inr{Inr{first(s, Cell{x, 1n+y}, Cell{2n+x, 1n+y}, h1)}}
    case Game.North{} True{} Game.West{}:
      Inr{Inl{h2}}
    case Game.North{} True{} Game.South{}:
      Inl{{==}}
    case Game.North{} False{} Game.East{}:
      Inr{Inl{h2}}
    case Game.North{} False{} Game.North{}:
      Inr{Inr{second(s, Cell{x, 1n+y}, Cell{2n+x, 1n+y}, h1)}}
    case Game.North{} False{} Game.West{}:
      Inr{Inr{first(s, Cell{2n+x, 1n+y}, Cell{2n+x, 3n+y}, h1)}}
    case Game.North{} False{} Game.South{}:
      Inl{{==}}
    case Game.West{} True{} Game.East{}:
      Inl{{==}}
    case Game.West{} True{} Game.North{}:
      Inr{Inr{second(s, Cell{x, y}, Cell{2n+x, y}, h1)}}
    case Game.West{} True{} Game.West{}:
      Inr{Inr{first(s, Cell{2n+x, y}, Cell{2n+x, 2n+y}, h1)}}
    case Game.West{} True{} Game.South{}:
      Inr{Inl{h2}}
    case Game.West{} False{} Game.East{}:
      Inl{{==}}
    case Game.West{} False{} Game.North{}:
      Inr{Inl{h2}}
    case Game.West{} False{} Game.West{}:
      Inr{Inr{second(s, Cell{2n+x, y}, Cell{2n+x, 2n+y}, h1)}}
    case Game.West{} False{} Game.South{}:
      Inr{Inr{first(s, Cell{2n+x, 2n+y}, Cell{x, 2n+y}, h1)}}
    case Game.South{} True{} Game.East{}:
      Inr{Inl{h2}}
    case Game.South{} True{} Game.North{}:
      Inl{{==}}
    case Game.South{} True{} Game.West{}:
      Inr{Inr{second(s, Cell{2n+x, y}, Cell{2n+x, 2n+y}, h1)}}
    case Game.South{} True{} Game.South{}:
      Inr{Inr{first(s, Cell{2n+x, 2n+y}, Cell{x, 2n+y}, h1)}}
    case Game.South{} False{} Game.East{}:
      Inr{Inr{first(s, Cell{x, 2n+y}, Cell{x, y}, h1)}}
    case Game.South{} False{} Game.North{}:
      Inl{{==}}
    case Game.South{} False{} Game.West{}:
      Inr{Inl{h2}}
    case Game.South{} False{} Game.South{}:
      Inr{Inr{second(s, Cell{2n+x, 2n+y}, Cell{x, 2n+y}, h1)}}

# The same with t at (x, y) and u at (a, b), where u stands on the cell t
# faces.
def turn(r: Game.Rot, +lefts: Bool, +q: Game.Rot, +s: Game.Tile, +x: Nat, +y: Nat, +a: Nat,
    +b: Nat, +ex: {1n+a == Nat.add(dx(r), x) : Nat}, +ey: {1n+b == Nat.add(dy(r), y) : Nat},
    h1: Yes(covers(s, near_xy(side(r, lefts), x, y))),
    h2: Yes(covers(s, diag_xy(r, side(r, lefts), x, y)))) -> Turn(q, r, s, a, b):
  match r:
    case Game.East{}:
      %Equal.sym(Nat, a, 1n+x, A.succ_inj(a, 1n+x, ex)) : Turn(q, Game.East{}, s, _, b)
      %Equal.sym(Nat, b, y, A.succ_inj(b, y, ey)) : Turn(q, Game.East{}, s, 1n+x, _)
      turn_b(Game.East{}, lefts, q, s, x, y, h1, h2)
    case Game.North{}:
      %Equal.sym(Nat, a, x, A.succ_inj(a, x, ex)) : Turn(q, Game.North{}, s, _, b)
      %Equal.sym(Nat, b, 1n+y, A.succ_inj(b, 1n+y, ey)) : Turn(q, Game.North{}, s, x, _)
      turn_b(Game.North{}, lefts, q, s, x, y, h1, h2)
    case Game.West{}:
      %Equal.sym(Nat, b, y, A.succ_inj(b, y, ey)) : Turn(q, Game.West{}, s, a, _)
      turn_b(Game.West{}, lefts, q, s, a, y,
        (%Equal.sym(Nat, 1n+a, x, ex) :
           Yes(covers(s, near_xy(side(Game.West{}, lefts), _, y)))
         h1),
        (%Equal.sym(Nat, 1n+a, x, ex) :
           Yes(covers(s, diag_xy(Game.West{}, side(Game.West{}, lefts), _, y)))
         h2))
    case Game.South{}:
      %Equal.sym(Nat, a, x, A.succ_inj(a, x, ex)) : Turn(q, Game.South{}, s, _, b)
      turn_b(Game.South{}, lefts, q, s, x, b,
        (%Equal.sym(Nat, 1n+b, y, ey) :
           Yes(covers(s, near_xy(side(Game.South{}, lefts), x, _)))
         h1),
        (%Equal.sym(Nat, 1n+b, y, ey) :
           Yes(covers(s, diag_xy(Game.South{}, side(Game.South{}, lefts), x, _)))
         h2))

# From a tap to a slot

# A belt of the print that leads out, with the smelter m on a cell diagonally
# behind it.
def Slotted(-ps: +List<Game.Tile>, -m: Game.Tile) -> Type:
  &u: Game.Tile -> (P.Has(u, ps) & (Yes(Bool.and(is_belt(u), is_out(sink(ps, u)))) &
    Yes(Nat.is_le(1n, hits(slots(rot(u), u), m)))))

# The next belt cannot face the smelter: it would point out of the box
# through it, or feed it.
def faced(+ps: +List<Game.Tile>, +m: Game.Tile, hm: P.Has(m, ps), sm: Yes(is_smelter(m)),
    +sep: Yes(P.separate(ps)), +u: Game.Tile,
    +face: Yes(covers(m, near_xy(rot(u), P.pos(P.X{}, u), P.pos(P.Y{}, u)))),
    out: Yes(is_out(sink(ps, u))),
    d: Yes(leaves(ps, u)) | Yes(Bool.not(leaves(ps, u)))) -> Empty:
  match d:
    case Inl{ex}:
      no_exit_near(rot(u), ps, m, hm, u, face, ex)
    case Inr{st}:
      eats(List.length(&2, Game.Tile, ps), ps, u, m, hm, sm, sep, face,
        not_false(leaves(ps, u), st), out)

def settle_turn(+ps: +List<Game.Tile>, +m: Game.Tile, hm: P.Has(m, ps), sm: Yes(is_smelter(m)),
    +sep: Yes(P.separate(ps)), +u: Game.Tile, hu: P.Has(u, ps), +bu: Yes(is_belt(u)),
    +r: Game.Rot, nop: Yes(Bool.not(opposed(rot(u), r))), +ou: Yes(is_out(sink(ps, u))),
    tr: Turn(rot(u), r, m, P.pos(P.X{}, u), P.pos(P.Y{}, u))) -> Slotted(ps, m):
  match tr:
    case Inl{op}:
      Empty.absurd(Slotted(ps, m), P.not_yes(opposed(rot(u), r), nop, op))
    case Inr{x}:
      match x:
        case Inl{face}:
          Empty.absurd(Slotted(ps, m),
            faced(ps, m, hm, sm, sep, u, face, ou, P.decide(leaves(ps, u))))
        case Inr{w}:
          (u, (hu, (P.and_i(is_belt(u), is_out(sink(ps, u)), bu, ou), w)))

def onward_at(+lefts: Bool, +ps: +List<Game.Tile>, +m: Game.Tile, hm: P.Has(m, ps),
    sm: Yes(is_smelter(m)), +sep: Yes(P.separate(ps)), +t: Game.Tile,
    h1: Yes(covers(m, near_xy(side(rot(t), lefts), P.pos(P.X{}, t), P.pos(P.Y{}, t)))),
    h2: Yes(covers(m, diag_xy(rot(t), side(rot(t), lefts), P.pos(P.X{}, t), P.pos(P.Y{}, t)))),
    +u: Game.Tile, hu: P.Has(u, ps), +bu: Yes(is_belt(u)),
    nop: Yes(Bool.not(opposed(rot(u), rot(t)))), +ou: Yes(is_out(sink(ps, u))),
    st: {1n+P.pos(P.X{}, u) == at_x(rot(t), t) : Nat} &
      {1n+P.pos(P.Y{}, u) == at_y(rot(t), t) : Nat}) -> Slotted(ps, m):
  (ex, ey) = st
  settle_turn(ps, m, hm, sm, sep, u, hu, bu, rot(t), nop, ou,
    turn(rot(t), lefts, rot(u), m, P.pos(P.X{}, t), P.pos(P.Y{}, t), P.pos(P.X{}, u),
      P.pos(P.Y{}, u), ex, ey, h1, h2))

def onward(+lefts: Bool, +ps: +List<Game.Tile>, +m: Game.Tile, hm: P.Has(m, ps),
    sm: Yes(is_smelter(m)), +sep: Yes(P.separate(ps)), +t: Game.Tile,
    h1: Yes(covers(m, near_xy(side(rot(t), lefts), P.pos(P.X{}, t), P.pos(P.Y{}, t)))),
    h2: Yes(covers(m, diag_xy(rot(t), side(rot(t), lefts), P.pos(P.X{}, t), P.pos(P.Y{}, t)))),
    nx: Next(ps, ps, List.length(&2, Game.Tile, ps), rot(t), at_x(rot(t), t), at_y(rot(t), t))) ->
    Slotted(ps, m):
  (+u, a) = nx
  (hu, b) = a
  (+c, d) = b
  (+bu, f) = d
  (nop, ou) = f
  onward_at(lefts, ps, m, hm, sm, sep, t, h1, h2, u, hu, bu, nop, ou,
    stands(u, at_x(rot(t), t), at_y(rot(t), t), bu, c))

# The smelter covers the cell beside t and the cell diagonally in front of
# it: t does not point out of the box, and the next belt has the smelter
# diagonally behind it.
def forward(+lefts: Bool, +ps: +List<Game.Tile>, +m: Game.Tile, hm: P.Has(m, ps),
    sm: Yes(is_smelter(m)), +sep: Yes(P.separate(ps)), +t: Game.Tile,
    out: Yes(is_out(sink(ps, t))),
    h1: Yes(covers(m, near_xy(side(rot(t), lefts), P.pos(P.X{}, t), P.pos(P.Y{}, t)))),
    h2: Yes(covers(m, diag_xy(rot(t), side(rot(t), lefts), P.pos(P.X{}, t), P.pos(P.Y{}, t)))),
    d: Yes(leaves(ps, t)) | Yes(Bool.not(leaves(ps, t)))) -> Slotted(ps, m):
  match d:
    case Inl{ex}:
      Empty.absurd(Slotted(ps, m), no_exit_diag(rot(t), lefts, ps, m, hm, t, h2, ex))
    case Inr{st}:
      onward(lefts, ps, m, hm, sm, sep, t, h1, h2,
        ahead(List.length(&2, Game.Tile, ps), ps, t, not_false(leaves(ps, t), st), out))

def beside_go(+lefts: Bool, +ps: +List<Game.Tile>, +m: Game.Tile, hm: P.Has(m, ps),
    sm: Yes(is_smelter(m)), +sep: Yes(P.separate(ps)), +t: Game.Tile, ht: P.Has(t, ps),
    belt: Yes(is_belt(t)), +out: Yes(is_out(sink(ps, t))),
    h1: Yes(covers(m, near_xy(side(rot(t), lefts), P.pos(P.X{}, t), P.pos(P.Y{}, t)))),
    d: Yes(covers(m, diag_xy(rot(t), side(rot(t), lefts), P.pos(P.X{}, t), P.pos(P.Y{}, t)))) |
      Yes(Nat.is_le(1n, hits(slots_xy(rot(t), P.pos(P.X{}, t), P.pos(P.Y{}, t)), m)))) ->
    Slotted(ps, m):
  match d:
    case Inl{h2}:
      forward(lefts, ps, m, hm, sm, sep, t, out, h1, h2, P.decide(leaves(ps, t)))
    case Inr{w}:
      (t, (ht, (P.and_i(is_belt(t), is_out(sink(ps, t)), belt, out), w)))

# A smelter of the print behind or beside a belt of the print that leads out
# covers a cell diagonally behind a belt of the print that leads out.
def core(+ps: +List<Game.Tile>, +m: Game.Tile, hm: P.Has(m, ps), +sm: Yes(is_smelter(m)),
    +sep: Yes(P.separate(ps)), +t: Game.Tile, ht: P.Has(t, ps), belt: Yes(is_belt(t)),
    +out: Yes(is_out(sink(ps, t))),
    d: Yes(covers(m, near_xy(back(rot(t)), P.pos(P.X{}, t), P.pos(P.Y{}, t)))) |
      (Yes(covers(m, near_xy(left(rot(t)), P.pos(P.X{}, t), P.pos(P.Y{}, t)))) |
        Yes(covers(m, near_xy(right(rot(t)), P.pos(P.X{}, t), P.pos(P.Y{}, t)))))) ->
    Slotted(ps, m):
  match d:
    case Inl{+e}:
      (t, (ht, (P.and_i(is_belt(t), is_out(sink(ps, t)), belt, out),
        slot_back(rot(t), m, P.pos(P.X{}, t), P.pos(P.Y{}, t), sm, e))))
    case Inr{x}:
      match x:
        case Inl{+e}:
          beside_go(True{}, ps, m, hm, sm, sep, t, ht, belt, out, e,
            slot_side(rot(t), True{}, m, P.pos(P.X{}, t), P.pos(P.Y{}, t), sm, e))
        case Inr{+e}:
          beside_go(False{}, ps, m, hm, sm, sep, t, ht, belt, out, e,
            slot_side(rot(t), False{}, m, P.pos(P.X{}, t), P.pos(P.Y{}, t), sm, e))

# A running smelter s and the smelter m of the print that stands where s
# stands cover the same cells.

def same_x(+s: Game.Tile, +m: Game.Tile, sa: Yes(same(s, m))) ->
    {P.pos(P.X{}, s) == P.pos(P.X{}, m) : Nat}:
  A.eq_of_is_eq(P.pos(P.X{}, s), P.pos(P.X{}, m),
    P.and_l(Nat.is_eq(P.pos(P.X{}, s), P.pos(P.X{}, m)),
      Nat.is_eq(P.pos(P.Y{}, s), P.pos(P.Y{}, m)),
      P.and_r(is_smelter(s),
        Bool.and(Nat.is_eq(P.pos(P.X{}, s), P.pos(P.X{}, m)),
          Nat.is_eq(P.pos(P.Y{}, s), P.pos(P.Y{}, m))), sa)))

def same_y(+s: Game.Tile, +m: Game.Tile, sa: Yes(same(s, m))) ->
    {P.pos(P.Y{}, s) == P.pos(P.Y{}, m) : Nat}:
  A.eq_of_is_eq(P.pos(P.Y{}, s), P.pos(P.Y{}, m),
    P.and_r(Nat.is_eq(P.pos(P.X{}, s), P.pos(P.X{}, m)),
      Nat.is_eq(P.pos(P.Y{}, s), P.pos(P.Y{}, m)),
      P.and_r(is_smelter(s),
        Bool.and(Nat.is_eq(P.pos(P.X{}, s), P.pos(P.X{}, m)),
          Nat.is_eq(P.pos(P.Y{}, s), P.pos(P.Y{}, m))), sa)))

def same_extent(+s: Game.Tile, +m: Game.Tile, sa: Yes(same(s, m)), sm: Yes(is_smelter(m))) ->
    {P.extent(s) == P.extent(m) : Nat}:
  Equal.trans(Nat, P.extent(s), 2n, P.extent(m),
    smelter_extent(s, P.and_l(is_smelter(s),
      Bool.and(Nat.is_eq(P.pos(P.X{}, s), P.pos(P.X{}, m)),
        Nat.is_eq(P.pos(P.Y{}, s), P.pos(P.Y{}, m))), sa)),
    Equal.sym(Nat, P.extent(m), 2n, smelter_extent(m, sm)))

def on_same(+s: Game.Tile, +m: Game.Tile, +i: Nat, +j: Nat, +sa: Yes(same(s, m)),
    +sm: Yes(is_smelter(m))) -> {on(s, i, j) == on(m, i, j) : Bool}:
  %Equal.sym(Nat, P.pos(P.X{}, s), P.pos(P.X{}, m), same_x(s, m, sa)) :
    {box(_, P.pos(P.Y{}, s), P.extent(s), i, j) == on(m, i, j) : Bool}
  %Equal.sym(Nat, P.pos(P.Y{}, s), P.pos(P.Y{}, m), same_y(s, m, sa)) :
    {box(P.pos(P.X{}, m), _, P.extent(s), i, j) == on(m, i, j) : Bool}
  %Equal.sym(Nat, P.extent(s), P.extent(m), same_extent(s, m, sa, sm)) :
    {box(P.pos(P.X{}, m), P.pos(P.Y{}, m), _, i, j) == on(m, i, j) : Bool}
  {==}

def hits_same(cs: +List<Cell>, +s: Game.Tile, +m: Game.Tile, +sa: Yes(same(s, m)),
    +sm: Yes(is_smelter(m))) -> {hits(cs, s) == hits(cs, m) : Nat}:
  match cs:
    case Nil{}:
      {==}
    case Cell{+i, +j} <> +r:
      %Equal.sym(Nat, hits(r, s), hits(r, m), hits_same(r, s, m, sa, sm)) :
        {Nat.add(bit(on(s, i, j)), _) == Nat.add(bit(on(m, i, j)), hits(r, m)) : Nat}
      %Equal.sym(Bool, on(s, i, j), on(m, i, j), on_same(s, m, i, j, sa, sm)) :
        {Nat.add(bit(_), hits(r, m)) == Nat.add(bit(on(m, i, j)), hits(r, m)) : Nat}
      {==}

# A count of at least one names a tile, and a tile gives a count.

def Witness(-ts: +List<Game.Tile>, -k: Count, -ps: +List<Game.Tile>, -s: Game.Tile) -> Type:
  &t: Game.Tile -> (P.Has(t, ts) & Yes(Nat.is_le(1n, weight(k, ps, s, t))))

def witness_tail(-t: Game.Tile, -us: +List<Game.Tile>, -k: Count, -ps: +List<Game.Tile>,
    -s: Game.Tile, x: Witness(us, k, ps, s)) -> Witness(t <> us, k, ps, s):
  (u, p) = x
  (m, w) = p
  (u, (Inr{m}, w))

def witness_step(+t: Game.Tile, -us: +List<Game.Tile>, -k: Count, -ps: +List<Game.Tile>,
    -s: Game.Tile,
    d: Yes(Nat.is_le(1n, weight(k, ps, s, t))) | Yes(Nat.is_le(1n, across(us, k, ps, s))),
    rest: Yes(Nat.is_le(1n, across(us, k, ps, s))) -> Witness(us, k, ps, s)) ->
    Witness(t <> us, k, ps, s):
  match d:
    case Inl{x}:
      (t, (Inl{{==}}, x))
    case Inr{y}:
      witness_tail(t, us, k, ps, s, rest(y))

def witness(ts: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +s: Game.Tile,
    e: Yes(Nat.is_le(1n, across(ts, k, ps, s)))) -> Witness(ts, k, ps, s):
  match ts:
    case Nil{}:
      Empty.absurd(Witness(Nil{}, k, ps, s), A.false_true(e))
    case +t <> +us:
      witness_step(t, us, k, ps, s,
        split_pos(weight(k, ps, s, t), across(us, k, ps, s), e),
        x => witness(us, k, ps, s, x))

def counted(ts: +List<Game.Tile>, +k: Count, +ps: +List<Game.Tile>, +s: Game.Tile,
    -t: Game.Tile, m: P.Has(t, ts), e: Yes(Nat.is_le(1n, weight(k, ps, s, t)))) ->
    Yes(Nat.is_le(1n, across(ts, k, ps, s))):
  match ts:
    case Nil{}:
      match m:
    case +u <> +us:
      match m:
        case Inl{i}:
          A.le_trans(1n, weight(k, ps, s, u),
            Nat.add(weight(k, ps, s, u), across(us, k, ps, s)),
            (%i : Yes(Nat.is_le(1n, weight(k, ps, s, _)))
             e),
            A.le_add_r(weight(k, ps, s, u), across(us, k, ps, s)))
        case Inr{n}:
          A.le_trans(1n, across(us, k, ps, s),
            Nat.add(weight(k, ps, s, u), across(us, k, ps, s)),
            counted(us, k, ps, s, t, n, e),
            A.le_add_l(weight(k, ps, s, u), across(us, k, ps, s)))

def slot_done(+ps: +List<Game.Tile>, +s: Game.Tile, +m: Game.Tile, +sa: Yes(same(s, m)),
    +sm: Yes(is_smelter(m)), sl: Slotted(ps, m)) ->
    Yes(Nat.is_le(1n, across(ps, Slot{}, ps, s))):
  (+u, a) = sl
  (hu, b) = a
  (bo, w) = b
  counted(ps, Slot{}, ps, s, u, hu,
    gate_i(Bool.and(is_belt(u), is_out(sink(ps, u))), share(Slot{}, ps, s, u), bo,
      (%Equal.sym(Nat, hits(slots(rot(u), u), s), hits(slots(rot(u), u), m),
          hits_same(slots(rot(u), u), s, m, sa, sm)) :
         Yes(Nat.is_le(1n, _))
       w)))

def slot_last(+ps: +List<Game.Tile>, +s: Game.Tile, +sep: Yes(P.separate(ps)), +m: Game.Tile,
    hm: P.Has(m, ps), +t: Game.Tile, ht: P.Has(t, ps), +sm: Yes(is_smelter(m)),
    +bo: Yes(Bool.and(is_belt(t), is_out(sink(ps, t)))),
    gt: Yes(Nat.is_le(1n, share(Tap{}, ps, s, t))),
    twin: Yes(same(s, m)) & Yes(Nat.is_le(1n, hits([spot(m)], s)))) ->
    Yes(Nat.is_le(1n, across(ps, Slot{}, ps, s))):
  (+sa, rest) = twin
  slot_done(ps, s, m, sa, sm,
    core(ps, m, hm, sm, sep, t, ht,
      P.and_l(is_belt(t), is_out(sink(ps, t)), bo),
      P.and_r(is_belt(t), is_out(sink(ps, t)), bo),
      three(covers(m, near_xy(back(rot(t)), P.pos(P.X{}, t), P.pos(P.Y{}, t))),
        covers(m, near_xy(left(rot(t)), P.pos(P.X{}, t), P.pos(P.Y{}, t))),
        covers(m, near_xy(right(rot(t)), P.pos(P.X{}, t), P.pos(P.Y{}, t))),
        (%hits_same(taps(rot(t), t), s, m, sa, sm) : Yes(Nat.is_le(1n, _))
         gt))))

def slot_mid(+ps: +List<Game.Tile>, +s: Game.Tile, +sep: Yes(P.separate(ps)), +m: Game.Tile,
    hm: P.Has(m, ps), +t: Game.Tile, ht: P.Has(t, ps),
    pm: Yes(is_smelter(m)) & Yes(Nat.is_le(1n, share(Here{}, ps, s, m))),
    pt: Yes(Bool.and(is_belt(t), is_out(sink(ps, t)))) &
      Yes(Nat.is_le(1n, share(Tap{}, ps, s, t)))) ->
    Yes(Nat.is_le(1n, across(ps, Slot{}, ps, s))):
  (+sm, gm) = pm
  (+bo, gt) = pt
  slot_last(ps, s, sep, m, hm, t, ht, sm, bo, gt,
    gate_pos(same(s, m), hits([spot(m)], s), gm))

def slot_two(+ps: +List<Game.Tile>, +s: Game.Tile, +sep: Yes(P.separate(ps)),
    wm: Witness(ps, Here{}, ps, s), wt: Witness(ps, Tap{}, ps, s)) ->
    Yes(Nat.is_le(1n, across(ps, Slot{}, ps, s))):
  (+m, a) = wm
  (hm, gm) = a
  (+t, b) = wt
  (ht, gt) = b
  slot_mid(ps, s, sep, m, hm, t, ht,
    gate_pos(is_smelter(m), share(Here{}, ps, s, m), gm),
    gate_pos(Bool.and(is_belt(t), is_out(sink(ps, t))), share(Tap{}, ps, s, t), gt))

# A running smelter that stands in the print and can hand silicon to a belt
# that leads out covers a cell diagonally behind a belt that leads out.
def slot_one(+ps: +List<Game.Tile>, +s: Game.Tile, +sep: Yes(P.separate(ps)),
    placed: Yes(Nat.is_le(1n, across(ps, Here{}, ps, s))),
    tapped: Yes(Nat.is_le(1n, across(ps, Tap{}, ps, s)))) ->
    Yes(Nat.is_le(1n, across(ps, Slot{}, ps, s))):
  slot_two(ps, s, sep, witness(ps, Here{}, ps, s, placed), witness(ps, Tap{}, ps, s, tapped))

def slotted(ss: +List<Game.Tile>, +ps: +List<Game.Tile>, +sep: Yes(P.separate(ps)),
    +placed: Yes(enough(ss, Here{}, ps, 1n, ps)),
    +tapped: Yes(enough(ss, Tap{}, ps, 1n, ps))) -> Yes(enough(ss, Slot{}, ps, 1n, ps)):
  match ss:
    case Nil{}:
      {==}
    case +s <> +rest:
      P.and_i(Nat.is_le(1n, across(ps, Slot{}, ps, s)), enough(rest, Slot{}, ps, 1n, ps),
        slot_one(ps, s, sep,
          P.and_l(Nat.is_le(1n, across(ps, Here{}, ps, s)), enough(rest, Here{}, ps, 1n, ps),
            placed),
          P.and_l(Nat.is_le(1n, across(ps, Tap{}, ps, s)), enough(rest, Tap{}, ps, 1n, ps),
            tapped)),
        slotted(rest, ps, sep,
          P.and_r(Nat.is_le(1n, across(ps, Here{}, ps, s)), enough(rest, Here{}, ps, 1n, ps),
            placed),
          P.and_r(Nat.is_le(1n, across(ps, Tap{}, ps, s)), enough(rest, Tap{}, ps, 1n, ps),
            tapped)))

# The floor for prints of smelters, plain and titanium conveyors and nodes
# only (the old block list). With routers, unloaders, bridges and the like,
# `fed` and `tapped` are no longer facts; `floor_shared` below is the bound
# for those prints.
# ps is the print and runs are its running smelters.
#   apart:    no two tiles of the print overlap.
#   distinct: no two running smelters overlap.
#   placed:   each running smelter stands in the print.
#   fed:      each running smelter is where the items of two belts end (one
#             for coal, one for sand).
#   tapped:   each running smelter is behind or beside a belt whose items
#             leave the box (its silicon gets out).
#   lit:      each running smelter touches a node or is listed by one.
#   limited:  no node lists more than 10 links.
#   grid:     some node has a link slot left for the grid.
# Then the tight box holds 4 k + 2 k + ceil(k / 2) + ceil((k + 1) / 14) tiles
# or more.
def floor(+ps: +List<Game.Tile>, +runs: +List<Game.Tile>, +apart: Yes(P.separate(ps)),
    +distinct: Yes(P.separate(runs)),
    +placed: Yes(enough(runs, Here{}, ps, 1n, ps)),
    +fed: Yes(enough(runs, Feed{}, ps, 2n, ps)),
    +tapped: Yes(enough(runs, Tap{}, ps, 1n, ps)),
    +lit: Yes(enough(runs, Power{}, ps, 1n, ps)),
    +limited: Yes(capped(ps)),
    +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
    Yes(Nat.is_le(floor_with(1n, number(runs)), area(ps))):
  A.le_trans(floor_with(1n, number(runs)), P.area_sum(ps), area(ps),
    settle(1n, number(runs), caps(ps, Here{}, ps), caps(ps, Feed{}, ps), sum(ps, Outs{}, ps),
      sum(ps, Nodes{}, ps), P.area_sum(ps),
      (%A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Here{}, ps)) == True{} : Bool}
       tallied(runs, Here{}, ps, 1n, ps, distinct, placed)),
      tallied(runs, Feed{}, ps, 2n, ps, distinct, fed),
      outs_ge(number(runs), 1n, sum(ps, Outs{}, ps),
        (%slot_outs(ps, ps) : {Nat.is_le(number(runs), _) == True{} : Bool}
         %A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Slot{}, ps)) == True{} : Bool}
         tallied(runs, Slot{}, ps, 1n, ps, distinct, slotted(runs, ps, apart, placed, tapped)))),
      poles_ge(number(runs), caps(ps, Power{}, ps), sum(ps, Spare{}, ps), sum(ps, Nodes{}, ps),
        (%A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Power{}, ps)) == True{} : Bool}
         tallied(runs, Power{}, ps, 1n, ps, distinct, lit)),
        grid, power_sum(ps, ps, limited)),
      (%bill_sum(ps, ps) : {Nat.is_le(_, P.area_sum(ps)) == True{} : Bool}
       census(ps, ps))),
    P.packed(ps, apart))

# Any blocks that move items (the new block list)
#
# Here a tile list is the footprint of a print: its smelters and nodes as
# themselves, and every tile of every other block as a conveyor. Unloaders,
# routers and bridges let smelters share inlets, and a smelter on the edge of
# the box can be fed and emptied from outside, so no belt is forced for a
# single smelter. What is forced: coal and sand enter a smelter only from a
# tile next to it that moves items, or straight from an inlet. So a smelter
# without such a neighbour needs an inlet of its own for each, and inlets are
# few. `inner` are the running smelters that touch a tile that moves items;
# such a tile has four sides, so it serves at most four of them.

def quad(b: Bool) -> {gate(b, 4n) == Nat.mul(4n, gate(b, 1n)) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      {==}

def help_belts(ts: +List<Game.Tile>, +ps: +List<Game.Tile>) ->
    {caps(ts, Help{}, ps) == Nat.mul(4n, sum(ts, Belts{}, ps)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Nat, Nat.mul(4n, Nat.add(val(Belts{}, ps, t), sum(us, Belts{}, ps))),
        Nat.add(Nat.mul(4n, val(Belts{}, ps, t)), Nat.mul(4n, sum(us, Belts{}, ps))),
        A.mul_add(4n, val(Belts{}, ps, t), sum(us, Belts{}, ps))) :
        {Nat.add(gate(is_belt(t), 4n), caps(us, Help{}, ps)) == _ : Nat}
      %Equal.sym(Nat, caps(us, Help{}, ps), Nat.mul(4n, sum(us, Belts{}, ps)), help_belts(us, ps)) :
        {Nat.add(gate(is_belt(t), 4n), _) ==
          Nat.add(Nat.mul(4n, val(Belts{}, ps, t)), Nat.mul(4n, sum(us, Belts{}, ps))) : Nat}
      %Equal.sym(Nat, gate(is_belt(t), 4n), Nat.mul(4n, val(Belts{}, ps, t)), quad(is_belt(t))) :
        {Nat.add(_, Nat.mul(4n, sum(us, Belts{}, ps))) ==
          Nat.add(Nat.mul(4n, val(Belts{}, ps, t)), Nat.mul(4n, sum(us, Belts{}, ps))) : Nat}
      {==}

# 4 for a smelter, 1 for a tile that moves items, 1 for a node.
def plain_bill() -> Measure:
  Plus{Times{4n, Cap{Here{}}}, Plus{Belts{}, Nodes{}}}

def plain_le(+ps: +List<Game.Tile>, t: Game.Tile) ->
    Yes(Nat.is_le(val(plain_bill(), ps, t), Nat.mul(P.extent(t), P.extent(t)))):
  match t:
    case Game.Tile{Game.Smelter{}, x, y, r, ls}:
      {==}
    case Game.Tile{Game.Conveyor{}, x, y, r, ls}:
      {==}
    case Game.Tile{Game.Titanium{}, x, y, r, ls}:
      {==}
    case Game.Tile{Game.Node{}, x, y, r, ls}:
      {==}

def plain_census(ts: +List<Game.Tile>, +ps: +List<Game.Tile>) ->
    Yes(Nat.is_le(sum(ts, plain_bill(), ps), P.area_sum(ts))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      A.add_le_add(val(plain_bill(), ps, t), Nat.mul(P.extent(t), P.extent(t)),
        sum(us, plain_bill(), ps), P.area_sum(us), plain_le(ps, t), plain_census(us, ps))

def plain_sum(+ts: +List<Game.Tile>, +ps: +List<Game.Tile>) ->
    {sum(ts, plain_bill(), ps) ==
      Nat.add(Nat.mul(4n, caps(ts, Here{}, ps)),
        Nat.add(sum(ts, Belts{}, ps), sum(ts, Nodes{}, ps))) : Nat}:
  %sum_plus(ts, Belts{}, Nodes{}, ps) :
    {sum(ts, plain_bill(), ps) == Nat.add(Nat.mul(4n, caps(ts, Here{}, ps)), _) : Nat}
  %sum_times(ts, 4n, Cap{Here{}}, ps) :
    {sum(ts, plain_bill(), ps) == Nat.add(_, sum(ts, Plus{Belts{}, Nodes{}}, ps)) : Nat}
  sum_plus(ts, Times{4n, Cap{Here{}}}, Plus{Belts{}, Nodes{}}, ps)

# 4 k tiles of smelters, a tile that moves items for every four of the h
# smelters that need one, and nodes.
def shared_with(+k: Nat, h: Nat) -> Nat:
  Nat.add(Nat.mul(4n, k), Nat.add(outlets(h, 3n), poles(k)))

def shared_settle(+k: Nat, +h: Nat, +s: Nat, +b: Nat, +n: Nat, +a: Nat,
    hs: Yes(Nat.is_le(k, s)), hb: Yes(Nat.is_le(outlets(h, 3n), b)),
    hn: Yes(Nat.is_le(poles(k), n)),
    all: Yes(Nat.is_le(Nat.add(Nat.mul(4n, s), Nat.add(b, n)), a))) ->
    Yes(Nat.is_le(shared_with(k, h), a)):
  A.le_trans(shared_with(k, h), Nat.add(Nat.mul(4n, s), Nat.add(b, n)), a,
    A.add_le_add(Nat.mul(4n, k), Nat.mul(4n, s), Nat.add(outlets(h, 3n), poles(k)),
      Nat.add(b, n), A.mul_le_mul_l(4n, k, s, hs),
      A.add_le_add(outlets(h, 3n), b, poles(k), n, hb, hn)),
    all)

# The floor for the new block list. ps is the footprint of the print, runs
# are its running smelters, inner are running smelters.
#   apart, distinct, placed, lit, limited, grid: as for `floor`.
#   apart_inner: no two smelters of inner overlap.
#   helped:      each smelter of inner touches a tile that moves items.
# Then the tight box holds 4 k + ceil(h / 4) + ceil((k + 1) / 14) tiles or
# more, with k and h the numbers of runs and of inner.
def floor_shared(+ps: +List<Game.Tile>, +runs: +List<Game.Tile>, +inner: +List<Game.Tile>,
    +apart: Yes(P.separate(ps)),
    +distinct: Yes(P.separate(runs)),
    +apart_inner: Yes(P.separate(inner)),
    +placed: Yes(enough(runs, Here{}, ps, 1n, ps)),
    +helped: Yes(enough(inner, Help{}, ps, 1n, ps)),
    +lit: Yes(enough(runs, Power{}, ps, 1n, ps)),
    +limited: Yes(capped(ps)),
    +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
    Yes(Nat.is_le(shared_with(number(runs), number(inner)), area(ps))):
  A.le_trans(shared_with(number(runs), number(inner)), P.area_sum(ps), area(ps),
    shared_settle(number(runs), number(inner), caps(ps, Here{}, ps), sum(ps, Belts{}, ps),
      sum(ps, Nodes{}, ps), P.area_sum(ps),
      (%A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Here{}, ps)) == True{} : Bool}
       tallied(runs, Here{}, ps, 1n, ps, distinct, placed)),
      outs_ge(number(inner), 3n, sum(ps, Belts{}, ps),
        (%help_belts(ps, ps) : {Nat.is_le(number(inner), _) == True{} : Bool}
         %A.mul_one(number(inner)) : {Nat.is_le(_, caps(ps, Help{}, ps)) == True{} : Bool}
         tallied(inner, Help{}, ps, 1n, ps, apart_inner, helped))),
      poles_ge(number(runs), caps(ps, Power{}, ps), sum(ps, Spare{}, ps), sum(ps, Nodes{}, ps),
        (%A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Power{}, ps)) == True{} : Bool}
         tallied(runs, Power{}, ps, 1n, ps, distinct, lit)),
        grid, power_sum(ps, ps, limited)),
      (%plain_sum(ps, ps) : {Nat.is_le(_, P.area_sum(ps)) == True{} : Bool}
       plain_census(ps, ps))),
    P.packed(ps, apart))

# The new block list with ports inside the print
#
# Every inlet and every outlet is a tile of the print that moves items, on
# its edge; nothing outside feeds or empties a smelter directly. The tile
# list is again a footprint, and now each tile that moves items is drawn
# turned towards the side its sand comes from (the outside for an inlet, the
# belt before it, the far end of its bridge link, the smelter an unloader
# takes from). It hands sand on to at most the three other sides.
#   served: each running smelter gets its sand from a tile next to it that
#           moves items, on one of the three sides the tile is not turned to.
#   ported: the tiles of `ports` (the coal inlets, the sand inlets and the
#           outlets) are tiles of the print that move items.
#   rated:  what the tiles that move items pass in all. Each running smelter
#           takes and gives `load` units a second through such tiles, and
#           one tile passes at most 1 + d units a second.

def serve_belts(ts: +List<Game.Tile>, +ps: +List<Game.Tile>) ->
    {caps(ts, Serve{}, ps) == Nat.mul(3n, sum(ts, Belts{}, ps)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Nat, Nat.mul(3n, Nat.add(val(Belts{}, ps, t), sum(us, Belts{}, ps))),
        Nat.add(Nat.mul(3n, val(Belts{}, ps, t)), Nat.mul(3n, sum(us, Belts{}, ps))),
        A.mul_add(3n, val(Belts{}, ps, t), sum(us, Belts{}, ps))) :
        {Nat.add(gate(is_belt(t), 3n), caps(us, Serve{}, ps)) == _ : Nat}
      %Equal.sym(Nat, caps(us, Serve{}, ps), Nat.mul(3n, sum(us, Belts{}, ps)), serve_belts(us, ps)) :
        {Nat.add(gate(is_belt(t), 3n), _) ==
          Nat.add(Nat.mul(3n, val(Belts{}, ps, t)), Nat.mul(3n, sum(us, Belts{}, ps))) : Nat}
      %Equal.sym(Nat, gate(is_belt(t), 3n), Nat.mul(3n, val(Belts{}, ps, t)), triple(is_belt(t))) :
        {Nat.add(_, Nat.mul(3n, sum(us, Belts{}, ps))) ==
          Nat.add(Nat.mul(3n, val(Belts{}, ps, t)), Nat.mul(3n, sum(us, Belts{}, ps))) : Nat}
      {==}

def port_belts(ts: +List<Game.Tile>, +ps: +List<Game.Tile>) ->
    {caps(ts, Port{}, ps) == sum(ts, Belts{}, ps) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Nat, caps(us, Port{}, ps), sum(us, Belts{}, ps), port_belts(us, ps)) :
        {Nat.add(gate(is_belt(t), 1n), _) == Nat.add(gate(is_belt(t), 1n), sum(us, Belts{}, ps)) : Nat}
      {==}

# The fewest tiles that move items: one for every three smelters, one for
# each port, and enough to pass k * load units at 1 + d units a tile.
def helpers(+k: Nat, p: Nat, load: Nat, d: Nat) -> Nat:
  Nat.max(Nat.max(outlets(k, 2n), p), outlets(Nat.mul(k, load), d))

def ported_with(+k: Nat, p: Nat, load: Nat, d: Nat) -> Nat:
  Nat.add(Nat.mul(4n, k), Nat.add(helpers(k, p, load, d), poles(k)))

def ported_settle(+k: Nat, +p: Nat, +load: Nat, +d: Nat, +s: Nat, +b: Nat, +n: Nat, +a: Nat,
    hs: Yes(Nat.is_le(k, s)), hb: Yes(Nat.is_le(helpers(k, p, load, d), b)),
    hn: Yes(Nat.is_le(poles(k), n)),
    all: Yes(Nat.is_le(Nat.add(Nat.mul(4n, s), Nat.add(b, n)), a))) ->
    Yes(Nat.is_le(ported_with(k, p, load, d), a)):
  A.le_trans(ported_with(k, p, load, d), Nat.add(Nat.mul(4n, s), Nat.add(b, n)), a,
    A.add_le_add(Nat.mul(4n, k), Nat.mul(4n, s), Nat.add(helpers(k, p, load, d), poles(k)),
      Nat.add(b, n), A.mul_le_mul_l(4n, k, s, hs),
      A.add_le_add(helpers(k, p, load, d), b, poles(k), n, hb, hn)),
    all)

# The floor for the new block list with ports inside the print: 4 k tiles of
# smelters, max(ceil(k / 3), ports, ceil(k * load / (1 + d))) tiles that move
# items, and ceil((k + 1) / 14) nodes.
def floor_ported(+ps: +List<Game.Tile>, +runs: +List<Game.Tile>, +ports: +List<Game.Tile>,
    +load: Nat, +d: Nat,
    +apart: Yes(P.separate(ps)),
    +distinct: Yes(P.separate(runs)),
    +apart_ports: Yes(P.separate(ports)),
    +placed: Yes(enough(runs, Here{}, ps, 1n, ps)),
    +served: Yes(enough(runs, Serve{}, ps, 1n, ps)),
    +ported: Yes(enough(ports, Port{}, ps, 1n, ps)),
    +rated: Yes(Nat.is_le(Nat.mul(number(runs), load), Nat.mul(1n+d, sum(ps, Belts{}, ps)))),
    +lit: Yes(enough(runs, Power{}, ps, 1n, ps)),
    +limited: Yes(capped(ps)),
    +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
    Yes(Nat.is_le(ported_with(number(runs), number(ports), load, d), area(ps))):
  A.le_trans(ported_with(number(runs), number(ports), load, d), P.area_sum(ps), area(ps),
    ported_settle(number(runs), number(ports), load, d, caps(ps, Here{}, ps),
      sum(ps, Belts{}, ps), sum(ps, Nodes{}, ps), P.area_sum(ps),
      (%A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Here{}, ps)) == True{} : Bool}
       tallied(runs, Here{}, ps, 1n, ps, distinct, placed)),
      P.max_le(Nat.max(outlets(number(runs), 2n), number(ports)),
        outlets(Nat.mul(number(runs), load), d), sum(ps, Belts{}, ps),
        P.max_le(outlets(number(runs), 2n), number(ports), sum(ps, Belts{}, ps),
          outs_ge(number(runs), 2n, sum(ps, Belts{}, ps),
            (%serve_belts(ps, ps) : {Nat.is_le(number(runs), _) == True{} : Bool}
             %A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Serve{}, ps)) == True{} : Bool}
             tallied(runs, Serve{}, ps, 1n, ps, distinct, served))),
          (%port_belts(ps, ps) : {Nat.is_le(number(ports), _) == True{} : Bool}
           %A.mul_one(number(ports)) : {Nat.is_le(_, caps(ps, Port{}, ps)) == True{} : Bool}
           tallied(ports, Port{}, ps, 1n, ps, apart_ports, ported))),
        outs_ge(Nat.mul(number(runs), load), d, sum(ps, Belts{}, ps), rated)),
      poles_ge(number(runs), caps(ps, Power{}, ps), sum(ps, Spare{}, ps), sum(ps, Nodes{}, ps),
        (%A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Power{}, ps)) == True{} : Bool}
         tallied(runs, Power{}, ps, 1n, ps, distinct, lit)),
        grid, power_sum(ps, ps, limited)),
      (%plain_sum(ps, ps) : {Nat.is_le(_, P.area_sum(ps)) == True{} : Bool}
       plain_census(ps, ps))),
    P.packed(ps, apart))

# The port count alone: 4 k tiles of smelters, the port tiles, the nodes.
# It needs no fact about who serves whom.
def ports_with(+k: Nat, p: Nat) -> Nat:
  Nat.add(Nat.mul(4n, k), Nat.add(p, poles(k)))

def ports_settle(+k: Nat, +p: Nat, +s: Nat, +b: Nat, +n: Nat, +a: Nat,
    hs: Yes(Nat.is_le(k, s)), hb: Yes(Nat.is_le(p, b)),
    hn: Yes(Nat.is_le(poles(k), n)),
    all: Yes(Nat.is_le(Nat.add(Nat.mul(4n, s), Nat.add(b, n)), a))) ->
    Yes(Nat.is_le(ports_with(k, p), a)):
  A.le_trans(ports_with(k, p), Nat.add(Nat.mul(4n, s), Nat.add(b, n)), a,
    A.add_le_add(Nat.mul(4n, k), Nat.mul(4n, s), Nat.add(p, poles(k)),
      Nat.add(b, n), A.mul_le_mul_l(4n, k, s, hs),
      A.add_le_add(p, b, poles(k), n, hb, hn)),
    all)

def floor_ports(+ps: +List<Game.Tile>, +runs: +List<Game.Tile>, +ports: +List<Game.Tile>,
    +apart: Yes(P.separate(ps)),
    +distinct: Yes(P.separate(runs)),
    +apart_ports: Yes(P.separate(ports)),
    +placed: Yes(enough(runs, Here{}, ps, 1n, ps)),
    +ported: Yes(enough(ports, Port{}, ps, 1n, ps)),
    +lit: Yes(enough(runs, Power{}, ps, 1n, ps)),
    +limited: Yes(capped(ps)),
    +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
    Yes(Nat.is_le(ports_with(number(runs), number(ports)), area(ps))):
  A.le_trans(ports_with(number(runs), number(ports)), P.area_sum(ps), area(ps),
    ports_settle(number(runs), number(ports), caps(ps, Here{}, ps),
      sum(ps, Belts{}, ps), sum(ps, Nodes{}, ps), P.area_sum(ps),
      (%A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Here{}, ps)) == True{} : Bool}
       tallied(runs, Here{}, ps, 1n, ps, distinct, placed)),
      (%port_belts(ps, ps) : {Nat.is_le(number(ports), _) == True{} : Bool}
       %A.mul_one(number(ports)) : {Nat.is_le(_, caps(ps, Port{}, ps)) == True{} : Bool}
       tallied(ports, Port{}, ps, 1n, ps, apart_ports, ported)),
      poles_ge(number(runs), caps(ps, Power{}, ps), sum(ps, Spare{}, ps), sum(ps, Nodes{}, ps),
        (%A.mul_one(number(runs)) : {Nat.is_le(_, caps(ps, Power{}, ps)) == True{} : Bool}
         tallied(runs, Power{}, ps, 1n, ps, distinct, lit)),
        grid, power_sum(ps, ps, limited)),
      (%plain_sum(ps, ps) : {Nat.is_le(_, P.area_sum(ps)) == True{} : Bool}
       plain_census(ps, ps))),
    P.packed(ps, apart))

# One coal inlet c, one sand inlet s and an outlet o: the least for up to
# ten smelters. Two running smelters need 12 tiles, three 16, four 20.
def two_need_twelve(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile,
    +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +apart: Yes(P.separate(ps)),
    +distinct: Yes(P.separate([a, b])),
    +apart_ports: Yes(P.separate([c, s, o])),
    +placed: Yes(enough([a, b], Here{}, ps, 1n, ps)),
    +ported: Yes(enough([c, s, o], Port{}, ps, 1n, ps)),
    +lit: Yes(enough([a, b], Power{}, ps, 1n, ps)),
    +limited: Yes(capped(ps)),
    +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
    Yes(Nat.is_le(12n, area(ps))):
  floor_ports(ps, [a, b], [c, s, o], apart, distinct, apart_ports, placed, ported, lit,
    limited, grid)

def three_need_sixteen(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile,
    +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +apart: Yes(P.separate(ps)),
    +distinct: Yes(P.separate([a, b, d])),
    +apart_ports: Yes(P.separate([c, s, o])),
    +placed: Yes(enough([a, b, d], Here{}, ps, 1n, ps)),
    +ported: Yes(enough([c, s, o], Port{}, ps, 1n, ps)),
    +lit: Yes(enough([a, b, d], Power{}, ps, 1n, ps)),
    +limited: Yes(capped(ps)),
    +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
    Yes(Nat.is_le(16n, area(ps))):
  floor_ports(ps, [a, b, d], [c, s, o], apart, distinct, apart_ports, placed, ported, lit,
    limited, grid)

def four_need_twenty(+ps: +List<Game.Tile>, +a: Game.Tile, +b: Game.Tile, +d: Game.Tile,
    +e: Game.Tile, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +apart: Yes(P.separate(ps)),
    +distinct: Yes(P.separate([a, b, d, e])),
    +apart_ports: Yes(P.separate([c, s, o])),
    +placed: Yes(enough([a, b, d, e], Here{}, ps, 1n, ps)),
    +ported: Yes(enough([c, s, o], Port{}, ps, 1n, ps)),
    +lit: Yes(enough([a, b, d, e], Power{}, ps, 1n, ps)),
    +limited: Yes(capped(ps)),
    +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
    Yes(Nat.is_le(20n, area(ps))):
  floor_ports(ps, [a, b, d, e], [c, s, o], apart, distinct, apart_ports, placed, ported, lit,
    limited, grid)
