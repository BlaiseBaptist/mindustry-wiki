"""Turns the output of `board A|B|C FILE` into model/LastTrees<A|B|C>*.bend.   python3 emit.py A FILE [rows per file]"""
import sys, re, os
name, src = sys.argv[1], sys.argv[2]
per = int(sys.argv[3]) if len(sys.argv) > 3 else 1
t = open(src).read()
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
o = head + "\n# The trees for one drawing of four smelters: the first rounds.\n" + note
def d(n, ty, v): return f"\ndef {n}() -> {ty}:\n  {v}\n"
MS, BS = "+List<B.Mask>", "+List<+List<B.Mask>>"
o += d("foot", "+List<B.Sides>", foot) + d("full", MS, full)
o += "".join(d(f"a{i}", MS, b) for i, b in enumerate(A)) + "".join(d(f"b{i}", MS, b) for i, b in enumerate(Bs))
o += d("as", BS, "[" + ", ".join(f"a{i}()" for i in range(len(A))) + "]") + d("bs", BS, "[" + ", ".join(f"b{i}()" for i in range(len(Bs))) + "]")
o += d("one", "B.Tree", t1) + d("two", "B.Tree", t2)
o += "\ndef one_ok() -> M.Yes(B.check(one(), foot(), full(), as())):\n  {==}\n\ndef two_ok() -> M.Yes(B.check(two(), foot(), full(), bs())):\n  {==}\n"
open(out + ".bend", "w").write(o)
n = len(Bs); files = []
for k in range(0, len(A), per):
    x = head + f"import ./LastTrees{name}.bend as T\n\n# The trees for one drawing of four smelters: a pair of boxes each.\n" + note
    for i in range(k, min(k + per, len(A))):
        x += f"\ndef row{i}() -> +List<B.Tree>:\n  [" + ",\n    ".join(trees[i * n:(i + 1) * n]) + f"]\n\ndef row{i}_ok() -> M.Yes(B.row(row{i}(), T.foot(), T.a{i}(), T.bs())):\n  {{==}}\n"
        files.append(k // per)
    open(f"{out}{k // per}.bend", "w").write(x)
fs = sorted(set(files))
x = head + f"import ./LastTrees{name}.bend as T\n" + "".join(f"import ./LastTrees{name}{f}.bend as T{f}\n" for f in fs) + "\n# All trees for one drawing of four smelters.\n" + note
r = [f"T{f}.row{i}()" for i, f in enumerate(files)]
x += d("tss", "+List<+List<B.Tree>>", "[" + ", ".join(r) + "]")
rest = lambda i: f"B.rows([{', '.join(r[i:])}], T.foot(), [{', '.join(f'T.a{j}()' for j in range(i, len(r)))}], T.bs())"
p = "{==}"
for i in reversed(range(len(r))):
    p = f"M.joined(B.row({r[i]}, T.foot(), T.a{i}(), T.bs()), {rest(i + 1)}, T{files[i]}.row{i}_ok(), {p})"
x += f"\ndef tss_ok() -> M.Yes(B.rows(tss(), T.foot(), T.as(), T.bs())):\n  {p}\n"
x += d("plan", "C.Plan", "C.Plan{T.foot(), T.full(), T.one(), T.as(), T.two(), T.bs(), tss()}")
x += "\ndef plan_ok() -> C.Shut(plan()):\n  (T.one_ok(), (T.two_ok(), tss_ok()))\n"
open(out + "All.bend", "w").write(x)
print(name, len(A), len(Bs), "files", len(fs))
