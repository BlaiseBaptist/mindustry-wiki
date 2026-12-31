"""Writes a print as a row of model/Table.bend with the checks that Table makes of a row, but for the run.

    python3 explore/check/row.py PRINT.json NAME SMELTERS COST > tests/model/NAME.bend
"""
import json
import sys

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from table import NAMES, SIDES

file, name, smelters, cost = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
d = json.load(open(file))
kind = {v: k for k, v in NAMES.items()}
tiles = [t for t in d["tiles"] if not t.get("outside")]
size = lambda t: {"silicon-smelter": 2, "distributor": 2}.get(t["block"], 1)
x0, y0 = min(t["x"] for t in tiles), min(t["y"] for t in tiles)
w, h = max(t["x"] + size(t) for t in tiles) - x0, max(t["y"] + size(t) for t in tiles) - y0
link = lambda p: f"Game.Link{{{p[0] - x0}n, {p[1] - y0}n}}"
some = lambda v: f"Some{{{v}}}" if v else "None{}"


def tile(t):
    item = t.get("item") and f"M.{t['item'].capitalize()}{{}}"
    links = ", ".join(map(link, t.get("links", [])))
    return f"      B.Tile{{B.{kind[t['block']]}{{}}, {t['x'] - x0}n, {t['y'] - y0}n, Game.{SIDES[t.get('rot', 0)]}{{}}, {some(item)}, {some(t.get('to') and link(t['to']))}, [{links}]}}"


side = lambda s: f"Game.{s.capitalize()}{{}}"
# Coal first, as in the table.
ins = sorted(d["inlets"], key=lambda i: i["item"])
print(f"""import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Table.bend as Table

# Made by explore/check/row.py from {file}. All that Table asks of a row but the run (Law.runs, Law.keeps).
def row() -> Table.Print:
  Table.Print{{{w * h}n, {cost}n, B.Design{{B.Layout{{{w}n, {h}n, [
{(','+chr(10)).join(map(tile, tiles))}]}},
    [{(','+chr(10)+'     ').join(f"P.Inlet{{{i['x'] - x0}n, {i['y'] - y0}n, {side(i['from'])}, M.{i['item'].capitalize()}{{}}, R.Rate{{0n, 0n}}}}" for i in ins)}],
    [{(','+chr(10)+'     ').join(f"P.Outlet{{{o['x'] - x0}n, {o['y'] - y0}n, {side(o['side'])}}}" for o in d['outlets'])}],
    [{', '.join(f"Game.Link{{{x - x0}n, {y - y0}n}}" for x, y in d['nodes'])}]}}}}

def tiles_fit() -> Table.Tiles({smelters}n, row()):
  ({{==}}, ({{==}}, ({{==}}, ({{==}}, ({{==}}, {{==}})))))

def lit() -> Table.Lit({smelters}n, row()):
  coal => sand => ({{==}}, {{==}})

def sound() -> Table.Sound(row()):
  w => c => s => e => e

def apart() -> Table.Apart(row()):
  coal => sand => {{==}}""")
