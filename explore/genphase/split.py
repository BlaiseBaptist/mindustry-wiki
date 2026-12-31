"""A silicon file for any recipe, without what the file already says for every recipe: a definition or law whose text port.py
doesn't change, and that uses nothing that is changed, is taken from the old file (OLD.name). Names in SPOT come from GenAutoSpot.

  python3 explore/genphase/split.py NEWEST.bend OLDNAME ALIAS [name,name...] [Old=New ...] > model/GenOLDNAME.bend
"""
import re
import sys
from pathlib import Path
from autoport import autoport
MODEL = Path(__file__).parent.parent.parent / 'model'


def chunks(text):
    head, *rest = re.split(r'(?m)^(?=(?:def|law|type) )', text)
    out = []
    for c in rest:
        m = re.search(r'(?m)\n((?:#.*\n|\n)*)\Z', c)
        body = c.rstrip('\n'); tail = []
        lines = body.split('\n')
        while lines and (lines[-1].startswith('#') or not lines[-1]): tail.insert(0, lines.pop())
        out.append(['\n'.join(lines), '\n'.join(tail)])
    notes = [''] + [t for _, t in out[:-1]]
    return head, [(b, n.strip('\n')) for (b, _), n in zip(out, notes)]


def name(c): return re.match(r'(?:def|law|type) ([\w.]+)', c)[1]


def makes(c): return {name(c)} | (set(re.findall(r'(?m)^  ([A-Z]\w*)\{', c)) if c.startswith('type') else set())


def split(new, old, alias, spot=(), ren=()):
    text = new.read_text(); head, cs = chunks(text); have = {b for b, _ in chunks((MODEL / f'{old}.bend').read_text())[1]}
    own = set().union(*(makes(b) for b, _ in cs))
    use = lambda b: {w for w in re.findall(r'(?<![\w.\'])([A-Za-z_][\w.]*)(?=[({,)>:\s~])', b)} & own
    moved = {n for b, _ in cs if autoport('import ./Arith.bend as A\n' + b) != 'import ./Arith.bend as A\n' + b or b not in have for n in makes(b)} | set(spot)
    while True:
        more = {n for b, _ in cs if (use(b) & moved) or (makes(b) & moved) for n in makes(b)} - moved
        if not more: break
        moved |= more
    q = lambda b: re.sub(r"(?<![\w.'])([A-Za-z_][\w.]*)(?=[({,)}>:\s]|$)", lambda m: 'Sp.' + m[1] if m[1] in spot else f'{alias}.{m[1]}' if m[1] in own - moved else m[1], b)
    body = []
    for b, n in cs:
        if name(b) in spot or name(b) not in moved: continue
        params = set(re.findall(r'[(,]\s*[+~-]?(\w+):', b)) & (own - moved)
        assert not params, (name(b), params)
        body.append((n + '\n' if n else '') + q(b))
    imp = head[:head.rindex('import')] + head[head.rindex('import'):].split('\n')[0] + '\n'
    imp += ''.join(f'import ./{f}.bend as {a}\n' for f, a in ((old, alias), ('AutoSpot', 'Sp')) if f'{f}.bend' not in imp and re.search(rf'\b{a}\.', '\n'.join(body)))
    return autoport(imp + '\n' + '\n\n'.join(body) + '\n', ren)


if __name__ == '__main__':
    a = sys.argv[1:]; pick = [x for x in a[3:] if '=' not in x]
    print(split(Path(a[0]), a[1], a[2], pick[0].split(',') if pick else (), [x.split('=') for x in a[3:] if '=' in x]), end='')
