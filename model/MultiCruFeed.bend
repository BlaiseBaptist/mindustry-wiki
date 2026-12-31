import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiCruSteps.bend as Sc
import ./MultiFeed.bend as Fe
import ./MultiOne.bend as On
import ./MultiRows.bend as Ro
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# What the outside brings to the 3x4 with one crucible at the start of a tick: the
# rounds of its feeds for sand (belt 4), coal (5) and pyratite (6). The same for
# each as MultiFeed.bend; written by explore/multi/gen_cru_feed.py.

# ---- Belt 4 ----

def gives_4.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, B.supply(8n), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)) == On.gave(ok, Cu.work(m, On.Bt{Li.push(b), low, 0n}, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, B.supply(8n), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, B.supply(8n), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)) == Some{Cu.work(m, On.Bt{Li.push(b), low, 0n}, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{4n}, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold))} == Some{Cu.work(m, On.Bt{Li.push(b), low, 0n}, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_4(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, B.supply(8n), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)) == On.gave(lv && ok, Cu.work(m, On.Bt{Li.push(b), low, 0n}, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, B.supply(8n), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, B.supply(8n), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)) == On.gave(ok, Cu.work(m, On.Bt{Li.push(b), low, 0n}, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)) : Maybe<&2, G.Work>}
      gives_4.at(ok, tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, todo, sold, b, low, n, e2, Li.enter(b, 0n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_4(mm: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, 8n, 1n, 0n, G.Fill{level, count, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)}) == G.Fill{level, count, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)} : G.Fill}:
  match mm:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, B.supply(8n), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, B.supply(8n), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)) == On.gave(_, Cu.work(m, On.Bt{Li.push(b), low, 0n}, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)) : Maybe<&2, G.Work>}; ripe_4(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, 8n, 1n, 0n, G.fed(_, level, 1n, count, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold))) == G.Fill{level, count, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)} : G.Fill}
      stuck_4(q, tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, h)

def same_4(r: Fe.Fr, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{Fe.level_of(r), Fe.count_of(r), Cu.work(m, Fe.belt_of(r), C, Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 4n, M.wake(Nat.is_eq(n, 60n), 4n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Cu.work(m, Fe.belt_of(Fe.more(r)), C, Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 4n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 4n, M.wake(Nat.is_eq(n, 60n), 4n, todo)), M.wake(Nat.is_eq(n, 60n), 4n, todo), Fe.wakes(k, n, 4n, todo)) :
        {G.Fill{lv, count, Cu.work(m, On.Bt{b2, low2, n2}, C, Y, O, z0, z1, z3, done, _, sold)} == G.Fill{lv, count, Cu.work(m, On.Bt{b2, low2, n2}, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)} : G.Fill}
      {==}

def End_4(+mm: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, 8n, 1n, 0n, G.Fill{level, count, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), Cu.work(m, Fe.belt_of(r), C, Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), n), 4n, todo), sold)} : G.Fill}, Fe.Went(rs, wt, level, b, low, n, r))>

def step_4(+mm: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat, +e: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, Nat.add(wt, 10n)),
  nx: End_4(mm, tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, Nat.add(wt, 10n))) -> End_4(1n+mm, tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  (+r, eh) = nx
  (+q, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, B.supply(8n), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)), Some{Cu.work(m, On.Bt{Li.push(b), low, 0n}, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, B.supply(8n), 0n, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold)) == On.gave(_, Cu.work(m, On.Bt{Li.push(b), low, 0n}, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)) : Maybe<&2, G.Work>}; ripe_4(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, 8n, 1n, 0n, G.fed(_, level, 1n, count, Cu.work(m, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Cu.work(m, Fe.belt_of(Fe.more(r)), C, Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 4n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{4n}, Game.South{}, 8n, 1n, 0n, G.Fill{Nat.sub(level, 1n), 1n+count, Cu.work(m, On.Bt{Li.push(b), low, 0n}, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Cu.work(m, Fe.belt_of(r), C, Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 4n, M.wake(Nat.is_eq(n, 60n), 4n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Cu.work(m, Fe.belt_of(Fe.more(r)), C, Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 4n, todo), sold)}, q, same_4(r, tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, todo, sold, n))),
    Fe.went_on(r, rs, wt, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_4.at(mm: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(mm, Li.count(b))), +e: {Fe.open(level, b, low) == ok : Bool}) -> End_4(mm, tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  match mm ok:
    case +mm False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_4(mm, tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_4(0n, tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt), Fe.no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Fe.push_ten(rs, speed, most, okT, okN, b, low, wt, k, tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, 10n))}
      step_4(q, tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt, e, l, tk, kp,
        rounds_4.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, codes, t, m, C, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, okN, Nat.add(wt, 10n), kp, Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {==}))


# ---- Belt 5 ----

def gives_5.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, B.supply(9n), 1n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)) == On.gave(ok, Cu.work(m, S, On.Bt{Li.push(b), low, 0n}, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, B.supply(9n), 1n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, B.supply(9n), 1n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)) == Some{Cu.work(m, S, On.Bt{Li.push(b), low, 0n}, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{5n}, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold))} == Some{Cu.work(m, S, On.Bt{Li.push(b), low, 0n}, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_5(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, B.supply(9n), 1n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)) == On.gave(lv && ok, Cu.work(m, S, On.Bt{Li.push(b), low, 0n}, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, B.supply(9n), 1n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, B.supply(9n), 1n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)) == On.gave(ok, Cu.work(m, S, On.Bt{Li.push(b), low, 0n}, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)) : Maybe<&2, G.Work>}
      gives_5.at(ok, tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, todo, sold, b, low, n, e2, Li.enter(b, 1n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_5(mm: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, 9n, 1n, 1n, G.Fill{level, count, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)}) == G.Fill{level, count, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)} : G.Fill}:
  match mm:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, B.supply(9n), 1n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, B.supply(9n), 1n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)) == On.gave(_, Cu.work(m, S, On.Bt{Li.push(b), low, 0n}, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)) : Maybe<&2, G.Work>}; ripe_5(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, 9n, 1n, 1n, G.fed(_, level, 1n, count, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold))) == G.Fill{level, count, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)} : G.Fill}
      stuck_5(q, tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, h)

def same_5(r: Fe.Fr, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{Fe.level_of(r), Fe.count_of(r), Cu.work(m, S, Fe.belt_of(r), Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 5n, M.wake(Nat.is_eq(n, 60n), 5n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Cu.work(m, S, Fe.belt_of(Fe.more(r)), Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 5n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 5n, M.wake(Nat.is_eq(n, 60n), 5n, todo)), M.wake(Nat.is_eq(n, 60n), 5n, todo), Fe.wakes(k, n, 5n, todo)) :
        {G.Fill{lv, count, Cu.work(m, S, On.Bt{b2, low2, n2}, Y, O, z0, z1, z3, done, _, sold)} == G.Fill{lv, count, Cu.work(m, S, On.Bt{b2, low2, n2}, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)} : G.Fill}
      {==}

def End_5(+mm: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, 9n, 1n, 1n, G.Fill{level, count, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), Cu.work(m, S, Fe.belt_of(r), Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), n), 5n, todo), sold)} : G.Fill}, Fe.Went(rs, wt, level, b, low, n, r))>

def step_5(+mm: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat, +e: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, Nat.add(wt, 10n)),
  nx: End_5(mm, tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, Nat.add(wt, 10n))) -> End_5(1n+mm, tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  (+r, eh) = nx
  (+q, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, B.supply(9n), 1n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)), Some{Cu.work(m, S, On.Bt{Li.push(b), low, 0n}, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, B.supply(9n), 1n, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold)) == On.gave(_, Cu.work(m, S, On.Bt{Li.push(b), low, 0n}, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)) : Maybe<&2, G.Work>}; ripe_5(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, 9n, 1n, 1n, G.fed(_, level, 1n, count, Cu.work(m, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Cu.work(m, S, Fe.belt_of(Fe.more(r)), Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 5n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{5n}, Game.South{}, 9n, 1n, 1n, G.Fill{Nat.sub(level, 1n), 1n+count, Cu.work(m, S, On.Bt{Li.push(b), low, 0n}, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Cu.work(m, S, Fe.belt_of(r), Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 5n, M.wake(Nat.is_eq(n, 60n), 5n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Cu.work(m, S, Fe.belt_of(Fe.more(r)), Y, O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 5n, todo), sold)}, q, same_5(r, tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, todo, sold, n))),
    Fe.went_on(r, rs, wt, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_5.at(mm: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(mm, Li.count(b))), +e: {Fe.open(level, b, low) == ok : Bool}) -> End_5(mm, tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  match mm ok:
    case +mm False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_5(mm, tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_5(0n, tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt), Fe.no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Fe.push_ten(rs, speed, most, okT, okN, b, low, wt, k, tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, 10n))}
      step_5(q, tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt, e, l, tk, kp,
        rounds_5.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, codes, t, m, S, Y, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, okN, Nat.add(wt, 10n), kp, Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {==}))


# ---- Belt 6 ----

def gives_6.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, B.supply(10n), 3n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)) == On.gave(ok, Cu.work(m, S, C, On.Bt{Li.push(b), low, 0n}, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(_, G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, B.supply(10n), 3n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(_, G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, B.supply(10n), 3n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)) == Some{Cu.work(m, S, C, On.Bt{Li.push(b), low, 0n}, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{6n}, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold))} == Some{Cu.work(m, S, C, On.Bt{Li.push(b), low, 0n}, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_6(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, B.supply(10n), 3n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)) == On.gave(lv && ok, Cu.work(m, S, C, On.Bt{Li.push(b), low, 0n}, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, B.supply(10n), 3n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, B.supply(10n), 3n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)) == On.gave(ok, Cu.work(m, S, C, On.Bt{Li.push(b), low, 0n}, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}
      gives_6.at(ok, tm, late, codes, t, m, S, C, O, z0, z1, z3, done, todo, sold, b, low, n, e2, Li.enter(b, 3n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_6(mm: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, 10n, 1n, 3n, G.Fill{level, count, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)}) == G.Fill{level, count, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)} : G.Fill}:
  match mm:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, B.supply(10n), 3n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, B.supply(10n), 3n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)) == On.gave(_, Cu.work(m, S, C, On.Bt{Li.push(b), low, 0n}, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}; ripe_6(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, m, S, C, O, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, 10n, 1n, 3n, G.fed(_, level, 1n, count, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold))) == G.Fill{level, count, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)} : G.Fill}
      stuck_6(q, tm, late, codes, t, m, S, C, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, h)

def same_6(r: Fe.Fr, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{Fe.level_of(r), Fe.count_of(r), Cu.work(m, S, C, Fe.belt_of(r), O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Cu.work(m, S, C, Fe.belt_of(Fe.more(r)), O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), M.wake(Nat.is_eq(n, 60n), 6n, todo), Fe.wakes(k, n, 6n, todo)) :
        {G.Fill{lv, count, Cu.work(m, S, C, On.Bt{b2, low2, n2}, O, z0, z1, z3, done, _, sold)} == G.Fill{lv, count, Cu.work(m, S, C, On.Bt{b2, low2, n2}, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : G.Fill}
      {==}

def End_6(+mm: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, 10n, 1n, 3n, G.Fill{level, count, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), Cu.work(m, S, C, Fe.belt_of(r), O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), sold)} : G.Fill}, Fe.Went(rs, wt, level, b, low, n, r))>

def step_6(+mm: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat, +e: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, Nat.add(wt, 10n)),
  nx: End_6(mm, tm, late, codes, t, m, S, C, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, Nat.add(wt, 10n))) -> End_6(1n+mm, tm, late, codes, t, m, S, C, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  (+r, eh) = nx
  (+q, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, B.supply(10n), 3n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)), Some{Cu.work(m, S, C, On.Bt{Li.push(b), low, 0n}, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, B.supply(10n), 3n, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold)) == On.gave(_, Cu.work(m, S, C, On.Bt{Li.push(b), low, 0n}, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}; ripe_6(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, m, S, C, O, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, 10n, 1n, 3n, G.fed(_, level, 1n, count, Cu.work(m, S, C, On.Bt{b, low, n}, O, z0, z1, z3, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Cu.work(m, S, C, Fe.belt_of(Fe.more(r)), O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(mm, Sc.parts(tm, late, codes), t, Some{6n}, Game.West{}, 10n, 1n, 3n, G.Fill{Nat.sub(level, 1n), 1n+count, Cu.work(m, S, C, On.Bt{Li.push(b), low, 0n}, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), Cu.work(m, S, C, Fe.belt_of(r), O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), Cu.work(m, S, C, Fe.belt_of(Fe.more(r)), O, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)}, q, same_6(r, tm, late, codes, t, m, S, C, O, z0, z1, z3, done, todo, sold, n))),
    Fe.went_on(r, rs, wt, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_6.at(mm: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(mm, Li.count(b))), +e: {Fe.open(level, b, low) == ok : Bool}) -> End_6(mm, tm, late, codes, t, m, S, C, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  match mm ok:
    case +mm False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_6(mm, tm, late, codes, t, m, S, C, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_6(0n, tm, late, codes, t, m, S, C, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt), Fe.no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Fe.push_ten(rs, speed, most, okT, okN, b, low, wt, k, tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, 10n))}
      step_6(q, tm, late, codes, t, m, S, C, O, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt, e, l, tk, kp,
        rounds_6.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, codes, t, m, S, C, O, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, okN, Nat.add(wt, 10n), kp, Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {==}))

