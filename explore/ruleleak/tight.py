"""Writes model/Tight.bend from tight.txt: the chain of NoCross.bend and the box scan of Flow.bend with another settled and another leak."""
import re
here = __file__.rsplit("/", 1)[0]
root = here + "/../.."
src = open(root + "/explore/cross/expand.py").read()
env = {"__file__": here + "/../cross/x"}
exec(src.split("defs = set(")[0], env)
names, flow, q = env["names"], env["flow"], env["q"]
cross = open(root + "/model/NoCross.bend").read()
text = open(here + "/tight.txt").read()
names.update({
    "$K0": "$P, $2, $K, +na: W.Yes(narrow($DR, S.Cell{g, l}, S.Cell{cx, cy}, $BX, $DR, v))", "@K0": "tiles, ins, os, @2, @K, na",
    "$NA": "narrow($DR, S.Cell{g, l}, S.Cell{cx, cy}, $BX, $DR, v)",
    "$OB": "(Nat.is_le(2n, W.outer_sides($BX, S.Cell{cx, cy})) && W.beside($DR, S.Cell{g, l}, S.Cell{cx, cy}))",
    "$CH": "$P, $2, +wo: C.World(tiles, ins, os), $W3, $TR, $HK",
})
def fill(t):
    for _ in range(4):
        for a in sorted(names, key=len, reverse=True):
            t = t.replace(a, names[a])
    return t
fdefs = set(re.findall(r"^def (\w+)", flow, re.M))
cdefs = set(re.findall(r"^def (\w+)", cross, re.M))
mine = set(re.findall(r"^def (\w+)", text, re.M))
for l in re.findall(r"^@(?:NC|FLOW) (.*)$", text, re.M):
    mine |= set(l.split())
def prefix(t, defs, mark):
    own = set(re.findall(r"[+-]?(\w+):", t)) | set(re.findall(r"(\w+) =>", t)) | set(re.findall(r"\+(\w+)", t))
    ns = defs - own - mine
    return re.sub(r"(?<![.\w])(" + "|".join(sorted(ns, key=len, reverse=True)) + r")(?=[(])", mark + r".\1", t)
def body(where, name):
    return re.search(r"^def " + name + r"\(.*?(?=\n\n|\Z)", where, re.M | re.S).group(0)
def change(t):
    for a, b in (("W.Leaky(", "Tight("), ("W.Leaking(", "Tighten("), ("W.NoLeak()", "NoTight()"), ("W.spare_3_shut", "tight_3"), ("W.spare_4_shut", "tight_4"), ("W.spare_5_shut", "tight_5")):
        t = t.replace(a, b)
    for n in mine:
        t = re.sub(r"\bW\." + n + r"\(", n + "(", t)
    return t
def carry(m):
    out = []
    for name in m.group(2).split():
        if m.group(1) == "FLOW":
            t = prefix(body(flow, name), fdefs | {"Yes", "TileAt"}, "W")
        else:
            t = prefix(body(cross, name), cdefs, "N")
            if name == "one_free":
                for c in ("c", "S.Cell{cx, cy}"):
                    a = "Nat.is_le(2n, W.outer_sides(S.box_w(tiles), S.box_h(tiles), %s)) && W.beside(S.drawing(tiles), S.Cell{g, l}, %s)" % (c, c)
                    t = t.replace("decide(" + a, "DECIDE")
                    t = t.replace("(" + a + ")", "(" + "@A" + ")").replace(a, "@A")
                    t = t.replace("(@A)", "@A").replace("@A", "((" + a + ") || Bool.not(narrow($DR, S.Cell{g, l}, %s, $BX, $DR, v)))" % c)
                    t = t.replace("DECIDE", "decide(" + a)
        out.append(change(t))
    return "\n\n".join(out)
text = re.sub(r"^@(NC|FLOW) (.*)$", carry, text, flags=re.M)
open(root + "/model/Tight.bend", "w").write(fill(text))
