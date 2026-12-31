# Writes model/BlastChainFeed.bend: what a feed does to its belt in a tick, and the counts of the order.
from names import *
INLETS = [('K', 10), ('L', 11), ('S', 12), ('D', 13)]   # belt, belt behind it
UN_ = ['u0', 'u1', 'u3', 'u6', 'u7', 'u8', 'u9']; VS = ['v3', 'v6', 'v7', 'v8', 'v9']; IX = [0, 1, 3, 6, 7, 8, 9]
s = '''import Base
import ./Arith.bend as A
import ./BlastChainOrder.bend as Co
import ./BlastChainPlant.bend as Pl
import ./BlastChainSteps.bend as Cs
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

# What the outside brings to the 4x3 of BlastChainPlant.bend at the start of a tick, and what
# that does to the update order. Fr, Went and what holds for any belt are those of PyraFeed.bend.
# The inlets in order: coal, lead, sand, spore pods. Written by explore/blast/chain/gen_feed.py.

'''
def feedt(X, back, rate): i, it, fr, rot, _ = BLOCK[X]; return f'G.Feed{{Some{{{i}n}}, Game.{rot}{{}}, {back}n, {it}n, {rate}}}'
if __name__ == '__main__':
    s += f'''def feeds({', '.join(f'+c{j}: Bool' for j in range(4))}) -> +List<G.Feed>:
  [{', '.join(feedt(X, bk, f'R.Rate{{M.ones(c{j}), 0n}}') for j, (X, bk) in enumerate(INLETS))}]

'''
    ENV = '+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, ' + MIX; ENVA = args(ENV); PP = 'Cs.parts(tm, late, np, nb)'
    for X, back in INLETS:
        i, it, fr, rot, _ = BLOCK[X]; D_ = f'Game.{rot}{{}}'
        oth = [k for k in BELTS if k != X]
        OD = ', '.join(f'+{k}: On.Bt' for k in oth) + f', {XS}, +done: +List<Nat>'; OA = ', '.join(oth) + f', {args(XS)}, done'
        W = lambda b, todo: work(**{X: b, 'todo': todo})
        w0 = W('On.Bt{b, low, n}', 'todo'); w1 = W('On.Bt{Li.push(b), low, 0n}', f'M.wake(Nat.is_eq(n, 60n), {i}n, todo)')
        PF = f'{PP}, t, Some{{{i}n}}, {D_}, B.supply({back}n), {it}n'
        g = f'G.give({PF}, {w0})'; sent = f'G.sent(G.taken(_), {PF}, {w0})'
        bi = f'G.belt_in(U32.is_le(M.gap(), low) && True{{}}, Li.load({it}n, b), {it}n, 0, low)'
        BD = '+todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat'; BA = 'todo, sold, b, low, n'
        new = f'G.Belt{{Li.load({it}n, Li.push(b)), low, 0n}}'
        rnd = f'G.ripe_give(Nat.is_le(1n, level), {PF}, {w0})'
        go = lambda m, st: f'G.fill.go({m}, {PP}, t, Some{{{i}n}}, {D_}, {back}n, 1n, {it}n, {st})'
        F0 = f'G.Fill{{level, count, {w0}}}'
        endw = lambda r: f'G.Fill{{Fe.level_of({r}), Fe.count_of({r}), {W(f"Fe.belt_of({r})", f"M.wake(Fe.woke(Fe.went({r}), n), {i}n, todo)")}}}'
        mid = f'G.Fill{{Fe.level_of(r), Fe.count_of(r), {W("Fe.belt_of(r)", f"M.wake(Fe.woke(Fe.went(r), 0n), {i}n, M.wake(Nat.is_eq(n, 60n), {i}n, todo))")}}}'
        s += f'''# ---- The feed of block {i} ----

def gives_{i}.at(ok: Bool, {ENV}, {OD}, {BD}, +eo: {{Li.takes(b, low) == ok : Bool}},
  +h: {{{bi} == Li.taken_or(Li.takes(b, low), {new}) : Maybe<&2, G.Cell>}}) -> {{{g} == On.gave(ok, {w1}) : Maybe<&2, G.Work>}}:
  match ok:
    case False{{}}:
      %Equal.sym(Maybe<&2, G.Cell>, {bi}, None{{}}, (%eo : {{{bi} == Li.taken_or(_, {new}) : Maybe<&2, G.Cell>}}; h)) : {{{sent} == None{{}} : Maybe<&2, G.Work>}}
      {{==}}
    case True{{}}:
      +h2 = {{(%eo : {{{bi} == Li.taken_or(_, {new}) : Maybe<&2, G.Cell>}}; h) : {{{bi} == Some{{{new}}} : Maybe<&2, G.Cell>}}}}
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

def step_{i}(+m: Nat, {ENV}, {OD}, {BD}, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat, +eo: {{Fe.open(level, b, low) == True{{}} : Bool}}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, most),
  nx: End_{i}(m, {ENVA}, {OA}, M.wake(Nat.is_eq(n, 60n), {i}n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, most)) -> End_{i}(1n+m, {ENVA}, {OA}, {BA}, level, count, rs, most):
  (+r, eh) = nx
  (+q, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, {rnd}, Some{{{w1}}}, (%eo : {{{rnd} == On.gave(_, {w1}) : Maybe<&2, G.Work>}}; ripe_{i}(Nat.is_le(1n, level), Li.takes(b, low), {ENVA}, {OA}, {BA}, level, {{==}}, {{==}}))) :
        {{{go('m', f'G.fed(_, level, 1n, count, {w0})')} == {endw('Fe.more(r)')} : G.Fill}};
      Equal.trans(G.Fill, {go('m', f'G.Fill{{Nat.sub(level, 1n), 1n+count, {w1}}}')}, {mid}, {endw('Fe.more(r)')}, q, same_{i}(r, {ENVA}, {OA}, todo, sold, n))),
    Fe.went_on(r, rs, most, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_{i}.at(m: Nat, ok: Bool, {ENV}, {OD}, {BD}, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +eo: {{Fe.open(level, b, low) == ok : Bool}}) -> End_{i}(m, {ENVA}, {OA}, {BA}, level, count, rs, most):
  match m ok:
    case +m False{{}}:
      (Fe.Fr{{level, count, b, low, n, 0n}}, (stuck_{i}(m, {ENVA}, {OA}, {BA}, level, count, eo), ((({{==}}, ({{==}}, ({{==}}, {{==}}))), eo))))
    case 0n True{{}}:
      Empty.absurd(End_{i}(0n, {ENVA}, {OA}, {BA}, level, count, rs, most), Fe.no_room(b, low, en))
    case 1n++q True{{}}:
      +l = {{M.left(Nat.is_le(1n, level), Li.takes(b, low), eo) : M.Yes(Nat.is_le(1n, level))}}
      +tk = {{M.right(Nat.is_le(1n, level), Li.takes(b, low), eo) : M.Yes(Li.takes(b, low))}}
      +kp = {{Ta.k_push(rs, speed, most, True{{}}, okT, b, low, wt, k, Fe.and_true(Li.takes(b, low), tk)) : Ta.K(rs, Li.push(b), low, most)}}
      step_{i}(q, {ENVA}, {OA}, {BA}, level, count, rs, most, eo, l, tk, kp,
        rounds_{i}.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), {ENVA}, {OA}, M.wake(Nat.is_eq(n, 60n), {i}n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, most, kp, Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {{==}}))

'''
        W = lambda b, todo: work(**{X: b, 'todo': todo, 'done': 'Nil{}', 'sold': '0n'})
        w0 = W('On.Bt{b, low, n}', 'todo'); lev = 'Nat.add(M.ones(came), level)'; o_ = ', '.join(oth); xs = args(XS)
        go6 = f'G.fill.go(6n, {PP}, t, Some{{{i}n}}, {D_}, {back}n, 1n, {it}n, G.Fill{{{lev}, 0n, {w0}}})'
        res = lambda r, lv: f'G.Fill{{{lv}, Fe.count_of({r}), {W(f"Fe.belt_of({r})", f"M.wake(Fe.woke(Fe.went({r}), n), {i}n, todo)")}}}'
        OD2 = ', '.join(f'+{k}: On.Bt' for k in oth) + f', {XS}, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool'
        OA2 = f'{o_}, {xs}, todo, b, low, n, level, came'
        s += f'''def Filled_{i}({ENV}, {OD2}, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({{G.fill({feedt(X, back, 'R.Rate{M.ones(came), 0n}')}, {PP}, t, level, {w0}) == {res('r', 'Nat.min(Fe.level_of(r), 5n)')} : G.Fill}}, Fe.Went(rs, most, {lev}, b, low, n, r))>

def capped_{i}({ENV}, {OD2}, +rs: +List<Ta.Page>, +most: Nat, en: End_{i}(6n, {ENVA}, {o_}, {xs}, Nil{{}}, todo, 0n, b, low, n, {lev}, 0n, rs, most)) -> Filled_{i}({ENVA}, {OA2}, rs, most):
  (+r, eh) = en
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, {go6}, {res('r', 'Fe.level_of(r)')}, q) : {{G.capped(1n, _) == {res('r', 'Nat.min(Fe.level_of(r), 5n)')} : G.Fill}}; {{==}}), w))

def filled_{i}({ENV}, {OD2}, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_{i}({ENVA}, {OA2}, rs, most):
  capped_{i}({ENVA}, {OA2}, rs, most, rounds_{i}.at(6n, Fe.open({lev}, b, low), {ENVA}, {o_}, {xs}, Nil{{}}, todo, 0n, b, low, n, {lev}, 0n, rs, speed, most, okT, wt, k, {{==}}, {{==}}))

'''
    s += '''# ---- The order ----

def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{}, todo, s, 11n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 60n):
  @lin{{ r + (r + 0) + o <= 60 ||| r + s <= 11 :: h ||| o <= 1 :: go ||| r := Tu.tally(todo, Tu.Each{}) }}

'''
    add = lambda v, i, w: f'Nat.add({v}, M.ones({w}))' if v[1:] == str(i) else v
    for X, _ in INLETS:
        i = BLOCK[X][0]; hs = [f'h{j}' for j in IX]; seats = ''; UV = UN_ + VS
        for j, v in zip(IX, ['1n', '1n'] + VS):
            seats += f'(Or.one_more(woke, {i}n, Nil{{}}, todo, {v}, u{j}, {{==}}, h{j}), ' if j == i else f'(Or.none_more(Tu.Of{{{j}n}}, woke, {i}n, Nil{{}}, todo, {v}, u{j}, {{==}}, h{j}), '
        spl, pv = '', 'h'
        for j, n in enumerate(hs + ['hp']): spl += f'  ({n}, r{j}) = {pv}\n'; pv = f'r{j}'
        s += f'''def ord_woke_{i}(+woke: Bool, +todo: +List<Nat>, {', '.join(f'+{u}: Nat' for u in UV)}, +s: Nat, +o: Nat, +s2: Nat, h: Co.Ord(60n, Nil{{}}, todo, {', '.join(UV)}, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Co.Ord(60n, Nil{{}}, M.wake(woke, {i}n, todo), {', '.join(add(u, i, 'woke') for u in UV)}, s2, o):
{spl}  (hr, hf) = {pv}
  +room = {{Or.room_wake(woke, {i}n, Nil{{}}, todo, s, s2, 11n, hr, gs) : Or.Room(Nil{{}}, M.wake(woke, {i}n, todo), s2, 11n)}}
  {seats}(Or.none_more(Tu.Past{{15n}}, woke, {i}n, Nil{{}}, todo, 0n, 0n, {{==}}, hp), (room, fuel_room(M.wake(woke, {i}n, todo), s2, o, room, go))){')' * 7}

'''
    write('BlastChainFeed', s)
