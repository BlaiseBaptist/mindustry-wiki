"""Expands two shorthands in a Bend source and prints the result:

  python3 explore/graphite/proof/pre.py explore/graphite/proof/sums.src > model/PressSums.bend

@le{d + 90k <= 45(ak + nk) + g}            the statement, as Timing.Le of two sums
@lin{goal | fact : proof | fact : proof}   Timing.lin, which proves goal from the facts

"$word" stands for the text in the line "#= word = text" of the source.

"#use P: a b C" makes a( and a{ into P.a( and P.a{, and C into P.C everywhere.

@find{goal | fact : proof | ...}           the same as @lin, but it looks for the facts it needs and how often

"#for A=x; B=y | A=z; B=w" up to "#end" repeats the text between, with <A> and <B> filled in.

"#include FILE" is replaced by that file, which lies beside the source.

A number before a name or a bracket multiplies. What a name stands for is in lines
"#: name = term" of the source (they are left out of the result); others stand for themselves.
"""
import itertools
import os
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


def flat(e, by=1, out=None):
    out = {} if out is None else out
    if e[0] == '+':
        flat(e[1], by, out)
        flat(e[2], by, out)
    elif e[0] == '*':
        flat(e[2], by * e[1], out)
    else:
        x, n = ('', e[1]) if e[0] == 'k' else (e[1], 1)
        out[x] = out.get(x, 0) + by * n
    return out


def find(body):
    """The kernel checks the result, this only looks for it."""
    goal, *facts = split(body)

    def room(s):
        a, b = map(flat, sides(s))
        return {x: b.get(x, 0) - a.get(x, 0) for x in {*a, *b}}
    g, fs = room(goal), [room(f.split(':', 1)[0]) for f in facts]
    for n in range(8):
        for pick in itertools.combinations_with_replacement(range(len(facts)), n):
            if all(v - sum(fs[i].get(x, 0) for i in pick) >= 0 for x, v in g.items()) and all(sum(fs[i].get(x, 0) for i in pick) <= 0 for i in pick for x in fs[i] if x not in g):
                return lin('|'.join([goal] + [facts[i] for i in pick]))
    raise SystemExit(f'not found: {body}')


def expand(s):
    out = ''
    while True:
        m = re.search(r'@(le|lin|find)\{', s)
        if not m:
            return out + s
        i, depth = m.end(), 1
        while depth:
            depth += {'{': 1, '}': -1}.get(s[i], 0)
            i += 1
        body = s[m.end():i - 1]
        out += s[:m.start()] + {'le': le, 'lin': lin, 'find': find}[m[1]](body)
        s = s[i:]


src = open(sys.argv[1]).read()
while re.search(r'^#include ', src, re.M):
    src = re.sub(r'^#include (\S+)\n', lambda m: open(os.path.join(os.path.dirname(sys.argv[1]), m[1])).read(), src, flags=re.M)


def each(m):
    out = ''
    for v in m[1].split(' | '):
        t = m[2]
        for kv in reversed(v.split('; ')):
            k, x = kv.split('=', 1)
            t = t.replace(f'<{k.strip()}>', x.strip())
        out += t
    return out


loops = len(re.findall(r'^#for ', src, re.M))
src, done = re.subn(r'^#for ([^\n]*)\n(.*?)^#end\n', each, src, flags=re.M | re.S)
assert done == loops and not re.search(r'^#(for |end)', src, re.M), 'a #for without its #end'
for n, t in re.findall(r'^#: (\w+) = (.*)$', src, re.M):
    names[n] = t
src = re.sub(r'^#: .*\n', '', src, flags=re.M)
words = dict(re.findall(r'^#= (\w+) = (.*)$', src, re.M))
src = re.sub(r'^#= .*\n', '', src, flags=re.M)
for _ in range(8):
    src = re.sub(r'\$(\w+)', lambda m: words[m[1]], src)
uses = re.findall(r'^#use (\w+): (.*)$', src, re.M)
src = re.sub(r'^#use .*\n', '', src, flags=re.M)
for mod, ws in uses:
    for w in ws.split():
        pat = rf'(?<![\w.]){w}' + (r'\b' if w[0].isupper() else r'(?=[({])')
        src = re.sub(pat, f'{mod}.{w}', src)
        names = {n: re.sub(pat, f'{mod}.{w}', t) for n, t in names.items()}
sys.stdout.write(expand(src))
