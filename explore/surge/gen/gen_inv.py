# Writes src_bend/SurgeInv.bend: the invariant of the update loop, and small facts about it.
from loopdefs import *
o_ = mk(''); inv, RES, ORD, NAPS, AW, SO = o_.inv, o_.RES, o_.ORD, o_.NAPS, o_.AW, o_.SO
s = imports('A', 'B', 'G', 'M', 'Be', 'In', 'Li', 'On', 'Oc', 'Or', 'Se', 'Su', 'Ta', 'Tu', 'T') + f'''
# The invariant of the update loop of the 5x3 of SurgeOne.bend, whatever the
# neighbour order (codes) and the timing (tm).
# Written by explore/surge/gen/gen_inv.py and fill.py.
#
# N: the work asked in a tick. D: a step of work. q1 to q4: what an item of each
# kind is worth. lag: the work asked and not done. lagS: the same for what is sold.
# top: the most the smelter may be behind. r: steps left of the craft.
# u0 to u5: visits still to come of the smelter and the five belts.

def nap(x: On.Bt) -> Nat:
  match x:
    case On.Bt{{b, low, n}}:
      n

def held(x: On.Bt) -> Nat:
  match x:
    case On.Bt{{b, low, n}}:
      Li.count(b)

def naps({', '.join(f'{b}: On.Bt' for b in BS + ['O'])}, {', '.join(f'{x}: Nat' for x in XS)}) -> Nat:
  {nest([f'Oc.slept(nap({b}))' for b in BS + ['O']] + [f'Oc.slept({x})' for x in XS], 'Nat.add')}

def In_b(x: On.Bt, +rs: {PG}, +N: Nat, +q: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{{b, low, n}}:
      In.In(rs, N, q, 0n, E, R, lag, a, u, b, low, n)

# The outlet belt is empty when the craft ends.
def Out(x: On.Bt, +rs: {PG}, +r: Nat, +u0: Nat, +u5: Nat) -> Data:
  match x:
    case On.Bt{{Li.P0{{}}, low, n}}:
      M.Both({{low == M.one() : U32}}, T.Le(n, 60n))
    case On.Bt{{b, low, n}}:
      M.Both({{n == 0n : Nat}}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u5)))>)

def wind(+tm: M.Timing, +p: U32) -> U32:
  M.lower(M.pick(U32.is_lt(p, Be.full(tm)), p, (p - Be.full(tm) : U32)), Be.whole())

# wk: the smelter has worked in this tick.
def Did(u0: Nat, wk: Nat, +p: U32, +p0: U32, +tm: M.Timing) -> Data:
  match u0:
    case 1n+k:
      M.Both({{wk == 0n : Nat}}, {{p == p0 : U32}})
    case 0n:
      match wk:
        case 0n:
          Unit
        case 1n+k:
          M.Both({{k == 0n : Nat}}, {{p == wind(tm, Be.after(tm, p0)) : U32}})

def Sell(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat) -> Data:
  match tm:
    case M.Nominal{{}}:
      T.Le(Nat.add(lagS, Nat.mul(r, D)), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(74n, D))))
    case M.Float{{}}:
      Unit

# There may be no power yet.
def Cold(on: Bool, +lag: Nat, +top: Nat) -> Data:
  match on:
    case True{{}}:
      Unit
    case False{{}}:
      T.Le(lag, top)

def power(+late: Bool, +t: B.Tick) -> Bool:
  Bool.not(late) || B.warm_of(t)

def Inv({CTX}, +f: Nat, {SD}) -> Data:
  {nest([ORD()] + [o_.INb(i) for i in I] + ['Be.Left(tm, r, p)', 'Out(O, rsO, r, u0, u5)', 'T.Le(lag, Nat.add(top, Nat.mul(u0, N)))', 'Cold(power(late, t), lag, top)', 'Sell(tm, lagS, r, D, lag, held(O), V)', 'T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))', 'T.Le(lag0, Nat.add(lag, Nat.mul(wk, D)))', 'Did(u0, wk, p, p0, tm)'])}

type St is Data:
  St{{{', '.join(f'{n}: {t}' for n, t in ST)}}}

def work_st(x: St) -> G.Work:
  match x:
    case St{{{SA}}}:
      {work()}

def Inv_st({CTX}, +f: Nat, x: St) -> Data:
  match x:
    case St{{{', '.join('+'+n for n, _ in ST)}}}:
      {inv('f')}

# After a visit there is a state in short form again.
def Res({CTX}, +f: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, St, x => M.Both({{w == work_st(x) : G.Work}}, Inv_st({CTXA}, f, x))>

# ---- Small facts ----

def slept_most(n: Bool) -> T.Le(M.ones(n), 1n):
  match n:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def ones_of(+c: Bool, +b: Bool, +h: {{c == b : Bool}}, +n: Nat, +g: T.Le(M.ones(b), n)) -> T.Le(M.ones(c), n):
  %Equal.sym(Bool, c, b, h) : T.Le(M.ones(_), n)
  g

'''
u6 = [f'u{j}' for j in range(6)]; v5 = [f'v{j}' for j in J5]
ordg = lambda s_, o_, f='f': f"Or.Ord({f}, done, todo, {', '.join(u6 + v5)}, {s_}, {o_})"
def op(p6='(hp, r6)', last='(hr, hf)'):
    t, pv = '', 'h'
    for j in range(6): t += f'  (h{j}, r{j}) = {pv}\n'; pv = f'r{j}'
    return t + f'  {p6} = {pv}\n  {last} = r6\n'
OD = f'+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {nat(u6 + v5)}, +s: Nat, +o: Nat'
s += f'''def ord_less({OD}, +s2: Nat, +o2: Nat, h: {ordg('s', 'o')}, +g: T.Le(s2, s), +k: T.Le(o2, o)) -> {ordg('s2', 'o2')}:
{op()}  {nest([f'h{j}' for j in range(6)] + ['hp', '(@lin{{ d + (e + s2) <= 11 ||| d + (e + s) <= 11 :: hr ||| s2 <= s :: g ||| d := Tu.tally(done, Tu.Each{}) ||| e := Tu.tally(todo, Tu.Each{}) }}, @lin{{ e + (e + 0) + o2 <= f ||| e + (e + 0) + o <= f :: hf ||| o2 <= o :: k ||| e := Tu.tally(todo, Tu.Each{}) }})'], '')}

# ---- What the order says ----

'''
for j in range(6):
    t, pv = '', 'h'
    for k in range(j + 1): t += f'  (h{k}, r{k}) = {pv}\n'; pv = f'r{k}'
    s += f"def seat_{j}({OD}, h: {ordg('s', 'o')}) -> Oc.Seat(Tu.Of{{{j}n}}, done, todo, {'v%d' % j if j else '1n'}, u{j}):\n{t}  h{j}\n\n"
s += f'''def ord_past({OD}, h: {ordg('s', 'o')}) -> Oc.Cnt(Tu.Past{{12n}}, done, todo, 0n):
{op().replace('  (hr, hf) = r6'+chr(10), '')}  (g1, g2) = hp
  g1

def ord_fuel({OD}, h: {ordg('s', 'o')}) -> Oc.Fuel(todo, o, f):
{op()}  hf

'''
o2 = open(f'{HERE}/PyraLoop.src').read()
def cut(a, b): return o2[o2.index(a):o2.index(b)]
s += cut('def seat_most(', 'def slid_b(').replace(' Or.', ' Oc.').replace('(Or.', '(Oc.').replace('{Or.', '{Oc.').replace('+Or.', '+Oc.')
s += f'''def slid_b(v: Li.Slid, +rs: {PG}, +N: Nat, +q: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In.In_s(v, rs, N, q, 0n, E, R, lag, a, u)) -> In_b(Se.bt(v), rs, N, q, E, R, lag, a, u):
  match v:
    case Li.Slid{{b, low, g}}:
      i

''' + cut('def slid_nap(', 'def coal_all(')
s += cut('def or_right(', 'def behind(')
s += '# ---- Parts of the invariant ----\n\n'
OA = lambda: f"f, done, todo, {uargs()}, {AW()}, {NAPS()}, {SO()}, vo"
def part(n, t, e): return f"def {n}({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> {t}:\n{split()}  {e}\n\n"
s += part('behind', 'T.Le(lag, Nat.add(top, N))', f'late_most(u0, N, lag, top, vw, seat_most(Tu.Of{{0n}}, done, todo, 1n, u0, 1n, seat_0({OA()}), {{==}}))')
s += part('seat_of_0', 'Oc.Seat(Tu.Of{0n}, done, todo, Oc.awake(0n), u0)', f'seat_0({OA()})')
for j in J5: s += part(f'seat_of_{j}', f'Oc.Seat(Tu.Of{{{j}n}}, done, todo, Oc.awake(nap({name(j)})), u{j})', f'seat_{j}({OA()})')
for i in I: s += part(f'in_of_{i}', o_.INb(i), f'i{i}')
s += part('out_of', 'Out(O, rsO, r, u0, u5)', 'vu') + part('left_of', 'Be.Left(tm, r, p)', 'vk') + part('sell_of', 'Sell(tm, lagS, r, D, lag, held(O), V)', 've') + part('acc_of', 'T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))', 'vm')
s += part('cold_of', 'Cold(power(late, t), lag, top)', 'vh') + part('did_of', 'Did(u0, wk, p, p0, tm)', 'vd')
s += part('past_of', 'Oc.Cnt(Tu.Past{12n}, done, todo, 0n)', f'ord_past({OA()})') + part('fuel_of', f'Oc.Fuel(todo, {SO()}, f)', f'ord_fuel({OA()})')
s += part('five_most', 'T.Le(u5, 1n)', f'seat_most(Tu.Of{{5n}}, done, todo, Oc.awake(nap(O)), u5, 1n, seat_5({OA()}), slept_most(Bool.not(Nat.is_eq(nap(O), 60n))))')
write('SurgeInv', s)
