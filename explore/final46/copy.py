# The files of claude/bend2-columns (9c906525) that LastColumnsBuilt needs and the shared branch lacks, unchanged.
# Run from the top of the repository.
import os, re, subprocess
FROM, BASE = '9c906525', 'origin/t3/finish-bend-proof'
def show(r, f):
    p = subprocess.run(['git', 'show', f'{r}:model/{f}.bend'], capture_output=True, text=True)
    return p.stdout if p.returncode == 0 else None
seen, todo = set(), ['LastColumnsBuilt']
while todo:
    f = todo.pop()
    if f in seen: continue
    seen.add(f)
    ours, theirs = show(BASE, f), show(FROM, f)
    if ours is None: open(f'model/{f}.bend', 'w').write(theirs)
    elif ours != theirs: print('differs, the shared one is kept:', f)
    todo += re.findall(r'^import \./(\w+)\.bend', ours if ours is not None else theirs, re.M)
for f in seen:
    assert os.path.exists(f'model/{f}.bend')
