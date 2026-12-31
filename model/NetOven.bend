import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Machine.bend as M
import ./NetCook.bend as Co
import ./NetFlow.bend as Fl
import ./NetPan.bend as Pa
import ./NetSeam.bend as N
import ./NetState.bend as S
import ./Order.bend as Or
import ./Oven.bend as Ov
import ./Timing.bend as T

# The visit of a smelter in any print, as one step of the state.

# It has power, runs at full heat and isn't full.
def ready(+k: B.Tick, +x: S.Stove) -> Bool:
  True{} && (B.warm_of(k) && Nat.is_lt(S.v_made(x), 10n))

def pot(x: S.Stove, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +l: Nat, +d: Nat) -> S.Stove:
  match x:
    case S.Stove{coal, sand, made, prog, turn0, left, seen, did, from}:
      S.Stove{a, s, m, q, turn, l, True{}, d, from}

# a, s, m, q, l: coal, sand, silicon, progress and steps left after the visit; d: 1 if it worked;
# n silicon went out, which leaves the blocks ys and td still to come.
def OvenStep(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +k: B.Tick, +i: Nat, +near: +List<B.Way>, +ws: +List<B.Way>, +rope: +List<Nat>, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +x: S.Stove, +r: B.Work) -> Data:
  Sigma<&2, &2, Nat, +a => Sigma<&2, &2, Nat, +s => Sigma<&2, &2, Nat, +m => Sigma<&2, &2, U32, +q => Sigma<&2, &2, Nat, +turn => Sigma<&2, &2, Nat, +l => Sigma<&2, &2, Nat, +d => Sigma<&2, &2, Nat, +n =>
    Sigma<&2, &2, +List<S.Spot>, +ys => Sigma<&2, &2, +List<Nat>, +td =>
      M.Both({r == S.work(b, S.set(i, S.OnStove{pot(x, a, s, m, q, turn, l, d)}, ys), i <> done, td, sold) : B.Work},
        M.Both(Co.Did(t, ready(k, x), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_left(x), S.v_prog(x), a, s, Nat.add(m, n), l, q, d), M.Both(Cr.Craft(t, l, q),
          M.Both(Co.Fired(B.fire_of(k), m, n, Pa.Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}), M.Both(Co.Handed(Pa.Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}, S.v_made(x), Nat.add(m, n), n), Pa.Poured(n, rope, zs, todo, ys, td))))))>>>>>>>>>>

def pot_cell(+b: N.Beat, x: S.Stove, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +l: Nat, +d: Nat) -> {B.Smelt{a, s, m, q, turn} == S.cell(b, S.OnStove{pot(x, a, s, m, q, turn, l, d)}) : B.Cell}:
  match x:
    case S.Stove{c0, s0, made, prog, turn0, left, seen, did, from}:
      {==}

def pot_up(+b: N.Beat, x: S.Stove, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +l: Nat, +d: Nat) -> M.No(B.cell_asleep(S.cell(b, S.OnStove{pot(x, a, s, m, q, turn, l, d)}))):
  match x:
    case S.Stove{c0, s0, made, prog, turn0, left, seen, did, from}:
      {==}

def ends(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +k: B.Tick, +i: Nat, +near: +List<B.Way>, +ws: +List<B.Way>, +rope: +List<Nat>, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +x: S.Stove, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +v: B.Work, +l: Nat, +d: Nat, +n: Nat,
  +did: Co.Did(t, ready(k, x), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_left(x), S.v_prog(x), a, s, Nat.add(m, n), l, q, d), +cr: Cr.Craft(t, l, q),
  +fi: Co.Fired(B.fire_of(k), m, n, Pa.Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}), +ha: Co.Handed(Pa.Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}, S.v_made(x), Nat.add(m, n), n), g: Pa.Gave(Pa.Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}, n, v)) -> OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, B.Moved{B.Smelt{a, s, m, q, turn}, v})):
  (+ys, (+td, (+e, (pl, po)))) = g
  %Equal.sym(B.Work, v, S.work(b, ys, done, td, sold), e) : OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, B.Moved{B.Smelt{a, s, m, q, turn}, _}))
  (a, (s, (m, (q, (turn, (l, (d, (n, (ys, (td, (Fl.settled(b, ys, done, td, sold, i, S.OnStove{pot(x, a, s, m, q, turn, l, d)}, B.Smelt{a, s, m, q, turn}, pot_cell(b, x, a, s, m, q, turn, l, d), pot_up(b, x, a, s, m, q, turn, l, d)),
    (did, (cr, (fi, (ha, po)))))))))))))))

def cooked(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +k: B.Tick, +i: Nat, +near: +List<B.Way>, +ws: +List<B.Way>, +rope: +List<Nat>, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +x: S.Stove, r: B.Moved, h: Co.Cooks(Pa.Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}, t, ready(k, x), B.fire_of(k), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_left(x), S.v_prog(x), r)) -> OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, r)):
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +v}:
      (+l, (+d, (+n, (+did, (+cr, (+fi, (+ha, gave))))))) = h
      ends(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, a, s, m, q, turn, v, l, d, n, did, cr, fi, ha, gave)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +v}:
      Empty.absurd(OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, v})), h)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +v}:
      Empty.absurd(OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, v})), h)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +v}:
      Empty.absurd(OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, v})), h)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +v}:
      Empty.absurd(OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, B.Moved{B.Flips{q0, q1, q2, q3}, v})), h)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +v}:
      Empty.absurd(OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, B.Moved{B.Lift{q0, q1, q2}, v})), h)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +v}:
      Empty.absurd(OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, v})), h)
    case B.Moved{B.Still{}, +v}:
      Empty.absurd(OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, B.Moved{B.Still{}, v})), h)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +v}:
      Empty.absurd(OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, B.Moved{B.Belt{q0, q1, q2}, v})), h)

def oven_update(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +k: B.Tick, +i: Nat, +near: +List<B.Way>, x: S.Stove, +w: B.Work) ->
    {B.dump(B.fire_of(k), ps, k, i, near, B.cook(ready(k, x), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_prog(x), S.v_turn(x), Cr.gain(t), Cr.full(t), ps, k, i, near, w)) == B.update(Some{S.oven(t, near)}, S.cell(b, S.OnStove{x}), ps, k, i, w) : B.Moved}:
  match x:
    case S.Stove{c0, s0, made, prog, turn0, left, seen, did, from}:
      {==}

law oven_goes:
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +b: N.Beat
  for +k: B.Tick
  for +i: Nat
  for +ws: +List<B.Way>
  for +rope: +List<Nat>
  for +zs: +List<S.Spot>
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +x: S.Stove
  for +p: B.Part
  for +g: {S.get(zs, i) == Some{S.OnStove{x}} : Maybe<&2, S.Spot>}
  for +q: {List.get(&2, B.Part, ps, i) == Some{p} : Maybe<&2, B.Part>}
  for +ft: S.Fit(t, S.AStove{}, p)
  for +cr: Cr.Craft(t, S.v_left(x), S.v_prog(x))
  for +pl: Pa.OvenPlan(t, ps, S.kinds(zs), i, S.near_of(p), ws, rope)
  OvenStep(t, ps, b, k, i, S.near_of(p), ws, rope, zs, done, todo, sold, x, Or.next(ps, k, S.work(b, zs, done, i <> todo, sold)))

def oven_goes(t, ps, b, k, i, ws, rope, zs, done, todo, sold, x, p, g, q, ft, cr, pl):
  +w = {S.work(b, zs, done, todo, sold) : B.Work}
  +near = {S.near_of(p) : +List<B.Way>}
  %Equal.sym(B.Work, Or.next(ps, k, S.work(b, zs, done, i <> todo, sold)), B.settle(i, B.update(Some{p}, S.cell(b, S.OnStove{x}), ps, k, i, w)), Fl.next_is(ps, k, b, zs, done, i, todo, sold, S.OnStove{x}, p, g, q)) : OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, _)
  %Equal.sym(B.Part, p, S.oven(t, S.near_of(p)), ft) : OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, B.update(Some{_}, S.cell(b, S.OnStove{x}), ps, k, i, w)))
  %oven_update(t, ps, b, k, i, near, x, w) : OvenStep(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.settle(i, _))
  cooked(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, B.dump(B.fire_of(k), ps, k, i, near, B.cook(ready(k, x), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_prog(x), S.v_turn(x), Cr.gain(t), Cr.full(t), ps, k, i, near, w)),
    Co.cooks_is(Pa.Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}, t, ready(k, x), B.fire_of(k), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_left(x), S.v_prog(x), S.v_turn(x), w, cr, Pa.gave_none(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, pl)))
