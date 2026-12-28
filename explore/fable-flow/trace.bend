import Base
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Blocks.bend as B
import ../../model/Rate.bend as R
import ../../model/Service.bend as V
import ../../tests/model/blocks.bend as T

# Prints the running totals of a print tick by tick, for comparing with explore/sim2.
def line(t: Nat, x: V.Tally<B.Live>) -> String:
  match x:
    case V.Tally{a, b, c, s}:
      Nat.show(t) ++ ":" ++ Nat.show(a) ++ "/[" ++ Nat.show(b) ++ ", " ++ Nat.show(c) ++ "]"

def state_of(x: V.Tally<B.Live>) -> V.Tally<B.Live>:
  x

def loop(n: Nat, +t: Nat, +x: V.Tally<B.Live>) -> IO(Unit):
  match n:
    case 0n:
      IO.print("end")
    case 1n+p:
      do IO<Unit>:
        IO.print(line(t, x))
        loop(p, 1n+t, V.count(~B.Live, ~B.beat, 1n, x))

def main() -> IO(Unit):
  loop(2400n, 0n, V.fresh(B.Live, B.init(B.job(T.k2_4x3_trial()))))
