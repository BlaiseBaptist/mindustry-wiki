import Base
import ./ChainGlassClose.bend as Cl
import ./ChainOut.bend as Ot
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./PyraBelt.bend as Bl
import ./PyraLast.bend as La
import ./PyraOne.bend as On
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# The tables are checked for the speeds as numbers. The kernel must not compare the two forms inside the check of
# a table (it would run the check), so the speeds are exchanged by equations. Written by explore/chains2/gen/gen_close.py.

def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

def quick_is() -> {On.quick() == 43003360 : U32}:
  {==}

def quick_ok() -> M.Yes(Ta.pages_fine(Bl.ins(), Bl.ins(), On.quick(), 15n, True{})):
  %Equal.sym(U32, On.quick(), 43003360, quick_is()) : M.Yes(Ta.pages_fine(Bl.ins(), Bl.ins(), _, 15n, True{}))
  Bl.ins_closed()

def outs_ok() -> M.Yes(Ta.pages_fine(La.outs(), La.outs(), On.slow(), 29n, False{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(La.outs(), La.outs(), _, 29n, False{}))
  La.outs_closed()

# THE 4x2 THAT MAKES METAGLASS FROM LEAD AND SCRAP (8 tiles, cost 191) KEEPS UP AT EVERY RATE UP TO 3/2 A SECOND,
# whatever pattern the two raw items come in as long as they keep the guarantee, and for every neighbour order: under
# Nominal timing it delivers the metaglass, under Float the pulverizer does the work for it.
law chain_any:
  Up.AnyUp(Rs.metaglass_from_scrap(), Cl.chosen(), R.Rate{3n, 1n})

def chain_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    Cl.held(Bl.ins(), La.outs(), quick_ok(), outs_ok(), {==}, {==}, {==}, {==}, Ot.outs_nigh(), rs, gs, r, l, le, h, g)
