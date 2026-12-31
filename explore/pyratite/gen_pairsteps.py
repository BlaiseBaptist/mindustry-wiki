# Writes model/PyraPairSteps.bend: what each visit does to the 4x3 with two mixers, in the short form of its state.
from pairlib import *
E5, A5 = dec(ENV), arg(ENV)
out = IMP + '''import ./PyraTable.bend as Ta

# What each visit does to the 4x3 of PyraPair.bend, in the short form of its state.
# Written by explore/pyratite/gen_pairsteps.py.

def visit(%s, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, %s, i), %s, t, i, w)

# Whether a mixer works: power (from the second tick on), room for the product, all three items.
def able(+late: Bool, +t: B.Tick, +k: Nat, +a: Nat, +s: Nat, +c: Nat) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && Nat.is_lt(k, 10n)) && (Nat.is_le(2n, a) && (Nat.is_le(2n, s) && (Nat.is_le(1n, c) && (Nat.is_le(0n, k) && True{}))))

''' % (E5, P, P)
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
for X, i in (('x', 10), ('y', 11), ('z', 12)):
    T_ = f'Se.tire({X})'
    out += f'''def idle_{i}({D}, +g: {{Nat.is_eq({T_}, 60n) == False{{}} : Bool}}) -> {{{vis(i)} == {work(**{X: T_, 'done': f'{i}n <> done'})} : G.Work}}:
  Se.quiet({i}n, On.bare({T_}), {cells()}, done, todo, sold, g)

def sleep_{i}({D}, +g: {{Nat.is_eq({T_}, 60n) == True{{}} : Bool}}) -> {{{vis(i)} == {work(**{X: T_, 'todo': 'M.swap(todo)'})} : G.Work}}:
  Se.gone({i}n, On.bare({T_}), {cells()}, done, todo, sold, g)

'''
for i in (2, 3, 4, 5, 13):
    out += f'def still_{i}({D}) -> {{{vis(i)} == {work(done=f"{i}n <> done")} : G.Work}}:\n  {{==}}\n\n'
for i, me, L, co in (('0', 'A', 'a', 'ca'), ('1', 'B', 'b', 'cb')):
    N = f'Pa.near({co}, Pa.sides_{L}())'
    RD = f'able(late, t, k{i}, a{i}, s{i}, c{i})'
    cook = lambda r: f'G.cook({r}, Rs.pyratite_mixer(), [a{i}, s{i}, c{i}, k{i}], p{i}, tn{i}, Be.gain(tm), Be.full(tm), {P}, t, {i}n, {N}, {work()})'
    mv = lambda m, **k: f'G.Moved{{Pa.mix({m}), {work(**k)}}}'
    AF = 'M.lower(Be.after(tm, p%s), Be.whole())' % i
    PO = 'M.lower((Be.after(tm, p%s) - Be.full(tm) : U32), Be.whole())' % i
    heat = lambda c: f'G.heat({c}, Rs.pyratite_mixer(), [a{i}, s{i}, c{i}, k{i}], Be.after(tm, p{i}), Be.full(tm), tn{i}, {P}, t, {i}n, {N}, {work()})'
    done_ = f'Pa.Mx{{Nat.sub(a{i}, 2n), Nat.sub(s{i}, 2n), Nat.sub(c{i}, 1n), KK, {PO}, TT}}'
    EM = lambda k: f'G.unload({P}, t, {i}n, {N}, tn{i}, G.only(3n, None{{}}), {work(**k)})'
    out += f'''# ---- Mixer {me} ----

# Its step without the offers from the store. rd: power, all three items and room.
def cook_{L}({D}) -> G.Moved:
  G.cook({RD}, Rs.pyratite_mixer(), [a{i}, s{i}, c{i}, k{i}], p{i}, tn{i}, Be.gain(tm), Be.full(tm), {P}, t, {i}n, {N}, {work()})

def rest_{L}({D}, +r: {{{RD} == False{{}} : Bool}}) -> {{cook_{L}({DA}) == {mv(mx(i))} : G.Moved}}:
  %Equal.sym(Bool, {RD}, False{{}}, r) : {{{cook('_')} == {mv(mx(i))} : G.Moved}}
  {{==}}

def work_{L}({D}, +r: {{{RD} == True{{}} : Bool}}, +e: {{U32.is_lt(Be.after(tm, p{i}), Be.full(tm)) == True{{}} : Bool}}) -> {{cook_{L}({DA}) == {mv(mx(i, **{'p'+i: AF}))} : G.Moved}}:
  %Equal.sym(Bool, {RD}, True{{}}, r) : {{{cook('_')} == {mv(mx(i, **{'p'+i: AF}))} : G.Moved}}
  %Equal.sym(Bool, U32.is_lt(Be.after(tm, p{i}), Be.full(tm)), True{{}}, e) : {{{heat('_')} == {mv(mx(i, **{'p'+i: AF}))} : G.Moved}}
  {{==}}

# The craft ends. got: what its offer to the neighbours gave.
def over_{L}({D}, +r: {{{RD} == True{{}} : Bool}}, +e: {{U32.is_lt(Be.after(tm, p{i}), Be.full(tm)) == False{{}} : Bool}}, +got: Maybe<&2, G.Sent>, +h: {{{EM({})} == got : Maybe<&2, G.Sent>}}) ->
    {{cook_{L}({DA}) == G.crafted(got, Rs.pyratite_mixer(), [Nat.sub(a{i}, 2n), Nat.sub(s{i}, 2n), Nat.sub(c{i}, 1n), k{i}], {PO}, tn{i}, {work()}) : G.Moved}}:
  +Z = {{G.crafted(got, Rs.pyratite_mixer(), [Nat.sub(a{i}, 2n), Nat.sub(s{i}, 2n), Nat.sub(c{i}, 1n), k{i}], {PO}, tn{i}, {work()}) : G.Moved}}
  %Equal.sym(Bool, {RD}, True{{}}, r) : {{{cook('_')} == Z : G.Moved}}
  %Equal.sym(Bool, U32.is_lt(Be.after(tm, p{i}), Be.full(tm)), False{{}}, e) : {{{heat('_')} == Z : G.Moved}}
  %Ta.sub_none(k{i}) : {{{heat('False{}')} == G.crafted(got, Rs.pyratite_mixer(), [Nat.sub(a{i}, 2n), Nat.sub(s{i}, 2n), Nat.sub(c{i}, 1n), _], {PO}, tn{i}, {work()}) : G.Moved}}
  %h : {{G.crafted({EM({})}, Rs.pyratite_mixer(), [Nat.sub(a{i}, 2n), Nat.sub(s{i}, 2n), Nat.sub(c{i}, 1n), Nat.sub(k{i}, 0n)], {PO}, tn{i}, {work()}) == G.crafted(_, Rs.pyratite_mixer(), [Nat.sub(a{i}, 2n), Nat.sub(s{i}, 2n), Nat.sub(c{i}, 1n), Nat.sub(k{i}, 0n)], {PO}, tn{i}, {work()}) : G.Moved}}
  {{==}}

# The whole visit: the step, then an offer from the store every fifth tick.
def visit_{L}({D}) -> {{{vis(i)} == G.settle({i}n, G.dump(B.fire_of(t), {P}, t, {i}n, {N}, cook_{L}({DA}))) : G.Work}}:
  {{==}}

'''
out += '''# ---- Offers from the store ----

def no_dump(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +a: Nat, +s: Nat, +c: Nat, +k: Nat, +p: U32, +tn: Nat, +w: G.Work, +h: {Bool.not(fire) || Nat.is_eq(k, 0n) == True{} : Bool}) ->
    {G.dump(fire, parts, t, me, near, G.Moved{Pa.mix(Pa.Mx{a, s, c, k, p, tn}), w}) == G.Moved{Pa.mix(Pa.Mx{a, s, c, k, p, tn}), w} : G.Moved}:
  match fire k:
    case False{} k:
      {==}
    case True{} 0n:
      {==}
    case True{} 1n++j:
      Empty.absurd({G.dump(True{}, parts, t, me, near, G.Moved{Pa.mix(Pa.Mx{a, s, c, 1n+j, p, tn}), w}) == G.Moved{Pa.mix(Pa.Mx{a, s, c, 1n+j, p, tn}), w} : G.Moved}, M.clash(h))

def dumps(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +a: Nat, +s: Nat, +c: Nat, +k: Nat, +p: U32, +tn: Nat, +w: G.Work, +got: Maybe<&2, G.Sent>, +h: {G.unload(parts, t, me, near, tn, G.only(3n, None{}), w) == got : Maybe<&2, G.Sent>}) ->
    {G.dump(True{}, parts, t, me, near, G.Moved{Pa.mix(Pa.Mx{a, s, c, 1n+k, p, tn}), w}) == G.dumped(got, Rs.pyratite_mixer(), [a, s, c, 1n+k], p, tn, w) : G.Moved}:
  %h : {G.dumped(G.unload(parts, t, me, near, tn, G.only(3n, None{}), w), Rs.pyratite_mixer(), [a, s, c, 1n+k], p, tn, w) == G.dumped(_, Rs.pyratite_mixer(), [a, s, c, 1n+k], p, tn, w) : G.Moved}
  {==}
'''
if __name__ == '__main__': open('model/PyraPairSteps.bend', 'w').write(out)
