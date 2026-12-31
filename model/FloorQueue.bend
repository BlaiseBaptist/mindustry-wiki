import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorSums.bend as U
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# WHO IS STILL TO COME. One block's update leaves the list of those done as it was,
# and to those still to come it only adds belts, at the end: those it woke up.
# A fault (bad) stays one. The walk through all updates is that of FloorFine.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def is_rail(p: Maybe<&2, G.Part>) -> Bool:
  match p:
    case Some{G.Track{speed, armored, rot, front, aligned}}:
      True{}
    case o:
      False{}

def rails(js: +List<Nat>, +parts: +List<G.Part>) -> Bool:
  match js:
    case Nil{}:
      True{}
    case Con{j, r}:
      Bool.and(is_rail(List.get(&2, G.Part, parts, j)), rails(r, parts))

# js begins with old, and only belts follow.
def grown(old: +List<Nat>, js: +List<Nat>, +parts: +List<G.Part>) -> Bool:
  match old js:
    case Nil{} js:
      rails(js, parts)
    case Con{a, r} Con{b, s}:
      Bool.and(Nat.is_eq(a, b), grown(r, s, parts))
    case Con{a, r} Nil{}:
      False{}

def same(xs: +List<Nat>, ys: +List<Nat>) -> Bool:
  match xs ys:
    case Nil{} Nil{}:
      True{}
    case Con{a, r} Con{b, s}:
      Bool.and(Nat.is_eq(a, b), same(r, s))
    case _ _:
      False{}

type Queue is Data:
  Queue{done: +List<Nat>, todo: +List<Nat>, parts: +List<G.Part>, bad: Bool}

def stays(bad: Bool, b: Bool) -> Bool:
  match bad:
    case True{}:
      b
    case False{}:
      True{}

def line(w: G.Work, k: Queue) -> Bool:
  match w k:
    case G.Work{cells, done, todo, sold, wrong, lost} Queue{old, js, parts, bad}:
      Bool.and(Bool.and(same(old, done), grown(js, todo, parts)), stays(bad, Bool.or(lost, wrong)))

def Fit(+w: G.Work, +k: Queue) -> Data:
  Yes(line(w, k))

def parts_in(k: Queue) -> +List<G.Part>:
  match k:
    case Queue{old, js, parts, bad}:
      parts

def fits(+i: Maybe<&2, Nat>, c: G.Cell, +k: Queue) -> Bool:
  True{}

def fits_at(+i: Maybe<&2, Nat>, c: Maybe<&2, G.Cell>, +k: Queue) -> Bool:
  True{}

def okay(+i: Maybe<&2, Nat>, +k: Queue) -> Yes(True{}):
  {==}

def seen_at(+cs: +List<G.Cell>, +j: Nat, +k: Queue, +y: Yes(True{})) -> Yes(True{}):
  {==}

def rails_more(js: +List<Nat>, +i: Nat, +parts: +List<G.Part>, +y: Yes(rails(js, parts)), +r: Yes(is_rail(List.get(&2, G.Part, parts, i)))) -> Yes(rails(List.append(&2, Nat, js, [i]), parts)):
  match js:
    case Nil{}:
      R.and_i(is_rail(List.get(&2, G.Part, parts, i)), True{}, r, {==})
    case Con{+j, +q}:
      R.and_i(is_rail(List.get(&2, G.Part, parts, j)), rails(List.append(&2, Nat, q, [i]), parts), R.and_l(is_rail(List.get(&2, G.Part, parts, j)), rails(q, parts), y), rails_more(q, i, parts, R.and_r(is_rail(List.get(&2, G.Part, parts, j)), rails(q, parts), y), r))

def grown_more(old: +List<Nat>, js: +List<Nat>, +i: Nat, +parts: +List<G.Part>, +y: Yes(grown(old, js, parts)), +r: Yes(is_rail(List.get(&2, G.Part, parts, i)))) -> Yes(grown(old, List.append(&2, Nat, js, [i]), parts)):
  match old js:
    case Nil{} +js:
      rails_more(js, i, parts, y, r)
    case Con{+a, +q} Nil{}:
      Empty.absurd(Yes(grown(a <> q, [i], parts)), M.clash(y))
    case Con{+a, +q} Con{+b, +s}:
      R.and_i(Nat.is_eq(a, b), grown(q, List.append(&2, Nat, s, [i]), parts), R.and_l(Nat.is_eq(a, b), grown(q, s, parts), y), grown_more(q, s, i, parts, R.and_r(Nat.is_eq(a, b), grown(q, s, parts), y), r))

# A block that is woken is a belt.
def rouse(woke: Bool, +p: Maybe<&2, G.Part>) -> Bool:
  match woke:
    case True{}:
      is_rail(p)
    case False{}:
      True{}

def wake_ok(woke: Bool, +i: Nat, +js: +List<Nat>, +old: +List<Nat>, +parts: +List<G.Part>, +y: Yes(grown(old, js, parts)), r: Yes(rouse(woke, List.get(&2, G.Part, parts, i)))) -> Yes(grown(old, M.wake(woke, i, js), parts)):
  match woke:
    case True{}:
      grown_more(old, js, i, parts, y, r)
    case False{}:
      y

def stays_true(bad: Bool) -> Yes(stays(bad, True{})):
  match bad:
    case True{}:
      {==}
    case False{}:
      {==}

def lose_ok(w: G.Work, k: Queue, y: Fit(w, k)) -> Fit(G.lose(w), k):
  match w k:
    case G.Work{cells, +done, +todo, sold, +wrong, +lost} Queue{+old, +js, +parts, +bad}:
      +a = {Bool.and(same(old, done), grown(js, todo, parts)) : Bool}
      R.and_i(a, stays(bad, True{}), R.and_l(a, stays(bad, Bool.or(lost, wrong)), y), stays_true(bad))

def put_ok(+i: Nat, +c: G.Cell, +woke: Bool, w: G.Work, k: Queue, y: Fit(w, k), f: Yes(rouse(woke, List.get(&2, G.Part, parts_in(k), i)))) -> Fit(G.put(i, c, woke, w), k):
  match w k:
    case G.Work{cells, +done, +todo, sold, +wrong, +lost} Queue{+old, +js, +parts, +bad}:
      +a = {same(old, done) : Bool}
      +b = {grown(js, todo, parts) : Bool}
      +d = {stays(bad, Bool.or(lost, wrong)) : Bool}
      +y0 = {y : Yes(Bool.and(Bool.and(a, b), d))}
      +y1 = {R.and_l(Bool.and(a, b), d, y0) : Yes(Bool.and(a, b))}
      +b2 = {grown(js, M.wake(woke, i, todo), parts) : Bool}
      R.and_i(Bool.and(a, b2), d, R.and_i(a, b2, R.and_l(a, b, y1), wake_ok(woke, i, todo, js, parts, R.and_r(a, b, y1), f)), R.and_r(Bool.and(a, b), d, y0))

# What is stored under a taken item: a sleeping belt is a belt.
def Roused(got: Maybe<&2, G.Cell>, +woke: Bool, +me: Maybe<&2, Nat>, +parts: +List<G.Part>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{c}:
      Yes(rouse(woke, G.part_at(parts, me)))

def still(got: Maybe<&2, G.Cell>, +me: Maybe<&2, Nat>, +parts: +List<G.Part>) -> Roused(got, False{}, me, parts):
  match got:
    case None{}:
      Unit{}
    case Some{c}:
      {==}

def stored_ok(got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work, +k: Queue, y: Fit(w, k), f: Roused(got, woke, me, parts_in(k))) -> Fit(G.stored(got, woke, me, w), k):
  match got me:
    case None{} me:
      lose_ok(w, k, y)
    case Some{c} None{}:
      lose_ok(w, k, y)
    case Some{+c} Some{+i}:
      put_ok(i, c, woke, w, k, y, f)

def stays_wrong(bad: Bool, l: Bool) -> Yes(stays(bad, Bool.or(l, True{}))):
  match bad l:
    case False{} l:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}

def ship_ok(goal: Bool, w: G.Work, k: Queue, y: Fit(w, k)) -> Fit(G.ship(goal, w), k):
  match goal w k:
    case True{} G.Work{cells, done, todo, sold, wrong, lost} Queue{old, js, parts, bad}:
      y
    case False{} G.Work{cells, +done, +todo, sold, +wrong, +lost} Queue{+old, +js, +parts, +bad}:
      +a = {Bool.and(same(old, done), grown(js, todo, parts)) : Bool}
      R.and_i(a, stays(bad, Bool.or(lost, True{})), R.and_l(a, stays(bad, Bool.or(lost, wrong)), y), stays_wrong(bad, lost))

# ---- Taking in ----

def railed(got: Maybe<&2, G.Cell>, woke: Bool, +me: Maybe<&2, Nat>, +parts: +List<G.Part>, y: Yes(is_rail(G.part_at(parts, me)))) -> Roused(got, woke, me, parts):
  match got woke:
    case None{} woke:
      Unit{}
    case Some{c} True{}:
      y
    case Some{c} False{}:
      {==}

def no_belt(part: Maybe<&2, G.Part>, +load: G.Load, +low: U32, +nap: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +me: Maybe<&2, Nat>, +parts: +List<G.Part>, +n: Yes(Bool.not(is_rail(part)))) -> Roused(G.take(part, Some{G.Belt{load, low, nap}}, dir, f, item, tock), G.asleep(Some{G.Belt{load, low, nap}}), me, parts):
  match part:
    case Some{G.Track{+speed, +armored, +rot, +front, +aligned}}:
      Empty.absurd(Roused(G.take(Some{G.Track{speed, armored, rot, front, aligned}}, Some{G.Belt{load, low, nap}}, dir, f, item, tock), G.asleep(Some{G.Belt{load, low, nap}}), me, parts), M.clash(n))
    case None{}:
      Unit{}
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      Unit{}
    case Some{G.Hub{+nr}}:
      Unit{}
    case Some{G.Cross{+nr}}:
      Unit{}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      Unit{}
    case Some{G.Gate{+kd, +it, +nr}}:
      Unit{}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      Unit{}
    case Some{G.Stack{+dk, +fr, +nr}}:
      Unit{}
    case Some{G.Sink{+gl}}:
      Unit{}
    case Some{G.Fixed{}}:
      Unit{}

def off_rail(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +me: Maybe<&2, Nat>, +parts: +List<G.Part>, +n: Yes(Bool.not(is_rail(part)))) -> Roused(G.take(part, cell, dir, f, item, tock), G.asleep(cell), me, parts):
  match cell:
    case Some{G.Belt{+load, +low, +nap}}:
      no_belt(part, load, low, nap, dir, f, item, tock, me, parts, n)
    case None{}:
      still(G.take(part, None{}, dir, f, item, tock), me, parts)
    case Some{G.Craft{+mk, +hd, +pg, +tn}}:
      still(G.take(part, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), me, parts)
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      still(G.take(part, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), me, parts)
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      still(G.take(part, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), me, parts)
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      still(G.take(part, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), me, parts)
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      still(G.take(part, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), me, parts)
    case Some{G.Lift{+tm, +ls, +pp}}:
      still(G.take(part, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), me, parts)
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      still(G.take(part, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), me, parts)
    case Some{G.Still{}}:
      still(G.take(part, Some{G.Still{}}, dir, f, item, tock), me, parts)

def take_wakes(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +me: Maybe<&2, Nat>, +parts: +List<G.Part>, +e: {G.part_at(parts, me) == part : Maybe<&2, G.Part>}) -> Roused(G.take(part, cell, dir, f, item, tock), G.asleep(cell), me, parts):
  match part cell:
    case Some{G.Track{+speed, +armored, +rot, +front, +aligned}} +cell:
      railed(G.take(Some{G.Track{speed, armored, rot, front, aligned}}, cell, dir, f, item, tock), G.asleep(cell), me, parts, (%Equal.sym(Maybe<&2, G.Part>, G.part_at(parts, me), Some{G.Track{speed, armored, rot, front, aligned}}, e) : Yes(is_rail(_)); {==}))
    case None{} +cell:
      off_rail(cell, None{}, dir, f, item, tock, me, parts, {==})
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} +cell:
      off_rail(cell, Some{G.Oven{pw, lt, gn, fu, nr}}, dir, f, item, tock, me, parts, {==})
    case Some{G.Hub{+nr}} +cell:
      off_rail(cell, Some{G.Hub{nr}}, dir, f, item, tock, me, parts, {==})
    case Some{G.Cross{+nr}} +cell:
      off_rail(cell, Some{G.Cross{nr}}, dir, f, item, tock, me, parts, {==})
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} +cell:
      off_rail(cell, Some{G.Span{ph, pw, tt, op, nr}}, dir, f, item, tock, me, parts, {==})
    case Some{G.Gate{+kd, +it, +nr}} +cell:
      off_rail(cell, Some{G.Gate{kd, it, nr}}, dir, f, item, tock, me, parts, {==})
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} +cell:
      off_rail(cell, Some{G.Lifter{it, ks, gr, un, fu}}, dir, f, item, tock, me, parts, {==})
    case Some{G.Stack{+dk, +fr, +nr}} +cell:
      off_rail(cell, Some{G.Stack{dk, fr, nr}}, dir, f, item, tock, me, parts, {==})
    case Some{G.Sink{+gl}} +cell:
      off_rail(cell, Some{G.Sink{gl}}, dir, f, item, tock, me, parts, {==})
    case Some{G.Fixed{}} +cell:
      off_rail(cell, Some{G.Fixed{}}, dir, f, item, tock, me, parts, {==})

# ---- Handing over ----

def flip_ok(+me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: G.Work, +k: Queue, y: Fit(w, k)) -> Fit(G.flip(me, p, f, w), k):
  match p:
    case B.Go{turn, Some{+d}}:
      stored_ok(Some{G.toggle(f, d)}, False{}, me, w, k, y, {==})
    case B.Go{turn, None{}}:
      y
    case B.Stay{}:
      y

def hand_ok(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Queue, +e: {G.part_at(parts, me) == part : Maybe<&2, G.Part>}, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Fit(G.hand(fuel, parts, t, me, part, cell, dir, f, item, w), k):
  match fuel:
    case 0n:
      lose_ok(w, k, y)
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
              +z = {flip_ok(me, pick, B.Sides{e, n, w2, s2}, w, k, y) : Fit(v, k)}
              hand_ok(p, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(v), to), B.heading(pick, dir), on, item, v, k, {==}, z, eq)
            case None{}:
              lose_ok(w, k, y)
            case Some{G.Belt{+load, +low, +nap}}:
              lose_ok(w, k, y)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              lose_ok(w, k, y)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              lose_ok(w, k, y)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              lose_ok(w, k, y)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              lose_ok(w, k, y)
            case Some{G.Lift{+tm, +ls, +pp}}:
              lose_ok(w, k, y)
            case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
              lose_ok(w, k, y)
            case Some{G.Still{}}:
              lose_ok(w, k, y)
        case Some{G.Sink{goal}}:
          ship_ok(Nat.is_eq(item, goal), w, k, y)
        case None{}:
          stored_ok(G.take(None{}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y,
            (%Equal.sym(+List<G.Part>, parts_in(k), parts, eq) : Roused(G.take(None{}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, _); take_wakes(None{}, cell, dir, f, item, B.tock_of(t), me, parts, e)))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          stored_ok(G.take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y,
            (%Equal.sym(+List<G.Part>, parts_in(k), parts, eq) : Roused(G.take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, _); take_wakes(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t), me, parts, e)))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          stored_ok(G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y,
            (%Equal.sym(+List<G.Part>, parts_in(k), parts, eq) : Roused(G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, _); take_wakes(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t), me, parts, e)))
        case Some{G.Hub{+nr}}:
          stored_ok(G.take(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y,
            (%Equal.sym(+List<G.Part>, parts_in(k), parts, eq) : Roused(G.take(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, _); take_wakes(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t), me, parts, e)))
        case Some{G.Cross{+nr}}:
          stored_ok(G.take(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y,
            (%Equal.sym(+List<G.Part>, parts_in(k), parts, eq) : Roused(G.take(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, _); take_wakes(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t), me, parts, e)))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          stored_ok(G.take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y,
            (%Equal.sym(+List<G.Part>, parts_in(k), parts, eq) : Roused(G.take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, _); take_wakes(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t), me, parts, e)))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          stored_ok(G.take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y,
            (%Equal.sym(+List<G.Part>, parts_in(k), parts, eq) : Roused(G.take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, _); take_wakes(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t), me, parts, e)))
        case Some{G.Stack{+dk, +fr, +nr}}:
          stored_ok(G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y,
            (%Equal.sym(+List<G.Part>, parts_in(k), parts, eq) : Roused(G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, _); take_wakes(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t), me, parts, e)))
        case Some{G.Fixed{}}:
          stored_ok(G.take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y,
            (%Equal.sym(+List<G.Part>, parts_in(k), parts, eq) : Roused(G.take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, _); take_wakes(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t), me, parts, e)))

def ok_work(w: Maybe<&2, G.Work>, +k: Queue) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      line(v, k)

def ok_sent(x: Maybe<&2, G.Sent>, +k: Queue) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Sent{turn, item, v}}:
      line(v, k)

def ok_passed(x: G.Passed, +k: Queue) -> Bool:
  match x:
    case G.Passed{rest, v}:
      line(v, k)

def ok(r: G.Moved, +i: Nat, +k: Queue) -> Bool:
  match r:
    case G.Moved{c, v}:
      Bool.and(line(v, k), fits(Some{i}, c, k))

def moved(+c: G.Cell, +v: G.Work, +i: Nat, +k: Queue, y: Fit(v, k), f: Yes(fits(Some{i}, c, k))) -> Yes(ok(G.Moved{c, v}, i, k)):
  R.and_i(line(v, k), fits(Some{i}, c, k), y, f)

def sent_ok(yes: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok_work(G.sent(yes, parts, t, to, dir, f, item, w), k)):
  match yes:
    case True{}:
      hand_ok(3n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item, w, k, {==}, y, eq)
    case False{}:
      {==}

def give_ok(+parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok_work(G.give(parts, t, to, dir, f, item, w), k)):
  sent_ok(G.accepts(3n, parts, G.cells_of(w), to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, k, y, eq)

# ---- Belts ----

def exits_ok(end: Bool, +parts: +List<G.Part>, +t: B.Tick, ln: B.Lane, +item: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok_work(G.exits(end, parts, t, ln, item, w), k)):
  match end ln:
    case True{} B.Lane{+me, +front, +rot}:
      give_ok(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w, k, y, eq)
    case False{} ln:
      {==}

def leave_ok(+p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +item: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok_work(G.leave(p, parts, t, ln, item, w), k)):
  exits_ok(U32.is_le(M.one(), p), parts, t, ln, item, w, k, y, eq)

def one_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k), z: Yes(ok_work(gone, k))) -> Yes(ok(G.one.go(gone, a, p, w), i, k)):
  match gone:
    case Some{+v}:
      moved(G.Belt{G.Empty{}, M.one(), 0n}, v, i, k, z, okay(Some{i}, k))
    case None{}:
      moved(G.Belt{G.One{a, p}, p, 0n}, w, i, k, y, okay(Some{i}, k))

def move1_ok(+a: Nat, +p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.move1(a, p, parts, t, ln, w), i, k)):
  one_ok(G.leave(p, parts, t, ln, a, w), a, p, w, i, k, y, leave_ok(p, parts, t, ln, a, w, k, y, eq))

def two_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k), +z: Yes(ok_work(gone, k)), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Yes(ok(G.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w), i, k)):
  match gone:
    case Some{+v}:
      move1_ok(b, M.lead(q, speed, lim), parts, t, ln, v, i, k, z, eq)
    case None{}:
      moved(G.Belt{G.Two{a, p, b, M.follow(q, p, speed, lim)}, M.lower(p, M.follow(q, p, speed, lim)), 0n}, w, i, k, y, okay(Some{i}, k))

def move2_ok(+a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.move2(a, p, b, q, speed, lim, parts, t, ln, w), i, k)):
  two_ok(G.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, i, k, y, leave_ok(p, parts, t, ln, a, w, k, y, eq), eq)

def three_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k), +z: Yes(ok_work(gone, k)), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Yes(ok(G.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w), i, k)):
  match gone:
    case Some{+v}:
      move2_ok(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v, i, k, z, eq)
    case None{}:
      +q1 = {M.follow(q, p, speed, lim) : U32}
      +r1 = {M.follow(r, q1, speed, lim) : U32}
      moved(G.Belt{G.Three{a, p, b, q1, c, r1}, M.lower(M.lower(p, q1), r1), 0n}, w, i, k, y, okay(Some{i}, k))

def move3_ok(+a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w), i, k)):
  three_ok(G.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w, i, k, y, leave_ok(p, parts, t, ln, a, w, k, y, eq), eq)

def roll_ok(load: G.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.roll(load, nap, speed, lim, parts, t, ln, w), i, k)):
  match load:
    case G.Empty{}:
      moved(G.Belt{G.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, w, i, k, y, okay(Some{i}, k))
    case G.One{+a, +p}:
      move1_ok(a, M.lead(p, speed, lim), parts, t, ln, w, i, k, y, eq)
    case G.Two{+a, +p, +b, +q}:
      move2_ok(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, i, k, y, eq)
    case G.Three{+a, +p, +b, +q, +c, +r}:
      move3_ok(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w, i, k, y, eq)

# ---- Offering ----

def to_ok(+parts: +List<G.Part>, +t: B.Tick, +to: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Fit(G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w), k):
  hand_ok(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w, k, {==}, y, eq)

def emit_ok(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok_sent(G.emit(got, parts, t, f, w), k)):
  match got:
    case None{}:
      {==}
    case Some{G.Found{n, +to, +dir, +item}}:
      to_ok(parts, t, to, dir, f, item, w, k, y, eq)

def unload_ok(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: G.Offer, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok_sent(G.unload(parts, t, me, near, turn, o, w), k)):
  emit_ok(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, k, y, eq)

# ---- Machines: e says that i isn't k ----

def crafted_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k), z: Yes(ok_sent(out, k))) -> Yes(ok(G.crafted(out, m, held, p, turn, w), i, k)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, held, p, j}, v, i, k, z, {==})
    case None{}:
      moved(G.Craft{m, G.more_at(held, G.makes_of(m)), p, turn}, w, i, k, y, {==})

def offload_one_ok(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Queue, +z: Yes(ok(r, i, k)), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.offload_one(parts, t, i, near, r), i, k)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      +y = {R.and_l(line(w, k), fits(Some{i}, G.Craft{m, held, p, turn}, k), z) : Fit(w, k)}
      crafted_ok(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, y,
        unload_ok(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, k, y, eq))
    case G.Moved{G.Belt{+load, +low, +nap} w}:
      z
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} w}:
      z
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} w}:
      z
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Lift{+tm, +ls, +pp} w}:
      z
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} w}:
      z
    case G.Moved{G.Still{} w}:
      z

def offload_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Queue, +z: Yes(ok(r, i, k)), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.offload(n, parts, t, i, near, r), i, k)):
  match n:
    case 0n:
      z
    case 1n+m:
      offload_ok(m, parts, t, i, near, G.offload_one(parts, t, i, near, r), k, offload_one_ok(parts, t, i, near, r, k, z, eq), eq)

def heat_ok(unfinished: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +full: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Yes(ok(G.heat(unfinished, m, held, p, full, turn, parts, t, i, near, w), i, k)):
  match unfinished:
    case True{}:
      moved(G.Craft{m, held, M.lower(p, G.whole_of(m)), turn}, w, i, k, y, {==})
    case False{}:
      +c = {G.Craft{m, G.paid(held, G.needs_of(m)), M.lower((p - full : U32), G.whole_of(m)), turn} : G.Cell}
      offload_ok(G.count_of(m), parts, t, i, near, G.Moved{c, w}, k, moved(c, w, i, k, y, {==}), eq)

def cook_ok(ready: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Yes(ok(G.cook(ready, m, held, p, turn, gain, full, parts, t, i, near, w), i, k)):
  match ready:
    case True{}:
      +q = {M.rounded((p + gain : U32)) : U32}
      heat_ok(U32.is_lt(q, full), m, held, q, full, turn, parts, t, i, near, w, k, y, eq)
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, y, {==})

def dumped_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k), z: Yes(ok_sent(out, k))) -> Yes(ok(G.dumped(out, m, held, p, turn, w), i, k)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, G.less_at(held, G.makes_of(m)), p, j}, v, i, k, z, {==})
    case None{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, y, {==})

def dump_if_ok(some: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Yes(ok(G.dump_if(some, m, held, p, turn, parts, t, i, near, w), i, k)):
  match some:
    case True{}:
      dumped_ok(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, y, unload_ok(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, k, y, eq))
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, y, {==})

def dump_one_ok(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Queue, +z: Yes(ok(r, i, k)), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.dump_one(parts, t, i, near, r), i, k)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      dump_if_ok(G.needed(G.nth0(held, G.makes_of(m))), m, held, p, turn, parts, t, i, near, w, k, R.and_l(line(w, k), fits(Some{i}, G.Craft{m, held, p, turn}, k), z), eq)
    case G.Moved{G.Belt{+load, +low, +nap} w}:
      z
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} w}:
      z
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} w}:
      z
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Lift{+tm, +ls, +pp} w}:
      z
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} w}:
      z
    case G.Moved{G.Still{} w}:
      z

def dump_all_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Queue, +z: Yes(ok(r, i, k)), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.dump_all(n, parts, t, i, near, r), i, k)):
  match n:
    case 0n:
      z
    case 1n+m:
      dump_all_ok(m, parts, t, i, near, G.dump_one(parts, t, i, near, r), k, dump_one_ok(parts, t, i, near, r, k, z, eq), eq)

def dump_ok(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Queue, +z: Yes(ok(r, i, k)), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.dump(fire, parts, t, i, near, r), i, k)):
  match fire:
    case False{}:
      z
    case True{}:
      dump_all_ok(G.moved_count(r), parts, t, i, near, r, k, z, eq)

# ---- Routers and junctions ----

def hub_send_ok(go: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +j: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Yes(ok(G.hub_send(go, parts, t, i, item, from, gate, age, turns, j, to, dir, w), i, k)):
  match go:
    case True{}:
      moved(G.emptied(item, 1n+j, turns), G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(i), item, w), i, k, to_ok(parts, t, to, dir, B.plain(i), item, w, k, y, eq), okay(Some{i}, k))
    case False{}:
      moved(G.Held{Some{item}, from, gate, age, turns}, w, i, k, y, okay(Some{i}, k))

def hub_go_ok(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.hub_go(got, parts, t, i, item, from, gate, age, turns, w), i, k)):
  match got:
    case None{}:
      moved(G.Held{Some{item}, from, gate, age, turns}, w, i, k, y, okay(Some{i}, k))
    case Some{G.Found{+j, +to, +dir, it}}:
      hub_send_ok(Bool.or(Nat.is_le(8n, age), Bool.not(G.slow(List.get(&2, G.Part, parts, to)))), parts, t, i, item, from, gate, age, turns, j, to, dir, w, k, y, eq)

def hub_ok(held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.hub(held, from, gate, age, turns, parts, t, i, near, w), i, k)):
  match held:
    case None{}:
      moved(G.Held{None{}, from, gate, age, turns}, w, i, k, y, okay(Some{i}, k))
    case Some{+it}:
      hub_go_ok(G.scan(near, G.nth0(turns, it), parts, G.cells_of(w), B.plain(i), G.only(it, B.skip_if(gate, from))), parts, t, i, it, from, gate, Nat.min(8n, 1n+age), turns, w, k, y, eq)

def ripe_ok(ripe: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok_work(G.ripe_give(ripe, parts, t, to, dir, f, item, w), k)):
  match ripe:
    case True{}:
      give_ok(parts, t, to, dir, f, item, w, k, y, eq)
    case False{}:
      {==}

def lane_go_ok(got: Maybe<&2, G.Work>, +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work, +k: Queue, y: Fit(w, k), z: Yes(ok_work(got, k))) -> Yes(ok_passed(G.lane_go(got, item, age, rest, w), k)):
  match got:
    case Some{v}:
      z
    case None{}:
      y

def lane_ok(q: +List<G.Parcel>, +wait: Nat, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok_passed(G.lane(q, wait, parts, t, to, dir, f, w), k)):
  match q:
    case Nil{}:
      y
    case Con{G.Parcel{+item, +age}, +rest}:
      lane_go_ok(G.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, k, y, ripe_ok(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, k, y, eq))

def cross_s_ok(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +t: B.Tick, +i: Nat, +k: Queue, y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_s(x, e, n, w, t), i, k)):
  match x:
    case G.Passed{+s, +v}:
      moved(G.Lanes{B.tock_of(t), G.older(e, 26n), G.older(n, 26n), G.older(w, 26n), G.older(s, 26n)}, v, i, k, y, okay(Some{i}, k))

def cross_w_ok(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Queue, +y: Yes(ok_passed(x, k)), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.cross_w(x, e, n, s, parts, t, i, near), i, k)):
  match x:
    case G.Passed{+w, +v}:
      cross_s_ok(G.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v), e, n, w, t, i, k, lane_ok(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v, k, y, eq))

def cross_n_ok(x: G.Passed, +e: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Queue, +y: Yes(ok_passed(x, k)), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.cross_n(x, e, w, s, parts, t, i, near), i, k)):
  match x:
    case G.Passed{+n, +v}:
      cross_w_ok(G.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v), e, n, s, parts, t, i, near, k, lane_ok(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v, k, y, eq), eq)

def cross_e_ok(x: G.Passed, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Queue, +y: Yes(ok_passed(x, k)), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.cross_e(x, n, w, s, parts, t, i, near), i, k)):
  match x:
    case G.Passed{+e, +v}:
      cross_n_ok(G.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v), e, w, s, parts, t, i, near, k, lane_ok(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v, k, y, eq), eq)

def cross_ok(+e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +v: G.Work, +k: Queue, +y: Fit(v, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.cross(e, n, w, s, parts, t, i, near, v), i, k)):
  cross_e_ok(G.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v), n, w, s, parts, t, i, near, k, lane_ok(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v, k, y, eq), eq)

# ---- Bridges ----

def bridge_out_ok(beat: Bool, +q: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok_passed(G.bridge_out(beat, q, parts, t, i, to, dir, w), k)):
  match beat:
    case True{}:
      lane_ok(q, 74n, parts, t, Some{to}, dir, B.linked(i), w, k, y, eq)
    case False{}:
      y

def bridge_done_ok(x: G.Passed, +held: +List<Nat>, +take: Nat, +turn: Nat, +i: Nat, +k: Queue, y: Yes(ok_passed(x, k))) -> Yes(ok(G.bridge_done(x, held, take, turn), i, k)):
  match x:
    case G.Passed{+rest, +v}:
      moved(G.Stock{held, take, turn, rest, 0n, False{}}, v, i, k, y, okay(Some{i}, k))

def bridge_ok(tk: G.Taken, +buffer: +List<G.Parcel>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.bridge(tk, buffer, turn, parts, t, i, to, dir, w), i, k)):
  match tk:
    case G.Taken{+item, +held, +take}:
      bridge_done_ok(G.bridge_out(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w), held, take, turn, i, k, bridge_out_ok(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w, k, y, eq))

def phase_back_ok(got: Maybe<&2, G.Work>, +it: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work, +i: Nat, +k: Queue, y: Fit(w, k), z: Yes(ok_work(got, k))) -> Yes(ok(G.phase_back(got, it, held, take, turn, count, w), i, k)):
  match got:
    case Some{+v}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, v, i, k, z, okay(Some{i}, k))
    case None{}:
      moved(G.Stock{G.more_at(held, it), take, turn, Nil{}, count, True{}}, w, i, k, y, okay(Some{i}, k))

def phase_sent_ok(tk: G.Taken, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.phase_sent(tk, count, turn, parts, t, i, to, dir, w), i, k)):
  match tk:
    case G.Taken{None{}, +held, +take}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, w, i, k, y, okay(Some{i}, k))
    case G.Taken{Some{+it}, +held, +take}:
      phase_back_ok(G.give(parts, t, Some{to}, dir, B.linked(i), it, w), it, held, take, turn, count, w, i, k, y, give_ok(parts, t, Some{to}, dir, B.linked(i), it, w, k, y, eq))

def phase_go_ok(now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.phase_go(now, count, take, held, turn, parts, t, i, to, dir, w), i, k)):
  match now:
    case False{}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, w, i, k, y, okay(Some{i}, k))
    case True{}:
      phase_sent_ok(G.take_next(take, held), Nat.sub(count, 2n), turn, parts, t, i, to, dir, w, k, y, eq)

def out_go_ok(x: Maybe<&2, G.Sent>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +w: G.Work, +i: Nat, +k: Queue, y: Fit(w, k), z: Yes(ok_sent(x, k))) -> Yes(ok(G.out_go(x, held, take, turn, buffer, count, w), i, k)):
  match x:
    case None{}:
      moved(G.Stock{held, take, turn, buffer, count, False{}}, w, i, k, y, okay(Some{i}, k))
    case Some{G.Sent{+j, +item, +v}}:
      moved(G.stock_less(item, held, take, j, buffer, count), v, i, k, z, okay(Some{i}, k))

def hand_out_ok(+held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Yes(ok(G.hand_out(held, take, turn, buffer, count, parts, t, i, open, near, w), i, k)):
  +got = {G.scan(near, turn, parts, G.cells_of(w), B.plain(i), G.Offer{G.held_items(held, 0n), open, None{}}) : Maybe<&2, G.Found>}
  out_go_ok(G.emit(got, parts, t, B.plain(i), w), held, take, turn, buffer, count, w, i, k, y, emit_ok(got, parts, t, B.plain(i), w, k, y, eq))

def span_ok(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Yes(ok(G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w), i, k)):
  match to phase:
    case None{} phase:
      hand_out_ok(held, take, turn, buffer, count, parts, t, i, open, near, w, k, y, eq)
    case Some{B.Way{+j, +d}} False{}:
      bridge_ok(G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, parts, t, i, j, d, w, k, y, eq)
    case Some{B.Way{+j, +d}} True{}:
      +c = {Nat.add(count, M.ones(Bool.and(B.warm_of(t), Bool.and(powered, had)))) : Nat}
      phase_go_ok(Nat.is_le(2n, c), c, take, held, turn, parts, t, i, j, d, w, k, y, eq)

# ---- Unloaders ----

def lifted_ok(got: Maybe<&2, G.Work>, +from: Nat, +to: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k), +z: Yes(ok_work(got, k))) -> Yes(ok(G.lifted(got, from, to, item, ss, now, full, w), i, k)):
  match got:
    case None{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, G.lose(w), i, k, lose_ok(w, k, y), okay(Some{i}, k))
    case Some{+v}:
      +c = {G.less_one(G.cell_at(G.cells_of(v), Some{from}), item) : Maybe<&2, G.Cell>}
      moved(G.Lift{(now - full : U32), item, B.ranks(B.kept(ss, Some{from}, Some{to}))}, G.stored(c, False{}, Some{from}, v), i, k,
        stored_ok(c, False{}, Some{from}, v, k, z, still(c, Some{from}, parts_in(k))), okay(Some{i}, k))

def moving_ok(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.moving(yes, to, dir, from, item, ss, now, full, parts, t, i, w), i, k)):
  match yes:
    case True{}:
      lifted_ok(G.give(parts, t, Some{to}, dir, B.plain(i), item, w), from, to, item, ss, now, full, w, i, k, y, give_ok(parts, t, Some{to}, dir, B.plain(i), item, w, k, y, eq))
    case False{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, y, okay(Some{i}, k))

def move_ok(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.move(to, from, item, ss, now, full, parts, t, i, w), i, k)):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_ok(Bool.or(Bool.not(Nat.is_eq(fl, tl)), Bool.not(ft)), tk, td, fk, item, ss, now, full, parts, t, i, w, k, y, eq)
    case None{} from:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, y, okay(Some{i}, k))
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} None{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, y, okay(Some{i}, k))

def act_ok(c: Maybe<&2, G.Chosen>, +gr: G.Grain, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.act(c, gr, now, full, last, ps, parts, t, i, w), i, k)):
  match c:
    case None{}:
      moved(G.Lift{M.lower(now, full), last, ps}, w, i, k, y, okay(Some{i}, k))
    case Some{G.Chosen{+item, +ss}}:
      +so = {G.sort(G.full_of(gr), B.bump(ss), Nil{}) : +List<B.Stat>}
      move_ok(B.first_taker(so), B.last_giver(so), item, so, now, full, parts, t, i, w, k, y, eq)

def lifting_ok(few: Bool, wait: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Yes(ok(G.lifting(few, wait, set, kinds, gr, timer, now, full, last, ps, parts, t, i, w), i, k)):
  match few wait:
    case True{} wait:
      moved(G.Lift{timer, last, ps}, w, i, k, y, okay(Some{i}, k))
    case False{} True{}:
      moved(G.Lift{now, last, ps}, w, i, k, y, okay(Some{i}, k))
    case False{} False{}:
      act_ok(G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), gr, now, full, last, ps, parts, t, i, w, k, y, eq)

# ---- Plastanium conveyors ----

def tray_at(+last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +i: Nat, +k: Queue, y: Fit(w, k)) -> Yes(ok(G.Moved{G.Tray{last, count, full, cool, warm, turn}, w}, i, k)):
  moved(G.Tray{last, count, full, cool, warm, turn}, w, i, k, y, {==})

def tray_done_ok(done: Bool, +j: Nat, +v: G.Work, more: Nat -> G.Work -> G.Moved, +i: Nat, +k: Queue, y: Fit(v, k), z: Yes(ok(more(j, v), i, k))) -> Yes(ok(G.tray_done(done, j, v, more), i, k)):
  match done:
    case True{}:
      tray_at(None{}, 0n, False{}, 0n, 0n, j, v, i, k, y)
    case False{}:
      z

def poured_ok(out: Maybe<&2, G.Sent>, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +w: G.Work, more: Nat -> G.Work -> G.Moved, +i: Nat, +k: Queue, +y: Fit(w, k), +z: Yes(ok_sent(out, k)), f: @+j:Nat -> @+v:G.Work -> Fit(v, k) -> Yes(ok(more(j, v), i, k))) ->
    Yes(ok(G.poured(out, last, count, turn, w, more), i, k)):
  match out:
    case None{}:
      tray_at(last, count, True{}, 0n, 0n, turn, w, i, k, y)
    case Some{G.Sent{+j, item, +v}}:
      tray_done_ok(Nat.is_eq(count, 1n), j, v, more, i, k, z, f(j, v, z))

def pour_out_ok(fuel: Nat, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.pour_out(fuel, last, count, turn, parts, t, i, near, w), i, k)):
  match fuel:
    case 0n:
      tray_at(last, count, True{}, 0n, 0n, turn, w, i, k, y)
    case 1n++p:
      poured_ok(G.unload(parts, t, i, near, turn, G.tray_offer(last), w), last, count, turn, w, j => v => G.pour_out(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v), i, k, y,
        unload_ok(parts, t, i, near, turn, G.tray_offer(last), w, k, y, eq), +j => +v => +z => pour_out_ok(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v, k, z, eq))

def pass_to_ok(front: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k)) -> Yes(ok(G.pass_to(front, part, cell, last, count, warm, turn, w), i, k)):
  match front:
    case None{}:
      tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
    case Some{+j}:
      match part:
        case Some{G.Stack{d2, f2, n2}}:
          match cell:
            case Some{G.Tray{l2, +c2, True{}, cool2, warm2, +t2}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Tray{l2, +c2, False{}, cool2, warm2, +t2}}:
              +c = {G.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2} : G.Cell}
              tray_at(last, 0n, False{}, 30n, 15n, turn, G.put(j, c, False{}, w), i, k, put_ok(j, c, False{}, w, k, y, {==}))
            case None{}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Belt{+load, +low, +nap}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Flips{+e1, +n1, +w1, +s1}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Lift{+tm, +ls, +pp}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Still{}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case None{}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Hub{+nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Cross{+nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Gate{+kd, +it, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Sink{+gl}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Fixed{}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)

def pass_on_ok(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +w: G.Work, +i: Nat, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.pass_on(go, front, last, count, warm, turn, parts, w), i, k)):
  match go:
    case False{}:
      tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
    case True{}:
      pass_to_ok(front, G.part_at(parts, front), G.cell_at(G.cells_of(w), front), last, count, warm, turn, w, i, k, y)

def hauling_ok(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) ->
    Yes(ok(G.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), i, k)):
  match go dock:
    case False{} dock:
      tray_at(last, count, full, cool, warm, turn, w, i, k, y)
    case True{} B.Unloads{}:
      pour_out_ok(count, last, count, turn, parts, t, i, near, w, k, y, eq)
    case True{} B.Loads{}:
      pass_on_ok(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, i, k, y, eq)
    case True{} B.Hauls{}:
      pass_on_ok(True{}, front, last, count, warm, turn, parts, w, i, k, y, eq)

# ---- Every update, and a tick ----

def update_ok(part: Maybe<&2, G.Part>, c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Queue, +h: Yes(fits(Some{i}, c, k)), +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok(G.update(part, c, parts, t, i, w), i, k)):
  match part:
    case None{}:
      moved(c, w, i, k, y, h)
    case Some{G.Track{+speed, armored, +rot, +front, +aligned}}:
      match c:
        case G.Belt{+load, +low, +nap}:
          roll_ok(load, nap, speed, G.limit(aligned, front, G.cells_of(w)), parts, t, B.Lane{i, front, rot}, w, i, k, y, eq)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
      match c:
        case G.Craft{+m, +held, +p, +turn}:
          +r = {Bool.and(Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))), G.affords(held, G.needs_of(m))) : Bool}
          dump_ok(B.fire_of(t), parts, t, i, near, G.cook(r, m, held, p, turn, gain, full, parts, t, i, near, w), k, cook_ok(r, m, held, p, turn, gain, full, parts, t, i, near, w, k, y, eq), eq)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Hub{+near}}:
      match c:
        case G.Held{+held, +from, +gate, +age, +turns}:
          hub_ok(held, from, gate, age, turns, parts, t, i, near, w, k, y, eq)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Cross{+near}}:
      match c:
        case G.Lanes{+sn, +e, +n, +w2, +s}:
          cross_ok(e, n, w2, s, parts, t, i, near, w, k, y, eq)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case G.Stock{+held, +take, +turn, +buffer, +count, +had}:
          span_ok(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w, k, y, eq)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
      match c:
        case G.Lift{+timer, +last, +ps}:
          +now = {(timer + unit : U32) : U32}
          lifting_ok(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(now, full), set, kinds, grain, timer, now, full, last, ps, parts, t, i, w, k, y, eq)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Stack{+dock, +front, +near}}:
      match c:
        case G.Tray{+last, +count, +full, +cool, +warm, +turn}:
          hauling_ok(Bool.and(full, Nat.is_eq(Nat.sub(cool, 1n), 0n)), dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, parts, t, i, w, k, y, eq)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case None{}:
      moved(c, w, i, k, y, h)
    case Some{G.Gate{+kd, +it, +nr}}:
      moved(c, w, i, k, y, h)
    case Some{G.Sink{+gl}}:
      moved(c, w, i, k, y, h)
    case Some{G.Fixed{}}:
      moved(c, w, i, k, y, h)

def ok_fill(f: G.Fill, +k: Queue) -> Bool:
  match f:
    case G.Fill{level, count, w}:
      line(w, k)

def fed_ok(took: Maybe<&2, G.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: G.Work, +k: Queue, y: Fit(w, k), z: Yes(ok_work(took, k))) -> Yes(ok_fill(G.fed(took, level, unit, count, w), k)):
  match took:
    case Some{v}:
      z
    case None{}:
      y

def fill_go_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: Nat, f: G.Fill, +k: Queue, +y: Yes(ok_fill(f, k)), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok_fill(G.fill.go(n, parts, t, entry, dir, back, unit, item, f), k)):
  match n f:
    case 0n f:
      y
    case 1n+p G.Fill{+level, +count, +w}:
      +got = {G.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : Maybe<&2, G.Work>}
      fill_go_ok(p, parts, t, entry, dir, back, unit, item, G.fed(got, level, unit, count, w), k, fed_ok(got, level, unit, count, w, k, y, ripe_ok(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, k, y, eq)), eq)

def capped_ok(+unit: Nat, f: G.Fill, +k: Queue, y: Yes(ok_fill(f, k))) -> Yes(ok_fill(G.capped(unit, f), k)):
  match f:
    case G.Fill{level, count, w}:
      y

def fill_ok(f: G.Feed, +parts: +List<G.Part>, +t: B.Tick, +level: Nat, +w: G.Work, +k: Queue, +y: Fit(w, k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Yes(ok_fill(G.fill(f, parts, t, level, w), k)):
  match f:
    case G.Feed{+entry, +dir, +back, +item, +rate}:
      +f0 = {G.Fill{Nat.add(Rate.num(rate), level), 0n, w} : G.Fill}
      capped_ok(Rate.den(rate), G.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0), k, fill_go_ok(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0, k, y, eq))

def absorb_ok(f: G.Fill, acc: G.Pour, +k: Queue, y: Yes(ok_fill(f, k))) -> Fit(G.work_of(G.absorb(f, acc)), k):
  match f acc:
    case G.Fill{level, count, w} G.Pour{levels, old}:
      y

def pour_ok(fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +k: Queue, +y: Fit(G.work_of(acc), k), +eq: {parts_in(k) == parts : +List<G.Part>}) -> Fit(G.work_of(G.pour(fs, parts, t, levels, acc)), k):
  match fs:
    case Nil{}:
      y
    case Con{+f, +r}:
      +z = {G.fill(f, parts, t, P.head0(levels), G.work_of(acc)) : G.Fill}
      pour_ok(r, parts, t, P.tail0(levels), G.absorb(z, acc), k, absorb_ok(z, acc, k, fill_ok(f, parts, t, P.head0(levels), G.work_of(acc), k, y, eq)), eq)

# ---- How often a block is on a list ----

def spots(+x: Nat, js: +List<Nat>) -> Nat:
  match js:
    case Nil{}:
      0n
    case Con{j, r}:
      Nat.add(M.ones(Nat.is_eq(j, x)), spots(x, r))

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def one_rail(+x: Nat, +j: Nat, +parts: +List<G.Part>, b: Bool, +e: {Nat.is_eq(j, x) == b : Bool}, +n: Yes(Bool.not(is_rail(List.get(&2, G.Part, parts, x)))), +y: Yes(is_rail(List.get(&2, G.Part, parts, j)))) -> {M.ones(b) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({1n == 0n : Nat}, R.not_both(is_rail(List.get(&2, G.Part, parts, x)), (%A.eq_of_is_eq(j, x, e) : Yes(is_rail(List.get(&2, G.Part, parts, _))); y), n))
    case False{}:
      {==}

def rails_none(js: +List<Nat>, +x: Nat, +parts: +List<G.Part>, +n: Yes(Bool.not(is_rail(List.get(&2, G.Part, parts, x)))), +y: Yes(rails(js, parts))) -> {spots(x, js) == 0n : Nat}:
  match js:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      %Equal.sym(Nat, M.ones(Nat.is_eq(j, x)), 0n, one_rail(x, j, parts, Nat.is_eq(j, x), {==}, n, R.and_l(is_rail(List.get(&2, G.Part, parts, j)), rails(r, parts), y))) : {Nat.add(_, spots(x, r)) == 0n : Nat}
      rails_none(r, x, parts, n, R.and_r(is_rail(List.get(&2, G.Part, parts, j)), rails(r, parts), y))

# A block that is no belt stays on the list as often as it was.
def grown_same(old: +List<Nat>, js: +List<Nat>, +x: Nat, +parts: +List<G.Part>, +n: Yes(Bool.not(is_rail(List.get(&2, G.Part, parts, x)))), +y: Yes(grown(old, js, parts))) -> {spots(x, js) == spots(x, old) : Nat}:
  match old js:
    case Nil{} +js:
      rails_none(js, x, parts, n, y)
    case Con{+a, +r} Nil{}:
      Empty.absurd({0n == spots(x, a <> r) : Nat}, M.clash(y))
    case Con{+a, +r} Con{+b, +s}:
      %A.eq_of_is_eq(a, b, R.and_l(Nat.is_eq(a, b), grown(r, s, parts), y)) : {Nat.add(M.ones(Nat.is_eq(_, x)), spots(x, s)) == Nat.add(M.ones(Nat.is_eq(a, x)), spots(x, r)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(M.ones(Nat.is_eq(a, x)), z), spots(x, s), spots(x, r), grown_same(r, s, x, parts, n, R.and_r(Nat.is_eq(a, b), grown(r, s, parts), y)))

# Any block at least as often.
def grown_more_of(old: +List<Nat>, js: +List<Nat>, +x: Nat, +parts: +List<G.Part>, +y: Yes(grown(old, js, parts))) -> Le(spots(x, old), spots(x, js)):
  match old js:
    case Nil{} +js:
      A.zero_le(spots(x, js))
    case Con{+a, +r} Nil{}:
      Empty.absurd(Le(spots(x, a <> r), 0n), M.clash(y))
    case Con{+a, +r} Con{+b, +s}:
      %A.eq_of_is_eq(a, b, R.and_l(Nat.is_eq(a, b), grown(r, s, parts), y)) : Le(Nat.add(M.ones(Nat.is_eq(a, x)), spots(x, r)), Nat.add(M.ones(Nat.is_eq(_, x)), spots(x, s)))
      A.add_le_add_l(M.ones(Nat.is_eq(a, x)), spots(x, r), spots(x, s), grown_more_of(r, s, x, parts, R.and_r(Nat.is_eq(a, b), grown(r, s, parts), y)))

def same_eq(xs: +List<Nat>, ys: +List<Nat>, +y: Yes(same(xs, ys))) -> {xs == ys : +List<Nat>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+b, +s}:
      Empty.absurd({Nil{} == b <> s : +List<Nat>}, M.clash(y))
    case Con{+a, +r} Nil{}:
      Empty.absurd({a <> r == Nil{} : +List<Nat>}, M.clash(y))
    case Con{+a, +r} Con{+b, +s}:
      %A.eq_of_is_eq(a, b, R.and_l(Nat.is_eq(a, b), same(r, s), y)) : {a <> r == _ <> s : +List<Nat>}
      Equal.cong(+List<Nat>, +List<Nat>, z => a <> z, r, s, same_eq(r, s, R.and_r(Nat.is_eq(a, b), same(r, s), y)))

def same_refl(xs: +List<Nat>) -> Yes(same(xs, xs)):
  match xs:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      R.and_i(Nat.is_eq(a, a), same(r, r), A.is_eq_refl(a), same_refl(r))

def grown_refl(xs: +List<Nat>, +parts: +List<G.Part>) -> Yes(grown(xs, xs, parts)):
  match xs:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      R.and_i(Nat.is_eq(a, a), grown(r, r, parts), A.is_eq_refl(a), grown_refl(r, parts))

# ---- Turning a list round, and the jump of the last one ----

# Two sums of the same terms.
def evens(+xs: +List<Nat>, +a: U.Sum, +b: U.Sum, +c: Yes(U.under(U.count(a, Nil{}), U.count(b, Nil{}))), +d: Yes(U.under(U.count(b, Nil{}), U.count(a, Nil{})))) -> {U.value(a, xs) == U.value(b, xs) : Nat}:
  A.le_antisym(U.value(a, xs), U.value(b, xs), U.plain(xs, a, b, c), U.plain(xs, b, a, d))

def spots_rev(+x: Nat, xs: +List<Nat>, +ys: +List<Nat>) -> {spots(x, List.reverse.go(&2, Nat, xs, ys)) == Nat.add(spots(x, xs), spots(x, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      +m = {M.ones(Nat.is_eq(a, x)) : Nat}
      Equal.trans(Nat, spots(x, List.reverse.go(&2, Nat, r, a <> ys)), Nat.add(spots(x, r), Nat.add(m, spots(x, ys))), Nat.add(Nat.add(m, spots(x, r)), spots(x, ys)),
        spots_rev(x, r, a <> ys), evens([spots(x, r), m, spots(x, ys)], U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, U.P{U.P{U.V{1n}, U.V{0n}}, U.V{2n}}, {==}, {==}))

def spots_go(+x: Nat, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {spots(x, M.swap.go(t, h, acc)) == Nat.add(spots(x, t), Nat.add(M.ones(Nat.is_eq(h, x)), spots(x, acc))) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, z => Nat.add(M.ones(Nat.is_eq(h, x)), z), spots(x, List.reverse(&2, Nat, acc)), spots(x, acc), Equal.trans(Nat, spots(x, List.reverse(&2, Nat, acc)), Nat.add(spots(x, acc), 0n), spots(x, acc), spots_rev(x, acc, Nil{}), A.add_zero(spots(x, acc))))
    case Con{+a, +r}:
      +m = {M.ones(Nat.is_eq(h, x)) : Nat}
      +n = {M.ones(Nat.is_eq(a, x)) : Nat}
      Equal.trans(Nat, spots(x, M.swap.go(r, a, h <> acc)), Nat.add(spots(x, r), Nat.add(n, Nat.add(m, spots(x, acc)))), Nat.add(Nat.add(n, spots(x, r)), Nat.add(m, spots(x, acc))),
        spots_go(x, r, a, h <> acc), evens([spots(x, r), n, m, spots(x, acc)], U.P{U.V{0n}, U.P{U.V{1n}, U.P{U.V{2n}, U.V{3n}}}}, U.P{U.P{U.V{1n}, U.V{0n}}, U.P{U.V{2n}, U.V{3n}}}, {==}, {==}))

def spots_swap(+x: Nat, js: +List<Nat>) -> {spots(x, M.swap(js)) == spots(x, js) : Nat}:
  match js:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, spots(x, M.swap.go(t, h, Nil{})), Nat.add(spots(x, t), Nat.add(M.ones(Nat.is_eq(h, x)), 0n)), Nat.add(M.ones(Nat.is_eq(h, x)), spots(x, t)), spots_go(x, t, h, Nil{}),
        evens([spots(x, t), M.ones(Nat.is_eq(h, x))], U.P{U.V{0n}, U.P{U.V{1n}, U.O{}}}, U.P{U.V{1n}, U.V{0n}}, {==}, {==}))
