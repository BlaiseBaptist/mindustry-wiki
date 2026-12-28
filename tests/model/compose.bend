import Base
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Compose.bend as C

# Checked by --verdict: the facts below. Running this file prints the counts.

# ---- The claim is false as stated: one tick, three cells ----

# Group A: one empty belt that has waited 59 updates and falls asleep now.
def plant_a() -> P.Plant:
  P.Plant{[M.Track{18790482, M.Wall{}, False{}}], Nil{}}

def cells_a() -> +List<M.Cell>:
  [M.Belt{M.Empty{}, 536870912, 59n}]

# Group B: a smelter one update short of a craft and out of coal, selling to
# a sink, then a belt whose coal is at its end, facing the smelter.
def plant_b() -> P.Plant:
  P.Plant{[M.Oven{True{}, 1, 40, [M.Sink{}]}, M.Track{18790482, M.Into{0n, False{}}, False{}}], Nil{}}

def cells_b() -> +List<M.Cell>:
  [M.Smelt{0n, 2n, 0n, 39, 0n}, M.Belt{M.One{M.Coal{}, 536870912}, 536870912, 0n}]

def state_a() -> P.State:
  P.State{cells_a(), [0n], Nil{}, 0n, False{}}

def state_b() -> P.State:
  P.State{cells_b(), [0n, 1n], Nil{}, 0n, False{}}

# Both together, A's cell first, in placement order.
def state_ab() -> P.State:
  P.State{List.append(&2, M.Cell, cells_a(), cells_b()), [0n, 1n, 2n], Nil{}, 0n, False{}}

def silicon(r: P.After) -> Nat:
  M.silicon_in(P.report_of(r))

# Alone, B's smelter updates before the coal arrives and crafts nothing.
def alone_a() -> {silicon(P.tick(plant_a(), state_a())) == 0n : Nat}:
  {==}

def alone_b() -> {silicon(P.tick(plant_b(), state_b())) == 0n : Nat}:
  {==}

# Together, A's belt falls asleep, which moves B's belt ahead of B's smelter:
# the coal arrives first and the smelter sells a silicon this very tick.
def together() -> {silicon(P.tick(C.join(plant_a(), plant_b()), state_ab())) == 1n : Nat}:
  {==}

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("A alone: " ++ Nat.show(silicon(P.tick(plant_a(), state_a()))))
    IO.print("B alone: " ++ Nat.show(silicon(P.tick(plant_b(), state_b()))))
    IO.print("A and B: " ++ Nat.show(silicon(P.tick(C.join(plant_a(), plant_b()), state_ab()))))
