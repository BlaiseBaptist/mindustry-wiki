"""Every load a plain conveyor can have while an item always waits behind it.

Free choices: how many waiting items get in, and whether the block ahead takes one.
Prints the set (after its own update), the largest `low`, and Bend source for the list."""
import sys
ONE, GAP, SIDE = 536870912, 214748368, 375809632
SPEED = int(sys.argv[1]) if len(sys.argv) > 1 else 18790482
def rounded(s):
    if s < 16777216: return s
    e = s.bit_length() - 24
    u = 1 << e; h = u >> 1; r = s & (u - 1); b = s - r
    if e == 0: return s
    return b + u if (r > h or (r == h and (b >> e) & 1)) else b
above = lambda a, b: rounded(a - b) if b < a else 0
within = lambda x: min(x, ONE)
lead = lambda p: within(min(rounded(p + SPEED), ONE))
follow = lambda q, a: within(min(rounded(q + min(above(above(a, GAP), q), SPEED)), ONE))
def move(ps):  # ps[0] already led; yields (load, low)
    if ps[0] >= ONE:
        if len(ps) == 1: yield (), ONE
        else: yield from move((lead(ps[1]),) + ps[2:])
    new = [ps[0]]
    for q in ps[1:]: new.append(follow(q, new[-1]))
    yield tuple(new), min(new)
def update(load):
    if not load: return [((), ONE)]
    return list(move((lead(load[0]),) + load[1:]))
def feed(load, low):
    if low < GAP or len(load) == 3: return [(load, low)]
    out = []
    while len(load) < 3: load = load + (0,); out.append((load, low))
    return out
start = ((), ONE)
seen, new = {start}, [start]
fedset = set()
while new:
    x = new.pop()
    for f in feed(*x):
        fedset.add(f)
        for y in update(f[0]):
            if y not in seen: seen.add(y); new.append(y)
rest = seen - {start}
print("after update", len(rest), "fed", len(fedset), "largest low", max(l for _, l in rest) / ONE, "of", SIDE / ONE, "loads by size", [sum(len(a) == n for a, _ in rest) for n in range(4)])
stuck = [x for x in seen if len(x[0]) == 3 and x[1] >= GAP]; print("full but open", stuck, "fed low", max(l for a, l in fedset if l != ONE) / ONE)
if __name__ == "__main__" and len(sys.argv) > 2:
    for a, l in sorted(rest): print(a, l)
