"""Writes model/GenRecipes.bend from explore/facts/facts.json.

In RECIPES one maker makes the goal and everything it needs comes from outside; in CHAINS
the first maker makes the goal and what the others make is made inside the print. Items are in the order of the
game's ids. All numbers come from facts.json; only which maker makes which recipe is said here.
"""
import json
import math
import struct
from fractions import Fraction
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

# With a liquid from outside. The game's ids of the liquids are the order in content/Liquids.java (from line 18).
WETS = [('graphite_with_water', 'multi-press'), ('plastanium', 'plastanium-compressor'), ('coal_from_oil', 'coal-centrifuge'), ('spores', 'cultivator')]
# The goal is a liquid (GenPour.bend).
POURS = [('slag', 'melter'), ('oil', 'spore-press'), ('cryofluid', 'cryofluid-mixer')]
LIQUIDS = ['water', 'slag', 'oil', 'cryofluid']
CHAINS = [('silicon_from_scrap', ['silicon-smelter', 'pulverizer']), ('metaglass_from_scrap', ['kiln', 'pulverizer']),
          ('pyratite_from_scrap', ['pyratite-mixer', 'pulverizer']), ('phase_from_scrap', ['phase-weaver', 'pulverizer']),
          ('surge_from_coal', ['surge-smelter', 'silicon-smelter']), ('blast_from_coal', ['blast-mixer', 'pyratite-mixer'])]


def f32(x):
    return struct.unpack('f', struct.pack('f', x))[0]


def maker(name, wet=False):
    place, b = MAKERS[name]
    ticks = int(b['craftTimeTicks'])
    assert ticks == b['craftTimeTicks'] and len(b['outputItems']) == 1
    assert bool(b['inputLiquids']) == wet and not b['outputLiquids'] and b['dumpTimeTicks'] == 5
    bits = 29
    while (f32(1 / ticks) * 2 ** bits) % 1:
        bits += 1
    assert bits <= 30, name
    return place, b, ticks, int(f32(1 / ticks) * 2 ** bits), 2 ** bits


def chain(fun, names, wet=False):
    """The recipe whose goal the first maker makes; what the others make is made inside the print."""
    ms = [maker(n, wet) for n in names]
    made = {ITEMS[b['outputItems'][0]['item']]: k for k, (_, b, *_) in enumerate(ms)}
    needs = [{ITEMS[x['item']]: x['amount'] for x in b['inputItems']} for _, b, *_ in ms]
    ids = sorted(set(made) | {i for n in needs for i in n})
    goal = ITEMS[ms[0][1]['outputItems'][0]['item']]
    # How many crafts each maker does for one item of the goal, and what comes from outside for it.
    crafts, uses = [Fraction(0)] * len(ms), dict.fromkeys(ids, Fraction(0))
    def want(i, n):
        if i not in made:
            uses[i] += n
            return
        k = made[i]
        c = n / ms[k][1]['outputItems'][0]['amount']
        crafts[k] += c
        for x, a in needs[k].items():
            want(x, c * a)
    want(goal, Fraction(1))
    assert all(crafts), 'a maker without use in ' + fun
    full = math.lcm(3, 10, *(b['itemCapacity'] for _, b, *_ in ms))
    first = ids.index(0) if 0 in ids else len(ids) - 1
    ns = lambda xs: '[' + ', '.join(f'{x}n' for x in xs) + ']'
    # A rate is written with the count of the goal's craft below the line, as it comes, not reduced.
    count = ms[0][1]['outputItems'][0]['amount']
    def rate(q):
        d = q.denominator if count % q.denominator else count
        return f'Rate.Rate{{{int(q * d)}n, {d - 1}n}}'
    out, defs = [], []
    for k, (n, (place, b, ticks, gain, whole)) in enumerate(zip(names, ms)):
        mk = n.replace('-', '_') + ('' if len(names) == 1 else '_in_' + fun)
        defs.append(mk + '()')
        o = b['outputItems'][0]
        out.append(f'''# {n}: the items are {', '.join(NAMES[i] for i in ids)}.
def {mk}() -> G.Maker:
  G.Maker{{{place}n, {b['size']}n, {sum(b['buildCost'].values())}n, {'True' if b['powerPerTick'] > 0 else 'False'}{{}}, {ticks}n, {gain}, {whole}, {b['itemCapacity']}n, {full // b['itemCapacity']}n,
    {ns(needs[k].get(i, 0) for i in ids)}, {ids.index(ITEMS[o['item']])}n, {o['amount']}n}}''')
    toils = ', '.join(f'G.Toil{{{place}n, {rate(c * ticks)}}}' for (place, _, ticks, *_), c in zip(ms, crafts) if not prompt(ticks))
    out.append(f'''def {fun}() -> G.Recipe:
  G.Recipe{{{ns(ids)}, {ids.index(goal)}n, {first}n, G.Grain{{{full}n, {full // 3}n, {full // 10}n}}, [{', '.join(defs)}],
    [{', '.join(rate(uses[i]) for i in ids)}],
    [{toils}]}}''')
    return out


def write():
    out = [HEAD]
    for fun, name in RECIPES:
        out += chain(fun, [name])
    out.append(CHAINED)
    for fun, names in CHAINS:
        out += chain(fun, names)
    (ROOT / 'model/GenRecipes.bend').write_text('\n\n'.join(out) + '\n')

    write_wet()
    write_gifts()


def pour(fun, name):
    """A recipe whose goal is a liquid. The last place of its list is no item."""
    place, b = MAKERS[name]
    ticks, liquid = int(b['craftTimeTicks']), b['outputLiquids'][0]
    assert ticks == b['craftTimeTicks'] and not b['outputItems'] and len(b['outputLiquids']) == 1
    bits = 29
    while (f32(1 / ticks) * 2 ** bits) % 1:
        bits += 1
    assert bits <= 30, name
    tick = Fraction(str(liquid['amountPerTick']))
    needs = {ITEMS[x['item']]: x['amount'] for x in b['inputItems']}
    ids, full = sorted(needs), math.lcm(3, 10, b['itemCapacity'])
    ns = lambda xs: '[' + ', '.join(f'{x}n' for x in xs) + ']'
    rate = lambda q: f'Rate.Rate{{{q.numerator}n, {q.denominator - 1}n}}'
    mk = name.replace('-', '_')
    drinks = [f"W.Drink{{{LIQUIDS.index(l['liquid'])}n, {rate(Fraction(str(l['amountPerTick'])) / tick)}, [{place}n]}}" for l in b['inputLiquids']]
    first = ids.index(0) if 0 in ids else len(ids)
    return [f'''# {name}: the items are {', '.join(NAMES[i] for i in ids)}; it makes {liquid['liquid']}.
def {mk}() -> G.Maker:
  G.Maker{{{place}n, {b['size']}n, {sum(b['buildCost'].values())}n, {'True' if b['powerPerTick'] > 0 else 'False'}{{}}, {ticks}n, {int(f32(1 / ticks) * 2 ** bits)}, {2 ** bits}, {b['itemCapacity']}n, {full // b['itemCapacity']}n,
    {ns([needs[i] for i in ids] + [0])}, {len(ids)}n, 0n}}''', f'''def {fun}() -> G.Recipe:
  G.Recipe{{{ns(ids + [len(NAMES)])}, {len(ids)}n, {first}n, G.Grain{{{full}n, {full // 3}n, {full // 10}n}}, [{mk}()],
    [{', '.join([rate(Fraction(needs[i]) / (tick * ticks)) for i in ids] + ['Rate.Rate{0n, 0n}'])}],
    [{'' if prompt(ticks) else f'G.Toil{{{place}n, {rate(1 / tick)}}}'}]}}''', f'''# Units for one unit of the goal: {', '.join(l['liquid'] for l in b['inputLiquids']) or 'none'}.
def {fun}_drinks() -> +List<W.Drink>:
  [{', '.join(drinks)}]''']


def write_wet():
    out = [WET]
    for fun, name in WETS:
        out += chain(fun, [name], True)
        place, b, ticks, *_ = maker(name, True)
        drinks = []
        for l in b['inputLiquids']:
            per = Fraction(str(l['amountPerTick'])) * ticks / b['outputItems'][0]['amount']
            drinks.append(f"W.Drink{{{LIQUIDS.index(l['liquid'])}n, Rate.Rate{{{per.numerator}n, {per.denominator - 1}n}}, [{place}n]}}")
        out.append(f'''# Units for one item of the goal: {', '.join(l['liquid'] for l in b['inputLiquids'])}.
def {fun}_drinks() -> +List<W.Drink>:
  [{', '.join(drinks)}]''')
    out.append(POURED)
    for fun, name in POURS:
        out += pour(fun, name)
    (ROOT / 'model/GenWetRecipes.bend').write_text('\n\n'.join(out) + '\n')


# One maker makes a liquid that another one drinks (GenGifts.bend). The first one makes the goal.
GIFTS = [('coal_from_spores', ['coal-centrifuge', 'spore-press']), ('plastanium_from_spores', ['plastanium-compressor', 'spore-press']),
         ('coal_from_water', ['coal-centrifuge', 'spore-press', 'cultivator']), ('plastanium_from_water', ['plastanium-compressor', 'spore-press', 'cultivator'])]


def gift_recipe(fun, names):
    ms = [MAKERS[n] for n in names]
    made = {ITEMS[o['item']]: k for k, (_, b) in enumerate(ms) for o in b['outputItems']}
    pours = {l['liquid']: k for k, (_, b) in enumerate(ms) for l in b['outputLiquids']}
    ids = sorted(set(made) | {ITEMS[x['item']] for _, b in ms for x in b['inputItems']}) + [len(NAMES)]
    crafts, uses, wet = [Fraction(0)] * len(ms), dict.fromkeys(ids, Fraction(0)), {}

    def craft(k, c):
        crafts[k] += c
        b = ms[k][1]
        for x in b['inputItems']:
            want(ITEMS[x['item']], c * x['amount'])
        for l in b['inputLiquids']:
            n = c * Fraction(str(l['amountPerTick'])) * int(b['craftTimeTicks'])
            per, who = wet.get(l['liquid'], (0, []))
            wet[l['liquid']] = per + n, who + [k]
            if l['liquid'] in pours:
                craft(pours[l['liquid']], n / batch(pours[l['liquid']]))

    def batch(k):
        return Fraction(str(ms[k][1]['outputLiquids'][0]['amountPerTick'])) * int(ms[k][1]['craftTimeTicks'])

    def want(i, n):
        if i in made:
            craft(made[i], n / ms[made[i]][1]['outputItems'][0]['amount'])
        else:
            uses[i] += n
    want(ITEMS[ms[0][1]['outputItems'][0]['item']], Fraction(1))
    full = math.lcm(3, 10, *(b['itemCapacity'] for _, b in ms))
    ns = lambda xs: '[' + ', '.join(f'{x}n' for x in xs) + ']'
    rate = lambda q: f'Rate.Rate{{{q.numerator}n, {q.denominator - 1}n}}'
    out, defs, toils = [], [], []
    for k, (n, (place, b)) in enumerate(zip(names, ms)):
        ticks = int(b['craftTimeTicks'])
        assert ticks == b['craftTimeTicks'] and crafts[k]
        bits = 29
        while (f32(1 / ticks) * 2 ** bits) % 1:
            bits += 1
        assert bits <= 30, n
        needs = {ITEMS[x['item']]: x['amount'] for x in b['inputItems']}
        item, count = (ITEMS[b['outputItems'][0]['item']], b['outputItems'][0]['amount']) if b['outputItems'] else (ids[-1], 0)
        defs.append(n.replace('-', '_') + '_in_' + fun)
        out.append(f'''# {n}: the items are {', '.join(NAMES[i] for i in ids[:-1])}, none.
def {defs[-1]}() -> G.Maker:
  G.Maker{{{place}n, {b['size']}n, {sum(b['buildCost'].values())}n, {'True' if b['powerPerTick'] > 0 else 'False'}{{}}, {ticks}n, {int(f32(1 / ticks) * 2 ** bits)}, {2 ** bits}, {b['itemCapacity']}n, {full // b['itemCapacity']}n,
    {ns(needs.get(i, 0) for i in ids)}, {ids.index(item)}n, {count}n}}''')
        if k not in pours.values() and not prompt(ticks):
            toils.append(f'G.Toil{{{place}n, {rate(crafts[k] * ticks)}}}')
    first = ids.index(0) if 0 in ids else len(ids) - 1
    order = sorted(wet, key=LIQUIDS.index)
    second = lambda k, side: rate(60 * Fraction(str(ms[k][1][side][0]['amountPerTick'])))
    out.append(f'''def {fun}() -> G.Recipe:
  G.Recipe{{{ns(ids)}, {ids.index(ITEMS[ms[0][1]['outputItems'][0]['item']])}n, {first}n, G.Grain{{{full}n, {full // 3}n, {full // 10}n}}, [{', '.join(d + '()' for d in defs)}],
    [{', '.join(rate(uses[i]) for i in ids)}],
    [{', '.join(toils)}]}}''')
    assert all(len(who) == 1 for _, who in wet.values())
    out.append(f'''# Units for one item of the goal: {', '.join(order)}.
def {fun}_drinks() -> +List<W.Drink>:
  [{', '.join(f"W.Drink{{{LIQUIDS.index(l)}n, {rate(wet[l][0])}, {ns(ms[k][0] for k in wet[l][1])}}}" for l in order)}]

# What one maker drinks of each a second at full speed.
def {fun}_full() -> +List<Rate.Rate>:
  [{', '.join(second(wet[l][1][0], 'inputLiquids') for l in order)}]

def {fun}_gifts() -> +List<Gf.Gift>:
  [{', '.join(f"Gf.Gift{{{LIQUIDS.index(l)}n, {ms[k][0]}n, {second(k, 'outputLiquids')}, {rate(batch(k))}, {rate(crafts[k])}}}" for l, k in pours.items())}]''')
    return out


def write_gifts():
    out = [GIVING]
    for fun, names in GIFTS:
        out += gift_recipe(fun, names)
    (ROOT / 'model/GenGiftRecipes.bend').write_text('\n\n'.join(out) + '\n')


GIVING = '''import Base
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
# No crafter needs a crafter's liquid to make a liquid.'''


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

CHAINED = '''# ---- Several kinds of maker in a print ----
# The makers take all that is made inside: none of it comes from outside or
# leaves. The toils are those of the makers with crafts that take longer than
# craftTime. If those do all their work, so do the others: what goes in has to
# come out as the goal, as only that may leave and a print holds only so much.'''

WET = '''import Base
import ./GenBlocks.bend as G
import ./GenLiquids.bend as W
import ./Rate.bend as Rate

# The recipes whose maker drinks a liquid from outside, in the form of
# GenRecipes.bend, and what they drink (GenLiquids.Order). Written by
# explore/recipe/recipes.py from explore/facts/facts.json (Mindustry v160.9).
#
# The cultivator is the one on ground without spores (attribute 0).'''

POURED = '''# ---- The goal is a liquid (GenPour.bend) ----
# What is wanted is in units a second. The last place of the list stands for the
# liquid: no item is ever there (16 is no item's id). A craft makes 0 of it. The
# toils are the ticks of work for one unit; without toils crafts are counted.'''

if __name__ == '__main__':
    write()
