"""The 5x2 print for two presses as the tick model runs it (GenBlocks), in Python."""
ONE, GAP, SLOW, FAST = 536870912, 214748368, 18790482, 43003360
HALF, WIDE = 268435456, 375809632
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


def lead(p, s):
    return min(rounded(p + s), ONE)


def above(a, b):
    return rounded(a - b) if b < a else 0


def follow(q, ahead, s):
    return min(rounded(q + min(above(above(ahead, GAP), q), s)), ONE)


class Pair:
    """0, 1: presses; 3: belt out; 4: titanium belt before the sorter; 5: a belt with nothing on it; 6: the end."""

    def __init__(self, rng):
        self.rng = rng
        self.gain, self.full = rng.choice([(11930465, 1 << 30), (1, 90)])
        self.x = rng.choice([K, K, K, 40, 7])
        self.style = rng.choice(['late', 'early', 'random', 'bursts', 'mixed'])
        self.period = rng.choice([30, 60, 100, 200, 300, 450])
        self.order = [0, 1, 3, 4, 5, 6]
        rng.shuffle(self.order)
        self.near = [rng.choice([[2, 3], [3, 2]]) for _ in (0, 1)]
        self.a, self.made, self.prog, self.turn = [0, 0], [0, 0], [0, 0], [0, 0]
        self.d, self.left, self.age, self.wait = [0, 0], [90, 90], [0, 0], [0, 0]
        self.kind = 0
        self.flip = rng.random() < .5
        self.g = self.level = self.clock = self.sold = self.time = 0
        self.belts = {i: [[], ONE, 0] for i in (3, 4, 5)}
        self.todo, self.done = [], []

    def n(self):
        return len(self.belts[4][0])

    def next(self):
        # not flipped: to the right of south, west
        return 1 if self.flip else 0

    def arrives(self):
        due = self.g + 2 * self.x > 45 * K
        s, r = self.style, self.rng.random()
        if s == 'early':
            return True
        if s == 'random':
            return due or r < .1
        if s == 'bursts':
            return due or self.time // self.period % 2 == 0
        if s == 'mixed':
            if self.time % self.period == 0:
                self.kind = self.rng.choice([0, 0, .05, .3, 1])
            return due or r < self.kind
        return due

    def out(self, i):
        """One graphite of press i onto the belt out; True if it went."""
        b = self.belts[3]
        if len(b[0]) < 3 and WIDE < b[1]:
            if b[2] == 60:
                self.todo.append(3)
            b[0], b[2] = b[0] + [HALF], 0
            self.turn[i] = self.near[i].index(3) + 1
            self.bout = i
            return True
        return False

    def coal(self):
        """The sorter: to the side that takes it, in turn if both do."""
        ok = [self.a[0] < 10, self.a[1] < 10]
        if not any(ok):
            return False
        i = self.next() if all(ok) else ok.index(True)
        if all(ok):
            self.flip = not self.flip
        self.a[i] += 1
        self.got = i
        return True

    def tick(self):
        self.time += 1
        self.clock = 0 if self.clock >= 19 else self.clock + 1
        fire = self.clock % 5 == 0
        self.level += (came := self.arrives())
        self.todo, self.done = self.order[:], []
        for i in (0, 1):
            self.d[i] += self.x
        b = self.belts[4]
        for _ in range(6):
            if self.level >= 1 and len(b[0]) < 3 and GAP <= b[1]:
                if b[2] == 60:
                    self.todo.append(4)
                b[0], b[2] = b[0] + [0], 0
                self.level -= 1
        self.level = min(self.level, 5)
        self.g = 0 if self.level >= 5 else max(0, self.g + 2 * self.x - 45 * K * came)
        yield 'pour'
        while self.todo:
            i = self.todo.pop(0)
            slept = self.visit(i, fire)
            if slept:
                if self.todo:
                    self.todo.insert(0, self.todo.pop())
            else:
                self.done.append(i)
            yield i
        self.order = self.done

    def both_full(self):
        return min(self.a) >= 10

    def visit(self, i, fire):
        self.gave = self.shipped = self.ended = False
        self.empty_before = not self.belts[3][0]
        self.idle_before = self.empty_before and not any(self.made)
        if i < 2:
            self.age[i] += self.made[i] > 0
            self.wait[i] = max(0, self.wait[i] - 1)
            if self.a[i] >= 2 and self.made[i] < 10:
                p = rounded(self.prog[i] + self.gain)
                if p < self.full:
                    self.prog[i] = min(p, 1 << 30)
                    self.d[i] = max(0, self.d[i] - K)
                    self.left[i] -= 1
                else:
                    self.prog[i] = min(p - self.full, 1 << 30)
                    self.d[i] = max(0, self.d[i] - self.left[i] * K)
                    self.a[i] -= 2
                    self.ended = True
                    self.left[i], self.wait[i] = 90, 88
                    if not self.out(i):
                        self.made[i] += 1
                        self.age[i] = 0
            if fire and self.made[i] and self.out(i):
                self.made[i] -= 1
        elif i in self.belts:
            b, s = self.belts[i], FAST if i == 4 else SLOW
            if not b[0]:
                b[1] = ONE
                b[2] += b[2] < 60
                return b[2] == 60
            ps = b[0]
            ps[0] = lead(ps[0], s)
            while ps and ps[0] >= ONE and (i == 3 or self.coal()):
                ps.pop(0)
                self.gave |= i == 4
                self.shipped |= i == 3
                self.sold += i == 3
                if ps:
                    ps[0] = lead(ps[0], s)
            for j in range(1, len(ps)):
                ps[j] = follow(ps[j], ps[j - 1], s)
            b[1] = min(ps) if ps else ONE
            b[2] = 0
        return False
