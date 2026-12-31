#!/usr/bin/env python3
"""Writes model/BlastKind.bend from model/FloorKind.bend (claude/bend2-floor 16ff6b50): where that file follows one place that has
no machine, this one follows all places that have no machine of one kind. The walk through all blocks is the same."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'..','..','..'))
s=open(os.path.join(ROOT,'model/FloorKind.bend')).read()
head=s[:s.index('# A place of the plant that holds')]
rest=s[s.index('def lose_ok('):]
new='''# A plant without a machine of one kind never gets one (step_clean), whatever comes in,
# under any timing (GenBlocks). k: the kind's number (GenBlocks.name_of). Written by
# explore/blast/chain/kind.py after FloorKind.bend, which has this for one place.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# No machine of the kind k.
def bare(c: G.Cell, +k: Nat) -> Bool:
  match c:
    case G.Craft{m, held, p, turn}:
      Bool.not(Nat.is_eq(G.name_of(m), k))
    case o:
      True{}

def clean(cs: +List<G.Cell>, +k: Nat) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      Bool.and(bare(c, k), clean(r, k))

def Fit(+w: G.Work, +k: Nat) -> Data:
  Yes(clean(G.cells_of(w), k))

def fits(-i: Maybe<&2, Nat>, c: G.Cell, +k: Nat) -> Bool:
  bare(c, k)

def look(c: Maybe<&2, G.Cell>, +k: Nat) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      bare(d, k)

def fits_at(-i: Maybe<&2, Nat>, c: Maybe<&2, G.Cell>, +k: Nat) -> Bool:
  look(c, k)

def okay(-i: Maybe<&2, Nat>, -k: Nat) -> Yes(True{}):
  {==}

def seen_at(cs: +List<G.Cell>, j: Nat, +k: Nat, +y: Yes(clean(cs, k))) -> Yes(look(List.get(&2, G.Cell, cs, j), k)):
  match cs j:
    case Nil{} j:
      {==}
    case Con{+c, +r} 0n:
      R.and_l(bare(c, k), clean(r, k), y)
    case Con{+c, +r} 1n+p:
      seen_at(r, p, k, R.and_r(bare(c, k), clean(r, k), y))

def seen(+cs: +List<G.Cell>, i: Maybe<&2, Nat>, +k: Nat, y: Yes(clean(cs, k))) -> Yes(fits_at(i, G.cell_at(cs, i), k)):
  match i:
    case None{}:
      {==}
    case Some{+j}:
      seen_at(cs, j, k, y)

def set_clean(cs: +List<G.Cell>, i: Nat, +k: Nat, +c: G.Cell, +y: Yes(clean(cs, k)), +o: Yes(bare(c, k))) -> Yes(clean(List.set(&2, G.Cell, cs, i, c), k)):
  match cs i:
    case Nil{} i:
      {==}
    case Con{+d, +r} 0n:
      R.and_i(bare(c, k), clean(r, k), o, R.and_r(bare(d, k), clean(r, k), y))
    case Con{+d, +r} 1n+p:
      R.and_i(bare(d, k), clean(List.set(&2, G.Cell, r, p, c), k), R.and_l(bare(d, k), clean(r, k), y), set_clean(r, p, k, c, R.and_r(bare(d, k), clean(r, k), y), o))

'''
old='Bool.or(Bool.not(Nat.is_eq(i, k)), False{})'
assert rest.count(old)==5
rest=rest.replace(old,'Bool.not(Nat.is_eq(G.name_of(m), k))').replace("e says that i isn't k","e says that m isn't of kind k").replace("# A place without a machine stays one, whatever the inlets bring (h).","# There is never a machine of kind k, whatever the inlets bring (h).")
open(os.path.join(ROOT,'model/BlastKind.bend'),'w').write(head+new+rest)
