#!/usr/bin/env python3
"""Writes src/MultiPairLoop.bend: the rest of a tick of the 6x4 with two multi-presses, after their turns."""
import os
H = os.path.dirname(os.path.abspath(__file__))
NM = {4: 'O', 5: 'Q', 6: 'C'}; IT = {6: ('a', 'q', 'Kc', 1)}; RR = {4: 'R0', 5: 'R1'}
AS = 'a0, a1'; ALLB = 'O, Q, C'; ZS = 'z'; LAST = 4; SP = {4: 'On.slow()', 5: 'On.slow()', 6: 'On.quick()'}
def bs(k, x): return ', '.join(x if i == k else NM[i] for i in NM)
def od(k): return ', '.join(f'+{NM[i]}: On.Bt' for i in NM if i != k)
def oa(k): return ', '.join(NM[i] for i in NM if i != k)
def st(a=AS, b=ALLB, z=ZS, ds='ds', to='rest', sold='sold'): return f'St{{{a}, {b}, {z}, {ds}, {to}, {sold}}}'
def naps(k=0, x=''): return ', '.join(x if i == k else f'Lo.nap({NM[i]})' for i in NM)
def ordr(k, x, ds='ds', to=None): return f'Or.Ord({ds}, {to or f"Con{{{k}n, rest}}"}, {naps(k, x)})'
def kts(a=AS):
    a0, a1 = a.split(', '); return f'D.Kt{{{a0}, p0, t0}}, D.Kt{{{a1}, p1, t1}}'
def wk(a=AS, b=ALLB, z=ZS, ds='tail2(ds)', to='rest', sold='sold'): return f'D.work({kts(a)}, {b}, {z}, {ds}, {to}, {sold})'
SQ = f'tm, late, na, nb, t, {kts()}, {ZS}, tail2(ds), rest, sold'
o = ['''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiPairBelt.bend as Db
import ./MultiPairOne.bend as D
import ./MultiPairOrder.bend as Or
import ./MultiPairSteps.bend as Sd
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiOutlet.bend as Ou
import ./MultiRows.bend as Ro
import ./MultiSteps.bend as Se
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The rest of a tick of the 6x4 with two multi-presses (MultiPairOne.bend), after them: the
# three belts, the supply's belt and the still blocks in any order.
# Written by explore/multi/gen_pair_loop.py and fill.py.
#
# N: the work asked in a tick. q: what a coal is worth.
# lag: the work asked and not done by both. W: what the steps to come of both are worth.
# R0, R1: the way out of A, of B is open for sure after so many visits more than those of
# this tick. top: the most both may be behind.

@def C = +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat
@def CA = tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum
@def SI = +a0: Nat, +a1: Nat
@def ST = @SI, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat
@def STA = a0, a1, O, Q, C, z, ds, rest, sold
''']
HD = ['+okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{}))', '+iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one()))', '+jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}',
  '+okO: M.Yes(Ro.pages(~Ro.fair, ro, ro))', '+iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one()))', '+jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}', '+ht: T.Le(lag, Nat.add(top, N))']
HN = 'okI, iI, jI, okO, iO, jO, ht'.split(', ')
for v, q, c, _ in IT.values():
    HD += [f'+ee{v}: T.Le(E, Nat.mul(5n, {q}))', f'+h5{v}: T.Le(Nat.mul(most, N), Nat.mul(5n, {q}))', f'+h4{v}: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, {q}), {c}))']
    HN += [f'ee{v}', f'h5{v}', f'h4{v}']
o.append('@def H = ' + ', '.join(HD) + '\n@def HA = ' + ', '.join(HN) + '\n')
def su(k): v = IT[k][0]; return f'Nat.add({v}0, {v}1)'
def inb(k, x=None, v=None, u=None, to='rest'):
    n, q, c, _ = IT[k]; return f'Be.In_b({x or NM[k]}, rs, N, {q}, {c}, E, W, lag, {v or su(k)}, {u or f"Tu.tally({to}, Tu.Of{{{k}n}})"})'
def way(k, x=None, u=None, to='rest'): return f'Way({x or NM[k]}, ro, {RR[k]}, {u or f"Tu.tally({to}, Tu.Of{{{k}n}})"})'
part = lambda k, **a: inb(k, **a) if k > 5 else way(k, **a)
PR = {k: (f'i{k}' if k > 5 else f'w{k}') for k in NM}
def opn(ind='  ', src='inv'):
    r = ''; x = src
    for n, k in enumerate(NM): r += f'{ind}({PR[k]}, r{n}) = {x}\n'; x = f'r{n}'
    return r + f'{ind}(cp, r3) = r2\n{ind}(or, sm) = r3\n'
def tup(k=0, new='', or_='or', sm='sm', cp='cp', f=lambda k, x: x): return '(' + ', ('.join([new if i == k else f(i, PR[i]) for i in PR] + [cp, f'{or_}, {sm}']) + ')' * 5
SUM = lambda sold='sold', a='Lo.held(O)', b='Lo.held(Q)': f'{{Nat.add({sold}, Nat.add({a}, {b})) == sum : Nat}}'
o.append(f'''def tail2(+ds: +List<Nat>) -> +List<Nat>:
  List.append(&2, Nat, ds, [1n, 0n])

def Way(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat) -> Data:
  Ou.Out_b(x, ro, R, u)

type St is Data:
  St{{a0: Nat, a1: Nat, O: On.Bt, Q: On.Bt, C: On.Bt, z: Nat, ds: +List<Nat>, todo: +List<Nat>, sold: Nat}}

def work_st(x: St, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat) -> G.Work:
  match x:
    case St{{{AS}, {ALLB}, {ZS}, +ds, todo, sold}}:
      {wk(to="todo")}

def Inv(x: St, @C) -> Data:
  match x:
    case St{{+a0, +a1, +O, +Q, +C, z, +ds, +todo, +sold}}:
      ''' + ''.join(f'M.Both({part(k, to="todo")}, ' for k in NM) + f'''M.Both(M.Both(T.Le(a0, 20n), T.Le(a1, 20n)), M.Both(Or.Ord(ds, todo, {naps()}), {SUM()})))))

def size_of(x: St) -> Nat:
  match x:
    case St{{{AS}, {ALLB}, {ZS}, ds, todo, sold}}:
      Tu.tally(todo, Tu.Each{{}})

# After the visit of block i there is a state in short form again.
@def KK = p0, t0, p1, t1
def Vis(+i: Nat, @C, @ST) -> Data:
  Sigma<&2, &2, St, x => M.Both({{Sd.visit(tm, late, na, nb, t, i, {wk()}) == work_st(x, @KK) : G.Work}}, M.Both(Inv(x, @CA), {{size_of(x) == Tu.tally(rest, Tu.Each{{}}) : Nat}}))>

# ---- Swapping the order changes no count ----

def in_swap(+j: Nat, +rest: +List<Nat>, x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, i: Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(rest, Tu.Of{{j}}))) -> Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(M.swap(rest), Tu.Of{{j}})):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{{j}}), Tu.tally(rest, Tu.Of{{j}}), Tu.tally_swap(rest, Tu.Of{{j}})) : Be.In_b(x, rs, N, q, Cq, E, W, lag, a, _)
  i

def way_swap(+j: Nat, +rest: +List<Nat>, x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, i: Way(x, ro, R, Tu.tally(rest, Tu.Of{{j}}))) -> Way(x, ro, R, Tu.tally(M.swap(rest), Tu.Of{{j}})):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{{j}}), Tu.tally(rest, Tu.Of{{j}}), Tu.tally_swap(rest, Tu.Of{{j}})) : Way(x, ro, R, _)
  i
''')
def swp(k, x):
    if k < 6: return f'way_swap({k}n, rest, {NM[k]}, ro, {RR[k]}, {x})'
    n, q, c, _ = IT[k]; return f'in_swap({k}n, rest, {NM[k]}, rs, N, {q}, {c}, E, W, lag, {su(k)}, {x})'
o.append('# ---- The gates, the sorter, the node, the sinks and the supply\'s belts ----\n')
for i in (2, 3, 8, 9):
    o.append(f'''def vis_{i}(@C, @ST, inv: Inv({st(to=f"Con{{{i}n, rest}}")}, @CA)) -> Vis({i}n, @CA, @STA):
{opn()}  ({st(ds=f"{i}n <> ds")}, (Sd.still_{i}({SQ}, {ALLB}), ({tup(or_=f"Or.ord_go({i}n, ds, rest, {naps()}, or)")}, {{==}})))
''')
for i, z in ((7, 'z'),):
    zs = 'Se.tire(z)'
    o.append(f'''def vis_{i}.at(b: Bool, @C, @ST, +e: {{Nat.is_eq(Se.tire({z}), 60n) == b : Bool}}, inv: Inv({st(to=f"Con{{{i}n, rest}}")}, @CA)) -> Vis({i}n, @CA, @STA):
  match b:
    case False{{}}:
{opn("      ")}      ({st(ds=f"{i}n <> ds", z=zs)}, (Sd.supply_{i}(False{{}}, {SQ}, {ALLB}, e), ({tup(or_=f"Or.ord_go({i}n, ds, rest, {naps()}, or)")}, {{==}})))
    case True{{}}:
{opn("      ")}      ({st(to="M.swap(rest)", z=zs)}, (Sd.supply_{i}(True{{}}, {SQ}, {ALLB}, e), ({tup(or_=f"Or.ord_nap_{i}(ds, rest, {naps()}, or)", f=swp)}, Tu.tally_swap(rest, Tu.Each{{}}))))

def vis_{i}(@C, @ST, inv: Inv({st(to=f"Con{{{i}n, rest}}")}, @CA)) -> Vis({i}n, @CA, @STA):
  vis_{i}.at(Nat.is_eq(Se.tire({z}), 60n), @CA, @STA, {{==}}, inv)
''')
src = open(f'{H}/src/MultiCruLoop.bend').read(); a = src.index('def in_dry('); b = src.index('def dry_4(')
o.append('# ---- The belts ----\n'); src = src[a:b]; o.append(src[src.index('def in_dry('):src.index('def way_dry(')] + src[src.index('def slid_in('):src.index('def way_slid(')]); o.append('''def way_dry(+ro: +List<Ta.Page>, +R: Nat, +u: Nat, +low: U32, +n: Nat, i: Way(On.Bt{Li.P0{}, low, n}, ro, R, u)) -> T.Le(n, 60n):
  Lo.dry_le4(ro, R, u, low, n, i)

@def WY = +ro: +List<Ta.Page>, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, 1n+u)
def way_none(+ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +R: Nat, +u: Nat, +n: Nat, +g: T.Le(n, 60n)) -> Way(On.Bt{Li.P0{}, M.one(), n}, ro, R, u):
  Ou.out_empty(ro, iO, jO, R, u, n, g)

def way_on(@WY, +h: M.No(Li.at_end(b, On.slow()))) -> Way(Se.bt(Li.stay(b, On.slow())), ro, R, u):
  Ou.bt_out(Li.stay(b, On.slow()), ro, R, u, Ou.out_on(ro, okO, R, u, b, low, n, i, h))

def way_pass(@WY, +h: M.Yes(Li.at_end(b, On.slow()))) -> Way(Se.bt(Li.pass(b, On.slow())), ro, R, u):
  Ou.bt_out(Li.pass(b, On.slow()), ro, R, u, Ou.out_pass(ro, okO, R, u, b, low, n, i, h))

def way_two(+ro: +List<Ta.Page>, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, u)) -> M.No(U32.is_le(M.one(), Li.second(b, On.slow()))):
  Ou.second(ro, okO, R, u, b, low, n, i)
''')
o.append('''# B takes one: one more in both together.
def slid_b(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +b: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, W, lag, 1n+Nat.add(a, b), u)) -> In.In_s(v, rs, N, q, C, E, W, lag, Nat.add(a, 1n+b), u):
  %Equal.sym(Nat, Nat.add(a, 1n+b), 1n+Nat.add(a, b), A.add_succ(a, b)) : In.In_s(v, rs, N, q, C, E, W, lag, _, u)
  i

def held_left(v: Li.Slid) -> {Lo.held(Se.bt(v)) == In.left(v) : Nat}:
  match v:
    case Li.Slid{b, low, g}:
      {==}

def full(+a: Nat, +b: Nat, +h: M.No(Nat.is_lt(a, 20n)), +g: M.No(Nat.is_lt(b, 20n))) -> T.Le(40n, Nat.add(a, b)):
  A.add_le_add(20n, a, 20n, b, Lo.not_lt(a, 20n, h), Lo.not_lt(b, 20n, g))

def left_is(+v: Li.Slid, +c: Nat, +e: {c == In.left(v) : Nat}) -> {c == Lo.held(Se.bt(v)) : Nat}:
  Equal.trans(Nat, c, In.left(v), Lo.held(Se.bt(v)), e, Equal.sym(Nat, Lo.held(Se.bt(v)), In.left(v), held_left(v)))

def stay_4(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +e: {c == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(c, o)) == sum : Nat}) -> {Nat.add(sold, Nat.add(Lo.held(Se.bt(v)), o)) == sum : Nat}:
  %left_is(v, c, e) : {Nat.add(sold, Nat.add(_, o)) == sum : Nat}
  s

def stay_5(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +e: {c == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(o, c)) == sum : Nat}) -> {Nat.add(sold, Nat.add(o, Lo.held(Se.bt(v)))) == sum : Nat}:
  %left_is(v, c, e) : {Nat.add(sold, Nat.add(o, _)) == sum : Nat}
  s

def pass_4(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +f: {c == 1n+A.pred(c) : Nat}, +e: {A.pred(c) == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(c, o)) == sum : Nat}) -> {Nat.add(1n+sold, Nat.add(Lo.held(Se.bt(v)), o)) == sum : Nat}:
  %left_is(v, A.pred(c), e) : {1n+Nat.add(sold, Nat.add(_, o)) == sum : Nat}
  +g = {(%f : {Nat.add(sold, Nat.add(_, o)) == sum : Nat}; s) : {Nat.add(sold, 1n+Nat.add(A.pred(c), o)) == sum : Nat}}
  Equal.trans(Nat, 1n+Nat.add(sold, Nat.add(A.pred(c), o)), Nat.add(sold, 1n+Nat.add(A.pred(c), o)), sum, Equal.sym(Nat, Nat.add(sold, 1n+Nat.add(A.pred(c), o)), 1n+Nat.add(sold, Nat.add(A.pred(c), o)), A.add_succ(sold, Nat.add(A.pred(c), o))), g)

def pass_5(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +f: {c == 1n+A.pred(c) : Nat}, +e: {A.pred(c) == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(o, c)) == sum : Nat}) -> {Nat.add(1n+sold, Nat.add(o, Lo.held(Se.bt(v)))) == sum : Nat}:
  %left_is(v, A.pred(c), e) : {1n+Nat.add(sold, Nat.add(o, _)) == sum : Nat}
  +g = {(%f : {Nat.add(sold, Nat.add(o, _)) == sum : Nat}; s) : {Nat.add(sold, Nat.add(o, 1n+A.pred(c))) == sum : Nat}}
  +h = {(%A.add_succ(o, A.pred(c)) : {Nat.add(sold, _) == sum : Nat}; g) : {Nat.add(sold, 1n+Nat.add(o, A.pred(c))) == sum : Nat}}
  Equal.trans(Nat, 1n+Nat.add(sold, Nat.add(o, A.pred(c))), Nat.add(sold, 1n+Nat.add(o, A.pred(c))), sum, Equal.sym(Nat, Nat.add(sold, 1n+Nat.add(o, A.pred(c))), 1n+Nat.add(sold, Nat.add(o, A.pred(c))), A.add_succ(sold, Nat.add(o, A.pred(c)))), h)
''')
for k in NM:
    E0 = 'On.Bt{Li.P0{}, low, n}'; E1 = 'On.Bt{Li.P0{}, M.one(), 1n+n}'; U = f'Tu.tally(rest, Tu.Of{{{k}n}})'; BX = 'On.Bt{b, low, n}'
    od2 = '@SI, ' + od(k) + ', +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat'; oa2 = f'{AS}, {oa(k)}, {ZS}, ds, rest, sold'
    VB = lambda x, a=AS: f'Vis({k}n, @CA, {a}, {bs(k, x)}, {ZS}, ds, rest, sold)'
    if k > 5:
        n_, q, cc, j = IT[k]; AK = f'rs, N, {q}, {cc}, E, W, lag, {su(k)}'
        napd = f'In.in_nap({AK}, {U}, low, n, 1n+n, ee{n_}, {PR[k]}, iI, jI, Lo.lt_le(n, 60n, l))'
        swn = f'in_swap({k}n, rest, {E1}, {AK}, {napd})'
    else:
        napd = f'way_none(ro, iO, jO, {RR[k]}, {U}, 1n+n, Lo.lt_le(n, 60n, l))'; swn = f'way_none(ro, iO, jO, {RR[k]}, Tu.tally(M.swap(rest), Tu.Of{{{k}n}}), 1n+n, Lo.lt_le(n, 60n, l))'
    offs = ', '.join('Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g)' if i == k else '{==}' for i in NM)
    o.append(f'''def dry_{k}(e: Bool, @C, @H, {od2}, +low: U32, +n: Nat, +g: {{Nat.is_eq(1n+n, 60n) == e : Bool}}, +l: {{Nat.is_lt(n, 60n) == True{{}} : Bool}}, +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, inv: Inv({st(b=bs(k, E0), to=f"Con{{{k}n, rest}}")}, @CA)) -> {VB(E0)}:
  match e:
    case False{{}}:
{opn("      ")}      ({st(b=bs(k, E1), ds=f"{k}n <> ds")}, (Sd.idle_{k}({SQ}, {oa(k)}, low, n, l, g), ({tup(k, napd, or_=f"Or.ord_same({k}n <> ds, rest, {naps(k, 'n')}, {naps(k, '1n+n')}, {offs}, Or.ord_go({k}n, ds, rest, {naps(k, 'n')}, or))")}, {{==}})))
    case True{{}}:
{opn("      ")}      ({st(b=bs(k, E1), to="M.swap(rest)")}, (Sd.sleep_{k}({SQ}, {oa(k)}, low, n, l, g), ({tup(k, swn, or_=f"Or.ord_nap_{k}(ds, rest, {naps(k, 'n')}, 1n+n, g, w, or)", f=swp)}, Tu.tally_swap(rest, Tu.Each{{}}))))
''')
    offv = ', '.join('Lo.awake_slid(v, n, w)' if i == k else '{==}' for i in NM)
    if k > 5:
        A2 = 'a2, b2'; S2 = 'sold'; ad = '+a2: Nat, +b2: Nat, '
        new_t = f'In.In_s(v, rs, N, {q}, {cc}, E, W, lag, Nat.add(a2, b2), {U})'; new_v = f'slid_in(v, rs, N, {q}, {cc}, E, W, lag, Nat.add(a2, b2), {U}, new)'
        smt = SUM(); mine_t = f'In.In({AK}, 1n+{U}, b, low, n)'
    else:
        A2 = AS; S2 = 'sold2'; ad = '+sold2: Nat, '; new_t = f'Way(Se.bt(v), ro, {RR[k]}, {U})'; new_v = 'new'
        H7 = lambda x: ((x, 'Lo.held(Q)') if k == 4 else ('Lo.held(O)', x))
        smt = SUM('sold2', *H7('Lo.held(Se.bt(v))')); mine_t = f'Way({BX}, ro, {RR[k]}, 1n+{U})'
    CP = ('M.Both(T.Le(a2, 20n), T.Le(b2, 20n))' if k > 5 else 'M.Both(T.Le(a0, 20n), T.Le(a1, 20n))'); CP0 = 'M.Both(T.Le(a0, 20n), T.Le(a1, 20n))'
    oth = ', '.join(f'{PR[i]}: ' + part(i) for i in NM if i != k); otha = ', '.join(PR[i] for i in NM if i != k)
    o.append(f'''def put_{k}(+v: Li.Slid, {ad}@C, {od2}, +b: Li.Pos, +low: U32, +n: Nat, +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}},
  +e: {{Sd.visit(tm, late, na, nb, t, {k}n, {wk(b=bs(k, BX))}) == {wk(a=A2, b=bs(k, "Se.bt(v)"), ds=f"{k}n <> tail2(ds)", sold=S2)} : G.Work}}, new: {new_t}, {oth}, cp: {CP}, or: {ordr(k, "n")}, sm: {smt}) -> {VB(BX)}:
  ({st(a=A2, b=bs(k, "Se.bt(v)"), ds=f"{k}n <> ds", sold=S2)}, (e, ({tup(k, new_v, or_=f"Or.ord_same({k}n <> ds, rest, {naps(k, 'n')}, {naps(k, 'Lo.nap(Se.bt(v))')}, {offv}, Or.ord_go({k}n, ds, rest, {naps(k, 'n')}, or))")}, {{==}})))
''')
    ARG = f'@CA, {oa2}, b, low, n, w'; SV = f'{SQ}, {oa(k)}, b, low, n, so'
    if k > 5:
        F = f'rs, On.quick(), most, okI, N, {q}, {cc}, E, W, lag, {su(k)}, {U}, b, low, n'
        f1 = 0; X, Z = f'{n_}{f1}', f'{n_}{1-f1}'
        STAY = f'Li.stay(b, On.quick()), {n_}0, {n_}1, {ARG}'; PS = 'Li.pass(b, On.quick())'
        TWO = f'two_in(rs, most, okI, N, {q}, {cc}, E, W, lag, {su(k)}, 1n+{U}, b, low, n, mine)'
        INP = f'In.in_pass({F}, ee{n_}, mine, so, g1)'
        def take(who, g):   # who: 0 A, 1 B
            c = '(Lo.lt_le(a0, 20n, g2), M.snd(T.Le(a0, 20n), T.Le(a1, 20n), cp))' if not who else '(M.fst(T.Le(a0, 20n), T.Le(a1, 20n), cp), Lo.lt_le(a1, 20n, g3))'
            v = INP if not who else f'slid_b({PS}, rs, N, {q}, {cc}, E, W, lag, {n_}0, {n_}1, {U}, {INP})'
            return (f'{PS}, 1n+{n_}0, {n_}1' if not who else f'{PS}, {n_}0, 1n+{n_}1'), v, c
        a1, v1, c1_ = take(f1, 'g2'); a2, v2, c2_ = take(1 - f1, 'g3')
        o.append(f'''def wet_{k}(e1: Bool, e2: Bool, e3: Bool, @C, @H, {od2}, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +mine: {mine_t}, {oth}, +cp: {CP0}, or: {ordr(k, "n")}, sm: {SUM()},
  +g1: {{Li.at_end(b, On.quick()) == e1 : Bool}}, +g2: {{Nat.is_lt({X}, 20n) == e2 : Bool}}, +g3: {{Nat.is_lt({Z}, 20n) == e3 : Bool}}) -> {VB(BX)}:
  match e1 e2 e3:
    case False{{}} e2 e3:
      put_{k}({STAY}, Sd.stays_{k}({SV}, g1), In.in_on({F}, ee{n_}, mine, g1), {otha}, cp, or, sm)
    case True{{}} True{{}} +e3:
      put_{k}({a1}, {ARG}, Sd.first_{k}(e3, {SV}, g1, {TWO}, g2, g3), {v1}, {otha}, {c1_}, or, sm)
    case True{{}} False{{}} True{{}}:
      put_{k}({a2}, {ARG}, Sd.second_{k}({SV}, g1, {TWO}, g2, g3), {v2}, {otha}, {c2_}, or, sm)
    case True{{}} False{{}} False{{}}:
      put_{k}({STAY}, Sd.waits_{k}({SV}, g2, g3), Db.in_held({F}, mine, full({n_}0, {n_}1, {"g3, g2" if f1 else "g2, g3"}), top, ht, h5{n_}, h4{n_}), {otha}, cp, or, sm)
''')
        dle = f'in_dry({AK}, 1n+{U}, low, n, mine)'; w2 = f', Nat.is_lt({X}, 20n), Nat.is_lt({Z}, 20n)'; ex = ', {==}, {==}'
    else:
        oq = 'Lo.held(Q)' if k == 4 else 'Lo.held(O)'; R = RR[k]
        o.append(f'''def wet_{k}(e1: Bool, @C, @H, {od2}, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +mine: {mine_t}, {oth}, cp: {CP0}, or: {ordr(k, "n")}, +sm: {SUM("sold", *H7("Li.count(b)"))},
  +g1: {{Li.at_end(b, {SP[k]}) == e1 : Bool}}) -> {VB(BX)}:
  match e1:
    case False{{}}:
      put_{k}(Li.stay(b, {SP[k]}), sold, {ARG}, Sd.stays_{k}({SV}, g1), way_on(ro, okO, {R}, {U}, b, low, n, mine, g1), {otha}, cp, or, stay_{k}(Li.stay(b, {SP[k]}), Li.count(b), {oq}, sold, sum, In.stay_left(b, {SP[k]}), sm))
    case True{{}}:
      put_{k}(Li.pass(b, {SP[k]}), 1n+sold, {ARG}, Sd.goes_{k}({SV}, g1, way_two(ro, okO, {R}, 1n+{U}, b, low, n, mine)), way_pass(ro, okO, {R}, {U}, b, low, n, mine, g1), {otha}, cp, or, pass_{k}(Li.pass(b, {SP[k]}), Li.count(b), {oq}, sold, sum, In.full_count(b, so), In.pass_left(b, {SP[k]}), sm))
''')
        dle = f'way_dry(ro, {R}, 1n+{U}, low, n, mine)'; w2 = ''; ex = ''
    IV = lambda x: f'Inv({st(b=bs(k, x), to=f"Con{{{k}n, rest}}")}, @CA)'
    t0 = f'''def vis_{k}.b(b: Li.Pos, @C, @H, {od2}, +low: U32, +n: Nat, +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, inv: {IV(BX)}) -> {VB(BX)}:
  match b:
    case Li.P0{{}}:
{opn("      ").replace(f"({PR[k]},", "(+mine,")}      +l = {{Lo.lt_of(n, {dle}, w) : {{Nat.is_lt(n, 60n) == True{{}} : Bool}}}}
      dry_{k}(Nat.is_eq(1n+n, 60n), @CA, @HA, {oa2}, low, n, {{==}}, l, w, {tup(k, "mine")})
'''
    for P, nn in (('P1', 1), ('P2', 2), ('P3', 3)):
        a, c = ', '.join(f'+h{i}' for i in range(nn)), ', '.join(f'h{i}' for i in range(nn)); q_ = f'Li.{P}{{{c}}}'
        t0 += f'''    case Li.{P}{{{a}}}:
{opn("      ")}      wet_{k}(Li.at_end({q_}, {SP[k]}){w2}, @CA, @HA, {oa2}, {q_}, low, n, {{==}}, w, {PR[k]}, {otha}, cp, or, sm, {{==}}{ex})
'''
    o.append(t0)
    o.append(f'''def awake_{k}(@C, @ST, +n: Nat, +e: {{Lo.nap({NM[k]}) == n : Nat}}, inv: {IV(NM[k])}) -> {{Nat.is_eq(n, 60n) == False{{}} : Bool}}:
{opn()}  %e : {{Nat.is_eq(_, 60n) == False{{}} : Bool}}
  Or.own_{k}(ds, rest, {naps()}, or)

def vis_{k}({NM[k]}: On.Bt, @C, @H, {od2}, +inv: {IV(NM[k])}) -> {VB(NM[k])}:
  match {NM[k]}:
    case On.Bt{{+b, +low, +n}}:
      vis_{k}.b(b, @CA, @HA, {oa2}, low, n, awake_{k}(@CA, {AS}, {bs(k, BX)}, {ZS}, ds, rest, sold, n, {{==}}, inv), inv)
''')
I0 = lambda i: f'Inv({st(to=f"Con{{{i}, rest}}")}, @CA)'
OS = ''.join(f'  (h{i}, u{i}) = {"or" if not i else f"u{i-1}"}\n' for i in range(6))
o.append(f'''# ---- Whichever block is next ----

def not_0(@C, @ST, inv: {I0("0n")}) -> Empty:
{opn()}{OS}  Po.in_range.at(Tu.tally(ds, Tu.Of{{0n}}), Tu.tally(rest, Tu.Of{{0n}}), h3)

def not_1(@C, @ST, inv: {I0("1n")}) -> Empty:
{opn()}{OS}  Po.in_range.at(Tu.tally(ds, Tu.Of{{1n}}), Tu.tally(rest, Tu.Of{{1n}}), h4)

def not_10(+j: Nat, @C, @ST, inv: {I0("10n+j")}) -> Empty:
{opn()}{OS}  Po.in_range(10n+j, 10n, ds, rest, h5, A.zero_le(j))

def visits(i: Nat, @C, @H, @ST, +inv: {I0("i")}) -> Vis(i, @CA, @STA):
  match i:
    case 0n:
      Empty.absurd(Vis(0n, @CA, @STA), not_0(@CA, @STA, inv))
    case 1n:
      Empty.absurd(Vis(1n, @CA, @STA), not_1(@CA, @STA, inv))''')
for i in range(2, 10):
    call = f'vis_{i}({NM[i]}, @CA, @HA, {AS}, {oa(i)}, {ZS}, ds, rest, sold, inv)' if i in NM else f'vis_{i}(@CA, @STA, inv)'
    o[-1] += f'\n    case {i}n:\n      {call}'
VI = f'Sd.visit(tm, late, na, nb, t, i, {wk()})'
o[-1] += f'''
    case 10n++j:
      Empty.absurd(Vis(10n+j, @CA, @STA), not_10(j, @CA, @STA, inv))

# ---- The loop ----

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{{{AS}, {ALLB}, {ZS}, ds, todo, sold}}:
      todo

def End(+f: Nat, @C, +x: St) -> Data:
  Sigma<&2, &2, St, v => M.Both({{G.run(f, D.parts(tm, late, na, nb), t, work_st(x, @KK)) == work_st(v, @KK) : G.Work}}, M.Both(Inv(v, @CA), {{todo_of(v) == Nil{{}} : +List<Nat>}}))>

def onward(+f: Nat, @C, +i: Nat, @ST, +x: St, +e: {{{VI} == work_st(x, @KK) : G.Work}}, n: End(f, @CA, x)) -> End(1n+f, @CA, {st(to="Con{i, rest}")}):
  (+v, r) = n
  (+g, r2) = r
  (v, ((%Equal.sym(G.Work, {VI}, work_st(x, @KK), e) : {{G.run(f, D.parts(tm, late, na, nb), t, _) == work_st(v, @KK) : G.Work}}; g), r2))

def loop.next(+f: Nat, @C, @H, +i: Nat, @ST, v: Vis(i, @CA, @STA), +l: T.Le(Tu.tally(rest, Tu.Each{{}}), f), go: @+x:St -> Inv(x, @CA) -> T.Le(size_of(x), f) -> End(f, @CA, x)) -> End(1n+f, @CA, {st(to="Con{i, rest}")}):
  (+x, r) = v
  (+e, r2) = r
  (n, g) = r2
  onward(f, @CA, i, @STA, x, e, go(x, n, Lo.fits(size_of(x), Tu.tally(rest, Tu.Each{{}}), f, g, l)))

# All the visits that are left. f: fuel.
def loop(f: Nat, @C, @H, x: St, +inv: Inv(x, @CA), +l: T.Le(size_of(x), f)) -> End(f, @CA, x):
  match f x:'''
PS = '+a0, +a1, +O, +Q, +C, +z, +ds'
for fp in ('0n', '1n++f'):
    o[-1] += f'''
    case {fp} St{{{PS}, Nil{{}}, +sold}}:
      ({st(to="Nil{}")}, ({{==}}, (inv, {{==}})))
    case {fp} St{{{PS}, Con{{+i, +rest}}, +sold}}:
      ''' + (f'Empty.absurd(End(0n, @CA, {st(to="Con{i, rest}")}), A.false_true(l))' if fp == '0n' else 'loop.next(f, @CA, @HA, i, @STA, visits(i, @CA, @HA, @STA, inv), l, v => m => j => loop(f, @CA, @HA, v, m, j))')
open(f'{H}/src/MultiPairLoop.bend', 'w').write('\n'.join(o).replace('def one_of(+A1: Data, +B1: Data, h: M.Both(A1, B1)) -> A1:\n  M.fst(A1, B1, h)\n\n', '') + '\n')
# the belt that waits because both crucibles are full
s = open(f'{H}/src/MultiCruBelt.bend').read(); i = s.index('# The front item is refused')
head = s[:s.index('# An inlet belt')]
open(f'{H}/src/MultiPairBelt.bend', 'w').write(head + '''# An inlet belt of the 6x4 with two multi-presses that waits, because both are full at 20.
# As in MultiCruBelt.bend. Written by explore/multi/gen_pair_loop.py and fill.py.

''' + s[i:].replace('the crucible holds 30', 'the presses hold 40').replace('30n', '40n').replace('35n', '45n').replace('35 *', '45 *').replace('30 *', '40 *'))
