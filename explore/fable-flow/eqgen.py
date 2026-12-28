#!/usr/bin/env python3
"""Writes the equality tests of model/Blocks.bend and their proofs (same_X, X_sound, X_same).

The text between the two marker lines of model/Blocks.bend is this script's output:
    python3 explore/fable-flow/eqgen.py > part.bend
Nothing is trusted from here: the kernel checks what it writes like any other proof.
"""

# name -> (test, sound, same); test is a format with {0} and {1}
KNOWN = {
    'Nat': ('Nat.is_eq({0}, {1})', 'M.nat_sound', 'M.nat_same'),
    'U32': ('U32.is_eq({0}, {1})', 'M.u32_sound', 'M.u32_same'),
    'Bool': ('M.same_bool({0}, {1})', 'M.bool_sound', 'M.bool_same'),
    'M.Item': ('M.same_item({0}, {1})', 'M.item_sound', 'M.item_same'),
    'M.Load': ('M.same_load({0}, {1})', 'M.load_sound', 'M.load_same'),
    'Maybe<&2, Nat>': ('M.same_port({0}, {1})', 'M.port_sound', 'M.port_same'),
    '+List<Nat>': ('M.same_nats({0}, {1})', 'M.nats_sound', 'M.nats_same'),
    'Rate.Rate': ('M.same_rate({0}, {1})', 'M.rate_sound', 'M.rate_same'),
}

# type, short name, constructors: (name, [field types])
TYPES = [
    ('Game.Rot', 'rot', [('Game.East', []), ('Game.North', []), ('Game.West', []), ('Game.South', [])]),
    ('Maybe<&2, M.Item>', 'held', [('None', []), ('Some', ['M.Item'])]),
    ('Parcel', 'parcel', [('Parcel', ['M.Item', 'Nat'])]),
    ('+List<Parcel>', 'parcels', 'Parcel'),
    ('Partner', 'partner', [('Partner', ['Nat', 'Game.Rot', 'Nat'])]),
    ('+List<Partner>', 'partners', 'Partner'),
    ('Cell', 'cell', [
        ('Belt', ['M.Load', 'U32', 'Nat']),
        ('Smelt', ['Nat', 'Nat', 'Nat', 'U32', 'Nat']),
        ('Held', ['Maybe<&2, M.Item>', 'Nat', 'Bool', 'Nat', 'Nat', 'Nat', 'Nat']),
        ('Lanes', ['Bool', '+List<Parcel>', '+List<Parcel>', '+List<Parcel>', '+List<Parcel>']),
        ('Stock', ['Nat', 'Nat', 'Nat', 'M.Item', 'Nat', '+List<Parcel>', 'Nat', 'Bool']),
        ('Flips', ['Bool', 'Bool', 'Bool', 'Bool']),
        ('Lift', ['U32', 'M.Item', '+List<Partner>']),
        ('Tray', ['Maybe<&2, M.Item>', 'Nat', 'Bool', 'Nat', 'Nat', 'Nat']),
        ('Still', []),
    ]),
    ('+List<Cell>', 'cells', 'Cell'),
    ('State', 'state', [('State', ['+List<Cell>', '+List<Nat>', '+List<Nat>', 'Nat', 'Bool', 'Bool'])]),
    ('Way', 'way', [('Way', ['Nat', 'Game.Rot'])]),
    ('+List<Way>', 'ways', 'Way'),
    ('Maybe<&2, Way>', 'link', [('None', []), ('Some', ['Way'])]),
    ('Four', 'four', [('Four', ['Maybe<&2, Nat>'] * 4)]),
    ('Sides', 'sides', [('Sides', ['Bool'] * 4)]),
    ('Valve', 'valve', [('Sort', []), ('Invert', []), ('Over', []), ('Under', [])]),
    ('Dock', 'dock', [('Hauls', []), ('Loads', []), ('Unloads', [])]),
    ('Part', 'part', [
        ('Track', ['U32', 'Bool', 'Game.Rot', 'Maybe<&2, Nat>', 'Bool']),
        ('Oven', ['Bool', 'U32', 'U32', '+List<Way>']),
        ('Hub', ['+List<Way>']),
        ('Cross', ['Four']),
        ('Span', ['Bool', 'Bool', 'Maybe<&2, Way>', 'Sides', '+List<Way>']),
        ('Gate', ['Valve', 'Maybe<&2, M.Item>', 'Four']),
        ('Lifter', ['Maybe<&2, M.Item>', 'U32', 'U32']),
        ('Stack', ['Dock', 'Maybe<&2, Nat>', '+List<Way>']),
        ('Sink', []),
        ('Fixed', []),
    ]),
    ('+List<Part>', 'parts', 'Part'),
    ('Feed', 'feed', [('Feed', ['Maybe<&2, Nat>', 'Game.Rot', 'Nat', 'M.Item', 'Rate.Rate'])]),
    ('+List<Feed>', 'feeds', 'Feed'),
    ('Plant', 'plant', [('Plant', ['+List<Part>', '+List<Feed>'])]),
    ('Live', 'live', [('Live', ['Plant', 'State'])]),
]

out = []


def con(name, args):
    return name + '{' + ', '.join(args) + '}'


def chain(tests):
    """a && (b && (c ...))"""
    if len(tests) == 1:
        return tests[0]
    return tests[0] + ' && (' + chain(tests[1:]) + ')'


def rest_of(tests):
    return chain(tests) if len(tests) == 1 else chain(tests)


def data(ty, short, cons):
    test, sound, same = f'same_{short}({{0}}, {{1}})', f'{short}_sound', f'{short}_same'
    KNOWN[ty] = (test, sound, same)
    names = lambda p, n: [f'{p}{i}' for i in range(n)]
    out.append(f'def same_{short}(x: {ty}, y: {ty}) -> Bool:\n  match x y:')
    for c, fields in cons:
        n = len(fields)
        a, b = names('a', n), names('b', n)
        tests = [KNOWN[f][0].format(a[i], b[i]) for i, f in enumerate(fields)]
        out.append(f'    case {con(c, a)} {con(c, b)}:\n      ' + (chain(tests) if tests else 'True{}'))
    if len(cons) > 1:
        out.append('    case _ _:\n      False{}')
    out.append('')
    out.append(f'def {sound}(x: {ty}, y: {ty}, +ok: M.Yes(same_{short}(x, y))) -> {{x == y : {ty}}}:\n  match x y:')
    for c, fields in cons:
        for d, others in cons:
            n, m = len(fields), len(others)
            a, b = names('a', n), names('b', m)
            if c != d:
                out.append(f'    case {con(c, a)} {con(d, b)}:\n'
                           f'      Empty.absurd({{{con(c, a)} == {con(d, b)} : {ty}}}, M.clash(ok))')
                continue
            if n == 0:
                out.append(f'    case {con(c, a)} {con(d, b)}:\n      {{==}}')
                continue
            tests = [KNOWN[f][0].format(a[i], b[i]) for i, f in enumerate(fields)]
            lines = [f"    case {con(c, ['+' + v for v in a])} {con(d, ['+' + v for v in b])}:"]
            proofs, prev = [], 'ok'
            for i in range(n - 1):
                rest = chain(tests[i + 1:])
                lines.append(f'      s{i} = M.left({tests[i]}, {rest}, {prev})')
                last = i == n - 2
                lines.append(f"      {'' if last else '+'}r{i} = M.right({tests[i]}, {rest}, {prev})")
                proofs.append(f's{i}')
                prev = f'r{i}'
            proofs.append(prev)
            for i, f in enumerate(fields):
                goal = con(c, a[:i] + ['_'] + b[i + 1:])
                lines.append(f'      %{KNOWN[f][1]}({a[i]}, {b[i]}, {proofs[i]}) : {{{con(c, a)} == {goal} : {ty}}}')
            lines.append('      {==}')
            out.append('\n'.join(lines))
    out.append('')
    out.append(f'def {same}(x: {ty}) -> M.Yes(same_{short}(x, x)):\n  match x:')
    for c, fields in cons:
        n = len(fields)
        a = names('a', n)
        if n == 0:
            out.append(f'    case {con(c, a)}:\n      {{==}}')
            continue
        tests = [KNOWN[f][0].format(a[i], a[i]) for i, f in enumerate(fields)]

        def joined(i):
            me = f'{KNOWN[fields[i]][2]}({a[i]})'
            if i == n - 1:
                return me
            return f'M.joined({tests[i]}, {chain(tests[i + 1:])}, {me}, {joined(i + 1)})'
        out.append(f"    case {con(c, ['+' + v for v in a])}:\n      {joined(0)}")
    out.append('')


def listing(ty, short, item):
    t, s, r = KNOWN[item]
    KNOWN[ty] = (f'same_{short}({{0}}, {{1}})', f'{short}_sound', f'{short}_same')
    head = t.format('a', 'u')
    out.append(f'''def same_{short}(x: {ty}, y: {ty}) -> Bool:
  match x y:
    case Nil{{}} Nil{{}}:
      True{{}}
    case Con{{a, b}} Con{{u, v}}:
      {head} && same_{short}(b, v)
    case _ _:
      False{{}}

def {short}_sound(x: {ty}, y: {ty}, +ok: M.Yes(same_{short}(x, y))) -> {{x == y : {ty}}}:
  match x y:
    case Nil{{}} Nil{{}}:
      {{==}}
    case Nil{{}} Con{{u, v}}:
      Empty.absurd({{Nil{{}} == Con{{u, v}} : {ty}}}, M.clash(ok))
    case Con{{a, b}} Nil{{}}:
      Empty.absurd({{Con{{a, b}} == Nil{{}} : {ty}}}, M.clash(ok))
    case Con{{+a, +b}} Con{{+u, +v}}:
      s0 = M.left({head}, same_{short}(b, v), ok)
      r0 = M.right({head}, same_{short}(b, v), ok)
      %{s}(a, u, s0) : {{Con{{a, b}} == Con{{_, v}} : {ty}}}
      %{short}_sound(b, v, r0) : {{Con{{a, b}} == Con{{a, _}} : {ty}}}
      {{==}}

def {short}_same(x: {ty}) -> M.Yes(same_{short}(x, x)):
  match x:
    case Nil{{}}:
      {{==}}
    case Con{{+a, +b}}:
      M.joined({t.format('a', 'a')}, same_{short}(b, b), {r}(a), {short}_same(b))
''')


for ty, short, cons in TYPES:
    if isinstance(cons, str):
        listing(ty, short, cons)
    else:
        data(ty, short, cons)
print('\n'.join(out))
