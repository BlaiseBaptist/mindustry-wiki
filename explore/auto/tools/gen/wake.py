import sys; sys.path.insert(0,'/tmp/gen')
from feed import imports, EX
F="now: Nat"
RL=lambda n:f"Sp.Rule{{ts, o, g, vq, vs, m, owed, {n}}}"
PR="+ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat"
RN="ts, o, g, vq, vs, m, owed, now"
LC="".join(f"    case {i}n:\n      {{==}}\n" if i%5==0 else f"    case {i}n:\n      Empty.absurd({{B.rem5(Nat.add(4n, B.later({i}n))) == 0n : Nat}}, A.false_true(A.le_of_eq({i%5}n, 0n, h)))\n" for i in range(19))
LS="".join(f"    case {i}n:\n      %Equal.sym(Nat, Nat.add(s, 1n+{i}n), 1n+Nat.add(s, {i}n), A.add_succ(s, {i}n)) : {{B.rem5(_) == 0n : Nat}}\n      h\n" for i in range(19)) 
OTH=""
for k,n in dict(Belt=3,Held=7,Lanes=5,Stock=8,Flips=4,Lift=3,Tray=6,Still=0).items():
    OTH+=k
H=f'''# From one tick to the next: every block that is awake is due again, and an
# outlet's clock runs on, by five ticks when its smelters gave (Night).

def lag(s: Nat) -> Nat:
  match s:
    case 0n:
      4n
    case 1n+k:
      k

# nap: the belt sleeps.
def wake_spot(x: Sp.Spot, nap: Bool) -> Sp.Spot:
  match x:
    case Sp.Melt{{fresh, did, out, g, coal, sand, made, steps, rest}}:
      Sp.Melt{{True{{}}, False{{}}, out, g, coal, sand, made, steps, rest}}
    case Sp.Head{{fresh, item, quick, due, h}}:
      Sp.Head{{Bool.not(nap), item, quick, due, h}}
    case Sp.Drain{{fresh, quick, side, due, s}}:
      Sp.Drain{{Bool.not(nap), quick, side, due, lag(s)}}
    case Sp.Idle{{fresh}}:
      Sp.Idle{{Bool.not(nap)}}
    case Sp.Rest{{}}:
      Sp.Rest{{}}

def nap_head(cs: +List<B.Cell>) -> Bool:
  match cs:
    case Nil{{}}:
      False{{}}
    case Con{{c, r}}:
      B.cell_asleep(c)

def after_head(cs: +List<B.Cell>) -> +List<B.Cell>:
  match cs:
    case Nil{{}}:
      Nil{{}}
    case Con{{c, r}}:
      r

def wake_all(xs: +List<Sp.Spot>, +cs: +List<B.Cell>) -> +List<Sp.Spot>:
  match xs:
    case Nil{{}}:
      Nil{{}}
    case Con{{x, r}}:
      wake_spot(x, nap_head(cs)) <> wake_all(r, after_head(cs))

# ---- The clock ----

def clock_new(now: Nat, +top: T.Le(now, 19n), +h: {{B.rem5(now) == 0n : Nat}}) -> {{B.rem5(Nat.add(4n, B.later(now))) == 0n : Nat}}:
  match now:
{LC}    case 19n++x:
      Empty.absurd({{B.rem5(4n) == 0n : Nat}}, clock_last(x, top, h))

def clock_run(now: Nat, +s: Nat, +top: T.Le(now, 19n), +h: {{B.rem5(1n+Nat.add(s, now)) == 0n : Nat}}) -> {{B.rem5(Nat.add(s, B.later(now))) == 0n : Nat}}:
  match now:
{LS}    case 19n++x:
      clock_round(x, s, top, h)

def clock_lag(s: Nat, +now: Nat, +top: T.Le(now, 19n), +h: {{B.rem5(Nat.add(s, now)) == 0n : Nat}}) -> {{B.rem5(Nat.add(lag(s), B.later(now))) == 0n : Nat}}:
  match s:
    case 0n:
      clock_new(now, top, h)
    case 1n++k:
      clock_run(now, k, top, h)

# ---- One block ----

def not_fresh(b: Bool, +e: {{0n == M.ones(b) : Nat}}) -> {{b == False{{}} : Bool}}:
  match b:
    case False{{}}:
      {{==}}
    case True{{}}:
      Empty.absurd({{True{{}} == False{{}} : Bool}}, A.false_true(A.le_of_eq(1n, 0n, Equal.sym(Nat, 0n, 1n, e))))

# Nothing is due, and what is done is due in the next tick.
def turn_queue(nap: Bool, +a: {{0n == M.ones(nap && True{{}}) : Nat}}) -> Unit:
  match nap:
    case o:
      Unit{{}}

def queue_new(nap: Bool, +k: Nat, +done: +List<Nat>, +due: +List<Nat>, +same: {{L.count(due, k) == L.count(done, k) : Nat}}, +b: {{L.count(done, k) == M.ones(Bool.not(nap)) : Nat}}) ->
    M.Both({{L.count(due, k) == M.ones(Bool.not(nap)) : Nat}}, M.Both({{0n == M.ones(Bool.not(Bool.not(nap)) && Bool.not(nap)) : Nat}}, M.No(Bool.not(nap) && nap))):
  match nap:
    case True{{}}:
      (Equal.trans(Nat, L.count(due, k), L.count(done, k), 0n, same, b), ({{==}}, {{==}}))
    case False{{}}:
      (Equal.trans(Nat, L.count(due, k), L.count(done, k), 1n, same, b), ({{==}}, {{==}}))

# Its own entry of the lists before, and after.
def Turns(+k: Nat, +x: Sp.Spot, +p: B.Part, +c: B.Cell, {PR}, +due: +List<Nat>) -> Data:
  M.Both(Sp.Fit({RL("B.later(now)")}, p, wake_spot(x, B.cell_asleep(c)), c, c), Sp.Queue(k, wake_spot(x, B.cell_asleep(c)), c, due, Nil{{}}))

def melt_awake(+c: B.Cell, +coal: Nat, +sand: Nat, +made: Nat, +e: {{c == B.Smelt{{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}} : B.Cell}}) -> {{B.cell_asleep(c) == False{{}} : Bool}}:
  Equal.cong(B.Cell, Bool, y => B.cell_asleep(y), c, B.Smelt{{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}}, e)

def melt_new({PR}, +p: B.Part, +c: B.Cell, +c0: B.Cell, +did: Bool, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, h: Sp.Melts({RL("now")}, p, c, c0, False{{}}, did, coal, sand, made, steps, rest)) ->
    M.Both({{B.cell_asleep(c) == False{{}} : Bool}}, Sp.Melts({RL("B.later(now)")}, p, c, c, True{{}}, False{{}}, coal, sand, made, steps, rest)):
  (a, h1) = h
  (+b, h2) = h1
  (d, h3) = h2
  (f, h4) = h3
  (i, j) = h4
  (melt_awake(c, coal, sand, made, b), (a, (b, (d, (f, (i, ((Equal.cong(B.Cell, Bool, y => Sp.is_melt(y), c, B.Smelt{{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}}, b), {{==}}), {{==}})))))))

def melt_turn(+k: Nat, +c: B.Cell, +done: +List<Nat>, +due: +List<Nat>, +same: {{L.count(due, k) == L.count(done, k) : Nat}}, +q: {{L.count(done, k) == M.ones(Bool.not(B.cell_asleep(c))) : Nat}}, +aw: {{B.cell_asleep(c) == False{{}} : Bool}}) ->
    M.Both({{L.count(due, k) == 1n : Nat}}, M.Both({{0n == 0n : Nat}}, M.No(B.cell_asleep(c)))):
  (Equal.trans(Nat, L.count(due, k), L.count(done, k), 1n, same, (%aw : {{L.count(done, k) == M.ones(Bool.not(_)) : Nat}}
    q)), ({{==}}, aw))

def track_cell(c: B.Cell, +b: {{c == Sp.belt_cell(c) : B.Cell}}) -> M.No(Sp.is_melt(c)):
  match c:
    case B.Smelt{{+x0, +x1, +x2, +x3, +x4}}:
      Empty.absurd({{True{{}} == False{{}} : Bool}}, A.false_true(Equal.cong(B.Cell, Bool, x => La.is_belt(x), B.Smelt{{x0, x1, x2, x3, x4}}, Sp.belt_cell(B.Smelt{{x0, x1, x2, x3, x4}}), b)))
@@BELTS@@
def runs_belt(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, h: Sp.Runs(r, item, quick, p, c, due)) -> M.No(Sp.is_melt(c)):
  (a, h1) = h
  (b, h2) = h1
  track_cell(c, b)

def soft(nap: Bool, +h: Nat, +owed: Nat, +q: Nat, +z: Nat, +r: Nat, +calm: Li.Calm(h, owed, q, z, 0n, r)) -> Li.Calm(h, owed, q, z, 0n, Sp.togo(Bool.not(nap), r)):
  match nap:
    case True{{}}:
      calm
    case False{{}}:
      A.le_trans(Nat.add(h, Nat.mul(Li.wait(A.pred(r), z), owed)), Nat.add(h, Nat.mul(Li.wait(r, z), owed)), Nat.add(Nat.mul(5n, q), Nat.mul(0n, q)),
        A.add_le_add(h, h, Nat.mul(Li.wait(A.pred(r), z), owed), Nat.mul(Li.wait(r, z), owed), A.le_refl(h), A.mul_le_mul_r(Li.wait(A.pred(r), z), Li.wait(r, z), owed, Li.sub_mono(z, A.pred(r), r, pred_le(r)))), calm)

def head_new({PR}, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +quick: Bool, +due: Dr.Due, +hh: Nat, h: Sp.Fit({RL("now")}, p, Sp.Head{{False{{}}, item, quick, due, hh}}, c, c0)) ->
    Sp.Fit({RL("B.later(now)")}, p, Sp.Head{{Bool.not(B.cell_asleep(c)), item, quick, due, hh}}, c, c):
  (a, h1) = h
  (+ru, calm) = h1
  (runs_belt({RL("now")}, item, quick, p, c, due, ru), (ru, soft(B.cell_asleep(c), hh, owed, Nat.mul(m, Sp.worth(item)), Sp.room(quick, False{{}}), Dr.rear(due), calm)))

def lag_time(s: Nat, +rear: Nat, +room: Nat, +t: T.Le(1n+rear, Nat.add(Nat.add(room, s), 0n))) -> T.Le(1n+rear, Nat.add(Nat.add(room, lag(s)), 1n)):
  match s:
    case 0n:
      T.lin(T.Claim{{T.Plus{{T.K{{1n}}, T.V{{0n}}}}, T.Plus{{T.Plus{{T.V{{1n}}, T.K{{4n}}}}, T.K{{1n}}}}}}, [T.Claim{{T.Plus{{T.K{{1n}}, T.V{{0n}}}}, T.Plus{{T.Plus{{T.V{{1n}}, T.K{{0n}}}}, T.K{{0n}}}}}}], [rear, room], (t, Unit{{}}), {{==}})
    case 1n++k:
      T.lin(T.Claim{{T.Plus{{T.K{{1n}}, T.V{{0n}}}}, T.Plus{{T.Plus{{T.V{{1n}}, T.V{{2n}}}}, T.K{{1n}}}}}}, [T.Claim{{T.Plus{{T.K{{1n}}, T.V{{0n}}}}, T.Plus{{T.Plus{{T.V{{1n}}, T.Plus{{T.K{{1n}}, T.V{{2n}}}}}}, T.K{{0n}}}}}}], [rear, room, k], (t, Unit{{}}), {{==}})

def room_one(quick: Bool, side: Bool) -> T.Le(1n, Sp.room(quick, side)):
  match quick side:
    case True{{}} True{{}}:
      {{==}}
    case True{{}} False{{}}:
      {{==}}
    case False{{}} True{{}}:
      {{==}}
    case False{{}} False{{}}:
      {{==}}

def nap_time(+quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +e: {{due == Dr.D0{{}} : Dr.Due}}) -> T.Le(1n+Dr.rear(due), Nat.add(Nat.add(Sp.room(quick, side), s), 0n)):
  %Equal.sym(Dr.Due, due, Dr.D0{{}}, e) : T.Le(1n+Dr.rear(_), Nat.add(Nat.add(Sp.room(quick, side), s), 0n))
  A.le_trans(1n, Sp.room(quick, side), Nat.add(Nat.add(Sp.room(quick, side), s), 0n), room_one(quick, side), A.le_trans(Sp.room(quick, side), Nat.add(Sp.room(quick, side), s), Nat.add(Nat.add(Sp.room(quick, side), s), 0n), A.le_add_r(Sp.room(quick, side), s), A.le_add_r(Nat.add(Sp.room(quick, side), s), 0n)))

def nap_due(c: B.Cell, +due: Dr.Due, +h: {{B.cell_asleep(c) == True{{}} : Bool}}, na: St.OneOf({{Sp.nap_of(c) == 0n : Nat}}, {{due == Dr.D0{{}} : Dr.Due}})) -> {{due == Dr.D0{{}} : Dr.Due}}:
  match c na:
    case B.Belt{{+x0, +x1, +x2}} Inl{{+n}}:
      Empty.absurd({{due == Dr.D0{{}} : Dr.Due}}, A.false_true((%n : {{Nat.is_eq(_, 60n) == True{{}} : Bool}}
        h)))
    case B.Belt{{+x0, +x1, +x2}} Inr{{+n}}:
      n
@@NAPS@@
def runs_nap(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +aw: {{B.cell_asleep(c) == True{{}} : Bool}}, h: Sp.Runs(r, item, quick, p, c, due)) -> {{due == Dr.D0{{}} : Dr.Due}}:
  (a, h1) = h
  (b, h2) = h1
  (row, h3) = h2
  (tall, h4) = h3
  (lw, na) = h4
  nap_due(c, due, aw, na)

def drain_time(nap: Bool, +r: Sp.Rule, +quick: Bool, +side: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +s: Nat, +is0: {{B.cell_asleep(c) == nap : Bool}}, +ru: Sp.Runs(r, M.Silicon{{}}, quick, p, c, due), +t: T.Le(1n+Dr.rear(due), Nat.add(Nat.add(Sp.room(quick, side), s), 0n))) ->
    T.Le(1n+Dr.rear(due), Nat.add(Nat.add(Sp.room(quick, side), lag(s)), M.ones(Bool.not(nap)))):
  match nap:
    case True{{}}:
      nap_time(quick, side, due, lag(s), runs_nap(r, M.Silicon{{}}, quick, p, c, due, is0, ru))
    case False{{}}:
      lag_time(s, Dr.rear(due), Sp.room(quick, side), t)

def drain_new({PR}, +top: T.Le(now, 19n), +p: B.Part, +c: B.Cell, +c0: B.Cell, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, h: Sp.Fit({RL("now")}, p, Sp.Drain{{False{{}}, quick, side, due, s}}, c, c0)) ->
    Sp.Fit({RL("B.later(now)")}, p, Sp.Drain{{Bool.not(B.cell_asleep(c)), quick, side, due, lag(s)}}, c, c):
  (a, h1) = h
  (+ru, h2) = h1
  (+t, re) = h2
  (runs_belt({RL("now")}, M.Silicon{{}}, quick, p, c, due, ru), (ru, (drain_time(B.cell_asleep(c), {RL("now")}, quick, side, p, c, due, s, {{==}}, ru, t), clock_lag(s, now, top, re))))

def idle_go(+p: B.Part, +c: B.Cell, +b: M.Yes(Sp.is_track(p)), +e: {{c == B.Belt{{M.Empty{{}}, M.one(), Sp.nap_of(c)}} : B.Cell}}) -> M.Both(M.No(Sp.is_melt(c)), M.Both(M.Yes(Sp.is_track(p)), {{c == B.Belt{{M.Empty{{}}, M.one(), Sp.nap_of(c)}} : B.Cell}})):
  (Equal.cong(B.Cell, Bool, y => Sp.is_melt(y), c, B.Belt{{M.Empty{{}}, M.one(), Sp.nap_of(c)}}, e), (b, e))

def idle_new(+p: B.Part, +c: B.Cell, +c0: B.Cell, h: M.Both(M.No(Sp.is_melt(c0)), M.Both(M.Yes(Sp.is_track(p)), {{c == B.Belt{{M.Empty{{}}, M.one(), Sp.nap_of(c)}} : B.Cell}}))) -> M.Both(M.No(Sp.is_melt(c)), M.Both(M.Yes(Sp.is_track(p)), {{c == B.Belt{{M.Empty{{}}, M.one(), Sp.nap_of(c)}} : B.Cell}})):
  (a, h1) = h
  (b, e) = h1
  idle_go(p, c, b, e)

def melt_all(+k: Nat, {PR}, +due: +List<Nat>, +done: +List<Nat>, +p: B.Part, +c: B.Cell, +did: Bool, +out: Nat, +gg: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +same: {{L.count(due, k) == L.count(done, k) : Nat}}, +q: {{L.count(done, k) == M.ones(Bool.not(B.cell_asleep(c))) : Nat}},
  h: M.Both({{B.cell_asleep(c) == False{{}} : Bool}}, Sp.Melts({RL("B.later(now)")}, p, c, c, True{{}}, False{{}}, coal, sand, made, steps, rest))) -> Turns(k, Sp.Melt{{False{{}}, did, out, gg, coal, sand, made, steps, rest}}, p, c, {RN}, due):
  (+aw, me) = h
  (me, melt_turn(k, c, done, due, same, q, aw))

def turns_go(x: Sp.Spot, +k: Nat, {PR}, +top: T.Le(now, 19n), +p: B.Part, +c: B.Cell, +c0: B.Cell, +done: +List<Nat>, +due: +List<Nat>, +same: {{L.count(due, k) == L.count(done, k) : Nat}}, +fr: {{Sp.fresh_of(x) == False{{}} : Bool}},
  +q: {{L.count(done, k) == M.ones(Sp.live(x) && (Bool.not(Sp.fresh_of(x)) && Bool.not(B.cell_asleep(c)))) : Nat}}, +fit: Sp.Fit({RL("now")}, p, x, c, c0)) -> Turns(k, x, p, c, {RN}, due):
  match x:
    case Sp.Melt{{True{{}}, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}}:
      Empty.absurd(Turns(k, Sp.Melt{{True{{}}, did, out, gg, coal, sand, made, steps, rest}}, p, c, {RN}, due), A.true_false(fr))
    case Sp.Head{{True{{}}, +item, +quick, +du, +hh}}:
      Empty.absurd(Turns(k, Sp.Head{{True{{}}, item, quick, du, hh}}, p, c, {RN}, due), A.true_false(fr))
    case Sp.Drain{{True{{}}, +quick, +side, +du, +s}}:
      Empty.absurd(Turns(k, Sp.Drain{{True{{}}, quick, side, du, s}}, p, c, {RN}, due), A.true_false(fr))
    case Sp.Idle{{True{{}}}}:
      Empty.absurd(Turns(k, Sp.Idle{{True{{}}}}, p, c, {RN}, due), A.true_false(fr))
    case Sp.Melt{{False{{}}, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}}:
      melt_all(k, {RN}, due, done, p, c, did, out, gg, coal, sand, made, steps, rest, same, q, melt_new({RN}, p, c, c0, did, coal, sand, made, steps, rest, fit))
    case Sp.Head{{False{{}}, +item, +quick, +du, +hh}}:
      (head_new({RN}, p, c, c0, item, quick, du, hh, fit), queue_new(B.cell_asleep(c), k, done, due, same, q))
    case Sp.Drain{{False{{}}, +quick, +side, +du, +s}}:
      (drain_new({RN}, top, p, c, c0, quick, side, du, s, fit), queue_new(B.cell_asleep(c), k, done, due, same, q))
    case Sp.Idle{{False{{}}}}:
      (idle_new(p, c, c0, fit), queue_new(B.cell_asleep(c), k, done, due, same, q))
    case Sp.Rest{{}}:
      (a, h1) = fit
      (+b, d) = h1
      ((b, (b, d)), (Equal.trans(Nat, L.count(due, k), L.count(done, k), 0n, same, q), ({{==}}, {{==}})))

def turns(+k: Nat, +x: Sp.Spot, {PR}, +top: T.Le(now, 19n), +p: B.Part, +c: B.Cell, +c0: B.Cell, +done: +List<Nat>, +due: +List<Nat>, +same: {{L.count(due, k) == L.count(done, k) : Nat}}, +fit: Sp.Fit({RL("now")}, p, x, c, c0), q: Sp.Queue(k, x, c, Nil{{}}, done)) -> Turns(k, x, p, c, {RN}, due):
  (a, q1) = q
  (b, n) = q1
  turns_go(x, k, {RN}, top, p, c, c0, done, due, same, not_fresh(Sp.fresh_of(x), a), b, fit)

# ---- All blocks ----

def rev(+done: +List<Nat>) -> +List<Nat>:
  List.reverse.go(&2, Nat, done, Nil{{}})

def rev_go(xs: +List<Nat>, +ys: +List<Nat>, +k: Nat) -> {{L.count(List.reverse.go(&2, Nat, xs, ys), k) == Nat.add(L.count(xs, k), L.count(ys, k)) : Nat}}:
  match xs:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +r}}:
      +a = {{M.ones(Nat.is_eq(x, k)) : Nat}}
      +b = {{L.count(r, k) : Nat}}
      +c = {{L.count(ys, k) : Nat}}
      Equal.trans(Nat, L.count(List.reverse.go(&2, Nat, r, x <> ys), k), Nat.add(b, Nat.add(a, c)), Nat.add(Nat.add(a, b), c), rev_go(r, x <> ys, k),
        Equal.trans(Nat, Nat.add(b, Nat.add(a, c)), Nat.add(Nat.add(b, a), c), Nat.add(Nat.add(a, b), c), Equal.sym(Nat, Nat.add(Nat.add(b, a), c), Nat.add(b, Nat.add(a, c)), A.add_assoc(b, a, c)), Equal.cong(Nat, Nat, y => Nat.add(y, c), Nat.add(b, a), Nat.add(a, b), A.add_comm(b, a))))

def rev_count(+done: +List<Nat>, +k: Nat) -> {{L.count(rev(done), k) == L.count(done, k) : Nat}}:
  Equal.trans(Nat, L.count(rev(done), k), Nat.add(L.count(done, k), 0n), L.count(done, k), rev_go(done, Nil{{}}, k), A.add_zero(L.count(done, k)))

law good_wake:
  for parts: +List<B.Part>
  for xs: +List<Sp.Spot>
  for cells: +List<B.Cell>
  for olds: +List<B.Cell>
  for +ts: M.Timing
  for +o: U32
  for +g: U32
  for +vq: Nat
  for +vs: Nat
  for +m: Nat
  for +owed: Nat
  for +now: Nat
  for +top: T.Le(now, 19n)
  for +done: +List<Nat>
  for +k: Nat
  for +h: Sp.Good(parts, xs, cells, olds, {RL("now")}, Nil{{}}, done, k)
  Sp.Good(parts, wake_all(xs, cells), cells, cells, {RL("B.later(now)")}, rev(done), Nil{{}}, k)

def good_wake(parts, xs, cells, olds, {RN}, top, done, k, h):
  match parts xs cells olds:
    case Nil{{}} Nil{{}} Nil{{}} Nil{{}}:
      Unit{{}}
    case Con{{+p, +ps}} Con{{+x, +r}} Con{{+c, +cs}} Con{{+c0, +os}}:
      (hd, tl) = h
      (fit, q) = hd
      (turns(k, x, {RN}, top, p, c, c0, done, rev(done), rev_count(done, k), fit, q), good_wake(ps, r, cs, os, {RN}, top, done, 1n+k, tl))
@@MIX@@
'''
# clock lemmas before use
H=H.replace("# ---- The clock ----\n",'''# ---- The clock ----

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
''')
i=H.index("# Nothing is due, and what is done"); j=H.index("def queue_new("); H=H[:i]+"# Nothing is due, and what is done is due in the next tick.\n"+H[j:]
import itertools
MIX=""
for t in itertools.product([0,1],repeat=4):
    if len(set(t))==1: continue
    v=["pqr"[0]+"s","xs","cs","os"]; hd=["p","x","c","c0"]; tl=["ps","r","cs","os"]
    pat=" ".join("Nil{}" if not b else "Con{+%s, +%s}"%(hd[i],tl[i]) for i,b in enumerate(t))
    val=["Nil{}" if not b else "%s <> %s"%(hd[i],tl[i]) for i,b in enumerate(t)]
    MIX+=f"    case {pat}:\n      Empty.absurd(Sp.Good({val[0]}, wake_all({val[1]}, {val[2]}), {val[2]}, {val[2]}, {RL('B.later(now)')}, rev(done), Nil{{}}, k), h)\n"
H=H.replace("@@MIX@@\n",MIX)
B1=B2=""
for k,n in dict(Belt=3,Held=7,Lanes=5,Stock=8,Flips=4,Lift=3,Tray=6,Still=0).items():
    pv=", ".join(f"+x{i}" for i in range(n))
    B1+=f"    case B.{k}{{{pv}}}:\n      {{==}}\n"
for k,n in dict(Smelt=5,Held=7,Lanes=5,Stock=8,Flips=4,Lift=3,Tray=6,Still=0).items():
    pv=", ".join(f"+x{i}" for i in range(n))
    B2+=f"    case B.{k}{{{pv}}} z:\n      Empty.absurd({{due == Dr.D0{{}} : Dr.Due}}, A.false_true(h))\n"
H=H.replace("@@BELTS@@\n",B1+"\n").replace("@@NAPS@@\n",B2+"\n")
if __name__=="__main__":
    open('/home/user/mindustry-wiki/model/AutoWake.bend','w').write(imports(H,EX)+H)
