# Writes explore/pyratite/src_bend/PyraWhole.bend: from the state between two ticks to the next one.
import contextlib, io, os, re
HERE = os.path.dirname(os.path.abspath(__file__))
g = {'__file__': f'{HERE}/gen_tick.py'}
exec(open(f'{HERE}/gen_tick.py').read(), g)
CTX, FACTS2, FE, BE, names, U, V = (g[k] for k in ('CTX', 'FACTS2', 'FE', 'BE', 'names', 'U', 'V'))
assert CTX.startswith('+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, ')
ENV = '+tm: M.Timing, +late: Bool, +codes: +List<Nat>'; NUM = CTX.split('+t: B.Tick, ')[1]
A = lambda d: ', '.join(names(d))
s = open(f'{HERE}/src_bend/PyraTick.bend').read()
s = s[:s.index('# One whole tick')].replace('import ./PyraSums', 'import ./PyraTick.bend as Tk\nimport ./PyraSums') + '''# From the state of the 4x2 between two ticks to the state after the next one, and
# what the tick made. Written by explore/pyratite/gen_whole.py and fill.py.

'''
# ---- The state between two ticks ----
MX = '+a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat'; REST = '+x: Nat, +y: Nat, +z: Nat, +order: +List<Nat>, +r: Nat, +lag: Nat, +lagS: Nat, +l0: Nat, +l1: Nat, +l2: Nat'
QD = f'{MX}, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, {REST}'
W = lambda S, L, C, todo, sold='0n', O='O', done='Nil{}': f'On.work(On.Mx{{a, s, c, p, tn}}, {S}, {O}, {L}, {C}, x, y, z, {done}, {todo}, {sold})'
cells = lambda S='S', L='L', C='C': f'On.cells(On.Mx{{a, s, c, p, tn}}, {S}, O, {L}, {C}, x, y, z)'
AW = lambda S='S', L='L', C='C': f'Or.awake(Lo.nap({S})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap({L})), Or.awake(Lo.nap({C}))'
NAPS = lambda S='S', L='L', C='C': f'Lo.naps({S}, O, {L}, {C}, x, y, z)'
ORD = lambda todo, S='S', L='L', C='C': f'Or.Ord(44n, Nil{{}}, {todo}, 1n, {AW(S, L, C)}, {AW(S, L, C)}, {NAPS(S, L, C)}, Or.slept(Lo.nap(O)))'
EW = '+ew0: Nat, +ew1: Nat, +ew2: Nat'; GD = '+g0: Nat, +g1: Nat, +g2: Nat'
s += f'''type Id is Data:
  Id{{{QD.replace('+List', 'LIST').replace('+', '').replace('LIST', '+List')}}}

def state_of(q: Id, clock: Nat, warm: Bool) -> G.State:
  match q:
    case Id{{{A(QD)}}}:
      G.State{{{cells()}, order, [l0, l1, l2], clock, warm, False{{}}}}

def Quiet(+tm: M.Timing, {NUM}, {EW}, {GD}, {QD}) -> Data:
  M.Both({ORD('order')},
    M.Both(Lo.In_b(L, rsI, N, q, C1, Cr.credit(l0, g0, q, ew0), Nat.mul(r, D), lag, a, 0n),
      M.Both(Lo.In_b(S, rsS, N, q, C1, Cr.credit(l1, g1, q, ew1), Nat.mul(r, D), lag, s, 0n),
        M.Both(Lo.In_b(C, rsI, N, qc, C2, Cr.credit(l2, g2, qc, ew2), Nat.mul(r, D), lag, c, 0n),
          M.Both(Be.Left(tm, r, p),
            M.Both(Lo.Out(O, rsO, r, 0n, 0n),
              M.Both(T.Le(lag, top),
                M.Both(Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V),
                  M.Both(T.Le(Cr.credit(l0, g0, q, ew0), Nat.mul(5n, q)), M.Both(T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)), T.Le(Cr.credit(l2, g2, qc, ew2), Nat.mul(5n, qc))))))))))))

def Quiet_id(+tm: M.Timing, {NUM}, {EW}, {GD}, w: Id) -> Data:
  match w:
    case Id{{{', '.join('+' + n for n in names(QD))}}}:
      Quiet(tm, {A(NUM)}, ew0, ew1, ew2, g0, g1, g2, {A(QD)})

def lag_of(w: Id) -> Nat:
  match w:
    case Id{{{A(QD)}}}:
      lag

def lagS_of(w: Id) -> Nat:
  match w:
    case Id{{{A(QD)}}}:
      lagS

def craft_of(w: Id) -> U32:
  match w:
    case Id{{{A(QD)}}}:
      p

def level(w: Id, i: Nat) -> Nat:
  match w:
    case Id{{{A(QD)}}}:
      S.nth_nat([l0, l1, l2], i)

def owes(+l: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat) -> Nat:
  Cr.owes(Nat.is_le(5n, l), gn, gp, came, g)

'''
# ---- The order through the feeds ----
for X, i, *_ in BE:
    o = [k for k in 'SLC' if k != X]
    kw = {X: 'On.Bt{b, low, n}'}; kn = {X: 'Fe.belt_of(f)'}; k2 = {X: 'On.Bt{b2, low2, n2}'}
    s += f'''def ord_fed_{i}(f: Fe.Fr, +todo: +List<Nat>, {', '.join(f'+{k}: On.Bt' for k in o)}, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x: Nat, +y: Nat, +z: Nat, w: Tk.Woke(f, n), h: {ORD('todo', **kw)}) ->
    {ORD(f'M.wake(Fe.woke(Fe.went(f), n), {i}n, todo)', **kn)}:
  match f:
    case Fe.Fr{{+lv, +count, +b2, +low2, +n2, +k}}:
      (+w1, +w2) = w
      %w1 : Or.Ord(44n, Nil{{}}, M.wake(Fe.woke(k, n), {i}n, todo), 1n, {AW(**k2).replace('Or.awake(Lo.nap(On.Bt{b2, low2, n2}))', '_')}, {AW(**k2).replace('Or.awake(Lo.nap(On.Bt{b2, low2, n2}))', '_')}, {NAPS(**k2)}, Or.slept(Lo.nap(O)))
      Tk.ord_woke_{i}(Fe.woke(k, n), todo, 1n, {AW(**kw)}, {AW(**kw)}, {NAPS(**kw)}, Or.slept(Lo.nap(O)), {NAPS(**k2)}, h,
        @lin{{{{ o + ({NAPS(**{X: 'NN'})[len('Lo.naps('):-1]}) <= SUMOLD ||| o + sn <= so :: w2 ||| o := M.ones(Fe.woke(k, n)) ||| sn := Or.slept(n2) ||| so := Or.slept(n) ||| s1 := Or.slept(Lo.nap(S)) ||| s3 := Or.slept(Lo.nap(O)) ||| s5 := Or.slept(Lo.nap(L)) ||| s6 := Or.slept(Lo.nap(C)) ||| sx := Or.slept(x) ||| sy := Or.slept(y) ||| sz := Or.slept(z) }}}}, Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

'''
    nm = dict(S='s1', O='s3', L='s5', C='s6')
    def summ(v):
        t = [v if k == X else nm[k] for k in 'SOLC'] + ['sx', 'sy', 'sz']
        e = t[-1]
        for q in reversed(t[:-1]): e = f'{q} + ({e})'
        return e
    s = re.sub(r'@lin\{\{ o \+ \(.*?\) <= SUMOLD', lambda m: f'@lin{{{{ o + ({summ("sn")}) <= {summ("so")}', s)
    s = re.sub(r' \|\|\| s[0-9] := Or\.slept\(Lo\.nap\(' + X + r'\)\)', '', s[-1500:]) if False else s

# ---- Into the update loop ----
T_ = 'B.tick_of(B.later(clock), warm)'
SO = 'Or.awake(Lo.nap(O))'
FD = '+f0: Fe.Fr, +f1: Fe.Fr, +f2: Fe.Fr'
BO = dict(S='Fe.belt_of(f1)', L='Fe.belt_of(f0)', C='Fe.belt_of(f2)')
ORDER3 = lambda n0='Lo.nap(L)', n1='Lo.nap(S)', n2='Lo.nap(C)': f'M.wake(Fe.woke(Fe.went(f2), {n2}), 6n, M.wake(Fe.woke(Fe.went(f1), {n1}), 1n, M.wake(Fe.woke(Fe.went(f0), {n0}), 5n, order)))'
STATE = lambda todo: f"Lo.St{{a, s, c, p, tn, S, O, L, C, x, y, z, Nil{{}}, {todo}, 0n, r, Nat.add(lag, N), Nat.add(lagS, N), 0n, 1n, Or.awake(Lo.nap(S)), {SO}, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C))}}"
E3 = '+E0: Nat, +E1: Nat, +E2: Nat'
INV = lambda f, st: f'Lo.Inv_st(tm, late, codes, t, {A(NUM)}, E0, E1, E2, p, Nat.add(lagS, N), Nat.add(lag, N), {f}, {st})'
s += f"""# ---- Into the update loop ----

def out_up(O: On.Bt, +rs: +List<Ta.Page>, +r: Nat, o: Lo.Out(O, rs, r, 0n, 0n)) -> Lo.Out(O, rs, r, 1n, {SO}):
  match O:
    case On.Bt{{Li.P0{{}}, low, n}}:
      o
@each P, vs in P1 | h0 || P2 | h0, h1 || P3 | h0, h1, h2
    case On.Bt{{Li.{{{{P}}}}{{{{{{vs}}}}}}, +low, +n}}:
      (+o1, r1) = o
      (+v, r2) = r1
      (k, +g) = r2
      (o1, (v, (k, (%Equal.sym(Nat, n, 0n, o1) : T.Le(Nat.add(v, 1n), Nat.add(r, Or.awake(_))); @lin{{{{ v + 1 <= r + 1 ||| v + 0 <= r + 0 :: g }}}}))))
@end

def sell_up(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +N: Nat, h: Lo.Sell(tm, lagS, r, D, lag, n, V)) -> Lo.Sell(tm, Nat.add(lagS, N), r, D, Nat.add(lag, N), n, V):
  match tm:
    case M.Nominal{{}}:
      sell_up.at(Nat.mul(r, D), Nat.mul(n, V), lagS, D, lag, N, h)
    case M.Float{{}}:
      Unit{{}}

def in_belt(f: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +R: Nat, +lag: Nat, +a: Nat, h: Fi.In_of(f, rs, N, q, C, ew, gn, gp, g, came, R, lag, a)) ->
    M.Both(Lo.In_b(Fe.belt_of(f), rs, N, q, C, Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), R, lag, a, Or.awake(Lo.nap(Fe.belt_of(f)))), T.Le(Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), Nat.mul(5n, q))):
  match f:
    case Fe.Fr{{lv, count, b, low, n, k}}:
      h

def begun({CTX}, {E3}, {MX}, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +todo: +List<Nat>, +r: Nat, +lag: Nat, +lagS: Nat,
  h: {ORD('todo')}, iL: Lo.In_b(L, rsI, N, q, C1, E0, Nat.mul(r, D), Nat.add(lag, N), a, Or.awake(Lo.nap(L))), iS: Lo.In_b(S, rsS, N, q, C1, E1, Nat.mul(r, D), Nat.add(lag, N), s, Or.awake(Lo.nap(S))), iC: Lo.In_b(C, rsI, N, qc, C2, E2, Nat.mul(r, D), Nat.add(lag, N), c, Or.awake(Lo.nap(C))),
  lf: Be.Left(tm, r, p), o: Lo.Out(O, rsO, r, 0n, 0n), +m: T.Le(lag, top), cold: Lo.Cold(Lo.power(late, t), Nat.add(lag, N), top), se: Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V)) -> {INV('44n', STATE('todo'))}:
  (h, (iL, (iS, (iC, (lf, (out_up(O, rsO, r, o), (@lin{{{{ lag + N <= top + (N + 0) ||| lag <= top :: m }}}}, (cold, (sell_up(tm, lagS, r, D, lag, Lo.held(O), V, N, se),
    (@lin{{{{ lagS + N <= lagS + N + 0 }}}}, (@lin{{{{ lag + N <= lag + N + 0 }}}}, ({{==}}, {{==}}))))))))))))

"""
s = s.replace('def sell_up(', """def sell_up.at(+rD: Nat, +nV: Nat, +lagS: Nat, +D: Nat, +lag: Nat, +N: Nat, +h: T.Le(Nat.add(lagS, rD), Nat.add(lag, Nat.add(nV, Nat.mul(79n, D))))) -> T.Le(Nat.add(Nat.add(lagS, N), rD), Nat.add(Nat.add(lag, N), Nat.add(nV, Nat.mul(79n, D)))):
  @lin{{ lagS + N + rD <= lag + N + (nV + 79*D) ||| lagS + rD <= lag + (nV + 79*D) :: h }}

def sell_up(""", 1)
# ---- Out of the update loop ----
LV = ['Nat.min(Fe.level_of(f0), 5n)', 'Nat.min(Fe.level_of(f1), 5n)', 'Nat.min(Fe.level_of(f2), 5n)']
s += f"""# ---- Out of the update loop ----

# What a tick makes of a quiet state: the next quiet state w, sold items, and wk = 1 when the
# mixer worked. h0, h1, h2: what each inlet owed; the guarantee keeps the new ones at most gp.
def Next(tm: M.Timing, {NUM}, {EW}, {GD}, +clock: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Sigma<&2, &2, Id, w => Sigma<&2, &2, Nat, sold => Sigma<&2, &2, Nat, wk => M.Both({{e == G.After{{state_of(w, clock, True{{}}), sold}} : G.After}}, M.Both(Quiet_id(tm, {A(NUM)}, ew0, ew1, ew2, g0, g1, g2, w),
    M.Both(T.Le(sum0, Nat.add(lagS_of(w), Nat.mul(sold, V))), M.Both(T.Le(lag0, Nat.add(lag_of(w), Nat.mul(wk, D))), Lo.Did(0n, wk, craft_of(w), p0, tm)))))>>>

# A list with nothing left to visit: the visited blocks are the next tick's order.
def turned(+k: Tu.Meter, +done: +List<Nat>, +v: Nat, +u: Nat, h: Or.Seat(k, done, Nil{{}}, v, u)) -> M.Both(Or.Seat(k, Nil{{}}, List.reverse.go(&2, Nat, done, Nil{{}}), v, v), {{u == 0n : Nat}}):
  (+h1, +h2) = h
  +e = {{Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{{}}), k), Nat.add(Tu.tally(done, k), 0n), v, Tu.tally_turn(done, Nil{{}}, k), h1) : {{Tu.tally(List.reverse.go(&2, Nat, done, Nil{{}}), k) == v : Nat}}}}
  ((e, e), Equal.sym(Nat, 0n, u, h2))

def Turned(+done: +List<Nat>, {', '.join(f'+{u}: Nat' for u in U + V)}, +s: Nat, +o: Nat) -> Data:
  M.Both(Or.Ord(44n, Nil{{}}, List.reverse.go(&2, Nat, done, Nil{{}}), 1n, v1, v3, v5, v6, v1, v3, v5, v6, s, o), M.Both({{u0 == 0n : Nat}}, M.Both({{u1 == 0n : Nat}}, M.Both({{u3 == 0n : Nat}}, M.Both({{u5 == 0n : Nat}}, {{u6 == 0n : Nat}})))))

def ord_turned(+f: Nat, +done: +List<Nat>, {', '.join(f'+{u}: Nat' for u in U + V)}, +s: Nat, +o: Nat, h: Or.Ord(f, done, Nil{{}}, {', '.join(U + V)}, s, o), +go: T.Le(o, 1n)) -> Turned(done, {', '.join(U + V)}, s, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
  (+hr, hf) = r7
  +w = {{List.reverse.go(&2, Nat, done, Nil{{}}) : +List<Nat>}}
  +room = {{(%Equal.sym(Nat, Tu.tally(w, Tu.Each{{}}), Nat.add(Tu.tally(done, Tu.Each{{}}), 0n), Tu.tally_turn(done, Nil{{}}, Tu.Each{{}})) : T.Le(Nat.add(_, s), 9n); @lin{{{{ d + 0 + s <= 9 ||| d + (0 + s) <= 9 :: hr ||| d := Tu.tally(done, Tu.Each{{}}) }}}}) : Or.Room(Nil{{}}, w, s, 9n)}}
  ord_turned.at(done, {', '.join(U + V)}, s, o, turned(Tu.Of{{0n}}, done, 1n, u0, h0), turned(Tu.Of{{1n}}, done, v1, u1, h1), turned(Tu.Of{{3n}}, done, v3, u3, h3), turned(Tu.Of{{5n}}, done, v5, u5, h5), turned(Tu.Of{{6n}}, done, v6, u6, h6), turned(Tu.Past{{11n}}, done, 0n, 0n, hp), (room, Tk.fuel_room(w, s, o, room, go)))

"""
def seat(k, v): return f'Or.Seat({k}, Nil{{}}, List.reverse.go(&2, Nat, done, Nil{{}}), {v}, {v})'
KS = [('Tu.Of{0n}', '1n', 'u0'), ('Tu.Of{1n}', 'v1', 'u1'), ('Tu.Of{3n}', 'v3', 'u3'), ('Tu.Of{5n}', 'v5', 'u5'), ('Tu.Of{6n}', 'v6', 'u6'), ('Tu.Past{11n}', '0n', '0n')]
at = f"def ord_turned.at(+done: +List<Nat>, {', '.join(f'+{u}: Nat' for u in U + V)}, +s: Nat, +o: Nat, " + ', '.join(f't{i}: M.Both({seat(k, v)}, {{{u} == 0n : Nat}})' for i, (k, v, u) in enumerate(KS)) + ", rf: M.Both(Or.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 9n), Or.Fuel(List.reverse.go(&2, Nat, done, Nil{}), o, 44n))) -> Turned(done, " + ', '.join(U + V) + ", s, o):\n"
at += ''.join(f'  (a{i}, b{i}) = t{i}\n' for i in range(6)) + '  ((a0, (a1, (a2, (a3, (a4, (a5, rf)))))), (b0, (b1, (b2, (b3, b4)))))\n\n'
s = s.replace('def ord_turned(', at + 'def ord_turned(', 1)

# ---- One tick ----
E_ = ['Cr.credit(l0, g0, q, ew0)', 'Cr.credit(l1, g1, q, ew1)', 'Cr.credit(l2, g2, qc, ew2)']
QDP = ', '.join('+' + n for n in names(QD))
CR3 = ', '.join(f'Cr.credit(l{i}, g{i}, {q}, ew{i})' for i, q in enumerate(('q', 'q', 'qc')))
NEXT = lambda e, clock='clock': f'Next(tm, {A(NUM)}, ew0, ew1, ew2, g0, g1, g2, {clock}, p0, sum0, lag0, {e})'
P_ = f'+p0: U32, +sum0: Nat, +lag0: Nat'
s += f"""# ---- One tick ----

def quiet_after({CTX}, {EW}, {GD}, {P_}, +clock: Nat, +f: Nat, {MX}, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +wk: Nat, {', '.join(f'+{u}: Nat' for u in U)},
  +ee0: T.Le({E_[0]}, Nat.mul(5n, q)), +ee1: T.Le({E_[1]}, Nat.mul(5n, q)), +ee2: T.Le({E_[2]}, Nat.mul(5n, qc)),
  tu: Turned(done, {', '.join(U)}, {AW()}, {NAPS()}, Or.slept(Lo.nap(O))),
  iL: Lo.In_b(L, rsI, N, q, C1, {E_[0]}, Nat.mul(r, D), lag, a, u5), iS: Lo.In_b(S, rsS, N, q, C1, {E_[1]}, Nat.mul(r, D), lag, s, u1), iC: Lo.In_b(C, rsI, N, qc, C2, {E_[2]}, Nat.mul(r, D), lag, c, u6),
  lf: Be.Left(tm, r, p), o: Lo.Out(O, rsO, r, u0, u3), m: T.Le(lag, Nat.add(top, Nat.mul(u0, N))), se: Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V), hs: T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))), hl: T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), di: Lo.Did(u0, wk, p, p0, tm)) ->
    {NEXT(f'G.close(G.Pour{{[l0, l1, l2], {W("S", "L", "C", "Nil{}", "sold", done="done")}}}, clock, False{{}})')}:
  (od, z0) = tu
  (z00, z1) = z0
  (e1, z3) = z1
  (e3, z5) = z3
  (e5, e6) = z5
  +e0 = {{z00 : {{u0 == 0n : Nat}}}}
  (Id{{a, s, c, p, tn, S, O, L, C, x, y, z, List.reverse.go(&2, Nat, done, Nil{{}}), r, lag, lagS, l0, l1, l2}}, (sold, (wk, ({{==}}, ((od,
    ((%e5 : Lo.In_b(L, rsI, N, q, C1, {E_[0]}, Nat.mul(r, D), lag, a, _); iL), ((%e1 : Lo.In_b(S, rsS, N, q, C1, {E_[1]}, Nat.mul(r, D), lag, s, _); iS), ((%e6 : Lo.In_b(C, rsI, N, qc, C2, {E_[2]}, Nat.mul(r, D), lag, c, _); iC),
      (lf, ((%e3 : Lo.Out(O, rsO, r, 0n, _); %e0 : Lo.Out(O, rsO, r, _, u3); o), (no_more(lag, top, N, (%e0 : T.Le(lag, Nat.add(top, Nat.mul(_, N))); m)), (se, (ee0, (ee1, ee2)))))))))),
    (hs, (hl, (%e0 : Lo.Did(_, wk, p, p0, tm); di))))))))

def no_more(+lag: Nat, +top: Nat, +N: Nat, +h: T.Le(lag, Nat.add(top, 0n))) -> T.Le(lag, top):
  @lin{{{{ lag <= top ||| lag <= top + 0 :: h }}}}

# The loop has ended: x is its last state.
def looped({CTX}, {EW}, {GD}, {P_}, +clock: Nat, +f: Nat, +l0: Nat, +l1: Nat, +l2: Nat,
  +ee0: T.Le({E_[0]}, Nat.mul(5n, q)), +ee1: T.Le({E_[1]}, Nat.mul(5n, q)), +ee2: T.Le({E_[2]}, Nat.mul(5n, qc)),
  st: Lo.St, em: M.Yes(Lo.empty(Lo.todo_of(st))), inv: Lo.Inv_st(tm, late, codes, t, {A(NUM)}, {CR3}, p0, sum0, lag0, f, st)) ->
    {NEXT('G.close(G.Pour{[l0, l1, l2], Lo.work_st(st)}, clock, False{})')}:
  match st:
    case Lo.St{{+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +done, Nil{{}}, +sold, +r, +lag, +lagS, +wk, {', '.join('+' + u for u in U)}}}:
      (od, i1) = inv
      (iL, i2) = i1
      (iS, i3) = i2
      (iC, i4) = i3
      (lf, i5) = i4
      (o, i6) = i5
      (m, i7) = i6
      (cold, i8) = i7
      (se, i9) = i8
      (hs, i10) = i9
      (hl, di) = i10
      quiet_after({A(CTX)}, ew0, ew1, ew2, g0, g1, g2, p0, sum0, lag0, clock, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, sold, r, lag, lagS, l0, l1, l2, wk, {', '.join(U)}, ee0, ee1, ee2,
        ord_turned(f, done, {', '.join(U)}, {AW()}, {NAPS()}, Or.slept(Lo.nap(O)), od, Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n))), iL, iS, iC, lf, o, m, se, hs, hl, di)
    case Lo.St{{+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +done, Con{{i, rest}}, +sold, +r, +lag, +lagS, +wk, {', '.join('+' + u for u in U)}}}:
      Empty.absurd({NEXT(f'G.close(G.Pour{{[l0, l1, l2], {W("S", "L", "C", "i <> rest", "sold", done="done")}}}, clock, False{{}})')}, M.clash(em))

def ended({CTX}, {EW}, {GD}, {P_}, +clock: Nat, +l0: Nat, +l1: Nat, +l2: Nat,
  +ee0: T.Le({E_[0]}, Nat.mul(5n, q)), +ee1: T.Le({E_[1]}, Nat.mul(5n, q)), +ee2: T.Le({E_[2]}, Nat.mul(5n, qc)), +w: G.Work, en: Lo.End(tm, late, codes, t, {A(NUM)}, {CR3}, p0, sum0, lag0, w)) ->
    {NEXT('G.close(G.Pour{[l0, l1, l2], w}, clock, False{})')}:
  (+f, r1) = en
  (+st, r2) = r1
  (+e, r3) = r2
  (em, inv) = r3
  %Equal.sym(G.Work, w, Lo.work_st(st), e) : {NEXT('G.close(G.Pour{[l0, l1, l2], _}, clock, False{})')}
  looped({A(CTX)}, ew0, ew1, ew2, g0, g1, g2, p0, sum0, lag0, clock, f, l0, l1, l2, ee0, ee1, ee2, st, em, inv)

"""
i0 = s.index('def quiet_after('); j0 = s.index('def no_more('); k0 = s.index('# The loop has ended')
s = s[:i0] + s[j0:k0] + s[i0:j0] + s[k0:]
open(f'{HERE}/src_bend/PyraWhole.bend', 'w').write(s)
