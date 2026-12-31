import Base
import ./Blocks.bend as B
import ./ChainGlassOrder.bend as Co
import ./ChainGlassPlant.bend as Pl
import ./ChainGlassSteps.bend as Cs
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

# What the outside brings to the 4x2 of ChainGlassPlant.bend at the start of a tick, and what that does to the
# update order. Fr, Went and what holds for any belt are those of PyraFeed.bend. The inlets in order: scrap, lead.
# Written by explore/chains2/gen/gen_feed.py.

def feeds(+c0: Bool, +c1: Bool) -> +List<G.Feed>:
  [G.Feed{Some{5n}, Game.North{}, 8n, 3n, R.Rate{M.ones(c0), 0n}}, G.Feed{Some{6n}, Game.West{}, 9n, 0n, R.Rate{M.ones(c1), 0n}}]

# ---- The feed of block 5 ----

def gives_5.at(ok: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +eo: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, B.supply(8n), 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)) == On.gave(ok, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.push(b), low, 0n}, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), None{}, (%eo : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(_, G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, B.supply(8n), 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%eo : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(_, G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, B.supply(8n), 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)) == Some{Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.push(b), low, 0n}, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{5n}, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold))} == Some{Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.push(b), low, 0n}, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_5(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, B.supply(8n), 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)) == On.gave(lv && ok, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.push(b), low, 0n}, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, B.supply(8n), 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, B.supply(8n), 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)) == On.gave(ok, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.push(b), low, 0n}, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)) : Maybe<&2, G.Work>}
      gives_5.at(ok, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, b, low, n, e2, Li.enter(b, 3n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_5(m: Nat, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(m, Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, 8n, 1n, 3n, G.Fill{level, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)}) == G.Fill{level, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)} : G.Fill}:
  match m:
    case 0n:
      {==}
    case 1n+qz:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, B.supply(8n), 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, B.supply(8n), 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)) == On.gave(_, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.push(b), low, 0n}, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)) : Maybe<&2, G.Work>}; ripe_5(Nat.is_le(1n, level), Li.takes(b, low), tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(qz, Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, 8n, 1n, 3n, G.fed(_, level, 1n, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold))) == G.Fill{level, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)} : G.Fill}
      stuck_5(qz, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, b, low, n, level, count, h)

def same_5(r: Fe.Fr, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) -> {G.Fill{Fe.level_of(r), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, Fe.belt_of(r), D, O, x0, x1, done, M.wake(Fe.woke(Fe.went(r), 0n), 5n, M.wake(Nat.is_eq(n, 60n), 5n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, Fe.belt_of(Fe.more(r)), D, O, x0, x1, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 5n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 5n, M.wake(Nat.is_eq(n, 60n), 5n, todo)), M.wake(Nat.is_eq(n, 60n), 5n, todo), Fe.wakes(k, n, 5n, todo)) :
        {G.Fill{lv, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b2, low2, n2}, D, O, x0, x1, done, _, sold)} == G.Fill{lv, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b2, low2, n2}, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)} : G.Fill}
      {==}

def End_5(+m: Nat, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(m, Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, 8n, 1n, 3n, G.Fill{level, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, Fe.belt_of(r), D, O, x0, x1, done, M.wake(Fe.woke(Fe.went(r), n), 5n, todo), sold)} : G.Fill}, Fe.Went(rs, most, level, b, low, n, r))>

def step_5(+m: Nat, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat, +eo: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, most),
  nx: End_5(m, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, most)) -> End_5(1n+m, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, b, low, n, level, count, rs, most):
  (+r, eh) = nx
  (+qz, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, B.supply(8n), 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)), Some{Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.push(b), low, 0n}, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)}, (%eo : {G.ripe_give(Nat.is_le(1n, level), Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, B.supply(8n), 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold)) == On.gave(_, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.push(b), low, 0n}, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)) : Maybe<&2, G.Work>}; ripe_5(Nat.is_le(1n, level), Li.takes(b, low), tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(m, Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, 8n, 1n, 3n, G.fed(_, level, 1n, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, Fe.belt_of(Fe.more(r)), D, O, x0, x1, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 5n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(m, Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, 8n, 1n, 3n, G.Fill{Nat.sub(level, 1n), 1n+count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.push(b), low, 0n}, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, Fe.belt_of(r), D, O, x0, x1, done, M.wake(Fe.woke(Fe.went(r), 0n), 5n, M.wake(Nat.is_eq(n, 60n), 5n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, Fe.belt_of(Fe.more(r)), D, O, x0, x1, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 5n, todo), sold)}, qz, same_5(r, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, n))),
    Fe.went_on(r, rs, most, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_5.at(m: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +eo: {Fe.open(level, b, low) == ok : Bool}) -> End_5(m, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, b, low, n, level, count, rs, most):
  match m ok:
    case +m False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_5(m, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, b, low, n, level, count, eo), ((({==}, ({==}, ({==}, {==}))), eo))))
    case 0n True{}:
      Empty.absurd(End_5(0n, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, b, low, n, level, count, rs, most), Fe.no_room(b, low, en))
    case 1n++qz True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), eo) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), eo) : M.Yes(Li.takes(b, low))}
      +kp = {Ta.k_push(rs, speed, most, True{}, okT, b, low, wt, k, Fe.and_true(Li.takes(b, low), tk)) : Ta.K(rs, Li.push(b), low, most)}
      step_5(qz, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, todo, sold, b, low, n, level, count, rs, most, eo, l, tk, kp,
        rounds_5.at(qz, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, most, kp, Fe.room_more(qz, b, low, Fe.push_count(b, low, tk), en), {==}))

def Filled_5(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{5n}, Game.North{}, 8n, 3n, R.Rate{M.ones(came), 0n}}, Cs.parts(tm, late, np, nb), t, level, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, Fe.belt_of(r), D, O, x0, x1, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 5n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_5(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, en: End_5(6n, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most)) -> Filled_5(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, todo, b, low, n, level, came, rs, most):
  (+r, eh) = en
  (+qz, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Cs.parts(tm, late, np, nb), t, Some{5n}, Game.North{}, 8n, 1n, 3n, G.Fill{Nat.add(M.ones(came), level), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, n}, D, O, x0, x1, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, Fe.belt_of(r), D, O, x0, x1, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 5n, todo), 0n)}, qz) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, Fe.belt_of(r), D, O, x0, x1, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 5n, todo), 0n)} : G.Fill}; {==}), w))

def filled_5(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_5(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, todo, b, low, n, level, came, rs, most):
  capped_5(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, todo, b, low, n, level, came, rs, most, rounds_5.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, D, O, x0, x1, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, wt, k, {==}, {==}))

# ---- The feed of block 6 ----

def gives_6.at(ok: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +eo: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, B.supply(9n), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)) == On.gave(ok, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.push(b), low, 0n}, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), None{}, (%eo : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, B.supply(9n), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%eo : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, B.supply(9n), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)) == Some{Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.push(b), low, 0n}, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{6n}, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold))} == Some{Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.push(b), low, 0n}, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_6(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, B.supply(9n), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)) == On.gave(lv && ok, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.push(b), low, 0n}, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, B.supply(9n), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, B.supply(9n), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)) == On.gave(ok, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.push(b), low, 0n}, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}
      gives_6.at(ok, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, b, low, n, e2, Li.enter(b, 0n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_6(m: Nat, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(m, Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, 9n, 1n, 0n, G.Fill{level, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)}) == G.Fill{level, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)} : G.Fill}:
  match m:
    case 0n:
      {==}
    case 1n+qz:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, B.supply(9n), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, B.supply(9n), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)) == On.gave(_, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.push(b), low, 0n}, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}; ripe_6(Nat.is_le(1n, level), Li.takes(b, low), tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(qz, Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, 9n, 1n, 0n, G.fed(_, level, 1n, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold))) == G.Fill{level, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)} : G.Fill}
      stuck_6(qz, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, b, low, n, level, count, h)

def same_6(r: Fe.Fr, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) -> {G.Fill{Fe.level_of(r), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, Fe.belt_of(r), O, x0, x1, done, M.wake(Fe.woke(Fe.went(r), 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, Fe.belt_of(Fe.more(r)), O, x0, x1, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), M.wake(Nat.is_eq(n, 60n), 6n, todo), Fe.wakes(k, n, 6n, todo)) :
        {G.Fill{lv, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b2, low2, n2}, O, x0, x1, done, _, sold)} == G.Fill{lv, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b2, low2, n2}, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : G.Fill}
      {==}

def End_6(+m: Nat, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(m, Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, 9n, 1n, 0n, G.Fill{level, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, Fe.belt_of(r), O, x0, x1, done, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), sold)} : G.Fill}, Fe.Went(rs, most, level, b, low, n, r))>

def step_6(+m: Nat, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat, +eo: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, most),
  nx: End_6(m, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, most)) -> End_6(1n+m, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, b, low, n, level, count, rs, most):
  (+r, eh) = nx
  (+qz, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, B.supply(9n), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)), Some{Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.push(b), low, 0n}, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)}, (%eo : {G.ripe_give(Nat.is_le(1n, level), Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, B.supply(9n), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold)) == On.gave(_, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.push(b), low, 0n}, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}; ripe_6(Nat.is_le(1n, level), Li.takes(b, low), tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(m, Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, 9n, 1n, 0n, G.fed(_, level, 1n, count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, Fe.belt_of(Fe.more(r)), O, x0, x1, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(m, Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, 9n, 1n, 0n, G.Fill{Nat.sub(level, 1n), 1n+count, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.push(b), low, 0n}, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, Fe.belt_of(r), O, x0, x1, done, M.wake(Fe.woke(Fe.went(r), 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, Fe.belt_of(Fe.more(r)), O, x0, x1, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)}, qz, same_6(r, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, n))),
    Fe.went_on(r, rs, most, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_6.at(m: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +eo: {Fe.open(level, b, low) == ok : Bool}) -> End_6(m, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, b, low, n, level, count, rs, most):
  match m ok:
    case +m False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_6(m, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, b, low, n, level, count, eo), ((({==}, ({==}, ({==}, {==}))), eo))))
    case 0n True{}:
      Empty.absurd(End_6(0n, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, b, low, n, level, count, rs, most), Fe.no_room(b, low, en))
    case 1n++qz True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), eo) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), eo) : M.Yes(Li.takes(b, low))}
      +kp = {Ta.k_push(rs, speed, most, True{}, okT, b, low, wt, k, Fe.and_true(Li.takes(b, low), tk)) : Ta.K(rs, Li.push(b), low, most)}
      step_6(qz, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, todo, sold, b, low, n, level, count, rs, most, eo, l, tk, kp,
        rounds_6.at(qz, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, most, kp, Fe.room_more(qz, b, low, Fe.push_count(b, low, tk), en), {==}))

def Filled_6(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{6n}, Game.West{}, 9n, 0n, R.Rate{M.ones(came), 0n}}, Cs.parts(tm, late, np, nb), t, level, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, Fe.belt_of(r), O, x0, x1, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_6(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, en: End_6(6n, tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most)) -> Filled_6(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, todo, b, low, n, level, came, rs, most):
  (+r, eh) = en
  (+qz, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Cs.parts(tm, late, np, nb), t, Some{6n}, Game.West{}, 9n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, n}, O, x0, x1, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, Fe.belt_of(r), O, x0, x1, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)}, qz) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, Fe.belt_of(r), O, x0, x1, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), 0n)} : G.Fill}; {==}), w))

def filled_6(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_6(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, todo, b, low, n, level, came, rs, most):
  capped_6(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, todo, b, low, n, level, came, rs, most, rounds_6.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, O, x0, x1, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, wt, k, {==}, {==}))

# ---- The order ----

def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{}, todo, s, 7n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 44n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.K{44n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{7n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{7n}}, T.Claim{T.V{1n}, T.K{1n}}], [Tu.tally(todo, Tu.Each{}), o, s], (h, (h, (go, Unit{}))), {==})

def ord_woke_5(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Co.Ord(44n, Nil{}, todo, u0, u1, u5, u6, u7, v5, v6, v7, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Co.Ord(44n, Nil{}, M.wake(woke, 5n, todo), u0, u1, Nat.add(u5, M.ones(woke)), u6, u7, Nat.add(v5, M.ones(woke)), v6, v7, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h5, r2) = r1
  (h6, r3) = r2
  (h7, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  +room = {Or.room_wake(woke, 5n, Nil{}, todo, s, s2, 7n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 5n, todo), s2, 7n)}
  (Or.none_more(Tu.Of{0n}, woke, 5n, Nil{}, todo, 1n, u0, {==}, h0), (Or.none_more(Tu.Of{1n}, woke, 5n, Nil{}, todo, 1n, u1, {==}, h1), (Or.one_more(woke, 5n, Nil{}, todo, v5, u5, {==}, h5), (Or.none_more(Tu.Of{6n}, woke, 5n, Nil{}, todo, v6, u6, {==}, h6), (Or.none_more(Tu.Of{7n}, woke, 5n, Nil{}, todo, v7, u7, {==}, h7), (Or.none_more(Tu.Past{11n}, woke, 5n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 5n, todo), s2, o, room, go))))))))

def ord_woke_6(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Co.Ord(44n, Nil{}, todo, u0, u1, u5, u6, u7, v5, v6, v7, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Co.Ord(44n, Nil{}, M.wake(woke, 6n, todo), u0, u1, u5, Nat.add(u6, M.ones(woke)), u7, v5, Nat.add(v6, M.ones(woke)), v7, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h5, r2) = r1
  (h6, r3) = r2
  (h7, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  +room = {Or.room_wake(woke, 6n, Nil{}, todo, s, s2, 7n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 6n, todo), s2, 7n)}
  (Or.none_more(Tu.Of{0n}, woke, 6n, Nil{}, todo, 1n, u0, {==}, h0), (Or.none_more(Tu.Of{1n}, woke, 6n, Nil{}, todo, 1n, u1, {==}, h1), (Or.none_more(Tu.Of{5n}, woke, 6n, Nil{}, todo, v5, u5, {==}, h5), (Or.one_more(woke, 6n, Nil{}, todo, v6, u6, {==}, h6), (Or.none_more(Tu.Of{7n}, woke, 6n, Nil{}, todo, v7, u7, {==}, h7), (Or.none_more(Tu.Past{11n}, woke, 6n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 6n, todo), s2, o, room, go))))))))
