import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T
import ./UnitLane.bend as K
import ./UnitMachine.bend as U

# A unit factory with an inlet for each item keeps up with every request within
# its reach, however unevenly the items come: it never falls more than three
# units behind, for any number of inlets, any unit that takes at least 4 of each
# item, and any order in which the blocks update.
#
# rn / (1 + p): the units asked for in a tick. time: the ticks a unit takes.
# t: the ticks so far. m: the units finished, those still inside included.

def Le(a: Nat, b: Nat) -> Data:
  {Nat.is_le(a, b) == True{} : Bool}

# ---- One inlet, in ticks and units ----

def Rest(+rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, l: U.Lane) -> Data:
  match l:
    case U.Lane{early, +a, +room, U.Side{+stock, +b}, +level}:
      M.Both(K.Fit(Nat.mul(rn, a), 1n+p, a, room),
        K.Safe(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), g, Nat.add(Nat.mul(a, m), Nat.add(stock, U.count(b))), level, b))

# What Mid says once the conveyor has moved, for the stock and belt it left.
def Moved(+rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +a: Nat, +level: Nat, s: U.Side) -> Data:
  match s:
    case U.Side{+stock, +b}:
      K.Safe(Nat.mul(rn, a), 1n+p, a, Nat.add(Nat.mul(rn, a), Nat.mul(Nat.mul(rn, a), t)), g, Nat.add(Nat.mul(a, m), Nat.add(stock, U.count(b))), level, b)

def Opened(+rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +a: Nat, +level: Nat, s: U.Side) -> Data:
  match s:
    case U.Side{+stock, +b}:
      K.Open(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), g, Nat.add(Nat.mul(a, m), Nat.add(stock, U.count(b))), level, b)

# Half way through a tick: a conveyor that comes before the factory has moved already.
def Half(early: Bool, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +a: Nat, +level: Nat, side: U.Side) -> Data:
  match early:
    case True{}:
      Moved(rn, p, t, m, g, a, level, side)
    case False{}:
      Opened(rn, p, t, m, g, a, level, side)

def Mid(+rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, l: U.Lane) -> Data:
  match l:
    case U.Lane{early, +a, +room, side, +level}:
      M.Both(K.Fit(Nat.mul(rn, a), 1n+p, a, room), Half(S.head_bool(early), rn, p, t, m, g, a, level, side))

# At most three units and a tick behind.
def Lag(+rn: Nat, +p: Nat, +t: Nat, +m: Nat) -> Data:
  Le(Nat.mul(rn, t), Nat.add(Nat.add(Nat.mul(1n+p, m), Nat.mul(3n, 1n+p)), rn))

# At most two units behind.
def Short(+rn: Nat, +p: Nat, +t: Nat, +m: Nat) -> Data:
  Le(Nat.mul(rn, t), Nat.add(Nat.mul(1n+p, m), Nat.mul(2n, 1n+p)))

# a times each term.
def times_t(+a: Nat, +rn: Nat, +t: Nat) -> {Nat.mul(a, Nat.mul(rn, t)) == Nat.mul(Nat.mul(rn, a), t) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(rn, t)), Nat.mul(Nat.mul(a, rn), t), Nat.mul(Nat.mul(rn, a), t),
    Equal.sym(Nat, Nat.mul(Nat.mul(a, rn), t), Nat.mul(a, Nat.mul(rn, t)), A.mul_assoc(a, rn, t)),
    Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(a, rn), Nat.mul(rn, a), A.mul_comm(a, rn)))

def times_m(+a: Nat, +d: Nat, +m: Nat) -> {Nat.mul(a, Nat.mul(d, m)) == Nat.mul(d, Nat.mul(a, m)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(d, m)), Nat.mul(Nat.mul(d, a), m), Nat.mul(d, Nat.mul(a, m)), times_t(a, d, m), A.mul_assoc(d, a, m))

def scale_out(+a: Nat, +k: Nat, +d: Nat) -> {Nat.mul(a, Nat.mul(k, d)) == Nat.mul(k, Nat.mul(a, d)) : Nat}:
  times_m(a, k, d)

def fold3(+a: Nat, +d: Nat) -> {Nat.mul(a, Nat.mul(3n, d)) == Nat.mul(3n, Nat.mul(a, d)) : Nat}:
  scale_out(a, 3n, d)

def near_go(+a: Nat, +x: Nat, +y: Nat, +d: Nat, +rn: Nat, +l: Le(x, Nat.add(Nat.add(y, Nat.mul(3n, d)), rn))) ->
    Le(Nat.mul(a, x), Nat.add(Nat.add(Nat.mul(a, y), Nat.mul(3n, Nat.mul(a, d))), Nat.mul(a, rn))):
  %fold3(a, d) : Le(Nat.mul(a, x), Nat.add(Nat.add(Nat.mul(a, y), _), Nat.mul(a, rn)))
  %A.mul_add(a, y, Nat.mul(3n, d)) : Le(Nat.mul(a, x), Nat.add(_, Nat.mul(a, rn)))
  %A.mul_add(a, Nat.add(y, Nat.mul(3n, d)), rn) : Le(Nat.mul(a, x), _)
  A.mul_le_mul_l(a, x, Nat.add(Nat.add(y, Nat.mul(3n, d)), rn), l)

def near(+rn: Nat, +p: Nat, +t: Nat, +m: Nat, +a: Nat, +l: Lag(rn, p, t, m)) ->
    K.Near(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), Nat.mul(a, m)):
  %times_t(a, rn, t) : Le(_, Nat.add(Nat.add(Nat.mul(1n+p, Nat.mul(a, m)), Nat.mul(3n, Nat.mul(1n+p, a))), Nat.mul(rn, a)))
  %times_m(a, 1n+p, m) : Le(Nat.mul(a, Nat.mul(rn, t)), Nat.add(Nat.add(_, Nat.mul(3n, Nat.mul(1n+p, a))), Nat.mul(rn, a)))
  %A.mul_comm(a, 1n+p) : Le(Nat.mul(a, Nat.mul(rn, t)), Nat.add(Nat.add(Nat.mul(a, Nat.mul(1n+p, m)), Nat.mul(3n, _)), Nat.mul(rn, a)))
  %A.mul_comm(a, rn) : Le(Nat.mul(a, Nat.mul(rn, t)), Nat.add(Nat.add(Nat.mul(a, Nat.mul(1n+p, m)), Nat.mul(3n, Nat.mul(a, 1n+p))), _))
  near_go(a, Nat.mul(rn, t), Nat.mul(1n+p, m), 1n+p, rn, l)

def short_go(a: Nat, +x: Nat, +y: Nat, +d: Nat, +some: Le(4n, a), +l: Le(Nat.mul(a, x), Nat.add(Nat.mul(a, y), Nat.mul(2n, Nat.mul(a, d))))) -> Le(x, Nat.add(y, Nat.mul(2n, d))):
  match a:
    case 0n:
      Empty.absurd(Le(x, Nat.add(y, Nat.mul(2n, d))), A.false_true(some))
    case 1n++k:
      K.cut(k, x, Nat.add(y, Nat.mul(2n, d)),
        (%Equal.sym(Nat, Nat.mul(1n+k, Nat.add(y, Nat.mul(2n, d))), Nat.add(Nat.mul(1n+k, y), Nat.mul(1n+k, Nat.mul(2n, d))), A.mul_add(1n+k, y, Nat.mul(2n, d))) : Le(Nat.mul(1n+k, x), _)
         %Equal.sym(Nat, Nat.mul(1n+k, Nat.mul(2n, d)), Nat.mul(2n, Nat.mul(1n+k, d)), scale_out(1n+k, 2n, d)) : Le(Nat.mul(1n+k, x), Nat.add(Nat.mul(1n+k, y), _))
         l))

def short(+rn: Nat, +p: Nat, +t: Nat, +m: Nat, +a: Nat, +some: Le(4n, a), +l: Le(Nat.mul(Nat.mul(rn, a), t), Nat.add(Nat.mul(1n+p, Nat.mul(a, m)), Nat.mul(2n, Nat.mul(1n+p, a))))) ->
    Short(rn, p, t, m):
  +l1 = {(%Equal.sym(Nat, Nat.mul(a, Nat.mul(rn, t)), Nat.mul(Nat.mul(rn, a), t), times_t(a, rn, t)) : Le(_, Nat.add(Nat.mul(1n+p, Nat.mul(a, m)), Nat.mul(2n, Nat.mul(1n+p, a)))); l) :
    Le(Nat.mul(a, Nat.mul(rn, t)), Nat.add(Nat.mul(1n+p, Nat.mul(a, m)), Nat.mul(2n, Nat.mul(1n+p, a))))}
  +l2 = {(%Equal.sym(Nat, Nat.mul(a, Nat.mul(1n+p, m)), Nat.mul(1n+p, Nat.mul(a, m)), times_m(a, 1n+p, m)) : Le(Nat.mul(a, Nat.mul(rn, t)), Nat.add(_, Nat.mul(2n, Nat.mul(1n+p, a)))); l1) :
    Le(Nat.mul(a, Nat.mul(rn, t)), Nat.add(Nat.mul(a, Nat.mul(1n+p, m)), Nat.mul(2n, Nat.mul(1n+p, a))))}
  +l3 = {(%Equal.sym(Nat, Nat.mul(a, 1n+p), Nat.mul(1n+p, a), A.mul_comm(a, 1n+p)) : Le(Nat.mul(a, Nat.mul(rn, t)), Nat.add(Nat.mul(a, Nat.mul(1n+p, m)), Nat.mul(2n, _))); l2) :
    Le(Nat.mul(a, Nat.mul(rn, t)), Nat.add(Nat.mul(a, Nat.mul(1n+p, m)), Nat.mul(2n, Nat.mul(a, 1n+p))))}
  short_go(a, Nat.mul(rn, t), Nat.mul(1n+p, m), 1n+p, some, l3)

# ---- The first half of a tick ----

def held_push(+used: Nat, +stock: Nat, +b: U.Belt, +e: M.Yes(U.gap(b))) -> {1n+Nat.add(used, Nat.add(stock, U.count(b))) == Nat.add(used, Nat.add(stock, U.count(U.push(b)))) : Nat}:
  %K.push_count(b, e) : {1n+Nat.add(used, Nat.add(stock, U.count(b))) == Nat.add(used, Nat.add(stock, _)) : Nat}
  %Equal.sym(Nat, Nat.add(stock, 1n+U.count(b)), 1n+Nat.add(stock, U.count(b)), A.add_succ(stock, U.count(b))) : {1n+Nat.add(used, Nat.add(stock, U.count(b))) == Nat.add(used, _) : Nat}
  Equal.sym(Nat, Nat.add(used, 1n+Nat.add(stock, U.count(b))), 1n+Nat.add(used, Nat.add(stock, U.count(b))), A.add_succ(used, Nat.add(stock, U.count(b))))

def held_load(take: Bool, +used: Nat, +stock: Nat, +b: U.Belt, +o: Bool, +e: {(U.gap(b) && o) == take : Bool}) ->
    {K.load_held(take, Nat.add(used, Nat.add(stock, U.count(b)))) == Nat.add(used, Nat.add(stock, U.count(K.load_side(take, b)))) : Nat}:
  match take:
    case True{}:
      held_push(used, stock, b, M.left(U.gap(b), o, e))
    case False{}:
      {==}

def settle_side(+rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +a: Nat, +level: Nat, s: U.Side,
  +h: K.Safe(Nat.mul(rn, a), 1n+p, a, Nat.add(Nat.mul(rn, a), Nat.mul(Nat.mul(rn, a), t)), g, K.held(Nat.mul(a, m), s), level, U.belt_of(s))) -> Moved(rn, p, t, m, g, a, level, s):
  match s:
    case U.Side{+stock, +b}:
      h

def owes(+p: Nat, +rn: Nat, +g: Nat, +came: Bool, l: U.Lane) -> Nat:
  match l:
    case U.Lane{early, a, room, side, level}:
      S.owed(Nat.is_le(5n, level), R.Rate{Nat.mul(rn, a), p}, came, g)

def open_lane(+take: Bool, +came: Bool, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +a: Nat, +room: Nat, +stock: Nat, +b: U.Belt, +level: Nat,
  +e: {(U.gap(b) && Nat.is_le(1n, Nat.add(M.ones(came), level))) == take : Bool}, +fit: K.Fit(Nat.mul(rn, a), 1n+p, a, room),
  +s: K.Safe(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), g, Nat.add(Nat.mul(a, m), Nat.add(stock, U.count(b))), level, b),
  +owe: Le(S.owed(Nat.is_le(5n, K.load_level(take, Nat.add(M.ones(came), level))), R.Rate{Nat.mul(rn, a), p}, came, g), p)) ->
    K.Open(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), S.owed(Nat.is_le(5n, K.load_level(take, Nat.add(M.ones(came), level))), R.Rate{Nat.mul(rn, a), p}, came, g),
      Nat.add(Nat.mul(a, m), Nat.add(stock, U.count(K.load_side(take, b)))), K.load_level(take, Nat.add(M.ones(came), level)), K.load_side(take, b)):
  (+rate, more) = fit
  %held_load(take, Nat.mul(a, m), stock, b, Nat.is_le(1n, Nat.add(M.ones(came), level)), e) :
    K.Open(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), S.owed(Nat.is_le(5n, K.load_level(take, Nat.add(M.ones(came), level))), R.Rate{Nat.mul(rn, a), p}, came, g),
      _, K.load_level(take, Nat.add(M.ones(came), level)), K.load_side(take, b))
  K.open_go(take, came, Nat.mul(rn, a), p, a, Nat.mul(Nat.mul(rn, a), t), g, Nat.add(Nat.mul(a, m), Nat.add(stock, U.count(b))), level, b, e,
    K.fit_low(Nat.mul(rn, a), 1n+p, rate), rate, s, owe)

# The conveyor moves.
def moved_mid(+rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +a: Nat, +room: Nat, +stock: Nat, +b: U.Belt, +level: Nat, +lag: Lag(rn, p, t, m),
  +fit: K.Fit(Nat.mul(rn, a), 1n+p, a, room),
  +s: K.Open(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), g, Nat.add(Nat.mul(a, m), Nat.add(stock, U.count(b))), level, b)) ->
    Moved(rn, p, t, m, g, a, level, U.moved(U.goes(room, stock, b), stock, b)):
  settle_side(rn, p, t, m, g, a, level, U.moved(U.goes(room, stock, b), stock, b),
    K.safe_moved(U.goes(room, stock, b), Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), g, Nat.mul(a, m), room, stock, level, b, {==}, s, near(rn, p, t, m, a, lag), fit))

def first_half(take: Bool, early: +List<Bool>, +came: Bool, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +a: Nat, +room: Nat, +stock: Nat, +b: U.Belt, +level: Nat,
  +e: {(U.gap(b) && Nat.is_le(1n, Nat.add(M.ones(came), level))) == take : Bool}, +lag: Lag(rn, p, t, m),
  +fit: K.Fit(Nat.mul(rn, a), 1n+p, a, room),
  +s: K.Safe(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), g, Nat.add(Nat.mul(a, m), Nat.add(stock, U.count(b))), level, b),
  +owe: Le(owes(p, rn, g, came, U.loaded(take, early, a, room, U.Side{stock, b}, Nat.add(M.ones(came), level))), p)) ->
    Mid(rn, p, t, m, owes(p, rn, g, came, U.loaded(take, early, a, room, U.Side{stock, b}, Nat.add(M.ones(came), level))),
      U.loaded(take, early, a, room, U.Side{stock, b}, Nat.add(M.ones(came), level))):
  match take early:
    case True{} Con{True{}, +es}:
      (fit, moved_mid(rn, p, t, m, owes(p, rn, g, came, U.loaded(True{}, True{} <> es, a, room, U.Side{stock, b}, Nat.add(M.ones(came), level))), a, room, stock, U.push(b),
        K.load_level(True{}, Nat.add(M.ones(came), level)), lag, fit, open_lane(True{}, came, rn, p, t, m, g, a, room, stock, b, level, e, fit, s, owe)))
    case True{} Nil{}:
      (fit, open_lane(True{}, came, rn, p, t, m, g, a, room, stock, b, level, e, fit, s, owe))
    case True{} Con{False{}, +es}:
      (fit, open_lane(True{}, came, rn, p, t, m, g, a, room, stock, b, level, e, fit, s, owe))
    case False{} Con{True{}, +es}:
      (fit, moved_mid(rn, p, t, m, owes(p, rn, g, came, U.loaded(False{}, True{} <> es, a, room, U.Side{stock, b}, Nat.add(M.ones(came), level))), a, room, stock, b,
        K.load_level(False{}, Nat.add(M.ones(came), level)), lag, fit, open_lane(False{}, came, rn, p, t, m, g, a, room, stock, b, level, e, fit, s, owe)))
    case False{} Nil{}:
      (fit, open_lane(False{}, came, rn, p, t, m, g, a, room, stock, b, level, e, fit, s, owe))
    case False{} Con{False{}, +es}:
      (fit, open_lane(False{}, came, rn, p, t, m, g, a, room, stock, b, level, e, fit, s, owe))

def begins(l: U.Lane, +came: Bool, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +lag: Lag(rn, p, t, m), +r: Rest(rn, p, t, m, g, l), +owe: Le(owes(p, rn, g, came, U.begin(came, l)), p)) ->
    Mid(rn, p, t, m, owes(p, rn, g, came, U.begin(came, l)), U.begin(came, l)):
  match l:
    case U.Lane{+early, +a, +room, U.Side{+stock, +b}, +level}:
      (+fit, +s) = r
      first_half(U.takes(b, Nat.add(M.ones(came), level)), early, came, rn, p, t, m, g, a, room, stock, b, level, {==}, lag, fit, s, owe)

# ---- The second half ----

def back(+a: Nat, +k: Nat, +h: Le(k, a)) -> {Nat.add(k, Nat.sub(a, k)) == a : Nat}:
  A.add_sub_of_le(k, a, h)

def used_go(+a: Nat, +u: Nat, +stock: Nat, +n: Nat, +rest: Nat, +e: {Nat.add(a, rest) == stock : Nat}) ->
    {Nat.add(u, Nat.add(stock, n)) == Nat.add(Nat.add(a, u), Nat.add(rest, n)) : Nat}:
  %e : {Nat.add(u, Nat.add(_, n)) == Nat.add(Nat.add(a, u), Nat.add(rest, n)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(a, rest), n), Nat.add(a, Nat.add(rest, n)), A.add_assoc(a, rest, n)) :
    {Nat.add(u, _) == Nat.add(Nat.add(a, u), Nat.add(rest, n)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(a, u), Nat.add(rest, n)), Nat.add(a, Nat.add(u, Nat.add(rest, n))), A.add_assoc(a, u, Nat.add(rest, n))) :
    {Nat.add(u, Nat.add(a, Nat.add(rest, n))) == _ : Nat}
  A.add_left_comm(u, a, Nat.add(rest, n))

# The factory takes the items for a unit, and one more unit is finished.
def used_held(+a: Nat, +m: Nat, +stock: Nat, +n: Nat, +some: Le(a, stock)) ->
    {Nat.add(Nat.mul(a, m), Nat.add(stock, n)) == Nat.add(Nat.mul(a, 1n+m), Nat.add(Nat.sub(stock, a), n)) : Nat}:
  %Equal.sym(Nat, Nat.mul(a, 1n+m), Nat.add(a, Nat.mul(a, m)), A.mul_succ(a, m)) :
    {Nat.add(Nat.mul(a, m), Nat.add(stock, n)) == Nat.add(_, Nat.add(Nat.sub(stock, a), n)) : Nat}
  used_go(a, Nat.mul(a, m), stock, n, Nat.sub(stock, a), back(stock, a, some))

def Has(made: Bool, a: Nat, stock: Nat) -> Data:
  match made:
    case True{}:
      Le(a, stock)
    case False{}:
      Unit

def rested(+es: +List<Bool>, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +a: Nat, +room: Nat, +level: Nat, s: U.Side, +fit: K.Fit(Nat.mul(rn, a), 1n+p, a, room), +h: Moved(rn, p, t, m, g, a, level, s)) ->
    Rest(rn, p, 1n+t, m, g, U.Lane{es, a, room, s, level}):
  match s:
    case U.Side{+stock, +b}:
      (fit, (%Equal.sym(Nat, Nat.mul(Nat.mul(rn, a), 1n+t), Nat.add(Nat.mul(rn, a), Nat.mul(Nat.mul(rn, a), t)), A.mul_succ(Nat.mul(rn, a), t)) :
          K.Safe(Nat.mul(rn, a), 1n+p, a, _, g, Nat.add(Nat.mul(a, m), Nat.add(stock, U.count(b))), level, b)
        h))

# made: Lag holds for the units that are finished then.
def ends_go(made: Bool, early: +List<Bool>, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +a: Nat, +room: Nat, +stock: Nat, +b: U.Belt, +level: Nat,
  +lag: Lag(rn, p, t, Nat.add(M.ones(made), m)), +some: Has(made, a, stock), +mid: Mid(rn, p, t, m, g, U.Lane{early, a, room, U.Side{stock, b}, level})) ->
    Rest(rn, p, 1n+t, Nat.add(M.ones(made), m), g, U.end(made, U.Lane{early, a, room, U.Side{stock, b}, level})):
  match made early:
    case True{} Con{True{}, +es}:
      (+fit, +s) = mid
      (fit, (%Equal.sym(Nat, Nat.mul(Nat.mul(rn, a), 1n+t), Nat.add(Nat.mul(rn, a), Nat.mul(Nat.mul(rn, a), t)), A.mul_succ(Nat.mul(rn, a), t)) :
          K.Safe(Nat.mul(rn, a), 1n+p, a, _, g, Nat.add(Nat.mul(a, 1n+m), Nat.add(Nat.sub(stock, a), U.count(b))), level, b)
        %used_held(a, m, stock, U.count(b), some) :
          K.Safe(Nat.mul(rn, a), 1n+p, a, Nat.add(Nat.mul(rn, a), Nat.mul(Nat.mul(rn, a), t)), g, _, level, b)
        s))
    case True{} Nil{}:
      (+fit, +s) = mid
      rested(Nil{}, rn, p, t, 1n+m, g, a, room, level, U.moved(U.goes(room, Nat.sub(stock, a), b), Nat.sub(stock, a), b), fit,
        moved_mid(rn, p, t, 1n+m, g, a, room, Nat.sub(stock, a), b, level, lag, fit,
          (%used_held(a, m, stock, U.count(b), some) :
             K.Open(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), g, _, level, b)
           s)))
    case True{} Con{False{}, +es}:
      (+fit, +s) = mid
      rested(es, rn, p, t, 1n+m, g, a, room, level, U.moved(U.goes(room, Nat.sub(stock, a), b), Nat.sub(stock, a), b), fit,
        moved_mid(rn, p, t, 1n+m, g, a, room, Nat.sub(stock, a), b, level, lag, fit,
          (%used_held(a, m, stock, U.count(b), some) :
             K.Open(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), g, _, level, b)
           s)))
    case False{} Con{True{}, +es}:
      (+fit, +s) = mid
      (fit, (%Equal.sym(Nat, Nat.mul(Nat.mul(rn, a), 1n+t), Nat.add(Nat.mul(rn, a), Nat.mul(Nat.mul(rn, a), t)), A.mul_succ(Nat.mul(rn, a), t)) :
          K.Safe(Nat.mul(rn, a), 1n+p, a, _, g, Nat.add(Nat.mul(a, m), Nat.add(stock, U.count(b))), level, b)
        s))
    case False{} Nil{}:
      (+fit, +s) = mid
      rested(Nil{}, rn, p, t, m, g, a, room, level, U.moved(U.goes(room, stock, b), stock, b), fit, moved_mid(rn, p, t, m, g, a, room, stock, b, level, lag, fit, s))
    case False{} Con{False{}, +es}:
      (+fit, +s) = mid
      rested(es, rn, p, t, m, g, a, room, level, U.moved(U.goes(room, stock, b), stock, b), fit, moved_mid(rn, p, t, m, g, a, room, stock, b, level, lag, fit, s))

def Holds(made: Bool, l: U.Lane) -> Data:
  match made:
    case True{}:
      M.Yes(U.has(l))
    case False{}:
      Unit

def has_of(made: Bool, +early: +List<Bool>, +a: Nat, +room: Nat, +stock: Nat, +b: U.Belt, +level: Nat, +h: Holds(made, U.Lane{early, a, room, U.Side{stock, b}, level})) -> Has(made, a, stock):
  match made:
    case True{}:
      h
    case False{}:
      Unit{}

def ends(l: U.Lane, +made: Bool, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +lag: Lag(rn, p, t, Nat.add(M.ones(made), m)), +some: Holds(made, l), +mid: Mid(rn, p, t, m, g, l)) ->
    Rest(rn, p, 1n+t, Nat.add(M.ones(made), m), g, U.end(made, l)):
  match l:
    case U.Lane{+early, +a, +room, U.Side{+stock, +b}, +level}:
      ends_go(made, early, rn, p, t, m, g, a, room, stock, b, level, lag, has_of(made, early, a, room, stock, b, level, some), mid)

# ---- A starved factory ----

def three(b: U.Belt) -> Le(U.count(b), 3n):
  match b:
    case U.B0{}:
      {==}
    case U.B1{p}:
      {==}
    case U.B2{p, q}:
      {==}
    case U.B3{p, q, r}:
      {==}

def lacks(l: U.Lane, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +no: {U.has(l) == False{} : Bool}, +mid: Mid(rn, p, t, m, g, l)) -> Short(rn, p, t, m):
  match l:
    case U.Lane{Con{True{}, es}, +a, +room, U.Side{+stock, +b}, +level}:
      (+fit, +s) = mid
      (r0, f1) = fit
      (+four, two) = f1
      (s0, r1) = s
      (s1, r2) = r1
      (s2, +serve) = r2
      +low = {A.succ_le_of_lt(stock, a, A.lt_of_le_false(a, stock, no)) : Le(Nat.add(1n, stock), a)}
      +z = {K.starved(Nat.mul(rn, a), 1n+p, a, Nat.add(Nat.mul(rn, a), Nat.mul(Nat.mul(rn, a), t)), 0n, K.wait(b), Nat.mul(a, m), stock, U.count(b), serve, low, three(b)) :
        Le(Nat.add(Nat.mul(rn, a), Nat.mul(Nat.mul(rn, a), t)), Nat.add(Nat.mul(1n+p, Nat.mul(a, m)), Nat.mul(2n, Nat.mul(1n+p, a))))}
      short(rn, p, t, m, a, four, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{2n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{2n, T.V{2n}}}}], [Nat.mul(Nat.mul(rn, a), t), Nat.mul(1n+p, Nat.mul(a, m)), Nat.mul(1n+p, a), Nat.mul(rn, a)], (z, Unit{}), {==}))
    case U.Lane{Nil{}, +a, +room, U.Side{+stock, +b}, +level}:
      (+fit, +s) = mid
      (r0, f1) = fit
      (+four, two) = f1
      (s0, r1) = s
      (s1, r2) = r1
      (s2, +serve) = r2
      +low = {A.succ_le_of_lt(stock, a, A.lt_of_le_false(a, stock, no)) : Le(Nat.add(1n, stock), a)}
      short(rn, p, t, m, a, four, K.starved(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), K.more(U.gap(b), Nat.mul(rn, a)), K.wait(b), Nat.mul(a, m), stock, U.count(b), serve, low, three(b)))

# ---- All inlets ----
    case U.Lane{Con{False{}, es}, +a, +room, U.Side{+stock, +b}, +level}:
      (+fit, +s) = mid
      (r0, f1) = fit
      (+four, two) = f1
      (s0, r1) = s
      (s1, r2) = r1
      (s2, +serve) = r2
      +low = {A.succ_le_of_lt(stock, a, A.lt_of_le_false(a, stock, no)) : Le(Nat.add(1n, stock), a)}
      short(rn, p, t, m, a, four, K.starved(Nat.mul(rn, a), 1n+p, a, Nat.mul(Nat.mul(rn, a), t), K.more(U.gap(b), Nat.mul(rn, a)), K.wait(b), Nat.mul(a, m), stock, U.count(b), serve, low, three(b)))

# ---- All inlets ----

def hd(gl: +List<Nat>) -> Nat:
  match gl:
    case Nil{}:
      0n
    case Con{g, r}:
      g

def tl(gl: +List<Nat>) -> +List<Nat>:
  match gl:
    case Nil{}:
      Nil{}
    case Con{g, r}:
      r

def Rests(ls: +List<U.Lane>, +gl: +List<Nat>, +rn: Nat, +p: Nat, +t: Nat, +m: Nat) -> Data:
  match ls:
    case Nil{}:
      Unit
    case Con{l, r}:
      M.Both(Rest(rn, p, t, m, hd(gl), l), Rests(r, tl(gl), rn, p, t, m))

def Mids(ls: +List<U.Lane>, +gl: +List<Nat>, +rn: Nat, +p: Nat, +t: Nat, +m: Nat) -> Data:
  match ls:
    case Nil{}:
      Unit
    case Con{l, r}:
      M.Both(Mid(rn, p, t, m, hd(gl), l), Mids(r, tl(gl), rn, p, t, m))

# What the inlets owe after a tick, ls being the inlets in the middle of it, and that none owes a whole item.
def nexts(ls: +List<U.Lane>, +cs: +List<Bool>, +gl: +List<Nat>, +rn: Nat, +p: Nat) -> +List<Nat>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, r}:
      owes(p, rn, hd(gl), S.head_bool(cs), l) <> nexts(r, S.tail_bool(cs), tl(gl), rn, p)

def Small(ls: +List<U.Lane>, +cs: +List<Bool>, +gl: +List<Nat>, +rn: Nat, +p: Nat) -> Data:
  match ls:
    case Nil{}:
      Unit
    case Con{l, r}:
      M.Both(Le(owes(p, rn, hd(gl), S.head_bool(cs), l), p), Small(r, S.tail_bool(cs), tl(gl), rn, p))

def begins_all(ls: +List<U.Lane>, +cs: +List<Bool>, +gl: +List<Nat>, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +lag: Lag(rn, p, t, m), +r: Rests(ls, gl, rn, p, t, m),
  +o: Small(U.begin_all(ls, cs), cs, gl, rn, p)) -> Mids(U.begin_all(ls, cs), nexts(U.begin_all(ls, cs), cs, gl, rn, p), rn, p, t, m):
  match ls:
    case Nil{}:
      Unit{}
    case Con{+l, +rest}:
      (+r1, +r2) = r
      (+o1, +o2) = o
      (begins(l, S.head_bool(cs), rn, p, t, m, hd(gl), lag, r1, o1), begins_all(rest, S.tail_bool(cs), tl(gl), rn, p, t, m, lag, r2, o2))

def AllHold(made: Bool, ls: +List<U.Lane>) -> Data:
  match made:
    case True{}:
      M.Yes(U.stocked(ls))
    case False{}:
      Unit

def hold_first(made: Bool, +l: U.Lane, +r: +List<U.Lane>, +h: AllHold(made, l <> r)) -> Holds(made, l):
  match made:
    case True{}:
      M.left(U.has(l), U.stocked(r), h)
    case False{}:
      Unit{}

def hold_rest(made: Bool, +l: U.Lane, +r: +List<U.Lane>, +h: AllHold(made, l <> r)) -> AllHold(made, r):
  match made:
    case True{}:
      M.right(U.has(l), U.stocked(r), h)
    case False{}:
      Unit{}

def ends_all(ls: +List<U.Lane>, +gl: +List<Nat>, +made: Bool, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +lag: Lag(rn, p, t, Nat.add(M.ones(made), m)), +some: AllHold(made, ls),
  +r: Mids(ls, gl, rn, p, t, m)) -> Rests(U.end_all(ls, made), gl, rn, p, 1n+t, Nat.add(M.ones(made), m)):
  match ls:
    case Nil{}:
      Unit{}
    case Con{+l, +rest}:
      (+r1, +r2) = r
      (ends(l, made, rn, p, t, m, hd(gl), lag, hold_first(made, l, rest, some), r1), ends_all(rest, tl(gl), made, rn, p, t, m, lag, hold_rest(made, l, rest, some), r2))

def lacks_go(c: Bool, +l: U.Lane, +rest: +List<U.Lane>, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +g: Nat, +e: {U.has(l) == c : Bool}, +no: {(U.has(l) && U.stocked(rest)) == False{} : Bool},
  +one: Mid(rn, p, t, m, g, l), more: @+e:{U.stocked(rest) == False{} : Bool} -> Short(rn, p, t, m)) -> Short(rn, p, t, m):
  match c:
    case False{}:
      lacks(l, rn, p, t, m, g, e, one)
    case True{}:
      more((%e : {(_ && U.stocked(rest)) == False{} : Bool}; no))

def lacks_some(ls: +List<U.Lane>, +gl: +List<Nat>, +rn: Nat, +p: Nat, +t: Nat, +m: Nat, +no: {U.stocked(ls) == False{} : Bool}, +r: Mids(ls, gl, rn, p, t, m)) -> Short(rn, p, t, m):
  match ls:
    case Nil{}:
      Empty.absurd(Short(rn, p, t, m), A.true_false(no))
    case Con{+l, +rest}:
      (+r1, +r2) = r
      lacks_go(U.has(l), l, rest, rn, p, t, m, hd(gl), {==}, no, r1, +e => lacks_some(rest, tl(gl), rn, p, t, m, e, r2))

# ---- The factory ----

# gone: the units that have left. One more is finished while a unit moves out.
def finished(+time: Nat, +phase: Nat, +gone: Nat) -> Nat:
  Nat.add(M.ones(Nat.is_le(time, phase)), gone)

# In 1 / (1 + p) of a unit: behind by at most two units, a tick, and the work on the unit in hand.
def Slow(+rn: Nat, +p: Nat, +t: Nat, +gone: Nat, +phase: Nat) -> Data:
  Le(Nat.mul(rn, t), Nat.add(Nat.add(Nat.add(Nat.mul(1n+p, gone), Nat.mul(rn, phase)), Nat.mul(2n, 1n+p)), rn))

def Inv(+rn: Nat, +p: Nat, +time: Nat, +t: Nat, +gone: Nat, +gl: +List<Nat>, x: U.Print) -> Data:
  match x:
    case U.Print{+phase, ls}:
      M.Both(Le(Nat.add(1n, phase), Nat.add(18n, time)), M.Both(Slow(rn, p, t, gone, phase), Rests(ls, gl, rn, p, t, finished(time, phase, gone))))

def more_gone(+d: Nat, +old: Bool, +gone: Nat) -> Le(Nat.mul(d, gone), Nat.mul(d, Nat.add(M.ones(old), gone))):
  A.mul_le_mul_l(d, gone, Nat.add(M.ones(old), gone), A.le_add_l(M.ones(old), gone))

def lag_sum(+x: Nat, +y: Nat, +y2: Nat, +w: Nat, +w2: Nat, +d: Nat, +rn: Nat, +s: Le(x, Nat.add(Nat.add(Nat.add(y, w), Nat.mul(2n, d)), rn)), +a: Le(w, w2), +b: Le(w2, d), +c: Le(y, y2)) ->
    Le(x, Nat.add(Nat.add(y2, Nat.mul(3n, d)), rn)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Times{3n, T.V{2n}}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Times{2n, T.V{2n}}}, T.V{3n}}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.V{2n}}, T.Claim{T.V{4n}, T.V{1n}}], [x, y2, d, rn, y, w, w2], (s, (a, (b, (c, Unit{})))), {==})

# The work on one unit is worth no more than the unit.
def slow_lag(+rn: Nat, +p: Nat, +time: Nat, +t: Nat, +gone: Nat, +phase: Nat, +m: Nat, +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p),
  +low: Le(Nat.add(1n, phase), Nat.add(18n, time)), +s: Slow(rn, p, t, gone, phase), +le: Le(Nat.mul(1n+p, gone), Nat.mul(1n+p, m))) -> Lag(rn, p, t, m):
  +w = {A.mul_le_mul_l(rn, phase, Nat.add(18n, time), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [phase, Nat.add(18n, time)], (low, Unit{}), {==})) :
    Le(Nat.mul(rn, phase), Nat.mul(rn, Nat.add(18n, time)))}
  lag_sum(Nat.mul(rn, t), Nat.mul(1n+p, gone), Nat.mul(1n+p, m), Nat.mul(rn, phase), Nat.mul(rn, Nat.add(18n, time)), 1n+p, rn, s, w, reach, le)

# One tick of the factory, by what it does. ls: the inlets in the middle of the tick.
def Turned(+rn: Nat, +p: Nat, +time: Nat, +t: Nat, +gone: Nat, +gl: +List<Nat>, +works: Bool, +leaves: Bool, +made: Bool, +phase: Nat, +ls: +List<U.Lane>) -> Data:
  Inv(rn, p, time, 1n+t, Nat.add(M.ones(leaves), gone), gl, U.Print{U.turned(works, leaves, phase), U.end_all(ls, made)})

def same_sum(+x: Nat, +y: Nat, +w: Nat, +d: Nat, +rn: Nat, +h: Le(x, Nat.add(y, Nat.mul(2n, d)))) -> Le(Nat.add(rn, x), Nat.add(Nat.add(Nat.add(y, w), Nat.mul(2n, d)), rn)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Times{2n, T.V{4n}}}, T.V{0n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.Times{2n, T.V{4n}}}}], [rn, x, y, w, d], (h, Unit{}), {==})

def next_sum(+x: Nat, +y: Nat, +w: Nat, +d: Nat, +rn: Nat, +h: Le(x, Nat.add(Nat.add(Nat.add(y, w), Nat.mul(2n, d)), rn))) -> Le(Nat.add(rn, x), Nat.add(Nat.add(Nat.add(y, Nat.add(rn, w)), Nat.mul(2n, d)), rn)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}, T.Times{2n, T.V{4n}}}, T.V{0n}}}, [T.Claim{T.V{1n}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Times{2n, T.V{4n}}}, T.V{0n}}}], [rn, x, y, w, d], (h, Unit{}), {==})

def left_sum(+x: Nat, +y: Nat, +w: Nat, +z: Nat, +d: Nat, +rn: Nat, +h: Le(x, Nat.add(Nat.add(Nat.add(y, w), Nat.mul(2n, d)), rn)), +g: Le(Nat.add(rn, w), d)) -> Le(Nat.add(rn, x), Nat.add(Nat.add(Nat.add(Nat.add(d, y), z), Nat.mul(2n, d)), rn)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.Times{2n, T.V{2n}}}, T.V{0n}}}, [T.Claim{T.V{1n}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{5n}}, T.Times{2n, T.V{2n}}}, T.V{0n}}}, T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.V{2n}}], [rn, x, d, y, z, w], (h, (g, Unit{})), {==})

def no_left(a: Bool, b: Bool, e: {(a || b) == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(e))
    case False{}:
      {==}

def no_right(a: Bool, b: Bool, e: {(a || b) == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.true_false(e))
    case False{}:
      e

def above(+n: Nat) -> {Nat.is_le(1n+n, n) == False{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      above(k)

def not_yet(time: Nat, +some: Le(1n, time)) -> {Nat.is_le(time, 0n) == False{} : Bool}:
  match time:
    case 0n:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(some))
    case 1n+k:
      {==}

# phase + 1 isn't time, so both are on the same side of it.
def same_side(time: Nat, +phase: Nat, +no: {Nat.is_eq(1n+phase, time) == False{} : Bool}) -> {Nat.is_le(time, phase) == Nat.is_le(time, 1n+phase) : Bool}:
  match time phase:
    case 0n _:
      A.zero_le(phase)
    case 1n 0n:
      Empty.absurd({False{} == True{} : Bool}, A.true_false(no))
    case 2n+b 0n:
      {==}
    case 1n+a 1n+b:
      same_side(a, b, no)

def next_low(+a: Nat, +b: Nat, +le: Le(a, b), +no: {Nat.is_eq(a, b) == False{} : Bool}) -> Le(1n+a, b):
  match a b:
    case 0n 0n:
      Empty.absurd(Le(1n, 0n), A.true_false(no))
    case 0n 1n+k:
      A.zero_le(k)
    case 1n+j 0n:
      le
    case 1n+j 1n+k:
      next_low(j, k, le, no)

def slow_same(+rn: Nat, +p: Nat, +t: Nat, +gone: Nat, +phase: Nat, +h: Short(rn, p, t, gone)) -> Slow(rn, p, 1n+t, gone, phase):
  %Equal.sym(Nat, Nat.mul(rn, 1n+t), Nat.add(rn, Nat.mul(rn, t)), A.mul_succ(rn, t)) :
    Le(_, Nat.add(Nat.add(Nat.add(Nat.mul(1n+p, gone), Nat.mul(rn, phase)), Nat.mul(2n, 1n+p)), rn))
  same_sum(Nat.mul(rn, t), Nat.mul(1n+p, gone), Nat.mul(rn, phase), 1n+p, rn, h)

def slow_next(+rn: Nat, +p: Nat, +t: Nat, +gone: Nat, +phase: Nat, +h: Slow(rn, p, t, gone, phase)) -> Slow(rn, p, 1n+t, gone, 1n+phase):
  %Equal.sym(Nat, Nat.mul(rn, 1n+t), Nat.add(rn, Nat.mul(rn, t)), A.mul_succ(rn, t)) :
    Le(_, Nat.add(Nat.add(Nat.add(Nat.mul(1n+p, gone), Nat.mul(rn, 1n+phase)), Nat.mul(2n, 1n+p)), rn))
  %Equal.sym(Nat, Nat.mul(rn, 1n+phase), Nat.add(rn, Nat.mul(rn, phase)), A.mul_succ(rn, phase)) :
    Le(Nat.add(rn, Nat.mul(rn, t)), Nat.add(Nat.add(Nat.add(Nat.mul(1n+p, gone), _), Nat.mul(2n, 1n+p)), rn))
  next_sum(Nat.mul(rn, t), Nat.mul(1n+p, gone), Nat.mul(rn, phase), 1n+p, rn, h)

def slow_left(+rn: Nat, +p: Nat, +time: Nat, +t: Nat, +gone: Nat, +phase: Nat, +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p), +h: Slow(rn, p, t, gone, phase),
  +e: {1n+phase == Nat.add(18n, time) : Nat}) -> Slow(rn, p, 1n+t, 1n+gone, 0n):
  +w = {(%A.mul_succ(rn, phase) : Le(_, 1n+p)
      %Equal.sym(Nat, 1n+phase, Nat.add(18n, time), e) : Le(Nat.mul(rn, _), 1n+p)
      reach) : Le(Nat.add(rn, Nat.mul(rn, phase)), 1n+p)}
  %Equal.sym(Nat, Nat.mul(rn, 1n+t), Nat.add(rn, Nat.mul(rn, t)), A.mul_succ(rn, t)) :
    Le(_, Nat.add(Nat.add(Nat.add(Nat.mul(1n+p, 1n+gone), Nat.mul(rn, 0n)), Nat.mul(2n, 1n+p)), rn))
  %Equal.sym(Nat, Nat.mul(1n+p, 1n+gone), Nat.add(1n+p, Nat.mul(1n+p, gone)), A.mul_succ(1n+p, gone)) :
    Le(Nat.add(rn, Nat.mul(rn, t)), Nat.add(Nat.add(Nat.add(_, Nat.mul(rn, 0n)), Nat.mul(2n, 1n+p)), rn))
  left_sum(Nat.mul(rn, t), Nat.mul(1n+p, gone), Nat.mul(rn, phase), Nat.mul(rn, 0n), 1n+p, rn, h, w)

# Nothing to do: an item is missing.
def turn_starved(+rn: Nat, +p: Nat, +time: Nat, +t: Nat, +gone: Nat, +gl: +List<Nat>, +phase: Nat, +ls: +List<U.Lane>, +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p),
  +low: Le(Nat.add(1n, phase), Nat.add(18n, time)), +s: Slow(rn, p, t, gone, phase), +mid: Mids(ls, gl, rn, p, t, finished(time, phase, gone)),
  +no: {(Nat.is_le(time, phase) || U.stocked(ls)) == False{} : Bool}) -> Turned(rn, p, time, t, gone, gl, False{}, False{}, False{}, phase, ls):
  +new = {no_left(Nat.is_le(time, phase), U.stocked(ls), no) : {Nat.is_le(time, phase) == False{} : Bool}}
  +sh = {(%new : Short(rn, p, t, Nat.add(M.ones(_), gone)); lacks_some(ls, gl, rn, p, t, finished(time, phase, gone), no_right(Nat.is_le(time, phase), U.stocked(ls), no), mid)) : Short(rn, p, t, gone)}
  (low, (slow_same(rn, p, t, gone, phase, sh),
    ends_all(ls, gl, False{}, rn, p, t, finished(time, phase, gone), slow_lag(rn, p, time, t, gone, phase, finished(time, phase, gone), reach, low, s, more_gone(1n+p, Nat.is_le(time, phase), gone)), Unit{}, mid)))

# It works on, and no unit is ready or leaves in this tick.
def turn_on(+rn: Nat, +p: Nat, +time: Nat, +t: Nat, +gone: Nat, +gl: +List<Nat>, +phase: Nat, +ls: +List<U.Lane>, +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p),
  +low: Le(Nat.add(1n, phase), Nat.add(18n, time)), +s: Slow(rn, p, t, gone, phase), +mid: Mids(ls, gl, rn, p, t, finished(time, phase, gone)),
  +nm: {Nat.is_eq(1n+phase, time) == False{} : Bool}, +nl: {Nat.is_eq(1n+phase, Nat.add(18n, time)) == False{} : Bool}) -> Turned(rn, p, time, t, gone, gl, True{}, False{}, False{}, phase, ls):
  (next_low(1n+phase, Nat.add(18n, time), low, nl), (slow_next(rn, p, t, gone, phase, s),
    (%same_side(time, phase, nm) : Rests(U.end_all(ls, False{}), gl, rn, p, 1n+t, Nat.add(M.ones(_), gone))
     ends_all(ls, gl, False{}, rn, p, t, finished(time, phase, gone), slow_lag(rn, p, time, t, gone, phase, finished(time, phase, gone), reach, low, s, more_gone(1n+p, Nat.is_le(time, phase), gone)), Unit{}, mid))))

# The unit is ready: its items are taken.
def turn_made(+rn: Nat, +p: Nat, +time: Nat, +t: Nat, +gone: Nat, +gl: +List<Nat>, +phase: Nat, +ls: +List<U.Lane>, +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p),
  +low: Le(Nat.add(1n, phase), Nat.add(18n, time)), +s: Slow(rn, p, t, gone, phase), +mid: Mids(ls, gl, rn, p, t, finished(time, phase, gone)),
  +e: {1n+phase == time : Nat}, +yes: M.Yes(Nat.is_le(time, phase) || U.stocked(ls))) -> Turned(rn, p, time, t, gone, gl, True{}, False{}, True{}, phase, ls):
  +new = {(%e : {Nat.is_le(_, phase) == False{} : Bool}; above(phase)) : {Nat.is_le(time, phase) == False{} : Bool}}
  +mid2 = {(%new : Mids(ls, gl, rn, p, t, Nat.add(M.ones(_), gone)); mid) : Mids(ls, gl, rn, p, t, gone)}
  +full = {(%new : M.Yes(_ || U.stocked(ls)); yes) : M.Yes(U.stocked(ls))}
  +le = {(%e : M.Yes(Nat.is_le(_, 1n+phase)); A.le_refl(1n+phase)) : M.Yes(Nat.is_le(time, 1n+phase))}
  ((%e : Le(Nat.add(2n, phase), Nat.add(18n, _)); T.lin(T.Claim{T.Plus{T.K{2n}, T.V{0n}}, T.Plus{T.K{18n}, T.Plus{T.K{1n}, T.V{0n}}}}, [], [phase], Unit{}, {==})), (slow_next(rn, p, t, gone, phase, s),
    (%Equal.sym(Bool, Nat.is_le(time, 1n+phase), True{}, le) : Rests(U.end_all(ls, True{}), gl, rn, p, 1n+t, Nat.add(M.ones(_), gone))
     ends_all(ls, gl, True{}, rn, p, t, gone, slow_lag(rn, p, time, t, gone, phase, 1n+gone, reach, low, s, more_gone(1n+p, True{}, gone)), full, mid2))))

# The unit leaves.
def turn_left(+rn: Nat, +p: Nat, +time: Nat, +t: Nat, +gone: Nat, +gl: +List<Nat>, +phase: Nat, +ls: +List<U.Lane>, +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p),
  +some: Le(1n, time), +low: Le(Nat.add(1n, phase), Nat.add(18n, time)), +s: Slow(rn, p, t, gone, phase), +mid: Mids(ls, gl, rn, p, t, finished(time, phase, gone)),
  +e: {1n+phase == Nat.add(18n, time) : Nat}) -> Turned(rn, p, time, t, gone, gl, True{}, True{}, False{}, phase, ls):
  +le = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{18n}, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}], [time, phase], (A.le_of_eq(Nat.add(18n, time), 1n+phase, Equal.sym(Nat, 1n+phase, Nat.add(18n, time), e)), Unit{}), {==}) : Le(time, phase)}
  +mid2 = {(%le : Mids(ls, gl, rn, p, t, Nat.add(M.ones(_), gone)); mid) : Mids(ls, gl, rn, p, t, 1n+gone)}
  +none = {not_yet(time, some) : {Nat.is_le(time, 0n) == False{} : Bool}}
  (T.lin(T.Claim{T.K{1n}, T.Plus{T.K{18n}, T.V{0n}}}, [], [time], Unit{}, {==}), (slow_left(rn, p, time, t, gone, phase, reach, s, e),
    (%Equal.sym(Bool, Nat.is_le(time, 0n), False{}, none) : Rests(U.end_all(ls, False{}), gl, rn, p, 1n+t, Nat.add(M.ones(_), 1n+gone))
     ends_all(ls, gl, False{}, rn, p, t, 1n+gone, slow_lag(rn, p, time, t, gone, phase, 1n+gone, reach, low, s, more_gone(1n+p, True{}, gone)), Unit{}, mid2))))

def turn(works: Bool, made: Bool, leaves: Bool, +rn: Nat, +p: Nat, +time: Nat, +t: Nat, +gone: Nat, +gl: +List<Nat>, +phase: Nat, +ls: +List<U.Lane>,
  +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p), +some: Le(1n, time), +low: Le(Nat.add(1n, phase), Nat.add(18n, time)), +s: Slow(rn, p, t, gone, phase),
  +mid: Mids(ls, gl, rn, p, t, finished(time, phase, gone)), +ew: {(Nat.is_le(time, phase) || U.stocked(ls)) == works : Bool},
  +em: {Nat.is_eq(1n+phase, time) == made : Bool}, +el: {Nat.is_eq(1n+phase, Nat.add(18n, time)) == leaves : Bool}) ->
    Turned(rn, p, time, t, gone, gl, works, works && leaves, works && made, phase, ls):
  match works made leaves:
    case False{} _ _:
      turn_starved(rn, p, time, t, gone, gl, phase, ls, reach, low, s, mid, ew)
    case True{} True{} True{}:
      Empty.absurd(Turned(rn, p, time, t, gone, gl, True{}, True{}, True{}, phase, ls), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{18n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{0n}}}], [phase, time], (A.le_of_eq(1n+phase, time, A.eq_of_is_eq(1n+phase, time, em)), (A.le_of_eq(Nat.add(18n, time), 1n+phase, Equal.sym(Nat, 1n+phase, Nat.add(18n, time), A.eq_of_is_eq(1n+phase, Nat.add(18n, time), el))), Unit{})), {==})))
    case True{} True{} False{}:
      turn_made(rn, p, time, t, gone, gl, phase, ls, reach, low, s, mid, A.eq_of_is_eq(1n+phase, time, em), ew)
    case True{} False{} True{}:
      turn_left(rn, p, time, t, gone, gl, phase, ls, reach, some, low, s, mid, A.eq_of_is_eq(1n+phase, Nat.add(18n, time), el))
    case True{} False{} False{}:
      turn_on(rn, p, time, t, gone, gl, phase, ls, reach, low, s, mid, em, el)

# ---- Any number of ticks ----

# No inlet ever owes a whole item.
def Fed(w: +List<S.Haul>, +gl: +List<Nat>, x: U.Print, +rn: Nat, +p: Nat, +time: Nat) -> Data:
  match w x:
    case Nil{} _:
      Unit
    case Con{+h, rest} U.Print{+phase, +ls}:
      M.Both(Small(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p),
        Fed(rest, nexts(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p), U.step(time, h, U.Print{phase, ls}), rn, p, time))

def tick(+rn: Nat, +p: Nat, +time: Nat, +t: Nat, +gone: Nat, +gl: +List<Nat>, +h: S.Haul, +phase: Nat, +ls: +List<U.Lane>,
  +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p), +some: Le(1n, time), +i: Inv(rn, p, time, t, gone, gl, U.Print{phase, ls}),
  +o: Small(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p)) ->
    Inv(rn, p, time, 1n+t, Nat.add(U.out(time, h, U.Print{phase, ls}), gone), nexts(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p), U.step(time, h, U.Print{phase, ls})):
  (+low, r1) = i
  (+s, +rests) = r1
  turn(U.works(time, phase, U.begin_all(ls, S.brings_of(h))), Nat.is_eq(1n+phase, time), Nat.is_eq(1n+phase, Nat.add(18n, time)), rn, p, time, t, gone,
    nexts(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p), phase, U.begin_all(ls, S.brings_of(h)), reach, some, low, s,
    begins_all(ls, S.brings_of(h), gl, rn, p, t, finished(time, phase, gone),
      slow_lag(rn, p, time, t, gone, phase, finished(time, phase, gone), reach, low, s, more_gone(1n+p, Nat.is_le(time, phase), gone)), rests, o),
    {==}, {==}, {==})

def swap_gone(+a: Nat, +b: Nat, +c: Nat) -> {Nat.add(a, Nat.add(b, c)) == Nat.add(Nat.add(b, a), c) : Nat}:
  Equal.trans(Nat, Nat.add(a, Nat.add(b, c)), Nat.add(b, Nat.add(a, c)), Nat.add(Nat.add(b, a), c), A.add_left_comm(a, b, c),
    Equal.sym(Nat, Nat.add(Nat.add(b, a), c), Nat.add(b, Nat.add(a, c)), A.add_assoc(b, a, c)))

# Never more than three units and a tick behind.
def behind(w: +List<S.Haul>, +rn: Nat, +p: Nat, +time: Nat, +t: Nat, +gone: Nat, +gl: +List<Nat>, +x: U.Print,
  +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p), +some: Le(1n, time), +i: Inv(rn, p, time, t, gone, gl, x), +f: Fed(w, gl, x, rn, p, time)) ->
    Lag(rn, p, Nat.add(S.ticks(w), t), Nat.add(U.left(w, time, x), gone)):
  match w x:
    case Nil{} U.Print{+phase, ls}:
      (+low, r1) = i
      (+s, rests) = r1
      slow_lag(rn, p, time, t, gone, phase, gone, reach, low, s, A.le_refl(Nat.mul(1n+p, gone)))
    case Con{+h, +rest} U.Print{+phase, +ls}:
      (+o, +more) = f
      %A.add_succ(S.ticks(rest), t) : Lag(rn, p, _, Nat.add(Nat.add(U.out(time, h, U.Print{phase, ls}), U.left(rest, time, U.step(time, h, U.Print{phase, ls}))), gone))
      %swap_gone(U.left(rest, time, U.step(time, h, U.Print{phase, ls})), U.out(time, h, U.Print{phase, ls}), gone) : Lag(rn, p, Nat.add(S.ticks(rest), 1n+t), _)
      behind(rest, rn, p, time, 1n+t, Nat.add(U.out(time, h, U.Print{phase, ls}), gone), nexts(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p),
        U.step(time, h, U.Print{phase, ls}), reach, some, tick(rn, p, time, t, gone, gl, h, phase, ls, reach, some, i, o), more)
