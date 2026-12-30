
# ---- A vacant block takes the item ----

def Fills(got: Maybe<&2, B.Cell>) -> Data:
  match got:
    case None{}:
      Empty
    case Some{+d}:
      M.Yes(Bool.not(vacant(Some{d})) && no_silicon(Some{d}))

def fill_in(free: Bool, +it: M.Item, +at: U32, +low: U32, +h: M.Yes(free)) -> Fills(B.belt_in(free, M.Empty{}, it, at, low)):
  match free:
    case True{}:
      {==}
    case False{}:
      M.clash(h)

def open_side(side: Bool, +low: U32, +h: M.Yes(M.open(low, False{}) && M.open(low, True{}))) -> M.Yes(M.open(low, side)):
  match side:
    case False{}:
      M.left(M.open(low, False{}), M.open(low, True{}), h)
    case True{}:
      M.right(M.open(low, False{}), M.open(low, True{}), h)

def side_ok(a: Bool, belt: Bool, +s: Bool, +h: M.Yes(Bool.not(a) || Bool.not(s))) -> M.Yes(Bool.not(a) || (belt || Bool.not(s))):
  match a belt:
    case False{} belt:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      h

def belt_fills(x: M.Exit, +armored: Bool, +belt: Bool, +k: Nat, +speed: U32, +it: M.Item, +low: U32, +en: M.Yes(Last.enters(x, armored, k, speed)), +room: M.Yes(M.open(low, False{}) && M.open(low, True{}))) ->
    Fills(B.belt_take(x, armored, belt, M.Empty{}, it, low)):
  match x:
    case M.Into{z, +side}:
      +g = {Bool.not(armored) || (belt || Bool.not(side)) : Bool}
      fill_in(M.open(low, side) && g, it, M.entry(side), low,
        M.joined(M.open(low, side), g, open_side(side, low, room), side_ok(armored, belt, side, M.left(Bool.not(armored) || Bool.not(side), W.soon(k, speed, M.entry(side)), en))))
    case M.Wall{}:
      M.clash(en)
    case M.Sink{}:
      M.clash(en)

def or_first(a: Bool, +h: M.Yes(a || False{})) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def and_no(a: Bool, +h: M.Yes(a && False{})) -> Empty:
  match a:
    case True{}:
      M.clash(h)
    case False{}:
      M.clash(h)

def stock_fills(ok: Bool, it: M.Item, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +h: M.Yes(ok), +r: M.Yes(H.raw(it))) -> Fills(B.guard(ok, B.stock_add(it, 0n, 0n, 0n, take, turn, buffer, count, had))):
  match ok it:
    case False{} it:
      M.clash(h)
    case True{} M.Sand{}:
      {==}
    case True{} M.Coal{}:
      {==}
    case True{} M.Silicon{}:
      r

def is_gate(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Gate{kind, item, near}}:
      True{}
    case o:
      False{}

# Neither a gate, which hands on, nor the outside.
def holder(+p: Maybe<&2, B.Part>) -> Bool:
  Bool.not(is_gate(p)) && Bool.not(S.is_sink(p))

def vacant_fills(cell: Maybe<&2, B.Cell>, p: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +w: Nat, +speed: U32, +skip: Nat, +o: M.Yes(holder(p)), +rs: M.Yes(S.rests(p, dir, f)),
  +r: M.Yes(H.raw(it)), +va: M.Yes(vacant(cell)), +h: M.Yes(V.eye(V.Unused{kind_part(p), w, speed, skip}, cell))) -> Fills(B.take(p, cell, dir, f, it, tock)):
  match cell:
    case Some{B.Belt{M.Empty{}, +low, +nap}}:
      match p:
        case Some{B.Track{+q0, +q1, +q2, +q3, False{}}}:
          belt_fills(M.meet(0n, dir, q2), q1, B.belt_of(f), 60n, q0, it, low, rs, or_first(V.bare(M.Empty{}, low), or_else_no(V.bare(M.Empty{}, low), Nat.is_eq(nap, 0n), h)))
        case Some{B.Track{+q0, +q1, +q2, +q3, True{}}}:
          H.no_yes(Fills(B.take(Some{B.Track{q0, q1, q2, q3, True{}}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), rs)
        case None{}:
          H.no_yes(Fills(B.take(None{}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          H.no_yes(Fills(B.take(Some{B.Oven{q0, q1, q2, q3}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Hub{+q0}}:
          H.no_yes(Fills(B.take(Some{B.Hub{q0}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Cross{+q0}}:
          H.no_yes(Fills(B.take(Some{B.Cross{q0}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          H.no_yes(Fills(B.take(Some{B.Span{q0, q1, q2, q3, q4}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Gate{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Gate{q0, q1, q2}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Lifter{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Lifter{q0, q1, q2}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Stack{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Stack{q0, q1, q2}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Sink{}}:
          H.no_yes(Fills(B.take(Some{B.Sink{}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
        case Some{B.Fixed{}}:
          H.no_yes(Fills(B.take(Some{B.Fixed{}}, Some{B.Belt{M.Empty{}, low, nap}}, dir, f, it, tock)), h)
    case Some{B.Stock{0n, 0n, 0n, +take, +turn, +buffer, +count, +had}}:
      match p:
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          stock_fills(B.link_of(f) || B.not_ahead(q2, dir), it, take, turn, buffer, count, had, rs, r)
        case None{}:
          H.no_yes(Fills(B.take(None{}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          H.no_yes(Fills(B.take(Some{B.Track{q0, q1, q2, q3, q4}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          H.no_yes(Fills(B.take(Some{B.Oven{q0, q1, q2, q3}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Hub{+q0}}:
          H.no_yes(Fills(B.take(Some{B.Hub{q0}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Cross{+q0}}:
          H.no_yes(Fills(B.take(Some{B.Cross{q0}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Gate{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Gate{q0, q1, q2}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Lifter{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Lifter{q0, q1, q2}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Stack{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Stack{q0, q1, q2}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Sink{}}:
          H.no_yes(Fills(B.take(Some{B.Sink{}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
        case Some{B.Fixed{}}:
          H.no_yes(Fills(B.take(Some{B.Fixed{}}, Some{B.Stock{0n, 0n, 0n, take, turn, buffer, count, had}}, dir, f, it, tock)), h)
    case Some{B.Held{None{}, +from, +gate, +age, +sand, +coal, +silicon}}:
      match p:
        case Some{B.Hub{+q0}}:
          {==}
        case None{}:
          H.no_yes(Fills(B.take(None{}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          H.no_yes(Fills(B.take(Some{B.Track{q0, q1, q2, q3, q4}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          H.no_yes(Fills(B.take(Some{B.Oven{q0, q1, q2, q3}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Cross{+q0}}:
          H.no_yes(Fills(B.take(Some{B.Cross{q0}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          H.no_yes(Fills(B.take(Some{B.Span{q0, q1, q2, q3, q4}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Gate{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Gate{q0, q1, q2}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Lifter{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Lifter{q0, q1, q2}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Stack{+q0, +q1, +q2}}:
          H.no_yes(Fills(B.take(Some{B.Stack{q0, q1, q2}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Sink{}}:
          H.no_yes(Fills(B.take(Some{B.Sink{}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
        case Some{B.Fixed{}}:
          H.no_yes(Fills(B.take(Some{B.Fixed{}}, Some{B.Held{None{}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), h)
    case None{}:
      H.no_yes(Fills(B.take(p, None{}, dir, f, it, tock)), va)
    case Some{B.Belt{M.One{+a, +x}, +low, +nap}}:
      H.no_yes(Fills(B.take(p, Some{B.Belt{M.One{a, x}, low, nap}}, dir, f, it, tock)), va)
    case Some{B.Belt{M.Two{+a, +x, +b, +z}, +low, +nap}}:
      H.no_yes(Fills(B.take(p, Some{B.Belt{M.Two{a, x, b, z}, low, nap}}, dir, f, it, tock)), va)
    case Some{B.Belt{M.Three{+a, +x, +b, +z, +c, +r3}, +low, +nap}}:
      H.no_yes(Fills(B.take(p, Some{B.Belt{M.Three{a, x, b, z, c, r3}, low, nap}}, dir, f, it, tock)), va)
    case Some{B.Stock{1n++a, +b, +c, +take, +turn, +buffer, +count, +had}}:
      H.no_yes(Fills(B.take(p, Some{B.Stock{1n+a, b, c, take, turn, buffer, count, had}}, dir, f, it, tock)), va)
    case Some{B.Stock{0n, 1n++b, +c, +take, +turn, +buffer, +count, +had}}:
      H.no_yes(Fills(B.take(p, Some{B.Stock{0n, 1n+b, c, take, turn, buffer, count, had}}, dir, f, it, tock)), va)
    case Some{B.Stock{0n, 0n, 1n++c, +take, +turn, +buffer, +count, +had}}:
      H.no_yes(Fills(B.take(p, Some{B.Stock{0n, 0n, 1n+c, take, turn, buffer, count, had}}, dir, f, it, tock)), va)
    case Some{B.Held{Some{+i}, +from, +gate, +age, +sand, +coal, +silicon}}:
      H.no_yes(Fills(B.take(p, Some{B.Held{Some{i}, from, gate, age, sand, coal, silicon}}, dir, f, it, tock)), va)
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(Fills(B.take(p, Some{B.Smelt{z0, z1, z2, z3, z4}}, dir, f, it, tock)), va)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(Fills(B.take(p, Some{B.Lanes{z0, z1, z2, z3, z4}}, dir, f, it, tock)), va)
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      H.no_yes(Fills(B.take(p, Some{B.Flips{z0, z1, z2, z3}}, dir, f, it, tock)), va)
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(Fills(B.take(p, Some{B.Lift{z0, z1, z2}}, dir, f, it, tock)), va)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(Fills(B.take(p, Some{B.Tray{z0, z1, z2, z3, z4, z5}}, dir, f, it, tock)), va)
    case Some{B.Still{}}:
      H.no_yes(Fills(B.take(p, Some{B.Still{}}, dir, f, it, tock)), va)

def or_else_no(+a: Bool, b: Bool, +h: M.Yes(a || (b && False{}))) -> M.Yes(a || False{}):
  match b:
    case True{}:
      h
    case False{}:
      h

# From vacant and ready to full.
def took(got: Maybe<&2, B.Cell>, +y: Nat, +w: Nat, +speed: U32, +skip: Nat, +wd: M.Yes(wide(y, w)), +a: Fills(got), b: V.Looks(got, V.Unused{y, w, speed, skip})) -> Taken(got, y, w, speed, skip):
  match got:
    case None{}:
      a
    case Some{+d}:
      (+e, s) = b
      +n = Bool.not(vacant(Some{d}))
      (filled(Some{d}, y, w, speed, skip, wd, M.left(n, no_silicon(Some{d}), a), M.right(n, no_silicon(Some{d}), a), e), s)

def Taken(got: Maybe<&2, B.Cell>, +y: Nat, +w: Nat, +speed: U32, +skip: Nat) -> Data:
  match got:
    case None{}:
      Empty
    case Some{+d}:
      M.Both(M.Yes(V.eye(V.Bearing{y, w, speed, skip}, Some{d})), {B.asleep(Some{d}) == False{} : Bool})

# ---- The new cell stands in block j ----

def joined2(+a: Bool, +b: Bool, x: M.Yes(a), y: M.Yes(b)) -> M.Yes(a && b):
  M.joined(a, b, x, y)

def new_placed(w: B.Work, +l: V.Line, +y0: V.Eye, +y: V.Eye, +j: Nat, +d: B.Cell, +h: M.Yes(V.placed(l, y0, j, w)), +e: M.Yes(V.eye(y, Some{d})), +s: {B.asleep(Some{d}) == False{} : Bool}) ->
    M.Yes(V.placed(l, y, j, B.put(j, d, B.asleep(List.get(&2, B.Cell, B.cells_of(w), j)), w))):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +c = List.get(&2, B.Cell, cells, j)
      +ln = V.lined(l, B.asleep(c), V.tally(done, j), V.tally(todo, j))
      +woke = B.asleep(c)
      +ts = M.wake(woke, j, todo)
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, j, d), j), Some{d}, V.get_same(cells, j, d, j, A.is_eq_refl(j), y0, M.left(V.eye(y0, c), ln, h))) :
        M.Yes(V.eye(y, _) && V.lined(l, B.asleep(_), V.tally(done, j), V.tally(ts, j)))
      %Equal.sym(Bool, B.asleep(Some{d}), False{}, s) : M.Yes(V.eye(y, Some{d}) && V.lined(l, _, V.tally(done, j), V.tally(ts, j)))
      %Equal.sym(Nat, V.tally(ts, j), Nat.add(M.ones(woke && Nat.is_eq(j, j)), V.tally(todo, j)), V.tally_wake(woke, todo, j, j)) : M.Yes(V.eye(y, Some{d}) && V.lined(l, False{}, V.tally(done, j), _))
      %Equal.sym(Bool, Nat.is_eq(j, j), True{}, A.is_eq_refl(j)) : M.Yes(V.eye(y, Some{d}) && V.lined(l, False{}, V.tally(done, j), Nat.add(M.ones(woke && _), V.tally(todo, j))))
      %Equal.sym(Bool, woke && True{}, woke, V.and_true(woke)) : M.Yes(V.eye(y, Some{d}) && V.lined(l, False{}, V.tally(done, j), Nat.add(M.ones(_), V.tally(todo, j))))
      joined2(V.eye(y, Some{d}), V.lined(l, False{}, V.tally(done, j), Nat.add(M.ones(woke), V.tally(todo, j))), e, V.line_woke(l, woke, V.tally(done, j), V.tally(todo, j), M.right(V.eye(y0, c), ln, h)))

# ---- An item is handed to the next block of the trail ----

# The next block of the trail can take an item: it is the outside, or it is ready and holds nothing.
def free(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +w: B.Work) -> Bool:
  S.is_sink(p) || (V.placed(V.Somewhere{}, ready(parts, last, p, j), j, w) && vacant(List.get(&2, B.Cell, B.cells_of(w), j)))

# It has got it: a fault if it is the outside.
def lit(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +w: B.Work) -> Bool:
  W.broken(w) || V.placed(V.Somewhere{}, full(parts, p, j, count(parts, last, p)), j, w)
