#!/usr/bin/env python3
"""Runs model/Last.bend's own test `refuted` on the candidates of leak.txt (from explore/strips/leak of
claude/bend-strips). This computes; it proves nothing.

usage: BEND=.../bend cases.py leak.txt FIRST COUNT OUT [SEED]
Each line of OUT starts with 1 for starved + 2 for leaky_in + 4 for spills_by (asked only if both are 0).
With a SEED the tiles are shuffled, and mirrored left to right, top to bottom, both or turned to 2 x 11.
"""
import os, random, re, subprocess, sys
MOV = {'5': [(2,0),(8,0),(2,1),(5,1),(8,1)], '7': [(2,0),(8,0),(2,1),(7,1),(8,1)]}
OV = {'5': [0,3,6,9], '7': [0,3,5,9]}
# Smelters at 0, 3, 5, 8, where the search found no candidate: the node at 2, 7 or 10.
for k,x in (('2',2), ('4',7), ('1',10)):
    MOV[k] = [(a,b) for b in (0,1) for a in (2,7,10) if (a,b) != (x,0)]; OV[k] = [0,3,5,8]
NODE = {'5': 5, '7': 7, '2': 2, '4': 7, '1': 10}
R = ['East','North','West','South']; I = ['Sand','Coal','Silicon']

def parse(l):
    n,rot,t,ex = re.match(r'\((\d), 0\) rot(\d+) \[(.*?)\] (\[\(.*\]) \|', l).groups()
    ks = re.findall(r'\w+(?:\([^)]*\))?', t)
    return n, int(rot), ks, [(int(a),int(b),c) for a,b,c in re.findall(r'\((\d), (\d), (\w+(?:\(\d\))?)\)', ex)]

def tiles(n, ks, rot):
    """The five blocks between the smelters, the smelters and the node, as Bend tiles."""
    ov = [f'B.Tile{{B.Smelter{{}}, {x}n, 0n, Game.East{{}}, None{{}}, None{{}}, []}}' for x in OV[n]]
    pw = [(x,0) for x in OV[n]]; mv = []; r = rot
    for i,k in enumerate(ks):
        x,y = MOV[n][i]; item = 'None{}'; to = 'None{}'; d = 0; a = re.findall(r'\w+', k)
        if a[0] == 'Span':
            b = 'Phase' if a[1] == 'true' else 'Bridge'
            if a[2] != '99': to = 'Some{Game.Link{%dn, %dn}}' % MOV[n][int(a[2])]
            if b == 'Phase': pw.append((x,y))
        elif a[0] == 'Belt': b = a[1]; d = int(a[2])
        elif a[0] == 'Unl': b = 'Unloader'; item = 'None{}' if a[1] == '3' else 'Some{M.%s{}}' % I[int(a[1])]
        elif a[0] == 'Sorter':
            b = 'Inverted' if a[2] == 'true' else 'Sorter'; item = 'None{}' if a[1] == '3' else 'Some{M.%s{}}' % I[int(a[1])]
            d = r % 4; r //= 4
        elif a[0] == 'Gate': b = 'Underflow' if a[1] == 'true' else 'Overflow'; d = r % 4; r //= 4
        else: b = a[0]
        mv.append(f'B.Tile{{B.{b}{{}}, {x}n, {y}n, Game.{R[d]}{{}}, {item}, {to}, []}}')
    node = f'B.Tile{{B.Node{{}}, {NODE[n]}n, 0n, Game.East{{}}, None{{}}, None{{}}, [%s]}}' % ', '.join('Game.Link{%dn, %dn}' % p for p in pw)
    return ov, mv, node

def moved(text, how):
    """Another placement of the design. bit 0: left to right, bit 1: top to bottom, bit 2: swap x and y."""
    def cell(x, y, s):
        if how & 1: x = 11-s-x
        if how & 2: y = 2-s-y
        return (y, x) if how & 4 else (x, y)
    def rot(r):
        d = R.index(r)
        if how & 1 and d % 2 == 0: d = 2-d
        if how & 2 and d % 2 == 1: d = 4-d
        return R[{0:1, 1:0, 2:3, 3:2}[d] if how & 4 else d]
    def xy(m):
        return '%s%dn, %dn' % ((m[1],) + cell(int(m[2]), int(m[3]), 2 if 'Smelter' in m[1] else 1))
    text = re.sub(r'(B\.Smelter\{\}, )(\d+)n, (\d+)n', lambda m: xy(m).replace('Smelter', 'SMELTER'), text)
    text = re.sub(r'((?:Tile\{B\.(?!SMELTER)\w+\{\}, |Inlet\{|Outlet\{))(\d+)n, (\d+)n', xy, text)
    ovens = {(x, 0) for v in OV.values() for x in v}
    here = {(int(a), int(b)) for a, b in re.findall(r'Tile\{B\.SMELTER\{\}, (\d+)n, (\d+)n', text)}
    old = {cell(x, 0, 2): (x, 0) for x in range(10)}
    base = {old[p] for p in here}
    text = re.sub(r'(Game\.Link\{)(\d+)n, (\d+)n', lambda m: '%s%dn, %dn' % ((m[1],) + cell(int(m[2]), int(m[3]), 2 if (int(m[2]), int(m[3])) in base else 1)), text)
    text = re.sub(r'Game\.(East|North|West|South)', lambda m: 'Game.' + rot(m[1]), text)
    if how & 4: text = text.replace('Layout{11n, 2n', 'Layout{2n, 11n')
    return text.replace('SMELTER', 'Smelter')

def design(l, order=None):
    n,rot,ks,ex = parse(l); ov,mv,node = tiles(n,ks,rot); ts = ov+mv+[node]
    if order: ts = [ts[i] for i in order]
    ins = []; outs = []
    for a,d,u in ex:
        x,y = MOV[n][a]
        if u == 'Exit': outs.append(f'P.Outlet{{{x}n, {y}n, Game.{R[d]}{{}}}}')
        else: ins.append((int(u[3]), f'P.Inlet{{{x}n, {y}n, Game.{R[d]}{{}}, M.{I[int(u[3])]}{{}}, Rate.Rate{{0n, 0n}}}}'))
    return 'B.Design{B.Layout{11n, 2n, [%s]}, [%s], [%s], [Game.Link{%dn, 0n}]}' % (', '.join(ts), ', '.join(t for _,t in sorted(ins)), ', '.join(outs), NODE[n])

def changed(l, seed):
    if seed is None: return design(l)
    g = random.Random(seed + l); o = list(range(10)); g.shuffle(o)
    return moved(design(l, o), g.randrange(8))

HEAD = '''import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Last.bend as Last
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate

'''
def unique(path):
    """Candidates that differ only in starting bits are one design to the test."""
    seen = {}
    for l in open(path):
        n,rot,ks,ex = parse(l); seen.setdefault((n, tuple(ks), tuple(ex)), l)
    return list(seen.values())

if __name__ == '__main__':
    path, first, count, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
    ls = unique(path)[first:first+count]; here = os.path.dirname(os.path.abspath(__file__)); f = f'{here}/cases_{first}.bend'
    seed = sys.argv[5] if len(sys.argv) > 5 else None
    body = 'def bits(ds: +List<B.Design>) -> +List<Nat>:\n  match ds:\n    case Nil{}:\n      Nil{}\n    case Con{+d, r}:\n      +a = Last.starved(d)\n      +b = Last.leaky_in(List.length(&2, B.Tile, B.tiles_of(d)), d)\n      Nat.add(M.ones(a), Nat.add(Nat.mul(2n, M.ones(b)), Nat.mul(4n, M.ones(Bool.not(a || b) && Last.spills_by(4n, d))))) <> bits(r)\n\n'
    body += 'def main() -> +List<Nat>:\n  bits([' + ',\n    '.join(changed(l, seed) for l in ls) + '])\n'
    open(f,'w').write(HEAD+body)
    exe = os.path.abspath(out) + '.exe'
    r = subprocess.run([os.environ['BEND'], f, '-o', exe], capture_output=True, text=True); os.remove(f)
    if not os.path.exists(exe): sys.exit((r.stdout+r.stderr)[-2000:])
    r = subprocess.run([exe], capture_output=True, text=True); os.remove(exe)
    got = re.findall(r'\d+', r.stdout)
    if len(got) != len(ls): sys.exit((r.stdout+r.stderr)[-2000:])
    with open(out,'w') as o:
        for b,l in zip(got, ls): o.write(b+' '+l)
