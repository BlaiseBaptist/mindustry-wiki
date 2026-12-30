import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Every.bend as E
import ./Finite.bend as F
import ./FourAny.bend as Four
import ./Home.bend as H
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./RuleHome.bend as RH
import ./Supply.bend as Supply
import ./Table.bend as Tb
import ./Timing.bend as T
import ./Yield.bend as Y

# One function from a request to its answer under the official law (Rule.works).
#
# RuleHome.best_of_all needs one working answer to start from. A request that
# asks for more than its coal or sand allow, or for nothing, is served by no
# design at all (nothing_unfit, nothing_idle). For every other request enough
# copies of one print do it, whatever that print is, once it keeps up at some
# rate (AnyUp.AnyUp): works_any. FourAny.four_any proves that of the 4x2. So an
# answer always exists or never can, and no bound on the size of a working design
# is needed.
#
# generate(q) is the answer and generate_right(q) its theorem; neither has an
# open argument. The search inside is far too slow to run.

# ---- Requests that no design serves ----

def Never(+q: R.Request) -> Type:
  @e:B.Design -> @m:Nat -> Rule.works(q, e, m) -> Empty

def idle_go(+q: R.Request, +e: B.Design, +m: Nat, +none: M.Yes(Nat.is_eq(R.num(T.wanted_of(q)), 0n)), w: Rule.works(q, e, m)) -> Empty:
  (+ok, k) = w
  H.idle_legal(q, e, m, none, ok)

def nothing_idle(+q: R.Request, +none: M.Yes(Nat.is_eq(R.num(T.wanted_of(q)), 0n))) -> Never(q):
  +e => +m => w => idle_go(q, e, m, none, w)

# (a * b) * n = a * (n * b)
def turn(+a: Nat, +n: Nat, +b: Nat) -> {Nat.mul(a, Nat.mul(n, b)) == Nat.mul(Nat.mul(a, b), n) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.mul(a, b), n), Nat.mul(a, Nat.mul(b, n)), A.mul_assoc(a, b, n)) : {Nat.mul(a, Nat.mul(n, b)) == _ : Nat}
  Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(n, b), Nat.mul(b, n), A.mul_comm(n, b))

# w / n <= c / n gives w <= c.
def unshare(w: R.Rate, c: R.Rate, +k: Nat, +h: R.Le(M.share(w, k), M.share(c, k))) -> R.Le(w, c):
  match w c:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      +n = {1n+k : Nat}
      +x = {Nat.mul(a, 1n+q) : Nat}
      +y = {Nat.mul(b, 1n+p) : Nat}
      R.le_mul_cancel(x, y, k,
        (%turn(a, n, 1n+q) : R.NatLe(_, Nat.mul(y, n)); %turn(b, n, 1n+p) : R.NatLe(Nat.mul(a, Nat.mul(n, 1n+q)), _); h))

# What a legal design draws fits its budgets.
def legal_fits(q: R.Request, d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, H.share_of(q, n)))) -> Supply.Fits(q):
  match q d:
    case R.Request{+w, +cb, +sb} B.Design{B.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +j = {Nat.sub(n, 1n) : Nat}
      +w1 = {M.share(w, j) : R.Rate}
      +c1 = {M.share(cb, j) : R.Rate}
      +s1 = {M.share(sb, j) : R.Rate}
      +q1 = {R.Request{w1, c1, s1} : R.Request}
      +d0 = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
      +tc = {P.total(ins, M.Coal{}) : R.Rate}
      +tn = {P.total(ins, M.Sand{}) : R.Rate}
      +ec = {L.enough(ins, M.Coal{}, w1) : Bool}
      +es = {L.enough(ins, M.Sand{}, R.scale(2n, w1)) : Bool}
      +two = {M.right(B.legal(d0, q1), ec && es, ok) : M.Yes(ec && es)}
      +po = {M.right(B.placed(d0), B.ports_ok(d0, q1), M.left(B.legal(d0, q1), ec && es, ok)) : M.Yes(B.ports_ok(d0, q1))}
      (unshare(w, cb, j, R.trans(w1, tc, c1, M.left(R.is_le(w1, tc), B.minimal(B.inlets_of(ins, M.Coal{}), w1) && Nat.is_le(L.slack(ins, M.Coal{}), 1n), M.left(ec, es, two)),
          E.port_five(ts, ins, outs, grid, c1, s1, w1, lw, lh, po))),
        unshare(R.scale(2n, w), sb, j, (%Tb.twice_share(w, j) : R.Le(_, s1);
          R.trans(R.scale(2n, w1), tn, s1, M.left(R.is_le(R.scale(2n, w1), tn), B.minimal(B.inlets_of(ins, M.Sand{}), R.scale(2n, w1)) && Nat.is_le(L.slack(ins, M.Sand{}), 1n), M.right(ec, es, two)),
            E.port_six(ts, ins, outs, grid, c1, s1, w1, lw, lh, po)))))

def unfit_go(+q: R.Request, +e: B.Design, +m: Nat, no: Supply.Fits(q) -> Empty, w: Rule.works(q, e, m)) -> Empty:
  (+ok, k) = w
  no(legal_fits(q, e, m, ok))

def nothing_unfit(+q: R.Request, no: Supply.Fits(q) -> Empty) -> Never(q):
  +e => +m => w => unfit_go(q, e, m, no, w)

# ---- From one copy to n ----

# 60 (n b) (1 g) = 60 b (n g)
def copies_eq(+n: Nat, +b: Nat, +g: Nat) -> {Nat.mul(Nat.mul(60n, Nat.mul(n, b)), Nat.mul(1n, g)) == Nat.mul(Nat.mul(60n, b), Nat.mul(n, g)) : Nat}:
  +k = {60n : Nat}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.add_zero(g)) : {Nat.mul(Nat.mul(k, Nat.mul(n, b)), _) == Nat.mul(Nat.mul(k, b), Nat.mul(n, g)) : Nat}
  %Equal.sym(Nat, Nat.mul(k, Nat.mul(n, b)), Nat.mul(Nat.mul(k, b), n), turn(k, n, b)) : {Nat.mul(_, g) == Nat.mul(Nat.mul(k, b), Nat.mul(n, g)) : Nat}
  A.mul_assoc(Nat.mul(k, b), n, g)

def copies_sum(+a: Nat, +p: Nat, +j: Nat, +t: Nat, +g: Nat, +c: Nat,
  +h: I.covers(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(60n, Nat.mul(1n+j, 1n+p)), Nat.mul(1n, g)), c))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n+j, g)), c)):
  +n = {1n+j : Nat}
  +b = {1n+p : Nat}
  %copies_eq(n, b, g) : I.covers(Nat.mul(a, t), Nat.add(_, c))
  h

# One copy that makes its share up to a constant: n copies make it all.
def shared_sure(~out: B.Live -> Nat, w: R.Rate, +j: Nat, +gs: +List<R.Rate>, x: B.Live, h: S.sure_from(~out, R.per_tick(M.share(w, j)), 1n, gs, x)) ->
    S.sure_from(~out, R.per_tick(w), 1n+j, gs, x):
  match w x:
    case R.Rate{+a, +p} B.Live{+m, +s}:
      (+c, f) = h
      (c, +v => fair => copies_sum(a, p, j, S.ticks(v), S.gained(~out, v, m, s), c, f(v, fair)))

# ---- Copies of a print that keeps up ----

# SteadyAny under the names of Law.start, for a print that brings what r
# silicon a second uses and is offered the rates rs, with the guarantees gs.
def offered_any(+p: Tb.Print, +top: R.Rate, claim: Up.AnyUp(p, top), +r: R.Rate, +some: Tb.positive(r), +le: R.Le(r, top), +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck,
  a: K.Offered(Tb.base_of(p), r, rs), b: K.Offered(Tb.base_of(p), r, gs),
  +su: M.Yes(S.suits(L.inlets(L.supplied(Tb.made(p, r, R.scale(2n, r)), rs)), L.inlets(L.supplied(Tb.made(p, r, R.scale(2n, r)), gs))))) ->
    Up.SteadyAny(L.start(L.Filed{}, B.Job{L.supplied(Tb.made(p, r, R.scale(2n, r)), rs), M.Nominal{}, l}),
      L.start(L.Filed{}, B.Job{L.supplied(Tb.made(p, r, R.scale(2n, r)), rs), M.Float{}, l}), r, S.asked(L.supplied(Tb.made(p, r, R.scale(2n, r)), gs))):
  (+c, a1) = a
  (+s, a2) = a1
  (+e, +en) = a2
  (+gc, b1) = b
  (+gd, b2) = b1
  (+f, +gn) = b2
  +dr = {L.supplied(Tb.made(p, r, R.scale(2n, r)), rs) : B.Design}
  +dg = {L.supplied(Tb.made(p, r, R.scale(2n, r)), gs) : B.Design}
  %Equal.sym(B.Design, dr, Tb.made(p, c, s), e) : Up.SteadyAny(L.start(L.Filed{}, B.Job{_, M.Nominal{}, l}), L.start(L.Filed{}, B.Job{_, M.Float{}, l}), r, S.asked(dg))
  %Equal.sym(B.Design, dg, Tb.made(p, gc, gd), f) : Up.SteadyAny(K.begin(p, c, s, M.Nominal{}, l), K.begin(p, c, s, M.Float{}, l), r, S.asked(_))
  claim(r, some, le, c, s, en, gc, gd, gn,
    (%e : M.Yes(S.suits(L.inlets(_), L.inlets(Tb.made(p, gc, gd)))); %f : M.Yes(S.suits(L.inlets(dr), L.inlets(_))); su), l)

def shared_both(w: R.Rate, +j: Nat, +gs: +List<R.Rate>, +x: B.Live, +y: B.Live, h: Up.SteadyAny(x, y, M.share(w, j), gs)) ->
    S.sure_from(~B.silicon, R.per_tick(w), 1n+j, gs, x) & S.sure_from(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), R.per_tick(T.labour(w)), 1n+j, gs, y):
  match w:
    case R.Rate{+a, +p}:
      (f, g) = h
      (shared_sure(~B.silicon, R.Rate{a, p}, j, gs, x, f),
        shared_sure(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), T.labour(R.Rate{a, p}), j, gs, y, g))

def copies_any(+p: Tb.Print, +top: R.Rate, claim: Up.AnyUp(p, top), +ins: {L.inlets(Tb.base_of(p)) == K.two_in(L.inlets(Tb.base_of(p))) : +List<P.Inlet>}, +caps: K.Caps(p, top),
  +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +n: Nat, +pos: E.Pos(n), +want: Y.Wants(R.Request{w, cb, sb}), +le: R.Le(M.share(w, Nat.sub(n, 1n)), top)) ->
    S.keeps_any(L.Filed{}, R.Request{w, cb, sb}, Tb.design_of(p, R.Request{w, cb, sb}, n), n):
  +j = {Nat.sub(n, 1n) : Nat}
  +r = {M.share(w, j) : R.Rate}
  +q = {R.Request{w, cb, sb} : R.Request}
  +d = {Tb.made(p, r, R.scale(2n, r)) : B.Design}
  +x = K.cap_coal(p, top, r, le, caps)
  +y = K.cap_sand(p, top, r, le, caps)
  +rs => +gs => +oa => +ob => +su => +l =>
    (%E.pred_succ(n, pos) : S.holds(L.Filed{}, q, _, L.supplied(d, rs), S.asked(L.supplied(d, gs)), l);
      shared_both(w, j, S.asked(L.supplied(d, gs)), L.start(L.Filed{}, B.Job{L.supplied(d, rs), M.Nominal{}, l}), L.start(L.Filed{}, B.Job{L.supplied(d, rs), M.Float{}, l}),
        offered_any(p, top, claim, r, Tb.shared_pos(w, j, want), le, rs, gs, l,
          K.offered(Tb.base_of(p), r, M.share(cb, j), M.share(sb, j), rs, ins, x, y, oa),
          K.offered(Tb.base_of(p), r, M.share(cb, j), M.share(sb, j), gs, ins, x, y, ob), su)))

def some_copies(q: R.Request, n: Nat, +want: Y.Wants(q), +u: Nat, +h: Tb.Covers(q, Nat.mul(n, u))) -> E.Pos(n):
  match q n:
    case R.Request{+w, +c, +s} 0n:
      Empty.absurd(E.Pos(0n), Tb.no_copies(w, c, s, want, h))
    case R.Request{+w, +c, +s} 1n+j:
      {==}

def share_low(w: R.Rate, +top: R.Rate, +n: Nat, +pos: E.Pos(n), +h: R.Le(w, R.scale(n, top))) -> R.Le(M.share(w, Nat.sub(n, 1n)), top):
  K.share_top(w, top, Nat.sub(n, 1n), (%Equal.sym(Nat, 1n+Nat.sub(n, 1n), n, E.pred_succ(n, pos)) : R.Le(w, R.scale(_, top)); h))

# Any print with one coal and one sand inlet that keeps up at u units of rate:
# enough copies of it meet the official law, for every request that wants
# something and fits its budgets. (Table.Core: that it may be built, and what
# its inlets carry. The fact is used twice.)
law works_any:
  for +u: Nat
  for +m: Nat
  for +p: Tb.Print
  for g: Tb.Core(u, m, p)
  for again: Tb.Core(u, m, p)
  for claim: Up.AnyUp(p, Tb.rate(u))
  for +ins: {L.inlets(Tb.base_of(p)) == K.two_in(L.inlets(Tb.base_of(p))) : +List<P.Inlet>}
  for q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, u))
  E.Pos(n) & Rule.works(q, Tb.design_of(p, q, n), n)

def works_any(u, m, p, g, again, claim, ins, q, n, want, fit, enough):
  match q:
    case R.Request{+w, +cb, +sb}:
      +q0 = {R.Request{w, cb, sb} : R.Request}
      +pos = some_copies(q0, n, want, u, enough)
      (pos, (Tb.legal_core(u, m, p, g, q0, n, want, fit, enough),
        copies_any(p, Tb.rate(u), claim, ins, K.caps_core(u, m, p, again), w, cb, sb, n, pos, want,
          share_low(w, Tb.rate(u), n, pos, K.shared_enough(q0, n, u, want, enough)))))

# A claim up to a rate is one up to any lower rate.
def lower_any(+p: Tb.Print, +a: R.Rate, +b: R.Rate, +le: R.Le(a, b), h: Up.AnyUp(p, b)) -> Up.AnyUp(p, a):
  +r => +some => +top => h(r, some, R.trans(r, a, b, top, le))

# ---- The answer ----

# Nothing: no design in any number of copies serves the request.
type Answer is Data:
  Nothing{}
  Build{design: B.Design, copies: Nat}

# The design in so many copies meets the official law, and no design in any
# positive number of copies that meets it has a lower score, the same score with
# fewer copies, or the same with both at a lower cost (Objective.no_worse).
def Right(+q: R.Request, a: Answer) -> Type:
  match a:
    case Nothing{}:
      Never(q)
    case Build{+d, +n}:
      E.Pos(n) & (Rule.works(q, d, n) & RH.Unbeaten(q, d, n))

def Solved(+q: R.Request) -> Type:
  &a:Answer -> Right(q, a)

def answer_in(-q: R.Request, s: Solved(q)) -> Answer:
  (a, r) = s
  a

def right_in(-q: R.Request, s: Solved(q)) -> Right(q, answer_in(q, s)):
  (a, r) = s
  r

def not_idle(+q: R.Request, +want: Y.Wants(q), a: L.Answer, ok: RH.Answers(q, a), t: RH.Top(q, a)) -> Solved(q):
  match a:
    case L.Blank{}:
      (Nothing{}, t)
    case L.Print{+d, +n}:
      (+pos, w) = ok
      (Build{d, n}, (pos, (w, t)))

def from_best(+q: R.Request, +want: Y.Wants(q), b: RH.Best(q)) -> Solved(q):
  (+a, ok, top) = b
  not_idle(q, want, a, ok, top)

# From one working answer to the best.
def from_seed(+q: R.Request, +want: Y.Wants(q), +d: B.Design, +n: Nat, w: E.Pos(n) & Rule.works(q, d, n)) -> Solved(q):
  from_best(q, want, RH.best_of_all(q, L.Print{d, n}, w))

def FitsData(q: R.Request) -> Data:
  match q:
    case R.Request{+w, c, s}:
      M.Both(R.Le(w, c), R.Le(R.scale(2n, w), s))

def fits_bool(q: R.Request) -> Bool:
  match q:
    case R.Request{+w, c, s}:
      R.is_le(w, c) && R.is_le(R.scale(2n, w), s)

def fits_plain(q: R.Request, f: FitsData(q)) -> Supply.Fits(q):
  match q:
    case R.Request{+w, c, s}:
      (a, b) = f
      (a, b)

def fits_left(q: R.Request, +no: {fits_bool(q) == False{} : Bool}, f: Supply.Fits(q)) -> Empty:
  match q:
    case R.Request{+w, +c, +s}:
      (a, b) = f
      F.clash(R.is_le(w, c) && R.is_le(R.scale(2n, w), s), no, M.joined(R.is_le(w, c), R.is_le(R.scale(2n, w), s), a, b))

def fits_right(q: R.Request, +yes: M.Yes(fits_bool(q))) -> FitsData(q):
  match q:
    case R.Request{+w, +c, +s}:
      (M.left(R.is_le(w, c), R.is_le(R.scale(2n, w), s), yes), M.right(R.is_le(w, c), R.is_le(R.scale(2n, w), s), yes))

def wants_go(q: R.Request, a: Nat, +e: {R.num(T.wanted_of(q)) == a : Nat}) -> M.Yes(Nat.is_eq(R.num(T.wanted_of(q)), 0n)) | Y.Wants(q):
  match q a:
    case R.Request{R.Rate{+n, +p}, c, s} 0n:
      Inl{(%Equal.sym(Nat, n, 0n, e) : M.Yes(Nat.is_eq(_, 0n)); {==})}
    case R.Request{R.Rate{+n, +p}, c, s} 1n+k:
      Inr{(%Equal.sym(Nat, n, 1n+k, e) : M.Yes(Nat.is_lt(0n, _)); {==})}

# The table's print at place 1, the 4x2, keeps up at every rate up to 1.5
# silicon a second for every arrival pattern.
def FourClaim() -> Type:
  Up.AnyUp(Tb.chosen(1n), Tb.most(1n))

def seeded(claim: FourClaim(), +q: R.Request, +want: Y.Wants(q), +fit: FitsData(q)) -> Solved(q):
  +n = {Tb.times(30n, q) : Nat}
  from_seed(q, want, Tb.design_of(Tb.chosen(1n), q, n), n,
    works_any(30n, 1n, Tb.chosen(1n), Tb.core(1n, {==}), Tb.core(1n, {==}), lower_any(Tb.chosen(1n), Tb.rate(30n), Tb.most(1n), {==}, claim), {==},
      q, n, want, fits_plain(q, fit), Tb.times_enough(30n, q, {==}, want)))

def solve_fit(claim: FourClaim(), +q: R.Request, +want: Y.Wants(q), t: M.Yes(fits_bool(q)) | {fits_bool(q) == False{} : Bool}) -> Solved(q):
  match t:
    case Inl{+yes}:
      seeded(claim, q, want, fits_right(q, yes))
    case Inr{+no}:
      (Nothing{}, nothing_unfit(q, f => fits_left(q, no, f)))

def solve_go(claim: FourClaim(), +q: R.Request, t: M.Yes(Nat.is_eq(R.num(T.wanted_of(q)), 0n)) | Y.Wants(q)) -> Solved(q):
  match t:
    case Inl{+none}:
      (Nothing{}, nothing_idle(q, none))
    case Inr{+want}:
      solve_fit(claim, q, want, F.cases(fits_bool(q)))

# One function from the request to its answer.
def solve(claim: FourClaim(), +q: R.Request) -> Solved(q):
  solve_go(claim, q, wants_go(q, R.num(T.wanted_of(q)), {==}))

# ---- The answer, with nothing left open ----

def solved(+q: R.Request) -> Solved(q):
  solve(Four.four_any(), q)

# From the request to the best design and its number of copies, or to Nothing.
def generate(+q: R.Request) -> Answer:
  answer_in(q, solved(q))

# The answer meets Rule.works and no design in any number of copies beats it; if
# it is Nothing, no design in any number of copies meets Rule.works.
def generate_right(+q: R.Request) -> Right(q, generate(q)):
  right_in(q, solved(q))

# A request that wants silicon and has the coal and sand for it is always served:
# by copies of the 4x2, so it has a best design.
def always_served(+q: R.Request, +want: Y.Wants(q), +fit: FitsData(q)) ->
    E.Pos(Tb.times(30n, q)) & Rule.works(q, Tb.design_of(Tb.chosen(1n), q, Tb.times(30n, q)), Tb.times(30n, q)):
  works_any(30n, 1n, Tb.chosen(1n), Tb.core(1n, {==}), Tb.core(1n, {==}), lower_any(Tb.chosen(1n), Tb.rate(30n), Tb.most(1n), {==}, Four.four_any()), {==},
    q, Tb.times(30n, q), want, fits_plain(q, fit), Tb.times_enough(30n, q, {==}, want))

def always_best(+q: R.Request, +want: Y.Wants(q), +fit: FitsData(q)) -> RH.Best(q):
  RH.best_of_all(q, L.Print{Tb.design_of(Tb.chosen(1n), q, Tb.times(30n, q)), Tb.times(30n, q)}, always_served(q, want, fit))
