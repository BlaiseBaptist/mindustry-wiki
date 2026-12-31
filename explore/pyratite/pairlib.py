# Names shared by the generators of the two-mixer files.
MX = [(n + i, t) for i in '01' for n, t in (('a','Nat'),('s','Nat'),('c','Nat'),('k','Nat'),('p','U32'),('tn','Nat'))]
BTS = [('L','On.Bt'),('S','On.Bt'),('C','On.Bt'),('O','On.Bt')]
NP = [('x','Nat'),('y','Nat'),('z','Nat')]
LISTS = [('done','+List<Nat>'),('todo','+List<Nat>'),('sold','Nat')]
WST = MX + BTS + NP + LISTS
ENV = [('tm','M.Timing'),('late','Bool'),('ca','+List<Nat>'),('cb','+List<Nat>'),('t','B.Tick')]
P = 'Pa.parts(tm, late, ca, cb)'
def dec(l, skip=()): return ', '.join(f'+{n}: {t}' for n, t in l if n not in skip)
def arg(l, skip=(), **k): return ', '.join(k.get(n, n) for n, _ in l if n not in skip)
def mx(i, **k): return 'Pa.Mx{%s}' % ', '.join(k.get(n + i, n + i) for n in ('a','s','c','k','p','tn'))
def work(**k):
    g = lambda n: k.get(n, n)
    return f"Pa.work({k.get('A', mx('0', **k))}, {k.get('B', mx('1', **k))}, {', '.join(g(n) for n in ('L','S','C','O','x','y','z','done','todo','sold'))})"
def cells(**k):
    g = lambda n: k.get(n, n)
    return f"Pa.cells({k.get('A', mx('0', **k))}, {k.get('B', mx('1', **k))}, {', '.join(g(n) for n in ('L','S','C','O','x','y','z'))})"
def vis(i, **k): return f'visit(tm, late, ca, cb, t, {i}n, {work(**k)})'
# letter, block, item, speed, front, direction
BELTS = [('L',6,0,'On.quick()',3,'South'),('S',7,1,'On.quick()',4,'South'),('C',8,2,'On.quick()',3,'East'),('O',9,3,'On.slow()',13,'South')]
IMP = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraPair.bend as Pa
import ./PyraSteps.bend as Se
import ./Timing.bend as T
'''
