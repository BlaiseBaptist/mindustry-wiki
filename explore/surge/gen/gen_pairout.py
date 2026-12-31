# Writes model/SurgePairOut.bend: the surge alloy of the two smelters goes through the gates to the belt behind them, if that takes it.
from pairlib import *
src = open(f'{HERE}/pyra_pairout.src').read()      # the parts of pyratite's file that name no print
BB = {'C': 'cb', 'L': 'lb', 'I': 'ib', 'S': 'sb', 'O': 'vb'}
BTL = [(x, t) for b in BB.values() for x, t in ((b + '_', 'Li.Pos'), (b + 'w', 'U32'), (b + 'n', 'Nat'))]
BO = {X: f'On.Bt{{{b}_, {b}w, {b}n}}' for X, b in BB.items()}
ALLL = ENV + MX + BTL + NP + LISTS; ALL, ALLA = dec(ALLL), arg(ALLL)
W7 = lambda P, CE: f'G.wants({P}, {CE}, B.plain(1n), G.only(4n, None{{}}), B.Way{{7n, Game.South{{}}}})'
w = work(**BO); CE = cells(**BO); w2 = work(**{**BO, 'O': 'On.Bt{Li.push(vb_), vbw, 0n}', 'todo': 'M.wake(Nat.is_eq(vbn, 60n), 11n, todo)'})
OF = 'G.only(4n, None{})'; FL = 'B.Sides{False{}, False{}, False{}, False{}}'
BIN = 'G.belt_in(U32.is_le(M.gap(), vbw) && True{}, Li.load(4n, vb_), 4n, 0, vbw)'
IN = 'G.Belt{Li.load(4n, Li.push(vb_)), vbw, 0n}'
N4 = 'Pa.four(Some{1n}, Some{9n}, Some{5n}, Some{0n})'; N5 = 'Pa.four(Some{4n}, Some{11n}, Some{6n}, Some{0n})'
out = src + f'''def and_no(a: Bool) -> {{(a && False{{}}) == False{{}} : Bool}}:
  match a:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

# The armored conveyor takes nothing from a smelter.
def armored({ALL}) -> {{{W7(P, CE)} == None{{}} : Maybe<&2, Nat>}}:
  %Equal.sym(Bool, U32.is_lt(375809632, ibw) && False{{}}, False{{}}, and_no(U32.is_lt(375809632, ibw))) : {{G.first_taken(G.taken(G.belt_in(_, Li.load(2n, ib_), 4n, 268435456, ibw)), 4n, u => None{{}}) == None{{}} : Maybe<&2, Nat>}}
  {{==}}

'''
plan5 = lambda t: f'B.plan(B.Sort{{}}, False{{}}, Game.West{{}}, False{{}}, G.taken({t}), False{{}}, {FL})'
for i, L, codes, dr in ((0, 'a', 'ca', 'North'), (1, 'b', 'cb', 'West')):
    me = f'B.plain({i}n)'
    plan4 = lambda t: (f'B.plan(B.Over{{}}, False{{}}, Game.North{{}}, False{{}}, False{{}}, B.going({plan5(t)}), {FL})' if i == 0 else f'B.plan(B.Over{{}}, False{{}}, Game.West{{}}, B.going({plan5(t)}), False{{}}, False{{}}, {FL})')
    HAND = f'G.hand(3n, {P}, t, Some{{4n}}, List.get(&2, G.Part, {P}, 4n), List.get(&2, G.Cell, {CE}, 4n), Game.{dr}{{}}, {me}, 4n, {w})'
    def PASS(n, kind, near, d, f, pk, fuel):
        tg = f'B.target({near}, {pk})'; v = f'G.flip(Some{{{n}n}}, {pk}, {FL}, {w})'
        return f'G.hand({fuel}n, {P}, t, {tg}, G.part_at({P}, {tg}), G.cell_at(G.cells_of({v}), {tg}), B.heading({pk}, Game.{d}{{}}), B.onward(Some{{{n}n}}, B.{kind}{{}}, {f}), 4n, {v})'
    f5 = f'B.onward(Some{{4n}}, B.Over{{}}, {me})'
    SC = f'G.scan(Pa.near({codes}, Pa.sides_{L}()), tu, {P}, {CE}, {me}, {OF})'
    ways = [1, 2, 4, 5, 6] if i == 0 else [0, 2, 3, 4, 7]; at = ways.index(4)
    evs = lambda one: tup([one if q == at else f'armored({ALLA})' if ways[q] == 7 else '{==}' for q in range(5)] + ['Unit{}'])
    RW = lambda to, m: f'  %Equal.sym(Maybe<&2, G.Cell>, {BIN}, {to}, belt_open(vb_, vbw, {"True{}" if "Some" in to else "False{}"}, e)) : {m}\n'
    WN_ = f'G.wants({P}, {CE}, {me}, {OF}, B.Way{{4n, Game.{dr}{{}}}})'
    out += f'''# ---- Smelter {L.upper()} ----

# The gates take it if the belt behind does.
def gate_{L}(c: Bool, {ALL}, +e: {{Li.takes(vb_, vbw) == c : Bool}}) -> {{{WN_} == found_or(c) : Maybe<&2, Nat>}}:
  match c:
    case True{{}}:
    {RW(f'Some{{{IN}}}', f"{{G.first_taken(B.going({plan4('_')}), 4n, u => None{{}}) == Some{{4n}} : Maybe<&2, Nat>}}")}      {{==}}
    case False{{}}:
    {RW('None{}', f"{{G.first_taken(B.going({plan4('_')}), 4n, u => None{{}}) == None{{}} : Maybe<&2, Nat>}}")}      {{==}}

def hand_{L}({ALL}, +e: {{Li.takes(vb_, vbw) == True{{}} : Bool}}) -> {{{HAND} == {w2} : G.Work}}:
{RW(f'Some{{{IN}}}', f"{{{PASS(4, 'Over', N4, dr, me, plan4('_'), 2)} == {w2} : G.Work}}")}{RW(f'Some{{{IN}}}', f"{{{PASS(5, 'Sort', N5, 'West', f5, plan5('_'), 1)} == {w2} : G.Work}}")}{RW(f'Some{{{IN}}}', f"{{G.stored(_, Nat.is_eq(vbn, 60n), Some{{11n}}, {w}) == {w2} : G.Work}}")}  {{==}}

def gives_{L}.at(+i: Nat, +tu: Nat, {ALL}, +e: {{Li.takes(vb_, vbw) == True{{}} : Bool}}, +h: {{{SC} == Some{{G.Found{{i, 4n, Game.{dr}{{}}, 4n}}}} : Maybe<&2, G.Found>}}) -> {{G.emit({SC}, {P}, t, {me}, {w}) == Some{{G.Sent{{1n+i, 4n, {w2}}}}} : Maybe<&2, G.Sent>}}:
  %Equal.sym(Maybe<&2, G.Found>, {SC}, Some{{G.Found{{i, 4n, Game.{dr}{{}}, 4n}}}}, h) : {{G.emit(_, {P}, t, {me}, {w}) == Some{{G.Sent{{1n+i, 4n, {w2}}}}} : Maybe<&2, G.Sent>}}
  Equal.cong(G.Work, Maybe<&2, G.Sent>, v => Some{{G.Sent{{1n+i, 4n, v}}}}, {HAND}, {w2}, hand_{L}({ALLA}, e))

def gives_{L}.go(+tu: Nat, {ALL}, +e: {{Li.takes(vb_, vbw) == True{{}} : Bool}}, f: Ou.Finds({SC}, 4n, Game.{dr}{{}}, 4n)) -> Gone({w}, {w2}, True{{}}, G.emit({SC}, {P}, t, {me}, {w})):
  (+i, +h) = f
  (1n+i, gives_{L}.at(i, tu, {ALLA}, e, h))

# What the smelter's offer does.
def gives_{L}(c: Bool, +tu: Nat, {ALL}, +e: {{Li.takes(vb_, vbw) == c : Bool}}) -> Gone({w}, {w2}, c, G.emit({SC}, {P}, t, {me}, {w})):
  match c:
    case True{{}}:
      +g = {{gate_{L}(True{{}}, {ALLA}, e) : {{{WN_} == Some{{4n}} : Maybe<&2, Nat>}}}}
      gives_{L}.go(tu, {ALLA}, e, Ou.scan_finds({codes}, Pa.sides_{L}(), tu, {P}, {CE}, {me}, {OF}, 4n, Game.{dr}{{}}, 4n, {evs('({==}, g)')}, {{==}}))
    case False{{}}:
      +g = {{gate_{L}(False{{}}, {ALLA}, e) : {{{WN_} == None{{}} : Maybe<&2, Nat>}}}}
      %Equal.sym(Maybe<&2, G.Found>, {SC}, None{{}}, scan_none({codes}, Pa.sides_{L}(), tu, {P}, {CE}, {me}, {OF}, Game.{dr}{{}}, 4n, {evs('g')}, {evs('g')})) : {{G.emit(_, {P}, t, {me}, {w}) == None{{}} : Maybe<&2, G.Sent>}}
      {{==}}

'''
if __name__ == '__main__': write('SurgePairOut', '''
# What the smelters of the 6x4 of SurgePair.bend do with their surge alloy: it goes through
# the gate and the sorter for lead to the belt outside if that takes it, else nowhere, in
# every order of the neighbours. Written by explore/surge/gen/gen_pairout.py.''', out, tmpl=False)
