# Writes the generated part: for each statement the loops over every placement
# in a box, the lemma that reads one placement out of them, the two defs that
# move the box to the origin, and the theorems.
PORTS = ['c', 's', 'o']
WORD = {3: 'three', 4: 'four', 5: 'five'}
NUM = {17: 'seventeen', 18: 'eighteen', 21: 'twenty_one', 22: 'twenty_two', 23: 'twenty_three',
       25: 'twenty_five', 26: 'twenty_six', 27: 'twenty_seven'}
out = []
def emit(s=''): out.append(s)
def plus(names): return ', '.join('+%s: Nat' % n for n in names)
def PX(t): return 'P.pos(P.X{}, %s)' % t
def PY(t): return 'P.pos(P.Y{}, %s)' % t
LOWX, LOWY, SPX, SPY = 'P.low(ps, P.X{})', 'P.low(ps, P.Y{})', 'P.span(ps, P.X{})', 'P.span(ps, P.Y{})'

class Nest:
    def __init__(self, pre, smelters, ports, edge, order):
        self.pre, self.S, self.ports, self.edge, self.order = pre, smelters, ports, edge, order
        self.T = smelters + (PORTS if ports else [])
        self.EXT = dict((t, '2n' if t in smelters else '1n') for t in self.T)
        self.XS = [t + 'x' for t in self.T]
        self.YS = [t + 'y' for t in self.T]
        self.COORDS = [v for t in self.T for v in (t + 'x', t + 'y')]
        self.CO = ', '.join(self.COORDS)
        self.LITS = ', '.join(self.EXT[t] for t in self.T)
        self.VL = self.CO + ', ' + self.LITS
        self.n = len(self.T)
        self.mirrors(); self.loops(); self.lits()

    def nov(self, i, j, lit=True):
        a, b = self.T[i], self.T[j]
        ea, eb = (self.EXT[a], self.EXT[b]) if lit else ('e' + a, 'e' + b)
        return 'nov(%sx, %sy, %s, %sx, %sy, %s)' % (a, a, ea, b, b, eb)
    def feds(self, m):
        return 'feds(%sx, %sy, cx, cy, sx, sy, ox, oy)' % (m, m)

    def mirrors(self):
        p, T, n = self.pre, self.T, self.n
        allv = self.COORDS + ['e' + t for t in T]
        V = ', '.join(allv)
        emit('# %s: the mirrors of P.separate, P.roof and P.floor on the listed tiles.\n' % p)
        for i in range(n - 2, -1, -1):
            for j in range(n - 1, i, -1):
                rest = 'True{}' if j == n - 1 else '%s_apt_%d_%d(%s)' % (p, i, j + 1, V)
                emit('def %s_apt_%d_%d(%s) -> Bool:\n  Bool.and(%s, %s)\n' % (p, i, j, plus(allv), self.nov(i, j, False), rest))
        emit('def %s_st_%d(%s) -> Bool:\n  Bool.and(True{}, True{})\n' % (p, n - 1, plus(allv)))
        for i in range(n - 2, -1, -1):
            emit('def %s_st_%d(%s) -> Bool:\n  Bool.and(%s_apt_%d_%d(%s), %s_st_%d(%s))\n' % (p, i, plus(allv), p, i, i + 1, V, p, i + 1, V))
        rv = ['r'] + ['x%d' % k for k in range(1, n + 1)] + ['e%d' % k for k in range(1, n + 1)]
        RV = ', '.join(rv)
        for k in range(n, 0, -1):
            rest = 'True{}' if k == n else '%s_rt_%d(%s)' % (p, k + 1, RV)
            emit('def %s_rt_%d(%s) -> Bool:\n  Bool.and(Nat.is_le(Nat.add(x%d, e%d), r), %s)\n' % (p, k, plus(rv), k, k, rest))
        fv = ['l'] + ['x%d' % k for k in range(1, n + 1)]
        FV = ', '.join(fv)
        for k in range(n, 0, -1):
            rest = 'True{}' if k == n else '%s_ft_%d(%s)' % (p, k + 1, FV)
            emit('def %s_ft_%d(%s) -> Bool:\n  Bool.and(Nat.is_le(l, x%d), %s)\n' % (p, k, plus(fv), k, rest))

    def sep_proj(self, i, j, e):
        p, n, vv = self.pre, self.n, self.VL
        for k in range(i):
            e = 'P.and_r(%s_apt_%d_%d(%s), %s_st_%d(%s), %s)' % (p, k, k + 1, vv, p, k + 1, vv, e)
        e = 'P.and_l(%s_apt_%d_%d(%s), %s_st_%d(%s), %s)' % (p, i, i + 1, vv, p, i + 1, vv, e)
        for k in range(i + 1, j):
            e = 'P.and_r(%s, %s_apt_%d_%d(%s), %s)' % (self.nov(i, k), p, i, k + 1, vv, e)
        rest = 'True{}' if j == n - 1 else '%s_apt_%d_%d(%s)' % (p, i, j + 1, vv)
        return 'P.and_l(%s, %s, %s)' % (self.nov(i, j), rest, e)
    def roof_proj(self, k, r, xs, e):                 # k from 1
        p, T = self.pre, self.T
        args = '%s, %s, %s' % (r, ', '.join(xs), self.LITS)
        for m in range(1, k):
            e = 'P.and_r(Nat.is_le(Nat.add(%s, %s), %s), %s_rt_%d(%s), %s)' % (xs[m - 1], self.EXT[T[m - 1]], r, p, m + 1, args, e)
        rest = 'True{}' if k == self.n else '%s_rt_%d(%s)' % (p, k + 1, args)
        return 'P.and_l(Nat.is_le(Nat.add(%s, %s), %s), %s, %s)' % (xs[k - 1], self.EXT[T[k - 1]], r, rest, e)
    def floor_proj(self, k, l, xs, e):                # the k-th conjunct, k from 1
        p = self.pre
        args = '%s, %s' % (l, ', '.join(xs))
        for m in range(1, k):
            e = 'P.and_r(Nat.is_le(%s, %s), %s_ft_%d(%s), %s)' % (l, xs[m - 1], p, m + 1, args, e)
        rest = 'True{}' if k == self.n else '%s_ft_%d(%s)' % (p, k + 1, args)
        return 'P.and_l(Nat.is_le(%s, %s), %s, %s)' % (l, xs[k - 1], rest, e)

    def loops(self):
        p, T, S = self.pre, self.T, self.S
        idx = dict((t, i) for i, t in enumerate(T))
        AREA = 'Bool.and(Nat.is_le(lo, Nat.mul(w, h)), Nat.is_le(Nat.mul(w, h), hi))'
        L = [('w', '1n+hi', []), ('h', '1n+hi', [('mul', AREA)])]
        placed = []
        for t in self.order:
            if t in S:
                gx = [('rx' + t, 'Nat.is_le(Nat.add(%sx, 2n), w)' % t)]
                gy = [('ry' + t, 'Nat.is_le(Nat.add(%sy, 2n), h)' % t)]
            else:
                gx = []
                gy = [('eg' + t, 'edge4(0n, w, 0n, h, %sx, %sy)' % (t, t))] if self.edge else []
            for u in placed:
                i, j = sorted((idx[t], idx[u]))
                gy.append(('s%d_%d' % (i, j), self.nov(i, j)))
            placed.append(t)
            if self.ports and all(q in placed for q in PORTS):
                if t in S:
                    gy.append(('fd' + t, self.feds(t)))
                else:
                    gy += [('fd' + m, self.feds(m)) for m in placed if m in S]
            L += [(t + 'x', 'w', gx), (t + 'y', 'h', gy)]
        self.L = L
        N = len(L)
        names = ['lo', 'hi'] + [l[0] for l in L]
        self.names = names
        def nxt(i, nm):
            if i == N:
                return 'False{}'
            return '%s_lp_%d(%s, %s)' % (p, i + 1, L[i][1], ', '.join(nm[:i + 2]))
        def chain(i, start=0, nm=names):
            e = nxt(i, nm)
            for _, g in reversed(L[i - 1][2][start:]):
                e = 'imp(%s, %s)' % (g, e)
            return e
        self.chain = chain
        emit('# %s: the loops. lp_i(n, ...) says the rest holds for every value below n.\n' % p)
        for i in range(N, 3, -1):
            prev, cur = names[:i + 1], names[:i + 2]
            pv = ''.join(q + ', ' for q in prev)
            pc = ''.join(', ' + q for q in prev)
            emit('def %s_body_%d(%s) -> Bool:\n  %s\n' % (p, i, plus(cur), chain(i)))
            if i == 4:
                break
            sig = ', '.join(['+n: Nat'] + ['+%s: Nat' % q for q in prev])
            emit('def %s_lp_%d(%s) -> Bool:\n  match n:\n    case 0n:\n      True{}\n    case 1n++m:\n      Bool.and(%s_body_%d(%sm), %s_lp_%d(m%s))\n'
                 % (p, i, sig, p, i, pv, p, i, pc))
            era = ', '.join(['-%s: Nat' % q for q in prev] + ['-x: Nat', '-m: Nat'])
            emit('def %s_same_%d(%s, e: {x == m : Nat}) -> {%s_body_%d(%sx) == %s_body_%d(%sm) : Bool}:\n  %%e : {%s_body_%d(%sx) == %s_body_%d(%s_) : Bool}\n  {==}\n'
                 % (p, i, era, p, i, pv, p, i, pv, p, i, pv, p, i, pv))
            lpm = '%s_lp_%d(m%s)' % (p, i, pc)
            emit('def %s_use_%d(%s, +x: Nat, +all: P.Yes(%s_lp_%d(n%s)), lt: P.Yes(Nat.is_lt(x, n))) -> P.Yes(%s_body_%d(%sx)):\n'
                 '  match n:\n    case 0n:\n      Empty.absurd(P.Yes(%s_body_%d(%sx)), A.not_lt_zero(x, lt))\n    case 1n++m:\n'
                 '      fork(x, m, %s_body_%d(%sx), %s_body_%d(%sm), pick(x, m, lt),\n        P.and_l(%s_body_%d(%sm), %s, all),\n'
                 '        e => %s_same_%d(%sx, m, e),\n        y => %s_use_%d(m, %sx, P.and_r(%s_body_%d(%sm), %s, all), y))\n'
                 % (p, i, sig, p, i, pc, p, i, pv, p, i, pv, p, i, pv, p, i, pv, p, i, pv, lpm, p, i, pv, p, i, pv, p, i, pv, lpm))

    def facts_sig(self, lx, ly):
        """The facts about ports and flow that every stage carries."""
        r = []
        if self.edge:
            r += ['+eg%s: P.Yes(edge4(%s, w, %s, h, %sx, %sy))' % (t, lx, ly, t, t) for t in PORTS]
        if self.ports:
            r += ['+fd%s: P.Yes(%s)' % (m, self.feds(m)) for m in self.S]
        return r
    def facts(self):
        r = []
        if self.edge:
            r += ['eg' + t for t in PORTS]
        if self.ports:
            r += ['fd' + m for m in self.S]
        return r
    def lits(self):
        p, T = self.pre, self.T
        lst = '[%s]' % ', '.join(T)
        tiles = ', '.join('+%s: Game.Tile' % t for t in T)
        kinds = ', '.join('+k%s: P.Yes(F.is_%s(%s))' % (t, 'smelter' if t in self.S else 'belt', t) for t in T)
        ext = lambda t: 'F.%s_extent(%s, k%s)' % ('smelter' if t in self.S else 'belt', t, t)
        pos = ', '.join('P.pos(ax, %s)' % t for t in T)
        posxy = ', '.join(q for t in T for q in (PX(t), PY(t)))
        def rewrites(head):
            rows = []
            for i, t in enumerate(T):
                args = ['P.extent(%s)' % u for u in T[:i]] + ['_'] + [self.EXT[u] for u in T[i + 1:]]
                rows.append('  %%%s : P.Yes(%s, %s))' % (ext(t), head, ', '.join(args)))
            return '\n'.join(rows)
        emit('# %s: P.roof and P.separate on the listed tiles, with their sizes written out.' % p)
        emit('def %s_roof(+ps: +List<Game.Tile>, +ax: P.Axis, %s, %s,\n    hi: P.Yes(P.roof(%s, ax, P.high(ps, ax)))) ->\n    P.Yes(%s_rt_1(Nat.add(P.low(ps, ax), P.span(ps, ax)), %s, %s)):' % (p, tiles, kinds, lst, p, pos, self.LITS))
        emit('  %%Equal.sym(Nat, Nat.add(P.low(ps, ax), P.span(ps, ax)), P.high(ps, ax), P.box_end(ps, ax)) :\n    P.Yes(%s_rt_1(_, %s, %s))' % (p, pos, self.LITS))
        emit(rewrites('%s_rt_1(P.high(ps, ax), %s' % (p, pos)))
        emit('  hi\n')
        emit('def %s_sep(%s, %s,\n    clear: P.Yes(P.separate(%s))) -> P.Yes(%s_st_0(%s, %s)):' % (p, tiles, kinds, lst, p, posxy, self.LITS))
        emit(rewrites('%s_st_0(%s' % (p, posxy)))
        emit('  clear\n')

class Range:
    """One nest with the area fixed to lo..hi: the table of its first four
    loop levels (box, corner of the first smelter), the statement at the
    origin and the two defs that move the box."""
    def __init__(self, nest, lo, hi):
        self.nest, self.lo, self.hi = nest, lo, hi
        self.q = '%s_%d' % (nest.pre, hi)
        self.G = '%s_body_4(%dn, %dn, w, h, ax, ay)' % (nest.pre, lo, hi)
        self.A1 = 'Nat.is_le(%dn, Nat.mul(w, h))' % lo
        self.A2 = 'Nat.is_le(Nat.mul(w, h), %dn)' % hi
        self.AREA = 'P.Yes(Bool.and(%s, %s))' % (self.A1, self.A2)
        self.table(); self.finite(); self.peels()

    def dispatch(self, x, n, lt, k, ind):
        G = self.G
        e = 'Empty.absurd(P.Yes(%s), A.not_lt_zero(%s, lt))' % (G, x)
        for m in range(n):
            e = 'branch(%s, %s, %dn, pick(%s, %dn, %s),\n%s  e => %s,\n%s  lt => %s)' % (
                G, x, m, x, m, lt if m == n - 1 else 'lt', ind, k(m), ind, e)
        return e

    def table(self):
        q, G, lo, hi = self.q, self.G, self.lo, self.hi
        absurd = lambda e: 'Empty.absurd(P.Yes(%s), A.false_true(%s))' % (G, e)
        SIG = '+w: Nat, +h: Nat, +ax: Nat, +ay: Nat'
        RXA = '+rxa: P.Yes(Nat.is_le(Nat.add(ax, 2n), w))'
        RYA = '+rya: P.Yes(Nat.is_le(Nat.add(ay, 2n), h))'
        emit('# %s: the first four loop levels as a table. Each line with {==} is one run of the\n# remaining loops in the kernel, for one box and one corner of the first smelter.' % q)
        leaves, xs, bs, ws = [], [], [], []
        def kw(W):
            if W < 2:
                return absurd('(%e : P.Yes(Nat.is_le(2n, _))\n       two_le(ax, w, rxa))')
            ws.append(W)
            return '%s_w_%d(w, h, ax, ay, mul, rxa, rya, e)' % (q, W)
        tab = 'def %s_tab(%s, +mul: %s,\n    %s, %s) ->\n    P.Yes(%s):\n  %s\n' % (
            q, SIG, self.AREA, RXA, RYA, G,
            self.dispatch('w', hi + 1, 'lt_succ(w, %dn, A.le_trans(w, Nat.mul(w, h), %dn, A.le_mul_r(w, h, pos2(ay, h, rya)),\n      P.and_r(%s, %s, mul)))' % (hi, hi, self.A1, self.A2), kw, '  '))
        wdefs = []
        for W in ws:
            B = hi // W
            def kh(H, W=W):
                if W * H < lo:
                    return absurd('(%%e : P.Yes(Nat.is_le(%dn, Nat.mul(%dn, _)))\n       %%ew : P.Yes(Nat.is_le(%dn, Nat.mul(_, h)))\n       P.and_l(%s, %s, mul))' % (lo, W, lo, self.A1, self.A2))
                if H < 2:
                    return absurd('(%e : P.Yes(Nat.is_le(2n, _))\n       two_le(ay, h, rya))')
                bs.append((W, H))
                return '%s_b_%d_%d(w, h, ax, ay, rxa, rya, ew, e)' % (q, W, H)
            wdefs.append('def %s_w_%d(%s, +mul: %s,\n    %s, %s, +ew: {w == %dn : Nat}) ->\n    P.Yes(%s):\n  %s\n' % (
                q, W, SIG, self.AREA, RXA, RYA, W, G,
                self.dispatch('h', B + 1, 'div_bound(%dn, h, %dn, %dn,\n      (%%ew : P.Yes(Nat.is_le(Nat.mul(_, h), %dn))\n       P.and_r(%s, %s, mul)), {==})' % (W, hi, B, hi, self.A1, self.A2), kh, '  ')))
        bdefs = []
        for W, H in bs:
            def ka(X, W=W, H=H):
                if X + 2 > W:
                    return absurd('(%%e : P.Yes(Nat.is_le(Nat.add(_, 2n), %dn))\n       %%ew : P.Yes(Nat.is_le(Nat.add(ax, 2n), _))\n       rxa)' % W)
                xs.append((W, H, X))
                return '%s_x_%d_%d_%d(w, h, ax, ay, rya, ew, eh, e)' % (q, W, H, X)
            bdefs.append('def %s_b_%d_%d(%s, %s, %s,\n    +ew: {w == %dn : Nat}, +eh: {h == %dn : Nat}) ->\n    P.Yes(%s):\n  %s\n' % (
                q, W, H, SIG, RXA, RYA, W, H, G,
                self.dispatch('ax', W, '(%ew : P.Yes(Nat.is_lt(ax, _))\n      lt2(ax, w, rxa))', ka, '  ')))
        xdefs = []
        for W, H, X in xs:
            def ky(Y, W=W, H=H, X=X):
                leaves.append((W, H, X, Y))
                return '%s_l_%d_%d_%d_%d(w, h, ax, ay, ew, eh, ea, e)' % (q, W, H, X, Y)
            xdefs.append('def %s_x_%d_%d_%d(%s, %s,\n    +ew: {w == %dn : Nat}, +eh: {h == %dn : Nat}, +ea: {ax == %dn : Nat}) ->\n    P.Yes(%s):\n  %s\n' % (
                q, W, H, X, SIG, RYA, W, H, X, G,
                self.dispatch('ay', H, '(%eh : P.Yes(Nat.is_lt(ay, _))\n      lt2(ay, h, rya))', ky, '  ')))
        B4 = '%s_body_4(%dn, %dn' % (self.nest.pre, lo, hi)
        for W, H, X, Y in leaves:
            emit('def %s_l_%d_%d_%d_%d(%s, ew: {w == %dn : Nat}, eh: {h == %dn : Nat},\n    ea: {ax == %dn : Nat}, ey: {ay == %dn : Nat}) -> P.Yes(%s):\n'
                 '  %%Equal.sym(Nat, w, %dn, ew) : P.Yes(%s, _, h, ax, ay))\n  %%Equal.sym(Nat, h, %dn, eh) : P.Yes(%s, %dn, _, ax, ay))\n'
                 '  %%Equal.sym(Nat, ax, %dn, ea) : P.Yes(%s, %dn, %dn, _, ay))\n  %%Equal.sym(Nat, ay, %dn, ey) : P.Yes(%s, %dn, %dn, %dn, _))\n  {==}\n'
                 % (q, W, H, X, Y, SIG, W, H, X, Y, G, W, B4, H, B4, W, X, B4, W, H, Y, B4, W, H, X))
        for d in xdefs + bdefs + wdefs + [tab]:
            emit(d)

    def facts_sig(self, lx, ly):
        n = self.nest
        r = []
        if n.edge:
            r += ['+eg%s: P.Yes(edge4(%s, w, %s, h, %sx, %sy))' % (t, lx, ly, t, t) for t in PORTS]
        if n.ports:
            r += ['+fd%s: P.Yes(%s)' % (m, n.feds(m)) for m in n.S]
        return r
    def facts(self):
        n = self.nest
        return (['eg' + t for t in PORTS] if n.edge else []) + (['fd' + m for m in n.S] if n.ports else [])

    def finite(self):
        n, q = self.nest, self.q
        p, T, L = n.pre, n.T, n.L
        idx = dict((t, i) for i, t in enumerate(T))
        RXT = '%s_rt_1(w, %s, %s)' % (p, ', '.join(n.XS), n.LITS)
        RYT = '%s_rt_1(h, %s, %s)' % (p, ', '.join(n.YS), n.LITS)
        self.RXT, self.RYT = RXT, RYT
        proofs = {}
        for t in T:
            k = idx[t] + 1
            proofs['rx' + t] = n.roof_proj(k, 'w', n.XS, 'rx')
            proofs['ry' + t] = n.roof_proj(k, 'h', n.YS, 'ry')
            proofs['eg' + t] = 'eg' + t
            proofs['fd' + t] = 'fd' + t
        for i in range(n.n):
            for j in range(i + 1, n.n):
                proofs['s%d_%d' % (i, j)] = n.sep_proj(i, j, 'sep')
        bound = {}
        for t in T:
            g = 'lt2' if t in n.S else 'lt1'
            bound[t + 'x'] = '%s(%sx, w, %s)' % (g, t, proofs['rx' + t])
            bound[t + 'y'] = '%s(%sy, h, %s)' % (g, t, proofs['ry' + t])
        nm = ['%dn' % self.lo, '%dn' % self.hi] + n.names[2:]
        f = T[0]
        assert L[2][0] == f + 'x' and L[3][0] == f + 'y'
        e = '%s_tab(w, h, %sx, %sy, mul,\n    %s,\n    %s)' % (q, f, f, proofs['rx' + f], proofs['ry' + f])
        for i in range(4, len(L) + 1):
            v, b, gs = L[i - 1]
            if i > 4:
                e = '%s_use_%d(%s, %s%s, %s,\n    %s)' % (p, i, b, ''.join(x + ', ' for x in nm[:i + 1]), v, e, bound[v])
            for k, (key, g) in enumerate(gs):
                e = 'mp(%s, %s, %s,\n    %s)' % (g, n.chain(i, k + 1, nm), e, proofs[key])
        sig = ['+w: Nat', '+h: Nat', plus(n.COORDS), '+rx: P.Yes(%s)' % RXT, '+ry: P.Yes(%s)' % RYT,
               '+sep: P.Yes(%s_st_0(%s))' % (p, n.VL)] + self.facts_sig('0n', '0n') + ['+mul: ' + self.AREA]
        emit('# %s: no placement in a box at the origin passes every test of the loops.' % q)
        emit('def %s_finite(%s) -> Empty:\n  A.false_true(%s)\n' % (q, ',\n    '.join(sig), e))

    def peels(self):
        n, q = self.nest, self.q
        p, T, XS, YS = n.pre, n.T, n.XS, n.YS
        SEP = '+sep: P.Yes(%s_st_0(%s))' % (p, n.VL)
        MUL = '+mul: ' + self.AREA
        def peel(lv, vs, fl, base, rec):
            lines = ['  match %s %s:' % (lv, ' '.join(vs)), '    case 0n %s:' % ' '.join('_' for _ in vs), '      ' + base]
            for k in range(1, n.n + 1):
                pats = ['1n++l'] + ['1n++%s1' % v for v in vs[:k - 1]] + ['0n'] + ['_' for _ in vs[k:]]
                xs = ['1n+%s1' % v for v in vs[:k - 1]] + ['0n'] + vs[k:]
                lines += ['    case %s:' % ' '.join(pats), '      A.false_true(%s)' % n.floor_proj(k, '1n+l', xs, fl)]
            lines += ['    case 1n++l %s:' % ' '.join('1n++%s1' % v for v in vs), '      ' + rec]
            return '\n'.join(lines)
        fty = '+fly: P.Yes(%s_ft_1(ly, %s))' % (p, ', '.join(YS))
        rty = '+ry: P.Yes(%s_rt_1(Nat.add(ly, h), %s, %s))' % (p, ', '.join(YS), n.LITS)
        ftx = '+flx: P.Yes(%s_ft_1(lx, %s))' % (p, ', '.join(XS))
        rtx = '+rx: P.Yes(%s_rt_1(Nat.add(lx, w), %s, %s))' % (p, ', '.join(XS), n.LITS)
        fa = ''.join(', ' + x for x in self.facts())
        emit('# %s: the same in a box anywhere, by moving the box down and then left.' % q)
        sig = ['+ly: Nat', plus(YS), '+w: Nat', '+h: Nat', plus(XS), fty, rty,
               '+rx: P.Yes(%s)' % self.RXT, SEP] + self.facts_sig('0n', 'ly') + [MUL]
        emit('def %s_peel_y(%s) -> Empty:' % (q, ',\n    '.join(sig)))
        emit(peel('ly', YS, 'fly', '%s_finite(w, h, %s, rx, ry, sep%s, mul)' % (q, n.CO, fa),
                  '%s_peel_y(l, %s, w, h, %s, fly, ry, rx, sep%s, mul)' % (q, ', '.join(v + '1' for v in YS), ', '.join(XS), fa)) + '\n')
        sig = ['+lx: Nat', plus(XS), '+ly: Nat', plus(YS), '+w: Nat', '+h: Nat', ftx, rtx, fty, rty,
               SEP] + self.facts_sig('lx', 'ly') + [MUL]
        emit('def %s_peel_x(%s) -> Empty:' % (q, ',\n    '.join(sig)))
        emit(peel('lx', XS, 'flx', '%s_peel_y(ly, %s, w, h, %s, fly, ry, rx, sep%s, mul)' % (q, ', '.join(YS), ', '.join(XS), fa),
                  '%s_peel_x(l, %s, ly, %s, w, h, flx, rx, fly, ry, sep%s, mul)' % (q, ', '.join(v + '1' for v in XS), ', '.join(YS), fa)) + '\n')

def conj(bs):
    return bs[0] if len(bs) == 1 else 'Bool.and(%s, %s)' % (bs[0], conj(bs[1:]))
def proj(bs, i, e):
    for k in range(i):
        e = 'P.and_r(%s, %s, %s)' % (bs[k], conj(bs[k + 1:]), e)
    return e if i == len(bs) - 1 else 'P.and_l(%s, %s, %s)' % (bs[i], conj(bs[i + 1:]), e)
def conj_i(bs, es):
    return es[0] if len(bs) == 1 else 'P.and_i(%s, %s, %s,\n      %s)' % (bs[0], conj(bs[1:]), es[0], conj_i(bs[1:], es[1:]))

def peel_call(rg, ins, kinds, clear, facts):
    """The call that hands the tiles of the print to the loops. ins: proof of
    insides(list, ps); kinds: tile -> proof of its kind."""
    nest = rg.nest
    T = nest.T
    lst = '[%s]' % ', '.join(T)
    ks = ', '.join(kinds[t] for t in T)
    tl = ', '.join(T)
    return ('%s_peel_x(%s, %s, %s, %s, %s, %s,\n    floors_x(%s, ps, %s),\n    %s_roof(ps, P.X{}, %s, %s, roofs_x(%s, ps, %s)),\n'
            '    floors_y(%s, ps, %s),\n    %s_roof(ps, P.Y{}, %s, %s, roofs_y(%s, ps, %s)),\n    %s_sep(%s, %s, %s)%s,\n    rng)'
            % (rg.q, LOWX, ', '.join(PX(t) for t in T), LOWY, ', '.join(PY(t) for t in T), SPX, SPY,
               lst, ins, nest.pre, tl, ks, lst, ins, lst, ins, nest.pre, tl, ks, lst, ins, nest.pre, tl, ks, clear,
               ''.join(',\n    ' + f for f in facts)))

def theorems(k, flow, pack, extra):
    S = flow.S
    w = WORD[k]
    M = 4 * k + 4
    runs = '[%s]' % ', '.join(S)
    six = '[%s]' % ', '.join(flow.T)
    tiles = ', '.join('+%s: Game.Tile' % t for t in S)
    RUN = lambda t: 'Bool.and(F.is_smelter(%s), inside(ps, %s))' % (t, t)
    rsig = ', '.join('+r%s: P.Yes(%s)' % (t, RUN(t)) for t in S)
    rargs = ', '.join('r' + t for t in S)
    placed_bs = ['Nat.is_le(1n, F.across(ps, F.Here{}, ps, %s))' % t for t in S] + ['True{}']
    runs_in = ', '.join('run_inside(ps, %s, %s)' % (t, proj(placed_bs, i, 'placed')) for i, t in enumerate(S))
    RNG = lambda lo, hi: 'P.Yes(Bool.and(Nat.is_le(%dn, F.area(ps)), Nat.is_le(F.area(ps), %dn)))' % (lo, hi)
    # packing
    for lo in [M + 1] + extra:
        rg = Range(pack, lo, lo)
        ins = conj_i(['inside(ps, %s)' % t for t in S] + ['True{}'],
                     ['P.and_r(F.is_smelter(%s), inside(ps, %s), r%s)' % (t, t, t) for t in S] + ['{==}'])
        kinds = dict((t, 'P.and_l(F.is_smelter(%s), inside(ps, %s), r%s)' % (t, t, t)) for t in S)
        emit('def %s_in_%d(+ps: +List<Game.Tile>, %s, %s,\n    distinct: P.Yes(P.separate(%s)), +rng: %s) -> Empty:\n  %s\n'
             % (pack.pre, lo, tiles, rsig, runs, RNG(lo, lo),
                peel_call(rg, ins, kinds, 'distinct', [])))
        emit('# %d smelters that stand in a print do not fit into a box of %d tiles.' % (k, lo))
        emit('def %s_no_%d(+ps: +List<Game.Tile>, %s,\n    distinct: P.Yes(P.separate(%s)),\n    +placed: P.Yes(F.enough(%s, F.Here{}, ps, 1n, ps)), +rng: %s) -> Empty:\n  %s_in_%d(ps, %s, %s, distinct, rng)\n'
             % (pack.pre, lo, tiles, runs, runs, RNG(lo, lo), pack.pre, lo, ', '.join(S), runs_in))
    for lo in extra:
        emit('# The area of a print with %s running smelters is not %d.' % (w, lo))
        emit('def %s_not_%s(+ps: +List<Game.Tile>, %s,\n    +distinct: P.Yes(P.separate(%s)),\n    +placed: P.Yes(F.enough(%s, F.Here{}, ps, 1n, ps))) ->\n    P.Yes(Bool.not(Nat.is_eq(F.area(ps), %dn))):\n'
             '  P.not_i(Nat.is_eq(F.area(ps), %dn),\n    q => %s_no_%d(ps, %s, distinct, placed, range_eq(F.area(ps), %dn, q)))\n'
             % (w, NUM[lo], tiles, runs, runs, lo, lo, pack.pre, lo, ', '.join(S), lo))
    # flow
    HYP = ['+apart: P.Yes(P.separate(ps))', '+distinct: P.Yes(P.separate(%s))' % runs,
           '+apart_ports: P.Yes(P.separate([c, s, o]))',
           '+placed: P.Yes(F.enough(%s, F.Here{}, ps, 1n, ps))' % runs,
           '+ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps))',
           '+lit: P.Yes(F.enough(%s, F.Power{}, ps, 1n, ps))' % runs,
           '+limited: P.Yes(F.capped(ps))', '+grid: P.Yes(Nat.is_le(1n, F.sum(ps, F.Spare{}, ps)))',
           '+belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o))))',
           '+clear: P.Yes(P.separate(%s))' % six]
    if flow.edge:
        HYP.append('+edged: P.Yes(Bool.and(on_edge(ps, c), Bool.and(on_edge(ps, s), on_edge(ps, o))))')
    HYP.append('+routed: P.Yes(served(%s, rs, ps, c, s, o))' % runs)
    HN = ['apart', 'distinct', 'apart_ports', 'placed', 'ported', 'lit', 'limited', 'grid', 'belts', 'clear'] + (['edged'] if flow.edge else []) + ['routed']
    HEAD = '+ps: +List<Game.Tile>, %s, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,\n    +rs: +List<+List<At>>,\n    %s' % (tiles, ',\n    '.join(HYP))
    HEAD_FN = '+ps: +List<Game.Tile>, %s, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,\n    +rs: +List<+List<At>>,\n    %s' % (
        tiles, ',\n    '.join(HYP[:-1] + ['routed: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)) ->\n      P.Yes(served(%s, rs, ps, c, s, o))' % runs]))
    ARGS_IN = 'ps, %s, c, s, o, rs, %s' % (', '.join(S), ', '.join(HN[:-1]))
    ARGS = 'ps, %s, c, s, o, rs, %s' % (', '.join(S), ', '.join(HN))
    BEL = ['F.is_belt(c)', 'F.is_belt(s)', 'F.is_belt(o)']
    kb = dict((t, proj(BEL, i, 'belts')) for i, t in enumerate(PORTS))
    ported_bs = ['Nat.is_le(1n, F.across(ps, F.Port{}, ps, %s))' % t for t in PORTS] + ['True{}']
    frg = Range(flow, M, M)
    # stage 3: everything in hand
    ins = conj_i(['inside(ps, %s)' % t for t in flow.T] + ['True{}'],
                 ['P.and_r(F.is_smelter(%s), inside(ps, %s), r%s)' % (t, t, t) for t in S] + ['n' + t for t in PORTS] + ['{==}'])
    kinds = dict((t, 'P.and_l(F.is_smelter(%s), inside(ps, %s), r%s)' % (t, t, t)) for t in S)
    kinds.update(kb)
    facts = []
    if flow.edge:
        EDG = ['on_edge(ps, c)', 'on_edge(ps, s)', 'on_edge(ps, o)']
        facts += [proj(EDG, i, 'edged') for i in range(3)]
    srv = ['served1(rs, ps, %s, c, s, o)' % t for t in S] + ['True{}']
    facts += ['feds_of(rs, ps, c, s, o, %s, %s, %s, apart_ports, ported, few3, %s,\n      %s)' % (kb['c'], kb['s'], kb['o'], t, proj(srv, i, 'routed'))
              for i, t in enumerate(S)]
    emit('def %s_in(%s,\n    +few3: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)),\n    %s, +nc: P.Yes(inside(ps, c)), +ns: P.Yes(inside(ps, s)), +no: P.Yes(inside(ps, o)),\n    +rng: %s) -> Empty:\n  %s\n'
         % (flow.pre, HEAD, rsig, RNG(M, M), peel_call(frg, ins, kinds, 'clear', facts)))
    # stage 2: the box facts
    emit('def %s_few(%s,\n    +few3: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)), +rng: %s) -> Empty:\n  %s_in(%s, few3,\n    %s,\n    %s,\n    rng)\n'
         % (flow.pre, HEAD, RNG(M, M), flow.pre, ARGS, runs_in,
            ', '.join('port_inside(ps, %s, %s, %s)' % (t, kb[t], proj(ported_bs, i, 'ported')) for i, t in enumerate(PORTS))))
    # stage 1: three tiles that move items
    emit('# %d smelters, three ports and routes between them do not fit into %d tiles.' % (k, M))
    FEW = '''(%%A.add_comm(F.sum(ps, F.Belts{}, ps), 1n) : P.Yes(Nat.is_le(_, 4n))
     few(ps, %(k)dn, apart,
       (%%A.mul_one(F.number(%(runs)s)) : {Nat.is_le(_, F.caps(ps, F.Here{}, ps)) == True{} : Bool}
        F.tallied(%(runs)s, F.Here{}, ps, 1n, ps, distinct, placed)),
       F.poles_ge(F.number(%(runs)s), F.caps(ps, F.Power{}, ps), F.sum(ps, F.Spare{}, ps),
         F.sum(ps, F.Nodes{}, ps),
         (%%A.mul_one(F.number(%(runs)s)) : {Nat.is_le(_, F.caps(ps, F.Power{}, ps)) == True{} : Bool}
          F.tallied(%(runs)s, F.Power{}, ps, 1n, ps, distinct, lit)),
         grid, F.power_sum(ps, ps, limited)),
       le))''' % dict(k=k, runs=runs)
    emit('''def %(pre)s_no(%(HEAD)s,
    +le: P.Yes(Nat.is_le(F.area(ps), %(M)dn))) -> Empty:
  %(pre)s_few(%(ARGS)s,
    routed(%(FEW)s),
    %(FEW)s,
    P.and_i(Nat.is_le(%(M)dn, F.area(ps)), Nat.is_le(F.area(ps), %(M)dn),
      F.floor_ports(ps, %(runs)s, [c, s, o], apart, distinct, apart_ports, placed, ported, lit,
        limited, grid),
      le))
''' % dict(pre=flow.pre, HEAD=HEAD_FN, ARGS=ARGS_IN, M=M, k=k, runs=runs, FEW=FEW))
    HEAD = HEAD_FN
    N = M + 2
    emit('''def %(w)s_split(%(HEAD)s,
    le: P.Yes(Nat.is_le(F.area(ps), %(M1)dn)),
    dec: P.Yes(Nat.is_le(F.area(ps), %(M)dn)) | P.Yes(Bool.not(Nat.is_le(F.area(ps), %(M)dn)))) -> Empty:
  match dec:
    case Inl{+y}:
      %(fpre)s_no(%(ARGS)s, y)
    case Inr{n}:
      %(ppre)s_no_%(M1)d(ps, %(S)s, distinct, placed,
        P.and_i(Nat.is_le(%(M1)dn, F.area(ps)), Nat.is_le(F.area(ps), %(M1)dn),
          above(%(M)dn, F.area(ps), n), le))

def %(w)s_small(%(HEAD)s,
    le: P.Yes(Nat.is_le(F.area(ps), %(M1)dn))) -> Empty:
  %(w)s_split(%(ARGS)s, le, P.decide(Nat.is_le(F.area(ps), %(M)dn)))

# A print with %(w)s running smelters has an area of at least %(N)d.
def %(w)s_need_%(nn)s(%(HEAD)s) ->
    P.Yes(Nat.is_le(%(N)dn, F.area(ps))):
  settle(Nat.is_le(%(N)dn, F.area(ps)), P.decide(Nat.is_le(%(N)dn, F.area(ps))),
    n => %(w)s_small(%(ARGS)s, below(%(M1)dn, F.area(ps), n)))
''' % dict(w=w, HEAD=HEAD, ARGS=ARGS, M=M, M1=M + 1, N=N, nn=NUM[N], fpre=flow.pre, ppre=pack.pre, S=', '.join(S)))

import sys
ks = [int(a) for a in sys.argv[1:]] or [3]
SM = {3: ['a', 'b', 'd'], 4: ['a', 'b', 'd', 'e'], 5: ['a', 'b', 'd', 'e', 'f']}
ORDER = {3: ['a', 'b', 'd', 'c', 's', 'o'], 4: ['a', 'c', 's', 'o', 'b', 'd', 'e'], 5: ['a', 'c', 's', 'o', 'b', 'd', 'e', 'f']}
EXTRA = {3: [], 4: [23], 5: [27]}
for k in ks:
    emit('# %s smelters\n' % WORD[k].capitalize())
    pack = Nest('p%d' % k, SM[k], False, False, SM[k])
    flow = Nest('f%d' % k, SM[k], True, k > 3, ORDER[k])
    theorems(k, flow, pack, EXTRA[k])
open('loops.bend', 'w').write('\n'.join(out))
