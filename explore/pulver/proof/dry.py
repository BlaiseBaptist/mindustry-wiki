"""Writes dry.src: FloorStill (claude/bend2-floor 16ff6b50) for a zone of three blocks
instead of one machine. dryHead.inc has the new meaning of the words, dryIn.inc what
happens in the zone; the rest is FloorStill with the places below changed."""
import re

s = open('model/FloorStill.bend').read()
head = open('explore/pulver/proof/dryHead.inc').read()
inn = open('explore/pulver/proof/dryIn.inc').read()


def sub(a, b, n=1):
    global s
    assert s.count(a) == n, (s.count(a), a)
    s = s.replace(a, b)


def cut(a, b):
    """The text from a up to b goes."""
    global s
    i = s.index(a)
    s = s[:i] + s[s.index(b, i):]


cut('# A machine that no carrying', '# ---- One block\'s cell changes ----')
sub('import ./FloorRoom.bend as R\n', 'import ./FloorKind.bend as KD\nimport ./FloorRoom.bend as R\n')
s = s.replace('+k: Nat', '+k: Zone')

# ---- Taking in ----
cut('# Something may be handed to block `me`', 'def guard_fits')
sub('      T.or_l(off(k, me), False{}, o)\n\ndef belt_in_fits', '      fit_off(me, G.Belt{v, low, 0n}, k, g, o, {==})\n\ndef belt_in_fits')
sub('def belt_fits(l: Maybe<&2, G.Load>', 'def belt_fits(l: Maybe<&2, G.Load>')
sub('    case Some{v}:\n      fit_off', '    case Some{+v}:\n      fit_off')
sub('+k: Zone, +g: Nat, o: Yes(off(k, me))) -> Yes(fits_at(me, G.belted', '+k: Zone, +g: Nat, +o: Yes(off(k, me))) -> Yes(fits_at(me, G.belted')
sub('    case None{}:\n      T.or_l(off(k, me), False{}, o)\n', '    case None{}:\n      got_off(me, G.hub_take(None{}, f, item, turns), k, g, o, {==})\n')
for q, a in (('e', 'G.add(e, item, B.fresh_age(seen, tock)), n, w, s'), ('n', 'e, G.add(n, item, B.fresh_age(seen, tock)), w, s'),
             ('w', 'e, n, G.add(w, item, B.fresh_age(seen, tock)), s'), ('s', 'e, n, w, G.add(s, item, B.fresh_age(seen, tock))')):
    c = 'G.Lanes{seen, ' + a + '}'
    sub(f'{c}, k, g, y => T.or_l(off(k, me), False{{}}, o))', f'{c}, k, g, y => fit_off(me, {c}, k, g, o, {{==}}))')
sub('    case True{}:\n      T.or_l(off(k, me), False{}, o)\n    case False{}:\n      {==}\n\n# The machine at k refuses',
    '    case True{}:\n      got_off(me, G.tray_in(True{}, item, count, cool, warm, turn), k, g, o, {==})\n    case False{}:\n      {==}\n\n# A machine of the zone refuses')

# one more for a machine
cut('def more_own(', 'def take_fits(')
sub('def take_fits(', '''def more_two(a: Bool, +b: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +item: Nat, +g: Nat, +h: Yes(Bool.or(a, idle(G.Craft{m, held, p, turn}, g))), s: Yes(Bool.or(a, Nat.is_eq(item, g))),
    n: Yes(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), b))) -> Yes(Bool.or(a, idle(G.Craft{m, G.more_at(held, item), p, turn}, g))):
  match a:
    case True{}:
      {==}
    case False{}:
      +x = {G.needed(G.nth0(G.needs_of(m), g)) : Bool}
      +y = {Bool.not(G.affords(held, G.needs_of(m))) : Bool}
      Empty.absurd(Yes(idle(G.Craft{m, G.more_at(held, item), p, turn}, g)),
        R.not_both(x, (%A.eq_of_is_eq(item, g, s) : Yes(G.needed(G.nth0(G.needs_of(m), _))) R.and_l(G.needed(G.nth0(G.needs_of(m), item)), b, n)),
          R.and_l(Bool.not(x), y, R.and_l(Bool.and(Bool.not(x), y), unmoved(m, p), R.and_r(zero(held), Bool.and(Bool.and(Bool.not(x), y), unmoved(m, p)), h)))))

def first_or(a: Bool, b: Bool, -c: Bool, y: Yes(Bool.or(Bool.and(a, b), c))) -> Yes(Bool.or(a, c)):
  match a b:
    case True{} b:
      {==}
    case False{} b:
      y

def second_or(a: Bool, b: Bool, -c: Bool, y: Yes(Bool.or(Bool.and(a, b), c))) -> Yes(Bool.or(b, c)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      y
    case False{} True{}:
      {==}
    case False{} False{}:
      y

# me isn't the hub.
def more_own(+me: Maybe<&2, Nat>, +b: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +item: Nat, +k: Zone, +g: Nat, +h: Yes(own(me, G.Craft{m, held, p, turn}, k, g)), +s: Yes(safe(me, item, k, g)),
    +n: Yes(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), b))) -> Yes(own(me, G.Craft{m, G.more_at(held, item), p, turn}, k, g)):
  +nl = {Bool.not(B.is_place(me, left_of(k))) : Bool}
  +nr = {Bool.not(B.is_place(me, right_of(k))) : Bool}
  +nh = {Bool.not(B.is_place(me, hub_of(k))) : Bool}
  +c = {G.Craft{m, held, p, turn} : G.Cell}
  +c2 = {G.Craft{m, G.more_at(held, item), p, turn} : G.Cell}
  +s1 = {R.and_l(Bool.or(Bool.and(nl, nr), Nat.is_eq(item, g)), nh, s) : Yes(Bool.or(Bool.and(nl, nr), Nat.is_eq(item, g)))}
  +h2 = {R.and_r(Bool.or(nh, False{}), Bool.and(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g))), h) : Yes(Bool.and(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g))))}
  R.and_i(Bool.or(nh, False{}), Bool.and(Bool.or(nl, idle(c2, g)), Bool.or(nr, idle(c2, g))), T.or_l(nh, False{}, R.and_r(Bool.or(Bool.and(nl, nr), Nat.is_eq(item, g)), nh, s)),
    R.and_i(Bool.or(nl, idle(c2, g)), Bool.or(nr, idle(c2, g)),
      more_two(nl, b, m, held, p, turn, item, g, R.and_l(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g)), h2), first_or(nl, nr, Nat.is_eq(item, g), s1), n),
      more_two(nr, b, m, held, p, turn, item, g, R.and_r(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g)), h2), second_or(nl, nr, Nat.is_eq(item, g), s1), n)))

def take_fits(''')
aw = 'only_off(off(k, me), h)'


def away(c):
    return f'away(me, {c}, item, k, g, h, s, {{==}})'


sub('case Some{G.Belt{+load, +low, nap}}:', 'case Some{G.Belt{+load, +low, +nap}}:')
sub(f'load, item, low, me, k, g, {aw})', f'load, item, low, me, k, g, {away("G.Belt{load, low, nap}")})')
sub('+a = {fine(G.Craft{m, held, progress, turn}, k, g) : Bool}', '+a = {fine(me, G.Craft{m, held, progress, turn}, k, g) : Bool}')
sub('n => R.and_i(fine(c, k, g), own(me, c, k, g), R.and_l(a, b, h),', '+n => R.and_i(fine(me, c, k, g), own(me, c, k, g), R.and_l(a, b, h),')
sub('more_own(off(k, me), Nat.is_lt(G.nth0(held, item), G.cap_of(m)), m, held, progress, turn, item, g, R.and_r(a, b, h), s, n)',
    'more_own(me, Nat.is_lt(G.nth0(held, item), G.cap_of(m)), m, held, progress, turn, item, k, g, R.and_r(a, b, h), s, n)')
sub('case Some{G.Held{+held, from, gate, age, +turns}}:', 'case Some{G.Held{+held, +from, +gate, +age, +turns}}:')
sub(f'turns, me, k, g, {aw})', f'turns, me, k, g, {away("G.Held{held, from, gate, age, turns}")})')
sub(f'dir, item, tock, me, k, g, {aw})', f'dir, item, tock, me, k, g, {away("G.Lanes{sn, e, n, w, s2}")})')
sub('G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, k, g, y => h)',
    'G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, k, g, y => fit_off(me, G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, k, g, ' + away('G.Stock{held, tk, turn, buffer, count, had}') + ', {==}))')
sub('case Some{G.Tray{+last, +count, full, +cool, +warm, +turn}}:', 'case Some{G.Tray{+last, +count, +full, +cool, +warm, +turn}}:')
sub(f'item, count, cool, warm, turn, me, k, g, {aw})', f'item, count, cool, warm, turn, me, k, g, {away("G.Tray{last, count, full, cool, warm, turn}")})')

# ---- Handing over ----
i, j = s.index('def toggle_fits'), s.index('def flip_good')
t = s[i:j]
for d in ('East', 'North', 'West', 'South'):
    t = t.replace('          T.or_l(off(k, me), False{}, o)', f'          fit_off(me, G.toggle(B.Sides{{e, n, w, s}}, Game.{d}{{}}), k, g, o, {{==}})', 1)
s = s[:i] + t.replace('case B.Sides{e, n, w, s}', 'case B.Sides{+e, +n, +w, +s}').replace('+g: Nat, o: Yes', '+g: Nat, +o: Yes') + s[j:]
cut('def safe_off(', 'def hand_good(')
sub('def hand_good(', '''def safe_off(+me: Maybe<&2, Nat>, +item: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, me))) -> Yes(safe(me, item, k, g)):
  R.and_i(Bool.or(off_two(k, me), Nat.is_eq(item, g)), off_hub(k, me), T.or_l(off_two(k, me), Nat.is_eq(item, g), R.and_l(off_two(k, me), off_hub(k, me), o)), R.and_r(off_two(k, me), off_hub(k, me), o))

# A part that is not of the zone leaves it alone.
def leaves(b: Bool, -c: Bool, a: Yes(Bool.or(Bool.not(b), c)), o: Yes(b)) -> Yes(c):
  match b:
    case True{}:
      a
    case False{}:
      Empty.absurd(Yes(c), M.clash(o))

def hand_good(''')
i, j = s.index('def hand_good('), s.index('# ---- What an update gives back')
t = s[i:j]
t = t.replace('+a: Yes(avoids_at(part, k))', '+a: Yes(at(me, part, k))')
t = t.replace('              +cs = {G.cells_of(w)', '              +o = {' + away('G.Flips{e, n, w2, s2}') + ' : Yes(off(k, me))}\n              +cs = {G.cells_of(w)')
assert aw in t
t = t.replace(aw, 'o').replace('off_target(near, pick, k, a)', 'off_target(near, pick, k, leaves(off(k, me), off_four(near, k), a, o))')
s = s[:i] + t + s[j:]

# ---- Cells of blocks outside the zone ----
cut('# A block other than k gets a cell', 'def sent_good(')
sub('def sent_good(', '''# A block outside the zone gets a cell that is neither a machine nor an unloader.
def moved_off(+c: G.Cell, +v: G.Work, +i: Nat, +k: Zone, +g: Nat, y: Fit(v, k, g), +o: Yes(off(k, Some{i})), e: Yes(smooth(c))) -> Yes(ok(G.Moved{c, v}, i, k, g)):
  moved(c, v, i, k, g, y, fit_off(Some{i}, c, k, g, o, e))

def sent_good(''')


def off_calls(t):
    """moved(C, V, i, k, g, Y, plain(i, k, O)) becomes moved_off(C, V, i, k, g, Y, O, {==})."""
    out = ''
    while True:
        m = re.search(r'(?<![\w.])moved\(', t)
        if not m:
            return out + t
        d, p = 1, m.end()
        while d:
            d += {'(': 1, ')': -1}.get(t[p], 0)
            p += 1
        call = t[m.start():p]
        q = re.sub(r', plain\(i, k, (\w+)\)\)$', r', \1, {==})', call)
        out += t[:m.start()] + ('moved_off' + q[5:] if q != call else call)
        t = t[p:]


i = s.index('# ---- Belts ----')
s = s[:i] + off_calls(s[i:])
sub('put_good(j, c, False{}, w, k, g, y, plain(j, k, a))', 'put_good(j, c, False{}, w, k, g, y, fit_off(Some{j}, c, k, g, a, {==}))')

# ---- Offers ----
sub('  Bool.or(off_ways(ws, k), all_g(items_of(o), g))', '  Bool.or(off_ways(ws, k), Bool.and(off_hubs(ws, k), all_g(items_of(o), g)))')
sub('def found_g(item: Maybe<&2, Nat>, way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, +k', '''def hubs_first(way: B.Way, +ws: +List<B.Way>, +k: Zone) -> Bool:
  match way:
    case B.Way{to, dir}:
      off_hub(k, Some{to})

def hubs_one(way: B.Way, +ws: +List<B.Way>, +k: Zone, +y: Yes(off_hubs(way <> ws, k))) -> M.Both(Yes(hubs_first(way, ws, k)), Yes(off_hubs(ws, k))):
  match way:
    case B.Way{+to, +dir}:
      (R.and_l(off_hub(k, Some{to}), off_hubs(ws, k), y), R.and_r(off_hub(k, Some{to}), off_hubs(ws, k), y))

def found_g(item: Maybe<&2, Nat>, way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, +ws: +List<B.Way>, a: Yes(hubs_first(way, ws, k)), +k''')
i = s.index('def found_g(')
s = s[:i] + s[i:].replace('+ws: +List<B.Way>, a: Yes(hubs_first(way, ws, k)), +k: Zone, +g: Nat, ', '+ws: +List<B.Way>, +k: Zone, +g: Nat, a: Yes(hubs_first(way, ws, k)), ', 1)
sub('      T.or_r(off(k, Some{to}), Nat.is_eq(i, g), y)', '      R.and_i(Bool.or(off_two(k, Some{to}), Nat.is_eq(i, g)), off_hub(k, Some{to}), T.or_r(off_two(k, Some{to}), Nat.is_eq(i, g), y), a)')
i, j = s.index('def seek_g('), s.index('def seek_fair(')
t = s[i:j]
t = t.replace('+y: Yes(all_g(items_of(o), g))', '+hs: Yes(off_hubs(ws, k)), +y: Yes(all_g(items_of(o), g))')
t = t.replace('      +b = {', '      +h2 = {hubs_one(way, r, k, hs) : M.Both(Yes(hubs_first(way, r, k)), Yes(off_hubs(r, k)))}\n      +b = {')
t = t.replace('parts, cells, f, o), k, g, due_g(', 'parts, cells, f, o), r, k, g, M.fst(Yes(hubs_first(way, r, k)), Yes(off_hubs(r, k)), h2), due_g(')
t = t.replace('parts, cells, f, o, k, g, y))', 'parts, cells, f, o, k, g, M.snd(Yes(hubs_first(way, r, k)), Yes(off_hubs(r, k)), h2), y))')
s = s[:i] + t + s[j:]
sub('T.either(off_ways(ws, k), all_g(items_of(o), g), Yes(', 'T.either(off_ways(ws, k), Bool.and(off_hubs(ws, k), all_g(items_of(o), g)), Yes(')
sub('z => seek_g(ws, n, turn, late, parts, cells, f, o, k, g, z))', '+z => seek_g(ws, n, turn, late, parts, cells, f, o, k, g, R.and_l(off_hubs(ws, k), all_g(items_of(o), g), z), R.and_r(off_hubs(ws, k), all_g(items_of(o), g), z)))')
sub('  T.or_l(off_ways(ws, k), all_g(items_of(o), g), y)', '  T.or_l(off_ways(ws, k), Bool.and(off_hubs(ws, k), all_g(items_of(o), g)), y)')

# ---- Machines outside the zone ----
i, j = s.index('# ---- Machines ----'), s.index('# ---- Routers and distributors ----')
t = s[i:j]


def one(a, b, n=1):
    global t
    assert t.count(a) == n, (t.count(a), a)
    t = t.replace(a, b)


one('+k: Zone, +g: Nat, +y: Yes(Nat.is_eq(G.makes_of(m), g))) -> Yes(fair(', '+k: Zone, +g: Nat, +nh: Yes(off_hubs(near, k)), +y: Yes(Nat.is_eq(G.makes_of(m), g))) -> Yes(fair(')
one('  T.or_r(off_ways(near, k), Bool.and(Nat.is_eq(G.makes_of(m), g), True{}), R.and_i(Nat.is_eq(G.makes_of(m), g), True{}, y, {==}))',
    '  +a = {Bool.and(Nat.is_eq(G.makes_of(m), g), True{}) : Bool}\n  T.or_r(off_ways(near, k), Bool.and(off_hubs(near, k), a), R.and_i(off_hubs(near, k), a, nh, R.and_i(Nat.is_eq(G.makes_of(m), g), True{}, y, {==})))')
one('e, T.or_l(off(k, Some{i}), waits(G.Craft{m, held, p, turn}, g), n))', 'e, own_off(Some{i}, G.Craft{m, held, p, turn}, k, g, n))')
one('makes_g(near, m, k, g, ', 'makes_g(near, m, k, g, nh, ', 2)
# the laws about dumping no longer speak of a machine left alone
a, b = t.index('def sub_le('), t.index('def dumped_good(')
t = t[:a] + t[b:]
a = t.index('def not_and(')
t = t[:a]
fns = 'offload_one_good offload_good heat_good cook_good dump_if_good dump_one_good dump_all_good dump_good'.split()
for f in fns + ['dumped_good']:
    n = '+nh: Yes(off_hubs(near, k)), ' if f != 'dumped_good' else ''
    if f.startswith('dump'):
        n = '+nk: Yes(off(k, Some{i})), ' + n
    a = t.index(f'def {f}(')
    b = t.index(':\n', a)
    h = t[a:b]
    if f == 'dumped_good':
        h = h.replace('+k: Zone, +g: Nat, ', '+k: Zone, +g: Nat, ' + n)
    else:
        assert h.count('+lo: Yes(lone(parts, k)), ') + h.count('+lo: Yes(lone(parts, k)),\n') == 1, h
        h = re.sub(r'\+lo: Yes\(lone\(parts, k\)\),(\s)', lambda m: '+lo: Yes(lone(parts, k)), ' + n.rstrip() + m[1], h)
    t = t[:a] + h + t[b:]
    if f == 'dumped_good':
        continue
    more = 'nk, nh, ' if f.startswith('dump') else 'nh, '
    pat = re.compile(r'(?<!def )\b' + f + r'\(')
    out, p = '', 0
    for m in pat.finditer(t):
        e = t.index('k, g, lo, ', m.end()) + len('k, g, lo, ')
        assert '\n\n' not in t[m.end():e]
        out += t[p:e] + more
        p = e
    t = out + t[p:]
one('dumped_good(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, g, c, y,', 'dumped_good(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, g, nk, c, y,')
one('less_fits(m, held, p, turn, j, G.makes_of(m), i, k, g, c)', 'other(m, G.less_at(held, G.makes_of(m)), p, j, i, k, g, nk, R.and_l(Nat.is_eq(G.makes_of(m), g), own(Some{i}, G.Craft{m, held, p, turn}, k, g), c))')
one('o: Yes(Bool.or(off(k, Some{i}), Bool.not(ready)))', '+o: Yes(off(k, Some{i}))')
one('only_off(off(k, Some{i}), o)', 'o')
s = s[:i] + t + s[j:]

# ---- Unloaders ----
sub('  R.and_i(off_partners(ps, k), Bool.or(off(k, Some{i}), False{}), y, plain(i, k, o))',
    '  R.and_i(Bool.or(Bool.not(off_hub(k, Some{i})), off_partners(ps, k)), own(Some{i}, G.Lift{timer, item, ps}, k, g), T.or_r(Bool.not(off_hub(k, Some{i})), off_partners(ps, k), y), own_off(Some{i}, G.Lift{timer, item, ps}, k, g, o))')
i, j = s.index('def less_one_fits('), s.index('def lifted_good(')
t = s[i:j]
one('case Some{G.Tray{last, count, full, cool, warm, turn}}:\n      y\n', 'case Some{G.Tray{+last, +count, +full, +cool, +warm, +turn}}:\n      fit_off(Some{from}, G.Tray{last, Nat.sub(count, 1n), Nat.is_lt(1n, count), cool, warm, turn}, k, g, o, {==})\n')
one('(Nat.is_eq(G.makes_of(m), g), own(Some{from}, G.Craft{m, held, p, turn}, k, g), y)', '(Nat.is_eq(G.makes_of(m), g), own(Some{from}, G.Craft{m, held, p, turn}, k, g), y)')
s = s[:i] + t + s[j:]

# ---- Any update outside the zone ----
cut('def belt_ok(', 'def update_good(')
i, j = s.index('def update_good('), s.index('# ---- A tick ----')
t = s[i:j]
one('+lo: Yes(lone(parts, k)), +a: Yes(avoids_at(part, k))', '+lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(avoids_at(part, k))')
t = re.sub(r'belt_ok\(G\.\w+\{[^{}]*\}, i, k, g, h, \{==\}\)', 'o', t)
assert 'belt_ok' not in t
one('G.cook(r, m, held, p, turn, gain, full, parts, t, i, near, w), k, g, lo,', 'G.cook(r, m, held, p, turn, gain, full, parts, t, i, near, w), k, g, lo, o, a,')
a = t.index('            cook_good(')
b = t.index('\n', a)
t = t[:a] + '            cook_good(r, m, held, p, turn, gain, full, parts, t, i, near, w, k, g, lo, a, h, y, o))' + t[b:]
one('          +cell = {G.Craft{m, held, p, turn} : G.Cell}\n', '')
one('R.and_l(off_partners(ps, k), Bool.or(off(k, Some{i}), False{}), h)', 'partners_off(timer, last, ps, i, k, g, o, h)')
t = '''def partners_off(+timer: U32, +last: Nat, +ps: +List<B.Partner>, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), +h: Yes(fits(Some{i}, G.Lift{timer, last, ps}, k, g))) -> Yes(off_partners(ps, k)):
  leaves(off_hub(k, Some{i}), off_partners(ps, k), R.and_l(fine(Some{i}, G.Lift{timer, last, ps}, k, g), own(Some{i}, G.Lift{timer, last, ps}, k, g), h), R.and_r(off_two(k, Some{i}), off_hub(k, Some{i}), o))

''' + t

# the zone
parts = {'None': 'None{}', 'Track': 'Some{G.Track{+sp, +ar, +ro, +ff, +al}}', 'Oven': 'Some{G.Oven{+pw2, +lt, +gn2, +fu, +nr2}}', 'Hub': 'Some{G.Hub{+nr2}}', 'Cross': 'Some{G.Cross{+nr2}}',
         'Span': 'Some{G.Span{+ph2, +pw2, +tt2, +op2, +nr2}}', 'Gate': 'Some{G.Gate{+kd, +it2, +nr2}}', 'Lifter': 'Some{G.Lifter{+it2, +ks, +gr, +un, +fu}}', 'Stack': 'Some{G.Stack{+dk, +ff, +nr2}}', 'Sink': 'Some{G.Sink{+gl}}', 'Fixed': 'Some{G.Fixed{}}'}


def every(but=None):
    return '\n'.join(f'        case {p}:\n          (z, {{==}})' for n, p in parts.items() if n != but)


inn = re.sub(r'\$BUT (\w+)', lambda m: every(m[1]), inn).replace('$ALL', every())
inn = inn.replace('#= Same = (z, {==})\n', '')
qs = ('e', 'n', 'w', 's')
cross = ['def cross_quiet(+sn: Bool, ' + ', '.join(f'{q}: +List<G.Parcel>' for q in qs) + ', +nr: B.Four, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +v: G.Work, +k: Zone, z: Yes(blank(G.Lanes{sn, e, n, w, s}, k))) -> Quiet(G.update(Some{G.Cross{nr}}, G.Lanes{sn, e, n, w, s}, parts, t, i, v), v, k):',
         '  match e n w s:', '    case Nil{} Nil{} Nil{} Nil{}:', '      ({==}, {==})']
for a in range(4):
    pat = ['Nil{}'] * a + ['Con{+x, +r}'] + ['+' + q for q in qs[a + 1:]]
    val = ['Nil{}'] * a + ['x <> r'] + list(qs[a + 1:])
    fact = ['M.clash(z)', 'M.clash(z)', 'M.clash(z)', 'M.clash(z)'][a]
    cross += ['    case ' + ' '.join(pat) + ':', f'      Empty.absurd(Quiet(G.update(Some{{G.Cross{{nr}}}}, G.Lanes{{sn, {", ".join(val)}}}, parts, t, i, v), v, k), {fact})']
inn = inn.replace("# ---- The hub's update ----\n", "# ---- The hub's update ----\n\n" + '\n'.join(cross) + '\n')
s = s[:i] + t + inn + s[j:]

# ---- A tick ----
i = s.index('# ---- A tick ----')
t = s[i:]
one('+a: Yes(avoids_at(part, k)), +h: Yes(fits_at(Some{i}, cell, k, g)), +y: Fit(w, k, g))', '+a: Yes(at(Some{i}, part, k)), +h: Yes(fits_at(Some{i}, cell, k, g)), +y: Fit(w, k, g),\n    +cl: Yes(all_clean(beside_of(k), G.cells_of(w))), +fl: Yes(flat(beside_of(k), parts)))')
one('update_good(part, c, parts, t, i, w, k, g, lo, a, h, y)', 'any_update(off(k, Some{i}), part, c, parts, t, i, w, k, g, {==}, lo, a, h, y, cl, fl)')
a, b = t.index('def run_good('), t.index('def ok_fill(')
t = t[:a] + open('explore/pulver/proof/dryRun.inc').read() + t[b:]
a, b = t.index('def ran_good('), t.index('def state_cells(')
t = t[:a] + t[b:]
a, b = t.index('# k isn\'t handed anything'), t.index('def loaded_off(')
t = t[:a] + t[b:]
a = t.index('def after_good(')
t = t[:a] + open('explore/pulver/proof/dryTick.inc').read()
s = s[:i] + t

i = s.index('def Yes(b: Bool)') if 'def Yes(b: Bool)' in s else None
j = s.index("# ---- One block's cell changes ----")
s = s[:j].rstrip('\n') + '\n\n' + head + s[j:]
open('explore/pulver/proof/dry.src', 'w').write(s)
