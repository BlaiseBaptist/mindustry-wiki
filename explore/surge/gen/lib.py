# Names used by all generators of the one-machine proof. Blocks of the 5x3 print, in the order of its tiles:
# 0 smelter, 1 to 4 the conveyors that bring copper, lead, titanium and silicon (items 0 to 3), 5 the outlet
# belt, 6 the node, 7 to 10 the belts that the supply stands on, 11 the sink. Item 4 is surge alloy.
import os
HERE = os.path.dirname(os.path.abspath(__file__))
I = (1, 2, 3, 4)
NEED = {1: 3, 2: 4, 3: 2, 4: 3}; ROT = {1: 'East', 2: 'East', 3: 'West', 4: 'West'}; BACK = {i: 6 + i for i in I}
def names(d):
    import re
    return re.findall(r'(?:^|, )\+?(\w+):', d)
def each(f, sep=', ', js=I): return sep.join(f(i) for i in js)
def L(p, js=I): return [f'{p}{i}' for i in js]
def nat(ns): return ', '.join(f'+{n}: Nat' for n in ns)
def nest(xs, op='M.Both'):
    """op(x0, op(x1, .. xn)); op '' makes a tuple."""
    s = xs[-1]
    for x in reversed(xs[:-1]): s = f'{op}({x}, {s})'
    return s
AS, BS, XS = L('a'), L('B'), L('x')
MX = nat(AS) + ', +p: U32, +tn: Nat'; MXA = ', '.join(AS) + ', p, tn'
ENV = '+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick'; ENVA = 'tm, late, codes, t'
def mx(**k): return 'On.Mx{' + ', '.join(k.get(n, n) for n in AS + ['p', 'tn']) + '}'
def cells(**k): return f"On.cells({k.get('M') or mx(**k)}, " + ', '.join(k.get(n, n) for n in BS + ['O'] + XS) + ')'
def work(**k): return f"On.work({k.get('M') or mx(**k)}, " + ', '.join(k.get(n, n) for n in BS + ['O'] + XS + ['done', 'todo', 'sold']) + ')'
def bdec(skip=(), pre=''): return ', '.join(f'{pre}+{b}: On.Bt' for b in BS + ['O'] if b not in skip)
def barg(skip=()): return ', '.join(b for b in BS + ['O'] if b not in skip)
def lane(i): return f'On.lane({i}n, 11n, Game.East{{}})' if i == 5 else f'On.lane({i}n, 0n, Game.{ROT[i]}{{}})'
def item(i): return 4 if i == 5 else i - 1
def name(i): return 'O' if i == 5 else f'B{i}'
def write(n, s): open(f'{HERE}/src_bend/{n}.bend', 'w').write(s)
def imports(*ms):
    T = dict(S='AnySupply', A='Arith', B='Blocks', Game='Game', G='GenBlocks', L='GenLaw', Rs='GenRecipes', M='Machine', R='Rate', T='Timing', Lu='Luck', P='Ports', U='GenUp',
             Li='PyraLine', Ta='PyraTable', Su='PyraSums', In='PyraIn', Tu='PyraTurns', Cr='PyraCredit', Oc='PyraOrder', Ou='PyraOut', Sf='SurgeSoft', Be='SurgeBeat', On='SurgeOne', Or='SurgeOrder',
             Se='SurgeSteps', Iv='SurgeInv', Lo='SurgeLoop', Bl='SurgeBelts', B2='SurgeBelts2', Sl2='SurgeStill', Ex='SurgeExit', Co='SurgeCook', Ov='SurgeOver', Fe='SurgeFeed', Fi='SurgeFill', Tk='SurgeTick', Wh='SurgeWhole', Ne='SurgeNext', Ru='SurgeRuns', St='SurgeStart', C='SurgeClose', Sl='PyraSlow', Tl='PyraLast')
    return 'import Base\n' + ''.join(f'import ./{T[m]}.bend as {m}\n' for m in sorted(ms, key=lambda m: T[m]))
