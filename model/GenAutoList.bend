import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenBlocks.bend as G
import ./GenAutoRead.bend as Rd
import ./GenAutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Order.bend as Or
import ./Timing.bend as T

# One block of a print changes: what is known about all the others stays.

# How the lists of blocks change with block j. Keep: not at all. Wake: it was
# asleep and is listed again. Pop: its update is done. Nap: it fell asleep in it.
type Shift is Data:
  Keep{}
  Wake{}
  Pop{}
  Nap{}

def todo0(h: Shift, j: Nat, todo: +List<Nat>) -> +List<Nat>:
  match h:
    case Keep{}:
      todo
    case Wake{}:
      todo
    case Pop{}:
      j <> todo
    case Nap{}:
      j <> todo

def todo1(h: Shift, j: Nat, todo: +List<Nat>) -> +List<Nat>:
  match h:
    case Keep{}:
      todo
    case Wake{}:
      M.wake(True{}, j, todo)
    case Pop{}:
      todo
    case Nap{}:
      M.swap(todo)

def done1(h: Shift, j: Nat, done: +List<Nat>) -> +List<Nat>:
  match h:
    case Pop{}:
      j <> done
    case o:
      done

def other(+j: Nat, +x: Nat, +a: Nat, +ne: M.No(Nat.is_eq(j, x))) -> {Nat.add(M.ones(Nat.is_eq(j, x)), a) == a : Nat}:
  %Equal.sym(Bool, Nat.is_eq(j, x), False{}, ne) : {Nat.add(M.ones(_), a) == a : Nat}
  {==}

def other_end(+j: Nat, +x: Nat, +a: Nat, +ne: M.No(Nat.is_eq(j, x))) -> {Nat.add(a, M.ones(Nat.is_eq(j, x))) == a : Nat}:
  %Equal.sym(Bool, Nat.is_eq(j, x), False{}, ne) : {Nat.add(a, M.ones(_)) == a : Nat}
  A.add_zero(a)

def todo_same(h: Shift, +j: Nat, +x: Nat, +todo: +List<Nat>, +ne: M.No(Nat.is_eq(j, x))) -> {L.count(todo1(h, j, todo), x) == L.count(todo0(h, j, todo), x) : Nat}:
  match h:
    case Keep{}:
      {==}
    case Wake{}:
      Equal.trans(Nat, L.count(M.wake(True{}, j, todo), x), Nat.add(L.count(todo, x), Or.one(j, x)), L.count(todo, x), Or.count_wake(todo, j, x), other_end(j, x, L.count(todo, x), ne))
    case Pop{}:
      Equal.sym(Nat, L.count(j <> todo, x), L.count(todo, x), other(j, x, L.count(todo, x), ne))
    case Nap{}:
      Equal.trans(Nat, L.count(M.swap(todo), x), L.count(todo, x), L.count(j <> todo, x), Or.count_swap(todo, x),
        Equal.sym(Nat, L.count(j <> todo, x), L.count(todo, x), other(j, x, L.count(todo, x), ne)))

def done_same(h: Shift, +j: Nat, +x: Nat, +done: +List<Nat>, +ne: M.No(Nat.is_eq(j, x))) -> {L.count(done1(h, j, done), x) == L.count(done, x) : Nat}:
  match h:
    case Keep{}:
      {==}
    case Wake{}:
      {==}
    case Pop{}:
      other(j, x, L.count(done, x), ne)
    case Nap{}:
      {==}

def queue_other(+h: Shift, +j: Nat, +k: Nat, +x: C.Spot, +c: G.Cell, +todo: +List<Nat>, +done: +List<Nat>, +ne: M.No(Nat.is_eq(j, k)), +q: Sp.Queue(k, x, c, todo0(h, j, todo), done)) ->
    Sp.Queue(k, x, c, todo1(h, j, todo), done1(h, j, done)):
  (a, b) = q
  (u, v) = b
  (Equal.trans(Nat, L.count(todo1(h, j, todo), k), L.count(todo0(h, j, todo), k), M.ones(Sp.fresh_of(x)), todo_same(h, j, k, todo, ne), a),
    (Equal.trans(Nat, L.count(done1(h, j, done), k), L.count(done, k), M.ones(Sp.live(x) && (Bool.not(Sp.fresh_of(x)) && Bool.not(G.cell_asleep(c)))), done_same(h, j, k, done, ne), u), v))

def below_ne(a: Nat, +b: Nat, +h: T.Le(1n+a, b)) -> M.No(Nat.is_eq(a, b)):
  match a b:
    case +a 0n:
      Empty.absurd(M.No(Nat.is_eq(a, 0n)), A.false_true(h))
    case 0n 1n+y:
      {==}
    case 1n++x 1n++y:
      below_ne(x, y, h)

def above_ne(a: Nat, +b: Nat, +h: T.Le(1n+b, a)) -> M.No(Nat.is_eq(a, b)):
  match a b:
    case 0n +b:
      Empty.absurd(M.No(Nat.is_eq(0n, b)), A.false_true(h))
    case 1n+x 0n:
      {==}
    case 1n++x 1n++y:
      above_ne(x, y, h)

# The entries behind the changed one.
def good_past(parts: +List<G.Part>, spots: +List<C.Spot>, cells: +List<G.Cell>, olds: +List<G.Cell>, +e: Sp.Rule, +h: Shift, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat,
  +past: T.Le(1n+j, k), +good: Sp.Good(parts, spots, cells, olds, e, todo0(h, j, todo), done, k)) -> Sp.Good(parts, spots, cells, olds, e, todo1(h, j, todo), done1(h, j, done), k):
  match parts spots cells olds:
    case Nil{} Nil{} Nil{} Nil{}:
      Unit{}
    case Con{+p, +ps} Con{+x, +xs} Con{+c, +cs} Con{+c0, +os}:
      (h0, r) = good
      (f, q) = h0
      ((f, queue_other(h, j, k, x, c, todo, done, below_ne(j, k, past), q)), good_past(ps, xs, cs, os, e, h, j, todo, done, 1n+k, A.le_trans(1n+j, k, 1n+k, past, A.le_succ(k)), r))
    case Nil{} Nil{} Nil{} Con{+d0, +d1}:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, Nil{}, (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Nil{} Con{+c0, +c1} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, (c0 <> c1), Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Nil{} Con{+c0, +c1} Con{+d0, +d1}:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, (c0 <> c1), (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Con{+b0, +b1} Nil{} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, (b0 <> b1), Nil{}, Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Con{+b0, +b1} Nil{} Con{+d0, +d1}:
      Empty.absurd(Sp.Good(Nil{}, (b0 <> b1), Nil{}, (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, (b0 <> b1), (c0 <> c1), Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Con{+d0, +d1}:
      Empty.absurd(Sp.Good(Nil{}, (b0 <> b1), (c0 <> c1), (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Nil{} Nil{} Nil{}:
      Empty.absurd(Sp.Good((a0 <> a1), Nil{}, Nil{}, Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Nil{} Nil{} Con{+d0, +d1}:
      Empty.absurd(Sp.Good((a0 <> a1), Nil{}, Nil{}, (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Nil{}:
      Empty.absurd(Sp.Good((a0 <> a1), Nil{}, (c0 <> c1), Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Con{+d0, +d1}:
      Empty.absurd(Sp.Good((a0 <> a1), Nil{}, (c0 <> c1), (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Nil{}:
      Empty.absurd(Sp.Good((a0 <> a1), (b0 <> b1), Nil{}, Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Con{+d0, +d1}:
      Empty.absurd(Sp.Good((a0 <> a1), (b0 <> b1), Nil{}, (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Con{+c0, +c1} Nil{}:
      Empty.absurd(Sp.Good((a0 <> a1), (b0 <> b1), (c0 <> c1), Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)

law good_set:
  for parts: +List<G.Part>
  for spots: +List<C.Spot>
  for cells: +List<G.Cell>
  for olds: +List<G.Cell>
  for n: Nat
  for +e: Sp.Rule
  for +h: Shift
  for +j: Nat
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +k: Nat
  for +p: G.Part
  for +c0: G.Cell
  for +y: C.Spot
  for +d: G.Cell
  for +at: {Nat.add(n, k) == j : Nat}
  for +good: Sp.Good(parts, spots, cells, olds, e, todo0(h, j, todo), done, k)
  for +gp: {List.get(&2, G.Part, parts, n) == Some{p} : Maybe<&2, G.Part>}
  for +go: {List.get(&2, G.Cell, olds, n) == Some{c0} : Maybe<&2, G.Cell>}
  for +fit: Sp.Fit(e, p, y, d, c0)
  for +queue: Sp.Queue(j, y, d, todo1(h, j, todo), done1(h, j, done))
  Sp.Good(parts, List.set(&2, C.Spot, spots, n, y), List.set(&2, G.Cell, cells, n, d), olds, e, todo1(h, j, todo), done1(h, j, done), k)

def good_set(parts, spots, cells, olds, n, e, h, j, todo, done, k, p, c0, y, d, at, good, gp, go, fit, queue):
  match parts spots cells olds n:
    case Nil{} Nil{} Nil{} Nil{} n:
      Unit{}
    case Con{+q, +ps} Con{+x, +xs} Con{+c, +cs} Con{+b0, +os} 0n:
      (h0, r) = good
      ((
        (%Equal.sym(G.Part, q, p, Su.some_is(~G.Part, q, p, gp)) : Sp.Fit(e, _, y, d, b0)
         %Equal.sym(G.Cell, b0, c0, Su.some_is(~G.Cell, b0, c0, go)) : Sp.Fit(e, p, y, d, _)
         fit),
        (%Equal.sym(Nat, k, j, at) : Sp.Queue(_, y, d, todo1(h, j, todo), done1(h, j, done))
         queue)),
        good_past(ps, xs, cs, os, e, h, j, todo, done, 1n+k, A.le_of_eq(1n+j, 1n+k, A.succ_cong(j, k, Equal.sym(Nat, k, j, at))), r))
    case Con{+q, +ps} Con{+x, +xs} Con{+c, +cs} Con{+b0, +os} 1n++m:
      (h0, r) = good
      (f, u) = h0
      +far = {(%at : T.Le(1n+k, _)
        A.le_add_l(m, k)) : T.Le(1n+k, j)}
      ((f, queue_other(h, j, k, x, c, todo, done, above_ne(j, k, far), u)),
        good_set(ps, xs, cs, os, m, e, h, j, todo, done, 1n+k, p, c0, y, d, Rd.step_index(m, k, j, at), r, gp, go, fit, queue))
    case Nil{} Nil{} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good(Nil{}, List.set(&2, C.Spot, Nil{}, n, y), List.set(&2, G.Cell, Nil{}, n, d), (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Nil{} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Sp.Good(Nil{}, List.set(&2, C.Spot, Nil{}, n, y), List.set(&2, G.Cell, (c0 <> c1), n, d), Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Nil{} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good(Nil{}, List.set(&2, C.Spot, Nil{}, n, y), List.set(&2, G.Cell, (c0 <> c1), n, d), (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Con{+b0, +b1} Nil{} Nil{} +n:
      Empty.absurd(Sp.Good(Nil{}, List.set(&2, C.Spot, (b0 <> b1), n, y), List.set(&2, G.Cell, Nil{}, n, d), Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Con{+b0, +b1} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good(Nil{}, List.set(&2, C.Spot, (b0 <> b1), n, y), List.set(&2, G.Cell, Nil{}, n, d), (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Sp.Good(Nil{}, List.set(&2, C.Spot, (b0 <> b1), n, y), List.set(&2, G.Cell, (c0 <> c1), n, d), Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good(Nil{}, List.set(&2, C.Spot, (b0 <> b1), n, y), List.set(&2, G.Cell, (c0 <> c1), n, d), (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Nil{} Nil{} Nil{} +n:
      Empty.absurd(Sp.Good((a0 <> a1), List.set(&2, C.Spot, Nil{}, n, y), List.set(&2, G.Cell, Nil{}, n, d), Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Nil{} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good((a0 <> a1), List.set(&2, C.Spot, Nil{}, n, y), List.set(&2, G.Cell, Nil{}, n, d), (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Sp.Good((a0 <> a1), List.set(&2, C.Spot, Nil{}, n, y), List.set(&2, G.Cell, (c0 <> c1), n, d), Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good((a0 <> a1), List.set(&2, C.Spot, Nil{}, n, y), List.set(&2, G.Cell, (c0 <> c1), n, d), (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Nil{} +n:
      Empty.absurd(Sp.Good((a0 <> a1), List.set(&2, C.Spot, (b0 <> b1), n, y), List.set(&2, G.Cell, Nil{}, n, d), Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good((a0 <> a1), List.set(&2, C.Spot, (b0 <> b1), n, y), List.set(&2, G.Cell, Nil{}, n, d), (d0 <> d1), e, todo1(h, j, todo), done1(h, j, done), k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Sp.Good((a0 <> a1), List.set(&2, C.Spot, (b0 <> b1), n, y), List.set(&2, G.Cell, (c0 <> c1), n, d), Nil{}, e, todo1(h, j, todo), done1(h, j, done), k), good)
