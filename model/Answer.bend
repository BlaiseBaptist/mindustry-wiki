import Base
import ./Best.bend as Best
import ./Machine.bend as M
import ./Msch.bend as Msch
import ./Rate.bend as R
import ./Runs.bend as Runs
import ./Seed.bend as Seed
import ./Supply.bend as Supply

# Best.best without Best.Seed(): the seed is decided for each request. When
# each copy gets exactly 1.5 coal and 3 sand per second, Seed.seed_exact gives
# it without simulating; otherwise Seed.seed finds the cycle. If the 4x2 print
# fails at Best.copies(q), the answer says so (Stuck) instead of guessing.

def Stuck(+q: R.Request) -> Type:
  Supply.Fits(q) & (Runs.runs(q, Best.oven(), Best.copies(q)) -> Empty)

# The copy count of an answer.
def count(-q: R.Request, a: Best.Answer(q)) -> Nat:
  (x, n, rest) = a
  n

# An answer whose count is Best.copies(q).
def Counted(+q: R.Request) -> Type:
  &a:Best.Answer(q) -> {count(q, a) == Best.copies(q) : Nat}

# Deciding Exact
# --------------

def eq_if(ok: Bool, +a: Nat, +b: Nat, e: {Nat.is_eq(a, b) == ok : Bool}) -> Maybe<{a == b : Nat}>:
  match ok:
    case True{}:
      Some{M.nat_sound(a, b, e)}
    case False{}:
      None{}

def eq_dec(+a: Nat, +b: Nat) -> Maybe<{a == b : Nat}>:
  eq_if(Nat.is_eq(a, b), a, b, {==})

def all4(-cn: Nat, -cp: Nat, -sn: Nat, -sp: Nat, -k: Nat, +jc: Nat, +js: Nat,
  m1: Maybe<{cn == Nat.mul(3n, 1n+jc) : Nat}>, m2: Maybe<{Nat.mul(1n+k, 1n+cp) == Nat.mul(2n, 1n+jc) : Nat}>,
  m3: Maybe<{sn == Nat.mul(3n, 1n+js) : Nat}>, m4: Maybe<{Nat.mul(1n+k, 1n+sp) == 1n+js : Nat}>, -w: R.Rate) ->
    Maybe<Seed.Exact(R.Request{w, R.Rate{cn, cp}, R.Rate{sn, sp}}, 1n+k)>:
  match m1 m2 m3 m4:
    case Some{e1} Some{e2} Some{e3} Some{e4}:
      Some{(jc, js, e1, e2, e3, e4)}
    case _ _ _ _:
      None{}

# The only candidates: jc = cn / 3 - 1 and js = n (1 + sp) - 1.
def exact_with(-w: R.Rate, +cn: Nat, +cp: Nat, +sn: Nat, +sp: Nat, +k: Nat, +jc: Nat, +js: Nat) ->
    Maybe<Seed.Exact(R.Request{w, R.Rate{cn, cp}, R.Rate{sn, sp}}, 1n+k)>:
  all4(cn, cp, sn, sp, k, jc, js, eq_dec(cn, Nat.mul(3n, 1n+jc)), eq_dec(Nat.mul(1n+k, 1n+cp), Nat.mul(2n, 1n+jc)),
    eq_dec(sn, Nat.mul(3n, 1n+js)), eq_dec(Nat.mul(1n+k, 1n+sp), 1n+js), w)

def exact(+q: R.Request, +n: Nat) -> Maybe<Seed.Exact(q, n)>:
  match q n:
    case R.Request{w, R.Rate{+cn, +cp}, R.Rate{+sn, +sp}} 1n++k:
      exact_with(w, cn, cp, sn, sp, k, Nat.sub(Nat.div(cn, 3n), 1n), Nat.sub(Nat.mul(1n+k, 1n+sp), 1n))
    case R.Request{w, c, s} 0n:
      None{}

# The seed
# --------

def decided(+q: R.Request, fits: Supply.Fits(q),
    d: Runs.runs(q, Best.oven(), Best.copies(q)) | (Runs.runs(q, Best.oven(), Best.copies(q)) -> Empty)) ->
    Runs.runs(q, Best.oven(), Best.copies(q)) | Stuck(q):
  match d:
    case Inl{works}:
      Inl{works}
    case Inr{no}:
      Inr{(fits, no)}

def tried(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, fits: Supply.Fits(Best.ask(a, p, c, s)),
    m: Maybe<Seed.Exact(Best.ask(a, p, c, s), Best.copies(Best.ask(a, p, c, s)))>) ->
    Runs.runs(Best.ask(a, p, c, s), Best.oven(), Best.copies(Best.ask(a, p, c, s))) | Stuck(Best.ask(a, p, c, s)):
  match m:
    case Some{ex}:
      Inl{Seed.seed_exact(Best.ask(a, p, c, s), {==}, fits, Best.copies(Best.ask(a, p, c, s)), Best.least(a, p, c, s), ex)}
    case None{}:
      decided(Best.ask(a, p, c, s), fits, Seed.seed(Best.ask(a, p, c, s), Best.copies(Best.ask(a, p, c, s))))

# n copies of the 4x2 print, or the proof that it is stuck.
def seeded(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, fits: Supply.Fits(Best.ask(a, p, c, s))) ->
    Runs.runs(Best.ask(a, p, c, s), Best.oven(), Best.copies(Best.ask(a, p, c, s))) | Stuck(Best.ask(a, p, c, s)):
  tried(a, p, c, s, fits, exact(Best.ask(a, p, c, s), Best.copies(Best.ask(a, p, c, s))))

# Best.enough with the seed as an argument.
def built(one_oven: Best.OneOven(), bound: Best.TrialBound(), +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate,
    works: Runs.runs(Best.ask(a, p, c, s), Best.oven(), Best.copies(Best.ask(a, p, c, s)))) ->
    Counted(Best.ask(a, p, c, s)):
  +n = Best.copies(Best.ask(a, p, c, s))
  (Best.answer(Best.ask(a, p, c, s), Best.oven(), n, Best.ceil_pos(Nat.mul(1n+a, 40n), Best.tick(p), {==}), {==}, {==}, {==},
    works,
    +y => +k => pk => ok => w =>
      Best.rival_print(one_oven, bound, Best.ask(a, p, c, s), {==}, n, +m => e => Best.least_of(a, p, c, s, m, e), k,
        Msch.decode(y), w)), {==})

def served(one_oven: Best.OneOven(), bound: Best.TrialBound(), +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate,
    r: Runs.runs(Best.ask(a, p, c, s), Best.oven(), Best.copies(Best.ask(a, p, c, s))) | Stuck(Best.ask(a, p, c, s))) ->
    Counted(Best.ask(a, p, c, s)) | (Best.Unserved(Best.ask(a, p, c, s)) | Stuck(Best.ask(a, p, c, s))):
  match r:
    case Inl{works}:
      Inl{built(one_oven, bound, a, p, c, s, works)}
    case Inr{stuck}:
      Inr{Inr{stuck}}

def positive(one_oven: Best.OneOven(), bound: Best.TrialBound(), +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate,
    o: Supply.Fits(Best.ask(a, p, c, s)) | Supply.Refuted(Best.ask(a, p, c, s))) ->
    Counted(Best.ask(a, p, c, s)) | (Best.Unserved(Best.ask(a, p, c, s)) | Stuck(Best.ask(a, p, c, s))):
  match o:
    case Inl{fits}:
      served(one_oven, bound, a, p, c, s, seeded(a, p, c, s, fits))
    case Inr{no}:
      Inr{Inl{Best.unserved(Best.ask(a, p, c, s), no)}}

def decide(one_oven: Best.OneOven(), bound: Best.TrialBound(), +q: R.Request) ->
    Counted(q) | (Best.Unserved(q) | Stuck(q)):
  match q:
    case R.Request{R.Rate{0n, +p}, +c, +s}:
      Inl{(Best.zero(p, c, s), {==})}
    case R.Request{R.Rate{1n+a, +p}, +c, +s}:
      positive(one_oven, bound, a, p, c, s, Supply.possible(Best.ask(a, p, c, s)))

def forget(-q: R.Request, r: Counted(q) | (Best.Unserved(q) | Stuck(q))) -> Best.Answer(q) | (Best.Unserved(q) | Stuck(q)):
  match r:
    case Inl{c}:
      (a, e) = c
      Inl{a}
    case Inr{o}:
      Inr{o}

# The theorem
# -----------

# For every request: the best file and copy count, or a proof that nothing
# serves it, or a proof that the request fits the supply but the 4x2 print
# does not run at Best.copies(q). No assumption about the rates.
law answer:
  for one_oven: Best.OneOven()
  for bound: Best.TrialBound()
  for +q: R.Request
  Best.Answer(q) | (Best.Unserved(q) | Stuck(q))

def answer(one_oven, bound, q):
  forget(q, decide(one_oven, bound, q))

def Count(-q: R.Request, r: Best.Answer(q) | (Best.Unserved(q) | Stuck(q))) -> Type:
  match r:
    case Inl{a}:
      {count(q, a) == Best.copies(q) : Nat}
    case Inr{o}:
      Unit

def forget_count(-q: R.Request, r: Counted(q) | (Best.Unserved(q) | Stuck(q))) -> Count(q, forget(q, r)):
  match r:
    case Inl{c}:
      (a, e) = c
      e
    case Inr{o}:
      Unit{}

# Every answer `answer` gives has Best.copies(q) copies.
law counted:
  for one_oven: Best.OneOven()
  for bound: Best.TrialBound()
  for +q: R.Request
  Count(q, answer(one_oven, bound, q))

def counted(one_oven, bound, q):
  forget_count(q, decide(one_oven, bound, q))
