import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorDoom.bend as X
import ./FloorQueue.bend as Q
import ./FloorRoom.bend as R
import ./GenBlocks.bend as G
import ./Machine.bend as M

# HOW OFTEN A BLOCK COMES UP IN A TICK. A visit elsewhere changes neither the turns a
# block had nor those it has still to come, unless it is a belt that is woken.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def line_done(w: G.Work, w0: G.Work, +p: Nat, +parts: +List<G.Part>, +y: Yes(Q.line(w, X.start(w0, parts, False{})))) -> {Q.spots(p, X.done_of(w)) == Q.spots(p, X.done_of(w0)) : Nat}:
  match w w0:
    case G.Work{cells, +done, +todo, sold, +wrong, +lost} G.Work{cells0, +done0, +todo0, sold0, wrong0, lost0}:
      +a = {Q.same(done0, done) : Bool}
      +g = {Q.grown(todo0, todo, parts) : Bool}
      %Q.same_eq(done0, done, R.and_l(a, g, R.and_l(Bool.and(a, g), Q.stays(False{}, Bool.or(lost, wrong)), y))) : {Q.spots(p, _) == Q.spots(p, done0) : Nat}
      {==}

def line_todo(w: G.Work, w0: G.Work, +p: Nat, +parts: +List<G.Part>, +nb: Yes(Bool.not(Q.is_rail(List.get(&2, G.Part, parts, p)))), +y: Yes(Q.line(w, X.start(w0, parts, False{})))) -> {Q.spots(p, X.todo_of(w)) == Q.spots(p, X.todo_of(w0)) : Nat}:
  match w w0:
    case G.Work{cells, +done, +todo, sold, +wrong, +lost} G.Work{cells0, +done0, +todo0, sold0, wrong0, lost0}:
      +a = {Q.same(done0, done) : Bool}
      +g = {Q.grown(todo0, todo, parts) : Bool}
      Q.grown_same(todo0, todo, p, parts, nb, R.and_r(a, g, R.and_l(Bool.and(a, g), Q.stays(False{}, Bool.or(lost, wrong)), y)))

def requeue_done(gone: Bool, +c: G.Cell, +i: Nat, v: G.Work, +p: Nat, +ne: No(Nat.is_eq(i, p))) -> {Q.spots(p, X.done_of(G.requeue(gone, c, i, v))) == Q.spots(p, X.done_of(v)) : Nat}:
  match gone v:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case False{} G.Work{cells, +done, todo, sold, wrong, lost}:
      %Equal.sym(Bool, Nat.is_eq(i, p), False{}, ne) : {Nat.add(M.ones(_), Q.spots(p, done)) == Q.spots(p, done) : Nat}
      {==}

def requeue_todo(gone: Bool, +c: G.Cell, +i: Nat, v: G.Work, +p: Nat) -> {Q.spots(p, X.todo_of(G.requeue(gone, c, i, v))) == Q.spots(p, X.todo_of(v)) : Nat}:
  match gone v:
    case True{} G.Work{cells, done, +todo, sold, wrong, lost}:
      Q.spots_swap(p, todo)
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def settle_done(+i: Nat, r: G.Moved, +w0: G.Work, +p: Nat, +parts: +List<G.Part>, +ne: No(Nat.is_eq(i, p)), +y: Yes(Q.ok(r, i, X.start(w0, parts, False{})))) -> {Q.spots(p, X.done_of(G.settle(i, r))) == Q.spots(p, X.done_of(w0)) : Nat}:
  match r:
    case G.Moved{+c, +v}:
      Equal.trans(Nat, Q.spots(p, X.done_of(G.requeue(G.cell_asleep(c), c, i, v))), Q.spots(p, X.done_of(v)), Q.spots(p, X.done_of(w0)),
        requeue_done(G.cell_asleep(c), c, i, v, p, ne), line_done(v, w0, p, parts, R.and_l(Q.line(v, X.start(w0, parts, False{})), Q.fits(Some{i}, c, X.start(w0, parts, False{})), y)))

def settle_todo(+i: Nat, r: G.Moved, +w0: G.Work, +p: Nat, +parts: +List<G.Part>, +nb: Yes(Bool.not(Q.is_rail(List.get(&2, G.Part, parts, p)))), +y: Yes(Q.ok(r, i, X.start(w0, parts, False{})))) -> {Q.spots(p, X.todo_of(G.settle(i, r))) == Q.spots(p, X.todo_of(w0)) : Nat}:
  match r:
    case G.Moved{+c, +v}:
      Equal.trans(Nat, Q.spots(p, X.todo_of(G.requeue(G.cell_asleep(c), c, i, v))), Q.spots(p, X.todo_of(v)), Q.spots(p, X.todo_of(w0)),
        requeue_todo(G.cell_asleep(c), c, i, v, p), line_todo(v, w0, p, parts, nb, R.and_l(Q.line(v, X.start(w0, parts, False{})), Q.fits(Some{i}, c, X.start(w0, parts, False{})), y)))

def visit_done(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +p: Nat, +ne: No(Nat.is_eq(i, p))) -> {Q.spots(p, X.done_of(G.visit(cell, part, parts, t, i, w))) == Q.spots(p, X.done_of(w)) : Nat}:
  match cell w:
    case None{} G.Work{cells, +done, todo, sold, wrong, lost}:
      %Equal.sym(Bool, Nat.is_eq(i, p), False{}, ne) : {Nat.add(M.ones(_), Q.spots(p, done)) == Q.spots(p, done) : Nat}
      {==}
    case Some{+c} +w:
      settle_done(i, G.update(part, c, parts, t, i, w), w, p, parts, ne, X.any_update(part, c, parts, t, i, w, False{}, {==}))

def visit_todo(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +p: Nat, +nb: Yes(Bool.not(Q.is_rail(List.get(&2, G.Part, parts, p))))) -> {Q.spots(p, X.todo_of(G.visit(cell, part, parts, t, i, w))) == Q.spots(p, X.todo_of(w)) : Nat}:
  match cell w:
    case None{} G.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case Some{+c} +w:
      settle_todo(i, G.update(part, c, parts, t, i, w), w, p, parts, nb, X.any_update(part, c, parts, t, i, w, False{}, {==}))
