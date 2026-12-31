# Writes src_bend/SurgePairStill.bend and SurgePairIn_C, _L, _I, _S.bend: the visits of the belts that bring items keep the invariant of SurgePairInv.bend.
from pairlib import *
o_ = SL('O'); NU = len(UN); NB = 5
def ordgo(i, u=None, vo='vo', o2=None, **k):
    gs = ', '.join('o2' if n == u else '{==}' for n in UN)
    return f"Od.ord_go({i}n, f, done, todo, {us()}, {us(**({u: '0n'} if u else {}))}, {aw(**k)}, {naps(**k)}, {SL(k.get('O','O'))}, {o2 or SL(k.get('O','O'))}, {vo}, {gs}, {{==}}, A.le_succ({SL(k.get('O','O'))}))"
wr = lambda n, v: f'Lo.nap({v})' if n in LET + 'O' else v
def linnaps(X, OPEN, new, le, fact):
    at = ' ||| '.join(f"o{n} := Or.slept({wr(n, OPEN if n == X else n)})" for n in NAPN)
    su = lambda k: ' + ('.join('oZ' if n == X and k else 'o' + n for n in NAPN) + ')' * (len(NAPN) - 1)
    return '@lin{{ ' + su(1) + ' <= ' + ('1 + (' + su(0) + ')' if le else su(0)) + f' ||| oZ <= {le} :: {fact} ||| {at} ||| oZ := Or.slept({wr(X, new)}) }}}}'
def seqo(i, X, OPEN, NEW, u, NF):
    """The order after a visit that leaves belt i awake. NF: its nap isn't 60."""
    k0, k1 = {X: OPEN}, {X: NEW}; w = {u: '0n'}
    a, b = SL(k0.get('O', 'O')), SL(k1.get('O', 'O')); hole = awl(**k0); hole[(LET + 'O').index(X)] = '_'
    last = f'A.le_refl({a})' if X != 'O' else f'A.le_trans({b}, 0n, {a}, Lo.ones_of(Nat.is_eq(Lo.nap({NEW}), 60n), False{{}}, {NF}, 0n, {{==}}), A.zero_le({a}))'
    return (f"(%Lo.awake_as(n, Lo.nap({NEW}), False{{}}, o1, {NF}) : Od.Ord(f, {i}n <> done, todo, {us(**w)}, {', '.join(hole)}, {naps(**k1)}, {b}); "
      f"Od.ord_less(f, {i}n <> done, todo, {us(**w)}, {aw(**k0)}, {naps(**k0)}, {a}, {naps(**k1)}, {b}, {ordgo(i, u, **k0)}, {linnaps(X, OPEN, NEW, 0, f'Lo.ones_of(Nat.is_eq(Lo.nap({NEW}), 60n), False{{}}, {NF}, 0n, {{==}})')}, {last}))")
def napo(i, X, OPEN, NEW, u):
    """The order after a visit after which belt i sleeps: OPEN has n idle visits, NEW 1 + n."""
    k0, k1 = {X: OPEN}, {X: NEW}; gs = ', '.join('o2' if n == u else '{==}' for n in UN)
    a, b = SL(k0.get('O', 'O')), SL(k1.get('O', 'O'))
    es = ', '.join('Lo.awake_off(n, 1n+n, o1, g)' if n == X else '{==}' for n in LET + 'O')
    last = f'A.le_succ({a})' if X != 'O' else f'A.le_trans({b}, 1n, 1n+{a}, Lo.slept_most(Nat.is_eq(1n+n, 60n)), A.zero_le({a}))'
    return f"Od.ord_nap({i}n, f, done, todo, {us()}, {us(**{u: '0n'})}, {aw(**k0)}, {aw(**k1)}, {naps(**k0)}, {a}, {naps(**k1)}, {b}, vo, {gs}, {{==}}, {{==}}, {{==}}, {es}, {linnaps(X, OPEN, NEW, 1, 'Lo.slept_most(Nat.is_eq(1n+n, 60n))')}, {last})"
def sel(X): return arg([z for z in ST if z[0] != X])
def noX(X): return dec(ST, (X,))
WS = lambda skip: arg([z for z in WST if z[0] not in skip])
AL = f'{CTX}, +f: Nat, {SD}'
still = ''
for i in (2, 3, 4, 5, 6, SINK):
    still += f'''def vis_{i}({AL}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(VIS(i))}:
{split()}  (Iv.St{{{S_(done=f'{i}n <> done')}}}, (St.still_{i}({arg(ENV)}, {arg(WST)}), {pack(vo=ordgo(i))}))

'''
for Y in LET:
    X, i = BARE[Y], BACK[Y]; T_ = f'Se.tire({X})'
    still += f'''def vis_{i}.at(cc: Bool, {AL}, inv: {inv('1n+f', todo=f'{i}n <> todo')}, +g: {{Nat.is_eq({T_}, 60n) == cc : Bool}}) -> {RES(VIS(i))}:
  match cc:
    case True{{}}:
{split('      ')}      (Iv.St{{{S_(**{X: T_, 'todo': 'M.swap(todo)'})}}}, (St.sleep_{i}({arg(ENV)}, {arg(WST)}, g),
        {pack(vo=f"Od.ord_nap({i}n, f, done, todo, {us()}, {us()}, {aw()}, {aw()}, {naps()}, {o_}, {naps(**{X: T_})}, {o_}, vo, " + '{==}, ' * (2 * NU + 1) + linnaps(X, X, T_, 1, f'Lo.slept_most(Nat.is_eq({T_}, 60n))') + f', A.le_succ({o_}))')}))
    case False{{}}:
{split('      ')}      (Iv.St{{{S_(**{X: T_, 'done': f'{i}n <> done'})}}}, (St.idle_{i}({arg(ENV)}, {arg(WST)}, g),
        {pack(vo=f"Od.ord_less(f, {i}n <> done, todo, {us()}, {aw()}, {naps()}, {o_}, {naps(**{X: T_})}, {o_}, {ordgo(i)}, " + linnaps(X, X, T_, 0, f'Lo.ones_of(Nat.is_eq({T_}, 60n), False{{}}, g, 0n, {{==}})') + f', A.le_refl({o_}))')}))

def vis_{i}({AL}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(VIS(i))}:
  vis_{i}.at(Nat.is_eq({T_}, 60n), {CTXA}, f, {SA}, inv, {{==}})

'''
tools = '''def cap_up(+a: Nat, +h: {Nat.is_lt(a, 20n) == True{} : Bool}) -> T.Le(1n+a, 20n):
  A.succ_le_of_lt(a, 20n, h)

def plus_right(+a: Nat, +b: Nat) -> {1n+Nat.add(a, b) == Nat.add(a, 1n+b) : Nat}:
  Equal.sym(Nat, Nat.add(a, 1n+b), 1n+Nat.add(a, b), A.add_succ(a, b))

def moved_right(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +b: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, R, lag, 1n+Nat.add(a, b), u)) -> In.In_s(v, rs, N, q, C, E, R, lag, Nat.add(a, 1n+b), u):
  %plus_right(a, b) : In.In_s(v, rs, N, q, C, E, R, lag, _, u)
  i

'''
TRI = {X: (b + '_', b + 'w', b + 'n') for X, b in {'C': 'cb', 'L': 'lb', 'I': 'ib', 'S': 'sb', 'O': 'vb'}.items()}
STS = [STK[X] for X in LET]
def belts(X):
    i, it, sp, fr, ro = next(b[1:] for b in BELTS if b[0] == X)
    rs, q, Cc, E, st, u, cm, f5, f4, fE = IN[X]
    out = f'# ---- Belt {i} ----\n\n'
    # -- empty
    OPEN, NEW = 'On.Bt{Li.P0{}, low, n}', 'On.Bt{Li.P0{}, M.one(), 1n+n}'
    INV, vv = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'}), VIS(i, **{X: OPEN})
    A_ = SS(X)
    inn = f'In.in_nap({rs}, N, {q}, {Cc}, {E}, {RR}, lag, {A_}, 0n, low, n, 1n+n, {fE}, (%o2 : In.In({rs}, N, {q}, {Cc}, {E}, {RR}, lag, {A_}, _, Li.P0{{}}, low, n); {cm}), iI, jI, le)'
    out += f'''def dry_{i}.at(cc: Bool, {CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, +g: {{Nat.is_eq(1n+n, 60n) == cc : Bool}}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +le: T.Le(1n+n, 60n)) -> {RES(vv)}:
  match cc:
    case True{{}}:
{split('      ')}      (Iv.St{{{S_(**{X: NEW, 'todo': 'M.swap(todo)', u: '0n'})}}}, (St.sleep_{i}({arg(ENV)}, {WS((X,))}, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(**{'vo': napo(i, X, OPEN, NEW, u), cm: inn})}))
    case False{{}}:
{split('      ')}      (Iv.St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n'})}}}, (St.idle_{i}({arg(ENV)}, {WS((X,))}, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(**{'vo': seqo(i, X, OPEN, NEW, u, 'g'), cm: inn})}))

def dry_{i}.go({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}}), +le: T.Le(n, 60n)) -> {RES(vv)}:
  (+o1, +o2) = own
  dry_{i}.at(Nat.is_eq(1n+n, 60n), {CA}, f, {sel(X)}, low, n, inv, {{==}}, o1, o2, Lo.below(n, 60n, le, o1))

'''
    G = lambda what, O: f"Iv.{what}({CTXA}, 1n+f, {o_}, {S_(**{X: O, 'todo': f'{i}n <> todo'})}, inv)"
    out += f'''def dry_{i}({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, +inv: {INV}) -> {RES(vv)}:
  dry_{i}.go({CA}, f, {sel(X)}, low, n, inv, Or.seat_own({i}n, done, todo, n, {u}, {G(f'seat_{i}', OPEN)}, {{==}}),
    Lo.dry_le({rs}, N, {q}, {Cc}, {E}, {RR}, lag, {A_}, {u}, low, n, {G('get_' + cm, OPEN)}))

'''
    # -- with items
    OPEN, NEW = 'On.Bt{b, low, n}', 'Se.bt(v)'
    INV, vv = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'}), VIS(i, **{X: OPEN})
    LN = f'On.lane({i}n, {fr}n, Game.{ro}{{}})'; W0 = work(**{X: OPEN})
    roll = f'G.roll(Li.load({it}n, b), n, {sp}, M.one(), {P}, t, {LN}, {W0})'
    BLN = '+b: Li.Pos, +low: U32, +n: Nat'
    OF = f'Li.offer({it}n, {P}, t, {LN}, {W0})'
    INT = lambda uu: f'In.In({rs}, N, {q}, {Cc}, {E}, {RR}, lag, {A_}, {uu}, b, low, n)'
    one = FIRST[X]; two = '1' if one == '0' else '0'
    st2 = {f'{st}0': 'y0', f'{st}1': 'y1'}
    CAPS = 'M.Both(%s, %s)' % tuple('Iv.Cap(' + ', '.join('y' + k if n == st else n + k for n in STS) + ')' for k in '01')
    base = f'{CA}, f, {sel(X)}, b, low, n, inv, o1, o2'
    inargs = f'{rs}, {sp}, mI, okI, N, {q}, {Cc}, {E}, {RR}, lag, {A_}, 0n, b, low, n'
    others = [n for n in LET + 'O' if n != X]
    out += f'''def wet_{i}.end({CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +v: Li.Slid, +y0: Nat, +y1: Nat, +h: {{{roll} == G.Moved{{Li.cell_of({it}n, v), {work(**{X: OPEN, **st2})}}} : G.Moved}},
  +i2: In.In_s(v, {rs}, N, {q}, {Cc}, {E}, {RR}, lag, Nat.add(y0, y1), 0n), +vq2: {CAPS}) -> {RES(vv)}:
{split()}  (Iv.St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n', **st2})}}}, (St.rolls_{i}({arg(ENV)}, {WS((X,))}, b, low, n, v, {mx('0', **st2)}, {mx('1', **st2)}, sold, h),
    {pack(**{'vo': seqo(i, X, OPEN, NEW, u, 'Lo.slid_nap(v)'), 'vq': 'vq2', cm: f'Lo.slid_b(v, {rs}, N, {q}, {Cc}, {E}, {RR}, lag, Nat.add(y0, y1), 0n, i2)'})}))

'''
    # offers with every belt open: match on the other belts
    dO = ', '.join(f'{n}: On.Bt' for n in others)
    r1, r2 = f'Nat.is_lt({st}{one}, 20n)', f'Nat.is_lt({st}{two}, 20n)'
    up = lambda k: work(**{X: OPEN, st + k: f'1n+{st}{k}'})
    mx_ = [n for n, _ in MX if n not in (st + '0', st + '1')]
    br = {n: ('b', 'low', 'n') if n == X else TRI[n] for n in LET + 'O'}
    opened = ' '.join('On.Bt{%s}' % ', '.join('+' + z for z in br[n]) for n in others)
    out += f'''def offered_{i}({dec(ENV)}, {dec(MX)}, {dO}, {BLN}, {dec(NP)}, {dec(LISTS)}) ->
    {{{OF} == Pt.either({r1}, {r2}, {up(one)}, {up(two)}) : Maybe<&2, G.Work>}}:
  match {' '.join(others)}:
    case {opened}:
      Pt.offer_{i}({st}{one}, {st}{two}, {arg(ENV)}, {', '.join(mx_)}, {', '.join(z for n in LET + 'O' for z in br[n])}, {arg(NP + LISTS)})

def offer_{i}.at({dec(ENV)}, {dec(WST, (X,))}, {BLN}, +z1: Bool, +z2: Bool, +e1: {{{r1} == z1 : Bool}}, +e2: {{{r2} == z2 : Bool}}) -> {{{OF} == Pt.either(z1, z2, {up(one)}, {up(two)}) : Maybe<&2, G.Work>}}:
  %e1 : {{{OF} == Pt.either(_, z2, {up(one)}, {up(two)}) : Maybe<&2, G.Work>}}
  %e2 : {{{OF} == Pt.either({r1}, _, {up(one)}, {up(two)}) : Maybe<&2, G.Work>}}
  offered_{i}({arg(ENV)}, {arg(MX)}, {', '.join(others)}, b, low, n, {arg(NP + LISTS)})

'''
    nostay = lambda HH: f'Li.roll_stay(b, {it}n, n, {sp}, {P}, t, {LN}, {W0}, so, {HH})'
    ofa = lambda c1, c2: f'offer_{i}.at({arg(ENV)}, {WS((X,))}, b, low, n, {c1}, {c2}, e2, e3)'
    twof = f'Lo.two_of({rs}, {sp}, mI, True{{}}, okI, N, {q}, {Cc}, {E}, {RR}, lag, {A_}, 1n, b, low, n, ii)'
    pas = lambda k, c1, c2: f"Li.roll_pass(b, {it}n, n, {sp}, {P}, t, {LN}, {W0}, {up(k)}, so, {twof}, e1, {ofa(c1, c2)})"
    def caps(k0=None):
        g = lambda n, k: f"cap_up({n}{k}, {'e2' if k == one else 'e3'})" if (n == st and k == k0) else f'q{n}{k}'
        return '(' + ', '.join(tup([g(n, k) for n in STS]) for k in '01') + ')'
    inp = f'In.in_pass({inargs}, {fE}, ii, so, e1)'
    ins = {'0': inp, '1': f'moved_right(Li.pass(b, {sp}), {rs}, N, {q}, {Cc}, {E}, {RR}, lag, {st}0, {st}1, 0n, {inp})'}
    y = lambda k0: ', '.join(('1n+' if k == k0 else '') + st + k for k in '01')
    full = {k: f'Lo.not_ten({st}{k}, 20n, {"e2" if one == k else "e3"})' for k in '01'}
    QD = ', '.join(f'+q{n}{k}: T.Le({n}{k}, 20n)' for k in '01' for n in STS)
    cp2 = ', '.join(n + k for k in '01' for n in STS)
    QP = ', '.join(f"Iv.cap_{n}({', '.join(m + k for m in STS)}, Iv.caps_{k}({cp2}, cq))" for k in '01' for n in STS)
    CLOSED = f'''      wet_{i}.end({base}, Li.stay(b, {sp}), {st}0, {st}1, {nostay(f'(%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})')},
        In.in_on({inargs}, {fE}, ii, e1), {caps()})
'''
    out += f'''def wet_{i}.at(z1: Bool, z2: Bool, z3: Bool, {CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +so: M.Yes(Li.some(b)), +ii: {INT('1n')}, +e1: {{Li.at_end(b, {sp}) == z1 : Bool}}, +e2: {{{r1} == z2 : Bool}}, +e3: {{{r2} == z3 : Bool}}, +tt: T.Le(lag, Nat.add(top, Nat.mul(2n, D))), {QD}) -> {RES(vv)}:
  match z1 z2 z3:
''' + ''.join(f'    case False{{}} {a}{{}} {b}{{}}:\n{CLOSED}' for a in ('True', 'False') for b in ('True', 'False')) + f'''    case True{{}} False{{}} False{{}}:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}0, {st}1, {nostay(f'(%Equal.sym(Maybe<&2, G.Work>, {OF}, None{{}}, {ofa("False{}", "False{}")}) : M.Yes(Bool.not(Li.at_end(b, {sp})) || Bool.not(Li.is_given(_))); Lo.or_right(Bool.not(Li.at_end(b, {sp})), True{{}}, {{==}}))')},
        Iv.in_full({inargs}, ii, so, Iv.both_full({st}0, {st}1, {full['0']}, {full['1']}), Nat.add(top, Nat.mul(2n, D)), tt, {f5}, {f4}), {caps()})
    case True{{}} False{{}} True{{}}:
      wet_{i}.end({base}, Li.pass(b, {sp}), {y(two)}, {pas(two, 'False{}', 'True{}')}, {ins[two]}, {caps(two)})
    case True{{}} True{{}} True{{}}:
      wet_{i}.end({base}, Li.pass(b, {sp}), {y(one)}, {pas(one, 'True{}', 'True{}')}, {ins[one]}, {caps(one)})
    case True{{}} True{{}} False{{}}:
      wet_{i}.end({base}, Li.pass(b, {sp}), {y(one)}, {pas(one, 'True{}', 'False{}')}, {ins[one]}, {caps(one)})

def wet_{i}.go({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}}), +so: M.Yes(Li.some(b)), +ii: {INT(u)}, +cq: M.Both({cap('0')}, {cap('1')})) -> {RES(vv)}:
  (+o1, +o2) = own
  wet_{i}.at(Li.at_end(b, {sp}), {r1}, {r2}, {base}, so, (%o2 : {INT('_')}; ii), {{==}}, {{==}}, {{==}}, {G('behind', OPEN)}, {QP})

def wet_{i}({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RES(vv)}:
  wet_{i}.go({CA}, f, {sel(X)}, b, low, n, inv, Or.seat_own({i}n, done, todo, n, {u}, {G(f'seat_{i}', OPEN)}, {{==}}), so, {G('get_' + cm, OPEN)}, {G('get_vq', OPEN)})

def vis_{i}({CD}, +f: Nat, {SD.replace('+' + X + ': On.Bt', X + ': On.Bt')}, +inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(VIS(i))}:
  match {X}:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      dry_{i}({CA}, f, {sel(X)}, low, n, inv)
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % r for r in range(k))}}}, +low, +n}}:
      wet_{i}({CA}, f, {sel(X)}, Li.P{k}{{{', '.join('h%d' % r for r in range(k))}}}, low, n, inv, {{==}})
''' for k in (1, 2, 3)) + '\n'
    return out
NAME = {'C': 'copper', 'L': 'lead', 'I': 'titanium', 'S': 'silicon'}
if __name__ == '__main__':
    write('SurgePairStill', '''
# The blocks that do nothing, and the belts of the supply: every visit of them keeps the
# invariant of SurgePairInv.bend. Written by explore/surge/gen/gen_pairbelts.py and fill.py.''', still)
    for X in LET: write(f'SurgePair{NAME[X].title()}', f'''
# The belt that brings {NAME[X]}: every visit of it keeps the invariant of SurgePairInv.bend.
# Written by explore/surge/gen/gen_pairbelts.py and fill.py.''', tools + belts(X))
