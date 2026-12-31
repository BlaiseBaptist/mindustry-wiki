import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorFlood.bend as FL
import ./FloorFlow.bend as O
import ./FloorKind.bend as KD
import ./FloorLess.bend as Z
import ./FloorLift.bend as V
import ./FloorMade.bend as D
import ./FloorPlan.bend as N
import ./FloorRoom.bend as R
import ./FloorShape.bend as Sh
import ./FloorStill.bend as F
import ./FloorStir.bend as ST
import ./FloorSums.bend as U
import ./FloorTick.bend as K
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M

# A MACHINE WHOSE PRODUCT CAN'T LEAVE makes nothing in the long run: what it made
# stays with it (and with the one block beside it that takes it), and there is room
# for so much only. The counting of FloorTick goes on without it, up to what those
# two places (ns) count (FloorPlan.kept).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def Two(A: Data, B: Data) -> Data:
  M.Both(A, B)

# ---- The two places' own visits ----

# What such a visit leaves of the queue.
def Left(x: G.Moved, +u: D.Crew, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat) -> Data:
  match x:
    case G.Moved{c, +v}:
      Two({ST.sold_of(v) == sold : Nat}, Two({ST.done_of(v) == done : +List<Nat>}, Le(D.turns(u, D.todo_of(v)), D.turns(u, r))))

def cancel_l(+a: Nat, +b: Nat, +c: Nat, y: Le(Nat.add(a, b), Nat.add(a, c))) -> Le(b, c):
  U.by([a, b, c], U.V{1n}, U.V{2n}, U.P{U.V{0n}, U.V{1n}}, U.P{U.V{0n}, U.V{2n}}, {==}, y)

def done_same(v: G.Work) -> {D.done_of(v) == ST.done_of(v) : +List<Nat>}:
  match v:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def left_go(+v: G.Work, +k: FF.Orb, +u: D.Crew, +j: Nat, +b1: Nat, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +a: Nat, y: Two({ST.sold_of(v) == sold : Nat}, {ST.done_of(v) == done : +List<Nat>}), +f: D.Fits(D.Box{k, u, Some{j}, b1, Nat.add(D.turns(u, done), D.turns(u, r))}, v, a)) ->
    Two({ST.sold_of(v) == sold : Nat}, Two({ST.done_of(v) == done : +List<Nat>}, Le(D.turns(u, D.todo_of(v)), D.turns(u, r)))):
  (+p, +q) = y
  +n1 = {Nat.add(D.turns(u, done), D.turns(u, r)) : Nat}
  (p, (q, cancel_l(D.turns(u, done), D.turns(u, D.todo_of(v)), D.turns(u, r),
    (%q : Le(Nat.add(D.turns(u, _), D.turns(u, D.todo_of(v))), n1); (%done_same(v) : Le(Nat.add(D.turns(u, _), D.turns(u, D.todo_of(v))), n1); R.and_r(Nat.is_le(Nat.add(D.sum(k, u, v, Some{j}), a), b1), Nat.is_le(D.order(u, v), n1), f))))))

def left_todo(x: G.Moved, +k: FF.Orb, +u: D.Crew, +j: Nat, +b1: Nat, +done: +List<Nat>, +r: +List<Nat>, +e: ST.Env, +rl: ST.Rule, +sold: Nat, +tl: {ST.tally(e) == Some{ST.Tally{sold, done}} : Maybe<&2, ST.Tally>}, z: ST.Ok(x, e, rl), +f: O.Ok(x, D.Box{k, u, Some{j}, b1, Nat.add(D.turns(u, done), D.turns(u, r))}, 0n)) -> Left(x, u, done, r, sold):
  match x:
    case G.Moved{+c, +v}:
      left_go(v, k, u, j, b1, done, r, sold, Nat.add(D.mass(k, c), 0n), (%tl : ST.Quiet(_, v); ST.snd(ST.Holds(G.cells_of(v), ST.rules(e), e), ST.Quiet(ST.tally(e), v), ST.fst(ST.Good(v, e), Yes(ST.pure(c, e, rl)), z))), f)

# The sums after it.
def spent_in(+k: FF.Orb, +u: D.Crew, +ns: +List<Bool>, +b: Nat, +n: Nat, +j: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +cs2: +List<G.Cell>, +done2: +List<Nat>, +todo: +List<Nat>, +w1: Bool, +w2: Bool, +w3: Bool, +w4: Bool,
  +y: K.In(k, u, None{}, Nat.add(b, N.kept(k, ns, cells)), n, G.Work{cells, done, j <> r, sold, w1, w2}, 0n), +ev: Le(Nat.add(D.total(k, cs2, None{}), N.kept(k, ns, cells)), Nat.add(D.total(k, cells, None{}), N.kept(k, ns, cs2))),
  +l: Le(D.turns(u, todo), D.turns(u, r)), +dl: Le(D.turns(u, done2), Nat.add(D.turn_of(u, j), D.turns(u, done)))) -> K.In(k, u, None{}, Nat.add(b, N.kept(k, ns, cs2)), n, G.Work{cs2, done2, todo, sold, w3, w4}, 0n):
  +s = {Nat.mul(sold, D.ticks(k)) : Nat}
  +t = {D.total(k, cells, None{}) : Nat}
  +t2 = {D.total(k, cs2, None{}) : Nat}
  +c1 = {N.kept(k, ns, cells) : Nat}
  +c2 = {N.kept(k, ns, cs2) : Nat}
  +ti = {D.turn_of(u, j) : Nat}
  +tr = {D.turns(u, r) : Nat}
  +td = {D.turns(u, todo) : Nat}
  +dn = {D.turns(u, done) : Nat}
  +d2 = {D.turns(u, done2) : Nat}
  +q0 = {Nat.mul(D.count(k), Nat.add(ti, tr)) : Nat}
  +q = {Nat.mul(D.count(k), td) : Nat}
  +y1 = {R.and_l(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t, q0)), 0n), Nat.add(b, c1)), Nat.is_le(Nat.add(dn, Nat.add(ti, tr)), n), y) : Le(Nat.add(Nat.add(s, Nat.add(t, q0)), 0n), Nat.add(b, c1))}
  +y2 = {R.and_r(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t, q0)), 0n), Nat.add(b, c1)), Nat.is_le(Nat.add(dn, Nat.add(ti, tr)), n), y) : Le(Nat.add(dn, Nat.add(ti, tr)), n)}
  +lq = {A.mul_le_mul_l(D.count(k), td, Nat.add(ti, tr), A.le_trans(td, tr, Nat.add(ti, tr), l, A.le_add_l(ti, tr))) : Le(q, q0)}
  R.and_i(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t2, q)), 0n), Nat.add(b, c2)), Nat.is_le(Nat.add(d2, td), n),
    U.by([s, t2, q, b, c2, t, c1], U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, U.O{}}, U.P{U.V{3n}, U.V{4n}}, U.P{U.P{U.V{0n}, U.P{U.V{5n}, U.V{2n}}}, U.P{U.V{1n}, U.V{6n}}}, U.P{U.P{U.V{3n}, U.V{6n}}, U.P{U.V{5n}, U.V{4n}}}, {==},
      A.add_le_add(Nat.add(s, Nat.add(t, q)), Nat.add(b, c1), Nat.add(t2, c1), Nat.add(t, c2),
        A.le_trans(Nat.add(s, Nat.add(t, q)), Nat.add(Nat.add(s, Nat.add(t, q0)), 0n), Nat.add(b, c1),
          U.by([s, t, q, q0], U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.V{3n}}}, U.O{}}, U.V{2n}, U.V{3n}, {==}, lq), y1), ev)),
    A.le_trans(Nat.add(d2, td), Nat.add(dn, Nat.add(ti, tr)), n,
      A.le_trans(Nat.add(d2, td), Nat.add(Nat.add(ti, dn), tr), Nat.add(dn, Nat.add(ti, tr)), A.add_le_add(d2, Nat.add(ti, dn), td, tr, dl, l),
        U.plain([ti, dn, tr], U.P{U.P{U.V{0n}, U.V{1n}}, U.V{2n}}, U.P{U.V{1n}, U.P{U.V{0n}, U.V{2n}}}, {==})), y2))

def spent_go(gone: Bool, +c: G.Cell, v: G.Work, +k: FF.Orb, +u: D.Crew, +ns: +List<Bool>, +b: Nat, +n: Nat, +j: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +y: K.In(k, u, None{}, Nat.add(b, N.kept(k, ns, cells)), n, G.Work{cells, done, j <> r, sold, w1, w2}, 0n),
  ev: Le(Nat.add(D.total(k, G.cells_of(G.requeue(gone, c, j, v)), None{}), N.kept(k, ns, cells)), Nat.add(D.total(k, cells, None{}), N.kept(k, ns, G.cells_of(G.requeue(gone, c, j, v))))), z: Left(G.Moved{c, v}, u, done, r, sold)) ->
    K.In(k, u, None{}, Nat.add(b, N.kept(k, ns, G.cells_of(G.requeue(gone, c, j, v)))), n, G.requeue(gone, c, j, v), 0n):
  match gone v:
    case True{} G.Work{+cs, +dn, +td, +sl, +wr, +lo}:
      (p, rest) = z
      (q, l) = rest
      +cs2 = {List.set(&2, G.Cell, cs, j, c) : +List<G.Cell>}
      %Equal.sym(Nat, sl, sold, p) : K.In(k, u, None{}, Nat.add(b, N.kept(k, ns, cs2)), n, G.Work{cs2, dn, M.swap(td), _, wr, lo}, 0n)
      %Equal.sym(+List<Nat>, dn, done, q) : K.In(k, u, None{}, Nat.add(b, N.kept(k, ns, cs2)), n, G.Work{cs2, _, M.swap(td), sold, wr, lo}, 0n)
      spent_in(k, u, ns, b, n, j, cells, done, r, sold, cs2, done, M.swap(td), w1, w2, wr, lo, y, ev, (%Equal.sym(Nat, D.turns(u, M.swap(td)), D.turns(u, td), K.swap_turns(u, td)) : Le(_, D.turns(u, r)); l), A.le_add_l(D.turn_of(u, j), D.turns(u, done)))
    case False{} G.Work{+cs, +dn, +td, +sl, +wr, +lo}:
      (p, rest) = z
      (q, l) = rest
      +cs2 = {List.set(&2, G.Cell, cs, j, c) : +List<G.Cell>}
      %Equal.sym(Nat, sl, sold, p) : K.In(k, u, None{}, Nat.add(b, N.kept(k, ns, cs2)), n, G.Work{cs2, j <> dn, td, _, wr, lo}, 0n)
      %Equal.sym(+List<Nat>, dn, done, q) : K.In(k, u, None{}, Nat.add(b, N.kept(k, ns, cs2)), n, G.Work{cs2, j <> _, td, sold, wr, lo}, 0n)
      spent_in(k, u, ns, b, n, j, cells, done, r, sold, cs2, j <> done, td, w1, w2, wr, lo, y, ev, l, A.le_refl(D.turns(u, j <> done)))

def spent(x: G.Moved, +k: FF.Orb, +u: D.Crew, +ns: +List<Bool>, +b: Nat, +n: Nat, +j: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +y: K.In(k, u, None{}, Nat.add(b, N.kept(k, ns, cells)), n, G.Work{cells, done, j <> r, sold, w1, w2}, 0n),
  ev: Le(Nat.add(D.total(k, G.cells_of(G.settle(j, x)), None{}), N.kept(k, ns, cells)), Nat.add(D.total(k, cells, None{}), N.kept(k, ns, G.cells_of(G.settle(j, x))))), z: Left(x, u, done, r, sold)) ->
    K.In(k, u, None{}, Nat.add(b, N.kept(k, ns, G.cells_of(G.settle(j, x)))), n, G.settle(j, x), 0n):
  match x:
    case G.Moved{+c, +v}:
      spent_go(G.cell_asleep(c), c, v, k, u, ns, b, n, j, cells, done, r, sold, w1, w2, y, ev, z)


def pays_any(part: Maybe<&2, G.Part>, c: G.Cell, +k: FF.Orb) -> Yes(V.pays_at(part, c, D.count(k), k)):
  match part c:
    case Some{G.Oven{powered, late, gain, full, near}} G.Craft{+mk, +held, p, turn}:
      T.or_r(Bool.not(G.affords(held, G.needs_of(mk))), Nat.is_eq(D.count(k), D.count(k)), A.is_eq_refl(D.count(k)))
    case Some{G.Oven{powered, late, gain, full, near}} G.Belt{+load, +low, +nap}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} G.Lift{+tm, +ls, +pp}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} G.Still{}:
      {==}
    case None{} c:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} c:
      {==}
    case Some{G.Hub{+nr}} c:
      {==}
    case Some{G.Cross{+nr}} c:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} c:
      {==}
    case Some{G.Gate{+kd, +it, +nr}} c:
      {==}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} c:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}} c:
      {==}
    case Some{G.Sink{+gl}} c:
      {==}
    case Some{G.Fixed{}} c:
      {==}

# The queue doesn't grow.
def queue_ok(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +t: B.Tick, +x: Nat, +c: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +b1: Nat, +be: {b1 == Nat.add(D.sum(k, D.Crew{parts, ms}, G.Work{cells, done, r, sold, w1, w2}, Some{x}), Nat.add(D.mass(k, c), Nat.add(D.count(k), 0n))) : Nat},
  +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k))) ->
    O.Ok(G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}), D.Box{k, D.Crew{parts, ms}, Some{x}, b1, Nat.add(D.turns(D.Crew{parts, ms}, done), D.turns(D.Crew{parts, ms}, r))}, 0n):
  +part = {List.get(&2, G.Part, parts, x) : Maybe<&2, G.Part>}
  +n1 = {Nat.add(D.turns(D.Crew{parts, ms}, done), D.turns(D.Crew{parts, ms}, r)) : Nat}
  +v = {Nat.add(D.sum(k, D.Crew{parts, ms}, G.Work{cells, done, r, sold, w1, w2}, Some{x}), Nat.add(D.mass(k, c), Nat.add(D.count(k), 0n))) : Nat}
  V.update_ok(D.Box{k, D.Crew{parts, ms}, Some{x}, b1, n1}, tm, t, part, c, x, G.Work{cells, done, r, sold, w1, w2}, D.count(k), 0n,
    R.and_i(Nat.is_le(v, b1), Nat.is_le(n1, n1), (%be : Le(_, b1); A.le_refl(b1)), A.le_refl(n1)),
    ev, FF.timed_at(parts, x, k, tm), (%e : Yes(FF.fits_at(None{}, _, k)); FF.seen_any(cells, x, None{}, k, fc)), fc, pays_any(part, c, k), e)

def bound(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +x: Nat, +c: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool) -> Nat:
  Nat.add(D.sum(k, D.Crew{parts, ms}, G.Work{cells, done, r, sold, w1, w2}, Some{x}), Nat.add(D.mass(k, c), Nat.add(D.count(k), 0n)))

# ---- A visit of one of the two places ----


# rl: the place's own rule in the plan xp.
def own_visit(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +ns: +List<Bool>, +b: Nat, +n: Nat, +t: B.Tick, +x: Nat, +c: G.Cell, +hp: +List<N.Role>, +xp: +List<N.Role>, +rl: ST.Rule, +bad: Nat, +m: G.Maker, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool,
  +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +y: K.In(k, D.Crew{parts, ms}, None{}, Nat.add(b, N.kept(k, ns, cells)), n, G.Work{cells, done, x <> r, sold, w1, w2}, 0n), +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)),
  +ti: Yes(ST.tidy(parts, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}))), +fx: Yes(N.fixes(xp, ns)), +cl: Yes(N.calm(xp)), +ld: Yes(N.all_lead(hp, xp, Some{x})), +rr: {N.role_at(xp, x) == N.Own{rl} : N.Role}, +rc: Yes(Bool.and(ST.calm(rl), N.steady(rl))), +du: N.Dulls(xp, cells), +rd: N.Ready(hp, cells, N.world(k, N.looks(hp), bad, m, None{})), +pu: Yes(ST.pure(c, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}), rl))) ->
    Two(K.In(k, D.Crew{parts, ms}, None{}, Nat.add(b, N.kept(k, ns, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))))), n, G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2})), 0n), Two(ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.snaps(k, xp, cells), N.world(k, N.snaps(k, xp, cells), bad, m, Some{ST.Tally{sold, done}})), N.Ready(xp, cells, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}})))):
  +ex = {N.world(k, N.snaps(k, xp, cells), bad, m, Some{ST.Tally{sold, done}}) : ST.Env}
  +part = {List.get(&2, G.Part, parts, x) : Maybe<&2, G.Part>}
  +w = {G.Work{cells, done, r, sold, w1, w2} : G.Work}
  +rx = {N.lead(hp, xp, Some{x}, cells, N.world(k, N.looks(hp), bad, m, None{}), N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}), ({==}, ({==}, {==})), ld, du, rd, (%Equal.sym(N.Role, N.role_at(xp, x), N.Own{rl}, rr) : N.ReadyAt(_, List.get(&2, G.Cell, cells, x), N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}})); (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, x), Some{c}, e) : N.ReadyAt(N.Own{rl}, _, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}})); pu))) : N.Ready(xp, cells, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}))}
  +fl = {N.world_flat(k, xp, cells, bad, m, Some{ST.Tally{sold, done}}, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}), rx) : {Sh.flat(ex) == N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}) : ST.Env}}
  +pl = {N.snaps_plain(k, xp, cells, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}), cl, rx) : Yes(Sh.all_plain(ST.rules(ex)))}
  +lo = {Sh.tidy_flat(parts, ex, (%Equal.sym(ST.Env, Sh.flat(ex), N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}), fl) : Yes(ST.tidy(parts, _)); ti)) : Yes(ST.tidy(parts, ex))}
  +h0 = {N.begin(k, xp, cells, ex, cl, pl, {==}, (%Equal.sym(ST.Env, Sh.flat(ex), N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}), fl) : N.Ready(xp, cells, _); rx)) : ST.Holds(cells, ST.rules(ex), ex)}
  +rh = {Equal.trans(ST.Rule, ST.nth(ST.rules(ex), x), N.snap(k, N.role_at(xp, x), c), rl, N.rule_here(k, xp, cells, x, c, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}), rx, e), Equal.cong(N.Role, ST.Rule, z => N.snap(k, z, c), N.role_at(xp, x), N.Own{rl}, rr)) : {ST.nth(ST.rules(ex), x) == rl : ST.Rule}}
  +ca = {(%Equal.sym(ST.Rule, ST.nth(ST.rules(ex), x), rl, rh) : Yes(ST.calm(_)); R.and_l(ST.calm(rl), N.steady(rl), rc)) : Yes(ST.calm(ST.nth(ST.rules(ex), x)))}
  +pc = {(%Equal.sym(ST.Rule, ST.nth(ST.rules(ex), x), rl, rh) : Yes(ST.pure(c, ex, _)); Sh.of_shape(c, ex, rl, pl, (%Equal.sym(ST.Env, Sh.flat(ex), N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}), fl) : Yes(ST.pure(c, _, rl)); pu))) : Yes(ST.pure(c, ex, ST.nth(ST.rules(ex), x)))}
  +ok = {ST.update_ok(part, c, parts, t, x, w, ex, ST.nth(ST.rules(ex), x), lo, ST.mind_minds(part, parts, ex, ST.nth(ST.rules(ex), x), ca, ST.tidy_at(parts, Some{x}, ex, lo)), T.or_r(Bool.not(ST.is_mixer(ST.nth(ST.rules(ex), x))), True{}, {==}), pc, (h0, ({==}, {==}))) : ST.Ok(G.update(part, c, parts, t, x, w), ex, ST.nth(ST.rules(ex), x))}
  +hv = {ST.settle_ok(x, G.update(part, c, parts, t, x, w), ex, ca, ok) : ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), ST.rules(ex), ex)}
  +b1 = {bound(k, parts, ms, x, c, cells, done, r, sold, w1, w2) : Nat}
  (spent(G.update(part, c, parts, t, x, w), k, D.Crew{parts, ms}, ns, b, n, x, cells, done, r, sold, w1, w2, y, N.even(k, xp, ns, cells, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), ex, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}), {==}, fx, rx, hv),
    left_todo(G.update(part, c, parts, t, x, w), k, D.Crew{parts, ms}, x, b1, done, r, ex, ST.nth(ST.rules(ex), x), sold, {==}, ok, queue_ok(k, parts, ms, t, x, c, cells, done, r, sold, w1, w2, b1, {==}, e, ev, tm, fc))), (hv, rx))

# ---- A visit that does nothing ----

def put_first(c: Maybe<&2, G.Cell>, r: +List<G.Cell>) -> +List<G.Cell>:
  match c:
    case None{}:
      r
    case Some{d}:
      d <> r

def set_here(cs: +List<G.Cell>, x: Nat, +c: G.Cell, e: {List.get(&2, G.Cell, cs, x) == Some{c} : Maybe<&2, G.Cell>}) -> {List.set(&2, G.Cell, cs, x, c) == cs : +List<G.Cell>}:
  match cs x:
    case Nil{} x:
      {==}
    case Con{+d, +r} 0n:
      Equal.cong(Maybe<&2, G.Cell>, +List<G.Cell>, z => put_first(z, r), Some{c}, Some{d}, Equal.sym(Maybe<&2, G.Cell>, Some{d}, Some{c}, e))
    case Con{+d, +r} 1n+p:
      Equal.cong(+List<G.Cell>, +List<G.Cell>, z => d <> z, List.set(&2, G.Cell, r, p, c), r, set_here(r, p, c, e))

# The block and what it holds go together.
def acts(part: Maybe<&2, G.Part>, c: G.Cell) -> Bool:
  match part c:
    case Some{G.Track{speed, armored, rot, front, aligned}} G.Belt{load, low, nap}:
      True{}
    case Some{G.Oven{powered, late, gain, full, near}} G.Craft{m, held, p, turn}:
      True{}
    case Some{G.Hub{near}} G.Held{item, from, gate, age, turns}:
      True{}
    case Some{G.Cross{near}} G.Lanes{seen, a, b, c2, d}:
      True{}
    case Some{G.Span{phase, powered, to, open, near}} G.Stock{held, take, turn, buffer, count, had}:
      True{}
    case Some{G.Lifter{item, kinds, grain, unit, full}} G.Lift{timer, last, ps}:
      True{}
    case Some{G.Stack{dock, front, near}} G.Tray{last, count, full, cool, warm, turn}:
      True{}
    case _ _:
      False{}

def rests(part: Maybe<&2, G.Part>, c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, y: Yes(Bool.not(acts(part, c)))) -> {G.update(part, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}:
  match part c:
    case Some{G.Track{+a1, +a2, +a3, +a4, +a5}} G.Belt{+c1, +c2, +c3}:
      Empty.absurd({G.update(Some{G.Track{a1, a2, a3, a4, a5}}, G.Belt{c1, c2, c3}, parts, t, i, w) == G.Moved{G.Belt{c1, c2, c3}, w} : G.Moved}, M.clash(y))
    case Some{G.Track{a1, a2, a3, a4, a5}} G.Craft{+mk, +hd, +pg, +tn}:
      {==}
    case Some{G.Track{a1, a2, a3, a4, a5}} G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case Some{G.Track{a1, a2, a3, a4, a5}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Track{a1, a2, a3, a4, a5}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case Some{G.Track{a1, a2, a3, a4, a5}} G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Track{a1, a2, a3, a4, a5}} G.Lift{+tm, +ls, +pp}:
      {==}
    case Some{G.Track{a1, a2, a3, a4, a5}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case Some{G.Track{a1, a2, a3, a4, a5}} G.Still{}:
      {==}
    case Some{G.Oven{+a1, +a2, +a3, +a4, +a5}} G.Craft{+c1, +c2, +c3, +c4}:
      Empty.absurd({G.update(Some{G.Oven{a1, a2, a3, a4, a5}}, G.Craft{c1, c2, c3, c4}, parts, t, i, w) == G.Moved{G.Craft{c1, c2, c3, c4}, w} : G.Moved}, M.clash(y))
    case Some{G.Oven{a1, a2, a3, a4, a5}} G.Belt{+load, +low, +nap}:
      {==}
    case Some{G.Oven{a1, a2, a3, a4, a5}} G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case Some{G.Oven{a1, a2, a3, a4, a5}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Oven{a1, a2, a3, a4, a5}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case Some{G.Oven{a1, a2, a3, a4, a5}} G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Oven{a1, a2, a3, a4, a5}} G.Lift{+tm, +ls, +pp}:
      {==}
    case Some{G.Oven{a1, a2, a3, a4, a5}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case Some{G.Oven{a1, a2, a3, a4, a5}} G.Still{}:
      {==}
    case Some{G.Hub{+a1}} G.Held{+c1, +c2, +c3, +c4, +c5}:
      Empty.absurd({G.update(Some{G.Hub{a1}}, G.Held{c1, c2, c3, c4, c5}, parts, t, i, w) == G.Moved{G.Held{c1, c2, c3, c4, c5}, w} : G.Moved}, M.clash(y))
    case Some{G.Hub{a1}} G.Belt{+load, +low, +nap}:
      {==}
    case Some{G.Hub{a1}} G.Craft{+mk, +hd, +pg, +tn}:
      {==}
    case Some{G.Hub{a1}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Hub{a1}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case Some{G.Hub{a1}} G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Hub{a1}} G.Lift{+tm, +ls, +pp}:
      {==}
    case Some{G.Hub{a1}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case Some{G.Hub{a1}} G.Still{}:
      {==}
    case Some{G.Cross{+a1}} G.Lanes{+c1, +c2, +c3, +c4, +c5}:
      Empty.absurd({G.update(Some{G.Cross{a1}}, G.Lanes{c1, c2, c3, c4, c5}, parts, t, i, w) == G.Moved{G.Lanes{c1, c2, c3, c4, c5}, w} : G.Moved}, M.clash(y))
    case Some{G.Cross{a1}} G.Belt{+load, +low, +nap}:
      {==}
    case Some{G.Cross{a1}} G.Craft{+mk, +hd, +pg, +tn}:
      {==}
    case Some{G.Cross{a1}} G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case Some{G.Cross{a1}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case Some{G.Cross{a1}} G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Cross{a1}} G.Lift{+tm, +ls, +pp}:
      {==}
    case Some{G.Cross{a1}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case Some{G.Cross{a1}} G.Still{}:
      {==}
    case Some{G.Span{+a1, +a2, +a3, +a4, +a5}} G.Stock{+c1, +c2, +c3, +c4, +c5, +c6}:
      Empty.absurd({G.update(Some{G.Span{a1, a2, a3, a4, a5}}, G.Stock{c1, c2, c3, c4, c5, c6}, parts, t, i, w) == G.Moved{G.Stock{c1, c2, c3, c4, c5, c6}, w} : G.Moved}, M.clash(y))
    case Some{G.Span{a1, a2, a3, a4, a5}} G.Belt{+load, +low, +nap}:
      {==}
    case Some{G.Span{a1, a2, a3, a4, a5}} G.Craft{+mk, +hd, +pg, +tn}:
      {==}
    case Some{G.Span{a1, a2, a3, a4, a5}} G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case Some{G.Span{a1, a2, a3, a4, a5}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Span{a1, a2, a3, a4, a5}} G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Span{a1, a2, a3, a4, a5}} G.Lift{+tm, +ls, +pp}:
      {==}
    case Some{G.Span{a1, a2, a3, a4, a5}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case Some{G.Span{a1, a2, a3, a4, a5}} G.Still{}:
      {==}
    case Some{G.Lifter{+a1, +a2, +a3, +a4, +a5}} G.Lift{+c1, +c2, +c3}:
      Empty.absurd({G.update(Some{G.Lifter{a1, a2, a3, a4, a5}}, G.Lift{c1, c2, c3}, parts, t, i, w) == G.Moved{G.Lift{c1, c2, c3}, w} : G.Moved}, M.clash(y))
    case Some{G.Lifter{a1, a2, a3, a4, a5}} G.Belt{+load, +low, +nap}:
      {==}
    case Some{G.Lifter{a1, a2, a3, a4, a5}} G.Craft{+mk, +hd, +pg, +tn}:
      {==}
    case Some{G.Lifter{a1, a2, a3, a4, a5}} G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case Some{G.Lifter{a1, a2, a3, a4, a5}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Lifter{a1, a2, a3, a4, a5}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case Some{G.Lifter{a1, a2, a3, a4, a5}} G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Lifter{a1, a2, a3, a4, a5}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case Some{G.Lifter{a1, a2, a3, a4, a5}} G.Still{}:
      {==}
    case Some{G.Stack{+a1, +a2, +a3}} G.Tray{+c1, +c2, +c3, +c4, +c5, +c6}:
      Empty.absurd({G.update(Some{G.Stack{a1, a2, a3}}, G.Tray{c1, c2, c3, c4, c5, c6}, parts, t, i, w) == G.Moved{G.Tray{c1, c2, c3, c4, c5, c6}, w} : G.Moved}, M.clash(y))
    case Some{G.Stack{a1, a2, a3}} G.Belt{+load, +low, +nap}:
      {==}
    case Some{G.Stack{a1, a2, a3}} G.Craft{+mk, +hd, +pg, +tn}:
      {==}
    case Some{G.Stack{a1, a2, a3}} G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case Some{G.Stack{a1, a2, a3}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Stack{a1, a2, a3}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case Some{G.Stack{a1, a2, a3}} G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case Some{G.Stack{a1, a2, a3}} G.Lift{+tm, +ls, +pp}:
      {==}
    case Some{G.Stack{a1, a2, a3}} G.Still{}:
      {==}
    case None{} c:
      {==}
    case Some{G.Gate{+kd, +it, +nr}} c:
      {==}
    case Some{G.Sink{+gl}} c:
      {==}
    case Some{G.Fixed{}} c:
      {==}

def settle_plain(gone: Bool, +c: G.Cell, +x: Nat, w: G.Work) -> {G.cells_of(G.requeue(gone, c, x, w)) == List.set(&2, G.Cell, G.cells_of(w), x, c) : +List<G.Cell>}:
  match gone w:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def idle_cells(+parts: +List<G.Part>, +t: B.Tick, +x: Nat, +c: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +q: {G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}) == G.Moved{c, G.Work{cells, done, r, sold, w1, w2}} : G.Moved}) -> {G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))) == cells : +List<G.Cell>}:
  %Equal.sym(G.Moved, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}), G.Moved{c, G.Work{cells, done, r, sold, w1, w2}}, q) : {G.cells_of(G.settle(x, _)) == cells : +List<G.Cell>}
  Equal.trans(+List<G.Cell>, G.cells_of(G.requeue(G.cell_asleep(c), c, x, G.Work{cells, done, r, sold, w1, w2})), List.set(&2, G.Cell, cells, x, c), cells, settle_plain(G.cell_asleep(c), c, x, G.Work{cells, done, r, sold, w1, w2}), set_here(cells, x, c, e))

def idle_visit(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +ns: +List<Bool>, +b: Nat, +n: Nat, +t: B.Tick, +x: Nat, +c: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool,
  +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +y: K.In(k, D.Crew{parts, ms}, None{}, Nat.add(b, N.kept(k, ns, cells)), n, G.Work{cells, done, x <> r, sold, w1, w2}, 0n), +q: {G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}) == G.Moved{c, G.Work{cells, done, r, sold, w1, w2}} : G.Moved}) ->
    K.In(k, D.Crew{parts, ms}, None{}, Nat.add(b, N.kept(k, ns, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))))), n, G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2})), 0n):
  +sm = {idle_cells(parts, t, x, c, cells, done, r, sold, w1, w2, e, q) : {G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))) == cells : +List<G.Cell>}}
  spent(G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}), k, D.Crew{parts, ms}, ns, b, n, x, cells, done, r, sold, w1, w2, y,
    (%Equal.sym(+List<G.Cell>, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), cells, sm) : Le(Nat.add(D.total(k, _, None{}), N.kept(k, ns, cells)), Nat.add(D.total(k, cells, None{}), N.kept(k, ns, _))); A.le_refl(Nat.add(D.total(k, cells, None{}), N.kept(k, ns, cells)))),
    (%Equal.sym(G.Moved, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}), G.Moved{c, G.Work{cells, done, r, sold, w1, w2}}, q) : Left(_, D.Crew{parts, ms}, done, r, sold); ({==}, ({==}, A.le_refl(D.turns(D.Crew{parts, ms}, r))))))

# ---- When the plan's own rule suits the place ----

def is_cook(a: N.Role) -> Bool:
  match a:
    case N.Cook{}:
      True{}
    case o:
      False{}

def suits(rl: ST.Rule, part: Maybe<&2, G.Part>, +a: N.Role) -> Bool:
  match rl part:
    case ST.Den{} Some{G.Lifter{item, kinds, grain, unit, full}}:
      False{}
    case ST.Den{} Some{G.Oven{powered, late, gain, full, near}}:
      is_cook(a)
    case ST.Den{} p:
      True{}
    case ST.Mixer{} Some{G.Lifter{item, kinds, grain, unit, full}}:
      True{}
    case r p:
      False{}

# An unloader's neighbours are such as the rule rl asks.
def Linked(rl: ST.Rule, c: Maybe<&2, G.Cell>, +e: ST.Env) -> Data:
  match rl c:
    case ST.Mixer{} Some{+d}:
      Yes(Bool.or(Bool.not(Sh.is_lift(d)), ST.pure(d, e, ST.Mixer{})))
    case r c:
      Unit

def cook_good(a: N.Role, +c: G.Cell, +e: ST.Env, s: Yes(is_cook(a)), y: N.Ready1(a, c, e)) -> Yes(N.cooks(c, e)):
  match a:
    case N.Cook{}:
      y
    case N.Own{r}:
      Empty.absurd(Yes(N.cooks(c, e)), M.clash(s))
    case N.Weigh{}:
      Empty.absurd(Yes(N.cooks(c, e)), M.clash(s))
    case N.Keep{}:
      Empty.absurd(Yes(N.cooks(c, e)), M.clash(s))
    case N.Face{d}:
      Empty.absurd(Yes(N.cooks(c, e)), M.clash(s))

def load_den(l: G.Load, +e: ST.Env) -> Yes(ST.pure_load(l, e, ST.Den{})):
  match l:
    case G.Empty{}:
      {==}
    case G.One{a, p}:
      {==}
    case G.Two{a, p, b, q}:
      {==}
    case G.Three{a, p, b, q, c, s}:
      {==}

def queue_den(q: +List<G.Parcel>, +e: ST.Env) -> Yes(ST.pure_queue(q, e, ST.Den{})):
  match q:
    case Nil{}:
      {==}
    case Con{G.Parcel{item, age}, s}:
      queue_den(s, e)

def one_den(m: Maybe<&2, Nat>, +e: ST.Env) -> Yes(ST.pure_one(m, e, ST.Den{})):
  match m:
    case None{}:
      {==}
    case Some{i}:
      {==}

def den_pure(part: Maybe<&2, G.Part>, c: G.Cell, +a: N.Role, +e: ST.Env, +f: ST.Env, +z: N.Alike(f, e), +ac: Yes(acts(part, c)), +su: Yes(suits(ST.Den{}, part, a)), +y: N.Ready1(a, c, f)) -> Yes(ST.pure(c, e, ST.Den{})):
  match part c:
    case part G.Belt{load, low, nap}:
      load_den(load, e)
    case part G.Held{item, from, gate, age, turns}:
      one_den(item, e)
    case part G.Lanes{seen, +p, +q, +r, +s}:
      R.and_i(Bool.and(ST.pure_queue(p, e, ST.Den{}), ST.pure_queue(q, e, ST.Den{})), Bool.and(ST.pure_queue(r, e, ST.Den{}), ST.pure_queue(s, e, ST.Den{})),
        R.and_i(ST.pure_queue(p, e, ST.Den{}), ST.pure_queue(q, e, ST.Den{}), queue_den(p, e), queue_den(q, e)), R.and_i(ST.pure_queue(r, e, ST.Den{}), ST.pure_queue(s, e, ST.Den{}), queue_den(r, e), queue_den(s, e)))
    case part G.Stock{held, take, turn, +buffer, count, had}:
      queue_den(buffer, e)
    case part G.Tray{last, count, full, cool, warm, turn}:
      one_den(last, e)
    case Some{G.Oven{powered, late, gain, full, near}} G.Craft{+m, +held, +p, +turn}:
      R.and_i(ST.good_maker(m, e), True{}, N.cook_after(G.Craft{m, held, p, turn}, f, e, z, cook_good(a, G.Craft{m, held, p, turn}, f, su, y)), {==})
    case None{} G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(ST.pure(G.Craft{m, held, p, turn}, e, ST.Den{})), M.clash(ac))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(ST.pure(G.Craft{m, held, p, turn}, e, ST.Den{})), M.clash(ac))
    case Some{G.Hub{+nr}} G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(ST.pure(G.Craft{m, held, p, turn}, e, ST.Den{})), M.clash(ac))
    case Some{G.Cross{+nr}} G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(ST.pure(G.Craft{m, held, p, turn}, e, ST.Den{})), M.clash(ac))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(ST.pure(G.Craft{m, held, p, turn}, e, ST.Den{})), M.clash(ac))
    case Some{G.Gate{+kd, +it, +nr}} G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(ST.pure(G.Craft{m, held, p, turn}, e, ST.Den{})), M.clash(ac))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(ST.pure(G.Craft{m, held, p, turn}, e, ST.Den{})), M.clash(ac))
    case Some{G.Stack{+dk, +fr, +nr}} G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(ST.pure(G.Craft{m, held, p, turn}, e, ST.Den{})), M.clash(ac))
    case Some{G.Sink{+gl}} G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(ST.pure(G.Craft{m, held, p, turn}, e, ST.Den{})), M.clash(ac))
    case Some{G.Fixed{}} G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(ST.pure(G.Craft{m, held, p, turn}, e, ST.Den{})), M.clash(ac))
    case Some{G.Lifter{item, kinds, grain, unit, full}} G.Lift{+timer, +last, +ps}:
      Empty.absurd(Yes(ST.pure(G.Lift{timer, last, ps}, e, ST.Den{})), M.clash(su))
    case None{} G.Lift{+timer, +last, +ps}:
      Empty.absurd(Yes(ST.pure(G.Lift{timer, last, ps}, e, ST.Den{})), M.clash(ac))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} G.Lift{+timer, +last, +ps}:
      Empty.absurd(Yes(ST.pure(G.Lift{timer, last, ps}, e, ST.Den{})), M.clash(ac))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} G.Lift{+timer, +last, +ps}:
      Empty.absurd(Yes(ST.pure(G.Lift{timer, last, ps}, e, ST.Den{})), M.clash(ac))
    case Some{G.Hub{+nr}} G.Lift{+timer, +last, +ps}:
      Empty.absurd(Yes(ST.pure(G.Lift{timer, last, ps}, e, ST.Den{})), M.clash(ac))
    case Some{G.Cross{+nr}} G.Lift{+timer, +last, +ps}:
      Empty.absurd(Yes(ST.pure(G.Lift{timer, last, ps}, e, ST.Den{})), M.clash(ac))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} G.Lift{+timer, +last, +ps}:
      Empty.absurd(Yes(ST.pure(G.Lift{timer, last, ps}, e, ST.Den{})), M.clash(ac))
    case Some{G.Gate{+kd, +it, +nr}} G.Lift{+timer, +last, +ps}:
      Empty.absurd(Yes(ST.pure(G.Lift{timer, last, ps}, e, ST.Den{})), M.clash(ac))
    case Some{G.Stack{+dk, +fr, +nr}} G.Lift{+timer, +last, +ps}:
      Empty.absurd(Yes(ST.pure(G.Lift{timer, last, ps}, e, ST.Den{})), M.clash(ac))
    case Some{G.Sink{+gl}} G.Lift{+timer, +last, +ps}:
      Empty.absurd(Yes(ST.pure(G.Lift{timer, last, ps}, e, ST.Den{})), M.clash(ac))
    case Some{G.Fixed{}} G.Lift{+timer, +last, +ps}:
      Empty.absurd(Yes(ST.pure(G.Lift{timer, last, ps}, e, ST.Den{})), M.clash(ac))
    case part G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case part G.Still{}:
      {==}

def mixer_pure(part: Maybe<&2, G.Part>, c: G.Cell, +a: N.Role, +e: ST.Env, +ac: Yes(acts(part, c)), +su: Yes(suits(ST.Mixer{}, part, a)), +lk: Linked(ST.Mixer{}, Some{c}, e)) -> Yes(ST.pure(c, e, ST.Mixer{})):
  match part c:
    case Some{G.Lifter{item, kinds, grain, unit, full}} G.Lift{+timer, +last, +ps}:
      lk
    case Some{G.Lifter{item, kinds, grain, unit, full}} G.Belt{+load, +low, +nap}:
      Empty.absurd(Yes(ST.pure(G.Belt{load, low, nap}, e, ST.Mixer{})), M.clash(ac))
    case Some{G.Lifter{item, kinds, grain, unit, full}} G.Craft{+mk, +hd, +pg, +tn}:
      Empty.absurd(Yes(ST.pure(G.Craft{mk, hd, pg, tn}, e, ST.Mixer{})), M.clash(ac))
    case Some{G.Lifter{item, kinds, grain, unit, full}} G.Held{+it, +fr, +gt, +ag, +ts}:
      Empty.absurd(Yes(ST.pure(G.Held{it, fr, gt, ag, ts}, e, ST.Mixer{})), M.clash(ac))
    case Some{G.Lifter{item, kinds, grain, unit, full}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      Empty.absurd(Yes(ST.pure(G.Lanes{sn, e1, n1, w1, s1}, e, ST.Mixer{})), M.clash(ac))
    case Some{G.Lifter{item, kinds, grain, unit, full}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      Empty.absurd(Yes(ST.pure(G.Stock{hd, tk, tn, bf, ct, hh}, e, ST.Mixer{})), M.clash(ac))
    case Some{G.Lifter{item, kinds, grain, unit, full}} G.Flips{+e1, +n1, +w1, +s1}:
      Empty.absurd(Yes(ST.pure(G.Flips{e1, n1, w1, s1}, e, ST.Mixer{})), M.clash(ac))
    case Some{G.Lifter{item, kinds, grain, unit, full}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      Empty.absurd(Yes(ST.pure(G.Tray{ls, ct, fl, cl, wm, tn}, e, ST.Mixer{})), M.clash(ac))
    case Some{G.Lifter{item, kinds, grain, unit, full}} G.Still{}:
      Empty.absurd(Yes(ST.pure(G.Still{}, e, ST.Mixer{})), M.clash(ac))
    case None{} +c:
      Empty.absurd(Yes(ST.pure(c, e, ST.Mixer{})), M.clash(su))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} +c:
      Empty.absurd(Yes(ST.pure(c, e, ST.Mixer{})), M.clash(su))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} +c:
      Empty.absurd(Yes(ST.pure(c, e, ST.Mixer{})), M.clash(su))
    case Some{G.Hub{+nr}} +c:
      Empty.absurd(Yes(ST.pure(c, e, ST.Mixer{})), M.clash(su))
    case Some{G.Cross{+nr}} +c:
      Empty.absurd(Yes(ST.pure(c, e, ST.Mixer{})), M.clash(su))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} +c:
      Empty.absurd(Yes(ST.pure(c, e, ST.Mixer{})), M.clash(su))
    case Some{G.Gate{+kd, +it, +nr}} +c:
      Empty.absurd(Yes(ST.pure(c, e, ST.Mixer{})), M.clash(su))
    case Some{G.Stack{+dk, +fr, +nr}} +c:
      Empty.absurd(Yes(ST.pure(c, e, ST.Mixer{})), M.clash(su))
    case Some{G.Sink{+gl}} +c:
      Empty.absurd(Yes(ST.pure(c, e, ST.Mixer{})), M.clash(su))
    case Some{G.Fixed{}} +c:
      Empty.absurd(Yes(ST.pure(c, e, ST.Mixer{})), M.clash(su))

def own_pure(rl: ST.Rule, +part: Maybe<&2, G.Part>, +c: G.Cell, +a: N.Role, +e: ST.Env, +f: ST.Env, +z: N.Alike(f, e), +ac: Yes(acts(part, c)), +su: Yes(suits(rl, part, a)), lk: Linked(rl, Some{c}, e), +y: N.Ready1(a, c, f)) -> Yes(ST.pure(c, e, rl)):
  match rl:
    case ST.Den{}:
      den_pure(part, c, a, e, f, z, ac, su, y)
    case ST.Mixer{}:
      mixer_pure(part, c, a, e, ac, su, lk)
    case ST.Any{}:
      Empty.absurd(Yes(ST.pure(c, e, ST.Any{})), M.clash(su))
    case ST.Lacks{}:
      Empty.absurd(Yes(ST.pure(c, e, ST.Lacks{})), M.clash(su))
    case ST.Picks{}:
      Empty.absurd(Yes(ST.pure(c, e, ST.Picks{})), M.clash(su))
    case ST.Free{}:
      Empty.absurd(Yes(ST.pure(c, e, ST.Free{})), M.clash(su))
    case ST.Near{}:
      Empty.absurd(Yes(ST.pure(c, e, ST.Near{})), M.clash(su))
    case ST.Heavy{+k, +v}:
      Empty.absurd(Yes(ST.pure(c, e, ST.Heavy{k, v})), M.clash(su))
    case ST.Bin{}:
      Empty.absurd(Yes(ST.pure(c, e, ST.Bin{})), M.clash(su))
    case ST.Same{+u}:
      Empty.absurd(Yes(ST.pure(c, e, ST.Same{u})), M.clash(su))
    case ST.Dead{+u}:
      Empty.absurd(Yes(ST.pure(c, e, ST.Dead{u})), M.clash(su))
    case ST.Wall{+d, +w}:
      Empty.absurd(Yes(ST.pure(c, e, ST.Wall{d, w})), M.clash(su))
    case ST.Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Yes(ST.pure(c, e, ST.Fresh{p1, n1, a1, b1})), M.clash(su))


# What a visit keeps: the counting, the plan hp, and what the unloader has around.
def Kept(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +ns: +List<Bool>, +b: Nat, +n: Nat, +hp: +List<N.Role>, +wh: ST.Env, +rj: ST.Rule, +j: Nat, +wj: ST.Env, +v: G.Work) -> Data:
  Two(K.In(k, D.Crew{parts, ms}, None{}, Nat.add(b, N.kept(k, ns, G.cells_of(v))), n, v, 0n), Two(N.Ready(hp, G.cells_of(v), wh), Linked(rj, List.get(&2, G.Cell, G.cells_of(v), j), wj)))

def special_go(ac: Bool, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +ns: +List<Bool>, +b: Nat, +n: Nat, +t: B.Tick, +x: Nat, +c: G.Cell, +hp: +List<N.Role>, +xp: +List<N.Role>, +rl: ST.Rule, +bad: Nat, +m: G.Maker, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +rj: ST.Rule, +j: Nat, +wj: ST.Env, +qa: {acts(List.get(&2, G.Part, parts, x), c) == ac : Bool},
  +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +y: K.In(k, D.Crew{parts, ms}, None{}, Nat.add(b, N.kept(k, ns, cells)), n, G.Work{cells, done, x <> r, sold, w1, w2}, 0n), +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)),
  +ti: Yes(ST.tidy(parts, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}))), +fx: Yes(N.fixes(xp, ns)), +cl: Yes(N.calm(xp)), +ld: Yes(N.all_lead(hp, xp, Some{x})), +go: Yes(N.all_go(hp, xp)), +rr: {N.role_at(xp, x) == N.Own{rl} : N.Role}, +rc: Yes(Bool.and(ST.calm(rl), N.steady(rl))), +du: N.Dulls(xp, cells), +rd: N.Ready(hp, cells, N.world(k, N.looks(hp), bad, m, None{})),
  +su: Yes(suits(rl, List.get(&2, G.Part, parts, x), N.role_at(hp, x))), +lx: Linked(rl, Some{c}, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}})), +lk: Linked(rj, List.get(&2, G.Cell, cells, j), wj),
  pf: ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.snaps(k, xp, cells), N.world(k, N.snaps(k, xp, cells), bad, m, Some{ST.Tally{sold, done}})) -> N.Ready(xp, cells, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}})) -> Linked(rj, List.get(&2, G.Cell, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), j), wj)) -> Kept(k, parts, ms, ns, b, n, hp, N.world(k, N.looks(hp), bad, m, None{}), rj, j, wj, G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))):
  match ac:
    case True{}:
      +r1 = {(%e : N.ReadyAt(N.role_at(hp, x), _, N.world(k, N.looks(hp), bad, m, None{})); N.ready_at(hp, cells, x, N.world(k, N.looks(hp), bad, m, None{}), rd)) : N.Ready1(N.role_at(hp, x), c, N.world(k, N.looks(hp), bad, m, None{}))}
      +pu = {own_pure(rl, List.get(&2, G.Part, parts, x), c, N.role_at(hp, x), N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}), N.world(k, N.looks(hp), bad, m, None{}), ({==}, ({==}, {==})), qa, su, lx, r1) : Yes(ST.pure(c, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}), rl))}
      +o = {own_visit(k, parts, ms, ns, b, n, t, x, c, hp, xp, rl, bad, m, cells, done, r, sold, w1, w2, e, y, ev, tm, fc, ti, fx, cl, ld, rr, rc, du, rd, pu) : Two(K.In(k, D.Crew{parts, ms}, None{}, Nat.add(b, N.kept(k, ns, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))))), n, G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2})), 0n), Two(ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.snaps(k, xp, cells), N.world(k, N.snaps(k, xp, cells), bad, m, Some{ST.Tally{sold, done}})), N.Ready(xp, cells, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}))))}
      +o2 = {ST.snd(K.In(k, D.Crew{parts, ms}, None{}, Nat.add(b, N.kept(k, ns, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))))), n, G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2})), 0n), Two(ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.snaps(k, xp, cells), N.world(k, N.snaps(k, xp, cells), bad, m, Some{ST.Tally{sold, done}})), N.Ready(xp, cells, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}))), o) : Two(ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.snaps(k, xp, cells), N.world(k, N.snaps(k, xp, cells), bad, m, Some{ST.Tally{sold, done}})), N.Ready(xp, cells, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}})))}
      +hv = {ST.fst(ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.snaps(k, xp, cells), N.world(k, N.snaps(k, xp, cells), bad, m, Some{ST.Tally{sold, done}})), N.Ready(xp, cells, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}})), o2) : ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.snaps(k, xp, cells), N.world(k, N.snaps(k, xp, cells), bad, m, Some{ST.Tally{sold, done}}))}
      (ST.fst(K.In(k, D.Crew{parts, ms}, None{}, Nat.add(b, N.kept(k, ns, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))))), n, G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2})), 0n), Two(ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.snaps(k, xp, cells), N.world(k, N.snaps(k, xp, cells), bad, m, Some{ST.Tally{sold, done}})), N.Ready(xp, cells, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}}))), o), (N.after(k, hp, xp, cells, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.world(k, N.snaps(k, xp, cells), bad, m, Some{ST.Tally{sold, done}}), N.world(k, N.looks(hp), bad, m, None{}), ({==}, ({==}, {==})), go, rd, hv), pf(hv, ST.snd(ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.snaps(k, xp, cells), N.world(k, N.snaps(k, xp, cells), bad, m, Some{ST.Tally{sold, done}})), N.Ready(xp, cells, N.world(k, N.looks(xp), bad, m, Some{ST.Tally{0n, Nil{}}})), o2))))
    case False{}:
      +q = {rests(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}, (%Equal.sym(Bool, acts(List.get(&2, G.Part, parts, x), c), False{}, qa) : Yes(Bool.not(_)); {==})) : {G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}) == G.Moved{c, G.Work{cells, done, r, sold, w1, w2}} : G.Moved}}
      +sm = {Equal.sym(+List<G.Cell>, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), cells, idle_cells(parts, t, x, c, cells, done, r, sold, w1, w2, e, q)) : {cells == G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))) : +List<G.Cell>}}
      (idle_visit(k, parts, ms, ns, b, n, t, x, c, cells, done, r, sold, w1, w2, e, y, q), ((%sm : N.Ready(hp, _, N.world(k, N.looks(hp), bad, m, None{})); rd), (%sm : Linked(rj, List.get(&2, G.Cell, _, j), wj); lk)))

# ---- The unloader's neighbours, where it is kept ----

def is_keep(a: N.Role) -> Bool:
  match a:
    case N.Keep{}:
      True{}
    case o:
      False{}

def keep_is(a: N.Role, y: Yes(is_keep(a))) -> {a == N.Keep{} : N.Role}:
  match a:
    case N.Keep{}:
      {==}
    case N.Own{+r}:
      Empty.absurd({N.Own{r} == N.Keep{} : N.Role}, M.clash(y))
    case N.Weigh{}:
      Empty.absurd({N.Weigh{} == N.Keep{} : N.Role}, M.clash(y))
    case N.Cook{}:
      Empty.absurd({N.Cook{} == N.Keep{} : N.Role}, M.clash(y))
    case N.Face{+d}:
      Empty.absurd({N.Face{d} == N.Keep{} : N.Role}, M.clash(y))

def link_kept(rj: ST.Rule, +a: N.Role) -> Bool:
  match rj:
    case ST.Mixer{}:
      is_keep(a)
    case o:
      True{}

def still_linked(rj: ST.Rule, +k: FF.Orb, +ks: +List<N.Role>, +cs: +List<G.Cell>, +ds: +List<G.Cell>, +j: Nat, +e: ST.Env, +f: ST.Env, +wj: ST.Env, +s: Yes(link_kept(rj, N.role_at(ks, j))), +y: N.Ready(ks, cs, f), +h: ST.Holds(ds, N.snaps(k, ks, cs), e), lk: Linked(rj, List.get(&2, G.Cell, cs, j), wj)) -> Linked(rj, List.get(&2, G.Cell, ds, j), wj):
  match rj:
    case ST.Mixer{}:
      %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, ds, j), List.get(&2, G.Cell, cs, j), N.keep_at(k, ks, cs, ds, j, e, f, y, h, keep_is(N.role_at(ks, j), s))) : Linked(ST.Mixer{}, _, wj)
      lk
    case ST.Any{}:
      Unit{}
    case ST.Lacks{}:
      Unit{}
    case ST.Picks{}:
      Unit{}
    case ST.Den{}:
      Unit{}
    case ST.Free{}:
      Unit{}
    case ST.Near{}:
      Unit{}
    case ST.Heavy{k0, v0}:
      Unit{}
    case ST.Bin{}:
      Unit{}
    case ST.Same{u}:
      Unit{}
    case ST.Dead{u}:
      Unit{}
    case ST.Wall{d, w}:
      Unit{}
    case ST.Fresh{p1, n1, a1, b1}:
      Unit{}

# ---- Visits of all other places ----

def mild(a: N.Role, sink: Bool) -> Bool:
  match a:
    case N.Own{r}:
      ST.tame(r, sink)
    case o:
      False{}

def spared(+x: Nat, +i: Nat, +j: Nat) -> Bool:
  Bool.or(Nat.is_eq(x, i), Nat.is_eq(x, j))

def all_mild(ks: +List<N.Role>, +x: Nat, +parts: +List<G.Part>, +i: Nat, +j: Nat) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{a, r}:
      Bool.and(Bool.or(spared(x, i, j), mild(a, ST.is_sink(List.get(&2, G.Part, parts, x)))), all_mild(r, 1n+x, parts, i, j))

def mild_at(ks: +List<N.Role>, cs: +List<G.Cell>, p: Nat, +o: Nat, +x: Nat, +parts: +List<G.Part>, +i: Nat, +j: Nat, +c: G.Cell, +f: ST.Env, +s: {Nat.add(p, o) == x : Nat}, +y: Yes(all_mild(ks, o, parts, i, j)), +e: {List.get(&2, G.Cell, cs, p) == Some{c} : Maybe<&2, G.Cell>}, rd: N.Ready(ks, cs, f)) -> Yes(Bool.or(spared(x, i, j), mild(N.role_at(ks, p), ST.is_sink(List.get(&2, G.Part, parts, x))))):
  match ks cs p:
    case +ks Nil{} +p:
      Empty.absurd(Yes(Bool.or(spared(x, i, j), mild(N.role_at(ks, p), ST.is_sink(List.get(&2, G.Part, parts, x))))), M.clash(Equal.cong(Maybe<&2, G.Cell>, Bool, z => G.taken(z), None{}, Some{c}, e)))
    case Nil{} Con{d, t} +p:
      Empty.absurd(Yes(Bool.or(spared(x, i, j), False{})), M.clash(rd))
    case Con{+a, +r} Con{d, t} 0n:
      %s : Yes(Bool.or(spared(_, i, j), mild(a, ST.is_sink(List.get(&2, G.Part, parts, _)))))
      R.and_l(Bool.or(spared(o, i, j), mild(a, ST.is_sink(List.get(&2, G.Part, parts, o)))), all_mild(r, 1n+o, parts, i, j), y)
    case Con{+a, +r} Con{d, +t} 1n++q:
      (r1, r2) = rd
      mild_at(r, t, q, 1n+o, x, parts, i, j, c, f, Equal.trans(Nat, Nat.add(q, 1n+o), 1n+Nat.add(q, o), x, A.add_succ(q, o), s), R.and_r(Bool.or(spared(o, i, j), mild(a, ST.is_sink(List.get(&2, G.Part, parts, o)))), all_mild(r, 1n+o, parts, i, j), y), e, r2)

def mild_tame(a: N.Role, +k: FF.Orb, +c: G.Cell, +sink: Bool, y: Yes(mild(a, sink))) -> Yes(ST.tame(N.snap(k, a, c), sink)):
  match a:
    case N.Own{r}:
      y
    case N.Weigh{}:
      Empty.absurd(Yes(ST.tame(N.snap(k, N.Weigh{}, c), sink)), M.clash(y))
    case N.Keep{}:
      Empty.absurd(Yes(ST.tame(N.snap(k, N.Keep{}, c), sink)), M.clash(y))
    case N.Cook{}:
      Empty.absurd(Yes(ST.tame(N.snap(k, N.Cook{}, c), sink)), M.clash(y))
    case N.Face{+d}:
      Empty.absurd(Yes(ST.tame(N.snap(k, N.Face{d}, c), sink)), M.clash(y))

def in_more(+k: FF.Orb, +u: D.Crew, +b: Nat, +b2: Nat, +n: Nat, +w: G.Work, +l: Le(b, b2), +y: K.In(k, u, None{}, b, n, w, 0n)) -> K.In(k, u, None{}, b2, n, w, 0n):
  +s = {Nat.add(D.sum(k, u, w, None{}), 0n) : Nat}
  +p = {Nat.is_le(D.order(u, w), n) : Bool}
  R.and_i(Nat.is_le(s, b2), p, A.le_trans(s, b, b2, R.and_l(Nat.is_le(s, b), p, y), l), R.and_r(Nat.is_le(s, b), p, y))

def other_holds(+k: FF.Orb, +parts: +List<G.Part>, +t: B.Tick, +x: Nat, +c: G.Cell, +hp: +List<N.Role>, +bad: Nat, +m: G.Maker, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +i: Nat, +j: Nat, +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +sp: Yes(Bool.not(spared(x, i, j))),
  +ti: Yes(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{}))), +cl: Yes(N.calm(hp)), +mi: Yes(all_mild(hp, 0n, parts, i, j)), +rd: N.Ready(hp, cells, N.world(k, N.looks(hp), bad, m, None{}))) -> ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.snaps(k, hp, cells), N.world(k, N.snaps(k, hp, cells), bad, m, None{})):
  +eh = {N.world(k, N.snaps(k, hp, cells), bad, m, None{}) : ST.Env}
  +sk = {ST.is_sink(List.get(&2, G.Part, parts, x)) : Bool}
  +fl = {N.world_flat(k, hp, cells, bad, m, None{}, N.world(k, N.looks(hp), bad, m, None{}), rd) : {Sh.flat(eh) == N.world(k, N.looks(hp), bad, m, None{}) : ST.Env}}
  +pl = {N.snaps_plain(k, hp, cells, N.world(k, N.looks(hp), bad, m, None{}), cl, rd) : Yes(Sh.all_plain(ST.rules(eh)))}
  +lo = {Sh.tidy_flat(parts, eh, (%Equal.sym(ST.Env, Sh.flat(eh), N.world(k, N.looks(hp), bad, m, None{}), fl) : Yes(ST.tidy(parts, _)); ti)) : Yes(ST.tidy(parts, eh))}
  +h0 = {N.begin(k, hp, cells, eh, cl, pl, {==}, (%Equal.sym(ST.Env, Sh.flat(eh), N.world(k, N.looks(hp), bad, m, None{}), fl) : N.Ready(hp, cells, _); rd)) : ST.Holds(cells, ST.rules(eh), eh)}
  +ml = {T.either(spared(x, i, j), mild(N.role_at(hp, x), sk), Yes(mild(N.role_at(hp, x), sk)), mild_at(hp, cells, x, 0n, x, parts, i, j, c, N.world(k, N.looks(hp), bad, m, None{}), A.add_zero(x), mi, e, rd), z => Empty.absurd(Yes(mild(N.role_at(hp, x), sk)), R.not_both(spared(x, i, j), z, sp)), z => z) : Yes(mild(N.role_at(hp, x), sk))}
  +ta = {(%Equal.sym(ST.Rule, ST.nth(ST.rules(eh), x), N.snap(k, N.role_at(hp, x), c), N.rule_here(k, hp, cells, x, c, N.world(k, N.looks(hp), bad, m, None{}), rd, e)) : Yes(ST.tame(_, sk)); mild_tame(N.role_at(hp, x), k, c, sk, ml)) : Yes(ST.tame(ST.nth(ST.rules(eh), x), sk))}
  ST.any_visit(Some{c}, List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, w1, w2}, eh, lo, {==}, ta, ST.tidy_at(parts, Some{x}, eh, lo), (%e : ST.FitsAt(ST.nth(ST.rules(eh), x), _, eh); ST.seen(cells, Some{x}, eh, h0)), h0)

def other_visit(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +ns: +List<Bool>, +b: Nat, +n: Nat, +t: B.Tick, +x: Nat, +c: G.Cell, +hp: +List<N.Role>, +bad: Nat, +m: G.Maker, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +rj: ST.Rule, +i: Nat, +j: Nat, +wj: ST.Env, +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +sp: Yes(Bool.not(spared(x, i, j))),
  +y: K.In(k, D.Crew{parts, ms}, None{}, Nat.add(b, N.kept(k, ns, cells)), n, G.Work{cells, done, x <> r, sold, w1, w2}, 0n), +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)), +pw: Z.PaidAt(Some{c}, List.get(&2, G.Part, parts, x), Z.cost(parts, k, x, D.nth_mark(ms, x)), k),
  +ti: Yes(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{}))), +cl: Yes(N.calm(hp)), +mi: Yes(all_mild(hp, 0n, parts, i, j)), +gr: Yes(N.grows(hp, ns)), +rd: N.Ready(hp, cells, N.world(k, N.looks(hp), bad, m, None{})), +ks: Yes(link_kept(rj, N.role_at(hp, j))), +lk: Linked(rj, List.get(&2, G.Cell, cells, j), wj)) -> Kept(k, parts, ms, ns, b, n, hp, N.world(k, N.looks(hp), bad, m, None{}), rj, j, wj, G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))):
  +hv = {other_holds(k, parts, t, x, c, hp, bad, m, cells, done, r, sold, w1, w2, i, j, e, sp, ti, cl, mi, rd) : ST.Holds(G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.snaps(k, hp, cells), N.world(k, N.snaps(k, hp, cells), bad, m, None{}))}
  +fl = {N.world_flat(k, hp, cells, bad, m, None{}, N.world(k, N.looks(hp), bad, m, None{}), rd) : {Sh.flat(N.world(k, N.snaps(k, hp, cells), bad, m, None{})) == N.world(k, N.looks(hp), bad, m, None{}) : ST.Env}}
  (in_more(k, D.Crew{parts, ms}, Nat.add(b, N.kept(k, ns, cells)), Nat.add(b, N.kept(k, ns, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))))), n, G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2})), A.add_le_add_l(b, N.kept(k, ns, cells), N.kept(k, ns, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2})))), N.grow(k, hp, ns, cells, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.world(k, N.snaps(k, hp, cells), bad, m, None{}), {==}, gr, fc, hv)),
    Z.visit_paid(k, parts, ms, Nat.add(b, N.kept(k, ns, cells)), n, t, x, Some{c}, cells, done, r, sold, w1, w2, e, y, ev, tm, fc, pw)),
    ((%fl : N.Ready(hp, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), _); N.again(k, hp, cells, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), N.world(k, N.snaps(k, hp, cells), bad, m, None{}), cl, (%Equal.sym(ST.Env, Sh.flat(N.world(k, N.snaps(k, hp, cells), bad, m, None{})), N.world(k, N.looks(hp), bad, m, None{}), fl) : N.Ready(hp, cells, _); rd), hv)),
      still_linked(rj, k, hp, cells, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), j, N.world(k, N.snaps(k, hp, cells), bad, m, None{}), N.world(k, N.looks(hp), bad, m, None{}), wj, ks, rd, hv, lk)))

# ---- What is asked of the print ----

# i: the machine. j: the one block beside it that carries. ns: those two. hp, ip, jp: the
# plans for visits of others, of i and of j. rj: j's rule in jp. bad: an item but the goal.
type Jail is Data:
  Jail{i: Nat, j: Nat, ns: +List<Bool>, hp: +List<N.Role>, ip: +List<N.Role>, jp: +List<N.Role>, rj: ST.Rule, bad: Nat, mk: G.Maker}

def the_i(q: Jail) -> Nat:
  match q:
    case Jail{i, j, ns, hp, ip, jp, rj, bad, mk}:
      i

def the_j(q: Jail) -> Nat:
  match q:
    case Jail{i, j, ns, hp, ip, jp, rj, bad, mk}:
      j

def the_ns(q: Jail) -> +List<Bool>:
  match q:
    case Jail{i, j, ns, hp, ip, jp, rj, bad, mk}:
      ns

def the_hp(q: Jail) -> +List<N.Role>:
  match q:
    case Jail{i, j, ns, hp, ip, jp, rj, bad, mk}:
      hp

def the_ip(q: Jail) -> +List<N.Role>:
  match q:
    case Jail{i, j, ns, hp, ip, jp, rj, bad, mk}:
      ip

def the_jp(q: Jail) -> +List<N.Role>:
  match q:
    case Jail{i, j, ns, hp, ip, jp, rj, bad, mk}:
      jp

def the_rj(q: Jail) -> ST.Rule:
  match q:
    case Jail{i, j, ns, hp, ip, jp, rj, bad, mk}:
      rj

def the_bad(q: Jail) -> Nat:
  match q:
    case Jail{i, j, ns, hp, ip, jp, rj, bad, mk}:
      bad

def the_mk(q: Jail) -> G.Maker:
  match q:
    case Jail{i, j, ns, hp, ip, jp, rj, bad, mk}:
      mk


def checks(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +q: Jail) -> +List<Bool>:
  [ST.tidy(parts, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), ST.tidy(parts, N.world(k, N.looks(the_ip(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}})), ST.tidy(parts, N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}})), N.calm(the_hp(q)), N.calm(the_ip(q)), N.calm(the_jp(q)),
    N.all_go(the_hp(q), the_ip(q)), N.all_go(the_hp(q), the_jp(q)), N.all_lead(the_hp(q), the_ip(q), Some{the_i(q)}), N.all_lead(the_hp(q), the_jp(q), Some{the_j(q)}),
    N.fixes(the_ip(q), the_ns(q)), N.fixes(the_jp(q), the_ns(q)), N.grows(the_hp(q), the_ns(q)), all_mild(the_hp(q), 0n, parts, the_i(q), the_j(q)),
    suits(ST.Den{}, List.get(&2, G.Part, parts, the_i(q)), N.role_at(the_hp(q), the_i(q))), suits(the_rj(q), List.get(&2, G.Part, parts, the_j(q)), N.role_at(the_hp(q), the_j(q))), link_kept(the_rj(q), N.role_at(the_hp(q), the_j(q))), link_kept(the_rj(q), N.role_at(the_ip(q), the_j(q))),
    N.faces_bare(the_ip(q), ms), N.faces_bare(the_jp(q), ms), Bool.and(ST.calm(the_rj(q)), N.steady(the_rj(q)))]

def all_true(bs: +List<Bool>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{b, r}:
      Bool.and(b, all_true(r))

def nth_true(bs: +List<Bool>, i: Nat) -> Bool:
  match bs i:
    case Nil{} i:
      True{}
    case Con{b, r} 0n:
      b
    case Con{b, r} 1n+p:
      nth_true(r, p)

def pick(bs: +List<Bool>, i: Nat, y: Yes(all_true(bs))) -> Yes(nth_true(bs, i)):
  match bs i:
    case Nil{} i:
      {==}
    case Con{+b, +r} 0n:
      R.and_l(b, all_true(r), y)
    case Con{+b, +r} 1n+p:
      pick(r, p, R.and_r(b, all_true(r), y))

def jailed(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +q: Jail) -> Data:
  Two(Yes(all_true(checks(k, parts, ms, q))), Two({N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role}))


# At the tile's own visit, its neighbours are read off what comes out.
def pure_linked(rj: ST.Rule, c: Maybe<&2, G.Cell>, +e: ST.Env, y: N.ReadyAt(N.Own{rj}, c, e)) -> Linked(rj, c, e):
  match rj c:
    case ST.Mixer{} None{}:
      Unit{}
    case ST.Mixer{} Some{+d}:
      T.or_r(Bool.not(Sh.is_lift(d)), ST.pure(d, e, ST.Mixer{}), y)
    case ST.Any{} c:
      Unit{}
    case ST.Lacks{} c:
      Unit{}
    case ST.Picks{} c:
      Unit{}
    case ST.Den{} c:
      Unit{}
    case ST.Free{} c:
      Unit{}
    case ST.Near{} c:
      Unit{}
    case ST.Heavy{k0, v0} c:
      Unit{}
    case ST.Bin{} c:
      Unit{}
    case ST.Same{u} c:
      Unit{}
    case ST.Dead{u} c:
      Unit{}
    case ST.Wall{d, w} c:
      Unit{}
    case ST.Fresh{p1, n1, a1, b1} c:
      Unit{}

def visit_i(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +ns: +List<Bool>, +b: Nat, +n: Nat, +t: B.Tick, +x: Nat, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +q: Jail, +c: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +ck: Yes(all_true(checks(k, parts, ms, q))), +ei: {N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role}, +xi: {x == the_i(q) : Nat}, +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +y: K.In(k, D.Crew{parts, Z.less(ms, the_i(q))}, None{}, Nat.add(b, N.kept(k, the_ns(q), cells)), n, G.Work{cells, done, x <> r, sold, w1, w2}, 0n),
  +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g)), +rd: N.Ready(the_hp(q), cells, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), +lk: Linked(the_rj(q), List.get(&2, G.Cell, cells, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))) -> Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))):
  special_go(acts(List.get(&2, G.Part, parts, x), c), k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, t, x, c, the_hp(q), the_ip(q), ST.Den{}, the_bad(q), the_mk(q), cells, done, r, sold, w1, w2, the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}), {==}, e, y, ev, tm, fc,
    pick(checks(k, parts, ms, q), 1n, ck), pick(checks(k, parts, ms, q), 10n, ck), pick(checks(k, parts, ms, q), 4n, ck), (%Equal.sym(Nat, x, the_i(q), xi) : Yes(N.all_lead(the_hp(q), the_ip(q), Some{_})); pick(checks(k, parts, ms, q), 8n, ck)), pick(checks(k, parts, ms, q), 6n, ck), (%Equal.sym(Nat, x, the_i(q), xi) : {N.role_at(the_ip(q), _) == N.Own{ST.Den{}} : N.Role}; ei), {==},
    N.dulls(the_ip(q), ms, cells, G.Plant{parts, feeds, gauge}, cells, 0n, g, {==}, pick(checks(k, parts, ms, q), 18n, ck), sy), rd,
    (%Equal.sym(Nat, x, the_i(q), xi) : Yes(suits(ST.Den{}, List.get(&2, G.Part, parts, _), N.role_at(the_hp(q), _))); pick(checks(k, parts, ms, q), 14n, ck)), Unit{}, lk,
    hv => rx => still_linked(the_rj(q), k, the_ip(q), cells, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), the_j(q), N.world(k, N.snaps(k, the_ip(q), cells), the_bad(q), the_mk(q), Some{ST.Tally{sold, done}}), N.world(k, N.looks(the_ip(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}), pick(checks(k, parts, ms, q), 17n, ck), rx, hv, lk))


def relink(+k: FF.Orb, +q: Jail, +cells: +List<G.Cell>, +ds: +List<G.Cell>, +h: Maybe<&2, ST.Tally>, +he: {Sh.flat_tally(h) == Some{ST.Tally{0n, Nil{}}} : Maybe<&2, ST.Tally>}, +cl: Yes(N.calm(the_jp(q))), +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role},
  hv: ST.Holds(ds, N.snaps(k, the_jp(q), cells), N.world(k, N.snaps(k, the_jp(q), cells), the_bad(q), the_mk(q), h)), +rx: N.Ready(the_jp(q), cells, N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))) -> Linked(the_rj(q), List.get(&2, G.Cell, ds, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}})):
  +ex = {N.world(k, N.snaps(k, the_jp(q), cells), the_bad(q), the_mk(q), h) : ST.Env}
  +fl = {Equal.trans(ST.Env, Sh.flat(ex), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Sh.flat_tally(h)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}), N.world_flat(k, the_jp(q), cells, the_bad(q), the_mk(q), h, N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}), rx),
    Equal.cong(Maybe<&2, ST.Tally>, ST.Env, z => N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), z), Sh.flat_tally(h), Some{ST.Tally{0n, Nil{}}}, he)) : {Sh.flat(ex) == N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}) : ST.Env}}
  pure_linked(the_rj(q), List.get(&2, G.Cell, ds, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}), (%ej : N.ReadyAt(_, List.get(&2, G.Cell, ds, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}));
    N.ready_at(the_jp(q), ds, the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}), (%fl : N.Ready(the_jp(q), ds, _); N.again(k, the_jp(q), cells, ds, ex, cl, (%Equal.sym(ST.Env, Sh.flat(ex), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}), fl) : N.Ready(the_jp(q), cells, _); rx), hv)))))

def visit_j(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +b: Nat, +n: Nat, +t: B.Tick, +x: Nat, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +q: Jail, +c: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +ck: Yes(all_true(checks(k, parts, ms, q))), +ei: {N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role}, +xj: {x == the_j(q) : Nat}, +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +y: K.In(k, D.Crew{parts, Z.less(ms, the_i(q))}, None{}, Nat.add(b, N.kept(k, the_ns(q), cells)), n, G.Work{cells, done, x <> r, sold, w1, w2}, 0n), +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g)), +rd: N.Ready(the_hp(q), cells, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), +lk: Linked(the_rj(q), List.get(&2, G.Cell, cells, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))) -> Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))):
  special_go(acts(List.get(&2, G.Part, parts, x), c), k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, t, x, c, the_hp(q), the_jp(q), the_rj(q), the_bad(q), the_mk(q), cells, done, r, sold, w1, w2, the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}), {==}, e, y, ev, tm, fc,
    pick(checks(k, parts, ms, q), 2n, ck), pick(checks(k, parts, ms, q), 11n, ck), pick(checks(k, parts, ms, q), 5n, ck), (%Equal.sym(Nat, x, the_j(q), xj) : Yes(N.all_lead(the_hp(q), the_jp(q), Some{_})); pick(checks(k, parts, ms, q), 9n, ck)), pick(checks(k, parts, ms, q), 7n, ck), (%Equal.sym(Nat, x, the_j(q), xj) : {N.role_at(the_jp(q), _) == N.Own{the_rj(q)} : N.Role}; ej), pick(checks(k, parts, ms, q), 20n, ck),
    N.dulls(the_jp(q), ms, cells, G.Plant{parts, feeds, gauge}, cells, 0n, g, {==}, pick(checks(k, parts, ms, q), 19n, ck), sy), rd,
    (%Equal.sym(Nat, x, the_j(q), xj) : Yes(suits(the_rj(q), List.get(&2, G.Part, parts, _), N.role_at(the_hp(q), _))); pick(checks(k, parts, ms, q), 15n, ck)), (%e : Linked(the_rj(q), _, N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}})); (%Equal.sym(Nat, x, the_j(q), xj) : Linked(the_rj(q), List.get(&2, G.Cell, cells, _), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}})); lk)), lk,
    hv => rx => relink(k, q, cells, G.cells_of(G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))), Some{ST.Tally{sold, done}}, {==}, pick(checks(k, parts, ms, q), 5n, ck), ej, hv, rx))

def neither(a: Bool, b: Bool, x: Yes(Bool.not(a)), y: Yes(Bool.not(b))) -> Yes(Bool.not(Bool.or(a, b))):
  match a:
    case True{}:
      x
    case False{}:
      y

def visit_o(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +b: Nat, +n: Nat, +t: B.Tick, +x: Nat, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +q: Jail, +c: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +ck: Yes(all_true(checks(k, parts, ms, q))), +ei: {N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role}, +ni: Yes(Bool.not(Nat.is_eq(x, the_i(q)))), +nj: Yes(Bool.not(Nat.is_eq(x, the_j(q)))), +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +y: K.In(k, D.Crew{parts, Z.less(ms, the_i(q))}, None{}, Nat.add(b, N.kept(k, the_ns(q), cells)), n, G.Work{cells, done, x <> r, sold, w1, w2}, 0n), +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g)), +rd: N.Ready(the_hp(q), cells, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), +lk: Linked(the_rj(q), List.get(&2, G.Cell, cells, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))) -> Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))):
  other_visit(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, t, x, c, the_hp(q), the_bad(q), the_mk(q), cells, done, r, sold, w1, w2, the_rj(q), the_i(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}), e, neither(Nat.is_eq(x, the_i(q)), Nat.is_eq(x, the_j(q)), ni, nj), y, ev, tm, fc,
    Z.paid_other(Nat.is_eq(x, the_i(q)), x, the_i(q), parts, ms, cells, Some{c}, G.Plant{parts, feeds, gauge}, g, k, e, {==}, sy, z => Empty.absurd(Z.PaidAt(Some{c}, List.get(&2, G.Part, parts, x), Z.cost(parts, k, x, D.nth_mark(Z.less(ms, the_i(q)), x)), k), R.not_both(Nat.is_eq(x, the_i(q)), z, ni))),
    pick(checks(k, parts, ms, q), 0n, ck), pick(checks(k, parts, ms, q), 3n, ck), pick(checks(k, parts, ms, q), 13n, ck), pick(checks(k, parts, ms, q), 12n, ck), rd, pick(checks(k, parts, ms, q), 16n, ck), lk)

def visit_two(bj: Bool, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +b: Nat, +n: Nat, +t: B.Tick, +x: Nat, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +q: Jail, +c: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +ck: Yes(all_true(checks(k, parts, ms, q))), +ei: {N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role}, +ni: Yes(Bool.not(Nat.is_eq(x, the_i(q)))), +nj: {Nat.is_eq(x, the_j(q)) == bj : Bool}, +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +y: K.In(k, D.Crew{parts, Z.less(ms, the_i(q))}, None{}, Nat.add(b, N.kept(k, the_ns(q), cells)), n, G.Work{cells, done, x <> r, sold, w1, w2}, 0n), +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g)), +rd: N.Ready(the_hp(q), cells, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), +lk: Linked(the_rj(q), List.get(&2, G.Cell, cells, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))) -> Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))):
  match bj:
    case True{}:
      visit_j(k, parts, ms, b, n, t, x, feeds, gauge, g, q, c, cells, done, r, sold, w1, w2, ck, ei, ej, A.eq_of_is_eq(x, the_j(q), nj), e, y, ev, tm, fc, sy, rd, lk)
    case False{}:
      visit_o(k, parts, ms, b, n, t, x, feeds, gauge, g, q, c, cells, done, r, sold, w1, w2, ck, ei, ej, ni, (%Equal.sym(Bool, Nat.is_eq(x, the_j(q)), False{}, nj) : Yes(Bool.not(_)); {==}), e, y, ev, tm, fc, sy, rd, lk)

def visit_one(bi: Bool, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +b: Nat, +n: Nat, +t: B.Tick, +x: Nat, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +q: Jail, +c: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +ck: Yes(all_true(checks(k, parts, ms, q))), +ei: {N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role}, +ni: {Nat.is_eq(x, the_i(q)) == bi : Bool}, +e: {List.get(&2, G.Cell, cells, x) == Some{c} : Maybe<&2, G.Cell>}, +y: K.In(k, D.Crew{parts, Z.less(ms, the_i(q))}, None{}, Nat.add(b, N.kept(k, the_ns(q), cells)), n, G.Work{cells, done, x <> r, sold, w1, w2}, 0n), +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g)), +rd: N.Ready(the_hp(q), cells, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), +lk: Linked(the_rj(q), List.get(&2, G.Cell, cells, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))) -> Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  G.settle(x, G.update(List.get(&2, G.Part, parts, x), c, parts, t, x, G.Work{cells, done, r, sold, w1, w2}))):
  match bi:
    case True{}:
      visit_i(k, parts, ms, the_ns(q), b, n, t, x, feeds, gauge, g, q, c, cells, done, r, sold, w1, w2, ck, ei, ej, A.eq_of_is_eq(x, the_i(q), ni), e, y, ev, tm, fc, sy, rd, lk)
    case False{}:
      visit_two(Nat.is_eq(x, the_j(q)), k, parts, ms, b, n, t, x, feeds, gauge, g, q, c, cells, done, r, sold, w1, w2, ck, ei, ej, (%Equal.sym(Bool, Nat.is_eq(x, the_i(q)), False{}, ni) : Yes(Bool.not(_)); {==}), {==}, e, y, ev, tm, fc, sy, rd, lk)

def visit_any(cell: Maybe<&2, G.Cell>, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +b: Nat, +n: Nat, +t: B.Tick, +x: Nat, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +q: Jail, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +ck: Yes(all_true(checks(k, parts, ms, q))), +ei: {N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role}, +e: {List.get(&2, G.Cell, cells, x) == cell : Maybe<&2, G.Cell>}, +y: K.In(k, D.Crew{parts, Z.less(ms, the_i(q))}, None{}, Nat.add(b, N.kept(k, the_ns(q), cells)), n, G.Work{cells, done, x <> r, sold, w1, w2}, 0n), +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g)), +rd: N.Ready(the_hp(q), cells, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), +lk: Linked(the_rj(q), List.get(&2, G.Cell, cells, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))) -> Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  G.visit(cell, List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, w1, w2})):
  match cell:
    case None{}:
      (Z.visit_paid(k, parts, Z.less(ms, the_i(q)), Nat.add(b, N.kept(k, the_ns(q), cells)), n, t, x, None{}, cells, done, r, sold, w1, w2, e, y, ev, tm, fc, Unit{}), (rd, lk))
    case Some{+c}:
      visit_one(Nat.is_eq(x, the_i(q)), k, parts, ms, b, n, t, x, feeds, gauge, g, q, c, cells, done, r, sold, w1, w2, ck, ei, ej, {==}, e, y, ev, tm, fc, sy, rd, lk)


# ---- A tick, and all of them ----


def run_ban(fuel: Nat, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +q: Jail, +t: B.Tick, w: G.Work, y: Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  w), +ev: Yes(O.even(k)), +co: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +ck: Yes(all_true(checks(k, parts, ms, q))), +ei: {N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role}, +fc: Yes(FF.clean(G.cells_of(w), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(w), 0n, g))) -> Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  G.run(fuel, parts, t, w)):
  match fuel w:
    case 0n G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 0n G.Work{cells, done, Con{j, r}, sold, wrong, lost}:
      y
    case 1n+f G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 1n+f G.Work{+cells, +done, Con{+j, +r}, +sold, +wrong, +lost}:
      (+y1, +y3) = y
      +rd = {ST.fst(N.Ready(the_hp(q), cells, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), Linked(the_rj(q), List.get(&2, G.Cell, cells, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}})), y3) : N.Ready(the_hp(q), cells, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}))}
      +lk = {ST.snd(N.Ready(the_hp(q), cells, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), Linked(the_rj(q), List.get(&2, G.Cell, cells, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}})), y3) : Linked(the_rj(q), List.get(&2, G.Cell, cells, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))}
      +v = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      +cl = {List.get(&2, G.Cell, cells, j) : Maybe<&2, G.Cell>}
      +pt = {List.get(&2, G.Part, parts, j) : Maybe<&2, G.Part>}
      run_ban(f, k, parts, ms, feeds, gauge, g, b, n, q, t, G.visit(cl, pt, parts, t, j, v),
        visit_any(cl, k, parts, ms, b, n, t, j, feeds, gauge, g, q, cells, done, r, sold, wrong, lost, ck, ei, ej, {==}, y1, ev, tm, fc, sy, rd, lk), ev, co, tm, ck, ei, ej,
        FF.visit_ok(cl, pt, parts, t, j, v, k, co, FF.timed_at(parts, j, k, tm), FF.seen_at(cells, j, k, fc), fc),
        K.say_visit(ms, parts, feeds, gauge, t, j, v, 0n, g, sy))

def ran_ban(p: G.Pour, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +q: Jail, +t: B.Tick, y: Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  G.work_of(p)), +ev: Yes(O.even(k)), +co: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +ck: Yes(all_true(checks(k, parts, ms, q))), +ei: {N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role}, +fc: Yes(FF.clean(G.cells_of(G.work_of(p)), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(G.work_of(p)), 0n, g))) -> Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  G.work_of(G.ran(parts, t, p))):
  match p:
    case G.Pour{levels, +w}:
      run_ban(Nat.mul(4n, List.length(&2, G.Part, parts)), k, parts, ms, feeds, gauge, g, b, n, q, t, w, y, ev, co, tm, ck, ei, ej, fc, sy)

# The inlets hand over what they have.
def feeds_flat(fs: +List<G.Feed>, +parts: +List<G.Part>, +e: ST.Env) -> {ST.feeds_ok(fs, parts, Sh.flat(e)) == ST.feeds_ok(fs, parts, e) : Bool}:
  match fs:
    case Nil{}:
      {==}
    case Con{G.Feed{+entry, dir, back, +item, rate}, +r}:
      +f = {Sh.flat(e) : ST.Env}
      Sh.both(ST.safe(G.part_at(parts, entry), f, ST.rule_at(f, entry), item), ST.safe(G.part_at(parts, entry), e, ST.rule_at(e, entry), item), ST.feeds_ok(r, parts, f), ST.feeds_ok(r, parts, e),
        Sh.safe_flat(G.part_at(parts, entry), e, entry, item), feeds_flat(r, parts, e))


def pour_ban(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +q: Jail, +t: B.Tick, +levels: +List<Nat>, +cells: +List<G.Cell>, +order: +List<Nat>, +y: K.In(k, D.Crew{parts, Z.less(ms, the_i(q))}, None{}, Nat.add(b, N.kept(k, the_ns(q), cells)), n, G.work_of(G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}), 0n), +ev: Yes(O.even(k)), +co: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +ck: Yes(all_true(checks(k, parts, ms, q))), +ei: {N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role},
  +ne: Yes(K.others(feeds, D.goal(k))), +fo: Yes(ST.feeds_ok(feeds, parts, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}))), +fc: Yes(FF.clean(cells, k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g)), +rd: N.Ready(the_hp(q), cells, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), +lk: Linked(the_rj(q), List.get(&2, G.Cell, cells, the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))) -> Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}))):
  +hp = {the_hp(q) : +List<N.Role>}
  +eh = {N.world(k, N.snaps(k, hp, cells), the_bad(q), the_mk(q), None{}) : ST.Env}
  +qh = {N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}) : ST.Env}
  +cl = {pick(checks(k, parts, ms, q), 3n, ck) : Yes(N.calm(hp))}
  +fl = {N.world_flat(k, hp, cells, the_bad(q), the_mk(q), None{}, qh, rd) : {Sh.flat(eh) == qh : ST.Env}}
  +re = {(%Equal.sym(ST.Env, Sh.flat(eh), qh, fl) : N.Ready(hp, cells, _); rd) : N.Ready(hp, cells, Sh.flat(eh))}
  +h0 = {N.begin(k, hp, cells, eh, cl, N.snaps_plain(k, hp, cells, qh, cl, rd), {==}, re) : ST.Holds(cells, ST.rules(eh), eh)}
  +lo = {Sh.tidy_flat(parts, eh, (%Equal.sym(ST.Env, Sh.flat(eh), qh, fl) : Yes(ST.tidy(parts, _)); pick(checks(k, parts, ms, q), 0n, ck))) : Yes(ST.tidy(parts, eh))}
  +fe = {(%feeds_flat(feeds, parts, eh) : Yes(_); (%Equal.sym(ST.Env, Sh.flat(eh), qh, fl) : Yes(ST.feeds_ok(feeds, parts, _)); fo)) : Yes(ST.feeds_ok(feeds, parts, eh))}
  +ds = {G.cells_of(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}))) : +List<G.Cell>}
  +hv = {ST.held_all(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), eh, ST.pour_ok(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}, eh, lo, fe, ST.good_of(G.work_of(G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}), eh, {==}, h0))) : ST.Holds(ds, N.snaps(k, hp, cells), eh)}
  +c0 = {N.kept(k, the_ns(q), cells) : Nat}
  +c1 = {N.kept(k, the_ns(q), ds) : Nat}
  (in_more(k, D.Crew{parts, Z.less(ms, the_i(q))}, Nat.add(b, c0), Nat.add(b, c1), n, G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), A.add_le_add_l(b, c0, c1, N.grow(k, hp, the_ns(q), cells, ds, eh, {==}, pick(checks(k, parts, ms, q), 12n, ck), fc, hv)),
    K.pour_in(feeds, D.Box{k, D.Crew{parts, Z.less(ms, the_i(q))}, None{}, Nat.add(b, c0), n}, tm, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}, y, ne)),
    ((%fl : N.Ready(hp, ds, _); N.again(k, hp, cells, ds, eh, cl, re, hv)), still_linked(the_rj(q), k, hp, cells, ds, the_j(q), eh, qh, N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}), pick(checks(k, parts, ms, q), 16n, ck), rd, hv, lk)))

def Step(r: G.After, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +q: Jail) -> Data:
  match r:
    case G.After{+s, +sold}:
      Two(K.Done(G.After{s, sold}, k, D.Crew{parts, Z.less(ms, the_i(q))}, Nat.add(b, N.kept(k, the_ns(q), W.cells_of(s))), n), Two(N.Ready(the_hp(q), W.cells_of(s), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), Linked(the_rj(q), List.get(&2, G.Cell, W.cells_of(s), the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))))

def close_ban(p: G.Pour, +clock: Nat, +fault: Bool, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +q: Jail, y: Kept(k, parts, Z.less(ms, the_i(q)), the_ns(q), b, n, the_hp(q), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), the_rj(q), the_j(q), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}),  G.work_of(p))) -> Step(G.close(p, clock, fault), k, parts, ms, feeds, gauge, g, b, n, q):
  match p:
    case G.Pour{+levels, G.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      (+y1, +y2) = y
      (K.close_in(G.Pour{levels, G.Work{cells, done, todo, sold, wrong, lost}}, clock, fault, k, D.Crew{parts, Z.less(ms, the_i(q))}, Nat.add(b, N.kept(k, the_ns(q), cells)), n, y1), y2)

def tick_ban(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +q: Jail, s: G.State, +y: Le(Nat.add(K.cells_in(k, s), Nat.mul(D.count(k), n)), Nat.add(b, N.kept(k, the_ns(q), W.cells_of(s)))), +l: Le(K.turns_in(D.Crew{parts, Z.less(ms, the_i(q))}, s), n), +ev: Yes(O.even(k)), +co: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +ck: Yes(all_true(checks(k, parts, ms, q))), +ei: {N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role},
  +ne: Yes(K.others(feeds, D.goal(k))), +fo: Yes(ST.feeds_ok(feeds, parts, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}))), +fc: Yes(FF.clean(W.cells_of(s), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g)), +rd: N.Ready(the_hp(q), W.cells_of(s), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), +lk: Linked(the_rj(q), List.get(&2, G.Cell, W.cells_of(s), the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))) -> Step(G.tick(G.Plant{parts, feeds, gauge}, s), k, parts, ms, feeds, gauge, g, b, n, q):
  match s:
    case G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +u = {D.Crew{parts, Z.less(ms, the_i(q))} : D.Crew}
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +p = {G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}) : G.Pour}
      +z = {Nat.mul(D.count(k), D.turns(u, order)) : Nat}
      +c = {D.total(k, cells, None{}) : Nat}
      +bb = {Nat.add(b, N.kept(k, the_ns(q), cells)) : Nat}
      close_ban(G.ran(parts, t, p), B.later(clock), fault, k, parts, ms, feeds, gauge, g, b, n, q,
        ran_ban(p, k, parts, ms, feeds, gauge, g, b, n, q, t, pour_ban(k, parts, ms, feeds, gauge, g, b, n, q, t, levels, cells, order,
        R.and_i(Nat.is_le(Nat.add(Nat.add(c, z), 0n), bb), Nat.is_le(D.turns(u, order), n),
          A.le_trans(Nat.add(Nat.add(c, z), 0n), Nat.add(c, Nat.mul(D.count(k), n)), bb, U.by([c, z, Nat.mul(D.count(k), n)], U.P{U.P{U.V{0n}, U.V{1n}}, U.O{}}, U.P{U.V{0n}, U.V{2n}}, U.V{1n}, U.V{2n}, {==}, A.mul_le_mul_l(D.count(k), D.turns(u, order), n, l)), y), l),
        ev, co, tm, ck, ei, ej, ne, fo, fc, sy, rd, lk), ev, co, tm, ck, ei, ej,
          FF.pour_ok(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}, k, fc), K.say_pour(ms, parts, feeds, gauge, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}, 0n, g, sy)))

def le_cancel(a: Nat, +b: Nat, +c: Nat, y: Le(Nat.add(a, b), Nat.add(a, c))) -> Le(b, c):
  match a:
    case 0n:
      y
    case 1n++p:
      le_cancel(p, b, c, y)

def pay_le(b: Bool, +n: Nat) -> Le(D.pay(b, n), n):
  match b:
    case True{}:
      A.le_refl(n)
    case False{}:
      A.zero_le(n)

# What is kept is part of what is there.
def kept_le(+k: FF.Orb, ns: +List<Bool>, cs: +List<G.Cell>) -> Le(N.kept(k, ns, cs), D.total(k, cs, None{})):
  match ns cs:
    case Nil{} cs:
      A.zero_le(D.total(k, cs, None{}))
    case Con{b, r} Nil{}:
      {==}
    case Con{+b, +r} Con{+c, +t}:
      A.add_le_add(D.pay(b, D.mass(k, c)), D.mass(k, c), N.kept(k, r, t), D.total(k, t, None{}), pay_le(b, D.mass(k, c)), kept_le(k, r, t))

def kept_in(+k: FF.Orb, +ns: +List<Bool>, s: G.State) -> Le(N.kept(k, ns, W.cells_of(s)), K.cells_in(k, s)):
  match s:
    case G.State{+cells, order, levels, clock, warm, fault}:
      kept_le(k, ns, cells)

# A tick that sold a, and leaves c with v of it kept, out of e and what was kept.
def left_over(+a: Nat, +c: Nat, +v: Nat, +e: Nat, +vc: Le(v, c), +y: Le(Nat.add(a, c), Nat.add(e, v))) -> Two({Nat.add(a, Nat.sub(e, a)) == e : Nat}, Le(c, Nat.add(Nat.sub(e, a), v))):
  +l = {le_cancel(c, a, e, A.le_trans(Nat.add(c, a), Nat.add(e, v), Nat.add(c, e), (%A.add_comm(a, c) : Le(_, Nat.add(e, v)); y), (%A.add_comm(e, c) : Le(Nat.add(e, v), _); A.add_le_add_l(e, v, c, vc)))) : Le(a, e)}
  +z = {A.add_sub_of_le(a, e, l) : {Nat.add(a, Nat.sub(e, a)) == e : Nat}}
  (z, le_cancel(a, c, Nat.add(Nat.sub(e, a), v), (%A.add_assoc(a, Nat.sub(e, a), v) : Le(Nat.add(a, c), _); (%Equal.sym(Nat, Nat.add(a, Nat.sub(e, a)), e, z) : Le(Nat.add(a, c), Nat.add(_, v)); y))))

def add_up(+a: Nat, +d: Nat, +e: Nat, +x: Nat, +t: Nat, z: {Nat.add(a, d) == e : Nat}, y: Le(x, Nat.add(d, t))) -> Le(Nat.add(a, x), Nat.add(e, t)):
  %z : Le(Nat.add(a, x), Nat.add(_, t))
  %Equal.sym(Nat, Nat.add(Nat.add(a, d), t), Nat.add(a, Nat.add(d, t)), A.add_assoc(a, d, t)) : Le(Nat.add(a, x), _)
  A.add_le_add_l(a, x, Nat.add(d, t), y)

# A tick and all that follows.
def ban_more(r: G.After, +m: G.Plant, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +q: Jail, +p: Nat, +t: Nat, +e: Nat, y: Step(r, k, parts, ms, feeds, gauge, g, Nat.add(b, p), n, q),
  f: @+d:Nat -> Le(K.turns_in(D.Crew{parts, Z.less(ms, the_i(q))}, L.live_state(G.after(m, r))), n) -> Le(K.cells_in(k, L.live_state(G.after(m, r))), Nat.add(d, N.kept(k, the_ns(q), W.cells_of(L.live_state(G.after(m, r)))))) -> N.Ready(the_hp(q), W.cells_of(L.live_state(G.after(m, r))), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})) -> Linked(the_rj(q), List.get(&2, G.Cell, W.cells_of(L.live_state(G.after(m, r))), the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}})) ->
    Le(Nat.mul(D.ticks(k), e), Nat.add(d, Nat.mul(t, p)))) -> Le(Nat.mul(D.ticks(k), Nat.add(G.report_of(r), e)), Nat.add(b, Nat.add(p, Nat.mul(t, p)))):
  match r:
    case G.After{+s, +sold}:
      (+y1, w) = y
      (rd, lk) = w
      +tk = {D.ticks(k) : Nat}
      +a = {Nat.mul(sold, tk) : Nat}
      +c = {K.cells_in(k, s) : Nat}
      +v = {N.kept(k, the_ns(q), W.cells_of(s)) : Nat}
      +bp = {Nat.add(b, p) : Nat}
      +o1 = {Nat.is_le(Nat.add(a, c), Nat.add(bp, v)) : Bool}
      +o2 = {Nat.is_le(K.turns_in(D.Crew{parts, Z.less(ms, the_i(q))}, s), n) : Bool}
      +d = {Nat.sub(bp, a) : Nat}
      +lo = {left_over(a, c, v, bp, kept_in(k, the_ns(q), s), R.and_l(o1, o2, y1)) : Two({Nat.add(a, d) == bp : Nat}, Le(c, Nat.add(d, v)))}
      +x = {Nat.mul(tk, e) : Nat}
      +tp = {Nat.mul(t, p) : Nat}
      %Equal.sym(Nat, Nat.mul(tk, Nat.add(sold, e)), Nat.add(Nat.mul(tk, sold), x), A.mul_add(tk, sold, e)) : Le(_, Nat.add(b, Nat.add(p, tp)))
      %A.mul_comm(sold, tk) : Le(Nat.add(_, x), Nat.add(b, Nat.add(p, tp)))
      %A.add_assoc(b, p, tp) : Le(Nat.add(a, x), _)
      add_up(a, d, bp, x, tp, ST.fst({Nat.add(a, d) == bp : Nat}, Le(c, Nat.add(d, v)), lo), f(d, R.and_r(o1, o2, y1), ST.snd({Nat.add(a, d) == bp : Nat}, Le(c, Nat.add(d, v)), lo), rd, lk))

# As FloorFlood.all_ticks, without the jailed machine.
def ban_ticks(w: +List<S.Haul>, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +q: Jail, +s: G.State, +y: Le(K.cells_in(k, s), Nat.add(b, N.kept(k, the_ns(q), W.cells_of(s)))), +l: Le(K.turns_in(D.Crew{parts, Z.less(ms, the_i(q))}, s), n), +ev: Yes(O.even(k)), +co: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +ck: Yes(all_true(checks(k, parts, ms, q))), +ei: {N.role_at(the_ip(q), the_i(q)) == N.Own{ST.Den{}} : N.Role}, +ej: {N.role_at(the_jp(q), the_j(q)) == N.Own{the_rj(q)} : N.Role},
  +ne: Yes(K.others(feeds, D.goal(k))), +fo: Yes(ST.feeds_ok(feeds, parts, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}))), +fc: Yes(FF.clean(W.cells_of(s), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g)), +rd: N.Ready(the_hp(q), W.cells_of(s), N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{})), +lk: Linked(the_rj(q), List.get(&2, G.Cell, W.cells_of(s), the_j(q)), N.world(k, N.looks(the_jp(q)), the_bad(q), the_mk(q), Some{ST.Tally{0n, Nil{}}}))) ->
    Le(Nat.mul(D.ticks(k), L.gained(~G.report, w, G.Plant{parts, feeds, gauge}, s)), Nat.add(b, Nat.mul(S.ticks(w), Nat.mul(D.count(k), n)))):
  match w:
    case Nil{}:
      %Equal.sym(Nat, Nat.mul(D.ticks(k), 0n), 0n, A.mul_zero(D.ticks(k))) : Le(_, Nat.add(b, 0n))
      A.zero_le(Nat.add(b, 0n))
    case Con{S.Haul{+bs}, +rest}:
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +f2 = {L.loaded(feeds, bs) : +List<G.Feed>}
      +m2 = {G.Plant{parts, f2, gauge} : G.Plant}
      +c = {K.cells_in(k, s) : Nat}
      +p = {Nat.mul(D.count(k), n) : Nat}
      +v = {N.kept(k, the_ns(q), W.cells_of(s)) : Nat}
      +s2 = {L.after(m, S.Haul{bs}, s) : G.State}
      ban_more(G.tick(m2, s), m2, k, parts, ms, f2, gauge, g, b, n, q, p, S.ticks(rest), L.gained(~G.report, rest, m, s2),
        tick_ban(k, parts, ms, f2, gauge, g, Nat.add(b, p), n, q, s,
          A.le_trans(Nat.add(c, p), Nat.add(Nat.add(b, v), p), Nat.add(Nat.add(b, p), v), A.add_le_add_r(c, Nat.add(b, v), p, y), U.by([b, v, p], U.P{U.P{U.V{0n}, U.V{1n}}, U.V{2n}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.V{1n}}, U.O{}, U.O{}, {==}, {==})), l,
          ev, co, tm, ck, ei, ej, K.loaded_others(feeds, bs, D.goal(k), ne), ST.loaded_ok(feeds, bs, parts, N.world(k, N.looks(the_hp(q)), the_bad(q), the_mk(q), None{}), fo), fc, K.say_loaded(ms, parts, feeds, gauge, bs, W.cells_of(s), 0n, g, sy), rd, lk),
        d => tn => z => r2 => l2 => ban_ticks(rest, k, parts, ms, feeds, gauge, g, d, n, q, s2, z, tn, ev, co, tm, ck, ei, ej, ne, fo,
          FL.after_fine(s2, k, FF.step_fine(m, S.Haul{bs}, s, k, co, tm, FL.to_fine(s, k, fc))), W.say_step(ms, m, S.Haul{bs}, s, 0n, g, sy), r2, l2))
