"""Writes triTick.src: from the evening of a tick of PulvTri to the next. python3 tritick.py"""
import os
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
I = range(3)
J = ', '.join


def nest(xs):
    return ''.join(f'({x}, ' for x in xs[:-1]) + xs[-1] + ')' * (len(xs) - 1)


# all fields of a state and what is known of it, by name and type
MS = [(f'{n}{i}', ty) for i in I for n, ty in (('a', 'Nat'), ('p', 'U32'), ('t', 'Nat'))]
MID = [('ks', 'Pa.Kept'), ('fs', 'B.Sides'), ('lf', 'Lift')]
B7 = [('x', 'Li.Pos'), ('low', 'U32'), ('nap', 'Nat')]
BO = [('b5', 'Li.Pos'), ('l5', 'U32'), ('n5', 'Nat'), ('b8', 'Li.Pos'), ('l8', 'U32'), ('n8', 'Nat'), ('nb', 'Nat')]
RS = [(f'{n}{i}', 'Nat') for i in I for n in 'wjyq']
GH = [(n, 'Nat') for n in ('d', 'e', 'v', 'qs', 'qc')]
US = [(n, 'Nat') for n in ('u0', 'u1', 'u2', 'u4', 'u5', 'u7', 'u8')]
par = lambda fs: J(f'+{n}: {t}' for n, t in fs)
arg = lambda fs: J(n for n, _ in fs)


def st(ks='ks', sold='sold', p=''):
    m = J(f'Mill{{{p}a{i}, {p}p{i}, {p}t{i}}}' for i in I)
    s = '0n' if sold == '0n' else p + sold
    return f'St{{{m}, {p}{ks}, {p}fs, {p}lf, Band{{{p}b5, {p}l5, {p}n5}}, Band{{{p}x, {p}low, {p}nap}}, Band{{{p}b8, {p}l8, {p}n8}}, {p}nb, {s}}}'


def gh(ys=None, us=arg(US), p=''):
    r = J(f'Run{{{p}w{i}, {p}j{i}, {(p + "y" + str(i)) if ys is None else ys}, {p}q{i}}}' for i in I)
    return f'Gh{{{r}, {p}d, {p}e, {p}v, {p}qs, {p}qc, {us}}}'


PS, PZ = st(p='+'), gh(us=J('+' + n for n, _ in US), p='+')
MILLS = J(f'Mill{{a{i}, p{i}, t{i}}}' for i in I)
C5, C7, C8 = 'Band{b5, l5, n5}', 'Band{x, low, nap}', 'Band{b8, l8, n8}'
CELLS = lambda ks: f'cells({MILLS}, {ks}, fs, lf, {C5}, {C7}, {C8}, nb)'
AW = 'a0, a1, a2, w0, w1, w2'
HS, OS, PN = 'h0, h1, h2', 'o0, o1, o2', 'p0, p1, p2'
HP, OP = '+h0: Nat, +h1: Nat, +h2: Nat', '+o0: U32, +o1: U32, +o2: U32'
NEWH = J(f'Nat.add(y{i}, h{i})' for i in I)
MADE = 'sum3(q0, q1, q2)'
RV = 'List.reverse.go(&2, Nat, done, Nil{})'
Q8 = 'eve(Nat.is_eq(n8, 60n), qs)'
D8 = f'Pa.day(ks, {Q8})'
ENV = '+fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb)'
env = 'fast, ok, slow, same, ca, cb'
MIS = lambda k: f'{MILLS}, {k}, fs, lf, {C5}, {C8}, nb'
NAPS = 'n5, nap, n8'
PREFIX = '$Prs, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, '
prefix = '$prs, tk, ra, rb, k, '
PO = 'Po.Pool(k, g, m, s, r, d, e, v, '

if __name__ == '__main__':
    out = '''import Base
import ./Arith.bend as A
import ./AnySupply.bend as Any
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvPool.bend as Po
import ./PulvSums.bend as S
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriDock.bend as Do
import ./PulvTriFeed.bend as Fd
import ./PulvTriFront.bend as Fr
import ./PulvTriLoop.bend as Lo
import ./PulvTriMill.bend as Mi
import ./PulvTriOrder.bend as On
import ./PulvTriSand.bend as Sa
import ./PulvTriState.bend as Fs
import ./PulvTriTime.bend as Ti
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T
#include tristate.inc

# A whole tick of the 7x1 of PulvTri. Written by explore/pulver/proof/tritick.py and pre.py,
# after PulvManyTick of claude/bend2-pulver2.

# ---- The evening: a belt that sleeps counts as rolled ----

def eve(c: Bool, +q: Nat) -> Nat:
  match c:
    case True{}:
      A.pred(q)
    case False{}:
      q

def asleep_low(nap: Nat, +low: U32, +now: {Nat.is_eq(nap, 60n) == True{} : Bool}, dz: Ro.Drowsy(nap, low)) -> {low == M.one() : U32}:
  match nap:
    case 0n:
      Empty.absurd({low == M.one() : U32}, M.clash(now))
    case 1n+n:
      dz

def asleep_known(b: Li.Pos, +rs: +List<Ta.Page>, +clear: Ro.Clear(rs), +low: U32, +nap: Nat, +e: Nat, +now: {Nat.is_eq(nap, 60n) == True{} : Bool}, n: M.Both(Ro.Napped(b, nap), Ro.Drowsy(nap, low))) -> Ta.K(rs, b, low, e):
  match b:
    case Li.P0{}:
      (+ok, +z) = clear
      (n1, n2) = n
      %Equal.sym(U32, low, M.one(), asleep_low(nap, low, now, n2)) : Ta.K(rs, Li.P0{}, _, e)
      Ro.empty_known(rs, ok, z, e)
#for V=P1{p} | V=P2{p, q} | V=P3{p, q, r}
    case Li.<V>:
      (n1, n2) = n
      Empty.absurd(Ta.K(rs, Li.<V>, low, e), Sa.awake_one(nap, n1, now))
#end

def eve_ride(c: Bool, +rs: +List<Ta.Page>, +clear: Ro.Clear(rs), +b: Li.Pos, +low: U32, +nap: Nat, +q: Nat, +now: {Nat.is_eq(nap, 60n) == c : Bool}, +r: Ro.Riding(rs, b, low, nap, q)) -> Ro.Riding(rs, b, low, nap, eve(c, q)):
  match c:
    case True{}:
      Sa.ride_with(rs, b, low, nap, A.pred(q), Sa.nap_of_ride(rs, b, low, nap, q, r), asleep_known(b, rs, clear, low, nap, A.pred(q), now, Sa.nap_of_ride(rs, b, low, nap, q, r)))
    case False{}:
      r

def eve_duo(c: Bool, +s: Pa.Kept, +w: Nat, +x: Nat, +q: Nat, +z: Nat, d: Pa.Duo(s, w, x, q, 0n, 0n, M.ones(c), z)) -> Pa.Duo(s, w, x, eve(c, q), 0n, 0n, 0n, z):
  match c:
    case True{}:
      Pa.pair_roll(s, w, x, q, 0n, 0n, z, d)
    case False{}:
      d

def slept_flag(+u: Nat, +n: Nat, +zero: {0n == u : Nat}) -> {Nat.add(u, O.slept(n)) == M.ones(Nat.is_eq(n, 60n)) : Nat}:
  %zero : {Nat.add(_, O.slept(n)) == M.ones(Nat.is_eq(n, 60n)) : Nat}
  {==}

def day_flag(+n: Nat, +w: Nat, +x: Nat, +s: Pa.Kept, +q: Nat, +z: Nat, d: Pa.Duo(s, w, x, q, 1n, 1n, 1n, z)) -> Pa.Duo(s, w, x, q, 1n, 1n, Nat.add(O.awake(n), O.slept(n)), z):
  %Equal.sym(Nat, Nat.add(O.awake(n), O.slept(n)), 1n, Or.both_one(Nat.is_eq(n, 60n))) : Pa.Duo(s, w, x, q, 1n, 1n, _, z)
  d

#= Q8 = eve(Nat.is_eq(n, 60n), q)
def day_sand(+rb: +List<Ta.Page>, +cb: Ro.Clear(rb), +z: Nat, +z4: T.Le(z, 4n), +ks: Pa.Kept, +w: Nat, +x: Nat, +q: Nat, +u0: Nat, +u1: Nat, +u8: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e0: {0n == u0 : Nat}, +e1: {0n == u1 : Nat}, +e8: {0n == u8 : Nat}, h: Sand(rb, z, ks, w, x, q, u0, u1, u8, Band{b, low, n})) ->
    Sand(rb, Pa.ahead(z), Pa.day(ks, $Q8), w, x, $Q8, 1n, 1n, O.awake(n), Band{b, low, n}):
  (duo, +ride) = h
  (day_flag(n, w, x, Pa.day(ks, $Q8), $Q8, Pa.ahead(z), Pa.pair_day(ks, w, x, $Q8, z, z4, eve_duo(Nat.is_eq(n, 60n), ks, w, x, q, z,
    (%Equal.sym(Nat, 0n, u0, e0) : Pa.Duo(ks, w, x, q, _, 0n, M.ones(Nat.is_eq(n, 60n)), z)
      (%Equal.sym(Nat, 0n, u1, e1) : Pa.Duo(ks, w, x, q, u0, _, M.ones(Nat.is_eq(n, 60n)), z)
        (%slept_flag(u8, n, e8) : Pa.Duo(ks, w, x, q, u0, u1, _, z); duo)))))), eve_ride(Nat.is_eq(n, 60n), rb, cb, b, low, n, q, {==}, ride))

# ---- Conveyor 5 ----

def dock_eve(b: Li.Pos, +s2: U32, +low: U32, +nap: Nat, +n: Nat, +w: Nat, +d: Do.Dock(b, s2, low, nap, n, w, 0n, O.slept(nap))) -> Do.Dock(b, s2, low, nap, n, w, 0n, 0n):
  match b:
    case Li.P0{}:
      d
    case Li.P1{p}:
      (+z, (re, le)) = d
      (z, (re, (%z : T.Le(Nat.add(Nat.add(n, 24n), 0n), Nat.add(w, O.slept(_))) -> T.Le(Nat.add(Nat.add(n, 24n), 0n), Nat.add(w, 0n)); q => q)(le)))
    case Li.P2{p, q}:
      d
    case Li.P3{p, q, r}:
      d

def day_dock(+b: Li.Pos, +low: U32, +nap: Nat, +s2: U32, +n: Nat, +w: Nat, +u2: Nat, +u5: Nat, +e2: {0n == u2 : Nat}, +e5: {0n == u5 : Nat}, h: Dock5(Band{b, low, nap}, s2, n, w, u2, u5)) -> Dock5(Band{b, low, nap}, s2, n, w, 1n, O.awake(nap)):
  (dk, np) = h
  ((%Equal.sym(Nat, Nat.add(O.awake(nap), O.slept(nap)), 1n, Or.both_one(Nat.is_eq(nap, 60n))) : Do.Dock(b, s2, low, nap, n, w, 1n, _)
    Do.dock_day(b, s2, low, nap, n, w, dock_eve(b, s2, low, nap, n, w, (%Equal.sym(Nat, 0n, u2, e2) : Do.Dock(b, s2, low, nap, n, w, _, O.slept(nap)); (%Equal.sym(Nat, 0n, u5, e5) : Do.Dock(b, s2, low, nap, n, w, u2, Nat.add(_, O.slept(nap))); dk))))), np)

# ---- The scrap ----

#= Pl = +k: Nat, +g: Nat, +l: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat
#= pl = k, g, l, s, r, d, e, v
# An empty belt in the evening leaves nothing at the inlet.
def eve_pool(c: Bool, b: Li.Pos, $Pl, +nap: Nat, +now: {Nat.is_eq(nap, 60n) == c : Bool}, n: Ro.Napped(b, nap), +dry: Dry(M.ones(c), Li.count(b), l), +h: Po.Pool(k, g, Nat.add(Li.count(b), l), s, r, d, e, v, 0n, M.ones(c), 0n)) -> Po.Pool(k, g, Nat.add(Li.count(b), l), s, r, d, e, v, 0n, 0n, 0n):
  match c b:
    case False{} b:
      h
    case True{} Li.P0{}:
      %Equal.sym(Nat, l, 0n, dry) : Po.Pool(k, g, _, s, r, d, e, v, 0n, 0n, 0n)
      Po.dry(k, g, s, r, d, e, v, 0n, 1n, 0n, (%dry : Po.Pool(k, g, _, s, r, d, e, v, 0n, 1n, 0n); h))
#for V=P1{p}; N=1n | V=P2{p, q}; N=2n | V=P3{p, q, r9}; N=3n
    case True{} Li.<V>:
      Empty.absurd(Po.Pool(k, g, Nat.add(<N>, l), s, r, d, e, v, 0n, 0n, 0n), Sa.awake_one(nap, n, now))
#end

# In the first tick there is no power, but nothing was asked for before it.
def Cool(warm: Bool, +d: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      {d == 0n : Nat}

def day_cold(warm: Bool, +k: Nat, +d: Nat, +x: Nat, +hx: @le{x <= 3k}, h: Cool(warm, d)) -> Bk.Cold(warm, k, Nat.add(d, x)):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      %Equal.sym(Nat, d, 0n, h) : T.Le(Nat.add(_, x), Nat.mul(3n, k))
      hx

def swap(+n: Nat, +b: Nat, +l: Nat) -> {Nat.add(b, Nat.add(n, l)) == Nat.add(n, Nat.add(b, l)) : Nat}:
  A.add_left_comm(b, n, l)

#: us = sum3(u0, u1, u2)
def none_three(+u0: Nat, +u1: Nat, +u2: Nat, +e0: {0n == u0 : Nat}, +e1: {0n == u1 : Nat}, +e2: {0n == u2 : Nat}) -> {0n == sum3(u0, u1, u2) : Nat}:
  %e0 : {0n == sum3(_, u1, u2) : Nat}
  %e1 : {0n == sum3(0n, _, u2) : Nat}
  %e2 : {0n == sum3(0n, 0n, _) : Nat}
  {==}

def napped_of(+ra: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, r: Ro.Riding(ra, b, low, nap, 15n)) -> Ro.Napped(b, nap):
  (n1, more) = r
  n1

#: bk = Nat.mul(b, k)
def day_pool($Pl, +ra: +List<Ta.Page>, +x: Li.Pos, +low: U32, +nap: Nat, +b: Nat, +hh: Nat, +xx: Nat, +hx: @le{xx <= 3k}, +g40: @le{g <= 40k}, +owe: @le{g + xx <= hh + 40bk}, +u: Nat, +u4: Nat, +u7: Nat, +zu: {0n == u : Nat}, +z4: {0n == u4 : Nat}, +z7: {0n == u7 : Nat},
  ride: Ro.Riding(ra, x, low, nap, 15n), dry: Dry(Nat.add(u7, O.slept(nap)), Li.count(x), l), h: Po.Pool(k, g, Nat.add(Li.count(x), l), s, r, d, e, v, u, Nat.add(u7, O.slept(nap)), u4)) -> Po.Pool(k, hh, Nat.add(Li.count(x), Nat.add(b, l)), s, r, Nat.add(d, xx), e, v, 3n, 1n, 1n):
  %swap(Li.count(x), b, l) : Po.Pool(k, hh, _, s, r, Nat.add(d, xx), e, v, 3n, 1n, 1n)
  Po.day(k, g, Nat.add(Li.count(x), l), s, r, d, e, v, hh, b, xx, hx, g40, owe, eve_pool(Nat.is_eq(nap, 60n), x, $pl, nap, {==}, napped_of(ra, x, low, nap, ride),
    (%slept_flag(u7, nap, z7) : Dry(_, Li.count(x), l); dry),
    (%Equal.sym(Nat, 0n, u, zu) : Po.Pool(k, g, Nat.add(Li.count(x), l), s, r, d, e, v, _, M.ones(Nat.is_eq(nap, 60n)), 0n)
      (%Equal.sym(Nat, 0n, u4, z4) : Po.Pool(k, g, Nat.add(Li.count(x), l), s, r, d, e, v, u, M.ones(Nat.is_eq(nap, 60n)), _)
        (%slept_flag(u7, nap, z7) : Po.Pool(k, g, Nat.add(Li.count(x), l), s, r, d, e, v, u, _, u4); h)))))

# ---- What the pulverizers keep stays ----

def day_mine(s: Pa.Kept, +q: Nat) -> {Pa.mine(Pa.day(s, q)) == Pa.mine(s) : Nat}:
  match s:
    case Pa.Free{m}:
      {==}
    case Pa.Mine{r, soon}:
      {==}
    case Pa.Yours{r, soon}:
      {==}

def day_other(s: Pa.Kept, +q: Nat) -> {Pa.mine(Pa.flip(Pa.day(s, q))) == Pa.mine(Pa.flip(s)) : Nat}:
  match s:
    case Pa.Free{m}:
      {==}
    case Pa.Mine{r, soon}:
      {==}
    case Pa.Yours{r, soon}:
      {==}

def day_keeps(+s: Pa.Kept, +q: Nat) -> {pair_keeps(Pa.day(s, q)) == pair_keeps(s) : Nat}:
  %Equal.sym(Nat, Pa.mine(Pa.day(s, q)), Pa.mine(s), day_mine(s, q)) : {Nat.add(_, Pa.mine(Pa.flip(Pa.day(s, q)))) == pair_keeps(s) : Nat}
  %Equal.sym(Nat, Pa.mine(Pa.flip(Pa.day(s, q))), Pa.mine(Pa.flip(s)), day_other(s, q)) : {Nat.add(Pa.mine(s), _) == pair_keeps(s) : Nat}
  {==}

#= Rest = mill(Pa.Free{True{}}, m2), flips(fs), lift(lf), band(0n, bc), G.Still{}, band(1n, bi), band(0n, bs), still(nb), G.Still{}, G.Still{}
def day_cells($Cel, +q: Nat) -> {cells(m0, m1, m2, Pa.day(ks, q), fs, lf, bc, bi, bs, nb) == cells($cel) : +List<G.Cell>}:
  %Equal.sym(G.Cell, mill(Pa.day(ks, q), m0), mill(ks, m0), Mi.mill_same(m0, ks, Pa.day(ks, q), day_mine(ks, q))) : {[_, mill(Pa.flip(Pa.day(ks, q)), m1), $Rest] == cells($cel) : +List<G.Cell>}
  %Equal.sym(G.Cell, mill(Pa.flip(Pa.day(ks, q)), m1), mill(Pa.flip(ks), m1), Mi.mill_same(m1, Pa.flip(ks), Pa.flip(Pa.day(ks, q)), day_other(ks, q))) : {[mill(ks, m0), _, $Rest] == cells($cel) : +List<G.Cell>}
  {==}

# ---- At most five wait ----

#= Or5 = ({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat})
def Capped(+lv: Nat) -> Type:
  &lv2:Nat -> {Nat.min(lv, 5n) == lv2 : Nat} & ($Or5)

def cap_five(q: Nat) -> {Nat.min(5n+q, 5n) == 5n : Nat}:
  match q:
    case 0n:
      {==}
    case 1n+x:
      {==}

def cap_at(lv: Nat) -> Capped(lv):
  match lv:
''' + ''.join(f'''    case {n}n:
      ({n}n, ({{==}}, Inl{{({{==}}, {{==}})}}))
''' for n in range(5)) + '''    case 5n++q:
      (5n, (cap_five(q), Inr{(q, ({==}, {==}))}))

# What the supply still owes: nothing to a full inlet.
def kept(full: Bool, +h: Nat) -> Nat:
  match full:
    case True{}:
      0n
    case False{}:
      h

def six(c: Nat, +q: Nat) -> {1n+Nat.add(c, 5n+q) == 6n+Nat.add(c, q) : Nat}:
  match c:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, y => 1n+y, 1n+Nat.add(p, 5n+q), 6n+Nat.add(p, q), six(p, q))

#= Pq = +k: Nat, +g: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat
#= pq = k, g, s, r, d, e, v
def full_pool(n: Nat, $Pq, +q: Nat, +full: Po.Brim(s, r), +wet: Fd.Wet(n, 5n+q), +h: Po.Pool(k, g, Nat.add(n, 5n+q), s, r, d, e, v, 3n, 1n, 1n)) -> M.Both(Fd.Wet(n, 5n), Po.Pool(k, 0n, Nat.add(n, 5n), s, r, d, e, v, 3n, 1n, 1n)):
  match n:
    case 0n:
      Empty.absurd(M.Both(Fd.Wet(0n, 5n), Po.Pool(k, 0n, 5n, s, r, d, e, v, 3n, 1n, 1n)), A.succ_zero(4n+q, wet))
    case 1n++c:
      (Unit{}, (%Equal.sym(Nat, 1n+Nat.add(c, 5n), 6n+Nat.add(c, 0n), six(c, 0n)) : Po.Pool(k, 0n, _, s, r, d, e, v, 3n, 1n, 1n)
        Po.brims(k, g, Nat.add(c, q), Nat.add(c, 0n), s, r, d, e, v, full, (%six(c, q) : Po.Pool(k, g, _, s, r, d, e, v, 3n, 1n, 1n); h))))

#= Cap2 = kept(Nat.is_le(5n, lv2), g)
def cap_pool($Pq, +n: Nat, +lv: Nat, +lv2: Nat, +full: Po.Brim(s, r), wet: Fd.Wet(n, lv), h: Po.Pool(k, g, Nat.add(n, lv), s, r, d, e, v, 3n, 1n, 1n), or: $Or5) -> M.Both(Fd.Wet(n, lv2), Po.Pool(k, $Cap2, Nat.add(n, lv2), s, r, d, e, v, 3n, 1n, 1n)):
  match or:
    case Inl{both}:
      (+eq, no) = both
      %Equal.sym(Bool, Nat.is_le(5n, lv2), False{}, no) : M.Both(Fd.Wet(n, lv2), Po.Pool(k, kept(_, g), Nat.add(n, lv2), s, r, d, e, v, 3n, 1n, 1n))
      ((%eq : Fd.Wet(n, _); wet), (%eq : Po.Pool(k, g, Nat.add(n, _), s, r, d, e, v, 3n, 1n, 1n); h))
    case Inr{more}:
      (+q, both) = more
      (+big, five) = both
      %Equal.sym(Nat, lv2, 5n, five) : M.Both(Fd.Wet(n, _), Po.Pool(k, kept(Nat.is_le(5n, _), g), Nat.add(n, _), s, r, d, e, v, 3n, 1n, 1n))
      full_pool(n, $pq, q, full, (%big : Fd.Wet(n, _); wet), (%big : Po.Pool(k, g, Nat.add(n, _), s, r, d, e, v, 3n, 1n, 1n); h))

# ---- From the evening to the next evening ----

def state_of(xx: St, +done: +List<Nat>, +lv: Nat, +now: Nat, +warm: Bool) -> G.State:
  match xx:
    case $Xp:
      G.State{cells($cel), List.reverse.go(&2, Nat, done, Nil{}), [lv], now, warm, False{}}

def sold_of(xx: St) -> Nat:
  match xx:
    case $Xp:
      sold

#= Day = $Prs, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32
#= day = $prs, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, o0, o1, o2
#= G2 = $prs, tk, ra, rb, k, kept(Nat.is_le(5n, lv), hh), lv, base, was, z, h0, h1, h2, o0, o1, o2
def Evening($Day, +now: Nat, +r: G.After) -> Type:
  &lv:Nat -> &xx:St -> &zz:Gh -> &f:Nat -> &done:+List<Nat> -> {r == G.After{state_of(xx, done, lv, now, True{}), sold_of(xx)} : G.After} & Good($G2, f, xx, zz, Nil{}, done)

def close_is(xx: St, +done: +List<Nat>, +lv: Nat, +now: Nat) -> {G.close(G.Pour{[lv], whole(xx, done, Nil{})}, now, False{}) == G.After{state_of(xx, done, lv, now, True{}), sold_of(xx)} : G.After}:
  match xx:
    case $Xp:
      {==}

# What the supply owes after the tick is at most one scrap, unless the inlet is full.
def state_in(r: G.After) -> G.State:
  match r:
    case G.After{s, sold}:
      s

def Low(+k: Nat, +hh: Nat, +r: G.After) -> Data:
  T.Le(kept(Nat.is_le(5n, Any.nth_nat(GL.levels_of(state_in(r)), 0n)), hh), Nat.mul(40n, k))

def low_is(w: G.Work, +k: Nat, +hh: Nat, +lv: Nat, +now: Nat, h: Low(k, hh, G.close(G.Pour{[lv], w}, now, False{}))) -> T.Le(kept(Nat.is_le(5n, lv), hh), Nat.mul(40n, k)):
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      h

def Dusk($Day, +now: Nat, +r: G.After) -> Type:
  Low(k, hh, r) -> Evening($day, now, r)

def after_turns($Day, +lv: Nat, +now: Nat, +wo: G.Work, ended: Lo.Ended($G2, wo)) -> Evening($day, now, G.close(G.Pour{[lv], wo}, now, False{})):
  (+xx, more1) = ended
  (+zz, more2) = more1
  (+f, more3) = more2
  (+done, more4) = more3
  (its, good) = more4
  %Equal.sym(G.Work, wo, whole(xx, done, Nil{}), its) : Evening($day, now, G.close(G.Pour{[lv], _}, now, False{}))
  %Equal.sym(G.After, G.close(G.Pour{[lv], whole(xx, done, Nil{})}, now, False{}), G.After{state_of(xx, done, lv, now, True{}), sold_of(xx)}, close_is(xx, done, lv, now)) : Evening($day, now, _)
  (lv, (xx, (zz, (f, (done, ({==}, good))))))

'''
    out = out.replace(''' (%z : T.Le(Nat.add(Nat.add(n, 24n), 0n), Nat.add(w, O.slept(_))) -> T.Le(Nat.add(Nat.add(n, 24n), 0n), Nat.add(w, 0n)); q => q)(le)''', ' le_eve(Nat.add(Nat.add(n, 24n), 0n), w, nap, z, le)')
    out = out.replace('def dock_eve(', '''def slept_none(+nap: Nat, +z: {nap == 0n : Nat}) -> {O.slept(nap) == 0n : Nat}:
  %Equal.sym(Nat, nap, 0n, z) : {O.slept(_) == 0n : Nat}
  {==}

def le_eve(+a: Nat, +w: Nat, +nap: Nat, +z: {nap == 0n : Nat}, le: T.Le(a, Nat.add(w, O.slept(nap)))) -> T.Le(a, Nat.add(w, 0n)):
  %slept_none(nap, z) : T.Le(a, Nat.add(w, _))
  le

def dock_eve(''')
    # ---- what the tick after the feed needs ----
    MODE, REST = 'Bk.mode(a0, a1, a2)', f'Bk.rest({AW})'
    MOKN = J(f'+k{i}: Mok(t, 1n, h{i}, p{i}, Mill{{a{i}, p{i}, t{i}}}, Run{{w{i}, j{i}, 0n, q{i}}})' for i in I)
    FLD = MS + MID + BO + [(f'{n}{i}', 'Nat') for i in I for n in 'wjq'] + [(n, 'Nat') for n in ('d', 'e', 'v', 'qs', 'qc')]
    DAY0 = '$Prs, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, ' + HP
    day0 = '$prs, tk, ra, rb, k, hh, base, was, z, ' + HS
    FSUM = lambda d='d': f'ra, sp, k, hh, {MODE}, {REST}, {d}, v, e, n5, n8'
    SUMF = f'+su: Sum(was, 0n, {MADE}, {C8}, {C5}, ks)'
    FACTS = f'{ENV}, +beat: Co.Beat(B.fire_of(tk), z), {MOKN}, +ss: Sand(rb, z, ks, w0, w1, qs, 1n, 1n, O.awake(n8), {C8}), +dk: Dock5({C5}, s2, qc, w2, 1n, O.awake(n5)), +timed: Ti.Near(t, v, Ti.timer_of(lf)), +cold: Bk.Cold(B.warm_of(tk), k, d), +dn: S.Done(k, base, sum3({HS}), d), {SUMF}'
    facts = f'{env}, beat, k0, k1, k2, ss, dk, timed, cold, dn, su'
    ONE = '1n, 1n, 1n, 1n'
    X1, Z1 = st(sold='0n'), gh(ys='0n', us=f'{ONE}, O.awake(n5), u7, O.awake(n8)')
    FULL = f'Fd.full_of({MIS("ks")}, x, low, nap, todo)'
    RUN = f'G.run(48n, $Parts, tk, {FULL})'
    EVN = lambda r: f'Dusk({day0}, {PN}, now, {r})'
    POOL = lambda g, m, f='1n': f'Po.Pool(k, {g}, {m}, {MODE}, {REST}, d, e, v, 3n, {f}, 1n)'
    CAPB = f'M.Both(Fd.Wet(Li.count(x), lv2), {POOL("kept(Nat.is_le(5n, lv2), hh)", "Nat.add(Li.count(x), lv2)")})'
    G3 = f'$prs, tk, ra, rb, k, kept(Nat.is_le(5n, lv2), hh), lv2, base, was, z, {HS}, {PN}'
    B7P = par(B7) + ', +todo: +List<Nat>, +u7: Nat'
    b7p = arg(B7) + ', todo, u7'
    KNOWN = 'Fr.Known(ra, sp, x, low, nap, e)'
    ORDN = f'Or.Ord(48n, Nil{{}}, todo, {ONE}, O.awake(n5), u7, O.awake(n8), {NAPS})'
    F1 = 'Nat.add(u7, O.slept(nap))'
    scrap = f'(known, (timed, (dry_day({F1}, Li.count(x), lv2, one, wet), (cold, ((%Equal.sym(Nat, {F1}, 1n, one) : {POOL("kept(Nat.is_le(5n, lv2), hh)", "Nat.add(Li.count(x), lv2)", "_")}; pool), dn)))))'
    out += f'''def dry_day(f: Nat, n: Nat, +l: Nat, +one: {{f == 1n : Nat}}, wet: Fd.Wet(n, l)) -> Dry(f, n, l):
  match f n:
    case 0n n:
      Unit{{}}
    case 1n+c 0n:
      wet
    case 1n+c 1n+m:
      Unit{{}}

def turns({DAY0}, {par(FLD)}, +now: Nat, {FACTS}, +lv2: Nat, {B7P}, +ord: {ORDN}, +one: {{{F1} == 1n : Nat}}, +known: {KNOWN}, cb2: {CAPB}) -> {EVN(f"G.close(G.Pour{{[lv2], {RUN}}}, now, False{{}})")}:
  (+wet, +pool) = cb2
  few => after_turns({day0}, {PN}, lv2, now, {RUN},
    Lo.loop(48n, todo, {X1}, {Z1}, {G3}, Nil{{}}, {env}, beat, low_is({RUN}, k, hh, lv2, now, few),
      {nest(["ord", "k0", "k1", "k2", "ss", "dk", scrap, "su"])}))

def caps({DAY0}, {par(FLD)}, +now: Nat, {FACTS}, +lv: Nat, {B7P}, fed: Fd.Feeding({FSUM()}, lv, x, low, nap, todo, u7), wet: Fd.Wet(Li.count(x), lv), fit: Capped(lv)) -> {EVN(f"G.close(G.Pour{{[Nat.min(lv, 5n)], {RUN}}}, now, False{{}})")}:
  (+ord, (+one, (+known, pool))) = fed
  (+lv2, both) = fit
  (its, or) = both
  %Equal.sym(Nat, Nat.min(lv, 5n), lv2, its) : {EVN(f"G.close(G.Pour{{[_], {RUN}}}, now, False{{}})")}
  turns({day0}, {arg(FLD)}, now, {facts}, lv2, {b7p}, ord, one, known, cap_pool(k, hh, {MODE}, {REST}, d, e, v, Li.count(x), lv, lv2, Bk.brims({AW}), wet, pool, or))

def after_feed({DAY0}, {par(FLD)}, +now: Nat, {FACTS}, +w00: G.Work, +f: G.Fill, fed: Fd.Fed({MIS("ks")}, {FSUM()}, f)) -> {EVN("G.close(G.ran($Parts, tk, G.absorb(G.capped(1n, f), G.Pour{Nil{}, w00})), now, False{})")}:
  (+lv, y1) = fed
  (+ct, y2) = y1
  (+x, y3) = y2
  (+low, y4) = y3
  (+nap, y5) = y4
  (+todo, y6) = y5
  (+u7, y8) = y6
  (eqn, (feeding, wet)) = y8
  %Equal.sym(G.Fill, f, G.Fill{{lv, ct, {FULL}}}, eqn) : {EVN("G.close(G.ran($Parts, tk, G.absorb(G.capped(1n, _), G.Pour{Nil{}, w00})), now, False{})")}
  caps({day0}, {arg(FLD)}, now, {facts}, lv, {b7p}, feeding, wet, cap_at(lv))
'''
    # ---- the law of a tick ----
    NOW = 'B.tick_of(B.later(clock), warm)'
    OLD = f'+b: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, $Prs, +tk0: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, {HP}, {OP}, +hh: Nat, +xx: Nat'
    old = f'b, clock, warm, gauge, $prs, tk0, ra, rb, k, g, l, base, was, z, {HS}, {OS}, hh, xx'
    NCON = f'$prs, tk0, ra, rb, k, g, l, base, was, z, {HS}, {OS}'
    PLANT = 'G.Plant{$Parts, [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], gauge}'
    HYP = f'{ENV}, +beat: Co.Beat(B.fire_of({NOW}), Pa.ahead(z)), +z4_: T.Le(z, 4n), +hx: @le{{xx <= 3k}}, +g40: @le{{g <= 40k}}, +owe: T.Le(Nat.add(g, xx), Nat.add(hh, Nat.mul(40n, Nat.mul(M.ones(b), k))))'
    hyp = f'{env}, beat, z4_, hx, g40, owe'
    ALL = MS + MID + B7 + BO + [('sold', 'Nat')] + RS + GH + US
    NEWE = lambda r: f'Dusk($prs, {NOW}, ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), {NEWH}, {PN}, B.later(clock), {r})'
    START = lambda c: f'G.State{{{c}, {RV}, [l], clock, warm, False{{}}}}'
    SFULL = f'Fd.full_of({MIS(D8)}, x, low, nap, {RV})'
    nf = arg(FLD).replace('ks,', D8 + ',').replace('d, e, v, qs, qc', f'Nat.add(d, xx), e, v, {Q8}, qc')
    assert D8 in nf and 'xx' in nf
    MOKO = J(f'k{i}: Mok(t, u{i}, h{i}, o{i}, Mill{{a{i}, p{i}, t{i}}}, Run{{w{i}, j{i}, y{i}, q{i}}})' for i in I)
    SCR = f'Scrap(ra, sp, t, B.warm_of(tk0), k, g, l, base, {AW}, sum3(u0, u1, u2), sum3({NEWH}), d, e, v, u4, u7, {C7}, lf)'
    ZS = lambda: nest_both([f'{{0n == {n} : Nat}}' for n, _ in US])

    def nest_both(xs):
        return xs[0] if len(xs) == 1 else f'M.Both({xs[0]}, {nest_both(xs[1:])})'
    LV0 = 'Nat.add(M.ones(b), l)'
    out += f'''
# A pulverizer in the morning: its tick of work is still to come.
def day_mok(+t: M.Timing, +u: Nat, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +v: Nat, +y: Nat, +q: Nat, m: Mok(t, u, h, o, Mill{{a, p, turn}}, Run{{w, v, y, q}})) -> Mok(t, 1n, Nat.add(y, h), p, Mill{{a, p, turn}}, Run{{w, v, 0n, q}}):
  (wound, (tal, (yet, lim))) = m
  (wound, (tal, (({{==}}, {{==}}), lim)))

def day_sum(+ks: Pa.Kept, +q: Nat, +was: Nat, +sold: Nat, +made: Nat, +bs: Band, +bc: Band, h: Sum(was, sold, made, bs, bc, ks)) -> Sum(Nat.add(sold, was), 0n, made, bs, bc, Pa.day(ks, q)):
  %Equal.sym(Nat, pair_keeps(Pa.day(ks, q)), pair_keeps(ks), day_keeps(ks, q)) : T.Le(made, Nat.add(Nat.add(0n, Nat.add(sold, was)), Nat.add(Nat.add(count_of(bs), count_of(bc)), _)))
  h

def ride_in(+ra: +List<Ta.Page>, +sp: U32, +x: Li.Pos, +low: U32, +nap: Nat, +e: Nat, h: {KNOWN}) -> Ro.Riding(ra, x, low, nap, 15n):
  (r, f) = h
  r

#= Zs = {ZS()}
def ticked({OLD}, {par(ALL)}, +f: Nat, +done: +List<Nat>, {HYP}, +cool: Cool(warm, d), +ord: Or.Ord(f, done, Nil{{}}, {arg(US)}, {NAPS}), {MOKO},
  ss: Sand(rb, z, ks, w0, w1, qs, u0, u1, u8, {C8}), dk: Dock5({C5}, s2, qc, w2, u2, u5), sc: {SCR}, su: Sum(was, sold, {MADE}, {C8}, {C5}, ks), zs: $Zs) -> {NEWE(f"G.tick({PLANT}, {START(CELLS('ks'))})")}:
  (+known, (+timed, (+dry, (cold, (pool, dn))))) = sc
  (+z0, (+z1, (+z2, (+z4, (+z5, (+z7, z8_)))))) = zs
  +z8 = {{z8_ : {{0n == u8 : Nat}}}}
  %day_cells({MILLS}, ks, fs, lf, {C5}, {C7}, {C8}, nb, {Q8}) : {NEWE(f"G.tick({PLANT}, {START('_')})")}
  after_feed($prs, {NOW}, ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), {NEWH}, {nf}, B.later(clock), {env}, beat,
    {J(f"day_mok(t, u{i}, h{i}, o{i}, a{i}, p{i}, t{i}, w{i}, j{i}, y{i}, q{i}, k{i})" for i in I)},
    day_sand(rb, cb, z, z4_, ks, w0, w1, qs, u0, u1, u8, b8, l8, n8, z0, z1, z8, ss), day_dock(b5, l5, n5, s2, qc, w2, u2, u5, z2, z5, dk), timed, day_cold(warm, k, d, xx, hx, cool),
    S.done_day(k, base, sum3({NEWH}), d, xx, dn), day_sum(ks, {Q8}, was, sold, {MADE}, {C8}, {C5}, su), {SFULL},
    G.fill.go(6n, $Parts, {NOW}, Some{{7n}}, Game.South{{}}, 9n, 1n, 1n, G.Fill{{{LV0}, 0n, {SFULL}}}),
    Fd.feeds(t, s2, c0, c1, c2, {NOW}, {MIS(D8)}, {FSUM('Nat.add(d, xx)')}, {LV0}, x, low, nap, {RV}, O.awake(nap), fast, ok,
      (On.morning(f, done, {arg(US)}, {NAPS}, ord), (Or.both_one(Nat.is_eq(nap, 60n)), (known,
        day_pool(k, g, l, {MODE}, {REST}, d, e, v, ra, x, low, nap, M.ones(b), hh, xx, hx, g40, owe, sum3(u0, u1, u2), u4, u7, none_three(u0, u1, u2, z0, z1, z2), z4, z7, ride_in(ra, sp, x, low, nap, e, known), dry, pool))))))

def d_of(zz: Gh) -> Nat:
  match zz:
    case $Zp:
      d

# The evening of the next tick after a state s.
def Next(s: St, zz: Gh, {OLD}, +r: G.After) -> Type:
  match s zz:
    case {PS} {PZ}:
      {NEWE("r")}

# g: what is owed before the tick, hh: after it, unless the inlet is full then. xx: what the tick asks for.
# What was known in the evening of a tick is known in the evening of the next.
def tick_ok(zz: Gh, s: St, {OLD}, +f: Nat, +done: +List<Nat>, {HYP}, cool: Cool(warm, d_of(zz)), good: Good({NCON}, f, s, zz, Nil{{}}, done)) -> Next(s, zz, {old}, G.tick({PLANT}, state_of(s, done, l, clock, warm))):
  match zz s:
    case {PZ} {PS}:
      (+ord, (k0, (k1, (k2, (ss, (dk, (sc, su))))))) = good
      ticked({old}, {arg(ALL)}, f, done, {hyp}, cool, ord, k0, k1, k2, ss, dk, sc, su, On.all_done(f, done, {arg(US)}, {NAPS}, ord))
'''
    open(HERE + 'triTick.src', 'w').write(out)
