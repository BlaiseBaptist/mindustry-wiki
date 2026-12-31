# The files of claude/bend2-columns (597fa135) that LastColumnsBuilt needs and t3/finish-bend-proof (4c045fc3) lacks.
# Both branches have a LastTrail.bend, two different files. The one of bend2-columns is copied as LastStripTrail.bend,
# and its eight users import it under that name. Nothing else is changed. Run from the top of the repository.
import re, subprocess
FROM, INTO = '597fa135', '4c045fc3'
def show(r, f):
    p = subprocess.run(['git', 'show', f'{r}:model/{f}.bend'], capture_output=True, text=True)
    return p.stdout if p.returncode == 0 else None
seen, todo = set(), [(FROM, 'LastColumnsBuilt')]
while todo:
    r, f = todo.pop()
    if f in seen: continue
    seen.add(f)
    old, text = show(INTO, f), show(FROM, f)
    if old is not None and f != 'LastTrail': continue   # t3's file is used; it has all it needs
    name = 'LastStripTrail' if f == 'LastTrail' else f
    open(f'model/{name}.bend', 'w').write(re.sub(r'^import \./LastTrail\.bend', 'import ./LastStripTrail.bend', text, flags=re.M))
    todo += [(FROM, g) for g in re.findall(r'^import \./(\w+)\.bend', text, re.M)]
print(len(seen), 'files looked at')
