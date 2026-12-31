"""Writes model/BuiltOne, BuiltTwo, BuiltThree and BuiltFour.bend: the laws one_any,
two_any, three_any and four_any again, with the order of the updates as a variable.
Run it from the top of the repository: built.py one two three four"""
import re, sys

def blocks(path):
    """The top-level definitions of a file, each with the comment above it left out."""
    out, name, cur = {}, None, []
    for line in open(path).read().split('\n'):
        m = re.match(r'(def|law|type) ([\w.]+)', line)
        if m or line.startswith('#') or line.startswith('import'):
            if name: out[name] = '\n'.join(cur).rstrip() + '\n'
            name, cur = (m[2], [line]) if m and m[1] != 'type' else (None, [])
        elif name: cur.append(line)
    if name: out[name] = '\n'.join(cur).rstrip() + '\n'
    return out

ARGS = '+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), '

def moved(path, alias, copied, u0, edits=()):
    src = open(path).read()
    defs = set(re.findall(r'^(?:def|type) ([\w.]+)', src, re.M))
    # constructors of the file's own types
    for t in re.findall(r'^type .*\n((?:  .*\n)+)', src, re.M):
        defs |= set(re.findall(r'^  (\w+)\{', t, re.M))
    have, text = blocks(path), []
    for n in copied:
        b = have[n]
        for a, c in edits: b = b.replace(a, c)
        def fix(m):
            w = m[1]
            if w in copied: return m[0]
            return alias + '.' + w if w in defs else m[0]
        b = re.sub(r'(?<![\w.~])([A-Za-z_]\w*(?:\.at)?)(?=[({,:\s>)~])', fix, b)
        b = re.sub(r'~([a-z_]\w*)', lambda m: '~' + alias + '.' + m[1] if m[1] in defs else m[0], b)
        b = b.replace(u0, 'start_of(build)')
        for c in copied:
            b = re.sub(r'(?<![\w.])' + re.escape(c) + r'\((?!\+?build)', c + '(build, so, ', b)
        b = re.sub(r'^def ' + re.escape(n) + r'\(build, so, ', 'def ' + n + '(' + ARGS, b)
        text.append(b.replace('so, )', 'so)'))
    return '\n'.join(text)

def imports(path):
    return [l for l in open(path).read().split('\n') if l.startswith('import')]

def one():
    path = 'model/OneAny.bend'
    head = imports(path)[1:] + ['import ./OneAny.bend as O', 'import ./Built.bend as Bu', 'import ./BuiltUp.bend as Bd']
    text = '\n'.join(['import Base'] + sorted(set(head))) + '''

# The 4x2 for one smelter keeps up in whatever order its blocks were built
# (built_one). Written by explore/audit/built.py from the last part of
# OneAny.bend; only the start differs. OneAny's invariant asks of the order that
# each block is in it once, and any other order has that too (Built.sum_same).

def filed() -> +List<Nat>:
  [0n, 1n, 2n, 3n, 5n, 6n, 7n]

def start_of(+build: +List<Nat>) -> F.U:
  F.U{F.z0(), build, 0n, 0n, 0n, False{}, False{}}

def is_sum(~f: Nat -> Bool, xs: +List<Nat>) -> {F.cf(~f, xs) == Bu.sum(~(x => M.ones(f(x))), xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(M.ones(f(x)), z), F.cf(~f, r), Bu.sum(~(x => M.ones(f(x))), r), is_sum(~f, r))

def below() -> M.Listed(8n, filed()):
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))

def as_filed(~f: Nat -> Bool, +build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed()))) -> {F.cf(~f, filed()) == F.cf(~f, build) : Nat}:
  Equal.sym(Nat, F.cf(~f, build), F.cf(~f, filed()),
    Equal.trans(Nat, F.cf(~f, build), Bu.sum(~(x => M.ones(f(x))), build), F.cf(~f, filed()), is_sum(~f, build),
      Equal.trans(Nat, Bu.sum(~(x => M.ones(f(x))), build), Bu.sum(~(x => M.ones(f(x))), filed()), F.cf(~f, filed()),
        Bu.sum_same(~(x => M.ones(f(x))), build, filed(), 8n, so, below()),
        Equal.sym(Nat, F.cf(~f, filed()), Bu.sum(~(x => M.ones(f(x))), filed()), is_sum(~f, filed())))))

def counted(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed()))) -> F.Cn(build, Nil{}, 0n, 0n, 0n):
'''
    names = ['at0', 'at1', 'at2', 'at3', 'big', 'any']
    for i, n in enumerate(names):
        a = ['F.cf(~F.%s, filed())' % m for m in names[:i]] + ['_'] + ['F.cf(~F.%s, build)' % m for m in names[i+1:]]
        text += '  %%as_filed(~F.%s, build, so) : F.CnN(%s, 0n, 0n, 0n, 0n, 0n, 0n, F.zz(0n), F.zz(0n), F.zz(0n))\n' % (n, ', '.join(a))
    text += '  F.cn_start()\n\n'
    text += moved(path, 'O', ['inv0', 'beh0', 'sel0', 'runs_N.at', 'runs_N', 'runs_F.at', 'runs_F'], 'F.u0()', [
        ('F.cn_start()', 'counted(build, so)'),
        ('B.init(B.Job{F.p4x2(cn, cd, sn, sd), M.Nominal{}, l})', 'begun(M.Nominal{}, l, cn, cd, sn, sd, build)'),
        ('B.init(B.Job{F.p4x2(cn, cd, sn, sd), M.Float{}, l})', 'begun(M.Float{}, l, cn, cd, sn, sd, build)'),
        ('F.emb(F.run0(M.Nominal{}, l, cn, cd, sn, sd))', 'live_of(M.Nominal{}, l, cn, cd, sn, sd, build)'),
        ('F.emb(F.run0(M.Float{}, l, cn, cd, sn, sd))', 'live_of(M.Float{}, l, cn, cd, sn, sd, build)'),
        ('F.init_eq(M.Nominal{}, l, cn, cd, sn, sd)', 'begins(M.Nominal{}, l, cn, cd, sn, sd, build)'),
        ('F.init_eq(M.Float{}, l, cn, cd, sn, sd)', 'begins(M.Float{}, l, cn, cd, sn, sd, build)')]).replace('def runs_N(', '''def begun(+t: M.Timing, +l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +build: +List<Nat>) -> B.Live:
  L.start(L.Built{build}, B.Job{F.p4x2(cn, cd, sn, sd), t, l})

def live_of(+t: M.Timing, +l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +build: +List<Nat>) -> B.Live:
  F.emb(F.Run{F.Env{F.order_of(l), F.gain_of(t), F.full_of(t), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})}, start_of(build)})

def begins(+t: M.Timing, +l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +build: +List<Nat>) -> {begun(t, l, cn, cd, sn, sd, build) == live_of(t, l, cn, cd, sn, sd, build) : B.Live}:
  Equal.cong(B.Live, B.Live, x => L.reorder(x, build), B.init(B.Job{F.p4x2(cn, cd, sn, sd), t, l}), F.emb(F.run0(t, l, cn, cd, sn, sd)), F.init_eq(t, l, cn, cd, sn, sd))

def runs_N(''')
    text += '''
def one_steady(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), r: R.Rate, c: R.Rate, s: R.Rate, gc: R.Rate, gd: R.Rate, +l: B.Luck, +le: R.Le(r, Tb.most(1n)), +g: KU.Enough(Tb.base_of(Tb.chosen(1n)), r, gc, gd)) ->
    AU.SteadyAny(Bd.begin(Tb.chosen(1n), c, s, M.Nominal{}, l, build), Bd.begin(Tb.chosen(1n), c, s, M.Float{}, l, build), r, S.asked(Tb.made(Tb.chosen(1n), gc, gd))):
  match r c s gc gd:
    case R.Rate{+a, +p} R.Rate{+cn, +cd} R.Rate{+sn, +sd} R.Rate{+en, +ed} R.Rate{+fn, +fd}:
      (+h1, +h2) = g
      (+hc, +hs) = h1
      (runs_N(build, so, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le), runs_F(build, so, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le))

# OneAny.one_any for every order of the blocks: the smelter, the three belts of
# the print, the two belts outside that bring the supply and the one behind the
# outlet.
law built_one:
  Bd.AnyBuilt(Tb.chosen(1n), Tb.rate(Tb.units_at(1n)), filed())

def built_one():
  +build => +so => +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    one_steady(build, so, r, c, s, gc, gd, l, R.trans(r, Tb.rate(Tb.units_at(1n)), Tb.most(1n), le, {==}), g)
'''
    open('model/BuiltOne.bend', 'w').write(text)

def two():
    path = 'model/TwoAny.bend'
    head = imports(path)[1:] + ['import ./TwoAny.bend as O', 'import ./Built.bend as Bu', 'import ./BuiltUp.bend as Bd']
    text = '\n'.join(['import Base'] + sorted(set(head))) + """

# The 2x6 with two smelters keeps up in whatever order its blocks were built
# (built_two). Written by explore/audit/built.py from the last part of
# TwoAny.bend; only the start differs. TwoRuns' invariant asks of the order how
# often each block is in it, and that is the same in any other order.

def filed() -> +List<Nat>:
  [0n, 1n, 3n, 6n, 7n, 8n, 9n, 10n]

def start_of(+build: +List<Nat>) -> Two.U:
  Two.U{Two.z0(), build, 0n, 0n, 0n, False{}, False{}}

def below() -> M.Listed(11n, filed()):
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))

def is_sum(~k: Nat, xs: +List<Nat>) -> {Two.total(k, xs) == Bu.sum(~(x => Two.wt(k, x)), xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(Two.wt(k, x), z), Two.total(k, r), Bu.sum(~(y => Two.wt(k, y)), r), is_sum(~k, r))

def as_filed(~k: Nat, +build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed()))) -> {Two.total(k, filed()) == Two.total(k, build) : Nat}:
  Equal.sym(Nat, Two.total(k, build), Two.total(k, filed()),
    Equal.trans(Nat, Two.total(k, build), Bu.sum(~(x => Two.wt(k, x)), build), Two.total(k, filed()), is_sum(~k, build),
      Equal.trans(Nat, Bu.sum(~(x => Two.wt(k, x)), build), Bu.sum(~(x => Two.wt(k, x)), filed()), Two.total(k, filed()),
        Bu.sum_same(~(x => Two.wt(k, x)), build, filed(), 11n, so, below()),
        Equal.sym(Nat, Two.total(k, filed()), Bu.sum(~(x => Two.wt(k, x)), filed()), is_sum(~k, filed())))))

def counted(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed()))) -> Two.Ord(44n, Two.P0{}, 0n, Two.P0{}, 0n, Two.P0{}, 0n, Nil{}, build):
"""
    ks = ['0n', '1n', '3n', '6n', '7n', '11n', '12n']
    for i, k in enumerate(ks):
        a = ['Two.total(%s, filed())' % m for m in ks[:i]] + ['_'] + ['Two.total(%s, build)' % m for m in ks[i+1:]]
        text += '  %%as_filed(~%s, build, so) : Two.Ordn(44n, Two.P0{}, 0n, Two.P0{}, 0n, Two.P0{}, 0n, %s, 0n, 0n, 0n, 0n, 0n, 0n, 0n)\n' % (k, ', '.join(a))
    text += '  Two.order_new()\n\n'
    text += moved('model/TwoRuns.bend', 'Two', ['aimed_new'], 'run0(t, l, c, s)', [
        ('order_new()', 'counted(build, so)'), ('run0(t, l, c, s)', 'run_of(t, l, c, s, build)')]).replace('def aimed_new(', """def run_of(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate, +build: +List<Nat>) -> Two.Run:
  Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)}, start_of(build)}

def aimed_new(""") + '\n'
    text += moved(path, 'O', ['live0', 'mind0', 'starts', 'steady_any', 'two_by'], 'Two.u0()', [('Two.aimed_new(', 'aimed_new(build, so, ')])
    text += """
def begins(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {live0(build, so, t, l, c, s) == Bd.begin(Tb.chosen(2n), c, s, t, l, build) : B.Live}:
  Equal.cong(B.Live, B.Live, x => L.reorder(x, build), O.live0(t, l, c, s), K.begin(Tb.chosen(2n), c, s, t, l), O.start_is(t, l, c, s))

# TwoAny.two_any for every order of the blocks: the smelters, the belts of the
# print, those outside that bring the supply and the one behind the outlet.
law built_two:
  Bd.AnyBuilt(Tb.chosen(2n), Tb.rate(Tb.units_at(2n)), filed())

def built_two():
  +build => +so => +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    O.any_as(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), Bd.begin(Tb.chosen(2n), c, s, M.Nominal{}, l, build), Bd.begin(Tb.chosen(2n), c, s, M.Float{}, l, build), r,
      [R.per_tick(gc), R.per_tick(gd)], S.asked(Tb.made(Tb.chosen(2n), gc, gd)), begins(build, so, M.Nominal{}, l, c, s), begins(build, so, M.Float{}, l, c, s), O.asks(gc, gd),
      two_by(build, so, r, R.trans(r, Tb.rate(Tb.units_at(2n)), R.Rate{3n, 0n}, le, {==}), c, s, gc, gd, g, l))
"""
    open('model/BuiltTwo.bend', 'w').write(text)


def three():
    path = 'model/ThreeAny.bend'
    head = imports(path)[1:] + ['import ./ThreeAny.bend as O', 'import ./Order.bend as Or', 'import ./Built.bend as Bu', 'import ./BuiltUp.bend as Bd']
    text = '\n'.join(['import Base'] + sorted(set(head))) + """

# The 6x3 with three smelters keeps up in whatever order its blocks were built
# (built_three). Written by explore/audit/built.py from the last part of
# ThreeAny.bend; only the start differs. The invariant asks that each smelter is
# in the order once and each belt that is awake at least once (ThreeDawn.Listed).

def filed() -> +List<Nat>:
  [0n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n]

def start_of(+build: +List<Nat>) -> Da.Past:
  Da.Past{O.new_cup(), O.new_cup(), O.new_cup(), O.new_sides(), O.new_sides(), O.new_sides(), O.new_strip(), O.new_strip(), O.new_strip(), O.new_strip(), 0n, 0n, 0n, 0n,
    build, 0n, 0n, 0n, 0n, False{}}

def below() -> M.Listed(15n, filed()):
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))

def seen(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +k: Nat) -> {Or.tally(filed(), k) == Or.tally(build, k) : Nat}:
  Equal.sym(Nat, Or.tally(build, k), Or.tally(filed(), k), Bu.count_same(build, filed(), k, so))

def all_known() -> Or.All(~Th.known, filed()):
  ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{})))))))))))

def counted(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed()))) -> Da.Listed(start_of(build)):
  ((%seen(build, so, 0n) : {_ == 1n : Nat}; {==}), ((%seen(build, so, 4n) : {_ == 1n : Nat}; {==}), ((%seen(build, so, 3n) : {_ == 1n : Nat}; {==}),
    ((%seen(build, so, 8n) : T.Le(1n, Nat.add(_, 0n)); {==}), ((%seen(build, so, 9n) : T.Le(1n, Nat.add(_, 0n)); {==}),
      ((%seen(build, so, 6n) : T.Le(1n, Nat.add(_, 0n)); {==}), ((%seen(build, so, 10n) : T.Le(1n, Nat.add(_, 0n)); {==}),
        (Bu.all_same(~Th.known, build, filed(), so, all_known()),
          (%Equal.sym(Nat, M.len(build), 11n, Bu.len_same(build, filed(), 15n, so, below())) : T.Le(Nat.add(_, 0n), 11n); {==})))))))))

"""
    text += moved(path, 'O', ['dawn_new', 'state0', 'mind', 'inv_new', 'starts', 'settled0', 'live0', 'steady_any', 'three_by'], 'O.new_past()', [
        ('({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, (({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{}))))))))))), {==}))))))))', 'counted(build, so)')])
    text += """
def begins(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {live0(build, so, t, l, c, s) == Bd.begin(G.three(), c, s, t, l, build) : B.Live}:
  Equal.cong(B.Live, B.Live, x => L.reorder(x, build), O.live0(t, l, c, s), K.begin(G.three(), c, s, t, l), O.begin_is(t, l, c, s))

# ThreeAny.three_any for every order of the blocks: the smelters, the unloader,
# the belts of the print, those outside that bring the supply and those behind
# the outlets.
law built_three:
  Bd.AnyBuilt(G.three(), Tb.rate(90n), filed())

def built_three():
  +build => +so => +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    O.any_as(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), Bd.begin(G.three(), c, s, M.Nominal{}, l, build), Bd.begin(G.three(), c, s, M.Float{}, l, build), r,
      [R.per_tick(gc), R.per_tick(gd)], S.asked(Tb.made(G.three(), gc, gd)), begins(build, so, M.Nominal{}, l, c, s), begins(build, so, M.Float{}, l, c, s), O.asks(gc, gd),
      three_by(build, so, r, le, c, s, gc, gd, g, l))
"""
    open('model/BuiltThree.bend', 'w').write(text)

def four():
    path = 'model/FourSmelters.bend'
    head = imports(path)[1:] + ['import ./FourSmelters.bend as O', 'import ./Order.bend as Or', 'import ./Built.bend as Bu', 'import ./BuiltUp.bend as Bd']
    names = [0, 1, 2, 3, 4, 5, 8, 9, 11, 12, 13, 14, 15, 16]
    pair = lambda n, x, end: '(' + (x + ', (') * (n - 1) + x + ', ' + end + ')' * n
    seat = lambda k: '((%%seen(build, so, %dn) : {Nat.add(_, 0n) == 1n : Nat}; {==}), {==})' % k
    bed = lambda k: '(%%seen(build, so, %dn) : {Nat.add(0n, Nat.add(_, 0n)) == 1n : Nat}; {==})' % k
    parts = [seat(k) for k in (0, 1, 2, 3, 4, 5, 11, 12)] + [bed(k) for k in (8, 9, 13, 14)] + [
        '(Bu.all_same(~(k => Fo.known(k)), build, filed(), so, all_known())', '(Unit{}',
        '(%Equal.sym(Nat, M.len(build), 14n, Bu.len_same(build, filed(), 17n, so, below())) : T.Le(Nat.add(0n, Nat.add(0n, Nat.add(0n, Nat.add(0n, Nat.add(_, 0n))))), 14n); {==})']
    order = ''.join('(' + x + ',\n    ' for x in parts[:12]) + parts[12] + ', ' + parts[13] + ',\n    ' + parts[14] + ')' * 14
    text = '\n'.join(['import Base'] + sorted(set(head))) + """

# The 6x4 with four smelters keeps up in whatever order its blocks were built
# (built_four). Written by explore/audit/built.py from the last part of
# FourSmelters.bend; only the start differs. The invariant asks that each block
# is in the order once, but for the belts that sleep (FourOrder.Ord).

def filed() -> +List<Nat>:
  [""" + ', '.join('%dn' % n for n in names) + """]

def start_of(+build: +List<Nat>) -> Da.Past:
  Da.Past{F.Z{O.new_pot(), O.new_pot(), O.new_pot(), O.new_pot(), O.new_tank(), O.new_tank(), O.new_tank(), O.new_tank(), O.new_sides(), O.new_sides(), O.new_strip(), O.new_strip(), 0n, 0n, Nil{}, 0n}, F.Cold{},
    build, 0n, 0n, 0n, 0n}

def below() -> M.Listed(17n, filed()):
  """ + pair(14, 'Unit{}', 'Unit{}') + """

def seen(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +k: Nat) -> {L.count(filed(), k) == L.count(build, k) : Nat}:
  Equal.sym(Nat, L.count(build, k), L.count(filed(), k), Bu.count_same(build, filed(), k, so))

def all_known() -> Or.All(~(k => Fo.known(k)), filed()):
  """ + pair(14, '{==}', 'Unit{}') + """

"""
    text += moved(path, 'O', ['ord_new', 'dawn_new', 'state0', 'mind', 'inv_new', 'starts', 'settled0', 'live0', 'steady_any', 'four_by'], 'O.new_past()', [
        ('(half_new(), (half_new(), ', '((%seen(build, so, 8n) : Fn.Halves(False{}, 3n, 0n, 0n, 39n, 39n, 0n, 0n, 0n, _); half_new()), ((%seen(build, so, 9n) : Fn.Halves(False{}, 3n, 0n, 0n, 39n, 39n, 0n, 0n, 0n, _); half_new()), '),
        (blocks(path)['ord_new'].split('\n')[1].strip(), order)])
    text += """
def begins(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {live0(build, so, t, l, c, s) == Bd.begin(Pr.four(), c, s, t, l, build) : B.Live}:
  Equal.cong(B.Live, B.Live, x => L.reorder(x, build), O.live0(t, l, c, s), K.begin(Pr.four(), c, s, t, l), O.begin_is(t, l, c, s))

# FourSmelters.four_any for every order of the blocks: those of the print and
# those outside its ports.
law built_four:
  Bd.AnyBuilt(Pr.four(), Tb.rate(120n), filed())

def built_four():
  +build => +so => +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    O.any_as(live0(build, so, M.Nominal{}, l, c, s), live0(build, so, M.Float{}, l, c, s), Bd.begin(Pr.four(), c, s, M.Nominal{}, l, build), Bd.begin(Pr.four(), c, s, M.Float{}, l, build), r,
      [R.per_tick(gc), R.per_tick(gd)], S.asked(Tb.made(Pr.four(), gc, gd)), begins(build, so, M.Nominal{}, l, c, s), begins(build, so, M.Float{}, l, c, s), O.asks(gc, gd),
      four_by(build, so, r, le, c, s, gc, gd, g, l))
"""
    open('model/BuiltFour.bend', 'w').write(text)

if __name__ == '__main__':
    for f in sys.argv[1:]: globals()[f]()
