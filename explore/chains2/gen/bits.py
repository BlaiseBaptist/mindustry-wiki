"""Writes model/ChainBits.bend: the laws of PyraSteps, PyraLoop, PyraWhole, PyraNext and PyraRuns (claude/bend2-blast a4dbc9a1) that don't
depend on the mixer or its clock, with what they need, so that a print of other machines can use them without those files."""
import re, os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
FILES = ['PyraSteps', 'PyraLoop', 'PyraWhole', 'PyraNext', 'PyraRuns']
WANT = '''nap Cold power Out slept_most held tire lev not_ten In_b bt ones_of flat cold_of waits slid_nap seat_most pred_up out_slid one_less held_left few empty
turned out_up in_belt bt_rest split held_most counts wait_of place_of lev_eq works_b two_of step_on slid_b out_open out_done or_right ones_two low_one less_top late_most jam_no2 idle_b dry_le below awake_off awake_as quiet gone owes did_step did_none'''.split()
blocks, order, alias, clash = {}, [], {}, {}
for f in FILES:
    t = open(f'{ROOT}/model/{f}.bend').read()
    al = dict((b, a) for a, b in re.findall(r'^import \./(\w+)\.bend as (\w+)', t, re.M)); alias[f] = al
    for m in re.finditer(r'^(?:# [^\n]*\n)*(?:def|law|type) ([\w.]+)[^\n]*\n(?:(?![#\n])[^\n]*\n|\n(?=[ \t]))*', t + '\n', re.M):
        n = m.group(1); k = (f, n)
        if k in blocks: blocks[k] += '\n' + m.group(0)   # a law and its proof
        else: blocks[k] = m.group(0); order.append(k)
def deps(k):
    f, n = k; out = set(); t = re.sub(r'^#.*$', '', blocks[k], flags=re.M)
    for a, x in re.findall(r'(?<![\w.])([A-Z]\w*)\.([a-zA-Z_]\w*(?:\.[a-z]\w*)?)', t):
        g = alias[f].get(a)
        if g in FILES: out |= {(g, x)}
    for x in re.findall(r'(?<![\w.])([a-zA-Z_]\w*(?:\.at|\.go)?)(?=[(\{ ,:)]|$)', t, re.M):
        if (f, x) in blocks and x != n: out.add((f, x))
    return {d for d in out if d in blocks}
bad = lambda k: any(alias[k[0]].get(a) in ('PyraBeat', 'PyraClock') for a in re.findall(r'(?<![\w.])([A-Z]\w*)\.', re.sub(r'^#.*$', '', blocks[k], flags=re.M)))
def closure(k, seen):
    if k in seen: return seen
    seen.add(k)
    for d in deps(k): closure(d, seen)
    return seen
need, lost = set(), []
for w in WANT:
    ks = [k for k in order if k[1] == w]
    if not ks: lost.append((w, 'not found')); continue
    c = closure(ks[0], set()); b = [k for k in c if bad(k)]
    if b: lost.append((w, b[:3])); continue
    need |= c
names = {}
for k in need: names.setdefault(k[1], []).append(k)
print('lost', lost); print('twice', [v for v in names.values() if len(v) > 1])
used, out = {}, ''
for k in order:
    if k not in need: continue
    t = blocks[k]
    for a, g in alias[k[0]].items():
        if g in FILES: t = re.sub(rf'(?<![\w.]){a}\.(?=[a-zA-Z])', '', t)
        elif re.search(rf'(?<![\w.]){a}\.[a-zA-Z]', t):
            assert used.setdefault(a, g) == g, (a, g, used[a]); 
    out += t.rstrip() + '\n\n'
open(ROOT + '/model/ChainBits.bend', 'w').write('import Base\n' + ''.join(sorted(f'import ./{g}.bend as {a}\n' for a, g in used.items())) + '\n# Laws on belts, stocks and the order of the updates that hold for every print.\n# Written by explore/chains2/gen/bits.py from PyraSteps, PyraLoop, PyraWhole, PyraNext and PyraRuns.\n\n' + out.rstrip() + '\n')
print(len(need), 'laws', out.count('\n'), 'lines', used)
