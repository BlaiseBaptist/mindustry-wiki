"""Does one tick keep the invariant of the silicon side? Ovens A and B share the fast belt 6, C has the slow belt 10 alone.
Every abstract state (a test, not a proof). usage: induct_out.py [mutant]

Belt 6 holds at most one item of each. a, b: deadline of its item (None: none), front: whose item is ahead, wait: B's silicon
is in the oven. cc: steps before the step that ends the craft. phase: ticks since the smelters' 5-tick timer fired.
Invariant:  a + 16 <= cc A.   b + 1 <= cc B, b <= 18.   wait: no b, N + 10 <= cc B and N + 1 <= cc A,
The rear item is at least 5 behind.  N: the ticks until a timer tick that finds a <= 3.
A never waits: it finds at most B's item, which entered at the middle. Same for C: c + 10 <= cc C, checked by hand below."""
import sys, itertools
mutant = sys.argv[1] if len(sys.argv) > 1 else ''
NEW_A, NEW_B, CLEAR = (13, 7, 3) if mutant != 'slow' else (29, 15, 8)
def due(a, phase):
    "ticks until the timer fires with a <= CLEAR (0: at the next tick)"
    m = max((a if a is not None else 0) - CLEAR, 0); n = m
    while (phase + 1 + n) % 5: n += 1
    return n
def inv(s):
    a, b, front, wait, ca, cb, ph = s
    if a is not None and not 0 <= a <= ca - 16: return False
    if b is not None and not (0 <= b <= min(18, cb - 1) and not wait): return False
    if wait and (due(a, ph) + 10 > cb or due(a, ph) + 1 > ca): return False
    if (b if front == 'b' else a) == 0: return False           # the sink takes everything: a lead at the end has left
    if a is not None and b is not None and abs(a - b) < 5 or (a is not None and b is not None and (a > b) != (front == 'b')): return False
    return 0 <= ca <= 39 and 0 <= cb <= 39
def visit(s):
    a, b, front = s; out = []
    items = [x for x in (('a', a), ('b', b)) if x[1] is not None]
    if front == 'b': items.reverse()
    for k in range(len(items) + 1):              # k items leave; those with e <= 1 must, one after another
        if k < len(items) and items[k][1] <= 1: continue
        nd = {}; prev = None
        for o, e in items[k:]:
            e = max(e - 1, 0) if prev is None else max(max(e - 1, 0), prev + 5); nd[o] = prev = e
        out.append((nd.get('a'), nd.get('b'), items[k][0] if k < len(items) else 'a'))
    return out
def add(belt, o):
    a, b, front = belt
    if o == 'a':
        assert a is None; return (NEW_A if b is None else max(NEW_A, b + 5), b, 'a' if b is None else 'b')
    assert b is None; return (a, NEW_B if a is None else max(NEW_B, a + 5), 'b' if a is None else 'a')
def ticks(s, order):
    a, b, front, wait, ca, cb, ph = s; ph2 = (ph + 1) % 5; fire = ph2 == 0
    # seen: a's deadline when the belt last updated; what enters later in the tick is not seen (Blocks: low)
    todo = [((a, b, front), a, wait, ca, cb)]
    for who in order:
        nxt = []
        for belt, seen, w, ca, cb in todo:
            if who == 'T':
                for v in visit(belt): nxt.append((v, v[0], w, ca, cb))
            elif who == 'A':
                nxt.append((belt, seen, w, ca, cb))                       # stalled, or a step more than 40
                if ca > 0: nxt.append((belt, seen, w, ca - 1, cb))
                else:
                    if belt[0] is not None: raise Exception('A finds its own item', s)
                    nxt.append((add(belt, 'a'), seen, w, 39, cb))
            else:
                for worked, c2, w2, made in ((0, cb, w, 0), (1, cb - 1, w, 0)) if cb > 0 else ((0, 0, w, 0), (1, 39, w, 1)):
                    if made and (w or belt[1] is not None): raise Exception('B finds its own item', s)
                    # It must get in if a <= CLEAR when the belt last updated, and may otherwise.
                    sure = seen is None or seen <= CLEAR
                    if made or (w2 and fire):
                        # It got in past an item seen by the last update, so that item is far enough: a <= CLEAR.
                        in_ = belt if seen is None else (min(belt[0], CLEAR) if belt[0] is not None else None, *belt[1:])
                        nxt.append((add(in_, 'b'), seen, False, ca, c2))
                        if not sure: nxt.append((belt, seen, True, ca, c2))
                    else: nxt.append((belt, seen, w2, ca, c2))
        todo = nxt
    return [(*belt, w, ca, cb, ph2) for belt, seen, w, ca, cb in todo]
def main():
    n = moves = 0; bad = []
    for a, b, front, wait, ph in itertools.product([None, *range(40)], [None, *range(40)], 'ab', (False, True), range(5)):
        if wait and b is not None or (front == 'b' and b is None) or (front == 'a' and a is None and b is not None): continue
        la = max(0 if a is None else a + 16, due(a, ph) + 1 if wait else 0); lb = max(0 if b is None else b + 1, due(a, ph) + 10 if wait else 0)
        for ca, cb in itertools.product({la, la + 1, 39} | ({0} if la == 0 else set()), {lb, lb + 1, 39}):
            s = (a, b, front, wait, ca, cb, ph)
            if not inv(s): continue
            n += 1
            for order in itertools.permutations('ABT'):
                try:
                    for r in ticks(s, order):
                        moves += 1
                        if not inv(r): bad.append((s, order, r))
                except Exception as e: bad.append(e.args)
    print('silicon', mutant, 'states', n, 'moves', moves, 'failing', len(bad))
    for x in bad[:3]: print('  FAIL', x)
    print('C: new item 29 + 10 <= 39 after a craft; at a craft cc = 0, so none is left:', 29 + 10 <= 39)
main()
