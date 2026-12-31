"""Writes verify.txt: the Bend files behind the surge laws, each after what it imports.
Run from the top of the repository: python3 explore/surge/order.py > explore/surge/verify.txt"""
import os, re, subprocess
OLD = set(subprocess.run(['git', 'ls-tree', '-r', '--name-only', 'ebbe1f3535b920bdb18660a12b86673b71119f75'], capture_output=True, text=True).stdout.split())
done = []
def go(f):
    if f in done: return
    for i in re.findall(r'^import (\.\S+)', open(f).read(), re.M):
        go(os.path.normpath(os.path.join(os.path.dirname(f), i)))
    done.append(f)
for f in ['model/SurgeBest.bend', 'model/SurgePairBest.bend', 'model/SurgeFile.bend', 'tests/model/surge.bend']:
    go(f)
print('\n'.join(f for f in done if f not in OLD))
