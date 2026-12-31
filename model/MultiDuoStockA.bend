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


def moved(w: Sk, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat) -> G.Moved:
  match w:
    case Sk{k, tn, b, low, nap, todo, j}:
      G.Moved{G.Craft{Rs.silicon_crucible(), [s, c, k, y], p, tn}, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)}

def Hold(w: Sk, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +done: +List<Nat>, +tot: Nat, +Z: Nat) -> Data:
  match w:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      M.Both(Ta.K(ro, b, low, due(j, f)), M.Both(In.Dry(b, low, nap), M.Both({Nat.add(k, Li.count(b)) == tot : Nat}, M.Both(T.Le(Nat.add(Nat.mul(k, 10n), due(j, f)), Z), Or.Ord(Nil{}, todo, nap, nm, n8, n9, n10)))))

def Step(+y0: G.Moved, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, w => M.Both({y0 == moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}, Hold(w, ro, f, nm, n8, n9, n10, done, tot, Z))>

def offer(+turn: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +w: G.Work) -> Maybe<&2, G.Sent>:
  G.unload(D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), turn, G.only(2n, None{}), w)

def wake_con(b: Bool, +i: Nat, +todo: +List<Nat>) -> {M.wake(b, i, Con{1n, todo}) == Con{1n, M.wake(b, i, todo)} : +List<Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def offered(S: On.Bt, C: On.Bt, Y: On.Bt, M: On.Bt, m0: Cu.Kt, x: Cu.Kt, +a: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +turn: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +e: {Li.takes(b, low) == a : Bool}) ->
    Co.Gone(a, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold), offer(turn, tm, late, na, nb, t, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold))):
  match S C Y M m0 x:
    case On.Bt{+a1, +a2, +a3} On.Bt{+b1, +b2, +b3} On.Bt{+g1, +g2, +g3} On.Bt{+e1, +e2, +e3} Cu.Kt{+s0, +c0, +k0, +y0, +p0, +t0} Cu.Kt{+s1, +c1, +k1, +y1, +p1, +t1}:
      %wake_con(Nat.is_eq(nap, 60n), 6n, todo) : Co.Gone(a, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, On.Bt{Li.push(b), low, 0n}, On.Bt{e1, e2, e3}, On.Bt{a1, a2, a3}, On.Bt{b1, b2, b3}, On.Bt{g1, g2, g3}, z0, z1, z3, done, _, sold), offer(turn, tm, late, na, nb, t, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, On.Bt{b, low, nap}, On.Bt{e1, e2, e3}, On.Bt{a1, a2, a3}, On.Bt{b1, b2, b3}, On.Bt{g1, g2, g3}, z0, z1, z3, done, Con{1n, todo}, sold)))
      Ou.offered_a(a, turn, tm, late, na, nb, s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, b, low, nap, e1, e2, e3, a1, a2, a3, b1, b2, b3, g1, g2, g3, z0, z1, z3, done, Con{1n, todo}, sold, t, e)

# ---- An item lands ----

def later(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +j: Nat, +f: Nat, k: Ta.K(rs, b, low, 5n+due(j, f))) -> Ta.K(rs, b, low, due(2n+j, f)):
  +x = {Nat.mul(j, 5n) : Nat}
  Ta.k_more(rs, b, low, 5n+due(j, f), due(2n+j, f), k, T.lin(T.Claim{T.Plus{T.K{5n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.V{0n}, T.V{1n}}}}, [], [Nat.mul(j, 5n), f], Unit{}, {==}))

def up_one(+k: Nat, +c: Nat, +d: Nat, +tot: Nat, +e: {d == 1n+c : Nat}, +h: {Nat.add(k, c) == tot : Nat}) -> {Nat.add(k, d) == 1n+tot : Nat}:
  %Equal.sym(Nat, d, 1n+c, e) : {Nat.add(k, _) == 1n+tot : Nat}
  %h : {Nat.add(k, 1n+c) == 1n+_ : Nat}
  A.add_succ(k, c)

# The store gives one: the sum stays.
def one_out(+k: Nat, +c: Nat, +d: Nat, +tot: Nat, +e: {d == 1n+c : Nat}, +h: {Nat.add(1n+k, c) == tot : Nat}) -> {Nat.add(k, d) == tot : Nat}:
  %h : {Nat.add(k, d) == _ : Nat}
  up_one(k, c, d, Nat.add(k, c), e, {==})

def lands(+k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat, +tot: Nat, +tot2: Nat, +Z: Nat, +Z2: Nat, +tn2: Nat, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +done: +List<Nat>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +tk: M.Yes(Li.takes(b, low)), kw: Ta.K(ro, b, low, due(j, f)), or: Or.Ord(Nil{}, todo, nap, nm, n8, n9, n10),
  +ec: {Nat.add(k, Li.count(Li.push(b))) == tot2 : Nat}, +ez: T.Le(Nat.add(Nat.mul(k, 10n), due(2n+j, f)), Z2)) -> Hold(Sk{k, tn2, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 6n, todo), 2n+j}, ro, f, nm, n8, n9, n10, done, tot2, Z2):
  (later(ro, Li.push(b), low, j, f, Qu.k_rise(ro, On.quick(), 15n, okO, jO, up, b, low, due(j, f), kw, tk)), (Ex.push_dry(b, low), (ec, (ez, Or.ord_wake_6(Nil{}, todo, nap, nm, n8, n9, n10, or)))))

# ---- One offer when a craft ends ----

def made(a: Bool, +k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +tot: Nat, +Z: Nat, +e: {Li.takes(b, low) == a : Bool}, go: Co.Gone(a, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold), offer(tn, tm, late, na, nb, t, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold))),
  h: Hold(Sk{k, tn, b, low, nap, todo, j}, ro, f, nm, n8, n9, n10, done, tot, Z)) -> Step(G.offload_one(D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(Sk{k, tn, b, low, nap, todo, j}, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, 1n+tot, Nat.add(Z, 10n)):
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
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, tm, late, na, nb, t, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)), Some{G.Sent{i, 2n, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold)}}, g) :
            {G.crafted(_, Rs.silicon_crucible(), [s, c, k, y], p, tn, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)) == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 6n, todo), 2n+j}, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}
          {==}),
          lands(k, tn, b, low, nap, todo, j, tot, 1n+tot, Z, Nat.add(Z, 10n), i, ro, f, nm, n8, n9, n10, done, okO, jO, up, e, kw, or, up_one(k, Li.count(b), Li.count(Li.push(b)), tot, M.fst({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b))), Fe.push_count(b, low, e)), ct),
            T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{10n}, T.V{1n}}}, T.Plus{T.V{2n}, T.K{10n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [Nat.mul(k, 10n), due(j, f), Z], (zz, Unit{}), {==}))))
    case False{}:
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      +xx = {Nat.mul(k, 10n) : Nat}
      +d = {due(j, f) : Nat}
      (Sk{1n+k, tn, b, low, nap, todo, j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, tm, late, na, nb, t, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)), None{}, go) :
            {G.crafted(_, Rs.silicon_crucible(), [s, c, k, y], p, tn, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)) == moved(Sk{1n+k, tn, b, low, nap, todo, j}, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}
          {==}),
          (kw, (dr, (Equal.cong(Nat, Nat, q => 1n+q, Nat.add(k, Li.count(b)), tot, ct), (T.lin(T.Claim{T.Plus{T.Plus{T.K{10n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.K{10n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [Nat.mul(k, 10n), due(j, f), Z], (zz, Unit{}), {==}), or))))))

def made_x(w: Sk, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +tot: Nat, +Z: Nat, h: Hold(w, ro, f, nm, n8, n9, n10, done, tot, Z)) -> Step(G.offload_one(D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, 1n+tot, Nat.add(Z, 10n)):
  match w:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      made(Li.takes(b, low), k, tn, b, low, nap, todo, j, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, okO, jO, up, tot, Z, {==}, offered(S, C, Y, M, m0, x, Li.takes(b, low), tm, late, na, nb, t, tn, z0, z1, z3, done, sold, b, low, nap, todo, {==}), h)

def step_on(+n: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +y0: G.Moved, +tot: Nat, +Z: Nat, s1: Step(G.offload_one(D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), y0), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, 1n+tot, Nat.add(Z, 10n)), +T2: Nat, +Z2: Nat,
  on: @+w:Sk -> Hold(w, ro, f, nm, n8, n9, n10, done, 1n+tot, Nat.add(Z, 10n)) -> Step(G.offload(n, D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, T2, Z2)) -> Step(G.offload(1n+n, D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), y0), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, T2, Z2):
  (+w, r) = s1
  (+e, h) = r
  %Equal.sym(G.Moved, G.offload_one(D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), y0), moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold), e) : Step(G.offload(n, D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), _), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, T2, Z2)
  on(w, h)

def hold_as(w: Sk, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +done: +List<Nat>, +tot: Nat, +Z: Nat, +T2: Nat, +Z2: Nat, +e: {tot == T2 : Nat}, +g: T.Le(Z, Z2), h: Hold(w, ro, f, nm, n8, n9, n10, done, tot, Z)) -> Hold(w, ro, f, nm, n8, n9, n10, done, T2, Z2):
  match w:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      (kw, r) = h
      (dr, r2) = r
      (+ct, r3) = r2
      (+zz, or) = r3
      (kw, (dr, (Equal.trans(Nat, Nat.add(k, Li.count(b)), tot, T2, ct, e), (A.le_trans(Nat.add(Nat.mul(k, 10n), due(j, f)), Z, Z2, zz, g), or))))

# WHEN A CRAFT ENDS: n silicon are made; those the belt doesn't take stay.
def ends(n: Nat, +w: Sk, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +tot: Nat, +Z: Nat, +T2: Nat, +Z2: Nat, +e: {Nat.add(n, tot) == T2 : Nat}, +g: T.Le(Nat.add(Nat.mul(n, 10n), Z), Z2), h: Hold(w, ro, f, nm, n8, n9, n10, done, tot, Z)) -> Step(G.offload(n, D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, T2, Z2):
  match n:
    case 0n:
      (w, ({==}, hold_as(w, ro, f, nm, n8, n9, n10, done, tot, Z, T2, Z2, e, g, h)))
    case 1n++n:
      +v = {Nat.mul(n, 10n) : Nat}
      step_on(n, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold), tot, Z, made_x(w, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, okO, jO, up, tot, Z, h), T2, Z2,
        v2 => i => ends(n, v2, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, okO, jO, up, 1n+tot, Nat.add(Z, 10n), T2, Z2, Equal.trans(Nat, Nat.add(n, 1n+tot), 1n+Nat.add(n, tot), T2, A.add_succ(n, tot), e), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{10n}}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{10n}, T.V{0n}}, T.V{1n}}, T.V{2n}}], [Nat.mul(n, 10n), Z, Z2], (g, Unit{}), {==}), i))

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

def Dump(+y0: G.Moved, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, w => M.Both({y0 == moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}, M.Both(Hold(w, ro, f, nm, n8, n9, n10, done, tot, Z), calm_x(w)))>

def some_due(j: Nat, +v: Nat, +g: T.Le(v, Nat.add(Nat.mul(j, 5n), 0n)), +h: T.Le(1n, v)) -> T.Le(1n, j):
  match j:
    case 0n:
      A.le_trans(1n, v, 0n, h, g)
    case 1n++q:
      A.zero_le(q)

# k is one less than what is in store.
def given(a: Bool, +k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +tot: Nat, +Z: Nat, +e: {Li.takes(b, low) == a : Bool}, go: Co.Gone(a, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold), offer(tn, tm, late, na, nb, t, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold))),
  h: Hold(Sk{1n+k, tn, b, low, nap, todo, j}, ro, 0n, nm, n8, n9, n10, done, tot, Z)) -> Dump(G.dump_one(D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(Sk{1n+k, tn, b, low, nap, todo, j}, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, 0n, nm, n8, n9, n10, tot, Z):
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
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, tm, late, na, nb, t, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)), Some{G.Sent{i, 2n, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold)}}, g) :
            {G.dumped(_, Rs.silicon_crucible(), [s, c, 1n+k, y], p, tn, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)) == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 6n, todo), 2n+j}, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}
          %Equal.sym(Nat, Nat.sub(k, 0n), k, Ta.sub_none(k)) : {G.Moved{G.Craft{Rs.silicon_crucible(), [s, c, _, y], p, i}, D.work(m0, x, On.Bt{Li.push(b), low, 0n}, M, S, C, Y, z0, z1, z3, done, Con{1n, M.wake(Nat.is_eq(nap, 60n), 6n, todo)}, sold)} == moved(Sk{k, i, Li.push(b), low, 0n, M.wake(Nat.is_eq(nap, 60n), 6n, todo), 2n+j}, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}
          {==}),
          (lands(k, tn, b, low, nap, todo, j, tot, tot, Z, Z, i, ro, 0n, nm, n8, n9, n10, done, okO, jO, up, e, kw, or, one_out(k, Li.count(b), Li.count(Li.push(b)), tot, M.fst({Li.count(Li.push(b)) == 1n+Li.count(b) : Nat}, M.Yes(Li.some(Li.push(b))), Fe.push_count(b, low, e)), ct),
            T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{10n}, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{10n}, T.V{0n}}, T.V{1n}}, T.V{2n}}], [Nat.mul(k, 10n), due(j, 0n), Z], (zz, Unit{}), {==})), calm_more(k, 2n+j, {==}))))
    case False{}:
      (+kw, r) = h
      (Sk{1n+k, tn, b, low, nap, todo, j},
        ((%Equal.sym(Maybe<&2, G.Sent>, offer(tn, tm, late, na, nb, t, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)), None{}, go) :
            {G.dumped(_, Rs.silicon_crucible(), [s, c, 1n+k, y], p, tn, D.work(m0, x, On.Bt{b, low, nap}, M, S, C, Y, z0, z1, z3, done, Con{1n, todo}, sold)) == moved(Sk{1n+k, tn, b, low, nap, todo, j}, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}
          {==}),
          ((kw, r), some_due(j, due(j, 0n), A.le_refl(due(j, 0n)), Ta.k_shut(ro, On.quick(), 15n, True{}, okO, b, low, due(j, 0n), kw, Ex.and_no(Li.takes(b, low), e))))))

def given_k(k: Nat, +tn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +j: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +tot: Nat, +Z: Nat, h: Hold(Sk{k, tn, b, low, nap, todo, j}, ro, 0n, nm, n8, n9, n10, done, tot, Z)) -> Dump(G.dump_one(D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(Sk{k, tn, b, low, nap, todo, j}, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, 0n, nm, n8, n9, n10, tot, Z):
  match k:
    case 0n:
      (Sk{0n, tn, b, low, nap, todo, j}, ({==}, (h, Unit{})))
    case 1n++k:
      given(Li.takes(b, low), k, tn, b, low, nap, todo, j, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, nm, n8, n9, n10, okO, jO, up, tot, Z, {==}, offered(S, C, Y, M, m0, x, Li.takes(b, low), tm, late, na, nb, t, tn, z0, z1, z3, done, sold, b, low, nap, todo, {==}), h)

def given_x(w: Sk, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +tot: Nat, +Z: Nat, h: Hold(w, ro, 0n, nm, n8, n9, n10, done, tot, Z)) -> Dump(G.dump_one(D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, 0n, nm, n8, n9, n10, tot, Z):
  match w:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      given_k(k, tn, b, low, nap, todo, j, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, nm, n8, n9, n10, okO, jO, up, tot, Z, h)

def give_on(+n: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +y0: G.Moved, +tot: Nat, +Z: Nat, s1: Dump(G.dump_one(D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), y0), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, 0n, nm, n8, n9, n10, tot, Z),
  on: @+w:Sk -> Hold(w, ro, 0n, nm, n8, n9, n10, done, tot, Z) -> calm_x(w) -> Dump(G.dump_all(n, D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, 0n, nm, n8, n9, n10, tot, Z)) -> Dump(G.dump_all(1n+n, D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), y0), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, 0n, nm, n8, n9, n10, tot, Z):
  (+w, r) = s1
  (+e, r2) = r
  (h, c2) = r2
  %Equal.sym(G.Moved, G.dump_one(D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), y0), moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold), e) : Dump(G.dump_all(n, D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), _), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, 0n, nm, n8, n9, n10, tot, Z)
  on(w, h, c2)

def gives(n: Nat, +w: Sk, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +tot: Nat, +Z: Nat, h: Hold(w, ro, 0n, nm, n8, n9, n10, done, tot, Z), q: calm_x(w)) -> Dump(G.dump_all(n, D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, 0n, nm, n8, n9, n10, tot, Z):
  match n:
    case 0n:
      (w, ({==}, (h, q)))
    case 1n++n:
      give_on(n, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, nm, n8, n9, n10, moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold), tot, Z, given_x(w, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, nm, n8, n9, n10, okO, jO, up, tot, Z, h), v2 => i => u => gives(n, v2, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, nm, n8, n9, n10, okO, jO, up, tot, Z, i, u))

# The store's offers, in a tick that has them and in one that hasn't.
def calm_when(fire: Bool, w: Sk) -> Data:
  match fire:
    case True{}:
      calm_x(w)
    case False{}:
      Unit

def Dumped(+fire: Bool, +y0: G.Moved, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +tot: Nat, +Z: Nat) -> Data:
  Sigma<&2, &2, Sk, w => M.Both({y0 == moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold) : G.Moved}, M.Both(Hold(w, ro, f, nm, n8, n9, n10, done, tot, Z), calm_when(fire, w)))>

def When(fire: Bool, +f: Nat) -> Data:
  match fire:
    case True{}:
      {f == 0n : Nat}
    case False{}:
      Unit

def count8(w: Sk, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat) -> {G.moved_count(moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)) == 8n : Nat}:
  match w:
    case Sk{+k, +tn, +b, +low, +nap, +todo, +j}:
      {==}

def store(fire: Bool, +w: Sk, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +tot: Nat, +Z: Nat, hf: When(fire, f), h: Hold(w, ro, f, nm, n8, n9, n10, done, tot, Z)) -> Dumped(fire, G.dump(fire, D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, tot, Z):
  match fire:
    case False{}:
      (w, ({==}, (h, Unit{})))
    case True{}:
      +hf = {hf : {f == 0n : Nat}}
      %Equal.sym(Nat, f, 0n, hf) : Dumped(True{}, G.dump(True{}, D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, _, nm, n8, n9, n10, tot, Z)
      %Equal.sym(Nat, G.moved_count(moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), 8n, count8(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)) : Dumped(True{}, G.dump_all(_, D.parts(tm, late, na, nb), t, 0n, B.permute(na, D.sides_a()), moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold)), m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, 0n, nm, n8, n9, n10, tot, Z)
      give_on(7n, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, nm, n8, n9, n10, moved(w, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold), tot, Z, given_x(w, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, nm, n8, n9, n10, okO, jO, up, tot, Z, (%hf : Hold(w, ro, _, nm, n8, n9, n10, done, tot, Z); h)), v2 => i => u => gives(7n, v2, tm, late, na, nb, t, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, nm, n8, n9, n10, okO, jO, up, tot, Z, i, u))
