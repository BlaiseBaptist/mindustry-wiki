#!/usr/bin/env python3
"""unique.py out.jsonl [DIR]: the prints of a search that differ up to turning and mirroring; writes them to DIR.
Which bit a sorter or gate starts with is left out (it follows from its rotation, always 0 here)."""
import json, sys, os
D = [(1, 0), (0, 1), (-1, 0), (0, -1)]
S = ["east", "north", "west", "south"]

def forms(p):
    own = [t for t in p["tiles"] if not t.get("outside")]
    out = [t for t in p["tiles"] if t.get("outside")]
    for t in range(8):
        def f(x, y):
            if t & 1: x = -x
            if t & 2: y = -y
            return (y, x) if t & 4 else (x, y)
        size = lambda b: 2 if b in ("silicon-smelter", "distributor") else 1
        def low(u, x, y):
            s = size(u["block"]) - 1
            a, b = f(x, y), f(x + s, y + s)
            return min(a[0], b[0]), min(a[1], b[1])
        turn = lambda r: D.index(f(*D[r]))
        ox = min(low(u, u["x"], u["y"])[0] for u in own)
        oy = min(low(u, u["x"], u["y"])[1] for u in own)
        move = lambda q: (q[0] - ox, q[1] - oy)
        rows = []
        for u in own + out:
            rot = turn(u["rot"]) if "conveyor" in u["block"] and u["block"] not in ("bridge-conveyor", "phase-conveyor") else 0
            if u["block"] == "power-node": continue
            rows.append((u["block"], move(low(u, u["x"], u["y"])), rot, u.get("item", ""), move(f(*u["to"])) if "to" in u else ()))
        ports = [("in", i["item"], move(f(i["x"], i["y"])), turn(S.index(i["from"]))) for i in p["inlets"]]
        ports += [("out", "", move(f(o["x"], o["y"])), turn(S.index(o["side"]))) for o in p["outlets"]]
        yield str((sorted(rows), sorted(ports)))

if __name__ == "__main__":
    seen = {}
    for l in open(sys.argv[1]):
        p = json.loads(l)
        seen.setdefault(min(forms(p)), p)
    bare = {}
    for k, p in seen.items():
        q = dict(p, outlets=[], tiles=[t for t in p["tiles"] if not t.get("outside")])
        bare.setdefault(min(forms(q)), []).append(p)
    print(len(seen), "prints with their outlets,", len(bare), "without")
    if len(sys.argv) > 2:
        os.makedirs(sys.argv[2], exist_ok=True)
        for i, ps in enumerate(bare.values()):
            p = min(ps, key=lambda p: (len(p["tiles"]), len(p["outlets"])))
            p["name"] += "-%d" % (i + 1)
            json.dump(p, open(f"{sys.argv[2]}/{p['name']}.json", "w"))
