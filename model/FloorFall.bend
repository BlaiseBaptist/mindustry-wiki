import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorDoom.bend as X
import ./FloorFine.bend as FF
import ./FloorFlood.bend as FL
import ./FloorFlow.bend as O
import ./FloorMade.bend as D
import ./FloorMove.bend as V
import ./FloorQueue.bend as Q
import ./FloorRoom.bend as R
import ./FloorTick.bend as K
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M

# WHAT A PRINT STILL DELIVERS ONCE A RAW ITEM LIES AT THE FRONT OF AN OUTLET'S BELT:
# no more than the machines make in 29 ticks and what is inside, whatever comes in.
# Then the print is at fault and delivers nothing any more.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# At fault, or the raw item is m to z+m updates on its way and o has a turn each tick.
def doomed(s: G.State, +o: Nat, +go: Nat, +z: Nat, +m: Nat) -> Bool:
  match s:
    case G.State{+cells, +order, levels, clock, warm, +fault}:
      Bool.or(fault, Bool.and(X.ahead(List.get(&2, G.Cell, cells, o), go, z, m), X.among(o, order)))

def broken(s: G.State) -> Bool:
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      fault

# The same one tick on.
def next(z: Nat, +s: G.State, +o: Nat, +go: Nat, +m: Nat) -> Bool:
  match z:
    case 0n:
      broken(s)
    case 1n+y:
      doomed(s, o, go, y, 1n+m)

def next_after(r: G.After, +o: Nat, +go: Nat, +z: Nat, +m: Nat) -> Bool:
  match r:
    case G.After{+s, sold}:
      next(z, s, o, go, m)

# ---- One tick ----

def bad_next(z: Nat, +cells: +List<G.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +o: Nat, +go: Nat, +m: Nat, +fault: Bool, +y: Yes(fault)) -> Yes(next(z, G.State{cells, order, levels, clock, True{}, fault}, o, go, m)):
  match z:
    case 0n:
      y
    case 1n++q:
      T.or_l(fault, Bool.and(X.ahead(List.get(&2, G.Cell, cells, o), go, q, 1n+m), X.among(o, order)), y)

def on_next(z: Nat, +cells: +List<G.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +o: Nat, +go: Nat, +m: Nat, +fault: Bool, +y: Yes(Bool.and(X.nearer(List.get(&2, G.Cell, cells, o), go, z, m), X.among(o, order)))) -> Yes(next(z, G.State{cells, order, levels, clock, True{}, fault}, o, go, m)):
  match z:
    case 0n:
      Empty.absurd(Yes(fault), M.clash(y))
    case 1n++q:
      T.or_r(fault, Bool.and(X.ahead(List.get(&2, G.Cell, cells, o), go, q, 1n+m), X.among(o, order)), y)

def close_ride(p: G.Pour, +clock: Nat, +fault: Bool, +o: Nat, +go: Nat, +z: Nat, +m: Nat, y: Yes(X.ran_on(G.work_of(p), o, go, z, m))) -> Yes(next_after(G.close(p, clock, fault), o, go, z, m)):
  match p:
    case G.Pour{+levels, G.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      +js = {List.reverse.go(&2, Nat, done, todo) : +List<Nat>}
      +f = {Bool.or(fault, Bool.or(lost, wrong)) : Bool}
      T.either(Bool.or(lost, wrong), Bool.and(X.nearer(List.get(&2, G.Cell, cells, o), go, z, m), X.among(o, js)), Yes(next(z, G.State{cells, js, levels, clock, True{}, f}, o, go, m)), y,
        b => bad_next(z, cells, js, levels, clock, o, go, m, f, T.or_r(fault, Bool.or(lost, wrong), b)),
        b => on_next(z, cells, js, levels, clock, o, go, m, f, b))

def close_bad(p: G.Pour, +clock: Nat, +fault: Bool, +o: Nat, +go: Nat, +z: Nat, +m: Nat, +y: Yes(fault)) -> Yes(next_after(G.close(p, clock, fault), o, go, z, m)):
  match p:
    case G.Pour{+levels, G.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      bad_next(z, cells, List.reverse.go(&2, Nat, done, todo), levels, clock, o, go, m, Bool.or(fault, Bool.or(lost, wrong)), T.or_l(fault, Bool.or(lost, wrong), y))

# The inlets leave the item and o's turn alone.
def pour_among(+feeds: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +cells: +List<G.Cell>, +order: +List<Nat>, +o: Nat, +y: Yes(X.among(o, order))) ->
    Yes(X.among(o, X.todo_of(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}))))):
  +w0 = {G.Work{cells, Nil{}, order, 0n, False{}, False{}} : G.Work}
  X.queue_todo(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, w0})), w0, o, parts, False{},
    Q.pour_ok(feeds, parts, t, levels, G.Pour{Nil{}, w0}, X.start(w0, parts, False{}), X.started(w0, parts, False{}, {==}), X.start_parts(w0, parts, False{})), y)

def ran_ride(p: G.Pour, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +go: Nat, +rot: Game.Rot, +v: Nat, +st: X.Chute(o, go, rot, v, parts), +z: Nat, +m: Nat, +e: {Nat.add(m, z) == 28n : Nat}, +a: Yes(X.ahead(V.look(G.work_of(p), o), go, z, m)), +b: Yes(X.among(o, X.todo_of(G.work_of(p))))) -> Yes(X.ran_on(G.work_of(G.ran(parts, t, p)), o, go, z, m)):
  match p:
    case G.Pour{levels, +w}:
      X.ride_run(Nat.mul(4n, List.length(&2, G.Part, parts)), z, m, e, parts, t, w, o, v, rot, go, st, X.ride2(w, o, go, z, m, a, b))

def tick_ride(+parts: +List<G.Part>, +feeds: +List<G.Feed>, +gauge: Nat, s: G.State, +o: Nat, +go: Nat, +rot: Game.Rot, +v: Nat, +st: X.Chute(o, go, rot, v, parts), +z: Nat, +m: Nat, +e: {Nat.add(m, z) == 28n : Nat}, y: Yes(doomed(s, o, go, z, m))) -> Yes(next_after(G.tick(G.Plant{parts, feeds, gauge}, s), o, go, z, m)):
  match s:
    case G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +p0 = {G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}} : G.Pour}
      +p = {G.pour(feeds, parts, t, levels, p0) : G.Pour}
      +a = {X.ahead(List.get(&2, G.Cell, cells, o), go, z, m) : Bool}
      +b = {X.among(o, order) : Bool}
      T.either(fault, Bool.and(a, b), Yes(next_after(G.close(G.ran(parts, t, p), B.later(clock), fault), o, go, z, m)), y,
        x => close_bad(G.ran(parts, t, p), B.later(clock), fault, o, go, z, m, x),
        +x => close_ride(G.ran(parts, t, p), B.later(clock), fault, o, go, z, m, ran_ride(p, parts, t, o, go, rot, v, st, z, m, e,
          X.ahead_pour(z, m, o, go, feeds, parts, t, levels, p0, R.and_l(a, b, x)), pour_among(feeds, parts, t, levels, cells, order, o, R.and_r(a, b, x)))))

# ---- After a fault ----

def broken_after(r: G.After) -> Bool:
  match r:
    case G.After{+s, sold}:
      Bool.and(broken(s), Nat.is_eq(sold, 0n))

def none_out(fault: Bool, +sold: Nat, y: Yes(fault)) -> Yes(Nat.is_eq(M.deliver(fault, sold), 0n)):
  match fault:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(Nat.is_eq(sold, 0n)), M.clash(y))

def close_none(p: G.Pour, +clock: Nat, +fault: Bool, +y: Yes(fault)) -> Yes(broken_after(G.close(p, clock, fault))):
  match p:
    case G.Pour{levels, G.Work{cells, done, todo, +sold, +wrong, +lost}}:
      +f = {Bool.or(fault, Bool.or(lost, wrong)) : Bool}
      +h = {T.or_l(fault, Bool.or(lost, wrong), y) : Yes(f)}
      R.and_i(f, Nat.is_eq(M.deliver(f, sold), 0n), h, none_out(f, sold, h))

def tick_none(m: G.Plant, s: G.State, y: Yes(broken(s))) -> Yes(broken_after(G.tick(m, s))):
  match m s:
    case G.Plant{+parts, +feeds, gauge} G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      close_none(G.ran(parts, t, G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), B.later(clock), fault, y)

def nothing_more(r: G.After, +m: G.Plant, +e: Nat, +y: Yes(broken_after(r)), f: Yes(broken(L.live_state(G.after(m, r)))) -> {e == 0n : Nat}) -> {Nat.add(G.report_of(r), e) == 0n : Nat}:
  match r:
    case G.After{+s, +sold}:
      +a = {broken(s) : Bool}
      +b = {Nat.is_eq(sold, 0n) : Bool}
      %Equal.sym(Nat, sold, 0n, A.eq_of_is_eq(sold, 0n, R.and_r(a, b, y))) : {Nat.add(_, e) == 0n : Nat}
      f(R.and_l(a, b, y))

def none_gained(w: +List<S.Haul>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +gauge: Nat, +s: G.State, +y: Yes(broken(s))) -> {L.gained(~G.report, w, G.Plant{parts, feeds, gauge}, s) == 0n : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{S.Haul{+bs}, +rest}:
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +m2 = {G.Plant{parts, L.loaded(feeds, bs), gauge} : G.Plant}
      +s2 = {L.after(m, S.Haul{bs}, s) : G.State}
      nothing_more(G.tick(m2, s), m2, L.gained(~G.report, rest, m, s2), tick_none(m2, s, y), x => none_gained(rest, parts, feeds, gauge, s2, x))

# ---- All that follows ----

def next_state(r: G.After, +m0: G.Plant, +o: Nat, +go: Nat, +z: Nat, +m: Nat, y: Yes(next_after(r, o, go, z, m))) -> Yes(next(z, L.live_state(G.after(m0, r)), o, go, m)):
  match r:
    case G.After{+s, sold}:
      y

def none_le(+k: FF.Orb, +a: Nat, +b: Nat, e: {a == 0n : Nat}) -> Le(Nat.mul(D.ticks(k), a), b):
  %Equal.sym(Nat, a, 0n, e) : Le(Nat.mul(D.ticks(k), _), b)
  %Equal.sym(Nat, Nat.mul(D.ticks(k), 0n), 0n, A.mul_zero(D.ticks(k))) : Le(_, b)
  A.zero_le(b)

# After z ticks more, all of them counted with p each.
def fall_on(z: Nat, w: +List<S.Haul>, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +n: Nat, +s: G.State, +l: Le(K.turns_in(D.Crew{parts, ms}, s), n), +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +ne: Yes(K.others(feeds, D.goal(k))), +o: Nat, +go: Nat, +rot: Game.Rot, +v: Nat, +st: X.Chute(o, go, rot, v, parts), +m: Nat, +e: {Nat.add(m, z) == 28n : Nat},
  +fc: Yes(FF.clean(W.cells_of(s), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g)), +y: Yes(doomed(s, o, go, z, m))) ->
    Le(Nat.mul(D.ticks(k), L.gained(~G.report, w, G.Plant{parts, feeds, gauge}, s)), Nat.add(K.cells_in(k, s), Nat.mul(1n+z, Nat.mul(D.count(k), n)))):
  match z w:
    case +z Nil{}:
      %Equal.sym(Nat, Nat.mul(D.ticks(k), 0n), 0n, A.mul_zero(D.ticks(k))) : Le(_, Nat.add(K.cells_in(k, s), Nat.mul(1n+z, Nat.mul(D.count(k), n))))
      A.zero_le(Nat.add(K.cells_in(k, s), Nat.mul(1n+z, Nat.mul(D.count(k), n))))
    case 0n Con{S.Haul{+bs}, +rest}:
      +m0 = {G.Plant{parts, feeds, gauge} : G.Plant}
      +f2 = {L.loaded(feeds, bs) : +List<G.Feed>}
      +m2 = {G.Plant{parts, f2, gauge} : G.Plant}
      +c = {K.cells_in(k, s) : Nat}
      +p = {Nat.mul(D.count(k), n) : Nat}
      +s2 = {L.after(m0, S.Haul{bs}, s) : G.State}
      FL.one_more(G.tick(m2, s), m2, k, D.Crew{parts, ms}, c, p, 0n, n, L.gained(~G.report, rest, m0, s2),
        K.tick_in(k, parts, ms, f2, gauge, s, g, Nat.add(c, p), n, A.le_refl(Nat.add(c, p)), l, ev, ck, tm, K.loaded_others(feeds, bs, D.goal(k), ne), fc, K.say_loaded(ms, parts, feeds, gauge, bs, W.cells_of(s), 0n, g, sy)),
        q => none_le(k, L.gained(~G.report, rest, m0, s2), Nat.add(K.cells_in(k, s2), 0n),
          none_gained(rest, parts, feeds, gauge, s2, next_state(G.tick(m2, s), m2, o, go, 0n, m, tick_ride(parts, f2, gauge, s, o, go, rot, v, st, 0n, m, e, y)))))
    case 1n++x Con{S.Haul{+bs}, +rest}:
      +m0 = {G.Plant{parts, feeds, gauge} : G.Plant}
      +f2 = {L.loaded(feeds, bs) : +List<G.Feed>}
      +m2 = {G.Plant{parts, f2, gauge} : G.Plant}
      +c = {K.cells_in(k, s) : Nat}
      +p = {Nat.mul(D.count(k), n) : Nat}
      +s2 = {L.after(m0, S.Haul{bs}, s) : G.State}
      FL.one_more(G.tick(m2, s), m2, k, D.Crew{parts, ms}, c, p, 1n+x, n, L.gained(~G.report, rest, m0, s2),
        K.tick_in(k, parts, ms, f2, gauge, s, g, Nat.add(c, p), n, A.le_refl(Nat.add(c, p)), l, ev, ck, tm, K.loaded_others(feeds, bs, D.goal(k), ne), fc, K.say_loaded(ms, parts, feeds, gauge, bs, W.cells_of(s), 0n, g, sy)),
        q => fall_on(x, rest, k, parts, ms, feeds, gauge, g, n, s2, q, ev, ck, tm, ne, o, go, rot, v, st, 1n+m,
          Equal.trans(Nat, 1n+Nat.add(m, x), Nat.add(m, 1n+x), 28n, Equal.sym(Nat, Nat.add(m, 1n+x), 1n+Nat.add(m, x), A.add_succ(m, x)), e),
          FL.after_fine(s2, k, FF.step_fine(m0, S.Haul{bs}, s, k, ck, tm, FL.to_fine(s, k, fc))), W.say_step(ms, m0, S.Haul{bs}, s, 0n, g, sy),
          next_state(G.tick(m2, s), m2, o, go, 1n+x, m, tick_ride(parts, f2, gauge, s, o, go, rot, v, st, 1n+x, m, e, y))))
