import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiDuoOne.bend as D
import ./MultiDuoRounds.bend as Fe
import ./MultiOne.bend as On
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# What the outside brings to the 6x4 with two crucibles at the start of a tick: the
# rounds of its feeds for sand (belt 8), coal (9) and pyratite (10). The same for
# each as MultiFeed.bend; written by explore/multi/gen_duo_feed.py.

# ---- Belt 8 ----

def gives_8.at(ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, B.supply(11n), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)) == On.gave(ok, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, C, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, B.supply(11n), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, B.supply(11n), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)) == Some{D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, C, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{8n}, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold))} == Some{D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, C, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_8(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, B.supply(11n), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)) == On.gave(lv && ok, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, C, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, B.supply(11n), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, B.supply(11n), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)) == On.gave(ok, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, C, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold)) : Maybe<&2, G.Work>}
      gives_8.at(ok, tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, e2, Li.enter(b, 0n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_8(mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, 11n, 1n, 0n, G.Fill{level, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)}) == G.Fill{level, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)} : G.Fill}:
  match mm:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, B.supply(11n), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, B.supply(11n), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)) == On.gave(_, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, C, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold)) : Maybe<&2, G.Work>}; ripe_8(Nat.is_le(1n, level), Li.takes(b, low), tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, 11n, 1n, 0n, G.fed(_, level, 1n, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold))) == G.Fill{level, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)} : G.Fill}
      stuck_8(q, tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, h)

def same_8(r: Fe.Fr, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, Fe.belt_of(r), C, Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 8n, M.wake(Nat.is_eq(n, 60n), 8n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, Fe.belt_of(Fe.more(r)), C, Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 8n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 8n, M.wake(Nat.is_eq(n, 60n), 8n, todo)), M.wake(Nat.is_eq(n, 60n), 8n, todo), Fe.wakes(k, n, 8n, todo)) :
        {G.Fill{lv, count, D.work(m, mb, O, Q, On.Bt{b2, low2, n2}, C, Y, z0, z1, z3, done, _, sold)} == G.Fill{lv, count, D.work(m, mb, O, Q, On.Bt{b2, low2, n2}, C, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold)} : G.Fill}
      {==}

def End_8(+mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, 11n, 1n, 0n, G.Fill{level, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, Fe.belt_of(r), C, Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), n), 8n, todo), sold)} : G.Fill}, Fe.Went(rs, wt, level, b, low, n, r))>

def step_8(+mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat, +e: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, Nat.add(wt, 5n)),
  nx: End_8(mm, tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, Nat.add(wt, 5n))) -> End_8(1n+mm, tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  (+r, eh) = nx
  (+q, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, B.supply(11n), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)), Some{D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, C, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, B.supply(11n), 0n, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold)) == On.gave(_, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, C, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold)) : Maybe<&2, G.Work>}; ripe_8(Nat.is_le(1n, level), Li.takes(b, low), tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, 11n, 1n, 0n, G.fed(_, level, 1n, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, Fe.belt_of(Fe.more(r)), C, Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 8n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{8n}, Game.South{}, 11n, 1n, 0n, G.Fill{Nat.sub(level, 1n), 1n+count, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, C, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, Fe.belt_of(r), C, Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 8n, M.wake(Nat.is_eq(n, 60n), 8n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, Fe.belt_of(Fe.more(r)), C, Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 8n, todo), sold)}, q, same_8(r, tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, todo, sold, n))),
    Fe.went_on(r, rs, wt, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_8.at(mm: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okN: Fe.Rises(rs), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(mm, Li.count(b))), +e: {Fe.open(level, b, low) == ok : Bool}) -> End_8(mm, tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  match mm ok:
    case +mm False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_8(mm, tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_8(0n, tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt), Fe.no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Fe.push_five(rs, speed, most, okT, okN, b, low, wt, k, tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, 5n))}
      step_8(q, tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt, e, l, tk, kp,
        rounds_8.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, na, nb, t, m, mb, C, Y, O, Q, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, okN, Nat.add(wt, 5n), kp, Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {==}))


# ---- Belt 9 ----

def gives_9.at(ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, B.supply(12n), 1n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)) == On.gave(ok, D.work(m, mb, O, Q, S, On.Bt{Li.push(b), low, 0n}, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, B.supply(12n), 1n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, B.supply(12n), 1n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)) == Some{D.work(m, mb, O, Q, S, On.Bt{Li.push(b), low, 0n}, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{9n}, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold))} == Some{D.work(m, mb, O, Q, S, On.Bt{Li.push(b), low, 0n}, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_9(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, B.supply(12n), 1n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)) == On.gave(lv && ok, D.work(m, mb, O, Q, S, On.Bt{Li.push(b), low, 0n}, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, B.supply(12n), 1n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, B.supply(12n), 1n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)) == On.gave(ok, D.work(m, mb, O, Q, S, On.Bt{Li.push(b), low, 0n}, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold)) : Maybe<&2, G.Work>}
      gives_9.at(ok, tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, e2, Li.enter(b, 1n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_9(mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, 12n, 1n, 1n, G.Fill{level, count, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)}) == G.Fill{level, count, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)} : G.Fill}:
  match mm:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, B.supply(12n), 1n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, B.supply(12n), 1n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)) == On.gave(_, D.work(m, mb, O, Q, S, On.Bt{Li.push(b), low, 0n}, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold)) : Maybe<&2, G.Work>}; ripe_9(Nat.is_le(1n, level), Li.takes(b, low), tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, 12n, 1n, 1n, G.fed(_, level, 1n, count, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold))) == G.Fill{level, count, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)} : G.Fill}
      stuck_9(q, tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, h)

def same_9(r: Fe.Fr, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, S, Fe.belt_of(r), Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 9n, M.wake(Nat.is_eq(n, 60n), 9n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, S, Fe.belt_of(Fe.more(r)), Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 9n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 9n, M.wake(Nat.is_eq(n, 60n), 9n, todo)), M.wake(Nat.is_eq(n, 60n), 9n, todo), Fe.wakes(k, n, 9n, todo)) :
        {G.Fill{lv, count, D.work(m, mb, O, Q, S, On.Bt{b2, low2, n2}, Y, z0, z1, z3, done, _, sold)} == G.Fill{lv, count, D.work(m, mb, O, Q, S, On.Bt{b2, low2, n2}, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold)} : G.Fill}
      {==}

def End_9(+mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, 12n, 1n, 1n, G.Fill{level, count, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, S, Fe.belt_of(r), Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), n), 9n, todo), sold)} : G.Fill}, Fe.Went(rs, wt, level, b, low, n, r))>

def step_9(+mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat, +e: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, Nat.add(wt, 5n)),
  nx: End_9(mm, tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, Nat.add(wt, 5n))) -> End_9(1n+mm, tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  (+r, eh) = nx
  (+q, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, B.supply(12n), 1n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)), Some{D.work(m, mb, O, Q, S, On.Bt{Li.push(b), low, 0n}, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, B.supply(12n), 1n, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold)) == On.gave(_, D.work(m, mb, O, Q, S, On.Bt{Li.push(b), low, 0n}, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold)) : Maybe<&2, G.Work>}; ripe_9(Nat.is_le(1n, level), Li.takes(b, low), tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, 12n, 1n, 1n, G.fed(_, level, 1n, count, D.work(m, mb, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, S, Fe.belt_of(Fe.more(r)), Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 9n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{9n}, Game.North{}, 12n, 1n, 1n, G.Fill{Nat.sub(level, 1n), 1n+count, D.work(m, mb, O, Q, S, On.Bt{Li.push(b), low, 0n}, Y, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, S, Fe.belt_of(r), Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 9n, M.wake(Nat.is_eq(n, 60n), 9n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, S, Fe.belt_of(Fe.more(r)), Y, z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 9n, todo), sold)}, q, same_9(r, tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, todo, sold, n))),
    Fe.went_on(r, rs, wt, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_9.at(mm: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okN: Fe.Rises(rs), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(mm, Li.count(b))), +e: {Fe.open(level, b, low) == ok : Bool}) -> End_9(mm, tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  match mm ok:
    case +mm False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_9(mm, tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_9(0n, tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt), Fe.no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Fe.push_five(rs, speed, most, okT, okN, b, low, wt, k, tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, 5n))}
      step_9(q, tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt, e, l, tk, kp,
        rounds_9.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, na, nb, t, m, mb, S, Y, O, Q, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, okN, Nat.add(wt, 5n), kp, Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {==}))


# ---- Belt 10 ----

def gives_10.at(ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, B.supply(13n), 3n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)) == On.gave(ok, D.work(m, mb, O, Q, S, C, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(_, G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, B.supply(13n), 3n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(_, G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, B.supply(13n), 3n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)) == Some{D.work(m, mb, O, Q, S, C, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{10n}, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold))} == Some{D.work(m, mb, O, Q, S, C, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_10(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, B.supply(13n), 3n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)) == On.gave(lv && ok, D.work(m, mb, O, Q, S, C, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, B.supply(13n), 3n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, B.supply(13n), 3n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)) == On.gave(ok, D.work(m, mb, O, Q, S, C, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold)) : Maybe<&2, G.Work>}
      gives_10.at(ok, tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, todo, sold, b, low, n, e2, Li.enter(b, 3n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_10(mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, 13n, 1n, 3n, G.Fill{level, count, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)}) == G.Fill{level, count, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)} : G.Fill}:
  match mm:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, B.supply(13n), 3n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, B.supply(13n), 3n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)) == On.gave(_, D.work(m, mb, O, Q, S, C, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold)) : Maybe<&2, G.Work>}; ripe_10(Nat.is_le(1n, level), Li.takes(b, low), tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, 13n, 1n, 3n, G.fed(_, level, 1n, count, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold))) == G.Fill{level, count, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)} : G.Fill}
      stuck_10(q, tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, h)

def same_10(r: Fe.Fr, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, S, C, Fe.belt_of(r), z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 10n, M.wake(Nat.is_eq(n, 60n), 10n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, S, C, Fe.belt_of(Fe.more(r)), z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 10n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 10n, M.wake(Nat.is_eq(n, 60n), 10n, todo)), M.wake(Nat.is_eq(n, 60n), 10n, todo), Fe.wakes(k, n, 10n, todo)) :
        {G.Fill{lv, count, D.work(m, mb, O, Q, S, C, On.Bt{b2, low2, n2}, z0, z1, z3, done, _, sold)} == G.Fill{lv, count, D.work(m, mb, O, Q, S, C, On.Bt{b2, low2, n2}, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold)} : G.Fill}
      {==}

def End_10(+mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, 13n, 1n, 3n, G.Fill{level, count, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, S, C, Fe.belt_of(r), z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), n), 10n, todo), sold)} : G.Fill}, Fe.Went(rs, wt, level, b, low, n, r))>

def step_10(+mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat, +e: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, Nat.add(wt, 5n)),
  nx: End_10(mm, tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, Nat.add(wt, 5n))) -> End_10(1n+mm, tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  (+r, eh) = nx
  (+q, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, B.supply(13n), 3n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)), Some{D.work(m, mb, O, Q, S, C, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, B.supply(13n), 3n, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold)) == On.gave(_, D.work(m, mb, O, Q, S, C, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold)) : Maybe<&2, G.Work>}; ripe_10(Nat.is_le(1n, level), Li.takes(b, low), tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, 13n, 1n, 3n, G.fed(_, level, 1n, count, D.work(m, mb, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, S, C, Fe.belt_of(Fe.more(r)), z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 10n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{10n}, Game.North{}, 13n, 1n, 3n, G.Fill{Nat.sub(level, 1n), 1n+count, D.work(m, mb, O, Q, S, C, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, S, C, Fe.belt_of(r), z0, z1, z3, done, M.wake(Fe.woke(Fe.went(r), 0n), 10n, M.wake(Nat.is_eq(n, 60n), 10n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, S, C, Fe.belt_of(Fe.more(r)), z0, z1, z3, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 10n, todo), sold)}, q, same_10(r, tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, todo, sold, n))),
    Fe.went_on(r, rs, wt, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_10.at(mm: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +mb: Cu.Kt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okN: Fe.Rises(rs), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(mm, Li.count(b))), +e: {Fe.open(level, b, low) == ok : Bool}) -> End_10(mm, tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt):
  match mm ok:
    case +mm False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_10(mm, tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_10(0n, tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt), Fe.no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Fe.push_five(rs, speed, most, okT, okN, b, low, wt, k, tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, 5n))}
      step_10(q, tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, todo, sold, b, low, n, level, count, rs, wt, e, l, tk, kp,
        rounds_10.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, na, nb, t, m, mb, S, C, O, Q, z0, z1, z3, done, M.wake(Nat.is_eq(n, 60n), 10n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, okN, Nat.add(wt, 5n), kp, Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {==}))

