# Writes model/BlastChainPlant.bend: the 4x3 as a short machine, and what each belt can hand over.
from names import *
F4 = 'B.Sides{False{}, False{}, False{}, False{}}'
def four(e, n, w, s): return f'On.four(Some{{{e}n}}, Some{{{n}n}}, Some{{{w}n}}, Some{{{s}n}})'
G2, G4 = four(3, 7, 6, 0), four(9, 8, 5, 1)
RC = {'P': 'Rs.pyratite_mixer_in_blast_from_coal()', 'B': 'Rs.blast_mixer_in_blast_from_coal()'}
track = lambda sp, rot, fr, al='False': f'G.Track{{{sp}, False{{}}, Game.{rot}{{}}, Some{{{fr}n}}, {al}{{}}}}'
s = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./Timing.bend as T

# The 4x3 that makes blast compound with its own pyratite, on the tick model of
# GenBlocks.bend.
#
#     I C N D      I  inverted sorter for coal: coal from the west, lead from the north
#     P P B B      C  conveyor pointing south: sand from the north
#     P P B B      D  sorter for spore pods: they come from the north, blast compound leaves east
#                  N  power node.  P  pyratite mixer.  B  blast mixer
#
# Blocks: 0 P, 1 B, 2 I, 3 C, 4 D, 5 N; outside 6, 7 and 8 the titanium belts for coal, lead
# and spore pods, 9 the outlet belt, 10 to 13 the belts that the supply stands on, 14 the sink.
# Items: 0 lead, 1 sand, 2 coal, 3 spore pod, 4 blast compound, 5 pyratite.
# Belts in short (On.Bt) are those of PyraOne.bend. Written by explore/blast/chain/gen_plant.py.

# P: lead, sand, coal, pyratite that waits, the craft's progress, the turn.
type Mp is Data:
  Mp{a: Nat, s: Nat, c: Nat, y: Nat, p: U32, tn: Nat}

# B: spore pods, pyratite.
type Mb is Data:
  Mb{d: Nat, e: Nat, p: U32, tn: Nat}

def mix_p(x: Mp) -> G.Cell:
  match x:
    case Mp{a, s, c, y, p, tn}:
      G.Craft{''' + RC['P'] + ''', [a, s, c, 0n, 0n, y], p, tn}

def mix_b(x: Mb) -> G.Cell:
  match x:
    case Mb{d, e, p, tn}:
      G.Craft{''' + RC['B'] + ''', [0n, 0n, 0n, d, 0n, e], p, tn}

def still() -> G.Cell:
  G.Flips{False{}, False{}, False{}, False{}}

'''
BTD = ', '.join(f'{k}: On.Bt' for k in BELTS) + ', ' + ', '.join(f'{x}: Nat' for x in BARE); BTA = ', '.join(list(BELTS) + BARE)
bl = {i: f'On.belt({it}n, {k})' for k, (i, it, *_) in BLOCK.items()}
s += f'''def cells(mp: Mp, mb: Mb, {BTD}) -> +List<G.Cell>:
  [mix_p(mp), mix_b(mb), still(), {bl[3]}, still(), G.Still{{}}, {bl[6]}, {bl[7]}, {bl[8]}, {bl[9]}, On.bare(x0), On.bare(x1), On.bare(x2), On.bare(x3), G.Still{{}}]

def work(mp: Mp, mb: Mb, {BTD}, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{{cells(mp, mb, {BTA}), done, todo, sold, False{{}}, False{{}}}}

# late, gain, full: the timing's craft clock. nearP, nearB: the mixers' neighbours in the order of the luck.
def parts(late: Bool, +gain: U32, +full: U32, nearP: +List<B.Way>, nearB: +List<B.Way>) -> +List<G.Part>:
  +l = {{late : Bool}}
  [G.Oven{{True{{}}, l, gain, full, nearP}},
   G.Oven{{True{{}}, l, gain, full, nearB}},
   G.Gate{{B.Invert{{}}, Some{{2n}}, {G2}}},
   {track('On.slow()', 'South', 0)},
   G.Gate{{B.Sort{{}}, Some{{3n}}, {G4}}},
   G.Fixed{{}},
   {track('On.quick()', 'East', 2)},
   {track('On.quick()', 'South', 2)},
   {track('On.quick()', 'South', 4)},
   {track('On.slow()', 'East', 14)},
   {track('On.slow()', 'East', 6, 'True')},
   {track('On.slow()', 'South', 7, 'True')},
   {track('On.slow()', 'South', 3, 'True')},
   {track('On.slow()', 'South', 8, 'True')},
   G.Sink{{4n}}]

# ---- What the mixers take from the belts ----

'''
ENVP = '+late: Bool, +gain: U32, +full: U32, +nearP: +List<B.Way>, +nearB: +List<B.Way>, +t: B.Tick'; P = 'Pl.parts(late, gain, full, nearP, nearB)'
def craft(X):
    h = {'s': 's', 'c': 'c', 'a': 'a', 'd': 'd'}; h[X] = '1n+' + X
    if X == 'd': return f"G.Craft{{{RC['B']}, [0n, 0n, 0n, {h['d']}, 0n, e], pB, tB}}"
    return f"G.Craft{{{RC['P']}, [{h['a']}, {h['s']}, {h['c']}, 0n, 0n, y], pP, tP}}"
MW = 'Maybe<&2, G.Work>'
for k in 'SKLD':
    i, it, fr, rot, h = BLOCK[k]; to = 1 if k == 'D' else 0
    kw = {'L': 'On.Bt{lb, ll, ln}'} if k == 'K' else {}
    dcl = BT.replace('+L: On.Bt', '+lb: Li.Pos, +ll: U32, +ln: Nat') if k == 'K' else BT
    W = work(**kw); W2 = work(**{**kw, h: '1n+' + h}); FROM = f'B.From{{{i}n, True{{}}, False{{}}, False{{}}, False{{}}, False{{}}}}'
    off = f'Li.offer({it}n, {P}, t, On.lane({i}n, {fr}n, Game.{rot}{{}}), {W})'
    gd = lambda x: f'G.guard({x}, {craft(h)})'
    s += f'''def offer_{k}(room: Bool, {MIX}, {dcl}, {XS}, {ENVP}, {LISTS}, +ee: {{Nat.is_lt({h}, 10n) == room : Bool}}) ->
    {{{off} == On.gave(room, {W2}) : {MW}}}:
  match room:
'''
    sto = f'{{Some{{G.stored({gd("_")}, False{{}}, Some{{{to}n}}, {W})}} == Some{{{W2}}} : {MW}}}'
    if k == 'S':
        for r in ('True', 'False'):
            s += f'''    case {r}{{}}:
      %Equal.sym(Bool, Nat.is_lt({h}, 10n), {r}{{}}, ee) :
        {{G.sent(G.taken({gd('_')}), {P}, t, Some{{0n}}, Game.{rot}{{}}, {FROM}, {it}n, {W}) == {'Some{' + W2 + '}' if r == 'True' else 'None{}'} : {MW}}}
''' + (f'''      %Equal.sym(Bool, Nat.is_lt({h}, 10n), True{{}}, ee) :
        {sto}
''' if r == 'True' else '') + '      {==}\n'
    else:
        gate, kind, st, near = (4, 'B.Sort{}', 3, G4) if k == 'D' else (2, 'B.Invert{}', 2, G2)
        go = lambda ok: ('B.Go{Game.South{}, None{}}' if ok else 'B.Stay{}')
        tk = f'G.taken({gd("_")})'
        plan = f'B.split(Game.South{{}}, {tk}, Game.North{{}}, False{{}}, Game.East{{}}, False{{}})' if k == 'K' else f'B.or_front(B.Stay{{}}, {tk}, Game.South{{}})'
        gg = lambda ok: f"Ga.gate_gives({F4}, {go(ok)}, {P}, t, {gate}n, {kind}, Some{{{st}n}}, {near}, Game.{rot}{{}}, {FROM}, {it}n, {W}, (%Equal.sym(Bool, Nat.is_lt({h}, 10n), {ok}{{}}, ee) : {{{plan} == {go(ok)} : B.Pick}}; {{==}}), {{==}}, {{==}}, {{==}})".replace(go('False'), go(ok))
        T_, N_ = gg(True), gg(False).replace(go(True), go(False))
        s += f'''    case True{{}}:
      %Equal.sym({MW}, {off}, Ga.via({go(True)}, {P}, t, {gate}n, {kind}, {near}, {F4}, Game.{rot}{{}}, {FROM}, {it}n, {W}), {T_}) :
        {{_ == Some{{{W2}}} : {MW}}}
      %Equal.sym(Bool, Nat.is_lt({h}, 10n), True{{}}, ee) :
        {sto}
      {{==}}
    case False{{}}:
      {N_}
'''
    s += '\n'
write('BlastChainPlant', s, 'Pl')
