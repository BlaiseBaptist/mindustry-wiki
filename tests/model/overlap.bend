import Base
import ../../model/Game.bend as Game
import ../../model/Overlap.bend as O
import ../../model/Place.bend as P
import ../../Objective.bend as Laws

def smelter(x: Nat, y: Nat) -> Game.Tile:
  Game.Tile{Game.Smelter{}, x, y, Game.East{}, Nil{}}

def belt(x: Nat, y: Nat, r: Game.Rot) -> Game.Tile:
  Game.Tile{Game.Conveyor{}, x, y, r, Nil{}}

def fast(x: Nat, y: Nat) -> Game.Tile:
  Game.Tile{Game.Titanium{}, x, y, Game.East{}, Nil{}}

def node(x: Nat, y: Nat, links: +List<Game.Link>) -> Game.Tile:
  Game.Tile{Game.Node{}, x, y, Game.East{}, links}

def layout(ts: +List<Game.Tile>) -> Game.Layout:
  Game.Layout{8n, 8n, ts}

# The working silicon print is untouched.
def print() -> Game.Layout:
  Game.Layout{4n, 2n, [smelter(1n, 0n), belt(0n, 0n, Game.East{}), belt(0n, 1n, Game.East{}),
    belt(3n, 0n, Game.East{}), node(3n, 1n, [Game.Link{1n, 0n}])]}

def print_kept() -> {O.built(print()) == print() : Game.Layout}:
  {==}

# The earlier of two overlapping blocks wins,
def belt_on_smelter() ->
    {O.built(layout([smelter(0n, 0n), belt(1n, 1n, Game.East{})])) == layout([smelter(0n, 0n)]) :
      Game.Layout}:
  {==}

# even when it is the cheaper one.
def smelter_on_belt() ->
    {O.built(layout([belt(1n, 1n, Game.East{}), smelter(0n, 0n)])) ==
      layout([belt(1n, 1n, Game.East{})]) : Game.Layout}:
  {==}

# The last belt on a cell wins, whatever its kind or rotation.
def belt_on_belt() ->
    {O.built(layout([fast(0n, 0n), smelter(1n, 0n), belt(0n, 0n, Game.North{})])) ==
      layout([smelter(1n, 0n), belt(0n, 0n, Game.North{})]) : Game.Layout}:
  {==}

def turned_belt() ->
    {O.built(layout([belt(0n, 0n, Game.East{}), belt(0n, 0n, Game.West{})])) ==
      layout([belt(0n, 0n, Game.West{})]) : Game.Layout}:
  {==}

# A smelter or node on its own kind is skipped, and its links with it.
def node_on_node() ->
    {O.built(layout([node(0n, 0n, Nil{}), node(0n, 0n, [Game.Link{1n, 0n}])])) ==
      layout([node(0n, 0n, Nil{})]) : Game.Layout}:
  {==}

# Nodes go last, so a later belt takes a node's cell.
def node_before_belt() ->
    {O.built(layout([node(0n, 0n, Nil{}), belt(0n, 0n, Game.East{})])) ==
      layout([belt(0n, 0n, Game.East{})]) : Game.Layout}:
  {==}

# A skipped tile blocks nothing: the third smelter overlaps only the second.
def skipped_blocks_nothing() ->
    {O.built(layout([smelter(0n, 0n), smelter(1n, 0n), smelter(2n, 0n)])) ==
      layout([smelter(0n, 0n), smelter(2n, 0n)]) : Game.Layout}:
  {==}

# A replacement can raise the cost over the replaced tile, never over the print.
def dearer_belt() ->
    {(P.items(O.built(layout([belt(0n, 0n, Game.East{}), fast(0n, 0n)]))),
      P.items(layout([belt(0n, 0n, Game.East{}), fast(0n, 0n)]))) == (3n, 4n) : Nat & Nat}:
  {==}

# Negative: a print with an overlap is not built as it is.
def overlap_changes() ->
    {P.separate(P.tiles(layout([smelter(0n, 0n), belt(1n, 1n, Game.East{})]))) == False{} : Bool}:
  {==}

# A node at each end of a row of 129, and of 128.
def row(x: Nat) -> Game.Layout:
  Game.Layout{1n, 1n, [node(0n, 0n, Nil{}), node(x, 0n, Nil{})]}

def long_unplaceable() -> {P.placeable(O.built(row(128n))) == False{} : Bool}:
  {==}

def long_beaten() -> Laws.no_worse(128n, 1n, 5000n, 129n, 1n, 0n):
  O.long_loses(128n, 1n, 5000n, 1n, 0n, row(128n), {==}, {==}, {==}, Inl{{==}})

def longest_placeable() -> {P.placeable(O.built(row(127n))) == True{} : Bool}:
  {==}

# Negative: with a seed of 129 tiles the claim fails, so the bound on the seed's
# span is needed: its weight 129 is not below 129, and it costs more.
def seed_too_big() ->
    {Bool.or(Nat.is_lt(129n, 129n), Bool.and(Nat.is_eq(129n, 129n), Nat.is_le(5000n, 0n))) ==
      False{} : Bool}:
  {==}

def seed_too_big_span() -> {Laws.span(129n, 1n) == 129n : Nat}:
  {==}
