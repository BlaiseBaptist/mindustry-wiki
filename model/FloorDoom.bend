import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorLead.bend as F
import ./FloorMove.bend as V
import ./FloorQueue.bend as Q
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# A RAW ITEM ON THE WAY OUT IS A FAULT. Once an item other than the product go is at
# the front of belt o, whose end is a sink that wants go, nothing but o's own turn moves
# it, and after at most 29 of these it leaves the print: the design is at fault.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- How far it has come ----

# It is m, 1+m, .. or n+m updates on its way.
def ahead(+c: Maybe<&2, G.Cell>, +go: Nat, n: Nat, +m: Nat) -> Bool:
  match n:
    case 0n:
      V.fronted(c, go, m)
    case 1n+q:
      Bool.or(V.fronted(c, go, m), ahead(c, go, q, 1n+m))

# The same after one update more; with n = 0 it has left.
def nearer(+c: Maybe<&2, G.Cell>, +go: Nat, n: Nat, +m: Nat) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n+q:
      ahead(c, go, q, 1n+m)

def nearer_ahead(+c: Maybe<&2, G.Cell>, +go: Nat, n: Nat, +m: Nat, +y: Yes(nearer(c, go, n, m))) -> Yes(ahead(c, go, n, m)):
  match n:
    case 0n:
      Empty.absurd(Yes(ahead(c, go, 0n, m)), M.clash(y))
    case 1n++q:
      T.or_r(V.fronted(c, go, m), ahead(c, go, q, 1n+m), y)

def ahead_head(+c: Maybe<&2, G.Cell>, +go: Nat, n: Nat, +m: Nat, +y: Yes(V.fronted(c, go, m))) -> Yes(ahead(c, go, n, m)):
  match n:
    case 0n:
      y
    case 1n++q:
      T.or_l(V.fronted(c, go, m), ahead(c, go, q, 1n+m), y)

# ---- What others do ----

def to_line(c: Maybe<&2, G.Cell>, +o: Nat, +go: Nat, +m: Nat, +y: Yes(V.fronted(c, go, m))) -> Yes(F.holds_at(c, F.Watch{o, go, m})):
  match c:
    case Some{G.Belt{load, low, nap}}:
      y
    case None{}:
      Empty.absurd(Yes(F.holds_at(None{}, F.Watch{o, go, m})), M.clash(y))
    case Some{G.Craft{+mk, +hd, +pg, +tn}}:
      Empty.absurd(Yes(F.holds_at(Some{G.Craft{mk, hd, pg, tn}}, F.Watch{o, go, m})), M.clash(y))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(F.holds_at(Some{G.Held{it, fr, gt, ag, ts}}, F.Watch{o, go, m})), M.clash(y))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(F.holds_at(Some{G.Lanes{sn, e1, n1, w1, s1}}, F.Watch{o, go, m})), M.clash(y))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(F.holds_at(Some{G.Stock{hd, tk, tn, bf, ct, hh}}, F.Watch{o, go, m})), M.clash(y))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(F.holds_at(Some{G.Flips{e1, n1, w1, s1}}, F.Watch{o, go, m})), M.clash(y))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(F.holds_at(Some{G.Lift{tm, ls, pp}}, F.Watch{o, go, m})), M.clash(y))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(F.holds_at(Some{G.Tray{ls, ct, fl, cl, wm, tn}}, F.Watch{o, go, m})), M.clash(y))
    case Some{G.Still{}}:
      Empty.absurd(Yes(F.holds_at(Some{G.Still{}}, F.Watch{o, go, m})), M.clash(y))

def of_line(c: Maybe<&2, G.Cell>, +o: Nat, +go: Nat, +m: Nat, +y: Yes(F.holds_at(c, F.Watch{o, go, m}))) -> Yes(V.fronted(c, go, m)):
  match c:
    case Some{G.Belt{load, low, nap}}:
      y
    case None{}:
      Empty.absurd(Yes(V.fronted(None{}, go, m)), M.clash(y))
    case Some{G.Craft{+mk, +hd, +pg, +tn}}:
      Empty.absurd(Yes(V.fronted(Some{G.Craft{mk, hd, pg, tn}}, go, m)), M.clash(y))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(V.fronted(Some{G.Held{it, fr, gt, ag, ts}}, go, m)), M.clash(y))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(V.fronted(Some{G.Lanes{sn, e1, n1, w1, s1}}, go, m)), M.clash(y))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(V.fronted(Some{G.Stock{hd, tk, tn, bf, ct, hh}}, go, m)), M.clash(y))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(V.fronted(Some{G.Flips{e1, n1, w1, s1}}, go, m)), M.clash(y))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(V.fronted(Some{G.Lift{tm, ls, pp}}, go, m)), M.clash(y))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(V.fronted(Some{G.Tray{ls, ct, fl, cl, wm, tn}}, go, m)), M.clash(y))
    case Some{G.Still{}}:
      Empty.absurd(Yes(V.fronted(Some{G.Still{}}, go, m)), M.clash(y))

def ahead_visit(n: Nat, +m: Nat, +o: Nat, +go: Nat, +cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +ne: Yes(Bool.not(Nat.is_eq(i, o))), +y: Yes(ahead(V.look(w, o), go, n, m))) ->
    Yes(ahead(V.look(G.visit(cell, part, parts, t, i, w), o), go, n, m)):
  match n:
    case 0n:
      +v = {G.visit(cell, part, parts, t, i, w) : G.Work}
      of_line(V.look(v, o), o, go, m, F.visit_ok(cell, part, parts, t, i, w, F.Watch{o, go, m}, ne, to_line(V.look(w, o), o, go, m, y)))
    case 1n++q:
      +v = {G.visit(cell, part, parts, t, i, w) : G.Work}
      T.either(V.fronted(V.look(w, o), go, m), ahead(V.look(w, o), go, q, 1n+m), Yes(ahead(V.look(v, o), go, 1n+q, m)), y,
        z => T.or_l(V.fronted(V.look(v, o), go, m), ahead(V.look(v, o), go, q, 1n+m), of_line(V.look(v, o), o, go, m, F.visit_ok(cell, part, parts, t, i, w, F.Watch{o, go, m}, ne, to_line(V.look(w, o), o, go, m, z)))),
        z => T.or_r(V.fronted(V.look(v, o), go, m), ahead(V.look(v, o), go, q, 1n+m), ahead_visit(q, 1n+m, o, go, cell, part, parts, t, i, w, ne, z)))

def ahead_pour(n: Nat, +m: Nat, +o: Nat, +go: Nat, +fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +y: Yes(ahead(V.look(G.work_of(acc), o), go, n, m))) ->
    Yes(ahead(V.look(G.work_of(G.pour(fs, parts, t, levels, acc)), o), go, n, m)):
  match n:
    case 0n:
      +w = {G.work_of(acc) : G.Work}
      +v = {G.work_of(G.pour(fs, parts, t, levels, acc)) : G.Work}
      of_line(V.look(v, o), o, go, m, F.pour_ok(fs, parts, t, levels, acc, F.Watch{o, go, m}, to_line(V.look(w, o), o, go, m, y)))
    case 1n++q:
      +w = {G.work_of(acc) : G.Work}
      +v = {G.work_of(G.pour(fs, parts, t, levels, acc)) : G.Work}
      T.either(V.fronted(V.look(w, o), go, m), ahead(V.look(w, o), go, q, 1n+m), Yes(ahead(V.look(v, o), go, 1n+q, m)), y,
        z => T.or_l(V.fronted(V.look(v, o), go, m), ahead(V.look(v, o), go, q, 1n+m), of_line(V.look(v, o), o, go, m, F.pour_ok(fs, parts, t, levels, acc, F.Watch{o, go, m}, to_line(V.look(w, o), o, go, m, z)))),
        z => T.or_r(V.fronted(V.look(v, o), go, m), ahead(V.look(v, o), go, q, 1n+m), ahead_pour(q, 1n+m, o, go, fs, parts, t, levels, acc, z)))

# ---- Its own turn ----

def bad(w: G.Work) -> Bool:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      Bool.or(lost, wrong)

def bad_of(r: G.Moved) -> Bool:
  match r:
    case G.Moved{c, w}:
      bad(w)

def bad_requeue(gone: Bool, +c: G.Cell, +i: Nat, w: G.Work, +y: Yes(bad(w))) -> Yes(bad(G.requeue(gone, c, i, w))):
  match gone w:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      y

def bad_settle(+i: Nat, r: G.Moved, +y: Yes(bad_of(r))) -> Yes(bad(G.settle(i, r))):
  match r:
    case G.Moved{+c, w}:
      bad_requeue(G.cell_asleep(c), c, i, w, y)

# The order a visit of FloorQueue starts from, with a fault that stays.
def start(w: G.Work, +parts: +List<G.Part>, +b: Bool) -> Q.Queue:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      Q.Queue{done, todo, parts, b}

def stays_same(b: Bool) -> Yes(Q.stays(b, b)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def started(w: G.Work, +parts: +List<G.Part>, +b: Bool, +y: Yes(Q.stays(b, bad(w)))) -> Q.Fit(w, start(w, parts, b)):
  match w:
    case G.Work{cells, +done, +todo, sold, +wrong, +lost}:
      R.and_i(Bool.and(Q.same(done, done), Q.grown(todo, todo, parts)), Q.stays(b, Bool.or(lost, wrong)), R.and_i(Q.same(done, done), Q.grown(todo, todo, parts), Q.same_refl(done), Q.grown_refl(todo, parts)), y)

def start_parts(w: G.Work, +parts: +List<G.Part>, +b: Bool) -> {Q.parts_in(start(w, parts, b)) == parts : +List<G.Part>}:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def bad_line(w: G.Work, w0: G.Work, +parts: +List<G.Part>, +y: Yes(Q.line(w, start(w0, parts, True{})))) -> Yes(bad(w)):
  match w w0:
    case G.Work{cells, +done, +todo, sold, +wrong, +lost} G.Work{cells0, +done0, +todo0, sold0, wrong0, lost0}:
      R.and_r(Bool.and(Q.same(done0, done), Q.grown(todo0, todo, parts)), Bool.or(lost, wrong), y)

def bad_ok(r: G.Moved, +i: Nat, +w0: G.Work, +parts: +List<G.Part>, +y: Yes(Q.ok(r, i, start(w0, parts, True{})))) -> Yes(bad_of(r)):
  match r:
    case G.Moved{c, +v}:
      bad_line(v, w0, parts, R.and_l(Q.line(v, start(w0, parts, True{})), True{}, y))

def out_part(+rot: Game.Rot, +v: Nat) -> Maybe<&2, G.Part>:
  Some{G.Track{18790482, False{}, rot, Some{v}, False{}}}

# At the end of the belt it goes out, which is wrong.
def ship_wrong(b: Bool, w: G.Work, +e: Yes(Bool.not(b))) -> Yes(bad(G.ship(b, w))):
  match b w:
    case True{} w:
      Empty.absurd(Yes(bad(G.ship(True{}, w))), M.clash(e))
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      Q.stays_wrong(True{}, lost)

def goes(+parts: +List<G.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +a: Nat, +w: G.Work, +go: Nat, +ev: {List.get(&2, G.Part, parts, v) == Some{G.Sink{go}} : Maybe<&2, G.Part>}) ->
    {G.exits(True{}, parts, t, B.Lane{o, Some{v}, rot}, a, w) == Some{G.ship(Nat.is_eq(a, go), w)} : Maybe<&2, G.Work>}:
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, v), Some{G.Sink{go}}, ev) :
    {G.sent(G.accepts(3n, parts, G.cells_of(w), Some{v}, _, List.get(&2, G.Cell, G.cells_of(w), v), rot, B.From{o, True{}, False{}, False{}, False{}, False{}}, a), parts, t, Some{v}, rot, B.From{o, True{}, False{}, False{}, False{}, False{}}, a, w) == Some{G.ship(Nat.is_eq(a, go), w)} : Maybe<&2, G.Work>}
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, v), Some{G.Sink{go}}, ev) :
    {Some{G.hand(3n, parts, t, Some{v}, _, List.get(&2, G.Cell, G.cells_of(w), v), rot, B.From{o, True{}, False{}, False{}, False{}, False{}}, a, w)} == Some{G.ship(Nat.is_eq(a, go), w)} : Maybe<&2, G.Work>}
  {==}

# What its turn leaves: a fault, or, before the end, the item one update further.
def moved_on(+c: G.Cell, +v: G.Work, +o: Nat, +go: Nat, +m: Nat, end: Bool) -> Bool:
  match end:
    case True{}:
      bad(v)
    case False{}:
      Bool.and(G.taken(V.look(v, o)), Bool.and(Bool.not(G.cell_asleep(c)), V.fronted(Some{c}, go, 1n+m)))

def moved_of(r: G.Moved, +o: Nat, +go: Nat, +m: Nat, +end: Bool) -> Bool:
  match r:
    case G.Moved{+c, +v}:
      moved_on(c, v, o, go, m, end)

def of_bad(r: G.Moved, +o: Nat, +go: Nat, +m: Nat, +y: Yes(bad_of(r))) -> Yes(moved_of(r, o, go, m, True{})):
  match r:
    case G.Moved{+c, +v}:
      y

def at_next(+a: Nat, +go: Nat, +m: Nat, +tk: Bool, +k: Yes(tk), +y: Yes(Bool.not(Nat.is_eq(a, go)))) -> Yes(Bool.and(tk, Bool.and(True{}, Bool.and(True{}, V.is_at(a, V.spot(1n+m), go, 1n+m))))):
  R.and_i(tk, V.is_at(a, V.spot(1n+m), go, 1n+m), k, R.and_i(Bool.not(Nat.is_eq(a, go)), U32.is_eq(V.spot(1n+m), V.spot(1n+m)), y, M.u32_same(V.spot(1n+m))))

def one_goes(end: Bool, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +a: Nat, +w: G.Work, +go: Nat, +m: Nat, +ev: {List.get(&2, G.Part, parts, v) == Some{G.Sink{go}} : Maybe<&2, G.Part>}, +k: Yes(G.taken(V.look(w, o))), +y: Yes(Bool.not(Nat.is_eq(a, go)))) ->
    Yes(moved_of(G.one.go(G.exits(end, parts, t, B.Lane{o, Some{v}, rot}, a, w), a, V.spot(1n+m), w), o, go, m, end)):
  match end:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, G.exits(True{}, parts, t, B.Lane{o, Some{v}, rot}, a, w), Some{G.ship(Nat.is_eq(a, go), w)}, goes(parts, t, o, v, rot, a, w, go, ev)) : Yes(moved_of(G.one.go(_, a, V.spot(1n+m), w), o, go, m, True{}))
      ship_wrong(Nat.is_eq(a, go), w, y)
    case False{}:
      at_next(a, go, m, G.taken(V.look(w, o)), k, y)

def two_goes(end: Bool, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +a: Nat, +b: Nat, +q: U32, +w: G.Work, +go: Nat, +m: Nat, +ev: {List.get(&2, G.Part, parts, v) == Some{G.Sink{go}} : Maybe<&2, G.Part>}, +k: Yes(G.taken(V.look(w, o))), +y: Yes(Bool.not(Nat.is_eq(a, go)))) ->
    Yes(moved_of(G.two.go(G.exits(end, parts, t, B.Lane{o, Some{v}, rot}, a, w), a, V.spot(1n+m), b, q, 18790482, M.one(), parts, t, B.Lane{o, Some{v}, rot}, w), o, go, m, end)):
  match end:
    case True{}:
      +ln = {B.Lane{o, Some{v}, rot} : B.Lane}
      +x = {G.ship(Nat.is_eq(a, go), w) : G.Work}
      %Equal.sym(Maybe<&2, G.Work>, G.exits(True{}, parts, t, ln, a, w), Some{x}, goes(parts, t, o, v, rot, a, w, go, ev)) : Yes(moved_of(G.two.go(_, a, V.spot(1n+m), b, q, 18790482, M.one(), parts, t, ln, w), o, go, m, True{}))
      +r = {G.move1(b, M.lead(q, 18790482, M.one()), parts, t, ln, x) : G.Moved}
      of_bad(r, o, go, m, bad_ok(r, o, x, parts, Q.move1_ok(b, M.lead(q, 18790482, M.one()), parts, t, ln, x, o, start(x, parts, True{}), started(x, parts, True{}, ship_wrong(Nat.is_eq(a, go), w, y)), start_parts(x, parts, True{}))))
    case False{}:
      +ln = {B.Lane{o, Some{v}, rot} : B.Lane}
      +x = {G.ship(Nat.is_eq(a, go), w) : G.Work}
      at_next(a, go, m, G.taken(V.look(w, o)), k, y)

def three_goes(end: Bool, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +a: Nat, +b: Nat, +q: U32, +c: Nat, +s: U32, +w: G.Work, +go: Nat, +m: Nat, +ev: {List.get(&2, G.Part, parts, v) == Some{G.Sink{go}} : Maybe<&2, G.Part>}, +k: Yes(G.taken(V.look(w, o))), +y: Yes(Bool.not(Nat.is_eq(a, go)))) ->
    Yes(moved_of(G.three.go(G.exits(end, parts, t, B.Lane{o, Some{v}, rot}, a, w), a, V.spot(1n+m), b, q, c, s, 18790482, M.one(), parts, t, B.Lane{o, Some{v}, rot}, w), o, go, m, end)):
  match end:
    case True{}:
      +ln = {B.Lane{o, Some{v}, rot} : B.Lane}
      +x = {G.ship(Nat.is_eq(a, go), w) : G.Work}
      %Equal.sym(Maybe<&2, G.Work>, G.exits(True{}, parts, t, ln, a, w), Some{x}, goes(parts, t, o, v, rot, a, w, go, ev)) : Yes(moved_of(G.three.go(_, a, V.spot(1n+m), b, q, c, s, 18790482, M.one(), parts, t, ln, w), o, go, m, True{}))
      +r = {G.move2(b, M.lead(q, 18790482, M.one()), c, s, 18790482, M.one(), parts, t, ln, x) : G.Moved}
      of_bad(r, o, go, m, bad_ok(r, o, x, parts, Q.move2_ok(b, M.lead(q, 18790482, M.one()), c, s, 18790482, M.one(), parts, t, ln, x, o, start(x, parts, True{}), started(x, parts, True{}, ship_wrong(Nat.is_eq(a, go), w, y)), start_parts(x, parts, True{}))))
    case False{}:
      +ln = {B.Lane{o, Some{v}, rot} : B.Lane}
      +x = {G.ship(Nat.is_eq(a, go), w) : G.Work}
      at_next(a, go, m, G.taken(V.look(w, o)), k, y)

# Whether it reaches the end with its next update.
def due(+m: Nat) -> Bool:
  U32.is_le(M.one(), V.spot(1n+m))

def own_roll(load: G.Load, +low: U32, +nap: Nat, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: G.Work, +go: Nat, +m: Nat, +ev: {List.get(&2, G.Part, parts, v) == Some{G.Sink{go}} : Maybe<&2, G.Part>}, +k: Yes(G.taken(V.look(w, o))), +y: Yes(V.leads(load, go, m))) ->
    Yes(moved_of(G.update(out_part(rot, v), G.Belt{load, low, nap}, parts, t, o, w), o, go, m, due(m))):
  match load:
    case G.Empty{}:
      Empty.absurd(Yes(moved_of(G.update(out_part(rot, v), G.Belt{G.Empty{}, low, nap}, parts, t, o, w), o, go, m, due(m))), M.clash(y))
    case G.One{+a, +p}:
      +na = {Bool.not(Nat.is_eq(a, go)) : Bool}
      %Equal.sym(U32, p, V.spot(m), M.u32_sound(p, V.spot(m), R.and_r(na, U32.is_eq(p, V.spot(m)), y))) : Yes(moved_of(G.move1(a, M.lead(_, 18790482, M.one()), parts, t, B.Lane{o, Some{v}, rot}, w), o, go, m, due(m)))
      one_goes(due(m), parts, t, o, v, rot, a, w, go, m, ev, k, R.and_l(na, U32.is_eq(p, V.spot(m)), y))
    case G.Two{+a, +p, +b, +q}:
      +na = {Bool.not(Nat.is_eq(a, go)) : Bool}
      %Equal.sym(U32, p, V.spot(m), M.u32_sound(p, V.spot(m), R.and_r(na, U32.is_eq(p, V.spot(m)), y))) : Yes(moved_of(G.move2(a, M.lead(_, 18790482, M.one()), b, q, 18790482, M.one(), parts, t, B.Lane{o, Some{v}, rot}, w), o, go, m, due(m)))
      two_goes(due(m), parts, t, o, v, rot, a, b, q, w, go, m, ev, k, R.and_l(na, U32.is_eq(p, V.spot(m)), y))
    case G.Three{+a, +p, +b, +q, +c, +s}:
      +na = {Bool.not(Nat.is_eq(a, go)) : Bool}
      %Equal.sym(U32, p, V.spot(m), M.u32_sound(p, V.spot(m), R.and_r(na, U32.is_eq(p, V.spot(m)), y))) : Yes(moved_of(G.move3(a, M.lead(_, 18790482, M.one()), b, q, c, s, 18790482, M.one(), parts, t, B.Lane{o, Some{v}, rot}, w), o, go, m, due(m)))
      three_goes(due(m), parts, t, o, v, rot, a, b, q, c, s, w, go, m, ev, k, R.and_l(na, U32.is_eq(p, V.spot(m)), y))

def among(+o: Nat, js: +List<Nat>) -> Bool:
  B.has(Q.spots(o, js))

def done_of(w: G.Work) -> +List<Nat>:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      done

def todo_of(w: G.Work) -> +List<Nat>:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      todo

def among_head(+o: Nat, js: +List<Nat>) -> Yes(among(o, o <> js)):
  %Equal.sym(Bool, Nat.is_eq(o, o), True{}, A.is_eq_refl(o)) : Yes(B.has(Nat.add(M.ones(_), Q.spots(o, js))))
  {==}

# After its turn: a fault, or the item one further and o on the list of those done.
def next_ok(end: Bool, +v: G.Work, +o: Nat, +go: Nat, +m: Nat) -> Bool:
  match end:
    case True{}:
      bad(v)
    case False{}:
      Bool.and(V.fronted(V.look(v, o), go, 1n+m), among(o, done_of(v)))

def settle_on(b: Bool, +c: G.Cell, v: G.Work, +o: Nat, +go: Nat, +m: Nat, +e: {G.cell_asleep(c) == b : Bool}, +y: Yes(Bool.and(G.taken(V.look(v, o)), Bool.and(Bool.not(b), V.fronted(Some{c}, go, 1n+m))))) -> Yes(next_ok(False{}, G.requeue(b, c, o, v), o, go, m)):
  match b v:
    case True{} v:
      Empty.absurd(Yes(next_ok(False{}, G.requeue(True{}, c, o, v), o, go, m)), M.clash(R.and_r(G.taken(V.look(v, o)), False{}, y)))
    case False{} G.Work{+cells, +done, todo, sold, wrong, lost}:
      +tk = {G.taken(List.get(&2, G.Cell, cells, o)) : Bool}
      +f = {V.fronted(Some{c}, go, 1n+m) : Bool}
      R.and_i(V.fronted(List.get(&2, G.Cell, List.set(&2, G.Cell, cells, o, c), o), go, 1n+m), among(o, o <> done),
        (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, List.set(&2, G.Cell, cells, o, c), o), Some{c}, V.get_same(cells, o, c, R.and_l(tk, f, y))) : Yes(V.fronted(_, go, 1n+m)); R.and_r(tk, f, y)), among_head(o, done))

def settle_next(end: Bool, r: G.Moved, +o: Nat, +go: Nat, +m: Nat, +y: Yes(moved_of(r, o, go, m, end))) -> Yes(next_ok(end, G.settle(o, r), o, go, m)):
  match end r:
    case True{} G.Moved{+c, +v}:
      bad_requeue(G.cell_asleep(c), c, o, v, y)
    case False{} G.Moved{+c, +v}:
      settle_on(G.cell_asleep(c), c, v, o, go, m, {==}, y)

# o's own visit, with the item at its front.
def own_one(c: Maybe<&2, G.Cell>, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: G.Work, +go: Nat, +m: Nat, +ec: {V.look(w, o) == c : Maybe<&2, G.Cell>}, +ev: {List.get(&2, G.Part, parts, v) == Some{G.Sink{go}} : Maybe<&2, G.Part>}, +y: Yes(V.fronted(c, go, m))) ->
    Yes(next_ok(due(m), G.visit(c, out_part(rot, v), parts, t, o, w), o, go, m)):
  match c:
    case Some{G.Belt{+load, +low, +nap}}:
      settle_next(due(m), G.update(out_part(rot, v), G.Belt{load, low, nap}, parts, t, o, w), o, go, m,
        own_roll(load, low, nap, parts, t, o, v, rot, w, go, m, ev, (%Equal.sym(Maybe<&2, G.Cell>, V.look(w, o), Some{G.Belt{load, low, nap}}, ec) : Yes(G.taken(_)); {==}), R.and_r(Nat.is_lt(nap, 60n), V.leads(load, go, m), y)))
    case None{}:
      Empty.absurd(Yes(next_ok(due(m), G.visit(None{}, out_part(rot, v), parts, t, o, w), o, go, m)), M.clash(y))
    case Some{G.Craft{+mk, +hd, +pg, +tn}}:
      Empty.absurd(Yes(next_ok(due(m), G.visit(Some{G.Craft{mk, hd, pg, tn}}, out_part(rot, v), parts, t, o, w), o, go, m)), M.clash(y))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(next_ok(due(m), G.visit(Some{G.Held{it, fr, gt, ag, ts}}, out_part(rot, v), parts, t, o, w), o, go, m)), M.clash(y))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(next_ok(due(m), G.visit(Some{G.Lanes{sn, e1, n1, w1, s1}}, out_part(rot, v), parts, t, o, w), o, go, m)), M.clash(y))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(next_ok(due(m), G.visit(Some{G.Stock{hd, tk, tn, bf, ct, hh}}, out_part(rot, v), parts, t, o, w), o, go, m)), M.clash(y))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(next_ok(due(m), G.visit(Some{G.Flips{e1, n1, w1, s1}}, out_part(rot, v), parts, t, o, w), o, go, m)), M.clash(y))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(next_ok(due(m), G.visit(Some{G.Lift{tm, ls, pp}}, out_part(rot, v), parts, t, o, w), o, go, m)), M.clash(y))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(next_ok(due(m), G.visit(Some{G.Tray{ls, ct, fl, cl, wm, tn}}, out_part(rot, v), parts, t, o, w), o, go, m)), M.clash(y))
    case Some{G.Still{}}:
      Empty.absurd(Yes(next_ok(due(m), G.visit(Some{G.Still{}}, out_part(rot, v), parts, t, o, w), o, go, m)), M.clash(y))

# After its turn: a fault, or nearer to the end.
def gone_on(+v: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat) -> Bool:
  Bool.or(bad(v), Bool.and(nearer(V.look(v, o), go, n, m), among(o, done_of(v))))

# At place 28 the next update is the last.
def due_last() -> {due(28n) == True{} : Bool}:
  {==}

def last_step(n: Nat, +m: Nat, +e: {Nat.add(m, n) == 28n : Nat}, +z: Yes(Nat.is_eq(n, 0n))) -> {due(m) == True{} : Bool}:
  match n:
    case 0n:
      %Equal.sym(Nat, m, 28n, Equal.trans(Nat, m, Nat.add(m, 0n), 28n, Equal.sym(Nat, Nat.add(m, 0n), m, A.add_zero(m)), e)) : {due(_) == True{} : Bool}
      due_last()
    case 1n+q:
      Empty.absurd({due(m) == True{} : Bool}, M.clash(z))

def one_on(end: Bool, n: Nat, +v: G.Work, +o: Nat, +go: Nat, +m: Nat, +z: {Bool.or(Bool.not(Nat.is_eq(n, 0n)), end) == True{} : Bool}, +y: Yes(next_ok(end, v, o, go, m))) -> Yes(gone_on(v, o, go, n, m)):
  match end n:
    case True{} +n:
      T.or_l(bad(v), Bool.and(nearer(V.look(v, o), go, n, m), among(o, done_of(v))), y)
    case False{} 0n:
      Empty.absurd(Yes(gone_on(v, o, go, 0n, m)), M.clash(z))
    case False{} 1n++q:
      +f = {V.fronted(V.look(v, o), go, 1n+m) : Bool}
      +h = {among(o, done_of(v)) : Bool}
      T.or_r(bad(v), Bool.and(ahead(V.look(v, o), go, q, 1n+m), h), R.and_i(ahead(V.look(v, o), go, q, 1n+m), h, ahead_head(V.look(v, o), go, q, 1n+m, R.and_l(f, h, y)), R.and_r(f, h, y)))

def last_or(n: Nat, +m: Nat, +e: {Nat.add(m, n) == 28n : Nat}) -> {Bool.or(Bool.not(Nat.is_eq(n, 0n)), due(m)) == True{} : Bool}:
  match n:
    case 0n:
      last_step(0n, m, e, {==})
    case 1n+q:
      {==}

def deeper(+v: G.Work, +o: Nat, +go: Nat, +q: Nat, +m: Nat, +y: Yes(gone_on(v, o, go, q, 1n+m))) -> Yes(gone_on(v, o, go, 1n+q, m)):
  +h = {among(o, done_of(v)) : Bool}
  +a = {nearer(V.look(v, o), go, q, 1n+m) : Bool}
  +b = {ahead(V.look(v, o), go, q, 1n+m) : Bool}
  T.either(bad(v), Bool.and(a, h), Yes(gone_on(v, o, go, 1n+q, m)), y, z => T.or_l(bad(v), Bool.and(b, h), z),
    +z => T.or_r(bad(v), Bool.and(b, h), R.and_i(b, h, nearer_ahead(V.look(v, o), go, q, 1n+m, R.and_l(a, h, z)), R.and_r(a, h, z))))

def own_turn(n: Nat, +m: Nat, +e: {Nat.add(m, n) == 28n : Nat}, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: G.Work, +go: Nat, +ev: {List.get(&2, G.Part, parts, v) == Some{G.Sink{go}} : Maybe<&2, G.Part>}, +y: Yes(ahead(V.look(w, o), go, n, m))) ->
    Yes(gone_on(G.visit(V.look(w, o), out_part(rot, v), parts, t, o, w), o, go, n, m)):
  match n:
    case 0n:
      one_on(due(m), 0n, G.visit(V.look(w, o), out_part(rot, v), parts, t, o, w), o, go, m, last_or(0n, m, e), own_one(V.look(w, o), parts, t, o, v, rot, w, go, m, {==}, ev, y))
    case 1n++q:
      +u = {G.visit(V.look(w, o), out_part(rot, v), parts, t, o, w) : G.Work}
      T.either(V.fronted(V.look(w, o), go, m), ahead(V.look(w, o), go, q, 1n+m), Yes(gone_on(u, o, go, 1n+q, m)), y,
        z => one_on(due(m), 1n+q, u, o, go, m, {==}, own_one(V.look(w, o), parts, t, o, v, rot, w, go, m, {==}, ev, z)),
        z => deeper(u, o, go, q, m, own_turn(q, 1n+m, Equal.trans(Nat, 1n+Nat.add(m, q), Nat.add(m, 1n+q), 28n, Equal.sym(Nat, Nat.add(m, 1n+q), 1n+Nat.add(m, q), A.add_succ(m, q)), e), parts, t, o, v, rot, w, go, ev, z)))

# ---- The order through a visit ----

def more_has(a: Nat, b: Nat, +h: Yes(B.has(a)), +l: Yes(Nat.is_le(a, b))) -> Yes(B.has(b)):
  A.lt_le_trans(0n, a, b, h, l)

def queue_done(w: G.Work, w0: G.Work, +o: Nat, +parts: +List<G.Part>, +b: Bool, +y: Yes(Q.line(w, start(w0, parts, b))), +h: Yes(among(o, done_of(w0)))) -> Yes(among(o, done_of(w))):
  match w w0:
    case G.Work{cells, +done, +todo, sold, +wrong, +lost} G.Work{cells0, +done0, +todo0, sold0, wrong0, lost0}:
      +a = {Q.same(done0, done) : Bool}
      +g = {Q.grown(todo0, todo, parts) : Bool}
      %Q.same_eq(done0, done, R.and_l(a, g, R.and_l(Bool.and(a, g), Q.stays(b, Bool.or(lost, wrong)), y))) : Yes(among(o, _))
      h

def queue_todo(w: G.Work, w0: G.Work, +o: Nat, +parts: +List<G.Part>, +b: Bool, +y: Yes(Q.line(w, start(w0, parts, b))), +h: Yes(among(o, todo_of(w0)))) -> Yes(among(o, todo_of(w))):
  match w w0:
    case G.Work{cells, +done, +todo, sold, +wrong, +lost} G.Work{cells0, +done0, +todo0, sold0, wrong0, lost0}:
      +a = {Q.same(done0, done) : Bool}
      +g = {Q.grown(todo0, todo, parts) : Bool}
      more_has(Q.spots(o, todo0), Q.spots(o, todo), h, Q.grown_more_of(todo0, todo, o, parts, R.and_r(a, g, R.and_l(Bool.and(a, g), Q.stays(b, Bool.or(lost, wrong)), y))))

def requeue_done(gone: Bool, +c: G.Cell, +i: Nat, v: G.Work, +o: Nat, +h: Yes(among(o, done_of(v)))) -> Yes(among(o, done_of(G.requeue(gone, c, i, v)))):
  match gone v:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      h
    case False{} G.Work{cells, +done, todo, sold, wrong, lost}:
      more_has(Q.spots(o, done), Nat.add(M.ones(Nat.is_eq(i, o)), Q.spots(o, done)), h, A.le_add_l(M.ones(Nat.is_eq(i, o)), Q.spots(o, done)))

def requeue_todo(gone: Bool, +c: G.Cell, +i: Nat, v: G.Work, +o: Nat, +h: Yes(among(o, todo_of(v)))) -> Yes(among(o, todo_of(G.requeue(gone, c, i, v)))):
  match gone v:
    case True{} G.Work{cells, done, +todo, sold, wrong, lost}:
      %Equal.sym(Nat, Q.spots(o, M.swap(todo)), Q.spots(o, todo), Q.spots_swap(o, todo)) : Yes(B.has(_))
      h
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      h

def settle_done(+i: Nat, r: G.Moved, +w0: G.Work, +o: Nat, +parts: +List<G.Part>, +b: Bool, +y: Yes(Q.ok(r, i, start(w0, parts, b))), +h: Yes(among(o, done_of(w0)))) -> Yes(among(o, done_of(G.settle(i, r)))):
  match r:
    case G.Moved{+c, +v}:
      requeue_done(G.cell_asleep(c), c, i, v, o, queue_done(v, w0, o, parts, b, R.and_l(Q.line(v, start(w0, parts, b)), True{}, y), h))

def settle_todo(+i: Nat, r: G.Moved, +w0: G.Work, +o: Nat, +parts: +List<G.Part>, +b: Bool, +y: Yes(Q.ok(r, i, start(w0, parts, b))), +h: Yes(among(o, todo_of(w0)))) -> Yes(among(o, todo_of(G.settle(i, r)))):
  match r:
    case G.Moved{+c, +v}:
      requeue_todo(G.cell_asleep(c), c, i, v, o, queue_todo(v, w0, o, parts, b, R.and_l(Q.line(v, start(w0, parts, b)), True{}, y), h))

# What FloorQueue says of any update.
def any_update(+part: Maybe<&2, G.Part>, +c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +b: Bool, +s: Yes(Q.stays(b, bad(w)))) -> Yes(Q.ok(G.update(part, c, parts, t, i, w), i, start(w, parts, b))):
  Q.update_ok(part, c, parts, t, i, w, start(w, parts, b), {==}, started(w, parts, b, s), start_parts(w, parts, b))

def visit_done(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +o: Nat, +h: Yes(among(o, done_of(w)))) -> Yes(among(o, done_of(G.visit(cell, part, parts, t, i, w)))):
  match cell w:
    case None{} G.Work{cells, +done, todo, sold, wrong, lost}:
      more_has(Q.spots(o, done), Nat.add(M.ones(Nat.is_eq(i, o)), Q.spots(o, done)), h, A.le_add_l(M.ones(Nat.is_eq(i, o)), Q.spots(o, done)))
    case Some{+c} +w:
      settle_done(i, G.update(part, c, parts, t, i, w), w, o, parts, False{}, any_update(part, c, parts, t, i, w, False{}, {==}), h)

def visit_todo(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +o: Nat, +h: Yes(among(o, todo_of(w)))) -> Yes(among(o, todo_of(G.visit(cell, part, parts, t, i, w)))):
  match cell w:
    case None{} G.Work{cells, done, todo, sold, wrong, lost}:
      h
    case Some{+c} +w:
      settle_todo(i, G.update(part, c, parts, t, i, w), w, o, parts, False{}, any_update(part, c, parts, t, i, w, False{}, {==}), h)

def is_bad(b: Bool, +w: Bool, +y: Yes(b), +e: {b == w : Bool}) -> Yes(w):
  %e : Yes(_)
  y

# A fault stays one.
def visit_bad(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +h: Yes(bad(w))) -> Yes(bad(G.visit(cell, part, parts, t, i, w))):
  match cell w:
    case None{} G.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case Some{+c} +w:
      bad_settle(i, G.update(part, c, parts, t, i, w), bad_ok(G.update(part, c, parts, t, i, w), i, w, parts, any_update(part, c, parts, t, i, w, True{}, h)))

# ---- A tick ----

# At any time in a tick: a fault, or o has its turn before it with the item ahead, or
# behind it with the item nearer to the end.
def rides(w: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat) -> Bool:
  match w:
    case G.Work{+cells, +done, +todo, sold, +wrong, +lost}:
      Bool.or(Bool.or(lost, wrong), Bool.or(Bool.and(ahead(List.get(&2, G.Cell, cells, o), go, n, m), among(o, todo)), Bool.and(nearer(List.get(&2, G.Cell, cells, o), go, n, m), among(o, done))))

def ride1(w: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat, y: Yes(bad(w))) -> Yes(rides(w, o, go, n, m)):
  match w:
    case G.Work{+cells, +done, +todo, sold, +wrong, +lost}:
      T.or_l(Bool.or(lost, wrong), Bool.or(Bool.and(ahead(List.get(&2, G.Cell, cells, o), go, n, m), among(o, todo)), Bool.and(nearer(List.get(&2, G.Cell, cells, o), go, n, m), among(o, done))), y)

def ride2(w: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat, y: Yes(ahead(V.look(w, o), go, n, m)), z: Yes(among(o, todo_of(w)))) -> Yes(rides(w, o, go, n, m)):
  match w:
    case G.Work{+cells, +done, +todo, sold, +wrong, +lost}:
      +a = {Bool.and(ahead(List.get(&2, G.Cell, cells, o), go, n, m), among(o, todo)) : Bool}
      +b = {Bool.and(nearer(List.get(&2, G.Cell, cells, o), go, n, m), among(o, done)) : Bool}
      T.or_r(Bool.or(lost, wrong), Bool.or(a, b), T.or_l(a, b, R.and_i(ahead(List.get(&2, G.Cell, cells, o), go, n, m), among(o, todo), y, z)))

def ride3(w: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat, y: Yes(nearer(V.look(w, o), go, n, m)), z: Yes(among(o, done_of(w)))) -> Yes(rides(w, o, go, n, m)):
  match w:
    case G.Work{+cells, +done, +todo, sold, +wrong, +lost}:
      +a = {Bool.and(ahead(List.get(&2, G.Cell, cells, o), go, n, m), among(o, todo)) : Bool}
      +b = {Bool.and(nearer(List.get(&2, G.Cell, cells, o), go, n, m), among(o, done)) : Bool}
      T.or_r(Bool.or(lost, wrong), Bool.or(a, b), T.or_r(a, b, R.and_i(nearer(List.get(&2, G.Cell, cells, o), go, n, m), among(o, done), y, z)))

def ride_on(+w: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat, y: Yes(gone_on(w, o, go, n, m))) -> Yes(rides(w, o, go, n, m)):
  +a = {nearer(V.look(w, o), go, n, m) : Bool}
  +b = {among(o, done_of(w)) : Bool}
  T.either(bad(w), Bool.and(a, b), Yes(rides(w, o, go, n, m)), y, z => ride1(w, o, go, n, m, z), +z => ride3(w, o, go, n, m, R.and_l(a, b, z), R.and_r(a, b, z)))

def near_visit(n: Nat, +m: Nat, +o: Nat, +go: Nat, +cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +ne: Yes(Bool.not(Nat.is_eq(i, o))), y: Yes(nearer(V.look(w, o), go, n, m))) ->
    Yes(nearer(V.look(G.visit(cell, part, parts, t, i, w), o), go, n, m)):
  match n:
    case 0n:
      Empty.absurd(Yes(nearer(V.look(G.visit(cell, part, parts, t, i, w), o), go, 0n, m)), M.clash(y))
    case 1n++q:
      ahead_visit(q, 1n+m, o, go, cell, part, parts, t, i, w, ne, y)

# What stands at o and behind it.
def Chute(+o: Nat, +go: Nat, +rot: Game.Rot, +v: Nat, +parts: +List<G.Part>) -> Data:
  Sigma<&2, &2, {List.get(&2, G.Part, parts, o) == out_part(rot, v) : Maybe<&2, G.Part>}, x => {List.get(&2, G.Part, parts, v) == Some{G.Sink{go}} : Maybe<&2, G.Part>}>

def own_at(+n: Nat, +m: Nat, +e: {Nat.add(m, n) == 28n : Nat}, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +o: Nat, +v: Nat, +rot: Game.Rot, +w: G.Work, +go: Nat, st: Chute(o, go, rot, v, parts), +q: {i == o : Nat}, +y: Yes(ahead(V.look(w, o), go, n, m))) ->
    Yes(rides(G.visit(V.look(w, i), List.get(&2, G.Part, parts, i), parts, t, i, w), o, go, n, m)):
  (+ep, +ev) = st
  %Equal.sym(Nat, i, o, q) : Yes(rides(G.visit(V.look(w, _), List.get(&2, G.Part, parts, _), parts, t, _, w), o, go, n, m))
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, o), out_part(rot, v), ep) : Yes(rides(G.visit(V.look(w, o), _, parts, t, o, w), o, go, n, m))
  ride_on(G.visit(V.look(w, o), out_part(rot, v), parts, t, o, w), o, go, n, m, own_turn(n, m, e, parts, t, o, v, rot, w, go, ev, y))

def tail_has(+i: Nat, +o: Nat, js: +List<Nat>, +e: {Nat.is_eq(i, o) == False{} : Bool}, +y: Yes(among(o, i <> js))) -> Yes(among(o, js)):
  %e : Yes(B.has(Nat.add(M.ones(_), Q.spots(o, js))))
  y

def ride_visit(b: Bool, +n: Nat, +m: Nat, +e: {Nat.add(m, n) == 28n : Nat}, +cells: +List<G.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +go: Nat,
  +st: Chute(o, go, rot, v, parts), +q: {Nat.is_eq(i, o) == b : Bool}, +y: Yes(rides(G.Work{cells, done, i <> rest, sold, wrong, lost}, o, go, n, m))) ->
    Yes(rides(G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, rest, sold, wrong, lost}), o, go, n, m)):
  match b:
    case True{}:
      +w = {G.Work{cells, done, rest, sold, wrong, lost} : G.Work}
      +cell = {List.get(&2, G.Cell, cells, i) : Maybe<&2, G.Cell>}
      +part = {List.get(&2, G.Part, parts, i) : Maybe<&2, G.Part>}
      +u = {G.visit(cell, part, parts, t, i, w) : G.Work}
      +a1 = {ahead(List.get(&2, G.Cell, cells, o), go, n, m) : Bool}
      +a2 = {among(o, i <> rest) : Bool}
      +b1 = {nearer(List.get(&2, G.Cell, cells, o), go, n, m) : Bool}
      +b2 = {among(o, done) : Bool}
      T.either(Bool.or(lost, wrong), Bool.or(Bool.and(a1, a2), Bool.and(b1, b2)), Yes(rides(u, o, go, n, m)), y, z => ride1(u, o, go, n, m, visit_bad(cell, part, parts, t, i, w, z)),
        x => T.either(Bool.and(a1, a2), Bool.and(b1, b2), Yes(rides(u, o, go, n, m)), x,
          z => own_at(n, m, e, parts, t, i, o, v, rot, w, go, st, A.eq_of_is_eq(i, o, q), R.and_l(a1, a2, z)),
          z => own_at(n, m, e, parts, t, i, o, v, rot, w, go, st, A.eq_of_is_eq(i, o, q), nearer_ahead(List.get(&2, G.Cell, cells, o), go, n, m, R.and_l(b1, b2, z)))))
    case False{}:
      +w = {G.Work{cells, done, rest, sold, wrong, lost} : G.Work}
      +cell = {List.get(&2, G.Cell, cells, i) : Maybe<&2, G.Cell>}
      +part = {List.get(&2, G.Part, parts, i) : Maybe<&2, G.Part>}
      +u = {G.visit(cell, part, parts, t, i, w) : G.Work}
      +a1 = {ahead(List.get(&2, G.Cell, cells, o), go, n, m) : Bool}
      +a2 = {among(o, i <> rest) : Bool}
      +b1 = {nearer(List.get(&2, G.Cell, cells, o), go, n, m) : Bool}
      +b2 = {among(o, done) : Bool}
      +ne = {(%Equal.sym(Bool, Nat.is_eq(i, o), False{}, q) : Yes(Bool.not(_)); {==}) : Yes(Bool.not(Nat.is_eq(i, o)))}
      T.either(Bool.or(lost, wrong), Bool.or(Bool.and(a1, a2), Bool.and(b1, b2)), Yes(rides(u, o, go, n, m)), y, z => ride1(u, o, go, n, m, visit_bad(cell, part, parts, t, i, w, z)),
        x => T.either(Bool.and(a1, a2), Bool.and(b1, b2), Yes(rides(u, o, go, n, m)), x,
          +z => ride2(u, o, go, n, m, ahead_visit(n, m, o, go, cell, part, parts, t, i, w, ne, R.and_l(a1, a2, z)), visit_todo(cell, part, parts, t, i, w, o, tail_has(i, o, rest, q, R.and_r(a1, a2, z)))),
          +z => ride3(u, o, go, n, m, near_visit(n, m, o, go, cell, part, parts, t, i, w, ne, R.and_l(b1, b2, z)), visit_done(cell, part, parts, t, i, w, o, R.and_r(b1, b2, z)))))

# After the run: a fault, or the item is nearer to the end and o in the order.
def ran_on(w: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat) -> Bool:
  match w:
    case G.Work{+cells, +done, +todo, sold, +wrong, +lost}:
      Bool.or(Bool.or(lost, wrong), Bool.and(nearer(List.get(&2, G.Cell, cells, o), go, n, m), among(o, List.reverse.go(&2, Nat, done, todo))))

def ran_end(+cells: +List<G.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +o: Nat, +go: Nat, +n: Nat, +m: Nat, +y: Yes(rides(G.Work{cells, done, Nil{}, sold, wrong, lost}, o, go, n, m))) -> Yes(ran_on(G.Work{cells, done, Nil{}, sold, wrong, lost}, o, go, n, m)):
  +a = {ahead(List.get(&2, G.Cell, cells, o), go, n, m) : Bool}
  +b = {nearer(List.get(&2, G.Cell, cells, o), go, n, m) : Bool}
  +c = {among(o, done) : Bool}
  +d = {among(o, List.reverse.go(&2, Nat, done, Nil{})) : Bool}
  T.either(Bool.or(lost, wrong), Bool.or(Bool.and(a, False{}), Bool.and(b, c)), Yes(Bool.or(Bool.or(lost, wrong), Bool.and(b, d))), y, z => T.or_l(Bool.or(lost, wrong), Bool.and(b, d), z),
    x => T.either(Bool.and(a, False{}), Bool.and(b, c), Yes(Bool.or(Bool.or(lost, wrong), Bool.and(b, d))), x, z => Empty.absurd(Yes(Bool.or(Bool.or(lost, wrong), Bool.and(b, d))), M.clash(R.and_r(a, False{}, z))),
      +z => T.or_r(Bool.or(lost, wrong), Bool.and(b, d), R.and_i(b, d, R.and_l(b, c, z),
        (%Equal.sym(Nat, Q.spots(o, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(Q.spots(o, done), 0n), Q.spots_rev(o, done, Nil{})) : Yes(B.has(_)); %Equal.sym(Nat, Nat.add(Q.spots(o, done), 0n), Q.spots(o, done), A.add_zero(Q.spots(o, done))) : Yes(B.has(_)); R.and_r(b, c, z))))))

def ride_run(fuel: Nat, +n: Nat, +m: Nat, +e: {Nat.add(m, n) == 28n : Nat}, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +o: Nat, +v: Nat, +rot: Game.Rot, +go: Nat, +st: Chute(o, go, rot, v, parts), +y: Yes(rides(w, o, go, n, m))) -> Yes(ran_on(G.run(fuel, parts, t, w), o, go, n, m)):
  match fuel w:
    case 0n G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ran_end(cells, done, sold, wrong, lost, o, go, n, m, y)
    case 0n G.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      {==}
    case 1n+f G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ran_end(cells, done, sold, wrong, lost, o, go, n, m, y)
    case 1n+f G.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      ride_run(f, n, m, e, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, rest, sold, wrong, lost}), o, v, rot, go, st, ride_visit(Nat.is_eq(i, o), n, m, e, cells, done, i, rest, sold, wrong, lost, parts, t, o, v, rot, go, st, {==}, y))

# ---- The tick in which it comes onto o ----

# o may have had its turn already; the item is ahead all the same.
def lies(w: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat) -> Bool:
  match w:
    case G.Work{+cells, +done, +todo, sold, +wrong, +lost}:
      Bool.or(Bool.or(lost, wrong), Bool.and(ahead(List.get(&2, G.Cell, cells, o), go, n, m), Bool.or(among(o, todo), among(o, done))))

def lie1(w: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat, y: Yes(bad(w))) -> Yes(lies(w, o, go, n, m)):
  match w:
    case G.Work{+cells, +done, +todo, sold, +wrong, +lost}:
      T.or_l(Bool.or(lost, wrong), Bool.and(ahead(List.get(&2, G.Cell, cells, o), go, n, m), Bool.or(among(o, todo), among(o, done))), y)

def lie2(w: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat, y: Yes(ahead(V.look(w, o), go, n, m)), z: Yes(Bool.or(among(o, todo_of(w)), among(o, done_of(w))))) -> Yes(lies(w, o, go, n, m)):
  match w:
    case G.Work{+cells, +done, +todo, sold, +wrong, +lost}:
      +a = {ahead(List.get(&2, G.Cell, cells, o), go, n, m) : Bool}
      +b = {Bool.or(among(o, todo), among(o, done)) : Bool}
      T.or_r(Bool.or(lost, wrong), Bool.and(a, b), R.and_i(a, b, y, z))

def lie_ride(w: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat, +y: Yes(rides(w, o, go, n, m))) -> Yes(lies(w, o, go, n, m)):
  match w:
    case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      +w = {G.Work{cells, done, todo, sold, wrong, lost} : G.Work}
      +c = {List.get(&2, G.Cell, cells, o) : Maybe<&2, G.Cell>}
      +a1 = {ahead(c, go, n, m) : Bool}
      +a2 = {among(o, todo) : Bool}
      +b1 = {nearer(c, go, n, m) : Bool}
      +b2 = {among(o, done) : Bool}
      T.either(Bool.or(lost, wrong), Bool.or(Bool.and(a1, a2), Bool.and(b1, b2)), Yes(lies(w, o, go, n, m)), y, z => lie1(w, o, go, n, m, z),
        x => T.either(Bool.and(a1, a2), Bool.and(b1, b2), Yes(lies(w, o, go, n, m)), x, +z => lie2(w, o, go, n, m, R.and_l(a1, a2, z), T.or_l(a2, b2, R.and_r(a1, a2, z))),
          +z => lie2(w, o, go, n, m, nearer_ahead(c, go, n, m, R.and_l(b1, b2, z)), T.or_r(a2, b2, R.and_r(b1, b2, z)))))

def lie_visit(b: Bool, +n: Nat, +m: Nat, +e: {Nat.add(m, n) == 28n : Nat}, +cells: +List<G.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +go: Nat,
  +st: Chute(o, go, rot, v, parts), +q: {Nat.is_eq(i, o) == b : Bool}, +y: Yes(lies(G.Work{cells, done, i <> rest, sold, wrong, lost}, o, go, n, m))) ->
    Yes(lies(G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, rest, sold, wrong, lost}), o, go, n, m)):
  match b:
    case True{}:
      +w = {G.Work{cells, done, rest, sold, wrong, lost} : G.Work}
      +cell = {List.get(&2, G.Cell, cells, i) : Maybe<&2, G.Cell>}
      +part = {List.get(&2, G.Part, parts, i) : Maybe<&2, G.Part>}
      +u = {G.visit(cell, part, parts, t, i, w) : G.Work}
      +a1 = {ahead(List.get(&2, G.Cell, cells, o), go, n, m) : Bool}
      +a2 = {among(o, i <> rest) : Bool}
      +b2 = {among(o, done) : Bool}
      T.either(Bool.or(lost, wrong), Bool.and(a1, Bool.or(a2, b2)), Yes(lies(u, o, go, n, m)), y, z => lie1(u, o, go, n, m, visit_bad(cell, part, parts, t, i, w, z)),
        x => lie_ride(u, o, go, n, m, own_at(n, m, e, parts, t, i, o, v, rot, w, go, st, A.eq_of_is_eq(i, o, q), R.and_l(a1, Bool.or(a2, b2), x))))
    case False{}:
      +w = {G.Work{cells, done, rest, sold, wrong, lost} : G.Work}
      +cell = {List.get(&2, G.Cell, cells, i) : Maybe<&2, G.Cell>}
      +part = {List.get(&2, G.Part, parts, i) : Maybe<&2, G.Part>}
      +u = {G.visit(cell, part, parts, t, i, w) : G.Work}
      +a1 = {ahead(List.get(&2, G.Cell, cells, o), go, n, m) : Bool}
      +a2 = {among(o, i <> rest) : Bool}
      +b2 = {among(o, done) : Bool}
      +ne = {(%Equal.sym(Bool, Nat.is_eq(i, o), False{}, q) : Yes(Bool.not(_)); {==}) : Yes(Bool.not(Nat.is_eq(i, o)))}
      T.either(Bool.or(lost, wrong), Bool.and(a1, Bool.or(a2, b2)), Yes(lies(u, o, go, n, m)), y, z => lie1(u, o, go, n, m, visit_bad(cell, part, parts, t, i, w, z)),
        +x => lie2(u, o, go, n, m, ahead_visit(n, m, o, go, cell, part, parts, t, i, w, ne, R.and_l(a1, Bool.or(a2, b2), x)),
          T.either(a2, b2, Yes(Bool.or(among(o, todo_of(u)), among(o, done_of(u)))), R.and_r(a1, Bool.or(a2, b2), x),
            z => T.or_l(among(o, todo_of(u)), among(o, done_of(u)), visit_todo(cell, part, parts, t, i, w, o, tail_has(i, o, rest, q, z))),
            z => T.or_r(among(o, todo_of(u)), among(o, done_of(u)), visit_done(cell, part, parts, t, i, w, o, z)))))

def lain_on(w: G.Work, +o: Nat, +go: Nat, +n: Nat, +m: Nat) -> Bool:
  match w:
    case G.Work{+cells, +done, +todo, sold, +wrong, +lost}:
      Bool.or(Bool.or(lost, wrong), Bool.and(ahead(List.get(&2, G.Cell, cells, o), go, n, m), among(o, List.reverse.go(&2, Nat, done, todo))))

def lain_end(+cells: +List<G.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +o: Nat, +go: Nat, +n: Nat, +m: Nat, +y: Yes(lies(G.Work{cells, done, Nil{}, sold, wrong, lost}, o, go, n, m))) -> Yes(lain_on(G.Work{cells, done, Nil{}, sold, wrong, lost}, o, go, n, m)):
  +a = {ahead(List.get(&2, G.Cell, cells, o), go, n, m) : Bool}
  +c = {among(o, done) : Bool}
  +d = {among(o, List.reverse.go(&2, Nat, done, Nil{})) : Bool}
  T.either(Bool.or(lost, wrong), Bool.and(a, c), Yes(Bool.or(Bool.or(lost, wrong), Bool.and(a, d))), y, z => T.or_l(Bool.or(lost, wrong), Bool.and(a, d), z),
      +z => T.or_r(Bool.or(lost, wrong), Bool.and(a, d), R.and_i(a, d, R.and_l(a, c, z),
        (%Equal.sym(Nat, Q.spots(o, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(Q.spots(o, done), 0n), Q.spots_rev(o, done, Nil{})) : Yes(B.has(_)); %Equal.sym(Nat, Nat.add(Q.spots(o, done), 0n), Q.spots(o, done), A.add_zero(Q.spots(o, done))) : Yes(B.has(_)); R.and_r(a, c, z)))))

def lie_run(fuel: Nat, +n: Nat, +m: Nat, +e: {Nat.add(m, n) == 28n : Nat}, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +o: Nat, +v: Nat, +rot: Game.Rot, +go: Nat, +st: Chute(o, go, rot, v, parts), +y: Yes(lies(w, o, go, n, m))) -> Yes(lain_on(G.run(fuel, parts, t, w), o, go, n, m)):
  match fuel w:
    case 0n G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      lain_end(cells, done, sold, wrong, lost, o, go, n, m, y)
    case 0n G.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      {==}
    case 1n+f G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      lain_end(cells, done, sold, wrong, lost, o, go, n, m, y)
    case 1n+f G.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      lie_run(f, n, m, e, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, rest, sold, wrong, lost}), o, v, rot, go, st, lie_visit(Nat.is_eq(i, o), n, m, e, cells, done, i, rest, sold, wrong, lost, parts, t, o, v, rot, go, st, {==}, y))
