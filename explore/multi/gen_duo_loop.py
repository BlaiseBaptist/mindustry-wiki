#!/usr/bin/env python3
"""Writes src/MultiDuoLoop.bend: the rest of a tick of the 6x4 with two crucibles, after their turns."""
import os
H = os.path.dirname(os.path.abspath(__file__))
NM = {6: 'O', 7: 'Q', 8: 'S', 9: 'C', 10: 'Y'}; IT = {8: ('s', 'qs', 'Cs', 0), 9: ('c', 'qc', 'Cc', 1), 10: ('y', 'qy', 'Cy', 3)}; RR = {6: 'R0', 7: 'R1'}
AS = 's0, c0, y0, s1, c1, y1'; ALLB = 'O, Q, S, C, Y'; ZS = 'z0, z1, z3'
def bs(k, x): return ', '.join(x if i == k else NM[i] for i in NM)
def od(k): return ', '.join(f'+{NM[i]}: On.Bt' for i in NM if i != k)
def oa(k): return ', '.join(NM[i] for i in NM if i != k)
def st(a=AS, b=ALLB, z=ZS, ds='ds', to='rest', sold='sold'): return f'St{{{a}, {b}, {z}, {ds}, {to}, {sold}}}'
def naps(k=0, x=''): return ', '.join(x if i == k else f'Lo.nap({NM[i]})' for i in NM)
def ordr(k, x, ds='ds', to=None): return f'Or.Ord({ds}, {to or f"Con{{{k}n, rest}}"}, {naps(k, x)})'
def kts(a=AS):
    s0, c0, y0, s1, c1, y1 = a.split(', '); return f'Cu.Kt{{{s0}, {c0}, k0, {y0}, p0, t0}}, Cu.Kt{{{s1}, {c1}, k1, {y1}, p1, t1}}'
def wk(a=AS, b=ALLB, z=ZS, ds='tail2(ds)', to='rest', sold='sold'): return f'D.work({kts(a)}, {b}, {z}, {ds}, {to}, {sold})'
SQ = f'tm, late, na, nb, t, {kts()}, {ZS}, tail2(ds), rest, sold'
o = ['''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruOne.bend as Cu
import ./MultiCruSteps.bend as Sc
import ./MultiDuoBelt.bend as Db
import ./MultiDuoOne.bend as D
import ./MultiDuoOrder.bend as Or
import ./MultiDuoSteps.bend as Sd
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

# The rest of a tick of the 6x4 with two crucibles (MultiDuoOne.bend), after them: the
# five belts, the supply's belts and the still blocks in any order.
# Written by explore/multi/gen_duo_loop.py and fill.py.
#
# N: the work asked in a tick. qs, qc, qy: what a sand, a coal, a pyratite is worth.
# lag: the work asked and not done by both. W: what the steps to come of both are worth.
# R0, R1: the way out of A, of B is open for sure after so many visits more than those of
# this tick. top: the most both may be behind.

@def C = +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat
@def CA = tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum
@def SI = +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat
@def ST = @SI, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat
@def STA = s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold
''']
HD = ['+okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{}))', '+iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one()))', '+jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}',
  '+okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{}))', '+iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one()))', '+jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}', '+ht: T.Le(lag, Nat.add(top, N))']
HN = 'okI, iI, jI, okO, iO, jO, ht'.split(', ')
for v, q, c, _ in IT.values():
    HD += [f'+ee{v}: T.Le(E{v}, Nat.mul(5n, {q}))', f'+h5{v}: T.Le(Nat.mul(most, N), Nat.mul(5n, {q}))', f'+h4{v}: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, {q}), {c}))']
    HN += [f'ee{v}', f'h5{v}', f'h4{v}']
o.append('@def H = ' + ', '.join(HD) + '\n@def HA = ' + ', '.join(HN) + '\n')
def su(k): v = IT[k][0]; return f'Nat.add({v}0, {v}1)'
def inb(k, x=None, v=None, u=None, to='rest'):
    n, q, c, _ = IT[k]; return f'Be.In_b({x or NM[k]}, rs, N, {q}, {c}, E{c[1]}, W, lag, {v or su(k)}, {u or f"Tu.tally({to}, Tu.Of{{{k}n}})"})'
def way(k, x=None, u=None, to='rest'): return f'Way({x or NM[k]}, ro, {RR[k]}, {u or f"Tu.tally({to}, Tu.Of{{{k}n}})"})'
part = lambda k, **a: inb(k, **a) if k > 7 else way(k, **a)
PR = {k: (f'i{k}' if k > 7 else f'w{k}') for k in NM}
def opn(ind='  ', src='inv'):
    r = ''; x = src
    for n, k in enumerate(NM): r += f'{ind}({PR[k]}, r{n}) = {x}\n'; x = f'r{n}'
    return r + f'{ind}(cp, r5) = r4\n{ind}(or, sm) = r5\n'
def tup(k=0, new='', or_='or', sm='sm', cp='cp', f=lambda k, x: x): return '(' + ', ('.join([new if i == k else f(i, PR[i]) for i in PR] + [cp, f'{or_}, {sm}']) + ')' * 7
SUM = lambda sold='sold', a='Lo.held(O)', b='Lo.held(Q)': f'{{Nat.add({sold}, Nat.add({a}, {b})) == sum : Nat}}'
o.append(f'''def tail2(+ds: +List<Nat>) -> +List<Nat>:
  List.append(&2, Nat, ds, [1n, 0n])

def Way(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{{+b, +low, +n}}:
      M.Both(Ta.K(ro, b, low, Nat.add(R, u)), In.Dry(b, low, n))

def Three(+s: Nat, +c: Nat, +y: Nat) -> Data:
  M.Both(T.Le(s, 30n), M.Both(T.Le(c, 30n), T.Le(y, 30n)))

type St is Data:
  St{{s0: Nat, c0: Nat, y0: Nat, s1: Nat, c1: Nat, y1: Nat, O: On.Bt, Q: On.Bt, S: On.Bt, C: On.Bt, Y: On.Bt, z0: Nat, z1: Nat, z3: Nat, ds: +List<Nat>, todo: +List<Nat>, sold: Nat}}

def work_st(x: St, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat) -> G.Work:
  match x:
    case St{{{AS}, {ALLB}, {ZS}, +ds, todo, sold}}:
      {wk(to="todo")}

def Inv(x: St, @C) -> Data:
  match x:
    case St{{+s0, +c0, +y0, +s1, +c1, +y1, +O, +Q, +S, +C, +Y, z0, z1, z3, +ds, +todo, +sold}}:
      ''' + ''.join(f'M.Both({part(k, to="todo")}, ' for k in NM) + f'''M.Both(M.Both(Three(s0, c0, y0), Three(s1, c1, y1)), M.Both(Or.Ord(ds, todo, {naps()}), {SUM()})))))))

def size_of(x: St) -> Nat:
  match x:
    case St{{{AS}, {ALLB}, {ZS}, ds, todo, sold}}:
      Tu.tally(todo, Tu.Each{{}})

# After the visit of block i there is a state in short form again.
@def KK = k0, p0, t0, k1, p1, t1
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
    if k < 8: return f'way_swap({k}n, rest, {NM[k]}, ro, {RR[k]}, {x})'
    n, q, c, _ = IT[k]; return f'in_swap({k}n, rest, {NM[k]}, rs, N, {q}, {c}, E{c[1]}, W, lag, {su(k)}, {x})'
o.append('# ---- The gates, the sorter, the node, the sinks and the supply\'s belts ----\n')
for i in (2, 3, 4, 5, 14, 15):
    o.append(f'''def vis_{i}(@C, @ST, inv: Inv({st(to=f"Con{{{i}n, rest}}")}, @CA)) -> Vis({i}n, @CA, @STA):
{opn()}  ({st(ds=f"{i}n <> ds")}, (Sd.still_{i}({SQ}, {ALLB}), ({tup(or_=f"Or.ord_go({i}n, ds, rest, {naps()}, or)")}, {{==}})))
''')
for i, z in ((11, 'z0'), (12, 'z1'), (13, 'z3')):
    zs = ', '.join(f'Se.tire({q})' if q == z else q for q in ('z0', 'z1', 'z3'))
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
o.append('# ---- The belts ----\n'); o.append(src[a:b].replace('On.slow()', 'On.quick()').replace('35n', '15n'))
o.append('''# A crucible that takes an item.
def up_s(+s: Nat, +c: Nat, +y: Nat, +l: {Nat.is_lt(s, 30n) == True{} : Bool}, h: Three(s, c, y)) -> Three(1n+s, c, y):
  (x, r) = h
  (Lo.lt_le(s, 30n, l), r)

def up_c(+s: Nat, +c: Nat, +y: Nat, +l: {Nat.is_lt(c, 30n) == True{} : Bool}, h: Three(s, c, y)) -> Three(s, 1n+c, y):
  (x, r) = h
  (z, q) = r
  (x, (Lo.lt_le(c, 30n, l), q))

def up_y(+s: Nat, +c: Nat, +y: Nat, +l: {Nat.is_lt(y, 30n) == True{} : Bool}, h: Three(s, c, y)) -> Three(s, c, 1n+y):
  (x, r) = h
  (z, q) = r
  (x, (z, Lo.lt_le(y, 30n, l)))

def in_a(+s: Nat, +c: Nat, +y: Nat, +s2: Nat, +c2: Nat, +y2: Nat, +n: Nat, +m: Nat, +l: Nat, h: M.Both(Three(s, c, y), Three(n, m, l)), g: Three(s2, c2, y2)) -> M.Both(Three(s2, c2, y2), Three(n, m, l)):
  (x, r) = h
  (g, r)

def in_z(+s: Nat, +c: Nat, +y: Nat, +s2: Nat, +c2: Nat, +y2: Nat, +n: Nat, +m: Nat, +l: Nat, h: M.Both(Three(n, m, l), Three(s, c, y)), g: Three(s2, c2, y2)) -> M.Both(Three(n, m, l), Three(s2, c2, y2)):
  (x, r) = h
  (x, g)

def one_of(+A1: Data, +B1: Data, h: M.Both(A1, B1)) -> A1:
  M.fst(A1, B1, h)

# B takes one: one more in both together.
def slid_b(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +b: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, W, lag, 1n+Nat.add(a, b), u)) -> In.In_s(v, rs, N, q, C, E, W, lag, Nat.add(a, 1n+b), u):
  %Equal.sym(Nat, Nat.add(a, 1n+b), 1n+Nat.add(a, b), A.add_succ(a, b)) : In.In_s(v, rs, N, q, C, E, W, lag, _, u)
  i

def held_left(v: Li.Slid) -> {Lo.held(Se.bt(v)) == In.left(v) : Nat}:
  match v:
    case Li.Slid{b, low, g}:
      {==}

def full(+a: Nat, +b: Nat, +h: M.No(Nat.is_lt(a, 30n)), +g: M.No(Nat.is_lt(b, 30n))) -> T.Le(60n, Nat.add(a, b)):
  A.add_le_add(30n, a, 30n, b, Lo.not_lt(a, 30n, h), Lo.not_lt(b, 30n, g))

def left_is(+v: Li.Slid, +c: Nat, +e: {c == In.left(v) : Nat}) -> {c == Lo.held(Se.bt(v)) : Nat}:
  Equal.trans(Nat, c, In.left(v), Lo.held(Se.bt(v)), e, Equal.sym(Nat, Lo.held(Se.bt(v)), In.left(v), held_left(v)))

def stay_6(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +e: {c == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(c, o)) == sum : Nat}) -> {Nat.add(sold, Nat.add(Lo.held(Se.bt(v)), o)) == sum : Nat}:
  %left_is(v, c, e) : {Nat.add(sold, Nat.add(_, o)) == sum : Nat}
  s

def stay_7(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +e: {c == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(o, c)) == sum : Nat}) -> {Nat.add(sold, Nat.add(o, Lo.held(Se.bt(v)))) == sum : Nat}:
  %left_is(v, c, e) : {Nat.add(sold, Nat.add(o, _)) == sum : Nat}
  s

def pass_6(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +f: {c == 1n+A.pred(c) : Nat}, +e: {A.pred(c) == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(c, o)) == sum : Nat}) -> {Nat.add(1n+sold, Nat.add(Lo.held(Se.bt(v)), o)) == sum : Nat}:
  %left_is(v, A.pred(c), e) : {1n+Nat.add(sold, Nat.add(_, o)) == sum : Nat}
  +g = {(%f : {Nat.add(sold, Nat.add(_, o)) == sum : Nat}; s) : {Nat.add(sold, 1n+Nat.add(A.pred(c), o)) == sum : Nat}}
  Equal.trans(Nat, 1n+Nat.add(sold, Nat.add(A.pred(c), o)), Nat.add(sold, 1n+Nat.add(A.pred(c), o)), sum, Equal.sym(Nat, Nat.add(sold, 1n+Nat.add(A.pred(c), o)), 1n+Nat.add(sold, Nat.add(A.pred(c), o)), A.add_succ(sold, Nat.add(A.pred(c), o))), g)

def pass_7(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +f: {c == 1n+A.pred(c) : Nat}, +e: {A.pred(c) == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(o, c)) == sum : Nat}) -> {Nat.add(1n+sold, Nat.add(o, Lo.held(Se.bt(v)))) == sum : Nat}:
  %left_is(v, A.pred(c), e) : {1n+Nat.add(sold, Nat.add(o, _)) == sum : Nat}
  +g = {(%f : {Nat.add(sold, Nat.add(o, _)) == sum : Nat}; s) : {Nat.add(sold, Nat.add(o, 1n+A.pred(c))) == sum : Nat}}
  +h = {(%A.add_succ(o, A.pred(c)) : {Nat.add(sold, _) == sum : Nat}; g) : {Nat.add(sold, 1n+Nat.add(o, A.pred(c))) == sum : Nat}}
  Equal.trans(Nat, 1n+Nat.add(sold, Nat.add(o, A.pred(c))), Nat.add(sold, 1n+Nat.add(o, A.pred(c))), sum, Equal.sym(Nat, Nat.add(sold, 1n+Nat.add(o, A.pred(c))), 1n+Nat.add(sold, Nat.add(o, A.pred(c))), A.add_succ(sold, Nat.add(o, A.pred(c)))), h)
''')
for k in NM:
    E0 = 'On.Bt{Li.P0{}, low, n}'; E1 = 'On.Bt{Li.P0{}, M.one(), 1n+n}'; U = f'Tu.tally(rest, Tu.Of{{{k}n}})'; BX = 'On.Bt{b, low, n}'
    od2 = '@SI, ' + od(k) + ', +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat'; oa2 = f'{AS}, {oa(k)}, {ZS}, ds, rest, sold'
    VB = lambda x, a=AS: f'Vis({k}n, @CA, {a}, {bs(k, x)}, {ZS}, ds, rest, sold)'
    if k > 7:
        n_, q, cc, j = IT[k]; AK = f'rs, N, {q}, {cc}, E{cc[1]}, W, lag, {su(k)}'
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
    if k > 7:
        A2 = AS.replace(f'{n_}0', 'a2').replace(f'{n_}1', 'b2'); S2 = 'sold'; ad = '+a2: Nat, +b2: Nat, '
        new_t = f'In.In_s(v, rs, N, {q}, {cc}, E{cc[1]}, W, lag, Nat.add(a2, b2), {U})'; new_v = f'slid_in(v, rs, N, {q}, {cc}, E{cc[1]}, W, lag, Nat.add(a2, b2), {U}, new)'
        smt = SUM(); mine_t = f'In.In({AK}, 1n+{U}, b, low, n)'
    else:
        A2 = AS; S2 = 'sold2'; ad = '+sold2: Nat, '; new_t = f'Way(Se.bt(v), ro, {RR[k]}, {U})'; new_v = 'new'
        H7 = lambda x: ((x, 'Lo.held(Q)') if k == 6 else ('Lo.held(O)', x))
        smt = SUM('sold2', *H7('Lo.held(Se.bt(v))')); mine_t = f'Way({BX}, ro, {RR[k]}, 1n+{U})'
    x6 = A2.split(', '); CP = f'M.Both(Three({", ".join(x6[:3])}), Three({", ".join(x6[3:])}))'; CP0 = 'M.Both(Three(s0, c0, y0), Three(s1, c1, y1))'
    oth = ', '.join(f'{PR[i]}: ' + part(i) for i in NM if i != k); otha = ', '.join(PR[i] for i in NM if i != k)
    o.append(f'''def put_{k}(+v: Li.Slid, {ad}@C, {od2}, +b: Li.Pos, +low: U32, +n: Nat, +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}},
  +e: {{Sd.visit(tm, late, na, nb, t, {k}n, {wk(b=bs(k, BX))}) == {wk(a=A2, b=bs(k, "Se.bt(v)"), ds=f"{k}n <> tail2(ds)", sold=S2)} : G.Work}}, new: {new_t}, {oth}, cp: {CP}, or: {ordr(k, "n")}, sm: {smt}) -> {VB(BX)}:
  ({st(a=A2, b=bs(k, "Se.bt(v)"), ds=f"{k}n <> ds", sold=S2)}, (e, ({tup(k, new_v, or_=f"Or.ord_same({k}n <> ds, rest, {naps(k, 'n')}, {naps(k, 'Lo.nap(Se.bt(v))')}, {offv}, Or.ord_go({k}n, ds, rest, {naps(k, 'n')}, or))")}, {{==}})))
''')
    ARG = f'@CA, {oa2}, b, low, n, w'; SV = f'{SQ}, {oa(k)}, b, low, n, so'
    if k > 7:
        F = f'rs, On.quick(), most, okI, N, {q}, {cc}, E{cc[1]}, W, lag, {su(k)}, {U}, b, low, n'
        f1 = 1 if k == 9 else 0; X, Z = f'{n_}{f1}', f'{n_}{1-f1}'
        STAY = f'Li.stay(b, On.quick()), {n_}0, {n_}1, {ARG}'; PS = 'Li.pass(b, On.quick())'
        TWO = f'two_in(rs, most, okI, N, {q}, {cc}, E{cc[1]}, W, lag, {su(k)}, 1n+{U}, b, low, n, mine)'
        INP = f'In.in_pass({F}, ee{n_}, mine, so, g1)'
        def take(who, g):   # who: 0 A, 1 B
            t3 = ', '.join(f'{v}{who}' for v in 'scy'); u3 = ', '.join(f'1n+{v}{who}' if v == n_ else f'{v}{who}' for v in 'scy'); o3 = ', '.join(f'{v}{1-who}' for v in 'scy')
            pick = f'M.{"snd" if who else "fst"}(Three(s0, c0, y0), Three(s1, c1, y1), cp)'
            c = f'{"in_z" if who else "in_a"}({t3}, {u3}, {o3}, cp, up_{n_}({t3}, {g}, {pick}))'
            v = INP if not who else f'slid_b({PS}, rs, N, {q}, {cc}, E{cc[1]}, W, lag, {n_}0, {n_}1, {U}, {INP})'
            return (f'{PS}, 1n+{n_}0, {n_}1' if not who else f'{PS}, {n_}0, 1n+{n_}1'), v, c
        a1, v1, c1_ = take(f1, 'g2'); a2, v2, c2_ = take(1 - f1, 'g3')
        o.append(f'''def wet_{k}(e1: Bool, e2: Bool, e3: Bool, @C, @H, {od2}, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +mine: {mine_t}, {oth}, +cp: {CP0}, or: {ordr(k, "n")}, sm: {SUM()},
  +g1: {{Li.at_end(b, On.quick()) == e1 : Bool}}, +g2: {{Nat.is_lt({X}, 30n) == e2 : Bool}}, +g3: {{Nat.is_lt({Z}, 30n) == e3 : Bool}}) -> {VB(BX)}:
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
        dle = f'in_dry({AK}, 1n+{U}, low, n, mine)'; w2 = f', Nat.is_lt({X}, 30n), Nat.is_lt({Z}, 30n)'; ex = ', {==}, {==}'
    else:
        oq = 'Lo.held(Q)' if k == 6 else 'Lo.held(O)'; R = RR[k]
        o.append(f'''def wet_{k}(e1: Bool, @C, @H, {od2}, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +mine: {mine_t}, {oth}, cp: {CP0}, or: {ordr(k, "n")}, +sm: {SUM("sold", *H7("Li.count(b)"))},
  +g1: {{Li.at_end(b, On.quick()) == e1 : Bool}}) -> {VB(BX)}:
  match e1:
    case False{{}}:
      put_{k}(Li.stay(b, On.quick()), sold, {ARG}, Sd.stays_{k}({SV}, g1), way_on(ro, okO, {R}, {U}, b, low, n, mine, g1), {otha}, cp, or, stay_{k}(Li.stay(b, On.quick()), Li.count(b), {oq}, sold, sum, In.stay_left(b, On.quick()), sm))
    case True{{}}:
      put_{k}(Li.pass(b, On.quick()), 1n+sold, {ARG}, Sd.goes_{k}({SV}, g1, way_two(ro, okO, {R}, 1n+{U}, b, low, n, mine)), way_pass(ro, okO, {R}, {U}, b, low, n, mine, g1), {otha}, cp, or, pass_{k}(Li.pass(b, On.quick()), Li.count(b), {oq}, sold, sum, In.full_count(b, so), In.pass_left(b, On.quick()), sm))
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
{opn("      ")}      wet_{k}(Li.at_end({q_}, On.quick()){w2}, @CA, @HA, {oa2}, {q_}, low, n, {{==}}, w, {PR[k]}, {otha}, cp, or, sm, {{==}}{ex})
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
OS = ''.join(f'  (h{i}, u{i}) = {"or" if not i else f"u{i-1}"}\n' for i in range(8))
o.append(f'''# ---- Whichever block is next ----

def not_0(@C, @ST, inv: {I0("0n")}) -> Empty:
{opn()}{OS}  Po.in_range.at(Tu.tally(ds, Tu.Of{{0n}}), Tu.tally(rest, Tu.Of{{0n}}), h5)

def not_1(@C, @ST, inv: {I0("1n")}) -> Empty:
{opn()}{OS}  Po.in_range.at(Tu.tally(ds, Tu.Of{{1n}}), Tu.tally(rest, Tu.Of{{1n}}), h6)

def not_16(+j: Nat, @C, @ST, inv: {I0("16n+j")}) -> Empty:
{opn()}{OS}  Po.in_range(16n+j, 16n, ds, rest, h7, A.zero_le(j))

def visits(i: Nat, @C, @H, @ST, +inv: {I0("i")}) -> Vis(i, @CA, @STA):
  match i:
    case 0n:
      Empty.absurd(Vis(0n, @CA, @STA), not_0(@CA, @STA, inv))
    case 1n:
      Empty.absurd(Vis(1n, @CA, @STA), not_1(@CA, @STA, inv))''')
for i in range(2, 16):
    call = f'vis_{i}({NM[i]}, @CA, @HA, {AS}, {oa(i)}, {ZS}, ds, rest, sold, inv)' if i in NM else f'vis_{i}(@CA, @STA, inv)'
    o[-1] += f'\n    case {i}n:\n      {call}'
VI = f'Sd.visit(tm, late, na, nb, t, i, {wk()})'
o[-1] += f'''
    case 16n++j:
      Empty.absurd(Vis(16n+j, @CA, @STA), not_16(j, @CA, @STA, inv))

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
PS = '+s0, +c0, +y0, +s1, +c1, +y1, +O, +Q, +S, +C, +Y, +z0, +z1, +z3, +ds'
for fp in ('0n', '1n++f'):
    o[-1] += f'''
    case {fp} St{{{PS}, Nil{{}}, +sold}}:
      ({st(to="Nil{}")}, ({{==}}, (inv, {{==}})))
    case {fp} St{{{PS}, Con{{+i, +rest}}, +sold}}:
      ''' + (f'Empty.absurd(End(0n, @CA, {st(to="Con{i, rest}")}), A.false_true(l))' if fp == '0n' else 'loop.next(f, @CA, @HA, i, @STA, visits(i, @CA, @HA, @STA, inv), l, v => m => j => loop(f, @CA, @HA, v, m, j))')
open(f'{H}/src/MultiDuoLoop.bend', 'w').write('\n'.join(o).replace('def one_of(+A1: Data, +B1: Data, h: M.Both(A1, B1)) -> A1:\n  M.fst(A1, B1, h)\n\n', '') + '\n')
# the belt that waits because both crucibles are full
s = open(f'{H}/src/MultiCruBelt.bend').read(); i = s.index('# The front item is refused')
head = s[:s.index('# An inlet belt')]
open(f'{H}/src/MultiDuoBelt.bend', 'w').write(head + '''# An inlet belt of the 6x4 with two crucibles that waits, because both are full at 30.
# As in MultiCruBelt.bend. Written by explore/multi/gen_duo_loop.py and fill.py.

''' + s[i:].replace('the crucible holds 30', 'the crucibles hold 60').replace('30n', '60n').replace('35n', '65n').replace('35 *', '65 *').replace('30 *', '60 *'))
