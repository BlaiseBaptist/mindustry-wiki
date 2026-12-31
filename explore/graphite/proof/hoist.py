"""Writes hoist.src: the unloader's whole turn in the three-press print.

  python3 explore/graphite/proof/hoist.py > explore/graphite/proof/hoist.src
"""
O = []
put = O.append
FORMS = {'SYX': 'XZY', 'SXY': 'XYZ', 'YSX': 'ZXY', 'XSY': 'YXZ'}


def work(b='$pressB', c='$pressC', bit='b2', v='v, low8, n8', rest='rest'):
    return f'G.Work{{cells3($pressA, {b}, {c}, $mid, {bit}, $lifts, r, low7, n7, {v}, n9), done, {rest}, sold, False{{}}, False{{}}}}'


SOLD = dict(v='more(v, 0), low_of(v, low8), 0n', rest='M.wake(Nat.is_eq(nap_of(v, n8), 60n), 8n, rest)')
put('''#include trio.inc
import ./PressDrop.bend as Dp
import ./PressPick.bend as Pi
import ./PressTries.bend as Ts

# The unloader's turn in the three-press print: it waits, rests, sells a graphite or
# carries a coal. Written by explore/graphite/proof/hoist.py and pre.py.

#use Ts: partners can_coal can_made
#= Used = +us: Nat, +ux: Nat, +uy: Nat
#= used = us, ux, uy
#= Gr = G.Grain{30n, 10n, 3n}
#= Lists3 = +tk: B.Tick, $Lists, +sold: Nat
#= lists3 = tk, rest, done, sold

# What it does. BB, CC: a coal goes up from a press and falls back into it.
type Does is Data:
  Waits{}
  Rests{}
  SellB{}
  SellC{}
  BB{}
  BC{z: Bool}
  CC{}
  CB{z: Bool}
''')
put('def work_of(l: Does, $All3, $Lists, +sold: Nat) -> G.Work:\n  match l:')
B1 = lambda a='a1', m='m1': f'{a}, {m}, p1, t1'
C1 = lambda a='a2', m='m2': f'{a}, {m}, p2, t2'
less = lambda x: f'Nat.sub({x}, 1n)'
for pat, w in [('Waits{}', '$W3'), ('Rests{}', '$W3'), ('SellB{}', work(b=B1(m=less('m1')), **SOLD)), ('SellC{}', work(c=C1(m=less('m2')), **SOLD)),
               ('BB{}', work(bit='True{}')), ('BC{+z}', work(b=B1(less('a1')), c=C1('1n+a2'), bit='z')),
               ('CC{}', work(bit='False{}')), ('CB{+z}', work(b=B1('1n+a1'), c=C1(less('a2')), bit='z'))]:
    put(f'    case {pat}:\n      {w}')
put('''
def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def same(x: Bool, y: Bool) -> Bool:
  match x:
    case True{}:
      y
    case False{}:
      Bool.not(y)

# The second sorter turns from was, or it stays: then the giver (g) is full or the taker (c) is empty.
def shifts(+was: Bool, +z: Bool, +b2: Bool, +g: Nat, +c: Nat) -> Bool:
  (same(b2, was) && Bool.not(same(z, was))) || (same(z, b2) && (Nat.is_eq(c, 0n) || Bool.not(room(g))))

def full_ok(c: Nat, +g: Nat, +e: {room(g) == False{} : Bool}) -> Yes(Nat.is_eq(c, 0n) || Bool.not(room(g))):
  match c:
    case 0n:
      {==}
    case 1n+x:
      %Equal.sym(Bool, room(g), False{}, e) : Yes(Bool.not(_))
      {==}

def stays_ok(was: Bool, b2: Bool, +g: Nat, +c: Nat, +h: Yes(Nat.is_eq(c, 0n) || Bool.not(room(g)))) -> Yes(shifts(was, b2, b2, g, c)):
  match was b2:
    case True{} True{}:
      h
    case True{} False{}:
      h
    case False{} True{}:
      h
    case False{} False{}:
      h

# When it does that.
#= State = +a1: Nat, +m1: Nat, +a2: Nat, +m2: Nat, +b2: Bool, +v: P.Ride, +low8: U32, +last: Nat, +wait: Bool
#= state = a1, m1, a2, m2, b2, v, low8, last, wait
#= CoalTurn = M.Both(No(wait), Yes(Nat.is_eq(last, 0n) || Bool.not(can_made(v, low8, m1, m2))))
#= MadeTurn = M.Both(No(wait), Yes(Nat.is_eq(last, 1n) || Bool.not(can_coal(a1, a2))))
def When(l: Does, $State) -> Data:
  match l:
    case Waits{}:
      Yes(wait)
    case Rests{}:
      M.Both(No(wait), M.Both(No(can_coal(a1, a2)), No(can_made(v, low8, m1, m2))))
    case SellB{}:
      M.Both($MadeTurn, T.Le(1n, m1))
    case SellC{}:
      M.Both($MadeTurn, T.Le(1n, m2))
    case BB{}:
      M.Both($CoalTurn, M.Both(M.Both(T.Le(a2, a1), T.Le(1n, a1)), No(b2)))
    case BC{+z}:
      M.Both($CoalTurn, M.Both(M.Both(T.Le(a2, a1), T.Le(1n, a1)), M.Both(Yes(room(a2)), Yes(shifts(True{}, z, b2, a1, a2)))))
    case CC{}:
      M.Both($CoalTurn, M.Both(M.Both(T.Le(a1, a2), T.Le(1n, a2)), Yes(b2)))
    case CB{+z}:
      M.Both($CoalTurn, M.Both(M.Both(T.Le(a1, a2), T.Le(1n, a2)), M.Both(Yes(room(a1)), Yes(shifts(False{}, z, b2, a2, a1)))))

def timer_of(l: Does, +now: U32, +full: U32) -> U32:
  match l:
    case Waits{}:
      now
    case Rests{}:
      M.lower(now, full)
    case o:
      (now - full : U32)

def last_of(l: Does, +last: Nat) -> Nat:
  match l:
    case Waits{}:
      last
    case Rests{}:
      last
    case SellB{}:
      0n
    case SellC{}:
      0n
    case o:
      1n

#= Cell2 = G.Lift{timer_of(l, now, full), last_of(l, old), partners(o2, u1, u2, u3)}
def Turned($All3, $Lists, +sold: Nat, +old: Nat, +wait: Bool, +now: U32, +full: U32, +res: G.Moved) -> Type:
  &l:Does -> &o2:Ra.Order3 -> &u1:Nat -> &u2:Nat -> &u3:Nat -> {res == G.Moved{$Cell2, work_of(l, $all3, rest, done, sold)} : G.Moved} & When(l, a1, m1, a2, m2, b2, v, low8, old, wait)

# ---- The neighbours as they are kept after a move ----
''')
put('''#= Three = +s1: Nat, +l1: Nat, +g1: Bool, +h1: Bool, +s2: Nat, +l2: Nat, +g2: Bool, +h2: Bool, +s3: Nat, +l3: Nat, +g3: Bool, +h3: Bool
#= three = s1, l1, g1, h1, s2, l2, g2, h2, s3, l3, g3, h3
#= T1 = B.Stat{5n, Game.South{}, s1, l1, g1, h1}
#= T2 = B.Stat{1n, Game.West{}, s2, l2, g2, h2}
#= T3 = B.Stat{2n, Game.East{}, s3, l3, g3, h3}
#= At = +i: Maybe<&2, Nat>, +j: Maybe<&2, Nat>
#= Kept = B.kept(Pi.listed(%F, B.Stat, $T1, $T2, $T3), i, j)
def Reordered($At, +ls: +List<B.Stat>) -> Type:
  &o:Ra.Order3 -> &u1:Nat -> &u2:Nat -> &u3:Nat -> {B.ranks(B.kept(ls, i, j)) == partners(o, u1, u2, u3) : +List<B.Partner>}

def reorder(f: Pi.Form, $At, $Three) -> Reordered(i, j, Pi.listed(f, B.Stat, $T1, $T2, $T3)):
  match f:''')
for f, o in FORMS.items():
    K = f'B.kept([{", ".join({"S": "$T1", "X": "$T2", "Y": "$T3"}[c] for c in f)}], i, j)'
    u = lambda t, s: f'B.below({K}, B.zero_if(B.is_at(i, {t}n) || B.is_at(j, {t}n), {s}))'
    put(f'    case Pi.{f}{{}}:\n      (Ra.{o}{{}}, ({u(5, "s1")}, ({u(1, "s2")}, ({u(2, "s3")}, {{==}}))))')

put('''
# A result whose neighbours are known only after sorting.
def from_order($All3, $Lists, +sold: Nat, +old: Nat, +wait: Bool, +now: U32, +full: U32, +l: Does, $At, +ls: +List<B.Stat>,
  got: Reordered(i, j, ls), +why: When(l, a1, m1, a2, m2, b2, v, low8, old, wait)) ->
    Turned($all3, rest, done, sold, old, wait, now, full, G.Moved{G.Lift{timer_of(l, now, full), last_of(l, old), B.ranks(B.kept(ls, i, j))}, work_of(l, $all3, rest, done, sold)}):
  (+o, g1) = got
  (+u1, g2) = g1
  (+u2, g3) = g2
  (+u3, e) = g3
  (l, (o, (u1, (u2, (u3, ((%Equal.sym(+List<B.Partner>, B.ranks(B.kept(ls, i, j)), partners(o, u1, u2, u3), e) : {G.Moved{G.Lift{timer_of(l, now, full), last_of(l, old), _}, work_of(l, $all3, rest, done, sold)} == G.Moved{G.Lift{timer_of(l, now, full), last_of(l, old), partners(o, u1, u2, u3)}, work_of(l, $all3, rest, done, sold)} : G.Moved}
    {==}), why))))))

# ---- A coal ----

#= Now2 = +old: Nat, +wait: Bool, +now: U32, +full: U32
#= now2 = old, wait, now, full
#= CoalT = M.Both(No(wait), Yes(Nat.is_eq(old, 0n) || Bool.not(can_made(v, low8, m1, m2))))
#= Sx = Pi.sorter(5n, Game.South{}, us)
#= Hx = Pi.holds(1n, Game.West{}, ux, a1)
#= Hy = Pi.holds(2n, Game.East{}, uy, a2)
#= Go = G.sorted_move(1n, Pi.listed(f, B.Stat, $Sx, $Hx, $Hy), now, full, $Pt, tk, 6n, $W3)
''')
# through the sorter from a press: x, y the two rooms, z the bit
for src in 'BC':
    me, other = ('a1', 'a2') if src == 'B' else ('a2', 'a1')
    i = 1 if src == 'B' else 2
    form = 'SYX' if src == 'B' else 'SXY'
    ct = '(ct, (ok, %s))'
    # a match on the two rooms and the bit, given that the giver has 1n+k
    repl = lambda s: s.replace(f'{me}, m{i}', f'1n+k, m{i}')
    press = {'B': ('1n+k, m1, p1, t1', '$pressC'), 'C': ('$pressB', '1n+k, m2, p2, t2')}[src]
    all3 = f'$pressA, {press[0]}, {press[1]}, $mid, b2, $lifts, $ends'
    A = lambda n: ('1n+k' if n == me else n)
    params = '$PressA, ' + ('+k: Nat, +m1: Nat, +p1: U32, +t1: Nat, $PressC' if src == 'B' else '$PressB, +k: Nat, +m2: Nat, +p2: U32, +t2: Nat')
    args = '$pressA, ' + ('k, m1, p1, t1, $pressC' if src == 'B' else '$pressB, k, m2, p2, t2')
    lst = {'B': '[$Sx, Pi.holds(2n, Game.East{}, uy, a2), Pi.holds(1n, Game.West{}, ux, 1n+k)]', 'C': '[$Sx, Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, 1n+k)]'}[src]
    W = lambda bit: f'G.Work{{cells3($pressA, {press[0]}, {press[1]}, $mid, {bit}, $lifts, $ends), done, rest, sold, False{{}}, False{{}}}}'
    lift = lambda g, bit: f'G.lifted({g}, {i}n, 5n, 1n, {lst}, now, full, {W(bit)})'
    turn = lambda bit, res: f'Turned($pressA, {press[0]}, {press[1]}, $mid, {bit}, $lifts, $ends, rest, done, sold, $now2, {res})'
    ct2 = '$CoalT'
    form_args = {'B': f'0n, 0n, 0n'}
    why_ok = f'T.Le({A(other)}, {A(me)})'
    put(f'''def coal_{src.lower()}(x: Bool, y: Bool, b2: Bool, $PlantT, {params}, $Mid, $Lifts, $Ends, $Lists3, $Now2, $Used, +ct: $CoalT, +le: {why_ok}, +top: T.Le({me if False else "1n+k"}, 10n),
  +ex: {{room({A("a1")}) == x : Bool}}, +ey: {{room({A("a2")}) == y : Bool}}, +some: {{x || y == True{{}} : Bool}}) ->
    {turn('b2', lift(f'Dp.landed(Dp.falls(x, y, b2), {all3}, rest, done, sold)', 'b2'))}:
  match x y b2:''')
    for x in ('True', 'False'):
        for y in ('True', 'False'):
            for z in ('True', 'False'):
                put(f'    case {x}{{}} {y}{{}} {z}{{}}:')
                a3 = f'$pressA, {press[0]}, {press[1]}, $mid, {z}{{}}, $lifts, $ends'
                res = lift(f'Dp.landed(Dp.falls({x}{{}}, {y}{{}}, {z}{{}}), {a3}, rest, done, sold)', z + '{}')
                if x == y == 'False':
                    put(f'      Empty.absurd({turn(z + "{}", res)}, M.clash(some))')
                    continue
                if x == y:
                    to, nz = ('B', 'True{}') if z == 'False' else ('C', 'False{}')
                else:
                    to, nz = ('B' if x == 'True' else 'C'), z + '{}'
                ord_ = {'B': ('Pi.SYX{}', f'us, 0n, False{{}}, True{{}}, ux, Nat.mul(3n, 1n+k), True{{}}, room(1n+k), uy, Nat.mul(3n, a2), Bool.not(Nat.is_eq(a2, 0n)), room(a2)'),
                        'C': ('Pi.SXY{}', f'us, 0n, False{{}}, True{{}}, ux, Nat.mul(3n, a1), Bool.not(Nat.is_eq(a1, 0n)), room(a1), uy, Nat.mul(3n, 1n+k), True{{}}, room(1n+k)')}[src]
                room_other = 'ey' if src == 'B' else 'ex'
                if to == src and x == y:
                    does, extra = src + src + '{}', '{==}'
                elif to != src:
                    ot = 'a2' if src == 'B' else 'a1'
                    was = 'True{}' if src == 'B' else 'False{}'
                    why = '{==}' if x == y else f'stays_ok({was}, {z}{{}}, 1n+k, {ot}, full_ok({ot}, 1n+k, {"ex" if src == "B" else "ey"}))'
                    does, extra = f'{src}{to}{{{nz}}}', f'({room_other}, {why})'
                else:
                    # the giver has room and the other has none: it can't be, since the giver holds as many
                    who = 'a2' if src == 'B' else 'a1'
                    e_me, e_ot = ('ex', 'ey') if src == 'B' else ('ey', 'ex')
                    put(f'      Empty.absurd({turn(z + "{}", res)}, fuller({who}, 1n+k, le, {e_me}, {e_ot}))')
                    continue
                put(f'      from_order({a3}, rest, done, sold, $now2, {does}, Some{{{i}n}}, Some{{5n}}, {lst}, reorder({ord_[0]}, Some{{{i}n}}, Some{{5n}}, {ord_[1]}), (ct, ((le, A.zero_le(k)), {extra})))')
    put('')
put(open('hoist_tail.part').read() if False else '')
text = '\n'.join(O)
text = text.replace('def coal_b(', '''# With at most as many as one with room, a press has room.
def fuller(+c: Nat, +b: Nat, +le: T.Le(c, b), +has: {room(b) == True{} : Bool}, +no: {room(c) == False{} : Bool}) -> Empty:
  A.lt_not_le(b, 10n, has, A.le_trans(10n, c, b, A.le_of_lt_false(c, 10n, no), le))

def coal_b(''', 1)
print(text)
