import Base
import ./GenBlocks.bend as G
import ./GenLiquids.bend as W
import ./Rate.bend as Rate

# The recipes whose maker drinks a liquid from outside, in the form of
# GenRecipes.bend, and what they drink (GenLiquids.Order). Written by
# explore/recipe/recipes.py from explore/facts/facts.json (Mindustry v160.9).
#
# The cultivator is the one on ground without spores (attribute 0).

# multi-press: the items are graphite, coal.
def multi_press() -> G.Maker:
  G.Maker{1n, 3n, 275n, True{}, 30n, 17895698, 536870912, 20n, 3n,
    [0n, 3n], 0n, 2n}

def graphite_with_water() -> G.Recipe:
  G.Recipe{[3n, 5n], 0n, 1n, G.Grain{60n, 20n, 6n}, [multi_press()],
    [Rate.Rate{0n, 1n}, Rate.Rate{3n, 1n}],
    []}

# Units for one item of the goal: water.
def graphite_with_water_drinks() -> +List<W.Drink>:
  [W.Drink{0n, Rate.Rate{3n, 1n}, [1n]}]

# plastanium-compressor: the items are titanium, plastanium.
def plastanium_compressor() -> G.Maker:
  G.Maker{5n, 2n, 335n, True{}, 60n, 8947849, 536870912, 10n, 3n,
    [2n, 0n], 1n, 1n}

def plastanium() -> G.Recipe:
  G.Recipe{[6n, 10n], 1n, 1n, G.Grain{30n, 10n, 3n}, [plastanium_compressor()],
    [Rate.Rate{2n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{5n, Rate.Rate{60n, 0n}}]}

# Units for one item of the goal: oil.
def plastanium_drinks() -> +List<W.Drink>:
  [W.Drink{2n, Rate.Rate{15n, 0n}, [5n]}]

# coal-centrifuge: the items are coal.
def coal_centrifuge() -> G.Maker:
  G.Maker{16n, 2n, 90n, True{}, 30n, 17895698, 536870912, 10n, 3n,
    [0n], 0n, 1n}

def coal_from_oil() -> G.Recipe:
  G.Recipe{[5n], 0n, 0n, G.Grain{30n, 10n, 3n}, [coal_centrifuge()],
    [Rate.Rate{0n, 0n}],
    []}

# Units for one item of the goal: oil.
def coal_from_oil_drinks() -> +List<W.Drink>:
  [W.Drink{2n, Rate.Rate{3n, 0n}, [16n]}]

# cultivator: the items are spore-pod.
def cultivator() -> G.Maker:
  G.Maker{18n, 2n, 60n, True{}, 100n, 5368709, 536870912, 10n, 3n,
    [0n], 0n, 1n}

def spores() -> G.Recipe:
  G.Recipe{[13n], 0n, 0n, G.Grain{30n, 10n, 3n}, [cultivator()],
    [Rate.Rate{0n, 0n}],
    [G.Toil{18n, Rate.Rate{100n, 0n}}]}

# Units for one item of the goal: water.
def spores_drinks() -> +List<W.Drink>:
  [W.Drink{0n, Rate.Rate{30n, 0n}, [18n]}]
