# Made from explore/pyratite (claude/bend2-pyratite 1697f3a6) by port_tick.py.
# Writes explore/phase/src_bend/WeaverTick.bend: one whole tick of the 4x2.
import os, re
HERE = os.path.dirname(os.path.abspath(__file__))
loop = open(f'{HERE}/src_bend/WeaverLoop.bend').read()
sig = re.search(r'^def loop\(f: Nat, (.*?), x: St, \+inv:', loop, re.S | re.M).group(1)
def names(d): return re.findall(r'(?:^|, )\+?(\w+):', d)
i = sig.index('+E0: Nat'); j = sig.index('+mI: Nat')
CTX = sig[:i].rstrip(', '); MID = sig[i:j].rstrip(', '); FACTS = sig[j:]
k = FACTS.index('+fE0'); l = FACTS.index('+f5I'); FE = FACTS[k:l].rstrip(', '); FACTS2 = (FACTS[:k] + FACTS[l:]).rstrip(', ')
LOOPN = names(sig)
CTXA = ', '.join(names(CTX)); FACTSA = ', '.join(names(FACTS2))
BE = [('L', 2, 0, 'East', 5, 'I', 'q', 'C1', 'On.quick()', 'a'), ('S', 1, 1, 'East', 6, 'S', 'qc', 'C2', 'On.slow()', 's')]
def feed(i, it, rot, back, c): return f'G.Feed{{Some{{{i}n}}, Game.{rot}{{}}, {back}n, {it}n, R.Rate{{M.ones({c}), 0n}}}}'
s = '''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraCredit.bend as Cr
import ./WeaverFeed.bend as Fe
import ./WeaverFill.bend as Fi
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./WeaverLoop.bend as Lo
import ./WeaverOne.bend as On
import ./WeaverOrder.bend as Or
import ./WeaverSteps.bend as Se
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./WeaverStep.bend as St
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# One whole tick of the 4x2 of WeaverOne.bend keeps the invariant: the supply, the
# update loop, and the order for the next tick.
# Written by explore/phase/gen_tick.py and fill.py.

def feeds(+c0: Bool, +c1: Bool) -> +List<G.Feed>:
  [''' + ', '.join(feed(b[1], b[2], b[3], b[4], f'c{b[2]}') for b in BE) + ''']

'''
ENV = '+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +p: U32, +tn: Nat'; ENVA = 'tm, late, codes, t, a, s, p, tn'
# ---- Each feed ----
for X, i, it, rot, back, T_, q, C, sp, hold in BE:
    oth = [k for k in 'SOL' if k != X]
    W = lambda b, todo: f'On.work(On.Mx{{a, s, p, tn}}, {", ".join(b if k == X else k for k in "SOL")}, x, y, Nil{{}}, {todo}, 0n)'
    w0 = W('On.Bt{b, low, n}', 'todo')
    go = f'G.fill.go(6n, Se.parts(tm, late, codes), t, Some{{{i}n}}, Game.{rot}{{}}, {back}n, 1n, {it}n, G.Fill{{Nat.add(M.ones(came), level), 0n, {w0}}})'
    res = lambda r, lv: f'G.Fill{{{lv}, Fe.count_of({r}), {W(f"Fe.belt_of({r})", f"M.wake(Fe.woke(Fe.went({r}), n), {i}n, todo)")}}}'
    OD = ', '.join(f'+{k}: On.Bt' for k in oth) + ', +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool'
    OA = ', '.join(oth) + ', x, y, todo, b, low, n, level, came'
    s += f'''def Filled_{i}({ENV}, {OD}, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({{G.fill({feed(i, it, rot, back, 'came')}, Se.parts(tm, late, codes), t, level, {w0}) == {res('r', 'Nat.min(Fe.level_of(r), 5n)')} : G.Fill}}, Fe.Went(rs, most, g, wt, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_{i}({ENV}, {OD}, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat, e: Fe.End_{i}(6n, {ENVA}, {', '.join(oth)}, x, y, Nil{{}}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most, g, wt)) -> Filled_{i}({ENVA}, {OA}, rs, most, g, wt):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, {go}, {res('r', 'Fe.level_of(r)')}, q) : {{G.capped(1n, _) == {res('r', 'Nat.min(Fe.level_of(r), 5n)')} : G.Fill}}; {{==}}), w))

def filled_{i}({ENV}, {OD}, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +g: Nat, +sk: M.Yes(St.pages_step(rs, rs, g)), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_{i}({ENVA}, {OA}, rs, most, g, wt):
  capped_{i}({ENVA}, {OA}, rs, most, g, wt, Fe.rounds_{i}.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), {ENVA}, {', '.join(oth)}, x, y, Nil{{}}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, g, sk, wt, k, {{==}}, {{==}}))

'''
# ---- The order ----
U = ['u0', 'u1', 'u2', 'u3']; V = ['v1', 'v2', 'v3']
def add(v, i, w): return f'Nat.add({v}, M.ones({w}))' if v[1:] == str(i) else v
for X, i, *_ in BE:
    seats = ''; end = ''
    ks = [('0', '1n', 'u0', 'h0'), ('1', 'v1', 'u1', 'h1'), ('2', 'v2', 'u2', 'h2'), ('3', 'v3', 'u3', 'h3')]
    for n, v, u, h in ks:
        seats += (f'(Or.one_more(woke, {i}n, Nil{{}}, todo, {v}, {u}, {{==}}, {h}), ' if n == str(i) else f'(Or.none_more(Tu.Of{{{n}n}}, woke, {i}n, Nil{{}}, todo, {v}, {u}, {{==}}, {h}), '); end += ')'
    s += f'''def ord_woke_{i}(+woke: Bool, +todo: +List<Nat>, {', '.join(f'+{u}: Nat' for u in U + V)}, +s: Nat, +o: Nat, +s2: Nat, h: Or.Ord(32n, Nil{{}}, todo, {', '.join(U + V)}, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Or.Ord(32n, Nil{{}}, M.wake(woke, {i}n, todo), {', '.join(add(u, i, 'woke') for u in U + V)}, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
  (hr, hf) = r7
  +room = {{Or.room_wake(woke, {i}n, Nil{{}}, todo, s, s2, 7n, hr, gs) : Or.Room(Nil{{}}, M.wake(woke, {i}n, todo), s2, 7n)}}
  {seats}(Or.none_more(Tu.Past{{8n}}, woke, {i}n, Nil{{}}, todo, 0n, 0n, {{==}}, hp), (room, fuel_room(M.wake(woke, {i}n, todo), s2, o, room, go))){end}

'''
s = s.replace('def ord_woke_2(', '''def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{}, todo, s, 7n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 32n):
  @lin{{ r + (r + 0) + o <= 32 ||| r + s <= 7 :: h ||| o <= 1 :: go ||| r := Tu.tally(todo, Tu.Each{}) }}

def not_plus(c: Bool) -> {Nat.add(M.ones(Bool.not(c)), M.ones(c)) == 1n : Nat}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

# The belt is awake or asleep, before and after its feed.
def Woke(x: Fe.Fr, +n: Nat) -> Data:
  match x:
    case Fe.Fr{lv, count, b2, low2, +n2, +k}:
      M.Both({Nat.add(Or.awake(n), M.ones(Fe.woke(k, n))) == Or.awake(n2) : Nat}, T.Le(Nat.add(M.ones(Fe.woke(k, n)), Or.slept(n2)), Or.slept(n)))

def woke_counts(x: Fe.Fr, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, went: Fe.Went(rs, most, g, wt, level, b, low, n, x)) -> Woke(x, n):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, op) = went
      (e1, r1) = e
      (e2, r2) = r1
      (e3, f4) = r2
      +e4 = {f4 : {n2 == n : Nat}}
      ((%Equal.sym(Nat, n2, n, e4) : {Nat.add(Or.awake(n), 0n) == Or.awake(_) : Nat}; A.add_zero(Or.awake(n))),
        (%Equal.sym(Nat, n2, n, e4) : T.Le(Or.slept(_), Or.slept(n)); A.le_refl(Or.slept(n))))
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, op) = went
      (e1, r1) = e
      (cs, r2) = r1
      (kk, f4) = r2
      +e4 = {f4 : {n2 == 0n : Nat}}
      ((%Equal.sym(Nat, n2, 0n, e4) : {Nat.add(Or.awake(n), Or.slept(n)) == Or.awake(_) : Nat}; not_plus(Nat.is_eq(n, 60n))),
        (%Equal.sym(Nat, n2, 0n, e4) : T.Le(Nat.add(Or.slept(n), Or.slept(_)), Or.slept(n)); A.le_of_eq(Nat.add(Or.slept(n), 0n), Or.slept(n), A.add_zero(Or.slept(n)))))

def ord_woke_2(''', 1)
open(f'{HERE}/src_bend/WeaverTick.bend', 'w').write(s)
