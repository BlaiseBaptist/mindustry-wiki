#!/usr/bin/env python3
"""Writes model/NAME.bend from explore/units/bend/NAME.txt: only the inequalities are spelled out.

LE{A <= B}                          the type Le(A, B)
LIN{A <= B | h : C <= D | 7# k : ...}   a proof of A <= B from the sum of the facts h, k (seven times), by Timing.lin
Terms: numbers, names, [any Bend term], sums and 3*x. usage: lin.py NAME..."""
import re, sys, pathlib

def parse(s):
    toks = []; i = 0
    while i < len(s):
        c = s[i]
        if c.isspace(): i += 1
        elif c == '[':
            d = 0; j = i
            while True:
                d += (s[j] == '[') - (s[j] == ']'); j += 1
                if d == 0: break
            toks.append(('V', s[i + 1:j - 1].strip())); i = j
        elif c.isdigit(): m = re.match(r'\d+', s[i:]); toks.append(('K', m[0])); i += len(m[0])
        elif c in '+*()': toks.append((c, c)); i += 1
        else: m = re.match(r'[A-Za-z_][\w.]*', s[i:]); assert m, s[i:]; toks.append(('V', m[0])); i += len(m[0])
    def atom():
        k, v = toks.pop(0)
        if k == '(': e = add(); assert toks.pop(0)[0] == ')'; return e
        assert k in 'VK', s
        return (k, v)
    def mul():
        e = atom()
        if toks and toks[0][0] == '*': toks.pop(0); assert e[0] == 'K'; return ('*', e[1], mul())
        return e
    def add():
        e = mul()
        while toks and toks[0][0] == '+': toks.pop(0); e = ('+', e, mul())
        return e
    e = add(); assert not toks, (s, toks); return e

def nat(e):
    if e[0] == 'V': return e[1]
    if e[0] == 'K': return e[1] + 'n'
    if e[0] == '*': return f'Nat.mul({e[1]}n, {nat(e[2])})'
    return f'Nat.add({nat(e[1])}, {nat(e[2])})'

def term(e, vs):
    if e[0] == 'V':
        if e[1] not in vs: vs.append(e[1])
        return f'T.V{{{vs.index(e[1])}n}}'
    if e[0] == 'K': return f'T.K{{{e[1]}n}}'
    if e[0] == '*': return f'T.Times{{{e[1]}n, {term(e[2], vs)}}}'
    return f'T.Plus{{{term(e[1], vs)}, {term(e[2], vs)}}}'

def sides(s): a, b = s.split('<='); return parse(a), parse(b)
def split(s, by):
    out, d, cur = [], 0, ''
    i = 0
    while i < len(s):
        c = s[i]; d += (c in '([{') - (c in ')]}')
        if d == 0 and s.startswith(by, i): out.append(cur); cur = ''; i += len(by); continue
        cur += c; i += 1
    return out + [cur]

def lin(s):
    parts = split(s, '|'); vs = []
    claim = lambda t: 'T.Claim{%s, %s}' % tuple(term(e, vs) for e in sides(t))
    goal = claim(parts[0]); hyps = []; facts = 'Unit{}'; ps = []
    for p in parts[1:]:
        h = split(p, ' : '); c = h[-1]; h = ' : '.join(h[:-1]).strip(); m = re.match(r'(\d+)# ', h); n = 1
        if m: n = int(m[1]); h = h[m.end():]
        hyps += [claim(c)] * n; ps += [h] * n
    for h in reversed(ps): facts = f'({h}, {facts})'
    return f'T.lin({goal}, [{", ".join(hyps)}], [{", ".join(vs)}], {facts}, {{==}})'

def expand(s):
    while True:
        m = None
        for m in re.finditer(r'\b(LE|LIN)\{', s): pass
        if not m: return s
        d = 1; j = m.end()
        while d: d += (s[j] == '{') - (s[j] == '}'); j += 1
        body = ' '.join(s[m.end():j - 1].split())
        s = s[:m.start()] + (lin(body) if m[1] == 'LIN' else 'Le(%s, %s)' % tuple(nat(e) for e in sides(body))) + s[j:]

root = pathlib.Path(__file__).resolve().parents[2]
for n in sys.argv[1:]: (root / f'model/{n}.bend').write_text(expand((root / f'explore/units/bend/{n}.txt').read_text()))
