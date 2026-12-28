"""Write a print of explore/small/prints as a Table.Print. usage: python3 tobend.py NAME AREA COST < print.json"""
import json, sys
name, area, cost = sys.argv[1:]
p = json.load(sys.stdin)
B = {"silicon-smelter": "Smelter", "router": "Router", "overflow-gate": "Overflow", "sorter": "Sorter", "unloader": "Unloader",
     "phase-conveyor": "Phase", "power-node": "Node", "titanium-conveyor": "Titanium"}
R = ["East", "North", "West", "South"]
cap = lambda s: s[0].upper() + s[1:]
link = lambda l: f"Game.Link{{{l[0]}n, {l[1]}n}}"
item = lambda t: f"Some{{M.{cap(t['item'])}{{}}}}" if "item" in t else "None{}"
tiles = [f"B.Tile{{B.{B[t['block']]}{{}}, {t['x']}n, {t['y']}n, Game.{R[t['rot']]}{{}}, {item(t)}, None{{}}, [{', '.join(map(link, t.get('links', [])))}]}}" for t in p["tiles"]]
ins = [f"P.Inlet{{{i['x']}n, {i['y']}n, Game.{cap(i['from'])}{{}}, M.{cap(i['item'])}{{}}, R.Rate{{0n, 0n}}}}" for i in p["inlets"]]
outs = [f"P.Outlet{{{o['x']}n, {o['y']}n, Game.{cap(o['side'])}{{}}}}" for o in p["outlets"]]
print(f"def {name}() -> X.Print:\n  X.Print{{{area}n, {cost}n, B.Design{{B.Layout{{8n, 4n, [\n      " + ",\n      ".join(tiles) + "]},\n    [" +
      ",\n     ".join(ins) + "],\n    [" + ",\n     ".join(outs) + "],\n    [" + ", ".join(map(link, p["nodes"])) + "]}}")
