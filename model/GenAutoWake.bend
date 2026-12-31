import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenAutoLand.bend as La
import ./AutoLine.bend as Li
import ./GenAutoSpot.bend as Sp
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Law.bend as L
import ./Machine.bend as M
import ./Stock.bend as St
import ./GenPhaseEnd.bend as En
import ./Timing.bend as T

# From one tick to the next: every block that is awake is due again, and an
# outlet's clock runs on, by five ticks when its makers gave (Night).

def lag(s: Nat) -> Nat:
  match s:
    case 0n:
      4n
    case 1n+k:
      k

# nap: the belt sleeps.
def wake_spot(x: C.Spot, nap: Bool) -> C.Spot:
  match x:
    case C.Make{fresh, did, out, g, held, steps, rest}:
      C.Make{True{}, False{}, out, g, held, steps, rest}
    case C.Head{fresh, item, quick, due, h}:
      C.Head{Bool.not(nap), item, quick, due, h}
    case C.Drain{fresh, quick, side, due, s}:
      C.Drain{Bool.not(nap), quick, side, due, lag(s)}
    case C.Idle{fresh}:
      C.Idle{Bool.not(nap)}
    case C.Link{fresh, item, n, odd, had, far}:
      C.Link{True{}, item, n, odd, had, far}
    case C.Tail{fresh, item, n, r, h, from, froms}:
      C.Tail{True{}, item, n, r, h, from, froms}
    case C.Rest{}:
      C.Rest{}

def nap_head(cs: +List<G.Cell>) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case Con{c, r}:
      G.cell_asleep(c)

def after_head(cs: +List<G.Cell>) -> +List<G.Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      r

def wake_all(xs: +List<C.Spot>, +cs: +List<G.Cell>) -> +List<C.Spot>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      wake_spot(x, nap_head(cs)) <> wake_all(r, after_head(cs))

# ---- The clock ----

def clock_last(x: Nat, +top: T.Le(19n+x, 19n), +h: {B.rem5(19n+x) == 0n : Nat}) -> Empty:
  match x:
    case 0n:
      A.false_true(A.le_of_eq(4n, 0n, h))
    case 1n++y:
      A.false_true(top)

def clock_round(x: Nat, +s: Nat, +top: T.Le(19n+x, 19n), +h: {B.rem5(1n+Nat.add(s, 19n+x)) == 0n : Nat}) -> {B.rem5(Nat.add(s, 0n)) == 0n : Nat}:
  match x:
    case 0n:
      %Equal.sym(Nat, Nat.add(s, 0n), s, A.add_zero(s)) : {B.rem5(_) == 0n : Nat}
      %A.add_comm(s, 19n) : {B.rem5(1n+_) == 0n : Nat}
      h
    case 1n++y:
      Empty.absurd({B.rem5(Nat.add(s, 0n)) == 0n : Nat}, A.false_true(top))

def pred_le(r: Nat) -> T.Le(A.pred(r), r):
  match r:
    case 0n:
      {==}
    case 1n++x:
      A.le_succ(x)

def clock_new(now: Nat, +top: T.Le(now, 19n), +h: {B.rem5(now) == 0n : Nat}) -> {B.rem5(Nat.add(4n, B.later(now))) == 0n : Nat}:
  match now:
    case 0n:
      {==}
    case 1n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(1n))) == 0n : Nat}, A.false_true(A.le_of_eq(1n, 0n, h)))
    case 2n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(2n))) == 0n : Nat}, A.false_true(A.le_of_eq(2n, 0n, h)))
    case 3n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(3n))) == 0n : Nat}, A.false_true(A.le_of_eq(3n, 0n, h)))
    case 4n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(4n))) == 0n : Nat}, A.false_true(A.le_of_eq(4n, 0n, h)))
    case 5n:
      {==}
    case 6n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(6n))) == 0n : Nat}, A.false_true(A.le_of_eq(1n, 0n, h)))
    case 7n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(7n))) == 0n : Nat}, A.false_true(A.le_of_eq(2n, 0n, h)))
    case 8n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(8n))) == 0n : Nat}, A.false_true(A.le_of_eq(3n, 0n, h)))
    case 9n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(9n))) == 0n : Nat}, A.false_true(A.le_of_eq(4n, 0n, h)))
    case 10n:
      {==}
    case 11n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(11n))) == 0n : Nat}, A.false_true(A.le_of_eq(1n, 0n, h)))
    case 12n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(12n))) == 0n : Nat}, A.false_true(A.le_of_eq(2n, 0n, h)))
    case 13n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(13n))) == 0n : Nat}, A.false_true(A.le_of_eq(3n, 0n, h)))
    case 14n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(14n))) == 0n : Nat}, A.false_true(A.le_of_eq(4n, 0n, h)))
    case 15n:
      {==}
    case 16n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(16n))) == 0n : Nat}, A.false_true(A.le_of_eq(1n, 0n, h)))
    case 17n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(17n))) == 0n : Nat}, A.false_true(A.le_of_eq(2n, 0n, h)))
    case 18n:
      Empty.absurd({B.rem5(Nat.add(4n, B.later(18n))) == 0n : Nat}, A.false_true(A.le_of_eq(3n, 0n, h)))
    case 19n++x:
      Empty.absurd({B.rem5(4n) == 0n : Nat}, clock_last(x, top, h))

def clock_run(now: Nat, +s: Nat, +top: T.Le(now, 19n), +h: {B.rem5(1n+Nat.add(s, now)) == 0n : Nat}) -> {B.rem5(Nat.add(s, B.later(now))) == 0n : Nat}:
  match now:
    case 0n:
      %Equal.sym(Nat, Nat.add(s, 1n+0n), 1n+Nat.add(s, 0n), A.add_succ(s, 0n)) : {B.rem5(_) == 0n : Nat}
      h
    case 1n:
      %Equal.sym(Nat, Nat.add(s, 1n+1n), 1n+Nat.add(s, 1n), A.add_succ(s, 1n)) : {B.rem5(_) == 0n : Nat}
      h
    case 2n:
      %Equal.sym(Nat, Nat.add(s, 1n+2n), 1n+Nat.add(s, 2n), A.add_succ(s, 2n)) : {B.rem5(_) == 0n : Nat}
      h
    case 3n:
      %Equal.sym(Nat, Nat.add(s, 1n+3n), 1n+Nat.add(s, 3n), A.add_succ(s, 3n)) : {B.rem5(_) == 0n : Nat}
      h
    case 4n:
      %Equal.sym(Nat, Nat.add(s, 1n+4n), 1n+Nat.add(s, 4n), A.add_succ(s, 4n)) : {B.rem5(_) == 0n : Nat}
      h
    case 5n:
      %Equal.sym(Nat, Nat.add(s, 1n+5n), 1n+Nat.add(s, 5n), A.add_succ(s, 5n)) : {B.rem5(_) == 0n : Nat}
      h
    case 6n:
      %Equal.sym(Nat, Nat.add(s, 1n+6n), 1n+Nat.add(s, 6n), A.add_succ(s, 6n)) : {B.rem5(_) == 0n : Nat}
      h
    case 7n:
      %Equal.sym(Nat, Nat.add(s, 1n+7n), 1n+Nat.add(s, 7n), A.add_succ(s, 7n)) : {B.rem5(_) == 0n : Nat}
      h
    case 8n:
      %Equal.sym(Nat, Nat.add(s, 1n+8n), 1n+Nat.add(s, 8n), A.add_succ(s, 8n)) : {B.rem5(_) == 0n : Nat}
      h
    case 9n:
      %Equal.sym(Nat, Nat.add(s, 1n+9n), 1n+Nat.add(s, 9n), A.add_succ(s, 9n)) : {B.rem5(_) == 0n : Nat}
      h
    case 10n:
      %Equal.sym(Nat, Nat.add(s, 1n+10n), 1n+Nat.add(s, 10n), A.add_succ(s, 10n)) : {B.rem5(_) == 0n : Nat}
      h
    case 11n:
      %Equal.sym(Nat, Nat.add(s, 1n+11n), 1n+Nat.add(s, 11n), A.add_succ(s, 11n)) : {B.rem5(_) == 0n : Nat}
      h
    case 12n:
      %Equal.sym(Nat, Nat.add(s, 1n+12n), 1n+Nat.add(s, 12n), A.add_succ(s, 12n)) : {B.rem5(_) == 0n : Nat}
      h
    case 13n:
      %Equal.sym(Nat, Nat.add(s, 1n+13n), 1n+Nat.add(s, 13n), A.add_succ(s, 13n)) : {B.rem5(_) == 0n : Nat}
      h
    case 14n:
      %Equal.sym(Nat, Nat.add(s, 1n+14n), 1n+Nat.add(s, 14n), A.add_succ(s, 14n)) : {B.rem5(_) == 0n : Nat}
      h
    case 15n:
      %Equal.sym(Nat, Nat.add(s, 1n+15n), 1n+Nat.add(s, 15n), A.add_succ(s, 15n)) : {B.rem5(_) == 0n : Nat}
      h
    case 16n:
      %Equal.sym(Nat, Nat.add(s, 1n+16n), 1n+Nat.add(s, 16n), A.add_succ(s, 16n)) : {B.rem5(_) == 0n : Nat}
      h
    case 17n:
      %Equal.sym(Nat, Nat.add(s, 1n+17n), 1n+Nat.add(s, 17n), A.add_succ(s, 17n)) : {B.rem5(_) == 0n : Nat}
      h
    case 18n:
      %Equal.sym(Nat, Nat.add(s, 1n+18n), 1n+Nat.add(s, 18n), A.add_succ(s, 18n)) : {B.rem5(_) == 0n : Nat}
      h
    case 19n++x:
      clock_round(x, s, top, h)

def clock_lag(s: Nat, +now: Nat, +top: T.Le(now, 19n), +h: {B.rem5(Nat.add(s, now)) == 0n : Nat}) -> {B.rem5(Nat.add(lag(s), B.later(now))) == 0n : Nat}:
  match s:
    case 0n:
      clock_new(now, top, h)
    case 1n++k:
      clock_run(now, k, top, h)

# ---- One block ----

def not_fresh(b: Bool, +e: {0n == M.ones(b) : Nat}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(A.le_of_eq(1n, 0n, Equal.sym(Nat, 0n, 1n, e))))

# Nothing is due, and what is done is due in the next tick.
def queue_new(nap: Bool, +k: Nat, +done: +List<Nat>, +due: +List<Nat>, +same: {L.count(due, k) == L.count(done, k) : Nat}, +b: {L.count(done, k) == M.ones(Bool.not(nap)) : Nat}) ->
    M.Both({L.count(due, k) == M.ones(Bool.not(nap)) : Nat}, M.Both({0n == M.ones(Bool.not(Bool.not(nap)) && Bool.not(nap)) : Nat}, M.No(Bool.not(nap) && nap))):
  match nap:
    case True{}:
      (Equal.trans(Nat, L.count(due, k), L.count(done, k), 0n, same, b), ({==}, {==}))
    case False{}:
      (Equal.trans(Nat, L.count(due, k), L.count(done, k), 1n, same, b), ({==}, {==}))

# Its own entry of the lists before, and after.
def Turns(+k: Nat, +x: C.Spot, +p: G.Part, +c: G.Cell, +ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +due: +List<Nat>) -> Data:
  M.Both(Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, p, wake_spot(x, G.cell_asleep(c)), c, c), Sp.Queue(k, wake_spot(x, G.cell_asleep(c)), c, due, Nil{}))

def melt_awake(+mk: G.Maker, +c: G.Cell, +held: +List<Nat>, +e: {c == Sp.make_cell(mk, held, c) : G.Cell}) -> {G.cell_asleep(c) == False{} : Bool}:
  Equal.cong(G.Cell, Bool, y => G.cell_asleep(y), c, Sp.make_cell(mk, held, c), e)

def melt_new(+ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +p: G.Part, +c: G.Cell, +c0: G.Cell, +did: Bool, +held: +List<Nat>, +steps: Nat, +rest: Nat, h: Sp.Makes(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, p, c, c0, False{}, did, held, steps, rest)) ->
    M.Both({G.cell_asleep(c) == False{} : Bool}, Sp.Makes(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, p, c, c, True{}, False{}, held, steps, rest)):
  (a, h1) = h
  (+b, h2) = h1
  (d, h3) = h2
  (f, h4) = h3
  (i, j) = h4
  (melt_awake(mk, c, held, b), (a, (b, (d, (f, (i, ((Equal.cong(G.Cell, Bool, y => Sp.is_craft(y), c, Sp.make_cell(mk, held, c), b), {==}), {==})))))))

def melt_turn(+k: Nat, +c: G.Cell, +done: +List<Nat>, +due: +List<Nat>, +same: {L.count(due, k) == L.count(done, k) : Nat}, +q: {L.count(done, k) == M.ones(Bool.not(G.cell_asleep(c))) : Nat}, +aw: {G.cell_asleep(c) == False{} : Bool}) ->
    M.Both({L.count(due, k) == 1n : Nat}, M.Both({0n == 0n : Nat}, M.No(G.cell_asleep(c)))):
  (Equal.trans(Nat, L.count(due, k), L.count(done, k), 1n, same, (%aw : {L.count(done, k) == M.ones(Bool.not(_)) : Nat}
    q)), ({==}, aw))

def track_cell(c: G.Cell, +b: {c == Sp.belt_cell(c) : G.Cell}) -> M.No(Sp.is_craft(c)):
  match c:
    case G.Craft{+x0, +x1, +x3, +x4}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(Equal.cong(G.Cell, Bool, x => La.is_belt(x), G.Craft{x0, x1, x3, x4}, Sp.belt_cell(G.Craft{x0, x1, x3, x4}), b)))
    case G.Belt{+x0, +x1, +x2}:
      {==}
    case G.Held{+x0, +x1, +x2, +x3, +x4}:
      {==}
    case G.Lanes{+x0, +x1, +x2, +x3, +x4}:
      {==}
    case G.Stock{+x0, +x3, +x4, +x5, +x6, +x7}:
      {==}
    case G.Flips{+x0, +x1, +x2, +x3}:
      {==}
    case G.Lift{+x0, +x1, +x2}:
      {==}
    case G.Tray{+x0, +x1, +x2, +x3, +x4, +x5}:
      {==}
    case G.Still{}:
      {==}

def runs_belt(+r: Sp.Rule, +item: Nat, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, h: Sp.Runs(r, item, quick, p, c, due)) -> M.No(Sp.is_craft(c)):
  (a, h1) = h
  (b, h2) = h1
  track_cell(c, b)

def soft(nap: Bool, +h: Nat, +owed: Nat, +q: Nat, +z: Nat, +r: Nat, +calm: Li.Calm(h, owed, q, z, 0n, r)) -> Li.Calm(h, owed, q, z, 0n, Sp.togo(Bool.not(nap), r)):
  match nap:
    case True{}:
      calm
    case False{}:
      A.le_trans(Nat.add(h, Nat.mul(Li.wait(A.pred(r), z), owed)), Nat.add(h, Nat.mul(Li.wait(r, z), owed)), Nat.add(Nat.mul(5n, q), Nat.mul(0n, q)),
        A.add_le_add(h, h, Nat.mul(Li.wait(A.pred(r), z), owed), Nat.mul(Li.wait(r, z), owed), A.le_refl(h), A.mul_le_mul_r(Li.wait(A.pred(r), z), Li.wait(r, z), owed, Li.sub_mono(z, A.pred(r), r, pred_le(r)))), calm)

def head_new(+ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +quick: Bool, +due: Dr.Due, +hh: Nat, h: Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, p, C.Head{False{}, item, quick, due, hh}, c, c0)) ->
    Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, p, C.Head{Bool.not(G.cell_asleep(c)), item, quick, due, hh}, c, c):
  (a, h1) = h
  (nm, un) = a
  (+ru, calm) = h1
  ((runs_belt(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, item, quick, p, c, due, ru), un), (ru, soft(G.cell_asleep(c), hh, Nat.mul(C.need(mk, item), owed), Nat.mul(m, G.ticks_of(mk)), C.room(quick, False{}), Dr.rear(due), calm)))

def lag_time(s: Nat, +rear: Nat, +room: Nat, +t: T.Le(1n+rear, Nat.add(Nat.add(room, s), 0n))) -> T.Le(1n+rear, Nat.add(Nat.add(room, lag(s)), 1n)):
  match s:
    case 0n:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{4n}}, T.K{1n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{0n}}}], [rear, room], (t, Unit{}), {==})
    case 1n++k:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{1n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}, T.K{0n}}}], [rear, room, k], (t, Unit{}), {==})

def room_one(quick: Bool, side: Bool) -> T.Le(1n, C.room(quick, side)):
  match quick side:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def nap_time(+quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +e: {due == Dr.D0{} : Dr.Due}) -> T.Le(1n+Dr.rear(due), Nat.add(Nat.add(C.room(quick, side), s), 0n)):
  %Equal.sym(Dr.Due, due, Dr.D0{}, e) : T.Le(1n+Dr.rear(_), Nat.add(Nat.add(C.room(quick, side), s), 0n))
  A.le_trans(1n, C.room(quick, side), Nat.add(Nat.add(C.room(quick, side), s), 0n), room_one(quick, side), A.le_trans(C.room(quick, side), Nat.add(C.room(quick, side), s), Nat.add(Nat.add(C.room(quick, side), s), 0n), A.le_add_r(C.room(quick, side), s), A.le_add_r(Nat.add(C.room(quick, side), s), 0n)))

def nap_due(c: G.Cell, +due: Dr.Due, +h: {G.cell_asleep(c) == True{} : Bool}, na: St.OneOf({Sp.nap_of(c) == 0n : Nat}, {due == Dr.D0{} : Dr.Due})) -> {due == Dr.D0{} : Dr.Due}:
  match c na:
    case G.Belt{+x0, +x1, +x2} Inl{+n}:
      Empty.absurd({due == Dr.D0{} : Dr.Due}, A.false_true((%n : {Nat.is_eq(_, 60n) == True{} : Bool}
        h)))
    case G.Belt{+x0, +x1, +x2} Inr{+n}:
      n
    case G.Craft{+x0, +x1, +x3, +x4} z:
      Empty.absurd({due == Dr.D0{} : Dr.Due}, A.false_true(h))
    case G.Held{+x0, +x1, +x2, +x3, +x4} z:
      Empty.absurd({due == Dr.D0{} : Dr.Due}, A.false_true(h))
    case G.Lanes{+x0, +x1, +x2, +x3, +x4} z:
      Empty.absurd({due == Dr.D0{} : Dr.Due}, A.false_true(h))
    case G.Stock{+x0, +x3, +x4, +x5, +x6, +x7} z:
      Empty.absurd({due == Dr.D0{} : Dr.Due}, A.false_true(h))
    case G.Flips{+x0, +x1, +x2, +x3} z:
      Empty.absurd({due == Dr.D0{} : Dr.Due}, A.false_true(h))
    case G.Lift{+x0, +x1, +x2} z:
      Empty.absurd({due == Dr.D0{} : Dr.Due}, A.false_true(h))
    case G.Tray{+x0, +x1, +x2, +x3, +x4, +x5} z:
      Empty.absurd({due == Dr.D0{} : Dr.Due}, A.false_true(h))
    case G.Still{} z:
      Empty.absurd({due == Dr.D0{} : Dr.Due}, A.false_true(h))

def runs_nap(+r: Sp.Rule, +item: Nat, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, +aw: {G.cell_asleep(c) == True{} : Bool}, h: Sp.Runs(r, item, quick, p, c, due)) -> {due == Dr.D0{} : Dr.Due}:
  (a, h1) = h
  (b, h2) = h1
  (row, h3) = h2
  (tall, h4) = h3
  (lw, na) = h4
  nap_due(c, due, aw, na)

def drain_time(nap: Bool, +r: Sp.Rule, +item: Nat, +quick: Bool, +side: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, +s: Nat, +is0: {G.cell_asleep(c) == nap : Bool}, +ru: Sp.Runs(r, item, quick, p, c, due), +t: T.Le(1n+Dr.rear(due), Nat.add(Nat.add(C.room(quick, side), s), 0n))) ->
    T.Le(1n+Dr.rear(due), Nat.add(Nat.add(C.room(quick, side), lag(s)), M.ones(Bool.not(nap)))):
  match nap:
    case True{}:
      nap_time(quick, side, due, lag(s), runs_nap(r, item, quick, p, c, due, is0, ru))
    case False{}:
      lag_time(s, Dr.rear(due), C.room(quick, side), t)

def drain_new(+ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +top: T.Le(now, 19n), +p: G.Part, +c: G.Cell, +c0: G.Cell, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, h: Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, p, C.Drain{False{}, quick, side, due, s}, c, c0)) ->
    Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, p, C.Drain{Bool.not(G.cell_asleep(c)), quick, side, due, lag(s)}, c, c):
  (a, h1) = h
  (+ru, h2) = h1
  (+t, re) = h2
  (runs_belt(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, G.makes_of(mk), quick, p, c, due, ru), (ru, (drain_time(G.cell_asleep(c), Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, G.makes_of(mk), quick, side, p, c, due, s, {==}, ru, t), clock_lag(s, now, top, re))))

def lazy_calm(+p: G.Part, +c: G.Cell, h: Sp.Lazy(p, c)) -> M.No(Sp.is_craft(c)):
  match h:
    case Inl{x}:
      (b, e) = x
      Equal.cong(G.Cell, Bool, y => Sp.is_craft(y), c, G.Belt{G.Empty{}, M.one(), Sp.nap_of(c)}, e)
    case Inr{x}:
      (b, e) = x
      Equal.cong(G.Cell, Bool, y => Sp.is_craft(y), c, G.Still{}, e)

def idle_new(+p: G.Part, +c: G.Cell, +c0: G.Cell, h: M.Both(M.No(Sp.is_craft(c0)), Sp.Lazy(p, c))) -> M.Both(M.No(Sp.is_craft(c)), Sp.Lazy(p, c)):
  (a, h1) = h
  +l = h1
  (lazy_calm(p, c, l), l)

def melt_all(+k: Nat, +ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +due: +List<Nat>, +done: +List<Nat>, +p: G.Part, +c: G.Cell, +did: Bool, +out: Nat, +gg: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +same: {L.count(due, k) == L.count(done, k) : Nat}, +q: {L.count(done, k) == M.ones(Bool.not(G.cell_asleep(c))) : Nat},
  h: M.Both({G.cell_asleep(c) == False{} : Bool}, Sp.Makes(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, p, c, c, True{}, False{}, held, steps, rest))) -> Turns(k, C.Make{False{}, did, out, gg, held, steps, rest}, p, c, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due):
  (+aw, me) = h
  (me, melt_turn(k, c, done, due, same, q, aw))

def stock_is(+mk: G.Maker, +item: Nat, +n: Nat, +t: Nat, +u: Nat, +k: Nat, +had: Bool) -> M.Both({G.cell_asleep(En.stock(Sp.ore(mk, item), n, t, u, k, had)) == False{} : Bool}, M.Both({Sp.is_craft(En.stock(Sp.ore(mk, item), n, t, u, k, had)) == False{} : Bool}, {Sp.had_of(En.stock(Sp.ore(mk, item), n, t, u, k, had)) == had : Bool})):
  ({==}, ({==}, {==}))

def Stocked(+c: G.Cell, +had: Bool) -> Data:
  M.Both({G.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_craft(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}))

# The cell of a phase conveyor or its end.
def stocked(+mk: G.Maker, +c: G.Cell, +item: Nat, +n: Nat, +k: Nat, +had: Bool, +e: {c == Sp.stock_cell(mk, item, n, k, had, c) : G.Cell}) -> Stocked(c, had):
  %Equal.sym(G.Cell, c, Sp.stock_cell(mk, item, n, k, had, c), e) : Stocked(_, had)
  stock_is(mk, item, n, Sp.take_of(c), Sp.scan_of(c), k, had)

def link_was(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, h: Sp.Fit(r, p, C.Link{False{}, item, n, odd, had, far}, c, c0)) -> Stocked(c, had):
  (a, h1) = h
  (h2, h3) = h1
  (b, e) = h2
  stocked(Sp.r_mk(r), c, item, n, M.ones(odd), had, e)

def tail_was(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +n: Nat, +k: Nat, +g: Nat, +from: Nat, +froms: Game.Rot, h: Sp.Fit(r, p, C.Tail{False{}, item, n, k, g, from, froms}, c, c0)) -> Stocked(c, Sp.had_of(c)):
  (a, h1) = h
  (h2, h3) = h1
  (b, e) = h2
  stocked(Sp.r_mk(r), c, item, n, Sp.count_of(c), Sp.had_of(c), e)

def link_new(+r: Sp.Rule, +r2: Sp.Rule, +sm: {Sp.r_mk(r) == Sp.r_mk(r2) : G.Maker}, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, h: Sp.Fit(r, p, C.Link{False{}, item, n, odd, had, far}, c, c0), +w: Stocked(c, had)) -> Sp.Fit(r2, p, C.Link{True{}, item, n, odd, had, far}, c, c):
  (a, h1) = h
  (h2, h3) = h1
  (b, e) = h2
  (t, k) = h3
  (M.fst({Sp.is_craft(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}, M.snd({G.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_craft(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}), w)), ((b, (%sm : {c == Sp.stock_cell(_, item, n, M.ones(odd), had, c) : G.Cell}
      e)), (t,
    Equal.sym(Bool, Sp.had_of(c), had, M.snd({Sp.is_craft(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}, M.snd({G.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_craft(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}), w))))))

def tail_new(+ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +n: Nat, +k: Nat, +gg: Nat, +from: Nat, +froms: Game.Rot, h: Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, p, C.Tail{False{}, item, n, k, gg, from, froms}, c, c0), +w: Stocked(c, Sp.had_of(c))) ->
    Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, p, C.Tail{True{}, item, n, k, gg, from, froms}, c, c):
  (a, h1) = h
  (b, u) = a
  ((M.fst({Sp.is_craft(c) == False{} : Bool}, {Sp.had_of(c) == Sp.had_of(c) : Bool}, M.snd({G.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_craft(c) == False{} : Bool}, {Sp.had_of(c) == Sp.had_of(c) : Bool}), w)), u), h1)

def link_all(+k: Nat, +ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +due: +List<Nat>, +done: +List<Nat>, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +same: {L.count(due, k) == L.count(done, k) : Nat}, +q: {L.count(done, k) == M.ones(Bool.not(G.cell_asleep(c))) : Nat},
  +h: Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, p, C.Link{False{}, item, n, odd, had, far}, c, c0)) -> Turns(k, C.Link{False{}, item, n, odd, had, far}, p, c, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due):
  +w = {link_was(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, p, c, c0, item, n, odd, had, far, h) : Stocked(c, had)}
  (link_new(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, {==}, p, c, c0, item, n, odd, had, far, h, w),
    melt_turn(k, c, done, due, same, q, M.fst({G.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_craft(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}), w)))

def tail_all(+k: Nat, +ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +due: +List<Nat>, +done: +List<Nat>, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +n: Nat, +r: Nat, +gg: Nat, +from: Nat, +froms: Game.Rot, +same: {L.count(due, k) == L.count(done, k) : Nat}, +q: {L.count(done, k) == M.ones(Bool.not(G.cell_asleep(c))) : Nat},
  +h: Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, p, C.Tail{False{}, item, n, r, gg, from, froms}, c, c0)) -> Turns(k, C.Tail{False{}, item, n, r, gg, from, froms}, p, c, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due):
  +w = {tail_was(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, p, c, c0, item, n, r, gg, from, froms, h) : Stocked(c, Sp.had_of(c))}
  (tail_new(ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, p, c, c0, item, n, r, gg, from, froms, h, w),
    melt_turn(k, c, done, due, same, q, M.fst({G.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_craft(c) == False{} : Bool}, {Sp.had_of(c) == Sp.had_of(c) : Bool}), w)))

def turns_go(x: C.Spot, +k: Nat, +ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +top: T.Le(now, 19n), +p: G.Part, +c: G.Cell, +c0: G.Cell, +done: +List<Nat>, +due: +List<Nat>, +same: {L.count(due, k) == L.count(done, k) : Nat}, +fr: {Sp.fresh_of(x) == False{} : Bool},
  +q: {L.count(done, k) == M.ones(Sp.live(x) && (Bool.not(Sp.fresh_of(x)) && Bool.not(G.cell_asleep(c)))) : Nat}, +fit: Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, p, x, c, c0)) -> Turns(k, x, p, c, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due):
  match x:
    case C.Make{True{}, +did, +out, +gg, +held, +steps, +rest}:
      Empty.absurd(Turns(k, C.Make{True{}, did, out, gg, held, steps, rest}, p, c, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due), A.true_false(fr))
    case C.Head{True{}, +item, +quick, +du, +hh}:
      Empty.absurd(Turns(k, C.Head{True{}, item, quick, du, hh}, p, c, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due), A.true_false(fr))
    case C.Drain{True{}, +quick, +side, +du, +s}:
      Empty.absurd(Turns(k, C.Drain{True{}, quick, side, du, s}, p, c, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due), A.true_false(fr))
    case C.Idle{True{}}:
      Empty.absurd(Turns(k, C.Idle{True{}}, p, c, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due), A.true_false(fr))
    case C.Link{True{}, +lit, +lk, +odd, +had, +far}:
      Empty.absurd(Turns(k, C.Link{True{}, lit, lk, odd, had, far}, p, c, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due), A.true_false(fr))
    case C.Tail{True{}, +lit, +lk, +lr, +lh, +from, +froms}:
      Empty.absurd(Turns(k, C.Tail{True{}, lit, lk, lr, lh, from, froms}, p, c, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due), A.true_false(fr))
    case C.Make{False{}, +did, +out, +gg, +held, +steps, +rest}:
      melt_all(k, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due, done, p, c, did, out, gg, held, steps, rest, same, q, melt_new(ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, p, c, c0, did, held, steps, rest, fit))
    case C.Head{False{}, +item, +quick, +du, +hh}:
      (head_new(ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, p, c, c0, item, quick, du, hh, fit), queue_new(G.cell_asleep(c), k, done, due, same, q))
    case C.Drain{False{}, +quick, +side, +du, +s}:
      (drain_new(ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, top, p, c, c0, quick, side, du, s, fit), queue_new(G.cell_asleep(c), k, done, due, same, q))
    case C.Idle{False{}}:
      (idle_new(p, c, c0, fit), queue_new(G.cell_asleep(c), k, done, due, same, q))
    case C.Link{False{}, +lit, +lk, +odd, +had, +far}:
      link_all(k, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due, done, p, c, c0, lit, lk, odd, had, far, same, q, fit)
    case C.Tail{False{}, +lit, +lk, +lr, +lh, +from, +froms}:
      tail_all(k, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due, done, p, c, c0, lit, lk, lr, lh, from, froms, same, q, fit)
    case C.Rest{}:
      (a, h1) = fit
      (+b, d) = h1
      ((b, (b, d)), (Equal.trans(Nat, L.count(due, k), L.count(done, k), 0n, same, q), ({==}, {==})))

def turns(+k: Nat, +x: C.Spot, +ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +top: T.Le(now, 19n), +p: G.Part, +c: G.Cell, +c0: G.Cell, +done: +List<Nat>, +due: +List<Nat>, +same: {L.count(due, k) == L.count(done, k) : Nat}, +fit: Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, p, x, c, c0), q: Sp.Queue(k, x, c, Nil{}, done)) -> Turns(k, x, p, c, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, due):
  (a, q1) = q
  (b, n) = q1
  turns_go(x, k, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, top, p, c, c0, done, due, same, not_fresh(Sp.fresh_of(x), a), b, fit)

# ---- All blocks ----

def rev(+done: +List<Nat>) -> +List<Nat>:
  List.reverse.go(&2, Nat, done, Nil{})

def rev_go(xs: +List<Nat>, +ys: +List<Nat>, +k: Nat) -> {L.count(List.reverse.go(&2, Nat, xs, ys), k) == Nat.add(L.count(xs, k), L.count(ys, k)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +a = {M.ones(Nat.is_eq(x, k)) : Nat}
      +b = {L.count(r, k) : Nat}
      +c = {L.count(ys, k) : Nat}
      Equal.trans(Nat, L.count(List.reverse.go(&2, Nat, r, x <> ys), k), Nat.add(b, Nat.add(a, c)), Nat.add(Nat.add(a, b), c), rev_go(r, x <> ys, k),
        Equal.trans(Nat, Nat.add(b, Nat.add(a, c)), Nat.add(Nat.add(b, a), c), Nat.add(Nat.add(a, b), c), Equal.sym(Nat, Nat.add(Nat.add(b, a), c), Nat.add(b, Nat.add(a, c)), A.add_assoc(b, a, c)), Equal.cong(Nat, Nat, y => Nat.add(y, c), Nat.add(b, a), Nat.add(a, b), A.add_comm(b, a))))

def rev_count(+done: +List<Nat>, +k: Nat) -> {L.count(rev(done), k) == L.count(done, k) : Nat}:
  Equal.trans(Nat, L.count(rev(done), k), Nat.add(L.count(done, k), 0n), L.count(done, k), rev_go(done, Nil{}, k), A.add_zero(L.count(done, k)))

law good_wake:
  for parts: +List<G.Part>
  for xs: +List<C.Spot>
  for cells: +List<G.Cell>
  for olds: +List<G.Cell>
  for +ts: M.Timing
  for +mk: G.Maker
  for +short: Nat
  for +late: Nat
  for +o: U32
  for +g: U32
  for +vq: Nat
  for +vs: Nat
  for +m: Nat
  for +owed: Nat
  for +now: Nat
  for +cap: Sp.Caps
  for +top: T.Le(now, 19n)
  for +done: +List<Nat>
  for +k: Nat
  for +h: Sp.Good(parts, xs, cells, olds, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, cap}, Nil{}, done, k)
  Sp.Good(parts, wake_all(xs, cells), cells, cells, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k)

def good_wake(parts, xs, cells, olds, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, top, done, k, h):
  match parts xs cells olds:
    case Nil{} Nil{} Nil{} Nil{}:
      Unit{}
    case Con{+p, +ps} Con{+x, +r} Con{+c, +cs} Con{+c0, +os}:
      (hd, tl) = h
      (fit, q) = hd
      (turns(k, x, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, top, p, c, c0, done, rev(done), rev_count(done, k), fit, q), good_wake(ps, r, cs, os, ts, mk, short, late, o, g, vq, vs, m, owed, now, cap, top, done, 1n+k, tl))
    case Nil{} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, wake_all(Nil{}, Nil{}), Nil{}, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Nil{} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, wake_all(Nil{}, c <> cs), c <> cs, c <> cs, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Nil{} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, wake_all(Nil{}, c <> cs), c <> cs, c <> cs, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Nil{} Con{+x, +r} Nil{} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, wake_all(x <> r, Nil{}), Nil{}, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Nil{} Con{+x, +r} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, wake_all(x <> r, Nil{}), Nil{}, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Nil{} Con{+x, +r} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, wake_all(x <> r, c <> cs), c <> cs, c <> cs, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Nil{} Con{+x, +r} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, wake_all(x <> r, c <> cs), c <> cs, c <> cs, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Con{+p, +ps} Nil{} Nil{} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, wake_all(Nil{}, Nil{}), Nil{}, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Con{+p, +ps} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(p <> ps, wake_all(Nil{}, Nil{}), Nil{}, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, wake_all(Nil{}, c <> cs), c <> cs, c <> cs, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Sp.Good(p <> ps, wake_all(Nil{}, c <> cs), c <> cs, c <> cs, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Con{+p, +ps} Con{+x, +r} Nil{} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, wake_all(x <> r, Nil{}), Nil{}, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Con{+p, +ps} Con{+x, +r} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(p <> ps, wake_all(x <> r, Nil{}), Nil{}, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
    case Con{+p, +ps} Con{+x, +r} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, wake_all(x <> r, c <> cs), c <> cs, c <> cs, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, B.later(now), cap}, rev(done), Nil{}, k), h)
