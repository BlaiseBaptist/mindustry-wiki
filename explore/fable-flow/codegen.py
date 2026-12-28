#!/usr/bin/env python3
"""Writes the bit codes of a Blocks state and the proofs that they can be read back.

For every type X of a State: bits_X(k, r) puts the bits of k before r, and X_bits_inj says that equal
bits mean equal values and equal rests. The text between the two "codegen" marker lines of
model/Blocks.bend is this script's output:
    python3 explore/fable-flow/codegen.py > part.bend
It follows put_cell and cell_inj of model/Machine.bend. Nothing is trusted from here: the kernel
checks what it writes like any other proof.
"""

# type -> (put, inj) that exist already
KNOWN = {
    'Nat': ('M.put_nat', 'M.nat_inj'),
    'U32': ('M.put_u32', 'M.u32_inj'),
    'Bool': ('M.put_bool', 'M.bool_inj'),
    'M.Item': ('M.put_item', 'M.item_inj'),
    'M.Load': ('M.put_load', 'M.load_inj'),
    '+List<Nat>': ('M.put_nats', 'M.nats_inj'),
}

# type, short name, constructors (name, [field types]) or the element type of a list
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
]

B = 'M.Bits()'
out = []


def put(t):
    return KNOWN[t][0]


def inj(t):
    return KNOWN[t][1]


def con(name, args):
    return name + '{' + ', '.join(args) + '}'


def chain(types, names, rest):
    """put_f1(a, put_f2(b, ... rest))"""
    text = rest
    for t, n in reversed(list(zip(types, names))):
        text = f'{put(t)}({n}, {text})'
    return text


def tag(i, n):
    """Constructor i of n: i times False, then True unless it is the last."""
    return ['False{}'] * i + (['True{}'] if i < n - 1 else [])


def tagged(bits, body):
    return ' <> '.join(bits + [body])


def fields_inj(typ, short, cname, types, extra=None):
    """The lemma for one constructor: its fields are read back one after the other."""
    n = len(types)
    a = [f'a{i}' for i in range(n)]
    b = [f'b{i}' for i in range(n)]
    pa = [chain(types[i:], a[i:], 'r') for i in range(n + 1)]
    pb = [chain(types[i:], b[i:], 's') for i in range(n + 1)]
    params = ', '.join(f'+{x}: {t}' for x, t in zip(a, types)) + ', ' + ', '.join(f'+{x}: {t}' for x, t in zip(b, types))
    last = f',\n  last: {{{pa[n - 1]} == {pb[n - 1]} : {B}}} -> M.Same({types[-1]}, {a[-1]}, {b[-1]}, r, s)' if extra else ''
    out.append(f'def {short}_{cname.split(".")[-1].lower()}_bits_inj({params},\n  +r: {B}, +s: {B}, +e0: {{{pa[0]} == {pb[0]} : {B}}}{last}) ->\n'
               f'    M.Same({typ}, {con(cname, a)}, {con(cname, b)}, r, s):')
    for i in range(n):
        call = f'last(e{i})' if extra and i == n - 1 else f'{inj(types[i])}({a[i]}, {b[i]}, {pa[i + 1]}, {pb[i + 1]}, e{i})'
        out.append(f'  +p{i} = {{{call} :\n    M.Same({types[i]}, {a[i]}, {b[i]}, {pa[i + 1]}, {pb[i + 1]})}}')
        eq = f'{{{pa[i + 1]} == {pb[i + 1]} : {B}}}'
        out.append(f'  +e{i + 1} = {{M.snd({{{a[i]} == {b[i]} : {types[i]}}}, {eq}, p{i}) : {eq}}}')
    out.append('  ((')
    for i in range(n):
        eq = f'{{{pa[i + 1]} == {pb[i + 1]} : {B}}}'
        mixed = a[:i] + ['_'] + b[i + 1:]
        out.append(f'    %M.fst({{{a[i]} == {b[i]} : {types[i]}}}, {eq}, p{i}) : {{{con(cname, a)} == {con(cname, mixed)} : {typ}}};')
    out.append(f'    {{==}}), e{n})')
    out.append('')


def strip(bits, body_a, body_b, proof):
    """Takes equal leading bits off both sides of the equation `proof`."""
    for k, bit in enumerate(bits):
        rest = bits[k + 1:]
        proof = f'M.tails({bit}, {bit}, {tagged(rest, body_a)}, {tagged(rest, body_b)}, {proof})'
    return proof


def data(typ, short, cons):
    n = len(cons)
    out.append(f'def bits_{short}(k: {typ}, r: {B}) -> {B}:')
    out.append('  match k:')
    for i, (cname, types) in enumerate(cons):
        names = [f'a{j}' for j in range(len(types))]
        out.append(f'    case {con(cname, names)}:')
        out.append(f'      {tagged(tag(i, n), chain(types, names, "r"))}')
    out.append('')
    KNOWN[typ] = (f'bits_{short}', f'{short}_bits_inj')
    for cname, types in cons:
        if types:
            fields_inj(typ, short, cname, types)
    out.append(f'def {short}_bits_inj(k: {typ}, l: {typ}, +r: {B}, +s: {B}, +ok: {{bits_{short}(k, r) == bits_{short}(l, s) : {B}}}) ->\n'
               f'    M.Same({typ}, k, l, r, s):')
    out.append('  match k l:')
    for i, (ca, ta) in enumerate(cons):
        a = [f'a{j}' for j in range(len(ta))]
        for j, (cb, tb) in enumerate(cons):
            b = [f'b{k}' for k in range(len(tb))]
            body_a, body_b = chain(ta, a, 'r'), chain(tb, b, 's')
            out.append(f'    case {con(ca, ["+" + x for x in a])} {con(cb, ["+" + x for x in b])}:')
            if i == j:
                proof = strip(tag(i, n), body_a, body_b, 'ok')
                if ta:
                    out.append(f'      {short}_{ca.split(".")[-1].lower()}_bits_inj({", ".join(a + b)}, r, s, {proof})')
                else:
                    out.append(f'      ({{==}}, {proof})')
                continue
            low = min(i, j)
            rest_a = tagged(tag(i, n)[low:], body_a)
            rest_b = tagged(tag(j, n)[low:], body_b)
            proof = strip(['False{}'] * low, rest_a, rest_b, 'ok')
            # after the common Falses one side starts with True, the other with False
            if i < j:
                clash = f'M.split_tf({body_a}, {tagged(tag(j, n)[low + 1:], body_b)}, {proof})'
            else:
                clash = f'M.split_ft({tagged(tag(i, n)[low + 1:], body_a)}, {body_b}, {proof})'
            out.append(f'      Empty.absurd(M.Same({typ}, {con(ca, a)}, {con(cb, b)}, r, s),\n        {clash})')
    out.append('')


def listed(typ, short, elem):
    p, q = put(elem), inj(elem)
    me = f'bits_{short}'
    out.append(f'def {me}(k: {typ}, r: {B}) -> {B}:')
    out.append('  match k:\n    case Nil{}:\n      False{} <> r\n    case Con{a, b}:')
    out.append(f'      True{{}} <> {p}(a, {me}(b, r))')
    out.append('')
    out.append(f'def {short}_con_bits_inj(+a: {elem}, +b: {typ}, +u: {elem}, +v: {typ},\n'
               f'  +r: {B}, +s: {B}, +e0: {{{p}(a, {me}(b, r)) == {p}(u, {me}(v, s)) : {B}}},\n'
               f'  last: {{{me}(b, r) == {me}(v, s) : {B}}} -> M.Same({typ}, b, v, r, s)) ->\n'
               f'    M.Same({typ}, Con{{a, b}}, Con{{u, v}}, r, s):')
    eq1 = f'{{{me}(b, r) == {me}(v, s) : {B}}}'
    out.append(f'  +p0 = {{{q}(a, u, {me}(b, r), {me}(v, s), e0) :\n    M.Same({elem}, a, u, {me}(b, r), {me}(v, s))}}')
    out.append(f'  +e1 = {{M.snd({{a == u : {elem}}}, {eq1}, p0) : {eq1}}}')
    out.append(f'  +p1 = {{last(e1) :\n    M.Same({typ}, b, v, r, s)}}')
    out.append(f'  +e2 = {{M.snd({{b == v : {typ}}}, {{r == s : {B}}}, p1) : {{r == s : {B}}}}}')
    out.append('  ((')
    out.append(f'    %M.fst({{a == u : {elem}}}, {eq1}, p0) : {{Con{{a, b}} == Con{{_, v}} : {typ}}};')
    out.append(f'    %M.fst({{b == v : {typ}}}, {{r == s : {B}}}, p1) : {{Con{{a, b}} == Con{{a, _}} : {typ}}};')
    out.append('    {==}), e2)')
    out.append('')
    out.append(f'def {short}_bits_inj(k: {typ}, l: {typ}, +r: {B}, +s: {B}, +ok: {{{me}(k, r) == {me}(l, s) : {B}}}) ->\n'
               f'    M.Same({typ}, k, l, r, s):')
    out.append('  match k l:')
    out.append('    case Nil{} Nil{}:\n      ({==}, M.tails(False{}, False{}, r, s, ok))')
    out.append(f'    case Nil{{}} Con{{+u, +v}}:\n      Empty.absurd(M.Same({typ}, Nil{{}}, Con{{u, v}}, r, s),\n'
               f'        M.split_ft(r, {p}(u, {me}(v, s)), ok))')
    out.append(f'    case Con{{+a, +b}} Nil{{}}:\n      Empty.absurd(M.Same({typ}, Con{{a, b}}, Nil{{}}, r, s),\n'
               f'        M.split_tf({p}(a, {me}(b, r)), s, ok))')
    out.append(f'    case Con{{+a, +b}} Con{{+u, +v}}:\n      {short}_con_bits_inj(a, b, u, v, r, s, '
               f'M.tails(True{{}}, True{{}}, {p}(a, {me}(b, r)), {p}(u, {me}(v, s)), ok), x => {short}_bits_inj(b, v, r, s, x))')
    out.append('')
    KNOWN[typ] = (me, f'{short}_bits_inj')


for typ, short, spec in TYPES:
    if isinstance(spec, str):
        listed(typ, short, spec)
    else:
        data(typ, short, spec)
print('\n'.join(out), end='')
