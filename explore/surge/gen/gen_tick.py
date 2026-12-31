# Writes src_bend/SurgeTick.bend, SurgeWhole.bend and SurgeNext.bend: from the state between two ticks to the next one.
from loopdefs import *
import re
o_ = mk('Iv.'); INb = o_.INb
NOTE = '# Written by explore/surge/gen/gen_tick.py and fill.py.\n'
IM = ('S', 'A', 'B', 'Game', 'G', 'L', 'M', 'Be', 'Cr', 'Fe', 'Fi', 'In', 'Li', 'Lo', 'Iv', 'On', 'Oc', 'Or', 'Se', 'Sf', 'Su', 'Ta', 'Tu', 'R', 'T')
def feed(i): return f'G.Feed{{Some{{{i}n}}, Game.{ROT[i]}{{}}, {BACK[i]}n, {i - 1}n, R.Rate{{M.ones(c{i}), 0n}}}}'
CB = ', '.join(f'+c{i}: Bool' for i in I); CBA = ', '.join(L('c'))
MENV = f'{ENV}, {MX}'; MENVA = f'{ENVA}, {MXA}'
U = [f'u{j}' for j in range(6)]; VV = [f'v{j}' for j in J5]
s = imports(*IM) + f'''
# The start of a tick of the 5x3 of SurgeOne.bend: each feed's rounds, and the
# update order after a feed woke its belt.
{NOTE}
def feeds({CB}) -> +List<G.Feed>:
  [{', '.join(feed(i) for i in I)}]

'''
for i in I:
    X = f'B{i}'; oth = [k for k in BS + ['O'] if k != X]
    W = lambda b, todo: f"On.work({mx()}, {', '.join(b if k == X else k for k in BS + ['O'])}, {', '.join(XS)}, Nil{{}}, {todo}, 0n)"
    w0 = W('On.Bt{b, low, n}', 'todo')
    go = f'G.fill.go(6n, {PP}, t, Some{{{i}n}}, Game.{ROT[i]}{{}}, {BACK[i]}n, 1n, {i - 1}n, G.Fill{{Nat.add(M.ones(came), level), 0n, {w0}}})'
    res = lambda r, lv: f'G.Fill{{{lv}, Fe.count_of({r}), {W(f"Fe.belt_of({r})", f"M.wake(Fe.woke(Fe.went({r}), n), {i}n, todo)")}}}'
    OD = ', '.join(f'+{k}: On.Bt' for k in oth) + ', ' + nat(XS) + ', +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool'
    ox = f"{', '.join(oth)}, {', '.join(XS)}"; OA = f'{ox}, todo, b, low, n, level, came'
    end = f'{MENVA}, {ox}, Nil{{}}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n'
    s += f'''def Filled_{i}({MENV}, {OD}, +rs: {PG}, +step: Nat, +w: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({{G.fill({feed(i).replace(f'c{i})', 'came)')}, {PP}, t, level, {w0}) == {res('r', 'Nat.min(Fe.level_of(r), 5n)')} : G.Fill}}, Fe.Went(rs, step, w, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_{i}({MENV}, {OD}, +rs: {PG}, +step: Nat, +w: Nat, e: Fe.End_{i}(6n, {end}, rs, step, w)) -> Filled_{i}({MENVA}, {OA}, rs, step, w):
  (+r, eh) = e
  (+q, h) = eh
  (r, ((%Equal.sym(G.Fill, {go}, {res('r', 'Fe.level_of(r)')}, q) : {{G.capped(1n, _) == {res('r', 'Nat.min(Fe.level_of(r), 5n)')} : G.Fill}}; {{==}}), h))

def filled_{i}({MENV}, {OD}, +rs: {PG}, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +w: Nat, +k: Ta.K(rs, b, low, w)) -> Filled_{i}({MENVA}, {OA}, rs, step, w):
  capped_{i}({MENVA}, {OA}, rs, step, w, Fe.rounds_{i}.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), {end}, rs, speed, most, okT, step, sf, w, k, {{==}}, {{==}}))

'''
pf = open(f'{HERE}/pyra_tick.src').read()
h = pf[pf.index("'''def fuel_room(") + 3:pf.index("def ord_woke_5(''', 1)")].replace('Or.', 'Oc.').replace('44', '48').replace('9n', '11n').replace('<= 9', '<= 11').replace('+rs: +List<Ta.Page>, +most: Nat, +level', '+rs: +List<Ta.Page>, +step: Nat, +w: Nat, +level').replace('Fe.Went(rs, most, level', 'Fe.Went(rs, step, w, level')
s += h
TPL = lambda us, vs, s_, o_, todo, f='48n', done='Nil{}': f"Or.Ord({f}, {done}, {todo}, {', '.join(us)}, {', '.join(vs)}, {s_}, {o_})"
def opn(hf='hf'):
    t, pv = '', 'h'
    for j in range(6): t += f'  (h{j}, r{j}) = {pv}\n'; pv = f'r{j}'
    return t + f'  (hp, r6) = {pv}\n  (+hr, {hf}) = r6\n'
for i in I:
    ad = lambda l: [f'Nat.add({v}, M.ones(woke))' if v[1:] == str(i) else v for v in l]
    seats = [(f'Oc.one_more(woke, {i}n, Nil{{}}, todo, v{i}, u{i}, {{==}}, h{i})' if j == i else f"Oc.none_more(Tu.Of{{{j}n}}, woke, {i}n, Nil{{}}, todo, {'v%d' % j if j else '1n'}, u{j}, {{==}}, h{j})") for j in range(6)]
    s += f'''def ord_woke_{i}(+woke: Bool, +todo: +List<Nat>, {nat(U + VV)}, +s: Nat, +o: Nat, +s2: Nat, h: {TPL(U, VV, 's', 'o', 'todo')}, +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    {TPL(ad(U), ad(VV), 's2', 'o', f'M.wake(woke, {i}n, todo)')}:
{opn()}  +room = {{Oc.room_wake(woke, {i}n, Nil{{}}, todo, s, s2, 11n, hr, gs) : Oc.Room(Nil{{}}, M.wake(woke, {i}n, todo), s2, 11n)}}
  {nest(seats + [f'Oc.none_more(Tu.Past{{12n}}, woke, {i}n, Nil{{}}, todo, 0n, 0n, {{==}}, hp)', f'(room, fuel_room(M.wake(woke, {i}n, todo), s2, o, room, go))'], '')}

'''
write('SurgeTick', s)
# ---- SurgeWhole ----
NUMQ = [z for z in NUML if z[0] not in L('E') + ['p0', 'sum0', 'lag0']]; NUM = dec(NUMQ); NUMA = arg(NUMQ)
QL = [z for z in ST if z[0] in AS + ['p', 'tn'] + BS + ['O'] + XS] + [('order', '+List<Nat>')] + [(n, 'Nat') for n in ['r', 'lag', 'lagS'] + L('l')]
QD, QA = dec(QL), arg(QL)
def qa(**k): return arg(QL, **k)
EW, EWA, GD, GA = nat(L('ew')), ', '.join(L('ew')), nat(L('g')), ', '.join(L('g'))
AW5 = lambda **k: o_.AW(**k)
def ORD(todo, **k): return f'Or.Ord(48n, Nil{{}}, {todo}, 1n, {o_.AW(**k)}, {o_.AW(**k)}, {o_.NAPS(**k)}, {o_.SO(**k)})'
CRD = lambda i: f'Cr.credit(l{i}, g{i}, q{i}, ew{i})'
LEQ = lambda e, i: f'T.Le({e}, Nat.mul(5n, q{i}))'
s = imports(*IM, 'Tk').replace('import ./AnySupply', 'import ./AnySupply', 1) + f'''
# From the state of the 5x3 between two ticks to the state after the next one, and
# what the tick made.
{NOTE}
type Id is Data:
  Id{{{', '.join(f'{n}: {t}' for n, t in QL)}}}

def state_of(w: Id, +clock: Nat, +warm: Bool) -> G.State:
  match w:
    case Id{{{QA}}}:
      G.State{{{cells()}, order, [{', '.join(L('l'))}], clock, warm, False{{}}}}

# What holds between two ticks. g1 to g4: what each inlet is owed in parts, ew: a part's worth.
def Quiet(+tm: M.Timing, {NUM}, {EW}, {GD}, {QD}) -> Data:
  {nest([ORD('order')] + [f'Iv.In_b(B{i}, rs, N, q{i}, {CRD(i)}, Nat.mul(r, D), lag, a{i}, 0n)' for i in I] + ['Be.Left(tm, r, p)', 'Iv.Out(O, rsO, r, 0n, 0n)', 'T.Le(lag, top)', 'Iv.Sell(tm, lagS, r, D, lag, Iv.held(O), V)'] + [LEQ(CRD(i), i) for i in I])}

def Quiet_id(+tm: M.Timing, {NUM}, {EW}, {GD}, w: Id) -> Data:
  match w:
    case Id{{{', '.join('+' + n for n, _ in QL)}}}:
      Quiet(tm, {NUMA}, {EWA}, {GA}, {QA})

def lag_of(w: Id) -> Nat:
  match w:
    case Id{{{QA}}}:
      lag

def lagS_of(w: Id) -> Nat:
  match w:
    case Id{{{QA}}}:
      lagS

def craft_of(w: Id) -> U32:
  match w:
    case Id{{{QA}}}:
      p

def level(w: Id, i: Nat) -> Nat:
  match w:
    case Id{{{QA}}}:
      S.nth_nat([{', '.join(L('l'))}], i)

def owes(+l: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat) -> Nat:
  Cr.owes(Nat.is_le(5n, l), gn, gp, came, g)

# ---- The order through the feeds ----

'''
NMS = BS + ['O'] + XS
def summ(X, v):
    return ' + ('.join(v if q == X else f'o{q}' for q in NMS) + ')' * (len(NMS) - 1)
for i in I:
    X = f'B{i}'; oth = [k for k in BS if k != X]; kw = {X: 'On.Bt{b, low, n}'}; kn = {X: 'Fe.belt_of(f)'}; k2 = {X: 'On.Bt{b2, low2, n2}'}
    aw2 = o_.AWL(**k2); aw2[i - 1] = '_'
    s += f'''def ord_fed_{i}(f: Fe.Fr, +todo: +List<Nat>, {', '.join(f'+{k}: On.Bt' for k in oth)}, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, {nat(XS)}, w: Tk.Woke(f, n), h: {ORD('todo', **kw)}) ->
    {ORD(f'M.wake(Fe.woke(Fe.went(f), n), {i}n, todo)', **kn)}:
  match f:
    case Fe.Fr{{+lv, +count, +b2, +low2, +n2, +k}}:
      (+w1, +w2) = w
      %w1 : Or.Ord(48n, Nil{{}}, M.wake(Fe.woke(k, n), {i}n, todo), 1n, {', '.join(aw2)}, {', '.join(aw2)}, {o_.NAPS(**k2)}, {o_.SO()})
      Tk.ord_woke_{i}(Fe.woke(k, n), todo, 1n, {o_.AW(**kw)}, {o_.AW(**kw)}, {o_.NAPS(**kw)}, {o_.SO()}, {o_.NAPS(**k2)}, h,
        @lin{{{{ o + ({summ(X, 'sn')}) <= {summ(X, 'so')} ||| o + sn <= so :: w2 ||| o := M.ones(Fe.woke(k, n)) ||| sn := Oc.slept(n2) ||| so := Oc.slept(n) ||| {' ||| '.join(f'o{q} := ' + (f'Oc.slept({q})' if q[0] == 'x' else f'Oc.slept(Iv.nap({q}))') for q in NMS if q != X)} }}}}, Iv.slept_most(Nat.is_eq(Iv.nap(O), 60n)))

'''
S0 = 'Oc.awake(Iv.nap(O))'
STUP = lambda todo, **k: f"Iv.St{{{S_(done='Nil{}', todo=todo, sold='0n', lag='Nat.add(lag, N)', lagS='Nat.add(lagS, N)', wk='0n', u0='1n', **{f'u{j}': f'Oc.awake(Iv.nap({k.get(name(j), name(j))}))' for j in J5}, **k)}}}"
CTXm = dec(ENVL) + ', ' + NUM; CTXmA = f'{arg(ENVL)}, {NUMA}'
CQ = lambda Es, p0='p0', s0='sum0', l0='lag0', t='t': ', '.join([arg(ENVL, t=t), NUMA] + list(Es) + [p0, s0, l0])
INVs = lambda f, st: f"Iv.Inv_st({CQ(L('E'), 'p', 'Nat.add(lagS, N)', 'Nat.add(lag, N)')}, {f}, {st})"
MB = dec([z for z in QL if z[0] not in ['order', 'r', 'lag', 'lagS'] + L('l')]); MBA = arg([z for z in QL if z[0] not in ['order', 'r', 'lag', 'lagS'] + L('l')])
ww = open(f'{HERE}/pyra_whole.src').read()
s += f'''# ---- Into the update loop ----

def out_up(O: On.Bt, +rs: {PG}, +r: Nat, o: Iv.Out(O, rs, r, 0n, 0n)) -> Iv.Out(O, rs, r, 1n, {S0}):
  match O:
    case On.Bt{{Li.P0{{}}, low, n}}:
      o
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, +low, +n}}:
      (+o1, r1) = o
      (+v, r2) = r1
      (k, +g) = r2
      (o1, (v, (k, (%Equal.sym(Nat, n, 0n, o1) : T.Le(Nat.add(v, 1n), Nat.add(r, Oc.awake(_))); @lin{{{{ v + 1 <= r + 1 ||| v + 0 <= r + 0 :: g }}}}))))
''' for k in (1, 2, 3)) + f'''
def sell_up.at(+rD: Nat, +nV: Nat, +lagS: Nat, +D: Nat, +lag: Nat, +N: Nat, +h: T.Le(Nat.add(lagS, rD), Nat.add(lag, Nat.add(nV, Nat.mul(74n, D))))) -> T.Le(Nat.add(Nat.add(lagS, N), rD), Nat.add(Nat.add(lag, N), Nat.add(nV, Nat.mul(74n, D)))):
  @lin{{{{ lagS + N + rD <= lag + N + (nV + 74*D) ||| lagS + rD <= lag + (nV + 74*D) :: h }}}}

def sell_up(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +N: Nat, h: Iv.Sell(tm, lagS, r, D, lag, n, V)) -> Iv.Sell(tm, Nat.add(lagS, N), r, D, Nat.add(lag, N), n, V):
  match tm:
    case M.Nominal{{}}:
      sell_up.at(Nat.mul(r, D), Nat.mul(n, V), lagS, D, lag, N, h)
    case M.Float{{}}:
      Unit{{}}

def in_belt(f: Fe.Fr, +rs: {PG}, +N: Nat, +q: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +R: Nat, +lag: Nat, +a: Nat, h: Fi.In_of(f, rs, N, q, 0n, ew, gn, gp, g, came, R, lag, a)) ->
    M.Both(Iv.In_b(Fe.belt_of(f), rs, N, q, Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), R, lag, a, Oc.awake(Iv.nap(Fe.belt_of(f)))), T.Le(Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), Nat.mul(5n, q))):
  match f:
    case Fe.Fr{{lv, count, b, low, n, k}}:
      h

def begun({CTXm}, {nat(L('E'))}, {MB}, +todo: +List<Nat>, +r: Nat, +lag: Nat, +lagS: Nat,
  h: {ORD('todo')}, {', '.join(f'i{i}: Iv.In_b(B{i}, rs, N, q{i}, E{i}, Nat.mul(r, D), Nat.add(lag, N), a{i}, Oc.awake(Iv.nap(B{i})))' for i in I)},
  lf: Be.Left(tm, r, p), o: Iv.Out(O, rsO, r, 0n, 0n), +m: T.Le(lag, top), cold: Iv.Cold(Iv.power(late, t), Nat.add(lag, N), top), se: Iv.Sell(tm, lagS, r, D, lag, Iv.held(O), V)) -> {INVs('48n', STUP('todo'))}:
  {nest(['h'] + L('i') + ['lf', 'out_up(O, rsO, r, o)', '@lin{{ lag + N <= top + (N + 0) ||| lag <= top :: m }}', 'cold', 'sell_up(tm, lagS, r, D, lag, Iv.held(O), V, N, se)', '@lin{{ lagS + N <= lagS + N + 0 }}', '@lin{{ lag + N <= lag + N + 0 }}', '({==}, {==})'], '')}

# ---- Out of the update loop ----

# What a tick makes of a quiet state: the next quiet state w, sold items, and wk = 1 when the
# smelter worked. g1 to g4: what each inlet is owed then.
def Next(tm: M.Timing, {NUM}, {EW}, {GD}, +clock: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Sigma<&2, &2, Id, w => Sigma<&2, &2, Nat, sold => Sigma<&2, &2, Nat, wk => M.Both({{e == G.After{{state_of(w, clock, True{{}}), sold}} : G.After}}, M.Both(Quiet_id(tm, {NUMA}, {EWA}, {GA}, w),
    M.Both(T.Le(sum0, Nat.add(lagS_of(w), Nat.mul(sold, V))), M.Both(T.Le(lag0, Nat.add(lag_of(w), Nat.mul(wk, D))), Iv.Did(0n, wk, craft_of(w), p0, tm)))))>>>

''' + ww[ww.index('# A list with nothing left'):ww.index('def Turned(')].replace('{{', '{').replace('}}', '}').replace('Or.', 'Oc.')
RV = 'List.reverse.go(&2, Nat, done, Nil{})'
KS = [(f'Tu.Of{{{j}n}}', f'v{j}' if j else '1n', f'u{j}') for j in range(6)] + [('Tu.Past{12n}', '0n', '0n')]
seat = lambda k, v: f'Oc.Seat({k}, Nil{{}}, {RV}, {v}, {v})'
UVD = nat(U + VV); UVA = ', '.join(U + VV)
s += f'''def Turned(+done: +List<Nat>, {UVD}, +s: Nat, +o: Nat) -> Data:
  M.Both({TPL(['1n'] + VV, VV, 's', 'o', RV)}, {nest([f'{{{u} == 0n : Nat}}' for u in U])})

def ord_turned.at(+done: +List<Nat>, {UVD}, +s: Nat, +o: Nat, {', '.join(f't{j}: M.Both({seat(k, v)}, {{{u} == 0n : Nat}})' for j, (k, v, u) in enumerate(KS))}, rf: M.Both(Oc.Room(Nil{{}}, {RV}, s, 11n), Oc.Fuel({RV}, o, 48n))) -> Turned(done, {UVA}, s, o):
''' + ''.join(f'  (y{j}, z{j}) = t{j}\n' for j in range(7)) + f'''  ({nest([f'y{j}' for j in range(7)] + ['rf'], '')}, {nest([f'z{j}' for j in range(6)], '')})

def ord_turned(+f: Nat, +done: +List<Nat>, {UVD}, +s: Nat, +o: Nat, h: {TPL(U, VV, 's', 'o', 'Nil{}', 'f', 'done')}, +go: T.Le(o, 1n)) -> Turned(done, {UVA}, s, o):
{opn()}  +w = {{{RV} : +List<Nat>}}
  +room = {{(%Equal.sym(Nat, Tu.tally(w, Tu.Each{{}}), Nat.add(Tu.tally(done, Tu.Each{{}}), 0n), Tu.tally_turn(done, Nil{{}}, Tu.Each{{}})) : T.Le(Nat.add(_, s), 11n); @lin{{{{ d + 0 + s <= 11 ||| d + (0 + s) <= 11 :: hr ||| d := Tu.tally(done, Tu.Each{{}}) }}}}) : Oc.Room(Nil{{}}, w, s, 11n)}}
  ord_turned.at(done, {UVA}, s, o, {', '.join(f'turned({k}, done, {v}, {u}, ' + (f'h{j})' if j < 6 else 'hp)') for j, (k, v, u) in enumerate(KS))}, (room, Tk.fuel_room(w, s, o, room, go)))

# ---- One tick ----

def no_more(+lag: Nat, +top: Nat, +N: Nat, +h: T.Le(lag, Nat.add(top, 0n))) -> T.Le(lag, top):
  @lin{{{{ lag <= top ||| lag <= top + 0 :: h }}}}

'''
P_ = '+p0: U32, +sum0: Nat, +lag0: Nat'; LS = nat(L('l')); LSA = ', '.join(L('l')); LSL = f'[{LSA}]'
NEXT = lambda e: f'Next(tm, {NUMA}, {EWA}, {GA}, clock, p0, sum0, lag0, {e})'
EED = ', '.join(f'+ee{i}: {LEQ(CRD(i), i)}' for i in I); EEA = ', '.join(L('ee'))
REST9 = f'+done: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, {LS}, +wk: Nat, {nat(U)}'; REST9A = f"done, sold, r, lag, lagS, {LSA}, wk, {', '.join(U)}"
wd = lambda todo: work(todo=todo)
HEAD = f'{CTXm}, {EW}, {GD}, {P_}, +clock: Nat'; HEADA = f'{CTXmA}, {EWA}, {GA}, p0, sum0, lag0, clock'
s += f'''def quiet_after({HEAD}, {MB}, {REST9}, {EED},
  tu: Turned(done, {', '.join(U)}, {o_.AW()}, {o_.NAPS()}, {o_.SO()}), {', '.join(f'i{i}: Iv.In_b(B{i}, rs, N, q{i}, {CRD(i)}, Nat.mul(r, D), lag, a{i}, u{i})' for i in I)},
  lf: Be.Left(tm, r, p), o: Iv.Out(O, rsO, r, u0, u5), m: T.Le(lag, Nat.add(top, Nat.mul(u0, N))), se: Iv.Sell(tm, lagS, r, D, lag, Iv.held(O), V), hs: T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))), hl: T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), di: Iv.Did(u0, wk, p, p0, tm)) ->
    {NEXT(f'G.close(G.Pour{{{LSL}, {wd("Nil{}")}}}, clock, False{{}})')}:
  (od, z0) = tu
  (y0, z1) = z0
  (e1, z2) = z1
  (e2, z3) = z2
  (e3, z4) = z3
  (e4, e5) = z4
  +e0 = {{y0 : {{u0 == 0n : Nat}}}}
  (Id{{{qa(order=RV)}}}, (sold, (wk, ({{==}}, (
    {nest(['od'] + [f'(%e{i} : Iv.In_b(B{i}, rs, N, q{i}, {CRD(i)}, Nat.mul(r, D), lag, a{i}, _); i{i})' for i in I] + ['lf', '(%e5 : Iv.Out(O, rsO, r, 0n, _); %e0 : Iv.Out(O, rsO, r, _, u5); o)', 'no_more(lag, top, N, (%e0 : T.Le(lag, Nat.add(top, Nat.mul(_, N))); m))', 'se'] + L('ee'), '')},
    (hs, (hl, (%e0 : Iv.Did(_, wk, p, p0, tm); di))))))))

# The loop has ended: x is its last state.
def looped({HEAD}, +f: Nat, {LS}, {EED}, st: Iv.St, em: M.Yes(Lo.empty(Lo.todo_of(st))), inv: Iv.Inv_st({CQ([CRD(i) for i in I])}, f, st)) ->
    {NEXT(f'G.close(G.Pour{{{LSL}, Iv.work_st(st)}}, clock, False{{}})')}:
  match st:
    case Iv.St{{{', '.join('Nil{}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
{split('      ')}      quiet_after({HEADA}, {MBA}, {REST9A}, {EEA},
        ord_turned(f, done, {', '.join(U)}, {o_.AW()}, {o_.NAPS()}, {o_.SO()}, vo, Iv.slept_most(Nat.is_eq(Iv.nap(O), 60n))), i1, i2, i3, i4, vk, vu, vw, ve, vm, vn, vd)
    case Iv.St{{{', '.join('Con{i, rest}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      Empty.absurd({NEXT(f'G.close(G.Pour{{{LSL}, {wd("i <> rest")}}}, clock, False{{}})')}, M.clash(em))

def ended({HEAD}, {LS}, {EED}, +w: G.Work, en: Lo.End({CQ([CRD(i) for i in I])}, w)) -> {NEXT(f'G.close(G.Pour{{{LSL}, w}}, clock, False{{}})')}:
  (+f, r1) = en
  (+st, r2) = r1
  (+e, r3) = r2
  (em, inv) = r3
  %Equal.sym(G.Work, w, Iv.work_st(st), e) : {NEXT(f'G.close(G.Pour{{{LSL}, _}}, clock, False{{}})')}
  looped({HEADA}, f, {LSA}, {EEA}, st, em, inv)
'''
write('SurgeWhole', s)
# ---- SurgeNext ----
GUl = [x for i in I for x in (f'gn{i}', f'gp{i}')]; GU, GUA = nat(GUl), ', '.join(GUl)
owe = lambda i, e: f'Wh.owes({e}, gn{i}, gp{i}, c{i}, g{i})'
s = imports(*IM, 'Tk', 'Wh') + f'''
# A tick of the 5x3 from a quiet state gives a quiet state, when each inlet brings
# what it owes.
{NOTE}
# What waits at inlet i after the tick.
def lev(e: G.After, i: Nat) -> Nat:
  match e:
    case G.After{{q, sold}}:
      S.nth_nat(L.levels_of(q), i)

def Owed(+e: G.After, {GU}, {CB}, {GD}) -> Data:
  {nest([f'T.Le({owe(i, f"lev(e, {i - 1}n)")}, gp{i})' for i in I])}

def On_it(+tm: M.Timing, {NUM}, {EW}, {GU}, {CB}, {GD}, +clock: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Wh.Next(tm, {NUMA}, {EWA}, {', '.join(owe(i, f'lev(e, {i - 1}n)') for i in I)}, clock, p0, sum0, lag0, e)

'''
TK = 'B.tick_of(B.later(clock), warm)'
BD = ', '.join(f'+b{i}: Li.Pos, +low{i}: U32, +n{i}: Nat' for i in I); bt = lambda i: f'On.Bt{{b{i}, low{i}, n{i}}}'
FBL = lambda i: f'Fe.belt_of(f{i})'
SDx = f'{MX}, +O: On.Bt, {BD}, {nat(XS)}, +order: +List<Nat>, {LS}'
def Ok(k):
    t = 'order'
    for i in range(1, k + 1): t = f'M.wake(Fe.woke(Fe.went(f{i}), n{i}), {i}n, {t})'
    return t
kwk = lambda k: {f'B{i}': (FBL(i) if i <= k else bt(i)) for i in I}
m = lambda i: f'Nat.min(Fe.level_of(f{i}), 5n)'
Wn = [work(**kwk(k), done='Nil{}', todo=Ok(k), sold='0n') for k in range(5)]
TICK = f'G.tick(G.Plant{{{PP}, Tk.feeds({CBA}), 0n}}, G.State{{{cells(**kwk(0))}, order, {LSL}, clock, warm, False{{}}}})'
LSM = f"[{', '.join(m(i) for i in I)}]"; RUN = f'G.run(48n, {PP}, {TK}, {Wn[4]})'
CLOSE = f'G.close(G.Pour{{{LSM}, {RUN}}}, B.later(clock), False{{}})'
TENVA = f'tm, late, codes, {TK}, {MXA}'
FILL = lambda i: f"Tk.Filled_{i}({TENVA}, {', '.join([kwk(i - 1)[b] for b in BS if b != f'B{i}'] + ['O'])}, {', '.join(XS)}, {Ok(i - 1)}, b{i}, low{i}, n{i}, l{i}, c{i}, rs, step, w{i})"
FILLED = lambda i: FILL(i).replace('Tk.Filled_', 'Tk.filled_', 1).replace(f'rs, step, w{i})', f'rs, On.slow(), mI, ok, step, sf, w{i}, k{i})')
wt = lambda i: f'Fe.Went(rs, step, w{i}, Nat.add(M.ones(c{i}), l{i}), b{i}, low{i}, n{i}, f{i})'
call = lambda i: f'G.fill({feed(i)}, {PP}, {TK}, l{i}, {Wn[i - 1]})'
got = lambda i: f'G.Fill{{{m(i)}, Fe.count_of(f{i}), {Wn[i]}}}'
def motive(i):
    dn = ', '.join(m(j) for j in range(1, i)); acc = f'G.Pour{{[{dn}], {Wn[i - 1]}}}' if i > 1 else f'G.Pour{{Nil{{}}, {Wn[0]}}}'
    return f'{{G.close(G.ran({PP}, {TK}, G.pour([{", ".join(feed(j) for j in I if j > i)}], {PP}, {TK}, [{", ".join(f"l{j}" for j in I if j > i)}], G.absorb(_, {acc}))), B.later(clock), False{{}}) == {CLOSE} : G.After}}'
ENV0 = '+tm: M.Timing, +late: Bool, +codes: +List<Nat>'
LDl = f'{ENV0}, +clock: Nat, +warm: Bool, +rs: {PG}, +mI: Nat, +step: Nat, {CB}, {SDx}, {nat(L("w"))}'; LA = ', '.join(names(LDl))
HD = f'{LDl}, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mI, True{{}})), +sf: M.Yes(Sf.pages_soft(rs, rs, step)), {", ".join(f"+k{i}: Ta.K(rs, b{i}, low{i}, w{i})" for i in I)}'; HA = ', '.join(names(HD))
F = lambda i: f'+f{i}: Fe.Fr, +e{i}: {{{call(i)} == {got(i)} : G.Fill}}, +h{i}: {wt(i)}'
Fs = lambda k: ''.join(f', {F(i)}' for i in range(1, k + 1)); FsA = lambda k: ''.join(f', f{i}, e{i}, h{i}' for i in range(1, k + 1))
s += f'''# ---- The four feeds ----

# The four belts after the supply, and the tick as the update loop from there.
def Poured({LDl}) -> Data:
  Sigma<&2, &2, Fe.Fr, f1 => Sigma<&2, &2, Fe.Fr, f2 => Sigma<&2, &2, Fe.Fr, f3 => Sigma<&2, &2, Fe.Fr, f4 => {nest([f'{{{TICK} == {CLOSE} : G.After}}'] + [wt(i) for i in I])}>>>>

def poured_4({LDl}{Fs(3)}, z: {FILL(4)}) -> Poured({LA}):
  (+f4, e) = z
  (+e4, +h4) = e
  (f1, (f2, (f3, (f4, ((
''' + ''.join(f'    %Equal.sym(G.Fill, {call(i)}, {got(i)}, e{i}) : {motive(i)}\n' for i in I) + f'''    {{==}}), {nest(L('h'), '')})))))

'''
for k in (3, 2, 1):
    s += f'''def poured_{k}({HD}{Fs(k - 1)}, z: {FILL(k)}) -> Poured({LA}):
  (+f{k}, e) = z
  (+e{k}, +h{k}) = e
  poured_{k + 1}({LA if k == 3 else HA}{FsA(k)}, {FILLED(k + 1)})

'''
s += f'''def poured({HD}) -> Poured({LA}):
  poured_1({HA}, {FILLED(1)})

# ---- The tick ----

def lev_eq(w: G.Work, +ls: +List<Nat>, +clock: Nat, +i: Nat) -> {{lev(G.close(G.Pour{{ls, w}}, clock, False{{}}), i) == S.nth_nat(ls, i) : Nat}}:
  match w:
    case G.Work{{cells, done, todo, sold, wrong, lost}}:
      {{==}}

'''
GF = ', '.join(f'+fa{i}: T.Le(q{i}, Nat.mul(1n+gp{i}, ew{i})), +fb{i}: T.Le(Nat.mul(1n+gp{i}, ew{i}), q{i}), +fc{i}: T.Le(N, Nat.mul(gn{i}, ew{i}))' for i in I)
HM = '+step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), ' + ', '.join(f'+hN{i}: T.Le(N, q{i}), +hS{i}: T.Le(Nat.mul(step, N), q{i})' for i in I)
FACTS2 = f'{dec(OKS)}, {dec(NUMF)}'
ALL = f'{ENV0}, +clock: Nat, +warm: Bool, {NUM}, {EW}, {GU}, {CB}, {GD}, {FACTS2}, {GF}, {HM}, {SDx}, +r: Nat, +lag: Nat, +lagS: Nat'
def topnames(d):
    out, dep, cur = [], 0, ''
    for ch in d + ',':
        if ch in '({<[': dep += 1
        if ch in ')}>]': dep -= 1
        if ch == ',' and dep == 0: out.append(re.match(r'\s*\+?(\w+):', cur).group(1)); cur = ''
        else: cur += ch
    return out
ALLA = ', '.join(topnames(ALL)); LA = ', '.join(topnames(LDl))
NEW = lambda i: f'Fi.now(Fe.level_of(f{i}), gn{i}, gp{i}, c{i}, g{i}, q{i}, ew{i})'
BB = lambda i: f'Iv.In_b({FBL(i)}, rs, N, q{i}, {NEW(i)}, Nat.mul(r, D), Nat.add(lag, N), a{i}, Oc.awake(Iv.nap({FBL(i)})))'
OW = lambda e: nest([f'T.Le({owe(i, e(i))}, gp{i})' for i in I])
WK = lambda i: f'Tk.woke_counts(f{i}, rs, step, w{i}, Nat.add(M.ones(c{i}), l{i}), b{i}, low{i}, n{i}, h{i})'
GOAL = lambda e: f'On_it(tm, {NUMA}, {EWA}, {GUA}, {CBA}, {GA}, B.later(clock), p, Nat.add(lagS, N), Nat.add(lag, N), {e})'
GOALM = lambda gs: f'Wh.Next(tm, {NUMA}, {EWA}, {", ".join(gs)}, B.later(clock), p, Nat.add(lagS, N), Nat.add(lag, N), {CLOSE})'
OS = f'o1: Iv.Out(O, rsO, r, 0n, 0n), +lt: T.Le(lag, top), cold: Iv.Cold(Iv.power(late, {TK}), Nat.add(lag, N), top), se: Iv.Sell(tm, lagS, r, D, lag, Iv.held(O), V)'
CTXT = f"{arg(ENVL, t=TK)}, {NUMA}"
LOOPA = f"{CTXT}, {', '.join(NEW(i) for i in I)}, p, Nat.add(lagS, N), Nat.add(lag, N), {arg(FACT, **{f'fE{i}': f'z{i}' for i in I})}"
KN = {f'B{i}': FBL(i) for i in I}
WD = nat(L('w')); KID = ', '.join(f'+k{i}: Ta.K(rs, b{i}, low{i}, w{i}), +it{i}: Su.Item(N, q{i}, 0n, {CRD(i)}, Nat.mul(r, D), a{i}, Li.count(b{i}), lag, w{i}, 0n), dr{i}: In.Dry(b{i}, low{i}, n{i})' for i in I)
KIA = ', '.join(f'k{i}, it{i}, dr{i}' for i in I)
e0 = ', '.join(f'+e{i}: {LEQ(CRD(i), i)}' for i in I)
fed = 'od'
for i in I: fed = f"Wh.ord_fed_{i}(f{i}, {Ok(i - 1)}, {', '.join(kwk(i - 1)[b] for b in BS if b != f'B{i}')}, O, b{i}, low{i}, n{i}, {', '.join(XS)}, {WK(i)},\n      {fed})"
LC = lambda i: f'lev({CLOSE}, {i - 1}n)'; LQ = lambda i: f'lev_eq({RUN}, {LSM}, B.later(clock), {i - 1}n)'
MBn = arg([z for z in QL if z[0] not in ['order', 'r', 'lag', 'lagS'] + L('l')], **KN)
s += f'''def next_loop({ALL}, {', '.join(f'+f{i}: Fe.Fr' for i in I)}, od: {ORD(Ok(4), **KN)},
  {', '.join(f'i{i}: M.Both({BB(i)}, {LEQ(NEW(i), i)})' for i in I)}, lf: Be.Left(tm, r, p), {OS}) -> {GOALM([owe(i, m(i)) for i in I])}:
''' + ''.join(f'  (j{i}, y{i}) = i{i}\n' for i in I) + ''.join(f'  +z{i} = {{y{i} : {LEQ(NEW(i), i)}}}\n' for i in I) + f'''  Wh.ended({CTXT}, {EWA}, {', '.join(owe(i, m(i)) for i in I)}, p, Nat.add(lagS, N), Nat.add(lag, N), B.later(clock), {', '.join(m(i) for i in I)}, z1, z2, z3, z4, {RUN},
    Lo.loop(48n, {LOOPA}, {STUP(Ok(4), **KN)},
      Wh.begun({CTXT}, {', '.join(NEW(i) for i in I)}, {MBn}, {Ok(4)}, r, lag, lagS, od, j1, j2, j3, j4, lf, o1, lt, cold, se)))

def next_from({ALL}, {WD}, {', '.join(f'+f{i}: Fe.Fr' for i in I)}, {', '.join(f'+h{i}: {wt(i)}' for i in I)}, ow: {OW(m)},
  od: {ORD('order', **kwk(0))}, {KID}, lf: Be.Left(tm, r, p), {OS}, {e0}) -> {GOALM([owe(i, m(i)) for i in I])}:
  (o_1, r1) = ow
  (o_2, r2) = r1
  (o_3, o_4) = r2
  next_loop({ALLA}, f1, f2, f3, f4,
    {fed},
''' + ''.join(f"    Wh.in_belt(f{i}, rs, N, q{i}, ew{i}, gn{i}, gp{i}, g{i}, c{i}, Nat.mul(r, D), Nat.add(lag, N), a{i}, Fi.fill_in(f{i}, rs, On.slow(), mI, ok, iI, jI, step, sf, gn{i}, gp{i}, g{i}, q{i}, ew{i}, N, fa{i}, fb{i}, fc{i}, hN{i}, hS{i}, f5{i}, 0n, Nat.mul(r, D), a{i}, lag, l{i}, c{i}, b{i}, low{i}, n{i}, o_{i}, e{i}, w{i}, k{i}, it{i}, dr{i}, h{i})),\n" for i in I) + f'''    lf, o1, lt, cold, se)

def next_with({ALL}, {WD}, pd: Poured({LA}), ow: Owed({TICK}, {GUA}, {CBA}, {GA}),
  od: {ORD('order', **kwk(0))}, {KID}, lf: Be.Left(tm, r, p), {OS}, {e0}) -> {GOAL(TICK)}:
  (+f1, r1) = pd
  (+f2, r2) = r1
  (+f3, r3) = r2
  (+f4, r4) = r3
  (+eq, r5) = r4
  (h1, r6) = r5
  (h2, r7) = r6
  (h3, h4) = r7
  %Equal.sym(G.After, {TICK}, {CLOSE}, eq) : {GOAL('_')}
''' + ''.join(f"  %Equal.sym(Nat, {LC(i)}, {m(i)}, {LQ(i)}) : {GOALM([owe(j, m(j) if j < i else '_' if j == i else LC(j)) for j in I])}\n" for i in I) + f'''  next_from({ALLA}, {', '.join(L('w'))}, f1, f2, f3, f4, h1, h2, h3, h4,
    (''' + ''.join(f"%{LQ(i)} : {OW(lambda j: LC(j) if j < i else '_' if j == i else m(j))}\n     " for i in I) + f'''%eq : Owed(_, {GUA}, {CBA}, {GA})
     ow), od, {KIA}, lf, o1, lt, cold, se, e1, e2, e3, e4)

# ONE TICK OF THE 5x3 from a quiet state; every inlet owes at most gp afterwards.
def next({ALL}, qu: Wh.Quiet(tm, {NUMA}, {EWA}, {GA}, {qa(**kwk(0))}),
  cold: Iv.Cold(Iv.power(late, {TK}), Nat.add(lag, N), top), ow: Owed({TICK}, {GUA}, {CBA}, {GA})) -> {GOAL(TICK)}:
  (od, y_0) = qu
  (i1, y_1) = y_0
  (+w1, m1) = i1
  (+k1, n1_) = m1
  (+it1, dr1) = n1_
  (i2, y_2) = y_1
  (+w2, m2) = i2
  (+k2, n2_) = m2
  (+it2, dr2) = n2_
  (i3, y_3) = y_2
  (+w3, m3) = i3
  (+k3, n3_) = m3
  (+it3, dr3) = n3_
  (i4, y_4) = y_3
  (+w4, m4) = i4
  (+k4, n4_) = m4
  (+it4, dr4) = n4_
  (lf, y_5) = y_4
  (o1, y_6) = y_5
  (+lt, y_7) = y_6
  (se, y_8) = y_7
  (e1, y_9) = y_8
  (e2, y_10) = y_9
  (e3, e4) = y_10
''' + f'''  next_with({ALLA}, {', '.join(L('w'))}, poured({', '.join(topnames(HD))}), ow, od, {KIA}, lf, o1, lt, cold, se, e1, e2, e3, e4)
'''
s = s.replace('qu: Wh.Quiet', 'qu: Wh.Quiet')
write('SurgeNext', s)
