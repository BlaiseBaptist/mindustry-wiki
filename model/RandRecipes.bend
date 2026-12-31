import Base
import ./GenBlocks.bend as G
import ./GenLiquids.bend as W
import ./RandBlocks.bend as X
import ./Rate.bend as R

# Separator and disassembler, in the form of GenRecipes.bend, from
# explore/facts/facts.json (Mindustry v160.9) and explore/random/FACTS.md.
#
# The place in facts.json is the maker's name. The unit of gain and whole is 2^-30: 1/35
# and 1/15 as 32-bit floats. makes and count mean nothing here, the item is drawn. A
# recipe's goal and uses count crafts: one craft gives one item of some sort.

# separator: the items are copper, lead, graphite, titanium.
def separator() -> G.Maker:
  G.Maker{12n, 2n, 55n, True{}, 35n, 30678338, 1073741824, 10n, 3n, [0n, 0n, 0n, 0n], 4n, 0n}

# copper 5, lead 3, graphite 2, titanium 2 of 12.
def separator_mix() -> X.Mix:
  X.Mix{12n, [0n, 0n, 0n, 0n, 0n, 1n, 1n, 1n, 2n, 2n, 3n, 3n]}

def separating() -> G.Recipe:
  G.Recipe{[0n, 1n, 3n, 6n], 0n, 0n, G.Grain{30n, 10n, 3n}, [separator()],
    [R.Rate{0n, 0n}, R.Rate{0n, 0n}, R.Rate{0n, 0n}, R.Rate{0n, 0n}], []}

# disassembler: the items are graphite, sand, titanium, thorium, scrap.
def disassembler() -> G.Maker:
  G.Maker{13n, 3n, 370n, True{}, 15n, 71582792, 1073741824, 20n, 3n, [0n, 0n, 0n, 0n, 1n], 5n, 0n}

# sand 2, graphite 1, titanium 1, thorium 1 of 5.
def disassembler_mix() -> X.Mix:
  X.Mix{13n, [1n, 1n, 0n, 2n, 3n]}

def disassembling() -> G.Recipe:
  G.Recipe{[3n, 4n, 6n, 7n, 8n], 3n, 4n, G.Grain{60n, 20n, 6n}, [disassembler()],
    [R.Rate{0n, 0n}, R.Rate{0n, 0n}, R.Rate{0n, 0n}, R.Rate{0n, 0n}, R.Rate{1n, 0n}], []}

# Slag for one craft: 4 a second and 12/7 crafts, 7.2 a second and 4 crafts.
def separator_drinks() -> +List<W.Drink>:
  [W.Drink{1n, R.Rate{7n, 2n}, [12n]}]

def disassembler_drinks() -> +List<W.Drink>:
  [W.Drink{1n, R.Rate{9n, 4n}, [13n]}]
