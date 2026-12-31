"""Writes ManyIdle.src and ManyLoop.src: the turns that change nothing, and all turns of a tick. python3 loop.py"""
import os
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
I4 = range(4)
IMP = open(HERE + 'mills.py').read()
IMP = IMP[IMP.index("IMPORTS = '''") + 13:]
IMP = IMP[:IMP.index("'''")]
IMP = IMP.replace('import ./PulvManyOrder', 'import ./PulvManyMills.bend as Ms\nimport ./PulvManyOrder').replace('import ./PulvManyState', 'import ./PulvManySand.bend as Sa\nimport ./PulvManyState')
IMP = IMP.replace('import ./PyraTable.bend as Ta', 'import ./PyraTable.bend as Ta\nimport ./PyraTurns.bend as Tu')
USE = '''#include state.inc
#use Fs: a_of w_of y_of made_of nap_of count_of flag sum4 Mok Ride Sand Scrap pair_keeps Sum Good whole Fine
'''
U = ['u0', 'u1', 'u2', 'u3', 'u8', 'u9', 'u10']
us = ', '.join(U)
UV = ', '.join(f'+{u}: Nat' for u in U)
NV = '+n8: Nat, +n9: Nat, +n10: Nat'
SEAT = [('0', '1n'), ('1', '1n'), ('2', '1n'), ('3', '1n'), ('8', 'O.awake(n8)'), ('9', 'O.awake(n9)'), ('10', 'O.awake(n10)')]


def nest(xs):
    return ''.join(f'({x}, ' for x in xs[:-1]) + xs[-1] + ')' * (len(xs) - 1)




STF = [('m0', 'Mill'), ('m1', 'Mill'), ('m2', 'Mill'), ('m3', 'Mill'), ('ks', 0), ('kn', 0), ('fs', 0), ('fg', 0), ('fi', 0), ('bi', 0), ('bs', 0), ('bn', 0), ('nb', 0), ('sold', 0)]
GHF = ['r0', 'r1', 'r2', 'r3', 'd', 'e', 'qs', 'qn', 'u0', 'u1', 'u2', 'u3', 'u8', 'u9', 'u10']


def st(sub, plus='+'):
    return 'St{' + ', '.join(sub.get(n, plus + n) for n, _ in STF) + '}'


def gh(sub, plus='+'):
    return 'Gh{' + ', '.join(sub.get(n, plus + n) for n in GHF) + '}'


HEAD = '$Con, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>'
head = '$con, f, done, rest'
ENV = '+fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z)'
env = 'fast, slow, ca, cb, beat'
naps = 'nap_of(bi), nap_of(bs), nap_of(bn)'
seen = lambda i, m='Id.': f'{m}seen($prs, tk, {i}, whole(xx, done, rest))'

out = IMP + USE + f'''
# The blocks of the 4x2 of PulvManyFour that do nothing in their turn: its sorter,
# gate, inverted sorter and node, the two ends, and the empty belt before the inlet, which
# dozes and falls asleep. Written by explore/pulver/many/proof/loop.py and pre.py.

def seen($Prs, +tk: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, $Parts, i), $Parts, tk, i, w)

def fall11(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {UV}, {NV}, h: Or.Ord(1n+f, done, Con{{11n, rest}}, {us}, n8, n9, n10)) -> Or.Ord(f, done, M.swap(rest), {us}, n8, n9, n10):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, (room, fuel_))) = h
  +fuel = {{fuel_ : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{{}})), Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), Nat.add(1n, f))}}
  ({nest([f"O.seat_nap(Tu.Of{{{k}n}}, 11n, done, rest, {v}, u{k}, u{k}, {v}, h{k}, {{==}}, {{==}})" for k, v in SEAT])},
    (O.cnt_nap(Tu.Past{{14n}}, 11n, done, rest, 0n, past), (O.room_nap(11n, done, rest, Or.asleep(n8, n9, n10), Or.asleep(n8, n9, n10), 10n, room, A.le_succ(Or.asleep(n8, n9, n10))), Or.fuel_nap(rest, u0, u1, u2, u3, f, fuel))))

def ord11(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {UV}, {NV}, h: Or.Ord(1n+f, done, Con{{11n, rest}}, {us}, n8, n9, n10)) -> Or.Ord(f, Sa.put(c, 11n, done), Sa.left(c, rest), {us}, n8, n9, n10):
  match c:
    case True{{}}:
      fall11(f, done, rest, {us}, n8, n9, n10, h)
    case False{{}}:
      Or.ord_go(11n, f, done, rest, {us}, {us}, n8, n9, n10, h, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, {{==}})

def work11(c: Bool, $Stf, +j: Nat, +done: +List<Nat>, +rest: +List<Nat>) -> {{G.requeue(c, still(j), 11n, whole($X, done, rest)) == whole({st({"nb": "j"}, "")}, Sa.put(c, 11n, done), Sa.left(c, rest)) : G.Work}}:
  match c:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}
'''
SIDES = {4: 'fs', 6: 'fg', 7: 'fi'}
for i in (4, 5, 6, 7, 12, 13):
    sub, s0 = {}, {}
    if i in SIDES:
        sub = {SIDES[i]: 'B.Sides{+e1, +n1, +w1, +s1}'}
        s0 = {SIDES[i]: 'B.Sides{e1, n1, w1, s1}'}
    out += f'''
def idle{i}(xx: St, zz: Gh, {HEAD}, good: Good($con, 1n+f, xx, zz, Con{{{i}n, rest}}, done)) -> Fine($con, f, {seen(f"{i}n", "")}):
  match xx zz:
    case {st(sub)} {gh({})}:
      (ord, more) = good
      ({st(s0, "")}, ({gh({}, "")}, (rest, (Con{{{i}n, done}}, ({{==}}, (Or.ord_go({i}n, f, done, rest, {us}, {us}, {naps}, ord, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}), more))))))
'''
out += f'''
def doze11($Con, $Stf, $Ghf, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +j: Nat, good: Good($con, 1n+f, $X, $Z, Con{{11n, rest}}, done)) -> Fine($con, f, G.requeue(Nat.is_eq(j, 60n), still(j), 11n, whole($X, done, rest))):
  (ord, more) = good
  %Equal.sym(G.Work, G.requeue(Nat.is_eq(j, 60n), still(j), 11n, whole($X, done, rest)), whole({st({"nb": "j"}, "")}, Sa.put(Nat.is_eq(j, 60n), 11n, done), Sa.left(Nat.is_eq(j, 60n), rest)), work11(Nat.is_eq(j, 60n), $stf, j, done, rest)) : Fine($con, f, _)
  ({st({"nb": "j"}, "")}, ($Z, (Sa.left(Nat.is_eq(j, 60n), rest), (Sa.put(Nat.is_eq(j, 60n), 11n, done), ({{==}}, (ord11(Nat.is_eq(j, 60n), f, done, rest, {us}, {naps}, ord), more))))))

def idle11(xx: St, zz: Gh, {HEAD}, good: Good($con, 1n+f, xx, zz, Con{{11n, rest}}, done)) -> Fine($con, f, {seen("11n", "")}):
  match xx zz:
    case $Xp $Zp:
      doze11($con, $stf, $ghf, f, done, rest, M.doze(Nat.is_lt(nb, 60n), nb), good)
'''
open(HERE + 'ManyIdle.src', 'w').write(out)

LIMP = IMP.replace('import ./PulvManyMills', 'import ./PulvManyIdle.bend as Id\nimport ./PulvManyMills')
LIMP = LIMP.replace('import ./PulvManyOrder', ''.join(f'import ./PulvManyMove{m}.bend as V{m}\n' for m in I4) + 'import ./PulvManyOrder').replace('import ./PulvManyTurns', 'import ./PulvManyTake.bend as Tk\nimport ./PulvManyTurns')
out = LIMP + USE + '''
# All turns of a tick in the 4x2 of PulvManyFour, in any order: what PulvManyState says holds
# at the end. Written by explore/pulver/many/proof/loop.py and pre.py.
'''
for m in I4:
    oth = [i for i in I4 if i != m]
    args = f'$con, {", ".join(f"m{i}" for i in oth)}, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold, done, rest, a, p, turn, ' + ', '.join(f'r{i}, u{i}' for i in oth) + f', u8, u9, u10, d, e, qs, qn, f, w, left, made, u{m}, y0, slow, beat, good'
    out += f'''
def at{m}(xx: St, zz: Gh, {HEAD}, {ENV}, good: Good($con, 1n+f, xx, zz, Con{{{m}n, rest}}, done)) -> Fine($con, f, {seen(f"{m}n")}):
  match xx zz:
    case {st({f"m{m}": "Mill{+a, +p, +turn}"})} {gh({f"r{m}": "Run{+w, +left, +y0, +made}"})}:
      V{m}.turn{m}({args})
'''
for i, X, o, uo in ((9, 'bs', 'bn', 'u10'), (10, 'bn', 'bs', 'u9')):
    out += f'''
def at{i}(xx: St, zz: Gh, {HEAD}, {ENV}, good: Good($con, 1n+f, xx, zz, Con{{{i}n, rest}}, done)) -> Fine($con, f, {seen(f"{i}n")}):
  match xx zz:
    case {st({X: "Band{+x, +low, +nap}"})} {gh({})}:
      Sa.turn{i}($con, f, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, {o}, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, {uo}, x, low, nap, u{i}, slow, cb, good)
'''
sub = {f'm{i}': f'Mill{{+a{i}, +p{i}, +t{i}}}' for i in I4}
sub.update({'fs': 'B.Sides{+e4, +n4, +w4, +s4}', 'fg': 'B.Sides{+e6, +n6, +w6, +s6}', 'fi': 'B.Sides{+e7, +n7, +w7, +s7}', 'bi': 'Band{+x, +low, +nap}', 'bs': 'Band{+b9, +l9, +z9}', 'bn': 'Band{+b10, +l10, +z10}'})
lows = 'a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, x, low, nap, b9, l9, z9, b10, l10, z10, nb'
WHICH = {**{m: f'at{m}' for m in I4}, 8: 'at8', 9: 'at9', 10: 'at10', **{i: f'Id.idle{i}' for i in (4, 5, 6, 7, 11, 12, 13)}}
out += f'''
def at8(xx: St, zz: Gh, {HEAD}, {ENV}, good: Good($con, 1n+f, xx, zz, Con{{8n, rest}}, done)) -> Fine($con, f, {seen("8n")}):
  match xx zz:
    case {st(sub)} {gh({})}:
      Tk.turn8($con, f, {lows}, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u9, u10, u8, fast, ca, good)

def outside(xx: St, zz: Gh, +j: Nat, {HEAD}, good: Good($con, 1n+f, xx, zz, Con{{14n+j, rest}}, done)) -> Empty:
  match xx zz:
    case $Xp $Zp:
      (ord, more) = good
      On.none_outside(j, 1n+f, done, rest, {us}, {naps}, ord)

def step(i: Nat, +xx: St, +zz: Gh, {HEAD}, {ENV}, good: Good($con, 1n+f, xx, zz, Con{{i, rest}}, done)) -> Fine($con, f, {seen("i")}):
  match i:
''' + ''.join(f'''    case {i}n:
      {WHICH[i]}(xx, zz, {head}, {(env + ", ") if not WHICH[i].startswith("Id") else ""}good)
''' for i in range(14)) + f'''    case 14n++j:
      Empty.absurd(Fine($con, f, {seen("14n+j")}), outside(xx, zz, j, {head}, good))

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

def nothing(xx: St, +g: Nat, +done: +List<Nat>, $Prs, +tk: B.Tick) -> {{G.run(g, $Parts, tk, whole(xx, done, Nil{{}})) == whole(xx, done, Nil{{}}) : G.Work}}:
  match xx:
    case $Xp:
      nil_run(g, $prs, $cel, tk, done, sold)

def nil_run(g: Nat, $Prs, $Cel, +tk: B.Tick, +done: +List<Nat>, +sold: Nat) -> {{G.run(g, $Parts, tk, work($cel, done, Nil{{}}, sold)) == work($cel, done, Nil{{}}, sold) : G.Work}}:
  match g:
    case 0n:
      {{==}}
    case 1n+h:
      {{==}}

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
i = out.index('def nil_run('); j = out.index('def go_run(')
nil = out[i:j]
out = out[:i] + out[j:]
out = out.replace('def nothing(', nil + 'def nothing(')
open(HERE + 'ManyLoop.src', 'w').write(out)
