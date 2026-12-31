"""Writes the prints of model/Table.bend as JSON, with the tiles in the table's order.

    python3 explore/check/table.py OUTDIR      one file a row: one.json, two.json, ...

The law updates blocks in this order (Rule.works), and it is not always the order of the fixtures. For each row it
also says whether a fixture of tests/fixtures/banks has the same blocks, and in the same order.
"""
import glob
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
NAMES = {
    "Smelter": "silicon-smelter", "Node": "power-node", "Conveyor": "conveyor", "Titanium": "titanium-conveyor",
    "Armored": "armored-conveyor", "Plastanium": "plastanium-conveyor", "Junction": "junction", "Bridge": "bridge-conveyor",
    "Phase": "phase-conveyor", "Sorter": "sorter", "Inverted": "inverted-sorter", "Router": "router",
    "Distributor": "distributor", "Overflow": "overflow-gate", "Underflow": "underflow-gate", "Unloader": "unloader",
}
SIDES = ["East", "North", "West", "South"]
WANT = {"one": 1.5, "two": 3, "three": 4.5, "four": 6, "five": 7.5, "six_low": 7.95, "six": 9, "seven": 10.5, "eight": 12, "nine": 13.5}


def rows(text):
    for name, body in re.findall(r"^def (\w+)\(\) -> Print:\n(.*?)(?=^\S)", text, re.S | re.M):
        tiles = []
        for block, x, y, rot, item, to, links in re.findall(
                r"B\.Tile\{B\.(\w+)\{\}, (\d+)n, (\d+)n, Game\.(\w+)\{\}, (None\{\}|Some\{M\.\w+\{\}\}), (None\{\}|Some\{Game\.Link\{[^}]*\}\}), \[(.*?)\]\}", body):
            t = {"block": NAMES[block], "x": int(x), "y": int(y), "rot": SIDES.index(rot)}
            if item != "None{}":
                t["item"] = re.search(r"M\.(\w+)", item)[1].lower()
            if to != "None{}":
                t["to"] = [int(n) for n in re.findall(r"(\d+)n", to)]
            pairs = re.findall(r"Game\.Link\{(\d+)n, (\d+)n\}", links)
            if pairs:
                t["links"] = [[int(a), int(b)] for a, b in pairs]
            tiles.append(t)
        assert len(tiles) == body.count("B.Tile{"), name
        want = WANT[name]
        yield {
            "name": name, "tiles": tiles,
            "inlets": [{"item": i.lower(), "x": int(x), "y": int(y), "from": s.lower(), "rate": want * (1 if i == "Coal" else 2)}
                       for x, y, s, i in re.findall(r"P\.Inlet\{(\d+)n, (\d+)n, Game\.(\w+)\{\}, M\.(\w+)\{\}", body)],
            "outlets": [{"x": int(x), "y": int(y), "side": s.lower()}
                        for x, y, s in re.findall(r"P\.Outlet\{(\d+)n, (\d+)n, Game\.(\w+)\{\}\}", body)],
            "nodes": [[int(a), int(b)] for a, b in re.findall(r"\[Game\.Link\{(\d+)n, (\d+)n\}\]\}\}", body)[-1:]],
            "want": want,
        }


def places(tiles):
    keys = ("block", "x", "y", "rot", "item", "to")
    return [tuple(str(t.get(k, 0) if k == "rot" else t.get(k)) for k in keys) for t in tiles if not t.get("outside")]


def main(out):
    out.mkdir(parents=True, exist_ok=True)
    known = {f: json.loads(pathlib.Path(f).read_text()) for f in sorted(glob.glob(str(ROOT / "tests/fixtures/banks/**/*.json"), recursive=True))}
    for row in rows((ROOT / "model/Table.bend").read_text()):
        (out / f"{row['name']}.json").write_text(json.dumps(row, indent=1) + "\n")
        mine = places(row["tiles"])
        same = [(pathlib.Path(f).name, places(d["tiles"])) for f, d in known.items() if sorted(places(d["tiles"])) == sorted(mine)]
        print(row["name"], ", ".join(n + ("" if p == mine else " in another order") for n, p in same) or "no fixture")


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]))
