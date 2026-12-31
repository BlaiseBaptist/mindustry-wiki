import Base
import ./BlockPlace.bend as BP
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Last.bend as Last
import ./LastAnyBuild.bend as AB
import ./LastCanon.bend as K
import ./LastFull.bend as U
import ./LastLamps.bend as J
import ./LastLoose.bend as Z
import ./LastPlan.bend as W
import ./LastPlanned.bend as V
import ./LastMixed.bend as O
import ./LastPowered.bend as H
import ./LastRoles.bend as R
import ./LastSame.bend as E
import ./LastSet.bend as S
import ./LastSorted.bend as D
import ./LastBuiltTo.bend as T
import ./LastTurns.bend as Q
import ./LastWet.bend as X
import ./LastWritten.bend as N
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as Ti

# LastBuiltTo.built_fails for runs that hold only when the gates and sorters start with certain bits. There is a plan for each choice of the bits,
# all with the same slots in different orders: someone who builds the print looks at its gates first and then takes the order that leaks.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# As LastPlanned.planned, with a fault shown for this print alone.
def planned(+q: Rate.Request, +n: Nat, +plan: +List<W.Slot>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +vs: +List<P.Inlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>,
    +four: Last.Needs_four(q, n), fa: X.Faults(K.fresh(W.copy(plan, ins, outs, w, h, ts), W.lit(plan, K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr)))), W.luck())), +c: Yes(S.calm(W.copy(plan, ins, outs, w, h, ts))), +fi: {L.refit(W.own(ins, vs), Last.tops(W.own(ins, vs), W.clean(plan, ts))) == ins : +List<P.Inlet>},
    +ok: Yes(V.can(plan)), +b: Yes(V.built_to(plan, ts, lx, ly)), +a: Yes(V.safe(V.starts(plan, lx, ly), e, eto)), +r: Yes(R.roles(V.starts(plan, lx, ly), e, eto, ts, V.tos(plan, lx, ly))),
    +p: Yes(V.bright(plan, K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr))))), o: L.works(q, V.stood(w, h, ts, W.own(ins, vs), outs, lx, ly, gr), n)) -> Empty:
  +us = {W.clean(plan, ts) : +List<B.Tile>}
  +mu = {BP.move_tiles(us, lx, ly) : +List<B.Tile>}
  +ps = {V.tos(plan, lx, ly) : +List<Maybe<&2, Game.Link>>}
  +rl = {R.relinks(ts, ps) : +List<B.Tile>}
  +mi = {BP.move_ins(ins, lx, ly) : +List<P.Inlet>}
  +mt = {BP.move_outs(outs, lx, ly) : +List<P.Outlet>}
  +on = {K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr))) : +List<Bool>}
  +cd = {V.copy_same(plan, ts, lx, ly, b) : {rl == mu : +List<B.Tile>}}
  +ev = {W.copy(plan, ins, outs, w, h, ts) : B.Design}
  +cm = {Equal.trans(Bool, S.calm(BP.move(ev, lx, ly)), S.calm(ev), True{}, Equal.sym(Bool, S.calm(ev), S.calm(BP.move(ev, lx, ly)), S.calm_move(lx, ly, ev)), c) : Yes(S.calm(BP.move(ev, lx, ly)))}
  +pl = {B.places_of(B.site(BP.move(ev, lx, ly))) : +List<B.Tile>}
  +dy = {M.right(B.apart(pl), Z.dry(mi, B.shift(mu)), M.right(Bool.not(B.has_tray(pl)), B.apart(pl) && Z.dry(mi, B.shift(mu)), cm)) : Yes(Z.dry(mi, B.shift(mu)))}
  U.ended(q, n, w, h, lx, ly, ts, us, W.own(ins, vs), ins, outs, gr, Nil{}, W.lit(plan, on), W.luck(), four, V.can_do(plan, ts, lx, ly, ok, b), c,
    Equal.trans(+List<B.Tile>, Z.cuts(ts), Z.cuts(rl), Z.cuts(mu), R.cuts_relink(ts, ps), Equal.cong(+List<B.Tile>, +List<B.Tile>, z => Z.cuts(z), rl, mu, cd)), fi,
    {%cd : {Z.pairs(B.Design{B.Layout{w, h, ts}, mi, mt, gr}) == Z.pairs(B.Design{B.Layout{w, h, _}, mi, mt, Nil{}}) : +List<Maybe<&2, B.Way>>}
      V.pairs_safe(w, h, ts, ps, mi, mt, gr, Nil{}, V.starts(plan, lx, ly), e, eto, a, r, {%Equal.sym(+List<B.Tile>, rl, mu, cd) : Yes(Z.dry(mi, B.shift(_)))
        dy : Yes(Z.dry(mi, B.shift(rl)))}) : {Z.pairs(B.Design{B.Layout{w, h, ts}, mi, mt, gr}) == Z.pairs(B.Design{B.Layout{w, h, mu}, mi, mt, Nil{}}) : +List<Maybe<&2, B.Way>>}},
    V.lit_is(plan, on, p), fa, o)

# ---- What is shown of each plan ----

# In every print built to the plan whose gates start with these bits a fault comes. f: which way the drawing lies (LastTurns.half).
def Runs(+plan: +List<W.Slot>, +ks: +List<Q.Bit>, +f: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Type:
  @+w:Nat -> @+h:Nat -> @+ts:+List<B.Tile> -> @+on:+List<Bool> -> @+b:Yes(Q.turns(plan, ks, f, ts)) -> X.Faults(K.fresh(W.copy(plan, ins, outs, w, h, ts), W.lit(plan, on), W.luck()))

# LastPowered.Dims with its marks.
def Dims(+plan: +List<W.Slot>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Type:
  &tr:H.Marks -> H.Dims(tr, plan, ins, outs)

# plan0: the plan that the print is known to have.
def Shows(+plan0: +List<W.Slot>, +plan: +List<W.Slot>, +ks: +List<Q.Bit>, +f: Bool, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Type:
  Runs(plan, ks, f, ins, outs) & (W.Calm(plan, ins, outs) & (V.Full(plan, ins) & (Dims(plan, ins, outs) & M.Both(T.Plain(plan, outs), M.Both(Ti.Le(J.ovens(plan), 4n), Yes(E.sub(plan0, plan) && E.sub(plan, plan0)))))))

# Which plan for which bits.
type Tree is Data:
  OrderAs{plan: +List<W.Slot>}
  OrderBy{at: Game.Link, no: Tree, yes: Tree}

def Shown(t: Tree, +ks: +List<Q.Bit>, +f: Bool, +plan0: +List<W.Slot>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Type:
  match t:
    case OrderAs{+p}:
      Shows(plan0, p, ks, f, ins, outs)
    case OrderBy{+c, n, y}:
      Shown(n, Q.Bit{c, False{}} <> ks, f, plan0, ins, outs) & Shown(y, Q.Bit{c, True{}} <> ks, f, plan0, ins, outs)

# ---- One plan ----

def lit_ends(+q: Rate.Request, +n: Nat, +plan: +List<W.Slot>, +ks: +List<Q.Bit>, +f: Bool, +a: P.Inlet, +b: P.Inlet, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +us: +List<B.Tile>, +vs: +List<P.Inlet>, +four: Last.Needs_four(q, n), run: Runs(plan, ks, f, O.two(a, b), outs), calm: W.Calm(plan, O.two(a, b), outs), full: V.Full(plan, O.two(a, b)), +tr: H.Marks, dims: H.Dims(tr, plan, O.two(a, b), outs), +o4: Ti.Le(J.ovens(plan), 4n),
    +ok: Yes(V.can(plan)), +g: Yes(N.each(plan, us, lx, ly, e, eto)), +tu: Yes(Q.turns(plan, ks, f, us)), +ai: Yes(V.safe(V.starts(plan, lx, ly), e, eto)),
    lb: Bool, +el: {V.bright(plan, K.lights(B.site(V.stood(w, h, us, O.two(a, b), outs, lx, ly, gr)))) == lb : Bool}, x: L.works(q, V.stood(w, h, us, W.own(O.two(a, b), vs), outs, lx, ly, gr), n)) -> Empty:
  match lb:
    case True{}:
      +ss = {V.starts(plan, lx, ly) : +List<Game.Link>}
      planned(q, n, plan, O.two(a, b), outs, w, h, us, vs, lx, ly, gr, e, eto, four, run(w, h, us, K.lights(B.site(V.stood(w, h, us, O.two(a, b), outs, lx, ly, gr))), tu), calm(w, h, us), full(us, vs), ok, T.each_built(plan, us, lx, ly, e, eto, g), ai, T.each_roles(plan, us, lx, ly, e, eto, ss, N.among_self(ss), g), el, x)
    case False{}:
      +ss = {V.starts(plan, lx, ly) : +List<Game.Link>}
      D.both_ways(V.bright(plan, K.lights(B.site(V.stood(w, h, us, O.two(a, b), outs, lx, ly, gr)))), (%Equal.sym(Bool, V.bright(plan, K.lights(B.site(V.stood(w, h, us, O.two(a, b), outs, lx, ly, gr)))), False{}, el) : Yes(Bool.not(_))
        {==}), H.works_bright(q, n, plan, O.two(a, b), outs, w, h, us, vs, lx, ly, gr, e, eto, four, calm, full, tr, dims, ok, o4, T.each_built(plan, us, lx, ly, e, eto, g), (ai, T.each_roles(plan, us, lx, ly, e, eto, ss, N.among_self(ss), g)), x))

def ordered(+q: Rate.Request, +n: Nat, +plan: +List<W.Slot>, +ks: +List<Q.Bit>, +f: Bool, +a: P.Inlet, +b: P.Inlet, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n), run: Runs(plan, ks, f, O.two(a, b), outs), calm: W.Calm(plan, O.two(a, b), outs), full: V.Full(plan, O.two(a, b)), +tr: H.Marks, dims: H.Dims(tr, plan, O.two(a, b), outs), +o4: Ti.Le(J.ovens(plan), 4n),
    +ok: Yes(V.can(plan)), +oc: Yes(D.once(N.corners(plan, lx, ly))), +ot: Yes(D.once(D.corners(ts))), +hk: Yes(Q.held(ks, f, ts, lx, ly)), +al: Yes(N.all_slots(ts, plan, lx, ly, e, eto)), +ai: Yes(V.safe(V.starts(plan, lx, ly), e, eto)), +mo: Yes(AB.outlets_mixed(os, BP.move_outs(outs, lx, ly))),
    so: N.Sorted(~AB.tile_is, N.corners(plan, lx, ly), ts), si: O.Ins(a, b, ins, lx, ly), x: AB.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  (+us, s1) = so
  (+m, +al2) = s1
  (+vs, s2) = si
  (+mi, +ev) = s2
  +mx = {N.mixed_same(ts, us, m) : Yes(AB.rearranged(ts, us))}
  +g = {N.each_is(plan, us, lx, ly, e, eto, oc, al2, N.carried(ts, us, mx, plan, lx, ly, e, eto, al)) : Yes(N.each(plan, us, lx, ly, e, eto))}
  lit_ends(q, n, plan, ks, f, a, b, outs, w, h, lx, ly, gr, e, eto, us, vs, four, run, calm, full, tr, dims, o4, ok, g, Q.turns_do(plan, us, ks, f, ts, lx, ly, e, eto, g, Q.carried(ts, us, mx, f, ts, Q.self_good(ts, f, ot)), hk), ai, V.bright(plan, K.lights(B.site(V.stood(w, h, us, O.two(a, b), outs, lx, ly, gr)))), {==},
    (%Equal.sym(+List<P.Inlet>, BP.move_ins(W.own(O.two(a, b), vs), lx, ly), vs, ev) : L.works(q, B.Design{B.Layout{w, h, us}, _, BP.move_outs(outs, lx, ly), gr}, n)
      x(us, mx, vs, mi, BP.move_outs(outs, lx, ly), mo)))

def one_plan(+q: Rate.Request, +n: Nat, +plan0: +List<W.Slot>, +plan: +List<W.Slot>, +ks: +List<Q.Bit>, +f: Bool, +a: P.Inlet, +b: P.Inlet, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: T.Blocks(plan0, ts, lx, ly, e, eto), +i: Yes(O.either(a, b, ins, lx, ly)), +o: T.Outs(outs, os, lx, ly), +hk: Yes(Q.held(ks, f, ts, lx, ly)), s: Shows(plan0, plan, ks, f, O.two(a, b), outs), x: AB.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  (run, s1) = s
  (calm, s2) = s1
  (full, s3) = s2
  (dm, s4) = s3
  (+tr, dims) = dm
  (+pl, s5) = s4
  (+o4, s6) = s5
  +sb = {s6 : Yes(E.sub(plan0, plan) && E.sub(plan, plan0))}
  +u1 = {M.left(E.sub(plan0, plan), E.sub(plan, plan0), sb) : Yes(E.sub(plan0, plan))}
  +u2 = {M.right(E.sub(plan0, plan), E.sub(plan, plan0), sb) : Yes(E.sub(plan, plan0))}
  +pc = {N.corners(plan, lx, ly) : +List<Game.Link>}
  +tc = {D.corners(ts) : +List<Game.Link>}
  +mo = {BP.move_outs(outs, lx, ly) : +List<P.Outlet>}
  +al = {N.all_slots(ts, plan0, lx, ly, e, eto) : Bool}
  +b2 = {D.once(tc) && D.all_among(N.corners(plan0, lx, ly), tc) : Bool}
  +am = {V.safe(V.starts(plan0, lx, ly), e, eto) : Bool}
  +p2 = {D.once(N.corners(plan, 0n, 0n)) && O.once(outs) : Bool}
  +h1 = {M.left(al && b2, am, bl) : Yes(al && b2)}
  +h2 = {E.all_sub(ts, plan0, plan, lx, ly, e, eto, u1, M.left(al, b2, h1)) : Yes(N.all_slots(ts, plan, lx, ly, e, eto))}
  +h3 = {M.right(al, b2, h1) : Yes(b2)}
  +ot = {M.left(D.once(tc), D.all_among(N.corners(plan0, lx, ly), tc), h3) : Yes(D.once(tc))}
  +h4 = {M.right(V.can(plan), p2, pl) : Yes(p2)}
  +h5 = {M.right(O.once(os), O.all_in(os, mo) && O.all_in(mo, os), o) : Yes(O.all_in(os, mo) && O.all_in(mo, os))}
  +oc = {Equal.trans(Bool, D.once(pc), D.once(N.corners(plan, 0n, 0n)), True{}, T.once_add(plan, lx, ly), M.left(D.once(N.corners(plan, 0n, 0n)), O.once(outs), h4)) : Yes(D.once(pc))}
  +om = {Equal.trans(Bool, O.once(mo), O.once(outs), True{}, T.outs_add(outs, lx, ly), M.right(D.once(N.corners(plan, 0n, 0n)), O.once(outs), h4)) : Yes(O.once(mo))}
  +me = {M.joined(D.once(pc), D.once(tc) && (D.all_among(tc, pc) && D.all_among(pc, tc)), oc, M.joined(D.once(tc), D.all_among(tc, pc) && D.all_among(pc, tc), ot,
    M.joined(D.all_among(tc, pc), D.all_among(pc, tc), T.places_meet(ts, plan, lx, ly, e, eto, h2), E.corners_sub(plan, plan0, lx, ly, tc, u2, M.right(D.once(tc), D.all_among(N.corners(plan0, lx, ly), tc), h3))))) : N.Meets(pc, ts)}
  ordered(q, n, plan, ks, f, a, b, outs, w, h, ts, ins, os, lx, ly, gr, e, eto, four, run, calm, full, tr, dims, o4, M.left(V.can(plan), p2, pl), oc, ot, hk, h2, E.safe_sub(plan, plan0, lx, ly, e, eto, u2, M.right(al && b2, am, bl)),
    O.outs_mix(os, mo, M.left(O.once(os), O.all_in(os, mo) && O.all_in(mo, os), o), om, M.left(O.all_in(os, mo), O.all_in(mo, os), h5), M.right(O.all_in(os, mo), O.all_in(mo, os), h5)),
    N.sort(~AB.tile_is, ~AB.tile_true, ~T.self_tile, pc, ts, me), O.ins_mix(a, b, ins, lx, ly, i), x)

# ---- The law ----

def look(z: Bool, -y: Bool, +e: {y == z : Bool}, -P: Type, -R: Type, -X: Type, p: P, r: R, x: X, no: @+e:Yes(Q.same_bit(y, False{})) -> P -> X -> Empty, yes: @+e:Yes(Q.same_bit(y, True{})) -> R -> X -> Empty) -> Empty:
  match z:
    case False{}:
      no((%Equal.sym(Bool, y, False{}, e) : Yes(Q.same_bit(_, False{}))
        {==}), p, x)
    case True{}:
      yes((%Equal.sym(Bool, y, True{}, e) : Yes(Q.same_bit(_, True{}))
        {==}), r, x)

def bits_go(t: Tree, +q: Rate.Request, +n: Nat, +plan0: +List<W.Slot>, +ks: +List<Q.Bit>, +f: Bool, +a: P.Inlet, +b: P.Inlet, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: T.Blocks(plan0, ts, lx, ly, e, eto), +i: Yes(O.either(a, b, ins, lx, ly)), +o: T.Outs(outs, os, lx, ly), +hk: Yes(Q.held(ks, f, ts, lx, ly)), s: Shown(t, ks, f, plan0, O.two(a, b), outs), x: AB.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  match t:
    case OrderAs{+p}:
      one_plan(q, n, plan0, p, ks, f, a, b, outs, w, h, ts, ins, os, lx, ly, gr, e, eto, four, bl, i, o, hk, s, x)
    case OrderBy{Game.Link{+u, +v}, +no, +yes}:
      (sn, sy) = s
      +z = {Q.half(f, Q.rot_at(ts, Game.Link{Nat.add(lx, u), Nat.add(ly, v)})) : Bool}
      look(z, z, {==}, Shown(no, Q.Bit{Game.Link{u, v}, False{}} <> ks, f, plan0, O.two(a, b), outs), Shown(yes, Q.Bit{Game.Link{u, v}, True{}} <> ks, f, plan0, O.two(a, b), outs), AB.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n), sn, sy, x,
        +e1 => r1 => r2 => bits_go(no, q, n, plan0, Q.Bit{Game.Link{u, v}, False{}} <> ks, f, a, b, outs, w, h, ts, ins, os, lx, ly, gr, e, eto, four, bl, i, o, M.joined(Q.same_bit(z, False{}), Q.held(ks, f, ts, lx, ly), e1, hk), r1, r2),
        +e1 => r1 => r2 => bits_go(yes, q, n, plan0, Q.Bit{Game.Link{u, v}, True{}} <> ks, f, a, b, outs, w, h, ts, ins, os, lx, ly, gr, e, eto, four, bl, i, o, M.joined(Q.same_bit(z, True{}), Q.held(ks, f, ts, lx, ly), e1, hk), r1, r2))

law built_by:
  for +q: Rate.Request
  for +n: Nat
  for +t: Tree
  for +plan0: +List<W.Slot>
  for +f: Bool
  for +a: P.Inlet
  for +b: P.Inlet
  for +outs: +List<P.Outlet>
  for +w: Nat
  for +h: Nat
  for +ts: +List<B.Tile>
  for +ins: +List<P.Inlet>
  for +os: +List<P.Outlet>
  for +lx: Nat
  for +ly: Nat
  for +gr: +List<Game.Link>
  for +e: Game.Link
  for +eto: Maybe<&2, Game.Link>
  for +four: Last.Needs_four(q, n)
  for s: Shown(t, Nil{}, f, plan0, O.two(a, b), outs)
  for +bl: T.Blocks(plan0, ts, lx, ly, e, eto)
  for +i: Yes(O.either(a, b, ins, lx, ly))
  for +o: T.Outs(outs, os, lx, ly)
  for x: AB.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)
  Empty

def built_by(q, n, t, plan0, f, a, b, outs, w, h, ts, ins, os, lx, ly, gr, e, eto, four, s, bl, i, o, x):
  bits_go(t, q, n, plan0, Nil{}, f, a, b, outs, w, h, ts, ins, os, lx, ly, gr, e, eto, four, bl, i, o, {==}, s, x)
