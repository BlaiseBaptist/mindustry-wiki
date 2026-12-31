"""Writes triSync.src, triSold.src and triToil.src: all ticks of PulvTri, after all.py of claude/bend2-pulver2. python3 triall.py"""
from tritick import HERE, I, J, st, gh, US, arg, MILLS
HEAD = '''import Base
import ./Arith.bend as A
import ./AnySupply.bend as Any
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvPool.bend as Po
import ./PulvSums.bend as S
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriFront.bend as Fr
import ./PulvTriOrder.bend as On
import ./PulvTriState.bend as Fs
import ./PulvTriTick.bend as Tk
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T
#include tristate.inc
#use Tk: state_of sold_of kept Next Evening Cool d_of tick_ok

'''
due = [0, 4, 3, 2, 1]
PS = st(p='+')
PZ = gh(us=J('+' + n for n, _ in US), p='+')
XV, ZV = st(), gh()
NOW = 'B.tick_of(B.later(clock), warm)'

sync = HEAD + '''# What is known of the clock and the supply over all ticks of the 7x1 of PulvTri.
# Written by explore/pulver/proof/triall.py and pre.py.

# z: ticks until the pulverizers offer their sand again, every 5 ticks.
def Sync(clock: Nat, +z: Nat) -> Data:
  match clock:
''' + ''.join(f'    case {n}n:\n      {{z == {due[n % 5]}n : Nat}}\n' for n in range(20)) + '''    case 20n+c:
      M.Yes(False{})

def sync_on(clock: Nat, +z: Nat, +warm: Bool, h: Sync(clock, z)) -> M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), M.Both(T.Le(z, 4n), Sync(B.later(clock), Pa.ahead(z)))):
  match clock:
''' + ''.join(f'''    case {n}n:
      %Equal.sym(Nat, z, {due[n % 5]}n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later({n}n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later({n}n), Pa.ahead(_))))
      ({{==}}, ({{==}}, {{==}}))
''' for n in range(20)) + '''    case 20n+c:
      Empty.absurd(M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(20n+c), warm)), Pa.ahead(z)), M.Both(T.Le(z, 4n), Sync(B.later(20n+c), Pa.ahead(z)))), A.false_true(h))

'''
sync += open(HERE + 'trisupply.inc').read()
open(HERE + 'triSync.src', 'w').write(sync)


def runs(kind):
    sold = kind == 'Sold'
    T = 'M.Nominal{}' if sold else 'M.Float{}'
    gauge = '0n' if sold else '15n'
    m, C = (40, 1440) if sold else (1, 1000)
    out = '~G.report' if sold else '~(y9 => GL.work(y9))'
    HS, OS = 'h0, h1, h2', 'o0, o1, o2'
    par3 = lambda n, ty: J(f'+{n}{i}: {ty}' for i in I)
    AFT = (lambda x, z, w, h: f'Nat.add(sold_of({x}), {w})') if sold else (lambda x, z, w, h: f'work_of({z}, {h})')
    QQ = (lambda w, h: w) if sold else (lambda w, h: f'sum3({h})')
    CON = '+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat'
    con = 'sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x'
    PL = lambda r: f'G.Plant{{F.parts({T}, sp, s2, c0, c1, c2), [G.Feed{{Some{{7n}}, Game.South{{}}, 9n, 1n, {r}}}], {gauge}}}'
    P, PB = PL('rt'), PL('R.Rate{M.ones(b), 0n}')
    LIVE = lambda r: f'GL.live_state(G.after({PB}, {r}))'
    OWED = lambda r: f'Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of({LIVE(r)}), 0n)), R.Rate{{n, pd}}, b, gg)'
    GOOD = lambda tk, g, l, base, was, z, h, o: f'Good({T}, sp, s2, c0, c1, c2, {tk}, ra, rb, k, {g}, {l}, {base}, {was}, {z}, {h}, {o}'
    ENV = '+fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +fits: Sy.Fits(k, c, n, pd, x)'
    env = 'fast, ok, slow, same, ca, cb, fits'
    o = HEAD.replace('#include tristate.inc', 'import ./PulvTriSync.bend as Sy\n#include tristate.inc')
    o += ('# The sand sold over all ticks of the 7x1 of PulvTri, under Nominal timing.\n' if sold else '# The ticks of full work over all ticks of the 7x1 of PulvTri, under Float timing.\n')
    o += f'''# Written by explore/pulver/proof/triall.py and pre.py.

# {'What is sold' if sold else 'The work'} keeps up with what is asked for, but for {C} ticks of work.
def Sells(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +q: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(ticks, x)), Nat.add(Nat.mul({m}n, Nat.mul(q, k)), Nat.mul({C}n, k)))

#= Con3 = {CON}
#= con3 = {con}
'''
    if not sold:
        o += f'''
def work_of(zz: Gh, +h0: Nat, +h1: Nat, +h2: Nat) -> Nat:
  match zz:
    case $Zp:
      sum3(Nat.add(y_of(r0), h0), Nat.add(y_of(r1), h1), Nat.add(y_of(r2), h2))
'''
        for i in I:
            o += f'''
def prog{i}(x: St) -> U32:
  match x:
    case {PS}:
      p{i}
'''
        TURNS = lambda s: '[' + J(f'GL.Turn{{Rs.pulverizer(), prog{i}({s})}}' for i in I) + ']'
        o = o.replace('import ./GenLaw.bend as GL\n', 'import ./GenLaw.bend as GL\nimport ./GenRecipes.bend as Rs\n')
    GOT = (lambda s0, r: f'G.report_of({r})') if sold else (lambda s0, r: f'GL.between({s0}, {LIVE(r)}, 15n)')
    S0 = 'state_of(x0, done0, l0, clock0, warm0)'
    OLD = '+x0: St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool'
    oldv = 'x0, done0, l0, clock0, warm0'
    o += f'''
def Settled($Con3, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le({OWED('re')}, pd) && Any.settles(GL.seen(rest, 0n, {P}, {LIVE('re')}), R.Rate{{n, pd}}, {OWED('re')}))

# s0: the state before the tick, re: what comes of it.
def Bound($Con3, +b: Bool, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +s0: G.State, +re: G.After) -> Data:
  Sells(k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add({GOT('s0', 're')}, GL.gained({out}, rest, {P}, {LIVE('re')})), q))

def sums(+got: Nat, +g: Nat, +q: Nat, +aft: Nat, +low: T.Le(aft, Nat.add(got, q))) -> @le{{g + aft <= (got + g) + q}}:
  @lin{{g + aft <= (got + g) + q | aft <= got + q : low}}

#: ta = Nat.mul(ticks, x)
#: xa = Nat.mul(Nat.add(g, aft), k)
#: xb = Nat.mul(Nat.add(Nat.add(got, g), q), k)
def sells_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +got: Nat, +aft: Nat, +q: Nat, +low: T.Le(aft, Nat.add(got, q)), h: Sells(k, x, Nat.add(base, x), ticks, Nat.add(g, aft))) -> Sells(k, x, base, 1n+ticks, Nat.add(Nat.add(got, g), q)):
  @lin{{base + (x + ta) <= {m}xb + {C}k | (base + x) + ta <= {m}xa + {C}k : h | {m}xa <= {m}xb : A.mul_le_mul_l({m}n, Nat.mul(Nat.add(g, aft), k), Nat.mul(Nat.add(Nat.add(got, g), q), k), A.mul_le_mul_r(Nat.add(g, aft), Nat.add(Nat.add(got, g), q), k, sums(got, g, q, aft, low)))}}

'''
    if sold:
        LOW = lambda *a: 'A.le_refl(Nat.add(sold_of(x2), was))'
    else:
        TS4 = J(f'GL.Turn{{Rs.pulverizer(), p{i}}}' for i in I)
        TL = TS4.replace('}, GL', '} <> GL')
        BL = 'band(0n, Band{b5, l5, n5}), G.Still{}, band(1n, Band{x, low, nap}), band(0n, Band{b8, l8, n8}), still(nb), G.Still{}, G.Still{}'
        TREST = lambda n: {1: '[lift(lf), ' + BL + ']', 3: '[' + BL + ']'}[n]
        o += f'''# Only the pulverizers are makers.
def turns_are(s: St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> {{turns_of(state_of(s, done, l, clock, warm)) == {TURNS('s')} : +List<GL.Turn>}}:
  match s:
    case {PS}:
      %no_flips(fs, {TREST(1)}) : {{{TL} <> _ == [{TS4}] : +List<GL.Turn>}}
      %no_lift(lf, {TREST(3)}) : {{{TL} <> _ == [{TS4}] : +List<GL.Turn>}}
      {{==}}

# The gates are no makers.
def no_flips(s: B.Sides, +r: +List<G.Cell>) -> {{GL.turns(r) == GL.turns(F.flips(s) <> r) : +List<GL.Turn>}}:
  match s:
    case B.Sides{{e, n, w, s}}:
      {{==}}

def no_lift(s: Lift, +r: +List<G.Cell>) -> {{GL.turns(r) == GL.turns(F.lift(s) <> r) : +List<GL.Turn>}}:
  match s:
    case Lift{{timer, west, u, v}}:
      {{==}}

def turns_of(s: G.State) -> +List<GL.Turn>:
  match s:
    case G.State{{xs, o1, l1, c1, w1, f1}}:
      GL.turns(xs)

def between_is(s: St, s2: St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool, +done2: +List<Nat>, +l2: Nat, +clock2: Nat, +warm2: Bool) ->
    {{GL.between(state_of(s, done, l, clock, warm), state_of(s2, done2, l2, clock2, warm2), 15n) == GL.worked(turns_of(state_of(s, done, l, clock, warm)), turns_of(state_of(s2, done2, l2, clock2, warm2)), 15n) : Nat}}:
  match s s2:
    case {st(p='+a_')} {st(p='+b_')}:
      {{==}}

#= Step = M.ones(U32.is_eq(p, GL.paced(13421773, 536870912, p0)))
# A tick that counts here is a full step for the law.
def pace_low(y: Nat, +p0: U32, +p: U32, h: Co.Pace(M.Float{{}}, y, p0, p)) -> T.Le(y, $Step):
  match y:
    case 0n:
      A.zero_le($Step)
    case 1n:
      %Equal.sym(U32, p, Co.turned(M.Float{{}}, p0), h) : T.Le(1n, M.ones(U32.is_eq(_, GL.paced(13421773, 536870912, p0))))
      %Equal.sym(Bool, U32.is_eq(Co.turned(M.Float{{}}, p0), Co.turned(M.Float{{}}, p0)), True{{}}, M.u32_same(Co.turned(M.Float{{}}, p0))) : T.Le(1n, M.ones(_))
      {{==}}
    case 2n+x:
      Empty.absurd(T.Le(2n+x, $Step), A.false_true(h))

def pace_of(+t: M.Timing, +u: Nat, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +v: Nat, +y: Nat, +q: Nat, +zu: {{0n == u : Nat}}, m: Mok(t, u, h, o, Mill{{a, p, turn}}, Run{{w, v, y, q}})) -> Co.Pace(t, y, o, p):
  (wound, (tal, (yet, lim))) = m
  (%Equal.sym(Nat, 0n, u, zu) : Fs.Yet(_, t, y, o, p)
    yet)

def add_four({par3('y', 'Nat')}, {par3('h', 'Nat')}, {par3('b', 'Nat')}, {J(f'+l{i}: T.Le(y{i}, b{i})' for i in I)}) -> T.Le(sum3({J(f'Nat.add(y{i}, h{i})' for i in I)}), Nat.add(Nat.add(b0, Nat.add(b1, Nat.add(b2, 0n))), sum3({HS}))):
  @lin{{(y0 + h0) + ((y1 + h1) + (y2 + h2)) <= (b0 + (b1 + (b2 + 0))) + (h0 + (h1 + h2)) | {' | '.join(f'y{i} <= b{i} : l{i}' for i in I)}}}

'''
        LOWT = lambda x2, z2: f'T.Le({AFT(x2, z2, "was", HS)}, Nat.add(GL.between({S0}, state_of({x2}, done, lv, now, True{{}}), 15n), sum3({HS})))'
        gg = lambda x, z: GOOD('tk', 'g', 'lv', 'base', 'was', 'z', HS, J(f'prog{i}(x0)' for i in I)) + f', f, {x}, {z}, Nil{{}}, done)'
        STEP = lambda i: f'M.ones(U32.is_eq(p{i}, GL.paced(13421773, 536870912, prog{i}(x0))))'
        o += f'''def work_low(x2: St, z2: Gh, {CON.split(', +rt')[0]}, +tk: B.Tick, +g: Nat, +base: Nat, +was: Nat, +z: Nat, {par3('h', 'Nat')}, {OLD}, +f: Nat, +done: +List<Nat>, +lv: Nat, +now: Nat, good: {gg('x2', 'z2')}) -> {LOWT('x2', 'z2')}:
  match x2 z2:
    case {PS} {PZ}:
      (+ord, (k0, (k1, (k2, more)))) = good
      %Equal.sym(Nat, GL.between({S0}, state_of({XV}, done, lv, now, True{{}}), 15n), GL.worked(turns_of({S0}), turns_of(state_of({XV}, done, lv, now, True{{}})), 15n), between_is(x0, {XV}, done0, l0, clock0, warm0, done, lv, now, True{{}})) : T.Le({AFT('', ZV, '', HS)}, Nat.add(_, sum3({HS})))
      %Equal.sym(+List<GL.Turn>, turns_of({S0}), {TURNS('x0')}, turns_are({oldv})) : T.Le({AFT('', ZV, '', HS)}, Nat.add(GL.worked(_, turns_of(state_of({XV}, done, lv, now, True{{}})), 15n), sum3({HS})))
      low_all({arg(US)}, {J(f'y{i}' for i in I)}, {HS}, {J(f'a{i}, p{i}, t{i}, w{i}, j{i}, q{i}, prog{i}(x0)' for i in I)}, On.all_done(f, done, {arg(US)}, n5, nap, n8, ord), k0, k1, k2)

def low_all({J(f'+{n}: Nat' for n, _ in US)}, {par3('y', 'Nat')}, {par3('h', 'Nat')}, {J(f'+a{i}: Nat, +p{i}: U32, +t{i}: Nat, +w{i}: Nat, +v{i}: Nat, +q{i}: Nat, +o{i}: U32' for i in I)},
  zs: M.Both({{0n == u0 : Nat}}, M.Both({{0n == u1 : Nat}}, M.Both({{0n == u2 : Nat}}, M.Both({{0n == u4 : Nat}}, M.Both({{0n == u5 : Nat}}, M.Both({{0n == u7 : Nat}}, {{0n == u8 : Nat}})))))),
  {J(f'k{i}: Mok(M.Float{{}}, u{i}, h{i}, o{i}, Mill{{a{i}, p{i}, t{i}}}, Run{{w{i}, v{i}, y{i}, q{i}}})' for i in I)}) ->
    T.Le(sum3({J(f'Nat.add(y{i}, h{i})' for i in I)}), Nat.add(GL.worked([{J(f'GL.Turn{{Rs.pulverizer(), o{i}}}' for i in I)}], [{J(f'GL.Turn{{Rs.pulverizer(), p{i}}}' for i in I)}], 15n), sum3({HS}))):
  (z0, (z1, (z2, more))) = zs
  add_four({J(f'y{i}' for i in I)}, {HS}, {J(STEP(i).replace(f'prog{i}(x0)', f'o{i}') for i in I)}, {J(f'pace_low(y{i}, o{i}, p{i}, pace_of(M.Float{{}}, u{i}, h{i}, o{i}, a{i}, p{i}, t{i}, w{i}, v{i}, y{i}, q{i}, z{i}, k{i}))' for i in I)})

'''
        # used before made
        a = o.index('def low_all('); b = o.index('def work_low(')
        o = o[:b] + o[a:] + o[b:a]
        a = o.index('# Only the pulverizers are makers.'); b = o.index('# The gates are no makers.'); e = o.index('def between_is(')
        o = o[:a] + o[b:e] + o[a:b] + o[e:]
        LOW = lambda g, base: f'work_low(x2, z2, {con.split(", rt")[0]}, tk, {g}, {base}, was, z, {HS}, {oldv}, f, done, lv, now, good)'
    OL = 'Any.owed(Nat.is_le(5n, lv), R.Rate{n, pd}, b, gg)'
    AN = lambda l, clock, warm, x, done='done': f'state_of({x}, {done}, {l}, {clock}, {warm})'
    REC = f'@+tk:B.Tick -> @+x2:St -> @+z2:Gh -> @+l:Nat -> @+clock:Nat -> @+f:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+z:Nat -> {" ".join(f"@+h{i}:Nat ->" for i in I)} {" ".join(f"@+o{i}:U32 ->" for i in I)} @+low:T.Le(gg, pd) -> @+good:{GOOD("tk", "Nat.mul(c, gg)", "l", "base", "was", "z", HS, OS)}, f, x2, z2, Nil{{}}, done) -> @+syn:Sy.Sync(clock, z) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, {P}, {AN("l", "clock", "True{}", "x2")}), R.Rate{{n, pd}}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained({out}, rest, {P}, {AN("l", "clock", "True{}", "x2")}), {AFT("x2", "z2", "was", HS)}))'
    RE = 'G.After{state_of(x2, done, lv, now, True{}), sold_of(x2)}'
    OO = OS if sold else J(f'prog{i}(x0)' for i in I)
    KO = f'kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{{}}, R.Rate{{n, pd}}, b, gg)))'
    SEEN = f'Any.settles(GL.seen(rest, 0n, {P}, {AN("lv", "now", "True{}", "x2")}), R.Rate{{n, pd}}, {OL})'
    OPAR = (par3('o', 'U32') + ', ') if sold else ''
    oarg = (OS + ', ') if sold else ''
    HO = '@+h0:Nat -> '
    NTH = 'Any.nth_nat(GL.levels_of(' + AN('lv', 'now', 'True{}', 'x2') + '), 0n)'
    OW = lambda v: f'Any.owed(Nat.is_le(5n, {v}), R.Rate{{n, pd}}, b, gg)'
    HSL = lambda v: f'M.Yes(Nat.is_le({OW(v)}, pd) && Any.settles(GL.seen(rest, 0n, {P}, {AN("lv", "now", "True{}", "x2")}), R.Rate{{n, pd}}, {OW(v)}))'
    o += f'''def level_is(s: St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> {{Any.nth_nat(GL.levels_of(state_of(s, done, l, clock, warm)), 0n) == l : Nat}}:
  match s:
    case {PS}:
      {{==}}

#= Rec = {REC}
def night(+x2: St, +z2: Gh, $Con3, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, {par3('h', 'Nat')}, {OPAR}+lv: Nat, +f: Nat, +done: +List<Nat>, +now: Nat, {OLD},
  +good: {GOOD('tk', KO, 'lv', 'Nat.add(base, x)', 'was', 'z', HS, OO)}, f, x2, z2, Nil{{}}, done), +syn: Sy.Sync(now, z), +hs: Settled($con3, b, gg, rest, {RE}), then: $Rec) -> Bound($con3, b, rest, base, {QQ('was', HS)}, {S0}, {RE}):
  sells_on(k, x, base, Any.ticks(rest), GL.gained({out}, rest, {P}, {AN('lv', 'now', 'True{}', 'x2')}), {GOT(S0, RE)}, {AFT('x2', 'z2', 'was', HS)}, {QQ('was', HS)}, {LOW(KO, 'Nat.add(base, x)')},
    then(tk, x2, z2, lv, now, f, done, {OL}, Nat.add(base, x), was, z, {HS}, {OO}, M.left(Nat.is_le({OL}, pd), {SEEN}, (%level_is(x2, done, lv, now, True{{}}) : {HSL('_')}; hs)),
      (%Sy.kept_owed(Nat.is_le(5n, lv), c, n, pd, b, gg) : {GOOD('tk', '_', 'lv', 'Nat.add(base, x)', 'was', 'z', HS, OO)}, f, x2, z2, Nil{{}}, done)
        good), syn, M.right(Nat.is_le({OL}, pd), {SEEN}, (%level_is(x2, done, lv, now, True{{}}) : {HSL('_')}; hs))))

def evening($Con3, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, {par3('h', 'Nat')}, {OPAR}+now: Nat, {OLD}, +re: G.After,
  ev: Evening({T}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, Any.owed(False{{}}, R.Rate{{n, pd}}, b, gg)), Nat.add(base, x), was, z, {HS}, {OO}, now, re), +syn: Sy.Sync(now, z), +hs: Settled($con3, b, gg, rest, re), then: $Rec) -> Bound($con3, b, rest, base, {QQ('was', HS)}, {S0}, re):
  (+lv, q1) = ev
  (+x2, q2) = q1
  (+z2, q3) = q2
  (+f, q4) = q3
  (+done, q5) = q4
  (+its, good) = q5
  %Equal.sym(G.After, re, {RE}, its) : Bound($con3, b, rest, base, {QQ('was', HS)}, {S0}, _)
  night(x2, z2, $con3, tk, b, gg, rest, base, was, z, {HS}, {oarg}lv, f, done, now, {oldv}, good, syn, (%its : Settled($con3, b, gg, rest, _); hs), then)

def dusk($Con3, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, {par3('h', 'Nat')}, {OPAR}+now: Nat, {OLD}, +re: G.After,
  +fits: Sy.Fits(k, c, n, pd, x), ev: Tk.Dusk({T}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, Any.owed(False{{}}, R.Rate{{n, pd}}, b, gg)), Nat.add(base, x), was, z, {HS}, {OO}, now, re), +syn: Sy.Sync(now, z), +hs: Settled($con3, b, gg, rest, re), then: $Rec) -> Bound($con3, b, rest, base, {QQ('was', HS)}, {S0}, re):
  evening($con3, tk, b, gg, rest, base, was, z, {HS}, {oarg}now, {oldv}, re, {{ev(Sy.low_of(re, k, c, n, pd, x, b, gg, fits, (%Sy.seen_is({PB}, re) : T.Le({OWED('re').replace(LIVE('re'), '_')}, pd)
    M.left(Nat.is_le({OWED('re')}, pd), Any.settles(GL.seen(rest, 0n, {P}, {LIVE('re')}), R.Rate{{n, pd}}, {OWED('re')}), hs)))) : Evening({T}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, Any.owed(False{{}}, R.Rate{{n, pd}}, b, gg)), Nat.add(base, x), was, z, {HS}, {OO}, now, re)}}, syn, hs, then)

'''
    HN = J(f'Nat.add(y{i}, h{i})' for i in I)
    PN = J(f'p{i}' for i in I)
    HH = 'Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg))'
    NEXT = f'Next(s0, z0, b, clock, warm, {gauge}, {T}, sp, s2, c0, c1, c2, tk0, ra, rb, k, g, l, base, was, z, {HS}, {OS}, {HH}, x, re)'
    o += f'''# The same from the state and the books before the tick.
def later(s0: St, z0: Gh, $Con3, +tk0: B.Tick, +b: Bool, +clock: Nat, +warm: Bool, +g: Nat, +l: Nat, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, {par3('h', 'Nat')}, {par3('o', 'U32')}, +done: +List<Nat>, +re: G.After,
  +fits: Sy.Fits(k, c, n, pd, x), ev: {NEXT}, +syn: Sy.Sync(B.later(clock), Pa.ahead(z)), hs: Settled($con3, b, gg, rest, re), then: $Rec) -> Bound($con3, b, rest, base, {AFT('s0', 'z0', 'was', HS)}, {AN('l', 'clock', 'warm', 's0')}, re):
  match s0 z0:
    case {PS.replace('Band{+x,', 'Band{+x9,')} {PZ}:
      dusk($con3, {NOW}, b, gg, rest, base, Nat.add(sold, was), Pa.ahead(z), {HN}, {PN + ', ' if sold else ''}B.later(clock), {XV.replace('Band{x,', 'Band{x9,')}, done, l, clock, warm, re, fits, ev, syn, hs, then)

'''
    A4, W4 = ('sum3(' + J(f'{n}{i}' for i in I) + ')' for n in 'aw')
    Y4 = f'sum3({HN})'
    if sold:
        o += f'''def keeps_two(s: Pa.Kept) -> T.Le(pair_keeps(s), 2n):
  match s:
    case Pa.Free{{m}}:
      {{==}}
    case Pa.Mine{{r, soon}}:
      {{==}}
    case Pa.Yours{{r, soon}}:
      {{==}}

def three_most(b: Li.Pos) -> T.Le(Li.count(b), 3n):
  match b:
    case Li.P0{{}}:
      {{==}}
    case Li.P1{{p}}:
      {{==}}
    case Li.P2{{p, q}}:
      {{==}}
    case Li.P3{{p, q, r}}:
      {{==}}

def tal_of(+u: Nat, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +v: Nat, +y: Nat, +q: Nat, m: Mok(M.Nominal{{}}, u, h, o, Mill{{a, p, turn}}, Run{{w, v, y, q}})) -> @le{{(y + h) + v <= 40 + 40q}}:
  (wound, (tal, more)) = m
  tal

# 40 ticks of work for each sand made, and what is made is sold but for 8.
def made_sold({par3('g', 'Nat')}, {par3('v', 'Nat')}, {par3('q', 'Nat')}, +so: Nat, +n1: Nat, +n2: Nat, +e1: Nat, {J(f'+l{i}: @le{{g{i} + v{i} <= 40 + 40q{i}}}' for i in I)}, +m1: T.Le(n1, 3n), +m2: T.Le(n2, 3n), +m3: T.Le(e1, 2n),
  +su: @le{{q0 + (q1 + q2) <= so + ((n1 + n2) + e1)}}) -> @le{{g0 + (g1 + g2) <= 440 + 40so}}:
  +most = {{@lin{{q0 + (q1 + q2) <= so + 8 | q0 + (q1 + q2) <= so + ((n1 + n2) + e1) : su | n1 <= 3 : m1 | n2 <= 3 : m2 | e1 <= 2 : m3}} : @le{{q0 + (q1 + q2) <= so + 8}}}}
  @lin{{g0 + (g1 + g2) <= 440 + 40so | {' | '.join(f'g{i} + v{i} <= 40 + 40q{i} : l{i}' for i in I)} | 40(q0 + (q1 + q2)) <= 40(so + 8) : A.mul_le_mul_l(40n, Nat.add(q0, Nat.add(q1, q2)), Nat.add(so, 8n), most)}}

#: ik = Nat.mul(m, k)
#: zk = Nat.mul(z, k)
def tally_k(+m: Nat, +z: Nat, +k: Nat, +h: @le{{m <= 440 + 40z}}) -> @le{{ik <= 440k + 40zk}}:
  +e = {{Equal.trans(Nat, Nat.mul(Nat.add(440n, Nat.mul(40n, z)), k), Nat.add(Nat.mul(440n, k), Nat.mul(Nat.mul(40n, z), k)), Nat.add(Nat.mul(440n, k), Nat.mul(40n, Nat.mul(z, k))), A.add_mul(440n, Nat.mul(40n, z), k),
    Equal.cong(Nat, Nat, q => Nat.add(Nat.mul(440n, k), q), Nat.mul(Nat.mul(40n, z), k), Nat.mul(40n, Nat.mul(z, k)), A.mul_assoc(40n, z, k))) : {{Nat.mul(Nat.add(440n, Nat.mul(40n, z)), k) == Nat.add(Nat.mul(440n, k), Nat.mul(40n, Nat.mul(z, k))) : Nat}}}}
  %e : T.Le(Nat.mul(m, k), _)
  A.mul_le_mul_r(m, Nat.add(440n, Nat.mul(40n, z)), k, h)

'''
    o += f'''#: hk = Nat.mul(got, k)
#= Pl = +k: Nat, +g: Nat, +m: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat
# At the end all that was asked for is done, but for 1000 ticks of the three pulverizers.
def end_cap(+k: Nat, +base: Nat, +got: Nat, +d: Nat, +cap: @le{{d <= 1000k + 0}}, +dn: S.Done(k, base, got, d)) -> @le{{base <= hk + 1000k}}:
  @lin{{base <= hk + 1000k | base <= hk + d : dn | d <= 1000k + 0 : cap}}

#: hk = Nat.mul(got, k)
def end_of($Pl, +base: Nat, +got: Nat, +u: Nat, +f: Nat, +h: Nat, +zu: {{u == 0n : Nat}}, p: Po.Pool(k, g, m, s, r, d, e, v, u, f, h), +dn: S.Done(k, base, got, d)) -> @le{{base <= hk + 1000k}}:
  ((line, cap), rest) = p
  end_cap(k, base, got, d, (%zu : Po.Cap(k, _, d); cap), dn)

def done_of(+ra: +List<Ta.Page>, +sp: U32, +t: M.Timing, +warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +u: Nat, +got: Nat, +d: Nat, +e: Nat, +v: Nat, +u4: Nat, +u7: Nat, +bi: Band, +lf: Lift, +zu: {{u == 0n : Nat}},
    h: Scrap(ra, sp, t, warm, k, g, l, base, a0, a1, a2, w0, w1, w2, u, got, d, e, v, u4, u7, bi, lf)) -> @le{{base <= hk + 1000k}}:
  (known, (timed, (dry, (cold, (pool, dn))))) = h
  end_of(k, g, Nat.add(count_of(bi), l), Bk.mode(a0, a1, a2), Bk.rest(a0, a1, a2, w0, w1, w2), d, e, v, base, got, u, flag(u7, bi), u4, zu, pool, dn)

def none_of({J(f'+{n}: Nat' for n, _ in US)}, zs: M.Both({{0n == u0 : Nat}}, M.Both({{0n == u1 : Nat}}, M.Both({{0n == u2 : Nat}}, M.Both({{0n == u4 : Nat}}, M.Both({{0n == u5 : Nat}}, M.Both({{0n == u7 : Nat}}, {{0n == u8 : Nat}}))))))) -> {{sum3(u0, u1, u2) == 0n : Nat}}:
  (z0, (z1, (z2, more))) = zs
  Equal.sym(Nat, 0n, sum3(u0, u1, u2), Tk.none_three(u0, u1, u2, z0, z1, z2))

'''
    SG = GOOD('tk', 'g', 'l', 'base', 'was', 'z', HS, OS)
    BASE = f'done_of(ra, sp, {T}, B.warm_of(tk), k, g, l, base, a0, a1, a2, w0, w1, w2, sum3(u0, u1, u2), {Y4}, d, e, v, u4, u7, Band{{x9, low, nap}}, lf, none_of({arg(US)}, On.all_done(f, done, {arg(US)}, n5, nap, n8, ord)), sc)'
    fin = lambda s: s.replace('Band{+x, ', 'Band{+x9, ')
    o += f'''def stop(s: St, zz: Gh, $Con3, +tk: B.Tick, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, {par3('h', 'Nat')}, {par3('o', 'U32')}, +f: Nat, +done: +List<Nat>, good: {SG}, f, s, zz, Nil{{}}, done)) -> Sells(k, x, base, 0n, Nat.add(0n, {AFT('s', 'zz', 'was', HS)})):
  match s zz:
    case {fin(PS)} {PZ}:
      (+ord, (k0, (k1, (k2, (ss, (dk, (sc, su))))))) = good
'''
    if sold:
        MS_ = f"made_sold({HN}, {J(f'j{i}' for i in I)}, {J(f'q{i}' for i in I)}, Nat.add(sold, was), Li.count(b8), Li.count(b5), pair_keeps(ks), {J(f'tal_of(u{i}, h{i}, o{i}, a{i}, p{i}, t{i}, w{i}, j{i}, y{i}, q{i}, k{i})' for i in I)}, three_most(b8), three_most(b5), keeps_two(ks), su)"
        o += f'''      stop_sums(k, base, {Y4}, Nat.add(sold, was), {BASE}, tally_k({Y4}, Nat.add(sold, was), k, {MS_}))

'''
        pre = '''#: hk = Nat.mul(got, k)
#: sk = Nat.mul(so, k)
def stop_sums(+k: Nat, +base: Nat, +got: Nat, +so: Nat, +h: @le{base <= hk + 1000k}, +t: @le{hk <= 440k + 40sk}) -> @le{base + 0 <= 40sk + 1440k}:
  @lin{base + 0 <= 40sk + 1440k | base <= hk + 1000k : h | hk <= 440k + 40sk : t}

'''
    else:
        o += f'''      stop_sums(k, base, {Y4}, {BASE})

'''
        pre = '''#: hk = Nat.mul(got, k)
def stop_sums(+k: Nat, +base: Nat, +got: Nat, +h: @le{base <= hk + 1000k}) -> @le{base + 0 <= 1hk + 1000k}:
  @lin{base + 0 <= 1hk + 1000k | base <= hk + 1000k : h}

'''
    o = o.replace('def stop(s: St', pre + 'def stop(s: St')
    HB = 'Any.head_bool(Any.brings_of(h))'
    TICK = f'G.tick({PB.replace("M.ones(b)", f"M.ones({HB})")}, {AN("l", "clock", "warm", "s")})'
    PH = PB.replace('M.ones(b)', f'M.ones({HB})')
    LH = f'GL.live_state(G.after({PH}, {TICK}))'
    OH = f'Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of({LH}), 0n)), R.Rate{{n, pd}}, _, gg)'
    SY = 'Sy.sync_on(clock, z, warm, syn)'
    SYT = f'Co.Beat(B.fire_of({NOW}), Pa.ahead(z))', 'M.Both(T.Le(z, 4n), Sy.Sync(B.later(clock), Pa.ahead(z)))', 'T.Le(z, 4n)', 'Sy.Sync(B.later(clock), Pa.ahead(z))'
    HHB = HH.replace(' b,', f' {HB},')
    n3 = ['tk', 'xx', 'zz', 'l', 'clock', 'f', 'done', 'gg', 'base', 'was', 'z'] + [f'h{i}' for i in I] + [f'o{i}' for i in I] + ['low', 'good', 'syn', 'hs']
    N3 = {v: v + '9' for v in n3}
    o += f'''# For all arrivals: whatever comes, as long as less than one scrap is owed.
def runs(w0: +List<Any.Haul>, +s: St, +zz: Gh, $Con3, +tk: B.Tick, +l: Nat, +clock: Nat, +warm: Bool, +f: Nat, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +z: Nat, {par3('h', 'Nat')}, {par3('o', 'U32')}, {ENV}, +low: T.Le(gg, pd),
  +good: {GOOD('tk', 'Nat.mul(c, gg)', 'l', 'base', 'was', 'z', HS, OS)}, f, s, zz, Nil{{}}, done), +cool: Cool(warm, d_of(zz)), +syn: Sy.Sync(clock, z), +hs: M.Yes(Any.settles(GL.seen(w0, 0n, {P}, {AN('l', 'clock', 'warm', 's')}), R.Rate{{n, pd}}, gg))) ->
    Sells(k, x, base, Any.ticks(w0), Nat.add(GL.gained({out}, w0, {P}, {AN('l', 'clock', 'warm', 's')}), {AFT('s', 'zz', 'was', HS)})):
  match w0:
    case Nil{{}}:
      stop(s, zz, $con3, tk, Nat.mul(c, gg), l, base, was, z, {HS}, {OS}, f, done, good)
    case Con{{+h, +rest}}:
      later(s, zz, $con3, tk, {HB}, clock, warm, Nat.mul(c, gg), l, gg, rest, base, was, z, {HS}, {OS}, done, {TICK}, fits,
        tick_ok(zz, s, {HB}, clock, warm, {gauge}, {T}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, {HS}, {OS}, {HHB}, x, f, done, fast, ok, slow, same, ca, cb,
          T.first({SYT[0]}, {SYT[1]}, {SY}), T.first({SYT[2]}, {SYT[3]}, T.second({SYT[0]}, {SYT[1]}, {SY})),
          Sy.fit_x(k, c, n, pd, x, fits), Sy.owed_most(k, c, n, pd, x, gg, fits, low), Sy.owing({HB}, k, c, n, pd, x, gg, fits), cool, good),
        T.second({SYT[2]}, {SYT[3]}, T.second({SYT[0]}, {SYT[1]}, {SY})),
        (%Equal.sym(Bool, {HB}, Any.nth_bool(Any.brings_of(h), 0n), Any.head_bool_nth(Any.brings_of(h))) : M.Yes(Nat.is_le({OH}, pd) && Any.settles(GL.seen(rest, 0n, {P}, {LH}), R.Rate{{n, pd}}, {OH}))
          hs),
        {' => '.join('+' + N3[v] for v in n3)} => runs(rest, xx9, zz9, $con3, tk9, l9, clock9, True{{}}, f9, done9, gg9, base9, was9, z9, {J(f'h{i}9' for i in I)}, {J(f'o{i}9' for i in I)}, {env}, low9, good9, Unit{{}}, syn9, hs9))
'''
    open(HERE + f'tri{kind}.src', 'w').write(o)


runs('Sold')
runs('Toil')
