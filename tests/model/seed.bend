import Base
import ../../model/Arith.bend as A
import ../../model/Best.bend as Best
import ../../model/Game.bend as G
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Runs.bend as Runs
import ../../model/Seed.bend as Seed
import ../../model/Service.bend as V

# Checked by --verdict: seed_exact on two concrete requests, one copy and two.
# Running this file compiles main, which decides 1.5/1.5/3 with n = 1 and
# 2/2/4 with n = 2 by finding each cycle, and exits with an error if either
# is refused.

def q15() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def q3() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def q2() -> R.Request:
  R.Request{R.Rate{2n, 0n}, R.Rate{2n, 0n}, R.Rate{4n, 0n}}

def least1(m: Nat, e: Best.Enough(q15(), m)) -> Best.Yes(Nat.is_le(1n, m)):
  match m:
    case 0n:
      Empty.absurd(Best.Yes(Nat.is_le(1n, 0n)), Seed.no_copies(e))
    case 1n+p:
      A.zero_le(p)

def one_copy() -> Runs.runs(q15(), Best.oven(), 1n):
  Seed.seed_exact(q15(), {==}, ({==}, {==}), 1n, ({==}, ({==}, m => e => least1(m, e))),
    (0n, 0n, {==}, {==}, {==}, {==}))

def least2(m: Nat, e: Best.Enough(q3(), m)) -> Best.Yes(Nat.is_le(2n, m)):
  match m:
    case 0n:
      Empty.absurd(Best.Yes(Nat.is_le(2n, 0n)), Seed.no_copies(e))
    case 1n:
      Empty.absurd(Best.Yes(Nat.is_le(2n, 1n)), Seed.no_copies(e))
    case 2n+p:
      A.zero_le(p)

def two_copies() -> Runs.runs(q3(), Best.oven(), 2n):
  Seed.seed_exact(q3(), {==}, ({==}, {==}), 2n, ({==}, ({==}, m => e => least2(m, e))),
    (0n, 1n, {==}, {==}, {==}, {==}))

# ---- Compiled ----

def answer(+q: R.Request, +n: Nat) -> Nat:
  M.ones(V.verdict(Runs.runs(q, Best.oven(), n), Seed.seed(q, n)))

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
    expect("1.5/1.5/3, n = 1, runs", 1n, answer(q15(), 1n))
    expect("2/2/4, n = 2, runs", 1n, answer(q2(), 2n))
    expect("3/3/6, n = 2, runs", 1n, answer(q3(), 2n))
    expect("2/2/4, n = 1, runs", 0n, answer(q2(), 1n))
