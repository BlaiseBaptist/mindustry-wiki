"""Prints explore/fluids/proof/duo.src: python3 explore/fluids/proof/duo.py > explore/fluids/proof/duo.src"""
BOOLS = ('True{}', 'False{}')
s = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# Two makers of slag or oil behind an overflow gate: the feed, and each block's turn.
# Written by explore/fluids/proof/pre.py from duo.src, which duo.py writes.
#
# Blocks 0 and 1 are the makers, 2 the gate (it holds nothing and has no turn), 3 the
# power node, 4 the belt outside that would bring the item (always empty; a feed holds
# the items itself). The gate hands an item to maker 0, and to maker 1 when 0 is full.
# So whenever an item has to wait, both makers are full. The liquid runs off through
# pipes that are not in the model.

# ---- The print and its states ----

def parts(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}, G.Oven{True{}, True{}, C.gain(z), C.full(z), vs}, G.Gate{B.Over{}, None{}, B.Four{Some{1n}, Some{4n}, None{}, Some{0n}}}, G.Fixed{}, G.Track{18790482, False{}, Game.South{}, Some{2n}, False{}}]

# The belt outside: empty for nap ticks, or asleep.
type Ph is Data:
  Nap{nap: Nat}
  Gone{}

def belt(ph: Ph) -> G.Cell:
  match ph:
    case Nap{nap}:
      G.Belt{G.Empty{}, M.one(), nap}
    case Gone{}:
      G.Belt{G.Empty{}, M.one(), 60n}

def order(ph: Ph) -> +List<Nat>:
  match ph:
    case Nap{nap}:
      [0n, 1n, 4n]
    case Gone{}:
      [0n, 1n]

# a, b: the items in each maker. p, q: how far their crafts are.
def cells(+z: C.Brew, +a: Nat, +b: Nat, +p: U32, +q: U32, c: G.Cell) -> +List<G.Cell>:
  [G.Craft{P.maker(z), [a, 0n], p, 0n}, G.Craft{P.maker(z), [b, 0n], q, 0n}, G.Flips{False{}, False{}, False{}, False{}}, G.Still{}, c]

def work(+z: C.Brew, +a: Nat, +b: Nat, +p: U32, +q: U32, c: G.Cell, +done: +List<Nat>, +todo: +List<Nat>) -> G.Work:
  G.Work{cells(z, a, b, p, q, c), done, todo, 0n, False{}, False{}}

# ---- The feed ----

def Full(+a: Nat, +b: Nat) -> Data:
  M.Both({a == 10n : Nat}, {b == 10n : Nat})

#= Args = +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +c: G.Cell, +todo: +List<Nat>
#= Give = z, ws, vs, t, p, q, c, todo
def rounds(n: Nat, $Args, +a: Nat, +b: Nat, +lv: Nat, +count: Nat) -> G.Fill:
  G.fill.go(n, parts(z, ws, vs), t, Some{2n}, Game.South{}, 4n, 1n, 0n, G.Fill{lv, count, work(z, a, b, p, q, c, [], todo)})

# One round, with n more to come. h: the rounds are enough for all that waits.
def One(+n: Nat, $Args, +a: Nat, +b: Nat, +lv: Nat, +count: Nat, +n1: Nat) -> Type:
  &a2:Nat -> &b2:Nat -> &l2:Nat -> &c2:Nat -> {rounds(n1, $Give, a, b, lv, count) == rounds(n, $Give, a2, b2, l2, c2) : G.Fill} &
    M.Both({Nat.add(Nat.add(a2, b2), l2) == Nat.add(Nat.add(a, b), lv) : Nat}, M.Both(T.Le(a2, 10n), T.Le(b2, 10n))) & (T.Le(l2, n) | Full(a2, b2))

def not_ten(+a: Nat, +no: {Nat.is_eq(a, 10n) == False{} : Bool}, +e: {a == 10n : Nat}) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(a, 10n), False{}, (%Equal.sym(Nat, a, 10n, e) : {True{} == Nat.is_eq(_, 10n) : Bool}; {==}), no))

def few_a(+a: Nat, +b: Nat, +l: Nat, +n: Nat, +no: {Nat.is_eq(a, 10n) == False{} : Bool}, h: T.Le(1n+l, 1n+n) | Full(a, b)) -> T.Le(l, n):
  match h:
    case Inl{x}:
      x
    case Inr{f}:
      (e, g) = f
      Empty.absurd(T.Le(l, n), not_ten(a, no, e))

def few_b(+a: Nat, +b: Nat, +l: Nat, +n: Nat, +no: {Nat.is_eq(b, 10n) == False{} : Bool}, h: T.Le(1n+l, 1n+n) | Full(a, b)) -> T.Le(l, n):
  match h:
    case Inl{x}:
      x
    case Inr{f}:
      (e, g) = f
      Empty.absurd(T.Le(l, n), not_ten(b, no, g))

'''
H = 'h: T.Le(LV, 1n+n) | Full(a, b)'
# maker 0 takes it
moved = '{Nat.add(Nat.add(1n+a, b), l) == Nat.add(Nat.add(a, b), 1n+l) : Nat}'
s += f'''def sum_a(+a: Nat, +b: Nat, +l: Nat) -> {moved}:
  Equal.sym(Nat, Nat.add(Nat.add(a, b), 1n+l), 1n+Nat.add(Nat.add(a, b), l), A.add_succ(Nat.add(a, b), l))

def sum_b(+a: Nat, +b: Nat, +l: Nat) -> {{Nat.add(Nat.add(a, 1n+b), l) == Nat.add(Nat.add(a, b), 1n+l) : Nat}}:
  %Equal.sym(Nat, Nat.add(a, 1n+b), 1n+Nat.add(a, b), A.add_succ(a, b)) : {{Nat.add(_, l) == Nat.add(Nat.add(a, b), 1n+l) : Nat}}
  sum_a(a, b, l)

# A waiting item goes to the first maker that isn't full.
def first(a: Nat, +n: Nat, $Args, +b: Nat, +l: Nat, +count: Nat, +ok: T.Le(b, 10n), h: T.Le(1n+l, 1n+n) | Full(a, b), +less: {{Nat.is_lt(a, 10n) == True{{}} : Bool}}, +some: {{Nat.is_le(1n, 1n+l) == True{{}} : Bool}}) -> One(n, $Give, a, b, 1n+l, count, 1n+n):
  match a l:
''' + ''.join(f'''    case {a}n {l}:
      ({a+1}n, (b, ({l}, (1n+count, ({{==}}, (sum_a({a}n, b, {l}), ({{==}}, ok)), Inl{{few_a({a}n, b, {l}, n, {{==}}, h)}})))))
''' for a in range(10) for l in ('0n', '1n+m')) + f'''    case 10n l:
      Empty.absurd(One(n, $Give, 10n, b, 1n+l, count, 1n+n), M.clash(less))
    case 11n++i l:
      Empty.absurd(One(n, $Give, 11n+i, b, 1n+l, count, 1n+n), M.clash(less))

def second(b: Nat, +n: Nat, $Args, +l: Nat, +count: Nat, h: T.Le(1n+l, 1n+n) | Full(10n, b), +ok: T.Le(b, 10n)) -> One(n, $Give, 10n, b, 1n+l, count, 1n+n):
  match b l:
''' + ''.join(f'''    case {b}n {l}:
      (10n, ({b+1}n, ({l}, (1n+count, ({{==}}, (sum_b(10n, {b}n, {l}), ({{==}}, {{==}})), Inl{{few_b(10n, {b}n, {l}, n, {{==}}, h)}})))))
''' for b in range(10) for l in ('0n', '1n+m')) + ''.join(f'''    case 10n {l}:
      (10n, (10n, (1n+{l}, (count, ({{==}}, ({{==}}, ({{==}}, {{==}})), Inr{{({{==}}, {{==}})}})))))
''' for l in ('0n', '1n+m')) + '''    case 11n++i l:
      Empty.absurd(One(n, $Give, 10n, 11n+i, 1n+l, count, 1n+n), M.clash(ok))
'''
s = s.replace(', +less: {Nat.is_lt(a, 10n) == True{} : Bool}, +some: {Nat.is_le(1n, 1n+l) == True{} : Bool})', ', +less: {Nat.is_lt(a, 10n) == True{} : Bool})')
s += '''
def one_round(+n: Nat, $Args, +a: Nat, +b: Nat, lv: Nat, +count: Nat, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), o: {Nat.is_lt(a, 10n) == True{} : Bool} | {Nat.is_le(10n, a) == True{} : Bool}, h: T.Le(lv, 1n+n) | Full(a, b)) -> One(n, $Give, a, b, lv, count, 1n+n):
  match lv o:
    case 0n o:
      (a, (b, (0n, (count, ({==}, ({==}, (oka, okb)), Inl{A.zero_le(n)})))))
    case 1n++l Inl{less}:
      first(a, n, $Give, b, l, count, okb, h, less)
    case 1n++l Inr{more}:
      +e = {A.le_antisym(a, 10n, oka, more) : {a == 10n : Nat}}
      %Equal.sym(Nat, a, 10n, e) : One(n, $Give, _, b, 1n+l, count, 1n+n)
      second(b, n, $Give, l, count, (%e : T.Le(1n+l, 1n+n) | Full(_, b); h), okb)

# All rounds: nothing waits any more, or both are full.
def Poured(n: Nat, $Args, +a: Nat, +b: Nat, +lv: Nat, +count: Nat) -> Type:
  &a2:Nat -> &b2:Nat -> &l2:Nat -> &c2:Nat -> {rounds(n, $Give, a, b, lv, count) == G.Fill{l2, c2, work(z, a2, b2, p, q, c, [], todo)} : G.Fill} &
    M.Both({Nat.add(Nat.add(a2, b2), l2) == Nat.add(Nat.add(a, b), lv) : Nat}, M.Both(T.Le(a2, 10n), T.Le(b2, 10n))) & (T.Le(l2, 0n) | Full(a2, b2))

def pours_add(+m: Nat, $Args, +a: Nat, +b: Nat, +lv: Nat, +count: Nat, +a1: Nat, +b1: Nat, +l1: Nat, +c1: Nat, +e1: {rounds(1n+m, $Give, a, b, lv, count) == rounds(m, $Give, a1, b1, l1, c1) : G.Fill}, +s1: {Nat.add(Nat.add(a1, b1), l1) == Nat.add(Nat.add(a, b), lv) : Nat}, more: Poured(m, $Give, a1, b1, l1, c1)) -> Poured(1n+m, $Give, a, b, lv, count):
  (+a2, r1) = more
  (+b2, r2) = r1
  (+l2, r3) = r2
  (+c2, r4) = r3
  (+e2, r5) = r4
  (sums, h2) = r5
  (s2, oks) = sums
  (a2, (b2, (l2, (c2, (Equal.trans(G.Fill, rounds(1n+m, $Give, a, b, lv, count), rounds(m, $Give, a1, b1, l1, c1), G.Fill{l2, c2, work(z, a2, b2, p, q, c, [], todo)}, e1, e2),
    ((Equal.trans(Nat, Nat.add(Nat.add(a2, b2), l2), Nat.add(Nat.add(a1, b1), l1), Nat.add(Nat.add(a, b), lv), s2, s1), oks), h2))))))

def pours_go(+m: Nat, $Args, +a: Nat, +b: Nat, +lv: Nat, +count: Nat, one: One(m, $Give, a, b, lv, count, 1n+m), then: @+a1:Nat -> @+b1:Nat -> @+l1:Nat -> @+c1:Nat -> @+x:T.Le(a1, 10n) -> @+y:T.Le(b1, 10n) -> @h:(T.Le(l1, m) | Full(a1, b1)) -> Poured(m, $Give, a1, b1, l1, c1)) -> Poured(1n+m, $Give, a, b, lv, count):
  (+a1, r1) = one
  (+b1, r2) = r1
  (+l1, r3) = r2
  (+c1, r4) = r3
  (+e1, r5) = r4
  (sums, h1) = r5
  (+s1, oks) = sums
  (+x1, y1) = oks
  pours_add(m, $Give, a, b, lv, count, a1, b1, l1, c1, e1, s1, then(a1, b1, l1, c1, x1, y1, h1))

def pours(n: Nat, $Args, +a: Nat, +b: Nat, +lv: Nat, +count: Nat, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), h: T.Le(lv, n) | Full(a, b)) -> Poured(n, $Give, a, b, lv, count):
  match n:
    case 0n:
      (a, (b, (lv, (count, ({==}, (({==}, (oka, okb)), h))))))
    case 1n++m:
      pours_go(m, $Give, a, b, lv, count, one_round(m, $Give, a, b, lv, count, oka, okb, A.lt_or_ge(a, 10n), h),
        +a1 => +b1 => +l1 => +c1 => +x => +y => h1 => pours(m, $Give, a1, b1, l1, c1, x, y, h1))
'''
print(s, end='')
