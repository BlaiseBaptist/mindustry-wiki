# Writes model/ChainGlassPlant.bend: the 4x2 as a short machine, and what each inlet belt can hand over.
from names import *
F4 = 'B.Sides{False{}, False{}, False{}, False{}}'
track = lambda sp, rot, fr, al='False': f'G.Track{{{sp}, False{{}}, Game.{rot}{{}}, Some{{{fr}n}}, {al}{{}}}}'
s = f'''# P: scrap, sand that waits, the craft's progress, the turn.
type Mp is Data:
  Mp{{q: Nat, y: Nat, p: U32, tn: Nat}}

# B: lead, sand.
type Mb is Data:
  Mb{{a: Nat, e: Nat, p: U32, tn: Nat}}

def mix_p(x: Mp) -> G.Cell:
  match x:
    case Mp{{q, y, p, tn}}:
      G.Craft{{{KP}, {HP()}, p, tn}}

def mix_b(x: Mb) -> G.Cell:
  match x:
    case Mb{{a, e, p, tn}}:
      G.Craft{{{KB}, {HB()}, p, tn}}

def still() -> G.Cell:
  G.Flips{{False{{}}, False{{}}, False{{}}, False{{}}}}

'''
BTD = ', '.join(f'{k}: On.Bt' for k in BELTS) + ', ' + ', '.join(f'{x}: Nat' for x in BARE); BTA = ', '.join(list(BELTS) + BARE)
def cell(i):
    b = TILES[i][0]
    for k, v in BLOCK.items():
        if v[0] == i: return f'On.belt({v[1]}n, {k})'
    for x, j in BACK.items():
        if j == i: return f'On.bare({x})'
    return 'mix_p(mp)' if i == 0 else 'mix_b(mb)' if i == 1 else 'still()' if b in ('Inverted{}', 'Sorter{}') else 'G.Still{}'
def part(i):
    b, x, y, _, rot, it, l = TILES[i]
    for k, v in BLOCK.items():
        if v[0] == i: return track(SPEED[k], rot, v[2])
    for x, j in BACK.items():
        if j == i: k = list(FEEDS)[list(BACK).index(x)]; return track('On.slow()', rot, BLOCK[k][0], 'True')
    if i < 2: return f'G.Oven{{True{{}}, l, {["gP, fP, nearP", "gB, fB, nearB"][i]}}}'
    if b in ('Inverted{}', 'Sorter{}'): return f'G.Gate{{B.{"Invert" if b[0] == "I" else "Sort"}{{}}, Some{{{it}n}}, {near4(i)}}}'
    return 'G.Fixed{}' if b == 'Node{}' else f'G.Sink{{{GOAL}n}}'
s += f'''def cells(mp: Mp, mb: Mb, {BTD}) -> +List<G.Cell>:
  [{', '.join(cell(i) for i in range(NBL))}]

def work(mp: Mp, mb: Mb, {BTD}, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{{cells(mp, mb, {BTA}), done, todo, sold, False{{}}, False{{}}}}

# late; gP, fP and gB, fB: the clocks of P and B for the timing. nearP, nearB: their neighbours in the order of the luck.
def parts(late: Bool, gP: U32, fP: U32, gB: U32, fB: U32, nearP: +List<B.Way>, nearB: +List<B.Way>) -> +List<G.Part>:
  +l = {{late : Bool}}
  [{(chr(44) + chr(10) + '   ').join(part(i) for i in range(NBL))}]

# ---- What the machines take from the belts ----

'''
ENVP = '+late: Bool, +gP: U32, +fP: U32, +gB: U32, +fB: U32, +nearP: +List<B.Way>, +nearB: +List<B.Way>, +t: B.Tick'; P = 'Pl.parts(late, gP, fP, gB, fB, nearP, nearB)'
MW = 'Maybe<&2, G.Work>'
for k, to in FEEDS.items():
    i, it, fr, rot, h = BLOCK[k]; W = work(); W2 = work(**{h: '1n+' + h}); FROM = f'B.From{{{i}n, True{{}}, False{{}}, False{{}}, False{{}}, False{{}}}}'
    craft = f"G.Craft{{{KP}, {HP(q='1n+q')}, pP, tP}}" if to == 0 else f"G.Craft{{{KB}, {HB(a='1n+a')}, pB, tB}}"
    gd = lambda x: f'G.guard({x}, {craft})'
    off = f'Li.offer({it}n, {P}, t, On.lane({i}n, {fr}n, Game.{rot}{{}}), {W})'
    kind, st, near = 'B.Invert{}' if TILES[fr][0][0] == 'I' else 'B.Sort{}', TILES[fr][5], near4(fr)
    R_ = f'Game.{rot}{{}}'; plan = f'B.or_front(B.Stay{{}}, G.taken({gd("_")}), {R_})'
    go = lambda ok: f'B.Go{{{R_}, None{{}}}}' if ok == 'True' else 'B.Stay{}'
    gg = lambda ok: f"Ga.gate_gives({F4}, {go(ok)}, {P}, t, {fr}n, {kind}, Some{{{st}n}}, {near}, {R_}, {FROM}, {it}n, {W}, (%Equal.sym(Bool, Nat.is_lt({h}, 10n), {ok}{{}}, ee) : {{{plan} == {go(ok)} : B.Pick}}; {{==}}), {{==}}, {{==}}, {{==}})"
    s += f'''def offer_{k}(room: Bool, {MIX}, {BT}, {XS}, {ENVP}, {LISTS}, +ee: {{Nat.is_lt({h}, 10n) == room : Bool}}) ->
    {{{off} == On.gave(room, {W2}) : {MW}}}:
  match room:
    case True{{}}:
      %Equal.sym({MW}, {off}, Ga.via({go('True')}, {P}, t, {fr}n, {kind}, {near}, {F4}, {R_}, {FROM}, {it}n, {W}), {gg('True')}) :
        {{_ == Some{{{W2}}} : {MW}}}
      %Equal.sym(Bool, Nat.is_lt({h}, 10n), True{{}}, ee) :
        {{Some{{G.stored({gd("_")}, False{{}}, Some{{{to}n}}, {W})}} == Some{{{W2}}} : {MW}}}
      {{==}}
    case False{{}}:
      {gg('False')}

'''
if __name__ == '__main__':
    write(F_ + 'Plant', '''The 4x2 that makes metaglass from lead and scrap, on the tick model of GenBlocks.bend.

    P B B N      P  pulverizer.  B  kiln.  N  power node
    I B B D      I  inverted sorter for lead: scrap comes from the south, metaglass leaves west
                 D  sorter for lead, which comes from the east

Blocks: 0 P, 1 B, 2 I, 3 D, 4 N; outside 5 and 6 the titanium belts for scrap and lead, 7 the
outlet belt, 8 and 9 the belts that the supply stands on, 10 the sink.
Items: 0 lead, 1 metaglass, 2 sand, 3 scrap. Belts in short (On.Bt) are those of PyraOne.bend.
Written by explore/chains2/gen/gen_plant.py.''', s, 'Pl')
