# While the unloader k moves nothing: the whole state around it, and what one visit makes of it.
# As in LeakStill, but smelter i is one of the smelters beside k.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakPick.bend as K
import ./LeakTurn.bend as N
import ./LeakStill.bend as R
import ./TapBill.bend as P

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- What the design fixes ----

def Frame(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>) -> Data:
  M.Both(M.Both(M.Both(Yes(R.mated(js, i)), U.Hidden(o, parts)), {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}),
    M.Both(M.Both(M.Both(Y.Geared(M.Nominal{}, parts), {List.get(&2, B.Part, parts, k) == Some{B.Lifter{None{}, 11, 60}} : Maybe<&2, B.Part>}), M.Both(G.Pins(js, k, parts), R.Places(ps, i, o, rot, ud, js, xs, parts))),
      M.Both(M.Both(Yes(R.allin(js, ps)), No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n))), No(Nat.is_eq(k, o)))))

# ---- What holds while k is quiet ----

# All but the bill.
def Hush(+n: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(M.Both(M.Both(U.Bare(o, w), U.Unlisted(o, k, parts, w)), M.Both(M.Both(R.Clock(n, k, ps, w), O.Once(k, w)), O.Once(o, w))), M.Both(G.Alives(js, n, k, parts, w), R.Hollows(xs, w)))

def Quiet(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(Hush(n, o, k, ps, js, xs, parts, w), M.Both(P.Owed(b, i, parts, w), U.Sound(parts, w)))

# ---- A visit to another block than k ----

def quiet_go(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: No(Nat.is_eq(a, k)), +mi: Yes(R.mated(js, i)), ho: U.Hidden(o, parts), eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>},
  +g: Y.Geared(M.Nominal{}, parts), +pins: G.Pins(js, k, parts), +ba: U.Bare(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +uo: U.Unlisted(o, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}),
  +c: R.Clock(n, k, ps, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ok: O.Once(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +al: G.Alives(js, n, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), hx: R.Hollows(xs, B.Work{cells, done, a <> rest, sold, wrong, lost}), +pd: P.Owed(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Quiet(n, b, i, o, k, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  +al1 = {J.alone_step(cells, done, rest, sold, wrong, lost, a, parts, t, k, ek, R.clock_lifts(n, k, ps, B.Work{cells, done, a <> rest, sold, wrong, lost}, c)) : J.Alone(k, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))}
  +q1 = {R.once_todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}, ok) : T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n)}
  ((((U.bare_step(Nat.is_eq(a, o), cells, done, rest, sold, wrong, lost, a, parts, t, o, v, k, {==}, ek, ho, uo, ba, (rot, eo)), W.avoids_step(List.length(&2, B.Part, parts), cells, done, rest, sold, wrong, lost, a, parts, t, [k], o, uo)),
      ((R.clock_same(n, k, ps, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), c, al1), J.once_step(cells, done, rest, sold, wrong, lost, a, parts, t, k, ek, ok)), U.once_keep(Nat.is_eq(a, o), cells, done, rest, sold, wrong, lost, a, parts, t, o, {==}, R.bare_seated(o, B.Work{cells, done, a <> rest, sold, wrong, lost}, ba), oo))),
    (G.alives_step(js, n, k, cells, done, rest, sold, wrong, lost, a, parts, t, R.alone_todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), al1), q1, ek, pins, al), R.hollows_step(xs, cells, done, rest, sold, wrong, lost, a, parts, t, hx))),
    (P.owed_step(Nat.is_eq(a, i), cells, done, rest, sold, wrong, lost, a, parts, t, b, i, n, k, g, sd, {==}, q1, P.fits(js, i, n, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}, mi, pins, al), pd), U.sound_step(cells, done, rest, sold, wrong, lost, a, parts, t, g, sd)))

def quiet_other(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: No(Nat.is_eq(a, k)), f: Frame(i, o, rot, ud, v, k, ps, js, xs, parts), h: Quiet(n, b, i, o, k, ps, js, xs, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Quiet(n, b, i, o, k, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (f1, f2) = f
  (f3, eo) = f1
  (mi, ho) = f3
  (f5, f6) = f2
  (f7, f8) = f5
  (g, pk) = f7
  (pins, pl) = f8
  (h1, bi) = h
  (h2, ar) = h1
  (st, tu) = h2
  (ba, uo) = st
  (t1, oo) = tu
  (c, ok) = t1
  (al, hx) = ar
  (pd, sd) = bi
  quiet_go(n, b, i, o, k, ps, js, xs, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, ek, mi, ho, eo, g, pins, ba, uo, c, ok, oo, al, hx, pd, sd)

# ---- k's list, as it stands ----

def Seen(+n: Nat, +i: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(Yes(R.mated(js, i)), M.Both(M.Both(G.Pins(js, k, parts), G.Alives(js, n, k, parts, w)), R.Hollows(xs, w)))

def known_go(q: Bool, m: Bool, +a: Nat, +i: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, +e: {Nat.is_eq(a, i) == q : Bool}, +f: {R.mated(js, a) == m : Bool}, mi: Yes(R.mated(js, i)), s: G.Pins(js, k, parts), h: G.Alives(js, n, k, parts, w), hx: R.Hollows(xs, w),
  +g: Yes(q || (m || (J.member(xs, a) && R.unstacked(List.get(&2, B.Part, parts, a)))))) -> R.Mutes(a, parts, w):
  match q m:
    case True{} m:
      %Equal.sym(Nat, a, i, M.nat_sound(a, i, e)) : R.Mutes(_, parts, w)
      R.mated_mute(js, i, n, k, parts, w, mi, s, h)
    case False{} True{}:
      R.mated_mute(js, a, n, k, parts, w, f, s, h)
    case False{} False{}:
      R.hollow_mute(List.get(&2, B.Part, parts, a), V.cell(B.cells_of(w), a), M.right(J.member(xs, a), R.unstacked(List.get(&2, B.Part, parts, a)), g), R.hollow_at(xs, a, w, M.left(J.member(xs, a), R.unstacked(List.get(&2, B.Part, parts, a)), g), hx))

def known_mute(+a: Nat, +i: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, z: Seen(n, i, k, js, xs, parts, w), +g: Yes(R.known(a, i, js, xs, parts))) -> R.Mutes(a, parts, w):
  (mi, z2) = z
  (z3, hx) = z2
  (s, h) = z3
  known_go(Nat.is_eq(a, i), R.mated(js, a), a, i, n, k, js, xs, parts, w, {==}, {==}, mi, s, h, hx, g)

def role_other(p: B.Partner, +i: Nat, +o: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, z: Seen(n, i, k, js, xs, parts, w), +g: Yes(R.role(p, i, js, xs, parts))) -> Yes(K.other(p, o, parts, B.cells_of(w))):
  match p:
    case B.Partner{+to, +dir, +used}:
      M.joined(Nat.is_eq(used, 0n), Bool.not(B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), M.Silicon{})), M.left(Nat.is_eq(used, 0n), R.known(to, i, js, xs, parts), g),
        known_mute(to, i, n, k, js, xs, parts, w, z, M.right(Nat.is_eq(used, 0n), R.known(to, i, js, xs, parts), g)))

def roles_others(ps: +List<B.Partner>, +i: Nat, +o: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, +z: Seen(n, i, k, js, xs, parts, w), +g: Yes(R.roles(ps, i, js, xs, parts))) -> Yes(K.others(ps, o, parts, B.cells_of(w))):
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      M.joined(K.other(p, o, parts, B.cells_of(w)), K.others(r, o, parts, B.cells_of(w)), role_other(p, i, o, n, k, js, xs, parts, w, z, M.left(R.role(p, i, js, xs, parts), R.roles(r, i, js, xs, parts), g)),
        roles_others(r, i, o, n, k, js, xs, parts, w, z, M.right(R.role(p, i, js, xs, parts), R.roles(r, i, js, xs, parts), g)))

def line_go(b: Bool, +p: B.Partner, +r: +List<B.Partner>, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, +z: Seen(n, i, k, js, xs, parts, w),
  g: R.Place(b, p, r, i, o, rot, ud, js, xs, parts, R.Places(r, i, o, rot, ud, js, xs, parts)), next: R.Places(r, i, o, rot, ud, js, xs, parts) -> K.Line(r, o, rot, ud, parts, B.cells_of(w))) -> K.Slot(b, p, r, o, rot, ud, parts, B.cells_of(w), K.Line(r, o, rot, ud, parts, B.cells_of(w))):
  match b:
    case True{}:
      (e, l) = g
      (e, roles_others(r, i, o, n, k, js, xs, parts, w, z, l))
    case False{}:
      (e, l) = g
      (role_other(p, i, o, n, k, js, xs, parts, w, z, e), next(l))

def lined(ps: +List<B.Partner>, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, +z: Seen(n, i, k, js, xs, parts, w), g: R.Places(ps, i, o, rot, ud, js, xs, parts)) -> K.Line(ps, o, rot, ud, parts, B.cells_of(w)):
  match ps:
    case Nil{}:
      g
    case Con{+p, +r}:
      (+b, x) = g
      (b, line_go(b, p, r, i, o, rot, ud, n, k, js, xs, parts, w, z, x, y => lined(r, i, o, rot, ud, n, k, js, xs, parts, w, z, y)))
