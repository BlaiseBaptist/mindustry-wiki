import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveLift.bend as Li
import ./FivePull.bend as P
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./NetCrew.bend as W
import ./NetKin.bend as K
import ./NetLand.bend as L
import ./NetLook.bend as Lo
import ./NetPut.bend as Pu
import ./NetSeam.bend as N
import ./NetState.bend as S
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# What a step of an unloader for ore does in any print, in the words of
# NetSeam.bend: nobody can give while another takes, or all hold the same, or one
# goes from the last that gives to the first that takes.

# ---- The unloader and its neighbours ----

# me: the unloader for o. rope: the smelters it serves, ws: its neighbours as the print has
# them, us: how many moves ago each of the rope took part, qs: the neighbours as it keeps them.
type Env is Data:
  Env{t: M.Timing, ps: +List<B.Part>, b: N.Beat, zs: +List<S.Spot>, me: Nat, o: En.Ore, rope: +List<Nat>, ws: +List<B.Way>, us: +List<Nat>, qs: +List<B.Partner>}

def e_t(e: Env) -> M.Timing:
  match e:
    case Env{t, ps, b, zs, me, o, rope, ws, us, qs}:
      t

def e_ps(e: Env) -> +List<B.Part>:
  match e:
    case Env{t, ps, b, zs, me, o, rope, ws, us, qs}:
      ps

def e_b(e: Env) -> N.Beat:
  match e:
    case Env{t, ps, b, zs, me, o, rope, ws, us, qs}:
      b

def e_zs(e: Env) -> +List<S.Spot>:
  match e:
    case Env{t, ps, b, zs, me, o, rope, ws, us, qs}:
      zs

def e_me(e: Env) -> Nat:
  match e:
    case Env{t, ps, b, zs, me, o, rope, ws, us, qs}:
      me

def e_o(e: Env) -> En.Ore:
  match e:
    case Env{t, ps, b, zs, me, o, rope, ws, us, qs}:
      o

def e_rope(e: Env) -> +List<Nat>:
  match e:
    case Env{t, ps, b, zs, me, o, rope, ws, us, qs}:
      rope

def e_ws(e: Env) -> +List<B.Way>:
  match e:
    case Env{t, ps, b, zs, me, o, rope, ws, us, qs}:
      ws

def e_us(e: Env) -> +List<Nat>:
  match e:
    case Env{t, ps, b, zs, me, o, rope, ws, us, qs}:
      us

def e_qs(e: Env) -> +List<B.Partner>:
  match e:
    case Env{t, ps, b, zs, me, o, rope, ws, us, qs}:
      qs

# What each smelter of the rope holds.
def held_in(o: En.Ore, got: Maybe<&2, S.Spot>) -> Nat:
  match got:
    case Some{S.OnStove{y}}:
      Pu.ore(o, y)
    case x:
      0n

def held(+o: En.Ore, +zs: +List<S.Spot>, +k: Nat) -> Nat:
  held_in(o, S.get(zs, k))

def helds(+o: En.Ore, +zs: +List<S.Spot>, rope: +List<Nat>) -> +List<Nat>:
  match rope:
    case Nil{}:
      Nil{}
    case Con{k, r}:
      held(o, zs, k) <> helds(o, zs, r)

# From place j on the rope names smelters, each once.
def seats(+ks: +List<S.Role>, +rope: +List<Nat>, r: +List<Nat>, +j: Nat) -> Bool:
  match r:
    case Nil{}:
      True{}
    case Con{+k, q}:
      (L.among(k, rope) && L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k))) && (Nat.is_eq(K.place(rope, k), j) && seats(ks, rope, q, 1n+j))

def pair(rope: +List<Nat>) -> Bool:
  match rope:
    case Con{a, Con{b, r}}:
      Bool.not(Nat.is_eq(a, b))
    case o:
      False{}

def Plan(+ks: +List<S.Role>, +rope: +List<Nat>, +ws: +List<B.Way>) -> Data:
  M.Both(M.Yes(Lo.crewed(ks, rope, ws)), M.Both(M.Yes(seats(ks, rope, rope, 0n)), M.Yes(pair(rope))))

def Good(+e: Env) -> Data:
  M.Both(S.Fits(e_t(e), S.kinds(e_zs(e)), e_ps(e)), M.Both(Plan(S.kinds(e_zs(e)), e_rope(e), e_ws(e)), K.Crew(e_rope(e), e_ws(e), e_us(e), e_qs(e))))

def g_fits(+e: Env, g: Good(e)) -> S.Fits(e_t(e), S.kinds(e_zs(e)), e_ps(e)):
  (a, r) = g
  a

def g_crewed(+e: Env, g: Good(e)) -> M.Yes(Lo.crewed(S.kinds(e_zs(e)), e_rope(e), e_ws(e))):
  (a, ((b, r), c)) = g
  b

def g_seats(+e: Env, g: Good(e)) -> M.Yes(seats(S.kinds(e_zs(e)), e_rope(e), e_rope(e), 0n)):
  (a, ((b, (s, p)), c)) = g
  s

def g_pair(+e: Env, g: Good(e)) -> M.Yes(pair(e_rope(e))):
  (a, ((b, (s, p)), c)) = g
  p

def g_crew(+e: Env, g: Good(e)) -> K.Crew(e_rope(e), e_ws(e), e_us(e), e_qs(e)):
  (a, (b, c)) = g
  c

def g_ways(+e: Env, g: Good(e)) -> M.Yes(K.ways(e_ws(e), e_qs(e))):
  (a, (b, (w, r))) = g
  w

def g_has(+e: Env, g: Good(e)) -> M.Yes(K.all_has(e_rope(e), e_qs(e))):
  (a, (b, (w, (h, r)))) = g
  h

def g_fair(+e: Env, g: Good(e)) -> M.Yes(K.fairs(e_rope(e), e_us(e), e_qs(e), e_qs(e))):
  (a, (b, (w, (h, (f, l))))) = g
  f

def g_len(+e: Env, g: Good(e)) -> {M.len(e_us(e)) == M.len(e_rope(e)) : Nat}:
  (a, (b, (w, (h, (f, l))))) = g
  l

def sees(+e: Env, +p: B.Partner) -> B.Stat:
  U.look(e_ps(e), S.cells(e_b(e), e_zs(e)), e_me(e), En.item(e_o(e)), p)

# ---- Numbers by place ----

def num_go(b: Bool, +o: En.Ore, +zs: +List<S.Spot>, +k: Nat, +c: Nat, +r: +List<Nat>, +q: {Nat.is_eq(c, k) == b : Bool}, +e: M.Yes(b || L.among(c, r)), more: @h:M.Yes(L.among(c, r)) -> {N.num(helds(o, zs, r), K.place(r, c)) == held(o, zs, c) : Nat}) ->
    {N.num(helds(o, zs, Con{k, r}), K.zero_or(b, K.place(r, c))) == held(o, zs, c) : Nat}:
  match b:
    case True{}:
      %A.eq_of_is_eq(c, k, q) : {held(o, zs, _) == held(o, zs, c) : Nat}
      {==}
    case False{}:
      more(e)

def num_held(+o: En.Ore, +zs: +List<S.Spot>, rope: +List<Nat>, +c: Nat, +e: M.Yes(L.among(c, rope))) -> {N.num(helds(o, zs, rope), K.place(rope, c)) == held(o, zs, c) : Nat}:
  match rope:
    case Nil{}:
      Empty.absurd({N.num(helds(o, zs, Nil{}), 0n) == held(o, zs, c) : Nat}, A.false_true(e))
    case Con{+k, +r}:
      num_go(Nat.is_eq(c, k), o, zs, k, c, r, {==}, e, h => num_held(o, zs, r, c, h))

def len_helds(+o: En.Ore, +zs: +List<S.Spot>, rope: +List<Nat>) -> {M.len(helds(o, zs, rope)) == M.len(rope) : Nat}:
  match rope:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      Equal.cong(Nat, Nat, z => 1n+z, M.len(helds(o, zs, r)), M.len(r), len_helds(o, zs, r))

def name_go(b: Bool, +k: Nat, +c: Nat, +r: +List<Nat>, +q: {Nat.is_eq(c, k) == b : Bool}, +e: M.Yes(b || L.among(c, r)), more: @h:M.Yes(L.among(c, r)) -> {N.num(r, K.place(r, c)) == c : Nat}) -> {N.num(Con{k, r}, K.zero_or(b, K.place(r, c))) == c : Nat}:
  match b:
    case True{}:
      Equal.sym(Nat, c, k, A.eq_of_is_eq(c, k, q))
    case False{}:
      more(e)

def name_at(rope: +List<Nat>, +c: Nat, +e: M.Yes(L.among(c, rope))) -> {N.num(rope, K.place(rope, c)) == c : Nat}:
  match rope:
    case Nil{}:
      Empty.absurd({N.num(Nil{}, 0n) == c : Nat}, A.false_true(e))
    case Con{+k, +r}:
      name_go(Nat.is_eq(c, k), k, c, r, {==}, e, h => name_at(r, c, h))

# ---- The order of two smelters ----

def le_not(n: Nat, m: Nat, +h: T.Le(n, m), +ne: M.No(Nat.is_eq(n, m))) -> T.Le(1n+n, m):
  match n m:
    case 0n 0n:
      Empty.absurd(T.Le(1n, 0n), A.true_false(ne))
    case 0n 1n++m:
      A.zero_le(m)
    case 1n++n 0n:
      Empty.absurd(T.Le(2n+n, 0n), M.clash(A.le_trans(1n, 1n+n, 0n, A.zero_le(n), h)))
    case 1n++n 1n++m:
      le_not(n, m, h, ne)

def and_true(a: Bool, +b: Bool, +e: M.Yes(a), +no: M.No(a && b)) -> M.No(b):
  match a:
    case True{}:
      no
    case False{}:
      Empty.absurd(M.No(b), A.false_true(e))

def or_right(a: Bool, +b: Bool, +no: M.No(a || b)) -> M.No(b):
  match a:
    case True{}:
      Empty.absurd(M.No(b), A.true_false(no))
    case False{}:
      no

# p with n stands before r with m.
def level_go(b: Bool, +n: Nat, +m: Nat, +p: B.Partner, +r: B.Partner, +q: {Nat.is_eq(n, m) == b : Bool}, +le: T.Le(n, m), +h: U.Fore(Lo.stat(n, p), Lo.stat(m, r))) -> St.OneOf(T.Le(1n+n, m), M.Both({n == m : Nat}, T.Le(K.used(r), K.used(p)))):
  match b:
    case True{}:
      +nm = {A.eq_of_is_eq(n, m, q) : {n == m : Nat}}
      +kk = {B.key(Nat.mul(3n, m), Bool.not(Nat.is_eq(m, 0n)), Nat.is_lt(m, 10n)) : Nat}
      +h1 = {(%U.before_lex(Lo.stat(m, r), Lo.stat(m, p)) : M.No(_)
        (%nm : U.Fore(Lo.stat(_, p), Lo.stat(m, r))
          h)) : M.No(Nat.is_lt(kk, kk) || (Nat.is_eq(kk, kk) && Nat.is_lt(1n+K.used(p), 1n+K.used(r))))}
      Inr{(nm, Pu.nlt_le(K.used(p), K.used(r), and_true(Nat.is_eq(kk, kk), Nat.is_lt(1n+K.used(p), 1n+K.used(r)), A.is_eq_refl(kk), or_right(Nat.is_lt(kk, kk), Nat.is_eq(kk, kk) && Nat.is_lt(1n+K.used(p), 1n+K.used(r)), h1))))}
    case False{}:
      Inl{le_not(n, m, le, q)}

def level(+n: Nat, +m: Nat, +p: B.Partner, +r: B.Partner, +h: U.Fore(Lo.stat(n, p), Lo.stat(m, r))) -> St.OneOf(T.Le(1n+n, m), M.Both({n == m : Nat}, T.Le(K.used(r), K.used(p)))):
  level_go(Nat.is_eq(n, m), n, m, p, r, {==}, Li.rank_le(n, m, U.fore_key(Lo.stat(n, p), Lo.stat(m, r), h)), h)

def fore_as(+n: Nat, +m: Nat, +a: Nat, +c: Nat, +u: Nat, +w: Nat, x: St.OneOf(T.Le(1n+n, m), M.Both({n == m : Nat}, T.Le(w, u))), f: @h:T.Le(w, u) -> T.Le(c, a)) -> N.Fore(n, a, m, c):
  match x:
    case Inl{h}:
      Inl{h}
    case Inr{h}:
      (e, l) = h
      Inr{(e, f(l))}

# ---- A smelter of the rope as a neighbour ----

# r is the neighbour for block k, with n of the ore.
def Guest(+e: Env, +k: Nat) -> Type:
  &r:B.Partner -> (U.Of(r, e_qs(e)) & ({U.partner_to(r) == k : Nat} & {sees(e, r) == Lo.stat(held(e_o(e), e_zs(e), k), r) : B.Stat}))

def Sits(+k: Nat, +qs: +List<B.Partner>) -> Type:
  &r:B.Partner -> (U.Of(r, qs) & {U.partner_to(r) == k : Nat})

def sits_on(+k: Nat, +x: B.Partner, +q: +List<B.Partner>, h: Sits(k, q)) -> Sits(k, Con{x, q}):
  (+r, c) = h
  (m, e) = c
  (r, (Inr{m}, e))

def sits_go(b: Bool, +k: Nat, +x: B.Partner, +q: +List<B.Partner>, +eq: {Nat.is_eq(U.partner_to(x), k) == b : Bool}, +e: M.Yes(b || K.has(k, q)), more: @h:M.Yes(K.has(k, q)) -> Sits(k, q)) -> Sits(k, Con{x, q}):
  match b:
    case True{}:
      (x, (Inl{{==}}, A.eq_of_is_eq(U.partner_to(x), k, eq)))
    case False{}:
      sits_on(k, x, q, more(e))

def sits(+k: Nat, qs: +List<B.Partner>, +e: M.Yes(K.has(k, qs))) -> Sits(k, qs):
  match qs:
    case Nil{}:
      Empty.absurd(Sits(k, Nil{}), A.false_true(e))
    case Con{+x, +q}:
      sits_go(Nat.is_eq(U.partner_to(x), k), k, x, q, {==}, e, h => sits(k, q, h))

def has_go(b: Bool, +k: Nat, +j: Nat, +r: +List<Nat>, +qs: +List<B.Partner>, +q: {Nat.is_eq(k, j) == b : Bool}, +e: M.Yes(b || L.among(k, r)), +h: M.Yes(K.has(j, qs)), more: @h:M.Yes(L.among(k, r)) -> M.Yes(K.has(k, qs))) -> M.Yes(K.has(k, qs)):
  match b:
    case True{}:
      %Equal.sym(Nat, k, j, A.eq_of_is_eq(k, j, q)) : M.Yes(K.has(_, qs))
      h
    case False{}:
      more(e)

def has_in(+k: Nat, rope: +List<Nat>, +qs: +List<B.Partner>, +e: M.Yes(L.among(k, rope)), +a: M.Yes(K.all_has(rope, qs))) -> M.Yes(K.has(k, qs)):
  match rope:
    case Nil{}:
      Empty.absurd(M.Yes(K.has(k, qs)), A.false_true(e))
    case Con{+j, +r}:
      has_go(Nat.is_eq(k, j), k, j, r, qs, {==}, e, L.and_l(K.has(j, qs), K.all_has(r, qs), a), h => has_in(k, r, qs, h, L.and_r(K.has(j, qs), K.all_has(r, qs), a)))

def hit_go(b: Bool, +ks: +List<S.Role>, +k: Nat, +j: Nat, +r: +List<Nat>, +q: {Nat.is_eq(k, j) == b : Bool}, +e: M.Yes(b || L.among(k, r)), +h: M.Yes(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, j))), more: @h:M.Yes(L.among(k, r)) -> M.Yes(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)))) ->
    M.Yes(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k))):
  match b:
    case True{}:
      %Equal.sym(Nat, k, j, A.eq_of_is_eq(k, j, q)) : M.Yes(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, _)))
      h
    case False{}:
      more(e)

def hit_in(+ks: +List<S.Role>, +rope: +List<Nat>, +k: Nat, r: +List<Nat>, +j: Nat, +e: M.Yes(L.among(k, r)), +a: M.Yes(seats(ks, rope, r, j))) -> M.Yes(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k))):
  match r:
    case Nil{}:
      Empty.absurd(M.Yes(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k))), A.false_true(e))
    case Con{+i, +q}:
      hit_go(Nat.is_eq(k, i), ks, k, i, q, {==}, e, L.and_r(L.among(i, rope), L.hits(L.Smelters{}, List.get(&2, S.Role, ks, i)), L.and_l(L.among(i, rope) && L.hits(L.Smelters{}, List.get(&2, S.Role, ks, i)), Nat.is_eq(K.place(rope, i), j) && seats(ks, rope, q, 1n+j), a)),
        h => hit_in(ks, rope, k, q, 1n+j, h, L.and_r(Nat.is_eq(K.place(rope, i), j), seats(ks, rope, q, 1n+j), L.and_r(L.among(i, rope) && L.hits(L.Smelters{}, List.get(&2, S.Role, ks, i)), Nat.is_eq(K.place(rope, i), j) && seats(ks, rope, q, 1n+j), a))))

def held_is(+o: En.Ore, +zs: +List<S.Spot>, +k: Nat, +y: S.Stove, +g: {S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}) -> {held(o, zs, k) == Pu.ore(o, y) : Nat}:
  Equal.cong(Maybe<&2, S.Spot>, Nat, z => held_in(o, z), S.get(zs, k), Some{S.OnStove{y}}, g)

def smelts(+e: Env, +r: B.Partner, x: Lo.Smelter(e_o(e), e_zs(e), e_rope(e), r, sees(e, r))) -> {sees(e, r) == Lo.stat(held(e_o(e), e_zs(e), U.partner_to(r)), r) : B.Stat}:
  (+y, (+am, (+g, s))) = x
  %Equal.sym(Nat, held(e_o(e), e_zs(e), U.partner_to(r)), Pu.ore(e_o(e), y), held_is(e_o(e), e_zs(e), U.partner_to(r), y, g)) : {sees(e, r) == Lo.stat(_, r) : B.Stat}
  s

def guest_go(+e: Env, +g: Good(e), +k: Nat, +am: M.Yes(L.among(k, e_rope(e))), h: Sits(k, e_qs(e))) -> Guest(e, k):
  (+r, c) = h
  (m, +q) = c
  +a1 = {(%Equal.sym(Nat, U.partner_to(r), k, q) : M.Yes(L.among(_, e_rope(e)))
    am) : M.Yes(L.among(U.partner_to(r), e_rope(e)))}
  +e1 = {L.hits_is(L.Smelters{}, List.get(&2, S.Role, S.kinds(e_zs(e)), U.partner_to(r)), hit_in(S.kinds(e_zs(e)), e_rope(e), U.partner_to(r), e_rope(e), 0n, a1, g_seats(e, g))) : {List.get(&2, S.Role, S.kinds(e_zs(e)), U.partner_to(r)) == Some{S.AStove{}} : Maybe<&2, S.Role>}}
  (r, (m, (q, (%q : {sees(e, r) == Lo.stat(held(e_o(e), e_zs(e), _), r) : B.Stat}
    smelts(e, r, Lo.smelter_at(e_t(e), e_ps(e), e_b(e), e_zs(e), e_me(e), e_o(e), e_rope(e), r, a1, Pu.seen(e_zs(e), U.partner_to(r), S.AStove{}, e1), S.fit_get(e_t(e), S.kinds(e_zs(e)), e_ps(e), U.partner_to(r), S.AStove{}, g_fits(e, g), e1)))))))

def guest(+e: Env, +g: Good(e), +k: Nat, +am: M.Yes(L.among(k, e_rope(e)))) -> Guest(e, k):
  guest_go(e, g, k, am, sits(k, e_qs(e), has_in(k, e_rope(e), e_qs(e), am, g_has(e, g))))

# ---- First and last ----

# p takes and is served first; n: what it holds.
def Low(+e: Env, +p: B.Partner) -> Data:
  M.Both({B.first_taker(U.sorted(e_qs(e), e_ps(e), S.cells(e_b(e), e_zs(e)), e_me(e), En.item(e_o(e)))) == Some{sees(e, p)} : Maybe<&2, B.Stat>}, M.Both(M.Yes(L.among(U.partner_to(p), e_rope(e))), {sees(e, p) == Lo.stat(held(e_o(e), e_zs(e), U.partner_to(p)), p) : B.Stat}))

def High(+e: Env, +p: B.Partner) -> Data:
  M.Both({B.last_giver(U.sorted(e_qs(e), e_ps(e), S.cells(e_b(e), e_zs(e)), e_me(e), En.item(e_o(e)))) == Some{sees(e, p)} : Maybe<&2, B.Stat>}, M.Both(M.Yes(L.among(U.partner_to(p), e_rope(e))), {sees(e, p) == Lo.stat(held(e_o(e), e_zs(e), U.partner_to(p)), p) : B.Stat}))

def h_of(+e: Env, +k: Nat) -> Nat:
  held(e_o(e), e_zs(e), k)

def w_of(+e: Env, +k: Nat) -> Nat:
  K.wait(e_rope(e), e_us(e), k)

def low_two(+e: Env, +g: Good(e), +p: B.Partner, +ft: {B.first_taker(U.sorted(e_qs(e), e_ps(e), S.cells(e_b(e), e_zs(e)), e_me(e), En.item(e_o(e)))) == Some{sees(e, p)} : Maybe<&2, B.Stat>}, +ap: M.Yes(L.among(U.partner_to(p), e_rope(e))), +sp: {sees(e, p) == Lo.stat(held(e_o(e), e_zs(e), U.partner_to(p)), p) : B.Stat}, op: U.Of(p, e_qs(e)),
  +r: B.Partner, +k: Nat, +kr: {U.partner_to(r) == k : Nat}, +sr: {sees(e, r) == Lo.stat(h_of(e, k), r) : B.Stat}, +am: M.Yes(L.among(k, e_rope(e))), +q: M.Yes(Nat.is_lt(h_of(e, k), 10n)), mm: U.Of(r, e_qs(e)) & U.Of(r, e_qs(e))) ->
    N.Fore(h_of(e, U.partner_to(p)), w_of(e, U.partner_to(p)), h_of(e, k), w_of(e, k)):
  (m1, m2) = mm
  +ar = {(%Equal.sym(Nat, U.partner_to(r), k, kr) : M.Yes(L.among(_, e_rope(e)))
    am) : M.Yes(L.among(U.partner_to(r), e_rope(e)))}
  +fo = {(%sr : U.Fore(Lo.stat(h_of(e, U.partner_to(p)), p), _)
    %sp : U.Fore(_, sees(e, r))
    P.first_of(p, e_qs(e), e_ps(e), S.cells(e_b(e), e_zs(e)), e_me(e), En.item(e_o(e)), ft, r, m1, (%Equal.sym(B.Stat, sees(e, r), Lo.stat(h_of(e, k), r), sr) : M.Yes(B.takes_of(_))
      q))) : U.Fore(Lo.stat(h_of(e, U.partner_to(p)), p), Lo.stat(h_of(e, k), r))}
  fore_as(h_of(e, U.partner_to(p)), h_of(e, k), w_of(e, U.partner_to(p)), w_of(e, k), K.used(p), K.used(r), level(h_of(e, U.partner_to(p)), h_of(e, k), p, r, fo),
    (%kr : @h:T.Le(K.used(r), K.used(p)) -> T.Le(w_of(e, _), w_of(e, U.partner_to(p)))
      W.fair_le(e_rope(e), e_us(e), r, p, ar, ap, K.fair_at(e_rope(e), e_us(e), r, p, e_qs(e), e_qs(e), g_fair(e, g), m2, op))))

def low_in(+e: Env, +g: Good(e), +p: B.Partner, lo: Low(e, p), op: U.Of(p, e_qs(e)), +r: B.Partner, +k: Nat, m: U.Of(r, e_qs(e)), +kr: {U.partner_to(r) == k : Nat}, +sr: {sees(e, r) == Lo.stat(h_of(e, k), r) : B.Stat}, +am: M.Yes(L.among(k, e_rope(e))), +q: M.Yes(Nat.is_lt(h_of(e, k), 10n))) ->
    N.Fore(h_of(e, U.partner_to(p)), w_of(e, U.partner_to(p)), h_of(e, k), w_of(e, k)):
  (+ft, (+ap, sp)) = lo
  low_two(e, g, p, ft, ap, sp, op, r, k, kr, sr, am, q, K.of_twice(r, e_qs(e), m))

def low_take(b: Bool, +e: Env, +g: Good(e), +p: B.Partner, +lo: Low(e, p), op: U.Of(p, e_qs(e)), +r: B.Partner, +k: Nat, m: U.Of(r, e_qs(e)), +kr: {U.partner_to(r) == k : Nat}, +sr: {sees(e, r) == Lo.stat(h_of(e, k), r) : B.Stat}, +am: M.Yes(L.among(k, e_rope(e))), +q: {Nat.is_lt(h_of(e, k), 10n) == b : Bool}) ->
    St.OneOf(T.Le(10n, h_of(e, k)), N.Fore(h_of(e, U.partner_to(p)), w_of(e, U.partner_to(p)), h_of(e, k), w_of(e, k))):
  match b:
    case False{}:
      Inl{Pu.nlt_le(h_of(e, k), 10n, q)}
    case True{}:
      Inr{low_in(e, g, p, lo, op, r, k, m, kr, sr, am, q)}

def low_guest(+e: Env, +g: Good(e), +p: B.Partner, +lo: Low(e, p), op: U.Of(p, e_qs(e)), +k: Nat, +am: M.Yes(L.among(k, e_rope(e))), h: Guest(e, k)) -> St.OneOf(T.Le(10n, h_of(e, k)), N.Fore(h_of(e, U.partner_to(p)), w_of(e, U.partner_to(p)), h_of(e, k), w_of(e, k))):
  (+r, c) = h
  (m, d) = c
  (+kr, sr) = d
  low_take(Nat.is_lt(h_of(e, k), 10n), e, g, p, lo, op, r, k, m, kr, sr, am, {==})

def low_at(+e: Env, +g: Good(e), +p: B.Partner, +lo: Low(e, p), op: U.Of(p, e_qs(e)), +k: Nat, +am: M.Yes(L.among(k, e_rope(e)))) -> St.OneOf(T.Le(10n, h_of(e, k)), N.Fore(h_of(e, U.partner_to(p)), w_of(e, U.partner_to(p)), h_of(e, k), w_of(e, k))):
  low_guest(e, g, p, lo, op, k, am, guest(e, g, k, am))

def is_zero(n: Nat, +q: M.No(Bool.not(Nat.is_eq(n, 0n)))) -> {n == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      Empty.absurd({1n+m == 0n : Nat}, A.true_false(q))

def high_two(+e: Env, +g: Good(e), +p: B.Partner, +ft: {B.last_giver(U.sorted(e_qs(e), e_ps(e), S.cells(e_b(e), e_zs(e)), e_me(e), En.item(e_o(e)))) == Some{sees(e, p)} : Maybe<&2, B.Stat>}, +ap: M.Yes(L.among(U.partner_to(p), e_rope(e))), +sp: {sees(e, p) == Lo.stat(held(e_o(e), e_zs(e), U.partner_to(p)), p) : B.Stat}, op: U.Of(p, e_qs(e)),
  +r: B.Partner, +k: Nat, +kr: {U.partner_to(r) == k : Nat}, +sr: {sees(e, r) == Lo.stat(h_of(e, k), r) : B.Stat}, +am: M.Yes(L.among(k, e_rope(e))), +q: M.Yes(Bool.not(Nat.is_eq(h_of(e, k), 0n))), mm: U.Of(r, e_qs(e)) & U.Of(r, e_qs(e))) ->
    N.Fore(h_of(e, k), w_of(e, k), h_of(e, U.partner_to(p)), w_of(e, U.partner_to(p))):
  (m1, m2) = mm
  +ar = {(%Equal.sym(Nat, U.partner_to(r), k, kr) : M.Yes(L.among(_, e_rope(e)))
    am) : M.Yes(L.among(U.partner_to(r), e_rope(e)))}
  +fo = {(%sr : U.Fore(_, Lo.stat(h_of(e, U.partner_to(p)), p))
    %sp : U.Fore(sees(e, r), _)
    P.last_of(p, e_qs(e), e_ps(e), S.cells(e_b(e), e_zs(e)), e_me(e), En.item(e_o(e)), ft, r, m1, (%Equal.sym(B.Stat, sees(e, r), Lo.stat(h_of(e, k), r), sr) : M.Yes(B.gives_of(_))
      q))) : U.Fore(Lo.stat(h_of(e, k), r), Lo.stat(h_of(e, U.partner_to(p)), p))}
  fore_as(h_of(e, k), h_of(e, U.partner_to(p)), w_of(e, k), w_of(e, U.partner_to(p)), K.used(r), K.used(p), level(h_of(e, k), h_of(e, U.partner_to(p)), r, p, fo),
    (%kr : @h:T.Le(K.used(p), K.used(r)) -> T.Le(w_of(e, U.partner_to(p)), w_of(e, _))
      W.fair_le(e_rope(e), e_us(e), p, r, ap, ar, K.fair_at(e_rope(e), e_us(e), p, r, e_qs(e), e_qs(e), g_fair(e, g), op, m2))))

def high_in(+e: Env, +g: Good(e), +p: B.Partner, lo: High(e, p), op: U.Of(p, e_qs(e)), +r: B.Partner, +k: Nat, m: U.Of(r, e_qs(e)), +kr: {U.partner_to(r) == k : Nat}, +sr: {sees(e, r) == Lo.stat(h_of(e, k), r) : B.Stat}, +am: M.Yes(L.among(k, e_rope(e))), +q: M.Yes(Bool.not(Nat.is_eq(h_of(e, k), 0n)))) ->
    N.Fore(h_of(e, k), w_of(e, k), h_of(e, U.partner_to(p)), w_of(e, U.partner_to(p))):
  (+ft, (+ap, sp)) = lo
  high_two(e, g, p, ft, ap, sp, op, r, k, kr, sr, am, q, K.of_twice(r, e_qs(e), m))

def high_take(b: Bool, +e: Env, +g: Good(e), +p: B.Partner, +lo: High(e, p), op: U.Of(p, e_qs(e)), +r: B.Partner, +k: Nat, m: U.Of(r, e_qs(e)), +kr: {U.partner_to(r) == k : Nat}, +sr: {sees(e, r) == Lo.stat(h_of(e, k), r) : B.Stat}, +am: M.Yes(L.among(k, e_rope(e))), +q: {Bool.not(Nat.is_eq(h_of(e, k), 0n)) == b : Bool}) ->
    St.OneOf({h_of(e, k) == 0n : Nat}, N.Fore(h_of(e, k), w_of(e, k), h_of(e, U.partner_to(p)), w_of(e, U.partner_to(p)))):
  match b:
    case False{}:
      Inl{is_zero(h_of(e, k), q)}
    case True{}:
      Inr{high_in(e, g, p, lo, op, r, k, m, kr, sr, am, q)}

def high_guest(+e: Env, +g: Good(e), +p: B.Partner, +lo: High(e, p), op: U.Of(p, e_qs(e)), +k: Nat, +am: M.Yes(L.among(k, e_rope(e))), h: Guest(e, k)) -> St.OneOf({h_of(e, k) == 0n : Nat}, N.Fore(h_of(e, k), w_of(e, k), h_of(e, U.partner_to(p)), w_of(e, U.partner_to(p)))):
  (+r, c) = h
  (m, d) = c
  (+kr, sr) = d
  high_take(Bool.not(Nat.is_eq(h_of(e, k), 0n)), e, g, p, lo, op, r, k, m, kr, sr, am, {==})

def high_at(+e: Env, +g: Good(e), +p: B.Partner, +lo: High(e, p), op: U.Of(p, e_qs(e)), +k: Nat, +am: M.Yes(L.among(k, e_rope(e)))) -> St.OneOf({h_of(e, k) == 0n : Nat}, N.Fore(h_of(e, k), w_of(e, k), h_of(e, U.partner_to(p)), w_of(e, U.partner_to(p)))):
  high_guest(e, g, p, lo, op, k, am, guest(e, g, k, am))
