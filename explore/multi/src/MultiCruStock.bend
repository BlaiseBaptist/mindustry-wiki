import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiCruOrder.bend as Or
import ./MultiCruOut.bend as Co
import ./MultiFeed.bend as Fe
import ./MultiOne.bend as On
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraPairExit.bend as Ex
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# How the crucible of the 3x4 hands out its silicon: eight offers when a craft ends,
# and from its store in every fifth tick. Written by explore/multi/fill.py.
#
# k: silicon in the crucible. f: ticks to the next tick with offers from the store.
# due(j, f) = 5 j + f: in so many ticks there is such a tick and the belt outside is
# open for sure. An item raises the belt's wait by 12 visits at most, and due by 15.
# V: the work in a silicon, at least that asked in 15 ticks (N in one).
# tot: silicon in the crucible and on the belt. Z: at least V k + N due.

def due(+j: Nat, +f: Nat) -> Nat:
  Nat.add(Nat.mul(j, 5n), f)

# What the offers change.
type Sk is Data:
  Sk{k: Nat, tn: Nat, b: Li.Pos, low: U32, nap: Nat, todo: +List<Nat>, j: Nat}

@def L = +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick
@def LA = late, gain, full, codes, t
@def E = +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat
@def EA = m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold
@def Q = +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat
@def QA = ro, N, V, f, n4, n5, n6
@def O = +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hV: T.Le(Nat.mul(15n, N), V)
@def OA = okO, jO, up, hV
@def NEAR = B.permute(codes, Co.sides())
@def PARTS = Cu.parts(late, gain, full, @NEAR)
@def N15 = (N + (N + (N + (N + (N + (N + (N + (N + (N + (N + (N + (N + (N + (N + (N + d)))))))))))))))
@def K1 = +k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat
@def K2 = k, tn, b, low, nap, todo, j

def moved(x: Sk, @E) -> G.Moved:
  match x:
    case Sk{k, tn, b, low, nap, todo, j}:
      G.Moved{G.Craft{Rs.silicon_crucible(), [s, c, k, y], p, tn}, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)}

def Hold(x: Sk, @Q, +done: +List<Nat>, +tot: Nat, +Z: Nat) -> Data:
  match x:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      M.Both(Ta.K(ro, b, low, due(j, f)), M.Both(In.Dry(b, low, nap), M.Both({Nat.add(k, Li.count(b)) == tot : Nat}, M.Both(T.Le(Nat.add(Nat.mul(k, V), Nat.mul(due(j, f), N)), Z), Or.Ord(done, todo, n4, n5, n6, nap)))))

def Step(+y0: G.Moved, @E, @Q, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, x => M.Both({y0 == moved(x, @EA) : G.Moved}, Hold(x, @QA, done, tot, Z))>

def offer(+turn: Nat, @L, +w: G.Work) -> Maybe<&2, G.Sent>:
  G.unload(@PARTS, t, 0n, @NEAR, turn, G.only(2n, None{}), w)

def offered(S: On.Bt, C: On.Bt, Y: On.Bt, +a: Bool, @L, +turn: Nat, +m0: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +e: {Li.takes(b, low) == a : Bool}) ->
    Co.Gone(a, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold), offer(turn, @LA, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold))):
  match S C Y:
    case On.Bt{+a1, +a2, +a3} On.Bt{+b1, +b2, +b3} On.Bt{+c1, +c2, +c3}:
      Co.offered(a, codes, turn, late, gain, full, @NEAR, m0, a1, a2, a3, b1, b2, b3, c1, c2, c3, b, low, nap, z0, z1, z3, done, todo, sold, t, e)

# ---- An item lands ----

def later(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +j: Nat, +f: Nat, k: Ta.K(rs, b, low, 12n+due(j, f))) -> Ta.K(rs, b, low, due(3n+j, f)):
  +x = {Nat.mul(j, 5n) : Nat}
  Ta.k_more(rs, b, low, 12n+due(j, f), due(3n+j, f), k, @lin{{ 12 + (x + f) <= 15 + (x + f) ||| x := Nat.mul(j, 5n) }})

def up_one(+k: Nat, +c: Nat, +d: Nat, +tot: Nat, +e: {d == 1n+c : Nat}, +h: {Nat.add(k, c) == tot : Nat}) -> {Nat.add(k, d) == 1n+tot : Nat}:
  %Equal.sym(Nat, d, 1n+c, e) : {Nat.add(k, _) == 1n+tot : Nat}
  %h : {Nat.add(k, 1n+c) == 1n+_ : Nat}
  A.add_succ(k, c)

# The store gives one: the sum stays.
def one_out(+k: Nat, +c: Nat, +d: Nat, +tot: Nat, +e: {d == 1n+c : Nat}, +h: {Nat.add(1n+k, c) == tot : Nat}) -> {Nat.add(k, d) == tot : Nat}:
  %h : {Nat.add(k, d) == _ : Nat}
  up_one(k, c, d, Nat.add(k, c), e, {==})

def lands(@K1, +tot: Nat, +tot2: Nat, +Z: Nat, +Z2: Nat, +tn2: Nat, @Q, +done: +List<Nat>, @O, +tk: M.Yes(Li.takes(b, low)), kw: Ta.K(ro, b, low, due(j, f)), or: Or.Ord(done, todo, n4, n5, n6, nap),
  +ec: {Nat.add(k, Li.count(Li.push(b))) == tot2 : Nat}, +ez: T.Le(Nat.add(Nat.mul(k, V), Nat.mul(due(3n+j, f), N)), Z2)) -> Hold(Sk{k, tn2, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo), 3n+j}, @QA, done, tot2, Z2):
  (later(ro, Li.push(b), low, j, f, Ex.k_rise(ro, On.slow(), 35n, okO, jO, up, b, low, due(j, f), kw, tk)), (Ex.push_dry(b, low), (ec, (ez, Or.ord_wake_7(done, todo, n4, n5, n6, nap, or)))))

# ---- One offer when a craft ends ----

def made(a: Bool, @K1, @L, @E, @Q, @O, +tot: Nat, +Z: Nat, +e: {Li.takes(b, low) == a : Bool}, go: Co.Gone(a, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold), offer(tn, @LA, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold))),
  h: Hold(Sk{@K2}, @QA, done, tot, Z)) -> Step(G.offload_one(@PARTS, t, 0n, @NEAR, moved(Sk{@K2}, @EA)), @EA, @QA, 1n+tot, Nat.add(Z, V)):
  match a:
    case True{}:
      (+i, +g) = go
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      +x = {Nat.mul(k, V) : Nat}
      +d = {Nat.mul(due(j, f), N) : Nat}
      (Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo), 3n+j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, @LA, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)), Some{G.Sent{i, 2n, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold)}}, g) :
            {G.crafted(_, Rs.silicon_crucible(), [s, c, k, y], p, tn, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)) == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo), 3n+j}, @EA) : G.Moved}
          {==}),
          lands(@K2, tot, 1n+tot, Z, Nat.add(Z, V), i, @QA, done, @OA, e, kw, or, up_one(k, Li.count(b), Li.count(Li.push(b)), tot, M.fst({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b))), Fe.push_count(b, low, e)), ct),
            @lin{{ x + @N15 <= Z + V ||| x + d <= Z :: zz ||| 15 * N <= V :: hV ||| x := Nat.mul(k, V) ||| d := Nat.mul(due(j, f), N) }})))
    case False{}:
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      +x = {Nat.mul(k, V) : Nat}
      +d = {Nat.mul(due(j, f), N) : Nat}
      (Sk{1n+k, tn, b, low, nap, todo, j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, @LA, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)), None{}, go) :
            {G.crafted(_, Rs.silicon_crucible(), [s, c, k, y], p, tn, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)) == moved(Sk{1n+k, tn, b, low, nap, todo, j}, @EA) : G.Moved}
          {==}),
          (kw, (dr, (Equal.cong(Nat, Nat, q => 1n+q, Nat.add(k, Li.count(b)), tot, ct), (@lin{{ (V + x) + d <= Z + V ||| x + d <= Z :: zz ||| x := Nat.mul(k, V) ||| d := Nat.mul(due(j, f), N) }}, or))))))

def made_x(x: Sk, @L, @E, @Q, @O, +tot: Nat, +Z: Nat, h: Hold(x, @QA, done, tot, Z)) -> Step(G.offload_one(@PARTS, t, 0n, @NEAR, moved(x, @EA)), @EA, @QA, 1n+tot, Nat.add(Z, V)):
  match x:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      made(Li.takes(b, low), @K2, @LA, @EA, @QA, @OA, tot, Z, {==}, offered(S, C, Y, Li.takes(b, low), @LA, tn, m0, z0, z1, z3, done, sold, b, low, nap, todo, {==}), h)

def step_on(+n: Nat, @L, @E, @Q, +y0: G.Moved, +tot: Nat, +Z: Nat, s1: Step(G.offload_one(@PARTS, t, 0n, @NEAR, y0), @EA, @QA, 1n+tot, Nat.add(Z, V)), +T2: Nat, +Z2: Nat,
  on: @+x:Sk -> Hold(x, @QA, done, 1n+tot, Nat.add(Z, V)) -> Step(G.offload(n, @PARTS, t, 0n, @NEAR, moved(x, @EA)), @EA, @QA, T2, Z2)) -> Step(G.offload(1n+n, @PARTS, t, 0n, @NEAR, y0), @EA, @QA, T2, Z2):
  (+x, r) = s1
  (+e, h) = r
  %Equal.sym(G.Moved, G.offload_one(@PARTS, t, 0n, @NEAR, y0), moved(x, @EA), e) : Step(G.offload(n, @PARTS, t, 0n, @NEAR, _), @EA, @QA, T2, Z2)
  on(x, h)

def hold_as(x: Sk, @Q, +done: +List<Nat>, +tot: Nat, +Z: Nat, +T2: Nat, +Z2: Nat, +e: {tot == T2 : Nat}, +g: T.Le(Z, Z2), h: Hold(x, @QA, done, tot, Z)) -> Hold(x, @QA, done, T2, Z2):
  match x:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      (kw, (dr, (Equal.trans(Nat, Nat.add(k, Li.count(b)), tot, T2, ct, e), (A.le_trans(Nat.add(Nat.mul(k, V), Nat.mul(due(j, f), N)), Z, Z2, zz, g), or))))

# WHEN A CRAFT ENDS: n silicon are made; those the belt doesn't take stay.
def ends(n: Nat, +x: Sk, @L, @E, @Q, @O, +tot: Nat, +Z: Nat, +T2: Nat, +Z2: Nat, +e: {Nat.add(n, tot) == T2 : Nat}, +g: T.Le(Nat.add(Nat.mul(n, V), Z), Z2), h: Hold(x, @QA, done, tot, Z)) -> Step(G.offload(n, @PARTS, t, 0n, @NEAR, moved(x, @EA)), @EA, @QA, T2, Z2):
  match n:
    case 0n:
      (x, ({==}, hold_as(x, @QA, done, tot, Z, T2, Z2, e, g, h)))
    case 1n++n:
      +v = {Nat.mul(n, V) : Nat}
      step_on(n, @LA, @EA, @QA, moved(x, @EA), tot, Z, made_x(x, @LA, @EA, @QA, @OA, tot, Z, h), T2, Z2,
        w => i => ends(n, w, @LA, @EA, @QA, @OA, 1n+tot, Nat.add(Z, V), T2, Z2, Equal.trans(Nat, Nat.add(n, 1n+tot), 1n+Nat.add(n, tot), T2, A.add_succ(n, tot), e), @lin{{ v + (Z + V) <= Z2 ||| (V + v) + Z <= Z2 :: g ||| v := Nat.mul(n, V) }}, i))

# ---- An offer from the store ----

# When the crucible has had its turn in a tick with offers from the store, the store
# is empty or the next such tick isn't the one that surely finds the belt open.
def Calm(k: Nat, +j: Nat) -> Data:
  match k:
    case 0n:
      Unit
    case 1n+q:
      T.Le(1n, j)

def calm_more(k: Nat, +j: Nat, +h: T.Le(1n, j)) -> Calm(k, j):
  match k:
    case 0n:
      Unit{}
    case 1n+q:
      h

def calm_x(x: Sk) -> Data:
  match x:
    case Sk{k, tn, b, low, nap, todo, j}:
      Calm(k, j)

def Dump(+y0: G.Moved, @E, @Q, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, x => M.Both({y0 == moved(x, @EA) : G.Moved}, M.Both(Hold(x, @QA, done, tot, Z), calm_x(x)))>

def some_due(j: Nat, +v: Nat, +g: T.Le(v, Nat.add(Nat.mul(j, 5n), 0n)), +h: T.Le(1n, v)) -> T.Le(1n, j):
  match j:
    case 0n:
      A.le_trans(1n, v, 0n, h, g)
    case 1n++q:
      A.zero_le(q)

@def Q0 = ro, N, V, 0n, n4, n5, n6
# k is one less than what is in store.
def given(a: Bool, @K1, @L, @E, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +n4: Nat, +n5: Nat, +n6: Nat, @O, +tot: Nat, +Z: Nat, +e: {Li.takes(b, low) == a : Bool}, go: Co.Gone(a, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold), offer(tn, @LA, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold))),
  h: Hold(Sk{1n+k, tn, b, low, nap, todo, j}, @Q0, done, tot, Z)) -> Dump(G.dump_one(@PARTS, t, 0n, @NEAR, moved(Sk{1n+k, tn, b, low, nap, todo, j}, @EA)), @EA, @Q0, tot, Z):
  match a:
    case True{}:
      (+i, +g) = go
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      +x = {Nat.mul(k, V) : Nat}
      +d = {Nat.mul(due(j, 0n), N) : Nat}
      (Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo), 3n+j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, @LA, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)), Some{G.Sent{i, 2n, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold)}}, g) :
            {G.dumped(_, Rs.silicon_crucible(), [s, c, 1n+k, y], p, tn, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)) == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo), 3n+j}, @EA) : G.Moved}
          %Equal.sym(Nat, Nat.sub(k, 0n), k, Ta.sub_none(k)) : {G.Moved{G.Craft{Rs.silicon_crucible(), [s, c, _, y], p, i}, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold)} == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo), 3n+j}, @EA) : G.Moved}
          {==}),
          (lands(@K2, tot, tot, Z, Z, i, @Q0, done, @OA, e, kw, or, one_out(k, Li.count(b), Li.count(Li.push(b)), tot, M.fst({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b))), Fe.push_count(b, low, e)), ct),
            @lin{{ x + @N15 <= Z ||| (V + x) + d <= Z :: zz ||| 15 * N <= V :: hV ||| x := Nat.mul(k, V) ||| d := Nat.mul(due(j, 0n), N) }}), calm_more(k, 3n+j, {==}))))
    case False{}:
      (+kw, r) = h
      (Sk{1n+k, tn, b, low, nap, todo, j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, @LA, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)), None{}, go) :
            {G.dumped(_, Rs.silicon_crucible(), [s, c, 1n+k, y], p, tn, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)) == moved(Sk{1n+k, tn, b, low, nap, todo, j}, @EA) : G.Moved}
          {==}),
          ((kw, r), some_due(j, due(j, 0n), A.le_refl(due(j, 0n)), Ta.k_shut(ro, On.slow(), 35n, True{}, okO, b, low, due(j, 0n), kw, Ex.and_no(Li.takes(b, low), e))))))

@def P1 = +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +n4: Nat, +n5: Nat, +n6: Nat
def given_k(k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat, @L, @E, @P1, @O, +tot: Nat, +Z: Nat, h: Hold(Sk{@K2}, @Q0, done, tot, Z)) -> Dump(G.dump_one(@PARTS, t, 0n, @NEAR, moved(Sk{@K2}, @EA)), @EA, @Q0, tot, Z):
  match k:
    case 0n:
      (Sk{0n, tn, b, low, nap, todo, j}, ({==}, (h, Unit{})))
    case 1n++k:
      given(Li.takes(b, low), @K2, @LA, @EA, ro, N, V, n4, n5, n6, @OA, tot, Z, {==}, offered(S, C, Y, Li.takes(b, low), @LA, tn, m0, z0, z1, z3, done, sold, b, low, nap, todo, {==}), h)

def given_x(x: Sk, @L, @E, @P1, @O, +tot: Nat, +Z: Nat, h: Hold(x, @Q0, done, tot, Z)) -> Dump(G.dump_one(@PARTS, t, 0n, @NEAR, moved(x, @EA)), @EA, @Q0, tot, Z):
  match x:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      given_k(@K2, @LA, @EA, ro, N, V, n4, n5, n6, @OA, tot, Z, h)

def give_on(+n: Nat, @L, @E, @P1, +y0: G.Moved, +tot: Nat, +Z: Nat, s1: Dump(G.dump_one(@PARTS, t, 0n, @NEAR, y0), @EA, @Q0, tot, Z),
  on: @+x:Sk -> Hold(x, @Q0, done, tot, Z) -> calm_x(x) -> Dump(G.dump_all(n, @PARTS, t, 0n, @NEAR, moved(x, @EA)), @EA, @Q0, tot, Z)) -> Dump(G.dump_all(1n+n, @PARTS, t, 0n, @NEAR, y0), @EA, @Q0, tot, Z):
  (+x, r) = s1
  (+e, r2) = r
  (h, c2) = r2
  %Equal.sym(G.Moved, G.dump_one(@PARTS, t, 0n, @NEAR, y0), moved(x, @EA), e) : Dump(G.dump_all(n, @PARTS, t, 0n, @NEAR, _), @EA, @Q0, tot, Z)
  on(x, h, c2)

def gives(n: Nat, +x: Sk, @L, @E, @P1, @O, +tot: Nat, +Z: Nat, h: Hold(x, @Q0, done, tot, Z), q: calm_x(x)) -> Dump(G.dump_all(n, @PARTS, t, 0n, @NEAR, moved(x, @EA)), @EA, @Q0, tot, Z):
  match n:
    case 0n:
      (x, ({==}, (h, q)))
    case 1n++n:
      give_on(n, @LA, @EA, ro, N, V, n4, n5, n6, moved(x, @EA), tot, Z, given_x(x, @LA, @EA, ro, N, V, n4, n5, n6, @OA, tot, Z, h), w => i => u => gives(n, w, @LA, @EA, ro, N, V, n4, n5, n6, @OA, tot, Z, i, u))

# The store's offers, in a tick that has them and in one that hasn't.
def calm_when(fire: Bool, x: Sk) -> Data:
  match fire:
    case True{}:
      calm_x(x)
    case False{}:
      Unit

def Dumped(+fire: Bool, +y0: G.Moved, @E, @Q, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, x => M.Both({y0 == moved(x, @EA) : G.Moved}, M.Both(Hold(x, @QA, done, tot, Z), calm_when(fire, x)))>

def When(fire: Bool, +f: Nat) -> Data:
  match fire:
    case True{}:
      {f == 0n : Nat}
    case False{}:
      Unit

def count8(x: Sk, @E) -> {G.moved_count(moved(x, @EA)) == 8n : Nat}:
  match x:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      {==}

def store(fire: Bool, +x: Sk, @L, @E, @Q, @O, +tot: Nat, +Z: Nat, hf: When(fire, f), h: Hold(x, @QA, done, tot, Z)) -> Dumped(fire, G.dump(fire, @PARTS, t, 0n, @NEAR, moved(x, @EA)), @EA, @QA, tot, Z):
  match fire:
    case False{}:
      (x, ({==}, (h, Unit{})))
    case True{}:
      +hf = {hf : {f == 0n : Nat}}
      %Equal.sym(Nat, f, 0n, hf) : Dumped(True{}, G.dump(True{}, @PARTS, t, 0n, @NEAR, moved(x, @EA)), @EA, ro, N, V, _, n4, n5, n6, tot, Z)
      %Equal.sym(Nat, G.moved_count(moved(x, @EA)), 8n, count8(x, @EA)) : Dumped(True{}, G.dump_all(_, @PARTS, t, 0n, @NEAR, moved(x, @EA)), @EA, @Q0, tot, Z)
      give_on(7n, @LA, @EA, ro, N, V, n4, n5, n6, moved(x, @EA), tot, Z, given_x(x, @LA, @EA, ro, N, V, n4, n5, n6, @OA, tot, Z, (%hf : Hold(x, ro, N, V, _, n4, n5, n6, done, tot, Z); h)), w => i => u => gives(7n, w, @LA, @EA, ro, N, V, n4, n5, n6, @OA, tot, Z, i, u))
