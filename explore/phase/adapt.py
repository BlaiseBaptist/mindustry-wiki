# Turns a print of another 2x2 recipe into prints for phase weavers: adapt.py OUT NAME FILE MACHINE GOAL A B
# A, B: its two raw items. Writes NAME-ab.json (A = thorium, B = sand) and NAME-ba.json, rates for full speed.
import json, sys
out, name, f, mach, goal, A, B = sys.argv[1:]
d = json.load(open(f)); k = sum(t['block'] == mach and not t.get('outside') for t in d['tiles'])
for v, (th, sa) in (('ab', (A, B)), ('ba', (B, A))):
    m = {th: 'thorium', sa: 'sand', goal: 'phase-fabric'}; e = json.loads(json.dumps(d)); e['name'] = f'{name}-{v}'
    if any(i['item'] not in m for i in e['inlets']): continue
    for t in e['tiles']:
        if t['block'] == mach: t['block'] = 'phase-weaver'
        if t.get('item'): t['item'] = m.get(t['item'], t['item'])
        if t['block'] == 'phase-conveyor' and t.pop('nowhere', None): t['to'] = None
    n = {}
    for i in e['inlets']: i['item'] = m[i['item']]; n[i['item']] = n.get(i['item'], 0) + 1
    for i in e['inlets']: i['rate'] = {'thorium': 2.0, 'sand': 5.0}[i['item']] * k / n[i['item']]
    e['want'] = k / 2; json.dump(e, open(f'{out}/{name}-{v}.json', 'w'))
