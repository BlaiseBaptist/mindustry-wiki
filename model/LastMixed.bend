import Base
import ./Arith.bend as A
import ./BlockPlace.bend as BP
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastAnyBuild.bend as X
import ./LastPlan.bend as W
import ./LastSorted.bend as D
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# The outlets of a print are the plan's in some order if each list has the other's and neither has one twice. The two inlets, one for coal and
# one for sand, are the plan's one way or the other.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# ---- Outlets ----

def rot_true(a: Game.Rot, b: Game.Rot, +h: Yes(P.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.South{}:
      {==}

def out_true(a: P.Outlet, b: P.Outlet, +h: Yes(X.outlet_is(a, b))) -> {a == b : P.Outlet}:
  match a b:
    case P.Outlet{+x, +y, +s} P.Outlet{+u, +v, +r}:
      +k = {M.right(Nat.is_eq(x, u), Nat.is_eq(y, v) && P.same_rot(s, r), h) : Yes(Nat.is_eq(y, v) && P.same_rot(s, r))}
      %A.eq_of_is_eq(x, u, M.left(Nat.is_eq(x, u), Nat.is_eq(y, v) && P.same_rot(s, r), h)) : {P.Outlet{x, y, s} == P.Outlet{_, v, r} : P.Outlet}
      %A.eq_of_is_eq(y, v, M.left(Nat.is_eq(y, v), P.same_rot(s, r), k)) : {P.Outlet{x, y, s} == P.Outlet{x, _, r} : P.Outlet}
      %rot_true(s, r, M.right(Nat.is_eq(y, v), P.same_rot(s, r), k)) : {P.Outlet{x, y, s} == P.Outlet{x, y, _} : P.Outlet}
      {==}

def has(ps: +List<P.Outlet>, +o: P.Outlet) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      X.outlet_is(p, o) || has(r, o)

def once(ps: +List<P.Outlet>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, +r}:
      Bool.not(has(r, p)) && once(r)

def all_in(cs: +List<P.Outlet>, +ps: +List<P.Outlet>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      has(ps, c) && all_in(r, ps)

def has_of(cs: +List<P.Outlet>, +ps: +List<P.Outlet>, +o: P.Outlet, +h: Yes(all_in(cs, ps)), +k: Yes(has(cs, o))) -> Yes(has(ps, o)):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(has(ps, o)), M.clash(k))
    case Con{+c, +r}:
      D.or_do(X.outlet_is(c, o), has(r, o), Yes(has(ps, o)), k,
        +y => (%out_true(c, o, y) : Yes(has(ps, _))
          M.left(has(ps, c), all_in(r, ps), h)),
        +y => has_of(r, ps, o, M.right(has(ps, c), all_in(r, ps), h), y))

def more(cs: +List<P.Outlet>, +p: P.Outlet, +ps: +List<P.Outlet>, +h: Yes(all_in(cs, ps))) -> Yes(all_in(cs, p <> ps)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      M.joined(X.outlet_is(p, c) || has(ps, c), all_in(r, p <> ps), D.or_r(X.outlet_is(p, c), has(ps, c), M.left(has(ps, c), all_in(r, ps), h)), more(r, p, ps, M.right(has(ps, c), all_in(r, ps), h)))

def own(cs: +List<P.Outlet>) -> Yes(all_in(cs, cs)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      M.joined(X.outlet_is(c, c) || has(r, c), all_in(r, c <> r), D.or_l(X.outlet_is(c, c), has(r, c), X.outlet_self(c)), more(r, c, r, own(r)))

# With p put in second.
def second(cs: +List<P.Outlet>, +t: P.Outlet, +p: P.Outlet, +ps: +List<P.Outlet>, +h: Yes(all_in(cs, t <> ps))) -> Yes(all_in(cs, t <> (p <> ps))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +a = {X.outlet_is(t, c) : Bool}
      +b = {X.outlet_is(p, c) : Bool}
      M.joined(a || (b || has(ps, c)), all_in(r, t <> (p <> ps)), D.or_do(a, has(ps, c), Yes(a || (b || has(ps, c))), M.left(a || has(ps, c), all_in(r, t <> ps), h),
        +y => D.or_l(a, b || has(ps, c), y), +y => D.or_r(a, b || has(ps, c), D.or_r(b, has(ps, c), y))), second(r, t, p, ps, M.right(a || has(ps, c), all_in(r, t <> ps), h)))

# Without p, which none of them is.
def less(cs: +List<P.Outlet>, +p: P.Outlet, +ps: +List<P.Outlet>, +h: Yes(all_in(cs, p <> ps)), +n: Yes(Bool.not(has(cs, p)))) -> Yes(all_in(cs, ps)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +a = {X.outlet_is(p, c) : Bool}
      M.joined(has(ps, c), all_in(r, ps), D.or_do(a, has(ps, c), Yes(has(ps, c)), M.left(a || has(ps, c), all_in(r, p <> ps), h),
        +y => Empty.absurd(Yes(has(ps, c)), D.both_ways(has(c <> r, p), n, D.or_l(X.outlet_is(c, p), has(r, p), (%Equal.sym(P.Outlet, p, c, out_true(p, c, y)) : Yes(X.outlet_is(c, _))
          X.outlet_self(c))))), +y => y),
        less(r, p, ps, M.right(a || has(ps, c), all_in(r, p <> ps), h), D.not_if(has(r, p), +y => D.both_ways(has(c <> r, p), n, D.or_r(X.outlet_is(c, p), has(r, p), y)))))

def four(+t: P.Outlet, +us: +List<P.Outlet>, +v: +List<P.Outlet>) -> Bool:
  once(v) && (Bool.not(has(v, t)) && (all_in(us, t <> v) && all_in(v, us)))

def four_a(+t: P.Outlet, +us: +List<P.Outlet>, +v: +List<P.Outlet>, +h: Yes(four(t, us, v))) -> Yes(once(v)):
  +a = {once(v) : Bool}
  +b = {Bool.not(has(v, t)) : Bool}
  +c = {all_in(us, t <> v) : Bool}
  +d = {all_in(v, us) : Bool}
  M.left(a, b && (c && d), h)

def four_b(+t: P.Outlet, +us: +List<P.Outlet>, +v: +List<P.Outlet>, +h: Yes(four(t, us, v))) -> Yes(Bool.not(has(v, t))):
  +a = {once(v) : Bool}
  +b = {Bool.not(has(v, t)) : Bool}
  +c = {all_in(us, t <> v) : Bool}
  +d = {all_in(v, us) : Bool}
  M.left(b, c && d, M.right(a, b && (c && d), h))

def four_c(+t: P.Outlet, +us: +List<P.Outlet>, +v: +List<P.Outlet>, +h: Yes(four(t, us, v))) -> Yes(all_in(us, t <> v)):
  +a = {once(v) : Bool}
  +b = {Bool.not(has(v, t)) : Bool}
  +c = {all_in(us, t <> v) : Bool}
  +d = {all_in(v, us) : Bool}
  M.left(c, d, M.right(b, c && d, M.right(a, b && (c && d), h)))

def four_d(+t: P.Outlet, +us: +List<P.Outlet>, +v: +List<P.Outlet>, +h: Yes(four(t, us, v))) -> Yes(all_in(v, us)):
  +a = {once(v) : Bool}
  +b = {Bool.not(has(v, t)) : Bool}
  +c = {all_in(us, t <> v) : Bool}
  +d = {all_in(v, us) : Bool}
  M.right(c, d, M.right(b, c && d, M.right(a, b && (c && d), h)))

def four_of(+t: P.Outlet, +us: +List<P.Outlet>, +v: +List<P.Outlet>, +h1: Yes(once(v)), +h2: Yes(Bool.not(has(v, t))), +h3: Yes(all_in(us, t <> v)), +h4: Yes(all_in(v, us))) -> Yes(four(t, us, v)):
  M.joined(once(v), Bool.not(has(v, t)) && (all_in(us, t <> v) && all_in(v, us)), h1, M.joined(Bool.not(has(v, t)), all_in(us, t <> v) && all_in(v, us), h2, M.joined(all_in(us, t <> v), all_in(v, us), h3, h4)))

# us without t: v.
def Pulled(+t: P.Outlet, +us: +List<P.Outlet>, +m: Maybe<&2, +List<P.Outlet>>) -> Type:
  &v:+List<P.Outlet> -> M.Both({m == Some{v} : Maybe<&2, +List<P.Outlet>>}, Yes(four(t, us, v)))

def pull_on(+t: P.Outlet, +u: P.Outlet, +r: +List<P.Outlet>, +m: Maybe<&2, +List<P.Outlet>>, +no: Yes(Bool.not(X.outlet_is(u, t))), +nu: Yes(Bool.not(has(r, u))), p: Pulled(t, r, m)) -> Pulled(t, u <> r, X.put(~P.Outlet, u, m)):
  (+v, a) = p
  (+e, +f) = a
  +o = {four_a(t, r, v, f) : Yes(once(v))}
  +n = {four_b(t, r, v, f) : Yes(Bool.not(has(v, t)))}
  +x = {four_c(t, r, v, f) : Yes(all_in(r, t <> v))}
  +y = {four_d(t, r, v, f) : Yes(all_in(v, r))}
  (u <> v, (Equal.cong(Maybe<&2, +List<P.Outlet>>, Maybe<&2, +List<P.Outlet>>, z => X.put(~P.Outlet, u, z), m, Some{v}, e), four_of(t, u <> r, u <> v, M.joined(Bool.not(has(v, u)), once(v), D.not_if(has(v, u), +h => D.both_ways(has(r, u), nu, has_of(v, r, u, y, h))), o),
    D.not_if(X.outlet_is(u, t) || has(v, t), +h => D.or_do(X.outlet_is(u, t), has(v, t), Empty, h, +k => D.both_ways(X.outlet_is(u, t), no, k), +k => D.both_ways(has(v, t), n, k))),
      M.joined(X.outlet_is(t, u) || (X.outlet_is(u, u) || has(v, u)), all_in(r, t <> (u <> v)), D.or_r(X.outlet_is(t, u), X.outlet_is(u, u) || has(v, u), D.or_l(X.outlet_is(u, u), has(v, u), X.outlet_self(u))), second(r, t, u, v, x)),
        M.joined(X.outlet_is(u, u) || has(r, u), all_in(v, u <> r), D.or_l(X.outlet_is(u, u), has(r, u), X.outlet_self(u)), more(v, u, r, y)))))

def pull_if(c: Bool, +t: P.Outlet, +u: P.Outlet, +r: +List<P.Outlet>, +ec: {X.outlet_is(t, u) == c : Bool}, +o: Yes(once(u <> r)), +h: Yes(has(u <> r, t)), next: @+k:Yes(has(r, t)) -> Pulled(t, r, X.without(~P.Outlet, ~X.outlet_is, t, r))) ->
    Pulled(t, u <> r, X.here(~P.Outlet, c, u, r, _ => X.without(~P.Outlet, ~X.outlet_is, t, r))):
  match c:
    case True{}:
      +e = {out_true(t, u, ec) : {t == u : P.Outlet}}
      (r, ({==}, four_of(t, u <> r, r, M.right(Bool.not(has(r, u)), once(r), o), (%Equal.sym(P.Outlet, t, u, e) : Yes(Bool.not(has(r, _)))
        M.left(Bool.not(has(r, u)), once(r), o)), (%Equal.sym(P.Outlet, t, u, e) : Yes(all_in(u <> r, _ <> r))
          own(u <> r)), more(r, u, r, own(r)))))
    case False{}:
      +no = {D.not_if(X.outlet_is(u, t), +k => D.both_ways(X.outlet_is(t, u), (%Equal.sym(Bool, X.outlet_is(t, u), False{}, ec) : Yes(Bool.not(_))
        {==}), (%out_true(u, t, k) : Yes(X.outlet_is(_, u))
        X.outlet_self(u)))) : Yes(Bool.not(X.outlet_is(u, t)))}
      pull_on(t, u, r, X.without(~P.Outlet, ~X.outlet_is, t, r), no, M.left(Bool.not(has(r, u)), once(r), o),
        next(D.or_do(X.outlet_is(u, t), has(r, t), Yes(has(r, t)), h, +k => Empty.absurd(Yes(has(r, t)), D.both_ways(X.outlet_is(u, t), no, k)), +k => k)))

def pull(us: +List<P.Outlet>, +t: P.Outlet, +o: Yes(once(us)), +h: Yes(has(us, t))) -> Pulled(t, us, X.without(~P.Outlet, ~X.outlet_is, t, us)):
  match us:
    case Nil{}:
      Empty.absurd(Pulled(t, Nil{}, None{}), M.clash(h))
    case Con{+u, +r}:
      pull_if(X.outlet_is(t, u), t, u, r, {==}, o, h, +k => pull(r, t, M.right(Bool.not(has(r, u)), once(r), o), k))

def mix_nil(us: +List<P.Outlet>, +h: Yes(all_in(us, Nil{}))) -> Yes(X.outlets_mixed(Nil{}, us)):
  match us:
    case Nil{}:
      {==}
    case Con{u, r}:
      Empty.absurd(Yes(False{}), M.clash(h))

def all_through(cs: +List<P.Outlet>, +ps: +List<P.Outlet>, +qs: +List<P.Outlet>, +h: Yes(all_in(cs, ps)), +k: Yes(all_in(ps, qs))) -> Yes(all_in(cs, qs)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      M.joined(has(qs, c), all_in(r, qs), has_of(ps, qs, c, k, M.left(has(ps, c), all_in(r, ps), h)), all_through(r, ps, qs, M.right(has(ps, c), all_in(r, ps), h), k))

def mix_con(+t: P.Outlet, +r: +List<P.Outlet>, +us: +List<P.Outlet>, +o: Yes(once(t <> r)), +a: Yes(all_in(t <> r, us)), +b: Yes(all_in(us, t <> r)), p: Pulled(t, us, X.without(~P.Outlet, ~X.outlet_is, t, us)),
    next: @+v:+List<P.Outlet> -> @+o:Yes(once(v)) -> @+a:Yes(all_in(r, v)) -> @+b:Yes(all_in(v, r)) -> Yes(X.outlets_mixed(r, v))) -> Yes(X.outlets_mixed(t <> r, us)):
  (+v, p1) = p
  (+e, +f) = p1
  +ov = {four_a(t, us, v, f) : Yes(once(v))}
  +n = {four_b(t, us, v, f) : Yes(Bool.not(has(v, t)))}
  +x = {four_c(t, us, v, f) : Yes(all_in(us, t <> v))}
  +y = {four_d(t, us, v, f) : Yes(all_in(v, us))}
  %Equal.sym(Maybe<&2, +List<P.Outlet>>, X.without(~P.Outlet, ~X.outlet_is, t, us), Some{v}, e) : Yes(X.then(~P.Outlet, _, z => X.mixed(~P.Outlet, ~X.outlet_is, r, z)))
  next(v, ov, less(r, t, v, all_through(r, us, t <> v, M.right(has(us, t), all_in(r, us), a), x), M.left(Bool.not(has(r, t)), once(r), o)), less(v, t, r, all_through(v, us, t <> r, y, b), n))

# The same outlets, none twice, are the same list in another order.
def outs_mix(ts: +List<P.Outlet>, +us: +List<P.Outlet>, +o: Yes(once(ts)), +ou: Yes(once(us)), +a: Yes(all_in(ts, us)), +b: Yes(all_in(us, ts))) -> Yes(X.outlets_mixed(ts, us)):
  match ts:
    case Nil{}:
      mix_nil(us, b)
    case Con{+t, +r}:
      mix_con(t, r, us, o, a, b, pull(us, t, ou, M.left(has(us, t), all_in(r, us), a)), +v => +ov => +av => +bv => outs_mix(r, v, M.right(Bool.not(has(r, t)), once(r), o), ov, av, bv))

# ---- Inlets ----

# v stands where the plan has p, and brings the same item, at some rate.
def meets_in(p: P.Inlet, v: P.Inlet, +dx: Nat, +dy: Nat) -> Bool:
  match p v:
    case P.Inlet{x, y, s, i, r} P.Inlet{u, v, t, j, q}:
      Nat.is_eq(Nat.add(dx, x), u) && (Nat.is_eq(Nat.add(dy, y), v) && (P.same_rot(s, t) && M.same_item(i, j)))

def rate_in(v: P.Inlet) -> Rate.Rate:
  match v:
    case P.Inlet{x, y, s, i, r}:
      r

def with_rate(p: P.Inlet, r: Rate.Rate) -> P.Inlet:
  match p:
    case P.Inlet{x, y, s, i, q}:
      P.Inlet{x, y, s, i, r}

def move_in(p: P.Inlet, +dx: Nat, +dy: Nat) -> P.Inlet:
  match p:
    case P.Inlet{x, y, s, i, q}:
      P.Inlet{Nat.add(dx, x), Nat.add(dy, y), s, i, q}

def in_true(p: P.Inlet, v: P.Inlet, +dx: Nat, +dy: Nat, +h: Yes(meets_in(p, v, dx, dy))) -> {move_in(with_rate(p, rate_in(v)), dx, dy) == v : P.Inlet}:
  match p v:
    case P.Inlet{+x, +y, +s, +i, r} P.Inlet{+u, +v, +t, +j, +q}:
      +a = {Nat.is_eq(Nat.add(dx, x), u) : Bool}
      +b = {Nat.is_eq(Nat.add(dy, y), v) : Bool}
      +c = {P.same_rot(s, t) : Bool}
      +d = {M.same_item(i, j) : Bool}
      +h1 = {M.right(a, b && (c && d), h) : Yes(b && (c && d))}
      +h2 = {M.right(b, c && d, h1) : Yes(c && d)}
      +me = {P.Inlet{Nat.add(dx, x), Nat.add(dy, y), s, i, q} : P.Inlet}
      %A.eq_of_is_eq(Nat.add(dx, x), u, M.left(a, b && (c && d), h)) : {me == P.Inlet{_, v, t, j, q} : P.Inlet}
      %A.eq_of_is_eq(Nat.add(dy, y), v, M.left(b, c && d, h1)) : {me == P.Inlet{Nat.add(dx, x), _, t, j, q} : P.Inlet}
      %rot_true(s, t, M.left(c, d, h2)) : {me == P.Inlet{Nat.add(dx, x), Nat.add(dy, y), _, j, q} : P.Inlet}
      %X.item_true(i, j, M.right(c, d, h2)) : {me == P.Inlet{Nat.add(dx, x), Nat.add(dy, y), s, _, q} : P.Inlet}
      {==}

def two(+p: P.Inlet, +q: P.Inlet) -> +List<P.Inlet>:
  [p, q]

# The print's inlets in the plan's order.
def Ins(+p: P.Inlet, +q: P.Inlet, +ins: +List<P.Inlet>, +dx: Nat, +dy: Nat) -> Type:
  &vs:+List<P.Inlet> -> M.Both(Yes(X.inlets_mixed(ins, vs)), {BP.move_ins(W.own(two(p, q), vs), dx, dy) == vs : +List<P.Inlet>})

def two_is(p: P.Inlet, q: P.Inlet, a: P.Inlet, b: P.Inlet, +dx: Nat, +dy: Nat) -> {BP.move_ins(W.own([p, q], [a, b]), dx, dy) == [move_in(with_rate(p, rate_in(a)), dx, dy), move_in(with_rate(q, rate_in(b)), dx, dy)] : +List<P.Inlet>}:
  match p q a b:
    case P.Inlet{x, y, s, i, r} P.Inlet{x2, y2, s2, i2, r2} P.Inlet{x3, y3, s3, i3, r3} P.Inlet{x4, y4, s4, i4, r4}:
      {==}

def two_in(+p: P.Inlet, +q: P.Inlet, +a: P.Inlet, +b: P.Inlet, +dx: Nat, +dy: Nat, +h: Yes(meets_in(p, a, dx, dy)), +k: Yes(meets_in(q, b, dx, dy))) -> {BP.move_ins(W.own(two(p, q), [a, b]), dx, dy) == [a, b] : +List<P.Inlet>}:
  +was = {BP.move_ins(W.own([p, q], [a, b]), dx, dy) : +List<P.Inlet>}
  %in_true(p, a, dx, dy, h) : {was == [_, b] : +List<P.Inlet>}
  %in_true(q, b, dx, dy, k) : {was == [move_in(with_rate(p, rate_in(a)), dx, dy), _] : +List<P.Inlet>}
  two_is(p, q, a, b, dx, dy)

def in_same(a: P.Inlet, b: P.Inlet, +h: Yes(X.inlet_is(a, b))) -> {a == b : P.Inlet}:
  match a b:
    case P.Inlet{+x, +y, +s, +i, Rate.Rate{+r, +m}} P.Inlet{+u, +v, +t, +j, Rate.Rate{+q, +n}}:
      +a1 = {Nat.is_eq(x, u) : Bool}
      +a2 = {Nat.is_eq(y, v) : Bool}
      +a3 = {P.same_rot(s, t) : Bool}
      +a4 = {M.same_item(i, j) : Bool}
      +a5 = {Nat.is_eq(r, q) && Nat.is_eq(m, n) : Bool}
      +h1 = {M.right(a1, a2 && (a3 && (a4 && a5)), h) : Yes(a2 && (a3 && (a4 && a5)))}
      +h2 = {M.right(a2, a3 && (a4 && a5), h1) : Yes(a3 && (a4 && a5))}
      +h3 = {M.right(a3, a4 && a5, h2) : Yes(a4 && a5)}
      +h4 = {M.right(a4, a5, h3) : Yes(a5)}
      +me = {P.Inlet{x, y, s, i, Rate.Rate{r, m}} : P.Inlet}
      %A.eq_of_is_eq(x, u, M.left(a1, a2 && (a3 && (a4 && a5)), h)) : {me == P.Inlet{_, v, t, j, Rate.Rate{q, n}} : P.Inlet}
      %A.eq_of_is_eq(y, v, M.left(a2, a3 && (a4 && a5), h1)) : {me == P.Inlet{x, _, t, j, Rate.Rate{q, n}} : P.Inlet}
      %rot_true(s, t, M.left(a3, a4 && a5, h2)) : {me == P.Inlet{x, y, _, j, Rate.Rate{q, n}} : P.Inlet}
      %X.item_true(i, j, M.left(a4, a5, h3)) : {me == P.Inlet{x, y, s, _, Rate.Rate{q, n}} : P.Inlet}
      %A.eq_of_is_eq(r, q, M.left(Nat.is_eq(r, q), Nat.is_eq(m, n), h4)) : {me == P.Inlet{x, y, s, i, Rate.Rate{_, n}} : P.Inlet}
      %A.eq_of_is_eq(m, n, M.right(Nat.is_eq(r, q), Nat.is_eq(m, n), h4)) : {me == P.Inlet{x, y, s, i, Rate.Rate{r, _}} : P.Inlet}
      {==}

def one_left(+b: P.Inlet, a: P.Inlet, +h: {b == a : P.Inlet}) -> Yes(X.inlets_mixed([b], [a])):
  %h : Yes(X.inlets_mixed([b], [_]))
  X.same_inlets([b])

def swap_go(c: Bool, +a: P.Inlet, +b: P.Inlet, +e: {X.inlet_is(a, b) == c : Bool}) -> Yes(X.then(~P.Inlet, X.here(~P.Inlet, c, b, [a], _ => X.without(~P.Inlet, ~X.inlet_is, a, [a])), v => X.mixed(~P.Inlet, ~X.inlet_is, [b], v))):
  match c:
    case True{}:
      one_left(b, a, Equal.sym(P.Inlet, a, b, in_same(a, b, e)))
    case False{}:
      %Equal.sym(Maybe<&2, +List<P.Inlet>>, X.without(~P.Inlet, ~X.inlet_is, a, [a]), Some{Nil{}}, X.head_goes(~P.Inlet, ~X.inlet_is, a, Nil{}, X.inlet_self(a))) :
        Yes(X.then(~P.Inlet, X.put(~P.Inlet, b, _), v => X.mixed(~P.Inlet, ~X.inlet_is, [b], v)))
      X.same_inlets([b])

def swap_mix(+a: P.Inlet, +b: P.Inlet) -> Yes(X.inlets_mixed([a, b], [b, a])):
  swap_go(X.inlet_is(a, b), a, b, {==})

# One way or the other.
def either(+p: P.Inlet, +q: P.Inlet, ins: +List<P.Inlet>, +dx: Nat, +dy: Nat) -> Bool:
  match ins:
    case Con{+a, Con{+b, Nil{}}}:
      (meets_in(p, a, dx, dy) && meets_in(q, b, dx, dy)) || (meets_in(p, b, dx, dy) && meets_in(q, a, dx, dy))
    case o:
      False{}

def ins_mix(+p: P.Inlet, +q: P.Inlet, ins: +List<P.Inlet>, +dx: Nat, +dy: Nat, +h: Yes(either(p, q, ins, dx, dy))) -> Ins(p, q, ins, dx, dy):
  match ins:
    case Con{+a, Con{+b, Nil{}}}:
      +x = {meets_in(p, a, dx, dy) : Bool}
      +y = {meets_in(q, b, dx, dy) : Bool}
      +z = {meets_in(p, b, dx, dy) : Bool}
      +w = {meets_in(q, a, dx, dy) : Bool}
      D.or_do(x && y, z && w, Ins(p, q, [a, b], dx, dy), h,
        +k => ([a, b], (X.same_inlets([a, b]), two_in(p, q, a, b, dx, dy, M.left(x, y, k), M.right(x, y, k)))),
        +k => ([b, a], (swap_mix(a, b), two_in(p, q, b, a, dx, dy, M.left(z, w, k), M.right(z, w, k)))))
    case Con{+a, Con{+b, Con{+c, +r}}}:
      Empty.absurd(Ins(p, q, a <> (b <> (c <> r)), dx, dy), M.clash(h))
    case Con{+a, Nil{}}:
      Empty.absurd(Ins(p, q, [a], dx, dy), M.clash(h))
    case Nil{}:
      Empty.absurd(Ins(p, q, Nil{}, dx, dy), M.clash(h))
