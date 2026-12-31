import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./WeaverFeed.bend as Fe
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./WeaverPair.bend as Pa
import ./WeaverSteps.bend as Se
import ./Timing.bend as T
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./WeaverPace.bend as Pc
import ./WeaverStep.bend as St

# What the outside brings to the 4x3 with two weavers (WeaverPair.bend) at the start of a
# tick. The laws that hold for any belt are in WeaverFeed.bend.
# Written by explore/phase/gen_pairfeed.py.

# ---- The feed of block 6 ----

def gives_6.at(ok: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, B.supply(9n), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)) == On.gave(ok, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.push(b), low, 0n}, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, B.supply(9n), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, B.supply(9n), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)) == Some{Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.push(b), low, 0n}, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{6n}, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold))} == Some{Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.push(b), low, 0n}, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_6(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, B.supply(9n), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)) == On.gave(lv && ok, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.push(b), low, 0n}, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, B.supply(9n), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, B.supply(9n), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)) == On.gave(ok, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.push(b), low, 0n}, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}
      gives_6.at(ok, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, todo, sold, b, low, n, e2, Li.enter(b, 0n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_6(m: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(m, Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, 9n, 1n, 0n, G.Fill{level, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)}) == G.Fill{level, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)} : G.Fill}:
  match m:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, B.supply(9n), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, B.supply(9n), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)) == On.gave(_, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.push(b), low, 0n}, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}; ripe_6(Nat.is_le(1n, level), Li.takes(b, low), tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, 9n, 1n, 0n, G.fed(_, level, 1n, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold))) == G.Fill{level, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)} : G.Fill}
      stuck_6(q, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, todo, sold, b, low, n, level, count, h)

def same_6(r: Fe.Fr, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, Fe.belt_of(r), S, O, x, y, done, M.wake(Fe.woke(Fe.went(r), 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, Fe.belt_of(Fe.more(r)), S, O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), M.wake(Nat.is_eq(n, 60n), 6n, todo), Fe.wakes(k, n, 6n, todo)) :
        {G.Fill{lv, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b2, low2, n2}, S, O, x, y, done, _, sold)} == G.Fill{lv, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b2, low2, n2}, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : G.Fill}
      {==}

def End_6(+m: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +v: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(m, Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, 9n, 1n, 0n, G.Fill{level, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, Fe.belt_of(r), S, O, x, y, done, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), sold)} : G.Fill}, M.Both(Fe.Went(rs, most, g, v, level, b, low, n, r), T.Le(Pc.lead_of(Fe.belt_of(r)), Pc.lead(b))))>

def step_6(+m: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +v: Nat, +e: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: St.Kb(rs, Li.push(b), low, Nat.add(v, g), most), +pc: T.Le(Pc.lead(Li.push(b)), Pc.lead(b)),
  nx: End_6(m, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, most, g, Nat.add(v, g))) -> End_6(1n+m, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, todo, sold, b, low, n, level, count, rs, most, g, v):
  (+r, eh) = nx
  (+q, wl) = eh
  (w, ld) = wl
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, B.supply(9n), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)), Some{Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.push(b), low, 0n}, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, B.supply(9n), 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold)) == On.gave(_, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.push(b), low, 0n}, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}; ripe_6(Nat.is_le(1n, level), Li.takes(b, low), tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(m, Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, 9n, 1n, 0n, G.fed(_, level, 1n, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, n}, S, O, x, y, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, Fe.belt_of(Fe.more(r)), S, O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(m, Pa.parts(tm, late, ca, cb), t, Some{6n}, Game.South{}, 9n, 1n, 0n, G.Fill{Nat.sub(level, 1n), 1n+count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.push(b), low, 0n}, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, Fe.belt_of(r), S, O, x, y, done, M.wake(Fe.woke(Fe.went(r), 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, Fe.belt_of(Fe.more(r)), S, O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)}, q, same_6(r, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, todo, sold, n))),
    (Fe.went_on(r, rs, most, g, v, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk)), (%Equal.sym(On.Bt, Fe.belt_of(Fe.more(r)), Fe.belt_of(r), Fe.more_belt(r)) : T.Le(Pc.lead_of(_), Pc.lead(b)); A.le_trans(Pc.lead_of(Fe.belt_of(r)), Pc.lead(Li.push(b)), Pc.lead(b), ld, pc)))))

def rounds_6.at(m: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okP: M.Yes(Pc.pages_pace(rs, speed)), +g: Nat, +sk: M.Yes(St.pages_step(rs, rs, g)), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +e: {Fe.open(level, b, low) == ok : Bool}) -> End_6(m, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, todo, sold, b, low, n, level, count, rs, most, g, wt):
  match m ok:
    case +m False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_6(m, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e), A.le_refl(Pc.lead(b)))))
    case 0n True{}:
      Empty.absurd(End_6(0n, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, todo, sold, b, low, n, level, count, rs, most, g, wt), Fe.no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {St.k_step(rs, speed, most, g, okT, sk, b, low, wt, k, tk, Fe.and_true(Li.takes(b, low), tk)) : St.Kb(rs, Li.push(b), low, Nat.add(wt, g), most)}
      step_6(q, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, todo, sold, b, low, n, level, count, rs, most, g, wt, e, l, tk, kp, Pc.lead_push(b, low, speed, Pc.pace_of(rs, speed, okP, b, low, wt, k), tk),
        rounds_6.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, okP, g, sk, Nat.add(wt, g), St.kb_k(rs, Li.push(b), low, Nat.add(wt, g), most, kp), Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {==}))

# ---- The feed of block 7 ----

def gives_7.at(ok: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, B.supply(10n), 1n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == On.gave(ok, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, B.supply(10n), 1n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, B.supply(10n), 1n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == Some{Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{7n}, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold))} == Some{Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_7(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, B.supply(10n), 1n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == On.gave(lv && ok, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, B.supply(10n), 1n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, B.supply(10n), 1n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == On.gave(ok, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold)) : Maybe<&2, G.Work>}
      gives_7.at(ok, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, todo, sold, b, low, n, e2, Li.enter(b, 1n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_7(m: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(m, Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, 10n, 1n, 1n, G.Fill{level, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)}) == G.Fill{level, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)} : G.Fill}:
  match m:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, B.supply(10n), 1n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, B.supply(10n), 1n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == On.gave(_, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold)) : Maybe<&2, G.Work>}; ripe_7(Nat.is_le(1n, level), Li.takes(b, low), tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, 10n, 1n, 1n, G.fed(_, level, 1n, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold))) == G.Fill{level, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)} : G.Fill}
      stuck_7(q, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, todo, sold, b, low, n, level, count, h)

def same_7(r: Fe.Fr, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, Fe.belt_of(r), O, x, y, done, M.wake(Fe.woke(Fe.went(r), 0n), 7n, M.wake(Nat.is_eq(n, 60n), 7n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, Fe.belt_of(Fe.more(r)), O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 7n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 7n, M.wake(Nat.is_eq(n, 60n), 7n, todo)), M.wake(Nat.is_eq(n, 60n), 7n, todo), Fe.wakes(k, n, 7n, todo)) :
        {G.Fill{lv, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b2, low2, n2}, O, x, y, done, _, sold)} == G.Fill{lv, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b2, low2, n2}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold)} : G.Fill}
      {==}

def End_7(+m: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +v: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(m, Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, 10n, 1n, 1n, G.Fill{level, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, Fe.belt_of(r), O, x, y, done, M.wake(Fe.woke(Fe.went(r), n), 7n, todo), sold)} : G.Fill}, M.Both(Fe.Went(rs, most, g, v, level, b, low, n, r), T.Le(Pc.lead_of(Fe.belt_of(r)), Pc.lead(b))))>

def step_7(+m: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +v: Nat, +e: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: St.Kb(rs, Li.push(b), low, Nat.add(v, g), most), +pc: T.Le(Pc.lead(Li.push(b)), Pc.lead(b)),
  nx: End_7(m, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, most, g, Nat.add(v, g))) -> End_7(1n+m, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, todo, sold, b, low, n, level, count, rs, most, g, v):
  (+r, eh) = nx
  (+q, wl) = eh
  (w, ld) = wl
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, B.supply(10n), 1n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)), Some{Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, B.supply(10n), 1n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == On.gave(_, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold)) : Maybe<&2, G.Work>}; ripe_7(Nat.is_le(1n, level), Li.takes(b, low), tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(m, Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, 10n, 1n, 1n, G.fed(_, level, 1n, count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, n}, O, x, y, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, Fe.belt_of(Fe.more(r)), O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 7n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(m, Pa.parts(tm, late, ca, cb), t, Some{7n}, Game.South{}, 10n, 1n, 1n, G.Fill{Nat.sub(level, 1n), 1n+count, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, Fe.belt_of(r), O, x, y, done, M.wake(Fe.woke(Fe.went(r), 0n), 7n, M.wake(Nat.is_eq(n, 60n), 7n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, Fe.belt_of(Fe.more(r)), O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 7n, todo), sold)}, q, same_7(r, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, todo, sold, n))),
    (Fe.went_on(r, rs, most, g, v, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk)), (%Equal.sym(On.Bt, Fe.belt_of(Fe.more(r)), Fe.belt_of(r), Fe.more_belt(r)) : T.Le(Pc.lead_of(_), Pc.lead(b)); A.le_trans(Pc.lead_of(Fe.belt_of(r)), Pc.lead(Li.push(b)), Pc.lead(b), ld, pc)))))

def rounds_7.at(m: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okP: M.Yes(Pc.pages_pace(rs, speed)), +g: Nat, +sk: M.Yes(St.pages_step(rs, rs, g)), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +e: {Fe.open(level, b, low) == ok : Bool}) -> End_7(m, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, todo, sold, b, low, n, level, count, rs, most, g, wt):
  match m ok:
    case +m False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_7(m, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e), A.le_refl(Pc.lead(b)))))
    case 0n True{}:
      Empty.absurd(End_7(0n, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, todo, sold, b, low, n, level, count, rs, most, g, wt), Fe.no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {St.k_step(rs, speed, most, g, okT, sk, b, low, wt, k, tk, Fe.and_true(Li.takes(b, low), tk)) : St.Kb(rs, Li.push(b), low, Nat.add(wt, g), most)}
      step_7(q, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, todo, sold, b, low, n, level, count, rs, most, g, wt, e, l, tk, kp, Pc.lead_push(b, low, speed, Pc.pace_of(rs, speed, okP, b, low, wt, k), tk),
        rounds_7.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 7n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, okP, g, sk, Nat.add(wt, g), St.kb_k(rs, Li.push(b), low, Nat.add(wt, g), most, kp), Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {==}))

