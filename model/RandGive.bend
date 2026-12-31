import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandAsk.bend as K
import ./RandFrame.bend as Fr
import ./RandRefs.bend as F
import ./RandSide.bend as S

# Handing an item over does the same in the whole print as for the part alone, and it leaves
# everything else as it is.

# Blocks of the part.
def all_on(xs: +List<Nat>, +c: Fr.Frame) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      Fr.in_part(c, x) && all_on(r, c)

# The work w is that of the part alone: the other places are empty, each block is still what it was,
# and only blocks of the part were woken.
def Good(+c: Fr.Frame, +w: G.Work) -> Data:
  M.Both(K.Alone(c, G.cells_of(w)), M.Both({S.kinds(G.cells_of(w), Fr.side(c), Fr.own(c)) == Fr.mine(c) : +List<S.Role>}, F.Yes(all_on(Fr.todo_of(w), c))))

# x is what happens in the whole print, y what happens to the part alone.
def Sim(+c: Fr.Frame, +x: G.Work, +y: G.Work) -> Data:
  M.Both({x == Fr.whole(c, y) : G.Work}, Good(c, y))

def alone_of(-c: Fr.Frame, -w: G.Work, g: Good(c, w)) -> K.Alone(c, G.cells_of(w)):
  (a, k) = g
  a

def roles_of(-c: Fr.Frame, -w: G.Work, g: Good(c, w)) -> {S.kinds(G.cells_of(w), Fr.side(c), Fr.own(c)) == Fr.mine(c) : +List<S.Role>}:
  (a, k) = g
  (r, o) = k
  r

def todo_on(-c: Fr.Frame, -w: G.Work, g: Good(c, w)) -> F.Yes(all_on(Fr.todo_of(w), c)):
  (a, k) = g
  (r, o) = k
  o

def itself(+c: Fr.Frame, +w: G.Work, g: Good(c, w)) -> Sim(c, Fr.whole(c, w), w):
  ({==}, g)

# What follows from the work of the part alone.
def from(-c: Fr.Frame, -x: G.Work, -y: G.Work, s: Sim(c, x, y), -P: G.Work -> Data, r: Good(c, y) -> P(Fr.whole(c, y))) -> P(x):
  (e, g) = s
  %Equal.sym(G.Work, x, Fr.whole(c, y), e) : P(_)
  r(g)

# ---- Putting a cell down ----

def append_assoc(a: +List<Nat>, +b: +List<Nat>, +d: +List<Nat>) -> {List.append(&2, Nat, List.append(&2, Nat, a, b), d) == List.append(&2, Nat, a, List.append(&2, Nat, b, d)) : +List<Nat>}:
  match a:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %append_assoc(r, b, d) : {x <> List.append(&2, Nat, List.append(&2, Nat, r, b), d) == x <> _ : +List<Nat>}
      {==}

def wake_app(woke: Bool, +i: Nat, +a: +List<Nat>, +b: +List<Nat>) -> {M.wake(woke, i, List.append(&2, Nat, a, b)) == List.append(&2, Nat, a, M.wake(woke, i, b)) : +List<Nat>}:
  match woke:
    case True{}:
      append_assoc(a, b, [i])
    case False{}:
      {==}

def all_snoc(xs: +List<Nat>, +c: Fr.Frame, +i: Nat, +h: F.Yes(all_on(xs, c)), +o: F.Yes(Fr.in_part(c, i))) -> F.Yes(all_on(List.append(&2, Nat, xs, [i]), c)):
  match xs:
    case Nil{}:
      M.joined(Fr.in_part(c, i), True{}, o, {==})
    case Con{+x, +r}:
      M.joined(Fr.in_part(c, x), all_on(List.append(&2, Nat, r, [i]), c), M.left(Fr.in_part(c, x), all_on(r, c), h), all_snoc(r, c, i, M.right(Fr.in_part(c, x), all_on(r, c), h), o))

def wake_on(woke: Bool, +xs: +List<Nat>, +c: Fr.Frame, +i: Nat, h: F.Yes(all_on(xs, c)), o: F.Yes(Fr.in_part(c, i))) -> F.Yes(all_on(M.wake(woke, i, xs), c)):
  match woke:
    case True{}:
      all_snoc(xs, c, i, h, o)
    case False{}:
      h

def put_good(+c: Fr.Frame, +i: Nat, +d: G.Cell, +woke: Bool, w: G.Work, +on: F.Yes(Fr.in_part(c, i)), +g: Good(c, w), +k: {S.kindm(S.get(G.cells_of(w), i), Fr.side(c), Fr.own(c)) == Some{S.kind(d, Fr.side(c), Fr.own(c))} : Maybe<&2, S.Role>}) ->
    Good(c, G.put(i, d, woke, w)):
  match w:
    case G.Work{+cells, +dn, +td, +sold, +wr, +ls}:
      ((%S.set_on(Fr.side(c), cells, Fr.own(c), Nil{}, i, d, on) : {_ == S.set(cells, i, d) : +List<G.Cell>};
        %Equal.sym(+List<G.Cell>, S.glue(Fr.side(c), cells, Fr.own(c), Nil{}), cells, alone_of(c, G.Work{cells, dn, td, sold, wr, ls}, g)) : {S.set(_, i, d) == S.set(cells, i, d) : +List<G.Cell>}
        {==}),
        (Equal.trans(+List<S.Role>, S.kinds(S.set(cells, i, d), Fr.side(c), Fr.own(c)), S.kinds(cells, Fr.side(c), Fr.own(c)), Fr.mine(c), S.set_kind(cells, i, d, Fr.side(c), Fr.own(c), k), roles_of(c, G.Work{cells, dn, td, sold, wr, ls}, g)),
          wake_on(woke, td, c, i, todo_on(c, G.Work{cells, dn, td, sold, wr, ls}, g), on)))

def put_same(+c: Fr.Frame, +i: Nat, +d: G.Cell, +woke: Bool, w: G.Work, on: F.Yes(Fr.in_part(c, i))) -> {G.put(i, d, woke, Fr.whole(c, w)) == Fr.whole(c, G.put(i, d, woke, w)) : G.Work}:
  match w:
    case G.Work{+cells, +dn, +td, +sold, +wr, +ls}:
      %S.set_on(Fr.side(c), cells, Fr.own(c), Fr.others(c), i, d, on) :
        {G.put(i, d, woke, Fr.whole(c, G.Work{cells, dn, td, sold, wr, ls})) == G.Work{_, Fr.done(c), List.append(&2, Nat, Fr.todo(c), M.wake(woke, i, td)), Nat.add(sold, Fr.sold(c)), wr || Fr.wrong(c), ls || Fr.lost(c)} : G.Work}
      %wake_app(woke, i, Fr.todo(c), td) :
        {G.put(i, d, woke, Fr.whole(c, G.Work{cells, dn, td, sold, wr, ls})) == G.Work{S.set(S.glue(Fr.side(c), cells, Fr.own(c), Fr.others(c)), i, d), Fr.done(c), _, Nat.add(sold, Fr.sold(c)), wr || Fr.wrong(c), ls || Fr.lost(c)} : G.Work}
      {==}

def lose_sim(+c: Fr.Frame, w: G.Work, g: Good(c, w)) -> Sim(c, G.lose(Fr.whole(c, w)), G.lose(w)):
  match w:
    case G.Work{cells, dn, td, sold, wr, ls}:
      ({==}, g)

def ship_sim(+c: Fr.Frame, goal: Bool, w: G.Work, g: Good(c, w)) -> Sim(c, G.ship(goal, Fr.whole(c, w)), G.ship(goal, w)):
  match goal w:
    case True{} G.Work{cells, dn, td, sold, wr, ls}:
      ({==}, g)
    case False{} G.Work{cells, dn, td, sold, wr, ls}:
      ({==}, g)

# The new cell is what the old one was.
def Kept(got: Maybe<&2, G.Cell>, r: Maybe<&2, S.Role>, s: Bool, own: +List<Bool>) -> Data:
  match got:
    case None{}:
      F.Fact()
    case Some{d}:
      {r == Some{S.kind(d, s, own)} : Maybe<&2, S.Role>}

def stored_sim(+c: Fr.Frame, got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work, on: F.Yes(K.onm(c, me)), +g: Good(c, w), k: Kept(got, S.kindm(G.cell_at(G.cells_of(w), me), Fr.side(c), Fr.own(c)), Fr.side(c), Fr.own(c))) ->
    Sim(c, G.stored(got, woke, me, Fr.whole(c, w)), G.stored(got, woke, me, w)):
  match got me:
    case None{} _:
      lose_sim(c, w, g)
    case Some{+d} None{}:
      lose_sim(c, w, g)
    case Some{+d} Some{+i}:
      +h = on
      (put_same(c, i, d, woke, w, h), put_good(c, i, d, woke, w, h, g, k))

# ---- Taking an item keeps a block what it is ----

def guard_kept(ok: Bool, d: G.Cell, r: Maybe<&2, S.Role>, s: Bool, own: +List<Bool>, h: {r == Some{S.kind(d, s, own)} : Maybe<&2, S.Role>}) -> Kept(G.guard(ok, d), r, s, own):
  match ok:
    case True{}:
      h
    case False{}:
      {==}

def belted_kept(l: Maybe<&2, G.Load>, low: U32, s: Bool, own: +List<Bool>) -> Kept(G.belted(l, low), Some{S.Rolling{}}, s, own):
  match l:
    case None{}:
      {==}
    case Some{v}:
      {==}

def belt_in_kept(free: Bool, load: G.Load, item: Nat, y: U32, low: U32, s: Bool, own: +List<Bool>) -> Kept(G.belt_in(free, load, item, y, low), Some{S.Rolling{}}, s, own):
  match free:
    case False{}:
      {==}
    case True{}:
      belted_kept(G.push(load, item, y), low, s, own)

def belt_kept(e: M.Exit, +armored: Bool, +belt: Bool, load: G.Load, item: Nat, +low: U32, s: Bool, own: +List<Bool>) -> Kept(G.belt_take(e, armored, belt, load, item, low), Some{S.Rolling{}}, s, own):
  match e:
    case M.Into{k, +side}:
      belt_in_kept(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, item, M.entry(side), low, s, own)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def hub_kept(held: Maybe<&2, Nat>, +f: B.From, item: Nat, turns: +List<Nat>, s: Bool, own: +List<Bool>) -> Kept(G.hub_take(held, f, item, turns), Some{S.Busy{}}, s, own):
  match held:
    case None{}:
      {==}
    case Some{i}:
      {==}

def cross_kept(+near: B.Four, +seen: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s2: +List<G.Parcel>, dir: Game.Rot, +item: Nat, +tock: Bool, +s: Bool, +own: +List<Bool>) ->
    Kept(G.cross_take(near, seen, e, n, w, s2, dir, item, tock), Some{S.Busy{}}, s, own):
  match dir:
    case Game.East{}:
      guard_kept(G.lane_ok(e, B.pick4(near, Game.East{})), G.Lanes{seen, G.add(e, item, B.fresh_age(seen, tock)), n, w, s2}, Some{S.Busy{}}, s, own, {==})
    case Game.North{}:
      guard_kept(G.lane_ok(n, B.pick4(near, Game.North{})), G.Lanes{seen, e, G.add(n, item, B.fresh_age(seen, tock)), w, s2}, Some{S.Busy{}}, s, own, {==})
    case Game.West{}:
      guard_kept(G.lane_ok(w, B.pick4(near, Game.West{})), G.Lanes{seen, e, n, G.add(w, item, B.fresh_age(seen, tock)), s2}, Some{S.Busy{}}, s, own, {==})
    case Game.South{}:
      guard_kept(G.lane_ok(s2, B.pick4(near, Game.South{})), G.Lanes{seen, e, n, w, G.add(s2, item, B.fresh_age(seen, tock))}, Some{S.Busy{}}, s, own, {==})

def tray_kept(ok: Bool, item: Nat, count: Nat, cool: Nat, warm: Nat, turn: Nat, s: Bool, own: +List<Bool>) -> Kept(G.tray_in(ok, item, count, cool, warm, turn), Some{S.Busy{}}, s, own):
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def take_kept(p: Maybe<&2, G.Part>, b: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +s: Bool, +own: +List<Bool>) -> Kept(G.take(p, b, dir, f, item, tock), S.kindm(b, s, own), s, own):
  match p b:
    case None{} _:
      {==}
    case Some{G.Track{speed, +armored, rot, front, aligned}} Some{G.Belt{load, +low, nap}}:
      belt_kept(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, s, own)
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Craft{+k, +held, +progress, +turn}}:
      guard_kept(G.needed(G.nth0(G.needs_of(k), item)) && Nat.is_lt(G.nth0(held, item), G.cap_of(k)), G.Craft{k, G.more_at(held, item), progress, turn}, Some{S.Making{k}}, s, own, {==})
    case Some{G.Hub{near}} Some{G.Held{held, from, gate, age, turns}}:
      hub_kept(held, f, item, turns, s, own)
    case Some{G.Cross{+near}} Some{G.Lanes{+seen, +e, +n, +w, +s2}}:
      cross_kept(near, seen, e, n, w, s2, dir, item, tock, s, own)
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Stock{+held, +tk, +turn, +buffer, +count, +had}}:
      guard_kept(Nat.is_lt(G.sum(held), 10n) && (B.link_of(f) || B.not_ahead(to, dir)), G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, Some{S.Busy{}}, s, own, {==})
    case Some{G.Stack{dock, front, near}} Some{G.Tray{last, +count, full, cool, +warm, turn}}:
      tray_kept(B.loads(dock) && (Nat.is_eq(warm, 0n) && ((Nat.is_eq(count, 0n) || G.is_item(last, item)) && (Nat.is_lt(count, 10n) && Bool.not(B.is_place(front, B.index_of(f)))))), item, count, cool, warm, turn, s, own)
    case Some{G.Track{speed, armored, rot, front, aligned}} None{}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Still{}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} None{}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Still{}}:
      {==}
    case Some{G.Hub{near}} None{}:
      {==}
    case Some{G.Hub{near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Hub{near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case Some{G.Hub{near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Hub{near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case Some{G.Hub{near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Hub{near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case Some{G.Hub{near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case Some{G.Hub{near}} Some{G.Still{}}:
      {==}
    case Some{G.Cross{near}} None{}:
      {==}
    case Some{G.Cross{near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Cross{near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case Some{G.Cross{near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case Some{G.Cross{near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case Some{G.Cross{near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Cross{near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case Some{G.Cross{near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case Some{G.Cross{near}} Some{G.Still{}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} None{}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Still{}}:
      {==}
    case Some{G.Stack{dock, front, near}} None{}:
      {==}
    case Some{G.Stack{dock, front, near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Stack{dock, front, near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case Some{G.Stack{dock, front, near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case Some{G.Stack{dock, front, near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Stack{dock, front, near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case Some{G.Stack{dock, front, near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Stack{dock, front, near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case Some{G.Stack{dock, front, near}} Some{G.Still{}}:
      {==}
    case Some{G.Gate{kind, set, near}} _:
      {==}
    case Some{G.Lifter{set, kinds, grain, unit, full}} _:
      {==}
    case Some{G.Sink{goal}} _:
      {==}
    case Some{G.Fixed{}} _:
      {==}

# ---- A block that refuses loses the item, should it get one ----

def hand_lost(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +p: Maybe<&2, G.Part>, +b: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work,
  +s: Bool, +own: +List<Bool>, h: F.Yes(F.refuses(p, S.kindm(b, s, own), item))) -> {G.hand(n, parts, t, me, p, b, dir, f, item, w) == G.lose(w) : G.Work}:
  match n p b:
    case 0n _ _:
      {==}
    case 1n++m None{} _:
      {==}
    case 1n++m Some{G.Sink{+goal}} _:
      Empty.absurd({G.hand(1n+m, parts, t, me, Some{G.Sink{goal}}, b, dir, f, item, w) == G.lose(w) : G.Work}, M.clash(h))
    case 1n++m Some{G.Fixed{}} _:
      {==}
    case 1n++m Some{G.Lifter{+set, +kinds, +grain, +unit, +full}} _:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} None{}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Craft{+k, +held, +progress, +turn}}:
      %Equal.sym(Bool, G.needed(G.nth0(G.needs_of(k), item)), False{}, F.not_no(G.needed(G.nth0(G.needs_of(k), item)), h)) :
        {G.stored(G.guard(_ && Nat.is_lt(G.nth0(held, item), G.cap_of(k)), G.Craft{k, G.more_at(held, item), progress, turn}), False{}, me, w) == G.lose(w) : G.Work}
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} None{}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd({G.hand(1n+m, parts, t, me, Some{G.Track{speed, armored, rot, front, aligned}}, Some{G.Belt{load, low, nap}}, dir, f, item, w) == G.lose(w) : G.Work}, M.clash(h))
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Hub{+near}} None{}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Held{+held, +from, +gate, +age, +turns}}:
      Empty.absurd({G.hand(1n+m, parts, t, me, Some{G.Hub{near}}, Some{G.Held{held, from, gate, age, turns}}, dir, f, item, w) == G.lose(w) : G.Work}, M.clash(h))
    case 1n++m Some{G.Hub{+near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Cross{+near}} None{}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Lanes{+seen, +e, +n2, +w2, +s2}}:
      Empty.absurd({G.hand(1n+m, parts, t, me, Some{G.Cross{near}}, Some{G.Lanes{seen, e, n2, w2, s2}}, dir, f, item, w) == G.lose(w) : G.Work}, M.clash(h))
    case 1n++m Some{G.Cross{+near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} None{}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Stock{+held, +tk, +turn, +buffer, +count, +had}}:
      Empty.absurd({G.hand(1n+m, parts, t, me, Some{G.Span{phase, powered, to, open, near}}, Some{G.Stock{held, tk, turn, buffer, count, had}}, dir, f, item, w) == G.lose(w) : G.Work}, M.clash(h))
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} None{}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Tray{+last, +count, +full2, +cool, +warm, +turn}}:
      Empty.absurd({G.hand(1n+m, parts, t, me, Some{G.Stack{dock, front, near}}, Some{G.Tray{last, count, full2, cool, warm, turn}}, dir, f, item, w) == G.lose(w) : G.Work}, M.clash(h))
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} None{}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Flips{+e, +n2, +w2, +s2}}:
      Empty.absurd({G.hand(1n+m, parts, t, me, Some{G.Gate{kind, set, near}}, Some{G.Flips{e, n2, w2, s2}}, dir, f, item, w) == G.lose(w) : G.Work}, M.clash(h))
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Still{}}:
      {==}

# ---- Handing over ----

def target_free(+c: Fr.Frame, +near: B.Four, p: B.Pick, h: F.Yes(Fr.free4(c, near))) -> F.Yes(Fr.freem(c, B.target(near, p))):
  match p:
    case B.Stay{}:
      {==}
    case B.Go{+turn, x}:
      Fr.pick_free(c, near, turn, h)

def toggled(sd: B.Sides, d: Game.Rot, r: Maybe<&2, S.Role>, s: Bool, own: +List<Bool>, k: {r == Some{S.Busy{}} : Maybe<&2, S.Role>}) -> Kept(Some{G.toggle(sd, d)}, r, s, own):
  match sd d:
    case B.Sides{e, n, w, s2} Game.East{}:
      k
    case B.Sides{e, n, w, s2} Game.North{}:
      k
    case B.Sides{e, n, w, s2} Game.West{}:
      k
    case B.Sides{e, n, w, s2} Game.South{}:
      k

def flip_sim(+c: Fr.Frame, +me: Maybe<&2, Nat>, p: B.Pick, +sd: B.Sides, +w: G.Work, on: F.Yes(K.onm(c, me)), +g: Good(c, w), k: {S.kindm(G.cell_at(G.cells_of(w), me), Fr.side(c), Fr.own(c)) == Some{S.Busy{}} : Maybe<&2, S.Role>}) ->
    Sim(c, G.flip(me, p, sd, Fr.whole(c, w)), G.flip(me, p, sd, w)):
  match p:
    case B.Stay{}:
      ({==}, g)
    case B.Go{turn, None{}}:
      ({==}, g)
    case B.Go{turn, Some{+d}}:
      stored_sim(c, Some{G.toggle(sd, d)}, False{}, me, w, on, g, toggled(sd, d, S.kindm(G.cell_at(G.cells_of(w), me), Fr.side(c), Fr.own(c)), Fr.side(c), Fr.own(c), k))

# The hand-over to me in the whole print (a: what stands there) and for the part alone (b).
def Hands(+n: Nat, +c: Fr.Frame, +t: B.Tick, +me: Maybe<&2, Nat>, +a: Maybe<&2, G.Cell>, +b: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) -> Data:
  Sim(c, G.hand(n, Fr.parts(c), t, me, G.part_at(Fr.parts(c), me), a, dir, f, item, Fr.whole(c, w)), G.hand(n, Fr.parts(c), t, me, G.part_at(Fr.parts(c), me), b, dir, f, item, w))

def both_lost(+c: Fr.Frame, -x: G.Work, -y: G.Work, +w: G.Work, g: Good(c, w), a: {x == G.lose(Fr.whole(c, w)) : G.Work}, b: {y == G.lose(w) : G.Work}) -> Sim(c, x, y):
  %Equal.sym(G.Work, x, G.lose(Fr.whole(c, w)), a) : Sim(c, _, y)
  %Equal.sym(G.Work, y, G.lose(w), b) : Sim(c, G.lose(Fr.whole(c, w)), _)
  lose_sim(c, w, g)

def hand.go(+n: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +t: B.Tick, me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +g: Good(c, w), h: F.Yes(Fr.refm(c, me, item)), d: Fr.Dec(K.onm(c, me)),
  r: F.Yes(K.onm(c, me)) -> Hands(n, c, t, me, G.cell_at(G.cells_of(w), me), G.cell_at(G.cells_of(w), me), dir, f, item, w)) ->
    Hands(n, c, t, me, G.cell_at(K.full(c, G.cells_of(w)), me), G.cell_at(G.cells_of(w), me), dir, f, item, w):
  match me d:
    case None{} _:
      both_lost(c, G.hand(n, Fr.parts(c), t, None{}, None{}, None{}, dir, f, item, Fr.whole(c, w)), G.hand(n, Fr.parts(c), t, None{}, None{}, None{}, dir, f, item, w), w, g,
        hand_lost(n, Fr.parts(c), t, None{}, None{}, None{}, dir, f, item, Fr.whole(c, w), True{}, Nil{}, {==}), hand_lost(n, Fr.parts(c), t, None{}, None{}, None{}, dir, f, item, w, True{}, Nil{}, {==}))
    case Some{+k} Inl{+e}:
      %Equal.sym(Maybe<&2, G.Cell>, S.get(K.full(c, G.cells_of(w)), k), S.get(G.cells_of(w), k), S.get_on(Fr.side(c), G.cells_of(w), Fr.own(c), Fr.others(c), k, e)) :
        Hands(n, c, t, Some{k}, _, S.get(G.cells_of(w), k), dir, f, item, w)
      r(e)
    case Some{+k} Inr{+e}:
      +hh = h
      +cs = G.cells_of(w)
      both_lost(c, G.hand(n, Fr.parts(c), t, Some{k}, List.get(&2, G.Part, Fr.parts(c), k), S.get(K.full(c, cs), k), dir, f, item, Fr.whole(c, w)),
        G.hand(n, Fr.parts(c), t, Some{k}, List.get(&2, G.Part, Fr.parts(c), k), S.get(cs, k), dir, f, item, w), w, g,
        hand_lost(n, Fr.parts(c), t, Some{k}, List.get(&2, G.Part, Fr.parts(c), k), S.get(K.full(c, cs), k), dir, f, item, Fr.whole(c, w), Bool.not(Fr.side(c)), Fr.own(c), K.far_whole(c, fit, cs, k, item, hh, e)),
        hand_lost(n, Fr.parts(c), t, Some{k}, List.get(&2, G.Part, Fr.parts(c), k), S.get(cs, k), dir, f, item, w, Bool.not(Fr.side(c)), Fr.own(c), K.far_alone(c, cs, alone_of(c, w, g), k, item, hh, e)))

# A sorter hands on to where p says.
def onto(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +near: B.Four, kind: B.Valve, dir: Game.Rot, f: B.From, item: Nat, +p: B.Pick, +v: G.Work) -> G.Work:
  G.hand(n, parts, t, B.target(near, p), G.part_at(parts, B.target(near, p)), G.cell_at(G.cells_of(v), B.target(near, p)), B.heading(p, dir), B.onward(me, kind, f), item, v)

def hand.at(n: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Maybe<&2, Nat>, +p: Maybe<&2, G.Part>, +b: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work,
  +g: Good(c, w), +gf: F.Yes(K.gate_free(p, c)), +on: F.Yes(K.onm(c, me)), +at: {G.cell_at(G.cells_of(w), me) == b : Maybe<&2, G.Cell>}) ->
    Sim(c, G.hand(n, Fr.parts(c), t, me, p, b, dir, f, item, Fr.whole(c, w)), G.hand(n, Fr.parts(c), t, me, p, b, dir, f, item, w)):
  match n p b:
    case 0n _ _:
      lose_sim(c, w, g)
    case 1n++m None{} _:
      lose_sim(c, w, g)
    case 1n++m Some{G.Sink{+goal}} _:
      ship_sim(c, Nat.is_eq(item, goal), w, g)
    case 1n++m Some{G.Gate{+kind, +set, +near}} None{}:
      lose_sim(c, w, g)
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Flips{+e, +n2, +w2, +s}}:
      +cs = G.cells_of(w)
      +al = alone_of(c, w, g)
      +go = B.onward(me, kind, f)
      +l = B.left(dir)
      +r = B.right(dir)
      +x1 = G.accepts(m, Fr.parts(c), cs, B.pick4(near, dir), G.part_at(Fr.parts(c), B.pick4(near, dir)), G.cell_at(cs, B.pick4(near, dir)), dir, go, item)
      +x2 = G.accepts(m, Fr.parts(c), cs, B.pick4(near, r), G.part_at(Fr.parts(c), B.pick4(near, r)), G.cell_at(cs, B.pick4(near, r)), r, go, item)
      +x3 = G.accepts(m, Fr.parts(c), cs, B.pick4(near, l), G.part_at(Fr.parts(c), B.pick4(near, l)), G.cell_at(cs, B.pick4(near, l)), l, go, item)
      +y1 = G.accepts(m, Fr.parts(c), K.full(c, cs), B.pick4(near, dir), G.part_at(Fr.parts(c), B.pick4(near, dir)), G.cell_at(K.full(c, cs), B.pick4(near, dir)), dir, go, item)
      +y2 = G.accepts(m, Fr.parts(c), K.full(c, cs), B.pick4(near, r), G.part_at(Fr.parts(c), B.pick4(near, r)), G.cell_at(K.full(c, cs), B.pick4(near, r)), r, go, item)
      +y3 = G.accepts(m, Fr.parts(c), K.full(c, cs), B.pick4(near, l), G.part_at(Fr.parts(c), B.pick4(near, l)), G.cell_at(K.full(c, cs), B.pick4(near, l)), l, go, item)
      +sd = {B.Sides{e, n2, w2, s} : B.Sides}
      +st = G.straight(kind, set, item)
      +px = B.plan(kind, st, dir, x1, x2, x3, sd)
      +fine = onto(m, Fr.parts(c), t, me, near, kind, dir, f, item, px, G.flip(me, px, sd, w))
      %Equal.sym(Bool, y1, x1, K.ask(m, c, fit, sh, cs, al, B.pick4(near, dir), dir, go, item, Fr.refm_of(c, B.pick4(near, dir), item, Fr.pick_free(c, near, dir, gf)))) :
        Sim(c, onto(m, Fr.parts(c), t, me, near, kind, dir, f, item, B.plan(kind, st, dir, _, y2, y3, sd), G.flip(me, B.plan(kind, st, dir, _, y2, y3, sd), sd, Fr.whole(c, w))), fine)
      %Equal.sym(Bool, y2, x2, K.ask(m, c, fit, sh, cs, al, B.pick4(near, r), r, go, item, Fr.refm_of(c, B.pick4(near, r), item, Fr.pick_free(c, near, r, gf)))) :
        Sim(c, onto(m, Fr.parts(c), t, me, near, kind, dir, f, item, B.plan(kind, st, dir, x1, _, y3, sd), G.flip(me, B.plan(kind, st, dir, x1, _, y3, sd), sd, Fr.whole(c, w))), fine)
      %Equal.sym(Bool, y3, x3, K.ask(m, c, fit, sh, cs, al, B.pick4(near, l), l, go, item, Fr.refm_of(c, B.pick4(near, l), item, Fr.pick_free(c, near, l, gf)))) :
        Sim(c, onto(m, Fr.parts(c), t, me, near, kind, dir, f, item, B.plan(kind, st, dir, x1, x2, _, sd), G.flip(me, B.plan(kind, st, dir, x1, x2, _, sd), sd, Fr.whole(c, w))), fine)
      +v = G.flip(me, px, sd, w)
      from(c, G.flip(me, px, sd, Fr.whole(c, w)), v, flip_sim(c, me, px, sd, w, on, g, (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), Some{G.Flips{e, n2, w2, s}}, at) : {S.kindm(_, Fr.side(c), Fr.own(c)) == Some{S.Busy{}} : Maybe<&2, S.Role>}; {==})),
        u => Sim(c, onto(m, Fr.parts(c), t, me, near, kind, dir, f, item, px, u), fine),
        +gv => hand.go(m, c, fit, t, B.target(near, px), B.heading(px, dir), go, item, v, gv, Fr.refm_of(c, B.target(near, px), item, target_free(c, near, px, gf)), Fr.dec(K.onm(c, B.target(near, px))),
          +q => hand.at(m, c, fit, sh, t, B.target(near, px), G.part_at(Fr.parts(c), B.target(near, px)), G.cell_at(G.cells_of(v), B.target(near, px)), B.heading(px, dir), go, item, v, gv, K.gate_at(c, sh, B.target(near, px), q), q, {==})))
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Belt{+load, +low, +nap}}:
      lose_sim(c, w, g)
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      lose_sim(c, w, g)
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      lose_sim(c, w, g)
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      lose_sim(c, w, g)
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      lose_sim(c, w, g)
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      lose_sim(c, w, g)
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      lose_sim(c, w, g)
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Still{}}:
      lose_sim(c, w, g)
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} _:
      stored_sim(c, G.take(Some{G.Track{speed, armored, rot, front, aligned}}, b, dir, f, item, B.tock_of(t)), G.asleep(b), me, w, on, g, (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), b, at) :
        Kept(G.take(Some{G.Track{speed, armored, rot, front, aligned}}, b, dir, f, item, B.tock_of(t)), S.kindm(_, Fr.side(c), Fr.own(c)), Fr.side(c), Fr.own(c)); take_kept(Some{G.Track{speed, armored, rot, front, aligned}}, b, dir, f, item, B.tock_of(t), Fr.side(c), Fr.own(c))))
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} _:
      stored_sim(c, G.take(Some{G.Oven{powered, late, gain, full, near}}, b, dir, f, item, B.tock_of(t)), G.asleep(b), me, w, on, g, (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), b, at) :
        Kept(G.take(Some{G.Oven{powered, late, gain, full, near}}, b, dir, f, item, B.tock_of(t)), S.kindm(_, Fr.side(c), Fr.own(c)), Fr.side(c), Fr.own(c)); take_kept(Some{G.Oven{powered, late, gain, full, near}}, b, dir, f, item, B.tock_of(t), Fr.side(c), Fr.own(c))))
    case 1n++m Some{G.Hub{+near}} _:
      stored_sim(c, G.take(Some{G.Hub{near}}, b, dir, f, item, B.tock_of(t)), G.asleep(b), me, w, on, g, (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), b, at) :
        Kept(G.take(Some{G.Hub{near}}, b, dir, f, item, B.tock_of(t)), S.kindm(_, Fr.side(c), Fr.own(c)), Fr.side(c), Fr.own(c)); take_kept(Some{G.Hub{near}}, b, dir, f, item, B.tock_of(t), Fr.side(c), Fr.own(c))))
    case 1n++m Some{G.Cross{+near}} _:
      stored_sim(c, G.take(Some{G.Cross{near}}, b, dir, f, item, B.tock_of(t)), G.asleep(b), me, w, on, g, (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), b, at) :
        Kept(G.take(Some{G.Cross{near}}, b, dir, f, item, B.tock_of(t)), S.kindm(_, Fr.side(c), Fr.own(c)), Fr.side(c), Fr.own(c)); take_kept(Some{G.Cross{near}}, b, dir, f, item, B.tock_of(t), Fr.side(c), Fr.own(c))))
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} _:
      stored_sim(c, G.take(Some{G.Span{phase, powered, to, open, near}}, b, dir, f, item, B.tock_of(t)), G.asleep(b), me, w, on, g, (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), b, at) :
        Kept(G.take(Some{G.Span{phase, powered, to, open, near}}, b, dir, f, item, B.tock_of(t)), S.kindm(_, Fr.side(c), Fr.own(c)), Fr.side(c), Fr.own(c)); take_kept(Some{G.Span{phase, powered, to, open, near}}, b, dir, f, item, B.tock_of(t), Fr.side(c), Fr.own(c))))
    case 1n++m Some{G.Stack{+dock, +front, +near}} _:
      stored_sim(c, G.take(Some{G.Stack{dock, front, near}}, b, dir, f, item, B.tock_of(t)), G.asleep(b), me, w, on, g, (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), b, at) :
        Kept(G.take(Some{G.Stack{dock, front, near}}, b, dir, f, item, B.tock_of(t)), S.kindm(_, Fr.side(c), Fr.own(c)), Fr.side(c), Fr.own(c)); take_kept(Some{G.Stack{dock, front, near}}, b, dir, f, item, B.tock_of(t), Fr.side(c), Fr.own(c))))
    case 1n++m Some{G.Lifter{+set, +kinds, +grain, +unit, +full}} _:
      stored_sim(c, G.take(Some{G.Lifter{set, kinds, grain, unit, full}}, b, dir, f, item, B.tock_of(t)), G.asleep(b), me, w, on, g, (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), b, at) :
        Kept(G.take(Some{G.Lifter{set, kinds, grain, unit, full}}, b, dir, f, item, B.tock_of(t)), S.kindm(_, Fr.side(c), Fr.own(c)), Fr.side(c), Fr.own(c)); take_kept(Some{G.Lifter{set, kinds, grain, unit, full}}, b, dir, f, item, B.tock_of(t), Fr.side(c), Fr.own(c))))
    case 1n++m Some{G.Fixed{}} _:
      stored_sim(c, G.take(Some{G.Fixed{}}, b, dir, f, item, B.tock_of(t)), G.asleep(b), me, w, on, g, (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), b, at) :
        Kept(G.take(Some{G.Fixed{}}, b, dir, f, item, B.tock_of(t)), S.kindm(_, Fr.side(c), Fr.own(c)), Fr.side(c), Fr.own(c)); take_kept(Some{G.Fixed{}}, b, dir, f, item, B.tock_of(t), Fr.side(c), Fr.own(c))))

def hand(+n: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +g: Good(c, w), h: F.Yes(Fr.refm(c, me, item))) ->
    Hands(n, c, t, me, G.cell_at(K.full(c, G.cells_of(w)), me), G.cell_at(G.cells_of(w), me), dir, f, item, w):
  hand.go(n, c, fit, t, me, dir, f, item, w, g, h, Fr.dec(K.onm(c, me)),
    +q => hand.at(n, c, fit, sh, t, me, G.part_at(Fr.parts(c), me), G.cell_at(G.cells_of(w), me), dir, f, item, w, g, K.gate_at(c, sh, me, q), q, {==}))
