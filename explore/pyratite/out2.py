# The outlet belt of the 4x3 for two mixers: one gives from behind (place 0), one from the side (place 1/2).
import sys
from gen_belt import visit, ONE, GAP
SLOW = 18790482; SIDE = 1 << 28; OPEN = 375809638   # 0.7 as a float times 2^29, see Machine.open
def enter2(s, side):
    ps, low = s
    ok = low > OPEN if side else low >= GAP
    return (ps + ((SIDE if side else 0),), low) if len(ps) < 3 and ok else None
def states():
    seen, todo = set(), [((), ONE)]
    while todo:
        s = todo.pop()
        if s in seen: continue
        seen.add(s); todo += [visit(s, 1, SLOW)] + [e for e in (enter2(s, 0), enter2(s, 1)) if e]
    return seen
def waits(s):
    """Visits until each of the two finds the belt open, for the entrance as it is after a visit."""
    r = []
    for side in (0, 1):
        n, t = 0, s
        while not (enter2(t, side) and t[1] == min(t[0] + (ONE,))): t = visit(t, 1, SLOW); n += 1
        r.append(n)
    return r
if __name__ == '__main__':
    S = states(); W = {s: waits(s) for s in S}
    print(len(S), 'states, longest waits', max(w[0] for w in W.values()), max(w[1] for w in W.values()))
