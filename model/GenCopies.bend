import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenUp.bend as Up
import ./Law.bend as Old
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# From the claim about one print (GenUp.AnyUp) to the official law (GenLaw.works)
# for every request and every number of copies that is enough: copies_work. This
# is RuleGenerate.works_any for any recipe and any number of inlets, as long as
# each item from outside has one inlet.

# ---- The print for a rate ----

# What each inlet has to bring for r of the goal a second.
def uses_at(ins: +List<G.Inlet>, +rec: G.Recipe, +r: R.Rate) -> +List<R.Rate>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{G.Inlet{x, y, from, item, old}, rest}:
      L.use(Up.asks(rec, r), item) <> uses_at(rest, rec, r)

# The print with just these rates at its inlets.
def made(+rec: G.Recipe, +p: Up.Print, +r: R.Rate) -> G.Design:
  L.supplied(Up.base_of(p), uses_at(L.inlets(Up.base_of(p)), rec, r))

# One of n copies that serve q together.
def design_of(+p: Up.Print, +q: L.Request, +n: Nat) -> G.Design:
  made(L.recipe_of(q), p, M.share(L.wanted_of(q), Nat.sub(n, 1n)))

# ---- What a print has to be checked for ----

# Each of the n items from place i on that comes from outside has one inlet.
def each_once(n: Nat, +i: Nat, +ins: +List<G.Inlet>, +rec: G.Recipe) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+m:
      (Bool.not(L.is_input(rec, i)) || Nat.is_eq(L.inlets_of(ins, i), 1n)) && each_once(m, 1n+i, ins, rec)

# No two inlets bring the same item.
def lone(ins: +List<G.Inlet>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{G.Inlet{x, y, from, item, old}, +rest}:
      Nat.is_eq(L.inlets_of(rest, item), 0n) && lone(rest)

# Checks that a computation settles: each is {==} for a print that has them.
# The third is GenBlocks.placed, for every rate at once.
def Core(+rec: G.Recipe, +p: Up.Print, +top: R.Rate) -> Data:
  M.Both(M.Yes(L.all_known(G.tiles_of(Up.base_of(p)), rec)), M.Both(M.Yes(L.ports_ok(made(rec, p, top), Up.asks(rec, top))),
    M.Both(M.Yes(each_once(G.kinds_of(rec), 0n, L.inlets(Up.base_of(p)), rec)), M.Yes(lone(L.inlets(Up.base_of(p)))))))

def Placed(+rec: G.Recipe, +p: Up.Print) -> Type:
  @+r:R.Rate -> M.Yes(G.placed(made(rec, p, r)))

# The budget has what is used of the n items from place i on.
def fits(n: Nat, +i: Nat, +q: L.Request) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+m:
      (Bool.not(L.is_input(L.recipe_of(q), i)) || R.is_le(L.use(q, i), S.nth_rate(L.budget_of(q), i))) && fits(m, 1n+i, q)

def Fits(+q: L.Request) -> Data:
  M.Yes(fits(G.kinds_of(L.recipe_of(q)), 0n, q))

# n copies that make up to top each make what is wanted.
def Shared(+q: L.Request, +n: Nat, +top: R.Rate) -> Data:
  R.Le(L.wanted_of(q), R.scale(n, top))

# ---- Rates ----

def times_den(+p: Nat, +q: Nat) -> {1n+Nat.add(Nat.mul(p, 1n+q), q) == Nat.mul(1n+p, 1n+q) : Nat}:
  A.succ_cong(Nat.add(Nat.mul(p, 1n+q), q), Nat.add(q, Nat.mul(p, 1n+q)), A.add_comm(Nat.mul(p, 1n+q), q))

# A share of what is used is what is used for the share.
def times_share(u: R.Rate, w: R.Rate, +k: Nat) -> {L.times(u, M.share(w, k)) == M.share(L.times(u, w), k) : R.Rate}:
  match u w:
    case R.Rate{+n, +p} R.Rate{+m, +q}:
      +d = {Nat.add(q, Nat.mul(k, 1n+q)) : Nat}
      +z = {Nat.add(Nat.mul(p, 1n+q), q) : Nat}
      +x = {Nat.add(Nat.mul(p, 1n+d), d) : Nat}
      +y = {Nat.add(z, Nat.mul(k, 1n+z)) : Nat}
      +e = {(%Equal.sym(Nat, 1n+x, Nat.mul(1n+p, 1n+d), times_den(p, d)) : {_ == Nat.mul(1n+k, 1n+z) : Nat};
        %Equal.sym(Nat, 1n+z, Nat.mul(1n+p, 1n+q), times_den(p, q)) : {Nat.mul(1n+p, Nat.mul(1n+k, 1n+q)) == Nat.mul(1n+k, _) : Nat};
        R.mul_left(1n+p, 1n+k, 1n+q)) : {1n+x == 1n+y : Nat}}
      %A.succ_inj(x, y, e) : {R.Rate{Nat.mul(n, m), x} == R.Rate{Nat.mul(n, m), _} : R.Rate}
      {==}

def times_le(u: R.Rate, r: R.Rate, t: R.Rate, h: R.Le(r, t)) -> R.Le(L.times(u, r), L.times(u, t)):
  match u r t:
    case R.Rate{+n, +p} R.Rate{+a, +q} R.Rate{+b, +s}:
      %Equal.sym(Nat, 1n+Nat.add(Nat.mul(p, 1n+s), s), Nat.mul(1n+p, 1n+s), times_den(p, s)) :
        R.NatLe(Nat.mul(Nat.mul(n, a), _), Nat.mul(Nat.mul(n, b), 1n+Nat.add(Nat.mul(p, 1n+q), q)))
      %Equal.sym(Nat, 1n+Nat.add(Nat.mul(p, 1n+q), q), Nat.mul(1n+p, 1n+q), times_den(p, q)) :
        R.NatLe(Nat.mul(Nat.mul(n, a), Nat.mul(1n+p, 1n+s)), Nat.mul(Nat.mul(n, b), _))
      R.le_cast(Nat.mul(Nat.mul(n, 1n+p), Nat.mul(a, 1n+s)), Nat.mul(Nat.mul(n, a), Nat.mul(1n+p, 1n+s)),
        Nat.mul(Nat.mul(n, 1n+p), Nat.mul(b, 1n+q)), Nat.mul(Nat.mul(n, b), Nat.mul(1n+p, 1n+q)),
        R.mul_mid(n, 1n+p, a, 1n+s), R.mul_mid(n, 1n+p, b, 1n+q),
        R.le_mul_left(Nat.mul(n, 1n+p), Nat.mul(a, 1n+s), Nat.mul(b, 1n+q), h))

def times_pos(u: R.Rate, r: R.Rate, a: Up.positive(u), b: Up.positive(r)) -> Up.positive(L.times(u, r)):
  match u r:
    case R.Rate{+n, p} R.Rate{+m, q}:
      A.mul_pos(n, m, a, b)

def add_nil(r: R.Rate) -> {R.add(r, R.Rate{0n, 0n}) == r : R.Rate}:
  match r:
    case R.Rate{+n, +p}:
      %Equal.sym(Nat, Nat.mul(p, 1n), p, A.mul_one(p)) : {R.Rate{Nat.add(Nat.mul(n, 1n), 0n), _} == R.Rate{n, p} : R.Rate}
      %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : {R.Rate{Nat.add(_, 0n), p} == R.Rate{n, p} : R.Rate}
      %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : {R.Rate{_, p} == R.Rate{n, p} : R.Rate}
      {==}

def share_le(a: R.Rate, b: R.Rate, +m: Nat, h: R.Le(a, b)) -> R.Le(M.share(a, m), M.share(b, m)):
  match a b:
    case R.Rate{+x, +p} R.Rate{+y, +q}:
      R.le_cast(Nat.mul(1n+m, Nat.mul(x, 1n+q)), Nat.mul(x, Nat.mul(1n+m, 1n+q)),
        Nat.mul(1n+m, Nat.mul(y, 1n+p)), Nat.mul(y, Nat.mul(1n+m, 1n+p)),
        R.mul_left(1n+m, x, 1n+q), R.mul_left(1n+m, y, 1n+p),
        R.le_mul_left(1n+m, Nat.mul(x, 1n+q), Nat.mul(y, 1n+p), h))

def raised(a: R.Rate, b: R.Rate, pos: Up.positive(a), h: R.Le(a, b)) -> Up.positive(b):
  match a b:
    case R.Rate{+x, +p} R.Rate{+y, +q}:
      A.pos_of_mul_l(y, 1n+p, A.lt_le_trans(0n, Nat.mul(x, 1n+q), Nat.mul(y, 1n+p), A.mul_pos(x, 1n+q, pos, {==}), h))

def shared_pos(a: R.Rate, -m: Nat, pos: Up.positive(a)) -> Up.positive(M.share(a, m)):
  match a:
    case R.Rate{x, p}:
      pos

def one_least(c: R.Rate, pos: Up.positive(c)) -> M.Yes(B.minimal(1n, c)):
  match c:
    case R.Rate{x, p}:
      pos

# w / n <= top
def share_top(w: R.Rate, top: R.Rate, +j: Nat, h: R.Le(w, R.scale(1n+j, top))) -> R.Le(M.share(w, j), top):
  match w top:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      +n = {1n+j : Nat}
      %A.mul_assoc(b, n, 1n+p) : R.NatLe(Nat.mul(a, 1n+q), _)
      %A.mul_comm(n, b) : R.NatLe(Nat.mul(a, 1n+q), Nat.mul(_, 1n+p))
      h

def no_copy(w: R.Rate, top: R.Rate, some: Up.positive(w), h: R.Le(w, R.scale(0n, top))) -> Empty:
  match w top:
    case R.Rate{0n, p} t:
      A.false_true(some)
    case R.Rate{1n+a, p} R.Rate{b, q}:
      A.false_true(h)

def zero_share(r: R.Rate, pos: Up.positive(R.Rate{0n, 0n})) -> Empty:
  A.false_true(pos)

def nth_shares(bs: +List<R.Rate>, i: Nat, +k: Nat, +pos: Up.positive(S.nth_rate(bs, i))) -> {S.nth_rate(L.shares(bs, k), i) == M.share(S.nth_rate(bs, i), k) : R.Rate}:
  match bs i:
    case Nil{} +i:
      Empty.absurd({S.nth_rate(Nil{}, i) == M.share(R.Rate{0n, 0n}, k) : R.Rate}, A.false_true(pos))
    case Con{r, rest} 0n:
      {==}
    case Con{r, rest} 1n+m:
      nth_shares(rest, m, k, pos)

# ---- Counting inlets ----

def none_step(b: Bool, n: Nat, e: M.Yes(Nat.is_eq(Nat.add(M.ones(b), n), 0n))) -> M.Both({b == False{} : Bool}, M.Yes(Nat.is_eq(n, 0n))):
  match b:
    case True{}:
      Empty.absurd(M.Both({True{} == False{} : Bool}, M.Yes(Nat.is_eq(n, 0n))), A.false_true(e))
    case False{}:
      ({==}, e)

def first_of(-X: Data, -Y: Data, h: M.Both(X, Y)) -> X:
  (a, b) = h
  a

def second_of(-X: Data, -Y: Data, h: M.Both(X, Y)) -> Y:
  (a, b) = h
  b

def none_here(b: Bool, +n: Nat, e: M.Yes(Nat.is_eq(Nat.add(M.ones(b), n), 0n))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(e))
    case False{}:
      {==}

def none_later(b: Bool, +n: Nat, e: M.Yes(Nat.is_eq(Nat.add(M.ones(b), n), 0n))) -> M.Yes(Nat.is_eq(n, 0n)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(Nat.is_eq(n, 0n)), A.false_true(e))
    case False{}:
      e

# Without inlets for the item nothing comes.
def total_none(ins: +List<G.Inlet>, +i: Nat, +e: M.Yes(Nat.is_eq(L.inlets_of(ins, i), 0n))) -> {L.total(ins, i) == R.Rate{0n, 0n} : R.Rate}:
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{x, y, from, +item, +rate}, +rest}:
      +n = {L.inlets_of(rest, i) : Nat}
      %Equal.sym(Bool, Nat.is_eq(item, i), False{}, none_here(Nat.is_eq(item, i), n, e)) : {P.counted(_, rate, L.total(rest, i)) == R.Rate{0n, 0n} : R.Rate}
      total_none(rest, i, none_later(Nat.is_eq(item, i), n, e))

def total_after(before: +List<G.Inlet>, +rest: +List<G.Inlet>, +i: Nat, +e: M.Yes(Nat.is_eq(L.inlets_of(before, i), 0n))) ->
    {L.total(List.append(&2, G.Inlet, before, rest), i) == L.total(rest, i) : R.Rate}:
  match before:
    case Nil{}:
      {==}
    case Con{G.Inlet{x, y, from, +item, +rate}, +more}:
      +n = {L.inlets_of(more, i) : Nat}
      %Equal.sym(Bool, Nat.is_eq(item, i), False{}, none_here(Nat.is_eq(item, i), n, e)) :
        {P.counted(_, rate, L.total(List.append(&2, G.Inlet, more, rest), i)) == L.total(rest, i) : R.Rate}
      total_after(more, rest, i, none_later(Nat.is_eq(item, i), n, e))

# Other rates change no count.
def count_fit(ins: +List<G.Inlet>, us: +List<R.Rate>, +i: Nat) -> {L.inlets_of(L.refit(ins, us), i) == L.inlets_of(ins, i) : Nat}:
  match ins us:
    case Nil{} us:
      {==}
    case Con{G.Inlet{x, y, from, +item, +rate}, +rest} Nil{}:
      {==}
    case Con{G.Inlet{x, y, from, +item, +rate}, +rest} Con{u, +more}:
      Equal.cong(Nat, Nat, z => Nat.add(M.ones(Nat.is_eq(item, i)), z), L.inlets_of(L.refit(rest, more), i), L.inlets_of(rest, i), count_fit(rest, more, i))

def one_now(b: Bool, +item: Nat, +i: Nat, +e: {Nat.is_eq(item, i) == b : Bool}, +rest: +List<G.Inlet>, +rec: G.Recipe, +r: R.Rate,
  +once: M.Yes(Nat.is_eq(Nat.add(M.ones(b), L.inlets_of(rest, i)), 1n)),
  later: M.Yes(Nat.is_eq(L.inlets_of(rest, i), 1n)) -> {L.total(L.refit(rest, uses_at(rest, rec, r)), i) == L.use(Up.asks(rec, r), i) : R.Rate}) ->
    {P.counted(b, L.use(Up.asks(rec, r), item), L.total(L.refit(rest, uses_at(rest, rec, r)), i)) == L.use(Up.asks(rec, r), i) : R.Rate}:
  match b:
    case True{}:
      +ft = {L.refit(rest, uses_at(rest, rec, r)) : +List<G.Inlet>}
      +u = {L.use(Up.asks(rec, r), item) : R.Rate}
      %A.eq_of_is_eq(item, i, e) : {R.add(u, L.total(ft, i)) == L.use(Up.asks(rec, r), _) : R.Rate}
      %Equal.sym(R.Rate, L.total(ft, i), R.Rate{0n, 0n}, total_none(ft, i,
        (%Equal.sym(Nat, L.inlets_of(ft, i), L.inlets_of(rest, i), count_fit(rest, uses_at(rest, rec, r), i)) : M.Yes(Nat.is_eq(_, 0n)); once))) :
        {R.add(u, _) == u : R.Rate}
      add_nil(u)
    case False{}:
      later(once)

# An item with one inlet gets just what is used of it.
def total_one(ins: +List<G.Inlet>, +i: Nat, +rec: G.Recipe, +r: R.Rate, +once: M.Yes(Nat.is_eq(L.inlets_of(ins, i), 1n))) ->
    {L.total(L.refit(ins, uses_at(ins, rec, r)), i) == L.use(Up.asks(rec, r), i) : R.Rate}:
  match ins:
    case Nil{}:
      Empty.absurd({L.total(Nil{}, i) == L.use(Up.asks(rec, r), i) : R.Rate}, A.false_true(once))
    case Con{G.Inlet{x, y, from, +item, old}, +rest}:
      one_now(Nat.is_eq(item, i), item, i, {==}, rest, rec, r, once, e => total_one(rest, i, rec, r, e))

def ones_and(a: Bool, b: Bool) -> R.NatLe(M.ones(a && b), M.ones(a)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} b:
      {==}

def slack_le(ins: +List<G.Inlet>, +i: Nat) -> R.NatLe(L.slack(ins, i), L.inlets_of(ins, i)):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{x, y, from, +item, +rate}, +rest}:
      +a = {Nat.is_eq(item, i) : Bool}
      +b = {Bool.not(Old.full(rate)) : Bool}
      A.add_le_add(M.ones(a && b), M.ones(a), L.slack(rest, i), L.inlets_of(rest, i), ones_and(a, b), slack_le(rest, i))

# ---- Supplies ----

# One item from outside: q wants r of the goal and its budget holds what is used.
def item_ok(+ins: +List<G.Inlet>, +i: Nat, +rec: G.Recipe, +r: R.Rate, +bs: +List<R.Rate>, +some: Up.positive(L.use(Up.asks(rec, r), i)),
  +once: M.Yes(Nat.is_eq(L.inlets_of(ins, i), 1n)), +le: R.Le(L.use(Up.asks(rec, r), i), S.nth_rate(bs, i))) ->
    M.Yes(L.within(L.refit(ins, uses_at(ins, rec, r)), i, S.nth_rate(bs, i)) && L.enough(L.refit(ins, uses_at(ins, rec, r)), i, L.use(Up.asks(rec, r), i))):
  +ft = {L.refit(ins, uses_at(ins, rec, r)) : +List<G.Inlet>}
  +u = {L.use(Up.asks(rec, r), i) : R.Rate}
  +b = {S.nth_rate(bs, i) : R.Rate}
  +c = {Equal.trans(Nat, L.inlets_of(ft, i), L.inlets_of(ins, i), 1n, count_fit(ins, uses_at(ins, rec, r), i), A.eq_of_is_eq(L.inlets_of(ins, i), 1n, once)) : {L.inlets_of(ft, i) == 1n : Nat}}
  +sl = {(%c : R.NatLe(L.slack(ft, i), _); slack_le(ft, i)) : M.Yes(Nat.is_le(L.slack(ft, i), 1n))}
  %Equal.sym(Nat, L.inlets_of(ft, i), 1n, c) : M.Yes((R.is_le(L.total(ft, i), b) && B.minimal(_, b)) && (R.is_le(u, L.total(ft, i)) && (B.minimal(_, u) && Nat.is_le(L.slack(ft, i), 1n))))
  %Equal.sym(R.Rate, L.total(ft, i), u, total_one(ins, i, rec, r, once)) :
    M.Yes((R.is_le(_, b) && B.minimal(1n, b)) && (R.is_le(u, _) && (B.minimal(1n, u) && Nat.is_le(L.slack(ft, i), 1n))))
  M.joined(R.is_le(u, b) && B.minimal(1n, b), R.is_le(u, u) && (B.minimal(1n, u) && Nat.is_le(L.slack(ft, i), 1n)),
    M.joined(R.is_le(u, b), B.minimal(1n, b), le, one_least(b, raised(u, b, some, le))),
    M.joined(R.is_le(u, u), B.minimal(1n, u) && Nat.is_le(L.slack(ft, i), 1n), R.refl(u),
      M.joined(B.minimal(1n, u), Nat.is_le(L.slack(ft, i), 1n), one_least(u, some), sl)))

def supplies_one(b: Bool, +ins: +List<G.Inlet>, +i: Nat, +rec: G.Recipe, +w: R.Rate, +bs: +List<R.Rate>, +k: Nat, +want: Up.positive(w),
  +e: {L.is_input(rec, i) == b : Bool}, +once: M.Yes(Bool.not(b) || Nat.is_eq(L.inlets_of(ins, i), 1n)),
  +fit: M.Yes(Bool.not(b) || R.is_le(L.use(Up.asks(rec, w), i), S.nth_rate(bs, i)))) ->
    M.Yes(Bool.not(b) || (L.within(L.refit(ins, uses_at(ins, rec, M.share(w, k))), i, S.nth_rate(L.shares(bs, k), i)) &&
      L.enough(L.refit(ins, uses_at(ins, rec, M.share(w, k))), i, L.use(Up.asks(rec, M.share(w, k)), i)))):
  match b:
    case False{}:
      {==}
    case True{}:
      +t = {S.nth_rate(G.uses_of(rec), i) : R.Rate}
      +u = {L.times(t, w) : R.Rate}
      +c = {S.nth_rate(bs, i) : R.Rate}
      +posb = {raised(u, c, times_pos(t, w, e, want), fit) : Up.positive(c)}
      item_ok(ins, i, rec, M.share(w, k), L.shares(bs, k), times_pos(t, M.share(w, k), e, shared_pos(w, k, want)), once,
        (%Equal.sym(R.Rate, S.nth_rate(L.shares(bs, k), i), M.share(c, k), nth_shares(bs, i, k, posb)) : R.Le(L.times(t, M.share(w, k)), _);
          %Equal.sym(R.Rate, L.times(t, M.share(w, k)), M.share(u, k), times_share(t, w, k)) : R.Le(_, M.share(c, k));
          share_le(u, c, k, fit)))

def supplies(n: Nat, +i: Nat, +ins: +List<G.Inlet>, +rec: G.Recipe, +w: R.Rate, +bs: +List<R.Rate>, +k: Nat, +want: Up.positive(w),
  +once: M.Yes(each_once(n, i, ins, rec)), +fit: M.Yes(fits(n, i, L.Request{rec, w, bs}))) ->
    M.Yes(L.supplied_ok(n, i, L.refit(ins, uses_at(ins, rec, M.share(w, k))), L.split(L.Request{rec, w, bs}, k))):
  match n:
    case 0n:
      {==}
    case 1n++m:
      +a = {Bool.not(L.is_input(rec, i)) || Nat.is_eq(L.inlets_of(ins, i), 1n) : Bool}
      +b = {Bool.not(L.is_input(rec, i)) || R.is_le(L.use(Up.asks(rec, w), i), S.nth_rate(bs, i)) : Bool}
      +ft = {L.refit(ins, uses_at(ins, rec, M.share(w, k))) : +List<G.Inlet>}
      M.joined(Bool.not(L.is_input(rec, i)) || (L.within(ft, i, S.nth_rate(L.shares(bs, k), i)) && L.enough(ft, i, L.use(Up.asks(rec, M.share(w, k)), i))),
        L.supplied_ok(m, 1n+i, ft, L.split(L.Request{rec, w, bs}, k)),
        supplies_one(L.is_input(rec, i), ins, i, rec, w, bs, k, want, {==},
          M.left(a, each_once(m, 1n+i, ins, rec), once), M.left(b, fits(m, 1n+i, L.Request{rec, w, bs}), fit)),
        supplies(m, 1n+i, ins, rec, w, bs, k, want, M.right(a, each_once(m, 1n+i, ins, rec), once), M.right(b, fits(m, 1n+i, L.Request{rec, w, bs}), fit)))

# ---- Ports ----

def inlet_lower(s: Maybe<&2, G.Spot>, +rec: G.Recipe, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +u: R.Rate, +t: R.Rate, +le: R.Le(u, t),
  +h: M.Yes(L.inlet_at(s, rec, b, x, y, from, item, t))) -> M.Yes(L.inlet_at(s, rec, b, x, y, from, item, u)):
  match s:
    case None{}:
      h
    case Some{G.Spot{k, G.Tile{+blk, tx, ty, rot, set, to, links}}}:
      +p1 = {L.is_port(blk) : Bool}
      +p2 = {B.looks_out(b, x, y, from) : Bool}
      +p3 = {L.is_input(rec, item) : Bool}
      +c = {L.carries(blk) : R.Rate}
      +h1 = {M.right(p1, p2 && (p3 && R.is_le(t, c)), h) : M.Yes(p2 && (p3 && R.is_le(t, c)))}
      +h2 = {M.right(p2, p3 && R.is_le(t, c), h1) : M.Yes(p3 && R.is_le(t, c))}
      M.joined(p1, p2 && (p3 && R.is_le(u, c)), M.left(p1, p2 && (p3 && R.is_le(t, c)), h),
        M.joined(p2, p3 && R.is_le(u, c), M.left(p2, p3 && R.is_le(t, c), h1),
          M.joined(p3, R.is_le(u, c), M.left(p3, R.is_le(t, c), h2), R.trans(u, t, c, le, M.right(p3, R.is_le(t, c), h2)))))

def inlets_lower(ins: +List<G.Inlet>, +rec: G.Recipe, +tiles: +List<G.Tile>, +b: B.Bounds, +r: R.Rate, +top: R.Rate, +le: R.Le(r, top),
  +h: M.Yes(L.inlets_ok(L.refit(ins, uses_at(ins, rec, top)), rec, tiles, b))) -> M.Yes(L.inlets_ok(L.refit(ins, uses_at(ins, rec, r)), rec, tiles, b)):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, old}, +rest}:
      +s = {G.find(tiles, 0n, x, y) : Maybe<&2, G.Spot>}
      +u = {L.use(Up.asks(rec, r), item) : R.Rate}
      +t = {L.use(Up.asks(rec, top), item) : R.Rate}
      +a = {L.inlet_at(s, rec, b, x, y, from, item, t) : Bool}
      +more = {L.inlets_ok(L.refit(rest, uses_at(rest, rec, top)), rec, tiles, b) : Bool}
      M.joined(L.inlet_at(s, rec, b, x, y, from, item, u), L.inlets_ok(L.refit(rest, uses_at(rest, rec, r)), rec, tiles, b),
        inlet_lower(s, rec, b, x, y, from, item, u, t, times_le(S.nth_rate(G.uses_of(rec), item), r, top, le), M.left(a, more, h)),
        inlets_lower(rest, rec, tiles, b, r, top, le, M.right(a, more, h)))

# The inlet blocks carry what is used.
def carry(ins: +List<G.Inlet>, +rec: G.Recipe, +tiles: +List<G.Tile>, +r: R.Rate) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{G.Inlet{+x, +y, from, +item, old}, rest}:
      R.is_le(L.use(Up.asks(rec, r), item), Up.carried(G.find(tiles, 0n, x, y))) && carry(rest, rec, tiles, r)

def inlet_carries(s: Maybe<&2, G.Spot>, +rec: G.Recipe, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +u: R.Rate,
  h: M.Yes(L.inlet_at(s, rec, b, x, y, from, item, u))) -> R.Le(u, Up.carried(s)):
  match s:
    case None{}:
      Empty.absurd(R.Le(u, R.Rate{0n, 0n}), A.false_true(h))
    case Some{G.Spot{k, G.Tile{+blk, tx, ty, rot, set, to, links}}}:
      +p2 = {B.looks_out(b, x, y, from) : Bool}
      +p3 = {L.is_input(rec, item) : Bool}
      +c = {L.carries(blk) : R.Rate}
      M.right(p3, R.is_le(u, c), M.right(p2, p3 && R.is_le(u, c), M.right(L.is_port(blk), p2 && (p3 && R.is_le(u, c)), h)))

def inlets_carry(ins: +List<G.Inlet>, +rec: G.Recipe, +tiles: +List<G.Tile>, +b: B.Bounds, +r: R.Rate,
  +h: M.Yes(L.inlets_ok(L.refit(ins, uses_at(ins, rec, r)), rec, tiles, b))) -> M.Yes(carry(ins, rec, tiles, r)):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, old}, +rest}:
      +s = {G.find(tiles, 0n, x, y) : Maybe<&2, G.Spot>}
      +u = {L.use(Up.asks(rec, r), item) : R.Rate}
      +a = {L.inlet_at(s, rec, b, x, y, from, item, u) : Bool}
      +more = {L.inlets_ok(L.refit(rest, uses_at(rest, rec, r)), rec, tiles, b) : Bool}
      M.joined(R.is_le(u, Up.carried(s)), carry(rest, rec, tiles, r), inlet_carries(s, rec, b, x, y, from, item, u, M.left(a, more, h)),
        inlets_carry(rest, rec, tiles, b, r, M.right(a, more, h)))

# ---- What the outside may offer ----

# Where rs ends, the inlets bring what is used.
def complete(ins: +List<G.Inlet>, rs: +List<R.Rate>, +rec: G.Recipe, +r: R.Rate) -> +List<R.Rate>:
  match ins rs:
    case Nil{} _:
      Nil{}
    case Con{G.Inlet{x, y, from, item, old}, rest} Nil{}:
      L.use(Up.asks(rec, r), item) <> complete(rest, Nil{}, rec, r)
    case Con{i, rest} Con{c, more}:
      c <> complete(rest, more, rec, r)

def complete_nil(ins: +List<G.Inlet>, +rec: G.Recipe, +r: R.Rate) -> {uses_at(ins, rec, r) == complete(ins, Nil{}, rec, r) : +List<R.Rate>}:
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{x, y, from, +item, old}, +rest}:
      Equal.cong(+List<R.Rate>, +List<R.Rate>, z => L.use(Up.asks(rec, r), item) <> z, uses_at(rest, rec, r), complete(rest, Nil{}, rec, r), complete_nil(rest, rec, r))

def refit_nil(ins: +List<G.Inlet>) -> {L.refit(ins, Nil{}) == ins : +List<G.Inlet>}:
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{x, y, from, item, old}, rest}:
      {==}

def twice(ins: +List<G.Inlet>, rs: +List<R.Rate>, +rec: G.Recipe, +r: R.Rate) ->
    {L.refit(L.refit(ins, uses_at(ins, rec, r)), rs) == L.refit(ins, complete(ins, rs, rec, r)) : +List<G.Inlet>}:
  match ins rs:
    case Nil{} rs:
      {==}
    case Con{+i, +rest} Nil{}:
      %complete_nil(i <> rest, rec, r) : {L.refit(L.refit(i <> rest, uses_at(i <> rest, rec, r)), Nil{}) == L.refit(i <> rest, _) : +List<G.Inlet>}
      refit_nil(L.refit(i <> rest, uses_at(i <> rest, rec, r)))
    case Con{G.Inlet{+x, +y, +from, +item, old}, +rest} Con{+c, +more}:
      Equal.cong(+List<G.Inlet>, +List<G.Inlet>, z => G.Inlet{x, y, from, item, c} <> z, L.refit(L.refit(rest, uses_at(rest, rec, r)), more),
        L.refit(rest, complete(rest, more, rec, r)), twice(rest, more, rec, r))

# No inlet of before brings an item of ins.
def clear(ins: +List<G.Inlet>, +before: +List<G.Inlet>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{G.Inlet{x, y, from, item, old}, rest}:
      Nat.is_eq(L.inlets_of(before, item), 0n) && clear(rest, before)

def other_way(+a: Nat, +b: Nat, +e: {Nat.is_eq(a, b) == False{} : Bool}) -> {Nat.is_eq(b, a) == False{} : Bool}:
  A.is_eq_false_of_ne(b, a, h => A.ne_of_is_eq_false(a, b, e, Equal.sym(Nat, b, a, h)))

def clear_more(ins: +List<G.Inlet>, +before: +List<G.Inlet>, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +u: R.Rate,
  +new: M.Yes(Nat.is_eq(L.inlets_of(ins, item), 0n)), +h: M.Yes(clear(ins, before))) -> M.Yes(clear(ins, G.Inlet{x, y, from, item, u} <> before)):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{x2, y2, from2, +j, old}, +rest}:
      +n = {L.inlets_of(rest, item) : Nat}
      +c = {Nat.is_eq(L.inlets_of(before, j), 0n) : Bool}
      %Equal.sym(Bool, Nat.is_eq(item, j), False{}, other_way(j, item, none_here(Nat.is_eq(j, item), n, new))) :
        M.Yes(Nat.is_eq(Nat.add(M.ones(_), L.inlets_of(before, j)), 0n) && clear(rest, G.Inlet{x, y, from, item, u} <> before))
      M.joined(c, clear(rest, G.Inlet{x, y, from, item, u} <> before), M.left(c, clear(rest, before), h),
        clear_more(rest, before, x, y, from, item, u, none_later(Nat.is_eq(j, item), n, new), M.right(c, clear(rest, before), h)))

def clear_nil(ins: +List<G.Inlet>) -> M.Yes(clear(ins, Nil{})):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{x, y, from, item, old}, rest}:
      clear_nil(rest)

def either(a: Bool, -b: Bool, h: M.Yes(a || b)) -> M.Yes(a) | M.Yes(b):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{h}

def picked(-u: R.Rate, -c: R.Rate, h: R.Le(u, c) | R.Le(u, c)) -> R.Le(u, c):
  match h:
    case Inl{x}:
      x
    case Inr{x}:
      x

def taken(s: Maybe<&2, G.Spot>, +c: R.Rate, h: M.Yes(L.takes(s, c))) -> R.Le(c, Up.carried(s)):
  match s:
    case None{}:
      Empty.absurd(R.Le(c, R.Rate{0n, 0n}), A.false_true(h))
    case Some{G.Spot{k, G.Tile{b, x, y, rot, item, to, links}}}:
      h

# An inlet that brings c of its item alone.
def alone(+x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +c: R.Rate, +before: +List<G.Inlet>, +rest: +List<G.Inlet>,
  +a: M.Yes(Nat.is_eq(L.inlets_of(before, item), 0n)), +b: M.Yes(Nat.is_eq(L.inlets_of(rest, item), 0n))) ->
    {L.total(G.Inlet{x, y, from, item, c} <> List.append(&2, G.Inlet, before, rest), item) == c : R.Rate}:
  +tot = {L.total(List.append(&2, G.Inlet, before, rest), item) : R.Rate}
  +z = {Equal.trans(R.Rate, tot, L.total(rest, item), R.Rate{0n, 0n}, total_after(before, rest, item, a), total_none(rest, item, b)) : {tot == R.Rate{0n, 0n} : R.Rate}}
  %Equal.sym(Bool, Nat.is_eq(item, item), True{}, A.is_eq_refl(item)) : {P.counted(_, c, tot) == c : R.Rate}
  %Equal.sym(R.Rate, tot, R.Rate{0n, 0n}, z) : {R.add(c, _) == c : R.Rate}
  add_nil(c)

def full_nil(ins: +List<G.Inlet>, +rec: G.Recipe, +r: R.Rate, +tiles: +List<G.Tile>, +cs: M.Yes(carry(ins, rec, tiles, r))) ->
    Up.Enough(ins, complete(ins, Nil{}, rec, r), rec, r, tiles):
  match ins:
    case Nil{}:
      Unit{}
    case Con{G.Inlet{+x, +y, from, +item, old}, +rest}:
      +u = {L.use(Up.asks(rec, r), item) : R.Rate}
      +a = {R.is_le(u, Up.carried(G.find(tiles, 0n, x, y))) : Bool}
      ((R.refl(u), M.left(a, carry(rest, rec, tiles, r), cs)), full_nil(rest, rec, r, tiles, M.right(a, carry(rest, rec, tiles, r), cs)))

# Whatever is offered to the print made for r, each inlet gets what r uses.
def full_all(ins: +List<G.Inlet>, rs: +List<R.Rate>, +before: +List<G.Inlet>, +rec: G.Recipe, +r: R.Rate, +tiles: +List<G.Tile>, +bs: +List<R.Rate>,
  +one: M.Yes(lone(ins)), +cl: M.Yes(clear(ins, before)), +cs: M.Yes(carry(ins, rec, tiles, r)),
  +ok: M.Yes(L.offer(L.refit(ins, uses_at(ins, rec, r)), rs, before, tiles, L.Request{rec, r, bs}))) ->
    Up.Enough(ins, complete(ins, rs, rec, r), rec, r, tiles):
  match ins rs:
    case Nil{} rs:
      Unit{}
    case Con{+i, +rest} Nil{}:
      full_nil(i <> rest, rec, r, tiles, cs)
    case Con{G.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+c, +more}:
      +u = {L.use(Up.asks(rec, r), item) : R.Rate}
      +ft = {L.refit(rest, uses_at(rest, rec, r)) : +List<G.Inlet>}
      +s = {G.find(tiles, 0n, x, y) : Maybe<&2, G.Spot>}
      +sum = {L.total(G.Inlet{x, y, from, item, c} <> List.append(&2, G.Inlet, before, ft), item) : R.Rate}
      +new = {G.Inlet{x, y, from, item, u} <> before : +List<G.Inlet>}
      +tail = {L.offer(ft, more, new, tiles, L.Request{rec, r, bs}) : Bool}
      +q1 = {L.takes(s, c) : Bool}
      +q2 = {R.is_le(u, c) || R.is_le(u, sum) : Bool}
      +k1 = {Nat.is_eq(L.inlets_of(rest, item), 0n) : Bool}
      +k2 = {Nat.is_eq(L.inlets_of(before, item), 0n) : Bool}
      +k3 = {R.is_le(u, Up.carried(s)) : Bool}
      +no = {M.left(k1, lone(rest), one) : M.Yes(k1)}
      +nof = {(%Equal.sym(Nat, L.inlets_of(ft, item), L.inlets_of(rest, item), count_fit(rest, uses_at(rest, rec, r), item)) : M.Yes(Nat.is_eq(_, 0n)); no) : M.Yes(Nat.is_eq(L.inlets_of(ft, item), 0n))}
      +get = {(%alone(x, y, from, item, c, before, ft, M.left(k2, clear(rest, before), cl), nof) : M.Yes(R.is_le(u, c) || R.is_le(u, _));
        M.left(q2, tail, M.right(q1, q2 && tail, ok))) : M.Yes(R.is_le(u, c) || R.is_le(u, c))}
      ((picked(u, c, either(R.is_le(u, c), R.is_le(u, c), get)), taken(s, c, M.left(q1, q2 && tail, ok))),
        full_all(rest, more, new, rec, r, tiles, bs, M.right(k1, lone(rest), one),
          clear_more(rest, before, x, y, from, item, u, no, M.right(k2, clear(rest, before), cl)),
          M.right(k3, carry(rest, rec, tiles, r), cs), M.right(q2, tail, M.right(q1, q2 && tail, ok))))

# ---- From one copy to n ----

# (a * b) * n = a * (n * b)
def turn(+a: Nat, +n: Nat, +b: Nat) -> {Nat.mul(a, Nat.mul(n, b)) == Nat.mul(Nat.mul(a, b), n) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.mul(a, b), n), Nat.mul(a, Nat.mul(b, n)), A.mul_assoc(a, b, n)) : {Nat.mul(a, Nat.mul(n, b)) == _ : Nat}
  Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(n, b), Nat.mul(b, n), A.mul_comm(n, b))

def copies_eq(+n: Nat, +b: Nat, +g: Nat) -> {Nat.mul(Nat.mul(60n, Nat.mul(n, b)), Nat.mul(1n, g)) == Nat.mul(Nat.mul(60n, b), Nat.mul(n, g)) : Nat}:
  +k = {60n : Nat}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.add_zero(g)) : {Nat.mul(Nat.mul(k, Nat.mul(n, b)), _) == Nat.mul(Nat.mul(k, b), Nat.mul(n, g)) : Nat}
  %Equal.sym(Nat, Nat.mul(k, Nat.mul(n, b)), Nat.mul(Nat.mul(k, b), n), turn(k, n, b)) : {Nat.mul(_, g) == Nat.mul(Nat.mul(k, b), Nat.mul(n, g)) : Nat}
  A.mul_assoc(Nat.mul(k, b), n, g)

def copies_sum(+a: Nat, +p: Nat, +j: Nat, +t: Nat, +g: Nat, +c: Nat,
  +h: I.covers(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(60n, Nat.mul(1n+j, 1n+p)), Nat.mul(1n, g)), c))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n+j, g)), c)):
  %copies_eq(1n+j, 1n+p, g) : I.covers(Nat.mul(a, t), Nat.add(_, c))
  h

# One copy that makes its share up to a constant: n copies make it all.
def shared_sure(~out: G.Live -> Nat, w: R.Rate, +j: Nat, +gs: +List<R.Rate>, x: G.Live, h: L.sure_from(~out, R.per_tick(M.share(w, j)), 1n, gs, x)) ->
    L.sure_from(~out, R.per_tick(w), 1n+j, gs, x):
  match w x:
    case R.Rate{+a, +p} G.Live{+m, +s}:
      (+c, f) = h
      (c, +v => fair => copies_sum(a, p, j, S.ticks(v), L.gained(~out, v, m, s), c, f(v, fair)))

def shared_works(ts: +List<G.Toil>, +w: R.Rate, +j: Nat, +gs: +List<R.Rate>, +y: G.Live, h: L.Works(ts, M.share(w, j), 1n, gs, y)) -> L.Works(ts, w, 1n+j, gs, y):
  match ts:
    case Nil{}:
      h
    case Con{G.Toil{+name, +ticks}, +rest}:
      (a, b) = h
      (shared_sure(~(z => L.work(z)), L.times(ticks, w), j, gs, G.aim(name, y),
        (%times_share(ticks, w, j) : L.sure_from(~(z => L.work(z)), R.per_tick(_), 1n, gs, G.aim(name, y)); a)),
        shared_works(rest, w, j, gs, y, b))

def shared_floats(ts: +List<G.Toil>, +w: R.Rate, +j: Nat, +gs: +List<R.Rate>, +y: G.Live, h: L.Floats(ts, M.share(w, j), 1n, gs, y)) -> L.Floats(ts, w, 1n+j, gs, y):
  match ts:
    case Nil{}:
      shared_sure(~G.report, w, j, gs, y, h)
    case Con{+t, +rest}:
      shared_works(t <> rest, w, j, gs, y, h)

def shared_steady(+rec: G.Recipe, +w: R.Rate, +j: Nat, +gs: +List<R.Rate>, +x: G.Live, +y: G.Live, h: L.Steady(rec, M.share(w, j), 1n, gs, x, y)) ->
    L.Steady(rec, w, 1n+j, gs, x, y):
  (a, b) = h
  (shared_sure(~G.report, w, j, gs, x, a), shared_floats(G.toils_of(rec), w, j, gs, y, b))

# ---- The law for copies ----

def legal_copies(+rec: G.Recipe, p: Up.Print, +top: R.Rate, core: Core(rec, p, top), still: Placed(rec, p), +w: R.Rate, +bs: +List<R.Rate>, +k: Nat,
  +want: Up.positive(w), +fit: Fits(L.Request{rec, w, bs}), +le: R.Le(M.share(w, k), top)) ->
    M.Yes(L.legal(made(rec, p, M.share(w, k)), L.split(L.Request{rec, w, bs}, k))):
  match p:
    case Up.Print{area, cost, G.Design{G.Layout{+wd, +ht, +tiles}, +ins, +outs, +grid}}:
      (+known, c1) = core
      (+ports, c2) = c1
      (+once, one) = c2
      +r = {M.share(w, k) : R.Rate}
      +b = {L.bounds(tiles) : B.Bounds}
      +q = {L.split(L.Request{rec, w, bs}, k) : L.Request}
      +fr = {L.refit(ins, uses_at(ins, rec, r)) : +List<G.Inlet>}
      +ft = {L.refit(ins, uses_at(ins, rec, top)) : +List<G.Inlet>}
      +d = {G.Design{G.Layout{wd, ht, tiles}, fr, outs, grid} : G.Design}
      +a1 = {B.box_ok(b) : Bool}
      +a2 = {Nat.is_lt(0n, L.makers(tiles)) : Bool}
      +a3 = {B.some_outlet(outs) : Bool}
      +a4 = {L.inlets_ok(ft, rec, tiles, b) : Bool}
      +n4 = {L.inlets_ok(fr, rec, tiles, b) : Bool}
      +a5 = {L.outlets_ok(outs, tiles, b) && ((B.some_link(grid) || Bool.not(L.needs_power(tiles))) && (P.distinct(grid) && L.all_nodes(grid, tiles))) : Bool}
      +h1 = {M.right(a1, a2 && (a3 && (a4 && a5)), ports) : M.Yes(a2 && (a3 && (a4 && a5)))}
      +h2 = {M.right(a2, a3 && (a4 && a5), h1) : M.Yes(a3 && (a4 && a5))}
      +h3 = {M.right(a3, a4 && a5, h2) : M.Yes(a4 && a5)}
      +pk = {M.joined(a1, a2 && (a3 && (n4 && a5)), M.left(a1, a2 && (a3 && (a4 && a5)), ports),
        M.joined(a2, a3 && (n4 && a5), M.left(a2, a3 && (a4 && a5), h1),
          M.joined(a3, n4 && a5, M.left(a3, a4 && a5, h2),
            M.joined(n4, a5, inlets_lower(ins, rec, tiles, b, r, top, le, M.left(a4, a5, h3)), M.right(a4, a5, h3))))) : M.Yes(L.ports_ok(d, q))}
      M.joined(L.all_known(tiles, rec) && G.placed(d), L.ports_ok(d, q) && L.supplied_ok(G.kinds_of(rec), 0n, fr, q),
        M.joined(L.all_known(tiles, rec), G.placed(d), known, still(r)),
        M.joined(L.ports_ok(d, q), L.supplied_ok(G.kinds_of(rec), 0n, fr, q), pk,
          supplies(G.kinds_of(rec), 0n, ins, rec, w, bs, k, want, once, fit)))

# What every offer to the print comes to: the print with other rates that are enough.
def offered(+rec: G.Recipe, p: Up.Print, +top: R.Rate, core: Core(rec, p, top), +r: R.Rate, +bs: +List<R.Rate>, +le: R.Le(r, top), +rs: +List<R.Rate>,
  +ok: M.Yes(L.offers(made(rec, p, r), rs, L.Request{rec, r, bs}))) ->
    M.Both({L.supplied(made(rec, p, r), rs) == L.supplied(Up.base_of(p), complete(L.inlets(Up.base_of(p)), rs, rec, r)) : G.Design},
      Up.Enough(L.inlets(Up.base_of(p)), complete(L.inlets(Up.base_of(p)), rs, rec, r), rec, r, G.tiles_of(Up.base_of(p)))):
  match p:
    case Up.Print{area, cost, G.Design{G.Layout{+wd, +ht, +tiles}, +ins, +outs, +grid}}:
      (+known, c1) = core
      (+ports, c2) = c1
      (+once, one) = c2
      +b = {L.bounds(tiles) : B.Bounds}
      +a1 = {B.box_ok(b) : Bool}
      +a2 = {Nat.is_lt(0n, L.makers(tiles)) : Bool}
      +a3 = {B.some_outlet(outs) : Bool}
      +a4 = {L.inlets_ok(L.refit(ins, uses_at(ins, rec, top)), rec, tiles, b) : Bool}
      +a5 = {L.outlets_ok(outs, tiles, b) && ((B.some_link(grid) || Bool.not(L.needs_power(tiles))) && (P.distinct(grid) && L.all_nodes(grid, tiles))) : Bool}
      +io = {M.left(a4, a5, M.right(a3, a4 && a5, M.right(a2, a3 && (a4 && a5), M.right(a1, a2 && (a3 && (a4 && a5)), ports)))) : M.Yes(a4)}
      (Equal.cong(+List<G.Inlet>, G.Design, z => G.Design{G.Layout{wd, ht, tiles}, z, outs, grid}, L.refit(L.refit(ins, uses_at(ins, rec, r)), rs),
          L.refit(ins, complete(ins, rs, rec, r)), twice(ins, rs, rec, r)),
        full_all(ins, rs, Nil{}, rec, r, tiles, bs, one, clear_nil(ins), inlets_carry(ins, rec, tiles, b, r, inlets_lower(ins, rec, tiles, b, r, top, le, io)), ok))

def keeps_go(+rec: G.Recipe, +p: Up.Print, +top: R.Rate, claim: Up.AnyUp(rec, p, top), +r: R.Rate, +some: Up.positive(r), +le: R.Le(r, top),
  +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck,
  a: M.Both({L.supplied(made(rec, p, r), rs) == L.supplied(Up.base_of(p), complete(L.inlets(Up.base_of(p)), rs, rec, r)) : G.Design},
    Up.Enough(L.inlets(Up.base_of(p)), complete(L.inlets(Up.base_of(p)), rs, rec, r), rec, r, G.tiles_of(Up.base_of(p)))),
  b: M.Both({L.supplied(made(rec, p, r), gs) == L.supplied(Up.base_of(p), complete(L.inlets(Up.base_of(p)), gs, rec, r)) : G.Design},
    Up.Enough(L.inlets(Up.base_of(p)), complete(L.inlets(Up.base_of(p)), gs, rec, r), rec, r, G.tiles_of(Up.base_of(p)))),
  +su: M.Yes(L.suits(L.inlets(L.supplied(made(rec, p, r), rs)), L.inlets(L.supplied(made(rec, p, r), gs))))) ->
    L.Steady(rec, r, 1n, L.asked(L.supplied(made(rec, p, r), gs)), L.start(G.Job{rec, L.supplied(made(rec, p, r), rs), M.Nominal{}, l}),
      L.start(G.Job{rec, L.supplied(made(rec, p, r), rs), M.Float{}, l})):
  (+e, +en) = a
  (+f, +gn) = b
  +cs = {complete(L.inlets(Up.base_of(p)), rs, rec, r) : +List<R.Rate>}
  +ds = {complete(L.inlets(Up.base_of(p)), gs, rec, r) : +List<R.Rate>}
  +dr = {L.supplied(made(rec, p, r), rs) : G.Design}
  +dg = {L.supplied(made(rec, p, r), gs) : G.Design}
  +br = {L.supplied(Up.base_of(p), cs) : G.Design}
  +bg = {L.supplied(Up.base_of(p), ds) : G.Design}
  %Equal.sym(G.Design, dr, br, e) : L.Steady(rec, r, 1n, L.asked(dg), L.start(G.Job{rec, _, M.Nominal{}, l}), L.start(G.Job{rec, _, M.Float{}, l}))
  %Equal.sym(G.Design, dg, bg, f) : L.Steady(rec, r, 1n, L.asked(_), Up.begin(rec, p, cs, M.Nominal{}, l), Up.begin(rec, p, cs, M.Float{}, l))
  claim(r, some, le, cs, en, ds, gn, (%e : M.Yes(L.suits(L.inlets(_), L.inlets(bg))); %f : M.Yes(L.suits(L.inlets(dr), L.inlets(_))); su), l)

def keeps_copies(+rec: G.Recipe, +p: Up.Print, +top: R.Rate, +core: Core(rec, p, top), claim: Up.AnyUp(rec, p, top), +w: R.Rate, +bs: +List<R.Rate>,
  +j: Nat, +want: Up.positive(w), +le: R.Le(M.share(w, j), top)) ->
    @rs:+List<R.Rate> -> @gs:+List<R.Rate> ->
      M.Yes(L.offers(made(rec, p, M.share(w, j)), rs, L.split(L.Request{rec, w, bs}, j))) -> M.Yes(L.offers(made(rec, p, M.share(w, j)), gs, L.split(L.Request{rec, w, bs}, j))) ->
      M.Yes(L.suits(L.inlets(L.supplied(made(rec, p, M.share(w, j)), rs)), L.inlets(L.supplied(made(rec, p, M.share(w, j)), gs)))) -> @l:B.Luck ->
        L.holds(L.Request{rec, w, bs}, 1n+j, L.supplied(made(rec, p, M.share(w, j)), rs), L.asked(L.supplied(made(rec, p, M.share(w, j)), gs)), l):
  +r = {M.share(w, j) : R.Rate}
  +rs => +gs => +oa => +ob => +su => +l =>
    shared_steady(rec, w, j, L.asked(L.supplied(made(rec, p, r), gs)), L.start(G.Job{rec, L.supplied(made(rec, p, r), rs), M.Nominal{}, l}),
      L.start(G.Job{rec, L.supplied(made(rec, p, r), rs), M.Float{}, l}),
      keeps_go(rec, p, top, claim, r, shared_pos(w, j, want), le, rs, gs, l,
        offered(rec, p, top, core, r, L.shares(bs, j), le, rs, oa), offered(rec, p, top, core, r, L.shares(bs, j), le, gs, ob), su))

def pred_of(j: Nat) -> {j == Nat.sub(1n+j, 1n) : Nat}:
  match j:
    case 0n:
      {==}
    case 1n+k:
      {==}

def work_copies(+rec: G.Recipe, +p: Up.Print, +top: R.Rate, +core: Core(rec, p, top), still: Placed(rec, p), claim: Up.AnyUp(rec, p, top),
  +w: R.Rate, +bs: +List<R.Rate>, n: Nat, +want: Up.positive(w), +fit: Fits(L.Request{rec, w, bs}), +enough: Shared(L.Request{rec, w, bs}, n, top)) ->
    L.works(L.Request{rec, w, bs}, design_of(p, L.Request{rec, w, bs}, n), n):
  match n:
    case 0n:
      Empty.absurd(L.works(L.Request{rec, w, bs}, design_of(p, L.Request{rec, w, bs}, 0n), 0n), no_copy(w, top, want, enough))
    case 1n++j:
      +q = {L.Request{rec, w, bs} : L.Request}
      +le = {share_top(w, top, j, enough) : R.Le(M.share(w, j), top)}
      %pred_of(j) : M.Yes(L.legal(made(rec, p, M.share(w, _)), L.split(q, _))) &
        (@rs:+List<R.Rate> -> @gs:+List<R.Rate> -> M.Yes(L.offers(made(rec, p, M.share(w, _)), rs, L.split(q, _))) -> M.Yes(L.offers(made(rec, p, M.share(w, _)), gs, L.split(q, _))) ->
          M.Yes(L.suits(L.inlets(L.supplied(made(rec, p, M.share(w, _)), rs)), L.inlets(L.supplied(made(rec, p, M.share(w, _)), gs)))) -> @l:B.Luck ->
            L.holds(q, 1n+j, L.supplied(made(rec, p, M.share(w, _)), rs), L.asked(L.supplied(made(rec, p, M.share(w, _)), gs)), l))
      (legal_copies(rec, p, top, core, still, w, bs, j, want, fit, le), keeps_copies(rec, p, top, core, claim, w, bs, j, want, le))

# Any print with one inlet for each item from outside that keeps up at every
# rate up to top: enough copies of it meet the official law, for every request
# that wants something and has the items for it.
law copies_work:
  for +p: Up.Print
  for +top: R.Rate
  for +q: L.Request
  for +core: Core(L.recipe_of(q), p, top)
  for still: Placed(L.recipe_of(q), p)
  for claim: Up.AnyUp(L.recipe_of(q), p, top)
  for +n: Nat
  for +want: Up.positive(L.wanted_of(q))
  for +fit: Fits(q)
  for +enough: Shared(q, n, top)
  L.works(q, design_of(p, q, n), n)

def copies_work(p, top, q, core, still, claim, n, want, fit, enough):
  match q:
    case L.Request{+rec, +w, +bs}:
      work_copies(rec, p, top, core, still, claim, w, bs, n, want, fit, enough)
