"""Two pulverizers whose sand leaves on one plain conveyor: every state they can reach, whatever the order of turns and whichever works.
  python3 try_pair.py        Computed, not proved: it shows that the invariant of ManyPair.src is kept.
w: ticks in which the craft surely doesn't end (39 anew), s: sand kept in the machine, q: visits of the belt until its entry has
room (12 after an item; the proof in ManyPair.src also covers an item put on in the same visit, this search doesn't), z: ticks to the next offer from the store (every 5th tick). The entry may also have room sooner."""
from itertools import permutations
def fits(w, s, q, z, f):
    """f: 1 for who still has a turn: A, B, belt. z counts to the next offer, 0 in the tick of it."""
    if s[0] and s[1] or max(s) > 1: return False
    for i in (0, 1):
        o = 1 - i
        if s[i]:
            # ticks until it is gone, this one included
            wait = q + 5
            if not (w[o] >= q + 5 - (1 - f[o]) and w[i] >= q + 22 - 0 - (1 - f[i])): return False
    return q <= 12
def go():
    start = (39, 39, 0, 0, 0, 0); seen = {start}; todo = [start]; most = [0, 0]; low = {}
    while todo:
        w0, w1, s0, s1, q, z = todo.pop()
        for order in permutations((0, 1, 2)):
            states = [((w0, w1), (s0, s1), q)]
            for i in order:
                new = []
                for w, s, q1 in states:
                    if i == 2: new.append((w, s, max(q1 - 1, 0))); continue
                    for act in ((w[i], 0), (max(w[i] - 1, 0), 0)) + (((39, 1),) if w[i] == 0 else ()):
                        w2, s2 = list(w), list(s); w2[i] = act[0]; s2[i] += act[1]
                        # a sand just made is offered at once, one from the store in every 5th tick
                        opts = [(tuple(w2), tuple(s2), q1)]
                        if s2[i] and (act[1] and not s[i] or z == 0):
                            s3 = list(s2); s3[i] -= 1; put = (tuple(w2), tuple(s3), 12)
                            opts = [put] if q1 == 0 else opts
                        new += opts
                states = new
            for w, s, q1 in states:
                n = (*w, *s, q1, (z - 1) % 5)
                if n not in seen: seen.add(n); todo.append(n)
                for i in (0, 1):
                    if s[i]:
                        k = (n[5]); a = low.setdefault((i, k), [99, 99, 99]); a[0] = min(a[0], w[1-i] - q1); a[1] = min(a[1], w[i] - q1)
                most = [max(most[0], max(s)), max(most[1], sum(s))]
    print(len(seen), 'states; most sand kept in one machine', most[0], 'in both', most[1]); print('stored, by z: least w of the other - q, own w - q', low)
    lastq = {}
    for w0, w1, s0, s1, q, z in seen:
        if not s0 and not s1 and q: lastq[q] = min(lastq.get(q, 99), max(w0, w1))
    print('q: least of the larger w', lastq)
go()
