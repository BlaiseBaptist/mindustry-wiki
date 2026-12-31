#!/usr/bin/env python3
"""Tests the invariants of model/UnitRun.bend on random plans, supplies and update orders.

A tick: each inlet brings one item or none; a belt with room takes one from its backlog (at most five wait);
the belts that update early move, the factory works, the other belts move. Positions are 1/200 of a tile.
usage: invariant.py [seconds] [seed]"""
import random, sys, time

END, GAP, SPEED, OUT = 200, 80, 7, 18

class Lane:
    def __init__(s, a, room, early): s.a, s.room, s.early, s.stock, s.belt, s.level, s.o, s.b = a, room, early, 0, [], 0, 0, 0
    def last(s): return s.belt[-1] if s.belt else END
    def move(s):
        """The belt's update; front item first."""
        out, ahead = [], None
        for p in s.belt:
            q = min(p + SPEED, END) if ahead is None else max(p, min(p + SPEED, ahead - GAP))
            if q >= END and s.stock < s.room: s.stock += 1; ahead = None
            else: out.append(q); ahead = q
        s.belt = out

def run(rnd, ticks):
    T = rnd.choice([600, 900, 2100, 2400, 2700, rnd.randint(300, 1000)])
    most = 7 * (T + OUT) // 101
    needs = [rnd.randint(4, most) for _ in range(rnd.randint(1, 3))]
    lanes = [Lane(a, 2 * a + rnd.choice([0, 0, 3]), rnd.random() < .5) for a in needs]
    rd = rnd.choice([T + OUT, rnd.randint(T + OUT, 3 * T)]); rn = 1
    if rnd.random() < .3: k = rnd.randint(2, 9); rn, rd = k, k * (T + OUT) + rnd.randint(0, k)
    phase = left = held = t = 0
    mode = [rnd.choice('lfzr') for _ in lanes]
    worst = 0
    for t in range(1, ticks + 1):
        if rnd.random() < .003: mode = [rnd.choice('lfzr') for _ in lanes]
        for l, m in zip(lanes, mode):
            gn = rn * l.a
            must = l.o + gn - rd * l.b > rd - 1         # without an item the guarantee would break, unless full
            came = must or m == 'f' or (m == 'r' and rnd.random() < .1)
            l.came = came; l.level += came
            if len(l.belt) < 3 and l.last() >= GAP and l.level: l.level -= 1; l.belt.append(0)
            l.level = min(l.level, 5)
            if l.level == 5: l.o = l.b = 0
            else: l.o += gn; l.b += came
        for l in lanes:
            if l.early: l.move()
        if phase >= T: phase += 1; 
        elif all(l.stock >= l.a for l in lanes):
            phase += 1
            if phase == T:
                held = 1
                for l in lanes: l.stock -= l.a
        if phase == T + OUT: phase = 0; left += 1; held = 0
        for l in lanes:
            if not l.early: l.move()
        assert rn * t <= rd * left + rn * phase + 2 * rd + rn, ('lag', t)
        for l in lanes:
            gn, got = rn * l.a, l.a * (left + held) + l.stock
            n = len(l.belt)
            assert l.o <= rd * l.b + rd - 1
            assert gn * t + rd * l.b + 4 * rd <= rd * (got + n + l.level + l.a) + l.o, ('A', t, T, needs)
            weight = max(0, 87 - l.last()) if l.belt else 0
            assert 7 * gn * t + gn * weight + 14 * rd <= 7 * rd * (got + n + l.a), ('B', t, T, needs, l.a, l.room)
        worst = max(worst, (rn * t - rd * left) / rd)
    return worst

if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 20); rnd = random.Random(int(sys.argv[2]) if len(sys.argv) > 2 else 1)
    n, worst = 0, 0
    while time.time() < end: worst = max(worst, run(rnd, 12000)); n += 1
    print(n, 'runs of 12000 ticks, invariants hold; furthest behind:', round(worst, 3), 'units (3 proved)')
