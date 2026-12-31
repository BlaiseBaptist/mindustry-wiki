"""Writes model/GenQuiet.bend: with the power of unlinked phase conveyors taken away each function of
model/GenBlocks.bend does the same. python3 explore/recipe/paste/quiet.py > model/GenQuiet.bend"""
from lemmas import defs, params, types, Writer

strip = {'+List<Part>': 'quiets', 'Maybe<&2, Part>': 'quietm'}
skip = ('parts', 'stacks', 'trays', 'part_at')
order = list(defs)[:list(defs).index('tick') + 1]
targets = [n for n in order if n not in skip and any(t in strip for _, t in params(n)[0])]
rest = {
    'move': ['None{} +y', 'Some{B.Stat{+tk, +td, +tu, +tl, +tg, +tt}} None{}'],
    **dict.fromkeys(['dump_one', 'offload_one'], [f'G.Moved{{G.{c}{{{", ".join("+" + f for f in fs)}}}, +v}}' for c, fs in types['Cell'] if c != 'Craft']),
}
D = 'explore/recipe/paste/quiet-'
Writer(strip, 'quiet', targets, {'List.get': 'quiets', 'part_at': 'quietm'}, rest).write(order, D + 'head.bend', D + 'hand.bend', D + 'tail.bend')
