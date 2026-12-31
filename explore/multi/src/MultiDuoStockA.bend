import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiDuoOne.bend as D
import ./MultiDuoOrder.bend as Or
import ./MultiDuoOut.bend as Ou
import ./MultiQuickUp.bend as Qu
import ./MultiCruOut.bend as Co
import ./MultiFeed.bend as Fe
import ./MultiOne.bend as On
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraPairExit.bend as Ex
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# How crucible A of the 6x4 for two (MultiDuoOne.bend) hands out its silicon: eight
# offers when a craft ends, and from its store in every fifth tick.
# Written by explore/multi/gen_duo_stock.py and fill.py.
#
# k: silicon in it. f: ticks to the next tick with offers from the store. due(j, f) =
# 5 j + f: in so many ticks there is such a tick and its way out is open for sure. An
# item raises the belt's wait by 5 visits at most, and due by 10. tot: silicon in it and
# on the belt. Z: at least 10 k + due. x, M: the other crucible and its way out.

def due(+j: Nat, +f: Nat) -> Nat:
  Nat.add(Nat.mul(j, 5n), f)

# What the offers change.
type Sk is Data:
  Sk{k: Nat, tn: Nat, b: Li.Pos, low: U32, nap: Nat, todo: +List<Nat>, j: Nat}

@def L = +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick
@def LA = tm, late, na, nb, t
@def E = +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat
@def EA = m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold
@def Q = +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat
@def QA = ro, f, nm, n8, n9, n10
@def O = +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro))
@def OA = okO, jO, up
@def NEAR = B.permute(na, D.sides_a())
@def PARTS = D.parts(tm, late, na, nb)
@def N10 = (10 + d)
@def K1 = +k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat
@def K2 = k, tn, b, low, nap, todo, j

def moved(w: Sk, @E) -> G.Moved:
  match w:
    case Sk{k, tn, b, low, nap, todo, j}:
      G.Moved{G.Craft{Rs.silicon_crucible(), [s, c, k, y], p, tn}, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)}

def Hold(w: Sk, @Q, +done: +List<Nat>, +tot: Nat, +Z: Nat) -> Data:
  match w:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      M.Both(Ta.K(ro, b, low, due(j, f)), M.Both(In.Dry(b, low, nap), M.Both({Nat.add(k, Li.count(b)) == tot : Nat}, M.Both(T.Le(Nat.add(Nat.mul(k, 10n), due(j, f)), Z), Or.Ord(Nil{}, todo, nap, nm, n8, n9, n10)))))

def Step(+y0: G.Moved, @E, @Q, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, w => M.Both({y0 == moved(w, @EA) : G.Moved}, Hold(w, @QA, done, tot, Z))>

def offer(+turn: Nat, @L, +w: G.Work) -> Maybe<&2, G.Sent>:
  G.unload(@PARTS, t, 0n, @NEAR, turn, G.only(2n, None{}), w)

def wake_con(b: Bool, +i: Nat, +todo: +List<Nat>) -> {M.wake(b, i, Con{1n, todo}) == Con{1n, M.wake(b, i, todo)} : +List<Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def offered(S: On.Bt, C: On.Bt, Y: On.Bt, M: On.Bt, m0: Cu.Kt, x: Cu.Kt, +a: Bool, @L, +turn: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +e: {Li.takes(b, low) == a : Bool}) ->
    Co.Gone(a, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold), offer(turn, @LA, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold))):
  match S C Y M m0 x:
    case On.Bt{+a1, +a2, +a3} On.Bt{+b1, +b2, +b3} On.Bt{+g1, +g2, +g3} On.Bt{+e1, +e2, +e3} Cu.Kt{+s0, +c0, +k0, +y0, +p0, +t0} Cu.Kt{+s1, +c1, +k1, +y1, +p1, +t1}:
      %wake_con(Nat.is_eq(nap, 60n), 6n, todo) : Co.Gone(a, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, On.Bt{Li.push(b), low, 0n}, On.Bt{e1, e2, e3}, On.Bt{a1, a2, a3}, On.Bt{b1, b2, b3}, On.Bt{g1, g2, g3}, z0, z1, z3, done, _, sold), offer(turn, @LA, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, On.Bt{b, low, nap}, On.Bt{e1, e2, e3}, On.Bt{a1, a2, a3}, On.Bt{b1, b2, b3}, On.Bt{g1, g2, g3}, z0, z1, z3, done, Con{1n, todo}, sold)))
      Ou.offered_a(a, turn, tm, late, na, nb, s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, b, low, nap, e1, e2, e3, a1, a2, a3, b1, b2, b3, g1, g2, g3, z0, z1, z3, done, Con{1n, todo}, sold, t, e)

# ---- An item lands ----

def later(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +j: Nat, +f: Nat, k: Ta.K(rs, b, low, 5n+due(j, f))) -> Ta.K(rs, b, low, due(2n+j, f)):
  +x = {Nat.mul(j, 5n) : Nat}
  Ta.k_more(rs, b, low, 5n+due(j, f), due(2n+j, f), k, @lin{{ 5 + (xx + f) <= 10 + (xx + f) ||| xx := Nat.mul(j, 5n) }})

def up_one(+k: Nat, +c: Nat, +d: Nat, +tot: Nat, +e: {d == 1n+c : Nat}, +h: {Nat.add(k, c) == tot : Nat}) -> {Nat.add(k, d) == 1n+tot : Nat}:
  %Equal.sym(Nat, d, 1n+c, e) : {Nat.add(k, _) == 1n+tot : Nat}
  %h : {Nat.add(k, 1n+c) == 1n+_ : Nat}
  A.add_succ(k, c)

# The store gives one: the sum stays.
def one_out(+k: Nat, +c: Nat, +d: Nat, +tot: Nat, +e: {d == 1n+c : Nat}, +h: {Nat.add(1n+k, c) == tot : Nat}) -> {Nat.add(k, d) == tot : Nat}:
  %h : {Nat.add(k, d) == _ : Nat}
  up_one(k, c, d, Nat.add(k, c), e, {==})

def lands(@K1, +tot: Nat, +tot2: Nat, +Z: Nat, +Z2: Nat, +tn2: Nat, @Q, +done: +List<Nat>, @O, +tk: M.Yes(Li.takes(b, low)), kw: Ta.K(ro, b, low, due(j, f)), or: Or.Ord(Nil{}, todo, nap, nm, n8, n9, n10),
  +ec: {Nat.add(k, Li.count(Li.push(b))) == tot2 : Nat}, +ez: T.Le(Nat.add(Nat.mul(k, 10n), due(2n+j, f)), Z2)) -> Hold(Sk{k, tn2, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 6n, todo), 2n+j}, @QA, done, tot2, Z2):
  (later(ro, Li.push(b), low, j, f, Qu.k_rise(ro, On.quick(), 15n, okO, jO, up, b, low, due(j, f), kw, tk)), (Ex.push_dry(b, low), (ec, (ez, Or.ord_wake_6(Nil{}, todo, nap, nm, n8, n9, n10, or)))))

# ---- One offer when a craft ends ----

def made(a: Bool, @K1, @L, @E, @Q, @O, +tot: Nat, +Z: Nat, +e: {Li.takes(b, low) == a : Bool}, go: Co.Gone(a, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold), offer(tn, @LA, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold))),
  h: Hold(Sk{@K2}, @QA, done, tot, Z)) -> Step(G.offload_one(@PARTS, t, 0n, @NEAR, moved(Sk{@K2}, @EA)), @EA, @QA, 1n+tot, Nat.add(Z, 10n)):
  match a:
    case True{}:
      (+i, +g) = go
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      +xx = {Nat.mul(k, 10n) : Nat}
      +d = {due(j, f) : Nat}
      (Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 6n, todo), 2n+j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, @LA, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)), Some{G.Sent{i, 2n, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold)}}, g) :
            {G.crafted(_, Rs.silicon_crucible(), [s, c, k, y], p, tn, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)) == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 6n, todo), 2n+j}, @EA) : G.Moved}
          {==}),
          lands(@K2, tot, 1n+tot, Z, Nat.add(Z, 10n), i, @QA, done, @OA, e, kw, or, up_one(k, Li.count(b), Li.count(Li.push(b)), tot, M.fst({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b))), Fe.push_count(b, low, e)), ct),
            @lin{{ xx + @N10 <= Z + 10 ||| xx + d <= Z :: zz ||| xx := Nat.mul(k, 10n) ||| d := due(j, f) }})))
    case False{}:
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      +xx = {Nat.mul(k, 10n) : Nat}
      +d = {due(j, f) : Nat}
      (Sk{1n+k, tn, b, low, nap, todo, j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, @LA, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)), None{}, go) :
            {G.crafted(_, Rs.silicon_crucible(), [s, c, k, y], p, tn, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)) == moved(Sk{1n+k, tn, b, low, nap, todo, j}, @EA) : G.Moved}
          {==}),
          (kw, (dr, (Equal.cong(Nat, Nat, q => 1n+q, Nat.add(k, Li.count(b)), tot, ct), (@lin{{ (10 + xx) + d <= Z + 10 ||| xx + d <= Z :: zz ||| xx := Nat.mul(k, 10n) ||| d := due(j, f) }}, or))))))

def made_x(w: Sk, @L, @E, @Q, @O, +tot: Nat, +Z: Nat, h: Hold(w, @QA, done, tot, Z)) -> Step(G.offload_one(@PARTS, t, 0n, @NEAR, moved(w, @EA)), @EA, @QA, 1n+tot, Nat.add(Z, 10n)):
  match w:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      made(Li.takes(b, low), @K2, @LA, @EA, @QA, @OA, tot, Z, {==}, offered(S, C, Y, M, m0, x, Li.takes(b, low), @LA, tn, z0, z1, z3, done, sold, b, low, nap, todo, {==}), h)

def step_on(+n: Nat, @L, @E, @Q, +y0: G.Moved, +tot: Nat, +Z: Nat, s1: Step(G.offload_one(@PARTS, t, 0n, @NEAR, y0), @EA, @QA, 1n+tot, Nat.add(Z, 10n)), +T2: Nat, +Z2: Nat,
  on: @+w:Sk -> Hold(w, @QA, done, 1n+tot, Nat.add(Z, 10n)) -> Step(G.offload(n, @PARTS, t, 0n, @NEAR, moved(w, @EA)), @EA, @QA, T2, Z2)) -> Step(G.offload(1n+n, @PARTS, t, 0n, @NEAR, y0), @EA, @QA, T2, Z2):
  (+w, r) = s1
  (+e, h) = r
  %Equal.sym(G.Moved, G.offload_one(@PARTS, t, 0n, @NEAR, y0), moved(w, @EA), e) : Step(G.offload(n, @PARTS, t, 0n, @NEAR, _), @EA, @QA, T2, Z2)
  on(w, h)

def hold_as(w: Sk, @Q, +done: +List<Nat>, +tot: Nat, +Z: Nat, +T2: Nat, +Z2: Nat, +e: {tot == T2 : Nat}, +g: T.Le(Z, Z2), h: Hold(w, @QA, done, tot, Z)) -> Hold(w, @QA, done, T2, Z2):
  match w:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      (kw, (dr, (Equal.trans(Nat, Nat.add(k, Li.count(b)), tot, T2, ct, e), (A.le_trans(Nat.add(Nat.mul(k, 10n), due(j, f)), Z, Z2, zz, g), or))))

# WHEN A CRAFT ENDS: n silicon are made; those the belt doesn't take stay.
def ends(n: Nat, +w: Sk, @L, @E, @Q, @O, +tot: Nat, +Z: Nat, +T2: Nat, +Z2: Nat, +e: {Nat.add(n, tot) == T2 : Nat}, +g: T.Le(Nat.add(Nat.mul(n, 10n), Z), Z2), h: Hold(w, @QA, done, tot, Z)) -> Step(G.offload(n, @PARTS, t, 0n, @NEAR, moved(w, @EA)), @EA, @QA, T2, Z2):
  match n:
    case 0n:
      (w, ({==}, hold_as(w, @QA, done, tot, Z, T2, Z2, e, g, h)))
    case 1n++n:
      +v = {Nat.mul(n, 10n) : Nat}
      step_on(n, @LA, @EA, @QA, moved(w, @EA), tot, Z, made_x(w, @LA, @EA, @QA, @OA, tot, Z, h), T2, Z2,
        v2 => i => ends(n, v2, @LA, @EA, @QA, @OA, 1n+tot, Nat.add(Z, 10n), T2, Z2, Equal.trans(Nat, Nat.add(n, 1n+tot), 1n+Nat.add(n, tot), T2, A.add_succ(n, tot), e), @lin{{ v + (Z + 10) <= Z2 ||| (10 + v) + Z <= Z2 :: g ||| v := Nat.mul(n, 10n) }}, i))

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

def calm_x(w: Sk) -> Data:
  match w:
    case Sk{k, tn, b, low, nap, todo, j}:
      Calm(k, j)

def Dump(+y0: G.Moved, @E, @Q, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, w => M.Both({y0 == moved(w, @EA) : G.Moved}, M.Both(Hold(w, @QA, done, tot, Z), calm_x(w)))>

def some_due(j: Nat, +v: Nat, +g: T.Le(v, Nat.add(Nat.mul(j, 5n), 0n)), +h: T.Le(1n, v)) -> T.Le(1n, j):
  match j:
    case 0n:
      A.le_trans(1n, v, 0n, h, g)
    case 1n++q:
      A.zero_le(q)

@def Q0 = ro, 0n, nm, n8, n9, n10
# k is one less than what is in store.
def given(a: Bool, @K1, @L, @E, +ro: +List<Ta.Page>, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, @O, +tot: Nat, +Z: Nat, +e: {Li.takes(b, low) == a : Bool}, go: Co.Gone(a, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold), offer(tn, @LA, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold))),
  h: Hold(Sk{1n+k, tn, b, low, nap, todo, j}, @Q0, done, tot, Z)) -> Dump(G.dump_one(@PARTS, t, 0n, @NEAR, moved(Sk{1n+k, tn, b, low, nap, todo, j}, @EA)), @EA, @Q0, tot, Z):
  match a:
    case True{}:
      (+i, +g) = go
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      +xx = {Nat.mul(k, 10n) : Nat}
      +d = {due(j, 0n) : Nat}
      (Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 6n, todo), 2n+j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, @LA, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)), Some{G.Sent{i, 2n, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold)}}, g) :
            {G.dumped(_, Rs.silicon_crucible(), [s, c, 1n+k, y], p, tn, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)) == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 6n, todo), 2n+j}, @EA) : G.Moved}
          %Equal.sym(Nat, Nat.sub(k, 0n), k, Ta.sub_none(k)) : {G.Moved{G.Craft{Rs.silicon_crucible(), [s, c, _, y], p, i}, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold)} == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 6n, todo), 2n+j}, @EA) : G.Moved}
          {==}),
          (lands(@K2, tot, tot, Z, Z, i, @Q0, done, @OA, e, kw, or, one_out(k, Li.count(b), Li.count(Li.push(b)), tot, M.fst({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b))), Fe.push_count(b, low, e)), ct),
            @lin{{ xx + @N10 <= Z ||| (10 + xx) + d <= Z :: zz ||| xx := Nat.mul(k, 10n) ||| d := due(j, 0n) }}), calm_more(k, 2n+j, {==}))))
    case False{}:
      (+kw, r) = h
      (Sk{1n+k, tn, b, low, nap, todo, j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, @LA, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)), None{}, go) :
            {G.dumped(_, Rs.silicon_crucible(), [s, c, 1n+k, y], p, tn, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)) == moved(Sk{1n+k, tn, b, low, nap, todo, j}, @EA) : G.Moved}
          {==}),
          ((kw, r), some_due(j, due(j, 0n), A.le_refl(due(j, 0n)), Ta.k_shut(ro, On.quick(), 15n, True{}, okO, b, low, due(j, 0n), kw, Ex.and_no(Li.takes(b, low), e))))))

@def P1 = +ro: +List<Ta.Page>, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat
def given_k(k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat, @L, @E, @P1, @O, +tot: Nat, +Z: Nat, h: Hold(Sk{@K2}, @Q0, done, tot, Z)) -> Dump(G.dump_one(@PARTS, t, 0n, @NEAR, moved(Sk{@K2}, @EA)), @EA, @Q0, tot, Z):
  match k:
    case 0n:
      (Sk{0n, tn, b, low, nap, todo, j}, ({==}, (h, Unit{})))
    case 1n++k:
      given(Li.takes(b, low), @K2, @LA, @EA, ro, nm, n8, n9, n10, @OA, tot, Z, {==}, offered(S, C, Y, M, m0, x, Li.takes(b, low), @LA, tn, z0, z1, z3, done, sold, b, low, nap, todo, {==}), h)

def given_x(w: Sk, @L, @E, @P1, @O, +tot: Nat, +Z: Nat, h: Hold(w, @Q0, done, tot, Z)) -> Dump(G.dump_one(@PARTS, t, 0n, @NEAR, moved(w, @EA)), @EA, @Q0, tot, Z):
  match w:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      given_k(@K2, @LA, @EA, ro, nm, n8, n9, n10, @OA, tot, Z, h)

def give_on(+n: Nat, @L, @E, @P1, +y0: G.Moved, +tot: Nat, +Z: Nat, s1: Dump(G.dump_one(@PARTS, t, 0n, @NEAR, y0), @EA, @Q0, tot, Z),
  on: @+w:Sk -> Hold(w, @Q0, done, tot, Z) -> calm_x(w) -> Dump(G.dump_all(n, @PARTS, t, 0n, @NEAR, moved(w, @EA)), @EA, @Q0, tot, Z)) -> Dump(G.dump_all(1n+n, @PARTS, t, 0n, @NEAR, y0), @EA, @Q0, tot, Z):
  (+w, r) = s1
  (+e, r2) = r
  (h, c2) = r2
  %Equal.sym(G.Moved, G.dump_one(@PARTS, t, 0n, @NEAR, y0), moved(w, @EA), e) : Dump(G.dump_all(n, @PARTS, t, 0n, @NEAR, _), @EA, @Q0, tot, Z)
  on(w, h, c2)

def gives(n: Nat, +w: Sk, @L, @E, @P1, @O, +tot: Nat, +Z: Nat, h: Hold(w, @Q0, done, tot, Z), q: calm_x(w)) -> Dump(G.dump_all(n, @PARTS, t, 0n, @NEAR, moved(w, @EA)), @EA, @Q0, tot, Z):
  match n:
    case 0n:
      (w, ({==}, (h, q)))
    case 1n++n:
      give_on(n, @LA, @EA, ro, nm, n8, n9, n10, moved(w, @EA), tot, Z, given_x(w, @LA, @EA, ro, nm, n8, n9, n10, @OA, tot, Z, h), v2 => i => u => gives(n, v2, @LA, @EA, ro, nm, n8, n9, n10, @OA, tot, Z, i, u))

# The store's offers, in a tick that has them and in one that hasn't.
def calm_when(fire: Bool, w: Sk) -> Data:
  match fire:
    case True{}:
      calm_x(w)
    case False{}:
      Unit

def Dumped(+fire: Bool, +y0: G.Moved, @E, @Q, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, w => M.Both({y0 == moved(w, @EA) : G.Moved}, M.Both(Hold(w, @QA, done, tot, Z), calm_when(fire, w)))>

def When(fire: Bool, +f: Nat) -> Data:
  match fire:
    case True{}:
      {f == 0n : Nat}
    case False{}:
      Unit

def count8(w: Sk, @E) -> {G.moved_count(moved(w, @EA)) == 8n : Nat}:
  match w:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      {==}

def store(fire: Bool, +w: Sk, @L, @E, @Q, @O, +tot: Nat, +Z: Nat, hf: When(fire, f), h: Hold(w, @QA, done, tot, Z)) -> Dumped(fire, G.dump(fire, @PARTS, t, 0n, @NEAR, moved(w, @EA)), @EA, @QA, tot, Z):
  match fire:
    case False{}:
      (w, ({==}, (h, Unit{})))
    case True{}:
      +hf = {hf : {f == 0n : Nat}}
      %Equal.sym(Nat, f, 0n, hf) : Dumped(True{}, G.dump(True{}, @PARTS, t, 0n, @NEAR, moved(w, @EA)), @EA, ro, _, nm, n8, n9, n10, tot, Z)
      %Equal.sym(Nat, G.moved_count(moved(w, @EA)), 8n, count8(w, @EA)) : Dumped(True{}, G.dump_all(_, @PARTS, t, 0n, @NEAR, moved(w, @EA)), @EA, @Q0, tot, Z)
      give_on(7n, @LA, @EA, ro, nm, n8, n9, n10, moved(w, @EA), tot, Z, given_x(w, @LA, @EA, ro, nm, n8, n9, n10, @OA, tot, Z, (%hf : Hold(w, ro, _, nm, n8, n9, n10, done, tot, Z); h)), v2 => i => u => gives(7n, v2, @LA, @EA, ro, nm, n8, n9, n10, @OA, tot, Z, i, u))
