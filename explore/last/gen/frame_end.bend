# The new cell of block i is stored, and i is queued for the next tick unless it sleeps.
def requeue_placed(gone: Bool, +c: B.Cell, +i: Nat, v: B.Work, +now: Bool, +y: Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, +h: M.Yes(placed(now, y, j, v))) ->
    M.Yes(placed(now, y, j, B.requeue(gone, c, i, v))):
  match gone v:
    case True{} B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +a = List.get(&2, B.Cell, cells, j)
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, c), j), a, get_other(cells, i, c, j, ne)) : M.Yes(eye(y, _) && lined(now, j, _, done, M.swap(todo)))
      +rest = {Bool.not(now) && (B.asleep(a) || B.has_nat(done, j)) : Bool}
      M.joined(eye(y, a), lined(now, j, a, done, M.swap(todo)), M.left(eye(y, a), lined(now, j, a, done, todo), h),
        or_else(B.has_nat(todo, j), rest, M.Yes(B.has_nat(M.swap(todo), j) || rest), M.right(eye(y, a), lined(now, j, a, done, todo), h),
          b => or_left(B.has_nat(M.swap(todo), j), rest, has_swap(todo, j, b)),
          b => or_right(B.has_nat(M.swap(todo), j), rest, b)))
    case False{} B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +a = List.get(&2, B.Cell, cells, j)
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, c), j), a, get_other(cells, i, c, j, ne)) : M.Yes(eye(y, _) && lined(now, j, _, i <> done, todo))
      M.joined(eye(y, a), lined(now, j, a, i <> done, todo), M.left(eye(y, a), lined(now, j, a, done, todo), h),
        line_done(now, a, done, todo, i, j, M.right(eye(y, a), lined(now, j, a, done, todo), h)))

def line_done(now: Bool, +a: Maybe<&2, B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +i: Nat, +j: Nat, +h: M.Yes(lined(now, j, a, done, todo))) -> M.Yes(lined(now, j, a, i <> done, todo)):
  match now:
    case True{}:
      h
    case False{}:
      +new = {B.asleep(a) || (Nat.is_eq(i, j) || B.has_nat(done, j)) : Bool}
      or_else(B.has_nat(todo, j), B.asleep(a) || B.has_nat(done, j), M.Yes(B.has_nat(todo, j) || new), h,
        b => or_left(B.has_nat(todo, j), new, b),
        b => or_right(B.has_nat(todo, j), new, or_else(B.asleep(a), B.has_nat(done, j), M.Yes(new), b,
          s => or_left(B.asleep(a), Nat.is_eq(i, j) || B.has_nat(done, j), s),
          s => or_right(B.asleep(a), Nat.is_eq(i, j) || B.has_nat(done, j), or_right(Nat.is_eq(i, j), B.has_nat(done, j), s)))))

def requeue_broken(gone: Bool, +c: B.Cell, +i: Nat, v: B.Work, h: M.Yes(broken(v))) -> M.Yes(broken(B.requeue(gone, c, i, v))):
  match gone v:
    case True{} B.Work{cells, done, todo, sold, wrong, lost}:
      h
    case False{} B.Work{cells, done, todo, sold, wrong, lost}:
      h

def requeue_seen(+gone: Bool, +c: B.Cell, +i: Nat, +v: B.Work, now: Mode, +y: Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, +h: M.Yes(seen(now, y, j, v))) ->
    M.Yes(seen(now, y, j, B.requeue(gone, c, i, v))):
  match now:
    case Broken{}:
      requeue_broken(gone, c, i, v, h)
    case Place{+now}:
      requeue_placed(gone, c, i, v, now, y, j, ne, h)

def settle_seen(r: B.Moved, +i: Nat, +now: Mode, +y: Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, h: Moved_seen(r, now, y, j)) -> M.Yes(seen(now, y, j, B.settle(i, r))):
  match r:
    case B.Moved{+c, +v}:
      requeue_seen(B.cell_asleep(c), c, i, v, now, y, j, ne, h)

def unlisted_seen(w: B.Work, +i: Nat, now: Mode, +y: Eye, +j: Nat, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +h: M.Yes(seen(now, y, j, w))) ->
    M.Yes(seen(now, y, j, B.visit(None{}, part, parts, t, i, w))):
  match w now:
    case B.Work{cells, done, todo, sold, wrong, lost} Broken{}:
      {==}
    case B.Work{+cells, +done, +todo, sold, wrong, lost} Place{+now}:
      +a = List.get(&2, B.Cell, cells, j)
      M.joined(eye(y, a), lined(now, j, a, i <> done, todo), M.left(eye(y, a), lined(now, j, a, done, todo), h),
        line_done(now, a, done, todo, i, j, M.right(eye(y, a), lined(now, j, a, done, todo), h)))

# What is seen in block j is still there after the update of any other block i, and j still waits.
# Nor does any update undo a fault.
def visit_seen(cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool},
  +h: M.Yes(seen(now, y, j, w))) -> M.Yes(seen(now, y, j, B.visit(cell, part, parts, t, i, w))):
  match cell:
    case None{}:
      unlisted_seen(w, i, now, y, j, part, parts, t, h)
    case Some{+c}:
      settle_seen(B.update(part, c, parts, t, i, w), i, now, y, j, ne, update_seen(part, c, parts, t, i, w, now, y, j, h))
