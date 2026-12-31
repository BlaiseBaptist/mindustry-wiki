import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorBan.bend as J
import ./FloorHush.bend as U
import ./FloorDoom.bend as X
import ./FloorCalm.bend as Cm
import ./FloorFall.bend as FA
import ./FloorFine.bend as FF
import ./FloorKeep.bend as E
import ./FloorMate.bend as H
import ./FloorMates.bend as C
import ./FloorMore.bend as F
import ./FloorMove.bend as V
import ./FloorPace.bend as P
import ./FloorPick.bend as K
import ./FloorPlan.bend as N
import ./FloorQueue.bend as Q
import ./FloorRoom.bend as R
import ./FloorSite.bend as Si
import ./FloorSlow.bend as Z
import ./FloorStir.bend as ST
import ./FloorTouch.bend as T
import ./FloorTurns.bend as Tu
import ./FloorWait.bend as Wa
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M

# A WHOLE TICK of the quiet state: quiet again, or a raw item lies on o.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def Two(A: Data, B: Data) -> Data:
  M.Both(A, B)

def Over(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +w: G.Work, b: Bool) -> Data:
  match b:
    case True{}:
      Two(U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w), {X.todo_of(w) == Nil{} : +List<Nat>})
    case False{}:
      Yes(X.lain_on(w, o, go, 28n, 0n))

def Ended(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, Bool, b => Over(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w, b)>

def out_run(b: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +f: Nat, +t: B.Tick, +w: G.Work, y: U.Out(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w, b), next: U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w) -> Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.run(f, parts, t, w))) -> Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.run(f, parts, t, w)):
  match b:
    case True{}:
      next(y)
    case False{}:
      (False{}, X.lie_run(f, 28n, 0n, {==}, parts, t, w, o, v, rot, go, ch, y))

def out_any(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +f: Nat, +t: B.Tick, +w: G.Work, y: U.Outcome(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w), next: U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w) -> Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.run(f, parts, t, w))) -> Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.run(f, parts, t, w)):
  (b, z) = y
  out_run(b, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, f, t, w, z, next)

def run_calm(fuel: Nat, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +t: B.Tick, w: G.Work, +u: U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w)) -> Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.run(fuel, parts, t, w)):
  match fuel w:
    case 0n G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      (True{}, (u, {==}))
    case 0n G.Work{+cells, +done, Con{+j, +r}, +sold, +wrong, +lost}:
      (False{}, {==})
    case 1n+f G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      (True{}, (u, {==}))
    case 1n++f G.Work{+cells, +done, Con{+y, +r}, +sold, +b1, +b2}:
      out_any(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, f, t, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), U.step(Nat.is_eq(y, h), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, done, r, sold, b1, b2, t, y, {==}, u),
        z => run_calm(f, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, t, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), z))

# ---- The deliveries ----


def pour_line(+cells: +List<G.Cell>, +order: +List<Nat>, +feeds: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>) -> Yes(Q.line(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), X.start(G.Work{cells, Nil{}, order, 0n, False{}, False{}}, parts, False{}))):
  Q.pour_ok(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}, X.start(G.Work{cells, Nil{}, order, 0n, False{}, False{}}, parts, False{}), X.started(G.Work{cells, Nil{}, order, 0n, False{}, False{}}, parts, False{}, {==}), X.start_parts(G.Work{cells, Nil{}, order, 0n, False{}, False{}}, parts, False{}))

def thief_pour(p: Maybe<&2, G.Part>, c: Maybe<&2, G.Cell>, +cells: +List<G.Cell>, +order: +List<Nat>, +feeds: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +x: Nat, +n: Nat, +left: Nat, +ec: {List.get(&2, G.Cell, cells, x) == c : Maybe<&2, G.Cell>}, +u: Yes(Cm.ticking(p, c, n))) ->
    Cm.Thief(p, V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), x), n, left, C.risk(p, c, left)):
  match p:
    case Some{G.Lifter{+item, +kinds, +gr, +unit, +full}}:
      match c:
        case Some{G.Lift{+t0, +last, +ps}}:
          Cm.waited(V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), x), item, kinds, gr, unit, full, x, t0, n, left, R.and_l(FF.among(61n, t0), Nat.is_le(n, 1n), u), R.and_r(FF.among(61n, t0), Nat.is_le(n, 1n), u),
            Wa.pour_ok(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}, Wa.Watch{x, t0}, (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, x), Some{G.Lift{t0, last, ps}}, ec) : Yes(Wa.holds_at(_, Wa.Watch{x, t0})); M.u32_same(t0))))
        case None{}:
          Empty.absurd(Cm.Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), x), n, left, 0n), M.clash(u))
        case Some{G.Belt{+load, +low, +nap}}:
          Empty.absurd(Cm.Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), x), n, left, 0n), M.clash(u))
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Empty.absurd(Cm.Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), x), n, left, 0n), M.clash(u))
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Empty.absurd(Cm.Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), x), n, left, 0n), M.clash(u))
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Empty.absurd(Cm.Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), x), n, left, 0n), M.clash(u))
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Empty.absurd(Cm.Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), x), n, left, 0n), M.clash(u))
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Empty.absurd(Cm.Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), x), n, left, 0n), M.clash(u))
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Empty.absurd(Cm.Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), x), n, left, 0n), M.clash(u))
        case Some{G.Still{}}:
          Empty.absurd(Cm.Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), x), n, left, 0n), M.clash(u))
    case None{}:
      ({==}, {==})
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      ({==}, {==})
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      ({==}, {==})
    case Some{G.Hub{+nr}}:
      ({==}, {==})
    case Some{G.Cross{+nr}}:
      ({==}, {==})
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      ({==}, {==})
    case Some{G.Gate{+kd, +it, +nr}}:
      ({==}, {==})
    case Some{G.Stack{+dk, +fr, +nr}}:
      ({==}, {==})
    case Some{G.Sink{+gl}}:
      ({==}, {==})
    case Some{G.Fixed{}}:
      ({==}, {==})

def Same2(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +cells: +List<G.Cell>, +order: +List<Nat>, +w: G.Work) -> Data:
  Two(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(w, x), Nat.add(U.dh(x, w), U.th(x, w)))), {U.riskw(parts, h, x, w) == U.riskw(parts, h, x, G.Work{cells, Nil{}, order, 0n, False{}, False{}}) : Nat})

def thief_poured(q: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +cells: +List<G.Cell>, +order: +List<Nat>, +t: B.Tick, +levels: +List<Nat>, +e: {F.is_lift(List.get(&2, G.Part, parts, x)) == q : Bool}, +u: Yes(Cm.ticking(List.get(&2, G.Part, parts, x), List.get(&2, G.Cell, cells, x), Q.spots(x, order)))) -> Same2(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, cells, order, G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}))):
  match q:
    case True{}:
      +ww = {G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})) : G.Work}
      +ln = {pour_line(cells, order, feeds, parts, t, levels) : Yes(Q.line(ww, X.start(G.Work{cells, Nil{}, order, 0n, False{}, False{}}, parts, False{})))}
      +e1 = {Tu.line_done(ww, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, x, parts, ln) : {U.dh(x, ww) == 0n : Nat}}
      +e2 = {Tu.line_todo(ww, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, x, parts, U.lift_norail(List.get(&2, G.Part, parts, x), e), ln) : {U.th(x, ww) == Q.spots(x, order) : Nat}}
      +e3 = {Tu.line_done(ww, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, h, parts, ln) : {U.dh(h, ww) == 0n : Nat}}
      %Equal.sym(Nat, U.dh(x, ww), 0n, e1) : Two(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(ww, x), Nat.add(_, U.th(x, ww)))), {U.riskw(parts, h, x, ww) == U.riskw(parts, h, x, G.Work{cells, Nil{}, order, 0n, False{}, False{}}) : Nat})
      %Equal.sym(Nat, U.dh(h, ww), 0n, e3) : Two(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(ww, x), U.th(x, ww))), {C.risk(List.get(&2, G.Part, parts, x), V.look(ww, x), Nat.add(U.th(x, ww), _)) == U.riskw(parts, h, x, G.Work{cells, Nil{}, order, 0n, False{}, False{}}) : Nat})
      %Equal.sym(Nat, U.th(x, ww), Q.spots(x, order), e2) : Two(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(ww, x), _)), {C.risk(List.get(&2, G.Part, parts, x), V.look(ww, x), Nat.add(_, 0n)) == U.riskw(parts, h, x, G.Work{cells, Nil{}, order, 0n, False{}, False{}}) : Nat})
      thief_pour(List.get(&2, G.Part, parts, x), List.get(&2, G.Cell, cells, x), cells, order, feeds, parts, t, levels, x, Q.spots(x, order), Nat.add(Q.spots(x, order), 0n), {==}, u)
    case False{}:
      +ww = {G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})) : G.Work}
      (U.idle_tick(List.get(&2, G.Part, parts, x), V.look(ww, x), Nat.add(U.dh(x, ww), U.th(x, ww)), e), Equal.trans(Nat, U.riskw(parts, h, x, ww), 0n, U.riskw(parts, h, x, G.Work{cells, Nil{}, order, 0n, False{}, False{}}), U.idle_risk(List.get(&2, G.Part, parts, x), V.look(ww, x), Nat.add(U.th(x, ww), U.dh(h, ww)), e), Equal.sym(Nat, U.riskw(parts, h, x, G.Work{cells, Nil{}, order, 0n, False{}, False{}}), 0n, U.idle_risk(List.get(&2, G.Part, parts, x), List.get(&2, G.Cell, cells, x), Nat.add(U.th(x, G.Work{cells, Nil{}, order, 0n, False{}, False{}}), 0n), e))))

def mouth_pour(+cells: +List<G.Cell>, +order: +List<Nat>, +feeds: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +o: Nat, +e: {V.look(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), o) == List.get(&2, G.Cell, cells, o) : Maybe<&2, G.Cell>}, m: Cm.Mouth(G.Work{cells, Nil{}, order, 0n, False{}, False{}}, o)) -> Cm.Mouth(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), o):
  (+nap, u) = m
  (e2, z) = u
  +ww = {G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})) : G.Work}
  +a = {Nat.is_eq(nap, 60n) : Bool}
  +b = {X.among(o, X.todo_of(ww)) : Bool}
  +c = {X.among(o, X.done_of(ww)) : Bool}
  (nap, (Equal.trans(Maybe<&2, G.Cell>, V.look(ww, o), List.get(&2, G.Cell, cells, o), Some{G.Belt{G.Empty{}, M.one(), nap}}, e, e2),
    T.either(a, Bool.or(X.among(o, order), X.among(o, Nil{})), Yes(Bool.or(a, Bool.or(b, c))), z, q => T.or_l(a, Bool.or(b, c), q),
      q => T.either(X.among(o, order), X.among(o, Nil{}), Yes(Bool.or(a, Bool.or(b, c))), q, r => T.or_r(a, Bool.or(b, c), T.or_l(b, c, FA.pour_among(feeds, parts, t, levels, cells, order, o, r))), r => Empty.absurd(Yes(Bool.or(a, Bool.or(b, c))), M.clash(r))))))

def pour_calm(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +cells: +List<G.Cell>, +order: +List<Nat>, +t: B.Tick, +levels: +List<Nat>, +u: U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, Nil{}, order, 0n, False{}, False{}})) -> U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}))):
  +ww = {G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})) : G.Work}
  +ln = {pour_line(cells, order, feeds, parts, t, levels) : Yes(Q.line(ww, X.start(G.Work{cells, Nil{}, order, 0n, False{}, False{}}, parts, False{})))}
  +b = {U.base_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, u) : U.Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, n0)}
  +sa = {E.pour_keep(k, parts, hp, bad, mk, [h, i, o], feeds, t, levels, cells, order, J.pick(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 0n, ck), U.ready_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, n0, b)) : E.Same(k, parts, hp, bad, mk, [h, i, o], cells, G.cells_of(ww))}
  +e1 = {Tu.line_done(ww, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, h, parts, ln) : {U.dh(h, ww) == 0n : Nat}}
  +e2 = {Tu.line_todo(ww, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, h, parts, U.lift_rail(List.get(&2, G.Part, parts, h), U.kind_h(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh)), ln) : {U.th(h, ww) == Q.spots(h, order) : Nat}}
  +tp = {thief_poured(F.is_lift(List.get(&2, G.Part, parts, x)), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, cells, order, t, levels, {==}, U.tick_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, u)) : Same2(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, cells, order, ww)}
  ((%Equal.sym(Nat, U.dh(h, ww), 0n, e1) : U.Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ww, Nat.add(_, n0));
      (Equal.trans(Maybe<&2, G.Cell>, V.look(ww, h), List.get(&2, G.Cell, cells, h), Some{G.Lift{V.tmr(n0), last, ps}}, E.kept(k, parts, hp, bad, mk, [h, i, o], cells, G.cells_of(ww), h, E.keep_stays(N.role_at(hp, h), J.pick(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 1n, ck)), sa), U.cell_h(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, n0, b)),
        (Equal.trans(Maybe<&2, G.Cell>, V.look(ww, i), List.get(&2, G.Cell, cells, i), Some{ci}, E.kept(k, parts, hp, bad, mk, [h, i, o], cells, G.cells_of(ww), i, J.pick(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 2n, ck), sa), U.cell_i(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, n0, b)),
          (mouth_pour(cells, order, feeds, parts, t, levels, o, E.kept(k, parts, hp, bad, mk, [h, i, o], cells, G.cells_of(ww), o, E.keep_stays(N.role_at(hp, o), J.pick(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 3n, ck)), sa), U.mouth_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, n0, b)), E.ready_after(k, parts, hp, bad, mk, [h, i, o], cells, G.cells_of(ww), sa))))),
    ((%Equal.sym(Nat, U.dh(h, ww), 0n, e1) : {Nat.add(_, U.th(h, ww)) == 1n : Nat}; Equal.trans(Nat, U.th(h, ww), Q.spots(h, order), 1n, e2, U.once_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, u))),
      (ST.fst(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(ww, x), Nat.add(U.dh(x, ww), U.th(x, ww)))), {U.riskw(parts, h, x, ww) == U.riskw(parts, h, x, G.Work{cells, Nil{}, order, 0n, False{}, False{}}) : Nat}, tp), (%Equal.sym(Nat, U.riskw(parts, h, x, ww), U.riskw(parts, h, x, G.Work{cells, Nil{}, order, 0n, False{}, False{}}), ST.snd(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(ww, x), Nat.add(U.dh(x, ww), U.th(x, ww)))), {U.riskw(parts, h, x, ww) == U.riskw(parts, h, x, G.Work{cells, Nil{}, order, 0n, False{}, False{}}) : Nat}, tp)) : Yes(C.mates(js, ww, h, mk, go, n0, _));
        C.mates_pour(js, cells, order, feeds, parts, t, levels, h, mk, go, n0, U.riskw(parts, h, x, G.Work{cells, Nil{}, order, 0n, False{}, False{}}), gr, ps, J.pick(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 6n, ck), J.pick(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 5n, ck), ln, U.mates_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, u))))))

# ---- From one tick to the next ----

def rev_same(+p: Nat, +done: +List<Nat>) -> {Q.spots(p, List.reverse(&2, Nat, done)) == Q.spots(p, done) : Nat}:
  Equal.trans(Nat, Q.spots(p, List.reverse(&2, Nat, done)), Nat.add(Q.spots(p, done), 0n), Q.spots(p, done), Q.spots_rev(p, done, Nil{}), A.add_zero(Q.spots(p, done)))

def ones_low(a: Bool, b: Bool, y: Yes(a) -> Yes(b)) -> Le(M.ones(Bool.not(b)), M.ones(Bool.not(a))):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(Le(1n, 0n), M.clash(y({==})))
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def risk_low(p: Maybe<&2, G.Part>, c: Maybe<&2, G.Cell>, n: Nat, +y: Yes(Cm.ticking(p, c, n))) -> Le(C.risk(p, c, n), C.risk(p, c, 1n)):
  match p c n:
    case Some{G.Lifter{+item, +kinds, +gr, +unit, +full}} Some{G.Lift{+t0, +last, +ps}} 0n:
      ones_low(Z.waits(1n, t0), Z.waits(0n, t0), z => Z.less_waits(0n, t0, {==}, z))
    case Some{G.Lifter{+item, +kinds, +gr, +unit, +full}} Some{G.Lift{+t0, +last, +ps}} 1n:
      A.le_refl(M.ones(Bool.not(Z.waits(1n, t0))))
    case Some{G.Lifter{+item, +kinds, +gr, +unit, +full}} Some{G.Lift{+t0, +last, +ps}} 2n+q:
      Empty.absurd(Le(M.ones(Bool.not(Z.waits(2n+q, t0))), M.ones(Bool.not(Z.waits(1n, t0)))), M.clash(R.and_r(FF.among(61n, t0), False{}, y)))
    case Some{G.Lifter{+ip, +kinds, +gx, +unit, +full}} None{} n:
      {==}
    case Some{G.Lifter{+ip, +kinds, +gx, +unit, +full}} Some{G.Belt{+load, +low, +nap}} n:
      {==}
    case Some{G.Lifter{+ip, +kinds, +gx, +unit, +full}} Some{G.Craft{+mk, +hd, +pg, +tn}} n:
      {==}
    case Some{G.Lifter{+ip, +kinds, +gx, +unit, +full}} Some{G.Held{+it, +fr, +gt, +ag, +ts}} n:
      {==}
    case Some{G.Lifter{+ip, +kinds, +gx, +unit, +full}} Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}} n:
      {==}
    case Some{G.Lifter{+ip, +kinds, +gx, +unit, +full}} Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}} n:
      {==}
    case Some{G.Lifter{+ip, +kinds, +gx, +unit, +full}} Some{G.Flips{+e1, +n1, +w1, +s1}} n:
      {==}
    case Some{G.Lifter{+ip, +kinds, +gx, +unit, +full}} Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}} n:
      {==}
    case Some{G.Lifter{+ip, +kinds, +gx, +unit, +full}} Some{G.Still{}} n:
      {==}
    case None{} c n:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} c n:
      {==}
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} c n:
      {==}
    case Some{G.Hub{+nr}} c n:
      {==}
    case Some{G.Cross{+nr}} c n:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} c n:
      {==}
    case Some{G.Gate{+kd, +it, +nr}} c n:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}} c n:
      {==}
    case Some{G.Sink{+gl}} c n:
      {==}
    case Some{G.Fixed{}} c n:
      {==}

def mouth_next(+cells: +List<G.Cell>, +done: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +o: Nat, m: Cm.Mouth(G.Work{cells, done, Nil{}, sold, b1, b2}, o)) -> Cm.Mouth(G.Work{cells, Nil{}, List.reverse(&2, Nat, done), 0n, False{}, False{}}, o):
  (+nap, u) = m
  (e, z) = u
  +a = {Nat.is_eq(nap, 60n) : Bool}
  +c = {X.among(o, done) : Bool}
  (nap, (e, (%Equal.sym(Nat, Q.spots(o, List.reverse(&2, Nat, done)), Q.spots(o, done), rev_same(o, done)) : Yes(Bool.or(a, Bool.or(B.has(_), X.among(o, Nil{}))));
    T.either(a, Bool.or(X.among(o, Nil{}), c), Yes(Bool.or(a, Bool.or(c, False{}))), z, q => T.or_l(a, Bool.or(c, False{}), q), q => T.or_r(a, Bool.or(c, False{}), T.either(X.among(o, Nil{}), c, Yes(Bool.or(c, False{})), q, r => Empty.absurd(Yes(Bool.or(c, False{})), M.clash(r)), r => T.or_l(c, False{}, r)))))))

def next_calm(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +u: U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, Nil{}, sold, b1, b2})) -> U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, 1n+n0, G.Work{cells, Nil{}, List.reverse(&2, Nat, done), 0n, False{}, False{}}):
  +js2 = {List.reverse(&2, Nat, done) : +List<Nat>}
  +d1 = {Equal.trans(Nat, Q.spots(h, done), Nat.add(Q.spots(h, done), 0n), 1n, Equal.sym(Nat, Nat.add(Q.spots(h, done), 0n), Q.spots(h, done), A.add_zero(Q.spots(h, done))), U.once_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, Nil{}, sold, b1, b2}, u)) : {Q.spots(h, done) == 1n : Nat}}
  +b = {(%d1 : U.Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, Nil{}, sold, b1, b2}, Nat.add(_, n0)); U.base_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, Nil{}, sold, b1, b2}, u)) : U.Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, Nil{}, sold, b1, b2}, 1n+n0)}
  +cx = {List.get(&2, G.Cell, cells, x) : Maybe<&2, G.Cell>}
  +tk = {(%A.add_zero(Q.spots(x, done)) : Yes(Cm.ticking(List.get(&2, G.Part, parts, x), cx, _)); U.tick_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, Nil{}, sold, b1, b2}, u)) : Yes(Cm.ticking(List.get(&2, G.Part, parts, x), cx, Q.spots(x, done)))}
  +rx = {rev_same(x, done) : {Q.spots(x, js2) == Q.spots(x, done) : Nat}}
  +lo = {(%Equal.sym(Nat, Q.spots(x, js2), Q.spots(x, done), rx) : Le(C.risk(List.get(&2, G.Part, parts, x), cx, Nat.add(_, 0n)), U.riskw(parts, h, x, G.Work{cells, done, Nil{}, sold, b1, b2})); (%Equal.sym(Nat, Nat.add(Q.spots(x, done), 0n), Q.spots(x, done), A.add_zero(Q.spots(x, done))) : Le(C.risk(List.get(&2, G.Part, parts, x), cx, _), U.riskw(parts, h, x, G.Work{cells, done, Nil{}, sold, b1, b2}));
    (%Equal.sym(Nat, Q.spots(h, done), 1n, d1) : Le(C.risk(List.get(&2, G.Part, parts, x), cx, Q.spots(x, done)), C.risk(List.get(&2, G.Part, parts, x), cx, _)); risk_low(List.get(&2, G.Part, parts, x), cx, Q.spots(x, done), tk)))) : Le(U.riskw(parts, h, x, G.Work{cells, Nil{}, List.reverse(&2, Nat, done), 0n, False{}, False{}}), U.riskw(parts, h, x, G.Work{cells, done, Nil{}, sold, b1, b2}))}
  ((U.cell_h(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, Nil{}, sold, b1, b2}, 1n+n0, b), (U.cell_i(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, Nil{}, sold, b1, b2}, 1n+n0, b), (mouth_next(cells, done, sold, b1, b2, o, U.mouth_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, Nil{}, sold, b1, b2}, 1n+n0, b)), U.ready_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, Nil{}, sold, b1, b2}, 1n+n0, b)))),
    (Equal.trans(Nat, Q.spots(h, js2), Q.spots(h, done), 1n, rev_same(h, done), d1),
      ((%Equal.sym(Nat, Q.spots(x, js2), Q.spots(x, done), rx) : Yes(Cm.ticking(List.get(&2, G.Part, parts, x), cx, _)); tk),
        C.mates_next(js, cells, done, sold, b1, b2, js2, h, mk, go, n0, U.riskw(parts, h, x, G.Work{cells, done, Nil{}, sold, b1, b2}), U.riskw(parts, h, x, G.Work{cells, Nil{}, List.reverse(&2, Nat, done), 0n, False{}, False{}}), {==}, d1, lo, U.mates_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, Nil{}, sold, b1, b2}, u)))))

def state_of(r: G.After) -> G.State:
  match r:
    case G.After{s, sold}:
      s

def filled(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{j, r}:
      True{}

def no_con(+j: Nat, +r: +List<Nat>, +e: {(j <> r) == Nil{} : +List<Nat>}) -> Empty:
  M.clash(Equal.cong(+List<Nat>, Bool, z => filled(z), Nil{}, j <> r, Equal.sym(+List<Nat>, j <> r, Nil{}, e)))

# Between two ticks.
def Still(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, s: G.State) -> Data:
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, Nil{}, order, 0n, False{}, False{}})

def Next(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +r: G.After, b: Bool) -> Data:
  match b:
    case True{}:
      Still(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, 1n+n0, state_of(r))
    case False{}:
      Yes(FA.doomed(state_of(r), o, go, 28n, 0n))

def close_out(p: G.Pour, b: Bool, +clock: Nat, +fault: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, y: Over(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.work_of(p), b)) -> Next(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.close(p, clock, fault), b):
  match p b:
    case G.Pour{+levels, G.Work{+cells, +done, Nil{}, +sold, +b1, +b2}} True{}:
      (c, e) = y
      next_calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, done, sold, b1, b2, c)
    case G.Pour{+levels, G.Work{+cells, +done, Con{+j, +r}, +sold, +b1, +b2}} True{}:
      (c, e) = y
      Empty.absurd(Next(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.close(G.Pour{levels, G.Work{cells, done, j <> r, sold, b1, b2}}, clock, fault), True{}), no_con(j, r, e))
    case G.Pour{+levels, G.Work{+cells, +done, +todo, +sold, +b1, +b2}} False{}:
      +a = {Bool.and(X.ahead(List.get(&2, G.Cell, cells, o), go, 28n, 0n), X.among(o, List.reverse.go(&2, Nat, done, todo))) : Bool}
      +f = {Bool.or(fault, Bool.or(b2, b1)) : Bool}
      T.either(Bool.or(b2, b1), a, Yes(Bool.or(f, a)), y, z => T.or_l(f, a, T.or_r(fault, Bool.or(b2, b1), z)), z => T.or_r(f, a, z))

def After(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +r: G.After) -> Data:
  Sigma<&2, &2, Bool, b => Next(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, r, b)>

def ran_calm(p: G.Pour, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +t: B.Tick, +u: U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.work_of(p))) -> Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.work_of(G.ran(parts, t, p))):
  match p:
    case G.Pour{+levels, +w}:
      run_calm(Nat.mul(4n, List.length(&2, G.Part, parts)), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, t, w, u)

def close_calm(p: G.Pour, +clock: Nat, +fault: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, y: Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.work_of(p))) -> After(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.close(p, clock, fault)):
  (+b, z) = y
  (b, close_out(p, b, clock, fault, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, z))

def tick_calm(s: G.State, +gauge: Nat, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +u: Still(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, s)) -> After(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.tick(G.Plant{parts, feeds, gauge}, s)):
  match s:
    case G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      close_calm(G.ran(parts, t, G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), B.later(clock), fault, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, ran_calm(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, t, pour_calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, order, t, levels, u)))

# Other deliveries, same print.
def tail(bs: +List<Bool>) -> +List<Bool>:
  match bs:
    case Nil{}:
      Nil{}
    case Con{b, r}:
      r

def new_head(bs: +List<Bool>, +c: Bool, +z: Yes(c), +y: Yes(J.all_true(bs))) -> Yes(Bool.and(c, J.all_true(tail(bs)))):
  match bs:
    case Nil{}:
      R.and_i(c, True{}, z, {==})
    case Con{+b, +r}:
      R.and_i(c, J.all_true(r), z, R.and_r(b, J.all_true(r), y))

def plan_loaded(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +bs: +List<Bool>, +fp: Yes(E.fine_plan(k, parts, hp, bad, mk, [h, i, o], feeds))) -> Yes(E.fine_plan(k, parts, hp, bad, mk, [h, i, o], L.loaded(feeds, bs))):
  +p1 = {Bool.and(ST.tidy(parts, N.world(k, N.looks(hp), bad, mk, None{})), N.calm(hp)) : Bool}
  +a = {E.all_mild(hp, 0n, parts, [h, i, o]) : Bool}
  +f1 = {ST.feeds_ok(feeds, parts, N.world(k, N.looks(hp), bad, mk, None{})) : Bool}
  +f2 = {ST.feeds_ok(L.loaded(feeds, bs), parts, N.world(k, N.looks(hp), bad, mk, None{})) : Bool}
  R.and_i(p1, Bool.and(a, f2), R.and_l(p1, Bool.and(a, f1), fp), R.and_i(a, f2, R.and_l(a, f1, R.and_r(p1, Bool.and(a, f1), fp)), ST.loaded_ok(feeds, bs, parts, N.world(k, N.looks(hp), bad, mk, None{}), R.and_r(a, f1, R.and_r(p1, Bool.and(a, f1), fp)))))

def checks_loaded(+bs: +List<Bool>, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci)))) -> Yes(J.all_true(U.checks(k, parts, hp, bad, mk, L.loaded(feeds, bs), h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))):
  new_head(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), E.fine_plan(k, parts, hp, bad, mk, [h, i, o], L.loaded(feeds, bs)), plan_loaded(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, bs, J.pick(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 0n, ck)), ck)
