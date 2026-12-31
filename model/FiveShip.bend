import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveBoard.bend as P
import ./FiveLanes.bend as Fl
import ./FiveRoll.bend as Fr
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# One visit of a silicon belt of the print with five smelters. Its end is at the
# rim, so the first item always leaves in time and is sold.

type Ship is Data:
  Cee{}
  Jay{}
  Eye{}

def lane_of(w: Ship) -> F.Lane:
  match w:
    case Cee{}:
      F.Cee{}
    case Jay{}:
      F.Jay{}
    case Eye{}:
      F.Eye{}

def rim(w: Ship) -> Nat:
  match w:
    case Cee{}:
      20n
    case Jay{}:
      19n
    case Eye{}:
      21n

def rot_of(w: Ship) -> Game.Rot:
  match w:
    case Cee{}:
      Game.East{}
    case Jay{}:
      Game.South{}
    case Eye{}:
      Game.North{}

def at(w: Ship) -> Nat:
  F.lane_at(lane_of(w))

def strip(w: Ship, +z: F.Z) -> F.Strip:
  F.lane(lane_of(w), z)

type Here is Data:
  Here{t: M.Timing, l: B.Luck, b: F.Beat, k: B.Tick, w: Ship, z: F.Z, rest: +List<Nat>}

def site(h: Here) -> Dr.Site:
  match h:
    case Here{+t, +l, b, k, +w, z, rest}:
      Dr.Site{P.parts(t, l), k, at(w), Some{rim(w)}, rot_of(w), M.Silicon{}}

def now(+h: Here, +sd: Nat) -> B.Work:
  match h:
    case Here{t, l, b, k, w, +z, rest}:
      F.work_at(b, F.set_sold(sd, z), rest)

def z_of(h: Here) -> F.Z:
  match h:
    case Here{t, l, b, k, w, z, rest}:
      z

def w_of(h: Here) -> Ship:
  match h:
    case Here{t, l, b, k, w, z, rest}:
      w

def full(+h: Here) -> Nat:
  Nat.add(F.z_sold(z_of(h)), Dr.many(F.s_due(strip(w_of(h), z_of(h)))))

# n items are left on the belt.
def Sold(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +sd => M.Both({w == now(h, sd) : B.Work}, {Nat.add(sd, n) == full(h) : Nat})>

def sale(w: Ship, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +sd: Nat) ->
    {Fr.gives(site(Here{t, l, b, k, w, z, rest}), now(Here{t, l, b, k, w, z, rest}, sd)) == Some{now(Here{t, l, b, k, w, z, rest}, 1n+sd)} : Maybe<&2, B.Work>}:
  match w:
    case Cee{}:
      {==}
    case Jay{}:
      {==}
    case Eye{}:
      {==}

def sale_at(h: Here, +sd: Nat) -> {Fr.gives(site(h), now(h, sd)) == Some{now(h, 1n+sd)} : Maybe<&2, B.Work>}:
  match h:
    case Here{+t, +l, +b, +k, w, +z, +rest}:
      sale(w, t, l, b, k, z, rest, sd)

def one_sold(+sd: Nat, +n: Nat, +t: Nat, +h: {Nat.add(sd, 1n+n) == t : Nat}) -> {Nat.add(1n+sd, n) == t : Nat}:
  A.le_antisym(Nat.add(1n+sd, n), t, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}], [sd, n, t], (A.le_of_eq(Nat.add(sd, 1n+n), t, h), Unit{}), {==}),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}], [t, sd, n], (A.le_of_eq(t, Nat.add(sd, 1n+n), Equal.sym(Nat, Nat.add(sd, 1n+n), t, h)), Unit{}), {==}))

def some_of(+w: B.Work, m: Maybe<&2, B.Work>) -> B.Work:
  match m:
    case Some{v}:
      v
    case None{}:
      w

def pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: Sold(h, 1n+n, w), +l: Fr.Passes(site(h), w, v)) -> Sold(h, n, v):
  (+sd, (+e, q)) = i
  +l1 = {(%e : {Fr.gives(site(h), _) == Some{v} : Maybe<&2, B.Work>}
    l) : {Fr.gives(site(h), now(h, sd)) == Some{v} : Maybe<&2, B.Work>}}
  +l2 = {(%sale_at(h, sd) : {_ == Some{v} : Maybe<&2, B.Work>}
    l1) : {Some{now(h, 1n+sd)} == Some{v} : Maybe<&2, B.Work>}}
  (1n+sd, (Equal.sym(B.Work, now(h, 1n+sd), v, Equal.cong(Maybe<&2, B.Work>, B.Work, m => some_of(now(h, 1n+sd), m), Some{now(h, 1n+sd)}, Some{v}, l2)), one_sold(sd, n, full(h), q)))

def is_some(m: Maybe<&2, B.Work>) -> Bool:
  match m:
    case Some{v}:
      True{}
    case None{}:
      False{}

def never(+h: Here, +n: Nat, +w: B.Work, i: Sold(h, n, w), +no: {Fr.gives(site(h), w) == None{} : Maybe<&2, B.Work>}) -> Empty:
  (+sd, (+e, q)) = i
  +n1 = {(%e : {Fr.gives(site(h), _) == None{} : Maybe<&2, B.Work>}
    no) : {Fr.gives(site(h), now(h, sd)) == None{} : Maybe<&2, B.Work>}}
  +n2 = {(%sale_at(h, sd) : {_ == None{} : Maybe<&2, B.Work>}
    n1) : {Some{now(h, 1n+sd)} == None{} : Maybe<&2, B.Work>}}
  A.true_false(Equal.cong(Maybe<&2, B.Work>, Bool, m => is_some(m), Some{now(h, 1n+sd)}, None{}, n2))

# ---- What a visit leaves ----

# off: the belt fell asleep and leaves the list.
def done_of(off: Bool, +i: Nat, +done: +List<Nat>) -> +List<Nat>:
  match off:
    case True{}:
      done
    case False{}:
      Con{i, done}

def todo_of(off: Bool, +rest: +List<Nat>) -> +List<Nat>:
  match off:
    case True{}:
      M.swap(rest)
    case False{}:
      rest

def off(+s: F.Strip) -> Bool:
  Nat.is_eq(F.s_nap(s), 60n)

def after(+w: Ship, +z: F.Z, +s: F.Strip, +sd: Nat) -> F.Z:
  F.set_done(done_of(off(s), at(w), F.z_done(z)), F.set_sold(sd, F.set_lane(lane_of(w), s, z)))

def rolled(+q: Fl.Gear, +h: Here) -> B.Moved:
  match h:
    case Here{+t, +l, +b, +k, +w, +z, +rest}:
      B.roll(F.s_load(strip(w, z)), F.s_nap(strip(w, z)), Fl.q_s(q), M.one(), P.parts(t, l), k, B.Lane{at(w), Some{rim(w)}, rot_of(w)}, F.work_at(b, z, rest))

def load_of(r: B.Moved) -> M.Load:
  match r:
    case B.Moved{B.Belt{load, low, nap}, w}:
      load
    case o:
      M.Empty{}

# s0: the belt before, s: after. Every deadline has fallen by one.
def Moves(+q: Fl.Gear, +h: Here, +s0: F.Strip, +s: F.Strip, +sd: Nat) -> Data:
  M.Both(Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)), M.Both({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, M.Both(T.Le(Dr.rear(F.s_due(s)), Dr.roof(Dr.many(F.s_due(s)), 28n, 12n)),
    M.Both({Nat.add(sd, Dr.many(F.s_due(s))) == full(h) : Nat}, M.Both(T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(s0)))), M.Both({F.s_load(s) == load_of(rolled(q, h)) : M.Load},
      St.OneOf(M.Both({Dr.many(F.s_due(s0)) == 0n : Nat}, {F.s_nap(s) == M.doze(Nat.is_lt(F.s_nap(s0), 60n), F.s_nap(s0)) : Nat}), M.Both(T.Le(1n, Dr.many(F.s_due(s0))), {F.s_nap(s) == 0n : Nat}))))))))

def Ships(+q: Fl.Gear, +h: Here, +r: B.Work) -> Data:
  match h:
    case Here{t, l, +b, k, +w, +z, +rest}:
      Sigma<&2, &2, F.Strip, +s => Sigma<&2, &2, Nat, +sd => M.Both({r == F.work_at(b, after(w, z, s, sd), todo_of(off(s), rest)) : B.Work}, Moves(q, Here{t, l, b, k, w, z, rest}, strip(w, z), s, sd))>>

def set(w: Ship, gone: Bool, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +sd: Nat) ->
    {B.requeue(gone, B.Belt{load, low, nap}, at(w), F.work_at(b, F.set_sold(sd, z), rest)) ==
      F.work_at(b, F.set_done(done_of(gone, at(w), F.z_done(z)), F.set_sold(sd, F.set_lane(lane_of(w), F.Strip{load, low, nap, d}, z))), todo_of(gone, rest)) : B.Work}:
  match w gone:
    case Cee{} True{}:
      {==}
    case Cee{} False{}:
      {==}
    case Jay{} True{}:
      {==}
    case Jay{} False{}:
      {==}
    case Eye{} True{}:
      {==}
    case Eye{} False{}:
      {==}

# ---- An empty belt ----

def bare(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Ship, +z: F.Z, +rest: +List<Nat>, load: M.Load, +low: U32, +nap: Nat, +e: {F.Strip{load, low, nap, Dr.D0{}} == strip(w, z) : F.Strip},
  +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, Dr.D0{}, load)) -> Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), rolled(q, Here{t, l, b, k, w, z, rest}))):
  match load:
    case M.Empty{}:
      +nn = {M.doze(Nat.is_lt(nap, 60n), nap) : Nat}
      %e : Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.roll(F.s_load(_), F.s_nap(_), Fl.q_s(q), M.one(), P.parts(t, l), k, B.Lane{at(w), Some{rim(w)}, rot_of(w)}, F.work_at(b, z, rest))))
      (F.Strip{M.Empty{}, M.one(), nn, Dr.D0{}}, (F.z_sold(z), (set(w, Nat.is_eq(nn, 60n), b, z, rest, M.Empty{}, M.one(), nn, Dr.D0{}, F.z_sold(z)),
        (%e : Moves(q, Here{t, l, b, k, w, z, rest}, _, F.Strip{M.Empty{}, M.one(), nn, Dr.D0{}}, F.z_sold(z))
          (Unit{}, ({==}, ({==}, ((%e : {Nat.add(F.z_sold(z), 0n) == Nat.add(F.z_sold(z), Dr.many(F.s_due(_))) : Nat}
            {==}), ({==}, ((%e : {M.Empty{} == load_of(B.roll(F.s_load(_), F.s_nap(_), Fl.q_s(q), M.one(), P.parts(t, l), k, B.Lane{at(w), Some{rim(w)}, rot_of(w)}, F.work_at(b, z, rest))) : M.Load}
              {==}), Inl{({==}, {==})}))))))))))
    case M.One{+a, +p}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), rolled(q, Here{t, l, b, k, w, z, rest}))), row)
    case M.Two{+a, +p, +c, +r}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), rolled(q, Here{t, l, b, k, w, z, rest}))), row)
    case M.Three{+a, +p, +c, +r, +d, +u}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), rolled(q, Here{t, l, b, k, w, z, rest}))), row)

# ---- A belt with items ----

def closing(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Ship, +z: F.Z, +rest: +List<Nat>, +load: M.Load, +low: U32, +nap: Nat, +v: B.Work, +d: Dr.Due,
  +r: {rolled(q, Here{t, l, b, k, w, z, rest}) == B.Moved{B.Belt{load, low, nap}, v} : B.Moved}, +some: T.Le(1n, Dr.many(F.s_due(strip(w, z)))),
  +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, i: Sold(Here{t, l, b, k, w, z, rest}, Dr.many(d), v), +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)),
  +fall: T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due(strip(w, z)))))) -> Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Belt{load, low, nap}, v})):
  (+sd, (+e, +tot)) = i
  %Equal.sym(B.Work, v, F.work_at(b, F.set_sold(sd, z), rest), e) : Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Belt{load, low, nap}, _}))
  (F.Strip{load, low, nap, d}, (sd, (set(w, Nat.is_eq(nap, 60n), b, z, rest, load, low, nap, d, sd),
    (row, (lw, (top, (tot, (fall, ((%Equal.sym(B.Moved, rolled(q, Here{t, l, b, k, w, z, rest}), B.Moved{B.Belt{load, low, nap}, v}, r) : {load == load_of(_) : M.Load}
      {==}), Inr{(some, nz)})))))))))

def left(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Ship, +z: F.Z, +rest: +List<Nat>, +load: M.Load, +low: U32, +nap: Nat, +v: B.Work,
  +r: {rolled(q, Here{t, l, b, k, w, z, rest}) == B.Moved{B.Belt{load, low, nap}, v} : B.Moved}, +some: T.Le(1n, Dr.many(F.s_due(strip(w, z)))),
  x: Fr.Left(~Here, ~h => n => w => Sold(h, n, w), ~h => site(h), Here{t, l, b, k, w, z, rest}, Fl.q_o(q), Fl.q_v(q), 12n, 28n, A.pred(Dr.rear(F.s_due(strip(w, z)))), B.Moved{B.Belt{load, low, nap}, v})) ->
    Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Belt{load, low, nap}, v})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, y) = x5
  match y:
    case Inl{y1}:
      (fall, al) = y1
      closing(q, t, l, b, k, w, z, rest, load, low, nap, v, d, r, some, row, lw, nz, i, top, fall)
    case Inr{y1}:
      (jm, (sm, no)) = y1
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Belt{load, low, nap}, v})), never(Here{t, l, b, k, w, z, rest}, Dr.many(d), v, i, no))

def lefts(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Ship, +z: F.Z, +rest: +List<Nat>, r: B.Moved,
  +e: {rolled(q, Here{t, l, b, k, w, z, rest}) == r : B.Moved}, +some: T.Le(1n, Dr.many(F.s_due(strip(w, z)))),
  x: Fr.Left(~Here, ~h => n => w => Sold(h, n, w), ~h => site(h), Here{t, l, b, k, w, z, rest}, Fl.q_o(q), Fl.q_v(q), 12n, 28n, A.pred(Dr.rear(F.s_due(strip(w, z)))), r)) -> Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), r)):
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +v}:
      left(q, t, l, b, k, w, z, rest, load, low, nap, v, e, some, x)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +v}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Smelt{q0, q1, q2, q3, q4}, v})), x)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +v}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, v})), x)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +v}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Lanes{q0, q1, q2, q3, q4}, v})), x)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +v}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, v})), x)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +v}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Flips{q0, q1, q2, q3}, v})), x)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +v}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Lift{q0, q1, q2}, v})), x)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +v}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, v})), x)
    case B.Moved{B.Still{}, +v}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.Moved{B.Still{}, v})), x)

def some_or(n: Nat) -> St.OneOf({n == 0n : Nat}, T.Le(1n, n)):
  match n:
    case 0n:
      Inl{{==}}
    case 1n+k:
      Inr{A.zero_le(k)}

def bare_at(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Ship, +z: F.Z, +rest: +List<Nat>, +load: M.Load, +low: U32, +nap: Nat, d: Dr.Due, +none: {Dr.many(d) == 0n : Nat}, +e: {F.Strip{load, low, nap, d} == strip(w, z) : F.Strip},
  +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, d, load)) -> Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), rolled(q, Here{t, l, b, k, w, z, rest}))):
  match d:
    case Dr.D0{}:
      bare(q, t, l, b, k, w, z, rest, load, low, nap, e, row)
    case Dr.D1{x}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), rolled(q, Here{t, l, b, k, w, z, rest}))), A.false_true(A.le_of_eq(1n, 0n, none)))
    case Dr.D2{x, y}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), rolled(q, Here{t, l, b, k, w, z, rest}))), A.false_true(A.le_of_eq(2n, 0n, none)))
    case Dr.D3{x, y, u}:
      Empty.absurd(Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), rolled(q, Here{t, l, b, k, w, z, rest}))), A.false_true(A.le_of_eq(3n, 0n, none)))

def strip_eta(s: F.Strip) -> {F.Strip{F.s_load(s), F.s_low(s), F.s_nap(s), F.s_due(s)} == s : F.Strip}:
  match s:
    case F.Strip{a, b, c, d}:
      {==}

def same(+b: F.Beat, z: F.Z, +rest: +List<Nat>) -> {F.work_at(b, z, rest) == F.work_at(b, F.set_sold(F.z_sold(z), z), rest) : B.Work}:
  {==}

def ship_or(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Ship, +z: F.Z, +rest: +List<Nat>, c: St.OneOf({Dr.many(F.s_due(strip(w, z))) == 0n : Nat}, T.Le(1n, Dr.many(F.s_due(strip(w, z))))), +fit: Fl.Fit(q), +la: Fl.Lane(q, lane_of(w), strip(w, z))) ->
    Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), rolled(q, Here{t, l, b, k, w, z, rest}))):
  match c:
    case Inl{+none}:
      bare_at(q, t, l, b, k, w, z, rest, F.s_load(strip(w, z)), F.s_low(strip(w, z)), F.s_nap(strip(w, z)), F.s_due(strip(w, z)), none, strip_eta(strip(w, z)), Fl.lane_row(q, lane_of(w), strip(w, z), la))
    case Inr{+some}:
      lefts(q, t, l, b, k, w, z, rest, rolled(q, Here{t, l, b, k, w, z, rest}), {==}, some,
        Fr.roll_is(~Here, ~h => n => w => Sold(h, n, w), ~h => site(h), ~h => n => w => v => i => l => pass(h, n, w, v, i, l), F.s_load(strip(w, z)), F.s_due(strip(w, z)), Fl.q_o(q), Fl.q_g(q), Fl.q_s(q), Fl.q_v(q), 12n, 28n, Fl.fit_speed(q, fit), Fl.fit_wide(q, fit),
          Here{t, l, b, k, w, z, rest}, F.s_nap(strip(w, z)), F.work_at(b, z, rest), some, Fl.lane_row(q, lane_of(w), strip(w, z), la), Fl.lane_tall(q, lane_of(w), strip(w, z), la), (F.z_sold(z), (same(b, z, rest), {==}))))

# The machine's visit of w.
def seen(w: Ship, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) -> {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{at(w), rest})) ==
    B.settle(at(w), B.roll(F.s_load(strip(w, z)), F.s_nap(strip(w, z)), 18790482, M.one(), P.parts(t, l), k, B.Lane{at(w), Some{rim(w)}, rot_of(w)}, F.work_at(b, z, rest))) : B.Work}:
  match w:
    case Cee{}:
      {==}
    case Jay{}:
      {==}
    case Eye{}:
      {==}

law ship_goes:
  for +q: Fl.Gear
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +w: Ship
  for +z: F.Z
  for +rest: +List<Nat>
  for +fit: Fl.Fit(q)
  for +la: Fl.Lane(q, lane_of(w), strip(w, z))
  Ships(q, Here{t, l, b, k, w, z, rest}, Or.next(P.parts(t, l), k, F.work_at(b, z, Con{at(w), rest})))

def ship_goes(q, t, l, b, k, w, z, rest, fit, la):
  %Equal.sym(B.Work, Or.next(P.parts(t, l), k, F.work_at(b, z, Con{at(w), rest})), B.settle(at(w), B.roll(F.s_load(strip(w, z)), F.s_nap(strip(w, z)), 18790482, M.one(), P.parts(t, l), k, B.Lane{at(w), Some{rim(w)}, rot_of(w)}, F.work_at(b, z, rest))), seen(w, t, l, b, k, z, rest)) :
    Ships(q, Here{t, l, b, k, w, z, rest}, _)
  %Fl.fit_plain(q, fit) : Ships(q, Here{t, l, b, k, w, z, rest}, B.settle(at(w), B.roll(F.s_load(strip(w, z)), F.s_nap(strip(w, z)), _, M.one(), P.parts(t, l), k, B.Lane{at(w), Some{rim(w)}, rot_of(w)}, F.work_at(b, z, rest))))
  ship_or(q, t, l, b, k, w, z, rest, some_or(Dr.many(F.s_due(strip(w, z)))), fit, la)
