#!/usr/bin/env python3
# clock.py: an unset unloader's clock against every opponent, all states. At a step the opponent says of each item whether it can
# move (M), can but both ends are level (L: the turn is spent, nothing moves, the next step comes one tick later), or can't (N).
# "turn" of coal: a step that takes coal, or one at which coal is N (then a turn would have moved nothing).
# Prints, for coal and sand: the most visits from one turn to the next, and the fewest from one MOVE to the next move and turn.
from itertools import product
ORDER = {'sand': 'coal', 'coal': 'silicon', 'silicon': 'sand'}
def visit(timer, last, can, unit, full):
    now = timer + unit
    if now < full: return now, last, None
    i = last
    for _ in range(3):
        i = ORDER[i]
        if can[i] != 'N': return (now - full if can[i] == 'M' else min(now, full)), i, i
    return min(now, full), last, 'none'
def run(silicon, item, unit, full):
    items = ['sand', 'coal', 'silicon']
    start = {(0, 'silicon', 0, 99, 0)}; seen = set(start); todo = list(start); most = 0; least = 99; least_any = 99
    # state: timer, last, visits since the last turn, visits since the last move (capped)
    while todo:
        timer, last, k, m, _ = todo.pop()
        for c in product('MLN', repeat=3):
            can = dict(zip(items, c))
            if not silicon: can['silicon'] = 'N'
            t, l, got = visit(timer, last, can, unit, full)
            turn = got is not None and (got == item or can[item] == 'N'); move = got == item and can[item] == 'M'
            if turn: most = max(most, k + 1)
            if move: least = min(least, m + 1)
            if turn: least_any = min(least_any, k + 1)
            n = (t, l, 0 if turn else k + 1, 0 if move else min(m + 1, 99), 0)
            assert n[2] < 60
            if n not in seen: seen.add(n); todo.append(n)
    return most, least, least_any, len(seen)
for name, unit, full in [('Nominal', 11, 60)]:
    for who, si in [('6', True), ('8', False)]:
        for item in ['coal', 'sand']:
            print(name, who, item, 'most between turns %d, fewest between moves %d, fewest between turns %d (%d states)' % run(si, item, unit, full))
# Float: the timer's values are not few, so by hand: three steps are 3 * 11439011 / 2097152 = 16.37 ticks, two are 10.91, and after a move
# at most one unit is left on the timer: (11439011 - 2097152) / 2097152 = 4.45, so 5.
