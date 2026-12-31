import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./NetKin.bend as K
import ./NetLand.bend as L
import ./NetSeam.bend as N
import ./Timing.bend as T

# A step of an unloader keeps what NetKin.bend says of its neighbours' counters.

# ---- A smaller count stays smaller ----

def up_or(x: Bool, y: Bool, +u: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b), +ex: {Nat.is_lt(u, a) == x : Bool}, +ey: {Nat.is_lt(u, b) == y : Bool}) -> T.Le(M.ones(x), M.ones(y)):
  match x y:
    case False{} +y:
      A.zero_le(M.ones(y))
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(T.Le(1n, 0n), A.true_false(Equal.trans(Bool, True{}, Nat.is_lt(u, b), False{}, Equal.sym(Bool, Nat.is_lt(u, b), True{}, A.lt_le_trans(u, a, b, ex, h)), ey)))

def ones_up(+u: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(M.ones(Nat.is_lt(u, a)), M.ones(Nat.is_lt(u, b))):
  up_or(Nat.is_lt(u, a), Nat.is_lt(u, b), u, a, b, h, {==}, {==})

def below_up(ps: +List<B.Partner>, +a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(B.below(ps, a), B.below(ps, b)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{to, dir, +u}, +r}:
      A.add_le_add(M.ones(Nat.is_lt(u, a)), M.ones(Nat.is_lt(u, b)), B.below(r, a), B.below(r, b), ones_up(u, a, b, h), below_up(r, a, b, h))

# The one that has count a itself is counted below b, not below a.
def more_on(p: B.Partner, +r: +List<B.Partner>, +a: Nat, +b: Nat, +h: T.Le(1n+a, b), +ih: T.Le(1n+B.below(r, a), B.below(r, b))) -> T.Le(1n+B.below(Con{p, r}, a), B.below(Con{p, r}, b)):
  match p:
    case B.Partner{t, d, +u}:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}], [M.ones(Nat.is_lt(u, a)), B.below(r, a), M.ones(Nat.is_lt(u, b)), B.below(r, b)],
        (ones_up(u, a, b, A.le_trans(a, 1n+a, b, A.le_succ(a), h)), (ih, Unit{})), {==})

def below_more(ps: +List<B.Partner>, +to: Nat, +dir: Game.Rot, +a: Nat, +b: Nat, +h: T.Le(1n+a, b), m: U.Of(B.Partner{to, dir, a}, ps)) -> T.Le(1n+B.below(ps, a), B.below(ps, b)):
  match ps:
    case Nil{}:
      Empty.absurd(T.Le(1n+B.below(Nil{}, a), B.below(Nil{}, b)), m)
    case Con{+p, +r}:
      match m:
        case Inl{+q}:
          %Equal.sym(B.Partner, p, B.Partner{to, dir, a}, q) : T.Le(1n+B.below(Con{_, r}, a), B.below(Con{_, r}, b))
          %Equal.sym(Bool, Nat.is_lt(a, a), False{}, A.lt_irrefl(a)) : T.Le(1n+Nat.add(M.ones(_), B.below(r, a)), Nat.add(M.ones(Nat.is_lt(a, b)), B.below(r, b)))
          %Equal.sym(Bool, Nat.is_lt(a, b), True{}, A.lt_of_succ_le(a, b, h)) : T.Le(1n+Nat.add(0n, B.below(r, a)), Nat.add(M.ones(_), B.below(r, b)))
          below_up(r, a, b, A.le_trans(a, 1n+a, b, A.le_succ(a), h))
        case Inr{o}:
          more_on(p, r, a, b, h, below_more(r, to, dir, a, b, h, o))


# ---- Numbers in a list ----

def set0(+i: Nat, xs: +List<Nat>) -> +List<Nat>:
  List.set(&2, Nat, xs, i, 0n)

def num_hit(xs: +List<Nat>, i: Nat) -> {N.num(List.set(&2, Nat, xs, i, 0n), i) == 0n : Nat}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+j:
      num_hit(r, j)

def num_low(xs: +List<Nat>, i: Nat, j: Nat) -> T.Le(N.num(List.set(&2, Nat, xs, i, 0n), j), N.num(xs, j)):
  match xs i j:
    case Nil{} 0n j:
      {==}
    case Nil{} 1n+i j:
      {==}
    case Con{+x, +r} 0n 0n:
      A.zero_le(x)
    case Con{+x, +r} 0n 1n++j:
      A.le_refl(N.num(r, j))
    case Con{+x, +r} 1n+i 0n:
      A.le_refl(x)
    case Con{+x, +r} 1n++i 1n++j:
      num_low(r, i, j)

def num_past(xs: +List<Nat>, i: Nat, j: Nat, +e: M.No(Nat.is_eq(i, j))) -> {N.num(List.set(&2, Nat, xs, i, 0n), j) == N.num(xs, j) : Nat}:
  match xs i j:
    case Nil{} 0n j:
      {==}
    case Nil{} 1n+i j:
      {==}
    case Con{+x, +r} 0n 0n:
      Empty.absurd({N.num(Con{0n, r}, 0n) == N.num(Con{x, r}, 0n) : Nat}, A.true_false(e))
    case Con{+x, +r} 0n 1n++j:
      {==}
    case Con{+x, +r} 1n+i 0n:
      {==}
    case Con{+x, +r} 1n++i 1n++j:
      num_past(r, i, j, e)

def older_most(xs: +List<Nat>, j: Nat) -> T.Le(N.num(N.older(xs), j), 1n+N.num(xs, j)):
  match xs j:
    case Nil{} j:
      {==}
    case Con{+x, +r} 0n:
      A.le_refl(1n+x)
    case Con{+x, +r} 1n++j:
      older_most(r, j)

def older_in(xs: +List<Nat>, j: Nat, +l: T.Le(1n+j, M.len(xs))) -> {N.num(N.older(xs), j) == 1n+N.num(xs, j) : Nat}:
  match xs j:
    case Nil{} +j:
      Empty.absurd({N.num(N.older(Nil{}), j) == 1n+N.num(Nil{}, j) : Nat}, M.clash(A.le_trans(1n, 1n+j, 0n, A.zero_le(j), l)))
    case Con{+x, +r} 0n:
      {==}
    case Con{+x, +r} 1n++j:
      older_in(r, j, l)

def len_set(xs: +List<Nat>, i: Nat, +v: Nat) -> {M.len(List.set(&2, Nat, xs, i, v)) == M.len(xs) : Nat}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+i:
      {==}
    case Con{+x, +r} 0n:
      {==}
    case Con{+x, +r} 1n++i:
      Equal.cong(Nat, Nat, z => 1n+z, M.len(List.set(&2, Nat, r, i, v)), M.len(r), len_set(r, i, v))

def len_older(xs: +List<Nat>) -> {M.len(N.older(xs)) == M.len(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.cong(Nat, Nat, z => 1n+z, M.len(N.older(r)), M.len(r), len_older(r))

def len_moved(+us: +List<Nat>, +g: Nat, +t: Nat) -> {M.len(N.moved(us, g, t)) == M.len(us) : Nat}:
  Equal.trans(Nat, M.len(N.moved(us, g, t)), M.len(List.set(&2, Nat, N.older(us), g, 0n)), M.len(us), len_set(List.set(&2, Nat, N.older(us), g, 0n), t, 0n),
    Equal.trans(Nat, M.len(List.set(&2, Nat, N.older(us), g, 0n)), M.len(N.older(us)), M.len(us), len_set(N.older(us), g, 0n), len_older(us)))

# ---- Places on the rope ----

def place_go(b: Bool, +c: Nat, +k: Nat, +r: +List<Nat>, +q: {Nat.is_eq(c, k) == b : Bool}, +e: M.Yes(b || L.among(c, r)), more: @h:M.Yes(L.among(c, r)) -> T.Le(1n+K.place(r, c), M.len(r))) -> T.Le(1n+K.zero_or(b, K.place(r, c)), 1n+M.len(r)):
  match b:
    case True{}:
      A.zero_le(M.len(r))
    case False{}:
      more(e)

def place_in(rope: +List<Nat>, +c: Nat, +e: M.Yes(L.among(c, rope))) -> T.Le(1n+K.place(rope, c), M.len(rope)):
  match rope:
    case Nil{}:
      Empty.absurd(T.Le(1n+0n, 0n), A.false_true(e))
    case Con{+k, +r}:
      place_go(Nat.is_eq(c, k), c, k, r, {==}, e, h => place_in(r, c, h))

# Two blocks on the rope have two places.
def apart_go(a: Bool, b: Bool, +c: Nat, +d: Nat, +k: Nat, +r: +List<Nat>, +qa: {Nat.is_eq(c, k) == a : Bool}, +qb: {Nat.is_eq(d, k) == b : Bool}, +e: M.Yes(b || L.among(d, r)), +ne: M.No(Nat.is_eq(c, d)),
  more: @h:M.Yes(L.among(d, r)) -> M.No(Nat.is_eq(K.place(r, c), K.place(r, d)))) -> M.No(Nat.is_eq(K.zero_or(a, K.place(r, c)), K.zero_or(b, K.place(r, d)))):
  match a b:
    case True{} True{}:
      Empty.absurd(M.No(Nat.is_eq(0n, 0n)), U.yes_no(Nat.is_eq(c, d), (%Equal.sym(Nat, c, k, A.eq_of_is_eq(c, k, qa)) : M.Yes(Nat.is_eq(_, d))
        %Equal.sym(Nat, d, k, A.eq_of_is_eq(d, k, qb)) : M.Yes(Nat.is_eq(k, _))
        A.is_eq_refl(k)), ne))
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      more(e)

def apart(rope: +List<Nat>, +c: Nat, +d: Nat, +e: M.Yes(L.among(d, rope)), +ne: M.No(Nat.is_eq(c, d))) -> M.No(Nat.is_eq(K.place(rope, c), K.place(rope, d))):
  match rope:
    case Nil{}:
      Empty.absurd(M.No(Nat.is_eq(0n, 0n)), A.false_true(e))
    case Con{+k, +r}:
      apart_go(Nat.is_eq(c, k), Nat.is_eq(d, k), c, d, k, r, {==}, {==}, e, ne, h => apart(r, c, d, h, ne))

# ---- The two rules for the counts ----

# us: the counts before, vs: after. s: 1 if an item moved.
def Rises(+rope: +List<Nat>, +us: +List<Nat>, +vs: +List<Nat>, +s: Nat, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>) -> Type:
  @+c:Nat -> T.Le(K.wait(rope, vs, c), B.zero_if(K.moved_at(a, b, c), Nat.add(s, K.wait(rope, us, c))))

def Holds(+rope: +List<Nat>, +us: +List<Nat>, +vs: +List<Nat>, +s: Nat, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>) -> Type:
  @+c:Nat -> @e:M.Yes(L.among(c, rope)) -> T.Le(B.zero_if(K.moved_at(a, b, c), Nat.add(s, K.wait(rope, us, c))), K.wait(rope, vs, c))

def rises_go(x: Bool, y: Bool, +rope: +List<Nat>, +us: +List<Nat>, +f: Nat, +t: Nat, +c: Nat, +qx: {Nat.is_eq(f, c) == x : Bool}, +qy: {Nat.is_eq(t, c) == y : Bool}) ->
    T.Le(K.wait(rope, N.moved(us, K.place(rope, f), K.place(rope, t)), c), B.zero_if(x || y, 1n+K.wait(rope, us, c))):
  match x y:
    case True{} +y:
      %A.eq_of_is_eq(f, c, qx) : T.Le(K.wait(rope, N.moved(us, K.place(rope, f), K.place(rope, t)), _), 0n)
      %num_hit(N.older(us), K.place(rope, f)) : T.Le(K.wait(rope, N.moved(us, K.place(rope, f), K.place(rope, t)), f), _)
      num_low(List.set(&2, Nat, N.older(us), K.place(rope, f), 0n), K.place(rope, t), K.place(rope, f))
    case False{} True{}:
      %A.eq_of_is_eq(t, c, qy) : T.Le(K.wait(rope, N.moved(us, K.place(rope, f), K.place(rope, t)), _), 0n)
      %Equal.sym(Nat, N.num(N.moved(us, K.place(rope, f), K.place(rope, t)), K.place(rope, t)), 0n, num_hit(List.set(&2, Nat, N.older(us), K.place(rope, f), 0n), K.place(rope, t))) : T.Le(_, 0n)
      {==}
    case False{} False{}:
      A.le_trans(K.wait(rope, N.moved(us, K.place(rope, f), K.place(rope, t)), c), N.num(List.set(&2, Nat, N.older(us), K.place(rope, f), 0n), K.place(rope, c)), 1n+K.wait(rope, us, c),
        num_low(List.set(&2, Nat, N.older(us), K.place(rope, f), 0n), K.place(rope, t), K.place(rope, c)),
        A.le_trans(N.num(List.set(&2, Nat, N.older(us), K.place(rope, f), 0n), K.place(rope, c)), N.num(N.older(us), K.place(rope, c)), 1n+K.wait(rope, us, c), num_low(N.older(us), K.place(rope, f), K.place(rope, c)), older_most(us, K.place(rope, c))))

def rises(+rope: +List<Nat>, +us: +List<Nat>, +f: Nat, +t: Nat) -> Rises(rope, us, N.moved(us, K.place(rope, f), K.place(rope, t)), 1n, Some{f}, Some{t}):
  c => rises_go(Nat.is_eq(f, c), Nat.is_eq(t, c), rope, us, f, t, c, {==}, {==})

def holds_go(x: Bool, y: Bool, +rope: +List<Nat>, +us: +List<Nat>, +f: Nat, +t: Nat, +c: Nat, +n: {M.len(us) == M.len(rope) : Nat}, +e: M.Yes(L.among(c, rope)), +qx: {Nat.is_eq(f, c) == x : Bool}, +qy: {Nat.is_eq(t, c) == y : Bool}) ->
    T.Le(B.zero_if(x || y, 1n+K.wait(rope, us, c)), K.wait(rope, N.moved(us, K.place(rope, f), K.place(rope, t)), c)):
  match x y:
    case True{} +y:
      A.zero_le(K.wait(rope, N.moved(us, K.place(rope, f), K.place(rope, t)), c))
    case False{} True{}:
      A.zero_le(K.wait(rope, N.moved(us, K.place(rope, f), K.place(rope, t)), c))
    case False{} False{}:
      +j = {K.place(rope, c) : Nat}
      +q = {Equal.trans(Nat, N.num(N.moved(us, K.place(rope, f), K.place(rope, t)), j), N.num(List.set(&2, Nat, N.older(us), K.place(rope, f), 0n), j), 1n+N.num(us, j),
        num_past(List.set(&2, Nat, N.older(us), K.place(rope, f), 0n), K.place(rope, t), j, apart(rope, t, c, e, qy)),
        Equal.trans(Nat, N.num(List.set(&2, Nat, N.older(us), K.place(rope, f), 0n), j), N.num(N.older(us), j), 1n+N.num(us, j), num_past(N.older(us), K.place(rope, f), j, apart(rope, f, c, e, qx)),
          older_in(us, j, (%Equal.sym(Nat, M.len(us), M.len(rope), n) : T.Le(1n+j, _)
            place_in(rope, c, e))))) : {N.num(N.moved(us, K.place(rope, f), K.place(rope, t)), j) == 1n+N.num(us, j) : Nat}}
      %Equal.sym(Nat, N.num(N.moved(us, K.place(rope, f), K.place(rope, t)), j), 1n+N.num(us, j), q) : T.Le(1n+N.num(us, j), _)
      A.le_refl(1n+N.num(us, j))

def holds(+rope: +List<Nat>, +us: +List<Nat>, +f: Nat, +t: Nat, +n: {M.len(us) == M.len(rope) : Nat}) -> Holds(rope, us, N.moved(us, K.place(rope, f), K.place(rope, t)), 1n, Some{f}, Some{t}):
  c => e => holds_go(Nat.is_eq(f, c), Nat.is_eq(t, c), rope, us, f, t, c, n, e, {==}, {==})

# ---- Fair again ----

def back(+qs: +List<B.Partner>, +to: Nat, +dir: Game.Rot, +a: Nat, +b: Nat, m: U.Of(B.Partner{to, dir, b}, qs), +h: T.Le(B.below(qs, a), B.below(qs, b)), y: Bool, +q: {Nat.is_le(a, b) == y : Bool}) -> T.Le(a, b):
  match y:
    case True{}:
      q
    case False{}:
      Empty.absurd(T.Le(a, b), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}], [B.below(qs, a), B.below(qs, b)],
        (h, (below_more(qs, to, dir, b, a, (%A.lt_succ_le(b, a) : M.Yes(_)
          A.lt_of_le_false(a, b, q)), m), Unit{})), {==})))

# x: p took part, y: q did.
def ordered(x: Bool, y: Bool, +u: Nat, +w: Nat, +a: Nat, +b: Nat, +s: Nat, +h: T.Le(B.zero_if(x, 1n+u), B.zero_if(y, 1n+w)), r: @e:T.Le(u, w) -> T.Le(a, b)) -> T.Le(B.zero_if(x, Nat.add(s, a)), B.zero_if(y, Nat.add(s, b))):
  match x y:
    case True{} +y:
      A.zero_le(B.zero_if(y, Nat.add(s, b)))
    case False{} True{}:
      Empty.absurd(T.Le(Nat.add(s, a), 0n), M.clash(A.le_trans(1n, 1n+u, 0n, A.zero_le(u), h)))
    case False{} False{}:
      A.add_le_add(s, s, a, b, A.le_refl(s), r(h))

def fair_le(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, +q: B.Partner, +ap: M.Yes(L.among(U.partner_to(p), rope)), +aq: M.Yes(L.among(U.partner_to(q), rope)), +e: M.Yes(K.fair(rope, us, p, q))) ->
    (@h:T.Le(K.used(p), K.used(q)) -> T.Le(K.wait(rope, us, U.partner_to(p)), K.wait(rope, us, U.partner_to(q)))):
  h => K.four_yes(L.among(U.partner_to(p), rope), L.among(U.partner_to(q), rope), Nat.is_le(K.used(p), K.used(q)), Nat.is_le(K.wait(rope, us, U.partner_to(p)), K.wait(rope, us, U.partner_to(q))), e, ap, aq, h)

def fresh(+p: B.Partner, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>) -> Nat:
  B.zero_if(K.moved_at(a, b, U.partner_to(p)), 1n+K.used(p))

def refute(+rope: +List<Nat>, +us: +List<Nat>, +vs: +List<Nat>, +s: Nat, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +qs: +List<B.Partner>, +p1: B.Partner, +p2: B.Partner,
  m2: U.Of(B.Partner{U.partner_to(p2), U.partner_dir(p2), fresh(p2, a, b)}, qs), up: Rises(rope, us, vs, s, a, b), down: Holds(rope, us, vs, s, a, b), +fa: M.Yes(K.fair(rope, us, p1, p2)),
  un: K.Unfair(rope, vs, B.Partner{U.partner_to(p1), U.partner_dir(p1), B.below(qs, fresh(p1, a, b))}, B.Partner{U.partner_to(p2), U.partner_dir(p2), B.below(qs, fresh(p2, a, b))})) -> Empty:
  (+ap, (+aq, (+le, no))) = un
  +v = {back(qs, U.partner_to(p2), U.partner_dir(p2), fresh(p1, a, b), fresh(p2, a, b), m2, le, Nat.is_le(fresh(p1, a, b), fresh(p2, a, b)), {==}) : T.Le(fresh(p1, a, b), fresh(p2, a, b))}
  +w1 = {K.wait(rope, us, U.partner_to(p1)) : Nat}
  +w2 = {K.wait(rope, us, U.partner_to(p2)) : Nat}
  +x = {K.moved_at(a, b, U.partner_to(p1)) : Bool}
  +y = {K.moved_at(a, b, U.partner_to(p2)) : Bool}
  U.yes_no(Nat.is_le(K.wait(rope, vs, U.partner_to(p1)), K.wait(rope, vs, U.partner_to(p2))), A.le_trans(K.wait(rope, vs, U.partner_to(p1)), B.zero_if(x, Nat.add(s, w1)), K.wait(rope, vs, U.partner_to(p2)), up(U.partner_to(p1)),
    A.le_trans(B.zero_if(x, Nat.add(s, w1)), B.zero_if(y, Nat.add(s, w2)), K.wait(rope, vs, U.partner_to(p2)), ordered(x, y, K.used(p1), K.used(p2), w1, w2, s, v, fair_le(rope, us, p1, p2, ap, aq, fa)), down(U.partner_to(p2), aq))), no)

def unfair_of(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, +q: B.Partner, +e: M.No(K.fair(rope, us, p, q))) -> K.Unfair(rope, us, p, q):
  K.four_no(L.among(U.partner_to(p), rope), L.among(U.partner_to(q), rope), Nat.is_le(K.used(p), K.used(q)), Nat.is_le(K.wait(rope, us, U.partner_to(p)), K.wait(rope, us, U.partner_to(q))), e)

def fair_go2(+rope: +List<Nat>, +us: +List<Nat>, +vs: +List<Nat>, +s: Nat, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +ps: +List<B.Partner>, +qs: +List<B.Partner>, +r1: B.Partner, +r2: B.Partner,
  up: Rises(rope, us, vs, s, a, b), down: Holds(rope, us, vs, s, a, b), +e: M.Yes(K.fairs(rope, us, ps, ps)), +no: M.No(K.fair(rope, vs, r1, r2)), h1: K.Was(r1, ps, qs, a, b), h2: K.Was(r2, ps, qs, a, b)) -> Empty:
  (+p1, c1) = h1
  (mm1, +q1) = c1
  (m1, n1) = mm1
  (+p2, c2) = h2
  (mm2, +q2) = c2
  (m2, n2) = mm2
  refute(rope, us, vs, s, a, b, qs, p1, p2, n2, up, down, K.fair_at(rope, us, p1, p2, ps, ps, e, m1, m2), unfair_of(rope, vs, B.Partner{U.partner_to(p1), U.partner_dir(p1), B.below(qs, fresh(p1, a, b))}, B.Partner{U.partner_to(p2), U.partner_dir(p2), B.below(qs, fresh(p2, a, b))},
    (%q1 : M.No(K.fair(rope, vs, _, B.Partner{U.partner_to(p2), U.partner_dir(p2), B.below(qs, fresh(p2, a, b))}))
      %q2 : M.No(K.fair(rope, vs, r1, _))
      no)))

def fair_go(+rope: +List<Nat>, +us: +List<Nat>, +vs: +List<Nat>, +s: Nat, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item,
  up: Rises(rope, us, vs, s, a, b), down: Holds(rope, us, vs, s, a, b), +e: M.Yes(K.fairs(rope, us, ps, ps)), h: K.Odd(rope, vs, U.after(ps, parts, cells, me, item, a, b), U.after(ps, parts, cells, me, item, a, b))) -> Empty:
  (+r1, c) = h
  (+r2, d) = c
  (mm, no) = d
  (m1, m2) = mm
  fair_go2(rope, us, vs, s, a, b, ps, B.kept(U.sorted(ps, parts, cells, me, item), a, b), r1, r2, up, down, e, no, K.was(r1, ps, parts, cells, me, item, a, b, m1), K.was(r2, ps, parts, cells, me, item, a, b, m2))

def fair_keep(y: Bool, +rope: +List<Nat>, +us: +List<Nat>, +vs: +List<Nat>, +s: Nat, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item,
  up: Rises(rope, us, vs, s, a, b), down: Holds(rope, us, vs, s, a, b), +e: M.Yes(K.fairs(rope, us, ps, ps)), +q: {K.fairs(rope, vs, U.after(ps, parts, cells, me, item, a, b), U.after(ps, parts, cells, me, item, a, b)) == y : Bool}) ->
    M.Yes(K.fairs(rope, vs, U.after(ps, parts, cells, me, item, a, b), U.after(ps, parts, cells, me, item, a, b))):
  match y:
    case True{}:
      q
    case False{}:
      Empty.absurd(M.Yes(K.fairs(rope, vs, U.after(ps, parts, cells, me, item, a, b), U.after(ps, parts, cells, me, item, a, b))), fair_go(rope, us, vs, s, a, b, ps, parts, cells, me, item, up, down, e, K.odd(rope, vs, U.after(ps, parts, cells, me, item, a, b), U.after(ps, parts, cells, me, item, a, b), q)))

def crew_go(+rope: +List<Nat>, +ws: +List<B.Way>, +us: +List<Nat>, +vs: +List<Nat>, +s: Nat, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item,
  up: Rises(rope, us, vs, s, a, b), down: Holds(rope, us, vs, s, a, b), +n: {M.len(vs) == M.len(rope) : Nat}, c: K.Crew(rope, ws, us, ps)) -> K.Crew(rope, ws, vs, U.after(ps, parts, cells, me, item, a, b)):
  (+w, (+h, (+f, l))) = c
  (K.ways_keep(K.ways(ws, U.after(ps, parts, cells, me, item, a, b)), ws, ps, parts, cells, me, item, a, b, w, {==}), (K.has_keep(rope, ps, parts, cells, me, item, a, b, h),
    (fair_keep(K.fairs(rope, vs, U.after(ps, parts, cells, me, item, a, b), U.after(ps, parts, cells, me, item, a, b)), rope, us, vs, s, a, b, ps, parts, cells, me, item, up, down, f, {==}), n)))

def crew_len(+rope: +List<Nat>, +ws: +List<B.Way>, +us: +List<Nat>, +ps: +List<B.Partner>, c: K.Crew(rope, ws, us, ps)) -> {M.len(us) == M.len(rope) : Nat}:
  (w, (h, (f, l))) = c
  l

# An item went from block f to block t.
law crew_moved:
  for +rope: +List<Nat>
  for +ws: +List<B.Way>
  for +us: +List<Nat>
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +cells: +List<B.Cell>
  for +me: Nat
  for +item: M.Item
  for +f: Nat
  for +t: Nat
  for +c: K.Crew(rope, ws, us, ps)
  K.Crew(rope, ws, N.moved(us, K.place(rope, f), K.place(rope, t)), U.after(ps, parts, cells, me, item, Some{f}, Some{t}))

def crew_moved(rope, ws, us, ps, parts, cells, me, item, f, t, c):
  +n = {crew_len(rope, ws, us, ps, c) : {M.len(us) == M.len(rope) : Nat}}
  crew_go(rope, ws, us, N.moved(us, K.place(rope, f), K.place(rope, t)), 1n, Some{f}, Some{t}, ps, parts, cells, me, item, rises(rope, us, f, t), holds(rope, us, f, t, n),
    Equal.trans(Nat, M.len(N.moved(us, K.place(rope, f), K.place(rope, t))), M.len(us), M.len(rope), len_moved(us, K.place(rope, f), K.place(rope, t)), n), c)

# It looked, but nothing moved.
law crew_same:
  for +rope: +List<Nat>
  for +ws: +List<B.Way>
  for +us: +List<Nat>
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +cells: +List<B.Cell>
  for +me: Nat
  for +item: M.Item
  for +c: K.Crew(rope, ws, us, ps)
  K.Crew(rope, ws, us, U.after(ps, parts, cells, me, item, None{}, None{}))

def crew_same(rope, ws, us, ps, parts, cells, me, item, c):
  crew_go(rope, ws, us, us, 0n, None{}, None{}, ps, parts, cells, me, item, d => A.le_refl(K.wait(rope, us, d)), d => e => A.le_refl(K.wait(rope, us, d)), crew_len(rope, ws, us, ps, c), c)
