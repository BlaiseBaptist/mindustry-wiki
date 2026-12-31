import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorMade.bend as D
import ./FloorRoom.bend as R
import ./FloorSums.bend as U
import ./FloorTake.bend as K
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# GenBlocks.hand, give and emit add the item handed over to the count of
# FloorMade, and no more; and a block that has an item to give still has it after
# another item was handed over.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def timed_me(+ps: +List<G.Part>, me: Maybe<&2, Nat>, +k: FF.Orb, +y: Yes(FF.all_timed(ps, k))) -> Yes(FF.timed(G.part_at(ps, me), k)):
  match me:
    case None{}:
      {==}
    case Some{+j}:
      FF.timed_at(ps, j, k, y)

def sink_goal(k: FF.Orb, +want: Nat, y: Yes(FF.timed(Some{G.Sink{want}}, k))) -> Yes(Nat.is_eq(want, D.goal(k))):
  match k:
    case FF.Orb{g, count, ticks, whole}:
      y

def after0(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, +z: G.Work, +v: G.Work, +w: G.Work, +a: Nat, +p: Yes(D.step(k, u, x, z, v, a)), +q: Yes(D.step(k, u, x, v, w, 0n))) -> Yes(D.step(k, u, x, z, w, a)):
  +sz = {D.sum(k, u, z, x) : Nat}
  +sv = {D.sum(k, u, v, x) : Nat}
  +sw = {D.sum(k, u, w, x) : Nat}
  +oz = {D.order(u, z) : Nat}
  +ov = {D.order(u, v) : Nat}
  +ow = {D.order(u, w) : Nat}
  R.and_i(Nat.is_le(sz, Nat.add(sw, a)), Nat.is_le(oz, ow),
    A.le_trans(sz, Nat.add(sv, a), Nat.add(sw, a), R.and_l(Nat.is_le(sz, Nat.add(sv, a)), Nat.is_le(oz, ov), p),
      U.by([sv, sw, a], U.P{U.V{0n}, U.V{2n}}, U.P{U.V{1n}, U.V{2n}}, U.V{0n}, U.P{U.V{1n}, U.O{}}, {==}, R.and_l(Nat.is_le(sv, Nat.add(sw, 0n)), Nat.is_le(ov, ow), q))),
    A.le_trans(oz, ov, ow, R.and_r(Nat.is_le(sz, Nat.add(sv, a)), Nat.is_le(oz, ov), p), R.and_r(Nat.is_le(sv, Nat.add(sw, 0n)), Nat.is_le(ov, ow), q)))

def flips_add(+k: FF.Orb, old: Maybe<&2, G.Cell>, +e: Bool, +n: Bool, +w: Bool, +s: Bool) -> Yes(D.adds(k, old, G.Flips{e, n, w, s}, 0n)):
  match old:
    case None{}:
      {==}
    case Some{d}:
      A.zero_le(Nat.add(D.mass(k, d), 0n))

def toggle_adds(+k: FF.Orb, +old: Maybe<&2, G.Cell>, f: B.Sides, d: Game.Rot) -> Yes(D.adds(k, old, G.toggle(f, d), 0n)):
  match f d:
    case B.Sides{+e, +n, +w, +s} Game.East{}:
      flips_add(k, old, Bool.not(e), n, w, s)
    case B.Sides{+e, +n, +w, +s} Game.North{}:
      flips_add(k, old, e, Bool.not(n), w, s)
    case B.Sides{+e, +n, +w, +s} Game.West{}:
      flips_add(k, old, e, n, Bool.not(w), s)
    case B.Sides{+e, +n, +w, +s} Game.South{}:
      flips_add(k, old, e, n, w, Bool.not(s))

def flip_step(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, +me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: G.Work) -> Yes(D.step(k, u, x, G.flip(me, p, f, w), w, 0n)):
  match p:
    case B.Go{turn, Some{+d}}:
      D.stored_step(k, u, x, Some{G.toggle(f, d)}, False{}, me, w, 0n, toggle_adds(k, G.cell_at(G.cells_of(w), me), f, d), {==})
    case B.Go{turn, None{}}:
      D.small(k, u, x, w, 0n)
    case B.Stay{}:
      D.small(k, u, x, w, 0n)

# part and cell are those at me.
def hand_step(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, +tm: Yes(FF.all_timed(D.parts_of(u), k)), fuel: Nat, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work,
  +e1: {G.part_at(D.parts_of(u), me) == part : Maybe<&2, G.Part>}, +e2: {G.cell_at(G.cells_of(w), me) == cell : Maybe<&2, G.Cell>}) ->
    Yes(D.step(k, u, x, G.hand(fuel, D.parts_of(u), t, me, part, cell, dir, f, item, w), w, D.wt(k, item))):
  match fuel:
    case 0n:
      D.lost(k, u, x, w, D.wt(k, item))
    case 1n++p:
      match part:
        case Some{G.Gate{+kind, +set, +near}}:
          match cell:
            case Some{G.Flips{+e, +n, +w2, +s2}}:
              +parts = {D.parts_of(u) : +List<G.Part>}
              +cs = {G.cells_of(w) : +List<G.Cell>}
              +on = {B.onward(me, kind, f) : B.From}
              +pick = {B.plan(kind, G.straight(kind, set, item), dir,
                G.accepts(p, parts, cs, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(cs, B.pick4(near, dir)), dir, on, item),
                G.accepts(p, parts, cs, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cs, B.pick4(near, B.right(dir))), B.right(dir), on, item),
                G.accepts(p, parts, cs, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cs, B.pick4(near, B.left(dir))), B.left(dir), on, item),
                B.Sides{e, n, w2, s2}) : B.Pick}
              +v = {G.flip(me, pick, B.Sides{e, n, w2, s2}, w) : G.Work}
              +to = {B.target(near, pick) : Maybe<&2, Nat>}
              after0(k, u, x, G.hand(p, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(v), to), B.heading(pick, dir), on, item, v), v, w, D.wt(k, item),
                hand_step(k, u, x, tm, p, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(v), to), B.heading(pick, dir), on, item, v, {==}, {==}),
                flip_step(k, u, x, me, pick, B.Sides{e, n, w2, s2}, w))
            case None{}:
              D.lost(k, u, x, w, D.wt(k, item))
            case Some{G.Belt{+load, +low, +nap}}:
              D.lost(k, u, x, w, D.wt(k, item))
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              D.lost(k, u, x, w, D.wt(k, item))
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              D.lost(k, u, x, w, D.wt(k, item))
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              D.lost(k, u, x, w, D.wt(k, item))
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              D.lost(k, u, x, w, D.wt(k, item))
            case Some{G.Lift{+tm, +ls, +pp}}:
              D.lost(k, u, x, w, D.wt(k, item))
            case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
              D.lost(k, u, x, w, D.wt(k, item))
            case Some{G.Still{}}:
              D.lost(k, u, x, w, D.wt(k, item))
        case Some{G.Sink{+want}}:
          D.ship_step(k, u, x, item, want, w, sink_goal(k, want, (%e1 : Yes(FF.timed(_, k)); timed_me(D.parts_of(u), me, k, tm))))
        case None{}:
          +got = {G.take(None{}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          D.stored_step(k, u, x, got, G.asleep(cell), me, w, D.wt(k, item),
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(D.all_add(k, _, got, D.wt(k, item))); K.take_adds(k, None{}, cell, dir, f, item, B.tock_of(t))),
            (%Equal.sym(Maybe<&2, G.Part>, G.part_at(D.parts_of(u), me), None{}, e1) : Yes(D.hush(_, got, G.asleep(cell))); K.take_hush(None{}, cell, dir, f, item, B.tock_of(t))))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          +got = {G.take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          D.stored_step(k, u, x, got, G.asleep(cell), me, w, D.wt(k, item),
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(D.all_add(k, _, got, D.wt(k, item))); K.take_adds(k, Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t))),
            (%Equal.sym(Maybe<&2, G.Part>, G.part_at(D.parts_of(u), me), Some{G.Track{sp, ar, ro, fr, al}}, e1) : Yes(D.hush(_, got, G.asleep(cell))); K.take_hush(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t))))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          +got = {G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          D.stored_step(k, u, x, got, G.asleep(cell), me, w, D.wt(k, item),
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(D.all_add(k, _, got, D.wt(k, item))); K.take_adds(k, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t))),
            (%Equal.sym(Maybe<&2, G.Part>, G.part_at(D.parts_of(u), me), Some{G.Oven{pw, lt, gn, fu, nr}}, e1) : Yes(D.hush(_, got, G.asleep(cell))); K.take_hush(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t))))
        case Some{G.Hub{+nr}}:
          +got = {G.take(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          D.stored_step(k, u, x, got, G.asleep(cell), me, w, D.wt(k, item),
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(D.all_add(k, _, got, D.wt(k, item))); K.take_adds(k, Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t))),
            (%Equal.sym(Maybe<&2, G.Part>, G.part_at(D.parts_of(u), me), Some{G.Hub{nr}}, e1) : Yes(D.hush(_, got, G.asleep(cell))); K.take_hush(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t))))
        case Some{G.Cross{+nr}}:
          +got = {G.take(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          D.stored_step(k, u, x, got, G.asleep(cell), me, w, D.wt(k, item),
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(D.all_add(k, _, got, D.wt(k, item))); K.take_adds(k, Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t))),
            (%Equal.sym(Maybe<&2, G.Part>, G.part_at(D.parts_of(u), me), Some{G.Cross{nr}}, e1) : Yes(D.hush(_, got, G.asleep(cell))); K.take_hush(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t))))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          +got = {G.take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          D.stored_step(k, u, x, got, G.asleep(cell), me, w, D.wt(k, item),
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(D.all_add(k, _, got, D.wt(k, item))); K.take_adds(k, Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t))),
            (%Equal.sym(Maybe<&2, G.Part>, G.part_at(D.parts_of(u), me), Some{G.Span{ph, pw, tt, op, nr}}, e1) : Yes(D.hush(_, got, G.asleep(cell))); K.take_hush(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t))))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          +got = {G.take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          D.stored_step(k, u, x, got, G.asleep(cell), me, w, D.wt(k, item),
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(D.all_add(k, _, got, D.wt(k, item))); K.take_adds(k, Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t))),
            (%Equal.sym(Maybe<&2, G.Part>, G.part_at(D.parts_of(u), me), Some{G.Lifter{it, ks, gr, un, fu}}, e1) : Yes(D.hush(_, got, G.asleep(cell))); K.take_hush(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t))))
        case Some{G.Stack{+dk, +fr, +nr}}:
          +got = {G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          D.stored_step(k, u, x, got, G.asleep(cell), me, w, D.wt(k, item),
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(D.all_add(k, _, got, D.wt(k, item))); K.take_adds(k, Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t))),
            (%Equal.sym(Maybe<&2, G.Part>, G.part_at(D.parts_of(u), me), Some{G.Stack{dk, fr, nr}}, e1) : Yes(D.hush(_, got, G.asleep(cell))); K.take_hush(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t))))
        case Some{G.Fixed{}}:
          +got = {G.take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          D.stored_step(k, u, x, got, G.asleep(cell), me, w, D.wt(k, item),
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(D.all_add(k, _, got, D.wt(k, item))); K.take_adds(k, Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t))),
            (%Equal.sym(Maybe<&2, G.Part>, G.part_at(D.parts_of(u), me), Some{G.Fixed{}}, e1) : Yes(D.hush(_, got, G.asleep(cell))); K.take_hush(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t))))

def to_step(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, +tm: Yes(FF.all_timed(D.parts_of(u), k)), +t: B.Tick, +to: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) ->
    Yes(D.step(k, u, x, G.hand(3n, D.parts_of(u), t, Some{to}, List.get(&2, G.Part, D.parts_of(u), to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w), w, D.wt(k, item))):
  hand_step(k, u, x, tm, 3n, t, Some{to}, List.get(&2, G.Part, D.parts_of(u), to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w, {==}, {==})

def gone(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, got: Maybe<&2, G.Work>, +w: G.Work, +a: Nat) -> Bool:
  match got:
    case None{}:
      True{}
    case Some{v}:
      D.step(k, u, x, v, w, a)

def sent_step(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, +tm: Yes(FF.all_timed(D.parts_of(u), k)), yes: Bool, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) -> Yes(gone(k, u, x, G.sent(yes, D.parts_of(u), t, to, dir, f, item, w), w, D.wt(k, item))):
  match yes:
    case True{}:
      hand_step(k, u, x, tm, 3n, t, to, G.part_at(D.parts_of(u), to), G.cell_at(G.cells_of(w), to), dir, f, item, w, {==}, {==})
    case False{}:
      {==}

def give_step(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, +tm: Yes(FF.all_timed(D.parts_of(u), k)), +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) -> Yes(gone(k, u, x, G.give(D.parts_of(u), t, to, dir, f, item, w), w, D.wt(k, item))):
  sent_step(k, u, x, tm, G.accepts(3n, D.parts_of(u), G.cells_of(w), to, G.part_at(D.parts_of(u), to), G.cell_at(G.cells_of(w), to), dir, f, item), t, to, dir, f, item, w)

def ripe_step(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, +tm: Yes(FF.all_timed(D.parts_of(u), k)), ripe: Bool, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) -> Yes(gone(k, u, x, G.ripe_give(ripe, D.parts_of(u), t, to, dir, f, item, w), w, D.wt(k, item))):
  match ripe:
    case True{}:
      give_step(k, u, x, tm, t, to, dir, f, item, w)
    case False{}:
      {==}

def off_to(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, got: Maybe<&2, G.Sent>, +w: G.Work) -> Bool:
  match got:
    case None{}:
      True{}
    case Some{G.Sent{turn, item, v}}:
      D.step(k, u, x, v, w, D.wt(k, item))

def emit_step(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, +tm: Yes(FF.all_timed(D.parts_of(u), k)), got: Maybe<&2, G.Found>, +t: B.Tick, +f: B.From, +w: G.Work) -> Yes(off_to(k, u, x, G.emit(got, D.parts_of(u), t, f, w), w)):
  match got:
    case None{}:
      {==}
    case Some{G.Found{n, +to, +dir, +item}}:
      to_step(k, u, x, tm, t, to, dir, f, item, w)

def unload_step(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, +tm: Yes(FF.all_timed(D.parts_of(u), k)), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: G.Offer, +w: G.Work) -> Yes(off_to(k, u, x, G.unload(D.parts_of(u), t, me, near, turn, o, w), w)):
  emit_step(k, u, x, tm, G.scan(near, turn, D.parts_of(u), G.cells_of(w), B.plain(me), o), t, B.plain(me), w)

# ---- What a block has to give stays ----

def has_last(last: Maybe<&2, Nat>, +n: Nat, +g: Nat) -> Bool:
  Bool.and(G.is_item(last, g), G.needed(n))

# A machine or a plastanium conveyor with some of the item g.
def offers(c: G.Cell, +g: Nat) -> Bool:
  match c:
    case G.Craft{m, held, p, turn}:
      G.needed(G.nth0(held, g))
    case G.Tray{last, n, full, cool, warm, turn}:
      has_last(last, n, g)
    case o:
      False{}

def offers_at(c: Maybe<&2, G.Cell>, +g: Nat) -> Bool:
  match c:
    case None{}:
      False{}
    case Some{d}:
      offers(d, g)

def stays(old: Maybe<&2, G.Cell>, got: Maybe<&2, G.Cell>, +g: Nat) -> Bool:
  match got:
    case None{}:
      True{}
    case Some{c}:
      Bool.or(Bool.not(offers_at(old, g)), offers(c, g))

def still_there(old: Bool, now: Bool, y: Yes(old), z: Yes(Bool.or(Bool.not(old), now))) -> Yes(now):
  match old:
    case True{}:
      z
    case False{}:
      Empty.absurd(Yes(now), M.clash(y))

def set_stays(cs: +List<G.Cell>, i: Nat, j: Nat, +c: G.Cell, +g: Nat, y: Yes(offers_at(List.get(&2, G.Cell, cs, j), g)), z: Yes(stays(List.get(&2, G.Cell, cs, i), Some{c}, g))) -> Yes(offers_at(List.get(&2, G.Cell, List.set(&2, G.Cell, cs, i, c), j), g)):
  match cs i j:
    case Nil{} i j:
      y
    case Con{+d, r} 0n 0n:
      still_there(offers(d, g), offers(c, g), y, z)
    case Con{d, r} 0n 1n+q:
      y
    case Con{d, r} 1n+p 0n:
      y
    case Con{d, r} 1n+p 1n+q:
      set_stays(r, p, q, c, g, y, z)

def lose_stays(w: G.Work, +j: Nat, +g: Nat, y: Yes(offers_at(List.get(&2, G.Cell, G.cells_of(w), j), g))) -> Yes(offers_at(List.get(&2, G.Cell, G.cells_of(G.lose(w)), j), g)):
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      y

def put_stays(+i: Nat, +c: G.Cell, +woke: Bool, w: G.Work, +j: Nat, +g: Nat, y: Yes(offers_at(List.get(&2, G.Cell, G.cells_of(w), j), g)), z: Yes(stays(List.get(&2, G.Cell, G.cells_of(w), i), Some{c}, g))) -> Yes(offers_at(List.get(&2, G.Cell, G.cells_of(G.put(i, c, woke, w)), j), g)):
  match w:
    case G.Work{+cells, done, todo, sold, wrong, lost}:
      set_stays(cells, i, j, c, g, y, z)

def stored_stays(got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work, +j: Nat, +g: Nat, y: Yes(offers_at(List.get(&2, G.Cell, G.cells_of(w), j), g)), z: Yes(stays(G.cell_at(G.cells_of(w), me), got, g))) -> Yes(offers_at(List.get(&2, G.Cell, G.cells_of(G.stored(got, woke, me, w)), j), g)):
  match got me:
    case None{} me:
      lose_stays(w, j, g, y)
    case Some{c} None{}:
      lose_stays(w, j, g, y)
    case Some{+c} Some{+i}:
      put_stays(i, c, woke, w, j, g, y, z)

def ship_stays(yes: Bool, w: G.Work, +j: Nat, +g: Nat, y: Yes(offers_at(List.get(&2, G.Cell, G.cells_of(w), j), g))) -> Yes(offers_at(List.get(&2, G.Cell, G.cells_of(G.ship(yes, w)), j), g)):
  match yes w:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      y

# A cell that has nothing of its own to give may change as it likes.
def none_stays(got: Maybe<&2, G.Cell>, +old: Maybe<&2, G.Cell>, +g: Nat, e: Yes(Bool.not(offers_at(old, g)))) -> Yes(stays(old, got, g)):
  match got:
    case None{}:
      {==}
    case Some{c}:
      T.or_l(Bool.not(offers_at(old, g)), offers(c, g), e)

def more_needed(h: +List<Nat>, i: Nat, g: Nat, y: Yes(G.needed(G.nth0(h, g)))) -> Yes(G.needed(G.nth0(G.more_at(h, i), g))):
  match h i g:
    case Nil{} i g:
      y
    case Con{x, r} 0n 0n:
      {==}
    case Con{x, r} 0n 1n+q:
      y
    case Con{x, r} 1n+p 0n:
      y
    case Con{x, r} 1n+p 1n+q:
      more_needed(r, p, q, y)

def imp(a: Bool, b: Bool, f: Yes(a) -> Yes(b)) -> Yes(Bool.or(Bool.not(a), b)):
  match a:
    case True{}:
      f({==})
    case False{}:
      {==}

def guard_stays(ok: Bool, +old: Maybe<&2, G.Cell>, +c: G.Cell, +g: Nat, y: Yes(stays(old, Some{c}, g))) -> Yes(stays(old, G.guard(ok, c), g)):
  match ok:
    case True{}:
      y
    case False{}:
      {==}

def last_stays(last: Maybe<&2, Nat>, n: Nat, +item: Nat, +g: Nat, h: Yes(Bool.or(Nat.is_eq(n, 0n), G.is_item(last, item))), y: Yes(has_last(last, n, g))) -> Yes(has_last(Some{item}, 1n+n, g)):
  match last n:
    case None{} n:
      Empty.absurd(Yes(has_last(Some{item}, 1n+n, g)), M.clash(y))
    case Some{+i} 0n:
      Empty.absurd(Yes(has_last(Some{item}, 1n, g)), M.clash(R.and_r(Nat.is_eq(i, g), False{}, y)))
    case Some{+i} 1n+p:
      %A.eq_of_is_eq(i, item, h) : Yes(Bool.and(Nat.is_eq(_, g), True{}))
      y

def tray_stays(a: Bool, b: Bool, same: Bool, d: Bool, +last: Maybe<&2, Nat>, +item: Nat, +n: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +g: Nat, f: Yes(same) -> Yes(Bool.or(Nat.is_eq(n, 0n), G.is_item(last, item)))) ->
    Yes(stays(Some{G.Tray{last, n, full, cool, warm, turn}}, G.tray_in(Bool.and(a, Bool.and(b, Bool.and(same, d))), item, n, cool, warm, turn), g)):
  match a b same d:
    case False{} b same d:
      {==}
    case True{} False{} same d:
      {==}
    case True{} True{} False{} d:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} True{} True{}:
      imp(has_last(last, n, g), has_last(Some{item}, 1n+n, g), y => last_stays(last, n, item, g, f({==}), y))

def take_stays(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +g: Nat) -> Yes(stays(cell, G.take(part, cell, dir, f, item, tock), g)):
  match part:
    case Some{G.Oven{powered, late, gain, full, near}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          guard_stays(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(m))), Some{G.Craft{m, held, p, turn}}, G.Craft{m, G.more_at(held, item), p, turn}, g,
            imp(G.needed(G.nth0(held, g)), G.needed(G.nth0(G.more_at(held, item), g)), y => more_needed(held, item, g, y)))
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Stack{+dock, +front, near}}:
      match cell:
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          tray_stays(B.loads(dock), Nat.is_eq(warm, 0n), Bool.or(Nat.is_eq(n, 0n), G.is_item(last, item)), Bool.and(Nat.is_lt(n, 10n), Bool.not(B.is_place(front, B.index_of(f)))), last, item, n, full, cool, warm, turn, g, z => z)
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case None{}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          {==}
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          {==}
        case None{}:
          none_stays(G.take(None{}, None{}, dir, f, item, tock), None{}, g, {==})
        case Some{G.Belt{+load, +low, +nap}}:
          none_stays(G.take(None{}, Some{G.Belt{load, low, nap}}, dir, f, item, tock), Some{G.Belt{load, low, nap}}, g, {==})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          none_stays(G.take(None{}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Held{it, fr, gt, ag, ts}}, g, {==})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          none_stays(G.take(None{}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Lanes{sn, e1, n1, w1, s1}}, g, {==})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          none_stays(G.take(None{}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Stock{hd, tk, tn, bf, ct, hh}}, g, {==})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          none_stays(G.take(None{}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Flips{e1, n1, w1, s1}}, g, {==})
        case Some{G.Lift{+tm, +ls, +pp}}:
          none_stays(G.take(None{}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Lift{tm, ls, pp}}, g, {==})
        case Some{G.Still{}}:
          none_stays(G.take(None{}, Some{G.Still{}}, dir, f, item, tock), Some{G.Still{}}, g, {==})
    case Some{G.Track{+qsp, +qar, +qro, +qfr, +qal}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          {==}
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          {==}
        case None{}:
          none_stays(G.take(Some{G.Track{qsp, qar, qro, qfr, qal}}, None{}, dir, f, item, tock), None{}, g, {==})
        case Some{G.Belt{+load, +low, +nap}}:
          none_stays(G.take(Some{G.Track{qsp, qar, qro, qfr, qal}}, Some{G.Belt{load, low, nap}}, dir, f, item, tock), Some{G.Belt{load, low, nap}}, g, {==})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          none_stays(G.take(Some{G.Track{qsp, qar, qro, qfr, qal}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Held{it, fr, gt, ag, ts}}, g, {==})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Track{qsp, qar, qro, qfr, qal}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Lanes{sn, e1, n1, w1, s1}}, g, {==})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          none_stays(G.take(Some{G.Track{qsp, qar, qro, qfr, qal}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Stock{hd, tk, tn, bf, ct, hh}}, g, {==})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Track{qsp, qar, qro, qfr, qal}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Flips{e1, n1, w1, s1}}, g, {==})
        case Some{G.Lift{+tm, +ls, +pp}}:
          none_stays(G.take(Some{G.Track{qsp, qar, qro, qfr, qal}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Lift{tm, ls, pp}}, g, {==})
        case Some{G.Still{}}:
          none_stays(G.take(Some{G.Track{qsp, qar, qro, qfr, qal}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Still{}}, g, {==})
    case Some{G.Hub{+qnr}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          {==}
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          {==}
        case None{}:
          none_stays(G.take(Some{G.Hub{qnr}}, None{}, dir, f, item, tock), None{}, g, {==})
        case Some{G.Belt{+load, +low, +nap}}:
          none_stays(G.take(Some{G.Hub{qnr}}, Some{G.Belt{load, low, nap}}, dir, f, item, tock), Some{G.Belt{load, low, nap}}, g, {==})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          none_stays(G.take(Some{G.Hub{qnr}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Held{it, fr, gt, ag, ts}}, g, {==})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Hub{qnr}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Lanes{sn, e1, n1, w1, s1}}, g, {==})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          none_stays(G.take(Some{G.Hub{qnr}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Stock{hd, tk, tn, bf, ct, hh}}, g, {==})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Hub{qnr}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Flips{e1, n1, w1, s1}}, g, {==})
        case Some{G.Lift{+tm, +ls, +pp}}:
          none_stays(G.take(Some{G.Hub{qnr}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Lift{tm, ls, pp}}, g, {==})
        case Some{G.Still{}}:
          none_stays(G.take(Some{G.Hub{qnr}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Still{}}, g, {==})
    case Some{G.Cross{+qnr}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          {==}
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          {==}
        case None{}:
          none_stays(G.take(Some{G.Cross{qnr}}, None{}, dir, f, item, tock), None{}, g, {==})
        case Some{G.Belt{+load, +low, +nap}}:
          none_stays(G.take(Some{G.Cross{qnr}}, Some{G.Belt{load, low, nap}}, dir, f, item, tock), Some{G.Belt{load, low, nap}}, g, {==})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          none_stays(G.take(Some{G.Cross{qnr}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Held{it, fr, gt, ag, ts}}, g, {==})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Cross{qnr}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Lanes{sn, e1, n1, w1, s1}}, g, {==})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          none_stays(G.take(Some{G.Cross{qnr}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Stock{hd, tk, tn, bf, ct, hh}}, g, {==})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Cross{qnr}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Flips{e1, n1, w1, s1}}, g, {==})
        case Some{G.Lift{+tm, +ls, +pp}}:
          none_stays(G.take(Some{G.Cross{qnr}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Lift{tm, ls, pp}}, g, {==})
        case Some{G.Still{}}:
          none_stays(G.take(Some{G.Cross{qnr}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Still{}}, g, {==})
    case Some{G.Span{+qph, +qpw, +qtt, +qop, +qnr}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          {==}
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          {==}
        case None{}:
          none_stays(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, None{}, dir, f, item, tock), None{}, g, {==})
        case Some{G.Belt{+load, +low, +nap}}:
          none_stays(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Belt{load, low, nap}}, dir, f, item, tock), Some{G.Belt{load, low, nap}}, g, {==})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          none_stays(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Held{it, fr, gt, ag, ts}}, g, {==})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Lanes{sn, e1, n1, w1, s1}}, g, {==})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          none_stays(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Stock{hd, tk, tn, bf, ct, hh}}, g, {==})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Flips{e1, n1, w1, s1}}, g, {==})
        case Some{G.Lift{+tm, +ls, +pp}}:
          none_stays(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Lift{tm, ls, pp}}, g, {==})
        case Some{G.Still{}}:
          none_stays(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Still{}}, g, {==})
    case Some{G.Gate{+qkd, +qit, +qnr}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          {==}
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          {==}
        case None{}:
          none_stays(G.take(Some{G.Gate{qkd, qit, qnr}}, None{}, dir, f, item, tock), None{}, g, {==})
        case Some{G.Belt{+load, +low, +nap}}:
          none_stays(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Belt{load, low, nap}}, dir, f, item, tock), Some{G.Belt{load, low, nap}}, g, {==})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          none_stays(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Held{it, fr, gt, ag, ts}}, g, {==})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Lanes{sn, e1, n1, w1, s1}}, g, {==})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          none_stays(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Stock{hd, tk, tn, bf, ct, hh}}, g, {==})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Flips{e1, n1, w1, s1}}, g, {==})
        case Some{G.Lift{+tm, +ls, +pp}}:
          none_stays(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Lift{tm, ls, pp}}, g, {==})
        case Some{G.Still{}}:
          none_stays(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Still{}}, g, {==})
    case Some{G.Lifter{+qit, +qks, +qgr, +qun, +qfu}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          {==}
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          {==}
        case None{}:
          none_stays(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, None{}, dir, f, item, tock), None{}, g, {==})
        case Some{G.Belt{+load, +low, +nap}}:
          none_stays(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Belt{load, low, nap}}, dir, f, item, tock), Some{G.Belt{load, low, nap}}, g, {==})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          none_stays(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Held{it, fr, gt, ag, ts}}, g, {==})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Lanes{sn, e1, n1, w1, s1}}, g, {==})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          none_stays(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Stock{hd, tk, tn, bf, ct, hh}}, g, {==})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Flips{e1, n1, w1, s1}}, g, {==})
        case Some{G.Lift{+tm, +ls, +pp}}:
          none_stays(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Lift{tm, ls, pp}}, g, {==})
        case Some{G.Still{}}:
          none_stays(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Still{}}, g, {==})
    case Some{G.Sink{+qgl}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          {==}
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          {==}
        case None{}:
          none_stays(G.take(Some{G.Sink{qgl}}, None{}, dir, f, item, tock), None{}, g, {==})
        case Some{G.Belt{+load, +low, +nap}}:
          none_stays(G.take(Some{G.Sink{qgl}}, Some{G.Belt{load, low, nap}}, dir, f, item, tock), Some{G.Belt{load, low, nap}}, g, {==})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          none_stays(G.take(Some{G.Sink{qgl}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Held{it, fr, gt, ag, ts}}, g, {==})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Sink{qgl}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Lanes{sn, e1, n1, w1, s1}}, g, {==})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          none_stays(G.take(Some{G.Sink{qgl}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Stock{hd, tk, tn, bf, ct, hh}}, g, {==})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Sink{qgl}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Flips{e1, n1, w1, s1}}, g, {==})
        case Some{G.Lift{+tm, +ls, +pp}}:
          none_stays(G.take(Some{G.Sink{qgl}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Lift{tm, ls, pp}}, g, {==})
        case Some{G.Still{}}:
          none_stays(G.take(Some{G.Sink{qgl}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Still{}}, g, {==})
    case Some{G.Fixed{}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          {==}
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          {==}
        case None{}:
          none_stays(G.take(Some{G.Fixed{}}, None{}, dir, f, item, tock), None{}, g, {==})
        case Some{G.Belt{+load, +low, +nap}}:
          none_stays(G.take(Some{G.Fixed{}}, Some{G.Belt{load, low, nap}}, dir, f, item, tock), Some{G.Belt{load, low, nap}}, g, {==})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          none_stays(G.take(Some{G.Fixed{}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Held{it, fr, gt, ag, ts}}, g, {==})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Fixed{}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Lanes{sn, e1, n1, w1, s1}}, g, {==})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          none_stays(G.take(Some{G.Fixed{}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Stock{hd, tk, tn, bf, ct, hh}}, g, {==})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          none_stays(G.take(Some{G.Fixed{}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Flips{e1, n1, w1, s1}}, g, {==})
        case Some{G.Lift{+tm, +ls, +pp}}:
          none_stays(G.take(Some{G.Fixed{}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Lift{tm, ls, pp}}, g, {==})
        case Some{G.Still{}}:
          none_stays(G.take(Some{G.Fixed{}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Still{}}, g, {==})

def flips_stay(old: Maybe<&2, G.Cell>, +c: G.Cell, +g: Nat, +e: Bool, +n: Bool, +w: Bool, +s: Bool, y: {old == Some{G.Flips{e, n, w, s}} : Maybe<&2, G.Cell>}) -> Yes(stays(old, Some{c}, g)):
  %Equal.sym(Maybe<&2, G.Cell>, old, Some{G.Flips{e, n, w, s}}, y) : Yes(stays(_, Some{c}, g))
  {==}

def flip_stays(+me: Maybe<&2, Nat>, p: B.Pick, +e: Bool, +n: Bool, +w2: Bool, +s2: Bool, +w: G.Work, +j: Nat, +g: Nat, +y: Yes(offers_at(List.get(&2, G.Cell, G.cells_of(w), j), g)),
  +z: {G.cell_at(G.cells_of(w), me) == Some{G.Flips{e, n, w2, s2}} : Maybe<&2, G.Cell>}) -> Yes(offers_at(List.get(&2, G.Cell, G.cells_of(G.flip(me, p, B.Sides{e, n, w2, s2}, w)), j), g)):
  match p:
    case B.Go{turn, Some{+d}}:
      stored_stays(Some{G.toggle(B.Sides{e, n, w2, s2}, d)}, False{}, me, w, j, g, y, flips_stay(G.cell_at(G.cells_of(w), me), G.toggle(B.Sides{e, n, w2, s2}, d), g, e, n, w2, s2, z))
    case B.Go{turn, None{}}:
      y
    case B.Stay{}:
      y

def hand_stays(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +j: Nat, +g: Nat,
  +y: Yes(offers_at(List.get(&2, G.Cell, G.cells_of(w), j), g)), +e2: {G.cell_at(G.cells_of(w), me) == cell : Maybe<&2, G.Cell>}) ->
    Yes(offers_at(List.get(&2, G.Cell, G.cells_of(G.hand(fuel, parts, t, me, part, cell, dir, f, item, w)), j), g)):
  match fuel:
    case 0n:
      lose_stays(w, j, g, y)
    case 1n++p:
      match part:
        case Some{G.Gate{+kind, +set, +near}}:
          match cell:
            case Some{G.Flips{+e, +n, +w2, +s2}}:
              +cs = {G.cells_of(w) : +List<G.Cell>}
              +on = {B.onward(me, kind, f) : B.From}
              +pick = {B.plan(kind, G.straight(kind, set, item), dir,
                G.accepts(p, parts, cs, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(cs, B.pick4(near, dir)), dir, on, item),
                G.accepts(p, parts, cs, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cs, B.pick4(near, B.right(dir))), B.right(dir), on, item),
                G.accepts(p, parts, cs, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cs, B.pick4(near, B.left(dir))), B.left(dir), on, item),
                B.Sides{e, n, w2, s2}) : B.Pick}
              +v = {G.flip(me, pick, B.Sides{e, n, w2, s2}, w) : G.Work}
              +to = {B.target(near, pick) : Maybe<&2, Nat>}
              hand_stays(p, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(v), to), B.heading(pick, dir), on, item, v, j, g, flip_stays(me, pick, e, n, w2, s2, w, j, g, y, e2), {==})
            case None{}:
              lose_stays(w, j, g, y)
            case Some{G.Belt{+load, +low, +nap}}:
              lose_stays(w, j, g, y)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              lose_stays(w, j, g, y)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              lose_stays(w, j, g, y)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              lose_stays(w, j, g, y)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              lose_stays(w, j, g, y)
            case Some{G.Lift{+tm, +ls, +pp}}:
              lose_stays(w, j, g, y)
            case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
              lose_stays(w, j, g, y)
            case Some{G.Still{}}:
              lose_stays(w, j, g, y)
        case Some{G.Sink{+want}}:
          ship_stays(Nat.is_eq(item, want), w, j, g, y)
        case None{}:
          +got = {G.take(None{}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          stored_stays(got, G.asleep(cell), me, w, j, g, y,
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(stays(_, got, g)); take_stays(None{}, cell, dir, f, item, B.tock_of(t), g)))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          +got = {G.take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          stored_stays(got, G.asleep(cell), me, w, j, g, y,
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(stays(_, got, g)); take_stays(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t), g)))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          +got = {G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          stored_stays(got, G.asleep(cell), me, w, j, g, y,
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(stays(_, got, g)); take_stays(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t), g)))
        case Some{G.Hub{+nr}}:
          +got = {G.take(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          stored_stays(got, G.asleep(cell), me, w, j, g, y,
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(stays(_, got, g)); take_stays(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t), g)))
        case Some{G.Cross{+nr}}:
          +got = {G.take(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          stored_stays(got, G.asleep(cell), me, w, j, g, y,
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(stays(_, got, g)); take_stays(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t), g)))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          +got = {G.take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          stored_stays(got, G.asleep(cell), me, w, j, g, y,
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(stays(_, got, g)); take_stays(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t), g)))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          +got = {G.take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          stored_stays(got, G.asleep(cell), me, w, j, g, y,
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(stays(_, got, g)); take_stays(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t), g)))
        case Some{G.Stack{+dk, +fr, +nr}}:
          +got = {G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          stored_stays(got, G.asleep(cell), me, w, j, g, y,
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(stays(_, got, g)); take_stays(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t), g)))
        case Some{G.Fixed{}}:
          +got = {G.take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)) : Maybe<&2, G.Cell>}
          stored_stays(got, G.asleep(cell), me, w, j, g, y,
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), me), cell, e2) : Yes(stays(_, got, g)); take_stays(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t), g)))

def gone_stays(got: Maybe<&2, G.Work>, +j: Nat, +g: Nat) -> Bool:
  match got:
    case None{}:
      True{}
    case Some{v}:
      offers_at(List.get(&2, G.Cell, G.cells_of(v), j), g)

def sent_stays(yes: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +j: Nat, +g: Nat, +y: Yes(offers_at(List.get(&2, G.Cell, G.cells_of(w), j), g))) -> Yes(gone_stays(G.sent(yes, parts, t, to, dir, f, item, w), j, g)):
  match yes:
    case True{}:
      hand_stays(3n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item, w, j, g, y, {==})
    case False{}:
      {==}

def give_stays(+parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +j: Nat, +g: Nat, +y: Yes(offers_at(List.get(&2, G.Cell, G.cells_of(w), j), g))) -> Yes(gone_stays(G.give(parts, t, to, dir, f, item, w), j, g)):
  sent_stays(G.accepts(3n, parts, G.cells_of(w), to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, j, g, y)
