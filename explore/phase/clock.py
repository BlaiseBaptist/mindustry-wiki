# Writes the limits of WeaverClock.bend: the most progress a weaver can have if it still needs r full ticks
# before the one that ends its craft (8947849 a tick, rounded to 24 bits, a craft is 2^30).
def nearest(s, half):
    bit = 2 * half
    return (s + (half - 1 if s & bit == 0 else half)) & ~(bit - 1) & 0xffffffff
def rounded(s):
    if s < 1 << 24: return s
    half = 1
    while s >= half << 25: half *= 2
    return nearest(s, half)
def capped(t, top):
    # Timing.capped: what every size of number up to t rounds to stays within top.
    if min(t, (1 << 24) - 1) > top: return False
    for k in range(6):
        half, lo, hi = 1 << k, 1 << 24 + k, 1 << 25 + k
        if t >= lo and ((min(t, hi - 1) + half) & ~(2 * half - 1)) > top: return False
    return True
G, W = 8947849, 1 << 30
low, out = W - 1, []
for r in range(119):
    x = low - G + 200
    while not capped(x + G, low): x -= 1
    out.append(x); low = x
if __name__ == "__main__": print(out, rounded(W - 1 + G) - W)
