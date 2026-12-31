"""Writes model/GenBare.bend: each function of model/GenBlocks.bend and GenLaw.bend but those that read a node's links does the same if
the nodes' lists of links are taken away. python3 explore/recipe/paste/bare.py > model/GenBare.bend"""
from lemmas import defs, params, Writer

strip = {'+List<Tile>': 'bares', 'Tile': 'bare', 'Maybe<&2, Tile>': 'barem', 'Maybe<&2, Spot>': 'spotm'}
skip = ('own_tile', 'relink', 'node_links', 'node_of', 'wire_one', 'wire', 'power', 'plant_of',
        'laser', 'L.bounds',  'find', 'hit', 'tile_at', 'cons_tile', 'tlen', 'shift', 'site_of', 'places_of', 'no_rows', 'dock_short', 'start')
order = list(defs)
targets = [n for n in order if n not in skip and any(t in strip for _, t in params(n)[0])]
two = ['Nil{} +o', 'Con{+t, +r} Nil{}']
rest = {'any_on': two, 'round': two, 'L.offer': two}
D = 'explore/recipe/paste/bare-'
Writer(strip, 'bare', targets + ['tlen'], {'List.get': 'bares', 'tile_at': 'barem', 'find': 'spotm'}, rest).write(order, D + 'head.bend', D + 'hand.bend', D + 'tail.bend')
