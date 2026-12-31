"""The 40 prints of 7x6 that claude/bend-search-lim9 4d89ff7 left for eight smelters, with every choice of outlets.

    python3 explore/check/outlets.py SURVIVORS.txt BASE.json OUTDIR
SURVIVORS.txt: results/above/k8-7x6-survivors.txt of that branch. BASE.json: its prints/k8-7x6-1.json. They had titanium belts behind
the outlets; the law has plain ones. Follow with `swap FILE 10.55 0 0 DIR`, which says what each misses.
"""
import copy
import itertools
import json
import pathlib
import re
import sys

ITEMS = ["sand", "coal", "silicon", None]
base = json.load(open(sys.argv[2]))
out = pathlib.Path(sys.argv[3])
out.mkdir(parents=True, exist_ok=True)
for line in open(sys.argv[1]):
    head, blocks = line.rsplit("]: ", 1)
    number = int(re.search(r"SURVIVES (\d+)", head)[1])
    movers = eval(re.search(r"movers (\[.*)", head)[1] + "]")
    d = copy.deepcopy(base)
    at = {(t["x"], t["y"]): t for t in d["tiles"]}
    for spot, text in zip(movers, blocks.split(), strict=True):
        at[spot].pop("item", None)
        if text == "Router":
            at[spot].update(block="router", rot=0)
            continue
        name, a = re.fullmatch(r"(\w+)\((.*)\)", text).groups()
        a, t = a.split(","), at[spot]
        t["rot"] = 0
        item = None
        if name == "Sorter":
            t["block"], item = ("inverted-sorter" if a[1] == "true" else "sorter"), ITEMS[int(a[0])]
        elif name == "Unloader":
            t["block"], item = "unloader", ITEMS[int(a[0])]
        elif name == "Gate":
            t["block"] = "underflow-gate" if a[0] == "true" else "overflow-gate"
        elif name == "Belt":
            t["block"], t["rot"] = ["conveyor", "titanium-conveyor", "armored-conveyor"][int(a[0])], int(a[1])
        else:
            assert text == "Span(1,99)" and t["block"] == "phase-conveyor", text
        if item:
            t["item"] = item
    sides = [(4, 0, "south"), (0, 2, "west"), (0, 3, "west"), (4, 5, "north")]
    for n in range(1, 5):
        for some in itertools.combinations(range(4), n):
            d["outlets"] = [dict(zip(("x", "y", "side"), sides[i])) for i in some]
            json.dump(d, open(out / f"{number:02}-{''.join(map(str, some))}.json", "w"))
