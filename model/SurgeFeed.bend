import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./SurgeOne.bend as On
import ./SurgeSoft.bend as Sf
import ./SurgeSteps.bend as Se
import ./Timing.bend as T

# What the outside brings to the 5x3 of SurgeOne.bend at the start of a tick.
# Written by explore/surge/gen/gen_feed.py and fill.py.

# A feed's state after its rounds: how many wait, how many went in, the belt.
type Fr is Data:
  Fr{level: Nat, count: Nat, b: Li.Pos, low: U32, n: Nat, k: Nat}

# The belt was asleep and got an item.
def woke(k: Nat, +n: Nat) -> Bool:
  match k:
    case 0n:
      False{}
    case 1n+j:
      Nat.is_eq(n, 60n)

def open(+level: Nat, +b: Li.Pos, +low: U32) -> Bool:
  Nat.is_le(1n, level) && Li.takes(b, low)

# w0: the most visits the belt needed before; an item makes it at most step more.
# From (level, b, low, n) to the state r: nothing went in and all is the same, or
# the belt is one of the list again. Nothing more goes in.
def Went(+rs: +List<Ta.Page>, +step: Nat, +w0: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, r: Fr) -> Data:
  match r:
    case Fr{+lv, count, +b2, +low2, n2, 0n}:
      M.Both(M.Both({lv == level : Nat}, M.Both({b2 == b : Li.Pos}, M.Both({low2 == low : U32}, {n2 == n : Nat}))), {open(lv, b2, low2) == False{} : Bool})
    case Fr{+lv, count, +b2, +low2, n2, 1n++k}:
      M.Both(M.Both({level == Nat.add(lv, 1n+k) : Nat}, M.Both(M.Both({Li.count(b2) == Nat.add(Li.count(b), 1n+k) : Nat}, M.Yes(Li.some(b2))), M.Both(Ta.K(rs, b2, low2, Nat.add(w0, Nat.mul(1n+k, step))), {n2 == 0n : Nat}))), {open(lv, b2, low2) == False{} : Bool})

def push_count(b: Li.Pos, +low: U32, +h: M.Yes(Li.takes(b, low))) -> M.Both({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b)))):
  match b:
    case Li.P0{}:
      ({==}, {==})
    case Li.P1{p}:
      ({==}, {==})
    case Li.P2{p, q}:
      ({==}, {==})
    case Li.P3{p, q, r}:
      Empty.absurd(M.Both({3n == 4n : Nat}, M.Yes(True{})), M.clash(h))

def and_true(a: Bool, h: M.Yes(a)) -> M.Yes(a && True{}):
  match a:
    case True{}:
      h
    case False{}:
      h

def sub_none(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def level_one(level: Nat, +h: M.Yes(Nat.is_le(1n, level))) -> {level == 1n+Nat.sub(level, 1n) : Nat}:
  match level:
    case 0n:
      Empty.absurd({0n == 1n : Nat}, M.clash(h))
    case 1n+k:
      %Equal.sym(Nat, Nat.sub(k, 0n), k, sub_none(k)) : {1n+k == 1n+_ : Nat}
      {==}

def plus_one(+a: Nat) -> {1n+a == Nat.add(a, 1n) : Nat}:
  Equal.trans(Nat, 1n+a, 1n+Nat.add(a, 0n), Nat.add(a, 1n), Equal.cong(Nat, Nat, q => 1n+q, a, Nat.add(a, 0n), Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a))), Equal.sym(Nat, Nat.add(a, 1n), 1n+Nat.add(a, 0n), A.add_succ(a, 0n)))

def more(r: Fr) -> Fr:
  match r:
    case Fr{lv, count, b2, low2, n2, k}:
      Fr{lv, count, b2, low2, n2, 1n+k}

# One more round before: the first item, then the rest.
def went_on(r: Fr, +rs: +List<Ta.Page>, +step: Nat, +w0: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +lv1: {level == 1n+Nat.sub(level, 1n) : Nat}, +k0: Ta.K(rs, Li.push(b), low, Nat.add(w0, step)), w: Went(rs, step, Nat.add(w0, step), Nat.sub(level, 1n), Li.push(b), low, 0n, r), pc: M.Both({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b))))) -> Went(rs, step, w0, level, b, low, n, more(r)):
  match r:
    case Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, st) = w
      (e1, r1) = e
      (+e2, r2) = r1
      (e3, e4) = r2
      (+c1, +c2) = pc
      ((Equal.trans(Nat, level, 1n+Nat.sub(level, 1n), Nat.add(lv, 1n), lv1, (%e1 : {1n+_ == Nat.add(lv, 1n) : Nat}; plus_one(lv))),
        (((%Equal.sym(Li.Pos, b2, Li.push(b), e2) : {Li.count(_) == Nat.add(Li.count(b), 1n) : Nat}; Equal.trans(Nat, Li.count(Li.push(b)), 1n+Li.count(b), Nat.add(Li.count(b), 1n), c1, plus_one(Li.count(b)))), (%Equal.sym(Li.Pos, b2, Li.push(b), e2) : M.Yes(Li.some(_)); c2)),
          ((%Equal.sym(Li.Pos, b2, Li.push(b), e2) : Ta.K(rs, _, low2, Nat.add(w0, Nat.mul(1n, step))); %Equal.sym(U32, low2, low, e3) : Ta.K(rs, Li.push(b), _, Nat.add(w0, Nat.mul(1n, step))); Ta.k_more(rs, Li.push(b), low, Nat.add(w0, step), Nat.add(w0, Nat.mul(1n, step)), k0, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}}, [], [w0, step], Unit{}, {==}))), e4))), st)
    case Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (c0, so) = cs
      (r3, r4) = r2
      (c1, c2) = pc
      ((Equal.trans(Nat, level, 1n+Nat.sub(level, 1n), Nat.add(lv, 2n+k), lv1, Equal.trans(Nat, 1n+Nat.sub(level, 1n), 1n+Nat.add(lv, 1n+k), Nat.add(lv, 2n+k), Equal.cong(Nat, Nat, q => 1n+q, Nat.sub(level, 1n), Nat.add(lv, 1n+k), e1), Equal.sym(Nat, Nat.add(lv, 2n+k), 1n+Nat.add(lv, 1n+k), A.add_succ(lv, 1n+k)))),
        ((Equal.trans(Nat, Li.count(b2), Nat.add(Li.count(Li.push(b)), 1n+k), Nat.add(Li.count(b), 2n+k), c0, Equal.trans(Nat, Nat.add(Li.count(Li.push(b)), 1n+k), Nat.add(1n+Li.count(b), 1n+k), Nat.add(Li.count(b), 2n+k), Equal.cong(Nat, Nat, q => Nat.add(q, 1n+k), Li.count(Li.push(b)), 1n+Li.count(b), c1), Equal.sym(Nat, Nat.add(Li.count(b), 2n+k), 1n+Nat.add(Li.count(b), 1n+k), A.add_succ(Li.count(b), 1n+k)))), so), (Ta.k_more(rs, b2, low2, Nat.add(Nat.add(w0, step), Nat.mul(1n+k, step)), Nat.add(w0, Nat.mul(2n+k, step)), r3, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [w0, step, Nat.mul(k, step)], Unit{}, {==})), r4))), st)

def level_of(r: Fr) -> Nat:
  match r:
    case Fr{lv, count, b2, low2, n2, k}:
      lv

def count_of(r: Fr) -> Nat:
  match r:
    case Fr{lv, count, b2, low2, n2, k}:
      count

def belt_of(r: Fr) -> On.Bt:
  match r:
    case Fr{lv, count, b2, low2, n2, k}:
      On.Bt{b2, low2, n2}

def went(r: Fr) -> Nat:
  match r:
    case Fr{lv, count, b2, low2, n2, k}:
      k

# The first item woke the belt if it slept; the later ones find it awake.
def wakes(k: Nat, +n: Nat, +i: Nat, +todo: +List<Nat>) -> {M.wake(woke(k, 0n), i, M.wake(Nat.is_eq(n, 60n), i, todo)) == M.wake(Nat.is_eq(n, 60n), i, todo) : +List<Nat>}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      {==}

def more_belt(r: Fr) -> {belt_of(more(r)) == belt_of(r) : On.Bt}:
  match r:
    case Fr{lv, count, b2, low2, n2, k}:
      {==}

def no_room(b: Li.Pos, +low: U32, +h: T.Le(4n, Li.count(b))) -> Empty:
  match b:
    case Li.P0{}:
      M.clash(h)
    case Li.P1{p}:
      M.clash(h)
    case Li.P2{p, q}:
      M.clash(h)
    case Li.P3{p, q, r}:
      M.clash(h)

def room_more(+q: Nat, +b: Li.Pos, +low: U32, pc: M.Both({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b)))), +en: T.Le(4n, 1n+Nat.add(q, Li.count(b)))) -> T.Le(4n, Nat.add(q, Li.count(Li.push(b)))):
  (e, o) = pc
  %Equal.sym(Nat, Li.count(Li.push(b)), 1n+Li.count(b), e) : T.Le(4n, Nat.add(q, _))
  %Equal.sym(Nat, Nat.add(q, 1n+Li.count(b)), 1n+Nat.add(q, Li.count(b)), A.add_succ(q, Li.count(b))) : T.Le(4n, _)
  en

# ---- The feed of block 1 ----

def gives_1.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.push(b), low, 0n}, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.push(b), low, 0n}, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{1n}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))} == Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.push(b), low, 0n}, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_1(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(lv && ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.push(b), low, 0n}, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.push(b), low, 0n}, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)) : Maybe<&2, G.Work>}
      gives_1.at(ok, tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, e2, Li.enter(b, 0n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_1(m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {open(level, b, low) == False{} : Bool}) -> {G.fill.go(m, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 7n, 1n, 0n, G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)}) == G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : G.Fill}:
  match m:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(_, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.push(b), low, 0n}, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)) : Maybe<&2, G.Work>}; ripe_1(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 7n, 1n, 0n, G.fed(_, level, 1n, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))) == G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : G.Fill}
      stuck_1(q, tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, h)

def same_1(r: Fr, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, belt_of(r), B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(r), 0n), 1n, M.wake(Nat.is_eq(n, 60n), 1n, todo)), sold)} == G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, belt_of(more(r)), B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 1n, todo), sold)} : G.Fill}:
  match r:
    case Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(woke(k, 0n), 1n, M.wake(Nat.is_eq(n, 60n), 1n, todo)), M.wake(Nat.is_eq(n, 60n), 1n, todo), wakes(k, n, 1n, todo)) :
        {G.Fill{lv, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b2, low2, n2}, B2, B3, B4, O, x1, x2, x3, x4, done, _, sold)} == G.Fill{lv, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b2, low2, n2}, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)} : G.Fill}
      {==}

def End_1(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +step: Nat, +w0: Nat) -> Data:
  Sigma<&2, &2, Fr, r => M.Both({G.fill.go(m, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 7n, 1n, 0n, G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)}) == G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, belt_of(r), B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(r), n), 1n, todo), sold)} : G.Fill}, Went(rs, step, w0, level, b, low, n, r))>

def step_1(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +step: Nat, +w0: Nat, +e: {open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, Nat.add(w0, step)),
  nx: End_1(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, step, Nat.add(w0, step))) -> End_1(1n+m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, w0):
  (+r, eh) = nx
  (+q, w) = eh
  (more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)), Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.push(b), low, 0n}, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(_, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.push(b), low, 0n}, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)) : Maybe<&2, G.Work>}; ripe_1(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(m, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 7n, 1n, 0n, G.fed(_, level, 1n, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, n}, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))) == G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, belt_of(more(r)), B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 1n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(m, Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, 7n, 1n, 0n, G.Fill{Nat.sub(level, 1n), 1n+count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.push(b), low, 0n}, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)}), G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, belt_of(r), B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(r), 0n), 1n, M.wake(Nat.is_eq(n, 60n), 1n, todo)), sold)}, G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, belt_of(more(r)), B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 1n, todo), sold)}, q, same_1(r, tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, n))),
    went_on(r, rs, step, w0, level, b, low, n, level_one(level, l), kp, w, push_count(b, low, tk))))

def rounds_1.at(m: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +e: {open(level, b, low) == ok : Bool}) -> End_1(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt):
  match m ok:
    case +m False{}:
      (Fr{level, count, b, low, n, 0n}, (stuck_1(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_1(0n, tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt), no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Sf.k_climb(rs, speed, most, step, okT, sf, b, low, wt, k, and_true(Li.takes(b, low), tk), tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, step))}
      step_1(q, tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt, e, l, tk, kp,
        rounds_1.at(q, open(Nat.sub(level, 1n), Li.push(b), low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B2, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, step, sf, Nat.add(wt, step), kp, room_more(q, b, low, push_count(b, low, tk), en), {==}))

# ---- The feed of block 2 ----

def gives_2.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.push(b), low, 0n}, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.push(b), low, 0n}, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{2n}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold))} == Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.push(b), low, 0n}, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_2(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(lv && ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.push(b), low, 0n}, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.push(b), low, 0n}, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)) : Maybe<&2, G.Work>}
      gives_2.at(ok, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, e2, Li.enter(b, 1n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_2(m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {open(level, b, low) == False{} : Bool}) -> {G.fill.go(m, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 8n, 1n, 1n, G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)}) == G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : G.Fill}:
  match m:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(_, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.push(b), low, 0n}, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)) : Maybe<&2, G.Work>}; ripe_2(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 8n, 1n, 1n, G.fed(_, level, 1n, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold))) == G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : G.Fill}
      stuck_2(q, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, h)

def same_2(r: Fr, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, belt_of(r), B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(r), 0n), 2n, M.wake(Nat.is_eq(n, 60n), 2n, todo)), sold)} == G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, belt_of(more(r)), B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 2n, todo), sold)} : G.Fill}:
  match r:
    case Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(woke(k, 0n), 2n, M.wake(Nat.is_eq(n, 60n), 2n, todo)), M.wake(Nat.is_eq(n, 60n), 2n, todo), wakes(k, n, 2n, todo)) :
        {G.Fill{lv, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b2, low2, n2}, B3, B4, O, x1, x2, x3, x4, done, _, sold)} == G.Fill{lv, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b2, low2, n2}, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)} : G.Fill}
      {==}

def End_2(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +step: Nat, +w0: Nat) -> Data:
  Sigma<&2, &2, Fr, r => M.Both({G.fill.go(m, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 8n, 1n, 1n, G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)}) == G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, belt_of(r), B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(r), n), 2n, todo), sold)} : G.Fill}, Went(rs, step, w0, level, b, low, n, r))>

def step_2(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +step: Nat, +w0: Nat, +e: {open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, Nat.add(w0, step)),
  nx: End_2(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, step, Nat.add(w0, step))) -> End_2(1n+m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, w0):
  (+r, eh) = nx
  (+q, w) = eh
  (more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)), Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.push(b), low, 0n}, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(_, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.push(b), low, 0n}, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)) : Maybe<&2, G.Work>}; ripe_2(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(m, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 8n, 1n, 1n, G.fed(_, level, 1n, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, n}, B3, B4, O, x1, x2, x3, x4, done, todo, sold))) == G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, belt_of(more(r)), B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 2n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(m, Se.parts(tm, late, codes), t, Some{2n}, Game.East{}, 8n, 1n, 1n, G.Fill{Nat.sub(level, 1n), 1n+count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.push(b), low, 0n}, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold)}), G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, belt_of(r), B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(r), 0n), 2n, M.wake(Nat.is_eq(n, 60n), 2n, todo)), sold)}, G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, belt_of(more(r)), B3, B4, O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 2n, todo), sold)}, q, same_2(r, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, todo, sold, n))),
    went_on(r, rs, step, w0, level, b, low, n, level_one(level, l), kp, w, push_count(b, low, tk))))

def rounds_2.at(m: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +e: {open(level, b, low) == ok : Bool}) -> End_2(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt):
  match m ok:
    case +m False{}:
      (Fr{level, count, b, low, n, 0n}, (stuck_2(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_2(0n, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt), no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Sf.k_climb(rs, speed, most, step, okT, sf, b, low, wt, k, and_true(Li.takes(b, low), tk), tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, step))}
      step_2(q, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt, e, l, tk, kp,
        rounds_2.at(q, open(Nat.sub(level, 1n), Li.push(b), low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B3, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 2n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, step, sf, Nat.add(wt, step), kp, room_more(q, b, low, push_count(b, low, tk), en), {==}))

# ---- The feed of block 3 ----

def gives_3.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, B.supply(9n), 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.push(b), low, 0n}, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(_, G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, B.supply(9n), 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(_, G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, B.supply(9n), 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)) == Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.push(b), low, 0n}, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{3n}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold))} == Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.push(b), low, 0n}, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_3(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, B.supply(9n), 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(lv && ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.push(b), low, 0n}, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, B.supply(9n), 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, B.supply(9n), 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.push(b), low, 0n}, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold)) : Maybe<&2, G.Work>}
      gives_3.at(ok, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, e2, Li.enter(b, 2n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_3(m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {open(level, b, low) == False{} : Bool}) -> {G.fill.go(m, Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, 9n, 1n, 2n, G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)}) == G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)} : G.Fill}:
  match m:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, B.supply(9n), 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, B.supply(9n), 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(_, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.push(b), low, 0n}, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold)) : Maybe<&2, G.Work>}; ripe_3(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, 9n, 1n, 2n, G.fed(_, level, 1n, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold))) == G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)} : G.Fill}
      stuck_3(q, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, h)

def same_3(r: Fr, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, belt_of(r), B4, O, x1, x2, x3, x4, done, M.wake(woke(went(r), 0n), 3n, M.wake(Nat.is_eq(n, 60n), 3n, todo)), sold)} == G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, belt_of(more(r)), B4, O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 3n, todo), sold)} : G.Fill}:
  match r:
    case Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(woke(k, 0n), 3n, M.wake(Nat.is_eq(n, 60n), 3n, todo)), M.wake(Nat.is_eq(n, 60n), 3n, todo), wakes(k, n, 3n, todo)) :
        {G.Fill{lv, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b2, low2, n2}, B4, O, x1, x2, x3, x4, done, _, sold)} == G.Fill{lv, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b2, low2, n2}, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold)} : G.Fill}
      {==}

def End_3(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +step: Nat, +w0: Nat) -> Data:
  Sigma<&2, &2, Fr, r => M.Both({G.fill.go(m, Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, 9n, 1n, 2n, G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)}) == G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, belt_of(r), B4, O, x1, x2, x3, x4, done, M.wake(woke(went(r), n), 3n, todo), sold)} : G.Fill}, Went(rs, step, w0, level, b, low, n, r))>

def step_3(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +step: Nat, +w0: Nat, +e: {open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, Nat.add(w0, step)),
  nx: End_3(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, step, Nat.add(w0, step))) -> End_3(1n+m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, w0):
  (+r, eh) = nx
  (+q, w) = eh
  (more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, B.supply(9n), 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)), Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.push(b), low, 0n}, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, B.supply(9n), 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(_, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.push(b), low, 0n}, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold)) : Maybe<&2, G.Work>}; ripe_3(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(m, Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, 9n, 1n, 2n, G.fed(_, level, 1n, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, n}, B4, O, x1, x2, x3, x4, done, todo, sold))) == G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, belt_of(more(r)), B4, O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 3n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(m, Se.parts(tm, late, codes), t, Some{3n}, Game.West{}, 9n, 1n, 2n, G.Fill{Nat.sub(level, 1n), 1n+count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.push(b), low, 0n}, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold)}), G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, belt_of(r), B4, O, x1, x2, x3, x4, done, M.wake(woke(went(r), 0n), 3n, M.wake(Nat.is_eq(n, 60n), 3n, todo)), sold)}, G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, belt_of(more(r)), B4, O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 3n, todo), sold)}, q, same_3(r, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, todo, sold, n))),
    went_on(r, rs, step, w0, level, b, low, n, level_one(level, l), kp, w, push_count(b, low, tk))))

def rounds_3.at(m: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +e: {open(level, b, low) == ok : Bool}) -> End_3(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt):
  match m ok:
    case +m False{}:
      (Fr{level, count, b, low, n, 0n}, (stuck_3(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_3(0n, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt), no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Sf.k_climb(rs, speed, most, step, okT, sf, b, low, wt, k, and_true(Li.takes(b, low), tk), tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, step))}
      step_3(q, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt, e, l, tk, kp,
        rounds_3.at(q, open(Nat.sub(level, 1n), Li.push(b), low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B4, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, step, sf, Nat.add(wt, step), kp, room_more(q, b, low, push_count(b, low, tk), en), {==}))

# ---- The feed of block 4 ----

def gives_4.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, B.supply(10n), 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.push(b), low, 0n}, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(_, G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, B.supply(10n), 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Li.taken_or(_, G.Belt{Li.load(3n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low) == Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, B.supply(10n), 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)) == Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.push(b), low, 0n}, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(3n, b), 3n, 0, low), Some{G.Belt{Li.load(3n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{4n}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold))} == Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.push(b), low, 0n}, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def ripe_4(lv: Bool, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +e1: {Nat.is_le(1n, level) == lv : Bool}, +e2: {Li.takes(b, low) == ok : Bool}) -> {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, B.supply(10n), 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(lv && ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.push(b), low, 0n}, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)) : Maybe<&2, G.Work>}:
  match lv:
    case False{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), False{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, B.supply(10n), 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(1n, level), True{}, e1) : {G.ripe_give(_, Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, B.supply(10n), 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(ok, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.push(b), low, 0n}, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)) : Maybe<&2, G.Work>}
      gives_4.at(ok, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, todo, sold, b, low, n, e2, Li.enter(b, 3n, low))

# Nothing goes in: the rounds that are left change nothing.
def stuck_4(m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +h: {open(level, b, low) == False{} : Bool}) -> {G.fill.go(m, Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, 10n, 1n, 3n, G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)}) == G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)} : G.Fill}:
  match m:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, B.supply(10n), 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)), None{}, (%h : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, B.supply(10n), 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(_, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.push(b), low, 0n}, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)) : Maybe<&2, G.Work>}; ripe_4(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(q, Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, 10n, 1n, 3n, G.fed(_, level, 1n, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold))) == G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)} : G.Fill}
      stuck_4(q, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, h)

def same_4(r: Fr, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat) ->
    {G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, belt_of(r), O, x1, x2, x3, x4, done, M.wake(woke(went(r), 0n), 4n, M.wake(Nat.is_eq(n, 60n), 4n, todo)), sold)} == G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, belt_of(more(r)), O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 4n, todo), sold)} : G.Fill}:
  match r:
    case Fr{+lv, +count, +b2, +low2, +n2, +k}:
      %Equal.sym(+List<Nat>, M.wake(woke(k, 0n), 4n, M.wake(Nat.is_eq(n, 60n), 4n, todo)), M.wake(Nat.is_eq(n, 60n), 4n, todo), wakes(k, n, 4n, todo)) :
        {G.Fill{lv, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b2, low2, n2}, O, x1, x2, x3, x4, done, _, sold)} == G.Fill{lv, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b2, low2, n2}, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)} : G.Fill}
      {==}

def End_4(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +step: Nat, +w0: Nat) -> Data:
  Sigma<&2, &2, Fr, r => M.Both({G.fill.go(m, Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, 10n, 1n, 3n, G.Fill{level, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)}) == G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, belt_of(r), O, x1, x2, x3, x4, done, M.wake(woke(went(r), n), 4n, todo), sold)} : G.Fill}, Went(rs, step, w0, level, b, low, n, r))>

def step_4(+m: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +step: Nat, +w0: Nat, +e: {open(level, b, low) == True{} : Bool}, +l: M.Yes(Nat.is_le(1n, level)), +tk: M.Yes(Li.takes(b, low)), +kp: Ta.K(rs, Li.push(b), low, Nat.add(w0, step)),
  nx: End_4(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, step, Nat.add(w0, step))) -> End_4(1n+m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, w0):
  (+r, eh) = nx
  (+q, w) = eh
  (more(r), (
    (%Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, B.supply(10n), 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)), Some{On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.push(b), low, 0n}, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)}, (%e : {G.ripe_give(Nat.is_le(1n, level), Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, B.supply(10n), 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold)) == On.gave(_, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.push(b), low, 0n}, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)) : Maybe<&2, G.Work>}; ripe_4(Nat.is_le(1n, level), Li.takes(b, low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, {==}, {==}))) :
        {G.fill.go(m, Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, 10n, 1n, 3n, G.fed(_, level, 1n, count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, n}, O, x1, x2, x3, x4, done, todo, sold))) == G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, belt_of(more(r)), O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 4n, todo), sold)} : G.Fill};
      Equal.trans(G.Fill, G.fill.go(m, Se.parts(tm, late, codes), t, Some{4n}, Game.West{}, 10n, 1n, 3n, G.Fill{Nat.sub(level, 1n), 1n+count, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.push(b), low, 0n}, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold)}), G.Fill{level_of(r), count_of(r), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, belt_of(r), O, x1, x2, x3, x4, done, M.wake(woke(went(r), 0n), 4n, M.wake(Nat.is_eq(n, 60n), 4n, todo)), sold)}, G.Fill{level_of(more(r)), count_of(more(r)), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, belt_of(more(r)), O, x1, x2, x3, x4, done, M.wake(woke(went(more(r)), n), 4n, todo), sold)}, q, same_4(r, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, todo, sold, n))),
    went_on(r, rs, step, w0, level, b, low, n, level_one(level, l), kp, w, push_count(b, low, tk))))

def rounds_4.at(m: Nat, ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat, +count: Nat, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +wt: Nat, +k: Ta.K(rs, b, low, wt), +en: T.Le(4n, Nat.add(m, Li.count(b))), +e: {open(level, b, low) == ok : Bool}) -> End_4(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt):
  match m ok:
    case +m False{}:
      (Fr{level, count, b, low, n, 0n}, (stuck_4(m, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, e), ((({==}, ({==}, ({==}, {==}))), e))))
    case 0n True{}:
      Empty.absurd(End_4(0n, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt), no_room(b, low, en))
    case 1n++q True{}:
      +l = {M.left(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Nat.is_le(1n, level))}
      +tk = {M.right(Nat.is_le(1n, level), Li.takes(b, low), e) : M.Yes(Li.takes(b, low))}
      +kp = {Sf.k_climb(rs, speed, most, step, okT, sf, b, low, wt, k, and_true(Li.takes(b, low), tk), tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, step))}
      step_4(q, tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, todo, sold, b, low, n, level, count, rs, step, wt, e, l, tk, kp,
        rounds_4.at(q, open(Nat.sub(level, 1n), Li.push(b), low), tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, O, x1, x2, x3, x4, done, M.wake(Nat.is_eq(n, 60n), 4n, todo), sold, Li.push(b), low, 0n, Nat.sub(level, 1n), 1n+count, rs, speed, most, okT, step, sf, Nat.add(wt, step), kp, room_more(q, b, low, push_count(b, low, tk), en), {==}))

