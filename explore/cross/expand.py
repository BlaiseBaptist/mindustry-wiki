"""Writes model/NoCross.bend from walk.txt: the long parameter lists of Flow.bend stand there as short names."""
import re, sys
here = __file__.rsplit("/", 1)[0]
root = here + "/../.."
text = open(here + "/walk.txt").read()
flow = open(root + "/model/Flow.bend").read()
P = "+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>"
line = re.search(r"^def end_in\((.*?), x: ", flow, re.M).group(1)
two = line[len(P) + 2:]
at = two.index(", +cx: Nat")
one, cell = two[:at], two[at + 2:]
def q(t):
    for a in ("TileAt", "Yes"):
        t = re.sub(r"(?<![.\w])" + a + r"\(", "W." + a + "(", t)
    return t
names = {
    "$P": P, "$Q": P.replace("+tiles", "-tiles").replace("+ins", "-ins").replace("+os", "-os"),
    "$1": q(one), "$2": q(two),
    "@1": "v, a, ok, nv, i, ti, ei, si, g, l, kc", "@2": "v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no",
    "$K": "+k: Nat, +tk: B.Tile, +ek: C.At(B.shift(tiles), k, tk), +pk: W.Yes(Bool.not(W.plain(tk))), +ck: W.Yes(W.covers_cell(tiles, tk, S.Cell{cx, cy}))",
    "@K": "k, tk, ek, pk, ck",
    "$C": "$P, $2, +wo: C.World(tiles, ins, os), $K, +nk: W.Yes(Bool.not(C.is_span(B.block_of(tk))))",
    "@C": "tiles, ins, os, @2, wo, @K, nk",
    "$STEP": "+j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At($G, j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At($G, m, t), +h: M.Yes(C.hopped(q, t, $G, item, C.Stop{j, d, n1}, m, u))",
    "$SILS": "+j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +eq: C.At($G, j, q), +m: Nat, +u: C.Stop, +ev: {C.at_of(u) == m : Nat}, +t: B.Tile, +et: C.At($G, m, t), +h: M.Yes(C.hopped(q, t, $G, M.Silicon{}, C.Stop{j, d, n1}, m, u))",
    "@STEP": "j, d, n1, q, eq, m, u, ev, t, et, h",
    "$W3": "+ov: W.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: W.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: W.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles))))",
    "@W3": "ov, wx, wy",
    "$TR": "+cr: +List<C.Stop>, +lc: C.Lives(False{}, C.feeds_here(tiles, ins, os), $G, M.Coal{}, C.body(i), cr), +sr: +List<C.Stop>, +ls: C.Lives(False{}, C.feeds_here(tiles, ins, os), $G, M.Sand{}, C.body(i), sr), +zr: +List<C.Stop>, +lz: C.Lives(True{}, C.no_feeds(), $G, M.Silicon{}, C.body(i), zr)",
    "@TR": "cr, lc, sr, ls, zr, lz",
    "$HK": "+j: Nat, +d: Game.Rot, +n1: Nat, +q: B.Tile, +ej: C.At(B.shift(tiles), j, q), +hq: M.Yes(C.hopped(q, ti, $G, M.Coal{}, C.Stop{j, d, n1}, i, C.body(i)))",
    "@HK": "j, d, n1, q, ej, hq",
    "$FREE": "S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)",
    "$X": "A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx))", "$Y": "A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))",
    "$G": "C.ground(tiles, ins, os)", "$N": "B.tlen(B.shift(tiles))",
    "$BX": "S.box_w(tiles), S.box_h(tiles)", "$DR": "S.drawing(tiles)",
}
def fill(t):
    for _ in range(3):
        for a in sorted(names, key=len, reverse=True):
            t = t.replace(a, names[a])
    return t
defs = set(re.findall(r"^def (\w+)", flow, re.M))
NC = "Yes(Bool.not(C.crossed(%s)))"
def carry(copy):
    """These definitions of Flow.bend without the argument that no inlet is crossed."""
    out = []
    for name in copy:
        t = re.search(r"^def " + name + r"\(.*?(?=\n\n|\Z)", flow, re.M | re.S).group(0)
        for d in ("B.Design{B.Layout{w, h, tiles}, ins, os, grid}", "d"):
            t = t.replace("+nc: " + NC % d + ", ", "")
        t = t.replace(NC % "d" + " -> ", "").replace("lg, nc, ", "lg, ").replace("lg => nc => ", "lg => ")
        t = t.replace("cross: NoCross(), ", "").replace(", cross: NoCross()", "").replace(", cross, leak", ", leak")
        t = t.replace(", c: Yes(C.crossed(d)) | " + NC % "d", "")
        if name == "exact_go":
            head, body = t.split("  match c:\n")
            t = head + "  " + body.split("case Inr{+y}:\n")[1].strip().replace("al, sx, y, leak", "al, sx, leak")
        if name == "exact":
            t = t.replace("leak, last, w, c)", "leak, last, w)")
        if name == "sized":
            t = t.replace("last, w, Pl.decide(C.crossed(d)))", "last, w)")
        assert "ross" not in t and not re.search(r"\bnc\b", t), (name, t)
        own = set(re.findall(r"[+-]?(\w+):", t)) | set(re.findall(r"(\w+) =>", t)) | set(re.findall(r"\+(\w+)", t))
        names_ = (defs - own - set(copy) - {"settle_1"}) | {"Yes"}
        t = re.sub(r"(?<![.\w])(" + "|".join(sorted(names_, key=len, reverse=True)) + r")(?=[(])", r"W.\1", t)
        out.append(t)
    return "\n\n".join(out)
text = re.sub(r"^@FLOW (.*)$", lambda m: carry(m.group(1).split()), text, flags=re.M)
out = fill(text)
open(root + "/model/NoCross.bend", "w").write(out)
