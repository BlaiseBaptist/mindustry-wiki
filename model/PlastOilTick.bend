import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidGear.bend as Gr
import ./FluidOne.bend as Q0
import ./FluidSums.bend as S
import ./FluidTick.bend as Ft
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastClock.bend as Pc
import ./PlastFeed.bend as Pf
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as Z
import ./PlastOilLoop.bend as Lo
import ./PlastOilMetal.bend as Ma
import ./PlastOilMetalFeed.bend as Mf
import ./PlastOilPods.bend as Po
import ./PlastOilPodsFeed.bend as Pp
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./PlastSums.bend as Sp
import ./PlastTick.bend as Pt
import ./PlastTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the 4x3 of plastanium with its own oil: both inlets are fed, then every
# block that is awake has its turn. Written by explore/plastoil/join/pre.py from tick.src.


# ---- The belt with pods: awake, or empty ----

def pod_flag(r: Q0.Ride, row: S.Row, +k: Nat, +c: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +n1: Nat, +todo: +List<Nat>, +f0: Nat, +f1: Nat, +o1: U32, +v: Nat, +low: U32, turn: U.Turn(5n, todo, Nil{}, Q0.nap1(r, n1), f1),
  rid: Q0.Rides(o1, v, r, row, low), st: S.Stock(k, c, E, h, g, l, a, left, d, row, f0, 1n, 0n)) -> S.Stock(k, c, E, h, g, l, a, left, d, row, f0, f1, 0n):
  match r row:
    case Q0.R0{} S.W0{}:
      S.stock_bare(k, c, E, h, g, l, a, left, d, f0, 1n, f1, 0n, st)
    case Q0.R1{x} S.W1{e}:
      (%Equal.sym(Nat, f1, 1n, Ft.awake_one(5n, todo, f1, turn)) : S.Stock(k, c, E, h, g, l, a, left, d, S.W1{e}, f0, _, 0n); st)
    case Q0.R2{x, y} S.W2{e, i}:
      (%Equal.sym(Nat, f1, 1n, Ft.awake_one(5n, todo, f1, turn)) : S.Stock(k, c, E, h, g, l, a, left, d, S.W2{e, i}, f0, _, 0n); st)
    case Q0.R3{x, y, b} S.W3{e, i, j}:
      (%Equal.sym(Nat, f1, 1n, Ft.awake_one(5n, todo, f1, turn)) : S.Stock(k, c, E, h, g, l, a, left, d, S.W3{e, i, j}, f0, _, 0n); st)
    case Q0.R0{} S.W1{e}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W1{e}, f0, f1, 0n), rid)
    case Q0.R0{} S.W2{e, i}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W2{e, i}, f0, f1, 0n), rid)
    case Q0.R0{} S.W3{e, i, j}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W3{e, i, j}, f0, f1, 0n), rid)
    case Q0.R1{x} S.W0{}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W0{}, f0, f1, 0n), rid)
    case Q0.R1{x} S.W2{e, i}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W2{e, i}, f0, f1, 0n), rid)
    case Q0.R1{x} S.W3{e, i, j}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W3{e, i, j}, f0, f1, 0n), rid)
    case Q0.R2{x, y} S.W0{}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W0{}, f0, f1, 0n), rid)
    case Q0.R2{x, y} S.W1{e}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W1{e}, f0, f1, 0n), rid)
    case Q0.R2{x, y} S.W3{e, i, j}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W3{e, i, j}, f0, f1, 0n), rid)
    case Q0.R3{x, y, b} S.W0{}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W0{}, f0, f1, 0n), rid)
    case Q0.R3{x, y, b} S.W1{e}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W1{e}, f0, f1, 0n), rid)
    case Q0.R3{x, y, b} S.W2{e, i}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W2{e, i}, f0, f1, 0n), rid)


# What is worked off for the day.
def owes_day(t: Bool, +k: Nat, +c: Nat, +base: Nat, +left: Nat, +d: Nat, +x: Nat, +n: Nat, o: Po.owes(t, k, c, base, left, d, n)) -> Po.owes(t, k, c, Nat.add(base, x), left, Nat.add(d, x), n):
  match t:
    case False{}:
      S.paid_day(k, c, base, left, d, x, n, o)
    case True{}:
      S.spent_day(k, base, d, x, n, o)


# ---- From the evening to the next evening ----

def state_of(x: P0.St, q: Q0.St, +z: Z.Brew, +done: +List<Nat>, +la: Nat, +lb: Nat, +now: Nat) -> G.State:
  match x q:
    case P0.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} Q0.St{+qa, +qp, +qt, +qr, +ql, +m1, +m3}:
      G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lb], now, True{}, False{}}

# ha, hb: what is owed of titanium and of pods, unless that inlet is full. r: how the tick ended.
def Evening(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ha: Nat, +hb: Nat, +base: Nat, +was: Nat, +base2: Nat, +was2: Nat, +p2: U32, +now: Nat, +r_: G.After) -> Type:
  &la:Nat -> &lb:Nat -> &x:P0.St -> &y:P0.Gh -> &q:Q0.St -> &c:Q0.Gh -> &done:+List<Nat> -> {r_ == G.After{state_of(x, q, z, done, la, lb, now), K.sold_of(x)} : G.After} &
    Lo.Duo(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, Pt.kept(Nat.is_le(5n, la), ha), la, base, was, Ft.kept(Nat.is_le(5n, lb), hb), lb, base2, was2, p2, x, y, q, c, Nil{}, done)

def closed(x: P0.St, y: P0.Gh, q: Q0.St, c: Q0.Gh, +done: +List<Nat>, +la: Nat, +lb: Nat, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ha: Nat, +hb: Nat, +base: Nat, +was: Nat, +base2: Nat, +was2: Nat, +p2: U32, +now: Nat, good: Lo.Duo(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, Pt.kept(Nat.is_le(5n, la), ha), la, base, was, Ft.kept(Nat.is_le(5n, lb), hb), lb, base2, was2, p2, x, y, q, c, Nil{}, done)) ->
    Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, G.close(G.Pour{[la, lb], Ma.work(z, q, x, Nil{}, done)}, now, False{})):
  match x y q c:
    case P0.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P0.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2} Q0.St{+qa, +qp, +qt, +qr, +ql, +m1, +m3} Q0.Gh{+cl, +cd, +cw, +g0, +g1, +cn}:
      (la, (lb, (P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P0.Gh{left, wait, d, e, eo, f0, f1, f2}, (Q0.St{qa, qp, qt, qr, ql, m1, m3}, (Q0.Gh{cl, cd, cw, g0, g1, cn}, (done, ({==}, good))))))))

def after_turns(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ha: Nat, +hb: Nat, +base: Nat, +was: Nat, +base2: Nat, +was2: Nat, +p2: U32, +now: Nat, +la: Nat, +lb: Nat, +jw: G.Work, ended: Lo.Ended(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, Pt.kept(Nat.is_le(5n, la), ha), la, base, was, Ft.kept(Nat.is_le(5n, lb), hb), lb, base2, was2, p2, jw)) -> Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, G.close(G.Pour{[la, lb], jw}, now, False{})):
  (+x, more1) = ended
  (+y, more2) = more1
  (+q, more3) = more2
  (+c, more4) = more3
  (+done, more5) = more4
  (its, good) = more5
  %Equal.sym(G.Work, jw, Ma.work(z, q, x, Nil{}, done), its) : Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, G.close(G.Pour{[la, lb], _}, now, False{}))
  closed(x, y, q, c, done, la, lb, t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, good)

def fuel_sum(+x: Nat, +f: Nat, +g: Nat, +hx: T.Le(x, 8n), +hf: {f == 1n : Nat}, +hg: {g == 1n : Nat}) -> T.Le(Nat.add(x, Nat.add(f, g)), 36n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{36n}}, [T.Claim{T.V{0n}, T.K{8n}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}], [x, f, g], (hx, (A.le_of_eq(f, 1n, hf), (A.le_of_eq(g, 1n, hg), Unit{}))), {==})

# The facts of the order, one by one.
def turns_of(+todo: +List<Nat>, +c1: Nat, +c2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +c5: Nat, +m3: Nat, +g0: Nat, +g1: Nat, x: V.Eight(todo, Nil{}, c1, c2, n3, f0, f1, f2, c5, m3, g0, g1)) -> M.Both({f0 == 1n : Nat}, M.Both({g0 == 1n : Nat}, M.Both(U.Turn(1n, todo, Nil{}, c1, f1), M.Both(U.Turn(2n, todo, Nil{}, c2, f2), U.Turn(5n, todo, Nil{}, c5, g1))))):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, more))))))) = x
  (Pt.awake_one(0n, todo, f0, h0), (Pt.awake_one(4n, todo, g0, h4), (h1, (h2, h5))))

def after_fit(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ha: Nat, +hb: Nat, +base: Nat, +was: Nat, +base2: Nat, +was2: Nat, +p2: U32, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +qa: Nat, +qp: U32, +qt: Nat, +m3: Nat, +cl: Nat, +cd: Nat, +g0: Nat, +cn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +f1: Nat, +qr: Q0.Ride, +ql: U32, +m1: Nat, +cw: S.Row, +g1: Nat, +todo: +List<Nat>, +gear: P0.Gear(s, o1, gp, v), +geaz: Q0.Gear(s, o2, gq, v2, E, h), +sz: S.Sizes(k2, Z.span(z), E, h), +eight: V.Eight(todo, Nil{}, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1), +rid: P0.Riding(o1, v, r, e), +ridz: Q0.Rides(o2, v2, qr, cw, ql), paid: Sp.Pay(t, w, k, base, left, d, Nat.add(P0.out(u), was), wb, p0, p, 1n), wound: Pc.Wound(t, left, wait, p), leaves: P0.Leaving(o1, v, u, eo, wait, 0n, 0n), made: M.Both(M.Both(Po.Owes(z, k2, base2, cl, cd, cn), Z.Wound(z, cl, qp)), Po.Did(1n, z, p2, qp, was2, cn)), cool: Q0.Cool(w, k2, cd), +la: Nat, +lb: Nat,
  +stw: M.Both(Sp.Stock(k, Pt.kept(Nat.is_le(5n, la), ha), la, a, left, d, P0.len(r), e, 1n, 1n), Pf.Wet(r, la)), stz: S.Stock(k2, Z.span(z), E, h, Ft.kept(Nat.is_le(5n, lb), hb), lb, qa, cl, cd, cw, 1n, 1n, 0n), tu: M.Both({f0 == 1n : Nat}, M.Both({g0 == 1n : Nat}, M.Both(U.Turn(1n, todo, Nil{}, P0.nap1(r, n1), f1), M.Both(U.Turn(2n, todo, Nil{}, P0.nap2(u, n2), f2), U.Turn(5n, todo, Nil{}, Q0.nap1(qr, m1), g1)))))) ->
    Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, G.close(G.Pour{[la, lb], G.run(36n, K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  (+is0, (+iz0, (t1, (t2, t5)))) = tu
  +g = {Pt.kept(Nat.is_le(5n, la), ha) : Nat}
  +gb = {Ft.kept(Nat.is_le(5n, lb), hb) : Nat}
  +sd = {Pt.belt_flags(r, k, g, la, a, left, d, e, n1, todo, f0, f1, is0, t1, T.second(Sp.Stock(k, g, la, a, left, d, P0.len(r), e, 1n, 1n), Pf.Wet(r, la), stw), T.first(Sp.Stock(k, g, la, a, left, d, P0.len(r), e, 1n, 1n), Pf.Wet(r, la), stw)) : M.Both(Sp.Stock(k, g, la, a, left, d, P0.len(r), e, f0, f1), P0.Dry(r, f1, la))}
  +ga = {(eight, ((T.first(Sp.Stock(k, g, la, a, left, d, P0.len(r), e, f0, f1), P0.Dry(r, f1, la), sd), ((%Equal.sym(Nat, f0, 1n, is0) : Sp.Pay(t, w, k, base, left, d, Nat.add(P0.out(u), was), wb, p0, p, _); paid), wound)), ((rid, T.second(Sp.Stock(k, g, la, a, left, d, P0.len(r), e, f0, f1), P0.Dry(r, f1, la), sd)),
        Pt.out_flags(u, o1, v, eo, wait, n2, todo, f0, f2, is0, t2, leaves)))) : Ma.Good(Q0.St{qa, qp, qt, qr, ql, m1, m3}, g0, g1, t, o1, v, k, w, wb, p0, g, la, base, was, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, 0n}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, todo, Nil{})}
  +gz = {(eight, (pod_flag(qr, cw, k2, Z.span(z), E, h, gb, lb, qa, cl, cd, m1, todo, g0, g1, o2, v2, ql, t5, ridz,
          (%Equal.sym(Nat, g0, 1n, iz0) : S.Stock(k2, Z.span(z), E, h, gb, lb, qa, cl, cd, cw, _, 1n, 0n); stz)),
        ((%Equal.sym(Nat, g0, 1n, iz0) : M.Both(M.Both(Po.Owes(z, k2, base2, cl, cd, cn), Z.Wound(z, cl, qp)), Po.Did(_, z, p2, qp, was2, cn)); made), (ridz, cool)))) : Po.Good(P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, 0n}, f0, f1, f2, z, w, o2, v2, k2, E, h, gb, lb, base2, was2, p2, Q0.St{qa, qp, qt, qr, ql, m1, m3}, Q0.Gh{cl, cd, cw, g0, g1, cn}, todo, Nil{})}
  after_turns(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, la, lb, G.run(36n, K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}), Lo.loop(36n, todo, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, 0n}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, Q0.Gh{cl, cd, cw, g0, g1, cn}, t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, g, la, base, was, gb, lb, base2, was2, p2, Nil{}, gear, geaz, sz, (ga, gz),
    fuel_sum(M.len(todo), f0, g0, V.eight_len(todo, Nil{}, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1, eight), is0, iz0)))

def after_cap(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ha: Nat, +hb: Nat, +base: Nat, +was: Nat, +base2: Nat, +was2: Nat, +p2: U32, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +qa: Nat, +qp: U32, +qt: Nat, +m3: Nat, +cl: Nat, +cd: Nat, +g0: Nat, +cn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +f1: Nat, +qr: Q0.Ride, +ql: U32, +m1: Nat, +cw: S.Row, +g1: Nat, +todo: +List<Nat>, +gear: P0.Gear(s, o1, gp, v), +geaz: Q0.Gear(s, o2, gq, v2, E, h), +sz: S.Sizes(k2, Z.span(z), E, h), +eight: V.Eight(todo, Nil{}, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1), +rid: P0.Riding(o1, v, r, e), +ridz: Q0.Rides(o2, v2, qr, cw, ql), paid: Sp.Pay(t, w, k, base, left, d, Nat.add(P0.out(u), was), wb, p0, p, 1n), wound: Pc.Wound(t, left, wait, p), leaves: P0.Leaving(o1, v, u, eo, wait, 0n, 0n), made: M.Both(M.Both(Po.Owes(z, k2, base2, cl, cd, cn), Z.Wound(z, cl, qp)), Po.Did(1n, z, p2, qp, was2, cn)), cool: Q0.Cool(w, k2, cd), +la: Nat, +lb: Nat,
  st: Sp.Stock(k, ha, la, a, left, d, P0.len(r), e, 1n, 1n), wet: Pf.Wet(r, la), stz: S.Stock(k2, Z.span(z), E, h, hb, lb, qa, cl, cd, cw, 1n, 1n, 0n), fit: Pt.Capped(la), fitz: Pt.Capped(lb)) ->
    Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, G.close(G.Pour{[Nat.min(la, 5n), Nat.min(lb, 5n)], G.run(36n, K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  (+la2, both) = fit
  (its, or) = both
  (+lb2, more) = fitz
  (itz, os) = more
  %Equal.sym(Nat, Nat.min(la, 5n), la2, its) : Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, G.close(G.Pour{[_, Nat.min(lb, 5n)], G.run(36n, K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{}))
  %Equal.sym(Nat, Nat.min(lb, 5n), lb2, itz) : Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, G.close(G.Pour{[la2, _], G.run(36n, K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{}))
  after_fit(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, a, p, turn, u, low2, n2, n3, left, wait, d, e, eo, f0, f2, qa, qp, qt, m3, cl, cd, g0, cn, r, low1, n1, f1, qr, ql, m1, cw, g1, todo, gear, geaz, sz, eight, rid, ridz, paid, wound, leaves, made, cool, la2, lb2, Pt.fit_stock(r, k, ha, la, la2, a, left, d, e, wet, st, or), Ft.fit_stock(k2, Z.span(z), E, h, hb, lb, lb2, qa, cl, cd, cw, stz, os), turns_of(todo, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1, eight))

# The same said of the belt with titanium in the two files.
def wet_as(r: P0.Ride, +la: Nat, x: Mf.Wet(r, la)) -> Pf.Wet(r, la):
  match r:
    case P0.R0{}:
      x
    case P0.R1{a}:
      x
    case P0.R2{a, b}:
      x
    case P0.R3{a, b, c}:
      x

# The second inlet was fed: f, after the first.
def after_pods(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ha: Nat, +hb: Nat, +base: Nat, +was: Nat, +base2: Nat, +was2: Nat, +p2: U32, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +qa: Nat, +qp: U32, +qt: Nat, +m3: Nat, +cl: Nat, +cd: Nat, +g0: Nat, +cn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +f1: Nat, +qro: Q0.Ride, +qlo: U32, +mo: Nat, +todo0: +List<Nat>, +f: G.Fill, +gear: P0.Gear(s, o1, gp, v), +geaz: Q0.Gear(s, o2, gq, v2, E, h), +sz: S.Sizes(k2, Z.span(z), E, h), +rid: P0.Riding(o1, v, r, e), paid: Sp.Pay(t, w, k, base, left, d, Nat.add(P0.out(u), was), wb, p0, p, 1n), wound: Pc.Wound(t, left, wait, p), leaves: P0.Leaving(o1, v, u, eo, wait, 0n, 0n), made: M.Both(M.Both(Po.Owes(z, k2, base2, cl, cd, cn), Z.Wound(z, cl, qp)), Po.Did(1n, z, p2, qp, was2, cn)), cool: Q0.Cool(w, k2, cd), +la: Nat,
  st: Sp.Stock(k, ha, la, a, left, d, P0.len(r), e, 1n, 1n), wet: Pf.Wet(r, la), poured: Pp.Poured(t, o, f3, al, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, 0n}, f0, f1, f2, z, ws, fi, be, tt, w, s, fz, az, o2, gq, v2, k2, E, h, qa, qp, qt, m3, cl, cd, g0, hb, f)) -> Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, G.close(G.ran(K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, G.absorb(G.capped(1n, f), G.Pour{[Nat.min(la, 5n)], G.Work{K.cells(z, Q0.St{qa, qp, qt, qro, qlo, mo, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo0, 0n, False{}, False{}}})), now, False{})):
  (+lb, q1) = poured
  (+ct, q2) = q1
  (+qr, q3) = q2
  (+cw, q4) = q3
  (+ql, q5) = q4
  (+m1, q6) = q5
  (+todo, q7) = q6
  (+g1, q8) = q7
  (its, both) = q8
  (three, (stz, (ridz, wt))) = both
  %Equal.sym(G.Fill, f, G.Fill{lb, ct, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}}, its) : Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, G.close(G.ran(K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, G.absorb(G.capped(1n, _), G.Pour{[Nat.min(la, 5n)], G.Work{K.cells(z, Q0.St{qa, qp, qt, qro, qlo, mo, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo0, 0n, False{}, False{}}})), now, False{}))
  after_cap(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, a, p, turn, u, low2, n2, n3, left, wait, d, e, eo, f0, f2, qa, qp, qt, m3, cl, cd, g0, cn, r, low1, n1, f1, qr, ql, m1, cw, g1, todo, gear, geaz, sz, three, rid, ridz, paid, wound, leaves, made, cool, la, lb, st, wet, S.stock_settle(k2, Z.span(z), E, h, hb, lb, qa, cl, cd, cw, 1n, sz, wt, stz), Pt.cap_at(la), Pt.cap_at(lb))

# The first inlet was fed: f. Then comes the second.
def after_metal(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ha: Nat, +hb: Nat, +base: Nat, +was: Nat, +base2: Nat, +was2: Nat, +p2: U32, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +qa: Nat, +qp: U32, +qt: Nat, +m3: Nat, +cl: Nat, +cd: Nat, +g0: Nat, +cn: Nat, +ro: P0.Ride, +wo: U32, +no: Nat, +qr: Q0.Ride, +ql: U32, +m1: Nat, +cw: S.Row, +g1: Nat, +todo0: +List<Nat>, +lz: Nat, +f: G.Fill, +gear: P0.Gear(s, o1, gp, v), +geaz: Q0.Gear(s, o2, gq, v2, E, h), +sz: S.Sizes(k2, Z.span(z), E, h), +ridz: Q0.Rides(o2, v2, qr, cw, ql), paid: Sp.Pay(t, w, k, base, left, d, Nat.add(P0.out(u), was), wb, p0, p, 1n), wound: Pc.Wound(t, left, wait, p), leaves: P0.Leaving(o1, v, u, eo, wait, 0n, 0n), made: M.Both(M.Both(Po.Owes(z, k2, base2, cl, cd, cn), Z.Wound(z, cl, qp)), Po.Did(1n, z, p2, qp, was2, cn)), cool: Q0.Cool(w, k2, cd),
  +stz: S.Stock(k2, Z.span(z), E, h, hb, lz, qa, cl, cd, cw, 1n, 1n, 1n), poured: Mf.Poured(z, ws, fz, az, Q0.St{qa, qp, qt, qr, ql, m1, m3}, g0, g1, t, o, B.Tick{fi, be, tt, w}, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, ha, f)) -> Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, G.close(G.ran(K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, G.absorb(G.capped(1n, G.fill.go(6n, K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.Fill{lz, 0n, G.work_of(G.absorb(G.capped(1n, f), G.Pour{Nil{}, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, ro, wo, no, u, low2, n2, n3), Nil{}, todo0, 0n, False{}, False{}}}))})), G.absorb(G.capped(1n, f), G.Pour{Nil{}, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, ro, wo, no, u, low2, n2, n3), Nil{}, todo0, 0n, False{}, False{}}}))), now, False{})):
  (+la, q1) = poured
  (+ct, q2) = q1
  (+r, q3) = q2
  (+low1, q4) = q3
  (+n1, q5) = q4
  (+todo, q6) = q5
  (+f1, q7) = q6
  (its, both) = q7
  (five, (st, (rid, wet))) = both
  %Equal.sym(G.Fill, f, G.Fill{la, ct, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}}, its) : Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, G.close(G.ran(K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, G.absorb(G.capped(1n, G.fill.go(6n, K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.Fill{lz, 0n, G.work_of(G.absorb(G.capped(1n, _), G.Pour{Nil{}, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, ro, wo, no, u, low2, n2, n3), Nil{}, todo0, 0n, False{}, False{}}}))})), G.absorb(G.capped(1n, _), G.Pour{Nil{}, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, ro, wo, no, u, low2, n2, n3), Nil{}, todo0, 0n, False{}, False{}}}))), now, False{}))
  after_pods(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, ha, hb, base, was, base2, was2, p2, now, a, p, turn, u, low2, n2, n3, left, wait, d, e, eo, f0, f2, qa, qp, qt, m3, cl, cd, g0, cn, r, low1, n1, f1, qr, ql, m1, todo, G.fill.go(6n, K.parts(t, z, o, ws, s, f3, al, fz, az), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.Fill{lz, 0n, G.Work{K.cellz(P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, 0n}, z, qa, qp, qt, qr, ql, m1, m3), Nil{}, todo, 0n, False{}, False{}}}), gear, geaz, sz, rid, paid, wound, leaves, made, cool, la, st, wet_as(r, la, wet),
    Pp.fills(t, o, f3, al, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, 0n}, f0, f1, f2, z, ws, fi, be, tt, w, s, fz, az, o2, gq, v2, k2, E, h, qa, qp, qt, m3, cl, cd, g0, hb, qr, ql, m1, todo, lz, cw, g1, geaz, sz, five, ridz, stz))

# ---- The tick ----


def none_f0(+done: +List<Nat>, +c1: Nat, +c2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +c5: Nat, +m3: Nat, +g0: Nat, +g1: Nat, x: V.Eight(Nil{}, done, c1, c2, n3, f0, f1, f2, c5, m3, g0, g1)) -> {0n == f0 : Nat}:
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, more))))))) = x
  Pt.none_left(0n, done, 0n, f0, h0)

def none_f1(+done: +List<Nat>, +c1: Nat, +c2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +c5: Nat, +m3: Nat, +g0: Nat, +g1: Nat, x: V.Eight(Nil{}, done, c1, c2, n3, f0, f1, f2, c5, m3, g0, g1)) -> {0n == f1 : Nat}:
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, more))))))) = x
  Pt.none_left(1n, done, c1, f1, h1)

def none_f2(+done: +List<Nat>, +c1: Nat, +c2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +c5: Nat, +m3: Nat, +g0: Nat, +g1: Nat, x: V.Eight(Nil{}, done, c1, c2, n3, f0, f1, f2, c5, m3, g0, g1)) -> {0n == f2 : Nat}:
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, more))))))) = x
  Pt.none_left(2n, done, c2, f2, h2)

def none_g(+done: +List<Nat>, +c1: Nat, +c2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +c5: Nat, +m3: Nat, +g0: Nat, +g1: Nat, x: V.Eight(Nil{}, done, c1, c2, n3, f0, f1, f2, c5, m3, g0, g1)) -> M.Both({0n == g0 : Nat}, {0n == g1 : Nat}):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, more))))))) = x
  (Pt.none_left(4n, done, 0n, g0, h4), Pt.none_left(5n, done, c5, g1, h5))

# ga, gb: what is owed before the tick, ha, hb: after it, unless that inlet is full then. x, xz: what the
# tick asks for. Before the tick the press had done cn for base2; after it, it counts from there.
law tick_ok:
  for +b: Bool
  for +bz: Bool
  for +clock: Nat
  for +warm: Bool
  for +gauge: Nat
  for +t: M.Timing
  for +z: Z.Brew
  for +o: Fo.Three
  for +ws: +List<B.Way>
  for +s: U32
  for +f3: Maybe<&2, Nat>
  for +al: Bool
  for +fz: Maybe<&2, Nat>
  for +az: Bool
  for +o1: U32
  for +gp: U32
  for +v: Nat
  for +k: Nat
  for +o2: U32
  for +gq: U32
  for +v2: Nat
  for +k2: Nat
  for +E: Nat
  for +h: Nat
  for +wb: Nat
  for +p0: U32
  for +wm: Bool
  for +g: Nat
  for +ha: Nat
  for +x: Nat
  for +la: Nat
  for +base: Nat
  for +was: Nat
  for +gb: Nat
  for +hb: Nat
  for +xz: Nat
  for +lz: Nat
  for +base2: Nat
  for +a: Nat
  for +p: U32
  for +turn: Nat
  for +r: P0.Ride
  for +low1: U32
  for +n1: Nat
  for +u: P0.Out
  for +low2: U32
  for +n2: Nat
  for +n3: Nat
  for +sold: Nat
  for +left: Nat
  for +wait: Nat
  for +d: Nat
  for +e: Nat
  for +eo: Nat
  for +f0: Nat
  for +f1: Nat
  for +f2: Nat
  for +qa: Nat
  for +qp: U32
  for +qt: Nat
  for +qr: Q0.Ride
  for +ql: U32
  for +m1: Nat
  for +m3: Nat
  for +cl: Nat
  for +cd: Nat
  for +cw: S.Row
  for +g0: Nat
  for +g1: Nat
  for +cn: Nat
  for +done: +List<Nat>
  for +gear: P0.Gear(s, o1, gp, v)
  for +geaz: Q0.Gear(s, o2, gq, v2, E, h)
  for +sz: S.Sizes(k2, Z.span(z), E, h)
  for +hx: T.Le(x, Nat.mul(1n, k))
  for +hg: T.Le(g, Nat.mul(30n, k))
  for +owe: Sp.Owing(M.ones(b), k, x, g, ha)
  for +ice: Sp.Chill(warm, k, Nat.add(d, x))
  for +good: Ma.Good(Q0.St{qa, qp, qt, qr, ql, m1, m3}, g0, g1, t, o1, v, k, wm, wb, p0, g, la, base, was, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, Nil{}, done)
  for +hxz: T.Le(xz, Nat.mul(1n, k2))
  for +hgz: T.Le(gb, Nat.mul(1n, Nat.mul(Z.span(z), k2)))
  for +owz: S.Owing(M.ones(bz), k2, Z.span(z), xz, gb, hb)
  for +stz: S.Stock(k2, Z.span(z), E, h, gb, lz, qa, cl, cd, cw, g0, g1, 0n)
  for +owes: Po.Owes(z, k2, base2, cl, cd, cn)
  for +woundz: Z.Wound(z, cl, qp)
  for +ridz: Q0.Rides(o2, v2, qr, cw, ql)
  for +cool: Q0.Cool(warm, k2, Nat.add(cd, xz))
  Evening(t, z, o, ws, s, f3, al, fz, az, B.fire_of(B.tick_of(B.later(clock), warm)), B.beat_of(B.tick_of(B.later(clock), warm)), B.tock_of(B.tick_of(B.later(clock), warm)), warm, o1, gp, v, k, Nat.add(Pc.worked(p0, p), wb), p, o2, gq, v2, k2, E, h, ha, hb, Nat.add(base, x), Nat.add(sold, was), Nat.add(base2, xz), cn, qp, B.later(clock), G.tick(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}}))

def tick_ok(b, bz, clock, warm, gauge, t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, wb, p0, wm, g, ha, x, la, base, was, gb, hb, xz, lz, base2, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, qa, qp, qt, qr, ql, m1, m3, cl, cd, cw, g0, g1, cn, done, gear, geaz, sz, hx, hg, owe, ice, good, hxz, hgz, owz, stz, owes, woundz, ridz, cool):
  (eight_, ((st, (paid, wound)), ((rid, dry), leaves))) = good
  +eight = {eight_ : V.Eight(Nil{}, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1)}
  +z0 = {none_f0(done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1, eight) : {0n == f0 : Nat}}
  after_metal(t, z, o, ws, s, f3, al, fz, az, B.fire_of(B.tick_of(B.later(clock), warm)), B.beat_of(B.tick_of(B.later(clock), warm)), B.tock_of(B.tick_of(B.later(clock), warm)), warm, o1, gp, v, k, Nat.add(Pc.worked(p0, p), wb), p, o2, gq, v2, k2, E, h, ha, hb, Nat.add(base, x), Nat.add(sold, was), Nat.add(base2, xz), cn, qp, B.later(clock), a, p, turn, u, low2, n2, n3, left, wait, Nat.add(d, x), e, eo, L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 2n), qa, qp, qt, m3, cl, Nat.add(cd, xz), L.count(List.reverse.go(&2, Nat, done, Nil{}), 4n), cn, r, low1, n1, qr, ql, m1, cw, L.count(List.reverse.go(&2, Nat, done, Nil{}), 5n), List.reverse.go(&2, Nat, done, Nil{}), Nat.add(M.ones(bz), lz),
    G.fill.go(6n, K.parts(t, z, o, ws, s, f3, al, fz, az), B.tick_of(B.later(clock), warm), Some{1n}, Game.South{}, 6n, 1n, 0n, G.Fill{Nat.add(M.ones(b), la), 0n, G.Work{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}}),
    gear, geaz, sz, ridz,
    Sp.pay_day(t, wm, warm, k, base, left, d, x, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, ice, (%Equal.sym(Nat, 0n, f0, z0) : Sp.Pay(t, wm, k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, _); paid)), wound, Pt.idle_out(u, o1, v, eo, wait, f0, f2, z0, none_f2(done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1, eight), leaves),
    ((owes_day(Z.by_tick(z), k2, Z.span(z), base2, cl, cd, xz, cn, owes), woundz), ({==}, {==})), cool,
    S.stock_day(bz, k2, Z.span(z), E, h, gb, lz, qa, cl, cd, cw, hb, xz, sz, hxz, hgz, owz, Ft.idle_stock(k2, Z.span(z), E, h, gb, lz, qa, cl, cd, cw, g0, g1, none_g(done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1, eight), stz)),
    Mf.fills(z, ws, fz, az, Q0.St{qa, qp, qt, qr, ql, m1, m3}, L.count(List.reverse.go(&2, Nat, done, Nil{}), 4n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 5n), t, o, B.Tick{B.fire_of(B.tick_of(B.later(clock), warm)), B.beat_of(B.tick_of(B.later(clock), warm)), B.tock_of(B.tick_of(B.later(clock), warm)), warm}, s, f3, al, o1, gp, v, k, Nat.add(Pc.worked(p0, p), wb), p, a, p, turn, u, low2, n2, n3, left, Nat.add(d, x), e, L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 2n), ha, r, low1, n1, List.reverse.go(&2, Nat, done, Nil{}), Nat.add(M.ones(b), la), L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n), gear,
      V.eight_again(done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1, eight),
      Sp.stock_day(b, k, g, ha, x, la, a, left, d, P0.len(r), e, hx, hg, owe, Pt.idle_stock(k, g, la, a, left, d, P0.len(r), e, f0, f1, z0, none_f1(done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1, eight), st)), rid))
