"""Prints, for each range of silicon a second, what n copies of the best print for their share score, and the most
tiles one print may have before copies win. Score: tiles x copies x 1.2^(copies - 1), exact in fractions."""
from fractions import Fraction as F
import math

# Largest rate of a print, its tiles, and what is known about it running (model/STATUS.md, REPORT.md).
PRINTS = [(F(3, 2), 8, "proved"), (F(3), 12, "proved"), (F(9, 2), 18, "proved"), (F(6), 24, "proved"), (F(15, 2), 28, "tested")]


def score(a, n):
    return a * n * F(6, 5) ** (n - 1)


for low, top in [(F(21, 2), F(12)), (F(12), F(27, 2)), (F(27, 2), F(15))]:
    print(f"over {float(low)} up to {float(top)}:")
    for only in (("proved",), ("proved", "tested")):
        best = min((score(a, n), n, a, how) for n in range(2, 11) for r, a, how in PRINTS if how in only and n * r >= top)
        s, n, a, how = best
        print(f"  {n} x {a} tiles ({how}): score {float(s):g}; one print wins up to {math.floor(s)} tiles")
