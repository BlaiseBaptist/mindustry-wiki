# Coal or sand on the outlet belt o goes on into the outside, which is a fault; and
# what one round of all visits makes of the quiet state.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakPair.bend as P
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakPick.bend as K
import ./LeakTurn.bend as N
import ./LeakSpot.bend as F
import ./LeakStill.bend as R
import ./LeakTurns.bend as Z

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def not_across(+m: Nat, +e: {m == 28n : Nat}, +f: No(U32.is_le(M.one(), N.spot(1n+m)))) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, U32.is_le(M.one(), N.spot(1n+m)), False{}, Equal.sym(Bool, U32.is_le(M.one(), N.spot(1n+m)), True{},
    Equal.trans(Bool, U32.is_le(M.one(), N.spot(1n+m)), U32.is_le(M.one(), N.spot(29n)), True{}, Equal.cong(Nat, Bool, x => U32.is_le(M.one(), N.spot(1n+x)), m, 28n, e), F.across())), f))

def one_go(q: Bool, +m: Nat, +e: {Nat.is_eq(m, 28n) == q : Bool}, +h: T.Le(m, 28n), +f: No(U32.is_le(M.one(), N.spot(1n+m)))) -> T.Le(1n+m, 28n):
  match q:
    case True{}:
      Empty.absurd(T.Le(1n+m, 28n), not_across(m, M.nat_sound(m, 28n, e), f))
    case False{}:
      %A.lt_succ_le(m, 28n) : {_ == True{} : Bool}
      W.below(m, 28n, (%Equal.sym(Bool, Nat.is_lt(m, 29n), Nat.is_le(1n+m, 29n), A.lt_succ_le(m, 29n)) : {_ == True{} : Bool}
        h), e)

def one_more(+m: Nat, +h: T.Le(m, 28n), +e: No(U32.is_le(M.one(), N.spot(1n+m)))) -> T.Le(1n+m, 28n):
  one_go(Nat.is_eq(m, 28n), m, {==}, h, e)

# ---- The belt's own update ----

# It has lost its raw item to the outside, or moved it on.
def Rolled(b: Bool, +m: Nat, +x: M.Item, +r: B.Moved) -> Data:
  match b:
    case True{}:
      Yes(V.failed(V.moved_of(r)))
    case False{}:
      M.Both(No(U32.is_le(M.one(), N.spot(1n+m))), {N.front(Some{V.cell_of(r)}) == Some{V.Head{x, N.spot(1n+m)}} : Maybe<&2, V.Head>})

def Rolls(+m: Nat, +x: M.Item, +r: B.Moved) -> Data:
  Sigma<&2, &2, Bool, b => Rolled(b, m, x, r)>

def shipped(x: M.Item, w: B.Work, +r: Yes(N.raw(x))) -> Yes(V.failed(B.ship(x, w))):
  match x w:
    case M.Silicon{} w:
      Empty.absurd(Yes(V.failed(B.ship(M.Silicon{}, w))), M.clash(r))
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      V.or_r(lost, True{}, {==})
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      V.or_r(lost, True{}, {==})

def sunk(+parts: +List<B.Part>, +t: B.Tick, +v: Nat, +rot: Game.Rot, +f: B.From, +x: M.Item, +w: B.Work, +e: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}) -> {B.give(parts, t, Some{v}, rot, f, x, w) == Some{B.ship(x, w)} : Maybe<&2, B.Work>}:
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, v), Some{B.Sink{}}, e) :
    {B.sent(B.accepts(3n, parts, B.cells_of(w), Some{v}, _, List.get(&2, B.Cell, B.cells_of(w), v), rot, f, x), parts, t, Some{v}, rot, f, x, w) == Some{B.ship(x, w)} : Maybe<&2, B.Work>}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, v), Some{B.Sink{}}, e) :
    {Some{B.hand(3n, parts, t, Some{v}, _, List.get(&2, B.Cell, B.cells_of(w), v), rot, f, x, w)} == Some{B.ship(x, w)} : Maybe<&2, B.Work>}
  {==}

def stay_yes(a: Bool, +b: Bool, +h: Yes(a), s: V.Stays(a, b)) -> Yes(b):
  match a:
    case True{}:
      s
    case False{}:
      Empty.absurd(Yes(b), M.clash(h))

def rel_fail(+x: Nat, +w: B.Work, +v: B.Work, +h: Yes(V.failed(w)), r: V.Rel(False{}, x, w, v)) -> Yes(V.failed(v)):
  (p, q) = r
  (c, s) = q
  stay_yes(V.failed(w), V.failed(v), h, s)

def relv_fail(r: B.Moved, +x: Nat, +w: B.Work, +h: Yes(V.failed(w)), k: V.RelV(False{}, x, w, r)) -> Yes(V.failed(V.moved_of(r))):
  match r:
    case B.Moved{c, +v}:
      rel_fail(x, w, v, h, k)

def lane(+o: Nat, +v: Nat, +rot: Game.Rot) -> B.Lane:
  B.Lane{o, Some{v}, rot}

def gone_eq(+m: Nat, +x: M.Item, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +e: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +b: Yes(U32.is_le(M.one(), N.spot(1n+m)))) ->
    {B.leave(N.spot(1n+m), parts, t, lane(o, v, rot), x, w) == Some{B.ship(x, w)} : Maybe<&2, B.Work>}:
  %Equal.sym(Bool, U32.is_le(M.one(), N.spot(1n+m)), True{}, b) : {B.exits(_, parts, t, lane(o, v, rot), x, w) == Some{B.ship(x, w)} : Maybe<&2, B.Work>}
  sunk(parts, t, v, rot, B.From{o, True{}, False{}, False{}, False{}, False{}}, x, w, e)

def held_eq(+m: Nat, +x: M.Item, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +b: No(U32.is_le(M.one(), N.spot(1n+m)))) ->
    {B.leave(N.spot(1n+m), parts, t, lane(o, v, rot), x, w) == None{} : Maybe<&2, B.Work>}:
  %Equal.sym(Bool, U32.is_le(M.one(), N.spot(1n+m)), False{}, b) : {B.exits(_, parts, t, lane(o, v, rot), x, w) == None{} : Maybe<&2, B.Work>}
  {==}

def slow_belt() -> U32:
  18790482

def roll_one(b: Bool, +m: Nat, +x: M.Item, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +e: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +r: Yes(N.raw(x)), +eb: {U32.is_le(M.one(), N.spot(1n+m)) == b : Bool}) ->
    Rolls(m, x, B.one.go(B.leave(N.spot(1n+m), parts, t, lane(o, v, rot), x, w), x, N.spot(1n+m), w)):
  match b:
    case True{}:
      %Equal.sym(Maybe<&2, B.Work>, B.leave(N.spot(1n+m), parts, t, lane(o, v, rot), x, w), Some{B.ship(x, w)}, gone_eq(m, x, parts, t, o, v, rot, w, e, eb)) : Rolls(m, x, B.one.go(_, x, N.spot(1n+m), w))
      (True{}, shipped(x, w, r))
    case False{}:
      %Equal.sym(Maybe<&2, B.Work>, B.leave(N.spot(1n+m), parts, t, lane(o, v, rot), x, w), None{}, held_eq(m, x, parts, t, o, v, rot, w, eb)) : Rolls(m, x, B.one.go(_, x, N.spot(1n+m), w))
      (False{}, (eb, {==}))

def roll_two(b: Bool, +m: Nat, +x: M.Item, +y: M.Item, +q: U32, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +e: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +r: Yes(N.raw(x)), +eb: {U32.is_le(M.one(), N.spot(1n+m)) == b : Bool}) ->
    Rolls(m, x, B.two.go(B.leave(N.spot(1n+m), parts, t, lane(o, v, rot), x, w), x, N.spot(1n+m), y, q, slow_belt(), M.one(), parts, t, lane(o, v, rot), w)):
  match b:
    case True{}:
      %Equal.sym(Maybe<&2, B.Work>, B.leave(N.spot(1n+m), parts, t, lane(o, v, rot), x, w), Some{B.ship(x, w)}, gone_eq(m, x, parts, t, o, v, rot, w, e, eb)) : Rolls(m, x, B.two.go(_, x, N.spot(1n+m), y, q, slow_belt(), M.one(), parts, t, lane(o, v, rot), w))
      +u = {B.ship(x, w) : B.Work}
      (True{}, relv_fail(B.move1(y, M.lead(q, slow_belt(), M.one()), parts, t, lane(o, v, rot), u), 0n, u, shipped(x, w, r), V.move1_rel(False{}, 0n, parts, {==}, t, lane(o, v, rot), y, M.lead(q, slow_belt(), M.one()), u, {==})))
    case False{}:
      %Equal.sym(Maybe<&2, B.Work>, B.leave(N.spot(1n+m), parts, t, lane(o, v, rot), x, w), None{}, held_eq(m, x, parts, t, o, v, rot, w, eb)) : Rolls(m, x, B.two.go(_, x, N.spot(1n+m), y, q, slow_belt(), M.one(), parts, t, lane(o, v, rot), w))
      (False{}, (eb, {==}))

def roll_three(b: Bool, +m: Nat, +x: M.Item, +y: M.Item, +q: U32, +z: M.Item, +s: U32, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +e: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +r: Yes(N.raw(x)), +eb: {U32.is_le(M.one(), N.spot(1n+m)) == b : Bool}) ->
    Rolls(m, x, B.three.go(B.leave(N.spot(1n+m), parts, t, lane(o, v, rot), x, w), x, N.spot(1n+m), y, q, z, s, slow_belt(), M.one(), parts, t, lane(o, v, rot), w)):
  match b:
    case True{}:
      %Equal.sym(Maybe<&2, B.Work>, B.leave(N.spot(1n+m), parts, t, lane(o, v, rot), x, w), Some{B.ship(x, w)}, gone_eq(m, x, parts, t, o, v, rot, w, e, eb)) : Rolls(m, x, B.three.go(_, x, N.spot(1n+m), y, q, z, s, slow_belt(), M.one(), parts, t, lane(o, v, rot), w))
      +u = {B.ship(x, w) : B.Work}
      (True{}, relv_fail(B.move2(y, M.lead(q, slow_belt(), M.one()), z, s, slow_belt(), M.one(), parts, t, lane(o, v, rot), u), 0n, u, shipped(x, w, r), V.move2_rel(False{}, 0n, parts, {==}, t, lane(o, v, rot), y, M.lead(q, slow_belt(), M.one()), z, s, slow_belt(), M.one(), u, {==})))
    case False{}:
      %Equal.sym(Maybe<&2, B.Work>, B.leave(N.spot(1n+m), parts, t, lane(o, v, rot), x, w), None{}, held_eq(m, x, parts, t, o, v, rot, w, eb)) : Rolls(m, x, B.three.go(_, x, N.spot(1n+m), y, q, z, s, slow_belt(), M.one(), parts, t, lane(o, v, rot), w))
      (False{}, (eb, {==}))

def item_of(h: Maybe<&2, V.Head>, +d: M.Item) -> M.Item:
  match h:
    case None{}:
      d
    case Some{V.Head{a, p}}:
      a

def place_of(h: Maybe<&2, V.Head>) -> U32:
  match h:
    case None{}:
      0
    case Some{V.Head{a, p}}:
      p

def Heads(+a: M.Item, +p: U32, +x: M.Item, +m: Nat) -> Data:
  M.Both({a == x : M.Item}, {p == N.spot(m) : U32})

def heads(+a: M.Item, +p: U32, +x: M.Item, +m: Nat, +e: {Some{V.Head{a, p}} == Some{V.Head{x, N.spot(m)}} : Maybe<&2, V.Head>}) -> Heads(a, p, x, m):
  (Equal.cong(Maybe<&2, V.Head>, M.Item, h => item_of(h, x), Some{V.Head{a, p}}, Some{V.Head{x, N.spot(m)}}, e), Equal.cong(Maybe<&2, V.Head>, U32, h => place_of(h), Some{V.Head{a, p}}, Some{V.Head{x, N.spot(m)}}, e))

def roll_eq1(+a: M.Item, +p: U32, +nap: Nat, +m: Nat, +x: M.Item, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +e: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +r: Yes(N.raw(x)), h: Heads(a, p, x, m)) ->
    Rolls(m, x, B.roll(M.One{a, p}, nap, slow_belt(), M.one(), parts, t, lane(o, v, rot), w)):
  (ea, ep) = h
  %Equal.sym(M.Item, a, x, ea) : Rolls(m, x, B.roll(M.One{_, p}, nap, slow_belt(), M.one(), parts, t, lane(o, v, rot), w))
  %Equal.sym(U32, p, N.spot(m), ep) : Rolls(m, x, B.roll(M.One{x, _}, nap, slow_belt(), M.one(), parts, t, lane(o, v, rot), w))
  roll_one(U32.is_le(M.one(), N.spot(1n+m)), m, x, parts, t, o, v, rot, w, e, r, {==})

def roll_eq2(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +nap: Nat, +m: Nat, +x: M.Item, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +e: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +r: Yes(N.raw(x)), h: Heads(a, p, x, m)) ->
    Rolls(m, x, B.roll(M.Two{a, p, b, q}, nap, slow_belt(), M.one(), parts, t, lane(o, v, rot), w)):
  (ea, ep) = h
  %Equal.sym(M.Item, a, x, ea) : Rolls(m, x, B.roll(M.Two{_, p, b, q}, nap, slow_belt(), M.one(), parts, t, lane(o, v, rot), w))
  %Equal.sym(U32, p, N.spot(m), ep) : Rolls(m, x, B.roll(M.Two{x, _, b, q}, nap, slow_belt(), M.one(), parts, t, lane(o, v, rot), w))
  roll_two(U32.is_le(M.one(), N.spot(1n+m)), m, x, b, q, parts, t, o, v, rot, w, e, r, {==})

def roll_eq3(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +s: U32, +nap: Nat, +m: Nat, +x: M.Item, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +e: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +r: Yes(N.raw(x)), h: Heads(a, p, x, m)) ->
    Rolls(m, x, B.roll(M.Three{a, p, b, q, c, s}, nap, slow_belt(), M.one(), parts, t, lane(o, v, rot), w)):
  (ea, ep) = h
  %Equal.sym(M.Item, a, x, ea) : Rolls(m, x, B.roll(M.Three{_, p, b, q, c, s}, nap, slow_belt(), M.one(), parts, t, lane(o, v, rot), w))
  %Equal.sym(U32, p, N.spot(m), ep) : Rolls(m, x, B.roll(M.Three{x, _, b, q, c, s}, nap, slow_belt(), M.one(), parts, t, lane(o, v, rot), w))
  roll_three(U32.is_le(M.one(), N.spot(1n+m)), m, x, b, q, c, s, parts, t, o, v, rot, w, e, r, {==})

def rolled(load: M.Load, +nap: Nat, +m: Nat, +x: M.Item, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +rot: Game.Rot, +w: B.Work, +e: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +r: Yes(N.raw(x)),
  +h: {V.head(load) == Some{V.Head{x, N.spot(m)}} : Maybe<&2, V.Head>}) -> Rolls(m, x, B.roll(load, nap, slow_belt(), M.one(), parts, t, lane(o, v, rot), w)):
  match load:
    case M.Empty{}:
      Empty.absurd(Rolls(m, x, B.roll(M.Empty{}, nap, slow_belt(), M.one(), parts, t, lane(o, v, rot), w)), N.none_some(V.Head{x, N.spot(m)}, h))
    case M.One{+a, +p}:
      roll_eq1(a, p, nap, m, x, parts, t, o, v, rot, w, e, r, heads(a, p, x, m, h))
    case M.Two{+a, +p, +b, +q}:
      roll_eq2(a, p, b, q, nap, m, x, parts, t, o, v, rot, w, e, r, heads(a, p, x, m, h))
    case M.Three{+a, +p, +b, +q, +c, +s}:
      roll_eq3(a, p, b, q, c, s, nap, m, x, parts, t, o, v, rot, w, e, r, heads(a, p, x, m, h))

# ---- Its visit ----

def Loose(b: Bool, +r: Nat, +o: Nat, +w: B.Work) -> Data:
  match b:
    case True{}:
      Yes(V.failed(w))
    case False{}:
      Z.Leak(r, o, w)

def Looses(+r: Nat, +o: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Bool, b => Loose(b, r, o, w)>

def requeue_fail(gone: Bool, +c: B.Cell, +i: Nat, w: B.Work, +h: Yes(V.failed(w))) -> Yes(V.failed(B.requeue(gone, c, i, w))):
  match gone w:
    case True{} B.Work{cells, done, todo, sold, wrong, lost}:
      h
    case False{} B.Work{cells, done, todo, sold, wrong, lost}:
      h

def settle_fail(+i: Nat, r: B.Moved, +h: Yes(V.failed(V.moved_of(r)))) -> Yes(V.failed(B.settle(i, r))):
  match r:
    case B.Moved{+c, +w}:
      requeue_fail(B.cell_asleep(c), c, i, w, h)

def Belted(c: Maybe<&2, B.Cell>, +x: M.Item, +m: Nat) -> Data:
  Sigma<&2, &2, M.Load, l => Sigma<&2, &2, U32, low => Sigma<&2, &2, Nat, nap => M.Both({c == Some{B.Belt{l, low, nap}} : Maybe<&2, B.Cell>}, {V.head(l) == Some{V.Head{x, N.spot(m)}} : Maybe<&2, V.Head>})>>>

def waking(b: Bool, +h: Maybe<&2, V.Head>, +d: V.Head, e: {N.unslept(b, h) == Some{d} : Maybe<&2, V.Head>}) -> {h == Some{d} : Maybe<&2, V.Head>}:
  match b:
    case True{}:
      Empty.absurd({h == Some{d} : Maybe<&2, V.Head>}, N.none_some(d, e))
    case False{}:
      e

def belted(c: Maybe<&2, B.Cell>, +x: M.Item, +m: Nat, +h: {N.front(c) == Some{V.Head{x, N.spot(m)}} : Maybe<&2, V.Head>}) -> Belted(c, x, m):
  match c:
    case None{}:
      Empty.absurd(Belted(None{}, x, m), N.none_some(V.Head{x, N.spot(m)}, h))
    case Some{B.Belt{+a0, +a1, +a2}}:
      (a0, (a1, (a2, ({==}, waking(Nat.is_eq(a2, 60n), V.head(a0), V.Head{x, N.spot(m)}, h)))))
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Belted(Some{B.Smelt{a0, a1, a2, a3, a4}}, x, m), N.none_some(V.Head{x, N.spot(m)}, h))
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      Empty.absurd(Belted(Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}, x, m), N.none_some(V.Head{x, N.spot(m)}, h))
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Belted(Some{B.Lanes{a0, a1, a2, a3, a4}}, x, m), N.none_some(V.Head{x, N.spot(m)}, h))
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      Empty.absurd(Belted(Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}, x, m), N.none_some(V.Head{x, N.spot(m)}, h))
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      Empty.absurd(Belted(Some{B.Flips{a0, a1, a2, a3}}, x, m), N.none_some(V.Head{x, N.spot(m)}, h))
    case Some{B.Lift{+a0, +a1, +a2}}:
      Empty.absurd(Belted(Some{B.Lift{a0, a1, a2}}, x, m), N.none_some(V.Head{x, N.spot(m)}, h))
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Belted(Some{B.Tray{a0, a1, a2, a3, a4, a5}}, x, m), N.none_some(V.Head{x, N.spot(m)}, h))
    case Some{B.Still{}}:
      Empty.absurd(Belted(Some{B.Still{}}, x, m), N.none_some(V.Head{x, N.spot(m)}, h))

def out_go(b: Bool, +r: Nat, +m: Nat, +x: M.Item, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +mv: B.Moved, +ev: {B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, mv) : B.Work}, +ec: {V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), a) == Some{V.cell_of(mv)} : Maybe<&2, B.Cell>}, +on: O.Once(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), +hm: T.Le(m, 28n), +hr: T.Le(r, 1n+m), +rx: Yes(N.raw(x)), k: Rolled(b, m, x, mv)) -> Loose(b, r, a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match b:
    case True{}:
      %Equal.sym(B.Work, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), B.settle(a, mv), ev) : Yes(V.failed(_))
      settle_fail(a, mv, k)
    case False{}:
      (nx, fr) = k
      (1n+m, ((one_more(m, hm, nx), (x, (rx, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), a), Some{V.cell_of(mv)}, ec) : {N.front(_) == Some{V.Head{x, N.spot(1n+m)}} : Maybe<&2, V.Head>}
        fr)))), (on,
        T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{2n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.V{1n}, T.K{1n}}], [r, V.cnt(V.done_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), a), m], (hr, (R.once_done(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), on), Unit{})), {==}))))

def out_any(+r: Nat, +m: Nat, +x: M.Item, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +mv: B.Moved, +ev: {B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, mv) : B.Work}, +ec: {V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), a) == Some{V.cell_of(mv)} : Maybe<&2, B.Cell>}, +on: O.Once(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), +hm: T.Le(m, 28n), +hr: T.Le(r, 1n+m), +rx: Yes(N.raw(x)), k: Rolls(m, x, mv)) -> Looses(r, a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (+b, y) = k
  (b, out_go(b, r, m, x, cells, done, rest, sold, wrong, lost, a, parts, t, mv, ev, ec, on, hm, hr, rx, y))

def out_belt(+r: Nat, +m: Nat, +x: M.Item, +rot: Game.Rot, +ud: Nat, +v: Nat, +l: M.Load, +low: U32, +nap: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +eo: {List.get(&2, B.Part, parts, a) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +c: {V.cell(cells, a) == Some{B.Belt{l, low, nap}} : Maybe<&2, B.Cell>}, +h: {V.head(l) == Some{V.Head{x, N.spot(m)}} : Maybe<&2, V.Head>}, +hm: T.Le(m, 28n), +hr: T.Le(r, 1n+m), +rx: Yes(N.raw(x)), +oo: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Looses(r, a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  +cl = {B.Belt{l, low, nap} : B.Cell}
  +mv = {B.update(K.mouth_part(v, rot), cl, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) : B.Moved}
  +ev = {(%Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), Some{cl}, c) : {B.visit(_, List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, mv) : B.Work}
    %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, a), K.mouth_part(v, rot), eo) : {B.visit(Some{cl}, _, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, mv) : B.Work}
    {==}) : {B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, mv) : B.Work}}
  out_any(r, m, x, cells, done, rest, sold, wrong, lost, a, parts, t, mv, ev, (%Equal.sym(B.Work, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), B.settle(a, mv), ev) : {V.cell(B.cells_of(_), a) == Some{V.cell_of(mv)} : Maybe<&2, B.Cell>}
      W.visit_cell(a, cl, K.mouth_part(v, rot), parts, t, B.Work{cells, done, rest, sold, wrong, lost}, c, {==})),
    U.once_keep(Nat.is_eq(a, a), cells, done, rest, sold, wrong, lost, a, parts, t, a, {==}, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), Some{cl}, c) : Yes(O.seated(_))
      {==}), oo), hm, hr, rx, rolled(l, nap, m, x, parts, t, a, v, rot, B.Work{cells, done, rest, sold, wrong, lost}, es, rx, h))

def out_cell(+r: Nat, +m: Nat, +x: M.Item, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +eo: {List.get(&2, B.Part, parts, a) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, b: Belted(V.cell(cells, a), x, m),
  +hm: T.Le(m, 28n), +hr: T.Le(r, 1n+m), +rx: Yes(N.raw(x)), +oo: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Looses(r, a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (+l, b1) = b
  (+low, b2) = b1
  (+nap, b3) = b2
  (c, h) = b3
  out_belt(r, m, x, rot, ud, v, l, low, nap, cells, done, rest, sold, wrong, lost, a, parts, t, eo, es, c, h, hm, hr, rx, oo)

def out_self(+r: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +eo: {List.get(&2, B.Part, parts, a) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, h: Z.Leak(r, a, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Looses(r, a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (+m, h1) = h
  (h2, h3) = h1
  (hm, f) = h2
  (+x, g) = f
  (rx, fr) = g
  (oo, hr) = h3
  out_cell(r, m, x, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, eo, es, belted(V.cell(cells, a), x, m, fr), hm, A.le_trans(r, Nat.add(r, V.cnt(done, a)), 1n+m, A.le_add_r(r, V.cnt(done, a)), hr), rx, oo)

# ---- Any visit while it is under way ----

def drop_leak(+r: Nat, +m: Nat, +o: Nat, +w: B.Work, +v: B.Work, +hm: T.Le(m, 28n), f: N.Fronted(m, o, w), +hr: T.Le(Nat.add(r, V.cnt(V.done_of(w), o)), 1n+m), +on: O.Once(o, v), d: S.OtherD(o, w, v)) -> Z.Leak(r, o, v):
  (d1, p) = d
  (d2, d3) = d1
  (d4, d5) = d3
  (p1, p2) = p
  (q1, q2) = p1
  (m, ((hm, N.fronted_later(m, o, w, v, f, d4)), (on, (%Equal.sym(Nat, V.cnt(V.done_of(v), o), V.cnt(V.done_of(w), o), q1) : T.Le(Nat.add(r, _), 1n+m)
    hr))))

def loose_other(+r: Nat, +o: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +e: No(Nat.is_eq(a, o)), h: Z.Leak(r, o, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Z.Leak(r, o, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (+m, h1) = h
  (h2, h3) = h1
  (hm, f) = h2
  (oo, hr) = h3
  drop_leak(r, m, o, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), hm, f, hr, J.once_step(cells, done, rest, sold, wrong, lost, a, parts, t, o, e, oo), S.visit_drop(V.cell(cells, a), List.get(&2, B.Part, parts, a), o, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}, e))

def self_ne(a: Nat) -> No(Nat.is_eq(a, 1n+a)):
  match a:
    case 0n:
      {==}
    case 1n+b:
      self_ne(b)

def passed_fail(+x: Nat, +w: B.Work, +v: B.Work, +h: Yes(V.failed(w)), o: S.OtherD(x, w, v)) -> Yes(V.failed(v)):
  (d, p) = o
  (q, s) = p
  stay_yes(V.failed(w), V.failed(v), h, s)

def fail_step(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +h: Yes(V.failed(B.Work{cells, done, a <> rest, sold, wrong, lost}))) -> Yes(V.failed(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))):
  passed_fail(1n+a, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), h, S.visit_drop(V.cell(cells, a), List.get(&2, B.Part, parts, a), 1n+a, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}, self_ne(a)))

def loose_at(q: Bool, +r: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +e: {Nat.is_eq(a, o) == q : Bool}, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +h: Z.Leak(r, o, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Looses(r, o, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      +n1 = {M.nat_sound(a, o, e) : {a == o : Nat}}
      +n2 = {Equal.sym(Nat, a, o, n1) : {o == a : Nat}}
      %n1 : Looses(r, _, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      out_self(r, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, (%n2 : {List.get(&2, B.Part, parts, _) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}
        eo), es, (%n2 : Z.Leak(r, _, B.Work{cells, done, a <> rest, sold, wrong, lost})
        h))
    case False{}:
      (False{}, loose_other(r, o, cells, done, rest, sold, wrong, lost, a, parts, t, e, h))

def loose_step(b: Bool, +r: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +h: Loose(b, r, o, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Looses(r, o, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match b:
    case True{}:
      (True{}, fail_step(cells, done, rest, sold, wrong, lost, a, parts, t, h))
    case False{}:
      loose_at(Nat.is_eq(a, o), r, o, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, {==}, eo, es, h)

# ---- The whole round ----

def Over(+w: B.Work) -> Data:
  Yes(V.failed(w) || Nat.is_eq(List.length(&2, Nat, V.todo_of(w)), 0n))

def run_loose(fuel: Nat, +r: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +parts: +List<B.Part>, +t: B.Tick, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, w: B.Work, h: Looses(r, o, w)) ->
    M.Both(Looses(r, o, B.run(fuel, parts, t, w)), Over(B.run(fuel, parts, t, w))):
  match fuel w:
    case 0n B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      (h, V.or_r(lost || wrong, True{}, {==}))
    case 0n B.Work{+cells, +done, Con{+a, +rest}, +sold, +wrong, +lost}:
      ((True{}, {==}), {==})
    case 1n+f B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      (h, V.or_r(lost || wrong, True{}, {==}))
    case 1n++f B.Work{+cells, +done, Con{+a, +rest}, +sold, +wrong, +lost}:
      (b, k) = h
      run_loose(f, r, o, rot, ud, v, parts, t, eo, es, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), loose_step(b, r, o, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, eo, es, k))

def Round(y: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  match y:
    case True{}:
      Looses(0n, o, w)
    case False{}:
      R.Quiet(n, b, i, o, k, ps, js, xs, parts, w)

def Rounds(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  Sigma<&2, &2, Bool, y => Round(y, n, b, i, o, k, ps, js, xs, parts, w)>

def round_loose(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, h: M.Both(Looses(0n, o, w), Over(w))) -> M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, w), Over(w)):
  (p, q) = h
  ((True{}, p), q)

def run_next(y: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +parts: +List<B.Part>, +t: B.Tick, +fuel: Nat, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +w: B.Work,
  h: Z.Next(y, n, b, i, o, k, ps, js, xs, parts, w), next: R.Quiet(n, b, i, o, k, ps, js, xs, parts, w) -> M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w)), Over(B.run(fuel, parts, t, w)))) -> M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w)), Over(B.run(fuel, parts, t, w))):
  match y:
    case True{}:
      round_loose(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w), run_loose(fuel, 0n, o, rot, ud, v, parts, t, eo, es, w, (False{}, h)))
    case False{}:
      next(h)

def run_calm2(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +parts: +List<B.Part>, +t: B.Tick, +fuel: Nat, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +w: B.Work,
  h: Z.Nexts(n, b, i, o, k, ps, js, xs, parts, w), next: R.Quiet(n, b, i, o, k, ps, js, xs, parts, w) -> M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w)), Over(B.run(fuel, parts, t, w)))) -> M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w)), Over(B.run(fuel, parts, t, w))):
  (y, x) = h
  run_next(y, n, b, i, o, k, ps, js, xs, rot, ud, v, parts, t, fuel, eo, es, w, x, next)

def run_calm(fuel: Nat, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +parts: +List<B.Part>, +t: B.Tick, +f: R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, w: B.Work, h: R.Quiet(n, b, i, o, k, ps, js, xs, parts, w)) ->
    M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w)), Over(B.run(fuel, parts, t, w))):
  match fuel w:
    case 0n B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ((False{}, h), V.or_r(lost || wrong, True{}, {==}))
    case 0n B.Work{+cells, +done, Con{+a, +rest}, +sold, +wrong, +lost}:
      ((True{}, (True{}, {==})), {==})
    case 1n+g B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ((False{}, h), V.or_r(lost || wrong, True{}, {==}))
    case 1n++g B.Work{+cells, +done, Con{+a, +rest}, +sold, +wrong, +lost}:
      run_calm2(n, b, i, o, k, ps, js, xs, rot, ud, v, parts, t, g, eo, es, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), Z.any_visit(Nat.is_eq(a, k), n, b, i, o, k, ps, js, xs, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, {==}, f, h), x => run_calm(g, n, b, i, o, k, ps, js, xs, rot, ud, v, parts, t, f, eo, es, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), x))
