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

# ---- The goal is a liquid (GenPour.bend) ----
# What is wanted is in units a second. The last place of the list stands for the
# liquid: no item is ever there (16 is no item's id). A craft makes 0 of it. The
# toils are the ticks of work for one unit; without toils crafts are counted.

# melter: the items are scrap; it makes slag.
def melter() -> G.Maker:
  G.Maker{11n, 1n, 110n, True{}, 10n, 53687092, 536870912, 10n, 3n,
    [1n, 0n], 1n, 0n}

def slag() -> G.Recipe:
  G.Recipe{[8n, 16n], 1n, 1n, G.Grain{30n, 10n, 3n}, [melter()],
    [Rate.Rate{1n, 1n}, Rate.Rate{0n, 0n}],
    []}

# Units for one unit of the goal: none.
def slag_drinks() -> +List<W.Drink>:
  []

# spore-press: the items are spore-pod; it makes oil.
def spore_press() -> G.Maker:
  G.Maker{14n, 2n, 65n, True{}, 20n, 26843546, 536870912, 10n, 3n,
    [1n, 0n], 1n, 0n}

def oil() -> G.Recipe:
  G.Recipe{[13n, 16n], 1n, 1n, G.Grain{30n, 10n, 3n}, [spore_press()],
    [Rate.Rate{1n, 5n}, Rate.Rate{0n, 0n}],
    []}

# Units for one unit of the goal: none.
def oil_drinks() -> +List<W.Drink>:
  []

# cryofluid-mixer: the items are titanium; it makes cryofluid.
def cryofluid_mixer() -> G.Maker:
  G.Maker{8n, 2n, 165n, True{}, 120n, 8947849, 1073741824, 10n, 3n,
    [1n, 0n], 1n, 0n}

def cryofluid() -> G.Recipe:
  G.Recipe{[6n, 16n], 1n, 1n, G.Grain{30n, 10n, 3n}, [cryofluid_mixer()],
    [Rate.Rate{1n, 23n}, Rate.Rate{0n, 0n}],
    [G.Toil{8n, Rate.Rate{5n, 0n}}]}

# Units for one unit of the goal: water.
def cryofluid_drinks() -> +List<W.Drink>:
  [W.Drink{0n, Rate.Rate{1n, 0n}, [8n]}]
