# No unloader but those in skip has block x in its list, at any time.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def fine(+p: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +skip: +List<Nat>, +x: Nat) -> Bool:
  Bool.not(S.lifter(List.get(&2, B.Part, parts, p))) || (J.member(skip, p) || S.shuns(V.cell(cells, p), x))

def avoids(n: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +skip: +List<Nat>, +x: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++p:
      fine(p, parts, cells, skip, x) && avoids(p, parts, cells, skip, x)

def requeue_cell(gone: Bool, +c: B.Cell, +i: Nat, w: B.Work, +has: Yes(B.taken(V.cell(B.cells_of(w), i)))) -> {V.cell(B.cells_of(B.requeue(gone, c, i, w)), i) == Some{c} : Maybe<&2, B.Cell>}:
  match gone w:
    case True{} B.Work{+cells, done, todo, sold, wrong, lost}:
      V.get_same(cells, i, c, has)
    case False{} B.Work{+cells, done, todo, sold, wrong, lost}:
      V.get_same(cells, i, c, has)

def settle_cell(+i: Nat, r: B.Moved, +has: Yes(B.taken(V.cell(B.cells_of(V.moved_of(r)), i)))) -> {V.cell(B.cells_of(B.settle(i, r)), i) == Some{V.cell_of(r)} : Maybe<&2, B.Cell>}:
  match r:
    case B.Moved{+c, +w}:
      requeue_cell(B.cell_asleep(c), c, i, w, has)

def visit_cell(+i: Nat, +c: B.Cell, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +ec: {V.cell(B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +k: Yes(O.seated(Some{c}))) ->
    {V.cell(B.cells_of(B.visit(Some{c}, part, parts, t, i, w)), i) == Some{V.cell_of(B.update(part, c, parts, t, i, w))} : Maybe<&2, B.Cell>}:
  +r = {B.update(part, c, parts, t, i, w) : B.Moved}
  settle_cell(i, r, O.taken_of(V.cell(B.cells_of(w), i), V.cell(B.cells_of(V.moved_of(r)), i), (%Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(w), i), Some{c}, ec) : Yes(O.seated(_))
    k), S.reld_drop(i, w, V.moved_of(r), S.update_drop(part, c, i, parts, t, i, w))))

# The visited unloader keeps its list's members.
def own_part(p: Maybe<&2, B.Part>, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +a: Nat, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work,
  +l: Yes(S.lifter(p)), +h: Yes(V.strange(ps, x))) -> Yes(S.shuns(Some{V.cell_of(B.update(p, B.Lift{timer, last, ps}, parts, t, a, w))}, x)):
  match p:
    case None{}:
      Empty.absurd(Yes(S.shuns(Some{V.cell_of(B.update(None{}, B.Lift{timer, last, ps}, parts, t, a, w))}, x)), M.clash(l))
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}}:
      Empty.absurd(Yes(S.shuns(Some{V.cell_of(B.update(Some{B.Track{b0, b1, b2, b3, b4}}, B.Lift{timer, last, ps}, parts, t, a, w))}, x)), M.clash(l))
    case Some{B.Oven{+b0, +b1, +b2, +b3}}:
      Empty.absurd(Yes(S.shuns(Some{V.cell_of(B.update(Some{B.Oven{b0, b1, b2, b3}}, B.Lift{timer, last, ps}, parts, t, a, w))}, x)), M.clash(l))
    case Some{B.Hub{+b0}}:
      Empty.absurd(Yes(S.shuns(Some{V.cell_of(B.update(Some{B.Hub{b0}}, B.Lift{timer, last, ps}, parts, t, a, w))}, x)), M.clash(l))
    case Some{B.Cross{+b0}}:
      Empty.absurd(Yes(S.shuns(Some{V.cell_of(B.update(Some{B.Cross{b0}}, B.Lift{timer, last, ps}, parts, t, a, w))}, x)), M.clash(l))
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}}:
      Empty.absurd(Yes(S.shuns(Some{V.cell_of(B.update(Some{B.Span{b0, b1, b2, b3, b4}}, B.Lift{timer, last, ps}, parts, t, a, w))}, x)), M.clash(l))
    case Some{B.Gate{+b0, +b1, +b2}}:
      Empty.absurd(Yes(S.shuns(Some{V.cell_of(B.update(Some{B.Gate{b0, b1, b2}}, B.Lift{timer, last, ps}, parts, t, a, w))}, x)), M.clash(l))
    case Some{B.Lifter{+b0, +b1, +b2}}:
      L.lifting_shuns(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((timer + b1 : U32), b2), b0, timer, (timer + b1 : U32), b2, last, ps, parts, t, a, w, x, h)
    case Some{B.Stack{+b0, +b1, +b2}}:
      Empty.absurd(Yes(S.shuns(Some{V.cell_of(B.update(Some{B.Stack{b0, b1, b2}}, B.Lift{timer, last, ps}, parts, t, a, w))}, x)), M.clash(l))
    case Some{B.Sink{}}:
      Empty.absurd(Yes(S.shuns(Some{V.cell_of(B.update(Some{B.Sink{}}, B.Lift{timer, last, ps}, parts, t, a, w))}, x)), M.clash(l))
    case Some{B.Fixed{}}:
      Empty.absurd(Yes(S.shuns(Some{V.cell_of(B.update(Some{B.Fixed{}}, B.Lift{timer, last, ps}, parts, t, a, w))}, x)), M.clash(l))

def own_list(cl: Maybe<&2, B.Cell>, +p: Maybe<&2, B.Part>, +a: Nat, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +ec: {V.cell(B.cells_of(w), a) == cl : Maybe<&2, B.Cell>},
  +l: Yes(S.lifter(p)), +h: Yes(S.shuns(cl, x))) -> Yes(S.shuns(V.cell(B.cells_of(B.visit(cl, p, parts, t, a, w)), a), x)):
  match cl:
    case None{}:
      Empty.absurd(Yes(S.shuns(V.cell(B.cells_of(B.visit(None{}, p, parts, t, a, w)), a), x)), M.clash(h))
    case Some{B.Belt{+a0, +a1, +a2}}:
      Empty.absurd(Yes(S.shuns(V.cell(B.cells_of(B.visit(Some{B.Belt{a0, a1, a2}}, p, parts, t, a, w)), a), x)), M.clash(h))
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Yes(S.shuns(V.cell(B.cells_of(B.visit(Some{B.Smelt{a0, a1, a2, a3, a4}}, p, parts, t, a, w)), a), x)), M.clash(h))
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      Empty.absurd(Yes(S.shuns(V.cell(B.cells_of(B.visit(Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}, p, parts, t, a, w)), a), x)), M.clash(h))
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Yes(S.shuns(V.cell(B.cells_of(B.visit(Some{B.Lanes{a0, a1, a2, a3, a4}}, p, parts, t, a, w)), a), x)), M.clash(h))
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      Empty.absurd(Yes(S.shuns(V.cell(B.cells_of(B.visit(Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}, p, parts, t, a, w)), a), x)), M.clash(h))
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      Empty.absurd(Yes(S.shuns(V.cell(B.cells_of(B.visit(Some{B.Flips{a0, a1, a2, a3}}, p, parts, t, a, w)), a), x)), M.clash(h))
    case Some{B.Lift{+a0, +a1, +a2}}:
      %Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(B.visit(Some{B.Lift{a0, a1, a2}}, p, parts, t, a, w)), a), Some{V.cell_of(B.update(p, B.Lift{a0, a1, a2}, parts, t, a, w))}, visit_cell(a, B.Lift{a0, a1, a2}, p, parts, t, w, ec, {==})) : Yes(S.shuns(_, x))
      own_part(p, a0, a1, a2, a, x, parts, t, w, l, h)
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Yes(S.shuns(V.cell(B.cells_of(B.visit(Some{B.Tray{a0, a1, a2, a3, a4, a5}}, p, parts, t, a, w)), a), x)), M.clash(h))
    case Some{B.Still{}}:
      Empty.absurd(Yes(S.shuns(V.cell(B.cells_of(B.visit(Some{B.Still{}}, p, parts, t, a, w)), a), x)), M.clash(h))

def shuns_lifts(c: Maybe<&2, B.Cell>, +x: Nat, +h: Yes(S.shuns(c, x))) -> Yes(V.lifts(c)):
  match c:
    case None{}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Some{B.Belt{+a0, +a1, +a2}}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Some{B.Lift{+a0, +a1, +a2}}:
      {==}
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Some{B.Still{}}:
      Empty.absurd(Yes(False{}), M.clash(h))

def alone_shuns(+p: Nat, +x: Nat, +w: B.Work, +v: B.Work, +h: Yes(S.shuns(V.cell(B.cells_of(w), p), x)), al: J.Alone(p, w, v)) -> Yes(S.shuns(V.cell(B.cells_of(v), p), x)):
  (e, f) = al
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(v), p), V.cell(B.cells_of(w), p), e) : Yes(S.shuns(_, x))
  h

def list_kept(q: Bool, +p: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +x: Nat, +e: {Nat.is_eq(a, p) == q : Bool}, +l: Yes(S.lifter(List.get(&2, B.Part, parts, p))), +h: Yes(S.shuns(V.cell(cells, p), x))) -> Yes(S.shuns(V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), p), x)):
  match q:
    case True{}:
      +n = {M.nat_sound(a, p, e) : {a == p : Nat}}
      %n : Yes(S.shuns(V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), _), x))
      own_list(V.cell(cells, a), List.get(&2, B.Part, parts, a), a, x, parts, t, B.Work{cells, done, rest, sold, wrong, lost}, {==}, (%Equal.sym(Nat, a, p, n) : Yes(S.lifter(List.get(&2, B.Part, parts, _)))
        l), (%Equal.sym(Nat, a, p, n) : Yes(S.shuns(V.cell(cells, _), x))
        h))
    case False{}:
      alone_shuns(p, x, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), h, J.alone_step(cells, done, rest, sold, wrong, lost, a, parts, t, p, e, shuns_lifts(V.cell(cells, p), x, h)))

def fine_go(l: Bool, s: Bool, +p: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +x: Nat, +el: {S.lifter(List.get(&2, B.Part, parts, p)) == l : Bool}, h: Yes(Bool.not(l) || (s || S.shuns(V.cell(cells, p), x)))) ->
    Yes(Bool.not(l) || (s || S.shuns(V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), p), x))):
  match l s:
    case False{} s:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      list_kept(Nat.is_eq(a, p), p, cells, done, rest, sold, wrong, lost, a, parts, t, x, {==}, el, h)

def avoids_step(n: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +skip: +List<Nat>, +x: Nat, +h: Yes(avoids(n, parts, cells, skip, x))) -> Yes(avoids(n, parts, B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), skip, x)):
  match n:
    case 0n:
      {==}
    case 1n++p:
      M.joined(fine(p, parts, B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), skip, x), avoids(p, parts, B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), skip, x),
        fine_go(S.lifter(List.get(&2, B.Part, parts, p)), J.member(skip, p), p, cells, done, rest, sold, wrong, lost, a, parts, t, x, {==}, M.left(fine(p, parts, cells, skip, x), avoids(p, parts, cells, skip, x), h)),
        avoids_step(p, cells, done, rest, sold, wrong, lost, a, parts, t, skip, x, M.right(fine(p, parts, cells, skip, x), avoids(p, parts, cells, skip, x), h)))

def get_far(ps: +List<B.Part>, a: Nat, h: No(Nat.is_lt(a, List.length(&2, B.Part, ps)))) -> {List.get(&2, B.Part, ps, a) == None{} : Maybe<&2, B.Part>}:
  match ps a:
    case Nil{} a:
      {==}
    case Con{p, r} 0n:
      Empty.absurd({Some{p} == None{} : Maybe<&2, B.Part>}, A.true_false(h))
    case Con{p, r} 1n+b:
      get_far(r, b, h)

def zero_not(a: Nat, l: Yes(Nat.is_lt(a, 0n))) -> Yes(False{}):
  match a:
    case 0n:
      l
    case 1n+b:
      l

def below(a: Nat, p: Nat, l: Yes(Nat.is_lt(a, 1n+p)), e: No(Nat.is_eq(a, p))) -> Yes(Nat.is_lt(a, p)):
  match a p:
    case 0n 0n:
      Empty.absurd(Yes(False{}), A.true_false(e))
    case 0n 1n+q:
      {==}
    case 1n+b 0n:
      zero_not(b, l)
    case 1n+b 1n+q:
      below(b, q, l, e)

def under_go(b: Bool, +p: Nat, +a: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +skip: +List<Nat>, +x: Nat, +e: {Nat.is_eq(a, p) == b : Bool}, +h: Yes(avoids(1n+p, parts, cells, skip, x)), +l: Yes(Nat.is_lt(a, 1n+p)),
  next: Yes(Nat.is_lt(a, p)) -> Yes(fine(a, parts, cells, skip, x))) -> Yes(fine(a, parts, cells, skip, x)):
  match b:
    case True{}:
      %Equal.sym(Nat, a, p, M.nat_sound(a, p, e)) : Yes(fine(_, parts, cells, skip, x))
      M.left(fine(p, parts, cells, skip, x), avoids(p, parts, cells, skip, x), h)
    case False{}:
      next(below(a, p, l, e))

def under(n: Nat, +a: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +skip: +List<Nat>, +x: Nat, +h: Yes(avoids(n, parts, cells, skip, x)), +l: Yes(Nat.is_lt(a, n))) -> Yes(fine(a, parts, cells, skip, x)):
  match n:
    case 0n:
      Empty.absurd(Yes(fine(a, parts, cells, skip, x)), M.clash(zero_not(a, l)))
    case 1n++p:
      under_go(Nat.is_eq(a, p), p, a, parts, cells, skip, x, {==}, h, l, u => under(p, a, parts, cells, skip, x, M.right(fine(p, parts, cells, skip, x), avoids(p, parts, cells, skip, x), h), u))

def lookup_go(b: Bool, +a: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +skip: +List<Nat>, +x: Nat, +h: Yes(avoids(List.length(&2, B.Part, parts), parts, cells, skip, x)), +e: {Nat.is_lt(a, List.length(&2, B.Part, parts)) == b : Bool}) ->
    Yes(fine(a, parts, cells, skip, x)):
  match b:
    case True{}:
      under(List.length(&2, B.Part, parts), a, parts, cells, skip, x, h, e)
    case False{}:
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, a), None{}, get_far(parts, a, e)) : Yes(Bool.not(S.lifter(_)) || (J.member(skip, a) || S.shuns(V.cell(cells, a), x)))
      {==}

def lookup(+a: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +skip: +List<Nat>, +x: Nat, +h: Yes(avoids(List.length(&2, B.Part, parts), parts, cells, skip, x))) -> Yes(fine(a, parts, cells, skip, x)):
  lookup_go(Nat.is_lt(a, List.length(&2, B.Part, parts)), a, parts, cells, skip, x, h, {==})

def drop_mid(l: Bool, s: Bool, c: Bool, e: No(s), h: Yes(l || (s || c))) -> Yes(l || c):
  match l s:
    case True{} s:
      {==}
    case False{} True{}:
      Empty.absurd(Yes(c), A.true_false(e))
    case False{} False{}:
      h

# What S.visit_rel asks of a visited block that isn't in skip.
def ready(+a: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +skip: +List<Nat>, +x: Nat, +h: Yes(avoids(List.length(&2, B.Part, parts), parts, cells, skip, x)), +e: No(J.member(skip, a))) ->
    Yes(Bool.not(S.lifter(List.get(&2, B.Part, parts, a))) || S.shuns(V.cell(cells, a), x)):
  drop_mid(Bool.not(S.lifter(List.get(&2, B.Part, parts, a))), J.member(skip, a), S.shuns(V.cell(cells, a), x), e, lookup(a, parts, cells, skip, x, h))
