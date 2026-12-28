"""A tick simulator transcribed from model/Machine.bend (Nominal timing),
generalised to the port rules P1-P7: any number of coal and sand inlets,
each with its own rate and its own feed side, and any number of outlets
(every belt that points out of the print's tight box is an outlet).

It is a filter for solver candidates, not a proof. Differences from
Machine.bend are listed in README.md.
"""
from fractions import Fraction

ONE = 536870912          # 1.0 in units of 2^-29
GAP = 214748368          # 0.4f
SIDE_GAP = 375809632     # 0.7f
MIDDLE = 268435456       # 0.5
SPEED = {'conveyor': 18790482, 'titanium': 43003360}
DX = [1, 0, -1, 0]
DY = [0, 1, 0, -1]
COAL, SAND, SIL = 'c', 'a', 's'


def rounded(s):
    """Round a sum below 2^32 to 24 significant bits, ties to even."""
    n = s.bit_length()
    if n <= 24:
        return s
    sh = n - 24
    half = 1 << (sh - 1)
    q, r = divmod(s, 1 << sh)
    if r > half or (r == half and q & 1):
        q += 1
    return q << sh


def above(a, b):
    return rounded(a - b) if b < a else 0


def lead(p, speed, limit):
    return min(min(rounded(p + speed), limit), ONE)


def follow(q, ahead, speed, limit):
    return min(min(rounded(q + min(above(above(ahead, GAP), q), speed)), limit), ONE)


def in_range(nx, ny, sx, sy):
    def reach(n, s):
        return max(0, 2 * s - (2 * n + 1)) + max(0, (2 * n + 1) - (2 * s + 4))
    return reach(nx, sx) ** 2 + reach(ny, sy) ** 2 < 144


class Fault(Exception):
    pass


class Machine:
    """tiles: list of (block, x, y, rot), block in smelter, conveyor, titanium, node.
    inlets: list of (tile index, item, Fraction rate per tick, side) where side
    is True when the feed enters the belt from the side.
    links: dict node index -> list of smelter indices it links (<= 9 each).
    dummies: append one idle belt per inlet and one fixed sink per outlet to
    the update order, as Machine.bend appends the trial's feeders and sink."""

    def __init__(self, tiles, inlets, links=None, dummies=True, strict_inlets=False, timing='nominal'):
        self.tiles = tiles
        # Nominal: 1 a tick up to 40. Float: 1f/40f a tick up to 1f, as the game.
        self.gain, self.full = {'nominal': (1, 40), 'float': (13421773, ONE),
                                # stress test, not the game: one craft in 50 takes 41
                                # ticks, so the phase of the crafts against the feeds and
                                # the 5-tick unload clock sweeps all values fast
                                'drift': (1000, 40020)}[timing]
        self.strict = strict_inlets
        where = {}
        for i, (b, x, y, r) in enumerate(tiles):
            sz = 2 if b == 'smelter' else 1
            for dx in range(sz):
                for dy in range(sz):
                    assert (x + dx, y + dy) not in where, 'overlap'
                    where[x + dx, y + dy] = i
        self.where = where
        xs = [c[0] for c in where]
        ys = [c[1] for c in where]
        self.box = (min(xs), min(ys), max(xs), max(ys))
        nodes = [i for i, t in enumerate(tiles) if t[0] == 'node']
        if links is None:
            links = auto_links(tiles)
        powered = set()
        for n in nodes:
            nx, ny = tiles[n][1], tiles[n][2]
            assert len(links.get(n, [])) <= 9
            for s in links.get(n, []):
                assert tiles[s][0] == 'smelter' and in_range(nx, ny, tiles[s][1], tiles[s][2])
                powered.add(s)
            for s, t in enumerate(tiles):
                if t[0] == 'smelter' and touch(t[1], t[2], nx, ny) is not None:
                    powered.add(s)
        self.powered = powered
        # parts
        self.parts = []
        self.outlets = []
        for i, (b, x, y, r) in enumerate(tiles):
            if b == 'smelter':
                self.parts.append(('oven', i in powered, self.outs(i)))
            elif b == 'node':
                self.parts.append(('fixed',))
            else:
                fx, fy = x + DX[r], y + DY[r]
                if not self.in_box(fx, fy):
                    self.parts.append(('track', SPEED[b], ('sink',), False))
                    self.outlets.append(i)
                else:
                    t = where.get((fx, fy))
                    if t is None or tiles[t][0] == 'node':
                        ex = ('wall',)
                    elif tiles[t][0] == 'smelter':
                        ex = ('into', t, False)
                    else:
                        ex = meet(t, r, tiles[t][3])
                    self.parts.append(('track', SPEED[b], ex, ex[0] == 'into' and not ex[2]
                                       and tiles[ex[1]][0] != 'smelter'))
        self.inlets = []
        for (i, item, rate, side) in inlets:
            rate = Fraction(rate)
            self.inlets.append((i, item, rate.numerator, rate.denominator, side))
        self.n_real = len(tiles)
        self.order0 = [i for i, t in enumerate(tiles) if t[0] != 'node']
        if dummies:
            for _ in self.inlets:
                self.parts.append(('track', SPEED['conveyor'], ('wall',), False))
            for _ in self.outlets:
                self.parts.append(('fixed',))
            self.order0 += list(range(self.n_real, len(self.parts)))

    def in_box(self, x, y):
        l, b, r, t = self.box
        return l <= x <= r and b <= y <= t

    def outs(self, k):
        _, x, y, _ = self.tiles[k]
        res = []
        for i, (b, bx, by, r) in enumerate(self.tiles):
            if b in ('smelter', 'node'):
                continue
            d = touch(x, y, bx, by)
            if d is None:
                continue
            e = meet(i, d, r)
            if e[0] != 'wall':
                res.append(e)
        return res

    # ---- state ----
    def start(self):
        cells = []
        for p in self.parts:
            if p[0] == 'track':
                cells.append(['belt', [], ONE, 0])
            elif p[0] == 'oven':
                cells.append(['smelt', 0, 0, 0, 0, 0])  # coal sand made progress turn
            else:
                cells.append(['still'])
        return {'cells': cells, 'order': list(self.order0),
                'levels': [0] * len(self.inlets), 'clock': 0}

    def key(self, st):
        return (tuple(tuple(tuple(x) if isinstance(x, list) else x for x in c) for c in st['cells']),
                tuple(st['order']), tuple(st['levels']), st['clock'])

    # ---- one tick ----
    def tick(self, st):
        cells = st['cells']
        self.sold = 0
        self.todo = []
        self.cells = cells
        taken = []
        for j, (port, item, num, den, side) in enumerate(self.inlets):
            lv = st['levels'][j] + num
            cnt = 0
            for _ in range(3):
                if den <= lv and self.offer(('into', port, side), item):
                    lv -= den
                    cnt += 1
            st['levels'][j] = min(lv, 5 * den)
            taken.append(cnt)
        st['clock'] = 0 if st['clock'] == 4 else st['clock'] + 1
        fire = st['clock'] == 0
        self.todo = list(st['order'])
        done = []
        while self.todo:
            i = self.todo.pop(0)
            c = self.update(i, fire)
            cells[i] = c
            if c[0] == 'belt' and c[3] == 60:
                if self.todo:
                    self.todo.insert(0, self.todo.pop())
            else:
                done.append(i)
        st['order'] = done
        if self.strict:
            for (port, item, *_r) in self.inlets:
                if any(it != item for it, _p in cells[port][1]):
                    raise Fault('foreign item on an inlet')
        return self.sold, taken

    def offer(self, ex, item):
        if ex[0] == 'wall':
            return False
        if ex[0] == 'sink':
            if item != SIL:
                raise Fault('%s left the print' % item)
            self.sold += 1
            return True
        _, i, side = ex
        c = self.cells[i]
        if c[0] == 'belt':
            load, low, nap = c[1], c[2], c[3]
            ok = SIDE_GAP < low if side else GAP <= low
            if not ok or len(load) >= 3:
                return False
            self.cells[i] = ['belt', load + [(item, MIDDLE if side else 0)], low, 0]
            if nap == 60:
                self.todo.append(i)
            return True
        if c[0] == 'smelt':
            if item == COAL and c[1] < 10:
                self.cells[i] = ['smelt', c[1] + 1] + c[2:]
                return True
            if item == SAND and c[2] < 10:
                self.cells[i] = ['smelt', c[1], c[2] + 1] + c[3:]
                return True
            return False
        return False

    def update(self, i, fire):
        p = self.parts[i]
        c = self.cells[i]
        if p[0] == 'track':
            _, speed, ex, aligned = p
            if aligned:
                t = self.cells[ex[1]]
                nl = t[2] if t[0] == 'belt' else ONE
                limit = rounded(ONE - above(GAP, nl))
            else:
                limit = ONE
            load, nap = c[1], c[3]
            if not load:
                return ['belt', [], ONE, nap + 1 if nap < 60 else nap]
            # move the front item, then the rest follow (Machine.bend roll)
            items = list(load)
            a, pa = items[0]
            pa = lead(pa, speed, limit)
            while True:
                if pa >= ONE and self.offer(ex, a):
                    items.pop(0)
                    if not items:
                        return ['belt', [], ONE, 0]
                    a, pa = items[0]
                    pa = lead(pa, speed, limit)
                    continue
                break
            new = [(a, pa)]
            prev = pa
            low = pa
            for (b, q) in items[1:]:
                q1 = follow(q, prev, speed, limit)
                new.append((b, q1))
                prev = q1
                low = min(low, q1)
            return ['belt', new, low, 0]
        if p[0] == 'oven':
            _, on, outs = p
            _, coal, sand, made, prog, turn = c
            if on and made < 10 and coal >= 1 and sand >= 2:
                prog = rounded(prog + self.gain)
                if prog < self.full:
                    pass
                else:
                    prog = min(prog - self.full, ONE)
                    coal -= 1
                    sand -= 2
                    t = self.unload(outs, turn)
                    if t is None:
                        made += 1
                    else:
                        turn = t
            if fire and made >= 1:
                t = self.unload(outs, turn)
                if t is not None:
                    made -= 1
                    turn = t
            return ['smelt', coal, sand, made, prog, turn]
        return c

    def unload(self, outs, turn):
        order = [k for k in range(len(outs)) if turn <= k] + [k for k in range(len(outs)) if k < turn]
        for k in order:
            if self.offer(outs[k], SIL):
                return k + 1 if k < 7 else 0
        return None

    def run(self, k, limit=400000):
        """Run to the first repeated state. Returns (ok, why, info)."""
        st = self.start()
        seen = {}
        hist = [0]
        t = 0
        try:
            while t < limit:
                key = self.key(st)
                if key in seen:
                    t0 = seen[key]
                    period = t - t0
                    made = hist[t] - hist[t0]
                    # wanted: k * 1.5 silicon a second = k / 40 a tick
                    ok = made * 40 == k * period
                    return ok, 'cycle', dict(start=t0, period=period, silicon=made,
                                            first=next((i for i, v in enumerate(hist) if v), None))
                seen[key] = t
                s, _ = self.tick(st)
                t += 1
                hist.append(hist[-1] + s)
        except Fault as f:
            return False, 'fault at tick %d: %s' % (t + 1, f), {}
        return False, 'no repeat in %d ticks' % limit, {}


def touch(x, y, bx, by):
    """Direction from the smelter at x, y to a tile bx, by touching it."""
    if bx == x + 2 and y <= by < y + 2:
        return 0
    if by == y + 2 and x <= bx < x + 2:
        return 1
    if bx + 1 == x and y <= by < y + 2:
        return 2
    if by + 1 == y and x <= bx < x + 2:
        return 3
    return None


def meet(k, moving, facing):
    if moving == facing:
        return ('into', k, False)
    if (moving + 2) % 4 == facing:
        return ('wall',)
    return ('into', k, True)


def auto_links(tiles):
    """Link every smelter that no node touches to the first node in range with
    a free slot (9 per node; the grid takes the tenth)."""
    nodes = [i for i, t in enumerate(tiles) if t[0] == 'node']
    links = {n: [] for n in nodes}
    for s, t in enumerate(tiles):
        if t[0] != 'smelter':
            continue
        if any(touch(t[1], t[2], tiles[n][1], tiles[n][2]) is not None for n in nodes):
            continue
        for n in nodes:
            if in_range(tiles[n][1], tiles[n][2], t[1], t[2]) and len(links[n]) < 9:
                links[n].append(s)
                break
    return links
