import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandBlocks.bend as X
import ./RandFrame.bend as Fr
import ./RandGive.bend as H
import ./RandJoin.bend as J
import ./RandLone.bend as L
import ./RandMore.bend as U
import ./RandMoves.bend as V
import ./RandRefs.bend as F
import ./RandSide.bend as S
import ./RandStill.bend as Q

# One visit in the whole print (step): a visit in the part that the block belongs to, and
# nothing in the other part, but that its last block may be moved to the front.

# The whole print x is the parts p and q side by side, for some lists.
# n, m: how often the last block of the list of p and of q has to be moved to the front.
def Halves(+s: Bool, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +x: G.Work, +p: G.Work, +q: G.Work, +n: Nat, +m: Nat) -> Data:
  Sigma<&2, &2, +List<Nat>, +d => Sigma<&2, &2, +List<Nat>, +t =>
    M.Both({x == J.mix(s, own, p, q, d, t) : G.Work}, M.Both(M.Both(J.Part(s, own, ks, p), J.Part(Bool.not(s), own, js, q)), M.Both(J.Lists(s, own, p, n, d, t), J.Lists(Bool.not(s), own, q, m, d, t))))>>

# After a visit in p: whether the last block is moved, and how often that is still to be done in q.
def Step(+s: Bool, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +x: G.Work, f: Bool -> G.Work, +q: G.Work) -> Data:
  Sigma<&2, &2, Bool, +swap => Sigma<&2, &2, Nat, +m => Halves(s, own, ks, js, x, f(swap), q, 0n, m)>>

# ---- A cell put down ----

def role_there(+s: Bool, +own: +List<Bool>, +ks: +List<S.Role>, +cs: +List<G.Cell>, +i: Nat, e: {S.kinds(cs, s, own) == ks : +List<S.Role>}) -> {S.kindm(S.get(cs, i), s, own) == S.kind_at(ks, i) : Maybe<&2, S.Role>}:
  %e : {S.kindm(S.get(cs, i), s, own) == S.kind_at(_, i) : Maybe<&2, S.Role>}
  Equal.sym(Maybe<&2, S.Role>, S.kind_at(S.kinds(cs, s, own), i), S.kindm(S.get(cs, i), s, own), S.get_kind(cs, i, s, own))

def put_part(+s: Bool, +own: +List<Bool>, +ks: +List<S.Role>, +w: G.Work, +i: Nat, +c: G.Cell, +d: +List<Nat>, +t: +List<Nat>, +o: F.Yes(S.on(s, own, i)), +g: J.Part(s, own, ks, w),
  +k: {S.kind_at(ks, i) == Some{S.kind(c, s, own)} : Maybe<&2, S.Role>}) ->
    J.Part(s, own, ks, G.Work{S.set(J.cells_of(w), i, c), d, t, Fr.sold_of(w), Fr.wrong_of(w), Fr.lost_of(w)}):
  +cs = J.cells_of(w)
  +a = J.alone_eq(s, own, ks, w, g)
  +r = J.roles_eq(s, own, ks, w, g)
  ((%S.set_on(s, cs, own, Nil{}, i, c, o) : {_ == S.set(cs, i, c) : +List<G.Cell>};
    %Equal.sym(+List<G.Cell>, S.glue(s, cs, own, Nil{}), cs, a) : {S.set(_, i, c) == S.set(cs, i, c) : +List<G.Cell>}; {==}),
   Equal.trans(+List<S.Role>, S.kinds(S.set(cs, i, c), s, own), S.kinds(cs, s, own), ks,
     S.set_kind(cs, i, c, s, own, Equal.trans(Maybe<&2, S.Role>, S.kindm(S.get(cs, i), s, own), S.kind_at(ks, i), Some{S.kind(c, s, own)}, role_there(s, own, ks, cs, i, r), k)), r))

def same_cells(+s: Bool, +own: +List<Bool>, +ks: +List<S.Role>, +w: G.Work, +d: +List<Nat>, +t: +List<Nat>, +l: Bool, g: J.Part(s, own, ks, w)) -> J.Part(s, own, ks, G.Work{J.cells_of(w), d, t, Fr.sold_of(w), Fr.wrong_of(w), l}):
  g

# ---- After the update ----

def done_eq(-s: Bool, -own: +List<Bool>, -w: G.Work, -n: Nat, -d: +List<Nat>, -t: +List<Nat>, l: J.Lists(s, own, w, n, d, t)) -> {J.sift(d, s, own) == J.done_of(w) : +List<Nat>}:
  (a, b) = l
  a

def todo_eq(-s: Bool, -own: +List<Bool>, -w: G.Work, -n: Nat, -d: +List<Nat>, -t: +List<Nat>, l: J.Lists(s, own, w, n, d, t)) -> {J.sift(t, s, own) == L.shifts(n, L.todo_of(w)) : +List<Nat>}:
  (a, b) = l
  b

def on_done(+s: Bool, +own: +List<Bool>, +i: Nat, +d: +List<Nat>, +e: +List<Nat>, o: F.Yes(S.on(s, own, i)), h: {J.sift(d, s, own) == e : +List<Nat>}) -> {J.sift(i <> d, s, own) == i <> e : +List<Nat>}:
  %Equal.sym(Bool, S.on(s, own, i), True{}, o) : {J.sift_if(_, i, J.sift(d, s, own)) == i <> e : +List<Nat>}
  %Equal.sym(+List<Nat>, J.sift(d, s, own), e, h) : {i <> _ == i <> e : +List<Nat>}
  {==}

def off_done(+s: Bool, +own: +List<Bool>, +i: Nat, +d: +List<Nat>, +e: +List<Nat>, o: F.Yes(S.on(s, own, i)), h: {J.sift(d, Bool.not(s), own) == e : +List<Nat>}) -> {J.sift(i <> d, Bool.not(s), own) == e : +List<Nat>}:
  %Equal.sym(Bool, S.on(Bool.not(s), own, i), False{}, J.off(s, own, i, o)) : {J.sift_if(_, i, J.sift(d, Bool.not(s), own)) == e : +List<Nat>}
  h

def on_todo(+c: Fr.Frame, +r: +List<Nat>, +u: +List<Nat>, +k: +List<Nat>, +ok: F.Yes(H.all_on(k, c)), h: {J.sift(r, Fr.side(c), Fr.own(c)) == u : +List<Nat>}) -> {J.sift(J.cat(r, k), Fr.side(c), Fr.own(c)) == J.cat(u, k) : +List<Nat>}:
  %Equal.sym(+List<Nat>, J.sift(J.cat(r, k), Fr.side(c), Fr.own(c)), J.cat(J.sift(r, Fr.side(c), Fr.own(c)), J.sift(k, Fr.side(c), Fr.own(c))), J.sift_cat(r, k, Fr.side(c), Fr.own(c))) : {_ == J.cat(u, k) : +List<Nat>}
  %Equal.sym(+List<Nat>, J.sift(r, Fr.side(c), Fr.own(c)), u, h) : {J.cat(_, J.sift(k, Fr.side(c), Fr.own(c))) == J.cat(u, k) : +List<Nat>}
  %Equal.sym(+List<Nat>, J.sift(k, Fr.side(c), Fr.own(c)), k, J.sift_all(k, c, ok)) : {J.cat(u, _) == J.cat(u, k) : +List<Nat>}
  {==}

def off_todo(+c: Fr.Frame, +r: +List<Nat>, +u: +List<Nat>, +k: +List<Nat>, +ok: F.Yes(H.all_on(k, c)), h: {J.sift(r, Bool.not(Fr.side(c)), Fr.own(c)) == u : +List<Nat>}) -> {J.sift(J.cat(r, k), Bool.not(Fr.side(c)), Fr.own(c)) == u : +List<Nat>}:
  %Equal.sym(+List<Nat>, J.sift(J.cat(r, k), Bool.not(Fr.side(c)), Fr.own(c)), J.cat(J.sift(r, Bool.not(Fr.side(c)), Fr.own(c)), J.sift(k, Bool.not(Fr.side(c)), Fr.own(c))), J.sift_cat(r, k, Bool.not(Fr.side(c)), Fr.own(c))) : {_ == u : +List<Nat>}
  %Equal.sym(+List<Nat>, J.sift(k, Bool.not(Fr.side(c)), Fr.own(c)), Nil{}, J.sift_none(k, c, ok)) : {J.cat(J.sift(r, Bool.not(Fr.side(c)), Fr.own(c)), _) == u : +List<Nat>}
  %Equal.sym(+List<Nat>, J.cat(J.sift(r, Bool.not(Fr.side(c)), Fr.own(c)), Nil{}), J.sift(r, Bool.not(Fr.side(c)), Fr.own(c)), J.cat_nil(J.sift(r, Bool.not(Fr.side(c)), Fr.own(c)))) : {_ == u : +List<Nat>}
  h

# w: the part after the update of block i, d and t the lists of the whole print then.
def put_down(gone: Bool, +s: Bool, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +w: G.Work, +q: G.Work, +c: G.Cell, +i: Nat, +d: +List<Nat>, +t: +List<Nat>, +m: Nat, +o: F.Yes(S.on(s, own, i)),
  +g: J.Part(s, own, ks, w), +gq: J.Part(Bool.not(s), own, js, q), +k: {S.kind_at(ks, i) == Some{S.kind(c, s, own)} : Maybe<&2, S.Role>}, +l: J.Lists(s, own, w, 0n, d, t), +lq: J.Lists(Bool.not(s), own, q, m, d, t)) ->
    Step(s, own, ks, js, G.requeue(gone, c, i, J.mix(s, own, w, q, d, t)), swap => L.requeue(gone, swap, c, i, w), q):
  match gone w:
    case False{} G.Work{+cells, +dn, +td, +sold, +wr, +ls}:
      +ww = {G.Work{cells, dn, td, sold, wr, ls} : G.Work}
      (False{}, (m, (i <> d, (t, (
        (%Equal.sym(+List<G.Cell>, S.set(S.glue(s, cells, own, J.cells_of(q)), i, c), S.glue(s, S.set(cells, i, c), own, J.cells_of(q)), S.set_on(s, cells, own, J.cells_of(q), i, c, o)) :
          {G.Work{_, i <> d, t, Nat.add(sold, Fr.sold_of(q)), wr || Fr.wrong_of(q), ls || Fr.lost_of(q)} == J.mix(s, own, G.Work{S.set(cells, i, c), i <> dn, td, sold, wr, ls}, q, i <> d, t) : G.Work}; {==}),
        ((put_part(s, own, ks, ww, i, c, i <> dn, td, o, g, k), gq),
         ((on_done(s, own, i, d, dn, o, done_eq(s, own, ww, 0n, d, t, l)), todo_eq(s, own, ww, 0n, d, t, l)),
          (off_done(s, own, i, d, J.done_of(q), o, done_eq(Bool.not(s), own, q, m, d, t, lq)), todo_eq(Bool.not(s), own, q, m, d, t, lq)))))))))
    case True{} G.Work{+cells, +dn, +td, +sold, +wr, +ls}:
      +ww = {G.Work{cells, dn, td, sold, wr, ls} : G.Work}
      +a = J.last_on(t, s, own)
      +b = J.last_on(t, Bool.not(s), own)
      (a, (J.one_more(b, m), (d, (M.swap(t), (
        (%Equal.sym(+List<G.Cell>, S.set(S.glue(s, cells, own, J.cells_of(q)), i, c), S.glue(s, S.set(cells, i, c), own, J.cells_of(q)), S.set_on(s, cells, own, J.cells_of(q), i, c, o)) :
          {G.Work{_, d, M.swap(t), Nat.add(sold, Fr.sold_of(q)), wr || Fr.wrong_of(q), ls || Fr.lost_of(q)} == J.mix(s, own, G.Work{S.set(cells, i, c), dn, L.swap_if(a, td), sold, wr, ls}, q, d, M.swap(t)) : G.Work}; {==}),
        ((put_part(s, own, ks, ww, i, c, dn, L.swap_if(a, td), o, g, k), gq),
         ((done_eq(s, own, ww, 0n, d, t, l),
           (%Equal.sym(+List<Nat>, J.sift(M.swap(t), s, own), L.swap_if(a, J.sift(t, s, own)), J.sift_swap(t, s, own)) : {_ == L.swap_if(a, td) : +List<Nat>};
            %Equal.sym(+List<Nat>, J.sift(t, s, own), td, todo_eq(s, own, ww, 0n, d, t, l)) : {L.swap_if(a, _) == L.swap_if(a, td) : +List<Nat>}; {==})),
          (done_eq(Bool.not(s), own, q, m, d, t, lq),
           (%Equal.sym(+List<Nat>, J.sift(M.swap(t), Bool.not(s), own), L.swap_if(b, J.sift(t, Bool.not(s), own)), J.sift_swap(t, Bool.not(s), own)) : {_ == L.shifts(J.one_more(b, m), L.todo_of(q)) : +List<Nat>};
            %Equal.sym(+List<Nat>, J.sift(t, Bool.not(s), own), L.shifts(m, L.todo_of(q)), todo_eq(Bool.not(s), own, q, m, d, t, lq)) : {L.swap_if(b, _) == L.shifts(J.one_more(b, m), L.todo_of(q)) : +List<Nat>};
            J.more_shift(b, m, L.todo_of(q)))))))))))

# ---- The update ----

# What is asked of the print, seen from side s: its blocks point only at their own part or at blocks that refuse.
def Closed(+s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>) -> Data:
  Fr.Shut(J.base(s, own, parts, ks, js, outs))

def shut_role(p: Maybe<&2, G.Part>, +c: Fr.Frame, +i: Nat, +d: G.Cell, h: Fr.ShutM(c, p, i), k: {S.kind_at(Fr.mine(c), i) == Some{S.kind(d, Fr.side(c), Fr.own(c))} : Maybe<&2, S.Role>}) -> U.ShutRole(c, p, d, Fr.outs_at(Fr.outs(c), i)):
  match p:
    case None{}:
      {==}
    case Some{+q}:
      %k : F.Yes(Fr.shut_part(q, _, Fr.outs_at(Fr.outs(c), i), c))
      h

def beside_fits(+s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, q: G.Work, +d: +List<Nat>, +t: +List<Nat>, g: J.Part(Bool.not(s), own, js, q)) -> Fr.Fit(J.beside(s, own, parts, ks, js, outs, q, d, t)):
  match q:
    case G.Work{Nil{}, dn, td, sold, wr, ls}:
      {==}
    case G.Work{Con{+x, +r}, +dn, +td, +sold, +wr, +ls}:
      J.roles_eq(Bool.not(s), own, js, G.Work{x <> r, dn, td, sold, wr, ls}, g)

def bare_good(+c: Fr.Frame, +p: G.Work, g: J.Part(Fr.side(c), Fr.own(c), Fr.mine(c), p)) -> H.Good(c, J.bare(p)):
  +gg = g
  (J.alone_eq(Fr.side(c), Fr.own(c), Fr.mine(c), p, gg), (J.roles_eq(Fr.side(c), Fr.own(c), Fr.mine(c), p, gg), {==}))

# y: what the update does to the part without its lists.
def updated(y: G.Moved, +s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +p: G.Work, +q: G.Work, +i: Nat, +d: +List<Nat>, +t: +List<Nat>, +u: +List<Nat>, +m: Nat, +rr: S.Role,
  +o: F.Yes(S.on(s, own, i)), +k: {S.kind_at(ks, i) == Some{rr} : Maybe<&2, S.Role>}, +gq: J.Part(Bool.not(s), own, js, q),
  +dp: {J.sift(d, s, own) == J.done_of(p) : +List<Nat>}, +tp: {J.sift(t, s, own) == u : +List<Nat>}, +dq: {J.sift(d, Bool.not(s), own) == J.done_of(q) : +List<Nat>}, +tq: {J.sift(t, Bool.not(s), own) == L.shifts(m, L.todo_of(q)) : +List<Nat>},
  g: V.GoodMoved(J.beside(s, own, parts, ks, js, outs, q, d, t), rr, y)) ->
    Step(s, own, ks, js, G.settle(i, V.whole_moved(J.beside(s, own, parts, ks, js, outs, q, d, t), y)), swap => L.settle(swap, i, V.whole_moved(J.lone(s, own, parts, ks, js, outs, p, u), y)), q):
  match y:
    case G.Moved{+c, +v}:
      (e, h) = g
      +hh = {h : H.Good(J.beside(s, own, parts, ks, js, outs, q, d, t), v)}
      +fr = J.beside(s, own, parts, ks, js, outs, q, d, t)
      +a = H.alone_of(fr, v, hh)
      +r = H.roles_of(fr, v, hh)
      +n = H.todo_on(fr, v, hh)
      +w = Fr.whole(J.lone(s, own, parts, ks, js, outs, p, u), v)
      %Equal.sym(G.Work, Fr.whole(fr, v), J.mix(s, own, w, q, d, J.cat(t, Fr.todo_of(v))), J.then_mix(s, own, parts, ks, js, outs, p, q, d, t, u, v, a)) :
        Step(s, own, ks, js, G.requeue(G.cell_asleep(c), c, i, _), swap => L.requeue(G.cell_asleep(c), swap, c, i, w), q)
      put_down(G.cell_asleep(c), s, own, ks, js, w, q, c, i, d, J.cat(t, Fr.todo_of(v)), m, o,
        (S.glue_twice(s, J.cells_of(v), own, Nil{}, Nil{}), (%Equal.sym(+List<G.Cell>, S.glue(s, J.cells_of(v), own, Nil{}), J.cells_of(v), a) : {S.kinds(_, s, own) == ks : +List<S.Role>}; r)),
        gq, (%Equal.sym(S.Role, S.kind(c, s, own), rr, e) : {S.kind_at(ks, i) == Some{_} : Maybe<&2, S.Role>}; k),
        (dp, on_todo(fr, t, u, Fr.todo_of(v), n, tp)), (dq, off_todo(fr, t, L.shifts(m, L.todo_of(q)), Fr.todo_of(v), n, tq)))

# One visit, of block i of part p.
def visit_cell(cell: Maybe<&2, G.Cell>, +item: Maybe<&2, Nat>, +s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +tk: B.Tick, +p: G.Work, +q: G.Work, +i: Nat, +d: +List<Nat>, +t: +List<Nat>, +u: +List<Nat>, +m: Nat,
  +sh: Closed(s, own, parts, ks, js, outs), +fair: U.Drawn(item, Fr.outs_at(outs, i)),
  +o: F.Yes(S.on(s, own, i)), +gp: J.Part(s, own, ks, p), +gq: J.Part(Bool.not(s), own, js, q), +at: {S.kindm(cell, s, own) == S.kind_at(ks, i) : Maybe<&2, S.Role>},
  +dp: {J.sift(d, s, own) == J.done_of(p) : +List<Nat>}, +tp: {J.sift(t, s, own) == u : +List<Nat>}, +dq: {J.sift(d, Bool.not(s), own) == J.done_of(q) : +List<Nat>}, +tq: {J.sift(t, Bool.not(s), own) == L.shifts(m, L.todo_of(q)) : +List<Nat>}) ->
    Step(s, own, ks, js, X.visit(item, cell, List.get(&2, G.Part, parts, i), parts, tk, i, J.mix(s, own, p, q, d, t)), swap => L.visit(swap, item, cell, List.get(&2, G.Part, parts, i), parts, tk, i, J.with_todo(p, u)), q):
  match cell:
    case None{}:
      (False{}, (m, (i <> d, (t, ({==}, ((gp, gq), ((on_done(s, own, i, d, J.done_of(p), o, dp), tp), (off_done(s, own, i, d, J.done_of(q), o, dq), tq))))))))
    case Some{+c}:
      +fr = J.beside(s, own, parts, ks, js, outs, q, d, t)
      +fl = J.lone(s, own, parts, ks, js, outs, p, u)
      +part = List.get(&2, G.Part, parts, i)
      +rr = S.kind(c, s, own)
      +k = Equal.sym(Maybe<&2, S.Role>, Some{rr}, S.kind_at(ks, i), at)
      +sa = Q.shut_from(fr, sh)
      +sb = Q.shut_from(fl, sh)
      +y = X.update(item, part, c, parts, tk, i, J.bare(p))
      %J.whole_beside(s, own, parts, ks, js, outs, p, q, d, t) : Step(s, own, ks, js, G.settle(i, X.update(item, part, c, parts, tk, i, _)), swap => L.settle(swap, i, X.update(item, part, c, parts, tk, i, J.with_todo(p, u))), q)
      %J.whole_lone(s, own, parts, ks, js, outs, p, u, gp) : Step(s, own, ks, js, G.settle(i, X.update(item, part, c, parts, tk, i, Fr.whole(fr, J.bare(p)))), swap => L.settle(swap, i, X.update(item, part, c, parts, tk, i, _)), q)
      V.from_moved(fl, rr, X.update(item, part, c, parts, tk, i, Fr.whole(fl, J.bare(p))), y,
        U.update_same(item, Fr.outs_at(outs, i), part, c, fl, {==}, sb, tk, i, J.bare(p), bare_good(fl, p, gp), shut_role(part, fl, i, c, Fr.shut_of(fl, i, sb, o), k), fair),
        z => Step(s, own, ks, js, G.settle(i, X.update(item, part, c, parts, tk, i, Fr.whole(fr, J.bare(p)))), swap => L.settle(swap, i, z), q),
        g0 => V.from_moved(fr, rr, X.update(item, part, c, parts, tk, i, Fr.whole(fr, J.bare(p))), y,
          U.update_same(item, Fr.outs_at(outs, i), part, c, fr, beside_fits(s, own, parts, ks, js, outs, q, d, t, gq), sa, tk, i, J.bare(p), bare_good(fr, p, gp), shut_role(part, fr, i, c, Fr.shut_of(fr, i, sa, o), k), fair),
          z => Step(s, own, ks, js, G.settle(i, z), swap => L.settle(swap, i, V.whole_moved(fl, y)), q),
          g => updated(y, s, own, parts, ks, js, outs, p, q, i, d, t, u, m, rr, o, k, gq, dp, tp, dq, tq, g)))

# The items drawn in a tick are ones that can be drawn there.
def fair(items: +List<Maybe<&2, Nat>>, outs: +List<+List<Nat>>) -> Bool:
  match items outs:
    case Nil{} Nil{}:
      True{}
    case Nil{} Con{o, r}:
      False{}
    case Con{x, r} Nil{}:
      False{}
    case Con{x, r} Con{o, q}:
      U.drawn_ok(x, o) && fair(r, q)

def fair_at(items: +List<Maybe<&2, Nat>>, +outs: +List<+List<Nat>>, i: Nat, +h: F.Yes(fair(items, outs))) -> U.Drawn(X.item_at(items, i), Fr.outs_at(outs, i)):
  match items outs i:
    case Nil{} Nil{} _:
      {==}
    case Nil{} Con{o, r} _:
      Empty.absurd(U.Drawn(None{}, Fr.outs_at(o <> r, i)), M.clash(h))
    case Con{x, r} Nil{} _:
      Empty.absurd(U.Drawn(X.item_at(x <> r, i), Nil{}), M.clash(h))
    case Con{+x, +r} Con{+o, +q} 0n:
      M.left(U.drawn_ok(x, o), fair(r, q), h)
    case Con{+x, +r} Con{+o, +q} 1n++k:
      fair_at(r, q, k, M.right(U.drawn_ok(x, o), fair(r, q), h))

def turned(+items: +List<Maybe<&2, Nat>>, +s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +tk: B.Tick, p: G.Work, +q: G.Work, +i: Nat, +d: +List<Nat>, +t: +List<Nat>, +u: +List<Nat>, +m: Nat,
  h: Step(s, own, ks, js, X.visit(X.item_at(items, i), S.get(J.cells_of(p), i), List.get(&2, G.Part, parts, i), parts, tk, i, J.mix(s, own, p, q, d, t)), swap => L.visit(swap, X.item_at(items, i), S.get(J.cells_of(p), i), List.get(&2, G.Part, parts, i), parts, tk, i, J.with_todo(p, u)), q)) ->
    Step(s, own, ks, js, X.visit(X.item_at(items, i), S.get(J.cells_of(p), i), List.get(&2, G.Part, parts, i), parts, tk, i, J.mix(s, own, p, q, d, t)), swap => L.turn(swap, items, parts, tk, i <> u, p), q):
  match p:
    case G.Work{cells, dn, td, sold, wr, ls}:
      h

# The visit of the first block i of the list, if it is one of p.
def step(+items: +List<Maybe<&2, Nat>>, +s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +tk: B.Tick, +p: G.Work, +q: G.Work, +i: Nat, +d: +List<Nat>, +t: +List<Nat>, +n: Nat, +m: Nat,
  +sh: Closed(s, own, parts, ks, js, outs), +fa: F.Yes(fair(items, outs)), +o: F.Yes(S.on(s, own, i)), +gp: J.Part(s, own, ks, p), +gq: J.Part(Bool.not(s), own, js, q), +lp: J.Lists(s, own, p, n, d, i <> t), +lq: J.Lists(Bool.not(s), own, q, m, d, i <> t)) ->
    Step(s, own, ks, js, X.visit(X.item_at(items, i), S.get(S.glue(s, J.cells_of(p), own, J.cells_of(q)), i), List.get(&2, G.Part, parts, i), parts, tk, i, J.mix(s, own, p, q, d, t)),
      swap => L.turn(swap, items, parts, tk, L.shifts(n, L.todo_of(p)), p), q):
  %Equal.sym(Maybe<&2, G.Cell>, S.get(S.glue(s, J.cells_of(p), own, J.cells_of(q)), i), S.get(J.cells_of(p), i), S.get_on(s, J.cells_of(p), own, J.cells_of(q), i, o)) :
    Step(s, own, ks, js, X.visit(X.item_at(items, i), _, List.get(&2, G.Part, parts, i), parts, tk, i, J.mix(s, own, p, q, d, t)), swap => L.turn(swap, items, parts, tk, L.shifts(n, L.todo_of(p)), p), q)
  +u = J.sift(t, s, own)
  %Equal.trans(+List<Nat>, i <> u, J.sift(i <> t, s, own), L.shifts(n, L.todo_of(p)), Equal.sym(+List<Nat>, J.sift(i <> t, s, own), i <> u, on_done(s, own, i, t, u, o, {==})), todo_eq(s, own, p, n, d, i <> t, lp)) :
    Step(s, own, ks, js, X.visit(X.item_at(items, i), S.get(J.cells_of(p), i), List.get(&2, G.Part, parts, i), parts, tk, i, J.mix(s, own, p, q, d, t)), swap => L.turn(swap, items, parts, tk, _, p), q)
  turned(items, s, own, parts, ks, js, outs, tk, p, q, i, d, t, u, m,
    visit_cell(S.get(J.cells_of(p), i), X.item_at(items, i), s, own, parts, ks, js, outs, tk, p, q, i, d, t, u, m, sh, fair_at(items, outs, i, fa), o, gp, gq, role_there(s, own, ks, J.cells_of(p), i, J.roles_eq(s, own, ks, p, gp)),
      done_eq(s, own, p, n, d, i <> t, lp), {==}, done_eq(Bool.not(s), own, q, m, d, i <> t, lq),
      Equal.trans(+List<Nat>, J.sift(t, Bool.not(s), own), J.sift(i <> t, Bool.not(s), own), L.shifts(m, L.todo_of(q)), Equal.sym(+List<Nat>, J.sift(i <> t, Bool.not(s), own), J.sift(t, Bool.not(s), own), off_done(s, own, i, t, J.sift(t, Bool.not(s), own), o, {==})),
        todo_eq(Bool.not(s), own, q, m, d, i <> t, lq))))
