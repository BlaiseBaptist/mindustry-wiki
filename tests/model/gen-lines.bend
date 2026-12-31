import Base
import ../../model/GenBlocks.bend as G
import ../../model/GenLineSum.bend as S
import ../../model/GenRecipes.bend as Rs
import ../../model/GenWetRecipes.bend as Wet
import ../../model/Machine.bend as M

# Lines of several blocks in prints of the banks: and that the kernel finds the sums as explore/genlines/serve.py does.
# Written by explore/genlines/sums.py. tight: with one more to spare it is False.

# oil-k5-6x5-phase, spore-pod: phase-conveyor, phase-conveyor, phase-conveyor, phase-conveyor, router
def oil_k5_6x5_phase_spore_pod() -> M.Yes(S.long_ok(Wet.spore_press(), 5n, 0n, [S.Block{10n, 5n, 2n, 5n}, S.Block{10n, 5n, 1n, 5n}, S.Block{10n, 3n, 2n, 6n}, S.Block{10n, 3n, 1n, 5n}, S.Block{1n, 2n, 1n, 3n}], 50n)):
  {==}

def oil_k5_6x5_phase_spore_pod_tight() -> M.No(S.long_ok(Wet.spore_press(), 5n, 0n, [S.Block{10n, 5n, 2n, 5n}, S.Block{10n, 5n, 1n, 5n}, S.Block{10n, 3n, 2n, 6n}, S.Block{10n, 3n, 1n, 5n}, S.Block{1n, 2n, 1n, 3n}], 51n)):
  {==}

# fluids/cryofluid-k1-4x2, titanium: conveyor, conveyor
def cryofluid_k1_4x2_titanium() -> M.Yes(S.long_ok(Wet.cryofluid_mixer(), 1n, 0n, [S.Block{3n, 1n, 12n, 42n}, S.Block{2n, 1n, 12n, 40n}], 1052n)):
  {==}

def cryofluid_k1_4x2_titanium_tight() -> M.No(S.long_ok(Wet.cryofluid_mixer(), 1n, 0n, [S.Block{3n, 1n, 12n, 42n}, S.Block{2n, 1n, 12n, 40n}], 1053n)):
  {==}

# fluids/cryofluid-k2-5x3, titanium: titanium-conveyor, router, bridge-conveyor, link, bridge-conveyor
def cryofluid_k2_5x3_titanium() -> M.Yes(S.long_ok(Wet.cryofluid_mixer(), 2n, 0n, [S.Block{3n, 2n, 5n, 19n}, S.Block{1n, 2n, 1n, 7n}, S.Block{10n, 1n, 1n, 4n}, S.Block{14n, 1n, 4n, 80n}, S.Block{10n, 1n, 1n, 7n}], 932n)):
  {==}

def cryofluid_k2_5x3_titanium_tight() -> M.No(S.long_ok(Wet.cryofluid_mixer(), 2n, 0n, [S.Block{3n, 2n, 5n, 19n}, S.Block{1n, 2n, 1n, 7n}, S.Block{10n, 1n, 1n, 4n}, S.Block{14n, 1n, 4n, 80n}, S.Block{10n, 1n, 1n, 7n}], 933n)):
  {==}

# fluids/oil-k1-4x2, spore-pod: conveyor, conveyor
def oil_k1_4x2_spore_pod() -> M.Yes(S.long_ok(Wet.spore_press(), 1n, 0n, [S.Block{3n, 1n, 12n, 42n}, S.Block{2n, 1n, 12n, 40n}], 152n)):
  {==}

def oil_k1_4x2_spore_pod_tight() -> M.No(S.long_ok(Wet.spore_press(), 1n, 0n, [S.Block{3n, 1n, 12n, 42n}, S.Block{2n, 1n, 12n, 40n}], 153n)):
  {==}

# fluids/oil-k2-4x3, spore-pod: titanium-conveyor, router
def oil_k2_4x3_spore_pod() -> M.Yes(S.long_ok(Wet.spore_press(), 2n, 0n, [S.Block{3n, 2n, 5n, 19n}, S.Block{1n, 2n, 1n, 7n}], 141n)):
  {==}

def oil_k2_4x3_spore_pod_tight() -> M.No(S.long_ok(Wet.spore_press(), 2n, 0n, [S.Block{3n, 2n, 5n, 19n}, S.Block{1n, 2n, 1n, 7n}], 142n)):
  {==}

# fluids/oil-k4-6x4, spore-pod: phase-conveyor, phase-conveyor, phase-conveyor, phase-conveyor, router
def oil_k4_6x4_spore_pod() -> M.Yes(S.long_ok(Wet.spore_press(), 4n, 0n, [S.Block{10n, 4n, 2n, 5n}, S.Block{10n, 4n, 1n, 5n}, S.Block{10n, 2n, 2n, 6n}, S.Block{10n, 2n, 1n, 5n}, S.Block{1n, 2n, 1n, 3n}], 81n)):
  {==}

def oil_k4_6x4_spore_pod_tight() -> M.No(S.long_ok(Wet.spore_press(), 4n, 0n, [S.Block{10n, 4n, 2n, 5n}, S.Block{10n, 4n, 1n, 5n}, S.Block{10n, 2n, 2n, 6n}, S.Block{10n, 2n, 1n, 5n}, S.Block{1n, 2n, 1n, 3n}], 82n)):
  {==}

# fluids/oil-k5-6x5, spore-pod: a block has too few places

# fluids/oil-k6-7x5, spore-pod: phase-conveyor, phase-conveyor, phase-conveyor, phase-conveyor, router
def oil_k6_7x5_spore_pod() -> M.Yes(S.long_ok(Wet.spore_press(), 6n, 0n, [S.Block{10n, 6n, 2n, 5n}, S.Block{10n, 6n, 1n, 5n}, S.Block{10n, 4n, 2n, 6n}, S.Block{10n, 4n, 1n, 5n}, S.Block{1n, 2n, 1n, 3n}], 19n)):
  {==}

def oil_k6_7x5_spore_pod_tight() -> M.No(S.long_ok(Wet.spore_press(), 6n, 0n, [S.Block{10n, 6n, 2n, 5n}, S.Block{10n, 6n, 1n, 5n}, S.Block{10n, 4n, 2n, 6n}, S.Block{10n, 4n, 1n, 5n}, S.Block{1n, 2n, 1n, 3n}], 20n)):
  {==}

# fluids/slag-k1-4x1, scrap: titanium-conveyor, titanium-conveyor
def slag_k1_4x1_scrap() -> M.Yes(S.long_ok(Wet.melter(), 1n, 0n, [S.Block{3n, 1n, 5n, 19n}, S.Block{2n, 1n, 5n, 18n}], 76n)):
  {==}

def slag_k1_4x1_scrap_tight() -> M.No(S.long_ok(Wet.melter(), 1n, 0n, [S.Block{3n, 1n, 5n, 19n}, S.Block{2n, 1n, 5n, 18n}], 77n)):
  {==}

# multi/crucible-k2-6x4-to-9.33, sand: titanium-conveyor, junction
def crucible_k2_6x4_to_9_33_sand() -> M.Yes(S.long_ok(Rs.silicon_crucible(), 2n, 0n, [S.Block{3n, 2n, 5n, 19n}, S.Block{6n, 0n, 1n, 33n}], 545n)):
  {==}

def crucible_k2_6x4_to_9_33_sand_tight() -> M.No(S.long_ok(Rs.silicon_crucible(), 2n, 0n, [S.Block{3n, 2n, 5n, 19n}, S.Block{6n, 0n, 1n, 33n}], 546n)):
  {==}

# multi/crucible-k2-6x4-to-9.33, coal: titanium-conveyor, junction
def crucible_k2_6x4_to_9_33_coal() -> M.Yes(S.long_ok(Rs.silicon_crucible(), 2n, 1n, [S.Block{3n, 2n, 5n, 19n}, S.Block{6n, 0n, 1n, 33n}], 1113n)):
  {==}

def crucible_k2_6x4_to_9_33_coal_tight() -> M.No(S.long_ok(Rs.silicon_crucible(), 2n, 1n, [S.Block{3n, 2n, 5n, 19n}, S.Block{6n, 0n, 1n, 33n}], 1114n)):
  {==}

# multi/crucible-k2-6x4-to-9.33, pyratite: titanium-conveyor, junction
def crucible_k2_6x4_to_9_33_pyratite() -> M.Yes(S.long_ok(Rs.silicon_crucible(), 2n, 3n, [S.Block{3n, 2n, 5n, 19n}, S.Block{6n, 2n, 1n, 33n}], 2501n)):
  {==}

def crucible_k2_6x4_to_9_33_pyratite_tight() -> M.No(S.long_ok(Rs.silicon_crucible(), 2n, 3n, [S.Block{3n, 2n, 5n, 19n}, S.Block{6n, 2n, 1n, 33n}], 2502n)):
  {==}

# multi/crucible-k2-8x3, coal: titanium-conveyor, junction, armored-conveyor
def crucible_k2_8x3_coal() -> M.Yes(S.long_ok(Rs.silicon_crucible(), 2n, 1n, [S.Block{3n, 2n, 5n, 19n}, S.Block{6n, 2n, 1n, 33n}, S.Block{3n, 2n, 5n, 20n}], 1589n)):
  {==}

def crucible_k2_8x3_coal_tight() -> M.No(S.long_ok(Rs.silicon_crucible(), 2n, 1n, [S.Block{3n, 2n, 5n, 19n}, S.Block{6n, 2n, 1n, 33n}, S.Block{3n, 2n, 5n, 20n}], 1590n)):
  {==}

