import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./PyraCredit.bend as Cr
import ./PyraFeed.bend as Fe
import ./PyraFill.bend as Fi
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# Laws on belts, stocks and the order of the updates that hold for every print.
# Written by explore/chains2/gen/bits.py from PyraSteps, PyraLoop, PyraWhole, PyraNext and PyraRuns.

def quiet(+i: Nat, +k: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +h: {G.cell_asleep(k) == False{} : Bool}) ->
    {G.settle(i, G.Moved{k, G.Work{cells, done, rest, sold, False{}, False{}}}) == G.Work{List.set(&2, G.Cell, cells, i, k), Con{i, done}, rest, sold, False{}, False{}} : G.Work}:
  %Equal.sym(Bool, G.cell_asleep(k), False{}, h) : {G.requeue(_, k, i, G.Work{cells, done, rest, sold, False{}, False{}}) == G.Work{List.set(&2, G.Cell, cells, i, k), Con{i, done}, rest, sold, False{}, False{}} : G.Work}
  {==}

def gone(+i: Nat, +k: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +h: {G.cell_asleep(k) == True{} : Bool}) ->
    {G.settle(i, G.Moved{k, G.Work{cells, done, rest, sold, False{}, False{}}}) == G.Work{List.set(&2, G.Cell, cells, i, k), done, M.swap(rest), sold, False{}, False{}} : G.Work}:
  %Equal.sym(Bool, G.cell_asleep(k), True{}, h) : {G.requeue(_, k, i, G.Work{cells, done, rest, sold, False{}, False{}}) == G.Work{List.set(&2, G.Cell, cells, i, k), done, M.swap(rest), sold, False{}, False{}} : G.Work}
  {==}

def bt(s: Li.Slid) -> On.Bt:
  match s:
    case Li.Slid{b, low, g}:
      On.Bt{b, low, 0n}

def bt_cell(+i: Nat, s: Li.Slid) -> {Li.cell_of(i, s) == On.belt(i, bt(s)) : G.Cell}:
  match s:
    case Li.Slid{b, low, g}:
      {==}

def bt_awake(+i: Nat, s: Li.Slid) -> {G.cell_asleep(On.belt(i, bt(s))) == False{} : Bool}:
  match s:
    case Li.Slid{b, low, g}:
      {==}

def bt_rest(+i: Nat, +v: Li.Slid, +cells: +List<G.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +item: Nat) ->
    {G.settle(i, G.Moved{Li.cell_of(item, v), G.Work{cells, done, rest, sold, False{}, False{}}}) == G.Work{List.set(&2, G.Cell, cells, i, On.belt(item, bt(v))), Con{i, done}, rest, sold, False{}, False{}} : G.Work}:
  %Equal.sym(G.Cell, Li.cell_of(item, v), On.belt(item, bt(v)), bt_cell(item, v)) : {G.settle(i, G.Moved{_, G.Work{cells, done, rest, sold, False{}, False{}}}) == G.Work{List.set(&2, G.Cell, cells, i, On.belt(item, bt(v))), Con{i, done}, rest, sold, False{}, False{}} : G.Work}
  quiet(i, On.belt(item, bt(v)), cells, done, rest, sold, bt_awake(item, v))

def tire(+nap: Nat) -> Nat:
  M.doze(Nat.is_lt(nap, 60n), nap)

def nap(x: On.Bt) -> Nat:
  match x:
    case On.Bt{b, low, n}:
      n

def held(x: On.Bt) -> Nat:
  match x:
    case On.Bt{b, low, n}:
      Li.count(b)

def In_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{b, low, n}:
      In.In(rs, N, q, C, E, R, lag, a, u, b, low, n)

# The outlet belt is empty when the craft ends.
def Out(x: On.Bt, +rs: +List<Ta.Page>, +r: Nat, +u0: Nat, +u3: Nat) -> Data:
  match x:
    case On.Bt{Li.P0{}, low, n}:
      M.Both({low == M.one() : U32}, T.Le(n, 60n))
    case On.Bt{b, low, n}:
      M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>)

# There may be no power yet.
def Cold(on: Bool, +lag: Nat, +top: Nat) -> Data:
  match on:
    case True{}:
      Unit
    case False{}:
      T.Le(lag, top)

def power(+late: Bool, +t: B.Tick) -> Bool:
  Bool.not(late) || B.warm_of(t)

def slept_most(n: Bool) -> T.Le(M.ones(n), 1n):
  match n:
    case True{}:
      {==}
    case False{}:
      {==}

def ones_of(+c: Bool, +b: Bool, +h: {c == b : Bool}, +n: Nat, +g: T.Le(M.ones(b), n)) -> T.Le(M.ones(c), n):
  %Equal.sym(Bool, c, b, h) : T.Le(M.ones(_), n)
  g

def seat_most(+k: Tu.Meter, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +u: Nat, +n: Nat, h: Or.Seat(k, done, todo, v, u), +g: T.Le(v, n)) -> T.Le(u, n):
  (+h1, +h2) = h
  %h2 : T.Le(_, n)
  +e = {A.le_of_eq(Nat.add(Tu.tally(done, k), Tu.tally(todo, k)), v, h1) : T.Le(Nat.add(Tu.tally(done, k), Tu.tally(todo, k)), v)}
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{1n}}], [Tu.tally(todo, k), n, Tu.tally(done, k), v], (e, (g, Unit{})), {==})

def below(n: Nat, m: Nat, +h: T.Le(n, m), +e: {Nat.is_eq(n, m) == False{} : Bool}) -> T.Le(1n+n, m):
  match n m:
    case 0n 0n:
      Empty.absurd(T.Le(1n, 0n), A.true_false(e))
    case 0n 1n+k:
      A.zero_le(k)
    case 1n+j 0n:
      h
    case 1n+j 1n+k:
      below(j, k, h, e)

def awake_as(+n: Nat, +m: Nat, +c: Bool, +h: {Nat.is_eq(n, 60n) == c : Bool}, +g: {Nat.is_eq(m, 60n) == c : Bool}) -> {Or.awake(n) == Or.awake(m) : Nat}:
  %Equal.sym(Bool, Nat.is_eq(n, 60n), c, h) : {M.ones(Bool.not(_)) == Or.awake(m) : Nat}
  %Equal.sym(Bool, Nat.is_eq(m, 60n), c, g) : {M.ones(Bool.not(c)) == M.ones(Bool.not(_)) : Nat}
  {==}

def awake_off(+n: Nat, +m: Nat, +h: {Nat.is_eq(n, 60n) == False{} : Bool}, +g: {Nat.is_eq(m, 60n) == True{} : Bool}) -> {Or.awake(n) == 1n+Or.awake(m) : Nat}:
  %Equal.sym(Bool, Nat.is_eq(n, 60n), False{}, h) : {M.ones(Bool.not(_)) == 1n+Or.awake(m) : Nat}
  %Equal.sym(Bool, Nat.is_eq(m, 60n), True{}, g) : {1n == 1n+M.ones(Bool.not(_)) : Nat}
  {==}

def dry_le(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, Li.P0{}, low, n)) -> T.Le(n, 60n):
  (w, r) = i
  (k, r2) = r
  (it, dr) = r2
  (lo, le) = dr
  le

def slid_b(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, R, lag, a, u)) -> In_b(bt(v), rs, N, q, C, E, R, lag, a, u):
  match v:
    case Li.Slid{b, low, g}:
      i

def slid_nap(v: Li.Slid) -> {Nat.is_eq(nap(bt(v)), 60n) == False{} : Bool}:
  match v:
    case Li.Slid{b, low, g}:
      {==}

def late_most(+u0: Nat, +N: Nat, +lag: Nat, +top: Nat, +w: T.Le(lag, Nat.add(top, Nat.mul(u0, N))), +h: T.Le(u0, 1n)) -> T.Le(lag, Nat.add(top, N)):
  +m = {A.mul_le_mul_r(u0, 1n, N, h) : T.Le(Nat.mul(u0, N), Nat.mul(1n, N))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.K{0n}}}], [lag, top, N, Nat.mul(u0, N)], (w, (m, Unit{})), {==})

def not_ten(a: Nat, m: Nat, h: M.No(Nat.is_lt(a, m))) -> T.Le(m, a):
  match a m:
    case +a 0n:
      A.zero_le(a)
    case 0n 1n+k:
      Empty.absurd(T.Le(1n+k, 0n), A.true_false(h))
    case 1n+b 1n+k:
      not_ten(b, k, h)

def or_right(a: Bool, +b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def two_of(+rs: +List<Ta.Page>, +speed: U32, +m: Nat, +jam: Bool, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, m, jam)), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, b, low, n)) -> M.No(U32.is_le(M.one(), Li.second(b, speed))):
  (+w, r) = i
  (k, r2) = r
  Ta.k_two(rs, speed, m, jam, ok, b, low, w, k)

def out_open(b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +r: Nat, +u0: Nat, +u3: Nat, +so: M.Yes(Li.some(b)), o: Out(On.Bt{b, low, n}, rs, r, u0, u3)) -> M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>):
  match b:
    case Li.P0{}:
      Empty.absurd(M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, Li.P0{},  low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>), M.clash(so))
    case Li.P1{h0}:
      o
    case Li.P2{h0, h1}:
      o
    case Li.P3{h0, h1, h2}:
      o

def out_slid(v: Li.Slid, +rs: +List<Ta.Page>, +r: Nat, +u0: Nat, +u3: Nat, +w: Nat, +k: Ta.Slid_k(v, rs, w), +c: In.Clear(v), +g: T.Le(Nat.add(w, u0), Nat.add(r, u3))) -> Out(bt(v), rs, r, u0, u3):
  match v:
    case Li.Slid{Li.P0{}, low, h}:
      (c, {==})
    case Li.Slid{Li.P1{h0}, low, h}:
      ({==}, (w, (k, g)))
    case Li.Slid{Li.P2{h0, h1}, low, h}:
      ({==}, (w, (k, g)))
    case Li.Slid{Li.P3{h0, h1, h2}, low, h}:
      ({==}, (w, (k, g)))

def and_no(a: Bool) -> {(a && False{}) == False{} : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

# A belt with an item needs at least one more visit.
def waits(b: Li.Pos, +low: U32, +so: M.Yes(Li.some(b))) -> M.No(Li.takes(b, low) && Ta.comes(b, False{})):
  match b:
    case Li.P0{}:
      Empty.absurd(M.No(Li.takes(Li.P0{}, low) && True{}), M.clash(so))
    case Li.P1{+h0}:
      and_no(Li.takes(Li.P1{h0}, low))
    case Li.P2{+h0, +h1}:
      and_no(Li.takes(Li.P2{h0, h1}, low))
    case Li.P3{+h0, +h1, +h2}:
      and_no(Li.takes(Li.P3{h0, h1, h2}, low))

def one_less(+v: Nat, +u0: Nat, +r: Nat, +h: T.Le(1n, v), +g: T.Le(Nat.add(v, u0), Nat.add(r, 1n))) -> T.Le(Nat.add(Nat.sub(v, 1n), u0), Nat.add(r, 0n)):
  +e = {A.le_of_eq(Nat.add(1n, Nat.sub(v, 1n)), v, A.add_sub_of_le(1n, v, h)) : T.Le(1n+Nat.sub(v, 1n), v)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}], [Nat.sub(v, 1n), u0, r, v], (e, (g, Unit{})), {==})

def held_left(v: Li.Slid) -> {In.left(v) == held(bt(v)) : Nat}:
  match v:
    case Li.Slid{b, low, g}:
      {==}

def works_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +D: Nat, +old: Nat, +old_a: Nat, i: In_b(x, rs, N, q, C, E, old, lag, old_a, u), +g: T.Le(Nat.add(Nat.mul(old_a, q), old), Nat.add(D, Nat.add(Nat.mul(a, q), R)))) -> In_b(x, rs, N, q, C, E, R, Nat.sub(lag, D), a, u):
  match x:
    case On.Bt{+b, +low, +n}:
      In.in_work(rs, N, q, C, E, R, lag, a, u, b, low, n, D, old, old_a, i, g)

def idle_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In_b(x, rs, N, q, C, E, R, lag, a, u), +e: T.Le(E, Nat.mul(5n, q)), +few: Nat, +top: Nat, +most: Nat, +ha: T.Le(a, few), +hr: T.Le(R, most),
  +h: T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(most, C))), top)) -> T.Le(lag, top):
  match x:
    case On.Bt{+b, +low, +n}:
      In.in_idle(rs, N, q, C, E, R, lag, a, u, b, low, n, i, e, few, top, most, ha, hr, h)

def step_on(r: Nat, +a: Nat, +q: Nat, +D: Nat) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(r, D)), Nat.add(D, Nat.add(Nat.mul(a, q), Nat.mul(A.pred(r), D)))):
  match r:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.K{0n}}}}, [], [Nat.mul(a, q), D], Unit{}, {==})
    case 1n++k:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [Nat.mul(a, q), D, Nat.mul(k, D)], Unit{}, {==})

def pred_up(r: Nat) -> T.Le(r, 1n+A.pred(r)):
  match r:
    case 0n:
      {==}
    case 1n++k:
      A.le_refl(k)

def less_top(+lag: Nat, +D: Nat, +N: Nat, +top: Nat, +h: T.Le(lag, Nat.add(top, N)), +g: T.Le(N, D)) -> T.Le(Nat.sub(lag, D), top):
  Su.down(lag, D, top, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{1n}}], [lag, D, top, N], (h, (g, Unit{})), {==}))

def fewer_step(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +r: Nat, +u3: Nat, +z: Nat, +h: T.Le(r, 1n+z), o: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(r, u3)))>) -> Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 0n), Nat.add(z, u3)))>:
  (+v, kg) = o
  (k, +g) = kg
  (v, (k, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}], [v, z, u3, r], (g, (h, Unit{})), {==})))

def fewer_pair(b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +r: Nat, +u3: Nat, o: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 0n), Nat.add(r, u3)))>), +so: M.Yes(Li.some(b))) -> Out(On.Bt{b, low, n}, rs, r, 0n, u3):
  match b:
    case Li.P0{}:
      Empty.absurd(Out(On.Bt{Li.P0{}, low, n}, rs, r, 0n, u3), M.clash(so))
    case Li.P1{h0}:
      o
    case Li.P2{h0, h1}:
      o
    case Li.P3{h0, h1, h2}:
      o

def fewer_at(+b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +r: Nat, +u3: Nat, +z: Nat, +h: T.Le(r, 1n+z), +so: M.Yes(Li.some(b)), o: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(r, u3)))>)) -> Out(On.Bt{b, low, n}, rs, z, 0n, u3):
  (e, sg) = o
  fewer_pair(b, low, n, rs, z, u3, (e, fewer_step(rs, b, low, r, u3, z, h, sg)), so)

def out_done(x: On.Bt, +rs: +List<Ta.Page>, +r: Nat, +u3: Nat, o: Out(x, rs, r, 1n, u3), +z: Nat, +h: T.Le(r, 1n+z)) -> Out(x, rs, z, 0n, u3):
  match x:
    case On.Bt{Li.P0{}, +low, +n}:
      o
    case On.Bt{Li.P1{+h0}, +low, +n}:
      fewer_at(Li.P1{h0}, low, n, rs, r, u3, z, h, {==}, o)
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      fewer_at(Li.P2{h0, h1}, low, n, rs, r, u3, z, h, {==}, o)
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      fewer_at(Li.P3{h0, h1, h2}, low, n, rs, r, u3, z, h, {==}, o)

def flat(+u0: Nat, +N: Nat, +lag: Nat, +top: Nat, +h: T.Le(lag, top)) -> T.Le(lag, Nat.add(top, Nat.mul(0n, N))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [lag, top], (h, Unit{}), {==})

def few(+k: Nat, +a: Nat, +h: {Nat.is_le(1n+k, a) == False{} : Bool}) -> T.Le(a, k):
  A.succ_le_of_lt(a, 1n+k, A.lt_of_le_false(1n+k, a, h))

def ones_two(c: Bool) -> {Nat.add(M.ones(Bool.not(c)), M.ones(c)) == 1n : Nat}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

# The outlet belt can't hold an item when a craft ends.
def jam_no(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +u3: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{})), +so: M.Yes(Li.some(b)), +h: T.Le(u3, 1n), o: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(0n, u3)))>) -> Empty:
  (+v, kg) = o
  (k, +g) = kg
  +w = {Ta.k_shut(rs, On.slow(), mO, False{}, ok, b, low, v, k, waits(b, low, so)) : T.Le(1n, v)}
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.K{1n}, T.V{0n}}], [v, u3], (g, (h, (w, Unit{}))), {==}))

def jam_no2(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +n: Nat, +u3: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{})), +so: M.Yes(Li.some(b)), +h: T.Le(u3, 1n), o: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(0n, u3)))>)) -> Empty:
  (e, sg) = o
  jam_no(rs, b, low, u3, mO, ok, so, h, sg)

def low_one(+low: U32, +n: Nat, o: M.Both({low == M.one() : U32}, T.Le(n, 60n))) -> {M.one() == low : U32}:
  (e, g) = o
  Equal.sym(U32, low, M.one(), e)

def empty(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      False{}

def owes(+l: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat) -> Nat:
  Cr.owes(Nat.is_le(5n, l), gn, gp, came, g)

def out_up(O: On.Bt, +rs: +List<Ta.Page>, +r: Nat, o: Out(O, rs, r, 0n, 0n)) -> Out(O, rs, r, 1n, Or.awake(nap(O))):
  match O:
    case On.Bt{Li.P0{}, low, n}:
      o
    case On.Bt{Li.P1{h0}, +low, +n}:
      (+o1, r1) = o
      (+v, r2) = r1
      (k, +g) = r2
      (o1, (v, (k, (%Equal.sym(Nat, n, 0n, o1) : T.Le(Nat.add(v, 1n), Nat.add(r, Or.awake(_))); T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [v, r], (g, Unit{}), {==})))))
    case On.Bt{Li.P2{h0, h1}, +low, +n}:
      (+o1, r1) = o
      (+v, r2) = r1
      (k, +g) = r2
      (o1, (v, (k, (%Equal.sym(Nat, n, 0n, o1) : T.Le(Nat.add(v, 1n), Nat.add(r, Or.awake(_))); T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [v, r], (g, Unit{}), {==})))))
    case On.Bt{Li.P3{h0, h1, h2}, +low, +n}:
      (+o1, r1) = o
      (+v, r2) = r1
      (k, +g) = r2
      (o1, (v, (k, (%Equal.sym(Nat, n, 0n, o1) : T.Le(Nat.add(v, 1n), Nat.add(r, Or.awake(_))); T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [v, r], (g, Unit{}), {==})))))

def in_belt(f: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +R: Nat, +lag: Nat, +a: Nat, h: Fi.In_of(f, rs, N, q, C, ew, gn, gp, g, came, R, lag, a)) ->
    M.Both(In_b(Fe.belt_of(f), rs, N, q, C, Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), R, lag, a, Or.awake(nap(Fe.belt_of(f)))), T.Le(Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), Nat.mul(5n, q))):
  match f:
    case Fe.Fr{lv, count, b, low, n, k}:
      h

# A list with nothing left to visit: the visited blocks are the next tick's order.
def turned(+k: Tu.Meter, +done: +List<Nat>, +v: Nat, +u: Nat, h: Or.Seat(k, done, Nil{}, v, u)) -> M.Both(Or.Seat(k, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v, v), {u == 0n : Nat}):
  (+h1, +h2) = h
  +e = {Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), k), Nat.add(Tu.tally(done, k), 0n), v, Tu.tally_turn(done, Nil{}, k), h1) : {Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), k) == v : Nat}}
  ((e, e), Equal.sym(Nat, 0n, u, h2))

# What each inlet owes after the tick e, given that it owed g0, g1, g2 before.
def lev(e: G.After, i: Nat) -> Nat:
  match e:
    case G.After{q, sold}:
      S.nth_nat(L.levels_of(q), i)

def lev_eq(w: G.Work, +ls: +List<Nat>, +clock: Nat, +i: Nat) -> {lev(G.close(G.Pour{ls, w}, clock, False{}), i) == S.nth_nat(ls, i) : Nat}:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def wait_of(+b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, i: In.In(rs, N, q, C, E, R, lag, a, 0n, b, low, n)) -> Nat:
  (w, h) = i
  w

def place_of(+b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +i: In.In(rs, N, q, C, E, R, lag, a, 0n, b, low, n)) -> Ta.K(rs, b, low, wait_of(b, low, n, rs, N, q, C, E, R, lag, a, i)):
  (+w, h) = i
  (k, h2) = h
  k

# What an inlet's count says about the first tick and about the rest.
def split(e: G.After, h: S.Haul, +i: Nat, +c: Bool, +gn: Nat, +gp: Nat, +g: Nat, +mt: G.Plant, +m: G.Plant, +rest: +List<S.Haul>, +ec: {S.nth_bool(S.brings_of(h), i) == c : Bool},
  +y: M.Yes(S.settles(L.look(i, h, L.live_state(G.after(mt, e))) <> L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, g))) ->
    M.Both(T.Le(owes(lev(e, i), gn, gp, c, g), gp), M.Yes(S.settles(L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, owes(lev(e, i), gn, gp, c, g)))):
  match e h:
    case G.After{+q, sold} S.Haul{+bs}:
      +z = {(%ec : M.Yes(Nat.is_le(owes(S.nth_nat(L.levels_of(q), i), gn, gp, _, g), gp) && S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, owes(S.nth_nat(L.levels_of(q), i), gn, gp, _, g))); y) : M.Yes(Nat.is_le(owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g), gp) && S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g)))}
      (M.left(Nat.is_le(owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g), gp), S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g)), z),
        M.right(Nat.is_le(owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g), gp), S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g)), z))

def held_most(O: On.Bt) -> T.Le(held(O), 3n):
  match O:
    case On.Bt{Li.P0{}, low, n}:
      {==}
    case On.Bt{Li.P1{h0}, low, n}:
      {==}
    case On.Bt{Li.P2{h0, h1}, low, n}:
      {==}
    case On.Bt{Li.P3{h0, h1, h2}, low, n}:
      {==}
