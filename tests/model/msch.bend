import Base
import ../../model/Game.bend as Game
import ../../model/Layouts.bend as Layouts
import ../../model/Lift.bend as Lift
import ../../model/Machine.bend as Machine
import ../../model/Msch.bend as M
import ../../model/Overlap.bend as O
import ../../model/Place.bend as P
import ../../model/Schematic.bend as S
import ../../model/Zlib.bend as Zlib
import ../../Objective.bend as Laws

def smelter(x: Nat, y: Nat) -> Game.Tile:
  Game.Tile{Game.Smelter{}, x, y, Game.East{}, Nil{}}

def node(x: Nat, y: Nat, ls: +List<Game.Link>) -> Game.Tile:
  Game.Tile{Game.Node{}, x, y, Game.East{}, ls}

# The file
# --------

def small() -> Game.Layout:
  Game.Layout{3n, 2n, [smelter(0n, 0n), node(2n, 0n, [Game.Link{1n, 1n}])]}

# Computed in full, not through the law.
def small_back() -> {M.decode(M.encode(small())) == Some{small()} : M.Print()}:
  {==}

def law_applies() -> {M.decode(M.encode(small())) == Some{small()} : M.Print()}:
  M.round(small(), {==})

def small_bytes() -> M.Yes(Zlib.bytes(M.encode(small()), True{})):
  M.encode_bytes(small())

# One conveyor at (3, 4) in a 9x9 print; the config is a type byte in version 1
# and an int in version 0.
def belt(config: +List<U32>) -> +List<U32>:
  List.append(&2, U32, [0, 9, 0, 9, 0, 1, 0, 8, 99, 111, 110, 118, 101, 121, 111, 114, 0, 0, 0, 1, 0, 0, 3, 0, 4],
    List.append(&2, U32, config, [1]))

def file(magic: +List<U32>, version: U32, body: +List<U32>) -> +List<U32>:
  List.append(&2, U32, magic, version <> Zlib.stored(body))

def one_belt() -> M.Print():
  Some{Game.Layout{9n, 9n, [Game.Tile{Game.Conveyor{}, 3n, 4n, Game.North{}, Nil{}}]}}

def version_one() -> {M.decode(file([109, 115, 99, 104], 1, belt([0]))) == one_belt() : M.Print()}:
  {==}

def version_zero() -> {M.decode(file([109, 115, 99, 104], 0, belt([0, 0, 0, 7]))) == one_belt() : M.Print()}:
  {==}

def version_two() -> {M.decode(file([109, 115, 99, 104], 2, belt([0]))) == None{} : M.Print()}:
  {==}

# 257 is not masked to 1.
def version_big() -> {M.decode(file([109, 115, 99, 104], 257, belt([0]))) == None{} : M.Print()}:
  {==}

def bad_magic() -> {M.decode(file([109, 115, 99, 72], 1, belt([0]))) == None{} : M.Print()}:
  {==}

def no_version() -> {M.decode([109, 115, 99, 104]) == None{} : M.Print()}:
  {==}

def no_stream() -> {M.decode([109, 115, 99, 104, 1]) == None{} : M.Print()}:
  {==}

# Normal forms
# ------------

# Off the origin, with a wrong header. The first node links left of the box, to
# an empty cell, to a belt, twice to one smelter cell and far away. The second
# has only dead links. The third has none.
def messy() -> Game.Layout:
  Game.Layout{0n, 0n, [smelter(5n, 5n),
    node(7n, 5n, [Game.Link{0n, 5n}, Game.Link{6n, 6n}, Game.Link{8n, 6n}, Game.Link{8n, 5n},
      Game.Link{6n, 6n}, Game.Link{90000n, 5n}]),
    node(7n, 6n, [Game.Link{0n, 0n}, Game.Link{8n, 6n}]), node(8n, 6n, []),
    Game.Tile{Game.Conveyor{}, 8n, 5n, Game.North{}, Nil{}}]}

# Link (8, 6) hits the third node, so it stays.
def tidied() -> {M.norm(messy()) == Game.Layout{4n, 2n, [smelter(0n, 0n),
    node(2n, 0n, [Game.Link{1n, 1n}, Game.Link{3n, 1n}, Game.Link{1n, 1n}]),
    node(2n, 1n, [Game.Link{3n, 1n}]), node(3n, 1n, []),
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.North{}, Nil{}}]} : Game.Layout}:
  {==}

def messy_valid() -> M.Yes(M.valid(messy())):
  {==}

def messy_unfit() -> {S.in_range(messy()) == False{} : Bool}:
  {==}

def messy_fits() -> M.Yes(S.in_range(M.norm(messy()))):
  M.norm_fits(messy(), {==})

def messy_not_normal() -> {M.normal(messy()) == False{} : Bool}:
  {==}

def tidied_normal() -> M.Yes(M.normal(M.norm(messy()))):
  {==}

# A node whose links are all dead keeps one, to itself.
def lonely() -> {M.norm(Game.Layout{1n, 1n, [node(4n, 4n, [Game.Link{0n, 0n}, Game.Link{9n, 9n}])]}) ==
    Game.Layout{1n, 1n, [node(0n, 0n, [Game.Link{0n, 0n}])]} : Game.Layout}:
  {==}

def links(n: Nat) -> +List<Game.Link>:
  match n:
    case 0n:
      Nil{}
    case 1n+p:
      Game.Link{0n, 0n} <> links(p)

def full_node() -> M.Yes(M.valid(Game.Layout{1n, 1n, [node(0n, 0n, links(255n))]})):
  {==}

# Placeable, but no file holds it.
def packed_node() -> {M.valid(Game.Layout{1n, 1n, [node(0n, 0n, links(256n))]}) == False{} : Bool}:
  {==}

def packed_placeable() -> M.Yes(P.placeable(Game.Layout{1n, 1n, [node(0n, 0n, links(256n))]})):
  {==}

def linked_belt() -> {M.valid(Game.Layout{1n, 1n, [Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{},
    [Game.Link{0n, 0n}]}]}) == False{} : Bool}:
  {==}

# Layouts.relink is not faithful
# ------------------------------

# Two links to a smelter cell that is not its origin leave it linked, in the
# game and in Machine. relink takes them for a link and its undoing.
def twice() -> +List<Game.Tile>:
  [node(0n, 0n, [Game.Link{3n, 0n}, Game.Link{3n, 0n}]), smelter(2n, 0n)]

def on(+ts: +List<Game.Tile>) -> Bool:
  Machine.powered(Machine.grid(ts, ts), 2n, 0n)

def twice_on() -> {on(twice()) == True{} : Bool}:
  {==}

def relinked_off() -> {on(Layouts.relink(4n, 2n, twice())) == False{} : Bool}:
  {==}

def normal_on() -> {on(P.tiles(M.norm(Game.Layout{4n, 2n, twice()}))) == True{} : Bool}:
  {==}

# Prints that overlap themselves
# ------------------------------

# The second smelter shares a cell with the first, so only the first is built.
def crossed() -> Game.Layout:
  Game.Layout{3n, 3n, [smelter(0n, 0n), smelter(1n, 1n)]}

def crossed_file() -> {M.decode(M.encode(crossed())) == Some{crossed()} : M.Print()}:
  M.round(crossed(), {==})

def crossed_seen() -> {M.seen(M.encode(crossed())) == Some{Game.Layout{3n, 3n, [smelter(0n, 0n)]}} : M.Print()}:
  %Equal.sym(M.Print(), M.decode(M.encode(crossed())), Some{crossed()}, crossed_file()) :
    {M.laid(_) == Some{Game.Layout{3n, 3n, [smelter(0n, 0n)]}} : M.Print()}
  {==}

def crossed_unfit() -> {M.fits(crossed()) == False{} : Bool}:
  {==}

def crossed_valid() -> M.Yes(M.valid(O.built(crossed()))):
  {==}

def small_seen() -> {M.seen(M.encode(small())) == Some{small()} : M.Print()}:
  M.seen_round(small(), {==})

# A tile outside a 1 by 1 header, 129 cells away. The game reads it. It is a
# rival, though not a valid layout.
def far() -> Game.Layout:
  Game.Layout{1n, 1n, [smelter(0n, 0n), smelter(129n, 0n)]}

def far_seen() -> {M.seen(M.encode(far())) == Some{far()} : M.Print()}:
  M.seen_round(far(), {==})

def far_invalid() -> {M.valid(far()) == False{} : Bool}:
  {==}

def far_rival() -> Lift.placed(Game.Layout, M.decode, l => M.some_block(l), M.encode(far())):
  %Equal.sym(M.Print(), M.decode(M.encode(far())), Some{far()}, M.round(far(), {==})) :
    Lift.holds(Game.Layout, l => M.Yes(M.some_block(l)), _)
  {==}

# An empty print is no rival.
def empty() -> {M.some_block(Game.Layout{1n, 1n, Nil{}}) == False{} : Bool}:
  {==}

# Spans
# -----

# One print of 128 tiles spans 128; two copies of 54 tiles span 129.
def span_edge() -> {(Laws.span(128n, 1n), Laws.span(54n, 2n)) == (128n, 129n) : Nat & Nat}:
  {==}

# So the first beats the second, however cheap the second is.
def beats_two() -> Laws.no_worse(128n, 1n, 5000n, 54n, 2n, 0n):
  M.beats_far(128n, 1n, 5000n, 54n, 2n, 0n, {==}, {==})

# A better score never spans more.
def span_shrinks() -> M.Yes(Nat.is_le(Laws.span(40n, 2n), Laws.span(100n, 1n))):
  M.span_le(100n, 1n, 0n, 40n, 2n, 0n, Inl{{==}})

# Long layouts
# ------------

# `far` builds a box 131 tiles long: no valid layout, yet `generate_all` judges
# its file as a rival, with no bound on the answer's span.
def far_wide() -> M.Yes(M.wvalid(far())):
  {==}

def far_norm() -> {M.wnorm(far()) == Game.Layout{128n, 2n, [smelter(0n, 0n), smelter(129n, 0n)]} :
    Game.Layout}:
  {==}

# Its normal form, whose tiles sit past the header, goes through a file.
def far_back() -> {M.seen(M.wencode(M.wnorm(far()))) == Some{M.wnorm(far())} : M.Print()}:
  M.wround(M.wnorm(far()), {==})

def far_placed_wide() -> Lift.placed(Game.Layout, M.seen, l => M.wvalid(l), M.encode(far())):
  M.placed_wide(M.encode(far()), far_rival())

# A valid first blueprint, dead links and all, serves once normalized.
def messy_wide() -> M.Yes(M.wvalid(M.norm(messy()))):
  M.norm_wvalid(messy(), {==})

# Its raw form does not: a link 90000 tiles away is too long for a file.
def messy_not_wide() -> {M.wvalid(messy()) == False{} : Bool}:
  {==}
