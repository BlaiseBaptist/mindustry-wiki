"""Writes model/FiveRide.bend: from one tick of the print with five smelters to all ticks."""
T='~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),\n  '
TA='~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, '
TR=TA
TT=T
C2='~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, '
K='~Coal, ~Sand, '
PL='P5.plant(Du.f_t(f), Du.f_l(f), c, d)'
PAST='Dy.Past{b0, c0, z, lag, gc, gs}'
ST='Bs.state(x, todo, l, l2)'
def side(i, w, st, x='x', l=None, o=None):
    n,p,k,g = [('n','p','40n','gc'),('b','q','20n','gs')][i]
    l = l or ['l','l2'][i]; o = o or ['dc','ds'][i]
    return f'Ri.Side(owed, Nat.mul(m, {k}), {n}, {p}, Dy.x_{g}({x}), {l}, {o}, S.seen({w}, {i}n, {PL}, {st}))'
def side_args(i, w, st):
    n,p,k,g = [('n','p','40n','gc'),('b','q','20n','gs')][i]
    return f'owed, Nat.mul(m, {k}), {n}, {p}, Dy.x_{g}(x), {["l","l2"][i]}, {["dc","ds"][i]}, S.seen({w}, {i}n, {PL}, {st})'
NUM='+f: Du.Fix, +m: Nat, +owed: Nat, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +x: Dy.Past, +todo: +List<Nat>, +l: Nat, +dc: Nat, +l2: Nat, +ds: Nat, +c: R.Rate, +d: R.Rate'
NA='f, m, owed, n, p, b, q, x, todo, l, dc, l2, ds, c, d'
HO=f'+ho: Holds({K}f, m, owed, x, todo, l2)'
AIM='Aim{f, m, owed, n, p, b, q}'
MIND='Mind{x, todo, l, dc, l2, ds, c, d}'
aft=lambda h: f'S.after({PL}, {h}, {ST})'
def settled(i,h,rest):
    n,p,o=[('n','p','dc'),('b','q','ds')][i]
    return f'Ri.Settled({n}, {p}, Ri.bit({h}, {i}n), {o}, S.nth_nat(S.levels_of({aft(h)}), {i}n), S.seen({rest}, {i}n, {PL}, {aft(h)}))'
def settled_args(i,h,rest):
    n,p,o=[('n','p','dc'),('b','q','ds')][i]
    return f'{n}, {p}, Ri.bit({h}, {i}n), {o}, S.nth_nat(S.levels_of({aft(h)}), {i}n), S.seen({rest}, {i}n, {PL}, {aft(h)})'
CL=lambda nx,w,o: f'Bs.Closed({K}f, m, owed, x, Ri.bit(h, 0n), Ri.bit(h, 1n), n, p, dc, b, q, ds, {nx}, {w}, {o})'
FED=lambda h: f'S.fed({PL}, {h}, {ST})'
BOOK=f'''+n1: T.Le(n, p), +n2: T.Le(b, q), +u1: T.Le(Nat.mul(owed, 1n+p), Nat.mul(Nat.mul(m, 40n), n)), +u2: T.Le(Nat.mul(owed, 1n+q), Nat.mul(Nat.mul(m, 20n), b)), +v1: Arr.Covered(Dy.x_gc(x), Nat.mul(m, 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Dy.x_gs(x), Nat.mul(m, 20n), 1n+q, Nat.add(Nat.mul(l2, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q)'''
BA='n1, n2, u1, u2, v1, v2, w1, w2'
def owed(i, v, b=None):
    n,p,o=[('n','p','dc'),('b','q','ds')][i]
    return f'S.owed(Nat.is_le(5n, {v}), R.Rate{{{n}, {p}}}, {b or f"Ri.bit(h, {i}n)"}, {o})'
low=lambda i,z: f'T.Le({owed(i, f"S.nth_nat(S.levels_of(B.live_state(B.step({z}))), {i}n)")}, {"pq"[i]})'
LIVE='B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), '+ST+'}'
def sided(i):
    n,p,k,g=[('n','p','40n','gc'),('b','q','20n','gs')][i]
    lv=['j','j2'][i]
    o=owed(i,lv)
    return f'''side_as({i}n, f, c, d, rest, {aft('h')}, Bs.state(y, todo2, j, j2), e, owed, Nat.mul(m, {k}), {n}, {p}, Dy.x_{g}(y), {lv}, {o},
        Ri.side_next(owed, Nat.mul(m, {k}), {n}, {p}, Dy.x_{g}(y), {lv}, Ri.bit(h, {i}n), {["dc","ds"][i]}, S.nth_nat(S.levels_of({aft('h')}), {i}n), S.seen(rest, {i}n, {PL}, {aft('h')}),
          level_at({i}n, {aft('h')}, y, todo2, j, j2, e, {lv}, {{==}}), {["n1, u1, cv, set1","n2, u2, cw, set2"][i]}))'''
def level_proof(i): return f'level_{i}(y, todo2, j, j2)'
STEP=lambda w: f'''Step({K}Du.f_t(f), {AIM}, {MIND}, Ri.Ride{{{w}, {PL}, {ST}}}'''
def step(w,h,rest): return STEP(w)+f''', Ri.Ride{{{rest}, {PL}, {aft(h)}}}, labour(Du.f_t(f), {FED(h)}), B.silicon({FED(h)}))'''
def parts(w):
    out=[]
    for a in 'ab': out+= [f'Ri.side_{a}({side_args(i,w,ST)}, s{i+1})' for i in (0,1)]
    out+= [f'Ri.side_c({side_args(i,w,ST)}, s{i+1})' for i in (0,1)]
    out+= [f'Ri.side_d({side_args(i,w,ST)}, s{i+1})' for i in (0,1)]
    return ',\n        '.join(out)
def nil_set(i):
    n,p,o=[('n','p','dc'),('b','q','ds')][i]
    v=f'S.nth_nat(S.levels_of({aft("Ri.both_come()")}), {i}n)'
    return f'''M.joined(Nat.is_le({owed(i,v,'True{}')}, {p}), True{{}}, Ri.come_owes(Nat.is_le(5n, {v}), {n}, {p}, {o}, Ri.side_a({side_args(i,'Nil{}',ST)}, s{i+1}), Ri.side_d({side_args(i,'Nil{}',ST)}, s{i+1})), {{==}})'''
OUT=f'''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Behind.bend as H
import ./Blocks.bend as B
import ./FiveBoard.bend as P5
import ./FiveBooks.bend as Bs
import ./FiveDays.bend as Dy
import ./FiveDusk.bend as Du
import ./FiveFacts.bend as Ff
import ./FiveOpened.bend as Op
import ./FiveSeam.bend as Se
import ./FiveState.bend as F
import ./FiveTick.bend as Tk
import ./FiveWalk.bend as Wa
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Stock.bend as St
import ./ThreeRide.bend as Ri
import ./Timing.bend as T

# The print with five smelters for as long as any arrivals go on: from one tick
# (FiveOpened) to all ticks, as model/ThreeRide.bend does for three smelters.
# Written by explore/three/gen/ride5.py. Coal and Sand: the two halves of the
# invariant, with what they have to show (FiveSeam).

def labour(+t: M.Timing, +z: B.Live) -> Nat:
  T.between(t, L.dial(z), L.dial(B.step(z)))

def fed_is(h: S.Haul, +f: Du.Fix, +s: B.State, +c: R.Rate, +d: R.Rate) -> {{B.Live{{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), s}} == S.fed({PL}, h, s) : B.Live}}:
  match h:
    case S.Haul{{Nil{{}}}}:
      {{==}}
    case S.Haul{{Con{{b, Nil{{}}}}}}:
      {{==}}
    case S.Haul{{Con{{b, Con{{b2, r}}}}}}:
      {{==}}

# ---- What holds between two ticks ----

# n / (1 + p) coal and b / (1 + q) sand are guaranteed a tick, owed / m steps asked.
type Aim is Data:
  Aim{{f: Du.Fix, m: Nat, owed: Nat, n: Nat, p: Nat, b: Nat, q: Nat}}

# x: the print, todo: its order, l and l2: the coal and the sand that wait, dc
# and ds: the debts, c and d: the rates the print is built for.
type Mind is Data:
  Mind{{x: Dy.Past, todo: +List<Nat>, l: Nat, dc: Nat, l2: Nat, ds: Nat, c: R.Rate, d: R.Rate}}

def Holds({C2}+f: Du.Fix, +m: Nat, +owed: Nat, +x: Dy.Past, +todo: +List<Nat>, +l2: Nat) -> Data:
  M.Both(Du.Firm(f), M.Both(T.Le(1n, m), M.Both(T.Le(owed, Nat.mul(5n, m)), M.Both(Bs.dawn(f, x, todo), M.Both(T.Le(l2, 5n), Dy.Kept({K}f, m, owed, x))))))

def Inv({C2}+t: M.Timing, a: Aim, g: Mind, r: Ri.Ride) -> Data:
  match a g r:
    case Aim{{+f, +m, +owed, +n, +p, +b, +q}} Mind{{+x, +todo, +l, +dc, +l2, +ds, +c, +d}} Ri.Ride{{+w, +pl, +s}}:
      M.Both({{Du.f_t(f) == t : M.Timing}}, M.Both({{{PL} == pl : B.Plant}}, M.Both({{{ST} == s : B.State}}, M.Both(Holds({K}f, m, owed, x, todo, l2),
        M.Both({side(0,'w',ST)},
          {side(1,'w',ST)})))))

def part(a: Aim) -> Nat:
  match a:
    case Aim{{f, m, owed, n, p, b, q}}:
      m

def owes(a: Aim) -> Nat:
  match a:
    case Aim{{f, m, owed, n, p, b, q}}:
      owed

def past_of(g: Mind) -> Dy.Past:
  match g:
    case Mind{{x, todo, l, dc, l2, ds, c, d}}:
      x

def lag_on(+g: Mind) -> Nat:
  Dy.x_lag(past_of(g))

def held_on(+g: Mind) -> Nat:
  Dy.held(Dy.x_z(past_of(g)))

# A tick from r to y with w steps of work, in which o silicon leaves.
def Step({C2}+t: M.Timing, +a: Aim, +g: Mind, +r: Ri.Ride, +y: Ri.Ride, +w: Nat, +o: Nat) -> Data:
  Sigma<&2, &2, Mind, +h => M.Both(Inv({K}t, a, h, y), M.Both(T.Le(Nat.add(lag_on(g), owes(a)), Nat.add(lag_on(h), Nat.mul(part(a), w))),
    Dy.Nom(t, Nat.add(w, held_on(g)), Nat.add(Nat.mul(40n, o), held_on(h)))))>

# ---- One tick with any arrivals ----

def side_as(+i: Nat, +f: Du.Fix, +c: R.Rate, +d: R.Rate, +w: +List<S.Haul>, +s: B.State, +z: B.State, +e: {{s == z : B.State}}, +owed: Nat, +k: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +o: Nat, +h: Ri.Side(owed, k, n, p, g, l, o, S.seen(w, i, {PL}, s))) -> Ri.Side(owed, k, n, p, g, l, o, S.seen(w, i, {PL}, z)):
  %e : Ri.Side(owed, k, n, p, g, l, o, S.seen(w, i, {PL}, _))
  h

def level_first(y: Dy.Past, +todo: +List<Nat>, +l: Nat, +m: Nat) -> {{S.nth_nat(S.levels_of(Bs.state(y, todo, l, m)), 0n) == l : Nat}}:
  match y:
    case Dy.Past{{b, c, z, lag, gc, gs}}:
      {{==}}

def level_second(y: Dy.Past, +todo: +List<Nat>, +l: Nat, +m: Nat) -> {{S.nth_nat(S.levels_of(Bs.state(y, todo, l, m)), 1n) == m : Nat}}:
  match y:
    case Dy.Past{{b, c, z, lag, gc, gs}}:
      {{==}}

def level_at(+i: Nat, +s: B.State, +y: Dy.Past, +todo: +List<Nat>, +l: Nat, +m: Nat, +e: {{s == Bs.state(y, todo, l, m) : B.State}}, +v: Nat, +h: {{S.nth_nat(S.levels_of(Bs.state(y, todo, l, m)), i) == v : Nat}}) -> {{S.nth_nat(S.levels_of(s), i) == v : Nat}}:
  %Equal.sym(B.State, s, Bs.state(y, todo, l, m), e) : {{S.nth_nat(S.levels_of(_), i) == v : Nat}}
  h

def step_new({C2}{NUM}, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), {BOOK},
  +set1: {settled(0,'h','rest')}, +set2: {settled(1,'h','rest')}, go: {CL(aft('h'), f'labour(Du.f_t(f), {FED("h")})', f'B.silicon({FED("h")})')}) ->
    {step('w','h','rest')}:
  (+y, g1) = go
  (+todo2, g2) = g1
  (+j, g3) = g2
  (+j2, g4) = g3
  (+e, g5) = g4
  (dn, g6) = g5
  (jm, g7) = g6
  (sp, g8) = g7
  (ke, (la, no)) = sp
  (+cv, cw) = g8
  (Mind{{y, todo2, j, {owed(0,'j')}, j2, {owed(1,'j2')}, c, d}},
    (({{==}}, ({{==}}, (Equal.sym(B.State, {aft('h')}, Bs.state(y, todo2, j, j2), e), ((fm, (one, (few, (dn, (jm, ke))))),
      ({sided(0)},
       {sided(1)}))))), (la, no)))

def ready_at({TT}+f: Du.Fix, +m: Nat, +owed: Nat, +x: Dy.Past, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +ke: Dy.Kept({K}f, m, owed, x), +h: Se.Feed, +fed: Dy.FedOf(f, m, owed, x, h)) -> Wa.Both_hold({K}Dy.begun(f, m, owed, x, h)):
  Dy.ready({K}~cs, ~ss, ~ct, ~st, f, m, owed, x, h, fm, one, few, fed, ke)

# The tick itself, with the print taken apart.
def tick_at({T}{NUM.replace('+x: Dy.Past','x: Dy.Past')}, +h: S.Haul, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +dn: Bs.dawn(f, x, todo), +hm: T.Le(l2, 5n), +ke: Dy.Kept({K}f, m, owed, x), {BOOK},
  +k1: {low(0,LIVE)}, +k2: {low(1,LIVE)}) ->
    {CL(f'B.live_state(B.step({LIVE}))', f'labour(Du.f_t(f), {LIVE})', f'B.silicon({LIVE})')}:
  match x:
    case Dy.Past{{+b0, +c0, +z, +lag, +gc, +gs}}:
      Op.opened(~Coal, ~Sand, ~Fine, ~cv, ~sv, f, m, owed, b0, c0, z, lag, gc, gs, todo, l, l2, Ri.bit(h, 0n), Ri.bit(h, 1n), n, p, dc, b, q, ds, fm, one, few, clock_low(f, b0, c0, z, todo, dn), Tk.facts_of(f, b0, c0, z, todo, dn), u1, u2, v1, v2, w1, w2,
        B.tick(Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Tk.state(b0, c0, z, todo, l, l2)), {{==}}, +y => +fed => ready_at({TR}f, m, owed, {PAST}, fm, one, few, ke, y, fed), k1, k2,
        Tk.day(f, b0, c0, z, todo, l, l2, Ri.bit(h, 0n), Ri.bit(h, 1n), fm, dn, hm))

def step_live({T}{NUM}, +h: S.Haul, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +dn: Bs.dawn(f, x, todo), +hm: T.Le(l2, 5n), +ke: Dy.Kept({K}f, m, owed, x), {BOOK},
  +z: B.Live, +ez: {{{LIVE} == z : B.Live}}, +o1: {low(0,'z')}, +o2: {low(1,'z')}) ->
    {CL('B.live_state(B.step(z))','labour(Du.f_t(f), z)','B.silicon(z)')}:
  +k1 = {{(%Equal.sym(B.Live, {LIVE}, z, ez) : {low(0,'_')}
    o1) : {low(0,LIVE)}}}
  +k2 = {{(%Equal.sym(B.Live, {LIVE}, z, ez) : {low(1,'_')}
    o2) : {low(1,LIVE)}}}
  %ez : {CL('B.live_state(B.step(_))','labour(Du.f_t(f), _)','B.silicon(_)')}
  tick_at({TA}{NA}, h, fm, one, few, dn, hm, ke, {BA}, k1, k2)

# h: what comes, rest: what comes after it.
def step_any({T}{NUM}, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, ho: Holds({K}f, m, owed, x, todo, l2), {BOOK},
  +set1: {settled(0,'h','rest')}, +set2: {settled(1,'h','rest')}) ->
    {step('w','h','rest')}:
  (+fm, h1) = ho
  (+one, h2) = h1
  (+few, h3) = h2
  (dn, h4) = h3
  (hm, ke) = h4
  step_new({K}{NA}, h, rest, w, fm, one, few, {BA}, set1, set2,
    step_live({TA}{NA}, h, fm, one, few, dn, hm, ke, {BA}, {FED('h')}, fed_is(h, f, {ST}, c, d), Ri.settled_low({settled_args(0,'h','rest')}, set1), Ri.settled_low({settled_args(1,'h','rest')}, set2)))

def ride_on({T}w: +List<S.Haul>, {NUM}, +ho: Holds({K}f, m, owed, x, todo, l2), +s1: {side(0,'w',ST)}, +s2: {side(1,'w',ST)}) ->
    {STEP('w')}, Ri.next(Ri.Ride{{w, {PL}, {ST}}}), labour(Du.f_t(f), Ri.now(Ri.Ride{{w, {PL}, {ST}}})), B.silicon(Ri.now(Ri.Ride{{w, {PL}, {ST}}}))):
  match w:
    case Nil{{}}:
      step_any({TA}{NA}, Ri.both_come(), Nil{{}}, Nil{{}}, ho, {parts('Nil{}')},
        {nil_set(0)},
        {nil_set(1)})
    case Con{{+h, +r}}:
      step_any({TA}{NA}, h, r, h <> r, ho, {parts('h <> r')},
        Ri.side_e({side_args(0,'h <> r',ST)}, s1), Ri.side_e({side_args(1,'h <> r',ST)}, s2))

law ride:
  for ~Coal: Se.Spot -> Data
  for ~Sand: Se.Spot -> Data
  for ~Fine: Ff.Ev -> Se.Spot -> Data
  for ~cs: Se.Starts(~Coal)
  for ~ss: Se.Starts(~Sand)
  for ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine)
  for ~sv: Se.SandVisits(~Sand, ~Fine)
  for ~ct: Se.Turns(~Coal)
  for ~st: Se.Turns(~Sand)
  for +t: M.Timing
  for a: Aim
  for g: Mind
  for r: Ri.Ride
  for i: Inv({K}t, a, g, r)
  Step({K}t, a, g, r, Ri.next(r), labour(t, Ri.now(r)), B.silicon(Ri.now(r)))
'''
G=lambda t,pl,s: f'Step({K}{t}, {AIM}, {MIND}, Ri.Ride{{w, {pl}, {s}}}, Ri.next(Ri.Ride{{w, {pl}, {s}}}), labour({t}, Ri.now(Ri.Ride{{w, {pl}, {s}}})), B.silicon(Ri.now(Ri.Ride{{w, {pl}, {s}}})))'
OUT+=f'''
def ride(Coal, Sand, Fine, cs, ss, cv, sv, ct, st, t, a, g, r, i):
  match a g r:
    case Aim{{+f, +m, +owed, +n, +p, +b, +q}} Mind{{+x, +todo, +l, +dc, +l2, +ds, +c, +d}} Ri.Ride{{+w, +pl, +s}}:
      (et, i1) = i
      (ep, i2) = i1
      (es, i3) = i2
      (ho, i4) = i3
      (s1, s2) = i4
      %et : {G('_','pl','s')}
      %ep : {G('Du.f_t(f)','_','s')}
      %es : {G('Du.f_t(f)',PL,'_')}
      ride_on({TA}w, {NA}, ho, s1, s2)
'''
OUT=OUT.replace('level_at(0n,','level_at(0n,').replace("e, j, {==})","e, j, level_first(y, todo2, j, j2))").replace("e, j2, {==})","e, j2, level_second(y, todo2, j, j2))")
OUT=OUT.replace('# The tick itself, with','''def clock_low(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, dn: Du.Dawn(f, b, c, z, todo)) -> T.Le(c, 19n):
  (h, q) = dn
  h

# The tick itself, with''')
import re
A2='~plain, ~plain, ~plain2, ~plain_s, ~plain_s, ~plain_cv, ~plain_sv, ~plain_t, ~plain_t, '
OUT+=f'''
# ---- With halves that say nothing ----
#
# The kernel looks at a law with ~ only where it is used. So the ride is used
# here once, with halves that say nothing at all.

def plain(x: Se.Spot) -> Data:
  Unit

def plain2(ev: Ff.Ev, x: Se.Spot) -> Data:
  Unit

def plain_s(+f: Du.Fix, +m: Nat, +owed: Nat, +h: Se.Feed, +p: Se.Par(Se.begun(f, m, owed, F.Cold{{}}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)), +fed: Se.Fed(f, m, owed, F.Cold{{}}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h)) -> plain(Se.begun(f, m, owed, F.Cold{{}}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)):
  Unit{{}}

def plain_cv(+x: Se.Spot, +ev: Ff.Ev, +p: Se.Par(x), +c: plain(x), +s: plain(x), +v: Se.Visit(ev, x)) -> M.Both(plain(Se.visited(ev, x)), plain2(ev, x)):
  (Unit{{}}, Unit{{}})

def plain_sv(+x: Se.Spot, +ev: Ff.Ev, +p: Se.Par(x), +s: plain(x), +v: Se.Visit(ev, x), +g: plain2(ev, x)) -> plain(Se.visited(ev, x)):
  Unit{{}}

def plain_t(+x: Se.Spot, +h: Se.Feed, +p: Se.Par(x), +i: plain(x), +t: Se.Turn(x, h)) -> plain(Se.turned(x, h)):
  Unit{{}}

def ride_plain(+t: M.Timing, +a: Aim, +g: Mind, +r: Ri.Ride, +i: Inv(~plain, ~plain, t, a, g, r)) -> Step(~plain, ~plain, t, a, g, r, Ri.next(r), labour(t, Ri.now(r)), B.silicon(Ri.now(r))):
  ride({A2}t, a, g, r, i)
'''
OUT=OUT.replace('import ./FiveOpened','import ./FiveNew.bend as Nw\nimport ./FiveOpened')
open('model/FiveRide.bend','w').write(OUT)
