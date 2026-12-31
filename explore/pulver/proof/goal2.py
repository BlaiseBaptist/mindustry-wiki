"""Writes sold2.src or toil2.src: all ticks of the print of PulvPair.

  python3 explore/pulver/proof/goal2.py sold > explore/pulver/proof/sold2.src
  python3 explore/pulver/proof/goal2.py toil > explore/pulver/proof/toil2.src
"""
import sys
toil = sys.argv[1] == 'toil'
T = '''#include three.inc
import ./AnySupply.bend as Any
import ./GenLaw.bend as GL
import ./PulvAny.bend as An
import ./PulvAny2.bend as Ay
import ./PulvSold.bend as So
import ./PulvTick.bend as Tk
import ./PulvTick2.bend as Tw
import ./PulvToil.bend as To
import ./Rate.bend as R

# @WHAT over all ticks of the print of PulvPair, under @TI timing.
# Written by explore/pulver/proof/goal2.py and pre.py.

#= Xp = St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold}
#= Yp = Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}
#= X = St{$fields}
#= Y = Gh{$ghosts}
#= Con3 = +ob: Order2, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, $Rs, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +q1: Nat, +x: Nat
#= con3 = ob, s, sf, o1, gp, v, vf, $rs, k, rt, c, n, q1, x
#= PlantR = G.Plant{parts(M.@TI{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], @GA}
#= PlantB = G.Plant{parts(M.@TI{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(yes), 0n}}], @GA}
#= Gd = Good(M.@TI{}, tk, o1, v, vf, $rs, k,
#= Hads = +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat
#= hads = ps0, had0, ps1, had1

# ---- One tick after another ----

#= Live2 = GL.live_state(G.after($PlantB, re))
#= Owed2 = Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of($Live2), 0n)), R.Rate{n, q1}, yes, gg)
def Settled($Con3, +yes: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le($Owed2, q1) && Any.settles(GL.seen(rest, 0n, $PlantR, $Live2), R.Rate{n, q1}, $Owed2))

# @KEEPS
def Sells(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +q: Nat) -> Data:
  T.Le(Nat.mul(2n, Nat.add(base, Nat.mul(ticks, x))), Nat.add(Nat.mul(@W, Nat.mul(q, k)), Nat.mul(@C, k)))

# What this tick adds. s0: the state before it, re: what comes of it.
def Got($Con3, +yes: Bool, +s0: G.State, +re: G.After) -> Nat:
  @GOT

def Bound($Con3, +yes: Bool, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +s0: G.State, +re: G.After) -> Data:
  Sells(k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(Got($con3, yes, s0, re), GL.gained(~@REP, rest, $PlantR, $Live2)), q))

#: ta = Nat.mul(ticks, x)
#: xa = Nat.mul(all, k)
#: xb = Nat.mul(Nat.add(Nat.add(got, g), q), k)
def sells_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +got: Nat, +all: Nat, +q: Nat, +low: T.Le(all, Nat.add(Nat.add(got, g), q)), h: Sells(k, x, Nat.add(base, x), ticks, all)) -> Sells(k, x, base, 1n+ticks, Nat.add(Nat.add(got, g), q)):
  @lin{2(base + (x + ta)) <= @WNxb + @CNk | 2((base + x) + ta) <= @WNxa + @CNk : h | @WNxa <= @WNxb : A.mul_le_mul_l(@W, Nat.mul(all, k), Nat.mul(Nat.add(Nat.add(got, g), q), k), A.mul_le_mul_r(all, Nat.add(Nat.add(got, g), q), k, low))}

def prog0(x: St) -> U32:
  match x:
    case $Xp:
      p0

def prog1(x: St) -> U32:
  match x:
    case $Xp:
      p1

# With power, or with little behind.
def Cool(+warm: Bool, +k: Nat, y: Gh) -> Data:
  match y:
    case $Yp:
      M.Both(Tk.Brisk(warm, k, d0), Tk.Brisk(warm, k, d1))
@EXTRA
#= Hc = +hc: T.Le(clock, 19n)
#= Rec = @+tk:B.Tick -> @+x2:St -> @+y2:Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+ps0:U32 -> @+had0:Nat -> @+ps1:U32 -> @+had1:Nat -> @+hc:T.Le(clock, 19n) -> @+low:T.Le(gg, q1) -> @+good:$Gd Tw.left_of(clock), Nat.mul(c, gg), l, base, was, $hads, x2, y2, Nil{}, done) -> @+cool:Cool(True{}, k, y2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, $PlantR, Ay.state(x2, done, l, clock, True{})), R.Rate{n, q1}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~@REP, rest, $PlantR, Ay.state(x2, done, l, clock, True{})), @DONE2))

#= OwedL = Any.owed(Nat.is_le(5n, lv), R.Rate{n, q1}, yes, gg)
#= SeenL = Any.settles(GL.seen(rest, 0n, $PlantR, Ay.state($X, done, lv, now, True{})), R.Rate{n, q1}, $OwedL)
#= Owed0 = Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, yes, gg))
#= Old = +x0: St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool
#= old = x0, done0, l0, clock0, warm0
#= State0 = Ay.state(x0, done0, l0, clock0, warm0)
#= Then = Nat.add(base, x), was, prog0(x0), had0, prog1(x0), had1
#= After2 = G.After{Tw.state_of(x2, done, lv, now), Tw.sold_of(x2)}
#= GotL = Got($con3, yes, $State0, G.After{Tw.state_of($X, done, lv, now), sold})
#= GainL = GL.gained(~@REP, rest, $PlantR, Ay.state($X, done, lv, now, True{}))
#= Day = +was: Nat, +had0: Nat, +had1: Nat
#= day = was, had0, had1
def morning(x2: St, y2: Gh, $Con3, +tk: B.Tick, +yes: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, $Day, +lv: Nat, +done: +List<Nat>, +now: Nat, $Old, +j: Nat, +ej: {j == Tw.left_of(now) : Nat}, +hc: T.Le(now, 19n),
  +good: $Gd j, Tk.kept(Nat.is_le(5n, lv), $Owed0), lv, $Then, x2, y2, Nil{}, done),
  +hs: Settled($con3, yes, gg, rest, $After2), then: $Rec) -> Bound($con3, yes, rest, base, @Q, $State0, $After2):
  match x2 y2:
    case $Xp $Yp:
      sells_on(k, x, base, Any.ticks(rest), $GainL, $GotL, Nat.add($GainL, @DONE), @Q,
        @LOW,
        then(tk, $X, $Y, lv, now, done, $OwedL, $Then, hc,
          M.left(Nat.is_le($OwedL, q1), $SeenL, hs),
          (%An.kept_owed(Nat.is_le(5n, lv), c, n, q1, yes, gg) : $Gd Tw.left_of(now), _, lv, $Then, $X, $Y, Nil{}, done)
            (%ej : $Gd _, Tk.kept(Nat.is_le(5n, lv), $Owed0), lv, $Then, $X, $Y, Nil{}, done)
              good)), (Unit{}, Unit{}),
          M.right(Nat.is_le($OwedL, q1), $SeenL, hs)))

def evening($Con3, +tk: B.Tick, +yes: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, $Day, +now: Nat, $Old, +j: Nat, +ej: {j == Tw.left_of(now) : Nat}, +hc: T.Le(now, 19n), +re: G.After,
  ev: Tw.Evening(M.@TI{}, ob, tk, s, sf, o1, gp, v, vf, $rs, k, j, $Owed0, $Then, now, re), hs: Settled($con3, yes, gg, rest, re), then: $Rec) -> Bound($con3, yes, rest, base, @Q, $State0, re):
  (+lv, e1) = ev
  (+x2, e2) = e1
  (+y2, e3) = e2
  (+done, e4) = e3
  (+its, good) = e4
  %Equal.sym(G.After, re, $After2, its) : Bound($con3, yes, rest, base, @Q, $State0, _)
  morning(x2, y2, $con3, tk, yes, gg, rest, base, $day, lv, done, now, $old, j, ej, hc, good, (%its : Settled($con3, yes, gg, rest, _); hs), then)

# ---- The end ----

#= ZAll = M.Both({0n == f0 : Nat}, $ZR)
#= ZR = M.Both({0n == f1 : Nat}, $ZR1)
#= ZR1 = M.Both({0n == f4 : Nat}, {0n == f5 : Nat})
#= One0 = k, g, base, $Scrap, Bool.not(b), a0, e, f4, ps0, had0, p0, $count0, f0
#= One1 = k, g, base, $Scrap, b, a1, e, f4, ps1, had1, p1, $count1, f1
@END

# ---- For all arrivals ----

#= Hb = Any.head_bool(Any.brings_of(h))
#= PlantH = G.Plant{parts(M.@TI{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones($Hb), 0n}}], @GA}
#= TickB = G.tick($PlantH, G.State{cells($cell), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})
#= LiveH = GL.live_state(G.after($PlantH, $TickB))
#= OwedH = Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of($LiveH), 0n)), R.Rate{n, q1}, _, gg)
#= SettledH = M.Yes(Nat.is_le($OwedH, q1) && Any.settles(GL.seen(rest, 0n, $PlantR, $LiveH), R.Rate{n, q1}, $OwedH))
#= Ck = Tw.clock_on(clock, warm, hc)
#= CkF = {B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(Tw.left_of(clock)), 0n) : Bool}
#= CkL = {E.later(Tw.left_of(clock)) == Tw.left_of(B.later(clock)) : Nat}
#= CkA = T.Le(E.later(Tw.left_of(clock)), 4n)
#= CkB = T.Le(B.later(clock), 19n)
#= Ck1 = M.Both($CkF, $CkL)
#= Ck2 = M.Both($CkA, $CkB)
#= Br0 = Tk.Brisk(warm, k, d0)
#= Br1 = Tk.Brisk(warm, k, d1)

# Whatever comes, as long as less than one scrap is owed.
def runs(w0: +List<Any.Haul>, x2: St, y2: Gh, $Con3, +tk: B.Tick, +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, $Hads, +gear: La.Gear(s, o1, gp, v, $rs), +fast: Fast(sf, o1, gp, vf), +fits: Ay.Fits(k, c, n, q1, x),
  +hc: T.Le(clock, 19n), +low: T.Le(gg, q1), +good: $Gd Tw.left_of(clock), Nat.mul(c, gg), l, base, was, $hads, x2, y2, Nil{}, done), +cool: Cool(warm, k, y2), +hs: M.Yes(Any.settles(GL.seen(w0, 0n, $PlantR, Ay.state(x2, done, l, clock, warm)), R.Rate{n, q1}, gg))) ->
    Sells(k, x, base, Any.ticks(w0), Nat.add(GL.gained(~@REP, w0, $PlantR, Ay.state(x2, done, l, clock, warm)), @DONE2)):
  match w0 x2 y2:
    case Nil{} $Xp $Yp:
      stop(o1, v, vf, $rs, k, tk, Tw.left_of(clock), Nat.mul(c, gg), l, base, was, $hads, x, $fields, $ghosts, done, good)
    case Con{+h, +rest} $Xp $Yp:
      evening($con3, B.tick_of(B.later(clock), warm), $Hb, gg, rest, base, Nat.add(sold, was), Nat.add(y0, had0), Nat.add(y1, had1), B.later(clock), $X, done, l, clock, warm, E.later(Tw.left_of(clock)),
        T.second($CkF, $CkL, T.first($Ck1, $Ck2, $Ck)), T.second($CkA, $CkB, T.second($Ck1, $Ck2, $Ck)), $TickB,
        Tw.tick_ok($Hb, clock, warm, tk, @GA, M.@TI{}, ob, s, sf, o1, gp, v, vf, $rs, k, Nat.mul(c, gg), Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, $Hb, gg)), x, l, base, was, $hads, $fields, $ghosts, done, gear, fast, hc,
          Ay.fit_x(k, c, n, q1, x, fits), Ay.owed_most(k, c, n, q1, x, gg, fits, low), Ay.owing($Hb, k, c, n, q1, x, gg, fits), T.first($Br0, $Br1, cool), T.second($Br0, $Br1, cool), good),
        (%Equal.sym(Bool, $Hb, Any.nth_bool(Any.brings_of(h), 0n), Any.head_bool_nth(Any.brings_of(h))) : $SettledH
          hs),
        +tk3 => +x3 => +y3 => +l3 => +clock3 => +done3 => +gg3 => +base3 => +was3 => +ps3 => +had3 => +ps4 => +had4 => +hc3 => +low3 => +good3 => +cool3 => +hs3 =>
          runs(rest, x3, y3, $con3, tk3, l3, clock3, True{}, done3, gg3, base3, was3, ps3, had3, ps4, had4, gear, fast, fits, hc3, low3, good3, cool3, hs3))'''

STOP = '''def stop(+o1: U32, +v: Nat, +vf: Nat, $Rs, +k: Nat, +tk: B.Tick, +j: Nat, $Sup, +x: Nat, $Fields, $Ghosts, +done: +List<Nat>, good: $Gd j, $sup, $X, $Y, Nil{}, done)) -> Sells(k, x, base, 0n, Nat.add(0n, @DONE)):
  (all, ((one0_, one1_), (ins, (outs, (room, sum))))) = good
  +zs = {Tw.zeros($fields, $ghosts, done, all) : $ZAll}
  +zr = {T.second({0n == f0 : Nat}, $ZR, zs) : $ZR}
  +one0 = {one0_ : M.Both(X.Side(k, g, $Scrap, Bool.not(b), a0, wait0, d0, e, f0, f4), Own(M.@TI{}, tk, k, base, ps0, had0, p0, $count0, f0))}
  +one1 = {one1_ : M.Both(X.Side(k, g, $Scrap, b, a1, wait1, d1, e, f1, f4), Own(M.@TI{}, tk, k, base, ps1, had1, p1, $count1, f1))}
'''
DID = '''Ay.one_did(M.@TI{}, tk, $One0, T.first({0n == f0 : Nat}, $ZR, zs), one0), Ay.one_did(M.@TI{}, tk, $One1, T.first({0n == f1 : Nat}, $ZR1, zr), one1)'''

if toil:
    V = dict(WHAT="The ticks of full work of both pulverizers", TI='Float', GA='15n', W='1n', WN='1', C='160n', CN='160',
             KEEPS="The work of both keeps up with what is asked of both, but for 160 ticks.",
             GOT='GL.between(s0, $Live2, 15n)', REP='(y9 => GL.work(y9))', DONE='Nat.add(Nat.add(y0, had0), Nat.add(y1, had1))', DONE2='did_of(y2, had0, had1)', Q='Nat.add(had0, had1)',
             LOW='work_sum($GainL, $GotL, y0, y1, had0, had1, works(x0, done0, l0, clock0, warm0, tk, o1, v, vf, $rs, k, j, Tk.kept(Nat.is_le(5n, lv), $Owed0), lv, $Then, $fields, $ghosts, done, now, ob, s, sf, yes, good))',
             EXTRA='''
def did_of(y: Gh, +had0: Nat, +had1: Nat) -> Nat:
  match y:
    case $Yp:
      Nat.add(Nat.add(y0, had0), Nat.add(y1, had1))

def work_sum(+g: Nat, +got: Nat, +y0: Nat, +y1: Nat, +h0: Nat, +h1: Nat, +low: @le{y0 + y1 <= got}) -> @le{g + ((y0 + h0) + (y1 + h1)) <= (got + g) + (h0 + h1)}:
  @lin{g + ((y0 + h0) + (y1 + h1)) <= (got + g) + (h0 + h1) | y0 + y1 <= got : low}

# A tick that counts here is a full step for the law.
#= Full = M.ones(U32.is_eq(p, GL.paced(13421773, 536870912, ps)))
def full_step(y: Nat, +ps: U32, +p: U32, +f: Nat, +z: {0n == f : Nat}, h: P.Pace(M.Float{}, f, y, ps, p)) -> T.Le(y, Nat.add($Full, 0n)):
  To.pace_low(y, ps, p, (%Equal.sym(Nat, 0n, f, z) : P.Pace(M.Float{}, _, y, ps, p); h))

#: m0 = M.ones(U32.is_eq(p0, GL.paced(13421773, 536870912, q0)))
#: m1 = M.ones(U32.is_eq(p1, GL.paced(13421773, 536870912, q1)))
def both_steps(+y0: Nat, +y1: Nat, +q0: U32, +p0: U32, +q1: U32, +p1: U32, +h0: @le{y0 <= m0 + 0}, +h1: @le{y1 <= m1 + 0}) -> @le{y0 + y1 <= m0 + (m1 + 0)}:
  @lin{y0 + y1 <= m0 + (m1 + 0) | y0 <= m0 + 0 : h0 | y1 <= m1 + 0 : h1}

#= PlantF = G.Plant{parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(yes), 0n}}], 15n}
#= Paces = M.Both(P.Pace(M.Float{}, f0, y0, prog0(x0), p0), P.Pace(M.Float{}, f1, y1, prog1(x0), p1))
def steps(x0: St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, $Fields, $Ghosts, +done: +List<Nat>, +lv: Nat, +now: Nat, +ob: Order2, +s: U32, +sf: U32, +yes: Bool, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, h: $Paces) ->
    T.Le(Nat.add(y0, y1), GL.between(Ay.state(x0, done0, l0, clock0, warm0), GL.live_state(G.after($PlantF, G.After{Tw.state_of($X, done, lv, now), sold})), 15n)):
  match x0:
    case St{+a2, +m2, +q0, +t2, +a3, +m3, +q1, +t3, +b3, +r3, +w4, +i4, +u3, +w5, +i5, +i6, +sold0}:
      (h0, h1) = h
      both_steps(y0, y1, q0, p0, q1, p1, full_step(y0, q0, p0, f0, z0, h0), full_step(y1, q1, p1, f1, z1, h1))

#= Sup0 = +g: Nat, +lv: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat
#= ZAl = M.Both({0n == f0 : Nat}, $ZRl)
#= ZRl = M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat}))
def paces_of(+tk: B.Tick, +o1: U32, +v: Nat, +vf: Nat, $Rs, +k: Nat, +j: Nat, $Sup, $Fields, $Ghosts, +done: +List<Nat>, good: $Gd j, $sup, $X, $Y, Nil{}, done)) ->
    M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), M.Both(P.Pace(M.Float{}, f0, y0, ps0, p0), P.Pace(M.Float{}, f1, y1, ps1, p1))):
  (all, (((s0, (d0_, (w0_, (pace0, chill0)))), (s1, (d1_, (w1_, (pace1, chill1))))), more)) = good
  +zs = {Tw.zeros($fields, $ghosts, done, all) : $ZAl}
  ((T.first({0n == f0 : Nat}, $ZRl, zs), T.first({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat}), T.second({0n == f0 : Nat}, $ZRl, zs))), (pace0, pace1))

def works_by(+x0: St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, $Fields, $Ghosts, +done: +List<Nat>, +lv: Nat, +now: Nat, +ob: Order2, +s: U32, +sf: U32, +yes: Bool, h: M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), $Paces)) ->
    T.Le(Nat.add(y0, y1), GL.between(Ay.state(x0, done0, l0, clock0, warm0), GL.live_state(G.after($PlantF, G.After{Tw.state_of($X, done, lv, now), sold})), 15n)):
  ((z0, z1), paces) = h
  steps(x0, done0, l0, clock0, warm0, $fields, $ghosts, done, lv, now, ob, s, sf, yes, z0, z1, paces)

def works(+x0: St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +tk: B.Tick, +o1: U32, +v: Nat, +vf: Nat, $Rs, +k: Nat, +j: Nat, +g: Nat, +lv: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, $Fields, $Ghosts, +done: +List<Nat>, +now: Nat,
  +ob: Order2, +s: U32, +sf: U32, +yes: Bool, +eq0: {ps0 == prog0(x0) : U32}, +eq1: {ps1 == prog1(x0) : U32}, good: $Gd j, g, lv, base, was, ps0, had0, ps1, had1, $X, $Y, Nil{}, done)) ->
    T.Le(Nat.add(y0, y1), GL.between(Ay.state(x0, done0, l0, clock0, warm0), GL.live_state(G.after($PlantF, G.After{Tw.state_of($X, done, lv, now), sold})), 15n)):
  works_by(x0, done0, l0, clock0, warm0, $fields, $ghosts, done, lv, now, ob, s, sf, yes,
    (%eq0 : M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), M.Both(P.Pace(M.Float{}, f0, y0, _, p0), P.Pace(M.Float{}, f1, y1, prog1(x0), p1)))
      (%eq1 : M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), M.Both(P.Pace(M.Float{}, f0, y0, ps0, p0), P.Pace(M.Float{}, f1, y1, _, p1)))
        paces_of(tk, o1, v, vf, $rs, k, j, g, lv, base, was, ps0, had0, ps1, had1, $fields, $ghosts, done, good))))
''',
             END='''#: s0k = Nat.mul(Nat.add(y0, had0), k)
#: s1k = Nat.mul(Nat.add(y1, had1), k)
#: sak = Nat.mul(Nat.add(Nat.add(y0, had0), Nat.add(y1, had1)), k)
def adds_up(+k: Nat, +base: Nat, +y0: Nat, +had0: Nat, +y1: Nat, +had1: Nat, +h0: @le{base <= s0k + 80k}, +h1: @le{base <= s1k + 80k}) -> @le{2(base + 0) <= 1sak + 160k}:
  @lin{2(base + 0) <= 1sak + 160k | base <= s0k + 80k : h0 | base <= s1k + 80k : h1
    | s0k + s1k <= sak : A.le_of_eq(Nat.add(Nat.mul(Nat.add(y0, had0), k), Nat.mul(Nat.add(y1, had1), k)), Nat.mul(Nat.add(Nat.add(y0, had0), Nat.add(y1, had1)), k), Equal.sym(Nat, Nat.mul(Nat.add(Nat.add(y0, had0), Nat.add(y1, had1)), k), Nat.add(Nat.mul(Nat.add(y0, had0), k), Nat.mul(Nat.add(y1, had1), k)), A.add_mul(Nat.add(y0, had0), Nat.add(y1, had1), k)))}

''' + STOP + '  adds_up(k, base, y0, had0, y1, had1, ' + DID + ')')
    V['LOW'] = V['LOW'].replace(', yes, good))', ', yes, {==}, {==}, good))')
else:
    V = dict(WHAT="The sand sold", TI='Nominal', GA='0n', W='40n', WN='40', C='440n', CN='440',
             KEEPS="What is sold keeps up with what is asked of both, but for 440 ticks of work.",
             GOT='G.report_of(re)', REP='G.report', DONE='Nat.add(sold, was)', DONE2='Nat.add(Tw.sold_of(x2), was)', Q='was',
             LOW='So.sums($GotL, $GainL, was, sold, A.le_refl(sold))', EXTRA='',
             END='''def ride_few(r: Ride) -> T.Le(len(r), 3n):
  match r:
    case R0{}:
      {==}
    case R1{x}:
      {==}
    case R2{x, y}:
      {==}
    case R3{x, y, z}:
      {==}

#: lu = P.len(u)
def few_held(+u: Ride, +m0: Nat, +m1: Nat, +c0: Nat, +c1: Nat, +q: Nat, +h: @le{m0 + m1 <= 2}, +sum: @le{c0 + c1 <= lu + ((m0 + m1) + q)}) -> @le{c0 + c1 <= 5 + q}:
  @lin{c0 + c1 <= 5 + q | c0 + c1 <= lu + ((m0 + m1) + q) : sum | m0 + m1 <= 2 : h | lu <= 3 : ride_few(u)}

#: s0k = Nat.mul(s0, k)
#: s1k = Nat.mul(s1, k)
#: k0 = Nat.mul(c0, k)
#: k1 = Nat.mul(c1, k)
#: k01 = Nat.mul(Nat.add(c0, c1), k)
#: kq = Nat.mul(Nat.add(5n, q), k)
#: qk = Nat.mul(q, k)
def adds_up(+k: Nat, +base: Nat, +c0: Nat, +c1: Nat, +q: Nat, +s0: Nat, +s1: Nat, +few: @le{c0 + c1 <= 5 + q}, +h0: @le{base <= s0k + 80k}, +h1: @le{base <= s1k + 80k}, +t0: @le{s0k <= 40k + 40k0}, +t1: @le{s1k <= 40k + 40k1}) -> @le{2(base + 0) <= 40qk + 440k}:
  @lin{2(base + 0) <= 40qk + 440k | base <= s0k + 80k : h0 | base <= s1k + 80k : h1 | s0k <= 40k + 40k0 : t0 | s1k <= 40k + 40k1 : t1
    | 40(k0 + k1) <= 40k01 : A.mul_le_mul_l(40n, Nat.add(Nat.mul(c0, k), Nat.mul(c1, k)), Nat.mul(Nat.add(c0, c1), k), A.le_of_eq(Nat.add(Nat.mul(c0, k), Nat.mul(c1, k)), Nat.mul(Nat.add(c0, c1), k), Equal.sym(Nat, Nat.mul(Nat.add(c0, c1), k), Nat.add(Nat.mul(c0, k), Nat.mul(c1, k)), A.add_mul(c0, c1, k))))
    | 40k01 <= 40kq : A.mul_le_mul_l(40n, Nat.mul(Nat.add(c0, c1), k), Nat.mul(Nat.add(5n, q), k), A.mul_le_mul_r(Nat.add(c0, c1), Nat.add(5n, q), k, few))
    | 40kq <= 40(5k + qk) : A.mul_le_mul_l(40n, Nat.mul(Nat.add(5n, q), k), Nat.add(Nat.mul(5n, k), Nat.mul(q, k)), A.le_of_eq(Nat.mul(Nat.add(5n, q), k), Nat.add(Nat.mul(5n, k), Nat.mul(q, k)), A.add_mul(5n, q, k)))}

''' + STOP + '''  +z5 = {T.second({0n == f4 : Nat}, {0n == f5 : Nat}, T.second({0n == f1 : Nat}, $ZR1, zr)) : {0n == f5 : Nat}}
  adds_up(k, base, c0, c1, Nat.add(sold, was), Nat.add(y0, had0), Nat.add(y1, had1),
    few_held(u, m0, m1, c0, c1, Nat.add(sold, was),
      E.holds_few(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5, (%z5 : T.Le(_, 1n); {==}), Ay.one_wait(M.@TI{}, tk, $One0, one0), Ay.one_wait(M.@TI{}, tk, $One1, one1), room), sum),
    ''' + DID + ''',
    So.tally_k(Nat.add(y0, had0), left0, c0, k, Ay.one_tally(tk, $One0, one0)), So.tally_k(Nat.add(y1, had1), left1, c1, k, Ay.one_tally(tk, $One1, one1)))''')

for _ in range(3):
    for k in sorted(V, key=len, reverse=True):
        T = T.replace('@' + k, V[k])
print(T)
