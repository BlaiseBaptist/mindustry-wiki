import Base
import ./Game.bend as Game
import ./Arith.bend as A
import ./Place.bend as P

# A lower bound on the area of a print with k running smelters, by counting
# tiles. The facts about item flow and power are arguments of `floor`; this
# file proves only the counting. explore/fable-floor/FLOOR.md has the proof on
# paper and says where each argument comes from in the port rules.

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
def on(+s: Game.Tile, i: Nat, j: Nat) -> Bool:
  Bool.and(P.within(1n+P.pos(P.X{}, s), i, P.extent(s)),
    P.within(1n+P.pos(P.Y{}, s), j, P.extent(s)))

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

# The cell next to t on the side r.
def near(r: Game.Rot, t: Game.Tile) -> Cell:
  match r t:
    case +r Game.Tile{b, x, y, q, ls}:
      Cell{Nat.add(dx(r), x), Nat.add(dy(r), y)}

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

# The cell diagonally next to t, on the sides a and b.
def diag(a: Game.Rot, b: Game.Rot, t: Game.Tile) -> Cell:
  match a b t:
    case +a +b Game.Tile{k, x, y, r, ls}:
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
def taps(+r: Game.Rot, +t: Game.Tile) -> +List<Cell>:
  [near(back(r), t), near(left(r), t), near(right(r), t)]

# The two cells diagonally behind a belt.
def slots(+r: Game.Rot, +t: Game.Tile) -> +List<Cell>:
  [diag(back(r), left(r), t), diag(back(r), right(r), t)]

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
type Count is Data:
  Here{}
  Feed{}
  Tap{}
  Slot{}
  Power{}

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
type Measure is Data:
  Cap{k: Count}
  Outs{}
  Nodes{}
  Spare{}
  Plus{a: Measure, b: Measure}
  Times{c: Nat, m: Measure}

def val(m: Measure, +ps: +List<Game.Tile>, +t: Game.Tile) -> Nat:
  match m:
    case Cap{k}:
      cap(k, ps, t)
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
# arguments are those of `floor` below, which is stronger.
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
