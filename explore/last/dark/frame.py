#!/usr/bin/env python3
"""Writes model/LastStay.bend: model/LastFrame.bend with another thing looked for in a bridge or phase conveyor, that its count stands at 0, and
without the place in the order. usage: python3 explore/last/dark/frame.py > model/LastStay.bend   (from the top of the repository)"""
import re, sys
s = open('model/LastFrame.bend').read()
def sub(a, b, n=1):
    global s
    assert s.count(a) == n, (a, s.count(a)); s = s.replace(a, b)
def body(name, new):
    global s
    m = re.search(rf'(?ms)^(def {re.escape(name)}\(.*?:\n)(  .*?)(?=\n\S|\Z)', s); i = s.index('\n', m.start())
    while not s[m.start():i].endswith(':'): i = s.index('\n', i+1)
    j = re.compile(r'\n(?=\S)').search(s, i+1).start(); s = s[:i+1] + new + '\n' + s[j:]
i = s.index('# What an update of one block'); j = s.index('# ---- What is watched')
s = s[:i] + '''# A bridge or phase conveyor counts only in its own update. As model/LastFrame.bend, with another thing looked for in the watched block j:
# that its count stands at 0 (Turn). Where j stands in the order plays no part (lined). Written by explore/last/dark/frame.py.

''' + s[j:]
sub('  # The next search of the neighbours starts at the first one.\n', '  # The count of a bridge or phase conveyor stands at 0.\n')
sub('def stock_eye(y: Eye, turn: Nat)', 'def stock_eye(y: Eye, count: Nat)'); sub('      Nat.is_eq(turn, 0n)\n', '      Nat.is_eq(count, 0n)\n')
sub('      stock_eye(y, turn)\n', '      stock_eye(y, count)\n'); sub('M.Yes(stock_eye(y, turn))', 'M.Yes(stock_eye(y, count))')
sub('# Block j is still in the order of this tick (now), or in it, done with, or asleep.\n', '# Nothing is asked of its place in the order.\n')
body('lined', '  True{}'); body('line_set', '  {==}'); body('line_done', '  {==}')
a = s.index('        or_else(B.has_nat(todo, j), rest, M.Yes(B.has_nat(M.swap(todo), j) || rest)'); b = s.index('    case False{}', a); s = s[:a] + '        {==})\n' + s[b:]
s = s.replace("What is seen in block j is still there after the update of any other block i, and j still waits.", 'What is seen in block j is still there after the update of any other block i.')
sys.stdout.write(s)
