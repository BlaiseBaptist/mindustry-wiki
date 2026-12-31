#!/usr/bin/env python3
"""Writes src/MultiCruLoop.bend: the rest of a tick of the 3x4 with one crucible, after the crucible's turn."""
import os
H = os.path.dirname(os.path.abspath(__file__))
NM = {4: 'S', 5: 'C', 6: 'Y', 7: 'O'}; IT = {4: ('s', 'qs', 'Cs', 0), 5: ('c', 'qc', 'Cc', 1), 6: ('y', 'qy', 'Cy', 3)}
def bs(k, x): return ', '.join(x if i == k else NM[i] for i in NM)
def od(k): return ', '.join(f'+{NM[i]}: On.Bt' for i in NM if i != k)
def oa(k): return ', '.join(NM[i] for i in NM if i != k)
def cnt(v, k): return {'s': 's', 'c': 'c', 'y': 'y', 'k': 'k'} | {k: v} if k else {'s': 's', 'c': 'c', 'y': 'y', 'k': 'k'}
def st(a='s, c, y', b='S, C, Y, O', z='z0, z1, z3', ds='ds', to='rest', sold='sold'): return f'St{{{a}, {b}, {z}, {ds}, {to}, {sold}}}'
def naps(k=0, x=''): return ', '.join(x if i == k else f'Lo.nap({NM[i]})' for i in NM)
def ordr(k, x, ds='ds', to=None): return f'Or.Ord({ds}, {to or f"Con{{{k}n, rest}}"}, {naps(k, x)})'
def wk(a='s, c, y', b='S, C, Y, O', z='z0, z1, z3', ds='Lo.tail(ds)', to='rest', sold='sold'):
    s, c, y = a.split(', '); return f'Cu.work(Cu.Kt{{{s}, {c}, k, {y}, p, tn}}, {b}, {z}, {ds}, {to}, {sold})'
Mt = 'Cu.Kt{s, c, k, y, p, tn}'
SQ = f'tm, late, codes, t, {Mt}, z0, z1, z3, Lo.tail(ds), rest, sold'
o = ['''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruOne.bend as Cu
import ./MultiCruOrder.bend as Or
import ./MultiCruSteps.bend as Sc
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiOutlet.bend as Ou
import ./MultiSteps.bend as Se
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The rest of a tick of the 3x4 with one crucible, after the crucible: its four
# belts, the supply's belts and the still blocks in any order.
# Written by explore/multi/gen_cru_loop.py.
#
# N: the work asked in a tick. qs, qc, qy: what a sand, a coal, a pyratite is worth.
# lag: the work asked and not done. W: what the craft's steps to come are worth.
# R: the belt outside is open for sure after R more visits than those of this tick.
# top: the most the crucible may be behind. k: silicon in the crucible.

@def C = +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat
@def CA = tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum
@def HI = +ee: T.Le(E, Nat.mul(5n, q)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, q), Cq))
@def ST = +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat
@def STA = s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold
''']
HD = ['+okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{}))', '+iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one()))', '+jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}',
  '+okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{}))', '+iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one()))', '+jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}', '+ht: T.Le(lag, Nat.add(top, N))']
HN = 'okI, iI, jI, okO, iO, jO, ht'.split(', ')
for v, q, c, _ in IT.values():
    HD += [f'+ee{v}: T.Le(E{v}, Nat.mul(5n, {q}))', f'+h5{v}: T.Le(Nat.mul(most, N), Nat.mul(5n, {q}))', f'+h4{v}: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, {q}), {c}))']
    HN += [f'ee{v}', f'h5{v}', f'h4{v}']
o.append('@def H = ' + ', '.join(HD) + '\n@def HA = ' + ', '.join(HN) + '\n')
def inb(k, x=None, v=None, u=None, to='rest'):
    n, q, c, _ = IT[k]; return f'Be.In_b({x or NM[k]}, rs, N, {q}, {c}, E{c[1]}, W, lag, {v or n}, {u or f"Tu.tally({to}, Tu.Of{{{k}n}})"})'
def way(x='O', u=None, to='rest'): return f'Way({x}, ro, R, {u or f"Tu.tally({to}, Tu.Of{{7n}})"})'
PR = {4: 'i4', 5: 'i5', 6: 'i6', 7: 'w7'}
def opn(ind='  ', src='inv'): return f'{ind}(i4, r1) = {src}\n{ind}(i5, r2) = r1\n{ind}(i6, r3) = r2\n{ind}(w7, r4) = r3\n{ind}(or, sm) = r4\n'
def tup(k=0, new='', or_='or', sm='sm', f=lambda k, x: x): return '(' + ', ('.join([new if i == k else f(i, PR[i]) for i in PR] + [f'{or_}, {sm}']) + ')' * 5
o.append('''def Way(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{+b, +low, +n}:
      M.Both(Ta.K(ro, b, low, Nat.add(R, u)), In.Dry(b, low, n))

type St is Data:
  St{s: Nat, c: Nat, y: Nat, S: On.Bt, C: On.Bt, Y: On.Bt, O: On.Bt, z0: Nat, z1: Nat, z3: Nat, ds: +List<Nat>, todo: +List<Nat>, sold: Nat}

def work_st(x: St, +k: Nat, +p: U32, +tn: Nat) -> G.Work:
  match x:
    case St{s, c, y, S, C, Y, O, z0, z1, z3, +ds, todo, sold}:
      Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, O, z0, z1, z3, Lo.tail(ds), todo, sold)
''')
o.append(f'''def Inv(x: St, @C) -> Data:
  match x:
    case St{{+s, +c, +y, +S, +C, +Y, +O, z0, z1, z3, +ds, +todo, +sold}}:
      M.Both({inb(4, to="todo")}, M.Both({inb(5, to="todo")}, M.Both({inb(6, to="todo")}, M.Both({way(to="todo")}, M.Both(Or.Ord(ds, todo, {naps()}), {{Nat.add(sold, Lo.held(O)) == sum : Nat}})))))

def size_of(x: St) -> Nat:
  match x:
    case St{{s, c, y, S, C, Y, O, z0, z1, z3, ds, todo, sold}}:
      Tu.tally(todo, Tu.Each{{}})

# After the visit of block i there is a state in short form again.
def Vis(+i: Nat, @C, @ST) -> Data:
  Sigma<&2, &2, St, x => M.Both({{Sc.visit(tm, late, codes, t, i, {wk()}) == work_st(x, k, p, tn) : G.Work}}, M.Both(Inv(x, @CA), {{size_of(x) == Tu.tally(rest, Tu.Each{{}}) : Nat}}))>

# ---- Swapping the order changes no count ----

def in_swap(+j: Nat, +rest: +List<Nat>, x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, i: Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(rest, Tu.Of{{j}}))) -> Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(M.swap(rest), Tu.Of{{j}})):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{{j}}), Tu.tally(rest, Tu.Of{{j}}), Tu.tally_swap(rest, Tu.Of{{j}})) : Be.In_b(x, rs, N, q, Cq, E, W, lag, a, _)
  i

def way_swap(+rest: +List<Nat>, x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, i: {way("x")}) -> {way("x", to="M.swap(rest)")}:
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{{7n}}), Tu.tally(rest, Tu.Of{{7n}}), Tu.tally_swap(rest, Tu.Of{{7n}})) : Way(x, ro, R, _)
  i
''')
def swp(k, x):
    if k == 7: return f'way_swap(rest, O, ro, R, {x})'
    n, q, c, _ = IT[k]; return f'in_swap({k}n, rest, {NM[k]}, rs, N, {q}, {c}, E{c[1]}, W, lag, {n}, {x})'
o.append('# ---- The sorters, the node, the sink and the supply\'s belts ----\n')
for i in (1, 2, 3, 11):
    o.append(f'''def vis_{i}(@C, @ST, inv: Inv({st(to=f"Con{{{i}n, rest}}")}, @CA)) -> Vis({i}n, @CA, @STA):
{opn()}  ({st(ds=f"{i}n <> ds")}, (Sc.still_{i}({SQ}, S, C, Y, O), ({tup(or_=f"Or.ord_go({i}n, ds, rest, {naps()}, or)")}, {{==}})))
''')
for i, z in ((8, 'z0'), (9, 'z1'), (10, 'z3')):
    zs = ', '.join(f'Se.tire({q})' if q == z else q for q in ('z0', 'z1', 'z3'))
    o.append(f'''def vis_{i}.at(b: Bool, @C, @ST, +e: {{Nat.is_eq(Se.tire({z}), 60n) == b : Bool}}, inv: Inv({st(to=f"Con{{{i}n, rest}}")}, @CA)) -> Vis({i}n, @CA, @STA):
  match b:
    case False{{}}:
{opn("      ")}      ({st(ds=f"{i}n <> ds", z=zs)}, (Sc.supply_{i}(False{{}}, {SQ}, S, C, Y, O, e), ({tup(or_=f"Or.ord_go({i}n, ds, rest, {naps()}, or)")}, {{==}})))
    case True{{}}:
{opn("      ")}      ({st(to="M.swap(rest)", z=zs)}, (Sc.supply_{i}(True{{}}, {SQ}, S, C, Y, O, e), ({tup(or_=f"Or.ord_nap_{i}(ds, rest, {naps()}, or)", f=swp)}, Tu.tally_swap(rest, Tu.Each{{}}))))

def vis_{i}(@C, @ST, inv: Inv({st(to=f"Con{{{i}n, rest}}")}, @CA)) -> Vis({i}n, @CA, @STA):
  vis_{i}.at(Nat.is_eq(Se.tire({z}), 60n), @CA, @STA, {{==}}, inv)
''')
o.append('''# ---- The belts ----

def in_dry(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, W, lag, a, u, Li.P0{}, low, n)) -> T.Le(n, 60n):
  (w, r) = i
  (k, r2) = r
  (it, d) = r2
  (d1, d2) = d
  d2

def way_dry(+ro: +List<Ta.Page>, +R: Nat, +u: Nat, +low: U32, +n: Nat, i: Way(On.Bt{Li.P0{}, low, n}, ro, R, u)) -> T.Le(n, 60n):
  (k, d) = i
  (d1, d2) = d
  d2

def slid_in(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, W, lag, a, u)) -> Be.In_b(Se.bt(v), rs, N, q, C, E, W, lag, a, u):
  match v:
    case Li.Slid{b, low, g}:
      i

def two_in(+rs: +List<Ta.Page>, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, W, lag, a, u, b, low, n)) -> M.No(U32.is_le(M.one(), Li.second(b, On.quick()))):
  (+w, r) = i
  (k, r2) = r
  Ta.k_two(rs, On.quick(), most, True{}, ok, b, low, w, k)

def way_slid(s: Li.Slid, +ro: +List<Ta.Page>, +R: Nat, +u: Nat, k: Ta.Slid_k(s, ro, Nat.add(R, u)), c: In.Clear(s)) -> Way(Se.bt(s), ro, R, u):
  match s:
    case Li.Slid{+b, +low, +gone}:
      (k, In.dry(b, low, gone, c))

def way_none(+ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +R: Nat, +u: Nat, +n: Nat, +g: T.Le(n, 60n)) -> Way(On.Bt{Li.P0{}, M.one(), n}, ro, R, u):
  ((Ta.Ix{0n, 0n}, (iO, A.le_trans(Ta.wait(ro, Ta.Ix{0n, 0n}), 0n, Nat.add(R, u), A.le_of_eq(Ta.wait(ro, Ta.Ix{0n, 0n}), 0n, jO), A.zero_le(Nat.add(R, u))))), ({==}, g))

def way_on(+ro: +List<Ta.Page>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, 1n+u), +h: M.No(Li.at_end(b, On.slow()))) -> Way(Se.bt(Li.stay(b, On.slow())), ro, R, u):
  (k, d) = i
  way_slid(Li.stay(b, On.slow()), ro, R, u, Ta.slid_more(Li.stay(b, On.slow()), ro, Nat.sub(Nat.add(R, 1n+u), 1n), Nat.add(R, u), Ta.k_on(ro, On.slow(), 35n, True{}, okO, b, low, Nat.add(R, 1n+u), k, h), Ou.less(Nat.add(R, 1n+u), R, u, A.le_refl(Nat.add(R, 1n+u)))), In.clear_stay(b, On.slow()))

def way_pass(+ro: +List<Ta.Page>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, 1n+u), +h: M.Yes(Li.at_end(b, On.slow()))) -> Way(Se.bt(Li.pass(b, On.slow())), ro, R, u):
  (k, d) = i
  way_slid(Li.pass(b, On.slow()), ro, R, u, Ta.slid_more(Li.pass(b, On.slow()), ro, Nat.sub(Nat.add(R, 1n+u), 1n), Nat.add(R, u), Ta.k_pass(ro, On.slow(), 35n, True{}, okO, b, low, Nat.add(R, 1n+u), k, h), Ou.less(Nat.add(R, 1n+u), R, u, A.le_refl(Nat.add(R, 1n+u)))), In.clear_pass(b, On.slow()))

def way_two(+ro: +List<Ta.Page>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, u)) -> M.No(U32.is_le(M.one(), Li.second(b, On.slow()))):
  (k, d) = i
  Ta.k_two(ro, On.slow(), 35n, True{}, okO, b, low, Nat.add(R, u), k)
''')
for k in NM:
    E0 = 'On.Bt{Li.P0{}, low, n}'; E1 = 'On.Bt{Li.P0{}, M.one(), 1n+n}'; U = f'Tu.tally(rest, Tu.Of{{{k}n}})'; BX = 'On.Bt{b, low, n}'
    od2 = '+s: Nat, +c: Nat, +y: Nat, ' + od(k) + ', +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat'; oa2 = f's, c, y, {oa(k)}, z0, z1, z3, ds, rest, sold'
    VB = lambda x: f'Vis({k}n, @CA, s, c, y, {bs(k, x)}, z0, z1, z3, ds, rest, sold)'
    if k < 7:
        n_, q, cc, j = IT[k]
        napd = f'In.in_nap(rs, N, {q}, {cc}, E{cc[1]}, W, lag, {n_}, {U}, low, n, 1n+n, ee{n_}, {PR[k]}, iI, jI, Lo.lt_le(n, 60n, l))'
        swn = f'in_swap({k}n, rest, {E1}, rs, N, {q}, {cc}, E{cc[1]}, W, lag, {n_}, {napd})'
    else:
        napd = f'way_none(ro, iO, jO, R, {U}, 1n+n, Lo.lt_le(n, 60n, l))'; swn = f'way_none(ro, iO, jO, R, Tu.tally(M.swap(rest), Tu.Of{{7n}}), 1n+n, Lo.lt_le(n, 60n, l))'
    offs = ', '.join('Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g)' if i == k else '{==}' for i in NM)
    o.append(f'''def dry_{k}(e: Bool, @C, @H, {od2}, +low: U32, +n: Nat, +g: {{Nat.is_eq(1n+n, 60n) == e : Bool}}, +l: {{Nat.is_lt(n, 60n) == True{{}} : Bool}}, +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, inv: Inv({st(b=bs(k, E0), to=f"Con{{{k}n, rest}}")}, @CA)) -> {VB(E0)}:
  match e:
    case False{{}}:
{opn("      ")}      ({st(b=bs(k, E1), ds=f"{k}n <> ds")}, (Sc.idle_{k}({SQ}, {oa(k)}, low, n, l, g), ({tup(k, napd, or_=f"Or.ord_same({k}n <> ds, rest, {naps(k, 'n')}, {naps(k, '1n+n')}, {offs}, Or.ord_go({k}n, ds, rest, {naps(k, 'n')}, or))")}, {{==}})))
    case True{{}}:
{opn("      ")}      ({st(b=bs(k, E1), to="M.swap(rest)")}, (Sc.sleep_{k}({SQ}, {oa(k)}, low, n, l, g), ({tup(k, swn, or_=f"Or.ord_nap_{k}(ds, rest, {naps(k, 'n')}, 1n+n, g, w, or)", f=swp)}, Tu.tally_swap(rest, Tu.Each{{}}))))
''')
    offv = ', '.join('Lo.awake_slid(v, n, w)' if i == k else '{==}' for i in NM)
    S2 = 'sold2'; A2 = 's, c, y'; ad = ''
    if k < 7: A2 = ', '.join('a2' if v == n_ else v for v in 'scy'); S2 = 'sold'; ad = '+a2: Nat, '
    else: ad = '+sold2: Nat, '
    inv0 = {i: (f'{PR[i]}: ' + (inb(i) if i < 7 else way())) for i in NM if i != k}
    new_t = f'In.In_s(v, rs, N, {q}, {cc}, E{cc[1]}, W, lag, a2, {U})' if k < 7 else f'Way(Se.bt(v), ro, R, {U})'
    new_v = f'slid_in(v, rs, N, {q}, {cc}, E{cc[1]}, W, lag, a2, {U}, new)' if k < 7 else 'new'
    smt = '{Nat.add(sold, Lo.held(O)) == sum : Nat}' if k < 7 else '{Nat.add(sold2, Lo.held(Se.bt(v))) == sum : Nat}'
    mine_t = f'In.In(rs, N, {q}, {cc}, E{cc[1]}, W, lag, {n_}, 1n+{U}, b, low, n)' if k < 7 else f'Way({BX}, ro, R, 1n+{U})'
    oth = ', '.join(inv0.values()); otha = ', '.join(PR[i] for i in NM if i != k)
    o.append(f'''def put_{k}(+v: Li.Slid, {ad}@C, {od2}, +b: Li.Pos, +low: U32, +n: Nat, +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}},
  +e: {{Sc.visit(tm, late, codes, t, {k}n, {wk(b=bs(k, BX))}) == {wk(a=A2, b=bs(k, "Se.bt(v)"), ds=f"{k}n <> Lo.tail(ds)", sold=S2)} : G.Work}}, new: {new_t}, {oth}, or: {ordr(k, "n")}, sm: {smt}) -> {VB(BX)}:
  ({st(a=A2, b=bs(k, "Se.bt(v)"), ds=f"{k}n <> ds", sold=S2)}, (e, ({tup(k, new_v, or_=f"Or.ord_same({k}n <> ds, rest, {naps(k, 'n')}, {naps(k, 'Lo.nap(Se.bt(v))')}, {offv}, Or.ord_go({k}n, ds, rest, {naps(k, 'n')}, or))")}, {{==}})))
''')
    ARG = f'@CA, {oa2}, b, low, n, w'; SV = f'{SQ}, {oa(k)}, b, low, n, so'
    if k < 7:
        F = f'rs, On.quick(), most, okI, N, {q}, {cc}, E{cc[1]}, W, lag, {n_}, {U}, b, low, n'
        o.append(f'''def wet_{k}(e1: Bool, e2: Bool, @C, @H, {od2}, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +mine: {mine_t}, {oth}, or: {ordr(k, "n")}, sm: {{Nat.add(sold, Lo.held(O)) == sum : Nat}},
  +g1: {{Li.at_end(b, On.quick()) == e1 : Bool}}, +g2: {{Nat.is_lt({n_}, 30n) == e2 : Bool}}) -> {VB(BX)}:
  match e1 e2:
    case False{{}} e2:
      put_{k}(Li.stay(b, On.quick()), {n_}, {ARG}, Sc.stays_{k}({SV}, g1), In.in_on({F}, ee{n_}, mine, g1), {otha}, or, sm)
    case True{{}} True{{}}:
      put_{k}(Li.pass(b, On.quick()), 1n+{n_}, {ARG}, Sc.goes_{k}({SV}, g1, two_in(rs, most, okI, N, {q}, {cc}, E{cc[1]}, W, lag, {n_}, 1n+{U}, b, low, n, mine), g2), In.in_pass({F}, ee{n_}, mine, so, g1), {otha}, or, sm)
    case True{{}} False{{}}:
      put_{k}(Li.stay(b, On.quick()), {n_}, {ARG}, Sc.waits_{k}({SV}, g2), Be.in_held({F}, mine, Lo.not_lt({n_}, 30n, g2), top, ht, h5{n_}, h4{n_}), {otha}, or, sm)
''')
        dle = f'in_dry(rs, N, {q}, {cc}, E{cc[1]}, W, lag, {n_}, 1n+{U}, low, n, mine)'; w2 = f', Nat.is_lt({n_}, 30n)'; ex = ', {==}'; sp = 'On.quick()'
    else:
        o.append(f'''def wet_7(e1: Bool, @C, @H, {od2}, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +mine: {mine_t}, {oth}, or: {ordr(k, "n")}, +sm: {{Nat.add(sold, Li.count(b)) == sum : Nat}},
  +g1: {{Li.at_end(b, On.slow()) == e1 : Bool}}) -> {VB(BX)}:
  match e1:
    case False{{}}:
      put_7(Li.stay(b, On.slow()), sold, {ARG}, Sc.stays_7({SV}, g1), way_on(ro, okO, R, {U}, b, low, n, mine, g1), {otha}, or, Lo.stay_sum(Li.stay(b, On.slow()), Li.count(b), sold, sum, In.stay_left(b, On.slow()), sm))
    case True{{}}:
      put_7(Li.pass(b, On.slow()), 1n+sold, {ARG}, Sc.goes_7({SV}, g1, way_two(ro, okO, R, 1n+{U}, b, low, n, mine)), way_pass(ro, okO, R, {U}, b, low, n, mine, g1), {otha}, or, Lo.pass_sum(Li.pass(b, On.slow()), Li.count(b), sold, sum, In.full_count(b, so), In.pass_left(b, On.slow()), sm))
''')
        dle = f'way_dry(ro, R, 1n+{U}, low, n, mine)'; w2 = ''; ex = ''; sp = 'On.slow()'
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
{opn("      ")}      wet_{k}(Li.at_end({q_}, {sp}){w2}, @CA, @HA, {oa2}, {q_}, low, n, {{==}}, w, {PR[k]}, {otha}, or, sm, {{==}}{ex})
'''
    o.append(t0)
    o.append(f'''def awake_{k}(@C, @ST, +n: Nat, +e: {{Lo.nap({NM[k]}) == n : Nat}}, inv: {IV(NM[k])}) -> {{Nat.is_eq(n, 60n) == False{{}} : Bool}}:
{opn()}  %e : {{Nat.is_eq(_, 60n) == False{{}} : Bool}}
  Or.own_{k}(ds, rest, {naps()}, or)

def vis_{k}({NM[k]}: On.Bt, @C, @H, {od2}, +inv: {IV(NM[k])}) -> {VB(NM[k])}:
  match {NM[k]}:
    case On.Bt{{+b, +low, +n}}:
      vis_{k}.b(b, @CA, @HA, {oa2}, low, n, awake_{k}(@CA, s, c, y, {bs(k, BX)}, z0, z1, z3, ds, rest, sold, n, {{==}}, inv), inv)
''')
I0 = lambda i: f'Inv({st(to=f"Con{{{i}, rest}}")}, @CA)'
OS = '  (h4, u1) = or\n  (h5, u2) = u1\n  (h6, u3) = u2\n  (h7, u4) = u3\n  (h0, u5) = u4\n  (hp, hr) = u5\n'
o.append(f'''# ---- Whichever block is next ----

def not_0(@C, @ST, inv: {I0("0n")}) -> Empty:
{opn()}{OS}  Po.in_range.at(Tu.tally(ds, Tu.Of{{0n}}), Tu.tally(rest, Tu.Of{{0n}}), h0)

def not_12(+j: Nat, @C, @ST, inv: {I0("12n+j")}) -> Empty:
{opn()}{OS}  Po.in_range(12n+j, 12n, ds, rest, hp, A.zero_le(j))

def visits(i: Nat, @C, @H, @ST, +inv: {I0("i")}) -> Vis(i, @CA, @STA):
  match i:
    case 0n:
      Empty.absurd(Vis(0n, @CA, @STA), not_0(@CA, @STA, inv))''')
for i in range(1, 12):
    if i in NM: call = f'vis_{i}({NM[i]}, @CA, @HA, s, c, y, {oa(i)}, z0, z1, z3, ds, rest, sold, inv)'
    else: call = f'vis_{i}(@CA, @STA, inv)'
    o[-1] += f'\n    case {i}n:\n      {call}'
VI = f'Sc.visit(tm, late, codes, t, i, {wk()})'
o[-1] += f'''
    case 12n++j:
      Empty.absurd(Vis(12n+j, @CA, @STA), not_12(j, @CA, @STA, inv))

# ---- The loop ----

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{{s, c, y, S, C, Y, O, z0, z1, z3, ds, todo, sold}}:
      todo

def End(+f: Nat, @C, +x: St) -> Data:
  Sigma<&2, &2, St, v => M.Both({{G.run(f, Sc.parts(tm, late, codes), t, work_st(x, k, p, tn)) == work_st(v, k, p, tn) : G.Work}}, M.Both(Inv(v, @CA), {{todo_of(v) == Nil{{}} : +List<Nat>}}))>

def onward(+f: Nat, @C, +i: Nat, @ST, +x: St, +e: {{{VI} == work_st(x, k, p, tn) : G.Work}}, n: End(f, @CA, x)) -> End(1n+f, @CA, {st(to="Con{i, rest}")}):
  (+v, r) = n
  (+g, r2) = r
  (v, ((%Equal.sym(G.Work, {VI}, work_st(x, k, p, tn), e) : {{G.run(f, Sc.parts(tm, late, codes), t, _) == work_st(v, k, p, tn) : G.Work}}; g), r2))

def loop.next(+f: Nat, @C, @H, +i: Nat, @ST, v: Vis(i, @CA, @STA), +l: T.Le(Tu.tally(rest, Tu.Each{{}}), f), go: @+x:St -> Inv(x, @CA) -> T.Le(size_of(x), f) -> End(f, @CA, x)) -> End(1n+f, @CA, {st(to="Con{i, rest}")}):
  (+x, r) = v
  (+e, r2) = r
  (n, g) = r2
  onward(f, @CA, i, @STA, x, e, go(x, n, Lo.fits(size_of(x), Tu.tally(rest, Tu.Each{{}}), f, g, l)))

# All the visits that are left. f: fuel.
def loop(f: Nat, @C, @H, x: St, +inv: Inv(x, @CA), +l: T.Le(size_of(x), f)) -> End(f, @CA, x):
  match f x:'''
PS = '+s, +c, +y, +S, +C, +Y, +O, +z0, +z1, +z3, +ds'
for fp in ('0n', '1n++f'):
    o[-1] += f'''
    case {fp} St{{{PS}, Nil{{}}, +sold}}:
      ({st(to="Nil{}")}, ({{==}}, (inv, {{==}})))
    case {fp} St{{{PS}, Con{{+i, +rest}}, +sold}}:
      ''' + (f'Empty.absurd(End(0n, @CA, {st(to="Con{i, rest}")}), A.false_true(l))' if fp == '0n' else 'loop.next(f, @CA, @HA, i, @STA, visits(i, @CA, @HA, @STA, inv), l, v => m => j => loop(f, @CA, @HA, v, m, j))')
o[-1] += '\n'
open(f'{H}/src/MultiCruLoop.bend', 'w').write('\n'.join(x for x in o).replace('@def HI = +ee: T.Le(E, Nat.mul(5n, q)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, q), Cq))\n', ''))
