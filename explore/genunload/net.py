"""The unloaders of a print: which makers the supply reaches directly, and which only through an unloader.
usage: net.py [name part...]    One line per print and item. Nothing here is proved."""
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'genauto'))
from classify import *

def net(d):
    """makers: their blocks. For each item: who gets it from the lines, and each unloader's (from, to) makers, sinks and belts."""
    p = Print(d); p.flow(); r = recipe(p); mk = {b: 'ABCDEFGHIJKL'[n] for n, b in enumerate(p.makers)}
    goal = r['outputItems'][0]['item'] if r['outputItems'] else None
    need = {i['item']: i['amount'] for i in r['inputItems']}; ul = [k for k, t in enumerate(p.B) if t.b == 'unloader']
    direct = {i: set() for i in need}
    for (h, i), o in p.go.items():
        if p.B[h[0]].b not in CRAFT and i in need: direct[i] |= {mk[x[0]] for x, _ in o if x[0] in mk}
    U = []
    for u in ul:
        near = [(j, e) for j, e in p.near[u]]; e = dict(at=(p.B[u].x, p.B[u].y), item=p.B[u].item, near=[mk.get(j, p.B[j].b) for j, _ in near], give={}, take={})
        for i in list(need) + [goal]:
            if i is None or p.B[u].item not in (None, i): continue
            e['take'][i] = [mk[j] for j, _ in near if j in mk]
            e['give'][i] = {}
            for j, dd in near:
                o = p.outs(j, dd, i)
                if o: e['give'][i][mk.get(j, p.B[j].b)] = sorted({mk.get(x[0], p.B[x[0]].b) for x, _ in o})
        U.append(e)
    return dict(p=p, r=r, k=len(mk), need=need, goal=goal, direct={i: ''.join(sorted(v)) for i, v in direct.items()}, U=U, T=int(r['craftTimeTicks']))

if __name__ == '__main__':
    for b, n, d in load(sys.argv[1:]):
        if study(d)['class_'][0] != '3': continue
        N = net(d); ms = 'ABCDEFGHIJKL'[:N['k']]
        print('%s  %d x %s, %d ticks, needs %s' % (n, N['k'], N['r']['name'], N['T'], ', '.join('%d %s' % (v, k) for k, v in N['need'].items())))
        for i in N['need']:
            only = [m for m in ms if m not in N['direct'][i]]
            print('   %-10s direct %-6s only by unloader %-6s from %s' % (i, N['direct'][i], ''.join(only), ' '.join('%d:%s' % (q, m) for m in only for q, u in enumerate(N['U']) if m in [x for v in u['give'].get(i, {}).values() for x in v])))
        for q, u in enumerate(N['U']): print('   U%d at %s %s beside %s; goal to %s' % (q, u['at'], u['item'] or 'unset', ' '.join(u['near']), [x for v in u['give'].get(N['goal'], {}).values() for x in v]))
