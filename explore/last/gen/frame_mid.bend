def at_other(+cell: Maybe<&2, B.Cell>, +cells: +List<B.Cell>, +i: Nat, +j: Nat, +ec: {cell == List.get(&2, B.Cell, cells, i) : Maybe<&2, B.Cell>}, +e: M.Yes(Nat.is_eq(i, j))) ->
    {cell == List.get(&2, B.Cell, cells, j) : Maybe<&2, B.Cell>}:
  %M.nat_sound(i, j, e) : {cell == List.get(&2, B.Cell, cells, _) : Maybe<&2, B.Cell>}
  ec

def got_placed(got: Maybe<&2, B.Cell>, +w: B.Work, +i: Nat, +cell: Maybe<&2, B.Cell>, +now: Bool, +y: Eye, +j: Nat, +h: M.Yes(placed(now, y, j, w)),
  +ec: {cell == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, g: M.Yes(Nat.is_eq(i, j)) -> Looks(got, y)) ->
    M.Yes(placed(now, y, j, B.stored(got, B.asleep(cell), Some{i}, w))):
  match got:
    case None{}:
      lose_placed(w, now, y, j, h)
    case Some{+d}:
      +awake = {Bool.not(B.asleep(List.get(&2, B.Cell, B.cells_of(w), j))) || B.asleep(cell) : Bool}
      put_placed(w, now, y, i, d, B.asleep(cell), j, h, H.imp_fn(Nat.is_eq(i, j), eye(y, Some{d}) && awake, +e =>
        M.joined(eye(y, Some{d}), awake, g(e),
          (%at_other(cell, B.cells_of(w), i, j, ec, e) : M.Yes(Bool.not(B.asleep(_)) || B.asleep(cell))
          not_or(B.asleep(cell))))))

def final_placed(me: Maybe<&2, Nat>, +w: B.Work, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool,
  +now: Bool, +y: Eye, +j: Nat, +h: M.Yes(placed(now, y, j, w)), +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
    M.Yes(placed(now, y, j, B.stored(B.take(part, cell, dir, f, it, tock), B.asleep(cell), me, w))):
  match me:
    case None{}:
      nowhere_placed(B.take(part, cell, dir, f, it, tock), B.asleep(cell), w, now, y, j, h)
    case Some{+i}:
      got_placed(B.take(part, cell, dir, f, it, tock), w, i, cell, now, y, j, h, ec, +e =>
        take_eye(cell, part, dir, f, it, tock, y,
          (%Equal.sym(Maybe<&2, B.Cell>, cell, List.get(&2, B.Cell, B.cells_of(w), j),
            (%M.nat_sound(i, j, e) : {cell == List.get(&2, B.Cell, B.cells_of(w), _) : Maybe<&2, B.Cell>}
            ec)) : M.Yes(eye(y, _))
          placed_eye(w, now, y, j, h))))

def nowhere_placed(got: Maybe<&2, B.Cell>, +woke: Bool, +w: B.Work, +now: Bool, +y: Eye, +j: Nat, +h: M.Yes(placed(now, y, j, w))) ->
    M.Yes(placed(now, y, j, B.stored(got, woke, None{}, w))):
  match got:
    case None{}:
      lose_placed(w, now, y, j, h)
    case Some{+d}:
      lose_placed(w, now, y, j, h)

def final_seen(+me: Maybe<&2, Nat>, +w: B.Work, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool,
  now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
    M.Yes(seen(now, y, j, B.stored(B.take(part, cell, dir, f, it, tock), B.asleep(cell), me, w))):
  match now:
    case Broken{}:
      stored_broken(B.take(part, cell, dir, f, it, tock), B.asleep(cell), me, w, h)
    case Place{+now}:
      final_placed(me, w, part, cell, dir, f, it, tock, now, y, j, h, ec)

def flip_seen(me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  +ec: {Some{H.flips_cell(f)} == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) -> M.Yes(seen(now, y, j, B.flip(me, p, f, w))):
  match me p:
    case me B.Stay{}:
      h
    case me B.Go{turn, None{}}:
      h
    case None{} B.Go{turn, Some{+d}}:
      lose_seen(w, now, y, j, h)
    case Some{+i} B.Go{turn, Some{+d}}:
      dull_seen(w, now, y, i, H.flips_cell(f), B.toggle(f, d), j, h, ec, flips_dull(f, y))

def flips_dull(f: B.Sides, +y: Eye) -> {eye(y, Some{H.flips_cell(f)}) == False{} : Bool}:
  match f:
    case B.Sides{e, n, w, s}:
      {==}

# ---- Handing over ----
