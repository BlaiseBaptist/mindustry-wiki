import re
TO="U.partner_to(p)"
W="S.work(b, zs, done, todo, sold)"
CS="S.cells(b, zs)"
KS="S.kinds(zs)"
SI="M.Silicon{}"
LOOK=f"U.look(ps, {CS}, i, {SI}, p)"
def LK(p): return f"U.look(ps, {CS}, i, {SI}, {p})"
G=lambda k,s:f"{{S.get(zs, {k}) == Some{{{s}}} : Maybe<&2, S.Spot>}}"
CELL=lambda k:f"List.get(&2, B.Cell, {CS}, {k})"
PART=lambda k:f"List.get(&2, B.Part, ps, {k})"
ROLE=lambda k:f"List.get(&2, S.Role, {KS}, {k})"
# contexts
E="+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +i: Nat"
e="t, ps, b, zs, i"
V=E+", +pots: +List<Nat>, +j: Nat"
v=e+", pots, j"
X="+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>"
x="t, ps, tk, b, zs, done, todo, sold, i, x, pots, j, ws"
NOW="(S.c_time(x) + Cl.unit(t) : U32)"
FULL="Cl.full(t)"
QS="S.c_ps(x)"
RUN=f"+run: M.No(U32.is_lt({NOW}, {FULL}))"
GOOD="+g: Good(t, ps, b, zs, x, pots, j, ws)"
ONE="+k: {S.c_k(x) == 1n : Nat}"
AFT=lambda a,c:f"U.after({QS}, ps, {CS}, i, {SI}, {a}, {c})"
HOW=(f"({{qs == {AFT('None{}','None{}')} : +List<B.Partner>}} & U.Kept(p, q, ps, i, {SI}, {W}, {NOW}, {FULL}, qs, out)) |\n"
 f"    ({{qs == {AFT('Some{U.partner_to(q)}','Some{U.partner_to(p)}')} : +List<B.Partner>}} & (P.Moving(p, q, ps, {CS}, i, {SI}) & P.Went(p, q, ps, tk, i, {SI}, {W}, {NOW}, {FULL}, qs, out)))")
STEP=lambda r:f"LiftStep({x}, {r})"
CAN=f"U.can({QS}, ps, {CS}, i, {SI})"
src=f'''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveEight.bend as Ei
import ./FivePull.bend as P
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetArm.bend as Ar
import ./NetClock.bend as Cl
import ./NetFlow.bend as Fl
import ./NetHaul.bend as H
import ./NetKin.bend as K
import ./NetLand.bend as L
import ./NetLook.bend as Lo
import ./NetPut.bend as Pu
import ./NetRope.bend as R
import ./NetSeam.bend as N
import ./NetShut.bend as Sh
import ./NetState.bend as S
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# The visit of an unloader for silicon in any print: it stands between some
# smelters, which only give, and one belt behind it, which only takes. It moves
# one silicon, or its timer isn't full, or the belt is shut or the smelters are empty.

# ---- The plan ----

def pick(b: Bool, y: Bool, n: Bool) -> Bool:
  match b:
    case True{{}}:
      y
    case False{{}}:
      n

# The belt j is entered from behind; what else stands there is one of the smelters or dull.
def seat_ok(+ks: +List<S.Role>, +ps: +List<B.Part>, +pots: +List<Nat>, +j: Nat, +to: Nat, +dir: Game.Rot) -> Bool:
  pick(Nat.is_eq(to, j), L.straight_in(L.Belts{{}}, dir, List.get(&2, B.Part, ps, to)), Lo.known(ks, pots, to))

def seats_ok(+ks: +List<S.Role>, +ps: +List<B.Part>, +pots: +List<Nat>, +j: Nat, ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{{}}:
      True{{}}
    case Con{{B.Way{{+to, +dir}}, r}}:
      seat_ok(ks, ps, pots, j, to, dir) && seats_ok(ks, ps, pots, j, r)

def pots_ok(+ks: +List<S.Role>, +j: Nat, pots: +List<Nat>) -> Bool:
  match pots:
    case Nil{{}}:
      True{{}}
    case Con{{+k, r}}:
      (Bool.not(Nat.is_eq(k, j)) && L.hits(L.Smelters{{}}, List.get(&2, S.Role, ks, k))) && pots_ok(ks, j, r)

def Plan(+ks: +List<S.Role>, +ps: +List<B.Part>, +pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>) -> Data:
  M.Both(M.Yes(seats_ok(ks, ps, pots, j, ws)), M.Both(M.Yes(L.hits(L.Belts{{}}, List.get(&2, S.Role, ks, j))), M.Both(M.Yes(pots_ok(ks, j, pots)), M.Yes(H.pair(Con{{j, pots}})))))

# Its list of neighbours: only these, and all of them.
def Team(+pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>, +ps: +List<B.Partner>) -> Data:
  M.Both(M.Yes(K.ways(ws, ps)), M.Yes(K.all_has(Con{{j, pots}}, ps)))

def Good(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +x: S.Claw, +pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>) -> Data:
  M.Both(S.Fits(t, {KS}, ps), M.Both(Plan({KS}, ps, pots, j, ws), Team(pots, j, ws, {QS})))

def seat_on(b: Bool, +ks: +List<S.Role>, +ps: +List<B.Part>, +pots: +List<Nat>, +j: Nat, +to: Nat, +dir: Game.Rot, +a: Nat, +d: Game.Rot, +r: +List<B.Way>, +q: {{(Nat.is_eq(to, a) && B.same_rot(dir, d)) == b : Bool}}, +c: M.Yes(seat_ok(ks, ps, pots, j, a, d)), +e: M.Yes(b || K.is_way(to, dir, r)),
  more: @h:M.Yes(K.is_way(to, dir, r)) -> M.Yes(seat_ok(ks, ps, pots, j, to, dir))) -> M.Yes(seat_ok(ks, ps, pots, j, to, dir)):
  match b:
    case True{{}}:
      %Equal.sym(Nat, to, a, A.eq_of_is_eq(to, a, L.and_l(Nat.is_eq(to, a), B.same_rot(dir, d), q))) : M.Yes(seat_ok(ks, ps, pots, j, _, dir))
      %Equal.sym(Game.Rot, dir, d, Ei.rot_is(dir, d, L.and_r(Nat.is_eq(to, a), B.same_rot(dir, d), q))) : M.Yes(seat_ok(ks, ps, pots, j, a, _))
      c
    case False{{}}:
      more(e)

def seat_way(+ks: +List<S.Role>, +ps: +List<B.Part>, +pots: +List<Nat>, +j: Nat, ws: +List<B.Way>, +to: Nat, +dir: Game.Rot, +c: M.Yes(seats_ok(ks, ps, pots, j, ws)), +e: M.Yes(K.is_way(to, dir, ws))) -> M.Yes(seat_ok(ks, ps, pots, j, to, dir)):
  match ws:
    case Nil{{}}:
      Empty.absurd(M.Yes(seat_ok(ks, ps, pots, j, to, dir)), A.false_true(e))
    case Con{{B.Way{{+a, +d}}, +r}}:
      seat_on(Nat.is_eq(to, a) && B.same_rot(dir, d), ks, ps, pots, j, to, dir, a, d, r, {{==}}, L.and_l(seat_ok(ks, ps, pots, j, a, d), seats_ok(ks, ps, pots, j, r), c), e,
        h => seat_way(ks, ps, pots, j, r, to, dir, L.and_r(seat_ok(ks, ps, pots, j, a, d), seats_ok(ks, ps, pots, j, r), c), h))

# ---- What it sees ----

def opens(+x: S.Slab) -> Bool:
  B.taken(B.belt_in(M.open(S.s_low(x), False{{}}) && True{{}}, S.s_load(x), {SI}, M.entry(False{{}}), S.s_low(x)))

def Pot({E}, +pots: +List<Nat>, +p: B.Partner) -> Data:
  Sigma<&2, &2, S.Stove, +y => M.Both(M.Yes(L.among({TO}, pots)), M.Both({G(TO,"S.OnStove{y}")}, M.Both(M.No(B.takes_of({LOOK})), {{B.gives_of({LOOK}) == Bool.not(Nat.is_eq(S.v_made(y), 0n)) : Bool}})))>

def Belt({E}, +j: Nat, +p: B.Partner) -> Data:
  Sigma<&2, &2, S.Slab, +y => M.Both({{{TO} == j : Nat}}, M.Both({G(TO,"S.OnSlab{y}")}, M.Both(M.Yes(L.straight_in(L.Belts{{}}, U.partner_dir(p), {PART(TO)})), M.Both(M.No(B.gives_of({LOOK})), {{B.takes_of({LOOK}) == opens(y) : Bool}}))))>

def View({V}, +p: B.Partner) -> Data:
  Either<&2, &2, Belt({e}, j, p), Either<&2, &2, Pot({e}, pots, p), Lo.Dull({LOOK})>>

def pot_face(+t: M.Timing, y: S.Stove, +near: +List<B.Way>, +b: N.Beat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, p: B.Partner) ->
    M.Both(M.No(B.takes_of(Lo.face(parts, cells, me, {SI}, p, Some{{S.oven(t, near)}}, Some{{S.cell(b, S.OnStove{{y}})}}))), {{B.gives_of(Lo.face(parts, cells, me, {SI}, p, Some{{S.oven(t, near)}}, Some{{S.cell(b, S.OnStove{{y}})}})) == Bool.not(Nat.is_eq(S.v_made(y), 0n)) : Bool}}):
  match y p:
    case S.Stove{{coal, sand, +made, prog, turn, left, seen, did, from}} B.Partner{{+to, +dir, u}}:
      ({{==}}, {{==}})

def Lane_seen(+parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +b: N.Beat, +y: S.Slab, +rot: Game.Rot, +front: Maybe<&2, Nat>, +p: B.Partner) -> Data:
  M.Both(M.No(B.gives_of(Lo.face(parts, cells, me, {SI}, p, Some{{S.road(rot, front)}}, Some{{S.cell(b, S.OnSlab{{y}})}}))), {{B.takes_of(Lo.face(parts, cells, me, {SI}, p, Some{{S.road(rot, front)}}, Some{{S.cell(b, S.OnSlab{{y}})}})) == opens(y) : Bool}})

def lane_ends(e: M.Exit, +y: S.Slab, +belt: Bool, +st: M.Yes(M.straight(e))) -> {{B.taken(B.belt_take(e, False{{}}, belt, S.s_load(y), {SI}, S.s_low(y))) == opens(y) : Bool}}:
  match e:
    case M.Wall{{}}:
      Empty.absurd({{False{{}} == opens(y) : Bool}}, A.false_true(st))
    case M.Sink{{}}:
      Empty.absurd({{False{{}} == opens(y) : Bool}}, A.false_true(st))
    case M.Into{{+h, True{{}}}}:
      Empty.absurd({{B.taken(B.belt_take(M.Into{{h, True{{}}}}, False{{}}, belt, S.s_load(y), {SI}, S.s_low(y))) == opens(y) : Bool}}, A.false_true(st))
    case M.Into{{+h, False{{}}}}:
      {{==}}

def lane_face(+parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +b: N.Beat, y: S.Slab, +rot: Game.Rot, +front: Maybe<&2, Nat>, p: B.Partner, +st: M.Yes(M.straight(M.meet(0n, U.partner_dir(p), rot)))) -> Lane_seen(parts, cells, me, b, y, rot, front, p):
  match y p:
    case S.Slab{{+load, +low, +nap, +due, +seen}} B.Partner{{+to, +dir, u}}:
      ({{==}}, lane_ends(M.meet(0n, dir, rot), S.Slab{{load, low, nap, due, seen}}, B.belt_of(B.plain(me)), st))

def pot_go({V}, +p: B.Partner, +am: M.Yes(L.among({TO}, pots)), +s: S.Spot, +g: {G(TO,"s")}, isk: Pu.Is_stove(s), f: S.Fitted(t, S.AStove{{}}, {PART(TO)})) -> Pot({e}, pots, p):
  (+y, +e) = isk
  (+q, (+gq, ft)) = f
  +g1 = {{(%e : {G(TO,"_")}
    g) : {G(TO,"S.OnStove{y}")}}}
  +h = {{Lo.face_as(ps, {CS}, i, {SI}, p, S.oven(t, S.near_of(q)), S.cell(b, S.OnStove{{y}}), (%ft : {{{PART(TO)} == Some{{_}} : Maybe<&2, B.Part>}}
      gq), S.get_cell(b, zs, {TO}, S.OnStove{{y}}, g1)) : {{{LOOK} == Lo.face(ps, {CS}, i, {SI}, p, Some{{S.oven(t, S.near_of(q))}}, Some{{S.cell(b, S.OnStove{{y}})}}) : B.Stat}}}}
  (y, (am, (g1, (%Equal.sym(B.Stat, {LOOK}, Lo.face(ps, {CS}, i, {SI}, p, Some{{S.oven(t, S.near_of(q))}}, Some{{S.cell(b, S.OnStove{{y}})}}), h) : M.Both(M.No(B.takes_of(_)), {{B.gives_of(_) == Bool.not(Nat.is_eq(S.v_made(y), 0n)) : Bool}})
    pot_face(t, y, S.near_of(q), b, ps, {CS}, i, p)))))

def pot_at({V}, +p: B.Partner, +am: M.Yes(L.among({TO}, pots)), sn: Pu.Seen(zs, {TO}, S.AStove{{}}), +f: S.Fitted(t, S.AStove{{}}, {PART(TO)})) -> Pot({e}, pots, p):
  (+s, (+g, k)) = sn
  pot_go({v}, p, am, s, g, Pu.is_stove(s, k), f)

def straight_as(+dir: Game.Rot, +got: Maybe<&2, B.Part>, +q: B.Part, +e: {{got == Some{{q}} : Maybe<&2, B.Part>}}, +st: M.Yes(L.straight_in(L.Belts{{}}, dir, got))) -> M.Yes(M.straight(M.meet(0n, dir, S.rot_of(q)))):
  (%e : M.Yes(L.straight_in(L.Belts{{}}, dir, _))
    st)

def belt_go({V}, +p: B.Partner, +am: {{{TO} == j : Nat}}, +st: M.Yes(L.straight_in(L.Belts{{}}, U.partner_dir(p), {PART(TO)})), +s: S.Spot, +g: {G(TO,"s")}, isk: Pu.Is_slab(s), f: S.Fitted(t, S.ASlab{{}}, {PART(TO)})) -> Belt({e}, j, p):
  (+y, +e) = isk
  (+q, (+gq, ft)) = f
  +g1 = {{(%e : {G(TO,"_")}
    g) : {G(TO,"S.OnSlab{y}")}}}
  +h = {{Lo.face_as(ps, {CS}, i, {SI}, p, S.road(S.rot_of(q), S.front_of(q)), S.cell(b, S.OnSlab{{y}}), (%ft : {{{PART(TO)} == Some{{_}} : Maybe<&2, B.Part>}}
      gq), S.get_cell(b, zs, {TO}, S.OnSlab{{y}}, g1)) : {{{LOOK} == Lo.face(ps, {CS}, i, {SI}, p, Some{{S.road(S.rot_of(q), S.front_of(q))}}, Some{{S.cell(b, S.OnSlab{{y}})}}) : B.Stat}}}}
  (y, (am, (g1, (st, (%Equal.sym(B.Stat, {LOOK}, Lo.face(ps, {CS}, i, {SI}, p, Some{{S.road(S.rot_of(q), S.front_of(q))}}, Some{{S.cell(b, S.OnSlab{{y}})}}), h) : M.Both(M.No(B.gives_of(_)), {{B.takes_of(_) == opens(y) : Bool}})
    lane_face(ps, {CS}, i, b, y, S.rot_of(q), S.front_of(q), p, straight_as(U.partner_dir(p), {PART(TO)}, q, gq, st)))))))

def belt_at({V}, +p: B.Partner, +am: {{{TO} == j : Nat}}, +st: M.Yes(L.straight_in(L.Belts{{}}, U.partner_dir(p), {PART(TO)})), sn: Pu.Seen(zs, {TO}, S.ASlab{{}}), +f: S.Fitted(t, S.ASlab{{}}, {PART(TO)})) -> Belt({e}, j, p):
  (+s, (+g, k)) = sn
  belt_go({v}, p, am, st, s, g, Pu.is_slab(s, k), f)

def pot_view(a: Bool, {V}, +p: B.Partner, +fits: S.Fits(t, {KS}, ps), +q: {{(L.among({TO}, pots) && L.hits(L.Smelters{{}}, {ROLE(TO)})) == a : Bool}}, +e: M.Yes(a || Lo.dull({ROLE(TO)}))) -> Either<&2, &2, Pot({e}, pots, p), Lo.Dull({LOOK})>:
  match a:
    case True{{}}:
      +e1 = {{L.hits_is(L.Smelters{{}}, {ROLE(TO)}, L.and_r(L.among({TO}, pots), L.hits(L.Smelters{{}}, {ROLE(TO)}), q)) : {{{ROLE(TO)} == Some{{S.AStove{{}}}} : Maybe<&2, S.Role>}}}}
      Inl{{pot_at({v}, p, L.and_l(L.among({TO}, pots), L.hits(L.Smelters{{}}, {ROLE(TO)}), q), Pu.seen(zs, {TO}, S.AStove{{}}, e1), S.fit_get(t, {KS}, ps, {TO}, S.AStove{{}}, fits, e1))}}
    case False{{}}:
      Inr{{Lo.dulls(t, ps, b, zs, i, {SI}, p, fits, e)}}

def view_go(a: Bool, {V}, +p: B.Partner, +fits: S.Fits(t, {KS}, ps), +hj: M.Yes(L.hits(L.Belts{{}}, {ROLE("j")})), +q: {{Nat.is_eq({TO}, j) == a : Bool}}, +e: M.Yes(pick(a, L.straight_in(L.Belts{{}}, U.partner_dir(p), {PART(TO)}), Lo.known({KS}, pots, {TO})))) -> View({v}, p):
  match a:
    case True{{}}:
      +pj = {{A.eq_of_is_eq({TO}, j, q) : {{{TO} == j : Nat}}}}
      +e1 = {{(%Equal.sym(Nat, {TO}, j, pj) : {{List.get(&2, S.Role, {KS}, _) == Some{{S.ASlab{{}}}} : Maybe<&2, S.Role>}}
        L.hits_is(L.Belts{{}}, {ROLE("j")}, hj)) : {{{ROLE(TO)} == Some{{S.ASlab{{}}}} : Maybe<&2, S.Role>}}}}
      Inl{{belt_at({v}, p, pj, e, Pu.seen(zs, {TO}, S.ASlab{{}}, e1), S.fit_get(t, {KS}, ps, {TO}, S.ASlab{{}}, fits, e1))}}
    case False{{}}:
      Inr{{pot_view(L.among({TO}, pots) && L.hits(L.Smelters{{}}, {ROLE(TO)}), {v}, p, fits, {{==}}, e)}}

def g_fits(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +x: S.Claw, +pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>, h: Good(t, ps, b, zs, x, pots, j, ws)) -> S.Fits(t, {KS}, ps):
  (a, r) = h
  a

def g_belt(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +x: S.Claw, +pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>, h: Good(t, ps, b, zs, x, pots, j, ws)) -> M.Yes(L.hits(L.Belts{{}}, {ROLE("j")})):
  (a, ((c, (d, r)), s)) = h
  d

def g_pots(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +x: S.Claw, +pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>, h: Good(t, ps, b, zs, x, pots, j, ws)) -> M.Yes(pots_ok({KS}, j, pots)):
  (a, ((c, (d, (e, f))), s)) = h
  e

def g_pair(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +x: S.Claw, +pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>, h: Good(t, ps, b, zs, x, pots, j, ws)) -> M.Yes(H.pair(Con{{j, pots}})):
  (a, ((c, (d, (e, f))), s)) = h
  f

def g_team(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +x: S.Claw, +pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>, h: Good(t, ps, b, zs, x, pots, j, ws)) -> Team(pots, j, ws, {QS}):
  (a, (c, s)) = h
  s

def view(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +i: Nat, +x: S.Claw, +pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>, {GOOD}, +p: B.Partner, m: U.Of(p, {QS})) -> View({v}, p):
  view_go(Nat.is_eq({TO}, j), {v}, p, g_fits(t, ps, b, zs, x, pots, j, ws, g), g_belt(t, ps, b, zs, x, pots, j, ws, g), {{==}},
    seat_way({KS}, ps, pots, j, ws, {TO}, U.partner_dir(p), M.fst(M.Yes(seats_ok({KS}, ps, pots, j, ws)), M.Both(M.Yes(L.hits(L.Belts{{}}, {ROLE("j")})), M.Both(M.Yes(pots_ok({KS}, j, pots)), M.Yes(H.pair(Con{{j, pots}})))), M.fst(Plan({KS}, ps, pots, j, ws), Team(pots, j, ws, {QS}), M.snd(S.Fits(t, {KS}, ps), M.Both(Plan({KS}, ps, pots, j, ws), Team(pots, j, ws, {QS})), g))),
      K.ways_of(ws, p, {QS}, M.fst(M.Yes(K.ways(ws, {QS})), M.Yes(K.all_has(Con{{j, pots}}, {QS})), g_team(t, ps, b, zs, x, pots, j, ws, g)), m)))

# ---- Who takes and who gives ----

def takes_belt({V}, +p: B.Partner, +tp: M.Yes(B.takes_of({LOOK})), h: View({v}, p)) -> Belt({e}, j, p):
  match h:
    case Inl{{y}}:
      y
    case Inr{{Inl{{y}}}}:
      (+z, (a, (c, (d, f)))) = y
      Empty.absurd(Belt({e}, j, p), U.yes_no(B.takes_of({LOOK}), tp, d))
    case Inr{{Inr{{y}}}}:
      (c, d) = y
      Empty.absurd(Belt({e}, j, p), U.yes_no(B.takes_of({LOOK}), tp, d))

def gives_pot({V}, +p: B.Partner, +tp: M.Yes(B.gives_of({LOOK})), h: View({v}, p)) -> Pot({e}, pots, p):
  match h:
    case Inl{{y}}:
      (+z, (a, (c, (d, (f, k))))) = y
      Empty.absurd(Pot({e}, pots, p), U.yes_no(B.gives_of({LOOK}), tp, f))
    case Inr{{Inl{{y}}}}:
      y
    case Inr{{Inr{{y}}}}:
      (c, d) = y
      Empty.absurd(Pot({e}, pots, p), U.yes_no(B.gives_of({LOOK}), tp, c))

# ---- What the visit gives ----

def spent(x: S.Stove) -> S.Stove:
  match x:
    case S.Stove{{coal, sand, made, prog, turn, left, seen, did, from}}:
      S.Stove{{coal, sand, Nat.sub(made, 1n), prog, turn, left, seen, did, from}}

def Dry(+zs: +List<S.Spot>, +c: Nat) -> Data:
  Sigma<&2, &2, S.Stove, +y => M.Both({G("c","S.OnStove{y}")}, {{S.v_made(y) == 0n : Nat}})>

def Dries(+zs: +List<S.Spot>, pots: +List<Nat>) -> Data:
  match pots:
    case Nil{{}}:
      Unit
    case Con{{+c, r}}:
      M.Both(Dry(zs, c), Dries(zs, r))

# Nothing moved: the timer runs, or the belt is shut, or the smelters are empty.
def Waits(+zs: +List<S.Spot>, +pots: +List<Nat>, +j: Nat, +k: Nat, +k1: Nat) -> Data:
  Either<&2, &2, M.Both(T.Le(1n, k1), {{k == 1n+k1 : Nat}}), M.Both(M.Both({{k == 1n : Nat}}, {{k1 == 1n : Nat}}), Either<&2, &2, Sh.Jam(zs, j), Dries(zs, pots)>)>

# One silicon goes from smelter c to the belt.
def Sends(+zs: +List<S.Spot>, +todo: +List<Nat>, +pots: +List<Nat>, +j: Nat, +ys: +List<S.Spot>, +td: +List<Nat>) -> Data:
  Sigma<&2, &2, Nat, +c => Sigma<&2, &2, S.Stove, +y => Sigma<&2, &2, S.Slab, +z => Sigma<&2, &2, M.Load, +load =>
    M.Both(M.Yes(L.among(c, pots)), M.Both(M.No(Nat.is_eq(j, c)), M.Both({G("c","S.OnStove{y}")}, M.Both(T.Le(1n, S.v_made(y)), M.Both({G("j","S.OnSlab{z}")}, M.Both(M.Yes(M.open(S.s_low(z), False{{}})), M.Both({{M.push(S.s_load(z), {SI}, M.entry(False{{}})) == Some{{load}} : Maybe<&2, M.Load>}},
      M.Both({{ys == S.set(c, S.OnStove{{spent(y)}}, S.set(j, S.OnSlab{{Pu.loaded(z, load)}}, zs)) : +List<S.Spot>}}, {{td == M.wake(Nat.is_eq(S.s_nap(z), 60n), j, todo) : +List<Nat>}}))))))))>>>>

def How(+zs: +List<S.Spot>, +todo: +List<Nat>, +pots: +List<Nat>, +j: Nat, +k: Nat, +k1: Nat, +ys: +List<S.Spot>, +td: +List<Nat>) -> Data:
  Either<&2, &2, M.Both({{ys == zs : +List<S.Spot>}}, M.Both({{td == todo : +List<Nat>}}, Waits(zs, pots, j, k, k1))), M.Both({{k == 1n : Nat}}, M.Both(M.Both(T.Le(5n, k1), T.Le(k1, 6n)), Sends(zs, todo, pots, j, ys, td)))>

def LiftStep({X}, +r: B.Work) -> Data:
  Sigma<&2, &2, U32, +time => Sigma<&2, &2, M.Item, +last => Sigma<&2, &2, +List<B.Partner>, +qs => Sigma<&2, &2, Nat, +k1 => Sigma<&2, &2, +List<S.Spot>, +ys => Sigma<&2, &2, +List<Nat>, +td =>
    M.Both({{r == S.work(b, S.set(i, S.OnClaw{{Ar.claw(x, time, last, qs, k1, S.c_us(x))}}, ys), i <> done, td, sold) : B.Work}},
      M.Both(Team(pots, j, ws, qs), M.Both(Cl.Clock(Cl.unit(t), {FULL}, time, k1), How(zs, todo, pots, j, S.c_k(x), k1, ys, td))))>>>>>>

def winds({X}, {GOOD}, +e: Cl.Wound(Cl.unit(t), {FULL}, S.c_time(x), S.c_k(x))) -> {STEP(f"B.settle(i, B.Moved{{B.Lift{{{NOW}, S.c_last(x), {QS}}}, {W}}})")}:
  (+q, (+k, c)) = e
  ({NOW}, (S.c_last(x), ({QS}, (1n+q, (zs, (todo, (Ar.claw_back(b, zs, done, todo, sold, i, x, {NOW}, S.c_last(x), {QS}, 1n+q, S.c_us(x)),
    (g_team(t, ps, b, zs, x, pots, j, ws, g), (c, Inl{{({{==}}, ({{==}}, Inl{{(A.zero_le(q), k)}}))}})))))))))

# ---- Nothing can move ----

# The partner that stands for k.
def Guest(+k: Nat, +ps: +List<B.Partner>) -> Type:
  &p:B.Partner -> (U.Of(p, ps) & {{{TO} == k : Nat}})

def guest_on(+k: Nat, +y: B.Partner, +r: +List<B.Partner>, h: Guest(k, r)) -> Guest(k, Con{{y, r}}):
  (+p, a) = h
  (m, e) = a
  (p, (Inr{{m}}, e))

def guest_go(b: Bool, +k: Nat, +y: B.Partner, +r: +List<B.Partner>, +q: {{Nat.is_eq(U.partner_to(y), k) == b : Bool}}, +e: M.Yes(b || K.has(k, r)), more: @h:M.Yes(K.has(k, r)) -> Guest(k, r)) -> Guest(k, Con{{y, r}}):
  match b:
    case True{{}}:
      (y, (Inl{{{{==}}}}, A.eq_of_is_eq(U.partner_to(y), k, q)))
    case False{{}}:
      guest_on(k, y, r, more(e))

def guest(+k: Nat, ps: +List<B.Partner>, +e: M.Yes(K.has(k, ps))) -> Guest(k, ps):
  match ps:
    case Nil{{}}:
      Empty.absurd(Guest(k, Nil{{}}), A.false_true(e))
    case Con{{+y, +r}}:
      guest_go(Nat.is_eq(U.partner_to(y), k), k, y, r, {{==}}, e, h => guest(k, r, h))

# q gives and p takes, so it can.
def could({E}, +x: S.Claw, +p: B.Partner, +q: B.Partner, op: U.Of(p, {QS}), oq: U.Of(q, {QS}), +a: M.Yes(B.takes_of({LK("p")})), +c: M.Yes(B.gives_of({LK("q")})), +n: M.No(B.gives_of({LK("p")}))) -> M.Yes({CAN}):
  %R.bump_same(B.stats({QS}, ps, {CS}, i, {SI}), False{{}}, False{{}}) : M.Yes(_)
  Ei.could({LK("p")}, {LK("q")}, U.seen({QS}, ps, {CS}, i, {SI}), False{{}}, False{{}},
    z => U.yes_no(B.gives_of({LK("p")}), (%Equal.sym(B.Stat, {LK("p")}, {LK("q")}, z) : M.Yes(B.gives_of(_))
      c), n), U.looked(p, {QS}, ps, {CS}, i, {SI}, op), U.looked(q, {QS}, ps, {CS}, i, {SI}, oq), a, c)

def BeltAt({E}, +x: S.Claw, +j: Nat) -> Type:
  &p:B.Partner -> (U.Of(p, {QS}) & Belt({e}, j, p))

def PotAt({E}, +x: S.Claw, +pots: +List<Nat>, +c: Nat) -> Type:
  &p:B.Partner -> (U.Of(p, {QS}) & M.Both({{{TO} == c : Nat}}, Pot({e}, pots, p)))

def no_self(+k: Nat, +to: Nat, +e: {{to == k : Nat}}, +n: M.No(Nat.is_eq(to, k))) -> Empty:
  U.yes_no(Nat.is_eq(to, k), (%e : M.Yes(Nat.is_eq(to, _))
    A.is_eq_refl(to)), n)

'''
GD="+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +i: Nat, +x: S.Claw, +pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>, "+GOOD
gd="t, ps, b, zs, i, x, pots, j, ws, g"
g8="t, ps, b, zs, x, pots, j, ws, g"
A1="M.Yes(seats_ok(%s, ps, pots, j, ws))"%KS
src+=f"""
def seats_at({GD}, +p: B.Partner, m: U.Of(p, {QS})) -> M.Yes(seat_ok({KS}, ps, pots, j, {TO}, U.partner_dir(p))):
  seat_way({KS}, ps, pots, j, ws, {TO}, U.partner_dir(p), M.fst({A1}, M.Both(M.Yes(L.hits(L.Belts{{}}, {ROLE("j")})), M.Both(M.Yes(pots_ok({KS}, j, pots)), M.Yes(H.pair(Con{{j, pots}})))), M.fst(Plan({KS}, ps, pots, j, ws), Team(pots, j, ws, {QS}), M.snd(S.Fits(t, {KS}, ps), M.Both(Plan({KS}, ps, pots, j, ws), Team(pots, j, ws, {QS})), g))),
    K.ways_of(ws, p, {QS}, M.fst(M.Yes(K.ways(ws, {QS})), M.Yes(K.all_has(Con{{j, pots}}, {QS})), g_team({g8})), m))

def eq_yes(+a: Nat, +c: Nat, +e: {{a == c : Nat}}) -> M.Yes(Nat.is_eq(a, c)):
  %e : M.Yes(Nat.is_eq(a, _))
  A.is_eq_refl(a)

def belt_in(a: Bool, {V}, +p: B.Partner, +fits: S.Fits(t, {KS}, ps), +hj: M.Yes(L.hits(L.Belts{{}}, {ROLE("j")})), +pj: {{{TO} == j : Nat}}, +q: {{Nat.is_eq({TO}, j) == a : Bool}}, +e: M.Yes(pick(a, L.straight_in(L.Belts{{}}, U.partner_dir(p), {PART(TO)}), Lo.known({KS}, pots, {TO})))) -> Belt({e}, j, p):
  match a:
    case True{{}}:
      +e1 = {{(%Equal.sym(Nat, {TO}, j, pj) : {{List.get(&2, S.Role, {KS}, _) == Some{{S.ASlab{{}}}} : Maybe<&2, S.Role>}}
        L.hits_is(L.Belts{{}}, {ROLE("j")}, hj)) : {{{ROLE(TO)} == Some{{S.ASlab{{}}}} : Maybe<&2, S.Role>}}}}
      belt_at({v}, p, pj, e, Pu.seen(zs, {TO}, S.ASlab{{}}, e1), S.fit_get(t, {KS}, ps, {TO}, S.ASlab{{}}, fits, e1))
    case False{{}}:
      Empty.absurd(Belt({e}, j, p), U.yes_no(Nat.is_eq({TO}, j), eq_yes({TO}, j, pj), q))

def belt_two({GD}, +p: B.Partner, +pj: {{{TO} == j : Nat}}, ms: U.Of(p, {QS}) & U.Of(p, {QS})) -> BeltAt({e}, x, j):
  (m, n) = ms
  (p, (m, belt_in(Nat.is_eq({TO}, j), {v}, p, g_fits({g8}), g_belt({g8}), pj, {{==}}, seats_at({gd}, p, n))))

def belt_one({GD}, h: Guest(j, {QS})) -> BeltAt({e}, x, j):
  (+p, a) = h
  (m, +e) = a
  belt_two({gd}, p, e, K.of_twice(p, {QS}, m))

def belt_there({GD}) -> BeltAt({e}, x, j):
  belt_one({gd}, guest(j, {QS}, L.and_l(K.has(j, {QS}), K.all_has(pots, {QS}), M.snd(M.Yes(K.ways(ws, {QS})), M.Yes(K.all_has(Con{{j, pots}}, {QS})), g_team({g8})))))

def pot_one({GD}, +c: Nat, +ac: M.Yes(L.among(c, pots)), +hc: M.Yes(L.hits(L.Smelters{{}}, {ROLE("c")})), h: Guest(c, {QS})) -> PotAt({e}, x, pots, c):
  (+p, a) = h
  (m, +e) = a
  +e1 = {{(%Equal.sym(Nat, {TO}, c, e) : {{List.get(&2, S.Role, {KS}, _) == Some{{S.AStove{{}}}} : Maybe<&2, S.Role>}}
    L.hits_is(L.Smelters{{}}, {ROLE("c")}, hc)) : {{{ROLE(TO)} == Some{{S.AStove{{}}}} : Maybe<&2, S.Role>}}}}
  (p, (m, (e, pot_at({v}, p, (%Equal.sym(Nat, {TO}, c, e) : M.Yes(L.among(_, pots))
    ac), Pu.seen(zs, {TO}, S.AStove{{}}, e1), S.fit_get(t, {KS}, ps, {TO}, S.AStove{{}}, g_fits({g8}), e1)))))

def zero_of(n: Nat, +e: M.No(Bool.not(Nat.is_eq(n, 0n)))) -> {{n == 0n : Nat}}:
  match n:
    case 0n:
      {{==}}
    case 1n+m:
      Empty.absurd({{1n+m == 0n : Nat}}, A.true_false(e))

def dry_go(a: Bool, {E}, +x: S.Claw, +c: Nat, +p: B.Partner, +pc: {{{TO} == c : Nat}}, +q: B.Partner, op: U.Of(p, {QS}), oq: U.Of(q, {QS}), +y: S.Stove, +gy: {G(TO,"S.OnStove{y}")}, +gv: {{B.gives_of({LOOK}) == Bool.not(Nat.is_eq(S.v_made(y), 0n)) : Bool}},
  +tk: M.Yes(B.takes_of({LK("q")})), +ng: M.No(B.gives_of({LK("q")})), +no: M.No({CAN}), +ea: {{Bool.not(Nat.is_eq(S.v_made(y), 0n)) == a : Bool}}) -> Dry(zs, c):
  match a:
    case False{{}}:
      (y, ((%pc : {G("_","S.OnStove{y}")}
        gy), zero_of(S.v_made(y), ea)))
    case True{{}}:
      Empty.absurd(Dry(zs, c), U.yes_no({CAN}, could({e}, x, q, p, oq, op, tk, Equal.trans(Bool, B.gives_of({LOOK}), Bool.not(Nat.is_eq(S.v_made(y), 0n)), True{{}}, gv, ea), ng), no))

def dry_at({E}, +x: S.Claw, +pots: +List<Nat>, +c: Nat, +q: B.Partner, oq: U.Of(q, {QS}), +tk: M.Yes(B.takes_of({LK("q")})), +ng: M.No(B.gives_of({LK("q")})), +no: M.No({CAN}), h: PotAt({e}, x, pots, c)) -> Dry(zs, c):
  (+p, r) = h
  (m, r1) = r
  (+pc, (+y, (+am, (+gy, (+nt, gv))))) = r1
  dry_go(Bool.not(Nat.is_eq(S.v_made(y), 0n)), {e}, x, c, p, pc, q, m, oq, y, gy, gv, tk, ng, no, {{==}})

def sub_ok(+c: Nat, +j: Nat, +r: +List<Nat>, +ks: +List<S.Role>, +h: M.Yes(pots_ok(ks, j, Con{{c, r}}))) -> M.Yes(L.hits(L.Smelters{{}}, List.get(&2, S.Role, ks, c))):
  L.and_r(Bool.not(Nat.is_eq(c, j)), L.hits(L.Smelters{{}}, List.get(&2, S.Role, ks, c)), L.and_l(Bool.not(Nat.is_eq(c, j)) && L.hits(L.Smelters{{}}, List.get(&2, S.Role, ks, c)), pots_ok(ks, j, r), h))

def sub_on(+c: Nat, +j: Nat, +r: +List<Nat>, +ks: +List<S.Role>, +h: M.Yes(pots_ok(ks, j, Con{{c, r}}))) -> M.Yes(pots_ok(ks, j, r)):
  L.and_r(Bool.not(Nat.is_eq(c, j)) && L.hits(L.Smelters{{}}, List.get(&2, S.Role, ks, c)), pots_ok(ks, j, r), h)
"""
src+=f"""
# r: the rest of the smelters, m of them have been looked at.
def dry_two(+zs: +List<S.Spot>, +c: Nat, +r: +List<Nat>, +qs: +List<B.Partner>, +q: B.Partner, ms: U.Of(q, qs) & U.Of(q, qs), one: @h:U.Of(q, qs) -> Dry(zs, c), more: @h:U.Of(q, qs) -> Dries(zs, r)) -> Dries(zs, Con{{c, r}}):
  (m, n) = ms
  (one(m), more(n))

def all_in(r: +List<Nat>, +pots: +List<Nat>) -> Bool:
  match r:
    case Nil{{}}:
      True{{}}
    case Con{{+c, q}}:
      L.among(c, pots) && all_in(q, pots)

def in_more(r: +List<Nat>, +pots: +List<Nat>, +a: Nat, +h: M.Yes(all_in(r, pots))) -> M.Yes(all_in(r, Con{{a, pots}})):
  match r:
    case Nil{{}}:
      {{==}}
    case Con{{+c, +q}}:
      M.joined(L.among(c, Con{{a, pots}}), all_in(q, Con{{a, pots}}), Ei.yes_or_r(Nat.is_eq(c, a), L.among(c, pots), L.and_l(L.among(c, pots), all_in(q, pots), h)), in_more(q, pots, a, L.and_r(L.among(c, pots), all_in(q, pots), h)))

def in_self(pots: +List<Nat>) -> M.Yes(all_in(pots, pots)):
  match pots:
    case Nil{{}}:
      {{==}}
    case Con{{+a, +r}}:
      M.joined(L.among(a, Con{{a, r}}), all_in(r, Con{{a, r}}), Ei.yes_or_l(Nat.is_eq(a, a), L.among(a, r), A.is_eq_refl(a)), in_more(r, r, a, in_self(r)))

def dries({GD}, +q: B.Partner, +tk: M.Yes(B.takes_of({LK("q")})), +ng: M.No(B.gives_of({LK("q")})), +no: M.No({CAN}), r: +List<Nat>, oq: U.Of(q, {QS}), +hi: M.Yes(all_in(r, pots)), +ok: M.Yes(pots_ok({KS}, j, r)), +ha: M.Yes(K.all_has(r, {QS}))) -> Dries(zs, r):
  match r:
    case Nil{{}}:
      Unit{{}}
    case Con{{+c, +f}}:
      dry_two(zs, c, f, {QS}, q, K.of_twice(q, {QS}, oq),
        m => dry_at({e}, x, pots, c, q, m, tk, ng, no, pot_one({gd}, c, L.and_l(L.among(c, pots), all_in(f, pots), hi), sub_ok(c, j, f, {KS}, ok), guest(c, {QS}, L.and_l(K.has(c, {QS}), K.all_has(f, {QS}), ha)))),
        m => dries({gd}, q, tk, ng, no, f, m, L.and_r(L.among(c, pots), all_in(f, pots), hi), sub_on(c, j, f, {KS}, ok), L.and_r(K.has(c, {QS}), K.all_has(f, {QS}), ha)))

def stuck_go(a: Bool, {GD}, +no: M.No({CAN}), +p: B.Partner, op: U.Of(p, {QS}), +pj: {{{TO} == j : Nat}}, +y: S.Slab, +gy: {G(TO,"S.OnSlab{y}")}, +ng: M.No(B.gives_of({LOOK})), +tk: {{B.takes_of({LOOK}) == opens(y) : Bool}}, +ea: {{opens(y) == a : Bool}}) -> Either<&2, &2, Sh.Jam(zs, j), Dries(zs, pots)>:
  match a:
    case False{{}}:
      Inl{{(y, ((%pj : {G("_","S.OnSlab{y}")}
        gy), (%Equal.sym(Bool, opens(y), False{{}}, ea) : M.Yes(Bool.not(_))
        {{==}})))}}
    case True{{}}:
      Inr{{dries({gd}, p, Equal.trans(Bool, B.takes_of({LOOK}), opens(y), True{{}}, tk, ea), ng, no, pots, op, in_self(pots), g_pots({g8}), L.and_r(K.has(j, {QS}), K.all_has(pots, {QS}), M.snd(M.Yes(K.ways(ws, {QS})), M.Yes(K.all_has(Con{{j, pots}}, {QS})), g_team({g8}))))}}

def stuck({GD}, +no: M.No({CAN}), h: BeltAt({e}, x, j)) -> Either<&2, &2, Sh.Jam(zs, j), Dries(zs, pots)>:
  (+p, r) = h
  (m, r1) = r
  (+y, (+pj, (+gy, (+st, (+ng, tk))))) = r1
  stuck_go(opens(y), {gd}, no, p, m, pj, y, gy, ng, tk, {{==}})

def rests({X}, {GOOD}, {ONE}, +no: M.No({CAN}), {RUN}) -> {STEP(f"B.settle(i, B.Moved{{B.Lift{{M.lower({NOW}, {FULL}), S.c_last(x), {QS}}}, {W}}})")}:
  (M.lower({NOW}, {FULL}), (S.c_last(x), ({QS}, (1n, (zs, (todo, (Ar.claw_back(b, zs, done, todo, sold, i, x, M.lower({NOW}, {FULL}), S.c_last(x), {QS}, 1n, S.c_us(x)),
    (g_team({g8}), (Cl.stays(Cl.unit(t), {FULL}, S.c_time(x), run), Inl{{({{==}}, ({{==}}, Inr{{((k, {{==}}), stuck({gd}, no, belt_there({gd})))}}))}})))))))))

# ---- One silicon goes to the belt ----

def hand_road(+rot: Game.Rot, +front: Maybe<&2, Nat>, +ps: +List<B.Part>, +tk: B.Tick, +k: Nat, +c: B.Cell, +dir: Game.Rot, +f: B.From, +w: B.Work) ->
    {{B.hand(3n, ps, tk, Some{{k}}, Some{{S.road(rot, front)}}, Some{{c}}, dir, f, {SI}, w) == Mo.arrive(Some{{S.road(rot, front)}}, Some{{k}}, Some{{c}}, dir, f, {SI}, tk, w) : B.Work}}:
  {{==}}
"""

TK="M.wake(Nat.is_eq(S.s_nap(y), 60n), %s, todo)"
Z1=lambda k:f"S.set({k}, S.OnSlab{{Pu.loaded(y, load)}}, zs)"
HD=lambda q:f"P.handed(ps, tk, i, {SI}, {W}, {q}, dir)"
src+=f"""
def In_belt(+ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +k: Nat, +dir: Game.Rot, +y: S.Slab) -> Data:
  Sigma<&2, &2, M.Load, +load => M.Both(M.Yes(M.open(S.s_low(y), False{{}})), M.Both({{M.push(S.s_load(y), {SI}, M.entry(False{{}})) == Some{{load}} : Maybe<&2, M.Load>}},
    {{{HD("k")} == S.work(b, {Z1("k")}, done, {TK%"k"}, sold) : B.Work}}))>

def in_end(+ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +k: Nat, +dir: Game.Rot, +y: S.Slab, +e: M.Exit,
  +h: {{{HD("k")} == B.stored(B.belt_take(e, False{{}}, False{{}}, S.s_load(y), {SI}, S.s_low(y)), Nat.is_eq(S.s_nap(y), 60n), Some{{k}}, {W}) : B.Work}}, l: Pu.Lays(b, k, zs, done, todo, sold, False{{}}, y, e)) -> In_belt(ps, tk, b, zs, done, todo, sold, i, k, dir, y):
  (+load, (+op, (+pu, w))) = l
  (load, (op, (pu, Equal.trans(B.Work, {HD("k")}, B.stored(B.belt_take(e, False{{}}, False{{}}, S.s_load(y), {SI}, S.s_low(y)), Nat.is_eq(S.s_nap(y), 60n), Some{{k}}, {W}), S.work(b, {Z1("k")}, done, {TK%"k"}, sold), h, w))))

def in_belt(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +k: Nat, +dir: Game.Rot, +y: S.Slab, +g: {G("k","S.OnSlab{y}")}, +st: M.Yes(L.straight_in(L.Belts{{}}, dir, {PART("k")})), +op: M.Yes(opens(y)), f: S.Fitted(t, S.ASlab{{}}, {PART("k")})) ->
    In_belt(ps, tk, b, zs, done, todo, sold, i, k, dir, y):
  (+q, (+gq, ft)) = f
  +e = {{M.meet(0n, dir, S.rot_of(q)) : M.Exit}}
  +s1 = {{straight_as(dir, {PART("k")}, q, gq, st) : M.Yes(M.straight(e))}}
  +gp = {{(%ft : {{{PART("k")} == Some{{_}} : Maybe<&2, B.Part>}}
    gq) : {{{PART("k")} == Some{{S.road(S.rot_of(q), S.front_of(q))}} : Maybe<&2, B.Part>}}}}
  in_end(ps, tk, b, zs, done, todo, sold, i, k, dir, y, e,
    (%Equal.sym(Maybe<&2, B.Cell>, {CELL("k")}, Some{{S.cell(b, S.OnSlab{{y}})}}, S.get_cell(b, zs, k, S.OnSlab{{y}}, g)) :
        {{B.hand(3n, ps, tk, Some{{k}}, {PART("k")}, _, dir, B.plain(i), {SI}, {W}) == B.stored(B.belt_take(e, False{{}}, False{{}}, S.s_load(y), {SI}, S.s_low(y)), Nat.is_eq(S.s_nap(y), 60n), Some{{k}}, {W}) : B.Work}}
      %Equal.sym(Maybe<&2, B.Part>, {PART("k")}, Some{{S.road(S.rot_of(q), S.front_of(q))}}, gp) :
        {{B.hand(3n, ps, tk, Some{{k}}, _, Some{{S.cell(b, S.OnSlab{{y}})}}, dir, B.plain(i), {SI}, {W}) == B.stored(B.belt_take(e, False{{}}, False{{}}, S.s_load(y), {SI}, S.s_low(y)), Nat.is_eq(S.s_nap(y), 60n), Some{{k}}, {W}) : B.Work}}
      hand_road(S.rot_of(q), S.front_of(q), ps, tk, k, S.cell(b, S.OnSlab{{y}}), dir, B.plain(i), {W})),
    Pu.lay_is(b, k, zs, done, todo, sold, False{{}}, y, e, s1, (%Equal.sym(Bool, B.taken(B.belt_take(e, False{{}}, False{{}}, S.s_load(y), {SI}, S.s_low(y))), opens(y), lane_ends(e, y, False{{}}, s1)) : M.Yes(_)
      op)))

def spent_is(+b: N.Beat, y: S.Stove) -> {{B.less_one(Some{{S.cell(b, S.OnStove{{y}})}}, {SI}) == Some{{S.cell(b, S.OnStove{{spent(y)}})}} : Maybe<&2, B.Cell>}}:
  match y:
    case S.Stove{{coal, sand, made, prog, turn, left, seen, did, from}}:
      {{==}}

# It leaves the smelter at k.
def goes_out(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +k: Nat, +y: S.Stove, +now: U32, +full: U32, +qs: +List<B.Partner>, +g: {G("k","S.OnStove{y}")}) ->
    {{U.gone(k, {SI}, now, full, qs, {W}) == B.Moved{{B.Lift{{(now - full : U32), {SI}, qs}}, S.work(b, S.set(k, S.OnStove{{spent(y)}}, zs), done, todo, sold)}} : B.Moved}}:
  %Equal.sym(Maybe<&2, B.Cell>, {CELL("k")}, Some{{S.cell(b, S.OnStove{{y}})}}, S.get_cell(b, zs, k, S.OnStove{{y}}, g)) :
    {{B.Moved{{B.Lift{{(now - full : U32), {SI}, qs}}, B.stored(B.less_one(_, {SI}), False{{}}, Some{{k}}, {W})}} == B.Moved{{B.Lift{{(now - full : U32), {SI}, qs}}, S.work(b, S.set(k, S.OnStove{{spent(y)}}, zs), done, todo, sold)}} : B.Moved}}
  %Equal.sym(Maybe<&2, B.Cell>, B.less_one(Some{{S.cell(b, S.OnStove{{y}})}}, {SI}), Some{{S.cell(b, S.OnStove{{spent(y)}})}}, spent_is(b, y)) :
    {{B.Moved{{B.Lift{{(now - full : U32), {SI}, qs}}, B.stored(_, False{{}}, Some{{k}}, {W})}} == B.Moved{{B.Lift{{(now - full : U32), {SI}, qs}}, S.work(b, S.set(k, S.OnStove{{spent(y)}}, zs), done, todo, sold)}} : B.Moved}}
  Equal.cong(B.Work, B.Moved, z => B.Moved{{B.Lift{{(now - full : U32), {SI}, qs}}, z}}, B.stored(Some{{S.cell(b, S.OnStove{{spent(y)}})}}, False{{}}, Some{{k}}, {W}), S.work(b, S.set(k, S.OnStove{{spent(y)}}, zs), done, todo, sold), Ar.put_is(b, zs, done, todo, sold, k, S.OnStove{{spent(y)}}))

def pot_apart(+ks: +List<S.Role>, +j: Nat, r: +List<Nat>, +c: Nat, +h: M.Yes(pots_ok(ks, j, r)), +a: M.Yes(L.among(c, r))) -> M.No(Nat.is_eq(j, c)):
  match r:
    case Nil{{}}:
      Empty.absurd(M.No(Nat.is_eq(j, c)), A.false_true(a))
    case Con{{+k, +q}}:
      apart_go(Nat.is_eq(c, k), Nat.is_eq(j, c), ks, j, k, q, c, h, a, {{==}}, {{==}}, z => pot_apart(ks, j, q, c, sub_on(k, j, q, ks, h), z))
"""
src=src.replace("def pot_apart(", f"""def not_no(b: Bool, +e: M.Yes(Bool.not(b))) -> M.No(b):
  match b:
    case False{{}}:
      {{==}}
    case True{{}}:
      Empty.absurd(M.No(True{{}}), A.false_true(e))

def apart_go(a: Bool, d: Bool, +ks: +List<S.Role>, +j: Nat, +k: Nat, +q: +List<Nat>, +c: Nat, +h: M.Yes(pots_ok(ks, j, Con{{k, q}})), +am: M.Yes(a || L.among(c, q)), +ea: {{Nat.is_eq(c, k) == a : Bool}}, +ed: {{Nat.is_eq(j, c) == d : Bool}}, more: @h:M.Yes(L.among(c, q)) -> M.No(d)) -> M.No(d):
  match a d:
    case False{{}} d:
      more(am)
    case True{{}} False{{}}:
      {{==}}
    case True{{}} True{{}}:
      Empty.absurd(M.No(True{{}}), U.yes_no(Nat.is_eq(k, j), (%A.eq_of_is_eq(c, k, ea) : M.Yes(Nat.is_eq(_, j))
        %A.eq_of_is_eq(j, c, ed) : M.Yes(Nat.is_eq(_, j))
        A.is_eq_refl(j)), not_no(Nat.is_eq(k, j), L.and_l(Bool.not(Nat.is_eq(k, j)), L.hits(L.Smelters{{}}, List.get(&2, S.Role, ks, k)), L.and_l(Bool.not(Nat.is_eq(k, j)) && L.hits(L.Smelters{{}}, List.get(&2, S.Role, ks, k)), pots_ok(ks, j, q), h)))))

def pot_apart(""")

ZZ="S.set(c, S.OnStove{spent(y1)}, %s)"%Z1("j")
MOV=f"B.Moved{{B.Lift{{(now - full : U32), {SI}, qs}}, S.work(b, {ZZ}, done, {TK%'j'}, sold)}}"
src+=f"""
# The team after the step.
def team_after(+pots: +List<Nat>, +j: Nat, +ws: +List<B.Way>, +qs: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +a: Maybe<&2, Nat>, +c: Maybe<&2, Nat>, h: Team(pots, j, ws, qs)) -> Team(pots, j, ws, U.after(qs, parts, cells, me, {SI}, a, c)):
  (+w, k) = h
  (K.ways_keep(K.ways(ws, U.after(qs, parts, cells, me, {SI}, a, c)), ws, qs, parts, cells, me, {SI}, a, c, w, {{==}}), K.has_keep(Con{{j, pots}}, qs, parts, cells, me, {SI}, a, c, k))

def moves_is(+ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +j: Nat, +c: Nat, +dir: Game.Rot, +y: S.Slab, +y1: S.Stove, +load: M.Load, +now: U32, +full: U32, +qs: +List<B.Partner>, +ne: M.No(Nat.is_eq(j, c)), +g1: {G("c","S.OnStove{y1}")},
  +h: {{{HD("j")} == S.work(b, {Z1("j")}, done, {TK%"j"}, sold) : B.Work}}) -> {{U.gone(c, {SI}, now, full, qs, {HD("j")}) == {MOV} : B.Moved}}:
  %Equal.sym(B.Work, {HD("j")}, S.work(b, {Z1("j")}, done, {TK%"j"}, sold), h) : {{U.gone(c, {SI}, now, full, qs, _) == {MOV} : B.Moved}}
  goes_out(b, {Z1("j")}, done, {TK%"j"}, sold, c, y1, now, full, qs, Equal.trans(Maybe<&2, S.Spot>, S.get({Z1("j")}, c), S.get(zs, c), Some{{S.OnStove{{y1}}}}, S.get_past(zs, j, c, S.OnSlab{{Pu.loaded(y, load)}}, ne), g1))

def one_up(n: Nat, +h: M.Yes(Bool.not(Nat.is_eq(n, 0n)))) -> T.Le(1n, n):
  match n:
    case 0n:
      h
    case 1n+m:
      A.zero_le(m)

def ship_go({X}, {GOOD}, {ONE}, +dir: Game.Rot, +c: Nat, +y: S.Slab, +y1: S.Stove, +qs: +List<B.Partner>, +tm: Team(pots, j, ws, qs), +ac: M.Yes(L.among(c, pots)), +ne: M.No(Nat.is_eq(j, c)), +g0: {G("j","S.OnSlab{y}")}, +g1: {G("c","S.OnStove{y1}")}, +m1: T.Le(1n, S.v_made(y1)),
  inb: In_belt(ps, tk, b, zs, done, todo, sold, i, j, dir, y), ag: Cl.Again(Cl.unit(t), {FULL}, ({NOW} - {FULL} : U32))) -> {STEP(f"B.settle(i, U.gone(c, {SI}, {NOW}, {FULL}, qs, {HD('j')}))")}:
  (+load, (+op, (+pu, hh))) = inb
  (+k1, (+kk, clock)) = ag
  %Equal.sym(B.Moved, U.gone(c, {SI}, {NOW}, {FULL}, qs, {HD("j")}), {MOV.replace("now",NOW).replace("full",FULL)}, moves_is(ps, tk, b, zs, done, todo, sold, i, j, c, dir, y, y1, load, {NOW}, {FULL}, qs, ne, g1, hh)) : {STEP("B.settle(i, _)")}
  (({NOW} - {FULL} : U32), ({SI}, (qs, (k1, ({ZZ}, ({TK%"j"}, (Ar.claw_back(b, {ZZ}, done, {TK%"j"}, sold, i, x, ({NOW} - {FULL} : U32), {SI}, qs, k1, S.c_us(x)),
    (tm, (clock, Inr{{(k, (kk, (c, (y1, (y, (load, (ac, (ne, (g1, (m1, (g0, (op, (pu, ({{==}}, {{==}}))))))))))))))}})))))))))
"""

def GQ(q): return q
def HP(to,dr): return f"P.handed(ps, tk, i, {SI}, {W}, {to}, {dr})"
FT=f"{{B.first_taker(U.sorted({QS}, ps, {CS}, i, {SI})) == Some{{{LK('p')}}} : Maybe<&2, B.Stat>}}"
src+=f"""
def pulls({X}, {GOOD}, {ONE}, +tf: T.Le(T.val(S.c_time(x)), T.val({FULL})), {RUN}, +out: B.Moved, +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, bl: Belt({e}, j, p), po: Pot({e}, pots, q), +tp: M.Yes(B.takes_of({LK("p")})), +gq: M.Yes(B.gives_of({LK("q")})),
  how: {HOW}) -> {STEP("B.settle(i, out)")}:
  (+y, (+pj, (+gy, (+st, (+ng, tkk))))) = bl
  (+y1, (+am, (+gy1, (+nt, gv)))) = po
  match how:
    case Inl{{a}}:
      (qe, kept) = a
      (same, r) = kept
      (tq, oe) = r
      Empty.absurd({STEP("B.settle(i, out)")}, U.yes_no(B.takes_of({LK("q")}), tq, nt))
    case Inr{{a}}:
      (+qe, r) = a
      (mo, oe) = r
      %Equal.sym(B.Moved, out, U.gone(U.partner_to(q), {SI}, {NOW}, {FULL}, qs, {HP("U.partner_to(p)","U.partner_dir(p)")}), oe) : {STEP("B.settle(i, _)")}
      %Equal.sym(Nat, U.partner_to(p), j, pj) : {STEP("B.settle(i, U.gone(U.partner_to(q), "+SI+", "+NOW+", "+FULL+", qs, "+HP("_","U.partner_dir(p)")+"))")}
      +g0 = {{(%pj : {G("_","S.OnSlab{y}")}
        gy) : {G("j","S.OnSlab{y}")}}}
      +st1 = {{(%pj : M.Yes(L.straight_in(L.Belts{{}}, U.partner_dir(p), {PART("_")}))
        st) : M.Yes(L.straight_in(L.Belts{{}}, U.partner_dir(p), {PART("j")}))}}
      ship_go({x}, g, k, U.partner_dir(p), U.partner_to(q), y, y1, qs,
        (%Equal.sym(+List<B.Partner>, qs, {AFT('Some{U.partner_to(q)}','Some{U.partner_to(p)}')}, qe) : Team(pots, j, ws, _)
          team_after(pots, j, ws, {QS}, ps, {CS}, i, Some{{U.partner_to(q)}}, Some{{U.partner_to(p)}}, g_team({g8}))),
        am, pot_apart({KS}, j, pots, U.partner_to(q), g_pots({g8}), am), g0, gy1, one_up(S.v_made(y1), Equal.trans(Bool, Bool.not(Nat.is_eq(S.v_made(y1), 0n)), B.gives_of({LK("q")}), True{{}}, Equal.sym(Bool, B.gives_of({LK("q")}), Bool.not(Nat.is_eq(S.v_made(y1), 0n)), gv), gq)),
        in_belt(t, ps, tk, b, zs, done, todo, sold, i, j, U.partner_dir(p), y, g0, st1, Equal.trans(Bool, opens(y), B.takes_of({LK("p")}), True{{}}, Equal.sym(Bool, B.takes_of({LK("p")}), opens(y), tkk), tp), S.fit_get(t, {KS}, ps, j, S.ASlab{{}}, g_fits({g8}), L.hits_is(L.Belts{{}}, {ROLE("j")}, g_belt({g8})))),
        Cl.again(Cl.unit(t), {FULL}, S.c_time(x), Cl.pace(t), tf, run))

def pulled_go({X}, {GOOD}, {ONE}, +tf: T.Le(T.val(S.c_time(x)), T.val({FULL})), {RUN}, +out: B.Moved, +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, +tp: M.Yes(B.takes_of({LK("p")})), +gq: M.Yes(B.gives_of({LK("q")})), op: U.Of(p, {QS}), oq: U.Of(q, {QS}),
  how: {HOW}) -> {STEP("B.settle(i, out)")}:
  pulls({x}, g, k, tf, run, out, p, q, qs, takes_belt({v}, p, tp, view({gd}, p, op)), gives_pot({v}, q, gq, view({gd}, q, oq)), tp, gq, how)

def pulled({X}, {GOOD}, {ONE}, +tf: T.Le(T.val(S.c_time(x)), T.val({FULL})), {RUN}, +out: B.Moved, h: P.Pulled({QS}, ps, tk, i, {SI}, {W}, {NOW}, {FULL}, out)) -> {STEP("B.settle(i, out)")}:
  (+p, h1) = h
  (+q, h2) = h1
  (+qs, h3) = h2
  (ofs, h4) = h3
  (op, oq) = ofs
  (tg, h5) = h4
  (+tp, gq) = tg
  (fo, how) = h5
  pulled_go({x}, g, k, tf, run, out, p, q, qs, tp, gq, op, oq, how)

def acts(b1: Bool, {X}, {GOOD}, {ONE}, +tf: T.Le(T.val(S.c_time(x)), T.val({FULL})), {RUN}, +can: {{{CAN} == b1 : Bool}}) ->
    {STEP(f"B.settle(i, B.act(B.chosen(b1, {SI}, B.stats({QS}, ps, {CS}, i, {SI})), {NOW}, {FULL}, S.c_last(x), {QS}, ps, tk, i, {W}))")}:
  match b1:
    case False{{}}:
      rests({x}, g, k, can, run)
    case True{{}}:
      pulled({x}, g, k, tf, run, B.sorted_move({SI}, B.sort(B.bump(B.stats({QS}, ps, {CS}, i, {SI})), Nil{{}}), {NOW}, {FULL}, ps, tk, i, {W}),
        P.pull_is({QS}, ps, tk, i, {SI}, {W}, {NOW}, {FULL}, S.valves_at(t, b, zs, ps, g_fits({g8})), can))

def full_go({X}, {GOOD}, {RUN}, h: M.Both({{S.c_k(x) == 1n : Nat}}, T.Le(T.val(S.c_time(x)), T.val({FULL})))) ->
    {STEP(f"B.settle(i, B.act(B.chosen({CAN}, {SI}, B.stats({QS}, ps, {CS}, i, {SI})), {NOW}, {FULL}, S.c_last(x), {QS}, ps, tk, i, {W}))")}:
  (+k, tf) = h
  acts({CAN}, {x}, g, k, tf, run, {{==}})

def runs(r: Bool, {X}, {GOOD}, +cl: Cl.Clock(Cl.unit(t), {FULL}, S.c_time(x), S.c_k(x)), +run: {{U32.is_lt({NOW}, {FULL}) == r : Bool}}) ->
    {STEP(f"B.settle(i, B.lifting(False{{}}, r, Some{{{SI}}}, S.c_time(x), {NOW}, {FULL}, S.c_last(x), {QS}, ps, tk, i, {W}))")}:
  match r:
    case True{{}}:
      winds({x}, g, Cl.wound(Cl.unit(t), {FULL}, S.c_time(x), S.c_k(x), Cl.pace(t), cl, run))
    case False{{}}:
      full_go({x}, g, run, Cl.at_one(Cl.unit(t), {FULL}, S.c_time(x), S.c_k(x), Cl.pace(t), cl, run))

law lift_goes:
{"".join("  for "+a+chr(10) for a in re.split(r", (?=[+])",X))}  for +p: B.Part
  for +g: {G("i","S.OnClaw{x}")}
  for +q: {{{PART("i")} == Some{{p}} : Maybe<&2, B.Part>}}
  for +ft: S.Fit(t, S.AClaw{{{SI}}}, p)
  for +good: Good(t, ps, b, zs, x, pots, j, ws)
  for +cl: Cl.Clock(Cl.unit(t), {FULL}, S.c_time(x), S.c_k(x))
  {STEP("Or.next(ps, tk, S.work(b, zs, done, i <> todo, sold))")}

def lift_goes({x}, p, g, q, ft, good, cl):
  %Equal.sym(B.Work, Or.next(ps, tk, S.work(b, zs, done, i <> todo, sold)), B.settle(i, B.update(Some{{p}}, S.cell(b, S.OnClaw{{x}}), ps, tk, i, {W})), Fl.next_is(ps, tk, b, zs, done, i, todo, sold, S.OnClaw{{x}}, p, g, q)) : {STEP("_")}
  %Equal.sym(B.Part, p, B.lifter_part(t, Some{{{SI}}}), ft) : {STEP(f"B.settle(i, B.update(Some{{_}}, S.cell(b, S.OnClaw{{x}}), ps, tk, i, {W}))")}
  %Equal.sym(B.Moved, B.update(Some{{B.lifter_part(t, Some{{{SI}}})}}, S.cell(b, S.OnClaw{{x}}), ps, tk, i, {W}), B.lifting(Nat.is_lt(List.length(&2, B.Partner, {QS}), 2n), U32.is_lt({NOW}, {FULL}), Some{{{SI}}}, S.c_time(x), {NOW}, {FULL}, S.c_last(x), {QS}, ps, tk, i, {W}), Ar.update_is(t, ps, tk, b, i, {SI}, x, {W})) : {STEP("B.settle(i, _)")}
  %Equal.sym(Bool, Nat.is_lt(List.length(&2, B.Partner, {QS}), 2n), False{{}}, Ar.many(Con{{j, pots}}, {QS}, g_pair(t, ps, b, zs, x, pots, j, ws, good), M.snd(M.Yes(K.ways(ws, {QS})), M.Yes(K.all_has(Con{{j, pots}}, {QS})), g_team(t, ps, b, zs, x, pots, j, ws, good)))) :
    {STEP(f"B.settle(i, B.lifting(_, U32.is_lt({NOW}, {FULL}), Some{{{SI}}}, S.c_time(x), {NOW}, {FULL}, S.c_last(x), {QS}, ps, tk, i, {W}))")}
  runs(U32.is_lt({NOW}, {FULL}), {x}, good, cl, {{==}})
"""
open('/home/user/mindustry-wiki/model/NetLift.bend','w').write(src)
