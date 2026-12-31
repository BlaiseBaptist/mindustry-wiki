"""Writes pick.src: from whom to whom an unloader between two presses and a sorter moves.

  python3 explore/graphite/proof/pick.py > explore/graphite/proof/pick.src
"""
O = []
put = O.append
put('''import Base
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

#= Sat = +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat
#= sat = s, sd, us, x, xd, ux, y, yd, uy
#= S = sorter(s, sd, us)
#= X = holds(x, xd, ux, b)
#= Y = holds(y, yd, uy, c)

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
''')
N = 10
# c < b <= 10: the press with c sorts before the one with b
put('def under_at(b: Nat, +c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, b), +top: T.Le(b, 10n)) -> Below($Y, $X):')
put('  match b:')
for b in range(N + 1):
    put(f'    case {b}n:\n      ' + (f'under_{b}(c, x, xd, ux, y, yd, uy, h)' if b else 'Empty.absurd(Below($Y, holds(x, xd, ux, 0n)), M.clash(h))'))
put(f'    case {N+1}n+k:\n      Empty.absurd(Below($Y, holds(x, xd, ux, {N+1}n+k)), M.clash(top))\n')
laws = '\n'.join(O)
i = laws.index('def under_at')
head, tail = laws[:i], laws[i:]
O = []
put = O.append
for b in range(1, N + 1):
    put(f'def under_{b}(c: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +y: Nat, +yd: Game.Rot, +uy: Nat, +h: T.Le(1n+c, {b}n)) -> Below($Y, holds(x, xd, ux, {b}n)):\n  match c:')
    for c in range(b):
        put(f'    case {c}n:\n      ({{==}}, {{==}})')
    put(f'    case {b}n+k:\n      Empty.absurd(Below(holds(y, yd, uy, {b}n+k), holds(x, xd, ux, {b}n)), M.clash(h))\n')
put('def sorter_low(b: Nat, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat, +h: T.Le(1n, b), +top: T.Le(b, 10n)) -> Below($S, $X):\n  match b:')
put('    case 0n:\n      Empty.absurd(Below($S, holds(x, xd, ux, 0n)), M.clash(h))')
for b in range(1, N + 1):
    put(f'    case {b}n:\n      ({{==}}, {{==}})')
put(f'    case {N+1}n+k:\n      Empty.absurd(Below($S, holds(x, xd, ux, {N+1}n+k)), M.clash(top))\n')
put('def sorter_first(b: Nat, +s: Nat, +sd: Game.Rot, +us: Nat, +x: Nat, +xd: Game.Rot, +ux: Nat) -> Below($S, made(x, xd, ux, b)):\n  match b:')
put('    case 0n:\n      ({==}, {==})\n    case 1n+k:\n      ({==}, {==})\n')
rest = '''# The four orders that occur, and what they say of b and c.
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

#= Sorted = G.sort(30n, Ra.three(o, B.Stat, $S, $X, $Y), Nil{})
def Sorts(+o: Ra.Order3, $Sat, +b: Nat, +c: Nat) -> Type:
  &f:Form -> {$Sorted == listed(f, B.Stat, $S, $X, $Y) : +List<B.Stat>} & Ok(f, b, c)

# The sorter first, then the two presses either way round.
def free_two(r: Bool, +o: Ra.Order3, $Sat, +b: Nat, +c: Nat, +e: {$Sorted == $S <> Ra.two(r, B.Stat, $X, $Y) : +List<B.Stat>}, +bc: T.Le(b, c), +cb: T.Le(c, b), +h: T.Le(1n, b), +h2: T.Le(1n, c)) -> Sorts(o, $sat, b, c):
  match r:
    case True{}:
      (SYX{}, (e, (cb, h)))
    case False{}:
      (SXY{}, (e, (bc, h2)))

def front_y(r: Bool, +o: Ra.Order3, $Sat, +b: Nat, +e: {G.sort(30n, Ra.three(o, B.Stat, $S, $X, holds(y, yd, uy, 0n)), Nil{}) == List.append(&2, B.Stat, Ra.two(r, B.Stat, $S, holds(y, yd, uy, 0n)), [$X]) : +List<B.Stat>}, +h: T.Le(1n, b)) -> Sorts(o, $sat, b, 0n):
  match r:
    case True{}:
      (YSX{}, (e, ({==}, h)))
    case False{}:
      (SYX{}, (e, (A.zero_le(b), h)))

def front_x(r: Bool, +o: Ra.Order3, $Sat, +c: Nat, +e: {G.sort(30n, Ra.three(o, B.Stat, $S, holds(x, xd, ux, 0n), $Y), Nil{}) == List.append(&2, B.Stat, Ra.two(r, B.Stat, $S, holds(x, xd, ux, 0n)), [$Y]) : +List<B.Stat>}, +h: T.Le(1n, c)) -> Sorts(o, $sat, 0n, c):
  match r:
    case True{}:
      (XSY{}, (e, ({==}, h)))
    case False{}:
      (SXY{}, (e, (A.zero_le(c), h)))
'''
flip = {'xyz': 'xzy', 'xzy': 'xyz', 'yxz': 'zxy', 'zxy': 'yxz', 'yzx': 'zyx', 'zyx': 'yzx'}
rest += '''
# The same with the two presses named the other way round.
def crossed(o: Ra.Order3) -> Ra.Order3:
  match o:
''' + ''.join(f'    case Ra.{a.upper()}{{}}:\n      Ra.{b.upper()}{{}}\n' for a, b in flip.items())
rest += '''
def cross_is(o: Ra.Order3, -A: Data, +x: A, +y: A, +z: A) -> {Ra.three(crossed(o), A, x, z, y) == Ra.three(o, A, x, y, z) : +List<A>}:
  match o:
''' + ''.join(f'    case Ra.{a.upper()}{{}}:\n      {{==}}\n' for a in flip)
rest += '''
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

#= Lo = left_of({G.before(30n, %P, %Q) == True{} : Bool}, {G.before(30n, %Q, %P) == False{} : Bool}, %H)

# b more than c, both some.
def more_x(+o: Ra.Order3, $Sat, +b: Nat, +c: Nat, +h: T.Le(1n+c, b), +top: T.Le(b, 10n), +h2: T.Le(1n, c)) -> Sorts(o, $sat, b, c):
  +h1 = {A.le_trans(1n, 1n+c, b, A.zero_le(c), h) : T.Le(1n, b)}
  +hc = {A.le_trans(c, 1n+c, 10n, A.le_succ(c), A.le_trans(1n+c, b, 10n, h, top)) : T.Le(c, 10n)}
  +sx = {sorter_low(b, s, sd, us, x, xd, ux, h1, top) : Below($S, $X)}
  +sy = {sorter_low(c, s, sd, us, y, yd, uy, h2, hc) : Below($S, $Y)}
  +yx = {under_at(b, c, x, xd, ux, y, yd, uy, h, top) : Below($Y, $X)}
  +r = {Ra.turned(Ra.yz_ahead(o), G.before(30n, $Y, $X), G.before(30n, $X, $Y)) : Bool}
  +er = {turned_yes(Ra.yz_ahead(o), G.before(30n, $Y, $X), G.before(30n, $X, $Y), @LO{$Y|$X|yx}, @HI{$Y|$X|yx}) : {r == True{} : Bool}}
  (SYX{}, ((%er : {$Sorted == $S <> Ra.two(_, B.Stat, $X, $Y) : +List<B.Stat>}
    Ra.low_first(o, 30n, $S, $X, $Y, @LO{$S|$X|sx}, @HI{$S|$X|sx}, @LO{$S|$Y|sy}, @HI{$S|$Y|sy})), (A.le_trans(c, 1n+c, b, A.le_succ(c), h), h1)))

def only_x(+o: Ra.Order3, $Sat, +b: Nat, +h1: T.Le(1n, b), +top: T.Le(b, 10n)) -> Sorts(o, $sat, b, 0n):
  +E = {holds(y, yd, uy, 0n) : B.Stat}
  +sx = {sorter_low(b, s, sd, us, x, xd, ux, h1, top) : Below($S, $X)}
  +yx = {under_at(b, 0n, x, xd, ux, y, yd, uy, h1, top) : Below(E, $X)}
  front_y(Ra.turned(Ra.xy_ahead(@RO), G.before(30n, E, $S), G.before(30n, $S, E)), o, $sat, b,
    @RI, h1)
'''
import re
rest = re.sub(r'@LO\{([^|]*)\|([^|]*)\|(\w+)\}', r'left_of({G.before(30n, \1, \2) == True{} : Bool}, {G.before(30n, \2, \1) == False{} : Bool}, \3)', rest)
rest = re.sub(r'@HI\{([^|]*)\|([^|]*)\|(\w+)\}', r'right_of({G.before(30n, \1, \2) == True{} : Bool}, {G.before(30n, \2, \1) == False{} : Bool}, \3)', rest)
# only_x: X is the highest, so it plays z: the order with y and z swapped
LO = lambda p, q, h: f'left_of({{G.before(30n, {p}, {q}) == True{{}} : Bool}}, {{G.before(30n, {q}, {p}) == False{{}} : Bool}}, {h})'
HI = lambda p, q, h: f'right_of({{G.before(30n, {p}, {q}) == True{{}} : Bool}}, {{G.before(30n, {q}, {p}) == False{{}} : Bool}}, {h})'
hl = lambda o: f'Ra.high_last({o}, 30n, $S, E, $X, {LO("$S","$X","sx")}, {HI("$S","$X","sx")}, {LO("E","$X","yx")}, {HI("E","$X","yx")})'
turn = 'Ra.turned(Ra.xy_ahead(crossed(o)), G.before(30n, E, $S), G.before(30n, $S, E))'
rest = rest.replace('@RO', 'crossed(o)').replace('@RI', f'(%cross_is(o, B.Stat, $S, $X, E) : {{G.sort(30n, _, Nil{{}}) == List.append(&2, B.Stat, Ra.two({turn}, B.Stat, $S, E), [$X]) : +List<B.Stat>}}\n      {hl("crossed(o)")})')
rest += f'''
# The other press more: the same law with the names swapped.
def mirror(f: Form) -> Form:
  match f:
    case SYX{{}}:
      SXY{{}}
    case SXY{{}}:
      SYX{{}}
    case YSX{{}}:
      XSY{{}}
    case XSY{{}}:
      YSX{{}}

def mirror_ok(f: Form, +b: Nat, +c: Nat, h: Ok(f, c, b)) -> Ok(mirror(f), b, c):
  match f:
    case SYX{{}}:
      h
    case SXY{{}}:
      h
    case YSX{{}}:
      h
    case XSY{{}}:
      h

def mirror_is(f: Form, -A: Data, +s: A, +x: A, +y: A) -> {{listed(f, A, s, y, x) == listed(mirror(f), A, s, x, y) : +List<A>}}:
  match f:
    case SYX{{}}:
      {{==}}
    case SXY{{}}:
      {{==}}
    case YSX{{}}:
      {{==}}
    case XSY{{}}:
      {{==}}

def turn_round(+o: Ra.Order3, $Sat, +b: Nat, +c: Nat, got: Sorts(crossed(o), s, sd, us, y, yd, uy, x, xd, ux, c, b)) -> Sorts(o, $sat, b, c):
  (+f, more) = got
  (e, ok) = more
  (mirror(f), ((%cross_is(o, B.Stat, $S, $X, $Y) : {{G.sort(30n, _, Nil{{}}) == listed(mirror(f), B.Stat, $S, $X, $Y) : +List<B.Stat>}}
    %mirror_is(f, B.Stat, $S, $X, $Y) : {{G.sort(30n, Ra.three(crossed(o), B.Stat, $S, $Y, $X), Nil{{}}) == _ : +List<B.Stat>}}
    e), mirror_ok(f, b, c, ok)))

# As many in both, and some.
def equal_two(+o: Ra.Order3, $Sat, +b: Nat, +h: T.Le(1n, b), +top: T.Le(b, 10n)) -> Sorts(o, $sat, b, b):
  +Y2 = {{holds(y, yd, uy, b) : B.Stat}}
  +sx = {{sorter_low(b, s, sd, us, x, xd, ux, h, top) : Below($S, $X)}}
  +sy = {{sorter_low(b, s, sd, us, y, yd, uy, h, top) : Below($S, Y2)}}
  free_two(Ra.turned(Ra.yz_ahead(o), G.before(30n, Y2, $X), G.before(30n, $X, Y2)), o, $sat, b, b,
    Ra.low_first(o, 30n, $S, $X, Y2, {LO("$S","$X","sx")}, {HI("$S","$X","sx")}, {LO("$S","Y2","sy")}, {HI("$S","Y2","sy")}), A.le_refl(b), A.le_refl(b), h, h)

def x_ahead(c: Nat, +o: Ra.Order3, $Sat, +b: Nat, +h: T.Le(1n+c, b), +top: T.Le(b, 10n)) -> Sorts(o, $sat, b, c):
  match c:
    case 0n:
      only_x(o, $sat, b, h, top)
    case 1n++k:
      more_x(o, $sat, b, 1n+k, h, top, A.zero_le(k))

def compared(+b: Nat, +c: Nat, got: M.Both(T.Le(b, c), T.Le(c, b)) | (T.Le(1n+c, b) | T.Le(1n+b, c))) -> Unit:
  Unit{{}}
'''
i = rest.index('\ndef compared(')
rest = rest[:i] + '''
def by_size(l: Bool, g: Bool, +o: Ra.Order3, $Sat, +b: Nat, +c: Nat, +el: {Nat.is_lt(c, b) == l : Bool}, +eg: {Nat.is_lt(b, c) == g : Bool}, +tb: T.Le(b, 10n), +tc: T.Le(c, 10n), +some: T.Le(1n, Nat.add(b, c))) -> Sorts(o, $sat, b, c):
  match l g:
    case True{} g:
      x_ahead(c, o, $sat, b, A.succ_le_of_lt(c, b, el), tb)
    case False{} True{}:
      turn_round(o, $sat, b, c, x_ahead(b, crossed(o), s, sd, us, y, yd, uy, x, xd, ux, c, A.succ_le_of_lt(b, c, eg), tc))
    case False{} False{}:
      +e = {A.le_antisym(b, c, A.le_of_lt_false(c, b, el), A.le_of_lt_false(b, c, eg)) : {b == c : Nat}}
      %e : Sorts(o, $sat, b, _)
      equal_two(o, $sat, b, half(b, (%Equal.sym(Nat, b, c, e) : T.Le(1n, Nat.add(_, c)); %e : T.Le(1n, Nat.add(_, _)); (@FIX))), tb)
'''.replace('(%Equal.sym(Nat, b, c, e) : T.Le(1n, Nat.add(_, c)); %e : T.Le(1n, Nat.add(_, _)); (@FIX))', '(%Equal.sym(Nat, b, c, e) : T.Le(1n, Nat.add(b, _)); some)') + '''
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
  by_size(Nat.is_lt(c, b), Nat.is_lt(b, c), o, $sat, b, c, {==}, {==}, tb, tc, some)

#= Gx = made(x, xd, ux, b)
#= Gy = made(y, yd, uy, c)
# Graphite: the sorter always comes first.
def made_sorts(+o: Ra.Order3, $Sat, +b: Nat, +c: Nat) -> &r:Bool -> {G.sort(30n, Ra.three(o, B.Stat, $S, $Gx, $Gy), Nil{}) == $S <> Ra.two(r, B.Stat, $Gx, $Gy) : +List<B.Stat>}:
  +sx = {sorter_first(b, s, sd, us, x, xd, ux) : Below($S, $Gx)}
  +sy = {sorter_first(c, s, sd, us, y, yd, uy) : Below($S, $Gy)}
  (Ra.turned(Ra.yz_ahead(o), G.before(30n, $Gy, $Gx), G.before(30n, $Gx, $Gy)), Ra.low_first(o, 30n, $S, $Gx, $Gy, ''' + ', '.join([LO("$S","$Gx","sx"), HI("$S","$Gx","sx"), LO("$S","$Gy","sy"), HI("$S","$Gy","sy")]) + '''))
'''
rest = rest.replace('def by_size(', '''def half(b: Nat, h: T.Le(1n, Nat.add(b, b))) -> T.Le(1n, b):
  match b:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(h))
    case 1n+k:
      A.zero_le(k)

def by_size(''', 1)
rest = re.sub(r'#= Lo = .*\n', '', rest)
print(head + '\n'.join(O) + '\n' + tail + '\n' + rest)
