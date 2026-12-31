"""Writes the chosen prints to tests/fixtures/banks/random/, and a list with every goal of the sorted ones for the testers.
   python3 explore/random/pick.py DIR-OF-SEARCH-RESULTS LIST"""
import json, sys
src, out = sys.argv[1:]
PICK = {'separator-1-mixed-4x2': 'mixed-2-n1-4x2-c2-0', 'separator-2-mixed-6x2': 'mixed-2-n2-6x2-c7-0', 'separator-3-mixed-6x3': 'mixed-2-n3-6x3-c9-0',
        'separator-4-mixed-6x4': 'mixed-2-n4-6x4-c15-0', 'separator-5-mixed-6x5': 'mixed-2-n5-6x5-c18-0', 'separator-6-mixed-7x5': 'mixed-2-n6-7x5-c24-0',
        'disassembler-1-mixed-4x3': 'mixed-3-n1-4x3-c5-0', 'disassembler-2-mixed-6x4': 'mixed-3-n2-6x4-c16-0', 'disassembler-3-mixed-9x4': 'mixed-3-n3-9x4-c73-0',
        'separator-1-sorted-4x2': 'sorted-2-n1-4x2-c5-0', 'separator-2-sorted-4x3': 'sorted-2-n2-4x3-c14-0', 'separator-3-sorted-10x2': 'sorted-2-n3-10x2-c42-0',
        'separator-3-sorted-7x3': 'sorted-2-n3-7x3-c17-0', 'disassembler-1-sorted-5x3': 'sorted-3-n1-5x3-c6-0', 'disassembler-2-sorted-6x4': 'sorted-3-n2-6x4-c20-0'}
# As random-check counts them, with the belts that are there.
COST = {'separator-1-mixed-4x2': 65, 'separator-1-sorted-4x2': 68, 'separator-2-mixed-6x2': 125, 'separator-2-sorted-4x3': 132, 'separator-3-mixed-6x3': 182, 'separator-3-sorted-7x3': 190, 'separator-3-sorted-10x2': 215, 'separator-4-mixed-6x4': 243, 'separator-5-mixed-6x5': 301, 'separator-6-mixed-7x5': 362, 'disassembler-1-mixed-4x3': 383, 'disassembler-1-sorted-5x3': 384, 'disassembler-2-mixed-6x4': 764, 'disassembler-2-sorted-6x4': 768, 'disassembler-3-mixed-9x4': 1193}
GOALS = {'separator': ['copper', 'lead', 'graphite', 'titanium'], 'disassembler': ['sand', 'graphite', 'titanium', 'thorium']}
lines = []
for name, f in PICK.items():
    p = json.load(open(f'{src}/{f}.json'))
    was, p['name'], p['cost'] = p['goal'], name, COST[name]
    if 'mixed' in name:
        p['goal'] = GOALS[name.split('-')[0]][0]
        lines.append(p)
    else:
        for g in GOALS[name.split('-')[0]]:
            q = json.loads(json.dumps(p))
            q['goal'], q['name'] = g, name + '-' + g
            for t in q['tiles']:
                if t.get('item') == was:
                    t['item'] = g
            lines.append(q)
    open(f'tests/fixtures/banks/random/{name}.json', 'w').write(json.dumps(p, separators=(',', ':')) + '\n')
open(out, 'w').write(''.join(json.dumps(p, separators=(',', ':')) + '\n' for p in lines))
