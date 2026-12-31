"""How many ticks the crafts of each maker take with the game's 32-bit floats, over the whole cycle of its progress.

  python3 explore/recipe/clock.py            prints a table; group(ticks) is used by recipes.py

progress += 1f / craftTime; if(progress >= 1f) progress %= 1f (GenericCrafter.java, updateTile and craft).
"""
import json
import struct
from functools import lru_cache
from pathlib import Path


def f32(x):
    return struct.unpack('f', struct.pack('f', x))[0]


@lru_cache(None)
def crafts(ticks):
    """{length: how many} over one full cycle: what is left over after a craft decides all that follows."""
    gain, bits = f32(1 / ticks), 30
    while (gain * 2 ** bits) % 1:
        bits += 1
    g, one = int(gain * 2 ** bits), 2 ** bits

    def rounded(s):         # to 24 bits, ties to even
        k = s.bit_length() - 24
        if k <= 0:
            return s
        half = 1 << (k - 1)
        low = s & ((1 << k) - 1)
        s >>= k
        if low > half or (low == half and s & 1):
            s += 1
        return s << k
    seen, p, order = {}, 0, []
    while p not in seen:
        seen[p] = len(order)
        n = 0
        while p < one:
            p, n = rounded(p + g), n + 1
        p -= one
        order.append(n)
    out = {}
    for n in order:         # the start counts too
        out[n] = out.get(n, 0) + 1
    return out


def prompt(ticks):
    """No craft takes longer than craftTime, so a maker that never waits delivers its rate under Float too."""
    return max(crafts(ticks)) <= ticks


if __name__ == '__main__':
    facts = json.loads((Path(__file__).parent.parent / 'facts/facts.json').read_text())
    for c in facts['crafters']:
        if c.get('craftTimeTicks'):
            t = int(c['craftTimeTicks'])
            print(f"{c['name']:24} {t:4} {'prompt' if prompt(t) else 'late':7} {crafts(t)}")
