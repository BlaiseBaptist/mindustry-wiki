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


def moved(x: Sk, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat) -> G.Moved:
  match x:
    case Sk{k, tn, b, low, nap, todo, j}:
      G.Moved{G.Craft{Rs.silicon_crucible(), [s, c, k, y], p, tn}, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)}

def Hold(x: Sk, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +tot: Nat, +Z: Nat) -> Data:
  match x:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      M.Both(Ta.K(ro, b, low, due(j, f)), M.Both(In.Dry(b, low, nap), M.Both({Nat.add(k, Li.count(b)) == tot : Nat}, M.Both(T.Le(Nat.add(Nat.mul(k, V), Nat.mul(due(j, f), N)), Z), Or.Ord(done, todo, n4, n5, n6, nap)))))

def Step(+y0: G.Moved, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, x => M.Both({y0 == moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}, Hold(x, ro, N, V, f, n4, n5, n6, done, tot, Z))>

def offer(+turn: Nat, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +w: G.Work) -> Maybe<&2, G.Sent>:
  G.unload(Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), turn, G.only(2n, None{}), w)

def offered(S: On.Bt, C: On.Bt, Y: On.Bt, +a: Bool, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +turn: Nat, +m0: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +e: {Li.takes(b, low) == a : Bool}) ->
    Co.Gone(a, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold), offer(turn, late, gain, full, codes, t, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold))):
  match S C Y:
    case On.Bt{+a1, +a2, +a3} On.Bt{+b1, +b2, +b3} On.Bt{+c1, +c2, +c3}:
      Co.offered(a, codes, turn, late, gain, full, B.permute(codes, Co.sides()), m0, a1, a2, a3, b1, b2, b3, c1, c2, c3, b, low, nap, z0, z1, z3, done, todo, sold, t, e)

# ---- An item lands ----

def later(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +j: Nat, +f: Nat, k: Ta.K(rs, b, low, 12n+due(j, f))) -> Ta.K(rs, b, low, due(3n+j, f)):
  +x = {Nat.mul(j, 5n) : Nat}
  Ta.k_more(rs, b, low, 12n+due(j, f), due(3n+j, f), k, T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{15n}, T.Plus{T.V{0n}, T.V{1n}}}}, [], [Nat.mul(j, 5n), f], Unit{}, {==}))

def up_one(+k: Nat, +c: Nat, +d: Nat, +tot: Nat, +e: {d == 1n+c : Nat}, +h: {Nat.add(k, c) == tot : Nat}) -> {Nat.add(k, d) == 1n+tot : Nat}:
  %Equal.sym(Nat, d, 1n+c, e) : {Nat.add(k, _) == 1n+tot : Nat}
  %h : {Nat.add(k, 1n+c) == 1n+_ : Nat}
  A.add_succ(k, c)

# The store gives one: the sum stays.
def one_out(+k: Nat, +c: Nat, +d: Nat, +tot: Nat, +e: {d == 1n+c : Nat}, +h: {Nat.add(1n+k, c) == tot : Nat}) -> {Nat.add(k, d) == tot : Nat}:
  %h : {Nat.add(k, d) == _ : Nat}
  up_one(k, c, d, Nat.add(k, c), e, {==})

def lands(+k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat, +tot: Nat, +tot2: Nat, +Z: Nat, +Z2: Nat, +tn2: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hV: T.Le(Nat.mul(15n, N), V), +tk: M.Yes(Li.takes(b, low)), kw: Ta.K(ro, b, low, due(j, f)), or: Or.Ord(done, todo, n4, n5, n6, nap),
  +ec: {Nat.add(k, Li.count(Li.push(b))) == tot2 : Nat}, +ez: T.Le(Nat.add(Nat.mul(k, V), Nat.mul(due(3n+j, f), N)), Z2)) -> Hold(Sk{k, tn2, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo), 3n+j}, ro, N, V, f, n4, n5, n6, done, tot2, Z2):
  (later(ro, Li.push(b), low, j, f, Ex.k_rise(ro, On.slow(), 35n, okO, jO, up, b, low, due(j, f), kw, tk)), (Ex.push_dry(b, low), (ec, (ez, Or.ord_wake_7(done, todo, n4, n5, n6, nap, or)))))

# ---- One offer when a craft ends ----

def made(a: Bool, +k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hV: T.Le(Nat.mul(15n, N), V), +tot: Nat, +Z: Nat, +e: {Li.takes(b, low) == a : Bool}, go: Co.Gone(a, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold), offer(tn, late, gain, full, codes, t, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold))),
  h: Hold(Sk{k, tn, b, low, nap, todo, j}, ro, N, V, f, n4, n5, n6, done, tot, Z)) -> Step(G.offload_one(Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(Sk{k, tn, b, low, nap, todo, j}, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, 1n+tot, Nat.add(Z, V)):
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
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, late, gain, full, codes, t, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)), Some{G.Sent{i, 2n, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold)}}, g) :
            {G.crafted(_, Rs.silicon_crucible(), [s, c, k, y], p, tn, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)) == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo), 3n+j}, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}
          {==}),
          lands(k, tn, b, low, nap, todo, j, tot, 1n+tot, Z, Nat.add(Z, V), i, ro, N, V, f, n4, n5, n6, done, okO, jO, up, hV, e, kw, or, up_one(k, Li.count(b), Li.count(Li.push(b)), tot, M.fst({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b))), Fe.push_count(b, low, e)), ct),
            T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}}}}}}}}}}}}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Times{15n, T.V{1n}}, T.V{4n}}], [Nat.mul(k, V), N, Nat.mul(due(j, f), N), Z, V], (zz, (hV, Unit{})), {==}))))
    case False{}:
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      +x = {Nat.mul(k, V) : Nat}
      +d = {Nat.mul(due(j, f), N) : Nat}
      (Sk{1n+k, tn, b, low, nap, todo, j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, late, gain, full, codes, t, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)), None{}, go) :
            {G.crafted(_, Rs.silicon_crucible(), [s, c, k, y], p, tn, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)) == moved(Sk{1n+k, tn, b, low, nap, todo, j}, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}
          {==}),
          (kw, (dr, (Equal.cong(Nat, Nat, q => 1n+q, Nat.add(k, Li.count(b)), tot, ct), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{0n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}], [V, Nat.mul(k, V), Nat.mul(due(j, f), N), Z], (zz, Unit{}), {==}), or))))))

def made_x(x: Sk, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hV: T.Le(Nat.mul(15n, N), V), +tot: Nat, +Z: Nat, h: Hold(x, ro, N, V, f, n4, n5, n6, done, tot, Z)) -> Step(G.offload_one(Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, 1n+tot, Nat.add(Z, V)):
  match x:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      made(Li.takes(b, low), k, tn, b, low, nap, todo, j, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, okO, jO, up, hV, tot, Z, {==}, offered(S, C, Y, Li.takes(b, low), late, gain, full, codes, t, tn, m0, z0, z1, z3, done, sold, b, low, nap, todo, {==}), h)

def step_on(+n: Nat, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +y0: G.Moved, +tot: Nat, +Z: Nat, s1: Step(G.offload_one(Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), y0), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, 1n+tot, Nat.add(Z, V)), +T2: Nat, +Z2: Nat,
  on: @+x:Sk -> Hold(x, ro, N, V, f, n4, n5, n6, done, 1n+tot, Nat.add(Z, V)) -> Step(G.offload(n, Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, T2, Z2)) -> Step(G.offload(1n+n, Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), y0), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, T2, Z2):
  (+x, r) = s1
  (+e, h) = r
  %Equal.sym(G.Moved, G.offload_one(Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), y0), moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold), e) : Step(G.offload(n, Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), _), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, T2, Z2)
  on(x, h)

def hold_as(x: Sk, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +tot: Nat, +Z: Nat, +T2: Nat, +Z2: Nat, +e: {tot == T2 : Nat}, +g: T.Le(Z, Z2), h: Hold(x, ro, N, V, f, n4, n5, n6, done, tot, Z)) -> Hold(x, ro, N, V, f, n4, n5, n6, done, T2, Z2):
  match x:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      (kw, (dr, (Equal.trans(Nat, Nat.add(k, Li.count(b)), tot, T2, ct, e), (A.le_trans(Nat.add(Nat.mul(k, V), Nat.mul(due(j, f), N)), Z, Z2, zz, g), or))))

# WHEN A CRAFT ENDS: n silicon are made; those the belt doesn't take stay.
def ends(n: Nat, +x: Sk, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hV: T.Le(Nat.mul(15n, N), V), +tot: Nat, +Z: Nat, +T2: Nat, +Z2: Nat, +e: {Nat.add(n, tot) == T2 : Nat}, +g: T.Le(Nat.add(Nat.mul(n, V), Z), Z2), h: Hold(x, ro, N, V, f, n4, n5, n6, done, tot, Z)) -> Step(G.offload(n, Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, T2, Z2):
  match n:
    case 0n:
      (x, ({==}, hold_as(x, ro, N, V, f, n4, n5, n6, done, tot, Z, T2, Z2, e, g, h)))
    case 1n++n:
      +v = {Nat.mul(n, V) : Nat}
      step_on(n, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold), tot, Z, made_x(x, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, okO, jO, up, hV, tot, Z, h), T2, Z2,
        w => i => ends(n, w, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, okO, jO, up, hV, 1n+tot, Nat.add(Z, V), T2, Z2, Equal.trans(Nat, Nat.add(n, 1n+tot), 1n+Nat.add(n, tot), T2, A.add_succ(n, tot), e), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{1n}}, T.V{3n}}], [Nat.mul(n, V), Z, V, Z2], (g, Unit{}), {==}), i))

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

def Dump(+y0: G.Moved, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, x => M.Both({y0 == moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}, M.Both(Hold(x, ro, N, V, f, n4, n5, n6, done, tot, Z), calm_x(x)))>

def some_due(j: Nat, +v: Nat, +g: T.Le(v, Nat.add(Nat.mul(j, 5n), 0n)), +h: T.Le(1n, v)) -> T.Le(1n, j):
  match j:
    case 0n:
      A.le_trans(1n, v, 0n, h, g)
    case 1n++q:
      A.zero_le(q)

# k is one less than what is in store.
def given(a: Bool, +k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hV: T.Le(Nat.mul(15n, N), V), +tot: Nat, +Z: Nat, +e: {Li.takes(b, low) == a : Bool}, go: Co.Gone(a, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold), offer(tn, late, gain, full, codes, t, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold))),
  h: Hold(Sk{1n+k, tn, b, low, nap, todo, j}, ro, N, V, 0n, n4, n5, n6, done, tot, Z)) -> Dump(G.dump_one(Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(Sk{1n+k, tn, b, low, nap, todo, j}, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, 0n, n4, n5, n6, tot, Z):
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
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, late, gain, full, codes, t, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)), Some{G.Sent{i, 2n, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold)}}, g) :
            {G.dumped(_, Rs.silicon_crucible(), [s, c, 1n+k, y], p, tn, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)) == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo), 3n+j}, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}
          %Equal.sym(Nat, Nat.sub(k, 0n), k, Ta.sub_none(k)) : {G.Moved{G.Craft{Rs.silicon_crucible(), [s, c, _, y], p, i}, Cu.work(m0, S, C, Y, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold)} == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo), 3n+j}, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}
          {==}),
          (lands(k, tn, b, low, nap, todo, j, tot, tot, Z, Z, i, ro, N, V, 0n, n4, n5, n6, done, okO, jO, up, hV, e, kw, or, one_out(k, Li.count(b), Li.count(Li.push(b)), tot, M.fst({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b))), Fe.push_count(b, low, e)), ct),
            T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}}}}}}}}}}}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.V{0n}}, T.V{2n}}, T.V{3n}}, T.Claim{T.Times{15n, T.V{1n}}, T.V{4n}}], [Nat.mul(k, V), N, Nat.mul(due(j, 0n), N), Z, V], (zz, (hV, Unit{})), {==})), calm_more(k, 3n+j, {==}))))
    case False{}:
      (+kw, r) = h
      (Sk{1n+k, tn, b, low, nap, todo, j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, late, gain, full, codes, t, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)), None{}, go) :
            {G.dumped(_, Rs.silicon_crucible(), [s, c, 1n+k, y], p, tn, Cu.work(m0, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)) == moved(Sk{1n+k, tn, b, low, nap, todo, j}, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}
          {==}),
          ((kw, r), some_due(j, due(j, 0n), A.le_refl(due(j, 0n)), Ta.k_shut(ro, On.slow(), 35n, True{}, okO, b, low, due(j, 0n), kw, Ex.and_no(Li.takes(b, low), e))))))

def given_k(k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hV: T.Le(Nat.mul(15n, N), V), +tot: Nat, +Z: Nat, h: Hold(Sk{k, tn, b, low, nap, todo, j}, ro, N, V, 0n, n4, n5, n6, done, tot, Z)) -> Dump(G.dump_one(Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(Sk{k, tn, b, low, nap, todo, j}, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, 0n, n4, n5, n6, tot, Z):
  match k:
    case 0n:
      (Sk{0n, tn, b, low, nap, todo, j}, ({==}, (h, Unit{})))
    case 1n++k:
      given(Li.takes(b, low), k, tn, b, low, nap, todo, j, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, n4, n5, n6, okO, jO, up, hV, tot, Z, {==}, offered(S, C, Y, Li.takes(b, low), late, gain, full, codes, t, tn, m0, z0, z1, z3, done, sold, b, low, nap, todo, {==}), h)

def given_x(x: Sk, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hV: T.Le(Nat.mul(15n, N), V), +tot: Nat, +Z: Nat, h: Hold(x, ro, N, V, 0n, n4, n5, n6, done, tot, Z)) -> Dump(G.dump_one(Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, 0n, n4, n5, n6, tot, Z):
  match x:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      given_k(k, tn, b, low, nap, todo, j, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, n4, n5, n6, okO, jO, up, hV, tot, Z, h)

def give_on(+n: Nat, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +y0: G.Moved, +tot: Nat, +Z: Nat, s1: Dump(G.dump_one(Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), y0), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, 0n, n4, n5, n6, tot, Z),
  on: @+x:Sk -> Hold(x, ro, N, V, 0n, n4, n5, n6, done, tot, Z) -> calm_x(x) -> Dump(G.dump_all(n, Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, 0n, n4, n5, n6, tot, Z)) -> Dump(G.dump_all(1n+n, Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), y0), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, 0n, n4, n5, n6, tot, Z):
  (+x, r) = s1
  (+e, r2) = r
  (h, c2) = r2
  %Equal.sym(G.Moved, G.dump_one(Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), y0), moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold), e) : Dump(G.dump_all(n, Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), _), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, 0n, n4, n5, n6, tot, Z)
  on(x, h, c2)

def gives(n: Nat, +x: Sk, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hV: T.Le(Nat.mul(15n, N), V), +tot: Nat, +Z: Nat, h: Hold(x, ro, N, V, 0n, n4, n5, n6, done, tot, Z), q: calm_x(x)) -> Dump(G.dump_all(n, Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, 0n, n4, n5, n6, tot, Z):
  match n:
    case 0n:
      (x, ({==}, (h, q)))
    case 1n++n:
      give_on(n, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, n4, n5, n6, moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold), tot, Z, given_x(x, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, n4, n5, n6, okO, jO, up, hV, tot, Z, h), w => i => u => gives(n, w, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, n4, n5, n6, okO, jO, up, hV, tot, Z, i, u))

# The store's offers, in a tick that has them and in one that hasn't.
def calm_when(fire: Bool, x: Sk) -> Data:
  match fire:
    case True{}:
      calm_x(x)
    case False{}:
      Unit

def Dumped(+fire: Bool, +y0: G.Moved, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, x => M.Both({y0 == moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}, M.Both(Hold(x, ro, N, V, f, n4, n5, n6, done, tot, Z), calm_when(fire, x)))>

def When(fire: Bool, +f: Nat) -> Data:
  match fire:
    case True{}:
      {f == 0n : Nat}
    case False{}:
      Unit

def count8(x: Sk, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat) -> {G.moved_count(moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)) == 8n : Nat}:
  match x:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      {==}

def store(fire: Bool, +x: Sk, +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hV: T.Le(Nat.mul(15n, N), V), +tot: Nat, +Z: Nat, hf: When(fire, f), h: Hold(x, ro, N, V, f, n4, n5, n6, done, tot, Z)) -> Dumped(fire, G.dump(fire, Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, tot, Z):
  match fire:
    case False{}:
      (x, ({==}, (h, Unit{})))
    case True{}:
      +hf = {hf : {f == 0n : Nat}}
      %Equal.sym(Nat, f, 0n, hf) : Dumped(True{}, G.dump(True{}, Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, _, n4, n5, n6, tot, Z)
      %Equal.sym(Nat, G.moved_count(moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), 8n, count8(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)) : Dumped(True{}, G.dump_all(_, Cu.parts(late, gain, full, B.permute(codes, Co.sides())), t, 0n, B.permute(codes, Co.sides()), moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, 0n, n4, n5, n6, tot, Z)
      give_on(7n, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, n4, n5, n6, moved(x, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold), tot, Z, given_x(x, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, n4, n5, n6, okO, jO, up, hV, tot, Z, (%hf : Hold(x, ro, N, V, _, n4, n5, n6, done, tot, Z); h)), w => i => u => gives(7n, w, late, gain, full, codes, t, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, n4, n5, n6, okO, jO, up, hV, tot, Z, i, u))
