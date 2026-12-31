"""Expands two shorthands in a Bend source and prints the result:

  python3 explore/fluids/proof/pre.py explore/fluids/proof/sums.src > model/FluidSums.bend

@le{d + 90k <= 45(ak + nk) + g}            the statement, as Timing.Le of two sums
@lin{goal | fact : proof | fact : proof}   Timing.lin, which proves goal from the facts

"$word" stands for the text in the line "#= word = text" of the source.

A line "for +a: X, +b: Y" of a law becomes one line for each.

"#use P: a b C" makes a( and a{ into P.a( and P.a{, and C into P.C everywhere.

After explore/graphite/proof/pre.py of claude/bend2-graphite 00a7d5c.

A number before a name or a bracket multiplies. What a name stands for is in lines
"#: name = term" of the source (they are left out of the result); others stand for themselves.
"""
import re
import sys

names = {}


def parse(s):
    toks = re.findall(r'\d+|[A-Za-z_]\w*|[()+]', s)
    pos = 0

    def summ():
        nonlocal pos
        e = fact()
        while pos < len(toks) and toks[pos] == '+':
            pos += 1
            e = ('+', e, fact())
        return e

    def fact():
        nonlocal pos
        t = toks[pos]
        pos += 1
        if t.isdigit():
            if pos < len(toks) and toks[pos] not in '+)':
                return ('*', int(t), fact())
            return ('k', int(t))
        if t == '(':
            e = summ()
            assert toks[pos] == ')'
            pos += 1
            return e
        return ('v', t)
    e = summ()
    assert pos == len(toks), s
    return e


def term(e):
    if e[0] == '+':
        return f'Nat.add({term(e[1])}, {term(e[2])})'
    if e[0] == '*':
        return f'Nat.mul({e[1]}n, {term(e[2])})'
    if e[0] == 'k':
        return f'{e[1]}n'
    return names.get(e[1], e[1])


def expr(e, atoms):
    if e[0] == '+':
        return f'T.Plus{{{expr(e[1], atoms)}, {expr(e[2], atoms)}}}'
    if e[0] == '*':
        return f'T.Times{{{e[1]}n, {expr(e[2], atoms)}}}'
    if e[0] == 'k':
        return f'T.K{{{e[1]}n}}'
    if e[1] not in atoms:
        atoms.append(e[1])
    return f'T.V{{{atoms.index(e[1])}n}}'


def sides(s):
    a, b = s.split('<=')
    return parse(a), parse(b)


def le(body):
    a, b = sides(body)
    return f'T.Le({term(a)}, {term(b)})'


def split(body):
    out, depth, last = [], 0, 0
    for i, c in enumerate(body):
        if c in '({[':
            depth += 1
        elif c in ')}]':
            depth -= 1
        elif c == '|' and depth == 0:
            out.append(body[last:i])
            last = i + 1
    return out + [body[last:]]


def lin(body):
    goal, *facts = split(body)
    atoms = []

    def claim(s):
        a, b = sides(s)
        return f'T.Claim{{{expr(a, atoms)}, {expr(b, atoms)}}}'
    g = claim(goal)
    cs, ps = [], []
    for f in facts:
        c, p = f.split(':', 1)
        cs.append(claim(c))
        ps.append(expand(p.strip()))
    tup = 'Unit{}'
    for p in reversed(ps):
        tup = f'({p}, {tup})'
    return f'T.lin({g}, [{", ".join(cs)}], [{", ".join(names.get(a, a) for a in atoms)}], {tup}, {{==}})'


def expand(s):
    out = ''
    while True:
        m = re.search(r'@(le|lin)\{', s)
        if not m:
            return out + s
        i, depth = m.end(), 1
        while depth:
            depth += {'{': 1, '}': -1}.get(s[i], 0)
            i += 1
        body = s[m.end():i - 1]
        out += s[:m.start()] + (le(body) if m[1] == 'le' else lin(body))
        s = s[i:]


src = open(sys.argv[1]).read()
for n, t in re.findall(r'^#: (\w+) = (.*)$', src, re.M):
    names[n] = t
src = re.sub(r'^#: .*\n', '', src, flags=re.M)
words = dict(re.findall(r'^#= (\w+) = (.*)$', src, re.M))
src = re.sub(r'^#= .*\n', '', src, flags=re.M)
for _ in range(8):
    src = re.sub(r'\$(\w+)', lambda m: words[m[1]], src)
src = re.sub(r'^  for (\+?\w+: .*)$', lambda m: '\n'.join('  for ' + x for x in re.split(r', (?=\+?\w+: )', m[1])), src, flags=re.M)
uses = re.findall(r'^#use (\w+): (.*)$', src, re.M)
src = re.sub(r'^#use .*\n', '', src, flags=re.M)
for mod, ws in uses:
    for w in ws.split():
        src = re.sub(rf'(?<![\w.]){w}' + (r'\b' if w[0].isupper() else r'(?=[({])'), f'{mod}.{w}', src)
sys.stdout.write(expand(src))
