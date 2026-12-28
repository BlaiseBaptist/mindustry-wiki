import Base
import ../Objective.bend as O
import ./Arith.bend as A
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Every.bend as E
import ./Finite.bend as F
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Table.bend as Table
import ./Timing.bend as T


# From one working answer to the best of all designs. Every.bend finds the best
# design of a finite class; here every rival that isn't already beaten gets a
# home in such a class: a design with the same area and cost that works too.
# What stays open is one decision, Keeps_test: whether a legal design of the
# class keeps delivering at every supply it may be offered.

# ---- Rates: one inlet of an item brings what the full ones leave over ----
# Of the inlets of an item all but one bring 30 a second (P10). With k others
# the last one has to bring u - 30 k, and that is all it needs.

def whole(u: Rate.Rate) -> Rate.Rate:
  match u:
    case Rate.Rate{a, +p}:
      Rate.Rate{Nat.mul(30n, 1n+p), p}

def left_over(u: Rate.Rate, +k: Nat) -> Rate.Rate:
  match u:
    case Rate.Rate{a, +p}:
      Rate.Rate{Nat.sub(a, Nat.mul(Nat.mul(k, 30n), 1n+p)), p}

def tone(full: Bool, +u: Rate.Rate, +k: Nat) -> Rate.Rate:
  match full:
    case True{}:
      whole(u)
    case False{}:
      left_over(u, k)

def whole_low(u: Rate.Rate) -> Rate.Le(whole(u), E.thirty()):
  match u:
    case Rate.Rate{a, +p}:
      A.le_of_eq(Nat.mul(Nat.mul(30n, 1n+p), 1n), Nat.mul(30n, 1n+p), A.mul_one(Nat.mul(30n, 1n+p)))

def whole_high(u: Rate.Rate) -> Rate.Le(E.thirty(), whole(u)):
  match u:
    case Rate.Rate{a, +p}:
      A.le_of_eq(Nat.mul(30n, 1n+p), Nat.mul(Nat.mul(30n, 1n+p), 1n), Equal.sym(Nat, Nat.mul(Nat.mul(30n, 1n+p), 1n), Nat.mul(30n, 1n+p), A.mul_one(Nat.mul(30n, 1n+p))))

def sub_pad_go(+a: Nat, +x: Nat, o: M.Yes(Nat.is_le(a, x)) | M.Yes(Nat.is_lt(x, a))) -> M.Yes(Nat.is_le(a, Nat.add(Nat.sub(a, x), x))):
  match o:
    case Inl{+le}:
      A.le_trans(a, x, Nat.add(Nat.sub(a, x), x), le, A.le_add_l(Nat.sub(a, x), x))
    case Inr{+lt}:
      A.le_of_eq(a, Nat.add(Nat.sub(a, x), x), Equal.trans(Nat, a, Nat.add(x, Nat.sub(a, x)), Nat.add(Nat.sub(a, x), x),
        Equal.sym(Nat, Nat.add(x, Nat.sub(a, x)), a, A.add_sub_of_le(x, a, A.lt_le(x, a, lt))), A.add_comm(x, Nat.sub(a, x))))

def sub_pad(+a: Nat, +x: Nat) -> M.Yes(Nat.is_le(a, Nat.add(Nat.sub(a, x), x))):
  sub_pad_go(a, x, A.le_or_gt(a, x))

# u - 30 k and 30 k make u.
def rest_makes(u: Rate.Rate, +k: Nat) -> Rate.Le(u, Rate.add(left_over(u, k), Rate.scale(k, E.thirty()))):
  match u:
    case Rate.Rate{+a, +p}:
      +x = Nat.mul(Nat.mul(k, 30n), 1n+p)
      %Equal.sym(Nat, Nat.mul(p, 1n), p, A.mul_one(p)) :
        M.Yes(Nat.is_le(Nat.mul(a, 1n+_), Nat.mul(Nat.add(Nat.mul(Nat.sub(a, x), 1n), x), 1n+p)))
      A.mul_le_mul_r(a, Nat.add(Nat.mul(Nat.sub(a, x), 1n), x), 1n+p,
        (%Equal.sym(Nat, Nat.mul(Nat.sub(a, x), 1n), Nat.sub(a, x), A.mul_one(Nat.sub(a, x))) : M.Yes(Nat.is_le(a, Nat.add(_, x)))
         sub_pad(a, x)))

def rest_covers(+u: Rate.Rate, +k: Nat, +r: Rate.Rate, +o: Rate.Rate, +low: Rate.Le(Rate.scale(k, E.thirty()), o), +le: Rate.Le(left_over(u, k), r)) ->
    Rate.Le(u, Rate.add(r, o)):
  Rate.trans(u, Rate.add(left_over(u, k), Rate.scale(k, E.thirty())), Rate.add(r, o), rest_makes(u, k),
    Rate.add_mono(left_over(u, k), r, Rate.scale(k, E.thirty()), o, le, low))

def sub_none(a: Nat, x: Nat, e: M.Yes(Nat.is_le(a, x))) -> {Nat.sub(a, x) == 0n : Nat}:
  match a x:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      {==}
    case 1n+b 0n:
      Empty.absurd({1n+b == 0n : Nat}, M.clash(e))
    case 1n+b 1n+y:
      sub_none(b, y, e)

# If r and k full inlets make u, r alone makes the rest.

def swap_right(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(Nat.mul(a, b), c) == Nat.mul(Nat.mul(a, c), b) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), A.mul_assoc(a, b, c)) : {_ == Nat.mul(Nat.mul(a, c), b) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(a, c), b), Nat.mul(a, Nat.mul(c, b)), A.mul_assoc(a, c, b)) : {Nat.mul(a, Nat.mul(b, c)) == _ : Nat}
  Equal.cong(Nat, Nat, n => Nat.mul(a, n), Nat.mul(b, c), Nat.mul(c, b), A.mul_comm(b, c))

# (a - x) q <= m if a q <= m + x q
def sub_times_go(+a: Nat, +x: Nat, +q: Nat, +m: Nat, +e: M.Yes(Nat.is_le(Nat.mul(a, q), Nat.add(Nat.mul(x, q), m))),
  o: M.Yes(Nat.is_le(a, x)) | M.Yes(Nat.is_lt(x, a))) -> M.Yes(Nat.is_le(Nat.mul(Nat.sub(a, x), q), m)):
  match o:
    case Inl{+le}:
      %Equal.sym(Nat, Nat.sub(a, x), 0n, sub_none(a, x, le)) : M.Yes(Nat.is_le(Nat.mul(_, q), m))
      A.zero_le(m)
    case Inr{+lt}:
      +d = Nat.sub(a, x)
      Rate.le_add_cancel(Nat.mul(x, q), Nat.mul(d, q), m,
        (%A.add_mul(x, d, q) : M.Yes(Nat.is_le(_, Nat.add(Nat.mul(x, q), m)))
         %Equal.sym(Nat, Nat.add(x, d), a, A.add_sub_of_le(x, a, A.lt_le(x, a, lt))) : M.Yes(Nat.is_le(Nat.mul(_, q), Nat.add(Nat.mul(x, q), m)))
         e))

def rest_below_at(u: Rate.Rate, +k: Nat, r: Rate.Rate, +e: Rate.Le(u, Rate.add(r, Rate.scale(k, E.thirty())))) -> Rate.Le(left_over(u, k), r):
  match u r:
    case Rate.Rate{+a, +p} Rate.Rate{+m, +q}:
      +K = Nat.mul(k, 30n)
      +x = Nat.mul(K, 1n+p)
      sub_times_go(a, x, 1n+q, Nat.mul(m, 1n+p),
        (%Equal.sym(Nat, Nat.mul(x, 1n+q), Nat.mul(Nat.mul(K, 1n+q), 1n+p), swap_right(K, 1n+p, 1n+q)) :
           M.Yes(Nat.is_le(Nat.mul(a, 1n+q), Nat.add(_, Nat.mul(m, 1n+p))))
         %A.add_mul(Nat.mul(K, 1n+q), m, 1n+p) : M.Yes(Nat.is_le(Nat.mul(a, 1n+q), _))
         %A.add_comm(m, Nat.mul(K, 1n+q)) : M.Yes(Nat.is_le(Nat.mul(a, 1n+q), Nat.mul(_, 1n+p)))
         %A.mul_one(m) : M.Yes(Nat.is_le(Nat.mul(a, 1n+q), Nat.mul(Nat.add(_, Nat.mul(K, 1n+q)), 1n+p)))
         %A.mul_one(q) : M.Yes(Nat.is_le(Nat.mul(a, 1n+_), Nat.mul(Nat.add(Nat.mul(m, 1n), Nat.mul(K, 1n+q)), 1n+p)))
         e), A.le_or_gt(a, x))

def rest_below(+u: Rate.Rate, +k: Nat, +r: Rate.Rate, +o: Rate.Rate, +high: Rate.Le(o, Rate.scale(k, E.thirty())), +e: Rate.Le(u, Rate.add(r, o))) ->
    Rate.Le(left_over(u, k), r):
  rest_below_at(u, k, r, Rate.trans(u, Rate.add(r, o), Rate.add(r, Rate.scale(k, E.thirty())), e,
    Rate.add_mono(r, r, o, Rate.scale(k, E.thirty()), Rate.refl(r), high)))

def sub_from_none(c: Nat) -> {Nat.sub(0n, c) == 0n : Nat}:
  match c:
    case 0n:
      {==}
    case 1n+d:
      {==}

def sub_sub(a: Nat, b: Nat, +c: Nat) -> {Nat.sub(Nat.sub(a, b), c) == Nat.sub(a, Nat.add(b, c)) : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      sub_from_none(c)
    case 1n+x 0n:
      {==}
    case 1n+x 1n+y:
      sub_sub(x, y, c)

def left_twice(u: Rate.Rate, +k: Nat) -> {left_over(left_over(u, 1n), k) == left_over(u, 1n+k) : Rate.Rate}:
  match u:
    case Rate.Rate{+a, +p}:
      %Equal.sym(Nat, Nat.sub(Nat.sub(a, Nat.mul(30n, 1n+p)), Nat.mul(Nat.mul(k, 30n), 1n+p)), Nat.sub(a, Nat.add(Nat.mul(30n, 1n+p), Nat.mul(Nat.mul(k, 30n), 1n+p))),
          sub_sub(a, Nat.mul(30n, 1n+p), Nat.mul(Nat.mul(k, 30n), 1n+p))) : {Rate.Rate{_, p} == left_over(Rate.Rate{a, p}, 1n+k) : Rate.Rate}
      %A.add_mul(30n, Nat.mul(k, 30n), 1n+p) : {Rate.Rate{Nat.sub(a, _), p} == left_over(Rate.Rate{a, p}, 1n+k) : Rate.Rate}
      {==}

# ---- The inlets with those rates ----

def spare(item: M.Item, kc: Nat, ks: Nat) -> Nat:
  match item:
    case M.Coal{}:
      kc
    case o:
      ks

# q: one copy's share. kc, ks: how many other coal and sand inlets each has.
def new_of(+item: M.Item, rate: Rate.Rate, +q: Rate.Request, +kc: Nat, +ks: Nat) -> Rate.Rate:
  tone(L.full(rate), L.use(q, item), spare(item, kc, ks))

def toned(ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat) -> +List<P.Inlet>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{P.Inlet{x, y, from, +item, rate}, rest}:
      P.Inlet{x, y, from, item, new_of(item, rate, q, kc, ks)} <> toned(rest, q, kc, ks)

def topped(ins: +List<P.Inlet>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      Rate.is_le(rate, E.thirty()) && topped(rest)

def real(ins: +List<P.Inlet>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      B.is_input(item) && real(rest)

def lowers(ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{x, y, from, +item, +rate}, rest}:
      Rate.is_le(new_of(item, rate, q, kc, ks), rate) && lowers(rest, q, kc, ks)

def carried(ins: +List<P.Inlet>, +tiles: +List<B.Tile>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{+x, +y, from, item, rate}, rest}:
      L.takes(B.find(tiles, 0n, x, y), rate) && carried(rest, tiles)

def none_of(ins: +List<P.Inlet>, +i: M.Item) -> Bool:
  Nat.is_le(L.slack(ins, i), 0n)

def scale_next(+k: Nat, +r: Rate.Rate, +t: Rate.Rate, +a: Rate.Le(E.thirty(), r), +b: Rate.Le(Rate.scale(k, E.thirty()), t)) ->
    Rate.Le(Rate.scale(1n+k, E.thirty()), Rate.add(r, t)):
  Rate.trans(Rate.scale(1n+k, E.thirty()), Rate.add(E.thirty(), Rate.scale(k, E.thirty())), Rate.add(r, t),
    (%Equal.sym(Nat, Nat.mul(Nat.mul(k, 30n), 1n), Nat.mul(k, 30n), A.mul_one(Nat.mul(k, 30n))) :
       M.Yes(Nat.is_le(Nat.mul(30n+Nat.mul(k, 30n), 1n), Nat.mul(30n+_, 1n)))
     A.le_refl(Nat.mul(30n+Nat.mul(k, 30n), 1n))),
    Rate.add_mono(E.thirty(), r, Rate.scale(k, E.thirty()), t, a, b))

def scale_last(+k: Nat, +r: Rate.Rate, +t: Rate.Rate, +a: Rate.Le(r, E.thirty()), +b: Rate.Le(t, Rate.scale(k, E.thirty()))) ->
    Rate.Le(Rate.add(r, t), Rate.scale(1n+k, E.thirty())):
  Rate.trans(Rate.add(r, t), Rate.add(E.thirty(), Rate.scale(k, E.thirty())), Rate.scale(1n+k, E.thirty()),
    Rate.add_mono(r, E.thirty(), t, Rate.scale(k, E.thirty()), a, b),
    (%Equal.sym(Nat, Nat.mul(Nat.mul(k, 30n), 1n), Nat.mul(k, 30n), A.mul_one(Nat.mul(k, 30n))) :
       M.Yes(Nat.is_le(Nat.mul(30n+_, 1n), Nat.mul(30n+Nat.mul(k, 30n), 1n)))
     A.le_refl(Nat.mul(30n+Nat.mul(k, 30n), 1n))))

def low_go(same: Bool, full: Bool, +r: Rate.Rate, +ef: {L.full(r) == full : Bool}, +c: Nat, +t: Rate.Rate, +s: Nat,
  +z: M.Yes(Nat.is_le(Nat.add(M.ones(same && Bool.not(full)), s), 0n)), next: M.Yes(Nat.is_le(s, 0n)) -> Rate.Le(Rate.scale(c, E.thirty()), t)) ->
    Rate.Le(Rate.scale(Nat.add(M.ones(same), c), E.thirty()), P.counted(same, r, t)):
  match same full:
    case False{} f:
      next(z)
    case True{} True{}:
      scale_next(c, r, t, ef, next(z))
    case True{} False{}:
      Empty.absurd(Rate.Le(Rate.scale(1n+c, E.thirty()), Rate.add(r, t)), A.not_lt_zero(s, A.lt_of_succ_le(s, 0n, z)))

# Full inlets bring 30 each.
def many_low(xs: +List<P.Inlet>, +i: M.Item, +z: M.Yes(none_of(xs, i))) -> Rate.Le(Rate.scale(B.inlets_of(xs, i), E.thirty()), P.total(xs, i)):
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +rate}, +rest}:
      low_go(M.same_item(item, i), L.full(rate), rate, {==}, B.inlets_of(rest, i), P.total(rest, i), L.slack(rest, i), z, +h => many_low(rest, i, h))

def high_go(same: Bool, +r: Rate.Rate, +c: Nat, +t: Rate.Rate, +top: Rate.Le(r, E.thirty()), +next: Rate.Le(t, Rate.scale(c, E.thirty()))) ->
    Rate.Le(P.counted(same, r, t), Rate.scale(Nat.add(M.ones(same), c), E.thirty())):
  match same:
    case True{}:
      scale_last(c, r, t, top, next)
    case False{}:
      next

def many_high(xs: +List<P.Inlet>, +i: M.Item, +top: M.Yes(topped(xs))) -> Rate.Le(P.total(xs, i), Rate.scale(B.inlets_of(xs, i), E.thirty())):
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +rate}, +rest}:
      +a = Rate.is_le(rate, E.thirty())
      high_go(M.same_item(item, i), rate, B.inlets_of(rest, i), P.total(rest, i), M.left(a, topped(rest), top), many_high(rest, i, M.right(a, topped(rest), top)))

# The inlets of i that aren't full bring v or more.
def gap_one(same: Bool, full: Bool, +v: Rate.Rate, +r: Rate.Rate) -> Bool:
  Bool.not(same) || (full || Rate.is_le(v, r))

def gaps(xs: +List<P.Inlet>, +i: M.Item, +v: Rate.Rate) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{P.Inlet{x, y, from, item, +rate}, rest}:
      gap_one(M.same_item(item, i), L.full(rate), v, rate) && gaps(rest, i, v)

def full_gaps_go(same: Bool, full: Bool, -v: Rate.Rate, -r: Rate.Rate, +s: Nat, -g: Bool,
  +z: M.Yes(Nat.is_le(Nat.add(M.ones(same && Bool.not(full)), s), 0n)), next: M.Yes(Nat.is_le(s, 0n)) -> M.Yes(g)) ->
    M.Yes(gap_one(same, full, v, r) && g):
  match same full:
    case False{} f:
      next(z)
    case True{} True{}:
      next(z)
    case True{} False{}:
      Empty.absurd(M.Yes(gap_one(True{}, False{}, v, r) && g), A.not_lt_zero(s, A.lt_of_succ_le(s, 0n, z)))

def full_gaps(xs: +List<P.Inlet>, +i: M.Item, +v: Rate.Rate, +z: M.Yes(none_of(xs, i))) -> M.Yes(gaps(xs, i, v)):
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +rate}, +rest}:
      full_gaps_go(M.same_item(item, i), L.full(rate), v, rate, L.slack(rest, i), gaps(rest, i, v), z, +h => full_gaps(rest, i, v, h))

def no_gaps_go(same: Bool, -full: Bool, -v: Rate.Rate, -r: Rate.Rate, -n: Nat, -g: Bool,
  e: {Nat.add(M.ones(same), n) == 0n : Nat}, next: {n == 0n : Nat} -> M.Yes(g)) -> M.Yes(gap_one(same, full, v, r) && g):
  match same:
    case True{}:
      Empty.absurd(M.Yes(gap_one(True{}, full, v, r) && g), A.succ_zero(n, e))
    case False{}:
      next(e)

def no_gaps(xs: +List<P.Inlet>, +i: M.Item, +v: Rate.Rate, e: {B.inlets_of(xs, i) == 0n : Nat}) -> M.Yes(gaps(xs, i, v)):
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +rate}, +rest}:
      no_gaps_go(M.same_item(item, i), L.full(rate), v, rate, B.inlets_of(rest, i), gaps(rest, i, v), e, h => no_gaps(rest, i, v, h))

# Behind a full inlet the others have to make 30 less.
def behind_full(c: Nat, +xs: +List<P.Inlet>, +i: M.Item, +w: Rate.Rate, +e: {B.inlets_of(xs, i) == c : Nat},
  +h: M.Yes(gaps(xs, i, left_over(left_over(w, 1n), A.pred(c))))) -> M.Yes(gaps(xs, i, left_over(w, c))):
  match c:
    case 0n:
      no_gaps(xs, i, left_over(w, 0n), e)
    case 1n++k:
      %left_twice(w, k) : M.Yes(gaps(xs, i, _))
      h

def one_full(k: Rate.Rate) -> {Rate.scale(1n, E.thirty()) == E.thirty() : Rate.Rate}:
  {==}

def gaps_go(same: Bool, full: Bool, +w: Rate.Rate, +i: M.Item, +r: Rate.Rate, +xs: +List<P.Inlet>, +ef: {L.full(r) == full : Bool},
  +le: Rate.Le(w, P.counted(same, r, P.total(xs, i))), +s: M.Yes(Nat.is_le(Nat.add(M.ones(same && Bool.not(full)), L.slack(xs, i)), 1n)),
  +tr: Rate.Le(r, E.thirty()), +top: M.Yes(topped(xs)),
  next: @+w2:Rate.Rate -> Rate.Le(w2, P.total(xs, i)) -> M.Yes(Nat.is_le(L.slack(xs, i), 1n)) -> M.Yes(gaps(xs, i, left_over(w2, A.pred(B.inlets_of(xs, i)))))) ->
    M.Yes(gap_one(same, full, left_over(w, A.pred(Nat.add(M.ones(same), B.inlets_of(xs, i)))), r) &&
      gaps(xs, i, left_over(w, A.pred(Nat.add(M.ones(same), B.inlets_of(xs, i)))))):
  match same full:
    case False{} f:
      next(w, le, s)
    case True{} True{}:
      behind_full(B.inlets_of(xs, i), xs, i, w, {==}, next(left_over(w, 1n),
        rest_below(w, 1n, P.total(xs, i), r, tr,
          Rate.trans(w, Rate.add(r, P.total(xs, i)), Rate.add(P.total(xs, i), r), le,
            Rate.eq_le(Rate.add(r, P.total(xs, i)), Rate.add(P.total(xs, i), r), Rate.add_comm_eq(r, P.total(xs, i))))), s))
    case True{} False{}:
      +c = B.inlets_of(xs, i)
      M.joined(Rate.is_le(left_over(w, c), r), gaps(xs, i, left_over(w, c)), rest_below(w, c, r, P.total(xs, i), many_high(xs, i, top), le),
        full_gaps(xs, i, left_over(w, c), s))

# If the inlets make w, those that aren't full bring what the full ones leave.
def gaps_ok(xs: +List<P.Inlet>, +i: M.Item, +w: Rate.Rate, +le: Rate.Le(w, P.total(xs, i)), +s: M.Yes(Nat.is_le(L.slack(xs, i), 1n)), +top: M.Yes(topped(xs))) ->
    M.Yes(gaps(xs, i, left_over(w, A.pred(B.inlets_of(xs, i))))):
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +rate}, +rest}:
      +a = Rate.is_le(rate, E.thirty())
      gaps_go(M.same_item(item, i), L.full(rate), w, i, rate, rest, {==}, le, s, M.left(a, topped(rest), top), M.right(a, topped(rest), top),
        +w2 => +l2 => +s2 => gaps_ok(rest, i, w2, l2, s2, M.right(a, topped(rest), top)))

# ---- Designs whose rates are settled ----

def same_inlet(a: P.Inlet, b: P.Inlet) -> Bool:
  match a b:
    case P.Inlet{x, y, from, item, r} P.Inlet{u, v, side, thing, s}:
      Nat.is_eq(x, u) && (Nat.is_eq(y, v) && (P.same_rot(from, side) && (M.same_item(item, thing) && M.same_rate(r, s))))

def same_inlets(xs: +List<P.Inlet>, ys: +List<P.Inlet>) -> Bool:
  match xs ys:
    case Nil{} Nil{}:
      True{}
    case Con{a, r} Con{b, s}:
      same_inlet(a, b) && same_inlets(r, s)
    case Nil{} Con{b, s}:
      False{}
    case Con{a, r} Nil{}:
      False{}

def others(+ins: +List<P.Inlet>, +i: M.Item) -> Nat:
  A.pred(B.inlets_of(ins, i))

# The inlets a design gets for a copy's share q.
def settle(+ins: +List<P.Inlet>, +q: Rate.Request) -> +List<P.Inlet>:
  toned(ins, q, others(ins, M.Coal{}), others(ins, M.Sand{}))

def with_rates(d: B.Design, +q: Rate.Request) -> B.Design:
  match d:
    case B.Design{lay, +ins, outs, grid}:
      B.Design{lay, settle(ins, q), outs, grid}

def share_of(+q: Rate.Request, +n: Nat) -> Rate.Request:
  M.split(q, Nat.sub(n, 1n))

# Every inlet's rate is the one that settle gives it.
def settled(+q: Rate.Request, d: B.Design, +n: Nat) -> Bool:
  match d:
    case B.Design{lay, +ins, outs, grid}:
      same_inlets(settle(ins, share_of(q, n)), ins)

# ---- What is left to decide ----
# A design that stands: it may be built (legal), its rates are settled, and it
# keeps delivering at every supply it may be offered. The first two are plain
# tests. That it runs at its own rates within the budget follows (stands_work).

def Stands(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(settled(q, d, n)) & M.Yes(L.legal(d, share_of(q, n))) & L.keeps(L.Filed{}, q, d, n)

# ---- What settling keeps: which inlets are full, and every total from below ----

def still_short(+v: Rate.Rate, +r: Rate.Rate, +e: {L.full(r) == False{} : Bool}, +le: Rate.Le(v, r), o: M.Yes(L.full(v)) | {L.full(v) == False{} : Bool}) ->
    {L.full(v) == False{} : Bool}:
  match o:
    case Inl{+y}:
      Empty.absurd({L.full(v) == False{} : Bool}, F.clash(L.full(r), e, Rate.trans(E.thirty(), v, r, y, le)))
    case Inr{n}:
      n

def no_middle(b: Bool, +r: Rate.Rate, +e: {L.full(r) == b : Bool}, +u: Rate.Rate, +k: Nat, +le: Rate.Le(tone(b, u, k), r)) ->
    {L.full(tone(b, u, k)) == b : Bool}:
  match b:
    case True{}:
      whole_high(u)
    case False{}:
      still_short(left_over(u, k), r, e, le, F.cases(L.full(left_over(u, k))))

def tone_full(+u: Rate.Rate, +k: Nat, +r: Rate.Rate, +le: Rate.Le(tone(L.full(r), u, k), r)) -> {L.full(tone(L.full(r), u, k)) == L.full(r) : Bool}:
  no_middle(L.full(r), r, {==}, u, k, le)

def step_lower(b: Bool, +r: Rate.Rate, +e: {L.full(r) == b : Bool}, +u: Rate.Rate, +k: Nat, +g: M.Yes(b || Rate.is_le(left_over(u, k), r))) -> Rate.Le(tone(b, u, k), r):
  match b:
    case True{}:
      Rate.trans(whole(u), E.thirty(), r, whole_low(u), e)
    case False{}:
      g

# The two gap tests at an inlet, by its item.
def lower_at(item: M.Item, +r: Rate.Rate, +q: Rate.Request, +kc: Nat, +ks: Nat, +real_ok: M.Yes(B.is_input(item)),
  +gc: M.Yes(gap_one(M.same_item(item, M.Coal{}), L.full(r), left_over(L.use(q, M.Coal{}), kc), r)),
  +gs: M.Yes(gap_one(M.same_item(item, M.Sand{}), L.full(r), left_over(L.use(q, M.Sand{}), ks), r))) -> Rate.Le(new_of(item, r, q, kc, ks), r):
  match item:
    case M.Coal{}:
      step_lower(L.full(r), r, {==}, L.use(q, M.Coal{}), kc, gc)
    case M.Sand{}:
      step_lower(L.full(r), r, {==}, L.use(q, M.Sand{}), ks, gs)
    case M.Silicon{}:
      Empty.absurd(Rate.Le(new_of(M.Silicon{}, r, q, kc, ks), r), M.clash(real_ok))

def lowers_ok(ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat, +re: M.Yes(real(ins)),
  +gc: M.Yes(gaps(ins, M.Coal{}, left_over(L.use(q, M.Coal{}), kc))), +gs: M.Yes(gaps(ins, M.Sand{}, left_over(L.use(q, M.Sand{}), ks)))) ->
    M.Yes(lowers(ins, q, kc, ks)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      +a = B.is_input(item)
      +b = gap_one(M.same_item(item, M.Coal{}), L.full(r), left_over(L.use(q, M.Coal{}), kc), r)
      +c = gap_one(M.same_item(item, M.Sand{}), L.full(r), left_over(L.use(q, M.Sand{}), ks), r)
      +g = gaps(rest, M.Coal{}, left_over(L.use(q, M.Coal{}), kc))
      +h = gaps(rest, M.Sand{}, left_over(L.use(q, M.Sand{}), ks))
      M.joined(Rate.is_le(new_of(item, r, q, kc, ks), r), lowers(rest, q, kc, ks),
        lower_at(item, r, q, kc, ks, M.left(a, real(rest), re), M.left(b, g, gc), M.left(c, h, gs)),
        lowers_ok(rest, q, kc, ks, M.right(a, real(rest), re), M.right(b, g, gc), M.right(c, h, gs)))

def toned_count(ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat, +i: M.Item) -> {B.inlets_of(toned(ins, q, kc, ks), i) == B.inlets_of(ins, i) : Nat}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, rate}, +rest}:
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(M.same_item(item, i)), n), B.inlets_of(toned(rest, q, kc, ks), i), B.inlets_of(rest, i), toned_count(rest, q, kc, ks, i))

def toned_slack(ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat, +i: M.Item, +low: M.Yes(lowers(ins, q, kc, ks))) ->
    {L.slack(toned(ins, q, kc, ks), i) == L.slack(ins, i) : Nat}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      +n = new_of(item, r, q, kc, ks)
      +a = Rate.is_le(n, r)
      %Equal.sym(Bool, L.full(n), L.full(r), tone_full(L.use(q, item), spare(item, kc, ks), r, M.left(a, lowers(rest, q, kc, ks), low))) :
        {Nat.add(M.ones(M.same_item(item, i) && Bool.not(_)), L.slack(toned(rest, q, kc, ks), i)) == L.slack(P.Inlet{x, y, from, item, r} <> rest, i) : Nat}
      Equal.cong(Nat, Nat, s => Nat.add(M.ones(M.same_item(item, i) && Bool.not(L.full(r))), s), L.slack(toned(rest, q, kc, ks), i), L.slack(rest, i),
        toned_slack(rest, q, kc, ks, i, M.right(a, lowers(rest, q, kc, ks), low)))

def counted_mono(same: Bool, +a: Rate.Rate, +b: Rate.Rate, +s: Rate.Rate, +t: Rate.Rate, +x: Rate.Le(a, b), +y: Rate.Le(s, t)) ->
    Rate.Le(P.counted(same, a, s), P.counted(same, b, t)):
  match same:
    case True{}:
      Rate.add_mono(a, b, s, t, x, y)
    case False{}:
      y

def toned_below(ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat, +i: M.Item, +low: M.Yes(lowers(ins, q, kc, ks))) ->
    Rate.Le(P.total(toned(ins, q, kc, ks), i), P.total(ins, i)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      +n = new_of(item, r, q, kc, ks)
      +a = Rate.is_le(n, r)
      counted_mono(M.same_item(item, i), n, r, P.total(toned(rest, q, kc, ks), i), P.total(rest, i), M.left(a, lowers(rest, q, kc, ks), low),
        toned_below(rest, q, kc, ks, i, M.right(a, lowers(rest, q, kc, ks), low)))

# Settled twice is settled once.
def toned_twice(ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat, +low: M.Yes(lowers(ins, q, kc, ks))) ->
    {toned(toned(ins, q, kc, ks), q, kc, ks) == toned(ins, q, kc, ks) : +List<P.Inlet>}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +n = new_of(item, r, q, kc, ks)
      +a = Rate.is_le(n, r)
      +t = toned(rest, q, kc, ks)
      %Equal.sym(Bool, L.full(n), L.full(r), tone_full(L.use(q, item), spare(item, kc, ks), r, M.left(a, lowers(rest, q, kc, ks), low))) :
        {P.Inlet{x, y, from, item, tone(_, L.use(q, item), spare(item, kc, ks))} <> toned(t, q, kc, ks) == P.Inlet{x, y, from, item, n} <> t : +List<P.Inlet>}
      Equal.cong(+List<P.Inlet>, +List<P.Inlet>, z => P.Inlet{x, y, from, item, n} <> z, toned(t, q, kc, ks), t,
        toned_twice(rest, q, kc, ks, M.right(a, lowers(rest, q, kc, ks), low)))

# ---- The new rates still make what is used ----

def slack_go(same: Bool, -full: Bool, -n: Nat, -s: Nat, e: {Nat.add(M.ones(same), n) == 0n : Nat}, next: {n == 0n : Nat} -> {s == 0n : Nat}) ->
    {Nat.add(M.ones(same && Bool.not(full)), s) == 0n : Nat}:
  match same:
    case True{}:
      Empty.absurd({Nat.add(M.ones(True{} && Bool.not(full)), s) == 0n : Nat}, A.succ_zero(n, e))
    case False{}:
      next(e)

def no_slack(xs: +List<P.Inlet>, +i: M.Item, e: {B.inlets_of(xs, i) == 0n : Nat}) -> {L.slack(xs, i) == 0n : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      slack_go(M.same_item(item, i), L.full(r), B.inlets_of(rest, i), L.slack(rest, i), e, h => no_slack(rest, i, h))

# 30 more on either side.
def front_out(v: Rate.Rate, +c: Nat) -> Rate.Le(Rate.add(v, Rate.scale(1n+c, E.thirty())), Rate.add(E.thirty(), Rate.add(v, Rate.scale(c, E.thirty())))):
  match v:
    case Rate.Rate{+n, +p}:
      +m = Nat.mul(c, 30n)
      +x = Nat.mul(n, 1n)
      %Equal.sym(Nat, Nat.mul(p, 1n), p, A.mul_one(p)) :
        M.Yes(Nat.is_le(Nat.mul(Nat.add(x, Nat.mul(30n+m, 1n+p)), 1n+Nat.add(_, 0n)),
          Nat.mul(Nat.add(Nat.mul(30n, 1n+_), Nat.mul(Nat.add(x, Nat.mul(m, 1n+p)), 1n)), 1n+_)))
      %Equal.sym(Nat, Nat.add(p, 0n), p, A.add_zero(p)) :
        M.Yes(Nat.is_le(Nat.mul(Nat.add(x, Nat.mul(30n+m, 1n+p)), 1n+_),
          Nat.mul(Nat.add(Nat.mul(30n, 1n+p), Nat.mul(Nat.add(x, Nat.mul(m, 1n+p)), 1n)), 1n+p)))
      %Equal.sym(Nat, Nat.mul(Nat.add(x, Nat.mul(m, 1n+p)), 1n), Nat.add(x, Nat.mul(m, 1n+p)), A.mul_one(Nat.add(x, Nat.mul(m, 1n+p)))) :
        M.Yes(Nat.is_le(Nat.mul(Nat.add(x, Nat.mul(30n+m, 1n+p)), 1n+p), Nat.mul(Nat.add(Nat.mul(30n, 1n+p), _), 1n+p)))
      %Equal.sym(Nat, Nat.mul(Nat.add(30n, m), 1n+p), Nat.add(Nat.mul(30n, 1n+p), Nat.mul(m, 1n+p)), A.add_mul(30n, m, 1n+p)) :
        M.Yes(Nat.is_le(Nat.mul(Nat.add(x, _), 1n+p), Nat.mul(Nat.add(Nat.mul(30n, 1n+p), Nat.add(x, Nat.mul(m, 1n+p))), 1n+p)))
      %Equal.sym(Nat, Nat.add(x, Nat.add(Nat.mul(30n, 1n+p), Nat.mul(m, 1n+p))), Nat.add(Nat.mul(30n, 1n+p), Nat.add(x, Nat.mul(m, 1n+p))),
          A.add_left_comm(x, Nat.mul(30n, 1n+p), Nat.mul(m, 1n+p))) :
        M.Yes(Nat.is_le(Nat.mul(_, 1n+p), Nat.mul(Nat.add(Nat.mul(30n, 1n+p), Nat.add(x, Nat.mul(m, 1n+p))), 1n+p)))
      A.le_refl(Nat.mul(Nat.add(Nat.mul(30n, 1n+p), Nat.add(x, Nat.mul(m, 1n+p))), 1n+p))

def add_front(+v: Rate.Rate, +c: Nat, +r: Rate.Rate, +t: Rate.Rate, +a: Rate.Le(E.thirty(), r), +b: Rate.Le(Rate.add(v, Rate.scale(c, E.thirty())), t)) ->
    Rate.Le(Rate.add(v, Rate.scale(1n+c, E.thirty())), Rate.add(r, t)):
  +w = Rate.scale(c, E.thirty())
  Rate.trans(Rate.add(v, Rate.scale(1n+c, E.thirty())), Rate.add(E.thirty(), Rate.add(v, w)), Rate.add(r, t), front_out(v, c),
    Rate.add_mono(E.thirty(), r, Rate.add(v, w), t, a, b))

def short_full(c: Nat, +v: Rate.Rate, +r: Rate.Rate, +i: M.Item, +rest: +List<P.Inlet>, +a: Rate.Le(E.thirty(), r),
  +ec: {B.inlets_of(rest, i) == c : Nat}, +s: {L.slack(rest, i) == 1n : Nat},
  next: @+d:Nat -> {B.inlets_of(rest, i) == 1n+d : Nat} -> Rate.Le(Rate.add(v, Rate.scale(d, E.thirty())), P.total(rest, i))) ->
    Rate.Le(Rate.add(v, Rate.scale(c, E.thirty())), Rate.add(r, P.total(rest, i))):
  match c:
    case 0n:
      Empty.absurd(Rate.Le(Rate.add(v, Rate.scale(0n, E.thirty())), Rate.add(r, P.total(rest, i))), A.zero_succ(0n, Equal.trans(Nat, 0n, L.slack(rest, i), 1n, Equal.sym(Nat, L.slack(rest, i), 0n, no_slack(rest, i, ec)), s)))
    case 1n++d:
      add_front(v, d, r, P.total(rest, i), a, next(d, ec))

def short_go(same: Bool, full: Bool, +r: Rate.Rate, +ef: {L.full(r) == full : Bool}, +i: M.Item, +rest: +List<P.Inlet>, +v: Rate.Rate, +c: Nat,
  +ec: {Nat.add(M.ones(same), B.inlets_of(rest, i)) == 1n+c : Nat}, +s: {Nat.add(M.ones(same && Bool.not(full)), L.slack(rest, i)) == 1n : Nat},
  +g: M.Yes(gap_one(same, full, v, r) && gaps(rest, i, v)),
  next: @+d:Nat -> {B.inlets_of(rest, i) == 1n+d : Nat} -> {L.slack(rest, i) == 1n : Nat} -> Rate.Le(Rate.add(v, Rate.scale(d, E.thirty())), P.total(rest, i))) ->
    Rate.Le(Rate.add(v, Rate.scale(c, E.thirty())), P.counted(same, r, P.total(rest, i))):
  match same full:
    case False{} f:
      next(c, ec, s)
    case True{} True{}:
      short_full(c, v, r, i, rest, ef, A.succ_inj(B.inlets_of(rest, i), c, ec), s, +d => +e => next(d, e, s))
    case True{} False{}:
      Rate.add_mono(v, r, Rate.scale(c, E.thirty()), P.total(rest, i), M.left(Rate.is_le(v, r), gaps(rest, i, v), g),
        (%A.succ_inj(B.inlets_of(rest, i), c, ec) : Rate.Le(Rate.scale(_, E.thirty()), P.total(rest, i))
         many_low(rest, i, (%Equal.sym(Nat, L.slack(rest, i), 0n, A.succ_inj(L.slack(rest, i), 0n, s)) : M.Yes(Nat.is_le(_, 0n)); {==}))))

# One that brings v and c full ones make v + 30 c.
def short_total(xs: +List<P.Inlet>, +i: M.Item, +v: Rate.Rate, +c: Nat, +ec: {B.inlets_of(xs, i) == 1n+c : Nat}, +s: {L.slack(xs, i) == 1n : Nat},
  +g: M.Yes(gaps(xs, i, v))) -> Rate.Le(Rate.add(v, Rate.scale(c, E.thirty())), P.total(xs, i)):
  match xs:
    case Nil{}:
      Empty.absurd(Rate.Le(Rate.add(v, Rate.scale(c, E.thirty())), P.total(Nil{}, i)), A.zero_succ(c, ec))
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      short_go(M.same_item(item, i), L.full(r), r, {==}, i, rest, v, c, ec, s, g,
        +d => +e => +t => short_total(rest, i, v, d, e, t, M.right(gap_one(M.same_item(item, i), L.full(r), v, r), gaps(rest, i, v), g)))

def self_gap(b: Bool, +v: Rate.Rate, +u: Rate.Rate, +k: Nat, +n: Rate.Rate, +en: {tone(b, u, k) == n : Rate.Rate}, +ef: {L.full(n) == b : Bool},
  +ev: {left_over(u, k) == v : Rate.Rate}) -> M.Yes(L.full(n) || Rate.is_le(v, n)):
  match b:
    case True{}:
      %Equal.sym(Bool, L.full(n), True{}, ef) : M.Yes(_ || Rate.is_le(v, n))
      {==}
    case False{}:
      E.or_right(L.full(n), Rate.is_le(v, n), (%en : M.Yes(Rate.is_le(v, _)); %ev : M.Yes(Rate.is_le(_, left_over(u, k))); Rate.refl(left_over(u, k))))

def self_at(item: M.Item, i: M.Item, +r: Rate.Rate, +q: Rate.Request, +kc: Nat, +ks: Nat, +le: Rate.Le(new_of(item, r, q, kc, ks), r)) ->
    M.Yes(gap_one(M.same_item(item, i), L.full(new_of(item, r, q, kc, ks)), left_over(L.use(q, i), spare(i, kc, ks)), new_of(item, r, q, kc, ks))):
  match item i:
    case M.Coal{} M.Coal{}:
      +n = new_of(M.Coal{}, r, q, kc, ks)
      self_gap(L.full(r), left_over(L.use(q, M.Coal{}), kc), L.use(q, M.Coal{}), kc, n, {==}, tone_full(L.use(q, M.Coal{}), kc, r, le), {==})
    case M.Sand{} M.Sand{}:
      +n = new_of(M.Sand{}, r, q, kc, ks)
      self_gap(L.full(r), left_over(L.use(q, M.Sand{}), ks), L.use(q, M.Sand{}), ks, n, {==}, tone_full(L.use(q, M.Sand{}), ks, r, le), {==})
    case M.Silicon{} M.Silicon{}:
      +n = new_of(M.Silicon{}, r, q, kc, ks)
      self_gap(L.full(r), left_over(L.use(q, M.Silicon{}), ks), L.use(q, M.Silicon{}), ks, n, {==}, tone_full(L.use(q, M.Silicon{}), ks, r, le), {==})
    case M.Coal{} M.Sand{}:
      {==}
    case M.Coal{} M.Silicon{}:
      {==}
    case M.Sand{} M.Coal{}:
      {==}
    case M.Sand{} M.Silicon{}:
      {==}
    case M.Silicon{} M.Coal{}:
      {==}
    case M.Silicon{} M.Sand{}:
      {==}

# Each settled inlet is full or brings exactly the rest.
def self_gaps(ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat, +i: M.Item, +low: M.Yes(lowers(ins, q, kc, ks))) ->
    M.Yes(gaps(toned(ins, q, kc, ks), i, left_over(L.use(q, i), spare(i, kc, ks)))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      +n = new_of(item, r, q, kc, ks)
      +a = Rate.is_le(n, r)
      +v = left_over(L.use(q, i), spare(i, kc, ks))
      M.joined(gap_one(M.same_item(item, i), L.full(n), v, n), gaps(toned(rest, q, kc, ks), i, v),
        self_at(item, i, r, q, kc, ks, M.left(a, lowers(rest, q, kc, ks), low)), self_gaps(rest, q, kc, ks, i, M.right(a, lowers(rest, q, kc, ks), low)))

def zero_or_one(s: Nat, +le: M.Yes(Nat.is_le(s, 1n))) -> {s == 0n : Nat} | {s == 1n : Nat}:
  match s:
    case 0n:
      Inl{{==}}
    case 1n++p:
      Inr{A.succ_cong(p, 0n, A.le_zero(p, le))}

def makes_go(+ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat, +i: M.Item, +low: M.Yes(lowers(ins, q, kc, ks)),
  +top: M.Yes(topped(ins)), +ec: {B.inlets_of(ins, i) == 1n+spare(i, kc, ks) : Nat}, +le: Rate.Le(L.use(q, i), P.total(ins, i)),
  o: {L.slack(ins, i) == 0n : Nat} | {L.slack(ins, i) == 1n : Nat}) -> Rate.Le(L.use(q, i), P.total(toned(ins, q, kc, ks), i)):
  match o:
    case Inl{+z}:
      +t = toned(ins, q, kc, ks)
      +c = B.inlets_of(ins, i)
      Rate.trans(L.use(q, i), P.total(ins, i), P.total(t, i), le, Rate.trans(P.total(ins, i), Rate.scale(c, E.thirty()), P.total(t, i), many_high(ins, i, top),
        (%toned_count(ins, q, kc, ks, i) : Rate.Le(Rate.scale(_, E.thirty()), P.total(t, i))
         many_low(t, i, (%Equal.sym(Nat, L.slack(t, i), 0n, Equal.trans(Nat, L.slack(t, i), L.slack(ins, i), 0n, toned_slack(ins, q, kc, ks, i, low), z)) : M.Yes(Nat.is_le(_, 0n)); {==})))))
    case Inr{+z}:
      +t = toned(ins, q, kc, ks)
      +k = spare(i, kc, ks)
      +u = L.use(q, i)
      Rate.trans(u, Rate.add(left_over(u, k), Rate.scale(k, E.thirty())), P.total(t, i), rest_makes(u, k),
        short_total(t, i, left_over(u, k), k, Equal.trans(Nat, B.inlets_of(t, i), B.inlets_of(ins, i), 1n+k, toned_count(ins, q, kc, ks, i), ec),
          Equal.trans(Nat, L.slack(t, i), L.slack(ins, i), 1n, toned_slack(ins, q, kc, ks, i, low), z), self_gaps(ins, q, kc, ks, i, low)))

def toned_enough(+ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat, +i: M.Item, +low: M.Yes(lowers(ins, q, kc, ks)),
  +top: M.Yes(topped(ins)), +ec: {B.inlets_of(ins, i) == 1n+spare(i, kc, ks) : Nat}, +ok: M.Yes(L.enough(ins, i, L.use(q, i)))) ->
    M.Yes(L.enough(toned(ins, q, kc, ks), i, L.use(q, i))):
  +u = L.use(q, i)
  +t = toned(ins, q, kc, ks)
  +a = Rate.is_le(u, P.total(ins, i))
  +b = B.minimal(B.inlets_of(ins, i), u)
  +c = Nat.is_le(L.slack(ins, i), 1n)
  +bc = M.right(a, b && c, ok)
  M.joined(Rate.is_le(u, P.total(t, i)), B.minimal(B.inlets_of(t, i), u) && Nat.is_le(L.slack(t, i), 1n),
    makes_go(ins, q, kc, ks, i, low, top, ec, M.left(a, b && c, ok), zero_or_one(L.slack(ins, i), M.right(b, c, bc))),
    (%Equal.sym(Nat, B.inlets_of(t, i), B.inlets_of(ins, i), toned_count(ins, q, kc, ks, i)) : M.Yes(B.minimal(_, u) && Nat.is_le(L.slack(t, i), 1n))
     %Equal.sym(Nat, L.slack(t, i), L.slack(ins, i), toned_slack(ins, q, kc, ks, i, low)) : M.Yes(b && Nat.is_le(_, 1n))
     bc))

# ---- What the outside offers a settled design it may offer the first ----

def taken(ins: +List<P.Inlet>, rs: +List<Rate.Rate>) -> +List<Rate.Rate>:
  match ins rs:
    case Nil{} _:
      Nil{}
    case Con{P.Inlet{x, y, from, item, rate}, rest} Nil{}:
      rate <> taken(rest, Nil{})
    case Con{P.Inlet{x, y, from, item, rate}, rest} Con{r, more}:
      r <> taken(rest, more)

def refit_same(ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat) -> {L.refit(ins, taken(toned(ins, q, kc, ks), Nil{})) == toned(ins, q, kc, ks) : +List<P.Inlet>}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +n = new_of(item, r, q, kc, ks)
      Equal.cong(+List<P.Inlet>, +List<P.Inlet>, z => P.Inlet{x, y, from, item, n} <> z, L.refit(rest, taken(toned(rest, q, kc, ks), Nil{})), toned(rest, q, kc, ks),
        refit_same(rest, q, kc, ks))

def refit_taken(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +q: Rate.Request, +kc: Nat, +ks: Nat) ->
    {L.refit(ins, taken(toned(ins, q, kc, ks), rs)) == L.refit(toned(ins, q, kc, ks), rs) : +List<P.Inlet>}:
  match ins rs:
    case Nil{} _:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest} Nil{}:
      refit_same(P.Inlet{x, y, from, item, r} <> rest, q, kc, ks)
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest} Con{+s, +more}:
      Equal.cong(+List<P.Inlet>, +List<P.Inlet>, z => P.Inlet{x, y, from, item, s} <> z, L.refit(rest, taken(toned(rest, q, kc, ks), more)), L.refit(toned(rest, q, kc, ks), more),
        refit_taken(rest, more, q, kc, ks))

def or_left(a: Bool, -b: Bool, e: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(e))

def toned_append(xs: +List<P.Inlet>, +ys: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat) ->
    {toned(List.append(&2, P.Inlet, xs, ys), q, kc, ks) == List.append(&2, P.Inlet, toned(xs, q, kc, ks), toned(ys, q, kc, ks)) : +List<P.Inlet>}:
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      Equal.cong(+List<P.Inlet>, +List<P.Inlet>, z => P.Inlet{x, y, from, item, new_of(item, r, q, kc, ks)} <> z, toned(List.append(&2, P.Inlet, rest, ys), q, kc, ks),
        List.append(&2, P.Inlet, toned(rest, q, kc, ks), toned(ys, q, kc, ks)), toned_append(rest, ys, q, kc, ks))

def lowers_append(xs: +List<P.Inlet>, +ys: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat, +a: M.Yes(lowers(xs, q, kc, ks)), +b: M.Yes(lowers(ys, q, kc, ks))) ->
    M.Yes(lowers(List.append(&2, P.Inlet, xs, ys), q, kc, ks)):
  match xs:
    case Nil{}:
      b
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      +c = Rate.is_le(new_of(item, r, q, kc, ks), r)
      M.joined(c, lowers(List.append(&2, P.Inlet, rest, ys), q, kc, ks), M.left(c, lowers(rest, q, kc, ks), a),
        lowers_append(rest, ys, q, kc, ks, M.right(c, lowers(rest, q, kc, ks), a), b))

def slack_append(xs: +List<P.Inlet>, +ys: +List<P.Inlet>, +i: M.Item) -> {L.slack(List.append(&2, P.Inlet, xs, ys), i) == Nat.add(L.slack(xs, i), L.slack(ys, i)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      +o = M.ones(M.same_item(item, i) && Bool.not(L.full(r)))
      %Equal.sym(Nat, Nat.add(Nat.add(o, L.slack(rest, i)), L.slack(ys, i)), Nat.add(o, Nat.add(L.slack(rest, i), L.slack(ys, i))),
          A.add_assoc(o, L.slack(rest, i), L.slack(ys, i))) : {Nat.add(o, L.slack(List.append(&2, P.Inlet, rest, ys), i)) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(o, n), L.slack(List.append(&2, P.Inlet, rest, ys), i), Nat.add(L.slack(rest, i), L.slack(ys, i)), slack_append(rest, ys, i))

# bd and ins together: k + 1 inlets of the item, at most one of them not full.
def Row(+bd: +List<P.Inlet>, +ins: +List<P.Inlet>, +i: M.Item, +k: Nat) -> Data:
  M.Both({Nat.add(B.inlets_of(bd, i), B.inlets_of(ins, i)) == 1n+k : Nat}, M.Yes(Nat.is_le(Nat.add(L.slack(bd, i), L.slack(ins, i)), 1n)))

def swap_add(+a: Nat, +o: Nat, +b: Nat) -> {Nat.add(a, Nat.add(o, b)) == Nat.add(Nat.add(o, a), b) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(o, a), b), Nat.add(o, Nat.add(a, b)), A.add_assoc(o, a, b)) : {Nat.add(a, Nat.add(o, b)) == _ : Nat}
  A.add_left_comm(a, o, b)

def row_moves(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +r: Rate.Rate, +bd: +List<P.Inlet>, +rest: +List<P.Inlet>, +i: M.Item, +k: Nat,
  +h: Row(bd, P.Inlet{x, y, from, item, r} <> rest, i, k)) -> Row(P.Inlet{x, y, from, item, r} <> bd, rest, i, k):
  (+c, +s) = h
  ((%swap_add(B.inlets_of(bd, i), M.ones(M.same_item(item, i)), B.inlets_of(rest, i)) : {_ == 1n+k : Nat}; c),
   (%swap_add(L.slack(bd, i), M.ones(M.same_item(item, i) && Bool.not(L.full(r))), L.slack(rest, i)) : M.Yes(Nat.is_le(_, 1n)); s))

def own_row(item: M.Item, +bd: +List<P.Inlet>, +ins: +List<P.Inlet>, +kc: Nat, +ks: Nat, +real_ok: M.Yes(B.is_input(item)),
  +c: Row(bd, ins, M.Coal{}, kc), +s: Row(bd, ins, M.Sand{}, ks)) -> Row(bd, ins, item, spare(item, kc, ks)):
  match item:
    case M.Coal{}:
      c
    case M.Sand{}:
      s
    case M.Silicon{}:
      Empty.absurd(Row(bd, ins, M.Silicon{}, ks), M.clash(real_ok))

def others_full(same: Bool, full: Bool, +es: M.Yes(same), +a: Nat, +b: Nat, +c: Nat, +d: Nat, +k: Nat, +ef: {full == False{} : Bool},
  +n: {Nat.add(a, Nat.add(M.ones(same), b)) == 1n+k : Nat}, +s: M.Yes(Nat.is_le(Nat.add(c, Nat.add(M.ones(same && Bool.not(full)), d)), 1n))) ->
    M.Both({Nat.add(a, b) == k : Nat}, M.Yes(Nat.is_le(Nat.add(c, d), 0n))):
  match same full:
    case True{} False{}:
      (A.succ_inj(Nat.add(a, b), k, (%A.add_succ(a, b) : {_ == 1n+k : Nat}; n)), (%A.add_succ(c, d) : M.Yes(Nat.is_le(_, 1n)); s))
    case True{} True{}:
      Empty.absurd(M.Both({Nat.add(a, b) == k : Nat}, M.Yes(Nat.is_le(Nat.add(c, d), 0n))), M.clash(Equal.sym(Bool, True{}, False{}, ef)))
    case False{} f:
      Empty.absurd(M.Both({Nat.add(a, b) == k : Nat}, M.Yes(Nat.is_le(Nat.add(c, d), 0n))), M.clash(es))

# s is at least the new rate: then it is at least the old one, or it makes what
# is used with the others, which are full.
def new_offer(full: Bool, +old: Rate.Rate, +ef: {L.full(old) == full : Bool}, +item: M.Item, +u: Rate.Rate, +k: Nat, +s: Rate.Rate, +bd: +List<P.Inlet>, +rest: +List<P.Inlet>,
  +x: Nat, +y: Nat, +from: Game.Rot, +top: Rate.Le(old, E.thirty()), +row: Row(bd, P.Inlet{x, y, from, item, old} <> rest, item, k), +le: Rate.Le(tone(full, u, k), s)) ->
    M.Yes(Rate.is_le(old, s) || Rate.is_le(u, P.total(P.Inlet{x, y, from, item, s} <> List.append(&2, P.Inlet, bd, rest), item))):
  match full:
    case True{}:
      or_left(Rate.is_le(old, s), Rate.is_le(u, P.total(P.Inlet{x, y, from, item, s} <> List.append(&2, P.Inlet, bd, rest), item)),
        Rate.trans(old, E.thirty(), s, top, Rate.trans(E.thirty(), whole(u), s, whole_high(u), le)))
    case False{}:
      (+c, +l) = row
      +o = List.append(&2, P.Inlet, bd, rest)
      +g = others_full(M.same_item(item, item), L.full(old), M.item_same(item), B.inlets_of(bd, item), B.inlets_of(rest, item), L.slack(bd, item), L.slack(rest, item), k, ef, c, l)
      +n = E.first_of({Nat.add(B.inlets_of(bd, item), B.inlets_of(rest, item)) == k : Nat}, M.Yes(Nat.is_le(Nat.add(L.slack(bd, item), L.slack(rest, item)), 0n)), g)
      +z = E.second_of({Nat.add(B.inlets_of(bd, item), B.inlets_of(rest, item)) == k : Nat}, M.Yes(Nat.is_le(Nat.add(L.slack(bd, item), L.slack(rest, item)), 0n)), g)
      E.or_right(Rate.is_le(old, s), Rate.is_le(u, P.total(P.Inlet{x, y, from, item, s} <> o, item)),
        (%Equal.sym(Rate.Rate, P.counted(M.same_item(item, item), s, P.total(o, item)), Rate.add(s, P.total(o, item)), E.hit_total(item, s, P.total(o, item))) : Rate.Le(u, _)
         rest_covers(u, k, s, P.total(o, item),
           (%n : Rate.Le(Rate.scale(_, E.thirty()), P.total(o, item))
            %E.count_append(bd, rest, item) : Rate.Le(Rate.scale(_, E.thirty()), P.total(o, item))
            many_low(o, item, (%Equal.sym(Nat, L.slack(o, item), Nat.add(L.slack(bd, item), L.slack(rest, item)), slack_append(bd, rest, item)) : M.Yes(Nat.is_le(_, 0n)); z))), le)))

def old_offer(a: Bool, +new: Rate.Rate, +s: Rate.Rate, +ea: {Rate.is_le(new, s) == a : Bool}, +b: Bool, -goal: Bool, +ok: M.Yes(a || b),
  left: Rate.Le(new, s) -> M.Yes(goal), right: M.Yes(b) -> M.Yes(goal)) -> M.Yes(goal):
  match a:
    case True{}:
      left(ea)
    case False{}:
      right(ok)

def total_offer(+item: M.Item, +u: Rate.Rate, +s: Rate.Rate, +old: Rate.Rate, +bd: +List<P.Inlet>, +rest: +List<P.Inlet>, +x: Nat, +y: Nat, +from: Game.Rot,
  +q: Rate.Request, +kc: Nat, +ks: Nat, +lb: M.Yes(lowers(bd, q, kc, ks)), +lr: M.Yes(lowers(rest, q, kc, ks)),
  +ok: Rate.Le(u, P.total(P.Inlet{x, y, from, item, s} <> List.append(&2, P.Inlet, toned(bd, q, kc, ks), toned(rest, q, kc, ks)), item))) ->
    M.Yes(Rate.is_le(old, s) || Rate.is_le(u, P.total(P.Inlet{x, y, from, item, s} <> List.append(&2, P.Inlet, bd, rest), item))):
  +o = List.append(&2, P.Inlet, bd, rest)
  +t = toned(o, q, kc, ks)
  E.or_right(Rate.is_le(old, s), Rate.is_le(u, P.total(P.Inlet{x, y, from, item, s} <> o, item)),
    Rate.trans(u, P.total(P.Inlet{x, y, from, item, s} <> t, item), P.total(P.Inlet{x, y, from, item, s} <> o, item),
      (%Equal.sym(+List<P.Inlet>, t, List.append(&2, P.Inlet, toned(bd, q, kc, ks), toned(rest, q, kc, ks)), toned_append(bd, rest, q, kc, ks)) :
         Rate.Le(u, P.total(P.Inlet{x, y, from, item, s} <> _, item))
       ok),
      counted_mono(M.same_item(item, item), s, s, P.total(t, item), P.total(o, item), Rate.refl(s), toned_below(o, q, kc, ks, item, lowers_append(bd, rest, q, kc, ks, lb, lr)))))

def takes_less(s: Maybe<&2, B.Spot>, +a: Rate.Rate, +b: Rate.Rate, +le: Rate.Le(a, b), +ok: M.Yes(L.takes(s, b))) -> M.Yes(L.takes(s, a)):
  match s:
    case None{}:
      ok
    case Some{B.Spot{k, B.Tile{+blk, x, y, rot, item, to, links}}}:
      Rate.trans(a, b, B.carries(blk), le, ok)

def offer_none(ins: +List<P.Inlet>, +bd: +List<P.Inlet>, +tiles: +List<B.Tile>, +s: Rate.Request) -> M.Yes(L.offer(ins, Nil{}, bd, tiles, s)):
  E.offer_nothing(ins, bd, tiles, s)

def offer_taken(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +bd: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +kc: Nat, +ks: Nat,
  +lb: M.Yes(lowers(bd, q, kc, ks)), +low: M.Yes(lowers(ins, q, kc, ks)), +top: M.Yes(topped(ins)), +re: M.Yes(real(ins)), +car: M.Yes(carried(ins, tiles)),
  +rc: Row(bd, ins, M.Coal{}, kc), +rs2: Row(bd, ins, M.Sand{}, ks),
  +ok: M.Yes(L.offer(toned(ins, q, kc, ks), rs, toned(bd, q, kc, ks), tiles, q))) ->
    M.Yes(L.offer(ins, taken(toned(ins, q, kc, ks), rs), bd, tiles, q)):
  match ins rs:
    case Nil{} _:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Nil{}:
      +n = new_of(item, old, q, kc, ks)
      +s = B.find(tiles, 0n, x, y)
      +me = {P.Inlet{x, y, from, item, old} : P.Inlet}
      +a = Rate.is_le(n, old)
      +t30 = Rate.is_le(old, E.thirty())
      +i = B.is_input(item)
      +tk = L.takes(s, old)
      +e1 = Rate.is_le(old, n) || Rate.is_le(L.use(q, item), P.total(P.Inlet{x, y, from, item, n} <> List.append(&2, P.Inlet, bd, rest), item))
      +more = L.offer(rest, taken(toned(rest, q, kc, ks), Nil{}), me <> bd, tiles, q)
      +lo = {M.left(a, lowers(rest, q, kc, ks), low) : Rate.Le(n, old)}
      +in = M.left(i, real(rest), re)
      M.joined(L.takes(s, n), e1 && more, takes_less(s, n, old, lo, M.left(tk, carried(rest, tiles), car)),
        M.joined(e1, more,
          new_offer(L.full(old), old, {==}, item, L.use(q, item), spare(item, kc, ks), n, bd, rest, x, y, from, M.left(t30, topped(rest), top),
            own_row(item, bd, me <> rest, kc, ks, in, rc, rs2), Rate.refl(n)),
          offer_taken(rest, Nil{}, me <> bd, tiles, q, kc, ks, M.joined(a, lowers(bd, q, kc, ks), lo, lb), M.right(a, lowers(rest, q, kc, ks), low),
            M.right(t30, topped(rest), top), M.right(i, real(rest), re), M.right(tk, carried(rest, tiles), car),
            row_moves(x, y, from, item, old, bd, rest, M.Coal{}, kc, rc), row_moves(x, y, from, item, old, bd, rest, M.Sand{}, ks, rs2),
            offer_none(toned(rest, q, kc, ks), toned(me <> bd, q, kc, ks), tiles, q))))
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +rmore}:
      +n = new_of(item, old, q, kc, ks)
      +s = B.find(tiles, 0n, x, y)
      +me = {P.Inlet{x, y, from, item, old} : P.Inlet}
      +a = Rate.is_le(n, old)
      +t30 = Rate.is_le(old, E.thirty())
      +i = B.is_input(item)
      +tk = L.takes(s, old)
      +u = L.use(q, item)
      +e1 = Rate.is_le(old, r) || Rate.is_le(u, P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, bd, rest), item))
      +f1 = Rate.is_le(n, r)
      +f2 = Rate.is_le(u, P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, toned(bd, q, kc, ks), toned(rest, q, kc, ks)), item))
      +more = L.offer(rest, taken(toned(rest, q, kc, ks), rmore), me <> bd, tiles, q)
      +pmore = L.offer(toned(rest, q, kc, ks), rmore, toned(me <> bd, q, kc, ks), tiles, q)
      +lo = {M.left(a, lowers(rest, q, kc, ks), low) : Rate.Le(n, old)}
      +in = M.left(i, real(rest), re)
      +ok2 = M.right(L.takes(s, r), (f1 || f2) && pmore, ok)
      M.joined(L.takes(s, r), e1 && more, M.left(L.takes(s, r), (f1 || f2) && pmore, ok),
        M.joined(e1, more,
          old_offer(f1, n, r, {==}, f2, e1, M.left(f1 || f2, pmore, ok2),
            le => new_offer(L.full(old), old, {==}, item, u, spare(item, kc, ks), r, bd, rest, x, y, from, M.left(t30, topped(rest), top),
              own_row(item, bd, me <> rest, kc, ks, in, rc, rs2), le),
            h => total_offer(item, u, r, old, bd, rest, x, y, from, q, kc, ks, lb, M.right(a, lowers(rest, q, kc, ks), low), h)),
          offer_taken(rest, rmore, me <> bd, tiles, q, kc, ks, M.joined(a, lowers(bd, q, kc, ks), lo, lb), M.right(a, lowers(rest, q, kc, ks), low),
            M.right(t30, topped(rest), top), M.right(i, real(rest), re), M.right(tk, carried(rest, tiles), car),
            row_moves(x, y, from, item, old, bd, rest, M.Coal{}, kc, rc), row_moves(x, y, from, item, old, bd, rest, M.Sand{}, ks, rs2),
            M.right(f1 || f2, pmore, ok2))))

# ---- What the rules say of each inlet ----

# Its rate is at most 30, its item an input, its block takes it, and the block
# may be given any lower rate.
def Inlet_facts(+s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +r: Rate.Rate, +n: Rate.Rate) -> Data:
  M.Both(Rate.Le(r, E.thirty()), M.Both(M.Yes(B.is_input(item)), M.Both(M.Yes(L.takes(s, r)), M.Yes(B.inlet_at(s, b, x, y, from, item, n)))))

def inlet_facts(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +r: Rate.Rate, +n: Rate.Rate,
  +le: Rate.Le(n, r), +ok: M.Yes(B.inlet_at(s, b, x, y, from, item, r))) -> Inlet_facts(s, b, x, y, from, item, r, n):
  match s:
    case None{}:
      Empty.absurd(Inlet_facts(None{}, b, x, y, from, item, r, n), M.clash(ok))
    case Some{B.Spot{+k, B.Tile{+blk, +tx, +ty, +rot, +set, +to, +links}}}:
      +c1 = B.is_port(blk)
      +c2 = B.looks_out(b, x, y, from)
      +c3 = B.is_input(item)
      +c4 = Rate.is_le(r, B.carries(blk))
      +d4 = Rate.is_le(n, B.carries(blk))
      +o1 = M.right(c1, c2 && (c3 && c4), ok)
      +o2 = M.right(c2, c3 && c4, o1)
      +car = {M.right(c3, c4, o2) : Rate.Le(r, B.carries(blk))}
      (Rate.trans(r, B.carries(blk), E.thirty(), car, E.carries_least(blk)), (M.left(c3, c4, o2), (car,
        M.joined(c1, c2 && (c3 && d4), M.left(c1, c2 && (c3 && c4), ok), M.joined(c2, c3 && d4, M.left(c2, c3 && c4, o1),
          M.joined(c3, d4, M.left(c3, c4, o2), Rate.trans(n, r, B.carries(blk), le, car)))))))

def last_fact(-s: Maybe<&2, B.Spot>, -b: B.Bounds, -x: Nat, -y: Nat, -from: Game.Rot, -item: M.Item, -r: Rate.Rate, -n: Rate.Rate,
  f: Inlet_facts(s, b, x, y, from, item, r, n)) -> M.Yes(B.inlet_at(s, b, x, y, from, item, n)):
  (a, c, d, e) = f
  e

def topped_one(-s: Maybe<&2, B.Spot>, -b: B.Bounds, -x: Nat, -y: Nat, -from: Game.Rot, -item: M.Item, -r: Rate.Rate, -n: Rate.Rate,
  f: Inlet_facts(s, b, x, y, from, item, r, n)) -> M.Yes(Rate.is_le(r, E.thirty())):
  (a, c, d, e) = f
  a

def topped_ok(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds, +ok: M.Yes(B.inlets_ok(ins, ts, b))) -> M.Yes(topped(ins)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +s = B.find(ts, 0n, x, y)
      +a = B.inlet_at(s, b, x, y, from, item, r)
      M.joined(Rate.is_le(r, E.thirty()), topped(rest),
        topped_one(s, b, x, y, from, item, r, r, inlet_facts(s, b, x, y, from, item, r, r, Rate.refl(r), M.left(a, B.inlets_ok(rest, ts, b), ok))),
        topped_ok(rest, ts, b, M.right(a, B.inlets_ok(rest, ts, b), ok)))

def real_one(-s: Maybe<&2, B.Spot>, -b: B.Bounds, -x: Nat, -y: Nat, -from: Game.Rot, -item: M.Item, -r: Rate.Rate, -n: Rate.Rate,
  f: Inlet_facts(s, b, x, y, from, item, r, n)) -> M.Yes(B.is_input(item)):
  (a, c, d, e) = f
  c

def real_ok(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds, +ok: M.Yes(B.inlets_ok(ins, ts, b))) -> M.Yes(real(ins)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +s = B.find(ts, 0n, x, y)
      +a = B.inlet_at(s, b, x, y, from, item, r)
      M.joined(B.is_input(item), real(rest),
        real_one(s, b, x, y, from, item, r, r, inlet_facts(s, b, x, y, from, item, r, r, Rate.refl(r), M.left(a, B.inlets_ok(rest, ts, b), ok))),
        real_ok(rest, ts, b, M.right(a, B.inlets_ok(rest, ts, b), ok)))

def carried_one(-s: Maybe<&2, B.Spot>, -b: B.Bounds, -x: Nat, -y: Nat, -from: Game.Rot, -item: M.Item, -r: Rate.Rate, -n: Rate.Rate,
  f: Inlet_facts(s, b, x, y, from, item, r, n)) -> M.Yes(L.takes(s, r)):
  (a, c, d, e) = f
  d

def carried_ok(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds, +ok: M.Yes(B.inlets_ok(ins, ts, b))) -> M.Yes(carried(ins, ts)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +s = B.find(ts, 0n, x, y)
      +a = B.inlet_at(s, b, x, y, from, item, r)
      M.joined(L.takes(s, r), carried(rest, ts),
        carried_one(s, b, x, y, from, item, r, r, inlet_facts(s, b, x, y, from, item, r, r, Rate.refl(r), M.left(a, B.inlets_ok(rest, ts, b), ok))),
        carried_ok(rest, ts, b, M.right(a, B.inlets_ok(rest, ts, b), ok)))

def lower_ports(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds, +q: Rate.Request, +kc: Nat, +ks: Nat, +low: M.Yes(lowers(ins, q, kc, ks)),
  +ok: M.Yes(B.inlets_ok(ins, ts, b))) -> M.Yes(B.inlets_ok(toned(ins, q, kc, ks), ts, b)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +s = B.find(ts, 0n, x, y)
      +n = new_of(item, r, q, kc, ks)
      +a = B.inlet_at(s, b, x, y, from, item, r)
      +l = Rate.is_le(n, r)
      M.joined(B.inlet_at(s, b, x, y, from, item, n), B.inlets_ok(toned(rest, q, kc, ks), ts, b),
        last_fact(s, b, x, y, from, item, r, n, inlet_facts(s, b, x, y, from, item, r, n, M.left(l, lowers(rest, q, kc, ks), low), M.left(a, B.inlets_ok(rest, ts, b), ok))),
        lower_ports(rest, ts, b, q, kc, ks, M.right(l, lowers(rest, q, kc, ks), low), M.right(a, B.inlets_ok(rest, ts, b), ok)))

# ---- A design that can't be placed delivers nothing ----

def fault_of(s: B.State) -> Bool:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      fault

def faulty(x: B.Live) -> Bool:
  match x:
    case B.Live{m, s}:
      fault_of(s)

def Dead_after(m: B.Plant, r: B.After) -> Data:
  M.Both(M.Yes(faulty(B.after(m, r))), {M.silicon_in(B.report_of(r)) == 0n : Nat})

def close_dead(-m: B.Plant, p: B.Pour, -clock: Nat) -> Dead_after(m, B.close(p, clock, True{})):
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}:
      ({==}, {==})

def tick_dead(+m: B.Plant, s: B.State, e: M.Yes(fault_of(s))) -> Dead_after(m, B.tick(m, s)):
  match m s:
    case B.Plant{+parts, +feeds} B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = B.tick_of(B.later(clock), warm)
      +p = B.ran(parts, t, B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))
      %Equal.sym(Bool, fault, True{}, e) : Dead_after(B.Plant{parts, feeds}, B.close(p, B.later(clock), _))
      close_dead(B.Plant{parts, feeds}, p, B.later(clock))

def step_dead(x: B.Live, e: M.Yes(faulty(x))) -> M.Both(M.Yes(faulty(B.step(x))), {B.silicon(x) == 0n : Nat}):
  match x:
    case B.Live{+m, +s}:
      tick_dead(m, s, e)

def dead_makes_none(t: Nat, +x: B.Live, +e: M.Yes(faulty(x))) -> {C.made(~B.Live, ~B.step, ~B.silicon, t, x) == 0n : Nat}:
  match t:
    case 0n:
      {==}
    case 1n++p:
      +d = step_dead(x, e)
      %Equal.sym(Nat, B.silicon(x), 0n, E.second_of(M.Yes(faulty(B.step(x))), {B.silicon(x) == 0n : Nat}, d)) :
        {Nat.add(_, C.made(~B.Live, ~B.step, ~B.silicon, p, B.step(x))) == 0n : Nat}
      dead_makes_none(p, B.step(x), E.first_of(M.Yes(faulty(B.step(x))), {B.silicon(x) == 0n : Nat}, d))

def outgrown(+num: Nat, +c: Nat, +some: E.Pos(num), +le: M.Yes(Nat.is_le(Nat.mul(num, 1n+c), c))) -> Empty:
  A.lt_not_le(c, 1n+c, A.lt_succ(c), A.le_trans(1n+c, Nat.mul(num, 1n+c), c, A.le_mul_l(num, 1n+c, some), le))

def dead_is_idle(+r: Rate.Rate, +x: B.Live, +n: Nat, +some: E.Pos(Rate.num(r)), +e: M.Yes(faulty(x)),
  w: Service.delivers(~B.Live, ~B.step, ~B.silicon, r, x, n)) -> Empty:
  (+c, all) = w
  +t = {1n+c : Nat}
  outgrown(Rate.num(r), c, some,
    (%Equal.trans(Nat, Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, 0n)), c), Nat.add(Nat.mul(Rate.den(r), 0n), c), c,
        Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(Rate.den(r), z), c), Nat.mul(n, 0n), 0n, A.mul_zero(n)),
        Equal.cong(Nat, Nat, z => Nat.add(z, c), Nat.mul(Rate.den(r), 0n), 0n, A.mul_zero(Rate.den(r)))) : M.Yes(Nat.is_le(Nat.mul(Rate.num(r), t), _))
     %dead_makes_none(t, x, e) : M.Yes(Nat.is_le(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, _)), c)))
     %Service.copies_made(~B.Live, ~B.step, ~B.silicon, t, n, x) : M.Yes(Nat.is_le(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Rate.den(r), _), c)))
     A.le_of_covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Rate.den(r), Service.fleet_made(~B.Live, ~B.step, ~B.silicon, t, Service.copies(B.Live, n, x))), c), all(t))))

def tick_num(r: Rate.Rate, some: E.Pos(Rate.num(r))) -> E.Pos(Rate.num(Rate.per_tick(r))):
  match r:
    case Rate.Rate{a, b}:
      some

def fault_starts(s: B.Site, l: B.Luck, -m: B.Plant, a: Bool, -b: Bool, e: {a == False{} : Bool}) -> M.Yes(faulty(B.Live{m, B.start(s, l, Bool.not(a) || b)})):
  match s l a:
    case B.Site{places, feeds, nodes, own} B.Luck{orders, used} False{}:
      {==}
    case B.Site{places, feeds, nodes, own} B.Luck{orders, used} True{}:
      Empty.absurd(M.Yes(faulty(B.Live{m, B.start(B.Site{places, feeds, nodes, own}, B.Luck{orders, used}, Bool.not(True{}) || b)})), M.clash(Equal.sym(Bool, True{}, False{}, e)))

def unplaced(+d: B.Design, +l: B.Luck, +t: M.Timing, +e: {B.placed(d) == False{} : Bool}) -> M.Yes(faulty(B.init(B.Job{d, t, l}))):
  fault_starts(B.site(d), l, B.plant_of(B.site(d), t, l), B.placed(d), B.dock_short(B.site(d), l), e)

# A design that delivers silicon can be placed.
def placed_go(+q: Rate.Request, +d: B.Design, +n: Nat, +some: E.Pos(Rate.num(T.wanted_of(q))), +l: B.Luck,
  o: M.Yes(B.placed(d)) | {B.placed(d) == False{} : Bool}, w: L.delivers(B.init(B.Job{d, M.Nominal{}, l}), q, n)) -> M.Yes(B.placed(d)):
  match o:
    case Inl{y}:
      y
    case Inr{+e}:
      Empty.absurd(M.Yes(B.placed(d)), dead_is_idle(Rate.per_tick(T.wanted_of(q)), B.init(B.Job{d, M.Nominal{}, l}), n, tick_num(T.wanted_of(q), some),
        unplaced(d, l, M.Nominal{}, e), w))

# ---- A settled design draws no more than its budget ----

def den_one(same: Bool, r: Rate.Rate, +p: Nat) -> Bool:
  Bool.not(same) || Nat.is_eq(Rate.den(r), 1n+p)

# The inlets of i all have denominator 1 + p.
def one_den(ins: +List<P.Inlet>, +i: M.Item, +p: Nat) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      den_one(M.same_item(item, i), rate, p) && one_den(rest, i, p)

def num_sum(ins: +List<P.Inlet>, +i: M.Item) -> Nat:
  match ins:
    case Nil{}:
      0n
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      Nat.add(E.when(M.same_item(item, i), Rate.num(rate)), num_sum(rest, i))

def add_tops(+a: Nat, +b: Nat, +p: Nat, +t: Rate.Rate, +le: Rate.Le(Rate.Rate{b, p}, t)) -> Rate.Le(Rate.Rate{Nat.add(a, b), p}, Rate.add(Rate.Rate{a, p}, t)):
  +ra = {Rate.Rate{a, p} : Rate.Rate}
  +rb = {Rate.Rate{b, p} : Rate.Rate}
  Rate.trans(Rate.Rate{Nat.add(a, b), p}, Rate.add(ra, rb), Rate.add(ra, t),
    (%A.add_mul(a, b, 1n+p) : M.Yes(Nat.is_le(Nat.mul(Nat.add(a, b), Nat.mul(1n+p, 1n+p)), Nat.mul(_, 1n+p)))
     A.le_of_eq(Nat.mul(Nat.add(a, b), Nat.mul(1n+p, 1n+p)), Nat.mul(Nat.mul(Nat.add(a, b), 1n+p), 1n+p),
       Equal.sym(Nat, Nat.mul(Nat.mul(Nat.add(a, b), 1n+p), 1n+p), Nat.mul(Nat.add(a, b), Nat.mul(1n+p, 1n+p)), A.mul_assoc(Nat.add(a, b), 1n+p, 1n+p)))),
    Rate.add_mono(ra, ra, rb, t, Rate.refl(ra), le))

def sum_step(same: Bool, r: Rate.Rate, +p: Nat, +b: Nat, +t: Rate.Rate, +e: M.Yes(den_one(same, r, p)), +le: Rate.Le(Rate.Rate{b, p}, t)) ->
    Rate.Le(Rate.Rate{Nat.add(E.when(same, Rate.num(r)), b), p}, P.counted(same, r, t)):
  match same r:
    case False{} Rate.Rate{a, d}:
      le
    case True{} Rate.Rate{+a, +d}:
      %A.eq_of_is_eq(p, d, (%Equal.sym(Nat, p, d, A.succ_inj(p, d, Equal.sym(Nat, 1n+d, 1n+p, A.eq_of_is_eq(1n+d, 1n+p, e)))) : M.Yes(Nat.is_eq(_, d)); A.is_eq_refl(d))) :
        Rate.Le(Rate.Rate{Nat.add(a, b), p}, Rate.add(Rate.Rate{a, _}, t))
      add_tops(a, b, p, t, le)

def sum_low(ins: +List<P.Inlet>, +i: M.Item, +p: Nat, +e: M.Yes(one_den(ins, i, p))) -> Rate.Le(Rate.Rate{num_sum(ins, i), p}, P.total(ins, i)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      +a = den_one(M.same_item(item, i), r, p)
      sum_step(M.same_item(item, i), r, p, num_sum(rest, i), P.total(rest, i), M.left(a, one_den(rest, i, p), e), sum_low(rest, i, p, M.right(a, one_den(rest, i, p), e)))

# What the leads of the inlets bring.
def Led_all(+ls: +List<B.Lead>, +i: M.Item, +n: Nat, +p: Nat) -> Data:
  M.Both({E.lead_income(ls, i) == n : Nat}, M.Yes(E.lead_units(ls, i, Rate.den(Rate.per_tick(Rate.Rate{0n, p})))))

def tick_num_same(r: Rate.Rate) -> {Rate.num(Rate.per_tick(r)) == Rate.num(r) : Nat}:
  match r:
    case Rate.Rate{a, b}:
      {==}

def tick_den_same(same: Bool, r: Rate.Rate, +p: Nat, +e: M.Yes(den_one(same, r, p))) ->
    M.Yes(Bool.not(same) || Nat.is_eq(Rate.den(Rate.per_tick(r)), Rate.den(Rate.per_tick(Rate.Rate{0n, p})))):
  match same r:
    case False{} s:
      {==}
    case True{} Rate.Rate{a, +d}:
      %A.succ_inj(d, p, A.eq_of_is_eq(1n+d, 1n+p, e)) : M.Yes(Nat.is_eq(1n+Nat.add(d, Nat.mul(59n, 1n+d)), 1n+Nat.add(_, Nat.mul(59n, 1n+_))))
      A.is_eq_refl(1n+Nat.add(d, Nat.mul(59n, 1n+d)))

def led_step(+l: B.Lead, +item: M.Item, +r: Rate.Rate, br: E.Brings(l, item, r), +ls: +List<B.Lead>, +i: M.Item, +n: Nat, +p: Nat,
  +e: M.Yes(den_one(M.same_item(item, i), r, p)), h: Led_all(ls, i, n, p)) -> Led_all(l <> ls, i, Nat.add(E.when(M.same_item(item, i), Rate.num(r)), n), p):
  (+a, +b) = br
  (+c, +d) = h
  +u = Rate.den(Rate.per_tick(Rate.Rate{0n, p}))
  %a : M.Both({Nat.add(E.when(M.same_item(_, i), Rate.num(Rate.per_tick(E.lead_rate(l)))), E.lead_income(ls, i)) == Nat.add(E.when(M.same_item(item, i), Rate.num(r)), n) : Nat},
    M.Yes((Bool.not(M.same_item(_, i)) || Nat.is_eq(Rate.den(Rate.per_tick(E.lead_rate(l))), u)) && E.lead_units(ls, i, u)))
  %b : M.Both({Nat.add(E.when(M.same_item(item, i), Rate.num(Rate.per_tick(_))), E.lead_income(ls, i)) == Nat.add(E.when(M.same_item(item, i), Rate.num(r)), n) : Nat},
    M.Yes((Bool.not(M.same_item(item, i)) || Nat.is_eq(Rate.den(Rate.per_tick(_)), u)) && E.lead_units(ls, i, u)))
  ((%Equal.sym(Nat, Rate.num(Rate.per_tick(r)), Rate.num(r), tick_num_same(r)) :
      {Nat.add(E.when(M.same_item(item, i), _), E.lead_income(ls, i)) == Nat.add(E.when(M.same_item(item, i), Rate.num(r)), n) : Nat}
    Equal.cong(Nat, Nat, z => Nat.add(E.when(M.same_item(item, i), Rate.num(r)), z), E.lead_income(ls, i), n, c)),
   M.joined(Bool.not(M.same_item(item, i)) || Nat.is_eq(Rate.den(Rate.per_tick(r)), u), E.lead_units(ls, i, u), tick_den_same(M.same_item(item, i), r, p, e), d))

def led_join(+l: B.Led, +k: Nat, +rest: B.Leads, +i: M.Item, +n: Nat, +p: Nat, h: Led_all(E.lead_in(l) <> B.leads_of(rest), i, n, p)) ->
    Led_all(B.leads_of(B.join(l, k, rest)), i, n, p):
  %Equal.sym(+List<B.Lead>, B.leads_of(B.join(l, k, rest)), E.lead_in(l) <> B.leads_of(rest), E.join_leads(l, k, rest)) : Led_all(_, i, n, p)
  h

def leads_bring(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, +i: M.Item, +p: Nat, +e: M.Yes(one_den(ins, i, p))) ->
    Led_all(B.leads_of(B.leads(ins, ts, k)), i, num_sum(ins, i), p):
  match ins:
    case Nil{}:
      ({==}, {==})
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +en = B.entry_kind(s, from, r)
      +l = B.led(en, s, k, 4n+x, 4n+y, from, item, r)
      +a = den_one(M.same_item(item, i), r, p)
      led_join(l, k, B.leads(rest, ts, B.next(l, k)), i, Nat.add(E.when(M.same_item(item, i), Rate.num(r)), num_sum(rest, i)), p,
        led_step(E.lead_in(l), item, r, E.led_brings(en, s, k, 4n+x, 4n+y, from, item, r), B.leads_of(B.leads(rest, ts, B.next(l, k))), i, num_sum(rest, i), p,
          M.left(a, one_den(rest, i, p), e), leads_bring(rest, ts, B.next(l, k), i, p, M.right(a, one_den(rest, i, p), e))))

def feeds_led(+ls: +List<B.Lead>, +j: Nat, +i: M.Item, +n: Nat, +p: Nat, h: Led_all(ls, i, n, p)) ->
    M.Both({E.income(B.feeds_of(B.grouped(ls), j), i) == n : Nat}, M.Yes(E.in_units(B.feeds_of(B.grouped(ls), j), i, Rate.den(Rate.per_tick(Rate.Rate{0n, p}))))):
  (+a, +b) = h
  +u = Rate.den(Rate.per_tick(Rate.Rate{0n, p}))
  (Equal.trans(Nat, E.income(B.feeds_of(B.grouped(ls), j), i), E.lead_income(B.grouped(ls), i), n, E.feeds_income(B.grouped(ls), j, i),
    Equal.trans(Nat, E.lead_income(B.grouped(ls), i), E.lead_income(ls, i), n, E.grouped_income(ls, i), a)),
   E.feeds_units(B.grouped(ls), j, i, u, E.grouped_units(ls, i, u, b)))

def inlet_draws(l: B.Luck, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +dr: B.Drains, +grid: +List<Game.Link>, +t: M.Timing, +s: B.State, +n: Nat,
  +coal: Rate.Rate, +sand: Rate.Rate, +pc: Nat, +ps: Nat, +ec: M.Yes(one_den(ins, M.Coal{}, pc)), +es: M.Yes(one_den(ins, M.Sand{}, ps)),
  +lc: Rate.Le(Rate.scale(n, Rate.Rate{num_sum(ins, M.Coal{}), pc}), coal), +ls: Rate.Le(Rate.scale(n, Rate.Rate{num_sum(ins, M.Sand{}), ps}), sand)) ->
    E.Draws_both(B.Live{B.plant_of(B.site_of(ts, B.leads(ins, ts, B.tlen(ts)), dr, grid), t, l), s}, n, coal, sand):
  match l:
    case B.Luck{+orders, +used}:
      +ld = B.leads(ins, ts, B.tlen(ts))
      +j = Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr))))
      +feeds = B.feeds_of(B.grouped(B.leads_of(ld)), j)
      +places = B.places_of(B.site_of(ts, ld, dr, grid))
      +parts = B.trays(B.has_tray(places), B.parts(places, 0n, places, t, B.power(places, B.grid_nodes(grid, ts), B.grid_of(ld)), orders), places, orders)
      +hc = feeds_led(B.leads_of(ld), j, M.Coal{}, num_sum(ins, M.Coal{}), pc, leads_bring(ins, ts, B.tlen(ts), M.Coal{}, pc, ec))
      +hs = feeds_led(B.leads_of(ld), j, M.Sand{}, num_sum(ins, M.Sand{}), ps, leads_bring(ins, ts, B.tlen(ts), M.Sand{}, ps, es))
      +kc = {Rate.Rate{num_sum(ins, M.Coal{}), pc} : Rate.Rate}
      +ks = {Rate.Rate{num_sum(ins, M.Sand{}), ps} : Rate.Rate}
      (E.coal_rate(kc, parts, feeds, s, n, coal,
         E.first_of({E.income(feeds, M.Coal{}) == Rate.num(Rate.per_tick(kc)) : Nat}, M.Yes(E.in_units(feeds, M.Coal{}, Rate.den(Rate.per_tick(kc)))), hc),
         E.second_of({E.income(feeds, M.Coal{}) == Rate.num(Rate.per_tick(kc)) : Nat}, M.Yes(E.in_units(feeds, M.Coal{}, Rate.den(Rate.per_tick(kc)))), hc), lc),
       E.sand_rate(ks, parts, feeds, s, n, sand,
         E.first_of({E.income(feeds, M.Sand{}) == Rate.num(Rate.per_tick(ks)) : Nat}, M.Yes(E.in_units(feeds, M.Sand{}, Rate.den(Rate.per_tick(ks)))), hs),
         E.second_of({E.income(feeds, M.Sand{}) == Rate.num(Rate.per_tick(ks)) : Nat}, M.Yes(E.in_units(feeds, M.Sand{}, Rate.den(Rate.per_tick(ks)))), hs), ls))

# ---- Settling a working design ----

def some_one(c: Nat, -r: Rate.Rate, e: M.Yes(B.minimal(c, r))) -> {c == 1n+A.pred(c) : Nat}:
  match c:
    case 0n:
      Empty.absurd({0n == 1n+A.pred(0n) : Nat}, M.clash(e))
    case 1n+k:
      {==}

def enough_row(+ins: +List<P.Inlet>, +i: M.Item, +u: Rate.Rate, +ok: M.Yes(L.enough(ins, i, u))) -> Row(Nil{}, ins, i, others(ins, i)):
  +a = Rate.is_le(u, P.total(ins, i))
  +b = B.minimal(B.inlets_of(ins, i), u)
  +c = Nat.is_le(L.slack(ins, i), 1n)
  +o = M.right(a, b && c, ok)
  (some_one(B.inlets_of(ins, i), u, M.left(b, c, o)), M.right(b, c, o))

def enough_gaps(+ins: +List<P.Inlet>, +i: M.Item, +u: Rate.Rate, +top: M.Yes(topped(ins)), +ok: M.Yes(L.enough(ins, i, u))) -> M.Yes(gaps(ins, i, left_over(u, others(ins, i)))):
  +a = Rate.is_le(u, P.total(ins, i))
  +b = B.minimal(B.inlets_of(ins, i), u)
  +c = Nat.is_le(L.slack(ins, i), 1n)
  gaps_ok(ins, i, u, M.left(a, b && c, ok), M.right(b, c, M.right(a, b && c, ok)), top)

def enough_lowers(+ins: +List<P.Inlet>, +q: Rate.Request, +top: M.Yes(topped(ins)), +re: M.Yes(real(ins)),
  +oc: M.Yes(L.enough(ins, M.Coal{}, L.use(q, M.Coal{}))), +os: M.Yes(L.enough(ins, M.Sand{}, L.use(q, M.Sand{})))) ->
    M.Yes(lowers(ins, q, others(ins, M.Coal{}), others(ins, M.Sand{}))):
  lowers_ok(ins, q, others(ins, M.Coal{}), others(ins, M.Sand{}), re, enough_gaps(ins, M.Coal{}, L.use(q, M.Coal{}), top, oc), enough_gaps(ins, M.Sand{}, L.use(q, M.Sand{}), top, os))

def rot_self(d: Game.Rot) -> M.Yes(P.same_rot(d, d)):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def inlets_same(xs: +List<P.Inlet>) -> M.Yes(same_inlets(xs, xs)):
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      M.joined(Nat.is_eq(x, x) && (Nat.is_eq(y, y) && (P.same_rot(from, from) && (M.same_item(item, item) && M.same_rate(r, r)))), same_inlets(rest, rest),
        M.joined(Nat.is_eq(x, x), Nat.is_eq(y, y) && (P.same_rot(from, from) && (M.same_item(item, item) && M.same_rate(r, r))), M.nat_same(x),
          M.joined(Nat.is_eq(y, y), P.same_rot(from, from) && (M.same_item(item, item) && M.same_rate(r, r)), M.nat_same(y),
            M.joined(P.same_rot(from, from), M.same_item(item, item) && M.same_rate(r, r), rot_self(from),
              M.joined(M.same_item(item, item), M.same_rate(r, r), M.item_same(item), M.rate_same(r))))), inlets_same(rest))

def settle_twice(+ins: +List<P.Inlet>, +q: Rate.Request, +low: M.Yes(lowers(ins, q, others(ins, M.Coal{}), others(ins, M.Sand{})))) ->
    M.Yes(same_inlets(settle(settle(ins, q), q), settle(ins, q))):
  +kc = others(ins, M.Coal{})
  +ks = others(ins, M.Sand{})
  +t = toned(ins, q, kc, ks)
  %Equal.sym(Nat, B.inlets_of(t, M.Coal{}), B.inlets_of(ins, M.Coal{}), toned_count(ins, q, kc, ks, M.Coal{})) : M.Yes(same_inlets(toned(t, q, A.pred(_), others(t, M.Sand{})), t))
  %Equal.sym(Nat, B.inlets_of(t, M.Sand{}), B.inlets_of(ins, M.Sand{}), toned_count(ins, q, kc, ks, M.Sand{})) : M.Yes(same_inlets(toned(t, q, kc, A.pred(_)), t))
  %Equal.sym(+List<P.Inlet>, toned(t, q, kc, ks), t, toned_twice(ins, q, kc, ks, low)) : M.Yes(same_inlets(_, t))
  inlets_same(t)

def count_minimal(+ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat, +i: M.Item, +b: Rate.Rate, +ok: M.Yes(B.minimal(B.inlets_of(ins, i), b))) ->
    M.Yes(B.minimal(B.inlets_of(toned(ins, q, kc, ks), i), b)):
  %Equal.sym(Nat, B.inlets_of(toned(ins, q, kc, ks), i), B.inlets_of(ins, i), toned_count(ins, q, kc, ks, i)) : M.Yes(B.minimal(_, b))
  ok

def tone_den(b: Bool, u: Rate.Rate, +k: Nat) -> M.Yes(Nat.is_eq(Rate.den(tone(b, u, k)), 1n+A.pred(Rate.den(u)))):
  match b u:
    case True{} Rate.Rate{a, +p}:
      A.is_eq_refl(1n+p)
    case False{} Rate.Rate{a, +p}:
      A.is_eq_refl(1n+p)

def den_at(item: M.Item, i: M.Item, +r: Rate.Rate, +q: Rate.Request, +kc: Nat, +ks: Nat) ->
    M.Yes(den_one(M.same_item(item, i), new_of(item, r, q, kc, ks), A.pred(Rate.den(L.use(q, i))))):
  match item i:
    case M.Coal{} M.Coal{}:
      tone_den(L.full(r), L.use(q, M.Coal{}), kc)
    case M.Sand{} M.Sand{}:
      tone_den(L.full(r), L.use(q, M.Sand{}), ks)
    case M.Silicon{} M.Silicon{}:
      tone_den(L.full(r), L.use(q, M.Silicon{}), ks)
    case M.Coal{} M.Sand{}:
      {==}
    case M.Coal{} M.Silicon{}:
      {==}
    case M.Sand{} M.Coal{}:
      {==}
    case M.Sand{} M.Silicon{}:
      {==}
    case M.Silicon{} M.Coal{}:
      {==}
    case M.Silicon{} M.Sand{}:
      {==}

def toned_den(ins: +List<P.Inlet>, +q: Rate.Request, +kc: Nat, +ks: Nat, +i: M.Item) -> M.Yes(one_den(toned(ins, q, kc, ks), i, A.pred(Rate.den(L.use(q, i))))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      +p = A.pred(Rate.den(L.use(q, i)))
      M.joined(den_one(M.same_item(item, i), new_of(item, r, q, kc, ks), p), one_den(toned(rest, q, kc, ks), i, p), den_at(item, i, r, q, kc, ks), toned_den(rest, q, kc, ks, i))

# ---- Equal inlets ----

def inlet_sound(a: P.Inlet, b: P.Inlet, +e: M.Yes(same_inlet(a, b))) -> {a == b : P.Inlet}:
  match a b:
    case P.Inlet{+x, +y, +from, +item, +r} P.Inlet{+u, +v, +side, +thing, +s}:
      +c1 = Nat.is_eq(x, u)
      +c2 = Nat.is_eq(y, v)
      +c3 = P.same_rot(from, side)
      +c4 = M.same_item(item, thing)
      +c5 = M.same_rate(r, s)
      +e1 = M.right(c1, c2 && (c3 && (c4 && c5)), e)
      +e2 = M.right(c2, c3 && (c4 && c5), e1)
      +e3 = M.right(c3, c4 && c5, e2)
      %A.eq_of_is_eq(x, u, M.left(c1, c2 && (c3 && (c4 && c5)), e)) : {P.Inlet{x, y, from, item, r} == P.Inlet{_, v, side, thing, s} : P.Inlet}
      %A.eq_of_is_eq(y, v, M.left(c2, c3 && (c4 && c5), e1)) : {P.Inlet{x, y, from, item, r} == P.Inlet{x, _, side, thing, s} : P.Inlet}
      %E.rot_sound(from, side, M.left(c3, c4 && c5, e2)) : {P.Inlet{x, y, from, item, r} == P.Inlet{x, y, _, thing, s} : P.Inlet}
      %M.item_sound(item, thing, M.left(c4, c5, e3)) : {P.Inlet{x, y, from, item, r} == P.Inlet{x, y, from, _, s} : P.Inlet}
      %M.rate_sound(r, s, M.right(c4, c5, e3)) : {P.Inlet{x, y, from, item, r} == P.Inlet{x, y, from, item, _} : P.Inlet}
      {==}

def inlets_sound(xs: +List<P.Inlet>, ys: +List<P.Inlet>, +e: M.Yes(same_inlets(xs, ys))) -> {xs == ys : +List<P.Inlet>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Con{+a, +r} Con{+b, +s}:
      %inlet_sound(a, b, M.left(same_inlet(a, b), same_inlets(r, s), e)) : {a <> r == _ <> s : +List<P.Inlet>}
      Equal.cong(+List<P.Inlet>, +List<P.Inlet>, t => a <> t, r, s, inlets_sound(r, s, M.right(same_inlet(a, b), same_inlets(r, s), e)))
    case Nil{} Con{b, s}:
      Empty.absurd({Nil{} == b <> s : +List<P.Inlet>}, M.clash(e))
    case Con{a, r} Nil{}:
      Empty.absurd({a <> r == Nil{} : +List<P.Inlet>}, M.clash(e))

# ---- A working design with settled rates stands ----

# What the rules give of a design of k + 1 copies.
def Settles(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +q: Rate.Request) -> Data:
  M.Both(M.Yes(lowers(ins, q, others(ins, M.Coal{}), others(ins, M.Sand{}))), M.Both(M.Yes(topped(ins)), M.Both(M.Yes(real(ins)), M.Yes(carried(ins, ts)))))

def settles(+lw: Nat, +lh: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate,
  +ok: M.Yes(L.legal(B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, Rate.Request{w, cb, sb}))) -> Settles(ins, ts, Rate.Request{w, cb, sb}):
  +d = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
  +q = {Rate.Request{w, cb, sb} : Rate.Request}
  +ec = L.enough(ins, M.Coal{}, w)
  +es = L.enough(ins, M.Sand{}, Rate.scale(2n, w))
  +ok2 = M.right(B.legal(d, q), ec && es, ok)
  +p3 = E.port_three(ts, ins, outs, grid, cb, sb, w, lw, lh, M.right(B.placed(d), B.ports_ok(d, q), M.left(B.legal(d, q), ec && es, ok)))
  +top = topped_ok(ins, ts, B.bounds(ts), p3)
  +re = real_ok(ins, ts, B.bounds(ts), p3)
  (enough_lowers(ins, q, top, re, M.left(ec, es, ok2), M.right(ec, es, ok2)), (top, (re, carried_ok(ins, ts, B.bounds(ts), p3))))

def new_legal(+lw: Nat, +lh: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate,
  +ok: M.Yes(L.legal(B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, Rate.Request{w, cb, sb})),
  +pl: M.Yes(B.placed(B.Design{B.Layout{lw, lh, ts}, settle(ins, Rate.Request{w, cb, sb}), outs, grid})), s: Settles(ins, ts, Rate.Request{w, cb, sb})) ->
    M.Yes(L.legal(B.Design{B.Layout{lw, lh, ts}, settle(ins, Rate.Request{w, cb, sb}), outs, grid}, Rate.Request{w, cb, sb})):
  (+low, +top, more) = s
  +q = {Rate.Request{w, cb, sb} : Rate.Request}
  +kc = others(ins, M.Coal{})
  +ks = others(ins, M.Sand{})
  +ns = toned(ins, q, kc, ks)
  +d = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
  +d2 = {B.Design{B.Layout{lw, lh, ts}, ns, outs, grid} : B.Design}
  +b = B.bounds(ts)
  +us = Rate.scale(2n, w)
  +ec = L.enough(ins, M.Coal{}, w)
  +es = L.enough(ins, M.Sand{}, us)
  +ok1 = M.left(B.legal(d, q), ec && es, ok)
  +ok2 = M.right(B.legal(d, q), ec && es, ok)
  +po = M.right(B.placed(d), B.ports_ok(d, q), ok1)
  M.joined(B.legal(d2, q), L.enough(ns, M.Coal{}, w) && L.enough(ns, M.Sand{}, us),
    M.joined(B.placed(d2), B.ports_ok(d2, q), pl,
      E.swap_ports(B.box_ok(b), Nat.is_lt(0n, B.smelters(ts)), B.some_outlet(outs), B.inlets_ok(ins, ts, b), B.outlets_ok(outs, ts, b),
        Rate.is_le(P.total(ins, M.Coal{}), cb), Rate.is_le(P.total(ins, M.Sand{}), sb), B.minimal(B.inlets_of(ins, M.Coal{}), cb),
        B.minimal(B.inlets_of(ins, M.Sand{}), sb), B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts)),
        B.inlets_ok(ns, ts, b), Rate.is_le(P.total(ns, M.Coal{}), cb), Rate.is_le(P.total(ns, M.Sand{}), sb),
        B.minimal(B.inlets_of(ns, M.Coal{}), cb), B.minimal(B.inlets_of(ns, M.Sand{}), sb), po,
        lower_ports(ins, ts, b, q, kc, ks, low, E.port_three(ts, ins, outs, grid, cb, sb, w, lw, lh, po)),
        Rate.trans(P.total(ns, M.Coal{}), P.total(ins, M.Coal{}), cb, toned_below(ins, q, kc, ks, M.Coal{}, low), E.port_five(ts, ins, outs, grid, cb, sb, w, lw, lh, po)),
        Rate.trans(P.total(ns, M.Sand{}), P.total(ins, M.Sand{}), sb, toned_below(ins, q, kc, ks, M.Sand{}, low), E.port_six(ts, ins, outs, grid, cb, sb, w, lw, lh, po)),
        count_minimal(ins, q, kc, ks, M.Coal{}, cb, E.port_seven(ts, ins, outs, grid, cb, sb, w, lw, lh, po)),
        count_minimal(ins, q, kc, ks, M.Sand{}, sb, E.port_eight(ts, ins, outs, grid, cb, sb, w, lw, lh, po)))),
    M.joined(L.enough(ns, M.Coal{}, w), L.enough(ns, M.Sand{}, us),
      toned_enough(ins, q, kc, ks, M.Coal{}, low, top, some_one(B.inlets_of(ins, M.Coal{}), w,
        M.left(B.minimal(B.inlets_of(ins, M.Coal{}), w), Nat.is_le(L.slack(ins, M.Coal{}), 1n), M.right(Rate.is_le(w, P.total(ins, M.Coal{})), B.minimal(B.inlets_of(ins, M.Coal{}), w) && Nat.is_le(L.slack(ins, M.Coal{}), 1n), M.left(ec, es, ok2)))), M.left(ec, es, ok2)),
      toned_enough(ins, q, kc, ks, M.Sand{}, low, top, some_one(B.inlets_of(ins, M.Sand{}), us,
        M.left(B.minimal(B.inlets_of(ins, M.Sand{}), us), Nat.is_le(L.slack(ins, M.Sand{}), 1n), M.right(Rate.is_le(us, P.total(ins, M.Sand{})), B.minimal(B.inlets_of(ins, M.Sand{}), us) && Nat.is_le(L.slack(ins, M.Sand{}), 1n), M.right(ec, es, ok2)))), M.right(ec, es, ok2))))

def settled_offers(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +q: Rate.Request, s: Settles(ins, ts, q), +oc: M.Yes(L.enough(ins, M.Coal{}, L.use(q, M.Coal{}))),
  +os: M.Yes(L.enough(ins, M.Sand{}, L.use(q, M.Sand{}))), +rs: +List<Rate.Rate>, +ok: M.Yes(L.offer(settle(ins, q), rs, Nil{}, ts, q))) ->
    M.Yes(L.offer(ins, taken(settle(ins, q), rs), Nil{}, ts, q)):
  (+low, +top, +re, car) = s
  offer_taken(ins, rs, Nil{}, ts, q, others(ins, M.Coal{}), others(ins, M.Sand{}), {==}, low, top, re, car,
    enough_row(ins, M.Coal{}, L.use(q, M.Coal{}), oc), enough_row(ins, M.Sand{}, L.use(q, M.Sand{}), os), ok)

def keeps_settled(+w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +lw: Nat, +lh: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat,
  +s: Settles(ins, ts, share_of(Rate.Request{w, cb, sb}, n)),
  +oc: M.Yes(L.enough(ins, M.Coal{}, L.use(share_of(Rate.Request{w, cb, sb}, n), M.Coal{}))),
  +os: M.Yes(L.enough(ins, M.Sand{}, L.use(share_of(Rate.Request{w, cb, sb}, n), M.Sand{}))),
  keeps: E.Keeps(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, n)) ->
    E.Keeps(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid}, n):
  +q = share_of(Rate.Request{w, cb, sb}, n)
  +ns = settle(ins, q)
  +rs => +ok => +l => E.lasts(w, cb, sb, B.Layout{lw, lh, ts}, ins, outs, grid, n, taken(ns, rs), L.refit(ns, rs),
    refit_taken(ins, rs, q, others(ins, M.Coal{}), others(ins, M.Sand{})), q,
    settled_offers(ins, ts, q, s, oc, os, rs, ok), keeps, l)

def first_goes(+w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +lw: Nat, +lh: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat, +l: B.Luck,
  keeps: E.Keeps(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, n)) -> E.Goes(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, n, l):
  E.lasts(w, cb, sb, B.Layout{lw, lh, ts}, ins, outs, grid, n, Nil{}, ins, E.refit_none(ins), share_of(Rate.Request{w, cb, sb}, n),
    offer_none(ins, Nil{}, ts, share_of(Rate.Request{w, cb, sb}, n)), keeps, l)

def goes_not_dead(+q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, +some: E.Pos(Rate.num(T.wanted_of(q))), +e: {B.placed(d) == False{} : Bool}, g: E.Goes(q, d, n, l)) -> Empty:
  (a, b) = g
  dead_is_idle(Rate.per_tick(T.wanted_of(q)), B.init(B.Job{d, M.Nominal{}, l}), n, tick_num(T.wanted_of(q), some), unplaced(d, l, M.Nominal{}, e), a)

# ---- A rule for the supply ----
# A design works if it is legal, runs, and keeps running however it is supplied.
# What "however" means is a rule: K(q, d, n) for n copies of d and the request q.
# The law's own rule is L.keeps in the file's order. Four things are asked of a
# rule, and everything below holds for each rule that has them:
#   strict:  K(q, d, n) implies L.keeps(L.Filed{}, q, d, n);
#   settles: if d is legal and K holds, K holds for d with its inlet rates settled;
#   same:    K holds for each design that runs exactly like d (Same);
#   decide:  K can be decided for the legal, settled designs of one finite class.

def Lawful(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  L.keeps(L.Filed{}, q, d, n)

def rates_settled(+q: Rate.Request, +d: B.Design, +n: Nat) -> B.Design:
  with_rates(d, share_of(q, n))

# A legal, settled design that keeps the rule.
def Stands_by(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, +q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(settled(q, d, n)) & (M.Yes(L.legal(d, share_of(q, n))) & K(q, d, n))

def settle_go(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, ~strict: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> K(q, d, n) -> Lawful(q, d, n),
  +w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +lw: Nat, +lh: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat,
  +some: E.Pos(Rate.num(w)), +ok: M.Yes(L.legal(B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, share_of(Rate.Request{w, cb, sb}, n))),
  +s: Settles(ins, ts, share_of(Rate.Request{w, cb, sb}, n)),
  o: M.Yes(B.placed(B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid})) |
    {B.placed(B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid}) == False{} : Bool},
  keeps: K(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid}, n)) ->
    Stands_by(K, Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid}, n):
  match o:
    case Inl{+pl}:
      +j = Nat.sub(n, 1n)
      (settle_twice(ins, share_of(Rate.Request{w, cb, sb}, n), E.first_of(M.Yes(lowers(ins, share_of(Rate.Request{w, cb, sb}, n), others(ins, M.Coal{}), others(ins, M.Sand{}))),
         M.Both(M.Yes(topped(ins)), M.Both(M.Yes(real(ins)), M.Yes(carried(ins, ts)))), s)),
       new_legal(lw, lh, ts, ins, outs, grid, M.share(w, j), M.share(cb, j), M.share(sb, j), ok, pl, s), keeps)
    case Inr{+e}:
      +d2 = {B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid} : B.Design}
      +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
      Empty.absurd(Stands_by(K, Rate.Request{w, cb, sb}, d2, n), goes_not_dead(Rate.Request{w, cb, sb}, d2, n, l, some, e,
        first_goes(w, cb, sb, lw, lh, ts, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid, n, l, strict(Rate.Request{w, cb, sb}, d2, n, keeps))))

# The inlet rates may be chosen from q and the number of copies alone, however
# many inlets an item has.
law settle_by:
  for ~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type
  for ~strict: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> K(q, d, n) -> Lawful(q, d, n)
  for ~settled_too: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> @+ok:M.Yes(L.legal(d, share_of(q, n))) -> K(q, d, n) -> K(q, rates_settled(q, d, n), n)
  for q: Rate.Request
  for d: B.Design
  for +n: Nat
  for +some: E.Pos(Rate.num(T.wanted_of(q)))
  for +ok: M.Yes(L.legal(d, share_of(q, n)))
  for k: K(q, d, n)
  Stands_by(K, q, with_rates(d, share_of(q, n)), n)

def settle_by(K, strict, settled_too, q, d, n, some, ok, k):
  match q d:
    case Rate.Request{+wa, +cb, +sb} B.Design{B.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +j = Nat.sub(n, 1n)
      +q0 = {Rate.Request{wa, cb, sb} : Rate.Request}
      +d0 = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
      +d2 = {B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(q0, n)), outs, grid} : B.Design}
      settle_go(~K, ~strict, wa, cb, sb, lw, lh, ts, ins, outs, grid, n, some, ok,
        settles(lw, lh, ts, ins, outs, grid, M.share(wa, j), M.share(cb, j), M.share(sb, j), ok), F.cases(B.placed(d2)), settled_too(q0, d0, n, ok, k))

# The law's own rule settles.
def lawful_settles(q: Rate.Request, d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, share_of(q, n))), keeps: Lawful(q, d, n)) -> Lawful(q, rates_settled(q, d, n), n):
  match q d:
    case Rate.Request{+wa, +cb, +sb} B.Design{B.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +j = Nat.sub(n, 1n)
      +q0 = {Rate.Request{wa, cb, sb} : Rate.Request}
      +d0 = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
      +ec = L.enough(ins, M.Coal{}, M.share(wa, j))
      +es = L.enough(ins, M.Sand{}, Rate.scale(2n, M.share(wa, j)))
      +ok2 = M.right(B.legal(d0, share_of(q0, n)), ec && es, ok)
      keeps_settled(wa, cb, sb, lw, lh, ts, ins, outs, grid, n, settles(lw, lh, ts, ins, outs, grid, M.share(wa, j), M.share(cb, j), M.share(sb, j), ok),
        M.left(ec, es, ok2), M.right(ec, es, ok2), keeps)

def lawful_settled(+q: Rate.Request, +d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, share_of(q, n))), k: Lawful(q, d, n)) -> Lawful(q, rates_settled(q, d, n), n):
  lawful_settles(q, d, n, ok, k)

def lawful_strict(+q: Rate.Request, +d: B.Design, +n: Nat, k: Lawful(q, d, n)) -> Lawful(q, d, n):
  k

def lawful_settle(+q: Rate.Request, +d: B.Design, +n: Nat, +some: E.Pos(Rate.num(T.wanted_of(q))), +ok: M.Yes(L.legal(d, share_of(q, n))), k: Lawful(q, d, n)) ->
    Stands_by(Lawful, q, with_rates(d, share_of(q, n)), n):
  settle_by(~Lawful, ~lawful_strict, ~lawful_settled, q, d, n, some, ok, k)

# ---- A design that stands works ----

def den_kept(+ins: +List<P.Inlet>, +q: Rate.Request, +i: M.Item, +e: M.Yes(same_inlets(settle(ins, q), ins))) -> M.Yes(one_den(ins, i, A.pred(Rate.den(L.use(q, i))))):
  %inlets_sound(settle(ins, q), ins, e) : M.Yes(one_den(_, i, A.pred(Rate.den(L.use(q, i)))))
  toned_den(ins, q, others(ins, M.Coal{}), others(ins, M.Sand{}), i)

def item_budget(+ins: +List<P.Inlet>, +i: M.Item, +p: Nat, +n: Nat, +pos: E.Pos(n), +b: Rate.Rate, +e: M.Yes(one_den(ins, i, p)),
  +le: Rate.Le(P.total(ins, i), M.share(b, Nat.sub(n, 1n)))) -> Rate.Le(Rate.scale(n, Rate.Rate{num_sum(ins, i), p}), b):
  E.all_copies(n, pos, Rate.Rate{num_sum(ins, i), p}, b, Rate.trans(Rate.Rate{num_sum(ins, i), p}, P.total(ins, i), M.share(b, Nat.sub(n, 1n)), sum_low(ins, i, p, e), le))

def stands_go(+w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +lw: Nat, +lh: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat, +pos: E.Pos(n),
  +e: M.Yes(settled(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, n)),
  +ok: M.Yes(L.legal(B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, share_of(Rate.Request{w, cb, sb}, n))),
  one: E.Keeps(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, n),
  two: E.Keeps(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, n)) ->
    L.works(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, n):
  +j = Nat.sub(n, 1n)
  +q = share_of(Rate.Request{w, cb, sb}, n)
  +d = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
  +us = B.shift(ts)
  +pc = A.pred(Rate.den(L.use(q, M.Coal{})))
  +ps = A.pred(Rate.den(L.use(q, M.Sand{})))
  +dc = den_kept(ins, q, M.Coal{}, e)
  +ds = den_kept(ins, q, M.Sand{}, e)
  +po = M.right(B.placed(d), B.ports_ok(d, q), M.left(B.legal(d, q), L.enough(ins, M.Coal{}, M.share(w, j)) && L.enough(ins, M.Sand{}, Rate.scale(2n, M.share(w, j))), ok))
  (ok, (+l => E.serves_from(w, cb, sb, d, n, l, first_goes(w, cb, sb, lw, lh, ts, ins, outs, grid, n, l, one),
      inlet_draws(l, us, ins, B.drains(outs, us), grid, M.Nominal{}, B.start(B.site(d), l, Bool.not(B.placed(d)) || B.dock_short(B.site(d), l)), n, cb, sb, pc, ps, dc, ds,
        item_budget(ins, M.Coal{}, pc, n, pos, cb, dc, E.port_five(ts, ins, outs, grid, M.share(cb, j), M.share(sb, j), M.share(w, j), lw, lh, po)),
        item_budget(ins, M.Sand{}, ps, n, pos, sb, ds, E.port_six(ts, ins, outs, grid, M.share(cb, j), M.share(sb, j), M.share(w, j), lw, lh, po)))), two))

law stands_work:
  for q: Rate.Request
  for d: B.Design
  for +n: Nat
  for +pos: E.Pos(n)
  for one: Stands(q, d, n)
  for two: Stands(q, d, n)
  L.works(q, d, n)

def stands_work(q, d, n, pos, one, two):
  match q d:
    case Rate.Request{+w, +cb, +sb} B.Design{B.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      (+e, +ok, k1) = one
      (e2, ok2, k2) = two
      stands_go(w, cb, sb, lw, lh, ts, ins, outs, grid, n, pos, e, ok, k1, k2)

# ---- The finite table of rates ----

# What an inlet may have to bring if a copy uses u of its item and there are at most m inlets.
def rests(+u: Rate.Rate, m: Nat) -> +List<Rate.Rate>:
  match m:
    case 0n:
      [whole(u)]
    case 1n++j:
      left_over(u, j) <> rests(u, j)

def copy_rates(+q: Rate.Request, +m: Nat) -> +List<Rate.Rate>:
  List.append(&2, Rate.Rate, rests(L.use(q, M.Coal{}), m), rests(L.use(q, M.Sand{}), m))

# The rates of settled designs, for 1 to `limit` copies and at most m inlets an item.
def rates_upto(+q: Rate.Request, +m: Nat, limit: Nat) -> +List<Rate.Rate>:
  match limit:
    case 0n:
      Nil{}
    case 1n++k:
      List.append(&2, Rate.Rate, copy_rates(M.split(q, k), m), rates_upto(q, m, k))

def rate_table(+q: Rate.Request, +limit: Nat) -> +List<Rate.Rate>:
  rates_upto(q, E.slots(q), limit)

def rest_in_go(+u: Rate.Rate, +p: Nat, +j: Nat, +lt: M.Yes(Nat.is_lt(j, 1n+p)), o: {j == p : Nat} | ({j == p : Nat} -> Empty),
  next: M.Yes(Nat.is_lt(j, p)) -> M.Yes(E.rate_in(rests(u, p), left_over(u, j)))) -> M.Yes(E.rate_in(rests(u, 1n+p), left_over(u, j))):
  match o:
    case Inl{+e}:
      %e : M.Yes(E.rate_in(left_over(u, _) <> rests(u, p), left_over(u, j)))
      E.head_in(left_over(u, j), rests(u, p))
    case Inr{ne}:
      E.tail_in(left_over(u, p), rests(u, p), left_over(u, j), next(E.below_top(j, p, lt, ne)))

def rest_in(+u: Rate.Rate, m: Nat, +j: Nat, +lt: M.Yes(Nat.is_lt(j, m))) -> M.Yes(E.rate_in(rests(u, m), left_over(u, j))):
  match m:
    case 0n:
      Empty.absurd(M.Yes(E.rate_in(rests(u, 0n), left_over(u, j))), A.not_lt_zero(j, lt))
    case 1n++p:
      rest_in_go(u, p, j, lt, A.dec_eq(j, p), +h => rest_in(u, p, j, h))

def whole_in(+u: Rate.Rate, m: Nat) -> M.Yes(E.rate_in(rests(u, m), whole(u))):
  match m:
    case 0n:
      E.head_in(whole(u), Nil{})
    case 1n++p:
      E.tail_in(left_over(u, p), rests(u, p), whole(u), whole_in(u, p))

def tone_in(b: Bool, +u: Rate.Rate, +m: Nat, +j: Nat, +lt: M.Yes(Nat.is_lt(j, m))) -> M.Yes(E.rate_in(rests(u, m), tone(b, u, j))):
  match b:
    case True{}:
      whole_in(u, m)
    case False{}:
      rest_in(u, m, j, lt)

def copy_in(item: M.Item, +r: Rate.Rate, +q: Rate.Request, +m: Nat, +kc: Nat, +ks: Nat, +re: M.Yes(B.is_input(item)), +lc: M.Yes(Nat.is_lt(kc, m)), +ls: M.Yes(Nat.is_lt(ks, m))) ->
    M.Yes(E.rate_in(copy_rates(q, m), new_of(item, r, q, kc, ks))):
  match item:
    case M.Coal{}:
      E.rate_left(rests(L.use(q, M.Coal{}), m), rests(L.use(q, M.Sand{}), m), new_of(M.Coal{}, r, q, kc, ks), tone_in(L.full(r), L.use(q, M.Coal{}), m, kc, lc))
    case M.Sand{}:
      E.rate_right(rests(L.use(q, M.Coal{}), m), rests(L.use(q, M.Sand{}), m), new_of(M.Sand{}, r, q, kc, ks), tone_in(L.full(r), L.use(q, M.Sand{}), m, ks, ls))
    case M.Silicon{}:
      Empty.absurd(M.Yes(E.rate_in(copy_rates(q, m), new_of(M.Silicon{}, r, q, kc, ks))), M.clash(re))

def upto_go(+q: Rate.Request, +m: Nat, +p: Nat, +k: Nat, +r: Rate.Rate, +lt: M.Yes(Nat.is_lt(k, 1n+p)), +ok: M.Yes(E.rate_in(copy_rates(M.split(q, k), m), r)),
  o: {k == p : Nat} | ({k == p : Nat} -> Empty), next: M.Yes(Nat.is_lt(k, p)) -> M.Yes(E.rate_in(rates_upto(q, m, p), r))) -> M.Yes(E.rate_in(rates_upto(q, m, 1n+p), r)):
  match o:
    case Inl{+e}:
      E.rate_left(copy_rates(M.split(q, p), m), rates_upto(q, m, p), r, (%e : M.Yes(E.rate_in(copy_rates(M.split(q, _), m), r)); ok))
    case Inr{ne}:
      E.rate_right(copy_rates(M.split(q, p), m), rates_upto(q, m, p), r, next(E.below_top(k, p, lt, ne)))

def upto_in(+q: Rate.Request, +m: Nat, limit: Nat, +k: Nat, +r: Rate.Rate, +lt: M.Yes(Nat.is_lt(k, limit)), +ok: M.Yes(E.rate_in(copy_rates(M.split(q, k), m), r))) ->
    M.Yes(E.rate_in(rates_upto(q, m, limit), r)):
  match limit:
    case 0n:
      Empty.absurd(M.Yes(E.rate_in(rates_upto(q, m, 0n), r)), A.not_lt_zero(k, lt))
    case 1n++p:
      upto_go(q, m, p, k, r, lt, ok, A.dec_eq(k, p), +h => upto_in(q, m, p, k, r, h, ok))

def toned_in(ins: +List<P.Inlet>, +q: Rate.Request, +m: Nat, +limit: Nat, +k: Nat, +kc: Nat, +ks: Nat, +re: M.Yes(real(ins)), +lt: M.Yes(Nat.is_lt(k, limit)),
  +lc: M.Yes(Nat.is_lt(kc, m)), +ls: M.Yes(Nat.is_lt(ks, m))) -> M.Yes(E.rates_in(toned(ins, M.split(q, k), kc, ks), rates_upto(q, m, limit))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      +n = new_of(item, r, M.split(q, k), kc, ks)
      +i = B.is_input(item)
      M.joined(E.rate_in(rates_upto(q, m, limit), n), E.rates_in(toned(rest, M.split(q, k), kc, ks), rates_upto(q, m, limit)),
        upto_in(q, m, limit, k, n, lt, copy_in(item, r, M.split(q, k), m, kc, ks, M.left(i, real(rest), re), lc, ls)),
        toned_in(rest, q, m, limit, k, kc, ks, M.right(i, real(rest), re), lt, lc, ls))

def few_others(+ins: +List<P.Inlet>, +i: M.Item, +b: Rate.Rate, +k: Nat, +m: Nat, +ok: M.Yes(B.minimal(B.inlets_of(ins, i), M.share(b, k))),
  +le: M.Yes(Nat.is_le(E.most_inlets(b), m))) -> M.Yes(Nat.is_lt(others(ins, i), m)):
  A.lt_of_succ_le(others(ins, i), m, (%some_one(B.inlets_of(ins, i), M.share(b, k), ok) : M.Yes(Nat.is_le(_, m))
    A.le_trans(B.inlets_of(ins, i), E.most_inlets(b), m, E.minimal_most(B.inlets_of(ins, i), b, k, ok), le)))

# ---- The home of a design of the class's shape ----

def with_same(+q: Rate.Request, e: B.Design) -> M.Both({E.area(with_rates(e, q)) == E.area(e) : Nat}, {E.cost(with_rates(e, q)) == E.cost(e) : Nat}):
  match e:
    case B.Design{B.Layout{lw, lh, ts}, +ins, outs, grid}:
      ({==}, {==})

# at, reach, links: any. The design has the class's shape, so with settled
# rates it is in the class.
def settled_fits(q: Rate.Request, e: B.Design, +at: Nat, +limit: Nat, +reach: Nat, +links: Nat, +m: Nat, +some: E.Pos(Rate.num(T.wanted_of(q))), +lt: M.Yes(Nat.is_lt(Nat.sub(m, 1n), limit)),
  +shape: M.Yes(E.shaped(E.Class{at, limit, reach, links, rate_table(q, limit)}, e)), +ok: M.Yes(L.legal(e, share_of(q, m))),
  +ok2: M.Yes(L.legal(with_rates(e, share_of(q, m)), share_of(q, m)))) -> M.Yes(E.fits(E.Class{at, limit, reach, links, rate_table(q, limit)}, with_rates(e, share_of(q, m)))):
  match q e:
    case Rate.Request{+w, +cb, +sb} B.Design{B.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +q0 = {Rate.Request{w, cb, sb} : Rate.Request}
      +j = Nat.sub(m, 1n)
      +s = share_of(q0, m)
      +ps = settle(ins, s)
      +us = Rate.scale(2n, M.share(w, j))
      +d = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
      +d2 = {B.Design{B.Layout{lw, lh, ts}, ps, outs, grid} : B.Design}
      +g0 = E.framed(B.bounds(ts), at, limit, lw, lh)
      +g1 = E.all_neat(ts, links, Nat.add(reach, lw), Nat.add(reach, lh))
      +g2 = E.rates_in(ps, rate_table(q0, limit))
      +ec = L.enough(ps, M.Coal{}, M.share(w, j))
      +es = L.enough(ps, M.Sand{}, us)
      +po = M.right(B.placed(d), B.ports_ok(d, s), M.left(B.legal(d, s), L.enough(ins, M.Coal{}, M.share(w, j)) && L.enough(ins, M.Sand{}, us), ok))
      +c = M.share(cb, j)
      +b = M.share(sb, j)
      +a = M.share(w, j)
      M.joined(g0, g1 && (g2 && E.fed(ps)), M.left(g0, g1, shape), M.joined(g1, g2 && E.fed(ps), M.right(g0, g1, shape),
        M.joined(g2, E.fed(ps),
          toned_in(ins, q0, E.slots(q0), limit, j, others(ins, M.Coal{}), others(ins, M.Sand{}), real_ok(ins, ts, B.bounds(ts), E.port_three(ts, ins, outs, grid, c, b, a, lw, lh, po)), lt,
            few_others(ins, M.Coal{}, cb, j, E.slots(q0), E.port_seven(ts, ins, outs, grid, c, b, a, lw, lh, po), A.le_add_r(E.most_inlets(cb), E.most_inlets(sb))),
            few_others(ins, M.Sand{}, sb, j, E.slots(q0), E.port_eight(ts, ins, outs, grid, c, b, a, lw, lh, po), A.le_add_l(E.most_inlets(cb), E.most_inlets(sb)))),
          E.works_fed(ps, a, E.share_pos(w, j, some), M.left(ec, es, M.right(B.legal(d2, s), ec && es, ok2))))))

# ---- What a design does with its targets and links ----
#
# Two lists of tiles that differ only in targets and links do the same, as
# long as the bridges' links arrive at the same places and the nodes' links
# make the same wires. skel is a tile without its links; of its target only
# stays that there is one.

def skel_to(to: Maybe<&2, Game.Link>) -> Maybe<&2, Game.Link>:
  match to:
    case None{}:
      None{}
    case Some{k}:
      Some{Game.Link{0n, 0n}}

def skel(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      B.Tile{b, x, y, rot, item, skel_to(to), Nil{}}

def skels(ts: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      skel(t) <> skels(r)

def skel_spot(s: Maybe<&2, B.Spot>) -> Maybe<&2, B.Spot>:
  match s:
    case None{}:
      None{}
    case Some{B.Spot{k, t}}:
      Some{B.Spot{k, skel(t)}}

def skel_maybe(t: Maybe<&2, B.Tile>) -> Maybe<&2, B.Tile>:
  match t:
    case None{}:
      None{}
    case Some{x}:
      Some{skel(x)}

def covers_sk(t: B.Tile, +x: Nat, +y: Nat) -> {B.covers(t, x, y) == B.covers(skel(t), x, y) : Bool}:
  match t:
    case B.Tile{b, tx, ty, rot, item, to, links}:
      {==}

def touching_sk(p: B.Tile, q: B.Tile) -> {B.touching(p, q) == B.touching(skel(p), skel(q)) : Maybe<&2, Game.Rot>}:
  match p:
    case B.Tile{pb, px, py, pr, pi, pt, pl}:
      match q:
        case B.Tile{qb, qx, qy, qr, qi, qt, ql}:
          {==}

def laser_sk(p: B.Tile, q: B.Tile) -> {B.laser(p, q) == B.laser(skel(p), skel(q)) : Bool}:
  match p:
    case B.Tile{pb, px, py, pr, pi, pt, pl}:
      match q:
        case B.Tile{qb, qx, qy, qr, qi, qt, ql}:
          {==}

def overlap_sk(p: B.Tile, q: B.Tile) -> {B.overlap(p, q) == B.overlap(skel(p), skel(q)) : Bool}:
  match p:
    case B.Tile{pb, px, py, pr, pi, pt, pl}:
      match q:
        case B.Tile{qb, qx, qy, qr, qi, qt, ql}:
          {==}

def hit_sk(yes: Bool, k: Nat, t: B.Tile, -f: Maybe<&2, B.Spot>, -g: Maybe<&2, B.Spot>,
  e: {skel_spot(f) == g : Maybe<&2, B.Spot>}) ->
    {skel_spot(B.hit(yes, k, t, u => f)) == B.hit(yes, k, skel(t), u => g) : Maybe<&2, B.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def find_sk(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) ->
    {skel_spot(B.find(ts, k, x, y)) == B.find(skels(ts), k, x, y) :
      Maybe<&2, B.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %covers_sk(t, x, y) : {skel_spot(B.find(t <> r, k, x, y)) == B.hit(_, k, skel(t),
        u => B.find(skels(r), 1n+k, x, y)) : Maybe<&2, B.Spot>}
      hit_sk(B.covers(t, x, y), k, t, B.find(r, 1n+k, x, y), B.find(skels(r), 1n+k, x, y), find_sk(r, 1n+k, x, y))

def near_sk(qs: +List<B.Tile>, +k: Nat, +p: B.Tile) ->
    {B.near(qs, k, p) == B.near(skels(qs), k, skel(p)) : +List<B.Way>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +was = B.near(q <> r, k, p)
      %touching_sk(p, q) :
        {was == B.way_if(_, k, B.near(skels(r), 1n+k, skel(p))) : +List<B.Way>}
      %near_sk(r, 1n+k, p) : {was == B.way_if(B.touching(p, q), k, _) : +List<B.Way>}
      {==}

def block_sk(t: B.Tile) -> {B.block_of(t) == B.block_of(skel(t)) : B.Block}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def rot_sk(t: B.Tile) -> {B.rot_of(t) == B.rot_of(skel(t)) : Game.Rot}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def set_sk(t: B.Tile) -> {B.set_of(t) == B.set_of(skel(t)) : Maybe<&2, M.Item>}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def no_link_sk(to: Maybe<&2, Game.Link>) -> {B.no_link(to) == B.no_link(skel_to(to)) : Bool}:
  match to:
    case None{}:
      {==}
    case Some{k}:
      {==}

def kind_sk(s: Maybe<&2, B.Spot>, +from: Game.Rot, +rate: Rate.Rate) ->
    {B.entry_kind(s, from, rate) == B.entry_kind(skel_spot(s), from, rate) : B.Entry}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+b, x, y, +rot, item, +to, links}}}:
      %no_link_sk(to) : {B.entry_of(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(rate)) ==
        B.entry_of(b, P.same_rot(rot, B.back(from)), _, B.fast(rate)) : B.Entry}
      {==}

def index_sk(s: Maybe<&2, B.Spot>) ->
    {B.spot_index(s) == B.spot_index(skel_spot(s)) : Maybe<&2, Nat>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, t}}:
      {==}

def faces_sk(s: Maybe<&2, B.Spot>, dir: Game.Rot) ->
    {B.faces_out(s, dir) == B.faces_out(skel_spot(s), dir) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      {==}

def node_spot_sk(s: Maybe<&2, B.Spot>) ->
    {B.is_node_spot(s) == B.is_node_spot(skel_spot(s)) : Maybe<&2, Nat>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def len_sk(ts: +List<B.Tile>) -> {B.tlen(ts) == B.tlen(skels(ts)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, +r}:
      %len_sk(r) : {1n+B.tlen(r) == 1n+_ : Nat}
      {==}

def get_sk(ps: +List<B.Tile>, k: Nat) -> {skel_maybe(List.get(&2, B.Tile, ps, k)) ==
    List.get(&2, B.Tile, skels(ps), k) : Maybe<&2, B.Tile>}:
  match ps k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+p:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+p:
      get_sk(r, p)

def tile_at_sk(+ps: +List<B.Tile>, k: Maybe<&2, Nat>) ->
    {skel_maybe(B.tile_at(ps, k)) == B.tile_at(skels(ps), k) : Maybe<&2, B.Tile>}:
  match k:
    case None{}:
      {==}
    case Some{i}:
      get_sk(ps, i)

def facing_sk(t: Maybe<&2, B.Tile>, rot: Game.Rot) ->
    {B.belt_facing(t, rot) == B.belt_facing(skel_maybe(t), rot) : Bool}:
  match t:
    case None{}:
      {==}
    case Some{B.Tile{b, x, y, r, item, to, links}}:
      {==}

def tray_tile_sk(t: Maybe<&2, B.Tile>) ->
    {B.tray_tile(t) == B.tray_tile(skel_maybe(t)) : Bool}:
  match t:
    case None{}:
      {==}
    case Some{B.Tile{b, x, y, r, item, to, links}}:
      {==}

def rot_get_sk(t: Maybe<&2, B.Tile>) ->
    {B.rot_get(t) == B.rot_get(skel_maybe(t)) : Game.Rot}:
  match t:
    case None{}:
      {==}
    case Some{B.Tile{b, x, y, r, item, to, links}}:
      {==}

def is_tray_sk(+ps: +List<B.Tile>, +k: Maybe<&2, Nat>) ->
    {B.is_tray(ps, k) == B.is_tray(skels(ps), k) : Bool}:
  %tile_at_sk(ps, k) : {B.is_tray(ps, k) == B.tray_tile(_) : Bool}
  tray_tile_sk(B.tile_at(ps, k))

def rot_at_sk(+ps: +List<B.Tile>, +k: Maybe<&2, Nat>) ->
    {B.rot_at(ps, k) == B.rot_at(skels(ps), k) : Game.Rot}:
  %tile_at_sk(ps, k) : {B.rot_at(ps, k) == B.rot_get(_) : Game.Rot}
  rot_get_sk(B.tile_at(ps, k))

def track_sk(speed: U32, armored: Bool, +rot: Game.Rot, +front: Maybe<&2, Nat>, +ps: +List<B.Tile>) -> {B.track(speed, armored, rot, front, ps) == B.track(speed, armored, rot, front, skels(ps)) :
    B.Part}:
  +was = B.track(speed, armored, rot, front, ps)
  %tile_at_sk(ps, front) : {was == B.Track{speed, armored, rot, front, B.belt_facing(_, rot)} : B.Part}
  %facing_sk(B.tile_at(ps, front), rot) : {was == B.Track{speed, armored, rot, front, _} : B.Part}
  {==}

def cells_sk(qs: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> {B.cells(qs, k, ps, orders, used) ==
    B.cells(skels(qs), k, skels(ps), orders, used) : +List<B.Cell>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +was = B.cells(t <> r, k, ps, orders, used)
      +tu = skel(t)
      +more = B.cells(skels(r), 1n+k, skels(ps), orders, used)
      %near_sk(ps, 0n, t) : {was == B.fresh(B.block_of(tu), B.rot_of(tu), B.permute(B.row_at(orders, k), _),
        B.row_at(used, k)) <> more : +List<B.Cell>}
      +ws = B.permute(B.row_at(orders, k), B.near(ps, 0n, t))
      %block_sk(t) : {was == B.fresh(_, B.rot_of(tu), ws, B.row_at(used, k)) <> more : +List<B.Cell>}
      %rot_sk(t) : {was == B.fresh(B.block_of(t), _, ws, B.row_at(used, k)) <> more : +List<B.Cell>}
      %cells_sk(r, 1n+k, ps, orders, used) :
        {was == B.fresh(B.block_of(t), B.rot_of(t), ws, B.row_at(used, k)) <> _ : +List<B.Cell>}
      {==}

def order_sk(ps: +List<B.Tile>, +k: Nat) ->
    {B.order(ps, k) == B.order(skels(ps), k) : +List<Nat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %block_sk(t) :
        {B.order(t <> r, k) == B.cons_nat(B.updates(_), k, B.order(skels(r), 1n+k)) : +List<Nat>}
      %order_sk(r, 1n+k) :
        {B.order(t <> r, k) == B.cons_nat(B.updates(B.block_of(t)), k, _) : +List<Nat>}
      {==}

def near_power_sk(+p: B.Tile, +q: B.Tile) ->
    {B.near_power(p, q) == B.near_power(skel(p), skel(q)) : Bool}:
  +was = B.near_power(p, q)
  %touching_sk(p, q) :
    {was == Pl.near_with(_, B.block_of(skel(p)), B.block_of(skel(q))) : Bool}
  %block_sk(p) : {was == Pl.near_with(B.touching(p, q), _, B.block_of(skel(q))) : Bool}
  %block_sk(q) : {was == Pl.near_with(B.touching(p, q), B.block_of(p), _) : Bool}
  {==}

def any_on_sk(ps: +List<B.Tile>, on: +List<Bool>, +k: Nat, +pi: B.Tile, +mine: +List<Nat>) ->
    {B.any_on(ps, on, k, pi, mine) == B.any_on(skels(ps), on, k, skel(pi), mine) : Bool}:
  match ps on:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{o, os}:
      {==}
    case Con{pj, r} Nil{}:
      {==}
    case Con{+pj, +r} Con{+o, +os}:
      +was = B.any_on(pj <> r, o <> os, k, pi, mine)
      %near_power_sk(pi, pj) : {was == Bool.or(Bool.and(o, Bool.or(B.has_nat(mine, k), _)),
        B.any_on(skels(r), os, 1n+k, skel(pi), mine)) : Bool}
      %any_on_sk(r, os, 1n+k, pi, mine) :
        {was == Bool.or(Bool.and(o, Bool.or(B.has_nat(mine, k), B.near_power(pi, pj))), _) : Bool}
      {==}

def round_sk(qs: +List<B.Tile>, old: +List<Bool>, +k: Nat, +ps: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>) -> {B.round(qs, old, k, ps, on, rs) ==
    B.round(skels(qs), old, k, skels(ps), on, rs) : +List<Bool>}:
  match qs old:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{o, os}:
      {==}
    case Con{p, r} Nil{}:
      {==}
    case Con{+p, +r} Con{+o, +os}:
      +was = B.round(p <> r, o <> os, k, ps, on, rs)
      %any_on_sk(ps, on, 0n, p, B.row_at(rs, k)) :
        {was == Bool.or(o, _) <> B.round(skels(r), os, 1n+k, skels(ps), on, rs) : +List<Bool>}
      %round_sk(r, os, 1n+k, ps, on, rs) :
        {was == Bool.or(o, B.any_on(ps, on, 0n, p, B.row_at(rs, k))) <> _ : +List<Bool>}
      {==}

def spread_sk(fuel: Nat, +ps: +List<B.Tile>, +rs: +List<B.Row>, +on: +List<Bool>) ->
    {B.spread(fuel, ps, rs, on) == B.spread(fuel, skels(ps), rs, on) : +List<Bool>}:
  match fuel:
    case 0n:
      {==}
    case 1n++f:
      %round_sk(ps, on, 0n, ps, on, rs) :
        {B.spread(1n+f, ps, rs, on) == B.spread(f, skels(ps), rs, _) : +List<Bool>}
      spread_sk(f, ps, rs, B.round(ps, on, 0n, ps, on, rs))

def members_sk(ps: +List<B.Tile>) -> {B.members(ps) == B.members(skels(ps)) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %block_sk(t) :
        {B.members(t <> r) == Nat.add(M.ones(B.has_power(_)), B.members(skels(r))) : Nat}
      %members_sk(r) : {B.members(t <> r) == Nat.add(M.ones(B.has_power(B.block_of(t))), _) : Nat}
      {==}

def lit_sk(ps: +List<B.Tile>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) ->
    {B.lit_first(ps, k, nodes, own, rs) == B.lit_first(skels(ps), k, nodes, own, rs) : +List<Bool>}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +r}:
      +on = (B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), 10n)) || B.has_nat(own, k)
      %lit_sk(r, 1n+k, nodes, own, rs) : {on <> B.lit_first(r, 1n+k, nodes, own, rs) == on <> _ : +List<Bool>}
      {==}

def power_with_sk(+ps: +List<B.Tile>, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) ->
    {Pl.power_with(ps, nodes, own, rs) == Pl.power_with(skels(ps), nodes, own, rs) : +List<Bool>}:
  +us = skels(ps)
  %members_sk(ps) : {Pl.power_with(ps, nodes, own, rs) == B.spread(_, us, rs, B.lit_first(us, 0n, nodes, own, rs)) :
    +List<Bool>}
  %lit_sk(ps, 0n, nodes, own, rs) :
    {Pl.power_with(ps, nodes, own, rs) == B.spread(B.members(ps), us, rs, _) : +List<Bool>}
  spread_sk(B.members(ps), ps, rs, B.lit_first(ps, 0n, nodes, own, rs))

def no_rows_sk(ps: +List<B.Tile>) ->
    {B.no_rows(ps) == B.no_rows(skels(ps)) : +List<B.Row>}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +r}:
      %no_rows_sk(r) : {B.Row{Nil{}} <> B.no_rows(r) == B.Row{Nil{}} <> _ : +List<B.Row>}
      {==}

def rings_sk(qs: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +orders: +List<B.Row>) ->
    {B.rings(qs, k, ps, orders) == B.rings(skels(qs), k, skels(ps), orders) : +List<B.Ring>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %near_sk(ps, 0n, t) : {B.rings(t <> r, k, ps, orders) == B.Ring{B.permute(B.row_at(orders, k), _)} <>
        B.rings(skels(r), 1n+k, skels(ps), orders) : +List<B.Ring>}
      %rings_sk(r, 1n+k, ps, orders) : {B.rings(t <> r, k, ps, orders) ==
        B.Ring{B.permute(B.row_at(orders, k), B.near(ps, 0n, t))} <> _ : +List<B.Ring>}
      {==}

def behind_sk(+ps: +List<B.Tile>, +docks: +List<B.Dock>, +o: Maybe<&2, Nat>, +rot: Game.Rot) ->
    {B.blend_back(ps, docks, o, rot) == B.blend_back(skels(ps), docks, o, rot) : Bool}:
  +was = B.blend_back(ps, docks, o, rot)
  %is_tray_sk(ps, o) : {was == Bool.and(_, Bool.or(B.unloads(B.dock_at(docks, o)),
    B.turned(B.rot_at(skels(ps), o), rot))) : Bool}
  %rot_at_sk(ps, o) :
    {was == Bool.and(B.is_tray(ps, o), Bool.or(B.unloads(B.dock_at(docks, o)), B.turned(_, rot))) : Bool}
  {==}

def aside_sk(+ps: +List<B.Tile>, +docks: +List<B.Dock>, +o: Maybe<&2, Nat>, +side: Game.Rot) ->
    {B.blend_side(ps, docks, o, side) == B.blend_side(skels(ps), docks, o, side) : Bool}:
  +was = B.blend_side(ps, docks, o, side)
  %is_tray_sk(ps, o) : {was == Bool.and(_, Bool.and(Bool.not(B.unloads(B.dock_at(docks, o))),
    B.turned(B.rot_at(skels(ps), o), B.back(side)))) : Bool}
  %rot_at_sk(ps, o) : {was == Bool.and(B.is_tray(ps, o), Bool.and(Bool.not(B.unloads(B.dock_at(docks, o))),
    B.turned(_, B.back(side)))) : Bool}
  {==}

def faced_sk(ws: +List<B.Way>, +ps: +List<B.Tile>, +placed: Nat) ->
    {B.faced(ws, ps, placed) == B.faced(ws, skels(ps), placed) : Bool}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      +was = B.faced(B.Way{to, dir} <> r, ps, placed)
      +us = skels(ps)
      %is_tray_sk(ps, Some{to}) : {was == Bool.or(Bool.and(Nat.is_lt(to, placed), Bool.and(_,
        B.turned(B.rot_at(us, Some{to}), B.back(dir)))), B.faced(r, us, placed)) : Bool}
      %rot_at_sk(ps, Some{to}) : {was == Bool.or(Bool.and(Nat.is_lt(to, placed),
        Bool.and(B.is_tray(ps, Some{to}), B.turned(_, B.back(dir)))), B.faced(r, us, placed)) : Bool}
      %faced_sk(r, ps, placed) : {was == Bool.or(Bool.and(Nat.is_lt(to, placed),
        Bool.and(B.is_tray(ps, Some{to}), B.turned(B.rot_at(ps, Some{to}), B.back(dir)))), _) : Bool}
      {==}

def new_dock_sk(+ps: +List<B.Tile>, +ws: +List<B.Way>, +rot: Game.Rot, +placed: Nat, +docks: +List<B.Dock>) -> {B.new_dock(ps, ws, rot, placed, docks) == B.new_dock(skels(ps), ws, rot, placed, docks) :
    B.Dock}:
  +was = B.new_dock(ps, ws, rot, placed, docks)
  +us = skels(ps)
  +o = B.beside(ws, B.back(rot), placed)
  +fr = B.beside(ws, rot, placed)
  +rr = B.beside(ws, B.right(rot), placed)
  +ll = B.beside(ws, B.left(rot), placed)
  +out = B.unloads(B.dock_at(docks, o))
  %aside_sk(ps, docks, rr, B.right(rot)) : {was == Pl.dock_with(_, B.blend_side(us, docks, ll, B.left(rot)),
    B.is_tray(us, fr), B.blend_back(us, docks, o, rot), B.is_tray(us, o), out, B.faced(ws, us, placed)) : B.Dock}
  +r = B.blend_side(ps, docks, rr, B.right(rot))
  %aside_sk(ps, docks, ll, B.left(rot)) : {was == Pl.dock_with(r, _,
    B.is_tray(us, fr), B.blend_back(us, docks, o, rot), B.is_tray(us, o), out, B.faced(ws, us, placed)) : B.Dock}
  +l = B.blend_side(ps, docks, ll, B.left(rot))
  %is_tray_sk(ps, fr) : {was == Pl.dock_with(r, l, _, B.blend_back(us, docks, o, rot), B.is_tray(us, o), out,
    B.faced(ws, us, placed)) : B.Dock}
  %behind_sk(ps, docks, o, rot) : {was == Pl.dock_with(r, l, B.is_tray(ps, fr), _, B.is_tray(us, o), out,
    B.faced(ws, us, placed)) : B.Dock}
  %is_tray_sk(ps, o) : {was == Pl.dock_with(r, l, B.is_tray(ps, fr), B.blend_back(ps, docks, o, rot), _, out,
    B.faced(ws, us, placed)) : B.Dock}
  %faced_sk(ws, ps, placed) : {was == Pl.dock_with(r, l, B.is_tray(ps, fr), B.blend_back(ps, docks, o, rot),
    B.is_tray(ps, o), out, _) : B.Dock}
  {==}

def call_sk(ok: Bool, +to: Nat, +ps: +List<B.Tile>, +rings: +List<B.Ring>, +placed: Nat, +stack: +List<B.Frame>,
  +net: B.Net) -> {B.call_on(ok, to, ps, rings, placed, stack, net) ==
    B.call_on(ok, to, skels(ps), rings, placed, stack, net) : B.Walk}:
  match ok:
    case False{}:
      {==}
    case True{}:
      +was = B.call_on(True{}, to, ps, rings, placed, stack, net)
      %rot_at_sk(ps, Some{to}) : {was == Pl.enter_with(B.new_dock(skels(ps), B.ring_at(rings, to), _,
        placed, B.docks_of(net)), to, rings, stack, net) : B.Walk}
      %new_dock_sk(ps, B.ring_at(rings, to), B.rot_at(ps, Some{to}), placed, B.docks_of(net)) :
        {was == Pl.enter_with(_, to, rings, stack, net) : B.Walk}
      {==}

def walk_sk(fuel: Nat, stack: +List<B.Frame>, +ps: +List<B.Tile>, +rings: +List<B.Ring>, +placed: Nat, +net: B.Net) -> {B.walk(fuel, stack, ps, rings, placed, net) ==
    B.walk(fuel, stack, skels(ps), rings, placed, net) : B.Net}:
  match fuel:
    case 0n:
      match stack:
        case Nil{}:
          {==}
        case Con{f, more}:
          {==}
    case 1n++p:
      match stack:
        case Nil{}:
          {==}
        case Con{B.Frame{+at, todo}, +more}:
          match todo:
            case Nil{}:
              walk_sk(p, more, ps, rings, placed, B.set_busy(net, at, False{}))
            case Con{B.Way{+to, +dir}, +rest}:
              +was = B.walk(1n+p, B.Frame{at, B.Way{to, dir} <> rest} <> more, ps, rings, placed, net)
              +us = skels(ps)
              +st = {B.Frame{at, rest} <> more : +List<B.Frame>}
              +ok = B.told(to, ps, placed, net)
              %is_tray_sk(ps, Some{to}) : {was == B.walk(p, B.stack_of(B.call_on(Bool.and(Nat.is_lt(to, placed),
                Bool.and(_, Bool.not(Bool.and(B.bool_at(B.busy_of(net), to),
                  Bool.not(B.unloads(B.dock_at(B.docks_of(net), Some{to}))))))), to, us, rings, placed, st, net)), us,
                  rings, placed, B.net_of(B.call_on(Bool.and(Nat.is_lt(to, placed),
                Bool.and(_, Bool.not(Bool.and(B.bool_at(B.busy_of(net), to),
                  Bool.not(B.unloads(B.dock_at(B.docks_of(net), Some{to}))))))), to, us, rings, placed, st, net))) : B.Net}
              %call_sk(ok, to, ps, rings, placed, st, net) :
                {was == B.walk(p, B.stack_of(_), us, rings, placed, B.net_of(_)) : B.Net}
              +w = B.call_on(ok, to, ps, rings, placed, st, net)
              walk_sk(p, B.stack_of(w), ps, rings, placed, B.net_of(w))

def lay_sk(qs: +List<B.Tile>, +i: Nat, +ps: +List<B.Tile>, +rings: +List<B.Ring>, +fuel: Nat, +net: B.Net) -> {B.lay(qs, i, ps, rings, fuel, net) ==
    B.lay(skels(qs), i, skels(ps), rings, fuel, net) : B.Net}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +st = {[B.Frame{i, B.Way{i, Game.East{}} <> B.ring_at(rings, i)}] : +List<B.Frame>}
      %walk_sk(fuel, st, ps, rings, 1n+i, net) : {B.lay(t <> r, i, ps, rings, fuel, net) ==
        B.lay(skels(r), 1n+i, skels(ps), rings, fuel, _) : B.Net}
      lay_sk(r, 1n+i, ps, rings, fuel, B.walk(fuel, st, ps, rings, 1n+i, net))

def has_tray_sk(ps: +List<B.Tile>) -> {B.has_tray(ps) == B.has_tray(skels(ps)) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %tray_tile_sk(Some{t}) : {B.has_tray(t <> r) == Bool.or(_, B.has_tray(skels(r))) : Bool}
      %has_tray_sk(r) : {B.has_tray(t <> r) == Bool.or(B.tray_tile(Some{t}), _) : Bool}
      {==}

def hauls_sk(ps: +List<B.Tile>) -> {B.hauls(ps) == B.hauls(skels(ps)) : +List<B.Dock>}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +r}:
      %hauls_sk(r) : {B.Hauls{} <> B.hauls(r) == B.Hauls{} <> _ : +List<B.Dock>}
      {==}

def idle_sk(ps: +List<B.Tile>) -> {B.idle(ps) == B.idle(skels(ps)) : +List<Bool>}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +r}:
      %idle_sk(r) : {False{} <> B.idle(r) == False{} <> _ : +List<Bool>}
      {==}

def docked_sk(any: Bool, +ps: +List<B.Tile>, +orders: +List<B.Row>) ->
    {B.docked(any, ps, orders) == B.docked(any, skels(ps), orders) : B.Net}:
  match any:
    case False{}:
      {==}
    case True{}:
      +was = B.docked(True{}, ps, orders)
      +us = skels(ps)
      +rs = B.rings(ps, 0n, ps, orders)
      +fuel = Nat.mul(64n, 1n+B.tlen(ps))
      %rings_sk(ps, 0n, ps, orders) : {was == B.lay(us, 0n, us, _, Nat.mul(64n, 1n+B.tlen(us)),
        B.Net{B.hauls(us), B.idle(us), False{}}) : B.Net}
      %len_sk(ps) : {was == B.lay(us, 0n, us, rs, Nat.mul(64n, 1n+_),
        B.Net{B.hauls(us), B.idle(us), False{}}) : B.Net}
      %hauls_sk(ps) : {was == B.lay(us, 0n, us, rs, fuel, B.Net{_, B.idle(us), False{}}) : B.Net}
      %idle_sk(ps) : {was == B.lay(us, 0n, us, rs, fuel, B.Net{B.hauls(ps), _, False{}}) : B.Net}
      lay_sk(ps, 0n, ps, rs, fuel, B.Net{B.hauls(ps), B.idle(ps), False{}})

def docks_sk(+ps: +List<B.Tile>, +orders: +List<B.Row>) ->
    {B.docks(ps, orders) == B.docks(skels(ps), orders) : B.Net}:
  %has_tray_sk(ps) : {B.docks(ps, orders) == B.docked(_, skels(ps), orders) : B.Net}
  docked_sk(B.has_tray(ps), ps, orders)

def stacks_sk(qs: +List<B.Part>, +k: Nat, +ps: +List<B.Tile>, +rings: +List<B.Ring>, +ds: +List<B.Dock>) -> {B.stacks(qs, k, ps, rings, ds) == B.stacks(qs, k, skels(ps), rings, ds) : +List<B.Part>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +was = B.stacks(p <> r, k, ps, rings, ds)
      +us = skels(ps)
      +ws = B.ring_at(rings, k)
      +d = B.dock_at(ds, Some{k})
      %is_tray_sk(ps, Some{k}) : {was == B.stacked(_, p, d, B.pick4(B.four(ws), B.rot_at(us, Some{k})), ws) <>
        B.stacks(r, 1n+k, us, rings, ds) : +List<B.Part>}
      %rot_at_sk(ps, Some{k}) : {was == B.stacked(B.is_tray(ps, Some{k}), p, d, B.pick4(B.four(ws), _), ws) <>
        B.stacks(r, 1n+k, us, rings, ds) : +List<B.Part>}
      %stacks_sk(r, 1n+k, ps, rings, ds) : {was == B.stacked(B.is_tray(ps, Some{k}), p, d, B.pick4(B.four(ws),
        B.rot_at(ps, Some{k})), ws) <> _ : +List<B.Part>}
      {==}

def trays_sk(any: Bool, +qs: +List<B.Part>, +ps: +List<B.Tile>, +orders: +List<B.Row>) ->
    {B.trays(any, qs, ps, orders) == B.trays(any, qs, skels(ps), orders) : +List<B.Part>}:
  match any:
    case False{}:
      {==}
    case True{}:
      +was = B.trays(True{}, qs, ps, orders)
      +us = skels(ps)
      %rings_sk(ps, 0n, ps, orders) :
        {was == B.stacks(qs, 0n, us, _, B.docks_of(B.docks(us, orders))) : +List<B.Part>}
      %docks_sk(ps, orders) :
        {was == B.stacks(qs, 0n, us, B.rings(ps, 0n, ps, orders), B.docks_of(_)) : +List<B.Part>}
      stacks_sk(qs, 0n, ps, B.rings(ps, 0n, ps, orders), B.docks_of(B.docks(ps, orders)))

def clear_sk(qs: +List<B.Tile>, +p: B.Tile) ->
    {B.clear_of(qs, p) == B.clear_of(skels(qs), skel(p)) : Bool}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      %overlap_sk(p, q) : {B.clear_of(q <> r, p) == Bool.and(Bool.not(_),
        B.clear_of(skels(r), skel(p))) : Bool}
      %clear_sk(r, p) : {B.clear_of(q <> r, p) == Bool.and(Bool.not(B.overlap(p, q)), _) : Bool}
      {==}

def apart_sk(ps: +List<B.Tile>) -> {B.apart(ps) == B.apart(skels(ps)) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      %clear_sk(r, p) : {B.apart(p <> r) == Bool.and(_, B.apart(skels(r))) : Bool}
      %apart_sk(r) : {B.apart(p <> r) == Bool.and(B.clear_of(r, p), _) : Bool}
      {==}

def unlinked_sk(b: B.Block, to: Maybe<&2, Game.Link>) ->
    {B.unlinked(b, to) == B.unlinked(b, skel_to(to)) : Bool}:
  match b:
    case B.Driver{}:
      match to:
        case None{}:
          {==}
        case Some{k}:
          {==}
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Void{}:
      {==}

def drivers_sk(t: B.Tile) -> {B.idle_driver(t) == B.idle_driver(skel(t)) : Bool}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      unlinked_sk(b, to)

def modelled_sk(ts: +List<B.Tile>) ->
    {B.all_modelled(ts) == B.all_modelled(skels(ts)) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +was = B.all_modelled(t <> r)
      %block_sk(t) : {was == Bool.and(Bool.or(B.modelled(_), B.idle_driver(skel(t))),
        B.all_modelled(skels(r))) : Bool}
      %drivers_sk(t) : {was == Bool.and(Bool.or(B.modelled(B.block_of(t)), _),
        B.all_modelled(skels(r))) : Bool}
      %modelled_sk(r) : {was == Bool.and(Bool.or(B.modelled(B.block_of(t)), B.idle_driver(t)), _) : Bool}
      {==}

def inlet_at_sk(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate) -> {B.inlet_at(s, b, x, y, from, item, rate) ==
    B.inlet_at(skel_spot(s), b, x, y, from, item, rate) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, rot, set, to, links}}}:
      {==}

def outlet_at_sk(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +dir: Game.Rot) ->
    {B.outlet_at(s, b, x, y, dir) ==
      B.outlet_at(skel_spot(s), b, x, y, dir) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, +rot, set, to, links}}}:
      {==}

def inlets_ok_sk(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds) ->
    {B.inlets_ok(ins, ts, b) == B.inlets_ok(ins, skels(ts), b) : Bool}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +was = B.inlets_ok(P.Inlet{x, y, from, item, rate} <> r, ts, b)
      +more = B.inlets_ok(r, skels(ts), b)
      %find_sk(ts, 0n, x, y) : {was == Bool.and(B.inlet_at(_, b, x, y, from,
        item, rate), more) : Bool}
      %inlet_at_sk(B.find(ts, 0n, x, y), b, x, y, from, item, rate) : {was == Bool.and(_, more) : Bool}
      %inlets_ok_sk(r, ts, b) :
        {was == Bool.and(B.inlet_at(B.find(ts, 0n, x, y), b, x, y, from, item, rate), _) : Bool}
      {==}

def outlets_ok_sk(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +b: B.Bounds) ->
    {B.outlets_ok(outs, ts, b) == B.outlets_ok(outs, skels(ts), b) :
      Bool}:
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      +was = B.outlets_ok(P.Outlet{x, y, dir} <> r, ts, b)
      +more = B.outlets_ok(r, skels(ts), b)
      %find_sk(ts, 0n, x, y) :
        {was == Bool.and(B.outlet_at(_, b, x, y, dir), more) : Bool}
      %outlet_at_sk(B.find(ts, 0n, x, y), b, x, y, dir) : {was == Bool.and(_, more) : Bool}
      %outlets_ok_sk(r, ts, b) : {was == Bool.and(B.outlet_at(B.find(ts, 0n, x, y), b, x, y, dir), _) : Bool}
      {==}

def smelters_sk(ts: +List<B.Tile>) -> {B.smelters(ts) == B.smelters(skels(ts)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{b, x, y, rot, item, to, links}, +r}:
      match b:
        case B.Smelter{}:
          %smelters_sk(r) : {1n+B.smelters(r) == 1n+_ : Nat}
          {==}
        case B.Node{}:
          smelters_sk(r)
        case B.Conveyor{}:
          smelters_sk(r)
        case B.Titanium{}:
          smelters_sk(r)
        case B.Armored{}:
          smelters_sk(r)
        case B.Plastanium{}:
          smelters_sk(r)
        case B.Junction{}:
          smelters_sk(r)
        case B.Bridge{}:
          smelters_sk(r)
        case B.Phase{}:
          smelters_sk(r)
        case B.Sorter{}:
          smelters_sk(r)
        case B.Inverted{}:
          smelters_sk(r)
        case B.Router{}:
          smelters_sk(r)
        case B.Distributor{}:
          smelters_sk(r)
        case B.Overflow{}:
          smelters_sk(r)
        case B.Underflow{}:
          smelters_sk(r)
        case B.Unloader{}:
          smelters_sk(r)
        case B.Driver{}:
          smelters_sk(r)
        case B.Void{}:
          smelters_sk(r)

def all_nodes_sk(gs: +List<Game.Link>, +ts: +List<B.Tile>) ->
    {B.all_nodes(gs, ts) == B.all_nodes(gs, skels(ts)) : Bool}:
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      +was = B.all_nodes(Game.Link{x, y} <> r, ts)
      %find_sk(ts, 0n, x, y) : {was == Bool.and(B.is_some(B.is_node_spot(_)),
        B.all_nodes(r, skels(ts))) : Bool}
      %node_spot_sk(B.find(ts, 0n, x, y)) : {was == Bool.and(B.is_some(_),
        B.all_nodes(r, skels(ts))) : Bool}
      %all_nodes_sk(r, ts) : {was == Bool.and(B.is_some(B.is_node_spot(B.find(ts, 0n, x, y))), _) : Bool}
      {==}

def takes_sk(s: Maybe<&2, B.Spot>, +r: Rate.Rate) ->
    {L.takes(s, r) == L.takes(skel_spot(s), r) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      {==}

# The leads and drains only look at what stays in skel.

def led_sk(e: B.Entry, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item,
  +rate: Rate.Rate) -> {B.led(e, s, k, x, y, from, item, rate) == B.led(e, skel_spot(s), k, x, y, from, item, rate) :
    B.Led}:
  match e:
    case B.Direct{}:
      %index_sk(s) : {B.led(B.Direct{}, s, k, x, y, from, item, rate) == B.Led{None{}, B.Lead{item, _,
        B.ahead(x, y, from, 1n), B.back(from), rate}, False{}} : B.Led}
      {==}
    case B.Pushed{b}:
      {==}
    case B.Beamed{b}:
      {==}

# What one inlet adds.
def adds(+s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate) -> B.Led:
  B.led(B.entry_kind(s, from, rate), s, k, x, y, from, item, rate)

def adds_sk(+s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate) ->
    {adds(s, k, x, y, from, item, rate) == adds(skel_spot(s), k, x, y, from, item, rate) : B.Led}:
  %kind_sk(s, from, rate) : {adds(s, k, x, y, from, item, rate) ==
    B.led(_, skel_spot(s), k, x, y, from, item, rate) : B.Led}
  led_sk(B.entry_kind(s, from, rate), s, k, x, y, from, item, rate)

def leads_sk(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat) ->
    {B.leads(ins, ts, k) == B.leads(ins, skels(ts), k) : B.Leads}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +i = {P.Inlet{x, y, from, item, rate} : P.Inlet}
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +l = adds(s, k, 4n+x, 4n+y, from, item, rate)
      %find_sk(ts, 0n, 4n+x, 4n+y) : {B.leads(i <> r, ts, k) == B.join(adds(_, k, 4n+x, 4n+y, from, item, rate), k,
        B.leads(r, skels(ts), B.next(adds(_, k, 4n+x, 4n+y, from, item, rate), k))) : B.Leads}
      %adds_sk(s, k, 4n+x, 4n+y, from, item, rate) : {B.leads(i <> r, ts, k) == B.join(_, k,
        B.leads(r, skels(ts), B.next(_, k))) : B.Leads}
      %leads_sk(r, ts, B.next(l, k)) : {B.leads(i <> r, ts, k) == B.join(l, k, _) : B.Leads}
      {==}

def drains_sk(outs: +List<P.Outlet>, +ts: +List<B.Tile>) -> {B.drains(outs, ts) == B.drains(outs, skels(ts)) : B.Drains}:
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      +was = B.drains(P.Outlet{x, y, dir} <> r, ts)
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      %find_sk(ts, 0n, 4n+x, 4n+y) :
        {was == B.drain(B.faces_out(_, dir), 4n+x, 4n+y, dir, B.drains(r, skels(ts))) : B.Drains}
      %faces_sk(s, dir) : {was == B.drain(_, 4n+x, 4n+y, dir, B.drains(r, skels(ts))) : B.Drains}
      %drains_sk(r, ts) : {was == B.drain(B.faces_out(s, dir), 4n+x, 4n+y, dir, _) : B.Drains}
      {==}

def grid_sk(gs: +List<Game.Link>, +ts: +List<B.Tile>) -> {B.grid_nodes(gs, ts) == B.grid_nodes(gs, skels(ts)) : +List<Nat>}:
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      +was = B.grid_nodes(Game.Link{x, y} <> r, ts)
      %find_sk(ts, 0n, 4n+x, 4n+y) : {was == B.cons_some(B.is_node_spot(_), B.grid_nodes(r, skels(ts))) : +List<Nat>}
      %node_spot_sk(B.find(ts, 0n, 4n+x, 4n+y)) : {was == B.cons_some(_, B.grid_nodes(r, skels(ts))) : +List<Nat>}
      %grid_sk(r, ts) : {was == B.cons_some(B.is_node_spot(B.find(ts, 0n, 4n+x, 4n+y)), _) : +List<Nat>}
      {==}

# What stands around a print whose skeleton is sk (in the site's coordinates).
def leads_in(+sk: +List<B.Tile>, +ins: +List<P.Inlet>) -> B.Leads:
  B.leads(ins, sk, B.tlen(sk))

def around(+sk: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> +List<B.Tile>:
  List.append(&2, B.Tile, B.extra_of(leads_in(sk, ins)), List.append(&2, B.Tile, B.drain_extra(B.drains(outs, sk)),
    List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(leads_in(sk, ins)))), B.voids_of(B.drains(outs, sk)))))

def site_in(+ts: +List<B.Tile>, +sk: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>) -> B.Site:
  B.Site{List.append(&2, B.Tile, ts, around(sk, ins, outs)),
    B.feeds_of(B.grouped(B.leads_of(leads_in(sk, ins))), Nat.add(B.tlen(sk),
      Nat.add(B.tlen(B.extra_of(leads_in(sk, ins))), B.tlen(B.drain_extra(B.drains(outs, sk)))))),
    B.grid_nodes(gs, sk), B.grid_of(leads_in(sk, ins))}

def mk(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>) ->
    B.Design:
  B.Design{B.Layout{w, h, ts}, ins, outs, gs}

def site_of_in(+ts: +List<B.Tile>, +n: Nat, +ld: B.Leads, +dr: B.Drains, +g: +List<Nat>) -> B.Site:
  B.Site{
    List.append(&2, B.Tile, ts, List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr),
      List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))))),
    B.feeds_of(B.grouped(B.leads_of(ld)), Nat.add(n, Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr))))),
    g, B.grid_of(ld)}

def site_sk(+w: Nat, +h: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>) ->
    {B.site(mk(w, h, us, ins, outs, gs)) == site_in(B.shift(us), skels(B.shift(us)), ins, outs, gs) : B.Site}:
  +ts = B.shift(us)
  +was = B.site(mk(w, h, us, ins, outs, gs))
  +sk = skels(ts)
  %grid_sk(gs, ts) : {was == site_of_in(ts, B.tlen(sk), leads_in(sk, ins), B.drains(outs, sk), _) : B.Site}
  %drains_sk(outs, ts) : {was == site_of_in(ts, B.tlen(sk), leads_in(sk, ins), _, B.grid_nodes(gs, ts)) : B.Site}
  %len_sk(ts) : {was == site_of_in(ts, _, B.leads(ins, sk, _), B.drains(outs, ts), B.grid_nodes(gs, ts)) : B.Site}
  %leads_sk(ins, ts, B.tlen(ts)) :
    {was == site_of_in(ts, B.tlen(ts), _, B.drains(outs, ts), B.grid_nodes(gs, ts)) : B.Site}
  {==}

def app_sk(as: +List<B.Tile>, +bs: +List<B.Tile>) -> {skels(List.append(&2, B.Tile, as, bs)) ==
    List.append(&2, B.Tile, skels(as), skels(bs)) : +List<B.Tile>}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      %app_sk(r, bs) : {skel(a) <> skels(List.append(&2, B.Tile, r, bs)) == skel(a) <> _ : +List<B.Tile>}
      {==}

# ---- The plant from the skeleton, the bridges' ways and the wires ----

def ways(qs: +List<B.Tile>, +ps: +List<B.Tile>) -> +List<Maybe<&2, B.Way>>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{+q, r}:
      B.link_way(ps, q) <> ways(r, ps)

def comes_in(ws: +List<Maybe<&2, B.Way>>, +i: Nat, +d: Game.Rot) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{w, r}:
      B.comes(w, i, d) || comes_in(r, i, d)

def comes_ways(qs: +List<B.Tile>, +ps: +List<B.Tile>, +i: Nat, +d: Game.Rot) ->
    {B.any_comes(qs, ps, i, d) == comes_in(ways(qs, ps), i, d) : Bool}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      %comes_ways(r, ps, i, d) :
        {B.any_comes(q <> r, ps, i, d) == Bool.or(B.comes(B.link_way(ps, q), i, d), _) : Bool}
      {==}

def sides_in(+ws: +List<Maybe<&2, B.Way>>, +i: Nat) -> B.Sides:
  B.Sides{Bool.not(comes_in(ws, i, Game.East{})), Bool.not(comes_in(ws, i, Game.North{})),
    Bool.not(comes_in(ws, i, Game.West{})), Bool.not(comes_in(ws, i, Game.South{}))}

def sides_ways(+ps: +List<B.Tile>, +i: Nat) -> {B.open_sides(ps, i) == sides_in(ways(ps, ps), i) : B.Sides}:
  +was = B.open_sides(ps, i)
  +c = ways(ps, ps)
  %comes_ways(ps, ps, i, Game.East{}) : {was == B.Sides{Bool.not(_), Bool.not(comes_in(c, i, Game.North{})),
    Bool.not(comes_in(c, i, Game.West{})), Bool.not(comes_in(c, i, Game.South{}))} : B.Sides}
  +e = B.any_comes(ps, ps, i, Game.East{})
  %comes_ways(ps, ps, i, Game.North{}) : {was == B.Sides{Bool.not(e), Bool.not(_),
    Bool.not(comes_in(c, i, Game.West{})), Bool.not(comes_in(c, i, Game.South{}))} : B.Sides}
  +n = B.any_comes(ps, ps, i, Game.North{})
  %comes_ways(ps, ps, i, Game.West{}) : {was == B.Sides{Bool.not(e), Bool.not(n), Bool.not(_),
    Bool.not(comes_in(c, i, Game.South{}))} : B.Sides}
  %comes_ways(ps, ps, i, Game.South{}) : {was == B.Sides{Bool.not(e), Bool.not(n),
    Bool.not(B.any_comes(ps, ps, i, Game.West{})), Bool.not(_)} : B.Sides}
  {==}

def part_in(b: B.Block, +rot: Game.Rot, item: Maybe<&2, M.Item>, way: Maybe<&2, B.Way>, sides: B.Sides,
  timing: M.Timing, +ps: +List<B.Tile>, on: Bool, +ws: +List<B.Way>) -> B.Part:
  match b:
    case B.Smelter{}:
      B.oven(timing, on, ws)
    case B.Conveyor{}:
      B.track(18790482, False{}, rot, B.pick4(B.four(ws), rot), ps)
    case B.Titanium{}:
      B.track(43003360, False{}, rot, B.pick4(B.four(ws), rot), ps)
    case B.Armored{}:
      B.track(43003360, True{}, rot, B.pick4(B.four(ws), rot), ps)
    case B.Junction{}:
      B.Cross{B.four(ws)}
    case B.Bridge{}:
      B.Span{False{}, on, way, sides, ws}
    case B.Phase{}:
      B.Span{True{}, on, way, sides, ws}
    case B.Sorter{}:
      B.Gate{B.Sort{}, item, B.four(ws)}
    case B.Inverted{}:
      B.Gate{B.Invert{}, item, B.four(ws)}
    case B.Overflow{}:
      B.Gate{B.Over{}, item, B.four(ws)}
    case B.Underflow{}:
      B.Gate{B.Under{}, item, B.four(ws)}
    case B.Router{}:
      B.Hub{ws}
    case B.Distributor{}:
      B.Hub{ws}
    case B.Unloader{}:
      B.lifter_part(timing, item)
    case B.Void{}:
      B.Sink{}
    case o:
      B.Fixed{}

def span_in(phase: Bool, on: Bool, +ps: +List<B.Tile>, +t: B.Tile, +i: Nat, ws: +List<B.Way>) ->
    {B.Span{phase, on, B.link_way(ps, t), B.open_sides(ps, i), ws} ==
      B.Span{phase, on, B.link_way(ps, t), sides_in(ways(ps, ps), i), ws} : B.Part}:
  %sides_ways(ps, i) : {B.Span{phase, on, B.link_way(ps, t), B.open_sides(ps, i), ws} ==
    B.Span{phase, on, B.link_way(ps, t), _, ws} : B.Part}
  {==}

def part_of_in(b: B.Block, +rot: Game.Rot, item: Maybe<&2, M.Item>, +t: B.Tile, timing: M.Timing, +ps: +List<B.Tile>,
  +i: Nat, on: Bool, +ws: +List<B.Way>) -> {B.part_of(b, rot, item, t, timing, ps, i, on, ws) ==
    part_in(b, rot, item, B.link_way(ps, t), sides_in(ways(ps, ps), i), timing, skels(ps), on, ws) : B.Part}:
  match b:
    case B.Conveyor{}:
      track_sk(18790482, False{}, rot, B.pick4(B.four(ws), rot), ps)
    case B.Titanium{}:
      track_sk(43003360, False{}, rot, B.pick4(B.four(ws), rot), ps)
    case B.Armored{}:
      track_sk(43003360, True{}, rot, B.pick4(B.four(ws), rot), ps)
    case B.Bridge{}:
      span_in(False{}, on, ps, t, i, ws)
    case B.Phase{}:
      span_in(True{}, on, ps, t, i, ws)
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

# all: every tile's way, for the sides that links come in on.
def parts_in(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, +k: Nat, +ps: +List<B.Tile>, +timing: M.Timing,
  +on: +List<Bool>, +orders: +List<B.Row>, +all: +List<Maybe<&2, B.Way>>) -> +List<B.Part>:
  match qs ls:
    case Con{+t, r} Con{l, more}:
      part_in(B.block_of(t), B.rot_of(t), B.set_of(t), l, sides_in(all, k), timing, ps, B.bool_at(on, k),
        B.permute(B.row_at(orders, k), B.near(ps, 0n, t))) <> parts_in(r, more, 1n+k, ps, timing, on, orders, all)
    case _ _:
      Nil{}

def parts_ways(qs: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +timing: M.Timing, +on: +List<Bool>,
  +orders: +List<B.Row>) -> {B.parts(qs, k, ps, timing, on, orders) ==
    parts_in(skels(qs), ways(qs, ps), k, skels(ps), timing, on, orders, ways(ps, ps)) : +List<B.Part>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +was = B.parts(t <> r, k, ps, timing, on, orders)
      +us = skels(ps)
      +tu = skel(t)
      +all = ways(ps, ps)
      +l = B.link_way(ps, t)
      +more = parts_in(skels(r), ways(r, ps), 1n+k, us, timing, on, orders, all)
      %near_sk(ps, 0n, t) : {was == part_in(B.block_of(tu), B.rot_of(tu), B.set_of(tu), l, sides_in(all, k), timing, us,
        B.bool_at(on, k), B.permute(B.row_at(orders, k), _)) <> more : +List<B.Part>}
      +ws = B.permute(B.row_at(orders, k), B.near(ps, 0n, t))
      %block_sk(t) : {was == part_in(_, B.rot_of(tu), B.set_of(tu), l, sides_in(all, k), timing, us,
        B.bool_at(on, k), ws) <> more : +List<B.Part>}
      %rot_sk(t) : {was == part_in(B.block_of(t), _, B.set_of(tu), l, sides_in(all, k), timing, us,
        B.bool_at(on, k), ws) <> more : +List<B.Part>}
      %set_sk(t) : {was == part_in(B.block_of(t), B.rot_of(t), _, l, sides_in(all, k), timing, us,
        B.bool_at(on, k), ws) <> more : +List<B.Part>}
      %part_of_in(B.block_of(t), B.rot_of(t), B.set_of(t), t, timing, ps, k, B.bool_at(on, k), ws) :
        {was == _ <> more : +List<B.Part>}
      %parts_ways(r, 1n+k, ps, timing, on, orders) :
        {was == B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, timing, ps, k, B.bool_at(on, k), ws) <> _ :
          +List<B.Part>}
      {==}

# The wires a site's nodes make.
def wires(+ps: +List<B.Tile>) -> +List<B.Row>:
  B.wire(ps, 0n, ps, B.no_rows(ps))

def live_in(+sk: +List<B.Tile>, +ls: +List<Maybe<&2, B.Way>>, +rs: +List<B.Row>, +feeds: +List<B.Feed>,
  +nodes: +List<Nat>, +own: +List<Nat>, +timing: M.Timing, l: B.Luck, bad: Bool) -> B.Live:
  match l:
    case B.Luck{+orders, +used}:
      B.Live{B.Plant{B.trays(B.has_tray(sk), parts_in(sk, ls, 0n, sk, timing, Pl.power_with(sk, nodes, own, rs), orders,
          ls), sk, orders), feeds},
        B.State{B.cells(sk, 0n, sk, orders, used), B.order(sk, 0n), B.zeros(feeds), 0n, False{},
          bad || B.short_of(B.docks(sk, orders))}}

def live_of(+s: B.Site, +timing: M.Timing, +l: B.Luck, bad: Bool) -> B.Live:
  B.Live{B.plant_of(s, timing, l), B.start(s, l, bad || B.dock_short(s, l))}

def live_ways(+ps: +List<B.Tile>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +timing: M.Timing,
  l: B.Luck, +bad: Bool) -> {live_of(B.Site{ps, feeds, nodes, own}, timing, l, bad) ==
    live_in(skels(ps), ways(ps, ps), wires(ps), feeds, nodes, own, timing, l, bad) : B.Live}:
  match l:
    case B.Luck{+orders, +used}:
      +was = live_of(B.Site{ps, feeds, nodes, own}, timing, B.Luck{orders, used}, bad)
      +sk = skels(ps)
      +ls = ways(ps, ps)
      +on = Pl.power_with(ps, nodes, own, wires(ps))
      +end = {B.State{B.cells(sk, 0n, sk, orders, used), B.order(sk, 0n), B.zeros(feeds), 0n, False{},
          bad || B.short_of(B.docks(sk, orders))} : B.State}
      %has_tray_sk(ps) : {was == B.Live{B.Plant{B.trays(_, parts_in(sk, ls, 0n, sk, timing,
        Pl.power_with(sk, nodes, own, wires(ps)), orders, ls), sk, orders), feeds}, end} : B.Live}
      %power_with_sk(ps, nodes, own, wires(ps)) : {was == B.Live{B.Plant{B.trays(B.has_tray(ps),
        parts_in(sk, ls, 0n, sk, timing, _, orders, ls), sk, orders), feeds}, end} : B.Live}
      %parts_ways(ps, 0n, ps, timing, on, orders) :
        {was == B.Live{B.Plant{B.trays(B.has_tray(ps), _, sk, orders), feeds}, end} : B.Live}
      %trays_sk(B.has_tray(ps), B.parts(ps, 0n, ps, timing, on, orders), ps, orders) :
        {was == B.Live{B.Plant{_, feeds}, end} : B.Live}
      +pl = B.plant_of(B.Site{ps, feeds, nodes, own}, timing, B.Luck{orders, used})
      %cells_sk(ps, 0n, ps, orders, used) : {was == B.Live{pl, B.State{_, B.order(sk, 0n), B.zeros(feeds), 0n, False{},
        bad || B.short_of(B.docks(sk, orders))}} : B.Live}
      %order_sk(ps, 0n) : {was == B.Live{pl, B.State{B.cells(ps, 0n, ps, orders, used), _, B.zeros(feeds), 0n, False{},
        bad || B.short_of(B.docks(sk, orders))}} : B.Live}
      %docks_sk(ps, orders) : {was == B.Live{pl, B.State{B.cells(ps, 0n, ps, orders, used), B.order(ps, 0n),
        B.zeros(feeds), 0n, False{}, bad || B.short_of(_)}} : B.Live}
      {==}

# ---- Twins: designs with the same skeleton ----

def shift_sk(ts: +List<B.Tile>) -> {skels(B.shift(ts)) == skels(B.shift(skels(ts))) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +item, to, links}, +r}:
      match to:
        case None{}:
          +t = {B.Tile{b, 4n+x, 4n+y, rot, item, None{}, Nil{}} : B.Tile}
          %shift_sk(r) : {t <> skels(B.shift(r)) == t <> _ : +List<B.Tile>}
          {==}
        case Some{k}:
          +t = {B.Tile{b, 4n+x, 4n+y, rot, item, Some{Game.Link{0n, 0n}}, Nil{}} : B.Tile}
          %shift_sk(r) : {t <> skels(B.shift(r)) == t <> _ : +List<B.Tile>}
          {==}

def skels_shift(+us: +List<B.Tile>, +vs: +List<B.Tile>, e: {skels(us) == skels(vs) : +List<B.Tile>}) ->
    {skels(B.shift(us)) == skels(B.shift(vs)) : +List<B.Tile>}:
  %Equal.sym(+List<B.Tile>, skels(B.shift(us)), skels(B.shift(skels(us))), shift_sk(us)) :
    {_ == skels(B.shift(vs)) : +List<B.Tile>}
  %Equal.sym(+List<B.Tile>, skels(B.shift(vs)), skels(B.shift(skels(vs))), shift_sk(vs)) :
    {skels(B.shift(skels(us))) == _ : +List<B.Tile>}
  %e : {skels(B.shift(skels(us))) == skels(B.shift(_)) : +List<B.Tile>}
  {==}

# Everything that is placed when the print's tiles are us.
def standing(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> +List<B.Tile>:
  List.append(&2, B.Tile, B.shift(us), around(skels(B.shift(us)), ins, outs))

def init_in(+sk: +List<B.Tile>, +ls: +List<Maybe<&2, B.Way>>, +rs: +List<B.Row>, +known: Bool, +ins: +List<P.Inlet>,
  +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +t: M.Timing, +l: B.Luck) -> B.Live:
  +ps = List.append(&2, B.Tile, sk, skels(around(sk, ins, outs)))
  live_in(ps, ls, rs, B.feeds_of(B.grouped(B.leads_of(leads_in(sk, ins))), Nat.add(B.tlen(sk),
      Nat.add(B.tlen(B.extra_of(leads_in(sk, ins))), B.tlen(B.drain_extra(B.drains(outs, sk)))))),
    B.grid_nodes(gs, sk), B.grid_of(leads_in(sk, ins)), t, l, Bool.not(known && B.apart(ps)))

def init_sk(+w: Nat, +h: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>,
  +t: M.Timing, +l: B.Luck) -> {B.init(B.Job{mk(w, h, us, ins, outs, gs), t, l}) ==
    init_in(skels(B.shift(us)), ways(standing(us, ins, outs), standing(us, ins, outs)), wires(standing(us, ins, outs)),
      B.all_modelled(us), ins, outs, gs, t, l) : B.Live}:
  +was = B.init(B.Job{mk(w, h, us, ins, outs, gs), t, l})
  +sk = skels(B.shift(us))
  +ps = standing(us, ins, outs)
  +ar = around(sk, ins, outs)
  +feeds = B.feeds_of(B.grouped(B.leads_of(leads_in(sk, ins))), Nat.add(B.tlen(sk),
      Nat.add(B.tlen(B.extra_of(leads_in(sk, ins))), B.tlen(B.drain_extra(B.drains(outs, sk))))))
  +nodes = B.grid_nodes(gs, sk)
  +own = B.grid_of(leads_in(sk, ins))
  %app_sk(B.shift(us), ar) : {was == live_in(_, ways(ps, ps), wires(ps), feeds, nodes, own, t, l,
    Bool.not(B.all_modelled(us) && B.apart(_))) : B.Live}
  %apart_sk(ps) : {was == live_in(skels(ps), ways(ps, ps), wires(ps), feeds, nodes, own, t, l,
    Bool.not(B.all_modelled(us) && _)) : B.Live}
  %live_ways(ps, feeds, nodes, own, t, l, Bool.not(B.all_modelled(us) && B.apart(ps))) : {was == _ : B.Live}
  %site_sk(w, h, us, ins, outs, gs) :
    {was == live_of(_, t, l, Bool.not(B.all_modelled(us) && B.apart(B.places_of(_)))) : B.Live}
  {==}

def modelled_twin(+us: +List<B.Tile>, +vs: +List<B.Tile>, e: {skels(us) == skels(vs) : +List<B.Tile>}) ->
    {B.all_modelled(us) == B.all_modelled(vs) : Bool}:
  %Equal.sym(Bool, B.all_modelled(us), B.all_modelled(skels(us)), modelled_sk(us)) : {_ == B.all_modelled(vs) : Bool}
  %Equal.sym(Bool, B.all_modelled(vs), B.all_modelled(skels(vs)), modelled_sk(vs)) :
    {B.all_modelled(skels(us)) == _ : Bool}
  %e : {B.all_modelled(skels(us)) == B.all_modelled(_) : Bool}
  {==}

def twin_init(+w: Nat, +h: Nat, +us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>, +t: M.Timing, +l: B.Luck, +e: {skels(us) == skels(vs) : +List<B.Tile>},
  way: {ways(standing(us, ins, outs), standing(us, ins, outs)) ==
    ways(standing(vs, ins, outs), standing(vs, ins, outs)) : +List<Maybe<&2, B.Way>>},
  wire: {wires(standing(us, ins, outs)) == wires(standing(vs, ins, outs)) : +List<B.Row>}) ->
    {B.init(B.Job{mk(w, h, us, ins, outs, gs), t, l}) == B.init(B.Job{mk(w, h, vs, ins, outs, gs), t, l}) : B.Live}:
  +p = standing(us, ins, outs)
  +a = B.init(B.Job{mk(w, h, us, ins, outs, gs), t, l})
  +sk = skels(B.shift(us))
  %Equal.sym(B.Live, B.init(B.Job{mk(w, h, vs, ins, outs, gs), t, l}), init_in(skels(B.shift(vs)),
      ways(standing(vs, ins, outs), standing(vs, ins, outs)), wires(standing(vs, ins, outs)), B.all_modelled(vs), ins,
      outs, gs, t, l), init_sk(w, h, vs, ins, outs, gs, t, l)) : {a == _ : B.Live}
  %wire : {a == init_in(skels(B.shift(vs)), ways(standing(vs, ins, outs), standing(vs, ins, outs)), _,
    B.all_modelled(vs), ins, outs, gs, t, l) : B.Live}
  %way : {a == init_in(skels(B.shift(vs)), _, wires(p), B.all_modelled(vs), ins, outs, gs, t, l) : B.Live}
  %modelled_twin(us, vs, e) : {a == init_in(skels(B.shift(vs)), ways(p, p), wires(p), _, ins, outs, gs, t, l) : B.Live}
  %skels_shift(us, vs, e) :
    {a == init_in(_, ways(p, p), wires(p), B.all_modelled(us), ins, outs, gs, t, l) : B.Live}
  init_sk(w, h, us, ins, outs, gs, t, l)

def bares_sk(ts: +List<B.Tile>) -> {Pl.bares(ts) == Pl.bares(skels(ts)) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, rot, item, to, links}, +r}:
      +t = {B.Tile{b, x, y, Game.East{}, None{}, None{}, Nil{}} : B.Tile}
      %bares_sk(r) : {t <> Pl.bares(r) == t <> _ : +List<B.Tile>}
      {==}

def bounds_sk(+ts: +List<B.Tile>) -> {B.bounds(ts) == B.bounds(skels(ts)) : B.Bounds}:
  %Equal.sym(B.Bounds, B.bounds(skels(ts)), B.bounds(Pl.bares(skels(ts))), Pl.bounds_bare(skels(ts))) :
    {B.bounds(ts) == _ : B.Bounds}
  %bares_sk(ts) : {B.bounds(ts) == B.bounds(_) : B.Bounds}
  Pl.bounds_bare(ts)

def ports_sk(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>, q: Rate.Request) ->
    {B.ports_ok(mk(w, h, ts, ins, outs, gs), q) == B.ports_ok(mk(w, h, skels(ts), ins, outs, gs), q) : Bool}:
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      +q = {Rate.Request{wanted, coal, sand} : Rate.Request}
      +was = B.ports_ok(mk(w, h, ts, ins, outs, gs), q)
      +us = skels(ts)
      +b = B.bounds(ts)
      +tc = P.total(ins, M.Coal{})
      +td = P.total(ins, M.Sand{})
      +nc = B.inlets_of(ins, M.Coal{})
      +nd = B.inlets_of(ins, M.Sand{})
      +so = B.some_outlet(outs)
      +sl = B.some_link(gs)
      +di = P.distinct(gs)
      %bounds_sk(ts) : {was == Pl.ports_with(B.box_ok(_), B.smelters(us), so, B.inlets_ok(ins, us, _),
        B.outlets_ok(outs, us, _), tc, td, nc, nd, sl, di, B.all_nodes(gs, us), q) : Bool}
      %smelters_sk(ts) : {was == Pl.ports_with(B.box_ok(b), _, so, B.inlets_ok(ins, us, b),
        B.outlets_ok(outs, us, b), tc, td, nc, nd, sl, di, B.all_nodes(gs, us), q) : Bool}
      %inlets_ok_sk(ins, ts, b) : {was == Pl.ports_with(B.box_ok(b), B.smelters(ts), so, _,
        B.outlets_ok(outs, us, b), tc, td, nc, nd, sl, di, B.all_nodes(gs, us), q) : Bool}
      %outlets_ok_sk(outs, ts, b) : {was == Pl.ports_with(B.box_ok(b), B.smelters(ts), so, B.inlets_ok(ins, ts, b),
        _, tc, td, nc, nd, sl, di, B.all_nodes(gs, us), q) : Bool}
      %all_nodes_sk(gs, ts) : {was == Pl.ports_with(B.box_ok(b), B.smelters(ts), so, B.inlets_ok(ins, ts, b),
        B.outlets_ok(outs, ts, b), tc, td, nc, nd, sl, di, _, q) : Bool}
      {==}

def places_sk(+w: Nat, +h: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>) -> {B.apart(B.places_of(B.site(mk(w, h, us, ins, outs, gs)))) ==
    B.apart(List.append(&2, B.Tile, skels(B.shift(us)), skels(around(skels(B.shift(us)), ins, outs)))) : Bool}:
  +was = B.apart(B.places_of(B.site(mk(w, h, us, ins, outs, gs))))
  %app_sk(B.shift(us), around(skels(B.shift(us)), ins, outs)) : {was == B.apart(_) : Bool}
  %apart_sk(standing(us, ins, outs)) : {was == _ : Bool}
  %site_sk(w, h, us, ins, outs, gs) : {was == B.apart(B.places_of(_)) : Bool}
  {==}

# The rules hold for a twin too.
def twin_legal(+w: Nat, +h: Nat, +us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>, +q: Rate.Request, +e: {skels(us) == skels(vs) : +List<B.Tile>}) ->
    {L.legal(mk(w, h, us, ins, outs, gs), q) == L.legal(mk(w, h, vs, ins, outs, gs), q) : Bool}:
  +a = mk(w, h, us, ins, outs, gs)
  +b = mk(w, h, vs, ins, outs, gs)
  +was = L.legal(a, q)
  +ok = L.enough(ins, M.Coal{}, L.use(q, M.Coal{})) && L.enough(ins, M.Sand{}, L.use(q, M.Sand{}))
  +pa = B.apart(B.places_of(B.site(a)))
  %modelled_twin(us, vs, e) : {was == Bool.and(Bool.and(Bool.and(_, B.apart(B.places_of(B.site(b)))), B.ports_ok(b, q)),
    ok) : Bool}
  +m = B.all_modelled(us)
  %Equal.sym(Bool, B.apart(B.places_of(B.site(b))), B.apart(List.append(&2, B.Tile, skels(B.shift(vs)),
    skels(around(skels(B.shift(vs)), ins, outs)))), places_sk(w, h, vs, ins, outs, gs)) :
    {was == Bool.and(Bool.and(Bool.and(m, _), B.ports_ok(b, q)), ok) : Bool}
  %skels_shift(us, vs, e) : {was == Bool.and(Bool.and(Bool.and(m, B.apart(List.append(&2, B.Tile, _,
    skels(around(_, ins, outs))))), B.ports_ok(b, q)), ok) : Bool}
  %places_sk(w, h, us, ins, outs, gs) : {was == Bool.and(Bool.and(Bool.and(m, _), B.ports_ok(b, q)), ok) : Bool}
  %Equal.sym(Bool, B.ports_ok(b, q), B.ports_ok(mk(w, h, skels(vs), ins, outs, gs), q),
    ports_sk(w, h, vs, ins, outs, gs, q)) : {was == Bool.and(Bool.and(Bool.and(m, pa), _), ok) : Bool}
  %e : {was == Bool.and(Bool.and(Bool.and(m, pa), B.ports_ok(mk(w, h, _, ins, outs, gs), q)), ok) : Bool}
  %ports_sk(w, h, us, ins, outs, gs, q) : {was == Bool.and(Bool.and(Bool.and(m, pa), _), ok) : Bool}
  {==}

def offer_sk(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +before: +List<P.Inlet>, +ts: +List<B.Tile>,
  +q: Rate.Request) -> {L.offer(ins, rs, before, ts, q) == L.offer(ins, rs, before, skels(ts), q) : Bool}:
  match ins rs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{r, more}:
      {==}
    case Con{P.Inlet{x, y, from, item, old}, rest} Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      +i = {P.Inlet{x, y, from, item, old} : P.Inlet}
      +was = L.offer(i <> rest, r <> more, before, ts, q)
      +all = {P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest) : +List<P.Inlet>}
      +next = L.offer(rest, more, i <> before, skels(ts), q)
      +mid = Bool.or(Rate.is_le(old, r), Rate.is_le(L.use(q, item), P.total(all, item)))
      %find_sk(ts, 0n, x, y) : {was == Bool.and(L.takes(_, r), Bool.and(mid, next)) : Bool}
      %takes_sk(B.find(ts, 0n, x, y), r) : {was == Bool.and(_, Bool.and(mid, next)) : Bool}
      %offer_sk(rest, more, i <> before, ts, q) :
        {was == Bool.and(L.takes(B.find(ts, 0n, x, y), r), Bool.and(mid, _)) : Bool}
      {==}

def twin_offers(+w: Nat, +h: Nat, +us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>, +rs: +List<Rate.Rate>, +q: Rate.Request, +e: {skels(us) == skels(vs) : +List<B.Tile>}) ->
    {L.offers(mk(w, h, us, ins, outs, gs), rs, q) == L.offers(mk(w, h, vs, ins, outs, gs), rs, q) : Bool}:
  %Equal.sym(Bool, L.offer(ins, rs, Nil{}, vs, q), L.offer(ins, rs, Nil{}, skels(vs), q), offer_sk(ins, rs, Nil{}, vs, q)) :
    {L.offer(ins, rs, Nil{}, us, q) == _ : Bool}
  %e : {L.offer(ins, rs, Nil{}, us, q) == L.offer(ins, rs, Nil{}, _, q) : Bool}
  offer_sk(ins, rs, Nil{}, us, q)

# ---- The same to every rule ----

# e does all that d does: the same requests are legal, the outside may offer
# the same rates, and at any rates both start the same, for every luck.
def Starts(+d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +l: B.Luck) -> Type:
  {B.init(B.Job{L.supplied(e, rs), M.Nominal{}, l}) == B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}) : B.Live} &
    {B.init(B.Job{L.supplied(e, rs), M.Float{}, l}) == B.init(B.Job{L.supplied(d, rs), M.Float{}, l}) : B.Live}

def Same(+d: B.Design, +e: B.Design) -> Type:
  (@r:Rate.Request -> {L.legal(e, r) == L.legal(d, r) : Bool}) &
    (@rs:+List<Rate.Rate> -> @r:Rate.Request -> {L.offers(d, rs, r) == L.offers(e, rs, r) : Bool}) &
    (@rs:+List<Rate.Rate> -> @l:B.Luck -> Starts(d, e, rs, l))

# Both timings from an equation for each.
def both_starts(+d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +l: B.Luck,
  f: @t:M.Timing -> {B.init(B.Job{L.supplied(d, rs), t, l}) == B.init(B.Job{L.supplied(e, rs), t, l}) : B.Live},
  g: @t:M.Timing -> {B.init(B.Job{L.supplied(d, rs), t, l}) == B.init(B.Job{L.supplied(e, rs), t, l}) : B.Live}) ->
    Starts(d, e, rs, l):
  (Equal.sym(B.Live, B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), B.init(B.Job{L.supplied(e, rs), M.Nominal{}, l}), f(M.Nominal{})),
   Equal.sym(B.Live, B.init(B.Job{L.supplied(d, rs), M.Float{}, l}), B.init(B.Job{L.supplied(e, rs), M.Float{}, l}), g(M.Float{})))

def starts_back(+d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +l: B.Luck, s: Starts(d, e, rs, l)) -> Starts(e, d, rs, l):
  (a, b) = s
  (Equal.sym(B.Live, B.init(B.Job{L.supplied(e, rs), M.Nominal{}, l}), B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), a),
   Equal.sym(B.Live, B.init(B.Job{L.supplied(e, rs), M.Float{}, l}), B.init(B.Job{L.supplied(d, rs), M.Float{}, l}), b))

def starts_then(+d: B.Design, +e: B.Design, +f: B.Design, +rs: +List<Rate.Rate>, +l: B.Luck, s: Starts(d, e, rs, l),
  u: Starts(e, f, rs, l)) -> Starts(d, f, rs, l):
  (a, b) = s
  (a2, b2) = u
  (Equal.trans(B.Live, B.init(B.Job{L.supplied(f, rs), M.Nominal{}, l}), B.init(B.Job{L.supplied(e, rs), M.Nominal{}, l}),
     B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), a2, a),
   Equal.trans(B.Live, B.init(B.Job{L.supplied(f, rs), M.Float{}, l}), B.init(B.Job{L.supplied(e, rs), M.Float{}, l}),
     B.init(B.Job{L.supplied(d, rs), M.Float{}, l}), b2, b))

def same_self(+d: B.Design) -> Same(d, d):
  (+r => {==}, +rs => +r => {==}, +rs => +l => ({==}, {==}))

def same_back(+d: B.Design, +e: B.Design, s: Same(d, e)) -> Same(e, d):
  (legal, offers, starts) = s
  (+r => Equal.sym(Bool, L.legal(e, r), L.legal(d, r), legal(r)),
   +rs => +r => Equal.sym(Bool, L.offers(d, rs, r), L.offers(e, rs, r), offers(rs, r)),
   +rs => +l => starts_back(d, e, rs, l, starts(rs, l)))

def same_then(+d: B.Design, +e: B.Design, +f: B.Design, s: Same(d, e), u: Same(e, f)) -> Same(d, f):
  (l1, o1, s1) = s
  (l2, o2, s2) = u
  (+r => Equal.trans(Bool, L.legal(f, r), L.legal(e, r), L.legal(d, r), l2(r), l1(r)),
   +rs => +r => Equal.trans(Bool, L.offers(d, rs, r), L.offers(e, rs, r), L.offers(f, rs, r), o1(rs, r), o2(rs, r)),
   +rs => +l => starts_then(d, e, f, rs, l, s1(rs, l), s2(rs, l)))

def refit_none(ins: +List<P.Inlet>) -> {L.refit(ins, Nil{}) == ins : +List<P.Inlet>}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, item, rate}, r}:
      {==}

def supplied_none(d: B.Design) -> {L.supplied(d, Nil{}) == d : B.Design}:
  match d:
    case B.Design{+lay, +ins, +outs, +gs}:
      %Equal.sym(+List<P.Inlet>, L.refit(ins, Nil{}), ins, refit_none(ins)) :
        {B.Design{lay, _, outs, gs} == B.Design{lay, ins, outs, gs} : B.Design}
      {==}

def start_own(+d: B.Design, +e: B.Design, +t: M.Timing, +l: B.Luck,
  s: {B.init(B.Job{L.supplied(e, Nil{}), t, l}) == B.init(B.Job{L.supplied(d, Nil{}), t, l}) : B.Live}) ->
    {B.init(B.Job{e, t, l}) == B.init(B.Job{d, t, l}) : B.Live}:
  %supplied_none(e) : {B.init(B.Job{_, t, l}) == B.init(B.Job{d, t, l}) : B.Live}
  %supplied_none(d) : {B.init(B.Job{L.supplied(e, Nil{}), t, l}) == B.init(B.Job{_, t, l}) : B.Live}
  s

def Own_starts(+d: B.Design, +e: B.Design, +l: B.Luck) -> Type:
  {B.init(B.Job{e, M.Nominal{}, l}) == B.init(B.Job{d, M.Nominal{}, l}) : B.Live} &
    {B.init(B.Job{e, M.Float{}, l}) == B.init(B.Job{d, M.Float{}, l}) : B.Live}

def own_starts(+d: B.Design, +e: B.Design, +l: B.Luck, s: Starts(d, e, Nil{}, l)) -> Own_starts(d, e, l):
  (a, b) = s
  (start_own(d, e, M.Nominal{}, l, a), start_own(d, e, M.Float{}, l, b))

def runs_go(+q: Rate.Request, +n: Nat, +d: B.Design, +e: B.Design, +l: B.Luck, s: Own_starts(d, e, l),
  w: L.serves(L.start(L.Filed{}, B.Job{d, M.Nominal{}, l}), q, n) & L.busy(L.start(L.Filed{}, B.Job{d, M.Float{}, l}), q, n)) ->
    L.serves(L.start(L.Filed{}, B.Job{e, M.Nominal{}, l}), q, n) & L.busy(L.start(L.Filed{}, B.Job{e, M.Float{}, l}), q, n):
  (a, b) = s
  Pl.own_run(L.Filed{}, q, n, B.Job{d, M.Nominal{}, l}, B.Job{d, M.Float{}, l}, B.Job{e, M.Nominal{}, l}, B.Job{e, M.Float{}, l}, a, b, w)

def keeps_go(+q: Rate.Request, +n: Nat, +d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +l: B.Luck, s: Starts(d, e, rs, l),
  w: L.delivers(B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), q, n) & L.busy(B.init(B.Job{L.supplied(d, rs), M.Float{}, l}), q, n)) ->
    L.delivers(B.init(B.Job{L.supplied(e, rs), M.Nominal{}, l}), q, n) & L.busy(B.init(B.Job{L.supplied(e, rs), M.Float{}, l}), q, n):
  (a, b) = s
  Pl.any_run(L.Filed{}, q, n, B.Job{L.supplied(d, rs), M.Nominal{}, l}, B.Job{L.supplied(d, rs), M.Float{}, l},
    B.Job{L.supplied(e, rs), M.Nominal{}, l}, B.Job{L.supplied(e, rs), M.Float{}, l}, a, b, w)

# L.keeps carries over to a design that is the same.
def keeps_same(+q: Rate.Request, +d: B.Design, +e: B.Design, +n: Nat, s: Same(d, e), w: L.keeps(L.Filed{}, q, d, n)) ->
    L.keeps(L.Filed{}, q, e, n):
  (legal, offers, starts) = s
  +k = M.split(q, Nat.sub(n, 1n))
  +rs => off => +l => keeps_go(q, n, d, e, rs, l, starts(rs, l),
    w(rs, (%Equal.sym(Bool, L.offers(d, rs, k), L.offers(e, rs, k), offers(rs, k)) : M.Yes(_)
      off), l))

def runs_same(+q: Rate.Request, +d: B.Design, +e: B.Design, +n: Nat, s: Same(d, e), w: L.runs(L.Filed{}, q, d, n)) ->
    L.runs(L.Filed{}, q, e, n):
  (legal, offers, starts) = s
  +l => runs_go(q, n, d, e, l, own_starts(d, e, l, starts(Nil{}, l)), w(l))

def legal_same(+q: Rate.Request, +d: B.Design, +e: B.Design, s: Same(d, e), ok: M.Yes(L.legal(d, q))) -> M.Yes(L.legal(e, q)):
  (legal, offers, starts) = s
  %Equal.sym(Bool, L.legal(e, q), L.legal(d, q), legal(q)) : M.Yes(_)
  ok

def works_same(+q: Rate.Request, +d: B.Design, +e: B.Design, +n: Nat, s1: Same(d, e), s2: Same(d, e), s3: Same(d, e),
  w: L.works(q, d, n)) -> L.works(q, e, n):
  (ok, own, any) = w
  (legal_same(M.split(q, Nat.sub(n, 1n)), d, e, s1, ok), runs_same(q, d, e, n, s2, own), keeps_same(q, d, e, n, s3, any))

# ---- Moving ----

def same_up(+d: B.Design, +bx: Bool, +by: Bool) -> Same(d, Pl.up_design(d, bx, by)):
  +e = Pl.up_design(d, bx, by)
  (+r => Equal.sym(Bool, L.legal(d, r), L.legal(e, r), Pl.rules_up(d, r, bx, by)),
   +rs => +r => Pl.offers_up(d, rs, r, bx, by),
   +rs => +l => both_starts(d, e, rs, l, +t => Pl.offered_up(d, rs, t, l, bx, by), +t => Pl.offered_up(d, rs, t, l, bx, by)))

# A moved design is the same to every rule.
def same_moved(+dx: Nat, +dy: Nat, +d: B.Design) -> Same(d, Pl.move(d, dx, dy)):
  match dx:
    case 0n:
      match dy:
        case 0n:
          %Equal.sym(B.Design, Pl.move(d, 0n, 0n), d, Pl.z_design(d)) : Same(d, _)
          same_self(d)
        case 1n++p:
          %Pl.y_design(d, p) : Same(d, _)
          same_then(d, Pl.move(d, 0n, p), Pl.up_design(Pl.move(d, 0n, p), False{}, True{}), same_moved(0n, p, d),
            same_up(Pl.move(d, 0n, p), False{}, True{}))
    case 1n++p:
      %Pl.x_design(d, p, dy) : Same(d, _)
      same_then(d, Pl.move(d, p, dy), Pl.up_design(Pl.move(d, p, dy), True{}, False{}), same_moved(p, dy, d),
        same_up(Pl.move(d, p, dy), True{}, False{}))

def legal_header(-w: Nat, -h: Nat, -w2: Nat, -h2: Nat, -ts: +List<B.Tile>, -ins: +List<P.Inlet>, -outs: +List<P.Outlet>,
  -gs: +List<Game.Link>, r: Rate.Request) -> {L.legal(B.Design{B.Layout{w2, h2, ts}, ins, outs, gs}, r) ==
    L.legal(B.Design{B.Layout{w, h, ts}, ins, outs, gs}, r) : Bool}:
  match r:
    case Rate.Request{a, b, c}:
      {==}

def same_headed_go(b: B.Bounds, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>) -> Same(B.Design{B.Layout{w, h, ts}, ins, outs, gs}, B.Design{E.right_layout(ts, b), ins, outs, gs}):
  match b:
    case B.Bounds{left, bottom, +right, +top}:
      (+r => legal_header(w, h, right, top, ts, ins, outs, gs, r), +rs => +r => {==}, +rs => +l => ({==}, {==}))

# The width and height written in the header do nothing.
def same_headed(d: B.Design) -> Same(d, E.headed(d)):
  match d:
    case B.Design{B.Layout{+w, +h, +ts}, +ins, +outs, +gs}:
      same_headed_go(B.bounds(ts), w, h, ts, ins, outs, gs)

def twin_starts(+w: Nat, +h: Nat, +us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>, +rs: +List<Rate.Rate>, +l: B.Luck, +e: {skels(us) == skels(vs) : +List<B.Tile>},
  s: {ways(standing(us, L.refit(ins, rs), outs), standing(us, L.refit(ins, rs), outs)) ==
      ways(standing(vs, L.refit(ins, rs), outs), standing(vs, L.refit(ins, rs), outs)) : +List<Maybe<&2, B.Way>>} &
    {wires(standing(us, L.refit(ins, rs), outs)) == wires(standing(vs, L.refit(ins, rs), outs)) : +List<B.Row>}) ->
    Starts(mk(w, h, us, ins, outs, gs), mk(w, h, vs, ins, outs, gs), rs, l):
  (+way, +wire) = s
  both_starts(mk(w, h, us, ins, outs, gs), mk(w, h, vs, ins, outs, gs), rs, l,
    +t => twin_init(w, h, us, vs, L.refit(ins, rs), outs, gs, t, l, e, way, wire),
    +t => twin_init(w, h, us, vs, L.refit(ins, rs), outs, gs, t, l, e, way, wire))

# Twins at any rates.
def same_twin(+w: Nat, +h: Nat, +us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>, +e: {skels(us) == skels(vs) : +List<B.Tile>},
  alike: @rs:+List<Rate.Rate> -> {ways(standing(us, L.refit(ins, rs), outs), standing(us, L.refit(ins, rs), outs)) ==
      ways(standing(vs, L.refit(ins, rs), outs), standing(vs, L.refit(ins, rs), outs)) : +List<Maybe<&2, B.Way>>} &
    {wires(standing(us, L.refit(ins, rs), outs)) == wires(standing(vs, L.refit(ins, rs), outs)) : +List<B.Row>}) ->
    Same(mk(w, h, us, ins, outs, gs), mk(w, h, vs, ins, outs, gs)):
  +a = mk(w, h, us, ins, outs, gs)
  +b = mk(w, h, vs, ins, outs, gs)
  (+r => Equal.sym(Bool, L.legal(a, r), L.legal(b, r), twin_legal(w, h, us, vs, ins, outs, gs, r, e)),
   +rs => +r => twin_offers(w, h, us, vs, ins, outs, gs, rs, r, e),
   +rs => +l => twin_starts(w, h, us, vs, ins, outs, gs, rs, l, e, alike(rs)))

# ---- The wires, node by node ----
# The nodes' links act on the site only through its skeleton sk.

def own_sk(t: B.Tile, +tx: Nat, +ty: Nat) -> {B.own_tile(t, tx, ty) == B.own_tile(skel(t), tx, ty) : Bool}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def relink_sk(hit: Maybe<&2, B.Spot>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +tx: Nat, +ty: Nat) -> {B.relink(hit, rs, a, pa, tx, ty) ==
    B.relink(skel_spot(hit), rs, a, skel(pa), tx, ty) : +List<B.Row>}:
  match hit:
    case None{}:
      {==}
    case Some{B.Spot{+b, +q}}:
      +qu = skel(q)
      +pu = skel(pa)
      +was = B.relink(Some{B.Spot{b, q}}, rs, a, pa, tx, ty)
      %block_sk(q) : {was == Pl.relink_with(B.own_tile(qu, tx, ty), B.laser(pu, qu), B.laser(qu, pu),
        _, rs, a, b) : +List<B.Row>}
      %own_sk(q, tx, ty) :
        {was == Pl.relink_with(_, B.laser(pu, qu), B.laser(qu, pu), B.block_of(q), rs, a, b) : +List<B.Row>}
      %laser_sk(pa, q) :
        {was == Pl.relink_with(B.own_tile(q, tx, ty), _, B.laser(qu, pu), B.block_of(q), rs, a, b) : +List<B.Row>}
      %laser_sk(q, pa) :
        {was == Pl.relink_with(B.own_tile(q, tx, ty), B.laser(pa, q), _, B.block_of(q), rs, a, b) : +List<B.Row>}
      {==}

def node_links_sk(ks: +List<Game.Link>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile) -> {B.node_links(ks, ps, rs, a, pa) ==
    B.node_links(ks, skels(ps), rs, a, skel(pa)) : +List<B.Row>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+tx, +ty}, +r}:
      +was = B.node_links(Game.Link{tx, ty} <> r, ps, rs, a, pa)
      %find_sk(ps, 0n, tx, ty) : {was == B.node_links(r, skels(ps),
        B.relink(_, rs, a, skel(pa), tx, ty), a, skel(pa)) : +List<B.Row>}
      %relink_sk(B.find(ps, 0n, tx, ty), rs, a, pa, tx, ty) : {was == B.node_links(r,
        skels(ps), _, a, skel(pa)) : +List<B.Row>}
      node_links_sk(r, ps, B.relink(B.find(ps, 0n, tx, ty), rs, a, pa, tx, ty), a, pa)

def wire_in(qs: +List<B.Tile>, +k: Nat, +sk: +List<B.Tile>, +rs: +List<B.Row>) -> +List<B.Row>:
  match qs:
    case Nil{}:
      rs
    case Con{+t, rest}:
      wire_in(rest, 1n+k, sk, B.wire_one(B.node_of(t), sk, rs, k, skel(t)))

def wire_one_sk(ks: Maybe<&2, +List<Game.Link>>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +t: B.Tile) ->
    {B.wire_one(ks, ps, rs, k, t) == B.wire_one(ks, skels(ps), rs, k, skel(t)) : +List<B.Row>}:
  match ks:
    case None{}:
      {==}
    case Some{+links}:
      node_links_sk(links, ps, B.clear(B.row_at(rs, k), rs, k), k, t)

def wire_sk(qs: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +rs: +List<B.Row>) ->
    {B.wire(qs, k, ps, rs) == wire_in(qs, k, skels(ps), rs) : +List<B.Row>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %wire_one_sk(B.node_of(t), ps, rs, k, t) :
        {B.wire(t <> r, k, ps, rs) == wire_in(r, 1n+k, skels(ps), _) : +List<B.Row>}
      wire_sk(r, 1n+k, ps, B.wire_one(B.node_of(t), ps, rs, k, t))

def wires_in(+ps: +List<B.Tile>) -> {wires(ps) == wire_in(ps, 0n, skels(ps), B.no_rows(skels(ps))) : +List<B.Row>}:
  %no_rows_sk(ps) : {wires(ps) == wire_in(ps, 0n, skels(ps), _) : +List<B.Row>}
  wire_sk(ps, 0n, ps, B.no_rows(ps))

# ---- Pulling far coordinates in ----

def pick(yes: Bool, a: Nat, b: Nat) -> Nat:
  match yes:
    case True{}:
      a
    case False{}:
      b

# x, or the end of lo .. hi that is nearest.
def pull(+lo: Nat, +hi: Nat, +x: Nat) -> Nat:
  pick(Nat.is_lt(x, lo), lo, pick(Nat.is_lt(hi, x), hi, x))

def pick4(yes: Bool, -a: Nat, -b: Nat) -> {4n+pick(yes, a, b) == pick(yes, 4n+a, 4n+b) : Nat}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def pull4(+lo: Nat, +hi: Nat, +x: Nat) -> {4n+pull(lo, hi, x) == pull(4n+lo, 4n+hi, 4n+x) : Nat}:
  %pick4(Nat.is_lt(hi, x), hi, x) : {4n+pull(lo, hi, x) == pick(Nat.is_lt(x, lo), 4n+lo, _) : Nat}
  pick4(Nat.is_lt(x, lo), lo, pick(Nat.is_lt(hi, x), hi, x))

def pull_go(+lo: Nat, +hi: Nat, +x: Nat, c: Bool, d: Bool, ec: {Nat.is_lt(x, lo) == c : Bool}, ed: {Nat.is_lt(hi, x) == d : Bool},
  +a: M.Yes(Nat.is_lt(lo, x)), +b: M.Yes(Nat.is_lt(x, hi))) -> {pick(c, lo, pick(d, hi, x)) == x : Nat}:
  match c d:
    case True{} o:
      Empty.absurd({lo == x : Nat}, F.clash(Nat.is_lt(lo, lo), A.lt_irrefl(lo), A.lt_trans(lo, x, lo, a, ec)))
    case False{} True{}:
      Empty.absurd({hi == x : Nat}, F.clash(Nat.is_lt(hi, hi), A.lt_irrefl(hi), A.lt_trans(hi, x, hi, ed, b)))
    case False{} False{}:
      {==}

# A coordinate inside stays.
def pull_in(+lo: Nat, +hi: Nat, +x: Nat, +a: M.Yes(Nat.is_lt(lo, x)), +b: M.Yes(Nat.is_lt(x, hi))) -> {pull(lo, hi, x) == x : Nat}:
  pull_go(lo, hi, x, Nat.is_lt(x, lo), Nat.is_lt(hi, x), {==}, {==}, a, b)

def pulled_go(+lo: Nat, +hi: Nat, +x: Nat, c: Bool, d: Bool, +a: M.Yes(Nat.is_lt(lo, pick(c, lo, pick(d, hi, x)))),
  +b: M.Yes(Nat.is_lt(pick(c, lo, pick(d, hi, x)), hi))) -> {pick(c, lo, pick(d, hi, x)) == x : Nat}:
  match c d:
    case True{} o:
      Empty.absurd({lo == x : Nat}, F.clash(Nat.is_lt(lo, lo), A.lt_irrefl(lo), a))
    case False{} True{}:
      Empty.absurd({hi == x : Nat}, F.clash(Nat.is_lt(hi, hi), A.lt_irrefl(hi), b))
    case False{} False{}:
      {==}

# What was pulled in ends up at an end.
def pulled_in(+lo: Nat, +hi: Nat, +x: Nat, +a: M.Yes(Nat.is_lt(lo, pull(lo, hi, x))), +b: M.Yes(Nat.is_lt(pull(lo, hi, x), hi))) ->
    {pull(lo, hi, x) == x : Nat}:
  pulled_go(lo, hi, x, Nat.is_lt(x, lo), Nat.is_lt(hi, x), a, b)

def pull_low(+lo: Nat, +hi: Nat, +x: Nat, c: Bool, d: Bool, ec: {Nat.is_lt(x, lo) == c : Bool}, +le: M.Yes(Nat.is_le(lo, hi))) ->
    M.Yes(Nat.is_le(lo, pick(c, lo, pick(d, hi, x)))):
  match c d:
    case True{} o:
      A.le_refl(lo)
    case False{} True{}:
      le
    case False{} False{}:
      A.le_of_lt_false(x, lo, ec)

def pull_high(+lo: Nat, +hi: Nat, +x: Nat, c: Bool, d: Bool, ed: {Nat.is_lt(hi, x) == d : Bool}, +le: M.Yes(Nat.is_le(lo, hi))) ->
    M.Yes(Nat.is_le(pick(c, lo, pick(d, hi, x)), hi)):
  match c d:
    case True{} o:
      le
    case False{} True{}:
      A.le_refl(hi)
    case False{} False{}:
      A.le_of_lt_false(hi, x, ed)

def pull_link(w: B.Bounds, k: Game.Link) -> Game.Link:
  match w:
    case B.Bounds{l, o, r, p}:
      match k:
        case Game.Link{x, y}:
          Game.Link{pull(l, r, x), pull(o, p, y)}

def pull_links(+w: B.Bounds, ks: +List<Game.Link>) -> +List<Game.Link>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{k, r}:
      pull_link(w, k) <> pull_links(w, r)

def pull_to(w: B.Bounds, to: Maybe<&2, Game.Link>) -> Maybe<&2, Game.Link>:
  match to:
    case None{}:
      None{}
    case Some{k}:
      Some{pull_link(w, k)}

def pull_tile(+w: B.Bounds, t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      B.Tile{b, x, y, rot, item, pull_to(w, to), pull_links(w, links)}

def pull_tiles(+w: B.Bounds, ts: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      pull_tile(w, t) <> pull_tiles(w, r)

def pull_spot(+w: B.Bounds, s: Maybe<&2, B.Spot>) -> Maybe<&2, B.Spot>:
  match s:
    case None{}:
      None{}
    case Some{B.Spot{k, t}}:
      Some{B.Spot{k, pull_tile(w, t)}}

def skel_pull(+w: B.Bounds, t: B.Tile) -> {skel(pull_tile(w, t)) == skel(t) : B.Tile}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      match to:
        case None{}:
          {==}
        case Some{k}:
          {==}

def skels_pull(+w: B.Bounds, ts: +List<B.Tile>) -> {skels(pull_tiles(w, ts)) == skels(ts) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(B.Tile, skel(pull_tile(w, t)), skel(t), skel_pull(w, t)) :
        {_ <> skels(pull_tiles(w, r)) == skel(t) <> skels(r) : +List<B.Tile>}
      %Equal.sym(+List<B.Tile>, skels(pull_tiles(w, r)), skels(r), skels_pull(w, r)) :
        {skel(t) <> _ == skel(t) <> skels(r) : +List<B.Tile>}
      {==}

# The tiles strictly inside w.
def inner(w: B.Bounds) -> B.Bounds:
  match w:
    case B.Bounds{l, o, r, p}:
      B.Bounds{1n+l, 1n+o, r, p}

def no_spot(s: Maybe<&2, B.Spot>, e: {E.some_spot(s) == False{} : Bool}) -> {s == None{} : Maybe<&2, B.Spot>}:
  match s:
    case None{}:
      {==}
    case Some{v}:
      Empty.absurd({Some{v} == None{} : Maybe<&2, B.Spot>}, F.clash(True{}, e, {==}))

# A pulled link finds what the link found: it is the same link, or neither
# finds anything.
def Lands(+w: B.Bounds, +ps: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) -> Type:
  match w:
    case B.Bounds{+l, +o, +r, +p}:
      ({pull(l, r, x) == x : Nat} & {pull(o, p, y) == y : Nat}) |
        ({B.find(ps, k, pull(l, r, x), pull(o, p, y)) == None{} : Maybe<&2, B.Spot>} &
          {B.find(ps, k, x, y) == None{} : Maybe<&2, B.Spot>})

def lands_in(+l: Nat, +o: Nat, +r: Nat, +p: Nat, +x: Nat, +y: Nat,
  +i: M.Yes(E.in_box(B.Bounds{1n+l, 1n+o, r, p}, x, y))) -> {pull(l, r, x) == x : Nat} & {pull(o, p, y) == y : Nat}:
  +a = M.left(Nat.is_le(1n+l, x) && Nat.is_le(1n+o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
  +b = M.right(Nat.is_le(1n+l, x) && Nat.is_le(1n+o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
  (pull_in(l, r, x, A.lt_of_succ_le(l, x, M.left(Nat.is_le(1n+l, x), Nat.is_le(1n+o, y), a)), M.left(Nat.is_lt(x, r), Nat.is_lt(y, p), b)),
   pull_in(o, p, y, A.lt_of_succ_le(o, y, M.right(Nat.is_le(1n+l, x), Nat.is_le(1n+o, y), a)), M.right(Nat.is_lt(x, r), Nat.is_lt(y, p), b)))

def landed_in(+l: Nat, +o: Nat, +r: Nat, +p: Nat, +x: Nat, +y: Nat,
  +i: M.Yes(E.in_box(B.Bounds{1n+l, 1n+o, r, p}, pull(l, r, x), pull(o, p, y)))) -> {pull(l, r, x) == x : Nat} & {pull(o, p, y) == y : Nat}:
  +u = pull(l, r, x)
  +v = pull(o, p, y)
  +a = M.left(Nat.is_le(1n+l, u) && Nat.is_le(1n+o, v), Nat.is_lt(u, r) && Nat.is_lt(v, p), i)
  +b = M.right(Nat.is_le(1n+l, u) && Nat.is_le(1n+o, v), Nat.is_lt(u, r) && Nat.is_lt(v, p), i)
  (pulled_in(l, r, x, A.lt_of_succ_le(l, u, M.left(Nat.is_le(1n+l, u), Nat.is_le(1n+o, v), a)), M.left(Nat.is_lt(u, r), Nat.is_lt(v, p), b)),
   pulled_in(o, p, y, A.lt_of_succ_le(o, v, M.right(Nat.is_le(1n+l, u), Nat.is_le(1n+o, v), a)), M.right(Nat.is_lt(u, r), Nat.is_lt(v, p), b)))

def lands_go(+l: Nat, +o: Nat, +r: Nat, +p: Nat, +ps: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat,
  +h: M.Yes(E.all_held(ps, B.Bounds{1n+l, 1n+o, r, p})), a: Bool, b: Bool,
  ea: {E.some_spot(B.find(ps, k, x, y)) == a : Bool}, eb: {E.some_spot(B.find(ps, k, pull(l, r, x), pull(o, p, y))) == b : Bool}) ->
    Lands(B.Bounds{l, o, r, p}, ps, k, x, y):
  match a b:
    case True{} c:
      Inl{lands_in(l, o, r, p, x, y, E.found_box(ps, k, x, y, B.Bounds{1n+l, 1n+o, r, p}, h, ea))}
    case False{} True{}:
      Inl{landed_in(l, o, r, p, x, y, E.found_box(ps, k, pull(l, r, x), pull(o, p, y), B.Bounds{1n+l, 1n+o, r, p}, h, eb))}
    case False{} False{}:
      Inr{(no_spot(B.find(ps, k, pull(l, r, x), pull(o, p, y)), eb), no_spot(B.find(ps, k, x, y), ea))}

def lands(w: B.Bounds, +ps: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +h: M.Yes(E.all_held(ps, inner(w)))) ->
    Lands(w, ps, k, x, y):
  match w:
    case B.Bounds{+l, +o, +r, +p}:
      lands_go(l, o, r, p, ps, k, x, y, h, E.some_spot(B.find(ps, k, x, y)), E.some_spot(B.find(ps, k, pull(l, r, x), pull(o, p, y))),
        {==}, {==})

# The wires

def relink_pull(+l: Nat, +o: Nat, +r: Nat, +p: Nat, +sk: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +x: Nat, +y: Nat,
  s: Lands(B.Bounds{l, o, r, p}, sk, 0n, x, y)) ->
    {B.relink(B.find(sk, 0n, pull(l, r, x), pull(o, p, y)), rs, a, pa, pull(l, r, x), pull(o, p, y)) ==
      B.relink(B.find(sk, 0n, x, y), rs, a, pa, x, y) : +List<B.Row>}:
  match s:
    case Inl{same}:
      (+ex, ey) = same
      %Equal.sym(Nat, pull(l, r, x), x, ex) : {B.relink(B.find(sk, 0n, _, pull(o, p, y)), rs, a, pa, _, pull(o, p, y)) ==
        B.relink(B.find(sk, 0n, x, y), rs, a, pa, x, y) : +List<B.Row>}
      %Equal.sym(Nat, pull(o, p, y), y, ey) : {B.relink(B.find(sk, 0n, x, _), rs, a, pa, x, _) ==
        B.relink(B.find(sk, 0n, x, y), rs, a, pa, x, y) : +List<B.Row>}
      {==}
    case Inr{none}:
      (+e1, e2) = none
      %Equal.sym(Maybe<&2, B.Spot>, B.find(sk, 0n, pull(l, r, x), pull(o, p, y)), None{}, e1) :
        {B.relink(_, rs, a, pa, pull(l, r, x), pull(o, p, y)) == B.relink(B.find(sk, 0n, x, y), rs, a, pa, x, y) : +List<B.Row>}
      %Equal.sym(Maybe<&2, B.Spot>, B.find(sk, 0n, x, y), None{}, e2) : {rs == B.relink(_, rs, a, pa, x, y) : +List<B.Row>}
      {==}

def node_links_pull(+l: Nat, +o: Nat, +r: Nat, +p: Nat, ks: +List<Game.Link>, +sk: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat,
  +pa: B.Tile, +h: M.Yes(E.all_held(sk, B.Bounds{1n+l, 1n+o, r, p}))) ->
    {B.node_links(pull_links(B.Bounds{l, o, r, p}, ks), sk, rs, a, pa) == B.node_links(ks, sk, rs, a, pa) : +List<B.Row>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +rest}:
      +w = {B.Bounds{l, o, r, p} : B.Bounds}
      +new = B.relink(B.find(sk, 0n, pull(l, r, x), pull(o, p, y)), rs, a, pa, pull(l, r, x), pull(o, p, y))
      +old = B.relink(B.find(sk, 0n, x, y), rs, a, pa, x, y)
      %Equal.sym(+List<B.Row>, new, old, relink_pull(l, o, r, p, sk, rs, a, pa, x, y, lands(w, sk, 0n, x, y, h))) :
        {B.node_links(pull_links(w, rest), sk, _, a, pa) == B.node_links(rest, sk, old, a, pa) : +List<B.Row>}
      node_links_pull(l, o, r, p, rest, sk, old, a, pa, h)

def pull_some(+w: B.Bounds, ks: Maybe<&2, +List<Game.Link>>) -> Maybe<&2, +List<Game.Link>>:
  match ks:
    case None{}:
      None{}
    case Some{l}:
      Some{pull_links(w, l)}

def node_of_pull(+w: B.Bounds, t: B.Tile) -> {pull_some(w, B.node_of(t)) == B.node_of(pull_tile(w, t)) : Maybe<&2, +List<Game.Link>>}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def wire_one_pull(w: B.Bounds, ks: Maybe<&2, +List<Game.Link>>, +sk: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +t: B.Tile,
  +h: M.Yes(E.all_held(sk, inner(w)))) ->
    {B.wire_one(pull_some(w, ks), sk, rs, k, t) == B.wire_one(ks, sk, rs, k, t) : +List<B.Row>}:
  match w:
    case B.Bounds{+l, +o, +r, +p}:
      match ks:
        case None{}:
          {==}
        case Some{+links}:
          node_links_pull(l, o, r, p, links, sk, B.clear(B.row_at(rs, k), rs, k), k, t, h)

def wire_pull(+w: B.Bounds, qs: +List<B.Tile>, +k: Nat, +sk: +List<B.Tile>, +rs: +List<B.Row>, +h: M.Yes(E.all_held(sk, inner(w)))) ->
    {wire_in(pull_tiles(w, qs), k, sk, rs) == wire_in(qs, k, sk, rs) : +List<B.Row>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +end = wire_in(t <> r, k, sk, rs)
      %Equal.sym(B.Tile, skel(pull_tile(w, t)), skel(t), skel_pull(w, t)) :
        {wire_in(pull_tiles(w, r), 1n+k, sk, B.wire_one(B.node_of(pull_tile(w, t)), sk, rs, k, _)) == end : +List<B.Row>}
      %node_of_pull(w, t) :
        {wire_in(pull_tiles(w, r), 1n+k, sk, B.wire_one(_, sk, rs, k, skel(t))) == end : +List<B.Row>}
      %Equal.sym(+List<B.Row>, B.wire_one(pull_some(w, B.node_of(t)), sk, rs, k, skel(t)), B.wire_one(B.node_of(t), sk, rs, k, skel(t)),
          wire_one_pull(w, B.node_of(t), sk, rs, k, skel(t), h)) :
        {wire_in(pull_tiles(w, r), 1n+k, sk, _) == end : +List<B.Row>}
      wire_pull(w, r, 1n+k, sk, B.wire_one(B.node_of(t), sk, rs, k, skel(t)), h)

# The bridges' ways

def covers_pull(+w: B.Bounds, t: B.Tile, +x: Nat, +y: Nat) -> {B.covers(t, x, y) == B.covers(pull_tile(w, t), x, y) : Bool}:
  match t:
    case B.Tile{b, tx, ty, rot, item, to, links}:
      {==}

def hit_pull(+w: B.Bounds, yes: Bool, k: Nat, t: B.Tile, -f: Maybe<&2, B.Spot>, -g: Maybe<&2, B.Spot>,
  e: {pull_spot(w, f) == g : Maybe<&2, B.Spot>}) ->
    {pull_spot(w, B.hit(yes, k, t, u => f)) == B.hit(yes, k, pull_tile(w, t), u => g) : Maybe<&2, B.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def find_pull(+w: B.Bounds, ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) ->
    {pull_spot(w, B.find(ts, k, x, y)) == B.find(pull_tiles(w, ts), k, x, y) : Maybe<&2, B.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %covers_pull(w, t, x, y) : {pull_spot(w, B.find(t <> r, k, x, y)) == B.hit(_, k, pull_tile(w, t),
        u => B.find(pull_tiles(w, r), 1n+k, x, y)) : Maybe<&2, B.Spot>}
      hit_pull(w, B.covers(t, x, y), k, t, B.find(r, 1n+k, x, y), B.find(pull_tiles(w, r), 1n+k, x, y), find_pull(w, r, 1n+k, x, y))

def ne_eq(+a: Nat, +b: Nat, +lt: M.Yes(Nat.is_lt(a, b))) -> {Nat.is_eq(a, b) == False{} : Bool}:
  A.is_eq_false_of_ne(a, b, +e => F.clash(Nat.is_lt(b, b), A.lt_irrefl(b), (%e : M.Yes(Nat.is_lt(_, b)); lt)))

def ne_eq2(+a: Nat, +b: Nat, +lt: M.Yes(Nat.is_lt(b, a))) -> {Nat.is_eq(a, b) == False{} : Bool}:
  A.is_eq_false_of_ne(a, b, +e => F.clash(Nat.is_lt(b, b), A.lt_irrefl(b), (%e : M.Yes(Nat.is_lt(b, _)); lt)))

def two_false(-a: Bool, -b: Bool, x: {a == False{} : Bool}, y: {b == False{} : Bool}) -> {a == b : Bool}:
  Equal.trans(Bool, a, False{}, b, x, Equal.sym(Bool, b, False{}, y))

def pull_eq(+lo: Nat, +hi: Nat, +a: Nat, +x: Nat, c: Bool, d: Bool, +ec: {Nat.is_lt(a, lo) == c : Bool}, +ed: {Nat.is_lt(hi, a) == d : Bool},
  +i: M.Yes(Nat.is_lt(lo, x)), +j: M.Yes(Nat.is_lt(x, hi))) ->
    {Nat.is_eq(pick(c, lo, pick(d, hi, a)), x) == Nat.is_eq(a, x) : Bool}:
  match c d:
    case True{} o:
      two_false(Nat.is_eq(lo, x), Nat.is_eq(a, x), ne_eq(lo, x, i), ne_eq(a, x, A.lt_trans(a, lo, x, ec, i)))
    case False{} True{}:
      two_false(Nat.is_eq(hi, x), Nat.is_eq(a, x), ne_eq2(hi, x, j), ne_eq2(a, x, A.lt_trans(x, hi, a, j, ed)))
    case False{} False{}:
      {==}

def points_pull(+l: Nat, +o: Nat, +r: Nat, +p: Nat, to: Maybe<&2, Game.Link>, +x: Nat, +y: Nat,
  +i: M.Yes(E.in_box(B.Bounds{1n+l, 1n+o, r, p}, x, y))) ->
    {B.points_at(pull_to(B.Bounds{l, o, r, p}, to), x, y) == B.points_at(to, x, y) : Bool}:
  match to:
    case None{}:
      {==}
    case Some{Game.Link{+a, +b}}:
      +i1 = M.left(Nat.is_le(1n+l, x) && Nat.is_le(1n+o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      +i2 = M.right(Nat.is_le(1n+l, x) && Nat.is_le(1n+o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      %Equal.sym(Bool, Nat.is_eq(pull(l, r, a), x), Nat.is_eq(a, x), pull_eq(l, r, a, x, Nat.is_lt(a, l), Nat.is_lt(r, a), {==}, {==},
          A.lt_of_succ_le(l, x, M.left(Nat.is_le(1n+l, x), Nat.is_le(1n+o, y), i1)), M.left(Nat.is_lt(x, r), Nat.is_lt(y, p), i2))) :
        {Bool.and(_, Nat.is_eq(pull(o, p, b), y)) == Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)) : Bool}
      %Equal.sym(Bool, Nat.is_eq(pull(o, p, b), y), Nat.is_eq(b, y), pull_eq(o, p, b, y, Nat.is_lt(b, o), Nat.is_lt(p, b), {==}, {==},
          A.lt_of_succ_le(o, y, M.right(Nat.is_le(1n+l, x), Nat.is_le(1n+o, y), i1)), M.right(Nat.is_lt(x, r), Nat.is_lt(y, p), i2))) :
        {Bool.and(Nat.is_eq(a, x), _) == Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)) : Bool}
      {==}

def link_hit_pull(+l: Nat, +o: Nat, +r: Nat, +p: Nat, s: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat,
  +i: M.Yes(E.in_box(B.Bounds{1n+l, 1n+o, r, p}, x, y))) ->
    {B.link_hit(pull_spot(B.Bounds{l, o, r, p}, s), b, x, y, tx, ty) == B.link_hit(s, b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{+k, B.Tile{+qb, +qx, +qy, qrot, qitem, +qto, qlinks}}}:
      %Equal.sym(Bool, B.points_at(pull_to(B.Bounds{l, o, r, p}, qto), x, y), B.points_at(qto, x, y), points_pull(l, o, r, p, qto, x, y, i)) :
        {Pl.link_at(_, k, B.same_span(b, qb), B.reach(b), qx, qy, x, y, tx, ty) ==
          Pl.link_at(B.points_at(qto, x, y), k, B.same_span(b, qb), B.reach(b), qx, qy, x, y, tx, ty) : Maybe<&2, B.Way>}
      {==}

def way_at(+ps: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) -> Maybe<&2, B.Way>:
  B.link_hit(B.find(ps, 0n, tx, ty), b, x, y, tx, ty)

def way_pull_go(+l: Nat, +o: Nat, +r: Nat, +p: Nat, +ps: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat,
  +i: M.Yes(E.in_box(B.Bounds{1n+l, 1n+o, r, p}, x, y)), s: Lands(B.Bounds{l, o, r, p}, ps, 0n, tx, ty)) ->
    {way_at(pull_tiles(B.Bounds{l, o, r, p}, ps), b, x, y, pull(l, r, tx), pull(o, p, ty)) == way_at(ps, b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  match s:
    case Inl{same}:
      (+ex, ey) = same
      +w = {B.Bounds{l, o, r, p} : B.Bounds}
      +ux = pull(l, r, tx)
      +uy = pull(o, p, ty)
      %find_pull(w, ps, 0n, ux, uy) : {B.link_hit(_, b, x, y, ux, uy) == way_at(ps, b, x, y, tx, ty) : Maybe<&2, B.Way>}
      %Equal.sym(Nat, ux, tx, ex) : {B.link_hit(pull_spot(w, B.find(ps, 0n, _, uy)), b, x, y, _, uy) == way_at(ps, b, x, y, tx, ty) : Maybe<&2, B.Way>}
      %Equal.sym(Nat, uy, ty, ey) : {B.link_hit(pull_spot(w, B.find(ps, 0n, tx, _)), b, x, y, tx, _) == way_at(ps, b, x, y, tx, ty) : Maybe<&2, B.Way>}
      link_hit_pull(l, o, r, p, B.find(ps, 0n, tx, ty), b, x, y, tx, ty, i)
    case Inr{none}:
      (+e1, e2) = none
      +w = {B.Bounds{l, o, r, p} : B.Bounds}
      +ux = pull(l, r, tx)
      +uy = pull(o, p, ty)
      %find_pull(w, ps, 0n, ux, uy) : {B.link_hit(_, b, x, y, ux, uy) == way_at(ps, b, x, y, tx, ty) : Maybe<&2, B.Way>}
      %Equal.sym(Maybe<&2, B.Spot>, B.find(ps, 0n, ux, uy), None{}, e1) :
        {B.link_hit(pull_spot(w, _), b, x, y, ux, uy) == way_at(ps, b, x, y, tx, ty) : Maybe<&2, B.Way>}
      %Equal.sym(Maybe<&2, B.Spot>, B.find(ps, 0n, tx, ty), None{}, e2) : {None{} == B.link_hit(_, b, x, y, tx, ty) : Maybe<&2, B.Way>}
      {==}

def way_pull(w: B.Bounds, +ps: +List<B.Tile>, t: B.Tile, +h: M.Yes(E.all_held(ps, inner(w))), +i: M.Yes(E.held(inner(w), t))) ->
    {B.link_way(pull_tiles(w, ps), pull_tile(w, t)) == B.link_way(ps, t) : Maybe<&2, B.Way>}:
  match w:
    case B.Bounds{+l, +o, +r, +p}:
      match t:
        case B.Tile{+b, +x, +y, +rot, +item, to, +links}:
          match to:
            case None{}:
              {==}
            case Some{Game.Link{+tx, +ty}}:
              +w = {B.Bounds{l, o, r, p} : B.Bounds}
              way_pull_go(l, o, r, p, ps, b, x, y, tx, ty, E.held_box(B.Bounds{1n+l, 1n+o, r, p}, b, x, y, rot, item, Some{Game.Link{tx, ty}}, links, i),
                lands(w, ps, 0n, tx, ty, h))

def ways_pull(+w: B.Bounds, qs: +List<B.Tile>, +ps: +List<B.Tile>, +h: M.Yes(E.all_held(ps, inner(w))), +i: M.Yes(E.all_held(qs, inner(w)))) ->
    {ways(pull_tiles(w, qs), pull_tiles(w, ps)) == ways(qs, ps) : +List<Maybe<&2, B.Way>>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +more = ways(pull_tiles(w, r), pull_tiles(w, ps))
      %Equal.sym(Maybe<&2, B.Way>, B.link_way(pull_tiles(w, ps), pull_tile(w, t)), B.link_way(ps, t),
          way_pull(w, ps, t, h, M.left(E.held(inner(w), t), E.all_held(r, inner(w)), i))) :
        {_ <> more == B.link_way(ps, t) <> ways(r, ps) : +List<Maybe<&2, B.Way>>}
      %Equal.sym(+List<Maybe<&2, B.Way>>, more, ways(r, ps), ways_pull(w, r, ps, h, M.right(E.held(inner(w), t), E.all_held(r, inner(w)), i))) :
        {B.link_way(ps, t) <> _ == B.link_way(ps, t) <> ways(r, ps) : +List<Maybe<&2, B.Way>>}
      {==}

def held_sk(w: B.Bounds, t: B.Tile) -> {E.held(w, t) == E.held(w, skel(t)) : Bool}:
  match w:
    case B.Bounds{l, o, r, p}:
      match t:
        case B.Tile{b, x, y, rot, item, to, links}:
          {==}

def all_held_sk(+w: B.Bounds, ts: +List<B.Tile>) -> {E.all_held(ts, w) == E.all_held(skels(ts), w) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %held_sk(w, t) : {E.all_held(t <> r, w) == Bool.and(_, E.all_held(skels(r), w)) : Bool}
      %all_held_sk(w, r) : {E.all_held(t <> r, w) == Bool.and(E.held(w, t), _) : Bool}
      {==}

def wires_pull(+w: B.Bounds, +ps: +List<B.Tile>, +h: M.Yes(E.all_held(ps, inner(w)))) -> {wires(pull_tiles(w, ps)) == wires(ps) : +List<B.Row>}:
  +us = pull_tiles(w, ps)
  +sk = skels(ps)
  +end = wire_in(ps, 0n, sk, B.no_rows(sk))
  +hs = {(%all_held_sk(inner(w), ps) : M.Yes(_)
    h) : M.Yes(E.all_held(sk, inner(w)))}
  %Equal.sym(+List<B.Row>, wires(ps), end, wires_in(ps)) : {wires(us) == _ : +List<B.Row>}
  %Equal.sym(+List<B.Row>, wires(us), wire_in(us, 0n, skels(us), B.no_rows(skels(us))), wires_in(us)) : {_ == end : +List<B.Row>}
  %Equal.sym(+List<B.Tile>, skels(us), sk, skels_pull(w, ps)) : {wire_in(us, 0n, _, B.no_rows(_)) == end : +List<B.Row>}
  wire_pull(w, ps, 0n, sk, B.no_rows(sk), hs)

# ---- What stands around the print stays within four tiles ----
# c: the print's tight box. In the site's coordinates (four more) everything is
# strictly inside this window, the feeding belts and the sinks too.

def window(c: B.Bounds) -> B.Bounds:
  match c:
    case B.Bounds{l, o, r, p}:
      B.Bounds{l, o, 8n+r, 8n+p}

def to_in(+w: B.Bounds, to: Maybe<&2, Game.Link>) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{Game.Link{x, y}}:
      E.in_box(w, x, y)

def no_links(ks: +List<Game.Link>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{k, r}:
      False{}

# Inside, with nothing to pull in.
def snug(+w: B.Bounds, +t: B.Tile) -> Bool:
  match t:
    case B.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      E.held(inner(w), B.Tile{b, x, y, rot, item, to, links}) && (to_in(inner(w), to) && no_links(links))

def all_snug(+w: B.Bounds, ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, r}:
      snug(w, t) && all_snug(w, r)

def snug_cat(+w: B.Bounds, as: +List<B.Tile>, -bs: +List<B.Tile>, +a: M.Yes(all_snug(w, as)), +b: M.Yes(all_snug(w, bs))) ->
    M.Yes(all_snug(w, List.append(&2, B.Tile, as, bs))):
  match as:
    case Nil{}:
      b
    case Con{+t, +r}:
      M.joined(snug(w, t), all_snug(w, List.append(&2, B.Tile, r, bs)), M.left(snug(w, t), all_snug(w, r), a),
        snug_cat(w, r, bs, M.right(snug(w, t), all_snug(w, r), a), b))

def pull_two(-l: Nat, -o: Nat, -r: Nat, -p: Nat, +x: Nat, +y: Nat, s: {pull(l, r, x) == x : Nat} & {pull(o, p, y) == y : Nat}) ->
    {Game.Link{pull(l, r, x), pull(o, p, y)} == Game.Link{x, y} : Game.Link}:
  (+ex, ey) = s
  %Equal.sym(Nat, pull(l, r, x), x, ex) : {Game.Link{_, pull(o, p, y)} == Game.Link{x, y} : Game.Link}
  %Equal.sym(Nat, pull(o, p, y), y, ey) : {Game.Link{x, _} == Game.Link{x, y} : Game.Link}
  {==}

def pull_box(w: B.Bounds, +x: Nat, +y: Nat, +i: M.Yes(E.in_box(inner(w), x, y))) ->
    {pull_link(w, Game.Link{x, y}) == Game.Link{x, y} : Game.Link}:
  match w:
    case B.Bounds{+l, +o, +r, +p}:
      pull_two(l, o, r, p, x, y, lands_in(l, o, r, p, x, y, i))

def pull_to_in(+w: B.Bounds, to: Maybe<&2, Game.Link>, +i: M.Yes(to_in(inner(w), to))) -> {pull_to(w, to) == to : Maybe<&2, Game.Link>}:
  match to:
    case None{}:
      {==}
    case Some{Game.Link{+x, +y}}:
      %Equal.sym(Game.Link, pull_link(w, Game.Link{x, y}), Game.Link{x, y}, pull_box(w, x, y, i)) :
        {Some{_} == Some{Game.Link{x, y}} : Maybe<&2, Game.Link>}
      {==}

def pull_none(+w: B.Bounds, ks: +List<Game.Link>, +i: M.Yes(no_links(ks))) -> {pull_links(w, ks) == ks : +List<Game.Link>}:
  match ks:
    case Nil{}:
      {==}
    case Con{k, r}:
      Empty.absurd({pull_links(w, k <> r) == k <> r : +List<Game.Link>}, M.clash(i))

def snug_stays(+w: B.Bounds, t: B.Tile, +s: M.Yes(snug(w, t))) -> {pull_tile(w, t) == t : B.Tile}:
  match t:
    case B.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      +t = {B.Tile{b, x, y, rot, item, to, links} : B.Tile}
      +s2 = M.right(E.held(inner(w), t), to_in(inner(w), to) && no_links(links), s)
      %Equal.sym(Maybe<&2, Game.Link>, pull_to(w, to), to, pull_to_in(w, to, M.left(to_in(inner(w), to), no_links(links), s2))) :
        {B.Tile{b, x, y, rot, item, _, pull_links(w, links)} == t : B.Tile}
      %Equal.sym(+List<Game.Link>, pull_links(w, links), links, pull_none(w, links, M.right(to_in(inner(w), to), no_links(links), s2))) :
        {B.Tile{b, x, y, rot, item, to, _} == t : B.Tile}
      {==}

def snug_held(+w: B.Bounds, t: B.Tile, +s: M.Yes(snug(w, t))) -> M.Yes(E.held(inner(w), t)):
  match t:
    case B.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      M.left(E.held(inner(w), B.Tile{b, x, y, rot, item, to, links}), to_in(inner(w), to) && no_links(links), s)

def all_stay(+w: B.Bounds, ts: +List<B.Tile>, +s: M.Yes(all_snug(w, ts))) -> {pull_tiles(w, ts) == ts : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(B.Tile, pull_tile(w, t), t, snug_stays(w, t, M.left(snug(w, t), all_snug(w, r), s))) :
        {_ <> pull_tiles(w, r) == t <> r : +List<B.Tile>}
      %Equal.sym(+List<B.Tile>, pull_tiles(w, r), r, all_stay(w, r, M.right(snug(w, t), all_snug(w, r), s))) :
        {t <> _ == t <> r : +List<B.Tile>}
      {==}

def snug_all_held(+w: B.Bounds, ts: +List<B.Tile>, +s: M.Yes(all_snug(w, ts))) -> M.Yes(E.all_held(ts, inner(w))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      M.joined(E.held(inner(w), t), E.all_held(r, inner(w)), snug_held(w, t, M.left(snug(w, t), all_snug(w, r), s)),
        snug_all_held(w, r, M.right(snug(w, t), all_snug(w, r), s)))

# One coordinate, one to seven tiles from the margin.
def add_one(+n: Nat) -> {Nat.add(n, 1n) == 1n+n : Nat}:
  A.add_comm(n, 1n)

def low_side(+k: Nat, +l: Nat, +x: Nat, +a: M.Yes(Nat.is_le(l, x))) -> M.Yes(Nat.is_le(1n+l, 1n+Nat.add(k, x))):
  A.le_trans(l, x, Nat.add(k, x), a, A.le_add_l(k, x))

def high_side(+k: Nat, +r: Nat, +x: Nat, +s: M.Yes(Nat.is_le(k, 6n)), +b: M.Yes(Nat.is_lt(x, r))) ->
    M.Yes(Nat.is_le(Nat.add(1n+Nat.add(k, x), 1n), 8n+r)):
  %Equal.sym(Nat, Nat.add(1n+Nat.add(k, x), 1n), 2n+Nat.add(k, x), add_one(1n+Nat.add(k, x))) : M.Yes(Nat.is_le(_, 8n+r))
  A.add_le_add(k, 6n, x, r, s, A.lt_le(x, r, b))

def beside_in(c: B.Bounds, +i: Nat, +j: Nat, +si: M.Yes(Nat.is_le(i, 6n)), +sj: M.Yes(Nat.is_le(j, 6n)), +b: B.Block, +x: Nat, +y: Nat,
  +rot: Game.Rot, +to: Maybe<&2, Game.Link>, one: {B.size(b) == 1n : Nat}, +in: M.Yes(E.in_box(c, x, y)),
  +t: M.Yes(to_in(inner(window(c)), to))) ->
    M.Yes(snug(window(c), B.Tile{b, 1n+Nat.add(i, x), 1n+Nat.add(j, y), rot, None{}, to, Nil{}})):
  match c:
    case B.Bounds{+l, +o, +r, +p}:
      +u = {1n+Nat.add(i, x) : Nat}
      +v = {1n+Nat.add(j, y) : Nat}
      +in1 = M.left(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), in)
      +in2 = M.right(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), in)
      +ti = to_in(B.Bounds{1n+l, 1n+o, 8n+r, 8n+p}, to)
      %Equal.sym(Nat, B.size(b), 1n, one) : M.Yes(((Nat.is_le(1n+l, u) && Nat.is_le(1n+o, v)) &&
        (Nat.is_le(Nat.add(u, _), 8n+r) && Nat.is_le(Nat.add(v, _), 8n+p))) && (ti && True{}))
      M.joined((Nat.is_le(1n+l, u) && Nat.is_le(1n+o, v)) && (Nat.is_le(Nat.add(u, 1n), 8n+r) && Nat.is_le(Nat.add(v, 1n), 8n+p)),
        ti && True{},
        E.four_and(Nat.is_le(1n+l, u), Nat.is_le(1n+o, v), Nat.is_le(Nat.add(u, 1n), 8n+r), Nat.is_le(Nat.add(v, 1n), 8n+p),
          low_side(i, l, x, M.left(Nat.is_le(l, x), Nat.is_le(o, y), in1)), low_side(j, o, y, M.right(Nat.is_le(l, x), Nat.is_le(o, y), in1)),
          high_side(i, r, x, si, M.left(Nat.is_lt(x, r), Nat.is_lt(y, p), in2)), high_side(j, p, y, sj, M.right(Nat.is_lt(x, r), Nat.is_lt(y, p), in2))),
        M.joined(ti, True{}, t, {==}))

def ahead1_in(d: Game.Rot, +c: B.Bounds, +b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +to: Maybe<&2, Game.Link>,
  one: {B.size(b) == 1n : Nat}, +in: M.Yes(E.in_box(c, x, y)), +t: M.Yes(to_in(inner(window(c)), to))) ->
    M.Yes(snug(window(c), B.outside(b, B.ahead(4n+x, 4n+y, d, 1n), rot, to))):
  match d:
    case Game.East{}:
      beside_in(c, 4n, 3n, {==}, {==}, b, x, y, rot, to, one, in, t)
    case Game.North{}:
      beside_in(c, 3n, 4n, {==}, {==}, b, x, y, rot, to, one, in, t)
    case Game.West{}:
      beside_in(c, 2n, 3n, {==}, {==}, b, x, y, rot, to, one, in, t)
    case Game.South{}:
      beside_in(c, 3n, 2n, {==}, {==}, b, x, y, rot, to, one, in, t)

def ahead2_in(d: Game.Rot, +c: B.Bounds, +b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +to: Maybe<&2, Game.Link>,
  one: {B.size(b) == 1n : Nat}, +in: M.Yes(E.in_box(c, x, y)), +t: M.Yes(to_in(inner(window(c)), to))) ->
    M.Yes(snug(window(c), B.outside(b, B.ahead(4n+x, 4n+y, d, 2n), rot, to))):
  match d:
    case Game.East{}:
      beside_in(c, 5n, 3n, {==}, {==}, b, x, y, rot, to, one, in, t)
    case Game.North{}:
      beside_in(c, 3n, 5n, {==}, {==}, b, x, y, rot, to, one, in, t)
    case Game.West{}:
      beside_in(c, 1n, 3n, {==}, {==}, b, x, y, rot, to, one, in, t)
    case Game.South{}:
      beside_in(c, 3n, 1n, {==}, {==}, b, x, y, rot, to, one, in, t)

def ahead3_in(d: Game.Rot, +c: B.Bounds, +b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +to: Maybe<&2, Game.Link>,
  one: {B.size(b) == 1n : Nat}, +in: M.Yes(E.in_box(c, x, y)), +t: M.Yes(to_in(inner(window(c)), to))) ->
    M.Yes(snug(window(c), B.outside(b, B.ahead(4n+x, 4n+y, d, 3n), rot, to))):
  match d:
    case Game.East{}:
      beside_in(c, 6n, 3n, {==}, {==}, b, x, y, rot, to, one, in, t)
    case Game.North{}:
      beside_in(c, 3n, 6n, {==}, {==}, b, x, y, rot, to, one, in, t)
    case Game.West{}:
      beside_in(c, 0n, 3n, {==}, {==}, b, x, y, rot, to, one, in, t)
    case Game.South{}:
      beside_in(c, 3n, 0n, {==}, {==}, b, x, y, rot, to, one, in, t)

def lead_in(+w: B.Bounds, l: B.Lead) -> Bool:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      snug(w, B.outside(B.Conveyor{}, at, dir, None{}))

def all_leads(+w: B.Bounds, ls: +List<B.Lead>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{l, r}:
      lead_in(w, l) && all_leads(w, r)

def leads_cat(+w: B.Bounds, as: +List<B.Lead>, -bs: +List<B.Lead>, +a: M.Yes(all_leads(w, as)), +b: M.Yes(all_leads(w, bs))) ->
    M.Yes(all_leads(w, List.append(&2, B.Lead, as, bs))):
  match as:
    case Nil{}:
      b
    case Con{+l, +r}:
      M.joined(lead_in(w, l), all_leads(w, List.append(&2, B.Lead, r, bs)), M.left(lead_in(w, l), all_leads(w, r), a),
        leads_cat(w, r, bs, M.right(lead_in(w, l), all_leads(w, r), a), b))

def leads_keep(+w: B.Bounds, yes: Bool, +l: B.Lead, -r: +List<B.Lead>, +a: M.Yes(lead_in(w, l)), +b: M.Yes(all_leads(w, r))) ->
    M.Yes(all_leads(w, B.keep(yes, l, r))):
  match yes:
    case True{}:
      M.joined(lead_in(w, l), all_leads(w, r), a, b)
    case False{}:
      b

def leads_group(+w: B.Bounds, ls: +List<B.Lead>, +item: M.Item, +want: Bool, +a: M.Yes(all_leads(w, ls))) ->
    M.Yes(all_leads(w, B.group(ls, item, want))):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      leads_keep(w, Bool.not(Bool.xor(M.same_item(B.lead_item(l), item), want)), l, B.group(r, item, want),
        M.left(lead_in(w, l), all_leads(w, r), a), leads_group(w, r, item, want, M.right(lead_in(w, l), all_leads(w, r), a)))

def leads_grouped(+w: B.Bounds, +ls: +List<B.Lead>, +a: M.Yes(all_leads(w, ls))) -> M.Yes(all_leads(w, B.grouped(ls))):
  leads_cat(w, B.group(ls, B.first_item(ls), True{}), B.group(ls, B.first_item(ls), False{}), leads_group(w, ls, B.first_item(ls), True{}, a),
    leads_group(w, ls, B.first_item(ls), False{}, a))

def backs_in(+w: B.Bounds, ls: +List<B.Lead>, +a: M.Yes(all_leads(w, ls))) -> M.Yes(all_snug(w, B.backs(ls))):
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, +entry, +at, +dir, +rate}, +r}:
      +one = snug(w, B.outside(B.Conveyor{}, at, dir, None{}))
      M.joined(one, all_snug(w, B.backs(r)), M.left(one, all_leads(w, r), a), backs_in(w, r, M.right(one, all_leads(w, r), a)))

# Every block that stands outside an inlet is one tile large.
def thin(e: B.Entry) -> Bool:
  match e:
    case B.Direct{}:
      True{}
    case B.Pushed{b}:
      Nat.is_eq(B.size(b), 1n)
    case B.Beamed{b}:
      Nat.is_eq(B.size(b), 1n)

def thin_belt(yes: Bool, +b: B.Block, +e: M.Yes(Nat.is_eq(B.size(b), 1n))) -> M.Yes(thin(B.belt_entry(yes, b))):
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def thin_bridge(yes: Bool, +b: B.Block, +e: M.Yes(Nat.is_eq(B.size(b), 1n))) -> M.Yes(thin(B.bridge_entry(yes, b))):
  match yes:
    case True{}:
      e
    case False{}:
      {==}

def thin_of(b: B.Block, +al: Bool, +bare: Bool, +fast: Bool) -> M.Yes(thin(B.entry_of(b, al, bare, fast))):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      thin_belt(al, B.Conveyor{}, {==})
    case B.Titanium{}:
      thin_belt(al, B.Titanium{}, {==})
    case B.Armored{}:
      thin_belt(al, B.Armored{}, {==})
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      thin_bridge(bare, B.Bridge{}, {==})
    case B.Phase{}:
      thin_bridge(bare || fast, B.Phase{}, {==})
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def thin_kind(s: Maybe<&2, B.Spot>, +from: Game.Rot, +rate: Rate.Rate) -> M.Yes(thin(B.entry_kind(s, from, rate))):
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      thin_of(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(rate))

def extra_in(+w: B.Bounds, t: Maybe<&2, B.Tile>) -> Bool:
  match t:
    case None{}:
      True{}
    case Some{+x}:
      snug(w, x)

def led_in(+w: B.Bounds, l: B.Led) -> Bool:
  match l:
    case B.Led{extra, lead, own}:
      extra_in(w, extra) && lead_in(w, lead)

def inlet_led(e: B.Entry, +c: B.Bounds, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate,
  +th: M.Yes(thin(e)), +in: M.Yes(E.in_box(c, x, y)), +me: M.Yes(to_in(inner(window(c)), Some{Game.Link{4n+x, 4n+y}}))) ->
    M.Yes(led_in(window(c), B.led(e, s, k, 4n+x, 4n+y, from, item, rate))):
  match e:
    case B.Direct{}:
      ahead1_in(from, c, B.Conveyor{}, x, y, B.back(from), None{}, {==}, in, {==})
    case B.Pushed{+b}:
      M.joined(snug(window(c), B.outside(b, B.ahead(4n+x, 4n+y, from, 1n), B.back(from), None{})),
        snug(window(c), B.outside(B.Conveyor{}, B.ahead(4n+x, 4n+y, from, 2n), B.back(from), None{})),
        ahead1_in(from, c, b, x, y, B.back(from), None{}, A.eq_of_is_eq(B.size(b), 1n, th), in, {==}),
        ahead2_in(from, c, B.Conveyor{}, x, y, B.back(from), None{}, {==}, in, {==}))
    case B.Beamed{+b}:
      M.joined(snug(window(c), B.outside(b, B.ahead(4n+x, 4n+y, from, 2n), B.back(from), Some{Game.Link{4n+x, 4n+y}})),
        snug(window(c), B.outside(B.Conveyor{}, B.ahead(4n+x, 4n+y, from, 3n), B.back(from), None{})),
        ahead2_in(from, c, b, x, y, B.back(from), Some{Game.Link{4n+x, 4n+y}}, A.eq_of_is_eq(B.size(b), 1n, th), in, me),
        ahead3_in(from, c, B.Conveyor{}, x, y, B.back(from), None{}, {==}, in, {==}))

def leads_ok(+w: B.Bounds, l: B.Leads) -> Bool:
  match l:
    case B.Leads{es, ls, gs}:
      all_snug(w, es) && all_leads(w, ls)

def join_ok(+w: B.Bounds, l: B.Led, -k: Nat, r: B.Leads, +a: M.Yes(led_in(w, l)), +b: M.Yes(leads_ok(w, r))) ->
    M.Yes(leads_ok(w, B.join(l, k, r))):
  match l:
    case B.Led{None{}, +lead, own}:
      match r:
        case B.Leads{+es, +ls, gs}:
          M.joined(all_snug(w, es), lead_in(w, lead) && all_leads(w, ls), M.left(all_snug(w, es), all_leads(w, ls), b),
            M.joined(lead_in(w, lead), all_leads(w, ls), a, M.right(all_snug(w, es), all_leads(w, ls), b)))
    case B.Led{Some{+t}, +lead, own}:
      match r:
        case B.Leads{+es, +ls, gs}:
          M.joined(snug(w, t) && all_snug(w, es), lead_in(w, lead) && all_leads(w, ls),
            M.joined(snug(w, t), all_snug(w, es), M.left(snug(w, t), lead_in(w, lead), a), M.left(all_snug(w, es), all_leads(w, ls), b)),
            M.joined(lead_in(w, lead), all_leads(w, ls), M.right(snug(w, t), lead_in(w, lead), a), M.right(all_snug(w, es), all_leads(w, ls), b)))

# The inlets and outlets stand on tiles of the box.
def ins_in(ins: +List<P.Inlet>, +c: B.Bounds) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{x, y, from, item, rate}, r}:
      E.in_box(c, x, y) && ins_in(r, c)

def outs_in(outs: +List<P.Outlet>, +c: B.Bounds) -> Bool:
  match outs:
    case Nil{}:
      True{}
    case Con{P.Outlet{x, y, dir}, r}:
      E.in_box(c, x, y) && outs_in(r, c)

# The port's own tile, seen from the bridge outside.
def port_here(c: B.Bounds, +x: Nat, +y: Nat, +in: M.Yes(E.in_box(c, x, y))) -> M.Yes(E.in_box(inner(window(c)), 4n+x, 4n+y)):
  match c:
    case B.Bounds{+l, +o, +r, +p}:
      +in1 = M.left(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), in)
      +in2 = M.right(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), in)
      E.four_and(Nat.is_le(1n+l, 4n+x), Nat.is_le(1n+o, 4n+y), Nat.is_lt(4n+x, 8n+r), Nat.is_lt(4n+y, 8n+p),
        low_side(3n, l, x, M.left(Nat.is_le(l, x), Nat.is_le(o, y), in1)), low_side(3n, o, y, M.right(Nat.is_le(l, x), Nat.is_le(o, y), in1)),
        A.lt_le_trans(x, r, 4n+r, M.left(Nat.is_lt(x, r), Nat.is_lt(y, p), in2), A.le_add_l(4n, r)),
        A.lt_le_trans(y, p, 4n+p, M.right(Nat.is_lt(x, r), Nat.is_lt(y, p), in2), A.le_add_l(4n, p)))

def leads_all_in(ins: +List<P.Inlet>, +c: B.Bounds, +ts: +List<B.Tile>, +k: Nat, +in: M.Yes(ins_in(ins, c))) ->
    M.Yes(leads_ok(window(c), B.leads(ins, ts, k))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +l = B.led(B.entry_kind(s, from, rate), s, k, 4n+x, 4n+y, from, item, rate)
      +here = M.left(E.in_box(c, x, y), ins_in(r, c), in)
      join_ok(window(c), l, k, B.leads(r, ts, B.next(l, k)),
        inlet_led(B.entry_kind(s, from, rate), c, s, k, x, y, from, item, rate, thin_kind(s, from, rate), here, port_here(c, x, y, here)),
        leads_all_in(r, c, ts, B.next(l, k), M.right(E.in_box(c, x, y), ins_in(r, c), in)))

def drains_ok(+w: B.Bounds, d: B.Drains) -> Bool:
  match d:
    case B.Drains{es, vs}:
      all_snug(w, es) && all_snug(w, vs)

def drain_ok(yes: Bool, +c: B.Bounds, +x: Nat, +y: Nat, +dir: Game.Rot, d: B.Drains, +in: M.Yes(E.in_box(c, x, y)),
  +b: M.Yes(drains_ok(window(c), d))) -> M.Yes(drains_ok(window(c), B.drain(yes, 4n+x, 4n+y, dir, d))):
  match yes:
    case True{}:
      match d:
        case B.Drains{+es, +vs}:
          +w = window(c)
          +v = B.outside(B.Void{}, B.ahead(4n+x, 4n+y, dir, 1n), dir, None{})
          M.joined(all_snug(w, es), snug(w, v) && all_snug(w, vs), M.left(all_snug(w, es), all_snug(w, vs), b),
            M.joined(snug(w, v), all_snug(w, vs), ahead1_in(dir, c, B.Void{}, x, y, dir, None{}, {==}, in, {==}),
              M.right(all_snug(w, es), all_snug(w, vs), b)))
    case False{}:
      match d:
        case B.Drains{+es, +vs}:
          +w = window(c)
          +u = B.outside(B.Conveyor{}, B.ahead(4n+x, 4n+y, dir, 1n), dir, None{})
          +v = B.outside(B.Void{}, B.ahead(4n+x, 4n+y, dir, 2n), dir, None{})
          M.joined(snug(w, u) && all_snug(w, es), snug(w, v) && all_snug(w, vs),
            M.joined(snug(w, u), all_snug(w, es), ahead1_in(dir, c, B.Conveyor{}, x, y, dir, None{}, {==}, in, {==}),
              M.left(all_snug(w, es), all_snug(w, vs), b)),
            M.joined(snug(w, v), all_snug(w, vs), ahead2_in(dir, c, B.Void{}, x, y, dir, None{}, {==}, in, {==}),
              M.right(all_snug(w, es), all_snug(w, vs), b)))

def drains_all_in(outs: +List<P.Outlet>, +c: B.Bounds, +ts: +List<B.Tile>, +in: M.Yes(outs_in(outs, c))) ->
    M.Yes(drains_ok(window(c), B.drains(outs, ts))):
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      drain_ok(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), dir), c, x, y, dir, B.drains(r, ts), M.left(E.in_box(c, x, y), outs_in(r, c), in),
        drains_all_in(r, c, ts, M.right(E.in_box(c, x, y), outs_in(r, c), in)))

def around_go(+w: B.Bounds, l: B.Leads, d: B.Drains, +a: M.Yes(leads_ok(w, l)), +b: M.Yes(drains_ok(w, d))) ->
    M.Yes(all_snug(w, List.append(&2, B.Tile, B.extra_of(l), List.append(&2, B.Tile, B.drain_extra(d),
      List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(l))), B.voids_of(d)))))):
  match l:
    case B.Leads{+es, +ls, gs}:
      match d:
        case B.Drains{+ds, +vs}:
          +bk = B.backs(B.grouped(ls))
          +c1 = List.append(&2, B.Tile, bk, vs)
          snug_cat(w, es, List.append(&2, B.Tile, ds, c1), M.left(all_snug(w, es), all_leads(w, ls), a),
            snug_cat(w, ds, c1, M.left(all_snug(w, ds), all_snug(w, vs), b),
              snug_cat(w, bk, vs, backs_in(w, B.grouped(ls), leads_grouped(w, ls, M.right(all_snug(w, es), all_leads(w, ls), a))),
                M.right(all_snug(w, ds), all_snug(w, vs), b))))

# Everything around the print is strictly inside the window.
def around_in(+c: B.Bounds, +sk: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +a: M.Yes(ins_in(ins, c)),
  +b: M.Yes(outs_in(outs, c))) -> M.Yes(all_snug(window(c), around(sk, ins, outs))):
  around_go(window(c), leads_in(sk, ins), B.drains(outs, sk), leads_all_in(ins, c, sk, B.tlen(sk), a), drains_all_in(outs, c, sk, b))

def refit_in(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +c: B.Bounds) -> {ins_in(L.refit(ins, rs), c) == ins_in(ins, c) : Bool}:
  match ins rs:
    case Nil{} o:
      {==}
    case Con{P.Inlet{x, y, from, item, rate}, r} Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, rate}, +r} Con{s, +more}:
      %Equal.sym(Bool, ins_in(L.refit(r, more), c), ins_in(r, c), refit_in(r, more, c)) :
        {Bool.and(E.in_box(c, x, y), _) == Bool.and(E.in_box(c, x, y), ins_in(r, c)) : Bool}
      {==}

def one_of(-A: Type, -C: Type, p: A & C) -> A:
  (a, c) = p
  a

def inlets_in_box(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +ok: M.Yes(B.inlets_ok(ins, ts, B.bounds(ts)))) -> M.Yes(ins_in(ins, B.bounds(ts))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +c = B.bounds(ts)
      +one = B.inlet_at(B.find(ts, 0n, x, y), c, x, y, from, item, rate)
      +spot = {one_of(M.Yes(E.some_spot(B.find(ts, 0n, x, y))), M.Yes(B.is_input(item)),
        E.inlet_facts(B.find(ts, 0n, x, y), c, x, y, from, item, rate, M.left(one, B.inlets_ok(r, ts, c), ok))) :
          M.Yes(E.some_spot(B.find(ts, 0n, x, y)))}
      M.joined(E.in_box(c, x, y), ins_in(r, c), E.found_box(ts, 0n, x, y, c, E.in_bounds(ts), spot),
        inlets_in_box(r, ts, M.right(one, B.inlets_ok(r, ts, c), ok)))

def outlets_in_box(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +ok: M.Yes(B.outlets_ok(outs, ts, B.bounds(ts)))) -> M.Yes(outs_in(outs, B.bounds(ts))):
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      +c = B.bounds(ts)
      +one = B.outlet_at(B.find(ts, 0n, x, y), c, x, y, dir)
      M.joined(E.in_box(c, x, y), outs_in(r, c), E.found_box(ts, 0n, x, y, c, E.in_bounds(ts),
          E.outlet_spot(B.find(ts, 0n, x, y), c, x, y, dir, M.left(one, B.outlets_ok(r, ts, c), ok))),
        outlets_in_box(r, ts, M.right(one, B.outlets_ok(r, ts, c), ok)))

# ---- A print with its targets and links pulled in ----

def pull_link4(+l: Nat, +o: Nat, +r: Nat, +p: Nat, k: Game.Link) ->
    {B.shift_link(pull_link(B.Bounds{l, o, r, p}, k)) == pull_link(B.Bounds{4n+l, 4n+o, 4n+r, 4n+p}, B.shift_link(k)) : Game.Link}:
  match k:
    case Game.Link{+x, +y}:
      %pull4(l, r, x) : {Game.Link{4n+pull(l, r, x), 4n+pull(o, p, y)} == Game.Link{_, pull(4n+o, 4n+p, 4n+y)} : Game.Link}
      %pull4(o, p, y) : {Game.Link{4n+pull(l, r, x), 4n+pull(o, p, y)} == Game.Link{4n+pull(l, r, x), _} : Game.Link}
      {==}

def pull_links4(+l: Nat, +o: Nat, +r: Nat, +p: Nat, ks: +List<Game.Link>) ->
    {B.shift_links(pull_links(B.Bounds{l, o, r, p}, ks)) == pull_links(B.Bounds{4n+l, 4n+o, 4n+r, 4n+p}, B.shift_links(ks)) : +List<Game.Link>}:
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +rest}:
      +was = B.shift_links(pull_links(B.Bounds{l, o, r, p}, k <> rest))
      %pull_link4(l, o, r, p, k) : {was == _ <> pull_links(B.Bounds{4n+l, 4n+o, 4n+r, 4n+p}, B.shift_links(rest)) : +List<Game.Link>}
      %pull_links4(l, o, r, p, rest) : {was == B.shift_link(pull_link(B.Bounds{l, o, r, p}, k)) <> _ : +List<Game.Link>}
      {==}

def pull_to4(+l: Nat, +o: Nat, +r: Nat, +p: Nat, to: Maybe<&2, Game.Link>) ->
    {B.shift_to(pull_to(B.Bounds{l, o, r, p}, to)) == pull_to(B.Bounds{4n+l, 4n+o, 4n+r, 4n+p}, B.shift_to(to)) : Maybe<&2, Game.Link>}:
  match to:
    case None{}:
      {==}
    case Some{+k}:
      %pull_link4(l, o, r, p, k) : {Some{B.shift_link(pull_link(B.Bounds{l, o, r, p}, k))} == Some{_} : Maybe<&2, Game.Link>}
      {==}

def pull_tiles4(+l: Nat, +o: Nat, +r: Nat, +p: Nat, ts: +List<B.Tile>) ->
    {B.shift(pull_tiles(B.Bounds{l, o, r, p}, ts)) == pull_tiles(B.Bounds{4n+l, 4n+o, 4n+r, 4n+p}, B.shift(ts)) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +item, +to, +links}, +rest}:
      +v = {B.Bounds{l, o, r, p} : B.Bounds}
      +w = {B.Bounds{4n+l, 4n+o, 4n+r, 4n+p} : B.Bounds}
      +was = B.shift(pull_tiles(v, B.Tile{b, x, y, rot, item, to, links} <> rest))
      +more = pull_tiles(w, B.shift(rest))
      %pull_to4(l, o, r, p, to) : {was == B.Tile{b, 4n+x, 4n+y, rot, item, _, pull_links(w, B.shift_links(links))} <> more : +List<B.Tile>}
      %pull_links4(l, o, r, p, links) : {was == B.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(pull_to(v, to)), _} <> more : +List<B.Tile>}
      %pull_tiles4(l, o, r, p, rest) :
        {was == B.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(pull_to(v, to)), B.shift_links(pull_links(v, links))} <> _ : +List<B.Tile>}
      {==}

def pull_cat(+w: B.Bounds, as: +List<B.Tile>, +bs: +List<B.Tile>) ->
    {pull_tiles(w, List.append(&2, B.Tile, as, bs)) == List.append(&2, B.Tile, pull_tiles(w, as), pull_tiles(w, bs)) : +List<B.Tile>}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      %pull_cat(w, r, bs) : {pull_tile(w, a) <> pull_tiles(w, List.append(&2, B.Tile, r, bs)) == pull_tile(w, a) <> _ : +List<B.Tile>}
      {==}

def held_cat(+w: B.Bounds, as: +List<B.Tile>, -bs: +List<B.Tile>, +a: M.Yes(E.all_held(as, w)), +b: M.Yes(E.all_held(bs, w))) ->
    M.Yes(E.all_held(List.append(&2, B.Tile, as, bs), w)):
  match as:
    case Nil{}:
      b
    case Con{+t, +r}:
      M.joined(E.held(w, t), E.all_held(List.append(&2, B.Tile, r, bs), w), M.left(E.held(w, t), E.all_held(r, w), a),
        held_cat(w, r, bs, M.right(E.held(w, t), E.all_held(r, w), a), b))

def far_side(+s: Nat, +r: Nat, +x: Nat, +a: M.Yes(Nat.is_le(Nat.add(x, s), r))) -> M.Yes(Nat.is_le(Nat.add(4n+x, s), 8n+r)):
  A.le_trans(Nat.add(x, s), r, 4n+r, a, A.le_add_l(4n, r))

# The print's own tiles, in the site's coordinates.
def shift_held(ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +p: Nat, +h: M.Yes(E.all_held(ts, B.Bounds{l, o, r, p}))) ->
    M.Yes(E.all_held(B.shift(ts), inner(window(B.Bounds{l, o, r, p})))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +item, +to, +links}, +rest}:
      +t = {B.Tile{b, x, y, rot, item, to, links} : B.Tile}
      +s = B.size(b)
      +c = {B.Bounds{l, o, r, p} : B.Bounds}
      +e = M.left(E.held(c, t), E.all_held(rest, c), h)
      +e1 = M.left(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_le(Nat.add(x, s), r) && Nat.is_le(Nat.add(y, s), p), e)
      +e2 = M.right(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_le(Nat.add(x, s), r) && Nat.is_le(Nat.add(y, s), p), e)
      M.joined((Nat.is_le(1n+l, 4n+x) && Nat.is_le(1n+o, 4n+y)) && (Nat.is_le(Nat.add(4n+x, s), 8n+r) && Nat.is_le(Nat.add(4n+y, s), 8n+p)),
        E.all_held(B.shift(rest), inner(window(c))),
        E.four_and(Nat.is_le(1n+l, 4n+x), Nat.is_le(1n+o, 4n+y), Nat.is_le(Nat.add(4n+x, s), 8n+r), Nat.is_le(Nat.add(4n+y, s), 8n+p),
          low_side(3n, l, x, M.left(Nat.is_le(l, x), Nat.is_le(o, y), e1)), low_side(3n, o, y, M.right(Nat.is_le(l, x), Nat.is_le(o, y), e1)),
          far_side(s, r, x, M.left(Nat.is_le(Nat.add(x, s), r), Nat.is_le(Nat.add(y, s), p), e2)),
          far_side(s, p, y, M.right(Nat.is_le(Nat.add(x, s), r), Nat.is_le(Nat.add(y, s), p), e2))),
        shift_held(rest, l, o, r, p, M.right(E.held(c, t), E.all_held(rest, c), h)))

def Alike(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Type:
  {ways(standing(us, ins, outs), standing(us, ins, outs)) == ways(standing(vs, ins, outs), standing(vs, ins, outs)) : +List<Maybe<&2, B.Way>>} &
    {wires(standing(us, ins, outs)) == wires(standing(vs, ins, outs)) : +List<B.Row>}

def stand_pull(+l: Nat, +o: Nat, +r: Nat, +p: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +s: M.Yes(all_snug(B.Bounds{4n+l, 4n+o, 8n+r, 8n+p}, around(skels(B.shift(us)), ins, outs)))) ->
    {pull_tiles(B.Bounds{4n+l, 4n+o, 8n+r, 8n+p}, standing(us, ins, outs)) ==
      standing(pull_tiles(B.Bounds{l, o, 4n+r, 4n+p}, us), ins, outs) : +List<B.Tile>}:
  +w = {B.Bounds{4n+l, 4n+o, 8n+r, 8n+p} : B.Bounds}
  +ts = B.shift(us)
  +ar = around(skels(ts), ins, outs)
  +was = pull_tiles(w, standing(us, ins, outs))
  %Equal.sym(+List<B.Tile>, B.shift(pull_tiles(B.Bounds{l, o, 4n+r, 4n+p}, us)), pull_tiles(w, ts), pull_tiles4(l, o, 4n+r, 4n+p, us)) :
    {was == List.append(&2, B.Tile, _, around(skels(_), ins, outs)) : +List<B.Tile>}
  %Equal.sym(+List<B.Tile>, skels(pull_tiles(w, ts)), skels(ts), skels_pull(w, ts)) :
    {was == List.append(&2, B.Tile, pull_tiles(w, ts), around(_, ins, outs)) : +List<B.Tile>}
  %all_stay(w, ar, s) : {was == List.append(&2, B.Tile, pull_tiles(w, ts), _) : +List<B.Tile>}
  pull_cat(w, ts, ar)

def pull_alike(+l: Nat, +o: Nat, +r: Nat, +p: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +h: M.Yes(E.all_held(us, B.Bounds{4n+l, 4n+o, r, p})), +a: M.Yes(ins_in(ins, B.Bounds{4n+l, 4n+o, r, p})),
  +b: M.Yes(outs_in(outs, B.Bounds{4n+l, 4n+o, r, p}))) -> Alike(us, pull_tiles(B.Bounds{l, o, 4n+r, 4n+p}, us), ins, outs):
  +w = {B.Bounds{4n+l, 4n+o, 8n+r, 8n+p} : B.Bounds}
  +c = {B.Bounds{4n+l, 4n+o, r, p} : B.Bounds}
  +ts = B.shift(us)
  +ar = around(skels(ts), ins, outs)
  +ps = standing(us, ins, outs)
  +s = {around_in(c, skels(ts), ins, outs, a, b) : M.Yes(all_snug(w, ar))}
  +in = {held_cat(inner(w), ts, ar, shift_held(us, 4n+l, 4n+o, r, p, h), snug_all_held(w, ar, s)) : M.Yes(E.all_held(ps, inner(w)))}
  %stand_pull(l, o, r, p, us, ins, outs, s) : {ways(ps, ps) == ways(_, _) : +List<Maybe<&2, B.Way>>} & {wires(ps) == wires(_) : +List<B.Row>}
  (Equal.sym(+List<Maybe<&2, B.Way>>, ways(pull_tiles(w, ps), pull_tiles(w, ps)), ways(ps, ps), ways_pull(w, ps, ps, in, in)),
   Equal.sym(+List<B.Row>, wires(pull_tiles(w, ps)), wires(ps), wires_pull(w, ps, in)))

# Pulling the targets and links into the four tiles around the print changes
# nothing. The print's box starts at 4+l, 4+o and ends at r, p.
def same_pulled(+w: Nat, +h: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>,
  +l: Nat, +o: Nat, +r: Nat, +p: Nat, +held: M.Yes(E.all_held(us, B.Bounds{4n+l, 4n+o, r, p})),
  +a: M.Yes(ins_in(ins, B.Bounds{4n+l, 4n+o, r, p})), +b: M.Yes(outs_in(outs, B.Bounds{4n+l, 4n+o, r, p}))) ->
    Same(mk(w, h, us, ins, outs, gs), mk(w, h, pull_tiles(B.Bounds{l, o, 4n+r, 4n+p}, us), ins, outs, gs)):
  +vs = pull_tiles(B.Bounds{l, o, 4n+r, 4n+p}, us)
  +c = {B.Bounds{4n+l, 4n+o, r, p} : B.Bounds}
  same_twin(w, h, us, vs, ins, outs, gs, Equal.sym(+List<B.Tile>, skels(vs), skels(us), skels_pull(B.Bounds{l, o, 4n+r, 4n+p}, us)),
    +rs => pull_alike(l, o, r, p, us, L.refit(ins, rs), outs, held,
      (%Equal.sym(Bool, ins_in(L.refit(ins, rs), c), ins_in(ins, c), refit_in(ins, rs, c)) : M.Yes(_)
        a), b))

# ---- Short link lists ----
#
# A node's links act one after the other on the wires. A link list that comes
# back to an earlier state has a loop that can be cut out, so a list never needs
# more links than there are states. What stands outside an inlet depends on
# whether its rate is above 11 a second, so there are several sites to serve
# with one list: a state holds the wires of all of them.

def dec_head(-A: Data, d: A, xs: +List<A>) -> A:
  match xs:
    case Nil{}:
      d
    case Con{h, t}:
      h

def dec_tail(-A: Data, xs: +List<A>) -> +List<A>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      t

def is_empty(-A: Data, xs: +List<A>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{h, t}:
      False{}

def dec_cons(-A: Data, +a: A, +b: A, +r: +List<A>, +s: +List<A>, x: {a == b : A} | ({a == b : A} -> Empty),
  y: {r == s : +List<A>} | ({r == s : +List<A>} -> Empty)) -> {a <> r == b <> s : +List<A>} | ({a <> r == b <> s : +List<A>} -> Empty):
  match x y:
    case Inl{+e} Inl{+f}:
      Inl{%e : {a <> r == _ <> s : +List<A>}
        %f : {a <> r == a <> _ : +List<A>}
        {==}}
    case Inr{no} o:
      Inr{e => no(Equal.cong(+List<A>, A, l => dec_head(A, a, l), a <> r, b <> s, e))}
    case Inl{e} Inr{no}:
      Inr{e => no(Equal.cong(+List<A>, +List<A>, l => dec_tail(A, l), a <> r, b <> s, e))}

def dec_list(~A: Data, ~dec: @+a:A -> @+b:A -> {a == b : A} | ({a == b : A} -> Empty), xs: +List<A>, ys: +List<A>) ->
    {xs == ys : +List<A>} | ({xs == ys : +List<A>} -> Empty):
  match xs ys:
    case Nil{} Nil{}:
      Inl{{==}}
    case Nil{} Con{+b, +s}:
      Inr{e => M.clash(Equal.sym(Bool, True{}, False{}, Equal.cong(+List<A>, Bool, l => is_empty(A, l), Nil{}, b <> s, e)))}
    case Con{+a, +r} Nil{}:
      Inr{e => M.clash(Equal.cong(+List<A>, Bool, l => is_empty(A, l), a <> r, Nil{}, e))}
    case Con{+a, +r} Con{+b, +s}:
      dec_cons(A, a, b, r, s, dec(a, b), dec_list(~A, ~dec, r, s))

def row_list(r: B.Row) -> +List<Nat>:
  match r:
    case B.Row{xs}:
      xs

def dec_row_go(+xs: +List<Nat>, +ys: +List<Nat>, o: {xs == ys : +List<Nat>} | ({xs == ys : +List<Nat>} -> Empty)) ->
    {B.Row{xs} == B.Row{ys} : B.Row} | ({B.Row{xs} == B.Row{ys} : B.Row} -> Empty):
  match o:
    case Inl{e}:
      Inl{Equal.cong(+List<Nat>, B.Row, l => B.Row{l}, xs, ys, e)}
    case Inr{no}:
      Inr{e => no(Equal.cong(B.Row, +List<Nat>, r => row_list(r), B.Row{xs}, B.Row{ys}, e))}

def dec_row(+a: B.Row, +b: B.Row) -> {a == b : B.Row} | ({a == b : B.Row} -> Empty):
  match a b:
    case B.Row{+xs} B.Row{+ys}:
      dec_row_go(xs, ys, dec_list(~Nat, ~(+x => +y => A.dec_eq(x, y)), xs, ys))

def dec_rows(+a: +List<B.Row>, +b: +List<B.Row>) -> {a == b : +List<B.Row>} | ({a == b : +List<B.Row>} -> Empty):
  dec_list(~B.Row, ~(+x => +y => dec_row(x, y)), a, b)

def State() -> Data:
  +List<+List<B.Row>>

def dec_state(+a: State(), +b: State()) -> {a == b : State()} | ({a == b : State()} -> Empty):
  dec_list(~(+List<B.Row>), ~(+x => +y => dec_rows(x, y)), a, b)

def in_or_off_go(-A: Data, -x: A, -h: A, -t: +List<A>, o: {x == h : A} | ({x == h : A} -> Empty), r: F.In(A, x, t) | E.Off(A, x, t)) ->
    F.In(A, x, h <> t) | E.Off(A, x, h <> t):
  match o r:
    case Inl{e} s:
      Inl{Inl{Equal.sym(A, x, h, e)}}
    case Inr{no} Inl{m}:
      Inl{Inr{m}}
    case Inr{no} Inr{off}:
      Inr{(no, off)}

def in_or_off(+x: State(), xs: +List<State()>) -> F.In(State(), x, xs) | E.Off(State(), x, xs):
  match xs:
    case Nil{}:
      Inr{Unit{}}
    case Con{+h, t}:
      in_or_off_go(State(), x, h, t, dec_state(x, h), in_or_off(x, t))

# One link of node a on every site; pa is the node.
def step_all(+k: Game.Link, sks: +List<+List<B.Tile>>, s: State(), +a: Nat, +pa: B.Tile) -> State():
  match k:
    case Game.Link{+x, +y}:
      match sks s:
        case Con{sk, more} Con{rs, rest}:
          B.relink(B.find(sk, 0n, x, y), rs, a, pa, x, y) <> step_all(Game.Link{x, y}, more, rest, a, pa)
        case _ _:
          Nil{}

# The links in the print's coordinates.
def ends(ks: +List<Game.Link>, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile) -> State():
  match ks:
    case Nil{}:
      s
    case Con{k, r}:
      ends(r, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa)

def path(ks: +List<Game.Link>, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile) -> +List<State()>:
  match ks:
    case Nil{}:
      [s]
    case Con{k, r}:
      s <> path(r, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa)

# A list without a loop from s to end.
def Trim(+sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile, +end: State(), +X: Nat, +Y: Nat) -> Type:
  &ks:+List<Game.Link> -> {ends(ks, sks, s, a, pa) == end : State()} & M.Yes(E.all_near(ks, X, Y)) & E.Distinct(State(), path(ks, sks, s, a, pa))

def cut(ks: +List<Game.Link>, +sks: +List<+List<B.Tile>>, +c: State(), +s: State(), +a: Nat, +pa: B.Tile, +X: Nat, +Y: Nat,
  m: F.In(State(), s, path(ks, sks, c, a, pa)), d: E.Distinct(State(), path(ks, sks, c, a, pa)), +near: M.Yes(E.all_near(ks, X, Y))) ->
    Trim(sks, s, a, pa, ends(ks, sks, c, a, pa), X, Y):
  match ks:
    case Nil{}:
      match m:
        case Inl{+e}:
          %Equal.sym(State(), c, s, e) : Trim(sks, s, a, pa, _, X, Y)
          (Nil{}, {==}, {==}, (Unit{}, Unit{}))
        case Inr{no}:
          Empty.absurd(Trim(sks, s, a, pa, c, X, Y), no)
    case Con{+k, +r}:
      match m:
        case Inl{+e}:
          %e : Trim(sks, _, a, pa, ends(k <> r, sks, c, a, pa), X, Y)
          (k <> r, {==}, near, d)
        case Inr{m2}:
          (off, d2) = d
          cut(r, sks, step_all(B.shift_link(k), sks, c, a, pa), s, a, pa, X, Y, m2, d2, M.right(E.near(k, X, Y), E.all_near(r, X, Y), near))

def trim_put(+k: Game.Link, +ks: +List<Game.Link>, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile, +X: Nat, +Y: Nat,
  +end: State(), +e: {ends(ks, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa) == end : State()}, +near: M.Yes(E.all_near(ks, X, Y)),
  +one: M.Yes(E.near(k, X, Y)), d: E.Distinct(State(), path(ks, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa)),
  o: F.In(State(), s, path(ks, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa)) |
    E.Off(State(), s, path(ks, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa))) -> Trim(sks, s, a, pa, end, X, Y):
  match o:
    case Inl{m}:
      %e : Trim(sks, s, a, pa, _, X, Y)
      cut(ks, sks, step_all(B.shift_link(k), sks, s, a, pa), s, a, pa, X, Y, m, d, near)
    case Inr{off}:
      (k <> ks, e, M.joined(E.near(k, X, Y), E.all_near(ks, X, Y), one, near), (off, d))

def trim_step(+k: Game.Link, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile, +X: Nat, +Y: Nat, +end: State(),
  +one: M.Yes(E.near(k, X, Y)), t: Trim(sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa, end, X, Y)) -> Trim(sks, s, a, pa, end, X, Y):
  (+ks, +e, +near, d) = t
  trim_put(k, ks, sks, s, a, pa, X, Y, end, e, near, one, d, in_or_off(s, path(ks, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa)))

def trim(ks: +List<Game.Link>, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile, +X: Nat, +Y: Nat, +near: M.Yes(E.all_near(ks, X, Y))) ->
    Trim(sks, s, a, pa, ends(ks, sks, s, a, pa), X, Y):
  match ks:
    case Nil{}:
      (Nil{}, {==}, {==}, (Unit{}, Unit{}))
    case Con{+k, +r}:
      +s1 = step_all(B.shift_link(k), sks, s, a, pa)
      trim_step(k, sks, s, a, pa, X, Y, ends(r, sks, s1, a, pa), M.left(E.near(k, X, Y), E.all_near(r, X, Y), near),
        trim(r, sks, s1, a, pa, X, Y, M.right(E.near(k, X, Y), E.all_near(r, X, Y), near)))

def path_long(ks: +List<Game.Link>, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile) ->
    {List.length(&2, State(), path(ks, sks, s, a, pa)) == 1n+List.length(&2, Game.Link, ks) : Nat}:
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      A.succ_cong(List.length(&2, State(), path(r, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa)), 1n+List.length(&2, Game.Link, r),
        path_long(r, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa))

# ---- The states are finitely many ----
# m: how many blocks the site has. A row names blocks of the site, none twice.

def row_ok(+m: Nat, xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, +r}:
      (Nat.is_lt(x, m) && Bool.not(B.has_nat(r, x))) && row_ok(m, r)


def rows_ok(+m: Nat, rs: +List<B.Row>) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{B.Row{xs}, r}:
      row_ok(m, xs) && rows_ok(m, r)

def rows_len(rs: +List<B.Row>) -> Nat:
  List.length(&2, B.Row, rs)

def get_ok(+m: Nat, rs: +List<B.Row>, i: Nat, +e: M.Yes(rows_ok(m, rs))) -> M.Yes(row_ok(m, B.row_at(rs, i))):
  match rs:
    case Nil{}:
      match i:
        case 0n:
          {==}
        case 1n+j:
          {==}
    case Con{B.Row{+xs}, +r}:
      match i:
        case 0n:
          M.left(row_ok(m, xs), rows_ok(m, r), e)
        case 1n+j:
          get_ok(m, r, j, M.right(row_ok(m, xs), rows_ok(m, r), e))

def set_ok(+m: Nat, rs: +List<B.Row>, i: Nat, +xs: +List<Nat>, +e: M.Yes(rows_ok(m, rs)), +x: M.Yes(row_ok(m, xs))) ->
    M.Yes(rows_ok(m, B.set_row(rs, i, xs))):
  match rs:
    case Nil{}:
      match i:
        case 0n:
          {==}
        case 1n+j:
          {==}
    case Con{B.Row{+ys}, +r}:
      match i:
        case 0n:
          M.joined(row_ok(m, xs), rows_ok(m, r), x, M.right(row_ok(m, ys), rows_ok(m, r), e))
        case 1n++j:
          M.joined(row_ok(m, ys), rows_ok(m, B.set_row(r, j, xs)), M.left(row_ok(m, ys), rows_ok(m, r), e),
            set_ok(m, r, j, xs, M.right(row_ok(m, ys), rows_ok(m, r), e), x))

def set_len(rs: +List<B.Row>, i: Nat, +xs: +List<Nat>) -> {rows_len(B.set_row(rs, i, xs)) == rows_len(rs) : Nat}:
  match rs:
    case Nil{}:
      match i:
        case 0n:
          {==}
        case 1n+j:
          {==}
    case Con{B.Row{+ys}, +r}:
      match i:
        case 0n:
          {==}
        case 1n++j:
          A.succ_cong(rows_len(B.set_row(r, j, xs)), rows_len(r), set_len(r, j, xs))

def off_of(b: Bool, e: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(e))
    case False{}:
      {==}

def new_here(+a: Bool, -b: Bool, x: M.Yes(Bool.not(a)), y: M.Yes(Bool.not(b))) -> M.Yes(Bool.not(a || b)):
  %Equal.sym(Bool, a, False{}, off_of(a, x)) : M.Yes(Bool.not(_ || b))
  y

def without_new_go(yes: Bool, +y: Nat, +rest: +List<Nat>, +x: Nat, +h: M.Yes(Bool.not(Nat.is_eq(y, x))),
  +t: M.Yes(Bool.not(B.has_nat(rest, x)))) -> M.Yes(Bool.not(B.has_nat(B.drop_if(yes, y, rest), x))):
  match yes:
    case True{}:
      t
    case False{}:
      new_here(Nat.is_eq(y, x), B.has_nat(rest, x), h, t)

def without_new(xs: +List<Nat>, +b: Nat, +x: Nat, +e: M.Yes(Bool.not(B.has_nat(xs, x)))) ->
    M.Yes(Bool.not(B.has_nat(B.without(xs, b), x))):
  match xs:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      without_new_go(Nat.is_eq(y, b), y, B.without(r, b), x, E.nor_left(Nat.is_eq(y, x), B.has_nat(r, x), e),
        without_new(r, b, x, E.nor_right(Nat.is_eq(y, x), B.has_nat(r, x), e)))

def without_ok_go(yes: Bool, +m: Nat, +y: Nat, +rest: +List<Nat>, +h: M.Yes(Nat.is_lt(y, m) && Bool.not(B.has_nat(rest, y))),
  +t: M.Yes(row_ok(m, rest))) -> M.Yes(row_ok(m, B.drop_if(yes, y, rest))):
  match yes:
    case True{}:
      t
    case False{}:
      M.joined(Nat.is_lt(y, m) && Bool.not(B.has_nat(rest, y)), row_ok(m, rest), h, t)

def without_ok(+m: Nat, xs: +List<Nat>, +b: Nat, +e: M.Yes(row_ok(m, xs))) -> M.Yes(row_ok(m, B.without(xs, b))):
  match xs:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      +one = {M.left(Nat.is_lt(y, m) && Bool.not(B.has_nat(r, y)), row_ok(m, r), e) : M.Yes(Nat.is_lt(y, m) && Bool.not(B.has_nat(r, y)))}
      without_ok_go(Nat.is_eq(y, b), m, y, B.without(r, b),
        M.joined(Nat.is_lt(y, m), Bool.not(B.has_nat(B.without(r, b), y)), M.left(Nat.is_lt(y, m), Bool.not(B.has_nat(r, y)), one),
          without_new(r, b, y, M.right(Nat.is_lt(y, m), Bool.not(B.has_nat(r, y)), one))),
        without_ok(m, r, b, M.right(Nat.is_lt(y, m) && Bool.not(B.has_nat(r, y)), row_ok(m, r), e)))

def eq_turn_go(+a: Nat, +b: Nat, c: Bool, +ec: {Nat.is_eq(b, a) == c : Bool}, +no: M.Yes(Bool.not(Nat.is_eq(a, b)))) -> M.Yes(Bool.not(c)):
  match c:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.Yes(Bool.not(True{})), E.not_both(Nat.is_eq(a, b), no,
        (%A.eq_of_is_eq(b, a, ec) : M.Yes(Nat.is_eq(_, b))
         A.is_eq_refl(b))))

def eq_turn(+a: Nat, +b: Nat, +no: M.Yes(Bool.not(Nat.is_eq(a, b)))) -> M.Yes(Bool.not(Nat.is_eq(b, a))):
  eq_turn_go(a, b, Nat.is_eq(b, a), {==}, no)

def add_has(xs: +List<Nat>, +b: Nat, +x: Nat, +e: M.Yes(Bool.not(B.has_nat(xs, x))), +ne: M.Yes(Bool.not(Nat.is_eq(b, x)))) ->
    M.Yes(Bool.not(B.has_nat(List.append(&2, Nat, xs, [b]), x))):
  match xs:
    case Nil{}:
      new_here(Nat.is_eq(b, x), False{}, ne, {==})
    case Con{+y, +r}:
      new_here(Nat.is_eq(y, x), B.has_nat(List.append(&2, Nat, r, [b]), x), E.nor_left(Nat.is_eq(y, x), B.has_nat(r, x), e),
        add_has(r, b, x, E.nor_right(Nat.is_eq(y, x), B.has_nat(r, x), e), ne))

def add_ok(+m: Nat, xs: +List<Nat>, +b: Nat, +lt: M.Yes(Nat.is_lt(b, m)), +e: M.Yes(row_ok(m, xs)), +no: M.Yes(Bool.not(B.has_nat(xs, b)))) ->
    M.Yes(row_ok(m, List.append(&2, Nat, xs, [b]))):
  match xs:
    case Nil{}:
      M.joined(Nat.is_lt(b, m) && True{}, True{}, M.joined(Nat.is_lt(b, m), True{}, lt, {==}), {==})
    case Con{+y, +r}:
      +one = {M.left(Nat.is_lt(y, m) && Bool.not(B.has_nat(r, y)), row_ok(m, r), e) : M.Yes(Nat.is_lt(y, m) && Bool.not(B.has_nat(r, y)))}
      M.joined(Nat.is_lt(y, m) && Bool.not(B.has_nat(List.append(&2, Nat, r, [b]), y)), row_ok(m, List.append(&2, Nat, r, [b])),
        M.joined(Nat.is_lt(y, m), Bool.not(B.has_nat(List.append(&2, Nat, r, [b]), y)), M.left(Nat.is_lt(y, m), Bool.not(B.has_nat(r, y)), one),
          add_has(r, b, y, M.right(Nat.is_lt(y, m), Bool.not(B.has_nat(r, y)), one), eq_turn(y, b, E.nor_left(Nat.is_eq(y, b), B.has_nat(r, b), no)))),
        add_ok(m, r, b, lt, M.right(Nat.is_lt(y, m) && Bool.not(B.has_nat(r, y)), row_ok(m, r), e), E.nor_right(Nat.is_eq(y, b), B.has_nat(r, b), no)))

def with_ok_go(+m: Nat, +xs: +List<Nat>, +b: Nat, c: Bool, +ec: {B.has_nat(xs, b) == c : Bool}, +lt: M.Yes(Nat.is_lt(b, m)), +e: M.Yes(row_ok(m, xs))) ->
    M.Yes(row_ok(m, B.add_new(c, xs, b))):
  match c:
    case True{}:
      e
    case False{}:
      add_ok(m, xs, b, lt, e, (%Equal.sym(Bool, B.has_nat(xs, b), False{}, ec) : M.Yes(Bool.not(_))
        {==}))

def with_ok(+m: Nat, +xs: +List<Nat>, +b: Nat, +lt: M.Yes(Nat.is_lt(b, m)), +e: M.Yes(row_ok(m, xs))) -> M.Yes(row_ok(m, B.with(xs, b))):
  with_ok_go(m, xs, b, B.has_nat(xs, b), {==}, lt, e)

# n: how many rows there are.
def table_ok(+m: Nat, +n: Nat, +rs: +List<B.Row>) -> Bool:
  Nat.is_le(rows_len(rs), n) && rows_ok(m, rs)

def table_set(+m: Nat, +n: Nat, +rs: +List<B.Row>, +i: Nat, +xs: +List<Nat>, +e: M.Yes(table_ok(m, n, rs)), +x: M.Yes(row_ok(m, xs))) ->
    M.Yes(table_ok(m, n, B.set_row(rs, i, xs))):
  M.joined(Nat.is_le(rows_len(B.set_row(rs, i, xs)), n), rows_ok(m, B.set_row(rs, i, xs)),
    (%Equal.sym(Nat, rows_len(B.set_row(rs, i, xs)), rows_len(rs), set_len(rs, i, xs)) : M.Yes(Nat.is_le(_, n))
     M.left(Nat.is_le(rows_len(rs), n), rows_ok(m, rs), e)),
    set_ok(m, rs, i, xs, M.right(Nat.is_le(rows_len(rs), n), rows_ok(m, rs), e), x))

def unlink_one_ok(+m: Nat, +n: Nat, +rs: +List<B.Row>, +a: Nat, +b: Nat, +e: M.Yes(table_ok(m, n, rs))) ->
    M.Yes(table_ok(m, n, B.unlink_one(rs, a, b))):
  table_set(m, n, rs, a, B.without(B.row_at(rs, a), b), e,
    without_ok(m, B.row_at(rs, a), b, get_ok(m, rs, a, M.right(Nat.is_le(rows_len(rs), n), rows_ok(m, rs), e))))

def unlink_ok(+m: Nat, +n: Nat, +rs: +List<B.Row>, +a: Nat, +b: Nat, +e: M.Yes(table_ok(m, n, rs))) ->
    M.Yes(table_ok(m, n, B.unlink(rs, a, b))):
  unlink_one_ok(m, n, B.unlink_one(rs, a, b), b, a, unlink_one_ok(m, n, rs, a, b, e))

def link_one_ok(+m: Nat, +n: Nat, +rs: +List<B.Row>, +a: Nat, +b: Nat, +lt: M.Yes(Nat.is_lt(b, m)), +e: M.Yes(table_ok(m, n, rs))) ->
    M.Yes(table_ok(m, n, B.link_one(rs, a, b))):
  table_set(m, n, rs, a, B.with(B.row_at(rs, a), b), e,
    with_ok(m, B.row_at(rs, a), b, lt, get_ok(m, rs, a, M.right(Nat.is_le(rows_len(rs), n), rows_ok(m, rs), e))))

def toggle_ok(+m: Nat, +n: Nat, undo: Bool, ok: Bool, +rs: +List<B.Row>, +a: Nat, +b: Nat, +la: M.Yes(Nat.is_lt(a, m)), +lb: M.Yes(Nat.is_lt(b, m)),
  +e: M.Yes(table_ok(m, n, rs))) -> M.Yes(table_ok(m, n, B.toggle_go(undo, ok, rs, a, b))):
  match undo ok:
    case True{} o:
      unlink_ok(m, n, rs, a, b, e)
    case False{} True{}:
      link_one_ok(m, n, B.link_one(rs, a, b), b, a, la, link_one_ok(m, n, rs, a, b, lb, e))
    case False{} False{}:
      e

def hit_low(hit: Maybe<&2, B.Spot>, m: Nat) -> Bool:
  match hit:
    case None{}:
      True{}
    case Some{B.Spot{b, q}}:
      Nat.is_lt(b, m)

def relink_ok(+m: Nat, +n: Nat, hit: Maybe<&2, B.Spot>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +tx: Nat, +ty: Nat, +la: M.Yes(Nat.is_lt(a, m)),
  +lb: M.Yes(hit_low(hit, m)), +e: M.Yes(table_ok(m, n, rs))) -> M.Yes(table_ok(m, n, B.relink(hit, rs, a, pa, tx, ty))):
  match hit:
    case None{}:
      e
    case Some{B.Spot{+b, +q}}:
      toggle_ok(m, n, B.own_tile(q, tx, ty) && B.has_nat(B.row_at(rs, a), b),
        Bool.not(Nat.is_eq(a, b)) && (B.has_power(B.block_of(q)) &&
          ((B.laser(pa, q) || (B.is_node(B.block_of(q)) && B.laser(q, pa))) &&
          ((Bool.not(B.is_node(B.block_of(q))) || (Nat.is_lt(B.rlen(B.row_at(rs, b)), 10n) || B.has_nat(B.row_at(rs, b), a))) &&
          Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n)))),
        rs, a, b, la, lb, e)

def clear_ok(+m: Nat, +n: Nat, olds: +List<Nat>, +rs: +List<B.Row>, +a: Nat, +e: M.Yes(table_ok(m, n, rs))) ->
    M.Yes(table_ok(m, n, B.clear(olds, rs, a))):
  match olds:
    case Nil{}:
      e
    case Con{+o, +r}:
      clear_ok(m, n, r, B.unlink(rs, a, o), a, unlink_ok(m, n, rs, a, o, e))

def hit_low_go(yes: Bool, +m: Nat, +k: Nat, +t: B.Tile, +f: Maybe<&2, B.Spot>, +a: M.Yes(Nat.is_lt(k, m)), +b: M.Yes(hit_low(f, m))) ->
    M.Yes(hit_low(B.hit(yes, k, t, u => f), m)):
  match yes:
    case True{}:
      a
    case False{}:
      b

def find_low(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +m: Nat, +le: M.Yes(Nat.is_le(Nat.add(B.tlen(ts), k), m))) ->
    M.Yes(hit_low(B.find(ts, k, x, y), m)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      hit_low_go(B.covers(t, x, y), m, k, t, B.find(r, 1n+k, x, y),
        A.lt_le_trans(k, 1n+Nat.add(B.tlen(r), k), m, A.le_lt_trans(k, Nat.add(B.tlen(r), k), 1n+Nat.add(B.tlen(r), k), A.le_add_l(B.tlen(r), k), A.lt_succ(Nat.add(B.tlen(r), k))), le),
        find_low(r, 1n+k, x, y, m, (%Equal.sym(Nat, Nat.add(B.tlen(r), 1n+k), 1n+Nat.add(B.tlen(r), k), A.add_succ(B.tlen(r), k)) : M.Yes(Nat.is_le(_, m))
          le)))


# ---- States of all sites, and their list ----

def states_ok(+m: Nat, s: State()) -> Bool:
  match s:
    case Nil{}:
      True{}
    case Con{+rs, r}:
      table_ok(m, m, rs) && states_ok(m, r)

# No site has more than m blocks.
def sites_low(+m: Nat, sks: +List<+List<B.Tile>>) -> Bool:
  match sks:
    case Nil{}:
      True{}
    case Con{sk, r}:
      Nat.is_le(B.tlen(sk), m) && sites_low(m, r)

def state_len(s: State()) -> Nat:
  List.length(&2, +List<B.Row>, s)

def step_ok(+m: Nat, +x: Nat, +y: Nat, sks: +List<+List<B.Tile>>, s: State(), +a: Nat, +pa: B.Tile, +la: M.Yes(Nat.is_lt(a, m)),
  +low: M.Yes(sites_low(m, sks)), +e: M.Yes(states_ok(m, s))) -> M.Yes(states_ok(m, step_all(Game.Link{x, y}, sks, s, a, pa))):
  match sks s:
    case Nil{} t:
      {==}
    case Con{sk, more} Nil{}:
      {==}
    case Con{+sk, +more} Con{+rs, +rest}:
      M.joined(table_ok(m, m, B.relink(B.find(sk, 0n, x, y), rs, a, pa, x, y)), states_ok(m, step_all(Game.Link{x, y}, more, rest, a, pa)),
        relink_ok(m, m, B.find(sk, 0n, x, y), rs, a, pa, x, y, la,
          find_low(sk, 0n, x, y, m, (%Equal.sym(Nat, Nat.add(B.tlen(sk), 0n), B.tlen(sk), A.add_zero(B.tlen(sk))) : M.Yes(Nat.is_le(_, m))
            M.left(Nat.is_le(B.tlen(sk), m), sites_low(m, more), low))),
          M.left(table_ok(m, m, rs), states_ok(m, rest), e)),
        step_ok(m, x, y, more, rest, a, pa, la, M.right(Nat.is_le(B.tlen(sk), m), sites_low(m, more), low), M.right(table_ok(m, m, rs), states_ok(m, rest), e)))

def step_len(+x: Nat, +y: Nat, sks: +List<+List<B.Tile>>, s: State(), +a: Nat, +pa: B.Tile) ->
    M.Yes(Nat.is_le(state_len(step_all(Game.Link{x, y}, sks, s, a, pa)), state_len(s))):
  match sks s:
    case Nil{} t:
      A.zero_le(state_len(t))
    case Con{sk, more} Nil{}:
      {==}
    case Con{+sk, +more} Con{+rs, +rest}:
      step_len(x, y, more, rest, a, pa)

def step_link_ok(+m: Nat, k: Game.Link, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile, +la: M.Yes(Nat.is_lt(a, m)),
  +low: M.Yes(sites_low(m, sks)), +e: M.Yes(states_ok(m, s))) -> M.Yes(states_ok(m, step_all(B.shift_link(k), sks, s, a, pa))):
  match k:
    case Game.Link{+x, +y}:
      step_ok(m, 4n+x, 4n+y, sks, s, a, pa, la, low, e)

def step_link_len(k: Game.Link, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile, +w: Nat, +le: M.Yes(Nat.is_le(state_len(s), w))) ->
    M.Yes(Nat.is_le(state_len(step_all(B.shift_link(k), sks, s, a, pa)), w)):
  match k:
    case Game.Link{+x, +y}:
      A.le_trans(state_len(step_all(Game.Link{4n+x, 4n+y}, sks, s, a, pa)), state_len(s), w, step_len(4n+x, 4n+y, sks, s, a, pa), le)

def as_row(u: Unit, xs: +List<Nat>) -> B.Row:
  B.Row{xs}

def rows_upto(+m: Nat) -> +List<B.Row>:
  F.map(~Unit, ~(+List<Nat>), ~B.Row, ~as_row, Unit{}, F.lists(~Nat, m, F.below(m)))

def tables_upto(+m: Nat) -> +List<+List<B.Row>>:
  F.lists(~B.Row, m, rows_upto(m))

# Every state of at most w sites with at most m blocks each.
def states_upto(+m: Nat, w: Nat) -> +List<State()>:
  F.lists(~(+List<B.Row>), w, tables_upto(m))

def row_all(+m: Nat, xs: +List<Nat>, +e: M.Yes(row_ok(m, xs))) -> F.All(Nat, F.below(m), xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (F.in_below(m, x, M.left(Nat.is_lt(x, m), Bool.not(B.has_nat(r, x)), M.left(Nat.is_lt(x, m) && Bool.not(B.has_nat(r, x)), row_ok(m, r), e))),
       row_all(m, r, M.right(Nat.is_lt(x, m) && Bool.not(B.has_nat(r, x)), row_ok(m, r), e)))

def nat_off(xs: +List<Nat>, +x: Nat, +e: M.Yes(Bool.not(B.has_nat(xs, x)))) -> E.Off(Nat, x, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+y, +r}:
      (+same => E.not_both(Nat.is_eq(y, x), E.nor_left(Nat.is_eq(y, x), B.has_nat(r, x), e), (%same : M.Yes(Nat.is_eq(_, x))
        A.is_eq_refl(x))),
       nat_off(r, x, E.nor_right(Nat.is_eq(y, x), B.has_nat(r, x), e)))

def row_apart(+m: Nat, xs: +List<Nat>, +e: M.Yes(row_ok(m, xs))) -> E.Distinct(Nat, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (nat_off(r, x, M.right(Nat.is_lt(x, m), Bool.not(B.has_nat(r, x)), M.left(Nat.is_lt(x, m) && Bool.not(B.has_nat(r, x)), row_ok(m, r), e))),
       row_apart(m, r, M.right(Nat.is_lt(x, m) && Bool.not(B.has_nat(r, x)), row_ok(m, r), e)))

def count_len(n: Nat, +s: Nat) -> {List.length(&2, Nat, F.count(n, s)) == n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++k:
      A.succ_cong(List.length(&2, Nat, F.count(k, 1n+s)), k, count_len(k, 1n+s))

def in_rows(+m: Nat, +xs: +List<Nat>, +e: M.Yes(row_ok(m, xs))) -> F.In(B.Row, B.Row{xs}, rows_upto(m)):
  F.in_map(~Unit, ~(+List<Nat>), ~B.Row, ~as_row, Unit{}, xs, F.lists(~Nat, m, F.below(m)),
    F.in_lists(~Nat, xs, m, F.below(m), F.within(Nat, xs, m, F.below(m),
      (%count_len(m, 0n) : M.Yes(Nat.is_le(List.length(&2, Nat, xs), _))
       E.short(Nat, xs, F.below(m), row_all(m, xs, e), row_apart(m, xs, e))),
      row_all(m, xs, e))))

def table_all(+m: Nat, rs: +List<B.Row>, +e: M.Yes(rows_ok(m, rs))) -> F.All(B.Row, rows_upto(m), rs):
  match rs:
    case Nil{}:
      Unit{}
    case Con{B.Row{+xs}, +r}:
      (in_rows(m, xs, M.left(row_ok(m, xs), rows_ok(m, r), e)), table_all(m, r, M.right(row_ok(m, xs), rows_ok(m, r), e)))

def in_tables(+m: Nat, +rs: +List<B.Row>, +e: M.Yes(table_ok(m, m, rs))) -> F.In(+List<B.Row>, rs, tables_upto(m)):
  F.in_lists(~B.Row, rs, m, rows_upto(m), F.within(B.Row, rs, m, rows_upto(m), M.left(Nat.is_le(rows_len(rs), m), rows_ok(m, rs), e),
    table_all(m, rs, M.right(Nat.is_le(rows_len(rs), m), rows_ok(m, rs), e))))

def state_all(+m: Nat, s: State(), +e: M.Yes(states_ok(m, s))) -> F.All(+List<B.Row>, tables_upto(m), s):
  match s:
    case Nil{}:
      Unit{}
    case Con{+rs, +r}:
      (in_tables(m, rs, M.left(table_ok(m, m, rs), states_ok(m, r), e)), state_all(m, r, M.right(table_ok(m, m, rs), states_ok(m, r), e)))

def in_states(+m: Nat, +w: Nat, +s: State(), +e: M.Yes(states_ok(m, s)), +le: M.Yes(Nat.is_le(state_len(s), w))) ->
    F.In(State(), s, states_upto(m, w)):
  F.in_lists(~(+List<B.Row>), s, w, tables_upto(m), F.within(+List<B.Row>, s, w, tables_upto(m), le, state_all(m, s, e)))

def path_in(+m: Nat, +w: Nat, ks: +List<Game.Link>, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile, +la: M.Yes(Nat.is_lt(a, m)),
  +low: M.Yes(sites_low(m, sks)), +e: M.Yes(states_ok(m, s)), +le: M.Yes(Nat.is_le(state_len(s), w))) ->
    F.All(State(), states_upto(m, w), path(ks, sks, s, a, pa)):
  match ks:
    case Nil{}:
      (in_states(m, w, s, e, le), Unit{})
    case Con{+k, +r}:
      (in_states(m, w, s, e, le), path_in(m, w, r, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa, la, low,
        step_link_ok(m, k, sks, s, a, pa, la, low, e), step_link_len(k, sks, s, a, pa, w, le)))

def ends_ok(+m: Nat, ks: +List<Game.Link>, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile, +la: M.Yes(Nat.is_lt(a, m)),
  +low: M.Yes(sites_low(m, sks)), +e: M.Yes(states_ok(m, s))) -> M.Yes(states_ok(m, ends(ks, sks, s, a, pa))):
  match ks:
    case Nil{}:
      e
    case Con{+k, +r}:
      ends_ok(m, r, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa, la, low, step_link_ok(m, k, sks, s, a, pa, la, low, e))

def ends_len(ks: +List<Game.Link>, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile, +w: Nat, +le: M.Yes(Nat.is_le(state_len(s), w))) ->
    M.Yes(Nat.is_le(state_len(ends(ks, sks, s, a, pa)), w)):
  match ks:
    case Nil{}:
      le
    case Con{+k, +r}:
      ends_len(r, sks, step_all(B.shift_link(k), sks, s, a, pa), a, pa, w, step_link_len(k, sks, s, a, pa, w, le))

# The most links a node needs.
def link_limit(+m: Nat, +w: Nat) -> Nat:
  List.length(&2, State(), states_upto(m, w))

# The links of one node, shortened.
def Few(+m: Nat, +w: Nat, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile, +end: State(), +X: Nat, +Y: Nat) -> Type:
  &ks:+List<Game.Link> -> {ends(ks, sks, s, a, pa) == end : State()} & M.Yes(E.links_ok(ks, link_limit(m, w), X, Y))

def links_good(ks: +List<Game.Link>, +n: Nat, +X: Nat, +Y: Nat, +le: M.Yes(Nat.is_le(List.length(&2, Game.Link, ks), n)), +near: M.Yes(E.all_near(ks, X, Y))) ->
    M.Yes(E.links_ok(ks, n, X, Y)):
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      M.joined(Nat.is_le(1n+List.length(&2, Game.Link, r), n), E.all_near(k <> r, X, Y), le, near)

def few_of(+m: Nat, +w: Nat, +sks: +List<+List<B.Tile>>, +s: State(), +a: Nat, +pa: B.Tile, +end: State(), +X: Nat, +Y: Nat,
  +la: M.Yes(Nat.is_lt(a, m)), +low: M.Yes(sites_low(m, sks)), +e: M.Yes(states_ok(m, s)), +le: M.Yes(Nat.is_le(state_len(s), w)),
  t: Trim(sks, s, a, pa, end, X, Y)) -> Few(m, w, sks, s, a, pa, end, X, Y):
  (+ks, +same, +near, d) = t
  +n = link_limit(m, w)
  +len = List.length(&2, Game.Link, ks)
  +long = {(%path_long(ks, sks, s, a, pa) : M.Yes(Nat.is_le(_, n))
    E.short(State(), path(ks, sks, s, a, pa), states_upto(m, w), path_in(m, w, ks, sks, s, a, pa, la, low, e, le), d)) : M.Yes(Nat.is_le(1n+len, n))}
  (ks, same, links_good(ks, n, X, Y, A.le_trans(len, 1n+len, n, A.le_add_l(1n, len), long), near))

# ---- A print with short link lists ----

def shorn(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      B.Tile{b, x, y, rot, item, to, Nil{}}

def shorns(ts: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      shorn(t) <> shorns(r)

def wear(t: B.Tile, ks: +List<Game.Link>) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      B.Tile{b, x, y, rot, item, to, ks}

def worn(o: Maybe<&2, +List<Game.Link>>, ks: +List<Game.Link>) -> Maybe<&2, +List<Game.Link>>:
  match o:
    case None{}:
      None{}
    case Some{l}:
      Some{ks}

def node_of_wear(t: B.Tile, +ks: +List<Game.Link>) -> {B.node_of(wear(t, ks)) == worn(B.node_of(t), ks) : Maybe<&2, +List<Game.Link>>}:
  match t:
    case B.Tile{+b, x, y, rot, item, to, links}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def shorn_wear(t: B.Tile, -ks: +List<Game.Link>) -> {shorn(wear(t, ks)) == shorn(t) : B.Tile}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def base(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      skel(B.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})

def base_wear(t: B.Tile, -ks: +List<Game.Link>) -> {base(wear(t, ks)) == base(t) : B.Tile}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def clear_all(s: State(), +a: Nat) -> State():
  match s:
    case Nil{}:
      Nil{}
    case Con{+rs, r}:
      B.clear(B.row_at(rs, a), rs, a) <> clear_all(r, a)

def turn(o: Maybe<&2, +List<Game.Link>>, +sks: +List<+List<B.Tile>>, +s: State(), +k: Nat, +pa: B.Tile) -> State():
  match o:
    case None{}:
      s
    case Some{ks}:
      ends(ks, sks, clear_all(s, k), k, pa)

# The wires of all sites once the print's nodes have their links.
def joint(us: +List<B.Tile>, +k: Nat, +sks: +List<+List<B.Tile>>, +s: State()) -> State():
  match us:
    case Nil{}:
      s
    case Con{+t, r}:
      joint(r, 1n+k, sks, turn(B.node_of(t), sks, s, k, base(t)))

def clear_all_ok(+m: Nat, s: State(), +a: Nat, +e: M.Yes(states_ok(m, s))) -> M.Yes(states_ok(m, clear_all(s, a))):
  match s:
    case Nil{}:
      {==}
    case Con{+rs, +r}:
      M.joined(table_ok(m, m, B.clear(B.row_at(rs, a), rs, a)), states_ok(m, clear_all(r, a)),
        clear_ok(m, m, B.row_at(rs, a), rs, a, M.left(table_ok(m, m, rs), states_ok(m, r), e)),
        clear_all_ok(m, r, a, M.right(table_ok(m, m, rs), states_ok(m, r), e)))

def clear_all_len(s: State(), +a: Nat) -> {state_len(clear_all(s, a)) == state_len(s) : Nat}:
  match s:
    case Nil{}:
      {==}
    case Con{+rs, +r}:
      A.succ_cong(state_len(clear_all(r, a)), state_len(r), clear_all_len(r, a))

def clear_all_le(+s: State(), +a: Nat, +w: Nat, +le: M.Yes(Nat.is_le(state_len(s), w))) -> M.Yes(Nat.is_le(state_len(clear_all(s, a)), w)):
  %Equal.sym(Nat, state_len(clear_all(s, a)), state_len(s), clear_all_len(s, a)) : M.Yes(Nat.is_le(_, w))
  le

def turn_ok(+m: Nat, o: Maybe<&2, +List<Game.Link>>, +sks: +List<+List<B.Tile>>, +s: State(), +k: Nat, +pa: B.Tile, +la: M.Yes(Nat.is_lt(k, m)),
  +low: M.Yes(sites_low(m, sks)), +e: M.Yes(states_ok(m, s))) -> M.Yes(states_ok(m, turn(o, sks, s, k, pa))):
  match o:
    case None{}:
      e
    case Some{+ks}:
      ends_ok(m, ks, sks, clear_all(s, k), k, pa, la, low, clear_all_ok(m, s, k, e))

def turn_len(o: Maybe<&2, +List<Game.Link>>, +sks: +List<+List<B.Tile>>, +s: State(), +k: Nat, +pa: B.Tile, +w: Nat,
  +le: M.Yes(Nat.is_le(state_len(s), w))) -> M.Yes(Nat.is_le(state_len(turn(o, sks, s, k, pa)), w)):
  match o:
    case None{}:
      le
    case Some{+ks}:
      ends_len(ks, sks, clear_all(s, k), k, pa, w, clear_all_le(s, k, w, le))

# Every target and link is near.
def close(t: B.Tile, +X: Nat, +Y: Nat) -> Bool:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      E.target_ok(to, X, Y) && E.all_near(links, X, Y)

def all_close(ts: +List<B.Tile>, +X: Nat, +Y: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      close(t, X, Y) && all_close(r, X, Y)

def own_near(o: Maybe<&2, +List<Game.Link>>, +X: Nat, +Y: Nat) -> Bool:
  match o:
    case None{}:
      True{}
    case Some{ks}:
      E.all_near(ks, X, Y)

def close_node(t: B.Tile, +X: Nat, +Y: Nat, +e: M.Yes(close(t, X, Y))) -> M.Yes(own_near(B.node_of(t), X, Y)):
  match t:
    case B.Tile{+b, x, y, rot, item, +to, +links}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          M.right(E.target_ok(to, X, Y), E.all_near(links, X, Y), e)
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def neat_wear(t: B.Tile, +ks: +List<Game.Link>, +n: Nat, +X: Nat, +Y: Nat, +e: M.Yes(close(t, X, Y)), +g: M.Yes(E.links_ok(ks, n, X, Y))) ->
    M.Yes(E.neat(wear(t, ks), n, X, Y)):
  match t:
    case B.Tile{+b, x, y, rot, item, +to, +links}:
      M.joined(E.target_ok(to, X, Y), E.links_ok(ks, n, X, Y), M.left(E.target_ok(to, X, Y), E.all_near(links, X, Y), e), g)

# What shortening one tile gives: the links to wear.
def Fit1(+m: Nat, +w: Nat, +o: Maybe<&2, +List<Game.Link>>, +sks: +List<+List<B.Tile>>, +s: State(), +k: Nat, +pa: B.Tile, +X: Nat, +Y: Nat) -> Type:
  &ks:+List<Game.Link> -> {turn(worn(o, ks), sks, s, k, pa) == turn(o, sks, s, k, pa) : State()} & M.Yes(E.links_ok(ks, link_limit(m, w), X, Y))

def few_fit(+m: Nat, +w: Nat, +ls: +List<Game.Link>, +sks: +List<+List<B.Tile>>, +s: State(), +k: Nat, +pa: B.Tile, +X: Nat, +Y: Nat,
  f: Few(m, w, sks, clear_all(s, k), k, pa, ends(ls, sks, clear_all(s, k), k, pa), X, Y)) -> Fit1(m, w, Some{ls}, sks, s, k, pa, X, Y):
  (+ks, +e, g) = f
  (ks, e, g)

def fit1(+m: Nat, +w: Nat, o: Maybe<&2, +List<Game.Link>>, +sks: +List<+List<B.Tile>>, +s: State(), +k: Nat, +pa: B.Tile, +X: Nat, +Y: Nat,
  +la: M.Yes(Nat.is_lt(k, m)), +low: M.Yes(sites_low(m, sks)), +e: M.Yes(states_ok(m, s)), +le: M.Yes(Nat.is_le(state_len(s), w)),
  +c: M.Yes(own_near(o, X, Y))) -> Fit1(m, w, o, sks, s, k, pa, X, Y):
  match o:
    case None{}:
      (Nil{}, {==}, {==})
    case Some{+ls}:
      +t = clear_all(s, k)
      few_fit(m, w, ls, sks, s, k, pa, X, Y,
        few_of(m, w, sks, t, k, pa, ends(ls, sks, t, k, pa), X, Y, la, low, clear_all_ok(m, s, k, e), clear_all_le(s, k, w, le),
          trim(ls, sks, t, k, pa, X, Y, c)))

# The print with short lists: only the links of its tiles differ.
def Brief(+m: Nat, +w: Nat, +us: +List<B.Tile>, +k: Nat, +sks: +List<+List<B.Tile>>, +s: State(), +X: Nat, +Y: Nat) -> Type:
  &vs:+List<B.Tile> -> {shorns(vs) == shorns(us) : +List<B.Tile>} &
    ({joint(vs, k, sks, s) == joint(us, k, sks, s) : State()} & M.Yes(E.all_neat(vs, link_limit(m, w), X, Y)))

def brief_put(+m: Nat, +w: Nat, +t: B.Tile, +r: +List<B.Tile>, +k: Nat, +sks: +List<+List<B.Tile>>, +s: State(), +X: Nat, +Y: Nat,
  +c: M.Yes(close(t, X, Y)), f: Fit1(m, w, B.node_of(t), sks, s, k, base(t), X, Y),
  b: Brief(m, w, r, 1n+k, sks, turn(B.node_of(t), sks, s, k, base(t)), X, Y)) -> Brief(m, w, t <> r, k, sks, s, X, Y):
  (+ks, +e, +g) = f
  (+vs, +sh, +jo, ne) = b
  +n = link_limit(m, w)
  +end = joint(t <> r, k, sks, s)
  (wear(t, ks) <> vs,
   (%Equal.sym(B.Tile, shorn(wear(t, ks)), shorn(t), shorn_wear(t, ks)) : {_ <> shorns(vs) == shorn(t) <> shorns(r) : +List<B.Tile>}
    %sh : {shorn(t) <> shorns(vs) == shorn(t) <> _ : +List<B.Tile>}
    {==}),
   (%Equal.sym(B.Tile, base(wear(t, ks)), base(t), base_wear(t, ks)) : {joint(vs, 1n+k, sks, turn(B.node_of(wear(t, ks)), sks, s, k, _)) == end : State()}
    %Equal.sym(Maybe<&2, +List<Game.Link>>, B.node_of(wear(t, ks)), worn(B.node_of(t), ks), node_of_wear(t, ks)) :
      {joint(vs, 1n+k, sks, turn(_, sks, s, k, base(t))) == end : State()}
    %Equal.sym(State(), turn(worn(B.node_of(t), ks), sks, s, k, base(t)), turn(B.node_of(t), sks, s, k, base(t)), e) : {joint(vs, 1n+k, sks, _) == end : State()}
    jo),
   M.joined(E.neat(wear(t, ks), n, X, Y), E.all_neat(vs, n, X, Y), neat_wear(t, ks, n, X, Y, c, g), ne))

def brief(+m: Nat, +w: Nat, us: +List<B.Tile>, +k: Nat, +sks: +List<+List<B.Tile>>, +s: State(), +X: Nat, +Y: Nat,
  +fit: M.Yes(Nat.is_le(Nat.add(B.tlen(us), k), m)), +low: M.Yes(sites_low(m, sks)), +e: M.Yes(states_ok(m, s)), +le: M.Yes(Nat.is_le(state_len(s), w)),
  +c: M.Yes(all_close(us, X, Y))) -> Brief(m, w, us, k, sks, s, X, Y):
  match us:
    case Nil{}:
      (Nil{}, {==}, {==}, {==})
    case Con{+t, +r}:
      +o = B.node_of(t)
      +one = {M.left(close(t, X, Y), all_close(r, X, Y), c) : M.Yes(close(t, X, Y))}
      +la = {A.lt_le_trans(k, 1n+Nat.add(B.tlen(r), k), m, A.le_lt_trans(k, Nat.add(B.tlen(r), k), 1n+Nat.add(B.tlen(r), k), A.le_add_l(B.tlen(r), k), A.lt_succ(Nat.add(B.tlen(r), k))), fit) :
        M.Yes(Nat.is_lt(k, m))}
      brief_put(m, w, t, r, k, sks, s, X, Y, one, fit1(m, w, o, sks, s, k, base(t), X, Y, la, low, e, le, close_node(t, X, Y, one)),
        brief(m, w, r, 1n+k, sks, turn(o, sks, s, k, base(t)), X, Y,
          (%Equal.sym(Nat, Nat.add(B.tlen(r), 1n+k), 1n+Nat.add(B.tlen(r), k), A.add_succ(B.tlen(r), k)) : M.Yes(Nat.is_le(_, m))
           fit),
          low, turn_ok(m, o, sks, s, k, base(t), la, low, e), turn_len(o, sks, s, k, base(t), w, le), M.right(close(t, X, Y), all_close(r, X, Y), c)))

# ---- One site of the joint state ----

# Site n has the blocks sk and the wires rs.
def Seen_at(sks: +List<+List<B.Tile>>, s: State(), n: Nat, +sk: +List<B.Tile>, +rs: +List<B.Row>) -> Data:
  match sks s:
    case Nil{} x:
      Empty
    case Con{a, more} Nil{}:
      Empty
    case Con{+a, +more} Con{+b, +rest}:
      match n:
        case 0n:
          F.Both({a == sk : +List<B.Tile>}, {b == rs : +List<B.Row>})
        case 1n+i:
          Seen_at(more, rest, i, sk, rs)

def Seen(+n: Nat, +sks: +List<+List<B.Tile>>, +s: State(), +sk: +List<B.Tile>, +rs: +List<B.Row>) -> Data:
  Seen_at(sks, s, n, sk, rs)

def seen_step(+x: Nat, +y: Nat, sks: +List<+List<B.Tile>>, s: State(), n: Nat, +sk: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile,
  h: Seen(n, sks, s, sk, rs)) -> Seen(n, sks, step_all(Game.Link{x, y}, sks, s, a, pa), sk, B.relink(B.find(sk, 0n, x, y), rs, a, pa, x, y)):
  match sks s:
    case Nil{} t:
      match h:
    case Con{u, more} Nil{}:
      match h:
    case Con{+u, +more} Con{+b, +rest}:
      match n:
        case 0n:
          (+e1, e2) = h
          (e1, (%e1 : {B.relink(B.find(u, 0n, x, y), b, a, pa, x, y) == B.relink(B.find(_, 0n, x, y), rs, a, pa, x, y) : +List<B.Row>}
            %e2 : {B.relink(B.find(u, 0n, x, y), b, a, pa, x, y) == B.relink(B.find(u, 0n, x, y), _, a, pa, x, y) : +List<B.Row>}
            {==}))
        case 1n+i:
          seen_step(x, y, more, rest, i, sk, rs, a, pa, h)

def seen_ends(+n: Nat, ks: +List<Game.Link>, +sks: +List<+List<B.Tile>>, +s: State(), +sk: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile,
  h: Seen(n, sks, s, sk, rs)) -> Seen(n, sks, ends(ks, sks, s, a, pa), sk, B.node_links(B.shift_links(ks), sk, rs, a, pa)):
  match ks:
    case Nil{}:
      h
    case Con{Game.Link{+x, +y}, +r}:
      seen_ends(n, r, sks, step_all(Game.Link{4n+x, 4n+y}, sks, s, a, pa), sk, B.relink(B.find(sk, 0n, 4n+x, 4n+y), rs, a, pa, 4n+x, 4n+y), a, pa,
        seen_step(4n+x, 4n+y, sks, s, n, sk, rs, a, pa, h))

def seen_clear(sks: +List<+List<B.Tile>>, s: State(), n: Nat, +sk: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, h: Seen(n, sks, s, sk, rs)) ->
    Seen(n, sks, clear_all(s, a), sk, B.clear(B.row_at(rs, a), rs, a)):
  match sks s:
    case Nil{} t:
      match h:
    case Con{u, more} Nil{}:
      match h:
    case Con{+u, +more} Con{+b, +rest}:
      match n:
        case 0n:
          (+e1, e2) = h
          (e1, Equal.cong(+List<B.Row>, +List<B.Row>, (+z) => B.clear(B.row_at(z, a), z, a), b, rs, e2))
        case 1n+i:
          seen_clear(more, rest, i, sk, rs, a, h)

def shift_own(o: Maybe<&2, +List<Game.Link>>) -> Maybe<&2, +List<Game.Link>>:
  match o:
    case None{}:
      None{}
    case Some{ks}:
      Some{B.shift_links(ks)}

def node_of_shift(b: B.Block, -x: Nat, -y: Nat, -rot: Game.Rot, -item: Maybe<&2, M.Item>, -to: Maybe<&2, Game.Link>, -links: +List<Game.Link>) ->
    {B.node_of(B.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}) == shift_own(B.node_of(B.Tile{b, x, y, rot, item, to, links})) : Maybe<&2, +List<Game.Link>>}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def seen_turn(+n: Nat, o: Maybe<&2, +List<Game.Link>>, +sks: +List<+List<B.Tile>>, +s: State(), +sk: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +pa: B.Tile,
  h: Seen(n, sks, s, sk, rs)) -> Seen(n, sks, turn(o, sks, s, k, pa), sk, B.wire_one(shift_own(o), sk, rs, k, pa)):
  match o:
    case None{}:
      h
    case Some{+ks}:
      seen_ends(n, ks, sks, clear_all(s, k), sk, B.clear(B.row_at(rs, k), rs, k), k, pa, seen_clear(sks, s, n, sk, rs, k, h))

def seen_joint(+n: Nat, us: +List<B.Tile>, +k: Nat, +sks: +List<+List<B.Tile>>, +s: State(), +sk: +List<B.Tile>, +rs: +List<B.Row>,
  h: Seen(n, sks, s, sk, rs)) -> Seen(n, sks, joint(us, k, sks, s), sk, wire_in(B.shift(us), k, sk, rs)):
  match us:
    case Nil{}:
      h
    case Con{B.Tile{+b, +x, +y, +rot, +item, +to, +links}, +r}:
      +t = {B.Tile{b, x, y, rot, item, to, links} : B.Tile}
      +u = {B.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)} : B.Tile}
      +s1 = turn(B.node_of(t), sks, s, k, base(t))
      %Equal.sym(Maybe<&2, +List<Game.Link>>, B.node_of(u), shift_own(B.node_of(t)), node_of_shift(b, x, y, rot, item, to, links)) :
        Seen(n, sks, joint(r, 1n+k, sks, s1), sk, wire_in(B.shift(r), 1n+k, sk, B.wire_one(_, sk, rs, k, skel(u))))
      seen_joint(n, r, 1n+k, sks, s1, sk, B.wire_one(shift_own(B.node_of(t)), sk, rs, k, skel(u)), seen_turn(n, B.node_of(t), sks, s, sk, rs, k, base(t), h))

def seen_one(sks: +List<+List<B.Tile>>, s: State(), n: Nat, +sk: +List<B.Tile>, +rs: +List<B.Row>, +qs: +List<B.Row>,
  h: Seen(n, sks, s, sk, rs), g: Seen(n, sks, s, sk, qs)) -> {rs == qs : +List<B.Row>}:
  match sks s:
    case Nil{} t:
      Empty.absurd({rs == qs : +List<B.Row>}, h)
    case Con{u, more} Nil{}:
      Empty.absurd({rs == qs : +List<B.Row>}, h)
    case Con{+u, +more} Con{+b, +rest}:
      match n:
        case 0n:
          (+e1, e2) = h
          (+f1, f2) = g
          Equal.trans(+List<B.Row>, rs, b, qs, Equal.sym(+List<B.Row>, b, rs, e2), f2)
        case 1n+i:
          seen_one(more, rest, i, sk, rs, qs, h, g)

# ---- The sites that a print can have ----
# What stands outside an inlet depends on its rate only by whether it is above
# 11 a second.

def pace_of(quick: Bool) -> Rate.Rate:
  match quick:
    case True{}:
      Rate.Rate{12n, 0n}
    case False{}:
      Rate.Rate{0n, 0n}

def pace(r: Rate.Rate) -> Rate.Rate:
  pace_of(B.fast(r))

def pace_fast_go(c: Bool) -> {B.fast(pace_of(c)) == c : Bool}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def pace_fast(+r: Rate.Rate) -> {B.fast(pace(r)) == B.fast(r) : Bool}:
  pace_fast_go(B.fast(r))

def paced(ins: +List<P.Inlet>) -> +List<P.Inlet>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{P.Inlet{x, y, from, item, rate}, r}:
      P.Inlet{x, y, from, item, pace(rate)} <> paced(r)

def slow(l: B.Lead) -> B.Lead:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      B.Lead{item, entry, at, dir, pace(rate)}

def slows(ls: +List<B.Lead>) -> +List<B.Lead>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, r}:
      slow(l) <> slows(r)

def slow_led(l: B.Led) -> B.Led:
  match l:
    case B.Led{extra, lead, own}:
      B.Led{extra, slow(lead), own}

def slow_leads(l: B.Leads) -> B.Leads:
  match l:
    case B.Leads{es, ls, gs}:
      B.Leads{es, slows(ls), gs}

def entry_pace(s: Maybe<&2, B.Spot>, +from: Game.Rot, +r: Rate.Rate) -> {B.entry_kind(s, from, pace(r)) == B.entry_kind(s, from, r) : B.Entry}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+b, x, y, +rot, item, +to, links}}}:
      %pace_fast(r) : {B.entry_of(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(pace(r))) ==
        B.entry_of(b, P.same_rot(rot, B.back(from)), B.no_link(to), _) : B.Entry}
      {==}

def led_slow(e: B.Entry, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +r: Rate.Rate) ->
    {B.led(e, s, k, x, y, from, item, pace(r)) == slow_led(B.led(e, s, k, x, y, from, item, r)) : B.Led}:
  match e:
    case B.Direct{}:
      {==}
    case B.Pushed{b}:
      {==}
    case B.Beamed{b}:
      {==}

def next_slow(l: B.Led, +k: Nat) -> {B.next(slow_led(l), k) == B.next(l, k) : Nat}:
  match l:
    case B.Led{None{}, lead, own}:
      {==}
    case B.Led{Some{t}, lead, own}:
      {==}

def join_slow(l: B.Led, +k: Nat, r: B.Leads) -> {B.join(slow_led(l), k, slow_leads(r)) == slow_leads(B.join(l, k, r)) : B.Leads}:
  match l:
    case B.Led{extra, lead, own}:
      match r:
        case B.Leads{es, ls, gs}:
          {==}

def leads_slow(ins: +List<P.Inlet>, +sk: +List<B.Tile>, +k: Nat) -> {B.leads(paced(ins), sk, k) == slow_leads(B.leads(ins, sk, k)) : B.Leads}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +s = B.find(sk, 0n, 4n+x, 4n+y)
      +l = B.led(B.entry_kind(s, from, rate), s, k, 4n+x, 4n+y, from, item, rate)
      +end = slow_leads(B.join(l, k, B.leads(r, sk, B.next(l, k))))
      %Equal.sym(B.Entry, B.entry_kind(s, from, pace(rate)), B.entry_kind(s, from, rate), entry_pace(s, from, rate)) :
        {B.join(B.led(_, s, k, 4n+x, 4n+y, from, item, pace(rate)), k,
          B.leads(paced(r), sk, B.next(B.led(_, s, k, 4n+x, 4n+y, from, item, pace(rate)), k))) == end : B.Leads}
      %Equal.sym(B.Led, B.led(B.entry_kind(s, from, rate), s, k, 4n+x, 4n+y, from, item, pace(rate)), slow_led(l),
          led_slow(B.entry_kind(s, from, rate), s, k, 4n+x, 4n+y, from, item, rate)) :
        {B.join(_, k, B.leads(paced(r), sk, B.next(_, k))) == end : B.Leads}
      %Equal.sym(Nat, B.next(slow_led(l), k), B.next(l, k), next_slow(l, k)) : {B.join(slow_led(l), k, B.leads(paced(r), sk, _)) == end : B.Leads}
      %Equal.sym(B.Leads, B.leads(paced(r), sk, B.next(l, k)), slow_leads(B.leads(r, sk, B.next(l, k))), leads_slow(r, sk, B.next(l, k))) :
        {B.join(slow_led(l), k, _) == end : B.Leads}
      join_slow(l, k, B.leads(r, sk, B.next(l, k)))

def slow_item(l: B.Lead) -> {B.lead_item(slow(l)) == B.lead_item(l) : M.Item}:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      {==}

def keep_slow(yes: Bool, +l: B.Lead, +r: +List<B.Lead>) -> {B.keep(yes, slow(l), slows(r)) == slows(B.keep(yes, l, r)) : +List<B.Lead>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def group_slow(ls: +List<B.Lead>, +item: M.Item, +want: Bool) -> {B.group(slows(ls), item, want) == slows(B.group(ls, item, want)) : +List<B.Lead>}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      +end = slows(B.group(l <> r, item, want))
      %Equal.sym(M.Item, B.lead_item(slow(l)), B.lead_item(l), slow_item(l)) :
        {B.keep(Bool.not(Bool.xor(M.same_item(_, item), want)), slow(l), B.group(slows(r), item, want)) == end : +List<B.Lead>}
      %Equal.sym(+List<B.Lead>, B.group(slows(r), item, want), slows(B.group(r, item, want)), group_slow(r, item, want)) :
        {B.keep(Bool.not(Bool.xor(M.same_item(B.lead_item(l), item), want)), slow(l), _) == end : +List<B.Lead>}
      keep_slow(Bool.not(Bool.xor(M.same_item(B.lead_item(l), item), want)), l, B.group(r, item, want))

def first_slow(ls: +List<B.Lead>) -> {B.first_item(slows(ls)) == B.first_item(ls) : M.Item}:
  match ls:
    case Nil{}:
      {==}
    case Con{l, r}:
      slow_item(l)

def slows_cat(as: +List<B.Lead>, +bs: +List<B.Lead>) -> {List.append(&2, B.Lead, slows(as), slows(bs)) == slows(List.append(&2, B.Lead, as, bs)) : +List<B.Lead>}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      Equal.cong(+List<B.Lead>, +List<B.Lead>, z => slow(a) <> z, List.append(&2, B.Lead, slows(r), slows(bs)), slows(List.append(&2, B.Lead, r, bs)), slows_cat(r, bs))

def grouped_slow(+ls: +List<B.Lead>) -> {B.grouped(slows(ls)) == slows(B.grouped(ls)) : +List<B.Lead>}:
  +end = slows(B.grouped(ls))
  +i = B.first_item(ls)
  %Equal.sym(M.Item, B.first_item(slows(ls)), i, first_slow(ls)) :
    {List.append(&2, B.Lead, B.group(slows(ls), _, True{}), B.group(slows(ls), _, False{})) == end : +List<B.Lead>}
  %Equal.sym(+List<B.Lead>, B.group(slows(ls), i, True{}), slows(B.group(ls, i, True{})), group_slow(ls, i, True{})) :
    {List.append(&2, B.Lead, _, B.group(slows(ls), i, False{})) == end : +List<B.Lead>}
  %Equal.sym(+List<B.Lead>, B.group(slows(ls), i, False{}), slows(B.group(ls, i, False{})), group_slow(ls, i, False{})) :
    {List.append(&2, B.Lead, slows(B.group(ls, i, True{})), _) == end : +List<B.Lead>}
  slows_cat(B.group(ls, i, True{}), B.group(ls, i, False{}))

def backs_slow(ls: +List<B.Lead>) -> {B.backs(slows(ls)) == B.backs(ls) : +List<B.Tile>}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, +entry, +at, +dir, +rate}, +r}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => B.outside(B.Conveyor{}, at, dir, None{}) <> z, B.backs(slows(r)), B.backs(r), backs_slow(r))

def around_of(+l: B.Leads, +d: B.Drains) -> +List<B.Tile>:
  List.append(&2, B.Tile, B.extra_of(l), List.append(&2, B.Tile, B.drain_extra(d),
    List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(l))), B.voids_of(d))))

def around_slow(l: B.Leads, +d: B.Drains) -> {around_of(slow_leads(l), d) == around_of(l, d) : +List<B.Tile>}:
  match l:
    case B.Leads{+es, +ls, gs}:
      +end = around_of(B.Leads{es, ls, Nil{}}, d)
      %Equal.sym(+List<B.Lead>, B.grouped(slows(ls)), slows(B.grouped(ls)), grouped_slow(ls)) :
        {List.append(&2, B.Tile, es, List.append(&2, B.Tile, B.drain_extra(d), List.append(&2, B.Tile, B.backs(_), B.voids_of(d)))) == end : +List<B.Tile>}
      %Equal.sym(+List<B.Tile>, B.backs(slows(B.grouped(ls))), B.backs(B.grouped(ls)), backs_slow(B.grouped(ls))) :
        {List.append(&2, B.Tile, es, List.append(&2, B.Tile, B.drain_extra(d), List.append(&2, B.Tile, _, B.voids_of(d)))) == end : +List<B.Tile>}
      {==}

def around_paced(+sk: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> {around(sk, paced(ins), outs) == around(sk, ins, outs) : +List<B.Tile>}:
  %Equal.sym(B.Leads, B.leads(paced(ins), sk, B.tlen(sk)), slow_leads(leads_in(sk, ins)), leads_slow(ins, sk, B.tlen(sk))) :
    {around_of(_, B.drains(outs, sk)) == around(sk, ins, outs) : +List<B.Tile>}
  around_slow(leads_in(sk, ins), B.drains(outs, sk))

# ---- Every choice of paces ----

def put_all(+i: P.Inlet, xs: +List<+List<P.Inlet>>) -> +List<+List<P.Inlet>>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      (i <> x) <> put_all(i, r)

def speeds(ins: +List<P.Inlet>) -> +List<+List<P.Inlet>>:
  match ins:
    case Nil{}:
      [Nil{}]
    case Con{P.Inlet{+x, +y, +from, +item, rate}, +r}:
      List.append(&2, +List<P.Inlet>, put_all(P.Inlet{x, y, from, item, pace_of(False{})}, speeds(r)),
        put_all(P.Inlet{x, y, from, item, pace_of(True{})}, speeds(r)))

def in_put_all(+i: P.Inlet, xs: +List<+List<P.Inlet>>, -x: +List<P.Inlet>, m: F.In(+List<P.Inlet>, x, xs)) -> F.In(+List<P.Inlet>, i <> x, put_all(i, xs)):
  match xs:
    case Nil{}:
      match m:
    case Con{+h, +r}:
      match m:
        case Inl{e}:
          Inl{Equal.cong(+List<P.Inlet>, +List<P.Inlet>, z => i <> z, h, x, e)}
        case Inr{t}:
          Inr{in_put_all(i, r, x, t)}

def in_speeds_go(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, c: Bool, +xs: +List<+List<P.Inlet>>, -w: +List<P.Inlet>, m: F.In(+List<P.Inlet>, w, xs)) ->
    F.In(+List<P.Inlet>, P.Inlet{x, y, from, item, pace_of(c)} <> w,
      List.append(&2, +List<P.Inlet>, put_all(P.Inlet{x, y, from, item, pace_of(False{})}, xs), put_all(P.Inlet{x, y, from, item, pace_of(True{})}, xs))):
  match c:
    case True{}:
      F.in_right(+List<P.Inlet>, P.Inlet{x, y, from, item, pace_of(True{})} <> w, put_all(P.Inlet{x, y, from, item, pace_of(False{})}, xs),
        put_all(P.Inlet{x, y, from, item, pace_of(True{})}, xs), in_put_all(P.Inlet{x, y, from, item, pace_of(True{})}, xs, w, m))
    case False{}:
      F.in_left(+List<P.Inlet>, P.Inlet{x, y, from, item, pace_of(False{})} <> w, put_all(P.Inlet{x, y, from, item, pace_of(False{})}, xs),
        put_all(P.Inlet{x, y, from, item, pace_of(True{})}, xs), in_put_all(P.Inlet{x, y, from, item, pace_of(False{})}, xs, w, m))

def in_speeds(ins: +List<P.Inlet>) -> F.In(+List<P.Inlet>, paced(ins), speeds(ins)):
  match ins:
    case Nil{}:
      Inl{{==}}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      in_speeds_go(x, y, from, item, B.fast(rate), speeds(r), paced(r), in_speeds(r))

# The rates don't matter to the choices.
def speeds_refit(ins: +List<P.Inlet>, rs: +List<Rate.Rate>) -> {speeds(L.refit(ins, rs)) == speeds(ins) : +List<+List<P.Inlet>>}:
  match ins rs:
    case Nil{} r:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r} Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r} Con{+s, +more}:
      Equal.cong(+List<+List<P.Inlet>>, +List<+List<P.Inlet>>, (+z) => List.append(&2, +List<P.Inlet>, put_all(P.Inlet{x, y, from, item, pace_of(False{})}, z),
        put_all(P.Inlet{x, y, from, item, pace_of(True{})}, z)), speeds(L.refit(r, more)), speeds(r), speeds_refit(r, more))

def in_speeds_refit(+ins: +List<P.Inlet>, +rs: +List<Rate.Rate>) -> F.In(+List<P.Inlet>, paced(L.refit(ins, rs)), speeds(ins)):
  %speeds_refit(ins, rs) : F.In(+List<P.Inlet>, paced(L.refit(ins, rs)), _)
  in_speeds(L.refit(ins, rs))

def twice(+a: Nat) -> Nat:
  Nat.add(a, a)

def pow2(n: Nat) -> Nat:
  match n:
    case 0n:
      1n
    case 1n+k:
      twice(pow2(k))

# ---- How large the sites are ----

def tile_cat(as: +List<B.Tile>, +bs: +List<B.Tile>) -> {B.tlen(List.append(&2, B.Tile, as, bs)) == Nat.add(B.tlen(as), B.tlen(bs)) : Nat}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      A.succ_cong(B.tlen(List.append(&2, B.Tile, r, bs)), Nat.add(B.tlen(r), B.tlen(bs)), tile_cat(r, bs))

def ins_len(ins: +List<P.Inlet>) -> Nat:
  List.length(&2, P.Inlet, ins)

def leads_len(ls: +List<B.Lead>) -> Nat:
  List.length(&2, B.Lead, ls)

def leads_sized(l: B.Leads, +n: Nat) -> Bool:
  match l:
    case B.Leads{es, ls, gs}:
      Nat.is_le(B.tlen(es), n) && Nat.is_le(leads_len(ls), n)

def join_sized(l: B.Led, +k: Nat, r: B.Leads, +n: Nat, +e: M.Yes(leads_sized(r, n))) -> M.Yes(leads_sized(B.join(l, k, r), 1n+n)):
  match l:
    case B.Led{None{}, +lead, own}:
      match r:
        case B.Leads{+es, +ls, gs}:
          M.joined(Nat.is_le(B.tlen(es), 1n+n), Nat.is_le(leads_len(ls), n),
            A.le_trans(B.tlen(es), n, 1n+n, M.left(Nat.is_le(B.tlen(es), n), Nat.is_le(leads_len(ls), n), e), A.le_add_l(1n, n)),
            M.right(Nat.is_le(B.tlen(es), n), Nat.is_le(leads_len(ls), n), e))
    case B.Led{Some{t}, +lead, own}:
      match r:
        case B.Leads{+es, +ls, gs}:
          e

def leads_fit(ins: +List<P.Inlet>, +sk: +List<B.Tile>, +k: Nat) -> M.Yes(leads_sized(B.leads(ins, sk, k), ins_len(ins))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +s = B.find(sk, 0n, 4n+x, 4n+y)
      +l = B.led(B.entry_kind(s, from, rate), s, k, 4n+x, 4n+y, from, item, rate)
      join_sized(l, k, B.leads(r, sk, B.next(l, k)), ins_len(r), leads_fit(r, sk, B.next(l, k)))

def group_none(yes: Bool, +l: B.Lead, +a: +List<B.Lead>, +b: +List<B.Lead>, +n: Nat, +e: {Nat.add(leads_len(a), leads_len(b)) == n : Nat}) ->
    {Nat.add(leads_len(B.keep(Bool.not(Bool.xor(yes, True{})), l, a)), leads_len(B.keep(Bool.not(Bool.xor(yes, False{})), l, b))) == 1n+n : Nat}:
  match yes:
    case True{}:
      A.succ_cong(Nat.add(leads_len(a), leads_len(b)), n, e)
    case False{}:
      Equal.trans(Nat, Nat.add(leads_len(a), 1n+leads_len(b)), 1n+Nat.add(leads_len(a), leads_len(b)), 1n+n, A.add_succ(leads_len(a), leads_len(b)),
        A.succ_cong(Nat.add(leads_len(a), leads_len(b)), n, e))

def group_len(ls: +List<B.Lead>, +i: M.Item) -> {Nat.add(leads_len(B.group(ls, i, True{})), leads_len(B.group(ls, i, False{}))) == leads_len(ls) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      group_none(M.same_item(B.lead_item(l), i), l, B.group(r, i, True{}), B.group(r, i, False{}), leads_len(r), group_len(r, i))

def backs_len(ls: +List<B.Lead>) -> {B.tlen(B.backs(ls)) == leads_len(ls) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{item, entry, at, dir, rate}, +r}:
      A.succ_cong(B.tlen(B.backs(r)), leads_len(r), backs_len(r))

def lead_cat(as: +List<B.Lead>, +bs: +List<B.Lead>) -> {leads_len(List.append(&2, B.Lead, as, bs)) == Nat.add(leads_len(as), leads_len(bs)) : Nat}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      A.succ_cong(leads_len(List.append(&2, B.Lead, r, bs)), Nat.add(leads_len(r), leads_len(bs)), lead_cat(r, bs))

def backs_all(+ls: +List<B.Lead>) -> {B.tlen(B.backs(B.grouped(ls))) == leads_len(ls) : Nat}:
  +i = B.first_item(ls)
  Equal.trans(Nat, B.tlen(B.backs(B.grouped(ls))), leads_len(B.grouped(ls)), leads_len(ls), backs_len(B.grouped(ls)),
    Equal.trans(Nat, leads_len(B.grouped(ls)), Nat.add(leads_len(B.group(ls, i, True{})), leads_len(B.group(ls, i, False{}))), leads_len(ls),
      lead_cat(B.group(ls, i, True{}), B.group(ls, i, False{})), group_len(ls, i)))

def outs_len(outs: +List<P.Outlet>) -> Nat:
  List.length(&2, P.Outlet, outs)

def drains_sized(d: B.Drains, +n: Nat) -> Bool:
  match d:
    case B.Drains{es, vs}:
      Nat.is_le(B.tlen(es), n) && Nat.is_le(B.tlen(vs), n)

def drain_sized(direct: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, r: B.Drains, +n: Nat, +e: M.Yes(drains_sized(r, n))) ->
    M.Yes(drains_sized(B.drain(direct, x, y, dir, r), 1n+n)):
  match direct:
    case True{}:
      match r:
        case B.Drains{+es, +vs}:
          M.joined(Nat.is_le(B.tlen(es), 1n+n), Nat.is_le(B.tlen(vs), n),
            A.le_trans(B.tlen(es), n, 1n+n, M.left(Nat.is_le(B.tlen(es), n), Nat.is_le(B.tlen(vs), n), e), A.le_add_l(1n, n)),
            M.right(Nat.is_le(B.tlen(es), n), Nat.is_le(B.tlen(vs), n), e))
    case False{}:
      match r:
        case B.Drains{+es, +vs}:
          e

def drains_fit(outs: +List<P.Outlet>, +sk: +List<B.Tile>) -> M.Yes(drains_sized(B.drains(outs, sk), outs_len(outs))):
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      drain_sized(B.faces_out(B.find(sk, 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, B.drains(r, sk), outs_len(r), drains_fit(r, sk))

# The most blocks on a site with k tiles in the print, n inlets and o outlets.
def crowd(+k: Nat, +n: Nat, +o: Nat) -> Nat:
  Nat.add(k, Nat.add(n, Nat.add(o, Nat.add(n, o))))

def around_len(l: B.Leads, d: B.Drains, +n: Nat, +o: Nat, +a: M.Yes(leads_sized(l, n)), +b: M.Yes(drains_sized(d, o))) ->
    M.Yes(Nat.is_le(B.tlen(around_of(l, d)), Nat.add(n, Nat.add(o, Nat.add(n, o))))):
  match l:
    case B.Leads{+es, +ls, gs}:
      match d:
        case B.Drains{+ds, +vs}:
          +top = Nat.add(n, Nat.add(o, Nat.add(n, o)))
          +bs = B.backs(B.grouped(ls))
          %Equal.sym(Nat, B.tlen(List.append(&2, B.Tile, es, List.append(&2, B.Tile, ds, List.append(&2, B.Tile, bs, vs)))),
              Nat.add(B.tlen(es), B.tlen(List.append(&2, B.Tile, ds, List.append(&2, B.Tile, bs, vs)))), tile_cat(es, List.append(&2, B.Tile, ds, List.append(&2, B.Tile, bs, vs)))) :
            M.Yes(Nat.is_le(_, top))
          %Equal.sym(Nat, B.tlen(List.append(&2, B.Tile, ds, List.append(&2, B.Tile, bs, vs))), Nat.add(B.tlen(ds), B.tlen(List.append(&2, B.Tile, bs, vs))),
              tile_cat(ds, List.append(&2, B.Tile, bs, vs))) : M.Yes(Nat.is_le(Nat.add(B.tlen(es), _), top))
          %Equal.sym(Nat, B.tlen(List.append(&2, B.Tile, bs, vs)), Nat.add(B.tlen(bs), B.tlen(vs)), tile_cat(bs, vs)) :
            M.Yes(Nat.is_le(Nat.add(B.tlen(es), Nat.add(B.tlen(ds), _)), top))
          %Equal.sym(Nat, B.tlen(bs), leads_len(ls), backs_all(ls)) : M.Yes(Nat.is_le(Nat.add(B.tlen(es), Nat.add(B.tlen(ds), Nat.add(_, B.tlen(vs)))), top))
          A.add_le_add(B.tlen(es), n, Nat.add(B.tlen(ds), Nat.add(leads_len(ls), B.tlen(vs))), Nat.add(o, Nat.add(n, o)),
            M.left(Nat.is_le(B.tlen(es), n), Nat.is_le(leads_len(ls), n), a),
            A.add_le_add(B.tlen(ds), o, Nat.add(leads_len(ls), B.tlen(vs)), Nat.add(n, o), M.left(Nat.is_le(B.tlen(ds), o), Nat.is_le(B.tlen(vs), o), b),
              A.add_le_add(leads_len(ls), n, B.tlen(vs), o, M.right(Nat.is_le(B.tlen(es), n), Nat.is_le(leads_len(ls), n), a),
                M.right(Nat.is_le(B.tlen(ds), o), Nat.is_le(B.tlen(vs), o), b))))

# The blocks of a site, without links, from those of the print.
def stand_sk(+sk: +List<B.Tile>, +outs: +List<P.Outlet>, +ins: +List<P.Inlet>) -> +List<B.Tile>:
  List.append(&2, B.Tile, sk, skels(around(sk, ins, outs)))

def stand_len(+sk: +List<B.Tile>, +outs: +List<P.Outlet>, +ins: +List<P.Inlet>) ->
    M.Yes(Nat.is_le(B.tlen(stand_sk(sk, outs, ins)), crowd(B.tlen(sk), ins_len(ins), outs_len(outs)))):
  +top = Nat.add(ins_len(ins), Nat.add(outs_len(outs), Nat.add(ins_len(ins), outs_len(outs))))
  %Equal.sym(Nat, B.tlen(stand_sk(sk, outs, ins)), Nat.add(B.tlen(sk), B.tlen(skels(around(sk, ins, outs)))), tile_cat(sk, skels(around(sk, ins, outs)))) :
    M.Yes(Nat.is_le(_, Nat.add(B.tlen(sk), top)))
  A.add_le_add_l(B.tlen(sk), B.tlen(skels(around(sk, ins, outs))), top,
    (%len_sk(around(sk, ins, outs)) : M.Yes(Nat.is_le(_, top))
     around_len(leads_in(sk, ins), B.drains(outs, sk), ins_len(ins), outs_len(outs), leads_fit(ins, sk, B.tlen(sk)), drains_fit(outs, sk))))

def crowd_le(+k: Nat, +n: Nat, +o: Nat, +kk: Nat, +nn: Nat, +oo: Nat, +a: M.Yes(Nat.is_le(k, kk)), +b: M.Yes(Nat.is_le(n, nn)), +c: M.Yes(Nat.is_le(o, oo))) ->
    M.Yes(Nat.is_le(crowd(k, n, o), crowd(kk, nn, oo))):
  A.add_le_add(k, kk, Nat.add(n, Nat.add(o, Nat.add(n, o))), Nat.add(nn, Nat.add(oo, Nat.add(nn, oo))), a,
    A.add_le_add(n, nn, Nat.add(o, Nat.add(n, o)), Nat.add(oo, Nat.add(nn, oo)), b,
      A.add_le_add(o, oo, Nat.add(n, o), Nat.add(nn, oo), c, A.add_le_add(n, nn, o, oo, b, c))))

# ---- The joint state of a print ----

def all_sites(+sk: +List<B.Tile>, +outs: +List<P.Outlet>, ws: +List<+List<P.Inlet>>) -> +List<+List<B.Tile>>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{+w, r}:
      stand_sk(sk, outs, w) <> all_sites(sk, outs, r)

def bare_state(sks: +List<+List<B.Tile>>) -> State():
  match sks:
    case Nil{}:
      Nil{}
    case Con{+sk, r}:
      B.no_rows(sk) <> bare_state(r)

def Placed(+sks: +List<+List<B.Tile>>, +sk: +List<B.Tile>) -> Data:
  +Sigma<Nat, (+n) => Seen(n, sks, bare_state(sks), sk, B.no_rows(sk))>

def placed_next(+a: +List<B.Tile>, +sks: +List<+List<B.Tile>>, +sk: +List<B.Tile>, h: Placed(sks, sk)) -> Placed(a <> sks, sk):
  (+n, s) = h
  (1n+n, s)

def site_seen(+sk: +List<B.Tile>, +outs: +List<P.Outlet>, ws: +List<+List<P.Inlet>>, +w: +List<P.Inlet>, m: F.In(+List<P.Inlet>, w, ws)) ->
    Placed(all_sites(sk, outs, ws), stand_sk(sk, outs, w)):
  match ws:
    case Nil{}:
      match m:
    case Con{+h, +r}:
      match m:
        case Inl{+e}:
          %e : Placed(stand_sk(sk, outs, h) <> all_sites(sk, outs, r), stand_sk(sk, outs, _))
          (0n, ({==}, {==}))
        case Inr{t}:
          placed_next(stand_sk(sk, outs, h), all_sites(sk, outs, r), stand_sk(sk, outs, w), site_seen(sk, outs, r, w, t))

def Long(ws: +List<+List<P.Inlet>>, +n: Nat) -> Type:
  match ws:
    case Nil{}:
      Unit
    case Con{w, r}:
      {ins_len(w) == n : Nat} & Long(r, n)

def long_put(+i: P.Inlet, ws: +List<+List<P.Inlet>>, +n: Nat, h: Long(ws, n)) -> Long(put_all(i, ws), 1n+n):
  match ws:
    case Nil{}:
      Unit{}
    case Con{+w, +r}:
      (e, t) = h
      (A.succ_cong(ins_len(w), n, e), long_put(i, r, n, t))

def long_cat(as: +List<+List<P.Inlet>>, +bs: +List<+List<P.Inlet>>, +n: Nat, h: Long(as, n), g: Long(bs, n)) -> Long(List.append(&2, +List<P.Inlet>, as, bs), n):
  match as:
    case Nil{}:
      g
    case Con{+w, +r}:
      (e, t) = h
      (e, long_cat(r, bs, n, t, g))

def speeds_long(ins: +List<P.Inlet>) -> Long(speeds(ins), ins_len(ins)):
  match ins:
    case Nil{}:
      ({==}, Unit{})
    case Con{P.Inlet{+x, +y, +from, +item, rate}, +r}:
      long_cat(put_all(P.Inlet{x, y, from, item, pace_of(False{})}, speeds(r)), put_all(P.Inlet{x, y, from, item, pace_of(True{})}, speeds(r)), 1n+ins_len(r),
        long_put(P.Inlet{x, y, from, item, pace_of(False{})}, speeds(r), ins_len(r), speeds_long(r)),
        long_put(P.Inlet{x, y, from, item, pace_of(True{})}, speeds(r), ins_len(r), speeds_long(r)))

def many(ws: +List<+List<P.Inlet>>) -> Nat:
  List.length(&2, +List<P.Inlet>, ws)

def many_put(+i: P.Inlet, ws: +List<+List<P.Inlet>>) -> {many(put_all(i, ws)) == many(ws) : Nat}:
  match ws:
    case Nil{}:
      {==}
    case Con{w, +r}:
      A.succ_cong(many(put_all(i, r)), many(r), many_put(i, r))

def many_cat(as: +List<+List<P.Inlet>>, +bs: +List<+List<P.Inlet>>) -> {many(List.append(&2, +List<P.Inlet>, as, bs)) == Nat.add(many(as), many(bs)) : Nat}:
  match as:
    case Nil{}:
      {==}
    case Con{w, +r}:
      A.succ_cong(many(List.append(&2, +List<P.Inlet>, r, bs)), Nat.add(many(r), many(bs)), many_cat(r, bs))

def speeds_many(ins: +List<P.Inlet>) -> {many(speeds(ins)) == pow2(ins_len(ins)) : Nat}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, rate}, +r}:
      +a = put_all(P.Inlet{x, y, from, item, pace_of(False{})}, speeds(r))
      +b = put_all(P.Inlet{x, y, from, item, pace_of(True{})}, speeds(r))
      +end = twice(pow2(ins_len(r)))
      %Equal.sym(Nat, many(List.append(&2, +List<P.Inlet>, a, b)), Nat.add(many(a), many(b)), many_cat(a, b)) : {_ == end : Nat}
      %Equal.sym(Nat, many(a), many(speeds(r)), many_put(P.Inlet{x, y, from, item, pace_of(False{})}, speeds(r))) : {Nat.add(_, many(b)) == end : Nat}
      %Equal.sym(Nat, many(b), many(speeds(r)), many_put(P.Inlet{x, y, from, item, pace_of(True{})}, speeds(r))) : {Nat.add(many(speeds(r)), _) == end : Nat}
      %speeds_many(r) : {twice(many(speeds(r))) == twice(_) : Nat}
      {==}

def pow2_pos(n: Nat) -> M.Yes(Nat.is_le(1n, pow2(n))):
  match n:
    case 0n:
      {==}
    case 1n++k:
      A.le_trans(1n, pow2(k), twice(pow2(k)), pow2_pos(k), A.le_add_r(pow2(k), pow2(k)))

def pow2_le(a: Nat, b: Nat, +e: M.Yes(Nat.is_le(a, b))) -> M.Yes(Nat.is_le(pow2(a), pow2(b))):
  match a b:
    case 0n +k:
      pow2_pos(k)
    case 1n+i 0n:
      Empty.absurd(M.Yes(Nat.is_le(pow2(1n+i), 1n)), M.clash(e))
    case 1n++i 1n++j:
      A.add_le_add(pow2(i), pow2(j), pow2(i), pow2(j), pow2_le(i, j, e), pow2_le(i, j, e))

def sites_many(+sk: +List<B.Tile>, +outs: +List<P.Outlet>, ws: +List<+List<P.Inlet>>) -> {state_len(bare_state(all_sites(sk, outs, ws))) == many(ws) : Nat}:
  match ws:
    case Nil{}:
      {==}
    case Con{+w, +r}:
      A.succ_cong(state_len(bare_state(all_sites(sk, outs, r))), many(r), sites_many(sk, outs, r))

def sites_fit(+sk: +List<B.Tile>, +outs: +List<P.Outlet>, ws: +List<+List<P.Inlet>>, +n: Nat, +m: Nat, h: Long(ws, n),
  +le: M.Yes(Nat.is_le(crowd(B.tlen(sk), n, outs_len(outs)), m))) -> M.Yes(sites_low(m, all_sites(sk, outs, ws))):
  match ws:
    case Nil{}:
      {==}
    case Con{+w, +r}:
      (+e, t) = h
      M.joined(Nat.is_le(B.tlen(stand_sk(sk, outs, w)), m), sites_low(m, all_sites(sk, outs, r)),
        A.le_trans(B.tlen(stand_sk(sk, outs, w)), crowd(B.tlen(sk), ins_len(w), outs_len(outs)), m, stand_len(sk, outs, w),
          (%Equal.sym(Nat, ins_len(w), n, e) : M.Yes(Nat.is_le(crowd(B.tlen(sk), _, outs_len(outs)), m))
           le)),
        sites_fit(sk, outs, r, n, m, t, le))

def bare_len(sk: +List<B.Tile>) -> {rows_len(B.no_rows(sk)) == B.tlen(sk) : Nat}:
  match sk:
    case Nil{}:
      {==}
    case Con{t, +r}:
      A.succ_cong(rows_len(B.no_rows(r)), B.tlen(r), bare_len(r))

def bare_ok(+m: Nat, sk: +List<B.Tile>) -> M.Yes(rows_ok(m, B.no_rows(sk))):
  match sk:
    case Nil{}:
      {==}
    case Con{t, +r}:
      bare_ok(m, r)

def bare_state_ok(+m: Nat, sks: +List<+List<B.Tile>>, +low: M.Yes(sites_low(m, sks))) -> M.Yes(states_ok(m, bare_state(sks))):
  match sks:
    case Nil{}:
      {==}
    case Con{+sk, +r}:
      M.joined(table_ok(m, m, B.no_rows(sk)), states_ok(m, bare_state(r)),
        M.joined(Nat.is_le(rows_len(B.no_rows(sk)), m), rows_ok(m, B.no_rows(sk)),
          (%Equal.sym(Nat, rows_len(B.no_rows(sk)), B.tlen(sk), bare_len(sk)) : M.Yes(Nat.is_le(_, m))
           M.left(Nat.is_le(B.tlen(sk), m), sites_low(m, r), low)),
          bare_ok(m, sk)),
        bare_state_ok(m, r, M.right(Nat.is_le(B.tlen(sk), m), sites_low(m, r), low)))

# ---- Shorter lists change no run ----

def shorn_spot(s: Maybe<&2, B.Spot>) -> Maybe<&2, B.Spot>:
  match s:
    case None{}:
      None{}
    case Some{B.Spot{k, t}}:
      Some{B.Spot{k, shorn(t)}}

def shorn_hit(yes: Bool, k: Nat, t: B.Tile, -f: Maybe<&2, B.Spot>, -g: Maybe<&2, B.Spot>, e: {shorn_spot(f) == g : Maybe<&2, B.Spot>}) ->
    {shorn_spot(B.hit(yes, k, t, u => f)) == B.hit(yes, k, shorn(t), u => g) : Maybe<&2, B.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def shorn_covers(t: B.Tile, +x: Nat, +y: Nat) -> {B.covers(t, x, y) == B.covers(shorn(t), x, y) : Bool}:
  match t:
    case B.Tile{b, tx, ty, rot, item, to, links}:
      {==}

def shorn_find(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) -> {shorn_spot(B.find(ts, k, x, y)) == B.find(shorns(ts), k, x, y) : Maybe<&2, B.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %shorn_covers(t, x, y) : {shorn_spot(B.find(t <> r, k, x, y)) == B.hit(_, k, shorn(t), u => B.find(shorns(r), 1n+k, x, y)) : Maybe<&2, B.Spot>}
      shorn_hit(B.covers(t, x, y), k, t, B.find(r, 1n+k, x, y), B.find(shorns(r), 1n+k, x, y), shorn_find(r, 1n+k, x, y))

def shorn_link(s: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) ->
    {B.link_hit(s, b, x, y, tx, ty) == B.link_hit(shorn_spot(s), b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{qb, qx, qy, qrot, qitem, qto, qlinks}}}:
      {==}

def shorn_way(+ps: +List<B.Tile>, t: B.Tile) -> {B.link_way(ps, t) == B.link_way(shorns(ps), shorn(t)) : Maybe<&2, B.Way>}:
  match t:
    case B.Tile{+b, +x, +y, rot, item, to, links}:
      match to:
        case None{}:
          {==}
        case Some{Game.Link{+tx, +ty}}:
          %shorn_find(ps, 0n, tx, ty) : {B.link_hit(B.find(ps, 0n, tx, ty), b, x, y, tx, ty) == B.link_hit(_, b, x, y, tx, ty) : Maybe<&2, B.Way>}
          shorn_link(B.find(ps, 0n, tx, ty), b, x, y, tx, ty)

def shorn_ways(qs: +List<B.Tile>, +ps: +List<B.Tile>) -> {ways(qs, ps) == ways(shorns(qs), shorns(ps)) : +List<Maybe<&2, B.Way>>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %shorn_way(ps, t) : {ways(t <> r, ps) == _ <> ways(shorns(r), shorns(ps)) : +List<Maybe<&2, B.Way>>}
      %shorn_ways(r, ps) : {ways(t <> r, ps) == B.link_way(ps, t) <> _ : +List<Maybe<&2, B.Way>>}
      {==}

def shorns_cat(as: +List<B.Tile>, +bs: +List<B.Tile>) -> {shorns(List.append(&2, B.Tile, as, bs)) == List.append(&2, B.Tile, shorns(as), shorns(bs)) : +List<B.Tile>}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => shorn(a) <> z, shorns(List.append(&2, B.Tile, r, bs)), List.append(&2, B.Tile, shorns(r), shorns(bs)), shorns_cat(r, bs))

def shorns_shift(ts: +List<B.Tile>) -> {shorns(B.shift(ts)) == B.shift(shorns(ts)) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +item, +to, links}, +r}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => B.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), Nil{}} <> z, shorns(B.shift(r)), B.shift(shorns(r)), shorns_shift(r))

def shorn_skel(ts: +List<B.Tile>) -> {skels(shorns(ts)) == skels(ts) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +item, +to, links}, +r}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => skel(B.Tile{b, x, y, rot, item, to, Nil{}}) <> z, skels(shorns(r)), skels(r), shorn_skel(r))

def skels_shorn(+us: +List<B.Tile>, +vs: +List<B.Tile>, +e: {shorns(us) == shorns(vs) : +List<B.Tile>}) -> {skels(us) == skels(vs) : +List<B.Tile>}:
  %shorn_skel(us) : {_ == skels(vs) : +List<B.Tile>}
  %shorn_skel(vs) : {skels(shorns(us)) == _ : +List<B.Tile>}
  Equal.cong(+List<B.Tile>, +List<B.Tile>, z => skels(z), shorns(us), shorns(vs), e)

# The print's own blocks on a site, without links.
def core(+us: +List<B.Tile>) -> +List<B.Tile>:
  skels(B.shift(us))

def stand_shorn(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +e: {shorns(us) == shorns(vs) : +List<B.Tile>},
  +k: {core(us) == core(vs) : +List<B.Tile>}) -> {shorns(standing(us, ins, outs)) == shorns(standing(vs, ins, outs)) : +List<B.Tile>}:
  +end = shorns(standing(us, ins, outs))
  %k : {end == shorns(List.append(&2, B.Tile, B.shift(vs), around(_, ins, outs))) : +List<B.Tile>}
  +ar = around(core(us), ins, outs)
  %Equal.sym(+List<B.Tile>, shorns(List.append(&2, B.Tile, B.shift(vs), ar)), List.append(&2, B.Tile, shorns(B.shift(vs)), shorns(ar)), shorns_cat(B.shift(vs), ar)) :
    {end == _ : +List<B.Tile>}
  %Equal.sym(+List<B.Tile>, shorns(B.shift(vs)), B.shift(shorns(vs)), shorns_shift(vs)) : {end == List.append(&2, B.Tile, _, shorns(ar)) : +List<B.Tile>}
  %e : {end == List.append(&2, B.Tile, B.shift(_), shorns(ar)) : +List<B.Tile>}
  %shorns_shift(us) : {end == List.append(&2, B.Tile, _, shorns(ar)) : +List<B.Tile>}
  shorns_cat(B.shift(us), ar)

def ways_brief(+ps: +List<B.Tile>, +qs: +List<B.Tile>, +e: {shorns(ps) == shorns(qs) : +List<B.Tile>}) -> {ways(ps, ps) == ways(qs, qs) : +List<Maybe<&2, B.Way>>}:
  %Equal.sym(+List<Maybe<&2, B.Way>>, ways(qs, qs), ways(shorns(qs), shorns(qs)), shorn_ways(qs, qs)) : {ways(ps, ps) == _ : +List<Maybe<&2, B.Way>>}
  %e : {ways(ps, ps) == ways(_, _) : +List<Maybe<&2, B.Way>>}
  shorn_ways(ps, ps)

def wire_cat(as: +List<B.Tile>, +bs: +List<B.Tile>, +k: Nat, +sk: +List<B.Tile>, +rs: +List<B.Row>) ->
    {wire_in(List.append(&2, B.Tile, as, bs), k, sk, rs) == wire_in(bs, Nat.add(B.tlen(as), k), sk, wire_in(as, k, sk, rs)) : +List<B.Row>}:
  match as:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +rs1 = B.wire_one(B.node_of(t), sk, rs, k, skel(t))
      %A.add_succ(B.tlen(r), k) : {wire_in(List.append(&2, B.Tile, r, bs), 1n+k, sk, rs1) == wire_in(bs, _, sk, wire_in(r, 1n+k, sk, rs1)) : +List<B.Row>}
      wire_cat(r, bs, 1n+k, sk, rs1)

def wires_split(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) ->
    {wires(standing(us, ins, outs)) == wire_in(around(core(us), ins, outs), Nat.add(B.tlen(core(us)), 0n), stand_sk(core(us), outs, ins),
      wire_in(B.shift(us), 0n, stand_sk(core(us), outs, ins), B.no_rows(stand_sk(core(us), outs, ins)))) : +List<B.Row>}:
  +ps = standing(us, ins, outs)
  +ar = around(core(us), ins, outs)
  +sk = stand_sk(core(us), outs, ins)
  %Equal.sym(+List<B.Row>, wires(ps), wire_in(ps, 0n, skels(ps), B.no_rows(skels(ps))), wires_in(ps)) :
    {_ == wire_in(ar, Nat.add(B.tlen(core(us)), 0n), sk, wire_in(B.shift(us), 0n, sk, B.no_rows(sk))) : +List<B.Row>}
  %Equal.sym(+List<B.Tile>, skels(ps), sk, app_sk(B.shift(us), ar)) :
    {wire_in(ps, 0n, _, B.no_rows(_)) == wire_in(ar, Nat.add(B.tlen(core(us)), 0n), sk, wire_in(B.shift(us), 0n, sk, B.no_rows(sk))) : +List<B.Row>}
  %len_sk(B.shift(us)) : {wire_in(ps, 0n, sk, B.no_rows(sk)) == wire_in(ar, Nat.add(_, 0n), sk, wire_in(B.shift(us), 0n, sk, B.no_rows(sk))) : +List<B.Row>}
  wire_cat(B.shift(us), ar, 0n, sk, B.no_rows(sk))

def site_all(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> +List<+List<B.Tile>>:
  all_sites(core(us), outs, speeds(ins))

# The two prints give the same joint state.
def Joined(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Data:
  {joint(vs, 0n, site_all(us, ins, outs), bare_state(site_all(us, ins, outs))) == joint(us, 0n, site_all(us, ins, outs), bare_state(site_all(us, ins, outs))) : State()}

def core_same(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Joined(us, vs, ins, outs), +sk: +List<B.Tile>,
  h: Placed(site_all(us, ins, outs), sk)) ->
    {wire_in(B.shift(us), 0n, sk, B.no_rows(sk)) == wire_in(B.shift(vs), 0n, sk, B.no_rows(sk)) : +List<B.Row>}:
  (+n, +s) = h
  +sks = site_all(us, ins, outs)
  +end = joint(us, 0n, sks, bare_state(sks))
  seen_one(sks, end, n, sk, wire_in(B.shift(us), 0n, sk, B.no_rows(sk)), wire_in(B.shift(vs), 0n, sk, B.no_rows(sk)),
    seen_joint(n, us, 0n, sks, bare_state(sks), sk, B.no_rows(sk), s),
    (%j : Seen(n, sks, _, sk, wire_in(B.shift(vs), 0n, sk, B.no_rows(sk)))
     seen_joint(n, vs, 0n, sks, bare_state(sks), sk, B.no_rows(sk), s)))

def site_of_rates(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +rs: +List<Rate.Rate>) ->
    Placed(site_all(us, ins, outs), stand_sk(core(us), outs, L.refit(ins, rs))):
  %around_paced(core(us), L.refit(ins, rs), outs) : Placed(site_all(us, ins, outs), List.append(&2, B.Tile, core(us), skels(_)))
  site_seen(core(us), outs, speeds(ins), paced(L.refit(ins, rs)), in_speeds_refit(ins, rs))

def wires_brief(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Joined(us, vs, ins, outs),
  +k: {core(us) == core(vs) : +List<B.Tile>}, +rs: +List<Rate.Rate>) ->
    {wires(standing(us, L.refit(ins, rs), outs)) == wires(standing(vs, L.refit(ins, rs), outs)) : +List<B.Row>}:
  +now = L.refit(ins, rs)
  +sk = stand_sk(core(us), outs, now)
  +n = Nat.add(B.tlen(core(us)), 0n)
  +ar = around(core(us), now, outs)
  +end = wires(standing(us, now, outs))
  %Equal.sym(+List<B.Row>, wires(standing(vs, now, outs)), wire_in(around(core(vs), now, outs), Nat.add(B.tlen(core(vs)), 0n), stand_sk(core(vs), outs, now),
      wire_in(B.shift(vs), 0n, stand_sk(core(vs), outs, now), B.no_rows(stand_sk(core(vs), outs, now)))), wires_split(vs, now, outs)) :
    {end == _ : +List<B.Row>}
  %k : {end == wire_in(around(_, now, outs), Nat.add(B.tlen(_), 0n), stand_sk(_, outs, now),
      wire_in(B.shift(vs), 0n, stand_sk(_, outs, now), B.no_rows(stand_sk(_, outs, now)))) : +List<B.Row>}
  %core_same(us, vs, ins, outs, j, sk, site_of_rates(us, ins, outs, rs)) : {end == wire_in(ar, n, sk, _) : +List<B.Row>}
  wires_split(us, now, outs)

def alike_brief(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +e: {shorns(vs) == shorns(us) : +List<B.Tile>},
  +j: Joined(us, vs, ins, outs), +k: {core(us) == core(vs) : +List<B.Tile>}, +rs: +List<Rate.Rate>) -> Alike(us, vs, L.refit(ins, rs), outs):
  +now = L.refit(ins, rs)
  (ways_brief(standing(us, now, outs), standing(vs, now, outs), stand_shorn(us, vs, now, outs, Equal.sym(+List<B.Tile>, shorns(vs), shorns(us), e), k)),
   wires_brief(us, vs, ins, outs, j, k, rs))

# Links with the same joint state give the same runs.
def same_brief(+w: Nat, +h: Nat, +us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>,
  +e: {shorns(vs) == shorns(us) : +List<B.Tile>}, +j: Joined(us, vs, ins, outs)) -> Same(mk(w, h, us, ins, outs, gs), mk(w, h, vs, ins, outs, gs)):
  +sk = {skels_shorn(us, vs, Equal.sym(+List<B.Tile>, shorns(vs), shorns(us), e)) : {skels(us) == skels(vs) : +List<B.Tile>}}
  same_twin(w, h, us, vs, ins, outs, gs, sk, +rs => alike_brief(us, vs, ins, outs, e, j, skels_shift(us, vs, sk), rs))

# ---- What legality says about a print ----

def filled_some(ts: +List<B.Tile>, e: M.Yes(Nat.is_lt(0n, B.smelters(ts)))) -> M.Yes(Pl.filled(ts)):
  match ts:
    case Nil{}:
      e
    case Con{t, r}:
      {==}

def Facts(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +coal: Rate.Rate, +sand: Rate.Rate, +k: Nat) -> Type:
  M.Yes(Pl.filled(ts)) & M.Yes(B.inlets_ok(ins, ts, B.bounds(ts))) & M.Yes(B.outlets_ok(outs, ts, B.bounds(ts))) & M.Yes(B.all_nodes(gs, ts)) &
    M.Yes(B.apart(ts)) & M.Yes(B.apart(E.sinks(outs, B.shift(ts)))) & M.Yes(B.minimal(B.inlets_of(ins, M.Coal{}), M.share(coal, k))) &
    M.Yes(B.minimal(B.inlets_of(ins, M.Sand{}), M.share(sand, k)))

def facts(+wanted: Rate.Rate, +coal: Rate.Rate, +sand: Rate.Rate, +k: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>,
  +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +all: M.Yes(L.legal(mk(w, h, ts, ins, outs, gs), M.split(Rate.Request{wanted, coal, sand}, k)))) ->
    Facts(ts, ins, outs, gs, coal, sand, k):
  +d = {mk(w, h, ts, ins, outs, gs) : B.Design}
  +q = {M.split(Rate.Request{wanted, coal, sand}, k) : Rate.Request}
  +ok = {M.left(B.legal(d, q), L.enough(ins, M.Coal{}, L.use(q, M.Coal{})) && L.enough(ins, M.Sand{}, L.use(q, M.Sand{})), all) : M.Yes(B.legal(d, q))}
  +b = B.bounds(ts)
  +pl = {M.left(B.placed(d), B.ports_ok(d, q), ok) : M.Yes(B.placed(d))}
  +po = {M.right(B.placed(d), B.ports_ok(d, q), ok) : M.Yes(B.ports_ok(d, q))}
  +site = {M.right(B.all_modelled(ts), B.apart(B.places_of(B.site(d))), pl) : M.Yes(B.apart(B.places_of(B.site(d))))}
  +us = B.shift(ts)
  +ld = B.leads(ins, us, B.tlen(us))
  +dr = B.drains(outs, us)
  +t3 = List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))
  +t2 = List.append(&2, B.Tile, B.drain_extra(dr), t3)
  +t1 = List.append(&2, B.Tile, B.extra_of(ld), t2)
  +voids = E.apart_back(B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr), E.apart_back(B.drain_extra(dr), t3,
    E.apart_back(B.extra_of(ld), t2, E.apart_back(us, t1, site))))
  +c1 = Nat.is_lt(0n, B.smelters(ts))
  +c2 = B.some_outlet(outs)
  +c3 = B.inlets_ok(ins, ts, b)
  +c4 = B.outlets_ok(outs, ts, b)
  +c5 = Rate.is_le(P.total(ins, M.Coal{}), M.share(coal, k))
  +c6 = Rate.is_le(P.total(ins, M.Sand{}), M.share(sand, k))
  +c7 = B.minimal(B.inlets_of(ins, M.Coal{}), M.share(coal, k))
  +c8 = B.minimal(B.inlets_of(ins, M.Sand{}), M.share(sand, k))
  +c9 = B.some_link(gs)
  +c10 = P.distinct(gs)
  +c11 = B.all_nodes(gs, ts)
  +p1 = M.right(B.box_ok(b), c1 && (c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))))))), po)
  +p2 = M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11)))))))), p1)
  +p3 = M.right(c2, c3 && (c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))))), p2)
  +p4 = M.right(c3, c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11)))))), p3)
  +p5 = M.right(c4, c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))), p4)
  +p6 = M.right(c5, c6 && (c7 && (c8 && (c9 && (c10 && c11)))), p5)
  +p7 = M.right(c6, c7 && (c8 && (c9 && (c10 && c11))), p6)
  +p8 = M.right(c7, c8 && (c9 && (c10 && c11)), p7)
  +p9 = M.right(c8, c9 && (c10 && c11), p8)
  +p10 = M.right(c9, c10 && c11, p9)
  (filled_some(ts, M.left(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11)))))))), p1)),
   M.left(c3, c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11)))))), p3),
   M.left(c4, c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))), p4),
   M.right(c10, c11, p10),
   E.apart_unshift(ts, E.apart_front(us, t1, site)),
   (%E.sinks_are(outs, us) : M.Yes(B.apart(_)); voids),
   M.left(c7, c8 && (c9 && (c10 && c11)), p7),
   M.left(c8, c9 && (c10 && c11), p8))

# ---- The tight box moves along ----

def slide_go(l: Nat, o: Nat, r: Nat, p: Nat, +dx: Nat, +dy: Nat) -> B.Bounds:
  B.Bounds{Nat.add(dx, l), Nat.add(dy, o), Nat.add(dx, r), Nat.add(dy, p)}

def slide(b: B.Bounds, dx: Nat, dy: Nat) -> B.Bounds:
  match b:
    case B.Bounds{l, o, r, p}:
      slide_go(l, o, r, p, dx, dy)

def slide_zero(b: B.Bounds) -> {slide(b, 0n, 0n) == b : B.Bounds}:
  match b:
    case B.Bounds{l, o, r, p}:
      {==}

def slide_y(b: B.Bounds, -k: Nat) -> {slide(b, 0n, 1n+k) == Pl.up_bounds(slide(b, 0n, k), False{}, True{}) : B.Bounds}:
  match b:
    case B.Bounds{l, o, r, p}:
      {==}

def slide_x(b: B.Bounds, -k: Nat, -dy: Nat) -> {slide(b, 1n+k, dy) == Pl.up_bounds(slide(b, k, dy), True{}, False{}) : B.Bounds}:
  match b:
    case B.Bounds{l, o, r, p}:
      {==}

def filled_move(ts: +List<B.Tile>, -dx: Nat, -dy: Nat, e: M.Yes(Pl.filled(ts))) -> M.Yes(Pl.filled(Pl.move_tiles(ts, dx, dy))):
  match ts:
    case Nil{}:
      e
    case Con{t, r}:
      {==}

def bounds_slide(dx: Nat, dy: Nat, +ts: +List<B.Tile>, +f: M.Yes(Pl.filled(ts))) -> {slide(B.bounds(ts), dx, dy) == B.bounds(Pl.move_tiles(ts, dx, dy)) : B.Bounds}:
  match dx:
    case 0n:
      match dy:
        case 0n:
          %Equal.sym(+List<B.Tile>, Pl.move_tiles(ts, 0n, 0n), ts, Pl.z_tiles(ts)) : {slide(B.bounds(ts), 0n, 0n) == B.bounds(_) : B.Bounds}
          slide_zero(B.bounds(ts))
        case 1n++p:
          %Pl.y_tiles(ts, p) : {slide(B.bounds(ts), 0n, 1n+p) == B.bounds(_) : B.Bounds}
          %Pl.bounds_up(Pl.move_tiles(ts, 0n, p), False{}, True{}, filled_move(ts, 0n, p, f)) : {slide(B.bounds(ts), 0n, 1n+p) == _ : B.Bounds}
          %bounds_slide(0n, p, ts, f) : {slide(B.bounds(ts), 0n, 1n+p) == Pl.up_bounds(_, False{}, True{}) : B.Bounds}
          slide_y(B.bounds(ts), p)
    case 1n++p:
      +dy = dy
      %Pl.x_tiles(ts, p, dy) : {slide(B.bounds(ts), 1n+p, dy) == B.bounds(_) : B.Bounds}
      %Pl.bounds_up(Pl.move_tiles(ts, p, dy), True{}, False{}, filled_move(ts, p, dy, f)) : {slide(B.bounds(ts), 1n+p, dy) == _ : B.Bounds}
      %bounds_slide(p, dy, ts, f) : {slide(B.bounds(ts), 1n+p, dy) == Pl.up_bounds(_, True{}, False{}) : B.Bounds}
      slide_x(B.bounds(ts), p, dy)

def side_l(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, o, r, p}:
      l

def side_o(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, o, r, p}:
      o

def side_r(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, o, r, p}:
      r

def side_p(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, o, r, p}:
      p

def slide_one(b: B.Bounds, c: B.Bounds, +dx: Nat, +dy: Nat, +e: {slide(b, dx, dy) == slide(c, dx, dy) : B.Bounds}) -> {b == c : B.Bounds}:
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      match c:
        case B.Bounds{+l2, +o2, +r2, +p2}:
          +x = slide(B.Bounds{l, o, r, p}, dx, dy)
          +y = slide(B.Bounds{l2, o2, r2, p2}, dx, dy)
          %A.add_cancel_l(dx, l, l2, Equal.cong(B.Bounds, Nat, z => side_l(z), x, y, e)) : {B.Bounds{l, o, r, p} == B.Bounds{_, o2, r2, p2} : B.Bounds}
          %A.add_cancel_l(dy, o, o2, Equal.cong(B.Bounds, Nat, z => side_o(z), x, y, e)) : {B.Bounds{l, o, r, p} == B.Bounds{l, _, r2, p2} : B.Bounds}
          %A.add_cancel_l(dx, r, r2, Equal.cong(B.Bounds, Nat, z => side_r(z), x, y, e)) : {B.Bounds{l, o, r, p} == B.Bounds{l, o, _, p2} : B.Bounds}
          %A.add_cancel_l(dy, p, p2, Equal.cong(B.Bounds, Nat, z => side_p(z), x, y, e)) : {B.Bounds{l, o, r, p} == B.Bounds{l, o, r, _} : B.Bounds}
          {==}

def end4(+l: Nat, +r: Nat, +le: M.Yes(Nat.is_le(l, r))) -> {Nat.add(l, 4n+Nat.sub(r, l)) == 4n+r : Nat}:
  %Equal.sym(Nat, Nat.add(l, 4n+Nat.sub(r, l)), 4n+Nat.add(l, Nat.sub(r, l)), A.add_left_comm(l, 4n, Nat.sub(r, l))) : {_ == 4n+r : Nat}
  %Equal.sym(Nat, Nat.add(l, Nat.sub(r, l)), r, A.add_sub_of_le(l, r, le)) : {4n+_ == 4n+r : Nat}
  {==}

# The corner box, moved to where the print's box was.
def corner_slide(+l: Nat, +o: Nat, +r: Nat, +p: Nat, +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p))) ->
    {slide(B.Bounds{4n, 4n, 4n+Nat.sub(r, l), 4n+Nat.sub(p, o)}, l, o) == B.Bounds{4n+l, 4n+o, 4n+r, 4n+p} : B.Bounds}:
  +end = {B.Bounds{4n+l, 4n+o, 4n+r, 4n+p} : B.Bounds}
  %A.add_comm(4n, l) : {B.Bounds{_, Nat.add(o, 4n), Nat.add(l, 4n+Nat.sub(r, l)), Nat.add(o, 4n+Nat.sub(p, o))} == end : B.Bounds}
  %A.add_comm(4n, o) : {B.Bounds{4n+l, _, Nat.add(l, 4n+Nat.sub(r, l)), Nat.add(o, 4n+Nat.sub(p, o))} == end : B.Bounds}
  %Equal.sym(Nat, Nat.add(l, 4n+Nat.sub(r, l)), 4n+r, end4(l, r, a)) : {B.Bounds{4n+l, 4n+o, _, Nat.add(o, 4n+Nat.sub(p, o))} == end : B.Bounds}
  %Equal.sym(Nat, Nat.add(o, 4n+Nat.sub(p, o)), 4n+p, end4(o, p, b)) : {B.Bounds{4n+l, 4n+o, 4n+r, _} == end : B.Bounds}
  {==}

# ---- After pulling, everything is right of and above the box's corner ----

def le_off(+k: Nat, +l: Nat, +x: Nat, +e: M.Yes(Nat.is_le(Nat.add(k, l), x))) -> M.Yes(Nat.is_le(l, x)):
  A.le_trans(l, Nat.add(k, l), x, A.le_add_l(k, l), e)

def pulled_past(+l: Nat, +o: Nat, +r: Nat, +p: Nat, k: Game.Link, +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p))) ->
    M.Yes(Pl.link_past(pull_link(B.Bounds{l, o, r, p}, k), l, o)):
  match k:
    case Game.Link{+x, +y}:
      M.joined(Nat.is_le(l, pull(l, r, x)), Nat.is_le(o, pull(o, p, y)), pull_low(l, r, x, Nat.is_lt(x, l), Nat.is_lt(r, x), {==}, a),
        pull_low(o, p, y, Nat.is_lt(y, o), Nat.is_lt(p, y), {==}, b))

def pulled_links_past(+l: Nat, +o: Nat, +r: Nat, +p: Nat, ks: +List<Game.Link>, +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p))) ->
    M.Yes(Pl.links_past(pull_links(B.Bounds{l, o, r, p}, ks), l, o)):
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +rest}:
      M.joined(Pl.link_past(pull_link(B.Bounds{l, o, r, p}, k), l, o), Pl.links_past(pull_links(B.Bounds{l, o, r, p}, rest), l, o),
        pulled_past(l, o, r, p, k, a, b), pulled_links_past(l, o, r, p, rest, a, b))

def pulled_to_past(+l: Nat, +o: Nat, +r: Nat, +p: Nat, to: Maybe<&2, Game.Link>, +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p))) ->
    M.Yes(Pl.to_past(pull_to(B.Bounds{l, o, r, p}, to), l, o)):
  match to:
    case None{}:
      {==}
    case Some{+k}:
      pulled_past(l, o, r, p, k, a, b)

def box_past(+l: Nat, +o: Nat, +r: Nat, +p: Nat, +x: Nat, +y: Nat, +i: M.Yes(E.in_box(B.Bounds{4n+l, 4n+o, r, p}, x, y))) -> M.Yes(Pl.past_corner(l, o, x, y)):
  +i1 = M.left(Nat.is_le(4n+l, x) && Nat.is_le(4n+o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
  M.joined(Nat.is_le(l, x), Nat.is_le(o, y), le_off(4n, l, x, M.left(Nat.is_le(4n+l, x), Nat.is_le(4n+o, y), i1)),
    le_off(4n, o, y, M.right(Nat.is_le(4n+l, x), Nat.is_le(4n+o, y), i1)))

def pulled_tiles_past(+l: Nat, +o: Nat, +r: Nat, +p: Nat, +rr: Nat, +pp: Nat, ts: +List<B.Tile>, +a: M.Yes(Nat.is_le(l, rr)), +b: M.Yes(Nat.is_le(o, pp)),
  +h: M.Yes(E.all_held(ts, B.Bounds{4n+l, 4n+o, r, p}))) -> M.Yes(Pl.tiles_past(pull_tiles(B.Bounds{l, o, rr, pp}, ts), l, o)):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+k, +x, +y, +rot, +item, +to, +links}, +rest}:
      +t = {B.Tile{k, x, y, rot, item, to, links} : B.Tile}
      +v = {B.Bounds{l, o, rr, pp} : B.Bounds}
      +c = {B.Bounds{4n+l, 4n+o, r, p} : B.Bounds}
      M.joined(Pl.tile_past(pull_tile(v, t), l, o), Pl.tiles_past(pull_tiles(v, rest), l, o),
        M.joined(Pl.past_corner(l, o, x, y), Pl.to_past(pull_to(v, to), l, o) && Pl.links_past(pull_links(v, links), l, o),
          box_past(l, o, r, p, x, y, E.held_box(c, k, x, y, rot, item, to, links, M.left(E.held(c, t), E.all_held(rest, c), h))),
          M.joined(Pl.to_past(pull_to(v, to), l, o), Pl.links_past(pull_links(v, links), l, o), pulled_to_past(l, o, rr, pp, to, a, b),
            pulled_links_past(l, o, rr, pp, links, a, b))),
        pulled_tiles_past(l, o, r, p, rr, pp, rest, a, b, M.right(E.held(c, t), E.all_held(rest, c), h)))

def ins_in_past(ins: +List<P.Inlet>, +l: Nat, +o: Nat, +r: Nat, +p: Nat, +h: M.Yes(ins_in(ins, B.Bounds{4n+l, 4n+o, r, p}))) -> M.Yes(Pl.ins_past(ins, l, o)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, from, item, rate}, +rest}:
      +c = {B.Bounds{4n+l, 4n+o, r, p} : B.Bounds}
      M.joined(Pl.past_corner(l, o, x, y), Pl.ins_past(rest, l, o), box_past(l, o, r, p, x, y, M.left(E.in_box(c, x, y), ins_in(rest, c), h)),
        ins_in_past(rest, l, o, r, p, M.right(E.in_box(c, x, y), ins_in(rest, c), h)))

def outs_in_past(outs: +List<P.Outlet>, +l: Nat, +o: Nat, +r: Nat, +p: Nat, +h: M.Yes(outs_in(outs, B.Bounds{4n+l, 4n+o, r, p}))) -> M.Yes(Pl.outs_past(outs, l, o)):
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, dir}, +rest}:
      +c = {B.Bounds{4n+l, 4n+o, r, p} : B.Bounds}
      M.joined(Pl.past_corner(l, o, x, y), Pl.outs_past(rest, l, o), box_past(l, o, r, p, x, y, M.left(E.in_box(c, x, y), outs_in(rest, c), h)),
        outs_in_past(rest, l, o, r, p, M.right(E.in_box(c, x, y), outs_in(rest, c), h)))

def grid_past(gs: +List<Game.Link>, +ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +p: Nat, +h: M.Yes(E.all_held(ts, B.Bounds{4n+l, 4n+o, r, p})),
  +ok: M.Yes(B.all_nodes(gs, ts))) -> M.Yes(Pl.links_past(gs, l, o)):
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +rest}:
      +one = B.is_some(B.is_node_spot(B.find(ts, 0n, x, y)))
      M.joined(Pl.past_corner(l, o, x, y), Pl.links_past(rest, l, o),
        box_past(l, o, r, p, x, y, E.found_box(ts, 0n, x, y, B.Bounds{4n+l, 4n+o, r, p}, h, E.node_spot(B.find(ts, 0n, x, y), M.left(one, B.all_nodes(rest, ts), ok)))),
        grid_past(rest, ts, l, o, r, p, h, M.right(one, B.all_nodes(rest, ts), ok)))

# ---- And near the box, once it is in the corner ----

def sub_zero(x: Nat) -> {Nat.sub(x, 0n) == x : Nat}:
  match x:
    case 0n:
      {==}
    case 1n+k:
      {==}

def lt_more(+r: Nat) -> M.Yes(Nat.is_lt(8n+r, 12n+r)):
  A.lt_le_trans(r, 1n+r, 4n+r, A.lt_succ(r), A.le_add_l(3n, 1n+r))

def near_sub(l: Nat, x: Nat, r: Nat, +a: M.Yes(Nat.is_le(x, 8n+r)), +b: M.Yes(Nat.is_le(l, r))) -> M.Yes(Nat.is_lt(Nat.sub(x, l), 12n+Nat.sub(r, l))):
  match l x r:
    case 0n +x +r:
      %Equal.sym(Nat, Nat.sub(x, 0n), x, sub_zero(x)) : M.Yes(Nat.is_lt(_, 12n+Nat.sub(r, 0n)))
      %Equal.sym(Nat, Nat.sub(r, 0n), r, sub_zero(r)) : M.Yes(Nat.is_lt(x, 12n+_))
      A.le_lt_trans(x, 8n+r, 12n+r, a, lt_more(r))
    case 1n+k 0n r:
      {==}
    case 1n+k 1n+x 0n:
      Empty.absurd(M.Yes(Nat.is_lt(Nat.sub(1n+x, 1n+k), 12n+Nat.sub(0n, 1n+k))), M.clash(b))
    case 1n+k 1n+x 1n+r:
      near_sub(k, x, r, a, b)

def pulled_near(+l: Nat, +o: Nat, +r: Nat, +p: Nat, k: Game.Link, +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p))) ->
    M.Yes(E.near(Pl.back_link(pull_link(B.Bounds{l, o, 8n+r, 8n+p}, k), l, o), 12n+Nat.sub(r, l), 12n+Nat.sub(p, o))):
  match k:
    case Game.Link{+x, +y}:
      M.joined(Nat.is_lt(Nat.sub(pull(l, 8n+r, x), l), 12n+Nat.sub(r, l)), Nat.is_lt(Nat.sub(pull(o, 8n+p, y), o), 12n+Nat.sub(p, o)),
        near_sub(l, pull(l, 8n+r, x), r, pull_high(l, 8n+r, x, Nat.is_lt(x, l), Nat.is_lt(8n+r, x), {==}, A.le_trans(l, r, 8n+r, a, A.le_add_l(8n, r))), a),
        near_sub(o, pull(o, 8n+p, y), p, pull_high(o, 8n+p, y, Nat.is_lt(y, o), Nat.is_lt(8n+p, y), {==}, A.le_trans(o, p, 8n+p, b, A.le_add_l(8n, p))), b))

def pulled_links_near(+l: Nat, +o: Nat, +r: Nat, +p: Nat, ks: +List<Game.Link>, +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p))) ->
    M.Yes(E.all_near(Pl.back_links(pull_links(B.Bounds{l, o, 8n+r, 8n+p}, ks), l, o), 12n+Nat.sub(r, l), 12n+Nat.sub(p, o))):
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +rest}:
      M.joined(E.near(Pl.back_link(pull_link(B.Bounds{l, o, 8n+r, 8n+p}, k), l, o), 12n+Nat.sub(r, l), 12n+Nat.sub(p, o)),
        E.all_near(Pl.back_links(pull_links(B.Bounds{l, o, 8n+r, 8n+p}, rest), l, o), 12n+Nat.sub(r, l), 12n+Nat.sub(p, o)),
        pulled_near(l, o, r, p, k, a, b), pulled_links_near(l, o, r, p, rest, a, b))

def pulled_to_near(+l: Nat, +o: Nat, +r: Nat, +p: Nat, to: Maybe<&2, Game.Link>, +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p))) ->
    M.Yes(E.target_ok(Pl.back_to(pull_to(B.Bounds{l, o, 8n+r, 8n+p}, to), l, o), 12n+Nat.sub(r, l), 12n+Nat.sub(p, o))):
  match to:
    case None{}:
      {==}
    case Some{+k}:
      pulled_near(l, o, r, p, k, a, b)

def pulled_close(+l: Nat, +o: Nat, +r: Nat, +p: Nat, ts: +List<B.Tile>, +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p))) ->
    M.Yes(all_close(Pl.back_tiles(pull_tiles(B.Bounds{l, o, 8n+r, 8n+p}, ts), l, o), 12n+Nat.sub(r, l), 12n+Nat.sub(p, o))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+k, +x, +y, +rot, +item, +to, +links}, +rest}:
      +t = {B.Tile{k, x, y, rot, item, to, links} : B.Tile}
      +v = {B.Bounds{l, o, 8n+r, 8n+p} : B.Bounds}
      +X = {12n+Nat.sub(r, l) : Nat}
      +Y = {12n+Nat.sub(p, o) : Nat}
      M.joined(close(Pl.back_tile(pull_tile(v, t), l, o), X, Y), all_close(Pl.back_tiles(pull_tiles(v, rest), l, o), X, Y),
        M.joined(E.target_ok(Pl.back_to(pull_to(v, to), l, o), X, Y), E.all_near(Pl.back_links(pull_links(v, links), l, o), X, Y),
          pulled_to_near(l, o, r, p, to, a, b), pulled_links_near(l, o, r, p, links, a, b)),
        pulled_close(l, o, r, p, rest, a, b))

# ---- Costs ----

def items_sk(ts: +List<B.Tile>) -> {E.items(ts) == E.items(skels(ts)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+k, x, y, rot, item, to, links}, +rest}:
      Equal.cong(Nat, Nat, z => Nat.add(B.cost(k), z), E.items(rest), E.items(skels(rest)), items_sk(rest))

def items_move(ts: +List<B.Tile>, +dx: Nat, +dy: Nat) -> {E.items(ts) == E.items(Pl.move_tiles(ts, dx, dy)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+k, x, y, rot, item, to, links}, +rest}:
      Equal.cong(Nat, Nat, z => Nat.add(B.cost(k), z), E.items(rest), E.items(Pl.move_tiles(rest, dx, dy)), items_move(rest, dx, dy))

def items_back(ts: +List<B.Tile>, +dx: Nat, +dy: Nat) -> {E.items(ts) == E.items(Pl.back_tiles(ts, dx, dy)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+k, x, y, rot, item, to, links}, +rest}:
      Equal.cong(Nat, Nat, z => Nat.add(B.cost(k), z), E.items(rest), E.items(Pl.back_tiles(rest, dx, dy)), items_back(rest, dx, dy))

# ---- Every working design has a tidy one ----

def at_corner(+w: Nat, +h: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +l: Nat, +o: Nat) -> B.Design:
  mk(w, h, Pl.back_tiles(us, l, o), Pl.back_ins(ins, l, o), Pl.back_outs(outs, l, o), Pl.back_links(gs, l, o))

# The print in the corner at 4, 4 with its targets pulled in and the right header.
def cornered(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, b: B.Bounds) -> B.Design:
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      at_corner(4n+Nat.sub(r, l), 4n+Nat.sub(p, o), pull_tiles(B.Bounds{l, o, 8n+r, 8n+p}, Pl.move_tiles(ts, 4n, 4n)), Pl.move_ins(ins, 4n, 4n),
        Pl.move_outs(outs, 4n, 4n), Pl.move_links(gs, 4n, 4n), l, o)

def corner_bounds(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +p: Nat, +us: +List<B.Tile>, +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p)),
  +e: {Pl.move_tiles(Pl.back_tiles(us, l, o), l, o) == us : +List<B.Tile>}, +u: {B.bounds(us) == B.Bounds{4n+l, 4n+o, 4n+r, 4n+p} : B.Bounds},
  +f: M.Yes(Pl.filled(Pl.back_tiles(us, l, o)))) ->
    {B.bounds(Pl.back_tiles(us, l, o)) == B.Bounds{4n, 4n, 4n+Nat.sub(r, l), 4n+Nat.sub(p, o)} : B.Bounds}:
  +vs = Pl.back_tiles(us, l, o)
  slide_one(B.bounds(vs), B.Bounds{4n, 4n, 4n+Nat.sub(r, l), 4n+Nat.sub(p, o)}, l, o,
    (%Equal.sym(B.Bounds, slide(B.Bounds{4n, 4n, 4n+Nat.sub(r, l), 4n+Nat.sub(p, o)}, l, o), B.Bounds{4n+l, 4n+o, 4n+r, 4n+p}, corner_slide(l, o, r, p, a, b)) :
      {slide(B.bounds(vs), l, o) == _ : B.Bounds}
     %u : {slide(B.bounds(vs), l, o) == _ : B.Bounds}
     %e : {slide(B.bounds(vs), l, o) == B.bounds(_) : B.Bounds}
     bounds_slide(l, o, vs, f)))

def filled_pull(+w: B.Bounds, ts: +List<B.Tile>, e: M.Yes(Pl.filled(ts))) -> M.Yes(Pl.filled(pull_tiles(w, ts))):
  match ts:
    case Nil{}:
      e
    case Con{t, r}:
      {==}

def filled_back(ts: +List<B.Tile>, -dx: Nat, -dy: Nat, e: M.Yes(Pl.filled(ts))) -> M.Yes(Pl.filled(Pl.back_tiles(ts, dx, dy))):
  match ts:
    case Nil{}:
      e
    case Con{t, r}:
      {==}

def pull_bounds(+w: B.Bounds, +ts: +List<B.Tile>) -> {B.bounds(pull_tiles(w, ts)) == B.bounds(ts) : B.Bounds}:
  %Equal.sym(B.Bounds, B.bounds(ts), B.bounds(skels(ts)), bounds_sk(ts)) : {B.bounds(pull_tiles(w, ts)) == _ : B.Bounds}
  %skels_pull(w, ts) : {B.bounds(pull_tiles(w, ts)) == B.bounds(_) : B.Bounds}
  bounds_sk(pull_tiles(w, ts))

# What is known of the print once moved by four.
def Moved(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +c: B.Bounds) -> Type:
  {B.bounds(us) == c : B.Bounds} & M.Yes(E.all_held(us, c)) & M.Yes(ins_in(ins, c)) & M.Yes(outs_in(outs, c)) & M.Yes(B.all_nodes(gs, us)) & M.Yes(Pl.filled(us))

def moved_of(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +c: B.Bounds, +e: {B.bounds(us) == c : B.Bounds},
  +coal: Rate.Rate, +sand: Rate.Rate, +k: Nat, f: Facts(us, ins, outs, gs, coal, sand, k)) -> Moved(us, ins, outs, gs, c):
  (+fi, +io, +oo, +gr, a1, a2, a3, a4) = f
  (e,
   (%e : M.Yes(E.all_held(us, _)); E.in_bounds(us)),
   (%e : M.Yes(ins_in(ins, _)); inlets_in_box(ins, us, io)),
   (%e : M.Yes(outs_in(outs, _)); outlets_in_box(outs, us, oo)),
   gr, fi)

def move_mk(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>) -> B.Design:
  mk(w, h, Pl.move_tiles(ts, 4n, 4n), Pl.move_ins(ins, 4n, 4n), Pl.move_outs(outs, 4n, 4n), Pl.move_links(gs, 4n, 4n))

def pulled(+l: Nat, +o: Nat, +r: Nat, +p: Nat, +us: +List<B.Tile>) -> +List<B.Tile>:
  pull_tiles(B.Bounds{l, o, 8n+r, 8n+p}, us)

# Moving the pulled print to the corner loses nothing.
def fro_pulled(+w: Nat, +h: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +l: Nat, +o: Nat, +r: Nat, +p: Nat,
  +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p)), +held: M.Yes(E.all_held(us, B.Bounds{4n+l, 4n+o, 4n+r, 4n+p})), +i: M.Yes(ins_in(ins, B.Bounds{4n+l, 4n+o, 4n+r, 4n+p})),
  +j: M.Yes(outs_in(outs, B.Bounds{4n+l, 4n+o, 4n+r, 4n+p})), +g: M.Yes(B.all_nodes(gs, us))) ->
    {Pl.move(at_corner(w, h, pulled(l, o, r, p, us), ins, outs, gs, l, o), l, o) == mk(w, h, pulled(l, o, r, p, us), ins, outs, gs) : B.Design}:
  Pl.fro_design(mk(w, h, pulled(l, o, r, p, us), ins, outs, gs), l, o,
    pulled_tiles_past(l, o, 4n+r, 4n+p, 8n+r, 8n+p, us, A.le_trans(l, r, 8n+r, a, A.le_add_l(8n, r)), A.le_trans(o, p, 8n+p, b, A.le_add_l(8n, p)), held),
    ins_in_past(ins, l, o, 4n+r, 4n+p, i), outs_in_past(outs, l, o, 4n+r, 4n+p, j), grid_past(gs, us, l, o, 4n+r, 4n+p, held, g))

def headed_corner(+w: Nat, +h: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +W: Nat, +H: Nat,
  +e: {B.bounds(us) == B.Bounds{4n, 4n, W, H} : B.Bounds}) -> Same(mk(w, h, us, ins, outs, gs), mk(W, H, us, ins, outs, gs)):
  %e : Same(mk(w, h, us, ins, outs, gs), B.Design{E.right_layout(us, _), ins, outs, gs})
  same_headed(mk(w, h, us, ins, outs, gs))

def same_cornered(+w: Nat, +h: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +l: Nat, +o: Nat, +r: Nat, +p: Nat,
  +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p)), +eb: {B.bounds(us) == B.Bounds{4n+l, 4n+o, 4n+r, 4n+p} : B.Bounds},
  +held: M.Yes(E.all_held(us, B.Bounds{4n+l, 4n+o, 4n+r, 4n+p})), +i: M.Yes(ins_in(ins, B.Bounds{4n+l, 4n+o, 4n+r, 4n+p})),
  +j: M.Yes(outs_in(outs, B.Bounds{4n+l, 4n+o, 4n+r, 4n+p})), +g: M.Yes(B.all_nodes(gs, us)), +f: M.Yes(Pl.filled(us))) ->
    Same(mk(w, h, us, ins, outs, gs), at_corner(4n+Nat.sub(r, l), 4n+Nat.sub(p, o), pulled(l, o, r, p, us), ins, outs, gs, l, o)) &
      {B.bounds(Pl.back_tiles(pulled(l, o, r, p, us), l, o)) == B.Bounds{4n, 4n, 4n+Nat.sub(r, l), 4n+Nat.sub(p, o)} : B.Bounds}:
  +vs = pulled(l, o, r, p, us)
  +v = {B.Bounds{l, o, 8n+r, 8n+p} : B.Bounds}
  +W = {4n+Nat.sub(r, l) : Nat}
  +H = {4n+Nat.sub(p, o) : Nat}
  +d1 = mk(w, h, us, ins, outs, gs)
  +d2 = mk(w, h, vs, ins, outs, gs)
  +d3 = at_corner(w, h, vs, ins, outs, gs, l, o)
  +d4 = at_corner(W, H, vs, ins, outs, gs, l, o)
  +fro = {fro_pulled(w, h, us, ins, outs, gs, l, o, r, p, a, b, held, i, j, g) : {Pl.move(d3, l, o) == d2 : B.Design}}
  +box = {corner_bounds(us, l, o, r, p, vs, a, b, Equal.cong(B.Design, +List<B.Tile>, d => B.tiles_of(d), Pl.move(d3, l, o), d2, fro),
      Equal.trans(B.Bounds, B.bounds(vs), B.bounds(us), B.Bounds{4n+l, 4n+o, 4n+r, 4n+p}, pull_bounds(v, us), eb),
      filled_back(vs, l, o, filled_pull(v, us, f))) : {B.bounds(Pl.back_tiles(vs, l, o)) == B.Bounds{4n, 4n, W, H} : B.Bounds}}
  (same_then(d1, d2, d4, same_pulled(w, h, us, ins, outs, gs, l, o, 4n+r, 4n+p, held, i, j),
    same_then(d2, d3, d4, same_back(d3, d2, (%fro : Same(d3, _); same_moved(l, o, d3))),
      headed_corner(w, h, Pl.back_tiles(vs, l, o), Pl.back_ins(ins, l, o), Pl.back_outs(outs, l, o), Pl.back_links(gs, l, o), W, H, box))),
   box)

# ---- How many tiles, inlets and outlets a tidy print has ----

def both_len(~X: Data, ~Y: Data, xs: +List<F.Both(X, Y)>) -> Nat:
  List.length(&2, F.Both(X, Y), xs)

def beside_len(~X: Data, ~Y: Data, +x: X, ys: +List<Y>) -> {both_len(~X, ~Y, F.beside(X, Y, x, ys)) == List.length(&2, Y, ys) : Nat}:
  match ys:
    case Nil{}:
      {==}
    case Con{h, +t}:
      A.succ_cong(both_len(~X, ~Y, F.beside(X, Y, x, t)), List.length(&2, Y, t), beside_len(~X, ~Y, x, t))

def both_cat(~X: Data, ~Y: Data, xs: +List<F.Both(X, Y)>, +ys: +List<F.Both(X, Y)>) ->
    {both_len(~X, ~Y, List.append(&2, F.Both(X, Y), xs, ys)) == Nat.add(both_len(~X, ~Y, xs), both_len(~X, ~Y, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{h, +t}:
      A.succ_cong(both_len(~X, ~Y, List.append(&2, F.Both(X, Y), t, ys)), Nat.add(both_len(~X, ~Y, t), both_len(~X, ~Y, ys)), both_cat(~X, ~Y, t, ys))

def pairs_len(~X: Data, ~Y: Data, xs: +List<X>, +ys: +List<Y>) ->
    {both_len(~X, ~Y, F.pairs(X, Y, xs, ys)) == Nat.mul(List.length(&2, X, xs), List.length(&2, Y, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      +end = Nat.mul(1n+List.length(&2, X, t), List.length(&2, Y, ys))
      %Equal.sym(Nat, both_len(~X, ~Y, List.append(&2, F.Both(X, Y), F.beside(X, Y, h, ys), F.pairs(X, Y, t, ys))),
          Nat.add(both_len(~X, ~Y, F.beside(X, Y, h, ys)), both_len(~X, ~Y, F.pairs(X, Y, t, ys))), both_cat(~X, ~Y, F.beside(X, Y, h, ys), F.pairs(X, Y, t, ys))) :
        {_ == end : Nat}
      %Equal.sym(Nat, both_len(~X, ~Y, F.beside(X, Y, h, ys)), List.length(&2, Y, ys), beside_len(~X, ~Y, h, ys)) : {Nat.add(_, both_len(~X, ~Y, F.pairs(X, Y, t, ys))) == end : Nat}
      %Equal.sym(Nat, both_len(~X, ~Y, F.pairs(X, Y, t, ys)), Nat.mul(List.length(&2, X, t), List.length(&2, Y, ys)), pairs_len(~X, ~Y, t, ys)) :
        {Nat.add(List.length(&2, Y, ys), _) == end : Nat}
      {==}

# The box of a tidy print. Reach, links, rates and inlets don't matter here.
def spot(+w: Nat, +h: Nat) -> E.Zone:
  E.Zone{4n, w, h, 0n, 0n, Nil{}, 0n}

def spot_len(+w: Nat, +h: Nat) -> {List.length(&2, Game.Link, E.places(spot(w, h))) == Nat.mul(w, h) : Nat}:
  +ps = F.pairs(Nat, Nat, F.count(w, 4n), F.count(h, 4n))
  %Equal.sym(Nat, List.length(&2, Game.Link, E.places(spot(w, h))), both_len(~Nat, ~Nat, ps), E.length_map(~Unit, ~F.Both(Nat, Nat), ~Game.Link, ~E.link_of, Unit{}, ps)) :
    {_ == Nat.mul(w, h) : Nat}
  %Equal.sym(Nat, both_len(~Nat, ~Nat, ps), Nat.mul(List.length(&2, Nat, F.count(w, 4n)), List.length(&2, Nat, F.count(h, 4n))), pairs_len(~Nat, ~Nat, F.count(w, 4n), F.count(h, 4n))) :
    {_ == Nat.mul(w, h) : Nat}
  %Equal.sym(Nat, List.length(&2, Nat, F.count(w, 4n)), w, count_len(w, 4n)) : {Nat.mul(_, List.length(&2, Nat, F.count(h, 4n))) == Nat.mul(w, h) : Nat}
  %Equal.sym(Nat, List.length(&2, Nat, F.count(h, 4n)), h, count_len(h, 4n)) : {Nat.mul(w, _) == Nat.mul(w, h) : Nat}
  {==}

def ways_out(+w: Nat, +h: Nat) -> {outs_len(E.all_outlets(spot(w, h))) == Nat.mul(Nat.mul(w, h), 4n) : Nat}:
  +ps = F.pairs(Game.Link, Game.Rot, E.places(spot(w, h)), E.rots())
  %Equal.sym(Nat, outs_len(E.all_outlets(spot(w, h))), both_len(~Game.Link, ~Game.Rot, ps),
      E.length_map(~Unit, ~F.Both(Game.Link, Game.Rot), ~P.Outlet, ~E.outlet_of, Unit{}, ps)) : {_ == Nat.mul(Nat.mul(w, h), 4n) : Nat}
  %Equal.sym(Nat, both_len(~Game.Link, ~Game.Rot, ps), Nat.mul(List.length(&2, Game.Link, E.places(spot(w, h))), 4n),
      pairs_len(~Game.Link, ~Game.Rot, E.places(spot(w, h)), E.rots())) : {_ == Nat.mul(Nat.mul(w, h), 4n) : Nat}
  %Equal.sym(Nat, List.length(&2, Game.Link, E.places(spot(w, h))), Nat.mul(w, h), spot_len(w, h)) : {Nat.mul(_, 4n) == Nat.mul(Nat.mul(w, h), 4n) : Nat}
  {==}

def tiles_few(+ts: +List<B.Tile>, +w: Nat, +h: Nat, +limit: Nat, +f: M.Yes(E.framed(B.bounds(ts), 4n, limit, 4n+w, 4n+h)), +sep: M.Yes(B.apart(ts)),
  +le: M.Yes(Nat.is_le(Nat.mul(w, h), limit))) -> M.Yes(Nat.is_le(B.tlen(ts), limit)):
  A.le_trans(B.tlen(ts), Nat.mul(w, h), limit,
    (%spot_len(w, h) : M.Yes(Nat.is_le(B.tlen(ts), _))
     %E.roots_length(ts) : M.Yes(Nat.is_le(_, List.length(&2, Game.Link, E.places(spot(w, h)))))
     E.short(Game.Link, E.roots(ts), E.places(spot(w, h)), E.roots_in(ts, B.bounds(ts), 4n, limit, w, h, 0n, 0n, Nil{}, 0n, f, E.in_bounds(ts)), E.roots_apart(ts, sep))), le)

def outs_few(+outs: +List<P.Outlet>, +ts: +List<B.Tile>, +w: Nat, +h: Nat, +limit: Nat, +f: M.Yes(E.framed(B.bounds(ts), 4n, limit, 4n+w, 4n+h)),
  +ok: M.Yes(B.outlets_ok(outs, ts, B.bounds(ts))), +far: M.Yes(B.apart(E.sinks(outs, B.shift(ts)))), +le: M.Yes(Nat.is_le(Nat.mul(w, h), limit))) ->
    M.Yes(Nat.is_le(outs_len(outs), Nat.mul(limit, 4n))):
  A.le_trans(outs_len(outs), Nat.mul(Nat.mul(w, h), 4n), Nat.mul(limit, 4n),
    (%ways_out(w, h) : M.Yes(Nat.is_le(outs_len(outs), _))
     E.short(P.Outlet, outs, E.all_outlets(spot(w, h)), E.outlets_in(outs, ts, 4n, limit, w, h, 0n, 0n, Nil{}, 0n, f, ok), E.outlets_apart(outs, B.shift(ts), far))),
    A.mul_le_mul_r(Nat.mul(w, h), limit, 4n, le))

def ins_few(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +coal: Rate.Rate, +sand: Rate.Rate, +k: Nat, +ok: M.Yes(B.inlets_ok(ins, ts, B.bounds(ts))),
  +mc: M.Yes(B.minimal(B.inlets_of(ins, M.Coal{}), M.share(coal, k))), +ms: M.Yes(B.minimal(B.inlets_of(ins, M.Sand{}), M.share(sand, k)))) ->
    M.Yes(Nat.is_le(ins_len(ins), Nat.add(E.most_inlets(coal), E.most_inlets(sand)))):
  %Equal.sym(Nat, ins_len(ins), Nat.add(B.inlets_of(ins, M.Coal{}), B.inlets_of(ins, M.Sand{})), E.inlets_count(ins, ts, B.bounds(ts), ok)) :
    M.Yes(Nat.is_le(_, Nat.add(E.most_inlets(coal), E.most_inlets(sand))))
  A.add_le_add(B.inlets_of(ins, M.Coal{}), E.most_inlets(coal), B.inlets_of(ins, M.Sand{}), E.most_inlets(sand), E.minimal_most(B.inlets_of(ins, M.Coal{}), coal, k, mc),
    E.minimal_most(B.inlets_of(ins, M.Sand{}), sand, k, ms))

# ---- The class that holds a home for every rival ----

# The most blocks on the site of a print with at most limit tiles.
def most_blocks(+q: Rate.Request, +limit: Nat) -> Nat:
  crowd(limit, E.slots(q), Nat.mul(limit, 4n))

# The most links a node needs, so many that nothing is lost.
def most_links(+q: Rate.Request, +limit: Nat) -> Nat:
  link_limit(most_blocks(q, limit), pow2(E.slots(q)))

def tidy_box(b: B.Bounds, +w: Nat, +h: Nat, +limit: Nat, +e: {b == B.Bounds{4n, 4n, 4n+w, 4n+h} : B.Bounds}, +le: M.Yes(Nat.is_le(Nat.mul(w, h), limit))) ->
    M.Yes(E.framed(b, 4n, limit, 4n+w, 4n+h)):
  %Equal.sym(B.Bounds, b, B.Bounds{4n, 4n, 4n+w, 4n+h}, e) : M.Yes(E.framed(_, 4n, limit, 4n+w, 4n+h))
  M.joined(Nat.is_eq(w, w), Nat.is_eq(h, h) && Nat.is_le(Nat.mul(Nat.sub(4n+w, 4n), Nat.sub(4n+h, 4n)), limit), A.is_eq_refl(w),
    M.joined(Nat.is_eq(h, h), Nat.is_le(Nat.mul(Nat.sub(4n+w, 4n), Nat.sub(4n+h, 4n)), limit), A.is_eq_refl(h),
      (%Equal.sym(Nat, Nat.sub(4n+w, 4n), w, E.sub_add(4n, w)) : M.Yes(Nat.is_le(Nat.mul(_, Nat.sub(4n+h, 4n)), limit))
       %Equal.sym(Nat, Nat.sub(4n+h, 4n), h, E.sub_add(4n, h)) : M.Yes(Nat.is_le(Nat.mul(w, _), limit))
       le)))

# A design of the class c that runs exactly like e, on as many tiles and for the
# same cost. (The proof that they run alike is needed three times below.)
def Tidy_of(+c: E.Class, +e: B.Design) -> Type:
  &f:B.Design -> M.Yes(E.shaped(c, f)) & {E.area(f) == E.area(e) : Nat} & {E.cost(f) == E.cost(e) : Nat} & Same(e, f) & Same(e, f) & Same(e, f)

def tidy_class(+q: Rate.Request, +limit: Nat, +rates: +List<Rate.Rate>) -> E.Class:
  E.Class{4n, limit, 8n, most_links(q, limit), rates}

def shape_put(+q: Rate.Request, +w: Nat, +h: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +limit: Nat,
  +rates: +List<Rate.Rate>, +box: {B.bounds(us) == B.Bounds{4n, 4n, 4n+w, 4n+h} : B.Bounds}, +le: M.Yes(Nat.is_le(Nat.mul(w, h), limit)),
  b: Brief(most_blocks(q, limit), pow2(E.slots(q)), us, 0n, site_all(us, ins, outs), bare_state(site_all(us, ins, outs)), 12n+w, 12n+h)) ->
    Tidy_of(tidy_class(q, limit, rates), mk(4n+w, 4n+h, us, ins, outs, gs)):
  (+vs, +sh, +jo, ne) = b
  +sk = {skels_shorn(vs, us, sh) : {skels(vs) == skels(us) : +List<B.Tile>}}
  +bb = {(%Equal.sym(B.Bounds, B.bounds(us), B.bounds(skels(us)), bounds_sk(us)) : {B.bounds(vs) == _ : B.Bounds}
    %sk : {B.bounds(vs) == B.bounds(_) : B.Bounds}
    bounds_sk(vs)) : {B.bounds(vs) == B.bounds(us) : B.Bounds}}
  (mk(4n+w, 4n+h, vs, ins, outs, gs),
   M.joined(E.framed(B.bounds(vs), 4n, limit, 4n+w, 4n+h), E.all_neat(vs, most_links(q, limit), 12n+w, 12n+h),
     tidy_box(B.bounds(vs), w, h, limit, Equal.trans(B.Bounds, B.bounds(vs), B.bounds(us), B.Bounds{4n, 4n, 4n+w, 4n+h}, bb, box), le), ne),
   Equal.cong(B.Bounds, Nat, z => E.side_product(z), B.bounds(vs), B.bounds(us), bb),
   (%Equal.sym(Nat, E.items(us), E.items(skels(us)), items_sk(us)) : {E.items(vs) == _ : Nat}
    %sk : {E.items(vs) == E.items(_) : Nat}
    items_sk(vs)),
   same_brief(4n+w, 4n+h, us, vs, ins, outs, gs, sh, jo), same_brief(4n+w, 4n+h, us, vs, ins, outs, gs, sh, jo),
   same_brief(4n+w, 4n+h, us, vs, ins, outs, gs, sh, jo))

def shift_len(ts: +List<B.Tile>) -> {B.tlen(B.shift(ts)) == B.tlen(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{b, x, y, rot, item, to, links}, +r}:
      A.succ_cong(B.tlen(B.shift(r)), B.tlen(r), shift_len(r))

def brief_of(+wanted: Rate.Rate, +coal: Rate.Rate, +sand: Rate.Rate, +k: Nat, +w: Nat, +h: Nat, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>, +limit: Nat, +box: {B.bounds(us) == B.Bounds{4n, 4n, 4n+w, 4n+h} : B.Bounds}, +le: M.Yes(Nat.is_le(Nat.mul(w, h), limit)),
  +near: M.Yes(all_close(us, 12n+w, 12n+h)), f: Facts(us, ins, outs, gs, coal, sand, k)) ->
    Brief(most_blocks(Rate.Request{wanted, coal, sand}, limit), pow2(E.slots(Rate.Request{wanted, coal, sand})), us, 0n, site_all(us, ins, outs),
      bare_state(site_all(us, ins, outs)), 12n+w, 12n+h):
  (fi, +io, +oo, gr, +sep, +far, +mc, ms) = f
  +q = {Rate.Request{wanted, coal, sand} : Rate.Request}
  +m = most_blocks(q, limit)
  +fr = {tidy_box(B.bounds(us), w, h, limit, box, le) : M.Yes(E.framed(B.bounds(us), 4n, limit, 4n+w, 4n+h))}
  +few = {tiles_few(us, w, h, limit, fr, sep, le) : M.Yes(Nat.is_le(B.tlen(us), limit))}
  +inf = {ins_few(ins, us, coal, sand, k, io, mc, ms) : M.Yes(Nat.is_le(ins_len(ins), E.slots(q)))}
  +sks = site_all(us, ins, outs)
  +same = {Equal.trans(Nat, B.tlen(core(us)), B.tlen(B.shift(us)), B.tlen(us), Equal.sym(Nat, B.tlen(B.shift(us)), B.tlen(core(us)), len_sk(B.shift(us))), shift_len(us)) :
    {B.tlen(core(us)) == B.tlen(us) : Nat}}
  +low = {sites_fit(core(us), outs, speeds(ins), ins_len(ins), m, speeds_long(ins),
    crowd_le(B.tlen(core(us)), ins_len(ins), outs_len(outs), limit, E.slots(q), Nat.mul(limit, 4n),
      (%Equal.sym(Nat, B.tlen(core(us)), B.tlen(us), same) : M.Yes(Nat.is_le(_, limit)); few), inf, outs_few(outs, us, w, h, limit, fr, oo, far, le))) : M.Yes(sites_low(m, sks))}
  brief(m, pow2(E.slots(q)), us, 0n, sks, bare_state(sks), 12n+w, 12n+h,
    (%Equal.sym(Nat, Nat.add(B.tlen(us), 0n), B.tlen(us), A.add_zero(B.tlen(us))) : M.Yes(Nat.is_le(_, m))
     A.le_trans(B.tlen(us), limit, m, few, A.le_add_r(limit, Nat.add(E.slots(q), Nat.add(Nat.mul(limit, 4n), Nat.add(E.slots(q), Nat.mul(limit, 4n))))))),
    low, bare_state_ok(m, sks, low),
    (%Equal.sym(Nat, state_len(bare_state(sks)), many(speeds(ins)), sites_many(core(us), outs, speeds(ins))) : M.Yes(Nat.is_le(_, pow2(E.slots(q))))
     %Equal.sym(Nat, many(speeds(ins)), pow2(ins_len(ins)), speeds_many(ins)) : M.Yes(Nat.is_le(_, pow2(E.slots(q))))
     pow2_le(ins_len(ins), E.slots(q), inf)),
    near)


# ---- All steps together ----

def tidy_then(+c: E.Class, +d: B.Design, +e: B.Design, +ea: {E.area(e) == E.area(d) : Nat}, +ec: {E.cost(e) == E.cost(d) : Nat},
  s1: Same(d, e), s2: Same(d, e), s3: Same(d, e), t: Tidy_of(c, e)) -> Tidy_of(c, d):
  (+f, +sh, +fa, +fc, u1, u2, u3) = t
  (f, sh, Equal.trans(Nat, E.area(f), E.area(e), E.area(d), fa, ea), Equal.trans(Nat, E.cost(f), E.cost(e), E.cost(d), fc, ec),
   same_then(d, e, f, s1, u1), same_then(d, e, f, s2, u2), same_then(d, e, f, s3, u3))

def corner_put(+d: B.Design, +e: B.Design, +f: B.Design, -c: B.Bounds, s: Same(d, e), t: Same(e, f) & {B.bounds(B.tiles_of(f)) == c : B.Bounds}) ->
    Same(d, f) & {B.bounds(B.tiles_of(f)) == c : B.Bounds}:
  (u, box) = t
  (same_then(d, e, f, s, u), box)

def filled_of(-ts: +List<B.Tile>, -ins: +List<P.Inlet>, -outs: +List<P.Outlet>, -gs: +List<Game.Link>, -coal: Rate.Rate, -sand: Rate.Rate, -k: Nat,
  f: Facts(ts, ins, outs, gs, coal, sand, k)) -> M.Yes(Pl.filled(ts)):
  (fi, rest) = f
  fi

def to_corner_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +l: Nat, +o: Nat, +r: Nat, +p: Nat,
  +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p)),
  f: Moved(Pl.move_tiles(ts, 4n, 4n), Pl.move_ins(ins, 4n, 4n), Pl.move_outs(outs, 4n, 4n), Pl.move_links(gs, 4n, 4n), B.Bounds{4n+l, 4n+o, 4n+r, 4n+p})) ->
    Same(mk(w, h, ts, ins, outs, gs), cornered(ts, ins, outs, gs, B.Bounds{l, o, r, p})) &
      {B.bounds(B.tiles_of(cornered(ts, ins, outs, gs, B.Bounds{l, o, r, p}))) == B.Bounds{4n, 4n, 4n+Nat.sub(r, l), 4n+Nat.sub(p, o)} : B.Bounds}:
  (+eb, +held, +i, +j, +g, fi) = f
  +d = mk(w, h, ts, ins, outs, gs)
  corner_put(d, Pl.move(d, 4n, 4n), cornered(ts, ins, outs, gs, B.Bounds{l, o, r, p}), B.Bounds{4n, 4n, 4n+Nat.sub(r, l), 4n+Nat.sub(p, o)}, same_moved(4n, 4n, d),
    same_cornered(w, h, Pl.move_tiles(ts, 4n, 4n), Pl.move_ins(ins, 4n, 4n), Pl.move_outs(outs, 4n, 4n), Pl.move_links(gs, 4n, 4n), l, o, r, p, a, b, eb, held, i, j, g, fi))

# The print in the corner, as cornered gives it.
def to_corner(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +l: Nat, +o: Nat, +r: Nat, +p: Nat,
  +a: M.Yes(Nat.is_le(l, r)), +b: M.Yes(Nat.is_le(o, p)), +eb: {B.bounds(ts) == B.Bounds{l, o, r, p} : B.Bounds}, +wanted: Rate.Rate, +coal: Rate.Rate, +sand: Rate.Rate,
  +k: Nat, +ok: M.Yes(L.legal(mk(w, h, ts, ins, outs, gs), M.split(Rate.Request{wanted, coal, sand}, k)))) ->
    Same(mk(w, h, ts, ins, outs, gs), cornered(ts, ins, outs, gs, B.Bounds{l, o, r, p})) &
      {B.bounds(B.tiles_of(cornered(ts, ins, outs, gs, B.Bounds{l, o, r, p}))) == B.Bounds{4n, 4n, 4n+Nat.sub(r, l), 4n+Nat.sub(p, o)} : B.Bounds}:
  +d = mk(w, h, ts, ins, outs, gs)
  +us = Pl.move_tiles(ts, 4n, 4n)
  +jn = Pl.move_ins(ins, 4n, 4n)
  +os = Pl.move_outs(outs, 4n, 4n)
  +ks = Pl.move_links(gs, 4n, 4n)
  +c = {B.Bounds{4n+l, 4n+o, 4n+r, 4n+p} : B.Bounds}
  +fi = {filled_of(ts, ins, outs, gs, coal, sand, k, facts(wanted, coal, sand, k, w, h, ts, ins, outs, gs, ok)) : M.Yes(Pl.filled(ts))}
  +eu = {(%bounds_slide(4n, 4n, ts, fi) : {_ == c : B.Bounds}
    %Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, p}, eb) : {slide(_, 4n, 4n) == c : B.Bounds}
    {==}) : {B.bounds(us) == c : B.Bounds}}
  +ok2 = {legal_same(M.split(Rate.Request{wanted, coal, sand}, k), d, Pl.move(d, 4n, 4n), same_moved(4n, 4n, d), ok) :
    M.Yes(L.legal(mk(w, h, us, jn, os, ks), M.split(Rate.Request{wanted, coal, sand}, k)))}
  to_corner_go(w, h, ts, ins, outs, gs, l, o, r, p, a, b, moved_of(us, jn, os, ks, c, eu, coal, sand, k, facts(wanted, coal, sand, k, w, h, us, jn, os, ks, ok2)))

def left_part(-A: Type, -C: Type, p: A & C) -> A:
  (a, c) = p
  a

def right_part(-A: Type, -C: Type, p: A & C) -> C:
  (a, c) = p
  c

def corner_area(+l: Nat, +o: Nat, +r: Nat, +p: Nat, b: B.Bounds, +e: {b == B.Bounds{4n, 4n, 4n+Nat.sub(r, l), 4n+Nat.sub(p, o)} : B.Bounds}) ->
    {E.side_product(b) == Nat.mul(Nat.sub(r, l), Nat.sub(p, o)) : Nat}:
  %Equal.sym(B.Bounds, b, B.Bounds{4n, 4n, 4n+Nat.sub(r, l), 4n+Nat.sub(p, o)}, e) : {E.side_product(_) == Nat.mul(Nat.sub(r, l), Nat.sub(p, o)) : Nat}
  %Equal.sym(Nat, Nat.sub(4n+Nat.sub(r, l), 4n), Nat.sub(r, l), E.sub_add(4n, Nat.sub(r, l))) : {Nat.mul(_, Nat.sub(4n+Nat.sub(p, o), 4n)) == Nat.mul(Nat.sub(r, l), Nat.sub(p, o)) : Nat}
  %Equal.sym(Nat, Nat.sub(4n+Nat.sub(p, o), 4n), Nat.sub(p, o), E.sub_add(4n, Nat.sub(p, o))) : {Nat.mul(Nat.sub(r, l), _) == Nat.mul(Nat.sub(r, l), Nat.sub(p, o)) : Nat}
  {==}

def corner_items(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +w: B.Bounds) -> {E.items(Pl.back_tiles(pull_tiles(w, Pl.move_tiles(ts, 4n, 4n)), l, o)) == E.items(ts) : Nat}:
  +us = Pl.move_tiles(ts, 4n, 4n)
  %items_back(pull_tiles(w, us), l, o) : {_ == E.items(ts) : Nat}
  %Equal.sym(Nat, E.items(pull_tiles(w, us)), E.items(skels(pull_tiles(w, us))), items_sk(pull_tiles(w, us))) : {_ == E.items(ts) : Nat}
  %Equal.sym(+List<B.Tile>, skels(pull_tiles(w, us)), skels(us), skels_pull(w, us)) : {E.items(_) == E.items(ts) : Nat}
  %items_sk(us) : {_ == E.items(ts) : Nat}
  Equal.sym(Nat, E.items(ts), E.items(us), items_move(ts, 4n, 4n))

def In_corner(+us: +List<B.Tile>, +w: Nat, +h: Nat) -> Data:
  {B.bounds(us) == B.Bounds{4n, 4n, 4n+w, 4n+h} : B.Bounds}

def tidy_go(b: B.Bounds, +ordered: M.Yes(E.ordered(b)), +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>,
  +eb: {B.bounds(ts) == b : B.Bounds}, +wanted: Rate.Rate, +coal: Rate.Rate, +sand: Rate.Rate, +k: Nat, +limit: Nat, +rates: +List<Rate.Rate>,
  +ok: M.Yes(L.legal(mk(w, h, ts, ins, outs, gs), M.split(Rate.Request{wanted, coal, sand}, k))), +small: M.Yes(Nat.is_le(E.side_product(b), limit))) ->
    Tidy_of(tidy_class(Rate.Request{wanted, coal, sand}, limit, rates), mk(w, h, ts, ins, outs, gs)):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      +a = {M.left(Nat.is_le(l, r), Nat.is_le(o, p), ordered) : M.Yes(Nat.is_le(l, r))}
      +b = {M.right(Nat.is_le(l, r), Nat.is_le(o, p), ordered) : M.Yes(Nat.is_le(o, p))}
      +c = {B.Bounds{l, o, r, p} : B.Bounds}
      +v = {B.Bounds{l, o, 8n+r, 8n+p} : B.Bounds}
      +q = {Rate.Request{wanted, coal, sand} : Rate.Request}
      +W = Nat.sub(r, l)
      +H = Nat.sub(p, o)
      +d = mk(w, h, ts, ins, outs, gs)
      +e = cornered(ts, ins, outs, gs, c)
      +us = Pl.back_tiles(pull_tiles(v, Pl.move_tiles(ts, 4n, 4n)), l, o)
      +jn = Pl.back_ins(Pl.move_ins(ins, 4n, 4n), l, o)
      +os = Pl.back_outs(Pl.move_outs(outs, 4n, 4n), l, o)
      +ks = Pl.back_links(Pl.move_links(gs, 4n, 4n), l, o)
      +box = {right_part(Same(d, e), In_corner(us, W, H), to_corner(w, h, ts, ins, outs, gs, l, o, r, p, a, b, eb, wanted, coal, sand, k, ok)) : In_corner(us, W, H)}
      +ok2 = {legal_same(M.split(q, k), d, e, left_part(Same(d, e), In_corner(us, W, H), to_corner(w, h, ts, ins, outs, gs, l, o, r, p, a, b, eb, wanted, coal, sand, k, ok)), ok) :
        M.Yes(L.legal(mk(4n+W, 4n+H, us, jn, os, ks), M.split(q, k)))}
      tidy_then(tidy_class(q, limit, rates), d, e,
        (%Equal.sym(B.Bounds, B.bounds(ts), c, eb) : {E.side_product(B.bounds(us)) == E.side_product(_) : Nat}
         corner_area(l, o, r, p, B.bounds(us), box)),
        corner_items(ts, l, o, v),
        left_part(Same(d, e), In_corner(us, W, H), to_corner(w, h, ts, ins, outs, gs, l, o, r, p, a, b, eb, wanted, coal, sand, k, ok)),
        left_part(Same(d, e), In_corner(us, W, H), to_corner(w, h, ts, ins, outs, gs, l, o, r, p, a, b, eb, wanted, coal, sand, k, ok)),
        left_part(Same(d, e), In_corner(us, W, H), to_corner(w, h, ts, ins, outs, gs, l, o, r, p, a, b, eb, wanted, coal, sand, k, ok)),
        shape_put(q, W, H, us, jn, os, ks, limit, rates, box, small,
          brief_of(wanted, coal, sand, k, W, H, us, jn, os, ks, limit, box, small, pulled_close(l, o, r, p, Pl.move_tiles(ts, 4n, 4n), a, b),
            facts(wanted, coal, sand, k, 4n+W, 4n+H, us, jn, os, ks, ok2))))

# Every legal design of at most limit tiles has a tidy one: in the corner at
# 4, 4, every target and link less than 8 tiles past the box, and at most
# most_links(q, limit) links a node. It runs exactly the same.
def tidy(q: Rate.Request, d: B.Design, +k: Nat, +limit: Nat, +rates: +List<Rate.Rate>, +ok: M.Yes(L.legal(d, M.split(q, k))),
  +small: M.Yes(Nat.is_le(E.area(d), limit))) -> Tidy_of(tidy_class(q, limit, rates), d):
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      match d:
        case B.Design{B.Layout{+w, +h, +ts}, +ins, +outs, +gs}:
          tidy_go(B.bounds(ts), E.bounds_ordered(ts), w, h, ts, ins, outs, gs, {==}, wanted, coal, sand, k, limit, rates, ok, small)

# ---- A legal print covers a tile ----

def apart_pos_go(+a: Nat, -b: Nat, c: Nat, e: {Nat.add(a, c) == b : Nat}, +lt: M.Yes(Nat.is_lt(a, b))) -> E.Pos(c):
  match c:
    case 0n:
      Empty.absurd(E.Pos(0n), F.clash(Nat.is_lt(a, a), A.lt_irrefl(a), (%A.add_zero(a) : M.Yes(Nat.is_lt(a, _)); %Equal.sym(Nat, Nat.add(a, 0n), b, e) : M.Yes(Nat.is_lt(a, _)); lt)))
    case 1n+k:
      {==}

def apart_pos(+a: Nat, +b: Nat, +lt: M.Yes(Nat.is_lt(a, b))) -> E.Pos(Nat.sub(b, a)):
  apart_pos_go(a, b, Nat.sub(b, a), A.add_sub_of_le(a, b, A.lt_le(a, b, lt)), lt)

def box_side(b: B.Bounds, +x: Nat, +y: Nat, +i: M.Yes(E.in_box(b, x, y))) -> E.Pos(E.side_product(b)):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      +i1 = M.left(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      +i2 = M.right(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      A.mul_pos(Nat.sub(r, l), Nat.sub(p, o),
        apart_pos(l, r, A.le_lt_trans(l, x, r, M.left(Nat.is_le(l, x), Nat.is_le(o, y), i1), M.left(Nat.is_lt(x, r), Nat.is_lt(y, p), i2))),
        apart_pos(o, p, A.le_lt_trans(o, y, p, M.right(Nat.is_le(l, x), Nat.is_le(o, y), i1), M.right(Nat.is_lt(x, r), Nat.is_lt(y, p), i2))))

def tiles_cover(ts: +List<B.Tile>, some: M.Yes(Nat.is_lt(0n, B.smelters(ts)))) -> E.Pos(E.side_product(B.bounds(ts))):
  match ts:
    case Nil{}:
      Empty.absurd(E.Pos(E.side_product(B.bounds(Nil{}))), M.clash(some))
    case Con{B.Tile{+k, +x, +y, +rot, +item, +to, +ks}, +rest}:
      +t = {B.Tile{k, x, y, rot, item, to, ks} : B.Tile}
      +b = B.bounds(t <> rest)
      box_side(b, x, y, E.held_box(b, k, x, y, rot, item, to, ks, M.left(E.held(b, t), E.all_held(rest, b), E.in_bounds(t <> rest))))

def covers_some(q: Rate.Request, e: B.Design, +ok: M.Yes(L.legal(e, q))) -> E.Pos(E.area(e)):
  match q e:
    case Rate.Request{+w, +cb, +sb} B.Design{B.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +d = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
      +s = {Rate.Request{w, cb, sb} : Rate.Request}
      +b = B.bounds(ts)
      +c1 = Nat.is_lt(0n, B.smelters(ts))
      +rest = B.some_outlet(outs) && (B.inlets_ok(ins, ts, b) && (B.outlets_ok(outs, ts, b) &&
        (Rate.is_le(P.total(ins, M.Coal{}), cb) && (Rate.is_le(P.total(ins, M.Sand{}), sb) &&
        (B.minimal(B.inlets_of(ins, M.Coal{}), cb) && (B.minimal(B.inlets_of(ins, M.Sand{}), sb) &&
        (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts)))))))))
      +ok1 = M.left(B.legal(d, s), L.enough(ins, M.Coal{}, w) && L.enough(ins, M.Sand{}, Rate.scale(2n, w)), ok)
      tiles_cover(ts, M.left(c1, rest, M.right(B.box_ok(b), c1 && rest, M.right(B.placed(d), B.ports_ok(d, s), ok1))))

# ---- The class for a request and an area limit ----

# Every design that counts among those of at most limit tiles: its tight box
# starts at 4, 4, targets and links stay less than 8 tiles past it, a node has at
# most most_links(q, limit) links, and the inlet rates come from rate_table.
def home_class(+q: Rate.Request, +limit: Nat) -> E.Class:
  tidy_class(q, limit, rate_table(q, limit))

# The designs to search: finitely many, listed.
def candidates(+q: Rate.Request, +limit: Nat) -> +List<B.Design>:
  E.designs(q, home_class(q, limit))

# The decision that is open, as weak as the search needs it: only for a design of
# the class that is settled and legal. It may use all three facts.
def Rule_test(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, +q: Rate.Request, +limit: Nat, +d: B.Design, +n: Nat) -> Type:
  M.Yes(E.fits(home_class(q, limit), d)) -> M.Yes(settled(q, d, n)) -> M.Yes(L.legal(d, share_of(q, n))) -> K(q, d, n) | (K(q, d, n) -> Empty)

# ---- The best over the class ----
# Given is whatever a decision wants besides (Unit: nothing).

type Task<G: Data> is Data:
  Task{given: G, q: Rate.Request, limit: Nat}

def in_task(-G: Data, r: Task<G>, d: B.Design) -> Bool:
  match r:
    case Task{g, +q, +limit}:
      E.fits(home_class(q, limit), d)

def most_task(-G: Data, r: Task<G>, d: B.Design) -> Nat:
  match r:
    case Task{g, q, limit}:
      E.most_copies(q, d)

# A design of the class that stands.
def Fit_stands(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, +q: Rate.Request, +limit: Nat, +d: B.Design, +n: Nat) -> Type:
  M.Yes(E.fits(home_class(q, limit), d)) & (M.Yes(settled(q, d, n)) & (M.Yes(L.legal(d, share_of(q, n))) & K(q, d, n)))

def Task_stands(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, -G: Data, r: Task<G>, +d: B.Design, +n: Nat) -> Type:
  match r:
    case Task{g, +q, +limit}:
      Fit_stands(K, q, limit, d, n)

def last_keeps(-F: Type, -S: Type, -O: Type, -X: Type, w: F & (S & (O & X)), no: X -> Empty) -> Empty:
  (f, s, ok, k) = w
  no(k)

def first_part(-F: Type, -X: Type, w: F & X) -> F:
  (f, x) = w
  f

def second_part(-F: Type, -S: Type, -X: Type, w: F & (S & X)) -> S:
  (f, s, x) = w
  s

def third_part(-F: Type, -S: Type, -O: Type, -X: Type, w: F & (S & (O & X))) -> O:
  (f, s, o, x) = w
  o

def test_end(-F: Data, -S: Data, -O: Data, -X: Type, a: F, b: S, c: O, t: X | (X -> Empty)) -> (F & (S & (O & X))) | ((F & (S & (O & X))) -> Empty):
  match t:
    case Inl{k}:
      Inl{(a, (b, (c, k)))}
    case Inr{no}:
      Inr{w => last_keeps(F, S, O, X, w, no)}

def test_go(-F: Data, -S: Data, -O: Data, -X: Type, f: F | (F -> Empty), s: S | (S -> Empty), o: O | (O -> Empty), t: F -> S -> O -> X | (X -> Empty)) ->
    (F & (S & (O & X))) | ((F & (S & (O & X))) -> Empty):
  match f s o:
    case Inr{no} b c:
      Inr{w => no(first_part(F, S & (O & X), w))}
    case Inl{a} Inr{no} c:
      Inr{w => no(second_part(F, S, O & X, w))}
    case Inl{a} Inl{b} Inr{no}:
      Inr{w => no(third_part(F, S, O, X, w))}
    case Inl{+a} Inl{+b} Inl{+c}:
      test_end(F, S, O, X, a, b, c, t(a, b, c))

def budget_legal(+q: Rate.Request, +d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, share_of(q, n)))) -> M.Yes(B.legal(d, share_of(q, n))):
  +s = share_of(q, n)
  M.left(B.legal(d, s), L.enough(L.inlets(d), M.Coal{}, L.use(s, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(s, M.Sand{})), ok)

def decide_fit(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, ~G: Data,
  ~decide: @g:G -> @q:Rate.Request -> @limit:Nat -> @d:B.Design -> @n:Nat -> Rule_test(K, q, limit, d, n),
  +g: G, +q: Rate.Request, +limit: Nat, +d: B.Design, +n: Nat) -> Fit_stands(K, q, limit, d, n) | (Fit_stands(K, q, limit, d, n) -> Empty):
  +f = E.fits(home_class(q, limit), d)
  +s = settled(q, d, n)
  +o = L.legal(d, share_of(q, n))
  test_go(M.Yes(f), M.Yes(s), M.Yes(o), K(q, d, n), E.legal_test(f, F.cases(f)), E.legal_test(s, F.cases(s)), E.legal_test(o, F.cases(o)), decide(g, q, limit, d, n))

def decide_task(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, ~G: Data,
  ~decide: @g:G -> @q:Rate.Request -> @limit:Nat -> @d:B.Design -> @n:Nat -> Rule_test(K, q, limit, d, n),
  r: Task<G>, +d: B.Design, +n: Nat) -> Task_stands(K, G, r, d, n) | (Task_stands(K, G, r, d, n) -> Empty):
  match r:
    case Task{+g, +q, +limit}:
      decide_fit(~K, ~G, ~decide, g, q, limit, d, n)

def capped_task(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, -G: Data, r: Task<G>, +d: B.Design, +n: Nat, yes: M.Yes(in_task(G, r, d)),
  w: Task_stands(K, G, r, d, n)) -> M.Yes(Nat.is_le(n, most_task(G, r, d))):
  match r:
    case Task{g, +q, +limit}:
      (f, s, +ok, k) = w
      E.few_copies(q, home_class(q, limit), d, n, f, budget_legal(q, d, n, ok))

def Task_best(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, G: Data, +g: G, +q: Rate.Request, +limit: Nat) -> Type:
  E.Best(Task<G>, r => d => n => Task_stands(K, G, r, d, n), r => d => in_task(G, r, d), Task{g, q, limit}, candidates(q, limit))

def task_best(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, ~G: Data,
  ~decide: @g:G -> @q:Rate.Request -> @limit:Nat -> @d:B.Design -> @n:Nat -> Rule_test(K, q, limit, d, n),
  +g: G, +q: Rate.Request, +limit: Nat) -> Task_best(K, G, g, q, limit):
  E.search(~Task<G>, ~(r => d => n => Task_stands(K, G, r, d, n)), ~(r => d => in_task(G, r, d)), ~(r => d => most_task(G, r, d)),
    ~(r => +d => +n => decide_task(~K, ~G, ~decide, r, d, n)), ~(r => +d => +n => yes => w => capped_task(~K, G, r, d, n, yes, w)),
    candidates(q, limit), Task{g, q, limit})

# ---- Homes: every rival has an equal in the class ----

def Home(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, +q: Rate.Request, +limit: Nat, +e: B.Design, +m: Nat) -> Type:
  &f:B.Design -> {E.area(f) == E.area(e) : Nat} & ({E.cost(f) == E.cost(e) : Nat} & Fit_stands(K, q, limit, f, m))

def limit_of(+d: B.Design, +n: Nat) -> Nat:
  O.span(E.area(d), n)

def idle_legal(q: Rate.Request, +e: B.Design, +m: Nat, +none: M.Yes(Nat.is_eq(Rate.num(T.wanted_of(q)), 0n)), +ok: M.Yes(L.legal(e, share_of(q, m)))) -> Empty:
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      Table.idle_never(Rate.Request{wanted, coal, sand}, e, Nat.sub(m, 1n), none, ok)

def wants_go(+q: Rate.Request, +e: B.Design, +m: Nat, a: Nat, +ea: {Rate.num(T.wanted_of(q)) == a : Nat}, +ok: M.Yes(L.legal(e, share_of(q, m)))) -> E.Pos(a):
  match a:
    case 0n:
      Empty.absurd(E.Pos(0n), idle_legal(q, e, m, (%Equal.sym(Nat, Rate.num(T.wanted_of(q)), 0n, ea) : M.Yes(Nat.is_eq(_, 0n)); {==}), ok))
    case 1n+k:
      {==}

def wants(+q: Rate.Request, +e: B.Design, +m: Nat, +ok: M.Yes(L.legal(e, share_of(q, m)))) -> E.Pos(Rate.num(T.wanted_of(q))):
  wants_go(q, e, m, Rate.num(T.wanted_of(q)), {==}, ok)

def under(+m: Nat, +limit: Nat, +pos: E.Pos(m), +le: M.Yes(Nat.is_le(m, limit))) -> M.Yes(Nat.is_lt(Nat.sub(m, 1n), limit)):
  A.lt_of_succ_le(Nat.sub(m, 1n), limit, (%Equal.sym(Nat, 1n+Nat.sub(m, 1n), m, E.pred_succ(m, pos)) : M.Yes(Nat.is_le(_, limit)); le))

def home_put(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, +q: Rate.Request, +limit: Nat, +e: B.Design, +m: Nat, +f: B.Design,
  +shape: M.Yes(E.shaped(home_class(q, limit), f)), +ea: {E.area(f) == E.area(e) : Nat}, +ec: {E.cost(f) == E.cost(e) : Nat},
  +some: E.Pos(Rate.num(T.wanted_of(q))), +lt: M.Yes(Nat.is_lt(Nat.sub(m, 1n), limit)), +ok: M.Yes(L.legal(f, share_of(q, m))),
  t: Stands_by(K, q, with_rates(f, share_of(q, m)), m)) -> Home(K, q, limit, e, m):
  (+s, +ok2, k) = t
  +g = with_rates(f, share_of(q, m))
  +same = with_same(share_of(q, m), f)
  (g,
   Equal.trans(Nat, E.area(g), E.area(f), E.area(e), E.first_of({E.area(g) == E.area(f) : Nat}, {E.cost(g) == E.cost(f) : Nat}, same), ea),
   Equal.trans(Nat, E.cost(g), E.cost(f), E.cost(e), E.second_of({E.area(g) == E.area(f) : Nat}, {E.cost(g) == E.cost(f) : Nat}, same), ec),
   settled_fits(q, f, 4n, limit, 8n, most_links(q, limit), m, some, lt, shape, ok, ok2), s, ok2, k)

def home_tidy(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, ~strict: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> K(q, d, n) -> Lawful(q, d, n),
  ~settles: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> @+ok:M.Yes(L.legal(d, share_of(q, n))) -> K(q, d, n) -> K(q, rates_settled(q, d, n), n),
  ~same: @+q:Rate.Request -> @+d:B.Design -> @+e:B.Design -> @+n:Nat -> Same(d, e) -> K(q, d, n) -> K(q, e, n),
  +q: Rate.Request, +limit: Nat, +e: B.Design, +m: Nat, +pos: E.Pos(m), +le: M.Yes(Nat.is_le(m, limit)), +ok: M.Yes(L.legal(e, share_of(q, m))), k: K(q, e, m),
  t: Tidy_of(home_class(q, limit), e)) -> Home(K, q, limit, e, m):
  (+f, +shape, +ea, +ec, s1, s2, s3) = t
  +ok2 = {legal_same(share_of(q, m), e, f, s1, ok) : M.Yes(L.legal(f, share_of(q, m)))}
  +some = wants(q, f, m, ok2)
  home_put(~K, q, limit, e, m, f, shape, ea, ec, some, under(m, limit, pos, le), ok2,
    settle_by(~K, ~strict, ~settles, q, f, m, some, ok2, same(q, e, f, m, s2, k)))

# A home for every legal design that keeps the rule, up to the limit.
law home_of:
  for ~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type
  for ~strict: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> K(q, d, n) -> Lawful(q, d, n)
  for ~settles: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> @+ok:M.Yes(L.legal(d, share_of(q, n))) -> K(q, d, n) -> K(q, rates_settled(q, d, n), n)
  for ~same: @+q:Rate.Request -> @+d:B.Design -> @+e:B.Design -> @+n:Nat -> Same(d, e) -> K(q, d, n) -> K(q, e, n)
  for +q: Rate.Request
  for +limit: Nat
  for +e: B.Design
  for +m: Nat
  for +pos: E.Pos(m)
  for +small: M.Yes(Nat.is_le(E.area(e), limit))
  for +few: M.Yes(Nat.is_le(m, limit))
  for +ok: M.Yes(L.legal(e, share_of(q, m)))
  for k: K(q, e, m)
  Home(K, q, limit, e, m)

def home_of(K, strict, settles, same, q, limit, e, m, pos, small, few, ok, k):
  home_tidy(~K, ~strict, ~settles, ~same, q, limit, e, m, pos, few, ok, k, tidy(q, e, Nat.sub(m, 1n), limit, rate_table(q, limit), ok, small))

# ---- The best of all designs ----

# (d, n) is beaten by no positive number of copies of any legal design that keeps the rule.
def Unbeaten_by(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, +q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @e:B.Design -> @m:Nat -> E.Pos(m) -> M.Yes(L.legal(e, share_of(q, m))) -> K(q, e, m) -> E.no_worse(d, n, e, m)

# Where the answer is Blank, no design counts at all.
def Top_by(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, +q: Rate.Request, a: L.Answer) -> Type:
  match a:
    case L.Blank{}:
      @e:B.Design -> @m:Nat -> M.Yes(L.legal(e, share_of(q, m))) -> K(q, e, m) -> Empty
    case L.Print{+d, +n}:
      Unbeaten_by(K, q, d, n)

# The answer works (Law.works) and keeps the rule.
def Answers_by(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, +q: Rate.Request, a: L.Answer) -> Type:
  match a:
    case L.Blank{}:
      M.Yes(Nat.is_eq(Rate.num(T.wanted_of(q)), 0n))
    case L.Print{+d, +n}:
      E.Pos(n) & (L.works(q, d, n) & K(q, d, n))

# Where the search starts: nothing if nothing is wanted, else one legal design
# that keeps the rule.
def Start_by(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, +q: Rate.Request, a: L.Answer) -> Type:
  match a:
    case L.Blank{}:
      M.Yes(Nat.is_eq(Rate.num(T.wanted_of(q)), 0n))
    case L.Print{+d, +n}:
      E.Pos(n) & (M.Yes(L.legal(d, share_of(q, n))) & K(q, d, n))

def Best_by(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, +q: Rate.Request) -> Type:
  &a:L.Answer -> Answers_by(K, q, a) & Top_by(K, q, a)

def Task_beats(K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, G: Data, +g: G, +q: Rate.Request, +limit: Nat, +d: B.Design, +n: Nat) -> Type:
  E.Beats(Task<G>, r => x => k => Task_stands(K, G, r, x, k), r => x => in_task(G, r, x), Task{g, q, limit}, candidates(q, limit), d, n)

def beats_home(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, -G: Data, +g: G, +q: Rate.Request, +limit: Nat, +d: B.Design, +n: Nat,
  all: Task_beats(K, G, g, q, limit, d, n), +e: B.Design, +m: Nat, +pos: E.Pos(m), h: Home(K, q, limit, e, m)) -> E.no_worse(d, n, e, m):
  (+f, +ea, +ec, +fit, +s, +ok, k) = h
  %ea : O.no_worse(E.area(d), n, Nat.mul(n, E.cost(d)), _, m, Nat.mul(m, E.cost(e)))
  %ec : O.no_worse(E.area(d), n, Nat.mul(n, E.cost(d)), E.area(f), m, Nat.mul(m, _))
  all(f, m, E.in_designs(q, home_class(q, limit), f, Nat.sub(m, 1n), fit, budget_legal(q, f, m, ok)), fit, pos, (fit, (s, (ok, k))))

# A rival beyond the limit loses to the design that set it.
def beats_far(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, -G: Data, +g: G, +q: Rate.Request, +d: B.Design, +n: Nat, +d0: B.Design, +n0: Nat,
  all: Task_beats(K, G, g, q, limit_of(d0, n0), d, n), +pos0: E.Pos(n0), h0: Home(K, q, limit_of(d0, n0), d0, n0), +e: B.Design, +m: Nat, +pos: E.Pos(m),
  +ok: M.Yes(L.legal(e, share_of(q, m))),
  out: M.Yes(Nat.is_lt(limit_of(d0, n0), E.area(e))) | M.Yes(Nat.is_lt(limit_of(d0, n0), m))) -> E.no_worse(d, n, e, m):
  +k = limit_of(d0, n0)
  E.nw_trans(d, n, d0, n0, e, m, beats_home(~K, G, g, q, k, d, n, all, d0, n0, pos0, h0),
    O.escape(E.area(d0), n0, Nat.mul(n0, E.cost(d0)), E.area(e), m, Nat.mul(m, E.cost(e)), k, covers_some(share_of(q, m), e, ok), pos, A.le_refl(k), out))

def start_home(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, ~strict: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> K(q, d, n) -> Lawful(q, d, n),
  ~settles: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> @+ok:M.Yes(L.legal(d, share_of(q, n))) -> K(q, d, n) -> K(q, rates_settled(q, d, n), n),
  ~same: @+q:Rate.Request -> @+d:B.Design -> @+e:B.Design -> @+n:Nat -> Same(d, e) -> K(q, d, n) -> K(q, e, n),
  +q: Rate.Request, +d0: B.Design, +n0: Nat, +pos0: E.Pos(n0), +ok: M.Yes(L.legal(d0, share_of(q, n0))), k: K(q, d0, n0)) -> Home(K, q, limit_of(d0, n0), d0, n0):
  +a = E.area(d0)
  +c0 = Nat.mul(n0, E.cost(d0))
  +in = {O.bound(a, n0, c0, a, n0, c0, O.refl(a, n0, c0)) : M.Yes(Nat.is_le(Nat.mul(a, n0), limit_of(d0, n0)))}
  home_of(~K, ~strict, ~settles, ~same, q, limit_of(d0, n0), d0, n0, pos0, A.le_trans(a, Nat.mul(a, n0), limit_of(d0, n0), A.le_mul_r(a, n0, pos0), in),
    A.le_trans(n0, Nat.mul(a, n0), limit_of(d0, n0), A.le_mul_l(a, n0, covers_some(share_of(q, n0), d0, ok)), in), ok, k)

def beats_any(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, ~strict: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> K(q, d, n) -> Lawful(q, d, n),
  ~settles: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> @+ok:M.Yes(L.legal(d, share_of(q, n))) -> K(q, d, n) -> K(q, rates_settled(q, d, n), n),
  ~same: @+q:Rate.Request -> @+d:B.Design -> @+e:B.Design -> @+n:Nat -> Same(d, e) -> K(q, d, n) -> K(q, e, n),
  -G: Data, +g: G, +q: Rate.Request, +d: B.Design, +n: Nat, +d0: B.Design, +n0: Nat, all: Task_beats(K, G, g, q, limit_of(d0, n0), d, n),
  +pos0: E.Pos(n0), +ok0: M.Yes(L.legal(d0, share_of(q, n0))), k0: K(q, d0, n0), +e: B.Design, +m: Nat, +pos: E.Pos(m), +ok: M.Yes(L.legal(e, share_of(q, m))), k: K(q, e, m),
  size: M.Yes(Nat.is_le(E.area(e), limit_of(d0, n0))) | M.Yes(Nat.is_lt(limit_of(d0, n0), E.area(e))),
  many: M.Yes(Nat.is_le(m, limit_of(d0, n0))) | M.Yes(Nat.is_lt(limit_of(d0, n0), m))) -> E.no_worse(d, n, e, m):
  match size many:
    case Inl{+a} Inl{+b}:
      beats_home(~K, G, g, q, limit_of(d0, n0), d, n, all, e, m, pos, home_of(~K, ~strict, ~settles, ~same, q, limit_of(d0, n0), e, m, pos, a, b, ok, k))
    case Inl{a} Inr{b}:
      beats_far(~K, G, g, q, d, n, d0, n0, all, pos0, start_home(~K, ~strict, ~settles, ~same, q, d0, n0, pos0, ok0, k0), e, m, pos, ok, Inr{b})
    case Inr{a} o:
      beats_far(~K, G, g, q, d, n, d0, n0, all, pos0, start_home(~K, ~strict, ~settles, ~same, q, d0, n0, pos0, ok0, k0), e, m, pos, ok, Inl{a})

def none_home(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, -G: Data, +g: G, +q: Rate.Request, +limit: Nat,
  no: E.None_works(Task<G>, r => x => k => Task_stands(K, G, r, x, k), r => x => in_task(G, r, x), Task{g, q, limit}, candidates(q, limit)),
  +e: B.Design, +m: Nat, +pos: E.Pos(m), h: Home(K, q, limit, e, m)) -> Empty:
  (+f, ea, ec, +fit, +s, +ok, k) = h
  no(f, m, E.in_designs(q, home_class(q, limit), f, Nat.sub(m, 1n), fit, budget_legal(q, f, m, ok)), fit, pos, (fit, (s, (ok, k))))

# Evidence is used once, and the answer needs it three times: ask the decision again.
def again(-X: Type, w: X, o: X | (X -> Empty)) -> X & X:
  match o:
    case Inl{v}:
      (w, v)
    case Inr{no}:
      Empty.absurd(X & X, no(w))

def again_too(-X: Type, p: X & X, o: X | (X -> Empty)) -> X & (X & X):
  (a, b) = p
  match o:
    case Inl{v}:
      (a, (b, v))
    case Inr{no}:
      Empty.absurd(X & (X & X), no(a))

def answer_of(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, ~strict: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> K(q, d, n) -> Lawful(q, d, n),
  +q: Rate.Request, +limit: Nat, +d: B.Design, +n: Nat, +pos: E.Pos(n), a: Fit_stands(K, q, limit, d, n), b: Fit_stands(K, q, limit, d, n), c: Fit_stands(K, q, limit, d, n)) ->
    Answers_by(K, q, L.Print{d, n}):
  (f1, +s, +ok, k1) = a
  (f2, s2, ok2, k2) = b
  (f3, s3, ok3, k3) = c
  (pos, (stands_work(q, d, n, pos, (s, (ok, strict(q, d, n, k1))), (s, (ok, strict(q, d, n, k2)))), k3))

def answer_put(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, ~strict: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> K(q, d, n) -> Lawful(q, d, n),
  +q: Rate.Request, +limit: Nat, +d: B.Design, +n: Nat, +pos: E.Pos(n), p: Fit_stands(K, q, limit, d, n) & (Fit_stands(K, q, limit, d, n) & Fit_stands(K, q, limit, d, n))) ->
    Answers_by(K, q, L.Print{d, n}):
  (a, b, c) = p
  answer_of(~K, ~strict, q, limit, d, n, pos, a, b, c)

def from_start(~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type, ~strict: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> K(q, d, n) -> Lawful(q, d, n),
  ~settles: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> @+ok:M.Yes(L.legal(d, share_of(q, n))) -> K(q, d, n) -> K(q, rates_settled(q, d, n), n),
  ~same: @+q:Rate.Request -> @+d:B.Design -> @+e:B.Design -> @+n:Nat -> Same(d, e) -> K(q, d, n) -> K(q, e, n),
  ~G: Data, ~decide: @g:G -> @q:Rate.Request -> @limit:Nat -> @d:B.Design -> @n:Nat -> Rule_test(K, q, limit, d, n),
  +g: G, +q: Rate.Request, +d0: B.Design, +n0: Nat, +pos0: E.Pos(n0), +ok0: M.Yes(L.legal(d0, share_of(q, n0))), k0: K(q, d0, n0),
  b: Task_best(K, G, g, q, limit_of(d0, n0))) -> Best_by(K, q):
  match b:
    case Inl{hit}:
      (+d, +n, i, yes, +pos, w, all) = hit
      (L.Print{d, n}, answer_put(~K, ~strict, q, limit_of(d0, n0), d, n, pos,
          again_too(Fit_stands(K, q, limit_of(d0, n0), d, n), again(Fit_stands(K, q, limit_of(d0, n0), d, n), w, decide_fit(~K, ~G, ~decide, g, q, limit_of(d0, n0), d, n)), decide_fit(~K, ~G, ~decide, g, q, limit_of(d0, n0), d, n))),
        +e => +m => +p => +ok => k => beats_any(~K, ~strict, ~settles, ~same, G, g, q, d, n, d0, n0, all, pos0, ok0, k0, e, m, p, ok, k,
          A.le_or_gt(E.area(e), limit_of(d0, n0)), A.le_or_gt(m, limit_of(d0, n0))))
    case Inr{none}:
      Empty.absurd(Best_by(K, q), none_home(~K, G, g, q, limit_of(d0, n0), none, d0, n0, pos0, start_home(~K, ~strict, ~settles, ~same, q, d0, n0, pos0, ok0, k0)))

# For any rule with the four properties: one answer to start from gives the best
# of all designs that keep the rule, in any number of copies.
law best_by_rule:
  for ~K: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> Type
  for ~strict: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> K(q, d, n) -> Lawful(q, d, n)
  for ~settles: @+q:Rate.Request -> @+d:B.Design -> @+n:Nat -> @+ok:M.Yes(L.legal(d, share_of(q, n))) -> K(q, d, n) -> K(q, rates_settled(q, d, n), n)
  for ~same: @+q:Rate.Request -> @+d:B.Design -> @+e:B.Design -> @+n:Nat -> Same(d, e) -> K(q, d, n) -> K(q, e, n)
  for ~G: Data
  for ~decide: @g:G -> @q:Rate.Request -> @limit:Nat -> @d:B.Design -> @n:Nat -> Rule_test(K, q, limit, d, n)
  for +g: G
  for +q: Rate.Request
  for start: L.Answer
  for ok: Start_by(K, q, start)
  Best_by(K, q)

def best_by_rule(K, strict, settles, same, G, decide, g, q, start, ok):
  match start:
    case L.Blank{}:
      +none = {ok : M.Yes(Nat.is_eq(Rate.num(T.wanted_of(q)), 0n))}
      (L.Blank{}, none, +e => +m => +ok => k => idle_legal(q, e, m, none, ok))
    case L.Print{+d0, +n0}:
      (+pos0, +ok0, k0) = ok
      from_start(~K, ~strict, ~settles, ~same, ~G, ~decide, g, q, d0, n0, pos0, ok0, k0, task_best(~K, ~G, ~decide, g, q, limit_of(d0, n0)))

# ---- The law's own rule ----

def lawful_same(+q: Rate.Request, +d: B.Design, +e: B.Design, +n: Nat, s: Same(d, e), k: Lawful(q, d, n)) -> Lawful(q, e, n):
  keeps_same(q, d, e, n, s, k)

# The one open decision for the law as it stands.
def Keeps_test(+q: Rate.Request, +limit: Nat, +d: B.Design, +n: Nat) -> Type:
  Rule_test(Lawful, q, limit, d, n)

def Nothing_works(+q: Rate.Request) -> Type:
  @e:B.Design -> @m:Nat -> L.works(q, e, m) -> Empty

# No positive number of copies of any design that works beats (d, n).
def Unbeaten(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @e:B.Design -> @m:Nat -> E.Pos(m) -> L.works(q, e, m) -> E.no_worse(d, n, e, m)

def Top(+q: Rate.Request, a: L.Answer) -> Type:
  match a:
    case L.Blank{}:
      Nothing_works(q)
    case L.Print{+d, +n}:
      Unbeaten(q, d, n)

def Best_answer(+q: Rate.Request) -> Type:
  &a:L.Answer -> L.answers(q, a) & Top(q, a)

def start_law(+q: Rate.Request, a: L.Answer, ok: L.answers(q, a)) -> Start_by(Lawful, q, a):
  match a:
    case L.Blank{}:
      ok
    case L.Print{+d, +n}:
      (pos, legal, runs, keeps) = ok
      (pos, (legal, keeps))

def blank_law(+q: Rate.Request, +e: B.Design, +m: Nat, t: Top_by(Lawful, q, L.Blank{}), w: L.works(q, e, m)) -> Empty:
  (ok, runs, keeps) = w
  t(e, m, ok, keeps)

def print_law(+q: Rate.Request, +d: B.Design, +n: Nat, +e: B.Design, +m: Nat, p: E.Pos(m), t: Unbeaten_by(Lawful, q, d, n), w: L.works(q, e, m)) -> E.no_worse(d, n, e, m):
  (ok, runs, keeps) = w
  t(e, m, p, ok, keeps)

def top_law(+q: Rate.Request, a: L.Answer, t: Top_by(Lawful, q, a)) -> Top(q, a):
  match a:
    case L.Blank{}:
      +e => +m => w => blank_law(q, e, m, t, w)
    case L.Print{+d, +n}:
      +e => +m => +p => w => print_law(q, d, n, e, m, p, t, w)

def answers_law(+q: Rate.Request, a: L.Answer, t: Answers_by(Lawful, q, a)) -> L.answers(q, a):
  match a:
    case L.Blank{}:
      t
    case L.Print{+d, +n}:
      (pos, w, k) = t
      (pos, w)

def best_law(+q: Rate.Request, b: Best_by(Lawful, q)) -> Best_answer(q):
  (+a, ok, top) = b
  (a, answers_law(q, a, ok), top_law(q, a, top))

# From a decision and one answer for q (Blank where nothing is wanted, else one
# design that works) to the best answer: no design in any number of copies beats
# it. Only the decision is open.
law best_of_all:
  for ~G: Data
  for ~decide: @g:G -> @q:Rate.Request -> @limit:Nat -> @d:B.Design -> @n:Nat -> Keeps_test(q, limit, d, n)
  for +g: G
  for +q: Rate.Request
  for +start: L.Answer
  for ok: L.answers(q, start)
  Best_answer(q)

def best_of_all(G, decide, g, q, start, ok):
  best_law(q, best_by_rule(~Lawful, ~lawful_strict, ~lawful_settled,
    ~lawful_same, ~G, ~decide, g, q, start, start_law(q, start, ok)))

# The kernel checks a template only where it is used with closed arguments: here
# with a decision that can't be called (Empty). With a real one G is Unit.
def undecided(g: Empty, +q: Rate.Request, +limit: Nat, +d: B.Design, +n: Nat) -> Keeps_test(q, limit, d, n):
  Empty.absurd(Keeps_test(q, limit, d, n), g)

def best_undecided(+g: Empty, +q: Rate.Request, +start: L.Answer, ok: L.answers(q, start)) -> Best_answer(q):
  best_of_all(~Empty, ~(g => +q => +limit => +d => +n => undecided(g, q, limit, d, n)), g, q, start, ok)
