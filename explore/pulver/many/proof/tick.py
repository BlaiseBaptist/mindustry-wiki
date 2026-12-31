"""Writes ManyTick.src: from the evening of a tick to the next. python3 tick.py"""
import os
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
I = range(4)
J = ', '.join


def nest(xs):
    return ''.join(f'({x}, ' for x in xs[:-1]) + xs[-1] + ')' * (len(xs) - 1)


# all fields of a state and what is known of it, by name and type
MS = [(f'{n}{i}', ty) for i in I for n, ty in (('a', 'Nat'), ('p', 'U32'), ('t', 'Nat'))]
MID = [('ks', 'Pa.Kept'), ('kn', 'Pa.Kept'), ('fs', 'B.Sides'), ('fg', 'B.Sides'), ('fi', 'B.Sides')]
B8 = [('x', 'Li.Pos'), ('low', 'U32'), ('nap', 'Nat')]
BO = [('b9', 'Li.Pos'), ('l9', 'U32'), ('n9', 'Nat'), ('b10', 'Li.Pos'), ('l10', 'U32'), ('n10', 'Nat'), ('nb', 'Nat')]
RS = [(f'{n}{i}', 'Nat') for i in I for n in 'wvyq']
GH = [(n, 'Nat') for n in ('d', 'e', 'qs', 'qn')]
US = [(n, 'Nat') for n in ('u0', 'u1', 'u2', 'u3', 'u8', 'u9', 'u10')]
par = lambda fs: J(f'+{n}: {t}' for n, t in fs)
arg = lambda fs: J(n for n, _ in fs)


def st(ks='ks', kn='kn', bi='Band{x, low, nap}', sold='sold', p=''):
    m = J(f'Mill{{{p}a{i}, {p}p{i}, {p}t{i}}}' for i in I)
    return f'St{{{m}, {p}{ks}, {p}{kn}, {p}fs, {p}fg, {p}fi, {bi}, Band{{{p}b9, {p}l9, {p}n9}}, Band{{{p}b10, {p}l10, {p}n10}}, {p}nb, {p}{sold}}}'


def gh(ys=None, d='d', e='e', qs='qs', qn='qn', us=arg(US), p=''):
    r = J(f'Run{{{p}w{i}, {p}v{i}, {(p + "y" + str(i)) if ys is None else ys}, {p}q{i}}}' for i in I)
    return f'Gh{{{r}, {p}{d}, {p}{e}, {p}{qs}, {p}{qn}, {us}}}'


MILLS = J(f'Mill{{a{i}, p{i}, t{i}}}' for i in I)
OUT = 'Band{b9, l9, n9}, Band{b10, l10, n10}'
CELLS = lambda k1, k2, bi: f'cells({MILLS}, {k1}, {k2}, fs, fg, fi, {bi}, {OUT}, nb)'
BI = 'Band{x, low, nap}'
A = 'sum4(a0, a1, a2, a3)'
W = 'sum4(w0, w1, w2, w3)'
Y = 'sum4(' + J(f'Nat.add(y{i}, h{i})' for i in I) + ')'
MADE = 'sum4(q0, q1, q2, q3)'
ONE = '1n, 1n, 1n, 1n'
RV = 'List.reverse.go(&2, Nat, done, Nil{})'
CON = lambda tk, g, l, base, was, z, h, o: f'$prs, {tk}, ra, rb, k, {g}, {l}, {base}, {was}, {z}, {h}, {o}'
NEWH = J(f'Nat.add(y{i}, h{i})' for i in I)
NEWO = 'p0, p1, p2, p3'
c9, c10, c8 = 'Nat.is_eq(n9, 60n)', 'Nat.is_eq(n10, 60n)', 'Nat.is_eq(nap, 60n)'
Q9, Q10, E8 = f'eve({c9}, qs)', f'eve({c10}, qn)', f'eve({c8}, e)'
D9, D10 = f'Pa.day(ks, {Q9})', f'Pa.day(kn, {Q10})'
ENV = '+fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb)'
MIS = lambda k1, k2: f'{MILLS}, {k1}, {k2}, fs, fg, fi, {OUT}, nb'
UZ = J(f'+z{n[1:]}: {{0n == {n} : Nat}}' for n, _ in US)
uz = J(f'z{n[1:]}' for n, _ in US)
SUMSH = 'ra, k, hh, ' + f'{A}, {W}, Nat.add(d, xx), Nat.add(base, xx), {Y}, n9, n10'
EVE = lambda tk, base, was, z, h, o, now, r: f'Evening($prs, {tk}, ra, rb, k, hh, {base}, {was}, {z}, {h}, {o}, {now}, {r})'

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
import ./PulvManyBooks.bend as Bo
import ./PulvManyCook.bend as Co
import ./PulvManyFeed.bend as Fd
import ./PulvManyFour.bend as F
import ./PulvManyLoop.bend as Lo
import ./PulvManyMill.bend as Mi
import ./PulvManyOrder.bend as On
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManySand.bend as Sa
import ./PulvManyState.bend as Fs
import ./PulvManySums.bend as S
import ./PulvManyTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T
#include state.inc
#use Fs: a_of w_of y_of made_of nap_of count_of flag sum4 Mok Ride Sand Scrap pair_keeps Sum Good whole Fine
#use Bo: Books Wet Dry Cold

# A whole tick of the 4x2 of PulvManyFour. Written by explore/pulver/many/proof/tick.py and pre.py.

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

def awake_no(nap: Nat, +zero: {nap == 0n : Nat}, +now: {Nat.is_eq(nap, 60n) == True{} : Bool}) -> Empty:
  match nap:
    case 0n:
      M.clash(now)
    case 1n++n:
      A.succ_zero(n, zero)

def asleep_known(b: Li.Pos, +rs: +List<Ta.Page>, +clear: Ro.Clear(rs), +low: U32, +nap: Nat, +e: Nat, +now: {Nat.is_eq(nap, 60n) == True{} : Bool}, n: M.Both(Ro.Napped(b, nap), Ro.Drowsy(nap, low))) -> Ta.K(rs, b, low, e):
  match b:
    case Li.P0{}:
      (+ok, +z) = clear
      (n1, n2) = n
      %Equal.sym(U32, low, M.one(), asleep_low(nap, low, now, n2)) : Ta.K(rs, Li.P0{}, _, e)
      Ro.empty_known(rs, ok, z, e)
    case Li.P1{p}:
      (n1, n2) = n
      Empty.absurd(Ta.K(rs, Li.P1{p}, low, e), awake_no(nap, n1, now))
    case Li.P2{p, q}:
      (n1, n2) = n
      Empty.absurd(Ta.K(rs, Li.P2{p, q}, low, e), awake_no(nap, n1, now))
    case Li.P3{p, q, r}:
      (n1, n2) = n
      Empty.absurd(Ta.K(rs, Li.P3{p, q, r}, low, e), awake_no(nap, n1, now))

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

def day_sand(+rb: +List<Ta.Page>, +cb: Ro.Clear(rb), +z: Nat, +z4: T.Le(z, 4n), +ks: Pa.Kept, +w: Nat, +x: Nat, +q: Nat, +u0: Nat, +u1: Nat, +u9: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e0: {0n == u0 : Nat}, +e1: {0n == u1 : Nat}, +e9: {0n == u9 : Nat}, h: Sand(rb, z, ks, w, x, q, u0, u1, u9, Band{b, low, n})) ->
    M.Both(Pa.Duo(Pa.day(ks, eve(Nat.is_eq(n, 60n), q)), w, x, eve(Nat.is_eq(n, 60n), q), 1n, 1n, 1n, Pa.ahead(z)), Ro.Riding(rb, b, low, n, eve(Nat.is_eq(n, 60n), q))):
  (duo, +ride) = h
  (Pa.pair_day(ks, w, x, eve(Nat.is_eq(n, 60n), q), z, z4, eve_duo(Nat.is_eq(n, 60n), ks, w, x, q, z,
    (%Equal.sym(Nat, 0n, u0, e0) : Pa.Duo(ks, w, x, q, _, 0n, M.ones(Nat.is_eq(n, 60n)), z)
      (%Equal.sym(Nat, 0n, u1, e1) : Pa.Duo(ks, w, x, q, u0, _, M.ones(Nat.is_eq(n, 60n)), z)
        (%slept_flag(u9, n, e9) : Pa.Duo(ks, w, x, q, u0, u1, _, z); duo))))), eve_ride(Nat.is_eq(n, 60n), rb, cb, b, low, n, q, {==}, ride))

#= Bks = +k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +base: Nat, +got: Nat
#= bks = k, g, l, a, w, d, n, e, base, got
def eve_books(c: Bool, $Bks, +g4: @le{g <= 40k}, +dry: Dry(M.ones(c), e, l), +h: Books(k, g, l, a, w, d, n, e, 0n, M.ones(c), base, got)) -> Books(k, g, l, a, w, d, n, eve(c, e), 0n, 0n, base, got):
  match c:
    case True{}:
      Bo.rolled(e, k, g, l, a, w, d, n, 0n, base, got, g4, dry, h)
    case False{}:
      h

def day_books($Bks, +b: Nat, +hh: Nat, +x: Nat, +hx: @le{x <= 4k}, +owe: S.Owing(k, x, g, hh, b), h: Books(k, g, l, a, w, d, n, e, 0n, 0n, base, got)) -> Books(k, hh, Nat.add(b, l), a, w, Nat.add(d, x), n, e, 4n, 1n, Nat.add(base, x), got):
  (s, dn) = h
  (S.many_day(k, 4n, g, l, a, w, d, n, e, b, hh, x, hx, owe, s), S.done_day(k, base, got, d, x, dn))

def eve_low(c: Bool, +e: Nat, +e15: @le{e <= 15}) -> T.Le(eve(c, e), 15n):
  match c:
    case True{}:
      A.le_trans(A.pred(e), e, 15n, pred_low(e), e15)
    case False{}:
      e15

def pred_low(e: Nat) -> T.Le(A.pred(e), e):
  match e:
    case 0n:
      {==}
    case 1n+c:
      A.le_succ(c)

def none_four(+u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +e0: {0n == u0 : Nat}, +e1: {0n == u1 : Nat}, +e2: {0n == u2 : Nat}, +e3: {0n == u3 : Nat}) -> {sum4(u0, u1, u2, u3) == 0n : Nat}:
  %e0 : {sum4(_, u1, u2, u3) == 0n : Nat}
  %e1 : {sum4(0n, _, u2, u3) == 0n : Nat}
  %e2 : {sum4(0n, 0n, _, u3) == 0n : Nat}
  %e3 : {sum4(0n, 0n, 0n, _) == 0n : Nat}
  {==}

# In the first tick there is no power, but nothing was asked for before it.
def Cool(warm: Bool, +d: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      {d == 0n : Nat}

def day_cold(warm: Bool, +k: Nat, +d: Nat, +x: Nat, +hx: @le{x <= 4k}, h: Cool(warm, d)) -> Cold(warm, k, Nat.add(d, x)):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      %Equal.sym(Nat, d, 0n, h) : T.Le(Nat.add(_, x), Nat.mul(4n, k))
      hx

#= Sc = +tk: B.Tick, +ra: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a: Nat, +w: Nat, +u: Nat, +got: Nat, +d: Nat, +e: Nat, +u8: Nat
def day_scrap($Sc, +x: Li.Pos, +low: U32, +nap: Nat, +ca: Ro.Clear(ra), +b: Nat, +hh: Nat, +xx: Nat, +hx: @le{xx <= 4k}, +owe: S.Owing(k, xx, g, hh, b), +zu: {u == 0n : Nat}, +z8: {0n == u8 : Nat}, h: Scrap(tk, ra, k, g, l, base, a, w, u, got, d, e, u8, Band{x, low, nap})) ->
    M.Both(Ro.Riding(ra, x, low, nap, eve(Nat.is_eq(nap, 60n), e)), M.Both(T.Le(eve(Nat.is_eq(nap, 60n), e), 15n), Books(k, hh, Nat.add(b, l), a, w, Nat.add(d, xx), Li.count(x), eve(Nat.is_eq(nap, 60n), e), 4n, 1n, Nat.add(base, xx), got))):
  (+ride, ((+g4, (l5, (n3, e15))), (dry, (cold, books)))) = h
  (eve_ride(Nat.is_eq(nap, 60n), ra, ca, x, low, nap, e, {==}, ride), (eve_low(Nat.is_eq(nap, 60n), e, e15),
    day_books(k, g, l, a, w, d, Li.count(x), eve(Nat.is_eq(nap, 60n), e), base, got, b, hh, xx, hx, owe, eve_books(Nat.is_eq(nap, 60n), k, g, l, a, w, d, Li.count(x), e, base, got, g4, (%slept_flag(u8, nap, z8) : Dry(_, e, l); dry),
      (%zu : Books(k, g, l, a, w, d, Li.count(x), e, _, M.ones(Nat.is_eq(nap, 60n)), base, got); (%slept_flag(u8, nap, z8) : Books(k, g, l, a, w, d, Li.count(x), e, u, _, base, got); books))))))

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

def day_cells($Cel, +q: Nat, +r: Nat) -> {cells(m0, m1, m2, m3, Pa.day(ks, q), Pa.day(kn, r), fs, fg, fi, bi, bs, bn, nb) == cells($cel) : +List<G.Cell>}:
  %Equal.sym(G.Cell, mill(Pa.day(ks, q), m0), mill(ks, m0), Mi.mill_same(m0, ks, Pa.day(ks, q), day_mine(ks, q))) : {[_, mill(Pa.flip(Pa.day(ks, q)), m1), mill(Pa.day(kn, r), m2), mill(Pa.flip(Pa.day(kn, r)), m3), flips(fs), G.Still{}, flips(fg), flips(fi), band(1n, bi), band(0n, bs), band(0n, bn), still(nb), G.Still{}, G.Still{}] == cells($cel) : +List<G.Cell>}
  %Equal.sym(G.Cell, mill(Pa.flip(Pa.day(ks, q)), m1), mill(Pa.flip(ks), m1), Mi.mill_same(m1, Pa.flip(ks), Pa.flip(Pa.day(ks, q)), day_other(ks, q))) : {[mill(ks, m0), _, mill(Pa.day(kn, r), m2), mill(Pa.flip(Pa.day(kn, r)), m3), flips(fs), G.Still{}, flips(fg), flips(fi), band(1n, bi), band(0n, bs), band(0n, bn), still(nb), G.Still{}, G.Still{}] == cells($cel) : +List<G.Cell>}
  %Equal.sym(G.Cell, mill(Pa.day(kn, r), m2), mill(kn, m2), Mi.mill_same(m2, kn, Pa.day(kn, r), day_mine(kn, r))) : {[mill(ks, m0), mill(Pa.flip(ks), m1), _, mill(Pa.flip(Pa.day(kn, r)), m3), flips(fs), G.Still{}, flips(fg), flips(fi), band(1n, bi), band(0n, bs), band(0n, bn), still(nb), G.Still{}, G.Still{}] == cells($cel) : +List<G.Cell>}
  %Equal.sym(G.Cell, mill(Pa.flip(Pa.day(kn, r)), m3), mill(Pa.flip(kn), m3), Mi.mill_same(m3, Pa.flip(kn), Pa.flip(Pa.day(kn, r)), day_other(kn, r))) : {[mill(ks, m0), mill(Pa.flip(ks), m1), mill(kn, m2), _, flips(fs), G.Still{}, flips(fg), flips(fi), band(1n, bi), band(0n, bs), band(0n, bn), still(nb), G.Still{}, G.Still{}] == cells($cel) : +List<G.Cell>}
  {==}

# ---- At most five wait ----

def Capped(+lv: Nat) -> Type:
  &lv2:Nat -> {Nat.min(lv, 5n) == lv2 : Nat} & (({lv == lv2 : Nat} & M.Both({Nat.is_le(5n, lv2) == False{} : Bool}, T.Le(lv2, 5n))) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat}))

def cap_five(q: Nat) -> {Nat.min(5n+q, 5n) == 5n : Nat}:
  match q:
    case 0n:
      {==}
    case 1n+x:
      {==}

def cap_at(lv: Nat) -> Capped(lv):
  match lv:
''' + ''.join(f'''    case {n}n:
      ({n}n, ({{==}}, Inl{{({{==}}, ({{==}}, {{==}}))}}))
''' for n in range(5)) + '''    case 5n++q:
      (5n, (cap_five(q), Inr{(q, ({==}, {==}))}))

# What the supply still owes: nothing to a full inlet.
def kept(full: Bool, +h: Nat) -> Nat:
  match full:
    case True{}:
      0n
    case False{}:
      h

def full_books(e: Nat, +k: Nat, +g: Nat, +q: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +base: Nat, +got: Nat, wet: Wet(e, 5n+q), h: Books(k, g, 5n+q, a, w, d, n, e, 4n, 1n, base, got)) -> M.Both(Wet(e, 5n), Books(k, 0n, 5n, a, w, d, n, e, 4n, 1n, base, got)):
  match e:
    case 0n:
      Empty.absurd(M.Both(Wet(0n, 5n), Books(k, 0n, 5n, a, w, d, n, 0n, 4n, 1n, base, got)), A.succ_zero(4n+q, wet))
    case 1n+c:
      (s, dn) = h
      (Unit{}, (S.many_full(k, 4n, g, 5n+q, a, w, d, n, c, 4n, s), dn))

#= Cap2 = kept(Nat.is_le(5n, lv2), g)
def cap_books(+k: Nat, +g: Nat, +lv: Nat, +lv2: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +base: Nat, +got: Nat, wet: Wet(e, lv), h: Books(k, g, lv, a, w, d, n, e, 4n, 1n, base, got),
  or: ({lv == lv2 : Nat} & M.Both({Nat.is_le(5n, lv2) == False{} : Bool}, T.Le(lv2, 5n))) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat})) -> M.Both(T.Le(lv2, 5n), M.Both(Wet(e, lv2), Books(k, $Cap2, lv2, a, w, d, n, e, 4n, 1n, base, got))):
  match or:
    case Inl{both}:
      (+same, (no, l5)) = both
      %Equal.sym(Bool, Nat.is_le(5n, lv2), False{}, no) : M.Both(T.Le(lv2, 5n), M.Both(Wet(e, lv2), Books(k, kept(_, g), lv2, a, w, d, n, e, 4n, 1n, base, got)))
      (l5, ((%same : Wet(e, _); wet), (%same : Books(k, g, _, a, w, d, n, e, 4n, 1n, base, got); h)))
    case Inr{more}:
      (+q, both) = more
      (+big, five) = both
      %Equal.sym(Nat, lv2, 5n, five) : M.Both(T.Le(_, 5n), M.Both(Wet(e, _), Books(k, kept(Nat.is_le(5n, _), g), _, a, w, d, n, e, 4n, 1n, base, got)))
      ({==}, full_books(e, k, g, q, a, w, d, n, base, got, (%big : Wet(e, _); wet), (%big : Books(k, g, _, a, w, d, n, e, 4n, 1n, base, got); h)))

def three_most(b: Li.Pos) -> T.Le(Li.count(b), 3n):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

# ---- From the evening to the next evening ----

def state_of(xx: St, +done: +List<Nat>, +lv: Nat, +now: Nat, +warm: Bool) -> G.State:
  match xx:
    case $Xp:
      G.State{cells($cel), List.reverse.go(&2, Nat, done, Nil{}), [lv], now, warm, False{}}

def sold_of(xx: St) -> Nat:
  match xx:
    case $Xp:
      sold

#= Day = $Prs, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32
#= day = $prs, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3
#= G2 = $prs, tk, ra, rb, k, kept(Nat.is_le(5n, lv), hh), lv, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3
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
i = out.index('def pred_low('); j = out.index('# In the first tick there is no power, but')
k = out.index('def none_four(')
p = out[i:k]; out = out[:i] + out[k:]
out = out.replace('def eve_low(', p + 'def eve_low(')

# ---- the morning's facts, for what the tick after the feed needs ----
MOKN = J(f'+k{i}: Mok(t, 1n, h{i}, p{i}, Mill{{a{i}, p{i}, t{i}}}, Run{{w{i}, v{i}, 0n, q{i}}})' for i in I)
FLD = MS + MID + BO + [(f'{n}{i}', 'Nat') for i in I for n in 'wvq'] + [(n, 'Nat') for n in ('d', 'qs', 'qn')]
DAY0 = '$Prs, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat'
day0 = '$prs, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3'
SUM1 = f'ra, k, hh, {A}, {W}, d, base, sum4(h0, h1, h2, h3), n9, n10'
FEED = lambda lv: f'Fd.Feeding({SUM1}, {lv}, x, low, nap, todo, u8, e)'
SANDS = f'+ss: Sand(rb, z, ks, w0, w1, qs, 1n, 1n, O.awake(n9), Band{{b9, l9, n9}}), +sn: Sand(rb, z, kn, w2, w3, qn, 1n, 1n, O.awake(n10), Band{{b10, l10, n10}})'
SUMF = f'+su: Sum(was, 0n, {MADE}, {OUT}, ks, kn)'
FACTS = f'{ENV}, +beat: Co.Beat(B.fire_of(tk), z), {MOKN}, {SANDS}, +cold: Cold(B.warm_of(tk), k, d), {SUMF}'
facts = f'fast, slow, ca, cb, beat, {J(f"k{i}" for i in I)}, ss, sn, cold, su'
X1 = st(sold='0n').replace('0n}}', '0n}')
Z1 = gh(ys='0n', us=f'{ONE}, u8, O.awake(n9), O.awake(n10)')
FULL = f'Fd.full_of({MIS("ks", "kn")}, x, low, nap, todo)'
RUN = f'G.run(56n, $Parts, tk, {FULL})'
EVN = lambda r: f'Dusk($prs, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, {NEWO}, now, {r})'
ALLOR = '({lv == lv2 : Nat} & M.Both({Nat.is_le(5n, lv2) == False{} : Bool}, T.Le(lv2, 5n))) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat})'
CAPB = f'M.Both(T.Le(lv2, 5n), M.Both(Wet(e, lv2), Books(k, kept(Nat.is_le(5n, lv2), hh), lv2, {A}, {W}, d, Li.count(x), e, 4n, 1n, base, sum4(h0, h1, h2, h3))))'
G3 = f'$prs, tk, ra, rb, k, kept(Nat.is_le(5n, lv2), hh), lv2, base, was, z, h0, h1, h2, h3, {NEWO}'
B8P = par(B8) + ', +todo: +List<Nat>, +u8: Nat, +e: Nat'
b8p = arg(B8) + ', todo, u8, e'
out += f'''
def dry_day(f: Nat, +e: Nat, +l: Nat, +one: {{f == 1n : Nat}}, wet: Wet(e, l)) -> Dry(f, e, l):
  match f:
    case 0n:
      Unit{{}}
    case 1n+c:
      wet

def turns({DAY0}, {par(FLD)}, +now: Nat, {FACTS}, +lv2: Nat, {B8P}, +ord: Or.Ord(56n, Nil{{}}, todo, {ONE}, u8, O.awake(n9), O.awake(n10), nap, n9, n10), +one: {{Nat.add(u8, O.slept(nap)) == 1n : Nat}}, +ride: Ro.Riding(ra, x, low, nap, e), +e15: @le{{e <= 15}}, cb2: {CAPB}) -> {EVN(f"G.close(G.Pour{{[lv2], {RUN}}}, now, False{{}})")}:
  (+l5, (wet, books)) = cb2
  few => after_turns($prs, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, {NEWO}, lv2, now, {RUN},
    Lo.loop(56n, todo, {X1}, {Z1}, {G3}, Nil{{}}, fast, slow, ca, cb, beat,
      {nest(["ord"] + [f"k{i}" for i in I] + ["ss", "sn", f"(ride, ((low_is({RUN}, k, hh, lv2, now, few), (l5, (three_most(x), e15))), (dry_day(Nat.add(u8, O.slept(nap)), e, lv2, one, wet), (cold, (%Equal.sym(Nat, Nat.add(u8, O.slept(nap)), 1n, one) : Books(k, kept(Nat.is_le(5n, lv2), hh), lv2, {A}, {W}, d, Li.count(x), e, 4n, _, base, sum4(h0, h1, h2, h3)); books)))))", "su"])}))

def caps({DAY0}, {par(FLD)}, +now: Nat, {FACTS}, +lv: Nat, {B8P}, fed: {FEED("lv")}, wet: Wet(e, lv), fit: Capped(lv)) -> {EVN(f"G.close(G.Pour{{[Nat.min(lv, 5n)], {RUN}}}, now, False{{}})")}:
  (+ord, (+one, (+ride, (+e15, books)))) = fed
  (+lv2, both) = fit
  (its, or) = both
  %Equal.sym(Nat, Nat.min(lv, 5n), lv2, its) : {EVN(f"G.close(G.Pour{{[_], {RUN}}}, now, False{{}})")}
  turns({day0}, {arg(FLD)}, now, {facts}, lv2, {b8p}, ord, one, ride, e15, cap_books(k, hh, lv, lv2, {A}, {W}, d, Li.count(x), e, base, sum4(h0, h1, h2, h3), wet, books, or))

#= Dawn = G.Pour{{Nil{{}}, w0}}
def after_feed({DAY0}, {par(FLD)}, +now: Nat, {FACTS}, +w00: G.Work, +f: G.Fill, fed: Fd.Fed({MIS("ks", "kn")}, {SUM1}, f)) -> {EVN("G.close(G.ran($Parts, tk, G.absorb(G.capped(1n, f), G.Pour{Nil{}, w00})), now, False{})")}:
  (+lv, y1) = fed
  (+ct, y2) = y1
  (+x, y3) = y2
  (+low, y4) = y3
  (+nap, y5) = y4
  (+todo, y6) = y5
  (+u8, y7) = y6
  (+e, y8) = y7
  (eqn, (feeding, wet)) = y8
  %Equal.sym(G.Fill, f, G.Fill{{lv, ct, {FULL}}}, eqn) : {EVN("G.close(G.ran($Parts, tk, G.absorb(G.capped(1n, _), G.Pour{Nil{}, w00})), now, False{})")}
  caps({day0}, {arg(FLD)}, now, {facts}, lv, {b8p}, feeding, wet, cap_at(lv))
'''
# ---- the law of a tick ----
NCON = CON('tk0', 'g', 'l', 'base', 'was', 'z', 'h0, h1, h2, h3', 'o0, o1, o2, o3')
NOW = 'B.tick_of(B.later(clock), warm)'
OLD = f'+b: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, $Prs, +tk0: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +hh: Nat, +xx: Nat'
old = 'b, clock, warm, gauge, $prs, tk0, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, hh, xx'
PLANT = 'G.Plant{$Parts, [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], gauge}'
HYP = f'{ENV}, +beat: Co.Beat(B.fire_of({NOW}), Pa.ahead(z)), +z4: T.Le(z, 4n), +hx: @le{{xx <= 4k}}, +owe: S.Owing(k, xx, g, hh, M.ones(b))'
hyp = 'fast, slow, ca, cb, beat, z4, hx, owe'
ALL = MS + MID + B8 + BO + [('sold', 'Nat')] + RS + GH + US
NEWE = lambda r: f'Dusk($prs, {NOW}, ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), {NEWH}, {NEWO}, B.later(clock), {r})'
START = lambda c: f'G.State{{{c}, {RV}, [l], clock, warm, False{{}}}}'
SFULL = lambda k1, k2: f'Fd.full_of({MIS(k1, k2)}, x, low, nap, {RV})'
newfld = FLD
nf = arg(FLD).replace('ks, kn', f'{D9}, {D10}').replace('d, qs, qn', f'Nat.add(d, xx), {Q9}, {Q10}')
assert D9 in nf and Q10 in nf
MOKO = J(f'k{i}: Mok(t, u{i}, h{i}, o{i}, Mill{{a{i}, p{i}, t{i}}}, Run{{w{i}, v{i}, y{i}, q{i}}})' for i in I)
SOLD = f'Sum(Nat.add(sold, was), 0n, {MADE}, {OUT}, '
out += f'''
# A pulverizer in the morning: its tick of work is still to come.
def day_mok(+t: M.Timing, +u: Nat, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +v: Nat, +y: Nat, +q: Nat, m: Mok(t, u, h, o, Mill{{a, p, turn}}, Run{{w, v, y, q}})) -> Mok(t, 1n, Nat.add(y, h), p, Mill{{a, p, turn}}, Run{{w, v, 0n, q}}):
  (wound, (tal, (yet, lim))) = m
  (wound, (tal, (({{==}}, {{==}}), lim)))

def day_flag(+n: Nat, +w: Nat, +x: Nat, +s: Pa.Kept, +q: Nat, +z: Nat, d: Pa.Duo(s, w, x, q, 1n, 1n, 1n, z)) -> Pa.Duo(s, w, x, q, 1n, 1n, Nat.add(O.awake(n), O.slept(n)), z):
  %Equal.sym(Nat, Nat.add(O.awake(n), O.slept(n)), 1n, Or.both_one(Nat.is_eq(n, 60n))) : Pa.Duo(s, w, x, q, 1n, 1n, _, z)
  d

def with_flag(+rb: +List<Ta.Page>, +n: Nat, +w: Nat, +x: Nat, +s: Pa.Kept, +q: Nat, +z: Nat, +b: Li.Pos, +low: U32, h: M.Both(Pa.Duo(s, w, x, q, 1n, 1n, 1n, z), Ro.Riding(rb, b, low, n, q))) -> Sand(rb, z, s, w, x, q, 1n, 1n, O.awake(n), Band{{b, low, n}}):
  (duo, ride) = h
  (day_flag(n, w, x, s, q, z, duo), ride)

def day_sum(+ks: Pa.Kept, +kn: Pa.Kept, +q: Nat, +r: Nat, +was: Nat, +sold: Nat, +made: Nat, +bs: Band, +bn: Band, h: Sum(was, sold, made, bs, bn, ks, kn)) -> Sum(Nat.add(sold, was), 0n, made, bs, bn, Pa.day(ks, q), Pa.day(kn, r)):
  %Equal.sym(Nat, pair_keeps(Pa.day(ks, q)), pair_keeps(ks), day_keeps(ks, q)) : T.Le(made, Nat.add(Nat.add(0n, Nat.add(sold, was)), Nat.add(Nat.add(count_of(bs), count_of(bn)), Nat.add(_, pair_keeps(Pa.day(kn, r))))))
  %Equal.sym(Nat, pair_keeps(Pa.day(kn, r)), pair_keeps(kn), day_keeps(kn, r)) : T.Le(made, Nat.add(Nat.add(0n, Nat.add(sold, was)), Nat.add(Nat.add(count_of(bs), count_of(bn)), Nat.add(pair_keeps(ks), _))))
  h

def feeding(+ra: +List<Ta.Page>, +k: Nat, +g: Nat, +a: Nat, +w: Nat, +d: Nat, +base: Nat, +got: Nat, +n9: Nat, +n10: Nat, +lv: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +e: Nat, ord: Or.Ord(56n, Nil{{}}, todo, {ONE}, O.awake(nap), O.awake(n9), O.awake(n10), nap, n9, n10),
  h: M.Both(Ro.Riding(ra, x, low, nap, e), M.Both(T.Le(e, 15n), Books(k, g, lv, a, w, d, Li.count(x), e, 4n, 1n, base, got)))) -> Fd.Feeding(ra, k, g, a, w, d, base, got, n9, n10, lv, x, low, nap, todo, O.awake(nap), e):
  (ride, (e15, books)) = h
  (ord, (Or.both_one(Nat.is_eq(nap, 60n)), (ride, (e15, books))))

def ticked({OLD}, {par(ALL)}, +f: Nat, +done: +List<Nat>, {HYP}, +cool: Cool(warm, d), +ord: Or.Ord(f, done, Nil{{}}, {arg(US)}, nap, n9, n10), {MOKO},
  ss: Sand(rb, z, ks, w0, w1, qs, u0, u1, u9, Band{{b9, l9, n9}}), sn: Sand(rb, z, kn, w2, w3, qn, u2, u3, u10, Band{{b10, l10, n10}}), sc: Scrap(tk0, ra, k, g, l, base, {A}, {W}, sum4(u0, u1, u2, u3), {Y}, d, e, u8, {BI}), su: Sum(was, sold, {MADE}, {OUT}, ks, kn),
  zs: M.Both({{0n == u0 : Nat}}, M.Both({{0n == u1 : Nat}}, M.Both({{0n == u2 : Nat}}, M.Both({{0n == u3 : Nat}}, M.Both({{0n == u8 : Nat}}, M.Both({{0n == u9 : Nat}}, {{0n == u10 : Nat}}))))))) -> {NEWE(f"G.tick({PLANT}, {START(CELLS('ks', 'kn', BI))})")}:
  (+z0, (+z1, (+z2, (+z3, (+z8, (+z9, z10)))))) = zs
  %day_cells({MILLS}, ks, kn, fs, fg, fi, {BI}, {OUT}, nb, {Q9}, {Q10}) : {NEWE(f"G.tick({PLANT}, {START('_')})")}
  after_feed($prs, {NOW}, ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), {NEWH}, {nf}, B.later(clock), fast, slow, ca, cb, beat,
    {J(f"day_mok(t, u{i}, h{i}, o{i}, a{i}, p{i}, t{i}, w{i}, v{i}, y{i}, q{i}, k{i})" for i in I)},
    with_flag(rb, n9, w0, w1, {D9}, {Q9}, Pa.ahead(z), b9, l9, day_sand(rb, cb, z, z4, ks, w0, w1, qs, u0, u1, u9, b9, l9, n9, z0, z1, z9, ss)),
    with_flag(rb, n10, w2, w3, {D10}, {Q10}, Pa.ahead(z), b10, l10, day_sand(rb, cb, z, z4, kn, w2, w3, qn, u2, u3, u10, b10, l10, n10, z2, z3, z10, sn)),
    day_cold(warm, k, d, xx, hx, cool), day_sum(ks, kn, {Q9}, {Q10}, was, sold, {MADE}, {OUT}, su), {SFULL(D9, D10)},
    G.fill.go(6n, $Parts, {NOW}, Some{{8n}}, Game.South{{}}, 11n, 1n, 1n, G.Fill{{Nat.add(M.ones(b), l), 0n, {SFULL(D9, D10)}}}),
    Fd.feeds($prs, {NOW}, {MIS(D9, D10)}, {SUMSH}, Nat.add(M.ones(b), l), x, low, nap, {RV}, O.awake(nap), {E8}, fast,
      feeding({SUMSH}, Nat.add(M.ones(b), l), x, low, nap, {RV}, {E8}, On.morning(f, done, {arg(US)}, nap, n9, n10, ord),
        day_scrap(tk0, ra, k, g, l, base, {A}, {W}, sum4(u0, u1, u2, u3), {Y}, d, e, u8, x, low, nap, ca, M.ones(b), hh, xx, hx, owe, none_four(u0, u1, u2, u3, z0, z1, z2, z3), z8, sc))))

def d_of(zz: Gh) -> Nat:
  match zz:
    case $Zp:
      d

#: hg = hg
# g: what is owed before the tick, hh: after it, unless the inlet is full then. xx: what the tick asks for.
# What was known in the evening of a tick is known in the evening of the next.
def tick_ok(zz: Gh, s: St, {OLD}, +f: Nat, +done: +List<Nat>, {HYP}, cool: Cool(warm, d_of(zz)), good: Good({NCON}, f, s, zz, Nil{{}}, done)) -> Next(s, zz, {old}, G.tick({PLANT}, state_of(s, done, l, clock, warm))):
  match zz s:
    case {gh(us=J("+" + n for n, _ in US), p="+")} {st(bi="Band{+x, +low, +nap}", p="+")}:
      (+ord, (k0, (k1, (k2, (k3, (ss, (sn, (sc, su)))))))) = good
      ticked({old}, {arg(ALL)}, f, done, {hyp}, cool, ord, k0, k1, k2, k3, ss, sn, sc, su, On.all_done(f, done, {arg(US)}, nap, n9, n10, ord))
'''
NEXT = f'''# The evening of the next tick after a state s.
def Next(s: St, zz: Gh, {OLD}, +r: G.After) -> Type:
  match s zz:
    case {st(bi="Band{+x, +low, +nap}", p="+")} {gh(us=J("+" + n for n, _ in US), p="+")}:
      {NEWE("r")}

'''
out = out.replace('#: hg = hg\n', NEXT)
open(HERE + 'ManyTick.src', 'w').write(out)
