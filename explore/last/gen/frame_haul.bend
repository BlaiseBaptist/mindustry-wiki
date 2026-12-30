def pass_on_seen(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.pass_on(go, front, last, count, warm, turn, parts, w), now, y, j):
  match go:
    case False{}:
      h
    case True{}:
      pass_to_seen(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w, now, y, j, h, {==})

def hauling_seen(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), now, y, j):
  match go:
    case False{}:
      h
    case True{}:
      match dock:
        case B.Unloads{}:
          pour_out_seen(count, last, parts, t, i, near, now, y, j, count, turn, w, h)
        case B.Loads{}:
          pass_on_seen(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, now, y, j, h)
        case B.Hauls{}:
          pass_on_seen(True{}, front, last, count, warm, turn, parts, w, now, y, j, h)

# ---- One update ----

