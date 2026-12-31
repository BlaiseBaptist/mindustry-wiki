import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# Which requests of any recipe have an answer: RuleGenerate.bend with the recipe
# as data. A request that asks for more than its budgets allow, or for nothing,
# is served by no design at all (nothing_unfit, nothing_idle). verdict: every
# other request has its best print, if a session's laws give one for it.

# ---- Requests that no design serves ----

def Never(+q: L.Request) -> Type:
  @+e:G.Design -> @+m:Nat -> L.works(q, e, m) -> Empty

# (a * b) * n = a * (n * b)
def turn(+a: Nat, +n: Nat, +b: Nat) -> {Nat.mul(a, Nat.mul(n, b)) == Nat.mul(Nat.mul(a, b), n) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.mul(a, b), n), Nat.mul(a, Nat.mul(b, n)), A.mul_assoc(a, b, n)) : {Nat.mul(a, Nat.mul(n, b)) == _ : Nat}
  Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(n, b), Nat.mul(b, n), A.mul_comm(n, b))

# w / n <= c / n gives w <= c (RuleGenerate.unshare).
def unshare(w: R.Rate, c: R.Rate, +k: Nat, +h: R.Le(M.share(w, k), M.share(c, k))) -> R.Le(w, c):
  match w c:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      +n = {1n+k : Nat}
      +x = {Nat.mul(a, 1n+q) : Nat}
      +y = {Nat.mul(b, 1n+p) : Nat}
      R.le_mul_cancel(x, y, k,
        (%turn(a, n, 1n+q) : R.NatLe(_, Nat.mul(y, n)); %turn(b, n, 1n+p) : R.NatLe(Nat.mul(a, Nat.mul(n, 1n+q)), _); h))

# A budget that ends before place i has nothing there.
def from_nothing(u: R.Rate, +k: Nat, h: R.Le(M.share(u, k), R.Rate{0n, 0n})) -> R.Le(u, R.Rate{0n, 0n}):
  match u:
    case R.Rate{n, p}:
      h

def unshare_at(bs: +List<R.Rate>, i: Nat, +u: R.Rate, +k: Nat, +h: R.Le(M.share(u, k), S.nth_rate(L.shares(bs, k), i))) -> R.Le(u, S.nth_rate(bs, i)):
  match bs i:
    case Nil{} 0n:
      from_nothing(u, k, h)
    case Nil{} 1n+j:
      from_nothing(u, k, h)
    case Con{+b, r} 0n:
      unshare(u, b, k, h)
    case Con{b, +r} 1n+j:
      unshare_at(r, j, u, k, h)

# What the inlets of one item bring is at least its use and at most its budget.
def one_fits(b: Bool, +ins: +List<G.Inlet>, +i: Nat, +u: R.Rate, +bs: +List<R.Rate>, +k: Nat,
  +ok: M.Yes(Bool.not(b) || (L.within(ins, i, S.nth_rate(L.shares(bs, k), i)) && L.enough(ins, i, M.share(u, k))))) -> M.Yes(Bool.not(b) || R.is_le(u, S.nth_rate(bs, i))):
  match b:
    case False{}:
      {==}
    case True{}:
      +t = {L.total(ins, i) : R.Rate}
      +c = {S.nth_rate(L.shares(bs, k), i) : R.Rate}
      +v = {M.share(u, k) : R.Rate}
      +w = {L.within(ins, i, c) : Bool}
      unshare_at(bs, i, u, k, R.trans(v, t, c,
        M.left(R.is_le(v, t), B.minimal(L.inlets_of(ins, i), v) && Nat.is_le(L.slack(ins, i), 1n), M.right(w, L.enough(ins, i, v), ok)),
        M.left(R.is_le(t, c), B.minimal(L.inlets_of(ins, i), c), M.left(w, L.enough(ins, i, v), ok))))

def all_fit(n: Nat, +i: Nat, +ins: +List<G.Inlet>, +rec: G.Recipe, +w: R.Rate, +bs: +List<R.Rate>, +k: Nat,
  +ok: M.Yes(L.supplied_ok(n, i, ins, L.Request{rec, M.share(w, k), L.shares(bs, k)}))) -> M.Yes(C.fits(n, i, L.Request{rec, w, bs})):
  match n:
    case 0n:
      {==}
    case 1n++m:
      +q1 = {L.Request{rec, M.share(w, k), L.shares(bs, k)} : L.Request}
      +b = {L.is_input(rec, i) : Bool}
      +u = {S.nth_rate(G.uses_of(rec), i) : R.Rate}
      +a = {Bool.not(b) || (L.within(ins, i, S.nth_rate(L.shares(bs, k), i)) && L.enough(ins, i, L.times(u, M.share(w, k)))) : Bool}
      +c = {L.supplied_ok(m, 1n+i, ins, q1) : Bool}
      M.joined(Bool.not(b) || R.is_le(L.times(u, w), S.nth_rate(bs, i)), C.fits(m, 1n+i, L.Request{rec, w, bs}),
        one_fits(b, ins, i, L.times(u, w), bs, k,
          (%C.times_share(u, w, k) : M.Yes(Bool.not(b) || (L.within(ins, i, S.nth_rate(L.shares(bs, k), i)) && L.enough(ins, i, _))); M.left(a, c, ok))),
        all_fit(m, 1n+i, ins, rec, w, bs, k, M.right(a, c, ok)))

# What serves a request stays within its budgets.
law works_fits:
  for q: L.Request
  for +d: G.Design
  for +n: Nat
  for w: L.works(q, d, n)
  C.Fits(q)

def works_fits(q, d, n, w):
  match q:
    case L.Request{+rec, +w0, +bs}:
      (+ok, keeps) = w
      +k = {Nat.sub(n, 1n) : Nat}
      +q1 = {L.Request{rec, M.share(w0, k), L.shares(bs, k)} : L.Request}
      +s = {L.supplied_ok(G.kinds_of(rec), 0n, L.inlets(d), q1) : Bool}
      all_fit(G.kinds_of(rec), 0n, L.inlets(d), rec, w0, bs, k,
        M.right(L.ports_ok(d, q1), s, M.right(L.all_known(G.tiles_of(d), rec) && G.placed(d), L.ports_ok(d, q1) && s, ok)))

law nothing_unfit:
  for +q: L.Request
  for no: C.Fits(q) -> Empty
  Never(q)

def nothing_unfit(q, no):
  e => m => w => no(works_fits(q, e, m, w))

# ---- Nothing wanted ----

# One of the n items from place i on comes from outside.
def some_input(n: Nat, +i: Nat, +rec: G.Recipe) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n+m:
      L.is_input(rec, i) || some_input(m, 1n+i, rec)

def Fed(+rec: G.Recipe) -> Data:
  M.Yes(some_input(G.kinds_of(rec), 0n, rec))

# No number of inlets is right for an item of which nothing is used.
def no_minimal(c: Nat, u: R.Rate, +p: Nat, +k: Nat, h: M.Yes(B.minimal(c, L.times(u, M.share(R.Rate{0n, p}, k))))) -> Empty:
  match c u:
    case 0n u:
      A.false_true(h)
    case 1n+c R.Rate{+a, +q}:
      +d = {Nat.add(Nat.mul(q, 1n+Nat.add(p, Nat.mul(k, 1n+p))), Nat.add(p, Nat.mul(k, 1n+p))) : Nat}
      A.not_lt_zero(Nat.mul(30n, Nat.mul(c, 1n+d)), (%A.mul_zero(a) : M.Yes(Nat.is_lt(Nat.mul(30n, Nat.mul(c, 1n+d)), _)); h))

def idle_at(n: Nat, b: Bool, +i: Nat, +ins: +List<G.Inlet>, +rec: G.Recipe, +p: Nat, +bs: +List<R.Rate>, +k: Nat, +eb: {L.is_input(rec, i) == b : Bool},
  +some: M.Yes(b || some_input(n, 1n+i, rec)), +ok: M.Yes(L.supplied_ok(1n+n, i, ins, L.Request{rec, M.share(R.Rate{0n, p}, k), L.shares(bs, k)}))) -> Empty:
  match n b:
    case +n True{}:
      +q1 = {L.Request{rec, M.share(R.Rate{0n, p}, k), L.shares(bs, k)} : L.Request}
      +u = {S.nth_rate(G.uses_of(rec), i) : R.Rate}
      +v = {L.times(u, M.share(R.Rate{0n, p}, k)) : R.Rate}
      +w = {L.within(ins, i, S.nth_rate(L.shares(bs, k), i)) : Bool}
      +e = {L.enough(ins, i, v) : Bool}
      +h = {M.right(w, e, (%eb : M.Yes(Bool.not(_) || (w && e)); M.left(Bool.not(L.is_input(rec, i)) || (w && e), L.supplied_ok(n, 1n+i, ins, q1), ok))) : M.Yes(e)}
      no_minimal(L.inlets_of(ins, i), u, p, k,
        M.left(B.minimal(L.inlets_of(ins, i), v), Nat.is_le(L.slack(ins, i), 1n), M.right(R.is_le(v, L.total(ins, i)), B.minimal(L.inlets_of(ins, i), v) && Nat.is_le(L.slack(ins, i), 1n), h)))
    case 0n False{}:
      A.false_true(some)
    case 1n++m False{}:
      +q1 = {L.Request{rec, M.share(R.Rate{0n, p}, k), L.shares(bs, k)} : L.Request}
      +a = {Bool.not(L.is_input(rec, i)) || (L.within(ins, i, S.nth_rate(L.shares(bs, k), i)) && L.enough(ins, i, L.times(S.nth_rate(G.uses_of(rec), i), M.share(R.Rate{0n, p}, k)))) : Bool}
      idle_at(m, L.is_input(rec, 1n+i), 1n+i, ins, rec, p, bs, k, {==}, some, M.right(a, L.supplied_ok(1n+m, 1n+i, ins, q1), ok))

def idle_start(n: Nat, +ins: +List<G.Inlet>, +rec: G.Recipe, +p: Nat, +bs: +List<R.Rate>, +k: Nat, +some: M.Yes(some_input(n, 0n, rec)),
  +ok: M.Yes(L.supplied_ok(n, 0n, ins, L.Request{rec, M.share(R.Rate{0n, p}, k), L.shares(bs, k)}))) -> Empty:
  match n:
    case 0n:
      A.false_true(some)
    case 1n+m:
      idle_at(m, L.is_input(rec, 0n), 0n, ins, rec, p, bs, k, {==}, some, ok)

def idle_go(+rec: G.Recipe, +p: Nat, +bs: +List<R.Rate>, +fed: Fed(rec), +e: G.Design, +m: Nat, w: L.works(L.Request{rec, R.Rate{0n, p}, bs}, e, m)) -> Empty:
  (+ok, keeps) = w
  +k = {Nat.sub(m, 1n) : Nat}
  +q1 = {L.Request{rec, M.share(R.Rate{0n, p}, k), L.shares(bs, k)} : L.Request}
  +s = {L.supplied_ok(G.kinds_of(rec), 0n, L.inlets(e), q1) : Bool}
  idle_start(G.kinds_of(rec), L.inlets(e), rec, p, bs, k, fed,
    M.right(L.ports_ok(e, q1), s, M.right(L.all_known(G.tiles_of(e), rec) && G.placed(e), L.ports_ok(e, q1) && s, ok)))

# For a recipe that takes some item from outside. (Without one, a print that
# makes nothing serves the request for nothing.)
law nothing_idle:
  for q: L.Request
  for +fed: Fed(L.recipe_of(q))
  for none: M.Yes(Nat.is_eq(R.num(L.wanted_of(q)), 0n))
  Never(q)

def nothing_idle(q, fed, none):
  match q:
    case L.Request{+rec, R.Rate{0n, +p}, +bs}:
      e => m => w => idle_go(rec, p, bs, fed, e, m, w)
    case L.Request{+rec, R.Rate{1n+a, +p}, +bs}:
      Empty.absurd(Never(L.Request{rec, R.Rate{1n+a, p}, bs}), A.false_true(none))

# ---- The answer for every request ----

def Solved(+q: L.Request) -> Type:
  &d:G.Design -> &n:Nat -> Best.Best(q, d, n)

def fits_if(b: Bool, +q: L.Request, +e: {C.fits(G.kinds_of(L.recipe_of(q)), 0n, q) == b : Bool}, solve: C.Fits(q) -> Solved(q)) -> Never(q) | Solved(q):
  match b:
    case True{}:
      Inr{solve(e)}
    case False{}:
      Inl{nothing_unfit(q, h => A.true_false((%e : {True{} == _ : Bool}; Equal.sym(Bool, C.fits(G.kinds_of(L.recipe_of(q)), 0n, q), True{}, h))))}

def want_if(a: Nat, +q: L.Request, +e: {R.num(L.wanted_of(q)) == a : Nat}, +fed: Fed(L.recipe_of(q)), solve: @+want:Up.positive(L.wanted_of(q)) -> @+fit:C.Fits(q) -> Solved(q)) ->
    Never(q) | Solved(q):
  match a:
    case 0n:
      Inl{nothing_idle(q, fed, (%Equal.sym(Nat, R.num(L.wanted_of(q)), 0n, e) : M.Yes(Nat.is_eq(_, 0n)); {==}))}
    case 1n+k:
      fits_if(C.fits(G.kinds_of(L.recipe_of(q)), 0n, q), q, {==},
        fit => solve((%Equal.sym(Nat, R.num(L.wanted_of(q)), 1n+k, e) : M.Yes(Nat.is_lt(0n, _)); {==}), fit))

# solve: the best print of every request that wants something and has the items
# for it, from GenBest.best_print or best_for. Then no request is left open.
law verdict:
  for +q: L.Request
  for +fed: Fed(L.recipe_of(q))
  for solve: @+want:Up.positive(L.wanted_of(q)) -> @+fit:C.Fits(q) -> Solved(q)
  Never(q) | Solved(q)

def verdict(q, fed, solve):
  want_if(R.num(L.wanted_of(q)), q, {==}, fed, solve)

# ---- Enough copies always exist ----

# A print for w, at top a copy: Best.makers_for rounds up.
def many_go(+a: Nat, +p: Nat, +f: Nat, +g: Nat, +n: Nat, +k: Nat, +same: {1n+k == Nat.mul(f, 1n+p) : Nat}, h: M.Yes(Nat.is_le(Nat.mul(a, 1n+g), Nat.mul(n, 1n+k)))) ->
    M.Yes(Nat.is_le(Nat.mul(a, 1n+g), Nat.mul(Nat.mul(n, f), 1n+p))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(n, f), 1n+p), Nat.mul(n, Nat.mul(f, 1n+p)), A.mul_assoc(n, f, 1n+p)) : M.Yes(Nat.is_le(Nat.mul(a, 1n+g), _))
  %same : M.Yes(Nat.is_le(Nat.mul(a, 1n+g), Nat.mul(n, _)))
  h

def pred_back(+x: Nat, pos: M.Yes(Nat.is_lt(0n, x))) -> {1n+A.pred(x) == x : Nat}:
  match x:
    case 0n:
      Empty.absurd({1n+A.pred(0n) == 0n : Nat}, A.false_true(pos))
    case 1n+k:
      {==}

def many(+w: R.Rate, +top: R.Rate, +some: Up.positive(top)) -> R.Le(w, R.scale(Best.makers_for(w, top), top)):
  match w top:
    case R.Rate{+a, +p} R.Rate{+f, +g}:
      +k = {A.pred(Nat.mul(f, 1n+p)) : Nat}
      many_go(a, p, f, g, F.ceil(Nat.mul(a, 1n+g), k), k, pred_back(Nat.mul(f, 1n+p), A.mul_pos(f, 1n+p, some, {==})), F.ceil_enough(Nat.mul(a, 1n+g), k))

def Served(+q: L.Request) -> Type:
  &d:G.Design -> &n:Nat -> M.Yes(Nat.is_lt(0n, n)) & L.works(q, d, n)

# One print that keeps up at some rate serves every request that wants something
# and has the items for it.
law always_served:
  for +p: Up.Print
  for +top: R.Rate
  for +q: L.Request
  for +core: C.Core(L.recipe_of(q), p, top)
  for still: C.Placed(L.recipe_of(q), p)
  for claim: Up.AnyUp(L.recipe_of(q), p, top)
  for +some: Up.positive(top)
  for +want: Up.positive(L.wanted_of(q))
  for +fit: C.Fits(q)
  Served(q)

def always_served(p, top, q, core, still, claim, some, want, fit):
  +n = {Best.makers_for(L.wanted_of(q), top) : Nat}
  +enough = {many(L.wanted_of(q), top, some) : C.Shared(q, n, top)}
  (C.design_of(p, q, n), (n, (Best.copies_pos(n, L.wanted_of(q), top, want, enough),
    C.copies_work(p, top, q, core, still, claim, n, want, fit, enough))))

def served_fits(b: Bool, +q: L.Request, +e: {C.fits(G.kinds_of(L.recipe_of(q)), 0n, q) == b : Bool}, serve: C.Fits(q) -> Served(q)) -> Never(q) | Served(q):
  match b:
    case True{}:
      Inr{serve(e)}
    case False{}:
      Inl{nothing_unfit(q, h => A.true_false((%e : {True{} == _ : Bool}; Equal.sym(Bool, C.fits(G.kinds_of(L.recipe_of(q)), 0n, q), True{}, h))))}

def served_wants(a: Nat, +q: L.Request, +e: {R.num(L.wanted_of(q)) == a : Nat}, +fed: Fed(L.recipe_of(q)), serve: @+want:Up.positive(L.wanted_of(q)) -> @+fit:C.Fits(q) -> Served(q)) ->
    Never(q) | Served(q):
  match a:
    case 0n:
      Inl{nothing_idle(q, fed, (%Equal.sym(Nat, R.num(L.wanted_of(q)), 0n, e) : M.Yes(Nat.is_eq(_, 0n)); {==}))}
    case 1n+k:
      served_fits(C.fits(G.kinds_of(L.recipe_of(q)), 0n, q), q, {==},
        fit => serve((%Equal.sym(Nat, R.num(L.wanted_of(q)), 1n+k, e) : M.Yes(Nat.is_lt(0n, _)); {==}), fit))

# So with one such print every request of the recipe is served, or can't be.
law served_or_never:
  for +p: Up.Print
  for +top: R.Rate
  for +q: L.Request
  for +fed: Fed(L.recipe_of(q))
  for +core: C.Core(L.recipe_of(q), p, top)
  for still: C.Placed(L.recipe_of(q), p)
  for claim: Up.AnyUp(L.recipe_of(q), p, top)
  for +some: Up.positive(top)
  Never(q) | Served(q)

def served_or_never(p, top, q, fed, core, still, claim, some):
  served_wants(R.num(L.wanted_of(q)), q, {==}, fed, want => fit => always_served(p, top, q, core, still, claim, some, want, fit))
