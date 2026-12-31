"""Do the steps of sums3.py cover everything the three presses do? Follows runs of trial3.py turn by turn: each turn
must be one of the steps, with all its conditions true, and the numbers w, e must stay true of the belt:
its last coal is within 7 + w visits of the end, its first within e. Stops at the first turn that fits none.

  python3 explore/graphite/proof/trial3_ghost.py RUNS TICKS SEED
"""
import collections, random, sys
import sums3
from trial3 import *

VF = 43003328
STEPS, used = sums3.sum_steps(), collections.Counter()


def off(x): return max(0, -(-(ONE - x) // VF))
def val(f, v): return sum(c * (v[k] if k else 1) for k, c in f.items())


class Followed(Trio):
    def __init__(self, rng):
        super().__init__(rng)
        self.w, self.e, self.Y, self.V, self.u = 0, 13, 0, 0, 6
        self.f = dict(fa=0, fb=0, fc=0, f4=0, f6=0)
        self.log = self.real()

    def real(self):
        a, b, c = self.a
        return dict(a=a, b=b, c=c, n=len(self.belts[4][0]), l=self.level, y=int(self.flip), z=int(self.flip2), s=self.last,
                    u=self.u, LA=self.left[0], LB=self.left[1], LC=self.left[2],
                    w=self.w, e=self.e, Y=self.Y, V=self.V, **self.f)

    def go(self, prefix, **free):
        """some step with this name leads from the last state to this one"""
        old, why = self.log, []
        for name, (was, new, cs) in STEPS.items():
            if not name.startswith(prefix): continue
            atoms = {**old, **free}
            # before: e.g. a = 2 + a: the atom is what is left
            fit = True
            for k, f in was.items():
                if f == sums3.var(k): continue
                rest = old[k] - f.get('', 0)
                if k in f: atoms[k] = rest; fit &= rest >= 0
                else: fit &= rest == 0
            if not fit: continue
            if not all(any(val(p, atoms) <= val(q, atoms) for p, q in cl) for cl in cs):
                why.append((name, [i for i, cl in enumerate(cs) if not any(val(p, atoms) <= val(q, atoms) for p, q in cl)])); continue
            after = {k: val(f, atoms) for k, f in new.items()}
            self.w, self.e, self.Y, self.V, self.u = (after[k] for k in 'weYVu')
            for k in self.f: self.f[k] = after[k]
            now = self.real()
            odd = {k: (after[k], now[k]) for k in now if after[k] != now[k]}
            if odd:
                self.w, self.e, self.Y, self.V, self.u = (old[k] for k in 'weYVu'); self.f = {k: old[k] for k in self.f}
                why.append((name, odd)); continue
            used[name] += 1; self.log = now
            low = [k for k, cl in sums3.inv(now).items() if not any(val(sums3.lf(p), {}) <= val(sums3.lf(q), {}) for p, q in cl)]
            assert not low, ('bound', name, low, now)
            return
        raise AssertionError(('no step', prefix, old, self.real(), free, why))

    def fits(self):
        q, low = self.belts[4]
        assert not q or (off(low) <= 7 + self.w and off(q[0]) <= self.e), ('belt', self.w, self.e, [off(x) for x in q], off(low))

    def coming(self):
        """What PressState3.Coming says besides, at any moment: f is 1 while belt 7 still has its turn."""
        q, low = self.belts[4]; f, n, w = self.f['f4'], len(q), self.w
        far = [off(x) for x in q]
        assert not (1 <= n < 3 and self.level) or q[-1] < GAP + (0 if f else VF + 32), ('shut', f, q, self.level)
        assert f or not q or low == q[-1], ('low', q, low)
        assert all(y == 0 or y + GAP <= x + 32 for x, y in zip(q, q[1:])), ('apart', q)
        assert n != 3 or far[2] <= 7 + w, ('third', f, w, far)
        assert n != 3 or w > 6 or far[1] <= 2 + w, ('middle', f, w, far)
        assert n != 2 or far[1] <= 7 + w, ('second', f, w, far)
        assert w <= 6 or n == 3 and all(x <= y + 6 * VF for x, y in zip(q, q[1:])), ('close', f, w, far)

    def tick(self):
        self.time += 1; self.clock = (self.clock + 1) % 20
        q, low = self.belts[4]
        if q and low >= GAP and len(q) < 3:
            w2 = min(self.w, 1); e2 = min(self.e, 8 if len(q) == 1 else 3)
            if (w2, e2) != (self.w, self.e): self.go(f'belt_ready{len(q)}', w2=w2, e2=e2); self.fits()
        self.level += (came := self.arrives())
        self.todo, self.done = self.order[:], []
        self.d += 3 * self.x
        b, l0, fed = self.belts[4], self.log['l'], 0
        for _ in range(6):
            if self.level >= 1 and len(b[0]) < 3 and GAP <= b[1]: b[0] = b[0] + [0]; self.level -= 1; fed += 1
        self.level = min(self.level, 5)
        self.g = 0 if self.level >= 5 else max(0, self.g + 3 * self.x - 45 * K * came)
        V2 = (self.Y if l0 >= 5 else self.V) + 45 * came
        self.go(f'tick_{"came" if came else "none"}_{["kept", "fed", "two"][fed]}_', V2=V2, Y2=self.Y + 3 if self.level >= 5 else min(self.Y + 3, V2 + 45), l2=self.level)
        self.coming()
        for i in self.todo: self.visit(i, self.clock % 5 == 0); self.coming()

    def visit(self, i, fire):
        if i < 3:
            left = self.left[i]; idle = self.a[i] < 2; ends = None
            super().visit(i, fire)
            by = left if self.left[i] == 90 and not idle else 1
            self.go('abc'[i] + '_', Y2=max(0, self.Y - by), V2=max(0, self.V - by))
        elif i == 7:
            super().visit(i, fire); self.go('lift_')
            assert self.wait7 <= self.timer + self.u * self.unit, ('timer', self.timer, self.u)
        elif i == 4:
            b = self.belts[4]
            if not b[0]: b[1] = ONE; self.go('belt_empty'); return
            ps = b[0] = b[0][:]; ps[0] = lead(ps[0], FAST); stuck = False
            while ps and ps[0] >= ONE:
                to = self.side(1, 0, 'flip')
                if to is None: stuck = True; break
                self.a[to] += 1; self.took[to] += 1; ps.pop(0)
                self.go('belt_' + 'ab'[to])
                if ps: ps[0] = lead(ps[0], FAST)
            for j in range(1, len(ps)): ps[j] = follow(ps[j], ps[j - 1], FAST)
            b[1] = min(ps) if ps else ONE
            if not ps: return
            if stuck:
                if len(ps) == 3: self.go('belt_stuck3', w2=max(4, off(b[1]) - 7))
                else: self.go('belt_stuck', w2=max(0, self.w - 1))
            else: self.go('belt_moves', w2=max(0, self.w - 1))
            self.fits()
        else: super().visit(i, fire)


if __name__ == '__main__':
    runs, ticks, seed = map(int, sys.argv[1:4])
    for r in range(runs):
        t = Followed(random.Random(seed * 10**6 + r))
        try:
            for _ in range(ticks): t.tick()
        except AssertionError as e:
            print('run', r, 'tick', t.time); print(str(e)[:1800]); break
    else: print('every turn is a step,', runs, 'runs of', ticks, 'ticks')
    print('never used:', [k for k in STEPS if not used[k]])
