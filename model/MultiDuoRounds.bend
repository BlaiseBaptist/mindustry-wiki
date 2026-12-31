import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiOne.bend as On
import ./MultiQuickUp.bend as Qu
import ./MultiSteps.bend as Se
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# # What the outside brings to the 3x4 of MultiOne.bend at the start of a tick: the
# rounds of its one feed. After PyraFeed.bend; written by explore/multi/gen_duo_five.py and fill.py
# from explore/multi/src. wt: the visits the belt needed before.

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

# From (level, b, low, n) to the state r: nothing went in and all is the same, or
# the belt is one of the list again, with five visits an item more. Nothing more goes in.
def Went(+rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, r: Fr) -> Data:
  match r:
    case Fr{+lv, count, +b2, +low2, n2, 0n}:
      M.Both(M.Both({lv == level : Nat}, M.Both({b2 == b : Li.Pos}, M.Both({low2 == low : U32}, {n2 == n : Nat}))), {open(lv, b2, low2) == False{} : Bool})
    case Fr{+lv, count, +b2, +low2, n2, 1n++k}:
      M.Both(M.Both({level == Nat.add(lv, 1n+k) : Nat}, M.Both(M.Both({Li.count(b2) == Nat.add(Li.count(b), 1n+k) : Nat}, M.Yes(Li.some(b2))), M.Both(Ta.K(rs, b2, low2, Nat.add(wt, Nat.mul(5n, 1n+k))), {n2 == 0n : Nat}))), {open(lv, b2, low2) == False{} : Bool})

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
    case 1n++k:
      %Equal.sym(Nat, Nat.sub(k, 0n), k, sub_none(k)) : {1n+k == 1n+_ : Nat}
      {==}

def plus_one(+a: Nat) -> {1n+a == Nat.add(a, 1n) : Nat}:
  Equal.trans(Nat, 1n+a, 1n+Nat.add(a, 0n), Nat.add(a, 1n), Equal.cong(Nat, Nat, q => 1n+q, a, Nat.add(a, 0n), Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a))), Equal.sym(Nat, Nat.add(a, 1n), 1n+Nat.add(a, 0n), A.add_succ(a, 0n)))

def more(r: Fr) -> Fr:
  match r:
    case Fr{lv, count, b2, low2, n2, k}:
      Fr{lv, count, b2, low2, n2, 1n+k}

def further(+rs: +List<Ta.Page>, +b2: Li.Pos, +low2: U32, +n2: Nat, +wt: Nat, +k: Nat, r: M.Both(Ta.K(rs, b2, low2, Nat.add(Nat.add(wt, 5n), Nat.mul(5n, 1n+k))), {n2 == 0n : Nat})) -> M.Both(Ta.K(rs, b2, low2, Nat.add(wt, Nat.mul(5n, 2n+k))), {n2 == 0n : Nat}):
  (h, e) = r
  (Ta.k_more(rs, b2, low2, Nat.add(Nat.add(wt, 5n), Nat.mul(5n, 1n+k)), Nat.add(wt, Nat.mul(5n, 2n+k)), h, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{5n}}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.V{0n}, T.Times{5n, T.Plus{T.K{2n}, T.V{1n}}}}}, [], [wt, k], Unit{}, {==})), e)

# One more round before: the first item, then the rest.
def went_on(r: Fr, +rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +lv1: {level == 1n+Nat.sub(level, 1n) : Nat}, +k0: Ta.K(rs, Li.push(b), low, Nat.add(wt, 5n)), w: Went(rs, Nat.add(wt, 5n), Nat.sub(level, 1n), Li.push(b), low, 0n, r), pc: M.Both({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b))))) -> Went(rs, wt, level, b, low, n, more(r)):
  match r:
    case Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, st) = w
      (e1, r1) = e
      (+e2, r2) = r1
      (e3, e4) = r2
      (+c1, +c2) = pc
      ((Equal.trans(Nat, level, 1n+Nat.sub(level, 1n), Nat.add(lv, 1n), lv1, (%e1 : {1n+_ == Nat.add(lv, 1n) : Nat}; plus_one(lv))),
        (((%Equal.sym(Li.Pos, b2, Li.push(b), e2) : {Li.count(_) == Nat.add(Li.count(b), 1n) : Nat}; Equal.trans(Nat, Li.count(Li.push(b)), 1n+Li.count(b), Nat.add(Li.count(b), 1n), c1, plus_one(Li.count(b)))), (%Equal.sym(Li.Pos, b2, Li.push(b), e2) : M.Yes(Li.some(_)); c2)),
          ((%Equal.sym(Li.Pos, b2, Li.push(b), e2) : Ta.K(rs, _, low2, Nat.add(wt, Nat.mul(5n, 1n))); %Equal.sym(U32, low2, low, e3) : Ta.K(rs, Li.push(b), _, Nat.add(wt, Nat.mul(5n, 1n))); Ta.k_more(rs, Li.push(b), low, Nat.add(wt, 5n), Nat.add(wt, Nat.mul(5n, 1n)), k0, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{5n}}, T.Plus{T.V{0n}, T.Times{5n, T.K{1n}}}}, [], [wt], Unit{}, {==}))), e4))), st)
    case Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (c0, so) = cs
      (c1, c2) = pc
      ((Equal.trans(Nat, level, 1n+Nat.sub(level, 1n), Nat.add(lv, 2n+k), lv1, Equal.trans(Nat, 1n+Nat.sub(level, 1n), 1n+Nat.add(lv, 1n+k), Nat.add(lv, 2n+k), Equal.cong(Nat, Nat, q => 1n+q, Nat.sub(level, 1n), Nat.add(lv, 1n+k), e1), Equal.sym(Nat, Nat.add(lv, 2n+k), 1n+Nat.add(lv, 1n+k), A.add_succ(lv, 1n+k)))),
        ((Equal.trans(Nat, Li.count(b2), Nat.add(Li.count(Li.push(b)), 1n+k), Nat.add(Li.count(b), 2n+k), c0, Equal.trans(Nat, Nat.add(Li.count(Li.push(b)), 1n+k), Nat.add(1n+Li.count(b), 1n+k), Nat.add(Li.count(b), 2n+k), Equal.cong(Nat, Nat, q => Nat.add(q, 1n+k), Li.count(Li.push(b)), 1n+Li.count(b), c1), Equal.sym(Nat, Nat.add(Li.count(b), 2n+k), 1n+Nat.add(Li.count(b), 1n+k), A.add_succ(Li.count(b), 1n+k)))), so), further(rs, b2, low2, n2, wt, k, r2))), st)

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

# A coal put on the belt adds at most five visits.
def Rises(+rs: +List<Ta.Page>) -> Data:
  M.Both(M.Yes(Qu.rises(rs, rs)), {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat})

def push_five(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okN: Rises(rs), +b: Li.Pos, +low: U32, +wt: Nat, k: Ta.K(rs, b, low, wt), +tk: M.Yes(Li.takes(b, low))) -> Ta.K(rs, Li.push(b), low, Nat.add(wt, 5n)):
  (+up, o) = okN
  Ta.k_more(rs, Li.push(b), low, 5n+wt, Nat.add(wt, 5n), Qu.k_rise(rs, speed, most, okT, o, up, b, low, wt, k, tk), T.lin(T.Claim{T.Plus{T.K{5n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{5n}}}, [], [wt], Unit{}, {==}))
