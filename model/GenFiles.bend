import Base
import ../Objective.bend as Obj
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenFile.bend as Fl
import ./GenGenerate.bend as Gen
import ./GenLaw.bend as L
import ./GenPlace.bend as S
import ./Ports.bend as P
import ./Zlib.bend as Z

# The best answer as a blueprint file, for any recipe: Files.bend and the last
# part of RuleFiles.bend about GenLaw.works. For each recipe the only thing to
# give is what GenBest gives (Best, or Least for the cost): then the file of that
# print reads back, by GenFile.decode, as a print that meets GenLaw.works, and no
# file in any number of copies scores better.
#
# A file holds blocks, positions, rotations, settings and links. Which edge blocks
# are inlets or outlets, which items arrive there at which rates, which nodes the
# player joins to the grid and how many copies to paste stands beside the bytes:
# in the answer as a part of it, and in a rival it may be anything.
#
# What a file is worth is what a paste of it builds (GenPlace.built). As in
# GenPlace, the power links the game adds by itself aren't in that, and a file
# with a block that GenBlocks doesn't have (another recipe's maker, a pipe, a
# wall) counts for nothing.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- From a file's layout to a print of the recipe, and back ----

# The place of a crafter in explore/facts/facts.json, which is its Maker's name.
def craft_of(k: Fl.Piece) -> Maybe<&2, Nat>:
  match k:
    case Fl.GraphitePress{}:
      Some{0n}
    case Fl.MultiPress{}:
      Some{1n}
    case Fl.SiliconSmelter{}:
      Some{2n}
    case Fl.SiliconCrucible{}:
      Some{3n}
    case Fl.Kiln{}:
      Some{4n}
    case Fl.PlastaniumCompressor{}:
      Some{5n}
    case Fl.PhaseWeaver{}:
      Some{6n}
    case Fl.SurgeSmelter{}:
      Some{7n}
    case Fl.CryofluidMixer{}:
      Some{8n}
    case Fl.PyratiteMixer{}:
      Some{9n}
    case Fl.BlastMixer{}:
      Some{10n}
    case Fl.Melter{}:
      Some{11n}
    case Fl.Separator{}:
      Some{12n}
    case Fl.Disassembler{}:
      Some{13n}
    case Fl.SporePress{}:
      Some{14n}
    case Fl.Pulverizer{}:
      Some{15n}
    case Fl.CoalCentrifuge{}:
      Some{16n}
    case Fl.Incinerator{}:
      Some{17n}
    case Fl.Cultivator{}:
      Some{18n}
    case o:
      None{}

def moves_of(k: Fl.Piece) -> Maybe<&2, G.Block>:
  match k:
    case Fl.PowerNode{}:
      Some{G.Node{}}
    case Fl.PowerNodeLarge{}:
      Some{G.Large{}}
    case Fl.Conveyor{}:
      Some{G.Conveyor{}}
    case Fl.TitaniumConveyor{}:
      Some{G.Titanium{}}
    case Fl.ArmoredConveyor{}:
      Some{G.Armored{}}
    case Fl.PlastaniumConveyor{}:
      Some{G.Plastanium{}}
    case Fl.Junction{}:
      Some{G.Junction{}}
    case Fl.BridgeConveyor{}:
      Some{G.Bridge{}}
    case Fl.PhaseConveyor{}:
      Some{G.Phase{}}
    case Fl.Sorter{}:
      Some{G.Sorter{}}
    case Fl.InvertedSorter{}:
      Some{G.Inverted{}}
    case Fl.Router{}:
      Some{G.Router{}}
    case Fl.Distributor{}:
      Some{G.Distributor{}}
    case Fl.OverflowGate{}:
      Some{G.Overflow{}}
    case Fl.UnderflowGate{}:
      Some{G.Underflow{}}
    case Fl.Unloader{}:
      Some{G.Unloader{}}
    case Fl.MassDriver{}:
      Some{G.Driver{}}
    case o:
      None{}

def maker_or(yes: Bool, k: G.Maker, rest: Maybe<&2, G.Block>) -> Maybe<&2, G.Block>:
  match yes:
    case True{}:
      Some{G.Factory{k}}
    case False{}:
      rest

# The recipe's maker with this name and size.
def maker_in(ks: +List<G.Maker>, +name: Nat, +side: Nat) -> Maybe<&2, G.Block>:
  match ks:
    case Nil{}:
      None{}
    case Con{+k, r}:
      maker_or(Bool.and(Nat.is_eq(G.name_of(k), name), Nat.is_eq(G.maker_size(k), side)), k, maker_in(r, name, side))

def made_by(m: Maybe<&2, Nat>, +ks: +List<G.Maker>, +k: Fl.Piece) -> Maybe<&2, G.Block>:
  match m:
    case Some{n}:
      maker_in(ks, n, Fl.size(k))
    case None{}:
      moves_of(k)

def block_for(+rec: G.Recipe, +k: Fl.Piece) -> Maybe<&2, G.Block>:
  made_by(craft_of(k), G.makers_of(rec), k)

def found_or(yes: Bool, i: Nat, rest: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match yes:
    case True{}:
      Some{i}
    case False{}:
      rest

# The place of an item in the recipe's list.
def item_in(ids: +List<Nat>, +i: Nat, +id: Nat) -> Maybe<&2, Nat>:
  match ids:
    case Nil{}:
      None{}
    case Con{x, r}:
      found_or(Nat.is_eq(x, id), i, item_in(r, 1n+i, id))

def is_unloader(k: Fl.Piece) -> Bool:
  match k:
    case Fl.Unloader{}:
      True{}
    case o:
      False{}

def strange(unloads: Bool) -> Maybe<&2, Maybe<&2, Nat>>:
  match unloads:
    case True{}:
      None{}
    case False{}:
      Some{None{}}

def known_or(m: Maybe<&2, Nat>, unloads: Bool) -> Maybe<&2, Maybe<&2, Nat>>:
  match m:
    case Some{i}:
      Some{Some{i}}
    case None{}:
      strange(unloads)

# A setting: None{} refuses the file. A sorter set to an item the recipe doesn't
# have matches nothing in the print, as an unset one does; an unloader set to one
# can't be said by a G.Tile.
def setting(+ids: +List<Nat>, i: Maybe<&2, Nat>, +unloads: Bool) -> Maybe<&2, Maybe<&2, Nat>>:
  match i:
    case None{}:
      Some{None{}}
    case Some{id}:
      known_or(item_in(ids, 0n, id), unloads)

def tile_with(b: Maybe<&2, G.Block>, i: Maybe<&2, Maybe<&2, Nat>>, x: Nat, y: Nat, rot: Game.Rot, to: Maybe<&2, Game.Link>, ls: +List<Game.Link>) -> Maybe<&2, G.Tile>:
  match b i:
    case Some{k} Some{j}:
      Some{G.Tile{k, x, y, rot, j, to, ls}}
    case Some{k} None{}:
      None{}
    case None{} _:
      None{}

def tile_of(+rec: G.Recipe, t: Fl.Tile) -> Maybe<&2, G.Tile>:
  match t:
    case Fl.Tile{+k, x, y, rot, i, to, ls}:
      tile_with(block_for(rec, k), setting(G.recipe_items(rec), i, is_unloader(k)), x, y, rot, to, ls)

def put_tile(m: Maybe<&2, G.Tile>, r: Maybe<&2, +List<G.Tile>>) -> Maybe<&2, +List<G.Tile>>:
  match m r:
    case Some{t} Some{ts}:
      Some{t <> ts}
    case Some{t} None{}:
      None{}
    case None{} _:
      None{}

def tiles_of(+rec: G.Recipe, ts: +List<Fl.Tile>) -> Maybe<&2, +List<G.Tile>>:
  match ts:
    case Nil{}:
      Some{Nil{}}
    case Con{t, r}:
      put_tile(tile_of(rec, t), tiles_of(rec, r))

def boxed(w: Nat, h: Nat, m: Maybe<&2, +List<G.Tile>>) -> Maybe<&2, G.Layout>:
  match m:
    case None{}:
      None{}
    case Some{ts}:
      Some{G.Layout{w, h, ts}}

def print_of(+rec: G.Recipe, l: Fl.Layout) -> Maybe<&2, G.Layout>:
  match l:
    case Fl.Layout{w, h, ts}:
      boxed(w, h, tiles_of(rec, ts))

def print_in(+rec: G.Recipe, m: Fl.Print()) -> Maybe<&2, G.Layout>:
  match m:
    case None{}:
      None{}
    case Some{l}:
      print_of(rec, l)

# What a file holds, for this recipe.
def read(+rec: G.Recipe, xs: +List<U32>) -> Maybe<&2, G.Layout>:
  print_in(rec, Fl.decode(xs))

def crafter(n: Nat) -> Fl.Piece:
  match n:
    case 0n:
      Fl.GraphitePress{}
    case 1n:
      Fl.MultiPress{}
    case 2n:
      Fl.SiliconSmelter{}
    case 3n:
      Fl.SiliconCrucible{}
    case 4n:
      Fl.Kiln{}
    case 5n:
      Fl.PlastaniumCompressor{}
    case 6n:
      Fl.PhaseWeaver{}
    case 7n:
      Fl.SurgeSmelter{}
    case 8n:
      Fl.CryofluidMixer{}
    case 9n:
      Fl.PyratiteMixer{}
    case 10n:
      Fl.BlastMixer{}
    case 11n:
      Fl.Melter{}
    case 12n:
      Fl.Separator{}
    case 13n:
      Fl.Disassembler{}
    case 14n:
      Fl.SporePress{}
    case 15n:
      Fl.Pulverizer{}
    case 16n:
      Fl.CoalCentrifuge{}
    case 17n:
      Fl.Incinerator{}
    case o:
      Fl.Cultivator{}

# A Void has no file; any piece will do, since it doesn't read back as a Void.
def piece_of(b: G.Block) -> Fl.Piece:
  match b:
    case G.Factory{k}:
      crafter(G.name_of(k))
    case G.Node{}:
      Fl.PowerNode{}
    case G.Large{}:
      Fl.PowerNodeLarge{}
    case G.Conveyor{}:
      Fl.Conveyor{}
    case G.Titanium{}:
      Fl.TitaniumConveyor{}
    case G.Armored{}:
      Fl.ArmoredConveyor{}
    case G.Plastanium{}:
      Fl.PlastaniumConveyor{}
    case G.Junction{}:
      Fl.Junction{}
    case G.Bridge{}:
      Fl.BridgeConveyor{}
    case G.Phase{}:
      Fl.PhaseConveyor{}
    case G.Sorter{}:
      Fl.Sorter{}
    case G.Inverted{}:
      Fl.InvertedSorter{}
    case G.Router{}:
      Fl.Router{}
    case G.Distributor{}:
      Fl.Distributor{}
    case G.Overflow{}:
      Fl.OverflowGate{}
    case G.Underflow{}:
      Fl.UnderflowGate{}
    case G.Unloader{}:
      Fl.Unloader{}
    case G.Driver{}:
      Fl.MassDriver{}
    case G.Void{}:
      Fl.Incinerator{}

def id_for(+ids: +List<Nat>, i: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match i:
    case None{}:
      None{}
    case Some{j}:
      Some{G.nth0(ids, j)}

# A bridge without a link is written with one to a place 200 tiles up, further
# than any bridge or print reaches. If the file said nothing, the game would link
# it to the next bridge the player builds (ItemBridge.playerPlaced).
def nowhere(b: G.Block, to: Maybe<&2, Game.Link>, x: Nat, +y: Nat) -> Maybe<&2, Game.Link>:
  match b to:
    case G.Bridge{} None{}:
      Some{Game.Link{x, Nat.add(200n, y)}}
    case G.Phase{} None{}:
      Some{Game.Link{x, Nat.add(200n, y)}}
    case o m:
      m

def file_tile(+ids: +List<Nat>, t: G.Tile) -> Fl.Tile:
  match t:
    case G.Tile{+b, +x, +y, rot, i, to, ls}:
      Fl.Tile{piece_of(b), x, y, rot, id_for(ids, i), nowhere(b, to, x, y), ls}

def file_tiles(+ids: +List<Nat>, ts: +List<G.Tile>) -> +List<Fl.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      file_tile(ids, t) <> file_tiles(ids, r)

def paper(+rec: G.Recipe, l: G.Layout) -> Fl.Layout:
  match l:
    case G.Layout{w, h, ts}:
      Fl.Layout{w, h, file_tiles(G.recipe_items(rec), ts)}

def write(+rec: G.Recipe, l: G.Layout) -> +List<U32>:
  Fl.encode(paper(rec, l))

# ---- Files and what the player does with them ----

type Entry is Data:
  Entry{bytes: +List<U32>, inlets: +List<G.Inlet>, outlets: +List<P.Outlet>, grid: +List<Game.Link>, copies: Nat}

def copies(e: Entry) -> Nat:
  match e:
    case Entry{xs, ins, outs, grid, n}:
      n

def bytes(e: Entry) -> +List<U32>:
  match e:
    case Entry{xs, ins, outs, grid, n}:
      xs

# The file reads as the layout l, and what a paste of it builds serves q in the
# entry's copies. The bytes may be any list, the layout may overlap, lie anywhere
# and have any size, and the ports, the grid and the copies are free.
def Counts(+q: L.Request, e: Entry, +l: G.Layout) -> Type:
  match e:
    case Entry{+xs, +ins, +outs, +grid, +n}:
      {read(L.recipe_of(q), xs) == Some{l} : Maybe<&2, G.Layout>} & (Yes(Nat.is_lt(0n, n)) & L.works(q, S.pasted(l, ins, outs, grid), n))

# How a rival is measured. Own: by the box and the cost of the tiles in the file.
# Built: by what a paste of it builds, which is never more, so that limit is the
# stronger one.
type Measure is Data:
  Own{}
  Built{}

def area(m: Measure, +l: G.Layout) -> Nat:
  match m:
    case Own{}:
      S.area(l)
    case Built{}:
      S.area(S.built(l))

def cost(m: Measure, +l: G.Layout) -> Nat:
  match m:
    case Own{}:
      S.cost(l)
    case Built{}:
      S.cost(S.built(l))

# No file that serves q, in any number of copies, scores lower than p, or the
# same with fewer copies.
def Floor(+m: Measure, +q: L.Request, +p: F.Plan) -> Type:
  @+e:Entry -> @+l:G.Layout -> Counts(q, e, l) -> F.Beats(p, F.Plan{area(m, l), copies(e)})

# The same with total cost last.
def Least(+m: Measure, +q: L.Request, +a: Nat, +n: Nat, +c: Nat) -> Type:
  @+e:Entry -> @+l:G.Layout -> Counts(q, e, l) -> Obj.no_worse(a, n, c, area(m, l), copies(e), Nat.mul(copies(e), cost(m, l)))

def ported(e: Entry, +l: G.Layout) -> G.Design:
  match e:
    case Entry{xs, ins, outs, grid, n}:
      S.pasted(l, ins, outs, grid)

# The file e serves q, a paste of it builds exactly the print d, and it is a list
# of bytes.
def Good(+q: L.Request, +e: Entry, +d: G.Design) -> Type:
  &l:G.Layout -> Counts(q, e, l) & ({ported(e, l) == d : G.Design} & Yes(Z.bytes(bytes(e), True{})))

# The file e gives the print d, and no file is better.
def BestFile(+m: Measure, +q: L.Request, +e: Entry, +d: G.Design) -> Type:
  Good(q, e, d) & Floor(m, q, F.Plan{X.area(d), copies(e)})

# ---- A rival's file is no better than the design it gives ----

def same_box(b: B.Bounds) -> {F.area_of(b) == S.box_area(b) : Nat}:
  match b:
    case B.Bounds{left, bottom, right, top}:
      {==}

def same_costs(ts: +List<G.Tile>) -> {X.cost_sum(ts) == S.cost_sum(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, x, y, rot, item, to, links}, +r}:
      %Equal.sym(Nat, X.cost_sum(r), S.cost_sum(r), same_costs(r)) : {Nat.add(G.cost(b), _) == Nat.add(G.cost(b), S.cost_sum(r)) : Nat}
      {==}

def layout(d: G.Design) -> G.Layout:
  match d:
    case G.Design{l, ins, outs, grid}:
      l

def design_area(d: G.Design) -> {X.area(d) == S.area(layout(d)) : Nat}:
  match d:
    case G.Design{G.Layout{w, h, +ts}, ins, outs, grid}:
      same_box(L.bounds(ts))

def design_cost(d: G.Design) -> {X.cost(d) == S.cost(layout(d)) : Nat}:
  match d:
    case G.Design{G.Layout{w, h, +ts}, ins, outs, grid}:
      same_costs(ts)

def no_larger(m: Measure, +l: G.Layout, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) ->
    Yes(Nat.is_le(X.area(S.pasted(l, ins, outs, grid)), area(m, l))):
  match m:
    case Own{}:
      %Equal.sym(Nat, X.area(S.pasted(l, ins, outs, grid)), S.area(S.built(l)), design_area(S.pasted(l, ins, outs, grid))) : Yes(Nat.is_le(_, S.area(l)))
      S.built_area(l)
    case Built{}:
      A.le_of_eq(X.area(S.pasted(l, ins, outs, grid)), S.area(S.built(l)), design_area(S.pasted(l, ins, outs, grid)))

def no_dearer(m: Measure, +l: G.Layout, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) ->
    Yes(Nat.is_le(X.cost(S.pasted(l, ins, outs, grid)), cost(m, l))):
  match m:
    case Own{}:
      %Equal.sym(Nat, X.cost(S.pasted(l, ins, outs, grid)), S.cost(S.built(l)), design_cost(S.pasted(l, ins, outs, grid))) : Yes(Nat.is_le(_, S.cost(l)))
      S.built_cost(l)
    case Built{}:
      A.le_of_eq(X.cost(S.pasted(l, ins, outs, grid)), S.cost(S.built(l)), design_cost(S.pasted(l, ins, outs, grid)))

def floor_one(+m: Measure, +q: L.Request, +p: F.Plan, floor: X.Floor(q, p), e: Entry, +l: G.Layout, c: Counts(q, e, l)) -> F.Beats(p, F.Plan{area(m, l), copies(e)}):
  match e:
    case Entry{+xs, +ins, +outs, +grid, +n}:
      (read, rest) = c
      (pos, works) = rest
      +d = S.pasted(l, ins, outs, grid)
      F.beats_trans(p, F.Plan{X.area(d), n}, F.Plan{area(m, l), n}, floor(d, n, pos, works), F.bigger(X.area(d), area(m, l), n, no_larger(m, l, ins, outs, grid)))

# A limit on designs is one on files.
law floor_files:
  for +m: Measure
  for +q: L.Request
  for +p: F.Plan
  for floor: X.Floor(q, p)
  Floor(m, q, p)

def floor_files(m, q, p, floor):
  e => l => c => floor_one(m, q, p, floor, e, l, c)

# In as many copies, a print no larger and no dearer is no worse.
def cheaper_go(+a: Nat, +b: Nat, +n: Nat, +x: Nat, +y: Nat, dear: Yes(Nat.is_le(x, y)), h: F.Beats(F.Plan{a, n}, F.Plan{b, n})) -> Obj.no_worse(a, n, x, b, n, y):
  match h:
    case Inl{lt}:
      Inl{lt}
    case Inr{(eq, few)}:
      Inr{(eq, Inr{({==}, dear)})}

def least_one(+m: Measure, +q: L.Request, +a: Nat, +n: Nat, +c: Nat,
  best: @+e:G.Design -> @+k:Nat -> @+pk:Yes(Nat.is_lt(0n, k)) -> L.works(q, e, k) -> Obj.no_worse(a, n, c, X.area(e), k, Nat.mul(k, X.cost(e))),
  e: Entry, +l: G.Layout, x: Counts(q, e, l)) -> Obj.no_worse(a, n, c, area(m, l), copies(e), Nat.mul(copies(e), cost(m, l))):
  match e:
    case Entry{+xs, +ins, +outs, +grid, +k}:
      (read, rest) = x
      (+pos, works) = rest
      +d = S.pasted(l, ins, outs, grid)
      Obj.trans(a, n, c, X.area(d), k, Nat.mul(k, X.cost(d)), area(m, l), k, Nat.mul(k, cost(m, l)), best(d, k, pos, works),
        cheaper_go(X.area(d), area(m, l), k, Nat.mul(k, X.cost(d)), Nat.mul(k, cost(m, l)), A.mul_le_mul_l(k, X.cost(d), cost(m, l), no_dearer(m, l, ins, outs, grid)),
          F.bigger(X.area(d), area(m, l), k, no_larger(m, l, ins, outs, grid))))

# A print that is best in score, copies and total cost is so among files too.
law least_files:
  for +m: Measure
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for best: X.Least(q, d, n)
  Least(m, q, X.area(d), n, Nat.mul(n, X.cost(d)))

def least_files(m, q, d, n, best):
  e => l => x => least_one(m, q, X.area(d), n, Nat.mul(n, X.cost(d)), best, e, l, x)

# ---- The file of a design ----

def built_if(ok: Bool, m: Maybe<&2, G.Layout>) -> Maybe<&2, G.Layout>:
  match ok m:
    case True{} Some{l}:
      Some{S.built(l)}
    case True{} None{}:
      None{}
    case False{} _:
      None{}

# What a paste of the written file builds, if the file format can say the print.
def pasted_back(+rec: G.Recipe, +l: G.Layout) -> Maybe<&2, G.Layout>:
  built_if(Fl.in_range(paper(rec, l)), print_of(rec, paper(rec, l)))

# A paste of its file builds just this print. For a print with numbers: {==}.
def Ready(+rec: G.Recipe, +d: G.Design) -> Data:
  {pasted_back(rec, layout(d)) == Some{layout(d)} : Maybe<&2, G.Layout>}

def entry(+rec: G.Recipe, d: G.Design, n: Nat) -> Entry:
  match d:
    case G.Design{l, ins, outs, grid}:
      Entry{write(rec, l), ins, outs, grid, n}

def some_type(m: Maybe<&2, G.Layout>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{l}:
      Empty

def in_some(m: Maybe<&2, G.Layout>, +other: G.Layout) -> G.Layout:
  match m:
    case Some{l}:
      l
    case None{}:
      other

def some_same(+a: G.Layout, +b: G.Layout, e: {Some{a} == Some{b} : Maybe<&2, G.Layout>}) -> {a == b : G.Layout}:
  Equal.cong(Maybe<&2, G.Layout>, G.Layout, m => in_some(m, a), Some{a}, Some{b}, e)

# The written file reads as what the paper says.
def read_back(+rec: G.Recipe, +q: L.Request, same: {L.recipe_of(q) == rec : G.Recipe}, +l: G.Layout, +k: G.Layout, ok: Yes(Fl.in_range(paper(rec, l))),
  e: {print_of(rec, paper(rec, l)) == Some{k} : Maybe<&2, G.Layout>}) -> {read(L.recipe_of(q), write(rec, l)) == Some{k} : Maybe<&2, G.Layout>}:
  %Equal.sym(G.Recipe, L.recipe_of(q), rec, same) : {read(_, write(rec, l)) == Some{k} : Maybe<&2, G.Layout>}
  %Equal.sym(Fl.Print(), Fl.decode(write(rec, l)), Some{paper(rec, l)}, Fl.round(paper(rec, l), ok)) : {print_in(rec, _) == Some{k} : Maybe<&2, G.Layout>}
  e

def none_some(-l: G.Layout, e: {None{} == Some{l} : Maybe<&2, G.Layout>}) -> Empty:
  %e : some_type(_)
  Unit{}

def back(+rec: G.Recipe, +q: L.Request, +same: {L.recipe_of(q) == rec : G.Recipe}, +l: G.Layout, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat,
  ok: Bool, m: Maybe<&2, G.Layout>, +e1: {Fl.in_range(paper(rec, l)) == ok : Bool}, +e2: {print_of(rec, paper(rec, l)) == m : Maybe<&2, G.Layout>},
  +r: {built_if(ok, m) == Some{l} : Maybe<&2, G.Layout>}, pos: Yes(Nat.is_lt(0n, n)), w: L.works(q, G.Design{l, ins, outs, grid}, n)) -> Good(q, Entry{write(rec, l), ins, outs, grid, n}, G.Design{l, ins, outs, grid}):
  match ok m:
    case True{} Some{+k}:
      +b = {some_same(S.built(k), l, r) : {S.built(k) == l : G.Layout}}
      (k, ((read_back(rec, q, same, l, k, e1, e2), (pos,
          %Equal.sym(G.Layout, S.built(k), l, b) : L.works(q, G.Design{_, ins, outs, grid}, n)
          w)),
        (Equal.cong(G.Layout, G.Design, x => G.Design{x, ins, outs, grid}, S.built(k), l, b), Fl.encode_bytes(paper(rec, l)))))
    case True{} None{}:
      Empty.absurd(Good(q, Entry{write(rec, l), ins, outs, grid, n}, G.Design{l, ins, outs, grid}), none_some(l, r))
    case False{} _:
      Empty.absurd(Good(q, Entry{write(rec, l), ins, outs, grid, n}, G.Design{l, ins, outs, grid}), none_some(l, r))

# THE FILE OF A PRINT THAT WORKS. It reads back as a print whose paste is d, so
# with its ports, grid and copies it meets GenLaw.works.
law file_good:
  for +q: L.Request
  for d: G.Design
  for +n: Nat
  for +ready: Ready(L.recipe_of(q), d)
  for pos: Yes(Nat.is_lt(0n, n))
  for works: L.works(q, d, n)
  Good(q, entry(L.recipe_of(q), d, n), d)

def file_good(q, d, n, ready, pos, works):
  match d:
    case G.Design{+l, +ins, +outs, +grid}:
      +rec = L.recipe_of(q)
      back(rec, q, {==}, l, ins, outs, grid, n, Fl.in_range(paper(rec, l)), print_of(rec, paper(rec, l)), {==}, {==}, ready, pos, works)

def entry_copies(+rec: G.Recipe, d: G.Design, n: Nat) -> {n == copies(entry(rec, d, n)) : Nat}:
  match d:
    case G.Design{l, ins, outs, grid}:
      {==}

# THE BEST FILE. best: from GenBest (best_print, best_for or a law of its own).
law best_file:
  for +m: Measure
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for +ready: Ready(L.recipe_of(q), d)
  for best: X.Best(q, d, n)
  BestFile(m, q, entry(L.recipe_of(q), d, n), d)

def best_file(m, q, d, n, ready, best):
  (pos, rest) = best
  (works, floor) = rest
  (file_good(q, d, n, ready, pos, works),
    %entry_copies(L.recipe_of(q), d, n) : Floor(m, q, F.Plan{X.area(d), _})
    floor_files(m, q, F.Plan{X.area(d), n}, floor))

# ---- The answer for every request ----

# No file serves q.
def Unserved(+q: L.Request) -> Type:
  @+e:Entry -> @+l:G.Layout -> Counts(q, e, l) -> Empty

def unserved_one(+q: L.Request, never: Gen.Never(q), e: Entry, +l: G.Layout, c: Counts(q, e, l)) -> Empty:
  match e:
    case Entry{+xs, +ins, +outs, +grid, +n}:
      (read, rest) = c
      (pos, works) = rest
      never(S.pasted(l, ins, outs, grid), n, works)

law unserved_files:
  for +q: L.Request
  for never: Gen.Never(q)
  Unserved(q)

def unserved_files(q, never):
  e => l => c => unserved_one(q, never, e, l, c)

def Solved(+m: Measure, +q: L.Request) -> Type:
  &e:Entry -> &d:G.Design -> BestFile(m, q, e, d)

# The answer's print can be written. {==} once the answer has numbers.
def ReadyFor(+q: L.Request, v: Gen.Never(q) | Gen.Solved(q)) -> Data:
  match v:
    case Inl{never}:
      Unit
    case Inr{(+d, (+n, best))}:
      Ready(L.recipe_of(q), d)

# From the answer about designs (GenGenerate.verdict, or GenEvery.best_of_all in
# an Inr) to the one about files: the best file, or that no file serves q.
law generate:
  for +m: Measure
  for +q: L.Request
  for v: Gen.Never(q) | Gen.Solved(q)
  for +ready: ReadyFor(q, v)
  Unserved(q) | Solved(m, q)

def generate(m, q, v, ready):
  match v:
    case Inl{never}:
      Inl{unserved_files(q, never)}
    case Inr{(+d, (+n, best))}:
      Inr{(entry(L.recipe_of(q), d, n), (d, best_file(m, q, d, n, ready, best)))}
