# Writes explore/blast/src_bend/BlastFeed.bend: what a feed does to its belt in a tick, and the counts of the order.
import os
HERE = os.path.dirname(os.path.abspath(__file__))
s = '''import Base
import ./Arith.bend as A
import ./BlastOne.bend as Bl
import ./BlastOrder.bend as Bo
import ./BlastSteps.bend as Se
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraFeed.bend as Fe
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# What the outside brings to the 4x2 of BlastOne.bend at the start of a tick, and
# what that does to the update order. Fr, Went and what holds for any belt are
# those of PyraFeed.bend. Written by explore/blast/gen_feed.py and fill.py.

def feeds(+c0: Bool, +c1: Bool) -> +List<G.Feed>:
  [G.Feed{Some{1n}, Game.East{}, 5n, 0n, R.Rate{M.ones(c0), 0n}}, G.Feed{Some{2n}, Game.East{}, 6n, 2n, R.Rate{M.ones(c1), 0n}}]

'''
MX = 'Bl.Mx{s, c, p, tn}'
ENV = '+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat'
ENVA = 'tm, late, codes, t, s, c, p, tn'
FEEDB = (('S', 1, 0, 5, 'c0'), ('C', 2, 2, 6, 'c1'))
for X, i, it, back, cc in FEEDB:
    oth = [k for k in 'SCO' if k != X]
    OD = ', '.join(f'+{k}: On.Bt' for k in oth) + ', +x: Nat, +y: Nat, +done: +List<Nat>'; OA = ', '.join(oth) + ', x, y, done'
    W = lambda b, todo: f'Bl.work({MX}, {", ".join(b if k == X else k for k in "SCO")}, x, y, done, {todo}, sold)'
    w0 = W('On.Bt{b, low, n}', 'todo'); w1 = W('On.Bt{Li.push(b), low, 0n}', f'M.wake(Nat.is_eq(n, 60n), {i}n, todo)')
    PF = f'Se.parts(tm, late, codes), t, Some{{{i}n}}, Game.East{{}}, B.supply({back}n), {it}n'
    g = f'G.give({PF}, {w0})'; sent = f'G.sent(G.taken(_), {PF}, {w0})'
    bi = f'G.belt_in(U32.is_le(M.gap(), low) && True{{}}, Li.load({it}n, b), {it}n, 0, low)'
    BD = '+todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat'; BA = 'todo, sold, b, low, n'
    new = f'G.Belt{{Li.load({it}n, Li.push(b)), low, 0n}}'
    rnd = f'G.ripe_give(Nat.is_le(1n, level), {PF}, {w0})'
    go = lambda m, st: f'G.fill.go({m}, Se.parts(tm, late, codes), t, Some{{{i}n}}, Game.East{{}}, {back}n, 1n, {it}n, {st})'
    F0 = f'G.Fill{{level, count, {w0}}}'
    FR = lambda lv, r, b, n: f'G.Fill{{{lv}, Fe.count_of({r}), {W(b, n)}}}'
    endw = lambda r: f'G.Fill{{Fe.level_of({r}), Fe.count_of({r}), {W(f"Fe.belt_of({r})", f"M.wake(Fe.woke(Fe.went({r}), n), {i}n, todo)")}}}'
    mid = f'G.Fill{{Fe.level_of(r), Fe.count_of(r), {W("Fe.belt_of(r)", f"M.wake(Fe.woke(Fe.went(r), 0n), {i}n, M.wake(Nat.is_eq(n, 60n), {i}n, todo))")}}}'
    s += f'''# ---- The feed of block {i} ----

def gives_{i}.at(ok: Bool, {ENV}, {OD}, {BD}, +e: {{Li.takes(b, low) == ok : Bool}},
  +h: {{{bi} == Li.taken_or(Li.takes(b, low), {new}) : Maybe<&2, G.Cell>}}) -> {{{g} == On.gave(ok, {w1}) : Maybe<&2, G.Work>}}:
  match ok:
    case False{{}}:
      %Equal.sym(Maybe<&2, G.Cell>, {bi}, None{{}}, (%e : {{{bi} == Li.taken_or(_, {new}) : Maybe<&2, G.Cell>}}; h)) : {{{sent} == None{{}} : Maybe<&2, G.Work>}}
      {{==}}
    case True{{}}:
      +h2 = {{(%e : {{{bi} == Li.taken_or(_, {new}) : Maybe<&2, G.Cell>}}; h) : {{{bi} == Some{{{new}}} : Maybe<&2, G.Cell>}}}}
      %Equal.sym(Maybe<&2, G.Cell>, {bi}, Some{{{new}}}, h2) : {{{sent} == Some{{{w1}}} : Maybe<&2, G.Work>}}
      %Equal.sym(Maybe<&2, G.Cell>, {bi}, Some{{{new}}}, h2) : {{Some{{G.stored(_, Nat.is_eq(n, 60n), Some{{{i}n}}, {w0})}} == Some{{{w1}}} : Maybe<&2, G.Work>}}
      {{==}}

def ripe_{i}(lv: Bool, ok: Bool, {ENV}, {OD}, {BD}, +level: Nat, +e1: {{Nat.is_le(1n, level) == lv : Bool}}, +e2: {{Li.takes(b, low) == ok : Bool}}) -> {{{rnd} == On.gave(lv && ok, {w1}) : Maybe<&2, G.Work>}}:
  match lv:
    case False{{}}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{{}}, e1) : {{G.ripe_give(_, {PF}, {w0}) == None{{}} : Maybe<&2, G.Work>}}
      {{==}}
    case True{{}}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{{}}, e1) : {{G.ripe_give(_, {PF}, {w0}) == On.gave(ok, {w1}) : Maybe<&2, G.Work>}}
      gives_{i}.at(ok, {ENVA}, {OA}, {BA}, e2, Li.enter(b, {it}n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_{i}(m: Nat, {ENV}, {OD}, {BD}, +level: Nat, +count: Nat, +h: {{Fe.open(level, b, low) == False{{}} : Bool}}) -> {{{go('m', F0)} == {F0} : G.Fill}}:
  match m:
    case 0n:
      {{==}}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, {rnd}, None{{}}, (%h : {{{rnd} == On.gave(_, {w1}) : Maybe<&2, G.Work>}}; ripe_{i}(Nat.is_le(1n, level), Li.takes(b, low), {ENVA}, {OA}, {BA}, level, {{==}}, {{==}}))) :
        {{{go('q', f'G.fed(_, level, 1n, count, {w0})')} == {F0} : G.Fill}}
      stuck_{i}(q, {ENVA}, {OA}, {BA}, level, count, h)

def same_{i}(r: Fe.Fr, {ENV}, {OD}, +todo: +List<Nat>, +sold: Nat, +n: Nat) -> {{{mid} == {endw('Fe.more(r)')} : G.Fill}}:
  match r:
    case Fe.Fr{{+lv, +count, +b2, +low2, +n2, +k}}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), {i}n, M.wake(Nat.is_eq(n, 60n), {i}n, todo)), M.wake(Nat.is_eq(n, 60n), {i}n, todo), Fe.wakes(k, n, {i}n, todo)) :
        {{G.Fill{{lv, count, {W('On.Bt{b2, low2, n2}', '_')}}} == G.Fill{{lv, count, {W('On.Bt{b2, low2, n2}', f'M.wake(Nat.is_eq(n, 60n), {i}n, todo)')}}} : G.Fill}}
      {{==}}

def End_{i}(+m: Nat, {ENV}, {OD}, {BD}, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({{{go('m', F0)} == {endw('r')} : G.Fill}}, Fe.Went(rs, most, level, b, low, n, r))>

def step_{i}(+m: Nat, {ENV}, {OD}, {BD}, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat, +e: {{Fe.open(level, b, low) == True{{}} : Bool}}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, most),
  nx: End_{i}(m, {ENVA}, {OA}, M.wake(Nat.is_eq(n, 60n), {i}n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, most)) -> End_{i}(1n+m, {ENVA}, {OA}, {BA}, level, count, rs, most):
  (+r, eh) = nx
  (+q, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, {rnd}, Some{{{w1}}}, (%e : {{{rnd} == On.gave(_, {w1}) : Maybe<&2, G.Work>}}; ripe_{i}(Nat.is_le(1n, level), Li.takes(b, low), {ENVA}, {OA}, {BA}, level, {{==}}, {{==}}))) :
        {{{go('m', f'G.fed(_, level, 1n, count, {w0})')} == {endw('Fe.more(r)')} : G.Fill}};
      Equal.trans(G.Fill, {go('m', f'G.Fill{{Nat.sub(level, 1n), 1n+count, {w1}}}')}, {mid}, {endw('Fe.more(r)')}, q, same_{i}(r, {ENVA}, {OA}, todo, sold, n))),
    Fe.went_on(r, rs, most, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_{i}.at(m: Nat, ok: Bool, {ENV}, {OD}, {BD}, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +e: {{Fe.open(level, b, low) == ok : Bool}}) -> End_{i}(m, {ENVA}, {OA}, {BA}, level, count, rs, most):
  match m ok:
    case +m False{{}}:
      (Fe.Fr{{level, count, b, low, n, 0n}}, (stuck_{i}(m, {ENVA}, {OA}, {BA}, level, count, e), ((({{==}}, ({{==}}, ({{==}}, {{==}}))), e))))
    case 0n True{{}}:
      Empty.absurd(End_{i}(0n, {ENVA}, {OA}, {BA}, level, count, rs, most), Fe.no_room(b, low, en))
    case 1n++q True{{}}:
      +l = {{M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}}
      +tk = {{M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}}
      +kp = {{Ta.k_push(rs, speed, most, True{{}}, okT, b, low, wt, k, Fe.and_true(Li.takes(b, low), tk)) : Ta.K(rs, Li.push(b), low, most)}}
      step_{i}(q, {ENVA}, {OA}, {BA}, level, count, rs, most, e, l, tk, kp,
        rounds_{i}.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), {ENVA}, {OA}, M.wake(Nat.is_eq(n, 60n), {i}n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, most, kp, Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {{==}}))

'''
    # one whole feed
    W = lambda b, todo: f'Bl.work({MX}, {", ".join(b if k == X else k for k in "SCO")}, x, y, Nil{{}}, {todo}, 0n)'
    w0 = W('On.Bt{b, low, n}', 'todo'); lev = 'Nat.add(M.ones(came), level)'; o_ = ', '.join(oth)
    go6 = f'G.fill.go(6n, Se.parts(tm, late, codes), t, Some{{{i}n}}, Game.East{{}}, {back}n, 1n, {it}n, G.Fill{{{lev}, 0n, {w0}}})'
    res = lambda r, lv: f'G.Fill{{{lv}, Fe.count_of({r}), {W(f"Fe.belt_of({r})", f"M.wake(Fe.woke(Fe.went({r}), n), {i}n, todo)")}}}'
    OD2 = ', '.join(f'+{k}: On.Bt' for k in oth) + ', +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool'
    OA2 = f'{o_}, x, y, todo, b, low, n, level, came'
    s += f'''def Filled_{i}({ENV}, {OD2}, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({{G.fill(G.Feed{{Some{{{i}n}}, Game.East{{}}, {back}n, {it}n, R.Rate{{M.ones(came), 0n}}}}, Se.parts(tm, late, codes), t, level, {w0}) == {res('r', 'Nat.min(Fe.level_of(r), 5n)')} : G.Fill}}, Fe.Went(rs, most, {lev}, b, low, n, r))>

def capped_{i}({ENV}, {OD2}, +rs: +List<Ta.Page>, +most: Nat, e: End_{i}(6n, {ENVA}, {o_}, x, y, Nil{{}}, todo, 0n, b, low, n, {lev}, 0n, rs, most)) -> Filled_{i}({ENVA}, {OA2}, rs, most):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, {go6}, {res('r', 'Fe.level_of(r)')}, q) : {{G.capped(1n, _) == {res('r', 'Nat.min(Fe.level_of(r), 5n)')} : G.Fill}}; {{==}}), w))

def filled_{i}({ENV}, {OD2}, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_{i}({ENVA}, {OA2}, rs, most):
  capped_{i}({ENVA}, {OA2}, rs, most, rounds_{i}.at(6n, Fe.open({lev}, b, low), {ENVA}, {o_}, x, y, Nil{{}}, todo, 0n, b, low, n, {lev}, 0n, rs, speed, most, okT, wt, k, {{==}}, {{==}}))

'''
U = ['u0', 'u1', 'u2', 'u3']; V = ['v1', 'v2', 'v3']
add = lambda v, i, w: f'Nat.add({v}, M.ones({w}))' if v[1:] == str(i) else v
s += '''# ---- The order ----

def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{}, todo, s, 6n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 32n):
  @lin{{ r + (r + 0) + o <= 32 ||| r + s <= 6 :: h ||| o <= 1 :: go ||| r := Tu.tally(todo, Tu.Each{}) }}

'''
for X, i, *_ in FEEDB:
    seats = ''
    for n, v in enumerate(['1n'] + V):
        seats += f'(Or.one_more(woke, {i}n, Nil{{}}, todo, {v}, u{n}, {{==}}, h{n}), ' if n == i else f'(Or.none_more(Tu.Of{{{n}n}}, woke, {i}n, Nil{{}}, todo, {v}, u{n}, {{==}}, h{n}), '
    s += f'''def ord_woke_{i}(+woke: Bool, +todo: +List<Nat>, {', '.join(f'+{u}: Nat' for u in U + V)}, +s: Nat, +o: Nat, +s2: Nat, h: Bo.Ord(32n, Nil{{}}, todo, {', '.join(U + V)}, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Bo.Ord(32n, Nil{{}}, M.wake(woke, {i}n, todo), {', '.join(add(u, i, 'woke') for u in U + V)}, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
  (hr, hf) = r7
  +room = {{Or.room_wake(woke, {i}n, Nil{{}}, todo, s, s2, 6n, hr, gs) : Or.Room(Nil{{}}, M.wake(woke, {i}n, todo), s2, 6n)}}
  {seats}(Or.none_more(Tu.Past{{8n}}, woke, {i}n, Nil{{}}, todo, 0n, 0n, {{==}}, hp), (room, fuel_room(M.wake(woke, {i}n, todo), s2, o, room, go)))))))

'''
open(f'{HERE}/src_bend/BlastFeed.bend', 'w').write(s)
