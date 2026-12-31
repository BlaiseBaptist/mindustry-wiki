import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorBan.bend as J
import ./FloorDoom.bend as X
import ./FloorFine.bend as FF
import ./FloorKeep.bend as E
import ./FloorMate.bend as H
import ./FloorMates.bend as C
import ./FloorMore.bend as F
import ./FloorMove.bend as V
import ./FloorPick.bend as K
import ./FloorPlan.bend as N
import ./FloorQueue.bend as Q
import ./FloorRoom.bend as R
import ./FloorSlow.bend as Z
import ./FloorStir.bend as ST
import ./FloorTouch.bend as T
import ./FloorTurns.bend as Tu
import ./FloorWait.bend as Wa
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M

# THE QUIET STATE OF A PRINT IN WHICH A MACHINE LIVES OFF ONE UNLOADER. h: that
# unloader, no item set. o: the belt of its outlet. i: the machine. x: the one other
# unloader there may be (any other place if there is none). js: the other machines
# beside h. Each visit leaves the state quiet, or puts a raw item onto o.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def Two(A: Data, B: Data) -> Data:
  M.Both(A, B)

# ---- The outlet belt ----

def rest_or(+nap: Nat, a: Bool, b: Bool) -> Bool:
  Bool.or(Nat.is_eq(nap, 60n), Bool.or(a, b))

def Mouth(+w: G.Work, +o: Nat) -> Data:
  Sigma<&2, &2, Nat, nap => Two({V.look(w, o) == Some{G.Belt{G.Empty{}, M.one(), nap}} : Maybe<&2, G.Cell>}, Yes(rest_or(nap, X.among(o, X.todo_of(w)), X.among(o, X.done_of(w)))))>

def three(+a: Bool, +b: Bool, +c: Bool, +b2: Bool, +c2: Bool, y: Yes(Bool.or(a, Bool.or(b, c))), f: Yes(b) -> Yes(b2), g: Yes(c) -> Yes(c2)) -> Yes(Bool.or(a, Bool.or(b2, c2))):
  T.either(a, Bool.or(b, c), Yes(Bool.or(a, Bool.or(b2, c2))), y, z => T.or_l(a, Bool.or(b2, c2), z),
    z => T.or_r(a, Bool.or(b2, c2), T.either(b, c, Yes(Bool.or(b2, c2)), z, u => T.or_l(b2, c2, f(u)), u => T.or_r(b2, c2, g(u)))))

# The visit of another block.
def mouth_else(+parts: +List<G.Part>, +t: B.Tick, +y: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +o: Nat, +ne: No(Nat.is_eq(y, o)), +s: {V.look(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), o) == V.look(G.Work{cells, done, y <> r, sold, b1, b2}, o) : Maybe<&2, G.Cell>}, m: Mouth(G.Work{cells, done, y <> r, sold, b1, b2}, o)) -> Mouth(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), o):
  (+nap, u) = m
  (e, z) = u
  (nap, (Equal.trans(Maybe<&2, G.Cell>, V.look(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), o), V.look(G.Work{cells, done, y <> r, sold, b1, b2}, o), Some{G.Belt{G.Empty{}, M.one(), nap}}, s, e),
    three(Nat.is_eq(nap, 60n), X.among(o, y <> r), X.among(o, done), X.among(o, X.todo_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}))), X.among(o, X.done_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}))), z,
      q => X.visit_todo(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}, o, X.tail_has(y, o, r, ne, q)),
      q => X.visit_done(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}, o, q))))

# Its own visit: it goes on resting.
def mouth_back(b: Bool, +nap: Nat, +o: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +e: {Nat.is_eq(nap, 60n) == b : Bool}, +tk: Yes(G.taken(List.get(&2, G.Cell, cells, o)))) -> Mouth(G.requeue(b, G.Belt{G.Empty{}, M.one(), nap}, o, G.Work{cells, done, r, sold, b1, b2}), o):
  match b:
    case True{}:
      (nap, (V.get_same(cells, o, G.Belt{G.Empty{}, M.one(), nap}, tk), T.or_l(Nat.is_eq(nap, 60n), Bool.or(X.among(o, M.swap(r)), X.among(o, done)), e)))
    case False{}:
      (nap, (V.get_same(cells, o, G.Belt{G.Empty{}, M.one(), nap}, tk), T.or_r(Nat.is_eq(nap, 60n), Bool.or(X.among(o, r), X.among(o, o <> done)), T.or_r(X.among(o, r), X.among(o, o <> done), X.among_head(o, done)))))

# ---- The machine ----

# It lacks something, holds no product, and has the fill the unloader's sorting asks for.
def lacking(p: Maybe<&2, G.Part>, c: G.Cell, +go: Nat) -> Bool:
  match p c:
    case Some{G.Oven{powered, late, gain, full, near}} G.Craft{+m, +held, q, turn}:
      Bool.and(Bool.and(Bool.not(G.affords(held, G.needs_of(m))), Nat.is_eq(G.nth0(held, G.makes_of(m)), 0n)), Bool.and(Nat.is_eq(G.nth0(held, go), 0n), B.has(G.fill_of(m))))
    case _ _:
      False{}

def no_cook(b: Bool, +x: Bool, +a: Bool, +y: Yes(Bool.not(a)), +e: {Bool.and(x, a) == b : Bool}) -> No(b):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(No(True{}), R.not_both(a, R.and_r(x, a, e), y))

def lacking_turn(p: Maybe<&2, G.Part>, c: G.Cell, +go: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +y: Yes(lacking(p, c, go))) -> {G.update(p, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}:
  match p c:
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Craft{+m, +held, +q, +turn}:
      +a1 = {Bool.not(G.affords(held, G.needs_of(m))) : Bool}
      +a2 = {Nat.is_eq(G.nth0(held, G.makes_of(m)), 0n) : Bool}
      +a3 = {Bool.and(Nat.is_eq(G.nth0(held, go), 0n), B.has(G.fill_of(m))) : Bool}
      +yy = {R.and_l(Bool.and(a1, a2), a3, y) : Yes(Bool.and(a1, a2))}
      +b = {Z.works(powered, late, t, m, held) : Bool}
      +bf = {no_cook(b, Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))), G.affords(held, G.needs_of(m)), R.and_l(a1, a2, yy), {==}) : No(b)}
      %Equal.sym(Bool, b, False{}, bf) : {G.dump(B.fire_of(t), parts, t, i, near, G.cook(_, m, held, q, turn, gain, full, parts, t, i, near, w)) == G.Moved{G.Craft{m, held, q, turn}, w} : G.Moved}
      Z.dump_still(B.fire_of(t), m, held, q, turn, parts, t, i, near, w, R.and_r(a1, a2, yy))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Belt{+load, +low, +nap}:
      Empty.absurd({G.update(Some{G.Oven{powered, late, gain, full, near}}, G.Belt{load, low, nap}, parts, t, i, w) == G.Moved{G.Belt{load, low, nap}, w} : G.Moved}, M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Held{+it, +fr, +gt, +ag, +ts}:
      Empty.absurd({G.update(Some{G.Oven{powered, late, gain, full, near}}, G.Held{it, fr, gt, ag, ts}, parts, t, i, w) == G.Moved{G.Held{it, fr, gt, ag, ts}, w} : G.Moved}, M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      Empty.absurd({G.update(Some{G.Oven{powered, late, gain, full, near}}, G.Lanes{sn, e1, n1, w1, s1}, parts, t, i, w) == G.Moved{G.Lanes{sn, e1, n1, w1, s1}, w} : G.Moved}, M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      Empty.absurd({G.update(Some{G.Oven{powered, late, gain, full, near}}, G.Stock{hd, tk, tn, bf, ct, hh}, parts, t, i, w) == G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, w} : G.Moved}, M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Flips{+e1, +n1, +w1, +s1}:
      Empty.absurd({G.update(Some{G.Oven{powered, late, gain, full, near}}, G.Flips{e1, n1, w1, s1}, parts, t, i, w) == G.Moved{G.Flips{e1, n1, w1, s1}, w} : G.Moved}, M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Lift{+tm, +ls, +pp}:
      Empty.absurd({G.update(Some{G.Oven{powered, late, gain, full, near}}, G.Lift{tm, ls, pp}, parts, t, i, w) == G.Moved{G.Lift{tm, ls, pp}, w} : G.Moved}, M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      Empty.absurd({G.update(Some{G.Oven{powered, late, gain, full, near}}, G.Tray{ls, ct, fl, cl, wm, tn}, parts, t, i, w) == G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, w} : G.Moved}, M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Still{}:
      Empty.absurd({G.update(Some{G.Oven{powered, late, gain, full, near}}, G.Still{}, parts, t, i, w) == G.Moved{G.Still{}, w} : G.Moved}, M.clash(y))
    case None{} +c:
      Empty.absurd({G.update(None{}, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}, M.clash(y))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} +c:
      Empty.absurd({G.update(Some{G.Track{sp, ar, ro, fr, al}}, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}, M.clash(y))
    case Some{G.Hub{+nr}} +c:
      Empty.absurd({G.update(Some{G.Hub{nr}}, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}, M.clash(y))
    case Some{G.Cross{+nr}} +c:
      Empty.absurd({G.update(Some{G.Cross{nr}}, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}, M.clash(y))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} +c:
      Empty.absurd({G.update(Some{G.Span{ph, pw, tt, op, nr}}, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}, M.clash(y))
    case Some{G.Gate{+kd, +it, +nr}} +c:
      Empty.absurd({G.update(Some{G.Gate{kd, it, nr}}, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}, M.clash(y))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} +c:
      Empty.absurd({G.update(Some{G.Lifter{it, ks, gr, un, fu}}, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}, M.clash(y))
    case Some{G.Stack{+dk, +fr, +nr}} +c:
      Empty.absurd({G.update(Some{G.Stack{dk, fr, nr}}, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}, M.clash(y))
    case Some{G.Sink{+gl}} +c:
      Empty.absurd({G.update(Some{G.Sink{gl}}, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}, M.clash(y))
    case Some{G.Fixed{}} +c:
      Empty.absurd({G.update(Some{G.Fixed{}}, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}, M.clash(y))

def lacking_awake(p: Maybe<&2, G.Part>, c: G.Cell, +go: Nat, +y: Yes(lacking(p, c, go))) -> No(G.cell_asleep(c)):
  match p c:
    case Some{G.Oven{powered, late, gain, full, near}} G.Craft{m, held, q, turn}:
      {==}
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Belt{+load, +low, +nap}:
      Empty.absurd(No(G.cell_asleep(G.Belt{load, low, nap})), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Held{+it, +fr, +gt, +ag, +ts}:
      Empty.absurd(No(G.cell_asleep(G.Held{it, fr, gt, ag, ts})), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      Empty.absurd(No(G.cell_asleep(G.Lanes{sn, e1, n1, w1, s1})), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      Empty.absurd(No(G.cell_asleep(G.Stock{hd, tk, tn, bf, ct, hh})), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Flips{+e1, +n1, +w1, +s1}:
      Empty.absurd(No(G.cell_asleep(G.Flips{e1, n1, w1, s1})), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Lift{+tm, +ls, +pp}:
      Empty.absurd(No(G.cell_asleep(G.Lift{tm, ls, pp})), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      Empty.absurd(No(G.cell_asleep(G.Tray{ls, ct, fl, cl, wm, tn})), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Still{}:
      Empty.absurd(No(G.cell_asleep(G.Still{})), M.clash(y))
    case None{} +c:
      Empty.absurd(No(G.cell_asleep(c)), M.clash(y))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} +c:
      Empty.absurd(No(G.cell_asleep(c)), M.clash(y))
    case Some{G.Hub{+nr}} +c:
      Empty.absurd(No(G.cell_asleep(c)), M.clash(y))
    case Some{G.Cross{+nr}} +c:
      Empty.absurd(No(G.cell_asleep(c)), M.clash(y))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} +c:
      Empty.absurd(No(G.cell_asleep(c)), M.clash(y))
    case Some{G.Gate{+kd, +it, +nr}} +c:
      Empty.absurd(No(G.cell_asleep(c)), M.clash(y))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} +c:
      Empty.absurd(No(G.cell_asleep(c)), M.clash(y))
    case Some{G.Stack{+dk, +fr, +nr}} +c:
      Empty.absurd(No(G.cell_asleep(c)), M.clash(y))
    case Some{G.Sink{+gl}} +c:
      Empty.absurd(No(G.cell_asleep(c)), M.clash(y))
    case Some{G.Fixed{}} +c:
      Empty.absurd(No(G.cell_asleep(c)), M.clash(y))

def lacking_kind(p: Maybe<&2, G.Part>, c: G.Cell, +go: Nat, +y: Yes(lacking(p, c, go))) -> {C.kind(p) == 3n : Nat}:
  match p:
    case Some{G.Oven{powered, late, gain, full, near}}:
      {==}
    case None{}:
      Empty.absurd({C.kind(None{}) == 3n : Nat}, M.clash(y))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      Empty.absurd({C.kind(Some{G.Track{sp, ar, ro, fr, al}}) == 3n : Nat}, M.clash(y))
    case Some{G.Hub{+nr}}:
      Empty.absurd({C.kind(Some{G.Hub{nr}}) == 3n : Nat}, M.clash(y))
    case Some{G.Cross{+nr}}:
      Empty.absurd({C.kind(Some{G.Cross{nr}}) == 3n : Nat}, M.clash(y))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      Empty.absurd({C.kind(Some{G.Span{ph, pw, tt, op, nr}}) == 3n : Nat}, M.clash(y))
    case Some{G.Gate{+kd, +it, +nr}}:
      Empty.absurd({C.kind(Some{G.Gate{kd, it, nr}}) == 3n : Nat}, M.clash(y))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      Empty.absurd({C.kind(Some{G.Lifter{it, ks, gr, un, fu}}) == 3n : Nat}, M.clash(y))
    case Some{G.Stack{+dk, +fr, +nr}}:
      Empty.absurd({C.kind(Some{G.Stack{dk, fr, nr}}) == 3n : Nat}, M.clash(y))
    case Some{G.Sink{+gl}}:
      Empty.absurd({C.kind(Some{G.Sink{gl}}) == 3n : Nat}, M.clash(y))
    case Some{G.Fixed{}}:
      Empty.absurd({C.kind(Some{G.Fixed{}}) == 3n : Nat}, M.clash(y))

# ---- The other unloader ----

def ticking(p: Maybe<&2, G.Part>, c: Maybe<&2, G.Cell>, +n: Nat) -> Bool:
  match p:
    case Some{G.Lifter{item, kinds, grain, unit, full}}:
      match c:
        case Some{G.Lift{+t, last, ps}}:
          Bool.and(FF.among(61n, t), Nat.is_le(n, 1n))
        case o:
          False{}
    case o:
      True{}

# Its timer, after the visit of another block.
def Thief(p: Maybe<&2, G.Part>, +c: Maybe<&2, G.Cell>, +n: Nat, +left: Nat, +rk: Nat) -> Data:
  Two(Yes(ticking(p, c, n)), {C.risk(p, c, left) == rk : Nat})

def waited(c: Maybe<&2, G.Cell>, +item: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +unit: U32, +full: U32, +x: Nat, +t0: U32, +n: Nat, +left: Nat, +a: Yes(FF.among(61n, t0)), +l: Le(n, 1n), +y: Yes(Wa.holds_at(c, Wa.Watch{x, t0}))) ->
    Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, c, n, left, M.ones(Bool.not(Z.waits(left, t0)))):
  match c:
    case Some{G.Lift{+t, last, ps}}:
      +e = {M.u32_sound(t, t0, y) : {t == t0 : U32}}
      (R.and_i(FF.among(61n, t), Nat.is_le(n, 1n), (%Equal.sym(U32, t, t0, e) : Yes(FF.among(61n, _)); a), l), Equal.cong(U32, Nat, z => M.ones(Bool.not(Z.waits(left, z))), t, t0, e))
    case None{}:
      Empty.absurd(Two(Yes(False{}), {0n == M.ones(Bool.not(Z.waits(left, t0))) : Nat}), M.clash(y))
    case Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Two(Yes(False{}), {0n == M.ones(Bool.not(Z.waits(left, t0))) : Nat}), M.clash(y))
    case Some{G.Craft{+mk, +hd, +pg, +tn}}:
      Empty.absurd(Two(Yes(False{}), {0n == M.ones(Bool.not(Z.waits(left, t0))) : Nat}), M.clash(y))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Two(Yes(False{}), {0n == M.ones(Bool.not(Z.waits(left, t0))) : Nat}), M.clash(y))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Two(Yes(False{}), {0n == M.ones(Bool.not(Z.waits(left, t0))) : Nat}), M.clash(y))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Two(Yes(False{}), {0n == M.ones(Bool.not(Z.waits(left, t0))) : Nat}), M.clash(y))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Two(Yes(False{}), {0n == M.ones(Bool.not(Z.waits(left, t0))) : Nat}), M.clash(y))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Two(Yes(False{}), {0n == M.ones(Bool.not(Z.waits(left, t0))) : Nat}), M.clash(y))
    case Some{G.Still{}}:
      Empty.absurd(Two(Yes(False{}), {0n == M.ones(Bool.not(Z.waits(left, t0))) : Nat}), M.clash(y))

def lift_not(q: Bool, +y: Nat, +x: Nat, +parts: +List<G.Part>, +item: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +unit: U32, +full: U32, +nl: Yes(Bool.not(F.is_lift(List.get(&2, G.Part, parts, y)))),
  +ep: {List.get(&2, G.Part, parts, x) == Some{G.Lifter{item, kinds, gr, unit, full}} : Maybe<&2, G.Part>}, +e: {Nat.is_eq(y, x) == q : Bool}) -> No(Nat.is_eq(y, x)):
  match q:
    case False{}:
      e
    case True{}:
      Empty.absurd(No(Nat.is_eq(y, x)), M.clash((%ep : Yes(Bool.not(F.is_lift(_))); (%A.eq_of_is_eq(y, x, e) : Yes(Bool.not(F.is_lift(List.get(&2, G.Part, parts, _)))); nl))))

def thief_else(p: Maybe<&2, G.Part>, c: Maybe<&2, G.Cell>, +parts: +List<G.Part>, +t: B.Tick, +y: Nat, +cell: Maybe<&2, G.Cell>, +w: G.Work, +x: Nat, +n: Nat, +left: Nat, +nl: Yes(Bool.not(F.is_lift(List.get(&2, G.Part, parts, y)))),
  +ep: {List.get(&2, G.Part, parts, x) == p : Maybe<&2, G.Part>}, +ec: {V.look(w, x) == c : Maybe<&2, G.Cell>}, +u: Yes(ticking(p, c, n))) -> Thief(p, V.look(G.visit(cell, List.get(&2, G.Part, parts, y), parts, t, y, w), x), n, left, C.risk(p, c, left)):
  match p:
    case Some{G.Lifter{+item, +kinds, +gr, +unit, +full}}:
      match c:
        case Some{G.Lift{+t0, +last, +ps}}:
          +ne = {lift_not(Nat.is_eq(y, x), y, x, parts, item, kinds, gr, unit, full, nl, ep, {==}) : No(Nat.is_eq(y, x))}
          waited(V.look(G.visit(cell, List.get(&2, G.Part, parts, y), parts, t, y, w), x), item, kinds, gr, unit, full, x, t0, n, left, R.and_l(FF.among(61n, t0), Nat.is_le(n, 1n), u), R.and_r(FF.among(61n, t0), Nat.is_le(n, 1n), u),
            Wa.visit_ok(cell, List.get(&2, G.Part, parts, y), parts, t, y, w, Wa.Watch{x, t0}, (%Equal.sym(Bool, Nat.is_eq(y, x), False{}, ne) : Yes(Bool.not(_)); {==}), (%Equal.sym(Maybe<&2, G.Cell>, V.look(w, x), Some{G.Lift{t0, last, ps}}, ec) : Yes(Wa.holds_at(_, Wa.Watch{x, t0})); M.u32_same(t0))))
        case None{}:
          Empty.absurd(Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.visit(cell, List.get(&2, G.Part, parts, y), parts, t, y, w), x), n, left, 0n), M.clash(u))
        case Some{G.Belt{+load, +low, +nap}}:
          Empty.absurd(Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.visit(cell, List.get(&2, G.Part, parts, y), parts, t, y, w), x), n, left, 0n), M.clash(u))
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Empty.absurd(Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.visit(cell, List.get(&2, G.Part, parts, y), parts, t, y, w), x), n, left, 0n), M.clash(u))
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Empty.absurd(Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.visit(cell, List.get(&2, G.Part, parts, y), parts, t, y, w), x), n, left, 0n), M.clash(u))
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Empty.absurd(Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.visit(cell, List.get(&2, G.Part, parts, y), parts, t, y, w), x), n, left, 0n), M.clash(u))
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Empty.absurd(Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.visit(cell, List.get(&2, G.Part, parts, y), parts, t, y, w), x), n, left, 0n), M.clash(u))
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Empty.absurd(Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.visit(cell, List.get(&2, G.Part, parts, y), parts, t, y, w), x), n, left, 0n), M.clash(u))
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Empty.absurd(Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.visit(cell, List.get(&2, G.Part, parts, y), parts, t, y, w), x), n, left, 0n), M.clash(u))
        case Some{G.Still{}}:
          Empty.absurd(Thief(Some{G.Lifter{item, kinds, gr, unit, full}}, V.look(G.visit(cell, List.get(&2, G.Part, parts, y), parts, t, y, w), x), n, left, 0n), M.clash(u))
    case None{}:
      ({==}, {==})
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      ({==}, {==})
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      ({==}, {==})
    case Some{G.Hub{+nr}}:
      ({==}, {==})
    case Some{G.Cross{+nr}}:
      ({==}, {==})
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      ({==}, {==})
    case Some{G.Gate{+kd, +it, +nr}}:
      ({==}, {==})
    case Some{G.Stack{+dk, +fr, +nr}}:
      ({==}, {==})
    case Some{G.Sink{+gl}}:
      ({==}, {==})
    case Some{G.Fixed{}}:
      ({==}, {==})
