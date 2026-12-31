import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveGive.bend as Fg
import ./FiveLift.bend as Li
import ./FivePull.bend as Pu
import ./FiveSix.bend as S
import ./FiveSixOre.bend as O
import ./FiveState.bend as F
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# What one step of the unloader 6 does with coal or sand, on numbers. If A has
# room it gets one from the fuller of R and H, unless one of these is empty and
# has gone unused for longer; else R and H share. Written by explore/three/gen/six5.py.

def have(+o: En.Ore, +w: F.Who, +z: F.Z) -> Nat:
  O.have(o, w, z)

# To whom and from whom.
type Way6 is Data:
  Keep{}
  AR{}
  AH{}
  RH{}
  HR{}

# ---- Small steps ----

def one_or(n: Nat, +e: M.Yes(Li.some(n))) -> T.Le(1n, n):
  match n:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), A.false_true(e))
    case 1n+k:
      A.zero_le(k)

def none_of(n: Nat, +e: M.No(Li.some(n))) -> {n == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      Empty.absurd({1n+k == 0n : Nat}, A.true_false(e))

def key_le(+x: B.Stat, +y: B.Stat, +n: Nat, +m: Nat, +f: U.Fore(x, y), +ex: {U.key_of(x) == Li.rank(n) : Nat}, +ey: {U.key_of(y) == Li.rank(m) : Nat}) -> T.Le(n, m):
  Li.rank_le(n, m, (%ey : T.Le(Li.rank(n), _)
    (%ex : T.Le(_, U.key_of(y))
      U.fore_key(x, y, f))))

def same_three(+x: Nat, +y: Nat, +e: M.Yes(Nat.is_eq(Nat.mul(3n, x), Nat.mul(3n, y)))) -> {x == y : Nat}:
  A.le_antisym(x, y, Li.third(x, y, A.le_of_eq(Nat.mul(3n, x), Nat.mul(3n, y), A.eq_of_is_eq(Nat.mul(3n, x), Nat.mul(3n, y), e))), Li.third(y, x, A.le_of_eq(Nat.mul(3n, y), Nat.mul(3n, x), Equal.sym(Nat, Nat.mul(3n, x), Nat.mul(3n, y), A.eq_of_is_eq(Nat.mul(3n, x), Nat.mul(3n, y), e)))))

def eq_flip(+a: Nat, +b: Nat, +e: M.Yes(Nat.is_eq(a, b))) -> M.Yes(Nat.is_eq(b, a)):
  A.is_eq_of_eq(b, a, Equal.sym(Nat, a, b, A.eq_of_is_eq(a, b, e)))

def not_none(+n: Nat, +h: T.Le(1n, n), +e: M.Yes(Nat.is_eq(Nat.mul(3n, n), 0n))) -> Empty:
  +z = {same_three(n, 0n, e) : {n == 0n : Nat}}
  A.false_true((%z : T.Le(1n, _)
    h))

def eq_no(+n: Nat, +m: Nat, +e: {n == m : Nat}) -> M.Yes(Nat.is_eq(Nat.mul(3n, n), Nat.mul(3n, m))):
  %e : M.Yes(Nat.is_eq(Nat.mul(3n, n), Nat.mul(3n, _)))
  A.is_eq_refl(Nat.mul(3n, n))

# q holds at least as many as p, they aren't equal or q is full, and p has room: q holds more.
def strict(+p: Nat, +q: Nat, +h: T.Le(p, q), n: {p == q : Nat} -> Empty, x: {Nat.is_lt(p, q) == True{} : Bool} | {Nat.is_le(q, p) == True{} : Bool}) -> T.Le(1n+p, q):
  match x:
    case Inl{a}:
      A.succ_le_of_lt(p, q, a)
    case Inr{b}:
      Empty.absurd(T.Le(1n+p, q), n(A.le_antisym(p, q, h, b)))

def no_both(+p: Nat, +e: M.Yes(Bool.not(True{}) || Bool.not(Nat.is_lt(p, 10n))), +r: M.Yes(Nat.is_lt(p, 10n))) -> Empty:
  A.false_true((%r : M.Yes(Bool.not(_))
    e))

def more_or(+p: Nat, +q: Nat, x: {p == q : Nat} | ({p == q : Nat} -> Empty), +h: T.Le(p, q), +r: M.Yes(Nat.is_lt(p, 10n)), +c: M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, q), Nat.mul(3n, p))) || Bool.not(Nat.is_lt(q, 10n)))) -> T.Le(1n+p, q):
  match x:
    case Inl{+e}:
      Empty.absurd(T.Le(1n+p, q), no_both(p, (%eq_no(p, p, {==}) : M.Yes(Bool.not(_) || Bool.not(Nat.is_lt(p, 10n)))
        (%Equal.sym(Nat, p, q, e) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, _), Nat.mul(3n, p))) || Bool.not(Nat.is_lt(_, 10n)))
          c)), r))
    case Inr{n}:
      strict(p, q, h, n, A.lt_or_ge(p, q))

def more_of(+p: Nat, +q: Nat, +h: T.Le(p, q), +r: M.Yes(Nat.is_lt(p, 10n)), +c: M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, q), Nat.mul(3n, p))) || Bool.not(Nat.is_lt(q, 10n)))) -> T.Le(1n+p, q):
  more_or(p, q, A.dec_eq(p, q), h, r, c)

# ---- What it sees, as numbers ----

def key_r(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat) -> {U.key_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))) == Li.rank(have(o, F.R{}, z)) : Nat}:
  Equal.cong(B.Stat, Nat, x => U.key_of(x), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)), B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}, O.look_r(o, t, l, b, z, ur))

def gives_r(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat) -> {B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))) == Li.some(have(o, F.R{}, z)) : Bool}:
  Equal.cong(B.Stat, Bool, x => B.gives_of(x), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)), B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}, O.look_r(o, t, l, b, z, ur))

def load_r(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat) -> {U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))) == Nat.mul(3n, have(o, F.R{}, z)) : Nat}:
  Equal.cong(B.Stat, Nat, x => U.load_at(x), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)), B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}, O.look_r(o, t, l, b, z, ur))

def key_h(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat) -> {U.key_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))) == Li.rank(have(o, F.H{}, z)) : Nat}:
  Equal.cong(B.Stat, Nat, x => U.key_of(x), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)), B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)}, O.look_h(o, t, l, b, z, uh))

def gives_h(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat) -> {B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))) == Li.some(have(o, F.H{}, z)) : Bool}:
  Equal.cong(B.Stat, Bool, x => B.gives_of(x), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)), B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)}, O.look_h(o, t, l, b, z, uh))

def load_h(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat) -> {U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))) == Nat.mul(3n, have(o, F.H{}, z)) : Nat}:
  Equal.cong(B.Stat, Nat, x => U.load_at(x), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)), B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)}, O.look_h(o, t, l, b, z, uh))

def takes_a(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat) -> {B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))) == Nat.is_lt(have(o, F.A{}, z), 10n) : Bool}:
  Equal.cong(B.Stat, Bool, x => B.takes_of(x), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)), B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, Nat.is_lt(have(o, F.A{}, z), 10n)}, O.look_a(o, t, l, b, z, ua))

def takes_r(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat) -> {B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))) == Nat.is_lt(have(o, F.R{}, z), 10n) : Bool}:
  Equal.cong(B.Stat, Bool, x => B.takes_of(x), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)), B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}, O.look_r(o, t, l, b, z, ur))

def takes_h(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat) -> {B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))) == Nat.is_lt(have(o, F.H{}, z), 10n) : Bool}:
  Equal.cong(B.Stat, Bool, x => B.takes_of(x), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)), B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)}, O.look_h(o, t, l, b, z, uh))

# R is the first that takes it: H holds no less.
def low_r_or(c: Bool, +o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +r: M.Yes(Nat.is_lt(have(o, F.R{}, z), 10n)), +q: {Nat.is_lt(have(o, F.H{}, z), 10n) == c : Bool}) -> T.Le(have(o, F.R{}, z), have(o, F.H{}, z)):
  match c:
    case True{}:
      key_le(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)), have(o, F.R{}, z), have(o, F.H{}, z), Pu.first_of(S.pr(ur), S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), e, S.ph(uh), S.of_h(g, ua, ur, uh), Equal.trans(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Nat.is_lt(have(o, F.H{}, z), 10n), True{}, takes_h(o, g, t, l, b, k, z, rest, ua, ur, uh), q)), key_r(o, g, t, l, b, k, z, rest, ua, ur, uh), key_h(o, g, t, l, b, k, z, rest, ua, ur, uh))
    case False{}:
      A.le_trans(have(o, F.R{}, z), 10n, have(o, F.H{}, z), A.lt_le(have(o, F.R{}, z), 10n, r), A.le_of_lt_false(have(o, F.H{}, z), 10n, q))

def low_r(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +r: M.Yes(Nat.is_lt(have(o, F.R{}, z), 10n))) -> T.Le(have(o, F.R{}, z), have(o, F.H{}, z)):
  low_r_or(Nat.is_lt(have(o, F.H{}, z), 10n), o, g, t, l, b, k, z, rest, ua, ur, uh, e, r, {==})

# R is the last that gives it: H holds no more.
def high_r_or(c: Bool, +o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +q: {Li.some(have(o, F.H{}, z)) == c : Bool}) -> T.Le(have(o, F.H{}, z), have(o, F.R{}, z)):
  match c:
    case True{}:
      key_le(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)), have(o, F.H{}, z), have(o, F.R{}, z), Pu.last_of(S.pr(ur), S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), e, S.ph(uh), S.of_h(g, ua, ur, uh), Equal.trans(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Li.some(have(o, F.H{}, z)), True{}, gives_h(o, g, t, l, b, k, z, rest, ua, ur, uh), q)), key_h(o, g, t, l, b, k, z, rest, ua, ur, uh), key_r(o, g, t, l, b, k, z, rest, ua, ur, uh))
    case False{}:
      %Equal.sym(Nat, have(o, F.H{}, z), 0n, none_of(have(o, F.H{}, z), q)) : T.Le(_, have(o, F.R{}, z))
      A.zero_le(have(o, F.R{}, z))

def high_r(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}) -> T.Le(have(o, F.H{}, z), have(o, F.R{}, z)):
  high_r_or(Li.some(have(o, F.H{}, z)), o, g, t, l, b, k, z, rest, ua, ur, uh, e, {==})

# R takes it though A has room: it is empty, and A was used no earlier.
def tie_r(+n: Nat, +ua: Nat, +u: Nat, +z: {n == 0n : Nat}, +f: M.No(B.before(B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, True{}}, B.Stat{3n, Game.East{}, 1n+u, Nat.mul(3n, n), Li.some(n), Nat.is_lt(n, 10n)}))) -> T.Le(ua, u):
  A.le_of_lt_false(u, ua, (%z : M.No(B.before(B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, True{}}, B.Stat{3n, Game.East{}, 1n+u, Nat.mul(3n, _), Li.some(_), Nat.is_lt(_, 10n)}))
    f))

def past_r_in(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +q: M.Yes(Nat.is_lt(have(o, F.A{}, z), 10n)), +f: U.Fore(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))) -> M.Both({have(o, F.R{}, z) == 0n : Nat}, T.Le(ua, ur)):
  +f1 = {(%O.look_r(o, t, l, b, z, ur) : M.No(B.before(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)), _))
    f) : M.No(B.before(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)), B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}))}
  +f2 = {(%O.look_a(o, t, l, b, z, ua) : M.No(B.before(_, B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}))
    f1) : M.No(B.before(B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, Nat.is_lt(have(o, F.A{}, z), 10n)}, B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}))}
  +f3 = {(%q : M.No(B.before(B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, _}, B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}))
    f2) : M.No(B.before(B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, True{}}, B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}))}
  +z1 = {A.le_zero(have(o, F.R{}, z), key_le(B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}, B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, True{}}, have(o, F.R{}, z), 0n, f3, {==}, {==})) : {have(o, F.R{}, z) == 0n : Nat}}
  (z1, tie_r(have(o, F.R{}, z), ua, ur, z1, f3))

def Late_R(+o: En.Ore, +z: F.Z, +ua: Nat, +u: Nat) -> Data:
  St.OneOf(T.Le(10n, have(o, F.A{}, z)), M.Both({have(o, F.R{}, z) == 0n : Nat}, T.Le(ua, u)))

def past_r_or(c: Bool, +o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +q: {Nat.is_lt(have(o, F.A{}, z), 10n) == c : Bool}) -> Late_R(o, z, ua, ur):
  match c:
    case True{}:
      Inr{past_r_in(o, g, t, l, b, k, z, rest, ua, ur, uh, q, Pu.first_of(S.pr(ur), S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), e, S.pa(ua), S.of_a(g, ua, ur, uh), Equal.trans(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), Nat.is_lt(have(o, F.A{}, z), 10n), True{}, takes_a(o, g, t, l, b, k, z, rest, ua, ur, uh), q)))}
    case False{}:
      Inl{A.le_of_lt_false(have(o, F.A{}, z), 10n, q)}

def past_r(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}) -> Late_R(o, z, ua, ur):
  past_r_or(Nat.is_lt(have(o, F.A{}, z), 10n), o, g, t, l, b, k, z, rest, ua, ur, uh, e, {==})

# H is the first that takes it: R holds no less.
def low_h_or(c: Bool, +o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +r: M.Yes(Nat.is_lt(have(o, F.H{}, z), 10n)), +q: {Nat.is_lt(have(o, F.R{}, z), 10n) == c : Bool}) -> T.Le(have(o, F.H{}, z), have(o, F.R{}, z)):
  match c:
    case True{}:
      key_le(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)), have(o, F.H{}, z), have(o, F.R{}, z), Pu.first_of(S.ph(uh), S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), e, S.pr(ur), S.of_r(g, ua, ur, uh), Equal.trans(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Nat.is_lt(have(o, F.R{}, z), 10n), True{}, takes_r(o, g, t, l, b, k, z, rest, ua, ur, uh), q)), key_h(o, g, t, l, b, k, z, rest, ua, ur, uh), key_r(o, g, t, l, b, k, z, rest, ua, ur, uh))
    case False{}:
      A.le_trans(have(o, F.H{}, z), 10n, have(o, F.R{}, z), A.lt_le(have(o, F.H{}, z), 10n, r), A.le_of_lt_false(have(o, F.R{}, z), 10n, q))

def low_h(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +r: M.Yes(Nat.is_lt(have(o, F.H{}, z), 10n))) -> T.Le(have(o, F.H{}, z), have(o, F.R{}, z)):
  low_h_or(Nat.is_lt(have(o, F.R{}, z), 10n), o, g, t, l, b, k, z, rest, ua, ur, uh, e, r, {==})

# H is the last that gives it: R holds no more.
def high_h_or(c: Bool, +o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +q: {Li.some(have(o, F.R{}, z)) == c : Bool}) -> T.Le(have(o, F.R{}, z), have(o, F.H{}, z)):
  match c:
    case True{}:
      key_le(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)), have(o, F.R{}, z), have(o, F.H{}, z), Pu.last_of(S.ph(uh), S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), e, S.pr(ur), S.of_r(g, ua, ur, uh), Equal.trans(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Li.some(have(o, F.R{}, z)), True{}, gives_r(o, g, t, l, b, k, z, rest, ua, ur, uh), q)), key_r(o, g, t, l, b, k, z, rest, ua, ur, uh), key_h(o, g, t, l, b, k, z, rest, ua, ur, uh))
    case False{}:
      %Equal.sym(Nat, have(o, F.R{}, z), 0n, none_of(have(o, F.R{}, z), q)) : T.Le(_, have(o, F.H{}, z))
      A.zero_le(have(o, F.H{}, z))

def high_h(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}) -> T.Le(have(o, F.R{}, z), have(o, F.H{}, z)):
  high_h_or(Li.some(have(o, F.R{}, z)), o, g, t, l, b, k, z, rest, ua, ur, uh, e, {==})

# H takes it though A has room: it is empty, and A was used no earlier.
def tie_h(+n: Nat, +ua: Nat, +u: Nat, +z: {n == 0n : Nat}, +f: M.No(B.before(B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, True{}}, B.Stat{5n, Game.North{}, 1n+u, Nat.mul(3n, n), Li.some(n), Nat.is_lt(n, 10n)}))) -> T.Le(ua, u):
  A.le_of_lt_false(u, ua, (%z : M.No(B.before(B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, True{}}, B.Stat{5n, Game.North{}, 1n+u, Nat.mul(3n, _), Li.some(_), Nat.is_lt(_, 10n)}))
    f))

def past_h_in(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +q: M.Yes(Nat.is_lt(have(o, F.A{}, z), 10n)), +f: U.Fore(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)), U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))) -> M.Both({have(o, F.H{}, z) == 0n : Nat}, T.Le(ua, uh)):
  +f1 = {(%O.look_h(o, t, l, b, z, uh) : M.No(B.before(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)), _))
    f) : M.No(B.before(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)), B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)}))}
  +f2 = {(%O.look_a(o, t, l, b, z, ua) : M.No(B.before(_, B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)}))
    f1) : M.No(B.before(B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, Nat.is_lt(have(o, F.A{}, z), 10n)}, B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)}))}
  +f3 = {(%q : M.No(B.before(B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, _}, B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)}))
    f2) : M.No(B.before(B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, True{}}, B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)}))}
  +z1 = {A.le_zero(have(o, F.H{}, z), key_le(B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)}, B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, True{}}, have(o, F.H{}, z), 0n, f3, {==}, {==})) : {have(o, F.H{}, z) == 0n : Nat}}
  (z1, tie_h(have(o, F.H{}, z), ua, uh, z1, f3))

def Late_H(+o: En.Ore, +z: F.Z, +ua: Nat, +u: Nat) -> Data:
  St.OneOf(T.Le(10n, have(o, F.A{}, z)), M.Both({have(o, F.H{}, z) == 0n : Nat}, T.Le(ua, u)))

def past_h_or(c: Bool, +o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +q: {Nat.is_lt(have(o, F.A{}, z), 10n) == c : Bool}) -> Late_H(o, z, ua, uh):
  match c:
    case True{}:
      Inr{past_h_in(o, g, t, l, b, k, z, rest, ua, ur, uh, q, Pu.first_of(S.ph(uh), S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), e, S.pa(ua), S.of_a(g, ua, ur, uh), Equal.trans(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), Nat.is_lt(have(o, F.A{}, z), 10n), True{}, takes_a(o, g, t, l, b, k, z, rest, ua, ur, uh), q)))}
    case False{}:
      Inl{A.le_of_lt_false(have(o, F.A{}, z), 10n, q)}

def past_h(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}) -> Late_H(o, z, ua, uh):
  past_h_or(Nat.is_lt(have(o, F.A{}, z), 10n), o, g, t, l, b, k, z, rest, ua, ur, uh, e, {==})

# ---- The step ----

# One of the ore less in w.
def drop(o: En.Ore, +p: F.Pot) -> F.Pot:
  match o:
    case En.Coal{}:
      F.Pot{Nat.sub(F.p_coal(p), 1n), F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}
    case En.Sand{}:
      F.Pot{F.p_coal(p), Nat.sub(F.p_sand(p), 1n), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}

def shift(+o: En.Ore, +to: F.Who, +from: F.Who, +z: F.Z) -> F.Z:
  F.set_pot(from, drop(o, F.pot(from, z)), Fg.fed(o, to, z))

def moved(+o: En.Ore, x: Way6, +z: F.Z) -> F.Z:
  match x:
    case Keep{}:
      z
    case AR{}:
      shift(o, F.A{}, F.R{}, z)
    case AH{}:
      shift(o, F.A{}, F.H{}, z)
    case RH{}:
      shift(o, F.R{}, F.H{}, z)
    case HR{}:
      shift(o, F.H{}, F.R{}, z)

def clock(x: Way6, +now: U32, +full: U32) -> U32:
  match x:
    case Keep{}:
      M.lower(now, full)
    case o:
      (now - full : U32)

# When each happens.
def Why(+o: En.Ore, x: Way6, +z: F.Z, +ua: Nat, +ur: Nat, +uh: Nat) -> Data:
  match x:
    case Keep{}:
      M.Both(T.Le(10n, have(o, F.A{}, z)), M.Both({have(o, F.R{}, z) == have(o, F.H{}, z) : Nat}, M.Both(T.Le(1n, have(o, F.R{}, z)), T.Le(1n+have(o, F.R{}, z), 10n))))
    case AR{}:
      M.Both(T.Le(1n+have(o, F.A{}, z), 10n), M.Both(T.Le(1n, have(o, F.R{}, z)), T.Le(have(o, F.H{}, z), have(o, F.R{}, z))))
    case AH{}:
      M.Both(T.Le(1n+have(o, F.A{}, z), 10n), M.Both(T.Le(1n, have(o, F.H{}, z)), T.Le(have(o, F.R{}, z), have(o, F.H{}, z))))
    case RH{}:
      M.Both(T.Le(1n+have(o, F.R{}, z), 10n), M.Both(T.Le(1n+have(o, F.R{}, z), have(o, F.H{}, z)), Late_R(o, z, ua, ur)))
    case HR{}:
      M.Both(T.Le(1n+have(o, F.H{}, z), 10n), M.Both(T.Le(1n+have(o, F.H{}, z), have(o, F.R{}, z)), Late_H(o, z, ua, uh)))

# How long each has gone unused then.
def Mem(x: Way6, +ua: Nat, +ur: Nat, +uh: Nat, +qa: Nat, +qr: Nat, +qh: Nat) -> Data:
  match x:
    case Keep{}:
      St.OneOf(St.OneOf(T.Le(ua, ur), T.Le(ua, uh)), M.Both(T.Le(1n+qr, qa), T.Le(1n+qh, qa)))
    case AR{}:
      Unit
    case AH{}:
      Unit
    case o:
      M.Both(T.Le(1n+qr, qa), T.Le(1n+qh, qa))

def Did(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved) -> Data:
  Sigma<&2, &2, Way6, +x => Sigma<&2, &2, S.Order, +q => Sigma<&2, &2, Nat, +qa => Sigma<&2, &2, Nat, +qr => Sigma<&2, &2, Nat, +qh =>
    M.Both({out == B.Moved{B.Lift{clock(x, now, full), En.item(o), S.trio(q, qa, qr, qh)}, F.work_at(b, moved(o, x, z), rest)} : B.Moved}, M.Both(Why(o, x, z, ua, ur, uh), Mem(x, ua, ur, uh, qa, qr, qh)))>>>>>

# ---- The memory ----

def mem_less(+q: S.Order, +va: Nat, +vr: Nat, +vh: Nat, +hr: T.Le(1n+vr, va), +hh: T.Le(1n+vh, va)) ->
    M.Both(T.Le(1n+B.below(S.trio(q, va, vr, vh), vr), B.below(S.trio(q, va, vr, vh), va)), T.Le(1n+B.below(S.trio(q, va, vr, vh), vh), B.below(S.trio(q, va, vr, vh), va))):
  (S.below_more(S.trio(q, va, vr, vh), 3n, Game.East{}, vr, va, hr, S.of_r(q, va, vr, vh)), S.below_more(S.trio(q, va, vr, vh), 5n, Game.North{}, vh, va, hh, S.of_h(q, va, vr, vh)))

def mem_or(+q: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, x: {Nat.is_lt(ur, ua) == True{} : Bool} | {Nat.is_le(ua, ur) == True{} : Bool}, y: {Nat.is_lt(uh, ua) == True{} : Bool} | {Nat.is_le(ua, uh) == True{} : Bool}) ->
    Mem(Keep{}, ua, ur, uh, B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ua), B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ur), B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+uh)):
  match x y:
    case Inr{a} _:
      Inl{Inl{a}}
    case Inl{a} Inr{c}:
      Inl{Inr{c}}
    case Inl{a} Inl{c}:
      Inr{mem_less(q, 1n+ua, 1n+ur, 1n+uh, A.succ_le_of_lt(ur, ua, a), A.succ_le_of_lt(uh, ua, c))}

# ---- The cases ----

def kept_as(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +qe: {qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), None{}, None{}) : +List<B.Partner>}, a: S.After(None{}, None{}, ua, ur, uh, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), None{}, None{})),
  +oe: {out == B.Moved{B.Lift{M.lower(now, full), En.item(o), qs}, F.work_at(b, z, rest)} : B.Moved}, +y: Why(o, Keep{}, z, ua, ur, uh)) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  (+q, +ae) = a
  +qf = {Equal.trans(+List<B.Partner>, qs, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), None{}, None{}), S.ranked(q, S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ua, 1n+ur, 1n+uh), qe, ae) : {qs == S.ranked(q, S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ua, 1n+ur, 1n+uh) : +List<B.Partner>}}
  (Keep{}, (q, (B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ua), (B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+ur), (B.below(S.trio(q, 1n+ua, 1n+ur, 1n+uh), 1n+uh),
    ((%qf : {out == B.Moved{B.Lift{M.lower(now, full), En.item(o), _}, F.work_at(b, z, rest)} : B.Moved}
      oe), (y, mem_or(q, ua, ur, uh, A.lt_or_ge(ur, ua), A.lt_or_ge(uh, ua)))))))))

def why_ar(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))))) -> Why(o, AR{}, z, ua, ur, uh):
  (A.succ_le_of_lt(have(o, F.A{}, z), 10n, Equal.trans(Bool, Nat.is_lt(have(o, F.A{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), Nat.is_lt(have(o, F.A{}, z), 10n), takes_a(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)), (one_or(have(o, F.R{}, z), Equal.trans(Bool, Li.some(have(o, F.R{}, z)), B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Li.some(have(o, F.R{}, z)), gives_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), gv)), high_r(o, g, t, l, b, k, z, rest, ua, ur, uh, ld)))

def keep_ar(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +ev: M.Yes(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))))) -> Empty:
  not_none(have(o, F.R{}, z), one_or(have(o, F.R{}, z), Equal.trans(Bool, Li.some(have(o, F.R{}, z)), B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Li.some(have(o, F.R{}, z)), gives_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), gv)), (%O.look_a(o, t, l, b, z, ua) : M.Yes(Nat.is_eq(Nat.mul(3n, have(o, F.R{}, z)), U.load_at(_)))
    (%load_r(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Nat.is_eq(_, U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))))
      ev)))

def goes_ar(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +now: U32, +full: U32, +qs: +List<B.Partner>, +r: {Fg.room(o, F.A{}, z) == True{} : Bool}) ->
    {U.gone(3n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 1n, Game.West{})) == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, F.work_at(b, moved(o, AR{}, z), rest)} : B.Moved}:
  match o:
    case En.Coal{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 2n, M.Coal{}, F.work_at(b, z, rest), 1n, Game.West{}), F.work_at(b, Fg.fed(En.Coal{}, F.A{}, z), rest), Fg.six_coal_a_hands(t, l, b, k, rest, z, r)) :
        {U.gone(3n, M.Coal{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved(En.Coal{}, AR{}, z), rest)} : B.Moved}
      {==}
    case En.Sand{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 2n, M.Sand{}, F.work_at(b, z, rest), 1n, Game.West{}), F.work_at(b, Fg.fed(En.Sand{}, F.A{}, z), rest), Fg.six_sand_a_hands(t, l, b, k, rest, z, r)) :
        {U.gone(3n, M.Sand{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved(En.Sand{}, AR{}, z), rest)} : B.Moved}
      {==}

def went_ar(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +qe: {qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{3n}, Some{1n}) : +List<B.Partner>},
  a: S.After(Some{3n}, Some{1n}, ua, ur, uh, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{3n}, Some{1n})), +oe: {out == U.gone(3n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 1n, Game.West{})) : B.Moved}, +r: {Fg.room(o, F.A{}, z) == True{} : Bool}, +y: Why(o, AR{}, z, ua, ur, uh)) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  (+q, +ae) = a
  +qf = {Equal.trans(+List<B.Partner>, qs, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{3n}, Some{1n}), S.ranked(q, S.trio(q, 0n, 0n, 1n+uh), 0n, 0n, 1n+uh), qe, ae) : {qs == S.ranked(q, S.trio(q, 0n, 0n, 1n+uh), 0n, 0n, 1n+uh) : +List<B.Partner>}}
  (AR{}, (q, (B.below(S.trio(q, 0n, 0n, 1n+uh), 0n), (B.below(S.trio(q, 0n, 0n, 1n+uh), 0n), (B.below(S.trio(q, 0n, 0n, 1n+uh), 1n+uh), ((%qf : {out == B.Moved{B.Lift{(now - full : U32), En.item(o), _}, F.work_at(b, moved(o, AR{}, z), rest)} : B.Moved}
    Equal.trans(B.Moved, out, U.gone(3n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 1n, Game.West{})), B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, F.work_at(b, moved(o, AR{}, z), rest)}, oe, goes_ar(o, t, l, b, k, z, rest, now, full, qs, r))), (y, Unit{})))))))

def case_ar(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +qs: +List<B.Partner>,
  how: ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(S.pa(ua), S.pr(ur), P.parts(t, l), 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{3n}, Some{1n}) : +List<B.Partner>} & (Pu.Moving(S.pa(ua), S.pr(ur), P.parts(t, l), F.cells(b, z), 2n, En.item(o)) & Pu.Went(S.pa(ua), S.pr(ur), P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  match how:
    case Inl{y}:
      (+qe, y1) = y
      (+ev, y2) = y1
      (tq, oe) = y2
      Empty.absurd(Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out), keep_ar(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, fd, ld, tk, gv, ev))
    case Inr{y}:
      (+qe, y1) = y
      (c, oe) = y1
      went_ar(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, qe, S.after_is(g, t, l, F.cells(b, z), En.item(o), Some{3n}, Some{1n}, ua, ur, uh), oe, Equal.trans(Bool, Nat.is_lt(have(o, F.A{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), Nat.is_lt(have(o, F.A{}, z), 10n), takes_a(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk), why_ar(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, ld, tk, gv))

def why_ah(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))))) -> Why(o, AH{}, z, ua, ur, uh):
  (A.succ_le_of_lt(have(o, F.A{}, z), 10n, Equal.trans(Bool, Nat.is_lt(have(o, F.A{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), Nat.is_lt(have(o, F.A{}, z), 10n), takes_a(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)), (one_or(have(o, F.H{}, z), Equal.trans(Bool, Li.some(have(o, F.H{}, z)), B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Li.some(have(o, F.H{}, z)), gives_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), gv)), high_h(o, g, t, l, b, k, z, rest, ua, ur, uh, ld)))

def keep_ah(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +ev: M.Yes(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))))) -> Empty:
  not_none(have(o, F.H{}, z), one_or(have(o, F.H{}, z), Equal.trans(Bool, Li.some(have(o, F.H{}, z)), B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Li.some(have(o, F.H{}, z)), gives_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), gv)), (%O.look_a(o, t, l, b, z, ua) : M.Yes(Nat.is_eq(Nat.mul(3n, have(o, F.H{}, z)), U.load_at(_)))
    (%load_h(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Nat.is_eq(_, U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))))
      ev)))

def goes_ah(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +now: U32, +full: U32, +qs: +List<B.Partner>, +r: {Fg.room(o, F.A{}, z) == True{} : Bool}) ->
    {U.gone(5n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 1n, Game.West{})) == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, F.work_at(b, moved(o, AH{}, z), rest)} : B.Moved}:
  match o:
    case En.Coal{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 2n, M.Coal{}, F.work_at(b, z, rest), 1n, Game.West{}), F.work_at(b, Fg.fed(En.Coal{}, F.A{}, z), rest), Fg.six_coal_a_hands(t, l, b, k, rest, z, r)) :
        {U.gone(5n, M.Coal{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved(En.Coal{}, AH{}, z), rest)} : B.Moved}
      {==}
    case En.Sand{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 2n, M.Sand{}, F.work_at(b, z, rest), 1n, Game.West{}), F.work_at(b, Fg.fed(En.Sand{}, F.A{}, z), rest), Fg.six_sand_a_hands(t, l, b, k, rest, z, r)) :
        {U.gone(5n, M.Sand{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved(En.Sand{}, AH{}, z), rest)} : B.Moved}
      {==}

def went_ah(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +qe: {qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{5n}, Some{1n}) : +List<B.Partner>},
  a: S.After(Some{5n}, Some{1n}, ua, ur, uh, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{5n}, Some{1n})), +oe: {out == U.gone(5n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 1n, Game.West{})) : B.Moved}, +r: {Fg.room(o, F.A{}, z) == True{} : Bool}, +y: Why(o, AH{}, z, ua, ur, uh)) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  (+q, +ae) = a
  +qf = {Equal.trans(+List<B.Partner>, qs, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{5n}, Some{1n}), S.ranked(q, S.trio(q, 0n, 1n+ur, 0n), 0n, 1n+ur, 0n), qe, ae) : {qs == S.ranked(q, S.trio(q, 0n, 1n+ur, 0n), 0n, 1n+ur, 0n) : +List<B.Partner>}}
  (AH{}, (q, (B.below(S.trio(q, 0n, 1n+ur, 0n), 0n), (B.below(S.trio(q, 0n, 1n+ur, 0n), 1n+ur), (B.below(S.trio(q, 0n, 1n+ur, 0n), 0n), ((%qf : {out == B.Moved{B.Lift{(now - full : U32), En.item(o), _}, F.work_at(b, moved(o, AH{}, z), rest)} : B.Moved}
    Equal.trans(B.Moved, out, U.gone(5n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 1n, Game.West{})), B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, F.work_at(b, moved(o, AH{}, z), rest)}, oe, goes_ah(o, t, l, b, k, z, rest, now, full, qs, r))), (y, Unit{})))))))

def case_ah(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +qs: +List<B.Partner>,
  how: ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(S.pa(ua), S.ph(uh), P.parts(t, l), 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{5n}, Some{1n}) : +List<B.Partner>} & (Pu.Moving(S.pa(ua), S.ph(uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o)) & Pu.Went(S.pa(ua), S.ph(uh), P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  match how:
    case Inl{y}:
      (+qe, y1) = y
      (+ev, y2) = y1
      (tq, oe) = y2
      Empty.absurd(Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out), keep_ah(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, fd, ld, tk, gv, ev))
    case Inr{y}:
      (+qe, y1) = y
      (c, oe) = y1
      went_ah(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, qe, S.after_is(g, t, l, F.cells(b, z), En.item(o), Some{5n}, Some{1n}, ua, ur, uh), oe, Equal.trans(Bool, Nat.is_lt(have(o, F.A{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), Nat.is_lt(have(o, F.A{}, z), 10n), takes_a(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk), why_ah(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, ld, tk, gv))

def moving_rr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +c: Pu.Moving(S.pr(ur), S.pr(ur), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) -> M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, have(o, F.R{}, z)), Nat.mul(3n, have(o, F.R{}, z)))) || Bool.not(Nat.is_lt(have(o, F.R{}, z), 10n))):
  %load_r(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, have(o, F.R{}, z)), _)) || Bool.not(Nat.is_lt(have(o, F.R{}, z), 10n)))
  %load_r(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(_, U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))))) || Bool.not(Nat.is_lt(have(o, F.R{}, z), 10n)))
  %takes_r(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))))) || Bool.not(_))
  c

def why_rr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +c: Pu.Moving(S.pr(ur), S.pr(ur), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) -> Empty:
  A.lt_not_le(have(o, F.R{}, z), have(o, F.R{}, z), A.lt_of_succ_le(have(o, F.R{}, z), have(o, F.R{}, z), more_of(have(o, F.R{}, z), have(o, F.R{}, z), A.le_refl(have(o, F.R{}, z)), Equal.trans(Bool, Nat.is_lt(have(o, F.R{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Nat.is_lt(have(o, F.R{}, z), 10n), takes_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk), moving_rr(o, g, t, l, b, k, z, rest, ua, ur, uh, c))), A.le_refl(have(o, F.R{}, z)))

def full_rr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +one: T.Le(1n, have(o, F.R{}, z)), x: Late_R(o, z, ua, ur)) -> T.Le(10n, have(o, F.A{}, z)):
  match x:
    case Inl{a}:
      a
    case Inr{+y}:
      Empty.absurd(T.Le(10n, have(o, F.A{}, z)), A.false_true((%M.fst({have(o, F.R{}, z) == 0n : Nat}, T.Le(ua, ur), y) : T.Le(1n, _)
        one)))

def keep_rr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +ev: M.Yes(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))))) -> Why(o, Keep{}, z, ua, ur, uh):
  +e = {A.le_antisym(have(o, F.R{}, z), have(o, F.H{}, z), low_r(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, Equal.trans(Bool, Nat.is_lt(have(o, F.R{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Nat.is_lt(have(o, F.R{}, z), 10n), takes_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)), high_r(o, g, t, l, b, k, z, rest, ua, ur, uh, ld)) : {have(o, F.R{}, z) == have(o, F.H{}, z) : Nat}}
  +q1 = {one_or(have(o, F.R{}, z), Equal.trans(Bool, Li.some(have(o, F.R{}, z)), B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Li.some(have(o, F.R{}, z)), gives_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), gv)) : T.Le(1n, have(o, F.R{}, z))}
  +r1 = {A.succ_le_of_lt(have(o, F.R{}, z), 10n, Equal.trans(Bool, Nat.is_lt(have(o, F.R{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Nat.is_lt(have(o, F.R{}, z), 10n), takes_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)) : T.Le(1n+have(o, F.R{}, z), 10n)}
  +p1 = {q1 : T.Le(1n, have(o, F.R{}, z))}
  (full_rr(o, g, t, l, b, k, z, rest, ua, ur, uh, p1, past_r(o, g, t, l, b, k, z, rest, ua, ur, uh, fd)), (e, (p1, r1)))

def case_rr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +qs: +List<B.Partner>,
  how: ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(S.pr(ur), S.pr(ur), P.parts(t, l), 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{3n}, Some{3n}) : +List<B.Partner>} & (Pu.Moving(S.pr(ur), S.pr(ur), P.parts(t, l), F.cells(b, z), 2n, En.item(o)) & Pu.Went(S.pr(ur), S.pr(ur), P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  match how:
    case Inl{y}:
      (+qe, y1) = y
      (+ev, y2) = y1
      (tq, oe) = y2
      kept_as(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, qe, S.after_is(g, t, l, F.cells(b, z), En.item(o), None{}, None{}, ua, ur, uh), oe, keep_rr(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, ld, tk, gv, ev))
    case Inr{y}:
      (+qe, y1) = y
      (c, oe) = y1
      Empty.absurd(Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out), why_rr(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, ld, tk, gv, c))

def moving_rh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +c: Pu.Moving(S.pr(ur), S.ph(uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) -> M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, have(o, F.H{}, z)), Nat.mul(3n, have(o, F.R{}, z)))) || Bool.not(Nat.is_lt(have(o, F.H{}, z), 10n))):
  %load_r(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, have(o, F.H{}, z)), _)) || Bool.not(Nat.is_lt(have(o, F.H{}, z), 10n)))
  %load_h(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(_, U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))))) || Bool.not(Nat.is_lt(have(o, F.H{}, z), 10n)))
  %takes_h(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))))) || Bool.not(_))
  c

def why_rh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +c: Pu.Moving(S.pr(ur), S.ph(uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) -> Why(o, RH{}, z, ua, ur, uh):
  (A.succ_le_of_lt(have(o, F.R{}, z), 10n, Equal.trans(Bool, Nat.is_lt(have(o, F.R{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Nat.is_lt(have(o, F.R{}, z), 10n), takes_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)), (more_of(have(o, F.R{}, z), have(o, F.H{}, z), low_r(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, Equal.trans(Bool, Nat.is_lt(have(o, F.R{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Nat.is_lt(have(o, F.R{}, z), 10n), takes_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)), Equal.trans(Bool, Nat.is_lt(have(o, F.R{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Nat.is_lt(have(o, F.R{}, z), 10n), takes_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk), moving_rh(o, g, t, l, b, k, z, rest, ua, ur, uh, c)), past_r(o, g, t, l, b, k, z, rest, ua, ur, uh, fd)))

def full_rh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +one: T.Le(1n, have(o, F.R{}, z)), x: Late_R(o, z, ua, ur)) -> T.Le(10n, have(o, F.A{}, z)):
  match x:
    case Inl{a}:
      a
    case Inr{+y}:
      Empty.absurd(T.Le(10n, have(o, F.A{}, z)), A.false_true((%M.fst({have(o, F.R{}, z) == 0n : Nat}, T.Le(ua, ur), y) : T.Le(1n, _)
        one)))

def keep_rh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +ev: M.Yes(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))))) -> Why(o, Keep{}, z, ua, ur, uh):
  +e = {same_three(have(o, F.R{}, z), have(o, F.H{}, z), (%load_h(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Nat.is_eq(Nat.mul(3n, have(o, F.R{}, z)), _))
    (%load_r(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Nat.is_eq(_, U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))))
      eq_flip(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), ev)))) : {have(o, F.R{}, z) == have(o, F.H{}, z) : Nat}}
  +q1 = {one_or(have(o, F.H{}, z), Equal.trans(Bool, Li.some(have(o, F.H{}, z)), B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Li.some(have(o, F.H{}, z)), gives_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), gv)) : T.Le(1n, have(o, F.H{}, z))}
  +r1 = {A.succ_le_of_lt(have(o, F.R{}, z), 10n, Equal.trans(Bool, Nat.is_lt(have(o, F.R{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Nat.is_lt(have(o, F.R{}, z), 10n), takes_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)) : T.Le(1n+have(o, F.R{}, z), 10n)}
  +p1 = {(%Equal.sym(Nat, have(o, F.R{}, z), have(o, F.H{}, z), e) : T.Le(1n, _)
    q1) : T.Le(1n, have(o, F.R{}, z))}
  (full_rh(o, g, t, l, b, k, z, rest, ua, ur, uh, p1, past_r(o, g, t, l, b, k, z, rest, ua, ur, uh, fd)), (e, (p1, r1)))

def goes_rh(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +now: U32, +full: U32, +qs: +List<B.Partner>, +r: {Fg.room(o, F.R{}, z) == True{} : Bool}) ->
    {U.gone(5n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 3n, Game.East{})) == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, F.work_at(b, moved(o, RH{}, z), rest)} : B.Moved}:
  match o:
    case En.Coal{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 2n, M.Coal{}, F.work_at(b, z, rest), 3n, Game.East{}), F.work_at(b, Fg.fed(En.Coal{}, F.R{}, z), rest), Fg.six_coal_r_hands(t, l, b, k, rest, z, r)) :
        {U.gone(5n, M.Coal{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved(En.Coal{}, RH{}, z), rest)} : B.Moved}
      {==}
    case En.Sand{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 2n, M.Sand{}, F.work_at(b, z, rest), 3n, Game.East{}), F.work_at(b, Fg.fed(En.Sand{}, F.R{}, z), rest), Fg.six_sand_r_hands(t, l, b, k, rest, z, r)) :
        {U.gone(5n, M.Sand{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved(En.Sand{}, RH{}, z), rest)} : B.Moved}
      {==}

def went_rh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +qe: {qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{5n}, Some{3n}) : +List<B.Partner>},
  a: S.After(Some{5n}, Some{3n}, ua, ur, uh, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{5n}, Some{3n})), +oe: {out == U.gone(5n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 3n, Game.East{})) : B.Moved}, +r: {Fg.room(o, F.R{}, z) == True{} : Bool}, +y: Why(o, RH{}, z, ua, ur, uh)) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  (+q, +ae) = a
  +qf = {Equal.trans(+List<B.Partner>, qs, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{5n}, Some{3n}), S.ranked(q, S.trio(q, 1n+ua, 0n, 0n), 1n+ua, 0n, 0n), qe, ae) : {qs == S.ranked(q, S.trio(q, 1n+ua, 0n, 0n), 1n+ua, 0n, 0n) : +List<B.Partner>}}
  (RH{}, (q, (B.below(S.trio(q, 1n+ua, 0n, 0n), 1n+ua), (B.below(S.trio(q, 1n+ua, 0n, 0n), 0n), (B.below(S.trio(q, 1n+ua, 0n, 0n), 0n), ((%qf : {out == B.Moved{B.Lift{(now - full : U32), En.item(o), _}, F.work_at(b, moved(o, RH{}, z), rest)} : B.Moved}
    Equal.trans(B.Moved, out, U.gone(5n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 3n, Game.East{})), B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, F.work_at(b, moved(o, RH{}, z), rest)}, oe, goes_rh(o, t, l, b, k, z, rest, now, full, qs, r))), (y, mem_less(q, 1n+ua, 0n, 0n, A.zero_le(ua), A.zero_le(ua)))))))))

def case_rh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +qs: +List<B.Partner>,
  how: ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(S.pr(ur), S.ph(uh), P.parts(t, l), 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{5n}, Some{3n}) : +List<B.Partner>} & (Pu.Moving(S.pr(ur), S.ph(uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o)) & Pu.Went(S.pr(ur), S.ph(uh), P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  match how:
    case Inl{y}:
      (+qe, y1) = y
      (+ev, y2) = y1
      (tq, oe) = y2
      kept_as(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, qe, S.after_is(g, t, l, F.cells(b, z), En.item(o), None{}, None{}, ua, ur, uh), oe, keep_rh(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, ld, tk, gv, ev))
    case Inr{y}:
      (+qe, y1) = y
      (c, oe) = y1
      went_rh(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, qe, S.after_is(g, t, l, F.cells(b, z), En.item(o), Some{5n}, Some{3n}, ua, ur, uh), oe, Equal.trans(Bool, Nat.is_lt(have(o, F.R{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Nat.is_lt(have(o, F.R{}, z), 10n), takes_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk), why_rh(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, ld, tk, gv, c))

def moving_hr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +c: Pu.Moving(S.ph(uh), S.pr(ur), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) -> M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, have(o, F.R{}, z)), Nat.mul(3n, have(o, F.H{}, z)))) || Bool.not(Nat.is_lt(have(o, F.R{}, z), 10n))):
  %load_h(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, have(o, F.R{}, z)), _)) || Bool.not(Nat.is_lt(have(o, F.R{}, z), 10n)))
  %load_r(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(_, U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))))) || Bool.not(Nat.is_lt(have(o, F.R{}, z), 10n)))
  %takes_r(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))))) || Bool.not(_))
  c

def why_hr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +c: Pu.Moving(S.ph(uh), S.pr(ur), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) -> Why(o, HR{}, z, ua, ur, uh):
  (A.succ_le_of_lt(have(o, F.H{}, z), 10n, Equal.trans(Bool, Nat.is_lt(have(o, F.H{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Nat.is_lt(have(o, F.H{}, z), 10n), takes_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)), (more_of(have(o, F.H{}, z), have(o, F.R{}, z), low_h(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, Equal.trans(Bool, Nat.is_lt(have(o, F.H{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Nat.is_lt(have(o, F.H{}, z), 10n), takes_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)), Equal.trans(Bool, Nat.is_lt(have(o, F.H{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Nat.is_lt(have(o, F.H{}, z), 10n), takes_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk), moving_hr(o, g, t, l, b, k, z, rest, ua, ur, uh, c)), past_h(o, g, t, l, b, k, z, rest, ua, ur, uh, fd)))

def full_hr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +one: T.Le(1n, have(o, F.H{}, z)), x: Late_H(o, z, ua, uh)) -> T.Le(10n, have(o, F.A{}, z)):
  match x:
    case Inl{a}:
      a
    case Inr{+y}:
      Empty.absurd(T.Le(10n, have(o, F.A{}, z)), A.false_true((%M.fst({have(o, F.H{}, z) == 0n : Nat}, T.Le(ua, uh), y) : T.Le(1n, _)
        one)))

def keep_hr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +ev: M.Yes(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))))) -> Why(o, Keep{}, z, ua, ur, uh):
  +e = {same_three(have(o, F.H{}, z), have(o, F.R{}, z), (%load_r(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Nat.is_eq(Nat.mul(3n, have(o, F.H{}, z)), _))
    (%load_h(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Nat.is_eq(_, U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))))
      eq_flip(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), ev)))) : {have(o, F.H{}, z) == have(o, F.R{}, z) : Nat}}
  +q1 = {one_or(have(o, F.R{}, z), Equal.trans(Bool, Li.some(have(o, F.R{}, z)), B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), True{}, Equal.sym(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), Li.some(have(o, F.R{}, z)), gives_r(o, g, t, l, b, k, z, rest, ua, ur, uh)), gv)) : T.Le(1n, have(o, F.R{}, z))}
  +r1 = {A.succ_le_of_lt(have(o, F.H{}, z), 10n, Equal.trans(Bool, Nat.is_lt(have(o, F.H{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Nat.is_lt(have(o, F.H{}, z), 10n), takes_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)) : T.Le(1n+have(o, F.H{}, z), 10n)}
  +p1 = {(%Equal.sym(Nat, have(o, F.H{}, z), have(o, F.R{}, z), e) : T.Le(1n, _)
    q1) : T.Le(1n, have(o, F.H{}, z))}
  (full_hr(o, g, t, l, b, k, z, rest, ua, ur, uh, p1, past_h(o, g, t, l, b, k, z, rest, ua, ur, uh, fd)), (Equal.sym(Nat, have(o, F.H{}, z), have(o, F.R{}, z), e), ((%e : T.Le(1n, _)
    p1), (%e : T.Le(1n+_, 10n)
      r1))))

def goes_hr(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +now: U32, +full: U32, +qs: +List<B.Partner>, +r: {Fg.room(o, F.H{}, z) == True{} : Bool}) ->
    {U.gone(3n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 5n, Game.North{})) == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, F.work_at(b, moved(o, HR{}, z), rest)} : B.Moved}:
  match o:
    case En.Coal{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 2n, M.Coal{}, F.work_at(b, z, rest), 5n, Game.North{}), F.work_at(b, Fg.fed(En.Coal{}, F.H{}, z), rest), Fg.six_coal_h_hands(t, l, b, k, rest, z, r)) :
        {U.gone(3n, M.Coal{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved(En.Coal{}, HR{}, z), rest)} : B.Moved}
      {==}
    case En.Sand{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 2n, M.Sand{}, F.work_at(b, z, rest), 5n, Game.North{}), F.work_at(b, Fg.fed(En.Sand{}, F.H{}, z), rest), Fg.six_sand_h_hands(t, l, b, k, rest, z, r)) :
        {U.gone(3n, M.Sand{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved(En.Sand{}, HR{}, z), rest)} : B.Moved}
      {==}

def went_hr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +qe: {qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{3n}, Some{5n}) : +List<B.Partner>},
  a: S.After(Some{3n}, Some{5n}, ua, ur, uh, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{3n}, Some{5n})), +oe: {out == U.gone(3n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 5n, Game.North{})) : B.Moved}, +r: {Fg.room(o, F.H{}, z) == True{} : Bool}, +y: Why(o, HR{}, z, ua, ur, uh)) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  (+q, +ae) = a
  +qf = {Equal.trans(+List<B.Partner>, qs, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{3n}, Some{5n}), S.ranked(q, S.trio(q, 1n+ua, 0n, 0n), 1n+ua, 0n, 0n), qe, ae) : {qs == S.ranked(q, S.trio(q, 1n+ua, 0n, 0n), 1n+ua, 0n, 0n) : +List<B.Partner>}}
  (HR{}, (q, (B.below(S.trio(q, 1n+ua, 0n, 0n), 1n+ua), (B.below(S.trio(q, 1n+ua, 0n, 0n), 0n), (B.below(S.trio(q, 1n+ua, 0n, 0n), 0n), ((%qf : {out == B.Moved{B.Lift{(now - full : U32), En.item(o), _}, F.work_at(b, moved(o, HR{}, z), rest)} : B.Moved}
    Equal.trans(B.Moved, out, U.gone(3n, En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), 5n, Game.North{})), B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, F.work_at(b, moved(o, HR{}, z), rest)}, oe, goes_hr(o, t, l, b, k, z, rest, now, full, qs, r))), (y, mem_less(q, 1n+ua, 0n, 0n, A.zero_le(ua), A.zero_le(ua)))))))))

def case_hr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)))), +qs: +List<B.Partner>,
  how: ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(S.ph(uh), S.pr(ur), P.parts(t, l), 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{3n}, Some{5n}) : +List<B.Partner>} & (Pu.Moving(S.ph(uh), S.pr(ur), P.parts(t, l), F.cells(b, z), 2n, En.item(o)) & Pu.Went(S.ph(uh), S.pr(ur), P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  match how:
    case Inl{y}:
      (+qe, y1) = y
      (+ev, y2) = y1
      (tq, oe) = y2
      kept_as(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, qe, S.after_is(g, t, l, F.cells(b, z), En.item(o), None{}, None{}, ua, ur, uh), oe, keep_hr(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, ld, tk, gv, ev))
    case Inr{y}:
      (+qe, y1) = y
      (c, oe) = y1
      went_hr(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, qe, S.after_is(g, t, l, F.cells(b, z), En.item(o), Some{3n}, Some{5n}, ua, ur, uh), oe, Equal.trans(Bool, Nat.is_lt(have(o, F.H{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Nat.is_lt(have(o, F.H{}, z), 10n), takes_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk), why_hr(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, ld, tk, gv, c))

def moving_hh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +c: Pu.Moving(S.ph(uh), S.ph(uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) -> M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, have(o, F.H{}, z)), Nat.mul(3n, have(o, F.H{}, z)))) || Bool.not(Nat.is_lt(have(o, F.H{}, z), 10n))):
  %load_h(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, have(o, F.H{}, z)), _)) || Bool.not(Nat.is_lt(have(o, F.H{}, z), 10n)))
  %load_h(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(_, U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))))) || Bool.not(Nat.is_lt(have(o, F.H{}, z), 10n)))
  %takes_h(o, g, t, l, b, k, z, rest, ua, ur, uh) : M.Yes(Bool.not(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))))) || Bool.not(_))
  c

def why_hh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +c: Pu.Moving(S.ph(uh), S.ph(uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) -> Empty:
  A.lt_not_le(have(o, F.H{}, z), have(o, F.H{}, z), A.lt_of_succ_le(have(o, F.H{}, z), have(o, F.H{}, z), more_of(have(o, F.H{}, z), have(o, F.H{}, z), A.le_refl(have(o, F.H{}, z)), Equal.trans(Bool, Nat.is_lt(have(o, F.H{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Nat.is_lt(have(o, F.H{}, z), 10n), takes_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk), moving_hh(o, g, t, l, b, k, z, rest, ua, ur, uh, c))), A.le_refl(have(o, F.H{}, z)))

def full_hh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +one: T.Le(1n, have(o, F.H{}, z)), x: Late_H(o, z, ua, uh)) -> T.Le(10n, have(o, F.A{}, z)):
  match x:
    case Inl{a}:
      a
    case Inr{+y}:
      Empty.absurd(T.Le(10n, have(o, F.A{}, z)), A.false_true((%M.fst({have(o, F.H{}, z) == 0n : Nat}, T.Le(ua, uh), y) : T.Le(1n, _)
        one)))

def keep_hh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +ev: M.Yes(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))))) -> Why(o, Keep{}, z, ua, ur, uh):
  +e = {A.le_antisym(have(o, F.H{}, z), have(o, F.R{}, z), low_h(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, Equal.trans(Bool, Nat.is_lt(have(o, F.H{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Nat.is_lt(have(o, F.H{}, z), 10n), takes_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)), high_h(o, g, t, l, b, k, z, rest, ua, ur, uh, ld)) : {have(o, F.H{}, z) == have(o, F.R{}, z) : Nat}}
  +q1 = {one_or(have(o, F.H{}, z), Equal.trans(Bool, Li.some(have(o, F.H{}, z)), B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Li.some(have(o, F.H{}, z)), gives_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), gv)) : T.Le(1n, have(o, F.H{}, z))}
  +r1 = {A.succ_le_of_lt(have(o, F.H{}, z), 10n, Equal.trans(Bool, Nat.is_lt(have(o, F.H{}, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))), Nat.is_lt(have(o, F.H{}, z), 10n), takes_h(o, g, t, l, b, k, z, rest, ua, ur, uh)), tk)) : T.Le(1n+have(o, F.H{}, z), 10n)}
  +p1 = {q1 : T.Le(1n, have(o, F.H{}, z))}
  (full_hh(o, g, t, l, b, k, z, rest, ua, ur, uh, p1, past_h(o, g, t, l, b, k, z, rest, ua, ur, uh, fd)), (Equal.sym(Nat, have(o, F.H{}, z), have(o, F.R{}, z), e), ((%e : T.Le(1n, _)
    p1), (%e : T.Le(1n+_, 10n)
      r1))))

def case_hh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +fd: {B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), +qs: +List<B.Partner>,
  how: ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(S.ph(uh), S.ph(uh), P.parts(t, l), 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{5n}, Some{5n}) : +List<B.Partner>} & (Pu.Moving(S.ph(uh), S.ph(uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o)) & Pu.Went(S.ph(uh), S.ph(uh), P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  match how:
    case Inl{y}:
      (+qe, y1) = y
      (+ev, y2) = y1
      (tq, oe) = y2
      kept_as(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, qe, S.after_is(g, t, l, F.cells(b, z), En.item(o), None{}, None{}, ua, ur, uh), oe, keep_hh(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, ld, tk, gv, ev))
    case Inr{y}:
      (+qe, y1) = y
      (c, oe) = y1
      Empty.absurd(Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out), why_hh(o, g, t, l, b, k, z, rest, ua, ur, uh, fd, ld, tk, gv, c))

# ---- Who it is ----

def Who3(+ua: Nat, +ur: Nat, +uh: Nat, +p: B.Partner) -> Data:
  St.OneOf({p == S.pa(ua) : B.Partner}, St.OneOf({p == S.pr(ur) : B.Partner}, {p == S.ph(uh) : B.Partner}))

def who3(g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +p: B.Partner, m: U.Of(p, S.trio(g, ua, ur, uh))) -> Who3(ua, ur, uh, p):
  match g m:
    case S.ARH{} Inl{e}:
      Inl{Equal.sym(B.Partner, S.pa(ua), p, e)}
    case S.ARH{} Inr{Inl{e}}:
      Inr{Inl{Equal.sym(B.Partner, S.pr(ur), p, e)}}
    case S.ARH{} Inr{Inr{Inl{e}}}:
      Inr{Inr{Equal.sym(B.Partner, S.ph(uh), p, e)}}
    case S.ARH{} Inr{Inr{Inr{e}}}:
      Empty.absurd(Who3(ua, ur, uh, p), e)
    case S.AHR{} Inl{e}:
      Inl{Equal.sym(B.Partner, S.pa(ua), p, e)}
    case S.AHR{} Inr{Inl{e}}:
      Inr{Inr{Equal.sym(B.Partner, S.ph(uh), p, e)}}
    case S.AHR{} Inr{Inr{Inl{e}}}:
      Inr{Inl{Equal.sym(B.Partner, S.pr(ur), p, e)}}
    case S.AHR{} Inr{Inr{Inr{e}}}:
      Empty.absurd(Who3(ua, ur, uh, p), e)
    case S.RAH{} Inl{e}:
      Inr{Inl{Equal.sym(B.Partner, S.pr(ur), p, e)}}
    case S.RAH{} Inr{Inl{e}}:
      Inl{Equal.sym(B.Partner, S.pa(ua), p, e)}
    case S.RAH{} Inr{Inr{Inl{e}}}:
      Inr{Inr{Equal.sym(B.Partner, S.ph(uh), p, e)}}
    case S.RAH{} Inr{Inr{Inr{e}}}:
      Empty.absurd(Who3(ua, ur, uh, p), e)
    case S.RHA{} Inl{e}:
      Inr{Inl{Equal.sym(B.Partner, S.pr(ur), p, e)}}
    case S.RHA{} Inr{Inl{e}}:
      Inr{Inr{Equal.sym(B.Partner, S.ph(uh), p, e)}}
    case S.RHA{} Inr{Inr{Inl{e}}}:
      Inl{Equal.sym(B.Partner, S.pa(ua), p, e)}
    case S.RHA{} Inr{Inr{Inr{e}}}:
      Empty.absurd(Who3(ua, ur, uh, p), e)
    case S.HAR{} Inl{e}:
      Inr{Inr{Equal.sym(B.Partner, S.ph(uh), p, e)}}
    case S.HAR{} Inr{Inl{e}}:
      Inl{Equal.sym(B.Partner, S.pa(ua), p, e)}
    case S.HAR{} Inr{Inr{Inl{e}}}:
      Inr{Inl{Equal.sym(B.Partner, S.pr(ur), p, e)}}
    case S.HAR{} Inr{Inr{Inr{e}}}:
      Empty.absurd(Who3(ua, ur, uh, p), e)
    case S.HRA{} Inl{e}:
      Inr{Inr{Equal.sym(B.Partner, S.ph(uh), p, e)}}
    case S.HRA{} Inr{Inl{e}}:
      Inr{Inl{Equal.sym(B.Partner, S.pr(ur), p, e)}}
    case S.HRA{} Inr{Inr{Inl{e}}}:
      Inl{Equal.sym(B.Partner, S.pa(ua), p, e)}
    case S.HRA{} Inr{Inr{Inr{e}}}:
      Empty.absurd(Who3(ua, ur, uh, p), e)

def Step(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, +q: B.Partner) -> Type:
  (Pu.Found(p, q, S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o)) & (M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), p))) & M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), q))))) &
    (({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(p, q, P.parts(t, l), 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o), Some{U.partner_to(q)}, Some{U.partner_to(p)}) : +List<B.Partner>} & (Pu.Moving(p, q, P.parts(t, l), F.cells(b, z), 2n, En.item(o)) & Pu.Went(p, q, P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), now, full, qs, out))))

def open_ar(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, x: Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), S.pr(ur))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  (x1, how) = x
  (+fo, x2) = x1
  (tk, gv) = x2
  case_ar(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, M.fst({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, fo), M.snd({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, fo), tk, gv, qs, how)

def open_ah(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, x: Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), S.ph(uh))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  (x1, how) = x
  (+fo, x2) = x1
  (tk, gv) = x2
  case_ah(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, M.fst({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, fo), M.snd({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, fo), tk, gv, qs, how)

def open_rr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, x: Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pr(ur), S.pr(ur))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  (x1, how) = x
  (+fo, x2) = x1
  (tk, gv) = x2
  case_rr(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, M.fst({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, fo), M.snd({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, fo), tk, gv, qs, how)

def open_rh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, x: Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pr(ur), S.ph(uh))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  (x1, how) = x
  (+fo, x2) = x1
  (tk, gv) = x2
  case_rh(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, M.fst({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, fo), M.snd({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, fo), tk, gv, qs, how)

def open_hr(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, x: Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.ph(uh), S.pr(ur))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  (x1, how) = x
  (+fo, x2) = x1
  (tk, gv) = x2
  case_hr(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, M.fst({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, fo), M.snd({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))} : Maybe<&2, B.Stat>}, fo), tk, gv, qs, how)

def open_hh(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, x: Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.ph(uh), S.ph(uh))) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  (x1, how) = x
  (+fo, x2) = x1
  (tk, gv) = x2
  case_hh(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, M.fst({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, fo), M.snd({B.first_taker(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh))} : Maybe<&2, B.Stat>}, fo), tk, gv, qs, how)

def no_giver(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, x: Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, p, S.pa(ua))) -> Empty:
  (x1, how) = x
  (fo, x2) = x1
  (tk, gv) = x2
  A.false_true((%O.look_a(o, t, l, b, z, ua) : M.Yes(B.gives_of(_))
    gv))

def giver_a(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +q: B.Partner, w: Who3(ua, ur, uh, q), x: Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), q)) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  match w:
    case Inl{+e}:
      Empty.absurd(Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out), no_giver(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), _)
        x)))
    case Inr{Inl{+e}}:
      open_ar(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), _)
        x))
    case Inr{Inr{+e}}:
      open_ah(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), _)
        x))

def giver_r(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +q: B.Partner, w: Who3(ua, ur, uh, q), x: Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pr(ur), q)) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  match w:
    case Inl{+e}:
      Empty.absurd(Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out), no_giver(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pr(ur), (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pr(ur), _)
        x)))
    case Inr{Inl{+e}}:
      open_rr(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pr(ur), _)
        x))
    case Inr{Inr{+e}}:
      open_rh(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pr(ur), _)
        x))

def giver_h(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +q: B.Partner, w: Who3(ua, ur, uh, q), x: Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.ph(uh), q)) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  match w:
    case Inl{+e}:
      Empty.absurd(Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out), no_giver(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.ph(uh), (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.ph(uh), _)
        x)))
    case Inr{Inl{+e}}:
      open_hr(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.ph(uh), _)
        x))
    case Inr{Inr{+e}}:
      open_hh(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.ph(uh), _)
        x))

def taker(+o: En.Ore, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, +q: B.Partner, v: Who3(ua, ur, uh, p), w: Who3(ua, ur, uh, q), x: Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, p, q)) -> Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out):
  match v:
    case Inl{+e}:
      giver_a(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, q, w, (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, _, q)
        x))
    case Inr{Inl{+e}}:
      giver_r(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, q, w, (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, _, q)
        x))
    case Inr{Inr{+e}}:
      giver_h(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, q, w, (%e : Step(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, _, q)
        x))

law six_ore:
  for +o: En.Ore
  for +g: S.Order
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  for +ua: Nat
  for +ur: Nat
  for +uh: Nat
  for +now: U32
  for +full: U32
  for +out: B.Moved
  for x: Pu.Pulled(S.trio(g, ua, ur, uh), P.parts(t, l), k, 2n, En.item(o), F.work_at(b, z, rest), now, full, out)
  Did(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out)

def six_ore(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, x):
  (+p, x1) = x
  (+q, x2) = x1
  (+qs, x3) = x2
  (of, x4) = x3
  (op, oq) = of
  (ta, x5) = x4
  (fo, how) = x5
  taker(o, g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, p, q, who3(g, ua, ur, uh, p, op), who3(g, ua, ur, uh, q, oq), ((fo, ta), how))
