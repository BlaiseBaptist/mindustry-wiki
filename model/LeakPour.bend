# The inlets' items at the start of a tick leave the quiet state quiet.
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
import ./LeakPair.bend as P
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakHollow.bend as H
import ./LeakStill.bend as R
import ./LeakSetup.bend as X
import ./Ports.bend as Po
import ./Rate.bend as Rate

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- One item from an inlet ----

def got_rel(got: Maybe<&2, B.Work>, +fix: Bool, +x: Nat, +w: B.Work, +v: B.Work, +e: {got == Some{v} : Maybe<&2, B.Work>}, r: V.RelM(fix, x, w, got)) -> V.Rel(fix, x, w, v):
  %e : V.RelM(fix, x, w, _)
  r

def gave(+fix: Bool, +x: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +op: Yes(V.open(fix, parts, x)), +h: Yes(V.beyond(fix, to, x))) -> S.Other(fix, x, w, v):
  +r = {got_rel(B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w), fix, x, w, v, eg, V.ripe_rel(ripe, fix, x, parts, op, t, to, dir, B.supply(back), item, w, h)) : V.Rel(fix, x, w, v)}
  (S.rel_keep(fix, x, w, v, r), S.rel_passed(fix, x, w, v, r))

def gave_drop(+x: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}) -> S.OtherD(x, w, v):
  +r = {V.rel_drop(x, w, v, got_rel(B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w), False{}, x, w, v, eg, V.ripe_rel(ripe, False{}, x, parts, {==}, t, to, dir, B.supply(back), item, w, {==}))) : V.RelD(x, w, v)}
  (S.reld_drop(x, w, v, r), S.dropped_passed(x, w, v, r))

def gave_once(+x: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +oo: O.Once(x, w)) -> O.Once(x, v):
  J.once_go(x, w, v, oo, gave_drop(x, ripe, parts, t, to, dir, back, item, w, v, eg))

def gave_alone(+x: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +u: Yes(V.lifts(V.cell(B.cells_of(w), x)))) -> J.Alone(x, w, v):
  J.alone_go(x, w, v, u, gave_drop(x, ripe, parts, t, to, dir, back, item, w, v, eg))

def gave_fine(l: Bool, m: Bool, +p: Nat, +x: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, h: Yes(Bool.not(l) || (m || S.shuns(V.cell(B.cells_of(w), p), x)))) -> Yes(Bool.not(l) || (m || S.shuns(V.cell(B.cells_of(v), p), x))):
  match l m:
    case False{} m:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      +q = {h : Yes(S.shuns(V.cell(B.cells_of(w), p), x))}
      W.alone_shuns(p, x, w, v, q, gave_alone(p, ripe, parts, t, to, dir, back, item, w, v, eg, W.shuns_lifts(V.cell(B.cells_of(w), p), x, q)))

def gave_avoids(z: Nat, +skip: +List<Nat>, +x: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +h: Yes(W.avoids(z, parts, B.cells_of(w), skip, x))) -> Yes(W.avoids(z, parts, B.cells_of(v), skip, x)):
  match z:
    case 0n:
      {==}
    case 1n++p:
      M.joined(W.fine(p, parts, B.cells_of(v), skip, x), W.avoids(p, parts, B.cells_of(v), skip, x),
        gave_fine(S.lifter(List.get(&2, B.Part, parts, p)), J.member(skip, p), p, x, ripe, parts, t, to, dir, back, item, w, v, eg, M.left(W.fine(p, parts, B.cells_of(w), skip, x), W.avoids(p, parts, B.cells_of(w), skip, x), h)),
        gave_avoids(p, skip, x, ripe, parts, t, to, dir, back, item, w, v, eg, M.right(W.fine(p, parts, B.cells_of(w), skip, x), W.avoids(p, parts, B.cells_of(w), skip, x), h)))

def gave_hollows(xs: +List<Nat>, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, h: R.Hollows(xs, w)) -> R.Hollows(xs, v):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (p, q) = h
      (H.dropped_hollow(x, w, v, p, gave_drop(x, ripe, parts, t, to, dir, back, item, w, v, eg)), gave_hollows(r, ripe, parts, t, to, dir, back, item, w, v, eg, q))

def gave_lift(+u: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +l: J.Lift(u, w)) -> J.Lift(u, v):
  G.alone_lift(u, w, v, l, gave_once(u, ripe, parts, t, to, dir, back, item, w, v, eg, G.lift_once(u, w, l)), gave_alone(u, ripe, parts, t, to, dir, back, item, w, v, eg, P.lift_yes(u, w, l)))

def gave_lifts(us: +List<Nat>, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, ls: J.Lifts(us, w)) -> J.Lifts(us, v):
  match us:
    case Nil{}:
      Unit{}
    case Con{+u, +r}:
      (l, m) = ls
      (gave_lift(u, ripe, parts, t, to, dir, back, item, w, v, eg, l), gave_lifts(r, ripe, parts, t, to, dir, back, item, w, v, eg, m))

def gave_young(us: +List<Nat>, +b: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, ls: J.Lifts(us, w)) -> {J.young(us, b, v) == J.young(us, b, w) : Nat}:
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      (l, m) = ls
      %Equal.sym(Bool, J.fresh(b, V.cell(B.cells_of(v), u), J.todo(u, v)), J.fresh(b, V.cell(B.cells_of(w), u), J.todo(u, w)), P.alone_fresh(b, u, w, v, gave_alone(u, ripe, parts, t, to, dir, back, item, w, v, eg, P.lift_yes(u, w, l)))) :
        {Nat.add(M.ones(_), J.young(r, b, v)) == Nat.add(M.ones(J.fresh(b, V.cell(B.cells_of(w), u), J.todo(u, w))), J.young(r, b, w)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(M.ones(J.fresh(b, V.cell(B.cells_of(w), u), J.todo(u, w))), z), J.young(r, b, v), J.young(r, b, w), gave_young(r, b, ripe, parts, t, to, dir, back, item, w, v, eg, m))

def mate_same(+n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +w: B.Work, +v: B.Work, +ek: {J.todo(k, v) == J.todo(k, w) : Nat}, +sp: {J.young(us, Q.bound(J.todo(k, w)), v) == J.young(us, Q.bound(J.todo(k, w)), w) : Nat}, h: Q.Mate(n, us, j, k, w), d: S.Other(False{}, j, w, v)) -> Q.Mate(n, us, j, k, v):
  (+m, +c) = h
  (x, +p) = d
  (+f, r) = x
  +kc = {Q.cooks_cored(Q.early(n), n, m, J.todo(k, w), J.todo(j, w), J.young(us, Q.bound(J.todo(k, w)), w), V.core(V.cell(B.cells_of(w), j)), c) : Q.Cored(V.core(V.cell(B.cells_of(w), j)))}
  +tj = {Q.todo_cored(j, w, v, kc, Q.fuller_cored(V.core(V.cell(B.cells_of(w), j)), V.core(V.cell(B.cells_of(v), j)), kc, f), p) : {J.todo(j, v) == J.todo(j, w) : Nat}}
  (m, (%Equal.sym(Nat, J.todo(k, v), J.todo(k, w), ek) : C.Cooks(Q.early(n), n, m, _, J.todo(j, v), J.young(us, Q.bound(_), v), V.core(V.cell(B.cells_of(v), j)))
    (%Equal.sym(Nat, J.todo(j, v), J.todo(j, w), tj) : C.Cooks(Q.early(n), n, m, J.todo(k, w), _, J.young(us, Q.bound(J.todo(k, w)), v), V.core(V.cell(B.cells_of(v), j)))
      C.cooks_up(Q.early(n), n, m, J.todo(k, w), J.todo(j, w), J.young(us, Q.bound(J.todo(k, w)), w), J.young(us, Q.bound(J.todo(k, w)), v), V.core(V.cell(B.cells_of(w), j)), V.core(V.cell(B.cells_of(v), j)),
        A.le_of_eq(J.young(us, Q.bound(J.todo(k, w)), w), J.young(us, Q.bound(J.todo(k, w)), v), Equal.sym(Nat, J.young(us, Q.bound(J.todo(k, w)), v), J.young(us, Q.bound(J.todo(k, w)), w), sp)), f, c))))

def gave_alive2(+n: Nat, +j: Nat, +us: +List<Nat>, +k: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +uk: Yes(V.lifts(V.cell(B.cells_of(w), k))), +oj: O.Once(j, w), +ls: J.Lifts(us, w), +av: Yes(W.avoids(List.length(&2, B.Part, parts), parts, B.cells_of(w), k <> us, j)), m: Q.Mate(n, us, j, k, w)) -> G.Alive(n, j, us, k, parts, v):
  ((gave_once(j, ripe, parts, t, to, dir, back, item, w, v, eg, oj), gave_lifts(us, ripe, parts, t, to, dir, back, item, w, v, eg, ls)), (gave_avoids(List.length(&2, B.Part, parts), k <> us, j, ripe, parts, t, to, dir, back, item, w, v, eg, av),
    mate_same(n, us, j, k, w, v, R.alone_todo(k, w, v, gave_alone(k, ripe, parts, t, to, dir, back, item, w, v, eg, uk)), gave_young(us, Q.bound(J.todo(k, w)), ripe, parts, t, to, dir, back, item, w, v, eg, ls), m, gave(False{}, j, ripe, parts, t, to, dir, back, item, w, v, eg, {==}, {==}))))

def gave_alive(+n: Nat, +j: Nat, +us: +List<Nat>, +k: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +uk: Yes(V.lifts(V.cell(B.cells_of(w), k))), h: G.Alive(n, j, us, k, parts, w)) -> G.Alive(n, j, us, k, parts, v):
  (h1, h2) = h
  (oj, ls) = h1
  (av, m) = h2
  gave_alive2(n, j, us, k, ripe, parts, t, to, dir, back, item, w, v, eg, uk, oj, ls, av, m)

def gave_alives(js: +List<G.Mated>, +n: Nat, +k: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +uk: Yes(V.lifts(V.cell(B.cells_of(w), k))), h: G.Alives(js, n, k, parts, w)) -> G.Alives(js, n, k, parts, v):
  match js:
    case Nil{}:
      Unit{}
    case Con{G.Mated{+j, +us}, +r}:
      (h1, h2) = h
      (gave_alive(n, j, us, k, ripe, parts, t, to, dir, back, item, w, v, eg, uk, h1), gave_alives(r, n, k, ripe, parts, t, to, dir, back, item, w, v, eg, uk, h2))

# Quiet but for the bill.
def Hush(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(M.Both(R.Still(i, o, k, parts, w), R.Turns(n, i, o, k, ps, w)), R.Around(n, k, js, xs, parts, w))

def gave_hush2(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, hi: U.Hidden(i, parts), ho: U.Hidden(o, parts), +fi: Yes(V.away(to, i)), +fo: Yes(V.away(to, o)),
  id: U.Idle(i, w), ba: U.Bare(o, w), +ui: U.Unlisted(i, k, parts, w), +uo: U.Unlisted(o, k, parts, w), +c: R.Clock(n, k, ps, w), +ok: O.Once(k, w), +oo: O.Once(o, w), +oi: O.Once(i, w), al: G.Alives(js, n, k, parts, w), hx: R.Hollows(xs, w)) -> Hush(n, i, o, k, ps, js, xs, parts, v):
  (i1, i2) = hi
  (o1, o2) = ho
  +uk = {R.clock_lifts(n, k, ps, w, c) : Yes(V.lifts(V.cell(B.cells_of(w), k)))}
  ((((U.idle_same(i, w, v, id, U.kept_cell(i, w, v, gave(True{}, i, ripe, parts, t, to, dir, back, item, w, v, eg, i2, fi))), U.bare_same(o, w, v, ba, U.kept_cell(o, w, v, gave(True{}, o, ripe, parts, t, to, dir, back, item, w, v, eg, o2, fo)))),
      (gave_avoids(List.length(&2, B.Part, parts), [k], i, ripe, parts, t, to, dir, back, item, w, v, eg, ui), gave_avoids(List.length(&2, B.Part, parts), [k], o, ripe, parts, t, to, dir, back, item, w, v, eg, uo))),
    ((R.clock_same(n, k, ps, w, v, c, gave_alone(k, ripe, parts, t, to, dir, back, item, w, v, eg, uk)), gave_once(k, ripe, parts, t, to, dir, back, item, w, v, eg, ok)), (gave_once(o, ripe, parts, t, to, dir, back, item, w, v, eg, oo), gave_once(i, ripe, parts, t, to, dir, back, item, w, v, eg, oi)))),
    (gave_alives(js, n, k, ripe, parts, t, to, dir, back, item, w, v, eg, uk, al), gave_hollows(xs, ripe, parts, t, to, dir, back, item, w, v, eg, hx)))

def gave_hush(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +hi: U.Hidden(i, parts), +ho: U.Hidden(o, parts), +fi: Yes(V.away(to, i)), +fo: Yes(V.away(to, o)), h: Hush(n, i, o, k, ps, js, xs, parts, w)) -> Hush(n, i, o, k, ps, js, xs, parts, v):
  (h1, ar) = h
  (st, tu) = h1
  (s1, s2) = st
  (id, ba) = s1
  (ui, uo) = s2
  (t1, t2) = tu
  (ck, ok) = t1
  (oo, oi) = t2
  (al, hx) = ar
  gave_hush2(n, i, o, k, ps, js, xs, ripe, parts, t, to, dir, back, item, w, v, eg, hi, ho, fi, fo, id, ba, ui, uo, ck, ok, oo, oi, al, hx)

# ---- All items of one inlet, and all inlets ----

# Quiet, and nothing is done yet.
def Eve(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(Hush(n, i, o, k, ps, js, xs, parts, w), {V.done_of(w) == Nil{} : +List<Nat>})

def EveF(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, f: B.Fill) -> Data:
  match f:
    case B.Fill{level, count, +w}:
      Eve(n, i, o, k, ps, js, xs, parts, w)

def rel_done(+w: B.Work, +v: B.Work, r: V.Rel(False{}, 0n, w, v)) -> {V.done_of(v) == V.done_of(w) : +List<Nat>}:
  ((a, b), c) = r
  a

def gave_eve(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +hi: U.Hidden(i, parts), +ho: U.Hidden(o, parts), +fi: Yes(V.away(to, i)), +fo: Yes(V.away(to, o)), h: Eve(n, i, o, k, ps, js, xs, parts, w)) -> Eve(n, i, o, k, ps, js, xs, parts, v):
  (h1, d) = h
  (gave_hush(n, i, o, k, ps, js, xs, ripe, parts, t, to, dir, back, item, w, v, eg, hi, ho, fi, fo, h1), Equal.trans(+List<Nat>, V.done_of(v), V.done_of(w), Nil{},
    rel_done(w, v, got_rel(B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w), False{}, 0n, w, v, eg, V.ripe_rel(ripe, False{}, 0n, parts, {==}, t, to, dir, B.supply(back), item, w, {==}))), d))

def fed_eve(got: Maybe<&2, B.Work>, +n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +level: Nat, +unit: Nat, +count: Nat, +e: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == got : Maybe<&2, B.Work>},
  +hi: U.Hidden(i, parts), +ho: U.Hidden(o, parts), +fi: Yes(V.away(to, i)), +fo: Yes(V.away(to, o)), h: Eve(n, i, o, k, ps, js, xs, parts, w)) -> EveF(n, i, o, k, ps, js, xs, parts, B.fed(got, level, unit, count, w)):
  match got:
    case Some{+v}:
      gave_eve(n, i, o, k, ps, js, xs, ripe, parts, t, to, dir, back, item, w, v, e, hi, ho, fi, fo, h)
    case None{}:
      h

def fill_go_eve(z: Nat, +n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, f: B.Fill, +hi: U.Hidden(i, parts), +ho: U.Hidden(o, parts), +fi: Yes(V.away(to, i)), +fo: Yes(V.away(to, o)), h: EveF(n, i, o, k, ps, js, xs, parts, f)) ->
    EveF(n, i, o, k, ps, js, xs, parts, B.fill.go(z, parts, t, to, dir, back, unit, item, f)):
  match z:
    case 0n:
      h
    case 1n+p:
      match f:
        case B.Fill{+level, +count, +w}:
          fill_go_eve(p, n, i, o, k, ps, js, xs, parts, t, to, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, to, dir, B.supply(back), item, w), level, unit, count, w), hi, ho, fi, fo,
            fed_eve(B.ripe_give(Nat.is_le(unit, level), parts, t, to, dir, B.supply(back), item, w), n, i, o, k, ps, js, xs, Nat.is_le(unit, level), parts, t, to, dir, back, item, w, level, unit, count, {==}, hi, ho, fi, fo, h))

def capped_eve(-unit: Nat, +n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, f: B.Fill, h: EveF(n, i, o, k, ps, js, xs, parts, f)) -> EveF(n, i, o, k, ps, js, xs, parts, B.capped(unit, f)):
  match f:
    case B.Fill{level, count, w}:
      h

def absorb_eve(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, f: B.Fill, acc: B.Pour, item: M.Item, h: EveF(n, i, o, k, ps, js, xs, parts, f)) -> Eve(n, i, o, k, ps, js, xs, parts, B.work_of(B.absorb(f, acc, item))):
  match f acc item:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      h

def pour_eve(fs: +List<B.Feed>, +n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +hi: U.Hidden(i, parts), +ho: U.Hidden(o, parts), +fi: Yes(X.unfed(fs, i)), +fo: Yes(X.unfed(fs, o)), h: Eve(n, i, o, k, ps, js, xs, parts, B.work_of(acc))) ->
    Eve(n, i, o, k, ps, js, xs, parts, B.work_of(B.pour(fs, parts, t, levels, acc))):
  match fs:
    case Nil{}:
      h
    case Con{B.Feed{+to, +dir, +back, +item, +rate}, +r}:
      pour_eve(r, n, i, o, k, ps, js, xs, parts, t, Po.tail0(levels), B.absorb(B.fill(B.Feed{to, dir, back, item, rate}, parts, t, Po.head0(levels), B.work_of(acc)), acc, item), hi, ho, M.right(V.away(to, i), X.unfed(r, i), fi), M.right(V.away(to, o), X.unfed(r, o), fo),
        absorb_eve(n, i, o, k, ps, js, xs, parts, B.fill(B.Feed{to, dir, back, item, rate}, parts, t, Po.head0(levels), B.work_of(acc)), acc, item,
          capped_eve(Rate.den(rate), n, i, o, k, ps, js, xs, parts, B.fill.go(6n, parts, t, to, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), Po.head0(levels)), 0n, B.work_of(acc)}),
            fill_go_eve(6n, n, i, o, k, ps, js, xs, parts, t, to, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), Po.head0(levels)), 0n, B.work_of(acc)}, hi, ho, M.left(V.away(to, i), X.unfed(r, i), fi), M.left(V.away(to, o), X.unfed(r, o), fo), h))))
