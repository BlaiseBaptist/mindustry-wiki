"""Writes ManyMade.src: made.inc and the laws for every order of the neighbours. python3 made.py"""
import os
H = os.path.dirname(os.path.abspath(__file__)) + '/'
J = ', '.join
D = {'E': 'East', 'N': 'North', 'W': 'West', 'S': 'South'}
way = lambda w: f'F.way({w[0]}n, Game.{D[w[1]]}{{}})'
ways = lambda ws: '[' + J(map(way, ws)) + ']'
four = lambda ws: 'B.Four{' + J(f'Some{{{next(n for n, d in ws if d == x)}n}}' for x in 'ENWS') + '}'
three = lambda k, ws: f'Fo.three({k}, {J(map(way, ws))})'
CASES = ''.join(f'''    case Fo.H{h}{{o}}:
      match o:
        case Fo.T12{{}}:
          {{==}}
        case Fo.T21{{}}:
          {{==}}
''' for h in (1, 2, 3))
s = open(H + 'made.inc').read()
G4 = [(0, 'W'), (1, 'E'), (6, 'N'), (9, 'S')]
G6 = [(2, 'W'), (4, 'S'), (7, 'E'), (8, 'N')]
G7 = [(1, 'S'), (3, 'E'), (6, 'W'), (10, 'N')]
T8 = [(6, 'S'), (10, 'E'), (11, 'N')]
T10 = [(7, 'S'), (8, 'W'), (13, 'N')]
raw = {'N4': f'B.four(B.permute($Os 4n), {ways(G4)}))', 'N6': f'B.four(B.permute($Os 6n), {ways(G6)}))', 'N7': f'B.four(B.permute($Os 7n), {ways(G7)}))',
       'Fr8': f'B.pick4(B.four(B.permute($Os 8n), {ways(T8)})), Game.South{{}})', 'Fr9': f'B.pick4(B.four(B.permute($Os 9n), {ways([(4, "N"), (12, "S")])})), Game.South{{}})',
       'Fr10': f'B.pick4(B.four(B.permute($Os 10n), {ways(T10)})), Game.North{{}})', 'V11': f'B.pick4(B.four(B.permute($Os 11n), {ways([(8, "S"), (13, "E")])})), Game.South{{}})'}
s = s.replace('$RAW\n', ''.join(f'#= {k} = {v}\n' for k, v in raw.items()))
o = s + '\n# ---- Every order ----\n'
for name, ws in (('gate6', G6), ('gate7', G7)):
    for i, w in enumerate(ws):
        r = ws[:i] + ws[i + 1:]
        o += f'''
def {name}_{i}(k: Fo.Three) -> {{B.four({way(w)} <> {three('k', r)}) == {four(ws)} : B.Four}}:
  match k:
{CASES}
def {name}_{i}_first(+cs: +List<Nat>, p: &k:Fo.Three -> {{B.permute(cs, {ways(r)}) == {three('k', r)} : +List<B.Way>}}) -> {{B.four({way(w)} <> B.permute(cs, {ways(r)})) == {four(ws)} : B.Four}}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, {ways(r)}), {three('k', r)}, q) : {{B.four({way(w)} <> _) == {four(ws)} : B.Four}}
  {name}_{i}(k)
'''
    o += f'''
def {name}(cs: +List<Nat>) -> {{B.four(B.permute(cs, {ways(ws)})) == {four(ws)} : B.Four}}:
  match cs:
    case Nil{{}}:
      {{==}}
''' + ''.join(f'''    case Con{{{i}n{'+j' if i == 3 else ''}, +r}}:
      {name}_{i}_first(r, Fo.permute_three(r, {J(way(x) for j, x in enumerate(ws) if j != i)}))
''' for i in range(4))
for name, ws, d, f in (('front8', T8, 'South', 6), ('front10', T10, 'North', 13)):
    o += f'''
def {name}(k: Fo.Three) -> {{B.pick4(B.four({three('k', ws)}), Game.{d}{{}}) == Some{{{f}n}} : Maybe<&2, Nat>}}:
  match k:
{CASES}'''
o += f'''
def front9(o: Fo.Two) -> {{B.pick4(B.four(Fo.two(o, {way((4, 'N'))}, {way((12, 'S'))})), Game.South{{}}) == Some{{12n}} : Maybe<&2, Nat>}}:
  match o:
    case Fo.T12{{}}:
      {{==}}
    case Fo.T21{{}}:
      {{==}}

def front11(o: Fo.Two) -> {{B.pick4(B.four(Fo.two(o, {way((8, 'S'))}, {way((13, 'E'))})), Game.South{{}}) == Some{{8n}} : Maybe<&2, Nat>}}:
  match o:
    case Fo.T12{{}}:
      {{==}}
    case Fo.T21{{}}:
      {{==}}

# Two neighbours the other way round: some other order gives the same.
def Turned(+x: B.Way, +y: B.Way, +ws: +List<B.Way>) -> Type:
  &c:+List<Nat> -> {{ws == B.permute(c, [y, x]) : +List<B.Way>}}

def turned_two(o: Fo.Two, +x: B.Way, +y: B.Way) -> Turned(x, y, Fo.two(o, x, y)):
  match o:
    case Fo.T12{{}}:
      ([1n], {{==}})
    case Fo.T21{{}}:
      ([0n], {{==}})

def turned_at(+cs: +List<Nat>, +x: B.Way, +y: B.Way, p: &o:Fo.Two -> {{B.permute(cs, [x, y]) == Fo.two(o, x, y) : +List<B.Way>}}) -> Turned(x, y, B.permute(cs, [x, y])):
  (o, e) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [x, y]), Fo.two(o, x, y), e) : Turned(x, y, _)
  turned_two(o, x, y)

def turned(+cs: +List<Nat>, +x: B.Way, +y: B.Way) -> Turned(x, y, B.permute(cs, [x, y])):
  turned_at(cs, x, y, Fo.permute_two(cs, x, y))

'''
cur = ['$N4', '$N6', '$N7', '$Fr8', '$Fr9', '$Fr10', '$V11']
end = [four(G4), four(G6), four(G7), 'Some{6n}', 'Some{12n}', 'Some{13n}', 'Some{8n}']
ty = ['B.Four'] * 3 + ['Maybe<&2, Nat>'] * 4
pr = ['Ga.gate_four($Os 4n), 0n, 1n, 6n, 9n)', 'gate6($Os 6n))', 'gate7($Os 7n))',
      f'Fo.front_three($Os 8n), {J(map(way, T8))}, Game.South{{}}, Some{{6n}}, k => front8(k))',
      f'Fo.front_two($Os 9n), {way((4, "N"))}, {way((12, "S"))}, Game.South{{}}, Some{{12n}}, k => front9(k))',
      f'Fo.front_three($Os 10n), {J(map(way, T10))}, Game.North{{}}, Some{{13n}}, k => front10(k))',
      f'Fo.front_two($Os 11n), {way((8, "S"))}, {way((13, "E"))}, Game.South{{}}, Some{{8n}}, k => front11(k))']
RV = '{live(t, os, %s, n, d) == ready(t, w0, $Os 1n), w2, w3, n, d) : G.Live}'
o += '''# The start of the print, whatever order the game lists the neighbours in: c0 to c3 are the orders for the pulverizers.
def Ready(+t: M.Timing, +n: Nat, +d: Nat, +x: G.Live) -> Type:
  &c0:+List<Nat> -> &c1:+List<Nat> -> &c2:+List<Nat> -> &c3:+List<Nat> -> {ready(t, c0, c1, c2, c3, n, d) == x : G.Live}

#= Raw4 = [oven(t, w0), oven(t, B.permute($Os 1n), F.near1())), oven(t, w2), oven(t, w3), G.Gate{B.Sort{}, None{}, n4}
'''
o += f'''def settled(+t: M.Timing, +os: +List<B.Row>, +n: Nat, +d: Nat) -> {{live(t, os, {J(end)}, n, d) == live(t, os, {J(cur)}, n, d) : G.Live}}:
'''
for i in range(7):
    a = end[:i] + ['_'] + cur[i + 1:]
    o += f'  %Equal.sym({ty[i]}, {cur[i]}, {end[i]}, {pr[i]}) : {{live(t, os, {J(end)}, n, d) == live(t, os, {J(a)}, n, d) : G.Live}}\n'
o += '  {==}\n'
OV = {0: [(2, 'N'), (4, 'E')], 2: [(0, 'S'), (6, 'E')], 3: [(5, 'S'), (7, 'W')]}
o += f'''
def ovens(+t: M.Timing, +os: +List<B.Row>, +n: Nat, +d: Nat, +r0: +List<B.Way>, +r2: +List<B.Way>, +r3: +List<B.Way>,
  o0: Turned({way(OV[0][0])}, {way(OV[0][1])}, r0), o2: Turned({way(OV[2][0])}, {way(OV[2][1])}, r2), o3: Turned({way(OV[3][0])}, {way(OV[3][1])}, r3)) -> Ready(t, n, d, live_at(t, r0, B.permute($Os 1n), F.near1()), r2, r3, {J(end)}, n, d)):
  (+c0, e0) = o0
  (+c2, e2) = o2
  (+c3, e3) = o3
  (c0, ($Os 1n), (c2, (c3, (%Equal.sym(+List<B.Way>, r0, B.permute(c0, F.near0()), e0) : {{ready(t, c0, $Os 1n), c2, c3, n, d) == live_at(t, _, B.permute($Os 1n), F.near1()), r2, r3, {J(end)}, n, d) : G.Live}}
    %Equal.sym(+List<B.Way>, r2, B.permute(c2, F.near2()), e2) : {{ready(t, c0, $Os 1n), c2, c3, n, d) == live_at(t, B.permute(c0, F.near0()), B.permute($Os 1n), F.near1()), _, r3, {J(end)}, n, d) : G.Live}}
    %Equal.sym(+List<B.Way>, r3, B.permute(c3, F.near3()), e3) : {{ready(t, c0, $Os 1n), c2, c3, n, d) == live_at(t, B.permute(c0, F.near0()), B.permute($Os 1n), F.near1()), B.permute(c2, F.near2()), _, {J(end)}, n, d) : G.Live}}
    {{==}}))))

def begins_ready(t: M.Timing, l: B.Luck, +n: Nat, +d: Nat) -> Ready(t, n, d, Up.begin(Rs.sand(), print(), [R.Rate{{n, d}}], t, l)):
  match l:
    case B.Luck{{+os, +us}}:
      %begins(t, os, us, n, d) : Ready(t, n, d, _)
      %settled(t, os, n, d) : Ready(t, n, d, _)
      ovens(t, os, n, d, B.permute($Os 0n), {ways(OV[0])}), B.permute($Os 2n), {ways(OV[2])}), B.permute($Os 3n), {ways(OV[3])}), turned($Os 0n), {way(OV[0][0])}, {way(OV[0][1])}), turned($Os 2n), {way(OV[2][0])}, {way(OV[2][1])}), turned($Os 3n), {way(OV[3][0])}, {way(OV[3][1])}))
'''
o = o.replace('def begins_ready(t: M', 'def begins_ready(+t: M')
i = o.index('#= Raw4 ='); j = o.index('\n', i); o = o[:i] + o[j + 1:]
o = o.replace('$Os', 'B.row_at(os,')
open(H + 'ManyMade.src', 'w').write(o)
