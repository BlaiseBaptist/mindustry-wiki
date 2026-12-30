"""Writes model/GenRecipes.bend from explore/facts/facts.json.

One maker makes the goal and everything it needs comes from outside. Items are in the order of the
game's ids. All numbers come from facts.json; only which maker makes which recipe is said here.
"""
import json
import math
import struct
from pathlib import Path

from clock import prompt

ROOT = Path(__file__).parent.parent.parent
FACTS = json.loads((ROOT / 'explore/facts/facts.json').read_text())
MAKERS = {c['name']: (i, c) for i, c in enumerate(FACTS['crafters'])}
# The game's ids are the order in which content/Items.java makes them (line 16 to 100).
NAMES = ('copper lead metaglass graphite sand coal titanium thorium scrap silicon plastanium phase-fabric '
         'surge-alloy spore-pod blast-compound pyratite').split()
ITEMS = {n: i for i, n in enumerate(NAMES)}
# Recipes with items and power only. The others wait for liquids.
RECIPES = [('silicon', 'silicon-smelter'), ('graphite', 'graphite-press'), ('metaglass', 'kiln'), ('pyratite', 'pyratite-mixer'),
           ('blast_compound', 'blast-mixer'), ('sand', 'pulverizer'), ('phase_fabric', 'phase-weaver'), ('surge_alloy', 'surge-smelter'),
           ('crucible_silicon', 'silicon-crucible')]


def f32(x):
    return struct.unpack('f', struct.pack('f', x))[0]


def maker(name):
    place, b = MAKERS[name]
    ticks = int(b['craftTimeTicks'])
    assert ticks == b['craftTimeTicks'] and len(b['outputItems']) == 1
    assert not b['inputLiquids'] and not b['outputLiquids'] and b['dumpTimeTicks'] == 5
    bits = 29
    while (f32(1 / ticks) * 2 ** bits) % 1:
        bits += 1
    assert bits <= 30, name
    return place, b, ticks, int(f32(1 / ticks) * 2 ** bits), 2 ** bits


def write():
    out = [HEAD]
    for fun, name in RECIPES:
        place, b, ticks, gain, whole = maker(name)
        needs = {ITEMS[x['item']]: x['amount'] for x in b['inputItems']}
        goal, count = b['outputItems'][0]['item'], b['outputItems'][0]['amount']
        ids = sorted(set(needs) | {ITEMS[goal]})
        full = math.lcm(3, 10, b['itemCapacity'])
        first = ids.index(0) if 0 in ids else len(ids) - 1
        names = [NAMES[i] for i in ids]
        ns = lambda xs: '[' + ', '.join(f'{x}n' for x in xs) + ']'
        mk = name.replace('-', '_')
        out.append(f'''# {name}: the items are {', '.join(names)}.
def {mk}() -> G.Maker:
  G.Maker{{{place}n, {b['size']}n, {sum(b['buildCost'].values())}n, {'True' if b['powerPerTick'] > 0 else 'False'}{{}}, {ticks}n, {gain}, {whole}, {b['itemCapacity']}n, {full // b['itemCapacity']}n,
    {ns(needs.get(i, 0) for i in ids)}, {ids.index(ITEMS[goal])}n, {count}n}}

def {fun}() -> G.Recipe:
  G.Recipe{{{ns(ids)}, {ids.index(ITEMS[goal])}n, {first}n, G.Grain{{{full}n, {full // 3}n, {full // 10}n}}, [{mk}()],
    [{', '.join(f'Rate.Rate{{{needs.get(i, 0)}n, {count - 1}n}}' for i in ids)}],
    [{'' if prompt(ticks) else f'G.Toil{{{place}n, Rate.Rate{{{ticks}n, {count - 1}n}}}}'}]}}''')
    (ROOT / 'model/GenRecipes.bend').write_text('\n\n'.join(out) + '\n')


HEAD = '''import Base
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
# The silicon crucible is the one on ground without heat (attribute 0).'''

if __name__ == '__main__':
    write()
