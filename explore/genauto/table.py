"""Writes TABLE.md. usage: table.py CHECK    CHECK: the output of check.py"""
import sys, io, contextlib
from classify import *
HERE = os.path.dirname(os.path.abspath(__file__)); said = {l.split()[0] for l in open(HERE + '/proofs.txt') if l.strip() and l[0] != '#'}
C = {}
for b, n, d in load(): C.setdefault(study(d)['class_'], []).append(n)
new = lambda v: [n for n in v if n not in said]
counts = '\n'.join('| %s | %s | %d | %d |' % (c.replace('*', '\\*'), w, len(C[c]), len(new(C[c]))) for c, w in [
    ('1', 'covered'), ('1 +4', 'covered, a liquid comes in'), ('1 +out', 'covered, a liquid goes out'), ('1*', 'layout fits, sums do not'), ('1* +4', 'the same, a liquid comes in'), ('1+', 'longer line'),
    ('1+ +out', 'longer line, a liquid goes out'), ('1+ +4 +out', 'longer line, liquids in and out'), ('2', 'shared block'), ('2 +4', 'shared block, a liquid comes in'), ('3', 'unloader'), ('3 +4', 'unloader, a liquid comes in'), ('3 +out', 'unloader, a liquid goes out'), ('3 +4 +out', 'unloader, liquids in and out'), ('none', 'another law')])
size = lambda a: sum(len(v) for c, v in C.items() if c.split(' ')[0] == a)
assert sum(map(len, C.values())) == sum(len(C[c]) for c in ('1', '1 +4', '1 +out', '1*', '1* +4', '1+', '1+ +out', '1+ +4 +out', '2', '2 +4', '3', '3 +4', '3 +out', '3 +4 +out', 'none'))
L = [l for l in open(sys.argv[1]) if ' runs of ' in l or ' runs fail' in l]; bad = [l for l in L if 'runs fail' in l]
check = '%d prints, %s each, both timings, random orders and lumps with pauses: %s.' % (len(L), L[0].split('  ')[-1].strip().split(';')[0], 'every invariant held' if not bad else 'fails for ' + ', '.join(l.split()[0] for l in bad))
f = io.StringIO()
with contextlib.redirect_stdout(f): rows([])
text = open(HERE + '/TABLE.head').read()
for a, b in [('@COUNTS@', counts), ('@N3@', str(size('3'))), ('@N2@', str(size('2'))), ('@NP@', str(size('1+'))), ('@OPEN1@', ', '.join(new(C['1'] + C['1 +4'] + C['1 +out']))), ('@CHECK@', check)]: text = text.replace(a, b)
open(HERE + '/TABLE.md', 'w').write(text + f.getvalue())
