import Base
import ../../model/Bytes.bend as B
import ../../model/Game.bend as Game
import ../../model/Schematic.bend as S

def Answer() -> Data:
  Maybe<&2, Game.Layout>

# What packages/blueprint/src/encode.rs emits for a 3x3 layout named "N": a
# smelter at (0,0), a conveyor at (2,0) facing north, and a node at (2,2)
# linked to the smelter's corner (1,1).
def printed() -> +List<U32>:
  [0, 3, 0, 3,
    3,
    0, 4, 110, 97, 109, 101, 0, 1, 78,
    0, 11, 100, 101, 115, 99, 114, 105, 112, 116, 105, 111, 110, 0, 0,
    0, 6, 108, 97, 98, 101, 108, 115, 0, 2, 91, 93,
    3,
    0, 15, 115, 105, 108, 105, 99, 111, 110, 45, 115, 109, 101, 108, 116, 101, 114,
    0, 8, 99, 111, 110, 118, 101, 121, 111, 114,
    0, 10, 112, 111, 119, 101, 114, 45, 110, 111, 100, 101,
    0, 0, 0, 3,
    0, 0, 0, 0, 0, 0, 0,
    1, 0, 2, 0, 0, 0, 1,
    2, 0, 2, 0, 2, 8, 1, 255, 255, 255, 255, 0]

def small() -> Game.Layout:
  Game.Layout{3n, 3n, [
    Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, Nil{}},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.North{}, Nil{}},
    Game.Tile{Game.Node{}, 2n, 2n, Game.East{}, [Game.Link{1n, 1n}]}]}

def reads_printed() -> {S.body(printed()) == Some{small()} : Answer()}:
  {==}

def small_range() -> {S.in_range(small()) == True{} : Bool}:
  {==}

def small_back() -> {S.body(S.write(small())) == Some{small()} : Answer()}:
  S.body_write(small(), {==})

# The byte test of encode.rs: a sorter and a bridge are other blocks.
def sorter_bridge() -> {S.body([0, 2, 0, 3, 3,
    0, 4, 110, 97, 109, 101, 0, 1, 78,
    0, 11, 100, 101, 115, 99, 114, 105, 112, 116, 105, 111, 110, 0, 0,
    0, 6, 108, 97, 98, 101, 108, 115, 0, 2, 91, 93,
    3,
    0, 6, 115, 111, 114, 116, 101, 114,
    0, 15, 98, 114, 105, 100, 103, 101, 45, 99, 111, 110, 118, 101, 121, 111, 114,
    0, 10, 112, 111, 119, 101, 114, 45, 110, 111, 100, 101,
    0, 0, 0, 3,
    0, 0, 0, 0, 1, 5, 0, 1, 2, 0,
    1, 255, 255, 0, 2, 7, 0, 0, 0, 0, 255, 255, 255, 253, 3,
    2, 0, 1, 0, 0, 8, 1, 255, 255, 0, 1, 0]) == None{} : Answer()}:
  {==}

# A 4x4 file without tags and these names, total and tiles.
def file(names: +List<U32>, tiles: +List<U32>) -> +List<U32>:
  B.cat([0, 4, 0, 4, 0], B.cat(names, tiles))

# conveyor, power-node, air, sorter, "x"
def names() -> +List<U32>:
  [5, 0, 8, 99, 111, 110, 118, 101, 121, 111, 114,
    0, 10, 112, 111, 119, 101, 114, 45, 110, 111, 100, 101,
    0, 3, 97, 105, 114, 0, 6, 115, 111, 114, 116, 101, 114, 0, 1, 120]

def one(t: Game.Tile) -> Answer():
  Some{Game.Layout{4n, 4n, [t]}}

def conveyor(r: Game.Rot) -> Answer():
  one(Game.Tile{Game.Conveyor{}, 1n, 2n, r, Nil{}})

def node(ls: +List<Game.Link>) -> Answer():
  one(Game.Tile{Game.Node{}, 1n, 2n, Game.East{}, ls})

# Rotation bytes 7 and -1 turn into 3, and -128 into 0.
def rot_seven() -> {S.body(file(names(), [0, 0, 0, 1, 0, 0, 1, 0, 2, 0, 7])) ==
    conveyor(Game.South{}) : Answer()}:
  {==}

def rot_minus_one() -> {S.body(file(names(), [0, 0, 0, 1, 0, 0, 1, 0, 2, 0, 255])) ==
    conveyor(Game.South{}) : Answer()}:
  {==}

def rot_min() -> {S.body(file(names(), [0, 0, 0, 1, 0, 0, 1, 0, 2, 0, 128])) ==
    conveyor(Game.East{}) : Answer()}:
  {==}

# Tiles of "air" and of unknown names vanish, wherever they are.
def dropped() -> {S.body(file(names(), [0, 0, 0, 3,
    2, 255, 255, 0, 0, 0, 0,
    0, 0, 1, 0, 2, 0, 0,
    4, 0, 9, 0, 9, 1, 0, 0, 0, 5, 0])) == conveyor(Game.East{}) : Answer()}:
  {==}

def other_block() -> {S.body(file(names(), [0, 0, 0, 1, 3, 0, 1, 0, 2, 0, 0])) == None{} : Answer()}:
  {==}

def no_such_index() -> {S.body(file(names(), [0, 0, 0, 1, 5, 0, 1, 0, 2, 0, 0])) == None{} : Answer()}:
  {==}

# A conveyor ignores a Point2[], and a node a Point2 or an Object[].
def conveyor_points() -> {S.body(file(names(), [0, 0, 0, 1, 0, 0, 1, 0, 2, 8, 1, 0, 0, 0, 1, 0])) ==
    conveyor(Game.East{}) : Answer()}:
  {==}

def node_point() -> {S.body(file(names(), [0, 0, 0, 1, 1, 0, 1, 0, 2, 7, 0, 0, 0, 0, 0, 0, 0, 1, 0])) ==
    node(Nil{}) : Answer()}:
  {==}

def node_objects() -> {S.body(file(names(), [0, 0, 0, 1, 1, 0, 1, 0, 2, 22, 0, 0, 0, 2, 0, 10, 1, 0])) ==
    node(Nil{}) : Answer()}:
  {==}

def nested_array() -> {S.body(file(names(), [0, 0, 0, 1, 1, 0, 1, 0, 2, 22, 0, 0, 0, 1, 8, 0, 0])) ==
    None{} : Answer()}:
  {==}

def bad_type() -> {S.body(file(names(), [0, 0, 0, 1, 0, 0, 1, 0, 2, 24, 0])) == None{} : Answer()}:
  {==}

# Two links from (1,2): (+2,0) and (-1,-2).
def node_links() -> {S.body(file(names(), [0, 0, 0, 1, 1, 0, 1, 0, 2,
    8, 2, 0, 2, 0, 0, 255, 255, 255, 254, 0])) == node([Game.Link{3n, 2n}, Game.Link{0n, 0n}]) : Answer()}:
  {==}

# An Integer is a world position: refused on a node, ignored on a conveyor.
def node_world() -> {S.body(file(names(), [0, 0, 0, 1, 1, 0, 1, 0, 2, 1, 0, 0, 0, 5, 0])) == None{} : Answer()}:
  {==}

def conveyor_world() -> {S.body(file(names(), [0, 0, 0, 1, 0, 0, 1, 0, 2, 1, 0, 0, 0, 5, 0])) ==
    conveyor(Game.East{}) : Answer()}:
  {==}

# In version 0 the config is a bare int, which means nothing to a node.
def old_node() -> {S.body_v0(file(names(), [0, 0, 0, 1, 1, 0, 1, 0, 2, 0, 0, 0, 5, 0])) ==
    node(Nil{}) : Answer()}:
  {==}

# Negative coordinates: each file reads as its shifted twin. A conveyor at
# (-2,1), and a node at (0,-1) linked to it.
def negative_tile() -> +List<U32>:
  file(names(), [0, 0, 0, 2, 0, 255, 254, 0, 1, 0, 0, 1, 0, 0, 255, 255, 8, 1, 255, 254, 0, 2, 0])

def negative_tile_twin() -> +List<U32>:
  file(names(), [0, 0, 0, 2, 0, 0, 0, 0, 2, 0, 0, 1, 0, 2, 0, 0, 8, 1, 255, 254, 0, 2, 0])

def shifted_tile() -> {S.body(negative_tile()) == Some{Game.Layout{4n, 4n, [
    Game.Tile{Game.Conveyor{}, 0n, 2n, Game.East{}, Nil{}},
    Game.Tile{Game.Node{}, 2n, 0n, Game.East{}, [Game.Link{0n, 2n}]}]}} : Answer()}:
  {==}

def tile_twins() -> {S.body(negative_tile()) == S.body(negative_tile_twin()) : Answer()}:
  {==}

# The signed coordinates themselves: 2 right and 2 down from tile 0 to tile 1.
def signed_tile() -> {S.read_print(negative_tile()) == Some{S.Print{4n, 4n, [
    S.Mark{Game.Conveyor{}, B.Two{B.Minus{1n}, B.Plus{1n}}, Game.East{}, Nil{}},
    S.Mark{Game.Node{}, B.Two{B.Plus{0n}, B.Minus{0n}}, Game.East{}, [B.Two{B.Minus{1n}, B.Plus{2n}}]}]}} :
      Maybe<&2, S.Print>}:
  {==}

# A node at (1,2) linked to (-1,2): only the target is negative.
def negative_target() -> {S.body(file(names(), [0, 0, 0, 1, 1, 0, 1, 0, 2, 8, 1, 255, 254, 0, 0, 0])) ==
    one(Game.Tile{Game.Node{}, 2n, 2n, Game.East{}, [Game.Link{0n, 2n}]}) : Answer()}:
  {==}

def target_twins() -> {S.body(file(names(), [0, 0, 0, 1, 1, 0, 1, 0, 2, 8, 1, 255, 254, 0, 0, 0])) ==
    S.body(file(names(), [0, 0, 0, 1, 1, 0, 2, 0, 2, 8, 1, 255, 254, 0, 0, 0])) : Answer()}:
  {==}

# A conveyor ignores its Point2[], so nothing negative is left to shift for.
def ignored_target() -> {S.body(file(names(), [0, 0, 0, 1, 0, 0, 1, 0, 2, 8, 1, 255, 254, 0, 0, 0])) ==
    conveyor(Game.East{}) : Answer()}:
  {==}

# Any negative width, 2^15 and up as a u16, reads as 0, whatever follows.
def negative_side(+w: Nat, +rest: +List<U32>, fw: B.fits(16n, w), neg: {Nat.is_le(w, 32767n) == False{} : Bool}) ->
    {S.body(B.cat(B.write_nat(2n, w), B.cat(B.write_nat(2n, 4n), rest))) ==
      S.body(B.cat(B.write_nat(2n, 0n), B.cat(B.write_nat(2n, 4n), rest))) : Answer()}:
  %Equal.cong(Bool, Nat, b => S.side_of(b, w), Nat.is_le(w, 32767n), False{}, neg) :
    {S.body(B.cat(B.write_nat(2n, w), B.cat(B.write_nat(2n, 4n), rest))) ==
      S.body(B.cat(B.write_nat(2n, _), B.cat(B.write_nat(2n, 4n), rest))) : Answer()}
  S.body_sides(w, 4n, rest, fw, {==})

def too_wide() -> {S.body([0, 129, 0, 4, 0, 0, 0, 0, 0, 0]) == None{} : Answer()}:
  {==}

def widest() -> {S.body([0, 128, 0, 0, 0, 0, 0, 0, 0, 0]) == Some{Game.Layout{128n, 0n, Nil{}}} : Answer()}:
  {==}

def cut_short() -> {S.body(file(names(), [0, 0, 0, 1, 0, 0, 1, 0, 2, 0])) == None{} : Answer()}:
  {==}

def leftover() -> {S.body(file(names(), [0, 0, 0, 1, 0, 0, 1, 0, 2, 0, 0, 9, 9])) ==
    conveyor(Game.East{}) : Answer()}:
  {==}

def illegal_leftover() -> {S.body(file(names(), [0, 0, 0, 1, 0, 0, 1, 0, 2, 0, 0, 256])) == None{} : Answer()}:
  {==}

# Sides above 128 fail even beside a negative one.
def wide_and_negative() -> {S.body([0, 129, 255, 255, 0, 0, 0, 0, 0, 0]) == None{} : Answer()}:
  {==}

# in_range is not vacuous: only nodes have links, and sides stop at 128.
def linked_conveyor() -> {S.in_range(Game.Layout{4n, 4n, [
    Game.Tile{Game.Conveyor{}, 1n, 1n, Game.East{}, [Game.Link{0n, 0n}]}]}) == False{} : Bool}:
  {==}

def big_side() -> {S.in_range(Game.Layout{129n, 4n, Nil{}}) == False{} : Bool}:
  {==}

# The laws at open layouts and inputs.
def round_trip(l: Game.Layout, ok: {S.in_range(l) == True{} : Bool}) ->
    {S.body(S.write(l)) == Some{l} : Answer()}:
  S.body_write(l, ok)

def named(+rest: +List<U32>) ->
    {S.body(S.tagged(3n, 3n, [B.Two{[110], [78]}], rest)) == S.body(S.tagged(3n, 3n, Nil{}, rest)) : Answer()}:
  S.body_tags(3n, 3n, [B.Two{[110], [78]}], rest, {==}, {==}, {==}, ((({==}, {==}), ({==}, {==})), Unit{}))

# The decoder before negative coordinates
# ---------------------------------------

# A copy of the earlier body, which answered None{} to every negative position,
# link target or header side. Whatever it decoded, body still decodes the same.

def old_below(b: Nat, d: Nat) -> Maybe<&2, Nat>:
  match b:
    case 0n:
      None{}
    case 1n+p:
      match d:
        case 0n:
          Some{p}
        case 1n+e:
          old_below(p, e)

def old_move(b: Nat, s: B.Signed) -> Maybe<&2, Nat>:
  match s:
    case B.Plus{d}:
      Some{Nat.add(b, d)}
    case B.Minus{d}:
      old_below(b, d)

def old_link(x: Maybe<&2, Nat>, y: Maybe<&2, Nat>) -> Maybe<&2, Game.Link>:
  match x y:
    case Some{a} Some{b}:
      Some{Game.Link{a, b}}
    case _ _:
      None{}

def old_target(x: Nat, y: Nat, p: B.Two<B.Signed>) -> Maybe<&2, Game.Link>:
  match p:
    case B.Two{dx, dy}:
      old_link(old_move(x, dx), old_move(y, dy))

def old_join(l: Maybe<&2, Game.Link>, ls: Maybe<&2, +List<Game.Link>>) -> Maybe<&2, +List<Game.Link>>:
  match l ls:
    case Some{a} Some{b}:
      Some{a <> b}
    case _ _:
      None{}

def old_targets(+x: Nat, +y: Nat, ps: +List<B.Two<B.Signed>>) -> Maybe<&2, +List<Game.Link>>:
  match ps:
    case Nil{}:
      Some{Nil{}}
    case p <> t:
      old_join(old_target(x, y, p), old_targets(x, y, t))

def old_node_links(+x: Nat, +y: Nat, c: S.Config) -> Maybe<&2, +List<Game.Link>>:
  match c:
    case S.Plain{}:
      Some{Nil{}}
    case S.World{}:
      None{}
    case S.Points{ps}:
      old_targets(x, y, ps)

def old_links_of(b: Game.Block, +x: Nat, +y: Nat, c: S.Config) -> Maybe<&2, +List<Game.Link>>:
  match b:
    case Game.Node{}:
      old_node_links(x, y, c)
    case o:
      Some{Nil{}}

# None{} rejects the file, Some{None{}} is a tile the game drops.
def old_tile_of(b: Game.Block, x: Nat, y: Nat, rot: Game.Rot, ls: Maybe<&2, +List<Game.Link>>) ->
    Maybe<&2, Maybe<&2, Game.Tile>>:
  match ls:
    case None{}:
      None{}
    case Some{l}:
      Some{Some{Game.Tile{b, x, y, rot, l}}}

def old_our_tile(+b: Game.Block, at: B.Two<B.Signed>, c: S.Config, rot: Game.Rot) ->
    Maybe<&2, Maybe<&2, Game.Tile>>:
  match at:
    case B.Two{B.Plus{+x}, B.Plus{+y}}:
      old_tile_of(b, x, y, rot, old_links_of(b, x, y, c))
    case o:
      None{}

def old_seen(k: Maybe<&2, S.Entry>, at: B.Two<B.Signed>, c: S.Config, rot: Game.Rot) ->
    Maybe<&2, Maybe<&2, Game.Tile>>:
  match k:
    case Some{S.Ours{+b}}:
      old_our_tile(b, at, c, rot)
    case Some{S.Ignored{}}:
      Some{None{}}
    case o:
      None{}

def old_tile_end(+k: Maybe<&2, S.Entry>, +at: B.Two<B.Signed>, +c: S.Config, +r: Nat, +rest: +List<U32>) ->
    B.Read(Maybe<&2, Game.Tile>):
  S.pack(Maybe<&2, Game.Tile>, old_seen(k, at, c, S.rot_of(r)), rest)

def old_tile_rot(+k: Maybe<&2, S.Entry>, +at: B.Two<B.Signed>, +c: S.Config, +rest: +List<U32>) ->
    B.Read(Maybe<&2, Game.Tile>):
  S.then(Nat, Maybe<&2, Game.Tile>, B.read_nat(1n, rest), old_tile_end(k, at, c))

def old_tile_config(+k: Maybe<&2, S.Entry>, +old: Bool, +at: B.Two<B.Signed>, +rest: +List<U32>) ->
    B.Read(Maybe<&2, Game.Tile>):
  S.then(S.Config, Maybe<&2, Game.Tile>, S.read_config(old, rest), old_tile_rot(k, at))

def old_tile_at(+table: +List<S.Entry>, +old: Bool, +i: Nat, +rest: +List<U32>) ->
    B.Read(Maybe<&2, Game.Tile>):
  S.then(B.Two<B.Signed>, Maybe<&2, Game.Tile>, B.read_point(rest), old_tile_config(S.lookup(table, i), old))

def old_read_tile(+table: +List<S.Entry>, +old: Bool, input: +List<U32>) -> B.Read(Maybe<&2, Game.Tile>):
  S.then(Nat, Maybe<&2, Game.Tile>, B.read_nat(1n, input), old_tile_at(table, old))

def old_add_tile(t: Maybe<&2, Game.Tile>, ts: +List<Game.Tile>) -> +List<Game.Tile>:
  match t:
    case None{}:
      ts
    case Some{a}:
      a <> ts

def old_put_tile(t: Maybe<&2, Game.Tile>, r: B.Read(+List<Game.Tile>)) -> B.Read(+List<Game.Tile>):
  match r:
    case None{}:
      None{}
    case Some{(ts, rest)}:
      Some{(old_add_tile(t, ts), rest)}

def old_read_tiles(n: Nat, +table: +List<S.Entry>, +old: Bool, input: +List<U32>) ->
    B.Read(+List<Game.Tile>):
  match n:
    case 0n:
      Some{(Nil{}, input)}
    case 1n+p:
      S.then(Maybe<&2, Game.Tile>, +List<Game.Tile>, old_read_tile(table, old, input),
        +t => +rest => old_put_tile(t, old_read_tiles(p, table, old, rest)))

def old_side_keep(+n: Nat, +rest: +List<U32>) -> B.Read(Nat):
  S.keep(Nat, Nat.is_le(n, Game.max_side()), n, rest)

# Negative sides are at least 32768 here. The game accepts them.
def old_read_side(input: +List<U32>) -> B.Read(Nat):
  S.then(Nat, Nat, B.read_nat(2n, input), old_side_keep)

def old_layout(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +rest: +List<U32>) -> B.Read(Game.Layout):
  Some{(Game.Layout{w, h, ts}, rest)}

def old_after_total(+w: Nat, +h: Nat, +old: Bool, +table: +List<S.Entry>, +n: Nat, +rest: +List<U32>) ->
    B.Read(Game.Layout):
  S.then(+List<Game.Tile>, Game.Layout, old_read_tiles(n, table, old, rest), old_layout(w, h))

def old_after_table(+w: Nat, +h: Nat, +old: Bool, +table: +List<S.Entry>, +rest: +List<U32>) ->
    B.Read(Game.Layout):
  S.then(Nat, Game.Layout, S.read_total(rest), old_after_total(w, h, old, table))

def old_after_tags(+w: Nat, +h: Nat, +old: Bool, +u: Unit, +rest: +List<U32>) -> B.Read(Game.Layout):
  S.then(+List<S.Entry>, Game.Layout, S.read_table(rest), old_after_table(w, h, old))

def old_after_height(+old: Bool, +w: Nat, +h: Nat, +rest: +List<U32>) -> B.Read(Game.Layout):
  S.then(Unit, Game.Layout, S.then(Nat, Unit, B.read_nat(1n, rest), S.read_tags), old_after_tags(w, h, old))

def old_after_width(+old: Bool, +w: Nat, +rest: +List<U32>) -> B.Read(Game.Layout):
  S.then(Nat, Game.Layout, old_read_side(rest), old_after_height(old, w))

def old_read_layout(+old: Bool, input: +List<U32>) -> B.Read(Game.Layout):
  S.then(Nat, Game.Layout, old_read_side(input), old_after_width(old))

def old_gate(ok: Bool, l: Game.Layout) -> Maybe<&2, Game.Layout>:
  match ok:
    case False{}:
      None{}
    case True{}:
      Some{l}

# The game never looks at leftover bytes. They only have to be bytes.
def old_finish(r: B.Read(Game.Layout)) -> Maybe<&2, Game.Layout>:
  match r:
    case None{}:
      None{}
    case Some{(l, rest)}:
      old_gate(B.all_bytes(rest), l)

# Version 1, which the game writes.
def old_body(input: +List<U32>) -> Maybe<&2, Game.Layout>:
  old_finish(old_read_layout(False{}, input))

# Version 0, which the game still reads.
def old_body_v0(input: +List<U32>) -> Maybe<&2, Game.Layout>:
  old_finish(old_read_layout(True{}, input))

def old_is_plus(s: B.Signed) -> Type:
  match s:
    case B.Plus{n}:
      Unit
    case B.Minus{n}:
      Empty

def old_plus_minus(-n: Nat, -m: Nat, e: {B.Plus{n} == B.Minus{m} : B.Signed}) -> Empty:
  %e : old_is_plus(_)
  Unit{}

def old_bump(s: B.Signed) -> B.Signed:
  match s:
    case B.Plus{n}:
      B.Plus{n}
    case B.Minus{n}:
      B.Minus{1n+n}

def old_rel_plus(b: Nat, -d: Nat) -> {S.rel(b, Nat.add(b, d)) == B.Plus{d} : B.Signed}:
  match b:
    case 0n:
      {==}
    case 1n+p:
      old_rel_plus(p, d)

def old_rel_pred(p: Nat) -> {S.rel(1n+p, p) == B.Minus{0n} : B.Signed}:
  match p:
    case 0n:
      {==}
    case 1n+q:
      old_rel_pred(q)

def old_rel_step(p: Nat, n: Nat, -d: Nat, e: {S.rel(p, n) == B.Minus{d} : B.Signed}) ->
    {S.rel(1n+p, n) == B.Minus{1n+d} : B.Signed}:
  match p:
    case 0n:
      Empty.absurd({S.rel(1n, n) == B.Minus{1n+d} : B.Signed},
        old_plus_minus(n, d, e))
    case 1n+q:
      match n:
        case 0n:
          Equal.cong(B.Signed, B.Signed, s => old_bump(s), B.Minus{q}, B.Minus{d}, e)
        case 1n+m:
          old_rel_step(q, m, d, e)

# What a moved coordinate says about the offset.
def old_Moved(b: Nat, s: B.Signed, m: Maybe<&2, Nat>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{n}:
      {S.rel(b, n) == s : B.Signed}

def old_below_step(p: Nat, -d: Nat, m: Maybe<&2, Nat>, x: old_Moved(p, B.Minus{d}, m)) ->
    old_Moved(1n+p, B.Minus{1n+d}, m):
  match m:
    case None{}:
      Unit{}
    case Some{n}:
      old_rel_step(p, n, d, x)

def old_below_back(b: Nat, d: Nat) -> old_Moved(b, B.Minus{d}, old_below(b, d)):
  match b:
    case 0n:
      Unit{}
    case 1n++p:
      match d:
        case 0n:
          old_rel_pred(p)
        case 1n++e:
          old_below_step(p, e, old_below(p, e), old_below_back(p, e))

def old_move_back(b: Nat, s: B.Signed) -> old_Moved(b, s, old_move(b, s)):
  match s:
    case B.Plus{d}:
      old_rel_plus(b, d)
    case B.Minus{d}:
      old_below_back(b, d)

def old_Aimed(+x: Nat, +y: Nat, p: B.Two<B.Signed>, m: Maybe<&2, Game.Link>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{l}:
      {S.offset(x, y, l) == p : B.Two<B.Signed>}

def old_link_back(+x: Nat, +y: Nat, +dx: B.Signed, +dy: B.Signed, a: Maybe<&2, Nat>, b: Maybe<&2, Nat>,
  ea: old_Moved(x, dx, a), eb: old_Moved(y, dy, b)) -> old_Aimed(x, y, B.Two{dx, dy}, old_link(a, b)):
  match a b:
    case None{} None{}:
      Unit{}
    case None{} Some{n}:
      Unit{}
    case Some{m} None{}:
      Unit{}
    case Some{m} Some{n}:
      %ea : {B.Two{S.rel(x, m), S.rel(y, n)} == B.Two{_, dy} : B.Two<B.Signed>}
      %eb : {B.Two{S.rel(x, m), S.rel(y, n)} == B.Two{S.rel(x, m), _} : B.Two<B.Signed>}
      {==}

def old_target_back(+x: Nat, +y: Nat, p: B.Two<B.Signed>) -> old_Aimed(x, y, p, old_target(x, y, p)):
  match p:
    case B.Two{+dx, +dy}:
      old_link_back(x, y, dx, dy, old_move(x, dx), old_move(y, dy), old_move_back(x, dx), old_move_back(y, dy))

def old_Aims(+x: Nat, +y: Nat, ps: +List<B.Two<B.Signed>>, m: Maybe<&2, +List<Game.Link>>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{ls}:
      {S.offsets(x, y, ls) == ps : +List<B.Two<B.Signed>>}

def old_join_back(+x: Nat, +y: Nat, -p: B.Two<B.Signed>, -ps: +List<B.Two<B.Signed>>,
  l: Maybe<&2, Game.Link>, ls: Maybe<&2, +List<Game.Link>>,
  a: old_Aimed(x, y, p, l), b: old_Aims(x, y, ps, ls)) -> old_Aims(x, y, p <> ps, old_join(l, ls)):
  match l ls:
    case None{} None{}:
      Unit{}
    case None{} Some{t}:
      Unit{}
    case Some{h} None{}:
      Unit{}
    case Some{h} Some{t}:
      %a : {S.offset(x, y, h) <> S.offsets(x, y, t) == _ <> ps : +List<B.Two<B.Signed>>}
      %b : {S.offset(x, y, h) <> S.offsets(x, y, t) == S.offset(x, y, h) <> _ : +List<B.Two<B.Signed>>}
      {==}

def old_targets_back(+x: Nat, +y: Nat, ps: +List<B.Two<B.Signed>>) -> old_Aims(x, y, ps, old_targets(x, y, ps)):
  match ps:
    case Nil{}:
      {==}
    case +p <> +t:
      old_join_back(x, y, p, t, old_target(x, y, p), old_targets(x, y, t), old_target_back(x, y, p),
        old_targets_back(x, y, t))

# New results against old ones: the same rest, and the old value lifted.
def Same(-T: Data, -R: Data, up: T -> R, r: B.Read(T), s: B.Read(R)) -> Type:
  match r:
    case None{}:
      Unit
    case Some{(v, rest)}:
      {s == Some{(up(v), rest)} : B.Read(R)}

def then_same(-T: Data, -R: Data, -P: Data, -Q: Data, -up: T -> R, -down: P -> Q, r: B.Read(T), -s: B.Read(R),
  -f: @+v:T -> @+rest:+List<U32> -> B.Read(P), -g: @+v:R -> @+rest:+List<U32> -> B.Read(Q),
  x: Same(T, R, up, r, s), k: @+v:T -> @+rest:+List<U32> -> Same(P, Q, down, f(v, rest), g(up(v), rest))) ->
    Same(P, Q, down, S.then(T, P, r, f), S.then(R, Q, s, g)):
  match r:
    case None{}:
      Unit{}
    case Some{(+v, +rest)}:
      %Equal.sym(B.Read(R), s, Some{(up(v), rest)}, x) :
        Same(P, Q, down, f(v, rest), S.then(R, Q, _, g))
      k(v, rest)

def same_self(-T: Data, r: B.Read(T)) -> Same(T, T, v => v, r, r):
  match r:
    case None{}:
      Unit{}
    case Some{(v, rest)}:
      {==}

def lift_seen(t: Maybe<&2, Game.Tile>) -> Maybe<&2, S.Mark>:
  match t:
    case None{}:
      None{}
    case Some{a}:
      Some{S.lift_tile(a)}

def SeenSame(+r: +List<U32>, a: Maybe<&2, Maybe<&2, Game.Tile>>, b: Maybe<&2, Maybe<&2, S.Mark>>) -> Type:
  Same(Maybe<&2, Game.Tile>, Maybe<&2, S.Mark>, lift_seen,
    S.pack(Maybe<&2, Game.Tile>, a, r), S.pack(Maybe<&2, S.Mark>, b, r))

def node_same(+x: Nat, +y: Nat, +rot: Game.Rot, +ps: +List<B.Two<B.Signed>>, -r: +List<U32>,
  m: Maybe<&2, +List<Game.Link>>, back: old_Aims(x, y, ps, m)) ->
    SeenSame(r, old_tile_of(Game.Node{}, x, y, rot, m), Some{Some{S.Mark{Game.Node{}, B.Two{B.Plus{x}, B.Plus{y}}, rot, ps}}}):
  match m:
    case None{}:
      Unit{}
    case Some{+ls}:
      %back : {Some{(Some{S.Mark{Game.Node{}, B.Two{B.Plus{x}, B.Plus{y}}, rot, _}}, r)} ==
        Some{(Some{S.Mark{Game.Node{}, B.Two{B.Plus{x}, B.Plus{y}}, rot, S.offsets(x, y, ls)}}, r)} :
          B.Read(Maybe<&2, S.Mark>)}
      {==}

def tile_same(b: Game.Block, +x: Nat, +y: Nat, c: S.Config, +rot: Game.Rot, -r: +List<U32>) ->
    SeenSame(r, old_tile_of(b, x, y, rot, old_links_of(b, x, y, c)),
      S.mark_of(b, B.Two{B.Plus{x}, B.Plus{y}}, rot, S.links_of(b, c))):
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      match c:
        case S.Plain{}:
          {==}
        case S.World{}:
          Unit{}
        case S.Points{+ps}:
          node_same(x, y, rot, ps, r, old_targets(x, y, ps), old_targets_back(x, y, ps))

def seen_same(k: Maybe<&2, S.Entry>, at: B.Two<B.Signed>, +c: S.Config, +rot: Game.Rot, -r: +List<U32>) ->
    SeenSame(r, old_seen(k, at, c, rot), S.seen(k, at, c, rot)):
  match k:
    case None{}:
      Unit{}
    case Some{S.Ignored{}}:
      {==}
    case Some{S.Other{}}:
      Unit{}
    case Some{S.Ours{+b}}:
      match at:
        case B.Two{B.Plus{+x}, B.Plus{+y}}:
          tile_same(b, x, y, c, rot, r)
        case B.Two{B.Plus{x}, B.Minus{y}}:
          Unit{}
        case B.Two{B.Minus{x}, B.Plus{y}}:
          Unit{}
        case B.Two{B.Minus{x}, B.Minus{y}}:
          Unit{}

def read_tile_same(+tab: +List<S.Entry>, +old: Bool, +input: +List<U32>) ->
    Same(Maybe<&2, Game.Tile>, Maybe<&2, S.Mark>, lift_seen, old_read_tile(tab, old, input), S.read_tile(tab, old, input)):
  -T = Maybe<&2, Game.Tile>
  -M = Maybe<&2, S.Mark>
  then_same(Nat, Nat, T, M, v => v, lift_seen, B.read_nat(1n, input), B.read_nat(1n, input),
    old_tile_at(tab, old), S.tile_at(tab, old), same_self(Nat, B.read_nat(1n, input)),
    +i => +r1 => then_same(B.Two<B.Signed>, B.Two<B.Signed>, T, M, v => v, lift_seen,
      B.read_point(r1), B.read_point(r1), old_tile_config(S.lookup(tab, i), old), S.tile_config(S.lookup(tab, i), old),
      same_self(B.Two<B.Signed>, B.read_point(r1)),
      +at => +r2 => then_same(S.Config, S.Config, T, M, v => v, lift_seen,
        S.read_config(old, r2), S.read_config(old, r2), old_tile_rot(S.lookup(tab, i), at), S.tile_rot(S.lookup(tab, i), at),
        same_self(S.Config, S.read_config(old, r2)),
        +c => +r3 => then_same(Nat, Nat, T, M, v => v, lift_seen,
          B.read_nat(1n, r3), B.read_nat(1n, r3), old_tile_end(S.lookup(tab, i), at, c), S.tile_end(S.lookup(tab, i), at, c),
          same_self(Nat, B.read_nat(1n, r3)),
          +r => +r4 => seen_same(S.lookup(tab, i), at, c, S.rot_of(r), r4)))))

def put_same(t: Maybe<&2, Game.Tile>, r: B.Read(+List<Game.Tile>), -s: B.Read(+List<S.Mark>),
  x: Same(+List<Game.Tile>, +List<S.Mark>, S.lift_tiles, r, s)) ->
    Same(+List<Game.Tile>, +List<S.Mark>, S.lift_tiles, old_put_tile(t, r), S.put_mark(lift_seen(t), s)):
  match t r:
    case None{} None{}:
      Unit{}
    case Some{a} None{}:
      Unit{}
    case None{} Some{(+ts, +rest)}:
      %Equal.sym(B.Read(+List<S.Mark>), s, Some{(S.lift_tiles(ts), rest)}, x) :
        {S.put_mark(None{}, _) == Some{(S.lift_tiles(ts), rest)} : B.Read(+List<S.Mark>)}
      {==}
    case Some{+a} Some{(+ts, +rest)}:
      %Equal.sym(B.Read(+List<S.Mark>), s, Some{(S.lift_tiles(ts), rest)}, x) :
        {S.put_mark(Some{S.lift_tile(a)}, _) == Some{(S.lift_tile(a) <> S.lift_tiles(ts), rest)} : B.Read(+List<S.Mark>)}
      {==}

def tiles_same(n: Nat, +tab: +List<S.Entry>, +old: Bool, +input: +List<U32>) ->
    Same(+List<Game.Tile>, +List<S.Mark>, S.lift_tiles, old_read_tiles(n, tab, old, input), S.read_tiles(n, tab, old, input)):
  match n:
    case 0n:
      {==}
    case 1n++p:
      then_same(Maybe<&2, Game.Tile>, Maybe<&2, S.Mark>, +List<Game.Tile>, +List<S.Mark>, lift_seen, S.lift_tiles,
        old_read_tile(tab, old, input), S.read_tile(tab, old, input),
        +t => +rest => old_put_tile(t, old_read_tiles(p, tab, old, rest)),
        +m => +rest => S.put_mark(m, S.read_tiles(p, tab, old, rest)), read_tile_same(tab, old, input),
        +t => +rest => put_same(t, old_read_tiles(p, tab, old, rest), S.read_tiles(p, tab, old, rest),
          tiles_same(p, tab, old, rest)))

def keep_same(ok: Bool, +n: Nat, +rest: +List<U32>, e: {Nat.is_le(n, 128n) == ok : Bool}) ->
    Same(Nat, Nat, v => v, S.keep(Nat, ok, n, rest), S.side_keep(n, rest)):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      +le = {e : {Nat.is_le(n, 128n) == True{} : Bool}}
      %Equal.sym(Nat, S.side(n), n, S.short_side(n, le)) : {S.side_end(_, rest) == Some{(n, rest)} : B.Read(Nat)}
      %Equal.sym(Bool, Nat.is_le(n, 128n), True{}, le) : {S.keep(Nat, _, n, rest) == Some{(n, rest)} : B.Read(Nat)}
      {==}

def side_same(+input: +List<U32>) -> Same(Nat, Nat, v => v, old_read_side(input), S.read_side(input)):
  then_same(Nat, Nat, Nat, Nat, v => v, v => v, B.read_nat(2n, input), B.read_nat(2n, input), old_side_keep, S.side_keep,
    same_self(Nat, B.read_nat(2n, input)), +n => +rest => keep_same(Nat.is_le(n, 128n), n, rest, {==}))

def main_same(+w: Nat, +h: Nat, +old: Bool, +input: +List<U32>) ->
    Same(Game.Layout, S.Print, S.lift, old_after_height(old, w, h, input), S.after_height(old, w, h, input)):
  +r = S.then(Nat, Unit, B.read_nat(1n, input), S.read_tags)
  then_same(Unit, Unit, Game.Layout, S.Print, v => v, S.lift, r, r, old_after_tags(w, h, old), S.after_tags(w, h, old),
    same_self(Unit, r),
    +u => +r1 => then_same(+List<S.Entry>, +List<S.Entry>, Game.Layout, S.Print, v => v, S.lift,
      S.read_table(r1), S.read_table(r1), old_after_table(w, h, old), S.after_table(w, h, old),
      same_self(+List<S.Entry>, S.read_table(r1)),
      +tab => +r2 => then_same(Nat, Nat, Game.Layout, S.Print, v => v, S.lift,
        S.read_total(r2), S.read_total(r2), old_after_total(w, h, old, tab), S.after_total(w, h, old, tab),
        same_self(Nat, S.read_total(r2)),
        +n => +r3 => then_same(+List<Game.Tile>, +List<S.Mark>, Game.Layout, S.Print, S.lift_tiles, S.lift,
          old_read_tiles(n, tab, old, r3), S.read_tiles(n, tab, old, r3), old_layout(w, h), S.print(w, h),
          tiles_same(n, tab, old, r3), +ts => +r4 => {==}))))

def all_same(+old: Bool, +input: +List<U32>) ->
    Same(Game.Layout, S.Print, S.lift, old_read_layout(old, input), S.read_all(old, input)):
  then_same(Nat, Nat, Game.Layout, S.Print, v => v, S.lift, old_read_side(input), S.read_side(input),
    old_after_width(old), S.after_width(old), side_same(input),
    +w => +r1 => then_same(Nat, Nat, Game.Layout, S.Print, v => v, S.lift, old_read_side(r1), S.read_side(r1),
      old_after_height(old, w), S.after_height(old, w), side_same(r1),
      +h => +r2 => main_same(w, h, old, r2)))

def Kept(old: Maybe<&2, Game.Layout>, new: Maybe<&2, Game.Layout>) -> Type:
  match old:
    case None{}:
      Unit
    case Some{l}:
      {new == Some{l} : Maybe<&2, Game.Layout>}

def gate_kept(ok: Bool, +l: Game.Layout) -> Kept(old_gate(ok, l), S.settled(S.gate(ok, S.lift(l)))):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      Equal.cong(Game.Layout, Maybe<&2, Game.Layout>, k => Some{k}, S.settle(S.lift(l)), l, S.settle_lift(l))

def finish_kept(r: B.Read(Game.Layout), -s: B.Read(S.Print), x: Same(Game.Layout, S.Print, S.lift, r, s)) ->
    Kept(old_finish(r), S.settled(S.finish(s))):
  match r:
    case None{}:
      Unit{}
    case Some{(+l, +rest)}:
      %Equal.sym(B.Read(S.Print), s, Some{(S.lift(l), rest)}, x) :
        Kept(old_gate(B.all_bytes(rest), l), S.settled(S.finish(_)))
      gate_kept(B.all_bytes(rest), l)

law unchanged:
  for +input: +List<U32>
  for +l: Game.Layout
  for e: {old_body(input) == Some{l} : Answer()}
  {S.body(input) == Some{l} : Answer()}

def unchanged(input, l, e):
  %e : Kept(_, S.body(input))
  finish_kept(old_read_layout(False{}, input), S.read_all(False{}, input), all_same(False{}, input))

law unchanged_v0:
  for +input: +List<U32>
  for +l: Game.Layout
  for e: {old_body_v0(input) == Some{l} : Answer()}
  {S.body_v0(input) == Some{l} : Answer()}

def unchanged_v0(input, l, e):
  %e : Kept(_, S.body_v0(input))
  finish_kept(old_read_layout(True{}, input), S.read_all(True{}, input), all_same(True{}, input))
