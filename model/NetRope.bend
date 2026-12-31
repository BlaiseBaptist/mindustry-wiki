import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveEight.bend as Ei
import ./FourUp.bend as U
import ./Machine.bend as M
import ./NetClock.bend as Cl
import ./NetHaul.bend as H
import ./NetKin.bend as K
import ./NetLand.bend as L
import ./NetLook.bend as Lo
import ./NetPut.bend as Pu
import ./NetSeam.bend as N
import ./NetState.bend as S
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# The same for the whole rope, in the words of NetSeam.bend: the emptiest, the
# fullest, all the same, or nobody can give to anybody.

# ---- The counts by the rope ----

def drop(j: Nat, xs: +List<Nat>) -> +List<Nat>:
  match j xs:
    case 0n xs:
      xs
    case 1n+i Nil{}:
      Nil{}
    case 1n+i Con{x, r}:
      drop(i, r)

def tail(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def drop_num(j: Nat, xs: +List<Nat>) -> {N.num(drop(j, xs), 0n) == N.num(xs, j) : Nat}:
  match j xs:
    case 0n +xs:
      {==}
    case 1n+i Nil{}:
      {==}
    case 1n+i Con{+x, +r}:
      drop_num(i, r)

def drop_next(j: Nat, xs: +List<Nat>) -> {drop(1n+j, xs) == tail(drop(j, xs)) : +List<Nat>}:
  match j xs:
    case 0n Nil{}:
      {==}
    case 0n Con{+x, +r}:
      {==}
    case 1n+i Nil{}:
      {==}
    case 1n+i Con{+x, +r}:
      drop_next(i, r)

def pred(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+m:
      m

def waits(+rope: +List<Nat>, +us: +List<Nat>, r: +List<Nat>) -> +List<Nat>:
  match r:
    case Nil{}:
      Nil{}
    case Con{k, q}:
      K.wait(rope, us, k) <> waits(rope, us, q)

def there(+ks: +List<S.Role>, +rope: +List<Nat>, +k: Nat) -> Bool:
  L.among(k, rope) && L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k))

def seat_in(+ks: +List<S.Role>, +rope: +List<Nat>, +k: Nat, +q: +List<Nat>, +j: Nat, +s: M.Yes(H.seats(ks, rope, Con{k, q}, j))) -> M.Yes(L.among(k, rope)):
  L.and_l(L.among(k, rope), L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)), L.and_l(there(ks, rope, k), Nat.is_eq(K.place(rope, k), j) && H.seats(ks, rope, q, 1n+j), s))

def seat_at(+ks: +List<S.Role>, +rope: +List<Nat>, +k: Nat, +q: +List<Nat>, +j: Nat, +s: M.Yes(H.seats(ks, rope, Con{k, q}, j))) -> {K.place(rope, k) == j : Nat}:
  A.eq_of_is_eq(K.place(rope, k), j, L.and_l(Nat.is_eq(K.place(rope, k), j), H.seats(ks, rope, q, 1n+j), L.and_r(there(ks, rope, k), Nat.is_eq(K.place(rope, k), j) && H.seats(ks, rope, q, 1n+j), s)))

def seat_on(+ks: +List<S.Role>, +rope: +List<Nat>, +k: Nat, +q: +List<Nat>, +j: Nat, +s: M.Yes(H.seats(ks, rope, Con{k, q}, j))) -> M.Yes(H.seats(ks, rope, q, 1n+j)):
  L.and_r(Nat.is_eq(K.place(rope, k), j), H.seats(ks, rope, q, 1n+j), L.and_r(there(ks, rope, k), Nat.is_eq(K.place(rope, k), j) && H.seats(ks, rope, q, 1n+j), s))

def two_heads(+u: Nat, +w: Nat, +a: +List<Nat>, +b: +List<Nat>, +e: {u == w : Nat}, +f: {a == b : +List<Nat>}) -> {Con{u, a} == Con{w, b} : +List<Nat>}:
  %e : {Con{u, a} == Con{_, b} : +List<Nat>}
  Equal.cong(+List<Nat>, +List<Nat>, z => Con{u, z}, a, b, f)

def waits_go(+ks: +List<S.Role>, +rope: +List<Nat>, +us: +List<Nat>, r: +List<Nat>, vs: +List<Nat>, +j: Nat, +s: M.Yes(H.seats(ks, rope, r, j)), +d: {drop(j, us) == vs : +List<Nat>}, +n: {M.len(vs) == M.len(r) : Nat}) -> {waits(rope, us, r) == vs : +List<Nat>}:
  match r vs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+v, +q}:
      Empty.absurd({Nil{} == Con{v, q} : +List<Nat>}, Cl.succ_zero(M.len(q), n))
    case Con{+k, +q} Nil{}:
      Empty.absurd({waits(rope, us, Con{k, q}) == Nil{} : +List<Nat>}, Cl.succ_zero(M.len(q), Equal.sym(Nat, 0n, 1n+M.len(q), n)))
    case Con{+k, +q} Con{+v, +w}:
      two_heads(K.wait(rope, us, k), v, waits(rope, us, q), w,
        (%Equal.sym(Nat, K.place(rope, k), j, seat_at(ks, rope, k, q, j, s)) : {N.num(us, _) == v : Nat}
          %drop_num(j, us) : {_ == v : Nat}
          Equal.cong(+List<Nat>, Nat, z => N.num(z, 0n), drop(j, us), Con{v, w}, d)),
        waits_go(ks, rope, us, q, w, 1n+j, seat_on(ks, rope, k, q, j, s), Equal.trans(+List<Nat>, drop(1n+j, us), tail(drop(j, us)), w, drop_next(j, us), Equal.cong(+List<Nat>, +List<Nat>, z => tail(z), drop(j, us), Con{v, w}, d)),
          Equal.cong(Nat, Nat, z => pred(z), 1n+M.len(w), 1n+M.len(q), n)))

def waits_is(+e: H.Env, +g: H.Good(e)) -> {waits(H.e_rope(e), H.e_us(e), H.e_rope(e)) == H.e_us(e) : +List<Nat>}:
  waits_go(S.kinds(H.e_zs(e)), H.e_rope(e), H.e_us(e), H.e_rope(e), H.e_us(e), 0n, H.g_seats(e, g), {==}, H.g_len(e, g))

# ---- The emptiest and the fullest ----

def empts_go(+e: H.Env, +g: H.Good(e), +p: B.Partner, +lo: H.Low(e, p), +k: Nat, +r: +List<Nat>, +am: M.Yes(L.among(k, H.e_rope(e))), ops: U.Of(p, H.e_qs(e)) & U.Of(p, H.e_qs(e)), more: @op:U.Of(p, H.e_qs(e)) -> N.Emptiest(H.h_of(e, U.partner_to(p)), H.w_of(e, U.partner_to(p)), H.helds(H.e_o(e), H.e_zs(e), r), waits(H.e_rope(e), H.e_us(e), r))) ->
    N.Emptiest(H.h_of(e, U.partner_to(p)), H.w_of(e, U.partner_to(p)), H.helds(H.e_o(e), H.e_zs(e), Con{k, r}), waits(H.e_rope(e), H.e_us(e), Con{k, r})):
  (a, b) = ops
  (H.low_at(e, g, p, lo, a, k, am), more(b))

def empts(+e: H.Env, +g: H.Good(e), +p: B.Partner, +lo: H.Low(e, p), r: +List<Nat>, +j: Nat, +s: M.Yes(H.seats(S.kinds(H.e_zs(e)), H.e_rope(e), r, j)), op: U.Of(p, H.e_qs(e))) ->
    N.Emptiest(H.h_of(e, U.partner_to(p)), H.w_of(e, U.partner_to(p)), H.helds(H.e_o(e), H.e_zs(e), r), waits(H.e_rope(e), H.e_us(e), r)):
  match r:
    case Nil{}:
      Unit{}
    case Con{+k, +t}:
      empts_go(e, g, p, lo, k, t, seat_in(S.kinds(H.e_zs(e)), H.e_rope(e), k, t, j, s), K.of_twice(p, H.e_qs(e), op), a => empts(e, g, p, lo, t, 1n+j, seat_on(S.kinds(H.e_zs(e)), H.e_rope(e), k, t, j, s), a))

def fulls_go(+e: H.Env, +g: H.Good(e), +p: B.Partner, +lo: H.High(e, p), +k: Nat, +r: +List<Nat>, +am: M.Yes(L.among(k, H.e_rope(e))), ops: U.Of(p, H.e_qs(e)) & U.Of(p, H.e_qs(e)), more: @op:U.Of(p, H.e_qs(e)) -> N.Fullest(H.h_of(e, U.partner_to(p)), H.w_of(e, U.partner_to(p)), H.helds(H.e_o(e), H.e_zs(e), r), waits(H.e_rope(e), H.e_us(e), r))) ->
    N.Fullest(H.h_of(e, U.partner_to(p)), H.w_of(e, U.partner_to(p)), H.helds(H.e_o(e), H.e_zs(e), Con{k, r}), waits(H.e_rope(e), H.e_us(e), Con{k, r})):
  (a, b) = ops
  (H.high_at(e, g, p, lo, a, k, am), more(b))

def fulls(+e: H.Env, +g: H.Good(e), +p: B.Partner, +lo: H.High(e, p), r: +List<Nat>, +j: Nat, +s: M.Yes(H.seats(S.kinds(H.e_zs(e)), H.e_rope(e), r, j)), op: U.Of(p, H.e_qs(e))) ->
    N.Fullest(H.h_of(e, U.partner_to(p)), H.w_of(e, U.partner_to(p)), H.helds(H.e_o(e), H.e_zs(e), r), waits(H.e_rope(e), H.e_us(e), r)):
  match r:
    case Nil{}:
      Unit{}
    case Con{+k, +t}:
      fulls_go(e, g, p, lo, k, t, seat_in(S.kinds(H.e_zs(e)), H.e_rope(e), k, t, j, s), K.of_twice(p, H.e_qs(e), op), a => fulls(e, g, p, lo, t, 1n+j, seat_on(S.kinds(H.e_zs(e)), H.e_rope(e), k, t, j, s), a))

def ns(+e: H.Env) -> +List<Nat>:
  H.helds(H.e_o(e), H.e_zs(e), H.e_rope(e))

law emptiest:
  for +e: H.Env
  for +g: H.Good(e)
  for +p: B.Partner
  for +lo: H.Low(e, p)
  for op: U.Of(p, H.e_qs(e))
  N.Emptiest(H.h_of(e, U.partner_to(p)), H.w_of(e, U.partner_to(p)), ns(e), H.e_us(e))

def emptiest(e, g, p, lo, op):
  %waits_is(e, g) : N.Emptiest(H.h_of(e, U.partner_to(p)), H.w_of(e, U.partner_to(p)), ns(e), _)
  empts(e, g, p, lo, H.e_rope(e), 0n, H.g_seats(e, g), op)

law fullest:
  for +e: H.Env
  for +g: H.Good(e)
  for +p: B.Partner
  for +lo: H.High(e, p)
  for op: U.Of(p, H.e_qs(e))
  N.Fullest(H.h_of(e, U.partner_to(p)), H.w_of(e, U.partner_to(p)), ns(e), H.e_us(e))

def fullest(e, g, p, lo, op):
  %waits_is(e, g) : N.Fullest(H.h_of(e, U.partner_to(p)), H.w_of(e, U.partner_to(p)), ns(e), _)
  fulls(e, g, p, lo, H.e_rope(e), 0n, H.g_seats(e, g), op)

# ---- All the same ----

def fore_le(+n: Nat, +a: Nat, +m: Nat, +b: Nat, f: N.Fore(n, a, m, b)) -> T.Le(n, m):
  match f:
    case Inl{+h}:
      A.le_trans(n, 1n+n, m, A.le_succ(n), h)
    case Inr{h}:
      (+q, r) = h
      %q : T.Le(n, _)
      A.le_refl(n)

def low_le(+n: Nat, +m: Nat, +a: Nat, +b: Nat, +l: T.Le(n, 10n), x: St.OneOf(T.Le(10n, m), N.Fore(n, a, m, b))) -> T.Le(n, m):
  match x:
    case Inl{+h}:
      A.le_trans(n, 10n, m, l, h)
    case Inr{h}:
      fore_le(n, a, m, b, h)

def high_le(+n: Nat, +m: Nat, +a: Nat, +b: Nat, x: St.OneOf({m == 0n : Nat}, N.Fore(m, b, n, a))) -> T.Le(m, n):
  match x:
    case Inl{+q}:
      %Equal.sym(Nat, m, 0n, q) : T.Le(_, n)
      A.zero_le(n)
    case Inr{h}:
      fore_le(m, b, n, a, h)

def even_go(+e: H.Env, +g: H.Good(e), +p: B.Partner, +q: B.Partner, +lo: H.Low(e, p), +hi: H.High(e, q), +k: Nat, +r: +List<Nat>, +am: M.Yes(L.among(k, H.e_rope(e))), +l: T.Le(H.h_of(e, U.partner_to(p)), 10n), +pq: {H.h_of(e, U.partner_to(q)) == H.h_of(e, U.partner_to(p)) : Nat},
  ops: U.Of(p, H.e_qs(e)) & U.Of(p, H.e_qs(e)), oqs: U.Of(q, H.e_qs(e)) & U.Of(q, H.e_qs(e)), more: @op:U.Of(p, H.e_qs(e)) -> @oq:U.Of(q, H.e_qs(e)) -> N.Same(H.h_of(e, U.partner_to(p)), H.helds(H.e_o(e), H.e_zs(e), r))) ->
    N.Same(H.h_of(e, U.partner_to(p)), H.helds(H.e_o(e), H.e_zs(e), Con{k, r})):
  (a, b) = ops
  (c, d) = oqs
  (A.le_antisym(H.h_of(e, k), H.h_of(e, U.partner_to(p)), (%pq : T.Le(H.h_of(e, k), _)
    high_le(H.h_of(e, U.partner_to(q)), H.h_of(e, k), H.w_of(e, U.partner_to(q)), H.w_of(e, k), H.high_at(e, g, q, hi, c, k, am))),
    low_le(H.h_of(e, U.partner_to(p)), H.h_of(e, k), H.w_of(e, U.partner_to(p)), H.w_of(e, k), l, H.low_at(e, g, p, lo, a, k, am))), more(b, d))

def evens(+e: H.Env, +g: H.Good(e), +p: B.Partner, +q: B.Partner, +lo: H.Low(e, p), +hi: H.High(e, q), +l: T.Le(H.h_of(e, U.partner_to(p)), 10n), +pq: {H.h_of(e, U.partner_to(q)) == H.h_of(e, U.partner_to(p)) : Nat},
  r: +List<Nat>, +j: Nat, +s: M.Yes(H.seats(S.kinds(H.e_zs(e)), H.e_rope(e), r, j)), op: U.Of(p, H.e_qs(e)), oq: U.Of(q, H.e_qs(e))) -> N.Same(H.h_of(e, U.partner_to(p)), H.helds(H.e_o(e), H.e_zs(e), r)):
  match r:
    case Nil{}:
      Unit{}
    case Con{+k, +t}:
      even_go(e, g, p, q, lo, hi, k, t, seat_in(S.kinds(H.e_zs(e)), H.e_rope(e), k, t, j, s), l, pq, K.of_twice(p, H.e_qs(e), op), K.of_twice(q, H.e_qs(e), oq),
        a => b => evens(e, g, p, q, lo, hi, l, pq, t, 1n+j, seat_on(S.kinds(H.e_zs(e)), H.e_rope(e), k, t, j, s), a, b))

# ---- Nobody can give to anybody ----

def bump_same(ss: +List<B.Stat>, +g: Bool, +t: Bool) -> {B.distinct(B.bump(ss), g, t) == B.distinct(ss, g, t) : Bool}:
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      Equal.cong(Bool, Bool, z => ((g && takes) || (t && gives)) || z, B.distinct(B.bump(r), g || gives, t || takes), B.distinct(r, g || gives, t || takes), bump_same(r, g || gives, t || takes))

def mine(+e: H.Env) -> Bool:
  U.can(H.e_qs(e), H.e_ps(e), S.cells(H.e_b(e), H.e_zs(e)), H.e_me(e), En.item(H.e_o(e)))

def stat_to(s: B.Stat) -> Nat:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      to

# r gives and x takes.
def swap(+e: H.Env, +r: B.Partner, +x: B.Partner, +n: Nat, +m: Nat, +sr: {H.sees(e, r) == Lo.stat(n, r) : B.Stat}, +sx: {H.sees(e, x) == Lo.stat(m, x) : B.Stat}, or: U.Of(r, H.e_qs(e)), ox: U.Of(x, H.e_qs(e)), +ne: M.No(Nat.is_eq(U.partner_to(x), U.partner_to(r))),
  +a: M.Yes(Bool.not(Nat.is_eq(n, 0n))), +b: M.Yes(Nat.is_lt(m, 10n))) -> M.Yes(mine(e)):
  %bump_same(B.stats(H.e_qs(e), H.e_ps(e), S.cells(H.e_b(e), H.e_zs(e)), H.e_me(e), En.item(H.e_o(e))), False{}, False{}) : M.Yes(_)
  Ei.could(H.sees(e, x), H.sees(e, r), U.seen(H.e_qs(e), H.e_ps(e), S.cells(H.e_b(e), H.e_zs(e)), H.e_me(e), En.item(H.e_o(e))), False{}, False{},
    q => U.yes_no(Nat.is_eq(U.partner_to(x), U.partner_to(r)), (%Equal.cong(B.Stat, Nat, z => stat_to(z), Lo.stat(m, x), Lo.stat(n, r), Equal.trans(B.Stat, Lo.stat(m, x), H.sees(e, x), Lo.stat(n, r), Equal.sym(B.Stat, H.sees(e, x), Lo.stat(m, x), sx), Equal.trans(B.Stat, H.sees(e, x), H.sees(e, r), Lo.stat(n, r), q, sr))) : M.Yes(Nat.is_eq(U.partner_to(x), _))
      A.is_eq_refl(U.partner_to(x))), ne),
    U.looked(x, H.e_qs(e), H.e_ps(e), S.cells(H.e_b(e), H.e_zs(e)), H.e_me(e), En.item(H.e_o(e)), ox), U.looked(r, H.e_qs(e), H.e_ps(e), S.cells(H.e_b(e), H.e_zs(e)), H.e_me(e), En.item(H.e_o(e)), or),
    (%Equal.sym(B.Stat, H.sees(e, x), Lo.stat(m, x), sx) : M.Yes(B.takes_of(_))
      b), (%Equal.sym(B.Stat, H.sees(e, r), Lo.stat(n, r), sr) : M.Yes(B.gives_of(_))
      a))

def swap_of(+e: H.Env, +k: Nat, +i: Nat, +ki: M.No(Nat.is_eq(i, k)), +a: M.Yes(Bool.not(Nat.is_eq(H.h_of(e, k), 0n))), +b: M.Yes(Nat.is_lt(H.h_of(e, i), 10n)), h: H.Guest(e, k), f: H.Guest(e, i)) -> M.Yes(mine(e)):
  (+r, c) = h
  (or, d) = c
  (+kr, sr) = d
  (+x, c1) = f
  (ox, d1) = c1
  (+kx, sx) = d1
  swap(e, r, x, H.h_of(e, k), H.h_of(e, i), sr, sx, or, ox, (%Equal.sym(Nat, U.partner_to(x), i, kx) : M.No(Nat.is_eq(_, U.partner_to(r)))
    %Equal.sym(Nat, U.partner_to(r), k, kr) : M.No(Nat.is_eq(i, _))
    ki), a, b)

def differ(b: Bool, +i: Nat, +k: Nat, +rope: +List<Nat>, +x: Nat, +y: Nat, +pk: {K.place(rope, k) == x : Nat}, +pi: {K.place(rope, i) == y : Nat}, +ne: M.No(Nat.is_eq(x, y)), +q: {Nat.is_eq(i, k) == b : Bool}) -> M.No(Nat.is_eq(i, k)):
  match b:
    case False{}:
      q
    case True{}:
      Empty.absurd(M.No(Nat.is_eq(i, k)), U.yes_no(Nat.is_eq(x, y), (%pk : M.Yes(Nat.is_eq(_, y))
        %pi : M.Yes(Nat.is_eq(K.place(rope, k), _))
        %A.eq_of_is_eq(i, k, q) : M.Yes(Nat.is_eq(K.place(rope, _), K.place(rope, i)))
        A.is_eq_refl(K.place(rope, i))), ne))

def still_go(a: Bool, b: Bool, c: Bool, +e: H.Env, +g: H.Good(e), +no: M.No(mine(e)), +k: Nat, +i: Nat, +x: Nat, +y: Nat, +ak: M.Yes(L.among(k, H.e_rope(e))), +ai: M.Yes(L.among(i, H.e_rope(e))), +pk: {K.place(H.e_rope(e), k) == x : Nat}, +pi: {K.place(H.e_rope(e), i) == y : Nat},
  +qa: {Nat.is_eq(x, y) == a : Bool}, +qb: {Bool.not(Nat.is_eq(H.h_of(e, k), 0n)) == b : Bool}, +qc: {Nat.is_lt(H.h_of(e, i), 10n) == c : Bool}) -> St.OneOf({x == y : Nat}, St.OneOf({H.h_of(e, k) == 0n : Nat}, T.Le(10n, H.h_of(e, i)))):
  match a b c:
    case True{} _ _:
      Inl{A.eq_of_is_eq(x, y, qa)}
    case False{} False{} _:
      Inr{Inl{H.is_zero(H.h_of(e, k), qb)}}
    case False{} True{} False{}:
      Inr{Inr{Pu.nlt_le(H.h_of(e, i), 10n, qc)}}
    case False{} True{} True{}:
      Empty.absurd(St.OneOf({x == y : Nat}, St.OneOf({H.h_of(e, k) == 0n : Nat}, T.Le(10n, H.h_of(e, i)))),
        U.yes_no(mine(e), swap_of(e, k, i, differ(Nat.is_eq(i, k), i, k, H.e_rope(e), x, y, pk, pi, qa, {==}), qb, qc, H.guest(e, g, k, ak), H.guest(e, g, i, ai)), no))

def still_in(+e: H.Env, +g: H.Good(e), +no: M.No(mine(e)), +k: Nat, +x: Nat, +ak: M.Yes(L.among(k, H.e_rope(e))), +pk: {K.place(H.e_rope(e), k) == x : Nat}, r: +List<Nat>, +j: Nat, +s: M.Yes(H.seats(S.kinds(H.e_zs(e)), H.e_rope(e), r, j))) -> N.Still(x, H.h_of(e, k), H.helds(H.e_o(e), H.e_zs(e), r), j):
  match r:
    case Nil{}:
      Unit{}
    case Con{+i, +t}:
      (still_go(Nat.is_eq(x, j), Bool.not(Nat.is_eq(H.h_of(e, k), 0n)), Nat.is_lt(H.h_of(e, i), 10n), e, g, no, k, i, x, j, ak, seat_in(S.kinds(H.e_zs(e)), H.e_rope(e), i, t, j, s), pk, seat_at(S.kinds(H.e_zs(e)), H.e_rope(e), i, t, j, s), {==}, {==}, {==}),
        still_in(e, g, no, k, x, ak, pk, t, 1n+j, seat_on(S.kinds(H.e_zs(e)), H.e_rope(e), i, t, j, s)))

def stills_in(+e: H.Env, +g: H.Good(e), +no: M.No(mine(e)), r: +List<Nat>, +j: Nat, +s: M.Yes(H.seats(S.kinds(H.e_zs(e)), H.e_rope(e), r, j))) -> N.Stills(H.helds(H.e_o(e), H.e_zs(e), r), j, ns(e)):
  match r:
    case Nil{}:
      Unit{}
    case Con{+k, +t}:
      (still_in(e, g, no, k, j, seat_in(S.kinds(H.e_zs(e)), H.e_rope(e), k, t, j, s), seat_at(S.kinds(H.e_zs(e)), H.e_rope(e), k, t, j, s), H.e_rope(e), 0n, H.g_seats(e, g)),
        stills_in(e, g, no, t, 1n+j, seat_on(S.kinds(H.e_zs(e)), H.e_rope(e), k, t, j, s)))

law stills:
  for +e: H.Env
  for +g: H.Good(e)
  for +no: M.No(mine(e))
  N.Stills(ns(e), 0n, ns(e))

def stills(e, g, no):
  stills_in(e, g, no, H.e_rope(e), 0n, H.g_seats(e, g))
