# Writes the Sand* files: the proof of AutoFed, AutoDay, AutoRide, AutoAny and AutoKeep for a
# print whose sand inlet is listed before its coal inlet. Names keep their meaning (jc: the first
# belt of coal, and so on); what changes is that the machine fills sand first.
# Run from the top of the repository.
import re

def read(f): return open(f'model/{f}.bend').read()

def close(s, i):
    # the end of the bracket that opens at i
    d = 0
    for j in range(i, len(s)):
        if s[j] in '([{': d += 1
        elif s[j] in ')]}':
            d -= 1
            if d == 0: return j + 1
    raise ValueError

def args(s):
    out, d, a = [], 0, 0
    for j, c in enumerate(s):
        if c in '([{': d += 1
        elif c in ')]}': d -= 1
        elif c == ',' and d == 0: out.append(s[a:j].strip()); a = j + 1
    return out + [s[a:].strip()]

def swap(s, pairs):
    m = {}
    for a, b in pairs: m[a] = b; m[b] = a
    return re.sub(r'(?<![\w.])(' + '|'.join(sorted(map(re.escape, m), key=len, reverse=True)) + r')(?!\w)', lambda k: m[k.group(1)], s)

NAMES = [('jc','js'),('qc','qs'),('enc','ens'),('dic','dis'),('bac','bas'),('gc','gs'),('ca','sa'),('n1','n2'),('p1','p2'),('l1','l2'),('d1','d2'),
 ('kc','ks'),('lc','ls'),('oc','os'),('vc','vs2'),('wc','ws'),('frc','frs'),('duc','dus'),('getc','gets'),('cac','cas'),('v1','v2'),('u1','u2'),('w1','w2'),
 ('low1','low2'),('fr1','fr2'),('du1','du2'),('h1','h2'),('k1','k2'),('r1','r2'),('a1','b1'),('a2','b2'),('a3','b3'),('M.Coal','M.Sand'),('40n','20n'),('Ri.bit(h, 0n)','Ri.bit(h, 1n)')]

def twin(s):
    return swap(s, [('sa', 'ca'), ('l1', 'l2'), ('Ri.bit(h, 0n)', 'Ri.bit(h, 1n)')])

def fills(s):
    # B.fill.go of coal, then of sand on what is left: the other way round
    out, i = '', 0
    while True:
        j = s.find('B.fill.go(6n, parts, ', i)
        if j < 0: return out + s[i:]
        e = close(s, j + len('B.fill.go'))
        a = args(s[j + len('B.fill.go('):e - 1])
        inner = args(a[-1][len('B.Fill{'):-1])
        t = a[2]
        w0 = re.search(r'B\.Work\{cells, Nil\{\}, order, 0n, False\{\}, False\{\}\}', a[-1])
        if not w0:
            out += s[i:e]; i = e; continue
        ofs = 'ens' == a[3]
        amt = inner[0]
        ac, as_ = (twin(amt), amt) if ofs else (amt, twin(amt))
        fs = f'B.fill.go(6n, parts, {t}, ens, dis, bas, 1n, M.Sand{{}}, B.Fill{{{as_}, 0n, {w0.group(0)}}})'
        fc = f'B.fill.go(6n, parts, {t}, enc, dic, bac, 1n, M.Coal{{}}, B.Fill{{{ac}, 0n, Fe.work_of({fs})}})'
        last = s[:j].endswith('work_of(')
        out += s[i:j] + (fc if ofs == last else fs); i = e

def lists(s):
    out, i = '', 0
    while True:
        m = re.compile(r'\[(?=Nat\.min\(|B\.Feed\{enc|l1, l2\]|R\.per_tick\()').search(s, i)
        if not m: return out + s[i:]
        e = close(s, m.start()); a = args(s[m.start() + 1:e - 1])
        if len(a) != 2: out += s[i:m.start() + 1]; i = m.start() + 1; continue
        out += s[i:m.start()] + '[' + lists(a[1]) + ', ' + lists(a[0]) + ']'; i = e

def index(s):
    s = re.sub(r'Ri\.bit\(h, ([01])n\)', lambda m: f'Ri.bit(h, {1 - int(m[1])}n)', s)
    s = re.sub(r'\b([01])n, B\.Plant\{', lambda m: f'{1 - int(m[1])}n, B.Plant{{', s)
    s = re.sub(r'([01])n, B\.live_state\(B\.step\(zl\)\)', lambda m: f'{1 - int(m[1])}n, B.live_state(B.step(zl))', s)
    return nth(s)

def nth(s):
    out, i = '', 0
    while True:
        j = s.find('nth_nat(', i)
        if j < 0: return out + s[i:]
        e = close(s, j + 7); a = args(s[j + 8:e - 1])
        k = {'0n': '1n', '1n': '0n'}.get(a[1], a[1])
        out += s[i:j] + 'nth_nat(' + nth(a[0]) + ', ' + k + ')'; i = e

def drop(s, names):
    # the top definitions of these names
    for n in names:
        s, k = re.subn(r'(?ms)^(?:def|law|type) ' + re.escape(n) + r'\b.*?(?=^(?:def|law|type|#)|\Z)', '', s)
        assert k, n
    return s

def once(s, a, b):
    assert s.count(a) == 1, (s.count(a), a)
    return s.replace(a, b)

def imports(s, add=()):
    # keep only the imports that are used
    head = [l for l in s.split('\n') if l.startswith('import ')]
    body = '\n'.join(l for l in s.split('\n') if not l.startswith('import '))
    head = sorted(set(head) | set(add), key=lambda l: (l != 'import Base', l))
    head = [l for l in head if ' as ' not in l or re.search(r'(?<![\w.])' + l.split(' as ')[1] + r'\.', body)]
    return '\n'.join(head) + '\n' + body

def own(s, a, b, alias):
    return once(s, f'import ./{a}.bend as {alias}', f'import ./{b}.bend as {alias}')

def write(f, s, note):
    s = imports(s)
    s = re.sub(r'\n{3,}', '\n\n', s)
    k = s.index('\n\n') + 2
    s = s[:k] + '# Written by explore/final46/make_sand.py.\n' + note + '\n\n' + re.sub(r'\A(# [^\n]*\n)+\n', '', s[k:])
    open(f'model/{f}.bend', 'w').write(s.rstrip('\n') + '\n')

# ---- Both inlets ----
f = read('AutoFed')
pour = re.search(r'(?m)^def Pour2\((.*)\) -> Data:', f).group(1)
params = [p.split(':')[0].strip('+ ') for p in args(pour)]
f = drop(f, ['Pour2', 'work_of', 'grew', 'went_grew', 'gears_at'])
f = swap(f, NAMES).replace('Pour2(', 'Pour(')
f = re.sub(r'(?<![\w.])(work_of|grew|went_grew|gears_at)\(', r'Fe.\1(', f)
f = once(f, 'def both_in(', f'def Pour({swap(pour, NAMES)}) -> Data:\n  Fe.Pour2({", ".join(params)})\n\ndef both_in(')
# The pairs that keep coal first: the credits, their limits, the lines and what covers them.
f = once(f, '(h2, (h1, (ys,', '(h1, (h2, (ys,')
f = f.replace('Sp.Tied{h2, h1}', 'Sp.Tied{h1, h2}')
i = f.index('Ti.unders_two('); e = close(f, i + len('Ti.unders_two'))
a = args(f[i + len('Ti.unders_two('):e - 1])
f = f[:i] + f'Ti.unders_two({a[0]}, {a[2]}, {a[1]},\n        {a[4]},\n        {a[3]})' + f[e:]
i = f.index('((%Equal.sym(Nat, Ta.sum(ys, Ta.InLine{M.Sand{}, m})'); e = close(f, i)
a = args(f[i + 1:e - 1]); b = args(a[1][1:-1])
assert len(a) == 2 and len(b) == 2 and b[1] == '(b2, a2)'
f = f[:i] + f'({b[0]},\n          ({a[0]},\n            (a2, b2)))' + f[e:]
write('SandFed', imports(f, ['import ./AutoFed.bend as Fe']), '# AutoFed with sand first: what the print is like before its blocks are updated.')

# ---- One tick ----
d = read('AutoDay')
keep = ['split_two', 'split_one', 'split_is', 'Night', 'books', 'evening', 'over_open', 'day_run', 'day_as', 'day_is']
names = re.findall(r'(?m)^def (\w+)\(', d)
gone = [n for n in names if n not in keep]
split = '\n'.join(re.search(r'(?ms)^def ' + n + r'\(.*?(?=^def|^law|^#)', d).group(0) for n in keep[:3])
rest = drop(d, gone + keep[:3])
# The machine's tick in parts: every name changed for its twin, but the pour counts coal first.
sp = swap(split, NAMES)
out, i = '', 0
while True:
    j = sp.find('B.close(B.Pour{', i)
    if j < 0: out += sp[i:]; break
    e = close(sp, j + len('B.close(B.Pour')); a = args(sp[j + len('B.close(B.Pour{'):e - 1])
    assert len(a) == 4
    out += sp[i:j] + 'B.close(B.Pour{' + ', '.join([a[0], a[2], a[1], a[3]]) + '}'; i = e
sp = once(out, 'B.Pour{[Nat.min(r2, 5n)], P.plus(k2, 0n), 0n, w2}', 'B.Pour{[Nat.min(r2, 5n)], 0n, P.plus(k2, 0n), w2}')

def swapped_call(s, name):
    # name was written with every name changed for its twin, its parameters too
    out, i = '', 0
    while True:
        j = s.find(name + '(', i)
        if j < 0: return out + s[i:]
        e = close(s, j + len(name)); out += s[i:j] + name + swap(s[j + len(name):e], NAMES); i = e

rest = re.sub(r'(?<![\w.])(' + '|'.join(gone) + r')\(', r'Da.\1(', rest)
sp = re.sub(r'(?<![\w.])(' + '|'.join(gone) + r')\(', r'Da.\1(', sp)
rest = lists(fills(rest))
rest = swapped_call(rest, 'split_is')
rest = swapped_call(rest, 'Fe.pour_is').replace('Fe.pour_is(', 'Sf.pour_is(')
k = rest.index('def books(')
assert rest.index('def Night(') < k
write('SandDay', imports(rest[:k] + sp + '\n' + rest[k:], ['import ./AutoDay.bend as Da', 'import ./SandFed.bend as Sf']), '# AutoDay with sand first: one tick of a checked print, whatever comes in.')

# ---- All ticks ----
r = read('AutoRide')
keep = ['Inv', 'Step', 'fed_is', 'levels_shut', 'levels_day', 'day_from', 'step_night', 'step_new', 'step_any', 'ride_on', 'ride']
names = re.findall(r'(?m)^(?:def|type) (\w+)', r)
gone = [n for n in names if n not in keep]
r = drop(r, gone)
r = re.sub(r'(?<![\w.])(' + '|'.join(gone) + r')(?=[({])', r'Rd.\1', r)
r = re.sub(r'(?<![\w.])(Aim|Mind)\b', r'Rd.\1', r)
r = index(lists(fills(r)))
day = ['Night', 'split_is', 'day_is']
r = swapped_call(r, 'Dy.split_is')
r = re.sub(r'Dy\.(' + '|'.join(day) + r')\(', r'Sd.\1(', r)
write('SandRide', imports(r, ['import ./AutoRide.bend as Rd', 'import ./SandDay.bend as Sd']), '# AutoRide with sand first: what is kept between two ticks, and that each tick keeps it.')

a = read('AutoAny')
keep = ['Keep', 'ride_done', 'ride_turn', 'ride_stage', 'turn_by', 'stage_by', 'ride_behind', 'ride_sells', 'silicon_from', 'labour_from', 'Starts', 'steady_by']
gone = [n for n in re.findall(r'(?m)^(?:def|type) (\w+)', a) if n not in keep]
a = drop(a, gone)
a = re.sub(r'(?<![\w.])(' + '|'.join(gone) + r')\b(?!\s*:)', r'An.\1', a)
a = re.sub(r'\bRd\.(Inv|Step|ride)\(', r'Sr.\1(', a)
write('SandAny', imports(a, ['import ./AutoAny.bend as An', 'import ./SandRide.bend as Sr']), '# AutoAny with sand first: from one tick to all ticks.')

# ---- The start ----
k = read('AutoKeep')
gone = [n for n in re.findall(r'(?m)^(?:def|type) (\w+)', k) if n != 'keep_new']
k = drop(k, gone)
k = re.sub(r'(?<![\w.])(' + '|'.join(gone) + r')(?=\()', r'Kp.\1', k)
k = index(lists(k)).replace('An.Keep(', 'Ay.Keep(')
write('SandKeep', imports(k, ['import ./AutoKeep.bend as Kp', 'import ./SandAny.bend as Ay']), '# AutoKeep with sand first: a print that passes the checks starts well.')
