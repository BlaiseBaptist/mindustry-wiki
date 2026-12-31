"""Writes triIdle.src and triLoop.src: the turns that change nothing, and all turns of a tick, for PulvTri. python3 triloop.py"""
import os
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
NAMES = '''Arith A
Blocks B
Game Game
GenBlocks G
Machine M
PulvClock C
PulvManyBelt Mb
PulvManyCook Co
PulvManyPair Pa
PulvManyRoll Ro
PulvTri F
PulvTriBooks Bk
PulvTriDraw Dr
PulvTriFront Fr
PulvTriIdle Id
PulvTriMove0 V0
PulvTriMove1 V1
PulvTriMove2 V2
PulvTriOrder On
PulvTriSand Sa
PulvTriState Fs
PulvTriTake Tk
PulvTriTurns Or
PyraLine Li
PyraOrder O
PyraTable Ta
PyraTurns Tu
Timing T'''.split('\n')


def imports(skip):
    return 'import Base\n' + ''.join(f'import ./{a}.bend as {b}\n' for a, b in (x.split() for x in NAMES) if b not in skip) + '#include tristate.inc\n'


J = ', '.join
U = ['u0', 'u1', 'u2', 'u4', 'u5', 'u7', 'u8']
us = J(U)
UV = J(f'+{u}: Nat' for u in U)
NV = '+n5: Nat, +n7: Nat, +n8: Nat'
SEAT = [('0', '1n'), ('1', '1n'), ('2', '1n'), ('4', '1n'), ('5', 'O.awake(n5)'), ('7', 'O.awake(n7)'), ('8', 'O.awake(n8)')]
STF = ['m0', 'm1', 'm2', 'ks', 'fs', 'lf', 'bc', 'bi', 'bs', 'nb', 'sold']
GHF = ['r0', 'r1', 'r2', 'd', 'e', 'v', 'qs', 'qc'] + U


def nest(xs):
    return ''.join(f'({x}, ' for x in xs[:-1]) + xs[-1] + ')' * (len(xs) - 1)


def st(sub, plus='+'):
    return 'St{' + J(sub.get(n, plus + n) for n in STF) + '}'


def gh(sub, plus='+'):
    return 'Gh{' + J(sub.get(n, plus + n) for n in GHF) + '}'


HEAD = '$Con, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>'
head = '$con, f, done, rest'
ENV = '+fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +g40: @le{g <= 40k}'
env = 'fast, ok, slow, same, ca, cb, beat, g40'
naps = 'nap_of(bc), nap_of(bi), nap_of(bs)'
seen = lambda i, m='Id.': f'{m}seen($prs, tk, {i}, whole(xx, done, rest))'
SEVEN = J(['{==}'] * 7)

out = imports(('Dr', 'Id', 'V0', 'V1', 'V2', 'Tk', 'Fr', 'Mb', 'C')) + f'''
# The blocks of the 7x1 of PulvTri that do nothing in their turn: its sorter, its node, the
# two ends, and the empty belt before the inlet, which dozes and falls asleep.
# Written by explore/pulver/proof/triloop.py and pre.py, after PulvManyIdle of claude/bend2-pulver2.

def seen($Prs, +tk: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, $Parts, i), $Parts, tk, i, w)

#: lr = Tu.tally(rest, Tu.Each{{}})
def fall9(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {UV}, {NV}, h: Or.Ord(1n+f, done, Con{{9n, rest}}, {us}, n5, n7, n8)) -> Or.Ord(f, done, M.swap(rest), {us}, n5, n7, n8):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, (room, fuel_))) = h
  +fuel = {{fuel_ : @le{{(1 + lr) + (u0 + (u1 + u2)) <= 1 + f}}}}
  ({nest([f"O.seat_nap(Tu.Of{{{k}n}}, 9n, done, rest, {v}, u{k}, u{k}, {v}, h{k}, {{==}}, {{==}})" for k, v in SEAT])},
    (O.cnt_nap(Tu.Past{{12n}}, 9n, done, rest, 0n, past), (O.room_nap(9n, done, rest, Or.asleep(n5, n7, n8), Or.asleep(n5, n7, n8), 10n, room, A.le_succ(Or.asleep(n5, n7, n8))), Or.fuel_nap(rest, u0, u1, u2, f, fuel))))

def ord9(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {UV}, {NV}, h: Or.Ord(1n+f, done, Con{{9n, rest}}, {us}, n5, n7, n8)) -> Or.Ord(f, Sa.put(c, 9n, done), Sa.left(c, rest), {us}, n5, n7, n8):
  match c:
    case True{{}}:
      fall9(f, done, rest, {us}, n5, n7, n8, h)
    case False{{}}:
      Or.ord_go(9n, f, done, rest, {us}, {us}, n5, n7, n8, h, {SEVEN})

def work9(c: Bool, $Stf, +j: Nat, +done: +List<Nat>, +rest: +List<Nat>) -> {{G.requeue(c, still(j), 9n, whole($X, done, rest)) == whole({st({"nb": "j"}, "")}, Sa.put(c, 9n, done), Sa.left(c, rest)) : G.Work}}:
  match c:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}
'''
for i in (3, 6, 10, 11):
    sub, s0 = {}, {}
    if i == 3:
        sub, s0 = {'fs': 'B.Sides{+e1, +n1, +w1, +s1}'}, {'fs': 'B.Sides{e1, n1, w1, s1}'}
    out += f'''
def idle{i}(xx: St, zz: Gh, {HEAD}, good: Good($con, 1n+f, xx, zz, Con{{{i}n, rest}}, done)) -> Fine($con, f, {seen(f"{i}n", "")}):
  match xx zz:
    case {st(sub)} {gh({})}:
      (ord, more) = good
      ({st(s0, "")}, ({gh({}, "")}, (rest, (Con{{{i}n, done}}, ({{==}}, (Or.ord_go({i}n, f, done, rest, {us}, {us}, {naps}, ord, {SEVEN}), more))))))
'''
out += f'''
def doze9($Con, $Stf, $Ghf, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +j: Nat, good: Good($con, 1n+f, $X, $Z, Con{{9n, rest}}, done)) -> Fine($con, f, G.requeue(Nat.is_eq(j, 60n), still(j), 9n, whole($X, done, rest))):
  (ord, more) = good
  %Equal.sym(G.Work, G.requeue(Nat.is_eq(j, 60n), still(j), 9n, whole($X, done, rest)), whole({st({"nb": "j"}, "")}, Sa.put(Nat.is_eq(j, 60n), 9n, done), Sa.left(Nat.is_eq(j, 60n), rest)), work9(Nat.is_eq(j, 60n), $stf, j, done, rest)) : Fine($con, f, _)
  ({st({"nb": "j"}, "")}, ($Z, (Sa.left(Nat.is_eq(j, 60n), rest), (Sa.put(Nat.is_eq(j, 60n), 9n, done), ({{==}}, (ord9(Nat.is_eq(j, 60n), f, done, rest, {us}, {naps}, ord), more))))))

def idle9(xx: St, zz: Gh, {HEAD}, good: Good($con, 1n+f, xx, zz, Con{{9n, rest}}, done)) -> Fine($con, f, {seen("9n", "")}):
  match xx zz:
    case $Xp $Zp:
      doze9($con, $stf, $ghf, f, done, rest, M.doze(Nat.is_lt(nb, 60n), nb), good)
'''
open(HERE + 'triIdle.src', 'w').write(out)

out = imports(('O', 'Tu', 'C')) + '''
# All turns of a tick in the 7x1 of PulvTri, in any order: what PulvTriState says holds
# at the end. Written by explore/pulver/proof/triloop.py and pre.py, after PulvManyLoop of claude/bend2-pulver2.
'''
for m in range(3):
    oth = [i for i in range(3) if i != m]
    args = f'$con, {J(f"m{i}" for i in oth)}, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, {J(f"r{i}, u{i}" for i in oth)}, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, y0, u{m}, slow, same, beat, g40, good'
    out += f'''
def at{m}(xx: St, zz: Gh, {HEAD}, {ENV}, good: Good($con, 1n+f, xx, zz, Con{{{m}n, rest}}, done)) -> Fine($con, f, {seen(f"{m}n")}):
  match xx zz:
    case {st({f"m{m}": "Mill{+a, +p, +turn}"})} {gh({f"r{m}": "Run{+w, +left, +y0, +made}"})}:
      V{m}.turn{m}({args})
'''
LN = 'nb, sold, done, rest'
GH4 = 'r0, r1, r2, d, e, v, qs, qc'
CASES = [
    (5, {'bc': 'Band{+x, +low, +nap}'}, f'Sa.turn5($con, f, m0, m1, m2, ks, fs, lf, bi, bs, {LN}, {GH4}, u0, u1, u2, u4, u7, u8, x, low, nap, u5, good)'),
    (8, {'bs': 'Band{+x, +low, +nap}'}, f'Sa.turn8($con, f, m0, m1, m2, ks, fs, lf, bi, bc, {LN}, {GH4}, u0, u1, u2, u4, u5, u7, x, low, nap, u8, slow, cb, good)'),
    (4, {'m1': 'Mill{+a1, +p1, +t1}', 'm2': 'Mill{+a2, +p2, +t2}', 'lf': 'Lift{+timer, +west, +lu, +lv}'}, f'Dr.turn4($con, f, m0, a1, p1, t1, a2, p2, t2, ks, fs, timer, west, lu, lv, bc, bi, bs, nb, done, rest, sold, {GH4}, u0, u1, u2, u5, u7, u8, u4, good)'),
    (7, {**{f'm{i}': f'Mill{{+a{i}, +p{i}, +t{i}}}' for i in range(3)}, 'fs': 'B.Sides{+e3, +n3, +w3, +s3}', 'bi': 'Band{+x, +low, +nap}', 'bs': 'Band{+b8, +l8, +z8}'},
     f'Tk.turn7($con, f, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, x, low, nap, b8, l8, z8, nb, done, rest, sold, {GH4}, u0, u1, u2, u4, u5, u8, u7, fast, ok, ca, good)')]
for i, sub, call in CASES:
    out += f'''
def at{i}(xx: St, zz: Gh, {HEAD}, {ENV}, good: Good($con, 1n+f, xx, zz, Con{{{i}n, rest}}, done)) -> Fine($con, f, {seen(f"{i}n")}):
  match xx zz:
    case {st(sub)} {gh({})}:
      {call}
'''
WHICH = {**{m: f'at{m}' for m in (0, 1, 2, 4, 5, 7, 8)}, **{i: f'Id.idle{i}' for i in (3, 6, 9, 10, 11)}}
out += f'''
def outside(xx: St, zz: Gh, +j: Nat, {HEAD}, good: Good($con, 1n+f, xx, zz, Con{{12n+j, rest}}, done)) -> Empty:
  match xx zz:
    case $Xp $Zp:
      (ord, more) = good
      On.none_outside(j, 1n+f, done, rest, {us}, {naps}, ord)

def step(i: Nat, +xx: St, +zz: Gh, {HEAD}, {ENV}, good: Good($con, 1n+f, xx, zz, Con{{i, rest}}, done)) -> Fine($con, f, {seen("i")}):
  match i:
''' + ''.join(f'''    case {i}n:
      {WHICH[i]}(xx, zz, {head}, {(env + ", ") if not WHICH[i].startswith("Id") else ""}good)
''' for i in range(12)) + f'''    case 12n++j:
      Empty.absurd(Fine($con, f, {seen("12n+j")}), outside(xx, zz, j, {head}, good))

def Ended($Con, +wo: G.Work) -> Type:
  &xx:St -> &zz:Gh -> &f:Nat -> &done:+List<Nat> -> {{wo == whole(xx, done, Nil{{}}) : G.Work}} & Good($con, f, xx, zz, Nil{{}}, done)

#= Then = @+xx:St -> @+zz:Gh -> @+todo:+List<Nat> -> @+done:+List<Nat> -> @+good:Good($con, f, xx, zz, todo, done) -> Ended($con, G.run(f, $Parts, tk, whole(xx, done, todo)))
def turn_on($Con, +f: Nat, +wo: G.Work, fine: Fine($con, f, wo), then: $Then) -> Ended($con, G.run(f, $Parts, tk, wo)):
  (+xx, more1) = fine
  (+zz, more2) = more1
  (+todo, more3) = more2
  (+done, more4) = more3
  (its, good_) = more4
  +good = {{good_ : Good($con, f, xx, zz, todo, done)}}
  %Equal.sym(G.Work, wo, whole(xx, done, todo), its) : Ended($con, G.run(f, $Parts, tk, _))
  then(xx, zz, todo, done, good)

def spent(xx: St, zz: Gh, $Con, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, good: Good($con, 0n, xx, zz, Con{{i, rest}}, done)) -> Empty:
  match xx zz:
    case $Xp $Zp:
      ((seats, (past, (room, fuel))), more) = good
      M.clash(fuel)

def nil_run(g: Nat, $Prs, $Cel, +tk: B.Tick, +done: +List<Nat>, +sold: Nat) -> {{G.run(g, $Parts, tk, work($cel, done, Nil{{}}, sold)) == work($cel, done, Nil{{}}, sold) : G.Work}}:
  match g:
    case 0n:
      {{==}}
    case 1n+h:
      {{==}}

def nothing(xx: St, +g: Nat, +done: +List<Nat>, $Prs, +tk: B.Tick) -> {{G.run(g, $Parts, tk, whole(xx, done, Nil{{}})) == whole(xx, done, Nil{{}}) : G.Work}}:
  match xx:
    case $Xp:
      nil_run(g, $prs, $cel, tk, done, sold)

def go_run(xx: St, +i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, $Prs, +tk: B.Tick) -> {{G.run(1n+f, $Parts, tk, whole(xx, done, Con{{i, rest}})) == G.run(f, $Parts, tk, Id.seen($prs, tk, i, whole(xx, done, rest))) : G.Work}}:
  match xx:
    case $Xp:
      {{==}}

def loop(fuel: Nat, todo: +List<Nat>, +xx: St, +zz: Gh, $Con, +done: +List<Nat>, {ENV}, +good: Good($con, fuel, xx, zz, todo, done)) -> Ended($con, G.run(fuel, $Parts, tk, whole(xx, done, todo))):
  match fuel todo:
    case 0n Nil{{}}:
      %Equal.sym(G.Work, G.run(0n, $Parts, tk, whole(xx, done, Nil{{}})), whole(xx, done, Nil{{}}), nothing(xx, 0n, done, $prs, tk)) : Ended($con, _)
      (xx, (zz, (0n, (done, ({{==}}, good)))))
    case 1n++f Nil{{}}:
      %Equal.sym(G.Work, G.run(1n+f, $Parts, tk, whole(xx, done, Nil{{}})), whole(xx, done, Nil{{}}), nothing(xx, 1n+f, done, $prs, tk)) : Ended($con, _)
      (xx, (zz, (1n+f, (done, ({{==}}, good)))))
    case 0n Con{{+i, +rest}}:
      Empty.absurd(Ended($con, G.run(0n, $Parts, tk, whole(xx, done, Con{{i, rest}}))), spent(xx, zz, $con, i, rest, done, good))
    case 1n++f Con{{+i, +rest}}:
      %Equal.sym(G.Work, G.run(1n+f, $Parts, tk, whole(xx, done, Con{{i, rest}})), G.run(f, $Parts, tk, Id.seen($prs, tk, i, whole(xx, done, rest))), go_run(xx, i, f, done, rest, $prs, tk)) : Ended($con, _)
      turn_on($con, f, Id.seen($prs, tk, i, whole(xx, done, rest)), step(i, xx, zz, {head}, {env}, good), (+x2 => +z2 => +todo2 => +done2 => +good2 => loop(f, todo2, x2, z2, $con, done2, {env}, good2)))
'''
open(HERE + 'triLoop.src', 'w').write(out)
