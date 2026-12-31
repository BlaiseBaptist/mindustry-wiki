import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiOne.bend as On
import ./PressClock.bend as Ck
import ./PyraLine.bend as Li

# The 6x4 for two silicon crucibles (tests/fixtures/banks/multi/crucible-k2-6x4-proof.json)
# on the tick model of GenBlocks.bend, in short form. Written by explore/multi/gen_duo_one.py.
#
#     O N U B B B      A, B  crucibles (blocks 0 and 1)
#     A A A B B B      G  overflow gate (2): coal from the south, pyratite from L
#     A A A B B B      L  sorter for coal (3): pyratite from the south
#     A A A G L Q      N  node (4).   U  overflow gate (5): sand from the north
#                      O  titanium belt north (6): A's silicon.   Q  armored belt south (7): B's
#
# Blocks 8 to 10 are the titanium belts outside that bring sand, coal and pyratite,
# 11 to 13 the belts the supply stands on, 14 and 15 the sinks behind O and Q.
# Sand and pyratite go to A while it takes them, else to B; coal to B first.
# Items: 0 sand, 1 coal, 2 silicon, 3 pyratite.

def cells(a: Cu.Kt, b: Cu.Kt, O: On.Bt, Q: On.Bt, S: On.Bt, C: On.Bt, Y: On.Bt, z0: Nat, z1: Nat, z3: Nat) -> +List<G.Cell>:
  [Cu.pot(a), Cu.pot(b), G.Flips{False{}, False{}, False{}, False{}}, G.Flips{False{}, False{}, False{}, False{}}, G.Still{}, G.Flips{False{}, False{}, False{}, False{}}, On.belt(2n, O), On.belt(2n, Q),
   On.belt(0n, S), On.belt(1n, C), On.belt(3n, Y), Cu.bare(z0), Cu.bare(z1), Cu.bare(z3), G.Still{}, G.Still{}]

def work(a: Cu.Kt, b: Cu.Kt, O: On.Bt, Q: On.Bt, S: On.Bt, C: On.Bt, Y: On.Bt, z0: Nat, z1: Nat, z3: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(a, b, O, Q, S, C, Y, z0, z1, z3), done, todo, sold, False{}, False{}}

def sides_a() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.North{}}]

def sides_b() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{3n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.South{}}]

def round2() -> B.Four:
  On.four(Some{3n}, Some{1n}, Some{0n}, Some{9n})

def round3() -> B.Four:
  On.four(Some{7n}, Some{1n}, Some{2n}, Some{10n})

def round5() -> B.Four:
  On.four(Some{1n}, Some{8n}, Some{4n}, Some{0n})

# late: whether power comes with the second tick only. ca, cb: the crucibles' neighbour orders.
def parts(tm: M.Timing, +late: Bool, ca: +List<Nat>, cb: +List<Nat>) -> +List<G.Part>:
  +tm = tm
  [G.Oven{True{}, late, Ck.gain(tm), Ck.full(tm), B.permute(ca, sides_a())}, G.Oven{True{}, late, Ck.gain(tm), Ck.full(tm), B.permute(cb, sides_b())},
   G.Gate{B.Over{}, None{}, round2()}, G.Gate{B.Sort{}, Some{1n}, round3()}, G.Fixed{}, G.Gate{B.Over{}, None{}, round5()},
   G.Track{On.quick(), False{}, Game.North{}, Some{14n}, False{}}, G.Track{On.quick(), True{}, Game.South{}, Some{15n}, False{}},
   G.Track{On.quick(), False{}, Game.South{}, Some{5n}, False{}}, G.Track{On.quick(), False{}, Game.North{}, Some{2n}, False{}}, G.Track{On.quick(), False{}, Game.North{}, Some{3n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{8n}, True{}}, G.Track{On.slow(), False{}, Game.North{}, Some{9n}, True{}}, G.Track{On.slow(), False{}, Game.North{}, Some{10n}, True{}}, G.Sink{2n}, G.Sink{2n}]

# A belt's place in the line: the block it brings its items to.
def lane(i: Nat, to: Nat, d: Game.Rot) -> B.Lane:
  B.Lane{i, Some{to}, d}

def any(one: Bool, two: Bool) -> Bool:
  match one:
    case True{}:
      True{}
    case False{}:
      two

# The first one if it has room, else the second.
def either(one: Bool, two: Bool, v: G.Work, w: G.Work) -> Maybe<&2, G.Work>:
  match one two:
    case True{} two:
      Some{v}
    case False{} True{}:
      Some{w}
    case False{} False{}:
      None{}
