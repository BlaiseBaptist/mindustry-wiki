
def wide_seven(b: Bool, +k: Nat, +h: M.Yes(H.imp(b, Nat.is_le(7n, k)))) -> M.Yes(Nat.is_le(7n, or_seven(b, k))):
  match b:
    case True{}:
      h
    case False{}:
      {==}

def wide_hub(last: Bool, b: Bool) -> M.Yes(Nat.is_le(7n, or_seven(b, last_or(last, A.pred(S.eight(b)))))):
  match last b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def last_or(last: Bool, n: Nat) -> Nat:
  match last:
    case True{}:
      60n
    case False{}:
      n

def wide_ready(p: Maybe<&2, B.Part>, last: S.Pace, +parts: +List<B.Part>) -> M.Yes(wide(kind_part(p), width(parts, p, count(parts, last, p)))):
  match p last:
    case Some{B.Span{phase, powered, Some{w}, open, near}} S.Pace{True{}, +far}:
      {==}
    case Some{B.Span{phase, powered, Some{w}, open, near}} S.Pace{False{}, +far}:
      {==}
    case Some{B.Span{phase, powered, None{}, open, near}} S.Pace{+end, +far}:
      {==}
    case Some{B.Hub{Nil{}}} S.Pace{+end, +far}:
      {==}
    case Some{B.Hub{Con{B.Way{+to, dir}, more}}} S.Pace{True{}, +far}:
      wide_hub(True{}, B.slow(List.get(&2, B.Part, parts, to)))
    case Some{B.Hub{Con{B.Way{+to, dir}, more}}} S.Pace{False{}, +far}:
      wide_hub(False{}, B.slow(List.get(&2, B.Part, parts, to)))
    case None{} S.Pace{+end, +far}:
      {==}
    case Some{B.Track{a, b, c, d, e}} S.Pace{+end, +far}:
      {==}
    case Some{B.Oven{a, b, c, d}} S.Pace{+end, +far}:
      {==}
    case Some{B.Cross{a}} S.Pace{+end, +far}:
      {==}
    case Some{B.Gate{a, b, c}} S.Pace{+end, +far}:
      {==}
    case Some{B.Lifter{a, b, c}} S.Pace{+end, +far}:
      {==}
    case Some{B.Stack{a, b, c}} S.Pace{+end, +far}:
      {==}
    case Some{B.Sink{}} S.Pace{+end, +far}:
      {==}
    case Some{B.Fixed{}} S.Pace{+end, +far}:
      {==}

def put_lit(got: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +w: B.Work, +h: M.Yes(V.placed(V.Somewhere{}, ready(parts, last, p, j), j, w)),
  +t: Taken(got, kind_part(p), width(parts, p, count(parts, last, p)), speed_part(p), skip_part(p, j))) -> M.Yes(lit(parts, last, p, j, B.stored(got, B.asleep(List.get(&2, B.Cell, B.cells_of(w), j)), Some{j}, w))):
  match got:
    case None{}:
      Empty.absurd(M.Yes(lit(parts, last, p, j, B.lose(w))), t)
    case Some{+d}:
      (+e, +s) = t
      +y = full(parts, p, j, count(parts, last, p))
      +u = B.put(j, d, B.asleep(List.get(&2, B.Cell, B.cells_of(w), j)), w)
      W.or_right(W.broken(u), V.placed(V.Somewhere{}, y, j, u), new_placed(w, V.Somewhere{}, ready(parts, last, p, j), y, j, d, h, e, s))

def got_some(got: Maybe<&2, B.Cell>, h: Fills(got)) -> M.Yes(B.taken(got)):
  match got:
    case None{}:
      Empty.absurd(M.Yes(False{}), h)
    case Some{d}:
      {==}

def same_node(+j: Nat, +w: B.Work, +cell: Maybe<&2, B.Cell>, +ec: {cell == List.get(&2, B.Cell, B.cells_of(w), j) : Maybe<&2, B.Cell>}) -> {List.get(&2, B.Cell, B.cells_of(w), j) == cell : Maybe<&2, B.Cell>}:
  Equal.sym(Maybe<&2, B.Cell>, cell, List.get(&2, B.Cell, B.cells_of(w), j), ec)

# What happens at the block that keeps the item.
def Rested(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +w: B.Work) -> Data:
  M.Both(M.Yes(B.taken(B.take(p, cell, dir, f, it, False{}))), M.Yes(lit(parts, last, p, j, B.stored(B.take(p, cell, dir, f, it, tock), B.asleep(cell), Some{j}, w))))

def rest_end(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +w: B.Work,
  +o: M.Yes(holder(p)), +rs: M.Yes(S.rests(p, dir, f)), +r: M.Yes(H.raw(it)), +np: M.Yes(V.clear(parts, ready(parts, last, p, j))), +cf: M.Yes(V.fair(ready(parts, last, p, j), f)),
  +ec: {List.get(&2, B.Cell, B.cells_of(w), j) == cell : Maybe<&2, B.Cell>}, +hp: M.Yes(V.placed(V.Somewhere{}, ready(parts, last, p, j), j, w)), +va: M.Yes(vacant(cell))) -> Rested(parts, last, p, j, cell, dir, f, it, tock, w):
  +y = ready(parts, last, p, j)
  +wd = width(parts, p, count(parts, last, p))
  +e = {(%ec : M.Yes(V.eye(y, _))
    V.placed_eye(w, V.Somewhere{}, y, j, hp)) : M.Yes(V.eye(y, cell))}
  (got_some(B.take(p, cell, dir, f, it, False{}), vacant_fills(cell, p, dir, f, it, False{}, wd, speed_part(p), skip_part(p, j), o, rs, r, va, e)),
    (%ec : M.Yes(lit(parts, last, p, j, B.stored(B.take(p, cell, dir, f, it, tock), B.asleep(_), Some{j}, w)))
    put_lit(B.take(p, cell, dir, f, it, tock), parts, last, p, j, w, hp,
      took(B.take(p, cell, dir, f, it, tock), kind_part(p), wd, speed_part(p), skip_part(p, j), wide_ready(p, last, parts), vacant_fills(cell, p, dir, f, it, tock, wd, speed_part(p), skip_part(p, j), o, rs, r, va, e),
        V.take_eye(cell, p, dir, f, it, tock, y, e, M.right(Bool.not(V.overflow(B.part_at(parts, V.skip_of(y)))), V.swift(y), np), cf)))))

# ---- Gates and sorters on the way ----

def gated(n: Nat, +parts: +List<B.Part>, +w: B.Work) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++j:
      (Bool.not(is_gate(List.get(&2, B.Part, parts, j))) || V.placed(V.Midway{}, V.Turns{}, j, w)) && gated(j, parts, w)

def gated_or(same: Bool, +i: Nat, +j: Nat, +parts: +List<B.Part>, +w: B.Work, +e: {Nat.is_eq(i, j) == same : Bool}, +l: M.Yes(Nat.is_lt(i, 1n+j)),
  +h: M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, j))) || V.placed(V.Midway{}, V.Turns{}, j, w)),
  more: M.Yes(Nat.is_lt(i, j)) -> M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, i))) || V.placed(V.Midway{}, V.Turns{}, i, w))) ->
    M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, i))) || V.placed(V.Midway{}, V.Turns{}, i, w)):
  match same:
    case True{}:
      %Equal.sym(Nat, i, j, M.nat_sound(i, j, e)) : M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, _))) || V.placed(V.Midway{}, V.Turns{}, _, w))
      h
    case False{}:
      more(Q.lt_not_eq(i, j, l, e))

def gated_get(n: Nat, +i: Nat, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(gated(n, parts, w)), +l: M.Yes(Nat.is_lt(i, n))) -> M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, i))) || V.placed(V.Midway{}, V.Turns{}, i, w)):
  match n:
    case 0n:
      Empty.absurd(M.Yes(Bool.not(is_gate(List.get(&2, B.Part, parts, i))) || V.placed(V.Midway{}, V.Turns{}, i, w)), A.not_lt_zero(i, l))
    case 1n++j:
      +a = {Bool.not(is_gate(List.get(&2, B.Part, parts, j))) || V.placed(V.Midway{}, V.Turns{}, j, w) : Bool}
      gated_or(Nat.is_eq(i, j), i, j, parts, w, {==}, l, M.left(a, gated(j, parts, w), h), k => gated_get(j, i, parts, w, M.right(a, gated(j, parts, w), h), k))

# A gate's cell holds its flip bits.
def gate_cell(+i: Nat, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)),
  +ep: {List.get(&2, B.Part, parts, i) == Some{B.Gate{kind, set, near}} : Maybe<&2, B.Part>}) -> M.Yes(V.view(V.Turns{}, List.get(&2, B.Cell, B.cells_of(w), i))):
  V.placed_eye(w, V.Midway{}, V.Turns{}, i,
    (%ep : M.Yes(Bool.not(is_gate(_)) || V.placed(V.Midway{}, V.Turns{}, i, w))
    gated_get(List.length(&2, B.Part, parts), i, parts, w, h, Q.in_list(parts, i, B.Gate{kind, set, near}, ep))))

# What is shut never takes anything from a gate.
def shut_no(p: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +dir: Game.Rot, +g: Maybe<&2, Nat>, +kind: B.Valve, +f: B.From, +it: M.Item, +h: M.Yes(S.shuts(p, dir))) ->
    {B.accepts(fuel, parts, cells, me, p, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}:
  match p cell fuel:
    case p cell 0n:
      {==}
    case None{} cell 1n+n:
      {==}
    case Some{B.Lifter{a, b, c}} cell 1n+n:
      {==}
    case Some{B.Fixed{}} cell 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} None{} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Belt{+z0, +z1, +z2}} 1n+n:
      track_shut(M.meet(0n, dir, q2), q1, False{}, z0, it, z1, h)
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Flips{+z0, +z1, +z2, +z3}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Lift{+z0, +z1, +z2}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}} 1n+n:
      {==}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{B.Still{}} 1n+n:
      {==}
    case Some{B.Oven{+q0, +q1, +q2, +q3}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Oven{q0, q1, q2, q3}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)
    case Some{B.Hub{+q0}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Hub{q0}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)
    case Some{B.Cross{+q0}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Cross{q0}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} None{} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Belt{+z0, +z1, +z2}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}} 1n+n:
      guard_shut(Nat.is_lt(Nat.add(z0, Nat.add(z1, z2)), 10n), B.not_ahead(q2, dir), B.stock_add(it, z0, z1, z2, z3, z4, z5, z6, z7), h)
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Flips{+z0, +z1, +z2, +z3}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Lift{+z0, +z1, +z2}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}} 1n+n:
      {==}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{B.Still{}} 1n+n:
      {==}
    case Some{B.Gate{+q0, +q1, +q2}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Gate{q0, q1, q2}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)
    case Some{B.Sink{}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Sink{}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)
    case Some{B.Stack{+q0, +q1, +q2}} +cell 1n++n:
      H.no_yes({B.accepts(1n+n, parts, cells, me, Some{B.Stack{q0, q1, q2}}, cell, dir, B.onward(g, kind, f), it) == False{} : Bool}, h)

def track_shut(x: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +it: M.Item, +low: U32, +h: M.Yes(Bool.not(S.meets(x)))) -> {B.taken(B.belt_take(x, armored, belt, load, it, low)) == False{} : Bool}:
  match x:
    case M.Into{k, side}:
      H.no_yes({B.taken(B.belt_take(M.Into{k, side}, armored, belt, load, it, low)) == False{} : Bool}, h)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def guard_shut(a: Bool, b: Bool, +c: B.Cell, +h: M.Yes(Bool.not(b))) -> {B.taken(B.guard(a && (False{} || b), c)) == False{} : Bool}:
  match a b:
    case True{} False{}:
      {==}
    case False{} b:
      {==}
    case True{} True{}:
      H.no_yes({True{} == False{} : Bool}, h)

