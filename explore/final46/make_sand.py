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

# ---- The ports ----
p = read('AutoPorts')
p = swap(p, [('M.Coal', 'M.Sand')])
p = re.sub(r'\bK\.two_fed\(', 'two_fed(', p)
i = p.index('def beam_at(')
two = """# The feeds with sand first: the rates x of sand and y of coal.
def two_fed(+fs: +List<B.Feed>, +x: R.Rate, +y: R.Rate) -> +List<B.Feed>:
  [K.fed_by(K.first_fed(fs), M.Sand{}, x), K.fed_by(K.first_fed(K.after_fed(fs)), M.Coal{}, y)]

"""
write('SandPorts', p[:i] + two + p[i:], '# AutoPorts for a print with its sand inlet first.')

# ---- For one request, whatever order the blocks were built in ----
FILED = 'B.order(places, 0n)'

def defs(s):
    # the top definitions and what stands between them
    return re.split(r'(?m)^(?=def |law |# )', s)

def name_of(x):
    m = re.match(r'(?:def|law) ([\w.]+)', x)
    return m and m.group(1)

def sure(sand):
    s = read('Auto')
    keep = ['mind_of', 'begins', 'steady_one', 'sound_site', 'for_luck', 'for_enough'] + (['ok', 'good_site', 'settled', 'aim_of', 'aim_owes', 'aim_part', 'begin_is', 'live_site', 'site_at', 'asks'] if sand else [])
    b = defs(s[s.index('# ---- The speeds of the game ----'):])
    first = {name_of(x) for x in b} - {None} - set(keep)
    if not sand: first |= {'begin_is', 'live_site', 'ok', 'good_site', 'settled', 'site_at', 'asks'}
    first -= set(keep)
    b = [x for x in b if name_of(x) in keep]
    # who depends on the order
    dep = {name_of(x) for x in b if FILED in x} - {'good_site', 'live_site', 'begin_is', 'ok'}
    more = True
    while more:
        more = False
        for x in b:
            if name_of(x) not in dep and any(re.search(r'(?<![\w.])' + n + r'\(', x[4:]) for n in dep) and name_of(x) not in ('good_site', 'live_site', 'begin_is', 'ok'):
                dep.add(name_of(x)); more = True
    out = []
    for x in b:
        n = name_of(x)
        if n in dep:
            x = x.replace(FILED, 'ord')
            head = x[:4] + n
            x = head + re.sub(r'(?<![\w.])(' + '|'.join(map(re.escape, dep)) + r')\(', r'\1(ord, ', x[len(head):])
            if x.startswith('law '): x = x.replace(':\n', ':\n  for +ord: +List<Nat>\n', 1)
            elif re.search(r'(?m)^law ' + re.escape(n) + r'\b', s): x = head + '(ord, ' + x[len(head) + 1:]
            else: x = head + '(+ord: +List<Nat>, ' + x[len(head) + 1:]
        out.append(x)
    s = ''.join(out)
    s = re.sub(r'(?<![\w.])(' + '|'.join(map(re.escape, first)) + r')\(', r'Au.\1(', s)
    return s, dep


END = """# What the check asks, for the order ord.
def good_in(+ord: +List<Nat>, +x: B.Site, PARAMS) -> Bool:
GOODBODY

def in_order(+ord: +List<Nat>, x: B.Site, PARAMS, +n: Nat, +nl: M.Listed(n, B.order(B.places_of(x), 0n)), +so: M.Yes(L.shuffled(ord, B.order(B.places_of(x), 0n))), +h: M.Yes(Au.good_site(x, NAMES))) -> M.Yes(good_in(ord, x, NAMES)):
  match x:
    case B.Site{+places, +feeds, +nodes, +own}:
      +t = Bool.not(B.has_tray(places))
      M.joined(t, CHECKNEW, M.left(t, CHECKOLD, h), Ao.checks_in(CHECKARGS, B.order(places, 0n), ord, n, nl, so, M.right(t, CHECKOLD, h)))

"""

SOUND = """def sound_go(+ord: +List<Nat>, x: B.Site, +p: Tb.Print, PARAMS, +e0: {B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) == x : B.Site}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +hq: M.Yes(B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))), +c1: R.Le(Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n}), +c2: R.Le(Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n}),
  +hg: M.Yes(good_in(ord, x, NAMES))) -> Keeps(ord, p, Tb.rate(Nat.mul(30n, k))):
  match x:
    case B.Site{+places, +feeds, +nodes, +own}:
      sound_site(ord, p, places, feeds, nodes, own, NAMES, e0, hp, hq, c1, c2, hg)

# os: the order of the file, n: a number above all of its blocks' numbers.
law sound:
  for +p: Tb.Print
LAWPARAMS
  for +os: +List<Nat>
  for +n: Nat
  for +nl: M.Listed(n, os)
  for +eo: {B.order(B.places_of(B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))), 0n) == os : +List<Nat>}
  for +h: M.Yes(Au.ok(p, NAMES))
  AnyBuilt(p, Tb.rate(Nat.mul(30n, k)), os)

def sound(p, NAMES, os, n, nl, eo, h):
  +ord => +so => (
    +x = B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))
    +a1 = Po.ports_ok(Tb.base_of(p))
    +a2 = B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))
    +a3 = R.is_le(Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n})
    +a4 = R.is_le(Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n})
    +gs = Au.good_site(x, NAMES)
    +u = {M.left(a1 && (a2 && (a3 && a4)), gs, h) : M.Yes(a1 && (a2 && (a3 && a4)))}
    +v = {M.right(a1, a2 && (a3 && a4), u) : M.Yes(a2 && (a3 && a4))}
    +y = {M.right(a2, a3 && a4, v) : M.Yes(a3 && a4)}
    sound_go(ord, x, p, NAMES, {==}, M.left(a1, a2 && (a3 && a4), u), M.left(a2, a3 && a4, v), M.left(a3, a4, y), M.right(a3, a4, y),
      in_order(ord, x, NAMES, n,
        (%Equal.sym(+List<Nat>, B.order(B.places_of(x), 0n), os, eo) : M.Listed(n, _); nl),
        (%Equal.sym(+List<Nat>, B.order(B.places_of(x), 0n), os, eo) : M.Yes(L.shuffled(ord, _)); so),
        M.right(a1 && (a2 && (a3 && a4)), gs, h))))
"""

KEEPS = """# d keeps up, built in the order ord, at every rate up to top.
def Keeps(+ord: +List<Nat>, +p: Tb.Print, +top: R.Rate) -> Type:
  @+r:R.Rate -> @+some:Tb.positive(r) -> @+le:R.Le(r, top) ->
    @+c:R.Rate -> @+s:R.Rate -> @+h:K.Enough(Tb.base_of(p), r, c, s) ->
    @+gc:R.Rate -> @+gd:R.Rate -> @+g:K.Enough(Tb.base_of(p), r, gc, gd) ->
    @+fit:M.Yes(S9.suits(L.inlets(Tb.made(p, c, s)), L.inlets(Tb.made(p, gc, gd)))) -> @+l:B.Luck ->
      Up.SteadyAny(Bd.begin(p, c, s, M.Nominal{}, l, ord), Bd.begin(p, c, s, M.Float{}, l, ord), r, S9.asked(Tb.made(p, gc, gd)))

def AnyBuilt(+p: Tb.Print, +top: R.Rate, +os: +List<Nat>) -> Type:
  @+ord:+List<Nat> -> @+so:M.Yes(L.shuffled(ord, os)) -> Keeps(ord, p, top)

"""

def begin_in(s):
    m = re.search(r'(?ms)^law begin_is:\n(.*?)\n\ndef begin_is\((.*?)\):', s)
    pre, names = m.group(1), m.group(2)
    lines = pre.split('\n'); goal = lines[-1].strip()
    a, b = re.match(r'\{(.*) == (K\.begin\(.*\)) : B\.Live\}$', goal).groups()
    return 'law begin_in:\n  for +ord: +List<Nat>\n' + '\n'.join(lines[:-1]) + f"\n  {{{a.replace(FILED, 'ord')} == {built(b)} : B.Live}}\n\ndef begin_in(ord, {names}):\n  Equal.cong(B.Live, B.Live, x => L.reorder(x, ord), {a}, {b}, Au.begin_is({names}))\n\n"

def built(s):
    out, i = '', 0
    while True:
        j = s.find('K.begin(', i)
        if j < 0: return out + s[i:]
        e = close(s, j + 7); out += s[i:j] + 'Bd.begin(' + s[j + 8:e - 1] + ', ord)'; i = e

def coal_sure(sand):
    a = read('Auto')
    s, dep = sure(sand)
    k = s.index('law sound_site:')
    # sound_site's own goal
    s = re.sub(r'  Up\.AnyUp\(p, Tb\.rate\(Nat\.mul\(30n, k\)\)\)\n', '  Keeps(ord, p, Tb.rate(Nat.mul(30n, k)))\n', s)
    s = re.sub(r'(?<![\w.])Au\.good_site\(', 'good_in(ord, ', s) if not sand else s
    good = re.search(r'(?ms)^def good_site\(\+x: B\.Site, (.*?)\) -> Bool:\n(.*?)\n\n', a)
    params, body = good.groups()
    names = ', '.join(x.split(':')[0].strip('+ ') for x in args(params))
    chk = body[body.index('Kp.checks('):]
    ca = args(chk[len('Kp.checks('):-1])
    ca.remove(FILED)
    f = lambda t: (t.replace('LAWPARAMS', '\n'.join('  for ' + x for x in args(params))).replace('PARAMS', params).replace('NAMES', names)
        .replace('GOODBODY', body.replace(FILED, 'ord')).replace('CHECKNEW', chk.replace(FILED, 'ord')).replace('CHECKOLD', chk).replace('CHECKARGS', ', '.join(ca)))
    s = s.replace('Au.begin_is(', 'begin_in(ord, ')
    s = built(s)
    return KEEPS + begin_in(a) + f(END) + s.rstrip('\n') + '\n\n' + f(SOUND)

ALL = [l for l in read('Auto').split('\n') if l.startswith('import ')] + ['import ./Auto.bend as Au', 'import ./AutoOrder.bend as Ao', 'import ./BuiltUp.bend as Bd', 'import ./Law.bend as L', 'import ./AutoSpot.bend as Sp']
write('CoalSure', imports('\n' + coal_sure(False), ALL), """# Auto's law for every order in which the blocks may have been built (sound): a print that
# passes Auto.ok keeps up in all of them.""")

OWN = ['good_site', 'settled', 'aim_of', 'aim_owes', 'aim_part', 'begin_is', 'live_site', 'site_at', 'asks', 'ok']

def turn_args(s, name, at):
    # the arguments at places at and at + 1 of every call of name change places
    out, i = '', 0
    while True:
        m = re.compile(r'(?<![\w.])' + re.escape(name) + r'\(').search(s, i)
        if not m: return out + s[i:]
        e = close(s, m.end() - 1); a = [turn_args(x, name, at) for x in args(s[m.end():e - 1])]
        a[at], a[at + 1] = a[at + 1], a[at]
        out += s[i:m.end()] + ', '.join(a) + ')'; i = e

def sand_sure():
    a = read('Auto')
    b = defs(a[a.index('# ---- The speeds of the game ----'):])
    own = {n: ''.join(x for x in b if name_of(x) == n) for n in OWN}
    s = coal_sure(False)
    s = re.sub(r'\bAu\.(' + '|'.join(OWN) + r')\(', r'\1(', s)
    front = ''.join(own[n] for n in ['live_site', 'site_at', 'asks', 'begin_is', 'aim_of', 'aim_owes', 'aim_part', 'settled', 'good_site', 'ok'])
    front = re.sub(r'(?<![\w.])(live_of|tray_no|two_zeros|full|fed_twice)\(', r'Au.\1(', front)
    s = s.replace(KEEPS, '')
    s = front + KEEPS + s
    s = swap(s, [('K.first_fed(feeds)', 'K.first_fed(K.after_fed(feeds))')]) if False else s.replace('K.first_fed(K.after_fed(feeds))', '@@').replace('K.first_fed(feeds)', 'K.first_fed(K.after_fed(feeds))').replace('@@', 'K.first_fed(feeds)')
    s = s.replace('Tb.first_cap', '@@').replace('Tb.second_cap', 'Tb.first_cap').replace('@@', 'Tb.second_cap')
    for n, at in [('K.two_fed', 1), ('Tb.made', 1), ('Po.refed', 1), ('Po.site_is', 1), ('Po.placed_same', 1), ('K.begin', 1), ('Bd.begin', 1)]: s = turn_args(s, n, at)
    s = s.replace('K.two_fed(', 'Po.two_fed(').replace('K.Enough(', 'Enough(').replace('Kp.keep_new(', 'Ks.keep_new(')
    s = lists(s)
    s = re.sub(r'S9\.seen\(w, ([01])n,', lambda m: f'S9.seen(w, {1 - int(m[1])}n,', s)
    # settled: the two halves change places
    i = s.index('def settled('); j = s.index('\n  Th.both_settled(', i); e = close(s, j + len('\n  Th.both_settled'))
    c = args(s[j + len('\n  Th.both_settled('):e - 1])
    ya, yb = f'M.Yes({c[1]})', f'M.Yes({c[0]})'
    call = f'Th.both_settled({c[1]}, {c[0]}, {c[3]}, {c[2]}, {", ".join(c[4:])})'
    s = s[:j] + f'\n  turned({ya}, {yb}, {call})' + s[e:]
    s = s[:i] + "def turned(-A: Data, -B: Data, h: M.Both(A, B)) -> M.Both(B, A):\n  (a, b) = h\n  (b, a)\n\n" + s[i:]
    enough = """# c of coal and s of sand are enough for r silicon a second, and the inlet blocks carry them.
# The first inlet is the one of sand.
def Enough(+d: B.Design, +r: R.Rate, +c: R.Rate, +s: R.Rate) -> Data:
  M.Both(M.Both(R.Le(r, c), R.Le(R.scale(2n, r), s)), M.Both(R.Le(c, Tb.second_cap(d)), R.Le(s, Tb.first_cap(d))))

"""
    return enough + s

more = ['import ./SandPorts.bend as Po', 'import ./SandAny.bend as An', 'import ./SandKeep.bend as Ks', 'import ./AutoKeep.bend as Kp', 'import ./AutoRide.bend as Rd']
base = [l for l in ALL if l.split(' as ')[-1] not in ('Po', 'An')]
write('SandSure', imports('\n' + sand_sure(), base + more), """# CoalSure for a print whose sand inlet is listed before its coal inlet. Its rates c and s are
# those of coal and of sand, as there; the inlets' list has s first.""")
