import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvManyPair.bend as Pa
import ./PulvTri.bend as F
import ./PulvTriTime.bend as Ti
import ./PyraLine.bend as Li
import ./Timing.bend as T

# The turn of the unloader between the second and the third pulverizer of PulvTri. It is due
# at least every 6th turn. Then it moves a scrap from the one with more to the one with less, so
# the second has room afterwards or the third has nine.
# Written by explore/pulver/proof/lift.py and pre.py.

# ---- What it moves ----


# The second has room, or the third has nine.
def Even(+b1: Nat, +b2: Nat) -> Data:
  M.Yes(Nat.is_lt(b1, 10n) || Nat.is_le(9n, b2))

def Draws(+west: Bool, +a1: Nat, +a2: Nat, +t: M.Timing, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: G.Moved) -> Type:
  &b1:Nat -> &b2:Nat -> &l2:F.Lift -> {r == G.Moved{F.lift(l2), F.work(m0, F.Mill{b1, p1, t1}, F.Mill{b2, p2, t2}, ks, fs, F.Lift{timer, west, u, v}, bc, bi, bs, nb, done, todo, sold)} : G.Moved} & M.Both({Nat.add(b1, b2) == Nat.add(a1, a2) : Nat}, M.Both(M.Both(T.Le(b1, 10n), T.Le(b2, 10n)), M.Both(Even(b1, b2), Ti.Timed(t, 6n, Ti.timer_of(l2)))))


def draw_west0(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(True{}, 0n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{0n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (0n, (0n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, u, v}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case 1n:
      (1n, (0n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (1n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (1n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (1n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (1n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (1n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (1n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (1n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (1n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (1n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(True{}, 0n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{0n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_west1(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(True{}, 1n, 1n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{1n, p1, t1}, F.Mill{1n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(True{}, 1n, 1n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 3n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 3n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 3n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{1n, p1, t1}, F.Mill{1n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (1n, (1n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(True{}, 1n, 1n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 3n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 3n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 3n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{1n, p1, t1}, F.Mill{1n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (1n, (1n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_west1(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(True{}, 1n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{1n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (0n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      tie_west1(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 2n:
      (2n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (2n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (2n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (2n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (2n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (2n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (2n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (2n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (2n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(True{}, 1n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{1n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_west2(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(True{}, 2n, 2n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{2n, p1, t1}, F.Mill{2n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(True{}, 2n, 2n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 6n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 6n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 6n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{2n, p1, t1}, F.Mill{2n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (2n, (2n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(True{}, 2n, 2n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 6n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 6n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 6n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{2n, p1, t1}, F.Mill{2n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (2n, (2n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_west2(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(True{}, 2n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{2n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (1n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (1n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      tie_west2(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 3n:
      (3n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (3n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (3n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (3n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (3n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (3n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (3n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (3n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(True{}, 2n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{2n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_west3(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(True{}, 3n, 3n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{3n, p1, t1}, F.Mill{3n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(True{}, 3n, 3n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 9n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 9n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 9n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{3n, p1, t1}, F.Mill{3n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (3n, (3n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(True{}, 3n, 3n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 9n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 9n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 9n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{3n, p1, t1}, F.Mill{3n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (3n, (3n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_west3(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(True{}, 3n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{3n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (2n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (2n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (2n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      tie_west3(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 4n:
      (4n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (4n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (4n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (4n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (4n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (4n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (4n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(True{}, 3n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{3n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_west4(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(True{}, 4n, 4n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{4n, p1, t1}, F.Mill{4n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(True{}, 4n, 4n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 12n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 12n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 12n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{4n, p1, t1}, F.Mill{4n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (4n, (4n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(True{}, 4n, 4n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 12n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 12n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 12n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{4n, p1, t1}, F.Mill{4n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (4n, (4n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_west4(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(True{}, 4n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{4n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (3n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (3n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (3n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (3n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      tie_west4(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 5n:
      (5n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (5n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (5n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (5n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (5n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (5n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(True{}, 4n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{4n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_west5(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(True{}, 5n, 5n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{5n, p1, t1}, F.Mill{5n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(True{}, 5n, 5n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 15n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 15n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 15n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{5n, p1, t1}, F.Mill{5n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (5n, (5n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(True{}, 5n, 5n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 15n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 15n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 15n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{5n, p1, t1}, F.Mill{5n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (5n, (5n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_west5(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(True{}, 5n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{5n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (4n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (4n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (4n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (4n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (4n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      tie_west5(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 6n:
      (6n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (6n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (6n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (6n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (6n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(True{}, 5n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{5n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_west6(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(True{}, 6n, 6n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{6n, p1, t1}, F.Mill{6n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(True{}, 6n, 6n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 18n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 18n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 18n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{6n, p1, t1}, F.Mill{6n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (6n, (6n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(True{}, 6n, 6n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 18n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 18n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 18n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{6n, p1, t1}, F.Mill{6n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (6n, (6n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_west6(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(True{}, 6n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{6n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (5n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (5n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (5n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (5n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (5n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (5n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      tie_west6(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 7n:
      (7n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (7n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (7n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (7n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(True{}, 6n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{6n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_west7(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(True{}, 7n, 7n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{7n, p1, t1}, F.Mill{7n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(True{}, 7n, 7n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 21n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 21n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 21n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{7n, p1, t1}, F.Mill{7n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (7n, (7n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(True{}, 7n, 7n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 21n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 21n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 21n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{7n, p1, t1}, F.Mill{7n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (7n, (7n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_west7(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(True{}, 7n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{7n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (6n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (6n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (6n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (6n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (6n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (6n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (6n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      tie_west7(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 8n:
      (8n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (8n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (8n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(True{}, 7n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{7n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_west8(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(True{}, 8n, 8n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{8n, p1, t1}, F.Mill{8n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(True{}, 8n, 8n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 24n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 24n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 24n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{8n, p1, t1}, F.Mill{8n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (8n, (8n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(True{}, 8n, 8n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 24n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 24n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 24n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{8n, p1, t1}, F.Mill{8n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (8n, (8n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_west8(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(True{}, 8n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{8n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (7n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (7n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (7n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (7n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (7n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (7n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (7n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (7n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      tie_west8(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 9n:
      (9n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (9n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(True{}, 8n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{8n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_west9(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(True{}, 9n, 9n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{9n, p1, t1}, F.Mill{9n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(True{}, 9n, 9n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 27n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 27n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 27n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{9n, p1, t1}, F.Mill{9n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (9n, (9n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(True{}, 9n, 9n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{2n, Game.East{}, 1n+v, 27n, True{}, True{}}, B.Stat{1n, Game.West{}, 1n+u, 27n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{2n, Game.East{}, 1n+v, 27n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{9n, p1, t1}, F.Mill{9n, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (9n, (9n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_west9(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(True{}, 9n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{9n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (8n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (8n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (8n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (8n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (8n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (8n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (8n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (8n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (8n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      tie_west9(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 10n:
      (10n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(True{}, 9n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{9n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def draw_west10(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(True{}, 10n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{10n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (9n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (9n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (9n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (9n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (9n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (9n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (9n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (9n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (9n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (9n, (10n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (10n, (10n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, u, v}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case 11n++i:
      Empty.absurd(Draws(True{}, 10n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{10n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def draw_west(a1: Nat, +a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a1le: T.Le(a1, 10n), +a10: T.Le(a2, 10n)) -> Draws(True{}, a1, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a1:
    case 0n:
      draw_west0(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 1n:
      draw_west1(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 2n:
      draw_west2(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 3n:
      draw_west3(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 4n:
      draw_west4(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 5n:
      draw_west5(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 6n:
      draw_west6(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 7n:
      draw_west7(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 8n:
      draw_west8(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 9n:
      draw_west9(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 10n:
      draw_west10(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 11n++i:
      Empty.absurd(Draws(True{}, 11n+i, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{11n+i, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a1le))

def draw_east0(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(False{}, 0n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{0n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (0n, (0n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, u, v}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case 1n:
      (1n, (0n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (1n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (1n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (1n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (1n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (1n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (1n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (1n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (1n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (1n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(False{}, 0n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{0n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_east1(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(False{}, 1n, 1n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{1n, p1, t1}, F.Mill{1n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(False{}, 1n, 1n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 3n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 3n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 3n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{1n, p1, t1}, F.Mill{1n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (1n, (1n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(False{}, 1n, 1n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 3n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 3n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 3n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{1n, p1, t1}, F.Mill{1n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (1n, (1n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_east1(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(False{}, 1n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{1n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (0n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      tie_east1(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 2n:
      (2n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (2n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (2n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (2n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (2n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (2n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (2n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (2n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (2n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(False{}, 1n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{1n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_east2(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(False{}, 2n, 2n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{2n, p1, t1}, F.Mill{2n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(False{}, 2n, 2n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 6n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 6n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 6n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{2n, p1, t1}, F.Mill{2n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (2n, (2n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(False{}, 2n, 2n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 6n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 6n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 6n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{2n, p1, t1}, F.Mill{2n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (2n, (2n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_east2(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(False{}, 2n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{2n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (1n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (1n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      tie_east2(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 3n:
      (3n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (3n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (3n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (3n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (3n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (3n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (3n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (3n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(False{}, 2n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{2n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_east3(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(False{}, 3n, 3n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{3n, p1, t1}, F.Mill{3n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(False{}, 3n, 3n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 9n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 9n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 9n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{3n, p1, t1}, F.Mill{3n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (3n, (3n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(False{}, 3n, 3n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 9n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 9n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 9n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{3n, p1, t1}, F.Mill{3n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (3n, (3n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_east3(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(False{}, 3n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{3n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (2n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (2n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (2n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      tie_east3(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 4n:
      (4n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (4n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (4n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (4n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (4n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (4n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (4n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(False{}, 3n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{3n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_east4(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(False{}, 4n, 4n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{4n, p1, t1}, F.Mill{4n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(False{}, 4n, 4n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 12n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 12n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 12n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{4n, p1, t1}, F.Mill{4n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (4n, (4n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(False{}, 4n, 4n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 12n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 12n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 12n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{4n, p1, t1}, F.Mill{4n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (4n, (4n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_east4(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(False{}, 4n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{4n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (3n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (3n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (3n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (3n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      tie_east4(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 5n:
      (5n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (5n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (5n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (5n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (5n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (5n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(False{}, 4n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{4n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_east5(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(False{}, 5n, 5n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{5n, p1, t1}, F.Mill{5n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(False{}, 5n, 5n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 15n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 15n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 15n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{5n, p1, t1}, F.Mill{5n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (5n, (5n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(False{}, 5n, 5n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 15n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 15n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 15n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{5n, p1, t1}, F.Mill{5n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (5n, (5n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_east5(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(False{}, 5n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{5n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (4n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (4n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (4n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (4n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (4n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      tie_east5(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 6n:
      (6n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (6n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (6n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (6n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (6n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(False{}, 5n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{5n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_east6(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(False{}, 6n, 6n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{6n, p1, t1}, F.Mill{6n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(False{}, 6n, 6n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 18n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 18n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 18n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{6n, p1, t1}, F.Mill{6n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (6n, (6n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(False{}, 6n, 6n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 18n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 18n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 18n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{6n, p1, t1}, F.Mill{6n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (6n, (6n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_east6(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(False{}, 6n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{6n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (5n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (5n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (5n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (5n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (5n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (5n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      tie_east6(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 7n:
      (7n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (7n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (7n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (7n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(False{}, 6n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{6n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_east7(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(False{}, 7n, 7n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{7n, p1, t1}, F.Mill{7n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(False{}, 7n, 7n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 21n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 21n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 21n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{7n, p1, t1}, F.Mill{7n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (7n, (7n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(False{}, 7n, 7n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 21n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 21n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 21n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{7n, p1, t1}, F.Mill{7n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (7n, (7n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_east7(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(False{}, 7n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{7n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (6n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (6n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (6n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (6n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (6n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (6n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (6n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      tie_east7(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 8n:
      (8n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (8n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (8n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(False{}, 7n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{7n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_east8(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(False{}, 8n, 8n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{8n, p1, t1}, F.Mill{8n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(False{}, 8n, 8n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 24n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 24n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 24n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{8n, p1, t1}, F.Mill{8n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (8n, (8n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(False{}, 8n, 8n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 24n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 24n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 24n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{8n, p1, t1}, F.Mill{8n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (8n, (8n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_east8(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(False{}, 8n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{8n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (7n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (7n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (7n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (7n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (7n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (7n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (7n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (7n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      tie_east8(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 9n:
      (9n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (9n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(False{}, 8n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{8n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def tie_east9(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +e: {Nat.is_lt(u, v) == c : Bool}) -> Draws(False{}, 9n, 9n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{9n, p1, t1}, F.Mill{9n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match c:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), True{}, e) : Draws(False{}, 9n, 9n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 27n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 27n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 27n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{9n, p1, t1}, F.Mill{9n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (9n, (9n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), True{}, Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(u, v), False{}, e) : Draws(False{}, 9n, 9n, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.sorted_move(1n, B.ins(_, B.Stat{1n, Game.West{}, 1n+v, 27n, True{}, True{}}, B.Stat{2n, Game.East{}, 1n+u, 27n, True{}, True{}}, Nil{}, q => G.insert(30n, B.Stat{1n, Game.West{}, 1n+v, 27n, True{}, True{}}, Nil{})), (timer + F.unit(t) : U32), F.due(t), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{9n, p1, t1}, F.Mill{9n, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      (9n, (9n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, Nat.add(M.ones(Nat.is_lt(1n+u, 1n+u)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+u)), 0n)), Nat.add(M.ones(Nat.is_lt(1n+u, 1n+v)), Nat.add(M.ones(Nat.is_lt(1n+v, 1n+v)), 0n))}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))

def draw_east9(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(False{}, 9n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{9n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (8n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (8n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (8n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (8n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (8n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (8n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (8n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (8n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (8n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      tie_east9(Nat.is_lt(u, v), t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, {==})
    case 10n:
      (10n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), True{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 11n++i:
      Empty.absurd(Draws(False{}, 9n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{9n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def draw_east10(a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a10: T.Le(a2, 10n)) -> Draws(False{}, 10n, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{10n, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a2:
    case 0n:
      (9n, (1n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 1n:
      (9n, (2n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 2n:
      (9n, (3n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 3n:
      (9n, (4n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 4n:
      (9n, (5n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 5n:
      (9n, (6n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 6n:
      (9n, (7n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 7n:
      (9n, (8n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 8n:
      (9n, (9n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 9n:
      (9n, (10n, (F.Lift{((timer + F.unit(t) : U32) - F.due(t) : U32), False{}, 0n, 0n}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.over_low(t, timer, b, now))))))))
    case 10n:
      (10n, (10n, (F.Lift{M.lower((timer + F.unit(t) : U32), F.due(t)), False{}, u, v}, ({==}, ({==}, (({==}, {==}), ({==}, Ti.held_low(t, timer))))))))
    case 11n++i:
      Empty.absurd(Draws(False{}, 10n, 11n+i, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{10n, p1, t1}, F.Mill{11n+i, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a10))

def draw_east(a1: Nat, +a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a1le: T.Le(a1, 10n), +a10: T.Le(a2, 10n)) -> Draws(False{}, a1, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match a1:
    case 0n:
      draw_east0(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 1n:
      draw_east1(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 2n:
      draw_east2(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 3n:
      draw_east3(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 4n:
      draw_east4(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 5n:
      draw_east5(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 6n:
      draw_east6(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 7n:
      draw_east7(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 8n:
      draw_east8(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 9n:
      draw_east9(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 10n:
      draw_east10(a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a10)
    case 11n++i:
      Empty.absurd(Draws(False{}, 11n+i, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, False{}, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{11n+i, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold))), M.clash(a1le))

def draw_any(west: Bool, +a1: Nat, +a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}, +a1le: T.Le(a1, 10n), +a10: T.Le(a2, 10n)) -> Draws(west, a1, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.update(Some{G.Lifter{Some{1n}, 2n, F.grain(), F.unit(t), F.due(t)}}, F.lift(F.Lift{timer, west, u, v}), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, west, u, v}, bc, bi, bs, nb, done, todo, sold))):
  match west:
    case True{}:
      %Equal.sym(Bool, U32.is_lt((timer + F.unit(t) : U32), F.due(t)), False{}, now) : Draws(True{}, a1, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, _, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      draw_west(a1, a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a1le, a10)
    case False{}:
      %Equal.sym(Bool, U32.is_lt((timer + F.unit(t) : U32), F.due(t)), False{}, now) : Draws(False{}, a1, a2, t, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, G.lifting(False{}, _, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)))
      draw_east(a1, a2, t, sp, s2, c0, c1, c2, m0, p1, t1, p2, t2, ks, fs, timer, u, v, bc, bi, bs, nb, tk, done, todo, sold, b, now, a1le, a10)

def waits(west: Bool, +a1: Nat, +a2: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +p1: U32, +t1: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +timer: U32, +u: Nat, +v: Nat, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == True{} : Bool}) -> {G.update(Some{G.Lifter{Some{1n}, 2n, F.grain(), F.unit(t), F.due(t)}}, F.lift(F.Lift{timer, west, u, v}), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, west, u, v}, bc, bi, bs, nb, done, todo, sold)) == G.Moved{F.lift(F.Lift{(timer + F.unit(t) : U32), west, u, v}), F.work(m0, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, west, u, v}, bc, bi, bs, nb, done, todo, sold)} : G.Moved}:
  match west:
    case True{}:
      %Equal.sym(Bool, U32.is_lt((timer + F.unit(t) : U32), F.due(t)), True{}, now) : {G.lifting(False{}, _, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(True{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)) == G.Moved{F.lift(F.Lift{(timer + F.unit(t) : U32), True{}, u, v}), F.work(m0, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, True{}, u, v}, bc, bi, bs, nb, done, todo, sold)} : G.Moved}
      {==}
    case False{}:
      %Equal.sym(Bool, U32.is_lt((timer + F.unit(t) : U32), F.due(t)), True{}, now) : {G.lifting(False{}, _, Some{1n}, 2n, F.grain(), timer, (timer + F.unit(t) : U32), F.due(t), 1n, F.pals(False{}, u, v), F.parts(t, sp, s2, c0, c1, c2), tk, 4n, F.work(m0, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)) == G.Moved{F.lift(F.Lift{(timer + F.unit(t) : U32), False{}, u, v}), F.work(m0, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, F.Lift{timer, False{}, u, v}, bc, bi, bs, nb, done, todo, sold)} : G.Moved}
      {==}
