import Base
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as Ports
import ../../model/Rate.bend as Rate
import ../../model/Blocks.bend as B
import ../../model/Law.bend as L
import ../../model/BlockPlace.bend as S
import ./blocks.bend as D

def at(b: B.Block, x: Nat, y: Nat) -> B.Tile:
  B.Tile{b, x, y, Game.East{}, None{}, None{}, []}

def turned(b: B.Block, x: Nat, y: Nat) -> B.Tile:
  B.Tile{b, x, y, Game.North{}, None{}, None{}, []}

def to(b: B.Block, x: Nat, y: Nat, tx: Nat, ty: Nat) -> B.Tile:
  B.Tile{b, x, y, Game.East{}, None{}, Some{Game.Link{tx, ty}}, []}

def node(x: Nat, y: Nat, links: +List<Game.Link>) -> B.Tile:
  B.Tile{B.Node{}, x, y, Game.East{}, None{}, None{}, links}

def file(ts: +List<B.Tile>) -> B.Layout:
  B.Layout{8n, 8n, ts}

def Builds(a: +List<B.Tile>, b: +List<B.Tile>) -> Type:
  {S.built(file(a)) == file(b) : B.Layout}

# ---- Two blocks at one position: which one stays ----

def Later(a: B.Block, +b: B.Block) -> Type:
  Builds([at(a, 1n, 1n), at(b, 1n, 1n)], [at(b, 1n, 1n)])

def Earlier(+a: B.Block, b: B.Block) -> Type:
  Builds([at(a, 1n, 1n), at(b, 1n, 1n)], [at(a, 1n, 1n)])

def titanium_on_conveyor() -> Later(B.Conveyor{}, B.Titanium{}):
  {==}

def conveyor_on_titanium() -> Later(B.Titanium{}, B.Conveyor{}):
  {==}

def conveyor_on_conveyor() -> Later(B.Conveyor{}, B.Conveyor{}):
  {==}

def armored_on_bridge() -> Later(B.Bridge{}, B.Armored{}):
  {==}

def sorter_on_conveyor() -> Later(B.Conveyor{}, B.Sorter{}):
  {==}

def inverted_on_sorter() -> Later(B.Sorter{}, B.Inverted{}):
  {==}

def overflow_on_router() -> Later(B.Router{}, B.Overflow{}):
  {==}

def underflow_on_overflow() -> Later(B.Overflow{}, B.Underflow{}):
  {==}

def phase_on_bridge() -> Later(B.Bridge{}, B.Phase{}):
  {==}

def junction_on_unloader() -> Later(B.Unloader{}, B.Junction{}):
  {==}

def plastanium_on_conveyor() -> Later(B.Conveyor{}, B.Plastanium{}):
  {==}

def plastanium_on_plastanium() -> Later(B.Plastanium{}, B.Plastanium{}):
  {==}

# A conveyor doesn't replace a plastanium conveyor, though a sorter does.
def conveyor_on_plastanium() -> Earlier(B.Plastanium{}, B.Conveyor{}):
  {==}

def sorter_on_plastanium() -> Later(B.Plastanium{}, B.Sorter{}):
  {==}

# The plan tree still holds the plastanium conveyor, so it keeps the conveyor out.
def conveyor_after_both() ->
    Builds([at(B.Plastanium{}, 1n, 1n), at(B.Sorter{}, 1n, 1n), at(B.Conveyor{}, 1n, 1n)], [at(B.Sorter{}, 1n, 1n)]):
  {==}

# Blocks without a rotation don't replace their own kind.
def sorter_on_sorter() -> Earlier(B.Sorter{}, B.Sorter{}):
  {==}

def bridge_on_bridge() -> Earlier(B.Bridge{}, B.Bridge{}):
  {==}

def smelter_on_smelter() -> Earlier(B.Smelter{}, B.Smelter{}):
  {==}

def node_on_node() -> Earlier(B.Node{}, B.Node{}):
  {==}

# No common group.
def smelter_on_conveyor() -> Earlier(B.Conveyor{}, B.Smelter{}):
  {==}

def driver_on_router() -> Earlier(B.Router{}, B.Driver{}):
  {==}

# A distributor replaces a small block at its lower left tile, but not the other way round,
def distributor_on_router() -> Later(B.Router{}, B.Distributor{}):
  {==}

def router_on_distributor() -> Earlier(B.Distributor{}, B.Router{}):
  {==}

# and it is skipped if it also covers another one, which then stays too.
def distributor_on_two() ->
    Builds([at(B.Router{}, 1n, 1n), at(B.Router{}, 2n, 1n), at(B.Distributor{}, 1n, 1n)],
      [at(B.Router{}, 1n, 1n), at(B.Router{}, 2n, 1n)]):
  {==}

# Same group, but not the same position.
def distributor_aside() -> Builds([at(B.Router{}, 2n, 2n), at(B.Distributor{}, 1n, 1n)], [at(B.Router{}, 2n, 2n)]):
  {==}

# Nodes are queued last, wherever the file has them. The order of the file stays.
def node_first() -> Builds([node(1n, 1n, []), at(B.Sorter{}, 1n, 1n), at(B.Router{}, 0n, 1n)],
    [at(B.Sorter{}, 1n, 1n), at(B.Router{}, 0n, 1n)]):
  {==}

def order_kept() -> Builds([at(B.Router{}, 3n, 3n), node(2n, 2n, []), at(B.Sorter{}, 0n, 0n)],
    [at(B.Router{}, 3n, 3n), node(2n, 2n, []), at(B.Sorter{}, 0n, 0n)]):
  {==}

# ---- Rotations and links ----

def sorter_turned() -> Builds([turned(B.Sorter{}, 0n, 0n)], [at(B.Sorter{}, 0n, 0n)]):
  {==}

def conveyor_turned() -> Builds([turned(B.Conveyor{}, 0n, 0n)], [turned(B.Conveyor{}, 0n, 0n)]):
  {==}

# A bridge without a link gets one to the next bridge built, in reach only,
def bridges_join() -> Builds([at(B.Bridge{}, 0n, 0n), at(B.Router{}, 1n, 0n), at(B.Bridge{}, 4n, 0n)],
    [to(B.Bridge{}, 0n, 0n, 4n, 0n), at(B.Router{}, 1n, 0n), at(B.Bridge{}, 4n, 0n)]):
  {==}

def bridges_far() -> Builds([at(B.Bridge{}, 0n, 0n), at(B.Bridge{}, 5n, 0n)],
    [at(B.Bridge{}, 0n, 0n), at(B.Bridge{}, 5n, 0n)]):
  {==}

def phases_join() -> Builds([at(B.Phase{}, 0n, 0n), at(B.Phase{}, 0n, 12n)],
    [to(B.Phase{}, 0n, 0n, 0n, 12n), at(B.Phase{}, 0n, 12n)]):
  {==}

# not to its neighbour, another kind, or one that points back.
def bridges_near() -> Builds([at(B.Bridge{}, 0n, 0n), at(B.Bridge{}, 1n, 0n)],
    [at(B.Bridge{}, 0n, 0n), at(B.Bridge{}, 1n, 0n)]):
  {==}

def bridges_mixed() -> Builds([at(B.Bridge{}, 0n, 0n), at(B.Phase{}, 3n, 0n)],
    [at(B.Bridge{}, 0n, 0n), at(B.Phase{}, 3n, 0n)]):
  {==}

def bridges_back() -> Builds([at(B.Bridge{}, 0n, 0n), to(B.Bridge{}, 3n, 0n, 0n, 0n)],
    [at(B.Bridge{}, 0n, 0n), to(B.Bridge{}, 3n, 0n, 0n, 0n)]):
  {==}

# A link to a skipped bridge leads to nothing, or to what stands there instead.
def link_skipped() ->
    Builds([to(B.Bridge{}, 0n, 0n, 3n, 1n), at(B.Smelter{}, 2n, 0n), at(B.Bridge{}, 3n, 1n)],
      [to(B.Bridge{}, 0n, 0n, 3n, 1n), at(B.Smelter{}, 2n, 0n)]):
  {==}

def link_nowhere() -> Builds([to(B.Bridge{}, 0n, 0n, 3n, 0n), at(B.Bridge{}, 0n, 3n)],
    [at(B.Bridge{}, 0n, 0n), at(B.Bridge{}, 0n, 3n)]):
  {==}

# So a second paste of that result can differ: the first bridge now holds no link.
def pasted_again() -> Builds([at(B.Bridge{}, 0n, 0n), at(B.Bridge{}, 0n, 3n)],
    [to(B.Bridge{}, 0n, 0n, 0n, 3n), at(B.Bridge{}, 0n, 3n)]):
  {==}

def node_nowhere() -> Builds([node(0n, 0n, [Game.Link{5n, 5n}, Game.Link{2n, 1n}]), at(B.Smelter{}, 1n, 0n)],
    [node(0n, 0n, [Game.Link{2n, 1n}]), at(B.Smelter{}, 1n, 0n)]):
  {==}

# ---- The known prints are built as they are ----

def Clean(d: B.Design) -> Type:
  {S.clean(S.layout(d)) == True{} : Bool}

def k2_4x3_clean() -> Clean(D.k2_4x3()):
  {==}

def p4x2_clean() -> Clean(D.p4x2()):
  {==}

def k2_6x2_clean() -> Clean(D.k2_6x2()):
  {==}

def k3_6x3_clean() -> Clean(D.k3_6x3()):
  {==}

def k3_9x2_clean() -> Clean(D.k3_9x2()):
  {==}

def k4_6x4_clean() -> Clean(D.k4_6x4()):
  {==}

def chain2_clean() -> Clean(D.chain2()):
  {==}

def chain3_clean() -> Clean(D.chain3()):
  {==}

def k5_7x4_clean() -> Clean(D.k5_7x4()):
  {==}

def k6_7x5_clean() -> Clean(D.k6_7x5()):
  {==}

def k7_8x5_clean() -> Clean(D.k7_8x5()):
  {==}

def k8_8x6_clean() -> Clean(D.k8_8x6()):
  {==}

# ---- Instances ----

# A crowded file far from the origin, wider than 128 tiles
def crowd() -> B.Layout:
  file([at(B.Smelter{}, 7n, 9n), at(B.Conveyor{}, 8n, 10n), at(B.Router{}, 9n, 9n), at(B.Distributor{}, 9n, 9n),
    at(B.Driver{}, 200n, 9n), at(B.Phase{}, 201n, 10n)])

def crowd_built() -> {S.tiles(S.built(crowd())) ==
    [at(B.Smelter{}, 7n, 9n), at(B.Distributor{}, 9n, 9n), at(B.Driver{}, 200n, 9n)] : +List<B.Tile>}:
  {==}

def crowd_area() -> {S.area(crowd()) == 588n : Nat}:
  {==}

def crowd_less() -> S.Yes(Nat.is_le(S.area(S.built(crowd())), S.area(crowd()))):
  S.built_area(crowd())

def crowd_cost() -> {S.cost(S.built(crowd())) == 438n : Nat}:
  {==}

def crowd_apart() -> S.Yes(B.apart(S.tiles(S.built(crowd())))):
  S.built_apart(crowd())

# The 4x2 print moved to (3, 5), and back to the origin.
def p4x2_moved() -> B.Design:
  S.move(D.p4x2(), 3n, 5n)

def p4x2_corner() -> {S.corner_x(p4x2_moved()) == 3n : Nat} & {S.corner_y(p4x2_moved()) == 5n : Nat}:
  ({==}, {==})

def p4x2_back() -> {S.to_origin(p4x2_moved()) == D.p4x2() : B.Design}:
  {==}

def p4x2_plant(+l: B.Luck) -> {B.compile(B.Job{D.p4x2(), M.Nominal{}, l}) ==
    B.compile(B.Job{p4x2_moved(), M.Nominal{}, l}) : B.Plant}:
  S.move_compile(3n, 5n, D.p4x2(), M.Nominal{}, l)

def p4x2_works(+q: Rate.Request, +n: Nat, w: L.works(q, D.p4x2(), n)) -> L.works(q, p4x2_moved(), n):
  S.moved(3n, 5n, L.Filed{}, q, D.p4x2(), n, w)

def p4x2_same_area() -> {S.area(S.layout(D.p4x2())) == S.area(S.layout(p4x2_moved())) : Nat}:
  S.move_area(3n, 5n, D.p4x2())
