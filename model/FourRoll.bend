import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FourBelt.bend as Fb
import ./FourBoard.bend as F
import ./FourCookAt.bend as Ck
import ./FourEnds.bend as Fe
import ./FourFacts.bend as Ff
import ./FourMoves.bend as Fm
import ./FourOrder.bend as Fo
import ./FourSums.bend as Su
import ./Game.bend as Game
import ./Law.bend as L
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./PhaseEnd.bend as En
import ./PhaseLink.bend as Li
import ./Ports.bend as P
import ./Stock.bend as St
import ./Timing.bend as T

# A visit of a belt, of a conveyor outside that stays empty, or of a sink keeps the
# facts of FourFacts.bend.

# From model/ThreeRuns.bend of claude/bend2-three.
def bare_row(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, r: Dr.Row(o, v, c, it, d, load), +none: {Dr.many(d) == 0n : Nat}) -> {load == M.Empty{} : M.Load}:
  match d load:
    case Dr.D0{} M.Empty{}:
      {==}
    case Dr.D0{} M.One{+a, +p}:
      Empty.absurd({M.One{a, p} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Two{+a, +p, +b, +q}:
      Empty.absurd({M.Two{a, p, b, q} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Three{+a, +p, +b, +q, +k, +w}:
      Empty.absurd({M.Three{a, p, b, q, k, w} == M.Empty{} : M.Load}, r)
    case Dr.D1{e} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 1n, 0n, none)))
    case Dr.D2{e, f} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 2n, 0n, none)))
    case Dr.D3{e, f, h} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 3n, 0n, none)))

def belt_set(+i: Nat, +load: M.Load, +low: U32, +nap: Nat, +w: B.Work) -> {B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, i, w) == B.settle(i, B.Moved{B.Belt{load, low, nap}, w}) : B.Work}:
  {==}

def some_or(n: Nat) -> St.OneOf({n == 0n : Nat}, T.Le(1n, n)):
  match n:
    case 0n:
      Inl{{==}}
    case 1n+k:
      Inr{A.zero_le(k)}

type Here is Data:
  Here{e: Ff.Env, z: F.Z, rest: +List<Nat>}

def h_e(h: Here) -> Ff.Env:
  match h:
    case Here{e, z, rest}:
      e

def h_z(h: Here) -> F.Z:
  match h:
    case Here{e, z, rest}:
      z

def h_rest(h: Here) -> +List<Nat>:
  match h:
    case Here{e, z, rest}:
      rest

def set_here(+e: Ff.Env, +z: F.Z, +rest: +List<Nat>) -> Here:
  Here{e, z, rest}

# The board after the belt let go of all but n items.
def sale(+h: Here, +sd: Nat, +g1: B.Sides, +g2: B.Sides) -> B.Work:
  F.work_at(Ff.e_b(h_e(h)), F.with_sold(sd, F.with_flips(g1, g2, h_z(h))), h_rest(h))

def Sold(+m: Nat, +h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +sd => Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => M.Both({w == sale(h, sd, g1, g2) : B.Work}, {Nat.add(sd, n) == Nat.add(F.z_sold(h_z(h)), m) : Nat})>>>

def sold_valves(+m: Nat, +h: Here, +n: Nat, +w: B.Work, x: Sold(m, h, n, w)) -> Mo.Valves(Ff.plan(h_e(h)), B.cells_of(w)):
  (+sd, (+g1, (+g2, (+a, q)))) = x
  %Equal.sym(B.Work, w, sale(h, sd, g1, g2), a) : Mo.Valves(Ff.plan(h_e(h)), B.cells_of(_))
  F.valves(Ff.e_t(h_e(h)), Ff.e_l(h_e(h)), Ff.e_b(h_e(h)), F.with_sold(sd, F.with_flips(g1, g2, h_z(h))))

def one_sold(+sd: Nat, +n: Nat, +t: Nat, +h: {Nat.add(sd, 1n+n) == t : Nat}) ->
    {Nat.add(1n+sd, n) == t : Nat}:
  A.le_antisym(Nat.add(1n+sd, n), t, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}], [sd, n, t], (A.le_of_eq(Nat.add(sd, 1n+n), t, h), Unit{}), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}], [t, sd, n], (A.le_of_eq(t, Nat.add(sd, 1n+n), Equal.sym(Nat, Nat.add(sd, 1n+n), t, h)), Unit{}), {==}))

def zero_of(+a: Nat, +h: T.Le(a, 0n)) ->
    {a == 0n : Nat}:
  A.le_antisym(a, 0n, T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}], [a], (h, Unit{}), {==}), T.lin(T.Claim{T.K{0n}, T.V{0n}}, [], [a], Unit{}, {==}))

def fall_or(+a: Nat, b: Nat, +h: T.Le(a, A.pred(b))) -> St.OneOf(T.Le(1n+a, b), {a == 0n : Nat}):
  match b:
    case 0n:
      Inr{zero_of(a, h)}
    case 1n+k:
      Inl{h}

def up_one(+a: Nat, +b: Nat, +h: T.Le(a, b)) ->
    T.Le(a, 1n+b):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [a, b], (h, Unit{}), {==})

def same_total(+s: Nat, +a: Nat, +b: Nat, +s1: Nat, +c: Nat, +h: {Nat.add(s1, c) == Nat.add(s, a) : Nat}) ->
    M.Both(T.Le(Nat.add(s, Nat.add(a, b)), Nat.add(s1, Nat.add(c, b))), T.Le(Nat.add(s, Nat.add(b, a)), Nat.add(s1, Nat.add(b, c)))):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.V{4n}}}], [s, a, b, s1, c], (A.le_of_eq(Nat.add(s, a), Nat.add(s1, c), Equal.sym(Nat, Nat.add(s1, c), Nat.add(s, a), h)), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}], [s, b, a, s1, c], (A.le_of_eq(Nat.add(s, a), Nat.add(s1, c), Equal.sym(Nat, Nat.add(s1, c), Nat.add(s, a), h)), Unit{}), {==}))

def nap_awake(+nap: Nat, +e: {nap == 0n : Nat}) -> {Nat.is_eq(nap, 60n) == False{} : Bool}:
  %Equal.sym(Nat, nap, 0n, e) : {Nat.is_eq(_, 60n) == False{} : Bool}
  {==}

def fuel_nap(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +t: Nat, +n: Nat, +k: Nat, +m: Nat, +h: T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, 1n+t)), 1n+n), +u: {m == t : Nat}, +v: T.Le(k, 1n)) ->
    M.Both(T.Le(Nat.add(Nat.add(k, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, m)), n), M.Both(T.Le(Nat.add(Nat.add(a, Nat.add(k, Nat.add(c, d))), Nat.mul(2n, m)), n), M.Both(T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(k, d))), Nat.mul(2n, m)), n), T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, k))), Nat.mul(2n, m)), n)))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.V{4n}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{4n}, T.V{7n}}, T.Claim{T.V{4n}, T.V{7n}}, T.Claim{T.V{0n}, T.K{1n}}], [k, b, c, d, m, n, a, t], (h, (A.le_of_eq(m, t, u), (A.le_of_eq(m, t, u), (v, Unit{})))), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.V{4n}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{6n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{4n}, T.V{7n}}, T.Claim{T.V{4n}, T.V{7n}}, T.Claim{T.V{1n}, T.K{1n}}], [a, k, c, d, m, n, b, t], (h, (A.le_of_eq(m, t, u), (A.le_of_eq(m, t, u), (v, Unit{})))), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.V{4n}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{6n}, T.V{3n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{4n}, T.V{7n}}, T.Claim{T.V{4n}, T.V{7n}}, T.Claim{T.V{2n}, T.K{1n}}], [a, b, k, d, m, n, c, t], (h, (A.le_of_eq(m, t, u), (A.le_of_eq(m, t, u), (v, Unit{})))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.V{4n}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{6n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{4n}, T.V{7n}}, T.Claim{T.V{4n}, T.V{7n}}, T.Claim{T.V{3n}, T.K{1n}}], [a, b, c, k, m, n, d, t], (h, (A.le_of_eq(m, t, u), (A.le_of_eq(m, t, u), (v, Unit{})))), {==}))))

def fuel_up(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +t: Nat, +n: Nat, +k: Nat, +h: T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, 1n+t)), 1n+n), +v: T.Le(k, 1n)) ->
    M.Both(T.Le(Nat.add(Nat.add(k, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, t)), n), M.Both(T.Le(Nat.add(Nat.add(a, Nat.add(k, Nat.add(c, d))), Nat.mul(2n, t)), n), M.Both(T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(k, d))), Nat.mul(2n, t)), n), T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, k))), Nat.mul(2n, t)), n)))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.V{4n}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{4n}}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{0n}, T.K{1n}}], [k, b, c, d, t, n, a], (h, (v, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.V{4n}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{6n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{4n}}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{1n}, T.K{1n}}], [a, k, c, d, t, n, b], (h, (v, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.V{4n}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{6n}, T.V{3n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{4n}}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{2n}, T.K{1n}}], [a, b, k, d, t, n, c], (h, (v, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.V{4n}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{6n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{4n}}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{3n}, T.K{1n}}], [a, b, c, k, t, n, d], (h, (v, Unit{})), {==}))))

def none_rear(d: Dr.Due, +h: {Dr.many(d) == 0n : Nat}) -> {Dr.rear(d) == 0n : Nat}:
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{a}:
      Empty.absurd({a == 0n : Nat}, A.false_true(A.le_of_eq(1n, 0n, h)))
    case Dr.D2{a, b}:
      Empty.absurd({b == 0n : Nat}, A.false_true(A.le_of_eq(2n, 0n, h)))
    case Dr.D3{a, b, c}:
      Empty.absurd({c == 0n : Nat}, A.false_true(A.le_of_eq(3n, 0n, h)))

# ---- Belt 8 ----

def site_west(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{Ff.plan(h_e(y)), Ff.e_k(h_e(y)), 8n, Some{15n}, Game.West{}, M.Silicon{}}

def Sold_west(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sold(Dr.many(F.s_due(F.z_h1(h_z(h)))), h, n, w)

def landed_west(+h: Here, +n: Nat, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +q: {Nat.add(sd, 1n+n) == Nat.add(F.z_sold(h_z(h)), Dr.many(F.s_due(F.z_h1(h_z(h))))) : Nat}, +v: B.Work,
  x: Fm.Sold(Ff.e_b(h_e(h)), F.with_sold(sd, F.with_flips(g1, g2, h_z(h))), h_rest(h), v)) -> Sold_west(h, n, v):
  (+k1, (+k2, ev)) = x
  (1n+sd, (k1, (k2, (ev, one_sold(sd, n, Nat.add(F.z_sold(h_z(h)), Dr.many(F.s_due(F.z_h1(h_z(h))))), q)))))

def pass_west(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: Sold_west(h, 1n+n, w), l: Dr.Passes(site_west(h), w, v)) -> Sold_west(h, n, v):
  (+sd, (+g1, (+g2, (eq, q)))) = i
  landed_west(h, n, sd, g1, g2, q, v, Fm.sold_lands(F.West{}, Ff.e_t(h_e(h)), Ff.e_l(h_e(h)), Ff.e_b(h_e(h)), F.with_sold(sd, F.with_flips(g1, g2, h_z(h))), h_rest(h), Ff.e_k(h_e(h)), v,
    (%eq : Dr.Passes(site_west(h), _, v)
      l)))

def half_west(+e: Ff.Env, +z: F.Z, +rest: +List<Nat>, +rear1: Nat, +todo1: +List<Nat>, +r: St.OneOf(T.Le(1n+rear1, Dr.rear(F.s_due(F.z_h1(z)))), {rear1 == 0n : Nat}), +ce: T.Le(L.count(Con{8n, rest}, 8n), 1n+L.count(todo1, 8n)), x: Ff.West(e, z, Con{8n, rest})) ->
    Sigma<&2, &2, Nat, +u => Su.Half(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_a(z)), F.p_made(F.z_c(z)), F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), rear1, L.count(todo1, 8n))>:
  (+u, x1) = x
  (u, Su.half_belt(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_a(z)), F.p_made(F.z_c(z)), F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), Dr.rear(F.s_due(F.z_h1(z))), L.count(Con{8n, rest}, 8n), rear1, L.count(todo1, 8n), x1, r, ce))

def seen_west(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {Or.next(F.parts(t, l), k, F.work_at(b, z, Con{8n, rest})) == B.settle(8n, B.roll(F.s_load(F.z_h1(z)), F.s_nap(F.z_h1(z)), 43003360, M.one(), F.parts(t, l), k, B.Lane{8n, Some{15n}, Game.West{}}, F.work_at(b, z, rest))) : B.Work}:
  {==}

def rolled_west(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{8n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{8n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(F.z_sold(z), Dr.many(F.s_due(F.z_h1(z)))) : Nat}, +fall: T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due(F.z_h1(z)))))) -> Ff.Facts(e, F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), g1, g2, F.Strip{load, low, nap, d}, F.z_h2(z), F.z_n3(z), F.z_n4(z), Con{8n, F.z_done(z)}, sd}, rest):
  (Ff.f_pa(e, z, Con{8n, rest}, facts), (Ff.f_pc(e, z, Con{8n, rest}, facts), (Ff.f_pd(e, z, Con{8n, rest}, facts), (Ff.f_pe(e, z, Con{8n, rest}, facts), (Ff.f_coal(e, z, Con{8n, rest}, facts), (Ff.f_sand(e, z, Con{8n, rest}, facts), (Ff.f_stall(e, z, Con{8n, rest}, facts), (Ff.f_early(e, z, Con{8n, rest}, facts), (half_west(e, z, rest, Dr.rear(d), rest, fall_or(Dr.rear(d), Dr.rear(F.s_due(F.z_h1(z))), fall), A.le_refl(L.count(Con{8n, rest}, 8n)), Ff.f_west(e, z, Con{8n, rest}, facts)), (Ff.f_east(e, z, Con{8n, rest}, facts), ((row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n), top), (Inr{nz}, Inl{lw}))), (Ff.f_le(e, z, Con{8n, rest}, facts), (Su.books_sell(Ff.e_t(e), Ff.e_k0(e), Ff.dids(z), Ff.lefts(z), F.z_sold(z), Nat.add(F.p_made(F.z_a(z)), F.p_made(F.z_c(z))), Nat.add(F.p_made(F.z_d(z)), F.p_made(F.z_e(z))), Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z))), sd, Dr.many(d), Dr.many(F.s_due(F.z_h2(z))), Ff.f_books(e, z, Con{8n, rest}, facts), M.fst(T.Le(Nat.add(F.z_sold(z), Nat.add(Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z))))), Nat.add(sd, Nat.add(Dr.many(d), Dr.many(F.s_due(F.z_h2(z)))))), T.Le(Nat.add(F.z_sold(z), Nat.add(Dr.many(F.s_due(F.z_h2(z))), Dr.many(F.s_due(F.z_h1(z))))), Nat.add(sd, Nat.add(Dr.many(F.s_due(F.z_h2(z))), Dr.many(d)))), same_total(F.z_sold(z), Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z))), sd, Dr.many(d), q))), (Fo.visit8(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), nap, Ff.f_ord(e, z, Con{8n, rest}, facts), nap_awake(nap, nz)), Ff.f_from(e, z, Con{8n, rest}, facts)))))))))))))))

def ends_west(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{8n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{8n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(F.z_sold(z), Dr.many(F.s_due(F.z_h1(z)))) : Nat}, x: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due(F.z_h1(z))))), Dr.Alive(d)), Dr.Held(site_west(set_here(e, z, rest)), 5n, 12n, d, sale(set_here(e, z, rest), sd, g1, g2))>) ->
    Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 8n, sale(set_here(e, z, rest), sd, g1, g2))):
  match x:
    case Inl{y}:
      (+fall, al) = y
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, nap_awake(nap, nz)) : Ff.Holds(e, n, B.requeue(_, B.Belt{load, low, nap}, 8n, sale(set_here(e, z, rest), sd, g1, g2)))
      (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), g1, g2, F.Strip{load, low, nap, d}, F.z_h2(z), F.z_n3(z), F.z_n4(z), Con{8n, F.z_done(z)}, sd}, (rest, ({==}, (gear, (rolled_west(e, n, z, rest, gear, facts, fuel, load, low, nap, d, row, lw, nz, top, sd, g1, g2, q, fall), M.fst(T.Le(Nat.add(Nat.add(Fo.asleep(nap), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(nap), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(nap), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(nap)))), Nat.mul(2n, M.len(rest))), n))), fuel_up(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, Fo.asleep(nap), fuel, Ck.ones_le(Nat.is_eq(nap, 60n)))))))))
    case Inr{y}:
      (jm, (sm, no)) = y
      Empty.absurd(Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 8n, sale(set_here(e, z, rest), sd, g1, g2))), Fm.never_stuck(F.West{}, Ff.e_t(e), Ff.e_l(e), Ff.e_k(e), F.cells(Ff.e_b(e), F.with_sold(sd, F.with_flips(g1, g2, z))), no))

def open_west(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{8n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{8n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +w: B.Work, i: Sold_west(set_here(e, z, rest), Dr.many(d), w), x: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due(F.z_h1(z))))), Dr.Alive(d)), Dr.Held(site_west(set_here(e, z, rest)), 5n, 12n, d, w)>) ->
    Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 8n, w)):
  (+sd, (+g1, (+g2, (+eq, s0)))) = i
  %Equal.sym(B.Work, w, sale(set_here(e, z, rest), sd, g1, g2), eq) : Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 8n, _))
  ends_west(e, n, z, rest, gear, facts, fuel, load, low, nap, d, row, lw, nz, top, sd, g1, g2, s0,
    (%eq : Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due(F.z_h1(z))))), Dr.Alive(d)), Dr.Held(site_west(set_here(e, z, rest)), 5n, 12n, d, _)>
      x))

def split_west(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{8n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{8n, rest}), +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, x: Dr.Left(~Here, ~h => n => w => Sold_west(h, n, w), ~h => site_west(h), set_here(e, z, rest), Ff.e_o(e), Ff.e_v(e), 5n, 12n, A.pred(Dr.rear(F.s_due(F.z_h1(z)))), B.Moved{B.Belt{load, low, nap}, w})) -> Ff.Holds(e, n, B.settle(8n, B.Moved{B.Belt{load, low, nap}, w})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set(8n, load, low, nap, w) : Ff.Holds(e, n, _)
  open_west(e, n, z, rest, gear, facts, fuel, load, low, nap, d, row, lw, nz, top, w, i, x6)

def left_west(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{8n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{8n, rest}), r: B.Moved, x: Dr.Left(~Here, ~h => n => w => Sold_west(h, n, w), ~h => site_west(h), set_here(e, z, rest), Ff.e_o(e), Ff.e_v(e), 5n, 12n, A.pred(Dr.rear(F.s_due(F.z_h1(z)))), r)) -> Ff.Holds(e, n, B.settle(8n, r)):
  match r x:
    case B.Moved{B.Belt{+load, +low, +nap}, +w} y:
      split_west(e, n, z, rest, gear, facts, fuel, load, low, nap, w, y)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(8n, B.Moved{B.Smelt{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(8n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(8n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(8n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(8n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(8n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(8n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(8n, B.Moved{B.Still{}, w})), y)

def up_west(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{8n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{8n, rest}), +no: {Dr.many(F.s_due(F.z_h1(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ff.Facts(e, F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.Strip{M.Empty{}, M.one(), dz, F.s_due(F.z_h1(z))}, F.z_h2(z), F.z_n3(z), F.z_n4(z), Con{8n, F.z_done(z)}, F.z_sold(z)}, rest):
  (Ff.f_pa(e, z, Con{8n, rest}, facts), (Ff.f_pc(e, z, Con{8n, rest}, facts), (Ff.f_pd(e, z, Con{8n, rest}, facts), (Ff.f_pe(e, z, Con{8n, rest}, facts), (Ff.f_coal(e, z, Con{8n, rest}, facts), (Ff.f_sand(e, z, Con{8n, rest}, facts), (Ff.f_stall(e, z, Con{8n, rest}, facts), (Ff.f_early(e, z, Con{8n, rest}, facts), (half_west(e, z, rest, Dr.rear(F.s_due(F.z_h1(z))), rest, Inr{none_rear(F.s_due(F.z_h1(z)), no)}, A.le_refl(L.count(Con{8n, rest}, 8n)), Ff.f_west(e, z, Con{8n, rest}, facts)), (Ff.f_east(e, z, Con{8n, rest}, facts), (((%bare_row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, F.s_due(F.z_h1(z)), F.s_load(F.z_h1(z)), Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h1(z), Ff.f_lw(e, z, Con{8n, rest}, facts)), no) : Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, F.s_due(F.z_h1(z)), _)
    Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h1(z), Ff.f_lw(e, z, Con{8n, rest}, facts))), (Fb.lane_tall(Ff.e_o(e), Ff.e_v(e), F.z_h1(z), Ff.f_lw(e, z, Con{8n, rest}, facts)), (Inl{no}, Inl{{==}}))), (Ff.f_le(e, z, Con{8n, rest}, facts), (Ff.f_books(e, z, Con{8n, rest}, facts), (Fo.visit8(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), dz, Ff.f_ord(e, z, Con{8n, rest}, facts), zz), Ff.f_from(e, z, Con{8n, rest}, facts)))))))))))))))

def nap_west(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{8n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{8n, rest}), +no: {Dr.many(F.s_due(F.z_h1(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ff.Facts(e, F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.Strip{M.Empty{}, M.one(), dz, F.s_due(F.z_h1(z))}, F.z_h2(z), F.z_n3(z), F.z_n4(z), F.z_done(z), F.z_sold(z)}, M.swap(rest)):
  (Ff.f_pa(e, z, Con{8n, rest}, facts), (Ff.f_pc(e, z, Con{8n, rest}, facts), (Ff.f_pd(e, z, Con{8n, rest}, facts), (Ff.f_pe(e, z, Con{8n, rest}, facts), (Ff.f_coal(e, z, Con{8n, rest}, facts), (Ff.f_sand(e, z, Con{8n, rest}, facts), (Ff.f_stall(e, z, Con{8n, rest}, facts), (Ff.f_early(e, z, Con{8n, rest}, facts), (half_west(e, z, rest, Dr.rear(F.s_due(F.z_h1(z))), M.swap(rest), Inr{none_rear(F.s_due(F.z_h1(z)), no)}, (%Equal.sym(Nat, L.count(M.swap(rest), 8n), L.count(rest, 8n), Or.count_swap(rest, 8n)) : T.Le(L.count(Con{8n, rest}, 8n), 1n+_)
    A.le_refl(L.count(Con{8n, rest}, 8n))), Ff.f_west(e, z, Con{8n, rest}, facts)), ((%Equal.sym(Nat, L.count(M.swap(rest), 9n), L.count(rest, 9n), Or.count_swap(rest, 9n)) : Sigma<&2, &2, Nat, +u => Su.Half(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_d(z)), F.p_made(F.z_e(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), Dr.rear(F.s_due(F.z_h2(z))), _)>
    Ff.f_east(e, z, Con{8n, rest}, facts)), (((%bare_row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, F.s_due(F.z_h1(z)), F.s_load(F.z_h1(z)), Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h1(z), Ff.f_lw(e, z, Con{8n, rest}, facts)), no) : Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, F.s_due(F.z_h1(z)), _)
    Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h1(z), Ff.f_lw(e, z, Con{8n, rest}, facts))), (Fb.lane_tall(Ff.e_o(e), Ff.e_v(e), F.z_h1(z), Ff.f_lw(e, z, Con{8n, rest}, facts)), (Inl{no}, Inl{{==}}))), (Ff.f_le(e, z, Con{8n, rest}, facts), (Ff.f_books(e, z, Con{8n, rest}, facts), (Fo.nap8(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), dz, Ff.f_ord(e, z, Con{8n, rest}, facts), zz), Ff.f_from(e, z, Con{8n, rest}, facts)))))))))))))))

def empty_west(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{8n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{8n, rest}), +no: {Dr.many(F.s_due(F.z_h1(z))) == 0n : Nat}, +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Ff.Holds(e, n, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 8n, F.work_at(Ff.e_b(e), z, rest))):
  match b:
    case False{}:
      (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.Strip{M.Empty{}, M.one(), dz, F.s_due(F.z_h1(z))}, F.z_h2(z), F.z_n3(z), F.z_n4(z), Con{8n, F.z_done(z)}, F.z_sold(z)}, (rest, ({==}, (gear, (up_west(e, n, z, rest, gear, facts, fuel, no, dz, zz), M.fst(T.Le(Nat.add(Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(rest))), n))), fuel_up(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, Fo.asleep(dz), fuel, Ck.ones_le(Nat.is_eq(dz, 60n)))))))))
    case True{}:
      (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.Strip{M.Empty{}, M.one(), dz, F.s_due(F.z_h1(z))}, F.z_h2(z), F.z_n3(z), F.z_n4(z), F.z_done(z), F.z_sold(z)}, (M.swap(rest), ({==}, (gear, (nap_west(e, n, z, rest, gear, facts, fuel, no, dz, zz), M.fst(T.Le(Nat.add(Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(M.swap(rest)))), n))), fuel_nap(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, Fo.asleep(dz), M.len(M.swap(rest)), fuel, Fo.swap_len(rest), Ck.ones_le(Nat.is_eq(dz, 60n)))))))))

def bare_west(+e: Ff.Env, +z: F.Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(F.s_nap(F.z_h1(z)), 60n), F.s_nap(F.z_h1(z))), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(F.s_nap(F.z_h1(z)), 60n), F.s_nap(F.z_h1(z)))}, 8n, F.work_at(Ff.e_b(e), z, rest)) == B.settle(8n, B.roll(M.Empty{}, F.s_nap(F.z_h1(z)), 43003360, M.one(), Ff.plan(e), Ff.e_k(e), B.Lane{8n, Some{15n}, Game.West{}}, F.work_at(Ff.e_b(e), z, rest))) : B.Work}:
  {==}

def rolls_west(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{8n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{8n, rest}), x: St.OneOf({Dr.many(F.s_due(F.z_h1(z))) == 0n : Nat}, T.Le(1n, Dr.many(F.s_due(F.z_h1(z)))))) -> Ff.Holds(e, n, B.settle(8n, B.roll(F.s_load(F.z_h1(z)), F.s_nap(F.z_h1(z)), 43003360, M.one(), Ff.plan(e), Ff.e_k(e), B.Lane{8n, Some{15n}, Game.West{}}, F.work_at(Ff.e_b(e), z, rest)))):
  match x:
    case Inl{+no}:
      %Equal.sym(M.Load, F.s_load(F.z_h1(z)), M.Empty{}, bare_row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, F.s_due(F.z_h1(z)), F.s_load(F.z_h1(z)), Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h1(z), Ff.f_lw(e, z, Con{8n, rest}, facts)), no)) : Ff.Holds(e, n, B.settle(8n, B.roll(_, F.s_nap(F.z_h1(z)), 43003360, M.one(), Ff.plan(e), Ff.e_k(e), B.Lane{8n, Some{15n}, Game.West{}}, F.work_at(Ff.e_b(e), z, rest))))
      %bare_west(e, z, rest) : Ff.Holds(e, n, _)
      empty_west(e, n, z, rest, gear, facts, fuel, no, M.doze(Nat.is_lt(F.s_nap(F.z_h1(z)), 60n), F.s_nap(F.z_h1(z))), Nat.is_eq(M.doze(Nat.is_lt(F.s_nap(F.z_h1(z)), 60n), F.s_nap(F.z_h1(z))), 60n), {==})
    case Inr{+some}:
      left_west(e, n, z, rest, gear, facts, fuel, B.roll(F.s_load(F.z_h1(z)), F.s_nap(F.z_h1(z)), 43003360, M.one(), Ff.plan(e), Ff.e_k(e), B.Lane{8n, Some{15n}, Game.West{}}, F.work_at(Ff.e_b(e), z, rest)),
        Dr.roll_is(~Here, ~h => n => w => Sold_west(h, n, w), ~h => site_west(h), ~+h => +n => +w => +i => sold_valves(Dr.many(F.s_due(F.z_h1(h_z(h)))), h, n, w, i), ~+h => +n => +w => +v => +i => l => pass_west(h, n, w, v, i, l), F.s_load(F.z_h1(z)), F.s_due(F.z_h1(z)), Ff.e_o(e), Ff.e_g(e), 43003360, Ff.e_v(e), 5n, 12n, Ff.gear_fast(e, gear), Ff.gear_wide(e, gear), set_here(e, z, rest), F.s_nap(F.z_h1(z)), F.work_at(Ff.e_b(e), z, rest), some,
          Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h1(z), Ff.f_lw(e, z, Con{8n, rest}, facts)), Fb.lane_tall(Ff.e_o(e), Ff.e_v(e), F.z_h1(z), Ff.f_lw(e, z, Con{8n, rest}, facts)), (F.z_sold(z), (F.z_f1(z), (F.z_f2(z), ({==}, {==}))))))

def turn_west(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{8n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{8n, rest})) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest}))):
  %Equal.sym(B.Work, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{8n, rest})), B.settle(8n, B.roll(F.s_load(F.z_h1(z)), F.s_nap(F.z_h1(z)), 43003360, M.one(), Ff.plan(e), Ff.e_k(e), B.Lane{8n, Some{15n}, Game.West{}}, F.work_at(Ff.e_b(e), z, rest))), seen_west(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest)) : Ff.Holds(e, n, _)
  rolls_west(e, n, z, rest, gear, facts, fuel, some_or(Dr.many(F.s_due(F.z_h1(z)))))

# ---- Belt 9 ----

def site_east(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{Ff.plan(h_e(y)), Ff.e_k(h_e(y)), 9n, Some{16n}, Game.East{}, M.Silicon{}}

def Sold_east(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sold(Dr.many(F.s_due(F.z_h2(h_z(h)))), h, n, w)

def landed_east(+h: Here, +n: Nat, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +q: {Nat.add(sd, 1n+n) == Nat.add(F.z_sold(h_z(h)), Dr.many(F.s_due(F.z_h2(h_z(h))))) : Nat}, +v: B.Work,
  x: Fm.Sold(Ff.e_b(h_e(h)), F.with_sold(sd, F.with_flips(g1, g2, h_z(h))), h_rest(h), v)) -> Sold_east(h, n, v):
  (+k1, (+k2, ev)) = x
  (1n+sd, (k1, (k2, (ev, one_sold(sd, n, Nat.add(F.z_sold(h_z(h)), Dr.many(F.s_due(F.z_h2(h_z(h))))), q)))))

def pass_east(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: Sold_east(h, 1n+n, w), l: Dr.Passes(site_east(h), w, v)) -> Sold_east(h, n, v):
  (+sd, (+g1, (+g2, (eq, q)))) = i
  landed_east(h, n, sd, g1, g2, q, v, Fm.sold_lands(F.East{}, Ff.e_t(h_e(h)), Ff.e_l(h_e(h)), Ff.e_b(h_e(h)), F.with_sold(sd, F.with_flips(g1, g2, h_z(h))), h_rest(h), Ff.e_k(h_e(h)), v,
    (%eq : Dr.Passes(site_east(h), _, v)
      l)))

def half_east(+e: Ff.Env, +z: F.Z, +rest: +List<Nat>, +rear1: Nat, +todo1: +List<Nat>, +r: St.OneOf(T.Le(1n+rear1, Dr.rear(F.s_due(F.z_h2(z)))), {rear1 == 0n : Nat}), +ce: T.Le(L.count(Con{9n, rest}, 9n), 1n+L.count(todo1, 9n)), x: Ff.East(e, z, Con{9n, rest})) ->
    Sigma<&2, &2, Nat, +u => Su.Half(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_d(z)), F.p_made(F.z_e(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), rear1, L.count(todo1, 9n))>:
  (+u, x1) = x
  (u, Su.half_belt(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_d(z)), F.p_made(F.z_e(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), Dr.rear(F.s_due(F.z_h2(z))), L.count(Con{9n, rest}, 9n), rear1, L.count(todo1, 9n), x1, r, ce))

def seen_east(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {Or.next(F.parts(t, l), k, F.work_at(b, z, Con{9n, rest})) == B.settle(9n, B.roll(F.s_load(F.z_h2(z)), F.s_nap(F.z_h2(z)), 43003360, M.one(), F.parts(t, l), k, B.Lane{9n, Some{16n}, Game.East{}}, F.work_at(b, z, rest))) : B.Work}:
  {==}

def rolled_east(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{9n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{9n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(F.z_sold(z), Dr.many(F.s_due(F.z_h2(z)))) : Nat}, +fall: T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due(F.z_h2(z)))))) -> Ff.Facts(e, F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), g1, g2, F.z_h1(z), F.Strip{load, low, nap, d}, F.z_n3(z), F.z_n4(z), Con{9n, F.z_done(z)}, sd}, rest):
  (Ff.f_pa(e, z, Con{9n, rest}, facts), (Ff.f_pc(e, z, Con{9n, rest}, facts), (Ff.f_pd(e, z, Con{9n, rest}, facts), (Ff.f_pe(e, z, Con{9n, rest}, facts), (Ff.f_coal(e, z, Con{9n, rest}, facts), (Ff.f_sand(e, z, Con{9n, rest}, facts), (Ff.f_stall(e, z, Con{9n, rest}, facts), (Ff.f_early(e, z, Con{9n, rest}, facts), (Ff.f_west(e, z, Con{9n, rest}, facts), (half_east(e, z, rest, Dr.rear(d), rest, fall_or(Dr.rear(d), Dr.rear(F.s_due(F.z_h2(z))), fall), A.le_refl(L.count(Con{9n, rest}, 9n)), Ff.f_east(e, z, Con{9n, rest}, facts)), (Ff.f_lw(e, z, Con{9n, rest}, facts), ((row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n), top), (Inr{nz}, Inl{lw}))), (Su.books_sell(Ff.e_t(e), Ff.e_k0(e), Ff.dids(z), Ff.lefts(z), F.z_sold(z), Nat.add(F.p_made(F.z_a(z)), F.p_made(F.z_c(z))), Nat.add(F.p_made(F.z_d(z)), F.p_made(F.z_e(z))), Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z))), sd, Dr.many(F.s_due(F.z_h1(z))), Dr.many(d), Ff.f_books(e, z, Con{9n, rest}, facts), M.snd(T.Le(Nat.add(F.z_sold(z), Nat.add(Dr.many(F.s_due(F.z_h2(z))), Dr.many(F.s_due(F.z_h1(z))))), Nat.add(sd, Nat.add(Dr.many(d), Dr.many(F.s_due(F.z_h1(z)))))), T.Le(Nat.add(F.z_sold(z), Nat.add(Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z))))), Nat.add(sd, Nat.add(Dr.many(F.s_due(F.z_h1(z))), Dr.many(d)))), same_total(F.z_sold(z), Dr.many(F.s_due(F.z_h2(z))), Dr.many(F.s_due(F.z_h1(z))), sd, Dr.many(d), q))), (Fo.visit9(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), nap, Ff.f_ord(e, z, Con{9n, rest}, facts), nap_awake(nap, nz)), Ff.f_from(e, z, Con{9n, rest}, facts)))))))))))))))

def ends_east(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{9n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{9n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(F.z_sold(z), Dr.many(F.s_due(F.z_h2(z)))) : Nat}, x: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due(F.z_h2(z))))), Dr.Alive(d)), Dr.Held(site_east(set_here(e, z, rest)), 5n, 12n, d, sale(set_here(e, z, rest), sd, g1, g2))>) ->
    Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 9n, sale(set_here(e, z, rest), sd, g1, g2))):
  match x:
    case Inl{y}:
      (+fall, al) = y
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, nap_awake(nap, nz)) : Ff.Holds(e, n, B.requeue(_, B.Belt{load, low, nap}, 9n, sale(set_here(e, z, rest), sd, g1, g2)))
      (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), g1, g2, F.z_h1(z), F.Strip{load, low, nap, d}, F.z_n3(z), F.z_n4(z), Con{9n, F.z_done(z)}, sd}, (rest, ({==}, (gear, (rolled_east(e, n, z, rest, gear, facts, fuel, load, low, nap, d, row, lw, nz, top, sd, g1, g2, q, fall), M.fst(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(nap), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(nap), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(nap)))), Nat.mul(2n, M.len(rest))), n)), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(nap), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(nap), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(nap), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(nap)))), Nat.mul(2n, M.len(rest))), n))), fuel_up(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, Fo.asleep(nap), fuel, Ck.ones_le(Nat.is_eq(nap, 60n))))))))))
    case Inr{y}:
      (jm, (sm, no)) = y
      Empty.absurd(Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 9n, sale(set_here(e, z, rest), sd, g1, g2))), Fm.never_stuck(F.East{}, Ff.e_t(e), Ff.e_l(e), Ff.e_k(e), F.cells(Ff.e_b(e), F.with_sold(sd, F.with_flips(g1, g2, z))), no))

def open_east(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{9n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{9n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +w: B.Work, i: Sold_east(set_here(e, z, rest), Dr.many(d), w), x: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due(F.z_h2(z))))), Dr.Alive(d)), Dr.Held(site_east(set_here(e, z, rest)), 5n, 12n, d, w)>) ->
    Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 9n, w)):
  (+sd, (+g1, (+g2, (+eq, s0)))) = i
  %Equal.sym(B.Work, w, sale(set_here(e, z, rest), sd, g1, g2), eq) : Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 9n, _))
  ends_east(e, n, z, rest, gear, facts, fuel, load, low, nap, d, row, lw, nz, top, sd, g1, g2, s0,
    (%eq : Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due(F.z_h2(z))))), Dr.Alive(d)), Dr.Held(site_east(set_here(e, z, rest)), 5n, 12n, d, _)>
      x))

def split_east(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{9n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{9n, rest}), +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, x: Dr.Left(~Here, ~h => n => w => Sold_east(h, n, w), ~h => site_east(h), set_here(e, z, rest), Ff.e_o(e), Ff.e_v(e), 5n, 12n, A.pred(Dr.rear(F.s_due(F.z_h2(z)))), B.Moved{B.Belt{load, low, nap}, w})) -> Ff.Holds(e, n, B.settle(9n, B.Moved{B.Belt{load, low, nap}, w})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set(9n, load, low, nap, w) : Ff.Holds(e, n, _)
  open_east(e, n, z, rest, gear, facts, fuel, load, low, nap, d, row, lw, nz, top, w, i, x6)

def left_east(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{9n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{9n, rest}), r: B.Moved, x: Dr.Left(~Here, ~h => n => w => Sold_east(h, n, w), ~h => site_east(h), set_here(e, z, rest), Ff.e_o(e), Ff.e_v(e), 5n, 12n, A.pred(Dr.rear(F.s_due(F.z_h2(z)))), r)) -> Ff.Holds(e, n, B.settle(9n, r)):
  match r x:
    case B.Moved{B.Belt{+load, +low, +nap}, +w} y:
      split_east(e, n, z, rest, gear, facts, fuel, load, low, nap, w, y)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(9n, B.Moved{B.Smelt{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(9n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(9n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(9n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(9n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(9n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(9n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Ff.Holds(e, n, B.settle(9n, B.Moved{B.Still{}, w})), y)

def up_east(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{9n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{9n, rest}), +no: {Dr.many(F.s_due(F.z_h2(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ff.Facts(e, F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.Strip{M.Empty{}, M.one(), dz, F.s_due(F.z_h2(z))}, F.z_n3(z), F.z_n4(z), Con{9n, F.z_done(z)}, F.z_sold(z)}, rest):
  (Ff.f_pa(e, z, Con{9n, rest}, facts), (Ff.f_pc(e, z, Con{9n, rest}, facts), (Ff.f_pd(e, z, Con{9n, rest}, facts), (Ff.f_pe(e, z, Con{9n, rest}, facts), (Ff.f_coal(e, z, Con{9n, rest}, facts), (Ff.f_sand(e, z, Con{9n, rest}, facts), (Ff.f_stall(e, z, Con{9n, rest}, facts), (Ff.f_early(e, z, Con{9n, rest}, facts), (Ff.f_west(e, z, Con{9n, rest}, facts), (half_east(e, z, rest, Dr.rear(F.s_due(F.z_h2(z))), rest, Inr{none_rear(F.s_due(F.z_h2(z)), no)}, A.le_refl(L.count(Con{9n, rest}, 9n)), Ff.f_east(e, z, Con{9n, rest}, facts)), (Ff.f_lw(e, z, Con{9n, rest}, facts), (((%bare_row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, F.s_due(F.z_h2(z)), F.s_load(F.z_h2(z)), Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h2(z), Ff.f_le(e, z, Con{9n, rest}, facts)), no) : Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, F.s_due(F.z_h2(z)), _)
    Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h2(z), Ff.f_le(e, z, Con{9n, rest}, facts))), (Fb.lane_tall(Ff.e_o(e), Ff.e_v(e), F.z_h2(z), Ff.f_le(e, z, Con{9n, rest}, facts)), (Inl{no}, Inl{{==}}))), (Ff.f_books(e, z, Con{9n, rest}, facts), (Fo.visit9(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), dz, Ff.f_ord(e, z, Con{9n, rest}, facts), zz), Ff.f_from(e, z, Con{9n, rest}, facts)))))))))))))))

def nap_east(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{9n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{9n, rest}), +no: {Dr.many(F.s_due(F.z_h2(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ff.Facts(e, F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.Strip{M.Empty{}, M.one(), dz, F.s_due(F.z_h2(z))}, F.z_n3(z), F.z_n4(z), F.z_done(z), F.z_sold(z)}, M.swap(rest)):
  (Ff.f_pa(e, z, Con{9n, rest}, facts), (Ff.f_pc(e, z, Con{9n, rest}, facts), (Ff.f_pd(e, z, Con{9n, rest}, facts), (Ff.f_pe(e, z, Con{9n, rest}, facts), (Ff.f_coal(e, z, Con{9n, rest}, facts), (Ff.f_sand(e, z, Con{9n, rest}, facts), (Ff.f_stall(e, z, Con{9n, rest}, facts), (Ff.f_early(e, z, Con{9n, rest}, facts), ((%Equal.sym(Nat, L.count(M.swap(rest), 8n), L.count(rest, 8n), Or.count_swap(rest, 8n)) : Sigma<&2, &2, Nat, +u => Su.Half(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_a(z)), F.p_made(F.z_c(z)), F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), Dr.rear(F.s_due(F.z_h1(z))), _)>
    Ff.f_west(e, z, Con{9n, rest}, facts)), (half_east(e, z, rest, Dr.rear(F.s_due(F.z_h2(z))), M.swap(rest), Inr{none_rear(F.s_due(F.z_h2(z)), no)}, (%Equal.sym(Nat, L.count(M.swap(rest), 9n), L.count(rest, 9n), Or.count_swap(rest, 9n)) : T.Le(L.count(Con{9n, rest}, 9n), 1n+_)
    A.le_refl(L.count(Con{9n, rest}, 9n))), Ff.f_east(e, z, Con{9n, rest}, facts)), (Ff.f_lw(e, z, Con{9n, rest}, facts), (((%bare_row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, F.s_due(F.z_h2(z)), F.s_load(F.z_h2(z)), Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h2(z), Ff.f_le(e, z, Con{9n, rest}, facts)), no) : Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, F.s_due(F.z_h2(z)), _)
    Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h2(z), Ff.f_le(e, z, Con{9n, rest}, facts))), (Fb.lane_tall(Ff.e_o(e), Ff.e_v(e), F.z_h2(z), Ff.f_le(e, z, Con{9n, rest}, facts)), (Inl{no}, Inl{{==}}))), (Ff.f_books(e, z, Con{9n, rest}, facts), (Fo.nap9(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), dz, Ff.f_ord(e, z, Con{9n, rest}, facts), zz), Ff.f_from(e, z, Con{9n, rest}, facts)))))))))))))))

def empty_east(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{9n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{9n, rest}), +no: {Dr.many(F.s_due(F.z_h2(z))) == 0n : Nat}, +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Ff.Holds(e, n, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 9n, F.work_at(Ff.e_b(e), z, rest))):
  match b:
    case False{}:
      (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.Strip{M.Empty{}, M.one(), dz, F.s_due(F.z_h2(z))}, F.z_n3(z), F.z_n4(z), Con{9n, F.z_done(z)}, F.z_sold(z)}, (rest, ({==}, (gear, (up_east(e, n, z, rest, gear, facts, fuel, no, dz, zz), M.fst(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(rest))), n)), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(rest))), n))), fuel_up(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, Fo.asleep(dz), fuel, Ck.ones_le(Nat.is_eq(dz, 60n))))))))))
    case True{}:
      (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.Strip{M.Empty{}, M.one(), dz, F.s_due(F.z_h2(z))}, F.z_n3(z), F.z_n4(z), F.z_done(z), F.z_sold(z)}, (M.swap(rest), ({==}, (gear, (nap_east(e, n, z, rest, gear, facts, fuel, no, dz, zz), M.fst(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(M.swap(rest)))), n)), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(M.swap(rest)))), n))), fuel_nap(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, Fo.asleep(dz), M.len(M.swap(rest)), fuel, Fo.swap_len(rest), Ck.ones_le(Nat.is_eq(dz, 60n))))))))))

def bare_east(+e: Ff.Env, +z: F.Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(F.s_nap(F.z_h2(z)), 60n), F.s_nap(F.z_h2(z))), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(F.s_nap(F.z_h2(z)), 60n), F.s_nap(F.z_h2(z)))}, 9n, F.work_at(Ff.e_b(e), z, rest)) == B.settle(9n, B.roll(M.Empty{}, F.s_nap(F.z_h2(z)), 43003360, M.one(), Ff.plan(e), Ff.e_k(e), B.Lane{9n, Some{16n}, Game.East{}}, F.work_at(Ff.e_b(e), z, rest))) : B.Work}:
  {==}

def rolls_east(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{9n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{9n, rest}), x: St.OneOf({Dr.many(F.s_due(F.z_h2(z))) == 0n : Nat}, T.Le(1n, Dr.many(F.s_due(F.z_h2(z)))))) -> Ff.Holds(e, n, B.settle(9n, B.roll(F.s_load(F.z_h2(z)), F.s_nap(F.z_h2(z)), 43003360, M.one(), Ff.plan(e), Ff.e_k(e), B.Lane{9n, Some{16n}, Game.East{}}, F.work_at(Ff.e_b(e), z, rest)))):
  match x:
    case Inl{+no}:
      %Equal.sym(M.Load, F.s_load(F.z_h2(z)), M.Empty{}, bare_row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{}, F.s_due(F.z_h2(z)), F.s_load(F.z_h2(z)), Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h2(z), Ff.f_le(e, z, Con{9n, rest}, facts)), no)) : Ff.Holds(e, n, B.settle(9n, B.roll(_, F.s_nap(F.z_h2(z)), 43003360, M.one(), Ff.plan(e), Ff.e_k(e), B.Lane{9n, Some{16n}, Game.East{}}, F.work_at(Ff.e_b(e), z, rest))))
      %bare_east(e, z, rest) : Ff.Holds(e, n, _)
      empty_east(e, n, z, rest, gear, facts, fuel, no, M.doze(Nat.is_lt(F.s_nap(F.z_h2(z)), 60n), F.s_nap(F.z_h2(z))), Nat.is_eq(M.doze(Nat.is_lt(F.s_nap(F.z_h2(z)), 60n), F.s_nap(F.z_h2(z))), 60n), {==})
    case Inr{+some}:
      left_east(e, n, z, rest, gear, facts, fuel, B.roll(F.s_load(F.z_h2(z)), F.s_nap(F.z_h2(z)), 43003360, M.one(), Ff.plan(e), Ff.e_k(e), B.Lane{9n, Some{16n}, Game.East{}}, F.work_at(Ff.e_b(e), z, rest)),
        Dr.roll_is(~Here, ~h => n => w => Sold_east(h, n, w), ~h => site_east(h), ~+h => +n => +w => +i => sold_valves(Dr.many(F.s_due(F.z_h2(h_z(h)))), h, n, w, i), ~+h => +n => +w => +v => +i => l => pass_east(h, n, w, v, i, l), F.s_load(F.z_h2(z)), F.s_due(F.z_h2(z)), Ff.e_o(e), Ff.e_g(e), 43003360, Ff.e_v(e), 5n, 12n, Ff.gear_fast(e, gear), Ff.gear_wide(e, gear), set_here(e, z, rest), F.s_nap(F.z_h2(z)), F.work_at(Ff.e_b(e), z, rest), some,
          Fb.lane_row(Ff.e_o(e), Ff.e_v(e), F.z_h2(z), Ff.f_le(e, z, Con{9n, rest}, facts)), Fb.lane_tall(Ff.e_o(e), Ff.e_v(e), F.z_h2(z), Ff.f_le(e, z, Con{9n, rest}, facts)), (F.z_sold(z), (F.z_f1(z), (F.z_f2(z), ({==}, {==}))))))

def turn_east(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{9n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{9n, rest})) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest}))):
  %Equal.sym(B.Work, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{9n, rest})), B.settle(9n, B.roll(F.s_load(F.z_h2(z)), F.s_nap(F.z_h2(z)), 43003360, M.one(), Ff.plan(e), Ff.e_k(e), B.Lane{9n, Some{16n}, Game.East{}}, F.work_at(Ff.e_b(e), z, rest))), seen_east(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest)) : Ff.Holds(e, n, _)
  rolls_east(e, n, z, rest, gear, facts, fuel, some_or(Dr.many(F.s_due(F.z_h2(z)))))

# ---- The empty conveyor 13 ----

def seen_13(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {Or.next(F.parts(t, l), k, F.work_at(b, z, Con{13n, rest})) == B.requeue(Nat.is_eq(M.doze(Nat.is_lt(F.z_n3(z), 60n), F.z_n3(z)), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(F.z_n3(z), 60n), F.z_n3(z))}, 13n, F.work_at(b, z, rest)) : B.Work}:
  {==}

def up_13(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{13n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{13n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ff.Facts(e, F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), dz, F.z_n4(z), Con{13n, F.z_done(z)}, F.z_sold(z)}, rest):
  (Ff.f_pa(e, z, Con{13n, rest}, facts), (Ff.f_pc(e, z, Con{13n, rest}, facts), (Ff.f_pd(e, z, Con{13n, rest}, facts), (Ff.f_pe(e, z, Con{13n, rest}, facts), (Ff.f_coal(e, z, Con{13n, rest}, facts), (Ff.f_sand(e, z, Con{13n, rest}, facts), (Ff.f_stall(e, z, Con{13n, rest}, facts), (Ff.f_early(e, z, Con{13n, rest}, facts), (Ff.f_west(e, z, Con{13n, rest}, facts), (Ff.f_east(e, z, Con{13n, rest}, facts), (Ff.f_lw(e, z, Con{13n, rest}, facts), (Ff.f_le(e, z, Con{13n, rest}, facts), (Ff.f_books(e, z, Con{13n, rest}, facts), (Fo.visit13(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), dz, Ff.f_ord(e, z, Con{13n, rest}, facts), zz), Ff.f_from(e, z, Con{13n, rest}, facts)))))))))))))))

def nap_13(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{13n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{13n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ff.Facts(e, F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), dz, F.z_n4(z), F.z_done(z), F.z_sold(z)}, M.swap(rest)):
  (Ff.f_pa(e, z, Con{13n, rest}, facts), (Ff.f_pc(e, z, Con{13n, rest}, facts), (Ff.f_pd(e, z, Con{13n, rest}, facts), (Ff.f_pe(e, z, Con{13n, rest}, facts), (Ff.f_coal(e, z, Con{13n, rest}, facts), (Ff.f_sand(e, z, Con{13n, rest}, facts), (Ff.f_stall(e, z, Con{13n, rest}, facts), (Ff.f_early(e, z, Con{13n, rest}, facts), ((%Equal.sym(Nat, L.count(M.swap(rest), 8n), L.count(rest, 8n), Or.count_swap(rest, 8n)) : Sigma<&2, &2, Nat, +u => Su.Half(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_a(z)), F.p_made(F.z_c(z)), F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), Dr.rear(F.s_due(F.z_h1(z))), _)>
    Ff.f_west(e, z, Con{13n, rest}, facts)), ((%Equal.sym(Nat, L.count(M.swap(rest), 9n), L.count(rest, 9n), Or.count_swap(rest, 9n)) : Sigma<&2, &2, Nat, +u => Su.Half(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_d(z)), F.p_made(F.z_e(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), Dr.rear(F.s_due(F.z_h2(z))), _)>
    Ff.f_east(e, z, Con{13n, rest}, facts)), (Ff.f_lw(e, z, Con{13n, rest}, facts), (Ff.f_le(e, z, Con{13n, rest}, facts), (Ff.f_books(e, z, Con{13n, rest}, facts), (Fo.nap13(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), dz, Ff.f_ord(e, z, Con{13n, rest}, facts), zz), Ff.f_from(e, z, Con{13n, rest}, facts)))))))))))))))

def empty_13(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{13n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{13n, rest}), +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Ff.Holds(e, n, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 13n, F.work_at(Ff.e_b(e), z, rest))):
  match b:
    case False{}:
      (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), dz, F.z_n4(z), Con{13n, F.z_done(z)}, F.z_sold(z)}, (rest, ({==}, (gear, (up_13(e, n, z, rest, gear, facts, fuel, dz, zz), M.fst(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(rest))), n), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(rest))), n)), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(rest))), n))), fuel_up(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, Fo.asleep(dz), fuel, Ck.ones_le(Nat.is_eq(dz, 60n)))))))))))
    case True{}:
      (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), dz, F.z_n4(z), F.z_done(z), F.z_sold(z)}, (M.swap(rest), ({==}, (gear, (nap_13(e, n, z, rest, gear, facts, fuel, dz, zz), M.fst(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(M.swap(rest)))), n)), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(M.swap(rest)))), n))), fuel_nap(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, Fo.asleep(dz), M.len(M.swap(rest)), fuel, Fo.swap_len(rest), Ck.ones_le(Nat.is_eq(dz, 60n)))))))))))

def turn_13(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{13n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{13n, rest})) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{13n, rest}))):
  %Equal.sym(B.Work, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{13n, rest})), B.requeue(Nat.is_eq(M.doze(Nat.is_lt(F.z_n3(z), 60n), F.z_n3(z)), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(F.z_n3(z), 60n), F.z_n3(z))}, 13n, F.work_at(Ff.e_b(e), z, rest)), seen_13(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest)) : Ff.Holds(e, n, _)
  empty_13(e, n, z, rest, gear, facts, fuel, M.doze(Nat.is_lt(F.z_n3(z), 60n), F.z_n3(z)), Nat.is_eq(M.doze(Nat.is_lt(F.z_n3(z), 60n), F.z_n3(z)), 60n), {==})

# ---- The empty conveyor 14 ----

def seen_14(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {Or.next(F.parts(t, l), k, F.work_at(b, z, Con{14n, rest})) == B.requeue(Nat.is_eq(M.doze(Nat.is_lt(F.z_n4(z), 60n), F.z_n4(z)), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(F.z_n4(z), 60n), F.z_n4(z))}, 14n, F.work_at(b, z, rest)) : B.Work}:
  {==}

def up_14(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{14n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{14n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ff.Facts(e, F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), F.z_n3(z), dz, Con{14n, F.z_done(z)}, F.z_sold(z)}, rest):
  (Ff.f_pa(e, z, Con{14n, rest}, facts), (Ff.f_pc(e, z, Con{14n, rest}, facts), (Ff.f_pd(e, z, Con{14n, rest}, facts), (Ff.f_pe(e, z, Con{14n, rest}, facts), (Ff.f_coal(e, z, Con{14n, rest}, facts), (Ff.f_sand(e, z, Con{14n, rest}, facts), (Ff.f_stall(e, z, Con{14n, rest}, facts), (Ff.f_early(e, z, Con{14n, rest}, facts), (Ff.f_west(e, z, Con{14n, rest}, facts), (Ff.f_east(e, z, Con{14n, rest}, facts), (Ff.f_lw(e, z, Con{14n, rest}, facts), (Ff.f_le(e, z, Con{14n, rest}, facts), (Ff.f_books(e, z, Con{14n, rest}, facts), (Fo.visit14(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), dz, Ff.f_ord(e, z, Con{14n, rest}, facts), zz), Ff.f_from(e, z, Con{14n, rest}, facts)))))))))))))))

def nap_14(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{14n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{14n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ff.Facts(e, F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), F.z_n3(z), dz, F.z_done(z), F.z_sold(z)}, M.swap(rest)):
  (Ff.f_pa(e, z, Con{14n, rest}, facts), (Ff.f_pc(e, z, Con{14n, rest}, facts), (Ff.f_pd(e, z, Con{14n, rest}, facts), (Ff.f_pe(e, z, Con{14n, rest}, facts), (Ff.f_coal(e, z, Con{14n, rest}, facts), (Ff.f_sand(e, z, Con{14n, rest}, facts), (Ff.f_stall(e, z, Con{14n, rest}, facts), (Ff.f_early(e, z, Con{14n, rest}, facts), ((%Equal.sym(Nat, L.count(M.swap(rest), 8n), L.count(rest, 8n), Or.count_swap(rest, 8n)) : Sigma<&2, &2, Nat, +u => Su.Half(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_a(z)), F.p_made(F.z_c(z)), F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), Dr.rear(F.s_due(F.z_h1(z))), _)>
    Ff.f_west(e, z, Con{14n, rest}, facts)), ((%Equal.sym(Nat, L.count(M.swap(rest), 9n), L.count(rest, 9n), Or.count_swap(rest, 9n)) : Sigma<&2, &2, Nat, +u => Su.Half(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_d(z)), F.p_made(F.z_e(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), Dr.rear(F.s_due(F.z_h2(z))), _)>
    Ff.f_east(e, z, Con{14n, rest}, facts)), (Ff.f_lw(e, z, Con{14n, rest}, facts), (Ff.f_le(e, z, Con{14n, rest}, facts), (Ff.f_books(e, z, Con{14n, rest}, facts), (Fo.nap14(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), dz, Ff.f_ord(e, z, Con{14n, rest}, facts), zz), Ff.f_from(e, z, Con{14n, rest}, facts)))))))))))))))

def empty_14(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{14n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{14n, rest}), +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Ff.Holds(e, n, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 14n, F.work_at(Ff.e_b(e), z, rest))):
  match b:
    case False{}:
      (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), F.z_n3(z), dz, Con{14n, F.z_done(z)}, F.z_sold(z)}, (rest, ({==}, (gear, (up_14(e, n, z, rest, gear, facts, fuel, dz, zz), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(rest))), n), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(rest))), n)), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(rest))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(rest))), n))), fuel_up(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, Fo.asleep(dz), fuel, Ck.ones_le(Nat.is_eq(dz, 60n)))))))))))
    case True{}:
      (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), F.z_n3(z), dz, F.z_done(z), F.z_sold(z)}, (M.swap(rest), ({==}, (gear, (nap_14(e, n, z, rest, gear, facts, fuel, dz, zz), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(M.swap(rest)))), n)), M.snd(T.Le(Nat.add(Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(dz), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), M.Both(T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(dz), Fo.asleep(F.z_n4(z))))), Nat.mul(2n, M.len(M.swap(rest)))), n), T.Le(Nat.add(Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(dz)))), Nat.mul(2n, M.len(M.swap(rest)))), n))), fuel_nap(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, Fo.asleep(dz), M.len(M.swap(rest)), fuel, Fo.swap_len(rest), Ck.ones_le(Nat.is_eq(dz, 60n)))))))))))

def turn_14(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{14n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{14n, rest})) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{14n, rest}))):
  %Equal.sym(B.Work, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{14n, rest})), B.requeue(Nat.is_eq(M.doze(Nat.is_lt(F.z_n4(z), 60n), F.z_n4(z)), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(F.z_n4(z), 60n), F.z_n4(z))}, 14n, F.work_at(Ff.e_b(e), z, rest)), seen_14(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest)) : Ff.Holds(e, n, _)
  empty_14(e, n, z, rest, gear, facts, fuel, M.doze(Nat.is_lt(F.z_n4(z), 60n), F.z_n4(z)), Nat.is_eq(M.doze(Nat.is_lt(F.z_n4(z), 60n), F.z_n4(z)), 60n), {==})

def turn_15(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{15n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{15n, rest})) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{15n, rest}))):
  (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), F.z_n3(z), F.z_n4(z), Con{15n, F.z_done(z)}, F.z_sold(z)}, (rest, ({==}, (gear, ((Ff.f_pa(e, z, Con{15n, rest}, facts), (Ff.f_pc(e, z, Con{15n, rest}, facts), (Ff.f_pd(e, z, Con{15n, rest}, facts), (Ff.f_pe(e, z, Con{15n, rest}, facts), (Ff.f_coal(e, z, Con{15n, rest}, facts), (Ff.f_sand(e, z, Con{15n, rest}, facts), (Ff.f_stall(e, z, Con{15n, rest}, facts), (Ff.f_early(e, z, Con{15n, rest}, facts), (Ff.f_west(e, z, Con{15n, rest}, facts), (Ff.f_east(e, z, Con{15n, rest}, facts), (Ff.f_lw(e, z, Con{15n, rest}, facts), (Ff.f_le(e, z, Con{15n, rest}, facts), (Ff.f_books(e, z, Con{15n, rest}, facts), (Fo.visit15(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(e, z, Con{15n, rest}, facts)), Ff.f_from(e, z, Con{15n, rest}, facts))))))))))))))), Ck.fuel_same(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, fuel))))))

def turn_16(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{16n, rest}), +fuel: Ff.Fuel(1n+n, z, Con{16n, rest})) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{16n, rest}))):
  (F.Z{F.z_a(z), F.z_c(z), F.z_d(z), F.z_e(z), F.z_p(z), F.z_q(z), F.z_x(z), F.z_y(z), F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), F.z_n3(z), F.z_n4(z), Con{16n, F.z_done(z)}, F.z_sold(z)}, (rest, ({==}, (gear, ((Ff.f_pa(e, z, Con{16n, rest}, facts), (Ff.f_pc(e, z, Con{16n, rest}, facts), (Ff.f_pd(e, z, Con{16n, rest}, facts), (Ff.f_pe(e, z, Con{16n, rest}, facts), (Ff.f_coal(e, z, Con{16n, rest}, facts), (Ff.f_sand(e, z, Con{16n, rest}, facts), (Ff.f_stall(e, z, Con{16n, rest}, facts), (Ff.f_early(e, z, Con{16n, rest}, facts), (Ff.f_west(e, z, Con{16n, rest}, facts), (Ff.f_east(e, z, Con{16n, rest}, facts), (Ff.f_lw(e, z, Con{16n, rest}, facts), (Ff.f_le(e, z, Con{16n, rest}, facts), (Ff.f_books(e, z, Con{16n, rest}, facts), (Fo.visit16(rest, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(e, z, Con{16n, rest}, facts)), Ff.f_from(e, z, Con{16n, rest}, facts))))))))))))))), Ck.fuel_same(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(rest), n, fuel))))))

