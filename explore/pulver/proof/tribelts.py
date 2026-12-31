"""Writes triSand.src: the turns of the conveyors 5 and 8 of PulvTri, which take the sand away: python3 tribelts.py > triSand.src"""
HELP = r'''
# ---- A belt's turn ends, c: it falls asleep ----

def put(c: Bool, +i: Nat, +done: +List<Nat>) -> +List<Nat>:
  match c:
    case True{}:
      done
    case False{}:
      i <> done

def left(c: Bool, +rest: +List<Nat>) -> +List<Nat>:
  match c:
    case True{}:
      M.swap(rest)
    case False{}:
      rest

def less(c: Bool, +q: Nat) -> Nat:
  match c:
    case True{}:
      q
    case False{}:
      A.pred(q)

def sub_none(c: Nat) -> {Nat.sub(c, 0n) == c : Nat}:
  match c:
    case 0n:
      {==}
    case 1n+k:
      {==}

def sub_pred(q: Nat) -> {Nat.sub(q, 1n) == A.pred(q) : Nat}:
  match q:
    case 0n:
      {==}
    case 1n+c:
      sub_none(c)

def less_low(c: Bool, +q: Nat) -> T.Le(A.pred(q), less(c, q)):
  match c:
    case True{}:
      Mi.pred_le(q)
    case False{}:
      A.le_refl(A.pred(q))

def duo_roll(c: Bool, +s: Pa.Kept, +w: Nat, +x: Nat, +q: Nat, +f: Nat, +h: Nat, +z: Nat, d: Pa.Duo(s, w, x, q, f, h, 1n, z)) -> Pa.Duo(s, w, x, less(c, q), f, h, M.ones(c), z):
  match c:
    case True{}:
      d
    case False{}:
      Pa.pair_roll(s, w, x, q, f, h, z, d)

def nap_of_ride(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, +q: Nat, r: Ro.Riding(rs, b, low, nap, q)) -> M.Both(Ro.Napped(b, nap), Ro.Drowsy(nap, low)):
  (n, (n2, k)) = r
  (n, n2)

def ride_with(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, +q: Nat, n: M.Both(Ro.Napped(b, nap), Ro.Drowsy(nap, low)), k: Ta.K(rs, b, low, q)) -> Ro.Riding(rs, b, low, nap, q):
  (n1, n2) = n
  (n1, (n2, k))

def ride_roll(+c: Bool, +rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, +q: Nat, +r: Ro.Riding(rs, b, low, nap, Nat.sub(q, 1n))) -> Ro.Riding(rs, b, low, nap, less(c, q)):
  ride_with(rs, b, low, nap, less(c, q), nap_of_ride(rs, b, low, nap, Nat.sub(q, 1n), r), Ta.k_more(rs, b, low, Nat.sub(q, 1n), less(c, q), Mi.known(rs, b, low, nap, Nat.sub(q, 1n), r), (%Equal.sym(Nat, Nat.sub(q, 1n), A.pred(q), sub_pred(q)) : T.Le(_, less(c, q)); less_low(c, q))))

# Nothing is refused where everything is taken.
def not_stuck(stuck: Bool, +rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, +q: Nat, +most: Nat, +can: Co.may(stuck, False{}), r: Ro.Riding(rs, b, low, nap, Co.shut_for(stuck, q, most))) -> Ro.Riding(rs, b, low, nap, q):
  match stuck:
    case True{}:
      Empty.absurd(Ro.Riding(rs, b, low, nap, q), M.clash(can))
    case False{}:
      r

# A belt with an item doesn't fall asleep.
def dock_nap(b: Li.Pos, +sp: U32, +low: U32, +nap: Nat, +n: Nat, +w: Nat, +f: Nat, +h: Nat, +d: Do.Dock(b, sp, low, nap, n, w, f, h)) -> Ro.Napped(b, nap):
  match b:
    case Li.P0{}:
      Unit{}
    case Li.P1{p}:
      (z, more) = d
      z
    case Li.P2{p, q}:
      Empty.absurd(Ro.Napped(Li.P2{p, q}, nap), M.clash(d))
    case Li.P3{p, q, r}:
      Empty.absurd(Ro.Napped(Li.P3{p, q, r}, nap), M.clash(d))

def awake_one(+nap: Nat, +z: {nap == 0n : Nat}, +now: {Nat.is_eq(nap, 60n) == True{} : Bool}) -> Empty:
  M.clash((%z : {Nat.is_eq(_, 60n) == True{} : Bool}; now))

def dock_rest(c: Bool, b: Li.Pos, +sp: U32, +low: U32, +nap: Nat, +n: Nat, +w: Nat, +f: Nat, +now: {Nat.is_eq(nap, 60n) == c : Bool}, +d: Do.Dock(b, sp, low, nap, n, w, f, 0n)) -> Do.Dock(b, sp, low, nap, n, w, f, M.ones(c)):
  match c b:
    case False{} b:
      d
    case True{} Li.P0{}:
      d
    case True{} Li.P1{p}:
      (z, more) = d
      Empty.absurd(Do.Dock(Li.P1{p}, sp, low, nap, n, w, f, 1n), awake_one(nap, z, now))
    case True{} Li.P2{p, q}:
      d
    case True{} Li.P3{p, q, r}:
      d

#: cx = Li.count(x)
#: c2 = Li.count(b2)
#: go = M.ones(gone)
#: ma = made
#for I=8; L=(cx + o) + kept; R=(c2 + o) + kept | I=5; L=(o + cx) + kept; R=(o + c2) + kept
def sold_more<I>(+gone: Bool, +sold: Nat, +was: Nat, +x: Li.Pos, +b2: Li.Pos, +o: Nat, +kept: Nat, +made: Nat, +cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, h: @le{made <= (sold + was) + (<L>)}) -> @le{made <= ((go + sold) + was) + (<R>)}:
  @lin{made <= ((go + sold) + was) + (<R>) | made <= (sold + was) + (<L>) : h | cx <= c2 + go : A.le_of_eq(Li.count(x), Nat.add(Li.count(b2), M.ones(gone)), Equal.sym(Nat, Nat.add(Li.count(b2), M.ones(gone)), Li.count(x), cnt))}

#end
'''
o = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriDock.bend as Do
import ./PulvTriMill.bend as Mi
import ./PulvTriOrder.bend as On
import ./PulvTriState.bend as Fs
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T
#include tristate.inc

# A turn of each of the two conveyors that take the sand away, in the 7x1 of PulvTri.
# Written by explore/pulver/proof/tribelts.py and pre.py, after PulvManySand of claude/bend2-pulver2.
''' + HELP
J = ', '.join
UU = ['u0', 'u1', 'u2', 'u4', 'u5', 'u7', 'u8']
for I, X, sink in ((8, 'bs', 10), (5, 'bc', 11)):
    MIS = '+m0: Mill, +m1: Mill, +m2: Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: Lift, +bi: Band, '
    mis = 'm0, m1, m2, ks, fs, lf, bi, '
    oth = 'bc' if I == 8 else 'bs'
    MIS += f'+{oth}: Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>'
    mis += f'{oth}, nb, sold, done, rest'
    C = lambda b: 'm0, m1, m2, ks, fs, lf, ' + (f'bc, bi, {b}' if I == 8 else f'{b}, bi, bs') + ', nb'
    us = [u for u in UU if u != f'u{I}']
    GH = '+r0: Run, +r1: Run, +r2: Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, ' + J(f'+{u}: Nat' for u in us)
    gh = 'r0, r1, r2, d, e, v, qs, qc, ' + J(us)
    U = lambda y: J(y if u == f'u{I}' else u for u in UU)
    B0, B2 = 'Band{x, low, nap}', 'Band{b2, low2, nap2}'
    NAP = lambda n: J(n if k == I else f'nap_of({b})' for k, b in ((5, 'bc'), (7, 'bi'), (8, 'bs')))
    W = f'work({C(B0)}, done, rest, sold)'
    V = f'work({C(B0)}, done, rest, 1n+sold)'
    BEL = 'Ro.belt(0n, b2, low2, nap2)'
    AFT = f'Co.after(gone, {W}, {V})'
    ST2 = f'St{{{C(B2)}, Nat.add(M.ones(gone), sold)}}'
    c_ = 'Nat.is_eq(nap2, 60n)'
    MOKS = J(f'+k{i}: Mok(t, u{i}, h{i}, o{i}, m{i}, r{i})' for i in range(3))
    SAND = 'Sand(rb, z, ks, w_of(r0), w_of(r1), qs, u0, u1, u8, bs)'
    DOCK = 'Dock5(bc, s2, qc, w_of(r2), u2, u5)'
    OTH = DOCK if I == 8 else SAND
    SCR = 'Scrap(ra, sp, t, B.warm_of(tk), k, g, l, base, a_of(m0), a_of(m1), a_of(m2), w_of(r0), w_of(r1), w_of(r2), sum3(u0, u1, u2), sum3(Nat.add(y_of(r0), h0), Nat.add(y_of(r1), h1), Nat.add(y_of(r2), h2)), d, e, v, u4, u7, bi, lf)'
    MADE = 'sum3(made_of(r0), made_of(r1), made_of(r2))'
    SUM = f'Sum(was, sold, {MADE}, {B0 if I == 8 else "bs"}, {B0 if I == 5 else "bc"}, ks)'
    KEEP = f'{MOKS}, +other: {OTH}, +scrap: {SCR}'
    keep = 'k0, k1, k2, other, scrap'
    CNT = '+cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}'
    CN, DK = CNT[6:], 'Do.Dock(b2, s2, low2, nap2, n2, w_of(r2), u2, 0n)'
    LANE = f'B.Lane{{{I}n, Some{{{sink}n}}, Game.South{{}}}}'
    UPD = f'G.update(Some{{G.Track{{s2, False{{}}, Game.South{{}}, Some{{{sink}n}}, False{{}}}}}}, Ro.belt(0n, x, low, nap), $Parts, tk, {I}n, {W})'
    P = '+x: Li.Pos, +low: U32, +nap: Nat'
    Q = '+gone: Bool, +b2: Li.Pos, +low2: U32, +nap2: Nat'
    ORD0 = lambda y: f'Or.Ord(1n+f, done, Con{{{I}n, rest}}, {U(y)}, {NAP("nap")})'
    if I == 8:
        QN = 'less(c, qs), qc'
        THIS = 'duo: Pa.Duo(ks, w_of(r0), w_of(r1), qs, u0, u1, 1n, z), ride: Ro.Riding(rb, b2, low2, nap2, Nat.sub(qs, 1n))'
        mine = f'((%Equal.sym(Bool, {c_}, c, now) : Pa.Duo(ks, w_of(r0), w_of(r1), less(c, qs), u0, u1, M.ones(_), z); duo_roll(c, ks, w_of(r0), w_of(r1), qs, u0, u1, z, duo)), ride_roll(c, rb, b2, low2, nap2, qs, ride))'
        two = f'{mine}, (other'
        INP = 'Pa.Duo(ks, w_of(r0), w_of(r1), qs, u0, u1, 1n, z)'
        ROL = f'Ro.Rolled($Parts, tk, {LANE}, {W}, {V}, True{{}}, rb, s2, 35n, 12n, 0n, x, qs, r)'
        FIX, fix = '+road: Mb.Road(rb, s2, 35n, 12n), +clear: Ro.Clear(rb)', 'road, clear'
        THIS0 = f'M.Both(Pa.Duo(ks, w_of(r0), w_of(r1), qs, u0, u1, flag(u, {B0}), z), Ro.Riding(rb, x, low, nap, qs))'
        inp = 'Pa.Duo(ks, w_of(r0), w_of(r1), qs, u0, u1, {}, z)'
        OPEN = '(this, +ride) = this0'
        TURN = f'Ro.belt_turn(x, $Parts, tk, {LANE}, {W}, {V}, True{{}}, rb, s2, 35n, 12n, 0n, low, nap, qs, road, clear, ride, {{==}})'
        N2, n2 = '', ''
    else:
        QN = 'qs, n2'
        THIS = 'ride: Do.Dock(b2, s2, low2, nap2, n2, w_of(r2), u2, M.ones(c))'
        mine = f'((%Equal.sym(Bool, {c_}, c, now) : Do.Dock(b2, s2, low2, nap2, n2, w_of(r2), u2, M.ones(_)); ride), nap5)'
        THIS += ', +nap5: Ro.Napped(b2, nap2)'
        two = f'other, ({mine}'
        INP = 'Do.Dock(x, s2, low, nap, qc, w_of(r2), u2, 1n)'
        ROL = f'Do.Docked($Parts, tk, {LANE}, {W}, {V}, s2, 0n, x, w_of(r2), u2, r)'
        FIX, fix = '', ''
        THIS0 = f'Dock5({B0}, s2, qc, w_of(r2), u2, u)'
        inp = 'Do.Dock(x, s2, low, nap, qc, w_of(r2), u2, {})'
        OPEN = '(this, n0) = this0'
        TURN = None
        N2, n2 = ', +n2: Nat', ', n2'
    o += f'''
# ---- Belt {I} ----

def work{I}(gone: Bool, c: Bool, $Con, {MIS}, {P}, +b2: Li.Pos, +low2: U32, +nap2: Nat) -> {{G.requeue(c, {BEL}, {I}n, {AFT}) == whole({ST2}, put(c, {I}n, done), left(c, rest)) : G.Work}}:
  match gone c:
''' + ''.join(f'    case {a} {b}:\n      {{==}}\n' for a in ('True{}', 'False{}') for b in ('True{}', 'False{}')) + f'''
def ord{I}(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {J(f"+{u}: Nat" for u in UU)}, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.After{I}(c, f, done, rest, {J(UU)}, n5, n7, n8)) -> Or.Ord(f, put(c, {I}n, done), left(c, rest), {U("0n")}, n5, n7, n8):
  match c:
    case True{{}}:
      h
    case False{{}}:
      h

def end{I}(+c: Bool, $Con, +f: Nat, {MIS}, {GH}, {P}, {Q}{N2}, +now: {{{c_} == c : Bool}}, +ordn: Or.Ord(f, put(c, {I}n, done), left(c, rest), {U("0n")}, {NAP("nap2")}), {KEEP}, {THIS}, {CNT}, +sum: {SUM}) -> Fine($con, f, G.settle({I}n, G.Moved{{{BEL}, {AFT}}})):
  %Equal.sym(Bool, {c_}, c, now) : Fine($con, f, G.requeue(_, {BEL}, {I}n, {AFT}))
  %Equal.sym(G.Work, G.requeue(c, {BEL}, {I}n, {AFT}), whole({ST2}, put(c, {I}n, done), left(c, rest)), work{I}(gone, c, $con, {mis}, x, low, nap, b2, low2, nap2)) : Fine($con, f, _)
  ({ST2}, (Gh{{r0, r1, r2, d, e, v, {QN}, {U("0n")}}}, (left(c, rest), (put(c, {I}n, done), ({{==}}, (ordn, (k0, (k1, (k2, ({two}, (scrap, sold_more{I}(gone, sold, was, x, b2, count_of({oth}), pair_keeps(ks), {MADE}, cnt, sum)))))))))))))

def fin{I}($Con, +f: Nat, {MIS}, {GH}, {P}, +r: G.Moved, +was9: {{Nat.is_eq(nap, 60n) == False{{}} : Bool}}, +ord: {ORD0("1n")}, {KEEP}, this: {INP}, +sum: {SUM}, rolled: {ROL}) -> Fine($con, f, G.settle({I}n, r)):
  (+b2, x1) = rolled
  (+low2, x2) = x1
  (+nap2, x3) = x2
  (+gone, x4) = x3
'''
    ordp = f'ord{I}({c_}, f, done, rest, {U("0n")}, {NAP("nap2")}, Or.ord_belt{I}({c_}, f, done, rest, {U("0n")}, {NAP("nap")}, nap2, was9, {{==}}, ord))'
    sym = f'  %Equal.sym(G.Moved, r, G.Moved{{{BEL}, {AFT}}}, its) : Fine($con, f, G.settle({I}n, _))\n'
    if I == 8:
        o += f'''  (+stuck, x5) = x4
  (its, (can, (+jam, (+cnt, (held, ride))))) = x5
{sym}  end8({c_}, $con, f, {mis}, {gh}, x, low, nap, gone, b2, low2, nap2, {{==}}, {ordp}, {keep}, this, not_stuck(stuck, rb, b2, low2, nap2, Nat.sub(qs, 1n), 35n, jam, ride), cnt, sum)
'''
    else:
        o += f'''  (+n2, x5) = x4
  (its, both_) = x5
  +both = {{both_ : M.Both({CN}, {DK})}}
{sym}  end5({c_}, $con, f, {mis}, {gh}, x, low, nap, gone, b2, low2, nap2, n2, {{==}}, {ordp}, {keep}, dock_rest({c_}, b2, s2, low2, nap2, n2, w_of(r2), u2, {{==}}, T.second({CN}, {DK}, both)), dock_nap(b2, s2, low2, nap2, n2, w_of(r2), u2, 0n, T.second({CN}, {DK}, both)), T.first({CN}, {DK}, both), sum)
'''
    tr = lambda a: '(%no : ' + inp.format('Nat.add(1n, M.ones(_))') + '; (%one : ' + inp.format('Nat.add(_, M.ones(Nat.is_eq(nap, 60n)))') + f'; {a}))'
    if I == 5:
        THISP = '+this'
        TURN = f'Do.dock_turn(x, $Parts, tk, {LANE}, {W}, {V}, s2, 0n, low, nap, qc, w_of(r2), u2, {{==}}, {tr("this")})'
        OPEN = '(+this, n0) = this0'
    FX = (FIX + ', ') if FIX else ''
    fx = (fix + ', ') if fix else ''
    o += f'''
def go{I}($Con, +f: Nat, {MIS}, {GH}, {P}, +u: Nat, {FX}own: M.Both({{Nat.is_eq(nap, 60n) == False{{}} : Bool}}, {{u == 1n : Nat}}), +ord: {ORD0("u")}, {KEEP}, this0: {THIS0}, +sum: {SUM}) -> Fine($con, f, G.settle({I}n, {UPD})):
  (+no, +one) = own
  {OPEN}
  fin{I}($con, f, {mis}, {gh}, x, low, nap, {UPD}, no, (%one : {ORD0("_")}; ord), {keep}, {tr("this")}, sum,
    {TURN})

def turn{I}($Con, +f: Nat, {MIS}, {GH}, {P}, +u: Nat, {FX}good: Good($con, 1n+f, St{{{C(B0)}, sold}}, Gh{{r0, r1, r2, d, e, v, qs, qc, {U("u")}}}, Con{{{I}n, rest}}, done)) -> Fine($con, f, G.settle({I}n, {UPD})):
  (+ord, (k0, (k1, (k2, (ss, (dk, (sc, su))))))) = good
  go{I}($con, f, {mis}, {gh}, x, low, nap, u, {fx}On.own{I}(1n+f, done, rest, {U("u")}, {NAP("nap")}, ord), ord, k0, k1, k2, {"dk" if I == 8 else "ss"}, sc, {"ss" if I == 8 else "dk"}, su)
'''
print(o, end='')
