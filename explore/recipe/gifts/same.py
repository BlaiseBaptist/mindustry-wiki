"""Whether GenGifts.plumbed (model/) calls the same random prints of presses and centrifuges in order as tries.py does.
same.py COUNT SEED, with bend on the path: writes a Bend file into the folder and runs it."""
import random, subprocess, sys
from fractions import Fraction as Q
from pathlib import Path
import tries
ROT = ['East', 'North', 'West', 'South']
rnd = random.Random(int(sys.argv[2])); defs, want = [], []
while len(defs) < int(sys.argv[1]):
    tiles, at, W, inlets, outlets, top, item, gives, eats, takes, crafts, g, d = tries.make(rnd)
    gs = [i for i, t in enumerate(tiles) if t['block'] == g]; ds = [i for i, t in enumerate(tiles) if t['block'] == d]
    if g != 'spore-press' or not gs or not ds: continue
    gets = [tries.reach(tiles, at, i, d) for i in gs]
    need = min(gives * len(gs), takes * len(ds)) * rnd.choice([Q(1), Q(1), Q(9, 10), Q(1, 2)])
    ok = None not in gets and all(any(m in r for r in gets) for m in ds) and tries.fair([[m in r for r in gets] for m in ds], gives, takes, need)
    if not ok and want.count(False) > want.count(True): continue
    block = {g: 'G.Factory{Rs.spore_press_in_coal_from_spores()}', d: 'G.Factory{Rs.coal_centrifuge_in_coal_from_spores()}', 'conveyor': 'G.Conveyor{}', 'titanium-conveyor': 'G.Titanium{}'}
    pipe = {'conduit': 'W.Conduit{}', 'liquid-router': 'W.Hub{}'}
    dry = ', '.join(f"G.Tile{{{block[t['block']]}, {t['x']}n, {t['y']}n, Game.{ROT[t['rot']]}{{}}, None{{}}, None{{}}, []}}" for t in tiles if t['block'] in block)
    wet = ', '.join(f"W.Laid{{{pipe[t['block']]}, {t['x']}n, {t['y']}n, Game.{ROT[t['rot']]}{{}}, None{{}}}}" for t in tiles if t['block'] in pipe)
    w = need / 3
    defs.append(f"say(Gf.plumbed(coal(R.Rate{{{w.numerator}n, {w.denominator - 1}n}}), Sp.Own{{G.Design{{G.Layout{{0n, 0n, [{dry}]}}, [], [], []}}, [{wet}], [], [], None{{}}}}, 1n))"); want.append(ok)
text = '''import Base
import ../../../model/Game.bend as Game
import ../../../model/GenBlocks.bend as G
import ../../../model/GenGiftRecipes.bend as Rs
import ../../../model/GenGifts.bend as Gf
import ../../../model/GenLaw.bend as L
import ../../../model/GenLiquids.bend as W
import ../../../model/GenSprings.bend as Sp
import ../../../model/Rate.bend as R

def coal(w: R.Rate) -> Gf.Deal:
  Gf.Deal{W.Order{L.Request{Rs.coal_from_spores(), w, []}, Rs.coal_from_spores_drinks(), [R.Rate{0n, 0n}]}, Rs.coal_from_spores_full(), [], Rs.coal_from_spores_gifts()}

def say(b: Bool) -> String:
  match b:
    case True{}:
      "Y"
    case False{}:
      "N"

def main() -> IO(Unit):
  IO.print(''' + ' ++ ('.join(defs) + ')' * len(defs) + '\n'
f = Path(__file__).parent / 'same.bend'; f.write_text(text)
r = subprocess.run(['bend', str(f)], capture_output=True, text=True); f.unlink()
said = ''.join(c for c in r.stdout.split('\n')[0] if c in 'YN')
assert len(said) == len(want), (r.stdout + r.stderr)[-800:]
print(len(want), 'prints,', sum(want), 'in order,', sum((c == 'Y') != ok for c, ok in zip(said, want)), 'differ')
