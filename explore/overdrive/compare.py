#!/usr/bin/env python3
"""python3 compare.py: overdriven prints of tests/fixtures/overdrive against the best plain ones known, as Markdown.
Plain: machines -> tiles, single prints; more machines come from up to 6 equal copies, score tiles x copies x 1.2^(copies-1).
Sources: silicon the proved and tested prints, the others claude/bend2-graphite and claude/bend2-metaglass (532b78c, 18fe7af), without the two that
jam (graphite k3-8x2, metaglass k2-3x4), pyratite 86ef4f3 and, for 3, own search; from 6 machines on also today's calculator (b5a7ef9)."""
import glob, json, math
UNIT = {'silicon': 1.5, 'graphite': 2 / 3, 'metaglass': 2.0, 'pyratite': 0.75}
PLAIN = {'silicon': {1: 8, 2: 12, 3: 18, 4: 24, 5: 28, 5.3: 32, 6: 35, 7: 40, 8: 45, 9: 50},
         'graphite': {1: 6, 2: 10, 4: 20, 5: 24, 6: 30, 10: 64}, 'metaglass': {1: 8, 2: 12, 3: 18, 4: 24, 5: 28, 6: 40, 10: 70},
         'pyratite': {1: 8, 2: 12, 3: 20, 6: 40, 10: 70}}
def best(options, rate):
    """(score, tiles, copies, rate) of the cheapest option reaching rate; options: [(rate, tiles)]"""
    return min(((t * c * 1.2 ** (c - 1), t, c, r * c) for r, t in options for c in range(1, 7) if r * c >= rate - 1e-6), default=(math.inf, 0, 0, 0))
for what, unit in UNIT.items():
    plain = [(k * unit, t) for k, t in PLAIN[what].items()]
    over = []
    for f in glob.glob(f'../../tests/fixtures/overdrive/{what}-*.json'):
        p = json.load(open(f)); m = p['name'].split(':')[1]
        if '+' in m: over.append((p['want'], p['width'] * p['height'], m, f"{p['width']}x{p['height']}", p['cost']))
    print(f'**{what}**\n\n| Machines | Rate/s | Print | Tiles | Cost | Plain score at that rate | Better |\n|---|--:|---|--:|--:|---|---|')
    for r, t, m, wh, cost in sorted(over):
        s, a, c, _ = best(plain, r)
        print(f"| {m.replace('+', ' + ')} | {r:.2f} | {wh} | {t} | {cost} | {s:.1f}{f' ({c} x {a})' if c > 1 else ''} | {'overdriven' if t < s - 1e-9 else 'equal' if abs(t - s) < 1e-9 else 'plain'} |")
    # score only changes just above a rate some option reaches
    top = max(r for r, *_ in over)
    edges = sorted({0.0} | {r * c for r, *_ in plain + over for c in range(1, 7) if r * c < top - 1e-6})
    wins = []
    for i, e in enumerate(edges):
        hi = edges[i + 1] if i + 1 < len(edges) else top
        if hi - e < 1e-6: continue
        if best([o[:2] for o in over], hi)[0] < best(plain, hi)[0] - 1e-9:
            if wins and abs(wins[-1][1] - e) < 1e-6: wins[-1][1] = hi
            else: wins.append([e, hi])
    print(f"\nOverdriven is better for rates in: {', '.join(f'({a:.2f}, {b:.2f}]' for a, b in wins)}; not looked at above {top:.2f}.\n")
