import Base
import ../Objective.bend as O
import ./Arith.bend as A
import ./Game.bend as Game
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T
import ./UnitBest.bend as B
import ./UnitLaw.bend as L

# The nova takes three items. Its print is 3x5: three conveyors below the factory
# and the node above it. It keeps up, and no legal print beats it: a box of
# 12 tiles has only three beside the factory, for four blocks, and no box a
# factory fits in has 13 or 14.

def Le(a: Nat, b: Nat) -> Data:
  {Nat.is_le(a, b) == True{} : Bool}

# ---- Counting tiles ----

type Cell is Data:
  Cell{x: Nat, y: Nat}

def spot(+x: Nat, +y: Nat, +n: Nat, +u: Nat, +v: Nat) -> Bool:
  (Nat.is_le(x, u) && Nat.is_le(1n+u, Nat.add(x, n))) && (Nat.is_le(y, v) && Nat.is_le(1n+v, Nat.add(y, n)))

# Does the part take the tile? The factory takes all of its nine, a block that has
# to be there at least its corner, and other blocks aren't counted.
def takes(p: L.Part, c: Cell) -> Bool:
  match p c:
    case L.Part{L.Factory{q, r}, x, y} Cell{u, v}:
      spot(x, y, 3n, u, v)
    case L.Part{L.Extra{n, k}, x, y} Cell{u, v}:
      False{}
    case L.Part{L.Conveyor{r, i, f}, x, y} Cell{u, v}:
      spot(x, y, 1n, u, v)
    case L.Part{L.Inlet{n, k, i, f}, x, y} Cell{u, v}:
      spot(x, y, 1n, u, v)
    case L.Part{L.Node{}, x, y} Cell{u, v}:
      spot(x, y, 1n, u, v)
    case L.Part{L.LargeNode{}, x, y} Cell{u, v}:
      spot(x, y, 1n, u, v)

def hits(ps: +List<L.Part>, +c: Cell) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{p, r}:
      Nat.add(M.ones(takes(p, c)), hits(r, c))

def one(cs: +List<Cell>, +p: L.Part) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{c, r}:
      Nat.add(M.ones(takes(p, c)), one(r, p))

def all(cs: +List<Cell>, +ps: +List<L.Part>) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{c, r}:
      Nat.add(hits(ps, c), all(r, ps))

def join(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +t: Nat, +h: Le(Nat.add(c, d), t)) -> Le(Nat.add(Nat.add(a, c), Nat.add(b, d)), Nat.add(Nat.add(a, b), t)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}], [a, c, b, d, t], (h, Unit{}), {==})

def all_one(cs: +List<Cell>, +p: L.Part, +r: +List<L.Part>) -> Le(Nat.add(one(cs, p), all(cs, r)), all(cs, p <> r)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +more}:
      join(M.ones(takes(p, c)), hits(r, c), one(more, p), all(more, r), all(more, p <> r), all_one(more, p, r))

# ---- No tile twice ----

def In(+x: Nat, +n: Nat, +u: Nat) -> Data:
  M.Both(Le(x, u), Le(Nat.add(1n, u), Nat.add(x, n)))

# Spans that share u aren't beside each other.
def shares(+x: Nat, +n: Nat, +y: Nat, +m: Nat, +u: Nat, o: Le(Nat.add(x, n), y) | Le(Nat.add(y, m), x), i: In(x, n, u), j: In(y, m, u)) -> Empty:
  match o:
    case Inl{+c}:
      (a, +b) = i
      (+d, e) = j
      A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{0n}}], [u, x, n, y], (b, (c, (d, Unit{}))), {==}))
    case Inr{+c}:
      (+a, b) = i
      (d, +e) = j
      A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{0n}}], [u, y, m, x], (e, (c, (a, Unit{}))), {==}))

def spot_in(+x: Nat, +y: Nat, +n: Nat, +u: Nat, +v: Nat, +s: M.Yes(spot(x, y, n, u, v))) -> M.Both(In(x, n, u), In(y, n, v)):
  +a = {M.left(Nat.is_le(x, u) && Nat.is_le(1n+u, Nat.add(x, n)), Nat.is_le(y, v) && Nat.is_le(1n+v, Nat.add(y, n)), s) : M.Yes(Nat.is_le(x, u) && Nat.is_le(1n+u, Nat.add(x, n)))}
  +b = {M.right(Nat.is_le(x, u) && Nat.is_le(1n+u, Nat.add(x, n)), Nat.is_le(y, v) && Nat.is_le(1n+v, Nat.add(y, n)), s) : M.Yes(Nat.is_le(y, v) && Nat.is_le(1n+v, Nat.add(y, n)))}
  ((M.left(Nat.is_le(x, u), Nat.is_le(1n+u, Nat.add(x, n)), a), M.right(Nat.is_le(x, u), Nat.is_le(1n+u, Nat.add(x, n)), a)),
    (M.left(Nat.is_le(y, v), Nat.is_le(1n+v, Nat.add(y, n)), b), M.right(Nat.is_le(y, v), Nat.is_le(1n+v, Nat.add(y, n)), b)))

def wide(+x: Nat, +n: Nat, +u: Nat, +one: Le(1n, n), i: In(x, 1n, u)) -> In(x, n, u):
  (+a, +b) = i
  (a, T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{1n}}}, T.Claim{T.K{1n}, T.V{2n}}], [u, x, n], (b, (one, Unit{})), {==}))

def wide_both(+x: Nat, +y: Nat, +n: Nat, +u: Nat, +v: Nat, +one: Le(1n, n), i: M.Both(In(x, 1n, u), In(y, 1n, v))) -> M.Both(In(x, n, u), In(y, n, v)):
  (a, b) = i
  (wide(x, n, u, one, a), wide(y, n, v, one, b))

def Where(p: L.Part, c: Cell) -> Data:
  match p c:
    case L.Part{+b, +x, +y} Cell{+u, +v}:
      M.Both(In(x, L.size(b), u), In(y, L.size(b), v))

def taken(p: L.Part, c: Cell, +w: Nat, +h: Nat, +so: M.Yes(L.sound(w, h, p)), +t: M.Yes(takes(p, c))) -> Where(p, c):
  match p c:
    case L.Part{L.Factory{q, r}, +x, +y} Cell{+u, +v}:
      spot_in(x, y, 3n, u, v, t)
    case L.Part{L.Extra{n, k}, +x, +y} Cell{+u, +v}:
      Empty.absurd(M.Both(In(x, n, u), In(y, n, v)), A.false_true(t))
    case L.Part{L.Conveyor{r, i, f}, +x, +y} Cell{+u, +v}:
      spot_in(x, y, 1n, u, v, t)
    case L.Part{L.Inlet{+n, +k, i, +f}, +x, +y} Cell{+u, +v}:
      wide_both(x, y, n, u, v, M.left(Nat.is_le(1n, n), Nat.is_le(1n, k), M.left(Nat.is_le(1n, n) && Nat.is_le(1n, k), L.at_edge(f, w, h, x, y, n), so)), spot_in(x, y, 1n, u, v, t))
    case L.Part{L.Node{}, +x, +y} Cell{+u, +v}:
      spot_in(x, y, 1n, u, v, t)
    case L.Part{L.LargeNode{}, +x, +y} Cell{+u, +v}:
      wide_both(x, y, 2n, u, v, {==}, spot_in(x, y, 1n, u, v, t))

def clash_go(+x: Nat, +y: Nat, +n: Nat, +a: Nat, +b: Nat, +m: Nat, +u: Nat, +v: Nat, i: M.Both(In(x, n, u), In(y, n, v)), j: M.Both(In(a, m, u), In(b, m, v)),
  o: M.Yes(L.beside(x, n, a, m)) | M.Yes(L.beside(y, n, b, m))) -> Empty:
  match o:
    case Inl{e}:
      shares(x, n, a, m, u, B.either(Nat.is_le(Nat.add(x, n), a), Nat.is_le(Nat.add(a, m), x), e), T.first(In(x, n, u), In(y, n, v), i), T.first(In(a, m, u), In(b, m, v), j))
    case Inr{e}:
      shares(y, n, b, m, v, B.either(Nat.is_le(Nat.add(y, n), b), Nat.is_le(Nat.add(b, m), y), e), T.second(In(x, n, u), In(y, n, v), i), T.second(In(a, m, u), In(b, m, v), j))

def clash(p: L.Part, q: L.Part, c: Cell, i: Where(p, c), j: Where(q, c), +s: M.Yes(L.apart(p, q))) -> Empty:
  match p q c:
    case L.Part{+b, +x, +y} L.Part{+d, +a, +e} Cell{+u, +v}:
      clash_go(x, y, L.size(b), a, e, L.size(d), u, v, i, j, B.either(L.beside(x, L.size(b), a, L.size(d)), L.beside(y, L.size(b), e, L.size(d)), s))

def sound_of(+p: L.Part, +r: +List<L.Part>, +w: Nat, +h: Nat, +e: M.Yes(L.placed(p <> r, w, h))) -> M.Yes(L.sound(w, h, p)):
  M.right(L.inside(w, h, p), L.sound(w, h, p), M.left(L.inside(w, h, p) && L.sound(w, h, p), L.placed(r, w, h), e))

def none_go(b: Bool, +n: Nat, no: M.Yes(b) -> Empty, +h: Le(n, 0n)) -> Le(Nat.add(M.ones(b), n), 0n):
  match b:
    case True{}:
      Empty.absurd(Le(1n+n, 0n), no({==}))
    case False{}:
      h

# A tile p takes is taken by none of the others.
def none(ps: +List<L.Part>, +p: L.Part, +c: Cell, +w: Nat, +h: Nat, +wp: Where(p, c), +pl: M.Yes(L.placed(ps, w, h)), +s: M.Yes(L.apart_all(p, ps))) -> Le(hits(ps, c), 0n):
  match ps:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      none_go(takes(q, c), hits(r, c), +t => clash(p, q, c, wp, taken(q, c, w, h, sound_of(q, r, w, h, pl), t), M.left(L.apart(p, q), L.apart_all(p, r), s)),
        none(r, p, c, w, h, wp, B.in_rest(q, r, w, h, pl), M.right(L.apart(p, q), L.apart_all(p, r), s)))

def once_go(b: Bool, +n: Nat, if_so: M.Yes(b) -> Le(n, 0n), +h: Le(n, 1n)) -> Le(Nat.add(M.ones(b), n), 1n):
  match b:
    case True{}:
      if_so({==})
    case False{}:
      h

def once(ps: +List<L.Part>, +c: Cell, +w: Nat, +h: Nat, +pl: M.Yes(L.placed(ps, w, h)), +dj: M.Yes(L.disjoint(ps))) -> Le(hits(ps, c), 1n):
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      once_go(takes(p, c), hits(r, c), +t => none(r, p, c, w, h, taken(p, c, w, h, sound_of(p, r, w, h, pl), t), B.in_rest(p, r, w, h, pl), M.left(L.apart_all(p, r), L.disjoint(r), dj)),
        once(r, c, w, h, B.in_rest(p, r, w, h, pl), M.right(L.apart_all(p, r), L.disjoint(r), dj)))

def plus_one(+a: Nat, +b: Nat, +n: Nat, +x: Le(a, 1n), +y: Le(b, n)) -> Le(Nat.add(a, b), Nat.add(1n, n)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.V{2n}}], [a, b, n], (x, (y, Unit{})), {==})

def filled(cs: +List<Cell>, +ps: +List<L.Part>, +w: Nat, +h: Nat, +pl: M.Yes(L.placed(ps, w, h)), +dj: M.Yes(L.disjoint(ps))) -> Le(all(cs, ps), List.length(&2, Cell, cs)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      plus_one(hits(ps, c), all(r, ps), List.length(&2, Cell, r), once(ps, c, w, h, pl, dj), filled(r, ps, w, h, pl, dj))

def small(+x: Nat, +n: Nat, +w: Nat, +one: Le(1n, n), +a: Le(Nat.add(x, n), w)) -> Le(Nat.add(1n, x), w):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}, T.Claim{T.K{1n}, T.V{2n}}], [x, w, n], (a, (one, Unit{})), {==})

def far(+k: Nat, +a: Le(Nat.add(k, 3n), 2n)) -> Le(1n, 0n):
  T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{3n}}, T.K{2n}}], [k], (a, Unit{}), {==})

# ---- Four blocks and a factory take 13 tiles ----

def tally(+u: L.Unit1, +ns: +List<L.Need>, +ps: +List<L.Part>) -> Nat:
  Nat.add(Nat.add(B.worth(L.some_factory(ps, u), 9n), B.worth(L.some_node(ps), 1n)), B.met(ns, ps))

def nine(b: Bool) -> Le(B.worth(b, 9n), 9n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def node_go(b: Bool, +f: Nat, +k: Nat, +c: Nat, +all: Nat, +e: Le(1n, c), +h: Le(Nat.add(Nat.add(f, B.worth(b, 1n)), k), all)) -> Le(Nat.add(Nat.add(f, 1n), k), Nat.add(c, all)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.K{1n}, T.V{2n}}, T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{1n}}, T.V{3n}}], [f, k, c, all, B.worth(b, 1n)], (e, (h, Unit{})), {==})

def through(+t: Nat, +c: Nat, +a: Nat, +b: Nat, +h: Le(t, Nat.add(c, a)), +g: Le(Nat.add(c, a), b)) -> Le(t, b):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}], [t, b, c, a], (h, (g, Unit{})), {==})

def cells34() -> +List<Cell>:
  [Cell{0n, 0n}, Cell{0n, 1n}, Cell{0n, 2n}, Cell{0n, 3n}, Cell{1n, 0n}, Cell{1n, 1n}, Cell{1n, 2n}, Cell{1n, 3n}, Cell{2n, 0n}, Cell{2n, 1n}, Cell{2n, 2n}, Cell{2n, 3n}]

def corner34(x: Nat, y: Nat, +a: Le(1n+x, 3n), +b: Le(1n+y, 4n)) -> Le(1n, one(cells34(), L.Part{L.Node{}, x, y})):
  match x y:
    case 0n 0n:
      {==}
    case 0n 1n:
      {==}
    case 0n 2n:
      {==}
    case 0n 3n:
      {==}
    case 0n 4n+k:
      Empty.absurd(Le(1n, one(cells34(), L.Part{L.Node{}, 0n, 4n+k})), A.false_true(b))
    case 1n 0n:
      {==}
    case 1n 1n:
      {==}
    case 1n 2n:
      {==}
    case 1n 3n:
      {==}
    case 1n 4n+k:
      Empty.absurd(Le(1n, one(cells34(), L.Part{L.Node{}, 1n, 4n+k})), A.false_true(b))
    case 2n 0n:
      {==}
    case 2n 1n:
      {==}
    case 2n 2n:
      {==}
    case 2n 3n:
      {==}
    case 2n 4n+k:
      Empty.absurd(Le(1n, one(cells34(), L.Part{L.Node{}, 2n, 4n+k})), A.false_true(b))
    case 3n+k _:
      Empty.absurd(Le(1n, one(cells34(), L.Part{L.Node{}, 3n+k, y})), A.false_true(a))

def block34(x: Nat, +y: Nat, +u: L.Unit1, +r: Game.Rot, +a: M.Yes(L.inside(3n, 4n, L.Part{L.Factory{u, r}, x, y}))) -> Le(9n, one(cells34(), L.Part{L.Factory{u, r}, x, y})):
  match x y:
    case 0n 0n:
      {==}
    case 0n 1n:
      {==}
    case 0n 2n++k:
      Empty.absurd(Le(9n, one(cells34(), L.Part{L.Factory{u, r}, 0n, 2n+k})), A.false_true(far(k, a)))
    case 1n++k _:
      Empty.absurd(Le(9n, one(cells34(), L.Part{L.Factory{u, r}, 1n+k, y})), A.false_true(far(k, M.left(Nat.is_le(Nat.add(k, 3n), 2n), Nat.is_le(Nat.add(y, 3n), 4n), a))))

def room34(ps: +List<L.Part>, +u: L.Unit1, +pl: M.Yes(L.placed(ps, 3n, 4n))) -> Le(tally(u, L.needs(u), ps), all(cells34(), ps)):
  match ps:
    case Nil{}:
      A.le_trans(Nat.add(0n, B.met(L.needs(u), Nil{})), 0n, all(cells34(), Nil{}), B.cheap_none(L.needs(u)), {==})
    case Con{L.Part{L.Factory{+v, +e}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.Factory{v, e}, x, y} <> r), one(cells34(), L.Part{L.Factory{v, e}, x, y}), all(cells34(), r), all(cells34(), L.Part{L.Factory{v, e}, x, y} <> r),
        (%Equal.sym(Nat, B.met(L.needs(u), L.Part{L.Factory{v, e}, x, y} <> r), B.met(L.needs(u), r), B.met_factory(L.needs(u), v, e, x, y, r)) :
           Le(Nat.add(Nat.add(B.worth(L.same_unit(u, v) || L.some_factory(r, u), 9n), B.worth(L.some_node(r), 1n)), _), Nat.add(one(cells34(), L.Part{L.Factory{v, e}, x, y}), all(cells34(), r)))
         B.costs_factory(B.worth(L.same_unit(u, v) || L.some_factory(r, u), 9n), B.worth(L.some_factory(r, u), 9n), B.worth(L.same_unit(u, v), 9n), B.worth(L.some_node(r), 1n), B.met(L.needs(u), r), one(cells34(), L.Part{L.Factory{v, e}, x, y}), all(cells34(), r),
           B.worth_or(L.same_unit(u, v), L.some_factory(r, u), 9n),
           A.le_trans(B.worth(L.same_unit(u, v), 9n), 9n, one(cells34(), L.Part{L.Factory{v, e}, x, y}), nine(L.same_unit(u, v)), block34(x, y, v, e, B.in_box(L.Part{L.Factory{v, e}, x, y}, r, 3n, 4n, pl))), room34(r, u, B.in_rest(L.Part{L.Factory{v, e}, x, y}, r, 3n, 4n, pl)))),
        all_one(cells34(), L.Part{L.Factory{v, e}, x, y}, r))
    case Con{L.Part{L.Node{}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.Node{}, x, y} <> r), one(cells34(), L.Part{L.Node{}, x, y}), all(cells34(), r), all(cells34(), L.Part{L.Node{}, x, y} <> r),
        (%Equal.sym(Nat, B.met(L.needs(u), L.Part{L.Node{}, x, y} <> r), B.met(L.needs(u), r), B.met_node(L.needs(u), x, y, r)) :
           Le(Nat.add(Nat.add(B.worth(L.some_factory(r, u), 9n), 1n), _), Nat.add(one(cells34(), L.Part{L.Node{}, x, y}), all(cells34(), r)))
         node_go(L.some_node(r), B.worth(L.some_factory(r, u), 9n), B.met(L.needs(u), r), one(cells34(), L.Part{L.Node{}, x, y}), all(cells34(), r), corner34(x, y, small(x, 1n, 3n, {==}, M.left(Nat.is_le(Nat.add(x, 1n), 3n), Nat.is_le(Nat.add(y, 1n), 4n), B.in_box(L.Part{L.Node{}, x, y}, r, 3n, 4n, pl))), small(y, 1n, 4n, {==}, M.right(Nat.is_le(Nat.add(x, 1n), 3n), Nat.is_le(Nat.add(y, 1n), 4n), B.in_box(L.Part{L.Node{}, x, y}, r, 3n, 4n, pl)))), room34(r, u, B.in_rest(L.Part{L.Node{}, x, y}, r, 3n, 4n, pl)))),
        all_one(cells34(), L.Part{L.Node{}, x, y}, r))
    case Con{L.Part{L.LargeNode{}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.LargeNode{}, x, y} <> r), one(cells34(), L.Part{L.LargeNode{}, x, y}), all(cells34(), r), all(cells34(), L.Part{L.LargeNode{}, x, y} <> r),
        (%Equal.sym(Nat, B.met(L.needs(u), L.Part{L.LargeNode{}, x, y} <> r), B.met(L.needs(u), r), B.met_large(L.needs(u), x, y, r)) :
           Le(Nat.add(Nat.add(B.worth(L.some_factory(r, u), 9n), 1n), _), Nat.add(one(cells34(), L.Part{L.LargeNode{}, x, y}), all(cells34(), r)))
         node_go(L.some_node(r), B.worth(L.some_factory(r, u), 9n), B.met(L.needs(u), r), one(cells34(), L.Part{L.LargeNode{}, x, y}), all(cells34(), r), corner34(x, y, small(x, 2n, 3n, {==}, M.left(Nat.is_le(Nat.add(x, 2n), 3n), Nat.is_le(Nat.add(y, 2n), 4n), B.in_box(L.Part{L.LargeNode{}, x, y}, r, 3n, 4n, pl))), small(y, 2n, 4n, {==}, M.right(Nat.is_le(Nat.add(x, 2n), 3n), Nat.is_le(Nat.add(y, 2n), 4n), B.in_box(L.Part{L.LargeNode{}, x, y}, r, 3n, 4n, pl)))), room34(r, u, B.in_rest(L.Part{L.LargeNode{}, x, y}, r, 3n, 4n, pl)))),
        all_one(cells34(), L.Part{L.LargeNode{}, x, y}, r))
    case Con{L.Part{L.Conveyor{+rot, +j, +f}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.Conveyor{rot, j, f}, x, y} <> r), one(cells34(), L.Part{L.Conveyor{rot, j, f}, x, y}), all(cells34(), r), all(cells34(), L.Part{L.Conveyor{rot, j, f}, x, y} <> r),
        B.costs_inlet(B.worth(L.some_factory(r, u), 9n), B.worth(L.some_node(r), 1n), B.met(L.needs(u), L.Part{L.Conveyor{rot, j, f}, x, y} <> r), B.met(L.needs(u), r), B.matches(L.needs(u), j), one(cells34(), L.Part{L.Conveyor{rot, j, f}, x, y}), all(cells34(), r),
          B.met_one(L.needs(u), rot, j, f, x, y, r), B.at_most_one(u, j), corner34(x, y, small(x, 1n, 3n, {==}, M.left(Nat.is_le(Nat.add(x, 1n), 3n), Nat.is_le(Nat.add(y, 1n), 4n), B.in_box(L.Part{L.Conveyor{rot, j, f}, x, y}, r, 3n, 4n, pl))), small(y, 1n, 4n, {==}, M.right(Nat.is_le(Nat.add(x, 1n), 3n), Nat.is_le(Nat.add(y, 1n), 4n), B.in_box(L.Part{L.Conveyor{rot, j, f}, x, y}, r, 3n, 4n, pl)))), room34(r, u, B.in_rest(L.Part{L.Conveyor{rot, j, f}, x, y}, r, 3n, 4n, pl))),
        all_one(cells34(), L.Part{L.Conveyor{rot, j, f}, x, y}, r))
    case Con{L.Part{L.Inlet{+n, +k, +j, +f}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.Inlet{n, k, j, f}, x, y} <> r), one(cells34(), L.Part{L.Inlet{n, k, j, f}, x, y}), all(cells34(), r), all(cells34(), L.Part{L.Inlet{n, k, j, f}, x, y} <> r),
        B.costs_inlet(B.worth(L.some_factory(r, u), 9n), B.worth(L.some_node(r), 1n), B.met(L.needs(u), L.Part{L.Inlet{n, k, j, f}, x, y} <> r), B.met(L.needs(u), r), B.matches(L.needs(u), j), one(cells34(), L.Part{L.Inlet{n, k, j, f}, x, y}), all(cells34(), r),
          B.met_other(L.needs(u), n, k, j, f, x, y, r), B.at_most_one(u, j), corner34(x, y, small(x, n, 3n, M.left(Nat.is_le(1n, n), Nat.is_le(1n, k), M.left(Nat.is_le(1n, n) && Nat.is_le(1n, k), L.at_edge(f, 3n, 4n, x, y, n), sound_of(L.Part{L.Inlet{n, k, j, f}, x, y}, r, 3n, 4n, pl))), M.left(Nat.is_le(Nat.add(x, n), 3n), Nat.is_le(Nat.add(y, n), 4n), B.in_box(L.Part{L.Inlet{n, k, j, f}, x, y}, r, 3n, 4n, pl))), small(y, n, 4n, M.left(Nat.is_le(1n, n), Nat.is_le(1n, k), M.left(Nat.is_le(1n, n) && Nat.is_le(1n, k), L.at_edge(f, 3n, 4n, x, y, n), sound_of(L.Part{L.Inlet{n, k, j, f}, x, y}, r, 3n, 4n, pl))), M.right(Nat.is_le(Nat.add(x, n), 3n), Nat.is_le(Nat.add(y, n), 4n), B.in_box(L.Part{L.Inlet{n, k, j, f}, x, y}, r, 3n, 4n, pl)))), room34(r, u, B.in_rest(L.Part{L.Inlet{n, k, j, f}, x, y}, r, 3n, 4n, pl))),
        all_one(cells34(), L.Part{L.Inlet{n, k, j, f}, x, y}, r))
    case Con{L.Part{L.Extra{+n, +k}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.Extra{n, k}, x, y} <> r), one(cells34(), L.Part{L.Extra{n, k}, x, y}), all(cells34(), r), all(cells34(), L.Part{L.Extra{n, k}, x, y} <> r),
        (%Equal.sym(Nat, B.met(L.needs(u), L.Part{L.Extra{n, k}, x, y} <> r), B.met(L.needs(u), r), B.met_extra(L.needs(u), n, k, x, y, r)) :
           Le(Nat.add(Nat.add(B.worth(L.some_factory(r, u), 9n), B.worth(L.some_node(r), 1n)), _), Nat.add(one(cells34(), L.Part{L.Extra{n, k}, x, y}), all(cells34(), r)))
         B.costs_extra(tally(u, L.needs(u), r), one(cells34(), L.Part{L.Extra{n, k}, x, y}), all(cells34(), r), room34(r, u, B.in_rest(L.Part{L.Extra{n, k}, x, y}, r, 3n, 4n, pl)))),
        all_one(cells34(), L.Part{L.Extra{n, k}, x, y}, r))

def cells43() -> +List<Cell>:
  [Cell{0n, 0n}, Cell{0n, 1n}, Cell{0n, 2n}, Cell{1n, 0n}, Cell{1n, 1n}, Cell{1n, 2n}, Cell{2n, 0n}, Cell{2n, 1n}, Cell{2n, 2n}, Cell{3n, 0n}, Cell{3n, 1n}, Cell{3n, 2n}]

def corner43(x: Nat, y: Nat, +a: Le(1n+x, 4n), +b: Le(1n+y, 3n)) -> Le(1n, one(cells43(), L.Part{L.Node{}, x, y})):
  match x y:
    case 0n 0n:
      {==}
    case 0n 1n:
      {==}
    case 0n 2n:
      {==}
    case 0n 3n+k:
      Empty.absurd(Le(1n, one(cells43(), L.Part{L.Node{}, 0n, 3n+k})), A.false_true(b))
    case 1n 0n:
      {==}
    case 1n 1n:
      {==}
    case 1n 2n:
      {==}
    case 1n 3n+k:
      Empty.absurd(Le(1n, one(cells43(), L.Part{L.Node{}, 1n, 3n+k})), A.false_true(b))
    case 2n 0n:
      {==}
    case 2n 1n:
      {==}
    case 2n 2n:
      {==}
    case 2n 3n+k:
      Empty.absurd(Le(1n, one(cells43(), L.Part{L.Node{}, 2n, 3n+k})), A.false_true(b))
    case 3n 0n:
      {==}
    case 3n 1n:
      {==}
    case 3n 2n:
      {==}
    case 3n 3n+k:
      Empty.absurd(Le(1n, one(cells43(), L.Part{L.Node{}, 3n, 3n+k})), A.false_true(b))
    case 4n+k _:
      Empty.absurd(Le(1n, one(cells43(), L.Part{L.Node{}, 4n+k, y})), A.false_true(a))

def block43(x: Nat, +y: Nat, +u: L.Unit1, +r: Game.Rot, +a: M.Yes(L.inside(4n, 3n, L.Part{L.Factory{u, r}, x, y}))) -> Le(9n, one(cells43(), L.Part{L.Factory{u, r}, x, y})):
  match x y:
    case 0n 0n:
      {==}
    case 0n 1n++k:
      Empty.absurd(Le(9n, one(cells43(), L.Part{L.Factory{u, r}, 0n, 1n+k})), A.false_true(far(k, a)))
    case 1n 0n:
      {==}
    case 1n 1n++k:
      Empty.absurd(Le(9n, one(cells43(), L.Part{L.Factory{u, r}, 1n, 1n+k})), A.false_true(far(k, a)))
    case 2n++k _:
      Empty.absurd(Le(9n, one(cells43(), L.Part{L.Factory{u, r}, 2n+k, y})), A.false_true(far(k, M.left(Nat.is_le(Nat.add(k, 3n), 2n), Nat.is_le(Nat.add(y, 3n), 3n), a))))

def room43(ps: +List<L.Part>, +u: L.Unit1, +pl: M.Yes(L.placed(ps, 4n, 3n))) -> Le(tally(u, L.needs(u), ps), all(cells43(), ps)):
  match ps:
    case Nil{}:
      A.le_trans(Nat.add(0n, B.met(L.needs(u), Nil{})), 0n, all(cells43(), Nil{}), B.cheap_none(L.needs(u)), {==})
    case Con{L.Part{L.Factory{+v, +e}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.Factory{v, e}, x, y} <> r), one(cells43(), L.Part{L.Factory{v, e}, x, y}), all(cells43(), r), all(cells43(), L.Part{L.Factory{v, e}, x, y} <> r),
        (%Equal.sym(Nat, B.met(L.needs(u), L.Part{L.Factory{v, e}, x, y} <> r), B.met(L.needs(u), r), B.met_factory(L.needs(u), v, e, x, y, r)) :
           Le(Nat.add(Nat.add(B.worth(L.same_unit(u, v) || L.some_factory(r, u), 9n), B.worth(L.some_node(r), 1n)), _), Nat.add(one(cells43(), L.Part{L.Factory{v, e}, x, y}), all(cells43(), r)))
         B.costs_factory(B.worth(L.same_unit(u, v) || L.some_factory(r, u), 9n), B.worth(L.some_factory(r, u), 9n), B.worth(L.same_unit(u, v), 9n), B.worth(L.some_node(r), 1n), B.met(L.needs(u), r), one(cells43(), L.Part{L.Factory{v, e}, x, y}), all(cells43(), r),
           B.worth_or(L.same_unit(u, v), L.some_factory(r, u), 9n),
           A.le_trans(B.worth(L.same_unit(u, v), 9n), 9n, one(cells43(), L.Part{L.Factory{v, e}, x, y}), nine(L.same_unit(u, v)), block43(x, y, v, e, B.in_box(L.Part{L.Factory{v, e}, x, y}, r, 4n, 3n, pl))), room43(r, u, B.in_rest(L.Part{L.Factory{v, e}, x, y}, r, 4n, 3n, pl)))),
        all_one(cells43(), L.Part{L.Factory{v, e}, x, y}, r))
    case Con{L.Part{L.Node{}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.Node{}, x, y} <> r), one(cells43(), L.Part{L.Node{}, x, y}), all(cells43(), r), all(cells43(), L.Part{L.Node{}, x, y} <> r),
        (%Equal.sym(Nat, B.met(L.needs(u), L.Part{L.Node{}, x, y} <> r), B.met(L.needs(u), r), B.met_node(L.needs(u), x, y, r)) :
           Le(Nat.add(Nat.add(B.worth(L.some_factory(r, u), 9n), 1n), _), Nat.add(one(cells43(), L.Part{L.Node{}, x, y}), all(cells43(), r)))
         node_go(L.some_node(r), B.worth(L.some_factory(r, u), 9n), B.met(L.needs(u), r), one(cells43(), L.Part{L.Node{}, x, y}), all(cells43(), r), corner43(x, y, small(x, 1n, 4n, {==}, M.left(Nat.is_le(Nat.add(x, 1n), 4n), Nat.is_le(Nat.add(y, 1n), 3n), B.in_box(L.Part{L.Node{}, x, y}, r, 4n, 3n, pl))), small(y, 1n, 3n, {==}, M.right(Nat.is_le(Nat.add(x, 1n), 4n), Nat.is_le(Nat.add(y, 1n), 3n), B.in_box(L.Part{L.Node{}, x, y}, r, 4n, 3n, pl)))), room43(r, u, B.in_rest(L.Part{L.Node{}, x, y}, r, 4n, 3n, pl)))),
        all_one(cells43(), L.Part{L.Node{}, x, y}, r))
    case Con{L.Part{L.LargeNode{}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.LargeNode{}, x, y} <> r), one(cells43(), L.Part{L.LargeNode{}, x, y}), all(cells43(), r), all(cells43(), L.Part{L.LargeNode{}, x, y} <> r),
        (%Equal.sym(Nat, B.met(L.needs(u), L.Part{L.LargeNode{}, x, y} <> r), B.met(L.needs(u), r), B.met_large(L.needs(u), x, y, r)) :
           Le(Nat.add(Nat.add(B.worth(L.some_factory(r, u), 9n), 1n), _), Nat.add(one(cells43(), L.Part{L.LargeNode{}, x, y}), all(cells43(), r)))
         node_go(L.some_node(r), B.worth(L.some_factory(r, u), 9n), B.met(L.needs(u), r), one(cells43(), L.Part{L.LargeNode{}, x, y}), all(cells43(), r), corner43(x, y, small(x, 2n, 4n, {==}, M.left(Nat.is_le(Nat.add(x, 2n), 4n), Nat.is_le(Nat.add(y, 2n), 3n), B.in_box(L.Part{L.LargeNode{}, x, y}, r, 4n, 3n, pl))), small(y, 2n, 3n, {==}, M.right(Nat.is_le(Nat.add(x, 2n), 4n), Nat.is_le(Nat.add(y, 2n), 3n), B.in_box(L.Part{L.LargeNode{}, x, y}, r, 4n, 3n, pl)))), room43(r, u, B.in_rest(L.Part{L.LargeNode{}, x, y}, r, 4n, 3n, pl)))),
        all_one(cells43(), L.Part{L.LargeNode{}, x, y}, r))
    case Con{L.Part{L.Conveyor{+rot, +j, +f}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.Conveyor{rot, j, f}, x, y} <> r), one(cells43(), L.Part{L.Conveyor{rot, j, f}, x, y}), all(cells43(), r), all(cells43(), L.Part{L.Conveyor{rot, j, f}, x, y} <> r),
        B.costs_inlet(B.worth(L.some_factory(r, u), 9n), B.worth(L.some_node(r), 1n), B.met(L.needs(u), L.Part{L.Conveyor{rot, j, f}, x, y} <> r), B.met(L.needs(u), r), B.matches(L.needs(u), j), one(cells43(), L.Part{L.Conveyor{rot, j, f}, x, y}), all(cells43(), r),
          B.met_one(L.needs(u), rot, j, f, x, y, r), B.at_most_one(u, j), corner43(x, y, small(x, 1n, 4n, {==}, M.left(Nat.is_le(Nat.add(x, 1n), 4n), Nat.is_le(Nat.add(y, 1n), 3n), B.in_box(L.Part{L.Conveyor{rot, j, f}, x, y}, r, 4n, 3n, pl))), small(y, 1n, 3n, {==}, M.right(Nat.is_le(Nat.add(x, 1n), 4n), Nat.is_le(Nat.add(y, 1n), 3n), B.in_box(L.Part{L.Conveyor{rot, j, f}, x, y}, r, 4n, 3n, pl)))), room43(r, u, B.in_rest(L.Part{L.Conveyor{rot, j, f}, x, y}, r, 4n, 3n, pl))),
        all_one(cells43(), L.Part{L.Conveyor{rot, j, f}, x, y}, r))
    case Con{L.Part{L.Inlet{+n, +k, +j, +f}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.Inlet{n, k, j, f}, x, y} <> r), one(cells43(), L.Part{L.Inlet{n, k, j, f}, x, y}), all(cells43(), r), all(cells43(), L.Part{L.Inlet{n, k, j, f}, x, y} <> r),
        B.costs_inlet(B.worth(L.some_factory(r, u), 9n), B.worth(L.some_node(r), 1n), B.met(L.needs(u), L.Part{L.Inlet{n, k, j, f}, x, y} <> r), B.met(L.needs(u), r), B.matches(L.needs(u), j), one(cells43(), L.Part{L.Inlet{n, k, j, f}, x, y}), all(cells43(), r),
          B.met_other(L.needs(u), n, k, j, f, x, y, r), B.at_most_one(u, j), corner43(x, y, small(x, n, 4n, M.left(Nat.is_le(1n, n), Nat.is_le(1n, k), M.left(Nat.is_le(1n, n) && Nat.is_le(1n, k), L.at_edge(f, 4n, 3n, x, y, n), sound_of(L.Part{L.Inlet{n, k, j, f}, x, y}, r, 4n, 3n, pl))), M.left(Nat.is_le(Nat.add(x, n), 4n), Nat.is_le(Nat.add(y, n), 3n), B.in_box(L.Part{L.Inlet{n, k, j, f}, x, y}, r, 4n, 3n, pl))), small(y, n, 3n, M.left(Nat.is_le(1n, n), Nat.is_le(1n, k), M.left(Nat.is_le(1n, n) && Nat.is_le(1n, k), L.at_edge(f, 4n, 3n, x, y, n), sound_of(L.Part{L.Inlet{n, k, j, f}, x, y}, r, 4n, 3n, pl))), M.right(Nat.is_le(Nat.add(x, n), 4n), Nat.is_le(Nat.add(y, n), 3n), B.in_box(L.Part{L.Inlet{n, k, j, f}, x, y}, r, 4n, 3n, pl)))), room43(r, u, B.in_rest(L.Part{L.Inlet{n, k, j, f}, x, y}, r, 4n, 3n, pl))),
        all_one(cells43(), L.Part{L.Inlet{n, k, j, f}, x, y}, r))
    case Con{L.Part{L.Extra{+n, +k}, +x, +y}, +r}:
      through(tally(u, L.needs(u), L.Part{L.Extra{n, k}, x, y} <> r), one(cells43(), L.Part{L.Extra{n, k}, x, y}), all(cells43(), r), all(cells43(), L.Part{L.Extra{n, k}, x, y} <> r),
        (%Equal.sym(Nat, B.met(L.needs(u), L.Part{L.Extra{n, k}, x, y} <> r), B.met(L.needs(u), r), B.met_extra(L.needs(u), n, k, x, y, r)) :
           Le(Nat.add(Nat.add(B.worth(L.some_factory(r, u), 9n), B.worth(L.some_node(r), 1n)), _), Nat.add(one(cells43(), L.Part{L.Extra{n, k}, x, y}), all(cells43(), r)))
         B.costs_extra(tally(u, L.needs(u), r), one(cells43(), L.Part{L.Extra{n, k}, x, y}), all(cells43(), r), room43(r, u, B.in_rest(L.Part{L.Extra{n, k}, x, y}, r, 4n, 3n, pl)))),
        all_one(cells43(), L.Part{L.Extra{n, k}, x, y}, r))

# ---- 15 tiles ----

def thirteen(+ps: +List<L.Part>, +b: M.Yes((L.some_factory(ps, L.Nova{}) && L.some_node(ps)) && L.fed(L.needs(L.Nova{}), ps))) -> Le(13n, tally(L.Nova{}, L.needs(L.Nova{}), ps)):
  +c = {M.left(L.some_factory(ps, L.Nova{}) && L.some_node(ps), L.fed(L.needs(L.Nova{}), ps), b) : M.Yes(L.some_factory(ps, L.Nova{}) && L.some_node(ps))}
  %Equal.sym(Nat, B.met(L.needs(L.Nova{}), ps), 3n, B.all_met(L.needs(L.Nova{}), ps, M.right(L.some_factory(ps, L.Nova{}) && L.some_node(ps), L.fed(L.needs(L.Nova{}), ps), b))) :
    Le(13n, Nat.add(Nat.add(B.worth(L.some_factory(ps, L.Nova{}), 9n), B.worth(L.some_node(ps), 1n)), _))
  %Equal.sym(Bool, L.some_factory(ps, L.Nova{}), True{}, M.left(L.some_factory(ps, L.Nova{}), L.some_node(ps), c)) : Le(13n, Nat.add(Nat.add(B.worth(_, 9n), B.worth(L.some_node(ps), 1n)), 3n))
  %Equal.sym(Bool, L.some_node(ps), True{}, M.right(L.some_factory(ps, L.Nova{}), L.some_node(ps), c)) : Le(13n, Nat.add(Nat.add(9n, B.worth(_, 1n)), 3n))
  {==}

def crowded34(+ps: +List<L.Part>, +ok: M.Yes(L.legal(L.Nova{}, L.Design{3n, 4n, ps}))) -> Empty:
  +a = {M.left(L.placed(ps, 3n, 4n) && L.disjoint(ps), (L.some_factory(ps, L.Nova{}) && L.some_node(ps)) && L.fed(L.needs(L.Nova{}), ps), ok) : M.Yes(L.placed(ps, 3n, 4n) && L.disjoint(ps))}
  +b = {M.right(L.placed(ps, 3n, 4n) && L.disjoint(ps), (L.some_factory(ps, L.Nova{}) && L.some_node(ps)) && L.fed(L.needs(L.Nova{}), ps), ok) : M.Yes((L.some_factory(ps, L.Nova{}) && L.some_node(ps)) && L.fed(L.needs(L.Nova{}), ps))}
  +pl = {M.left(L.placed(ps, 3n, 4n), L.disjoint(ps), a) : M.Yes(L.placed(ps, 3n, 4n))}
  A.false_true(A.le_trans(13n, tally(L.Nova{}, L.needs(L.Nova{}), ps), 12n, thirteen(ps, b),
    A.le_trans(tally(L.Nova{}, L.needs(L.Nova{}), ps), all(cells34(), ps), 12n, room34(ps, L.Nova{}, pl),
      filled(cells34(), ps, 3n, 4n, pl, M.right(L.placed(ps, 3n, 4n), L.disjoint(ps), a)))))

def crowded43(+ps: +List<L.Part>, +ok: M.Yes(L.legal(L.Nova{}, L.Design{4n, 3n, ps}))) -> Empty:
  +a = {M.left(L.placed(ps, 4n, 3n) && L.disjoint(ps), (L.some_factory(ps, L.Nova{}) && L.some_node(ps)) && L.fed(L.needs(L.Nova{}), ps), ok) : M.Yes(L.placed(ps, 4n, 3n) && L.disjoint(ps))}
  +b = {M.right(L.placed(ps, 4n, 3n) && L.disjoint(ps), (L.some_factory(ps, L.Nova{}) && L.some_node(ps)) && L.fed(L.needs(L.Nova{}), ps), ok) : M.Yes((L.some_factory(ps, L.Nova{}) && L.some_node(ps)) && L.fed(L.needs(L.Nova{}), ps))}
  +pl = {M.left(L.placed(ps, 4n, 3n), L.disjoint(ps), a) : M.Yes(L.placed(ps, 4n, 3n))}
  A.false_true(A.le_trans(13n, tally(L.Nova{}, L.needs(L.Nova{}), ps), 12n, thirteen(ps, b),
    A.le_trans(tally(L.Nova{}, L.needs(L.Nova{}), ps), all(cells43(), ps), 12n, room43(ps, L.Nova{}, pl),
      filled(cells43(), ps, 4n, 3n, pl, M.right(L.placed(ps, 4n, 3n), L.disjoint(ps), a)))))

def factory_at(p: L.Part, +w: Nat, +h: Nat, +f: M.Yes(L.is_factory(L.Nova{}, p)), +i: M.Yes(L.inside(w, h, p))) -> M.Both(Le(3n, w), Le(3n, h)):
  match p:
    case L.Part{L.Factory{v, r}, +x, +y}:
      (B.third(x, w, M.left(Nat.is_le(Nat.add(x, 3n), w), Nat.is_le(Nat.add(y, 3n), h), i)), B.third(y, h, M.right(Nat.is_le(Nat.add(x, 3n), w), Nat.is_le(Nat.add(y, 3n), h), i)))
    case L.Part{L.Node{}, x, y}:
      Empty.absurd(M.Both(Le(3n, w), Le(3n, h)), A.false_true(f))
    case L.Part{L.LargeNode{}, x, y}:
      Empty.absurd(M.Both(Le(3n, w), Le(3n, h)), A.false_true(f))
    case L.Part{L.Conveyor{r, j, fr}, x, y}:
      Empty.absurd(M.Both(Le(3n, w), Le(3n, h)), A.false_true(f))
    case L.Part{L.Inlet{m, k, j, fr}, x, y}:
      Empty.absurd(M.Both(Le(3n, w), Le(3n, h)), A.false_true(f))
    case L.Part{L.Extra{m, k}, x, y}:
      Empty.absurd(M.Both(Le(3n, w), Le(3n, h)), A.false_true(f))

def sides_go(+p: L.Part, +w: Nat, +h: Nat, +i: M.Yes(L.inside(w, h, p)), o: M.Yes(L.is_factory(L.Nova{}, p)) | M.Both(Le(3n, w), Le(3n, h))) -> M.Both(Le(3n, w), Le(3n, h)):
  match o:
    case Inl{+f}:
      factory_at(p, w, h, f, i)
    case Inr{d}:
      d

def sides(ps: +List<L.Part>, +w: Nat, +h: Nat, +pl: M.Yes(L.placed(ps, w, h)), +f: M.Yes(L.some_factory(ps, L.Nova{}))) -> M.Both(Le(3n, w), Le(3n, h)):
  match ps:
    case Nil{}:
      Empty.absurd(M.Both(Le(3n, w), Le(3n, h)), A.false_true(f))
    case Con{+p, +r}:
      sides_go(p, w, h, B.in_box(p, r, w, h, pl), B.later(M.Yes(L.is_factory(L.Nova{}, p)), M.Both(Le(3n, w), Le(3n, h)), M.Yes(L.some_factory(r, L.Nova{})),
        B.either(L.is_factory(L.Nova{}, p), L.some_factory(r, L.Nova{}), f), +e => sides(r, w, h, B.in_rest(p, r, w, h, pl), e)))

def box(w: Nat, h: Nat, +ps: +List<L.Part>, +a: Le(3n, w), +b: Le(3n, h), +t: Le(12n, Nat.mul(w, h)), +ok: M.Yes(L.legal(L.Nova{}, L.Design{w, h, ps}))) -> Le(15n, Nat.mul(w, h)):
  match w h:
    case 0n _:
      Empty.absurd(Le(15n, Nat.mul(0n, h)), A.false_true(a))
    case 1n _:
      Empty.absurd(Le(15n, Nat.mul(1n, h)), A.false_true(a))
    case 2n _:
      Empty.absurd(Le(15n, Nat.mul(2n, h)), A.false_true(a))
    case 3n 0n:
      Empty.absurd(Le(15n, Nat.mul(3n, 0n)), A.false_true(b))
    case 3n 1n:
      Empty.absurd(Le(15n, Nat.mul(3n, 1n)), A.false_true(b))
    case 3n 2n:
      Empty.absurd(Le(15n, Nat.mul(3n, 2n)), A.false_true(b))
    case 3n 3n:
      Empty.absurd(Le(15n, Nat.mul(3n, 3n)), A.false_true(t))
    case 3n 4n:
      Empty.absurd(Le(15n, Nat.mul(3n, 4n)), crowded34(ps, ok))
    case 3n 5n++k:
      A.mul_le_mul(3n, 3n, 5n, 5n+k, {==}, A.zero_le(k))
    case 4n 0n:
      Empty.absurd(Le(15n, Nat.mul(4n, 0n)), A.false_true(b))
    case 4n 1n:
      Empty.absurd(Le(15n, Nat.mul(4n, 1n)), A.false_true(b))
    case 4n 2n:
      Empty.absurd(Le(15n, Nat.mul(4n, 2n)), A.false_true(b))
    case 4n 3n:
      Empty.absurd(Le(15n, Nat.mul(4n, 3n)), crowded43(ps, ok))
    case 4n 4n:
      {==}
    case 4n 5n++k:
      A.mul_le_mul(3n, 4n, 5n, 5n+k, {==}, A.zero_le(k))
    case 5n++k _:
      A.mul_le_mul(5n, 5n+k, 3n, h, A.zero_le(k), b)

def fifteen_go(+w: Nat, +h: Nat, +ps: +List<L.Part>, +t: Le(12n, Nat.mul(w, h)), +ok: M.Yes(L.legal(L.Nova{}, L.Design{w, h, ps})), s: M.Both(Le(3n, w), Le(3n, h))) -> Le(15n, Nat.mul(w, h)):
  (+a, +b) = s
  box(w, h, ps, a, b, t, ok)

law fifteen_tiles:
  for +e: L.Design
  for +ok: M.Yes(L.legal(L.Nova{}, e))
  Le(15n, L.area(e))

def fifteen_tiles(e, ok):
  match e:
    case L.Design{+w, +h, +ps}:
      +a = {M.left(L.placed(ps, w, h) && L.disjoint(ps), (L.some_factory(ps, L.Nova{}) && L.some_node(ps)) && L.fed(L.needs(L.Nova{}), ps), ok) : M.Yes(L.placed(ps, w, h) && L.disjoint(ps))}
      +b = {M.right(L.placed(ps, w, h) && L.disjoint(ps), (L.some_factory(ps, L.Nova{}) && L.some_node(ps)) && L.fed(L.needs(L.Nova{}), ps), ok) : M.Yes((L.some_factory(ps, L.Nova{}) && L.some_node(ps)) && L.fed(L.needs(L.Nova{}), ps))}
      fifteen_go(w, h, ps, B.twelve_tiles(L.Nova{}, L.Design{w, h, ps}, ok), ok, sides(ps, w, h, M.left(L.placed(ps, w, h), L.disjoint(ps), a),
        M.left(L.some_factory(ps, L.Nova{}), L.some_node(ps), M.left(L.some_factory(ps, L.Nova{}) && L.some_node(ps), L.fed(L.needs(L.Nova{}), ps), b))))

# ---- The order, for 15 tiles ----

# One copy of the least area and cost.
def one_copy(+b: Nat, +c: Nat, +c2: Nat, +le: Le(15n, b), +less: Le(c, c2), o: {Nat.is_lt(15n, b) == True{} : Bool} | Le(b, 15n)) -> O.no_worse(15n, 1n, c, b, 1n, Nat.mul(1n, c2)):
  match o:
    case Inl{lt}:
      Inl{(%Equal.sym(Nat, O.weight(b, 1n, 1n), b, B.weigh_one(b)) : {Nat.is_lt(15n, _) == True{} : Bool}; lt)}
    case Inr{+ge}:
      Inr{((%A.le_antisym(15n, b, le, ge) : {O.weight(15n, 1n, 1n) == O.weight(_, 1n, 1n) : Nat}; {==}),
        Inr{({==}, (%Equal.sym(Nat, Nat.mul(1n, c2), c2, A.one_mul(c2)) : Le(c, _); less))})}

def many_sum(+f: Nat, +s: Nat, +x: Nat, +h: Le(f, s), +pos: Le(1n, s), +y: Le(Nat.mul(15n, Nat.add(s, s)), x)) -> Le(Nat.add(1n, Nat.mul(15n, f)), x):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Times{15n, T.V{0n}}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.K{1n}, T.V{2n}}, T.Claim{T.Times{15n, T.Plus{T.V{2n}, T.V{2n}}}, T.V{1n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}], [f, x, s], (h, (h, (h, (h, (h, (h, (h, (h, (h, (h, (h, (h, (h, (h, (h, (pos, (y, (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), Unit{}))))))))))))))))))))))))))))))), {==})

# The same for two copies or more.
def many(+b: Nat, +j: Nat, +le: Le(15n, b)) -> {Nat.is_lt(O.weight(15n, 1n, 2n+j), O.weight(b, 2n+j, 1n)) == True{} : Bool}:
  %Equal.sym(Nat, O.weight(b, 2n+j, 1n), O.num(b, 2n+j), A.mul_one(O.num(b, 2n+j))) : {Nat.is_lt(O.weight(15n, 1n, 2n+j), _) == True{} : Bool}
  A.lt_of_succ_le(Nat.mul(15n, Nat.pow(5n, 1n+j)), Nat.mul(b, Nat.mul(2n+j, Nat.pow(6n, 1n+j))),
    many_sum(Nat.pow(5n, 1n+j), Nat.pow(6n, 1n+j), Nat.mul(b, Nat.mul(2n+j, Nat.pow(6n, 1n+j))), B.fives(1n+j),
      A.succ_le_of_lt(0n, Nat.pow(6n, 1n+j), O.pow_pos(5n, 1n+j)),
      A.mul_le_mul(15n, b, Nat.add(Nat.pow(6n, 1n+j), Nat.pow(6n, 1n+j)), Nat.mul(2n+j, Nat.pow(6n, 1n+j)), le,
        A.add_le_add_l(Nat.pow(6n, 1n+j), Nat.pow(6n, 1n+j), Nat.mul(1n+j, Nat.pow(6n, 1n+j)), A.le_add_r(Nat.pow(6n, 1n+j), Nat.mul(j, Nat.pow(6n, 1n+j)))))))

def least(+b: Nat, n: Nat, +c: Nat, +c2: Nat, +some: Le(1n, n), +le: Le(15n, b), +less: Le(c, c2)) -> O.no_worse(15n, 1n, c, b, n, Nat.mul(n, c2)):
  match n:
    case 0n:
      Empty.absurd(O.no_worse(15n, 1n, c, b, 0n, 0n), A.false_true(some))
    case 1n:
      one_copy(b, c, c2, le, less, A.lt_or_ge(15n, b))
    case 2n+j:
      Inl{many(b, j, le)}

# ---- The theorem ----

# The exit looks east.
def nova_print() -> L.Design:
  L.Design{3n, 5n, [L.Part{L.Factory{L.Nova{}, Game.East{}}, 0n, 1n},
    L.Part{L.Conveyor{Game.North{}, L.Silicon{}, Game.North{}}, 0n, 0n},
    L.Part{L.Conveyor{Game.North{}, L.Lead{}, Game.North{}}, 1n, 0n},
    L.Part{L.Conveyor{Game.North{}, L.Titanium{}, Game.North{}}, 2n, 0n},
    L.Part{L.Node{}, 0n, 4n}]}

def nova_works(r: R.Rate, +le: M.Yes(B.reach(L.Nova{}, r))) -> L.works(L.Nova{}, r, nova_print()):
  match r:
    case R.Rate{+n, +p}:
      ({==}, ({==}, B.keeps_up(L.Nova{}, n, p, le, {==}, {==})))

# UnitBest.one_factory for the nova: the 3x5 print serves every request one factory
# can meet, and no legal print in any number of copies is better.
law one_nova:
  for +r: R.Rate
  for +le: M.Yes(B.reach(L.Nova{}, r))
  L.works(L.Nova{}, r, nova_print()) & L.Best(L.Nova{}, nova_print())

def one_nova(r, le):
  (nova_works(r, le), +e => +n => +some => +ok => least(L.area(e), n, 261n, L.total(e), some, fifteen_tiles(e, ok), B.least_cost(L.Nova{}, e, ok)))
