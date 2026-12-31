# Writes explore/phase/verify.txt: the Bend files of this branch that are not on t3/finish-bend-proof, in the order of their imports.
import re, os, subprocess
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/../..')
base = set(subprocess.run(['git', 'ls-tree', '-r', '--name-only', 'dcf43fbd'], capture_output=True, text=True).stdout.split())
out = []
def go(f):
    if f in out or f in base: return
    t = open(f).read(); assert t.strip(), f + ' is empty'
    for m in re.findall(r'^import (\S+\.bend)', t, re.M): go(os.path.normpath(os.path.join(os.path.dirname(f), m)))
    out.append(f)
for f in ['model/WeaverFile.bend', 'model/WeaverBest.bend', 'model/WeaverPairBest.bend', 'tests/model/weaver.bend']: go(f)
left = [f for f in sorted(os.listdir('model')) if f.endswith('.bend') and 'model/' + f not in base and 'model/' + f not in out]
for f in left: print('not needed by the final laws:', f)
open('explore/phase/verify.txt', 'w').write('\n'.join(out) + '\n'); print(len(out), 'files')
