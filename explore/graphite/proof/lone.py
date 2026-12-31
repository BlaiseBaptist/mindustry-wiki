"""Writes lone.src: a print of one press and one conveyor. The conveyor is inlet and outlet, so
it points out of the box and nothing hands coal to the press.

  python3 explore/graphite/proof/lone.py > explore/graphite/proof/lone.src
"""
ROT = ['East', 'North', 'West', 'South']
BACK = {'East': 'West', 'West': 'East', 'North': 'South', 'South': 'North'}
O = []
put = O.append
put('''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as S
import ./FloorTouch.bend as Tc
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./PressAim.bend as Am
import ./Rate.bend as Rate
import ./Timing.bend as T

# A print of one press and one conveyor. The conveyor has to be inlet and outlet, so it
# points out of the box, and nothing hands coal to the press. Written by
# explore/graphite/proof/lone.py and pre.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

#= Four = +e: Bool, +n: Bool, +w: Bool, +s: Bool
# ---- What a belt points at ----

def side_of(rot: Game.Rot, $Four) -> Bool:
  match rot:
    case Game.East{}:
      e
    case Game.North{}:
      n
    case Game.West{}:
      w
    case Game.South{}:
      s

def side_hit(e: Bool, n: Bool, w: Bool, s: Bool, rot: Game.Rot, h: Yes(Am.aims_side(M.toward(e, n, w, s), rot))) -> Yes(side_of(rot, e, n, w, s)):
  match e n w s rot:''')
for bits in range(16):
    v = [(bits >> i) & 1 for i in range(4)]
    first = next((i for i in range(4) if v[i]), None)
    pat = ' '.join('True{}' if x else 'False{}' for x in v)
    if first is None:
        for r in ROT:
            put(f'    case {pat} Game.{r}{{}}:\n      h')
    else:
        for i, r in enumerate(ROT):
            put(f'    case {pat} Game.{r}{{}}:\n      ' + ('{==}' if v[i] else 'h'))
put('''
# The press's corner is (a, b), the conveyor's place (u, v), the box from (l, d) to (r, t).
#= Spot = +a: Nat, +b: Nat, +u: Nat, +v: Nat
#= spot = a, b, u, v
#= Box = +l: Nat, +d: Nat, +r: Nat, +t: Nat
#= box = l, d, r, t
#= Bd = B.Bounds{l, d, r, t}
#= In = Yes(Z.cell_in($Bd, a, b))
#= In1 = Yes(Z.cell_in($Bd, 1n+a, 1n+b))
#= Free = M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n))
#= Out = Yes(B.looks_out($Bd, u, v,
#= Coal = G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, pt, pl}
#= Rest = +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>
#= rest = pr, ps, pt, pl
#= Belt = G.Tile{G.Conveyor{}, x, y, rot, qs, qt, ql}

def eq_up(+x: Nat, +y: Nat, +e: Yes(Nat.is_eq(x, y))) -> T.Le(x, y):
  A.le_of_eq(x, y, A.eq_of_is_eq(x, y, e))

def eq_dn(+x: Nat, +y: Nat, +e: Yes(Nat.is_eq(x, y))) -> T.Le(y, x):
  A.le_of_eq(y, x, Equal.sym(Nat, x, y, A.eq_of_is_eq(x, y, e)))

def lt_up(+x: Nat, +y: Nat, +e: Yes(Nat.is_lt(x, y))) -> T.Le(1n+x, y):
  A.succ_le_of_lt(x, y, e)

def held(+u: Nat, +a: Nat, +lo: T.Le(a, u), +hi: T.Le(1n+u, Nat.add(a, 2n))) -> Yes(M.inside(u, a, 2n)):
  Z.both(Nat.is_le(a, u), Nat.is_lt(u, Nat.add(a, 2n)), lo, A.lt_of_succ_le(u, Nat.add(a, 2n), hi))

def taken($Spot, +f: $Free, +x: Yes(M.inside(u, a, 2n)), +y: Yes(M.inside(v, b, 2n))) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, M.inside(u, a, 2n) && M.inside(v, b, 2n), True{}, Equal.sym(Bool, M.inside(u, a, 2n) && M.inside(v, b, 2n), False{}, f), Z.both(M.inside(u, a, 2n), M.inside(v, b, 2n), x, y)))

# The four tests of touching, for a block of size 1 at (x, y) and the press.
#= Oy = Nat.is_lt(y, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(y, 1n))
#= Ox = Nat.is_lt(x, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(x, 1n))
def off_by($Spot, +x: Nat, +y: Nat, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, $Rest,
  no: Yes(side_of(rot, $Oy && Nat.is_eq(4n+a, Nat.add(x, 1n)), $Ox && Nat.is_eq(4n+b, Nat.add(y, 1n)), $Oy && Nat.is_eq(Nat.add(4n+a, 2n), x), $Ox && Nat.is_eq(Nat.add(4n+b, 2n), y))) -> Empty) ->
    Yes(Am.off_tile($Belt, $Coal)):
  Tc.or_r(S.misses($Belt, $Coal), Bool.not(Am.aims($Belt, $Coal, rot)), Tc.not_i(Am.aims($Belt, $Coal, rot), h =>
    no(side_hit($Oy && Nat.is_eq(4n+a, Nat.add(x, 1n)), $Ox && Nat.is_eq(4n+b, Nat.add(y, 1n)), $Oy && Nat.is_eq(Nat.add(4n+a, 2n), x), $Ox && Nat.is_eq(Nat.add(4n+b, 2n), y), rot, h))))
''')


def tests(X, Y, rot):
    """The test for rot: (over, equation left, equation right)."""
    oy = (f'Nat.is_lt({Y}, Nat.add(4n+b, 2n))', f'Nat.is_lt(4n+b, Nat.add({Y}, 1n))')
    ox = (f'Nat.is_lt({X}, Nat.add(4n+a, 2n))', f'Nat.is_lt(4n+a, Nat.add({X}, 1n))')
    return {'East': (oy, '4n+a', f'Nat.add({X}, 1n)'), 'North': (ox, '4n+b', f'Nat.add({Y}, 1n)'),
            'West': (oy, 'Nat.add(4n+a, 2n)', X), 'South': (ox, 'Nat.add(4n+b, 2n)', Y)}[rot]


def lin_of(t):
    """A Nat term written for @lin."""
    t = t.strip()
    if t.startswith('Nat.add('):
        x, k = t[8:-1].rsplit(', ', 1)
        return f'({lin_of(x)}) + {k[:-1]}'
    if '+' in t:
        k, v = t.split('+')
        return f'{k[:-1]} + {v}'
    return t


def start(X, Y, rot):
    (o1, o2), p, q = tests(X, Y, rot)
    e = f'Nat.is_eq({p}, {q})'
    return (f'      +eq = {{R.and_r({o1} && {o2}, {e}, h) : Yes({e})}}\n', o1, o2, e, p, q)


def le_names(p, q):
    return (f'{lin_of(p)} <= {lin_of(q)} : eq_up({p}, {q}, eq)', f'{lin_of(q)} <= {lin_of(p)} : eq_dn({p}, {q}, eq)')


FACTS = {'East': ('(1 + 1 + a) <= r', 'lt_up(1n+a, r, Z.in_r($box, 1n+a, 1n+b, i1))', 'r <= 1 + u', 'o'),
         'North': ('(1 + 1 + b) <= t', 'lt_up(1n+b, t, Z.in_t($box, 1n+a, 1n+b, i1))', 't <= 1 + v', 'o'),
         'West': ('l <= a', 'Z.in_l($box, a, b, i0)', 'u <= l', 'o'),
         'South': ('d <= b', 'Z.in_d($box, a, b, i0)', 'v <= d', 'o')}


def at(f, n):
    """The place n ahead of (4 + u, 4 + v) towards f."""
    return {'East': (f'{4+n}n+u', '4n+v'), 'North': ('4n+u', f'{4+n}n+v'), 'West': (f'{4-n}n+u', '4n+v'), 'South': ('4n+u', f'{4-n}n+v')}[f]


SIG = '$Spot, $Box, +i0: $In, +i1: $In1'


def clash(name, doc, place, rot, arg):
    """At place(f) a belt that goes rot(f) can't point at the press, when (u, v) is on the rim towards f."""
    put(f'# {doc}')
    put(f'def {name}({arg}: Game.Rot, {SIG}, $Rest, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +o: $Out {arg}))) ->')
    put(f'    Yes(Am.off_tile(G.Tile{{G.Conveyor{{}}, {place}, {rot}, qs, qt, ql}}, $Coal)):')
    put(f'  match {arg}:')


# 1. The conveyor itself.
clash('own_off', 'The conveyor itself: it points out of the box.', '4n+u, 4n+v', 'rot', 'rot')
for f in ROT:
    X, Y = '4n+u', '4n+v'
    s, o1, o2, e, p, q = start(X, Y, f)
    a, b = le_names(p, q)
    A1, P1, A2, P2 = FACTS[f]
    put(f'    case Game.{f}{{}}:\n      off_by($spot, {X}, {Y}, Game.{f}{{}}, qs, qt, ql, $rest, h => own_{f}($spot, $box, i0, i1, o, R.and_r({o1} && {o2}, {e}, h)))')
own_at = len(O)
put('')
LINK = 'ex(B.ahead(4n+u, 4n+v, f, %dn))'
for n, name, doc in ((1, 'next_off', 'The belt outside, one step ahead: it points at the conveyor, which is not the press.'),
                     (2, 'back_off', 'The belt two steps ahead points at the place one step ahead, outside the box.')):
    L = f'B.ahead(4n+u, 4n+v, f, {n}n)'
    put(f'# {doc}')
    put(f'def {name}(f: Game.Rot, {SIG}, $Rest, +free: $Free, +o: $Out f))) -> Yes(Am.off_tile(G.outside(G.Conveyor{{}}, {L}, B.back(f), None{{}}), $Coal)):')
    put('  match f:')
    for f in ROT:
        X, Y = at(f, n)
        g = BACK[f]
        s, o1, o2, e, p, q = start(X, Y, g)
        put(f'    case Game.{f}{{}}:\n      off_by($spot, {X}, {Y}, Game.{g}{{}}, None{{}}, None{{}}, Nil{{}}, $rest, h => {name[:4]}_{f}($spot, $box, i0, i1, free, o, h))')
    put('')
# The twelve sums, placed before their uses.
sums = []
for f in ROT:
    s, o1, o2, e, p, q = start('4n+u', '4n+v', f)
    a, b = le_names(p, q)
    A1, P1, A2, P2 = FACTS[f]
    use = a if f in ('West', 'South') else b
    sums.append(f'def own_{f}({SIG}, +o: $Out Game.{f}{{}})), +eq: Yes({e})) -> Empty:\n  M.clash(@lin{{1 <= 0 | {A1} : {P1} | {A2} : {P2} | {use}}})\n')
for n, name in ((1, 'next'), (2, 'back')):
    for f in ROT:
        X, Y = at(f, n)
        g = BACK[f]
        s, o1, o2, e, p, q = start(X, Y, g)
        a, b = le_names(p, q)
        A1, P1, A2, P2 = FACTS[f]
        T = tests(X, Y, g)
        typ = f'({o1} && {o2}) && {e}'
        out = f'def {name}_{f}({SIG}, +free: $Free, +o: $Out Game.{f}{{}})), +h: Yes({typ})) -> Empty:\n' + s.replace('      +eq', '  +eq')
        if n == 2:
            use = a if f in ('East', 'North') else b
            # East: (4 + a) + 2 == 6 + u; West: 4 + a == (2 + u) + 1.
            out += f'  M.clash(@lin{{1 <= 0 | {A1} : {P1} | {A2} : {P2} | {b if f in ("East", "North") else a}}})\n'
        else:
            out += f'  +ov = {{R.and_l({o1} && {o2}, {e}, h) : Yes({o1} && {o2})}}\n'
            hv = 'x' if f in ('East', 'West') else 'y'
            c, k, c2, k2 = ('u', 'a', 'v', 'b') if hv == 'x' else ('v', 'b', 'u', 'a')
            C2 = Y if hv == 'x' else X
            along = f'held({c}, {k}, @lin{{{k} <= {c} | {a}}}, @lin{{1 + {c} <= {k} + 2 | {b}}})'
            across = (f'held({c2}, {k2}, @lin{{{k2} <= {c2} | 1 + 4 + {k2} <= (4 + {c2}) + 1 : lt_up(4n+{k2}, Nat.add(4n+{c2}, 1n), R.and_r({o1}, {o2}, ov))}}, '
                      f'@lin{{1 + {c2} <= {k2} + 2 | 1 + 4 + {c2} <= (4 + {k2}) + 2 : lt_up(4n+{c2}, Nat.add(4n+{k2}, 2n), R.and_l({o1}, {o2}, ov))}})')
            xy = (along, across) if hv == 'x' else (across, along)
            out += f'  taken($spot, free, {xy[0]},\n    {xy[1]})\n'
        sums.append(out)
text = '\n'.join(O)
text = text.replace('# The conveyor itself: it points', '\n'.join(sums) + '\n# The conveyor itself: it points', 1)
print(text)
