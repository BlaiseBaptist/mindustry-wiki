import Base
import ../../model/BehindAny.bend as Y
import ../../model/Blocks.bend as B
import ../../model/Rate.bend as R

# The laws of BehindAny on a plant without blocks that is asked for nothing. Every
# state counts here, so each tick is shown and nothing holds for want of a case.

type Aim is Data:
  Aim{}

def plant(e: Aim) -> B.Plant:
  B.Plant{[], []}

def second(e: Aim) -> R.Rate:
  R.Rate{1n, 1n}

def Inv(e: Aim, g: Aim, o: Y.Owing, s: B.State) -> Data:
  {True{} == True{} : Bool}

def stock(e: Aim, g: Aim, s: B.State) -> Nat:
  0n

def zero(e: Aim) -> Nat:
  0n

def one(e: Aim) -> Nat:
  1n

def idle(x: B.Live) -> Nat:
  0n

def turn(+e: Aim, +g: Aim, +o: Y.Owing, +s: B.State, +i: Inv(e, g, o, s), +was: Y.Light(second(e), second(e), o), +a: Bool, +b: Bool,
  +now: Y.Light(second(e), second(e), Y.owing(second(e), second(e), a, b, o, Y.then(Y.fed(plant(e), a, b, s))))) ->
    Y.ItemTurn(~idle, ~Aim, ~Aim, ~second, ~second, ~Inv, ~stock, ~stock, ~zero, ~one, ~zero, ~zero, e, g, o, s, a, b, Y.fed(plant(e), a, b, s)):
  (Aim{}, ({==}, (Inr{{==}}, (Inr{{==}}, Inl{{==}}))))

def stage(+e: Aim, +g: Aim, +o: Y.Owing, +s: B.State, +i: Inv(e, g, o, s), +was: Y.Light(second(e), second(e), o), +a: Bool, +b: Bool,
  +now: Y.Light(second(e), second(e), Y.owing(second(e), second(e), a, b, o, Y.then(Y.fed(plant(e), a, b, s))))) ->
    Y.Stage(~idle, ~idle, ~Aim, ~Aim, ~second, ~second, ~Inv, ~stock, e, g, o, s, a, b, Y.fed(plant(e), a, b, s)):
  (Aim{}, ({==}, {==}))

def behind(+s: B.State) -> Y.BehindAny(~idle, 0n, 1n, 0n, R.Rate{1n, 1n}, R.Rate{1n, 1n}, B.Live{B.Plant{[], []}, s}):
  Y.lag_items(~idle, ~Aim, ~Aim, ~plant, ~second, ~second, ~Inv, ~stock, ~stock, ~zero, ~one, ~zero, ~zero,
    ~(+e => {==}), ~turn, ~(+e => {==}), ~(+e => {==}), ~(+e => {==}), Aim{}, Aim{}, s, {==})

def sells(+s: B.State) -> Y.SellsAny(~idle, ~idle, 0n, R.Rate{1n, 1n}, R.Rate{1n, 1n}, B.Live{B.Plant{[], []}, s}):
  Y.sells_any(~idle, ~idle, ~Aim, ~Aim, ~plant, ~second, ~second, ~Inv, ~stock, ~zero,
    ~(+e => {==}), ~stage, ~(+e => +g => +o => +s => +i => {==}), Aim{}, Aim{}, s, {==})
