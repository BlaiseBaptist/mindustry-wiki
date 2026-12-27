import Base
import ../../model/Answer.bend as Answer
import ../../model/Best.bend as Best
import ../../model/Rate.bend as R
import ../../model/Silicon.bend as Silicon

# Rates in tenths per second.
def ask(want: Nat, coal: Nat, sand: Nat) -> R.Request:
  R.Request{R.Rate{want, 9n}, R.Rate{coal, 9n}, R.Rate{sand, 9n}}

def show(xs: +List<U32>) -> String:
  match xs:
    case Nil{}:
      ""
    case Con{x, t}:
      " " ++ U32.show(x) ++ show(t)

def print(-q: R.Request, a: Best.Answer(q)) -> String:
  (x, n, rest) = a
  Nat.show(n) ++ ":" ++ show(x)

def said(-q: R.Request, r: Best.Answer(q) | (Best.Unserved(q) | Answer.Stuck(q))) -> String:
  match r:
    case Inl{a}:
      print(q, a)
    case Inr{Inl{no}}:
      "impossible"
    case Inr{Inr{stuck}}:
      "stuck"

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("1.5 " ++ said(ask(15n, 15n, 30n), Silicon.silicon(ask(15n, 15n, 30n))))
    IO.print("2 " ++ said(ask(20n, 20n, 40n), Silicon.silicon(ask(20n, 20n, 40n))))
    IO.print("3 " ++ said(ask(30n, 30n, 60n), Silicon.silicon(ask(30n, 30n, 60n))))
    IO.print("30 " ++ said(ask(300n, 300n, 600n), Silicon.silicon(ask(300n, 300n, 600n))))
    IO.print("1.5 short of coal " ++ said(ask(15n, 14n, 30n), Silicon.silicon(ask(15n, 14n, 30n))))
    IO.print("0 " ++ said(ask(0n, 0n, 0n), Silicon.silicon(ask(0n, 0n, 0n))))
