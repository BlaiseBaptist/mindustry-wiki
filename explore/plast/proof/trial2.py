"""The 4x3 print for two compressors as the tick model runs it (GenBlocks), in Python, and
the invariant of its proof on random runs: order, turns, clocks and uneven titanium.

  python3 explore/plast/proof/trial2.py RUNS TICKS [SEED]

0, 1: the compressors (0 left, 1 right); 5: titanium belt into the underflow gate; 6: belt out
after the sorter; 7: a belt with nothing on it; 8: the end. The gate gives titanium to 0 while it
takes any, else to 1.
"""
import collections
import random
import sys

ONE, GAP, SLOW, FAST = 536870912, 214748368, 18790482, 43003360
K = 60


def rounded(s):
    if s < 1 << 24:
        return s
    sh = s.bit_length() - 24
    q, r = s >> sh, s & ((1 << sh) - 1)
    half = 1 << (sh - 1)
    if r > half or (r == half and q & 1):
        q += 1
    return q << sh


def lead(p, s): return min(rounded(p + s), ONE)
def above(a, b): return rounded(a - b) if b < a else 0
def follow(q, ahead, s): return min(rounded(q + min(above(above(ahead, GAP), q), s)), ONE)


class Pair:
    def __init__(self, rng):
        self.rng = rng
        self.gain, self.full = rng.choice([(8947849, ONE), (1, 60)])  # Float, Nominal
        self.x = rng.choice([K, K, K, 40, 7])
        self.style = rng.choice(['late', 'early', 'random', 'bursts', 'mixed'])
        self.period = rng.choice([15, 30, 60, 100, 200, 300, 450])
        self.order = [0, 1, 5, 6, 7, 8]
        rng.shuffle(self.order)
        self.a, self.made, self.prog = [0, 0], [0, 0], [0, 0]
        self.d, self.left = 0, [60, 60]
        self.g = self.level = self.clock = self.sold = self.time = self.kind = self.late = 0
        self.belts = {i: [[], ONE, 0] for i in (5, 6, 7)}
        self.crafts = 0
        self.warm = False

    def arrives(self):
        due = self.g + 4 * self.x > 60 * K
        s, r = self.style, self.rng.random()
        if s == 'early': return True
        if s == 'random': return due or r < .1
        if s == 'bursts': return due or self.time // self.period % 2 == 0
        if s == 'mixed':
            if self.time % self.period == 0: self.kind = self.rng.choice([0, 0, .05, .3, 1])
            return due or r < self.kind
        return due

    def out(self, i):
        b = self.belts[6]
        if len(b[0]) < 3 and GAP <= b[1]:
            if b[2] == 60: self.todo.append(6)
            b[0], b[2] = b[0] + [0], 0  # b[1] stays until the belt's own turn, as in the game
            return True
        return False

    def titanium(self):
        i = 0 if self.a[0] < 10 else 1
        if self.a[i] >= 10: return False
        self.a[i] += 1
        self.got = i
        return True

    def tick(self):
        self.time += 1
        self.clock = 0 if self.clock >= 19 else self.clock + 1
        self.fire = self.clock % 5 == 0
        self.came = self.arrives()
        self.level += self.came
        self.todo, self.done = self.order[:], []
        self.d += 2 * self.x
        b = self.belts[5]
        self.poured = 0
        for _ in range(6):
            if self.level >= 1 and len(b[0]) < 3 and GAP <= b[1]:
                if b[2] == 60: self.todo.append(5)
                b[0], b[2] = b[0] + [0], 0
                self.level -= 1
                self.poured += 1
        self.lost = self.level >= 5
        self.level = min(self.level, 5)
        self.g = 0 if self.level >= 5 else max(0, self.g + 4 * self.x - 60 * K * self.came)
        yield 'pour'
        while self.todo:
            i = self.todo.pop(0)
            if self.visit(i):
                if self.todo: self.todo.insert(0, self.todo.pop())
            else: self.done.append(i)
            yield i
        self.order = self.done
        self.warm = True

    def visit(self, i):
        self.gave = 0
        self.ended = False
        if i < 2:
            if self.warm and self.a[i] >= 2 and self.made[i] < 10:
                p = rounded(self.prog[i] + self.gain)
                if p < self.full:
                    self.prog[i], self.left[i] = p, max(1, self.left[i] - 1)
                    self.d = max(0, self.d - K)
                else:
                    self.prog[i] = p - self.full
                    self.d = max(0, self.d - K * self.left[i])
                    self.a[i] -= 2
                    self.left[i], self.ended = 60, True
                    self.crafts += 1
                    if not self.out(i): self.made[i] += 1
            if self.fire and self.made[i] and self.out(i): self.made[i] -= 1
        elif i in self.belts:
            b, s = self.belts[i], FAST if i == 5 else SLOW
            if not b[0]:
                b[1] = ONE
                b[2] += b[2] < 60
                return b[2] == 60
            ps = b[0]
            ps[0] = lead(ps[0], s)
            while ps and ps[0] >= ONE and (i == 6 or self.titanium()):
                ps.pop(0)
                self.gave += 1
                self.sold += i == 6
                if ps: ps[0] = lead(ps[0], s)
            for j in range(1, len(ps)): ps[j] = follow(ps[j], ps[j - 1], s)
            b[1] = min(ps) if ps else ONE
            b[2] = 0
        return False


least = collections.defaultdict(lambda: 10**9)


def le(name, a, b, who):
    assert a <= b, (name, a, b, who)
    least[name] = min(least[name], b - a)


def run(rng, ticks):
    """d: what is owed, in ticks of one compressor's work. a: titanium in both, n: on the belt, l: ticks to the end
    of both crafts. j: steps until the last one on the belt leaves room for another. c: the same for the belt out.
    f: visits still to come in this tick."""
    p = Pair(rng)
    j = c = 0
    for _ in range(ticks):
        for at in p.tick():
            f = {i: p.todo.count(i) for i in (0, 1, 5, 6)}
            b, o = p.belts[5], p.belts[6]
            n, a, l, d = len(b[0]), sum(p.a), sum(p.left), p.d
            j = max(0, -(-(GAP - b[1]) // FAST)) if n else 0
            c = max(0, -(-(GAP - o[1]) // SLOW)) if o[0] else 0
            who = (p.time, p.style, at, p.a, d, p.left, n, p.level, p.g / K, j, f)
            le('I', d + (90 + 2 * j) * K, (30 * (a + n) + l + 2 * f[5]) * K, who)
            if p.level == 0: le('II', 2 * (d + 120 * K), 2 * (30 * (a + n) + l) * K + p.g, who)
            le('III', d, (452 + f[0] + f[1]) * K, who)
            h = sum(p.made)
            if h:
                w = -p.clock % 5  # ticks to the next one with a dump
                le('IV', 3 * (17 * h + c), 51 + l + 9, who)
            le('n', n, 3, who)
            le('out belt', len(o[0]), 3, who)


if __name__ == '__main__':
    runs, ticks = int(sys.argv[1]), int(sys.argv[2])
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    for r in range(runs): run(random.Random(seed * 100003 + r), ticks)
    for k, v in least.items(): print(f'{k}: least room {v:.2f}')
