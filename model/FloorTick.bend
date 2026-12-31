import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorFlow.bend as O
import ./FloorHand.bend as H
import ./FloorKind.bend as KD
import ./FloorLift.bend as V
import ./FloorMade.bend as D
import ./FloorRoom.bend as R
import ./FloorStill.bend as F
import ./FloorSums.bend as U
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# WHAT A PRINT DELIVERS IS MADE BY THE MACHINES THAT MAY WORK (all_ticks): in a
# number of ticks, no more of the goal leaves than was inside at the start and
# what those machines can make in that time.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- The marks hold through a tick ----

def says_visit(a: W.Mark, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +gauge: Nat, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +g: Nat, +y: Yes(W.says(a, G.Plant{parts, feeds, gauge}, G.cells_of(w), k, g))) ->
    Yes(W.says(a, G.Plant{parts, feeds, gauge}, G.cells_of(G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts, i), parts, t, i, w)), k, g)):
  match a:
    case W.Bare{}:
      +cs = {G.cells_of(w) : +List<G.Cell>}
      KD.visit_ok(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w, k, KD.seen_at(cs, i, k, y), y)
    case W.Lone{}:
      +cs = {G.cells_of(w) : +List<G.Cell>}
      +v = {G.visit(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w) : G.Work}
      +al = {R.and_l(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)), F.good(cs, k, g), y) : Yes(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)))}
      +lo = {R.and_l(F.lone(parts, k), F.off_feeds(feeds, k), al) : Yes(F.lone(parts, k))}
      +gd = {R.and_r(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)), F.good(cs, k, g), y) : Yes(F.good(cs, k, g))}
      R.and_i(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)), F.good(G.cells_of(v), k, g), al,
        F.visit_good(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w, k, g, lo, F.lone_at(parts, i, k, lo), F.seen_at(cs, i, k, g, gd), gd))
    case W.May{}:
      {==}

def say_visit(ms: +List<W.Mark>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +gauge: Nat, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +g: Nat, +y: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(w), k, g))) ->
    Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts, i), parts, t, i, w)), k, g)):
  match ms:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +cs = {G.cells_of(w) : +List<G.Cell>}
      +ds = {G.cells_of(G.visit(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w)) : +List<G.Cell>}
      R.and_i(W.says(a, m, ds, k, g), W.all_say(r, m, ds, 1n+k, g), says_visit(a, parts, feeds, gauge, t, i, w, k, g, R.and_l(W.says(a, m, cs, k, g), W.all_say(r, m, cs, 1n+k, g), y)),
        say_visit(r, parts, feeds, gauge, t, i, w, 1n+k, g, R.and_r(W.says(a, m, cs, k, g), W.all_say(r, m, cs, 1n+k, g), y)))

def says_pour(a: W.Mark, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +gauge: Nat, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +k: Nat, +g: Nat, +y: Yes(W.says(a, G.Plant{parts, feeds, gauge}, G.cells_of(G.work_of(acc)), k, g))) ->
    Yes(W.says(a, G.Plant{parts, feeds, gauge}, G.cells_of(G.work_of(G.pour(feeds, parts, t, levels, acc))), k, g)):
  match a:
    case W.Bare{}:
      KD.pour_ok(feeds, parts, t, levels, acc, k, y)
    case W.Lone{}:
      +cs = {G.cells_of(G.work_of(acc)) : +List<G.Cell>}
      +al = {R.and_l(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)), F.good(cs, k, g), y) : Yes(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)))}
      R.and_i(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)), F.good(G.cells_of(G.work_of(G.pour(feeds, parts, t, levels, acc))), k, g), al,
        F.pour_good(feeds, parts, t, levels, acc, k, g, R.and_l(F.lone(parts, k), F.off_feeds(feeds, k), al), R.and_r(F.lone(parts, k), F.off_feeds(feeds, k), al), R.and_r(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)), F.good(cs, k, g), y)))
    case W.May{}:
      {==}

def say_pour(ms: +List<W.Mark>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +gauge: Nat, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +k: Nat, +g: Nat, +y: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(G.work_of(acc)), k, g))) ->
    Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(G.work_of(G.pour(feeds, parts, t, levels, acc))), k, g)):
  match ms:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +cs = {G.cells_of(G.work_of(acc)) : +List<G.Cell>}
      +ds = {G.cells_of(G.work_of(G.pour(feeds, parts, t, levels, acc))) : +List<G.Cell>}
      R.and_i(W.says(a, m, ds, k, g), W.all_say(r, m, ds, 1n+k, g), says_pour(a, parts, feeds, gauge, t, levels, acc, k, g, R.and_l(W.says(a, m, cs, k, g), W.all_say(r, m, cs, 1n+k, g), y)),
        say_pour(r, parts, feeds, gauge, t, levels, acc, 1n+k, g, R.and_r(W.says(a, m, cs, k, g), W.all_say(r, m, cs, 1n+k, g), y)))

def says_loaded(a: W.Mark, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +gauge: Nat, +bs: +List<Bool>, +cs: +List<G.Cell>, +k: Nat, +g: Nat, +y: Yes(W.says(a, G.Plant{parts, feeds, gauge}, cs, k, g))) -> Yes(W.says(a, G.Plant{parts, L.loaded(feeds, bs), gauge}, cs, k, g)):
  match a:
    case W.Bare{}:
      y
    case W.Lone{}:
      +al = {R.and_l(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)), F.good(cs, k, g), y) : Yes(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)))}
      R.and_i(Bool.and(F.lone(parts, k), F.off_feeds(L.loaded(feeds, bs), k)), F.good(cs, k, g),
        R.and_i(F.lone(parts, k), F.off_feeds(L.loaded(feeds, bs), k), R.and_l(F.lone(parts, k), F.off_feeds(feeds, k), al), F.loaded_off(feeds, bs, k, R.and_r(F.lone(parts, k), F.off_feeds(feeds, k), al))),
        R.and_r(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)), F.good(cs, k, g), y))
    case W.May{}:
      {==}

def say_loaded(ms: +List<W.Mark>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +gauge: Nat, +bs: +List<Bool>, +cs: +List<G.Cell>, +k: Nat, +g: Nat, +y: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cs, k, g))) -> Yes(W.all_say(ms, G.Plant{parts, L.loaded(feeds, bs), gauge}, cs, k, g)):
  match ms:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +m2 = {G.Plant{parts, L.loaded(feeds, bs), gauge} : G.Plant}
      R.and_i(W.says(a, m2, cs, k, g), W.all_say(r, m2, cs, 1n+k, g), says_loaded(a, parts, feeds, gauge, bs, cs, k, g, R.and_l(W.says(a, m, cs, k, g), W.all_say(r, m, cs, 1n+k, g), y)),
        say_loaded(r, parts, feeds, gauge, bs, cs, 1n+k, g, R.and_r(W.says(a, m, cs, k, g), W.all_say(r, m, cs, 1n+k, g), y)))

# ---- What a visit counts ----

def bare_pays(c: G.Cell, +n: Nat, +k: FF.Orb, y: Yes(KD.bare(c))) -> Yes(V.pays(c, n, k)):
  match c:
    case G.Craft{+m, +held, p, turn}:
      Empty.absurd(Yes(Bool.or(Bool.not(G.affords(held, G.needs_of(m))), Nat.is_eq(n, D.count(k)))), M.clash(y))
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def lone_pays(c: G.Cell, +n: Nat, +k: FF.Orb, +g: Nat, y: Yes(F.waits(c, g))) -> Yes(V.pays(c, n, k)):
  match c:
    case G.Craft{+m, +held, +p, turn}:
      T.or_l(Bool.not(G.affords(held, G.needs_of(m))), Nat.is_eq(n, D.count(k)),
        R.and_r(Bool.not(G.needed(G.nth0(G.needs_of(m), g))), Bool.not(G.affords(held, G.needs_of(m))), R.and_l(Bool.and(Bool.not(G.needed(G.nth0(G.needs_of(m), g))), Bool.not(G.affords(held, G.needs_of(m)))), F.unmoved(m, p), y)))
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def may_pays(c: G.Cell, +k: FF.Orb) -> Yes(V.pays(c, Nat.mul(D.count(k), 1n), k)):
  match c:
    case G.Craft{+m, +held, p, turn}:
      %Equal.sym(Nat, Nat.mul(D.count(k), 1n), D.count(k), A.mul_one(D.count(k))) : Yes(Bool.or(Bool.not(G.affords(held, G.needs_of(m))), Nat.is_eq(_, D.count(k))))
      T.or_r(Bool.not(G.affords(held, G.needs_of(m))), Nat.is_eq(D.count(k), D.count(k)), A.is_eq_refl(D.count(k)))
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def mark_pays(a: W.Mark, +m: G.Plant, +cs: +List<G.Cell>, +i: Nat, +g: Nat, +c: G.Cell, +k: FF.Orb, +e: {List.get(&2, G.Cell, cs, i) == Some{c} : Maybe<&2, G.Cell>}, +y: Yes(W.says(a, m, cs, i, g))) -> Yes(V.pays(c, Nat.mul(D.count(k), W.one(a)), k)):
  match a:
    case W.Bare{}:
      bare_pays(c, Nat.mul(D.count(k), 0n), k, W.says_tells(W.Bare{}, m, cs, i, g, c, e, y))
    case W.Lone{}:
      lone_pays(c, Nat.mul(D.count(k), 0n), k, g, W.says_tells(W.Lone{}, m, cs, i, g, c, e, y))
    case W.May{}:
      may_pays(c, k)

# j: the place of the mark counted from i0 on.
def nth_pays(ms: +List<W.Mark>, j: Nat, +i0: Nat, +m: G.Plant, +cs: +List<G.Cell>, +i: Nat, +g: Nat, +c: G.Cell, +k: FF.Orb, +s: {Nat.add(j, i0) == i : Nat}, +e: {List.get(&2, G.Cell, cs, i) == Some{c} : Maybe<&2, G.Cell>}, +y: Yes(W.all_say(ms, m, cs, i0, g))) -> Yes(V.pays(c, Nat.mul(D.count(k), D.nth_mark(ms, j)), k)):
  match ms j:
    case Nil{} j:
      may_pays(c, k)
    case Con{+a, +r} 0n:
      mark_pays(a, m, cs, i, g, c, k, e, (%s : Yes(W.says(a, m, cs, _, g)); R.and_l(W.says(a, m, cs, i0, g), W.all_say(r, m, cs, 1n+i0, g), y)))
    case Con{+a, +r} 1n++p:
      nth_pays(r, p, 1n+i0, m, cs, i, g, c, k, Equal.trans(Nat, Nat.add(p, 1n+i0), 1n+Nat.add(p, i0), i, A.add_succ(p, i0), s), e, R.and_r(W.says(a, m, cs, i0, g), W.all_say(r, m, cs, 1n+i0, g), y))

def part_pays(part: Maybe<&2, G.Part>, +c: G.Cell, +q: Nat, +n: Nat, +k: FF.Orb, y: Yes(V.pays(c, Nat.mul(q, n), k))) -> Yes(V.pays_at(part, c, Nat.mul(q, D.worth(D.is_track(part), n)), k)):
  match part:
    case Some{G.Oven{powered, late, gain, full, near}}:
      y
    case None{}:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      {==}
    case Some{G.Hub{+nr}}:
      {==}
    case Some{G.Cross{+nr}}:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

# ---- The order of the visits ----

def rev_turns(+u: D.Crew, xs: +List<Nat>, +ys: +List<Nat>) -> {D.turns(u, List.reverse.go(&2, Nat, xs, ys)) == Nat.add(D.turns(u, xs), D.turns(u, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +a = {D.turn_of(u, x) : Nat}
      +b = {D.turns(u, r) : Nat}
      +c = {D.turns(u, ys) : Nat}
      Equal.trans(Nat, D.turns(u, List.reverse.go(&2, Nat, r, x <> ys)), Nat.add(b, Nat.add(a, c)), Nat.add(Nat.add(a, b), c), rev_turns(u, r, x <> ys),
        Equal.trans(Nat, Nat.add(b, Nat.add(a, c)), Nat.add(a, Nat.add(b, c)), Nat.add(Nat.add(a, b), c), U.swap(b, a, c), Equal.sym(Nat, Nat.add(Nat.add(a, b), c), Nat.add(a, Nat.add(b, c)), A.add_assoc(a, b, c))))

def swap_go_turns(+u: D.Crew, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {D.turns(u, M.swap.go(t, h, acc)) == Nat.add(D.turns(u, t), Nat.add(D.turn_of(u, h), D.turns(u, acc))) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, z => Nat.add(D.turn_of(u, h), z), D.turns(u, List.reverse(&2, Nat, acc)), D.turns(u, acc),
        Equal.trans(Nat, D.turns(u, List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(D.turns(u, acc), 0n), D.turns(u, acc), rev_turns(u, acc, Nil{}), A.add_zero(D.turns(u, acc))))
    case Con{+x, +r}:
      +a = {D.turn_of(u, h) : Nat}
      +b = {D.turns(u, acc) : Nat}
      +c = {D.turn_of(u, x) : Nat}
      +d = {D.turns(u, r) : Nat}
      Equal.trans(Nat, D.turns(u, M.swap.go(r, x, h <> acc)), Nat.add(d, Nat.add(c, Nat.add(a, b))), Nat.add(Nat.add(c, d), Nat.add(a, b)), swap_go_turns(u, r, x, h <> acc),
        Equal.trans(Nat, Nat.add(d, Nat.add(c, Nat.add(a, b))), Nat.add(c, Nat.add(d, Nat.add(a, b))), Nat.add(Nat.add(c, d), Nat.add(a, b)), U.swap(d, c, Nat.add(a, b)), Equal.sym(Nat, Nat.add(Nat.add(c, d), Nat.add(a, b)), Nat.add(c, Nat.add(d, Nat.add(a, b))), A.add_assoc(c, d, Nat.add(a, b)))))

def swap_turns(+u: D.Crew, js: +List<Nat>) -> {D.turns(u, M.swap(js)) == D.turns(u, js) : Nat}:
  match js:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, D.turns(u, M.swap.go(t, h, Nil{})), Nat.add(D.turns(u, t), Nat.add(D.turn_of(u, h), 0n)), Nat.add(D.turn_of(u, h), D.turns(u, t)), swap_go_turns(u, t, h, Nil{}),
        Equal.trans(Nat, Nat.add(D.turns(u, t), Nat.add(D.turn_of(u, h), 0n)), Nat.add(D.turn_of(u, h), Nat.add(D.turns(u, t), 0n)), Nat.add(D.turn_of(u, h), D.turns(u, t)), U.swap(D.turns(u, t), D.turn_of(u, h), 0n),
          Equal.cong(Nat, Nat, z => Nat.add(D.turn_of(u, h), z), Nat.add(D.turns(u, t), 0n), D.turns(u, t), A.add_zero(D.turns(u, t)))))

# ---- A visit ----

# The box w stays in: b for the sum, n for the visits.
def In(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, +b: Nat, +n: Nat, +w: G.Work, +a: Nat) -> Data:
  D.Fits(D.Box{k, u, x, b, n}, w, a)

# c goes back to its place i, with q visits of i.
def put_in(+k: FF.Orb, +u: D.Crew, +b: Nat, +n: Nat, +n1: Nat, +i: Nat, +c: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +todo2: +List<Nat>, +done2: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +wrong2: Bool, +lost2: Bool,
  +y: In(k, u, Some{i}, b, n1, G.Work{cells, done, todo, sold, wrong, lost}, D.mass(k, c)), +e: {D.turns(u, todo2) == D.turns(u, todo) : Nat}, +l: Le(D.turns(u, done2), Nat.add(D.turn_of(u, i), D.turns(u, done))), +h: Le(Nat.add(D.turn_of(u, i), n1), n)) ->
    In(k, u, None{}, b, n, G.Work{List.set(&2, G.Cell, cells, i, c), done2, todo2, sold, wrong2, lost2}, 0n):
  +s = {Nat.mul(sold, D.ticks(k)) : Nat}
  +t = {D.total(k, cells, Some{i}) : Nat}
  +t2 = {D.total(k, List.set(&2, G.Cell, cells, i, c), None{}) : Nat}
  +q = {Nat.mul(D.count(k), D.turns(u, todo)) : Nat}
  +dn = {D.turns(u, done) : Nat}
  +td = {D.turns(u, todo) : Nat}
  +d2 = {D.turns(u, done2) : Nat}
  +ti = {D.turn_of(u, i) : Nat}
  +m = {D.mass(k, c) : Nat}
  +y1 = {R.and_l(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t, q)), m), b), Nat.is_le(Nat.add(dn, td), n1), y) : Le(Nat.add(Nat.add(s, Nat.add(t, q)), m), b)}
  +y2 = {R.and_r(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t, q)), m), b), Nat.is_le(Nat.add(dn, td), n1), y) : Le(Nat.add(dn, td), n1)}
  %Equal.sym(Nat, D.turns(u, todo2), D.turns(u, todo), e) : Yes(Bool.and(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t2, Nat.mul(D.count(k), _))), 0n), b), Nat.is_le(Nat.add(d2, _), n)))
  R.and_i(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t2, q)), 0n), b), Nat.is_le(Nat.add(d2, td), n),
    A.le_trans(Nat.add(Nat.add(s, Nat.add(t2, q)), 0n), Nat.add(Nat.add(s, Nat.add(t, q)), m), b,
      U.by([s, t, t2, q, m], U.P{U.P{U.V{0n}, U.P{U.V{2n}, U.V{3n}}}, U.O{}}, U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.V{3n}}}, U.V{4n}}, U.V{2n}, U.P{U.V{1n}, U.V{4n}}, {==}, D.put_back(k, cells, i, c)), y1),
    A.le_trans(Nat.add(d2, td), Nat.add(ti, n1), n,
      A.le_trans(Nat.add(d2, td), Nat.add(ti, Nat.add(dn, td)), Nat.add(ti, n1), U.by([d2, td, ti, dn], U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.P{U.V{3n}, U.V{1n}}}, U.V{0n}, U.P{U.V{2n}, U.V{3n}}, {==}, l), A.add_le_add_l(ti, Nat.add(dn, td), n1, y2)), h))

def requeue_in(+k: FF.Orb, +u: D.Crew, +b: Nat, +n: Nat, +n1: Nat, +i: Nat, gone: Bool, +c: G.Cell, w: G.Work, +y: In(k, u, Some{i}, b, n1, w, D.mass(k, c)), +h: Le(Nat.add(D.turn_of(u, i), n1), n)) -> In(k, u, None{}, b, n, G.requeue(gone, c, i, w), 0n):
  match gone w:
    case True{} G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      put_in(k, u, b, n, n1, i, c, cells, done, todo, M.swap(todo), done, sold, wrong, lost, wrong, lost, y, swap_turns(u, todo), A.le_add_l(D.turn_of(u, i), D.turns(u, done)), h)
    case False{} G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      put_in(k, u, b, n, n1, i, c, cells, done, todo, todo, i <> done, sold, wrong, lost, wrong, lost, y, {==}, A.le_refl(D.turns(u, i <> done)), h)

def settle_in(+k: FF.Orb, +u: D.Crew, +b: Nat, +n: Nat, +n1: Nat, +i: Nat, r: G.Moved, y: O.Ok(r, D.Box{k, u, Some{i}, b, n1}, 0n), +h: Le(Nat.add(D.turn_of(u, i), n1), n)) -> In(k, u, None{}, b, n, G.settle(i, r), 0n):
  match r:
    case G.Moved{+c, +w}:
      requeue_in(k, u, b, n, n1, i, G.cell_asleep(c), c, w, D.shift(D.Box{k, u, Some{i}, b, n1}, w, Nat.add(D.mass(k, c), 0n), D.mass(k, c), y, A.le_add_r(D.mass(k, c), 0n)), h)

# What a visit of the cell c at i needs, from the state before it.
def visit_in(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +t: B.Tick, +i: Nat, cell: Maybe<&2, G.Cell>, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +e: {List.get(&2, G.Cell, cells, i) == cell : Maybe<&2, G.Cell>}, +y: In(k, D.Crew{parts, ms}, None{}, b, n, G.Work{cells, done, i <> r, sold, wrong, lost}, 0n),
  +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g))) ->
    In(k, D.Crew{parts, ms}, None{}, b, n, G.visit(cell, List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost}), 0n):
  match cell:
    case None{}:
      +u = {D.Crew{parts, ms} : D.Crew}
      +s = {Nat.mul(sold, D.ticks(k)) : Nat}
      +t0 = {D.total(k, cells, None{}) : Nat}
      +ti = {D.turn_of(u, i) : Nat}
      +td = {D.turns(u, r) : Nat}
      +dn = {D.turns(u, done) : Nat}
      +q = {Nat.mul(D.count(k), td) : Nat}
      +qi = {Nat.mul(D.count(k), ti) : Nat}
      +y0 = {(%A.mul_add(D.count(k), ti, td) : Yes(Bool.and(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, _)), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n))); y) :
        Yes(Bool.and(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n)))}
      +y1 = {R.and_l(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n), y0) : Le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b)}
      +y2 = {R.and_r(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n), y0) : Le(Nat.add(dn, Nat.add(ti, td)), n)}
      R.and_i(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, q)), 0n), b), Nat.is_le(Nat.add(Nat.add(ti, dn), td), n),
        A.le_trans(Nat.add(Nat.add(s, Nat.add(t0, q)), 0n), Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b,
          U.plain([s, t0, qi, q], U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.V{3n}}}, U.O{}}, U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.P{U.V{2n}, U.V{3n}}}}, U.O{}}, {==}), y1),
        A.le_trans(Nat.add(Nat.add(ti, dn), td), Nat.add(dn, Nat.add(ti, td)), n, U.plain([dn, ti, td], U.P{U.P{U.V{1n}, U.V{0n}}, U.V{2n}}, U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, {==}), y2))
    case Some{+c}:
      +u = {D.Crew{parts, ms} : D.Crew}
      +s = {Nat.mul(sold, D.ticks(k)) : Nat}
      +t0 = {D.total(k, cells, None{}) : Nat}
      +ti = {D.turn_of(u, i) : Nat}
      +td = {D.turns(u, r) : Nat}
      +dn = {D.turns(u, done) : Nat}
      +q = {Nat.mul(D.count(k), td) : Nat}
      +qi = {Nat.mul(D.count(k), ti) : Nat}
      +y0 = {(%A.mul_add(D.count(k), ti, td) : Yes(Bool.and(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, _)), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n))); y) :
        Yes(Bool.and(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n)))}
      +y1 = {R.and_l(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n), y0) : Le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b)}
      +y2 = {R.and_r(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n), y0) : Le(Nat.add(dn, Nat.add(ti, td)), n)}
      +w = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      +n1 = {Nat.add(dn, td) : Nat}
      +t1 = {D.total(k, cells, Some{i}) : Nat}
      +m = {D.mass(k, c) : Nat}
      +part = {List.get(&2, G.Part, parts, i) : Maybe<&2, G.Part>}
      settle_in(k, u, b, n, n1, i, G.update(part, c, parts, t, i, w),
        V.update_ok(D.Box{k, u, Some{i}, b, n1}, tm, t, part, c, i, w, qi, 0n,
          R.and_i(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t1, q)), Nat.add(m, Nat.add(qi, 0n))), b), Nat.is_le(n1, n1),
            A.le_trans(Nat.add(Nat.add(s, Nat.add(t1, q)), Nat.add(m, Nat.add(qi, 0n))), Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b,
              U.by([s, t0, t1, m, qi, q], U.P{U.P{U.V{0n}, U.P{U.V{2n}, U.V{5n}}}, U.P{U.V{3n}, U.P{U.V{4n}, U.O{}}}}, U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.P{U.V{4n}, U.V{5n}}}}, U.O{}}, U.P{U.V{2n}, U.V{3n}}, U.V{1n}, {==}, D.take_out(k, cells, i, c, e)), y1),
            A.le_refl(n1)),
          ev, FF.timed_at(parts, i, k, tm), (%e : Yes(FF.fits_at(None{}, _, k)); FF.seen_any(cells, i, None{}, k, fc)), fc,
          part_pays(part, c, D.count(k), D.nth_mark(ms, i), k, nth_pays(ms, i, 0n, G.Plant{parts, feeds, gauge}, cells, i, g, c, k, A.add_zero(i), e, sy)), e),
        A.le_trans(Nat.add(ti, n1), Nat.add(dn, Nat.add(ti, td)), n, U.plain([dn, ti, td], U.P{U.V{1n}, U.P{U.V{0n}, U.V{2n}}}, U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, {==}), y2))

def run_in(fuel: Nat, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +t: B.Tick, w: G.Work, +y: In(k, D.Crew{parts, ms}, None{}, b, n, w, 0n),
  +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(G.cells_of(w), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(w), 0n, g))) -> In(k, D.Crew{parts, ms}, None{}, b, n, G.run(fuel, parts, t, w), 0n):
  match fuel w:
    case 0n G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 0n G.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      y
    case 1n+f G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 1n+f G.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +v = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      run_in(f, k, parts, ms, feeds, gauge, g, b, n, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v),
        visit_in(k, parts, ms, feeds, gauge, g, b, n, t, i, List.get(&2, G.Cell, cells, i), cells, done, r, sold, wrong, lost, {==}, y, ev, tm, fc, sy), ev, ck, tm,
        FF.visit_ok(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v, k, ck, FF.timed_at(parts, i, k, tm), FF.seen_at(cells, i, k, fc), fc),
        say_visit(ms, parts, feeds, gauge, t, i, v, 0n, g, sy))

# ---- What comes in ----

def others(fs: +List<G.Feed>, +g: Nat) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{G.Feed{entry, dir, back, item, rate}, r}:
      Bool.and(Bool.not(Nat.is_eq(item, g)), others(r, g))

def loaded_others(fs: +List<G.Feed>, +bs: +List<Bool>, +g: Nat, +y: Yes(others(fs, g))) -> Yes(others(L.loaded(fs, bs), g)):
  match fs:
    case Nil{}:
      {==}
    case Con{G.Feed{entry, dir, back, +item, rate}, +r}:
      R.and_i(Bool.not(Nat.is_eq(item, g)), others(L.loaded(r, S.tail_bool(bs)), g), R.and_l(Bool.not(Nat.is_eq(item, g)), others(r, g), y), loaded_others(r, S.tail_bool(bs), g, R.and_r(Bool.not(Nat.is_eq(item, g)), others(r, g), y)))

def InF(f: G.Fill, +o: D.Box) -> Data:
  match f:
    case G.Fill{level, count, +w}:
      D.Fits(o, w, 0n)

def free(yes: Bool, +n: Nat, y: Yes(Bool.not(yes))) -> {D.pay(yes, n) == 0n : Nat}:
  match yes:
    case True{}:
      Empty.absurd({n == 0n : Nat}, M.clash(y))
    case False{}:
      {==}

def fed_in(+o: D.Box, got: Maybe<&2, G.Work>, +level: Nat, +unit: Nat, +ct: Nat, +w: G.Work, +item: Nat, y: D.Fits(o, w, 0n), z: Yes(H.gone(D.orb(o), D.crew(o), D.left_out(o), got, w, D.wt(D.orb(o), item))), +ne: Yes(Bool.not(Nat.is_eq(item, D.goal(D.orb(o)))))) -> InF(G.fed(got, level, unit, ct, w), o):
  match got:
    case Some{+v}:
      D.on(o, w, v, 0n, 0n, y, (%free(Nat.is_eq(item, D.goal(D.orb(o))), D.ticks(D.orb(o)), ne) : Yes(D.step(D.orb(o), D.crew(o), D.left_out(o), v, w, _)); z))
    case None{}:
      y

def fill_go_in(n: Nat, +o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: Nat, f: G.Fill, y: InF(f, o), +ne: Yes(Bool.not(Nat.is_eq(item, D.goal(D.orb(o)))))) ->
    InF(G.fill.go(n, D.parts_of(D.crew(o)), t, entry, dir, back, unit, item, f), o):
  match n f:
    case 0n f:
      y
    case 1n+p G.Fill{+level, +ct, +w}:
      +got = {G.ripe_give(Nat.is_le(unit, level), D.parts_of(D.crew(o)), t, entry, dir, B.supply(back), item, w) : Maybe<&2, G.Work>}
      fill_go_in(p, o, tm, t, entry, dir, back, unit, item, G.fed(got, level, unit, ct, w), fed_in(o, got, level, unit, ct, w, item, y, H.ripe_step(D.orb(o), D.crew(o), D.left_out(o), tm, Nat.is_le(unit, level), t, entry, dir, B.supply(back), item, w), ne), ne)

def capped_in(+unit: Nat, f: G.Fill, +o: D.Box, y: InF(f, o)) -> InF(G.capped(unit, f), o):
  match f:
    case G.Fill{level, ct, w}:
      y

def absorb_in(f: G.Fill, acc: G.Pour, +o: D.Box, y: InF(f, o)) -> D.Fits(o, G.work_of(G.absorb(f, acc)), 0n):
  match f acc:
    case G.Fill{level, ct, w} G.Pour{levels, old}:
      y

def fill_in(f: G.Feed, +r: +List<G.Feed>, +o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +level: Nat, +w: G.Work, y: D.Fits(o, w, 0n), +ne: Yes(others(f <> r, D.goal(D.orb(o))))) -> InF(G.fill(f, D.parts_of(D.crew(o)), t, level, w), o):
  match f:
    case G.Feed{+entry, +dir, +back, +item, +rate}:
      +f0 = {G.Fill{Nat.add(Rate.num(rate), level), 0n, w} : G.Fill}
      capped_in(Rate.den(rate), G.fill.go(6n, D.parts_of(D.crew(o)), t, entry, dir, back, Rate.den(rate), item, f0), o,
        fill_go_in(6n, o, tm, t, entry, dir, back, Rate.den(rate), item, f0, y, R.and_l(Bool.not(Nat.is_eq(item, D.goal(D.orb(o)))), others(r, D.goal(D.orb(o))), ne)))

def others_rest(f: G.Feed, +r: +List<G.Feed>, +g: Nat, +y: Yes(others(f <> r, g))) -> Yes(others(r, g)):
  match f:
    case G.Feed{entry, dir, back, +item, rate}:
      R.and_r(Bool.not(Nat.is_eq(item, g)), others(r, g), y)

def pour_in(fs: +List<G.Feed>, +o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, y: D.Fits(o, G.work_of(acc), 0n), +ne: Yes(others(fs, D.goal(D.orb(o))))) -> D.Fits(o, G.work_of(G.pour(fs, D.parts_of(D.crew(o)), t, levels, acc)), 0n):
  match fs:
    case Nil{}:
      y
    case Con{+f, +r}:
      +z = {G.fill(f, D.parts_of(D.crew(o)), t, P.head0(levels), G.work_of(acc)) : G.Fill}
      pour_in(r, o, tm, t, P.tail0(levels), G.absorb(z, acc), absorb_in(z, acc, o, fill_in(f, r, o, tm, t, P.head0(levels), G.work_of(acc), y, ne)), others_rest(f, r, D.goal(D.orb(o)), ne))

# ---- A tick ----

def cells_in(+k: FF.Orb, s: G.State) -> Nat:
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      D.total(k, cells, None{})

def turns_in(+u: D.Crew, s: G.State) -> Nat:
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      D.turns(u, order)

# What a tick delivers and leaves stays below b, and the visits below n.
def Done(r: G.After, +k: FF.Orb, +u: D.Crew, +b: Nat, +n: Nat) -> Data:
  match r:
    case G.After{+s, sold}:
      Yes(Bool.and(Nat.is_le(Nat.add(Nat.mul(sold, D.ticks(k)), cells_in(k, s)), b), Nat.is_le(turns_in(u, s), n)))

def deliver_le(fault: Bool, +a: Nat) -> Le(M.deliver(fault, a), a):
  match fault:
    case True{}:
      A.zero_le(a)
    case False{}:
      A.le_refl(a)

def close_in(p: G.Pour, +clock: Nat, +fault: Bool, +k: FF.Orb, +u: D.Crew, +b: Nat, +n: Nat, y: In(k, u, None{}, b, n, G.work_of(p), 0n)) -> Done(G.close(p, clock, fault), k, u, b, n):
  match p:
    case G.Pour{levels, G.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      +y0 = {y : Yes(Bool.and(Nat.is_le(Nat.add(Nat.add(Nat.mul(sold, D.ticks(k)), Nat.add(D.total(k, cells, None{}), Nat.mul(D.count(k), D.turns(u, todo)))), 0n), b), Nat.is_le(Nat.add(D.turns(u, done), D.turns(u, todo)), n)))}
      +fl = {Bool.or(fault, Bool.or(lost, wrong)) : Bool}
      +s1 = {Nat.mul(M.deliver(fl, sold), D.ticks(k)) : Nat}
      +s = {Nat.mul(sold, D.ticks(k)) : Nat}
      +t = {D.total(k, cells, None{}) : Nat}
      +q = {Nat.mul(D.count(k), D.turns(u, todo)) : Nat}
      +o = {Nat.add(D.turns(u, done), D.turns(u, todo)) : Nat}
      R.and_i(Nat.is_le(Nat.add(s1, t), b), Nat.is_le(D.turns(u, List.reverse.go(&2, Nat, done, todo)), n),
        A.le_trans(Nat.add(s1, t), Nat.add(Nat.add(s, Nat.add(t, q)), 0n), b, U.by([s1, s, t, q], U.P{U.V{0n}, U.V{2n}}, U.P{U.P{U.V{1n}, U.P{U.V{2n}, U.V{3n}}}, U.O{}}, U.V{0n}, U.V{1n}, {==}, A.mul_le_mul_r(M.deliver(fl, sold), sold, D.ticks(k), deliver_le(fl, sold))),
          R.and_l(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t, q)), 0n), b), Nat.is_le(o, n), y0)),
        (%Equal.sym(Nat, D.turns(u, List.reverse.go(&2, Nat, done, todo)), o, rev_turns(u, done, todo)) : Le(_, n); R.and_r(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t, q)), 0n), b), Nat.is_le(o, n), y0)))

def ran_in(p: G.Pour, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +t: B.Tick, +y: In(k, D.Crew{parts, ms}, None{}, b, n, G.work_of(p), 0n),
  +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(G.cells_of(G.work_of(p)), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(G.work_of(p)), 0n, g))) -> In(k, D.Crew{parts, ms}, None{}, b, n, G.work_of(G.ran(parts, t, p)), 0n):
  match p:
    case G.Pour{levels, +w}:
      run_in(Nat.mul(4n, List.length(&2, G.Part, parts)), k, parts, ms, feeds, gauge, g, b, n, t, w, y, ev, ck, tm, fc, sy)

# k: the kind of machine, ms: marks that hold (FloorWork).
def tick_in(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, s: G.State, +g: Nat, +b: Nat, +n: Nat, +y: Le(Nat.add(cells_in(k, s), Nat.mul(D.count(k), n)), b), +l: Le(turns_in(D.Crew{parts, ms}, s), n),
  +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +ne: Yes(others(feeds, D.goal(k))), +fc: Yes(FF.clean(W.cells_of(s), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g))) -> Done(G.tick(G.Plant{parts, feeds, gauge}, s), k, D.Crew{parts, ms}, b, n):
  match s:
    case G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +u = {D.Crew{parts, ms} : D.Crew}
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +p0 = {G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}} : G.Pour}
      +p = {G.pour(feeds, parts, t, levels, p0) : G.Pour}
      +q = {Nat.mul(D.count(k), D.turns(u, order)) : Nat}
      +c = {D.total(k, cells, None{}) : Nat}
      close_in(G.ran(parts, t, p), B.later(clock), fault, k, u, b, n,
        ran_in(p, k, parts, ms, feeds, gauge, g, b, n, t,
          pour_in(feeds, D.Box{k, u, None{}, b, n}, tm, t, levels, p0,
            R.and_i(Nat.is_le(Nat.add(Nat.add(c, q), 0n), b), Nat.is_le(D.turns(u, order), n),
              A.le_trans(Nat.add(Nat.add(c, q), 0n), Nat.add(c, Nat.mul(D.count(k), n)), b, U.by([c, q, Nat.mul(D.count(k), n)], U.P{U.P{U.V{0n}, U.V{1n}}, U.O{}}, U.P{U.V{0n}, U.V{2n}}, U.V{1n}, U.V{2n}, {==}, A.mul_le_mul_l(D.count(k), D.turns(u, order), n, l)), y), l), ne),
          ev, ck, tm, FF.pour_ok(feeds, parts, t, levels, p0, k, fc), say_pour(ms, parts, feeds, gauge, t, levels, p0, 0n, g, sy)))
