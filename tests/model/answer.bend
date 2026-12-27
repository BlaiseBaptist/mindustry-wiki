import Base
import ../../model/Answer.bend as Ans
import ../../model/Best.bend as Best
import ../../model/Rate.bend as R
import ../../model/Runs.bend as Runs
import ../../model/Seed.bend as Seed
import ../../model/Supply.bend as Supply

# Checked by --verdict: which path `answer` takes on concrete requests, with
# the two facts Best takes as arguments left abstract. Running this file
# compiles main, which decides the seed for requests off the exact path.

def q15() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def q336() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def q224() -> R.Request:
  R.Request{R.Rate{2n, 0n}, R.Rate{2n, 0n}, R.Rate{4n, 0n}}

def q1() -> R.Request:
  R.Request{R.Rate{1n, 0n}, R.Rate{1n, 0n}, R.Rate{2n, 0n}}

def is_some(-A: Type, m: Maybe<A>) -> Bool:
  match m:
    case Some{x}:
      True{}
    case None{}:
      False{}

def kind(-q: R.Request, r: Best.Answer(q) | (Best.Unserved(q) | Ans.Stuck(q))) -> Nat:
  match r:
    case Inl{a}:
      1n
    case Inr{Inl{u}}:
      0n
    case Inr{Inr{s}}:
      2n

# Each copy gets exactly 1.5 coal and 3 sand: the decision finds the witnesses.
def exact15() -> {is_some(Seed.Exact(q15(), 1n), Ans.exact(q15(), Best.copies(q15()))) == True{} : Bool}:
  {==}

def exact336() -> {is_some(Seed.Exact(q336(), 2n), Ans.exact(q336(), Best.copies(q336()))) == True{} : Bool}:
  {==}

# 2/2/4 on 2 copies feeds each 1 coal/s: not exact, so it goes to Seed.seed.
def inexact224() -> {is_some(Seed.Exact(q224(), 2n), Ans.exact(q224(), Best.copies(q224()))) == False{} : Bool}:
  {==}

def copies() -> {Best.copies(q15()) == 1n : Nat}:
  {==}

def copies336() -> {Best.copies(q336()) == 2n : Nat}:
  {==}

# The exact requests are answered without simulation, and the kernel checks it.
def answered15(one_oven: Best.OneOven(), bound: Best.TrialBound()) ->
    {kind(q15(), Ans.answer(one_oven, bound, q15())) == 1n : Nat}:
  {==}

def answered336(one_oven: Best.OneOven(), bound: Best.TrialBound()) ->
    {kind(q336(), Ans.answer(one_oven, bound, q336())) == 1n : Nat}:
  {==}

def counted336(one_oven: Best.OneOven(), bound: Best.TrialBound()) ->
    Ans.Count(q336(), Ans.answer(one_oven, bound, q336())):
  Ans.counted(one_oven, bound, q336())

# Too little coal: nothing serves it.
def short(one_oven: Best.OneOven(), bound: Best.TrialBound()) ->
    {kind(R.Request{R.Rate{3n, 0n}, R.Rate{1n, 0n}, R.Rate{6n, 0n}},
      Ans.answer(one_oven, bound, R.Request{R.Rate{3n, 0n}, R.Rate{1n, 0n}, R.Rate{6n, 0n}})) == 0n : Nat}:
  {==}

# No silicon: one conveyor.
def none(one_oven: Best.OneOven(), bound: Best.TrialBound()) ->
    {kind(R.Request{R.Rate{0n, 0n}, R.Rate{1n, 0n}, R.Rate{6n, 0n}},
      Ans.answer(one_oven, bound, R.Request{R.Rate{0n, 0n}, R.Rate{1n, 0n}, R.Rate{6n, 0n}})) == 1n : Nat}:
  {==}

# ---- Compiled: the seed by simulation ----

def run_kind(-q: R.Request, r: Runs.runs(q, Best.oven(), Best.copies(q)) | Ans.Stuck(q)) -> Nat:
  match r:
    case Inl{w}:
      1n
    case Inr{x}:
      2n

# 1: the 4x2 runs at Best.copies; 2: stuck; 0: the supply is short.
def seeded_kind(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate,
    o: Supply.Fits(Best.ask(a, p, c, s)) | Supply.Refuted(Best.ask(a, p, c, s))) -> Nat:
  match o:
    case Inl{fits}:
      run_kind(Best.ask(a, p, c, s), Ans.seeded(a, p, c, s, fits))
    case Inr{no}:
      0n

def seed_kind(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate) -> Nat:
  seeded_kind(a, p, c, s, Supply.possible(Best.ask(a, p, c, s)))

def expect.if(ok: Bool, +name: String, +want: Nat, +got: Nat) -> IO(Unit):
  match ok:
    case True{}:
      IO.print(name ++ ": " ++ Nat.show(got))
    case False{}:
      IO.die(Unit, 1, name ++ ": expected " ++ Nat.show(want) ++ ", got " ++ Nat.show(got))

def expect(+name: String, +want: Nat, +got: Nat) -> IO(Unit):
  expect.if(Nat.is_eq(want, got), name, want, got)

def main() -> IO(Unit):
  do IO<Unit>:
    expect("1.5/1.5/3 (exact path)", 1n, seed_kind(2n, 1n, R.Rate{3n, 1n}, R.Rate{3n, 0n}))
    expect("2/2/4 (simulated)", 1n, seed_kind(1n, 0n, R.Rate{2n, 0n}, R.Rate{4n, 0n}))
    expect("1/1/2 (simulated)", 1n, seed_kind(0n, 0n, R.Rate{1n, 0n}, R.Rate{2n, 0n}))
    expect("7/5 7/5 14/5 (simulated)", 1n, seed_kind(6n, 4n, R.Rate{7n, 4n}, R.Rate{14n, 4n}))
    expect("3/2 50 50 (simulated)", 1n, seed_kind(2n, 1n, R.Rate{50n, 0n}, R.Rate{50n, 0n}))
    expect("3 1 6 (short)", 0n, seed_kind(2n, 0n, R.Rate{1n, 0n}, R.Rate{6n, 0n}))
