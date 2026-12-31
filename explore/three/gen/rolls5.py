#!/usr/bin/env python3
"""Writes model/FiveRolls.bend: a visit of a belt, the phase end, the phase conveyor outside or a way out keeps what FiveFacts.bend says of the tick."""
from facts5 import F_,N,AT,PROJ,P
from turns5 import IMP,CNT,ARGS,VARS,C,Z,TURN,law_head,K
out=[];w=out.append
w(IMP.replace('import ./FiveCook.bend as Ck\n','import ./FiveBoard.bend as P\nimport ./FiveKay.bend as Cl\nimport ./FiveCook.bend as Ck\nimport ./FiveCooks.bend as Co\nimport ./FiveEnd.bend as En5\n').replace('import ./FiveMoves','import ./FiveLink.bend as Lk\nimport ./FiveMoves').replace('import ./FiveSilica.','import ./FiveQuiet.bend as Qu\nimport ./FiveShip.bend as Sh\nimport ./FiveSilica.')+'''
# A visit of a belt, the phase end, the phase conveyor outside or a way out
# keeps what FiveFacts.bend says of the tick. Written by explore/three/gen/rolls5.py.

# ---- An empty belt stays empty ----

def is_bare(m: M.Load) -> Bool:
  match m:
    case M.Empty{}:
      True{}
    case o:
      False{}

def bare_load(+o: U32, +v: Nat, +it: M.Item, d: Dr.Due, m: M.Load, +n: {Dr.many(d) == 0n : Nat}, r: Dr.Row(o, v, 12n, it, d, m)) -> {m == M.Empty{} : M.Load}:
  match d m:
    case Dr.D0{} M.Empty{}:
      {==}
    case Dr.D1{+a} m:
      Empty.absurd({m == M.Empty{} : M.Load}, A.false_true(A.le_of_eq(1n, 0n, n)))
    case Dr.D2{+a, +b} m:
      Empty.absurd({m == M.Empty{} : M.Load}, A.false_true(A.le_of_eq(2n, 0n, n)))
    case Dr.D3{+a, +b, +c} m:
      Empty.absurd({m == M.Empty{} : M.Load}, A.false_true(A.le_of_eq(3n, 0n, n)))
    case Dr.D0{} M.One{a, p}:
      Empty.absurd({M.One{a, p} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Two{a, p, b, q}:
      Empty.absurd({M.Two{a, p, b, q} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Three{a, p, b, q, c, s}:
      Empty.absurd({M.Three{a, p, b, q, c, s} == M.Empty{} : M.Load}, r)

def bare_due(+o: U32, +v: Nat, +it: M.Item, d: Dr.Due, m: M.Load, +e: {is_bare(m) == True{} : Bool}, r: Dr.Row(o, v, 12n, it, d, m)) -> {Dr.many(d) == 0n : Nat}:
  match d m:
    case Dr.D0{} m:
      {==}
    case Dr.D1{a} M.Empty{}:
      Empty.absurd({1n == 0n : Nat}, r)
    case Dr.D2{a, b} M.Empty{}:
      Empty.absurd({2n == 0n : Nat}, r)
    case Dr.D3{a, b, c} M.Empty{}:
      Empty.absurd({3n == 0n : Nat}, r)
    case Dr.D1{a} M.One{b, p}:
      Empty.absurd({1n == 0n : Nat}, A.false_true(e))
    case Dr.D1{a} M.Two{b, p, c, q}:
      Empty.absurd({1n == 0n : Nat}, A.false_true(e))
    case Dr.D1{a} M.Three{b, p, c, q, f, s}:
      Empty.absurd({1n == 0n : Nat}, A.false_true(e))
    case Dr.D2{a, g} M.One{b, p}:
      Empty.absurd({2n == 0n : Nat}, A.false_true(e))
    case Dr.D2{a, g} M.Two{b, p, c, q}:
      Empty.absurd({2n == 0n : Nat}, A.false_true(e))
    case Dr.D2{a, g} M.Three{b, p, c, q, f, s}:
      Empty.absurd({2n == 0n : Nat}, A.false_true(e))
    case Dr.D3{a, g, h} M.One{b, p}:
      Empty.absurd({3n == 0n : Nat}, A.false_true(e))
    case Dr.D3{a, g, h} M.Two{b, p, c, q}:
      Empty.absurd({3n == 0n : Nat}, A.false_true(e))
    case Dr.D3{a, g, h} M.Three{b, p, c, q, f, s}:
      Empty.absurd({3n == 0n : Nat}, A.false_true(e))

def roll_bare(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Sh.Ship, +z: F.Z, +rest: +List<Nat>, +e: {F.s_load(Sh.strip(w, z)) == M.Empty{} : M.Load}) -> {is_bare(Sh.load_of(Sh.rolled(q, Sh.Here{t, l, b, k, w, z, rest}))) == True{} : Bool}:
  %Equal.sym(M.Load, F.s_load(Sh.strip(w, z)), M.Empty{}, e) : {is_bare(Sh.load_of(B.roll(_, F.s_nap(Sh.strip(w, z)), Fl.q_s(q), M.one(), P.parts(t, l), k, B.Lane{Sh.at(w), Some{Sh.rim(w)}, Sh.rot_of(w)}, F.work_at(b, z, rest)))) == True{} : Bool}
  {==}

def nap_of(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Sh.Ship, +z: F.Z, +rest: +List<Nat>, +s: F.Strip, +r0: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(Sh.strip(w, z)), F.s_load(Sh.strip(w, z))), +r1: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)),
  +e: {F.s_load(s) == Sh.load_of(Sh.rolled(q, Sh.Here{t, l, b, k, w, z, rest})) : M.Load}, +a: Nat, x: St.OneOf(M.Both({Dr.many(F.s_due(Sh.strip(w, z))) == 0n : Nat}, {F.s_nap(s) == a : Nat}), M.Both(T.Le(1n, Dr.many(F.s_due(Sh.strip(w, z)))), {F.s_nap(s) == 0n : Nat}))) -> St.OneOf({Dr.many(F.s_due(s)) == 0n : Nat}, {F.s_nap(s) == 0n : Nat}):
  match x:
    case Inr{(h, n)}:
      Inr{n}
    case Inl{(+n, h)}:
      Inl{bare_due(Fl.q_o(q), Fl.q_v(q), M.Silicon{}, F.s_due(s), F.s_load(s), (%Equal.sym(M.Load, F.s_load(s), Sh.load_of(Sh.rolled(q, Sh.Here{t, l, b, k, w, z, rest})), e) : {is_bare(_) == True{} : Bool}
        roll_bare(q, t, l, b, k, w, z, rest, bare_load(Fl.q_o(q), Fl.q_v(q), M.Silicon{}, F.s_due(Sh.strip(w, z)), F.s_load(Sh.strip(w, z)), n, r0))), r1)}

# What a visit leaves on a silicon belt has the belt's facts again.
def Left(+q: Fl.Gear, +w: Sh.Ship, +z: F.Z, +s: F.Strip, +sd: Nat) -> Data:
  M.Both(Fl.Lane(q, Sh.lane_of(w), s), M.Both(T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(Sh.strip(w, z))))), {Nat.add(sd, Dr.many(F.s_due(s))) == Nat.add(F.z_sold(z), Dr.many(F.s_due(Sh.strip(w, z)))) : Nat}))

def left_of(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Sh.Ship, +z: F.Z, +rest: +List<Nat>, +s: F.Strip, +sd: Nat, +la: Fl.Lane(q, Sh.lane_of(w), Sh.strip(w, z)), h: Sh.Moves(q, Sh.Here{t, l, b, k, w, z, rest}, Sh.strip(w, z), s, sd)) -> Left(q, w, z, s, sd):
  (+row, (low, (+tall, (sum, (fa, (load, nap)))))) = h
  ((row, (A.le_trans(Dr.rear(F.s_due(s)), Dr.roof(Dr.many(F.s_due(s)), 28n, 12n), 1n+Dr.roof(Dr.many(F.s_due(s)), 28n, 12n), tall, A.le_succ(Dr.roof(Dr.many(F.s_due(s)), 28n, 12n))),
    (nap_of(q, t, l, b, k, w, z, rest, s, Fl.lane_row(q, Sh.lane_of(w), Sh.strip(w, z), la), row, load, M.doze(Nat.is_lt(F.s_nap(Sh.strip(w, z)), 60n), F.s_nap(Sh.strip(w, z))), nap), Inl{low}))), (fa, sum))
''')
W=lambda i:f'Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{{{i}, rest}}))'
def FACTS(i): return f'+gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{{{i}, rest}}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{{{i}, rest}}), +runs: Ff.Runs(e, ms, z0, z)'
HEAD='e, n, z0, z, rest, ms, gear, facts, fuel, runs'
NEW=lambda i:f'Co.new_of(e, Ff.core(z), {i}, rest, F.z_done(z), {{==}}, facts)'
def law(name,i,body,doc=''):
    w(f'\n{doc}law {name}:\n{law_head()}  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{{{i}, rest}})\n  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{{{i}, rest}})\n  for +runs: Ff.Runs(e, ms, z0, z)\n  Ff.Holds(e, n, z0, {W(i)})\n\ndef {name}({HEAD}):\n  {body}\n')
pat=['q%d'%t for t in range(12)]; tp=pat[-1]
for q in reversed(pat[:-1]): tp=f'({q}, {tp})'
HS='Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e)'
w('''
def room_of(+e: Ff.Env, h: Ff.Gear(e)) -> Op.Room(Ff.e_q(e)):
  (a, (b, r)) = h
  b

def quick_of(+e: Ff.Env, h: Ff.Gear(e)) -> Cl.Fit(Ff.e_d(e)):
  (a, (b, (c, r))) = h
  c

# ---- The silicon belts ----
''')
for w_,x,i,q in (('Cee','c',6,'lc'),('Jay','j',15,'lj'),('Eye','i',16,'li')):
    S=f'F.z_{x}(z)'; SH=f'Sh.{w_}{{}}'; I=f'{i}n'
    HR=f'Sh.Here{{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), {SH}, z, rest}}'
    off='Sh.off(s)'
    hold=(f'Ho.hold_c(e, {Z}, F.z_done(z), rest, Co.fit_of(e, gear), room_of(e, gear), {HR}, s, sd, {{==}}, mo, fa, la, facts)' if x=='c' else f'Ho.hold_{x}(e, {Z}, F.z_done(z), rest, s, fa, la, facts)')
    MO=f'Sh.Moves(Ff.e_q(e), {HR}, {S}, s, sd)'
    EQ=f'{{{W(I)} == F.work_at(Ff.e_b(e), Sh.after({SH}, z, s, sd), Sh.todo_of({off}, rest)) : B.Work}}'
    w(f'''
def lane_{x}(+e: Ff.Env, {VARS}, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts({HS}, Ff.sn({C()}, done, todo))) -> Fl.Lane(Ff.e_q(e), F.{w_}{{}}, s{x}):
  {tp} = h
  {pat[K.index(q)]}

def roll_{x}_all({TURN}, {FACTS(I)}, +s: F.Strip, +sd: Nat, +eq: {EQ}, +mo: {MO}, h: Left(Ff.e_q(e), {SH}, z, s, sd)) -> Ff.Holds(e, n, z0, {W(I)}):
  (+la, (+fa, sum)) = h
  Co.add(e, n, z0, z, ms, rest, Ff.Roll{{{SH}, s, sd}}, Sh.todo_of({off}, rest), {W(I)}, eq, {hold},
    Hm.fuel_s{x}(n, {Z}, {I}, rest, s, fuel), sum, {NEW(I)}, (facts, runs))

def roll_{x}_in({TURN}, {FACTS(I)}, h: Sh.Ships(Ff.e_q(e), {HR}, {W(I)})) -> Ff.Holds(e, n, z0, {W(I)}):
  (+s, y) = h
  (+sd, y1) = y
  (+eq, mo) = y1
  roll_{x}_mo({HEAD}, s, sd, eq, mo)
'''.replace(f'\ndef roll_{x}_in(',f'''
def roll_{x}_mo({TURN}, {FACTS(I)}, +s: F.Strip, +sd: Nat, +eq: {EQ}, +mo: {MO}) -> Ff.Holds(e, n, z0, {W(I)}):
  roll_{x}_all({HEAD}, s, sd, eq, mo, left_of(Ff.e_q(e), Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), {SH}, z, rest, s, sd, lane_{x}(e, {Z}, F.z_done(z), Con{{{I}, rest}}, Co.silica(e, Ff.core(z), F.z_done(z), Con{{{I}, rest}}, facts)), mo))

def roll_{x}_in(''',1))
    law(f'turn_{x}',I,f'roll_{x}_in({HEAD}, Sh.ship_goes(Ff.e_q(e), Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), {SH}, z, rest, Co.fit_of(e, gear), lane_{x}(e, {Z}, F.z_done(z), Con{{{I}, rest}}, Co.silica(e, Ff.core(z), F.z_done(z), Con{{{I}, rest}}, facts))))')
# coal
w('''
# ---- The coal belt ----

def rest_of(+e: Ff.Env, +c: Ff.Core, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Facts(e, c, done, todo)) -> Ff.Rest(Ff.e_d(e), c, done, todo):
  (a, (b, (c1, r))) = h
  r

def kay_of(+d: Cl.Gear, '''+VARS+''', +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Rest(d, '''+C()+''', done, todo)) -> Ff.Kay(d, sk):
  (a, r) = h
  a

def coal_lane(+d: Cl.Gear, +s: F.Strip, h: Ff.Kay(d, s)) -> Cl.Lane(d, s):
  (a, b) = h
  a

def coal_nap(+g: Nat, +a: Nat, +b: Nat, +n: Nat, +x: Nat, +e: {Nat.add(g, a) == b : Nat}, -X: Data, h: St.OneOf(M.Both({b == 0n : Nat}, {n == x : Nat}), M.Both(M.Both(T.Le(1n, b), {n == 0n : Nat}), X))) -> St.OneOf({a == 0n : Nat}, {n == 0n : Nat}):
  match h:
    case Inl{(z, y)}:
      Inl{A.le_zero(a, A.le_trans(a, Nat.add(g, a), 0n, A.le_add_l(g, a), A.le_of_eq(Nat.add(g, a), 0n, Equal.trans(Nat, Nat.add(g, a), b, 0n, e, z))))}
    case Inr{(y, r)}:
      (p, q) = y
      Inr{q}

def coal_low(+d: Cl.Gear, +z: F.Z, +s0: F.Strip, +s: F.Strip, +g: Nat, h: Cl.Moves(d, z, s0, s, g)) -> {F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}:
  (row, (low, r)) = h
  low

def coal_left(+d: Cl.Gear, +z: F.Z, +s0: F.Strip, +s: F.Strip, +g: Nat, h: Cl.Moves(d, z, s0, s, g)) -> Ff.Kay(d, s):
  (row, (low, (+tall, (sum, (fits, nap))))) = h
  ((row, A.le_trans(Dr.rear(F.s_due(s)), Dr.roof(Dr.many(F.s_due(s)), 12n, 5n), 1n+Dr.roof(Dr.many(F.s_due(s)), 12n, 5n), tall, A.le_succ(Dr.roof(Dr.many(F.s_due(s)), 12n, 5n)))),
    coal_nap(g, Dr.many(F.s_due(s)), Dr.many(F.s_due(s0)), F.s_nap(s), M.doze(Nat.is_lt(F.s_nap(s0), 60n), F.s_nap(s0)), sum, St.OneOf(M.Both(T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(s0)))), Dr.Alive(F.s_due(s))), M.Both({F.s_due(s) == Dr.jam(F.s_due(s), 5n, 12n) : Dr.Due}, M.Both(T.Le(1n, Dr.many(F.s_due(s))), {Cl.takes(Cl.pour(g, z)) == False{} : Bool}))), nap))
''')
COREK='Ff.Core{'+', '.join('s' if a=='sk' else PROJ[a] for a in N)+'}'
DN='Sh.done_of(Sh.off(s), 13n, F.z_done(z))'; TD='Sh.todo_of(Sh.off(s), rest)'
HRC='Cl.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest}'
EQ=f'{{{W("13n")} == F.work_at(Ff.e_b(e), Cl.after(z, s, g), {TD}) : B.Work}}'
w(f'''
# The coal belt's new state on the core; y: what the coal went into.
def core_coal(+z: F.Z, +y: F.Z, +s: F.Strip, +dn: +List<Nat>, +e: {{Ff.core(y) == Ff.core(z) : Ff.Core}}) -> {{Ff.core(F.set_done(dn, F.set_lane(F.Kay{{}}, s, y))) == {COREK} : Ff.Core}}:
  Equal.cong(Ff.Core, Ff.Core, c => with_kay(s, c), Ff.core(y), Ff.core(z), e)

def coal_mo({TURN}, {FACTS("13n")}, +s: F.Strip, +g: Nat, +eq: {EQ}, +mo: Cl.Moves(Ff.e_d(e), z, F.z_k(z), s, g)) -> Ff.Holds(e, n, z0, {W("13n")}):
  Co.add(e, n, z0, z, ms, rest, Ff.Coal{{s, g}}, {TD}, {W("13n")}, eq,
    (%Equal.sym(Ff.Core, Ff.core(Cl.after(z, s, g)), {COREK}, core_coal(z, Cl.pour(g, z), s, {DN}, Ff.core_pour(g, z))) : Ff.Facts(e, _, {DN}, {TD})
      Ho.hold_coal(e, {Z}, F.z_done(z), rest, s, coal_left(Ff.e_d(e), z, F.z_k(z), s, g, mo), coal_low(Ff.e_d(e), z, F.z_k(z), s, g, mo), facts)),
    (%Equal.sym(Ff.Core, Ff.core(Cl.after(z, s, g)), {COREK}, core_coal(z, Cl.pour(g, z), s, {DN}, Ff.core_pour(g, z))) : Ff.Fuel(n, _, {TD})
      Hm.fuel_sk(n, {Z}, 13n, rest, s, fuel)), mo, {NEW("13n")}, (facts, runs))

def coal_in({TURN}, {FACTS("13n")}, h: Cl.Coals(Ff.e_d(e), {HRC}, {W("13n")})) -> Ff.Holds(e, n, z0, {W("13n")}):
  (+s, y) = h
  (+g, y1) = y
  (+eq, mo) = y1
  coal_mo({HEAD}, s, g, eq, mo)
'''.replace('\n# The coal belt\'s new state',f'''
def with_kay(+s: F.Strip, c: Ff.Core) -> Ff.Core:
  match c:
    case {C()}:
      {C(sk='s')}

# The coal belt's new state''',1))
law('turn_coal','13n',f'coal_in({HEAD}, Cl.coal_goes(Ff.e_d(e), Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, quick_of(e, gear), coal_lane(Ff.e_d(e), F.z_k(z), kay_of(Ff.e_d(e), {Z}, F.z_done(z), Con{{13n, rest}}, rest_of(e, Ff.core(z), F.z_done(z), Con{{13n, rest}}, facts)))))')
w('\n# ---- The empty belts and the ways out ----\n')
for q,i,f in (('B17',17,'n1'),('B18',18,'n2')):
    I=f'{i}n'; WB=f'Qu.{q}{{}}'
    law(f'turn_{i}',I,f'''Co.add(e, n, z0, z, ms, rest, Ff.Bare{{{WB}}}, Sh.todo_of(Qu.rests({WB}, z), rest), {W(I)}, Qu.bare_goes({WB}, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest),
    Ho.hold_{f}(e, {Z}, F.z_done(z), rest, Qu.dozed(F.z_{f}(z)), facts), Hm.fuel_{f}(n, {Z}, {I}, rest, Qu.dozed(F.z_{f}(z)), fuel), Unit{{}}, {NEW(I)}, (facts, runs))''')
for i in (19,20,21):
    I=f'{i}n'; WB=f'Qu.O{i}{{}}'
    law(f'turn_{i}',I,f'''Co.add(e, n, z0, z, ms, rest, Ff.Outlet{{{WB}}}, rest, {W(I)}, Qu.outlet_goes({WB}, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest),
    Ho.hold_out{i}(e, {Z}, F.z_done(z), rest, facts), Hm.fuel_plain(n, Ff.core(z), {I}, rest, fuel), Unit{{}}, {NEW(I)}, (facts, runs))''')
w('\n# ---- The phase end and the phase conveyor outside ----\n')
YS='F.k_seen(F.z_y(z))'
CORL='Ff.Core{'+', '.join('True{}' if a=='ys' else PROJ[a] for a in N)+'}'
AE='Ff.after(e, Ff.End{}, z)'; AL='Ff.after(e, Ff.Link{}, z)'
GO='En5.goes(Ff.e_l(e), z)'; SX='En5.six(Ff.e_l(e))'
law('turn_end','12n',f'''Co.add(e, n, z0, z, ms, rest, Ff.End{{}}, rest, {W("12n")}, En5.end_goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest),
    (%Equal.sym(Ff.Core, Ff.core({AE}), Ff.core(z), core_end(e, z)) : Ff.Facts(e, _, Con{{12n, F.z_done(z)}}, rest)
      Ho.hold_end(e, {Z}, F.z_done(z), rest, facts)),
    (%Equal.sym(Ff.Core, Ff.core({AE}), Ff.core(z), core_end(e, z)) : Ff.Fuel(n, _, rest)
      Hm.fuel_plain(n, Ff.core(z), 12n, rest, fuel)), Unit{{}}, {NEW("12n")}, (facts, runs))''')
i0=len(out)-1
out[i0]=f'''
def core_end(+e: Ff.Env, +z: F.Z) -> {{Ff.core({AE}) == Ff.core(z) : Ff.Core}}:
  Ff.core_eats({GO}, z)

def with_seen(c: Ff.Core) -> Ff.Core:
  match c:
    case {C()}:
      {C(ys='True{}')}

def core_link(+e: Ff.Env, +z: F.Z) -> {{Ff.core({AL}) == {CORL} : Ff.Core}}:
  Equal.cong(Ff.Core, Ff.Core, c => with_seen(c), Ff.core(Lk.filled(Lk.sends(Ff.e_b(e), z), z)), Ff.core(z), Ff.core_filled(Lk.sends(Ff.e_b(e), z), z))

def seen_of(+d: Cl.Gear, {VARS}, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Rest(d, {C()}, done, todo)) -> {{M.ones(ys) == L.count(done, 14n) : Nat}}:
  (a, (b, (c, x))) = h
  c

def not_seen(b: Bool, +n: Nat, +a: {{M.ones(b) == n : Nat}}, +z: {{n == 0n : Nat}}) -> {{b == False{{}} : Bool}}:
  match b:
    case False{{}}:
      {{==}}
    case True{{}}:
      Empty.absurd({{True{{}} == False{{}} : Bool}}, A.false_true(A.le_of_eq(1n, 0n, Equal.trans(Nat, 1n, n, 0n, a, z))))
'''+out[i0]
law('turn_link','14n',f'''Co.add(e, n, z0, z, ms, rest, Ff.Link{{}}, rest, {W("14n")}, Lk.link_beats(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, Co.warm_is(e, gear), not_seen({YS}, L.count(F.z_done(z), 14n), seen_of(Ff.e_d(e), {Z}, F.z_done(z), Con{{14n, rest}}, rest_of(e, Ff.core(z), F.z_done(z), Con{{14n, rest}}, facts)), {NEW("14n")})),
    (%Equal.sym(Ff.Core, Ff.core({AL}), {CORL}, core_link(e, z)) : Ff.Facts(e, _, Con{{14n, F.z_done(z)}}, rest)
      Ho.hold_link(e, {Z}, F.z_done(z), rest, facts)),
    (%Equal.sym(Ff.Core, Ff.core({AL}), {CORL}, core_link(e, z)) : Ff.Fuel(n, _, rest)
      Hm.fuel_plain(n, Ff.core(z), 14n, rest, fuel)), Unit{{}}, {NEW("14n")}, (facts, runs))''')
open('model/FiveRolls.bend','w').write(''.join(out))
