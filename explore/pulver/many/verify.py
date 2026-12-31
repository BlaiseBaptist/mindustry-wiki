"""verify.py: writes verify.txt, the Bend files of this branch in the order of their imports."""
import glob, os, re
here = os.path.dirname(os.path.abspath(__file__)); model = os.path.join(here, '../../../model')
base = open(here + '/files.txt').read().split()   # new on this branch
seen = []
def go(n):
    if n in seen: return
    for m in re.findall(r'^import \./(\w+)\.bend', open(f'{model}/{n}.bend').read(), re.M):
        if m in base: go(m)
    if n not in seen: seen.append(n)
for n in sorted(base): go(n)
open(here + '/verify.txt', 'w').write(''.join(f'model/{n}.bend\n' for n in seen) + 'tests/model/pulvmany.bend\n')
print(len(seen))
