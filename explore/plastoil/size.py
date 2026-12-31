#!/usr/bin/env python3
"""size.py CHAINSIZE: writes model/PlastOilSize.bend from BlastChainSize.bend of claude/bend2-blast (54f41ad9):
the same argument for a compressor and a press."""
import os,re,sys
ROOT=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'))
def sub(s,pairs):
    for a,b in pairs:
        assert a in s,a
        s=s.replace(a,b)
    return s
NAMES=[('blaster','compressor'),('igniter','presser')]
s=open(sys.argv[1]).read()
i,j=s.index('# No print that makes blast'),s.index('def Yes(b')
s=s[:i]+'''# No print that makes plastanium from titanium and spore pods with a compressor and a
# spore press of its own has fewer than 12 tiles (twelve). This follows from the rules
# a print must keep (GenLaw.legal): it holds two machines (2x2 each), a power node and
# an inlet for titanium, one for spore pods and an outlet. Of the boxes under 12 tiles
# only 2x5 and 5x2 have room for two machines and a node; there one tile is left beside
# the node, with an outer side on at most one side across and one up or down, and what
# stands outside the three ports would overlap (KilnSize).
# Written by explore/plastoil/size.py from BlastChainSize.bend (claude/bend2-blast 54f41ad9).

'''+s[j:]
s=sub(s,NAMES+[('blast_beside','comp_beside'),('pyra_beside','oil_beside'),('blast_is','comp_is'),('pyra_is','oil_is'),
 ('import ./GenRecipes.bend as Rs','import ./GenGiftRecipes.bend as Rs'),
 ('Rs.blast_mixer_in_blast_from_coal()','Rs.plastanium_compressor_in_plastanium_from_spores()'),
 ('Rs.pyratite_mixer_in_blast_from_coal()','Rs.spore_press_in_plastanium_from_spores()'),
 ('mixer_pick(Nat.is_eq(a0, 10n), a1, Nat.is_eq(a2, 50n), a3, Nat.is_eq(a4, 80n) && (U32.is_eq(a5, 13421773) && (U32.is_eq(a6, 1073741824) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [0n, 0n, 0n, 1n, 0n, 1n]) && (Nat.is_eq(a10, 4n) && Nat.is_eq(a11, 1n)))))))',
  'mixer_pick(Nat.is_eq(a0, 5n), a1, Nat.is_eq(a2, 335n), a3, Nat.is_eq(a4, 60n) && (U32.is_eq(a5, 8947849) && (U32.is_eq(a6, 536870912) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [2n, 0n, 0n, 0n]) && (Nat.is_eq(a10, 1n) && Nat.is_eq(a11, 1n)))))))'),
 ('mixer_pick(Nat.is_eq(a0, 9n), a1, Nat.is_eq(a2, 75n), a3, Nat.is_eq(a4, 80n) && (U32.is_eq(a5, 13421773) && (U32.is_eq(a6, 1073741824) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [2n, 2n, 1n, 0n, 0n, 0n]) && (Nat.is_eq(a10, 5n) && Nat.is_eq(a11, 1n)))))))',
  'mixer_pick(Nat.is_eq(a0, 14n), a1, Nat.is_eq(a2, 65n), a3, Nat.is_eq(a4, 20n) && (U32.is_eq(a5, 26843546) && (U32.is_eq(a6, 536870912) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [0n, 0n, 1n, 0n]) && (Nat.is_eq(a10, 3n) && Nat.is_eq(a11, 0n)))))))'),
 ('ten_nine','five_fourteen'),
 ('+a: {n == 10n : Nat}, +b: {n == 9n : Nat}','+a: {n == 5n : Nat}, +b: {n == 14n : Nat}'),
 ('{_ == 10n : Nat}; a) : {9n == 10n : Nat}','{_ == 5n : Nat}; a) : {14n == 5n : Nat}'),
 ('Equal.sym(Nat, 9n, 10n, c) : {Nat.is_eq(9n, _)','Equal.sym(Nat, 14n, 5n, c) : {Nat.is_eq(14n, _)'),
 ('A.eq_of_is_eq(a0, 10n, first_yes(Nat.is_eq(a0, 10n)','A.eq_of_is_eq(a0, 5n, first_yes(Nat.is_eq(a0, 5n)'),
 ('A.eq_of_is_eq(a0, 9n, first_yes(Nat.is_eq(a0, 9n)','A.eq_of_is_eq(a0, 14n, first_yes(Nat.is_eq(a0, 14n)'),
 ('sand: K.Source(ins, ts, L.bounds(ts), 1n)','sand: K.Source(ins, ts, L.bounds(ts), 2n)'),
 ('K.here(ins, 1n,','K.here(ins, 2n,'),('K.here_as(ins, 1n,','K.here_as(ins, 2n,'),
 ('grid, n, 0n, 1n, x','grid, n, 0n, 2n, x'),('grid, n, 1n, u, v','grid, n, 2n, u, v'),
 ('Rs.blast_from_coal()','Rs.plastanium_from_spores()'),
 ('L.supplied_ok(6n, 0n','L.supplied_ok(4n, 0n'),('L.supplied_ok(4n, 2n','L.supplied_ok(1n, 3n'),
 ('L.within(ins, 1n, S.nth_rate(bs, 1n)) && L.enough(ins, 1n, L.use(q, 1n))','L.within(ins, 2n, S.nth_rate(bs, 2n)) && L.enough(ins, 2n, L.use(q, 2n))'),
 ('EVERY PRINT WITH A BLAST MIXER AND A PYRATITE MIXER OF ITS OWN HAS','EVERY PRINT WITH A COMPRESSOR AND A SPORE PRESS OF ITS OWN HAS'),
  ('K.supply(ins, ts, q, 1n, ok, used(w, want)','K.supply(ins, ts, q, 2n, ok, used_pods(w, want)'),
 ('lead','titan'),('sand','pods'),('mixer','machine'),('Mixer','Machine'),
])
k=s.index('def used(w'); e=s.index('def ended')
u=s[k:e]
s=s[:e]+u.replace('used(','used_pods(').replace('R.Rate{2n, 0n}','R.Rate{5n, 1n}')+s[e:]
s=s.replace('# A blast machine in the rest','# A compressor in the rest').replace('# A pyra machine in the rest','# A press in the rest').replace('The print has a blast machine and a pyratite machine','The print has a compressor and a spore press')
open(ROOT+'/model/PlastOilSize.bend','w').write(s)
