import Base
import ./Game.bend as Game
import ./Arith.bend as A
import ./Place.bend as Place
import ../Inventory.bend as I

# A valid layout costs at most 14 items per tile of its tight box, the
# `price` that Ceiling.priced asks for. 14 is the smelter's 55 / 4 rounded up.

# p items per footprint tile pay for block b.
def pays(+b: Game.Block, p: Nat) -> Data:
  I.covers(Game.cost(b), Nat.mul(Nat.mul(Game.size(b), Game.size(b)), p))

law per_tile:
  for b: Game.Block
  pays(b, 14n)

def per_tile(b):
  match b:
    case Game.Smelter{}:
      Unit{}
    case Game.Conveyor{}:
      Unit{}
    case Game.Titanium{}:
      Unit{}
    case Game.Node{}:
      Unit{}

def tiles_price(~p: Nat, ~cover: @b:Game.Block -> pays(b, p), ts: +List<Game.Tile>) ->
    I.covers(Place.cost_sum(ts), Nat.mul(Place.area_sum(ts), p)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{+b, x, y, r, ls}, +us}:
      %Equal.sym(Nat,
        Nat.mul(Nat.add(Nat.mul(Game.size(b), Game.size(b)), Place.area_sum(us)), p),
        Nat.add(Nat.mul(Nat.mul(Game.size(b), Game.size(b)), p), Nat.mul(Place.area_sum(us), p)),
        A.add_mul(Nat.mul(Game.size(b), Game.size(b)), Place.area_sum(us), p)) :
        I.covers(Nat.add(Game.cost(b), Place.cost_sum(us)), _)
      I.combine(Game.cost(b), Nat.mul(Nat.mul(Game.size(b), Game.size(b)), p),
        Place.cost_sum(us), Nat.mul(Place.area_sum(us), p),
        cover(b), tiles_price(~p, ~cover, us))

# items <= footprint * p and footprint <= area.
def widen(+items: Nat, +foot: Nat, +area: Nat, +p: Nat,
    paid: I.covers(items, Nat.mul(foot, p)),
    +packed: {Nat.is_le(foot, area) == True{} : Bool}) ->
    I.covers(items, Nat.mul(area, p)):
  A.covers_of_le(items, Nat.mul(area, p),
    A.le_trans(items, Nat.mul(foot, p), Nat.mul(area, p),
      A.le_of_covers(items, Nat.mul(foot, p), paid),
      A.mul_le_mul_r(foot, area, p, packed)))

# Any price that pays for every block bounds every valid layout.
def layout_price(~p: Nat, ~cover: @b:Game.Block -> pays(b, p), +l: Game.Layout,
    +e: Place.Yes(Place.valid(l))) ->
    I.covers(Place.items(l), Nat.mul(Nat.mul(Place.w(l), Place.h(l)), p)):
  widen(Place.items(l), Place.footprint(l), Nat.mul(Place.w(l), Place.h(l)), p,
    tiles_price(~p, ~cover, Place.tiles(l)), Place.packing(l, e))

law price:
  for +l: Game.Layout
  for +e: Place.Yes(Place.valid(l))
  I.covers(Place.items(l), Nat.mul(Nat.mul(Place.w(l), Place.h(l)), 14n))

def price(l, e):
  layout_price(~14n, ~per_tile, l, e)

# One smelter in a 2 by 2 print: 55 items on 4 tiles.
def lone_smelter() -> Game.Layout:
  Game.Layout{2n, 2n, [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []}]}

law thirteen_fails:
  {Place.valid(lone_smelter()) == True{} : Bool} &
    (I.covers(Place.items(lone_smelter()),
      Nat.mul(Nat.mul(Place.w(lone_smelter()), Place.h(lone_smelter())), 13n)) -> Empty)

def thirteen_fails():
  ({==}, x => A.false_true(A.le_of_covers(55n, 52n, x)))

# So 13 is not a price: the bound at 14 is the least whole one.
law no_thirteen:
  for all: @l:Game.Layout -> Place.Yes(Place.valid(l)) ->
    I.covers(Place.items(l), Nat.mul(Nat.mul(Place.w(l), Place.h(l)), 13n))
  Empty

def no_thirteen(all):
  A.false_true(A.le_of_covers(55n, 52n, all(lone_smelter(), {==})))
