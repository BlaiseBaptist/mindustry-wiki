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

# For now the answer's evidence is Stands, twice; stands_work will make it L.answers.
def Stands_as(+q: Rate.Request, a: L.Answer) -> Type:
  match a:
    case L.Blank{}:
      M.Yes(Nat.is_eq(Rate.num(T.wanted_of(q)), 0n))
    case L.Print{+d, +n}:
      E.Pos(n) & (&c:E.Class -> (Fit_stands(q, c, d, n) & Fit_stands(q, c, d, n)))

def Best_answer(+q: Rate.Request) -> Type:
  &a:L.Answer -> Stands_as(q, a) & Top(q, a)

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

def from_start(~G: Data, ~decide: @g:G -> @q:Rate.Request -> @c:E.Class -> @d:B.Design -> @n:Nat -> Keeps_test(q, c, d, n),
  +g: G, +q: Rate.Request, +c: E.Class, +d0: B.Design, +n0: Nat, +pos0: E.Pos(n0), w0: L.works(q, d0, n0), homes: Homes(q, c, limit_of(d0, n0)),
  b: E.Best(Task<G>, r => x => k => Task_stands(G, r, x, k), r => x => in_task(G, r, x), Task{g, q, c}, E.designs(q, c))) -> Best_answer(q):
  match b:
    case Inl{hit}:
      (+d, +n, i, yes, +pos, w, all) = hit
      (L.Print{d, n}, (pos, (c, pair_up(q, c, d, n, w, decide_task(~G, ~decide, Task{g, q, c}, d, n)))),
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

# The kernel checks a template only where it is used with closed arguments: here
# with a decision that can't be called (Empty). With a real one G is Unit.
def undecided(g: Empty, +q: Rate.Request, +c: E.Class, +d: B.Design, +n: Nat) -> Keeps_test(q, c, d, n):
  Empty.absurd(Keeps_test(q, c, d, n), g)

def best_undecided(+g: Empty, +q: Rate.Request, +c: E.Class, start: L.Answer, ok: L.answers(q, start), homes: Start_homes(q, start, c)) -> Best_answer(q):
  best_with_homes(~Empty, ~(g => +q => +c => +d => +n => undecided(g, q, c, d, n)), g, q, c, start, ok, homes)
