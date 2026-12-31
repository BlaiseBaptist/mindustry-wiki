#!/usr/bin/env python3
"""marks.py FRAME [FROM TO]: for each design and each choice of the linked phase conveyors that have no power, the marks that LastPowered.Dims asks for: what can
come to each block. Computed by the model's own Handover.marks in compiled Bend and written to marksFRAME.txt, one line a design, choices split by |."""
import itertools, os, re, subprocess, sys
from runs import *
sys.setrecursionlimit(10000)
f = int(sys.argv[1]); lo, hi = map(int, sys.argv[2:4] or (0, 192)); ls = open(f'{here}/designs.txt').read().splitlines(); plan = [l.rstrip('\n').split(';') for l in open(f'{here}/plan{f}.txt')]
o = '''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastCanon.bend as K
import ./LastFar.bend as F
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

def bt(b: Bool) -> String:
  match b:
    case True{}:
      "1"
    case False{}:
      "0"

def kd(k: H.Kinds) -> String:
  match k:
    case H.Kinds{a, b, c, d}:
      String.append(bt(a), String.append(bt(b), String.append(bt(c), bt(d))))

def mks(ms: +List<H.Mark>) -> String:
  match ms:
    case Nil{}:
      "|"
    case Con{H.Mark{a, b, c, d}, r}:
      String.append(kd(a), String.append(",", String.append(kd(b), String.append(",", String.append(kd(c), String.append(",", String.append(kd(d), String.append(";", mks(r)))))))))

'''
names = []
for i in range(lo, hi):
    d = shape(i, f, ls, plan)['text']
    for a, b in ((r'\br\d+\b', 'Game.East{}'), (r'\bi\d+\b', 'None{}'), (r'\bt\d+\b', 'None{}'), (r'\bl\d+\b', 'Nil{}'), (r'\bgr\b', 'Nil{}'), (r'\bw, h\b', '11n, 2n')): d = re.sub(a, b, d)
    tl = re.findall(r'B\.Tile\{B\.(\w+)\{\}, \w+, \w+, [^,]*, (?:None\{\}|Some\{M\.\w+\{\}\}), (None|Some)', d); n = len(tl)
    lk = [j for j, (b, t) in enumerate(tl) if b != 'Smelter' and t == 'Some']; out = []
    for c in itertools.product((1, 0), repeat=len(lk)):
        if all(c): continue
        on = '[' + ', '.join('False{}' if j in lk and not c[lk.index(j)] else 'True{}' for j in range(n)) + ']'
        out.append(f'mks(H.marks(F.e_Live(K.fresh({d}, {on}, B.Luck{{Nil{{}}, Nil{{}}}}))))')
    o += f'def p{i}() -> String:\n  ' + ''.join(f'String.append({x}, ' for x in out) + '"/"' + ')' * len(out) + '\n\n'; names.append(f'p{i}()')
for c in range(0, len(names), 16): o += f'def q{c}() -> String:\n  ' + ''.join(f'String.append({x}, ' for x in names[c:c+16]) + '""' + ')' * len(names[c:c+16]) + '\n\n'
q = [f'q{c}()' for c in range(0, len(names), 16)]
o += 'def main() -> String:\n  ' + ''.join(f'String.append({x}, ' for x in q) + '""' + ')' * len(q) + '\n'
t = f'model/zz_marks{f}_{lo}.bend'; open(t, 'w').write(o); p = subprocess.run([os.environ.get('BEND', 'bend'), t], capture_output=True, text=True); r = p.stdout; os.remove(t)
r = r.strip().strip('"'); assert r.count('/') == hi - lo, (r[:500], p.stderr[:1500])
open(f'{here}/marks{f}.txt' + (f'.{lo:03d}' if hi - lo < 192 else ''), 'w').write('\n'.join(x.replace('|', ' ').strip().replace(' ', '|') for x in r.split('/')[:-1]) + '\n')
