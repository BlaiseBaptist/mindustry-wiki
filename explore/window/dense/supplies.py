#!/usr/bin/env python3
"""Writes the five supplies of a print as separate files: python3 supplies.py print.json DIR"""
import json, os, sys
for n, (coal, sand) in enumerate([(1, 1), (3, 1.8), (1, 1.8), (3, 1), (1.5, 1.5)]):
    d = json.load(open(sys.argv[1]))
    for i in d['inlets']:
        i['rate'] = min(i['rate'] * (coal if i['item'] == 'coal' else sand), 30 if i['rate'] > 11 else 11)
    base = os.path.basename(sys.argv[1])[:-5]
    d['name'] = f'{base} coal x{coal} sand x{sand}'
    json.dump(d, open(f'{sys.argv[2]}/{base}-{n}.json', 'w'))
