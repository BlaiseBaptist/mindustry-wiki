import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvManyCook.bend as Co
import ./PulvManyRoll.bend as Ro
import ./PulvTriFront.bend as Fr
import ./PyraLine.bend as Li
import ./Timing.bend as T

# The conveyor that takes the sand of the third pulverizer from the side and brings it to
# a sink. It is empty again long before the next craft ends. Written by
# explore/pulver/proof/pre.py from triDock.src.
#
# n: visits until its sand leaves, at most, 15 from the middle. w: ticks in which the craft of the
# pulverizer surely doesn't end. f, h: 1 if the pulverizer, the conveyor has its turn yet.

def Dock(b: Li.Pos, +sp: U32, +low: U32, +nap: Nat, +n: Nat, +w: Nat, +f: Nat, +h: Nat) -> Data:
  match b:
    case Li.P0{}:
      {low == M.one() : U32}
    case Li.P1{p}:
      M.Both({nap == 0n : Nat}, M.Both(M.Yes(Fr.reach(n, p, sp)), T.Le(Nat.add(Nat.add(n, 24n), f), Nat.add(w, h))))
    case o:
      M.Yes(False{})

def Docked(+parts: +List<G.Part>, +tk: B.Tick, +ln: B.Lane, +wo: G.Work, +v: G.Work, +sp: U32, +i: Nat, +b: Li.Pos, +w: Nat, +f: Nat, +r: G.Moved) -> Type:
  &b2:Li.Pos -> &low2:U32 -> &nap2:Nat -> &gone:Bool -> &n2:Nat -> {r == G.Moved{Ro.belt(i, b2, low2, nap2), Co.after(gone, wo, v)} : G.Moved} &
    M.Both({Nat.add(Li.count(b2), M.ones(gone)) == Li.count(b) : Nat}, Dock(b2, sp, low2, nap2, n2, w, f, 0n))

def rolls(end: Bool, n: Nat, +parts: +List<G.Part>, +tk: B.Tick, +ln: B.Lane, +wo: G.Work, +v: G.Work, +sp: U32, +i: Nat, +p: U32, +nap: Nat, +w: Nat, +f: Nat, +at: {U32.is_le(M.one(), M.lead(p, sp, M.one())) == end : Bool}, +ask: {Li.offer(i, parts, tk, ln, wo) == Some{v} : Maybe<&2, G.Work>}, +re: M.Yes(Fr.reach(n, p, sp)), +le: T.Le(Nat.add(Nat.add(n, 24n), f), Nat.add(w, 1n))) ->
    Docked(parts, tk, ln, wo, v, sp, i, Li.P1{p}, w, f, G.roll(Li.load(i, Li.P1{p}), nap, sp, M.one(), parts, tk, ln, wo)):
  match end n:
    case True{} n:
      %Equal.sym(G.Moved, G.roll(Li.load(i, Li.P1{p}), nap, sp, M.one(), parts, tk, ln, wo), G.Moved{Li.cell_of(i, Li.pass(Li.P1{p}, sp)), v}, Li.roll_pass(Li.P1{p}, i, nap, sp, parts, tk, ln, wo, v, {==}, {==}, at, ask)) : Docked(parts, tk, ln, wo, v, sp, i, Li.P1{p}, w, f, _)
      (Li.P0{}, (M.one(), (0n, (True{}, (0n, ({==}, ({==}, {==})))))))
    case False{} 0n:
      Empty.absurd(Docked(parts, tk, ln, wo, v, sp, i, Li.P1{p}, w, f, G.roll(Li.load(i, Li.P1{p}), nap, sp, M.one(), parts, tk, ln, wo)), M.clash(re))
    case False{} 1n++m:
      %Equal.sym(G.Moved, G.roll(Li.load(i, Li.P1{p}), nap, sp, M.one(), parts, tk, ln, wo), G.Moved{Li.cell_of(i, Li.stay(Li.P1{p}, sp)), wo}, Li.roll_stay(Li.P1{p}, i, nap, sp, parts, tk, ln, wo, {==}, Ro.not_or(U32.is_le(M.one(), M.lead(p, sp, M.one())), Bool.not(Li.is_given(Li.offer(i, parts, tk, ln, wo))), at))) : Docked(parts, tk, ln, wo, v, sp, i, Li.P1{p}, w, f, _)
      (Li.P1{M.lead(p, sp, M.one())}, (M.lead(p, sp, M.one()), (0n, (False{}, (m, ({==}, ({==}, ({==}, ((%at : M.Yes(_ || Fr.reach(m, M.lead(p, sp, M.one()), sp)); re), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{24n}}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{24n}}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}], [m, f, w], (le, Unit{}), {==}))))))))))

law dock_turn:
  for b: Li.Pos
  for +parts: +List<G.Part>
  for +tk: B.Tick
  for +ln: B.Lane
  for +wo: G.Work
  for +v: G.Work
  for +sp: U32
  for +i: Nat
  for +low: U32
  for +nap: Nat
  for +n: Nat
  for +w: Nat
  for +f: Nat
  for +ask: {Li.offer(i, parts, tk, ln, wo) == Some{v} : Maybe<&2, G.Work>}
  for +dock: Dock(b, sp, low, nap, n, w, f, 1n)
  Docked(parts, tk, ln, wo, v, sp, i, b, w, f, G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, wo))

def dock_turn(b, parts, tk, ln, wo, v, sp, i, low, nap, n, w, f, ask, dock):
  match b:
    case Li.P0{}:
      (Li.P0{}, (M.one(), (M.doze(Nat.is_lt(nap, 60n), nap), (False{}, (0n, ({==}, ({==}, {==})))))))
    case Li.P1{+p}:
      (z, (+re, +le)) = dock
      rolls(U32.is_le(M.one(), M.lead(p, sp, M.one())), n, parts, tk, ln, wo, v, sp, i, p, nap, w, f, {==}, ask, re, le)
    case Li.P2{p, q}:
      Empty.absurd(Docked(parts, tk, ln, wo, v, sp, i, Li.P2{p, q}, w, f, G.roll(Li.load(i, Li.P2{p, q}), nap, sp, M.one(), parts, tk, ln, wo)), M.clash(dock))
    case Li.P3{p, q, r}:
      Empty.absurd(Docked(parts, tk, ln, wo, v, sp, i, Li.P3{p, q, r}, w, f, G.roll(Li.load(i, Li.P3{p, q, r}), nap, sp, M.one(), parts, tk, ln, wo)), M.clash(dock))

# ---- The pulverizer ----

def free_at(n: Nat, +f: Nat, +h: Nat, +h1: T.Le(h, 1n), +le: T.Le(Nat.add(Nat.add(n, 24n), f), Nat.add(0n, h))) -> Empty:
  M.clash(A.le_trans(24n, h, 1n, T.lin(T.Claim{T.K{24n}, T.V{0n}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.K{24n}}, T.V{2n}}, T.Plus{T.K{0n}, T.V{0n}}}], [h, n, f], (le, Unit{}), {==}), h1))

# When a craft can end the conveyor is empty.
def is_free(b: Li.Pos, +sp: U32, +low: U32, +nap: Nat, +n: Nat, +w: Nat, +f: Nat, +h: Nat, +h1: T.Le(h, 1n), +z: {w == 0n : Nat}, +dock: Dock(b, sp, low, nap, n, w, f, h)) -> M.Both({b == Li.P0{} : Li.Pos}, {low == M.one() : U32}):
  match b:
    case Li.P0{}:
      ({==}, dock)
    case Li.P1{p}:
      (n0, (re, +le)) = dock
      Empty.absurd(M.Both({Li.P1{p} == Li.P0{} : Li.Pos}, {low == M.one() : U32}), free_at(n, f, h, h1, (%z : T.Le(Nat.add(Nat.add(n, 24n), f), Nat.add(_, h)); le)))
    case Li.P2{p, q}:
      Empty.absurd(M.Both({Li.P2{p, q} == Li.P0{} : Li.Pos}, {low == M.one() : U32}), M.clash(dock))
    case Li.P3{p, q, r}:
      Empty.absurd(M.Both({Li.P3{p, q, r} == Li.P0{} : Li.Pos}, {low == M.one() : U32}), M.clash(dock))

def sooner(a: Bool, +b: Bool, +h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

# One visit takes it from p to x.
def step(+i: Nat, +p: U32, +x: U32, +sp: U32, +e: {M.lead(p, sp, M.one()) == x : U32}, +h: M.Yes(Fr.reach(i, x, sp))) -> M.Yes(Fr.reach(1n+i, p, sp)):
  %Equal.sym(U32, M.lead(p, sp, M.one()), x, e) : M.Yes(U32.is_le(M.one(), _) || Fr.reach(i, _, sp))
  sooner(U32.is_le(M.one(), x), Fr.reach(i, x, sp), h)

def from14() -> M.Yes(Fr.reach(1n, 531502400, 18790482)):
  {==}

def from13() -> M.Yes(Fr.reach(2n, 512711904, 18790482)):
  step(1n, 512711904, 531502400, 18790482, {==}, from14())

def from12() -> M.Yes(Fr.reach(3n, 493921408, 18790482)):
  step(2n, 493921408, 512711904, 18790482, {==}, from13())

def from11() -> M.Yes(Fr.reach(4n, 475130912, 18790482)):
  step(3n, 475130912, 493921408, 18790482, {==}, from12())

def from10() -> M.Yes(Fr.reach(5n, 456340416, 18790482)):
  step(4n, 456340416, 475130912, 18790482, {==}, from11())

def from9() -> M.Yes(Fr.reach(6n, 437549920, 18790482)):
  step(5n, 437549920, 456340416, 18790482, {==}, from10())

def from8() -> M.Yes(Fr.reach(7n, 418759424, 18790482)):
  step(6n, 418759424, 437549920, 18790482, {==}, from9())

def from7() -> M.Yes(Fr.reach(8n, 399968928, 18790482)):
  step(7n, 399968928, 418759424, 18790482, {==}, from8())

def from6() -> M.Yes(Fr.reach(9n, 381178432, 18790482)):
  step(8n, 381178432, 399968928, 18790482, {==}, from7())

def from5() -> M.Yes(Fr.reach(10n, 362387936, 18790482)):
  step(9n, 362387936, 381178432, 18790482, {==}, from6())

def from4() -> M.Yes(Fr.reach(11n, 343597440, 18790482)):
  step(10n, 343597440, 362387936, 18790482, {==}, from5())

def from3() -> M.Yes(Fr.reach(12n, 324806944, 18790482)):
  step(11n, 324806944, 343597440, 18790482, {==}, from4())

def from2() -> M.Yes(Fr.reach(13n, 306016448, 18790482)):
  step(12n, 306016448, 324806944, 18790482, {==}, from3())

def from1() -> M.Yes(Fr.reach(14n, 287225952, 18790482)):
  step(13n, 287225952, 306016448, 18790482, {==}, from2())

def from0() -> M.Yes(Fr.reach(15n, 268435456, 18790482)):
  step(14n, 268435456, 287225952, 18790482, {==}, from1())

# A sand gets on in the middle, and the next craft has just begun.
def from_middle(+p: U32, +e: {268435456 == p : U32}) -> M.Yes(Fr.reach(15n, p, 18790482)):
  %e : M.Yes(Fr.reach(15n, _, 18790482))
  from0()

def dock_in(+p: U32, +sp: U32, +h: Nat, +re: M.Yes(Fr.reach(15n, p, sp))) -> Dock(Li.P1{p}, sp, M.one(), 0n, 15n, 39n, 0n, h):
  ({==}, (re, T.lin(T.Claim{T.Plus{T.Plus{T.K{15n}, T.K{24n}}, T.K{0n}}, T.Plus{T.K{39n}, T.V{0n}}}, [], [h], Unit{}, {==})))

# The pulverizer had its turn and no sand came.
def dock_on(b: Li.Pos, +sp: U32, +low: U32, +nap: Nat, +n: Nat, +w: Nat, +h: Nat, +w2: Nat, +le: T.Le(w, Nat.add(w2, 1n)), +dock: Dock(b, sp, low, nap, n, w, 1n, h)) -> Dock(b, sp, low, nap, n, w2, 0n, h):
  match b:
    case Li.P0{}:
      dock
    case Li.P1{p}:
      (z, (re, +d)) = dock
      (z, (re, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{24n}}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{24n}}, T.K{1n}}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.K{1n}}}], [n, w2, h, w], (d, (le, Unit{})), {==})))
    case Li.P2{p, q}:
      dock
    case Li.P3{p, q, r}:
      dock

# A new tick: both have their turn again.
def dock_day(b: Li.Pos, +sp: U32, +low: U32, +nap: Nat, +n: Nat, +w: Nat, +dock: Dock(b, sp, low, nap, n, w, 0n, 0n)) -> Dock(b, sp, low, nap, n, w, 1n, 1n):
  match b:
    case Li.P0{}:
      dock
    case Li.P1{p}:
      (z, (re, +d)) = dock
      (z, (re, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{24n}}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{24n}}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [n, w], (d, Unit{}), {==})))
    case Li.P2{p, q}:
      dock
    case Li.P3{p, q, r}:
      dock
