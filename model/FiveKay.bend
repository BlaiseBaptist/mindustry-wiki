import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveBoard.bend as P
import ./FiveGive.bend as Fg
import ./FiveRoll.bend as Fr
import ./FiveShip.bend as Sh
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Order.bend as Or
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# One visit of the coal belt of the print with five smelters. The gate gives each
# coal to L while L has room, then to H. The belt moves on, or both are full.

# As FiveLanes.Gear, for a titanium belt.
type Gear is Data:
  Gear{o: U32, g: U32, s: U32, v: Nat}

def d_o(q: Gear) -> U32:
  match q:
    case Gear{o, g, s, v}:
      o

def d_g(q: Gear) -> U32:
  match q:
    case Gear{o, g, s, v}:
      g

def d_s(q: Gear) -> U32:
  match q:
    case Gear{o, g, s, v}:
      s

def d_v(q: Gear) -> Nat:
  match q:
    case Gear{o, g, s, v}:
      v

def Fit(+q: Gear) -> Data:
  M.Both({d_s(q) == 43003360 : U32}, M.Both(Dr.Speed(d_o(q), d_g(q), d_s(q), d_v(q), 5n), Dr.Wide(d_o(q), d_v(q), 5n, 12n)))

# Coal with deadlines 5 visits apart; a belt with coal is awake.
def Lane(+q: Gear, +s: F.Strip) -> Data:
  M.Both(Dr.Row(d_o(q), d_v(q), 5n, M.Coal{}, F.s_due(s), F.s_load(s)), T.Le(Dr.rear(F.s_due(s)), 1n+Dr.roof(Dr.many(F.s_due(s)), 12n, 5n)))

# ---- Coal for L and H ----

def takes(+z: F.Z) -> Bool:
  Fg.room(En.Coal{}, F.L{}, z) || Fg.room(En.Coal{}, F.H{}, z)

def one_coal(+z: F.Z) -> F.Z:
  Fg.either(Fg.room(En.Coal{}, F.L{}, z), Fg.fed(En.Coal{}, F.L{}, z), Fg.fed(En.Coal{}, F.H{}, z))

# n coal, one after the other.
def pour(n: Nat, +z: F.Z) -> F.Z:
  match n:
    case 0n:
      z
    case 1n+m:
      one_coal(pour(m, z))

# There was room for each.
def Fits(n: Nat, +z: F.Z) -> Data:
  match n:
    case 0n:
      Unit
    case 1n++m:
      M.Both(Fits(m, z), {takes(pour(m, z)) == True{} : Bool})

type Here is Data:
  Here{t: M.Timing, l: B.Luck, b: F.Beat, k: B.Tick, z: F.Z, rest: +List<Nat>}

def site(h: Here) -> Dr.Site:
  match h:
    case Here{t, l, b, k, z, rest}:
      Dr.Site{P.parts(t, l), k, 13n, Some{11n}, Game.South{}, M.Coal{}}

def now(+h: Here, +n: Nat) -> B.Work:
  match h:
    case Here{t, l, b, k, +z, rest}:
      F.work_at(b, pour(n, z), rest)

def z_of(h: Here) -> F.Z:
  match h:
    case Here{t, l, b, k, z, rest}:
      z

def full(+h: Here) -> Nat:
  Dr.many(F.s_due(F.z_k(z_of(h))))

# n coal are left on the belt.
def Poured(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +g => M.Both({w == now(h, g) : B.Work}, M.Both({Nat.add(g, n) == full(h) : Nat}, Fits(g, z_of(h))))>

def gives_is(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +y: F.Z, +rest: +List<Nat>) ->
    {Fr.gives(site(Here{t, l, b, k, z, rest}), F.work_at(b, y, rest)) == B.sent(Fg.takes(t, l, b, y, 11n, Game.South{}, Fg.on_belt(13n), M.Coal{}), P.parts(t, l), k, Some{11n}, Game.South{}, Fg.on_belt(13n), M.Coal{}, F.work_at(b, y, rest)) : Maybe<&2, B.Work>}:
  {==}

def Answer(+b: F.Beat, +y: F.Z, +rest: +List<Nat>, ok: Bool) -> Maybe<&2, B.Work>:
  match ok:
    case True{}:
      Some{F.work_at(b, one_coal(y), rest)}
    case False{}:
      None{}

def sent_is(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +y: F.Z, +rest: +List<Nat>, ok: Bool, +e: {takes(y) == ok : Bool}) ->
    {B.sent(ok, P.parts(t, l), k, Some{11n}, Game.South{}, Fg.on_belt(13n), M.Coal{}, F.work_at(b, y, rest)) == Answer(b, y, rest, ok) : Maybe<&2, B.Work>}:
  match ok:
    case True{}:
      Equal.cong(B.Work, Maybe<&2, B.Work>, w => Some{w}, Fg.hands(t, l, k, b, y, rest, 11n, Game.South{}, Fg.on_belt(13n), M.Coal{}), F.work_at(b, one_coal(y), rest), Fg.coal_in_hands(t, l, b, k, rest, y, e))
    case False{}:
      {==}

def gives_at(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +y: F.Z, +rest: +List<Nat>) ->
    {Fr.gives(site(Here{t, l, b, k, z, rest}), F.work_at(b, y, rest)) == Answer(b, y, rest, takes(y)) : Maybe<&2, B.Work>}:
  %Equal.sym(Maybe<&2, B.Work>, Fr.gives(site(Here{t, l, b, k, z, rest}), F.work_at(b, y, rest)), B.sent(Fg.takes(t, l, b, y, 11n, Game.South{}, Fg.on_belt(13n), M.Coal{}), P.parts(t, l), k, Some{11n}, Game.South{}, Fg.on_belt(13n), M.Coal{}, F.work_at(b, y, rest)), gives_is(t, l, b, k, z, y, rest)) :
    {_ == Answer(b, y, rest, takes(y)) : Maybe<&2, B.Work>}
  %Equal.sym(Bool, Fg.takes(t, l, b, y, 11n, Game.South{}, Fg.on_belt(13n), M.Coal{}), takes(y), Fg.coal_in_takes(t, l, b, y)) :
    {B.sent(_, P.parts(t, l), k, Some{11n}, Game.South{}, Fg.on_belt(13n), M.Coal{}, F.work_at(b, y, rest)) == Answer(b, y, rest, takes(y)) : Maybe<&2, B.Work>}
  sent_is(t, l, b, k, y, rest, takes(y), {==})

def answer(h: Here, +g: Nat) -> Maybe<&2, B.Work>:
  match h:
    case Here{t, l, b, k, +z, rest}:
      Answer(b, pour(g, z), rest, takes(pour(g, z)))

def answers(h: Here, +g: Nat) -> {Fr.gives(site(h), now(h, g)) == answer(h, g) : Maybe<&2, B.Work>}:
  match h:
    case Here{+t, +l, +b, +k, +z, +rest}:
      gives_at(t, l, b, k, z, pour(g, z), rest)

def yes_of(+b: F.Beat, +y: F.Z, +rest: +List<Nat>, +v: B.Work, ok: Bool, +e: {Answer(b, y, rest, ok) == Some{v} : Maybe<&2, B.Work>}) -> M.Both({ok == True{} : Bool}, {v == F.work_at(b, one_coal(y), rest) : B.Work}):
  match ok:
    case True{}:
      ({==}, Equal.sym(B.Work, F.work_at(b, one_coal(y), rest), v, Equal.cong(Maybe<&2, B.Work>, B.Work, m => Sh.some_of(v, m), Some{F.work_at(b, one_coal(y), rest)}, Some{v}, e)))
    case False{}:
      Empty.absurd(M.Both({False{} == True{} : Bool}, {v == F.work_at(b, one_coal(y), rest) : B.Work}), A.false_true(Equal.cong(Maybe<&2, B.Work>, Bool, m => Sh.is_some(m), None{}, Some{v}, e)))

def yes_at(h: Here, +g: Nat, +v: B.Work, +e: {answer(h, g) == Some{v} : Maybe<&2, B.Work>}) -> M.Both({takes(pour(g, z_of(h))) == True{} : Bool}, {v == now(h, 1n+g) : B.Work}):
  match h:
    case Here{+t, +l, +b, +k, +z, +rest}:
      yes_of(b, pour(g, z), rest, v, takes(pour(g, z)), e)

def no_of(+b: F.Beat, +y: F.Z, +rest: +List<Nat>, ok: Bool, +e: {Answer(b, y, rest, ok) == None{} : Maybe<&2, B.Work>}) -> {ok == False{} : Bool}:
  match ok:
    case True{}:
      Equal.cong(Maybe<&2, B.Work>, Bool, m => Sh.is_some(m), Some{F.work_at(b, one_coal(y), rest)}, None{}, e)
    case False{}:
      {==}

def no_at(h: Here, +g: Nat, +e: {answer(h, g) == None{} : Maybe<&2, B.Work>}) -> {takes(pour(g, z_of(h))) == False{} : Bool}:
  match h:
    case Here{+t, +l, +b, +k, +z, +rest}:
      no_of(b, pour(g, z), rest, takes(pour(g, z)), e)

def answer_eq(+h: Here, +g: Nat, +w: B.Work, +r: Maybe<&2, B.Work>, +e: {w == now(h, g) : B.Work}, +l: {Fr.gives(site(h), w) == r : Maybe<&2, B.Work>}) -> {answer(h, g) == r : Maybe<&2, B.Work>}:
  %answers(h, g) : {_ == r : Maybe<&2, B.Work>}
  (%e : {Fr.gives(site(h), _) == r : Maybe<&2, B.Work>}
    l)

def pass_at(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +g: Nat, +e: {w == now(h, g) : B.Work}, +q: {Nat.add(g, 1n+n) == full(h) : Nat}, +f: Fits(g, z_of(h)), +l: Fr.Passes(site(h), w, v)) -> Poured(h, n, v):
  +y = {yes_at(h, g, v, answer_eq(h, g, w, Some{v}, e, l)) : M.Both({takes(pour(g, z_of(h))) == True{} : Bool}, {v == now(h, 1n+g) : B.Work})}
  (1n+g, (M.snd({takes(pour(g, z_of(h))) == True{} : Bool}, {v == now(h, 1n+g) : B.Work}, y), (Sh.one_sold(g, n, full(h), q), (f, M.fst({takes(pour(g, z_of(h))) == True{} : Bool}, {v == now(h, 1n+g) : B.Work}, y)))))

def pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: Poured(h, 1n+n, w), +l: Fr.Passes(site(h), w, v)) -> Poured(h, n, v):
  (+g, i1) = i
  (e, i2) = i1
  (q, f) = i2
  pass_at(h, n, w, v, g, e, q, f, l)

# ---- What a visit leaves ----

def off(+s: F.Strip) -> Bool:
  Nat.is_eq(F.s_nap(s), 60n)

def after(+z: F.Z, +s: F.Strip, +g: Nat) -> F.Z:
  F.set_done(Sh.done_of(off(s), 13n, F.z_done(z)), F.set_lane(F.Kay{}, s, pour(g, z)))

# s0: the belt before, s: after g coal went.
def Moves(+q: Gear, +z: F.Z, +s0: F.Strip, +s: F.Strip, +g: Nat) -> Data:
  M.Both(Dr.Row(d_o(q), d_v(q), 5n, M.Coal{}, F.s_due(s), F.s_load(s)), M.Both({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, M.Both(T.Le(Dr.rear(F.s_due(s)), Dr.roof(Dr.many(F.s_due(s)), 12n, 5n)),
    M.Both({Nat.add(g, Dr.many(F.s_due(s))) == Dr.many(F.s_due(s0)) : Nat}, M.Both(Fits(g, z),
      St.OneOf(M.Both({Dr.many(F.s_due(s0)) == 0n : Nat}, {F.s_nap(s) == M.doze(Nat.is_lt(F.s_nap(s0), 60n), F.s_nap(s0)) : Nat}), M.Both(M.Both(T.Le(1n, Dr.many(F.s_due(s0))), {F.s_nap(s) == 0n : Nat}),
        St.OneOf(M.Both(T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(s0)))), Dr.Alive(F.s_due(s))),
          M.Both({F.s_due(s) == Dr.jam(F.s_due(s), 5n, 12n) : Dr.Due}, M.Both(T.Le(1n, Dr.many(F.s_due(s))), {takes(pour(g, z)) == False{} : Bool}))))))))))

def Coals(+q: Gear, +h: Here, +r: B.Work) -> Data:
  match h:
    case Here{t, l, +b, k, +z, +rest}:
      Sigma<&2, &2, F.Strip, +s => Sigma<&2, &2, Nat, +g => M.Both({r == F.work_at(b, after(z, s, g), Sh.todo_of(off(s), rest)) : B.Work}, Moves(q, z, F.z_k(z), s, g))>>

def done_one(+y: F.Z, ok: Bool) -> {F.z_done(Fg.either(ok, Fg.fed(En.Coal{}, F.L{}, y), Fg.fed(En.Coal{}, F.H{}, y))) == F.z_done(y) : +List<Nat>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def done_same(n: Nat, +z: F.Z) -> {F.z_done(pour(n, z)) == F.z_done(z) : +List<Nat>}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      Equal.trans(+List<Nat>, F.z_done(one_coal(pour(m, z))), F.z_done(pour(m, z)), F.z_done(z), done_one(pour(m, z), Fg.room(En.Coal{}, F.L{}, pour(m, z))), done_same(m, z))

def set_at(gone: Bool, +b: F.Beat, +y: F.Z, +rest: +List<Nat>, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due) ->
    {B.requeue(gone, B.Belt{load, low, nap}, 13n, F.work_at(b, y, rest)) == F.work_at(b, F.set_done(Sh.done_of(gone, 13n, F.z_done(y)), F.set_lane(F.Kay{}, F.Strip{load, low, nap, d}, y)), Sh.todo_of(gone, rest)) : B.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def set(+gone: Bool, +b: F.Beat, +z: F.Z, +g: Nat, +rest: +List<Nat>, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due) ->
    {B.requeue(gone, B.Belt{load, low, nap}, 13n, F.work_at(b, pour(g, z), rest)) == F.work_at(b, F.set_done(Sh.done_of(gone, 13n, F.z_done(z)), F.set_lane(F.Kay{}, F.Strip{load, low, nap, d}, pour(g, z))), Sh.todo_of(gone, rest)) : B.Work}:
  %done_same(g, z) : {B.requeue(gone, B.Belt{load, low, nap}, 13n, F.work_at(b, pour(g, z), rest)) == F.work_at(b, F.set_done(Sh.done_of(gone, 13n, _), F.set_lane(F.Kay{}, F.Strip{load, low, nap, d}, pour(g, z))), Sh.todo_of(gone, rest)) : B.Work}
  set_at(gone, b, pour(g, z), rest, load, low, nap, d)

# ---- An empty belt ----

def bare(+q: Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, load: M.Load, +low: U32, +nap: Nat, d: Dr.Due, +none: {Dr.many(d) == 0n : Nat}, +e: {F.Strip{load, low, nap, d} == F.z_k(z) : F.Strip},
  +row: Dr.Row(d_o(q), d_v(q), 5n, M.Coal{}, d, load)) -> Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))):
  match load d:
    case M.Empty{} Dr.D0{}:
      +nn = {M.doze(Nat.is_lt(nap, 60n), nap) : Nat}
      %e : Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(_), F.s_nap(_), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest))))
      (F.Strip{M.Empty{}, M.one(), nn, Dr.D0{}}, (0n, (set(Nat.is_eq(nn, 60n), b, z, 0n, rest, M.Empty{}, M.one(), nn, Dr.D0{}),
        (%e : Moves(q, z, _, F.Strip{M.Empty{}, M.one(), nn, Dr.D0{}}, 0n)
          (Unit{}, ({==}, ({==}, ({==}, (Unit{}, Inl{({==}, {==})})))))))))
    case M.Empty{} Dr.D1{e0}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(1n, 0n, none)))
    case M.Empty{} Dr.D2{e0, e1}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(2n, 0n, none)))
    case M.Empty{} Dr.D3{e0, e1, e2}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(3n, 0n, none)))
    case M.One{+i0, +i1} Dr.D0{}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), row)
    case M.One{+i0, +i1} Dr.D1{e0}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(1n, 0n, none)))
    case M.One{+i0, +i1} Dr.D2{e0, e1}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(2n, 0n, none)))
    case M.One{+i0, +i1} Dr.D3{e0, e1, e2}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(3n, 0n, none)))
    case M.Two{+i0, +i1, +i2, +i3} Dr.D0{}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), row)
    case M.Two{+i0, +i1, +i2, +i3} Dr.D1{e0}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(1n, 0n, none)))
    case M.Two{+i0, +i1, +i2, +i3} Dr.D2{e0, e1}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(2n, 0n, none)))
    case M.Two{+i0, +i1, +i2, +i3} Dr.D3{e0, e1, e2}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(3n, 0n, none)))
    case M.Three{+i0, +i1, +i2, +i3, +i4, +i5} Dr.D0{}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), row)
    case M.Three{+i0, +i1, +i2, +i3, +i4, +i5} Dr.D1{e0}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(1n, 0n, none)))
    case M.Three{+i0, +i1, +i2, +i3, +i4, +i5} Dr.D2{e0, e1}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(2n, 0n, none)))
    case M.Three{+i0, +i1, +i2, +i3, +i4, +i5} Dr.D3{e0, e1, e2}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))), A.false_true(A.le_of_eq(3n, 0n, none)))

# ---- A belt with coal ----

def closed(+q: Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +load: M.Load, +low: U32, +nap: Nat, +v: B.Work, +d: Dr.Due, +some: T.Le(1n, Dr.many(F.s_due(F.z_k(z)))),
  +row: Dr.Row(d_o(q), d_v(q), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)),
  +g: Nat, +e: {v == F.work_at(b, pour(g, z), rest) : B.Work}, +tot: {Nat.add(g, Dr.many(d)) == Dr.many(F.s_due(F.z_k(z))) : Nat}, +f: Fits(g, z), y: St.OneOf(M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due(F.z_k(z))))), Dr.Alive(d)), M.Both({d == Dr.jam(d, 5n, 12n) : Dr.Due}, M.Both(T.Le(1n, Dr.many(d)), {Fr.gives(site(Here{t, l, b, k, z, rest}), v) == None{} : Maybe<&2, B.Work>})))) ->
    Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Belt{load, low, nap}, v})):
  match y:
    case Inl{+fall}:
      %Equal.sym(B.Work, v, F.work_at(b, pour(g, z), rest), e) : Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Belt{load, low, nap}, _}))
      (F.Strip{load, low, nap, d}, (g, (set(Nat.is_eq(nap, 60n), b, z, g, rest, load, low, nap, d), (row, (lw, (top, (tot, (f, Inr{((some, nz), Inl{fall})}))))))))
    case Inr{+y1}:
      +y2 = {M.snd({d == Dr.jam(d, 5n, 12n) : Dr.Due}, M.Both(T.Le(1n, Dr.many(d)), {Fr.gives(site(Here{t, l, b, k, z, rest}), v) == None{} : Maybe<&2, B.Work>}), y1) : M.Both(T.Le(1n, Dr.many(d)), {Fr.gives(site(Here{t, l, b, k, z, rest}), v) == None{} : Maybe<&2, B.Work>})}
      +nn = {no_at(Here{t, l, b, k, z, rest}, g, answer_eq(Here{t, l, b, k, z, rest}, g, v, None{}, e, M.snd(T.Le(1n, Dr.many(d)), {Fr.gives(site(Here{t, l, b, k, z, rest}), v) == None{} : Maybe<&2, B.Work>}, y2))) : {takes(pour(g, z)) == False{} : Bool}}
      %Equal.sym(B.Work, v, F.work_at(b, pour(g, z), rest), e) : Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Belt{load, low, nap}, _}))
      (F.Strip{load, low, nap, d}, (g, (set(Nat.is_eq(nap, 60n), b, z, g, rest, load, low, nap, d), (row, (lw, (top, (tot, (f, Inr{((some, nz), Inr{(M.fst({d == Dr.jam(d, 5n, 12n) : Dr.Due}, M.Both(T.Le(1n, Dr.many(d)), {Fr.gives(site(Here{t, l, b, k, z, rest}), v) == None{} : Maybe<&2, B.Work>}), y1), (M.fst(T.Le(1n, Dr.many(d)), {Fr.gives(site(Here{t, l, b, k, z, rest}), v) == None{} : Maybe<&2, B.Work>}, y2), nn))})}))))))))

def closing(+q: Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +load: M.Load, +low: U32, +nap: Nat, +v: B.Work, +d: Dr.Due, +some: T.Le(1n, Dr.many(F.s_due(F.z_k(z)))),
  +row: Dr.Row(d_o(q), d_v(q), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, i: Poured(Here{t, l, b, k, z, rest}, Dr.many(d), v), +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)),
  y: St.OneOf(M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due(F.z_k(z))))), Dr.Alive(d)), M.Both({d == Dr.jam(d, 5n, 12n) : Dr.Due}, M.Both(T.Le(1n, Dr.many(d)), {Fr.gives(site(Here{t, l, b, k, z, rest}), v) == None{} : Maybe<&2, B.Work>})))) ->
    Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Belt{load, low, nap}, v})):
  (+g, i1) = i
  (e, i2) = i1
  (tot, f) = i2
  closed(q, t, l, b, k, z, rest, load, low, nap, v, d, some, row, lw, nz, top, g, e, tot, f, y)

def left(+q: Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +load: M.Load, +low: U32, +nap: Nat, +v: B.Work, +some: T.Le(1n, Dr.many(F.s_due(F.z_k(z)))),
  x: Fr.Left(~Here, ~h => n => w => Poured(h, n, w), ~h => site(h), Here{t, l, b, k, z, rest}, d_o(q), d_v(q), 5n, 12n, A.pred(Dr.rear(F.s_due(F.z_k(z)))), B.Moved{B.Belt{load, low, nap}, v})) -> Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Belt{load, low, nap}, v})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, y) = x5
  match y:
    case Inl{y1}:
      closing(q, t, l, b, k, z, rest, load, low, nap, v, d, some, row, lw, nz, i, top, Inl{y1})
    case Inr{y1}:
      closing(q, t, l, b, k, z, rest, load, low, nap, v, d, some, row, lw, nz, i, top, Inr{y1})

def lefts(+q: Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, r: B.Moved, +some: T.Le(1n, Dr.many(F.s_due(F.z_k(z)))),
  x: Fr.Left(~Here, ~h => n => w => Poured(h, n, w), ~h => site(h), Here{t, l, b, k, z, rest}, d_o(q), d_v(q), 5n, 12n, A.pred(Dr.rear(F.s_due(F.z_k(z)))), r)) -> Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, r)):
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +v}:
      left(q, t, l, b, k, z, rest, load, low, nap, v, some, x)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +v}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Smelt{q0, q1, q2, q3, q4}, v})), x)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +v}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, v})), x)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +v}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, v})), x)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +v}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, v})), x)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +v}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Flips{q0, q1, q2, q3}, v})), x)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +v}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Lift{q0, q1, q2}, v})), x)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +v}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, v})), x)
    case B.Moved{B.Still{}, +v}:
      Empty.absurd(Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.Moved{B.Still{}, v})), x)

def start_at(+b: F.Beat, +z: F.Z, +rest: +List<Nat>) -> {F.work_at(b, z, rest) == F.work_at(b, pour(0n, z), rest) : B.Work}:
  {==}

def coal_or(+q: Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, c: St.OneOf({Dr.many(F.s_due(F.z_k(z))) == 0n : Nat}, T.Le(1n, Dr.many(F.s_due(F.z_k(z))))), +ok: Dr.Speed(d_o(q), d_g(q), d_s(q), d_v(q), 5n), +wide: Dr.Wide(d_o(q), d_v(q), 5n, 12n),
  +row: Dr.Row(d_o(q), d_v(q), 5n, M.Coal{}, F.s_due(F.z_k(z)), F.s_load(F.z_k(z))), +tall: T.Le(Dr.rear(F.s_due(F.z_k(z))), 1n+Dr.roof(Dr.many(F.s_due(F.z_k(z))), 12n, 5n))) -> Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)))):
  match c:
    case Inl{+none}:
      bare(q, t, l, b, k, z, rest, F.s_load(F.z_k(z)), F.s_low(F.z_k(z)), F.s_nap(F.z_k(z)), F.s_due(F.z_k(z)), none, Sh.strip_eta(F.z_k(z)), row)
    case Inr{+some}:
      lefts(q, t, l, b, k, z, rest, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), d_s(q), M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest)), some, Fr.roll_is(~Here, ~h => n => w => Poured(h, n, w), ~h => site(h), ~h => n => w => v => i => l => pass(h, n, w, v, i, l), F.s_load(F.z_k(z)), F.s_due(F.z_k(z)), d_o(q), d_g(q), d_s(q), d_v(q), 5n, 12n, ok, wide,
        Here{t, l, b, k, z, rest}, F.s_nap(F.z_k(z)), F.work_at(b, z, rest), some, row, tall, (0n, (start_at(b, z, rest), ({==}, Unit{})))))

# The machine's visit of the coal belt.
def seen(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) -> {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{13n, rest})) == B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), 43003360, M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest))) : B.Work}:
  {==}

law coal_goes:
  for +q: Gear
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  for +fit: Fit(q)
  for +la: Lane(q, F.z_k(z))
  Coals(q, Here{t, l, b, k, z, rest}, Or.next(P.parts(t, l), k, F.work_at(b, z, Con{13n, rest})))

def coal_goes(q, t, l, b, k, z, rest, fit, la):
  (+pl, f1) = fit
  (ok, wide) = f1
  (row, tall) = la
  %Equal.sym(B.Work, Or.next(P.parts(t, l), k, F.work_at(b, z, Con{13n, rest})), B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), 43003360, M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest))), seen(t, l, b, k, z, rest)) : Coals(q, Here{t, l, b, k, z, rest}, _)
  %pl : Coals(q, Here{t, l, b, k, z, rest}, B.settle(13n, B.roll(F.s_load(F.z_k(z)), F.s_nap(F.z_k(z)), _, M.one(), P.parts(t, l), k, B.Lane{13n, Some{11n}, Game.South{}}, F.work_at(b, z, rest))))
  coal_or(q, t, l, b, k, z, rest, Sh.some_or(Dr.many(F.s_due(F.z_k(z)))), ok, wide, row, tall)
