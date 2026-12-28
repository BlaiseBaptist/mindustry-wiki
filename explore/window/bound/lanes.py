#!/usr/bin/env python3
"""The sharper program: as make.py, but every block that stores items (not the smelters) carries one
item type, and sorters and gates are followed one by one. BOUND.md explains the rows.
  python3 lanes.py > lanes.cert      options as in make.py"""
import itertools, sys
import make
from fractions import Fraction as Q
make.ROWS.clear(); make.COST.clear()
tiles, row = make.tiles, make.row
def total(terms): return ' + '.join(terms) if terms else '0'

tiles(4, 'k'); tiles(1, 'node Li Vi Ri J Uq Uo N'); tiles(9, 'Mi')
row('nodes', '14 node >= k + 1')
ORE = {'c': (Q(3, 2), Q(1, 20)), 's': (Q(3), Q(1, 10))}      # items a second a smelter burns, inlets a smelter

# Sorters and gates. A gate has own contacts with a coal source c, a sand source s, a silicon sink i, n
# unset or silicon unloaders that push silicon into it, e other gates and t smelters. use = what its smelters
# get through it. flt = it is a sorter that keeps coal and sand away from its sink. j = one junction beside it is
# both its source of item j and its sink: the two directions of a junction are separate stores.
kinds = []
for own in [''.join(x) for r in range(4) for x in itertools.combinations('csi', r)]:
    for j, n in itertools.product([''] + [x for x in 'cs' if x in own and 'i' in own], range(0, 4)):
        full = len(own) - len(j)
        for e in range(0, 5 - full - n):
            t = 4 - full - n - e
            for use in ([''.join(x) for r in range(1, 4) for x in itertools.combinations('csi', r)] if t else ['']):
                for flt in ((0, 1) if n or 'i' in own else (0,)):
                    if any(x not in own for x in use) and e == 0: continue
                    if n and 'i' not in own and e == 0: continue
                    if n and 'i' in own and not flt: continue
                    if flt and n + (t if 'i' in use else 0) > 2 and (n or 'i' in own): 
                        continue
                    kinds.append((own, n, e, t, use, flt, j))
def tag(g): return f"{g[0] or 'o'}{'n' if g[1] and 'i' not in g[0] else ''}{'f' if g[5] else ''}{'t' if g[3] else ''}"
def own_of(h): return ''.join(x for x in h if x in 'csi')
def name(g): return f"G_{g[0] or 'o'}_{g[1]}{g[2]}{g[3]}_{g[4] or 'o'}{'f' if g[5] else ''}{'_j' + g[6] if g[6] else ''}"
tags = sorted({tag(g) for g in kinds})
for g in kinds:
    own, n, e, t, use, flt, j = g; G = name(g); tiles(1, G)
    if e:
        z = {h: f'z_{G}_{h}' for h in tags}
        row(f'edges-{G}', f'{e} {G} >= ' + total(list(z.values())))
        for x in set(use) - set(own):
            row(f'reach-{G}-{x}', total([z[h] for h in tags if x in own_of(h)]) + f' >= {G}')
        # a smelter covers a corner of the tile it touches. With smelters and gates on all four sides one of
        # those corners lies beside a gate, so that gate touches a smelter too
        if t and e + t == 4: row(f'corner-{G}', total([z[h] for h in tags if 't' in h]) + f' >= {G}')
        if n and 'i' not in own:
            row(f'sink-{G}', total([z[h] for h in tags if 'i' in h and (flt or 'f' in h)]) + f' >= {G}')
        if flt and 'i' in own:
            room = 2 - n - (t if 'i' in use else 0)
            row(f'inputs-{G}', f'{room} {G} >= ' + total([z[h] for h in tags if 'n' in h and 'i' not in h]))
for a, b in itertools.combinations(tags, 2):                   # edges seen from both ends agree
    ab = [f'z_{name(g)}_{b}' for g in kinds if g[2] and tag(g) == a]
    ba = [f'z_{name(g)}_{a}' for g in kinds if g[2] and tag(g) == b]
    row(f'match-{a}-{b}', total(ab) + ' >= ' + total(ba)); row(f'match-{b}-{a}', total(ba) + ' >= ' + total(ab))
def gates(f): return [f'{f(g)} {name(g)}' for g in kinds if f(g)]

for x, (burn, inl) in ORE.items():
    tiles(1, f'L{x} E{x} I{x} Vf{x} Vo{x} R{x}'); tiles(9, f'Mt{x} Mr{x}')
    # need; f.. = flow into smelters, one contact gives at most what a smelter burns
    row(f'need-{x}', f'fE{x} + fI{x} + fV{x} + fR{x} + fJ{x} + fG{x} + fM{x} + fU{x} >= {burn} k')
    for b, o in (('E', f'oE{x}'), ('I', f'oI{x}'), ('V', f'Vf{x}'), ('R', f'oR{x}'), ('J', f'oJ{x}'), ('M', f'oM{x}')):
        row(f'contact-{b}{x}', f'{burn} {o} >= f{b}{x}')
    # inlets: I = unlinked end, IL = start of a chain, IV = belt, IR = router, IG = gate or sorter, IJ = junction
    row(f'inlets-{x}', f'I{x} + IL{x} + IV{x} + IR{x} + IG{x} + IJ{x} >= {inl} k')
    row(f'inlets-max-{x}', f'{inl} k + 1 >= I{x} + IL{x} + IV{x} + IR{x} + IG{x} + IJ{x}')
    # only the last inlet of an item may run at 11/s or less and be something else than a phase conveyor
    row(f'inlets-small-{x}', f'1 >= IV{x} + IR{x} + IG{x} + IJ{x}')
    # contacts from mover to mover: p..G into a gate, p..H into another block; q = the flow through them
    for b, tile, side, out in (('E', 'E', 3, 60), ('I', 'I', 3, 30), ('V', 'Vo', 1, 11), ('M', 'Mr', 12, 60)):
        inner = {'V': 0}.get(b, f'o{b}{x}'); flow = {'V': 0}.get(b, f'f{b}{x}')
        row(f'sides-{b}{x}', f'{side} {tile}{x} >= {inner} + p{b}{x}G + p{b}{x}H')
        row(f'rate-{b}{x}', f'{out} {tile}{x} >= {flow} + q{b}{x}G + q{b}{x}H')
        for d in 'GH': row(f'rate-{b}{x}{d}', f'{out} p{b}{x}{d} >= q{b}{x}{d}')
    row(f'edge-I{x}', f'2 I{x} >= oI{x}')      # an edge tile touches two smelters at most
    row(f'sides-R{x}', f'2 R{x} + 2 y{x} >= oR{x} + pR{x}G + pR{x}H + hR{x}'); row(f'count-R{x}', f'R{x} >= y{x}'); row(f'head-R{x}', f'hR{x} >= y{x}')
    row(f'head-J{x}', f'hJ{x} >= oJ{x} + pJ{x}G + pJ{x}H')
    for b in 'RJ':
        for d in 'GH': row(f'rate-{b}{x}{d}', f'60 p{b}{x}{d} >= q{b}{x}{d}')
    row(f'rate-Vf{x}', f'11 Vf{x} >= fV{x}')
    row(f'rate-U{x}', f'11 pU{x} >= qU{x}')
    row(f'sides-G{x}', total(gates(lambda g: g[3] if x in g[4] else 0)) + f' + bG{x} >= oG{x} + pG{x} + dG{x}')
    # such a junction ends at another gate, which hands it the item and leads the silicon out: d of its sides
    row(f'cross-{x}', f'dG{x} >= bJ{x} + ' + total(gates(lambda g: 1 if g[6] == x else 0)))
    # or the junction brings a gate one item and takes the other one from it
    row(f'swap-{x}', f'pJ{x}G >= bS + ' + total(gates(lambda g: 1 if g[6] == x else 0))); row(f'swap-out-{x}', f'bS >= bG{x}')
    row(f'cross-i{x}', total(gates(lambda g: g[3] if x in g[4] and 'i' in g[4] else 0)) + f' >= dG{x}')
    row(f'contact-G{x}', f'{burn} oG{x} >= fG{x}')
    # chains: a sender L for every end E, a contact (or an inlet) for every chain, belt, router group and junction lane
    row(f'chain-{x}', f'L{x} >= E{x}'); row(f'rate-L{x}', f'40 L{x} >= fE{x} + qE{x}G + qE{x}H')
    row(f'chain-M{x}', f'Mt{x} >= Mr{x}'); row(f'rate-Mt{x}', f'36 Mt{x} >= fM{x} + qM{x}G + qM{x}H')
    row(f'head-L{x}', f'hL{x} >= E{x}'); row(f'head-V{x}', f'hV{x} >= Vf{x} + Vo{x}'); row(f'head-M{x}', f'hM{x} >= Mr{x}')
    for b in 'LVRJ': row(f'inlet-{b}{x}', f'h{b}{x} >= I{b}{x}')
    row(f'heads-{x}', f'pE{x}H + pI{x}H + pV{x}H + pR{x}H + pJ{x}H + pM{x}H + pU{x} + pG{x} + dG{x} + IL{x} + IV{x} + IR{x} + IJ{x} >= hL{x} + hV{x} + hR{x} + hJ{x} + hM{x}')
    row(f'sources-G{x}', f'pE{x}G + pI{x}G + pV{x}G + pR{x}G + pJ{x}G + pM{x}G + IG{x} >= ' + total(gates(lambda g: 1 if x in g[0] else 0)))
    row(f'through-G{x}', f'qE{x}G + qI{x}G + qV{x}G + qR{x}G + qJ{x}G + qM{x}G + 11 IG{x} >= fG{x} + qG{x}')
    row(f'through-H{x}', f'qE{x}H + qI{x}H + qV{x}H + qR{x}H + qJ{x}H + qM{x}H + qU{x} + qG{x} + 30 IL{x} + 11 IV{x} + 11 IR{x} + 11 IJ{x} >= '
        f'fE{x} + qE{x}G + qE{x}H + fM{x} + qM{x}G + qM{x}H + fV{x} + qV{x}G + qV{x}H + fR{x} + qR{x}G + qR{x}H + fJ{x} + qJ{x}G + qJ{x}H')
# silicon
row('silicon', 'gL + gV + gR + gJ + gM + gU + gN + ' + total(gates(lambda g: g[3] if 'i' in g[4] else 0)) + ' >= k + dGc + dGs')
row('sides-Li', '3 Li >= gL'); row('sides-Vi', '3 Vi >= gV'); row('sides-Mi', '12 Mi >= gM')
row('sides-Ri', '2 Ri + yi >= gR'); row('count-Ri', 'Ri >= yi')
# a junction has two lines. A line works in both directions (b) only if one end hands over an item and takes
# another, which only a gate does
row('lines-J', '2 J + bJc + bJs + bS >= oJc + pJcG + pJcH + oJs + pJsG + pJsH + gJ')
row('both-J', 'gJ >= bJc + bJs'); row('both-Jc', 'oJc >= bJc'); row('both-Js', 'oJs >= bJs')
row('in-J', '2 J >= oJc + oJs'); row('out-J', '2 J >= gJ')
row('three-Uq', '3 Uq >= gU'); row('three-N', '3 N >= gN')
# an unloader that also moves coal or sand (N) needs a sorter between it and any block that stores silicon;
# where the others (Uq) put their silicon is not counted
G_n = total(gates(lambda g: g[1]))
row('out-N', G_n + ' >= N')
row('rate-Uq', '11 Uq >= 3/2 gU')
row('rate-U', '11 Uo + 11 N >= fUc + fUs + qUc + qUs + 3/2 gN'); row('rate-N', '11 N >= 3/2 gN'); row('sides-U', '3 Uo + 3 N >= pUc + pUs')

if __name__ == '__main__': make.main(sys.argv[1:])
