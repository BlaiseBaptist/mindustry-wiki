import Base
import ../../Inventory.bend as I
import ../../model/Game.bend as Game

# Bounds on the trusted block table of model/Game.bend, by cases on Block.

law size_positive:
  for b: Game.Block
  {Nat.is_le(1n, Game.size(b)) == True{} : Bool}

def size_positive(b):
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      {==}

law cost_positive:
  for b: Game.Block
  {Nat.is_le(1n, Game.cost(b)) == True{} : Bool}

def cost_positive(b):
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      {==}

law cost_dense:
  for +b: Game.Block
  {Nat.is_le(Game.cost(b), Nat.mul(55n, Nat.mul(Game.size(b), Game.size(b)))) == True{} : Bool}

def cost_dense(b):
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      {==}

# 14 items per footprint tile cover every block, in the form Ceiling uses.
law per_tile:
  for +b: Game.Block
  I.covers(Game.cost(b), Nat.mul(Nat.mul(Game.size(b), Game.size(b)), 14n))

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

# 13 do not: 14 is the smelter's 55 / 4 rounded up.
law thirteen_is_too_low:
  {Nat.is_le(Game.cost(Game.Smelter{}),
    Nat.mul(Nat.mul(Game.size(Game.Smelter{}), Game.size(Game.Smelter{})), 13n)) == False{} : Bool}

def thirteen_is_too_low():
  {==}
