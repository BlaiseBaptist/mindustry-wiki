import Base
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenCrowd.bend as Cr
import ../../model/GenRelink.bend as Re
import ../../model/GenSprings.bend as Sp
import ../../model/GenUp.bend as Up
import ../../model/GenWet.bend as Wet
import ./gen.bend as Kiln
import ./gen-chain.bend as Chain
import ./gen-gifts.bend as Gifts
import ./gen-springs.bend as Springs
import ./gen-wet.bend as Water

# The test that GenCrowd.pasted asks of a file, on the finished prints of the other
# tests: with the file's links all blocks have power, and a paste gives those links.

def fine(+d: G.Design) -> Bool:
  Re.powered(d) && Cr.paste_ok(d)

def of_spring(p: Sp.Print) -> Bool:
  match p:
    case Sp.Print{u, ps, ss, ls, g}:
      fine(Up.base_of(u))

def kilns() -> {(fine(Kiln.kiln_print(G.Node{}, [Game.Link{1n, 0n}], [Game.Link{4n, 0n}])), fine(Kiln.kiln_print(G.Large{}, [Game.Link{1n, 0n}], [Game.Link{4n, 0n}]))) == (True{}, True{}) : (Bool & Bool)}:
  {==}

def chain() -> {fine(Chain.glass()) == True{} : Bool}:
  {==}

def gifts() -> {(of_spring(Gifts.pair(2n, [])), of_spring(Gifts.star())) == (True{}, True{}) : (Bool & Bool)}:
  {==}

# Not covered: the nodes of these also link to water extractors, which the item print
# doesn't have, so a link of the file leads to nothing there and the test says no.
def springs() -> {(of_spring(Springs.one()), of_spring(Springs.three())) == (False{}, False{}) : (Bool & Bool)}:
  {==}

def of_wet(p: Wet.Print) -> Bool:
  match p:
    case Wet.Print{u, ps, ss}:
      fine(Up.base_of(u))

def wet() -> {(of_wet(Water.plast()), of_wet(Water.press_with([]))) == (True{}, True{}) : (Bool & Bool)}:
  {==}

# A press needs no power, so there is no node, and nothing to test.
def press() -> {fine(Up.base_of(Kiln.press_print())) == True{} : Bool}:
  {==}
