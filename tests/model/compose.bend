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

# ---- The theorem applies when the tick is calm ----

# The same cells, with B's two cells updated before A's belt. When A's belt
# falls asleep nothing is left in the queue, so no order changes.
def state_calm() -> P.State:
  P.State{List.append(&2, M.Cell, cells_a(), cells_b()), [1n, 2n, 0n], Nil{}, 0n, False{}}

def sealed_a() -> C.Sealed(plant_a()):
  ((Unit{}, Unit{}), Unit{})

def sealed_b() -> C.Sealed(plant_b()):
  (((Unit{}, Unit{}), (Unit{}, Unit{})), Unit{})

def inv0() -> C.Inv(plant_a(), plant_b(), state_calm(), state_a(), state_b()):
  (({==}, ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))),
    ((((Unit{}, ({==}, Unit{})), ((Unit{}, (Unit{}, (Unit{}, ({==}, Unit{})))), (({==}, ({==}, Unit{})), Unit{}))), ((Unit{}, (Unit{}, (Unit{}, Unit{}))), (Unit{}, (Unit{}, (Unit{}, Unit{}))))),
      ((((Unit{}, ({==}, Unit{})), Unit{}), ((Unit{}, Unit{}), (Unit{}, (Unit{}, (Unit{}, Unit{}))))),
        ((((Unit{}, (Unit{}, (Unit{}, ({==}, Unit{})))), (({==}, ({==}, Unit{})), Unit{})), ((Unit{}, (Unit{}, Unit{})), (Unit{}, (Unit{}, (Unit{}, Unit{}))))), Unit{}))))

# Two calm ticks: in the first A's belt falls asleep at the third update.
def calm2() -> C.CalmRun(2n, 1n, C.join(plant_a(), plant_b()), state_calm()):
  ((Unit{}, (Unit{}, (({==}, {==}), (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))),
    ((Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))), Unit{}))

# So the second tick's counters are the sums of the groups' (C.sum_join).
def second_tick() -> C.Tocked(1n, P.tick(C.join(plant_a(), plant_b()), C.ticks(1n, C.join(plant_a(), plant_b()), state_calm())),
    P.tick(plant_a(), C.ticks(1n, plant_a(), state_a())), P.tick(plant_b(), C.ticks(1n, plant_b(), state_b()))):
  C.sum_join(1n, plant_a(), plant_b(), state_calm(), state_a(), state_b(), sealed_a(), sealed_b(), inv0(), calm2())

# The values, computed: B alone crafts in its second tick, and so does the whole.
def calm_first() -> {silicon(P.tick(C.join(plant_a(), plant_b()), state_calm())) == 0n : Nat}:
  {==}

def b_second() -> {silicon(P.tick(plant_b(), C.ticks(1n, plant_b(), state_b()))) == 1n : Nat}:
  {==}

def calm_second() -> {silicon(P.tick(C.join(plant_a(), plant_b()), C.ticks(1n, C.join(plant_a(), plant_b()), state_calm()))) == 1n : Nat}:
  {==}

# ---- No belt falls asleep: the tile order no longer matters ----

# A's belt has just been placed (nap 0) and stays awake; placement order.
def cells_q() -> +List<M.Cell>:
  [M.Belt{M.Empty{}, 536870912, 0n}]

def state_qa() -> P.State:
  P.State{cells_q(), [0n], Nil{}, 0n, False{}}

def state_q() -> P.State:
  P.State{List.append(&2, M.Cell, cells_q(), cells_b()), [0n, 1n, 2n], Nil{}, 0n, False{}}

def inv_q() -> C.Inv(plant_a(), plant_b(), state_q(), state_qa(), state_b()):
  (({==}, ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))),
    ((((Unit{}, ({==}, Unit{})), ((Unit{}, (Unit{}, (Unit{}, ({==}, Unit{})))), (({==}, ({==}, Unit{})), Unit{}))), ((Unit{}, (Unit{}, (Unit{}, Unit{}))), (Unit{}, (Unit{}, (Unit{}, Unit{}))))),
      ((((Unit{}, ({==}, Unit{})), Unit{}), ((Unit{}, Unit{}), (Unit{}, (Unit{}, (Unit{}, Unit{}))))),
        ((((Unit{}, (Unit{}, (Unit{}, ({==}, Unit{})))), (({==}, ({==}, Unit{})), Unit{})), ((Unit{}, (Unit{}, Unit{})), (Unit{}, (Unit{}, (Unit{}, Unit{}))))), Unit{}))))

# Each group alone, two ticks of twelve updates: no cell falls asleep.
def quiet_a() -> C.QuietRun(2n, 12n, plant_a(), state_qa()):
  (({==}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))),
    (({==}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))), Unit{}))

def quiet_b() -> C.QuietRun(2n, 12n, plant_b(), state_b()):
  (({==}, ({==}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))),
    (({==}, ({==}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))), Unit{}))

# So the whole's second tick is the sum of the groups' (C.quiet_join).
def quiet_second() -> C.Tocked(1n, P.tick(C.join(plant_a(), plant_b()), C.ticks(1n, C.join(plant_a(), plant_b()), state_q())),
    P.tick(plant_a(), C.ticks(1n, plant_a(), state_qa())), P.tick(plant_b(), C.ticks(1n, plant_b(), state_b()))):
  C.quiet_join(1n, plant_a(), plant_b(), state_q(), state_qa(), state_b(), sealed_a(), sealed_b(), inv_q(), quiet_a(),
    quiet_b())

def quiet_value() -> {silicon(P.tick(C.join(plant_a(), plant_b()), C.ticks(1n, C.join(plant_a(), plant_b()), state_q()))) == 1n : Nat}:
  {==}

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("A alone: " ++ Nat.show(silicon(P.tick(plant_a(), state_a()))))
    IO.print("B alone: " ++ Nat.show(silicon(P.tick(plant_b(), state_b()))))
    IO.print("A and B: " ++ Nat.show(silicon(P.tick(C.join(plant_a(), plant_b()), state_ab()))))
    IO.print("calm order, tick 1: " ++ Nat.show(silicon(P.tick(C.join(plant_a(), plant_b()), state_calm()))))
    IO.print("calm order, tick 2: " ++ Nat.show(silicon(P.tick(C.join(plant_a(), plant_b()), C.ticks(1n, C.join(plant_a(), plant_b()), state_calm())))))
    IO.print("quiet, placement order, tick 2: " ++ Nat.show(silicon(P.tick(C.join(plant_a(), plant_b()), C.ticks(1n, C.join(plant_a(), plant_b()), state_q())))))
