# Writes model/SurgePairSteps.bend: what each visit does to the 6x4 with two smelters, in the short form of its state.
from pairlib import *
E5, A5 = dec(ENV), arg(ENV)
ABLE = "((Bool.not(late) || B.warm_of(t)) && Nat.is_lt(k, 20n)) && " + tup([f'Nat.is_le({NEED[X]}n, {STK[X]})' for X in LET] + ['Nat.is_le(0n, k)', 'True{}']).replace(', ', '@@') if 0 else None
def conj(xs):
    r = xs[-1]
    for x in reversed(xs[:-1]): r = f'({x} && {r})'
    return r
need = lambda i='': [f'Nat.is_le({NEED[X]}n, {STK[X]}{i})' for X in LET]
out = f'''def visit({E5}, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, {P}, i), {P}, t, i, w)

# Whether a smelter works: power (from the second tick on), room for the product, all four items.
def able(+late: Bool, +t: B.Tick, +k: Nat, +c: Nat, +a: Nat, +d: Nat, +s: Nat) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && Nat.is_lt(k, 20n)) && {conj(need() + ['Nat.is_le(0n, k)', 'True{}'])}

'''
for X, i, it, sp, fr, ro in BELTS:
    OP = 'On.Bt{b, low, nap}'; LN = f'On.lane({i}n, {fr}n, Game.{ro}{{}})'
    ro_ = f'G.roll(Li.load({it}n, b), nap, {sp}, M.one(), {P}, t, {LN}, {work(**{X: OP})})'
    mv = f'G.Moved{{Li.cell_of({it}n, v), {work(A="A2", B="B2", sold="sold2", **{X: OP})}}}'
    aft = work(A='A2', B='B2', sold='sold2', done=f'{i}n <> done', **{X: 'Se.bt(v)'})
    D = f'{E5}, {dec(WST, (X,))}'
    E0 = 'On.Bt{Li.P0{}, low, nap}'; E1 = 'On.Bt{Li.P0{}, M.one(), 1n+nap}'
    raw = f'G.Moved{{G.Belt{{G.Empty{{}}, M.one(), M.doze(_, nap)}}, {work(**{X: E0})}}}'
    H = '+low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}'
    ce = cells(**{X: E0})
    out += f'''# ---- Belt {i} ----

# A visit whose roll is known.
def rolls_{i}({D}, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +A2: Pa.Mx, +B2: Pa.Mx, +sold2: Nat, +h: {{{ro_} == {mv} : G.Moved}}) ->
    {{{vis(i, **{X: OP})} == {aft} : G.Work}}:
  %Equal.sym(G.Moved, {ro_}, {mv}, h) : {{G.settle({i}n, _) == {aft} : G.Work}}
  Se.bt_rest({i}n, v, {cells(A='A2', B='B2', **{X: OP})}, done, todo, sold2, {it}n)

def idle_{i}({D}, {H}, +g: {{Nat.is_eq(1n+nap, 60n) == False{{}} : Bool}}) -> {{{vis(i, **{X: E0})} == {work(**{X: E1, 'done': f'{i}n <> done'})} : G.Work}}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{{}}, h) : {{G.settle({i}n, {raw}) == {work(**{X: E1, 'done': f'{i}n <> done'})} : G.Work}}
  Se.quiet({i}n, G.Belt{{G.Empty{{}}, M.one(), 1n+nap}}, {ce}, done, todo, sold, g)

def sleep_{i}({D}, {H}, +g: {{Nat.is_eq(1n+nap, 60n) == True{{}} : Bool}}) -> {{{vis(i, **{X: E0})} == {work(**{X: E1, 'todo': 'M.swap(todo)'})} : G.Work}}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{{}}, h) : {{G.settle({i}n, {raw}) == {work(**{X: E1, 'todo': 'M.swap(todo)'})} : G.Work}}
  Se.gone({i}n, G.Belt{{G.Empty{{}}, M.one(), 1n+nap}}, {ce}, done, todo, sold, g)

'''
out += '# ---- The belts of the supply, and the blocks without an update ----\n\n'
D, DA = f'{E5}, {dec(WST)}', f'{A5}, {arg(WST)}'
for Y in LET:
    X, i = BARE[Y], BACK[Y]; T_ = f'Se.tire({X})'
    out += f'''def idle_{i}({D}, +g: {{Nat.is_eq({T_}, 60n) == False{{}} : Bool}}) -> {{{vis(i)} == {work(**{X: T_, 'done': f'{i}n <> done'})} : G.Work}}:
  Se.quiet({i}n, On.bare({T_}), {cells()}, done, todo, sold, g)

def sleep_{i}({D}, +g: {{Nat.is_eq({T_}, 60n) == True{{}} : Bool}}) -> {{{vis(i)} == {work(**{X: T_, 'todo': 'M.swap(todo)'})} : G.Work}}:
  Se.gone({i}n, On.bare({T_}), {cells()}, done, todo, sold, g)

'''
for i in (2, 3, 4, 5, 6, SINK):
    out += f'def still_{i}({D}) -> {{{vis(i)} == {work(done=f"{i}n <> done")} : G.Work}}:\n  {{==}}\n\n'
for i, me, L, co in (('0', 'A', 'a', 'ca'), ('1', 'B', 'b', 'cb')):
    N = f'Pa.near({co}, Pa.sides_{L}())'; k = 'k' + i
    ST4 = [f'{STK[X]}{i}' for X in LET]; LS = '[' + ', '.join(ST4 + [k]) + ']'
    PAID = [f'Nat.sub({STK[X]}{i}, {NEED[X]}n)' for X in LET]
    RD = f'able(late, t, {k}, {", ".join(ST4)})'
    cook = lambda r: f'G.cook({r}, Rs.surge_smelter(), {LS}, p{i}, tn{i}, Be.gain(tm), Be.full(tm), {P}, t, {i}n, {N}, {work()})'
    mv = lambda m, **k_: f'G.Moved{{Pa.mix({m}), {work(**k_)}}}'
    AF = f'M.lower(Be.after(tm, p{i}), Be.whole())'
    PO = f'M.lower((Be.after(tm, p{i}) - Be.full(tm) : U32), Be.whole())'
    heat = lambda c: f'G.heat({c}, Rs.surge_smelter(), {LS}, Be.after(tm, p{i}), Be.full(tm), tn{i}, {P}, t, {i}n, {N}, {work()})'
    EM = f'G.unload({P}, t, {i}n, {N}, tn{i}, G.only(4n, None{{}}), {work()})'
    CR = lambda got, kk: f'G.crafted({got}, Rs.surge_smelter(), [{", ".join(PAID + [kk])}], {PO}, tn{i}, {work()})'
    out += f'''# ---- Smelter {me} ----

# Its step without the offers from the store.
def cook_{L}({D}) -> G.Moved:
  {cook(RD)}

def rest_{L}({D}, +r: {{{RD} == False{{}} : Bool}}) -> {{cook_{L}({DA}) == {mv(mx(i))} : G.Moved}}:
  %Equal.sym(Bool, {RD}, False{{}}, r) : {{{cook('_')} == {mv(mx(i))} : G.Moved}}
  {{==}}

def work_{L}({D}, +r: {{{RD} == True{{}} : Bool}}, +e: {{U32.is_lt(Be.after(tm, p{i}), Be.full(tm)) == True{{}} : Bool}}) -> {{cook_{L}({DA}) == {mv(mx(i, **{'p'+i: AF}))} : G.Moved}}:
  %Equal.sym(Bool, {RD}, True{{}}, r) : {{{cook('_')} == {mv(mx(i, **{'p'+i: AF}))} : G.Moved}}
  %Equal.sym(Bool, U32.is_lt(Be.after(tm, p{i}), Be.full(tm)), True{{}}, e) : {{{heat('_')} == {mv(mx(i, **{'p'+i: AF}))} : G.Moved}}
  {{==}}

# The craft ends. got: what its offer to the neighbours gave.
def over_{L}({D}, +r: {{{RD} == True{{}} : Bool}}, +e: {{U32.is_lt(Be.after(tm, p{i}), Be.full(tm)) == False{{}} : Bool}}, +got: Maybe<&2, G.Sent>, +h: {{{EM} == got : Maybe<&2, G.Sent>}}) ->
    {{cook_{L}({DA}) == {CR('got', k)} : G.Moved}}:
  +Z = {{{CR('got', k)} : G.Moved}}
  %Equal.sym(Bool, {RD}, True{{}}, r) : {{{cook('_')} == Z : G.Moved}}
  %Equal.sym(Bool, U32.is_lt(Be.after(tm, p{i}), Be.full(tm)), False{{}}, e) : {{{heat('_')} == Z : G.Moved}}
  %Ta.sub_none({k}) : {{{heat('False{}')} == {CR('got', '_')} : G.Moved}}
  %h : {{{CR(EM, f'Nat.sub({k}, 0n)')} == {CR('_', f'Nat.sub({k}, 0n)')} : G.Moved}}
  {{==}}

# The whole visit: the step, then an offer from the store every fifth tick.
def visit_{L}({D}) -> {{{vis(i)} == G.settle({i}n, G.dump(B.fire_of(t), {P}, t, {i}n, {N}, cook_{L}({DA}))) : G.Work}}:
  {{==}}

'''
Mxx = lambda k: f'G.Moved{{Pa.mix(Pa.Mx{{c, a, d, s, {k}, p, tn}}), w}}'
DM = '+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +c: Nat, +a: Nat, +d: Nat, +s: Nat, +k: Nat, +p: U32, +tn: Nat, +w: G.Work'
UL = 'G.unload(parts, t, me, near, tn, G.only(4n, None{}), w)'
out += f'''# ---- Offers from the store ----

def no_dump(fire: Bool, {DM.replace('+k:', 'k:')}, +h: {{Bool.not(fire) || Nat.is_eq(k, 0n) == True{{}} : Bool}}) ->
    {{G.dump(fire, parts, t, me, near, {Mxx('k')}) == {Mxx('k')} : G.Moved}}:
  match fire k:
    case False{{}} k:
      {{==}}
    case True{{}} 0n:
      {{==}}
    case True{{}} 1n++i:
      Empty.absurd({{G.dump(True{{}}, parts, t, me, near, {Mxx('1n+i')}) == {Mxx('1n+i')} : G.Moved}}, M.clash(h))

def dumps({DM}, +got: Maybe<&2, G.Sent>, +h: {{{UL} == got : Maybe<&2, G.Sent>}}) ->
    {{G.dump(True{{}}, parts, t, me, near, {Mxx('1n+k')}) == G.dumped(got, Rs.surge_smelter(), [c, a, d, s, 1n+k], p, tn, w) : G.Moved}}:
  %h : {{G.dumped({UL}, Rs.surge_smelter(), [c, a, d, s, 1n+k], p, tn, w) == G.dumped(_, Rs.surge_smelter(), [c, a, d, s, 1n+k], p, tn, w) : G.Moved}}
  {{==}}
'''
if __name__ == '__main__': write('SurgePairSteps', '''
# What each visit does to the 6x4 of SurgePair.bend, in the short form of its state.
# Written by explore/surge/gen/gen_pairsteps.py.''', out, tmpl=False)
