#!/usr/bin/env python3
"""port.py: writes model/GenYield*.bend, the budget of model/Yield.bend for the general model (GenBlocks).
Most of Yield is carried over by renaming; what differs is written out in port.src, a definition of the same name
replacing Yield's, `@drop NAME...` leaving some out, `@file NAME: FIRST` starting a new file at that definition."""
import os, re, sys
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, '..', '..', '..'); sys.path.insert(0, H)
from linarith import lin
from expand import work
y = open(R + '/model/Yield.bend').read(); gen = open(R + '/model/GenBlocks.bend').read()
own = set(re.findall(r'^(?:def|type) ([\w.]+)', gen, re.M)) | set(re.findall(r'^  ([A-Z]\w*)\{', gen, re.M))
CUT = '(?=^(?:def|law|type) )'
def defs(t):
    """(name, text) in order; the comment lines before a definition go with it."""
    out = []; note = []; cur = None
    for l in t.split('\n'):
        m = re.match(r'(def|law|type) ([\w.]+)', l)
        if m:
            cur = [m.group(2), note + [l]]; out.append(cur); note = []
        elif l.startswith('#'): note.append(l)
        elif cur and (l.startswith(' ') or l == '' or l == '"') and not note: cur[1].append(l)
        elif l.startswith(' '): cur[1] += note + [l]; note = []
        else: note = [n for n in note if n] and note + [l] if l else []
    return [(n, '\n'.join(ls).rstrip()) for n, ls in out]
CELLS = '''Belt{load, low, nap} Held{item, from, gate, age, turns} Lanes{seen, e0, n0, w3, s0} Stock{held, take, turn, buffer, count, had} Flips{e0, n0, w3, s0} Lift{timer, last, partners} Tray{last, count, full, cool, warm, turn} Still{}'''
def others(s):
    """@others r|TEXT: the cases of a Moved whose cell is no maker."""
    def go(m):
        return '\n'.join('    case G.Moved{G.%s, w}:\n      %s' % (c, m.group(1).replace('@c', 'G.Moved{G.%s, w}' % c)) for c in re.findall(r'\w+\{[^}]*\}', CELLS))
    return re.sub(r'^@others r\|(.*)$', go, s, flags=re.M)
def carry(name, s):
    turns = name.startswith(('hub', 'emptied'))
    new = 'turns' if turns else 'held'
    s = s.replace('Nat.add(sand, Nat.add(coal, silicon))', 'G.sum(held)')
    s = re.sub(r'\bB\.([A-Za-z][\w.]*)', lambda m: 'G.' + m.group(1) if m.group(1) in own else m.group(0), s)
    s = s.replace('M.Item', 'Nat').replace('M.Load', 'G.Load').replace('M.push', 'G.push').replace('M.same_item', 'Nat.is_eq').replace('M.item_sound', 'M.nat_sound')
    s = re.sub(r'\bM\.(Empty|One|Two|Three)\{', r'G.\1{', s)
    s = re.sub(r'G\.Held\{(\+?)(\w+), (\+?)from, (\+?)gate, (\+?)age, (\+?)sand, \+?coal, \+?silicon\}', r'G.Held{\1\2, \3from, \4gate, \5age, \6turns}', s)
    s = re.sub(r'B\.Smelt\{(\+?)coal, \+?sand, \+?made, ', r'G.Craft{\1mk, \1held, ', s)
    s = re.sub(r'\bcoal, sand, made\b', 'mk, held', s)
    s = re.sub(r'([+-]?)sand: Nat, [+-]?coal: Nat, [+-]?silicon: Nat', lambda m: m.group(1) + new + ': +List<Nat>', s)
    s = re.sub(r'(\+?)\bsand, \+?coal, \+?silicon\b', r'\1' + new, s)
    s = re.sub(r'B\.pick3\((\w+), (?:held|sand, coal, made|sand, coal, silicon)\)', r'G.nth0(held, \1)', s)
    s = s.replace('B.take3(', 'G.take_next(').replace('G.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}', 'G.Offer{G.held_items(held, 0n), open, None{}}')
    s = re.sub(r'B\.cycle\((\w+), \w+(, \w+)*\)', r'G.nth0(turns, \1)', s)
    s = s.replace('three(', 'dot(')
    s = re.sub(r'G\.Oven\{(\+?)(\w+), ', r'G.Oven{\1\2, \1late, ', s)
    s = re.sub(r'G\.Lifter\{(\+?)set, ', r'G.Lifter{\1set, \1kinds, \1grain, ', s)
    s = re.sub(r'\bG\.Sink\{\}', 'G.Sink{goal}', s)
    s = re.sub(r'(case (?:Some\{)?)G\.Sink\{goal\}', r'\1G.Sink{+goal}', s)
    s = s.replace('Nat.mul(sold, iw(g, M.Silicon{}))', 'Nat.mul(sold, sw(g, ps))')
    s = re.sub(r'B\.stock_add\((\w+), held, ([\w, {}]+)\)', r'G.Stock{G.more_at(held, \1), \2}', s)
    s = s.replace('hub_take_ok(g, held, f, item, held)', 'hub_take_ok(g, held, f, item, turns)')
    if name == 'update_ok':
        s = s.replace('          (a, b) = geared\n', '          (a, +bc) = geared\n').replace('powered, gain, full, near, mk', 'powered, late, gain, full, near, mk').replace('me, w, a, b, fine)', 'me, w, a, M.fst({full_of(t) == full : U32}, M.Yes(tame(full_of(t))), bc), M.snd({full_of(t) == full : U32}, M.Yes(tame(full_of(t))), bc), fine)').replace('case Some{G.Oven', 'case Some{G.Oven').replace(', me, ec, i))', ', me, ec, i))')
    if name == 'update_ok': s = s.replace('from, gate, age, held, tk', 'from, gate, age, turns, tk').replace('full), set, timer,', 'full), set, kinds, grain, timer,')
    s = s.replace('M.Timing', 'Kit')
    s = re.sub(r'\bOf(Bad|Turn)\b', r'\1', s).replace('OfSilicon', 'Count')
    return s
src = open(H + '/port.src').read()
drop = set(' '.join(re.findall(r'^@drop (.*)$', src, re.M)).split())
files = re.findall(r'^@file (\w+): (\S+)$', src, re.M)
heads = dict(re.findall(r'^@head (\w+)\n(.*?)^@end$', src, re.M | re.S))
swaps = re.findall(r'^@swap (\S+)\n(.*?)\n@to\n(.*?)\n@end$', src, re.M | re.S)
body = re.sub(r'^@(drop|file).*$', '', src, flags=re.M); body = re.sub(r'^@(head|swap).*?^@end$', '', body, flags=re.M | re.S)
mine = defs(others(body).replace('{}}', '{} }')); names = [n for n, _ in mine]
theirs = [('dot' if n == 'three' else n, carry(n, s)) for n, s in defs(y)]
start = [n for n, _ in theirs].index(files[0][1]); theirs = theirs[start:]
at = {n for n, _ in theirs}
# My definitions go where Yield has the same name; a new one goes before the next of mine that has a place.
wait = []; put = {}
for n, s in mine:
    wait.append((n, s))
    if n in at: put[n] = wait; wait = []
out = []
for n, s in theirs:
    if n in put: out += put[n]
    elif n not in drop:
        for m, a, b in swaps:
            if m == n:
                assert a in s, '%s: no %s in\n%s' % (n, a, s); s = s.replace(a, b)
        out.append((n, s))
out += wait
first = {f: k for k, f in files}; now = None; texts = {}
for n, s in out:
    if n in first: now = first[n]; texts[now] = []
    if now: texts[now].append((n, s))
order = [k for k, _ in files]; where = {}
for k in order:
    for n, _ in texts.get(k, []): where[n] = k
for i, k in enumerate(order):
    if k not in texts: continue
    t = '\n\n'.join(s for _, s in texts[k])
    # Names from earlier files get the letter of their file.
    use = set()
    def far(m):
        n = m.group(0); f = where.get(n)
        if f and order.index(f) < i: use.add(f); return 'Y%d.%s' % (order.index(f) + 1, n)
        return n
    known = [n for n in where if order.index(where[n]) < i]
    for n, f in [('Side', 'GenWeigh'), ('Weight', 'GenWeigh'), ('Kit', 'GenWeigh'), ('Count', 'GenWeigh'), ('Bad', 'GenWeigh'), ('Turn', 'GenWeigh')]:
        if order.index(f) < i: use.add(f); t = re.sub(r'(?<![\w.])' + n + (r'(?=\{)' if n in ('Count', 'Bad', 'Turn') else r'\b'), 'Y1.' + n, t)
    if known: t = re.sub(r'(?<![\w.])(' + '|'.join(sorted(map(re.escape, known), key=len, reverse=True)) + r')(?=[({])', far, t)
    imp = 'import Base\n' + ''.join('import ./%s.bend as %s\n' % p for p in [('Arith', 'A'), ('Blocks', 'B'), ('Cycle', 'C'), ('Game', 'Game'), ('GenBlocks', 'G'), ('Machine', 'M'), ('Ports', 'P'), ('Rate', 'Rate'), ('Timing', 'T')])
    imp += ''.join('import ./%s.bend as Y%d\n' % (f, order.index(f) + 1) for f in order[:i])
    open(R + '/model/' + k + '.bend', 'w').write(imp + '\n' + heads.get(k, '') + '\n' + work(t) + '\n')
    print(k, len(t.split('\n')), 'lines')
