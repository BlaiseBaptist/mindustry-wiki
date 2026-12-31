import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./PasteCrowd.bend as Cr
import ./PasteFour.bend as Four
import ./PasteGame.bend as G
import ./PasteOne.bend as One
import ./PastePower.bend as Po
import ./PasteThree.bend as Three
import ./PasteTwo.bend as Two

# The 4x2, 2x6, 6x3 and 6x4 pasted next to any other blocks: more, of any kind,
# number and place, nodes and batteries included, built before or in between.
# If the print's node is finished last, as the game queues it, every tile of the
# print stands as in the file, its links included. So Rule.works says of what
# stands what it says of the file.

# ts with the links xs on its node; xs are places in ws.
def linked(ts: +List<B.Tile>, +ws: +List<B.Tile>, +xs: +List<Nat>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      G.with_links(t, G.places_of(xs, ws)) <> linked(r, ws, xs)

# ---- 4x2 ----

def one_file(+more: +List<B.Tile>, +rs: +List<B.Row>, +e: {B.row_at(rs, 4n) == Cr.ends([0n], Nil{}) : +List<Nat>}) -> {G.rewired(One.one_tiles(), 0n, List.append(&2, B.Tile, One.one_tiles(), more), rs) == One.one_tiles() : +List<B.Tile>}:
  %Equal.sym(+List<Nat>, B.row_at(rs, 4n), Cr.ends([0n], Nil{}), e) : {linked(One.one_tiles(), List.append(&2, B.Tile, One.one_tiles(), more), _) == One.one_tiles() : +List<B.Tile>}
  {==}

law one_near:
  for +more: +List<B.Tile>
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +od: M.Yes(Cr.others(order, B.tlen(List.append(&2, B.Tile, One.one_tiles(), more)), 4n))
  for +na: M.Yes(Po.has_all([0n], order))
  {G.rewired(One.one_tiles(), 0n, List.append(&2, B.Tile, One.one_tiles(), more), G.links_made(List.append(&2, Nat, order, [4n]), ties, List.append(&2, B.Tile, One.one_tiles(), more))) == One.one_tiles() : +List<B.Tile>}

def one_near(more, order, ties, od, na):
  one_file(more, G.links_made(List.append(&2, Nat, order, [4n]), ties, List.append(&2, B.Tile, One.one_tiles(), more)), Cr.crowded(order, ties, List.append(&2, B.Tile, One.one_tiles(), more), 4n, [Game.Link{1n, 0n}], [0n], {==}, {==}, {==}, {==}, {==}, od, na))

# ---- 2x6 ----

def two_file(+more: +List<B.Tile>, +rs: +List<B.Row>, +e: {B.row_at(rs, 5n) == Cr.ends([0n], Nil{}) : +List<Nat>}) -> {G.rewired(Two.two_tiles(), 0n, List.append(&2, B.Tile, Two.two_tiles(), more), rs) == Two.two_tiles() : +List<B.Tile>}:
  %Equal.sym(+List<Nat>, B.row_at(rs, 5n), Cr.ends([0n], Nil{}), e) : {linked(Two.two_tiles(), List.append(&2, B.Tile, Two.two_tiles(), more), _) == Two.two_tiles() : +List<B.Tile>}
  {==}

law two_near:
  for +more: +List<B.Tile>
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +od: M.Yes(Cr.others(order, B.tlen(List.append(&2, B.Tile, Two.two_tiles(), more)), 5n))
  for +na: M.Yes(Po.has_all([0n], order))
  {G.rewired(Two.two_tiles(), 0n, List.append(&2, B.Tile, Two.two_tiles(), more), G.links_made(List.append(&2, Nat, order, [5n]), ties, List.append(&2, B.Tile, Two.two_tiles(), more))) == Two.two_tiles() : +List<B.Tile>}

def two_near(more, order, ties, od, na):
  two_file(more, G.links_made(List.append(&2, Nat, order, [5n]), ties, List.append(&2, B.Tile, Two.two_tiles(), more)), Cr.crowded(order, ties, List.append(&2, B.Tile, Two.two_tiles(), more), 5n, [Game.Link{0n, 0n}], [0n], {==}, {==}, {==}, {==}, {==}, od, na))

# ---- 6x3 ----

def three_file(+more: +List<B.Tile>, +rs: +List<B.Row>, +e: {B.row_at(rs, 5n) == Cr.ends([3n, 4n], Nil{}) : +List<Nat>}) -> {G.rewired(Three.three_tiles(), 0n, List.append(&2, B.Tile, Three.three_tiles(), more), rs) == Three.three_tiles() : +List<B.Tile>}:
  %Equal.sym(+List<Nat>, B.row_at(rs, 5n), Cr.ends([3n, 4n], Nil{}), e) : {linked(Three.three_tiles(), List.append(&2, B.Tile, Three.three_tiles(), more), _) == Three.three_tiles() : +List<B.Tile>}
  {==}

law three_near:
  for +more: +List<B.Tile>
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +od: M.Yes(Cr.others(order, B.tlen(List.append(&2, B.Tile, Three.three_tiles(), more)), 5n))
  for +na: M.Yes(Po.has_all([3n, 4n], order))
  {G.rewired(Three.three_tiles(), 0n, List.append(&2, B.Tile, Three.three_tiles(), more), G.links_made(List.append(&2, Nat, order, [5n]), ties, List.append(&2, B.Tile, Three.three_tiles(), more))) == Three.three_tiles() : +List<B.Tile>}

def three_near(more, order, ties, od, na):
  three_file(more, G.links_made(List.append(&2, Nat, order, [5n]), ties, List.append(&2, B.Tile, Three.three_tiles(), more)), Cr.crowded(order, ties, List.append(&2, B.Tile, Three.three_tiles(), more), 5n, [Game.Link{4n, 0n}, Game.Link{2n, 1n}], [3n, 4n], {==}, {==}, {==}, {==}, {==}, od, na))

# ---- 6x4 ----

def four_file(+more: +List<B.Tile>, +rs: +List<B.Row>, +e: {B.row_at(rs, 10n) == Cr.ends([0n, 2n, 3n], Nil{}) : +List<Nat>}) -> {G.rewired(Four.four_tiles(), 0n, List.append(&2, B.Tile, Four.four_tiles(), more), rs) == Four.four_tiles() : +List<B.Tile>}:
  %Equal.sym(+List<Nat>, B.row_at(rs, 10n), Cr.ends([0n, 2n, 3n], Nil{}), e) : {linked(Four.four_tiles(), List.append(&2, B.Tile, Four.four_tiles(), more), _) == Four.four_tiles() : +List<B.Tile>}
  {==}

law four_near:
  for +more: +List<B.Tile>
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +od: M.Yes(Cr.others(order, B.tlen(List.append(&2, B.Tile, Four.four_tiles(), more)), 10n))
  for +na: M.Yes(Po.has_all([0n, 2n, 3n], order))
  {G.rewired(Four.four_tiles(), 0n, List.append(&2, B.Tile, Four.four_tiles(), more), G.links_made(List.append(&2, Nat, order, [10n]), ties, List.append(&2, B.Tile, Four.four_tiles(), more))) == Four.four_tiles() : +List<B.Tile>}

def four_near(more, order, ties, od, na):
  four_file(more, G.links_made(List.append(&2, Nat, order, [10n]), ties, List.append(&2, B.Tile, Four.four_tiles(), more)), Cr.crowded(order, ties, List.append(&2, B.Tile, Four.four_tiles(), more), 10n, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}], [0n, 2n, 3n], {==}, {==}, {==}, {==}, {==}, od, na))
