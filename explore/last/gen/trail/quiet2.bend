
# ---- A visit, seen from the block itself ----

def pop_other(+l: V.Line, +y: V.Eye, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +ne: {Nat.is_eq(i, j) == False{} : Bool},
  +h: M.Yes(V.placed(l, y, j, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(V.placed(l, y, j, B.Work{cells, done, rest, sold, wrong, lost})):
  %V.tally_other(i, rest, j, ne) : M.Yes(V.eye(y, List.get(&2, B.Cell, cells, j)) && V.lined(l, B.asleep(List.get(&2, B.Cell, cells, j)), V.tally(done, j), _))
  h

def zero_sum(s: Bool, a: Nat, +b: Nat, +x: M.Yes(Nat.is_eq(b, 0n)), +y: M.Yes(Nat.is_eq(Nat.add(M.ones(s), a), 0n))) -> M.Yes(Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, b)), 0n)):
  match s a:
    case False{} 0n:
      x
    case False{} 1n+a:
      H.no_yes(M.Yes(Nat.is_eq(1n+Nat.add(a, b), 0n)), y)
    case True{} a:
      H.no_yes(M.Yes(Nat.is_eq(1n+Nat.add(a, b), 0n)), y)

# Block i waited for its update and is taken out of the list.
def pop_own(+y: V.Eye, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(V.placed(V.Awaits{}, y, i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(V.placed(V.Midway{}, y, i, B.Work{cells, done, rest, sold, wrong, lost})):
  +s = B.asleep(List.get(&2, B.Cell, cells, i))
  +e = V.eye(y, List.get(&2, B.Cell, cells, i))
  +b = V.tally(rest, i)
  +g = {(%A.is_eq_refl(i) : M.Yes(e && (Nat.is_eq(Nat.add(M.ones(_), b), 1n) && Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n)))
    h) : M.Yes(e && (Nat.is_eq(1n+b, 1n) && Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n)))}
  +k = {M.right(e, Nat.is_eq(1n+b, 1n) && Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n), g) : M.Yes(Nat.is_eq(1n+b, 1n) && Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n))}
  M.joined(e, V.lined(V.Midway{}, s, V.tally(done, i), b), M.left(e, Nat.is_eq(1n+b, 1n) && Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n), g),
    zero_sum(s, V.tally(done, i), b, M.left(Nat.is_eq(1n+b, 1n), Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n), k), M.right(Nat.is_eq(1n+b, 1n), Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n), k)))

# A block that was updated is not in the list any more.
def not_done(+y: V.Eye, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(V.placed(V.Updated{}, y, i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> Empty:
  +s = B.asleep(List.get(&2, B.Cell, cells, i))
  +e = V.eye(y, List.get(&2, B.Cell, cells, i))
  +b = V.tally(rest, i)
  +g = {(%A.is_eq_refl(i) : M.Yes(e && (Nat.is_eq(Nat.add(M.ones(s), Nat.add(M.ones(_), b)), 0n) && Nat.is_eq(V.tally(done, i), 1n)))
    h) : M.Yes(e && (Nat.is_eq(Nat.add(M.ones(s), 1n+b), 0n) && Nat.is_eq(V.tally(done, i), 1n)))}
  no_succ(M.ones(s), b, M.left(Nat.is_eq(Nat.add(M.ones(s), 1n+b), 0n), Nat.is_eq(V.tally(done, i), 1n), M.right(e, Nat.is_eq(Nat.add(M.ones(s), 1n+b), 0n) && Nat.is_eq(V.tally(done, i), 1n), g)))

def no_succ(a: Nat, +b: Nat, +h: M.Yes(Nat.is_eq(Nat.add(a, 1n+b), 0n))) -> Empty:
  match a:
    case 0n:
      M.clash(h)
    case 1n+a:
      M.clash(h)

# Nothing of i is left anywhere, so its new cell gives it its place.
def place_new(s: Bool, a: Nat, b: Nat, +h: M.Yes(Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, b)), 0n))) -> M.Both({a == 0n : Nat}, {b == 0n : Nat}):
  match s a b:
    case False{} 0n 0n:
      ({==}, {==})
    case False{} 0n 1n+b:
      H.no_yes(M.Both({0n == 0n : Nat}, {1n+b == 0n : Nat}), h)
    case False{} 1n+a b:
      H.no_yes(M.Both({1n+a == 0n : Nat}, {b == 0n : Nat}), h)
    case True{} a b:
      H.no_yes(M.Both({a == 0n : Nat}, {b == 0n : Nat}), h)

# After its own update block i shows what its new cell shows.
def own_awake(+c: B.Cell, +i: Nat, v: B.Work, +y0: V.Eye, +y: V.Eye, +h: M.Yes(V.placed(V.Midway{}, y0, i, v)), +hc: M.Yes(V.eye(y, Some{c})), +ac: {B.cell_asleep(c) == False{} : Bool}, +as: {B.asleep(Some{c}) == False{} : Bool}) ->
    M.Yes(V.placed(V.Updated{}, y, i, B.settle(i, B.Moved{c, v}))):
  match v:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      %Equal.sym(Bool, B.cell_asleep(c), False{}, ac) : M.Yes(V.placed(V.Updated{}, y, i, B.requeue(_, c, i, B.Work{cells, done, todo, sold, wrong, lost})))
      +s = B.asleep(List.get(&2, B.Cell, cells, i))
      +e = V.eye(y0, List.get(&2, B.Cell, cells, i))
      +l = V.lined(V.Midway{}, s, V.tally(done, i), V.tally(todo, i))
      +z = {place_new(s, V.tally(done, i), V.tally(todo, i), M.right(e, l, h)) : M.Both({V.tally(done, i) == 0n : Nat}, {V.tally(todo, i) == 0n : Nat})}
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, c), i), Some{c}, V.get_same(cells, i, c, i, A.is_eq_refl(i), y0, M.left(e, l, h))) :
        M.Yes(V.eye(y, _) && (Nat.is_eq(Nat.add(M.ones(B.asleep(_)), V.tally(todo, i)), 0n) && Nat.is_eq(Nat.add(M.ones(Nat.is_eq(i, i)), V.tally(done, i)), 1n)))
      %Equal.sym(Bool, B.asleep(Some{c}), False{}, as) :
        M.Yes(V.eye(y, Some{c}) && (Nat.is_eq(Nat.add(M.ones(_), V.tally(todo, i)), 0n) && Nat.is_eq(Nat.add(M.ones(Nat.is_eq(i, i)), V.tally(done, i)), 1n)))
      %Equal.sym(Bool, Nat.is_eq(i, i), True{}, A.is_eq_refl(i)) :
        M.Yes(V.eye(y, Some{c}) && (Nat.is_eq(V.tally(todo, i), 0n) && Nat.is_eq(Nat.add(M.ones(_), V.tally(done, i)), 1n)))
      %Equal.sym(Nat, V.tally(done, i), 0n, T.first({V.tally(done, i) == 0n : Nat}, {V.tally(todo, i) == 0n : Nat}, z)) :
        M.Yes(V.eye(y, Some{c}) && (Nat.is_eq(V.tally(todo, i), 0n) && Nat.is_eq(1n+_, 1n)))
      %Equal.sym(Nat, V.tally(todo, i), 0n, T.second({V.tally(done, i) == 0n : Nat}, {V.tally(todo, i) == 0n : Nat}, z)) :
        M.Yes(V.eye(y, Some{c}) && (Nat.is_eq(_, 0n) && True{}))
      M.joined(V.eye(y, Some{c}), True{}, hc, {==})
