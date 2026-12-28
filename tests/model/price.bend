import Base
import ../../Inventory.bend as I
import ../../model/Game.bend as Game
import ../../model/Arith.bend as A
import ../../model/Place.bend as Place
import ../../model/Price.bend as Price

# The 4 by 2 silicon print: a smelter, a node and three conveyors.
def silicon() -> Game.Layout:
  Game.Layout{4n, 2n, [
    Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Node{}, 0n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 1n, Game.South{}, []}]}

law silicon_numbers:
  {(Place.valid(silicon()), (Place.items(silicon()),
      Nat.mul(Nat.mul(Place.w(silicon()), Place.h(silicon())), 14n)))
    == (True{}, (66n, 112n)) : Bool & (Nat & Nat)}

def silicon_numbers():
  {==}

law silicon_priced:
  I.covers(66n, 112n)

def silicon_priced():
  Price.price(silicon(), {==})

law smelter_numbers:
  {(Place.items(Price.lone_smelter()),
      Nat.mul(Nat.mul(Place.w(Price.lone_smelter()), Place.h(Price.lone_smelter())), 14n))
    == (55n, 56n) : Nat & Nat}

def smelter_numbers():
  {==}

law smelter_priced:
  I.covers(55n, 56n)

def smelter_priced():
  Price.price(Price.lone_smelter(), {==})

# Validity is needed: stacked smelters cost 110 on 4 tiles.
def stacked() -> Game.Layout:
  Game.Layout{2n, 2n, [
    Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []}]}

law stacked_is_invalid_and_over:
  {(Place.valid(stacked()), Nat.is_le(Place.items(stacked()),
      Nat.mul(Nat.mul(Place.w(stacked()), Place.h(stacked())), 14n)))
    == (False{}, False{}) : Bool & Bool}

def stacked_is_invalid_and_over():
  {==}

law thirteen_does_not_pay_a_smelter:
  Price.pays(Game.Smelter{}, 13n) -> Empty

def thirteen_does_not_pay_a_smelter():
  x => A.false_true(A.le_of_covers(55n, 52n, x))
