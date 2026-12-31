# Writes src_bend/PyraPairDump.bend, PyraPairCookA.bend and PyraPairCookB.bend: a mixer's turn keeps the invariant
# of PyraPairInv.bend. A turn has two halves: it cooks (and offers what it made), then it offers from its store.
from pairlib import *
def lin(goal, *hy, **at): return '@lin{{ ' + ' ||| '.join([goal] + [f'{h} :: {p}' for h, p in hy] + [f'{k} := {v}' for k, v in at.items()]) + ' }}'
NM = 'LSCOxyz'
def sleeps(**k): return {f'o{n}': f"Or.slept({'Lo.nap(%s)' % k.get(n, n) if n in 'LSCO' else n})" for n in NM}
SUM = 'oL + (oS + (oC + (oO + (ox + (oy + oz)))))'
TW = lambda O='O': f'Nat.mul(2n, Or.slept(Lo.nap({O})))'
MXN = 'a s c k p tn'.split()
def own(j): return [n + str(j) for n in MXN]
OM = ', '.join(f"+o{n}: {'U32' if n == 'p' else 'Nat'}" for n in MXN); OMA = ', '.join('o' + n for n in MXN); OMX = 'Pa.Mx{' + OMA + '}'
def oldwork(j, **k):
    a = [mx('0', **k), mx('1', **k)]; a[j] = OMX
    g = lambda n: k.get(n, n)
    return f"Pa.work({', '.join(a)}, {', '.join(g(n) for n in 'LSCOxyz')}, {g('done')}, {g('todo')}, {g('sold')})"
def moved(j, **k): return f"G.Moved{{Pa.mix({mx(str(j), **k)}), {oldwork(j, **k)}}}"
MID = lambda j, f='f', **k: f"Mid_{'ab'[j]}({CTXA}, {f}, {S_(**k)})"
def midbody(j):
    u, z = ('ua', 'za') if j == 0 else ('ub', 'zb')
    return body(done=f'{j}n <> done', o=TW(), pre='Iv.', **{u: '0n', z: 'Unit'})
STP = 'Iv.St{' + ', '.join('+' + n for n, _ in ST) + '}'
SIDE = lambda j: f"Pa.near(c{'ab'[j]}, Pa.sides_{'ab'[j]}())"
DUMP = lambda j, w, fire='B.fire_of(t)': f'G.dump({fire}, {P}, t, {j}n, {SIDE(j)}, {w})'
UNL = lambda j, tu, w: f'G.unload({P}, t, {j}n, {SIDE(j)}, {tu}, G.only(3n, None{{}}), {w})'
WAKE = 'M.wake(Nat.is_eq(vbn, 60n), 9n, todo)'; OO, ON_ = 'On.Bt{vb, vbw, vbn}', 'On.Bt{Li.push(vb), vbw, 0n}'
UP = 'Nat.add(uo, M.ones(Nat.is_eq(vbn, 60n)))'
P = P.replace('parts(', 'Pa.parts(') if 'Pa.' not in P else P
out = IMP2 + f'''import ./PyraFeed.bend as Fe
import ./PyraPairInv.bend as Iv
import ./PyraPairOut.bend as Ot

# The turn of a mixer in the 4x3 with two mixers: what is true between its two halves
# (it cooks, then it offers from its store), and the second half.
# Written by explore/pyratite/gen_pairmix.py and fill.py.

# ---- Between the halves ----

# Like Iv.Inv, with the mixer's visit counted, and nothing said yet about its store.
'''
for j in (0, 1):
    L = 'ab'[j]
    out += f'''def Mid_{L}({CTX}, +f: Nat, {SD}) -> Data:
{midbody(j)}

def Mid_{L}_st({CTX}, +f: Nat, x: Iv.St) -> Data:
  match x:
    case {STP}:
      {MID(j)}

def moved_{L}({OM}, x: Iv.St) -> G.Moved:
  match x:
    case {STP}:
      {moved(j)}

# The first half gives a state in short form. o..: the mixer before its turn.
def Cooked_{L}({CTX}, +f: Nat, {OM}, +w: G.Moved) -> Data:
  Sigma<&2, &2, Iv.St, x => M.Both({{w == moved_{L}({OMA}, x) : G.Moved}}, Mid_{L}_st({CTXA}, f, x))>

'''
out += f'''# ---- Small laws ----

def twice(+n: Bool) -> T.Le(Nat.mul(2n, M.ones(n)), 1n+M.ones(n)):
  +h = {{Lo.slept_most(n) : T.Le(M.ones(n), 1n)}}
  {lin('2*x <= 1 + x', ('x <= 1','h'), x='M.ones(n)')}

def way_more(+b: Li.Pos, +low: U32, +rs: +List<Ta.Page>, +m: Nat, +e: Nat, +uo: Nat, +n: Nat, w: Ex.Way(b, low, rs, m, e, uo)) -> Ex.Way(b, low, rs, m, e, Nat.add(uo, n)):
  (+v, kg) = w
  (k, +g) = kg
  +x = {{Ta.pred_le(Nat.add(Nat.mul(m, 5n), Nat.add(e, uo)), Nat.add(Nat.mul(m, 5n), Nat.add(e, Nat.add(uo, n))), {lin('x + (e + uo) <= x + (e + (uo + n))', x='Nat.mul(m, 5n)')}) : T.Le(Ex.due(m, e, uo), Ex.due(m, e, Nat.add(uo, n)))}}
  (v, (k, A.le_trans(v, Ex.due(m, e, uo), Ex.due(m, e, Nat.add(uo, n)), g, x)))

def out_more(x: On.Bt, +rs: +List<Ta.Page>, +m: Nat, +e: Nat, +uo: Nat, +n: Nat, w: Ex.Out(x, rs, m, e, uo)) -> Ex.Out(x, rs, m, e, Nat.add(uo, n)):
  match x:
    case On.Bt{{+b, +low, +nap}}:
      (d, g) = w
      (d, way_more(b, low, rs, m, e, uo, n, g))

def sell_more(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +n2: Nat, +V: Nat, +h: T.Le(n, n2), +s: Iv.Sell(tm, lagS, r, D, lag, n, V)) -> Iv.Sell(tm, lagS, r, D, lag, n2, V):
  match tm:
    case M.Nominal{{}}:
      +g = {{A.mul_le_mul_r(n, n2, V, h) : T.Le(Nat.mul(n, V), Nat.mul(n2, V))}}
      {lin('lagS + R <= lag + (X + 158*D)', ('lagS + R <= lag + (Y + 158*D)','s'), ('Y <= X','g'), R='Nat.mul(r, D)', X='Nat.mul(n2, V)', Y='Nat.mul(n, V)')}
    case M.Float{{}}:
      Unit{{}}

def one_more.of(+n: Nat, +k: Nat, -X: Data, h: M.Both({{k == n : Nat}}, X)) -> T.Le(n, k):
  (x, y) = h
  A.le_of_eq(n, k, Equal.sym(Nat, k, n, x))

def one_more(+b: Li.Pos, +low: U32, +h: M.Yes(Li.takes(b, low))) -> T.Le(1n+Li.count(b), Li.count(Li.push(b))):
  one_more.of(1n+Li.count(b), Li.count(Li.push(b)), M.Yes(Li.some(Li.push(b))), Fe.push_count(b, low, h))

'''
PEND = lambda K, m, r, u: f'240*({K}) + (80*({m}) + (16*e + 3*({u}))) <= 86 + 3*({r})'
NAPL = lambda **k: naps('Iv.', **k)
for j in (0, 1):
    L = 'ab'[j]; u = 'u' + L; kj, ko = f'k{j}', f'k{1-j}'; uz = {u: '0n'}
    K = lambda x: f'{x} + k1' if j == 0 else f'k0 + {x}'
    U0 = '0 + ub' if j == 0 else 'ua + 0'
    pnl = lambda K2, m2, k_: f'Ex.Pend({m2}, e, ' + (f'{K2}, k1' if j == 0 else f'k0, {K2}') + ', r0, r1, ' + ('0n, ub)' if j == 0 else 'ua, 0n)')
    atom = lambda K2: {}
    out += f'''# ---- Mixer {L.upper()} ----

# Its offer, for any state of the belts that bring items. tu: its turn number.
def gives_{L}(c: Bool, +tu: Nat, {dec(ENV)}, {dec(MX)}, L: On.Bt, S: On.Bt, C: On.Bt, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +z: Nat, {dec(LISTS)}, +g: {{Li.takes(vb, vbw) == c : Bool}}) ->
    Ot.Gone({work(O=OO)}, {work(O=ON_, todo=WAKE)}, c, {UNL(j, 'tu', work(O=OO))}):
  match L S C:
    case On.Bt{{+lb, +lbw, +lbn}} On.Bt{{+sb, +sbw, +sbn}} On.Bt{{+qb, +qbw, +qbn}}:
      Ot.gives_{L}(c, tu, {arg(ENV)}, {arg(MX)}, lb, lbw, lbn, sb, sbw, sbn, qb, qbw, qbn, vb, vbw, vbn, x, y, z, {arg(LISTS)}, g)

# The outlet belt has got an item from the mixer.
def order_{L}(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {', '.join('+' + n + ': Nat' for n in UN)}, +L: On.Bt, +S: On.Bt, +C: On.Bt, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +z: Nat,
  h: Od.Ord(f, {j}n <> done, todo, {us(**uz)}, {aw(O=OO)}, {NAPL(O=OO)}, {TW(OO)})) -> Od.Ord(f, {j}n <> done, {WAKE}, {us(**uz, uo=UP)}, {aw(O=ON_)}, {NAPL(O=ON_)}, 0n):
  %Lo.ones_two(Nat.is_eq(vbn, 60n)) : Od.Ord(f, {j}n <> done, {WAKE}, {us(**uz, uo=UP)}, {', '.join(('_' if n == 'O' else f'Or.awake(Lo.nap({n}))') for n in 'LSCO')}, {NAPL(O=ON_)}, 0n)
  Od.ord_wake_9(Nat.is_eq(vbn, 60n), f, {j}n <> done, todo, {us(**uz)}, {aw(O=OO)}, {NAPL(O=OO)}, {TW(OO)}, {NAPL(O=ON_)}, 0n, h,
    {lin(f'oO + (oL + (oS + (oC + (0 + (ox + (oy + oz)))))) <= {SUM}', **sleeps(O=OO))}, {lin('2*x + 0 <= 2*x', x='M.ones(Nat.is_eq(vbn, 60n))')})

def order_end_{L}(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {', '.join('+' + n + ': Nat' for n in UN)}, {', '.join(f'+v{n}: Nat' for n in 'lsco')}, +s: Nat, +o: Nat,
  h: Od.Ord(f, {j}n <> done, todo, {us(**uz)}, vl, vs, vc, vo, s, Nat.mul(2n, o))) -> Od.Ord(f, {j}n <> done, todo, {us(**uz)}, vl, vs, vc, vo, s, o):
  Od.ord_less(f, {j}n <> done, todo, {us(**uz)}, vl, vs, vc, vo, s, Nat.mul(2n, o), s, o, h, A.le_refl(s), {lin('o <= 2*o')})

def settled_{L}({dec(ENV)}, {dec(MX)}, {OM}, {dec([z for z in WST if z[0] in 'LSCOxyz'])}, {dec(LISTS)}) -> {{G.settle({j}n, {moved(j)}) == {work(done=f'{j}n <> done')} : G.Work}}:
  {{==}}

# The second half changes nothing.
def stays_{L}({CTX}, +f: Nat, {OM}, {SD}, inv: {MID(j)}, +cal: Ex.Calm(m, e, 0n, k{j}), +h: {{{DUMP(j, moved(j))} == {moved(j)} : G.Moved}}) -> {RES(f'G.settle({j}n, {DUMP(j, moved(j))})', 'Iv.')}:
{split(vz=('zA', 'zB'))}  %Equal.sym(G.Moved, {DUMP(j, moved(j))}, {moved(j)}, h) : {RES(f'G.settle({j}n, _)', 'Iv.')}
  (Iv.St{{{S_(done=f'{j}n <> done', **uz)}}}, (settled_{L}({arg(ENV)}, {arg(MX)}, {OMA}, L, S, C, O, x, y, z, {arg(LISTS)}),
    {pack(vo=f"order_end_{L}(f, done, todo, {us()}, {aw()}, {NAPL()}, {SL()}, vo)", vz='(cal, zB)' if j == 0 else '(zA, cal)')}))

def pend_{L}(+m: Nat, +e: Nat, +k0: Nat, +k1: Nat, +r0: Nat, +r1: Nat, +ua: Nat, +ub: Nat, +h: {pnl('1n+' + kj, 'm', 0)}) -> {pnl(kj, '3n+m', 0)}:
  {lin(PEND(K(kj), '3 + m', 'r0 + r1', U0), (PEND(K('(1 + ' + kj + ')'), 'm', 'r0 + r1', U0), 'h'))}

def store_{L}(+k0: Nat, +k1: Nat, +b: Li.Pos, +low: U32, +h: M.Yes(Li.takes(b, low))) -> T.Le(Nat.add(Li.count(b), {'Nat.add(1n+k0, k1)' if j == 0 else 'Nat.add(k0, 1n+k1)'}), Nat.add(Li.count(Li.push(b)), Nat.add(k0, k1))):
  +g = {{one_more(b, low, h) : T.Le(1n+Li.count(b), Li.count(Li.push(b)))}}
  {lin(f"n + ({K('(1 + ' + kj + ')')}) <= n2 + (k0 + k1)", ('1 + n <= n2','g'), n='Li.count(b)', n2='Li.count(Li.push(b))')}

'''
    SU = lambda **k: S_(**{kj: f'1n+{kj}', 'O': OO, **k})
    OMXW = oldwork(j, O=OO, **{kj: f'1n+{kj}'}); OW2 = oldwork(j, O=ON_, todo=WAKE, **{kj: f'1n+{kj}'})
    MV = moved(j, O=OO, **{kj: f'1n+{kj}'})
    SDk = dec([z for z in ST if z[0] not in ('O',)])
    noO = [z for z in ST if z[0] != 'O']
    HELD = [f'{n}{j}' for n in 'asc'] + [f'1n+{kj}']
    DMP = f"G.dumped(got, Rs.pyratite_mixer(), [{', '.join(HELD)}], p{j}, tn{j}, {OMXW})"
    M2 = moved(j, O=ON_, todo=WAKE, **{f'tn{j}': 'g'})
    st2 = S_(**{'O': ON_, 'todo': WAKE, f'tn{j}': 'g', 'm': '3n+m', 'uo': UP, 'done': f'{j}n <> done', **uz})
    TB = [n for n in ('zA', 'zB')]
    zz = f"(Ex.calm_more(3n+m, e, {'0n' if j == 0 else 'ua'}, k0, A.zero_le(2n+m)), Ex.calm_more(3n+m, e, {'0n' if j == 1 else 'ub'}, k1, A.zero_le(2n+m)))"
    out += f'''# The second half puts an item on the belt.
def puts_{L}({CD}, +f: Nat, {OM}, {dec(noO)}, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: {MID(j, **{kj: f'1n+{kj}', 'O': OO})}, +tk: M.Yes(Li.takes(vb, vbw)), +g: Nat, +h: {{{DUMP(j, MV)} == {M2} : G.Moved}}) -> {RES(f'G.settle({j}n, {DUMP(j, MV)})', 'Iv.')}:
{split()}  %Equal.sym(G.Moved, {DUMP(j, MV)}, {M2}, h) : {RES(f'G.settle({j}n, _)', 'Iv.')}
  (Iv.St{{{st2}}}, (settled_{L}({arg(ENV)}, {arg(MX, **{f'tn{j}': 'g'})}, {OMA}, L, S, C, {ON_}, x, y, z, done, {WAKE}, sold),
    {pack(vo=f'order_{L}(f, done, todo, {us()}, L, S, C, vb, vbw, vbn, x, y, z, vo)', vz=zz,
      vu=f'out_more({ON_}, rsO, 3n+m, e, uo, M.ones(Nat.is_eq(vbn, 60n)), Ex.out_put(rsO, On.slow(), mO, okO, jO, upO, vb, vbw, vbn, m, e, uo, vu, tk))',
      vp=f'pend_{L}(m, e, k0, k1, r0, r1, ua, ub, vp)',
      ve=f"sell_more(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Li.count(vb), {'Nat.add(1n+k0, k1)' if j == 0 else 'Nat.add(k0, 1n+k1)'}), Nat.add(Li.count(Li.push(vb)), Nat.add(k0, k1)), V, store_{L}(k0, k1, vb, vbw, tk), ve)")}))

def puts_{L}.go({CD}, +f: Nat, {OM}, {dec(noO)}, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: {MID(j, **{kj: f'1n+{kj}', 'O': OO})}, +tk: M.Yes(Li.takes(vb, vbw)), +fi: {{B.fire_of(t) == True{{}} : Bool}},
  gv: Ot.Gone({OMXW}, {OW2}, True{{}}, {UNL(j, f'tn{j}', OMXW)})) -> {RES(f'G.settle({j}n, {DUMP(j, MV)})', 'Iv.')}:
  (+g, +h) = gv
  puts_{L}({CA}, f, {OMA}, {arg(noO)}, vb, vbw, vbn, inv, tk, g, (%Equal.sym(Bool, B.fire_of(t), True{{}}, fi) : {{{DUMP(j, MV, '_')} == {M2} : G.Moved}};
    %Ta.sub_none(k{j}) : {{{DUMP(j, MV, 'True{}')} == {moved(j, O=ON_, todo=WAKE, **{f'tn{j}': 'g', kj: '_'})} : G.Moved}};
    St.dumps({P}, t, {j}n, {SIDE(j)}, a{j}, s{j}, c{j}, k{j}, p{j}, tn{j}, {OMXW}, Some{{G.Sent{{g, 3n, {OW2}}}}}, h)))

def waits_{L}({CD}, +f: Nat, {OM}, {dec(noO)}, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: {MID(j, **{kj: f'1n+{kj}', 'O': OO})}, +fi: {{B.fire_of(t) == True{{}} : Bool}}, +lm: T.Le(1n, m), +h: {{{UNL(j, f'tn{j}', OMXW)} == None{{}} : Maybe<&2, G.Sent>}}) -> {RES(f'G.settle({j}n, {DUMP(j, MV)})', 'Iv.')}:
  stays_{L}({CTXA}, f, {OMA}, {SU()}, inv, Ex.calm_more(m, e, 0n, 1n+k{j}, lm), (%Equal.sym(Bool, B.fire_of(t), True{{}}, fi) : {{{DUMP(j, MV, '_')} == {MV} : G.Moved}};
    St.dumps({P}, t, {j}n, {SIDE(j)}, a{j}, s{j}, c{j}, k{j}, p{j}, tn{j}, {OMXW}, None{{}}, h)))

def uo_{L}({CTX}, +f: Nat, {SD}, inv: {MID(j)}) -> T.Le(uo, 1n):
{split()}  Lo.seat_most(Tu.Of{{9n}}, {j}n <> done, todo, Or.awake(Lo.nap(O)), uo, 1n, Od.seat_9(f, {j}n <> done, todo, {us(**uz)}, {aw()}, {NAPL()}, {TW()}, vo), Lo.slept_most(Bool.not(Nat.is_eq(Lo.nap(O), 60n))))

def way_{L}({CTX}, +f: Nat, {dec(noO)}, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: {MID(j, O=OO)}) -> Ex.Way(vb, vbw, rsO, m, e, uo):
{split(vu=('d', 'g'))}  g

def at_zero(+e: Nat, +t: B.Tick, +fF: {{B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}}, +c: Bool, +fi: {{B.fire_of(t) == c : Bool}}) -> {{Nat.is_eq(e, 0n) == c : Bool}}:
  %fF : {{_ == c : Bool}}
  fi

'''.replace('def at_zero', 'def at_zero_' + L)
    wy = f"way_{L}({CTXA}, f, {arg(noO, **{kj: f'1n+{kj}'})}, vb, vbw, vbn, inv)"
    out += f'''def shut_{L}(+rs: +List<Ta.Page>, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, True{{}})), +b: Li.Pos, +low: U32, +m: Nat, e: Nat, +uo: Nat, w: Ex.Way(b, low, rs, m, e, uo), +h: M.No(Li.takes(b, low)), +hu: T.Le(uo, 1n), +z: {{Nat.is_eq(e, 0n) == True{{}} : Bool}}) -> T.Le(1n, m):
  match e:
    case 0n:
      Ex.shut_more(rs, On.slow(), mO, ok, b, low, m, uo, w, h, hu)
    case 1n+j:
      Empty.absurd(T.Le(1n, m), M.clash(z))

def fires_{L}(c: Bool, {CD}, +f: Nat, {OM}, {dec(noO)}, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +inv: {MID(j, **{kj: f'1n+{kj}', 'O': OO})}, +fi: {{B.fire_of(t) == True{{}} : Bool}}, +tk: {{Li.takes(vb, vbw) == c : Bool}}) -> {RES(f'G.settle({j}n, {DUMP(j, MV)})', 'Iv.')}:
  match c:
    case True{{}}:
      puts_{L}.go({CA}, f, {OMA}, {arg(noO)}, vb, vbw, vbn, inv, tk, fi, gives_{L}(True{{}}, tn{j}, {arg(ENV)}, {arg(MX, **{n + str(j): 'o' + n for n in MXN})}, L, S, C, vb, vbw, vbn, x, y, z, {arg(LISTS)}, tk))
    case False{{}}:
      waits_{L}({CA}, f, {OMA}, {arg(noO)}, vb, vbw, vbn, inv, fi, shut_{L}(rsO, mO, okO, vb, vbw, m, e, uo, {wy}, tk, uo_{L}({CTXA}, f, {SU()}, inv), at_zero_{L}(e, t, fF, True{{}}, fi)),
        gives_{L}(False{{}}, tn{j}, {arg(ENV)}, {arg(MX, **{n + str(j): 'o' + n for n in MXN})}, L, S, C, vb, vbw, vbn, x, y, z, {arg(LISTS)}, tk))

# The second half of the turn.
def dump_{L}(c: Bool, {CD}, +f: Nat, {OM}, {SD.replace(f'+{kj}: Nat', f'{kj}: Nat').replace('+O: On.Bt', 'O: On.Bt')}, +inv: {MID(j)}, +fi: {{B.fire_of(t) == c : Bool}}) -> {RES(f'G.settle({j}n, {DUMP(j, moved(j))})', 'Iv.')}:
  match c {kj} O:
    case False{{}} {kj} O:
      stays_{L}({CTXA}, f, {OMA}, {SA}, inv, Ex.calm_early(m, e, 0n, {kj}, at_zero_{L}(e, t, fF, False{{}}, fi)),
        St.no_dump(B.fire_of(t), {P}, t, {j}n, {SIDE(j)}, a{j}, s{j}, c{j}, k{j}, p{j}, tn{j}, {oldwork(j)}, (%Equal.sym(Bool, B.fire_of(t), False{{}}, fi) : {{Bool.not(_) || Nat.is_eq({kj}, 0n) == True{{}} : Bool}}; {{==}})))
    case True{{}} 0n O:
      stays_{L}({CTXA}, f, {OMA}, {S_(**{kj: '0n'})}, inv, Ex.calm_none(m, e, 0n),
        St.no_dump(B.fire_of(t), {P}, t, {j}n, {SIDE(j)}, a{j}, s{j}, c{j}, 0n, p{j}, tn{j}, {oldwork(j, **{kj: '0n'})}, Lo.or_right(Bool.not(B.fire_of(t)), True{{}}, {{==}})))
    case True{{}} 1n++{kj} On.Bt{{+vb, +vbw, +vbn}}:
      fires_{L}(Li.takes(vb, vbw), {CA}, f, {OMA}, {arg(noO)}, vb, vbw, vbn, inv, fi, {{==}})

'''
if __name__ == '__main__': open('explore/pyratite/src_bend/PyraPairDump.bend', 'w').write(out.replace(f'case False{{}} k0 O:', 'case False{} +k0 +O:').replace('case False{} k1 O:', 'case False{} +k1 +O:').replace('case True{} 0n O:', 'case True{} 0n +O:'))
