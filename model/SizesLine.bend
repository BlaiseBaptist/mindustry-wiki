import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S
import ./SizesKind.bend as K

# The way a link points, on cells.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# For two numbers: the same, or one of them is less and not the other.
def tri(e: Bool, l: Bool, g: Bool) -> Bool:
  match e l g:
    case True{} False{} False{}:
      True{}
    case False{} True{} False{}:
      True{}
    case False{} False{} True{}:
      True{}
    case _ _ _:
      False{}

def tri_of(a: Nat, b: Nat) -> Yes(tri(Nat.is_eq(a, b), Nat.is_lt(a, b), Nat.is_lt(b, a))):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+m:
      {==}
    case 1n+n 0n:
      {==}
    case 1n+n 1n+m:
      tri_of(n, m)

def one_line(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} False{}:
      True{}
    case False{} True{}:
      True{}
    case _ _:
      False{}

# e, l, g: the columns are the same, the first is less, the second is less. f, u, d: the rows.
def table(e: Bool, l: Bool, g: Bool, f: Bool, u: Bool, d: Bool, x: Yes(tri(e, l, g)), y: Yes(tri(f, u, d)), z: Yes(one_line(e, f))) -> {Some{B.rot_or(M.toward(l, u, g, True{}))} == M.toward(f && l, e && u, f && g, e && d) : Maybe<&2, Game.Rot>}:
  match e l g f u d:
    case False{} False{} False{} False{} False{} False{}:
      Empty.absurd({Some{Game.South{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} False{} False{} False{} False{} True{}:
      Empty.absurd({Some{Game.South{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} False{} False{} False{} True{} False{}:
      Empty.absurd({Some{Game.North{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} False{} False{} False{} True{} True{}:
      Empty.absurd({Some{Game.North{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} False{} False{} True{} False{} False{}:
      Empty.absurd({Some{Game.South{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} False{} False{} True{} False{} True{}:
      Empty.absurd({Some{Game.South{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} False{} False{} True{} True{} False{}:
      Empty.absurd({Some{Game.North{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} False{} False{} True{} True{} True{}:
      Empty.absurd({Some{Game.North{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} False{} True{} False{} False{} False{}:
      Empty.absurd({Some{Game.West{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case False{} False{} True{} False{} False{} True{}:
      Empty.absurd({Some{Game.West{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(z))
    case False{} False{} True{} False{} True{} False{}:
      Empty.absurd({Some{Game.North{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(z))
    case False{} False{} True{} False{} True{} True{}:
      Empty.absurd({Some{Game.North{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case False{} False{} True{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{} False{} True{}:
      Empty.absurd({Some{Game.West{}} == Some{Game.West{}} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case False{} False{} True{} True{} True{} False{}:
      Empty.absurd({Some{Game.North{}} == Some{Game.West{}} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case False{} False{} True{} True{} True{} True{}:
      Empty.absurd({Some{Game.North{}} == Some{Game.West{}} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case False{} True{} False{} False{} False{} False{}:
      Empty.absurd({Some{Game.East{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case False{} True{} False{} False{} False{} True{}:
      Empty.absurd({Some{Game.East{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(z))
    case False{} True{} False{} False{} True{} False{}:
      Empty.absurd({Some{Game.East{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(z))
    case False{} True{} False{} False{} True{} True{}:
      Empty.absurd({Some{Game.East{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case False{} True{} False{} True{} False{} False{}:
      {==}
    case False{} True{} False{} True{} False{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case False{} True{} False{} True{} True{} False{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case False{} True{} False{} True{} True{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case False{} True{} True{} False{} False{} False{}:
      Empty.absurd({Some{Game.East{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} True{} True{} False{} False{} True{}:
      Empty.absurd({Some{Game.East{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} True{} True{} False{} True{} False{}:
      Empty.absurd({Some{Game.East{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} True{} True{} False{} True{} True{}:
      Empty.absurd({Some{Game.East{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} True{} True{} True{} False{} False{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} True{} True{} True{} False{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} True{} True{} True{} True{} False{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case False{} True{} True{} True{} True{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} False{} False{} False{} False{} False{}:
      Empty.absurd({Some{Game.South{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case True{} False{} False{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{} True{} False{}:
      {==}
    case True{} False{} False{} False{} True{} True{}:
      Empty.absurd({Some{Game.North{}} == Some{Game.North{}} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case True{} False{} False{} True{} False{} False{}:
      Empty.absurd({Some{Game.South{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(z))
    case True{} False{} False{} True{} False{} True{}:
      Empty.absurd({Some{Game.South{}} == Some{Game.South{}} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case True{} False{} False{} True{} True{} False{}:
      Empty.absurd({Some{Game.North{}} == Some{Game.North{}} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case True{} False{} False{} True{} True{} True{}:
      Empty.absurd({Some{Game.North{}} == Some{Game.North{}} : Maybe<&2, Game.Rot>}, A.false_true(y))
    case True{} False{} True{} False{} False{} False{}:
      Empty.absurd({Some{Game.West{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} False{} True{} False{} False{} True{}:
      Empty.absurd({Some{Game.West{}} == Some{Game.South{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} False{} True{} False{} True{} False{}:
      Empty.absurd({Some{Game.North{}} == Some{Game.North{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} False{} True{} False{} True{} True{}:
      Empty.absurd({Some{Game.North{}} == Some{Game.North{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} False{} True{} True{} False{} False{}:
      Empty.absurd({Some{Game.West{}} == Some{Game.West{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} False{} True{} True{} False{} True{}:
      Empty.absurd({Some{Game.West{}} == Some{Game.West{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} False{} True{} True{} True{} False{}:
      Empty.absurd({Some{Game.North{}} == Some{Game.North{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} False{} True{} True{} True{} True{}:
      Empty.absurd({Some{Game.North{}} == Some{Game.North{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} False{} False{} False{} False{}:
      Empty.absurd({Some{Game.East{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} False{} False{} False{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.South{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} False{} False{} True{} False{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.North{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} False{} False{} True{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.North{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} False{} True{} False{} False{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} False{} True{} False{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} False{} True{} True{} False{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} False{} True{} True{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} True{} False{} False{} False{}:
      Empty.absurd({Some{Game.East{}} == None{} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} True{} False{} False{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.South{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} True{} False{} True{} False{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.North{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} True{} False{} True{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.North{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} True{} True{} False{} False{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} True{} True{} False{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} True{} True{} True{} False{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))
    case True{} True{} True{} True{} True{} True{}:
      Empty.absurd({Some{Game.East{}} == Some{Game.East{}} : Maybe<&2, Game.Rot>}, A.false_true(x))

# A link from one cell to another in the same row or column.
def link_ahead(+i: Nat, +j: Nat, +a: Nat, +b: Nat, +h: Yes(one_line(Nat.is_eq(i, a), Nat.is_eq(j, b)))) -> {Some{B.link_dir(i, j, a, b)} == K.ahead(S.Cell{i, j}, S.Cell{a, b}) : Maybe<&2, Game.Rot>}:
  table(Nat.is_eq(i, a), Nat.is_lt(i, a), Nat.is_lt(a, i), Nat.is_eq(j, b), Nat.is_lt(j, b), Nat.is_lt(b, j), tri_of(i, a), tri_of(j, b), h)

def slide_dx(p: Nat, -i: Nat, -j: Nat, -a: Nat, -b: Nat) -> {B.link_dir(Nat.add(p, i), j, Nat.add(p, a), b) == B.link_dir(i, j, a, b) : Game.Rot}:
  match p:
    case 0n:
      {==}
    case 1n+r:
      slide_dx(r, i, j, a, b)

def slide_dy(p: Nat, -i: Nat, -j: Nat, -a: Nat, -b: Nat) -> {B.link_dir(i, Nat.add(p, j), a, Nat.add(p, b)) == B.link_dir(i, j, a, b) : Game.Rot}:
  match p:
    case 0n:
      {==}
    case 1n+r:
      slide_dy(r, i, j, a, b)

def slide_eq(p: Nat, -i: Nat, -a: Nat) -> {Nat.is_eq(Nat.add(p, i), Nat.add(p, a)) == Nat.is_eq(i, a) : Bool}:
  match p:
    case 0n:
      {==}
    case 1n+r:
      slide_eq(r, i, a)

def either_one(a: Bool, b: Bool, h: Yes(a || b), n: Yes(Bool.not(a && b))) -> Yes(one_line(a, b)):
  match a b:
    case True{} True{}:
      Empty.absurd(Yes(False{}), A.false_true(n))
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      Empty.absurd(Yes(False{}), A.false_true(h))

# A block at x, y links to a, b in the direction d.
def Lined(+x: Nat, +y: Nat, +a: Nat, +b: Nat, +d: Game.Rot) -> Data:
  M.Both(Yes(Nat.is_eq(x, a) || Nat.is_eq(y, b)), {B.link_dir(x, y, a, b) == d : Game.Rot})

# The same from the lower left corner p, q of the box.
def lined_cells(+p: Nat, +q: Nat, +i: Nat, +j: Nat, +a: Nat, +b: Nat, +d: Game.Rot, +n: Yes(Bool.not(S.same(S.Cell{i, j}, S.Cell{a, b}))), h: Lined(Nat.add(p, i), Nat.add(q, j), Nat.add(p, a), Nat.add(q, b), d)) -> {Some{d} == K.ahead(S.Cell{i, j}, S.Cell{a, b}) : Maybe<&2, Game.Rot>}:
  (x, y) = h
  +l = {(%slide_eq(p, i, a) : Yes(_ || Nat.is_eq(j, b)) %slide_eq(q, j, b) : Yes(Nat.is_eq(Nat.add(p, i), Nat.add(p, a)) || _) x) : Yes(Nat.is_eq(i, a) || Nat.is_eq(j, b))}
  %y : {Some{_} == K.ahead(S.Cell{i, j}, S.Cell{a, b}) : Maybe<&2, Game.Rot>}
  %Equal.sym(Game.Rot, B.link_dir(Nat.add(p, i), Nat.add(q, j), Nat.add(p, a), Nat.add(q, b)), B.link_dir(i, j, a, b), Equal.trans(Game.Rot, B.link_dir(Nat.add(p, i), Nat.add(q, j), Nat.add(p, a), Nat.add(q, b)), B.link_dir(i, Nat.add(q, j), a, Nat.add(q, b)), B.link_dir(i, j, a, b), slide_dx(p, i, Nat.add(q, j), a, Nat.add(q, b)), slide_dy(q, i, j, a, b))) : {Some{_} == K.ahead(S.Cell{i, j}, S.Cell{a, b}) : Maybe<&2, Game.Rot>}
  link_ahead(i, j, a, b, either_one(Nat.is_eq(i, a), Nat.is_eq(j, b), l, n))

# ---- By way of a place two tiles outside the edge ----

# x, y lies no further out on side s than u, v.
def inner(x: Nat, y: Nat, u: Nat, v: Nat, s: Game.Rot) -> Bool:
  match s:
    case Game.East{}:
      Nat.is_le(x, u)
    case Game.North{}:
      Nat.is_le(y, v)
    case Game.West{}:
      Nat.is_le(u, x)
    case Game.South{}:
      Nat.is_le(v, y)

def tri_less(e: Bool, l: Bool, g: Bool, h: Yes(tri(e, l, g)), y: Yes(l)) -> {g == False{} : Bool}:
  match e l g:
    case _ False{} _:
      Empty.absurd({g == False{} : Bool}, A.false_true(y))
    case _ True{} False{}:
      {==}
    case True{} True{} True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(h))
    case False{} True{} True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(h))

def tri_same(e: Bool, l: Bool, g: Bool, h: Yes(tri(e, l, g)), y: Yes(e)) -> {l == False{} : Bool} & {g == False{} : Bool}:
  match e l g:
    case False{} _ _:
      Empty.absurd({l == False{} : Bool} & {g == False{} : Bool}, A.false_true(y))
    case True{} False{} False{}:
      ({==}, {==})
    case True{} True{} _:
      Empty.absurd({True{} == False{} : Bool} & {g == False{} : Bool}, A.false_true(h))
    case True{} False{} True{}:
      Empty.absurd({False{} == False{} : Bool} & {True{} == False{} : Bool}, A.false_true(h))

def dir_is(+x: Nat, +y: Nat, +a: Nat, +b: Nat, +l: Bool, +u: Bool, +g: Bool, +h: {Nat.is_lt(x, a) == l : Bool}, +k: {Nat.is_lt(y, b) == u : Bool}, +m: {Nat.is_lt(a, x) == g : Bool}) -> {B.link_dir(x, y, a, b) == B.rot_or(M.toward(l, u, g, True{})) : Game.Rot}:
  %h : {B.link_dir(x, y, a, b) == B.rot_or(M.toward(_, u, g, True{})) : Game.Rot}
  %k : {B.link_dir(x, y, a, b) == B.rot_or(M.toward(Nat.is_lt(x, a), _, g, True{})) : Game.Rot}
  %m : {B.link_dir(x, y, a, b) == B.rot_or(M.toward(Nat.is_lt(x, a), Nat.is_lt(y, b), _, True{})) : Game.Rot}
  {==}

# Two targets a, b and c, e that lie the same way from x, y.
def dirs(+x: Nat, +y: Nat, +a: Nat, +b: Nat, +c: Nat, +e: Nat, +d: Game.Rot, +l: Bool, +u: Bool, +g: Bool, +q: {B.link_dir(x, y, a, b) == d : Game.Rot},
    +h: {Nat.is_lt(x, a) == l : Bool}, +k: {Nat.is_lt(y, b) == u : Bool}, +m: {Nat.is_lt(a, x) == g : Bool}, +h2: {Nat.is_lt(x, c) == l : Bool}, +k2: {Nat.is_lt(y, e) == u : Bool}, +m2: {Nat.is_lt(c, x) == g : Bool}) -> {B.link_dir(x, y, c, e) == d : Game.Rot}:
  Equal.trans(Game.Rot, B.link_dir(x, y, c, e), B.rot_or(M.toward(l, u, g, True{})), d, dir_is(x, y, c, e, l, u, g, h2, k2, m2),
    Equal.trans(Game.Rot, B.rot_or(M.toward(l, u, g, True{})), B.link_dir(x, y, a, b), d, Equal.sym(Game.Rot, B.link_dir(x, y, a, b), B.rot_or(M.toward(l, u, g, True{})), dir_is(x, y, a, b, l, u, g, h, k, m)), q))

def less_not(+a: Nat, +b: Nat, +h: Yes(Nat.is_lt(a, b))) -> {Nat.is_lt(b, a) == False{} : Bool}:
  tri_less(Nat.is_eq(a, b), Nat.is_lt(a, b), Nat.is_lt(b, a), tri_of(a, b), h)

def same_not(+a: Nat, +b: Nat, +h: Yes(Nat.is_eq(a, b))) -> {Nat.is_lt(a, b) == False{} : Bool} & {Nat.is_lt(b, a) == False{} : Bool}:
  tri_same(Nat.is_eq(a, b), Nat.is_lt(a, b), Nat.is_lt(b, a), tri_of(a, b), h)

def first_of(-a: Data, -b: Data, h: a & b) -> a:
  (x, y) = h
  x

def second_of(-a: Data, -b: Data, h: a & b) -> b:
  (x, y) = h
  y

def less_ne(+a: Nat, +b: Nat, +h: Yes(Nat.is_lt(a, b)), y: Yes(Nat.is_eq(a, b))) -> Empty:
  M.clash(Equal.trans(Bool, False{}, Nat.is_lt(a, b), True{}, Equal.sym(Bool, Nat.is_lt(a, b), False{}, first_of({Nat.is_lt(a, b) == False{} : Bool}, {Nat.is_lt(b, a) == False{} : Bool}, same_not(a, b, y))), h))

def no_both(b: Bool, y: Yes(b), n: Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      A.false_true(n)
    case False{}:
      A.false_true(y)

def ne_less(+a: Nat, +b: Nat, d: Yes(Nat.is_le(b, a)) | Yes(Nat.is_lt(a, b)), +h: Yes(Nat.is_le(a, b)), +n: Yes(Bool.not(Nat.is_eq(a, b)))) -> Yes(Nat.is_lt(a, b)):
  match d:
    case Inl{y}:
      Empty.absurd(Yes(Nat.is_lt(a, b)), no_both(Nat.is_eq(a, b), A.is_eq_of_eq(a, b, A.le_antisym(a, b, h, y)), n))
    case Inr{y}:
      y

def drop_one(a: Bool, b: Bool, +h: Yes(b), n: Yes(Bool.not(a && b))) -> Yes(Bool.not(a)):
  match a b:
    case False{} _:
      {==}
    case True{} True{}:
      Empty.absurd(Yes(False{}), A.false_true(n))
    case True{} False{}:
      Empty.absurd(Yes(False{}), A.false_true(h))

def lt_of(+a: Nat, +b: Nat, +h: Yes(Nat.is_le(a, b)), +n: Yes(Bool.not(Nat.is_eq(a, b)))) -> Yes(Nat.is_lt(a, b)):
  ne_less(a, b, A.le_or_gt(b, a), h, n)

def other(+a: Bool, +b: Bool, h: Yes(a || b), f: Yes(a) -> Empty) -> Yes(b):
  S.either(a, b, Yes(b), h, y => Empty.absurd(Yes(b), f(y)), y => y)

def swap_and(a: Bool, b: Bool, h: Yes(Bool.not(a && b))) -> Yes(Bool.not(b && a)):
  match a b:
    case True{} True{}:
      h
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def not_true(b: Bool, f: Yes(b) -> Empty) -> Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(Yes(False{}), f({==}))
    case False{}:
      {==}

def or_turn(+a: Bool, +b: Bool, h: Yes(a || b)) -> Yes(b || a):
  S.either(a, b, Yes(b || a), h, y => PF.or_r(b, a, y), y => PF.or_l(b, a, y))

def no_eq_turn(+a: Nat, +b: Nat, +n: Yes(Bool.not(Nat.is_eq(a, b)))) -> Yes(Bool.not(Nat.is_eq(b, a))):
  not_true(Nat.is_eq(b, a), y => no_both(Nat.is_eq(a, b), A.is_eq_of_eq(a, b, Equal.sym(Nat, b, a, PF.same_nat(b, a, y))), n))

# Far away in a straight line on side s: then the port just before it lies the same way.
def by_east(+x: Nat, +y: Nat, +u: Nat, +v: Nat, +d: Game.Rot, +i: Yes(inner(x, y, 4n+u, 4n+v, Game.East{})), +n: Yes(Bool.not(Nat.is_eq(x, 4n+u) && Nat.is_eq(y, 4n+v))), h: Lined(x, y, 6n+u, 4n+v, d)) -> Lined(x, y, 4n+u, 4n+v, d):
  (+l, +q) = h
  +w = {A.le_lt_trans(x, 4n+u, 6n+u, i, A.lt_trans(4n+u, 5n+u, 6n+u, A.lt_succ(4n+u), A.lt_succ(5n+u))) : Yes(Nat.is_lt(x, 6n+u))}
  +s = {other(Nat.is_eq(x, 6n+u), Nat.is_eq(y, 4n+v), l, z => less_ne(x, 6n+u, w, z)) : Yes(Nat.is_eq(y, 4n+v))}
  +m = {drop_one(Nat.is_eq(x, 4n+u), Nat.is_eq(y, 4n+v), s, n) : Yes(Bool.not(Nat.is_eq(x, 4n+u)))}
  +r = {lt_of(x, 4n+u, i, m) : Yes(Nat.is_lt(x, 4n+u))}
  (PF.or_r(Nat.is_eq(x, 4n+u), Nat.is_eq(y, 4n+v), s), dirs(x, y, 6n+u, 4n+v, 4n+u, 4n+v, d, True{}, False{}, False{}, q, w, first_of({Nat.is_lt(y, 4n+v) == False{} : Bool}, {Nat.is_lt(4n+v, y) == False{} : Bool}, same_not(y, 4n+v, s)), less_not(x, 6n+u, w), r, first_of({Nat.is_lt(y, 4n+v) == False{} : Bool}, {Nat.is_lt(4n+v, y) == False{} : Bool}, same_not(y, 4n+v, s)), less_not(x, 4n+u, r)))

def by_north(+x: Nat, +y: Nat, +u: Nat, +v: Nat, +d: Game.Rot, +i: Yes(inner(x, y, 4n+u, 4n+v, Game.North{})), +n: Yes(Bool.not(Nat.is_eq(x, 4n+u) && Nat.is_eq(y, 4n+v))), h: Lined(x, y, 4n+u, 6n+v, d)) -> Lined(x, y, 4n+u, 4n+v, d):
  (+l, +q) = h
  +w = {A.le_lt_trans(y, 4n+v, 6n+v, i, A.lt_trans(4n+v, 5n+v, 6n+v, A.lt_succ(4n+v), A.lt_succ(5n+v))) : Yes(Nat.is_lt(y, 6n+v))}
  +s = {other(Nat.is_eq(y, 6n+v), Nat.is_eq(x, 4n+u), or_turn(Nat.is_eq(x, 4n+u), Nat.is_eq(y, 6n+v), l), z => less_ne(y, 6n+v, w, z)) : Yes(Nat.is_eq(x, 4n+u))}
  +m = {drop_one(Nat.is_eq(y, 4n+v), Nat.is_eq(x, 4n+u), s, swap_and(Nat.is_eq(x, 4n+u), Nat.is_eq(y, 4n+v), n)) : Yes(Bool.not(Nat.is_eq(y, 4n+v)))}
  +r = {lt_of(y, 4n+v, i, m) : Yes(Nat.is_lt(y, 4n+v))}
  (PF.or_l(Nat.is_eq(x, 4n+u), Nat.is_eq(y, 4n+v), s), dirs(x, y, 4n+u, 6n+v, 4n+u, 4n+v, d, False{}, True{}, False{}, q, first_of({Nat.is_lt(x, 4n+u) == False{} : Bool}, {Nat.is_lt(4n+u, x) == False{} : Bool}, same_not(x, 4n+u, s)), w, second_of({Nat.is_lt(x, 4n+u) == False{} : Bool}, {Nat.is_lt(4n+u, x) == False{} : Bool}, same_not(x, 4n+u, s)), first_of({Nat.is_lt(x, 4n+u) == False{} : Bool}, {Nat.is_lt(4n+u, x) == False{} : Bool}, same_not(x, 4n+u, s)), r, second_of({Nat.is_lt(x, 4n+u) == False{} : Bool}, {Nat.is_lt(4n+u, x) == False{} : Bool}, same_not(x, 4n+u, s))))

def by_west(+x: Nat, +y: Nat, +u: Nat, +v: Nat, +d: Game.Rot, +i: Yes(inner(x, y, 4n+u, 4n+v, Game.West{})), +n: Yes(Bool.not(Nat.is_eq(x, 4n+u) && Nat.is_eq(y, 4n+v))), h: Lined(x, y, 2n+u, 4n+v, d)) -> Lined(x, y, 4n+u, 4n+v, d):
  (+l, +q) = h
  +w = {A.lt_le_trans(2n+u, 4n+u, x, A.lt_trans(2n+u, 3n+u, 4n+u, A.lt_succ(2n+u), A.lt_succ(3n+u)), i) : Yes(Nat.is_lt(2n+u, x))}
  +s = {other(Nat.is_eq(x, 2n+u), Nat.is_eq(y, 4n+v), l, z => less_ne(2n+u, x, w, A.is_eq_of_eq(2n+u, x, Equal.sym(Nat, x, 2n+u, PF.same_nat(x, 2n+u, z))))) : Yes(Nat.is_eq(y, 4n+v))}
  +m = {drop_one(Nat.is_eq(x, 4n+u), Nat.is_eq(y, 4n+v), s, n) : Yes(Bool.not(Nat.is_eq(x, 4n+u)))}
  +r = {lt_of(4n+u, x, i, no_eq_turn(x, 4n+u, m)) : Yes(Nat.is_lt(4n+u, x))}
  (PF.or_r(Nat.is_eq(x, 4n+u), Nat.is_eq(y, 4n+v), s), dirs(x, y, 2n+u, 4n+v, 4n+u, 4n+v, d, False{}, False{}, True{}, q, less_not(2n+u, x, w), first_of({Nat.is_lt(y, 4n+v) == False{} : Bool}, {Nat.is_lt(4n+v, y) == False{} : Bool}, same_not(y, 4n+v, s)), w, less_not(4n+u, x, r), first_of({Nat.is_lt(y, 4n+v) == False{} : Bool}, {Nat.is_lt(4n+v, y) == False{} : Bool}, same_not(y, 4n+v, s)), r))

def by_south(+x: Nat, +y: Nat, +u: Nat, +v: Nat, +d: Game.Rot, +i: Yes(inner(x, y, 4n+u, 4n+v, Game.South{})), +n: Yes(Bool.not(Nat.is_eq(x, 4n+u) && Nat.is_eq(y, 4n+v))), h: Lined(x, y, 4n+u, 2n+v, d)) -> Lined(x, y, 4n+u, 4n+v, d):
  (+l, +q) = h
  +w = {A.lt_le_trans(2n+v, 4n+v, y, A.lt_trans(2n+v, 3n+v, 4n+v, A.lt_succ(2n+v), A.lt_succ(3n+v)), i) : Yes(Nat.is_lt(2n+v, y))}
  +s = {other(Nat.is_eq(y, 2n+v), Nat.is_eq(x, 4n+u), or_turn(Nat.is_eq(x, 4n+u), Nat.is_eq(y, 2n+v), l), z => less_ne(2n+v, y, w, A.is_eq_of_eq(2n+v, y, Equal.sym(Nat, y, 2n+v, PF.same_nat(y, 2n+v, z))))) : Yes(Nat.is_eq(x, 4n+u))}
  +m = {drop_one(Nat.is_eq(y, 4n+v), Nat.is_eq(x, 4n+u), s, swap_and(Nat.is_eq(x, 4n+u), Nat.is_eq(y, 4n+v), n)) : Yes(Bool.not(Nat.is_eq(y, 4n+v)))}
  +r = {lt_of(4n+v, y, i, no_eq_turn(y, 4n+v, m)) : Yes(Nat.is_lt(4n+v, y))}
  (PF.or_l(Nat.is_eq(x, 4n+u), Nat.is_eq(y, 4n+v), s), dirs(x, y, 4n+u, 2n+v, 4n+u, 4n+v, d, False{}, False{}, False{}, q, first_of({Nat.is_lt(x, 4n+u) == False{} : Bool}, {Nat.is_lt(4n+u, x) == False{} : Bool}, same_not(x, 4n+u, s)), less_not(2n+v, y, w), second_of({Nat.is_lt(x, 4n+u) == False{} : Bool}, {Nat.is_lt(4n+u, x) == False{} : Bool}, same_not(x, 4n+u, s)), first_of({Nat.is_lt(x, 4n+u) == False{} : Bool}, {Nat.is_lt(4n+u, x) == False{} : Bool}, same_not(x, 4n+u, s)), less_not(4n+v, y, r), second_of({Nat.is_lt(x, 4n+u) == False{} : Bool}, {Nat.is_lt(4n+u, x) == False{} : Bool}, same_not(x, 4n+u, s))))

def link_x(l: Game.Link) -> Nat:
  match l:
    case Game.Link{x, y}:
      x

def link_y(l: Game.Link) -> Nat:
  match l:
    case Game.Link{x, y}:
      y

def before(+x: Nat, +y: Nat, +u: Nat, +v: Nat, +d: Game.Rot, s: Game.Rot, +i: Yes(inner(x, y, 4n+u, 4n+v, s)), +n: Yes(Bool.not(Nat.is_eq(x, 4n+u) && Nat.is_eq(y, 4n+v))), h: Lined(x, y, link_x(B.ahead(4n+u, 4n+v, s, 2n)), link_y(B.ahead(4n+u, 4n+v, s, 2n)), d)) -> Lined(x, y, 4n+u, 4n+v, d):
  match s:
    case Game.East{}:
      by_east(x, y, u, v, d, i, n, h)
    case Game.North{}:
      by_north(x, y, u, v, d, i, n, h)
    case Game.West{}:
      by_west(x, y, u, v, d, i, n, h)
    case Game.South{}:
      by_south(x, y, u, v, d, i, n, h)
