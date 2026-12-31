"""Turns the output of `sort A|B|C FILE` into model/LastSort<A|B|C>*.bend.  python3 emit.py A FILE [parts]
The kernel checks a tree of at most SIZE leaves in one go; a larger one is a cut over two with their own laws. The files split the tree at its top."""
import sys, re, os
name, src = sys.argv[1], sys.argv[2]
parts = int(sys.argv[3]) if len(sys.argv) > 3 else 1
t = open(src).read()
def between(a, b): i = t.index(a) + len(a); return t[i:t.index(b, i)].strip()
foot, reach, full, tree = between("FOOT\n", "\nREACH"), between("REACH\n", "\nFULL"), between("FULL\n", "\nTREE"), between("TREE\n", "\n")
boxes = [b.strip() for b in t.split("BOX\n")[1:]]
SIZE = 40
def parse(s, i=0):
    """a tree as (text) or (kind, j, x, q, a, b)"""
    if s.startswith(("S.Cut{", "S.Gap{"), i):
        k = s[i + 2:i + 5]; i += 6; f = []; b = i; d = 0
        want = 2 if k == "Cut" else 3
        while len(f) < want:
            c = s[i]
            if c == "{": d += 1
            if c == "}": d -= 1
            if c == "," and d == 0: f.append(s[b:i].strip()); b = i + 1
            i += 1
        a, i = parse(s, i + 1); assert s[i:i + 2] == ", "; c, i = parse(s, i + 2); assert s[i] == "}"
        return (k, f, a, c), i + 1
    b = i; d = 0
    while True:
        if s[i] in "{[": d += 1
        if s[i] in "}]":
            d -= 1
            if d == 0: return s[b:i + 1], i + 1
        i += 1
def size(t): return 1 if isinstance(t, str) else size(t[2]) + size(t[3])
def text(t): return t if isinstance(t, str) else f"S.{t[0]}{{{', '.join(t[1])}, {text(t[2])}, {text(t[3])}}}"
def split(s):
    """the parts of a text list"""
    s = s.strip(); assert s[0] == "[" and s[-1] == "]"; r = []; b = 1; n = 0
    for i, c in enumerate(s):
        if c in "{[": n += 1
        if c in "}]": n -= 1
        if (c == "," and n == 1) or (n == 0): r.append(s[b:i].strip()); b = i + 1
    return [x for x in r if x]
def masks(s):
    r = []
    for m in split(s):
        x = split("[" + m[7:-1] + "]"); r.append([split(y) for y in x])
    return r
def show(ms): return "[" + ",\n    ".join("B.Mask{" + ", ".join("[" + ", ".join(x) + "]" for x in m) + "}" for m in ms) + "]"
ITEMS = ["B.Coal{}", "B.Sand{}", "B.Sil{}"]
def ask(q, k):
    """LastBoard.ask on texts, for the questions a tree cuts by"""
    qn, qa = re.match(r"B\.(\w+)\{(.*)\}$", q).groups(); kn, ka = re.match(r"B\.(\w+)\{(.*)\}$", k).groups()
    one = {"Dead": "Inert", "Hubs": "Hub", "Crosses": "Cross", "Overs": "Gate", "Ends": "End", "Trays": "Tray", "Links": "Link", "Sorts": "Sort", "Unls": "Unl"}
    if qn in one: return kn == one[qn]
    many = {"Gates": ("Gate", "Sort"), "Spans": ("Link", "End"), "Belts": ("Belt", "Arm"), "Tracks": ("Tray", "Belt", "Arm")}
    if qn in many: return kn in many[qn]
    if qn == "Frees": return kn == "Unl" and "False" not in ka
    if qn == "Points": return kn in ("Belt", "Arm") and ka == qa
    if qn == "Aims": return kn == "Link" and ka.split(", ")[1] == qa
    if qn == "Armed": return kn == "Arm" and ka == qa
    if qn == "To": return kn == "Link" and ka.split(",")[0] == qa
    if qn in ("Lets", "Passes"): return kn == ("Unl" if qn == "Lets" else "Sort") and "True" in ka.split(",")[ITEMS.index(qa)]
    raise Exception(q)
def ask_port(q, p):
    if q == "B.Ins{}": return p.startswith("B.In{")
    return p == {"B.Shuts{}": "B.Shut{}", "B.Outs{}": "B.Way{}"}.get(q, q.replace("B.Of{", "B.In{"))
def cut(ms, k, f, yes):
    ms = [list(m) for m in ms]; j = int(f[0][:-1])
    if k == "Cut": ms[j][0] = [x for x in ms[j][0] if ask(f[1], x) == yes]
    else:
        x = 1 + ["Game.East{}", "Game.North{}", "Game.West{}", "Game.South{}"].index(f[1]); ms[j][x] = [p for p in ms[j][x] if ask_port(f[2], p) == yes]
    return ms
def laws(n, t, foot, rs, ms, bs, v):
    """defs for the tree t, their laws, its short text and the text of its proof; ms: the name of its masks, v: what they are"""
    if size(t) <= SIZE: return d(n, "S.Tree", text(t)) + f"\ndef {n}_ok() -> M.Yes(S.check({n}(), {foot}, {rs}, {ms}, {bs})):\n  {{==}}\n", n + "()", n + "_ok()"
    k, f, a, b = t; fn = k.lower(); o = ""; c = []; ps = []
    for z, u, yes in (("x", a, True), ("y", b, False)):
        w = cut(v, k, f, yes); o1, c1, p1 = laws(n + z, u, foot, rs, f"{n}{z}m()", bs, w); c.append(c1); ps.append(p1)
        o += d(f"{n}{z}m", "+List<B.Mask>", show(w)) + f"\ndef {n}{z}e() -> {{{n}{z}m() == B.{fn}({ms}, {', '.join(f)}, {yes}{{}}) : +List<B.Mask>}}:\n  {{==}}\n" + o1
    x = f"S.{k}{{{', '.join(f)}, {c[0]}, {c[1]}}}"
    o += f"\ndef {n}_ok() -> M.Yes(S.check({x}, {foot}, {rs}, {ms}, {bs})):\n  S.{fn}_ok({', '.join(f)}, {c[0]}, {c[1]}, {foot}, {rs}, {ms}, {bs}, {n}xm(), {n}ym(), {n}xe(), {n}ye(), {ps[0]}, {ps[1]})\n"
    return o, x, n + "_ok()"
def d(n, ty, v): return f"\ndef {n}() -> {ty}:\n  {v}\n"
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../model/LastSort" + name)
head = "import Base\nimport ./Game.bend as Game\nimport ./LastBoard.bend as B\nimport ./LastCheck.bend as C\nimport ./LastSort.bend as S\nimport ./Machine.bend as M\n"
note = "# Printed by explore/rest/sort (emit.py); the kernel checks it.\n"
MS, BS = "+List<B.Mask>", "+List<+List<B.Mask>>"
base = head + f"\n# Drawing {name} of four smelters: its sides, which smelters a node on each tile reaches, all kinds and ports, and the\n# boxes the tree leaves.\n" + note
base += d("foot", "+List<B.Sides>", foot) + d("near", "+List<+List<Nat>>", reach) + d("full", MS, full)
base += "".join(d(f"box{i}", MS, b) for i, b in enumerate(boxes)) + d("boxes", BS, "[" + ", ".join(f"box{i}()" for i in range(len(boxes))) + "]" if boxes else "Nil{}")
top = parse(tree)[0]
# cut the top of the tree into parts of about the same size
cuts = [("t", top, None)]
while len(cuts) < parts:
    i = max(range(len(cuts)), key=lambda i: size(cuts[i][1])); n, u, _ = cuts[i]
    if isinstance(u, str): break
    cuts[i:i + 1] = [(n + "x", u[2], None), (n + "y", u[3], None)]
F, R, BX = ("T.foot()", "T.near()", "T.boxes()") if parts > 1 else ("foot()", "near()", "boxes()")
def close(n, v): return f"\nlaw sorted:\n  for +vs: +List<C.View>\n  for +fit: C.Fits(vs, {'T.' if parts > 1 else ''}full())\n  for all: S.Sound({F}, {R}, vs)\n  C.Boxed(vs, {BX})\n\ndef sorted(vs, fit, all):\n  S.sort_sound({v}, {F}, {R}, {'T.' if parts > 1 else ''}full(), {BX}, vs, fit, t_ok(), all)\n"
leafs = {n: i for i, (n, _, _) in enumerate(cuts)}
if parts == 1:
    o, x, p = laws("t", top, F, R, "full()", BX, masks(full))
    open(out + ".bend", "w").write(base + "\n# ---- The tree ----\n" + o + close("t", x))
else:
    open(out + ".bend", "w").write(base)
    imp = f"import ./LastSort{name}.bend as T\n"; o = ""
    def go(n, u, ms, v):
        """as laws, but the parts lie in files of their own"""
        global o
        if n in leafs:
            i = leafs[n]; q, x, p = laws(n, u, F, R, ms if n == "t" else n + "m()", BX, v)
            open(f"{out}{i}.bend", "w").write(head + imp + f"\n# Drawing {name}, part {i} of its tree.\n" + note + d(n + "m", MS, show(v)) + q + d(n + "a", "S.Tree", x) + f"\ndef {n}a_is() -> {{{x} == {n}a() : S.Tree}}:\n  {{==}}\n\ndef {n}a_ok() -> M.Yes(S.check({n}a(), {F}, {R}, {n}m(), {BX})):\n  %{n}a_is() : M.Yes(S.check(_, {F}, {R}, {n}m(), {BX}))\n  {p}\n")
            return f"P{i}.{n}a()", f"P{i}.{n}a_ok()", f"P{i}.{n}m()"
        k, f, a, b = u; fn = k.lower(); r = []
        for z, w, yes in (("x", a, True), ("y", b, False)):
            m = cut(v, k, f, yes); c = go(n + z, w, None, m)
            if n + z not in leafs: o += d(n + z + "m", MS, show(m)); 
            r.append((c, z, yes))
        mine = ms or n + "m()"
        for c, z, yes in r: o += f"\ndef {n}{z}e() -> {{{c[2]} == B.{fn}({mine}, {', '.join(f)}, {yes}{{}}) : +List<B.Mask>}}:\n  {{==}}\n" if ms else ""
        later.append((n, k, f, r, mine, ms is not None))
        x = f"S.{k}{{{', '.join(f)}, {r[0][0][0]}, {r[1][0][0]}}}"
        return x, n + "_ok()", n + "m()"
    later = []
    x, p, _ = go("t", top, "T.full()", masks(full))
    for n, k, f, r, mine, first in later:
        fn = k.lower()
        if not first:
            for c, z, yes in r: o += f"\ndef {n}{z}e() -> {{{c[2]} == B.{fn}({mine}, {', '.join(f)}, {yes}{{}}) : +List<B.Mask>}}:\n  {{==}}\n"
        (c0, _, _), (c1, _, _) = r
        o += f"\ndef {n}_ok() -> M.Yes(S.check(S.{k}{{{', '.join(f)}, {c0[0]}, {c1[0]}}}, {F}, {R}, {mine}, {BX})):\n  S.{fn}_ok({', '.join(f)}, {c0[0]}, {c1[0]}, {F}, {R}, {mine}, {BX}, {c0[2]}, {c1[2]}, {n}xe(), {n}ye(), {c0[1]}, {c1[1]})\n"
    open(out + "All.bend", "w").write(head + imp + "".join(f"import ./LastSort{name}{i}.bend as P{i}\n" for i in range(len(cuts))) + f"\n# Drawing {name}: the whole tree, and what it says of a view.\n" + note + o + close("t", x))
print(name, size(top), "leaves,", len(boxes), "boxes,", len(cuts), "parts of", [size(u) for _, u, _ in cuts])
