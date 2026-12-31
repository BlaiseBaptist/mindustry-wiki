#!/usr/bin/env python3
"""Writes model/ChainCrew.bend from model/FloorKind.bend, as explore/blast/chain/kind.py of session blast writes BlastKind.bend: that file
follows one place without a machine, this one follows the machines of all places. The walk through all blocks is the same."""
import os,re
ROOT=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'))
s=open(os.path.join(ROOT,'model/FloorKind.bend')).read()
head=s[:s.index('# A place of the plant that holds')]
rest=s[s.index('def lose_ok('):]
new='''# Each place of a plant keeps the machine it starts with or has none (step_clean),
# whatever comes in, under any timing (GenBlocks). k: for each place 0, or 1 + the
# number of its machine's kind. Written by explore/chains2/crew.py after
# FloorKind.bend, which follows one place without a machine.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def mark(c: G.Cell) -> Nat:
  match c:
    case G.Craft{m, held, p, turn}:
      1n+G.name_of(m)
    case o:
      0n

# No machine, or the one that the place has.
def allowed(a: Nat, b: Nat) -> Bool:
  match a:
    case 0n:
      True{}
    case 1n+n:
      Nat.is_eq(1n+n, b)

def bare(c: G.Cell, b: Nat) -> Bool:
  allowed(mark(c), b)

def clean(cs: +List<G.Cell>, +k: +List<Nat>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      Bool.and(bare(c, P.head0(k)), clean(r, P.tail0(k)))

def Fit(+w: G.Work, +k: +List<Nat>) -> Data:
  Yes(clean(G.cells_of(w), k))

def place(i: Nat, +k: +List<Nat>) -> Nat:
  match i:
    case 0n:
      P.head0(k)
    case 1n+j:
      place(j, P.tail0(k))

def place_of(i: Maybe<&2, Nat>, +k: +List<Nat>) -> Nat:
  match i:
    case None{}:
      0n
    case Some{j}:
      place(j, k)

def fits(i: Maybe<&2, Nat>, c: G.Cell, +k: +List<Nat>) -> Bool:
  bare(c, place_of(i, k))

def look(c: Maybe<&2, G.Cell>, b: Nat) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      bare(d, b)

def fits_at(i: Maybe<&2, Nat>, c: Maybe<&2, G.Cell>, +k: +List<Nat>) -> Bool:
  look(c, place_of(i, k))

def okay(-i: Maybe<&2, Nat>, -k: +List<Nat>) -> Yes(True{}):
  {==}

def seen_at(cs: +List<G.Cell>, j: Nat, +k: +List<Nat>, +y: Yes(clean(cs, k))) -> Yes(look(List.get(&2, G.Cell, cs, j), place(j, k))):
  match cs j:
    case Nil{} j:
      {==}
    case Con{+c, +r} 0n:
      R.and_l(bare(c, P.head0(k)), clean(r, P.tail0(k)), y)
    case Con{+c, +r} 1n+p:
      seen_at(r, p, P.tail0(k), R.and_r(bare(c, P.head0(k)), clean(r, P.tail0(k)), y))

def seen(+cs: +List<G.Cell>, i: Maybe<&2, Nat>, +k: +List<Nat>, y: Yes(clean(cs, k))) -> Yes(fits_at(i, G.cell_at(cs, i), k)):
  match i:
    case None{}:
      {==}
    case Some{+j}:
      seen_at(cs, j, k, y)

def set_clean(cs: +List<G.Cell>, i: Nat, +k: +List<Nat>, +c: G.Cell, +y: Yes(clean(cs, k)), +o: Yes(bare(c, place(i, k)))) -> Yes(clean(List.set(&2, G.Cell, cs, i, c), k)):
  match cs i:
    case Nil{} i:
      {==}
    case Con{+d, +r} 0n:
      R.and_i(bare(c, P.head0(k)), clean(r, P.tail0(k)), o, R.and_r(bare(d, P.head0(k)), clean(r, P.tail0(k)), y))
    case Con{+d, +r} 1n+p:
      R.and_i(bare(d, P.head0(k)), clean(List.set(&2, G.Cell, r, p, c), P.tail0(k)), R.and_l(bare(d, P.head0(k)), clean(r, P.tail0(k)), y),
        set_clean(r, p, P.tail0(k), c, R.and_r(bare(d, P.head0(k)), clean(r, P.tail0(k)), y), o))

'''
old='Bool.or(Bool.not(Nat.is_eq(i, k)), False{})'
assert rest.count(old)==5
rest=rest.replace(old,'Nat.is_eq(1n+G.name_of(m), place(i, k))').replace("e says that i isn't k","e says that m is what stands at i").replace('+k: Nat','+k: +List<Nat>')
rest=rest.replace("# A place without a machine stays one, whatever the inlets bring (h).","# Each place keeps its machine or has none, whatever the inlets bring (h).")
extra=''.join(f'import ./{n}.bend as {a}\n' for n,a in (('Ports','P'),) if f' as {a}\n' not in head)
open(os.path.join(ROOT,'model/ChainCrew.bend'),'w').write(head.rstrip('\n')+'\n'+extra+'\n'+new+rest)
