import Base
import ./GenBlocks.bend as G
import ./Rate.bend as Rate

# The recipes with items and power only, one kind of maker each. Written by
# explore/recipe/recipes.py from explore/facts/facts.json (Mindustry v160.9).
#
# A Maker: its place in the list of facts.json, size, build cost, power, craftTime, 1f / craftTime and 1
# in the same unit, itemCapacity, grain per item, needs, item made, how many.
# The unit is 2^-30, or 2^-29 where that is enough.
#
# A recipe has no toils if no craft of its maker takes longer than craftTime with
# the game's floats (explore/recipe/clock.py, tests/gen-clock.mjs); see GenLaw.Floats.
#
# Not here, since they need liquids: multi-press, plastanium-compressor,
# separator, disassembler, coal-centrifuge.
# The silicon crucible is the one on ground without heat (attribute 0).

# silicon-smelter: the items are sand, coal, silicon.
def silicon_smelter() -> G.Maker:
  G.Maker{2n, 2n, 55n, True{}, 40n, 13421773, 536870912, 10n, 3n,
    [2n, 1n, 0n], 2n, 1n}

def silicon() -> G.Recipe:
  G.Recipe{[4n, 5n, 9n], 2n, 2n, G.Grain{30n, 10n, 3n}, [silicon_smelter()],
    [Rate.Rate{2n, 0n}, Rate.Rate{1n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{2n, Rate.Rate{40n, 0n}}]}

# graphite-press: the items are graphite, coal.
def graphite_press() -> G.Maker:
  G.Maker{0n, 2n, 105n, False{}, 90n, 11930465, 1073741824, 10n, 3n,
    [0n, 2n], 0n, 1n}

def graphite() -> G.Recipe:
  G.Recipe{[3n, 5n], 0n, 1n, G.Grain{30n, 10n, 3n}, [graphite_press()],
    [Rate.Rate{0n, 0n}, Rate.Rate{2n, 0n}],
    []}

# kiln: the items are lead, metaglass, sand.
def kiln() -> G.Maker:
  G.Maker{4n, 2n, 120n, True{}, 30n, 17895698, 536870912, 10n, 3n,
    [1n, 0n, 1n], 1n, 1n}

def metaglass() -> G.Recipe:
  G.Recipe{[1n, 2n, 4n], 1n, 2n, G.Grain{30n, 10n, 3n}, [kiln()],
    [Rate.Rate{1n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{1n, 0n}],
    []}

# pyratite-mixer: the items are lead, sand, coal, pyratite.
def pyratite_mixer() -> G.Maker:
  G.Maker{9n, 2n, 75n, True{}, 80n, 13421773, 1073741824, 10n, 3n,
    [2n, 2n, 1n, 0n], 3n, 1n}

def pyratite() -> G.Recipe:
  G.Recipe{[1n, 4n, 5n, 15n], 3n, 3n, G.Grain{30n, 10n, 3n}, [pyratite_mixer()],
    [Rate.Rate{2n, 0n}, Rate.Rate{2n, 0n}, Rate.Rate{1n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{9n, Rate.Rate{80n, 0n}}]}

# blast-mixer: the items are spore-pod, blast-compound, pyratite.
def blast_mixer() -> G.Maker:
  G.Maker{10n, 2n, 50n, True{}, 80n, 13421773, 1073741824, 10n, 3n,
    [1n, 0n, 1n], 1n, 1n}

def blast_compound() -> G.Recipe:
  G.Recipe{[13n, 14n, 15n], 1n, 2n, G.Grain{30n, 10n, 3n}, [blast_mixer()],
    [Rate.Rate{1n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{1n, 0n}],
    [G.Toil{10n, Rate.Rate{80n, 0n}}]}

# pulverizer: the items are sand, scrap.
def pulverizer() -> G.Maker:
  G.Maker{15n, 1n, 55n, True{}, 40n, 13421773, 536870912, 10n, 3n,
    [0n, 1n], 0n, 1n}

def sand() -> G.Recipe:
  G.Recipe{[4n, 8n], 0n, 1n, G.Grain{30n, 10n, 3n}, [pulverizer()],
    [Rate.Rate{0n, 0n}, Rate.Rate{1n, 0n}],
    [G.Toil{15n, Rate.Rate{40n, 0n}}]}

# phase-weaver: the items are sand, thorium, phase-fabric.
def phase_weaver() -> G.Maker:
  G.Maker{6n, 2n, 325n, True{}, 120n, 8947849, 1073741824, 30n, 1n,
    [10n, 4n, 0n], 2n, 1n}

def phase_fabric() -> G.Recipe:
  G.Recipe{[4n, 7n, 11n], 2n, 2n, G.Grain{30n, 10n, 3n}, [phase_weaver()],
    [Rate.Rate{10n, 0n}, Rate.Rate{4n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{6n, Rate.Rate{120n, 0n}}]}

# surge-smelter: the items are copper, lead, titanium, silicon, surge-alloy.
def surge_smelter() -> G.Maker:
  G.Maker{7n, 3n, 230n, True{}, 75n, 7158279, 536870912, 20n, 3n,
    [3n, 4n, 2n, 3n, 0n], 4n, 1n}

def surge_alloy() -> G.Recipe:
  G.Recipe{[0n, 1n, 6n, 9n, 12n], 4n, 0n, G.Grain{60n, 20n, 6n}, [surge_smelter()],
    [Rate.Rate{3n, 0n}, Rate.Rate{4n, 0n}, Rate.Rate{2n, 0n}, Rate.Rate{3n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{7n, Rate.Rate{75n, 0n}}]}

# silicon-crucible: the items are sand, coal, silicon, pyratite.
def silicon_crucible() -> G.Maker:
  G.Maker{3n, 3n, 295n, True{}, 90n, 11930465, 1073741824, 30n, 1n,
    [6n, 4n, 0n, 1n], 2n, 8n}

def crucible_silicon() -> G.Recipe:
  G.Recipe{[4n, 5n, 9n, 15n], 2n, 3n, G.Grain{30n, 10n, 3n}, [silicon_crucible()],
    [Rate.Rate{6n, 7n}, Rate.Rate{4n, 7n}, Rate.Rate{0n, 7n}, Rate.Rate{1n, 7n}],
    []}

# ---- Several kinds of maker in a print ----
# The makers take all that is made inside: none of it comes from outside or
# leaves. The toils are those of the makers with crafts that take longer than
# craftTime. If those do all their work, so do the others: what goes in has to
# come out as the goal, as only that may leave and a print holds only so much.

# silicon-smelter: the items are sand, coal, scrap, silicon.
def silicon_smelter_in_silicon_from_scrap() -> G.Maker:
  G.Maker{2n, 2n, 55n, True{}, 40n, 13421773, 536870912, 10n, 3n,
    [2n, 1n, 0n, 0n], 3n, 1n}

# pulverizer: the items are sand, coal, scrap, silicon.
def pulverizer_in_silicon_from_scrap() -> G.Maker:
  G.Maker{15n, 1n, 55n, True{}, 40n, 13421773, 536870912, 10n, 3n,
    [0n, 0n, 1n, 0n], 0n, 1n}

def silicon_from_scrap() -> G.Recipe:
  G.Recipe{[4n, 5n, 8n, 9n], 3n, 3n, G.Grain{30n, 10n, 3n}, [silicon_smelter_in_silicon_from_scrap(), pulverizer_in_silicon_from_scrap()],
    [Rate.Rate{0n, 0n}, Rate.Rate{1n, 0n}, Rate.Rate{2n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{2n, Rate.Rate{40n, 0n}}, G.Toil{15n, Rate.Rate{80n, 0n}}]}

# kiln: the items are lead, metaglass, sand, scrap.
def kiln_in_metaglass_from_scrap() -> G.Maker:
  G.Maker{4n, 2n, 120n, True{}, 30n, 17895698, 536870912, 10n, 3n,
    [1n, 0n, 1n, 0n], 1n, 1n}

# pulverizer: the items are lead, metaglass, sand, scrap.
def pulverizer_in_metaglass_from_scrap() -> G.Maker:
  G.Maker{15n, 1n, 55n, True{}, 40n, 13421773, 536870912, 10n, 3n,
    [0n, 0n, 0n, 1n], 2n, 1n}

def metaglass_from_scrap() -> G.Recipe:
  G.Recipe{[1n, 2n, 4n, 8n], 1n, 3n, G.Grain{30n, 10n, 3n}, [kiln_in_metaglass_from_scrap(), pulverizer_in_metaglass_from_scrap()],
    [Rate.Rate{1n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{1n, 0n}],
    [G.Toil{15n, Rate.Rate{40n, 0n}}]}

# pyratite-mixer: the items are lead, sand, coal, scrap, pyratite.
def pyratite_mixer_in_pyratite_from_scrap() -> G.Maker:
  G.Maker{9n, 2n, 75n, True{}, 80n, 13421773, 1073741824, 10n, 3n,
    [2n, 2n, 1n, 0n, 0n], 4n, 1n}

# pulverizer: the items are lead, sand, coal, scrap, pyratite.
def pulverizer_in_pyratite_from_scrap() -> G.Maker:
  G.Maker{15n, 1n, 55n, True{}, 40n, 13421773, 536870912, 10n, 3n,
    [0n, 0n, 0n, 1n, 0n], 1n, 1n}

def pyratite_from_scrap() -> G.Recipe:
  G.Recipe{[1n, 4n, 5n, 8n, 15n], 4n, 4n, G.Grain{30n, 10n, 3n}, [pyratite_mixer_in_pyratite_from_scrap(), pulverizer_in_pyratite_from_scrap()],
    [Rate.Rate{2n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{1n, 0n}, Rate.Rate{2n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{9n, Rate.Rate{80n, 0n}}, G.Toil{15n, Rate.Rate{80n, 0n}}]}

# phase-weaver: the items are sand, thorium, scrap, phase-fabric.
def phase_weaver_in_phase_from_scrap() -> G.Maker:
  G.Maker{6n, 2n, 325n, True{}, 120n, 8947849, 1073741824, 30n, 1n,
    [10n, 4n, 0n, 0n], 3n, 1n}

# pulverizer: the items are sand, thorium, scrap, phase-fabric.
def pulverizer_in_phase_from_scrap() -> G.Maker:
  G.Maker{15n, 1n, 55n, True{}, 40n, 13421773, 536870912, 10n, 3n,
    [0n, 0n, 1n, 0n], 0n, 1n}

def phase_from_scrap() -> G.Recipe:
  G.Recipe{[4n, 7n, 8n, 11n], 3n, 3n, G.Grain{30n, 10n, 3n}, [phase_weaver_in_phase_from_scrap(), pulverizer_in_phase_from_scrap()],
    [Rate.Rate{0n, 0n}, Rate.Rate{4n, 0n}, Rate.Rate{10n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{6n, Rate.Rate{120n, 0n}}, G.Toil{15n, Rate.Rate{400n, 0n}}]}

# surge-smelter: the items are copper, lead, sand, coal, titanium, silicon, surge-alloy.
def surge_smelter_in_surge_from_coal() -> G.Maker:
  G.Maker{7n, 3n, 230n, True{}, 75n, 7158279, 536870912, 20n, 3n,
    [3n, 4n, 0n, 0n, 2n, 3n, 0n], 6n, 1n}

# silicon-smelter: the items are copper, lead, sand, coal, titanium, silicon, surge-alloy.
def silicon_smelter_in_surge_from_coal() -> G.Maker:
  G.Maker{2n, 2n, 55n, True{}, 40n, 13421773, 536870912, 10n, 6n,
    [0n, 0n, 2n, 1n, 0n, 0n, 0n], 5n, 1n}

def surge_from_coal() -> G.Recipe:
  G.Recipe{[0n, 1n, 4n, 5n, 6n, 9n, 12n], 6n, 0n, G.Grain{60n, 20n, 6n}, [surge_smelter_in_surge_from_coal(), silicon_smelter_in_surge_from_coal()],
    [Rate.Rate{3n, 0n}, Rate.Rate{4n, 0n}, Rate.Rate{6n, 0n}, Rate.Rate{3n, 0n}, Rate.Rate{2n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{7n, Rate.Rate{75n, 0n}}, G.Toil{2n, Rate.Rate{120n, 0n}}]}

# blast-mixer: the items are lead, sand, coal, spore-pod, blast-compound, pyratite.
def blast_mixer_in_blast_from_coal() -> G.Maker:
  G.Maker{10n, 2n, 50n, True{}, 80n, 13421773, 1073741824, 10n, 3n,
    [0n, 0n, 0n, 1n, 0n, 1n], 4n, 1n}

# pyratite-mixer: the items are lead, sand, coal, spore-pod, blast-compound, pyratite.
def pyratite_mixer_in_blast_from_coal() -> G.Maker:
  G.Maker{9n, 2n, 75n, True{}, 80n, 13421773, 1073741824, 10n, 3n,
    [2n, 2n, 1n, 0n, 0n, 0n], 5n, 1n}

def blast_from_coal() -> G.Recipe:
  G.Recipe{[1n, 4n, 5n, 13n, 14n, 15n], 4n, 5n, G.Grain{30n, 10n, 3n}, [blast_mixer_in_blast_from_coal(), pyratite_mixer_in_blast_from_coal()],
    [Rate.Rate{2n, 0n}, Rate.Rate{2n, 0n}, Rate.Rate{1n, 0n}, Rate.Rate{1n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{0n, 0n}],
    [G.Toil{10n, Rate.Rate{80n, 0n}}, G.Toil{9n, Rate.Rate{80n, 0n}}]}
