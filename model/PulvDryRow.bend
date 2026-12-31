import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorGround.bend as U
import ./FloorLimit.bend as Li
import ./FloorRim.bend as Q
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./PulvDryStart.bend as S

# PRINTS OF ONE ROW. The tiles of a print of 7x1 or 1x7 stand at places 0 to 6;
# a tile's place says what is there (cls_is), and what holds for the tiles can be
# counted over the places (count_places). Written from dryRow.src with pre.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# The box, and whether it is wide (7x1) or high (1x7).
type Eye is Data:
  Eye{lying: Bool, box: B.Bounds}

def box_of(e: Eye) -> B.Bounds:
  match e:
    case Eye{l, b}:
      b

def lie(e: Eye) -> Bool:
  match e:
    case Eye{l, b}:
      l

def x_at(c: T.Cell) -> Nat:
  match c:
    case T.Cell{i, j}:
      i

def y_at(c: T.Cell) -> Nat:
  match c:
    case T.Cell{i, j}:
      j

def more(+i: Nat) -> {Nat.add(i, 1n) == 1n+i : Nat}:
  Equal.trans(Nat, Nat.add(i, 1n), 1n+Nat.add(i, 0n), 1n+i, A.add_succ(i, 0n), A.succ_cong(Nat.add(i, 0n), i, A.add_zero(i)))

def plus_one(+i: Nat) -> Yes(Nat.is_lt(i, Nat.add(i, 1n))):
  %Equal.sym(Nat, Nat.add(i, 1n), 1n+i, more(i)) : Yes(Nat.is_lt(i, _))
  A.lt_succ(i)

def and_no(a: Bool) -> {Bool.and(a, False{}) == False{} : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def eq_turn(i: Nat, j: Nat, y: Yes(Nat.is_eq(i, j))) -> Yes(Nat.is_eq(j, i)):
  match i j:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd(Yes(False{}), M.clash(y))
    case 1n+p 0n:
      Empty.absurd(Yes(False{}), M.clash(y))
    case 1n+p 1n+q:
      eq_turn(p, q, y)

# Less than 1 + m and not m.
def less(k: Nat, m: Nat, l: Yes(Nat.is_lt(k, 1n+m)), n: {Nat.is_eq(k, m) == False{} : Bool}) -> Yes(Nat.is_lt(k, m)):
  match k m:
    case 0n 0n:
      Empty.absurd(Yes(False{}), M.clash(Equal.sym(Bool, True{}, False{}, n)))
    case 0n 1n+q:
      {==}
    case 1n++p 0n:
      Empty.absurd(Yes(False{}), A.not_lt_zero(p, l))
    case 1n+p 1n+q:
      less(p, q, l, n)

def cell_at(l: Bool, o: Nat) -> T.Cell:
  match l:
    case True{}:
      T.Cell{o, 0n}
    case False{}:
      T.Cell{0n, o}

def along(l: Bool, c: T.Cell) -> Nat:
  match l c:
    case True{} T.Cell{i, j}:
      i
    case False{} T.Cell{i, j}:
      j

# The place of t.
def off(e: Eye, +t: G.Tile) -> Nat:
  match e:
    case Eye{+l, +b}:
      along(l, U.corner(b, t))

def sits(e: Eye, +t: G.Tile) -> Bool:
  match e:
    case Eye{+l, +b}:
      Bool.and(T.same(U.corner(b, t), cell_at(l, along(l, U.corner(b, t)))), Bool.and(Nat.is_eq(U.tile_side(t), 1n), U.in_box(b, t)))

def all_sit(ts: +List<G.Tile>, +e: Eye) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, r}:
      Bool.and(Bool.and(sits(e, t), Nat.is_lt(off(e, t), 7n)), all_sit(r, e))

# ---- What is at a place ----

type Class is Data:
  Mac{}
  Car{}
  Non{}

def class_of(fc: Bool, port: Bool) -> Class:
  match fc port:
    case True{} port:
      Mac{}
    case False{} True{}:
      Car{}
    case False{} False{}:
      Non{}

def kind(+t: G.Tile) -> Class:
  class_of(V.is_fac(G.block_of(t)), L.is_port(G.block_of(t)))

def seen(here: Bool, k: Class, rest: Class) -> Class:
  match here:
    case True{}:
      k
    case False{}:
      rest

def cls(ts: +List<G.Tile>, +e: Eye, +o: Nat) -> Class:
  match ts:
    case Nil{}:
      Non{}
    case Con{+t, r}:
      seen(Nat.is_eq(off(e, t), o), kind(t), cls(r, e, o))

# ---- Two tiles at one place overlap ----

def same_sq(l: Bool, +o: Nat) -> Yes(R.meets(T.at_sq(cell_at(l, o), 1n), T.at_sq(cell_at(l, o), 1n))):
  match l:
    case True{}:
      R.and_i(R.share(o, 1n, o, 1n), R.share(0n, 1n, 0n, 1n), R.and_i(Nat.is_lt(o, Nat.add(o, 1n)), Nat.is_lt(o, Nat.add(o, 1n)), plus_one(o), plus_one(o)), {==})
    case False{}:
      R.and_i(R.share(0n, 1n, 0n, 1n), R.share(o, 1n, o, 1n), {==}, R.and_i(Nat.is_lt(o, Nat.add(o, 1n)), Nat.is_lt(o, Nat.add(o, 1n)), plus_one(o), plus_one(o)))

# The square of a tile that sits at o.
def at_o(e: Eye, +t: G.Tile, +y: Yes(sits(e, t))) -> {U.sq(box_of(e), t) == T.at_sq(cell_at(lie(e), off(e, t)), 1n) : R.Sq}:
  match e:
    case Eye{+l, +b}:
      +c = {U.corner(b, t) : T.Cell}
      +p = {cell_at(l, along(l, c)) : T.Cell}
      +y1 = {T.same(c, p) : Bool}
      +y2 = {Nat.is_eq(U.tile_side(t), 1n) : Bool}
      +y3 = {U.in_box(b, t) : Bool}
      %T.same_eq(c, p, R.and_l(y1, Bool.and(y2, y3), y)) : {U.sq(b, t) == T.at_sq(_, 1n) : R.Sq}
      Li.corner_sq(b, t, 1n, A.eq_of_is_eq(U.tile_side(t), 1n, R.and_l(y2, y3, R.and_r(y1, Bool.and(y2, y3), y))))

def boxed(e: Eye, +t: G.Tile, +y: Yes(sits(e, t))) -> Yes(U.in_box(box_of(e), t)):
  match e:
    case Eye{+l, +b}:
      +c = {U.corner(b, t) : T.Cell}
      +y2 = {Nat.is_eq(U.tile_side(t), 1n) : Bool}
      R.and_r(y2, U.in_box(b, t), R.and_r(T.same(c, cell_at(l, along(l, c))), Bool.and(y2, U.in_box(b, t)), y))

def sized(e: Eye, +t: G.Tile, +y: Yes(sits(e, t))) -> {U.tile_side(t) == 1n : Nat}:
  match e:
    case Eye{+l, +b}:
      +c = {U.corner(b, t) : T.Cell}
      +y2 = {Nat.is_eq(U.tile_side(t), 1n) : Bool}
      A.eq_of_is_eq(U.tile_side(t), 1n, R.and_l(y2, U.in_box(b, t), R.and_r(T.same(c, cell_at(l, along(l, c))), Bool.and(y2, U.in_box(b, t)), y)))

def overlaps(+e: Eye, +t: G.Tile, +u: G.Tile, +y: Yes(sits(e, t)), +z: Yes(sits(e, u)), +s: {off(e, t) == off(e, u) : Nat}) -> Yes(G.overlap(U.moved(t), U.moved(u))):
  +b = {box_of(e) : B.Bounds}
  %Equal.sym(Bool, G.overlap(U.moved(t), U.moved(u)), R.meets(U.sq(b, t), U.sq(b, u)), U.meets_same(b, t, u, boxed(e, t, y), boxed(e, u, z))) : Yes(_)
  %Equal.sym(R.Sq, U.sq(b, t), T.at_sq(cell_at(lie(e), off(e, t)), 1n), at_o(e, t, y)) : Yes(R.meets(_, U.sq(b, u)))
  %Equal.sym(R.Sq, U.sq(b, u), T.at_sq(cell_at(lie(e), off(e, u)), 1n), at_o(e, u, z)) : Yes(R.meets(T.at_sq(cell_at(lie(e), off(e, t)), 1n), _))
  %s : Yes(R.meets(T.at_sq(cell_at(lie(e), off(e, t)), 1n), T.at_sq(cell_at(lie(e), _), 1n)))
  same_sq(lie(e), off(e, t))

# ---- Tiles by their index ----

def sit_at(ts: +List<G.Tile>, j: Nat, +e: Eye, +t: G.Tile, g: {List.get(&2, G.Tile, ts, j) == Some{t} : Maybe<&2, G.Tile>}, +a: Yes(all_sit(ts, e))) -> Yes(Bool.and(sits(e, t), Nat.is_lt(off(e, t), 7n))):
  match ts j:
    case Nil{} j:
      Empty.absurd(Yes(Bool.and(sits(e, t), Nat.is_lt(off(e, t), 7n))), M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => S.has_tile(z), None{}, Some{t}, g)))
    case Con{+u, +r} 0n:
      %S.some_tile(u, t, g) : Yes(Bool.and(sits(e, _), Nat.is_lt(off(e, _), 7n)))
      R.and_l(Bool.and(sits(e, u), Nat.is_lt(off(e, u), 7n)), all_sit(r, e), a)
    case Con{+u, +r} 1n+p:
      sit_at(r, p, e, t, g, R.and_r(Bool.and(sits(e, u), Nat.is_lt(off(e, u), 7n)), all_sit(r, e), a))

def sits_at(+ts: +List<G.Tile>, +j: Nat, +e: Eye, +t: G.Tile, +g: {List.get(&2, G.Tile, ts, j) == Some{t} : Maybe<&2, G.Tile>}, +a: Yes(all_sit(ts, e))) -> Yes(sits(e, t)):
  R.and_l(sits(e, t), Nat.is_lt(off(e, t), 7n), sit_at(ts, j, e, t, g, a))

def seven(+ts: +List<G.Tile>, +j: Nat, +e: Eye, +t: G.Tile, +g: {List.get(&2, G.Tile, ts, j) == Some{t} : Maybe<&2, G.Tile>}, +a: Yes(all_sit(ts, e))) -> Yes(Nat.is_lt(off(e, t), 7n)):
  R.and_r(sits(e, t), Nat.is_lt(off(e, t), 7n), sit_at(ts, j, e, t, g, a))

def clear_get(ts: +List<G.Tile>, j: Nat, +t: G.Tile, +u: G.Tile, g: {List.get(&2, G.Tile, ts, j) == Some{u} : Maybe<&2, G.Tile>}, +c: Yes(G.clear_of(G.shift(ts), U.moved(t)))) -> Yes(Bool.not(G.overlap(U.moved(t), U.moved(u)))):
  match ts j:
    case Nil{} j:
      Empty.absurd(Yes(Bool.not(G.overlap(U.moved(t), U.moved(u)))), M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => S.has_tile(z), None{}, Some{u}, g)))
    case Con{G.Tile{+k, +x, +y, +rot, +it, +to, +ls}, +r} 0n:
      +w = {G.Tile{k, x, y, rot, it, to, ls} : G.Tile}
      %S.some_tile(w, u, g) : Yes(Bool.not(G.overlap(U.moved(t), U.moved(_))))
      R.and_l(Bool.not(G.overlap(U.moved(t), U.moved(w))), G.clear_of(G.shift(r), U.moved(t)), c)
    case Con{G.Tile{+k, +x, +y, +rot, +it, +to, +ls}, +r} 1n+p:
      +w = {G.Tile{k, x, y, rot, it, to, ls} : G.Tile}
      clear_get(r, p, t, u, g, R.and_r(Bool.not(G.overlap(U.moved(t), U.moved(w))), G.clear_of(G.shift(r), U.moved(t)), c))

# Two tiles at one place, the second further on in the list.
def later_two(+e: Eye, +t: G.Tile, +r: +List<G.Tile>, +j: Nat, +u: G.Tile, +g: {List.get(&2, G.Tile, r, j) == Some{u} : Maybe<&2, G.Tile>}, +st: Yes(sits(e, t)), +a: Yes(all_sit(r, e)), +c: Yes(G.clear_of(G.shift(r), U.moved(t))), +s: {off(e, t) == off(e, u) : Nat}) -> Empty:
  R.not_both(G.overlap(U.moved(t), U.moved(u)), overlaps(e, t, u, st, sits_at(r, j, e, u, g, a), s), clear_get(r, j, t, u, g, c))

# A tile's place says what it is.
def cls_go(here: Bool, +k: Class, +rest: Class, +want: Class, a: Yes(here) -> {k == want : Class}, b: {rest == want : Class}) -> {seen(here, k, rest) == want : Class}:
  match here:
    case True{}:
      a({==})
    case False{}:
      b

def cls_is(ts: +List<G.Tile>, j: Nat, +e: Eye, +t: G.Tile, +g: {List.get(&2, G.Tile, ts, j) == Some{t} : Maybe<&2, G.Tile>}, +a: Yes(all_sit(ts, e)), +c: Yes(G.apart(G.shift(ts)))) -> {cls(ts, e, off(e, t)) == kind(t) : Class}:
  match ts j:
    case Nil{} j:
      Empty.absurd({Non{} == kind(t) : Class}, M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => S.has_tile(z), None{}, Some{t}, g)))
    case Con{+u, +r} 0n:
      %S.some_tile(u, t, g) : {seen(Nat.is_eq(off(e, u), off(e, _)), kind(u), cls(r, e, off(e, _))) == kind(_) : Class}
      %Equal.sym(Bool, Nat.is_eq(off(e, u), off(e, u)), True{}, A.is_eq_refl(off(e, u))) : {seen(_, kind(u), cls(r, e, off(e, u))) == kind(u) : Class}
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +it, +to, +ls}, +r} 1n++p:
      +u = {G.Tile{k, x, y, rot, it, to, ls} : G.Tile}
      +su = {Bool.and(sits(e, u), Nat.is_lt(off(e, u), 7n)) : Bool}
      +cu = {G.clear_of(G.shift(r), U.moved(u)) : Bool}
      cls_go(Nat.is_eq(off(e, u), off(e, t)), kind(u), cls(r, e, off(e, t)), kind(t),
        z => Empty.absurd({kind(u) == kind(t) : Class}, later_two(e, u, r, p, t, g, R.and_l(sits(e, u), Nat.is_lt(off(e, u), 7n), R.and_l(su, all_sit(r, e), a)), R.and_r(su, all_sit(r, e), a), R.and_l(cu, G.apart(G.shift(r)), c), A.eq_of_is_eq(off(e, u), off(e, t), z))),
        cls_is(r, p, e, t, g, R.and_r(su, all_sit(r, e), a), R.and_r(cu, G.apart(G.shift(r)), c)))

# Two indices with tiles at one place are the same.
def one_place(ts: +List<G.Tile>, i: Nat, j: Nat, +e: Eye, +t: G.Tile, +u: G.Tile, +g: {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, +h: {List.get(&2, G.Tile, ts, j) == Some{u} : Maybe<&2, G.Tile>},
  +a: Yes(all_sit(ts, e)), +c: Yes(G.apart(G.shift(ts))), +s: {off(e, t) == off(e, u) : Nat}) -> {i == j : Nat}:
  match ts i j:
    case Nil{} i j:
      Empty.absurd({i == j : Nat}, M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => S.has_tile(z), None{}, Some{t}, g)))
    case Con{+v, +r} 0n 0n:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +it, +to, +ls}, +r} 0n 1n++q:
      +v = {G.Tile{k, x, y, rot, it, to, ls} : G.Tile}
      +su = {Bool.and(sits(e, v), Nat.is_lt(off(e, v), 7n)) : Bool}
      Empty.absurd({0n == 1n+q : Nat}, later_two(e, v, r, q, u, h, R.and_l(sits(e, v), Nat.is_lt(off(e, v), 7n), R.and_l(su, all_sit(r, e), a)), R.and_r(su, all_sit(r, e), a), R.and_l(G.clear_of(G.shift(r), U.moved(v)), G.apart(G.shift(r)), c),
        (%Equal.sym(G.Tile, v, t, S.some_tile(v, t, g)) : {off(e, _) == off(e, u) : Nat}; s)))
    case Con{G.Tile{+k, +x, +y, +rot, +it, +to, +ls}, +r} 1n++p 0n:
      +v = {G.Tile{k, x, y, rot, it, to, ls} : G.Tile}
      +su = {Bool.and(sits(e, v), Nat.is_lt(off(e, v), 7n)) : Bool}
      Empty.absurd({1n+p == 0n : Nat}, later_two(e, v, r, p, t, g, R.and_l(sits(e, v), Nat.is_lt(off(e, v), 7n), R.and_l(su, all_sit(r, e), a)), R.and_r(su, all_sit(r, e), a), R.and_l(G.clear_of(G.shift(r), U.moved(v)), G.apart(G.shift(r)), c),
        (%Equal.sym(G.Tile, v, u, S.some_tile(v, u, h)) : {off(e, _) == off(e, t) : Nat}; Equal.sym(Nat, off(e, t), off(e, u), s))))
    case Con{G.Tile{+k, +x, +y, +rot, +it, +to, +ls}, +r} 1n++p 1n++q:
      +v = {G.Tile{k, x, y, rot, it, to, ls} : G.Tile}
      A.succ_cong(p, q, one_place(r, p, q, e, t, u, g, h, R.and_r(Bool.and(sits(e, v), Nat.is_lt(off(e, v), 7n)), all_sit(r, e), a), R.and_r(G.clear_of(G.shift(r), U.moved(v)), G.apart(G.shift(r)), c), s))

# The tile at a place that isn't empty.
def Found(+ts: +List<G.Tile>, +e: Eye, +o: Nat, +k: Class) -> Data:
  Sigma<&2, &2, Nat, i => Sigma<&2, &2, G.Tile, t => M.Both({List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, M.Both({off(e, t) == o : Nat}, {kind(t) == k : Class}))>>

def found_next(+u: G.Tile, +r: +List<G.Tile>, +e: Eye, +o: Nat, +k: Class, f: Found(r, e, o, k)) -> Found(u <> r, e, o, k):
  (+i, f1) = f
  (+t, f2) = f1
  (1n+i, (t, f2))

def found_go(here: Bool, +u: G.Tile, +r: +List<G.Tile>, +e: Eye, +o: Nat, +k: Class, w: {Nat.is_eq(off(e, u), o) == here : Bool}, y: {seen(here, kind(u), cls(r, e, o)) == k : Class}, f: {cls(r, e, o) == k : Class} -> Found(r, e, o, k)) -> Found(u <> r, e, o, k):
  match here:
    case True{}:
      (0n, (u, ({==}, (A.eq_of_is_eq(off(e, u), o, w), y))))
    case False{}:
      found_next(u, r, e, o, k, f(y))

def is_non(k: Class) -> Bool:
  match k:
    case Non{}:
      True{}
    case x:
      False{}

def found(ts: +List<G.Tile>, +e: Eye, +o: Nat, +k: Class, +n: Yes(Bool.not(is_non(k))), y: {cls(ts, e, o) == k : Class}) -> Found(ts, e, o, k):
  match ts:
    case Nil{}:
      Empty.absurd(Found(Nil{}, e, o, k), M.clash((%Equal.sym(Class, Non{}, k, y) : Yes(Bool.not(is_non(_))); n)))
    case Con{+u, +r}:
      found_go(Nat.is_eq(off(e, u), o), u, r, e, o, k, {==}, y, z => found(r, e, o, k, n, z))

# ---- Counting over the places ----

# Beside each other.
def nigh(+i: Nat, +j: Nat) -> Bool:
  Bool.or(Nat.is_eq(i, 1n+j), Nat.is_eq(j, 1n+i))

# Fd: machines that a carrying block of ps touches. Fr: machines not beside h.
type Ask is Data:
  Fd{ps: +List<G.Tile>}
  Fr{h: Nat}

def holds(a: Ask, +e: Eye, +t: G.Tile) -> Bool:
  match a:
    case Fd{+ps}:
      V.fed_one(U.moved(t), ps)
    case Fr{+h}:
      Bool.and(V.tile_fac(t), Bool.not(nigh(off(e, t), h)))

def count(ts: +List<G.Tile>, +a: Ask, +e: Eye) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{+t, r}:
      Nat.add(R.bit(holds(a, e, t)), count(r, a, e))

def any(ts: +List<G.Tile>, +a: Ask, +e: Eye, +o: Nat) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{+t, r}:
      Bool.or(Bool.and(Nat.is_eq(off(e, t), o), holds(a, e, t)), any(r, a, e, o))

def below(n: Nat, +ts: +List<G.Tile>, +a: Ask, +e: Eye) -> Nat:
  match n:
    case 0n:
      0n
    case 1n++m:
      Nat.add(R.bit(any(ts, a, e, m)), below(m, ts, a, e))

def bit_or(a: Bool, b: Bool) -> Le(R.bit(b), R.bit(Bool.or(a, b))):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def below_more(n: Nat, +t: G.Tile, +r: +List<G.Tile>, +a: Ask, +e: Eye) -> Le(below(n, r, a, e), below(n, t <> r, a, e)):
  match n:
    case 0n:
      {==}
    case 1n++m:
      A.add_le_add(R.bit(any(r, a, e, m)), R.bit(any(t <> r, a, e, m)), below(m, r, a, e), below(m, t <> r, a, e), bit_or(Bool.and(Nat.is_eq(off(e, t), m), holds(a, e, t)), any(r, a, e, m)), below_more(m, t, r, a, e))

def bit_new(q: Bool, h: Bool, o: Bool, y: Yes(q), n: Yes(Bool.not(o))) -> {Nat.add(R.bit(h), R.bit(o)) == R.bit(Bool.or(Bool.and(q, h), o)) : Nat}:
  match q h o:
    case True{} True{} False{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} h o:
      Empty.absurd({Nat.add(R.bit(h), R.bit(o)) == R.bit(Bool.or(False{}, o)) : Nat}, M.clash(y))
    case True{} h True{}:
      Empty.absurd({Nat.add(R.bit(h), 1n) == R.bit(Bool.or(h, True{})) : Nat}, M.clash(n))

def add_at(q: Bool, +m: Nat, +t: G.Tile, +r: +List<G.Tile>, +a: Ask, +e: Eye, +w: {Nat.is_eq(off(e, t), m) == q : Bool}, +l: Yes(Nat.is_lt(off(e, t), 1n+m)), +n: Yes(Bool.not(any(r, a, e, off(e, t)))),
  f: Yes(Nat.is_lt(off(e, t), m)) -> Le(Nat.add(R.bit(holds(a, e, t)), below(m, r, a, e)), below(m, t <> r, a, e))) -> Le(Nat.add(R.bit(holds(a, e, t)), below(1n+m, r, a, e)), below(1n+m, t <> r, a, e)):
  match q:
    case True{}:
      +em = {A.eq_of_is_eq(off(e, t), m, w) : {off(e, t) == m : Nat}}
      +h = {R.bit(holds(a, e, t)) : Nat}
      +o = {R.bit(any(r, a, e, m)) : Nat}
      %A.add_assoc(h, o, below(m, r, a, e)) : Le(_, below(1n+m, t <> r, a, e))
      A.add_le_add(Nat.add(h, o), R.bit(any(t <> r, a, e, m)), below(m, r, a, e), below(m, t <> r, a, e),
        A.le_of_eq(Nat.add(h, o), R.bit(any(t <> r, a, e, m)), bit_new(Nat.is_eq(off(e, t), m), holds(a, e, t), any(r, a, e, m), w, (%em : Yes(Bool.not(any(r, a, e, _))); n))), below_more(m, t, r, a, e))
    case False{}:
      +h = {R.bit(holds(a, e, t)) : Nat}
      +o = {R.bit(any(r, a, e, m)) : Nat}
      %Equal.sym(Nat, Nat.add(h, Nat.add(o, below(m, r, a, e))), Nat.add(o, Nat.add(h, below(m, r, a, e))), A.add_left_comm(h, o, below(m, r, a, e))) : Le(_, below(1n+m, t <> r, a, e))
      A.add_le_add(o, R.bit(any(t <> r, a, e, m)), Nat.add(h, below(m, r, a, e)), below(m, t <> r, a, e), bit_or(Bool.and(Nat.is_eq(off(e, t), m), holds(a, e, t)), any(r, a, e, m)), f(less(off(e, t), m, l, w)))

def add_one(n: Nat, +t: G.Tile, +r: +List<G.Tile>, +a: Ask, +e: Eye, +l: Yes(Nat.is_lt(off(e, t), n)), +o: Yes(Bool.not(any(r, a, e, off(e, t))))) -> Le(Nat.add(R.bit(holds(a, e, t)), below(n, r, a, e)), below(n, t <> r, a, e)):
  match n:
    case 0n:
      Empty.absurd(Le(Nat.add(R.bit(holds(a, e, t)), 0n), 0n), A.not_lt_zero(off(e, t), l))
    case 1n++m:
      add_at(Nat.is_eq(off(e, t), m), m, t, r, a, e, {==}, l, o, z => add_one(m, t, r, a, e, z, o))

# Nothing of the rest is at t's place.
def none_at(r: +List<G.Tile>, +t: G.Tile, +a: Ask, +e: Eye, +st: Yes(sits(e, t)), +s: Yes(all_sit(r, e)), +c: Yes(G.clear_of(G.shift(r), U.moved(t)))) -> Yes(Bool.not(any(r, a, e, off(e, t)))):
  match r:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +it, +to, +ls}, +q}:
      +u = {G.Tile{k, x, y, rot, it, to, ls} : G.Tile}
      +su = {Bool.and(sits(e, u), Nat.is_lt(off(e, u), 7n)) : Bool}
      +hu = {holds(a, e, u) : Bool}
      +qu = {Nat.is_eq(off(e, u), off(e, t)) : Bool}
      T.not_i(Bool.or(Bool.and(qu, hu), any(q, a, e, off(e, t))), z => T.either(Bool.and(qu, hu), any(q, a, e, off(e, t)), Empty, z,
        +z1 => later_two(e, t, u <> q, 0n, u, {==}, st, s, c, Equal.sym(Nat, off(e, u), off(e, t), A.eq_of_is_eq(off(e, u), off(e, t), R.and_l(qu, hu, z1)))),
        z2 => R.not_both(any(q, a, e, off(e, t)), z2, none_at(q, t, a, e, st, R.and_r(su, all_sit(q, e), s), R.and_r(Bool.not(G.overlap(U.moved(t), U.moved(u))), G.clear_of(G.shift(q), U.moved(t)), c)))))

def zeros(n: Nat, +a: Ask, +e: Eye) -> Le(0n, below(n, Nil{}, a, e)):
  A.zero_le(below(n, Nil{}, a, e))

law count_places:
  for ts: +List<G.Tile>
  for +a: Ask
  for +e: Eye
  for +s: Yes(all_sit(ts, e))
  for +c: Yes(G.apart(G.shift(ts)))
  Le(count(ts, a, e), below(7n, ts, a, e))

def count_places(ts, a, e, s, c):
  match ts:
    case Nil{}:
      zeros(7n, a, e)
    case Con{G.Tile{+k, +x, +y, +rot, +it, +to, +ls}, +r}:
      +t = {G.Tile{k, x, y, rot, it, to, ls} : G.Tile}
      +st = {Bool.and(sits(e, t), Nat.is_lt(off(e, t), 7n)) : Bool}
      +s1 = {R.and_l(st, all_sit(r, e), s) : Yes(st)}
      +s2 = {R.and_r(st, all_sit(r, e), s) : Yes(all_sit(r, e))}
      +h = {R.bit(holds(a, e, t)) : Nat}
      A.le_trans(Nat.add(h, count(r, a, e)), Nat.add(h, below(7n, r, a, e)), below(7n, t <> r, a, e),
        A.add_le_add_l(h, count(r, a, e), below(7n, r, a, e), count_places(r, a, e, s2, R.and_r(G.clear_of(G.shift(r), U.moved(t)), G.apart(G.shift(r)), c))),
        add_one(7n, t, r, a, e, R.and_r(sits(e, t), Nat.is_lt(off(e, t), 7n), s1), none_at(r, t, a, e, R.and_l(sits(e, t), Nat.is_lt(off(e, t), 7n), s1), s2, R.and_l(G.clear_of(G.shift(r), U.moved(t)), G.apart(G.shift(r)), c))))

# The tile for which it holds.
def Holds(+ts: +List<G.Tile>, +a: Ask, +e: Eye, +o: Nat) -> Data:
  Sigma<&2, &2, Nat, i => Sigma<&2, &2, G.Tile, t => M.Both({List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, M.Both({off(e, t) == o : Nat}, Yes(holds(a, e, t))))>>

def holds_next(+u: G.Tile, +r: +List<G.Tile>, +a: Ask, +e: Eye, +o: Nat, f: Holds(r, a, e, o)) -> Holds(u <> r, a, e, o):
  (+i, f1) = f
  (+t, f2) = f1
  (1n+i, (t, f2))

def any_back(ts: +List<G.Tile>, +a: Ask, +e: Eye, +o: Nat, y: Yes(any(ts, a, e, o))) -> Holds(ts, a, e, o):
  match ts:
    case Nil{}:
      Empty.absurd(Holds(Nil{}, a, e, o), M.clash(y))
    case Con{+u, +r}:
      +q = {Nat.is_eq(off(e, u), o) : Bool}
      T.either(Bool.and(q, holds(a, e, u)), any(r, a, e, o), Holds(u <> r, a, e, o), y,
        +z => (0n, (u, ({==}, (A.eq_of_is_eq(off(e, u), o, R.and_l(q, holds(a, e, u), z)), R.and_r(q, holds(a, e, u), z))))),
        z => holds_next(u, r, a, e, o, any_back(r, a, e, o, z)))

# ---- Touching ----

def beside_far(l: Bool, +i: Nat, +j: Nat) -> {U.way(x_at(cell_at(l, i)), y_at(cell_at(l, i)), 1n, x_at(cell_at(l, j)), y_at(cell_at(l, j)), 1n) == M.toward(Bool.and(l, Nat.is_eq(j, 1n+i)), Bool.and(Bool.not(l), Nat.is_eq(j, 1n+i)), Bool.and(l, Nat.is_eq(1n+j, i)), Bool.and(Bool.not(l), Nat.is_eq(1n+j, i))) : Maybe<&2, Game.Rot>}:
  match l:
    case True{}:
      %Equal.sym(Nat, Nat.add(i, 1n), 1n+i, more(i)) : {M.toward(Nat.is_eq(j, _), Bool.and(Bool.and(Nat.is_lt(i, Nat.add(j, 1n)), Nat.is_lt(j, _)), False{}), Nat.is_eq(Nat.add(j, 1n), i), Bool.and(Bool.and(Nat.is_lt(i, Nat.add(j, 1n)), Nat.is_lt(j, _)), False{})) == M.toward(Nat.is_eq(j, 1n+i), False{}, Nat.is_eq(1n+j, i), False{}) : Maybe<&2, Game.Rot>}
      %Equal.sym(Nat, Nat.add(j, 1n), 1n+j, more(j)) : {M.toward(Nat.is_eq(j, 1n+i), Bool.and(Bool.and(Nat.is_lt(i, _), Nat.is_lt(j, 1n+i)), False{}), Nat.is_eq(_, i), Bool.and(Bool.and(Nat.is_lt(i, _), Nat.is_lt(j, 1n+i)), False{})) == M.toward(Nat.is_eq(j, 1n+i), False{}, Nat.is_eq(1n+j, i), False{}) : Maybe<&2, Game.Rot>}
      %Equal.sym(Bool, Bool.and(Bool.and(Nat.is_lt(i, 1n+j), Nat.is_lt(j, 1n+i)), False{}), False{}, and_no(Bool.and(Nat.is_lt(i, 1n+j), Nat.is_lt(j, 1n+i)))) : {M.toward(Nat.is_eq(j, 1n+i), _, Nat.is_eq(1n+j, i), _) == M.toward(Nat.is_eq(j, 1n+i), False{}, Nat.is_eq(1n+j, i), False{}) : Maybe<&2, Game.Rot>}
      {==}
    case False{}:
      %Equal.sym(Nat, Nat.add(i, 1n), 1n+i, more(i)) : {M.toward(Bool.and(Bool.and(Nat.is_lt(i, Nat.add(j, 1n)), Nat.is_lt(j, _)), False{}), Nat.is_eq(j, _), Bool.and(Bool.and(Nat.is_lt(i, Nat.add(j, 1n)), Nat.is_lt(j, _)), False{}), Nat.is_eq(Nat.add(j, 1n), i)) == M.toward(False{}, Nat.is_eq(j, 1n+i), False{}, Nat.is_eq(1n+j, i)) : Maybe<&2, Game.Rot>}
      %Equal.sym(Nat, Nat.add(j, 1n), 1n+j, more(j)) : {M.toward(Bool.and(Bool.and(Nat.is_lt(i, _), Nat.is_lt(j, 1n+i)), False{}), Nat.is_eq(j, 1n+i), Bool.and(Bool.and(Nat.is_lt(i, _), Nat.is_lt(j, 1n+i)), False{}), Nat.is_eq(_, i)) == M.toward(False{}, Nat.is_eq(j, 1n+i), False{}, Nat.is_eq(1n+j, i)) : Maybe<&2, Game.Rot>}
      %Equal.sym(Bool, Bool.and(Bool.and(Nat.is_lt(i, 1n+j), Nat.is_lt(j, 1n+i)), False{}), False{}, and_no(Bool.and(Nat.is_lt(i, 1n+j), Nat.is_lt(j, 1n+i)))) : {M.toward(_, Nat.is_eq(j, 1n+i), _, Nat.is_eq(1n+j, i)) == M.toward(False{}, Nat.is_eq(j, 1n+i), False{}, Nat.is_eq(1n+j, i)) : Maybe<&2, Game.Rot>}
      {==}

def no_side(l: Bool, a: Bool, b: Bool, y: Yes(B.is_side(M.toward(Bool.and(l, a), Bool.and(Bool.not(l), a), Bool.and(l, b), Bool.and(Bool.not(l), b))))) -> Yes(Bool.or(b, a)):
  match l a b:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      Empty.absurd(Yes(False{}), M.clash(y))

# From the corner of the box.
def way_in(b: B.Bounds, t: G.Tile, u: G.Tile, +y: Yes(U.in_box(b, t)), +z: Yes(U.in_box(b, u))) -> {G.touching(U.moved(t), U.moved(u)) == U.way(x_at(U.corner(b, t)), y_at(U.corner(b, t)), U.tile_side(t), x_at(U.corner(b, u)), y_at(U.corner(b, u)), U.tile_side(u)) : Maybe<&2, Game.Rot>}:
  match b t u:
    case B.Bounds{+x0, +y0, +x1, +y1} G.Tile{+k, +x, +w, rot, item, to, links} G.Tile{+h, +p, +q, rot2, item2, to2, links2}:
      +a1 = {Nat.is_le(x0, x) : Bool}
      +a2 = {Nat.is_le(Nat.add(x, G.size(k)), x1) : Bool}
      +a3 = {Nat.is_le(y0, w) : Bool}
      +a4 = {Nat.is_le(Nat.add(w, G.size(k)), y1) : Bool}
      +b1 = {Nat.is_le(x0, p) : Bool}
      +b2 = {Nat.is_le(Nat.add(p, G.size(h)), x1) : Bool}
      +b3 = {Nat.is_le(y0, q) : Bool}
      +b4 = {Nat.is_le(Nat.add(q, G.size(h)), y1) : Bool}
      U.way_shift(4n+x0, 4n+y0, 4n+x, 4n+w, G.size(k), 4n+p, 4n+q, G.size(h), R.and_l(a1, a2, R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), y)), R.and_l(a3, a4, R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), y)),
        R.and_l(b1, b2, R.and_l(Bool.and(b1, b2), Bool.and(b3, b4), z)), R.and_l(b3, b4, R.and_r(Bool.and(b1, b2), Bool.and(b3, b4), z)))

def corner_at(e: Eye, +t: G.Tile, +y: Yes(sits(e, t))) -> {U.corner(box_of(e), t) == cell_at(lie(e), off(e, t)) : T.Cell}:
  match e:
    case Eye{+l, +b}:
      +c = {U.corner(b, t) : T.Cell}
      T.same_eq(c, cell_at(l, along(l, c)), R.and_l(T.same(c, cell_at(l, along(l, c))), Bool.and(Nat.is_eq(U.tile_side(t), 1n), U.in_box(b, t)), y))

def turned(+i: Nat, +j: Nat, y: Yes(Bool.or(Nat.is_eq(1n+j, i), Nat.is_eq(j, 1n+i)))) -> Yes(Bool.or(Nat.is_eq(i, 1n+j), Nat.is_eq(j, 1n+i))):
  +a = {Nat.is_eq(i, 1n+j) : Bool}
  +b = {Nat.is_eq(j, 1n+i) : Bool}
  T.either(Nat.is_eq(1n+j, i), b, Yes(Bool.or(a, b)), y, z => T.or_l(a, b, eq_turn(1n+j, i, z)), z => T.or_r(a, b, z))

# TILES THAT TOUCH ARE AT PLACES BESIDE EACH OTHER.
law touch_nigh:
  for +e: Eye
  for +t: G.Tile
  for +u: G.Tile
  for +y: Yes(sits(e, t))
  for +z: Yes(sits(e, u))
  for h: Yes(B.is_side(G.touching(U.moved(t), U.moved(u))))
  Yes(nigh(off(e, t), off(e, u)))

def touch_nigh(e, t, u, y, z, h):
  +b = {box_of(e) : B.Bounds}
  +i = {off(e, t) : Nat}
  +j = {off(e, u) : Nat}
  +l = {lie(e) : Bool}
  +g1 = {(%way_in(b, t, u, boxed(e, t, y), boxed(e, u, z)) : Yes(B.is_side(_)); h) : Yes(B.is_side(U.way(x_at(U.corner(b, t)), y_at(U.corner(b, t)), U.tile_side(t), x_at(U.corner(b, u)), y_at(U.corner(b, u)), U.tile_side(u))))}
  +g2 = {(%corner_at(e, t, y) : Yes(B.is_side(U.way(x_at(_), y_at(_), U.tile_side(t), x_at(U.corner(b, u)), y_at(U.corner(b, u)), U.tile_side(u)))); g1) : Yes(B.is_side(U.way(x_at(cell_at(l, i)), y_at(cell_at(l, i)), U.tile_side(t), x_at(U.corner(b, u)), y_at(U.corner(b, u)), U.tile_side(u))))}
  +g3 = {(%corner_at(e, u, z) : Yes(B.is_side(U.way(x_at(cell_at(l, i)), y_at(cell_at(l, i)), U.tile_side(t), x_at(_), y_at(_), U.tile_side(u)))); g2) : Yes(B.is_side(U.way(x_at(cell_at(l, i)), y_at(cell_at(l, i)), U.tile_side(t), x_at(cell_at(l, j)), y_at(cell_at(l, j)), U.tile_side(u))))}
  +g4 = {(%sized(e, t, y) : Yes(B.is_side(U.way(x_at(cell_at(l, i)), y_at(cell_at(l, i)), _, x_at(cell_at(l, j)), y_at(cell_at(l, j)), U.tile_side(u)))); g3) : Yes(B.is_side(U.way(x_at(cell_at(l, i)), y_at(cell_at(l, i)), 1n, x_at(cell_at(l, j)), y_at(cell_at(l, j)), U.tile_side(u))))}
  +g5 = {(%sized(e, u, z) : Yes(B.is_side(U.way(x_at(cell_at(l, i)), y_at(cell_at(l, i)), 1n, x_at(cell_at(l, j)), y_at(cell_at(l, j)), _))); g4) : Yes(B.is_side(U.way(x_at(cell_at(l, i)), y_at(cell_at(l, i)), 1n, x_at(cell_at(l, j)), y_at(cell_at(l, j)), 1n)))}
  turned(i, j, no_side(l, Nat.is_eq(j, 1n+i), Nat.is_eq(1n+j, i), (%beside_far(l, i, j) : Yes(B.is_side(_)); g5)))

def far_misses(+e: Eye, +t: G.Tile, +u: G.Tile, +y: Yes(sits(e, t)), +z: Yes(sits(e, u)), +n: Yes(Bool.not(nigh(off(e, t), off(e, u))))) -> Yes(V.misses(U.moved(t), U.moved(u))):
  T.not_i(B.is_side(G.touching(U.moved(t), U.moved(u))), h => R.not_both(nigh(off(e, t), off(e, u)), touch_nigh(e, t, u, y, z, h), n))
