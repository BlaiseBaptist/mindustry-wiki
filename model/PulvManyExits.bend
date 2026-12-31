import Base
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvManyCook.bend as Co
import ./PulvManyFour.bend as F
import ./PulvManyOut.bend as Mo
import ./PulvManyPair.bend as Pa
import ./PyraLine.bend as Li

# PulvManyOut for whole states: what PulvManyCook.pulverizer_turn asks for.
# Written by explore/pulver/many/proof/pre.py from ManyExits.src.

def full(x: F.Band) -> Bool:
  match x:
    case F.Band{b, low, nap}:
      Li.takes(b, low)

# A sand more on the belt.
def more(x: F.Band) -> F.Band:
  match x:
    case F.Band{b, low, nap}:
      F.Band{Li.push(b), low, 0n}

def naps(x: F.Band) -> Bool:
  match x:
    case F.Band{b, low, nap}:
      Nat.is_eq(nap, 60n)

