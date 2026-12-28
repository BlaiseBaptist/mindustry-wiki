#!/usr/bin/env python3
"""Writes model/FourRuns.bend: part1.bend (hand-written) followed by the generated closed forms.
Run from the repository root: python3 explore/fable-whole/fourruns/gen.py"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))

F = ['a', 's', 'm', 'pr', 'tn', 'b1', 'lo1', 'n1', 'b2', 'lo2', 'n2', 'b3', 'lo3', 'n3', 'n5', 'n6']
T = {'a': 'Nat', 's': 'Nat', 'm': 'Nat', 'pr': 'U32', 'tn': 'Nat', 'b1': 'Pos', 'lo1': 'U32', 'n1': 'Nat',
     'b2': 'Pos', 'lo2': 'U32', 'n2': 'Nat', 'b3': 'Pos', 'lo3': 'U32', 'n3': 'Nat', 'n5': 'Nat', 'n6': 'Nat'}

def Z(**kw):
    return 'Z{' + ', '.join(kw.get(f, f) for f in F) + '}'

def zp(skip=()):
    "parameters for the fields of Z, all reusable"
    return ', '.join('+%s: %s' % (f, T[f]) for f in F if f not in skip)

def za(**kw):
    "arguments for the fields of Z"
    return ', '.join(kw.get(f, f) for f in F)

def za_skip(skip, **kw):
    return ', '.join(kw.get(f, f) for f in F if f not in skip)

def zpat():
    return ', '.join('+' + f for f in F)

ENV = '+g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick'
ENVA = 'g, fu, near, t'
WP = '+done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool'
WA = 'done, todo, sold, lost'
PARTS = 'parts(g, fu, near)'

def W(z=None, done='done', todo='todo', sold='sold', lost='lost'):
    return 'work(%s, %s, %s, %s, %s)' % (z or Z(), done, todo, sold, lost)

out = []
def emit(s):
    out.append(s.strip('\n') + '\n')

exec(open(os.path.join(HERE, 'sections.py')).read())

sys.path.insert(0, HERE)
import belts, line, lists, feed, clock, loop, tick, final
LINES = line.common() + line.line(40) + line.line(20) + lists.text() + feed.common() + feed.feed(40, 1) + feed.feed(20, 2) + clock.text() + loop.text() + tick.text() + final.text()
emit(belts.text())
emit(LINES)

text = open(os.path.join(HERE, 'part1.bend')).read().rstrip('\n') + '\n\n' + '\n'.join(out)
open(os.path.join(ROOT, 'model', 'FourRuns.bend'), 'w').write(text)
print(len(text.split('\n')), 'lines')
