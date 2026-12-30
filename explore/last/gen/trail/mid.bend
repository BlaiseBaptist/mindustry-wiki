def lose_placed(w: B.Work, +now: Line, +y: Eye, +j: Nat, h: M.Yes(placed(now, y, j, w))) -> M.Yes(placed(now, y, j, B.lose(w))):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      h

def ship_placed(it: M.Item, w: B.Work, +now: Line, +y: Eye, +j: Nat, h: M.Yes(placed(now, y, j, w))) -> M.Yes(placed(now, y, j, B.ship(it, w))):
  match it w:
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      h
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      h
    case M.Silicon{} B.Work{cells, done, todo, sold, wrong, lost}:
      h

def put_broken(w: B.Work, +i: Nat, +d: B.Cell, +woke: Bool, h: M.Yes(broken(w))) -> M.Yes(broken(B.put(i, d, woke, w))):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      h

def lose_broken(w: B.Work) -> M.Yes(broken(B.lose(w))):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def ship_broken(it: M.Item, w: B.Work, h: M.Yes(broken(w))) -> M.Yes(broken(B.ship(it, w))):
  match it w:
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      or_right(lost, True{}, {==})
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      or_right(lost, True{}, {==})
    case M.Silicon{} B.Work{cells, done, todo, sold, wrong, lost}:
      h

def stored_broken(got: Maybe<&2, B.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: B.Work, +h: M.Yes(broken(w))) -> M.Yes(broken(B.stored(got, woke, me, w))):
  match got me:
    case None{} me:
      lose_broken(w)
    case Some{+d} None{}:
      lose_broken(w)
    case Some{+d} Some{+i}:
      put_broken(w, i, d, woke, h)

def lose_seen(+w: B.Work, now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> M.Yes(seen(now, y, j, B.lose(w))):
  match now:
    case Fault{}:
      lose_broken(w)
    case Sits{+now}:
      lose_placed(w, now, y, j, h)

def ship_seen(+it: M.Item, +w: B.Work, now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> M.Yes(seen(now, y, j, B.ship(it, w))):
  match now:
    case Fault{}:
      ship_broken(it, w, h)
    case Sits{+now}:
      ship_placed(it, w, now, y, j, h)

def dull_seen(+w: B.Work, now: Mode, +y: Eye, +i: Nat, +c: B.Cell, +d: B.Cell, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  +ec: {Some{c} == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, no: M.Yes(eye(y, Some{c})) -> M.Yes(eye(y, Some{d})), +ac: {False{} == B.asleep(Some{c}) : Bool}, +ad: {B.asleep(Some{d}) == False{} : Bool}) ->
    M.Yes(seen(now, y, j, B.put(i, d, False{}, w))):
  match now:
    case Fault{}:
      put_broken(w, i, d, False{}, h)
    case Sits{+now}:
      dull_placed(w, now, y, i, c, d, j, h, ec, no, ac, ad)

