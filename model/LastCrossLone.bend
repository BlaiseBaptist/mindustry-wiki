import Base
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastBright.bend as BR
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastCrossSite.bend as CS
import ./LastEnds.bend as N
import ./LastGive.bend as I
import ./LastHeld.bend as HE
import ./LastHop.bend as J
import ./LastLone.bend as LO
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastPorts.bend as Q
import ./LastRim.bend as D
import ./LastShape.bend as SH
import ./LastStep.bend as E
import ./LastStride.bend as Y
import ./LastStrip.bend as ST
import ./LastTake.bend as U
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./LastWorks.bend as WO
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Reach.bend as Re
import ./SharedSize.bend as SS

# More laws on the site of a strip for a print that may have a crossed inlet. Written by explore/columns/lift.py from LastStrip,
# LastHeld, LastLone and LastBright: they asked for Chain.All, here World is enough.

# ---- The strip and its rim (LastCarry.Ground, LastStrip) ----

def Ground(+v: E.Env, +w: Nat, +h: Nat) -> Data:
  M.Both(E.Facts(v), M.Both(X.Ovens(v), M.Both(CS.Laid(v), N.Edges(v, w, h))))

def g_facts(+v: E.Env, +w: Nat, +h: Nat, g: Ground(v, w, h)) -> E.Facts(v):
  (a, b) = g
  a

def g_ovens(+v: E.Env, +w: Nat, +h: Nat, g: Ground(v, w, h)) -> X.Ovens(v):
  (a, b) = g
  (c, d) = b
  c

def g_laid(+v: E.Env, +w: Nat, +h: Nat, g: Ground(v, w, h)) -> CS.Laid(v):
  (a, b) = g
  (c, d) = b
  (e, f) = d
  e

def g_edges(+v: E.Env, +w: Nat, +h: Nat, g: Ground(v, w, h)) -> N.Edges(v, w, h):
  (a, b) = g
  (c, d) = b
  (e, f) = d
  f

def g_world(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h)) -> C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)):
  CS.laid_all(v, g_laid(v, w, h, g))

def in_at(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: E.Seated(v, l, u, z, q), +s: Game.Rot, +d: Game.Rot, +m: Nat, +c: M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i))), +po: M.Yes(I.poised(B.block_of(u), d, m)), +lo: M.Yes(Nat.is_le(m, 2n)),
    +a: M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(s), 0n), C.Stop{l, d, m})), +t: M.Yes(C.is_span(B.block_of(u)) || CL.takes(u, E.site(v), B.back(s), True{}, W.item_of(i))), r: D.Rimmed(v, G.js_of(q), s, K.Of{i})) -> R.Srv(i, E.foot(v), E.view(v), E.stop(v, C.Stop{l, d, m})):
  (+j, r1) = r
  (+mj, r2) = r1
  (sr, ri) = r2
  +tn = {G.turn_of(E.frame(v)) : G.Turn}
  %Equal.sym(K.Stop, E.stop(v, C.Stop{l, d, m}), E.at(v, u, d, m), E.stop_at(v, l, u, z, q, st, d, m)) : R.Srv(i, E.foot(v), E.view(v), _)
  ST.with(i, E.foot(v), E.view(v), K.At{j, E.dir(v, u, d), m}, E.at(v, u, d, m), rw, E.of_tile(v, g_facts(v, w, h, g), i, l, u, z, q, st, d, m, po, j, mj),
    ST.lets_in(i, E.foot(v), E.view(v), K.At{j, E.dir(v, u, d), m}, rw, (G.tn(tn, s), (sr, (ri,
      R.asks(E.view(v), j, E.kind(v, u, l), K.Enter{K.back(G.tn(tn, s)), E.dir(v, u, d), m}, R.are_at(G.js_of(q), E.view(v), E.kind(v, u, l), j, E.are_of(v, g_facts(v, w, h, g), l, u, z, q, st), mj),
        (%Equal.sym(Game.Rot, K.back(G.tn(tn, s)), G.tn(tn, B.back(s)), I.back_tn(tn, s)) : M.Yes(K.ask(K.Enter{_, E.dir(v, u, d), m}, E.kind(v, u, l)))
          U.enters_ok(u, l, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), i, B.back(s), l, l, d, m, E.s_no(v, l, u, z, q, st), E.s_nv(v, l, u, z, q, st), c, lo, a, t))))))))

def in_seat(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +m: Nat, +p: P.Inlet, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: E.Seated(v, l, u, z, q), +ov: M.Yes(C.over_link(u, C.port_cell(C.in_x(p), C.in_y(p)))), +lo: M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), C.in_x(p), C.in_y(p), C.in_side(p))),
    +c: M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), k), E.site(v), k, W.item_of(i))), +ek: {l == k : Nat}, +hi: M.Yes(W.has_in(E.ins_of(v), W.item_of(i), 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p))),
    +a: M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m})), +t: M.Yes(C.is_span(B.block_of(u)) || CL.takes(u, E.site(v), B.back(C.in_side(p)), True{}, W.item_of(i)))) -> ST.Good(v, i, k, d, m):
  %ek : ST.Good(v, i, _, d, m)
  +a1 = {(%Equal.sym(Nat, l, k, ek) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{_, d, m}))
    a) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{l, d, m}))}
  +c1 = {(%E.s_at(v, l, u, z, q, st) : M.Yes(C.can_at(_, E.site(v), l, W.item_of(i)))
    (%Equal.sym(Nat, l, k, ek) : M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), _), E.site(v), _, W.item_of(i)))
      c)) : M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i)))}
  +l2 = {ST.low_in(B.block_of(u), l, B.back(C.in_side(p)), l, d, m, a1) : M.Yes(Nat.is_le(m, 2n))}
  +po = {E.lands(B.block_of(u), l, B.back(C.in_side(p)), 0n, l, d, m, a1, l2) : M.Yes(I.poised(B.block_of(u), d, m))}
  (u, (E.s_at(v, l, u, z, q, st), (po, in_at(v, w, h, g, i, rw, l, u, z, q, st, C.in_side(p), d, m, c1, po, l2, a1, t,
    N.at_edge(v, w, h, g_edges(v, w, h, g), l, u, z, q, st, C.in_x(p), C.in_y(p), C.in_side(p), K.Of{i}, ov, lo, N.in_port(i, E.ins_of(v), E.outs_of(v), 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p), rw, hi, Q.one_port(E.tiles_of(v), E.ins_of(v), E.outs_of(v), g_world(v, w, h, g), 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p))))))))

def in_dock(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +m: Nat, +n: Nat, +p: P.Inlet, +c: M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), k), E.site(v), k, W.item_of(i))), +ei: C.InAt(E.ins_of(v), n, p), +si: M.Yes(M.same_item(C.in_item(p), W.item_of(i))),
    +le: M.Yes(CL.let_in(C.find_at(E.site(v), C.port_cell(C.in_x(p), C.in_y(p)), 0n), E.site(v), B.back(C.in_side(p)), W.item_of(i), C.Stop{k, d, m})), dk: Z.Docked(v, C.in_x(p), C.in_y(p), C.in_side(p))) -> ST.Good(v, i, k, d, m):
  (+l, a1) = dk
  (+u, a2) = a1
  (+z, a3) = a2
  (+q, a4) = a3
  (st, a5) = a4
  (ov, a6) = a5
  (lo, fi) = a6
  +x = {(%fi : M.Yes(CL.let_in(_, E.site(v), B.back(C.in_side(p)), W.item_of(i), C.Stop{k, d, m}))
    le) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}) && (C.is_span(B.block_of(u)) || CL.takes(u, E.site(v), B.back(C.in_side(p)), True{}, W.item_of(i))))}
  +y = {M.left(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}), C.is_span(B.block_of(u)) || CL.takes(u, E.site(v), B.back(C.in_side(p)), True{}, W.item_of(i)), x) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}))}
  in_seat(v, w, h, g, i, rw, k, d, m, p, l, u, z, q, st, ov, lo, c, Equal.sym(Nat, k, l, C.stop_at(B.block_of(u), l, B.back(C.in_side(p)), 0n, C.Stop{k, d, m}, y)), N.in_has(E.ins_of(v), n, p, W.item_of(i), ei, si), y,
    M.right(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}), C.is_span(B.block_of(u)) || CL.takes(u, E.site(v), B.back(C.in_side(p)), True{}, W.item_of(i)), x))

def in_good(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +m: Nat, +c: M.Yes(C.can_at(List.get(&2, B.Tile, E.site(v), k), E.site(v), k, W.item_of(i))), e: ST.EnteredBy(E.ins_of(v), E.site(v), W.item_of(i), C.Stop{k, d, m})) -> ST.Good(v, i, k, d, m):
  (+n, e1) = e
  (+p, e2) = e1
  (+ei, e3) = e2
  (si, le) = e3
  in_dock(v, w, h, g, i, rw, k, d, m, n, p, c, ei, si, le, CS.dock_in(v, g_laid(v, w, h, g), n, p, ei))

def raw_step(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +t: B.Tile, +u: B.Tile, +ek: C.At(E.site(v), k, t), +el: C.At(E.site(v), l, u), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i))),
    +e: M.Yes(CL.hopped(u, t, E.site(v), W.item_of(i), C.Stop{l, r, m}, k, C.Stop{k, d, n})), fk: Z.Found(v, k, t), fl: Z.Found(v, l, u), o: ST.Good(v, i, l, r, m)) -> ST.Good(v, i, k, d, n):
  (+wk, gk) = fk
  (+wl, gl) = fl
  (+u1, o1) = o
  (+e1, o2) = o1
  (+p1, s) = o2
  +po = {(%C.at_same(E.site(v), l, u1, u, e1, el) : M.Yes(I.poised(B.block_of(_), r, m))
    p1) : M.Yes(I.poised(B.block_of(u), r, m))}
  (t, (ek, (J.hop_poised(u, t, E.site(v), W.item_of(i), l, r, m, k, d, n, e), ST.with(i, E.foot(v), E.view(v), E.stop(v, C.Stop{l, r, m}), E.stop(v, C.Stop{k, d, n}), rw,
    Y.stride(v, g_facts(v, w, h, g), g_ovens(v, w, h, g), i, l, u, wl, gl, k, t, wk, gk, r, m, d, n, po, cu, ct, e), s))))

# ---- No plastanium conveyor that takes stands alone (LastHeld, LastLone) ----

def dev_own(+v: E.Env, +la: CS.Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +h: M.Yes(HE.dev(B.block_of(t)))) -> M.Yes(Nat.is_lt(k, E.own(v))):
  HE.role_dev(v, k, t, h, C.role(E.tiles_of(v), E.ins_of(v), E.outs_of(v), CS.laid_all(v, la), k, t, e))

def dev_seat(+v: E.Env, +la: CS.Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +h: M.Yes(HE.dev(B.block_of(t)))) -> HE.Seat(v, k, t):
  HE.dev_open(v, k, t, h, CS.own_found(v, la, k, t, e, dev_own(v, la, k, t, e, h), HE.dev_void(B.block_of(t), h)))

def held_at(m: Maybe<&2, B.Spot>, +t0: SH.Ten, +v: E.Env, +fr: {E.frame(v) == SH.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: CS.Laid(v), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +q: K.Q, +a: M.Yes(K.ask(q, W.kind_at(m, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))), +d: M.Yes(HE.dev_k(W.kind_at(m, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))),
    fo: PF.Found(E.site(v), m, G.sx(E.left(v), HE.nth(t0, j)), G.sy(E.low(v), HE.nth(t0, j)))) -> HE.Held(v, j, q):
  match m:
    case None{}:
      Empty.absurd(HE.Held(v, j, q), M.clash(d))
    case Some{B.Spot{+k, +t}}:
      (+at, +c0) = fo
      +h = {HE.tile_dev(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), d) : M.Yes(HE.dev(B.block_of(t)))}
      HE.held_open(t0, v, fr, fa, j, lt, q, k, t, h, c0, a, CS.own_found(v, la, k, t, at, dev_own(v, la, k, t, at, h), HE.dev_void(B.block_of(t), h)))

def held(+t0: SH.Ten, +v: E.Env, +fr: {E.frame(v) == SH.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: CS.Laid(v), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +q: K.Q, +y: M.Yes(HE.q_dev(q)), +h: M.Yes(K.all(q, K.kinds(V.single(E.view(v)), j)))) -> HE.Held(v, j, q):
  +x = {G.sx(E.left(v), HE.nth(t0, j)) : Nat}
  +z = {G.sy(E.low(v), HE.nth(t0, j)) : Nat}
  +m = {B.find(E.site(v), 0n, x, z) : Maybe<&2, B.Spot>}
  +k = {W.kind_at(m, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)) : K.K}
  +a = {HE.all_one(q, E.view(v), j, k, HE.nth_view(t0, v, fr, j, lt), h) : M.Yes(K.ask(q, k))}
  held_at(m, t0, v, fr, fa, la, j, lt, q, a, HE.ask_dev(q, k, y, a), PF.found(E.site(v), 0n, E.site(v), x, z, {==}))

def lone_got(+v: E.Env, +fa: E.Facts(v), +la: CS.Laid(v), +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, t, s, p), +sk: M.Yes(B.stack_block(B.block_of(t))), +lt: M.Yes(LO.lo(v, t)), +l: Nat, m: Maybe<&2, B.Tile>, +e: {List.get(&2, B.Tile, E.site(v), l) == m : Maybe<&2, B.Tile>}, +tr: M.Yes(B.tray_tile(m)), +si: M.Yes(H.touches(m, t, B.rot_of(t)))) -> M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, LO.faced_to(v, t))):
  match m:
    case None{}:
      Empty.absurd(M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, LO.faced_to(v, t))), M.clash(tr))
    case Some{+u}:
      +sl = {LO.tray_stack(u, tr) : M.Yes(B.stack_block(B.block_of(u)))}
      LO.lone_seat(v, fa, j, k, t, s, p, ho, sk, lt, l, u, sl, LO.side_eq(B.touching(t, u), B.rot_of(t), si), dev_seat(v, la, l, u, e, LO.stack_dev(B.block_of(u), sl)))

def lone_led(+v: E.Env, +fa: E.Facts(v), +la: CS.Laid(v), +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, t, s, p), +sk: M.Yes(B.stack_block(B.block_of(t))), +lt: M.Yes(LO.lo(v, t)), a: Maybe<&2, Nat>, +tr: M.Yes(B.is_tray(E.site(v), a)), +si: M.Yes(H.side_ok(a, B.rot_of(t), E.site(v), t))) -> M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, LO.faced_to(v, t))):
  match a:
    case None{}:
      Empty.absurd(M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, LO.faced_to(v, t))), M.clash(tr))
    case Some{+l}:
      lone_got(v, fa, la, j, k, t, s, p, ho, sk, lt, l, List.get(&2, B.Tile, E.site(v), l), {==}, tr, si)

def lone_fin(+v: E.Env, +fa: E.Facts(v), +la: CS.Laid(v), +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, t, s, p), +a: M.Yes(K.ask(K.Loads{}, E.kind(v, t, k)))) -> &x:Game.Rot -> M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, x)):
  +ts = {E.site(v) : +List<B.Tile>}
  +sk = {LO.load_stack(t, v, k, a) : M.Yes(B.stack_block(B.block_of(t)))}
  +ek = {E.s_at(v, k, t, s, p, HE.h_seat(v, j, k, t, s, p, ho)) : C.At(ts, k, t)}
  +lt = {LO.tray_dev(LO.lo(v, t), LO.faced_to(v, t), (%LO.stack_kind(t, v, k, sk) : M.Yes(K.ask(K.Loads{}, _))
    a)) : M.Yes(LO.lo(v, t))}
  (LO.faced_to(v, t), lone_led(v, fa, la, j, k, t, s, p, ho, sk, lt, C.ahead_of(ts, t), C.loads_face(ts, k, t, ek, LO.loads_at(ts, E.apart_of(v, fa), k, t, ek, lt)), C.near_side(ts, t, B.rot_of(t))))

def lone_held(+v: E.Env, +fa: E.Facts(v), +la: CS.Laid(v), +j: Nat, h: HE.Held(v, j, K.Loads{})) -> &x:Game.Rot -> M.Yes(K.led_by(E.foot(v), V.single(E.view(v)), j, x)):
  (+k, h1) = h
  (+t, h2) = h1
  (+s, h3) = h2
  (+p, h4) = h3
  (+ho, a0) = h4
  lone_fin(v, fa, la, j, k, t, s, p, ho, a0)

def lone_go(+t0: SH.Ten, +v: E.Env, +fr: {E.frame(v) == SH.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: CS.Laid(v), +j: Nat, +y: M.Yes(K.lone(E.foot(v), V.single(E.view(v)), j))) -> Empty:
  +f = {E.foot(v) : +List<K.Sides>}
  +ms = {V.single(E.view(v)) : +List<K.Mask>}
  +l1 = {Nat.is_lt(j, 6n) : Bool}
  +l2 = {K.all(K.Loads{}, K.kinds(ms, j)) : Bool}
  +l3 = {K.led_by(f, ms, j, Game.East{}) || (K.led_by(f, ms, j, Game.North{}) || (K.led_by(f, ms, j, Game.West{}) || K.led_by(f, ms, j, Game.South{}))) : Bool}
  +r = {M.right(l1, l2 && Bool.not(l3), y) : M.Yes(l2 && Bool.not(l3))}
  LO.lone_end(f, ms, j, M.right(l2, Bool.not(l3), r), lone_held(v, fa, la, j, held(t0, v, fr, fa, la, j, M.left(l1, l2 && Bool.not(l3), y), K.Loads{}, {==}, M.left(l2, Bool.not(l3), r))))

def lone_no(+t0: SH.Ten, +v: E.Env, +fr: {E.frame(v) == SH.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: CS.Laid(v), +j: Nat) -> M.Yes(Bool.not(K.lone(E.foot(v), V.single(E.view(v)), j))):
  LO.yes_no(K.lone(E.foot(v), V.single(E.view(v)), j), +y => lone_go(t0, v, fr, fa, la, j, y))

# ---- Each smelter that a node lights has one on the board (LastBright) ----

def lit_go(+t: SH.Ten, +v: E.Env, +fr: {E.frame(v) == SH.frame(t) : G.Frame}, +fa: E.Facts(v), +la: CS.Laid(v), +q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n)), +w: B.Tile, +co: M.Yes(SS.corner(w, 3n+E.left(v), 3n+E.low(v), WO.spot(t, q))), +k: Nat, +u: B.Tile, +e: C.At(B.shift(E.tiles_of(v)), k, u), +h: M.Yes(Re.lights(u, w))) -> M.Yes(Bool.not(K.dark(K.lamps(BR.lamps(t), q), V.single(E.view(v))))):
  +own = {C.at_short(B.shift(E.tiles_of(v)), k, u, e) : M.Yes(Nat.is_lt(k, E.own(v)))}
  BR.lit_open(t, v, fr, fa, q, lt, k, u, w, own, h, co, CS.own_found(v, la, k, u, C.at_left(B.shift(E.tiles_of(v)), k, Y.rest_of(v), u, e), own, BR.node_void(B.block_of(u), M.left(PF.nd(u), B.laser(u, w) || PF.side(u, w), h))))

def lit_at(+t: SH.Ten, +v: E.Env, +fr: {E.frame(v) == SH.frame(t) : G.Frame}, +fa: E.Facts(v), +la: CS.Laid(v), +q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n)), +w: B.Tile, +co: M.Yes(SS.corner(w, 3n+E.left(v), 3n+E.low(v), WO.spot(t, q))), l: BR.Lit(B.shift(E.tiles_of(v)), w)) -> M.Yes(Bool.not(K.dark(K.lamps(BR.lamps(t), q), V.single(E.view(v))))):
  (+k, l1) = l
  (+u, l2) = l1
  (+e, h0) = l2
  lit_go(t, v, fr, fa, la, q, lt, w, co, k, u, e, h0)
