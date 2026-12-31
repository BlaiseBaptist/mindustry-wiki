"""Writes dryFlood.src: the counting of FloorTick and FloorFlood (claude/bend2-floor
16ff6b50) once more, with the two machines of an empty zone (PulvDry) left out."""
import re

K = open('model/FloorTick.bend').read()
X = open('model/FloorFlood.bend').read()


def part(s, a, b):
    i = s.index(a)
    return s[i:s.index(b, i)]


def sub(t, a, b, n=1):
    assert t.count(a) == n, (t.count(a), a)
    return t.replace(a, b)


out = [open('explore/pulver/proof/dryFlood.inc').read()]

# ---- FloorTick ----
t = part(K, '# What a visit of the cell c at i needs', '# ---- What comes in ----')
t = t.replace('+ms: +List<W.Mark>, ', '+ms: +List<W.Mark>, +zo: Z.Zone, ').replace('parts, ms, feeds', 'parts, ms, zo, feeds')
t = t.replace('D.Crew{parts, ms}', 'D.Crew{parts, crossed(ms, 0n, zo)}').replace('In(k,', 'K.In(k,').replace('settle_in(', 'K.settle_in(')
t = sub(t, '+sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g))', '+sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g)), +kz: Yes(Z.keeps(cells, zo, g))')
t = sub(t, '+sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(w), 0n, g))', '+sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(w), 0n, g)), +kz: Yes(Z.keeps(G.cells_of(w), zo, g)), +qz: Yes(Z.quiet(parts, zo))')
t = sub(t, 'part_pays(part, c, D.count(k), D.nth_mark(ms, i), k, nth_pays(ms, i, 0n, G.Plant{parts, feeds, gauge}, cells, i, g, c, k, A.add_zero(i), e, sy))',
        'K.part_pays(part, c, D.count(k), D.nth_mark(crossed(ms, 0n, zo), i), k, nth_dry(ms, i, 0n, G.Plant{parts, feeds, gauge}, cells, i, g, c, k, zo, A.add_zero(i), e, sy, R.and_l(Z.good(cells, zo, g), Z.all_clean(Z.beside_of(zo), cells), kz)))')
t = sub(t, 'y, ev, tm, fc, sy)', 'y, ev, tm, fc, sy, kz)')
t = sub(t, 'say_visit(ms, parts, feeds, gauge, t, i, v, 0n, g, sy))', 'K.say_visit(ms, parts, feeds, gauge, t, i, v, 0n, g, sy), Z.visit_keeps(parts, t, i, v, zo, g, qz, kz), qz)')
out.append(t)

t = part(K, 'def ran_in(', '# k: the kind of machine, ms: marks') + K[K.index('def tick_in('):]
t = t.replace('+ms: +List<W.Mark>, ', '+ms: +List<W.Mark>, +zo: Z.Zone, ').replace('parts, ms, feeds', 'parts, ms, zo, feeds').replace('K.say_pour(ms, parts, zo', 'x')
t = t.replace('D.Crew{parts, ms}', 'D.Crew{parts, crossed(ms, 0n, zo)}').replace(' In(k,', ' K.In(k,')
t = sub(t, 'G.cells_of(G.work_of(p)), 0n, g))', 'G.cells_of(G.work_of(p)), 0n, g)), +kz: Yes(Z.keeps(G.cells_of(G.work_of(p)), zo, g)), +qz: Yes(Z.quiet(parts, zo))')
t = sub(t, 'y, ev, ck, tm, fc, sy)', 'y, ev, ck, tm, fc, sy, kz, qz)')
t = sub(t, 'W.cells_of(s), 0n, g))', 'W.cells_of(s), 0n, g)), +kz: Yes(Z.keeps(W.cells_of(s), zo, g)), +qz: Yes(Z.quiet(parts, zo)), +oz: Yes(Z.off_feeds(feeds, zo))')
t = sub(t, 'say_pour(ms, parts, feeds, gauge, t, levels, p0, 0n, g, sy))', 'K.say_pour(ms, parts, feeds, gauge, t, levels, p0, 0n, g, sy), Z.pour_keeps(feeds, parts, t, levels, p0, zo, g, qz, oz, kz), qz)')
for w in ('others', 'pour_in', 'close_in', 'cells_in', 'turns_in', 'Done'):
    t = re.sub(r'(?<![\w.])' + w + r'\(', 'K.' + w + '(', t)
t = t.replace('Le(', 'Le(')
out.append(t)

# ---- FloorFlood ----
t = part(X, '# WHAT A PRINT DELIVERS IS MADE BY', '# ---- The machines at the start ----')
t = t.replace('# WHAT A PRINT DELIVERS IS MADE BY THE MACHINES THAT MAY WORK.', '# FloorFlood.all_ticks with the two machines of the zone left out.').replace('law all_ticks', 'law dry_ticks').replace('all_ticks', 'dry_ticks')
t = sub(t, '  for +ms: +List<W.Mark>\n', '  for +ms: +List<W.Mark>\n  for +zo: Z.Zone\n')
t = t.replace('D.Crew{parts, ms}', 'D.Crew{parts, crossed(ms, 0n, zo)}').replace('parts, ms, feeds', 'parts, ms, zo, feeds').replace('parts, ms, f2', 'parts, ms, zo, f2')
t = sub(t, 'W.cells_of(s), 0n, g))\n  Le(', 'W.cells_of(s), 0n, g))\n  for +kz: Yes(Z.keeps(W.cells_of(s), zo, g))\n  for +az: Yes(Z.alone(G.Plant{parts, feeds, gauge}, zo))\n  Le(')
t = sub(t, 'ne, fc, sy):', 'ne, fc, sy, kz, az):')
t = sub(t, 'one_more(', 'X.one_more(')
t = sub(t, 'K.tick_in(', 'tick_in(')
t = sub(t, 'W.cells_of(s), 0n, g, sy)),\n', 'W.cells_of(s), 0n, g, sy), kz,\n          R.and_l(Z.quiet(parts, zo), Z.off_feeds(feeds, zo), az), Z.loaded_off(feeds, bs, zo, R.and_r(Z.quiet(parts, zo), Z.off_feeds(feeds, zo), az))),\n')
t = t.replace('after_fine(', 'X.after_fine(').replace('to_fine(', 'X.to_fine(')
t = sub(t, 'W.say_step(ms, m, S.Haul{bs}, s, 0n, g, sy))', 'W.say_step(ms, m, S.Haul{bs}, s, 0n, g, sy), keeps_step(m, S.Haul{bs}, s, zo, g, az, kz), az)')
out.append(t)

t = part(X, '# r a tick needs so many machines', '# ---- The start of a design ----')
t = t[t.index('def sums('):]
t = sub(t, 'x: G.Live, +k: FF.Orb, +g: Nat,', 'x: G.Live, +k: FF.Orb, +g: Nat, +ms: +List<W.Mark>, +zo: Z.Zone, +u: Nat,')
t = sub(t, 'Sound(x, k, g)', 'Sound(x, k, g, ms, zo, u)')
t = sub(t, 'Fits(rt, n, k, N.busy_of(x, g))', 'X.Fits(rt, n, k, u)')
a = t.index('      +ms = {W.marks'); b = t.index('      +c0 = {')
t = t[:a] + '''      +a1 = {FF.all_timed(parts, k) : Bool}
      +a2 = {K.others(feeds, D.goal(k)) : Bool}
      +a3 = {FF.clean(cs, k) : Bool}
      +a4 = {Nat.is_le(K.turns_in(D.Crew{parts, crossed(ms, 0n, zo)}, s), u) : Bool}
      +a5 = {W.all_say(ms, m, cs, 0n, g) : Bool}
      +a6 = {Z.keeps(cs, zo, g) : Bool}
      +a7 = {Z.alone(m, zo) : Bool}
      +o2 = {R.and_r(a1, Bool.and(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))))), ok) : Yes(Bool.and(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))))))}
      +o3 = {R.and_r(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7)))), o2) : Yes(Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7)))))}
      +o4 = {R.and_r(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))), o3) : Yes(Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))))}
      +o5 = {R.and_r(a4, Bool.and(a5, Bool.and(a6, a7)), o4) : Yes(Bool.and(a5, Bool.and(a6, a7)))}
      +o6 = {R.and_r(a5, Bool.and(a6, a7), o5) : Yes(Bool.and(a6, a7))}
''' + t[b:]
a = t.index('      +z = {all_ticks('); b = t.index('      %N.any_gauge')
c = t.index('\n', b)
t = t[:a] + '''      +z = {dry_ticks(w, k, parts, ms, zo, feeds, gauge, s, g, u, R.and_l(a4, Bool.and(a5, Bool.and(a6, a7)), o4), ev, ck, R.and_l(a1, Bool.and(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))))), ok),
        R.and_l(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7)))), o2), R.and_l(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))), o3), R.and_l(a5, Bool.and(a6, a7), o5), R.and_l(a6, a7, o6), R.and_r(a6, a7, o6)) :
        Le(Nat.mul(D.ticks(k), got), Nat.add(c0, Nat.mul(S.ticks(w), p)))}
''' + t[c + 1:]
t = t.replace('long_run(', 'X.long_run(')
t = '''# What the start x must be for the counting, with at most u visits a tick outside the zone.
def Sound(x: G.Live, +k: FF.Orb, +g: Nat, +ms: +List<W.Mark>, +zo: Z.Zone, +u: Nat) -> Data:
  match x:
    case G.Live{G.Plant{+parts, +feeds, +gauge}, +s}:
      +cs = {W.cells_of(s) : +List<G.Cell>}
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      Yes(Bool.and(FF.all_timed(parts, k), Bool.and(K.others(feeds, D.goal(k)), Bool.and(FF.clean(cs, k), Bool.and(Nat.is_le(K.turns_in(D.Crew{parts, crossed(ms, 0n, zo)}, s), u),
        Bool.and(W.all_say(ms, m, cs, 0n, g), Bool.and(Z.keeps(cs, zo, g), Z.alone(m, zo))))))))

''' + t
out.append(t)
open('explore/pulver/proof/dryFlood.src', 'w').write(''.join(out).rstrip('\n') + '\n')
