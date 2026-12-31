#!/usr/bin/env python3
"""pack.py K W H [out.json]: the cheapest packing of K pulverizers in a W x H box, by CP-SAT.

A necessary-looking model, not the game: every tile has a type, every item goes where the types may send it ("tries"), and flows
in units of one pulverizer (1.5 a second) have to bring scrap to every machine and its sand out. Scrap may never try to go through an
outlet, and no conveyor may get both. What it finds is tested by try.py; what it calls impossible is impossible only for these types:
pulverizer, conveyors (plain, titanium), sorters (unset, scrap, sand), gate, unloaders (scrap, sand), an unlinked phase
conveyor as inlet, and one small node, two linked ones or a large one.
"""
import json, sys, os
from ortools.sat.python import cp_model

D = [(1, 0), (0, 1), (-1, 0), (0, -1)]
SIDE = ["east", "north", "west", "south"]
# scrap unloader U, sand unloader V, conveyors 0..3 plain, 4..7 titanium, S0 unset sorter, SC sorter set to scrap (scrap straight on),
# SS sorter set to sand, G gate, F phase end
COST = {"P": 55, "E": 0, "N": 8, "L": 0, "U": 55, "V": 55, "S0": 4, "SC": 4, "SS": 4, "G": 6, "F": 32, **{f"C{d}": 1 for d in range(4)}, **{f"T{d}": 3 for d in range(4)}}
KINDS = list(COST)
BLOCK = {"P": "pulverizer", "N": "power-node", "U": "unloader", "V": "unloader", "S0": "sorter", "SC": "sorter", "SS": "sorter", "G": "underflow-gate", "F": "phase-conveyor"}


def pack(K, W, H, limit=60, ban=(), below=None, workers=4, large=True, first=False, avoid=()):
    m = cp_model.CpModel()
    cells = [(x, y) for y in range(H) for x in range(W)]
    b = {(c, k): m.NewBoolVar(f"{k}{c}") for c in cells for k in KINDS if k not in avoid}
    for c in cells:
        for k in avoid: b[c, k] = 0
        m.AddExactlyOne(b[c, k] for k in KINDS if k not in avoid)
    inside = lambda c: 0 <= c[0] < W and 0 <= c[1] < H
    to = lambda c, d: (c[0] + D[d][0], c[1] + D[d][1])
    m.Add(sum(b[c, "P"] for c in cells) == K)
    # tries and flows out of a tile
    st = {(c, d): m.NewBoolVar("") for c in cells for d in range(4)}
    pt = {(c, d): m.NewBoolVar("") for c in cells for d in range(4)}
    fs = {(c, d): m.NewIntVar(0, K, "") for c in cells for d in range(4)}
    fp = {(c, d): m.NewIntVar(0, K, "") for c in cells for d in range(4)}
    # of those flows, what has just come through one or two sorters or gates: a third in a row refuses it
    h = {(c, d, i, n): m.NewIntVar(0, K, "") for c in cells for d in range(4) for i in "sp" for n in (1, 2)}
    INST = ("S0", "SC", "SS", "G")
    out, inl, fin = {}, {}, {}
    for c in cells:
        for d in range(4):
            m.Add(fs[c, d] <= K * st[c, d]); m.Add(fp[c, d] <= K * pt[c, d])
            if not inside(to(c, d)):
                o = out[c, d] = m.NewBoolVar(""); i = inl[c, d] = m.NewBoolVar(""); fin[c, d] = m.NewIntVar(0, K, "")
                m.AddAtMostOne(o, i)
                m.Add(st[c, d] == 0).OnlyEnforceIf(o); m.Add(fs[c, d] == 0)
                m.Add(fp[c, d] <= K * o); m.Add(o <= fp[c, d])
                m.Add(fin[c, d] <= K * i)
                for k in ("P", "N", "L", "E", "U"): 
                    m.Add(o + b[c, k] <= 1) if k == "U" else m.Add(o + i + b[c, k] <= 1)
                m.Add(i + b[c, "U"] + b[c, "V"] <= 1)
                for e in range(4):
                    for t in "CT":
                        if e != d: m.Add(o + b[c, f"{t}{e}"] <= 1)
                        else: m.Add(i + b[c, f"{t}{e}"] <= 1)
    m.AddExactlyOne(inl.values())
    m.Add(sum(fin.values()) == K)
    # arrivals: item heading d into c
    def came(c, d, tr, fl, scrap):
        p = to(c, (d + 2) % 4)
        if inside(p): return tr[p, d], fl[p, d]
        side = (c, (d + 2) % 4)
        return (inl[side], fin[side]) if scrap else (0, 0)
    for c in cells:
        conv = {e: [b[c, f"C{e}"], b[c, f"T{e}"]] for e in range(4)}
        anyc = sum(sum(v) for v in conv.values())
        for tr, fl, scrap in ((st, fs, True), (pt, fp, False)):
            A = [came(c, d, tr, fl, scrap) for d in range(4)]
            it = "s" if scrap else "p"
            inst = m.NewBoolVar(""); m.Add(inst == sum(b[c, k] for k in INST))
            def hop(d, n):
                p = to(c, (d + 2) % 4)
                return h[p, d, it, n] if inside(p) else 0
            m.Add(sum(hop(d, 2) for d in range(4)) == 0).OnlyEnforceIf(inst)
            m.Add(sum(h[c, d, it, 2] for d in range(4)) == sum(hop(d, 1) for d in range(4))).OnlyEnforceIf(inst)
            for d in range(4):
                m.Add(h[c, d, it, 1] + h[c, d, it, 2] == fl[c, d]).OnlyEnforceIf(inst)
                m.Add(h[c, d, it, 1] + h[c, d, it, 2] == 0).OnlyEnforceIf(inst.Not())
            infl = sum(a[1] for a in A); outfl = sum(fl[c, d] for d in range(4))
            straight = "SC" if scrap else "SS"
            turns = ["S0", "SS" if scrap else "SC"]
            for d in range(4):
                a, f = A[d]
                l, r, back = (d + 1) % 4, (d + 3) % 4, (d + 2) % 4
                # who takes it: a flow needs somebody who does
                taker = [b[c, k] for k in ("S0", "SC", "SS", "G")] + [v for e in range(4) if e != back for v in conv[e]] + ([b[c, "P"]] if scrap else [])
                if scrap and not inside(to(c, back)): taker.append(b[c, "F"])
                m.Add(f <= K * sum(taker))
                m.Add(tr[c, d] >= a + b[c, straight] - 1)
                for k in turns:
                    for e in (l, r): m.Add(tr[c, e] >= a + b[c, k] - 1)
                for e in (d, l, r): m.Add(tr[c, e] >= a + b[c, "G"] - 1)
                for e in range(4):
                    if e != back:
                        for v in conv[e]: m.Add(tr[c, e] >= a + v - 1)
                m.Add(fl[c, d] == f).OnlyEnforceIf(b[c, straight])
                if scrap and not inside(to(c, back)):
                    for e in (d, l, r): m.Add(tr[c, e] >= a + b[c, "F"] - 1)
            for k in turns:
                m.Add(A[0][1] + A[2][1] == fl[c, 1] + fl[c, 3]).OnlyEnforceIf(b[c, k])
                m.Add(A[1][1] + A[3][1] == fl[c, 0] + fl[c, 2]).OnlyEnforceIf(b[c, k])
            m.Add(infl == outfl).OnlyEnforceIf(b[c, "G"])
            for d in range(4): m.Add(fl[c, d] <= sum(A[e][1] for e in range(4) if e != (d + 2) % 4)).OnlyEnforceIf(b[c, "G"])
            for e in range(4):
                for v in conv[e]: 
                    m.Add(infl == outfl).OnlyEnforceIf(v)
                    for d in range(4):
                        if d != e: m.Add(fl[c, d] == 0).OnlyEnforceIf(v)
            for k in ("N", "L", "E"): m.Add(outfl == 0).OnlyEnforceIf(b[c, k])
        # makers
        A = [came(c, d, st, fs, True) for d in range(4)]
        near = [to(c, d) for d in range(4) if inside(to(c, d))]
        for d in range(4):
            m.AddImplication(b[c, "P"], pt[c, d]) ; m.AddImplication(b[c, "V"], pt[c, d]); m.AddImplication(b[c, "U"], st[c, d])
        # what a scrap unloader draws from machine q beside it, and a sand unloader
        m.Add(sum(fs[c, d] for d in range(4)) == 0).OnlyEnforceIf(b[c, "V"])
        m.Add(sum(fp[c, d] for d in range(4)) == 0).OnlyEnforceIf(b[c, "U"])
        m.Add(sum(fp[c, d] for d in range(4)) == 0).OnlyEnforceIf(b[c, "F"])
        m.Add(sum(a[1] for a in A) == sum(fs[c, d] for d in range(4))).OnlyEnforceIf(b[c, "F"])
        for t, cap in (("C", 2), ("T", 7)):
            for e in range(4):
                m.Add(fs[c, e] <= cap).OnlyEnforceIf(b[c, f"{t}{e}"]); m.Add(fp[c, e] <= cap).OnlyEnforceIf(b[c, f"{t}{e}"])
                # one item only, and it goes somewhere that takes it
                m.Add(st[c, e] + pt[c, e] <= 1).OnlyEnforceIf(b[c, f"{t}{e}"])
                q = to(c, e)
                if inside(q):
                    for k in ("U", "V", "N", "L", "E", "F", f"C{(e+2)%4}", f"T{(e+2)%4}"): m.Add(b[c, f"{t}{e}"] + b[q, k] <= 1)
                    m.Add(b[c, f"{t}{e}"] + b[q, "P"] + pt[c, e] <= 2)
        for d in range(4):
            if (c, d) in inl:
                m.Add(fin[c, d] <= 7).OnlyEnforceIf(b[c, "F"].Not())
                for e in range(4): m.Add(fin[c, d] <= 2).OnlyEnforceIf(b[c, f"C{e}"])
        # a phase end is only used as the inlet
        m.Add(sum(inl[c, d] for d in range(4) if (c, d) in inl) >= b[c, "F"])
    # draws: machine -> unloader
    draw = {}
    for c in cells:
        for d in range(4):
            q = to(c, d)
            if inside(q):
                for t in "UV":
                    v = draw[c, d, t] = m.NewIntVar(0, K, "")
                    m.Add(v <= K * b[c, "P"]); m.Add(v <= K * b[q, t])
    for c in cells:
        din = lambda t: sum(draw[to(c, d), (d + 2) % 4, t] for d in range(4) if inside(to(c, d)))
        dout = lambda t: sum(draw[c, d, t] for d in range(4) if inside(to(c, d)))
        S = sum(fs[c, d] for d in range(4)); Q = sum(fp[c, d] for d in range(4))
        m.Add(S == din("U")).OnlyEnforceIf(b[c, "U"]); m.Add(S <= 7).OnlyEnforceIf(b[c, "U"])
        m.Add(Q == din("V")).OnlyEnforceIf(b[c, "V"]); m.Add(Q <= 7).OnlyEnforceIf(b[c, "V"])
        A = sum(came(c, d, st, fs, True)[1] for d in range(4))
        m.Add(A == 1 + dout("U")).OnlyEnforceIf(b[c, "P"]); m.Add(S == 0).OnlyEnforceIf(b[c, "P"])
        m.Add(Q + dout("V") == 1).OnlyEnforceIf(b[c, "P"])
    # power: small nodes and large ones, each machine touches one or has a laser
    N = [b[c, "N"] for c in cells]
    big = {c: m.NewBoolVar("") for c in cells if large and inside((c[0] + 1, c[1] + 1))}
    for c in cells: m.Add(b[c, "L"] == sum(big[q] for q in big if 0 <= c[0] - q[0] <= 1 and 0 <= c[1] - q[1] <= 1))
    m.Add(sum(N) + 2 * sum(big.values()) <= 2); m.Add(sum(N) + sum(big.values()) >= 1)
    two = m.NewBoolVar(""); m.Add(sum(N) == 2).OnlyEnforceIf(two); m.Add(sum(N) <= 1).OnlyEnforceIf(two.Not())
    def reach(q, s, c, rng):
        far = lambda a, s, u: max(2 * u - (2 * a + s), 2 * a + s - 2 * (u + 1), 0)
        return far(q[0], s, c[0]) ** 2 + far(q[1], s, c[1]) ** 2 < 4 * rng * rng
    by = {c: [] for c in cells}
    laser = {}
    for q in cells:
        ls = []
        for c in cells:
            if c == q: continue
            if abs(c[0] - q[0]) + abs(c[1] - q[1]) == 1: by[c].append(b[q, "N"])
            elif reach(q, 1, c, 6):
                v = laser[q, c] = m.NewBoolVar(""); m.AddImplication(v, b[q, "N"]); by[c].append(v); ls.append(v)
        m.Add(sum(ls) + two <= 9)
    for q in big:
        ls = []
        for c in cells:
            dx, dy = max(q[0] - c[0], c[0] - q[0] - 1, 0), max(q[1] - c[1], c[1] - q[1] - 1, 0)
            if dx + dy == 0: continue
            if dx + dy == 1: by[c].append(big[q])
            elif reach(q, 2, c, 15):
                v = laser["big", q, c] = m.NewBoolVar(""); m.AddImplication(v, big[q]); by[c].append(v); ls.append(v)
        m.Add(sum(ls) <= 14)
    for c in cells: m.Add(sum(by[c]) >= 1).OnlyEnforceIf(b[c, "P"])
    for i, q in enumerate(cells):
        for r in cells[i + 1:]:
            if not reach(q, 1, r, 6): m.Add(b[q, "N"] + b[r, "N"] <= 1)
    for g in ban: m.Add(sum(b[tuple(c), k] for c, k in g) <= len(g) - 1)
    cost = sum(COST[k] * b[c, k] for c in cells for k in KINDS if k not in avoid) + 18 * sum(big.values())
    if below: m.Add(cost < below)
    if not first: m.Minimize(cost)
    s = cp_model.CpSolver(); s.parameters.max_time_in_seconds = limit; s.parameters.num_workers = workers
    r = s.Solve(m)
    if r not in (cp_model.OPTIMAL, cp_model.FEASIBLE): return s.StatusName(r), None, None
    kind = {c: next(k for k in KINDS if k not in avoid and s.Value(b[c, k])) for c in cells}
    tiles = []
    for c in cells:
        k = kind[c]
        if k in "EL": continue
        t = {"block": BLOCK.get(k) or ("conveyor" if k[0] == "C" else "titanium-conveyor"), "x": c[0], "y": c[1], "rot": int(k[1]) if k[0] in "CT" else 0}
        if k in ("U", "SC"): t["item"] = "scrap"
        if k in ("V", "SS"): t["item"] = "sand"
        if k == "F": t["to"] = None
        if k == "N":
            t["links"] = [list(q) for q in cells if (c, q) in laser and s.Value(laser[c, q]) and kind[q] == "P"]
        tiles.append(t)
    ns = [t for t in tiles if t["block"] == "power-node"]
    if len(ns) == 2 and abs(ns[0]["x"] - ns[1]["x"]) + abs(ns[0]["y"] - ns[1]["y"]) > 1: ns[0]["links"].append([ns[1]["x"], ns[1]["y"]])
    for q in big:
        if s.Value(big[q]): tiles.append({"block": "power-node-large", "x": q[0], "y": q[1], "rot": 0, "links": [list(c) for c in cells if ("big", q, c) in laser and s.Value(laser["big", q, c]) and kind[c] == "P"]}); ns = tiles[-1:]
    # each machine once
    seen = set()
    for t in ns:
        s2 = 2 if t["block"] == "power-node-large" else 1
        t["links"] = [l for l in t["links"] if tuple(l) not in seen and not seen.add(tuple(l))]
    (ic, idr), = [k for k, v in inl.items() if s.Value(v)]
    fix = {"name": f"k{K}-{W}x{H}", "tiles": tiles, "inlets": [{"item": "scrap", "x": ic[0], "y": ic[1], "from": SIDE[idr], "rate": 1.5 * K}],
           "outlets": [{"x": c[0], "y": c[1], "side": SIDE[d]} for (c, d), v in out.items() if s.Value(v)], "nodes": [[ns[0]["x"], ns[0]["y"]]], "want": 1.5 * K}
    return s.StatusName(r), fix, [(c, k) for c, k in kind.items() if k not in "ENL"]


def images(g, W, H):
    """The packing g turned over, and moved about in the box."""
    turn = [0, 3, 2, 1], [2, 1, 0, 3], [0, 1, 2, 3], [2, 3, 0, 1]  # upside down, left-right, as it is, both
    seen = set()
    for i, t in enumerate(turn):
        v = [((W - 1 - x if i in (1, 3) else x, H - 1 - y if i in (0, 3) else y), k[0] + str(t[int(k[1])]) if k[0] in "CT" else k) for (x, y), k in g]
        for dx in range(-W, W):
            for dy in range(-H, H):
                u = tuple(sorted(((x + dx, y + dy), k) for (x, y), k in v))
                if u not in seen and all(0 <= x < W and 0 <= y < H for (x, y), _ in u): seen.add(u)
    return [list(u) for u in seen]


def cost_of(fix):
    names = {"conveyor": 1, "titanium-conveyor": 3, "power-node": 8, "power-node-large": 18, "pulverizer": 55, "unloader": 55, "sorter": 4, "underflow-gate": 6, "overflow-gate": 6, "phase-conveyor": 32}
    return sum(names[t["block"]] for t in fix["tiles"])


def dump(fix):
    rows = ",\n    ".join(json.dumps(t, separators=(",", ":")) for t in fix["tiles"])
    j = lambda v: json.dumps(v)
    return f'{{\n  "name": {j(fix["name"])},\n  "tiles": [\n    {rows}\n  ],\n  "inlets": {j(fix["inlets"])},\n  "outlets": {j(fix["outlets"])},\n  "nodes": {j(fix["nodes"])},\n  "want": {fix["want"]:g}\n}}\n'


def draw(fix):
    g = {}
    for t in fix["tiles"]:
        n = t["block"]; c = {"pulverizer": "P", "power-node": "n", "power-node-large": "N", "sorter": {None: "+", "scrap": "x", "sand": "s"}[t.get("item")], "underflow-gate": "g", "overflow-gate": "o", "phase-conveyor": "F", "unloader": {"scrap": "U", "sand": "V"}.get(t.get("item"))}.get(n) or ">^<v"[t["rot"]]
        for dx in range(2 if n == "power-node-large" else 1):
            for dy in range(2 if n == "power-node-large" else 1): g[t["x"] + dx, t["y"] + dy] = c
    X = max(a for a, _ in g) + 1; Y = max(a for _, a in g) + 1
    return "\n".join("".join(g.get((x, y), ".") for x in range(X)) for y in reversed(range(Y)))


if __name__ == "__main__":
    K, W, H = map(int, sys.argv[1:4])
    st, fix, _ = pack(K, W, H, float(os.environ.get("LIMIT", 60)))
    print(st, K, W, H, fix and cost_of(fix))
    if fix:
        print(draw(fix)); print(fix["inlets"], fix["outlets"])
        if len(sys.argv) > 4: open(sys.argv[4], "w").write(dump(fix))
