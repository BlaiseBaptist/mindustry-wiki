"""Fills in the case tables of model/LastWalk.bend and model/LastStride.bend: python3 walk.py < text > file.bend

@BLOCKS KINDS|YES|NO at some indent is one case for each kind of block: YES for the KINDS, NO for the others; (b) is the kind.
"""
import re
import sys
BL = "Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void".split()


def far():
    o = ""
    for b in BL:
        o += f"    case B.{b}{{}} Game.Link{{x, y}}:\n"
        if b in ("Bridge", "Phase"):
            o += "      far_rest(W.no_of(G.cells_of(g), lx, ly, m), d, n, dn)\n"
        else:
            o += f"      S.false_yes({{W.stop_in(Some{{B.outside(B.{b}{{}}, Game.Link{{x, y}}, s, Some{{m}})}}, False{{}}, g, lx, ly, d, n) == K.At{{W.no_of(G.cells_of(g), lx, ly, m), Game.East{{}}, 0n}} : K.Stop}}, sp)\n"
    return o


def table(m):
    kinds, yes, no = m.group(2).split("|")
    pad = m.group(1) or "    "
    return "".join(f"{pad}case B.{b}{{}}:\n{pad}  {(yes if b in kinds.split() else no).replace('(b)', '(B.' + b + '{})').replace('{(b),', '{B.' + b + '{},').replace('{(B.' + b + '{}),', '{B.' + b + '{},')}\n" for b in BL)


t = sys.stdin.read().replace("@FAR\n", far())
sys.stdout.write(re.sub(r"(?m)^( *)@BLOCKS (.*)\n", table, t))
