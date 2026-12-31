"""Turns the output of `ends A|B|C FILE` into model/LastTrees<A|B|C>*.bend.  python3 emit.py A FILE [rows per file]"""
import sys, re, os
name, src = sys.argv[1], sys.argv[2]
per = int(sys.argv[3]) if len(sys.argv) > 3 else 1
t = open(src).read()
lamps = t[t.index("LAMPS\n") + 6:t.index("\nFOOT\n")]
foot = t[t.index("FOOT\n") + 5:t.index("\nFULL\n")]
full = t[t.index("\nFULL\n") + 6:t.index("\nSTAGE 0")]
stages = re.split(r"^STAGE \d+ \d+\n", t[t.index("STAGE 0"):t.index("START\n")], flags=re.M)[1:]
one = [(s.split("\n", 1)[0], [b.strip() for b in s.split("BOX\n")[1:]]) for s in stages]
trees = [x.split("\n")[0] for x in t[t.index("START\n"):].split("TREE\n")[1:]]
if len(one) == 1:
    one.append(("B.Rest{0n}", [full]))
(t1, A), (t2, Bs) = one
assert len(trees) == len(A) * len(Bs)
out = os.path.join(os.path.dirname(__file__), "../../model/LastTrees" + name)
head = "import Base\nimport ./Game.bend as Game\nimport ./LastBoard.bend as B\nimport ./LastCheck.bend as C\nimport ./Machine.bend as M\n"
note = "# Printed by explore/columns/emit.py; the kernel checks it.\n"

# The kernel checks a tree of at most SIZE leaves in one go. A larger one is a cut over two with their own laws.
SIZE = 40
def parse(s, i=0):
    """a tree as (text) or (kind, j, x, q, a, b)"""
    if s.startswith(("B.Cut{", "B.Gap{", "B.Sole{"), i):
        k = s[i + 2:s.index("{", i)]; i += 3 + len(k); f = []; b = i; d = 0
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
def text(t): return t if isinstance(t, str) else f"B.{t[0]}{{{', '.join(t[1])}, {text(t[2])}, {text(t[3])}}}"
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
    one = {"Dead": "Inert", "Hubs": "Hub", "Crosses": "Cross", "Overs": "Gate", "Ends": "End", "Packs": "Tray", "Loads": "Load", "Dead": "Inert", "Links": "Link", "Sorts": "Sort", "Unls": "Unl"}
    if qn in one: return kn == one[qn]
    many = {"Gates": ("Gate", "Sort"), "Spans": ("Link", "End"), "Belts": ("Belt", "Arm"), "Tracks": ("Tray", "Load", "Belt", "Arm")}
    if qn in many: return kn in many[qn]
    if qn == "Frees": return kn == "Unl" and "False" not in ka
    if qn == "Points": return kn in ("Belt", "Arm") and ka == qa
    if qn == "Aims": return kn == "Link" and ka.split(", ")[1] == qa
    if qn == "Faces": return kn == "Load" and ka == qa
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
    elif k == "Sole" and yes:
        x = ["Game.East{}", "Game.North{}", "Game.West{}", "Game.South{}"].index(f[1]); q = "B.In{" + f[2] + "}"
        ms = [[m[0]] + [[p for p in m[1 + e] if (p == q) == ((i, e) == (j, x))] for e in range(4)] for i, m in enumerate(ms)]
    else:
        if k == "Sole": f = [f[0], f[1], "B.Of{" + f[2] + "}"]
        x = 1 + ["Game.East{}", "Game.North{}", "Game.West{}", "Game.South{}"].index(f[1]); ms[j][x] = [p for p in ms[j][x] if ask_port(f[2], p) == yes]
    return ms
def laws(n, t, foot, ms, bs, v):
    """defs for the tree t, their laws, its short text and the text of its proof; ms: the name of its masks, v: what they are"""
    if size(t) <= SIZE: return d(n, "B.Tree", text(t)) + f"\ndef {n}_ok() -> M.Yes(B.check({n}(), {foot}, T.lamps(), {ms}, {bs})):\n  {{==}}\n", n + "()", n + "_ok()"
    k, f, a, b = t; fn = k.lower(); o = ""; c = []; ps = []
    for z, u, yes in (("x", a, True), ("y", b, False)):
        w = cut(v, k, f, yes); o1, c1, p1 = laws(n + z, u, foot, f"{n}{z}m()", bs, w); c.append(c1); ps.append(p1)
        rhs = f"B.sole({ms}, {', '.join(f)})" if k == 'Sole' and yes else f"B.gap({ms}, {f[0]}, {f[1]}, B.Of{{{f[2]}}}, False{{}})" if k == 'Sole' else f"B.{fn}({ms}, {', '.join(f)}, {yes}{{}})"
        o += d(f"{n}{z}m", "+List<B.Mask>", show(w)) + f"\ndef {n}{z}e() -> {{{n}{z}m() == {rhs} : +List<B.Mask>}}:\n  {{==}}\n" + o1
    x = f"B.{k}{{{', '.join(f)}, {c[0]}, {c[1]}}}"
    o += f"\ndef {n}_ok() -> M.Yes(B.check({x}, {foot}, T.lamps(), {ms}, {bs})):\n  C.{fn}_ok({', '.join(f)}, {c[0]}, {c[1]}, {foot}, T.lamps(), {ms}, {bs}, {n}xm(), {n}ym(), {'{==}, ' if k == 'Sole' else ''}{n}xe(), {n}ye(), {ps[0]}, {ps[1]})\n"
    return o, x, n + "_ok()"
def d(n, ty, v): return f"\ndef {n}() -> {ty}:\n  {v}\n"
o = head + "\n# One drawing of four smelters: its sides, all kinds and ports, and the boxes that the first rounds leave.\n" + note
MS, BS = "+List<B.Mask>", "+List<+List<B.Mask>>"
o += d("foot", "+List<B.Sides>", foot) + "\n# For each smelter, the tiles from which a node lights it." + d("lamps", "+List<+List<Nat>>", lamps) + d("full", MS, full)
o += "".join(d(f"a{i}", MS, b) for i, b in enumerate(A)) + "".join(d(f"b{i}", MS, b) for i, b in enumerate(Bs))
o += d("as", BS, "[" + ", ".join(f"a{i}()" for i in range(len(A))) + "]") + d("bs", BS, "[" + ", ".join(f"b{i}()" for i in range(len(Bs))) + "]")
open(out + ".bend", "w").write(o)
o = head + f"from_T\n\n# The trees for one drawing of four smelters: the first rounds.\n".replace("from_T", f"import ./LastTrees{name}.bend as T") + note
for y, t, b in (("one", t1, "T.as()"), ("two", t2, "T.bs()")):
    z, x, q = laws(y + "_", parse(t)[0], "T.foot()", "T.full()", b, masks(full))
    o += z + d(y, "B.Tree", x) + f"\ndef {y}_is() -> {{{x} == {y}() : B.Tree}}:\n  {{==}}\n\ndef {y}_ok() -> M.Yes(B.check({y}(), T.foot(), T.lamps(), T.full(), {b})):\n  %{y}_is() : M.Yes(B.check(_, T.foot(), T.lamps(), T.full(), {b}))\n  {q}\n"
open(out + "One.bend", "w").write(o)
n = len(Bs); files = []
for k in range(0, len(A), per):
    x = head + f"import ./LastTrees{name}.bend as T\n\n# The trees for one drawing of four smelters: a pair of boxes each.\n" + note
    for i in range(k, min(k + per, len(A))):
        p = "{==}"; ts = []; q = []
        for j in range(n):
            y = f"r{i}_{j}"; w = masks(A[i])[:2] + masks(Bs[j])[2:]; o1, c1, p1 = laws(y, parse(trees[i * n + j])[0], "T.foot()", y + "m()", "Nil{}", w); ts.append(c1); q.append(p1)
            x += d(y + "m", MS, show(w)) + f"\ndef {y}e() -> {{{y}m() == B.meld(T.a{i}(), T.b{j}()) : +List<B.Mask>}}:\n  {{==}}\n" + o1
        for j in reversed(range(n)):
            p = f"C.row_ok({ts[j]}, [{', '.join(ts[j + 1:])}], T.foot(), T.lamps(), T.a{i}(), T.b{j}(), [{', '.join(f'T.b{m}()' for m in range(j + 1, n))}], r{i}_{j}m(), r{i}_{j}e(), {q[j]}, {p})"
        x += d(f"row{i}", "+List<B.Tree>", "[" + ", ".join(ts) + "]")
        bl = f"[{', '.join(f'T.b{m}()' for m in range(n))}]"
        x += f"\ndef row{i}_is() -> {{[{', '.join(ts)}] == row{i}() : +List<B.Tree>}}:\n  {{==}}\n\ndef row{i}_bs() -> {{{bl} == T.bs() : {BS}}}:\n  {{==}}\n"
        x += f"\ndef row{i}_ok() -> M.Yes(B.row(row{i}(), T.foot(), T.lamps(), T.a{i}(), T.bs())):\n  %row{i}_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a{i}(), T.bs()))\n  %row{i}_bs() : M.Yes(B.row([{', '.join(ts)}], T.foot(), T.lamps(), T.a{i}(), _))\n  {p}\n"
        files.append(k // per)
    open(f"{out}{k // per}.bend", "w").write(x)
fs = sorted(set(files))
x = head + f"import ./LastTrees{name}.bend as T\nimport ./LastTrees{name}One.bend as T1\n" + "".join(f"import ./LastTrees{name}{f}.bend as R{f}\n" for f in fs) + "\n# All trees for one drawing of four smelters.\n" + note
r = [f"R{f}.row{i}()" for i, f in enumerate(files)]
x += d("tss", "+List<+List<B.Tree>>", "[" + ", ".join(r) + "]")
p = "{==}"
for i in reversed(range(len(r))):
    p = f"C.rows_ok({r[i]}, [{', '.join(r[i + 1:])}], T.foot(), T.lamps(), T.a{i}(), [{', '.join(f'T.a{j}()' for j in range(i + 1, len(r)))}], T.bs(), R{files[i]}.row{i}_ok(), {p})"
al = f"[{', '.join(f'T.a{j}()' for j in range(len(r)))}]"
x += f"\ndef tss_is() -> {{[{', '.join(r)}] == tss() : +List<+List<B.Tree>>}}:\n  {{==}}\n\ndef as_is() -> {{{al} == T.as() : {BS}}}:\n  {{==}}\n"
x += f"\ndef tss_ok() -> M.Yes(B.rows(tss(), T.foot(), T.lamps(), T.as(), T.bs())):\n  %tss_is() : M.Yes(B.rows(_, T.foot(), T.lamps(), T.as(), T.bs()))\n  %as_is() : M.Yes(B.rows([{', '.join(r)}], T.foot(), T.lamps(), _, T.bs()))\n  {p}\n"
x += "\n# Coal, sand and silicon reach and leave all four smelters, a node lights each of them, no unloader taps, each loading conveyor faces another,\n# and coal and sand have one inlet each: then coal or sand has a trail from its inlet to an outlet.\ndef closed(+vs: +List<C.View>, +fit: C.Fits(vs, T.full()), +node: M.Yes(C.good(T.foot(), T.lamps(), vs)), w1: C.Works(T.foot(), vs), w2: C.Works(T.foot(), vs), w3: C.Works(T.foot(), vs)) -> C.Leaky(T.foot(), vs):\n  C.three_sound(T.foot(), T.lamps(), T.full(), T1.one(), T.as(), T1.two(), T.bs(), tss(), T1.one_ok(), T1.two_ok(), tss_ok(), vs, fit, node, w1, w2, w3)\n"
open(out + "All.bend", "w").write(x)
print(name, len(A), len(Bs), "files", len(fs))
