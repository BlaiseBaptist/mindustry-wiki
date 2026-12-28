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

def settle_go(+w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +lw: Nat, +lh: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat,
  +some: E.Pos(Rate.num(w)), +ok: M.Yes(L.legal(B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, share_of(Rate.Request{w, cb, sb}, n))),
  +s: Settles(ins, ts, share_of(Rate.Request{w, cb, sb}, n)),
  o: M.Yes(B.placed(B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid})) |
    {B.placed(B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid}) == False{} : Bool},
  keeps: E.Keeps(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid}, n)) ->
    Stands(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid}, n):
  match o:
    case Inl{+pl}:
      +j = Nat.sub(n, 1n)
      (settle_twice(ins, share_of(Rate.Request{w, cb, sb}, n), E.first_of(M.Yes(lowers(ins, share_of(Rate.Request{w, cb, sb}, n), others(ins, M.Coal{}), others(ins, M.Sand{}))),
         M.Both(M.Yes(topped(ins)), M.Both(M.Yes(real(ins)), M.Yes(carried(ins, ts)))), s)),
       new_legal(lw, lh, ts, ins, outs, grid, M.share(w, j), M.share(cb, j), M.share(sb, j), ok, pl, s), keeps)
    case Inr{+e}:
      +d2 = {B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid} : B.Design}
      +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
      Empty.absurd(Stands(Rate.Request{w, cb, sb}, d2, n), goes_not_dead(Rate.Request{w, cb, sb}, d2, n, l, some, e,
        first_goes(w, cb, sb, lw, lh, ts, settle(ins, share_of(Rate.Request{w, cb, sb}, n)), outs, grid, n, l, keeps)))

# The inlet rates may be chosen from q and the number of copies alone, however
# many inlets an item has.
law settle_works:
  for q: Rate.Request
  for d: B.Design
  for +n: Nat
  for +some: E.Pos(Rate.num(T.wanted_of(q)))
  for w: L.works(q, d, n)
  Stands(q, with_rates(d, share_of(q, n)), n)

def settle_works(q, d, n, some, w):
  match q d:
    case Rate.Request{+wa, +cb, +sb} B.Design{B.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      (+ok, runs, keeps) = w
      +j = Nat.sub(n, 1n)
      +q0 = {Rate.Request{wa, cb, sb} : Rate.Request}
      +d0 = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
      +s = settles(lw, lh, ts, ins, outs, grid, M.share(wa, j), M.share(cb, j), M.share(sb, j), ok)
      +ec = L.enough(ins, M.Coal{}, M.share(wa, j))
      +es = L.enough(ins, M.Sand{}, Rate.scale(2n, M.share(wa, j)))
      +ok2 = M.right(B.legal(d0, share_of(q0, n)), ec && es, ok)
      +d2 = {B.Design{B.Layout{lw, lh, ts}, settle(ins, share_of(q0, n)), outs, grid} : B.Design}
      settle_go(wa, cb, sb, lw, lh, ts, ins, outs, grid, n, some, ok, s, F.cases(B.placed(d2)),
        keeps_settled(wa, cb, sb, lw, lh, ts, ins, outs, grid, n, s, M.left(ec, es, ok2), M.right(ec, es, ok2), keeps))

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

# ---- The best over the class ----
# Given is whatever a decision wants besides (Unit: nothing).

type Task<G: Data> is Data:
  Task{given: G, q: Rate.Request, c: E.Class}

def in_task(-G: Data, r: Task<G>, d: B.Design) -> Bool:
  match r:
    case Task{g, q, c}:
      E.fits(c, d)

def most_task(-G: Data, r: Task<G>, d: B.Design) -> Nat:
  match r:
    case Task{g, q, c}:
      E.most_copies(q, d)

# A design of the class that stands.
def Fit_stands(+q: Rate.Request, +c: E.Class, +d: B.Design, +n: Nat) -> Type:
  M.Yes(E.fits(c, d)) & Stands(q, d, n)

def Task_stands(-G: Data, r: Task<G>, +d: B.Design, +n: Nat) -> Type:
  match r:
    case Task{g, +q, +c}:
      Fit_stands(q, c, d, n)

# The decision that is open: for a legal design of the class with settled rates.
def Keeps_test(+q: Rate.Request, +c: E.Class, +d: B.Design, +n: Nat) -> Type:
  M.Yes(E.fits(c, d)) -> M.Yes(settled(q, d, n)) -> M.Yes(L.legal(d, share_of(q, n))) ->
    L.keeps(L.Filed{}, q, d, n) | (L.keeps(L.Filed{}, q, d, n) -> Empty)

def last_keeps(-q: Rate.Request, -c: E.Class, -d: B.Design, -n: Nat, w: Fit_stands(q, c, d, n), no: L.keeps(L.Filed{}, q, d, n) -> Empty) -> Empty:
  (f, s, ok, k) = w
  no(k)

def with_keeps(-q: Rate.Request, -c: E.Class, -d: B.Design, -n: Nat, +f: M.Yes(E.fits(c, d)), +s: M.Yes(settled(q, d, n)),
  +ok: M.Yes(L.legal(d, share_of(q, n))), o: L.keeps(L.Filed{}, q, d, n) | (L.keeps(L.Filed{}, q, d, n) -> Empty)) ->
    Fit_stands(q, c, d, n) | (Fit_stands(q, c, d, n) -> Empty):
  match o:
    case Inl{k}:
      Inl{(f, s, ok, k)}
    case Inr{no}:
      Inr{w => last_keeps(q, c, d, n, w, no)}

def unfit(-q: Rate.Request, -c: E.Class, -d: B.Design, -n: Nat, no: M.Yes(E.fits(c, d)) -> Empty, w: Fit_stands(q, c, d, n)) -> Empty:
  (f, s) = w
  no(f)

def unsettled(-q: Rate.Request, -c: E.Class, -d: B.Design, -n: Nat, no: M.Yes(settled(q, d, n)) -> Empty, w: Fit_stands(q, c, d, n)) -> Empty:
  (f, s, r) = w
  no(s)

def unlawful(-q: Rate.Request, -c: E.Class, -d: B.Design, -n: Nat, no: M.Yes(L.legal(d, share_of(q, n))) -> Empty, w: Fit_stands(q, c, d, n)) -> Empty:
  (f, s, ok, k) = w
  no(ok)

def test_legal(-q: Rate.Request, -c: E.Class, -d: B.Design, -n: Nat, +f: M.Yes(E.fits(c, d)), +s: M.Yes(settled(q, d, n)),
  t: M.Yes(L.legal(d, share_of(q, n))) | (M.Yes(L.legal(d, share_of(q, n))) -> Empty), decide: Keeps_test(q, c, d, n)) ->
    Fit_stands(q, c, d, n) | (Fit_stands(q, c, d, n) -> Empty):
  match t:
    case Inl{+ok}:
      with_keeps(q, c, d, n, f, s, ok, decide(f, s, ok))
    case Inr{no}:
      Inr{w => unlawful(q, c, d, n, no, w)}

def test_settled(+q: Rate.Request, -c: E.Class, +d: B.Design, +n: Nat, +f: M.Yes(E.fits(c, d)),
  t: M.Yes(settled(q, d, n)) | (M.Yes(settled(q, d, n)) -> Empty), decide: Keeps_test(q, c, d, n)) ->
    Fit_stands(q, c, d, n) | (Fit_stands(q, c, d, n) -> Empty):
  match t:
    case Inl{+s}:
      test_legal(q, c, d, n, f, s, E.legal_test(L.legal(d, share_of(q, n)), F.cases(L.legal(d, share_of(q, n)))), decide)
    case Inr{no}:
      Inr{w => unsettled(q, c, d, n, no, w)}

def test_fits(+q: Rate.Request, -c: E.Class, +d: B.Design, +n: Nat,
  t: M.Yes(E.fits(c, d)) | (M.Yes(E.fits(c, d)) -> Empty), decide: Keeps_test(q, c, d, n)) ->
    Fit_stands(q, c, d, n) | (Fit_stands(q, c, d, n) -> Empty):
  match t:
    case Inl{+f}:
      test_settled(q, c, d, n, f, E.legal_test(settled(q, d, n), F.cases(settled(q, d, n))), decide)
    case Inr{no}:
      Inr{w => unfit(q, c, d, n, no, w)}

def decide_task(~G: Data, ~decide: @g:G -> @q:Rate.Request -> @c:E.Class -> @d:B.Design -> @n:Nat -> Keeps_test(q, c, d, n),
  r: Task<G>, +d: B.Design, +n: Nat) -> Task_stands(G, r, d, n) | (Task_stands(G, r, d, n) -> Empty):
  match r:
    case Task{g, +q, +c}:
      test_fits(q, c, d, n, E.legal_test(E.fits(c, d), F.cases(E.fits(c, d))), decide(g, q, c, d, n))

def budget_legal(+q: Rate.Request, +d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, share_of(q, n)))) -> M.Yes(B.legal(d, share_of(q, n))):
  +s = share_of(q, n)
  M.left(B.legal(d, s), L.enough(L.inlets(d), M.Coal{}, L.use(s, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(s, M.Sand{})), ok)

def capped_task(-G: Data, r: Task<G>, +d: B.Design, +n: Nat, yes: M.Yes(in_task(G, r, d)), w: Task_stands(G, r, d, n)) ->
    M.Yes(Nat.is_le(n, most_task(G, r, d))):
  match r:
    case Task{g, +q, +c}:
      (f, s, +ok, k) = w
      E.few_copies(q, c, d, n, f, budget_legal(q, d, n, ok))

def task_best(~G: Data, ~decide: @g:G -> @q:Rate.Request -> @c:E.Class -> @d:B.Design -> @n:Nat -> Keeps_test(q, c, d, n),
  +g: G, +q: Rate.Request, +c: E.Class) ->
    E.Best(Task<G>, r => d => n => Task_stands(G, r, d, n), r => d => in_task(G, r, d), Task{g, q, c}, E.designs(q, c)):
  E.search(~Task<G>, ~(r => d => n => Task_stands(G, r, d, n)), ~(r => d => in_task(G, r, d)), ~(r => d => most_task(G, r, d)),
    ~(r => +d => +n => decide_task(~G, ~decide, r, d, n)), ~(r => +d => +n => yes => w => capped_task(G, r, d, n, yes, w)),
    E.designs(q, c), Task{g, q, c})

# ---- The best of all designs ----

# No positive number of copies of any design that works beats (d, n).
def Unbeaten(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @e:B.Design -> @m:Nat -> E.Pos(m) -> L.works(q, e, m) -> E.no_worse(d, n, e, m)

# A rival's home: a design of the class that stands, as large and as dear.
def Home(+q: Rate.Request, +c: E.Class, +e: B.Design, +m: Nat) -> Type:
  &f:B.Design -> M.Yes(E.fits(c, f)) & {E.area(f) == E.area(e) : Nat} & {E.cost(f) == E.cost(e) : Nat} & Stands(q, f, m)

def Homes(+q: Rate.Request, +c: E.Class, +limit: Nat) -> Type:
  @e:B.Design -> @m:Nat -> E.Pos(m) -> M.Yes(Nat.is_le(E.area(e), limit)) -> M.Yes(Nat.is_le(m, limit)) -> L.works(q, e, m) -> Home(q, c, e, m)

def limit_of(+d: B.Design, +n: Nat) -> Nat:
  O.span(E.area(d), n)

def Task_beats(G: Data, +g: G, +q: Rate.Request, +c: E.Class, +d: B.Design, +n: Nat) -> Type:
  E.Beats(Task<G>, r => x => k => Task_stands(G, r, x, k), r => x => in_task(G, r, x), Task{g, q, c}, E.designs(q, c), d, n)

def beats_home(-G: Data, +g: G, +q: Rate.Request, +c: E.Class, +d: B.Design, +n: Nat, all: Task_beats(G, g, q, c, d, n),
  +e: B.Design, +m: Nat, +pos: E.Pos(m), h: Home(q, c, e, m)) -> E.no_worse(d, n, e, m):
  (+f, +fit, +ea, +ec, +s, +ok, k) = h
  %ea : O.no_worse(E.area(d), n, Nat.mul(n, E.cost(d)), _, m, Nat.mul(m, E.cost(e)))
  %ec : O.no_worse(E.area(d), n, Nat.mul(n, E.cost(d)), E.area(f), m, Nat.mul(m, _))
  all(f, m, E.in_designs(q, c, f, Nat.sub(m, 1n), fit, budget_legal(q, f, m, ok)), fit, pos, (fit, (s, (ok, k))))

# A rival beyond the limit loses to the design that set it.
def beats_far(-G: Data, +g: G, +q: Rate.Request, +c: E.Class, +d: B.Design, +n: Nat, all: Task_beats(G, g, q, c, d, n),
  +d0: B.Design, +n0: Nat, +pos0: E.Pos(n0), h0: Home(q, c, d0, n0), +e: B.Design, +m: Nat, +pos: E.Pos(m),
  w: L.works(q, e, m), out: M.Yes(Nat.is_lt(limit_of(d0, n0), E.area(e))) | M.Yes(Nat.is_lt(limit_of(d0, n0), m))) -> E.no_worse(d, n, e, m):
  (+ok, more) = w
  +k = limit_of(d0, n0)
  E.nw_trans(d, n, d0, n0, e, m, beats_home(G, g, q, c, d, n, all, d0, n0, pos0, h0),
    O.escape(E.area(d0), n0, Nat.mul(n0, E.cost(d0)), E.area(e), m, Nat.mul(m, E.cost(e)), k, covers_some(share_of(q, m), e, ok), pos, A.le_refl(k), out))

def start_home(+q: Rate.Request, +c: E.Class, +d0: B.Design, +n0: Nat, +pos0: E.Pos(n0), homes: Homes(q, c, limit_of(d0, n0)),
  w0: L.works(q, d0, n0)) -> Home(q, c, d0, n0):
  (+ok, more) = w0
  +a = E.area(d0)
  +c0 = Nat.mul(n0, E.cost(d0))
  +in = {O.bound(a, n0, c0, a, n0, c0, O.refl(a, n0, c0)) : M.Yes(Nat.is_le(Nat.mul(a, n0), limit_of(d0, n0)))}
  homes(d0, n0, pos0, A.le_trans(a, Nat.mul(a, n0), limit_of(d0, n0), A.le_mul_r(a, n0, pos0), in),
    A.le_trans(n0, Nat.mul(a, n0), limit_of(d0, n0), A.le_mul_l(a, n0, covers_some(share_of(q, n0), d0, ok)), in), (ok, more))

def beats_any(-G: Data, +g: G, +q: Rate.Request, +c: E.Class, +d: B.Design, +n: Nat, all: Task_beats(G, g, q, c, d, n),
  +d0: B.Design, +n0: Nat, +pos0: E.Pos(n0), w0: L.works(q, d0, n0), homes: Homes(q, c, limit_of(d0, n0)),
  +e: B.Design, +m: Nat, +pos: E.Pos(m), w: L.works(q, e, m),
  size: M.Yes(Nat.is_le(E.area(e), limit_of(d0, n0))) | M.Yes(Nat.is_lt(limit_of(d0, n0), E.area(e))),
  many: M.Yes(Nat.is_le(m, limit_of(d0, n0))) | M.Yes(Nat.is_lt(limit_of(d0, n0), m))) -> E.no_worse(d, n, e, m):
  match size many:
    case Inl{a} Inl{b}:
      beats_home(G, g, q, c, d, n, all, e, m, pos, homes(e, m, pos, a, b, w))
    case Inl{a} Inr{b}:
      beats_far(G, g, q, c, d, n, all, d0, n0, pos0, start_home(q, c, d0, n0, pos0, homes, w0), e, m, pos, w, Inr{b})
    case Inr{a} o:
      beats_far(G, g, q, c, d, n, all, d0, n0, pos0, start_home(q, c, d0, n0, pos0, homes, w0), e, m, pos, w, Inl{a})

def none_home(-G: Data, +g: G, +q: Rate.Request, +c: E.Class,
  no: E.None_works(Task<G>, r => x => k => Task_stands(G, r, x, k), r => x => in_task(G, r, x), Task{g, q, c}, E.designs(q, c)),
  +e: B.Design, +m: Nat, +pos: E.Pos(m), h: Home(q, c, e, m)) -> Empty:
  (+f, +fit, ea, ec, +s, +ok, k) = h
  no(f, m, E.in_designs(q, c, f, Nat.sub(m, 1n), fit, budget_legal(q, f, m, ok)), fit, pos, (fit, (s, (ok, k))))

# ---- The answer ----

def Nothing_works(+q: Rate.Request) -> Type:
  @e:B.Design -> @m:Nat -> L.works(q, e, m) -> Empty

# No design in any number of copies beats the answer; where the answer is
# Blank, none works at all.
def Top(+q: Rate.Request, a: L.Answer) -> Type:
  match a:
    case L.Blank{}:
      Nothing_works(q)
    case L.Print{+d, +n}:
      Unbeaten(q, d, n)

def Best_answer(+q: Rate.Request) -> Type:
  &a:L.Answer -> L.answers(q, a) & Top(q, a)

def idle(q: Rate.Request, +none: M.Yes(Nat.is_eq(Rate.num(T.wanted_of(q)), 0n)), +e: B.Design, +m: Nat, w: L.works(q, e, m)) -> Empty:
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      (+ok, more) = w
      Table.idle_never(Rate.Request{wanted, coal, sand}, e, Nat.sub(m, 1n), none, ok)

# Evidence is used once, and the answer needs it twice: ask the decision again.
def pair_up(-q: Rate.Request, -c: E.Class, -d: B.Design, -n: Nat, w: Fit_stands(q, c, d, n),
  o: Fit_stands(q, c, d, n) | (Fit_stands(q, c, d, n) -> Empty)) -> Fit_stands(q, c, d, n) & Fit_stands(q, c, d, n):
  match o:
    case Inl{v}:
      (w, v)
    case Inr{no}:
      Empty.absurd(Fit_stands(q, c, d, n) & Fit_stands(q, c, d, n), no(w))

def both_stand(+q: Rate.Request, -c: E.Class, +d: B.Design, +n: Nat, +pos: E.Pos(n), p: Fit_stands(q, c, d, n) & Fit_stands(q, c, d, n)) -> L.works(q, d, n):
  (a, b) = p
  (f1, s1) = a
  (f2, s2) = b
  stands_work(q, d, n, pos, s1, s2)

def from_start(~G: Data, ~decide: @g:G -> @q:Rate.Request -> @c:E.Class -> @d:B.Design -> @n:Nat -> Keeps_test(q, c, d, n),
  +g: G, +q: Rate.Request, +c: E.Class, +d0: B.Design, +n0: Nat, +pos0: E.Pos(n0), w0: L.works(q, d0, n0), homes: Homes(q, c, limit_of(d0, n0)),
  b: E.Best(Task<G>, r => x => k => Task_stands(G, r, x, k), r => x => in_task(G, r, x), Task{g, q, c}, E.designs(q, c))) -> Best_answer(q):
  match b:
    case Inl{hit}:
      (+d, +n, i, yes, +pos, w, all) = hit
      (L.Print{d, n}, (pos, both_stand(q, c, d, n, pos, pair_up(q, c, d, n, w, decide_task(~G, ~decide, Task{g, q, c}, d, n)))),
        +e => +m => +p => v => beats_any(G, g, q, c, d, n, all, d0, n0, pos0, w0, homes, e, m, p, v,
          A.le_or_gt(E.area(e), limit_of(d0, n0)), A.le_or_gt(m, limit_of(d0, n0))))
    case Inr{none}:
      Empty.absurd(Best_answer(q), none_home(G, g, q, c, none, d0, n0, pos0, start_home(q, c, d0, n0, pos0, homes, w0)))

def Start_homes(+q: Rate.Request, a: L.Answer, +c: E.Class) -> Type:
  match a:
    case L.Blank{}:
      Unit
    case L.Print{+d, +n}:
      Homes(q, c, limit_of(d, n))

# From one answer to the best. c: a class with a home for every rival no larger
# than the score of the start.
law best_with_homes:
  for ~G: Data
  for ~decide: @g:G -> @q:Rate.Request -> @c:E.Class -> @d:B.Design -> @n:Nat -> Keeps_test(q, c, d, n)
  for +g: G
  for +q: Rate.Request
  for +c: E.Class
  for start: L.Answer
  for ok: L.answers(q, start)
  for homes: Start_homes(q, start, c)
  Best_answer(q)

def best_with_homes(G, decide, g, q, c, start, ok, homes):
  match start:
    case L.Blank{}:
      +none = {ok : M.Yes(Nat.is_eq(Rate.num(T.wanted_of(q)), 0n))}
      (L.Blank{}, none, +e => +m => w => idle(q, none, e, m, w))
    case L.Print{+d0, +n0}:
      (+pos0, w0) = ok
      from_start(~G, ~decide, g, q, c, d0, n0, pos0, w0, homes, task_best(~G, ~decide, g, q, c))

# ---- Homes from shapes ----
# With the rates settled, a home needs only the class's shape: a design in the
# corner at, at with targets and links within reach, that works like the rival.

def Shape_of(+q: Rate.Request, +c: E.Class, +e: B.Design, +m: Nat) -> Type:
  &f:B.Design -> M.Yes(E.shaped(c, f)) & {E.area(f) == E.area(e) : Nat} & {E.cost(f) == E.cost(e) : Nat} & L.works(q, f, m)

def Shapes(+q: Rate.Request, +c: E.Class, +limit: Nat) -> Type:
  @e:B.Design -> @m:Nat -> M.Yes(Nat.is_le(E.area(e), limit)) -> L.works(q, e, m) -> Shape_of(q, c, e, m)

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

def home_of(+q: Rate.Request, +at: Nat, +limit: Nat, +reach: Nat, +links: Nat, +e: B.Design, +m: Nat, +f: B.Design,
  +shape: M.Yes(E.shaped(E.Class{at, limit, reach, links, rate_table(q, limit)}, f)), +ea: {E.area(f) == E.area(e) : Nat}, +ec: {E.cost(f) == E.cost(e) : Nat},
  +some: E.Pos(Rate.num(T.wanted_of(q))), +lt: M.Yes(Nat.is_lt(Nat.sub(m, 1n), limit)), +ok: M.Yes(L.legal(f, share_of(q, m))), t: Stands(q, with_rates(f, share_of(q, m)), m)) ->
    Home(q, E.Class{at, limit, reach, links, rate_table(q, limit)}, e, m):
  (+s, +ok2, keeps) = t
  +g = with_rates(f, share_of(q, m))
  +same = with_same(share_of(q, m), f)
  (g, settled_fits(q, f, at, limit, reach, links, m, some, lt, shape, ok, ok2),
   Equal.trans(Nat, E.area(g), E.area(f), E.area(e), E.first_of({E.area(g) == E.area(f) : Nat}, {E.cost(g) == E.cost(f) : Nat}, same), ea),
   Equal.trans(Nat, E.cost(g), E.cost(f), E.cost(e), E.second_of({E.area(g) == E.area(f) : Nat}, {E.cost(g) == E.cost(f) : Nat}, same), ec),
   s, ok2, keeps)

def settle_home(+q: Rate.Request, +at: Nat, +limit: Nat, +reach: Nat, +links: Nat, +e: B.Design, +m: Nat, +pos: E.Pos(m), +le: M.Yes(Nat.is_le(m, limit)),
  s: Shape_of(q, E.Class{at, limit, reach, links, rate_table(q, limit)}, e, m)) -> Home(q, E.Class{at, limit, reach, links, rate_table(q, limit)}, e, m):
  (+f, +shape, +ea, +ec, +ok, more) = s
  +some = wants(q, f, m, ok)
  home_of(q, at, limit, reach, links, e, m, f, shape, ea, ec, some, under(m, limit, pos, le), ok, settle_works(q, f, m, some, (ok, more)))

def shapes_homes(+q: Rate.Request, +at: Nat, +limit: Nat, +reach: Nat, +links: Nat, shapes: Shapes(q, E.Class{at, limit, reach, links, rate_table(q, limit)}, limit)) ->
    Homes(q, E.Class{at, limit, reach, links, rate_table(q, limit)}, limit):
  +e => +m => +pos => +small => +few => w => settle_home(q, at, limit, reach, links, e, m, pos, few, shapes(e, m, small, w))

def score_limit(a: L.Answer) -> Nat:
  match a:
    case L.Blank{}:
      0n
    case L.Print{+d, +n}:
      limit_of(d, n)

# The class for q and a limit on the tiles.
def class_of(+q: Rate.Request, +at: Nat, +reach: Nat, +links: Nat, +limit: Nat) -> E.Class:
  E.Class{at, limit, reach, links, rate_table(q, limit)}

def homes_from(+q: Rate.Request, +at: Nat, +reach: Nat, +links: Nat, start: L.Answer,
  shapes: Shapes(q, class_of(q, at, reach, links, score_limit(start)), score_limit(start))) -> Start_homes(q, start, class_of(q, at, reach, links, score_limit(start))):
  match start:
    case L.Blank{}:
      Unit{}
    case L.Print{+d, +n}:
      shapes_homes(q, at, limit_of(d, n), reach, links, shapes)

# With rates settled: what is left of homes is the shape.
law best_with_shapes:
  for ~G: Data
  for ~decide: @g:G -> @q:Rate.Request -> @c:E.Class -> @d:B.Design -> @n:Nat -> Keeps_test(q, c, d, n)
  for +g: G
  for +q: Rate.Request
  for +at: Nat
  for +reach: Nat
  for +links: Nat
  for +start: L.Answer
  for ok: L.answers(q, start)
  for shapes: Shapes(q, class_of(q, at, reach, links, score_limit(start)), score_limit(start))
  Best_answer(q)

def best_with_shapes(G, decide, g, q, at, reach, links, start, ok, shapes):
  best_with_homes(~G, ~decide, g, q, class_of(q, at, reach, links, score_limit(start)), start, ok, homes_from(q, at, reach, links, start, shapes))

# The kernel checks a template only where it is used with closed arguments: here
# with a decision that can't be called (Empty). With a real one G is Unit.
def undecided(g: Empty, +q: Rate.Request, +c: E.Class, +d: B.Design, +n: Nat) -> Keeps_test(q, c, d, n):
  Empty.absurd(Keeps_test(q, c, d, n), g)

def shapes_undecided(+g: Empty, +q: Rate.Request, +at: Nat, +reach: Nat, +links: Nat, +start: L.Answer, ok: L.answers(q, start),
  shapes: Shapes(q, class_of(q, at, reach, links, score_limit(start)), score_limit(start))) -> Best_answer(q):
  best_with_shapes(~Empty, ~(g => +q => +c => +d => +n => undecided(g, q, c, d, n)), g, q, at, reach, links, start, ok, shapes)
