# Writes src_bend/SurgeStill.bend, SurgeBelts.bend, SurgeBelts2.bend and SurgeExit.bend: what the visits of the
# belts and of the blocks without an update do to the invariant.
from loopdefs import *
o_ = mk('Iv.'); inv, RES, ORD, NAPS, AW, SO, AWL = o_.inv, o_.RES, o_.ORD, o_.NAPS, o_.AW, o_.SO, o_.AWL
V = 'Iv.'; NOTE = '# Written by explore/surge/gen/gen_belts.py and fill.py.\n'
def go(i, k=None, us=None, new=None):
    """The order when block i was visited and stays awake (k: its belt as it was)."""
    k = k or {}
    return f"Or.ord_go({i}n, f, done, todo, {uargs()}, {uargs(**(us or {}))}, {AW(**k)}, {NAPS(**k)}, {SO(**k)}, vo, " + ', '.join('o2' if us and f'u{j}' in us else '{==}' for j in range(6)) + ', {==})'
# ---- blocks that do nothing, and the supply's belts ----
s = imports('A', 'B', 'G', 'M', 'Be', 'In', 'Li', 'On', 'Oc', 'Or', 'Se', 'Iv', 'Su', 'Ta', 'Tu', 'T') + '''
# The node, the sink and the supply's empty belts keep the invariant of SurgeInv.bend.
''' + NOTE + '\n'
for i in (6, 11):
    s += f'''def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
{split()}  (Iv.St{{{S_(done=f'{i}n <> done')}}}, (Se.still_{i}({ENVA}, {MXA}, {barg()}, {', '.join(XS)}, done, todo, sold),
    {pack(vo=go(i))}))

'''
for j in I:
    i, X = BACK[j], f'x{j}'; T_ = f'Se.tire({X})'
    s += f'''def vis_{i}.at(cc: Bool, {CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}, +g: {{Nat.is_eq({T_}, 60n) == cc : Bool}}) -> {RES(vis(i))}:
  match cc:
    case True{{}}:
{split('      ')}      (Iv.St{{{S_(**{X: T_, 'todo': 'M.swap(todo)'})}}}, (Se.sleep_{i}({ENVA}, {MXA}, {barg()}, {', '.join(XS)}, done, todo, sold, g),
        {pack(vo=f"Or.ord_nap({i}n, f, done, todo, {uargs()}, {uargs()}, {AW()}, {AW()}, {NAPS()}, {SO()}, {NAPS(**{X: T_})}, {SO()}, vo, " + '{==}, ' * 13 + naplin(X, T_, 1, f'Iv.slept_most(Nat.is_eq({T_}, 60n))', None, V) + f', A.le_succ({SO()}))')}))
    case False{{}}:
{split('      ')}      (Iv.St{{{S_(**{X: T_, 'done': f'{i}n <> done'})}}}, (Se.idle_{i}({ENVA}, {MXA}, {barg()}, {', '.join(XS)}, done, todo, sold, g),
        {pack(vo=f"Iv.ord_less(f, {i}n <> done, todo, {uargs()}, {AW()}, {NAPS()}, {SO()}, {NAPS(**{X: T_})}, {SO()}, {go(i)}, " + naplin(X, T_, 0, f'Iv.ones_of(Nat.is_eq({T_}, 60n), False{{}}, g, 0n, {{==}})', None, V) + f', A.le_refl({SO()}))')}))

def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  vis_{i}.at(Nat.is_eq({T_}, 60n), {CTXA}, f, {SA}, inv, {{==}})

'''
write('SurgeStill', s)
# ---- belts ----
def seq(i, X, OPEN, NEW, oX=False):
    """The order after a visit that leaves belt i awake. NF: that its new nap isn't 60."""
    aw = AWL(**{X: OPEN}); k5 = J5.index(i); aw[k5] = '_'; us = {f'u{i}': '0n'}; O_ = {X: OPEN}; N_ = {X: NEW}
    last = f'A.le_refl({SO()})' if not oX else f'A.le_trans({SO(**N_)}, 0n, {SO(**O_)}, Iv.ones_of(Nat.is_eq(Iv.nap({NEW}), 60n), False{{}}, NF, 0n, {{==}}), A.zero_le({SO(**O_)}))'
    return f"(%Iv.awake_as(n, Iv.nap({NEW}), False{{}}, o1, NF) : Or.Ord(f, {i}n <> done, todo, {uargs(**us)}, {', '.join(aw)}, {NAPS(**N_)}, {SO(**N_)}); Iv.ord_less(f, {i}n <> done, todo, {uargs(**us)}, {AW(**O_)}, {NAPS(**O_)}, {SO(**O_)}, {NAPS(**N_)}, {SO(**N_)}, {go(i, O_, us)}, {naplin(X, NEW, 0, f'Iv.ones_of(Nat.is_eq(Iv.nap({NEW}), 60n), False{{}}, NF, 0n, {{==}})', OPEN, V)}, {last}))"
def nap_(i, X, OPEN, NEW, oX=False):
    O_, N_ = {X: OPEN}, {X: NEW}; us = {f'u{i}': '0n'}
    es = ', '.join('Iv.awake_off(n, 1n+n, o1, g)' if j == i else '{==}' for j in J5)
    last = f'A.le_succ({SO()})' if not oX else 'A.le_trans(Oc.slept(1n+n), 1n, 1n+Oc.slept(n), Iv.slept_most(Nat.is_eq(1n+n, 60n)), A.zero_le(Oc.slept(n)))'
    return f"Or.ord_nap({i}n, f, done, todo, {uargs()}, {uargs(**us)}, {AW(**O_)}, {AW(**N_)}, {NAPS(**O_)}, {SO(**O_)}, {NAPS(**N_)}, {SO(**N_)}, vo, " + ', '.join('o2' if j == i else '{==}' for j in range(6)) + f", {{==}}, {{==}}, {es}, {naplin(X, NEW, 1, 'Iv.slept_most(Nat.is_eq(1n+n, 60n))', OPEN, V)}, {last})"
IM = imports('A', 'B', 'G', 'Game', 'M', 'Be', 'In', 'Li', 'On', 'Oc', 'Or', 'Se', 'Iv', 'Sf', 'Su', 'Ta', 'Tu', 'T')
BLN = '+b: Li.Pos, +low: U32, +n: Nat'
def belt(i):
    X, u, st, cm = name(i), f'u{i}', f'a{i}', f'i{i}' if i < 5 else 'vu'
    oth = barg((X,)); out = ''
    noX = dec(ST, (X,)); sX = sel(X); own = f'M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}})'
    OW = f'+o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}'
    # -- empty
    OPEN = 'On.Bt{Li.P0{}, low, n}'; NEW = 'On.Bt{Li.P0{}, M.one(), 1n+n}'; oX = i == 5
    INV = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'}); vv = vis(i, **{X: OPEN}); SAX = S_(**{X: OPEN, 'todo': f'{i}n <> todo'})
    it = f'rs, N, q{i}, 0n, E{i}, Nat.mul(r, D), lag, {st}' if i < 5 else ''
    inn = f'In.in_nap({it}, 0n, low, n, 1n+n, fE{i}, (%o2 : In.In({it}, _, Li.P0{{}}, low, n); {cm}), iI, jI, le)' if i < 5 else '({==}, le)'
    stp = f'{ENVA}, {MXA}, {oth}, {", ".join(XS)}, done, todo, sold'
    out += f'''# ---- Block {i} ----

def dry_{i}.at(cc: Bool, {CD}, +f: Nat, {noX}, +low: U32, +n: Nat, inv: {INV}, +g: {{Nat.is_eq(1n+n, 60n) == cc : Bool}}, {OW}, +le: T.Le(1n+n, 60n)) -> {RES(vv)}:
  match cc:
    case True{{}}:
{split('      ')}      (Iv.St{{{S_(**{X: NEW, 'todo': 'M.swap(todo)', u: '0n'})}}}, (Se.sleep_{i}({stp}, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(**{'vo': nap_(i, X, OPEN, NEW, oX), cm: inn})}))
    case False{{}}:
{split('      ')}      (Iv.St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n'})}}}, (Se.idle_{i}({stp}, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(**{'vo': seq(i, X, OPEN, NEW, oX).replace('NF', 'g'), cm: inn})}))

def dry_{i}.go({CD}, +f: Nat, {noX}, +low: U32, +n: Nat, inv: {INV}, own: {own}, +le: T.Le(n, 60n)) -> {RES(vv)}:
  (+o1, +o2) = own
  dry_{i}.at(Nat.is_eq(1n+n, 60n), {CA}, f, {sX}, low, n, inv, {{==}}, o1, o2, Iv.below(n, 60n, le, o1))

def dry_{i}({CD}, +f: Nat, {noX}, +low: U32, +n: Nat, +inv: {INV}) -> {RES(vv)}:
  dry_{i}.go({CA}, f, {sX}, low, n, inv, Oc.seat_own({i}n, done, todo, n, {u}, Iv.seat_of_{i}({CTXA}, 1n+f, {SAX}, inv), {{==}}),
    {f'Iv.dry_le({it}, {u}, low, n, Iv.in_of_{i}({CTXA}, 1n+f, {SAX}, inv))' if i < 5 else f'nap_le(low, n, Iv.out_of({CTXA}, 1n+f, {SAX}, inv))'})

'''
    # -- with items
    OPEN = 'On.Bt{b, low, n}'; NEW = 'Se.bt(v)'
    INV = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'}); vv = vis(i, **{X: OPEN}); SAX = S_(**{X: OPEN, 'todo': f'{i}n <> todo'})
    LN = lane(i); W0 = work(**{X: OPEN}); roll = f'G.roll(Li.load({item(i)}n, b), n, On.slow(), M.one(), {PP}, t, {LN}, {W0})'
    OF = f'Li.offer({item(i)}n, {PP}, t, {LN}, {W0})'; sp = 'On.slow()'
    base = f'{CA}, f, {sX}, b, low, n, inv, o1, o2'
    stay = lambda h: f'Li.roll_stay(b, {item(i)}n, n, {sp}, {PP}, t, {LN}, {W0}, so, {h})'
    notyet = f'(%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})'
    if i < 5:
        INT = lambda uu: f'In.In({it}, {uu}, b, low, n)'
        inargs = f'rs, {sp}, mI, ok, N, q{i}, 0n, E{i}, Nat.mul(r, D), lag, {st}, 0n, b, low, n'
        ofa = f"On.offer_{i}(ROOM, {MXA}, {', '.join(OPEN if k == X else k for k in BS + ['O'])}, {', '.join(XS)}, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)"
        m2 = ', '.join('st2' if k == st else k for k in AS)
        out += f'''def wet_{i}.end({CD}, +f: Nat, {noX}, {BLN}, inv: {INV}, {OW}, +v: Li.Slid, +st2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of({item(i)}n, v), {work(**{X: OPEN, st: 'st2'})}}} : G.Moved}},
  +i2n: In.In_s(v, rs, N, q{i}, 0n, E{i}, Nat.mul(r, D), lag, st2, 0n)) -> {RES(vv)}:
{split()}  (Iv.St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n', st: 'st2'})}}}, (Se.rolls_{i}({stp}, b, low, n, v, {m2}, sold, h),
    {pack(**{'vo': seq(i, X, OPEN, NEW).replace('NF', 'Iv.slid_nap(v)'), cm: f'Iv.slid_b(v, rs, N, q{i}, E{i}, Nat.mul(r, D), lag, st2, 0n, i2n)'})}))

def wet_{i}.at(c1: Bool, c2: Bool, {CD}, +f: Nat, {noX}, {BLN}, inv: {INV}, {OW}, +so: M.Yes(Li.some(b)), +ii: {INT('1n')}, +e1: {{Li.at_end(b, {sp}) == c1 : Bool}}, +e2: {{Nat.is_lt({st}, 20n) == c2 : Bool}}, +tt: T.Le(lag, Nat.add(top, N))) -> {RES(vv)}:
  match c1 c2:
    case False{{}} c2:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {stay(notyet)}, In.in_on({inargs}, fE{i}, ii, e1))
    case True{{}} False{{}}:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {stay(f'(%Equal.sym(Maybe<&2, G.Work>, {OF}, None{{}}, {ofa.replace("ROOM", "False{}")}) : M.Yes(Bool.not(Li.at_end(b, {sp})) || Bool.not(Li.is_given(_))); Iv.or_right(Bool.not(Li.at_end(b, {sp})), True{{}}, {{==}}))')},
        Sf.in_held({inargs}, ii, so, Iv.not_ten({st}, 20n, e2), top, tt, f5{i}, f4{i}))
    case True{{}} True{{}}:
      wet_{i}.end({base}, Li.pass(b, {sp}), 1n+{st}, Li.roll_pass(b, {item(i)}n, n, {sp}, {PP}, t, {LN}, {W0}, {work(**{X: OPEN, st: '1n+' + st})}, so, Iv.two_of(rs, {sp}, mI, True{{}}, ok, N, q{i}, 0n, E{i}, Nat.mul(r, D), lag, {st}, 1n, b, low, n, ii), e1, {ofa.replace('ROOM', 'True{}')}),
        In.in_pass({inargs}, fE{i}, ii, so, e1))

def wet_{i}.go({CD}, +f: Nat, {noX}, {BLN}, +inv: {INV}, own: {own}, +so: M.Yes(Li.some(b)), +ii: {INT(u)}) -> {RES(vv)}:
  (+o1, +o2) = own
  wet_{i}.at(Li.at_end(b, {sp}), Nat.is_lt({st}, 20n), {base}, so, (%o2 : {INT('_')}; ii), {{==}}, {{==}}, Iv.behind({CTXA}, 1n+f, {SAX}, inv))

def wet_{i}({CD}, +f: Nat, {noX}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RES(vv)}:
  wet_{i}.go({CA}, f, {sX}, b, low, n, inv, Oc.seat_own({i}n, done, todo, n, {u}, Iv.seat_of_{i}({CTXA}, 1n+f, {SAX}, inv), {{==}}), so, Iv.in_of_{i}({CTXA}, 1n+f, {SAX}, inv))

'''
    else:
        SG = SIG.replace('rs,', 'rsO,')
        kk = f'rsO, {sp}, mO, False{{}}, okO, b, low, v, k'
        less = f'one_less(v, u0, r, Ta.k_shut({kk}, waits(b, low, so)), g)'
        out += f'''def wet_5.end({CD}, +f: Nat, {noX}, {BLN}, inv: {INV}, {OW}, +v: Li.Slid, +sold2: Nat, +lagS2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of(4n, v), {work(O=OPEN, sold='sold2')}}} : G.Moved}},
  +ou: Iv.Out(Se.bt(v), rsO, r, u0, 0n), +se: Iv.Sell(tm, lagS2, r, D, lag, Iv.held(Se.bt(v)), V), +ac: T.Le(sum0, Nat.add(lagS2, Nat.mul(sold2, V)))) -> {RES(vv)}:
{split()}  (Iv.St{{{S_(O=NEW, done='5n <> done', u5='0n', sold='sold2', lagS='lagS2')}}}, (Se.rolls_5({stp}, b, low, n, v, {', '.join(AS)}, sold2, h),
    {pack(vo=seq(5, 'O', OPEN, NEW, True).replace('NF', 'Iv.slid_nap(v)'), vu='ou', ve='se', vm='ac')}))

def wet_5.at(c1: Bool, {CD}, +f: Nat, {noX}, {BLN}, +inv: {INV}, {OW}, +so: M.Yes(Li.some(b)), +e1: {{Li.at_end(b, {sp}) == c1 : Bool}}, +v: Nat, +k: Ta.K(rsO, b, low, v), +g: T.Le(Nat.add(v, u0), Nat.add(r, 1n))) -> {RES(vv)}:
  match c1:
    case False{{}}:
      wet_5.end({base}, Li.stay(b, {sp}), sold, lagS, {stay(notyet)},
        out_slid(Li.stay(b, {sp}), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_on({kk}, e1), In.clear_stay(b, {sp}), {less}),
        (%held_left(Li.stay(b, {sp})) : Iv.Sell(tm, lagS, r, D, lag, _, V); %In.stay_left(b, {sp}) : Iv.Sell(tm, lagS, r, D, lag, _, V); Iv.sell_of({CTXA}, 1n+f, {SAX}, inv)), Iv.acc_of({CTXA}, 1n+f, {SAX}, inv))
    case True{{}}:
      wet_5.end({base}, Li.pass(b, {sp}), 1n+sold, Nat.sub(lagS, V), Li.roll_pass(b, 4n, n, {sp}, {PP}, t, {LN}, {W0}, {work(O=OPEN, sold='1n+sold')}, so, Ta.k_two({kk}), e1, {{==}}),
        out_slid(Li.pass(b, {sp}), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_pass({kk}, e1), In.clear_pass(b, {sp}), {less}),
        (%held_left(Li.pass(b, {sp})) : Iv.Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V); %In.pass_left(b, {sp}) : Iv.Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V);
          sell_off(tm, lagS, r, D, lag, A.pred(Li.count(b)), V, Be.left_most(tm, r, p, Iv.left_of({CTXA}, 1n+f, {SAX}, inv)), (%In.full_count(b, so) : Iv.Sell(tm, lagS, r, D, lag, _, V); Iv.sell_of({CTXA}, 1n+f, {SAX}, inv)))),
        sold_up(sum0, lagS, sold, V, Iv.acc_of({CTXA}, 1n+f, {SAX}, inv)))

def wet_5.go2({CD}, +f: Nat, {noX}, {BLN}, +inv: {INV}, {OW}, +so: M.Yes(Li.some(b)), sg: {SG}) -> {RES(vv)}:
  (+v, kg) = sg
  (+k, +g) = kg
  wet_5.at(Li.at_end(b, {sp}), {base}, so, {{==}}, v, k, (%o2 : T.Le(Nat.add(v, u0), Nat.add(r, _)); g))

def wet_5.go({CD}, +f: Nat, {noX}, {BLN}, +inv: {INV}, own: {own}, +so: M.Yes(Li.some(b)), op: M.Both({{n == 0n : Nat}}, {SG})) -> {RES(vv)}:
  (+o1, +o2) = own
  (z0, sg) = op
  wet_5.go2({base}, so, sg)

def wet_5({CD}, +f: Nat, {noX}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RES(vv)}:
  wet_5.go({CA}, f, {sX}, b, low, n, inv, Oc.seat_own(5n, done, todo, n, u5, Iv.seat_of_5({CTXA}, 1n+f, {SAX}, inv), {{==}}), so,
    out_open(b, low, n, rsO, r, u0, u5, so, Iv.out_of({CTXA}, 1n+f, {SAX}, inv)))

'''
    out += f'''def vis_{i}({CD}, +f: Nat, {SD.replace(f'+{X}: On.Bt', f'{X}: On.Bt')}, +inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  match {X}:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      dry_{i}({CA}, f, {sX}, low, n, inv)
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      wet_{i}({CA}, f, {sX}, Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, inv, {{==}})
''' for k in (1, 2, 3)) + '\n'
    return out
SIG = 'Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u5)))>'
for f, js, w in (('SurgeBelts', (1, 2), 'copper and lead'), ('SurgeBelts2', (3, 4), 'titanium and silicon')):
    write(f, IM + f'\n# The visits of the belts that bring {w} keep the invariant of SurgeInv.bend.\n{NOTE}\n' + ''.join(belt(i) for i in js))
old = open(f'{HERE}/PyraLoop.src').read()
h = old[old.index('def out_open('):old.index('def dry_3.at(')]
import re
h = re.sub(r'(?<![\w.])(Out|Sell|held)\(', r'Iv.\1(', h).replace('def Iv.', 'def ').replace('79n', '74n').replace('79*', '74*').replace('u3', 'u5')
h = re.sub(r'(?<![\w.])def nap_le', 'def nap_le', h)
s = IM + f'\n# The visits of the outlet belt keep the invariant of SurgeInv.bend.\n{NOTE}\n' + h + '''def nap_le(+low: U32, +n: Nat, o: M.Both({low == M.one() : U32}, T.Le(n, 60n))) -> T.Le(n, 60n):
  (a, b) = o
  b

''' + belt(5)
write('SurgeExit', s)
