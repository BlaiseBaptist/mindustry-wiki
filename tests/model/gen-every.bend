import Base
import ../../model/GenEvery.bend as Every
import ../../model/GenGenerate.bend as Gen
import ../../model/GenRecipes.bend as Rs
import ../../model/GenWetRecipes.bend as Wet

# No recipe has a maker of size 0, so best_of_all holds for each.

def solid_silicon() -> Every.Solid(Rs.silicon()):
  {==}

def solid_graphite() -> Every.Solid(Rs.graphite()):
  {==}

def solid_metaglass() -> Every.Solid(Rs.metaglass()):
  {==}

def solid_pyratite() -> Every.Solid(Rs.pyratite()):
  {==}

def solid_blast_compound() -> Every.Solid(Rs.blast_compound()):
  {==}

def solid_sand() -> Every.Solid(Rs.sand()):
  {==}

def solid_phase_fabric() -> Every.Solid(Rs.phase_fabric()):
  {==}

def solid_surge_alloy() -> Every.Solid(Rs.surge_alloy()):
  {==}

def solid_crucible_silicon() -> Every.Solid(Rs.crucible_silicon()):
  {==}

def solid_silicon_from_scrap() -> Every.Solid(Rs.silicon_from_scrap()):
  {==}

def solid_metaglass_from_scrap() -> Every.Solid(Rs.metaglass_from_scrap()):
  {==}

def solid_pyratite_from_scrap() -> Every.Solid(Rs.pyratite_from_scrap()):
  {==}

def solid_phase_from_scrap() -> Every.Solid(Rs.phase_from_scrap()):
  {==}

def solid_surge_from_coal() -> Every.Solid(Rs.surge_from_coal()):
  {==}

def solid_blast_from_coal() -> Every.Solid(Rs.blast_from_coal()):
  {==}

def solid_graphite_with_water() -> Every.Solid(Wet.graphite_with_water()):
  {==}

def solid_plastanium() -> Every.Solid(Wet.plastanium()):
  {==}

def solid_coal_from_oil() -> Every.Solid(Wet.coal_from_oil()):
  {==}

def solid_spores() -> Every.Solid(Wet.spores()):
  {==}

def solid_slag() -> Every.Solid(Wet.slag()):
  {==}

def solid_oil() -> Every.Solid(Wet.oil()):
  {==}

def solid_cryofluid() -> Every.Solid(Wet.cryofluid()):
  {==}

# Each takes some item from outside, so nothing_idle holds (not for coal from oil and spores).

def fed_silicon() -> Gen.Fed(Rs.silicon()):
  {==}

def fed_graphite() -> Gen.Fed(Rs.graphite()):
  {==}

def fed_metaglass() -> Gen.Fed(Rs.metaglass()):
  {==}

def fed_pyratite() -> Gen.Fed(Rs.pyratite()):
  {==}

def fed_blast_compound() -> Gen.Fed(Rs.blast_compound()):
  {==}

def fed_sand() -> Gen.Fed(Rs.sand()):
  {==}

def fed_phase_fabric() -> Gen.Fed(Rs.phase_fabric()):
  {==}

def fed_surge_alloy() -> Gen.Fed(Rs.surge_alloy()):
  {==}

def fed_crucible_silicon() -> Gen.Fed(Rs.crucible_silicon()):
  {==}

def fed_silicon_from_scrap() -> Gen.Fed(Rs.silicon_from_scrap()):
  {==}

def fed_metaglass_from_scrap() -> Gen.Fed(Rs.metaglass_from_scrap()):
  {==}

def fed_pyratite_from_scrap() -> Gen.Fed(Rs.pyratite_from_scrap()):
  {==}

def fed_phase_from_scrap() -> Gen.Fed(Rs.phase_from_scrap()):
  {==}

def fed_surge_from_coal() -> Gen.Fed(Rs.surge_from_coal()):
  {==}

def fed_blast_from_coal() -> Gen.Fed(Rs.blast_from_coal()):
  {==}

def fed_graphite_with_water() -> Gen.Fed(Wet.graphite_with_water()):
  {==}

def fed_plastanium() -> Gen.Fed(Wet.plastanium()):
  {==}

def fed_slag() -> Gen.Fed(Wet.slag()):
  {==}

def fed_oil() -> Gen.Fed(Wet.oil()):
  {==}

def fed_cryofluid() -> Gen.Fed(Wet.cryofluid()):
  {==}
