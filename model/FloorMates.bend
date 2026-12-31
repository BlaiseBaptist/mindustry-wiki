import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorDoom.bend as X
import ./FloorFine.bend as FF
import ./FloorFlow.bend as O
import ./FloorMate.bend as H
import ./FloorMore.bend as F
import ./FloorMove.bend as V
import ./FloorPace.bend as P
import ./FloorPick.bend as K
import ./FloorQueue.bend as Q
import ./FloorRoom.bend as R
import ./FloorSlow.bend as Z
import ./FloorTouch.bend as T
import ./FloorTurns.bend as Tu
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M

# ALL MACHINES BESIDE THE HUNGRY UNLOADER, visit by visit.
# h: that unloader. x: the one other unloader there may be. js: the machines.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- Different blocks stand at different places ----

def kind(p: Maybe<&2, G.Part>) -> Nat:
  match p:
    case Some{G.Lifter{item, kinds, grain, unit, full}}:
      1n
    case Some{G.Track{speed, armored, rot, front, aligned}}:
      2n
    case Some{G.Oven{powered, late, gain, full, near}}:
      3n
    case o:
      0n

def apart(q: Bool, +a: Nat, +b: Nat, +parts: +List<G.Part>, +n: Yes(Bool.not(Nat.is_eq(kind(List.get(&2, G.Part, parts, a)), kind(List.get(&2, G.Part, parts, b))))), +e: {Nat.is_eq(a, b) == q : Bool}) -> No(Nat.is_eq(a, b)):
  match q:
    case False{}:
      e
    case True{}:
      Empty.absurd(No(Nat.is_eq(a, b)), R.not_both(Nat.is_eq(kind(List.get(&2, G.Part, parts, b)), kind(List.get(&2, G.Part, parts, b))), A.is_eq_refl(kind(List.get(&2, G.Part, parts, b))),
        (%A.eq_of_is_eq(a, b, e) : Yes(Bool.not(Nat.is_eq(kind(List.get(&2, G.Part, parts, _)), kind(List.get(&2, G.Part, parts, b))))); n)))

def oven_kind(p: Maybe<&2, G.Part>, +whole: U32, y: Yes(H.oven_ok(p, whole))) -> {kind(p) == 3n : Nat}:
  match p:
    case Some{G.Oven{powered, late, gain, full, near}}:
      {==}
    case None{}:
      Empty.absurd({kind(None{}) == 3n : Nat}, M.clash(y))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      Empty.absurd({kind(Some{G.Track{sp, ar, ro, fr, al}}) == 3n : Nat}, M.clash(y))
    case Some{G.Hub{+nr}}:
      Empty.absurd({kind(Some{G.Hub{nr}}) == 3n : Nat}, M.clash(y))
    case Some{G.Cross{+nr}}:
      Empty.absurd({kind(Some{G.Cross{nr}}) == 3n : Nat}, M.clash(y))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      Empty.absurd({kind(Some{G.Span{ph, pw, tt, op, nr}}) == 3n : Nat}, M.clash(y))
    case Some{G.Gate{+kd, +it, +nr}}:
      Empty.absurd({kind(Some{G.Gate{kd, it, nr}}) == 3n : Nat}, M.clash(y))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      Empty.absurd({kind(Some{G.Lifter{it, ks, gr, un, fu}}) == 3n : Nat}, M.clash(y))
    case Some{G.Stack{+dk, +fr, +nr}}:
      Empty.absurd({kind(Some{G.Stack{dk, fr, nr}}) == 3n : Nat}, M.clash(y))
    case Some{G.Sink{+gl}}:
      Empty.absurd({kind(Some{G.Sink{gl}}) == 3n : Nat}, M.clash(y))
    case Some{G.Fixed{}}:
      Empty.absurd({kind(Some{G.Fixed{}}) == 3n : Nat}, M.clash(y))

def oven_rail(p: Maybe<&2, G.Part>, +whole: U32, y: Yes(H.oven_ok(p, whole))) -> Yes(Bool.not(Q.is_rail(p))):
  match p:
    case Some{G.Oven{powered, late, gain, full, near}}:
      {==}
    case None{}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(None{}))), M.clash(y))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Track{sp, ar, ro, fr, al}}))), M.clash(y))
    case Some{G.Hub{+nr}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Hub{nr}}))), M.clash(y))
    case Some{G.Cross{+nr}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Cross{nr}}))), M.clash(y))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Span{ph, pw, tt, op, nr}}))), M.clash(y))
    case Some{G.Gate{+kd, +it, +nr}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Gate{kd, it, nr}}))), M.clash(y))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Lifter{it, ks, gr, un, fu}}))), M.clash(y))
    case Some{G.Stack{+dk, +fr, +nr}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Stack{dk, fr, nr}}))), M.clash(y))
    case Some{G.Sink{+gl}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Sink{gl}}))), M.clash(y))
    case Some{G.Fixed{}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Fixed{}}))), M.clash(y))

# ---- The state of one ----

# dj, tj: its turns done and to come. dh: those the unloader has done.
def one(c: Maybe<&2, G.Cell>, +dj: Nat, +tj: Nat, +dh: Nat, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.add(dj, tj), 1n), H.mate(c, mk, go, Nat.add(dh, n0), Nat.sub(1n+dj, dh), rk))

def one_at(+w: G.Work, +h: Nat, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat, +j: Nat) -> Bool:
  one(V.look(w, j), Q.spots(j, X.done_of(w)), Q.spots(j, X.todo_of(w)), Q.spots(h, X.done_of(w)), mk, go, n0, rk)

def mates(js: +List<Nat>, +w: G.Work, +h: Nat, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat) -> Bool:
  match js:
    case Nil{}:
      True{}
    case Con{j, q}:
      Bool.and(one_at(w, h, mk, go, n0, rk, j), mates(q, w, h, mk, go, n0, rk))

def one_by(+c: Maybe<&2, G.Cell>, +dj: Nat, +tj: Nat, +dh: Nat, +dj2: Nat, +tj2: Nat, +dh2: Nat, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat, e1: {dj2 == dj : Nat}, e2: {tj2 == tj : Nat}, e3: {dh2 == dh : Nat}, y: Yes(one(c, dj, tj, dh, mk, go, n0, rk))) -> Yes(one(c, dj2, tj2, dh2, mk, go, n0, rk)):
  %Equal.sym(Nat, dj2, dj, e1) : Yes(one(c, _, tj2, dh2, mk, go, n0, rk))
  %Equal.sym(Nat, tj2, tj, e2) : Yes(one(c, dj, _, dh2, mk, go, n0, rk))
  %Equal.sym(Nat, dh2, dh, e3) : Yes(one(c, dj, tj, _, mk, go, n0, rk))
  y

# What is asked of the parts.
def ovens(js: +List<Nat>, +parts: +List<G.Part>, +mk: G.Maker, +gr: G.Grain, +go: Nat, +ps: +List<B.Partner>) -> Bool:
  match js:
    case Nil{}:
      True{}
    case Con{+j, q}:
      Bool.and(Bool.and(H.oven_ok(List.get(&2, G.Part, parts, j), G.whole_of(mk)), K.listed(gr, go, ps, j)), ovens(q, parts, mk, gr, go, ps))

# ---- A visit of a block that is no unloader ----

def more(+p: Nat, +tr: Nat, y: Le(Nat.add(1n+p, 1n+tr), 1n)) -> Empty:
  M.clash((%A.add_succ(p, tr) : Le(1n+_, 1n); y))

def own_one(dj: Nat, tr: Nat, dh: Nat, +c: Maybe<&2, G.Cell>, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat, +l: Le(Nat.add(dj, 1n+tr), 1n), +d: Le(dh, 1n), y: Yes(H.mate(c, mk, go, Nat.add(dh, n0), 1n+Nat.sub(1n+dj, dh), rk))) -> Yes(one(c, 1n+dj, tr, dh, mk, go, n0, rk)):
  match dj tr dh:
    case 0n 0n 0n:
      y
    case 0n 0n 1n+0n:
      y
    case 0n 0n 2n++q:
      Empty.absurd(Yes(one(c, 1n, 0n, 2n+q, mk, go, n0, rk)), M.clash(d))
    case 0n 1n++p +dh:
      Empty.absurd(Yes(one(c, 1n, 1n+p, dh, mk, go, n0, rk)), M.clash(l))
    case 1n++p +tr +dh:
      Empty.absurd(Yes(one(c, 2n+p, tr, dh, mk, go, n0, rk)), more(p, tr, l))

def own_low(dj: Nat, +tr: Nat, +dh: Nat, +l: Le(Nat.add(dj, 1n+tr), 1n)) -> Le(Nat.sub(1n+dj, dh), 1n):
  match dj:
    case 0n:
      O.sub_le(1n, dh)
    case 1n++p:
      Empty.absurd(Le(Nat.sub(2n+p, dh), 1n), more(p, tr, l))

def own_end(+vj: G.Work, +j: Nat, +h: Nat, +done: +List<Nat>, +r: +List<Nat>, +d: Nat, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat, +ed: {Q.spots(h, X.done_of(vj)) == d : Nat}, +le: Le(Nat.add(Q.spots(j, done), 1n+Q.spots(j, r)), 1n), +dh: Le(d, 1n),
  ow: H.Owned(vj, j, mk, go, Nat.add(d, n0), 1n+Nat.sub(1n+Q.spots(j, done), d), rk, done, r)) -> Yes(one_at(vj, h, mk, go, n0, rk, j)):
  (m1, z) = ow
  (e1, e2) = z
  one_by(V.look(vj, j), 1n+Q.spots(j, done), Q.spots(j, r), d, Q.spots(j, X.done_of(vj)), Q.spots(j, X.todo_of(vj)), Q.spots(h, X.done_of(vj)), mk, go, n0, rk,
    Equal.trans(Nat, Q.spots(j, X.done_of(vj)), Q.spots(j, j <> done), 1n+Q.spots(j, done), Equal.cong(+List<Nat>, Nat, z => Q.spots(j, z), X.done_of(vj), j <> done, e1), Equal.cong(Bool, Nat, z => Nat.add(M.ones(z), Q.spots(j, done)), Nat.is_eq(j, j), True{}, A.is_eq_refl(j))),
    Equal.cong(+List<Nat>, Nat, z => Q.spots(j, z), X.todo_of(vj), r, e2), ed, own_one(Q.spots(j, done), Q.spots(j, r), d, V.look(vj, j), mk, go, n0, rk, le, dh, m1))

def visit_one(q: Bool, +j: Nat, +parts: +List<G.Part>, +t: B.Tick, +y: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +h: Nat, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat, +e: {Nat.is_eq(y, j) == q : Bool}, +fm: Yes(H.fair_maker(mk, go)), +nl: Yes(Bool.not(F.is_lift(List.get(&2, G.Part, parts, y)))),
  +nh: No(Nat.is_eq(y, h)), +dh: Le(Q.spots(h, done), 1n), +lr: Le(rk, 1n), +ov: Yes(H.oven_ok(List.get(&2, G.Part, parts, j), G.whole_of(mk))), +u: Yes(one_at(G.Work{cells, done, y <> r, sold, b1, b2}, h, mk, go, n0, rk, j))) -> Yes(one_at(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), h, mk, go, n0, rk, j)):
  match q:
    case False{}:
      +cell = {List.get(&2, G.Cell, cells, y) : Maybe<&2, G.Cell>}
      +part = {List.get(&2, G.Part, parts, y) : Maybe<&2, G.Part>}
      +dj = {Q.spots(j, done) : Nat}
      +tj = {Q.spots(j, r) : Nat}
      +d = {Q.spots(h, done) : Nat}
      +ed = {Tu.visit_done(cell, part, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, h, nh) : {Q.spots(h, X.done_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}))) == d : Nat}}
      +cj = {List.get(&2, G.Cell, cells, j) : Maybe<&2, G.Cell>}
      +u1 = {(%e : Yes(one(cj, dj, Nat.add(M.ones(_), tj), d, mk, go, n0, rk)); u) : Yes(one(cj, dj, tj, d, mk, go, n0, rk))}
      +le = {Nat.is_le(Nat.add(dj, tj), 1n) : Bool}
      +mt = {H.mate(cj, mk, go, Nat.add(d, n0), Nat.sub(1n+dj, d), rk) : Bool}
      one_by(V.look(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), j), dj, tj, d, Q.spots(j, X.done_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}))), Q.spots(j, X.todo_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}))), Q.spots(h, X.done_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}))), mk, go, n0, rk, Tu.visit_done(cell, part, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, j, e), Tu.visit_todo(cell, part, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, j, oven_rail(List.get(&2, G.Part, parts, j), G.whole_of(mk), ov)), ed,
        R.and_i(le, H.mate(V.look(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), j), mk, go, Nat.add(d, n0), Nat.sub(1n+dj, d), rk), R.and_l(le, mt, u1),
          H.mate_other(cj, j, mk, go, Nat.add(d, n0), Nat.sub(1n+dj, d), rk, fm, parts, t, y, cell, part, G.Work{cells, done, r, sold, b1, b2}, nl, (%Equal.sym(Bool, Nat.is_eq(y, j), False{}, e) : Yes(Bool.not(_)); {==}), {==}, R.and_r(le, mt, u1))))
    case True{}:
      +cell = {List.get(&2, G.Cell, cells, y) : Maybe<&2, G.Cell>}
      +part = {List.get(&2, G.Part, parts, y) : Maybe<&2, G.Part>}
      +dj = {Q.spots(j, done) : Nat}
      +tj = {Q.spots(j, r) : Nat}
      +d = {Q.spots(h, done) : Nat}
      +ed = {Tu.visit_done(cell, part, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, h, nh) : {Q.spots(h, X.done_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}))) == d : Nat}}
      +cj = {List.get(&2, G.Cell, cells, j) : Maybe<&2, G.Cell>}
      +yj = {A.eq_of_is_eq(y, j, e) : {y == j : Nat}}
      +u1 = {(%e : Yes(one(cj, dj, Nat.add(M.ones(_), tj), d, mk, go, n0, rk)); u) : Yes(one(cj, dj, 1n+tj, d, mk, go, n0, rk))}
      +le = {Nat.is_le(Nat.add(dj, 1n+tj), 1n) : Bool}
      +mt = {H.mate(cj, mk, go, Nat.add(d, n0), Nat.sub(1n+dj, d), rk) : Bool}
      +vj = {G.visit(cj, List.get(&2, G.Part, parts, j), parts, t, j, G.Work{cells, done, r, sold, b1, b2}) : G.Work}
      +edj = {(%yj : {Q.spots(h, X.done_of(G.visit(List.get(&2, G.Cell, cells, _), List.get(&2, G.Part, parts, _), parts, t, _, G.Work{cells, done, r, sold, b1, b2}))) == d : Nat}; ed) : {Q.spots(h, X.done_of(vj)) == d : Nat}}
      +ow = {H.mate_own(List.get(&2, G.Part, parts, j), cj, j, mk, go, Nat.add(d, n0), Nat.sub(1n+dj, d), rk, fm, parts, t, cells, done, r, sold, b1, b2, ov, own_low(dj, tj, d, R.and_l(le, mt, u1)), lr, {==}, R.and_r(le, mt, u1)) : H.Owned(vj, j, mk, go, Nat.add(d, n0), 1n+Nat.sub(1n+dj, d), rk, done, r)}
      %Equal.sym(Nat, y, j, yj) : Yes(one_at(G.visit(List.get(&2, G.Cell, cells, _), List.get(&2, G.Part, parts, _), parts, t, _, G.Work{cells, done, r, sold, b1, b2}), h, mk, go, n0, rk, j))
      own_end(vj, j, h, done, r, d, mk, go, n0, rk, edj, R.and_l(le, mt, u1), dh, ow)

def mates_visit(js: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +y: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +h: Nat, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat, +gr: G.Grain, +ps: +List<B.Partner>, +fm: Yes(H.fair_maker(mk, go)), +nl: Yes(Bool.not(F.is_lift(List.get(&2, G.Part, parts, y)))),
  +nh: No(Nat.is_eq(y, h)), +dh: Le(Q.spots(h, done), 1n), +lr: Le(rk, 1n), +ov: Yes(ovens(js, parts, mk, gr, go, ps)), +u: Yes(mates(js, G.Work{cells, done, y <> r, sold, b1, b2}, h, mk, go, n0, rk))) -> Yes(mates(js, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), h, mk, go, n0, rk)):
  match js:
    case Nil{}:
      {==}
    case Con{+j, +q}:
      +a = {one_at(G.Work{cells, done, y <> r, sold, b1, b2}, h, mk, go, n0, rk, j) : Bool}
      +b = {mates(q, G.Work{cells, done, y <> r, sold, b1, b2}, h, mk, go, n0, rk) : Bool}
      +o1 = {H.oven_ok(List.get(&2, G.Part, parts, j), G.whole_of(mk)) : Bool}
      +o2 = {K.listed(gr, go, ps, j) : Bool}
      +o3 = {ovens(q, parts, mk, gr, go, ps) : Bool}
      R.and_i(one_at(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), h, mk, go, n0, rk, j), mates(q, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), h, mk, go, n0, rk),
        visit_one(Nat.is_eq(y, j), j, parts, t, y, cells, done, r, sold, b1, b2, h, mk, go, n0, rk, {==}, fm, nl, nh, dh, lr, R.and_l(o1, o2, R.and_l(Bool.and(o1, o2), o3, ov)), R.and_l(a, b, u)),
        mates_visit(q, parts, t, y, cells, done, r, sold, b1, b2, h, mk, go, n0, rk, gr, ps, fm, nl, nh, dh, lr, R.and_r(Bool.and(o1, o2), o3, ov), R.and_r(a, b, u)))

# ---- The visit of the other unloader ----

# 1 if it can take an item within its next left turns.
def risk(p: Maybe<&2, G.Part>, c: Maybe<&2, G.Cell>, +left: Nat) -> Nat:
  match p:
    case Some{G.Lifter{item, kinds, grain, unit, full}}:
      match c:
        case Some{G.Lift{t, last, ps}}:
          M.ones(Bool.not(Z.waits(left, t)))
        case o:
          0n
    case o:
      0n

def ones_le(b: Bool) -> Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def risk_le(p: Maybe<&2, G.Part>, c: Maybe<&2, G.Cell>, +left: Nat) -> Le(risk(p, c, left), 1n):
  match p:
    case Some{G.Lifter{item, kinds, grain, unit, full}}:
      match c:
        case Some{G.Lift{+t, last, ps}}:
          ones_le(Bool.not(Z.waits(left, t)))
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case None{}:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      {==}
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      {==}
    case Some{G.Hub{+nr}}:
      {==}
    case Some{G.Cross{+nr}}:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

# The same of the update alone.
def risk_of(r: G.Moved, +left: Nat) -> Nat:
  match r:
    case G.Moved{G.Lift{t, last, ps}, w}:
      M.ones(Bool.not(Z.waits(left, t)))
    case G.Moved{c, w}:
      0n

def drop(w0: Bool, w1: Bool, +s: Nat, +s2: Nat, +l: Le(s, 1n+s2), +z: Yes(Bool.and(Bool.not(w0), w1))) -> Le(Nat.add(M.ones(Bool.not(w1)), s), Nat.add(M.ones(Bool.not(w0)), s2)):
  match w0 w1:
    case True{} w1:
      Empty.absurd(Le(Nat.add(M.ones(Bool.not(w1)), s), Nat.add(M.ones(False{}), s2)), M.clash(z))
    case False{} True{}:
      l
    case False{} False{}:
      Empty.absurd(Le(Nat.add(1n, s), 1n+s2), M.clash(z))

def keep(w0: Bool, w1: Bool, +s: Nat, +z: Yes(Z.implies(w0, w1))) -> Le(Nat.add(M.ones(Bool.not(w1)), s), Nat.add(M.ones(Bool.not(w0)), s)):
  match w0 w1:
    case True{} True{}:
      A.le_refl(s)
    case True{} False{}:
      Empty.absurd(Le(Nat.add(1n, s), s), M.clash(z))
    case False{} True{}:
      A.le_succ(s)
    case False{} False{}:
      A.le_refl(1n+s)

def rob_cell(r: G.Moved, +y: Nat, +j: Nat, +m: G.Maker, +held: +List<Nat>, +p: U32, +km: G.Maker, +go: Nat, +n0: Nat, +n: Nat, +a: Nat, +left: Nat, +t0: U32, +ne: Yes(Bool.not(Nat.is_eq(y, j))),
  +u: Yes(H.good(m, held, p, km, go, n, a, M.ones(Bool.not(Z.waits(1n+left, t0))))), +z: Yes(Z.robs(r, F.Watch{j, km, held, p, go}, left, t0))) -> Yes(H.mate(V.look(G.settle(y, r), j), km, go, n, a, risk_of(r, left))):
  match r:
    case G.Moved{G.Lift{+t, +g, +ps}, G.Work{+cells, +done, +todo, +sold, +b1, +b2}}:
      +v = {G.Work{cells, done, todo, sold, b1, b2} : G.Work}
      +rk = {M.ones(Bool.not(Z.waits(1n+left, t0))) : Nat}
      +ga = {L.same_maker(m, km) : Bool}
      +gb = {Z.same_len(held, G.needs_of(km)) : Bool}
      +gc = {Nat.is_eq(G.nth0(held, go), 0n) : Bool}
      +gd = {P.pace(n, a, rk, Z.all(held), p) : Bool}
      +ln = {R.and_r(ga, gb, R.and_l(Bool.and(ga, gb), Bool.and(gc, gd), u)) : Yes(gb)}
      +pc = {R.and_r(gc, gd, R.and_r(Bool.and(ga, gb), Bool.and(gc, gd), u)) : Yes(gd)}
      +x1 = {Bool.and(F.line(v, F.Watch{j, km, held, p, go}), Z.implies(Z.waits(1n+left, t0), Z.waits(left, t))) : Bool}
      +x2 = {Bool.and(F.line(v, F.less(F.Watch{j, km, held, p, go}, g)), Bool.and(Bool.not(Z.waits(1n+left, t0)), Z.waits(left, t))) : Bool}
      %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, List.set(&2, G.Cell, cells, y, G.Lift{t, g, ps}), j), List.get(&2, G.Cell, cells, j), V.get_other(cells, y, j, G.Lift{t, g, ps}, ne)) : Yes(H.mate(_, km, go, n, a, M.ones(Bool.not(Z.waits(left, t)))))
      T.either(x1, x2, Yes(H.mate(List.get(&2, G.Cell, cells, j), km, go, n, a, M.ones(Bool.not(Z.waits(left, t))))), R.and_r(FF.among(61n, t), Bool.or(x1, x2), z),
        +q => H.watched(List.get(&2, G.Cell, cells, j), j, km, go, n, a, rk, M.ones(Bool.not(Z.waits(left, t))), Z.all(held), held, p, ln,
          keep(Z.waits(1n+left, t0), Z.waits(left, t), Z.all(held), R.and_r(F.line(v, F.Watch{j, km, held, p, go}), Z.implies(Z.waits(1n+left, t0), Z.waits(left, t)), q)), pc, R.and_l(F.line(v, F.Watch{j, km, held, p, go}), Z.implies(Z.waits(1n+left, t0), Z.waits(left, t)), q)),
        +q => H.watched(List.get(&2, G.Cell, cells, j), j, km, go, n, a, rk, M.ones(Bool.not(Z.waits(left, t))), Z.all(held), G.less_at(held, g), p, Z.len_less(held, g, G.needs_of(km), ln),
          drop(Z.waits(1n+left, t0), Z.waits(left, t), Z.all(held), Z.all(G.less_at(held, g)), Z.all_less(held, g), R.and_r(F.line(v, F.less(F.Watch{j, km, held, p, go}, g)), Bool.and(Bool.not(Z.waits(1n+left, t0)), Z.waits(left, t)), q)), pc,
          R.and_l(F.line(v, F.less(F.Watch{j, km, held, p, go}, g)), Bool.and(Bool.not(Z.waits(1n+left, t0)), Z.waits(left, t)), q)))
    case G.Moved{G.Belt{+load, +low, +nap} +w}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.Moved{G.Belt{load, low, nap}, w}), j), km, go, n, a, 0n)), M.clash(z))
    case G.Moved{G.Craft{+mk, +hd, +pg, +tn} +w}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.Moved{G.Craft{mk, hd, pg, tn}, w}), j), km, go, n, a, 0n)), M.clash(z))
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} +w}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.Moved{G.Held{it, fr, gt, ag, ts}, w}), j), km, go, n, a, 0n)), M.clash(z))
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} +w}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.Moved{G.Lanes{sn, e1, n1, w1, s1}, w}), j), km, go, n, a, 0n)), M.clash(z))
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} +w}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, w}), j), km, go, n, a, 0n)), M.clash(z))
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} +w}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.Moved{G.Flips{e1, n1, w1, s1}, w}), j), km, go, n, a, 0n)), M.clash(z))
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} +w}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, w}), j), km, go, n, a, 0n)), M.clash(z))
    case G.Moved{G.Still{} +w}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.Moved{G.Still{}, w}), j), km, go, n, a, 0n)), M.clash(z))

def rob_mate(c: Maybe<&2, G.Cell>, +j: Nat, +parts: +List<G.Part>, +t: B.Tick, +y: Nat, +w: G.Work, +mk: G.Maker, +go: Nat, +n0: Nat, +n: Nat, +a: Nat, +left: Nat, +fm: Yes(H.fair_maker(mk, go)), +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +t0: U32, +last: Nat, +ps: +List<B.Partner>,
  +le: Le(left, 1n), +am: Yes(FF.among(61n, t0)), +ne: Yes(Bool.not(Nat.is_eq(y, j))), +ec: {V.look(w, j) == c : Maybe<&2, G.Cell>}, +u: Yes(H.mate(c, mk, go, n, a, M.ones(Bool.not(Z.waits(1n+left, t0)))))) ->
    Yes(H.mate(V.look(G.settle(y, G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w)), j), mk, go, n, a, risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w), left))):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      rob_cell(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w), y, j, m, held, p, mk, go, n0, n, a, left, t0, ne, u,
        Z.thief_turn(set, kinds, gr, t0, last, ps, parts, t, y, w, F.Watch{j, mk, held, p, go}, left, le, am, H.watching(m, held, p, turn, j, w, mk, go, n, a, M.ones(Bool.not(Z.waits(1n+left, t0))), fm, ec, u)))
    case None{}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w)), j), mk, go, n, a, risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w), left))), M.clash(u))
    case Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w)), j), mk, go, n, a, risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w), left))), M.clash(u))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w)), j), mk, go, n, a, risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w), left))), M.clash(u))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w)), j), mk, go, n, a, risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w), left))), M.clash(u))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w)), j), mk, go, n, a, risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w), left))), M.clash(u))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w)), j), mk, go, n, a, risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w), left))), M.clash(u))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w)), j), mk, go, n, a, risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w), left))), M.clash(u))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w)), j), mk, go, n, a, risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w), left))), M.clash(u))
    case Some{G.Still{}}:
      Empty.absurd(Yes(H.mate(V.look(G.settle(y, G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w)), j), mk, go, n, a, risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, w), left))), M.clash(u))

def lift_oven(+j: Nat, +y: Nat, +parts: +List<G.Part>, +whole: U32, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +ep: {List.get(&2, G.Part, parts, y) == Some{G.Lifter{set, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ov: Yes(H.oven_ok(List.get(&2, G.Part, parts, j), whole))) -> No(Nat.is_eq(y, j)):
  apart(Nat.is_eq(y, j), y, j, parts, (%Equal.sym(Nat, kind(List.get(&2, G.Part, parts, j)), 3n, oven_kind(List.get(&2, G.Part, parts, j), whole, ov)) : Yes(Bool.not(Nat.is_eq(kind(List.get(&2, G.Part, parts, y)), _)));
    (%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, y), Some{G.Lifter{set, kinds, gr, 11, 60}}, ep) : Yes(Bool.not(Nat.is_eq(kind(_), 3n))); {==})), {==})

def mates_rob(js: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +y: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +h: Nat, +mk: G.Maker, +go: Nat, +n0: Nat, +g2: G.Grain, +ps2: +List<B.Partner>, +left: Nat, +fm: Yes(H.fair_maker(mk, go)), +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +t0: U32, +last: Nat, +ps: +List<B.Partner>,
  +ep: {List.get(&2, G.Part, parts, y) == Some{G.Lifter{set, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +nh: No(Nat.is_eq(y, h)), +le: Le(left, 1n), +am: Yes(FF.among(61n, t0)), +ov: Yes(ovens(js, parts, mk, g2, go, ps2)),
  +u: Yes(mates(js, G.Work{cells, done, y <> r, sold, b1, b2}, h, mk, go, n0, M.ones(Bool.not(Z.waits(1n+left, t0)))))) -> Yes(mates(js, G.visit(Some{G.Lift{t0, last, ps}}, Some{G.Lifter{set, kinds, gr, 11, 60}}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}), h, mk, go, n0, risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}), left))):
  match js:
    case Nil{}:
      {==}
    case Con{+j, +q}:
      +rk = {M.ones(Bool.not(Z.waits(1n+left, t0))) : Nat}
      +a = {one_at(G.Work{cells, done, y <> r, sold, b1, b2}, h, mk, go, n0, rk, j) : Bool}
      +b = {mates(q, G.Work{cells, done, y <> r, sold, b1, b2}, h, mk, go, n0, rk) : Bool}
      +pj = {List.get(&2, G.Part, parts, j) : Maybe<&2, G.Part>}
      +o1 = {H.oven_ok(pj, G.whole_of(mk)) : Bool}
      +o2 = {K.listed(g2, go, ps2, j) : Bool}
      +o3 = {ovens(q, parts, mk, g2, go, ps2) : Bool}
      +oj = {R.and_l(o1, o2, R.and_l(Bool.and(o1, o2), o3, ov)) : Yes(o1)}
      +ne = {lift_oven(j, y, parts, G.whole_of(mk), set, kinds, gr, ep, oj) : No(Nat.is_eq(y, j))}
      +dj = {Q.spots(j, done) : Nat}
      +tj = {Q.spots(j, r) : Nat}
      +d = {Q.spots(h, done) : Nat}
      +cj = {List.get(&2, G.Cell, cells, j) : Maybe<&2, G.Cell>}
      +l1 = {Nat.is_le(Nat.add(dj, tj), 1n) : Bool}
      +m1 = {H.mate(cj, mk, go, Nat.add(d, n0), Nat.sub(1n+dj, d), rk) : Bool}
      +u1 = {(%ne : Yes(one(cj, dj, Nat.add(M.ones(_), tj), d, mk, go, n0, rk)); R.and_l(a, b, u)) : Yes(one(cj, dj, tj, d, mk, go, n0, rk))}
      +rk2 = {risk_of(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}), left) : Nat}
      +cl = {Some{G.Lift{t0, last, ps}} : Maybe<&2, G.Cell>}
      R.and_i(one_at(G.visit(Some{G.Lift{t0, last, ps}}, Some{G.Lifter{set, kinds, gr, 11, 60}}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}), h, mk, go, n0, rk2, j), mates(q, G.visit(Some{G.Lift{t0, last, ps}}, Some{G.Lifter{set, kinds, gr, 11, 60}}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}), h, mk, go, n0, rk2),
        one_by(V.look(G.visit(Some{G.Lift{t0, last, ps}}, Some{G.Lifter{set, kinds, gr, 11, 60}}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}), j), dj, tj, d, Q.spots(j, X.done_of(G.visit(Some{G.Lift{t0, last, ps}}, Some{G.Lifter{set, kinds, gr, 11, 60}}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}))), Q.spots(j, X.todo_of(G.visit(Some{G.Lift{t0, last, ps}}, Some{G.Lifter{set, kinds, gr, 11, 60}}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}))), Q.spots(h, X.done_of(G.visit(Some{G.Lift{t0, last, ps}}, Some{G.Lifter{set, kinds, gr, 11, 60}}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}))), mk, go, n0, rk2, Tu.visit_done(cl, Some{G.Lifter{set, kinds, gr, 11, 60}}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, j, ne), Tu.visit_todo(cl, Some{G.Lifter{set, kinds, gr, 11, 60}}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, j, oven_rail(pj, G.whole_of(mk), oj)), Tu.visit_done(cl, Some{G.Lifter{set, kinds, gr, 11, 60}}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, h, nh),
          R.and_i(l1, H.mate(V.look(G.visit(Some{G.Lift{t0, last, ps}}, Some{G.Lifter{set, kinds, gr, 11, 60}}, parts, t, y, G.Work{cells, done, r, sold, b1, b2}), j), mk, go, Nat.add(d, n0), Nat.sub(1n+dj, d), rk2), R.and_l(l1, m1, u1),
            rob_mate(cj, j, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, mk, go, n0, Nat.add(d, n0), Nat.sub(1n+dj, d), left, fm, set, kinds, gr, t0, last, ps, le, am, (%Equal.sym(Bool, Nat.is_eq(y, j), False{}, ne) : Yes(Bool.not(_)); {==}), {==}, R.and_r(l1, m1, u1)))),
        mates_rob(q, parts, t, y, cells, done, r, sold, b1, b2, h, mk, go, n0, g2, ps2, left, fm, set, kinds, gr, t0, last, ps, ep, nh, le, am, R.and_r(Bool.and(o1, o2), o3, ov), R.and_r(a, b, u)))

# ---- The hungry unloader's own visit, in which nothing moves ----

def empty_mate(part: Maybe<&2, G.Part>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +j: Nat, +h: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +mk: G.Maker, +go: Nat, +n0: Nat, +kinds: Nat, +last: Nat, +gr: G.Grain, +ps: +List<B.Partner>,
  +ep: {List.get(&2, G.Part, parts, j) == part : Maybe<&2, G.Part>}, +ec: {List.get(&2, G.Cell, cells, j) == Some{G.Craft{m, held, p, turn}} : Maybe<&2, G.Cell>}, +ov: Yes(H.oven_ok(part, G.whole_of(mk))), +li: Yes(K.listed(gr, go, ps, j)),
  +tr: Yes(Z.tries(List.length(&2, Nat, G.needs_of(mk)), kinds, last)), +ln: Yes(Z.same_len(held, G.needs_of(mk))), +y: Yes(V.dries(kinds, last, gr, go, ps, parts, cells, h))) -> Yes(Nat.is_eq(Z.all(held), 0n)):
  match part:
    case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
      +l = {List.length(&2, Nat, G.needs_of(mk)) : Nat}
      Z.nones_all(held, l, Z.len_same(held, G.needs_of(mk), ln), Z.nones_dry(l, kinds, last, gr, go, ps, parts, cells, h, j, m, held, p, turn, powered, late, gain, full, near, ep, ec, li, tr, y))
    case None{}:
      Empty.absurd(Yes(Nat.is_eq(Z.all(held), 0n)), M.clash(ov))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      Empty.absurd(Yes(Nat.is_eq(Z.all(held), 0n)), M.clash(ov))
    case Some{G.Hub{+nr}}:
      Empty.absurd(Yes(Nat.is_eq(Z.all(held), 0n)), M.clash(ov))
    case Some{G.Cross{+nr}}:
      Empty.absurd(Yes(Nat.is_eq(Z.all(held), 0n)), M.clash(ov))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      Empty.absurd(Yes(Nat.is_eq(Z.all(held), 0n)), M.clash(ov))
    case Some{G.Gate{+kd, +it, +nr}}:
      Empty.absurd(Yes(Nat.is_eq(Z.all(held), 0n)), M.clash(ov))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      Empty.absurd(Yes(Nat.is_eq(Z.all(held), 0n)), M.clash(ov))
    case Some{G.Stack{+dk, +fr, +nr}}:
      Empty.absurd(Yes(Nat.is_eq(Z.all(held), 0n)), M.clash(ov))
    case Some{G.Sink{+gl}}:
      Empty.absurd(Yes(Nat.is_eq(Z.all(held), 0n)), M.clash(ov))
    case Some{G.Fixed{}}:
      Empty.absurd(Yes(Nat.is_eq(Z.all(held), 0n)), M.clash(ov))

def hungry_mate(c: Maybe<&2, G.Cell>, +j: Nat, +h: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +mk: G.Maker, +go: Nat, +n0: Nat, +dj: Nat, +rk: Nat, +rk2: Nat, +kinds: Nat, +last: Nat, +gr: G.Grain, +ps: +List<B.Partner>,
  +ec: {List.get(&2, G.Cell, cells, j) == c : Maybe<&2, G.Cell>}, +ov: Yes(H.oven_ok(List.get(&2, G.Part, parts, j), G.whole_of(mk))), +li: Yes(K.listed(gr, go, ps, j)),
  +tr: Yes(Z.tries(List.length(&2, Nat, G.needs_of(mk)), kinds, last)), +la: Le(dj, 1n), +dr: Yes(Bool.or(Bool.not(V.ready(n0)), V.dries(kinds, last, gr, go, ps, parts, cells, h))), +u: Yes(H.mate(c, mk, go, n0, 1n+dj, rk))) -> Yes(H.mate(c, mk, go, 1n+n0, dj, rk2)):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      +ga = {L.same_maker(m, mk) : Bool}
      +gb = {Z.same_len(held, G.needs_of(mk)) : Bool}
      +gc = {Nat.is_eq(G.nth0(held, go), 0n) : Bool}
      +gd = {P.pace(n0, 1n+dj, rk, Z.all(held), p) : Bool}
      +ln = {R.and_r(ga, gb, R.and_l(Bool.and(ga, gb), Bool.and(gc, gd), u)) : Yes(gb)}
      +nr = {Bool.not(V.ready(n0)) : Bool}
      +em = {Nat.is_eq(Z.all(held), 0n) : Bool}
      H.join4(ga, gb, gc, P.pace(1n+n0, dj, rk2, Z.all(held), p), R.and_l(ga, gb, R.and_l(Bool.and(ga, gb), Bool.and(gc, gd), u)), ln, R.and_l(gc, gd, R.and_r(Bool.and(ga, gb), Bool.and(gc, gd), u)),
        P.pace_off(n0, dj, la, rk, rk2, Z.all(held), p,
          T.either(nr, V.dries(kinds, last, gr, go, ps, parts, cells, h), Yes(Bool.or(nr, em)), dr, z => T.or_l(nr, em, z),
            z => T.or_r(nr, em, empty_mate(List.get(&2, G.Part, parts, j), m, held, p, turn, j, h, parts, cells, mk, go, n0, kinds, last, gr, ps, {==}, ec, ov, li, tr, ln, z))),
          R.and_r(gc, gd, R.and_r(Bool.and(ga, gb), Bool.and(gc, gd), u))))
    case None{}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Still{}}:
      Empty.absurd(Yes(False{}), M.clash(u))

def low_done(+dj: Nat, +tj: Nat, y: Le(Nat.add(dj, tj), 1n)) -> Le(dj, 1n):
  A.le_trans(dj, Nat.add(dj, tj), 1n, A.le_add_r(dj, tj), y)

def mates_hungry(js: +List<Nat>, +h: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +nc: G.Cell, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat, +rk2: Nat, +kinds: Nat, +last: Nat, +gr: G.Grain, +ps: +List<B.Partner>, +set: Maybe<&2, Nat>, +kd: Nat, +g2: G.Grain,
  +ep: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{set, kd, g2, 11, 60}} : Maybe<&2, G.Part>}, +dh: {Q.spots(h, done) == 0n : Nat}, +ov: Yes(ovens(js, parts, mk, gr, go, ps)),
  +tr: Yes(Z.tries(List.length(&2, Nat, G.needs_of(mk)), kinds, last)), +dr: Yes(Bool.or(Bool.not(V.ready(n0)), V.dries(kinds, last, gr, go, ps, parts, cells, h))), +u: Yes(mates(js, G.Work{cells, done, h <> r, sold, b1, b2}, h, mk, go, n0, rk))) -> Yes(mates(js, G.Work{List.set(&2, G.Cell, cells, h, nc), h <> done, r, sold, b1, b2}, h, mk, go, n0, rk2)):
  match js:
    case Nil{}:
      {==}
    case Con{+j, +q}:
      +a = {one_at(G.Work{cells, done, h <> r, sold, b1, b2}, h, mk, go, n0, rk, j) : Bool}
      +b = {mates(q, G.Work{cells, done, h <> r, sold, b1, b2}, h, mk, go, n0, rk) : Bool}
      +pj = {List.get(&2, G.Part, parts, j) : Maybe<&2, G.Part>}
      +o1 = {H.oven_ok(pj, G.whole_of(mk)) : Bool}
      +o2 = {K.listed(gr, go, ps, j) : Bool}
      +o3 = {ovens(q, parts, mk, gr, go, ps) : Bool}
      +oj = {R.and_l(o1, o2, R.and_l(Bool.and(o1, o2), o3, ov)) : Yes(o1)}
      +ol = {R.and_r(o1, o2, R.and_l(Bool.and(o1, o2), o3, ov)) : Yes(o2)}
      +ne = {lift_oven(j, h, parts, G.whole_of(mk), set, kd, g2, ep, oj) : No(Nat.is_eq(h, j))}
      +dj = {Q.spots(j, done) : Nat}
      +tj = {Q.spots(j, r) : Nat}
      +d = {Q.spots(h, done) : Nat}
      +cj = {List.get(&2, G.Cell, cells, j) : Maybe<&2, G.Cell>}
      +l1 = {Nat.is_le(Nat.add(dj, tj), 1n) : Bool}
      +m1 = {H.mate(cj, mk, go, n0, 1n+dj, rk) : Bool}
      +u1 = {(%dh : Yes(one(cj, dj, tj, _, mk, go, n0, rk)); (%ne : Yes(one(cj, dj, Nat.add(M.ones(_), tj), d, mk, go, n0, rk)); R.and_l(a, b, u))) : Yes(one(cj, dj, tj, 0n, mk, go, n0, rk))}
      +ch = {List.get(&2, G.Cell, List.set(&2, G.Cell, cells, h, nc), j) : Maybe<&2, G.Cell>}
      +nn = {(%Equal.sym(Bool, Nat.is_eq(h, j), False{}, ne) : Yes(Bool.not(_)); {==}) : Yes(Bool.not(Nat.is_eq(h, j)))}
      R.and_i(one_at(G.Work{List.set(&2, G.Cell, cells, h, nc), h <> done, r, sold, b1, b2}, h, mk, go, n0, rk2, j), mates(q, G.Work{List.set(&2, G.Cell, cells, h, nc), h <> done, r, sold, b1, b2}, h, mk, go, n0, rk2),
        one_by(ch, dj, tj, 1n, Q.spots(j, h <> done), tj, Q.spots(h, h <> done), mk, go, n0, rk2, Equal.cong(Bool, Nat, z => Nat.add(M.ones(z), dj), Nat.is_eq(h, j), False{}, ne), {==},
          Equal.trans(Nat, Q.spots(h, h <> done), 1n+d, 1n, Equal.cong(Bool, Nat, z => Nat.add(M.ones(z), d), Nat.is_eq(h, h), True{}, A.is_eq_refl(h)), Equal.cong(Nat, Nat, z => 1n+z, d, 0n, dh)),
          R.and_i(l1, H.mate(ch, mk, go, 1n+n0, Nat.sub(dj, 0n), rk2), R.and_l(l1, m1, u1),
            (%Equal.sym(Maybe<&2, G.Cell>, ch, cj, V.get_other(cells, h, j, nc, nn)) : Yes(H.mate(_, mk, go, 1n+n0, Nat.sub(dj, 0n), rk2)); (%Equal.sym(Nat, Nat.sub(dj, 0n), dj, F.sub_zero(dj)) : Yes(H.mate(cj, mk, go, 1n+n0, _, rk2));
              hungry_mate(cj, j, h, parts, cells, mk, go, n0, dj, rk, rk2, kinds, last, gr, ps, {==}, oj, ol, tr, low_done(dj, tj, R.and_l(l1, m1, u1)), dr, R.and_r(l1, m1, u1)))))),
        mates_hungry(q, h, parts, cells, done, r, sold, b1, b2, nc, mk, go, n0, rk, rk2, kinds, last, gr, ps, set, kd, g2, ep, dh, R.and_r(Bool.and(o1, o2), o3, ov), tr, dr, R.and_r(a, b, u)))

# ---- Between two ticks ----

def pace_wide(+n: Nat, +a: Nat, +a2: Nat, +rk: Nat, +s: Nat, +p: U32, +l: Le(a, a2), +y: Yes(P.pace(n, a, rk, s, p))) -> Yes(P.pace(n, a2, rk, s, p)):
  +g = {Nat.is_lt(5n, n) : Bool}
  +i = {Nat.is_le(n, 5n) : Bool}
  +c = {FF.among(7n, p) : Bool}
  +d = {FF.among(Nat.add(7n, a), p) : Bool}
  +d2 = {FF.among(Nat.add(7n, a2), p) : Bool}
  +e = {Nat.is_le(1n+rk, s) : Bool}
  T.either(P.early(n, a, p), P.late(n, a, rk, s, p), Yes(P.pace(n, a2, rk, s, p)), y,
    +z => T.or_l(P.early(n, a2, p), P.late(n, a2, rk, s, p), R.and_i(i, FF.among(Nat.add(n, a2), p), R.and_l(i, FF.among(Nat.add(n, a), p), z), P.among_le(Nat.add(n, a), Nat.add(n, a2), p, A.add_le_add_l(n, a, a2, l), R.and_r(i, FF.among(Nat.add(n, a), p), z)))),
    +z => T.or_r(P.early(n, a2, p), P.late(n, a2, rk, s, p), R.and_i(g, Bool.or(c, Bool.and(e, d2)), R.and_l(g, Bool.or(c, Bool.and(e, d)), z),
      T.either(c, Bool.and(e, d), Yes(Bool.or(c, Bool.and(e, d2))), R.and_r(g, Bool.or(c, Bool.and(e, d)), z), v => T.or_l(c, Bool.and(e, d2), v),
        +v => T.or_r(c, Bool.and(e, d2), R.and_i(e, d2, R.and_l(e, d, v), P.among_le(Nat.add(7n, a), Nat.add(7n, a2), p, A.add_le_add_l(7n, a, a2, l), R.and_r(e, d, v))))))))

def mate_wide(c: Maybe<&2, G.Cell>, +mk: G.Maker, +go: Nat, +n0: Nat, +a: Nat, +a2: Nat, +rk: Nat, +rk2: Nat, +l: Le(a, a2), +l2: Le(rk2, rk), +u: Yes(H.mate(c, mk, go, n0, a, rk))) -> Yes(H.mate(c, mk, go, n0, a2, rk2)):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      +ga = {L.same_maker(m, mk) : Bool}
      +gb = {Z.same_len(held, G.needs_of(mk)) : Bool}
      +gc = {Nat.is_eq(G.nth0(held, go), 0n) : Bool}
      +gd = {P.pace(n0, a, rk, Z.all(held), p) : Bool}
      +s = {Z.all(held) : Nat}
      R.and_i(Bool.and(ga, gb), Bool.and(gc, P.pace(n0, a2, rk2, s, p)), R.and_l(Bool.and(ga, gb), Bool.and(gc, gd), u), R.and_i(gc, P.pace(n0, a2, rk2, s, p), R.and_l(gc, gd, R.and_r(Bool.and(ga, gb), Bool.and(gc, gd), u)),
        pace_wide(n0, a, a2, rk2, s, p, l, P.pace_on(n0, a, rk, rk2, s, s, p, A.add_le_add_r(rk2, rk, s, l2), R.and_r(gc, gd, R.and_r(Bool.and(ga, gb), Bool.and(gc, gd), u))))))
    case None{}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(False{}), M.clash(u))
    case Some{G.Still{}}:
      Empty.absurd(Yes(False{}), M.clash(u))

def mates_next(js: +List<Nat>, +cells: +List<G.Cell>, +done: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +order: +List<Nat>, +h: Nat, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat, +rk2: Nat, +eo: {order == List.reverse(&2, Nat, done) : +List<Nat>}, +dh: {Q.spots(h, done) == 1n : Nat}, +l2: Le(rk2, rk),
  +u: Yes(mates(js, G.Work{cells, done, Nil{}, sold, b1, b2}, h, mk, go, n0, rk))) -> Yes(mates(js, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, h, mk, go, 1n+n0, rk2)):
  match js:
    case Nil{}:
      {==}
    case Con{+j, +q}:
      +a = {one_at(G.Work{cells, done, Nil{}, sold, b1, b2}, h, mk, go, n0, rk, j) : Bool}
      +b = {mates(q, G.Work{cells, done, Nil{}, sold, b1, b2}, h, mk, go, n0, rk) : Bool}
      +dj = {Q.spots(j, done) : Nat}
      +cj = {List.get(&2, G.Cell, cells, j) : Maybe<&2, G.Cell>}
      +l1 = {Nat.is_le(Nat.add(dj, 0n), 1n) : Bool}
      +m1 = {H.mate(cj, mk, go, 1n+n0, Nat.sub(dj, 0n), rk) : Bool}
      +u1 = {(%dh : Yes(one(cj, dj, 0n, _, mk, go, n0, rk)); R.and_l(a, b, u)) : Yes(one(cj, dj, 0n, 1n, mk, go, n0, rk))}
      +ld = {low_done(dj, 0n, R.and_l(l1, m1, u1)) : Le(dj, 1n)}
      +tn = {(%Equal.sym(+List<Nat>, order, List.reverse(&2, Nat, done), eo) : {Q.spots(j, _) == dj : Nat}; Equal.trans(Nat, Q.spots(j, List.reverse(&2, Nat, done)), Nat.add(dj, 0n), dj, Q.spots_rev(j, done, Nil{}), A.add_zero(dj))) : {Q.spots(j, order) == dj : Nat}}
      R.and_i(one_at(G.Work{cells, Nil{}, order, 0n, False{}, False{}}, h, mk, go, 1n+n0, rk2, j), mates(q, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, h, mk, go, 1n+n0, rk2),
        one_by(cj, 0n, dj, 0n, 0n, Q.spots(j, order), 0n, mk, go, 1n+n0, rk2, {==}, tn, {==},
          R.and_i(Nat.is_le(dj, 1n), H.mate(cj, mk, go, 1n+n0, 1n, rk2), ld,
            mate_wide(cj, mk, go, 1n+n0, dj, 1n, rk, rk2, ld, l2, (%F.sub_zero(dj) : Yes(H.mate(cj, mk, go, 1n+n0, _, rk)); R.and_r(l1, m1, u1))))),
        mates_next(q, cells, done, sold, b1, b2, order, h, mk, go, n0, rk, rk2, eo, dh, l2, R.and_r(a, b, u)))

# ---- The deliveries at the start of a tick ----

def mates_pour(js: +List<Nat>, +cells: +List<G.Cell>, +order: +List<Nat>, +feeds: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +h: Nat, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat, +gr: G.Grain, +ps: +List<B.Partner>, +fm: Yes(H.fair_maker(mk, go)),
  +ov: Yes(ovens(js, parts, mk, gr, go, ps)), +ln: Yes(Q.line(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), X.start(G.Work{cells, Nil{}, order, 0n, False{}, False{}}, parts, False{}))), +u: Yes(mates(js, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, h, mk, go, n0, rk))) -> Yes(mates(js, G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), h, mk, go, n0, rk)):
  match js:
    case Nil{}:
      {==}
    case Con{+j, +q}:
      +v = {G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})) : G.Work}
      +a = {one_at(G.Work{cells, Nil{}, order, 0n, False{}, False{}}, h, mk, go, n0, rk, j) : Bool}
      +b = {mates(q, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, h, mk, go, n0, rk) : Bool}
      +pj = {List.get(&2, G.Part, parts, j) : Maybe<&2, G.Part>}
      +o1 = {H.oven_ok(pj, G.whole_of(mk)) : Bool}
      +o2 = {K.listed(gr, go, ps, j) : Bool}
      +o3 = {ovens(q, parts, mk, gr, go, ps) : Bool}
      +oj = {R.and_l(o1, o2, R.and_l(Bool.and(o1, o2), o3, ov)) : Yes(o1)}
      +tj = {Q.spots(j, order) : Nat}
      +cj = {List.get(&2, G.Cell, cells, j) : Maybe<&2, G.Cell>}
      +l1 = {Nat.is_le(tj, 1n) : Bool}
      +m1 = {H.mate(cj, mk, go, n0, 1n, rk) : Bool}
      +u1 = {R.and_l(a, b, u) : Yes(Bool.and(l1, m1))}
      R.and_i(one_at(v, h, mk, go, n0, rk, j), mates(q, v, h, mk, go, n0, rk),
        one_by(V.look(v, j), 0n, tj, 0n, Q.spots(j, X.done_of(v)), Q.spots(j, X.todo_of(v)), Q.spots(h, X.done_of(v)), mk, go, n0, rk, Tu.line_done(v, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, j, parts, ln), Tu.line_todo(v, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, j, parts, oven_rail(pj, G.whole_of(mk), oj), ln), Tu.line_done(v, G.Work{cells, Nil{}, order, 0n, False{}, False{}}, h, parts, ln),
          R.and_i(l1, H.mate(V.look(v, j), mk, go, n0, 1n, rk), R.and_l(l1, m1, u1), H.mate_pour(cj, j, mk, go, n0, 1n, rk, fm, feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}, {==}, R.and_r(l1, m1, u1)))),
        mates_pour(q, cells, order, feeds, parts, t, levels, h, mk, go, n0, rk, gr, ps, fm, R.and_r(Bool.and(o1, o2), o3, ov), ln, R.and_r(a, b, u)))
