"""Writes model/LastClean.bend: the definitions of LastCarry, LastStep, LastHop, LastFire, LastWalk, LastStride, LastStand, LastStrip and
LastWorks (claude/bend2-columns 9c906525) that lead to a walk of coal or sand on the strip, with one thing more in each step: an item
gets into a smelter only at a side that isn't barred.  python3 derive.py"""
import re, sys, glob, os
M = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../model/")
FA = [("+fa: E.Facts(v)", "+fa: E.Facts(v), +w0: Nat, +h0: Nat, +gr: O.Grounds(v, w0, h0)")]
ASK = "R.asks(E.view(v), j, E.kind(v, t, k), K.Give{i, E.dir(v, t, d), n, G.tn(G.turn_of(E.frame(v)), o)}, R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), j, E.are_of(v, fa, k, t, s, p, h), mj), g)"
# What is changed in the text of a definition (with the names of its own file).
EDIT = {
    "Srv": [("V.Walk(", "L.Way(")],
    "longer": [("n: V.Next(i, f, vs, a, b),", "n: V.Next(i, f, vs, a, b), l: L.Clean(i, f, vs, a, b),"), ("(n, w)", "((n, l), w)")],
    "hop": [("}, h, s)", "}, h, Unit{}, s)")],
    "drop": [("h: V.Drop(f, vs, i, j, d, n, q))", "h: V.Drop(f, vs, i, j, d, n, q), l: L.Open(i, f, vs, K.Oven{q}, K.At{j, d, n}))"), ("}, h, s)", "}, h, l, s)")],
    "into": FA + [("+g: M.Yes(K.ask(", "+it: M.Item, +cl: M.Yes(C.gives(t, E.site(v), k, d, o, it) || B.stack_block(B.block_of(t))), +g: M.Yes(K.ask("),
        ("  R.and_on(", "  +y1 = {y : {K.side(E.foot(v), j, G.tn(G.turn_of(E.frame(v)), o)) == K.Fire{q} : K.Side}}\n  R.and_on("),
        ("rw, (G.tn(G.turn_of(E.frame(v)), o), (y, " + ASK + ")))", "rw, (G.tn(G.turn_of(E.frame(v)), o), (y1, " + ASK + ")), (G.tn(G.turn_of(E.frame(v)), o), (y1, (" + ASK + ", O.opened(v, w0, h0, O.the_ground(v, w0, h0, gr), O.the_places(v, w0, h0, gr), k, t, s, p, h, d, o, it, cl, j, mj)))))")],
    "into_side": FA + [("into(v, fa, ", "into(v, fa, w0, h0, gr, "), ("rw, o, po, ", "rw, o, po, it, C.or_l(gg, B.stack_block(B.block_of(t)), M.left(gg, tt, y)), ")],
    "into_stack": FA + [("into(v, fa, ", "into(v, fa, w0, h0, gr, "), ("rw, B.rot_of(t), po, ", "rw, B.rot_of(t), po, M.Coal{}, C.or_r(C.gives(t, E.site(v), k, d, B.rot_of(t), M.Coal{}), B.stack_block(B.block_of(t)), sb), ")],
    "hop_into": FA + [("into_side(v, fa, ", "into_side(v, fa, w0, h0, gr, "), ("into_stack(v, fa, ", "into_stack(v, fa, w0, h0, gr, ")],
    "any_into": FA + [("F.hop_into(v, fa, ", "F.hop_into(v, fa, w0, h0, gr, ")],
    "stride": FA + [("any_into(i, v, fa, ", "any_into(i, v, fa, w0, h0, gr, ")],
    "taken": [("Inr{h}, s)", "Inr{h}, Unit{}, s)")],
    "drawn": [("}, h, s)", "}, h, Unit{}, s)"), ("Inl{h}, s)", "Inl{h}, Unit{}, s)")],
    "push_on": [("pk)))), c))", "pk)))), Unit{}, c))")],
    "raw_step": [("stride(v, g_facts(v, w, h, g), ", "stride(v, g_facts(v, w, h, g), w, h, g, ")] ,
    "sil_step": [("stride(v, g_facts(v, w, h, g), ", "stride(v, g_facts(v, w, h, g), w, h, g, ")],
    "sil_given": [("1n+N.high(t), g,", "1n+N.high(t), (g, O.places(t)),")],
    "works": [("V.Works(N.foot(t), E.view(as_env(t, tiles, ins, outs)))", "(@+i:K.Item -> @+no:Nat -> M.Yes(Nat.is_lt(no, 4n)) -> L.Fed(i, N.foot(t), E.view(as_env(t, tiles, ins, outs)), no))")],
    "raw_given": [("1n+N.high(t), g, i,", "1n+N.high(t), (g, O.places(t)), i,")],
}
def load(f):
    s = open(M + f + ".bend").read(); imp = dict((b, a) for a, b in re.findall(r"^import \./(\w+)\.bend as (\w+)", s, re.M))
    parts = re.split(r"(?m)^(?=(?:def|law|type) )", s); ds = {}
    for p in parts[1:]:
        n = re.match(r"(?:def|law|type) (\w+)", p)[1]; p = re.sub(r"\n#[^\n]*(?=\n|$)", "\n", p).rstrip() + "\n"; ds.setdefault(n, []).append(p)
    return imp, ds
if __name__ == "__main__":
    files = {}
    todo = ["LastWorks"]
    while todo:
        f = todo.pop()
        if f in files: continue
        files[f] = load(f); todo += [g for g in files[f][0].values() if g.startswith("Last") and g not in ("LastBoard", "LastCheck")]
    def refs(f, n):
        imp, ds = files[f]; t = "\n".join(ds[n]); t = re.sub(r"#[^\n]*", "", t); r = set()
        for a, b in re.findall(r"(?<![\w.])([A-Z]\w*)\.(\w+)", t):
            if a in imp and imp[a] in files and b in files[imp[a]][1]: r.add((imp[a], b))
        for b in re.findall(r"(?<![\w.])(\w+)", t):
            if b in ds and b != n: r.add((f, b))
        return r
    R = {(f, n): refs(f, n) for f in files for n in files[f][1]}
    bad = {("LastCarry", "Srv")}
    while True:
        new = {k for k, r in R.items() if k not in bad and r & bad}
        if not new: break
        bad |= new
    by = {}
    for f, n in bad: by.setdefault(f, []).append(n)
    print({f: (len(v), len(files[f][1]), sum(len("".join(files[f][1][n])) for n in v)) for f, v in by.items()})
    need = set(); todo = [("LastWorks", x) for x in ("works",)]
    while todo:
        k = todo.pop()
        if k in need: continue
        need.add(k); todo += [r for r in R[k] if r in bad]

    order = {f: i for i, f in enumerate(["LastCarry", "LastStand", "LastStep", "LastHop", "LastFire", "LastWalk", "LastStride", "LastStrip", "LastWorks"])}
    names = [n for _, n in need]; assert len(names) == len(set(names)), "two of one name"
    alias = {}; used = {}
    def al(g):
        if g not in alias:
            a = {"LastCheck": "V", "LastBoard": "K", "LastPlace": "G", "Machine": "M", "Blocks": "B", "Chain": "C", "Game": "Game"}.get(g) or "X" + str(len(alias))
            alias[g] = a
        return alias[g]
    out = []
    for f in sorted(order, key=order.get):
        imp, ds = files[f]; old = [n for n in ds if (f, n) in need]
        for n in old:
            t = "\n".join(ds[n])
            for a, b in EDIT.get(n, []):
                assert a in t, (n, a); t = t.replace(a, b)
            t = re.sub(r"V\.Served\((N\.foot\(t\), E\.view\(as_env\(t, tiles, ins, outs\)\)), i, no\)", r"L.Fed(i, \1, no)", t)
            if f in ("LastStrip", "LastWorks"):
                t = re.sub(r"(Q\.)?Ground\(v, w, h\)", "O.Grounds(v, w, h)", t)
                t = re.sub(r"((?:Q\.)?g_\w+)\(v, w, h, g\)", r"\1(v, w, h, O.the_ground(v, w, h, g))", t)
            def out_of(m):
                a, b = m[1], m[2]
                if a not in imp: return m[0]
                g = imp[a]
                if (g, b) in need: return b
                return al(g) + "." + b
            t = re.sub(r"(?<![\w.])([A-Z]\w*)\.(\w+)", out_of, t)
            own = set(ds) - {x for x in ds if (f, x) in need}
            t = re.sub(r"(?<![\w.])(\w+)(?=\()", lambda m: al(f) + "." + m[1] if m[1] in own else m[1], t)
            for ty in [x for x in ds if ds[x][0].startswith("type")]:
                for w in [ty] + re.findall(r"(?m)^  (\w+)\{", ds[ty][0]): t = re.sub(r"(?<![\w.])" + w + r"(?![\w(:])", al(f) + "." + w, t)
            out.append((f, t))
    h = "import Base\n" + "".join(f"import ./{g}.bend as {a}\n" for g, a in sorted(alias.items()) + [("LastOpened", "O"), ("LastSort", "L")]) + "\n# Printed by explore/rest/clean/derive.py from the files of claude/bend2-columns 9c906525: how coal and sand walk on the strip, with one\n# thing more than there. In the step into a smelter, an end hands nothing to the side its link comes from (LastSort.bar).\n"
    last = None
    for f, t in out:
        if f != last: h += f"\n# ---- From {f}.bend ----\n"; last = f
        h += "\n" + t
    open(M + "LastClean.bend", "w").write(h); print(len(out), "definitions,", len(h), "bytes", alias)
