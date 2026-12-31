import Base
import ./Arith.bend as A
import ./BlastOne.bend as Bl
import ./BlastOrder.bend as Bo
import ./BlastSteps.bend as Se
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

# What the outside brings to the 4x2 of BlastOne.bend at the start of a tick, and
# what that does to the update order. Fr, Went and what holds for any belt are
# those of PyraFeed.bend. Written by explore/blast/gen_feed.py and fill.py.

def feeds(+c0: Bool, +c1: Bool) -> +List<G.Feed>:
  [G.Feed{Some{1n}, Game.East{}, 5n, 0n, R.Rate{M.ones(c0), 0n}}, G.Feed{Some{2n}, Game.East{}, 6n, 2n, R.Rate{M.ones(c1), 0n}}]

# ---- The feed of block 1 ----

def gives_1.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(5n), 0n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)) == On.gave(ok, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(5n), 0n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(5n), 0n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)) == Some{Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{1n}, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold))} == Some{Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_1(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(5n), 0n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)) == On.gave(lv && ok, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(5n), 0n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(5n), 0n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)) == On.gave(ok, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)) : Maybe<&2, G.Work>}
      gives_1.at(ok, tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, b, low, n, e2, Li.enter(b, 0n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_1(m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(m, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 5n, 1n, 0n, G.Fill{level, count, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)}) == G.Fill{level, count, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)} : G.Fill}:
  match m:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(5n), 0n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(5n), 0n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)) == On.gave(_, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)) : Maybe<&2, G.Work>}; ripe_1(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 5n, 1n, 0n, G.fed(_, level, 1n, count, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold))) == G.Fill{level, count, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)} : G.Fill}
      stuck_1(q, tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, b, low, n, level, count, h)

def same_1(r: Fe.Fr, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) -> {G.Fill{Fe.level_of(r), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, Fe.belt_of(r), C, O, x, y, done, M.wake(Fe.woke(Fe.went(r), 0n), 1n, M.wake(Nat.is_eq(n, 60n), 1n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Bl.work(Bl.Mx{s, c, p, tn}, Fe.belt_of(Fe.more(r)), C, O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 1n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 1n, M.wake(Nat.is_eq(n, 60n), 1n, todo)), M.wake(Nat.is_eq(n, 60n), 1n, todo), Fe.wakes(k, n, 1n, todo)) :
        {G.Fill{lv, count, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b2, low2, n2}, C, O, x, y, done, _, sold)} == G.Fill{lv, count, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b2, low2, n2}, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)} : G.Fill}
      {==}

def End_1(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(m, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 5n, 1n, 0n, G.Fill{level, count, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, Fe.belt_of(r), C, O, x, y, done, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), sold)} : G.Fill}, Fe.Went(rs, most, level, b, low, n, r))>

def step_1(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat, +e: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, most),
  nx: End_1(m, tm, late, codes, t, s, c, p, tn, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, most)) -> End_1(1n+m, tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, b, low, n, level, count, rs, most):
  (+r, eh) = nx
  (+q, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(5n), 0n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)), Some{Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(5n), 0n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)) == On.gave(_, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)) : Maybe<&2, G.Work>}; ripe_1(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(m, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 5n, 1n, 0n, G.fed(_, level, 1n, count, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Bl.work(Bl.Mx{s, c, p, tn}, Fe.belt_of(Fe.more(r)), C, O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 1n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(m, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 5n, 1n, 0n, G.Fill{Nat.sub(level, 1n), 1n+count, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, Fe.belt_of(r), C, O, x, y, done, M.wake(Fe.woke(Fe.went(r), 0n), 1n, M.wake(Nat.is_eq(n, 60n), 1n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Bl.work(Bl.Mx{s, c, p, tn}, Fe.belt_of(Fe.more(r)), C, O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 1n, todo), sold)}, q, same_1(r, tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, n))),
    Fe.went_on(r, rs, most, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_1.at(m: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +e: {Fe.open(level, b, low) == ok : Bool}) -> End_1(m, tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, b, low, n, level, count, rs, most):
  match m ok:
    case +m False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_1(m, tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_1(0n, tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, b, low, n, level, count, rs, most), Fe.no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Ta.k_push(rs, speed, most, True{}, okT, b, low, wt, k, Fe.and_true(Li.takes(b, low), tk)) : Ta.K(rs, Li.push(b), low, most)}
      step_1(q, tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, b, low, n, level, count, rs, most, e, l, tk, kp,
        rounds_1.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, codes, t, s, c, p, tn, C, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, most, kp, Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {==}))

def Filled_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{1n}, Game.East{}, 5n, 0n, R.Rate{M.ones(came), 0n}}, Se.parts(tm, late, codes), t, level, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, Fe.belt_of(r), C, O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, e: End_1(6n, tm, late, codes, t, s, c, p, tn, C, O, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most)) -> Filled_1(tm, late, codes, t, s, c, p, tn, C, O, x, y, todo, b, low, n, level, came, rs, most):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 5n, 1n, 0n, G.Fill{Nat.add(M.ones(came), level), 0n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, Fe.belt_of(r), C, O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, Fe.belt_of(r), C, O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 1n, todo), 0n)} : G.Fill}; {==}), w))

def filled_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_1(tm, late, codes, t, s, c, p, tn, C, O, x, y, todo, b, low, n, level, came, rs, most):
  capped_1(tm, late, codes, t, s, c, p, tn, C, O, x, y, todo, b, low, n, level, came, rs, most, rounds_1.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, s, c, p, tn, C, O, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, wt, k, {==}, {==}))

# ---- The feed of block 2 ----

def gives_2.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(6n), 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == On.gave(ok, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(_, G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(6n), 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(_, G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(6n), 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == Some{Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{2n}, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold))} == Some{Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_2(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(6n), 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == On.gave(lv && ok, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(6n), 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(6n), 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == On.gave(ok, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)) : Maybe<&2, G.Work>}
      gives_2.at(ok, tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, b, low, n, e2, Li.enter(b, 2n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_2(m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(m, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 6n, 1n, 2n, G.Fill{level, count, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)}) == G.Fill{level, count, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)} : G.Fill}:
  match m:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(6n), 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(6n), 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == On.gave(_, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)) : Maybe<&2, G.Work>}; ripe_2(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 6n, 1n, 2n, G.fed(_, level, 1n, count, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold))) == G.Fill{level, count, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)} : G.Fill}
      stuck_2(q, tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, b, low, n, level, count, h)

def same_2(r: Fe.Fr, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) -> {G.Fill{Fe.level_of(r), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, S, Fe.belt_of(r), O, x, y, done, M.wake(Fe.woke(Fe.went(r), 0n), 2n, M.wake(Nat.is_eq(n, 60n), 2n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Bl.work(Bl.Mx{s, c, p, tn}, S, Fe.belt_of(Fe.more(r)), O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 2n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 2n, M.wake(Nat.is_eq(n, 60n), 2n, todo)), M.wake(Nat.is_eq(n, 60n), 2n, todo), Fe.wakes(k, n, 2n, todo)) :
        {G.Fill{lv, count, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b2, low2, n2}, O, x, y, done, _, sold)} == G.Fill{lv, count, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b2, low2, n2}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)} : G.Fill}
      {==}

def End_2(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(m, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 6n, 1n, 2n, G.Fill{level, count, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, S, Fe.belt_of(r), O, x, y, done, M.wake(Fe.woke(Fe.went(r), n), 2n, todo), sold)} : G.Fill}, Fe.Went(rs, most, level, b, low, n, r))>

def step_2(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +most: Nat, +e: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, most),
  nx: End_2(m, tm, late, codes, t, s, c, p, tn, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, most)) -> End_2(1n+m, tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, b, low, n, level, count, rs, most):
  (+r, eh) = nx
  (+q, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(6n), 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)), Some{Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(6n), 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == On.gave(_, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)) : Maybe<&2, G.Work>}; ripe_2(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(m, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 6n, 1n, 2n, G.fed(_, level, 1n, count, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Bl.work(Bl.Mx{s, c, p, tn}, S, Fe.belt_of(Fe.more(r)), O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 2n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(m, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 6n, 1n, 2n, G.Fill{Nat.sub(level, 1n), 1n+count, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.push(b), low, 0n}, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, S, Fe.belt_of(r), O, x, y, done, M.wake(Fe.woke(Fe.went(r), 0n), 2n, M.wake(Nat.is_eq(n, 60n), 2n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Bl.work(Bl.Mx{s, c, p, tn}, S, Fe.belt_of(Fe.more(r)), O, x, y, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 2n, todo), sold)}, q, same_2(r, tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, n))),
    Fe.went_on(r, rs, most, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_2.at(m: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +e: {Fe.open(level, b, low) == ok : Bool}) -> End_2(m, tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, b, low, n, level, count, rs, most):
  match m ok:
    case +m False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_2(m, tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_2(0n, tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, b, low, n, level, count, rs, most), Fe.no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Ta.k_push(rs, speed, most, True{}, okT, b, low, wt, k, Fe.and_true(Li.takes(b, low), tk)) : Ta.K(rs, Li.push(b), low, most)}
      step_2(q, tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, b, low, n, level, count, rs, most, e, l, tk, kp,
        rounds_2.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, codes, t, s, c, p, tn, S, O, x, y, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, most, kp, Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {==}))

def Filled_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill(G.Feed{Some{2n}, Game.East{}, 6n, 2n, R.Rate{M.ones(came), 0n}}, Se.parts(tm, late, codes), t, level, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, Nil{}, todo, 0n)) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, S, Fe.belt_of(r), O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 2n, todo), 0n)} : G.Fill}, Fe.Went(rs, most, Nat.add(M.ones(came), level), b, low, n, r))>

def capped_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +most: Nat, e: End_2(6n, tm, late, codes, t, s, c, p, tn, S, O, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, most)) -> Filled_2(tm, late, codes, t, s, c, p, tn, S, O, x, y, todo, b, low, n, level, came, rs, most):
  (+r, eh) = e
  (+q, w) = eh
  (r, ((%Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 6n, 1n, 2n, G.Fill{Nat.add(M.ones(came), level), 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, Nil{}, todo, 0n)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, S, Fe.belt_of(r), O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 2n, todo), 0n)}, q) : {G.capped(1n, _) == G.Fill{Nat.min(Fe.level_of(r), 5n), Fe.count_of(r), Bl.work(Bl.Mx{s, c, p, tn}, S, Fe.belt_of(r), O, x, y, Nil{}, M.wake(Fe.woke(Fe.went(r), n), 2n, todo), 0n)} : G.Fill}; {==}), w))

def filled_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +came: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +wt: Nat, +k: Ta.K(rs, b, low, wt)) -> Filled_2(tm, late, codes, t, s, c, p, tn, S, O, x, y, todo, b, low, n, level, came, rs, most):
  capped_2(tm, late, codes, t, s, c, p, tn, S, O, x, y, todo, b, low, n, level, came, rs, most, rounds_2.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, s, c, p, tn, S, O, x, y, Nil{}, todo, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, speed, most, okT, wt, k, {==}, {==}))

# ---- The order ----

def fuel_room(+todo: +List<Nat>, +s: Nat, +o: Nat, +h: Or.Room(Nil{}, todo, s, 7n), +go: T.Le(o, 1n)) -> Or.Fuel(todo, o, 32n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.K{32n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{7n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{7n}}, T.Claim{T.V{1n}, T.K{1n}}], [Tu.tally(todo, Tu.Each{}), o, s], (h, (h, (go, Unit{}))), {==})

def ord_woke_1(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Bo.Ord(32n, Nil{}, todo, u0, u1, u2, u3, v1, v2, v3, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Bo.Ord(32n, Nil{}, M.wake(woke, 1n, todo), u0, Nat.add(u1, M.ones(woke)), u2, u3, Nat.add(v1, M.ones(woke)), v2, v3, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
  (hr, hf) = r7
  +room = {Or.room_wake(woke, 1n, Nil{}, todo, s, s2, 7n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 1n, todo), s2, 7n)}
  (Or.none_more(Tu.Of{0n}, woke, 1n, Nil{}, todo, 1n, u0, {==}, h0), (Or.one_more(woke, 1n, Nil{}, todo, v1, u1, {==}, h1), (Or.none_more(Tu.Of{2n}, woke, 1n, Nil{}, todo, v2, u2, {==}, h2), (Or.none_more(Tu.Of{3n}, woke, 1n, Nil{}, todo, v3, u3, {==}, h3), (Or.none_more(Tu.Past{8n}, woke, 1n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 1n, todo), s2, o, room, go)))))))

def ord_woke_2(+woke: Bool, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Bo.Ord(32n, Nil{}, todo, u0, u1, u2, u3, v1, v2, v3, s, o), +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(o, 1n)) ->
    Bo.Ord(32n, Nil{}, M.wake(woke, 2n, todo), u0, u1, Nat.add(u2, M.ones(woke)), u3, v1, Nat.add(v2, M.ones(woke)), v3, s2, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
  (hr, hf) = r7
  +room = {Or.room_wake(woke, 2n, Nil{}, todo, s, s2, 7n, hr, gs) : Or.Room(Nil{}, M.wake(woke, 2n, todo), s2, 7n)}
  (Or.none_more(Tu.Of{0n}, woke, 2n, Nil{}, todo, 1n, u0, {==}, h0), (Or.none_more(Tu.Of{1n}, woke, 2n, Nil{}, todo, v1, u1, {==}, h1), (Or.one_more(woke, 2n, Nil{}, todo, v2, u2, {==}, h2), (Or.none_more(Tu.Of{3n}, woke, 2n, Nil{}, todo, v3, u3, {==}, h3), (Or.none_more(Tu.Past{8n}, woke, 2n, Nil{}, todo, 0n, 0n, {==}, hp), (room, fuel_room(M.wake(woke, 2n, todo), s2, o, room, go)))))))

