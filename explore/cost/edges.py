"""Writes model/Edges.bend from the failing runs that `cost edge` found (explore/cost/README.md)."""
import re, sys, os
here = os.path.dirname(os.path.abspath(__file__))
RUNS = [("over", "coal"), ("under", "coal"), ("over", "sand"), ("under", "sand")]

def wrap(s, ind="  ", width=150):
    out, line = [], ind
    for w in s.split(" "):
        if len(line) + len(w) > width and line.strip():
            out.append(line.rstrip()); line = ind
        line += w + " "
    return "\n".join(out + [line.rstrip()])

def run(gate, at):
    n = f"{gate}_{at}"; lines = open(f"{here}/edges/{n}.txt").read().split("\n")
    states = [l[6:] for l in lines if l.startswith("state ")]; parts = [l[5:] for l in lines if l.startswith("part ")]
    rnd = int(lines[0].split()[1]); o = []
    a = {"coal": ("M.Sand{}", "M.Coal{}", "R.Rate{22n, 419n}", "R.Rate{11n, 419n}"), "sand": ("M.Coal{}", "M.Sand{}", "R.Rate{3n, 59n}", "R.Rate{6n, 59n}")}[at]
    G = {"over": "B.Over{}", "under": "B.Under{}"}[gate]
    o.append(f"# ---- {gate}flow gate, {at} at the gate: {sum(map(len, parts))} ticks, then for ever in rounds of {rnd} ----\n")
    o.append(f"def {n}() -> Any.Run:\n  machine({G}, {a[0]}, {a[1]}, {a[2]}, {a[3]})\n")
    at_ = lambda i: f"{n}_at{i}()"
    for i, s in enumerate(states): o.append(f"def {n}_at{i}() -> Any.Track:\n{wrap(s)}\n")
    for i, p in enumerate(parts):
        o.append(f"def {n}_in{i}() -> +List<Any.Haul>:\n  hauls([{', '.join(c + 'n' for c in p)}])\n")
        o.append(f"def {n}_ok{i}() -> M.Yes(Any.gets({n}(), {n}_in{i}(), {at_(i)}, {at_(i+1)})):\n  {{==}}\n")
    e = len(parts)
    o.append(f"def {n}_back() -> M.Yes(Any.gets({n}(), both({rnd}n), {at_(e)}, {at_(e)})):\n  {{==}}\n")
    o.append(f"def {n}_quiet() -> M.Yes(Any.quiet(~B.silicon, {n}(), both({rnd}n), {at_(e)})):\n  {{==}}\n")
    o.append(f"def {n}_stops{e}(+a: Nat, +d: Nat) -> Any.Starves({n}(), {at_(e)}, 1n+a, d):\n  Any.starves({n}(), {at_(e)}, 1n+a, d, both({rnd}n), {n}_back(), {n}_quiet(), some_asked(a, d, {rnd-1}n))\n")
    for i in reversed(range(e)):
        o.append(f"def {n}_stops{i}(+a: Nat, +d: Nat) -> Any.Starves({n}(), {at_(i)}, 1n+a, d):\n  Any.starves_from({n}(), {n}_in{i}(), {at_(i)}, {at_(i+1)}, 1n+a, d, {n}_ok{i}(), {n}_stops{i+1}(a, d))\n")
    return "\n".join(o)

which = sys.argv[1:] or [f"{g}_{a}" for g, a in RUNS]
head, tail = open(f"{here}/edges/head.bend").read(), open(f"{here}/edges/tail.bend").read()
body = "\n".join(run(*w.split("_")) for w in which)
keep = [t for t in re.split(r"(?m)^#@ ?(.*)\n", tail)]
text = keep[0]
for name, part in zip(keep[1::2], keep[2::2]):
    if not name or name in which or name == "all" and len(which) == 4: text += part
open(f"{here}/../../model/Edges.bend", "w").write(head + "\n" + body + "\n" + text)
