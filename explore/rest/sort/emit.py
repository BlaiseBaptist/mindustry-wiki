"""Turns the output of `sort A|B|C FILE` into model/LastViews<A|B|C>*.bend.  python3 emit.py A FILE [leaves [bytes]]
The tree is cut into chunks of at most LEAVES leaves. A chunk ends in boxes: the root of another chunk, or a box of the list. The kernel
checks each chunk by itself (files LastViews<A|B|C><n>.bend, about BYTES of trees each), and LastViews<A|B|C>All.bend puts them together."""
import re, os, sys
name, src = sys.argv[1], sys.argv[2]
SIZE = int(sys.argv[3]) if len(sys.argv) > 3 else 200; LONG = int(sys.argv[4]) if len(sys.argv) > 4 else 40000
sys.setrecursionlimit(100000)
t = open(src).read()
tree = t.split("TREE\n")[1].split("\n")[0]; full = t.split("FULL\n")[1].split("\nBOX\n")[0].strip()
boxes = [b.strip() for b in t.split("BOX\n")[1:]]
def parse(s, i=0):
    """a tree as (text) or (kind, fields, a, b)"""
    m = re.compile(r"S\.(Cut|Gap|Sole)\{").match(s, i)
    if m:
        k = m[1]; i = m.end(); f = []; b = i; d = 0
        while len(f) < (2 if k == "Cut" else 3):
            c = s[i]; d += (c == "{") - (c == "}")
            if c == "," and d == 0: f.append(s[b:i].strip()); b = i + 1
            i += 1
        a, i = parse(s, i + 1); assert s[i:i + 2] == ", "; c, i = parse(s, i + 2); assert s[i] == "}"
        return (k, f, a, c), i + 1
    b = i; d = 0
    while True:
        d += (s[i] in "{[") - (s[i] in "}]")
        if s[i] in "}]" and d == 0: return s[b:i + 1], i + 1
        i += 1
def split(s):
    """the parts of a text list"""
    s = s.strip(); assert s[0] == "[" and s[-1] == "]"; r = []; b = 1; n = 0
    for i, c in enumerate(s):
        n += (c in "{[") - (c in "}]")
        if (c == "," and n == 1) or n == 0: r.append(s[b:i].strip()); b = i + 1
    return [x for x in r if x]
def masks(s): return [[split(y) for y in split("[" + m[7:-1] + "]")] for m in split(s)]
def show(ms): return "[" + ",\n    ".join("B.Mask{" + ", ".join("[" + ", ".join(x) + "]" for x in m) + "}" for m in ms) + "]"
ITEMS = ["B.Coal{}", "B.Sand{}", "B.Sil{}"]; SIDES = ["Game.East{}", "Game.North{}", "Game.West{}", "Game.South{}"]
def ask(q, k):
    """LastBoard.ask on texts, for the questions a tree cuts by"""
    qn, qa = re.match(r"B\.(\w+)\{(.*)\}$", q).groups(); kn, ka = re.match(r"B\.(\w+)\{(.*)\}$", k).groups()
    many = {"Dead": "Inert", "Hubs": "Hub", "Crosses": "Cross", "Overs": "Gate", "Ends": "End", "Trays": "Tray", "Packs": "Tray", "Links": "Link", "Sorts": "Sort", "Unls": "Unl",
        "Loads": "Load", "Gates": "Gate Sort", "Spans": "Link End", "Belts": "Belt Arm", "Tracks": "Tray Load Belt Arm"}
    if qn in many: return kn in many[qn].split()
    if qn == "Frees": return kn == "Unl" and "False" not in ka
    if qn == "Points": return kn in ("Belt", "Arm") and ka == qa
    if qn == "Faces": return kn == "Load" and ka == qa
    if qn == "Aims": return kn == "Link" and ka.split(", ")[1] == qa
    if qn == "To": return kn == "Link" and ka.split(",")[0] == qa
    if qn in ("Lets", "Passes"): return kn == ("Unl" if qn == "Lets" else "Sort") and "True" in ka.split(",")[ITEMS.index(qa)]
    raise Exception(q)
def ask_port(q, p):
    if q == "B.Ins{}": return p.startswith("B.In{")
    return p == {"B.Shuts{}": "B.Shut{}", "B.Outs{}": "B.Way{}"}.get(q, q.replace("B.Of{", "B.In{"))
def cut(ms, k, f, yes):
    ms = [list(m) for m in ms]; j = int(f[0][:-1])
    if k == "Cut": ms[j][0] = [x for x in ms[j][0] if ask(f[1], x) == yes]; return ms
    x = 1 + SIDES.index(f[1])
    if k == "Sole" and yes:
        z = "B.In{" + f[2] + "}"
        for a in range(6):
            for b in range(1, 5): ms[a][b] = [p for p in ms[a][b] if (p == z) == ((a, b) == (j, x))]
    else: q = "B.Of{" + f[2] + "}" if k == "Sole" else f[2]; ms[j][x] = [p for p in ms[j][x] if ask_port(q, p) == yes]
    return ms
top = parse(tree)[0]; roots = {id(top)}; keep = []
def measure(t):
    """how many leaves are left in t's chunk; the larger side of a chunk that gets too big is cut off"""
    if isinstance(t, str): return 1
    a, b = measure(t[2]), measure(t[3])
    while a + b > SIZE:
        if a >= b: roots.add(id(t[2])); a = 1
        else: roots.add(id(t[3])); b = 1
    return a + b
measure(top)
chunks = []  # (text, list of ends) ; an end is ("c", number) or ("b", box)
at = []
def chunk(t, v):
    me = len(chunks); chunks.append(None); at.append(v); ends = []; later = []
    def go(t, v, first=False):
        if not first and id(t) in roots and not isinstance(t, str): later.append((len(ends), t, v)); ends.append(None); return f"S.Rest{{{len(ends) - 1}n}}"
        if isinstance(t, str):
            m = re.match(r"S\.Rest\{(\d+)n\}", t)
            if not m: return t
            e = ("b", int(m[1]))
            if e not in ends: ends.append(e)
            return f"S.Rest{{{ends.index(e)}n}}"
        k, f, a, b = t; return f"S.{k}{{{', '.join(f)}, {go(a, cut(v, k, f, True))}, {go(b, cut(v, k, f, False))}}}"
    x = go(t, v, True)
    for i, u, w in later: ends[i] = ("c", chunk(u, w))
    chunks[me] = (x, ends); return me
chunk(top, masks(full))
def d(n, ty, v): return f"\ndef {n}() -> {ty}:\n  {v}\n"
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../model/LastViews" + name)
head = f"import Base\nimport ./Game.bend as Game\nimport ./LastBoard.bend as B\nimport ./LastCheck.bend as C\nimport ./LastSort.bend as S\nimport ./LastTrees{name}.bend as D\nimport ./Machine.bend as M\n"
note = "# Printed by explore/rest/sort (emit.py); the kernel checks it.\n"; MS, BS = "+List<B.Mask>", "+List<+List<B.Mask>>"
o = head + f"\n# Drawing {name} of four smelters: the boxes in which every good view lies (`boxes`), and where the chunks of its tree start. The strip is in\n# LastTrees{name}.bend.\n" + note
o += "".join(d(f"box{i}", MS, b) for i, b in enumerate(boxes)) + d("boxes", BS, "[" + ", ".join(f"box{i}()" for i in range(len(boxes))) + "]" if boxes else "Nil{}")
o += "".join(d(f"at{i}", MS, show(v) if i else "D.full()") for i, v in enumerate(at))
for i, (x, ends) in enumerate(chunks): o += d(f"ends{i}", BS, "[" + ", ".join(f"at{n}()" if k == "c" else f"box{n}()" for k, n in ends) + "]" if ends else "Nil{}")
open(out + ".bend", "w").write(o)
files = [[]]
for i, (x, _) in enumerate(chunks):
    if files[-1] and sum(len(chunks[j][0]) for j in files[-1]) + len(x) > LONG: files.append([])
    files[-1].append(i)
imp = f"import ./LastViews{name}.bend as T\n"; where = {i: n for n, c in enumerate(files) for i in c}
for n, c in enumerate(files):
    open(f"{out}{n}.bend", "w").write(head + imp + f"\n# Drawing {name}: chunks {c[0]} to {c[-1]} of its tree.\n" + note + "".join(d(f"t{i}", "S.Tree", chunks[i][0]) +
        f"\ndef ok{i}() -> M.Yes(S.check(t{i}(), D.foot(), D.lamps(), T.at{i}(), T.ends{i}())):\n  {{==}}\n" for i in c))
o = head + imp + "".join(f"import ./LastViews{name}{n}.bend as P{n}\n" for n in range(len(files))) + f"\n# Drawing {name}: a good view that serves all four smelters lies in one of the boxes (`listed`).\n" + note
P = "+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs))"; GOAL = "C.Boxed(vs, T.boxes())"; Y = "y: S.Both(D.foot(), vs)"
def after(i, k, e):
    z = f"by{e[1]}(vs, good, h, y)" if e[0] == "c" else f"({e[1]}n, h)"
    return f"    case {k}n:\n      {z}\n"
for i in reversed(range(len(chunks))):
    x, ends = chunks[i]; f = f"P{where[i]}."
    o += f"\ndef end{i}(n: Nat, {P}, +h: C.Fits(vs, B.box(T.ends{i}(), n)), {Y}) -> {GOAL}:\n"
    if ends: o += "  match n:\n" + "".join(after(i, k, e) for k, e in enumerate(ends)) + f"    case {len(ends)}n+m:\n      Empty.absurd({GOAL}, S.past(D.foot(), D.lamps(), vs, good, h))\n"
    else: o += f"  Empty.absurd({GOAL}, S.past(D.foot(), D.lamps(), vs, good, h))\n"
    o += f"\ndef by{i}({P}, +fit: C.Fits(vs, T.at{i}()), {Y}) -> {GOAL}:\n  S.then({GOAL}, D.foot(), vs, T.ends{i}(), S.views_sound({f}t{i}(), D.foot(), D.lamps(), T.at{i}(), T.ends{i}(), vs, fit, {f}ok{i}(), good, y), n => +h => z => end{i}(n, vs, good, h, z))\n"
o += f"\nlaw listed:\n  for +vs: +List<C.View>\n  for +fit: C.Fits(vs, D.full())\n  for +good: M.Yes(C.good(D.foot(), D.lamps(), vs))\n  for {Y}\n  {GOAL}\n\ndef listed(vs, fit, good, y):\n  by0(vs, good, fit, y)\n"
open(out + "All.bend", "w").write(o)
print(name, len(boxes), "boxes,", len(chunks), "chunks,", len(files), "files,", os.path.getsize(out + ".bend"), "+", os.path.getsize(out + "All.bend"), "bytes")
