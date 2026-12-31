"""Writes the turn of each of the three pulverizers of PulvTri: python3 trimills.py M > triMoveM.src"""
import sys
m = int(sys.argv[1])
o = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriDock.bend as Do
import ./PulvTriMill.bend as Mi
import ./PulvTriOrder.bend as On
import ./PulvTriOut.bend as Ex
import ./PulvTriSolo.bend as So
import ./PulvTriState.bend as Fs
import ./PulvTriTime.bend as Ti
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T
#include tristate.inc
#use Mi: band_if turns_if todo_if flip2

'''
I3 = range(3)
oth = [i for i in I3 if i != m]
nest = lambda xs: ''.join(f'({x}, ' for x in xs[:-1]) + xs[-1] + ')' * (len(xs) - 1)
put = lambda xs, x: [x if i == m else y for i, y in enumerate(xs)]
J = ', '.join
BASE = [f'{{}}{i}' for i in I3]
v = lambda c: [f'{c}{i}' for i in I3]
last = m == 2
X, I, uX, q = ('bc', 5, 'u5', 'qc') if last else ('bs', 8, 'u8', 'qs')
s = 'ks' if m == 0 else 'Pa.flip(ks)'
kt = 'kt' if m == 0 else 'Pa.flip(kt)'
par = 1 - m
mine = 'Mill{a, p, turn}'
new = 'Mill{a2, p2, j}'
bnew = f'band_if(gone, {X})' if not last else 'dock_if(gone, bc)'
belts = lambda b: f'{b}, bi, bs' if last else f'bc, bi, {b}'
ST = lambda mm, kk, b: f'{J(put(v("m"), mm))}, {kk}, fs, lf, {belts(b)}, nb'
XX = f'St{{{ST(mine, "ks", X)}, sold}}'
Xn = f'St{{{ST(new, "ks" if last else kt, bnew)}, sold}}'
R0 = 'Run{w, left, 0n, made}'
Rn = 'Run{w2, left2, y, Nat.add(mk, made)}'
todon = f'todo_if(gone, {X}, {I}n, rest)'
us = put(v('u'), '1n')
un = put(v('u'), '0n')
tail = 'u4, u5, u7, u8'
tailn = f'u4, turns_if(gone, u5, bc), u7, u8' if last else 'u4, u5, u7, turns_if(gone, u8, bs)'
QN = 'shut_if(gone, qc)' if last else 'Co.shut_for(gone, qs, Nat.add(qs, 12n))'
qs_ = lambda x: f'qs, {x}' if last else f'{x}, qc'
Z = lambda r, d, qq, u, t: f'Gh{{{J(put(v("r"), r))}, {d}, e, v, {qs_(qq)}, {J(u)}, {t}}}'
W0 = f'work({ST(mine, "ks", X)}, done, rest, sold)'
MORE = 'Band{Li.P1{M.middle()}, M.one(), 0n}' if last else 'Ex.more(bs)'
V0 = f'work({ST(mine, "ks", MORE)}, done, M.wake(Ex.naps({X}), {I}n, rest), sold)'
GEO = f'$Con, {J(f"+m{i}: Mill" for i in oth)}, +ks: Pa.Kept, +fs: B.Sides, +lf: Lift, +bc: Band, +bi: Band, +bs: Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>'
geo = f'$con, {J(f"m{i}" for i in oth)}, ks, fs, lf, bc, bi, bs, nb, sold, done, rest'
GH = f'{J(f"+r{i}: Run, +u{i}: Nat" for i in oth)}, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat'
gh = f'{J(f"r{i}, u{i}" for i in oth)}, d, e, v, qs, qc, {tail}, f'
OWN = '+a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat'
own = 'a, p, turn, w, left, made'
oven = lambda st, a, p, j: f'So.oven({a}, {p}, {j})' if last else f'Co.oven({st}, {a}, {p}, {j})'
KT = '' if last else '+kt: Pa.Kept, '
kt_ = '' if last else 'kt, '
NEW = f'{KT}+gone: Bool, +j: Nat, +a2: Nat, +p2: U32, +w2: Nat, +left2: Nat, +y: Nat, +mk: Nat'
new_ = f'{kt_}gone, j, a2, p2, w2, left2, y, mk'
MV = f'G.Moved{{{oven("kt", "a2", "p2", "j")}, Co.after(gone, {W0}, {V0})}}'
settle = f'G.settle({m}n, {MV})'
SAME = f', +same: {{Pa.mine(Pa.flip(kt)) == Pa.mine(Pa.flip({s})) : Nat}}'
o += f'''# A turn of pulverizer {m} in the 7x1 of PulvTri keeps all that PulvTriState says of the
# state. Written by explore/pulver/proof/trimills.py and pre.py, after claude/bend2-pulver2.

'''
if last:
    o += '''def dock_if(gone: Bool, +b: Band) -> Band:
  match gone:
    case True{}:
      Band{Li.P1{M.middle()}, M.one(), 0n}
    case False{}:
      b

def nap_more(b: Band) -> {nap_of(Ex.more(b)) == 0n : Nat}:
  match b:
    case Band{x, low, nap}:
      {==}

def nap_same(gone: Bool, +b: Band) -> {nap_of(band_if(gone, b)) == nap_of(dock_if(gone, b)) : Nat}:
  match gone:
    case True{}:
      nap_more(b)
    case False{}:
      {==}

def shut_if(gone: Bool, +q: Nat) -> Nat:
  match gone:
    case True{}:
      15n
    case False{}:
      q

'''
# ---- the work after it
o += f'def work{m}(gone: Bool, {GEO}, +a: Nat, +p: U32, +turn: Nat, {KT}+j: Nat, +a2: Nat, +p2: U32{"" if last else SAME}) -> {{{settle} == whole({Xn}, Con{{{m}n, done}}, {todon}) : G.Work}}:\n  match gone:\n'
for g in ('True{}', 'False{}'):
    b = MORE if g == 'True{}' else X
    td = f'M.wake(Ex.naps({X}), {I}n, rest)' if g == 'True{}' else 'rest'
    lhs = settle.replace('gone', g)
    o += f'    case {g}:\n'
    if not last:
        bl = belts(b).split(', ')
        full = lambda c0, c1: f'G.Work{{[{c0}, {c1}, mill(Pa.Free{{True{{}}}}, m2), flips(fs), lift(lf), band(0n, {bl[0]}), G.Still{{}}, band(1n, {bl[1]}), band(0n, {bl[2]}), still(nb), G.Still{{}}, G.Still{{}}], Con{{{m}n, done}}, {td}, sold, False{{}}, False{{}}}}'
        if m == 0:
            o += f'      %Equal.sym(G.Cell, mill(Pa.flip(kt), m1), mill(Pa.flip(ks), m1), Mi.mill_same(m1, Pa.flip(ks), Pa.flip(kt), same)) : {{{lhs} == {full(f"mill(kt, {new})", "_")} : G.Work}}\n'
        else:
            o += f'      %Equal.sym(G.Cell, mill(Pa.flip(kt), m0), mill(ks, m0), Mi.mill_same(m0, ks, Pa.flip(kt), Equal.trans(Nat, Pa.mine(Pa.flip(kt)), Pa.mine(Pa.flip(Pa.flip(ks))), Pa.mine(ks), same, flip2(ks)))) : {{{lhs} == {full("_", f"mill(Pa.flip(Pa.flip(kt)), {new})")} : G.Work}}\n'
            o += f'      %Equal.sym(G.Cell, mill(Pa.flip(Pa.flip(kt)), {new}), mill(kt, {new}), Mi.mill_same({new}, kt, Pa.flip(Pa.flip(kt)), flip2(kt))) : {{{lhs} == {full("mill(ks, m0)", "_")} : G.Work}}\n'
    o += '      {==}\n'
o += '\n'
# ---- the sand
mds = put([f'made_of(r{i})' for i in I3], 'made')
mdn = put([f'made_of(r{i})' for i in I3], 'Nat.add(mk, made)')
for i in oth:
    o += f'#: d{i} = made_of(r{i})\n'
S3 = lambda x: f'{x[0]} + ({x[1]} + {x[2]})'
do, dn = put(v('d'), 'made'), put(v('d'), '(mk + made)')
if last:
    o += f'''#: go = M.ones(gone)
#: c8 = count_of(bs)
#: c5 = count_of(bc)
#: n5 = count_of(dock_if(gone, bc))
#: kk = pair_keeps(ks)
def gets(gone: Bool, +bc: Band, +no: Bare(gone, bc)) -> T.Le(Nat.add(M.ones(gone), count_of(bc)), count_of(dock_if(gone, bc))):
  match gone:
    case True{{}}:
      %Equal.sym(Nat, count_of(bc), 0n, no) : T.Le(1n+_, 1n)
      {{==}}
    case False{{}}:
      A.le_refl(count_of(bc))

# The conveyor is empty when a sand comes.
def Bare(gone: Bool, +bc: Band) -> Data:
  match gone:
    case True{{}}:
      {{count_of(bc) == 0n : Nat}}
    case False{{}}:
      Unit

def sand2(+gone: Bool, +ks: Pa.Kept, +bs: Band, +bc: Band, +was: Nat, +sold: Nat, +r0: Run, +r1: Run, +made: Nat, +mk: Nat, +no: Bare(gone, bc), +cnt: {{M.ones(gone) == mk : Nat}},
  h: Sum(was, sold, sum3({J(mds)}), bs, bc, ks)) -> Sum(was, sold, sum3({J(mdn)}), bs, dock_if(gone, bc), ks):
  @lin{{{S3(dn)} <= (sold + was) + ((c8 + n5) + kk) | {S3(do)} <= (sold + was) + ((c8 + c5) + kk) : h | go + c5 <= n5 : gets(gone, bc, no) | mk <= go : A.le_of_eq(mk, M.ones(gone), Equal.sym(Nat, M.ones(gone), mk, cnt))}}

'''
    i = o.index('def gets('); k = o.index('# The conveyor is empty when'); l = o.index('def sand2(')
    o = o[:i] + o[k:l] + o[i:k] + o[l:]
else:
    o += f'''#: go = M.ones(gone)
#: cx = count_of(bs)
#: cn = count_of(band_if(gone, bs))
#: co = count_of(bc)
#: ka = Pa.mine(ks)
#: kb = Pa.mine(Pa.flip(ks))
#: sa = Pa.mine({kt})
#: sb = Pa.mine(Pa.flip({kt}))
#: zz = Pa.mine(kt)
'''
    a_, b_ = ('ka', 'kb') if m == 0 else ('kb', 'ka')
    if m == 0:
        same_ = 'A.le_of_eq(Pa.mine(Pa.flip(ks)), Pa.mine(Pa.flip(kt)), Equal.sym(Nat, Pa.mine(Pa.flip(kt)), Pa.mine(Pa.flip(ks)), same))'
        extra, z1, z2 = '', 'sa', 'sb'
    else:
        same_ = 'A.le_of_eq(Pa.mine(ks), Pa.mine(Pa.flip(kt)), Equal.sym(Nat, Pa.mine(Pa.flip(kt)), Pa.mine(ks), Equal.trans(Nat, Pa.mine(Pa.flip(kt)), Pa.mine(Pa.flip(Pa.flip(ks))), Pa.mine(ks), same, flip2(ks))))'
        extra, z1, z2 = ' | zz <= sb : A.le_of_eq(Pa.mine(kt), Pa.mine(Pa.flip(Pa.flip(kt))), Equal.sym(Nat, Pa.mine(Pa.flip(Pa.flip(kt))), Pa.mine(kt), flip2(kt)))', 'zz', 'sa'
    o += f'''def sand{m}(+gone: Bool, +ks: Pa.Kept, +bs: Band, +bc: Band, +was: Nat, +sold: Nat, {J(f"+r{i}: Run" for i in oth)}, +made: Nat, +mk: Nat, +kt: Pa.Kept, +can: Co.may(gone, Ex.full(bs)), +cnt: {{Nat.add(Pa.mine(kt), M.ones(gone)) == Nat.add(Pa.mine({s}), mk) : Nat}}{SAME},
  h: Sum(was, sold, sum3({J(mds)}), bs, bc, ks)) -> Sum(was, sold, sum3({J(mdn)}), band_if(gone, bs), bc, {kt}):
  @lin{{{S3(dn)} <= (sold + was) + ((cn + co) + (sa + sb)) | {S3(do)} <= (sold + was) + ((cx + co) + (ka + kb)) : h
    | go + cx <= cn : A.le_of_eq(Nat.add(M.ones(gone), count_of(bs)), count_of(band_if(gone, bs)), Equal.sym(Nat, count_of(band_if(gone, bs)), Nat.add(M.ones(gone), count_of(bs)), Mi.count_if(gone, bs, can)))
    | {a_} + mk <= {z1} + go : A.le_of_eq(Nat.add(Pa.mine({s}), mk), Nat.add(Pa.mine(kt), M.ones(gone)), Equal.sym(Nat, Nat.add(Pa.mine(kt), M.ones(gone)), Nat.add(Pa.mine({s}), mk), cnt)) | {b_} <= {z2} : {same_}{extra}}}

'''
# ---- the premises
aa, ww = put([f'a_of(m{i})' for i in I3], 'a'), put([f'w_of(r{i})' for i in I3], 'w')
gg = put([f'Nat.add(y_of(r{i}), h{i})' for i in I3], f'h{m}')
an, wn, gn = put(aa, 'a2'), put(ww, 'w2'), put(gg, f'Nat.add(y, h{m})')
wpar = f'w_of(r{par})'
VAR = lambda d: f'{d}, count_of(bi), e, v, flag(u7, bi), u4'
WARM = 'B.warm_of(tk)'
BOOK = f'Bk.Books(k, g, l, base, {J(aa)}, {J(ww)}, {VAR("d")}, sum3({J(us)}), sum3({J(gg)}))'
TURN = f'Bk.Turn({WARM}, k, g, l, base, {J(an)}, {J(wn)}, {VAR("d")}, sum3({J(un)}), sum3({J(gn)}))'
MOK = lambda i: f'Mok(t, u{i}, h{i}, o{i}, m{i}, r{i})'
fl = f'flag({uX}, {X})'
DUO0 = '' if last else f'Pa.Duo(ks, {"w, " + wpar if m == 0 else wpar + ", w"}, qs, {"1n, u1" if m == 0 else "u0, 1n"}, {fl}, z)'
SAND = 'Sand(rb, z, ks, w_of(r0), w_of(r1), qs, u0, u1, u8, bs)'
DOCK = 'Dock5(bc, s2, qc, w_of(r2), u2, u5)'
ORDN = f'Or.Ord(f, Con{{{m}n, done}}, rest, {J(un)}, {tail}, nap_of(bc), nap_of(bi), nap_of(bs))'
FIX = '+road: Mb.Road(rb, s2, 35n, 12n), +slow: {18790482 == s2 : U32}, +beat: Co.Beat(B.fire_of(tk), z), +g40: @le{g <= 40k}'
fix = 'road, slow, beat, g40'
KEEP = f'+spare: Or.Spare(rest, {J(un)}, f), +ordn: {ORDN}, {J(f"+k{i}: {MOK(i)}" for i in oth)}, ' + (f'+sand: {SAND}' if last else f'+ride: Ride(rb, bs, qs), +dock: {DOCK}') + \
    f', +lead: Lead7(bi, ra, sp, e), +timed: Ti.Timed(t, v, Ti.timer_of(lf)), +dry: Dry(flag(u7, bi), count_of(bi), l), +sum: Sum(was, sold, sum3({J(mds)}), bs, bc, ks)'
keep = f'spare, ordn, {J(f"k{i}" for i in oth)}, ' + ('sand' if last else 'ride, dock') + ', lead, timed, dry, sum'
MINE = f'Mok(t, 0n, h{m}, o{m}, {new}, {Rn})'
if last:
    WENT = f'+bare: Bare(gone, bc), +cnt: {{M.ones(gone) == mk : Nat}}, dn: Dock5(dock_if(gone, bc), s2, shut_if(gone, qc), w2, 0n, turns_if(gone, u5, bc)), mine: {MINE}'
    went = 'bare, cnt, dn, mine'
    sandp, dockp = 'sand', 'dn'
    sump = f'sand2(gone, ks, bs, bc, was, sold, r0, r1, made, mk, bare, cnt, sum)'
    ordp = f'(%nap_same(gone, bc) : Or.Ord(f, Con{{2n, done}}, {todon}, {J(un)}, {tailn}, _, nap_of(bi), nap_of(bs)); Mi.ord_if5(gone, f, Con{{2n, done}}, rest, {J(un)}, {tail}, bc, nap_of(bi), nap_of(bs), spare, ordn))'
    workp = f'work2(gone, {geo}, a, p, turn, j, a2, p2)'
else:
    WENT = f'+can: Co.may(gone, Ex.full(bs)), +cnt: {{Nat.add(Pa.mine(kt), M.ones(gone)) == Nat.add(Pa.mine({s}), mk) : Nat}}{SAME}, duo: Pa.Duo(kt, w2, {wpar}, {QN}, 0n, u{par}, {fl}, z), mine: {MINE}'
    went = 'can, cnt, same, duo, mine'
    fn = 'flag(turns_if(gone, u8, bs), band_if(gone, bs))'
    if m == 0:
        nd, ndp = f'Pa.Duo(kt, w2, {wpar}, {QN}, 0n, u1, _, z)', 'duo'
    else:
        nd, ndp = f'Pa.Duo(Pa.flip(kt), {wpar}, w2, {QN}, u0, 0n, _, z)', f'Pa.pair_flip(kt, w2, {wpar}, {QN}, 0n, u0, {fl}, z, duo)'
    sandp = f'((%Equal.sym(Nat, {fn}, {fl}, Mi.flag_if(gone, bs, u8)) : {nd}; {ndp}), Mi.ride_if(gone, bs, rb, s2, qs, road, can, ride))'
    dockp = 'dock'
    sump = f'sand{m}(gone, ks, bs, bc, was, sold, {J(f"r{i}" for i in oth)}, made, mk, kt, can, cnt, same, sum)'
    ordp = f'Mi.ord_if8(gone, f, Con{{{m}n, done}}, rest, {J(un)}, {tail}, bs, nap_of(bc), nap_of(bi), spare, ordn)'
    workp = f'work{m}(gone, {geo}, a, p, turn, kt, j, a2, p2, same)'
good = nest([ordp] + put([f'k{i}' for i in I3], 'mine') + [sandp, dockp, '(lead, (timed, (dry, (cold, books))))', sump])
o += f'''def end{m}({GEO}, {GH}, {OWN}, {NEW}, {FIX}, {KEEP}, {WENT}, tn: {TURN}) -> Fine($con, f, {settle}):
  (+c, (books, cold)) = tn
  %Equal.sym(G.Work, {settle}, whole({Xn}, Con{{{m}n, done}}, {todon}), {workp}) : Fine($con, f, _)
  ({Xn}, ({Z(Rn, "c", QN, un, tailn)}, ({todon}, (Con{{{m}n, done}}, ({{==}}, {good})))))

'''
OWNL = f'+po: {{p == o{m} : U32}}, +a10: @le{{a <= 10}}, +w39: @le{{w <= 39}}, +flag7: T.Le(flag(u7, bi), 1n), +turns: T.Le(sum3({J(us)}), 3n), +cold: Bk.Cold({WARM}, k, d), +books: {BOOK}'
ownl = 'po, a10, w39, flag7, turns, cold, books'
MT = f'Bk.mill_turn{m}(y, mk, {WARM}, k, g, l, base, {VAR("d")}, {J(f"a_of(m{i}), w_of(r{i}), u{i}, Nat.add(y_of(r{i}), h{i})" for i in oth)}, a, w, h{m}, a2, w2, g40, flag7, w39, {J(f"Mi.mok_lim(m{i}, r{i}, t, u{i}, h{i}, o{i}, k{i})" for i in oth)}, turns, cold, did, books)'
MINEP = f'(wound, (tal, ((%po : Co.Pace(t, y, _, p2); pace), Mi.did_lim(y, mk, {WARM}, a, w, a2, w2, a10, w39, did))))'
DID = f'Co.Did(y, mk, {WARM}, a, w, a2, w2)'
LAWS = ('+lft: So.Left(gone, w, mk, w2)' if last else WENT[:WENT.index(', mine:')]) + f', wound: C.Wound(t, left2, w2, p2), tal: Co.Tally(t, Nat.add(y, h{m}), left2, Nat.add(mk, made)), pace: Co.Pace(t, y, p, p2)'
W_ = f'work({ST(mine, "ks", X)}, done, rest, sold)'
near = f'B.permute(c{m}, near{m}())'
if last:
    TD = f'So.Cooked(t, tk, $Parts, 2n, {near}, {W0}, {V0}, a, w, h2, made, p, r)'
    o += f'''def bare(gone: Bool, b: Band, +s2: U32, +n: Nat, +w: Nat, +mk: Nat, +w2: Nat, +u5: Nat, +h1: T.Le(flag(u5, b), 1n), +lf: So.Left(gone, w, mk, w2), +dock: Dock5(b, s2, n, w, 1n, u5)) -> Bare(gone, b):
  match gone b:
    case True{{}} Band{{+x, +low, +nap}}:
      (+z, more) = lf
      (dk, n0) = dock
      Equal.cong(Li.Pos, Nat, y => Li.count(y), x, Li.P0{{}}, T.first({{x == Li.P0{{}} : Li.Pos}}, {{low == M.one() : U32}}, Do.is_free(x, s2, low, nap, n, w, 1n, Nat.add(u5, O.slept(nap)), h1, z, dk)))
    case False{{}} b:
      Unit{{}}

def ones_is(gone: Bool, +w: Nat, +mk: Nat, +w2: Nat, lf: So.Left(gone, w, mk, w2)) -> {{M.ones(gone) == mk : Nat}}:
  match gone:
    case True{{}}:
      (z, (e, i)) = lf
      Equal.sym(Nat, mk, 1n, e)
    case False{{}}:
      (e, i) = lf
      Equal.sym(Nat, mk, 0n, e)

def dock_in(+p: U32, +e: {{M.middle() == p : U32}}, +s2: U32, +slow: {{18790482 == s2 : U32}}, +w2: Nat, +i: {{w2 == 39n : Nat}}, +h: Nat) -> Do.Dock(Li.P1{{p}}, s2, M.one(), 0n, 15n, w2, 0n, h):
  %Equal.sym(Nat, w2, 39n, i) : Do.Dock(Li.P1{{p}}, s2, M.one(), 0n, 15n, _, 0n, h)
  Do.dock_in(p, s2, h, (%slow : M.Yes(Fr.reach(15n, p, _)); Do.from_middle(p, e)))

def dock_new(gone: Bool, b: Band, +s2: U32, +slow: {{18790482 == s2 : U32}}, +n: Nat, +w: Nat, +mk: Nat, +w2: Nat, +u5: Nat, lf: So.Left(gone, w, mk, w2), +dock: Dock5(b, s2, n, w, 1n, u5)) -> Dock5(dock_if(gone, b), s2, shut_if(gone, n), w2, 0n, turns_if(gone, u5, b)):
  match gone b:
    case True{{}} +b:
      (z, (e, i)) = lf
      (dock_in(M.middle(), {{==}}, s2, slow, w2, i, Nat.add(turns_if(True{{}}, u5, b), 0n)), {{==}})
    case False{{}} Band{{+x, +low, +nap}}:
      (e, i) = lf
      (dk, n0) = dock
      (Do.dock_on(x, s2, low, nap, n, w, Nat.add(u5, O.slept(nap)), w2, i, dk), n0)

'''.replace('Do.from_middle(p, e)', 'Do.from_middle(p, e)')
    o = o.replace('import ./PulvTriMill.bend as Mi\n', 'import ./PulvTriFront.bend as Fr\nimport ./PulvTriMill.bend as Mi\n')
    o += f'''def fin2({GEO}, {GH}, {OWN}, {FIX}, {KEEP}, +dock: Dock5(bc, s2, qc, w, 1n, u5), +flag5: T.Le(flag(u5, bc), 1n), {OWNL}, +r: G.Moved, td: {TD}) -> Fine($con, f, G.settle(2n, r)):
  (+j, x3) = td
  (+gone, x4) = x3
  (+a2, x5) = x4
  (+p2, x6) = x5
  (+w2, x7) = x6
  (+left2, x8) = x7
  (+y, x9) = x8
  (+mk, xa) = x9
  (its, (+lft, (wound, (tal, (pace, did))))) = xa
  %Equal.sym(G.Moved, r, {MV}, its) : Fine($con, f, G.settle(2n, _))
  mid2({geo}, {gh}, {own}, {new_}, {fix}, {keep}, dock, flag5, {ownl}, lft, wound, tal, pace, did)

'''
    o += (f'''def mid2({GEO}, {GH}, {OWN}, {NEW}, {FIX}, {KEEP}, +dock: Dock5(bc, s2, qc, w, 1n, u5), +flag5: T.Le(flag(u5, bc), 1n), {OWNL}, {LAWS}, +did: {DID}) -> Fine($con, f, {settle}):
  end2({geo}, {gh}, {own}, {new_}, {fix}, {keep}, bare(gone, bc, s2, qc, w, mk, w2, u5, flag5, lft, dock), ones_is(gone, w, mk, w2, lft), dock_new(gone, bc, s2, slow, qc, w, mk, w2, u5, lft, dock), {MINEP}, {MT})

''')
else:
    TD = f'Co.Turned(t, tk, $Parts, {m}n, {near}, {W0}, {V0}, Ex.full(bs), {wpar}, qs, Nat.add(qs, 12n), u{par}, {fl}, z, {s}, a, w, h{m}, made, p, r)'
    o += f'''def fin{m}({GEO}, {GH}, {OWN}, {FIX}, {KEEP}, {OWNL}, +r: G.Moved, td: {TD}) -> Fine($con, f, G.settle({m}n, r)):
  (+kt, x1) = td
  (+j, x2) = x1
  (+gone, x3) = x2
  (+a2, x4) = x3
  (+p2, x5) = x4
  (+w2, x6) = x5
  (+left2, x7) = x6
  (+y, x8) = x7
  (+mk, x9) = x8
  (its, (+can, (+cnt, (+same, (duo, (wound, (tal, (pace, did)))))))) = x9
  %Equal.sym(G.Moved, r, {MV}, its) : Fine($con, f, G.settle({m}n, _))
  mid{m}({geo}, {gh}, {own}, {new_}, {fix}, {keep}, {ownl}, can, cnt, same, duo, wound, tal, pace, did)

'''
    o += (f'''def mid{m}({GEO}, {GH}, {OWN}, {NEW}, {FIX}, {KEEP}, {OWNL}, {LAWS}, +did: {DID}) -> Fine($con, f, {settle}):
  end{m}({geo}, {gh}, {own}, {new_}, {fix}, {keep}, can, cnt, same, duo, {MINEP}, {MT})

''')
# ---- the turn
UPD = f'G.update(Some{{cook_part(t, near{m}(), c{m})}}, {oven(s, "a", "p", "turn")}, $Parts, tk, {m}n, {W0})'
GOOD = lambda u, y: f'Good($con, 1n+f, {XX}, Gh{{{J(put(v("r"), f"Run{{w, left, {y}, made}}"))}, d, e, v, qs, qc, {J(put(v("u"), u))}, {tail}}}, Con{{{m}n, rest}}, done)'
NAPS = 'nap_of(bc), nap_of(bi), nap_of(bs)'
OA = f'done, Con{{{m}n, rest}}, {J(us)}, {tail}, {NAPS}, ord'
G7 = J(['{==}'] * 7)
most = lambda i: f'On.most{i}(1n+f, {OA})'
u3 = f'Mi.three({J(us)}, {J(put([most(i) for i in I3], "{==}"))})'
sp_ = f'Or.ord_spare({m}n, f, done, rest, {J(us)}, {tail}, {J(un)}, {tail}, {NAPS}, ord, one{m}({J(f"u{i}" for i in oth)}))'
on_ = f'Or.ord_go({m}n, f, done, rest, {J(us)}, {tail}, {J(un)}, {tail}, {NAPS}, ord, {G7})'
ks_ = put([f'+k{i}' for i in I3], '(wound, (+tal, ((y0, +po), (+a10, +w39))))')
if m != 2:
    ks_ = [x.replace('(wound,', '(+wound,') for x in ks_]
else:
    ks_ = [x.replace('(wound,', '(+wound,') for x in ks_]
rest_ = f'(+lead, (+timed, (+dry, (+cold, +books))))'
o += f'def one{m}({J(f"+u{i}: Nat" for i in oth)}) -> {{Nat.add({us[0]}, Nat.add({us[1]}, {us[2]})) == 1n+Nat.add({un[0]}, Nat.add({un[1]}, {un[2]})) : Nat}}:\n  Equal.sym(Nat, 1n+sum3({J(un)}), sum3({J(us)}), Bk.up{m}({J(un)}))\n\n'
if last:
    o += f'''#= CelX = m0, m1, {mine}, ks, fs, lf
# What the conveyor says when a craft can end.
def way_out(b: Band, $Con, +m0: Mill, +m1: Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: Lift, +bi: Band, +bs: Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +n: Nat, +u5: Nat, +h1: T.Le(flag(u5, b), 1n), +dock: Dock5(b, s2, n, w, 1n, u5), +zz: {{w == 0n : Nat}}) ->
    Co.Exits(t, tk, $Parts, 2n, {near}, {W0.replace("bc", "b")}, {V0.replace("Ex.naps(bc)", "Ex.naps(b)")}, True{{}}):
  match b:
    case Band{{+x, +low, +nap}}:
      (dk, n0) = dock
      +el = {{Do.is_free(x, s2, low, nap, n, w, 1n, Nat.add(u5, O.slept(nap)), h1, zz, dk) : M.Both({{x == Li.P0{{}} : Li.Pos}}, {{low == M.one() : U32}})}}
      %Equal.sym(Li.Pos, x, Li.P0{{}}, T.first({{x == Li.P0{{}} : Li.Pos}}, {{low == M.one() : U32}}, el)) : Co.Exits(t, tk, $Parts, 2n, {near}, {W0.replace("bc", "Band{_, low, nap}")}, {V0.replace("Ex.naps(bc)", "Nat.is_eq(nap, 60n)")}, True{{}})
      %Equal.sym(U32, low, M.one(), T.second({{x == Li.P0{{}} : Li.Pos}}, {{low == M.one() : U32}}, el)) : Co.Exits(t, tk, $Parts, 2n, {near}, {W0.replace("bc", "Band{Li.P0{}, _, nap}")}, {V0.replace("Ex.naps(bc)", "Nat.is_eq(nap, 60n)")}, True{{}})
      Ex.exits2($prs, m0, m1, {mine}, ks, fs, lf, nap, bi, bs, nb, done, rest, sold, tk)

'''.replace('#= CelX = m0, m1, Mill{a, p, turn}, ks, fs, lf\n', '')
    call = f'''fin2({geo}, {gh}, {own}, {fix}, {sp_}, {on_}, k0, k1, sand, lead, timed, dry, sum, dock, Mi.flag_most(u5, bc, {most(5)}), po, a10, w39, Mi.flag_most(u7, bi, {most(7)}), {u3}, cold, books, {UPD},
    So.solo_turn(t, tk, $Parts, 2n, {near}, {W0}, {V0}, a, w, h2, made, p, turn, left, wound, tal, zz => way_out(bc, $con, m0, m1, ks, fs, lf, bi, bs, nb, sold, done, rest, a, p, turn, w, qc, u5, Mi.flag_most(u5, bc, {most(5)}), dock, zz)))'''
    pat = f'(+ord, ({ks_[0]}, ({ks_[1]}, ({ks_[2]}, (+sand, (+dock, ({rest_}, +sum)))))))'
else:
    dd = 'duo' if m == 0 else f'Pa.pair_flip(ks, w_of(r0), w, qs, u0, 1n, {fl}, z, duo)'
    call = f'''fin{m}({geo}, {gh}, {own}, {fix}, {sp_}, {on_}, {J(f"k{i}" for i in oth)}, ride, dock, lead, timed, dry, sum, po, a10, w39, Mi.flag_most(u7, bi, {most(7)}), {u3}, cold, books, {UPD},
    Co.pulverizer_turn(t, tk, $Parts, {m}n, {near}, {W0}, {V0}, Ex.full(bs), {wpar}, qs, Nat.add(qs, 12n), u{par}, {fl}, z, {s}, a, w, h{m}, made, p, turn, left, {most(par)}, Mi.flag_most(u8, bs, {most(8)}), beat,
      Ex.exits{m}($prs, {ST(mine, "ks", "bs")}, done, rest, sold, tk), Mi.gate_now(Ex.full(bs), bs, rb, s2, qs, road, {{==}}, ride), {dd}, wound, tal))'''
    pat = f'(+ord, ({ks_[0]}, ({ks_[1]}, ({ks_[2]}, ((duo, +ride), (+dock, ({rest_}, +sum)))))))'
HEAD = f'{GEO}, {GH}, {OWN}'
head = f'{geo}, {gh}, {own}'
OTHK = J(f"+k{i}: {MOK(i)}" for i in oth)
SAND1 = SAND.replace(f'u{m},', '1n,') if not last else SAND
DOCK1 = DOCK.replace('w_of(r2), u2', 'w, 1n') if last else DOCK
if not last:
    SAND1 = SAND1.replace(f'w_of(r{m})', 'w')
SCR = f'Scrap(ra, sp, t, {WARM}, k, g, l, base, {J(aa)}, {J(ww)}, sum3({J(us)}), sum3({J(gg)}), d, e, v, u4, u7, bi, lf)'
o += f"""def now_of(+t: M.Timing, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat, m: Mok(t, 1n, h, o, {mine}, {R0})) -> Now(t, h, o, a, p, w, left, made):
  (wound, (tal, ((y0, po), lim))) = m
  (po, (wound, (tal, lim)))

# What is known of a pulverizer that still has its turn.
def Now(+t: M.Timing, +h: Nat, +o: U32, +a: Nat, +p: U32, +w: Nat, +left: Nat, +made: Nat) -> Data:
  M.Both({{p == o : U32}}, M.Both(C.Wound(t, left, w, p), M.Both(Co.Tally(t, h, left, made), M.Both(@le{{a <= 10}}, @le{{w <= 39}}))))

def do{m}({HEAD}, {FIX}, +ord: Or.Ord(1n+f, done, Con{{{m}n, rest}}, {J(us)}, {tail}, {NAPS}), {OTHK}, {"+sand" if last else "ss"}: {SAND1}, +dock: {DOCK1}, sc: {SCR}, +sum: Sum(was, sold, sum3({J(mds)}), bs, bc, ks), mine: Now(t, h{m}, o{m}, a, p, w, left, made)) -> Fine($con, f, G.settle({m}n, {UPD})):
  {"" if last else "(duo, +ride) = ss"}
  (+lead, (+timed, (+dry, (+cold, books)))) = sc
  (+po, (+wound, (+tal, (+a10, w39)))) = mine
  {call}

def go{m}({HEAD}, {FIX}, good: {GOOD("1n", "0n")}) -> Fine($con, f, G.settle({m}n, {UPD})):
  (ord, (k0, (k1, (k2, (ss, (dock, (sc, sum))))))) = good
  do{m}({head}, {fix}, ord, {J(f"k{i}" for i in oth)}, ss, dock, sc, sum, now_of(t, h{m}, o{m}, a, p, turn, w, left, made, k{m}))

"""
i0, j0 = o.index('def now_of('), o.index('# What is known of a pulverizer that')
k0 = o.index(f'def do{m}(')
o = o[:i0] + o[j0:k0] + o[i0:j0] + o[k0:]
o = o.replace('NN):\n  \n', 'NN):\n')
o += f'''def no_work(+t: M.Timing, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, r: Run, m: Mok(t, 1n, h, o, {mine}, r)) -> {{y_of(r) == 0n : Nat}}:
  match r:
    case Run{{w, left, y, made}}:
      (wound, (tal, ((e, po), lim))) = m
      e

def its{m}({HEAD}, +y0: Nat, good: {GOOD("1n", "y0")}) -> {{y0 == 0n : Nat}}:
  (ord, (k0, (k1, (k2, more)))) = good
  no_work(t, h{m}, o{m}, a, p, turn, Run{{w, left, y0, made}}, k{m})

def now{m}({HEAD}, +y0: Nat, {FIX}, +good: {GOOD("1n", "y0")}) -> Fine($con, f, G.settle({m}n, {UPD})):
  go{m}({head}, {fix}, (%its{m}({head}, y0, good) : {GOOD("1n", "_")}; good))

def has{m}({HEAD}, +y0: Nat, +u{m}: Nat, good: {GOOD(f"u{m}", "y0")}) -> {{u{m} == 1n : Nat}}:
  (ord, more) = good
  T.second({{Nat.is_eq(0n, 60n) == False{{}} : Bool}}, {{u{m} == 1n : Nat}}, On.own{m}(1n+f, done, rest, {J(v("u"))}, {tail}, {NAPS}, ord))

def turn{m}({HEAD}, +y0: Nat, +u{m}: Nat, {FIX}, +good: {GOOD(f"u{m}", "y0")}) -> Fine($con, f, G.settle({m}n, {UPD})):
  now{m}({head}, y0, {fix}, (%has{m}({head}, y0, u{m}, good) : {GOOD("_", "y0")}; good))
'''
i, j = o.index(f'def fin{m}('), o.index(f'def mid{m}(')
k = o.index('\n\n', j) + 2
print(o[:i] + o[j:k] + o[i:j] + o[k:], end='')
