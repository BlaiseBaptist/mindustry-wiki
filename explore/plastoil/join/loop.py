"""Prints the cases of loop.top's loop: python3 explore/plastoil/join/loop.py > explore/plastoil/join/loop.src"""
import os
HERE = os.path.dirname(os.path.abspath(__file__))
print(open(HERE + '/loop.top').read().rstrip())
IN = ('Some{P0.belt1(r, low1, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{0n}, False{}}}', 'Mt.in_turn($Ja, $fields, $ghosts, rest, done, m9, gear, $Ga, $Fa)')
A = {0: ('Some{G.Craft{K.press(), [a, 0n, 0n, 0n], p, turn}}, Some{G.Oven{True{}, True{}, Pc.gain(t), Pc.full(t), K.sides(o)}}', 'Mt.press_at($Ja, $fields, $ghosts, rest, done, m9, gear, $Ga, $Fa)'),
     1: IN,
     2: ('Some{P0.belt2(u, low2, n2)}, Some{G.Track{s, False{}, Game.East{}, Some{8n}, False{}}}', 'Mo.out_turn(u, $Ja, a, p, turn, r, low1, n1, low2, n2, n3, sold, $ghosts, rest, done, m9, gear, $Ga, $Fa)'),
     6: ('Some{G.Belt{G.Empty{}, M.one(), n3}}, Some{G.Track{s, False{}, Game.South{}, f3, al}}', 'Mo.far_turn($Ja, $fields, $ghosts, rest, done, m9, $Ga, $Fa)'),
     8: ('Some{G.Still{}}, Some{G.Sink{1n}}', 'Mo.sink_turn($Ja, $fields, $ghosts, rest, done, m9, $Ga, $Fa)')}
B = {4: ('Some{G.Craft{K.maker(z), [0n, 0n, qa, 0n], qp, qt}}, Some{G.Oven{True{}, True{}, Z.gain(z), Z.full(z), ws}}', 'Pt.maker_at($Jb, $fieldz, $ghostz, rest, done, m9, geaz, sz, $Gb, $Fb)'),
     5: ('Some{K.pods(qr, ql, m1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}', 'Pt.belt_at($Jb, $fieldz, $ghostz, rest, done, m9, geaz, sz, $Gb, $Fb)'),
     7: ('Some{G.Belt{G.Empty{}, M.one(), m3}}, Some{G.Track{s, False{}, Game.South{}, fz, az}}', 'Pt.far_at($Jb, $fieldz, $ghostz, rest, done, m9, $Gb, $Fb)')}
END = '$Xp $Yp $Qp $Cp:'
for i in range(9):
    print(f'#= Todo = {i}n <> rest')
    if i == 3:
        continue
    a = i in A
    see, how = (A if a else B)[i]
    how = how.replace('m9', 'Nat.sub(m, g0)' if a else 'Nat.sub(m, f0)')
    print(f'''    case 1n++m Con{{{i}n, +rest}} {END}
      turn_{"a" if a else "b"}($j, $sa, $sb, m, G.visit({see}, $Parts, $Tk, {i}n, ${"Wa" if a else "Wb"}), {"$OnA" if a else "$OnB"},
        {how}, $Onward)''')
for i, no in (('3n', 'A.false_true'), ('9n+i', 'V.not_small')):
    print(f'''#= Todo = Con{{{i}, rest}}
    case 1n++m Con{{{i.replace("+i", "++i")}, +rest}} {END}
      Empty.absurd(Ended($j, $sa, $sb, G.run(1n+m, $Parts, $Tk, Ma.work(z, $Q, $X, Con{{{i}, rest}}, done))), {no}({"i, " if "i" in i else ""}listed({i}, rest, done, $j, $sa, $fields, $ghosts, $fieldz, $ghostz, $Ga)))''')
