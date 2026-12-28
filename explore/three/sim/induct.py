"""Does one tick keep the invariant of a line (coal or sand)? Every abstract state, not only those a run reaches (a test,
not a proof). usage: induct.py line(0 coal, 1 sand) part parts [mutant]

A state: es, the deadlines of the 0 to 3 belt items; g, the credit; E, the line's energy; D. The test takes D and E at the
edge of what the invariant allows: more E only helps. It runs in whole ticks, for labour rates L = 1, 2, 3 of 3.
A tick: the feed adds L to g and places items; the ovens work w = 0..3 ticks (E - w, and D + L - w); the belt moves.
The lead stays at the end (e = 0) only if all three ovens are full of the item, and then E >= P (30 + n) + g - 120."""
import sys, itertools
f, part, parts = map(int, sys.argv[1:4]); mutant = sys.argv[4] if len(sys.argv) > 4 else ''
P = (40, 20)[f]; CAP = (1121, 581)[f]; M = 1121; G = 5 * P
ROOM = 7 if mutant != 'slow' else 3          # mutant: a belt that clears its entrance later
FULL = 30 if mutant != 'small' else 22       # mutant: a blocked belt means less stock
def slack(es): return max([0] + [e + 5 * (len(es) - 1 - j) - ROOM for j, e in enumerate(es)])
def shape(es):
    n = len(es); return all(5 * (j - 1) <= e <= 23 - 5 * (n - j) for j, e in enumerate(es, 1))
def K(es, g, E): r = slack(es); return g + 3 * r <= G or E >= CAP + 3 * r
def inv(es, g, E, D): return shape(es) and 0 <= g <= G and E >= 0 and D <= M and D <= E + M - CAP and K(es, g, E)
def feeds(es, g, L):
    "(es, g, energy gained)"
    n = len(es); g += L
    must = 0
    if n < 3 and (not es or es[-1] <= ROOM): must = min(g // P, 3 - n)
    for k in range(must, 3 - n + 1):
        e2 = [min(e, 8 - 5 * (n - 1 - j)) for j, e in enumerate(es)] if k else list(es); h = g
        for _ in range(k): e2.append(max(13, e2[-1] + 5) if e2 else 13)
        h = max(g - k * P, 0); h2 = min(h, G)
        yield tuple(e2), h2, k * P + h2 - (g - L)
def visits(es):
    "(es, blocked, items that left)"
    for out in range(len(es) + 1):
        rest = es[out:]; nd = []
        for e in rest: nd.append(max(e - 1, 0) if not nd else max(max(e - 1, 0), nd[-1] + 5))
        yield tuple(nd), bool(nd) and nd[0] == 0, out
def main():
    tested = moves = 0; bad = []
    states = [es for n in range(4) for es in itertools.product(range(24), repeat=n) if shape(es)]
    for es in states[part::parts]:
        r = slack(es)
        for g in range(G + 1):
            low = 0 if g + 3 * r <= G else CAP + 3 * r
            for E in {low, max(low, CAP - 3), max(low, CAP), max(low, CAP + 6)}:
                D = min(M, E + M - CAP)
                if D < 0: continue
                assert inv(es, g, E, D); tested += 1
                for L in (1, 2, 3):
                    for e2, g2, up in feeds(es, g, L):
                        for e3, blocked, _ in visits(e2):
                            for w in range(4):
                                E2 = E + up - w
                                if blocked: E2 = max(E2, P * (FULL + len(e3)) + g2 - 120)
                                if E2 < 0: continue
                                D2 = max(D + L - w, 0)
                                # D grows past M only in a stall. A stall for want of this item means E <= stall; a stall for the
                                # other item is bounded by the other line. So the bound on D is tested apart, below.
                                moves += 1
                                if not (shape(e3) and 0 <= g2 <= G and min(D2, M) <= E2 + M - CAP and K(e3, g2, E2)):
                                    bad.append((es, g, E, D, 'L', L, 'fed', e2, g2, 'w', w, '->', e3, g2, E2, D2))
    # an oven short of the item: the others hold at most 10 each, it holds 0 coal or at most 1 sand
    stall = P * ((20, 21)[f] + 3) + G
    print('coal' if f == 0 else 'sand', mutant, 'part', part, 'states', tested, 'moves', moves, 'failing', len(bad), 'stall energy', stall, '< cap', CAP, stall < CAP)
    for b in bad[:3]: print('  FAIL', b)
main()
