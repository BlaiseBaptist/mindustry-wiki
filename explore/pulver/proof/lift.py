"""Writes triLift.src, the unloader's turn: python3 lift.py > triLift.src"""
I = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyPair.bend as Pa
import ./PulvTri.bend as F
import ./PyraLine.bend as Li
import ./Timing.bend as T
#include tri0.inc

# The turn of the unloader between the second and the third pulverizer of PulvTri. It is due
# at least every 6th turn. Then it moves a scrap from the one with more to the one with less, so
# the second has room afterwards or the third has nine.
# Written by explore/pulver/proof/lift.py and pre.py.

# ---- When it is due ----

# The least the timer shows when it is due in v turns at most.
def marks(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{}:
      [11439011, 9341859, 7244707, 5147555, 3050403, 953251, 0]
    case M.Nominal{}:
      [60, 49, 38, 27, 16, 5, 0]

def mark(+t: M.Timing, +v: Nat) -> U32:
  C.at(marks(t), v)

def Timed(+t: M.Timing, +v: Nat, +timer: U32) -> Data:
  M.Both(T.Below(mark(t, v), timer), T.Below(timer, due(t)))

def climbs(t: M.Timing, j: Nat, +le: T.Le(1n+j, 6n)) -> T.Below(mark(t, j), (mark(t, 1n+j) + unit(t) : U32)):
  match t j:
CLIMBS
    case +t 6n+j:
      Empty.absurd(T.Below(mark(t, 6n+j), (mark(t, 7n+j) + unit(t) : U32)), M.clash(le))

def due_short(t: M.Timing) -> M.No(T.tall32(due(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def unit_short(t: M.Timing) -> M.No(T.tall32(unit(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def wide(t: M.Timing) -> T.Below((due(t) + unit(t) : U32), (due(t) + due(t) : U32)):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

#= Now = (timer + unit(t) : U32)
def nearer(+t: M.Timing, +j: Nat, +timer: U32, +le: T.Le(1n+j, 6n), h: Timed(t, 1n+j, timer)) -> T.Below(mark(t, j), $Now):
  (a, +b) = h
  T.below_trans(mark(t, j), (mark(t, 1n+j) + unit(t) : U32), $Now, climbs(t, j, le), T.shift_le(mark(t, 1n+j), timer, unit(t), T.small(timer, due(t), b, due_short(t)), unit_short(t), a))

def first_mark(t: M.Timing) -> {due(t) == mark(t, 0n) : U32}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# It isn't due yet, so it is due in j turns, and j isn't 0.
def not_yet(j: Nat, +t: M.Timing, +timer: U32, +le: T.Le(1n+j, 6n), h: Timed(t, 1n+j, timer), +now: {U32.is_lt($Now, due(t)) == True{} : Bool}) -> M.Both(T.Le(1n, j), Timed(t, j, $Now)):
  match j:
    case 0n:
      Empty.absurd(M.Both(T.Le(1n, 0n), Timed(t, 0n, $Now)), M.clash(Equal.trans(Bool, False{}, U32.is_lt($Now, due(t)), True{},
        Equal.sym(Bool, U32.is_lt($Now, due(t)), False{}, C.not_under($Now, due(t), (%Equal.sym(U32, due(t), mark(t, 0n), first_mark(t)) : T.Below(_, $Now); nearer(t, 0n, timer, le, h)), U32.is_lt($Now, due(t)), {==})), now)))
    case 1n++i:
      (A.zero_le(i), (nearer(t, 1n+i, timer, le, h), T.lt_le($Now, due(t), now)))

def six(t: M.Timing, +timer: U32) -> T.Below(mark(t, 6n), timer):
  match t:
    case M.Float{}:
      C.zero_least(timer)
    case M.Nominal{}:
      C.zero_least(timer)

# What is left on the timer once it was due.
def over_low(+t: M.Timing, +timer: U32, +b: T.Below(timer, due(t)), +now: {U32.is_lt($Now, due(t)) == False{} : Bool}) -> Timed(t, 6n, ($Now - due(t) : U32)):
  (six(t, ($Now - due(t) : U32)), T.drop_le($Now, due(t), due(t), due_short(t), due_short(t), T.below_trans($Now, (due(t) + unit(t) : U32), (due(t) + due(t) : U32), T.shift_le(timer, due(t), unit(t), due_short(t), unit_short(t), b), wide(t)), now))

def self_le(+x: U32) -> T.Below(x, x):
  T.val_le(x, x, A.le_refl(T.val(x)))

def lower_at(c: Bool, +x: U32, +y: U32, +e: {U32.is_lt(y, x) == c : Bool}) -> T.Below(M.pick(c, y, x), y):
  match c:
    case True{}:
      self_le(y)
    case False{}:
      T.val_le(x, y, T.nlt_val(y, x, e))

def held_low(+t: M.Timing, +timer: U32) -> Timed(t, 6n, M.lower($Now, due(t))):
  (six(t, M.lower($Now, due(t))), lower_at(U32.is_lt(due(t), $Now), $Now, due(t), {==}))

# ---- What it moves ----

#= Low = +m0: Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: Band, +bi: Band, +bs: Band, +nb: Nat, +tk: B.Tick
#= low = m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk

# The second has room, or the third has nine.
def Even(+b1: Nat, +b2: Nat) -> Data:
  M.Yes(Nat.is_lt(b1, 10n) || Nat.is_le(9n, b2))

#= Drawn = G.Moved{lift(l2), work(m0, Mill{b1, p1, t1}, Mill{b2, p2, t2}, ks, fs, Lift{timer, west, u, v}, bc, bi, bs, nb, $lst)}
def Draws(+west: Bool, +a1: Nat, +a2: Nat, +t: M.Timing, $Low, $Lst, +r: G.Moved) -> Type:
  &b1:Nat -> &b2:Nat -> &l2:Lift -> {r == $Drawn : G.Moved} & M.Both({Nat.add(b1, b2) == Nat.add(a1, a2) : Nat}, M.Both(M.Both(T.Le(b1, 10n), T.Le(b2, 10n)), M.Both(Even(b1, b2), Timed(t, 6n, timer_of(l2)))))

#= Acts = G.lifting(False{}, _, Some{1n}, 2n, grain(), timer, $Now, due(t), 1n, pals(west, u, v), $Parts, tk, 4n, work(m0, Mill{a1, p1, t1}, Mill{a2, p2, t2}, ks, fs, Lift{timer, west, u, v}, bc, bi, bs, nb, $lst))
#= Fit = +b: T.Below(timer, due(t)), +now: {U32.is_lt($Now, due(t)) == False{} : Bool}
'''
I = I.replace('CLIMBS', '\n'.join(f'    case M.{t}{{}} {j}n:\n      {{==}}' for t in ('Float', 'Nominal') for j in range(6)))
I = I.replace('# ---- What it moves ----\n', '''# ---- What it moves ----

def timer_of(x: Lift) -> U32:
  match x:
    case Lift{timer, west, u, v}:
      timer
''')
out = [I]
OK = '({==}, (({==}, {==}), ({==}, '
for west in (True, False):
    W = f'{west}{{}}'
    for a1 in range(11):
        nm = f'{"west" if west else "east"}{a1}'
        AC = lambda a2, h, u='u', v='v': f'G.lifting(False{{}}, {h}, Some{{1n}}, 2n, grain(), timer, $Now, due(t), 1n, pals({W}, u, v), $Parts, tk, 4n, work(m0, Mill{{{a1}n, p1, t1}}, Mill{{{a2}n, p2, t2}}, ks, fs, Lift{{timer, {W}, u, v}}, bc, bi, bs, nb, $lst))'
        # ties first
        if 0 < a1 < 10:
            two = [('1n', 'Game.West{}'), ('2n', 'Game.East{}')]
            if not west: two.reverse()
            s1, s2 = (f'B.Stat{{{k}, {d}, 1n+{c}, {3*a1}n, True{{}}, True{{}}}}' for (k, d), c in zip(two, 'uv'))
            EX = f'G.sorted_move(1n, B.ins(_, {s2}, {s1}, Nil{{}}, q => G.insert(30n, {s2}, Nil{{}})), $Now, due(t), $Parts, tk, 4n, work(m0, Mill{{{a1}n, p1, t1}}, Mill{{{a1}n, p2, t2}}, ks, fs, Lift{{timer, {W}, u, v}}, bc, bi, bs, nb, $lst))'
            cnt = lambda x, y: f'Nat.add(M.ones(Nat.is_lt(1n+{x}, 1n+{x})), Nat.add(M.ones(Nat.is_lt(1n+{y}, 1n+{x})), 0n))'
            cnt2 = lambda x, y: f'Nat.add(M.ones(Nat.is_lt(1n+{y}, 1n+{x})), Nat.add(M.ones(Nat.is_lt(1n+{x}, 1n+{x})), 0n))'
            out.append(f'''def tie_{nm}(c: Bool, $Prs, $Low, $Lst, $Fit, +e: {{Nat.is_lt(u, v) == c : Bool}}) -> Draws({W}, {a1}n, {a1}n, t, $low, $lst, {AC(a1, 'False{}')}):
  match c:
    case True{{}}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{{}}, e) : Draws({W}, {a1}n, {a1}n, t, $low, $lst, {EX})
      ({a1}n, ({a1}n, (Lift{{M.lower($Now, due(t)), {not west}{{}}, {cnt('v', 'u')}, {cnt2('u', 'v')}}}, ({{==}}, {OK}held_low(t, timer))))))))
    case False{{}}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{{}}, e) : Draws({W}, {a1}n, {a1}n, t, $low, $lst, {EX})
      ({a1}n, ({a1}n, (Lift{{M.lower($Now, due(t)), {W}, {cnt('u', 'v')}, {cnt2('v', 'u')}}}, ({{==}}, {OK}held_low(t, timer))))))))
''')
        out.append(f'def draw_{nm}(a2: Nat, $Prs, $Low, $Lst, $Fit, +a10: T.Le(a2, 10n)) -> Draws({W}, {a1}n, a2, t, $low, $lst, {AC("a2","False{}").replace("a2n", "a2")}):\n  match a2:')
        for a2 in range(11):
            out.append(f'    case {a2}n:')
            if a1 == a2:
                if 0 < a1 < 10:
                    out.append(f'      tie_{nm}(Nat.is_lt(u, v), $prs, $low, $lst, b, now, {{==}})')
                else:
                    out.append(f'      ({a1}n, ({a2}n, (Lift{{M.lower($Now, due(t)), {W}, u, v}}, ({{==}}, {OK}held_low(t, timer))))))))')
            else:
                d = 1 if a1 < a2 else -1
                # sorted: the emptier first
                w2 = a1 < a2
                out.append(f'      ({a1+d}n, ({a2-d}n, (Lift{{($Now - due(t) : U32), {w2}{{}}, 0n, 0n}}, ({{==}}, {OK}over_low(t, timer, b, now))))))))')
        out.append(f'    case 11n++i:\n      Empty.absurd(Draws({W}, {a1}n, 11n+i, t, $low, $lst, {AC("X","False{}").replace("Xn", "11n+i")}), M.clash(a10))\n')
    nm = 'west' if west else 'east'
    AC = lambda a1: f'G.lifting(False{{}}, False{{}}, Some{{1n}}, 2n, grain(), timer, $Now, due(t), 1n, pals({W}, u, v), $Parts, tk, 4n, work(m0, Mill{{{a1}, p1, t1}}, Mill{{a2, p2, t2}}, ks, fs, Lift{{timer, {W}, u, v}}, bc, bi, bs, nb, $lst))'
    out.append(f'def draw_{nm}(a1: Nat, +a2: Nat, $Prs, $Low, $Lst, $Fit, +a1le: T.Le(a1, 10n), +a10: T.Le(a2, 10n)) -> Draws({W}, a1, a2, t, $low, $lst, {AC("a1")}):\n  match a1:')
    for a1 in range(11):
        out.append(f'    case {a1}n:\n      draw_{nm}{a1}(a2, $prs, $low, $lst, b, now, a10)')
    out.append(f'    case 11n++i:\n      Empty.absurd(Draws({W}, 11n+i, a2, t, $low, $lst, {AC("11n+i")}), M.clash(a1le))\n')
out.append('''#= Work4 = work(m0, Mill{a1, p1, t1}, Mill{a2, p2, t2}, ks, fs, Lift{timer, west, u, v}, bc, bi, bs, nb, $lst)
#= Lifter = G.Lifter{Some{1n}, 2n, grain(), unit(t), due(t)}
#= Turn4 = G.update(Some{$Lifter}, lift(Lift{timer, west, u, v}), $Parts, tk, 4n, $Work4)
def draw_any(west: Bool, +a1: Nat, +a2: Nat, $Prs, $Low, $Lst, $Fit, +a1le: T.Le(a1, 10n), +a10: T.Le(a2, 10n)) -> Draws(west, a1, a2, t, $low, $lst, $Turn4):
  match west:
    case True{}:
      %Equal.sym(Bool, U32.is_lt($Now, due(t)), False{}, now) : Draws(True{}, a1, a2, t, $low, $lst, G.lifting(False{}, _, Some{1n}, 2n, grain(), timer, $Now, due(t), 1n, pals(True{}, u, v), $Parts, tk, 4n, work(m0, Mill{a1, p1, t1}, Mill{a2, p2, t2}, ks, fs, Lift{timer, True{}, u, v}, bc, bi, bs, nb, $lst)))
      draw_west(a1, a2, $prs, $low, $lst, b, now, a1le, a10)
    case False{}:
      %Equal.sym(Bool, U32.is_lt($Now, due(t)), False{}, now) : Draws(False{}, a1, a2, t, $low, $lst, G.lifting(False{}, _, Some{1n}, 2n, grain(), timer, $Now, due(t), 1n, pals(False{}, u, v), $Parts, tk, 4n, work(m0, Mill{a1, p1, t1}, Mill{a2, p2, t2}, ks, fs, Lift{timer, False{}, u, v}, bc, bi, bs, nb, $lst)))
      draw_east(a1, a2, $prs, $low, $lst, b, now, a1le, a10)

def waits(west: Bool, +a1: Nat, +a2: Nat, $Prs, $Low, $Lst, +now: {U32.is_lt($Now, due(t)) == True{} : Bool}) -> {$Turn4 == G.Moved{lift(Lift{$Now, west, u, v}), $Work4} : G.Moved}:
  match west:
    case True{}:
      %Equal.sym(Bool, U32.is_lt($Now, due(t)), True{}, now) : {G.lifting(False{}, _, Some{1n}, 2n, grain(), timer, $Now, due(t), 1n, pals(True{}, u, v), $Parts, tk, 4n, work(m0, Mill{a1, p1, t1}, Mill{a2, p2, t2}, ks, fs, Lift{timer, True{}, u, v}, bc, bi, bs, nb, $lst)) == G.Moved{lift(Lift{$Now, True{}, u, v}), work(m0, Mill{a1, p1, t1}, Mill{a2, p2, t2}, ks, fs, Lift{timer, True{}, u, v}, bc, bi, bs, nb, $lst)} : G.Moved}
      {==}
    case False{}:
      %Equal.sym(Bool, U32.is_lt($Now, due(t)), True{}, now) : {G.lifting(False{}, _, Some{1n}, 2n, grain(), timer, $Now, due(t), 1n, pals(False{}, u, v), $Parts, tk, 4n, work(m0, Mill{a1, p1, t1}, Mill{a2, p2, t2}, ks, fs, Lift{timer, False{}, u, v}, bc, bi, bs, nb, $lst)) == G.Moved{lift(Lift{$Now, False{}, u, v}), work(m0, Mill{a1, p1, t1}, Mill{a2, p2, t2}, ks, fs, Lift{timer, False{}, u, v}, bc, bi, bs, nb, $lst)} : G.Moved}
      {==}
''')
print('\n'.join(out), end='')
