# The hand changes of GenAutoSell after autoport.py: what the makers make in place of silicon, doors of GenAutoDoor.
import re
p = 'model/GenAutoSell.bend'; s = open(p).read()
G = 'G.makes_of(Sp.r_mk(S.h_r(e)))'
s = re.sub(r'import \./(AutoPlan|AutoRoll)\.bend as \w+\n', '', s).replace('import ./GenAutoSpot.bend as Sp\n', 'import ./GenAutoSpot.bend as Sp\nimport ./GenAutoOk.bend as Ok\nimport ./GenAutoDoor.bend as D\nimport ./GenAutoShut.bend as Sh\n')
for a, b in (('Pl.is_sink(part)', 'D.is_sink(part, goal)'), ('Pl.passes(', 'D.passes('), ('Pl.every(', 'D.every('), ('Pl.every_in(', 'Sh.every_in('), ('Pl.Test', 'D.Test'), ('Pl.is_con(', 'Ok.is_con('), ('Rl.awake_belt(', 'awake_belt('), ('G.Stock{+y0, +y3, +y4, +y5, +y6, +y7}','G.Stock{+y0, +y3, +y4, +y5, +y6, +y7}')):
    s = s.replace(a, b)
s = s.replace('G.ship(M.Silicon{}, ', 'G.ship(True{}, ').replace('case Shop{e, t, i, front, rot, xs, n, top, had}:\n      Gd', 'case Shop{+e, t, i, front, rot, xs, n, top, had}:\n      Gd')
# laws that know no print take the goal as an argument
def item(b):
    name = re.match(r'(?:def|law) (\w+)', b)
    if name and name[1] in ('into_sink', 'sink_land', 'sink_takes', 'never_stuck', 'not_held'):
        b = b.replace('Pl.Sells{}', 'D.Sells{goal}').replace('M.Silicon{}', 'goal')
        return re.sub(r'\(', '(+goal: Nat, ', b, count=1)
    g = 'G.makes_of(Sp.r_mk(r))' if '+r: Sp.Rule' in b and '+e: S.Hall' not in b else G
    return b.replace('Pl.Sells{}', f'D.Sells{{{g}}}').replace('M.Silicon{}', g)
s = ''.join(item(b) for b in re.split(r'(?m)^(?=def |law |# |type )', s))
s = s.replace('match part:\n    case Some{G.Sink{+goal}}:\n      {==}', 'match part:\n    case Some{G.Sink{+g}}:\n      Equal.cong(Nat, Maybe<&2, G.Part>, z => Some{G.Sink{z}}, g, goal, A.eq_of_is_eq(g, goal, h))')
s = s.replace('goal, t, w) == G.ship(True{}, w) : G.Work}\n      {==}', 'goal, t, w) == G.ship(True{}, w) : G.Work}\n      Equal.cong(Bool, G.Work, z => G.ship(z, w), Nat.is_eq(goal, goal), True{}, A.is_eq_refl(goal))')
s = s.replace('into_sink(part, h)', 'into_sink(goal, part, h)').replace('sink_takes(d, cells', 'sink_takes(goal, d, cells').replace('sink_land(d, t', f'sink_land({G}, d, t').replace('never_stuck(Gd.', 'never_stuck(goal, Gd.').replace('not_held(Gd.', f'not_held({G}, Gd.')
s = s.replace('# One silicon is shipped.', '# One is shipped.')
aw = open('/home/user/mindustry-wiki/model/AutoRoll.bend').read()
s = s.replace('# ---- The whole update ----\n', '''# ---- The whole update ----

# A belt with something on it doesn't sleep.
def awake_belt(+r: Sp.Rule, +item: Nat, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, +so: T.Le(1n, Dr.many(due)), h: Sp.Runs(r, item, quick, p, c, due)) -> {G.cell_asleep(c) == False{} : Bool}:
AWAKE
''', 1)
i = aw.index('def awake_belt('); b = aw[i:aw.index('\ndef ', i)]; b = b[b.index('\n') + 1:].rstrip() + '\n'
b = b.replace('B.Cell', 'G.Cell').replace('B.cell_asleep', 'G.cell_asleep').replace('B.Belt', 'G.Belt')
s = s.replace('AWAKE\n', b)
open(p, 'w').write(s)
