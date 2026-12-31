import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiDuoRounds.bend as Fe
import ./MultiOne.bend as On
import ./MultiPairOne.bend as D
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# What the outside brings to the 6x4 with two multi-presses at the start of a tick:
# the rounds of its feed for coal (belt 6). As MultiFeed.bend; written by
# explore/multi/gen_pair_feed.py.

# ---- Belt 6 ----

def gives_6.at(ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: D.Kt, +mb: D.Kt, +O: On.Bt, +Q: On.Bt, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, B.supply(7n), 1n, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)) == On.gave(ok, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, B.supply(7n), 1n, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, B.supply(7n), 1n, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)) == Some{D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{6n}, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold))} == Some{D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_6(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: D.Kt, +mb: D.Kt, +O: On.Bt, +Q: On.Bt, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, B.supply(7n), 1n, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)) == On.gave(lv && ok, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, B.supply(7n), 1n, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, B.supply(7n), 1n, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)) == On.gave(ok, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}
      gives_6.at(ok, tm, late, na, nb, t, m, mb, O, Q, z, done, todo, sold, b, low, n, e2, Li.enter(b, 1n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_6(mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: D.Kt, +mb: D.Kt, +O: On.Bt, +Q: On.Bt, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {Fe.open(level, b, low) == False{} : Bool}) -> {G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, 7n, 1n, 1n, G.Fill{level, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)}) == G.Fill{level, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)} : G.Fill}:
  match mm:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, B.supply(7n), 1n, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, B.supply(7n), 1n, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)) == On.gave(_, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}; ripe_6(Nat.is_le(1n, level), Li.takes(b, low), tm, late, na, nb, t, m, mb, O, Q, z, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, 7n, 1n, 1n, G.fed(_, level, 1n, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold))) == G.Fill{level, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)} : G.Fill}
      stuck_6(q, tm, late, na, nb, t, m, mb, O, Q, z, done, todo, sold, b, low, n, level, count, h)

def same_6(r: Fe.Fr, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: D.Kt, +mb: D.Kt, +O: On.Bt, +Q: On.Bt, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, Fe.belt_of(r), z, done, M.wake(Fe.woke(Fe.went(r), 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), sold)} == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, Fe.belt_of(Fe.more(r)), z, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)} : G.Fill}:
  match r:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(Fe.woke(k, 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), M.wake(Nat.is_eq(n, 60n), 6n, todo), Fe.wakes(k, n, 6n, todo)) :
        {G.Fill{lv, count, D.work(m, mb, O, Q, On.Bt{b2, low2, n2}, z, done, _, sold)} == G.Fill{lv, count, D.work(m, mb, O, Q, On.Bt{b2, low2, n2}, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : G.Fill}
      {==}

def End_6(+mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: D.Kt, +mb: D.Kt, +O: On.Bt, +Q: On.Bt, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  Sigma<&2, &2, Fe.Fr, r => M.Both({G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, 7n, 1n, 1n, G.Fill{level, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)}) == G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, Fe.belt_of(r), z, done, M.wake(Fe.woke(Fe.went(r), n), 6n, todo), sold)} : G.Fill}, Fe.Went(rs, wt, level, b, low, n, r))>

def step_6(+mm: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: D.Kt, +mb: D.Kt, +O: On.Bt, +Q: On.Bt, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +wt: Nat, +e: {Fe.open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, Nat.add(wt, 5n)),
  nx: End_6(mm, tm, late, na, nb, t, m, mb, O, Q, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, Nat.add(wt, 5n))) -> End_6(1n+mm, tm, late, na, nb, t, m, mb, O, Q, z, done, todo, sold, b, low, n, level, count, rs, wt):
  (+r, eh) = nx
  (+q, w) = eh
  (Fe.more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, B.supply(7n), 1n, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)), Some{D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, B.supply(7n), 1n, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold)) == On.gave(_, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}; ripe_6(Nat.is_le(1n, level), Li.takes(b, low), tm, late, na, nb, t, m, mb, O, Q, z, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, 7n, 1n, 1n, G.fed(_, level, 1n, count, D.work(m, mb, O, Q, On.Bt{b, low, n}, z, done, todo, sold))) == G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, Fe.belt_of(Fe.more(r)), z, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(mm, D.parts(tm, late, na, nb), t, Some{6n}, Game.South{}, 7n, 1n, 1n, G.Fill{Nat.sub(level, 1n), 1n+count, D.work(m, mb, O, Q, On.Bt{Li.push(b), low, 0n}, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)}), G.Fill{Fe.level_of(r), Fe.count_of(r), D.work(m, mb, O, Q, Fe.belt_of(r), z, done, M.wake(Fe.woke(Fe.went(r), 0n), 6n, M.wake(Nat.is_eq(n, 60n), 6n, todo)), sold)}, G.Fill{Fe.level_of(Fe.more(r)), Fe.count_of(Fe.more(r)), D.work(m, mb, O, Q, Fe.belt_of(Fe.more(r)), z, done, M.wake(Fe.woke(Fe.went(Fe.more(r)), n), 6n, todo), sold)}, q, same_6(r, tm, late, na, nb, t, m, mb, O, Q, z, done, todo, sold, n))),
    Fe.went_on(r, rs, wt, level, b, low, n, Fe.level_one(level, l), kp, w, Fe.push_count(b, low, tk))))

def rounds_6.at(mm: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m: D.Kt, +mb: D.Kt, +O: On.Bt, +Q: On.Bt, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okN: Fe.Rises(rs), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(mm, Li.count(b))), +e: {Fe.open(level, b, low) == ok : Bool}) -> End_6(mm, tm, late, na, nb, t, m, mb, O, Q, z, done, todo, sold, b, low, n, level, count, rs, wt):
  match mm ok:
    case +mm False{}:
      (Fe.Fr{level, count, b, low, n, 0n}, (stuck_6(mm, tm, late, na, nb, t, m, mb, O, Q, z, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_6(0n, tm, late, na, nb, t, m, mb, O, Q, z, done, todo, sold, b, low, n, level, count, rs, wt), Fe.no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Fe.push_five(rs, speed, most, okT, okN, b, low, wt, k, tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, 5n))}
      step_6(q, tm, late, na, nb, t, m, mb, O, Q, z, done, todo, sold, b, low, n, level, count, rs, wt, e, l, tk, kp,
        rounds_6.at(q, Fe.open(Nat.sub(level, 1n), Li.push(b), low), tm, late, na, nb, t, m, mb, O, Q, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, okN, Nat.add(wt, 5n), kp, Fe.room_more(q, b, low, Fe.push_count(b, low, tk), en), {==}))

