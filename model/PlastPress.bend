import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastBalance.bend as Bl
import ./PlastCash.bend as Ca
import ./PlastClock.bend as C
import ./PlastHeld.bend as H
import ./PlastOne.bend as P
import ./PlastPair.bend as Q
import ./PlastRow.bend as R
import ./PlastSums.bend as S
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./Timing.bend as T
import ./PlastDuo.bend as W
import ./PlastSeat.bend as V

# A compressor's turn in the 4x3 for two plastanium compressors: a tick of its craft, then
# what it hands out. Written by explore/plast/proof/pre.py from press.src.

# ---- After its turn ----

def Goal(b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +mm: Nat, +w: G.Work) -> Type:
  match b:
    case False{}:
      W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, w)
    case True{}:
      W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, qe, q, mm, w)


def core_swap(+t: M.Timing, +warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +a: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +n: Nat, +made: Nat, +made2: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, +le: T.Le(made, made2),
  h: W.Core(t, warm, k, g, l, base, was, ws, q, qe, a, m, p, tn, ae, me, pe, te, n, made, la, wa, lb, wb, d, i, f0, f1)) -> W.Core(t, warm, k, g, l, base, was, ws, qe, q, ae, me, pe, te, a, m, p, tn, n, made2, lb, wb, la, wa, d, i, f1, f0):
  (bal, ((wo1, wo2), (ice, pay))) = h
  (Bl.swap(k, g, l, a, ae, la, lb, n, d, i, f0, f1, bal), ((wo2, wo1), (ice, Ca.pay_swap(t, k, base, la, lb, d, made2, ws, q, p, f0, qe, pe, f1, Ca.pay_count(t, k, base, la, lb, d, made, ws, q, p, f0, qe, pe, f1, made2, le, pay)))))

def made_swap(+n: Nat, +m: Nat, +me: Nat, +s: Nat) -> T.Le(Nat.add(n, Nat.add(Nat.add(m, me), s)), Nat.add(n, Nat.add(Nat.add(me, m), s))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.V{1n}}, T.V{3n}}}}, [], [n, m, me, s], Unit{}, {==})

def fuel_swap(+n: Nat, +f1: Nat, +mm: Nat, +h: W.Fuel(n, 0n, f1, mm)) -> W.Fuel(n, Nat.mul(2n, f1), 0n, mm):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Times{2n, T.K{0n}}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.Times{2n, T.V{1n}}}, T.V{2n}}], [n, f1, mm], (h, Unit{}), {==})

def homes(b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +ao: Nat, +mo: Nat, +po: U32, +to: Nat, +a: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +core: W.Core(t, B.warm_of(tk), k, g, l, base, was, ws, q, qe, a, m, p, tn, ae, me, pe, te, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), la, wa, lb, wb, d, i, 0n, f1), +ins: W.Inward(o1, v5, r, low5, i, e5, f5),
  +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 0n, me, f1), +slack: H.Slack(z, wa, wb, 0n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 0n, f1, mm)) -> Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.Moved{Q.oven(a, m, p, tn), G.Work{V.duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}})):
  match b:
    case False{}:
      (W.St{a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold}, (W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, 0n, f1, f5, f6, h7, f8}, (rest, (0n <> done, ({==}, ((all, (core, (ins, ((held, slack), belt)))), fuel))))))
    case True{}:
      (W.St{ae, me, pe, te, a, m, p, tn, r, low5, n5, u, low6, n6, n7, sold}, (W.Gh{lb, wb, la, wa, d, i, e5, c, z, ready, e6, f1, 0n, f5, f6, h7, f8}, (rest, (1n <> done, ({==}, ((all, (core_swap(t, B.warm_of(tk), k, g, l, base, was, ws, q, qe, a, m, p, tn, ae, me, pe, te, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), Nat.add(P.len(u), Nat.add(Nat.add(me, m), Nat.add(sold, was))), la, wa, lb, wb, d, i, 0n, f1, made_swap(P.len(u), m, me, Nat.add(sold, was)), core),
        (ins, ((H.held_swap(ready, c, z, j, m, 0n, me, f1, held), H.slack_swap(z, wa, wb, 0n, f1, slack)), belt)))), fuel_swap(M.len(rest), f1, mm, fuel)))))))

# ---- What it hands out ----

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}


def handed_sum(+n: Nat, +n2: Nat, +m: Nat, +me: Nat, +s: Nat, +le: T.Le(Nat.add(1n, n), n2)) -> T.Le(Nat.add(n, Nat.add(Nat.add(1n+m, me), s)), Nat.add(n2, Nat.add(Nat.add(m, me), s))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.V{3n}}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [n, m, me, s, n2], (le, Unit{}), {==})

def core_count(+t: M.Timing, +warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +a: Nat, +m: Nat, +p: U32, +tn: Nat, +m2: Nat, +tn2: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +n: Nat, +made: Nat, +made2: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, +le: T.Le(made, made2),
  h: W.Core(t, warm, k, g, l, base, was, ws, q, qe, a, m, p, tn, ae, me, pe, te, n, made, la, wa, lb, wb, d, i, f0, f1)) -> W.Core(t, warm, k, g, l, base, was, ws, q, qe, a, m2, p, tn2, ae, me, pe, te, n, made2, la, wa, lb, wb, d, i, f0, f1):
  (bal, (wos, (ice, pay))) = h
  (bal, (wos, (ice, Ca.pay_count(t, k, base, la, lb, d, made, ws, q, p, f0, qe, pe, f1, made2, le, pay))))

def sends(c1: Bool, +b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +ao: Nat, +mo: Nat, +po: U32, +to: Nat, +a: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +core: W.Core(t, B.warm_of(tk), k, g, l, base, was, ws, q, qe, a, 1n+m, p, tn, ae, me, pe, te, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(1n+m, me), Nat.add(sold, was))), la, wa, lb, wb, d, i, 0n, f1), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +held: H.Held(Nat.add(1n+m, me), ready, c, z, j, 1n+m, 1n, me, f1), +slack: H.Slack(z, wa, wb, 0n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 1n, f1, mm), +slow: W.Slow(s6, o1, gp, v6), +ec: {Q.lets_in(u, U32.is_le(M.gap(), low6)) == c1 : Bool}) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dumped(Q.sent_if(c1, V.order(b, oa, ob), G.Work{V.duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}), P.press(), [a, 1n+m], p, tn, G.Work{V.duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))):
  match c1:
    case True{}:
      +both = {V.wakes(u, R.nap_of(r, n5), R.nap_of(u, n6), n7, V.sel(b, 0n, f1), V.sel(b, f1, 0n), f5, f6, h7, f8, rest, Q.who(b) <> done, all) : M.Both(U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(R.more(u, 0), 0n), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n), h7, f8], M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), Q.who(b) <> done), T.Le(f6, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n)))}
      +more = {T.second(U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(R.more(u, 0), 0n), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n), h7, f8], M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), Q.who(b) <> done), T.Le(f6, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n)), both) : T.Le(f6, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n))}
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_zero(m)) : Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.Moved{G.Craft{P.press(), [a, _], p, Q.next_turn(V.order(b, oa, ob))}, G.Work{V.duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}}))
      homes(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, ao, mo, po, to, a, m, p, Q.next_turn(V.order(b, oa, ob)), ae, me, pe, te, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7, sold, la, wa, lb, wb, d, i, e5, Nat.add(12n, c), z, False{}, W.add_due(e6, W.new_due(12n, 29n, D.rear(e6))), f1, f5, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n), h7, f8, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), done, mm,
        T.first(U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(R.more(u, 0), 0n), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n), h7, f8], M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), Q.who(b) <> done), T.Le(f6, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n)), both),
        core_count(t, B.warm_of(tk), k, g, l, base, was, ws, q, qe, a, 1n+m, p, tn, m, Q.next_turn(V.order(b, oa, ob)), ae, me, pe, te, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(1n+m, me), Nat.add(sold, was))), Nat.add(P.len(R.more(u, 0)), Nat.add(Nat.add(m, me), Nat.add(sold, was))), la, wa, lb, wb, d, i, 0n, f1,
          handed_sum(P.len(u), P.len(R.more(u, 0)), m, me, Nat.add(sold, was), V.len_more(u, U32.is_le(M.gap(), low6), ec)), core),
        ins, H.hands(Nat.add(m, me), ready, c, z, j, 1n+m, 1n, me, f1, m, 0n, held), slack, V.belt_lays(o1, gp, v6, s6, u, low6, c, ready, e6, f6, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n), slow, more, ec, belt),
        V.fuel_wake(M.len(rest), M.len(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest)), 0n, f1, mm, O.len_woke(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), fuel))
    case False{}:
      +both = {V.refused(Nat.add(1n+m, me), ready, o1, gp, v6, s6, u, low6, c, e6, f6, z, j, 1n+m, 1n, me, f1, slow, ec, held, belt) : M.Both(H.Held(Nat.add(1n+m, me), False{}, c, z, j, 1n+m, 1n, me, f1), W.Belt6(o1, v6, u, low6, c, False{}, e6, f6))}
      homes(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, ao, mo, po, to, a, 1n+m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, False{}, e6, f1, f5, f6, h7, f8, rest, done, mm, all, core, ins,
        H.held_off(Nat.add(1n+m, me), c, z, j, 1n+m, 1n, me, f1, 0n, T.first(H.Held(Nat.add(1n+m, me), False{}, c, z, j, 1n+m, 1n, me, f1), W.Belt6(o1, v6, u, low6, c, False{}, e6, f6), both)), slack,
        T.second(H.Held(Nat.add(1n+m, me), False{}, c, z, j, 1n+m, 1n, me, f1), W.Belt6(o1, v6, u, low6, c, False{}, e6, f6), both), V.fuel_less(M.len(rest), 0n, f1, mm, fuel))

def fires(m: Nat, +b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +ao: Nat, +mo: Nat, +po: U32, +to: Nat, +a: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +core: W.Core(t, B.warm_of(tk), k, g, l, base, was, ws, q, qe, a, m, p, tn, ae, me, pe, te, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), la, wa, lb, wb, d, i, 0n, f1), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +slack: H.Slack(z, wa, wb, 0n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 1n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1), +slow: W.Slow(s6, o1, gp, v6)) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(True{}, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Moved{Q.oven(a, m, p, tn), G.Work{V.duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}}))):
  match m:
    case 0n:
      homes(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, ao, mo, po, to, a, 0n, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, core, ins, H.held_bare(me, ready, c, z, j, 1n, me, f1, 0n, held), slack, belt, V.fuel_less(M.len(rest), 0n, f1, mm, fuel))
    case 1n++m:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), tn, G.only(1n, None{}), G.Work{V.duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), Q.sent_if(Q.lets_in(u, U32.is_le(M.gap(), low6)), V.order(b, oa, ob), G.Work{V.duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}), V.unloads(b, t, oa, ob, tk, s5, s6, f7, al, ao, mo, po, to, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, tn, rest, done)) :
        Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dumped(_, P.press(), [a, 1n+m], p, tn, G.Work{V.duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})))
      sends(Q.lets_in(u, U32.is_le(M.gap(), low6)), b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, ao, mo, po, to, a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, core, ins, held, slack, belt, fuel, slow, {==})

def dumps(j0: Nat, +b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +ao: Nat, +mo: Nat, +po: U32, +to: Nat, +a: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j0, 0n) : Bool}, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +core: W.Core(t, B.warm_of(tk), k, g, l, base, was, ws, q, qe, a, m, p, tn, ae, me, pe, te, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), la, wa, lb, wb, d, i, 0n, f1), +ins: W.Inward(o1, v5, r, low5, i, e5, f5),
  +slack: H.Slack(z, wa, wb, 0n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 1n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j0, m, 1n, me, f1), +slow: W.Slow(s6, o1, gp, v6)) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j0, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Moved{Q.oven(a, m, p, tn), G.Work{V.duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}}))):
  match j0:
    case 0n:
      %Equal.sym(Bool, B.fire_of(tk), True{}, fj) : Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, 0n, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(_, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Moved{Q.oven(a, m, p, tn), G.Work{V.duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}})))
      fires(m, b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, 0n, g, l, base, was, ws, q, qe, ao, mo, po, to, a, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, core, ins, slack, belt, fuel, held, slow)
    case 1n++x:
      %Equal.sym(Bool, B.fire_of(tk), False{}, fj) : Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, 1n+x, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(_, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Moved{Q.oven(a, m, p, tn), G.Work{V.duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}})))
      homes(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, 1n+x, g, l, base, was, ws, q, qe, ao, mo, po, to, a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, core, ins, H.held_later(Nat.add(m, me), ready, c, z, x, m, 1n, me, f1, 0n, held), slack, belt, V.fuel_less(M.len(rest), 0n, f1, mm, fuel))

# ---- A craft in work ----



def worked_less(+k: Nat, +a: Nat, +c2: Nat) -> T.Le(Nat.add(Nat.mul(30n, Nat.mul(a, k)), Nat.mul(1n+c2, k)), Nat.add(Nat.add(Nat.mul(30n, Nat.mul(a, k)), Nat.mul(c2, k)), Nat.mul(1n, k))):
  T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.V{2n}}, T.Times{1n, T.V{1n}}}}, [], [Nat.mul(a, k), k, Nat.mul(c2, k)], Unit{}, {==})

def late_less(+k: Nat, +a: Nat, +la: Nat) -> T.Le(Nat.add(Nat.mul(30n, Nat.mul(a, k)), Nat.mul(la, k)), Nat.add(Nat.add(Nat.mul(30n, Nat.mul(a, k)), Nat.mul(la, k)), Nat.mul(1n, k))):
  T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Times{1n, T.V{2n}}}}, [], [Nat.mul(a, k), Nat.mul(la, k), k], Unit{}, {==})

def over_less(+k: Nat, +b2: Nat) -> T.Le(Nat.add(Nat.mul(30n, Nat.mul(2n+b2, k)), Nat.mul(1n, k)), Nat.add(Nat.add(Nat.mul(30n, Nat.mul(b2, k)), Nat.mul(60n, k)), Nat.mul(1n, k))):
  T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.V{1n}}}}, T.Times{1n, T.V{0n}}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{60n, T.V{0n}}}, T.Times{1n, T.V{0n}}}}, [], [k, Nat.mul(b2, k)], Unit{}, {==})

def sure_less(+b2: Nat, +c: Nat, h: Bl.Sure(2n+b2, 2n+c)) -> Bl.Sure(2n+b2, 1n+c):
  (rest, ((one, most), ten)) = h
  (Unit{}, ((A.zero_le(c), A.le_trans(1n+c, 2n+c, 60n, A.le_succ(1n+c), most)), ten))

def sure_new(+b2: Nat, +la: Nat, h: Bl.Sure(2n+b2, la)) -> Bl.Sure(b2, 60n):
  (rest, ((one, most), ten)) = h
  (S.rest_new(b2), (({==}, {==}), A.le_trans(b2, 2n+b2, 10n, A.le_trans(b2, 1n+b2, 2n+b2, A.le_succ(b2), A.le_succ(1n+b2)), ten)))

def sure_none(+b2: Nat, h: Bl.Sure(b2, 0n)) -> Empty:
  (rest, ((one, most), ten)) = h
  M.clash(one)

def sure_of(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +ae: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, h: Bl.Bal(k, g, l, a, ae, la, lb, n, d, i, f0, f1)) -> Bl.Sure(a, la):
  ((sa, sb), more) = h
  sa

# Cold or not, after its work less is behind.
def ice_less(warm: Bool, +k: Nat, +d: Nat, +on: {warm == True{} : Bool}, h: W.Chill(warm, k, d), +y: Nat) -> W.Chill(warm, k, y):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      Empty.absurd(W.Chill(False{}, k, y), A.false_true(on))

# What a tick of work leaves: c2 ticks of the craft, and the balance with it.
def goes_on_by(+b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +a: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +slack: H.Slack(z, wa, wb, 1n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 2n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +slow: W.Slow(s6, o1, gp, v6), +ice: W.Chill(B.warm_of(tk), k, d), +woe: C.Wound(t, lb, wb, pe), +on: {B.warm_of(tk) == True{} : Bool}, +c2: Nat, did: Bl.Worked(k, g, l, a, ae, c2, lb, P.len(r), d, i, f1), paid: @+y:Nat -> @+less:T.Le(d, Nat.add(y, Nat.mul(1n, k))) -> Ca.Pay(t, k, base, c2, lb, y, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, C.cut(C.stepped(t, p)), 0n, qe, pe, f1), +wound: C.Wound(t, c2, A.pred(wa), C.cut(C.stepped(t, p)))) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Moved{G.Craft{P.press(), [a, m], C.cut(C.stepped(t, p)), tn}, G.Work{V.duo(b, a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}}))):
  (+y, both) = did
  (+less, bal) = both
  dumps(j, b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, g, l, base, was, ws, q, qe, a, m, p, tn, a, m, C.cut(C.stepped(t, p)), tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, c2, A.pred(wa), lb, wb, y, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, fj, all,
    (bal, ((wound, woe), (ice_less(B.warm_of(tk), k, d, on, ice, y), paid(y, less)))), ins, H.slack_on(wa, z, wb, f1, slack), belt, V.fuel_less(M.len(rest), 1n, f1, mm, fuel), held, slow)

def goes_on(la: Nat, +b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +b2: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +slack: H.Slack(z, wa, wb, 1n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 2n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +slow: W.Slow(s6, o1, gp, v6), +ice: W.Chill(B.warm_of(tk), k, d), +woe: C.Wound(t, lb, wb, pe), +yes: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +on: {B.warm_of(tk) == True{} : Bool}, +bal: Bl.Bal(k, g, l, 2n+b2, ae, la, lb, P.len(r), d, i, 1n, f1), +paid: Ca.Pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, 1n, qe, pe, f1), +wound: C.Wound(t, la, wa, p)) -> Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Moved{G.Craft{P.press(), [2n+b2, m], C.cut(C.stepped(t, p)), tn}, G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}}))):
  match la:
    case 0n:
      Empty.absurd(Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Moved{G.Craft{P.press(), [2n+b2, m], C.cut(C.stepped(t, p)), tn}, G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}}))), sure_none(2n+b2, sure_of(k, g, l, 2n+b2, ae, 0n, lb, P.len(r), d, i, 1n, f1, bal)))
    case 1n:
      +both = {C.wound_on(t, 1n, wa, p, wound, yes) : M.Both({t == M.Float{} : M.Timing}, C.Wound(t, 1n, A.pred(wa), C.cut(C.stepped(t, p))))}
      +its = {T.first({t == M.Float{} : M.Timing}, C.Wound(t, 1n, A.pred(wa), C.cut(C.stepped(t, p))), both) : {t == M.Float{} : M.Timing}}
      goes_on_by(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, 1n, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, ins, slack, belt, fuel, held, fj, slow, ice, woe, on, 1n,
        Bl.works(k, g, l, 2n+b2, ae, 1n, lb, P.len(r), d, i, f1, 2n+b2, 1n, late_less(k, 2n+b2, 1n), sure_of(k, g, l, 2n+b2, ae, 1n, lb, P.len(r), d, i, 1n, f1, bal), bal),
        +y => +less => Ca.pay_late(t, k, base, 1n, lb, d, y, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, qe, pe, f1, less, yes, its, paid),
        T.second({t == M.Float{} : M.Timing}, C.Wound(t, 1n, A.pred(wa), C.cut(C.stepped(t, p))), both))
    case 2n++x:
      goes_on_by(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, 2n+x, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, ins, slack, belt, fuel, held, fj, slow, ice, woe, on, 1n+x,
        Bl.works(k, g, l, 2n+b2, ae, 2n+x, lb, P.len(r), d, i, f1, 2n+b2, 1n+x, worked_less(k, 2n+b2, 1n+x), sure_less(b2, x, sure_of(k, g, l, 2n+b2, ae, 2n+x, lb, P.len(r), d, i, 1n, f1, bal)), bal),
        +y => +less => Ca.pay_work(t, k, base, 1n+x, lb, d, y, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, qe, pe, f1, less, yes, paid),
        C.wound_on(t, 2n+x, wa, p, wound, yes))

# ---- The end of a craft ----

def no_left(wa: Nat, +t: M.Timing, +la: Nat, +p: U32, w: C.Wound(t, la, wa, p), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t)))) -> {wa == 0n : Nat}:
  match wa:
    case 0n:
      {==}
    case 1n++x:
      Empty.absurd({1n+x == 0n : Nat}, A.true_false(Equal.trans(Bool, True{}, U32.is_lt(C.stepped(t, p), C.full(t)), False{}, Equal.sym(Bool, U32.is_lt(C.stepped(t, p), C.full(t)), True{}, C.calm_on(t, la, x, p, w)), ends)))

# It takes 60 ticks at least to the next end: 59 are certain to be ticks of work before it.
def long_craft(+t: M.Timing, +p: U32, h: C.Wound(t, 60n, 40n, p)) -> C.Wound(t, 60n, 59n, p):
  ((a, b), (c, d)) = h
  ((a, b), (c, {==}))

def made_belt(+n: Nat, +n2: Nat, +h: Nat, +s: Nat, +le: T.Le(Nat.add(1n, n), n2)) -> T.Le(1n+Nat.add(n, Nat.add(h, s)), Nat.add(n2, Nat.add(h, s))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}], [n, h, s, n2], (le, Unit{}), {==})

def made_store(+n: Nat, +m: Nat, +me: Nat, +s: Nat) -> T.Le(1n+Nat.add(n, Nat.add(Nat.add(m, me), s)), Nat.add(n, Nat.add(Nat.add(1n+m, me), s))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.V{3n}}}}, [], [n, m, me, s], Unit{}, {==})

def over_by(c1: Bool, +b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +b2: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +slack: H.Slack(z, wa, wb, 1n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 2n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +slow: W.Slow(s6, o1, gp, v6), +ice: W.Chill(B.warm_of(tk), k, d), +woe: C.Wound(t, lb, wb, pe), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t))), +on: {B.warm_of(tk) == True{} : Bool}, +y: Nat, +less: T.Le(d, Nat.add(y, Nat.mul(1n, k))), +bal: Bl.Bal(k, g, l, b2, ae, 60n, lb, P.len(r), y, i, 0n, f1), +paid: Ca.Pay(t, k, base, 1n, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, 1n, qe, pe, f1), +wound: C.Wound(t, 60n, 59n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +slack0: H.Slack(z, 0n, wb, 1n, f1), +ec: {Q.lets_in(u, U32.is_le(M.gap(), low6)) == c1 : Bool}) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.crafted(Q.sent_if(c1, V.order(b, oa, ob), G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}), P.press(), [b2, m], C.cut((C.stepped(t, p) - C.full(t) : U32)), tn, G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})))):
  match c1:
    case True{}:
      +both = {V.wakes(u, R.nap_of(r, n5), R.nap_of(u, n6), n7, V.sel(b, 0n, f1), V.sel(b, f1, 0n), f5, f6, h7, f8, rest, Q.who(b) <> done, all) : M.Both(U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(R.more(u, 0), 0n), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n), h7, f8], M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), Q.who(b) <> done), T.Le(f6, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n)))}
      +more = {T.second(U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(R.more(u, 0), 0n), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n), h7, f8], M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), Q.who(b) <> done), T.Le(f6, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n)), both) : T.Le(f6, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n))}
      dumps(j, b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, g, l, base, was, ws, q, qe, 2n+b2, m, p, tn, b2, m, C.cut((C.stepped(t, p) - C.full(t) : U32)), Q.next_turn(V.order(b, oa, ob)), ae, me, pe, te, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7, sold, 60n, 59n, lb, wb, y, i, e5, Nat.add(12n, c), Nat.add(17n, z), False{}, W.add_due(e6, W.new_due(12n, 29n, D.rear(e6))), f1, f5, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n), h7, f8, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), done, mm, fj,
        T.first(U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(R.more(u, 0), 0n), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n), h7, f8], M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), Q.who(b) <> done), T.Le(f6, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n)), both),
        (bal, ((wound, woe), (ice_less(B.warm_of(tk), k, d, on, ice, y), Ca.pay_count(t, k, base, 60n, lb, y, 1n+Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, C.cut((C.stepped(t, p) - C.full(t) : U32)), 0n, qe, pe, f1, Nat.add(P.len(R.more(u, 0)), Nat.add(Nat.add(m, me), Nat.add(sold, was))),
          made_belt(P.len(u), P.len(R.more(u, 0)), Nat.add(m, me), Nat.add(sold, was), V.len_more(u, U32.is_le(M.gap(), low6), ec)), Ca.pay_over(t, k, base, lb, d, y, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, qe, pe, f1, less, ends, paid))))),
        ins, H.slack_over(z, wb, f1, slack0), V.belt_lays(o1, gp, v6, s6, u, low6, c, ready, e6, f6, L.count(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), 6n), slow, more, ec, belt),
        V.fuel_wake(M.len(rest), M.len(M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest)), 1n, f1, mm, O.len_woke(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), fuel), H.lays(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1, 1n, f1, held), slow)
    case False{}:
      +both = {V.refused(Nat.add(m, me), ready, o1, gp, v6, s6, u, low6, c, e6, f6, z, j, m, 1n, me, f1, slow, ec, held, belt) : M.Both(H.Held(Nat.add(m, me), False{}, c, z, j, m, 1n, me, f1), W.Belt6(o1, v6, u, low6, c, False{}, e6, f6))}
      dumps(j, b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, g, l, base, was, ws, q, qe, 2n+b2, m, p, tn, b2, 1n+m, C.cut((C.stepped(t, p) - C.full(t) : U32)), tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, 60n, 59n, lb, wb, y, i, e5, c, Nat.add(17n, z), False{}, e6, f1, f5, f6, h7, f8, rest, done, mm, fj, all,
        (bal, ((wound, woe), (ice_less(B.warm_of(tk), k, d, on, ice, y), Ca.pay_count(t, k, base, 60n, lb, y, 1n+Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, C.cut((C.stepped(t, p) - C.full(t) : U32)), 0n, qe, pe, f1, Nat.add(P.len(u), Nat.add(Nat.add(1n+m, me), Nat.add(sold, was))),
          made_store(P.len(u), m, me, Nat.add(sold, was)), Ca.pay_over(t, k, base, lb, d, y, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, qe, pe, f1, less, ends, paid))))),
        ins, H.slack_over(z, wb, f1, slack0), T.second(H.Held(Nat.add(m, me), False{}, c, z, j, m, 1n, me, f1), W.Belt6(o1, v6, u, low6, c, False{}, e6, f6), both), V.fuel_less(M.len(rest), 1n, f1, mm, fuel),
        H.keeps(Nat.add(m, me), c, z, j, m, 1n, me, f1, 1n+m, 1n, T.first(H.Held(Nat.add(m, me), False{}, c, z, j, m, 1n, me, f1), W.Belt6(o1, v6, u, low6, c, False{}, e6, f6), both)), slow)

def over_open(+b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +b2: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +slack: H.Slack(z, wa, wb, 1n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 2n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +slow: W.Slow(s6, o1, gp, v6), +ice: W.Chill(B.warm_of(tk), k, d), +woe: C.Wound(t, lb, wb, pe), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t))), +on: {B.warm_of(tk) == True{} : Bool}, did: Bl.Worked(k, g, l, b2, ae, 60n, lb, P.len(r), d, i, f1), +paid: Ca.Pay(t, k, base, 1n, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, 1n, qe, pe, f1), +wound: C.Wound(t, 60n, 59n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +slack0: H.Slack(z, 0n, wb, 1n, f1)) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.crafted(Q.sent_if(Q.lets_in(u, U32.is_le(M.gap(), low6)), V.order(b, oa, ob), G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}), P.press(), [b2, m], C.cut((C.stepped(t, p) - C.full(t) : U32)), tn, G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})))):
  (+y, both) = did
  (+less, bal) = both
  over_by(Q.lets_in(u, U32.is_le(M.gap(), low6)), b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, ins, slack, belt, fuel, held, fj, slow, ice, woe, ends, on, y, less, bal, paid, wound, slack0, {==})

def craft_over(+b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +la: Nat, +b2: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +slack: H.Slack(z, wa, wb, 1n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 2n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +slow: W.Slow(s6, o1, gp, v6), +ice: W.Chill(B.warm_of(tk), k, d), +woe: C.Wound(t, lb, wb, pe), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t))), +on: {B.warm_of(tk) == True{} : Bool}, +bal: Bl.Bal(k, g, l, 2n+b2, ae, la, lb, P.len(r), d, i, 1n, f1), +paid: Ca.Pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, 1n, qe, pe, f1), +wound: C.Wound(t, la, wa, p)) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.crafted(G.unload(Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), tn, G.only(1n, None{}), G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), P.press(), [b2, m], C.cut((C.stepped(t, p) - C.full(t) : U32)), tn, G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})))):
  %Equal.sym(Maybe<&2, G.Sent>, G.unload(Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), tn, G.only(1n, None{}), G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), Q.sent_if(Q.lets_in(u, U32.is_le(M.gap(), low6)), V.order(b, oa, ob), G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}), V.unloads(b, t, oa, ob, tk, s5, s6, f7, al, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, tn, rest, done)) :
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.crafted(_, P.press(), [b2, m], C.cut((C.stepped(t, p) - C.full(t) : U32)), tn, G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))))
  +both = {C.wound_over(t, la, wa, p, wound, ends) : M.Both({la == 1n : Nat}, C.Wound(t, 60n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))))}
  +is1 = {T.first({la == 1n : Nat}, C.Wound(t, 60n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), both) : {la == 1n : Nat}}
  +bal1 = {(%is1 : Bl.Bal(k, g, l, 2n+b2, ae, _, lb, P.len(r), d, i, 1n, f1); bal) : Bl.Bal(k, g, l, 2n+b2, ae, 1n, lb, P.len(r), d, i, 1n, f1)}
  over_open(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, ins, slack, belt, fuel, held, fj, slow, ice, woe, ends, on,
    Bl.works(k, g, l, 2n+b2, ae, 1n, lb, P.len(r), d, i, f1, b2, 60n, over_less(k, b2), sure_new(b2, 1n, sure_of(k, g, l, 2n+b2, ae, 1n, lb, P.len(r), d, i, 1n, f1, bal1)), bal1),
    (%is1 : Ca.Pay(t, k, base, _, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, 1n, qe, pe, f1); paid), long_craft(t, C.cut((C.stepped(t, p) - C.full(t) : U32)), T.second({la == 1n : Nat}, C.Wound(t, 60n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), both)),
    (%no_left(wa, t, la, p, wound, ends) : H.Slack(z, _, wb, 1n, f1); slack))

def heats(low: Bool, +b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +la: Nat, +b2: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +slack: H.Slack(z, wa, wb, 1n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 2n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +slow: W.Slow(s6, o1, gp, v6), +ice: W.Chill(B.warm_of(tk), k, d), +woe: C.Wound(t, lb, wb, pe), +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == low : Bool}, +on: {B.warm_of(tk) == True{} : Bool}, +bal: Bl.Bal(k, g, l, 2n+b2, ae, la, lb, P.len(r), d, i, 1n, f1), +paid: Ca.Pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, 1n, qe, pe, f1), +wound: C.Wound(t, la, wa, p)) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.heat(low, P.press(), [2n+b2, m], C.stepped(t, p), C.full(t), tn, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})))):
  match low:
    case True{}:
      goes_on(la, b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, ins, slack, belt, fuel, held, fj, slow, ice, woe, ec, on, bal, paid, wound)
    case False{}:
      %Equal.sym(Nat, Nat.sub(b2, 0n), b2, sub_zero(b2)) : Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.crafted(G.unload(Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), tn, G.only(1n, None{}), G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), P.press(), [_, Nat.sub(m, 0n)], C.cut((C.stepped(t, p) - C.full(t) : U32)), tn, G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))))
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_zero(m)) : Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.crafted(G.unload(Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), tn, G.only(1n, None{}), G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), P.press(), [b2, _], C.cut((C.stepped(t, p) - C.full(t) : U32)), tn, G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))))
      craft_over(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, la, b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, ins, slack, belt, fuel, held, fj, slow, ice, woe, ec, on, bal, paid, wound)

# ---- The whole turn ----

def zero_there(m: Nat) -> {(Nat.is_le(0n, m) && True{}) == True{} : Bool}:
  match m:
    case 0n:
      {==}
    case 1n+c:
      {==}

def two_there(b: Nat, +m: Nat) -> {(Nat.is_le(2n, 2n+b) && (Nat.is_le(0n, m) && True{})) == True{} : Bool}:
  match b:
    case 0n:
      zero_there(m)
    case 1n+c:
      zero_there(m)


# Too little titanium, or no power yet.
def rests(+b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +a: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +slack: H.Slack(z, wa, wb, 1n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 2n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +slow: W.Slow(s6, o1, gp, v6), +ice: W.Chill(B.warm_of(tk), k, d), +woe: C.Wound(t, lb, wb, pe), +bal: Bl.Bal(k, g, l, a, ae, la, lb, P.len(r), d, i, 0n, f1), +paid: Ca.Pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, 1n, qe, pe, f1), +wound: C.Wound(t, la, wa, p)) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Moved{G.Craft{P.press(), [a, m], p, tn}, G.Work{V.duo(b, a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}}))):
  dumps(j, b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, g, l, base, was, ws, q, qe, a, m, p, tn, a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, fj, all,
    (bal, ((wound, woe), (ice, Ca.pay_wait(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, qe, pe, f1, paid)))), ins, H.slack_rest(wa, z, wb, f1, slack), belt, V.fuel_less(M.len(rest), 1n, f1, mm, fuel), held, slow)

def powered(a: Nat, +b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +on: {B.warm_of(tk) == True{} : Bool}, +three: T.Le(P.len(r), 3n), +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +slack: H.Slack(z, wa, wb, 1n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 2n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +slow: W.Slow(s6, o1, gp, v6), +ice: W.Chill(B.warm_of(tk), k, d), +woe: C.Wound(t, lb, wb, pe), +bal: Bl.Bal(k, g, l, a, ae, la, lb, P.len(r), d, i, 1n, f1), +paid: Ca.Pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, 1n, qe, pe, f1), +wound: C.Wound(t, la, wa, p)) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.cook( G.affords([a, m], [2n, 0n]), P.press(), [a, m], p, tn, C.gain(t), C.full(t), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Work{V.duo(b, a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})))):
  match a:
    case 0n:
      rests(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, 0n, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, ins, slack, belt, fuel, held, fj, slow, ice, woe, Bl.idles(k, g, l, 0n, ae, la, lb, P.len(r), d, i, f1, {==}, three, bal), paid, wound)
    case 1n:
      rests(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, 1n, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, ins, slack, belt, fuel, held, fj, slow, ice, woe, Bl.idles(k, g, l, 1n, ae, la, lb, P.len(r), d, i, f1, {==}, three, bal), paid, wound)
    case 2n++b2:
      %Equal.sym(Bool, (Nat.is_le(2n, 2n+b2) && (Nat.is_le(0n, m) && True{})), True{}, two_there(b2, m)) : Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.cook( _, P.press(), [2n+b2, m], p, tn, C.gain(t), C.full(t), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Work{V.duo(b, 2n+b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))))
      heats(U32.is_lt(C.stepped(t, p), C.full(t)), b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, la, b2, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, ins, slack, belt, fuel, held, fj, slow, ice, woe, {==}, on, bal, paid, wound)

def ice_no(+k: Nat, +d: Nat, +warm: Bool, +off: {warm == False{} : Bool}, h: W.Chill(warm, k, d)) -> W.Chill(False{}, k, d):
  %off : W.Chill(_, k, d)
  h

def cooks(wm: Bool, +b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +a: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +ew: {B.warm_of(tk) == wm : Bool}, +three: T.Le(P.len(r), 3n), +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +slack: H.Slack(z, wa, wb, 1n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 2n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +slow: W.Slow(s6, o1, gp, v6), +ice: W.Chill(B.warm_of(tk), k, d), +woe: C.Wound(t, lb, wb, pe), +bal: Bl.Bal(k, g, l, a, ae, la, lb, P.len(r), d, i, 1n, f1), +paid: Ca.Pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, 1n, qe, pe, f1), +wound: C.Wound(t, la, wa, p)) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.cook( ((True{} && ((Bool.not(True{}) || wm) && True{})) && G.affords([a, m], [2n, 0n])), P.press(), [a, m], p, tn, C.gain(t), C.full(t), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Work{V.duo(b, a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})))):
  match wm:
    case True{}:
      powered(a, b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, ew, three, all, ins, slack, belt, fuel, held, fj, slow, ice, woe, bal, paid, wound)
    case False{}:
      rests(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, all, ins, slack, belt, fuel, held, fj, slow, ice, woe, Bl.colds(k, g, l, a, ae, la, lb, P.len(r), d, i, f1, ice_no(k, d, B.warm_of(tk), ew, ice), bal), paid, wound)

def small_wait(+t: M.Timing, +la: Nat, +wa: Nat, +p: U32, w: C.Wound(t, la, wa, p), sure: T.Le(la, 60n)) -> T.Le(wa, 59n):
  ((a, b), (c, less)) = w
  A.le_trans(1n+wa, la, 60n, less, sure)

def room_made(m: Nat, +h: T.Le(m, 3n)) -> {G.has_room(P.press(), m) == True{} : Bool}:
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n+x:
      Empty.absurd({G.has_room(P.press(), 4n+x) == True{} : Bool}, M.clash(h))

def len_three(r: P.Ride) -> T.Le(P.len(r), 3n):
  match r:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      {==}

def most_ticks(+a: Nat, +la: Nat, h: Bl.Sure(a, la)) -> T.Le(la, 60n):
  (rest, ((one, most), ten)) = h
  most

def sure_else(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +ae: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, h: Bl.Bal(k, g, l, a, ae, la, lb, n, d, i, f0, f1)) -> Bl.Sure(ae, lb):
  ((sa, sb), more) = h
  sb

def press_turn(+b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32, +a: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [V.sel(b, 0n, f1), V.sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8], rest, Q.who(b) <> done), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +slack: H.Slack(z, wa, wb, 1n, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +fuel: W.Fuel(M.len(rest), 2n, f1, mm), +held: H.Held(Nat.add(m, me), ready, c, z, j, m, 1n, me, f1), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +slow: W.Slow(s6, o1, gp, v6), +ice: W.Chill(B.warm_of(tk), k, d), +woe: C.Wound(t, lb, wb, pe), +bal: Bl.Bal(k, g, l, a, ae, la, lb, P.len(r), d, i, 1n, f1), +paid: Ca.Pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was))), ws, q, p, 1n, qe, pe, f1), +wound: C.Wound(t, la, wa, p)) ->
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.visit(Some{G.Craft{P.press(), [a, m], p, tn}}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), V.ways(b, oa, ob)}}, Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), G.Work{V.duo(b, a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})):
  %Equal.sym(Bool, G.has_room(P.press(), m), True{}, room_made(m, H.held_few(m, me, ready, c, z, j, 1n, f1, wa, wb,
      small_wait(t, la, wa, p, wound, most_ticks(a, la, sure_of(k, g, l, a, ae, la, lb, P.len(r), d, i, 1n, f1, bal))),
      small_wait(t, lb, wb, pe, woe, most_ticks(ae, lb, sure_else(k, g, l, a, ae, la, lb, P.len(r), d, i, 1n, f1, bal))), slack, held))) :
    Goal(b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, mm, G.settle(Q.who(b), G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.cook( ((True{} && ((Bool.not(True{}) || B.warm_of(tk)) && _)) && G.affords([a, m], [2n, 0n])), P.press(), [a, m], p, tn, C.gain(t), C.full(t), Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), V.ways(b, oa, ob), G.Work{V.duo(b, a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))))
  cooks(B.warm_of(tk), b, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q, qe, a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f1, f5, f6, h7, f8, rest, done, mm, {==}, len_three(r), all, ins, slack, belt, fuel, held, fj, slow, ice, woe, bal, paid, wound)
