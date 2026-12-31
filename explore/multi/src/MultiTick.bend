import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiFeed.bend as Fe
import ./MultiFill.bend as Fi
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiOutlet.bend as Ou
import ./MultiPress.bend as Pr
import ./MultiRows.bend as Ro
import ./MultiSteps.bend as Se
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Or
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the 3x4 for one multi-press: coal may come, the press has its
# turn, then the belts. Whatever arrives, the state is one of the invariant again.
# Written by explore/multi/fill.py from explore/multi/src.

@def C = +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat, +ew: Nat, +gn: Nat, +gp: Nat
@def CA = tm, late, codes, nm, rs, ro, N, D, q, V, top, ew, gn, gp
@def H = +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew)), +hN: T.Le(N, D), +hq: {q == Nat.mul(10n, D) : Nat}, +hV: {V == Nat.mul(15n, D) : Nat}, +ht: {top == Nat.mul(130n, D) : Nat}
@def HA = okI, okN, iI, jI, okO, iO, jO, fq, fg, fn, hN, hq, hV, ht

type Id is Data:
  Id{a: Nat, p: U32, tn: Nat, I: On.Bt, O: On.Bt, z: Nat, rest: +List<Nat>, lag: Nat, c: Nat, R: Nat, level: Nat}

def state_of(u: Id, clock: Nat, warm: Bool) -> G.State:
  match u:
    case Id{a, p, tn, I, O, z, rest, lag, c, R, level}:
      G.State{On.cells(a, p, tn, I, O, z), 0n <> rest, [level], clock, warm, False{}}

def lag_of(u: Id) -> Nat:
  match u:
    case Id{a, p, tn, I, O, z, rest, lag, c, R, level}:
      lag

# What the press's craft still takes, at most.
def left_of(u: Id) -> Nat:
  match u:
    case Id{a, p, tn, I, O, z, rest, lag, c, R, level}:
      1n+c

def out_of(u: Id) -> Nat:
  match u:
    case Id{a, p, tn, I, O, z, rest, lag, c, R, level}:
      Lo.held(O)

# The invariant between two ticks. g: what the supply owes.
def Quiet(u: Id, @C, +g: Nat) -> Data:
  match u:
    case Id{+a, +p, +tn, +I, +O, +z, +rest, +lag, +c, +R, +level}:
      M.Both(Lo.In_b(I, rs, N, q, Cr.credit(level, g, q, ew), Nat.mul(1n+c, D), lag, a, 0n), M.Both(Ou.Out_b(O, ro, R, 0n), M.Both(Ck.Wound(tm, 1n+c, R, p), M.Both(T.Le(1n+c, 30n),
        M.Both(Lo.Ord(Nil{}, rest, Lo.nap(I), Lo.nap(O)), M.Both(T.Le(lag, top), T.Le(Cr.credit(level, g, q, ew), Nat.mul(5n, q))))))))

def feeds(+came: Bool) -> +List<G.Feed>:
  [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(came), 0n}}]

def plant(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +came: Bool) -> G.Plant:
  G.Plant{Se.parts(tm, late, codes), feeds(came), nm}

def lev(e: G.After) -> Nat:
  match e:
    case G.After{G.State{cells, order, levels, clock, warm, fault}, sold}:
      S.nth_nat(levels, 0n)

def owes(+level: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat) -> Nat:
  Cr.owes(Nat.is_le(5n, level), gn, gp, came, g)

# The books of a tick.
def Books(+u: Id, +u2: Id, +sold: Nat, +N: Nat, +D: Nat, +V: Nat) -> Data:
  T.Le(Nat.add(Nat.add(lag_of(u), N), Nat.add(Nat.mul(out_of(u), V), Nat.mul(left_of(u2), D))), Nat.add(lag_of(u2), Nat.add(Nat.mul(left_of(u), D), Nat.mul(Nat.add(sold, out_of(u2)), V))))

def Next(@C, +came: Bool, +u: Id, +clock: Nat, +warm: Bool, +g: Nat) -> Data:
  Sigma<&2, &2, Id, u2 => Sigma<&2, &2, Nat, sold => M.Both({G.tick(plant(tm, late, codes, nm, came), state_of(u, clock, warm)) == G.After{state_of(u2, B.later(clock), True{}), sold} : G.After},
    M.Both(Quiet(u2, @CA, owes(lev(G.tick(plant(tm, late, codes, nm, came), state_of(u, clock, warm))), gn, gp, came, g)), Books(u, u2, sold, N, D, V)))>>

# ---- The order ----

def ord_wake_3(+rest: +List<Nat>, +n3: Nat, +n4: Nat, or: Lo.Ord(Nil{}, rest, n3, n4)) -> Lo.Ord(Nil{}, M.wake(Nat.is_eq(n3, 60n), 3n, rest), 0n, n4):
  (h3, r3) = or
  (h4, r4) = r3
  (h0, r0) = r4
  (hp, hr) = r0
  (Pr.all_one(Tu.tally(M.wake(Nat.is_eq(n3, 60n), 3n, rest), Tu.Of{3n}), Nat.is_eq(n3, 60n), Or.cnt_wake(Tu.Of{3n}, Nat.is_eq(n3, 60n), 3n, Nil{}, rest, Or.awake(n3), h3)),
    (Pr.add_none(Tu.tally(M.wake(Nat.is_eq(n3, 60n), 3n, rest), Tu.Of{4n}), Or.awake(n4), Nat.is_eq(n3, 60n), Or.cnt_wake(Tu.Of{4n}, Nat.is_eq(n3, 60n), 3n, Nil{}, rest, Or.awake(n4), h4)),
      (Pr.add_none(Tu.tally(M.wake(Nat.is_eq(n3, 60n), 3n, rest), Tu.Of{0n}), 0n, Nat.is_eq(n3, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n3, 60n), 3n, Nil{}, rest, 0n, h0)),
        (Pr.add_none(Tu.tally(M.wake(Nat.is_eq(n3, 60n), 3n, rest), Tu.Past{7n}), 0n, Nat.is_eq(n3, 60n), Or.cnt_wake(Tu.Past{7n}, Nat.is_eq(n3, 60n), 3n, Nil{}, rest, 0n, hp)),
          Or.room_wake(Nat.is_eq(n3, 60n), 3n, Nil{}, rest, Nat.add(Or.slept(n3), Or.slept(n4)), Or.slept(n4), 4n, hr, A.le_refl(Nat.add(Or.slept(n3), Or.slept(n4))))))))

# The coal belt wakes when it gets something.
def ord_fed(x: Fe.Fr, +rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +rest: +List<Nat>, +n4: Nat, w: Fe.Went(rs, wt, level, b, low, n, x), or: Lo.Ord(Nil{}, rest, n, n4)) -> Lo.Ord(Nil{}, M.wake(Fe.woke(Fe.went(x), n), 3n, rest), Lo.nap(Fe.belt_of(x)), n4):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, st) = w
      (e1, r1) = e
      (e2, r2) = r1
      (e3, e4) = r2
      %Equal.sym(Nat, n2, n, e4) : Lo.Ord(Nil{}, rest, _, n4)
      or
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (kk, e4) = r2
      %Equal.sym(Nat, n2, 0n, e4) : Lo.Ord(Nil{}, M.wake(Nat.is_eq(n, 60n), 3n, rest), _, n4)
      ord_wake_3(rest, n, n4, or)

def wake_past(w: Bool, +rest: +List<Nat>) -> {M.wake(w, 3n, 0n <> rest) == 0n <> M.wake(w, 3n, rest) : +List<Nat>}:
  match w:
    case True{}:
      {==}
    case False{}:
      {==}

# The next order begins with the press again.
def turned(ds: +List<Nat>, +acc: +List<Nat>) -> {List.reverse.go(&2, Nat, Lo.tail(ds), acc) == 0n <> List.reverse.go(&2, Nat, ds, acc) : +List<Nat>}:
  match ds:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      turned(r, x <> acc)

def tally_back(+ds: +List<Nat>, +k: Tu.Meter) -> {Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), k) == Nat.add(Tu.tally(ds, k), 0n) : Nat}:
  Tu.tally_turn(ds, Nil{}, k)

def room_back(+ds: +List<Nat>, +s: Nat, +h: Or.Room(ds, Nil{}, s, 4n)) -> Or.Room(Nil{}, List.reverse.go(&2, Nat, ds, Nil{}), s, 4n):
  %Equal.sym(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Each{}), Nat.add(Tu.tally(ds, Tu.Each{}), 0n), tally_back(ds, Tu.Each{})) : T.Le(Nat.add(0n, Nat.add(_, s)), 4n)
  +l = {Tu.tally(ds, Tu.Each{}) : Nat}
  @lin{{ 0 + ((l + 0) + s) <= 4 ||| l + (0 + s) <= 4 :: h ||| l := Tu.tally(ds, Tu.Each{}) }}

def ord_back(+ds: +List<Nat>, +n3: Nat, +n4: Nat, or: Lo.Ord(ds, Nil{}, n3, n4)) -> Lo.Ord(Nil{}, List.reverse.go(&2, Nat, ds, Nil{}), n3, n4):
  (h3, r3) = or
  (h4, r4) = r3
  (h0, r0) = r4
  (hp, hr) = r0
  (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{3n}), Nat.add(Tu.tally(ds, Tu.Of{3n}), 0n), Or.awake(n3), tally_back(ds, Tu.Of{3n}), h3),
    (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{4n}), Nat.add(Tu.tally(ds, Tu.Of{4n}), 0n), Or.awake(n4), tally_back(ds, Tu.Of{4n}), h4),
      (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Of{0n}), Nat.add(Tu.tally(ds, Tu.Of{0n}), 0n), 0n, tally_back(ds, Tu.Of{0n}), h0),
        (Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, ds, Nil{}), Tu.Past{7n}), Nat.add(Tu.tally(ds, Tu.Past{7n}), 0n), 0n, tally_back(ds, Tu.Past{7n}), hp),
          room_back(ds, Nat.add(Or.slept(n3), Or.slept(n4)), hr)))))

# ---- The feed ----

@def WF = On.work(a, p, tn, Fe.belt_of(x), O, z, Nil{}, 0n <> M.wake(Fe.woke(Fe.went(x), n), 3n, rest), 0n)
def poured(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +a: Nat, +p: U32, +tn: Nat, +O: On.Bt, +z: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +x: Fe.Fr,
  +h: {G.fill.go(6n, Se.parts(tm, late, codes), t, Some{3n}, Game.South{}, 5n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, On.work(a, p, tn, On.Bt{b, low, n}, O, z, Nil{}, 0n <> rest, 0n)}) == G.Fill{Fe.level_of(x), Fe.count_of(x), On.work(a, p, tn, Fe.belt_of(x), O, z, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 3n, 0n <> rest), 0n)} : G.Fill}) ->
    {G.pour(feeds(came), Se.parts(tm, late, codes), t, [level], G.Pour{Nil{}, On.work(a, p, tn, On.Bt{b, low, n}, O, z, Nil{}, 0n <> rest, 0n)}) == G.Pour{[Nat.min(Fe.level_of(x), 5n)], @WF} : G.Pour}:
  %Equal.sym(G.Fill, G.fill.go(6n, Se.parts(tm, late, codes), t, Some{3n}, Game.South{}, 5n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, On.work(a, p, tn, On.Bt{b, low, n}, O, z, Nil{}, 0n <> rest, 0n)}), G.Fill{Fe.level_of(x), Fe.count_of(x), On.work(a, p, tn, Fe.belt_of(x), O, z, Nil{}, M.wake(Fe.woke(Fe.went(x), n), 3n, 0n <> rest), 0n)}, h) :
    {G.absorb(G.capped(1n, _), G.Pour{Nil{}, On.work(a, p, tn, On.Bt{b, low, n}, O, z, Nil{}, 0n <> rest, 0n)}) == G.Pour{[Nat.min(Fe.level_of(x), 5n)], @WF} : G.Pour}
  %Equal.sym(+List<Nat>, M.wake(Fe.woke(Fe.went(x), n), 3n, 0n <> rest), 0n <> M.wake(Fe.woke(Fe.went(x), n), 3n, rest), wake_past(Fe.woke(Fe.went(x), n), rest)) :
    {G.absorb(G.capped(1n, G.Fill{Fe.level_of(x), Fe.count_of(x), On.work(a, p, tn, Fe.belt_of(x), O, z, Nil{}, _, 0n)}), G.Pour{Nil{}, On.work(a, p, tn, On.Bt{b, low, n}, O, z, Nil{}, 0n <> rest, 0n)}) == G.Pour{[Nat.min(Fe.level_of(x), 5n)], @WF} : G.Pour}
  {==}

@def TT = B.tick_of(B.later(clock), warm)
@def TICK = G.tick(plant(tm, late, codes, nm, came), G.State{On.cells(a, p, tn, On.Bt{b, low, n}, O, z), 0n <> rest, [level], clock, warm, False{}})
@def RUN = G.run(28n, Se.parts(tm, late, codes), @TT, @WF)
def tick_is(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +came: Bool, +clock: Nat, +warm: Bool, +a: Nat, +p: U32, +tn: Nat, +O: On.Bt, +z: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +x: Fe.Fr,
  +h: {G.pour(feeds(came), Se.parts(tm, late, codes), @TT, [level], G.Pour{Nil{}, On.work(a, p, tn, On.Bt{b, low, n}, O, z, Nil{}, 0n <> rest, 0n)}) == G.Pour{[Nat.min(Fe.level_of(x), 5n)], @WF} : G.Pour}) ->
    {@TICK == G.close(G.Pour{[Nat.min(Fe.level_of(x), 5n)], @RUN}, B.later(clock), False{}) : G.After}:
  %Equal.sym(G.Pour, G.pour(feeds(came), Se.parts(tm, late, codes), @TT, [level], G.Pour{Nil{}, On.work(a, p, tn, On.Bt{b, low, n}, O, z, Nil{}, 0n <> rest, 0n)}), G.Pour{[Nat.min(Fe.level_of(x), 5n)], @WF}, h) :
    {G.close(G.ran(Se.parts(tm, late, codes), @TT, _), B.later(clock), False{}) == G.close(G.Pour{[Nat.min(Fe.level_of(x), 5n)], @RUN}, B.later(clock), False{}) : G.After}
  {==}

def lev_eq(w: G.Work, +l: Nat, +clock: Nat) -> {lev(G.close(G.Pour{[l], w}, clock, False{})) == l : Nat}:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def lev_is(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +came: Bool, +clock: Nat, +warm: Bool, +a: Nat, +p: U32, +tn: Nat, +O: On.Bt, +z: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +x: Fe.Fr,
  +h: {@TICK == G.close(G.Pour{[Nat.min(Fe.level_of(x), 5n)], @RUN}, B.later(clock), False{}) : G.After}) -> {lev(@TICK) == Nat.min(Fe.level_of(x), 5n) : Nat}:
  %Equal.sym(G.After, @TICK, G.close(G.Pour{[Nat.min(Fe.level_of(x), 5n)], @RUN}, B.later(clock), False{}), h) : {lev(_) == Nat.min(Fe.level_of(x), 5n) : Nat}
  lev_eq(@RUN, Nat.min(Fe.level_of(x), 5n), B.later(clock))

# ---- From the press's turn to the end ----

def few_room(+l: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.add(l, s)), 4n)) -> T.Le(l, 27n):
  @lin{{ l <= 27 ||| 0 + (l + s) <= 4 :: h }}

def few_left(+rest: +List<Nat>, +n3: Nat, +n4: Nat, or: Lo.Ord(Nil{}, rest, n3, n4)) -> T.Le(Tu.tally(rest, Tu.Each{}), 27n):
  (h3, r3) = or
  (h4, r4) = r3
  (h0, r0) = r4
  (hp, hr) = r0
  few_room(Tu.tally(rest, Tu.Each{}), Nat.add(Or.slept(n3), Or.slept(n4)), hr)

def nums(+q: Nat, +D: Nat, +V: Nat, +top: Nat, +N: Nat, +hN: T.Le(N, D), +hq: {q == Nat.mul(10n, D) : Nat}, +hV: {V == Nat.mul(15n, D) : Nat}, +ht: {top == Nat.mul(130n, D) : Nat}) ->
    M.Both(M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(10n, N), q), T.Le(Nat.mul(15n, N), Nat.mul(5n, q)))), M.Both(M.Both(T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), T.Le(Nat.mul(30n, D), Nat.mul(2n, V))),
      M.Both(T.Le(Nat.add(Nat.mul(2n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(30n, D), 0n))), top), T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(16n, q), 0n))))):
  %Equal.sym(Nat, q, Nat.mul(10n, D), hq) : M.Both(M.Both(T.Le(N, _), M.Both(T.Le(Nat.mul(10n, N), _), T.Le(Nat.mul(15n, N), Nat.mul(5n, _)))), M.Both(M.Both(T.Le(Nat.mul(3n, _), Nat.mul(30n, D)), T.Le(Nat.mul(30n, D), Nat.mul(2n, V))),
    M.Both(T.Le(Nat.add(Nat.mul(2n, _), Nat.add(Nat.mul(8n, _), Nat.add(Nat.mul(30n, D), 0n))), top), T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(16n, _), 0n)))))
  %Equal.sym(Nat, V, Nat.mul(15n, D), hV) : M.Both(M.Both(T.Le(N, Nat.mul(10n, D)), M.Both(T.Le(Nat.mul(10n, N), Nat.mul(10n, D)), T.Le(Nat.mul(15n, N), Nat.mul(5n, Nat.mul(10n, D))))), M.Both(M.Both(T.Le(Nat.mul(3n, Nat.mul(10n, D)), Nat.mul(30n, D)), T.Le(Nat.mul(30n, D), Nat.mul(2n, _))),
    M.Both(T.Le(Nat.add(Nat.mul(2n, Nat.mul(10n, D)), Nat.add(Nat.mul(8n, Nat.mul(10n, D)), Nat.add(Nat.mul(30n, D), 0n))), top), T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(16n, Nat.mul(10n, D)), 0n)))))
  %Equal.sym(Nat, top, Nat.mul(130n, D), ht) : M.Both(M.Both(T.Le(N, Nat.mul(10n, D)), M.Both(T.Le(Nat.mul(10n, N), Nat.mul(10n, D)), T.Le(Nat.mul(15n, N), Nat.mul(5n, Nat.mul(10n, D))))), M.Both(M.Both(T.Le(Nat.mul(3n, Nat.mul(10n, D)), Nat.mul(30n, D)), T.Le(Nat.mul(30n, D), Nat.mul(2n, Nat.mul(15n, D)))),
    M.Both(T.Le(Nat.add(Nat.mul(2n, Nat.mul(10n, D)), Nat.add(Nat.mul(8n, Nat.mul(10n, D)), Nat.add(Nat.mul(30n, D), 0n))), _), T.Le(Nat.add(_, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(16n, Nat.mul(10n, D)), 0n)))))
  ((@lin{{ N <= 10 * D ||| N <= D :: hN }}, (@lin{{ 10 * N <= 10 * D ||| N <= D :: hN }}, @lin{{ 15 * N <= 5 * (10 * D) ||| N <= D :: hN }})),
    ((@lin{{ 3 * (10 * D) <= 30 * D }}, @lin{{ 30 * D <= 2 * (15 * D) }}), (@lin{{ 2 * (10 * D) + (8 * (10 * D) + (30 * D + 0)) <= 130 * D }}, @lin{{ 130 * D + (N + 15 * N) <= 16 * (10 * D) + 0 ||| N <= D :: hN }})))

# The books: the belt sells what the press put on it.
def books(+lagN: Nat, +x: Nat, +y: Nat, +lag2: Nat, +w: Nat, +h2: Nat, +sum: Nat, +V: Nat, +e: {sum == h2 : Nat}, +h: T.Le(Nat.add(lagN, Nat.add(x, y)), Nat.add(lag2, Nat.add(w, Nat.mul(h2, V))))) -> T.Le(Nat.add(lagN, Nat.add(x, y)), Nat.add(lag2, Nat.add(w, Nat.mul(sum, V)))):
  %Equal.sym(Nat, sum, h2, e) : T.Le(Nat.add(lagN, Nat.add(x, y)), Nat.add(lag2, Nat.add(w, Nat.mul(_, V))))
  h

# What the tick leaves when the loop is over.
def closed(+ds: +List<Nat>, +a: Nat, +p: U32, +tn: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +sold: Nat, +l: Nat, +clock: Nat, +lag: Nat, +c: Nat, +R: Nat) ->
    {G.close(G.Pour{[l], On.work(a, p, tn, I, O, z, Lo.tail(ds), Nil{}, sold)}, clock, False{}) == G.After{state_of(Id{a, p, tn, I, O, z, List.reverse.go(&2, Nat, ds, Nil{}), lag, c, R, l}, clock, True{}), sold} : G.After}:
  %Equal.sym(+List<Nat>, List.reverse.go(&2, Nat, Lo.tail(ds), Nil{}), 0n <> List.reverse.go(&2, Nat, ds, Nil{}), turned(ds, Nil{})) :
    {G.After{G.State{On.cells(a, p, tn, I, O, z), _, [l], clock, True{}, False{}}, sold} == G.After{state_of(Id{a, p, tn, I, O, z, List.reverse.go(&2, Nat, ds, Nil{}), lag, c, R, l}, clock, True{}), sold} : G.After}
  {==}

# There may be no power in the very first tick.
def cold_of(late: Bool, warm: Bool, +clock: Nat, +lag: Nat, +top: Nat, +h: T.Le(lag, top)) -> Pr.Cold(Pr.power(late, @TT), lag, top):
  match late warm:
    case False{} warm:
      Unit{}
    case True{} True{}:
      Unit{}
    case True{} False{}:
      h

# ---- The tick ----

@def SC = +came: Bool, +g: Nat, +clock: Nat, +warm: Bool, +a: Nat, +p: U32, +tn: Nat, +O: On.Bt, +z: Nat, +rest: +List<Nat>, +lag: Nat, +c: Nat, +R: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat
@def SCA = came, g, clock, warm, a, p, tn, O, z, rest, lag, c, R, level, b, low, n
@def LV = Nat.min(Fe.level_of(x), 5n)
@def ZZ = Cr.credit(@LV, Cr.acct(Fe.level_of(x), gn, gp, came, g), q, ew)
@def RR = M.wake(Fe.woke(Fe.went(x), n), 3n, rest)
@def U0 = Id{a, p, tn, On.Bt{b, low, n}, O, z, rest, lag, c, R, level}
@def G2 = owes(lev(@TICK), gn, gp, came, g)

def in_fed(x: Fe.Fr, @C, +came: Bool, +g: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, +n4: Nat, +rest2: +List<Nat>, i: Fi.In_of(x, rs, N, q, 0n, ew, gn, gp, g, came, W, lag, a), +or: Lo.Ord(Nil{}, rest2, Lo.nap(Fe.belt_of(x)), n4)) ->
    M.Both(Lo.In_b(Fe.belt_of(x), rs, N, q, @ZZ, W, lag, a, Tu.tally(rest2, Tu.Of{3n})), T.Le(@ZZ, Nat.mul(5n, q))):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, +k}:
      (i1, i2) = i
      (Pr.in_as(On.Bt{b2, low2, n2}, rs, N, q, Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew), W, lag, a, Or.awake(n2), Tu.tally(rest2, Tu.Of{3n}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{3n}), Or.awake(n2), Pr.of_3(rest2, n2, n4, or)), i1), i2)

def is_con(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      True{}

def con_nil(+i: Nat, +more: +List<Nat>, +e: {Con{i, more} == Nil{} : +List<Nat>}) -> Empty:
  A.true_false(Equal.cong(+List<Nat>, Bool, xs => is_con(xs), Con{i, more}, Nil{}, e))

def more_top(+l: Nat, +top: Nat, +N: Nat, +h: T.Le(l, top)) -> T.Le(l, Nat.add(top, N)):
  @lin{{ l <= top + N ||| l <= top :: h }}

def quiet_as(@C, +a: Nat, +p: U32, +tn: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +rest: +List<Nat>, +lag: Nat, +c: Nat, +R: Nat, +level: Nat, +g: Nat, +h: Nat, +e: {g == h : Nat}, y: Quiet(Id{a, p, tn, I, O, z, rest, lag, c, R, level}, @CA, g)) -> Quiet(Id{a, p, tn, I, O, z, rest, lag, c, R, level}, @CA, h):
  %e : Quiet(Id{a, p, tn, I, O, z, rest, lag, c, R, level}, @CA, _)
  y

# After the loop: the state of the next tick.
def ends(@C, @SC, +x: Fe.Fr, +th: {@TICK == G.close(G.Pour{[@LV], @RUN}, B.later(clock), False{}) : G.After}, +e5: T.Le(@ZZ, Nat.mul(5n, q)),
  +a2: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +rest2: +List<Nat>, +lag2: Nat, +c2: Nat, +R2: Nat, +w2: Ck.Wound(tm, 1n+c2, R2, p2), +c30: T.Le(1n+c2, 30n), +lt: T.Le(lag2, top),
  +bk: T.Le(Nat.add(Nat.add(lag, N), Nat.add(Nat.mul(Lo.held(O), V), Nat.mul(1n+c2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+c, D), Nat.mul(Lo.held(O2), V)))),
  +rn: {@RUN == G.run(27n, Se.parts(tm, late, codes), @TT, On.work(a2, p2, tn2, Fe.belt_of(x), O2, z, [0n], rest2, 0n)) : G.Work}, +y: Lo.St, +ye: {G.run(27n, Se.parts(tm, late, codes), @TT, On.work(a2, p2, tn2, Fe.belt_of(x), O2, z, [0n], rest2, 0n)) == Lo.work_st(y, p2, tn2) : G.Work},
  +td: {Lo.todo_of(y) == Nil{} : +List<Nat>}, inv: Lo.Inv(y, tm, late, codes, @TT, rs, ro, N, q, @ZZ, Nat.mul(1n+c2, D), lag2, R2, top, 15n, p2, tn2, Lo.held(O2))) -> Next(@CA, came, @U0, clock, warm, g):
  match y:
    case Lo.St{+a3, +I3, +O3, +z3, +ds, Con{+i, +more}, +sold}:
      Empty.absurd(Next(@CA, came, @U0, clock, warm, g), con_nil(i, more, td))
    case Lo.St{+a3, +I3, +O3, +z3, +ds, Nil{}, +sold}:
      (i3, r) = inv
      (o3, r2) = r
      (or, sm) = r2
      +eq = {Equal.trans(G.After, @TICK, G.close(G.Pour{[@LV], On.work(a3, p2, tn2, I3, O3, z3, Lo.tail(ds), Nil{}, sold)}, B.later(clock), False{}), G.After{state_of(Id{a3, p2, tn2, I3, O3, z3, List.reverse.go(&2, Nat, ds, Nil{}), lag2, c2, R2, @LV}, B.later(clock), True{}), sold},
        (%Equal.trans(G.Work, @RUN, G.run(27n, Se.parts(tm, late, codes), @TT, On.work(a2, p2, tn2, Fe.belt_of(x), O2, z, [0n], rest2, 0n)), On.work(a3, p2, tn2, I3, O3, z3, Lo.tail(ds), Nil{}, sold), rn, ye) : {@TICK == G.close(G.Pour{[@LV], _}, B.later(clock), False{}) : G.After}; th),
        closed(ds, a3, p2, tn2, I3, O3, z3, sold, @LV, B.later(clock), lag2, c2, R2)) : {@TICK == G.After{state_of(Id{a3, p2, tn2, I3, O3, z3, List.reverse.go(&2, Nat, ds, Nil{}), lag2, c2, R2, @LV}, B.later(clock), True{}), sold} : G.After}}
      (Id{a3, p2, tn2, I3, O3, z3, List.reverse.go(&2, Nat, ds, Nil{}), lag2, c2, R2, @LV}, (sold, (eq,
        (quiet_as(@CA, a3, p2, tn2, I3, O3, z3, List.reverse.go(&2, Nat, ds, Nil{}), lag2, c2, R2, @LV, owes(@LV, gn, gp, came, g), @G2,
            Equal.cong(Nat, Nat, m => owes(m, gn, gp, came, g), @LV, lev(@TICK), Equal.sym(Nat, lev(@TICK), @LV, lev_is(tm, late, codes, nm, came, clock, warm, a, p, tn, O, z, rest, b, low, n, level, x, th))),
            (i3, (o3, (w2, (c30, (ord_back(ds, Lo.nap(I3), Lo.nap(O3), or), (lt, e5))))))),
          books(Nat.add(lag, N), Nat.mul(Lo.held(O), V), Nat.mul(1n+c2, D), lag2, Nat.mul(1n+c, D), Lo.held(O2), Nat.add(sold, Lo.held(O3)), V, sm, bk)))))

def after_loop(@C, @SC, +x: Fe.Fr, +th: {@TICK == G.close(G.Pour{[@LV], @RUN}, B.later(clock), False{}) : G.After}, +e5: T.Le(@ZZ, Nat.mul(5n, q)),
  +a2: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +rest2: +List<Nat>, +lag2: Nat, +c2: Nat, +R2: Nat, +w2: Ck.Wound(tm, 1n+c2, R2, p2), +c30: T.Le(1n+c2, 30n), +lt: T.Le(lag2, top),
  +bk: T.Le(Nat.add(Nat.add(lag, N), Nat.add(Nat.mul(Lo.held(O), V), Nat.mul(1n+c2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+c, D), Nat.mul(Lo.held(O2), V)))),
  +ve: {Se.visit(tm, late, codes, @TT, 0n, On.work(a, p, tn, Fe.belt_of(x), O, z, Nil{}, @RR, 0n)) == On.work(a2, p2, tn2, Fe.belt_of(x), O2, z, [0n], rest2, 0n) : G.Work},
  lo: Lo.End(27n, tm, late, codes, @TT, rs, ro, N, q, @ZZ, Nat.mul(1n+c2, D), lag2, R2, top, 15n, p2, tn2, Lo.held(O2), Lo.St{a2, Fe.belt_of(x), O2, z, Nil{}, rest2, 0n})) -> Next(@CA, came, @U0, clock, warm, g):
  (+y, r) = lo
  (+ye, r2) = r
  (inv, td) = r2
  ends(@CA, @SCA, x, th, e5, a2, p2, tn2, O2, rest2, lag2, c2, R2, w2, c30, lt, bk,
    Equal.cong(G.Work, G.Work, w => G.run(27n, Se.parts(tm, late, codes), @TT, w), Se.visit(tm, late, codes, @TT, 0n, On.work(a, p, tn, Fe.belt_of(x), O, z, Nil{}, @RR, 0n)), On.work(a2, p2, tn2, Fe.belt_of(x), O2, z, [0n], rest2, 0n), ve),
    y, ye, td, inv)

def after_press(y: Pr.Pr, @C, @H, @SC, +x: Fe.Fr, +th: {@TICK == G.close(G.Pour{[@LV], @RUN}, B.later(clock), False{}) : G.After}, +e5: T.Le(@ZZ, Nat.mul(5n, q)),
  f: Pr.Fine(y, tm, late, codes, @TT, rs, ro, N, D, q, V, @ZZ, top, a, p, tn, Fe.belt_of(x), O, z, @RR, Nat.add(lag, N), c, R),
  n6: M.Both(M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(10n, N), q), T.Le(Nat.mul(15n, N), Nat.mul(5n, q)))), M.Both(M.Both(T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), T.Le(Nat.mul(30n, D), Nat.mul(2n, V))),
      M.Both(T.Le(Nat.add(Nat.mul(2n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(30n, D), 0n))), top), T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(16n, q), 0n)))))) -> Next(@CA, came, @U0, clock, warm, g):
  match y:
    case Pr.Pr{+a2, +p2, +tn2, +O2, +rest2, +lag2, +c2, +R2}:
      (+ve, f1) = f
      (i2, f2) = f1
      (o2, f3) = f2
      (+w2, f4) = f3
      (+c30, f5) = f4
      (+or2, f6) = f5
      (+lt, bk) = f6
      (n1, n2) = n6
      (n3, n4) = n1
      (n5, h5) = n4
      (n7, n8) = n2
      (n9, h4) = n8
      after_loop(@CA, @SCA, x, th, e5, a2, p2, tn2, O2, rest2, lag2, c2, R2, w2, c30, lt, bk, ve,
        Lo.loop(27n, tm, late, codes, @TT, rs, ro, N, q, @ZZ, Nat.mul(1n+c2, D), lag2, R2, top, 15n, p2, tn2, Lo.held(O2), okI, iI, jI, okO, iO, jO, e5, more_top(lag2, top, N, lt), h5, h4,
          Lo.St{a2, Fe.belt_of(x), O2, z, Nil{}, rest2, 0n}, (i2, (o2, (or2, {==}))), few_left(rest2, Lo.nap(Fe.belt_of(x)), Lo.nap(O2), or2)))

def turned_on(@C, @H, @SC, +x: Fe.Fr, +th: {@TICK == G.close(G.Pour{[@LV], @RUN}, B.later(clock), False{}) : G.After}, +e5: T.Le(@ZZ, Nat.mul(5n, q)),
  +n6: M.Both(M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(10n, N), q), T.Le(Nat.mul(15n, N), Nat.mul(5n, q)))), M.Both(M.Both(T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), T.Le(Nat.mul(30n, D), Nat.mul(2n, V))),
      M.Both(T.Le(Nat.add(Nat.mul(2n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(30n, D), 0n))), top), T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(16n, q), 0n))))),
  tn1: Pr.Turn(tm, late, codes, @TT, rs, ro, N, D, q, V, @ZZ, top, a, p, tn, Fe.belt_of(x), O, z, @RR, Nat.add(lag, N), c, R)) -> Next(@CA, came, @U0, clock, warm, g):
  (y, f) = tn1
  after_press(y, @CA, @HA, @SCA, x, th, e5, f, n6)

# The press's turn after the feed.
def fed_with(@C, @H, @SC, +hl: T.Le(lag, top), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +cold: Pr.Cold(Pr.power(late, @TT), Nat.add(lag, N), top), +x: Fe.Fr, +th: {@TICK == G.close(G.Pour{[@LV], @RUN}, B.later(clock), False{}) : G.After},
  +or2: Lo.Ord(Nil{}, @RR, Lo.nap(Fe.belt_of(x)), Lo.nap(O)), +i1: Lo.In_b(Fe.belt_of(x), rs, N, q, @ZZ, Nat.mul(1n+c, D), Nat.add(lag, N), a, Tu.tally(@RR, Tu.Of{3n})), +e5: T.Le(@ZZ, Nat.mul(5n, q)),
  +n6: M.Both(M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(10n, N), q), T.Le(Nat.mul(15n, N), Nat.mul(5n, q)))), M.Both(M.Both(T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), T.Le(Nat.mul(30n, D), Nat.mul(2n, V))),
      M.Both(T.Le(Nat.add(Nat.mul(2n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(30n, D), 0n))), top), T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(16n, q), 0n)))))) -> Next(@CA, came, @U0, clock, warm, g):
  (n1, n2) = n6
  (n7, n8) = n2
  (+h3, hv2) = n7
  (+htop, h4) = n8
  turned_on(@CA, @HA, @SCA, x, th, e5, n6,
    Pr.press(tm, late, codes, @TT, rs, ro, N, D, q, V, @ZZ, top, okO, iO, jO, e5, h3, hv2, htop, a, p, tn, Fe.belt_of(x), O, z, @RR, Nat.add(lag, N), c, R, i1, o, w, c30, or2, @lin{{ lag + N <= top + D ||| lag <= top :: hl ||| N <= D :: hN }}, cold))

def fed_press(@C, @H, @SC, +hl: T.Le(lag, top), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +cold: Pr.Cold(Pr.power(late, @TT), Nat.add(lag, N), top), +x: Fe.Fr, +th: {@TICK == G.close(G.Pour{[@LV], @RUN}, B.later(clock), False{}) : G.After},
  +or2: Lo.Ord(Nil{}, @RR, Lo.nap(Fe.belt_of(x)), Lo.nap(O)), i: M.Both(Lo.In_b(Fe.belt_of(x), rs, N, q, @ZZ, Nat.mul(1n+c, D), Nat.add(lag, N), a, Tu.tally(@RR, Tu.Of{3n})), T.Le(@ZZ, Nat.mul(5n, q))),
  +n6: M.Both(M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(10n, N), q), T.Le(Nat.mul(15n, N), Nat.mul(5n, q)))), M.Both(M.Both(T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), T.Le(Nat.mul(30n, D), Nat.mul(2n, V))),
      M.Both(T.Le(Nat.add(Nat.mul(2n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(30n, D), 0n))), top), T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(16n, q), 0n)))))) -> Next(@CA, came, @U0, clock, warm, g):
  (i1, e5) = i
  fed_with(@CA, @HA, @SCA, hl, o, w, c30, cold, x, th, or2, i1, e5, n6)

def next_fed(@C, @H, @SC, +hl: T.Le(lag, top), +ow: T.Le(@G2, gp), +ee: T.Le(Cr.credit(level, g, q, ew), Nat.mul(5n, q)), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), or: Lo.Ord(Nil{}, rest, n, Lo.nap(O)), +cold: Pr.Cold(Pr.power(late, @TT), Nat.add(lag, N), top),
  +wt: Nat, +kw: Ta.K(rs, b, low, wt), +iw: Su.Item(N, q, 0n, Cr.credit(level, g, q, ew), Nat.mul(1n+c, D), a, Li.count(b), lag, wt, 0n), +dw: In.Dry(b, low, n), +x: Fe.Fr, +th: {@TICK == G.close(G.Pour{[@LV], @RUN}, B.later(clock), False{}) : G.After}, +wn: Fe.Went(rs, wt, Nat.add(M.ones(came), level), b, low, n, x),
  +n6: M.Both(M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(10n, N), q), T.Le(Nat.mul(15n, N), Nat.mul(5n, q)))), M.Both(M.Both(T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), T.Le(Nat.mul(30n, D), Nat.mul(2n, V))),
      M.Both(T.Le(Nat.add(Nat.mul(2n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(30n, D), 0n))), top), T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(16n, q), 0n)))))) -> Next(@CA, came, @U0, clock, warm, g):
  (n1, n2) = n6
  (+n3, n4) = n1
  (+h10, h5) = n4
  +or2 = {ord_fed(x, rs, wt, Nat.add(M.ones(came), level), b, low, n, rest, Lo.nap(O), wn, or) : Lo.Ord(Nil{}, @RR, Lo.nap(Fe.belt_of(x)), Lo.nap(O))}
  +ow2 = {(%lev_is(tm, late, codes, nm, came, clock, warm, a, p, tn, O, z, rest, b, low, n, level, x, th) : T.Le(owes(_, gn, gp, came, g), gp); ow) : T.Le(owes(@LV, gn, gp, came, g), gp)}
  fed_press(@CA, @HA, @SCA, hl, o, w, c30, cold, x, th, or2,
    in_fed(x, @CA, came, g, Nat.mul(1n+c, D), Nat.add(lag, N), a, 0n, Lo.nap(O), @RR,
      Fi.fill_in(x, rs, On.quick(), 15n, okI, iI, jI, gn, gp, g, q, ew, N, fq, fg, fn, n3, h10, h5, 0n, Nat.mul(1n+c, D), a, lag, level, came, b, low, n, ow2, ee, wt, kw, iw, dw, wn), or2), n6)

def enough(b: Li.Pos) -> T.Le(4n, Nat.add(6n, Li.count(b))):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{x}:
      {==}
    case Li.P2{x, y}:
      {==}
    case Li.P3{x, y, v}:
      {==}

def next_poured(@C, @H, @SC, +hl: T.Le(lag, top), +ow: T.Le(@G2, gp), +ee: T.Le(Cr.credit(level, g, q, ew), Nat.mul(5n, q)), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), or: Lo.Ord(Nil{}, rest, n, Lo.nap(O)), +cold: Pr.Cold(Pr.power(late, @TT), Nat.add(lag, N), top),
  +wt: Nat, +kw: Ta.K(rs, b, low, wt), +iw: Su.Item(N, q, 0n, Cr.credit(level, g, q, ew), Nat.mul(1n+c, D), a, Li.count(b), lag, wt, 0n), +dw: In.Dry(b, low, n), fr: Fe.End(6n, tm, late, codes, @TT, a, p, tn, O, z, Nil{}, 0n <> rest, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, wt)) -> Next(@CA, came, @U0, clock, warm, g):
  (+x, r) = fr
  (+h, wn) = r
  next_fed(@CA, @HA, @SCA, hl, ow, ee, o, w, c30, or, cold, wt, kw, iw, dw, x,
    tick_is(tm, late, codes, nm, came, clock, warm, a, p, tn, O, z, rest, b, low, n, level, x, poured(tm, late, codes, @TT, came, a, p, tn, O, z, rest, b, low, n, level, x, h)), wn, nums(q, D, V, top, N, hN, hq, hV, ht))

# THE NEXT TICK, whatever arrives. ow: the supply keeps its guarantee.
def next_b(@C, @H, @SC, +ow: T.Le(@G2, gp), +cold: Pr.Cold(Pr.power(late, @TT), Nat.add(lag, N), top), qu: Quiet(@U0, @CA, g)) -> Next(@CA, came, @U0, clock, warm, g):
  (i, q1) = qu
  (+wt, i1) = i
  (+kw, i2) = i1
  (+iw, dw) = i2
  (+o, q2) = q1
  (+w, q3) = q2
  (+c30, q4) = q3
  (or, q5) = q4
  (+hl, ee) = q5
  next_poured(@CA, @HA, @SCA, hl, ow, ee, o, w, c30, or, cold, wt, kw, iw, dw,
    Fe.rounds.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, @TT, a, p, tn, O, z, Nil{}, 0n <> rest, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, On.quick(), 15n, okI, okN, wt, kw, enough(b), {==}))

def next(u: Id, @C, @H, +came: Bool, +clock: Nat, +warm: Bool, +g: Nat, +ow: T.Le(owes(lev(G.tick(plant(tm, late, codes, nm, came), state_of(u, clock, warm))), gn, gp, came, g), gp), +cold: Pr.Cold(Pr.power(late, @TT), Nat.add(lag_of(u), N), top), qu: Quiet(u, @CA, g)) -> Next(@CA, came, u, clock, warm, g):
  match u:
    case Id{+a, +p, +tn, On.Bt{+b, +low, +n}, +O, +z, +rest, +lag, +c, +R, +level}:
      next_b(@CA, @HA, @SCA, ow, cold, qu)
