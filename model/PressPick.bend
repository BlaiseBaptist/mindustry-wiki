import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PressRank.bend as Ra
import ./Timing.bend as T

# An unloader that touches a sorter S and the presses B and C, with b and c coal: S or an
# empty press takes, the fuller press gives. With graphite S takes and a press that has some
# gives. Written by explore/graphite/proof/pick.py and pre.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}


def sorter(+to: Nat, +dir: Game.Rot, +used: Nat) -> B.Stat:
  B.Stat{to, dir, used, 0n, False{}, True{}}

# A press with b coal: 30 is full, so one coal counts 3.
def holds(+to: Nat, +dir: Game.Rot, +used: Nat, +b: Nat) -> B.Stat:
  B.Stat{to, dir, used, Nat.mul(3n, b), Bool.not(Nat.is_eq(b, 0n)), Nat.is_lt(b, 10n)}

# A press with b graphite: it never takes any.
def made(+to: Nat, +dir: Game.Rot, +used: Nat, +b: Nat) -> B.Stat:
  B.Stat{to, dir, used, Nat.mul(3n, b), Bool.not(Nat.is_eq(b, 0n)), False{}}

def Below(p: B.Stat, q: B.Stat) -> Data:
  M.Both({G.before(30n, p, q) == True{} : Bool}, {G.before(30n, q, p) == False{} : Bool})

def swap(-P: Data, -Q: Data, h: M.Both(P, Q)) -> M.Both(Q, P):
  (a, b) = h
  (b, a)

def under_1(c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, 1n)) -> Below(holds(y, yd, uy, c), holds(x, xd, ux, 1n)):
  match c:
    case 0n:
      ({==}, {==})
    case 1n+k:
      Empty.absurd(Below(holds(y, yd, uy, 1n+k), holds(x, xd, ux, 1n)), M.clash(h))

def under_2(c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, 2n)) -> Below(holds(y, yd, uy, c), holds(x, xd, ux, 2n)):
  match c:
    case 0n:
      ({==}, {==})
    case 1n:
      ({==}, {==})
    case 2n+k:
      Empty.absurd(Below(holds(y, yd, uy, 2n+k), holds(x, xd, ux, 2n)), M.clash(h))

def under_3(c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, 3n)) -> Below(holds(y, yd, uy, c), holds(x, xd, ux, 3n)):
  match c:
    case 0n:
      ({==}, {==})
    case 1n:
      ({==}, {==})
    case 2n:
      ({==}, {==})
    case 3n+k:
      Empty.absurd(Below(holds(y, yd, uy, 3n+k), holds(x, xd, ux, 3n)), M.clash(h))

def under_4(c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, 4n)) -> Below(holds(y, yd, uy, c), holds(x, xd, ux, 4n)):
  match c:
    case 0n:
      ({==}, {==})
    case 1n:
      ({==}, {==})
    case 2n:
      ({==}, {==})
    case 3n:
      ({==}, {==})
    case 4n+k:
      Empty.absurd(Below(holds(y, yd, uy, 4n+k), holds(x, xd, ux, 4n)), M.clash(h))

def under_5(c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, 5n)) -> Below(holds(y, yd, uy, c), holds(x, xd, ux, 5n)):
  match c:
    case 0n:
      ({==}, {==})
    case 1n:
      ({==}, {==})
    case 2n:
      ({==}, {==})
    case 3n:
      ({==}, {==})
    case 4n:
      ({==}, {==})
    case 5n+k:
      Empty.absurd(Below(holds(y, yd, uy, 5n+k), holds(x, xd, ux, 5n)), M.clash(h))

def under_6(c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, 6n)) -> Below(holds(y, yd, uy, c), holds(x, xd, ux, 6n)):
  match c:
    case 0n:
      ({==}, {==})
    case 1n:
      ({==}, {==})
    case 2n:
      ({==}, {==})
    case 3n:
      ({==}, {==})
    case 4n:
      ({==}, {==})
    case 5n:
      ({==}, {==})
    case 6n+k:
      Empty.absurd(Below(holds(y, yd, uy, 6n+k), holds(x, xd, ux, 6n)), M.clash(h))

def under_7(c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, 7n)) -> Below(holds(y, yd, uy, c), holds(x, xd, ux, 7n)):
  match c:
    case 0n:
      ({==}, {==})
    case 1n:
      ({==}, {==})
    case 2n:
      ({==}, {==})
    case 3n:
      ({==}, {==})
    case 4n:
      ({==}, {==})
    case 5n:
      ({==}, {==})
    case 6n:
      ({==}, {==})
    case 7n+k:
      Empty.absurd(Below(holds(y, yd, uy, 7n+k), holds(x, xd, ux, 7n)), M.clash(h))

def under_8(c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, 8n)) -> Below(holds(y, yd, uy, c), holds(x, xd, ux, 8n)):
  match c:
    case 0n:
      ({==}, {==})
    case 1n:
      ({==}, {==})
    case 2n:
      ({==}, {==})
    case 3n:
      ({==}, {==})
    case 4n:
      ({==}, {==})
    case 5n:
      ({==}, {==})
    case 6n:
      ({==}, {==})
    case 7n:
      ({==}, {==})
    case 8n+k:
      Empty.absurd(Below(holds(y, yd, uy, 8n+k), holds(x, xd, ux, 8n)), M.clash(h))

def under_9(c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, 9n)) -> Below(holds(y, yd, uy, c), holds(x, xd, ux, 9n)):
  match c:
    case 0n:
      ({==}, {==})
    case 1n:
      ({==}, {==})
    case 2n:
      ({==}, {==})
    case 3n:
      ({==}, {==})
    case 4n:
      ({==}, {==})
    case 5n:
      ({==}, {==})
    case 6n:
      ({==}, {==})
    case 7n:
      ({==}, {==})
    case 8n:
      ({==}, {==})
    case 9n+k:
      Empty.absurd(Below(holds(y, yd, uy, 9n+k), holds(x, xd, ux, 9n)), M.clash(h))

def under_10(c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, 10n)) -> Below(holds(y, yd, uy, c), holds(x, xd, ux, 10n)):
  match c:
    case 0n:
      ({==}, {==})
    case 1n:
      ({==}, {==})
    case 2n:
      ({==}, {==})
    case 3n:
      ({==}, {==})
    case 4n:
      ({==}, {==})
    case 5n:
      ({==}, {==})
    case 6n:
      ({==}, {==})
    case 7n:
      ({==}, {==})
    case 8n:
      ({==}, {==})
    case 9n:
      ({==}, {==})
    case 10n+k:
      Empty.absurd(Below(holds(y, yd, uy, 10n+k), holds(x, xd, ux, 10n)), M.clash(h))

def sorter_low(b: Nat, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +h: T.Le(1n, b), +top: T.Le(b, 10n)) -> Below(sorter(s, sd, us), holds(x, xd, ux, b)):
  match b:
    case 0n:
      Empty.absurd(Below(sorter(s, sd, us), holds(x, xd, ux, 0n)), M.clash(h))
    case 1n:
      ({==}, {==})
    case 2n:
      ({==}, {==})
    case 3n:
      ({==}, {==})
    case 4n:
      ({==}, {==})
    case 5n:
      ({==}, {==})
    case 6n:
      ({==}, {==})
    case 7n:
      ({==}, {==})
    case 8n:
      ({==}, {==})
    case 9n:
      ({==}, {==})
    case 10n:
      ({==}, {==})
    case 11n+k:
      Empty.absurd(Below(sorter(s, sd, us), holds(x, xd, ux, 11n+k)), M.clash(top))

def sorter_first(b: Nat, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat) -> Below(sorter(s, sd, us), made(x, xd, ux, b)):
  match b:
    case 0n:
      ({==}, {==})
    case 1n+k:
      ({==}, {==})

def under_at(b: Nat, +c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, b), +top: T.Le(b, 10n)) -> Below(holds(y, yd, uy, c), holds(x, xd, ux, b)):
  match b:
    case 0n:
      Empty.absurd(Below(holds(y, yd, uy, c), holds(x, xd, ux, 0n)), M.clash(h))
    case 1n:
      under_1(c, x, xd, ux, y, yd, uy, h)
    case 2n:
      under_2(c, x, xd, ux, y, yd, uy, h)
    case 3n:
      under_3(c, x, xd, ux, y, yd, uy, h)
    case 4n:
      under_4(c, x, xd, ux, y, yd, uy, h)
    case 5n:
      under_5(c, x, xd, ux, y, yd, uy, h)
    case 6n:
      under_6(c, x, xd, ux, y, yd, uy, h)
    case 7n:
      under_7(c, x, xd, ux, y, yd, uy, h)
    case 8n:
      under_8(c, x, xd, ux, y, yd, uy, h)
    case 9n:
      under_9(c, x, xd, ux, y, yd, uy, h)
    case 10n:
      under_10(c, x, xd, ux, y, yd, uy, h)
    case 11n+k:
      Empty.absurd(Below(holds(y, yd, uy, c), holds(x, xd, ux, 11n+k)), M.clash(top))

# The four orders that occur, and what they say of b and c.
type Form is Data:
  SYX{}
  SXY{}
  YSX{}
  XSY{}

def listed(f: Form, -A: Data, +s: A, +x: A, +y: A) -> +List<A>:
  match f:
    case SYX{}:
      [s, y, x]
    case SXY{}:
      [s, x, y]
    case YSX{}:
      [y, s, x]
    case XSY{}:
      [x, s, y]

def Ok(f: Form, +b: Nat, +c: Nat) -> Data:
  match f:
    case SYX{}:
      M.Both(T.Le(c, b), T.Le(1n, b))
    case SXY{}:
      M.Both(T.Le(b, c), T.Le(1n, c))
    case YSX{}:
      M.Both({0n == c : Nat}, T.Le(1n, b))
    case XSY{}:
      M.Both({0n == b : Nat}, T.Le(1n, c))

def Sorts(+o: Ra.Order3, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +b: Nat, +c: Nat) -> Type:
  &f:Form -> {G.sort(30n, Ra.three(o, B.Stat, sorter(s, sd, us), holds(x, xd, ux, b), holds(y, yd, uy, c)), Nil{}) == listed(f, B.Stat, sorter(s, sd, us), holds(x, xd, ux, b), holds(y, yd, uy, c)) : +List<B.Stat>} & Ok(f, b, c)

# The sorter first, then the two presses either way round.
def free_two(r: Bool, +o: Ra.Order3, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +b: Nat, +c: Nat, +e: {G.sort(30n, Ra.three(o, B.Stat, sorter(s, sd, us), holds(x, xd, ux, b), holds(y, yd, uy, c)), Nil{}) == sorter(s, sd, us) <> Ra.two(r, B.Stat, holds(x, xd, ux, b), holds(y, yd, uy, c)) : +List<B.Stat>}, +bc: T.Le(b, c), +cb: T.Le(c, b), +h: T.Le(1n, b), +h2: T.Le(1n, c)) -> Sorts(o, s, sd, us, x, xd, ux, y, yd, uy, b, c):
  match r:
    case True{}:
      (SYX{}, (e, (cb, h)))
    case False{}:
      (SXY{}, (e, (bc, h2)))

def front_y(r: Bool, +o: Ra.Order3, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +b: Nat, +e: {G.sort(30n, Ra.three(o, B.Stat, sorter(s, sd, us), holds(x, xd, ux, b), holds(y, yd, uy, 0n)), Nil{}) == List.append(&2, B.Stat, Ra.two(r, B.Stat, sorter(s, sd, us), holds(y, yd, uy, 0n)), [holds(x, xd, ux, b)]) : +List<B.Stat>}, +h: T.Le(1n, b)) -> Sorts(o, s, sd, us, x, xd, ux, y, yd, uy, b, 0n):
  match r:
    case True{}:
      (YSX{}, (e, ({==}, h)))
    case False{}:
      (SYX{}, (e, (A.zero_le(b), h)))

def front_x(r: Bool, +o: Ra.Order3, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +c: Nat, +e: {G.sort(30n, Ra.three(o, B.Stat, sorter(s, sd, us), holds(x, xd, ux, 0n), holds(y, yd, uy, c)), Nil{}) == List.append(&2, B.Stat, Ra.two(r, B.Stat, sorter(s, sd, us), holds(x, xd, ux, 0n)), [holds(y, yd, uy, c)]) : +List<B.Stat>}, +h: T.Le(1n, c)) -> Sorts(o, s, sd, us, x, xd, ux, y, yd, uy, 0n, c):
  match r:
    case True{}:
      (XSY{}, (e, ({==}, h)))
    case False{}:
      (SXY{}, (e, (A.zero_le(c), h)))

# The same with the two presses named the other way round.
def crossed(o: Ra.Order3) -> Ra.Order3:
  match o:
    case Ra.XYZ{}:
      Ra.XZY{}
    case Ra.XZY{}:
      Ra.XYZ{}
    case Ra.YXZ{}:
      Ra.ZXY{}
    case Ra.ZXY{}:
      Ra.YXZ{}
    case Ra.YZX{}:
      Ra.ZYX{}
    case Ra.ZYX{}:
      Ra.YZX{}

def cross_is(o: Ra.Order3, -A: Data, +x: A, +y: A, +z: A) -> {Ra.three(crossed(o), A, x, z, y) == Ra.three(o, A, x, y, z) : +List<A>}:
  match o:
    case Ra.XYZ{}:
      {==}
    case Ra.XZY{}:
      {==}
    case Ra.YXZ{}:
      {==}
    case Ra.ZXY{}:
      {==}
    case Ra.YZX{}:
      {==}
    case Ra.ZYX{}:
      {==}

def turned_yes(b: Bool, r: Bool, q: Bool, +hr: Yes(r), +hq: No(q)) -> {Ra.turned(b, r, q) == True{} : Bool}:
  match b:
    case True{}:
      hr
    case False{}:
      %Equal.sym(Bool, q, False{}, hq) : {Bool.not(_) == True{} : Bool}
      {==}

def left_of(-P: Data, -Q: Data, h: M.Both(P, Q)) -> P:
  (a, b) = h
  a

def right_of(-P: Data, -Q: Data, h: M.Both(P, Q)) -> Q:
  (a, b) = h
  b


# b more than c, both some.
def more_x(+o: Ra.Order3, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +b: Nat, +c: Nat, +h: T.Le(1n+c, b), +top: T.Le(b, 10n), +h2: T.Le(1n, c)) -> Sorts(o, s, sd, us, x, xd, ux, y, yd, uy, b, c):
  +h1 = {A.le_trans(1n, 1n+c, b, A.zero_le(c), h) : T.Le(1n, b)}
  +hc = {A.le_trans(c, 1n+c, 10n, A.le_succ(c), A.le_trans(1n+c, b, 10n, h, top)) : T.Le(c, 10n)}
  +sx = {sorter_low(b, s, sd, us, x, xd, ux, h1, top) : Below(sorter(s, sd, us), holds(x, xd, ux, b))}
  +sy = {sorter_low(c, s, sd, us, y, yd, uy, h2, hc) : Below(sorter(s, sd, us), holds(y, yd, uy, c))}
  +yx = {under_at(b, c, x, xd, ux, y, yd, uy, h, top) : Below(holds(y, yd, uy, c), holds(x, xd, ux, b))}
  +r = {Ra.turned(Ra.yz_ahead(o), G.before(30n, holds(y, yd, uy, c), holds(x, xd, ux, b)), G.before(30n, holds(x, xd, ux, b), holds(y, yd, uy, c))) : Bool}
  +er = {turned_yes(Ra.yz_ahead(o), G.before(30n, holds(y, yd, uy, c), holds(x, xd, ux, b)), G.before(30n, holds(x, xd, ux, b), holds(y, yd, uy, c)), left_of({G.before(30n, holds(y, yd, uy, c), holds(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, holds(x, xd, ux, b), holds(y, yd, uy, c)) == False{} : Bool}, yx), right_of({G.before(30n, holds(y, yd, uy, c), holds(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, holds(x, xd, ux, b), holds(y, yd, uy, c)) == False{} : Bool}, yx)) : {r == True{} : Bool}}
  (SYX{}, ((%er : {G.sort(30n, Ra.three(o, B.Stat, sorter(s, sd, us), holds(x, xd, ux, b), holds(y, yd, uy, c)), Nil{}) == sorter(s, sd, us) <> Ra.two(_, B.Stat, holds(x, xd, ux, b), holds(y, yd, uy, c)) : +List<B.Stat>}
    Ra.low_first(o, 30n, sorter(s, sd, us), holds(x, xd, ux, b), holds(y, yd, uy, c), left_of({G.before(30n, sorter(s, sd, us), holds(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, holds(x, xd, ux, b), sorter(s, sd, us)) == False{} : Bool}, sx), right_of({G.before(30n, sorter(s, sd, us), holds(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, holds(x, xd, ux, b), sorter(s, sd, us)) == False{} : Bool}, sx), left_of({G.before(30n, sorter(s, sd, us), holds(y, yd, uy, c)) == True{} : Bool}, {G.before(30n, holds(y, yd, uy, c), sorter(s, sd, us)) == False{} : Bool}, sy), right_of({G.before(30n, sorter(s, sd, us), holds(y, yd, uy, c)) == True{} : Bool}, {G.before(30n, holds(y, yd, uy, c), sorter(s, sd, us)) == False{} : Bool}, sy))), (A.le_trans(c, 1n+c, b, A.le_succ(c), h), h1)))

def only_x(+o: Ra.Order3, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +b: Nat, +h1: T.Le(1n, b), +top: T.Le(b, 10n)) -> Sorts(o, s, sd, us, x, xd, ux, y, yd, uy, b, 0n):
  +E = {holds(y, yd, uy, 0n) : B.Stat}
  +sx = {sorter_low(b, s, sd, us, x, xd, ux, h1, top) : Below(sorter(s, sd, us), holds(x, xd, ux, b))}
  +yx = {under_at(b, 0n, x, xd, ux, y, yd, uy, h1, top) : Below(E, holds(x, xd, ux, b))}
  front_y(Ra.turned(Ra.xy_ahead(crossed(o)), G.before(30n, E, sorter(s, sd, us)), G.before(30n, sorter(s, sd, us), E)), o, s, sd, us, x, xd, ux, y, yd, uy, b,
    (%cross_is(o, B.Stat, sorter(s, sd, us), holds(x, xd, ux, b), E) : {G.sort(30n, _, Nil{}) == List.append(&2, B.Stat, Ra.two(Ra.turned(Ra.xy_ahead(crossed(o)), G.before(30n, E, sorter(s, sd, us)), G.before(30n, sorter(s, sd, us), E)), B.Stat, sorter(s, sd, us), E), [holds(x, xd, ux, b)]) : +List<B.Stat>}
      Ra.high_last(crossed(o), 30n, sorter(s, sd, us), E, holds(x, xd, ux, b), left_of({G.before(30n, sorter(s, sd, us), holds(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, holds(x, xd, ux, b), sorter(s, sd, us)) == False{} : Bool}, sx), right_of({G.before(30n, sorter(s, sd, us), holds(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, holds(x, xd, ux, b), sorter(s, sd, us)) == False{} : Bool}, sx), left_of({G.before(30n, E, holds(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, holds(x, xd, ux, b), E) == False{} : Bool}, yx), right_of({G.before(30n, E, holds(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, holds(x, xd, ux, b), E) == False{} : Bool}, yx))), h1)

# The other press more: the same law with the names swapped.
def mirror(f: Form) -> Form:
  match f:
    case SYX{}:
      SXY{}
    case SXY{}:
      SYX{}
    case YSX{}:
      XSY{}
    case XSY{}:
      YSX{}

def mirror_ok(f: Form, +b: Nat, +c: Nat, h: Ok(f, c, b)) -> Ok(mirror(f), b, c):
  match f:
    case SYX{}:
      h
    case SXY{}:
      h
    case YSX{}:
      h
    case XSY{}:
      h

def mirror_is(f: Form, -A: Data, +s: A, +x: A, +y: A) -> {listed(f, A, s, y, x) == listed(mirror(f), A, s, x, y) : +List<A>}:
  match f:
    case SYX{}:
      {==}
    case SXY{}:
      {==}
    case YSX{}:
      {==}
    case XSY{}:
      {==}

def turn_round(+o: Ra.Order3, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +b: Nat, +c: Nat, got: Sorts(crossed(o), s, sd, us, y, yd, uy, x, xd, ux, c, b)) -> Sorts(o, s, sd, us, x, xd, ux, y, yd, uy, b, c):
  (+f, more) = got
  (e, ok) = more
  (mirror(f), ((%cross_is(o, B.Stat, sorter(s, sd, us), holds(x, xd, ux, b), holds(y, yd, uy, c)) : {G.sort(30n, _, Nil{}) == listed(mirror(f), B.Stat, sorter(s, sd, us), holds(x, xd, ux, b), holds(y, yd, uy, c)) : +List<B.Stat>}
    %mirror_is(f, B.Stat, sorter(s, sd, us), holds(x, xd, ux, b), holds(y, yd, uy, c)) : {G.sort(30n, Ra.three(crossed(o), B.Stat, sorter(s, sd, us), holds(y, yd, uy, c), holds(x, xd, ux, b)), Nil{}) == _ : +List<B.Stat>}
    e), mirror_ok(f, b, c, ok)))

# As many in both, and some.
def equal_two(+o: Ra.Order3, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +b: Nat, +h: T.Le(1n, b), +top: T.Le(b, 10n)) -> Sorts(o, s, sd, us, x, xd, ux, y, yd, uy, b, b):
  +Y2 = {holds(y, yd, uy, b) : B.Stat}
  +sx = {sorter_low(b, s, sd, us, x, xd, ux, h, top) : Below(sorter(s, sd, us), holds(x, xd, ux, b))}
  +sy = {sorter_low(b, s, sd, us, y, yd, uy, h, top) : Below(sorter(s, sd, us), Y2)}
  free_two(Ra.turned(Ra.yz_ahead(o), G.before(30n, Y2, holds(x, xd, ux, b)), G.before(30n, holds(x, xd, ux, b), Y2)), o, s, sd, us, x, xd, ux, y, yd, uy, b, b,
    Ra.low_first(o, 30n, sorter(s, sd, us), holds(x, xd, ux, b), Y2, left_of({G.before(30n, sorter(s, sd, us), holds(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, holds(x, xd, ux, b), sorter(s, sd, us)) == False{} : Bool}, sx), right_of({G.before(30n, sorter(s, sd, us), holds(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, holds(x, xd, ux, b), sorter(s, sd, us)) == False{} : Bool}, sx), left_of({G.before(30n, sorter(s, sd, us), Y2) == True{} : Bool}, {G.before(30n, Y2, sorter(s, sd, us)) == False{} : Bool}, sy), right_of({G.before(30n, sorter(s, sd, us), Y2) == True{} : Bool}, {G.before(30n, Y2, sorter(s, sd, us)) == False{} : Bool}, sy)), A.le_refl(b), A.le_refl(b), h, h)

def x_ahead(c: Nat, +o: Ra.Order3, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +b: Nat, +h: T.Le(1n+c, b), +top: T.Le(b, 10n)) -> Sorts(o, s, sd, us, x, xd, ux, y, yd, uy, b, c):
  match c:
    case 0n:
      only_x(o, s, sd, us, x, xd, ux, y, yd, uy, b, h, top)
    case 1n++k:
      more_x(o, s, sd, us, x, xd, ux, y, yd, uy, b, 1n+k, h, top, A.zero_le(k))

def half(b: Nat, h: T.Le(1n, Nat.add(b, b))) -> T.Le(1n, b):
  match b:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(h))
    case 1n+k:
      A.zero_le(k)

def by_size(l: Bool, g: Bool, +o: Ra.Order3, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +b: Nat, +c: Nat, +el: {Nat.is_lt(c, b) == l : Bool}, +eg: {Nat.is_lt(b, c) == g : Bool}, +tb: T.Le(b, 10n), +tc: T.Le(c, 10n), +some: T.Le(1n, Nat.add(b, c))) -> Sorts(o, s, sd, us, x, xd, ux, y, yd, uy, b, c):
  match l g:
    case True{} g:
      x_ahead(c, o, s, sd, us, x, xd, ux, y, yd, uy, b, A.succ_le_of_lt(c, b, el), tb)
    case False{} True{}:
      turn_round(o, s, sd, us, x, xd, ux, y, yd, uy, b, c, x_ahead(b, crossed(o), s, sd, us, y, yd, uy, x, xd, ux, c, A.succ_le_of_lt(b, c, eg), tc))
    case False{} False{}:
      +e = {A.le_antisym(b, c, A.le_of_lt_false(c, b, el), A.le_of_lt_false(b, c, eg)) : {b == c : Nat}}
      %e : Sorts(o, s, sd, us, x, xd, ux, y, yd, uy, b, _)
      equal_two(o, s, sd, us, x, xd, ux, y, yd, uy, b, half(b, (%Equal.sym(Nat, b, c, e) : T.Le(1n, Nat.add(b, _)); some)), tb)

# WHO GIVES AND WHO TAKES, COAL: b and c in the presses, not both none.
law coal_sorts:
  for +o: Ra.Order3
  for +s: Nat
  for +sd: Game.Rot
  for +us: Nat
  for +x: Nat
  for +xd: Game.Rot
  for +ux: Nat
  for +y: Nat
  for +yd: Game.Rot
  for +uy: Nat
  for +b: Nat
  for +c: Nat
  for +tb: T.Le(b, 10n)
  for +tc: T.Le(c, 10n)
  for +some: T.Le(1n, Nat.add(b, c))
  Sorts(o, s, sd, us, x, xd, ux, y, yd, uy, b, c)

def coal_sorts(o, s, sd, us, x, xd, ux, y, yd, uy, b, c, tb, tc, some):
  by_size(Nat.is_lt(c, b), Nat.is_lt(b, c), o, s, sd, us, x, xd, ux, y, yd, uy, b, c, {==}, {==}, tb, tc, some)

# Graphite: the sorter always comes first.
def made_sorts(+o: Ra.Order3, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +b: Nat, +c: Nat) -> &r:Bool -> {G.sort(30n, Ra.three(o, B.Stat, sorter(s, sd, us), made(x, xd, ux, b), made(y, yd, uy, c)), Nil{}) == sorter(s, sd, us) <> Ra.two(r, B.Stat, made(x, xd, ux, b), made(y, yd, uy, c)) : +List<B.Stat>}:
  +sx = {sorter_first(b, s, sd, us, x, xd, ux) : Below(sorter(s, sd, us), made(x, xd, ux, b))}
  +sy = {sorter_first(c, s, sd, us, y, yd, uy) : Below(sorter(s, sd, us), made(y, yd, uy, c))}
  (Ra.turned(Ra.yz_ahead(o), G.before(30n, made(y, yd, uy, c), made(x, xd, ux, b)), G.before(30n, made(x, xd, ux, b), made(y, yd, uy, c))), Ra.low_first(o, 30n, sorter(s, sd, us), made(x, xd, ux, b), made(y, yd, uy, c), left_of({G.before(30n, sorter(s, sd, us), made(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, made(x, xd, ux, b), sorter(s, sd, us)) == False{} : Bool}, sx), right_of({G.before(30n, sorter(s, sd, us), made(x, xd, ux, b)) == True{} : Bool}, {G.before(30n, made(x, xd, ux, b), sorter(s, sd, us)) == False{} : Bool}, sx), left_of({G.before(30n, sorter(s, sd, us), made(y, yd, uy, c)) == True{} : Bool}, {G.before(30n, made(y, yd, uy, c), sorter(s, sd, us)) == False{} : Bool}, sy), right_of({G.before(30n, sorter(s, sd, us), made(y, yd, uy, c)) == True{} : Bool}, {G.before(30n, made(y, yd, uy, c), sorter(s, sd, us)) == False{} : Bool}, sy)))

