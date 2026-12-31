"""Tests what GenAutoTall takes from one turn of a maker, for the craft lengths of all recipes and both timings (tested, not proved).
stock: T held + n rest, work a: c T crafts + c steps, or c times the ticks worked where a craft may be late.
Then a turn lowers c stock by at most n times what a grows, the stock by at most n (1 + short), and a grows by c at least if it worked."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'genauto'))
from sim import gain, rounded, MAKERS
from random import Random

def lengths(T, nominal, crafts):
    """The ticks of one craft after another."""
    if nominal: return [T] * crafts
    (g, f), p = gain(T), 0; out = []; n = 0
    while len(out) < crafts:
        p = rounded(p + g); n += 1
        if p >= f: p -= f; out.append(n); n = 0
    return out

def main():
    kinds = {}; rng = Random(1)
    for T in sorted(MAKERS):
        for nominal in (True, False):
            ls = lengths(T, nominal, 60000 if T in (30, 90) and not nominal else 1500); short, late = int(min(ls) < T), int(max(ls) > T)
            assert T - 1 <= min(ls) and max(ls) <= T + 1, (T, ls)
            kinds.setdefault((short, late), []).append(T)
            if short and late: continue   # clock_for refuses it
            n, c = rng.randint(1, 5), rng.randint(1, 4); held = 10 ** 6; steps = 0; done = did = 0
            stock = lambda: T * held + n * (T - steps)
            work = lambda: c * did if late else c * (T * done + steps)
            for l in ls:
                for i in range(1, l + 1):
                    s, a = stock(), work(); did += 1
                    if i == l: held -= n; done += 1; steps = 0
                    else: steps = min(steps + 1, T)
                    s2, a2 = stock(), work()
                    assert s2 <= s <= s2 + n * (1 + short), ('stock', T, nominal, i, l, s, s2)
                    assert c * s + n * a <= c * s2 + n * a2, ('work', T, nominal, i, l)
                    assert a + c <= a2, ('ticks', T, nominal, i, l)
    print('all turns agree;', {k: len(v) for k, v in kinds.items()}, 'short and late:', kinds.get((1, 1), [])[:8])
main()
