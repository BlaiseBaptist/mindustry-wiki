import sys; sys.path.insert(0,'/root/w/gen')
from lia import *
raw('''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as Ent
import ./FourBoard.bend as F
import ./FourMoves.bend as Fm
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Oven.bend as Ov
import ./Stock.bend as St
import ./Timing.bend as T

# The two silicon belts of the 24-tile print: what a smelter puts on its belt in
# one update, and that an empty belt takes it.

# ---- A belt ----

# Its items have deadlines, 5 visits apart; a belt with items is awake.
def Lane(+o: U32, +v: Nat, +s: F.Strip) -> Data:
  M.Both(Dr.Row(o, v, 5n, M.Silicon{}, F.s_due(s), F.s_load(s)), M.Both(T.Le(Dr.rear(F.s_due(s)), 1n+Dr.roof(Dr.many(F.s_due(s)), 12n, 5n)),
    M.Both(St.OneOf({Dr.many(F.s_due(s)) == 0n : Nat}, {F.s_nap(s) == 0n : Nat}), St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, T.Le(1n, Dr.rear(F.s_due(s)))))))

def lane_row(+o: U32, +v: Nat, +s: F.Strip, x: Lane(o, v, s)) -> Dr.Row(o, v, 5n, M.Silicon{}, F.s_due(s), F.s_load(s)):
  (a, (b, (c, d))) = x
  a

def lane_tall(+o: U32, +v: Nat, +s: F.Strip, x: Lane(o, v, s)) -> T.Le(Dr.rear(F.s_due(s)), 1n+Dr.roof(Dr.many(F.s_due(s)), 12n, 5n)):
  (a, (b, (c, d))) = x
  b

def lane_nap(+o: U32, +v: Nat, +s: F.Strip, x: Lane(o, v, s)) -> St.OneOf({Dr.many(F.s_due(s)) == 0n : Nat}, {F.s_nap(s) == 0n : Nat}):
  (a, (b, (c, d))) = x
  c

def lane_low(+o: U32, +v: Nat, +s: F.Strip, x: Lane(o, v, s)) -> St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, T.Le(1n, Dr.rear(F.s_due(s)))):
  (a, (b, (c, d))) = x
  d

# ---- An empty belt has room ----

def gap_of(side: Bool) -> U32:
  match side:
    case True{}:
      M.side_gap()
    case False{}:
      M.gap()

# A lead item at the end is past both gaps.
def past(+o: U32, +p: U32, +g: U32, +i: {M.one() == o : U32}, +n: T.Le(T.val(o), Nat.add(T.val(p), 0n)), +h: T.Le(T.val(p), T.val(g))) -> T.Below(M.one(), g):
  %Equal.sym(U32, M.one(), o, i) : T.Below(_, g)
  T.val_le(o, g, A.le_trans(T.val(o), T.val(p), T.val(g), (%A.add_zero(T.val(p)) : T.Le(T.val(o), _)
    n), h))

def shut_side(side: Bool, +low: U32, +g: U32, +eg: {gap_of(side) == g : U32}, +h: {M.open(low, side) == False{} : Bool}) -> T.Le(T.val(low), T.val(g)):
  match side:
    case True{}:
      T.nlt_val(g, low, (%eg : {U32.is_lt(_, low) == False{} : Bool}
        h))
    case False{}:
      A.le_trans(T.val(low), 1n+T.val(low), T.val(g), A.le_succ(T.val(low)), T.nle_val(g, low, (%eg : {U32.is_le(_, low) == False{} : Bool}
        h)))

def long(side: Bool, +g: U32, +eg: {gap_of(side) == g : U32}, +h: T.Below(M.one(), g)) -> Empty:
  match side:
    case True{}:
      A.false_true((%Equal.sym(U32, M.side_gap(), g, eg) : T.Below(M.one(), _)
        h))
    case False{}:
      A.false_true((%Equal.sym(U32, M.gap(), g, eg) : T.Below(M.one(), _)
        h))

def open_no(b: Bool, +load: M.Load, +y: U32, +low: U32, +some: {Fm.has(M.push(load, M.Silicon{}, y)) == True{} : Bool}, +h: {B.taken(B.belt_in(b && True{}, load, M.Silicon{}, y, low)) == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, got_no(M.push(load, M.Silicon{}, y), low, some, h))

def got_no(x: Maybe<&2, M.Load>, +low: U32, +some: {Fm.has(x) == True{} : Bool}, +h: {B.taken(B.belted(x, low)) == False{} : Bool}) -> Empty:
  match x:
    case None{}:
      A.false_true(some)
    case Some{l}:
      A.true_false(h)

# The belt let nothing in: then it isn't empty.
def refused(load: M.Load, d: Dr.Due, +o: U32, +v: Nat, +side: Bool, +g: U32, +eg: {gap_of(side) == g : U32}, +i: {M.one() == o : U32}, +row: Dr.Row(o, v, 5n, M.Silicon{}, d, load),
  +h: {B.taken(B.belt_in(M.open(Dr.lowest(load), side) && True{}, load, M.Silicon{}, M.entry(side), Dr.lowest(load))) == False{} : Bool}) -> T.Le(1n, Dr.rear(d)):
  match load d:
    case M.Empty{} D0:
      Empty.absurd(T.Le(1n, Dr.rear(D0)), empty_no(side, h))
    case M.One{+a, +p} Dr.D1{0n}:
      Empty.absurd(T.Le(1n, 0n), long(side, g, eg, past(o, p, g, i, Dr.item_near(o, v, M.Silicon{}, a, p, 0n, row),
        shut_side(side, p, g, eg, open_no(M.open(p, side), M.One{a, p}, M.entry(side), p, {==}, h)))))
    case M.One{+a, +p} Dr.D1{1n++e}:
      A.zero_le(e)
@@ROWS@@

def empty_no(side: Bool, +h: {B.taken(B.belt_in(M.open(M.one(), side) && True{}, M.Empty{}, M.Silicon{}, M.entry(side), M.one())) == False{} : Bool}) -> Empty:
  match side:
    case True{}:
      A.true_false(h)
    case False{}:
      A.true_false(h)

def refuse_low(+o: U32, +v: Nat, +side: Bool, +s: F.Strip, +i: {M.one() == o : U32}, +row: Dr.Row(o, v, 5n, M.Silicon{}, F.s_due(s), F.s_load(s)),
  +h: {B.taken(B.belt_in(M.open(F.s_low(s), side) && True{}, F.s_load(s), M.Silicon{}, M.entry(side), F.s_low(s))) == False{} : Bool},
  x: St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, T.Le(1n, Dr.rear(F.s_due(s))))) -> T.Le(1n, Dr.rear(F.s_due(s))):
  match x:
    case Inl{+e}:
      refused(F.s_load(s), F.s_due(s), o, v, side, gap_of(side), {==}, i, row, (%e : {B.taken(B.belt_in(M.open(_, side) && True{}, F.s_load(s), M.Silicon{}, M.entry(side), _)) == False{} : Bool}
        h))
    case Inr{r}:
      r

law refuses:
  for +o: U32
  for +v: Nat
  for +side: Bool
  for +s: F.Strip
  for +i: {M.one() == o : U32}
  for +la: Lane(o, v, s)
  for +h: {B.taken(B.belt_in(M.open(F.s_low(s), side) && True{}, F.s_load(s), M.Silicon{}, M.entry(side), F.s_low(s))) == False{} : Bool}
  T.Le(1n, Dr.rear(F.s_due(s)))

def refuses(o, v, side, s, i, la, h):
  refuse_low(o, v, side, s, i, lane_row(o, v, s, la), h, lane_low(o, v, s, la))

# ---- A smelter's silicon on its belt ----

# The belt was s0 and is s after n items. woke: it is on the list again.
def Filled(+o: U32, +v: Nat, n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({s == s0 : F.Strip}, {woke == False{} : Bool})
    case 1n++m:
      More(o, v, 1n+m, s0, s, woke)

def More(+o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool) -> Data:
  M.Both(Lane(o, v, s), M.Both({Dr.many(F.s_due(s)) == Nat.add(n, Dr.many(F.s_due(s0))) : Nat}, M.Both(T.Le(Dr.rear(F.s_due(s)), Nat.add(Nat.mul(15n, n), Dr.rear(F.s_due(s0)))),
    M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(s0) : Bool}))))

def more_of(+o: U32, +v: Nat, n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +some: T.Le(1n, n), +h: Filled(o, v, n, s0, s, woke)) -> More(o, v, n, s0, s, woke):
  match n:
    case 0n:
      Empty.absurd(More(o, v, 0n, s0, s, woke), A.false_true(some))
    case 1n+m:
      h
''')
MAC['Lane']=(['o','v','s'],'Opaque')
# numbers of one more item
lemma('grew','f e c: Nat',[('g','St.OneOf(T.Le(f, 13n), T.Le(f, Nat.add(e, 5n)))')],'T.Le(f, Nat.add(15n, e))')
lemma('grew_more','m f e e0: Nat',[('g','T.Le(f, Nat.add(15n, e))'),('h','T.Le(e, Nat.add(Nat.mul(15n, m), e0))')],'T.Le(f, Nat.add(Nat.mul(15n, 1n+m), e0))')
lemma('many_more','m a b c: Nat',[('g','{a == 1n+b : Nat}'),('h','{b == Nat.add(m, c) : Nat}')],'{a == Nat.add(1n+m, c) : Nat}')
raw('''
def either(+a: Nat, +b: Nat, +e: Nat, x: Ent.Grown(5n, 12n, e, a)) -> T.Le(a, Nat.add(15n, e)):
  match x:
    case Inl{h}:
      grew(a, e, 0n, Inl{h})
    case Inr{h}:
      grew(a, e, 0n, Inr{h})

def Next(+o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +hb: Nat, +todo: +List<Nat>, +next: M.Load) -> Data:
  Sigma<&2, &2, Bool, +again => M.Both({M.wake(Fm.wakes(s), hb, M.wake(woke, hb, todo)) == M.wake(again, hb, todo) : +List<Nat>}, Filled(o, v, 1n+n, s0, Fm.fuller(s, next), again))>

def one_long(+a: Nat, +g: T.Le(13n, a)) -> T.Le(1n, a):
  A.le_trans(1n, 13n, a, {==}, g)

def added_long(d: Dr.Due, +c: Nat, +j: Nat, +le: T.Le(Dr.many(Ent.added(d, c, j)), 3n), +m: {Dr.many(Ent.added(d, c, j)) == 1n+Dr.many(d) : Nat}) -> T.Le(1n+j, Dr.rear(Ent.added(d, c, j))):
  match d:
    case Dr.D0{}:
      A.le_refl(1n+j)
    case Dr.D1{+e}:
      Ent.over_a(1n+j, Nat.add(e, c), Ent.greater_of(Nat.is_le(1n+j, Nat.add(e, c)), 1n+j, Nat.add(e, c), {==}))
    case Dr.D2{+e, +f}:
      Ent.over_a(1n+j, Nat.add(f, c), Ent.greater_of(Nat.is_le(1n+j, Nat.add(f, c)), 1n+j, Nat.add(f, c), {==}))
    case Dr.D3{+e, +f, +h}:
      Empty.absurd(T.Le(1n+j, h), A.false_true(A.le_of_eq(4n, 3n, Equal.sym(Nat, 3n, 4n, m))))

def many_most(d: Dr.Due) -> T.Le(Dr.many(d), 3n):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, h}:
      {==}

def new_lane(+o: U32, +v: Nat, +s: F.Strip, +next: M.Load, e: Ent.Entered(o, v, 5n, 12n, M.Silicon{}, F.s_due(s), next)) -> Lane(o, v, Fm.fuller(s, next)):
  (+row, (+m, (+tall, g))) = e
  (row, (tall, (Inr{{==}}, Inr{one_long(Dr.rear(Ent.added(F.s_due(s), 5n, 12n)), added_long(F.s_due(s), 5n, 12n, many_most(Ent.added(F.s_due(s), 5n, 12n)), m))})))

def new_many(+o: U32, +v: Nat, +s: F.Strip, +next: M.Load, e: Ent.Entered(o, v, 5n, 12n, M.Silicon{}, F.s_due(s), next)) -> {Dr.many(Ent.added(F.s_due(s), 5n, 12n)) == 1n+Dr.many(F.s_due(s)) : Nat}:
  (row, (m, (tall, g))) = e
  m

def new_rear(+o: U32, +v: Nat, +s: F.Strip, +next: M.Load, e: Ent.Entered(o, v, 5n, 12n, M.Silicon{}, F.s_due(s), next)) -> T.Le(Dr.rear(Ent.added(F.s_due(s), 5n, 12n)), Nat.add(15n, Dr.rear(F.s_due(s)))):
  (row, (m, (tall, g))) = e
  either(Dr.rear(Ent.added(F.s_due(s), 5n, 12n)), 0n, Dr.rear(F.s_due(s)), g)

def put_first(+o: U32, +v: Nat, +s: F.Strip, +hb: Nat, +todo: +List<Nat>, +next: M.Load, +e: Ent.Entered(o, v, 5n, 12n, M.Silicon{}, F.s_due(s), next)) -> Next(o, v, 0n, s, s, False{}, hb, todo, next):
  (Fm.wakes(s), ({==}, (new_lane(o, v, s, next, e), (new_many(o, v, s, next, e), (new_rear(o, v, s, next, e), ({==}, {==}))))))

def put_again(+o: U32, +v: Nat, +m: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +hb: Nat, +todo: +List<Nat>, +next: M.Load, +e: Ent.Entered(o, v, 5n, 12n, M.Silicon{}, F.s_due(s), next), h: More(o, v, 1n+m, s0, s, woke)) ->
    Next(o, v, 1n+m, s0, s, woke, hb, todo, next):
  (la, (+mn, (+re, (+nz, wk)))) = h
  (woke, ((%Equal.sym(Nat, F.s_nap(s), 0n, nz) : {M.wake(Nat.is_eq(_, 60n), hb, M.wake(woke, hb, todo)) == M.wake(woke, hb, todo) : +List<Nat>}
      {==}), (new_lane(o, v, s, next, e), (many_more(1n+m, Dr.many(Ent.added(F.s_due(s), 5n, 12n)), Dr.many(F.s_due(s)), Dr.many(F.s_due(s0)), new_many(o, v, s, next, e), mn),
        (grew_more(1n+m, Dr.rear(Ent.added(F.s_due(s), 5n, 12n)), Dr.rear(F.s_due(s)), Dr.rear(F.s_due(s0)), new_rear(o, v, s, next, e), re), ({==}, wk))))))

def more_lane(+o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: More(o, v, n, s0, s, woke)) -> Lane(o, v, s):
  (la, x) = h
  la

def put(+o: U32, +v: Nat, n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +hb: Nat, +todo: +List<Nat>, +next: M.Load, +y: U32, +wide: Dr.Wide(o, v, 5n, 12n), +ty: T.Below(y, M.one()), +la: Lane(o, v, s0),
  +h: Filled(o, v, n, s0, s, woke), +in: {M.push(F.s_load(s), M.Silicon{}, y) == Some{next} : Maybe<&2, M.Load>}) -> Next(o, v, n, s0, s, woke, hb, todo, next):
  match n:
    case 0n:
      +es = {M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, h) : {s == s0 : F.Strip}}
      +ew = {M.snd({s == s0 : F.Strip}, {woke == False{} : Bool}, h) : {woke == False{} : Bool}}
      %Equal.sym(Bool, woke, False{}, ew) : Next(o, v, 0n, s0, s, _, hb, todo, next)
      %es : Next(o, v, 0n, _, s, False{}, hb, todo, next)
      +ls = {(%Equal.sym(F.Strip, s, s0, es) : Lane(o, v, _)
        la) : Lane(o, v, s)}
      put_first(o, v, s, hb, todo, next, Ent.enter_is(F.s_load(s), F.s_due(s), next, o, v, 5n, 12n, M.Silicon{}, y, wide, ty, lane_row(o, v, s, ls), lane_tall(o, v, s, ls), in))
    case 1n++m:
      +ls = {more_lane(o, v, 1n+m, s0, s, woke, h) : Lane(o, v, s)}
      put_again(o, v, m, s0, s, woke, hb, todo, next, Ent.enter_is(F.s_load(s), F.s_due(s), next, o, v, 5n, 12n, M.Silicon{}, y, wide, ty, lane_row(o, v, s, ls), lane_tall(o, v, s, ls), in), h)

# ---- For Oven.bend: the smelter w, its board and what is still to visit ----

type Hand is Data:
  Hand{t: M.Timing, l: B.Luck, b: F.Beat, k: B.Tick, w: F.Who, z: F.Z, todo: +List<Nat>, o: U32, v: Nat}

def oven_of(h: Hand) -> Ov.Oven:
  match h:
    case Hand{+t, +l, b, k, +w, z, todo, o, v}:
      Ov.Oven{F.parts(t, l), k, F.who_at(w), F.near(l, F.who_at(w), F.base_of(w))}

# The board after n silicon of w's went to its belt.
def put_on(+w: F.Who, +s: F.Strip, +g1: B.Sides, +g2: B.Sides, +z: F.Z) -> F.Z:
  F.set_lane(F.half_of(w), s, F.with_flips(g1, g2, z))

def GaveAt(+b: F.Beat, +w: F.Who, +z: F.Z, +todo: +List<Nat>, +o: U32, +v: Nat, +n: Nat, +r: B.Work) -> Data:
  M.Both(M.Both(Dr.Wide(o, v, 5n, 12n), Lane(o, v, Fm.my_lane(w, z))),
    Sigma<&2, &2, F.Strip, +s => Sigma<&2, &2, Bool, +woke => Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 =>
      M.Both({r == F.work_at(b, put_on(w, s, g1, g2, z), M.wake(woke, Fm.lane_no(w), todo)) : B.Work}, Filled(o, v, n, Fm.my_lane(w, z), s, woke))>>>>)

def Gave(h: Hand, +n: Nat, +r: B.Work) -> Data:
  match h:
    case Hand{t, l, +b, k, +w, +z, +todo, +o, +v}:
      GaveAt(b, w, z, todo, o, v, n, r)

def lane_put(w: F.Who, +s: F.Strip, +g1: B.Sides, +g2: B.Sides, +z: F.Z) -> {Fm.my_lane(w, put_on(w, s, g1, g2, z)) == s : F.Strip}:
  match w:
@@4same@@

def put_put(w: F.Who, +s: F.Strip, +r: F.Strip, +g1: B.Sides, +g2: B.Sides, +h1: B.Sides, +h2: B.Sides, +z: F.Z) ->
    {F.set_lane(F.half_of(w), r, F.with_flips(h1, h2, put_on(w, s, g1, g2, z))) == put_on(w, r, h1, h2, z) : F.Z}:
  match w:
@@4same@@

def ty_of(side: Bool) -> T.Below(M.entry(side), M.one()):
  match side:
    case True{}:
      {==}
    case False{}:
      {==}

def gave_put(+b: F.Beat, +w: F.Who, +z: F.Z, +todo: +List<Nat>, +o: U32, +v: Nat, +n: Nat, +s: F.Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +h1: B.Sides, +h2: B.Sides, +next: M.Load, +r: B.Work,
  +wl: M.Both(Dr.Wide(o, v, 5n, 12n), Lane(o, v, Fm.my_lane(w, z))),
  +e: {r == F.work_at(b, put_on(w, Fm.fuller(s, next), h1, h2, z), M.wake(Fm.wakes(s), Fm.lane_no(w), M.wake(woke, Fm.lane_no(w), todo))) : B.Work}, x: Next(o, v, n, Fm.my_lane(w, z), s, woke, Fm.lane_no(w), todo, next)) ->
    GaveAt(b, w, z, todo, o, v, 1n+n, r):
  (+again, y) = x
  (+q, f) = y
  (wl, (Fm.fuller(s, next), (again, (h1, (h2, ((%q : {r == F.work_at(b, put_on(w, Fm.fuller(s, next), h1, h2, z), _) : B.Work}
    e), f))))))

def gave_in(+b: F.Beat, +w: F.Who, +z: F.Z, +todo: +List<Nat>, +o: U32, +v: Nat, +n: Nat, +s: F.Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +r: B.Work,
  +wl: M.Both(Dr.Wide(o, v, 5n, 12n), Lane(o, v, Fm.my_lane(w, z))), +h: Filled(o, v, n, Fm.my_lane(w, z), s, woke),
  x: Fm.SiliconIn(w, b, put_on(w, s, g1, g2, z), M.wake(woke, Fm.lane_no(w), todo), r)) -> GaveAt(b, w, z, todo, o, v, 1n+n, r):
  (+next, x1) = x
  (+h1, x2) = x1
  (+h2, x3) = x2
  (+in, e) = x3
  +ls = {lane_put(w, s, g1, g2, z) : {Fm.my_lane(w, put_on(w, s, g1, g2, z)) == s : F.Strip}}
  +in2 = {(%ls : {M.push(F.s_load(_), M.Silicon{}, M.entry(F.side_of(w))) == Some{next} : Maybe<&2, M.Load>}
    in) : {M.push(F.s_load(s), M.Silicon{}, M.entry(F.side_of(w))) == Some{next} : Maybe<&2, M.Load>}}
  +e1 = {(%ls : {r == F.work_at(b, F.set_lane(F.half_of(w), Fm.fuller(_, next), F.with_flips(h1, h2, put_on(w, s, g1, g2, z))), M.wake(Fm.wakes(_), Fm.lane_no(w), M.wake(woke, Fm.lane_no(w), todo))) : B.Work}
    e) : {r == F.work_at(b, F.set_lane(F.half_of(w), Fm.fuller(s, next), F.with_flips(h1, h2, put_on(w, s, g1, g2, z))), M.wake(Fm.wakes(s), Fm.lane_no(w), M.wake(woke, Fm.lane_no(w), todo))) : B.Work}}
  gave_put(b, w, z, todo, o, v, n, s, woke, g1, g2, h1, h2, next, r, wl,
    (%put_put(w, s, Fm.fuller(s, next), g1, g2, h1, h2, z) : {r == F.work_at(b, _, M.wake(Fm.wakes(s), Fm.lane_no(w), M.wake(woke, Fm.lane_no(w), todo))) : B.Work}
      e1),
    put(o, v, n, Fm.my_lane(w, z), s, woke, Fm.lane_no(w), todo, next, M.entry(F.side_of(w)), M.fst(Dr.Wide(o, v, 5n, 12n), Lane(o, v, Fm.my_lane(w, z)), wl), ty_of(F.side_of(w)), M.snd(Dr.Wide(o, v, 5n, 12n), Lane(o, v, Fm.my_lane(w, z)), wl), h, in2))

def gave_valves(h: Hand, +n: Nat, +r: B.Work, +g: Gave(h, n, r)) -> Mo.Valves(Ov.parts_of(oven_of(h)), B.cells_of(r)):
  match h:
    case Hand{+t, +l, +b, +k, +w, +z, +todo, +o, +v}:
      valves_go(t, l, b, w, z, todo, o, v, n, r, g)

def valves_go(+t: M.Timing, +l: B.Luck, +b: F.Beat, +w: F.Who, +z: F.Z, +todo: +List<Nat>, +o: U32, +v: Nat, +n: Nat, +r: B.Work, g: GaveAt(b, w, z, todo, o, v, n, r)) -> Mo.Valves(F.parts(t, l), B.cells_of(r)):
  (wl, (+s, (+woke, (+g1, (+g2, (+e, f)))))) = g
  %Equal.sym(B.Work, r, F.work_at(b, put_on(w, s, g1, g2, z), M.wake(woke, Fm.lane_no(w), todo)), e) : Mo.Valves(F.parts(t, l), B.cells_of(_))
  F.valves(t, l, b, put_on(w, s, g1, g2, z))

def pass_put(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: F.Who, +z: F.Z, +todo: +List<Nat>, +o: U32, +v: Nat, +n: Nat, +q: B.Work, +r: B.Work, +s: F.Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides,
  +wl: M.Both(Dr.Wide(o, v, 5n, 12n), Lane(o, v, Fm.my_lane(w, z))), +e: {q == F.work_at(b, put_on(w, s, g1, g2, z), M.wake(woke, Fm.lane_no(w), todo)) : B.Work}, +f: Filled(o, v, n, Fm.my_lane(w, z), s, woke),
  x: Ov.Sends(Ov.Oven{F.parts(t, l), k, F.who_at(w), F.near(l, F.who_at(w), F.base_of(w))}, q, r)) -> GaveAt(b, w, z, todo, o, v, 1n+n, r):
  (+y, x1) = x
  (near, x2) = x1
  gave_in(b, w, z, todo, o, v, n, s, woke, g1, g2, r, wl, f, Fm.silicon_lands(w, t, l, b, put_on(w, s, g1, g2, z), M.wake(woke, Fm.lane_no(w), todo), k, y, r, near,
    (%e : Mo.Landing(F.parts(t, l), k, M.Silicon{}, Mo.beyond(F.parts(t, l), B.plain(F.who_at(w)), M.Silicon{}, y), _, r)
      x2)))

def pass_go(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: F.Who, +z: F.Z, +todo: +List<Nat>, +o: U32, +v: Nat, +n: Nat, +q: B.Work, +r: B.Work, g: GaveAt(b, w, z, todo, o, v, n, q),
  x: Ov.Sends(Ov.Oven{F.parts(t, l), k, F.who_at(w), F.near(l, F.who_at(w), F.base_of(w))}, q, r)) -> GaveAt(b, w, z, todo, o, v, 1n+n, r):
  (+wl, (+s, (+woke, (+g1, (+g2, (+e, f)))))) = g
  pass_put(t, l, b, k, w, z, todo, o, v, n, q, r, s, woke, g1, g2, wl, e, f, x)

def gave_pass(h: Hand, +n: Nat, +q: B.Work, +r: B.Work, +g: Gave(h, n, q), x: Ov.Sends(oven_of(h), q, r)) -> Gave(h, 1n+n, r):
  match h:
    case Hand{+t, +l, +b, +k, +w, +z, +todo, +o, +v}:
      pass_go(t, l, b, k, w, z, todo, o, v, n, q, r, g, x)

def gave_none(+b: F.Beat, +w: F.Who, +z: F.Z, +todo: +List<Nat>, +o: U32, +v: Nat, +wide: Dr.Wide(o, v, 5n, 12n), +la: Lane(o, v, Fm.my_lane(w, z))) -> GaveAt(b, w, z, todo, o, v, 0n, F.work_at(b, z, todo)):
  ((wide, la), (Fm.my_lane(w, z), (False{}, (F.z_f1(z), (F.z_f2(z), (put_same(w, b, z, todo), ({==}, {==})))))))
''')
import itertools
s=''.join(OUT)
s=s.replace('@@4same@@','\n'.join(f'    case F.{w}{{}}:\n      {{==}}' for w in 'ACDE'))
loads=[('M.Empty{}',0),('M.One{+a, +p}',1),('M.Two{+a, +p, +b, +q}',2),('M.Three{+a, +p, +b, +q, +k, +r}',3)]
dues=[('Dr.D0{}',0),('Dr.D1{+e}',1),('Dr.D2{+e, +f}',2),('Dr.D3{+e, +f, +h}',3)]
r=''
s=s.replace('''    case M.Empty{} D0:
      Empty.absurd(T.Le(1n, Dr.rear(D0)), empty_no(side, h))
''','''    case M.Empty{} Dr.D0{}:
      Empty.absurd(T.Le(1n, 0n), empty_no(side, h))
''')
for (l,i),(d,j) in itertools.product(loads,dues):
    if i==j and i<2: continue
    D=d.replace('+',''); 
    if d=='Dr.D3{+e, +f, +h}': d='Dr.D3{+e, +f, +m}'; D='Dr.D3{e, f, m}'
    if i==j==2: pr='A.le_trans(1n, Nat.add(e, 5n), f, five(e), Dr.gap2(o, v, 5n, M.Silicon{}, a, p, b, q, e, f, row))'
    elif i==j==3: pr='A.le_trans(1n, Nat.add(f, 5n), m, five(f), Dr.gap3b(o, v, 5n, M.Silicon{}, a, p, b, q, k, r, e, f, m, row))'
    else: pr=f'Empty.absurd(T.Le(1n, Dr.rear({D})), row)'
    r+=f'    case {l} {d}:\n      {pr}\n'
s=s.replace('@@ROWS@@\n',r)
i=s.index('# The belt let nothing in'); 
s=s[:i]+'''def five(+e: Nat) -> T.Le(1n, Nat.add(e, 5n)):
  T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{5n}}}, [], [e], Unit{}, {==})

'''+s[i:]
s=s.replace('def gave_none(','''def put_same(w: F.Who, +b: F.Beat, +z: F.Z, +todo: +List<Nat>) -> {F.work_at(b, z, todo) == F.work_at(b, put_on(w, Fm.my_lane(w, z), F.z_f1(z), F.z_f2(z), z), M.wake(False{}, Fm.lane_no(w), todo)) : B.Work}:
  match w:
'''+'\n'.join(f'    case F.{w}{{}}:\n      {{==}}' for w in 'ACDE')+'\n\ndef gave_none(')
s=s.replace('def got_no(','''def got_no(''')
s=s.replace('Fm.has(','has(').replace('# A lead item at the end','''def has(x: Maybe<&2, M.Load>) -> Bool:
  match x:
    case None{}:
      False{}
    case Some{l}:
      True{}

# A lead item at the end''')
# definition order
def order(s,later,earlier):
    a=s.index('def '+later+'('); e=s.index('\n\n',a)+2; blk=s[a:e]; s=s[:a]+s[e:]; i=s.index('def '+earlier+'('); return s[:i]+blk+s[i:]
s=order(s,'got_no','open_no')
i=s.index('# The belt let nothing in'); a=s.index('def empty_no('); e=s.index('\n\n',a)+2; b=s[a:e]; s=s[:a]+s[e:]; s=s[:i]+b+s[i:]
i=s.index('# The belt was s0'); a=s.index('def More('); e=s.index('\n\n',a)+2; b=s[a:e]; s=s[:a]+s[e:]; s=s[:i]+b+s[i:]
s=order(s,'valves_go','gave_valves')
open('/home/user/mindustry-wiki/model/FourBelt.bend','w').write(s)
