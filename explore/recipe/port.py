"""Writes the part of the general model that is the silicon model with other types.

  python3 explore/recipe/port.py plan/blocks.py > model/GenBlocks.bend

A plan names the old file, the last item to take, and hand-written items (parts/*.bend) that take the
place of old ones. An item of the old file is taken over if it mentions something that changes (an
item, a block, a cell...). All others are used from the old file as they are.
"""
import re
import runpy
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from chunks import chunks, constructors

HERE = Path(__file__).parent
ROOT = HERE.parent.parent


def names_in(text):
    text = re.sub(r'#.*', '', text)
    calls = set(re.findall(r'(?<![\w.])([a-z_][\w.]*)(?=\()', text))
    calls |= set(re.findall(r'~([a-z_][\w.]*)', text))
    types = set(re.findall(r'(?<![\w.])([A-Z]\w*)', text))
    return calls | types


def owners(items):
    own = {}
    for it in items:
        own[it.name] = it.name
        if it.kind == 'type':
            for c in constructors(it):
                own.setdefault(c, it.name)
    return own


def tainted(items, seeds, foreign):
    own, bad = owners(items), set(seeds)
    uses = {}
    for it in items:
        uses.setdefault(it.name, set()).update(own[n] for n in names_in(it.text) if n in own)
        if any(re.search(p, re.sub(r'#.*', '', it.text)) for p in foreign):
            bad.add(it.name)
    grew = True
    while grew:
        grew = False
        for n, us in uses.items():
            if n not in bad and us & bad:
                bad.add(n)
                grew = True
    return bad, own


def rename(text, own, bad, alias, subs):
    lines = []
    for line in text.split('\n'):
        code, hash_, note = line.partition('#')
        for a, b in subs:
            code = re.sub(a, b, code)

        def fix(m):
            n = m.group(1)
            return n if n not in own or own[n] in bad else alias + '.' + n
        code = re.sub(r'(?<![\w.~])([a-z_][\w.]*)(?=\()', fix, code)
        code = re.sub(r'(?<![\w.])([A-Z]\w*)', fix, code)
        lines.append(code + hash_ + note)
    return '\n'.join(lines)


def build(plan):
    old = chunks((ROOT / plan['old']).read_text())
    stop = next(i for i, it in enumerate(old) if it.name == plan['last'])
    old = [it for it in old[:stop + 1] if it.kind != 'import' and it.name not in plan.get('drop', ())]
    ours = {it.name: it for it in chunks((HERE / plan['parts']).read_text())}
    before = plan.get('before', {})
    bad, own = tainted(old, set(ours) & {it.name for it in old}, plan['foreign'])
    early = {n for ns in before.values() for n in ns}
    done, out = set(), [plan['head'].strip('\n')]

    def put(name):
        it = ours[name]
        done.add(name)
        out.append((it.notes + '\n' if it.notes else '') + it.text)
    for n in plan.get('first', ()):
        put(n)
    for it in old:
        if it.name not in bad:
            continue
        for n in before.get(it.name, ()):
            put(n)
        if it.name in ours:
            if it.name not in done and it.name not in early:
                put(it.name)
        else:
            text = rename(it.text, own, bad, plan['alias'], plan['subs'])
            out.append((it.notes + '\n' if it.notes else '') + text)
    for n in plan.get('end', ()):
        put(n)
    left = [n for n in ours if n not in done]
    if left:
        sys.exit('unused parts: ' + ', '.join(left))
    return '\n\n'.join(out) + '\n'


if __name__ == '__main__':
    plan = runpy.run_path(str(HERE / sys.argv[1]))['plan']
    sys.stdout.write(build(plan))
