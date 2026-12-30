#!/usr/bin/env python3
"""Looks for a legal design with a listed drawing that Last.refuted lets through: candidates with one to three
random changes of a block, a link, a port or the node's place. This computes; it proves nothing.

usage: BEND=.../bend mutants.py leak.txt COUNT SEED OUT
With a SEED that starts with r the designs are random instead, with smelters at 0, 3, 5, 8.
Each line of OUT: whether the design may be built (blocks and ports, not rates), whether it is refuted, whether for too few smelters, the design.
"""
import os, random, re, subprocess, sys
import cases
from cases import I, MOV, OV, R, parse

def block(g, n, i):
    k = g.choice(['Belt']*4 + ['Span']*6 + ['Unl','Router','Router','Sorter','Gate','Junction'])
    b = g.choice(['true','false'])
    if k == 'Span': return f'Span({g.choice(["true","true","false"])}, {g.choice([99,99]+[j for j in range(5) if j != i])})'
    if k == 'Belt': return f'Belt({g.choice(["Conveyor","Titanium","Armored","Plastanium"])}, {g.randrange(4)})'
    if k == 'Unl': return f'Unl({g.choice([3,3,0,1,2])})'
    if k == 'Sorter': return f'Sorter({g.randrange(4)}, {b})'
    if k == 'Gate': return f'Gate({b})'
    return k

def sides(n):
    """The outer edges of the five cells: (cell, direction)."""
    out = []
    for i,(x,y) in enumerate(MOV[n]):
        out.append((i, 1 if y else 3))
        if x == 10: out.append((i, 0))
    return out

def mutant(g, l):
    n,rot,ks,ex = parse(l); ks = list(ks); ex = list(ex)
    for _ in range(g.randint(1,3)):
        w = g.randrange(6)
        if w < 3: i = g.randrange(5); ks[i] = block(g, n, i)
        elif w == 3 and ex: ex.pop(g.randrange(len(ex)))
        else:
            a,d = g.choice(sides(n)); ex = [e for e in ex if e[:2] != (a,d)] + [(a,d,g.choice(['Exit','In(0)','In(1)']))]
    return f"({n}, 0) rot{g.randrange(256)} [{', '.join(ks)}] [{', '.join(f'({a}, {d}, {u})' for a,d,u in ex)}] |"

def fresh(g):
    n = g.choice('241'); ks = [block(g, n, i) for i in range(5)]; ex = {}
    for u in ['In(0)','In(1)','Exit'] + ['Exit']*g.randrange(3): ex[g.choice(sides(n))] = u
    return f"({n}, 0) rot{g.randrange(256)} [{', '.join(ks)}] [{', '.join(f'({a}, {d}, {u})' for (a,d),u in ex.items())}] |"

HEAD = cases.HEAD + '''def sound(d: B.Design) -> Bool:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, +ins, +outs, +grid}:
      +b = B.bounds(tiles)
      B.some_outlet(outs) && (B.inlets_ok(ins, tiles, b) && (B.outlets_ok(outs, tiles, b) && B.all_nodes(grid, tiles)))

def bits(ds: +List<B.Design>) -> +List<Nat>:
  match ds:
    case Nil{}:
      Nil{}
    case Con{+d, r}:
      +s = B.placed(d) && sound(d)
      Nat.add(M.ones(s), Nat.add(Nat.mul(2n, M.ones(s && Last.refuted(d))), Nat.mul(4n, M.ones(s && Last.starved(d))))) <> bits(r)

'''
if __name__ == '__main__':
    path, count, seed, out = sys.argv[1], int(sys.argv[2]), sys.argv[3], os.path.abspath(sys.argv[4]); g = random.Random(seed)
    base = cases.unique(path); seen = {}
    while len(seen) < count:
        l = fresh(g) if seed[0] == 'r' else mutant(g, g.choice(base)); us = re.findall(r'(In\(\d\)|Exit)', l)
        if 'Exit' in us and 'In(0)' in us and 'In(1)' in us: seen[l] = 1
    ls = list(seen); f = os.path.dirname(os.path.abspath(__file__)) + f'/mutants_{seed}.bend'; exe = out + '.exe'
    open(f,'w').write(HEAD + 'def main() -> +List<Nat>:\n  bits([' + ',\n    '.join(cases.changed(l, seed) for l in ls) + '])\n')
    r = subprocess.run([os.environ['BEND'], f, '-o', exe], capture_output=True, text=True); os.remove(f)
    if not os.path.exists(exe): sys.exit((r.stdout+r.stderr)[-2000:])
    r = subprocess.run([exe], capture_output=True, text=True); os.remove(exe)
    with open(out,'w') as o:
        for b,l in zip(map(int, re.findall(r'\d+', r.stdout)), ls): o.write(f'{b%2} {b//2%2} {b//4} {l}\n')
