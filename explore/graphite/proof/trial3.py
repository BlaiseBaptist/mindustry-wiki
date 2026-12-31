"""The 8x2 print for three presses as the tick model runs it, and what a proof of it can use.
0 1 2: presses A B C; 3: belt out; 4: the belt in front of the first sorter; 7: the unloader.
Written from model/BLOCKS.md; not compared with the simulator state by state.

d: work the three owe together, in 1/60 ticks: grows by 3x a tick, falls by 60 for each press that works,
never below 0. stock: coal on the belt, waiting and in the presses. One coal is 45 ticks of work.
Checked on random runs:
  cap    d stays under 800 ticks of work.
  line   d <= 45 (stock - 6) + what is left of the three crafts + what the supply owes, but for 15 ticks.
         Every tick keeps the difference, except when coal is turned away because five wait.
  held   no press ever holds more than one graphite.
Why d must be counted for all three: below full speed press A takes up to half of the coal and works
ahead, so B and C each fall behind without end while the total doesn't.
Open for a proof: a bound for d while coal is turned away and C is still empty. The queue then keeps A
and B full, and the unloader brings C coal in at least one of four actions (22 ticks, C needs one in 45);
but how uneven B and C are must enter the bound, since the line alone allows an idle C with 28 coal around.

  python3 explore/graphite/proof/trial3.py RUNS TICKS [SEED]
"""
import random
import sys

ONE, GAP, SLOW, FAST = 536870912, 214748368, 18790482, 43003360
HALF, WIDE = 268435456, 375809632
K = 60


def rounded(s):
    if s < 1 << 24: return s
    sh = s.bit_length() - 24
    q, r = s >> sh, s & ((1 << sh) - 1)
    half = 1 << (sh - 1)
    if r > half or (r == half and q & 1): q += 1
    return q << sh


def lead(p, s): return min(rounded(p + s), ONE)


def above(a, b): return rounded(a - b) if b < a else 0


def follow(q, ahead, s): return min(rounded(q + min(above(above(ahead, GAP), q), s)), ONE)


class Trio:
    def __init__(self, rng, style=None):
        self.rng = rng
        self.gain, self.full = rng.choice([(11930465, 1 << 30), (1, 90)])
        self.unit, self.wait7 = rng.choice([(2097152, 11439011), (11, 60)])
        self.x = rng.choice([K, K, K, K, 40, 7])
        self.style = style or rng.choice(['late', 'early', 'random', 'bursts', 'mixed'])
        self.period = rng.choice([30, 60, 100, 200, 300, 450, 900])
        self.order = [0, 1, 2, 3, 4, 7]; rng.shuffle(self.order)
        self.near = [[3], [3, 9], [9]]        # B's graphite: belt out or second sorter (never: C refuses)
        self.a, self.made, self.prog = [0]*3, [0]*3, [0]*3
        self.left = [90]*3; self.d = 0
        self.flip = rng.random() < .5; self.flip2 = rng.random() < .5; self.flipg = 0
        self.timer = 0; self.last = 1
        self.ps = [[w, rng.randrange(3)] for w in rng.sample([1, 2, 8], 3)]   # who, unused for
        self.g = self.level = self.clock = self.sold = self.time = 0; self.kind = 0
        self.belts = {i: [[], ONE] for i in (3, 4)}
        self.todo, self.done = [], []; self.idle = [0]*3; self.took = [0]*3
    def arrives(self):
        due = self.g + 3 * self.x > 45 * K
        s, r = self.style, self.rng.random()
        if s == 'early': return True
        if s == 'random': return due or r < .1
        if s == 'bursts': return due or self.time // self.period % 2 == 0
        if s == 'mixed':
            if self.time % self.period == 0: self.kind = self.rng.choice([0, 0, .05, .3, 1])
            return due or r < self.kind
        return due
    def out(self, i):
        if i == 2: return False
        b = self.belts[3]
        if len(b[0]) < 3 and WIDE < b[1]:
            b[0] = b[0] + [HALF]; return True
        return False
    def side(self, i, j, name):
        ok = [self.a[i] < 10, self.a[j] < 10]
        if not any(ok): return None
        f = getattr(self, name)
        if all(ok):
            setattr(self, name, not f); return (i, j)[f]
        return (i, j)[ok.index(True)]
    def tick(self):
        self.time += 1; self.clock = (self.clock + 1) % 20
        self.level += (came := self.arrives())
        self.todo, self.done = self.order[:], []
        self.d += 3 * self.x
        b = self.belts[4]
        for _ in range(6):
            if self.level >= 1 and len(b[0]) < 3 and GAP <= b[1]:
                b[0] = b[0] + [0]; self.level -= 1
        self.level = min(self.level, 5)
        self.g = 0 if self.level >= 5 else max(0, self.g + 3 * self.x - 45 * K * came)
        for i in self.todo: self.visit(i, self.clock % 5 == 0)
    def visit(self, i, fire):
        if i < 3:
            if self.a[i] >= 2 and self.made[i] < 10:
                self.d = max(0, self.d - K)
                p = rounded(self.prog[i] + self.gain)
                if p < self.full: self.prog[i] = min(p, 1 << 30); self.left[i] -= 1
                else:
                    self.prog[i] = min(p - self.full, 1 << 30); self.d = max(0, self.d - (self.left[i]-1) * K)
                    self.a[i] -= 2; self.left[i] = 90
                    if not self.out(i): self.made[i] += 1
            else: self.idle[i] += 1
            if fire and self.made[i] and self.out(i): self.made[i] -= 1
        elif i == 7: self.lift()
        else:
            b, s = self.belts[i], FAST if i == 4 else SLOW
            if not b[0]: b[1] = ONE; return
            ps = b[0]; ps[0] = lead(ps[0], s)
            while ps and ps[0] >= ONE:
                if i == 4:
                    w = self.side(1, 0, 'flip')
                    if w is None: break
                    self.a[w] += 1; self.took[w] += 1
                else: self.sold += 1
                ps.pop(0)
                if ps: ps[0] = lead(ps[0], s)
            for j in range(1, len(ps)): ps[j] = follow(ps[j], ps[j - 1], s)
            b[1] = min(ps) if ps else ONE
    def lift(self):
        self.timer += self.unit
        self.acted = None
        if self.timer < self.wait7: return
        for q in ((self.last + 1) % 2, self.last):
            store = self.made if q == 0 else self.a
            def takes(w): return (q == 0 or self.a[1] < 10 or self.a[2] < 10) if w == 8 else (q == 1 and self.a[w] < 10)
            def gives(w): return w != 8 and store[w] > 0
            if any(gives(u) and takes(w) for u, _ in self.ps for w, _ in self.ps if u != w): break
        else:
            self.timer = min(self.timer, self.wait7); return
        self.last = q
        for p in self.ps: p[1] += 1
        load = lambda w: 0 if w == 8 else store[w]
        def cls(w): return 0 if takes(w) and not gives(w) else 2 if gives(w) and not takes(w) else 1
        self.ps.sort(key=lambda p: (cls(p[0]), load(p[0]), -p[1]))
        to = next(p for p in self.ps if takes(p[0])); fr = [p for p in self.ps if gives(p[0])][-1]
        if load(to[0]) == load(fr[0]) and takes(fr[0]):
            self.timer = min(self.timer, self.wait7); return
        to[1] = fr[1] = 0; self.timer -= self.wait7
        if to[0] == 8:
            if q == 0: self.sold += 1
            else:
                w = self.side(1, 2, 'flip2'); self.a[w] += 1; self.acted = (fr[0], w)
        else: store[to[0]] += 1; self.acted = (fr[0], to[0])
        store[fr[0]] -= 1


if __name__ == '__main__':
    runs, ticks = int(sys.argv[1]), int(sys.argv[2])
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    most, over = 0, -10**9
    for r in range(runs):
        t = Trio(random.Random(seed * 10**6 + r))
        for _ in range(ticks):
            t.tick()
            stock = sum(t.a) + len(t.belts[4][0]) + t.level
            most = max(most, t.d)
            over = max(over, t.d - (45 * K * (stock - 6) + K * sum(t.left) + t.g))
            assert t.d <= 800 * K and over <= 15 * K and max(t.made) <= 1, (r, t.time, t.a, t.d / K, over / K)
    print('held in', runs, 'runs; d at most', round(most / K, 1), 'ticks, over the line by', round(over / K, 1))
