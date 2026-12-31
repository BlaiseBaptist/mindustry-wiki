# Writes src_bend/SurgeOne.bend, SurgeOrder.bend and SurgeSteps.bend.
from lib import *
# ---- SurgeOne ----
s = imports('A', 'B', 'Game', 'G', 'Rs', 'M', 'Li') + '''
# The 5x3 for one surge smelter on the tick model of GenBlocks.bend.
#
#     > S S S <      >, <  conveyors: left copper (below) and lead (above), right silicon
#     N S S S >            (below) and titanium (above), in the middle the outlet
#     > S S S <      N  power node
#
# Blocks: 0 smelter, 1 to 4 the inlets' belts for copper, lead, titanium and
# silicon, 5 the outlet belt, 6 the node, 7 to 10 the belts that the supply stands
# on, 11 the sink behind the outlet. Items: 0 copper, 1 lead, 2 titanium,
# 3 silicon, 4 surge alloy. Written by explore/surge/gen/gen_steps.py and fill.py.

# ---- The state in short ----

# A belt with items of one kind: their places, the last item's place at the last visit, idle visits.
type Bt is Data:
  Bt{b: Li.Pos, low: U32, nap: Nat}

def belt(+i: Nat, x: Bt) -> G.Cell:
  match x:
    case Bt{b, low, nap}:
      G.Belt{Li.load(i, b), low, nap}

# The smelter: what it holds of the four items, the craft's progress, the turn.
type Mx is Data:
  Mx{''' + ', '.join(f'{a}: Nat' for a in AS) + ''', p: U32, tn: Nat}

def mix(x: Mx) -> G.Cell:
  match x:
    case Mx{''' + MXA + '''}:
      G.Craft{Rs.surge_smelter(), [''' + ', '.join(AS) + ''', 0n], p, tn}

def bare(nap: Nat) -> G.Cell:
  G.Belt{G.Empty{}, M.one(), nap}

'''
bd = ', '.join(f'{b}: Bt' for b in BS + ['O']) + ', ' + ', '.join(f'{x}: Nat' for x in XS)
s += f'''def cells(m: Mx, {bd}) -> +List<G.Cell>:
  [mix(m), {each(lambda i: f'belt({i - 1}n, B{i})')}, belt(4n, O), G.Still{{}}, {each(lambda i: f'bare(x{i})')}, G.Still{{}}]

def work(m: Mx, {bd}, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{{cells(m, {barg()}, {', '.join(XS)}), done, todo, sold, False{{}}, False{{}}}}

def slow() -> U32:
  18790482

# late, gain, full: the timing's craft clock. near: the smelter's neighbours in the order of the luck.
def parts(late: Bool, gain: U32, full: U32, near: +List<B.Way>) -> +List<G.Part>:
  [G.Oven{{True{{}}, late, gain, full, near}},
   {each(lambda i: f'G.Track{{slow(), False{{}}, Game.{ROT[i]}{{}}, Some{{0n}}, False{{}}}}', ',{0}   '.format(chr(10)))},
   G.Track{{slow(), False{{}}, Game.East{{}}, Some{{11n}}, False{{}}}},
   G.Fixed{{}},
   {each(lambda i: f'G.Track{{slow(), False{{}}, Game.{ROT[i]}{{}}, Some{{{i}n}}, True{{}}}}', ',{0}   '.format(chr(10)))},
   G.Sink{{4n}}]

def lane(i: Nat, front: Nat, rot: Game.Rot) -> B.Lane:
  B.Lane{{i, Some{{front}}, rot}}

# ---- What the smelter takes ----

def gave(ok: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match ok:
    case True{{}}:
      Some{{w}}
    case False{{}}:
      None{{}}

'''
loc = lambda t: t.replace('On.', '')
for i in I:
    up = {f'a{i}': f'1n+a{i}'}; P = 'parts(late, gain, full, near)'
    w0, w1 = loc(work()), loc(work(**up))
    cr = f"G.Craft{{Rs.surge_smelter(), [{', '.join(up.get(a, a) for a in AS)}, 0n], p, tn}}"
    of = f'Li.offer({i - 1}n, {P}, t, {loc(lane(i))}, {w0})'
    sent = f'G.sent(G.taken(G.guard(_, {cr})), {P}, t, Some{{0n}}, Game.{ROT[i]}{{}}, B.From{{{i}n, True{{}}, False{{}}, False{{}}, False{{}}, False{{}}}}, {i - 1}n, {w0})'
    s += f'''def offer_{i}(room: Bool, {MX}, {loc(bdec())}, {nat(XS)}, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {{Nat.is_lt(a{i}, 20n) == room : Bool}}) ->
    {{{of} == gave(room, {w1}) : Maybe<&2, G.Work>}}:
  match room:
    case True{{}}:
      %Equal.sym(Bool, Nat.is_lt(a{i}, 20n), True{{}}, e) : {{{sent} == Some{{{w1}}} : Maybe<&2, G.Work>}}
      %Equal.sym(Bool, Nat.is_lt(a{i}, 20n), True{{}}, e) : {{Some{{G.stored(G.guard(_, {cr}), False{{}}, Some{{0n}}, {w0})}} == Some{{{w1}}} : Maybe<&2, G.Work>}}
      {{==}}
    case False{{}}:
      %Equal.sym(Bool, Nat.is_lt(a{i}, 20n), False{{}}, e) : {{{sent} == None{{}} : Maybe<&2, G.Work>}}
      {{==}}

'''
write('SurgeOne', s)
# ---- SurgeOrder ----
US = {0: 'u0', 1: 'u1', 2: 'u2', 3: 'u3', 4: 'u4', 5: 'u5'}; VS = {0: '1n', 1: 'v1', 2: 'v2', 3: 'v3', 4: 'v4', 5: 'v5'}; J = range(6)
def ordt(f, done, todo, u, v, s, o): return f"Ord({f}, {done}, {todo}, {', '.join(u)}, {', '.join(v)}, {s}, {o})"
u6, v5 = [f'u{j}' for j in J], [f'v{j}' for j in range(1, 6)]
w6, z5 = [f'w{j}' for j in J], [f'z{j}' for j in range(1, 6)]
def open_ord(h='h'):
    t, pv = '', h
    for j in J: t += f'  (h{j}, r{j}) = {pv}\n'; pv = f'r{j}'
    return t + f'  (hp, r6) = {pv}\n  (hr, hf) = r6\n'
def tup(xs): return nest(xs, '')
s = imports('A', 'M', 'Oc', 'Tu', 'T') + f'''
# The update order of the 5x3 of SurgeOne.bend in counts, and what a visit does to
# them, with the lemmas of PyraOrder.bend. Written by explore/surge/gen/gen_steps.py.

# u0 to u5: visits to come of the smelter and the five belts. v1 to v5: the belts in
# the order. s: how many belts sleep. o: 1 if the outlet belt does.
def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {nat(u6 + v5)}, +s: Nat, +o: Nat) -> Data:
  {nest([f'Oc.Seat(Tu.Of{{{j}n}}, done, todo, {VS[j]}, u{j})' for j in J] + ['Oc.Seat(Tu.Past{12n}, done, todo, 0n, 0n)', 'M.Both(Oc.Room(done, todo, s, 11n), Oc.Fuel(todo, o, f))'])}

'''
gs = ', '.join(f'+g{j}: {{u{j} == Nat.add(Tu.one(Tu.Of{{{j}n}}, i), w{j}) : Nat}}' for j in J)
s += f'''def ord_go(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {nat(u6 + w6 + v5)}, +s: Nat, +o: Nat, h: {ordt('1n+f', 'done', 'Con{i, rest}', u6, v5, 's', 'o')},
  {gs}, +gp: {{0n == Tu.one(Tu.Past{{12n}}, i) : Nat}}) -> {ordt('f', 'Con{i, done}', 'rest', w6, v5, 's', 'o')}:
{open_ord()}  {tup([f'Oc.seat_go(Tu.Of{{{j}n}}, i, done, rest, {VS[j]}, u{j}, w{j}, h{j}, g{j})' for j in J] + ['Oc.seat_go(Tu.Past{12n}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {0n == Nat.add(_, 0n) : Nat}; {==}))', '(Oc.room_go(i, done, rest, s, 11n, hr), Oc.fuel_go(i, rest, o, o, f, hf, A.le_succ(o)))'])}

def ord_nap(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {nat(u6 + w6 + v5 + z5)}, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: {ordt('1n+f', 'done', 'Con{i, rest}', u6, v5, 's', 'o')},
  {gs}, +gp: {{0n == Tu.one(Tu.Past{{12n}}, i) : Nat}}, +e0: {{1n == Nat.add(Tu.one(Tu.Of{{0n}}, i), 1n) : Nat}}, {', '.join(f'+e{j}: {{v{j} == Nat.add(Tu.one(Tu.Of{{{j}n}}, i), z{j}) : Nat}}' for j in range(1, 6))},
  +gs: T.Le(s2, 1n+s), +go: T.Le(o2, 1n+o)) -> {ordt('f', 'done', 'M.swap(rest)', w6, z5, 's2', 'o2')}:
{open_ord()}  +p = {{(%gp : {{0n == Nat.add(_, 0n) : Nat}}; {{==}}) : {{0n == Nat.add(Tu.one(Tu.Past{{12n}}, i), 0n) : Nat}}}}
  {tup([f"Oc.seat_nap(Tu.Of{{{j}n}}, i, done, rest, {VS[j]}, u{j}, w{j}, {'z%d' % j if j else '1n'}, h{j}, g{j}, e{j})" for j in J] + ['Oc.seat_nap(Tu.Past{12n}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p)', '(Oc.room_nap(i, done, rest, s, s2, 11n, hr, gs), Oc.fuel_nap(i, rest, o, o2, f, hf, go))'])}

# The smelter hands an item to the outlet belt and wakes it if it slept.
def ord_give(+woke: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {nat(u6)}, +w0: Nat, {nat(v5)}, +s: Nat, +o: Nat, +s2: Nat, h: {ordt('1n+f', 'done', 'Con{0n, rest}', u6, v5, 's', 'o')}, +g0: {{u0 == 1n+w0 : Nat}}, +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(M.ones(woke), o)) ->
    {ordt('f', 'Con{0n, done}', 'M.wake(woke, 5n, rest)', ['w0', 'u1', 'u2', 'u3', 'u4', 'Nat.add(u5, M.ones(woke))'], ['v1', 'v2', 'v3', 'v4', 'Nat.add(v5, M.ones(woke))'], 's2', '0n')}:
{open_ord()}  {tup([f"Oc.none_more(Tu.Of{{{j}n}}, woke, 5n, 0n <> done, rest, {VS[j]}, {'u%d' % j if j else 'w0'}, {{==}}, Oc.seat_go(Tu.Of{{{j}n}}, 0n, done, rest, {VS[j]}, u{j}, {'u%d' % j if j else 'w0'}, h{j}, {'{==}' if j else 'g0'}))" for j in range(5)] + ['Oc.one_more(woke, 5n, 0n <> done, rest, v5, u5, {==}, Oc.seat_go(Tu.Of{5n}, 0n, done, rest, v5, u5, u5, h5, {==}))', 'Oc.none_more(Tu.Past{12n}, woke, 5n, 0n <> done, rest, 0n, 0n, {==}, Oc.seat_go(Tu.Past{12n}, 0n, done, rest, 0n, 0n, 0n, hp, {==}))',
   '(Oc.room_wake(woke, 5n, 0n <> done, rest, s, s2, 11n, Oc.room_go(0n, done, rest, s, 11n, hr), gs), Oc.fuel_wake(woke, 5n, 0n, rest, o, f, hf, go))'])}
'''
write('SurgeOrder', s)
# ---- SurgeSteps ----
old = open(f'{HERE}/PyraSteps.src').read()
quiet = old[old.index('# ---- Into the done list'):old.index('# ---- Block 1 ----')]
REST = nat(XS) + ', +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat'; RESTA = ', '.join(XS) + ', done, rest, sold'
P = 'parts(tm, late, codes)'
s = imports('A', 'B', 'Game', 'G', 'Rs', 'M', 'Be', 'Li', 'On', 'Ou', 'T') + f'''
# What each visit does to the 5x3 of SurgeOne.bend, in the short form of its state.
# Written by explore/surge/gen/gen_steps.py and fill.py.

def sides() -> +List<B.Way>:
  [B.Way{{1n, Game.West{{}}}}, B.Way{{2n, Game.West{{}}}}, B.Way{{3n, Game.East{{}}}}, B.Way{{4n, Game.East{{}}}}, B.Way{{5n, Game.East{{}}}}, B.Way{{6n, Game.West{{}}}}]

def near(+codes: +List<Nat>) -> +List<B.Way>:
  B.permute(codes, sides())

def parts(+tm: M.Timing, +late: Bool, +codes: +List<Nat>) -> +List<G.Part>:
  On.parts(late, Be.gain(tm), Be.full(tm), near(codes))

def visit({ENV}, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, {P}, i), {P}, t, i, w)

''' + quiet
for i in I + (5,):
    X = name(i); it = item(i); LN = lane(i)
    W = lambda b, **k: work(**{X: b, 'todo': 'rest', **k})
    W0 = W('On.Bt{b, low, nap}'); a2 = {a: a + 'n' for a in AS}; A2 = {a: f'c{a[1]}' for a in AS}
    WV = work(**{X: 'On.Bt{b, low, nap}', 'todo': 'rest', 'sold': 'sold2', **A2})
    WN = work(**{X: 'bt(v)', 'todo': 'rest', 'sold': 'sold2', 'done': f'{i}n <> done', **A2})
    roll = f'G.roll(Li.load({it}n, b), nap, On.slow(), M.one(), {P}, t, {LN}, {W0})'
    s += f'''# ---- Block {i} ----

# A visit whose roll is known.
def rolls_{i}({ENV}, {MX}, {bdec((X,))}, {REST}, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, {nat(A2.values())}, +sold2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of({it}n, v), {WV}}} : G.Moved}}) ->
    {{visit({ENVA}, {i}n, {W0}) == {WN} : G.Work}}:
  %Equal.sym(G.Moved, {roll}, G.Moved{{Li.cell_of({it}n, v), {WV}}}, h) : {{G.settle({i}n, _) == {WN} : G.Work}}
  bt_rest({i}n, v, {cells(**{X: 'On.Bt{b, low, nap}', **A2})}, done, rest, sold2, {it}n)

'''
    E = 'On.Bt{Li.P0{}, low, nap}'; N = 'On.Bt{Li.P0{}, M.one(), 1n+nap}'
    for nm, tf, res, lem in (('idle', 'False{}', W(N, done=f'{i}n <> done'), 'quiet'), ('sleep', 'True{}', W(N, todo='M.swap(rest)'), 'gone')):
        s += f'''def {nm}_{i}({ENV}, {MX}, {bdec((X,))}, {REST}, +low: U32, +nap: Nat, +h: {{Nat.is_lt(nap, 60n) == True{{}} : Bool}}, +g: {{Nat.is_eq(1n+nap, 60n) == {tf} : Bool}}) ->
    {{visit({ENVA}, {i}n, {W(E)}) == {res} : G.Work}}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{{}}, h) : {{G.settle({i}n, G.Moved{{G.Belt{{G.Empty{{}}, M.one(), M.doze(_, nap)}}, {W(E)}}}) == {res} : G.Work}}
  {lem}({i}n, G.Belt{{G.Empty{{}}, M.one(), 1n+nap}}, {cells(**{X: E})}, done, rest, sold, g)

'''
s += '''# ---- The supply's belts: always empty ----

def tire(+nap: Nat) -> Nat:
  M.doze(Nat.is_lt(nap, 60n), nap)

'''
for i in I:
    b = BACK[i]; X = f'x{i}'
    for nm, tf, kw, lem in (('idle', 'False{}', {'done': f'{b}n <> done', 'todo': 'rest'}, 'quiet'), ('sleep', 'True{}', {'todo': 'M.swap(rest)'}, 'gone')):
        s += f'''def {nm}_{b}({ENV}, {MX}, {bdec()}, {REST}, +g: {{Nat.is_eq(tire({X}), 60n) == {tf} : Bool}}) -> {{visit({ENVA}, {b}n, {work(todo='rest')}) == {work(**{X: f'tire({X})', **kw})} : G.Work}}:
  {lem}({b}n, On.bare(tire({X})), {cells()}, done, rest, sold, g)

'''
for b in (6, 11):
    s += f'''def still_{b}({ENV}, {MX}, {bdec()}, {REST}) -> {{visit({ENVA}, {b}n, {work(todo='rest')}) == {work(done=f'{b}n <> done', todo='rest')} : G.Work}}:
  {{==}}

'''
ready = nest([f'Nat.is_le({NEED[i]}n, a{i})' for i in I] + ['True{}'], '&&')
def conj(xs):
    r = xs[-1]
    for x in reversed(xs[:-1]): r = f'({x} && {r})'
    return r
ready = conj([f'Nat.is_le({NEED[i]}n, a{i})' for i in I] + ['True{}'])
AL = ', '.join(AS)
ALL = f'{bdec()}, {REST}'; ALLA = f'{barg()}, {RESTA}'
W_ = work(todo='rest'); NR = 'near(codes)'; NB = [f'n{i}' for i in I]
cook = lambda r, w: f'G.cook({r}, Rs.surge_smelter(), [{AL}, 0n], p, tn, Be.gain(tm), Be.full(tm), {P}, t, 0n, {NR}, {w})'
heat = lambda r, w: f'G.heat({r}, Rs.surge_smelter(), [{AL}, 0n], Be.after(tm, p), Be.full(tm), tn, {P}, t, 0n, {NR}, {w})'
RDY = f'ready(late, t, {AL})'
M2 = 'On.Mx{' + ', '.join(NB) + ', p2, tn2}'
W2 = work(O='O2', todo='todo'); WF = work(M=M2, O='O2', done='0n <> done')
s += f'''# ---- The smelter ----

# Whether it works: power (from the second tick on) and all four items.
def ready(+late: Bool, +t: B.Tick, {nat(AS)}) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && True{{}}) && {ready}

def dump_none(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +near: +List<B.Way>, {MX}, +w: G.Work) -> {{G.dump(fire, parts, t, 0n, near, G.Moved{{On.mix({mx()}), w}}) == G.Moved{{On.mix({mx()}), w}} : G.Moved}}:
  match fire:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

# Whatever cook gives, if the store of surge alloy is empty then.
def mixed({ENV}, {MX}, {ALL}, {nat(NB)}, +p2: U32, +tn2: Nat, +O2: On.Bt, +todo: +List<Nat>,
  +h: {{{cook(RDY, W_)} == G.Moved{{On.mix({M2}), {W2}}} : G.Moved}}) -> {{visit({ENVA}, 0n, {W_}) == {WF} : G.Work}}:
  %Equal.sym(G.Moved, {cook(RDY, W_)}, G.Moved{{On.mix({M2}), {W2}}}, h) : {{G.settle(0n, G.dump(B.fire_of(t), {P}, t, 0n, {NR}, _)) == {WF} : G.Work}}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), {P}, t, 0n, {NR}, G.Moved{{On.mix({M2}), {W2}}}), G.Moved{{On.mix({M2}), {W2}}}, dump_none(B.fire_of(t), {P}, t, {NR}, {', '.join(NB)}, p2, tn2, {W2})) : {{G.settle(0n, _) == {WF} : G.Work}}
  {{==}}

def mix_rest({ENV}, {MX}, {ALL}, +r: {{{RDY} == False{{}} : Bool}}) -> {{visit({ENVA}, 0n, {W_}) == {work(done='0n <> done', todo='rest')} : G.Work}}:
  mixed({ENVA}, {MXA}, {ALLA}, {MXA}, O, rest, (%Equal.sym(Bool, {RDY}, False{{}}, r) : {{{cook('_', W_)} == G.Moved{{On.mix({mx()}), {W_}}} : G.Moved}}; {{==}}))

'''
P2 = 'M.lower(Be.after(tm, p), Be.whole())'
s += f'''def mix_on({ENV}, {MX}, {ALL}, +r: {{{RDY} == True{{}} : Bool}}, +e: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == True{{}} : Bool}}) -> {{visit({ENVA}, 0n, {W_}) == {work(p=P2, done='0n <> done', todo='rest')} : G.Work}}:
  mixed({ENVA}, {MXA}, {ALLA}, {AL}, {P2}, tn, O, rest,
    (%Equal.sym(Bool, {RDY}, True{{}}, r) : {{{cook('_', W_)} == G.Moved{{On.mix({mx(p=P2)}), {W_}}} : G.Moved}};
     %Equal.sym(Bool, U32.is_lt(Be.after(tm, p), Be.full(tm)), True{{}}, e) : {{{heat('_', W_)} == G.Moved{{On.mix({mx(p=P2)}), {W_}}} : G.Moved}}; {{==}}))

# ---- The end of a craft ----

'''
EMP = 'On.Bt{Li.P0{}, M.one(), on}'; ONE = 'On.Bt{Li.P1{0}, M.one(), 0n}'; WK = 'M.wake(Nat.is_eq(on, 60n), 5n, rest)'
WE = work(O=EMP, todo='rest'); GOT = work(O=ONE, todo=WK)
CE = cells(O=EMP); SCAN = f'G.scan({NR}, tn, {P}, {CE}, B.plain(0n), G.only(4n, None{{}}))'
bpos = ', '.join(f'+b{i}: Li.Pos, +l{i}: U32, +n{i}: Nat' for i in I); bopen = {f'B{i}': f'On.Bt{{b{i}, l{i}, n{i}}}' for i in I}
EV = lambda c: f'Ou.Every({P}, {c}, B.plain(0n), G.only(4n, None{{}}), 5n, Game.East{{}}, 4n, sides())'
PO = 'M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())'
MO = 'On.Mx{' + ', '.join(f'Nat.sub(a{i}, {NEED[i]}n)' for i in I) + f', {PO}, 1n+k}}'
B4 = ', '.join(f'+B{i}: On.Bt' for i in I); B4A = ', '.join(BS)
OUTS = f'{B4}, +on: Nat, {REST}'; OUTSA = f'{B4A}, on, {RESTA}'
RES = f'{{visit({ENVA}, 0n, {WE}) == {work(M=MO, O=ONE, done="0n <> done", todo=WK)} : G.Work}}'
OV = f'Over({ENVA}, {MXA}, {OUTSA})'
s += f'''def asks({ENV}, {MX}, {bpos}, +on: Nat, {nat(XS)}) -> {EV(cells(O=EMP, **bopen))}:
  ({{==}}, ({{==}}, ({{==}}, ({{==}}, (({{==}}, {{==}}), ({{==}}, Unit{{}}))))))

def asks_all({ENV}, {MX}, {', '.join(f'{b}: On.Bt' for b in BS)}, +on: Nat, {nat(XS)}) -> {EV(CE)}:
  match {' '.join(BS)}:
    case {' '.join(f'On.Bt{{+b{i}, +l{i}, +n{i}}}' for i in I)}:
      asks({ENVA}, {MXA}, {each(lambda i: f'b{i}, l{i}, n{i}')}, on, {', '.join(XS)})

def mix_over.at({ENV}, {MX}, {OUTS}, +r: {{{RDY} == True{{}} : Bool}}, +e: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{{}} : Bool}}, +k: Nat, +h: {{{SCAN} == Some{{G.Found{{k, 5n, Game.East{{}}, 4n}}}} : Maybe<&2, G.Found>}}) -> {RES}:
  mixed({ENVA}, {MXA}, {B4A}, {EMP}, {RESTA}, {', '.join(f'Nat.sub(a{i}, {NEED[i]}n)' for i in I)}, {PO}, 1n+k, {ONE}, {WK},
    (%Equal.sym(Bool, {RDY}, True{{}}, r) : {{{cook('_', WE)} == G.Moved{{On.mix({MO}), {GOT}}} : G.Moved}};
     %Equal.sym(Bool, U32.is_lt(Be.after(tm, p), Be.full(tm)), False{{}}, e) : {{{heat('_', WE)} == G.Moved{{On.mix({MO}), {GOT}}} : G.Moved}};
     %Equal.sym(Maybe<&2, G.Found>, {SCAN}, Some{{G.Found{{k, 5n, Game.East{{}}, 4n}}}}, h) :
       {{G.crafted(G.emit(_, {P}, t, B.plain(0n), {WE}), Rs.surge_smelter(), [{', '.join(f'Nat.sub(a{i}, {NEED[i]}n)' for i in I)}, 0n], {PO}, tn, {WE}) == G.Moved{{On.mix({MO}), {GOT}}} : G.Moved}};
     {{==}}))

def Over({ENV}, {MX}, {OUTS}) -> Data:
  Sigma<&2, &2, Nat, k => {RES}>

def mix_over.go({ENV}, {MX}, {OUTS}, +r: {{{RDY} == True{{}} : Bool}}, +e: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{{}} : Bool}}, f: Ou.Finds({SCAN}, 5n, Game.East{{}}, 4n)) -> {OV}:
  (+k, +h) = f
  (k, mix_over.at({ENVA}, {MXA}, {OUTSA}, r, e, k, h))

# The craft's end: the item goes to the outlet belt in every order of the neighbours.
def mix_over({ENV}, {MX}, {OUTS}, +r: {{{RDY} == True{{}} : Bool}}, +e: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{{}} : Bool}}) -> {OV}:
  mix_over.go({ENVA}, {MXA}, {OUTSA}, r, e,
    Ou.scan_finds(codes, sides(), tn, {P}, {CE}, B.plain(0n), G.only(4n, None{{}}), 5n, Game.East{{}}, 4n, asks_all({ENVA}, {MXA}, {B4A}, on, {', '.join(XS)}), {{==}}))
'''
write('SurgeSteps', s)
