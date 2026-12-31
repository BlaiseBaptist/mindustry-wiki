"""Writes the turn of each of the four pulverizers: python3 mills.py sums > ManyMills.src; python3 mills.py turn > ManyMove.src"""
import sys

MOVES = [[], [], [], []]
SUMS = sys.argv[1] == 'sums'
echo = print


def print(*a):
    if SUMS:
        echo(*a)


def move(x):
    MOVES[m].append(x)


I4 = range(4)
OWN = '+a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat'
IMPORTS = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyBooks.bend as Bo
import ./PulvManyCook.bend as Co
import ./PulvManyExits.bend as Ex
import ./PulvManyFour.bend as F
import ./PulvManyMill.bend as Mi
import ./PulvManyOrder.bend as On
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManyState.bend as Fs
import ./PulvManyTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T
'''
print(IMPORTS + '''#include state.inc
#use Fs: a_of w_of y_of made_of nap_of count_of flag sum4 Mok Ride Sand Scrap pair_keeps Sum Good whole Fine
#use Mi: band_if turns_if todo_if flip2

# A turn of each of the four pulverizers in the 4x2 of PulvManyFour, with all that
# PulvManyState says about the state before and after.
# Written by explore/pulver/many/proof/mills.py and pre.py.

def pred_le(w: Nat) -> T.Le(A.pred(w), w):
  match w:
    case 0n:
      {==}
    case 1n+c:
      A.le_succ(c)

#: pw = A.pred(w)
def did_lim(y: Nat, mk: Nat, +warm: Bool, +a: Nat, +w: Nat, +a2: Nat, +w2: Nat, +a10: @le{a <= 10}, +w39: @le{w <= 39}, +full: @le{39 <= 40a + w}, did: Co.Did(y, mk, warm, a, w, a2, w2)) -> M.Both(@le{a2 <= 10}, M.Both(@le{w2 <= 39}, @le{39 <= 40a2 + w2})):
  match y mk:
    case 0n +mk:
      (+ea, (+ew, rested)) = did
      %Equal.sym(Nat, a2, a, ea) : M.Both(T.Le(_, 10n), M.Both(T.Le(w2, 39n), T.Le(39n, Nat.add(Nat.mul(40n, _), w2))))
      %Equal.sym(Nat, w2, w, ew) : M.Both(T.Le(a, 10n), M.Both(T.Le(_, 39n), T.Le(39n, Nat.add(Nat.mul(40n, a), _))))
      (a10, (w39, full))
    case 1n 0n:
      (on, (step, (+some, (+le, ends)))) = did
      (A.le_trans(a2, a, 10n, le, a10), ((%Equal.sym(Nat, w2, A.pred(w), ends) : T.Le(_, 39n); A.le_trans(A.pred(w), w, 39n, pred_le(w), w39)), some))
    case 1n 1n+c:
      (on, (step, (+some, (+le, ends)))) = did
      (A.le_trans(a2, a, 10n, le, a10), ((%Equal.sym(Nat, w2, 39n, ends) : T.Le(_, 39n); {==}), some))
    case 2n+c +mk:
      Empty.absurd(M.Both(@le{a2 <= 10}, M.Both(@le{w2 <= 39}, @le{39 <= 40a2 + w2})), M.clash(did))

#: ao = a_of(x)
#: wo = w_of(r)
def mok_lim(x: Mill, r: Run, +t: M.Timing, +u: Nat, +h: Nat, +o: U32, m: Mok(t, u, h, o, x, r)) -> M.Both(@le{ao <= 10}, M.Both(@le{wo <= 39}, @le{39 <= 40ao + wo})):
  match x r:
    case Mill{a, p, turn} Run{w, left, y, made}:
      (wound, (tal, (yet, lim))) = m
      lim

#: wx = w_of(rx)
#: wy = w_of(ry)
#: wz = w_of(rz)
#: ax = a_of(mx)
#: ay = a_of(my)
#: az = a_of(mz)
def three(+mx: Mill, +rx: Run, +my: Mill, +ry: Run, +mz: Mill, +rz: Run, x: M.Both(@le{ax <= 10}, M.Both(@le{wx <= 39}, @le{39 <= 40ax + wx})), y: M.Both(@le{ay <= 10}, M.Both(@le{wy <= 39}, @le{39 <= 40ay + wy})), z: M.Both(@le{az <= 10}, M.Both(@le{wz <= 39}, @le{39 <= 40az + wz}))) ->
    Bo.Others(Nat.add(a_of(mx), Nat.add(a_of(my), a_of(mz))), Nat.add(w_of(rx), Nat.add(w_of(ry), w_of(rz)))):
  (+x1, (+x2, x3)) = x
  (+y1, (+y2, y3)) = y
  (+z1, (+z2, z3)) = z
  (@lin{ax + (ay + az) <= 30 | ax <= 10 : x1 | ay <= 10 : y1 | az <= 10 : z1}, (@lin{wx + (wy + wz) <= 117 | wx <= 39 : x2 | wy <= 39 : y2 | wz <= 39 : z2},
    @lin{117 <= 40(ax + (ay + az)) + (wx + (wy + wz)) | 39 <= 40ax + wx : x3 | 39 <= 40ay + wy : y3 | 39 <= 40az + wz : z3}))

def flag_most(+u: Nat, b: Band, +h: T.Le(u, O.awake(nap_of(b)))) -> T.Le(flag(u, b), 1n):
  match b:
    case Band{x, low, +nap}:
      %Or.both_one(Nat.is_eq(nap, 60n)) : T.Le(Nat.add(u, O.slept(nap)), _)
      @lin{u + sn <= aw + sn | u <= aw : h}

#: sn = O.slept(nap)
#: aw = O.awake(nap)
''')


def nest(xs):
    return ''.join(f'({x}, ' for x in xs[:-1]) + xs[-1] + ')' * (len(xs) - 1)


def rest(xs, m):
    r = [x for i, x in enumerate(xs) if i != m]
    return f'Nat.add({r[0]}, Nat.add({r[1]}, {r[2]}))'


def put(xs, m, x):
    return [x if i == m else y for i, y in enumerate(xs)]


def sum4(xs):
    return f'sum4({", ".join(xs)})'


HEAD = """import ./PulvManyMills.bend as Ms
#include state.inc
#use Fs: a_of w_of y_of made_of nap_of count_of flag sum4 Mok Ride Sand Scrap pair_keeps Sum Good whole Fine
#use Mi: band_if turns_if todo_if flip2

# A turn of each of the four pulverizers in the 4x2 of PulvManyFour keeps all that
# PulvManyState says of the state. Written by explore/pulver/many/proof/mills.py and pre.py.

# What is known of a pulverizer that still has its turn.
def Now(+t: M.Timing, +h: Nat, +o: U32, +a: Nat, +p: U32, +w: Nat, +left: Nat, +y: Nat, +made: Nat) -> Data:
  M.Both({y == 0n : Nat}, M.Both({p == o : U32}, M.Both(C.Wound(t, left, w, p), M.Both(Co.Tally(t, h, left, made), M.Both(@le{a <= 10}, M.Both(@le{w <= 39}, @le{39 <= 40a + w}))))))

def mok_now(+t: M.Timing, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +y: Nat, +made: Nat, m: Mok(t, 1n, h, o, Mill{a, p, turn}, Run{w, left, y, made})) -> Now(t, h, o, a, p, w, left, y, made):
  (wound, (tal, ((+ye, po), lim))) = m
  (ye, (po, (wound, ((%ye : Co.Tally(t, Nat.add(_, h), left, made); tal), lim))))
"""
ONES, CALL = [], []
for m in I4:
    low = m < 2
    K, KO = ('ks', 'kn') if low else ('kn', 'ks')
    X, XO = ('bs', 'bn') if low else ('bn', 'bs')
    I, q, qo, uX = (9, 'qs', 'qn', 'u9') if low else (10, 'qn', 'qs', 'u10')
    first = m % 2 == 0
    par = m + 1 if first else m - 1
    s = K if first else f'Pa.flip({K})'
    kt = 'kt' if first else 'Pa.flip(kt)'
    N = f'm{m}'
    oth = [i for i in I4 if i != m]
    near = f'cook_part(t, near{m}(), c{m})'
    ms = put([f'm{i}' for i in I4], m, 'Mill{a, p, turn}')
    msn = put(ms, m, 'Mill{a2, p2, j}')
    rs = put([f'r{i}' for i in I4], m, 'Run{w, left, 0n, made}')
    rsn = put(rs, m, 'Run{w2, left2, y, Nat.add(mk, made)}')
    us1 = put([f'u{i}' for i in I4], m, '1n')
    us0 = put(us1, m, '0n')
    keeps = [K, KO] if low else [KO, K]
    ST = lambda mm, kk, b: f'{", ".join(mm)}, {kk[0]}, {kk[1]}, fs, fg, fi, bi, {b[0]}, {b[1]}, nb'
    pair = lambda x, xo: [x, xo] if low else [xo, x]
    bold = pair(X, XO)
    bmore = pair(f'Ex.more({X})', XO)
    bnew = pair(f'band_if(gone, {X})', XO)
    kold = pair(K, KO)
    knew = pair(kt, KO)
    W0 = f'work({ST(ms, kold, bold)}, done, rest, sold)'
    V0 = f'work({ST(ms, kold, bmore)}, done, M.wake(Ex.naps({X}), {I}n, rest), sold)'
    todon = f'todo_if(gone, {X}, {I}n, rest)'
    naps = f'nap_of(bi), nap_of({bold[0]}), nap_of({bold[1]})'
    napsn = f'nap_of(bi), nap_of({bnew[0]}), nap_of({bnew[1]})'
    ub = 'u8, u9, u10'
    ubn = 'u8, ' + ', '.join(pair(f'turns_if(gone, {uX}, {X})', 'u10' if low else 'u9'))
    Xn = f'St{{{ST(msn, knew, bnew)}, sold}}'
    Zn = lambda d: f'Gh{{{", ".join(rsn)}, {d}, e, {", ".join(pair(f"Co.shut_for(gone, {q}, Nat.add({q}, 12n))", qo))}, {", ".join(us0)}, {ubn}}}'
    b_ = lambda c, b: f'G.Work{{[{c[0]}, {c[1]}, {c[2]}, {c[3]}, flips(fs), G.Still{{}}, flips(fg), flips(fi), band(1n, bi), band(0n, {b[0]}), band(0n, {b[1]}), still(nb), G.Still{{}}, G.Still{{}}], Con{{{m}n, done}}, {{T}}, sold, False{{}}, False{{}}}}'
    GEO = f'$Con, {", ".join(f"+m{i}: Mill" for i in oth)}, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: Band, +bs: Band, +bn: Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>'
    geo = f'$con, {", ".join(f"m{i}" for i in oth)}, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold, done, rest'
    RES = '+kt: Pa.Kept, +j: Nat, +a2: Nat, +p2: U32'
    settle = f'G.settle({m}n, G.Moved{{Co.oven(kt, a2, p2, j), Co.after(gone, {W0}, {V0})}})'
    # the work after it
    print(f'# ---- Pulverizer {m} ----\n')
    print(f'def work{m}(gone: Bool, {GEO}, +a: Nat, +p: U32, +turn: Nat, {RES}, +same: {{Pa.mine(Pa.flip(kt)) == Pa.mine(Pa.flip({s})) : Nat}}) -> {{{settle} == whole({Xn}, Con{{{m}n, done}}, {todon}) : G.Work}}:')
    print('  match gone:')
    for g in ('True{}', 'False{}'):
        b = bmore if g == 'True{}' else bold
        td = f'M.wake(Ex.naps({X}), {I}n, rest)' if g == 'True{}' else 'rest'
        print(f'    case {g}:')
        lhs = settle.replace('gone', g)
        base = 0 if low else 2
        other = ['mill(kn, m2)', 'mill(Pa.flip(kn), m3)'] if low else ['mill(ks, m0)', 'mill(Pa.flip(ks), m1)']
        full = lambda c0, c1: b_([c0, c1] + other if low else other + [c0, c1], b).replace('{T}', td)
        mine = 'Mill{a2, p2, j}'
        if first:
            print(f'      %Equal.sym(G.Cell, mill(Pa.flip(kt), m{par}), mill(Pa.flip({K}), m{par}), Mi.mill_same(m{par}, Pa.flip({K}), Pa.flip(kt), same)) : {{{lhs} == {full(f"mill(kt, {mine})", "_")} : G.Work}}')
        else:
            print(f'      %Equal.sym(G.Cell, mill(Pa.flip(kt), m{par}), mill({K}, m{par}), Mi.mill_same(m{par}, {K}, Pa.flip(kt), Equal.trans(Nat, Pa.mine(Pa.flip(kt)), Pa.mine(Pa.flip(Pa.flip({K}))), Pa.mine({K}), same, flip2({K})))) : {{{lhs} == {full("_", f"mill(Pa.flip(Pa.flip(kt)), {mine})")} : G.Work}}')
            print(f'      %Equal.sym(G.Cell, mill(Pa.flip(Pa.flip(kt)), {mine}), mill(kt, {mine}), Mi.mill_same({mine}, kt, Pa.flip(Pa.flip(kt)), flip2(kt))) : {{{lhs} == {full(f"mill({K}, m{par})", "_")} : G.Work}}')
        print('      {==}')
    print()
    # the sand
    mo = [f'made_of(r{i})' for i in I4]
    mds = put(mo, m, 'made')
    mdn = put(mo, m, 'Nat.add(mk, made)')
    for n, v in ((f'd{i}', f'made_of(r{i})') for i in oth):
        print(f'#: {n} = {v}')
    print(f'#: go = M.ones(gone)\n#: cx{m} = count_of({X})\n#: cn{m} = count_of(band_if(gone, {X}))\n#: co{m} = count_of({XO})\n#: ka{m} = Pa.mine({K})\n#: kb{m} = Pa.mine(Pa.flip({K}))\n#: ko{m} = pair_keeps({KO})\n#: sa{m} = Pa.mine({kt})\n#: sb{m} = Pa.mine(Pa.flip({kt}))\n#: z{m} = Pa.mine(kt)\n#: zz{m} = Pa.mine(Pa.flip(kt))')
    dn = put([f'd{i}' for i in I4], m, '(mk + made)')
    do = put(dn, m, 'made')
    cc = lambda c: f'({c} + co{m})' if low else f'(co{m} + {c})'
    kk = lambda c: f'({c} + ko{m})' if low else f'(ko{m} + {c})'
    S4 = lambda v: f'{v[0]} + ({v[1]} + ({v[2]} + {v[3]}))'
    print(f'''def sand{m}(+gone: Bool, +ks: Pa.Kept, +kn: Pa.Kept, +bs: Band, +bn: Band, +was: Nat, +sold: Nat, {", ".join(f"+r{i}: Run" for i in oth)}, +made: Nat, +mk: Nat, +kt: Pa.Kept, +can: Co.may(gone, Ex.full({X})), +cnt: {{Nat.add(Pa.mine(kt), M.ones(gone)) == Nat.add(Pa.mine({s}), mk) : Nat}}, +same: {{Pa.mine(Pa.flip(kt)) == Pa.mine(Pa.flip({s})) : Nat}},
  h: Sum(was, sold, {sum4(mds)}, bs, bn, ks, kn)) -> Sum(was, sold, {sum4(mdn)}, {", ".join(bnew)}, {", ".join(knew)}):''')
    old = (f'ka{m}', f'kb{m}')
    ms_, mf_ = (f'ka{m}', f'kb{m}') if first else (f'kb{m}', f'ka{m}')
    same_ = f'A.le_of_eq({"Pa.mine(Pa.flip("+K+"))" if first else "Pa.mine("+K+")"}, Pa.mine(Pa.flip(kt)), ' + (f'Equal.sym(Nat, Pa.mine(Pa.flip(kt)), Pa.mine(Pa.flip({K})), same))' if first else f'Equal.sym(Nat, Pa.mine(Pa.flip(kt)), Pa.mine({K}), Equal.trans(Nat, Pa.mine(Pa.flip(kt)), Pa.mine(Pa.flip(Pa.flip({K}))), Pa.mine({K}), same, flip2({K}))))')
    extra = '' if first else f' | z{m} <= sb{m} : A.le_of_eq(Pa.mine(kt), Pa.mine(Pa.flip(Pa.flip(kt))), Equal.sym(Nat, Pa.mine(Pa.flip(Pa.flip(kt))), Pa.mine(kt), flip2(kt)))'
    zz = f'sb{m}' if first else f'sa{m}'
    zm = f'sa{m}' if first else f'z{m}'
    print(f'''  @lin{{{S4(dn)} <= (sold + was) + ({cc(f"cn{m}")} + {kk(f"(sa{m} + sb{m})")}) | {S4(do)} <= (sold + was) + ({cc(f"cx{m}")} + {kk(f"(ka{m} + kb{m})")}) : h
    | go + cx{m} <= cn{m} : A.le_of_eq(Nat.add(M.ones(gone), count_of({X})), count_of(band_if(gone, {X})), Equal.sym(Nat, count_of(band_if(gone, {X})), Nat.add(M.ones(gone), count_of({X})), Mi.count_if(gone, {X}, can)))
    | {ms_} + mk <= {zm} + go : A.le_of_eq(Nat.add(Pa.mine({s}), mk), Nat.add(Pa.mine(kt), M.ones(gone)), Equal.sym(Nat, Nat.add(Pa.mine(kt), M.ones(gone)), Nat.add(Pa.mine({s}), mk), cnt)) | {mf_} <= {zz} : {same_}{extra}}}
''')
    # the sums
    as_ = put([f'a_of(m{i})' for i in I4], m, 'a')
    ws_ = put([f'w_of(r{i})' for i in I4], m, 'w')
    gs_ = put([f'Nat.add(y_of(r{i}), h{i})' for i in I4], m, f'h{m}')
    asn, wsn, gsn = put(as_, m, 'a2'), put(ws_, m, 'w2'), put(gs_, m, f'Nat.add(y, h{m})')
    BK = lambda a, w, d, u, g: f'Bo.Books(k, g, l, {a}, {w}, {d}, count_of(bi), e, {u}, flag(u8, bi), base, {g})'
    ptm = lambda xs, v: f'Nat.add({v}, {rest(xs, m)})'
    pl = lambda xs: f'Fs.pull{m}({", ".join(xs)})'
    others = ', '.join(f'+m{i}: Mill, +r{i}: Run, +u{i}: Nat' for i in oth)
    others_ = ', '.join(f'm{i}, r{i}, u{i}' for i in oth)
    TURN = f'Bo.Turn(B.warm_of(tk), k, g, l, count_of(bi), e, flag(u8, bi), base, {rest(as_, m)}, {rest(ws_, m)}, {rest(us1, m)}, {rest(gs_, m)}, a2, w2, y, h{m})'
    print(f'''def sums{m}(+k: Nat, +g: Nat, +l: Nat, +base: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, {others}, +bi: Band, +u8: Nat, +d: Nat, +e: Nat, +a: Nat, +w: Nat, h: {BK(sum4(as_), sum4(ws_), "d", sum4(us1), sum4(gs_))}) -> {BK(ptm(as_, "a"), ptm(ws_, "w"), "d", "1n+" + rest(us1, m), ptm(gs_, f"h{m}"))}:
  %{pl(as_)} : {BK("_", ptm(ws_, "w"), "d", "1n+" + rest(us1, m), ptm(gs_, f"h{m}"))}
  %{pl(ws_)} : {BK(sum4(as_), "_", "d", "1n+" + rest(us1, m), ptm(gs_, f"h{m}"))}
  %{pl(us1)} : {BK(sum4(as_), sum4(ws_), "d", "_", ptm(gs_, f"h{m}"))}
  %{pl(gs_)} : {BK(sum4(as_), sum4(ws_), "d", sum4(us1), "_")}
  h

def back{m}(+k: Nat, +g: Nat, +l: Nat, +base: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, {others}, +bi: Band, +u8: Nat, +d: Nat, +e: Nat, +a2: Nat, +w2: Nat, +y: Nat, h: {BK(ptm(as_, "a2"), ptm(ws_, "w2"), "d", rest(us1, m), ptm(gs_, f"Nat.add(y, h{m})"))}) -> {BK(sum4(asn), sum4(wsn), "d", sum4(us0), sum4(gsn))}:
  %Equal.sym(Nat, {sum4(asn)}, {ptm(as_, "a2")}, {pl(asn)}) : {BK("_", sum4(wsn), "d", sum4(us0), sum4(gsn))}
  %Equal.sym(Nat, {sum4(wsn)}, {ptm(ws_, "w2")}, {pl(wsn)}) : {BK(ptm(as_, "a2"), "_", "d", sum4(us0), sum4(gsn))}
  %Equal.sym(Nat, {sum4(us0)}, {rest(us1, m)}, {pl(us0)}) : {BK(ptm(as_, "a2"), ptm(ws_, "w2"), "d", "_", sum4(gsn))}
  %Equal.sym(Nat, {sum4(gsn)}, {ptm(gs_, f"Nat.add(y, h{m})")}, {pl(gsn)}) : {BK(ptm(as_, "a2"), ptm(ws_, "w2"), "d", rest(us1, m), "_")}
  h
''')
    # ---- the turn ----
    wpar = f'w_of(r{par})'
    MOK = lambda i, u: f'Mok(t, {u}, h{i}, o{i}, m{i}, r{i})'
    SAND = lambda kk, w0, w1, qq, f0, f1, ux, b: f'Sand(rb, z, {kk}, {w0}, {w1}, {qq}, {f0}, {f1}, {ux}, {b})'
    a_, b__ = (2, 3) if low else (0, 1)
    OSAND = SAND(KO, f'w_of(r{a_})', f'w_of(r{b__})', qo, f'u{a_}', f'u{b__}', 'u10' if low else 'u9', XO)
    VARS = f'{GEO}, +a: Nat, +p: U32, +turn: Nat, ' + ', '.join(f'+r{i}: Run, +u{i}: Nat' for i in oth) + ', +u8: Nat, +u9: Nat, +u10: Nat, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +f: Nat, +w: Nat, +left: Nat, +made: Nat'
    vars_ = f'{geo}, a, p, turn, ' + ', '.join(f'r{i}, u{i}' for i in oth) + ', u8, u9, u10, d, e, qs, qn, f, w, left, made'
    GONE = '+gone: Bool, +kt: Pa.Kept, +j: Nat, +a2: Nat, +p2: U32, +w2: Nat, +left2: Nat, +y: Nat, +mk: Nat'
    gone_ = 'gone, kt, j, a2, p2, w2, left2, y, mk'
    QN = f'Co.shut_for(gone, {q}, Nat.add({q}, 12n))'
    PREM = f"""+road: Mb.Road(rb, s2, 35n, 12n), +spare: Or.Spare(rest, {", ".join(us0)}, f), +ordn: Or.Ord(f, Con{{{m}n, done}}, rest, {", ".join(us0)}, {ub}, {naps}),
  {", ".join(f"+k{i}: {MOK(i, f'u{i}')}" for i in oth)}, +ride: Ride(rb, {X}, {q}), +other: {OSAND},
  +ribi: Ride(ra, bi, e), +lim: Bo.Limits(k, g, l, count_of(bi), e), +dry: Bo.Dry(flag(u8, bi), e, l), +sum: Sum(was, sold, {sum4(mds)}, bs, bn, ks, kn)"""
    prem_ = f'road, spare, ordn, {", ".join(f"k{i}" for i in oth)}, ride, other, ribi, lim, dry, sum'
    WENT = f"""+can: Co.may(gone, Ex.full({X})), +cnt: {{Nat.add(Pa.mine(kt), M.ones(gone)) == Nat.add(Pa.mine({s}), mk) : Nat}}, +same: {{Pa.mine(Pa.flip(kt)) == Pa.mine(Pa.flip({s})) : Nat}},
  duo: Pa.Duo(kt, w2, {wpar}, {QN}, 0n, u{par}, flag({uX}, {X}), z), mine: Mok(t, 0n, h{m}, o{m}, Mill{{a2, p2, j}}, Run{{w2, left2, y, Nat.add(mk, made)}})"""
    went_ = 'can, cnt, same, duo, mine'
    fl = f'flag(turns_if(gone, {uX}, {X}), band_if(gone, {X}))'
    if first:
        nd = f'Pa.Duo(kt, w2, {wpar}, {QN}, 0n, u{par}, _, z)'
        ndp = 'duo'
    else:
        nd = f'Pa.Duo(Pa.flip(kt), {wpar}, w2, {QN}, u{par}, 0n, _, z)'
        ndp = f'Pa.pair_flip(kt, w2, {wpar}, {QN}, 0n, u{par}, flag({uX}, {X}), z, duo)'
    nsand = f'((%Equal.sym(Nat, {fl}, flag({uX}, {X}), Mi.flag_if(gone, {X}, {uX})) : {nd}; {ndp}), Mi.ride_if(gone, {X}, rb, s2, {q}, road, can, ride))'
    good = nest([f'Mi.ord_if{I}(gone, f, Con{{{m}n, done}}, rest, {", ".join(us0)}, {ub}, nap_of(bi), bs, bn, spare, ordn)'] + put([f'k{i}' for i in I4], m, 'mine') + pair(nsand, 'other')
                + [f'(ribi, (lim, (dry, (cold, Ms.back{m}(k, g, l, base, h0, h1, h2, h3, {others_}, bi, u8, d2, e, a2, w2, y, books)))))',
                   f'Ms.sand{m}(gone, ks, kn, bs, bn, was, sold, {", ".join(f"r{i}" for i in oth)}, made, mk, kt, can, cnt, same, sum)'])
    move(f"""# ---- Pulverizer {m} ----

def end{m}({VARS}, {GONE}, {PREM}, {WENT}, done_: {TURN}) -> Fine($con, f, {settle}):
  (+d2, (books, cold)) = done_
  %Equal.sym(G.Work, {settle}, whole({Xn}, Con{{{m}n, done}}, {todon}), Ms.work{m}(gone, {geo}, a, p, turn, kt, j, a2, p2, same)) : Fine($con, f, _)
  ({Xn}, ({Zn("d2")}, ({todon}, (Con{{{m}n, done}}, ({{==}}, {good})))))
""")
    BKN = BK(sum4(as_), sum4(ws_), "d", sum4(us1), sum4(gs_))
    OWNL = '+a10: @le{a <= 10}, +w39: @le{w <= 39}, +full: @le{39 <= 40a + w}'
    REST3 = ', '.join(f'm{i}, r{i}' for i in oth) + ', ' + ', '.join(f'Ms.mok_lim(m{i}, r{i}, t, u{i}, h{i}, o{i}, k{i})' for i in oth)
    move(f"""def mid{m}({VARS}, {GONE}, {PREM}, +po: {{p == o{m} : U32}}, {OWNL}, +cold: Bo.Cold(B.warm_of(tk), k, d), +books: {BKN}, +can: Co.may(gone, Ex.full({X})),
  +cnt: {{Nat.add(Pa.mine(kt), M.ones(gone)) == Nat.add(Pa.mine({s}), mk) : Nat}}, +same: {{Pa.mine(Pa.flip(kt)) == Pa.mine(Pa.flip({s})) : Nat}}, duo: Pa.Duo(kt, w2, {wpar}, {QN}, 0n, u{par}, flag({uX}, {X}), z), wound: C.Wound(t, left2, w2, p2),
  tal: Co.Tally(t, Nat.add(y, h{m}), left2, Nat.add(mk, made)), pace: Co.Pace(t, y, p, p2), +did: Co.Did(y, mk, B.warm_of(tk), a, w, a2, w2)) -> Fine($con, f, {settle}):
  end{m}({vars_}, {gone_}, {prem_}, can, cnt, same, duo, (wound, (tal, ((%po : Co.Pace(t, y, _, p2); pace), Ms.did_lim(y, mk, B.warm_of(tk), a, w, a2, w2, a10, w39, full, did)))),
    Bo.mill_turn(y, mk, B.warm_of(tk), k, g, l, a, w, d, count_of(bi), e, flag(u8, bi), base, h{m}, {rest(as_, m)}, {rest(ws_, m)}, {rest(us1, m)}, {rest(gs_, m)}, a2, w2, w39, lim,
      Ms.three({REST3}), cold, did, Ms.sums{m}(k, g, l, base, h0, h1, h2, h3, {others_}, bi, u8, d, e, a, w, books)))
""")
    NR = f'B.permute(c{m}, near{m}())'
    TD = f'Co.Turned(t, tk, $Parts, {m}n, {NR}, {W0}, {V0}, Ex.full({X}), {wpar}, {q}, Nat.add({q}, 12n), u{par}, flag({uX}, {X}), z, {s}, a, w, h{m}, made, p, r)'
    FACTS = f'+po: {{p == o{m} : U32}}, {OWNL}, +cold: Bo.Cold(B.warm_of(tk), k, d), +books: {BKN}'
    move(f"""def fin{m}({VARS}, {PREM}, {FACTS}, +r: G.Moved, turned: {TD}) -> Fine($con, f, G.settle({m}n, r)):
  (+kt, x1) = turned
  (+j, x2) = x1
  (+gone, x3) = x2
  (+a2, x4) = x3
  (+p2, x5) = x4
  (+w2, x6) = x5
  (+left2, x7) = x6
  (+y, x8) = x7
  (+mk, x9) = x8
  (its, (+can, (+cnt, (+same, (duo, (wound, (tal, (pace, did)))))))) = x9
  %Equal.sym(G.Moved, r, G.Moved{{Co.oven(kt, a2, p2, j), Co.after(gone, {W0}, {V0})}}, its) : Fine($con, f, G.settle({m}n, _))
  mid{m}({vars_}, {gone_}, {prem_}, po, a10, w39, full, cold, books, can, cnt, same, duo, wound, tal, pace, did)
""")
    UPD = f'G.update(Some{{{near}}}, Co.oven({s}, a, p, turn), $Parts, tk, {m}n, {W0})'
    od = f'Pa.Duo({K}, {"w, " + wpar if first else wpar + ", w"}, {q}, {"1n, u" + str(par) if first else "u" + str(par) + ", 1n"}, flag({uX}, {X}), z)'
    dd = 'duo' if first else f'Pa.pair_flip({K}, {wpar}, w, {q}, u{par}, 1n, flag({uX}, {X}), z, duo)'
    ORD1 = f'Or.Ord(1n+f, done, Con{{{m}n, rest}}, {", ".join(us1)}, {ub}, {naps})'
    gs7 = ', '.join(['{==}'] * 7)
    P2 = PREM.split('+ordn: ')[0].split('+spare')[0]
    P3 = PREM[PREM.index(f'+k{oth[0]}:'):]
    move(f"""def go{m}({VARS}, {P2}+ord: {ORD1},
  {P3}, {FACTS}, +beat: Co.Beat(B.fire_of(tk), z), duo: {od}, +wound: C.Wound(t, left, w, p), +tal: Co.Tally(t, h{m}, left, made)) -> Fine($con, f, G.settle({m}n, {UPD})):
  fin{m}({vars_}, road, Or.ord_spare({m}n, f, done, rest, {", ".join(us1)}, {ub}, {", ".join(us0)}, {ub}, {naps}, ord, one{m}({", ".join(f"u{i}" for i in oth)})), Or.ord_go({m}n, f, done, rest, {", ".join(us1)}, {ub}, {", ".join(us0)}, {ub}, {naps}, ord, {gs7}),
    {", ".join(f"k{i}" for i in oth)}, ride, other, ribi, lim, dry, sum, po, a10, w39, full, cold, books, {UPD},
    Co.pulverizer_turn(t, tk, $Parts, {m}n, {NR}, {W0}, {V0}, Ex.full({X}), {wpar}, {q}, Nat.add({q}, 12n), u{par}, flag({uX}, {X}), z, {s}, a, w, h{m}, made, p, turn, left,
      On.most{par}(1n+f, done, Con{{{m}n, rest}}, {", ".join(us1)}, {ub}, {naps}, ord), Ms.flag_most({uX}, {X}, On.most{I}(1n+f, done, Con{{{m}n, rest}}, {", ".join(us1)}, {ub}, {naps}, ord)), beat,
      Ex.exits{m}($prs, {ST(ms, kold, bold)}, done, rest, sold, tk), Mi.gate_now(Ex.full({X}), {X}, rb, s2, {q}, road, {{==}}, ride), {dd}, wound, tal))
""")
    ONE = f'def one{m}({", ".join(f"+u{i}: Nat" for i in oth)}) -> {{Nat.add({us1[0]}, Nat.add({us1[1]}, Nat.add({us1[2]}, {us1[3]}))) == 1n+Nat.add({us0[0]}, Nat.add({us0[1]}, Nat.add({us0[2]}, {us0[3]}))) : Nat}}:'
    L = [us1, us0]
    e1 = lambda xs: S4([x.replace('1n', '1').replace('0n', '0') for x in xs])
    ONES.append(ONE + f"""
  A.le_antisym(Nat.add({us1[0]}, Nat.add({us1[1]}, Nat.add({us1[2]}, {us1[3]}))), 1n+Nat.add({us0[0]}, Nat.add({us0[1]}, Nat.add({us0[2]}, {us0[3]}))), @lin{{{e1(us1)} <= 1 + ({e1(us0)})}}, @lin{{1 + ({e1(us0)}) <= {e1(us1)}}})
""")
    # with all that is known of a state
    UV = ', '.join(f'+u{i}: Nat' for i in I4)
    uv = [f'u{i}' for i in I4]
    r_ = put([f'r{i}' for i in I4], m, 'Run{w, left, y0, made}')
    gx = put(gs_, m, f'Nat.add(y0, h{m})')
    XX = f'St{{{ST(ms, kold, bold)}, sold}}'
    ZZ = f'Gh{{{", ".join(r_)}, d, e, qs, qn, {", ".join(uv)}, {ub}}}'
    BO_ = lambda u, g_: BK(sum4(as_), sum4(ws_), 'd', sum4(put(uv, m, u)), sum4(put(gs_, m, g_)))
    ow = f'(%one : Or.Ord(1n+f, done, Con{{{m}n, rest}}, {", ".join(put(uv, m, "_"))}, {ub}, {naps}); ord)'
    duoh = f'Pa.Duo({K}, {"w, " + wpar if first else wpar + ", w"}, {q}, {"_, u" + str(par) if first else "u" + str(par) + ", _"}, flag({uX}, {X}), z)'
    KM = f'Mok(t, u{m}, h{m}, o{m}, Mill{{a, p, turn}}, Run{{w, left, y0, made}})'
    CALL.append((f"""def turn{m}({VARS}, +u{m}: Nat, +y0: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +beat: Co.Beat(B.fire_of(tk), z), good: Good($con, 1n+f, {XX}, {ZZ}, Con{{{m}n, rest}}, done)) -> Fine($con, f, G.settle({m}n, {UPD})):
  (+ord, (+k0, (+k1, (+k2, (+k3, (ss, (sn, (sc, su)))))))) = good
  back_one{m}({vars_}, u{m}, y0, road, beat, On.own{m}(1n+f, done, rest, {", ".join(uv)}, {ub}, {naps}, ord), ord, k0, k1, k2, k3, {"ss, sn" if low else "sn, ss"}, sc, su)
""", f"""def back_one{m}({VARS}, +u{m}: Nat, +y0: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +beat: Co.Beat(B.fire_of(tk), z), own: M.Both({{Nat.is_eq(0n, 60n) == False{{}} : Bool}}, {{u{m} == 1n : Nat}}), +ord: Or.Ord(1n+f, done, Con{{{m}n, rest}}, {", ".join(uv)}, {ub}, {naps}),
  {", ".join(f"+k{i}: {KM if i == m else MOK(i, f'u{i}')}" for i in I4)}, this: {SAND(K, "w" if first else wpar, wpar if first else "w", q, f"u{min(m, par)}", f"u{max(m, par)}", uX, X)}, +other: {OSAND},
  scrap: Scrap(tk, ra, k, g, l, base, {sum4(as_)}, {sum4(ws_)}, {sum4(uv)}, {sum4(gx)}, d, e, u8, bi), +sum: Sum(was, sold, {sum4(mds)}, bs, bn, ks, kn)) -> Fine($con, f, G.settle({m}n, {UPD})):
  (no, +one) = own
  (duo, +ride) = this
  (+ribi, (+lim, (+dry, (+cold, books)))) = scrap
  now{m}({vars_}, u{m}, y0, road, beat, one, ord, {", ".join(f"k{i}" for i in oth)}, duo, ride, other, ribi, lim, dry, cold, books, sum, mok_now(t, h{m}, o{m}, a, p, turn, w, left, y0, made, (%one : Mok(t, _, h{m}, o{m}, Mill{{a, p, turn}}, Run{{w, left, y0, made}}); k{m})))
""", f"""def now{m}({VARS}, +u{m}: Nat, +y0: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +beat: Co.Beat(B.fire_of(tk), z), +one: {{u{m} == 1n : Nat}}, +ord: Or.Ord(1n+f, done, Con{{{m}n, rest}}, {", ".join(uv)}, {ub}, {naps}),
  {", ".join(f"+k{i}: {MOK(i, f'u{i}')}" for i in oth)}, duo: {duoh.replace("_, u" if first else ", _", f"u{m}, u" if first else f", u{m}")}, +ride: Ride(rb, {X}, {q}), +other: {OSAND},
  +ribi: Ride(ra, bi, e), +lim: Bo.Limits(k, g, l, count_of(bi), e), +dry: Bo.Dry(flag(u8, bi), e, l), +cold: Bo.Cold(B.warm_of(tk), k, d), +books: {BK(sum4(as_), sum4(ws_), "d", sum4(uv), sum4(gx))}, +sum: Sum(was, sold, {sum4(mds)}, bs, bn, ks, kn),
  mine: Now(t, h{m}, o{m}, a, p, w, left, y0, made)) -> Fine($con, f, G.settle({m}n, {UPD})):
  (+ye, (+po, (+wound, (+tal, (+a10, (+w39, full)))))) = mine
  go{m}({vars_}, road, {ow}, {", ".join(f"k{i}" for i in oth)}, ride, other, ribi, lim, dry, sum, po, a10, w39, full, cold,
    (%one : {BO_("_", f"h{m}")}; (%ye : {BO_(f"u{m}", f"Nat.add(_, h{m})")}; books)), beat, (%one : {duoh}; duo), wound, tal)
"""))

if not SUMS:
    want = [int(x) for x in sys.argv[2:]] or list(I4)
    echo(IMPORTS + HEAD)
    for m in want:
        echo(ONES[m])
        echo('\n'.join(MOVES[m]))
        echo('\n'.join(reversed(CALL[m])))
