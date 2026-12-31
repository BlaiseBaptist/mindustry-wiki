import Base
import ./GenBlocks.bend as G
import ./GenGifts.bend as Gf
import ./GenLiquids.bend as W
import ./Rate.bend as Rate

# Recipes in which one maker makes a liquid for another (GenGifts.bend), in the
# form of GenRecipes.bend. Written by explore/recipe/recipes.py from
# explore/facts/facts.json (Mindustry v160.9). The place of a maker in facts.json
# is its name. The last place of each list is no item (16 is no item's id): a maker
# of a liquid makes 0 of it. What is counted of it are its crafts (gifts), so it has
# no toil.
#
# These are all the pairs of such crafters whose goal is a sure item: the melter's
# slag goes to the separator and the disassembler, which draw at random and aren't in
# GenBlocks; no crafter drinks cryofluid, only reactors, a generator and turrets.
# No crafter needs a crafter's liquid to make a liquid.

# coal-centrifuge: the items are coal, spore-pod, none.
def coal_centrifuge_in_coal_from_spores() -> G.Maker:
  G.Maker{16n, 2n, 90n, True{}, 30n, 17895698, 536870912, 10n, 3n,
    [0n, 0n, 0n], 0n, 1n}

# spore-press: the items are coal, spore-pod, none.
def spore_press_in_coal_from_spores() -> G.Maker:
  G.Maker{14n, 2n, 65n, True{}, 20n, 26843546, 536870912, 10n, 3n,
    [0n, 1n, 0n], 2n, 0n}

def coal_from_spores() -> G.Recipe:
  G.Recipe{[5n, 13n, 16n], 0n, 2n, G.Grain{30n, 10n, 3n}, [coal_centrifuge_in_coal_from_spores(), spore_press_in_coal_from_spores()],
    [Rate.Rate{0n, 0n}, Rate.Rate{1n, 1n}, Rate.Rate{0n, 0n}],
    []}

# Units for one item of the goal: oil.
def coal_from_spores_drinks() -> +List<W.Drink>:
  [W.Drink{2n, Rate.Rate{3n, 0n}, [16n]}]

# What one maker drinks of each a second at full speed.
def coal_from_spores_full() -> +List<Rate.Rate>:
  [Rate.Rate{6n, 0n}]

def coal_from_spores_gifts() -> +List<Gf.Gift>:
  [Gf.Gift{2n, 14n, Rate.Rate{18n, 0n}, Rate.Rate{6n, 0n}, Rate.Rate{1n, 1n}}]

# plastanium-compressor: the items are titanium, plastanium, spore-pod, none.
def plastanium_compressor_in_plastanium_from_spores() -> G.Maker:
  G.Maker{5n, 2n, 335n, True{}, 60n, 8947849, 536870912, 10n, 3n,
    [2n, 0n, 0n, 0n], 1n, 1n}

# spore-press: the items are titanium, plastanium, spore-pod, none.
def spore_press_in_plastanium_from_spores() -> G.Maker:
  G.Maker{14n, 2n, 65n, True{}, 20n, 26843546, 536870912, 10n, 3n,
    [0n, 0n, 1n, 0n], 3n, 0n}

def plastanium_from_spores() -> G.Recipe:
  G.Recipe{[6n, 10n, 13n, 16n], 1n, 3n, G.Grain{30n, 10n, 3n}, [plastanium_compressor_in_plastanium_from_spores(), spore_press_in_plastanium_from_spores()],
    [Rate.Rate{2n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{5n, 1n}, Rate.Rate{0n, 0n}],
    [G.Toil{5n, Rate.Rate{60n, 0n}}]}

# Units for one item of the goal: oil.
def plastanium_from_spores_drinks() -> +List<W.Drink>:
  [W.Drink{2n, Rate.Rate{15n, 0n}, [5n]}]

# What one maker drinks of each a second at full speed.
def plastanium_from_spores_full() -> +List<Rate.Rate>:
  [Rate.Rate{15n, 0n}]

def plastanium_from_spores_gifts() -> +List<Gf.Gift>:
  [Gf.Gift{2n, 14n, Rate.Rate{18n, 0n}, Rate.Rate{6n, 0n}, Rate.Rate{5n, 1n}}]

# coal-centrifuge: the items are coal, spore-pod, none.
def coal_centrifuge_in_coal_from_water() -> G.Maker:
  G.Maker{16n, 2n, 90n, True{}, 30n, 17895698, 536870912, 10n, 3n,
    [0n, 0n, 0n], 0n, 1n}

# spore-press: the items are coal, spore-pod, none.
def spore_press_in_coal_from_water() -> G.Maker:
  G.Maker{14n, 2n, 65n, True{}, 20n, 26843546, 536870912, 10n, 3n,
    [0n, 1n, 0n], 2n, 0n}

# cultivator: the items are coal, spore-pod, none.
def cultivator_in_coal_from_water() -> G.Maker:
  G.Maker{18n, 2n, 60n, True{}, 100n, 5368709, 536870912, 10n, 3n,
    [0n, 0n, 0n], 1n, 1n}

def coal_from_water() -> G.Recipe:
  G.Recipe{[5n, 13n, 16n], 0n, 2n, G.Grain{30n, 10n, 3n}, [coal_centrifuge_in_coal_from_water(), spore_press_in_coal_from_water(), cultivator_in_coal_from_water()],
    [Rate.Rate{0n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{18n, Rate.Rate{50n, 0n}}]}

# Units for one item of the goal: water, oil.
def coal_from_water_drinks() -> +List<W.Drink>:
  [W.Drink{0n, Rate.Rate{15n, 0n}, [18n]}, W.Drink{2n, Rate.Rate{3n, 0n}, [16n]}]

# What one maker drinks of each a second at full speed.
def coal_from_water_full() -> +List<Rate.Rate>:
  [Rate.Rate{18n, 0n}, Rate.Rate{6n, 0n}]

def coal_from_water_gifts() -> +List<Gf.Gift>:
  [Gf.Gift{2n, 14n, Rate.Rate{18n, 0n}, Rate.Rate{6n, 0n}, Rate.Rate{1n, 1n}}]

# plastanium-compressor: the items are titanium, plastanium, spore-pod, none.
def plastanium_compressor_in_plastanium_from_water() -> G.Maker:
  G.Maker{5n, 2n, 335n, True{}, 60n, 8947849, 536870912, 10n, 3n,
    [2n, 0n, 0n, 0n], 1n, 1n}

# spore-press: the items are titanium, plastanium, spore-pod, none.
def spore_press_in_plastanium_from_water() -> G.Maker:
  G.Maker{14n, 2n, 65n, True{}, 20n, 26843546, 536870912, 10n, 3n,
    [0n, 0n, 1n, 0n], 3n, 0n}

# cultivator: the items are titanium, plastanium, spore-pod, none.
def cultivator_in_plastanium_from_water() -> G.Maker:
  G.Maker{18n, 2n, 60n, True{}, 100n, 5368709, 536870912, 10n, 3n,
    [0n, 0n, 0n, 0n], 2n, 1n}

def plastanium_from_water() -> G.Recipe:
  G.Recipe{[6n, 10n, 13n, 16n], 1n, 3n, G.Grain{30n, 10n, 3n}, [plastanium_compressor_in_plastanium_from_water(), spore_press_in_plastanium_from_water(), cultivator_in_plastanium_from_water()],
    [Rate.Rate{2n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{5n, Rate.Rate{60n, 0n}}, G.Toil{18n, Rate.Rate{250n, 0n}}]}

# Units for one item of the goal: water, oil.
def plastanium_from_water_drinks() -> +List<W.Drink>:
  [W.Drink{0n, Rate.Rate{75n, 0n}, [18n]}, W.Drink{2n, Rate.Rate{15n, 0n}, [5n]}]

# What one maker drinks of each a second at full speed.
def plastanium_from_water_full() -> +List<Rate.Rate>:
  [Rate.Rate{18n, 0n}, Rate.Rate{15n, 0n}]

def plastanium_from_water_gifts() -> +List<Gf.Gift>:
  [Gf.Gift{2n, 14n, Rate.Rate{18n, 0n}, Rate.Rate{6n, 0n}, Rate.Rate{5n, 1n}}]
