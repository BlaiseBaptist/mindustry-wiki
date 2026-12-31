# Writes src_bend/SurgePairFeed.bend and src_bend/SurgePairTick.bend: what a feed brings to its belt in a tick of
# the 6x4 with two smelters, and the order of the updates after it. Takes over the text of gen_feed.py.
import sys
from pairlib import *
M2X = mx('0') + ', ' + mx('1'); PENV = ENV + MX
FENV, FENVA = dec(PENV), arg(PENV); NPA = arg(NP)
BE = [(X, BLK[X], STK0[X] if 'STK0' in globals() else LET.index(X), ROT[X], BACK[X]) for X in LET]
def feed(X, c): return f'G.Feed{{Some{{{BLK[X]}n}}, Game.{ROT[X]}{{}}, {BACK[X]}n, {LET.index(X)}n, R.Rate{{M.ones({c}), 0n}}}}'
PP = 'Pa.parts(tm, late, ca, cb)'
GENF = 'Fr woke open Went push_count and_true sub_none level_one more went_on level_of count_of belt_of went wakes more_belt no_room room_more'.split()
if __name__ == '__main__':
    gf = open(f'{HERE}/gen_feed.py').read()          # its text for one feed, without writing its files
    ns = {'__file__': f'{HERE}/gen_feed.py', '__name__': 'gen_feed'}
    exec(gf[:gf.index('import textwrap')], ns)
    fb = ns['body'].replace('Se.parts(tm, late, codes)', PP)
    s = ''
    for X, i, it, rot, back in BE:
        oth = [k for k in LET + 'O' if k != X]
        OD = ', '.join(f'+{k}: On.Bt' for k in oth) + ', ' + dec(NP) + ', +done: +List<Nat>'; OA = f"{', '.join(oth)}, {NPA}, done"
        W = lambda b, todo: f"Pa.work({M2X}, {', '.join(b if k == X else k for k in LET + 'O')}, {NPA}, done, {todo}, sold)"
        w0 = W('On.Bt{b, low, n}', 'todo'); w1 = W('On.Bt{Li.push(b), low, 0n}', f'M.wake(Nat.is_eq(n, 60n), {i}n, todo)')
        PF = f'{PP}, t, Some{{{i}n}}, Game.{rot}{{}}, B.supply({back}n), {it}n'
        g = f'G.give({PF}, {w0})'; sent = f'G.sent(G.taken(_), {PF}, {w0})'
        bi = f'G.belt_in(U32.is_le(M.gap(), low) && True{{}}, Li.load({it}n, b), {it}n, 0, low)'
        BD = '+todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat'; BA = 'todo, sold, b, low, n'
        new = f'G.Belt{{Li.load({it}n, Li.push(b)), low, 0n}}'
        rnd = f'G.ripe_give(Nat.is_le(1n, level), {PF}, {w0})'
        go = lambda m, st: f'G.fill.go({m}, {PP}, t, Some{{{i}n}}, Game.{rot}{{}}, {back}n, 1n, {it}n, {st})'
        d = dict(globals(), i=i, it=it, rot=rot, back=back, OD=OD, OA=OA, W=W, w0=w0, w1=w1, PF=PF, g=g, sent=sent, bi=bi, BD=BD, BA=BA, new=new, rnd=rnd, go=go, F0=f'G.Fill{{level, count, {w0}}}', s='', ENV=FENV, ENVA=FENVA)
        exec(fb.replace("    s += f'''", "s += f'''", 1), d); s += d['s']
    for n in GENF: s = re.sub(r'(?<![\w.])' + n + r'(?=[({])', 'Fe.' + n, s)
    s = re.sub(r': Fr\b', ': Fe.Fr', s).replace('&2, Fr, r', '&2, Fe.Fr, r')
    write('SurgePairFeed', '''
# What the outside brings to the 6x4 with two smelters (SurgePair.bend) at the start of a
# tick. The laws that hold for any belt are in SurgeFeed.bend.
# Written by explore/surge/gen/gen_pairfeed.py and fill.py.''', s)
    # ---- SurgePairTick ----
    s = f'''def feeds({', '.join(f'+c{q}: Bool' for q in range(4))}) -> +List<G.Feed>:
  [{', '.join(feed(X, f'c{q}') for q, X in enumerate(LET))}]

'''
    for X, i, it, rot, back in BE:
        oth = [k for k in LET + 'O' if k != X]
        W = lambda b, todo: f"Pa.work({M2X}, {', '.join(b if k == X else k for k in LET + 'O')}, {NPA}, Nil{{}}, {todo}, 0n)"
        w0 = W('On.Bt{b, low, n}', 'todo')
        go = f'G.fill.go(6n, {PP}, t, Some{{{i}n}}, Game.{rot}{{}}, {back}n, 1n, {it}n, G.Fill{{Nat.add(M.ones(came), level), 0n, {w0}}})'
        res = lambda r, lv: f'G.Fill{{{lv}, Fe.count_of({r}), {W(f"Fe.belt_of({r})", f"M.wake(Fe.woke(Fe.went({r}), n), {i}n, todo)")}}}'
        ox = f"{', '.join(oth)}, {NPA}"
        OD = ', '.join(f'+{k}: On.Bt' for k in oth) + ', ' + dec(NP) + ', +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool'; OA = f'{ox}, todo, b, low, n, level, came'
        end = f'{FENVA}, {ox}, Nil{{}}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n'
        s += f'''def Filled_{i}({FENV}, {OD}, +rs: {PG}, +step: Nat, +w: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({{G.fill({feed(X, 'came')}, {PP}, t, level, {w0}) == {res('r', 'Nat.min(Fe.level_of(r), 5n)')} : G.Fill}}, Fe.Went(rs, step, w, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_{i}({FENV}, {OD}, +rs: {PG}, +step: Nat, +w: Nat, e: Pf.End_{i}(6n, {end}, rs, step, w)) -> Filled_{i}({FENVA}, {OA}, rs, step, w):
  (+r, eh) = e
  (+q, h) = eh
  (r, ((%Equal.sym(G.Fill, {go}, {res('r', 'Fe.level_of(r)')}, q) : {{G.capped(1n, _) == {res('r', 'Nat.min(Fe.level_of(r), 5n)')} : G.Fill}}; {{==}}), h))

def filled_{i}({FENV}, {OD}, +rs: {PG}, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +w: Nat, +k: Ta.K(rs, b, low, w)) -> Filled_{i}({FENVA}, {OA}, rs, step, w):
  capped_{i}({FENVA}, {OA}, rs, step, w, Pf.rounds_{i}.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), {end}, rs, speed, most, okT, step, sf, w, k, {{==}}, {{==}}))

'''
    s += '''def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{}, todo, s, 17n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 68n):
  @lin{{ r + (r + 0) + o <= 68 ||| r + s <= 17 :: h ||| o <= 1 :: go ||| r := Tu.tally(todo, Tu.Each{}) }}

'''
    V = ['v' + X.lower() for X in LET + 'O']
    KS = [(0, '1n', 'ua'), (1, '1n', 'ub')] + [(BLK[X], 'v' + X.lower(), 'u' + X.lower()) for X in LET + 'O']; HS = ['h' + k[2][1] for k in KS]
    for X, i, *_ in BE:
        x = X.lower(); addn = lambda v: f'Nat.add({v}, M.ones(woke))' if v in ('v' + x, 'u' + x) else v
        seats = ''.join(f'(Or.one_more(woke, {i}n, Nil{{}}, todo, {v}, {u}, {{==}}, {h}), ' if n == i else f'(Or.none_more(Tu.Of{{{n}n}}, woke, {i}n, Nil{{}}, todo, {v}, {u}, {{==}}, {h}), ' for (n, v, u), h in zip(KS, HS))
        opn, pv = '', 'h'
        for q, h in enumerate(HS): opn += f'  ({h}, r{q}) = {pv}\n'; pv = f'r{q}'
        s += f'''def ord_woke_{i}(+woke: Bool, +todo: +List<Nat>, {', '.join(f'+{u}: Nat' for u in UN + V)}, +s: Nat, +o: Nat, +s2: Nat, h: Od.Ord(68n, Nil{{}}, todo, {', '.join(UN + V)}, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Od.Ord(68n, Nil{{}}, M.wake(woke, {i}n, todo), {', '.join(addn(u) for u in UN + V)}, s2, o):
{opn}  (hp, rz) = {pv}
  (hr, hf) = rz
  +room = {{Or.room_wake(woke, {i}n, Nil{{}}, todo, s, s2, 17n, hr, gs) : Or.Room(Nil{{}}, M.wake(woke, {i}n, todo), s2, 17n)}}
  {seats}(Or.none_more(Tu.Past{{17n}}, woke, {i}n, Nil{{}}, todo, 0n, 0n, {{==}}, hp), (room, fuel_room(M.wake(woke, {i}n, todo), s2, o, room, go))){')' * 7}

'''
    write('SurgePairTick', '''
# A tick of the 6x4 with two smelters begins: each feed as a whole, and the order after it.
# Written by explore/surge/gen/gen_pairfeed.py and fill.py.''', s, extra={'Pf': 'SurgePairFeed'})
