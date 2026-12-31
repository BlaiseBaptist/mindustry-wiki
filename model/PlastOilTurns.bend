import Base
import ./Arith.bend as A
import ./FluidOne.bend as Q0
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PlastOne.bend as P0
import ./PlastTurns.bend as U
import ./PressOrder.bend as O
import ./Timing.bend as T

# PressOrder for the eight blocks with a turn of plastanium with its own oil (4 by 3):
# 0 the compressor, 1 the belt with titanium, 2 the belt out, 4 the spore press, 5 the belt with
# pods, 6 and 7 the belts outside that feed 1 and 5, 8 what takes the plastanium.
# Block 3, the power node, has none.
# Five and Three are the same fact, as the compressor's half and as the press's half see it.
# Written by explore/plastoil/join/turns.py and pre.py.

def small(+x: Nat) -> Bool:
  Nat.is_lt(x, 9n) && Bool.not(Nat.is_eq(x, 3n))

def Lows(+todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both(Or.All(~(x => small(x)), todo), Or.All(~(x => small(x)), done))

def Eight(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat) -> Data:
  M.Both(U.Turn(0n, todo, done, 0n, f0), M.Both(U.Turn(1n, todo, done, n1, f1), M.Both(U.Turn(2n, todo, done, n2, f2), M.Both(O.Once(6n, todo, done, n3), M.Both(O.Once(8n, todo, done, 0n), M.Both(U.Turn(4n, todo, done, 0n, g0), M.Both(U.Turn(5n, todo, done, m1, g1), M.Both(O.Once(7n, todo, done, m3), Lows(todo, done)))))))))

def low_had(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: Lows(i <> rest, done)) -> Lows(rest, i <> done):
  ((a, b), c) = h
  (b, (a, c))

def low_slept(+i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: Lows(i <> rest, done)) -> Lows(M.swap(rest), done):
  ((a, b), c) = h
  (Or.all_swap(~(x => small(x)), rest, b), c)

def low_woke(b: Bool, +i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +g: M.Yes(small(i)), h: Lows(todo, done)) -> Lows(M.wake(b, i, todo), done):
  match b:
    case True{}:
      (a, c) = h
      (Or.all_wake(~(x => small(x)), todo, i, a, g), c)
    case False{}:
      h

# What the other half's state says of its belts' sleep.
def pod_nap(q: Q0.St) -> Nat:
  match q:
    case Q0.St{a, p, turn, r, low, +n1, n3}:
      Q0.nap1(r, n1)

def pod_far(q: Q0.St) -> Nat:
  match q:
    case Q0.St{a, p, turn, r, low, n1, n3}:
      n3

def metal_nap(x: P0.St) -> Nat:
  match x:
    case P0.St{a, p, turn, r, low1, +n1, u, low2, n2, n3, sold}:
      P0.nap1(r, n1)

def out_nap(x: P0.St) -> Nat:
  match x:
    case P0.St{a, p, turn, r, low1, n1, u, low2, +n2, n3, sold}:
      P0.nap2(u, n2)

def metal_far(x: P0.St) -> Nat:
  match x:
    case P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}:
      n3

def Five(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat) -> Data:
  Eight(todo, done, n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1)

def Three(+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat) -> Data:
  Eight(todo, done, metal_nap(xc), out_nap(xc), metal_far(xc), hc0, hc1, hc2, n1, n3, f0, f1)

def eight_had0(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, h: Eight(0n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    M.Both({f0 == 1n : Nat}, Eight(rest, 0n <> done, n1, n2, n3, 0n, f1, f2, m1, m3, g0, g1)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  +both = {U.turn_had(0n, rest, done, 0n, 0n, f0, {==}, h0) : M.Both({f0 == 1n : Nat}, U.Turn(0n, rest, 0n <> done, 0n, 0n))}
  (T.first({f0 == 1n : Nat}, U.Turn(0n, rest, 0n <> done, 0n, 0n), both), (T.second({f0 == 1n : Nat}, U.Turn(0n, rest, 0n <> done, 0n, 0n), both), (U.turn_by(0n, 1n, rest, done, n1, f1, {==}, h1), (U.turn_by(0n, 2n, rest, done, n2, f2, {==}, h2), (O.other_had(0n, 6n, rest, done, n3, {==}, h6), (O.other_had(0n, 8n, rest, done, 0n, {==}, h8), (U.turn_by(0n, 4n, rest, done, 0n, g0, {==}, h4), (U.turn_by(0n, 5n, rest, done, m1, g1, {==}, h5), (O.other_had(0n, 7n, rest, done, m3, {==}, h7), low_had(0n, rest, done, low))))))))))

def five_had0(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: Five(qz, cz0, cz1, 0n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    M.Both({f0 == 1n : Nat}, Five(qz, cz0, cz1, rest, 0n <> done, n1, n2, n3, 0n, f1, f2)):
  eight_had0(rest, done, n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1, h)

def eight_had1(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Eight(1n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    M.Both({f1 == 1n : Nat}, Eight(rest, 1n <> done, new, n2, n3, f0, 0n, f2, m1, m3, g0, g1)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  +both = {U.turn_had(1n, rest, done, n1, new, f1, up, h1) : M.Both({f1 == 1n : Nat}, U.Turn(1n, rest, 1n <> done, new, 0n))}
  (T.first({f1 == 1n : Nat}, U.Turn(1n, rest, 1n <> done, new, 0n), both), (U.turn_by(1n, 0n, rest, done, 0n, f0, {==}, h0), (T.second({f1 == 1n : Nat}, U.Turn(1n, rest, 1n <> done, new, 0n), both), (U.turn_by(1n, 2n, rest, done, n2, f2, {==}, h2), (O.other_had(1n, 6n, rest, done, n3, {==}, h6), (O.other_had(1n, 8n, rest, done, 0n, {==}, h8), (U.turn_by(1n, 4n, rest, done, 0n, g0, {==}, h4), (U.turn_by(1n, 5n, rest, done, m1, g1, {==}, h5), (O.other_had(1n, 7n, rest, done, m3, {==}, h7), low_had(1n, rest, done, low))))))))))

def five_had1(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Five(qz, cz0, cz1, 1n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    M.Both({f1 == 1n : Nat}, Five(qz, cz0, cz1, rest, 1n <> done, new, n2, n3, f0, 0n, f2)):
  eight_had1(rest, done, n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1, new, up, h)

def eight_had2(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Eight(2n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    M.Both({f2 == 1n : Nat}, Eight(rest, 2n <> done, n1, new, n3, f0, f1, 0n, m1, m3, g0, g1)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  +both = {U.turn_had(2n, rest, done, n2, new, f2, up, h2) : M.Both({f2 == 1n : Nat}, U.Turn(2n, rest, 2n <> done, new, 0n))}
  (T.first({f2 == 1n : Nat}, U.Turn(2n, rest, 2n <> done, new, 0n), both), (U.turn_by(2n, 0n, rest, done, 0n, f0, {==}, h0), (U.turn_by(2n, 1n, rest, done, n1, f1, {==}, h1), (T.second({f2 == 1n : Nat}, U.Turn(2n, rest, 2n <> done, new, 0n), both), (O.other_had(2n, 6n, rest, done, n3, {==}, h6), (O.other_had(2n, 8n, rest, done, 0n, {==}, h8), (U.turn_by(2n, 4n, rest, done, 0n, g0, {==}, h4), (U.turn_by(2n, 5n, rest, done, m1, g1, {==}, h5), (O.other_had(2n, 7n, rest, done, m3, {==}, h7), low_had(2n, rest, done, low))))))))))

def five_had2(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Five(qz, cz0, cz1, 2n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    M.Both({f2 == 1n : Nat}, Five(qz, cz0, cz1, rest, 2n <> done, n1, new, n3, f0, f1, 0n)):
  eight_had2(rest, done, n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1, new, up, h)

def eight_had6(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Eight(6n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    Eight(rest, 6n <> done, n1, n2, new, f0, f1, f2, m1, m3, g0, g1):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  (U.turn_by(6n, 0n, rest, done, 0n, f0, {==}, h0), (U.turn_by(6n, 1n, rest, done, n1, f1, {==}, h1), (U.turn_by(6n, 2n, rest, done, n2, f2, {==}, h2), (O.had(6n, rest, done, n3, new, h6, up), (O.other_had(6n, 8n, rest, done, 0n, {==}, h8), (U.turn_by(6n, 4n, rest, done, 0n, g0, {==}, h4), (U.turn_by(6n, 5n, rest, done, m1, g1, {==}, h5), (O.other_had(6n, 7n, rest, done, m3, {==}, h7), low_had(6n, rest, done, low)))))))))

def five_had6(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Five(qz, cz0, cz1, 6n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    Five(qz, cz0, cz1, rest, 6n <> done, n1, n2, new, f0, f1, f2):
  eight_had6(rest, done, n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1, new, up, h)

def eight_had8(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, h: Eight(8n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    Eight(rest, 8n <> done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  (U.turn_by(8n, 0n, rest, done, 0n, f0, {==}, h0), (U.turn_by(8n, 1n, rest, done, n1, f1, {==}, h1), (U.turn_by(8n, 2n, rest, done, n2, f2, {==}, h2), (O.other_had(8n, 6n, rest, done, n3, {==}, h6), (O.had(8n, rest, done, 0n, 0n, h8, {==}), (U.turn_by(8n, 4n, rest, done, 0n, g0, {==}, h4), (U.turn_by(8n, 5n, rest, done, m1, g1, {==}, h5), (O.other_had(8n, 7n, rest, done, m3, {==}, h7), low_had(8n, rest, done, low)))))))))

def five_had8(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: Five(qz, cz0, cz1, 8n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    Five(qz, cz0, cz1, rest, 8n <> done, n1, n2, n3, f0, f1, f2):
  eight_had8(rest, done, n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1, h)

def eight_had4(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, h: Eight(4n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    M.Both({g0 == 1n : Nat}, Eight(rest, 4n <> done, n1, n2, n3, f0, f1, f2, m1, m3, 0n, g1)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  +both = {U.turn_had(4n, rest, done, 0n, 0n, g0, {==}, h4) : M.Both({g0 == 1n : Nat}, U.Turn(4n, rest, 4n <> done, 0n, 0n))}
  (T.first({g0 == 1n : Nat}, U.Turn(4n, rest, 4n <> done, 0n, 0n), both), (U.turn_by(4n, 0n, rest, done, 0n, f0, {==}, h0), (U.turn_by(4n, 1n, rest, done, n1, f1, {==}, h1), (U.turn_by(4n, 2n, rest, done, n2, f2, {==}, h2), (O.other_had(4n, 6n, rest, done, n3, {==}, h6), (O.other_had(4n, 8n, rest, done, 0n, {==}, h8), (T.second({g0 == 1n : Nat}, U.Turn(4n, rest, 4n <> done, 0n, 0n), both), (U.turn_by(4n, 5n, rest, done, m1, g1, {==}, h5), (O.other_had(4n, 7n, rest, done, m3, {==}, h7), low_had(4n, rest, done, low))))))))))

def three_had0(+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, h: Three(xc, hc0, hc1, hc2, 4n <> rest, done, n1, n3, f0, f1)) ->
    M.Both({f0 == 1n : Nat}, Three(xc, hc0, hc1, hc2, rest, 4n <> done, n1, n3, 0n, f1)):
  eight_had4(rest, done, metal_nap(xc), out_nap(xc), metal_far(xc), hc0, hc1, hc2, n1, n3, f0, f1, h)

def eight_had5(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Eight(5n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    M.Both({g1 == 1n : Nat}, Eight(rest, 5n <> done, n1, n2, n3, f0, f1, f2, new, m3, g0, 0n)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  +both = {U.turn_had(5n, rest, done, m1, new, g1, up, h5) : M.Both({g1 == 1n : Nat}, U.Turn(5n, rest, 5n <> done, new, 0n))}
  (T.first({g1 == 1n : Nat}, U.Turn(5n, rest, 5n <> done, new, 0n), both), (U.turn_by(5n, 0n, rest, done, 0n, f0, {==}, h0), (U.turn_by(5n, 1n, rest, done, n1, f1, {==}, h1), (U.turn_by(5n, 2n, rest, done, n2, f2, {==}, h2), (O.other_had(5n, 6n, rest, done, n3, {==}, h6), (O.other_had(5n, 8n, rest, done, 0n, {==}, h8), (U.turn_by(5n, 4n, rest, done, 0n, g0, {==}, h4), (T.second({g1 == 1n : Nat}, U.Turn(5n, rest, 5n <> done, new, 0n), both), (O.other_had(5n, 7n, rest, done, m3, {==}, h7), low_had(5n, rest, done, low))))))))))

def three_had1(+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Three(xc, hc0, hc1, hc2, 5n <> rest, done, n1, n3, f0, f1)) ->
    M.Both({f1 == 1n : Nat}, Three(xc, hc0, hc1, hc2, rest, 5n <> done, new, n3, f0, 0n)):
  eight_had5(rest, done, metal_nap(xc), out_nap(xc), metal_far(xc), hc0, hc1, hc2, n1, n3, f0, f1, new, up, h)

def eight_had7(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Eight(7n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    Eight(rest, 7n <> done, n1, n2, n3, f0, f1, f2, m1, new, g0, g1):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  (U.turn_by(7n, 0n, rest, done, 0n, f0, {==}, h0), (U.turn_by(7n, 1n, rest, done, n1, f1, {==}, h1), (U.turn_by(7n, 2n, rest, done, n2, f2, {==}, h2), (O.other_had(7n, 6n, rest, done, n3, {==}, h6), (O.other_had(7n, 8n, rest, done, 0n, {==}, h8), (U.turn_by(7n, 4n, rest, done, 0n, g0, {==}, h4), (U.turn_by(7n, 5n, rest, done, m1, g1, {==}, h5), (O.had(7n, rest, done, m3, new, h7, up), low_had(7n, rest, done, low)))))))))

def three_had3(+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +new: Nat, +up: {O.rests(new) == 0n : Nat}, h: Three(xc, hc0, hc1, hc2, 7n <> rest, done, n1, n3, f0, f1)) ->
    Three(xc, hc0, hc1, hc2, rest, 7n <> done, n1, new, f0, f1):
  eight_had7(rest, done, metal_nap(xc), out_nap(xc), metal_far(xc), hc0, hc1, hc2, n1, n3, f0, f1, new, up, h)

def eight_slept1(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Eight(1n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    M.Both({f1 == 1n : Nat}, Eight(M.swap(rest), done, new, n2, n3, f0, 0n, f2, m1, m3, g0, g1)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  +both = {U.turn_slept(1n, rest, done, n1, new, f1, down, h1) : M.Both({f1 == 1n : Nat}, U.Turn(1n, M.swap(rest), done, new, 0n))}
  (T.first({f1 == 1n : Nat}, U.Turn(1n, M.swap(rest), done, new, 0n), both), (U.turn_past(1n, 0n, rest, done, 0n, f0, {==}, h0), (T.second({f1 == 1n : Nat}, U.Turn(1n, M.swap(rest), done, new, 0n), both), (U.turn_past(1n, 2n, rest, done, n2, f2, {==}, h2), (O.other_slept(1n, 6n, rest, done, n3, {==}, h6), (O.other_slept(1n, 8n, rest, done, 0n, {==}, h8), (U.turn_past(1n, 4n, rest, done, 0n, g0, {==}, h4), (U.turn_past(1n, 5n, rest, done, m1, g1, {==}, h5), (O.other_slept(1n, 7n, rest, done, m3, {==}, h7), low_slept(1n, rest, done, low))))))))))

def five_slept1(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Five(qz, cz0, cz1, 1n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    M.Both({f1 == 1n : Nat}, Five(qz, cz0, cz1, M.swap(rest), done, new, n2, n3, f0, 0n, f2)):
  eight_slept1(rest, done, n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1, new, down, h)

def eight_slept2(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Eight(2n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    M.Both({f2 == 1n : Nat}, Eight(M.swap(rest), done, n1, new, n3, f0, f1, 0n, m1, m3, g0, g1)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  +both = {U.turn_slept(2n, rest, done, n2, new, f2, down, h2) : M.Both({f2 == 1n : Nat}, U.Turn(2n, M.swap(rest), done, new, 0n))}
  (T.first({f2 == 1n : Nat}, U.Turn(2n, M.swap(rest), done, new, 0n), both), (U.turn_past(2n, 0n, rest, done, 0n, f0, {==}, h0), (U.turn_past(2n, 1n, rest, done, n1, f1, {==}, h1), (T.second({f2 == 1n : Nat}, U.Turn(2n, M.swap(rest), done, new, 0n), both), (O.other_slept(2n, 6n, rest, done, n3, {==}, h6), (O.other_slept(2n, 8n, rest, done, 0n, {==}, h8), (U.turn_past(2n, 4n, rest, done, 0n, g0, {==}, h4), (U.turn_past(2n, 5n, rest, done, m1, g1, {==}, h5), (O.other_slept(2n, 7n, rest, done, m3, {==}, h7), low_slept(2n, rest, done, low))))))))))

def five_slept2(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Five(qz, cz0, cz1, 2n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    M.Both({f2 == 1n : Nat}, Five(qz, cz0, cz1, M.swap(rest), done, n1, new, n3, f0, f1, 0n)):
  eight_slept2(rest, done, n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1, new, down, h)

def eight_slept6(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Eight(6n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    Eight(M.swap(rest), done, n1, n2, new, f0, f1, f2, m1, m3, g0, g1):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  (U.turn_past(6n, 0n, rest, done, 0n, f0, {==}, h0), (U.turn_past(6n, 1n, rest, done, n1, f1, {==}, h1), (U.turn_past(6n, 2n, rest, done, n2, f2, {==}, h2), (O.slept(6n, rest, done, n3, new, h6, down), (O.other_slept(6n, 8n, rest, done, 0n, {==}, h8), (U.turn_past(6n, 4n, rest, done, 0n, g0, {==}, h4), (U.turn_past(6n, 5n, rest, done, m1, g1, {==}, h5), (O.other_slept(6n, 7n, rest, done, m3, {==}, h7), low_slept(6n, rest, done, low)))))))))

def five_slept6(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Five(qz, cz0, cz1, 6n <> rest, done, n1, n2, n3, f0, f1, f2)) ->
    Five(qz, cz0, cz1, M.swap(rest), done, n1, n2, new, f0, f1, f2):
  eight_slept6(rest, done, n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1, new, down, h)

def eight_slept5(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Eight(5n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    M.Both({g1 == 1n : Nat}, Eight(M.swap(rest), done, n1, n2, n3, f0, f1, f2, new, m3, g0, 0n)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  +both = {U.turn_slept(5n, rest, done, m1, new, g1, down, h5) : M.Both({g1 == 1n : Nat}, U.Turn(5n, M.swap(rest), done, new, 0n))}
  (T.first({g1 == 1n : Nat}, U.Turn(5n, M.swap(rest), done, new, 0n), both), (U.turn_past(5n, 0n, rest, done, 0n, f0, {==}, h0), (U.turn_past(5n, 1n, rest, done, n1, f1, {==}, h1), (U.turn_past(5n, 2n, rest, done, n2, f2, {==}, h2), (O.other_slept(5n, 6n, rest, done, n3, {==}, h6), (O.other_slept(5n, 8n, rest, done, 0n, {==}, h8), (U.turn_past(5n, 4n, rest, done, 0n, g0, {==}, h4), (T.second({g1 == 1n : Nat}, U.Turn(5n, M.swap(rest), done, new, 0n), both), (O.other_slept(5n, 7n, rest, done, m3, {==}, h7), low_slept(5n, rest, done, low))))))))))

def three_slept1(+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Three(xc, hc0, hc1, hc2, 5n <> rest, done, n1, n3, f0, f1)) ->
    M.Both({f1 == 1n : Nat}, Three(xc, hc0, hc1, hc2, M.swap(rest), done, new, n3, f0, 0n)):
  eight_slept5(rest, done, metal_nap(xc), out_nap(xc), metal_far(xc), hc0, hc1, hc2, n1, n3, f0, f1, new, down, h)

def eight_slept7(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Eight(7n <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    Eight(M.swap(rest), done, n1, n2, n3, f0, f1, f2, m1, new, g0, g1):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  (U.turn_past(7n, 0n, rest, done, 0n, f0, {==}, h0), (U.turn_past(7n, 1n, rest, done, n1, f1, {==}, h1), (U.turn_past(7n, 2n, rest, done, n2, f2, {==}, h2), (O.other_slept(7n, 6n, rest, done, n3, {==}, h6), (O.other_slept(7n, 8n, rest, done, 0n, {==}, h8), (U.turn_past(7n, 4n, rest, done, 0n, g0, {==}, h4), (U.turn_past(7n, 5n, rest, done, m1, g1, {==}, h5), (O.slept(7n, rest, done, m3, new, h7, down), low_slept(7n, rest, done, low)))))))))

def three_slept3(+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +new: Nat, +down: {O.rests(new) == 1n : Nat}, h: Three(xc, hc0, hc1, hc2, 7n <> rest, done, n1, n3, f0, f1)) ->
    Three(xc, hc0, hc1, hc2, M.swap(rest), done, n1, new, f0, f1):
  eight_slept7(rest, done, metal_nap(xc), out_nap(xc), metal_far(xc), hc0, hc1, hc2, n1, n3, f0, f1, new, down, h)

def eight_woke1(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, h: Eight(todo, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    Eight(M.wake(Nat.is_eq(n1, 60n), 1n, todo), done, 0n, n2, n3, f0, L.count(M.wake(Nat.is_eq(n1, 60n), 1n, todo), 1n), f2, m1, m3, g0, g1):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  (U.turn_still(Nat.is_eq(n1, 60n), 1n, 0n, todo, done, 0n, f0, {==}, h0), (U.turn_woke(1n, todo, done, n1, f1, h1), (U.turn_still(Nat.is_eq(n1, 60n), 1n, 2n, todo, done, n2, f2, {==}, h2), (O.other_woke(Nat.is_eq(n1, 60n), 1n, 6n, todo, done, n3, {==}, h6), (O.other_woke(Nat.is_eq(n1, 60n), 1n, 8n, todo, done, 0n, {==}, h8), (U.turn_still(Nat.is_eq(n1, 60n), 1n, 4n, todo, done, 0n, g0, {==}, h4), (U.turn_still(Nat.is_eq(n1, 60n), 1n, 5n, todo, done, m1, g1, {==}, h5), (O.other_woke(Nat.is_eq(n1, 60n), 1n, 7n, todo, done, m3, {==}, h7), low_woke(Nat.is_eq(n1, 60n), 1n, todo, done, {==}, low)))))))))

def five_woke1(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: Five(qz, cz0, cz1, todo, done, n1, n2, n3, f0, f1, f2)) ->
    Five(qz, cz0, cz1, M.wake(Nat.is_eq(n1, 60n), 1n, todo), done, 0n, n2, n3, f0, L.count(M.wake(Nat.is_eq(n1, 60n), 1n, todo), 1n), f2):
  eight_woke1(todo, done, n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1, h)

def eight_woke2(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, h: Eight(todo, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    Eight(M.wake(Nat.is_eq(n2, 60n), 2n, todo), done, n1, 0n, n3, f0, f1, L.count(M.wake(Nat.is_eq(n2, 60n), 2n, todo), 2n), m1, m3, g0, g1):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  (U.turn_still(Nat.is_eq(n2, 60n), 2n, 0n, todo, done, 0n, f0, {==}, h0), (U.turn_still(Nat.is_eq(n2, 60n), 2n, 1n, todo, done, n1, f1, {==}, h1), (U.turn_woke(2n, todo, done, n2, f2, h2), (O.other_woke(Nat.is_eq(n2, 60n), 2n, 6n, todo, done, n3, {==}, h6), (O.other_woke(Nat.is_eq(n2, 60n), 2n, 8n, todo, done, 0n, {==}, h8), (U.turn_still(Nat.is_eq(n2, 60n), 2n, 4n, todo, done, 0n, g0, {==}, h4), (U.turn_still(Nat.is_eq(n2, 60n), 2n, 5n, todo, done, m1, g1, {==}, h5), (O.other_woke(Nat.is_eq(n2, 60n), 2n, 7n, todo, done, m3, {==}, h7), low_woke(Nat.is_eq(n2, 60n), 2n, todo, done, {==}, low)))))))))

def five_woke2(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: Five(qz, cz0, cz1, todo, done, n1, n2, n3, f0, f1, f2)) ->
    Five(qz, cz0, cz1, M.wake(Nat.is_eq(n2, 60n), 2n, todo), done, n1, 0n, n3, f0, f1, L.count(M.wake(Nat.is_eq(n2, 60n), 2n, todo), 2n)):
  eight_woke2(todo, done, n1, n2, n3, f0, f1, f2, pod_nap(qz), pod_far(qz), cz0, cz1, h)

def eight_woke5(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, h: Eight(todo, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    Eight(M.wake(Nat.is_eq(m1, 60n), 5n, todo), done, n1, n2, n3, f0, f1, f2, 0n, m3, g0, L.count(M.wake(Nat.is_eq(m1, 60n), 5n, todo), 5n)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  (U.turn_still(Nat.is_eq(m1, 60n), 5n, 0n, todo, done, 0n, f0, {==}, h0), (U.turn_still(Nat.is_eq(m1, 60n), 5n, 1n, todo, done, n1, f1, {==}, h1), (U.turn_still(Nat.is_eq(m1, 60n), 5n, 2n, todo, done, n2, f2, {==}, h2), (O.other_woke(Nat.is_eq(m1, 60n), 5n, 6n, todo, done, n3, {==}, h6), (O.other_woke(Nat.is_eq(m1, 60n), 5n, 8n, todo, done, 0n, {==}, h8), (U.turn_still(Nat.is_eq(m1, 60n), 5n, 4n, todo, done, 0n, g0, {==}, h4), (U.turn_woke(5n, todo, done, m1, g1, h5), (O.other_woke(Nat.is_eq(m1, 60n), 5n, 7n, todo, done, m3, {==}, h7), low_woke(Nat.is_eq(m1, 60n), 5n, todo, done, {==}, low)))))))))

def three_woke1(+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, h: Three(xc, hc0, hc1, hc2, todo, done, n1, n3, f0, f1)) ->
    Three(xc, hc0, hc1, hc2, M.wake(Nat.is_eq(n1, 60n), 5n, todo), done, 0n, n3, f0, L.count(M.wake(Nat.is_eq(n1, 60n), 5n, todo), 5n)):
  eight_woke5(todo, done, metal_nap(xc), out_nap(xc), metal_far(xc), hc0, hc1, hc2, n1, n3, f0, f1, h)

def low_again(+done: +List<Nat>, h: Lows(Nil{}, done)) -> Lows(List.reverse.go(&2, Nat, done, Nil{}), Nil{}):
  (a, b) = h
  (Or.all_reverse(~(x => small(x)), done, Nil{}, b, Unit{}), Unit{})

# The next tick's order.
def eight_again(+done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, h: Eight(Nil{}, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) ->
    Eight(List.reverse.go(&2, Nat, done, Nil{}), Nil{}, n1, n2, n3, L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 2n), m1, m3, L.count(List.reverse.go(&2, Nat, done, Nil{}), 4n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 5n)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, low)))))))) = h
  (U.turn_again(0n, done, 0n, f0, h0), (U.turn_again(1n, done, n1, f1, h1), (U.turn_again(2n, done, n2, f2, h2), (O.again(6n, done, n3, h6), (O.again(8n, done, 0n, h8), (U.turn_again(4n, done, 0n, g0, h4), (U.turn_again(5n, done, m1, g1, h5), (O.again(7n, done, m3, h7), low_again(done, low)))))))))

def not_small(x: Nat, h: M.Yes(small(9n+x))) -> Empty:
  match x:
    case 0n:
      A.false_true(h)
    case 1n+y:
      A.false_true(h)

def bump0(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +i: Nat, +j: Nat, +k: Nat, +l: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l))))))))) -> T.Le(Nat.add(1n, x), Nat.add(Nat.add(1n, a), Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l)))))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}], [x, a, b, c, d, i, j, k, l], (h, Unit{}), {==})

def bump1(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +i: Nat, +j: Nat, +k: Nat, +l: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l))))))))) -> T.Le(Nat.add(1n, x), Nat.add(a, Nat.add(Nat.add(1n, b), Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l)))))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}], [x, a, b, c, d, i, j, k, l], (h, Unit{}), {==})

def bump2(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +i: Nat, +j: Nat, +k: Nat, +l: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l))))))))) -> T.Le(Nat.add(1n, x), Nat.add(a, Nat.add(b, Nat.add(Nat.add(1n, c), Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l)))))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}], [x, a, b, c, d, i, j, k, l], (h, Unit{}), {==})

def bump6(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +i: Nat, +j: Nat, +k: Nat, +l: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l))))))))) -> T.Le(Nat.add(1n, x), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(Nat.add(1n, d), Nat.add(i, Nat.add(j, Nat.add(k, l)))))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}], [x, a, b, c, d, i, j, k, l], (h, Unit{}), {==})

def bump8(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +i: Nat, +j: Nat, +k: Nat, +l: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l))))))))) -> T.Le(Nat.add(1n, x), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(Nat.add(1n, i), Nat.add(j, Nat.add(k, l)))))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.K{1n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}], [x, a, b, c, d, i, j, k, l], (h, Unit{}), {==})

def bump4(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +i: Nat, +j: Nat, +k: Nat, +l: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l))))))))) -> T.Le(Nat.add(1n, x), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(Nat.add(1n, j), Nat.add(k, l)))))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.Plus{T.K{1n}, T.V{6n}}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}], [x, a, b, c, d, i, j, k, l], (h, Unit{}), {==})

def bump5(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +i: Nat, +j: Nat, +k: Nat, +l: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l))))))))) -> T.Le(Nat.add(1n, x), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(Nat.add(1n, k), l)))))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.V{8n}}}}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}], [x, a, b, c, d, i, j, k, l], (h, Unit{}), {==})

def bump7(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +i: Nat, +j: Nat, +k: Nat, +l: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l))))))))) -> T.Le(Nat.add(1n, x), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, Nat.add(1n, l))))))))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.K{1n}, T.V{8n}}}}}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}], [x, a, b, c, d, i, j, k, l], (h, Unit{}), {==})

# How many are listed: no more than the eight blocks.
def len_eight(xs: +List<Nat>, +h: Or.All(~(x => small(x)), xs)) -> T.Le(M.len(xs), Nat.add(L.count(xs, 0n), Nat.add(L.count(xs, 1n), Nat.add(L.count(xs, 2n), Nat.add(L.count(xs, 6n), Nat.add(L.count(xs, 8n), Nat.add(L.count(xs, 4n), Nat.add(L.count(xs, 5n), L.count(xs, 7n))))))))):
  match xs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      bump0(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 2n), L.count(r, 6n), L.count(r, 8n), L.count(r, 4n), L.count(r, 5n), L.count(r, 7n), len_eight(r, M.snd(M.Yes(small(0n)), Or.All(~(x => small(x)), r), h)))
    case Con{1n, +r}:
      bump1(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 2n), L.count(r, 6n), L.count(r, 8n), L.count(r, 4n), L.count(r, 5n), L.count(r, 7n), len_eight(r, M.snd(M.Yes(small(1n)), Or.All(~(x => small(x)), r), h)))
    case Con{2n, +r}:
      bump2(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 2n), L.count(r, 6n), L.count(r, 8n), L.count(r, 4n), L.count(r, 5n), L.count(r, 7n), len_eight(r, M.snd(M.Yes(small(2n)), Or.All(~(x => small(x)), r), h)))
    case Con{6n, +r}:
      bump6(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 2n), L.count(r, 6n), L.count(r, 8n), L.count(r, 4n), L.count(r, 5n), L.count(r, 7n), len_eight(r, M.snd(M.Yes(small(6n)), Or.All(~(x => small(x)), r), h)))
    case Con{8n, +r}:
      bump8(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 2n), L.count(r, 6n), L.count(r, 8n), L.count(r, 4n), L.count(r, 5n), L.count(r, 7n), len_eight(r, M.snd(M.Yes(small(8n)), Or.All(~(x => small(x)), r), h)))
    case Con{4n, +r}:
      bump4(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 2n), L.count(r, 6n), L.count(r, 8n), L.count(r, 4n), L.count(r, 5n), L.count(r, 7n), len_eight(r, M.snd(M.Yes(small(4n)), Or.All(~(x => small(x)), r), h)))
    case Con{5n, +r}:
      bump5(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 2n), L.count(r, 6n), L.count(r, 8n), L.count(r, 4n), L.count(r, 5n), L.count(r, 7n), len_eight(r, M.snd(M.Yes(small(5n)), Or.All(~(x => small(x)), r), h)))
    case Con{7n, +r}:
      bump7(M.len(r), L.count(r, 0n), L.count(r, 1n), L.count(r, 2n), L.count(r, 6n), L.count(r, 8n), L.count(r, 4n), L.count(r, 5n), L.count(r, 7n), len_eight(r, M.snd(M.Yes(small(7n)), Or.All(~(x => small(x)), r), h)))
    case Con{3n, +r}:
      Empty.absurd(T.Le(M.len(Con{3n, r}), Nat.add(L.count(Con{3n, r}, 0n), Nat.add(L.count(Con{3n, r}, 1n), Nat.add(L.count(Con{3n, r}, 2n), Nat.add(L.count(Con{3n, r}, 6n), Nat.add(L.count(Con{3n, r}, 8n), Nat.add(L.count(Con{3n, r}, 4n), Nat.add(L.count(Con{3n, r}, 5n), L.count(Con{3n, r}, 7n))))))))), A.false_true(M.fst(M.Yes(small(3n)), Or.All(~(x => small(x)), r), h)))
    case Con{9n+x, +r}:
      Empty.absurd(T.Le(M.len(Con{9n+x, r}), Nat.add(L.count(Con{9n+x, r}, 0n), Nat.add(L.count(Con{9n+x, r}, 1n), Nat.add(L.count(Con{9n+x, r}, 2n), Nat.add(L.count(Con{9n+x, r}, 6n), Nat.add(L.count(Con{9n+x, r}, 8n), Nat.add(L.count(Con{9n+x, r}, 4n), Nat.add(L.count(Con{9n+x, r}, 5n), L.count(Con{9n+x, r}, 7n))))))))), not_small(x, M.fst(M.Yes(small(9n+x)), Or.All(~(x => small(x)), r), h)))

def sum_eight(+x: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +i: Nat, +j: Nat, +k: Nat, +l: Nat, +h: T.Le(x, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(i, Nat.add(j, Nat.add(k, l)))))))), +pa: T.Le(a, 1n), +pb: T.Le(b, 1n), +pc: T.Le(c, 1n), +pd: T.Le(d, 1n), +pi: T.Le(i, 1n), +pj: T.Le(j, 1n), +pk: T.Le(k, 1n), +pl: T.Le(l, 1n)) -> T.Le(x, 8n):
  T.lin(T.Claim{T.V{0n}, T.K{8n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{6n}, T.K{1n}}, T.Claim{T.V{7n}, T.K{1n}}, T.Claim{T.V{8n}, T.K{1n}}], [x, a, b, c, d, i, j, k, l], (h, (pa, (pb, (pc, (pd, (pi, (pj, (pk, (pl, Unit{}))))))))), {==})

def eight_len(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, h: Eight(todo, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) -> T.Le(M.len(todo), 8n):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, (low, l2))))))))) = h
  sum_eight(M.len(todo), L.count(todo, 0n), L.count(todo, 1n), L.count(todo, 2n), L.count(todo, 6n), L.count(todo, 8n), L.count(todo, 4n), L.count(todo, 5n), L.count(todo, 7n), len_eight(todo, low), U.most(0n, todo, done, 0n, U.turn_once(0n, todo, done, 0n, f0, h0)), U.most(1n, todo, done, n1, U.turn_once(1n, todo, done, n1, f1, h1)), U.most(2n, todo, done, n2, U.turn_once(2n, todo, done, n2, f2, h2)), U.most(6n, todo, done, n3, h6), U.most(8n, todo, done, 0n, h8), U.most(4n, todo, done, 0n, U.turn_once(4n, todo, done, 0n, g0, h4)), U.most(5n, todo, done, m1, U.turn_once(5n, todo, done, m1, g1, h5)), U.most(7n, todo, done, m3, h7))

def turn_most(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f: Nat, h: U.Turn(i, todo, done, nap, f)) -> T.Le(f, 1n):
  (a, b) = h
  %b : T.Le(_, 1n)
  U.most(i, todo, done, nap, a)

# Only the eight blocks have a turn.
def not_listed(+x: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +m1: Nat, +m3: Nat, +g0: Nat, +g1: Nat, h: Eight(x <> rest, done, n1, n2, n3, f0, f1, f2, m1, m3, g0, g1)) -> M.Yes(small(x)):
  (h0, (h1, (h2, (h6, (h8, (h4, (h5, (h7, ((low, r), l2))))))))) = h
  low
