"""Writes lift.src: the unloader's turn from its timer to its move, in the three-press print.

  python3 explore/graphite/proof/lift.py > explore/graphite/proof/lift.src
"""
import os
import re
import subprocess
import sys
here = os.path.dirname(os.path.abspath(__file__))
O = []
put = O.append
src = subprocess.run([sys.executable, os.path.join(here, 'hoist.py')], capture_output=True, text=True, check=True).stdout
macros = {}
for l in src.split('\n'):
    if l.startswith('#= '):
        macros[l[3:].split(' = ')[0]] = l
keep = ['Used', 'used', 'Gr', 'Lists3', 'lists3', 'Now2', 'now2', 'CoalT', 'Sx', 'Hx', 'Hy']
put('''#include trio.inc
import ./PressDrop.bend as Dp
import ./PressHoist.bend as Ho
import ./PressPick.bend as Pi
import ./PressTries.bend as Ts
import ./KilnSize.bend as Z

# The unloader's turn in the three-press print, from its timer to its move.
# Written by explore/graphite/proof/lift.py and pre.py.

#use Ts: partners can_coal can_made
#use Ho: Turned When work_of timer_of last_of from_order reorder Yes No''')
for k in keep:
    put(macros[k])
put('#= MadeT = M.Both(No(wait), Yes(Nat.is_eq(old, 1n) || Bool.not(can_coal(a1, a2))))')
put('')
for src in 'BC':
    i = 1 if src == 'B' else 2
    pk = {'B': '1n+k, m1, p1, t1, $pressC', 'C': '$pressB, 1n+k, m2, p2, t2'}[src]
    params = '$PressA, ' + ('+k: Nat, +m1: Nat, +p1: U32, +t1: Nat, $PressC' if src == 'B' else '$PressB, +k: Nat, +m2: Nat, +p2: U32, +t2: Nat')
    args = '$pressA, ' + ('k, m1, p1, t1, $pressC' if src == 'B' else '$pressB, k, m2, p2, t2')
    all3 = f'$pressA, {pk}, $mid, b2, $lifts, $ends'
    W = f'G.Work{{cells3({all3}), done, rest, sold, False{{}}, False{{}}}}'
    other = 'a2' if src == 'B' else 'a1'
    X = 'Pi.holds(1n, Game.West{}, ux, %s)' % ('1n+k' if src == 'B' else 'a1')
    Y = 'Pi.holds(2n, Game.East{}, uy, %s)' % ('a2' if src == 'B' else '1n+k')
    lst = f'[$Sx, {Y}, {X}]' if src == 'B' else f'[$Sx, {X}, {Y}]'
    r1, r2 = ('room(1n+k)', 'room(a2)') if src == 'B' else ('room(a1)', 'room(1n+k)')
    ct = '$CoalT'
    T = lambda res, a=all3: f'Turned({a}, rest, done, sold, $now2, {res})'
    put(f'''def through_{src.lower()}($PlantT, {params}, $Mid, +b2: Bool, $Lifts, $Ends, $Lists3, $Now2, $Used, +ct: $CoalT, +le: T.Le({other}, 1n+k), +top: T.Le(1n+k, 10n), +some: {{{r1} || {r2} == True{{}} : Bool}}) ->
    {T(f'G.sorted_move(1n, {lst}, now, full, $Pt, tk, 6n, {W})')}:
  %Equal.sym(Maybe<&2, G.Work>, G.give($Pt, tk, Some{{5n}}, Game.South{{}}, B.plain(6n), 1n, {W}), Dp.landed(Dp.falls({r1}, {r2}, b2), {all3}, rest, done, sold), Dp.gives_coal({r1}, {r2}, $plantT, {all3}, $lists3, {{==}}, {{==}}, some)) :
    {T(f'G.lifted(_, {i}n, 5n, 1n, {lst}, now, full, {W})')}
  Ho.coal_{src.lower()}({r1}, {r2}, b2, $plantT, {args}, $mid, $lifts, $ends, $lists3, $now2, $used, ct, le, top, {{==}}, {{==}}, some)
''')
    # straight into the other, which is empty
    pk0 = {'B': '1n+k, m1, p1, t1, 0n, m2, p2, t2', 'C': '0n, m1, p1, t1, 1n+k, m2, p2, t2'}[src]
    params0 = '$PressA, ' + ('+k: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat' if src == 'B' else '+m1: Nat, +p1: U32, +t1: Nat, +k: Nat, +m2: Nat, +p2: U32, +t2: Nat')
    all0 = f'$pressA, {pk0}, $mid, b2, $lifts, $ends'
    W0 = f'G.Work{{cells3({all0}), done, rest, sold, False{{}}, False{{}}}}'
    to, dr = (2, 'East') if src == 'B' else (1, 'West')
    after = {'B': '1n+k, m1, p1, t1, 1n, m2, p2, t2', 'C': '1n, m1, p1, t1, 1n+k, m2, p2, t2'}[src]
    W1 = f'G.Work{{cells3($pressA, {after}, $mid, b2, $lifts, $ends), done, rest, sold, False{{}}, False{{}}}}'
    X0 = 'Pi.holds(1n, Game.West{}, ux, %s)' % ('1n+k' if src == 'B' else '0n')
    Y0 = 'Pi.holds(2n, Game.East{}, uy, %s)' % ('0n' if src == 'B' else '1n+k')
    l0 = f'[{Y0}, $Sx, {X0}]' if src == 'B' else f'[{X0}, $Sx, {Y0}]'
    form = 'Pi.YSX{}' if src == 'B' else 'Pi.XSY{}'
    st = {'B': '$pressA, 1n+k, m1, p1, t1, m2, p2, t2', 'C': '$pressA, m1, p1, t1, $PC'}
    low = ('straight_c($plantT, $pressA, 1n+k, m1, p1, t1, m2, p2, t2, $mid, b2, $lifts, $ends, $lists3)' if src == 'B'
           else 'straight_b($plantT, $pressA, m1, p1, t1, 1n+k, m2, p2, t2, $mid, b2, $lifts, $ends, $lists3)')
    vals = (f'us, 0n, False{{}}, True{{}}, ux, Nat.mul(3n, 1n+k), True{{}}, room(1n+k), uy, 0n, False{{}}, True{{}}' if src == 'B'
            else f'us, 0n, False{{}}, True{{}}, ux, 0n, False{{}}, True{{}}, uy, Nat.mul(3n, 1n+k), True{{}}, room(1n+k)')
    ct0 = '$CoalT'
    bit = f'b2'
    zfact = 'not_or(b2)' if src == 'B' else 'or_not(b2)'
    does = 'Ho.BC{b2}' if src == 'B' else 'Ho.CB{b2}'
    put(f'''def direct_{src.lower()}($PlantT, {params0}, $Mid, +b2: Bool, $Lifts, $Ends, $Lists3, $Now2, $Used, +ct: M.Both(No(wait), Yes(Nat.is_eq(old, 0n) || Bool.not(can_made(v, low8, m1, m2))))) ->
    {T(f'G.sorted_move(1n, {l0}, now, full, $Pt, tk, 6n, {W0})', all0)}:
  %Equal.sym(Maybe<&2, G.Work>, G.give($Pt, tk, Some{{{to}n}}, Game.{dr}{{}}, B.plain(6n), 1n, {W0}), Some{{{W1}}}, Dp.{low}) :
    {T(f'G.lifted(_, {i}n, {to}n, 1n, {l0}, now, full, {W0})', all0)}
  from_order({all0}, rest, done, sold, $now2, {does}, Some{{{i}n}}, Some{{{to}n}}, {l0}, reorder({form}, Some{{{i}n}}, Some{{{to}n}}, {vals}), (ct, ((A.zero_le(1n+k), A.zero_le(k)), ({{==}}, {zfact}))))
''')
text = '\n'.join(O)
text = text.replace('def through_b(', '''def not_or(b: Bool) -> Yes(Bool.not(b) || b):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def or_not(b: Bool) -> Yes(b || Bool.not(b)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def through_b(''', 1)
text += open(os.path.join(here, 'lift_tail.part')).read() if os.path.exists(os.path.join(here, 'lift_tail.part')) else ''
print(text)
