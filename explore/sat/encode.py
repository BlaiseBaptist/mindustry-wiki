"""CNF encoding of the static necessary conditions for a silicon print
under the port rules P1-P7, in a fixed w x h tight box.

Every clause here is a NECESSARY condition for a print that runs k smelters
(see README.md in this folder for the argument behind each). So if the CNF is
unsatisfiable, no print in this box runs k smelters. A model is only a
candidate: it must still pass simulation (sim.py).

Cells are (x, y), x to the east, y to the north, as in the game.
Directions: 0 east, 1 north, 2 west, 3 south.
"""
from itertools import product
from pysat.formula import CNF, IDPool
from pysat.card import CardEnc, EncType

DX = [1, 0, -1, 0]
DY = [0, 1, 0, -1]


def opp(d):
    return (d + 2) % 4


def in_range(nx, ny, sx, sy):
    """Machine.bend in_range: node at nx, ny; smelter lower left at sx, sy.
    Half-tile distance from the node's centre to the smelter's edge, < 6 tiles."""
    def reach(n, s):
        return max(0, 2 * s - (2 * n + 1)) + max(0, (2 * n + 1) - (2 * s + 4))
    return reach(nx, sx) ** 2 + reach(ny, sy) ** 2 < 144


class Enc:
    def __init__(self, w, h, k, depth=None, safe=False, rules=()):
        """safe adds a NON-necessary restriction used only to find witnesses:
        every belt that can take silicon from a running smelter leads to an
        outlet. Refutations never use it.
        rules: extra clauses for P8 (README.md, "Rules for P8"):
          'rear'     no belt of an inlet's chain backs onto a running smelter (necessary for
                     every supply)
          'coal'     no belt of a coal inlet's chain that no sand reaches runs beside a running
                     smelter without facing it (necessary for exact supply only)
          'sand'     the same for a sand chain that no coal reaches (necessary for exact supply only)
          'unmixed'  no belt carries both coal and sand (NOT necessary: a witness filter)"""
        self.w, self.h, self.k = w, h, k
        self.safe = safe
        self.rules = set(rules)
        self.pool = IDPool()
        self.cnf = CNF()
        self.cells = [(x, y) for y in range(h) for x in range(w)]
        n = len(self.cells)
        # A chain of belts is at most as long as the number of belt cells.
        self.D = depth if depth is not None else max(1, n - 4 * k - 1)
        self.build()

    # ---- variables ----
    def v(self, *key):
        return self.pool.id(key)

    def inside(self, x, y):
        return 0 <= x < self.w and 0 <= y < self.h

    def origins(self):
        return [(x, y) for y in range(self.h - 1) for x in range(self.w - 1)]

    def foot(self, s):
        x, y = s
        return [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)]

    def add(self, cl):
        self.cnf.append(cl)

    def build(self):
        w, h, k = self.w, self.h, self.k
        v, add = self.v, self.add
        O = {s: v('O', s) for s in self.origins()}
        self.O = O
        cover_of = {c: [] for c in self.cells}
        for s in O:
            for c in self.foot(s):
                cover_of[c].append(s)
        # cell kinds: covered by a smelter, node, belt in direction d, empty
        for c in self.cells:
            cov = v('cov', c)
            # cov <-> OR O[s]
            add([-cov] + [O[s] for s in cover_of[c]])
            for s in cover_of[c]:
                add([-O[s], cov])
            # no two smelters overlap
            for cl in CardEnc.atmost([O[s] for s in cover_of[c]], 1, vpool=self.pool,
                                     encoding=EncType.pairwise).clauses:
                add(cl)
            kinds = [cov, v('N', c), v('E', c)] + [v('B', c, d) for d in range(4)]
            add(kinds)
            for cl in CardEnc.atmost(kinds, 1, vpool=self.pool, encoding=EncType.pairwise).clauses:
                add(cl)
            bel = v('belt', c)
            add([-bel] + [v('B', c, d) for d in range(4)])
            for d in range(4):
                add([-v('B', c, d), bel])
        # tight box: every border row and column has a block on it
        for line in ([(x, 0) for x in range(w)], [(x, h - 1) for x in range(w)],
                     [(0, y) for y in range(h)], [(w - 1, y) for y in range(h)]):
            add([-v('E', c) for c in line])

        # ---- moves along belts ----
        # M[p,d]: belt p faces d, and the tile in front is a belt that takes it
        # (not head-on).  INTO[p,s]: belt p faces into the smelter at s.
        self.M = {}
        self.INTO = {}
        self.front = {}
        for c in self.cells:
            x, y = c
            for d in range(4):
                t = (x + DX[d], y + DY[d])
                self.front[c, d] = t
                if not self.inside(*t):
                    continue
                m = v('M', c, d)
                self.M[c, d] = m
                ok = [v('B', t, e) for e in range(4) if e != opp(d)]
                add([-m, v('B', c, d)])
                add([-m] + ok)
                for e in ok:
                    add([m, -v('B', c, d), -e])
                for s in cover_of[t]:
                    i = v('INTO', c, d, s)
                    self.INTO[c, d, s] = i
                    add([-i, v('B', c, d)])
                    add([-i, O[s]])
                    add([i, -v('B', c, d), -O[s]])

        # ---- ports ----
        edge = [c for c in self.cells if c[0] in (0, w - 1) or c[1] in (0, h - 1)]
        self.edge = edge
        CI, SI, OUT = {}, {}, {}
        for c in self.cells:
            if c in edge:
                CI[c] = v('CI', c)
                SI[c] = v('SI', c)
                add([-CI[c], -SI[c]])
                for p in (CI[c], SI[c]):
                    add([-p, v('belt', c)])
                    for d in range(4):
                        if not self.inside(*self.front[c, d]):
                            # an inlet pointing out of the box would push its
                            # coal or sand straight out (P4)
                            add([-p, -v('B', c, d)])
                outs = [v('B', c, d) for d in range(4) if not self.inside(*self.front[c, d])]
                OUT[c] = v('OUT', c)
                add([-OUT[c]] + outs)
                for o in outs:
                    add([OUT[c], -o])
        self.CI, self.SI, self.OUT = CI, SI, OUT
        add(list(CI.values()))
        add(list(SI.values()))
        add(list(OUT.values()))

        D = self.D
        # ---- forward reach from inlets (coal, sand), layered ----
        def forward(name, src):
            for j in range(D + 1):
                for c in self.cells:
                    r = v(name, c, j)
                    opts = [src[c]] if c in src else []
                    if j > 0:
                        x, y = c
                        for d in range(4):
                            p = (x - DX[d], y - DY[d])
                            if (p, d) in self.M:
                                a = v(name + 'via', c, d, j)
                                add([-a, self.M[p, d]])
                                add([-a, v(name, p, j - 1)])
                                opts.append(a)
                    add([-r] + opts)
        forward('CP', CI)
        forward('SP', SI)

        # ---- backward reach: chain ends at an outlet / at a running smelter ----
        R = {s: v('R', s) for s in O}
        self.R = R

        def backward(name, base):
            for j in range(D + 1):
                for c in self.cells:
                    r = v(name, c, j)
                    opts = list(base(c))
                    if j > 0:
                        for d in range(4):
                            if (c, d) in self.M:
                                a = v(name + 'via', c, d, j)
                                add([-a, self.M[c, d]])
                                add([-a, v(name, self.front[c, d], j - 1)])
                                opts.append(a)
                    add([-r] + opts)

        backward('OU', lambda c: [OUT[c]] if c in OUT else [])

        def into_running(c):
            res = []
            for d in range(4):
                for s in O:
                    if (c, d, s) in self.INTO:
                        a = v('INTOR', c, d, s)
                        add([-a, self.INTO[c, d, s]])
                        add([-a, R[s]])
                        res.append(a)
            return res
        backward('ER', into_running)

        # every inlet's chain ends in a running smelter
        for c in edge:
            add([-CI[c], v('ER', c, D)])
            add([-SI[c], v('ER', c, D)])

        # ---- running smelters ----
        for s in O:
            add([-R[s], O[s]])
            fs = set(self.foot(s))
            gc, gs, em = [], [], []
            for (fx, fy) in fs:
                for d in range(4):
                    b = (fx + DX[d], fy + DY[d])
                    if b in fs or not self.inside(*b):
                        continue
                    toward = opp(d)  # direction from b into the smelter
                    a = v('feedC', s, b)
                    add([-a, v('B', b, toward)])
                    add([-a, v('CP', b, D)])
                    gc.append(a)
                    a = v('feedS', s, b)
                    add([-a, v('B', b, toward)])
                    add([-a, v('SP', b, D)])
                    gs.append(a)
                    a = v('emit', s, b)
                    add([-a, -v('B', b, toward)])
                    add([-a, v('OU', b, D)])
                    em.append(a)
                    if self.safe:
                        add([-R[s], -v('belt', b), v('B', b, toward), v('OU', b, D)])
            add([-R[s]] + gc)
            add([-R[s]] + gs)
            add([-R[s]] + em)
            nodes = [v('N', c) for c in self.cells if in_range(c[0], c[1], s[0], s[1])]
            add([-R[s]] + nodes)
        if self.rules:
            # UC / US[c]: forced true on every belt of a coal / sand inlet's chain.
            for name, src in (('UC', CI), ('US', SI)):
                for c in self.cells:
                    if c in src:
                        add([-src[c], v(name, c)])
                    for d in range(4):
                        if (c, d) in self.M:
                            add([-self.M[c, d], -v(name, c), v(name, self.front[c, d])])
            if 'unmixed' in self.rules:
                for c in self.cells:
                    add([-v('UC', c), -v('US', c)])
            for s in O:
                fs = set(self.foot(s))
                for (fx, fy) in fs:
                    for d in range(4):
                        b = (fx + DX[d], fy + DY[d])
                        if b in fs or not self.inside(*b):
                            continue
                        if 'rear' in self.rules:
                            for name in ('UC', 'US'):
                                add([-R[s], -v('B', b, d), -v(name, b)])
                        if 'coal' in self.rules:
                            # b does not face the smelter: b is a belt in one of the other directions
                            for e in range(4):
                                if e != opp(d):
                                    add([-R[s], -v('B', b, e), -v('UC', b), v('SP', b, D)])
                        if 'sand' in self.rules:
                            for e in range(4):
                                if e != opp(d):
                                    add([-R[s], -v('B', b, e), -v('US', b), v('CP', b, D)])
        if len(R) < k:
            add([])  # not even room for k smelter origins
            return
        for cl in CardEnc.atleast(list(R.values()), k, vpool=self.pool,
                                  encoding=EncType.seqcounter).clauses:
            add(cl)

    # ---- reading a model ----
    def decode(self, model):
        val = set(l for l in model if l > 0)
        g = {}
        for c in self.cells:
            if self.v('N', c) in val:
                g[c] = 'N'
            elif self.v('E', c) in val:
                g[c] = '.'
            else:
                for d in range(4):
                    if self.v('B', c, d) in val:
                        g[c] = '>^<v'[d]
        for s, o in self.O.items():
            if o in val:
                for c in self.foot(s):
                    g[c] = 's'
                g[s] = 'S'
        return g

    def projection(self):
        """Literals that fix the print (cell contents), for blocking clauses."""
        lits = []
        for c in self.cells:
            lits += [self.v('N', c), self.v('E', c)] + [self.v('B', c, d) for d in range(4)]
        lits += list(self.O.values())
        return lits


def show(g, w, h):
    return '\n'.join(''.join(g[(x, y)] for x in range(w)) for y in reversed(range(h)))
