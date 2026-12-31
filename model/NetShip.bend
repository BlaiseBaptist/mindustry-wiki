import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveLanes.bend as Fl
import ./FiveRoll.bend as Fr
import ./FiveSpread.bend as Fs
import ./FiveState.bend as F
import ./FiveShip.bend as Fsh
import ./FiveSilica.bend as Fsi
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetFlow.bend as Nf
import ./NetSeam.bend as N
import ./NetSlab.bend as Sl
import ./NetState.bend as S
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# One visit of a silicon belt in any print. Its end is at the rim, so the first
# item always leaves in time and is sold. After FiveShip.bend.

type Here is Data:
  Here{ps: +List<B.Part>, k: B.Tick, b: N.Beat, i: Nat, rim: Nat, rot: Game.Rot, zs: +List<S.Spot>, x: S.Slab, done: +List<Nat>, todo: +List<Nat>, sold: Nat}

def site(h: Here) -> Dr.Site:
  match h:
    case Here{ps, k, b, i, rim, rot, zs, x, done, todo, sold}:
      Dr.Site{ps, k, i, Some{rim}, rot, M.Silicon{}}

def now(h: Here, +sd: Nat) -> B.Work:
  match h:
    case Here{ps, k, b, i, rim, rot, zs, x, done, todo, sold}:
      S.work(b, zs, done, todo, sd)

def full(h: Here) -> Nat:
  match h:
    case Here{ps, k, b, i, rim, rot, zs, x, done, todo, sold}:
      Nat.add(sold, Dr.many(S.s_due(x)))

# Behind its end is the rim.
def Rimmed(h: Here) -> Data:
  match h:
    case Here{ps, k, b, i, rim, rot, zs, x, done, todo, sold}:
      {List.get(&2, B.Part, ps, rim) == Some{B.Sink{}} : Maybe<&2, B.Part>}

# n items are left on the belt.
def Sold(+h: Here, +n: Nat, +w: B.Work) -> Data:
  M.Both(Rimmed(h), Sigma<&2, &2, Nat, +sd => M.Both({w == now(h, sd) : B.Work}, {Nat.add(sd, n) == full(h) : Nat})>)

def sale_go(+ps: +List<B.Part>, +k: B.Tick, +rim: Nat, +rot: Game.Rot, +f: B.From, +w: B.Work, +c: Maybe<&2, B.Cell>, +e: {List.get(&2, B.Part, ps, rim) == Some{B.Sink{}} : Maybe<&2, B.Part>}) ->
    {B.sent(B.accepts(3n, ps, B.cells_of(w), Some{rim}, List.get(&2, B.Part, ps, rim), c, rot, f, M.Silicon{}), ps, k, Some{rim}, rot, f, M.Silicon{}, w) == Some{B.ship(M.Silicon{}, w)} : Maybe<&2, B.Work>}:
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, ps, rim), Some{B.Sink{}}, e) : {B.sent(B.accepts(3n, ps, B.cells_of(w), Some{rim}, _, c, rot, f, M.Silicon{}), ps, k, Some{rim}, rot, f, M.Silicon{}, w) == Some{B.ship(M.Silicon{}, w)} : Maybe<&2, B.Work>}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, ps, rim), Some{B.Sink{}}, e) : {Some{B.hand(3n, ps, k, Some{rim}, _, B.cell_at(B.cells_of(w), Some{rim}), rot, f, M.Silicon{}, w)} == Some{B.ship(M.Silicon{}, w)} : Maybe<&2, B.Work>}
  {==}

def sale_at(h: Here, +sd: Nat, +e: Rimmed(h)) -> {Fr.gives(site(h), now(h, sd)) == Some{now(h, 1n+sd)} : Maybe<&2, B.Work>}:
  match h:
    case Here{+ps, +k, +b, +i, +rim, +rot, +zs, +x, +done, +todo, +sold}:
      sale_go(ps, k, rim, rot, B.From{i, True{}, False{}, False{}, False{}, False{}}, S.work(b, zs, done, todo, sd), B.cell_at(S.cells(b, zs), Some{rim}), e)

def pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: Sold(h, 1n+n, w), +l: Fr.Passes(site(h), w, v)) -> Sold(h, n, v):
  (+rm, (+sd, (+e, q))) = i
  +l1 = {(%e : {Fr.gives(site(h), _) == Some{v} : Maybe<&2, B.Work>}
    l) : {Fr.gives(site(h), now(h, sd)) == Some{v} : Maybe<&2, B.Work>}}
  +l2 = {(%sale_at(h, sd, rm) : {_ == Some{v} : Maybe<&2, B.Work>}
    l1) : {Some{now(h, 1n+sd)} == Some{v} : Maybe<&2, B.Work>}}
  (rm, (1n+sd, (Equal.sym(B.Work, now(h, 1n+sd), v, Equal.cong(Maybe<&2, B.Work>, B.Work, m => Fsh.some_of(now(h, 1n+sd), m), Some{now(h, 1n+sd)}, Some{v}, l2)), Fsh.one_sold(sd, n, full(h), q))))

def never(+h: Here, +n: Nat, +w: B.Work, i: Sold(h, n, w), +no: {Fr.gives(site(h), w) == None{} : Maybe<&2, B.Work>}) -> Empty:
  (+rm, (+sd, (+e, q))) = i
  +n1 = {(%e : {Fr.gives(site(h), _) == None{} : Maybe<&2, B.Work>}
    no) : {Fr.gives(site(h), now(h, sd)) == None{} : Maybe<&2, B.Work>}}
  +n2 = {(%sale_at(h, sd, rm) : {_ == None{} : Maybe<&2, B.Work>}
    n1) : {Some{now(h, 1n+sd)} == None{} : Maybe<&2, B.Work>}}
  A.true_false(Equal.cong(Maybe<&2, B.Work>, Bool, m => Fsh.is_some(m), Some{now(h, 1n+sd)}, None{}, n2))

# ---- What a visit leaves ----

# off: it is empty and fell asleep.
def off(+x: S.Slab) -> Bool:
  Nat.is_eq(S.s_nap(x), 60n)

# y: the belt after the visit, seen.
def Moves(+q: Fl.Gear, +x: S.Slab, +y: S.Slab) -> Data:
  M.Both(Sl.Slat(q, y), M.Both(T.Le(Dr.rear(S.s_due(y)), A.pred(Dr.rear(S.s_due(x)))), M.Both({S.s_seen(y) == True{} : Bool},
    St.OneOf(M.Both({Dr.many(S.s_due(y)) == 0n : Nat}, {S.s_nap(y) == M.doze(Nat.is_lt(S.s_nap(x), 60n), S.s_nap(x)) : Nat}), {S.s_nap(y) == 0n : Nat}))))

def ShipStep(+q: Fl.Gear, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Slab, +r: B.Work) -> Data:
  Sigma<&2, &2, S.Slab, +y => Sigma<&2, &2, Nat, +sd => M.Both({r == S.work(b, S.set(i, S.OnSlab{y}, zs), Fsh.done_of(off(y), i, done), Fsh.todo_of(off(y), todo), sd) : B.Work},
    M.Both({Nat.add(sd, Dr.many(S.s_due(y))) == Nat.add(sold, Dr.many(S.s_due(x))) : Nat}, Moves(q, x, y)))>>

def set_go(gone: Bool, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +i: Nat, +y: S.Slab, +sd: Nat) ->
    {B.requeue(gone, S.cell(b, S.OnSlab{y}), i, S.work(b, zs, done, todo, sd)) == S.work(b, S.set(i, S.OnSlab{y}, zs), Fsh.done_of(gone, i, done), Fsh.todo_of(gone, todo), sd) : B.Work}:
  match gone:
    case True{}:
      Equal.cong(+List<B.Cell>, B.Work, z => B.Work{z, done, M.swap(todo), sd, False{}, False{}}, List.set(&2, B.Cell, S.cells(b, zs), i, S.cell(b, S.OnSlab{y})), S.cells(b, S.set(i, S.OnSlab{y}, zs)),
        Equal.sym(+List<B.Cell>, S.cells(b, S.set(i, S.OnSlab{y}, zs)), List.set(&2, B.Cell, S.cells(b, zs), i, S.cell(b, S.OnSlab{y})), S.set_cell(b, zs, i, S.OnSlab{y})))
    case False{}:
      Equal.cong(+List<B.Cell>, B.Work, z => B.Work{z, i <> done, todo, sd, False{}, False{}}, List.set(&2, B.Cell, S.cells(b, zs), i, S.cell(b, S.OnSlab{y})), S.cells(b, S.set(i, S.OnSlab{y}, zs)),
        Equal.sym(+List<B.Cell>, S.cells(b, S.set(i, S.OnSlab{y}, zs)), List.set(&2, B.Cell, S.cells(b, zs), i, S.cell(b, S.OnSlab{y})), S.set_cell(b, zs, i, S.OnSlab{y})))

def rolled(+q: Fl.Gear, h: Here) -> B.Moved:
  match h:
    case Here{ps, k, b, i, rim, rot, zs, +x, done, todo, sold}:
      B.roll(S.s_load(x), S.s_nap(x), Fl.q_s(q), M.one(), ps, k, B.Lane{i, Some{rim}, rot}, S.work(b, zs, done, todo, sold))

# ---- An empty belt ----

def bare(+q: Fl.Gear, +ps: +List<B.Part>, +k: B.Tick, +b: N.Beat, +i: Nat, +rim: Nat, +rot: Game.Rot, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, load: M.Load, +low: U32, +nap: Nat, +seen: Bool, +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, Dr.D0{}, load)) ->
    ShipStep(q, b, zs, done, todo, sold, i, S.Slab{load, low, nap, Dr.D0{}, seen}, B.settle(i, rolled(q, Here{ps, k, b, i, rim, rot, zs, S.Slab{load, low, nap, Dr.D0{}, seen}, done, todo, sold}))):
  match load:
    case M.Empty{}:
      +nn = {M.doze(Nat.is_lt(nap, 60n), nap) : Nat}
      (S.Slab{M.Empty{}, M.one(), nn, Dr.D0{}, True{}}, (sold, (set_go(Nat.is_eq(nn, 60n), b, zs, done, todo, i, S.Slab{M.Empty{}, M.one(), nn, Dr.D0{}, True{}}, sold), ({==},
        ((Unit{}, ({==}, (Inl{{==}}, Inl{{==}}))), ({==}, ({==}, Inl{({==}, {==})})))))))
    case M.One{+a, +p}:
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, S.Slab{M.One{a, p}, low, nap, Dr.D0{}, seen}, B.settle(i, rolled(q, Here{ps, k, b, i, rim, rot, zs, S.Slab{M.One{a, p}, low, nap, Dr.D0{}, seen}, done, todo, sold}))), row)
    case M.Two{+a, +p, +c, +r}:
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, S.Slab{M.Two{a, p, c, r}, low, nap, Dr.D0{}, seen}, B.settle(i, rolled(q, Here{ps, k, b, i, rim, rot, zs, S.Slab{M.Two{a, p, c, r}, low, nap, Dr.D0{}, seen}, done, todo, sold}))), row)
    case M.Three{+a, +p, +c, +r, +d, +u}:
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, S.Slab{M.Three{a, p, c, r, d, u}, low, nap, Dr.D0{}, seen}, B.settle(i, rolled(q, Here{ps, k, b, i, rim, rot, zs, S.Slab{M.Three{a, p, c, r, d, u}, low, nap, Dr.D0{}, seen}, done, todo, sold}))), row)

# ---- A belt with items ----

def closing(+q: Fl.Gear, +ps: +List<B.Part>, +k: B.Tick, +b: N.Beat, +i: Nat, +rim: Nat, +rot: Game.Rot, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +x: S.Slab, +load: M.Load, +low: U32, +nap: Nat, +v: B.Work, +d: Dr.Due,
  +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, i0: Sold(Here{ps, k, b, i, rim, rot, zs, x, done, todo, sold}, Dr.many(d), v), +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)),
  +fall: T.Le(Dr.rear(d), A.pred(Dr.rear(S.s_due(x))))) -> ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Belt{load, low, nap}, v})):
  (+rm, (+sd, (+e, +tot))) = i0
  +y = {S.Slab{load, low, nap, d, True{}} : S.Slab}
  %Equal.sym(B.Work, v, S.work(b, zs, done, todo, sd), e) : ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Belt{load, low, nap}, _}))
  (y, (sd, (set_go(Nat.is_eq(nap, 60n), b, zs, done, todo, i, y, sd), (tot, ((row, (A.le_trans(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n), 1n+Dr.roof(Dr.many(d), 28n, 12n), top, A.le_succ(Dr.roof(Dr.many(d), 28n, 12n))), (Inr{nz}, Inl{lw}))),
    (fall, ({==}, Inr{nz})))))))

def left(+q: Fl.Gear, +ps: +List<B.Part>, +k: B.Tick, +b: N.Beat, +i: Nat, +rim: Nat, +rot: Game.Rot, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +x: S.Slab, +load: M.Load, +low: U32, +nap: Nat, +v: B.Work,
  h: Fr.Left(~Here, ~h => n => w => Sold(h, n, w), ~h => site(h), Here{ps, k, b, i, rim, rot, zs, x, done, todo, sold}, Fl.q_o(q), Fl.q_v(q), 12n, 28n, A.pred(Dr.rear(S.s_due(x))), B.Moved{B.Belt{load, low, nap}, v})) ->
    ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Belt{load, low, nap}, v})):
  (+d, x1) = h
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i0, x5) = x4
  (top, y) = x5
  match y:
    case Inl{y1}:
      (fall, al) = y1
      closing(q, ps, k, b, i, rim, rot, zs, done, todo, sold, x, load, low, nap, v, d, row, lw, nz, i0, top, fall)
    case Inr{y1}:
      (jm, (sm, no)) = y1
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Belt{load, low, nap}, v})), never(Here{ps, k, b, i, rim, rot, zs, x, done, todo, sold}, Dr.many(d), v, i0, no))

def lefts(+q: Fl.Gear, +ps: +List<B.Part>, +k: B.Tick, +b: N.Beat, +i: Nat, +rim: Nat, +rot: Game.Rot, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +x: S.Slab, r: B.Moved,
  h: Fr.Left(~Here, ~h => n => w => Sold(h, n, w), ~h => site(h), Here{ps, k, b, i, rim, rot, zs, x, done, todo, sold}, Fl.q_o(q), Fl.q_v(q), 12n, 28n, A.pred(Dr.rear(S.s_due(x))), r)) -> ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, r)):
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +v}:
      left(q, ps, k, b, i, rim, rot, zs, done, todo, sold, x, load, low, nap, v, h)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +v}:
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Smelt{q0, q1, q2, q3, q4}, v})), h)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +v}:
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, v})), h)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +v}:
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, v})), h)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +v}:
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, v})), h)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +v}:
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Flips{q0, q1, q2, q3}, v})), h)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +v}:
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Lift{q0, q1, q2}, v})), h)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +v}:
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, v})), h)
    case B.Moved{B.Still{}, +v}:
      Empty.absurd(ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.Moved{B.Still{}, v})), h)

def ship_or(+q: Fl.Gear, +ps: +List<B.Part>, +k: B.Tick, +b: N.Beat, +i: Nat, +rim: Nat, +rot: Game.Rot, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, x: S.Slab, +fit: Fl.Fit(q), +rm: {List.get(&2, B.Part, ps, rim) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +la: Sl.Slat(q, x)) -> ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, rolled(q, Here{ps, k, b, i, rim, rot, zs, x, done, todo, sold}))):
  match x:
    case S.Slab{+load, +low, +nap, Dr.D0{}, +seen}:
      bare(q, ps, k, b, i, rim, rot, zs, done, todo, sold, load, low, nap, seen, Fl.lane_row(q, F.Jay{}, F.Strip{load, low, nap, Dr.D0{}}, la))
    case S.Slab{+load, +low, +nap, Dr.D1{+e1}, +seen}:
      lefts(q, ps, k, b, i, rim, rot, zs, done, todo, sold, S.Slab{load, low, nap, Dr.D1{e1}, seen}, rolled(q, Here{ps, k, b, i, rim, rot, zs, S.Slab{load, low, nap, Dr.D1{e1}, seen}, done, todo, sold}),
        Fr.roll_is(~Here, ~h => n => w => Sold(h, n, w), ~h => site(h), ~h => n => w => v => i => l => pass(h, n, w, v, i, l), load, Dr.D1{e1}, Fl.q_o(q), Fl.q_g(q), Fl.q_s(q), Fl.q_v(q), 12n, 28n, Fl.fit_speed(q, fit), Fl.fit_wide(q, fit),
          Here{ps, k, b, i, rim, rot, zs, S.Slab{load, low, nap, Dr.D1{e1}, seen}, done, todo, sold}, nap, S.work(b, zs, done, todo, sold), {==}, Fl.lane_row(q, F.Jay{}, F.Strip{load, low, nap, Dr.D1{e1}}, la), Fl.lane_tall(q, F.Jay{}, F.Strip{load, low, nap, Dr.D1{e1}}, la), (rm, (sold, ({==}, {==})))))
    case S.Slab{+load, +low, +nap, Dr.D2{+e1, +e2}, +seen}:
      lefts(q, ps, k, b, i, rim, rot, zs, done, todo, sold, S.Slab{load, low, nap, Dr.D2{e1, e2}, seen}, rolled(q, Here{ps, k, b, i, rim, rot, zs, S.Slab{load, low, nap, Dr.D2{e1, e2}, seen}, done, todo, sold}),
        Fr.roll_is(~Here, ~h => n => w => Sold(h, n, w), ~h => site(h), ~h => n => w => v => i => l => pass(h, n, w, v, i, l), load, Dr.D2{e1, e2}, Fl.q_o(q), Fl.q_g(q), Fl.q_s(q), Fl.q_v(q), 12n, 28n, Fl.fit_speed(q, fit), Fl.fit_wide(q, fit),
          Here{ps, k, b, i, rim, rot, zs, S.Slab{load, low, nap, Dr.D2{e1, e2}, seen}, done, todo, sold}, nap, S.work(b, zs, done, todo, sold), {==}, Fl.lane_row(q, F.Jay{}, F.Strip{load, low, nap, Dr.D2{e1, e2}}, la), Fl.lane_tall(q, F.Jay{}, F.Strip{load, low, nap, Dr.D2{e1, e2}}, la), (rm, (sold, ({==}, {==})))))
    case S.Slab{+load, +low, +nap, Dr.D3{+e1, +e2, +e3}, +seen}:
      lefts(q, ps, k, b, i, rim, rot, zs, done, todo, sold, S.Slab{load, low, nap, Dr.D3{e1, e2, e3}, seen}, rolled(q, Here{ps, k, b, i, rim, rot, zs, S.Slab{load, low, nap, Dr.D3{e1, e2, e3}, seen}, done, todo, sold}),
        Fr.roll_is(~Here, ~h => n => w => Sold(h, n, w), ~h => site(h), ~h => n => w => v => i => l => pass(h, n, w, v, i, l), load, Dr.D3{e1, e2, e3}, Fl.q_o(q), Fl.q_g(q), Fl.q_s(q), Fl.q_v(q), 12n, 28n, Fl.fit_speed(q, fit), Fl.fit_wide(q, fit),
          Here{ps, k, b, i, rim, rot, zs, S.Slab{load, low, nap, Dr.D3{e1, e2, e3}, seen}, done, todo, sold}, nap, S.work(b, zs, done, todo, sold), {==}, Fl.lane_row(q, F.Jay{}, F.Strip{load, low, nap, Dr.D3{e1, e2, e3}}, la), Fl.lane_tall(q, F.Jay{}, F.Strip{load, low, nap, Dr.D3{e1, e2, e3}}, la), (rm, (sold, ({==}, {==})))))

law ship_goes:
  for +q: Fl.Gear
  for +fit: Fl.Fit(q)
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +k: B.Tick
  for +b: N.Beat
  for +zs: +List<S.Spot>
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +i: Nat
  for +x: S.Slab
  for +p: B.Part
  for +rim: Nat
  for +g: {S.get(zs, i) == Some{S.OnSlab{x}} : Maybe<&2, S.Spot>}
  for +qp: {List.get(&2, B.Part, ps, i) == Some{p} : Maybe<&2, B.Part>}
  for +ft: S.Fit(t, S.ASlab{}, p)
  for +fr: {S.front_of(p) == Some{rim} : Maybe<&2, Nat>}
  for +rm: {List.get(&2, B.Part, ps, rim) == Some{B.Sink{}} : Maybe<&2, B.Part>}
  for +la: Sl.Slat(q, x)
  ShipStep(q, b, zs, done, todo, sold, i, x, Or.next(ps, k, S.work(b, zs, done, i <> todo, sold)))

def slow_is() -> {S.slow() == Fs.speed() : U32}:
  {==}

def ship_goes(q, fit, t, ps, k, b, zs, done, todo, sold, i, x, p, rim, g, qp, ft, fr, rm, la):
  +w = {S.work(b, zs, done, todo, sold) : B.Work}
  +rot = {S.rot_of(p) : Game.Rot}
  %Equal.sym(B.Work, Or.next(ps, k, S.work(b, zs, done, i <> todo, sold)), B.settle(i, B.update(Some{p}, S.cell(b, S.OnSlab{x}), ps, k, i, w)), Nf.next_is(ps, k, b, zs, done, i, todo, sold, S.OnSlab{x}, p, g, qp)) : ShipStep(q, b, zs, done, todo, sold, i, x, _)
  %Equal.sym(B.Part, p, S.road(S.rot_of(p), S.front_of(p)), ft) : ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.update(Some{_}, S.cell(b, S.OnSlab{x}), ps, k, i, w)))
  %Equal.sym(Maybe<&2, Nat>, S.front_of(p), Some{rim}, fr) : ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.update(Some{S.road(rot, _)}, S.cell(b, S.OnSlab{x}), ps, k, i, w)))
  %Equal.sym(U32, S.slow(), Fs.speed(), slow_is()) : ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.roll(S.s_load(x), S.s_nap(x), _, M.one(), ps, k, B.Lane{i, Some{rim}, rot}, w)))
  %Fl.fit_plain(q, fit) : ShipStep(q, b, zs, done, todo, sold, i, x, B.settle(i, B.roll(S.s_load(x), S.s_nap(x), _, M.one(), ps, k, B.Lane{i, Some{rim}, rot}, w)))
  ship_or(q, ps, k, b, i, rim, rot, zs, done, todo, sold, x, fit, rm, la)
