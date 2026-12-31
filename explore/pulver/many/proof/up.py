"""Writes ManyNums.src (from items a second to ticks of work), ManyUp.src and ManyFirst.src. python3 up.py OLD
OLD: explore/pulver/proof of claude/bend2-pulver, whose size.src, up.src and first.src these follow."""
import re, sys, os
from tick import HERE, I, J, nest
OLD = sys.argv[1] + '/'
s = open(OLD + 'size.src').read()
s = s[s.index('# From items a second'):]
s = s.replace('for one pulverizer.', 'for the 4x2 of PulvManyFour.').replace('explore/pulver/proof/pre.py from size.src, after PressUp of claude/bend2-graphite', 'explore/pulver/many/proof/up.py and pre.py, after PulvSize of claude/bend2-pulver')


def r(a, b):
    global s
    assert a in s, a
    s = s.replace(a, b)


i = s.index('def fits_work'); j = s.index('\n\n', i)
f = s[i:j].replace('Nat.mul(3n, p)', 'Nat.mul(12n, p)').replace('Nat.mul(1n, $K)', 'Nat.mul(4n, $K)').replace('1(3pq)', '4(3pq)').replace('p3q <= 3pq', 'p3q <= 12pq').replace('A.le_of_eq(Nat.mul(Nat.mul(12n, p), q), Nat.mul(3n, Nat.mul(p, q)), A.mul_assoc(3n, p, q))', 'A.le_of_eq(Nat.mul(Nat.mul(12n, p), q), Nat.mul(12n, Nat.mul(p, q)), A.mul_assoc(12n, p, q))')
s = s[:i] + f + s[j:]
s = re.sub(r'(#: p3q = .*?)3n', r'\g<1>12n', s)
i = s.index('def two_over')
a, b = s[:i], s[i:]
a = a.replace('160(3pq)', '2080(3pq)').replace('240n', '3120n').replace('240pq', '3120pq')
b = b.replace('80(3pq)', '1600(3pq)').replace('240n', '4800n').replace('240pq', '4800pq')
s = re.sub(r'(#= Tri = .*?)3120n', r'\g<1>4800n', a) + b
IMP = '''import Base
import ./Arith.bend as A
import ./AnySupply.bend as Any
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyFour.bend as F
import ./PulvManyLists.bend as Ls
import ./PulvManyMade.bend as Md
import ./PulvManyNums.bend as Si
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManySold.bend as So
import ./PulvManyState.bend as Fs
import ./PulvManySums.bend as S
import ./PulvManySync.bend as Sy
import ./PulvManyToil.bend as To
import ./PulvManyUp.bend as Pu
import ./PyraBelt.bend as Be
import ./PyraLine.bend as Li
import ./PyraSlow.bend as Sl
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T
'''


def imp(skip):
    return ''.join(l + '\n' for l in IMP.splitlines() if l.rsplit(' ', 1)[1] not in skip)


s += '''
# The same with the constant out of sight: it is too long to write out.
def Late(+rn: Nat, +p: Nat, +gd: Nat) -> Type:
  &c:Nat -> @+ti:Nat -> @+so:Nat -> @+h:To.Sells(Nat.mul(3n, Nat.mul(p, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, ti, so) -> T.Le(Nat.mul(Nat.mul(40n, rn), ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), c))

def late(+rn: Nat, +p: Nat, +gd: Nat) -> Late(rn, p, gd):
  (Nat.mul(20n, Nat.mul(4800n, p)), +ti => +so => +h => toil_plain(rn, ti, so, p, gd, h))
'''
open(HERE + 'ManyNums.src', 'w').write(imp({'Si', 'Pu', 'Md', 'Ls', 'Be', 'Sl'}) + '\n' + s)

LISTS = '+c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>'
RD = 'sp, s2, c0, c1, c2, c3'
CON = f'+sp: U32, +s2: U32, {LISTS}, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>'
ENV = '+fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb)'
ASK = '+n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat'
KN = '+top: T.Le(Nat.mul(rn, 2n), Nat.mul(12n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))'
Y0 = lambda t: f'Gh{{{J(["Run{39n, C.ticks(" + t + "), 0n, 0n}"] * 4)}, {J(["0n"] * 11)}}}'
GOOD = lambda t, g: f'Good({t}, {RD}, B.tick_of(0n, False{{}}), ra, rb, k, {g}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0, 0, 0, 0, 0n, Md.new(), {Y0(t)}, Nil{{}}, Md.order())'
PL = lambda t, g: f'G.Plant{{F.parts({t}, {RD}), [G.Feed{{Some{{8n}}, Game.South{{}}, 11n, 1n, R.per_tick(R.Rate{{n, d}})}}], {g}}}'
K = 'Nat.mul(3n, Nat.mul(1n+rp, 1n+gd))'
RUN = lambda t: f'w, Md.new(), {Y0(t)}, {RD}, ra, rb, {K}, R.per_tick(R.Rate{{n, d}}), Nat.mul(2n, 1n+rp), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), B.tick_of(0n, False{{}}), 0n, 0n, False{{}}, 0n, Md.order(), 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0, 0, 0, 0, fast, slow, ca, cb, (Si.fits_work(rn, 1n+rp, 1n+gd, top), (Si.fits_scrap(rn, gn, 1n+rp, 1n+gd, en), Si.scrap_is(1n+rp, 1n+gd))), A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd)))'
u = imp({'Pu', 'Be', 'Sl', 'Ls', 'Up', 'Rs'}) + f'''import ./PulvManyTick.bend as Tk
#include state.inc
#use Fs: Mok Good

# The plant of the 4x2 keeps up at every rate up to 6 a second, for all arrivals that keep the
# guarantee. Written by explore/pulver/many/proof/up.py and pre.py, after PulvUp of claude/bend2-pulver.

# ---- The first state is good ----

def mill_start(t: M.Timing) -> Mok(t, 0n, 0n, 0, Mill{{0n, 0, 0n}}, Run{{39n, C.ticks(t), 0n, 0n}}):
  match t:
    case M.Float{{}}:
      (C.wound_start(M.Float{{}}), (Unit{{}}, (Unit{{}}, ({{==}}, ({{==}}, {{==}})))))
    case M.Nominal{{}}:
      (C.wound_start(M.Nominal{{}}), ({{==}}, (Unit{{}}, ({{==}}, ({{==}}, {{==}})))))

def ride_start(+rs: +List<Ta.Page>, c: Ro.Clear(rs)) -> Ro.Riding(rs, Li.P0{{}}, M.one(), 0n, 0n):
  (+ok, +z) = c
  (Unit{{}}, (Unit{{}}, Ro.empty_known(rs, ok, z, 0n)))

def good_start(+t: M.Timing, {CON}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +k: Nat, +c: Nat) -> {GOOD('t', 'Nat.mul(c, 0n)')}:
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : {GOOD('t', '_')}
  (({nest(["({==}, {==})"] * 7)}, ({{==}}, ({{==}}, {{==}}))),
    {nest(["mill_start(t)"] * 4 + ["(Pa.pair_start(0n), ride_start(rb, cb))"] * 2 + ["(ride_start(ra, ca), ((A.zero_le(Nat.mul(40n, k)), ({==}, ({==}, {==}))), (Unit{}, (A.zero_le(Nat.mul(4n, k)), (S.many_start(k, 4n, 156n, wide(k)), {==})))))", "{==}"])})

#: ik = Nat.mul(156n, k)
#: mk = Nat.mul(4n, k)
def wide(+k: Nat) -> @le{{39mk <= ik}}:
  @lin{{39(4k) <= 156k}}

# ---- For all arrivals ----

#= Gs = [R.per_tick(R.Rate{{gn, gd}})]
def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +m: G.Plant, fair: GL.Fair($Gs, w, m, Md.dawn())) -> M.Yes(Any.settles(GL.seen(w, 0n, m, Md.dawn()), R.per_tick(R.Rate{{gn, gd}}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{{gn, gd}}), GL.seen(w, 0n, m, Md.dawn()), Any.settles(GL.seen(w, 0n, m, Md.dawn()), R.per_tick(R.Rate{{gn, gd}}), 0n), {{==}}, fair(0n))

# Under Nominal timing the sand comes.
def goal_kept({CON}, {ENV}, {ASK}, {KN}) -> GL.sure(~G.report, R.per_tick(R.Rate{{rn, rp}}), 1n, $Gs, {PL('M.Nominal{}', '0n')}, Md.dawn()):
  (Nat.mul(3120n, 1n+rp), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~G.report, w, {PL('M.Nominal{}', '0n')}, Md.dawn()))), Nat.mul(3120n, 1n+rp)),
      Si.sold_plain(rn, Any.ticks(w), Nat.add(GL.gained(~G.report, w, {PL('M.Nominal{}', '0n')}, Md.dawn()), 0n), 1n+rp, gd,
        So.runs({RUN('M.Nominal{}')}, good_start(M.Nominal{{}}, {RD}, ra, rb, ca, cb, {K}, Nat.mul(2n, 1n+rp)), {{==}}, {{==}}, settled(gn, gd, w, {PL('M.Nominal{}', '0n')}, fair)))))

# Under Float the four pulverizers work 40 full ticks for each sand asked for.
def toil_from({CON}, {ENV}, {ASK}, {KN}, late: Si.Late(rn, 1n+rp, gd)) -> GL.sure(~(y9 => GL.work(y9)), R.per_tick(GL.times(R.Rate{{40n, 0n}}, R.Rate{{rn, rp}})), 1n, $Gs, {PL('M.Float{}', '15n')}, Md.dawn()):
  (+c, all) = late
  (c, +w => fair =>
    A.covers_of_le(Nat.mul(Nat.mul(40n, rn), Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~(y9 => GL.work(y9)), w, {PL('M.Float{}', '15n')}, Md.dawn()))), c),
      all(Any.ticks(w), Nat.add(GL.gained(~(y9 => GL.work(y9)), w, {PL('M.Float{}', '15n')}, Md.dawn()), 0n),
        To.runs({RUN('M.Float{}')}, good_start(M.Float{{}}, {RD}, ra, rb, ca, cb, {K}, Nat.mul(2n, 1n+rp)), {{==}}, {{==}}, settled(gn, gd, w, {PL('M.Float{}', '15n')}, fair)))))

def toil_kept({CON}, {ENV}, {ASK}, {KN}) -> GL.sure(~(y9 => GL.work(y9)), R.per_tick(GL.times(R.Rate{{40n, 0n}}, R.Rate{{rn, rp}})), 1n, $Gs, {PL('M.Float{}', '15n')}, Md.dawn()):
  toil_from({RD}, ra, rb, fast, slow, ca, cb, n, d, rn, rp, gn, gd, top, en, Si.late(rn, 1n+rp, gd))
'''
a, b = u.index('#: ik ='), u.index('# ---- For all arrivals')
w = u[a:b]; u = u[:a] + u[b:]; u = u.replace('def mill_start', w + 'def mill_start', 1)
open(HERE + 'ManyUp.src', 'w').write(u)

o = open(OLD + 'first.src').read()
head = o[o.index('#= Of ='):]
head = head.replace('Rate{3n, 1n}', 'Rate{12n, 1n}')
i = head.index('# The 3x1 of cost 67'); head = head[:i] + '''# The 4x2 of cost 242 keeps up at every rate up to 6 sand a second, for every
# pattern of arrivals that keeps the guarantee, for every order of the
# neighbours and under both timings. Nothing is left open.
law four_pulverizers:
  Up.AnyUp(Rs.sand(), Md.print(), R.Rate{12n, 1n})

def four_pulverizers():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l => both(r, rs, gs, l, le, only(r, rs, h), only(r, gs, g))
'''
ROAD = '43003360, 18790482, c0, c1, c2, c3, Be.ins(), Sl.slow(), Ls.fast_road(), Ls.slow_road(), CLEARA, CLEARB, $asks, top, en'
Fi = imp({'Pu', 'Si', 'So', 'To', 'Fs', 'S', 'Sy', 'Mb', 'Any', 'C', 'F', 'Pa', 'Li', 'Game', 'Ta', 'T', 'A'}).replace('import ./PulvManyNums', 'import ./PulvManyNums') + f'''import ./Arith.bend as A
import ./PulvManyUp.bend as Pu
import ./Timing.bend as T

# The law of the 4x2 for four pulverizers. Written by explore/pulver/many/proof/up.py and
# pre.py, after PulvFirst of claude/bend2-pulver.

#= Asks = {ASK}
#= asks = n, d, rn, rp, gn, gd
#= Known = {KN}
#= Gs = [R.per_tick(R.Rate{{gn, gd}})]

'''
for nm, T_, goal, pu in (('sold', 'M.Nominal{}', 'GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, $Gs, ', 'goal_kept'), ('toiled', 'M.Float{}', 'GL.Floats(G.toils_of(Rs.sand()), R.Rate{rn, rp}, 1n, $Gs, ', 'toil_kept')):
    call = f'Pu.{pu}({ROAD})'
    if nm == 'toiled':
        call = f'({call}, Unit{{}})'
    Fi += f'''def {nm}_from($Asks, $Known, +x: G.Live, h: Md.Ready({T_}, n, d, x)) -> {goal}x):
  (+c0, h1) = h
  (+c1, h2) = h1
  (+c2, h3) = h2
  (+c3, e) = h3
  %e : {goal}_)
  {call}

def {nm}(+l: B.Luck, $Asks, $Known) -> {goal}Up.begin(Rs.sand(), Md.print(), [R.Rate{{n, d}}], {T_}, l)):
  {nm}_from($asks, top, en, Up.begin(Rs.sand(), Md.print(), [R.Rate{{n, d}}], {T_}, l), Md.begins_ready({T_}, l, n, d))

'''
Fi = Fi.replace('CLEARA', 'Ls.fast_clear()').replace('CLEARB', 'Ls.slow_clear()') + head
open(HERE + 'ManyFirst.src', 'w').write(Fi)
