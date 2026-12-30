import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# The visiting order of the 24-tile print. Every smelter, conveyor end and outside
# conveyor is still listed or was visited, once; every belt is listed, was visited
# or sleeps.

def known(k: Nat) -> Bool:
  match k:
    case 0n:
      True{}
    case 1n:
      True{}
    case 2n:
      True{}
    case 3n:
      True{}
    case 4n:
      True{}
    case 5n:
      True{}
    case 8n:
      True{}
    case 9n:
      True{}
    case 11n:
      True{}
    case 12n:
      True{}
    case 13n:
      True{}
    case 14n:
      True{}
    case 15n:
      True{}
    case 16n:
      True{}
    case o:
      False{}

def asleep(+nap: Nat) -> Nat:
  M.ones(Nat.is_eq(nap, 60n))

def Seat(+todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +k: Nat) -> Data:
  M.Both({Nat.add(L.count(todo, i), k) == 1n : Nat}, {L.count(done, i) == k : Nat})

def Bed(+todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +nap: Nat) -> Data:
  {Nat.add(asleep(nap), Nat.add(L.count(todo, i), L.count(done, i))) == 1n : Nat}

# s: 1 if visited. n: the nap of a belt.
def Ord(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat) -> Data:
  M.Both(Seat(todo, done, 0n, s0), M.Both(Seat(todo, done, 1n, s1), M.Both(Seat(todo, done, 2n, s2), M.Both(Seat(todo, done, 3n, s3), M.Both(Seat(todo, done, 4n, s4), M.Both(Seat(todo, done, 5n, s5), M.Both(Seat(todo, done, 11n, s11), M.Both(Seat(todo, done, 12n, s12), M.Both(Bed(todo, done, 8n, n8), M.Both(Bed(todo, done, 9n, n9), M.Both(Bed(todo, done, 13n, n13), M.Both(Bed(todo, done, 14n, n14), M.Both(Or.All(~(k => known(k)), todo), M.Both(Or.All(~(k => known(k)), done), T.Le(Nat.add(asleep(n8), Nat.add(asleep(n9), Nat.add(asleep(n13), Nat.add(asleep(n14), Nat.add(M.len(todo), M.len(done)))))), 14n)))))))))))))))

def ord_seat0(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Seat(todo, done, 0n, s0):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x0

def ord_seat1(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Seat(todo, done, 1n, s1):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x1

def ord_seat2(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Seat(todo, done, 2n, s2):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x2

def ord_seat3(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Seat(todo, done, 3n, s3):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x3

def ord_seat4(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Seat(todo, done, 4n, s4):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x4

def ord_seat5(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Seat(todo, done, 5n, s5):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x5

def ord_seat11(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Seat(todo, done, 11n, s11):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x6

def ord_seat12(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Seat(todo, done, 12n, s12):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x7

def ord_bed8(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Bed(todo, done, 8n, n8):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x8

def ord_bed9(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Bed(todo, done, 9n, n9):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x9

def ord_bed13(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Bed(todo, done, 13n, n13):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x10

def ord_bed14(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Bed(todo, done, 14n, n14):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x11

def ord_alltodo(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Or.All(~(k => known(k)), todo):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x12

def ord_alldone(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Or.All(~(k => known(k)), done):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x13

def ord_span(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, x: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> T.Le(Nat.add(asleep(n8), Nat.add(asleep(n9), Nat.add(asleep(n13), Nat.add(asleep(n14), Nat.add(M.len(todo), M.len(done)))))), 14n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x14

def head_all(+i: Nat, +xs: +List<Nat>, +a: Or.All(~(k => known(k)), Con{i, xs})) -> M.Yes(known(i)):
  M.fst(M.Yes(known(i)), Or.All(~(k => known(k)), xs), a)

def tail_all(+i: Nat, +xs: +List<Nat>, +a: Or.All(~(k => known(k)), Con{i, xs})) -> Or.All(~(k => known(k)), xs):
  M.snd(M.Yes(known(i)), Or.All(~(k => known(k)), xs), a)

def seat_in(+x: Nat, +s: Nat, +y: Nat, +h: {Nat.add(1n+x, s) == 1n : Nat}, +g: {y == s : Nat}) ->
    M.Both({Nat.add(x, 1n) == 1n : Nat}, {1n+y == 1n : Nat}):
  (A.le_antisym(Nat.add(x, 1n), 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1n}}], [x, s], (A.le_of_eq(Nat.add(1n+x, s), 1n, h), Unit{}), {==}), T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{1n}}}, [], [x], Unit{}, {==})), A.le_antisym(1n+y, 1n, T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, T.Claim{T.V{0n}, T.V{2n}}], [y, x, s], (A.le_of_eq(Nat.add(1n+x, s), 1n, h), (A.le_of_eq(y, s, g), Unit{})), {==}), T.lin(T.Claim{T.K{1n}, T.Plus{T.K{1n}, T.V{0n}}}, [], [y], Unit{}, {==})))

def seat_new(+x: Nat, +s: Nat, +h: {Nat.add(1n+x, s) == 1n : Nat}) ->
    {s == 0n : Nat}:
  A.le_antisym(s, 0n, T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.K{1n}}], [s, x], (A.le_of_eq(Nat.add(1n+x, s), 1n, h), Unit{}), {==}), T.lin(T.Claim{T.K{0n}, T.V{0n}}, [], [s], Unit{}, {==}))

def bed_in(+a: Nat, +x: Nat, +y: Nat, +a1: Nat, +h: {Nat.add(a, Nat.add(1n+x, y)) == 1n : Nat}, +z: {a1 == 0n : Nat}) ->
    {Nat.add(a1, Nat.add(x, 1n+y)) == 1n : Nat}:
  A.le_antisym(Nat.add(a1, Nat.add(x, 1n+y)), 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.K{1n}}, [T.Claim{T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.K{1n}}, T.Claim{T.V{0n}, T.K{0n}}], [a1, x, y, a], (A.le_of_eq(Nat.add(a, Nat.add(1n+x, y)), 1n, h), (A.le_of_eq(a1, 0n, z), Unit{})), {==}), T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}}, [], [a1, x, y], Unit{}, {==}))

def bed_off(+a: Nat, +x: Nat, +y: Nat, +a1: Nat, +h: {Nat.add(a, Nat.add(1n+x, y)) == 1n : Nat}, +z: {a1 == 1n : Nat}) ->
    {Nat.add(a1, Nat.add(x, y)) == 1n : Nat}:
  A.le_antisym(Nat.add(a1, Nat.add(x, y)), 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{1n}}, [T.Claim{T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [a1, x, y, a], (A.le_of_eq(Nat.add(a, Nat.add(1n+x, y)), 1n, h), (A.le_of_eq(a1, 1n, z), Unit{})), {==}), T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{1n}, T.V{0n}}], [a1, x, y], (A.le_of_eq(1n, a1, Equal.sym(Nat, a1, 1n, z)), Unit{}), {==}))

def bed_new(+a: Nat, +x: Nat, +y: Nat, +h: {Nat.add(a, Nat.add(1n+x, y)) == 1n : Nat}) ->
    {a == 0n : Nat}:
  A.le_antisym(a, 0n, T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.K{1n}}], [a, x, y], (A.le_of_eq(Nat.add(a, Nat.add(1n+x, y)), 1n, h), Unit{}), {==}), T.lin(T.Claim{T.K{0n}, T.V{0n}}, [], [a], Unit{}, {==}))

def span_in(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +t: Nat, +u: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(1n+t, u))))), 14n)) ->
    T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(t, 1n+u))))), 14n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}}}}}, T.K{14n}}], [a, b, c, d, t, u], (h, Unit{}), {==})

def visit0(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Ord(todo, Con{0n, done}, 1n, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14):
  (seat_in(L.count(todo, 0n), s0, L.count(done, 0n), M.fst({Nat.add(1n+L.count(todo, 0n), s0) == 1n : Nat}, {L.count(done, 0n) == s0 : Nat}, ord_seat0(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), M.snd({Nat.add(1n+L.count(todo, 0n), s0) == 1n : Nat}, {L.count(done, 0n) == s0 : Nat}, ord_seat0(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_seat1(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(0n, todo, ord_alltodo(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ((head_all(0n, todo, ord_alltodo(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ord_alldone(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), ord_span(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))))))))))))))))

def new0(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> {s0 == 0n : Nat}:
  seat_new(L.count(todo, 0n), s0, M.fst({Nat.add(1n+L.count(todo, 0n), s0) == 1n : Nat}, {L.count(done, 0n) == s0 : Nat}, ord_seat0(Con{0n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)))

def visit1(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Ord(todo, Con{1n, done}, s0, 1n, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14):
  (ord_seat0(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (seat_in(L.count(todo, 1n), s1, L.count(done, 1n), M.fst({Nat.add(1n+L.count(todo, 1n), s1) == 1n : Nat}, {L.count(done, 1n) == s1 : Nat}, ord_seat1(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), M.snd({Nat.add(1n+L.count(todo, 1n), s1) == 1n : Nat}, {L.count(done, 1n) == s1 : Nat}, ord_seat1(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_seat2(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(1n, todo, ord_alltodo(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ((head_all(1n, todo, ord_alltodo(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ord_alldone(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), ord_span(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))))))))))))))))

def new1(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> {s1 == 0n : Nat}:
  seat_new(L.count(todo, 1n), s1, M.fst({Nat.add(1n+L.count(todo, 1n), s1) == 1n : Nat}, {L.count(done, 1n) == s1 : Nat}, ord_seat1(Con{1n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)))

def visit2(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Ord(todo, Con{2n, done}, s0, s1, 1n, s3, s4, s5, s11, s12, n8, n9, n13, n14):
  (ord_seat0(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (seat_in(L.count(todo, 2n), s2, L.count(done, 2n), M.fst({Nat.add(1n+L.count(todo, 2n), s2) == 1n : Nat}, {L.count(done, 2n) == s2 : Nat}, ord_seat2(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), M.snd({Nat.add(1n+L.count(todo, 2n), s2) == 1n : Nat}, {L.count(done, 2n) == s2 : Nat}, ord_seat2(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_seat3(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(2n, todo, ord_alltodo(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ((head_all(2n, todo, ord_alltodo(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ord_alldone(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), ord_span(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))))))))))))))))

def new2(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> {s2 == 0n : Nat}:
  seat_new(L.count(todo, 2n), s2, M.fst({Nat.add(1n+L.count(todo, 2n), s2) == 1n : Nat}, {L.count(done, 2n) == s2 : Nat}, ord_seat2(Con{2n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)))

def visit3(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Ord(todo, Con{3n, done}, s0, s1, s2, 1n, s4, s5, s11, s12, n8, n9, n13, n14):
  (ord_seat0(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (seat_in(L.count(todo, 3n), s3, L.count(done, 3n), M.fst({Nat.add(1n+L.count(todo, 3n), s3) == 1n : Nat}, {L.count(done, 3n) == s3 : Nat}, ord_seat3(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), M.snd({Nat.add(1n+L.count(todo, 3n), s3) == 1n : Nat}, {L.count(done, 3n) == s3 : Nat}, ord_seat3(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_seat4(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(3n, todo, ord_alltodo(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ((head_all(3n, todo, ord_alltodo(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ord_alldone(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), ord_span(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))))))))))))))))

def new3(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> {s3 == 0n : Nat}:
  seat_new(L.count(todo, 3n), s3, M.fst({Nat.add(1n+L.count(todo, 3n), s3) == 1n : Nat}, {L.count(done, 3n) == s3 : Nat}, ord_seat3(Con{3n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)))

def visit4(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Ord(todo, Con{4n, done}, s0, s1, s2, s3, 1n, s5, s11, s12, n8, n9, n13, n14):
  (ord_seat0(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (seat_in(L.count(todo, 4n), s4, L.count(done, 4n), M.fst({Nat.add(1n+L.count(todo, 4n), s4) == 1n : Nat}, {L.count(done, 4n) == s4 : Nat}, ord_seat4(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), M.snd({Nat.add(1n+L.count(todo, 4n), s4) == 1n : Nat}, {L.count(done, 4n) == s4 : Nat}, ord_seat4(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_seat5(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(4n, todo, ord_alltodo(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ((head_all(4n, todo, ord_alltodo(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ord_alldone(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), ord_span(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))))))))))))))))

def new4(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> {s4 == 0n : Nat}:
  seat_new(L.count(todo, 4n), s4, M.fst({Nat.add(1n+L.count(todo, 4n), s4) == 1n : Nat}, {L.count(done, 4n) == s4 : Nat}, ord_seat4(Con{4n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)))

def visit5(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Ord(todo, Con{5n, done}, s0, s1, s2, s3, s4, 1n, s11, s12, n8, n9, n13, n14):
  (ord_seat0(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (seat_in(L.count(todo, 5n), s5, L.count(done, 5n), M.fst({Nat.add(1n+L.count(todo, 5n), s5) == 1n : Nat}, {L.count(done, 5n) == s5 : Nat}, ord_seat5(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), M.snd({Nat.add(1n+L.count(todo, 5n), s5) == 1n : Nat}, {L.count(done, 5n) == s5 : Nat}, ord_seat5(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_seat11(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(5n, todo, ord_alltodo(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ((head_all(5n, todo, ord_alltodo(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ord_alldone(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), ord_span(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))))))))))))))))

def new5(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> {s5 == 0n : Nat}:
  seat_new(L.count(todo, 5n), s5, M.fst({Nat.add(1n+L.count(todo, 5n), s5) == 1n : Nat}, {L.count(done, 5n) == s5 : Nat}, ord_seat5(Con{5n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)))

def visit11(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Ord(todo, Con{11n, done}, s0, s1, s2, s3, s4, s5, 1n, s12, n8, n9, n13, n14):
  (ord_seat0(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (seat_in(L.count(todo, 11n), s11, L.count(done, 11n), M.fst({Nat.add(1n+L.count(todo, 11n), s11) == 1n : Nat}, {L.count(done, 11n) == s11 : Nat}, ord_seat11(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), M.snd({Nat.add(1n+L.count(todo, 11n), s11) == 1n : Nat}, {L.count(done, 11n) == s11 : Nat}, ord_seat11(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_seat12(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(11n, todo, ord_alltodo(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ((head_all(11n, todo, ord_alltodo(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ord_alldone(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), ord_span(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))))))))))))))))

def new11(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> {s11 == 0n : Nat}:
  seat_new(L.count(todo, 11n), s11, M.fst({Nat.add(1n+L.count(todo, 11n), s11) == 1n : Nat}, {L.count(done, 11n) == s11 : Nat}, ord_seat11(Con{11n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)))

def visit12(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Ord(todo, Con{12n, done}, s0, s1, s2, s3, s4, s5, s11, 1n, n8, n9, n13, n14):
  (ord_seat0(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (seat_in(L.count(todo, 12n), s12, L.count(done, 12n), M.fst({Nat.add(1n+L.count(todo, 12n), s12) == 1n : Nat}, {L.count(done, 12n) == s12 : Nat}, ord_seat12(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), M.snd({Nat.add(1n+L.count(todo, 12n), s12) == 1n : Nat}, {L.count(done, 12n) == s12 : Nat}, ord_seat12(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_bed8(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(12n, todo, ord_alltodo(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ((head_all(12n, todo, ord_alltodo(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), ord_alldone(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), ord_span(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))))))))))))))))

def new12(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> {s12 == 0n : Nat}:
  seat_new(L.count(todo, 12n), s12, M.fst({Nat.add(1n+L.count(todo, 12n), s12) == 1n : Nat}, {L.count(done, 12n) == s12 : Nat}, ord_seat12(Con{12n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)))

def visit15(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Ord(todo, Con{15n, done}, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14):
  (ord_seat0(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(15n, todo, ord_alltodo(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (({==}, ord_alldone(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), ord_span(Con{15n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))))))))))))))))

def visit16(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +h: Ord(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)) -> Ord(todo, Con{16n, done}, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14):
  (ord_seat0(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(16n, todo, ord_alltodo(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (({==}, ord_alldone(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), ord_span(Con{16n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))))))))))))))))

def nap_no(+nap: Nat, +e: {Nat.is_eq(nap, 60n) == False{} : Bool}) -> {asleep(nap) == 0n : Nat}:
  %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, e) : {M.ones(_) == 0n : Nat}
  {==}

def nap_yes(+nap: Nat, +e: {Nat.is_eq(nap, 60n) == True{} : Bool}) -> {asleep(nap) == 1n : Nat}:
  %Equal.sym(Bool, Nat.is_eq(nap, 60n), True{}, e) : {M.ones(_) == 1n : Nat}
  {==}

def seat_swap(+xs: +List<Nat>, +done: +List<Nat>, +i: Nat, +k: Nat, +h: Seat(xs, done, i, k)) -> Seat(M.swap(xs), done, i, k):
  %Equal.sym(Nat, L.count(M.swap(xs), i), L.count(xs, i), Or.count_swap(xs, i)) : M.Both({Nat.add(_, k) == 1n : Nat}, {L.count(done, i) == k : Nat})
  h

def bed_swap(+xs: +List<Nat>, +done: +List<Nat>, +i: Nat, +nap: Nat, +h: Bed(xs, done, i, nap)) -> Bed(M.swap(xs), done, i, nap):
  %Equal.sym(Nat, L.count(M.swap(xs), i), L.count(xs, i), Or.count_swap(xs, i)) : {Nat.add(asleep(nap), Nat.add(_, L.count(done, i))) == 1n : Nat}
  h

def len_reverse(xs: +List<Nat>, +ys: +List<Nat>) -> {M.len(List.reverse.go(&2, Nat, xs, ys)) == Nat.add(M.len(xs), M.len(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, r, Con{x, ys})), Nat.add(M.len(r), 1n+M.len(ys)), Nat.add(1n+M.len(r), M.len(ys)), len_reverse(r, Con{x, ys}), A.add_succ(M.len(r), M.len(ys)))

def swap_len_go(t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {M.len(M.swap.go(t, h, acc)) == Nat.add(1n+M.len(t), M.len(acc)) : Nat}:
  match t:
    case Nil{}:
      A.succ_cong(M.len(List.reverse(&2, Nat, acc)), M.len(acc), Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(M.len(acc), 0n), M.len(acc), len_reverse(acc, Nil{}), A.add_zero(M.len(acc))))
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(M.swap.go(r, x, Con{h, acc})), Nat.add(1n+M.len(r), 1n+M.len(acc)), Nat.add(2n+M.len(r), M.len(acc)), swap_len_go(r, x, Con{h, acc}), A.add_succ(1n+M.len(r), M.len(acc)))

def swap_len(xs: +List<Nat>) -> {M.len(M.swap(xs)) == M.len(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, M.len(M.swap.go(t, h, Nil{})), Nat.add(1n+M.len(t), 0n), 1n+M.len(t), swap_len_go(t, h, Nil{}), A.add_zero(1n+M.len(t)))

def span_belt(+a: Nat, +a1: Nat, +r: Nat, +t: Nat, +u: Nat, +h: T.Le(Nat.add(a, Nat.add(r, Nat.add(1n+t, u))), 14n), +z: {a1 == 0n : Nat}) ->
    T.Le(Nat.add(a1, Nat.add(r, Nat.add(t, 1n+u))), 14n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}}, T.K{14n}}, T.Claim{T.V{0n}, T.K{0n}}], [a1, r, t, u, a], (h, (A.le_of_eq(a1, 0n, z), Unit{})), {==})

def span_awake8(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +t: Nat, +u: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(1n+t, u))))), 14n), +z: {e == 0n : Nat}) ->
    T.Le(Nat.add(e, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(t, 1n+u))))), 14n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}}}}}, T.K{14n}}, T.Claim{T.V{0n}, T.K{0n}}], [e, b, c, d, t, u, a], (h, (A.le_of_eq(e, 0n, z), Unit{})), {==})

def span_asleep8(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +t: Nat, +u: Nat, +y: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(1n+t, u))))), 14n), +z: {e == 1n : Nat}, +yy: {y == t : Nat}) ->
    T.Le(Nat.add(e, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(y, u))))), 14n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.V{5n}}}}}}, T.K{14n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{4n}, T.V{7n}}], [e, b, c, d, y, u, a, t], (h, (A.le_of_eq(e, 1n, z), (A.le_of_eq(y, t, yy), Unit{}))), {==})

def visit8(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +nap: Nat, +h: Ord(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), +z: {Nat.is_eq(nap, 60n) == False{} : Bool}) -> Ord(todo, Con{8n, done}, s0, s1, s2, s3, s4, s5, s11, s12, nap, n9, n13, n14):
  (ord_seat0(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (bed_in(asleep(n8), L.count(todo, 8n), L.count(done, 8n), asleep(nap), ord_bed8(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_no(nap, z)), (ord_bed9(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(8n, todo, ord_alltodo(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (({==}, ord_alldone(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_awake8(asleep(n8), asleep(n9), asleep(n13), asleep(n14), asleep(nap), M.len(todo), M.len(done), ord_span(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_no(nap, z))))))))))))))))

def nap8(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +nap: Nat, +h: Ord(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), +z: {Nat.is_eq(nap, 60n) == True{} : Bool}) -> Ord(M.swap(todo), done, s0, s1, s2, s3, s4, s5, s11, s12, nap, n9, n13, n14):
  (seat_swap(todo, done, 0n, s0, ord_seat0(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 1n, s1, ord_seat1(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 2n, s2, ord_seat2(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 3n, s3, ord_seat3(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 4n, s4, ord_seat4(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 5n, s5, ord_seat5(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 11n, s11, ord_seat11(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 12n, s12, ord_seat12(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 8n, nap, bed_off(asleep(n8), L.count(todo, 8n), L.count(done, 8n), asleep(nap), ord_bed8(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_yes(nap, z))), (bed_swap(todo, done, 9n, n9, ord_bed9(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 13n, n13, ord_bed13(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 14n, n14, ord_bed14(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (Or.all_swap(~(k => known(k)), todo, tail_all(8n, todo, ord_alltodo(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_alldone(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), span_asleep8(asleep(n8), asleep(n9), asleep(n13), asleep(n14), asleep(nap), M.len(todo), M.len(done), M.len(M.swap(todo)), ord_span(Con{8n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_yes(nap, z), swap_len(todo))))))))))))))))

def span_awake9(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +t: Nat, +u: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(1n+t, u))))), 14n), +z: {e == 0n : Nat}) ->
    T.Le(Nat.add(a, Nat.add(e, Nat.add(c, Nat.add(d, Nat.add(t, 1n+u))))), 14n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{6n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}}}}}, T.K{14n}}, T.Claim{T.V{1n}, T.K{0n}}], [a, e, c, d, t, u, b], (h, (A.le_of_eq(e, 0n, z), Unit{})), {==})

def span_asleep9(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +t: Nat, +u: Nat, +y: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(1n+t, u))))), 14n), +z: {e == 1n : Nat}, +yy: {y == t : Nat}) ->
    T.Le(Nat.add(a, Nat.add(e, Nat.add(c, Nat.add(d, Nat.add(y, u))))), 14n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{6n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.V{5n}}}}}}, T.K{14n}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{4n}, T.V{7n}}], [a, e, c, d, y, u, b, t], (h, (A.le_of_eq(e, 1n, z), (A.le_of_eq(y, t, yy), Unit{}))), {==})

def visit9(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +nap: Nat, +h: Ord(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), +z: {Nat.is_eq(nap, 60n) == False{} : Bool}) -> Ord(todo, Con{9n, done}, s0, s1, s2, s3, s4, s5, s11, s12, n8, nap, n13, n14):
  (ord_seat0(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (bed_in(asleep(n9), L.count(todo, 9n), L.count(done, 9n), asleep(nap), ord_bed9(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_no(nap, z)), (ord_bed13(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed14(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(9n, todo, ord_alltodo(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (({==}, ord_alldone(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_awake9(asleep(n8), asleep(n9), asleep(n13), asleep(n14), asleep(nap), M.len(todo), M.len(done), ord_span(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_no(nap, z))))))))))))))))

def nap9(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +nap: Nat, +h: Ord(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), +z: {Nat.is_eq(nap, 60n) == True{} : Bool}) -> Ord(M.swap(todo), done, s0, s1, s2, s3, s4, s5, s11, s12, n8, nap, n13, n14):
  (seat_swap(todo, done, 0n, s0, ord_seat0(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 1n, s1, ord_seat1(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 2n, s2, ord_seat2(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 3n, s3, ord_seat3(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 4n, s4, ord_seat4(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 5n, s5, ord_seat5(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 11n, s11, ord_seat11(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 12n, s12, ord_seat12(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 8n, n8, ord_bed8(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 9n, nap, bed_off(asleep(n9), L.count(todo, 9n), L.count(done, 9n), asleep(nap), ord_bed9(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_yes(nap, z))), (bed_swap(todo, done, 13n, n13, ord_bed13(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 14n, n14, ord_bed14(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (Or.all_swap(~(k => known(k)), todo, tail_all(9n, todo, ord_alltodo(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_alldone(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), span_asleep9(asleep(n8), asleep(n9), asleep(n13), asleep(n14), asleep(nap), M.len(todo), M.len(done), M.len(M.swap(todo)), ord_span(Con{9n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_yes(nap, z), swap_len(todo))))))))))))))))

def span_awake13(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +t: Nat, +u: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(1n+t, u))))), 14n), +z: {e == 0n : Nat}) ->
    T.Le(Nat.add(a, Nat.add(b, Nat.add(e, Nat.add(d, Nat.add(t, 1n+u))))), 14n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{6n}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}}}}}, T.K{14n}}, T.Claim{T.V{2n}, T.K{0n}}], [a, b, e, d, t, u, c], (h, (A.le_of_eq(e, 0n, z), Unit{})), {==})

def span_asleep13(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +t: Nat, +u: Nat, +y: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(1n+t, u))))), 14n), +z: {e == 1n : Nat}, +yy: {y == t : Nat}) ->
    T.Le(Nat.add(a, Nat.add(b, Nat.add(e, Nat.add(d, Nat.add(y, u))))), 14n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{6n}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.V{5n}}}}}}, T.K{14n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{4n}, T.V{7n}}], [a, b, e, d, y, u, c, t], (h, (A.le_of_eq(e, 1n, z), (A.le_of_eq(y, t, yy), Unit{}))), {==})

def visit13(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +nap: Nat, +h: Ord(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), +z: {Nat.is_eq(nap, 60n) == False{} : Bool}) -> Ord(todo, Con{13n, done}, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, nap, n14):
  (ord_seat0(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (bed_in(asleep(n13), L.count(todo, 13n), L.count(done, 13n), asleep(nap), ord_bed13(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_no(nap, z)), (ord_bed14(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (tail_all(13n, todo, ord_alltodo(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (({==}, ord_alldone(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_awake13(asleep(n8), asleep(n9), asleep(n13), asleep(n14), asleep(nap), M.len(todo), M.len(done), ord_span(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_no(nap, z))))))))))))))))

def nap13(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +nap: Nat, +h: Ord(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), +z: {Nat.is_eq(nap, 60n) == True{} : Bool}) -> Ord(M.swap(todo), done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, nap, n14):
  (seat_swap(todo, done, 0n, s0, ord_seat0(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 1n, s1, ord_seat1(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 2n, s2, ord_seat2(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 3n, s3, ord_seat3(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 4n, s4, ord_seat4(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 5n, s5, ord_seat5(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 11n, s11, ord_seat11(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 12n, s12, ord_seat12(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 8n, n8, ord_bed8(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 9n, n9, ord_bed9(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 13n, nap, bed_off(asleep(n13), L.count(todo, 13n), L.count(done, 13n), asleep(nap), ord_bed13(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_yes(nap, z))), (bed_swap(todo, done, 14n, n14, ord_bed14(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (Or.all_swap(~(k => known(k)), todo, tail_all(13n, todo, ord_alltodo(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_alldone(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), span_asleep13(asleep(n8), asleep(n9), asleep(n13), asleep(n14), asleep(nap), M.len(todo), M.len(done), M.len(M.swap(todo)), ord_span(Con{13n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_yes(nap, z), swap_len(todo))))))))))))))))

def span_awake14(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +t: Nat, +u: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(1n+t, u))))), 14n), +z: {e == 0n : Nat}) ->
    T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(e, Nat.add(t, 1n+u))))), 14n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{6n}, T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}}}}}, T.K{14n}}, T.Claim{T.V{3n}, T.K{0n}}], [a, b, c, e, t, u, d], (h, (A.le_of_eq(e, 0n, z), Unit{})), {==})

def span_asleep14(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +t: Nat, +u: Nat, +y: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(1n+t, u))))), 14n), +z: {e == 1n : Nat}, +yy: {y == t : Nat}) ->
    T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(e, Nat.add(y, u))))), 14n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{6n}, T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.V{5n}}}}}}, T.K{14n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{4n}, T.V{7n}}], [a, b, c, e, y, u, d, t], (h, (A.le_of_eq(e, 1n, z), (A.le_of_eq(y, t, yy), Unit{}))), {==})

def visit14(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +nap: Nat, +h: Ord(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), +z: {Nat.is_eq(nap, 60n) == False{} : Bool}) -> Ord(todo, Con{14n, done}, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, nap):
  (ord_seat0(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat1(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat2(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat3(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat4(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat5(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat11(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_seat12(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed8(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed9(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (ord_bed13(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), (bed_in(asleep(n14), L.count(todo, 14n), L.count(done, 14n), asleep(nap), ord_bed14(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_no(nap, z)), (tail_all(14n, todo, ord_alltodo(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (({==}, ord_alldone(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), span_awake14(asleep(n8), asleep(n9), asleep(n13), asleep(n14), asleep(nap), M.len(todo), M.len(done), ord_span(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_no(nap, z))))))))))))))))

def nap14(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +nap: Nat, +h: Ord(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), +z: {Nat.is_eq(nap, 60n) == True{} : Bool}) -> Ord(M.swap(todo), done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, nap):
  (seat_swap(todo, done, 0n, s0, ord_seat0(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 1n, s1, ord_seat1(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 2n, s2, ord_seat2(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 3n, s3, ord_seat3(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 4n, s4, ord_seat4(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 5n, s5, ord_seat5(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 11n, s11, ord_seat11(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_swap(todo, done, 12n, s12, ord_seat12(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 8n, n8, ord_bed8(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 9n, n9, ord_bed9(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 13n, n13, ord_bed13(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_swap(todo, done, 14n, nap, bed_off(asleep(n14), L.count(todo, 14n), L.count(done, 14n), asleep(nap), ord_bed14(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_yes(nap, z))), (Or.all_swap(~(k => known(k)), todo, tail_all(14n, todo, ord_alltodo(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h))), (ord_alldone(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), span_asleep14(asleep(n8), asleep(n9), asleep(n13), asleep(n14), asleep(nap), M.len(todo), M.len(done), M.len(M.swap(todo)), ord_span(Con{14n, todo}, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), nap_yes(nap, z), swap_len(todo))))))))))))))))

# ---- A belt that wakes ----

def count_woke(woke: Bool, +i: Nat, +xs: +List<Nat>, +k: Nat) -> {L.count(M.wake(woke, i, xs), k) == Nat.add(L.count(xs, k), Nat.mul(M.ones(woke), Or.one(i, k))) : Nat}:
  match woke:
    case False{}:
      Equal.sym(Nat, Nat.add(L.count(xs, k), 0n), L.count(xs, k), A.add_zero(L.count(xs, k)))
    case True{}:
      %Equal.sym(Nat, Nat.add(Or.one(i, k), 0n), Or.one(i, k), A.add_zero(Or.one(i, k))) : {L.count(M.wake(True{}, i, xs), k) == Nat.add(L.count(xs, k), _) : Nat}
      Or.count_wake(xs, i, k)

def len_woke(woke: Bool, +i: Nat, +xs: +List<Nat>) -> {M.len(M.wake(woke, i, xs)) == Nat.add(M.ones(woke), M.len(xs)) : Nat}:
  match woke:
    case False{}:
      {==}
    case True{}:
      Or.len_wake(xs, i)

def all_woke(woke: Bool, +i: Nat, +xs: +List<Nat>, +g: M.Yes(known(i)), +a: Or.All(~(k => known(k)), xs)) -> Or.All(~(k => known(k)), M.wake(woke, i, xs)):
  match woke:
    case False{}:
      a
    case True{}:
      Or.all_wake(~(k => known(k)), xs, i, a, g)

def other(+woke: Bool, +i: Nat, +xs: +List<Nat>, +k: Nat, +ne: {Or.one(i, k) == 0n : Nat}) -> {L.count(xs, k) == L.count(M.wake(woke, i, xs), k) : Nat}:
  %Equal.sym(Nat, L.count(M.wake(woke, i, xs), k), Nat.add(L.count(xs, k), Nat.mul(M.ones(woke), Or.one(i, k))), count_woke(woke, i, xs, k)) : {L.count(xs, k) == _ : Nat}
  %Equal.sym(Nat, Or.one(i, k), 0n, ne) : {L.count(xs, k) == Nat.add(L.count(xs, k), Nat.mul(M.ones(woke), _)) : Nat}
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 0n), 0n, A.mul_zero(M.ones(woke))) : {L.count(xs, k) == Nat.add(L.count(xs, k), _) : Nat}
  Equal.sym(Nat, Nat.add(L.count(xs, k), 0n), L.count(xs, k), A.add_zero(L.count(xs, k)))

def own(+woke: Bool, +i: Nat, +xs: +List<Nat>, +eq: {Or.one(i, i) == 1n : Nat}) -> {L.count(M.wake(woke, i, xs), i) == Nat.add(L.count(xs, i), M.ones(woke)) : Nat}:
  %Equal.sym(Nat, L.count(M.wake(woke, i, xs), i), Nat.add(L.count(xs, i), Nat.mul(M.ones(woke), Or.one(i, i))), count_woke(woke, i, xs, i)) : {_ == Nat.add(L.count(xs, i), M.ones(woke)) : Nat}
  %Equal.sym(Nat, Or.one(i, i), 1n, eq) : {Nat.add(L.count(xs, i), Nat.mul(M.ones(woke), _)) == Nat.add(L.count(xs, i), M.ones(woke)) : Nat}
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 1n), M.ones(woke), A.mul_one(M.ones(woke))) : {Nat.add(L.count(xs, i), _) == Nat.add(L.count(xs, i), M.ones(woke)) : Nat}
  {==}

def seat_wake(+woke: Bool, +i: Nat, +xs: +List<Nat>, +done: +List<Nat>, +k: Nat, +s: Nat, +ne: {Or.one(i, k) == 0n : Nat}, +h: Seat(xs, done, k, s)) -> Seat(M.wake(woke, i, xs), done, k, s):
  %other(woke, i, xs, k, ne) : M.Both({Nat.add(_, s) == 1n : Nat}, {L.count(done, k) == s : Nat})
  h

def bed_wake(+woke: Bool, +i: Nat, +xs: +List<Nat>, +done: +List<Nat>, +k: Nat, +nap: Nat, +ne: {Or.one(i, k) == 0n : Nat}, +h: Bed(xs, done, k, nap)) -> Bed(M.wake(woke, i, xs), done, k, nap):
  %other(woke, i, xs, k, ne) : {Nat.add(asleep(nap), Nat.add(_, L.count(done, k))) == 1n : Nat}
  h

def woke_one(+woke: Bool, +nap: Nat, +e: {woke == Nat.is_eq(nap, 60n) : Bool}) -> {asleep(nap) == M.ones(woke) : Nat}:
  %Equal.sym(Bool, woke, Nat.is_eq(nap, 60n), e) : {asleep(nap) == M.ones(_) : Nat}
  {==}

def bed_own(+a: Nat, +x: Nat, +y: Nat, +c: Nat, +w: Nat, +h: {Nat.add(a, Nat.add(x, y)) == 1n : Nat}, +cc: {c == Nat.add(x, w) : Nat}, +ww: {a == w : Nat}) ->
    {Nat.add(0n, Nat.add(c, y)) == 1n : Nat}:
  A.le_antisym(Nat.add(0n, Nat.add(c, y)), 1n, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}, T.K{1n}}, [T.Claim{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}, T.K{1n}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}], [c, y, a, x, w], (A.le_of_eq(Nat.add(a, Nat.add(x, y)), 1n, h), (A.le_of_eq(c, Nat.add(x, w), cc), (A.le_of_eq(w, a, Equal.sym(Nat, a, w, ww)), Unit{}))), {==}), T.lin(T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}}, [T.Claim{T.K{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{0n}}, T.Claim{T.V{2n}, T.V{4n}}], [c, y, a, x, w], (A.le_of_eq(1n, Nat.add(a, Nat.add(x, y)), Equal.sym(Nat, Nat.add(a, Nat.add(x, y)), 1n, h)), (A.le_of_eq(Nat.add(x, w), c, Equal.sym(Nat, c, Nat.add(x, w), cc)), (A.le_of_eq(a, w, ww), Unit{}))), {==}))

def span_wake8(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +t: Nat, +u: Nat, +y: Nat, +w: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(t, u))))), 14n), +yy: {y == Nat.add(w, t) : Nat}, +ww: {a == w : Nat}) ->
    T.Le(Nat.add(0n, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(y, u))))), 14n):
  T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{6n}, T.V{4n}}}}}}, T.K{14n}}, T.Claim{T.V{3n}, T.Plus{T.V{7n}, T.V{6n}}}, T.Claim{T.V{7n}, T.V{5n}}], [b, c, d, y, u, a, t, w], (h, (A.le_of_eq(y, Nat.add(w, t), yy), (A.le_of_eq(w, a, Equal.sym(Nat, a, w, ww)), Unit{}))), {==})

def wake8(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +woke: Bool, +h: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), +e: {woke == Nat.is_eq(n8, 60n) : Bool}) -> Ord(M.wake(woke, 8n, todo), done, s0, s1, s2, s3, s4, s5, s11, s12, 0n, n9, n13, n14):
  (seat_wake(woke, 8n, todo, done, 0n, s0, {==}, ord_seat0(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 8n, todo, done, 1n, s1, {==}, ord_seat1(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 8n, todo, done, 2n, s2, {==}, ord_seat2(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 8n, todo, done, 3n, s3, {==}, ord_seat3(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 8n, todo, done, 4n, s4, {==}, ord_seat4(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 8n, todo, done, 5n, s5, {==}, ord_seat5(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 8n, todo, done, 11n, s11, {==}, ord_seat11(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 8n, todo, done, 12n, s12, {==}, ord_seat12(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_own(asleep(n8), L.count(todo, 8n), L.count(done, 8n), L.count(M.wake(woke, 8n, todo), 8n), M.ones(woke), ord_bed8(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), own(woke, 8n, todo, {==}), woke_one(woke, n8, e)), (bed_wake(woke, 8n, todo, done, 9n, n9, {==}, ord_bed9(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_wake(woke, 8n, todo, done, 13n, n13, {==}, ord_bed13(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_wake(woke, 8n, todo, done, 14n, n14, {==}, ord_bed14(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (all_woke(woke, 8n, todo, {==}, ord_alltodo(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (ord_alldone(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), span_wake8(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), M.len(M.wake(woke, 8n, todo)), M.ones(woke), ord_span(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), len_woke(woke, 8n, todo), woke_one(woke, n8, e))))))))))))))))

def span_wake9(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +t: Nat, +u: Nat, +y: Nat, +w: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(t, u))))), 14n), +yy: {y == Nat.add(w, t) : Nat}, +ww: {b == w : Nat}) ->
    T.Le(Nat.add(a, Nat.add(0n, Nat.add(c, Nat.add(d, Nat.add(y, u))))), 14n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{6n}, T.V{4n}}}}}}, T.K{14n}}, T.Claim{T.V{3n}, T.Plus{T.V{7n}, T.V{6n}}}, T.Claim{T.V{7n}, T.V{5n}}], [a, c, d, y, u, b, t, w], (h, (A.le_of_eq(y, Nat.add(w, t), yy), (A.le_of_eq(w, b, Equal.sym(Nat, b, w, ww)), Unit{}))), {==})

def wake9(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +woke: Bool, +h: Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), +e: {woke == Nat.is_eq(n9, 60n) : Bool}) -> Ord(M.wake(woke, 9n, todo), done, s0, s1, s2, s3, s4, s5, s11, s12, n8, 0n, n13, n14):
  (seat_wake(woke, 9n, todo, done, 0n, s0, {==}, ord_seat0(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 9n, todo, done, 1n, s1, {==}, ord_seat1(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 9n, todo, done, 2n, s2, {==}, ord_seat2(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 9n, todo, done, 3n, s3, {==}, ord_seat3(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 9n, todo, done, 4n, s4, {==}, ord_seat4(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 9n, todo, done, 5n, s5, {==}, ord_seat5(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 9n, todo, done, 11n, s11, {==}, ord_seat11(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (seat_wake(woke, 9n, todo, done, 12n, s12, {==}, ord_seat12(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_wake(woke, 9n, todo, done, 8n, n8, {==}, ord_bed8(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_own(asleep(n9), L.count(todo, 9n), L.count(done, 9n), L.count(M.wake(woke, 9n, todo), 9n), M.ones(woke), ord_bed9(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), own(woke, 9n, todo, {==}), woke_one(woke, n9, e)), (bed_wake(woke, 9n, todo, done, 13n, n13, {==}, ord_bed13(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (bed_wake(woke, 9n, todo, done, 14n, n14, {==}, ord_bed14(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (all_woke(woke, 9n, todo, {==}, ord_alltodo(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h)), (ord_alldone(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), span_wake9(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), M.len(M.wake(woke, 9n, todo)), M.ones(woke), ord_span(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, h), len_woke(woke, 9n, todo), woke_one(woke, n9, e))))))))))))))))

