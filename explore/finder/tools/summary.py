#!/usr/bin/env python3
"""Writes results/SUMMARY.md from results/*.tsv: one row a box."""
import collections, glob, os
here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
COLS = [("hardy", 0)] + [(w, i) for i in range(4) for w in ("to", "at")]
rows = collections.OrderedDict()
for f in sorted(glob.glob(here + "/*-k*.tsv")):
    for line in open(f):
        if line.startswith(("#", "recipe\t")) or not line.strip(): continue
        c = line.rstrip("\n").split("\t")
        rows.setdefault((c[0], int(c[1])), collections.OrderedDict()).setdefault((int(c[3]), c[2]), []).append(c)
out = ["# Boxes searched", "", "Made by tools/summary.py from the tables; README.md says what a row leaves out. Computed, not proved.",
       "**none**: searched completely, no print at any load above K - 1. A cost: the cheapest print that passed everything tried; **≥** where the",
       "search was cut or parts stayed open, so that a cheaper one may exist. A load: what it is for, in machines' worth. \"to\" is for every load up to it, \"at\" for\nthat one alone. **\"hardy\" is the one to build:** for every load, and lumps with long pauses don't stop it for good either.",
       "Seconds are for all searches of the box, on 4 cores.", ""]
for (r, k), boxes in rows.items():
    out += [f"## {r}, {k} machine{'s' * (k > 1)}", "", "| box | tiles | searched | " + " | ".join(f"{w} {k - i / 4:.2f}" for w, i in COLS) + " | seconds |", "| --- | ---: | --- |" + " ---: |" * (len(COLS) + 1)]
    for (tiles, box), rs in boxes.items():
        flood = [c for c in rs if c[5] == "any"]
        whole = all(not c[16].startswith("cut") for c in rs)
        cells = []
        if True:
            for w, i in COLS:
                own = [c for c in rs if c[5] == f"{w} {k - i / 4:.2f}"]
                cost = [int(c[15]) for c in own if c[15] != "-"]
                sure = all(not c[16].startswith("cut") and c[14] == "0" for c in own)
                cells.append("" if not own else (str(min(cost)) if sure else f"≤ {min(cost)}") if cost else "none" if sure else "?")
        if all(c[16] == "none" for c in flood) and len(flood) == len(rs): cells = ["none"] + [""] * (len(COLS) - 1)
        out.append(f"| {box} | {tiles} | {'completely' if whole else 'in part'} | " + " | ".join(cells) + f" | {sum(float(c[17]) for c in rs):.1f} |")
    out.append("")
text = "\n".join(out).replace("**≥** where", "**≤** where")
open(here + "/SUMMARY.md", "w").write(text)
