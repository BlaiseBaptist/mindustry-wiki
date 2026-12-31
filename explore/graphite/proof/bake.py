"""Writes bake.src: what the turn of a press of PressTrio does, for A, B and C, whatever the state.

  python3 explore/graphite/proof/bake.py > explore/graphite/proof/bake.src
"""
print('''#include trio.inc
import ./PressOffers.bend as Of
import ./PressOven.bend as Ov
#use Of: ways0 ways1 ways2 has4 Nb

# The turn of a press of PressTrio in parts: it rests, works, or ends a craft; then, every 5 ticks, it hands out
# one graphite from its store. For every order of its neighbours; nothing is asked of the state but what is named.
# Written by explore/graphite/proof/bake.py and pre.py.

#= Lets = Q.lets_in(u, U32.is_lt(M.side_gap(), low4))
#= Now4 = +a: Nat, +m: Nat, +p: U32, +tn: Nat
#= now4 = a, m, p, tn
#= Lit3 = +tk: B.Tick, +xs: +List<Nb>
#= lit3 = tk, xs
#= St3 = $PlantT, $All3, $Lists, +sold: Nat
#= st3 = $plantT, $all3, rest, done, sold
''')
P, V = 'P.press()', 'ABC'
READY = lambda m, a: f'((True{{}} && ((Bool.not(False{{}}) || False{{}}) && Nat.is_lt({m}, 10n))) && (Nat.is_le(0n, {m}) && (Nat.is_le(2n, {a}) && True{{}})))'
OFF = 'G.only(0n, None{})'


def cells(i=None, new='', mid='$mid', b2='b2'):
    ps = [new if k == i else f'$press{V[k]}' for k in range(3)]
    return f'cells3({", ".join(ps)}, {mid}, {b2}, $lifts, $ends)'


def work(c, done='done', rest='rest'): return f'G.Work{{{c}, {done}, {rest}, sold, False{{}}, False{{}}}}'


LAID = 'b, more(u, M.middle()), low_of(u, low4), 0n'
WOKE = 'M.wake(Nat.is_eq(nap_of(u, n4), 60n), 4n, rest)'
for i in range(3):
    a, m, p, t = (f'{x}{i}' for x in 'ampt')
    two = work(cells(i, f'2n+{a}, {m}, {p}, {t}'))
    at = f'$Pt, tk, {i}n, ways{i}(xs)'
    fresh = f'C.cut((C.stepped(t, {p}) - C.full(t) : U32))'
    cook = lambda ready, held, w: f'G.cook({ready}, {P}, [{m}, {held}], {p}, {t}, C.gain(t), C.full(t), {at}, {w})'
    heat = lambda c: f'G.heat({c}, {P}, [{m}, 2n+{a}], C.stepped(t, {p}), C.full(t), {t}, {at}, {two})'
    unl = lambda w, tn: f'G.unload({at}, {tn}, {OFF}, {w})'
    crafted = lambda x, y, out: f'G.crafted({out}, {P}, [{x}, {y}], {fresh}, {t}, {two})'
    few = f'+few: T.Le({m}, 3n)'
    lt = f'U32.is_lt(C.stepped(t, {p}), C.full(t))'
    print(f"""
# ---- Press {V[i]} ----

# Its turn is a craft and then the hand-out.
def turn{i}($Lit3, $St3) -> {{G.visit(Some{{oven({a}, {m}, {p}, {t})}}, Some{{G.Oven{{True{{}}, False{{}}, C.gain(t), C.full(t), ways{i}(xs)}}}}, $Pt, tk, {i}n, $W3) ==
    G.settle({i}n, G.dump(B.fire_of(tk), {at}, {cook(READY(m, a), a, '$W3')})) : G.Work}}:
  {{==}}

def rests{i}($Lit3, $St3, {few}, +less: T.Le({a}, 1n)) -> {{{cook(READY(m, a), a, '$W3')} == G.Moved{{oven({a}, {m}, {p}, {t}), $W3}} : G.Moved}}:
  %Equal.sym(Bool, {READY(m, a)}, False{{}}, Ov.lacks({m}, {a}, few, less)) : {{{cook('_', a, '$W3')} == G.Moved{{oven({a}, {m}, {p}, {t}), $W3}} : G.Moved}}
  {{==}}

def works{i}($Lit3, $St3, {few}, +on: M.Yes({lt})) -> {{{cook(READY(m, '2n+' + a), '2n+' + a, two)} == G.Moved{{oven(2n+{a}, {m}, C.cut(C.stepped(t, {p})), {t}), {two}}} : G.Moved}}:
  %Equal.sym(Bool, {READY(m, '2n+' + a)}, True{{}}, Ov.starts({m}, {a}, few)) : {{{cook('_', '2n+' + a, two)} == G.Moved{{oven(2n+{a}, {m}, C.cut(C.stepped(t, {p})), {t}), {two}}} : G.Moved}}
  %Equal.sym(Bool, {lt}, True{{}}, on) : {{{heat('_')} == G.Moved{{oven(2n+{a}, {m}, C.cut(C.stepped(t, {p})), {t}), {two}}} : G.Moved}}
  {{==}}

# A craft is over: the graphite is offered.
def ends{i}($Lit3, $St3, {few}, +over: M.No({lt})) -> {{{cook(READY(m, '2n+' + a), '2n+' + a, two)} == {crafted(m, a, unl(two, t))} : G.Moved}}:
  %Equal.sym(Bool, {READY(m, '2n+' + a)}, True{{}}, Ov.starts({m}, {a}, few)) : {{{cook('_', '2n+' + a, two)} == {crafted(m, a, unl(two, t))} : G.Moved}}
  %Equal.sym(Bool, {lt}, False{{}}, over) : {{{heat('_')} == {crafted(m, a, unl(two, t))} : G.Moved}}
  %Equal.sym(Nat, Nat.sub({m}, 0n), {m}, Ov.sub_zero({m})) : {{{crafted('_', f'Nat.sub({a}, 0n)', unl(two, t))} == {crafted(m, a, unl(two, t))} : G.Moved}}
  %Equal.sym(Nat, Nat.sub({a}, 0n), {a}, Ov.sub_zero({a})) : {{{crafted(m, '_', unl(two, t))} == {crafted(m, a, unl(two, t))} : G.Moved}}
  {{==}}
""")
    no = '' if i == 2 else ', +shut: {$Lets == False{} : Bool}'
    sh = '' if i == 2 else ', shut'
    st = f'$plantT, {cells(i, f"2n+{a}, {m}, {p}, {t}")[7:-1]}'
    dump = f'G.dump(True{{}}, {at}, G.Moved{{oven(a, 1n+m, p, tn), $W3}})'
    dumped = lambda x: f'G.dumped({x}, {P}, [1n+m, a], p, tn, $W3)'
    print(f"""# Nobody takes it: the press keeps it.
def keeps{i}($Lit3, $St3{no}) -> {{{crafted(m, a, unl(two, t))} == G.Moved{{oven({a}, 1n+{m}, {fresh}, {t}), {two}}} : G.Moved}}:
  %Equal.sym(Maybe<&2, G.Sent>, {unl(two, t)}, None{{}}, Of.refused{i}({st}, xs, {t}, tk, rest, done, sold{sh})) : {{{crafted(m, a, '_')} == G.Moved{{oven({a}, 1n+{m}, {fresh}, {t}), {two}}} : G.Moved}}
  {{==}}

# The hand-out: a, m, p, tn is what the press has now; its cell is only written when its turn is over.
# When it isn't the tick for it, or the store is empty, or nobody takes it:
def later{i}($Lit3, $St3, $Now4) -> {{G.dump(False{{}}, {at}, G.Moved{{oven(a, m, p, tn), $W3}}) == G.Moved{{oven(a, m, p, tn), $W3}} : G.Moved}}:
  {{==}}

def bare{i}(fire: Bool, $Lit3, $St3, $Now4) -> {{G.dump(fire, {at}, G.Moved{{oven(a, 0n, p, tn), $W3}}) == G.Moved{{oven(a, 0n, p, tn), $W3}} : G.Moved}}:
  match fire:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def holds{i}($Lit3, $St3, $Now4{no}) -> {{{dump} == G.Moved{{oven(a, 1n+m, p, tn), $W3}} : G.Moved}}:
  %Equal.sym(Maybe<&2, G.Sent>, {unl('$W3', 'tn')}, None{{}}, Of.refused{i}($plantT, $all3, xs, tn, tk, rest, done, sold{sh})) : {{{dumped('_')} == G.Moved{{oven(a, 1n+m, p, tn), $W3}} : G.Moved}}
  {{==}}

# Its cell is written and its turn is over.
def seat{i}($St3, $Now4) -> {{G.settle({i}n, G.Moved{{oven(a, m, p, tn), $W3}}) == {work(cells(i, 'a, m, p, tn'), f'{i}n <> done')} : G.Work}}:
  {{==}}
""")
    if i == 2: continue
    l2 = work(cells(i, f'2n+{a}, {m}, {p}, {t}', LAID), rest=WOKE)
    l1 = f'G.Work{{cells3($pressA, $pressB, $pressC, {LAID}, b2, $lifts, $ends), done, {WOKE}, sold, False{{}}, False{{}}}}'
    for nm, w, l, s, goal, end, what in (
            ('gives', two, l2, st, lambda x: crafted(m, a, x), lambda j: f'G.Moved{{oven({a}, {m}, {fresh}, 1n+{j}), {l2}}}', 'The new graphite lies on the belt out; j: the neighbour that led there.'),
            ('hands', '$W3', l1, '$plantT, $all3', dumped, lambda j: f'G.Moved{{oven(a, m, p, 1n+{j}), {l1}}}', 'One from the store lies on the belt out.')):
        tn = t if nm == 'gives' else 'tn'
        ty = f'&j:Nat -> {{{unl(w, tn)} == Some{{G.Sent{{1n+j, 0n, {l}}}}} : Maybe<&2, G.Sent>}}'
        full = crafted(m, a, unl(two, t)) if nm == 'gives' else dump
        N4, n4 = ('', '') if nm == 'gives' else (', $Now4', ', $now4')
        fix = '' if nm == 'gives' else f"    %Equal.sym(Nat, Nat.sub(m, 0n), m, Ov.sub_zero(m)) : {{G.Moved{{oven(a, _, p, 1n+j), {l}}} == {end('j')} : G.Moved}}\n"
        print(f"""def {nm}_at{i}($Lit3, $St3{N4}, got: {ty}) -> &j:Nat -> {{{full} == {end('j')} : G.Moved}}:
  (+j, its) = got
  (j, (%Equal.sym(Maybe<&2, G.Sent>, {unl(w, tn)}, Some{{G.Sent{{1n+j, 0n, {l}}}}}, its) : {{{goal('_')} == {end('j')} : G.Moved}}
{fix}    {{==}}))

# {what}
def {nm}{i}($Lit3, $St3{N4}, +open: {{$Lets == True{{}} : Bool}}, +has: {{has4(xs) == True{{}} : Bool}}) -> &j:Nat -> {{{full} == {end('j')} : G.Moved}}:
  {nm}_at{i}($lit3, $st3{n4}, Of.laid{i}({s}, xs, {tn}, tk, rest, done, sold, open, has))
""")
