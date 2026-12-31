"""Writes flow.src: the turn of the coal belt of the three-press print.

  python3 explore/graphite/proof/flow.py > explore/graphite/proof/flow.src
"""
W = lambda a='$pressA', b='$pressB', bit='b', r='r', low='low7', n='n7': f'G.Work{{cells3({a}, {b}, $pressC, {bit}, u, low4, n4, b2, $lifts, {r}, {low}, {n}, v, low8, n8, n9), done, rest, sold, False{{}}, False{{}}}}'
A1, B1 = '1n+a0, m0, p0, t0', '1n+a1, m1, p1, t1'
PK = 'pick_of(x, y, b)'
FL = lambda p: f'B.Sides{{False{{}}, False{{}}, False{{}}, {p}}}'
HAND = lambda pk, bit: f'Some{{G.hand(2n, $Pt, tk, B.target(around1(), {pk}), G.part_at($Pt, B.target(around1(), {pk})), G.cell_at(G.cells_of(G.flip(Some{{3n}}, {pk}, {FL(bit)}, {W(bit=bit)})), B.target(around1(), {pk})), B.heading({pk}, Game.South{{}}), $OnThree, 1n, G.flip(Some{{3n}}, {pk}, {FL(bit)}, {W(bit=bit)}))}}'
print(f'''#include trio.inc
import ./PressDrain.bend as Dn
import ./PressDrop.bend as Dp

# The turn of the coal belt of the three-press print: its first coal goes through the first sorter to a
# press with room, by turns if both have; what is on the belt afterwards, as a plain function.
# Written by explore/graphite/proof/flow.py and pre.py. ToB: to press A here, ToC: to press B.

#use Dp: falls pick_of picked
#= OnThree = B.onward(Some{{3n}}, B.Sort{{}}, $From7)
#= From7 = B.From{{7n, True{{}}, False{{}}, False{{}}, False{{}}, False{{}}}}
#= AccF = G.accepts(3n, $Pt, $Cs, Some{{3n}}, G.part_at($Pt, Some{{3n}}), G.cell_at($Cs, Some{{3n}}), Game.South{{}}, $From7, 1n)
#= DownF = G.accepts(2n, $Pt, $Cs, Some{{4n}}, G.part_at($Pt, Some{{4n}}), G.cell_at($Cs, Some{{4n}}), Game.South{{}}, $OnThree, 1n)
#= Lists3 = +tk: B.Tick, $Lists, +sold: Nat
#= lists3 = tk, rest, done, sold
#= All7 = $PressA, $PressB, $PressC, +b: Bool, $MidB, +b2: Bool, $Lifts, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat
#= all7 = $pressA, $pressB, $pressC, b, $midb, b2, $lifts, low7, n7, v, low8, n8, n9
#= MidB = +u: P.Ride, +low4: U32, +n4: Nat
#= midb = u, low4, n4

def takes_feed($PlantT, $All3) -> {{$AccF == room(a0) || room(a1) : Bool}}:
  Tr.side_table(room(a0), room(a1), $DownF, b, oven(1n+a0, m0, p0, t0), oven(1n+a1, m1, p1, t1))

def landed7(f: Dp.Falls, $All3, $Lists, +sold: Nat) -> Maybe<&2, G.Work>:
  match f:
    case Dp.ToB{{+z}}:
      Some{{{W(a=A1, bit='z')}}}
    case Dp.ToC{{+z}}:
      Some{{{W(b=B1, bit='z')}}}
    case Dp.Stays{{}}:
      None{{}}

def feed_down(x: Bool, y: Bool, $PlantT, $PressA, $PressB, $PressC, b: Bool, $MidB, +b2: Bool, $Lifts, $Ends, $Lists3, +ex: {{room(a0) == x : Bool}}, +ey: {{room(a1) == y : Bool}}, +some: {{x || y == True{{}} : Bool}}) ->
    {{{HAND(PK, 'b')} == landed7(falls(x, y, b), $all3, rest, done, sold) : Maybe<&2, G.Work>}}:
  match x y b:''')
for x in (1, 0):
    for y in (1, 0):
        for z in (1, 0):
            t = lambda q: 'True{}' if q else 'False{}'
            print(f'    case {t(x)} {t(y)} {t(z)}:')
            if not x and not y:
                pk = f'pick_of({t(x)}, {t(y)}, {t(z)})'
                print(f'      Empty.absurd({{{HAND(pk, t(z))} == None{{}} : Maybe<&2, G.Work>}}, M.clash(some))')
                continue
            toA = x and (not y or not z)
            nz = (not z) if x and y else z
            i, a, e, r = (0, A1, 'ex', 'a0') if toA else (1, B1, 'ey', 'a1')
            print(f'''      %Equal.sym(Bool, room({r}), True{{}}, {e}) : {{Some{{G.stored(G.guard(_, oven({a})), False{{}}, Some{{{i}n}}, {W(bit=t(nz))})}} == landed7(Dp.{"ToB" if toA else "ToC"}{{{t(nz)}}}, $pressA, $pressB, $pressC, {t(z)}, $midb, b2, $lifts, $ends, rest, done, sold) : Maybe<&2, G.Work>}}
      {{==}}''')
split = lambda: 'B.split(Game.West{}, G.taken(G.guard(room(a0), oven(1n+a0, m0, p0, t0))), Game.East{}, G.taken(G.guard(room(a1), oven(1n+a1, m1, p1, t1))), Game.South{}, b)'
goal = 'landed7(falls(x, y, b), $all3, rest, done, sold) : Maybe<&2, G.Work>'
print(f'''
def gives_feed(+x: Bool, +y: Bool, $PlantT, $All3, $Lists3, +ex: {{room(a0) == x : Bool}}, +ey: {{room(a1) == y : Bool}}, +some: {{x || y == True{{}} : Bool}}) ->
    {{G.give($Pt, tk, Some{{3n}}, Game.South{{}}, $From7, 1n, $W3) == {goal}}}:
  %Equal.sym(Bool, $AccF, room(a0) || room(a1), takes_feed($plantT, $all3)) :
    {{G.sent(_, $Pt, tk, Some{{3n}}, Game.South{{}}, $From7, 1n, $W3) == {goal}}}
  %Equal.sym(Bool, room(a0) || room(a1), True{{}}, (%Equal.sym(Bool, room(a0), x, ex) : {{_ || room(a1) == True{{}} : Bool}}; %Equal.sym(Bool, room(a1), y, ey) : {{x || _ == True{{}} : Bool}}; some)) :
    {{G.sent(_, $Pt, tk, Some{{3n}}, Game.South{{}}, $From7, 1n, $W3) == {goal}}}
  %Equal.sym(B.Pick, {split()}, {PK}, (%ex : {{{split()} == pick_of(_, y, b) : B.Pick}}; %ey : {{{split()} == pick_of(room(a0), _, b) : B.Pick}}; picked(room(a0), room(a1), b, oven({A1}), oven({B1})))) :
    {{{HAND('_', 'b')} == {goal}}}
  feed_down(x, y, $plantT, $pressA, $pressB, $pressC, b, $midb, b2, $lifts, $ends, $lists3, ex, ey, some)

# Nobody has room: refused.
def feed_shut($PlantT, $All3, $Lists3, +ex: {{room(a0) == False{{}} : Bool}}, +ey: {{room(a1) == False{{}} : Bool}}) ->
    {{G.give($Pt, tk, Some{{3n}}, Game.South{{}}, $From7, 1n, $W3) == None{{}} : Maybe<&2, G.Work>}}:
  %Equal.sym(Bool, $AccF, room(a0) || room(a1), takes_feed($plantT, $all3)) :
    {{G.sent(_, $Pt, tk, Some{{3n}}, Game.South{{}}, $From7, 1n, $W3) == None{{}} : Maybe<&2, G.Work>}}
  %Equal.sym(Bool, room(a0), False{{}}, ex) : {{G.sent(_ || room(a1), $Pt, tk, Some{{3n}}, Game.South{{}}, $From7, 1n, $W3) == None{{}} : Maybe<&2, G.Work>}}
  %Equal.sym(Bool, room(a1), False{{}}, ey) : {{G.sent(False{{}} || _, $Pt, tk, Some{{3n}}, Game.South{{}}, $From7, 1n, $W3) == None{{}} : Maybe<&2, G.Work>}}
  {{==}}

# ---- The first coal of the belt ----

# end: whether it is at the end of the belt.
def tries(end: Bool, +x: Bool, +y: Bool, +z: Bool) -> Dp.Falls:
  match end:
    case True{{}}:
      falls(x, y, z)
    case False{{}}:
      Dp.Stays{{}}

#= Lane7 = B.Lane{{7n, Some{{3n}}, Game.South{{}}}}
#= Exit7 = G.exits(end, $Pt, tk, $Lane7, 1n, $W3)
def leaves_if(x: Bool, y: Bool, $PlantT, $All3, $Lists3, +ex: {{room(a0) == x : Bool}}, +ey: {{room(a1) == y : Bool}}) ->
    {{G.give($Pt, tk, Some{{3n}}, Game.South{{}}, $From7, 1n, $W3) == {goal}}}:
  match x y:
    case True{{}} True{{}}:
      gives_feed(True{{}}, True{{}}, $plantT, $all3, $lists3, ex, ey, {{==}})
    case True{{}} False{{}}:
      gives_feed(True{{}}, False{{}}, $plantT, $all3, $lists3, ex, ey, {{==}})
    case False{{}} True{{}}:
      gives_feed(False{{}}, True{{}}, $plantT, $all3, $lists3, ex, ey, {{==}})
    case False{{}} False{{}}:
      feed_shut($plantT, $all3, $lists3, ex, ey)

def leaves(end: Bool, $PlantT, $All3, $Lists3) -> {{$Exit7 == landed7(tries(end, room(a0), room(a1), b), $all3, rest, done, sold) : Maybe<&2, G.Work>}}:
  match end:
    case True{{}}:
      leaves_if(room(a0), room(a1), $plantT, $all3, $lists3, {{==}}, {{==}})
    case False{{}}:
      {{==}}

# ---- The turn ----

# The coal of A and B, the bit, and what the belt holds.
type Fl is Data:
  Fl{{a0: Nat, a1: Nat, b: Bool, r: P.Ride, low: U32}}

#= Two = +a0: Nat, +a1: Nat, +b: Bool
def flow1(f: Dp.Falls, +y: U32, +low: U32, $Two) -> Fl:
  match f:
    case Dp.ToB{{+z}}:
      Fl{{1n+a0, a1, z, P.R0{{}}, low}}
    case Dp.ToC{{+z}}:
      Fl{{a0, 1n+a1, z, P.R0{{}}, low}}
    case Dp.Stays{{}}:
      Fl{{a0, a1, b, P.R1{{y}}, y}}

#= Tries = tries(U32.is_le(M.one(), M.lead(x, sf, M.one())), room(a0), room(a1), b)
#= Triq = U32.is_le(M.one(), M.lead(q, sf, M.one())),
def flow2(f: Dp.Falls, +y: U32, +q: U32, +sf: U32, +low: U32, $Two) -> Fl:
  match f:
    case Dp.ToB{{+z}}:
      flow1(tries($Triq room(1n+a0), room(a1), z), M.lead(q, sf, M.one()), low, 1n+a0, a1, z)
    case Dp.ToC{{+z}}:
      flow1(tries($Triq room(a0), room(1n+a1), z), M.lead(q, sf, M.one()), low, a0, 1n+a1, z)
    case Dp.Stays{{}}:
      Fl{{a0, a1, b, P.R2{{y, M.follow(q, y, sf, M.one())}}, M.lower(y, M.follow(q, y, sf, M.one()))}}

def flow3(f: Dp.Falls, +y: U32, +q: U32, +q3: U32, +sf: U32, +low: U32, $Two) -> Fl:
  match f:
    case Dp.ToB{{+z}}:
      flow2(tries($Triq room(1n+a0), room(a1), z), M.lead(q, sf, M.one()), q3, sf, low, 1n+a0, a1, z)
    case Dp.ToC{{+z}}:
      flow2(tries($Triq room(a0), room(1n+a1), z), M.lead(q, sf, M.one()), q3, sf, low, a0, 1n+a1, z)
    case Dp.Stays{{}}:
      Fl{{a0, a1, b, P.R3{{y, M.follow(q, y, sf, M.one()), M.follow(q3, M.follow(q, y, sf, M.one()), sf, M.one())}},
        M.lower(M.lower(y, M.follow(q, y, sf, M.one())), M.follow(q3, M.follow(q, y, sf, M.one()), sf, M.one()))}}

def flow(r: P.Ride, +sf: U32, +low: U32, $Two) -> Fl:
  match r:
    case P.R0{{}}:
      Fl{{a0, a1, b, P.R0{{}}, low}}
    case P.R1{{+x}}:
      flow1($Tries, M.lead(x, sf, M.one()), low, a0, a1, b)
    case P.R2{{+x, +q}}:
      flow2($Tries, M.lead(x, sf, M.one()), q, sf, low, a0, a1, b)
    case P.R3{{+x, +q, +q3}}:
      flow3($Tries, M.lead(x, sf, M.one()), q, q3, sf, low, a0, a1, b)

#= Side7 = +m0: Nat, +p0: U32, +t0: Nat, +m1: Nat, +p1: U32, +t1: Nat, $PressC, $MidB, +b2: Bool, $Lifts, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, $Lists, +sold: Nat
#= side7 = m0, p0, t0, m1, p1, t1, $pressC, $midb, b2, $lifts, v, low8, n8, n9, rest, done, sold
def put7(f: Fl, $Side7) -> G.Work:
  match f:
    case Fl{{+a0, +a1, +b, +r, +low}}:
      G.Work{{cells3($pressA, $pressB, $pressC, b, u, low4, n4, b2, $lifts, r, low, 0n, v, low8, n8, n9), 7n <> done, rest, sold, False{{}}, False{{}}}}
''')
ALLV = lambda a='$pressA', b='$pressB', z='b': f'{a}, {b}, $pressC, {z}, $midb, b2, $lifts, $ends'
two = lambda a='a0', b='a1', z='b': f'{a}, {b}, {z}'
REC = {'ToB': (A1, '$pressB', '1n+a0', 'a1'), 'ToC': ('$pressA', B1, 'a0', '1n+a1')}
for k, args, mv in ((1, '', ''), (2, ', +q: U32', '1n, q, '), (3, ', +q: U32, +q3: U32', '1n, q, 1n, q3, ')):
    word = {1: 'one', 2: 'two', 3: 'three'}[k]
    tail = '' if k == 1 else f', sf, M.one(), $Pt, tk, $Lane7'
    call = lambda mid: f'G.settle(7n, G.{word}.go({mid}, 1n, y, ' + ('' if k == 1 else ('1n, q, ' if k == 2 else '1n, q, 1n, q3, ') + 'sf, M.one(), $Pt, tk, $Lane7, ') + '$W3))'
    fl = f'flow{k}(f, y, ' + {1: '', 2: 'q, sf, ', 3: 'q, q3, sf, '}[k] + 'low7, a0, a1, b)'
    print(f'''def {word}7(f: Dp.Falls, $PlantT, $All3, $Lists3, +y: U32{args}) ->
    {{{call('landed7(f, $all3, rest, done, sold)')} == put7({fl}, $side7) : G.Work}}:
  match f:''')
    for c in ('ToB', 'ToC'):
        a, b, na, nb = REC[c]
        print(f'    case Dp.{c}{{+z}}:')
        if k == 1:
            print('      {==}'); continue
        w2 = W(a=a, b=b, bit='z')
        t2 = f'tries($Triq room({na}), room({nb}), z)'
        ex2 = f'G.exits(U32.is_le(M.one(), M.lead(q, sf, M.one())), $Pt, tk, $Lane7, 1n, {w2})'
        lnd = f'landed7({t2}, {ALLV(a, b, "z")}, rest, done, sold)'
        prev = {2: 'one', 3: 'two'}[k]
        go2 = f'G.settle(7n, G.{prev}.go(_, 1n, M.lead(q, sf, M.one()), ' + ('' if k == 2 else '1n, q3, sf, M.one(), $Pt, tk, $Lane7, ') + w2 + '))'
        fl2 = f'flow{k-1}({t2}, M.lead(q, sf, M.one()), ' + ('' if k == 2 else 'q3, sf, ') + f'low7, {na}, {nb}, z)'
        print(f'''      %Equal.sym(Maybe<&2, G.Work>, {ex2}, {lnd}, leaves(U32.is_le(M.one(), M.lead(q, sf, M.one())), $plantT, {ALLV(a, b, "z")}, $lists3)) :
        {{{go2} == put7({fl2}, $side7) : G.Work}}
      {prev}7({t2}, $plantT, {ALLV(a, b, "z")}, $lists3, M.lead(q, sf, M.one()){'' if k == 2 else ', q3'})''')
    print('    case Dp.Stays{}:\n      {==}\n')
print(f'''def after7(r: P.Ride, +sf: U32, $All7, $Lists, +sold: Nat) -> G.Work:
  match r:
    case P.R0{{}}:
      G.requeue(Nat.is_eq(Dn.dozed(n7), 60n), G.Belt{{G.Empty{{}}, M.one(), Dn.dozed(n7)}}, 7n, {W(r='P.R0{}')})''')
for pat in ('P.R1{+x}', 'P.R2{+x, +q}', 'P.R3{+x, +q, +q3}'):
    print(f'    case {pat}:\n      put7(flow({pat.replace("+", "")}, sf, low7, a0, a1, b), $side7)')
print(f'''
def turn7(r: P.Ride, $PlantT, $All7, $Lists3) ->
    {{G.visit(Some{{belt(1n, r, low7, n7)}}, Some{{G.Track{{sf, False{{}}, Game.South{{}}, Some{{3n}}, False{{}}}}}}, $Pt, tk, 7n, $W3) == after7(r, sf, $all7, rest, done, sold) : G.Work}}:
  match r:
    case P.R0{{}}:
      {{==}}''')
for k, pat, extra in ((1, 'P.R1{+x}', ''), (2, 'P.R2{+x, +q}', ', q'), (3, 'P.R3{+x, +q, +q3}', ', q, q3')):
    word = {1: 'one', 2: 'two', 3: 'three'}[k]
    p = pat.replace('+', '')
    all_ = f'$pressA, $pressB, $pressC, b, $midb, b2, $lifts, {p}, low7, n7, v, low8, n8, n9'
    w = W(r=p)
    go = f'G.settle(7n, G.{word}.go(_, 1n, M.lead(x, sf, M.one()), ' + {1: '', 2: '1n, q, sf, M.one(), $Pt, tk, $Lane7, ', 3: '1n, q, 1n, q3, sf, M.one(), $Pt, tk, $Lane7, '}[k] + w + '))'
    print(f'''    case {pat}:
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), M.lead(x, sf, M.one())), $Pt, tk, $Lane7, 1n, {w}), landed7($Tries, {all_}, rest, done, sold), leaves(U32.is_le(M.one(), M.lead(x, sf, M.one())), $plantT, {all_}, $lists3)) :
        {{{go} == put7(flow({p}, sf, low7, a0, a1, b), $side7) : G.Work}}
      {word}7($Tries, $plantT, {all_}, $lists3, M.lead(x, sf, M.one()){extra})''')
