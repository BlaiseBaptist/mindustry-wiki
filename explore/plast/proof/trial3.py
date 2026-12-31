"""The invariant of the proof for two compressors, with the numbers the proof itself counts, on
random runs of trial2.py's 4x3.

  python3 explore/plast/proof/trial3.py RUNS TICKS [SEED]

i: steps the last titanium still needs before the belt has room, after this tick's turn. c: the same
for the belt out. z: ticks in which all the held plastanium gets out, but for the belt's room. The
deadline of an item: steps to the end at most (13 on the fast belt, 29 on the other).
"""
import random
import sys
from trial2 import Pair, K, least, le

V5, V6 = 43003360 - 32, 18790482 - 32
ONE, GAP = 536870912, 214748368


class Ghost(Pair):
    def __init__(self, rng):
        super().__init__(rng)
        self.i = self.c = self.z = 0
        self.q5, self.q6 = [], []
        self.wait = [0, 0]
        self.ready = False  # the belt out has room, and the next tick with a dump comes in time

    def out(self, i):
        before = sum(self.made)
        roomy = super().out(i)
        if self.ready and before: assert roomy
        if roomy:
            self.q6.append(max(29, self.q6[-1] + 12) if self.q6 else 29)
            self.c += 12
            if self.ended_now: self.z += 17
            self.ready = False
        elif self.ended_now:
            assert not self.ready
            self.z += 17
        return roomy

    def visit(self, i):
        self.ended_now = False
        if i < 2:
            old, crafts = list(self.left), self.crafts
            # one turn is: work, the craft's end, a dump
            self.ended_now = True
            fire, self.fire = self.fire, False
            r = super().visit(i)
            self.fire = fire
            if self.crafts > crafts:
                assert old[i] == 1 and self.wait[i] == 0, (old, self.wait)
                self.wait[i] = 59
            elif self.warm and self.a[i] >= 2: self.wait[i] = max(0, self.wait[i] - 1)
            self.ended_now = False
            if fire and self.made[i]:
                if self.out(i): self.made[i] -= 1
            return r
        if i == 5:
            n = len(self.belts[5][0])
            r = super().visit(i)
            if n:
                q = [e - 1 for e in self.q5][self.gave:]
                if q and self.belts[5][0][0] >= ONE:
                    q = [max(e, 1 + 5 * j) for j, e in enumerate(q)]
                    self.i = max(self.i, 4)
                self.q5 = q
            return r
        if i == 6:
            n = len(self.belts[6][0])
            r = super().visit(i)
            if n: self.q6 = [e - 1 for e in self.q6][self.gave:]
            return r
        return super().visit(i)


def run(rng, ticks):
    p = Ghost(rng)
    for _ in range(ticks):
        for at in p.tick():
            f = {i: p.todo.count(i) for i in (0, 1, 5, 6)}
            if at == 'pour':
                for _ in range(p.poured):
                    p.q5.append(max(13, p.q5[-1] + 5) if p.q5 else 13)
                    p.i += 5
                if not p.poured: p.i = max(0, p.i - 1)
                held = sum(p.made)
                if held and not p.ready and p.c == 0: p.ready = True
                p.c, p.z = max(0, p.c - 1), max(0, p.z - 1)
            n, pot = len(p.belts[5][0]), (30 * (sum(p.a) + len(p.belts[5][0])) + sum(p.left)) * K
            who = (p.time, p.style, at, p.a, p.made, p.d / K, p.left, n, p.level, p.g / K, p.i, p.c, p.z, p.q5, p.q6, p.ready, f)
            for q, (b, low, _), v, room, top in ((p.q5, p.belts[5], V5, 7, p.i + f[5]), (p.q6, p.belts[6], V6, 17, p.c + f[6])):
                assert len(q) == len(b), who
                for e, x in zip(q, b): assert e >= 1 and ONE <= x + e * v, who
                gap = 5 if v == V5 else 12
                for x, y in zip(q, q[1:]): assert x + gap <= y, who
                if q:
                    assert q[-1] <= room + top, who
                    assert ONE <= low + q[-1] * v, who
            le('Line', p.d + (90 + 2 * p.i) * K, pot, who)
            le('Low', (90 + 2 * p.i + f[0] + f[1]) * K, pot, who)
            if p.level == 0: le('Owed', 2 * (p.d + 120 * K), 2 * pot + p.g, who)
            le('Cap', p.d, (450 + f[0] + f[1]) * K, who)
            for a, l in zip(p.a, p.left): assert 1 <= l <= 60 and (a >= 2 or l == 60) and a <= 10, who
            le('Slack', 10 * p.z + 3 * (f[0] + f[1]), 3 * sum(p.wait) + 6, who)
            h, j = sum(p.made), -p.clock % 5
            if h == 0: le('Out0', p.c, p.z + 12, who)
            elif not p.ready: le('Out1', 17 * (h - 1) + p.c + 5, p.z, who)
            else:
                assert p.c == 0 and (not p.q6 or p.q6[-1] <= 17), who
                assert j or all(not m or f[i] for i, m in enumerate(p.made)), who
                le('Out2', 17 * (h - 1) + j, p.z, who)
            if h == 0: p.ready = False


if __name__ == '__main__':
    runs, ticks = int(sys.argv[1]), int(sys.argv[2])
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    for r in range(runs): run(random.Random(seed * 100003 + r), ticks)
    for k, v in least.items(): print(f'{k}: least room {v:.2f}')
