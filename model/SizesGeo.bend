import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S
import ./SizesFlood.bend as Fl
import ./SizesKind.bend as K
import ./SizesScan.bend as Sc

# Where two blocks touch, two of their cells touch, on the same side. Checked for every pair of cells of a small box.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# The cells of a block of side n with its lower left cell at c.
def block(+n: Nat, c: S.Cell) -> +List<S.Cell>:
  match n c:
    case 0n c:
      Nil{}
    case 1n c:
      [c]
    case 2n S.Cell{+i, +j}:
      [S.Cell{i, j}, S.Cell{1n+i, j}, S.Cell{i, 1n+j}, S.Cell{1n+i, 1n+j}]
    case 3n+m S.Cell{+i, +j}:
      [S.Cell{i, j}, S.Cell{1n+i, j}, S.Cell{2n+i, j}, S.Cell{i, 1n+j}, S.Cell{1n+i, 1n+j}, S.Cell{2n+i, 1n+j}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}, S.Cell{2n+i, 2n+j}]

def on(m: Maybe<&2, Game.Rot>, +d: Game.Rot) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{e}:
      P.same_rot(e, d)

def some_side(m: Maybe<&2, Game.Rot>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{e}:
      True{}

# u touches v on side d, as the block at a touches v and u the block at c.
def fits(+a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot, +u: S.Cell, +v: S.Cell) -> Bool:
  on(K.touch(u, 1n, v, 1n), d) && (on(K.touch(a, n, v, 1n), d) && on(K.touch(u, 1n, c, m), d))

def some_v(vs: +List<S.Cell>, +a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot, +u: S.Cell) -> Bool:
  match vs:
    case Nil{}:
      False{}
    case Con{+v, r}:
      fits(a, n, c, m, d, u, v) || some_v(r, a, n, c, m, d, u)

def some_u(us: +List<S.Cell>, +vs: +List<S.Cell>, +a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot) -> Bool:
  match us:
    case Nil{}:
      False{}
    case Con{+u, r}:
      some_v(vs, a, n, c, m, d, u) || some_u(r, vs, a, n, c, m, d)

def pair(e: Maybe<&2, Game.Rot>, +a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat) -> Bool:
  match e:
    case None{}:
      True{}
    case Some{+d}:
      some_u(block(n, a), block(m, c), a, n, c, m, d)

def pairs_c(cs: +List<S.Cell>, +a: S.Cell, +n: Nat, +m: Nat) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, r}:
      pair(K.touch(a, n, c, m), a, n, c, m) && pairs_c(r, a, n, m)

def pairs(as: +List<S.Cell>, +cs: +List<S.Cell>, +n: Nat, +m: Nat) -> Bool:
  match as:
    case Nil{}:
      True{}
    case Con{+a, r}:
      pairs_c(cs, a, n, m) && pairs(r, cs, n, m)

# From u to v in a block of side 2: at once, or over a third cell.
def near(+u: S.Cell, +v: S.Cell) -> Bool:
  some_side(K.touch(u, 1n, v, 1n))

def over(xs: +List<S.Cell>, +u: S.Cell, +v: S.Cell) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{+x, r}:
      (near(u, x) && near(x, v)) || over(r, u, v)

def joined(vs: +List<S.Cell>, +bs: +List<S.Cell>, +u: S.Cell) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      (S.same(u, v) || (near(u, v) || over(bs, u, v))) && joined(r, bs, u)

def joined_all(us: +List<S.Cell>, +bs: +List<S.Cell>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case Con{+u, r}:
      joined(bs, bs, u) && joined_all(r, bs)

def solid(cs: +List<S.Cell>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, r}:
      joined_all(block(2n, c), block(2n, c)) && solid(r)

def geo(+w: Nat, +h: Nat) -> Bool:
  +cs = S.cells(w, h)
  (pairs(cs, cs, 1n, 1n) && pairs(cs, cs, 1n, 2n)) && ((pairs(cs, cs, 2n, 1n) && pairs(cs, cs, 2n, 2n)) && solid(cs))

# No room for a block of side 3 on the free cells.
def no_three(cs: +List<S.Cell>, +fs: +List<S.Cell>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, r}:
      Bool.not(K.every_in(block(3n, c), fs)) && no_three(r, fs)

# ---- Reading them ----

def pairs_c_get(cs: +List<S.Cell>, +a: S.Cell, +n: Nat, +m: Nat, +c: S.Cell, +y: Yes(pairs_c(cs, a, n, m)), h: Yes(S.has(cs, c))) -> Yes(pair(K.touch(a, n, c, m), a, n, c, m)):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(pair(K.touch(a, n, c, m), a, n, c, m)), A.false_true(h))
    case Con{+b, +r}:
      +l = {pair(K.touch(a, n, b, m), a, n, b, m) : Bool}
      S.either(S.same(b, c), S.has(r, c), Yes(pair(K.touch(a, n, c, m), a, n, c, m)), h, z => (%S.same_eq(b, c, z) : Yes(pair(K.touch(a, n, _, m), a, n, _, m)) Pl.and_l(l, pairs_c(r, a, n, m), y)),
        z => pairs_c_get(r, a, n, m, c, Pl.and_r(l, pairs_c(r, a, n, m), y), z))

def pairs_get(as: +List<S.Cell>, +cs: +List<S.Cell>, +n: Nat, +m: Nat, +a: S.Cell, +c: S.Cell, +y: Yes(pairs(as, cs, n, m)), h: Yes(S.has(as, a)), +g: Yes(S.has(cs, c))) -> Yes(pair(K.touch(a, n, c, m), a, n, c, m)):
  match as:
    case Nil{}:
      Empty.absurd(Yes(pair(K.touch(a, n, c, m), a, n, c, m)), A.false_true(h))
    case Con{+b, +r}:
      S.either(S.same(b, a), S.has(r, a), Yes(pair(K.touch(a, n, c, m), a, n, c, m)), h, z => pairs_c_get(cs, a, n, m, c, (%S.same_eq(b, a, z) : Yes(pairs_c(cs, _, n, m)) Pl.and_l(pairs_c(cs, b, n, m), pairs(r, cs, n, m), y)), g),
        z => pairs_get(r, cs, n, m, a, c, Pl.and_r(pairs_c(cs, b, n, m), pairs(r, cs, n, m), y), z, g))

def Meet(-us: +List<S.Cell>, -vs: +List<S.Cell>, -a: S.Cell, -n: Nat, -c: S.Cell, -m: Nat, -d: Game.Rot) -> Type:
  &u:S.Cell -> &v:S.Cell -> Yes(S.has(us, u)) & (Yes(S.has(vs, v)) & Yes(fits(a, n, c, m, d, u, v)))

def Meet_v(-vs: +List<S.Cell>, -a: S.Cell, -n: Nat, -c: S.Cell, -m: Nat, -d: Game.Rot, -u: S.Cell) -> Type:
  &v:S.Cell -> Yes(S.has(vs, v)) & Yes(fits(a, n, c, m, d, u, v))

def more_v(+b: S.Cell, +r: +List<S.Cell>, -a: S.Cell, -n: Nat, -c: S.Cell, -m: Nat, -d: Game.Rot, -u: S.Cell, h: Meet_v(r, a, n, c, m, d, u)) -> Meet_v(b <> r, a, n, c, m, d, u):
  (+v, x) = h
  (y, z) = x
  (v, (PF.or_r(S.same(b, v), S.has(r, v), y), z))

def here_u(+u: S.Cell, +r: +List<S.Cell>, -vs: +List<S.Cell>, -a: S.Cell, -n: Nat, -c: S.Cell, -m: Nat, -d: Game.Rot, h: Meet_v(vs, a, n, c, m, d, u)) -> Meet(u <> r, vs, a, n, c, m, d):
  (+v, x) = h
  (y, z) = x
  (u, (v, (PF.or_l(S.same(u, u), S.has(r, u), Fl.same_self(u)), (y, z))))

def more_u(+b: S.Cell, +r: +List<S.Cell>, -vs: +List<S.Cell>, -a: S.Cell, -n: Nat, -c: S.Cell, -m: Nat, -d: Game.Rot, h: Meet(r, vs, a, n, c, m, d)) -> Meet(b <> r, vs, a, n, c, m, d):
  (+u, h1) = h
  (+v, x) = h1
  (y, z) = x
  (u, (v, (PF.or_r(S.same(b, u), S.has(r, u), y), z)))

def meet_v(vs: +List<S.Cell>, +a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot, +u: S.Cell, h: Yes(some_v(vs, a, n, c, m, d, u))) -> Meet_v(vs, a, n, c, m, d, u):
  match vs:
    case Nil{}:
      Empty.absurd(Meet_v(Nil{}, a, n, c, m, d, u), A.false_true(h))
    case Con{+v, +r}:
      S.either(fits(a, n, c, m, d, u, v), some_v(r, a, n, c, m, d, u), Meet_v(v <> r, a, n, c, m, d, u), h, z => (v, (PF.or_l(S.same(v, v), S.has(r, v), Fl.same_self(v)), z)), z => more_v(v, r, a, n, c, m, d, u, meet_v(r, a, n, c, m, d, u, z)))

def meet_u(us: +List<S.Cell>, +vs: +List<S.Cell>, +a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot, h: Yes(some_u(us, vs, a, n, c, m, d))) -> Meet(us, vs, a, n, c, m, d):
  match us:
    case Nil{}:
      Empty.absurd(Meet(Nil{}, vs, a, n, c, m, d), A.false_true(h))
    case Con{+u, +r}:
      S.either(some_v(vs, a, n, c, m, d, u), some_u(r, vs, a, n, c, m, d), Meet(u <> r, vs, a, n, c, m, d), h, z => here_u(u, r, vs, a, n, c, m, d, meet_v(vs, a, n, c, m, d, u, z)), z => more_u(u, r, vs, a, n, c, m, d, meet_u(r, vs, a, n, c, m, d, z)))

def meet_of(e: Maybe<&2, Game.Rot>, +a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot, q: {e == Some{d} : Maybe<&2, Game.Rot>}, h: Yes(pair(e, a, n, c, m))) -> Meet(block(n, a), block(m, c), a, n, c, m, d):
  meet_u(block(n, a), block(m, c), a, n, c, m, d, (%q : Yes(pair(_, a, n, c, m)) h))

def on_is(m: Maybe<&2, Game.Rot>, +d: Game.Rot, h: Yes(on(m, d))) -> {Some{d} == m : Maybe<&2, Game.Rot>}:
  match m:
    case None{}:
      Empty.absurd({Some{d} == None{} : Maybe<&2, Game.Rot>}, A.false_true(h))
    case Some{+e}:
      Equal.sym(Maybe<&2, Game.Rot>, Some{e}, Some{d}, Equal.cong(Game.Rot, Maybe<&2, Game.Rot>, z => Some{z}, e, d, Sc.rot_is(e, d, h)))

def joined_get(vs: +List<S.Cell>, +bs: +List<S.Cell>, +u: S.Cell, +v: S.Cell, +y: Yes(joined(vs, bs, u)), h: Yes(S.has(vs, v))) -> Yes(S.same(u, v) || (near(u, v) || over(bs, u, v))):
  match vs:
    case Nil{}:
      Empty.absurd(Yes(S.same(u, v) || (near(u, v) || over(bs, u, v))), A.false_true(h))
    case Con{+b, +r}:
      +l = {S.same(u, b) || (near(u, b) || over(bs, u, b)) : Bool}
      S.either(S.same(b, v), S.has(r, v), Yes(S.same(u, v) || (near(u, v) || over(bs, u, v))), h, z => (%S.same_eq(b, v, z) : Yes(S.same(u, _) || (near(u, _) || over(bs, u, _))) Pl.and_l(l, joined(r, bs, u), y)), z => joined_get(r, bs, u, v, Pl.and_r(l, joined(r, bs, u), y), z))

def joined_all_get(us: +List<S.Cell>, +bs: +List<S.Cell>, +u: S.Cell, +y: Yes(joined_all(us, bs)), h: Yes(S.has(us, u))) -> Yes(joined(bs, bs, u)):
  match us:
    case Nil{}:
      Empty.absurd(Yes(joined(bs, bs, u)), A.false_true(h))
    case Con{+b, +r}:
      S.either(S.same(b, u), S.has(r, u), Yes(joined(bs, bs, u)), h, z => (%S.same_eq(b, u, z) : Yes(joined(bs, bs, _)) Pl.and_l(joined(bs, bs, b), joined_all(r, bs), y)), z => joined_all_get(r, bs, u, Pl.and_r(joined(bs, bs, b), joined_all(r, bs), y), z))

def solid_get(cs: +List<S.Cell>, +c: S.Cell, +y: Yes(solid(cs)), h: Yes(S.has(cs, c))) -> Yes(joined_all(block(2n, c), block(2n, c))):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(joined_all(block(2n, c), block(2n, c))), A.false_true(h))
    case Con{+b, +r}:
      +l = {joined_all(block(2n, b), block(2n, b)) : Bool}
      S.either(S.same(b, c), S.has(r, c), Yes(joined_all(block(2n, c), block(2n, c))), h, z => (%S.same_eq(b, c, z) : Yes(joined_all(block(2n, _), block(2n, _))) Pl.and_l(l, solid(r), y)), z => solid_get(r, c, Pl.and_r(l, solid(r), y), z))

def three_get(cs: +List<S.Cell>, +fs: +List<S.Cell>, +c: S.Cell, +y: Yes(no_three(cs, fs)), h: Yes(S.has(cs, c))) -> Yes(Bool.not(K.every_in(block(3n, c), fs))):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(Bool.not(K.every_in(block(3n, c), fs))), A.false_true(h))
    case Con{+b, +r}:
      +l = {Bool.not(K.every_in(block(3n, b), fs)) : Bool}
      S.either(S.same(b, c), S.has(r, c), Yes(Bool.not(K.every_in(block(3n, c), fs))), h, z => (%S.same_eq(b, c, z) : Yes(Bool.not(K.every_in(block(3n, _), fs))) Pl.and_l(l, no_three(r, fs), y)), z => three_get(r, fs, c, Pl.and_r(l, no_three(r, fs), y), z))
