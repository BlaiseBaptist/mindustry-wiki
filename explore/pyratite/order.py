# Writes verify.txt: the Bend files of this branch in import order.
import re, os, glob
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..'))
out = []
mine = {f[6:-5] for f in glob.glob('model/Pyra*.bend') + glob.glob('model/Floor*.bend') if f not in ('model/Floor.bend', 'model/FloorSmall.bend', 'model/FloorTight.bend')} | {'KilnSize', 'GenLaw', 'GenRecipes', 'GenUp', 'GenBlocks', 'GenBest', 'GenCopies'}
seen = set()
def go(n):
    if n in seen: return
    seen.add(n)
    for m in re.findall(r'^import \./(\w+)\.bend', open(f'model/{n}.bend').read(), re.M): go(m)
    if n in mine: out.append(f'model/{n}.bend')
for n in ('PyraBest', 'PyraPairBest', *sorted(mine)): go(n)
out.append('tests/model/pyra.bend')
open('explore/pyratite/verify.txt', 'w').write('\n'.join(out) + '\n'); print(len(out))
