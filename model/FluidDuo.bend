import Base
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

def rounds(n: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +c: G.Cell, +todo: +List<Nat>, +a: Nat, +b: Nat, +lv: Nat, +count: Nat) -> G.Fill:
  G.fill.go(n, parts(z, ws, vs), t, Some{2n}, Game.South{}, 4n, 1n, 0n, G.Fill{lv, count, work(z, a, b, p, q, c, [], todo)})

# One round, with n more to come. h: the rounds are enough for all that waits.
def One(+n: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +c: G.Cell, +todo: +List<Nat>, +a: Nat, +b: Nat, +lv: Nat, +count: Nat, +n1: Nat) -> Type:
  &a2:Nat -> &b2:Nat -> &l2:Nat -> &c2:Nat -> {rounds(n1, z, ws, vs, t, p, q, c, todo, a, b, lv, count) == rounds(n, z, ws, vs, t, p, q, c, todo, a2, b2, l2, c2) : G.Fill} &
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

def sum_a(+a: Nat, +b: Nat, +l: Nat) -> {Nat.add(Nat.add(1n+a, b), l) == Nat.add(Nat.add(a, b), 1n+l) : Nat}:
  Equal.sym(Nat, Nat.add(Nat.add(a, b), 1n+l), 1n+Nat.add(Nat.add(a, b), l), A.add_succ(Nat.add(a, b), l))

def sum_b(+a: Nat, +b: Nat, +l: Nat) -> {Nat.add(Nat.add(a, 1n+b), l) == Nat.add(Nat.add(a, b), 1n+l) : Nat}:
  %Equal.sym(Nat, Nat.add(a, 1n+b), 1n+Nat.add(a, b), A.add_succ(a, b)) : {Nat.add(_, l) == Nat.add(Nat.add(a, b), 1n+l) : Nat}
  sum_a(a, b, l)

# A waiting item goes to the first maker that isn't full.
def first(a: Nat, +n: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +c: G.Cell, +todo: +List<Nat>, +b: Nat, +l: Nat, +count: Nat, +ok: T.Le(b, 10n), h: T.Le(1n+l, 1n+n) | Full(a, b), +less: {Nat.is_lt(a, 10n) == True{} : Bool}) -> One(n, z, ws, vs, t, p, q, c, todo, a, b, 1n+l, count, 1n+n):
  match a l:
    case 0n 0n:
      (1n, (b, (0n, (1n+count, ({==}, (sum_a(0n, b, 0n), ({==}, ok)), Inl{few_a(0n, b, 0n, n, {==}, h)})))))
    case 0n 1n+m:
      (1n, (b, (1n+m, (1n+count, ({==}, (sum_a(0n, b, 1n+m), ({==}, ok)), Inl{few_a(0n, b, 1n+m, n, {==}, h)})))))
    case 1n 0n:
      (2n, (b, (0n, (1n+count, ({==}, (sum_a(1n, b, 0n), ({==}, ok)), Inl{few_a(1n, b, 0n, n, {==}, h)})))))
    case 1n 1n+m:
      (2n, (b, (1n+m, (1n+count, ({==}, (sum_a(1n, b, 1n+m), ({==}, ok)), Inl{few_a(1n, b, 1n+m, n, {==}, h)})))))
    case 2n 0n:
      (3n, (b, (0n, (1n+count, ({==}, (sum_a(2n, b, 0n), ({==}, ok)), Inl{few_a(2n, b, 0n, n, {==}, h)})))))
    case 2n 1n+m:
      (3n, (b, (1n+m, (1n+count, ({==}, (sum_a(2n, b, 1n+m), ({==}, ok)), Inl{few_a(2n, b, 1n+m, n, {==}, h)})))))
    case 3n 0n:
      (4n, (b, (0n, (1n+count, ({==}, (sum_a(3n, b, 0n), ({==}, ok)), Inl{few_a(3n, b, 0n, n, {==}, h)})))))
    case 3n 1n+m:
      (4n, (b, (1n+m, (1n+count, ({==}, (sum_a(3n, b, 1n+m), ({==}, ok)), Inl{few_a(3n, b, 1n+m, n, {==}, h)})))))
    case 4n 0n:
      (5n, (b, (0n, (1n+count, ({==}, (sum_a(4n, b, 0n), ({==}, ok)), Inl{few_a(4n, b, 0n, n, {==}, h)})))))
    case 4n 1n+m:
      (5n, (b, (1n+m, (1n+count, ({==}, (sum_a(4n, b, 1n+m), ({==}, ok)), Inl{few_a(4n, b, 1n+m, n, {==}, h)})))))
    case 5n 0n:
      (6n, (b, (0n, (1n+count, ({==}, (sum_a(5n, b, 0n), ({==}, ok)), Inl{few_a(5n, b, 0n, n, {==}, h)})))))
    case 5n 1n+m:
      (6n, (b, (1n+m, (1n+count, ({==}, (sum_a(5n, b, 1n+m), ({==}, ok)), Inl{few_a(5n, b, 1n+m, n, {==}, h)})))))
    case 6n 0n:
      (7n, (b, (0n, (1n+count, ({==}, (sum_a(6n, b, 0n), ({==}, ok)), Inl{few_a(6n, b, 0n, n, {==}, h)})))))
    case 6n 1n+m:
      (7n, (b, (1n+m, (1n+count, ({==}, (sum_a(6n, b, 1n+m), ({==}, ok)), Inl{few_a(6n, b, 1n+m, n, {==}, h)})))))
    case 7n 0n:
      (8n, (b, (0n, (1n+count, ({==}, (sum_a(7n, b, 0n), ({==}, ok)), Inl{few_a(7n, b, 0n, n, {==}, h)})))))
    case 7n 1n+m:
      (8n, (b, (1n+m, (1n+count, ({==}, (sum_a(7n, b, 1n+m), ({==}, ok)), Inl{few_a(7n, b, 1n+m, n, {==}, h)})))))
    case 8n 0n:
      (9n, (b, (0n, (1n+count, ({==}, (sum_a(8n, b, 0n), ({==}, ok)), Inl{few_a(8n, b, 0n, n, {==}, h)})))))
    case 8n 1n+m:
      (9n, (b, (1n+m, (1n+count, ({==}, (sum_a(8n, b, 1n+m), ({==}, ok)), Inl{few_a(8n, b, 1n+m, n, {==}, h)})))))
    case 9n 0n:
      (10n, (b, (0n, (1n+count, ({==}, (sum_a(9n, b, 0n), ({==}, ok)), Inl{few_a(9n, b, 0n, n, {==}, h)})))))
    case 9n 1n+m:
      (10n, (b, (1n+m, (1n+count, ({==}, (sum_a(9n, b, 1n+m), ({==}, ok)), Inl{few_a(9n, b, 1n+m, n, {==}, h)})))))
    case 10n l:
      Empty.absurd(One(n, z, ws, vs, t, p, q, c, todo, 10n, b, 1n+l, count, 1n+n), M.clash(less))
    case 11n++i l:
      Empty.absurd(One(n, z, ws, vs, t, p, q, c, todo, 11n+i, b, 1n+l, count, 1n+n), M.clash(less))

def second(b: Nat, +n: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +c: G.Cell, +todo: +List<Nat>, +l: Nat, +count: Nat, h: T.Le(1n+l, 1n+n) | Full(10n, b), +ok: T.Le(b, 10n)) -> One(n, z, ws, vs, t, p, q, c, todo, 10n, b, 1n+l, count, 1n+n):
  match b l:
    case 0n 0n:
      (10n, (1n, (0n, (1n+count, ({==}, (sum_b(10n, 0n, 0n), ({==}, {==})), Inl{few_b(10n, 0n, 0n, n, {==}, h)})))))
    case 0n 1n+m:
      (10n, (1n, (1n+m, (1n+count, ({==}, (sum_b(10n, 0n, 1n+m), ({==}, {==})), Inl{few_b(10n, 0n, 1n+m, n, {==}, h)})))))
    case 1n 0n:
      (10n, (2n, (0n, (1n+count, ({==}, (sum_b(10n, 1n, 0n), ({==}, {==})), Inl{few_b(10n, 1n, 0n, n, {==}, h)})))))
    case 1n 1n+m:
      (10n, (2n, (1n+m, (1n+count, ({==}, (sum_b(10n, 1n, 1n+m), ({==}, {==})), Inl{few_b(10n, 1n, 1n+m, n, {==}, h)})))))
    case 2n 0n:
      (10n, (3n, (0n, (1n+count, ({==}, (sum_b(10n, 2n, 0n), ({==}, {==})), Inl{few_b(10n, 2n, 0n, n, {==}, h)})))))
    case 2n 1n+m:
      (10n, (3n, (1n+m, (1n+count, ({==}, (sum_b(10n, 2n, 1n+m), ({==}, {==})), Inl{few_b(10n, 2n, 1n+m, n, {==}, h)})))))
    case 3n 0n:
      (10n, (4n, (0n, (1n+count, ({==}, (sum_b(10n, 3n, 0n), ({==}, {==})), Inl{few_b(10n, 3n, 0n, n, {==}, h)})))))
    case 3n 1n+m:
      (10n, (4n, (1n+m, (1n+count, ({==}, (sum_b(10n, 3n, 1n+m), ({==}, {==})), Inl{few_b(10n, 3n, 1n+m, n, {==}, h)})))))
    case 4n 0n:
      (10n, (5n, (0n, (1n+count, ({==}, (sum_b(10n, 4n, 0n), ({==}, {==})), Inl{few_b(10n, 4n, 0n, n, {==}, h)})))))
    case 4n 1n+m:
      (10n, (5n, (1n+m, (1n+count, ({==}, (sum_b(10n, 4n, 1n+m), ({==}, {==})), Inl{few_b(10n, 4n, 1n+m, n, {==}, h)})))))
    case 5n 0n:
      (10n, (6n, (0n, (1n+count, ({==}, (sum_b(10n, 5n, 0n), ({==}, {==})), Inl{few_b(10n, 5n, 0n, n, {==}, h)})))))
    case 5n 1n+m:
      (10n, (6n, (1n+m, (1n+count, ({==}, (sum_b(10n, 5n, 1n+m), ({==}, {==})), Inl{few_b(10n, 5n, 1n+m, n, {==}, h)})))))
    case 6n 0n:
      (10n, (7n, (0n, (1n+count, ({==}, (sum_b(10n, 6n, 0n), ({==}, {==})), Inl{few_b(10n, 6n, 0n, n, {==}, h)})))))
    case 6n 1n+m:
      (10n, (7n, (1n+m, (1n+count, ({==}, (sum_b(10n, 6n, 1n+m), ({==}, {==})), Inl{few_b(10n, 6n, 1n+m, n, {==}, h)})))))
    case 7n 0n:
      (10n, (8n, (0n, (1n+count, ({==}, (sum_b(10n, 7n, 0n), ({==}, {==})), Inl{few_b(10n, 7n, 0n, n, {==}, h)})))))
    case 7n 1n+m:
      (10n, (8n, (1n+m, (1n+count, ({==}, (sum_b(10n, 7n, 1n+m), ({==}, {==})), Inl{few_b(10n, 7n, 1n+m, n, {==}, h)})))))
    case 8n 0n:
      (10n, (9n, (0n, (1n+count, ({==}, (sum_b(10n, 8n, 0n), ({==}, {==})), Inl{few_b(10n, 8n, 0n, n, {==}, h)})))))
    case 8n 1n+m:
      (10n, (9n, (1n+m, (1n+count, ({==}, (sum_b(10n, 8n, 1n+m), ({==}, {==})), Inl{few_b(10n, 8n, 1n+m, n, {==}, h)})))))
    case 9n 0n:
      (10n, (10n, (0n, (1n+count, ({==}, (sum_b(10n, 9n, 0n), ({==}, {==})), Inl{few_b(10n, 9n, 0n, n, {==}, h)})))))
    case 9n 1n+m:
      (10n, (10n, (1n+m, (1n+count, ({==}, (sum_b(10n, 9n, 1n+m), ({==}, {==})), Inl{few_b(10n, 9n, 1n+m, n, {==}, h)})))))
    case 10n 0n:
      (10n, (10n, (1n+0n, (count, ({==}, ({==}, ({==}, {==})), Inr{({==}, {==})})))))
    case 10n 1n+m:
      (10n, (10n, (1n+1n+m, (count, ({==}, ({==}, ({==}, {==})), Inr{({==}, {==})})))))
    case 11n++i l:
      Empty.absurd(One(n, z, ws, vs, t, p, q, c, todo, 10n, 11n+i, 1n+l, count, 1n+n), M.clash(ok))

def one_round(+n: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +c: G.Cell, +todo: +List<Nat>, +a: Nat, +b: Nat, lv: Nat, +count: Nat, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), o: {Nat.is_lt(a, 10n) == True{} : Bool} | {Nat.is_le(10n, a) == True{} : Bool}, h: T.Le(lv, 1n+n) | Full(a, b)) -> One(n, z, ws, vs, t, p, q, c, todo, a, b, lv, count, 1n+n):
  match lv o:
    case 0n o:
      (a, (b, (0n, (count, ({==}, ({==}, (oka, okb)), Inl{A.zero_le(n)})))))
    case 1n++l Inl{less}:
      first(a, n, z, ws, vs, t, p, q, c, todo, b, l, count, okb, h, less)
    case 1n++l Inr{more}:
      +e = {A.le_antisym(a, 10n, oka, more) : {a == 10n : Nat}}
      %Equal.sym(Nat, a, 10n, e) : One(n, z, ws, vs, t, p, q, c, todo, _, b, 1n+l, count, 1n+n)
      second(b, n, z, ws, vs, t, p, q, c, todo, l, count, (%e : T.Le(1n+l, 1n+n) | Full(_, b); h), okb)

# All rounds: nothing waits any more, or both are full.
def Poured(n: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +c: G.Cell, +todo: +List<Nat>, +a: Nat, +b: Nat, +lv: Nat, +count: Nat) -> Type:
  &a2:Nat -> &b2:Nat -> &l2:Nat -> &c2:Nat -> {rounds(n, z, ws, vs, t, p, q, c, todo, a, b, lv, count) == G.Fill{l2, c2, work(z, a2, b2, p, q, c, [], todo)} : G.Fill} &
    M.Both({Nat.add(Nat.add(a2, b2), l2) == Nat.add(Nat.add(a, b), lv) : Nat}, M.Both(T.Le(a2, 10n), T.Le(b2, 10n))) & (T.Le(l2, 0n) | Full(a2, b2))

def pours_add(+m: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +c: G.Cell, +todo: +List<Nat>, +a: Nat, +b: Nat, +lv: Nat, +count: Nat, +a1: Nat, +b1: Nat, +l1: Nat, +c1: Nat, +e1: {rounds(1n+m, z, ws, vs, t, p, q, c, todo, a, b, lv, count) == rounds(m, z, ws, vs, t, p, q, c, todo, a1, b1, l1, c1) : G.Fill}, +s1: {Nat.add(Nat.add(a1, b1), l1) == Nat.add(Nat.add(a, b), lv) : Nat}, more: Poured(m, z, ws, vs, t, p, q, c, todo, a1, b1, l1, c1)) -> Poured(1n+m, z, ws, vs, t, p, q, c, todo, a, b, lv, count):
  (+a2, r1) = more
  (+b2, r2) = r1
  (+l2, r3) = r2
  (+c2, r4) = r3
  (+e2, r5) = r4
  (sums, h2) = r5
  (s2, oks) = sums
  (a2, (b2, (l2, (c2, (Equal.trans(G.Fill, rounds(1n+m, z, ws, vs, t, p, q, c, todo, a, b, lv, count), rounds(m, z, ws, vs, t, p, q, c, todo, a1, b1, l1, c1), G.Fill{l2, c2, work(z, a2, b2, p, q, c, [], todo)}, e1, e2),
    ((Equal.trans(Nat, Nat.add(Nat.add(a2, b2), l2), Nat.add(Nat.add(a1, b1), l1), Nat.add(Nat.add(a, b), lv), s2, s1), oks), h2))))))

def pours_go(+m: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +c: G.Cell, +todo: +List<Nat>, +a: Nat, +b: Nat, +lv: Nat, +count: Nat, one: One(m, z, ws, vs, t, p, q, c, todo, a, b, lv, count, 1n+m), then: @+a1:Nat -> @+b1:Nat -> @+l1:Nat -> @+c1:Nat -> @+x:T.Le(a1, 10n) -> @+y:T.Le(b1, 10n) -> @h:(T.Le(l1, m) | Full(a1, b1)) -> Poured(m, z, ws, vs, t, p, q, c, todo, a1, b1, l1, c1)) -> Poured(1n+m, z, ws, vs, t, p, q, c, todo, a, b, lv, count):
  (+a1, r1) = one
  (+b1, r2) = r1
  (+l1, r3) = r2
  (+c1, r4) = r3
  (+e1, r5) = r4
  (sums, h1) = r5
  (+s1, oks) = sums
  (+x1, y1) = oks
  pours_add(m, z, ws, vs, t, p, q, c, todo, a, b, lv, count, a1, b1, l1, c1, e1, s1, then(a1, b1, l1, c1, x1, y1, h1))

def pours(n: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +c: G.Cell, +todo: +List<Nat>, +a: Nat, +b: Nat, +lv: Nat, +count: Nat, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), h: T.Le(lv, n) | Full(a, b)) -> Poured(n, z, ws, vs, t, p, q, c, todo, a, b, lv, count):
  match n:
    case 0n:
      (a, (b, (lv, (count, ({==}, (({==}, (oka, okb)), h))))))
    case 1n++m:
      pours_go(m, z, ws, vs, t, p, q, c, todo, a, b, lv, count, one_round(m, z, ws, vs, t, p, q, c, todo, a, b, lv, count, oka, okb, A.lt_or_ge(a, 10n), h),
        +a1 => +b1 => +l1 => +c1 => +x => +y => h1 => pours(m, z, ws, vs, t, p, q, c, todo, a1, b1, l1, c1, x, y, h1))
