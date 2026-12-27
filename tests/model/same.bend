import Base
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Msch.bend as Msch
import ../../model/Place.bend as P
import ../../model/Rate.bend as R
import ../../model/Runs.bend as Runs
import ../../model/Same.bend as S

def smelter(x: Nat, y: Nat) -> Game.Tile:
  Game.Tile{Game.Smelter{}, x, y, Game.East{}, Nil{}}

def belt(x: Nat, y: Nat) -> Game.Tile:
  Game.Tile{Game.Conveyor{}, x, y, Game.East{}, Nil{}}

def node(x: Nat, y: Nat, ls: +List<Game.Link>) -> Game.Tile:
  Game.Tile{Game.Node{}, x, y, Game.East{}, ls}

def power(+l: Game.Layout) -> M.Power:
  M.grid(P.tiles(l), P.tiles(l))

def lit(+l: Game.Layout, +x: Nat, +y: Nat) -> Bool:
  M.powered(power(l), x, y)

# Both laws in a row: every rival has a normal, simple twin that serves too.
def twin(+q: R.Request, +l: Game.Layout, +n: Nat, e: {Msch.valid(l) == True{} : Bool}, runs: Runs.runs(q, l, n)) ->
    Runs.runs(q, S.simple(Msch.norm(l)), n):
  S.simple_runs(q, Msch.norm(l), n, S.keep_runs(q, l, n, e, runs))

# Links
# -----

# The node touches the smelter, so its link goes.
def print4x2(ls: +List<Game.Link>) -> Game.Layout:
  Game.Layout{4n, 2n, [smelter(1n, 0n), belt(0n, 0n), belt(0n, 1n), belt(3n, 0n), node(3n, 1n, ls)]}

def touching() -> {S.simple(print4x2([Game.Link{1n, 0n}])) == print4x2([]) : Game.Layout}:
  {==}

# Two smelters out of the node's touch.
def pair(ls: +List<Game.Link>) -> Game.Layout:
  Game.Layout{6n, 2n, [smelter(0n, 0n), smelter(2n, 0n), belt(4n, 0n), node(5n, 0n, ls)]}

# Links to a belt, to nothing and past the edge do nothing. The first smelter is
# linked twice by its corner, so it is off. The second ends up on.
def messy() -> {S.simple(pair([Game.Link{4n, 0n}, Game.Link{3n, 1n}, Game.Link{0n, 0n}, Game.Link{0n, 0n}, Game.Link{2n, 0n}, Game.Link{90n, 5n},
  Game.Link{2n, 1n}])) == pair([Game.Link{2n, 0n}]) : Game.Layout}:
  {==}

# A second link to another of its cells changes nothing.
def twice() -> {S.simple(pair([Game.Link{3n, 0n}, Game.Link{3n, 0n}])) == pair([Game.Link{2n, 0n}]) : Game.Layout}:
  {==}

def reordered() -> {S.simple(pair([Game.Link{2n, 0n}, Game.Link{0n, 0n}])) == pair([Game.Link{0n, 0n}, Game.Link{2n, 0n}]) : Game.Layout}:
  {==}

def none() -> {S.simple(pair([Game.Link{0n, 0n}, Game.Link{0n, 0n}])) == pair([]) : Game.Layout}:
  {==}

# Dropping the link of a smelter that needs it is not harmless.
def needs_link() -> {S.want(power(pair([Game.Link{0n, 0n}])), 0n, 0n) == True{} : Bool}:
  {==}

def dark() -> {lit(pair([]), 0n, 0n) == False{} : Bool}:
  {==}

def far(ls: +List<Game.Link>) -> Game.Layout:
  Game.Layout{20n, 2n, [smelter(0n, 0n), node(19n, 0n, ls)]}

def out_of_range() -> {S.simple(far([Game.Link{0n, 0n}])) == far([]) : Game.Layout}:
  {==}

# Nine links and ten
# ------------------

def ten(ls: +List<Game.Link>) -> Game.Layout:
  Game.Layout{10n, 6n, [smelter(0n, 0n), smelter(2n, 0n), smelter(4n, 0n), smelter(6n, 0n), smelter(8n, 0n), smelter(0n, 2n), smelter(2n, 2n),
    smelter(4n, 2n), smelter(6n, 2n), smelter(8n, 2n), node(5n, 5n, ls)]}

def nine() -> +List<Game.Link>:
  [Game.Link{0n, 0n}, Game.Link{2n, 0n}, Game.Link{4n, 0n}, Game.Link{6n, 0n}, Game.Link{8n, 0n}, Game.Link{0n, 2n}, Game.Link{2n, 2n},
    Game.Link{4n, 2n}, Game.Link{6n, 2n}]

def nine_stay() -> {S.simple(ten(nine())) == ten(nine()) : Game.Layout}:
  {==}

def nine_lit() -> {lit(ten(nine()), 6n, 2n) == True{} : Bool}:
  {==}

# The tenth link takes the slot of the grid, and every smelter goes dark.
def ten_dark() -> {power(ten(Game.Link{8n, 2n} <> nine())) == M.Off{} : M.Power}:
  {==}

def ten_none() -> {S.simple(ten(Game.Link{8n, 2n} <> nine())) == ten([]) : Game.Layout}:
  {==}

# Several nodes
# -------------

# The trial accepts one node only. Every node gets the links of the first.
def nodes(ls: +List<Game.Link>, ks: +List<Game.Link>) -> Game.Layout:
  Game.Layout{8n, 2n, [smelter(0n, 0n), smelter(2n, 0n), node(5n, 0n, ls), node(7n, 0n, ks)]}

def shared() -> {S.simple(nodes([Game.Link{1n, 0n}], [Game.Link{2n, 0n}])) == nodes([Game.Link{0n, 0n}], [Game.Link{0n, 0n}]) : Game.Layout}:
  {==}

def refused() -> {M.trial(nodes([Game.Link{1n, 0n}], [])) == False{} : Bool}:
  {==}

# What stays
# ----------

def is_normal() -> {Msch.normal(pair([Game.Link{3n, 0n}, Game.Link{3n, 0n}])) == True{} : Bool}:
  {==}

def still_normal() -> {Msch.normal(S.simple(pair([Game.Link{3n, 0n}, Game.Link{3n, 0n}]))) == True{} : Bool}:
  S.simple_normal(pair([Game.Link{3n, 0n}, Game.Link{3n, 0n}]), is_normal())

def at_most_nine() -> {Nat.is_le(S.many(S.needed(ten(nine()))), 9n) == True{} : Bool}:
  S.needed_few(ten(nine()), {==})

# Norm keeps a print's power: a dead link goes, a doubled one stays.
def away() -> Game.Layout:
  Game.Layout{9n, 5n, [smelter(3n, 3n), node(8n, 3n, [Game.Link{4n, 3n}, Game.Link{0n, 0n}, Game.Link{4n, 3n}])]}

def away_norm() -> {Msch.norm(away()) == Game.Layout{6n, 2n, [smelter(0n, 0n), node(5n, 0n, [Game.Link{1n, 0n}, Game.Link{1n, 0n}])]} : Game.Layout}:
  {==}

def away_on() -> {lit(away(), 3n, 3n) == True{} : Bool}:
  {==}

def norm_on() -> {lit(Msch.norm(away()), 0n, 0n) == True{} : Bool}:
  {==}

def away_twin() -> {S.simple(Msch.norm(away())) == Game.Layout{6n, 2n, [smelter(0n, 0n), node(5n, 0n, [Game.Link{0n, 0n}])]} : Game.Layout}:
  {==}
