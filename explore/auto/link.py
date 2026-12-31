"""The phase link at an inlet: tests the numbers used in the proof on every state.
a: the outside end (n, count, had), e: the end in the print. r: how many of the next feeds may be refused.
A tick: wake, feed (up to 6 items), then a and e are updated in either order; e may or may not get rid of an item."""
import itertools
def tau(fa, na, c, had, fe, ne):
    if na < 10: return 0
    if fa and not had: return 2
    if not fa and not had: return 3
    s = 0 if ne < 10 else (1 if fe else 2)             # open, due, shut
    if not fa: return ((2, 2, 2), (1, 1, 3))[c][s]
    return ((1, 1, 3), (0, 2, 2))[c][s]
bad = 0; seen = 0; hold = 0
def need(ok, *what):
    global bad
    if not ok: bad += 1; print('FAILS', *what) if bad < 12 else None
# a: count <= 1 after an update; it goes up only when warm and had, and sends at 2
def upd_a(na, c, had, ne, warm):
    c2 = c + (1 if warm and had else 0)
    if c2 < 2: return na, c2, True, ne
    c2 -= 2
    if na > 0 and ne < 10: return na - 1, c2, True, ne + 1
    return na, c2, True, ne
for na, ne, c, had, warm in itertools.product(range(11), range(11), (0, 1), (False, True), (False, True)):
    if had and not warm: continue                      # the first tick starts from bare cells
    if not had and c: continue
    # one refused feed: before the wake both are done
    if na == 10: need(tau(0, na, c, had, 0, ne) >= 1 + tau(1, na, c, had, 1, ne), 'refused', na, ne, c, had)
    for fe in (0, 1):
        # a's update, e as it is
        n2, c2, h2, e2 = upd_a(na, c, had, ne, warm)
        need(tau(0, n2, c2, h2, fe, e2) <= tau(1, na, c, had, fe, ne), 'a', (na, c, had), (fe, ne), (n2, c2, e2)); seen += 1
    for fa in (0, 1):
        if not fa and not had: continue
        # e gives an item away, or has none
        if ne: need(tau(fa, na, c, had, 0, ne - 1) <= tau(fa, na, c, had, 1, ne), 'e gives', fa, na, c, ne)
        if ne < 10: need(tau(fa, na, c, had, 0, ne) == tau(fa, na, c, had, 1, ne), 'e keeps', fa, na, c, ne)
        # stuck: it may go up, and then both ends are full
        if ne and tau(fa, na, c, had, 0, ne) > tau(fa, na, c, had, 1, ne): need(na == 10 and ne == 10 and tau(fa, na, c, had, 0, ne) <= 3, 'stuck'); hold += 1
print('states', seen, 'cuts', hold, 'bad', bad)
# the numbers, in steps times m: k smelters, owed <= m * k
for k in range(1, 9):
    for item, w in (('coal', 40), ('sand', 20)):
        ok = 4 * k <= w; full = 10 * w * k + 20 * w + 5 * w - 3 * k; starved = 25 * w - 40 * (k - 1) * 0 # both ends, credit
        print(k, item, 'entry', ok, 'brim', full - (w + 0) if ok else '-') if item == 'sand' else None
