from stock import L
o='''
# ---- Two items and the gap between them ----

# o, g: one belt and one gap. gg: just short of a gap. An item that isn't past gg
# keeps the entrance shut. pp: just short of two gaps. An item behind one at pp or
# less is held back at gg. qq: no second item is past it.
'''
NUM=[('one','{M.one() == o : U32}'),('gap','{M.gap() == g : U32}'),('gcap','M.Yes(T.capped(gg, gg))'),('qcap','M.Yes(T.capped(qq, qq))'),('gtop','T.Under(gg, 1073741824)'),('qtop','T.Under(qq, 1073741824)'),
 ('near','T.Le(Nat.add(T.val(pp), 96n), Nat.add(T.val(gg), T.val(g)))'),('far','T.Le(Nat.add(T.val(o), 96n), Nat.add(T.val(qq), T.val(g)))'),('mid','T.Le(Nat.add(T.val(qq), 96n), Nat.add(T.val(gg), T.val(g)))'),('under','T.Le(1n+T.val(gg), T.val(g))'),('order','T.Below(gg, qq)'),('zero','T.Below(0, gg)')]
from lib import bundle
U='+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32'; UA='o, g, gg, qq, pp'
o+=bundle('Marks',U,UA,NUM)
o+='''# A free step, for the last items of a belt that is not full too.
def Spaced(+gg: U32, +qq: U32, +pp: U32, +p: U32, +q: U32) -> Data:
  M.Both(T.Below(q, qq), Either<&2, &2, T.Below(q, gg), T.Le(T.val(pp), T.val(p))>)

# When an item can come in, the one before the last is near the end. A third item never leaves room.
def Apart(+gg: U32, +qq: U32, +pp: U32, load: M.Load) -> Data:
  match load:
    case M.Empty{}:
      Unit
    case M.One{a, p}:
      Unit
    case M.Two{+a, +p, +b, +q}:
      Spaced(gg, qq, pp, p, q)
    case M.Three{+a, +p, +b, +q, +k, +r}:
      M.Both(Spaced(gg, qq, pp, p, q), T.Below(r, gg))

def under(+x: U32, +y: U32, +z: Nat, +a: T.Below(x, y), +b: T.Le(T.val(y), z)) -> T.Le(T.val(x), z):
  A.le_trans(T.val(x), T.val(y), z, T.le_val(x, y, a), b)

# above(a, b) is at most what b leaves of a, and 32.
def above_top(c: Bool, +a: U32, +b: U32, +ta: T.Below(a, M.one()), +e: {U32.is_lt(b, a) == c : Bool}) -> Either<&2, &2, T.Le(Nat.add(T.val(M.pick(c, M.rounded((a - b : U32)), 0)), T.val(b)), Nat.add(T.val(a), 32n)), M.Both({M.pick(c, M.rounded((a - b : U32)), 0) == 0 : U32}, T.Le(T.val(a), T.val(b)))>:
  match c:
    case True{}:
      +hb = {'''+L('b <= a',[('1+b <= a','T.lt_val(b, a, e)')],dict(a='T.val(a)',b='T.val(b)'))+''' : T.Le(T.val(b), T.val(a))}
      +sv = {T.sub_val(a, b, hb) : T.Le(Nat.add(T.val((a - b : U32)), T.val(b)), T.val(a))}
      +in = {T.below_trans((a - b : U32), a, M.one(), T.val_le((a - b : U32), a, '''+L('d <= a',[('d+b <= a','sv')],dict(a='T.val(a)',b='T.val(b)',d='T.val((a - b : U32))'))+'''), ta) : T.Below((a - b : U32), M.one())}
      Inl{'''+L('r+b <= a+32',[('r <= d+32','round_gains((a - b : U32), T.lt_of((a - b : U32), M.one(), 1073741824, in, D.k8()))'),('d+b <= a','sv')],dict(a='T.val(a)',b='T.val(b)',d='T.val((a - b : U32))',r='T.val(M.rounded((a - b : U32)))'))+'''}
    case False{}:
      Inr{({==}, T.nlt_val(b, a, e))}

# What a follower moves: at most up to the gap behind the one ahead, and at most s.
def Move(+q: U32, +ahead: U32, +g: U32, +x: U32) -> Data:
  Either<&2, &2, T.Le(Nat.add(Nat.add(T.val(q), T.val(x)), T.val(g)), Nat.add(T.val(ahead), 64n)), T.Le(T.val(x), 0n)>

def zero_as(+x: U32, +i: {x == 0 : U32}) -> T.Le(T.val(x), 0n):
  %Equal.sym(U32, x, 0, i) : T.Le(T.val(_), 0n)
  val_zero()

def zero_least(+x: U32, +s: U32, +i: {x == 0 : U32}) -> T.Le(T.val(M.lower(x, s)), 0n):
  A.le_trans(T.val(M.lower(x, s)), T.val(x), 0n, T.le_val(M.lower(x, s), x, T.lower_le(x, s, U32.is_lt(s, x), {==})), zero_as(x, i))

def move_two(+q: U32, +ahead: U32, +g: U32, +s: U32, +one: T.Le(T.val(M.above(ahead, g)), Nat.add(T.val(ahead), 32n)),
  +lo: Either<&2, &2, T.Le(Nat.add(T.val(M.above(ahead, g)), T.val(g)), Nat.add(T.val(ahead), 32n)), {M.above(ahead, g) == 0 : U32}>,
  y: Either<&2, &2, T.Le(Nat.add(T.val(M.above(M.above(ahead, g), q)), T.val(q)), Nat.add(T.val(M.above(ahead, g)), 32n)), M.Both({M.above(M.above(ahead, g), q) == 0 : U32}, T.Le(T.val(M.above(ahead, g)), T.val(q)))>) ->
    Move(q, ahead, g, M.lower(M.above(M.above(ahead, g), q), s)):
  match lo y:
    case +w Inr{z}:
      (i, k) = z
      Inr{zero_least(M.above(M.above(ahead, g), q), s, i)}
    case Inl{+k} Inl{+h}:
      Inl{'''+L('(q+x)+g <= a+64',[('b+q <= c+32','h'),('c+g <= a+32','k'),('x <= b','T.le_val(M.lower(M.above(M.above(ahead, g), q), s), M.above(M.above(ahead, g), q), T.lower_le(M.above(M.above(ahead, g), q), s, U32.is_lt(s, M.above(M.above(ahead, g), q)), {==}))')],dict(q='T.val(q)',x='T.val(M.lower(M.above(M.above(ahead, g), q), s))',g='T.val(g)',a='T.val(ahead)',b='T.val(M.above(M.above(ahead, g), q))',c='T.val(M.above(ahead, g))'))+'''}
    case Inr{+k} Inl{+h}:
      Inr{zero_least(M.above(M.above(ahead, g), q), s, zero_above(M.above(ahead, g), q, k))}

def move_is(+q: U32, +ahead: U32, +g: U32, +s: U32, +ta: T.Below(ahead, M.one())) -> Move(q, ahead, g, M.lower(M.above(M.above(ahead, g), q), s)):
  move_two(q, ahead, g, s, no_more(M.above(ahead, g), ahead, g, first_top(ahead, g, above_top(U32.is_lt(g, ahead), ahead, g, ta, {==}))), first_top(ahead, g, above_top(U32.is_lt(g, ahead), ahead, g, ta, {==})),
    above_top(U32.is_lt(q, M.above(ahead, g)), M.above(ahead, g), q, D.above_in(ahead, g, ta), {==}))

# So it stays at x or less, if it was, and the one ahead leaves it no more.
def held(+o: U32, +g: U32, +q: U32, +ahead: U32, +s: U32, +x: U32, +i: {M.one() == o : U32}, +j: {M.gap() == g : U32}, +cap: M.Yes(T.capped(x, x)), +top: T.Under(x, 1073741824), +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()),
  +hq: T.Below(q, x), +room: T.Le(Nat.add(T.val(ahead), 64n), Nat.add(T.val(x), T.val(g)))) -> T.Below(M.follow(q, ahead, s, M.one()), x):
  held_go(g, q, ahead, x, M.lower(M.above(M.above(ahead, M.gap()), q), s), cap, top, tq, hq, room, T.below_trans(M.lower(M.above(M.above(ahead, M.gap()), q), s), M.above(M.above(ahead, M.gap()), q), M.one(), T.lower_le(M.above(M.above(ahead, M.gap()), q), s, U32.is_lt(s, M.above(M.above(ahead, M.gap()), q)), {==}), D.above_in(M.above(ahead, M.gap()), q, D.above_in(ahead, M.gap(), ta))),
    (%j : Move(q, ahead, _, M.lower(M.above(M.above(ahead, M.gap()), q), s))
      move_is(q, ahead, M.gap(), s, ta)))
'''
o=o.replace('# ---- Two items and','''def zero_above(+a: U32, +q: U32, +i: {a == 0 : U32}) -> {M.above(a, q) == 0 : U32}:
  %Equal.sym(U32, a, 0, i) : {M.above(_, q) == 0 : U32}
  zero_pick(U32.is_lt(q, 0), q, {==})

# ---- Two items and''',1)
o=o.replace('def zero_above(','''def val_zero() -> T.Le(T.val(0), 0n):
  {==}

def zero_pick(b: Bool, +q: U32, +e: {U32.is_lt(q, 0) == b : Bool}) -> {M.pick(b, M.rounded((0 - q : U32)), 0) == 0 : U32}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({M.rounded((0 - q : U32)) == 0 : U32}, A.false_true(A.le_trans(1n, 1n+T.val(q), 0n, A.zero_le(T.val(q)), A.le_trans(1n+T.val(q), T.val(0), 0n, T.lt_val(q, 0, e), val_zero()))))

def zero_above(''',1)
o=o.replace('def move_is(','''def first_top(+a: U32, +b: U32, x: Either<&2, &2, T.Le(Nat.add(T.val(M.above(a, b)), T.val(b)), Nat.add(T.val(a), 32n)), M.Both({M.above(a, b) == 0 : U32}, T.Le(T.val(a), T.val(b)))>) ->
    Either<&2, &2, T.Le(Nat.add(T.val(M.above(a, b)), T.val(b)), Nat.add(T.val(a), 32n)), {M.above(a, b) == 0 : U32}>:
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      (z, w) = y
      Inr{z}

def move_is(''',1)
# drop the 'one' argument, unused
o=o.replace(' +one: T.Le(T.val(M.above(ahead, g)), Nat.add(T.val(ahead), 32n)),\n ','\n ').replace(' no_more(M.above(ahead, g), ahead, g, first_top(ahead, g, above_top(U32.is_lt(g, ahead), ahead, g, ta, {==}))),','')
o=o.replace('# So it stays at x or less','''# within(lower(r, one)) is at most r.
def cut_top(+r: U32, +x: U32, +h: T.Below(r, x)) -> T.Below(M.within(M.lower(r, M.one())), x):
  T.below_trans(M.within(M.lower(r, M.one())), M.lower(r, M.one()), x, T.within_le(M.lower(r, M.one())), T.below_trans(M.lower(r, M.one()), r, x, T.lower_le(r, M.one(), U32.is_lt(M.one(), r), {==}), h))

def held_go(+g: U32, +q: U32, +ahead: U32, +x: U32, +m: U32, +cap: M.Yes(T.capped(x, x)), +top: T.Under(x, 1073741824), +tq: T.Below(q, M.one()), +hq: T.Below(q, x), +room: T.Le(Nat.add(T.val(ahead), 64n), Nat.add(T.val(x), T.val(g))),
  +tm: T.Below(m, M.one()), mv: Move(q, ahead, g, m)) -> T.Below(M.within(M.lower(M.rounded((q + m : U32)), M.one())), x):
  match mv:
    case Inl{+h}:
      held_end(q, m, x, cap, top, '''+L('u <= x',[('u <= q+m','T.add_most(q, m, T.small(q, M.one(), tq, D.k1()), T.small(m, M.one(), tm, D.k1()))'),('(q+m)+g <= a+64','h'),('a+64 <= x+g','room')],dict(u='T.val((q + m : U32))',q='T.val(q)',m='T.val(m)',g='T.val(g)',a='T.val(ahead)',x='T.val(x)'))+''')
    case Inr{+h}:
      held_end(q, m, x, cap, top, '''+L('u <= x',[('u <= q+m','T.add_most(q, m, T.small(q, M.one(), tq, D.k1()), T.small(m, M.one(), tm, D.k1()))'),('m <= 0','h'),('q <= x','T.le_val(q, x, hq)')],dict(u='T.val((q + m : U32))',q='T.val(q)',m='T.val(m)',x='T.val(x)'))+''')

# So it stays at x or less''',1)
o=o.replace('def held_go(','''def held_end(+q: U32, +m: U32, +x: U32, +cap: M.Yes(T.capped(x, x)), +top: T.Under(x, 1073741824), +h: T.Le(T.val((q + m : U32)), T.val(x))) -> T.Below(M.within(M.lower(M.rounded((q + m : U32)), M.one())), x):
  +le = {T.val_le((q + m : U32), x, h) : T.Below((q + m : U32), x)}
  cut_top(M.rounded((q + m : U32)), x, T.rounded_under((q + m : U32), x, x, le, T.lt_of((q + m : U32), x, 1073741824, le, top), cap))

def held_go(''',1)
o=o.replace('# A free step, for the last items of a belt that is not full too.\n','# The second item q behind the one at p.\n')
open('roll2.bend','w').write(o)
