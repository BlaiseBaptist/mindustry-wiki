import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./GateBelt.bend as Gb
import ./GateDoor.bend as Gd
import ./GateRuns.bend as Th
import ./GateStock.bend as St
import ./Machine.bend as M
import ./Order.bend as Or
import ./Timing.bend as T

# The feeds of the 4x3 print. explore/gate/gen/docks.py writes this file.

# ---- Room on a belt ----

def push_room(load: M.Load, +it: M.Item, +y: U32, +next: M.Load, +in: {M.push(load, it, y) == Some{next} : Maybe<&2, M.Load>}) -> {Arr.room(load) == 1n+Arr.room(next) : Nat}:
  match load:
    case M.Empty{}:
      %En.unsome(M.One{it, y}, next, in) : {3n == 1n+Arr.room(_) : Nat}
      {==}
    case M.One{+a, +p}:
      %En.unsome(M.Two{a, p, it, y}, next, in) : {2n == 1n+Arr.room(_) : Nat}
      {==}
    case M.Two{+a, +p, +b, +q}:
      %En.unsome(M.Three{a, p, b, q, it, y}, next, in) : {1n == 1n+Arr.room(_) : Nat}
      {==}
    case M.Three{+a, +p, +b, +q, +c, +r}:
      Empty.absurd({0n == 1n+Arr.room(next) : Nat}, En.full_no(next, in))

def row_room(d: Dr.Due, load: M.Load, +o: U32, +v: Nat, +c: Nat, +it: M.Item, row: Dr.Row(o, v, c, it, d, load)) -> {Nat.add(Arr.room(load), Dr.many(d)) == 3n : Nat}:
  match d load:
    case Dr.D0{} M.Empty{}:
      {==}
    case Dr.D1{+e} M.One{+a, +p}:
      {==}
    case Dr.D2{+e, +f} M.Two{+a, +p, +b, +q}:
      {==}
    case Dr.D3{+e, +f, +h} M.Three{+a, +p, +b, +q, +k, +r}:
      {==}
    case Dr.D0{} M.One{+a, +p}:
      Empty.absurd({2n == 3n : Nat}, row)
    case Dr.D0{} M.Two{+a, +p, +b, +q}:
      Empty.absurd({1n == 3n : Nat}, row)
    case Dr.D0{} M.Three{+a, +p, +b, +q, +k, +r}:
      Empty.absurd({0n == 3n : Nat}, row)
    case Dr.D1{+e} M.Empty{}:
      Empty.absurd({4n == 3n : Nat}, row)
    case Dr.D1{+e} M.Two{+a, +p, +b, +q}:
      Empty.absurd({2n == 3n : Nat}, row)
    case Dr.D1{+e} M.Three{+a, +p, +b, +q, +k, +r}:
      Empty.absurd({1n == 3n : Nat}, row)
    case Dr.D2{+e, +f} M.Empty{}:
      Empty.absurd({5n == 3n : Nat}, row)
    case Dr.D2{+e, +f} M.One{+a, +p}:
      Empty.absurd({4n == 3n : Nat}, row)
    case Dr.D2{+e, +f} M.Three{+a, +p, +b, +q, +k, +r}:
      Empty.absurd({2n == 3n : Nat}, row)
    case Dr.D3{+e, +f, +h} M.Empty{}:
      Empty.absurd({6n == 3n : Nat}, row)
    case Dr.D3{+e, +f, +h} M.One{+a, +p}:
      Empty.absurd({5n == 3n : Nat}, row)
    case Dr.D3{+e, +f, +h} M.Two{+a, +p, +b, +q}:
      Empty.absurd({4n == 3n : Nat}, row)

def few_room(load: M.Load) -> T.Le(1n+Arr.room(load), 6n):
  match load:
    case M.Empty{}:
      {==}
    case M.One{a, p}:
      {==}
    case M.Two{a, p, b, q}:
      {==}
    case M.Three{a, p, b, q, c, r}:
      {==}

# n items more leave less room.
def less_room(+x: Nat, +y: Nat, +a: Nat, +b: Nat, +m: Nat, +ex: {Nat.add(x, a) == 3n : Nat}, +ey: {Nat.add(y, b) == 3n : Nat}, +more: {b == Nat.add(a, 1n+m) : Nat}) -> T.Le(1n+y, x):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, [T.Claim{T.K{3n}, T.Plus{T.V{0n}, T.V{2n}}}, T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.K{3n}}, T.Claim{T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{4n}}}, T.V{3n}}],
    [x, y, a, b, m], (A.le_of_eq(3n, Nat.add(x, a), Equal.sym(Nat, Nat.add(x, a), 3n, ex)), (A.le_of_eq(Nat.add(y, b), 3n, ey),
      (A.le_of_eq(Nat.add(a, 1n+m), b, Equal.sym(Nat, b, Nat.add(a, 1n+m), more)), Unit{}))), {==})

# ---- A feed ----

# e: the tick, z: the print before the feed, todo: the update list.
type Dock is Data:
  Dock{e: Th.Env, z: Th.Z, todo: +List<Nat>}

def d_e(d: Dock) -> Th.Env:
  match d:
    case Dock{e, z, todo}:
      e

def d_z(d: Dock) -> Th.Z:
  match d:
    case Dock{e, z, todo}:
      z

def d_todo(d: Dock) -> +List<Nat>:
  match d:
    case Dock{e, z, todo}:
      todo

# The entrance is open: a gap lies behind the last item.
def Clear(+load: M.Load) -> Data:
  {U32.is_le(M.gap(), Dr.lowest(load)) == True{} : Bool}

def Close(+load: M.Load) -> Data:
  {U32.is_le(M.gap(), Dr.lowest(load)) == False{} : Bool}

def open_if(b: Bool, +load: M.Load, +it: M.Item, +y: U32, +low: U32, +h: {B.taken(B.belt_in(Bool.and(b, True{}), load, it, y, low)) == True{} : Bool}) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, A.false_true(h))

def as_low(+low: U32, +load: M.Load, +b: Bool, +lw: {low == Dr.lowest(load) : U32}, +h: {M.open(low, False{}) == b : Bool}) -> {U32.is_le(M.gap(), Dr.lowest(load)) == b : Bool}:
  %lw : {U32.is_le(M.gap(), _) == b : Bool}
  h

# A clear belt holds two items at most, so it is not full.
def not_full(+load: M.Load, +d: Dr.Due, +o: U32, +v: Nat, +c: Nat, +it: M.Item, +e: Nat, +f: Nat, +full: T.Le(3n, Dr.many(d)), t: Gd.Tight(o, v, c, it, e, f, load, d)) -> Empty:
  (+d2, t1) = t
  (a, t2) = t1
  (+m, t3) = t2
  +two = {M.snd(T.Le(Dr.rear(d2), f), T.Le(Dr.many(d2), 2n), t3) : T.Le(Dr.many(d2), 2n)}
  +h = {(%m : T.Le(_, 2n)
    two) : T.Le(Dr.many(d), 2n)}
  A.false_true(A.le_trans(3n, Dr.many(d), 2n, full, h))

def push_apart(load: M.Load, +it: M.Item, +y: U32, +next: M.Load, +in: {M.push(load, it, y) == Some{next} : Maybe<&2, M.Load>}, +yy: U32, +z: T.Below(y, yy)) -> Gb.Young(yy, next):
  match load:
    case M.Empty{}:
      %En.unsome(M.One{it, y}, next, in) : Gb.Young(yy, _)
      z
    case M.One{+a, +p}:
      %En.unsome(M.Two{a, p, it, y}, next, in) : Gb.Young(yy, _)
      Inr{z}
    case M.Two{+a, +p, +b, +q}:
      %En.unsome(M.Three{a, p, b, q, it, y}, next, in) : Gb.Young(yy, _)
      Inr{Inr{z}}
    case M.Three{+a, +p, +b, +q, +c, +r}:
      Empty.absurd(Gb.Young(yy, next), En.full_no(next, in))

def no_push(load: M.Load, +it: M.Item, +y: U32, +low: U32, d: Dr.Due, +o: U32, +v: Nat, +c: Nat, row: Dr.Row(o, v, c, it, d, load), +no: {B.taken(B.belted(M.push(load, it, y), low)) == False{} : Bool}) -> T.Le(3n, Dr.many(d)):
  match load d:
    case M.Three{+a, +p, +b, +q, +k, +r} Dr.D3{+e, +f, +h}:
      {==}
    case M.Three{+a, +p, +b, +q, +k, +r} Dr.D0{}:
      Empty.absurd(T.Le(3n, 0n), row)
    case M.Three{+a, +p, +b, +q, +k, +r} Dr.D1{+e}:
      Empty.absurd(T.Le(3n, 1n), row)
    case M.Three{+a, +p, +b, +q, +k, +r} Dr.D2{+e, +f}:
      Empty.absurd(T.Le(3n, 2n), row)
    case M.Empty{} x:
      Empty.absurd(T.Le(3n, Dr.many(x)), A.true_false(no))
    case M.One{+a, +p} x:
      Empty.absurd(T.Le(3n, Dr.many(x)), A.true_false(no))
    case M.Two{+a, +p, +b, +q} x:
      Empty.absurd(T.Le(3n, Dr.many(x)), A.true_false(no))

# The belt says no because of its last item: a full one is not clear.
def why_no(free: Bool, clear: Bool, +load: M.Load, +it: M.Item, +y: U32, +low: U32, +d: Dr.Due, +o: U32, +v: Nat, +c: Nat, +e: Nat, +f: Nat, +is0: {M.open(low, False{}) == free : Bool}, +is1: {U32.is_le(M.gap(), Dr.lowest(load)) == clear : Bool}, +row: Dr.Row(o, v, c, it, d, load), +lo: {low == Dr.lowest(load) : U32},
  +no: {B.taken(B.belt_in(Bool.and(free, True{}), load, it, y, low)) == False{} : Bool}, tight: @+up:Clear(load) -> Gd.Tight(o, v, c, it, e, f, load, d)) -> Close(load):
  match free clear:
    case False{} x:
      as_low(low, load, False{}, lo, is0)
    case True{} False{}:
      is1
    case True{} True{}:
      Empty.absurd(Close(load), not_full(load, d, o, v, c, it, e, f, no_push(load, it, y, low, d, o, v, c, row, no), tight(is1)))

# ---- Coal: belt 6 ----

def CoalFirm(+d: Dock) -> Data:
  M.Both(Dr.Wide(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n), M.Both({M.gap() == Th.e_g(d_e(d)) : U32}, M.Both(T.Le(Nat.add(Nat.mul(7n, Th.e_v(d_e(d))), T.val(Th.e_g(d_e(d)))), T.val(Th.e_o(d_e(d)))), M.Both(Gb.Marks(Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d))), M.Both(Gd.Room(Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_pp(d_e(d)), Th.e_v(d_e(d)), 5n, 3n, 8n), M.Both(Th.Lane(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, Th.z_coal(d_z(d))), M.Both({Th.s_low(Th.z_coal(d_z(d))) == Dr.lowest(Th.s_load(Th.z_coal(d_z(d)))) : U32}, M.Both(Gb.Apart(Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), Th.s_load(Th.z_coal(d_z(d)))), T.Below(M.entry(False{}), Th.e_y0(d_e(d)))))))))))

def coalfirm_wide(+d: Dock, all: CoalFirm(d)) -> Dr.Wide(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x0

def coalfirm_gap(+d: Dock, all: CoalFirm(d)) -> {M.gap() == Th.e_g(d_e(d)) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x1

def coalfirm_short(+d: Dock, all: CoalFirm(d)) -> T.Le(Nat.add(Nat.mul(7n, Th.e_v(d_e(d))), T.val(Th.e_g(d_e(d)))), T.val(Th.e_o(d_e(d)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x2

def coalfirm_marks(+d: Dock, all: CoalFirm(d)) -> Gb.Marks(Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x3

def coalfirm_rm(+d: Dock, all: CoalFirm(d)) -> Gd.Room(Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_pp(d_e(d)), Th.e_v(d_e(d)), 5n, 3n, 8n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x4

def coalfirm_lane(+d: Dock, all: CoalFirm(d)) -> Th.Lane(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, Th.z_coal(d_z(d))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x5

def coalfirm_low(+d: Dock, all: CoalFirm(d)) -> {Th.s_low(Th.z_coal(d_z(d))) == Dr.lowest(Th.s_load(Th.z_coal(d_z(d)))) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x6

def coalfirm_apart(+d: Dock, all: CoalFirm(d)) -> Gb.Apart(Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), Th.s_load(Th.z_coal(d_z(d)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x7

def coalfirm_zero(+d: Dock, all: CoalFirm(d)) -> T.Below(M.entry(False{}), Th.e_y0(d_e(d))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x8

def CoalNew(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool) -> Data:
  M.Both(Th.Lane(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, s), M.Both({Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(Th.z_coal(d_z(d)))), n) : Nat}, M.Both(T.Le(Dr.rear(Th.s_due(s)), Nat.add(8n, Nat.mul(5n, n))), M.Both({Th.s_nap(s) == 0n : Nat}, M.Both({woke == Nat.is_eq(Th.s_nap(Th.z_coal(d_z(d))), 60n) : Bool}, M.Both(Gb.Apart(Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), Th.s_load(s)), M.Both({Th.s_low(s) == Th.s_low(Th.z_coal(d_z(d))) : U32}, Gb.Young(Th.e_y0(d_e(d)), Th.s_load(s)))))))))

def coalnew_lane(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: CoalNew(d, n, s, woke)) -> Th.Lane(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, s):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x0

def coalnew_many(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: CoalNew(d, n, s, woke)) -> {Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(Th.z_coal(d_z(d)))), n) : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x1

def coalnew_rear(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: CoalNew(d, n, s, woke)) -> T.Le(Dr.rear(Th.s_due(s)), Nat.add(8n, Nat.mul(5n, n))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x2

def coalnew_nap(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: CoalNew(d, n, s, woke)) -> {Th.s_nap(s) == 0n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x3

def coalnew_woke(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: CoalNew(d, n, s, woke)) -> {woke == Nat.is_eq(Th.s_nap(Th.z_coal(d_z(d))), 60n) : Bool}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x4

def coalnew_apart(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: CoalNew(d, n, s, woke)) -> Gb.Apart(Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), Th.s_load(s)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x5

def coalnew_low(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: CoalNew(d, n, s, woke)) -> {Th.s_low(s) == Th.s_low(Th.z_coal(d_z(d))) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x6

def coalnew_young(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: CoalNew(d, n, s, woke)) -> Gb.Young(Th.e_y0(d_e(d)), Th.s_load(s)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x7

def CoalGrew(+d: Dock, n: Nat, +s: Th.Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({s == Th.z_coal(d_z(d)) : Th.Strip}, {woke == False{} : Bool})
    case 1n++m:
      CoalNew(d, 1n+m, s, woke)

def with_coal(+z: Th.Z, +s: Th.Strip) -> Th.Z:
  Th.Z{Th.z_a(z), Th.z_b(z), Th.z_f(z), s, Th.z_sand(z), Th.z_out(z), Th.z_n7(z), Th.z_n8(z), Th.z_done(z), Th.z_sold(z), Th.z_v(z)}

def coal_work(+d: Dock, +s: Th.Strip, +woke: Bool) -> B.Work:
  Th.work_at(with_coal(d_z(d), s), M.wake(woke, 6n, d_todo(d)))

def coal_site(+d: Dock) -> Dr.Site:
  Dr.Site{Th.plan(d_e(d)), Th.e_k(d_e(d)), 7n, Some{6n}, Game.West{}, M.Coal{}}

# n items came onto the belt.
def CoalAt(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work) -> Data:
  Sigma<&2, &2, Th.Strip, +s => Sigma<&2, &2, Bool, +woke => M.Both({Th.s_load(s) == load : M.Load}, M.Both({w == coal_work(d, s, woke) : B.Work}, M.Both(CoalFirm(d), CoalGrew(d, n, s, woke))))>>

def CoalShut(+d: Dock, +load: M.Load) -> Data:
  St.OneOf(M.Both(Close(Th.s_load(Th.z_coal(d_z(d)))), T.Le(8n, Dr.rear(Th.s_due(Th.z_coal(d_z(d)))))), T.Le(1n+Arr.room(load), Arr.room(Th.s_load(Th.z_coal(d_z(d))))))

def CoalEnters(+d: Dock, +n: Nat, +load: M.Load, +got: Maybe<&2, B.Work>) -> Type:
  Arr.Enters(~Dock, ~(x => m => l => v => CoalAt(x, m, l, v)), ~(x => coal_site(x)), ~(x => l => CoalShut(x, l)), d, n, load, got)

def coal_free(+s: Th.Strip) -> Maybe<&2, B.Cell>:
  B.belt_in(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Coal{}, M.entry(False{}), Th.s_low(s))

def coal_row(+d: Dock, +firm: CoalFirm(d)) -> Dr.Row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Coal{}, Th.s_due(Th.z_coal(d_z(d))), Th.s_load(Th.z_coal(d_z(d)))):
  Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, Th.z_coal(d_z(d)), coalfirm_lane(d, firm))

def coal_tight(+d: Dock, +firm: CoalFirm(d), +up: Clear(Th.s_load(Th.z_coal(d_z(d))))) -> Gd.Tight(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Coal{}, 3n, 8n, Th.s_load(Th.z_coal(d_z(d))), Th.s_due(Th.z_coal(d_z(d)))):
  Gd.tight(Th.s_load(Th.z_coal(d_z(d))), Th.s_due(Th.z_coal(d_z(d))), Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), coalfirm_marks(d, firm), Th.e_v(d_e(d)), 5n, M.Coal{}, 3n, 8n, coalfirm_rm(d, firm), coal_row(d, firm), coalfirm_apart(d, firm), up)

def coal_shut_low(+d: Dock, +firm: CoalFirm(d), +no: {B.taken(coal_free(Th.z_coal(d_z(d)))) == False{} : Bool}) -> Close(Th.s_load(Th.z_coal(d_z(d)))):
  why_no(M.open(Th.s_low(Th.z_coal(d_z(d))), False{}), U32.is_le(M.gap(), Dr.lowest(Th.s_load(Th.z_coal(d_z(d))))), Th.s_load(Th.z_coal(d_z(d))), M.Coal{}, M.entry(False{}), Th.s_low(Th.z_coal(d_z(d))), Th.s_due(Th.z_coal(d_z(d))), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 3n, 8n, {==}, {==}, coal_row(d, firm), coalfirm_low(d, firm), no, +up => coal_tight(d, firm, up))

def coal_shut_far(+d: Dock, +firm: CoalFirm(d), +lo: Close(Th.s_load(Th.z_coal(d_z(d))))) -> T.Le(8n, Dr.rear(Th.s_due(Th.z_coal(d_z(d))))):
  En.shut_is(Th.s_load(Th.z_coal(d_z(d))), Th.s_due(Th.z_coal(d_z(d))), Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_v(d_e(d)), 5n, 7n, M.Coal{}, coalfirm_gap(d, firm), coalfirm_short(d, firm), {==}, coal_row(d, firm), Inl{(lo, Unit{})})

def coal_shut(n: Nat, +d: Dock, +s: Th.Strip, +woke: Bool, +firm: CoalFirm(d), gr: CoalGrew(d, n, s, woke), +no: {B.taken(coal_free(s)) == False{} : Bool}) -> CoalShut(d, Th.s_load(s)):
  match n:
    case 0n:
      (es, ew) = gr
      +e2 = es
      +lo = {coal_shut_low(d, firm, (%e2 : {B.taken(coal_free(_)) == False{} : Bool}
        no)) : Close(Th.s_load(Th.z_coal(d_z(d))))}
      Inl{(lo, coal_shut_far(d, firm, lo))}
    case 1n+k:
      +m = k
      +g = gr
      Inr{less_room(Arr.room(Th.s_load(Th.z_coal(d_z(d)))), Arr.room(Th.s_load(s)), Dr.many(Th.s_due(Th.z_coal(d_z(d)))), Dr.many(Th.s_due(s)), m,
        row_room(Th.s_due(Th.z_coal(d_z(d))), Th.s_load(Th.z_coal(d_z(d))), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Coal{}, coal_row(d, firm)),
        row_room(Th.s_due(s), Th.s_load(s), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Coal{}, Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, s, coalnew_lane(d, 1n+m, s, woke, g))),
        coalnew_many(d, 1n+m, s, woke, g))}

def coal_next(+s: Th.Strip, +load: M.Load, +dd: Dr.Due) -> Th.Strip:
  Th.Strip{load, Th.s_low(s), 0n, dd, Th.s_room(s)}

# One item more, and the list with it.
def CoalStep(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +next: M.Load) -> Data:
  Sigma<&2, &2, Dr.Due, +dd => Sigma<&2, &2, Bool, +w2 => M.Both({M.wake(Nat.is_eq(Th.s_nap(s), 60n), 6n, M.wake(woke, 6n, d_todo(d))) == M.wake(w2, 6n, d_todo(d)) : +List<Nat>}, CoalGrew(d, 1n+n, coal_next(s, next, dd), w2))>>

def coal_rear(+m: Nat, +r: Nat, +q: Nat, +old: T.Le(q, Nat.add(8n, Nat.mul(5n, m))), g: En.Grown(5n, 12n, q, r)) -> T.Le(r, Nat.add(8n, Nat.mul(5n, 1n+m))):
  match g:
    case Inl{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.K{12n}}}], [r, m], (h, Unit{}), {==})
    case Inr{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{5n}}}, T.Claim{T.V{2n}, T.Plus{T.K{8n}, T.Times{5n, T.V{1n}}}}], [r, m, q], (h, (old, Unit{})), {==})

def coal_tall(d: Dr.Due, +h: T.Le(Dr.rear(d), 8n)) -> T.Le(Dr.rear(d), 1n+Dr.roof(Dr.many(d), 12n, 5n)):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{+e}:
      A.le_trans(e, 8n, 1n+12n, h, {==})
    case Dr.D2{+e, +f}:
      A.le_trans(f, 8n, 1n+Nat.add(12n, 5n), h, {==})
    case Dr.D3{+e, +f, +g}:
      A.le_trans(g, 8n, 1n+Nat.add(Nat.add(12n, 5n), 5n), h, {==})

def coal_comes(+d: Dock, +firm: CoalFirm(d), +load: M.Load, +next: M.Load, +dd: Dr.Due, +row: Dr.Row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Coal{}, dd, load), +tall: T.Le(Dr.rear(dd), 1n+Dr.roof(Dr.many(dd), 12n, 5n)), +in: {M.push(load, M.Coal{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}) -> Gd.Comes(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Coal{}, 12n, 12n, dd, next):
  Gd.comes_is(load, dd, next, Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, 12n, M.Coal{}, M.entry(False{}), {==}, Th.from_start(Th.e_o(d_e(d)), M.entry(False{}), Nat.mul(1n+12n, Th.e_v(d_e(d))), Dr.fst(T.Le(T.val(Th.e_o(d_e(d))), Nat.mul(1n+12n, Th.e_v(d_e(d)))), T.Le(5n, 12n), coalfirm_wide(d, firm))), A.le_refl(12n), row, tall, in)

def coal_put_a(+d: Dock, +firm: CoalFirm(d), +next: M.Load, +in: {M.push(Th.s_load(Th.z_coal(d_z(d))), M.Coal{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, t: Gd.Tight(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Coal{}, 3n, 8n, Th.s_load(Th.z_coal(d_z(d))), Th.s_due(Th.z_coal(d_z(d))))) -> CoalStep(d, 0n, Th.z_coal(d_z(d)), False{}, next):
  (+dd, t1) = t
  (+row, t2) = t1
  (+m, t3) = t2
  (+r, two) = t3
  +x = {coal_comes(d, firm, Th.s_load(Th.z_coal(d_z(d))), next, dd, row, coal_tall(dd, r), in) : Gd.Comes(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Coal{}, 12n, 12n, dd, next)}
  +many = Th.got_many(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, 12n, M.Coal{}, dd, next, x)
  (En.added(dd, 5n, 12n), (Nat.is_eq(Th.s_nap(Th.z_coal(d_z(d))), 60n), ({==},
    ((Th.got_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, 12n, M.Coal{}, dd, next, x), (Th.got_tall(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, 12n, M.Coal{}, dd, next, x), Inr{{==}})),
    (Equal.trans(Nat, Dr.many(En.added(dd, 5n, 12n)), 1n+Dr.many(dd), Nat.add(Dr.many(Th.s_due(Th.z_coal(d_z(d)))), 1n), many, (%m : {1n+Dr.many(dd) == Nat.add(_, 1n) : Nat}
      Th.plus_one(Dr.many(dd)))),
    (coal_rear(0n, Dr.rear(En.added(dd, 5n, 12n)), Dr.rear(dd), r, Th.got_grown(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, 12n, M.Coal{}, dd, next, x)),
    ({==}, ({==}, (Gd.apart_more(Th.s_load(Th.z_coal(d_z(d))), next, Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), coalfirm_marks(d, firm), M.Coal{}, coalfirm_apart(d, firm), in),
    ({==}, push_apart(Th.s_load(Th.z_coal(d_z(d))), M.Coal{}, M.entry(False{}), next, in, Th.e_y0(d_e(d)), coalfirm_zero(d, firm))))))))))))

def coal_put_b(+d: Dock, +firm: CoalFirm(d), +m: Nat, +s: Th.Strip, +woke: Bool, +next: M.Load, +in: {M.push(Th.s_load(s), M.Coal{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, +was: CoalNew(d, 1n+m, s, woke)) -> CoalStep(d, 1n+m, s, woke, next):
  +la = {coalnew_lane(d, 1n+m, s, woke, was) : Th.Lane(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, s)}
  +x = {coal_comes(d, firm, Th.s_load(s), next, Th.s_due(s), Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, s, la), Th.lane_tall(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, s, la), in) : Gd.Comes(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Coal{}, 12n, 12n, Th.s_due(s), next)}
  +many = Th.got_many(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, 12n, M.Coal{}, Th.s_due(s), next, x)
  (En.added(Th.s_due(s), 5n, 12n), (woke, ((%Equal.sym(Nat, Th.s_nap(s), 0n, coalnew_nap(d, 1n+m, s, woke, was)) : {M.wake(Nat.is_eq(_, 60n), 6n, M.wake(woke, 6n, d_todo(d))) == M.wake(woke, 6n, d_todo(d)) : +List<Nat>}
      {==}),
    ((Th.got_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, 12n, M.Coal{}, Th.s_due(s), next, x), (Th.got_tall(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, 12n, M.Coal{}, Th.s_due(s), next, x), Inr{{==}})),
    (Th.more_many(Dr.many(En.added(Th.s_due(s), 5n, 12n)), Dr.many(Th.s_due(s)), Dr.many(Th.s_due(Th.z_coal(d_z(d)))), 1n+m, many, coalnew_many(d, 1n+m, s, woke, was)),
    (coal_rear(1n+m, Dr.rear(En.added(Th.s_due(s), 5n, 12n)), Dr.rear(Th.s_due(s)), coalnew_rear(d, 1n+m, s, woke, was), Th.got_grown(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, 12n, M.Coal{}, Th.s_due(s), next, x)),
    ({==}, (coalnew_woke(d, 1n+m, s, woke, was), (Gd.apart_more(Th.s_load(s), next, Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), coalfirm_marks(d, firm), M.Coal{}, coalnew_apart(d, 1n+m, s, woke, was), in),
    (coalnew_low(d, 1n+m, s, woke, was), push_apart(Th.s_load(s), M.Coal{}, M.entry(False{}), next, in, Th.e_y0(d_e(d)), coalfirm_zero(d, firm))))))))))))

def coal_put(n: Nat, +d: Dock, +firm: CoalFirm(d), +s: Th.Strip, +woke: Bool, +next: M.Load, +gr: CoalGrew(d, n, s, woke), +ok: {M.open(Th.s_low(s), False{}) == True{} : Bool}, +in: {M.push(Th.s_load(s), M.Coal{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}) -> CoalStep(d, n, s, woke, next):
  match n:
    case 0n:
      +es = {M.fst({s == Th.z_coal(d_z(d)) : Th.Strip}, {woke == False{} : Bool}, gr) : {s == Th.z_coal(d_z(d)) : Th.Strip}}
      +ew = {M.snd({s == Th.z_coal(d_z(d)) : Th.Strip}, {woke == False{} : Bool}, gr) : {woke == False{} : Bool}}
      %Equal.sym(Bool, woke, False{}, ew) : CoalStep(d, 0n, s, _, next)
      %Equal.sym(Th.Strip, s, Th.z_coal(d_z(d)), es) : CoalStep(d, 0n, _, False{}, next)
      coal_put_a(d, firm, next, (%es : {M.push(Th.s_load(_), M.Coal{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}
        in), coal_tight(d, firm, as_low(Th.s_low(Th.z_coal(d_z(d))), Th.s_load(Th.z_coal(d_z(d))), True{}, coalfirm_low(d, firm), (%es : {M.open(Th.s_low(_), False{}) == True{} : Bool}
          ok))))
    case 1n++m:
      coal_put_b(d, firm, m, s, woke, next, in, gr)

def coal_puts(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: CoalFirm(d), +next: M.Load, +in: {M.push(Th.s_load(s), M.Coal{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, x: CoalStep(d, n, s, woke, next)) ->
    CoalEnters(d, n, Th.s_load(s), Some{B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{6n}, coal_work(d, s, woke))}):
  (+dd, x1) = x
  (+w2, y) = x1
  (+eq, +g) = y
  Inr{(next, (B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{6n}, coal_work(d, s, woke)), ({==}, (push_room(Th.s_load(s), M.Coal{}, M.entry(False{}), next, in),
    (coal_next(s, next, dd), (w2, ({==}, ((%eq : {Th.work_at(with_coal(d_z(d), coal_next(s, next, dd)), M.wake(Nat.is_eq(Th.s_nap(s), 60n), 6n, M.wake(woke, 6n, d_todo(d)))) == Th.work_at(with_coal(d_z(d), coal_next(s, next, dd)), _) : B.Work}
      {==}), (firm, g)))))))))}

def coal_takes(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: CoalFirm(d), +gr: CoalGrew(d, n, s, woke), +ok: {M.open(Th.s_low(s), False{}) == True{} : Bool},
  x: Th.Taken(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Coal{}, M.entry(False{}), Th.s_low(s))) -> CoalEnters(d, n, Th.s_load(s), Some{B.stored(coal_free(s), Nat.is_eq(Th.s_nap(s), 60n), Some{6n}, coal_work(d, s, woke))}):
  (+next, y) = x
  (+in, +is0) = y
  %Equal.sym(Maybe<&2, B.Cell>, coal_free(s), Some{B.Belt{next, Th.s_low(s), 0n}}, is0) : CoalEnters(d, n, Th.s_load(s), Some{B.stored(_, Nat.is_eq(Th.s_nap(s), 60n), Some{6n}, coal_work(d, s, woke))})
  coal_puts(d, n, s, woke, firm, next, in, coal_put(n, d, firm, s, woke, next, gr, ok, in))

def coal_sent(ok: Bool, +d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: CoalFirm(d), +gr: CoalGrew(d, n, s, woke), +is0: {B.taken(coal_free(s)) == ok : Bool}) ->
    CoalEnters(d, n, Th.s_load(s), B.sent(ok, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{6n}, Game.West{}, Dr.giver(coal_site(d)), M.Coal{}, coal_work(d, s, woke))):
  match ok:
    case False{}:
      Inl{({==}, coal_shut(n, d, s, woke, firm, gr, is0))}
    case True{}:
      coal_takes(d, n, s, woke, firm, gr, open_if(M.open(Th.s_low(s), False{}), Th.s_load(s), M.Coal{}, M.entry(False{}), Th.s_low(s), is0), Th.belt_got(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Coal{}, M.entry(False{}), Th.s_low(s), is0))

def coal_give(+d: Dock, +w: B.Work) -> Maybe<&2, B.Work>:
  B.give(Dr.parts_of(coal_site(d)), Dr.tick_of(coal_site(d)), Dr.front_of(coal_site(d)), Dr.rot_of(coal_site(d)), Dr.giver(coal_site(d)), Dr.item_of(coal_site(d)), w)

def coal_enter(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work, +h: CoalAt(d, n, load, w)) -> CoalEnters(d, n, load, coal_give(d, w)):
  (+s, h2) = h
  (+woke, h3) = h2
  (+el, h4) = h3
  (+ew, h5) = h4
  (+firm, +gr) = h5
  %el : CoalEnters(d, n, _, coal_give(d, w))
  %Equal.sym(B.Work, w, coal_work(d, s, woke), ew) : CoalEnters(d, n, Th.s_load(s), coal_give(d, _))
  coal_sent(B.taken(coal_free(s)), d, n, s, woke, firm, gr, {==})

# All that the feed gives in this tick.
def coal_fills(+d: Dock, +unit: Nat, +level: Nat, +firm: CoalFirm(d)) ->
    Arr.Filled(~Dock, ~(x => m => l => v => CoalAt(x, m, l, v)), ~(x => coal_site(x)), ~(x => l => CoalShut(x, l)), d, unit, level,
      B.fill.go(6n, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{6n}, Game.West{}, 7n, unit, M.Coal{}, B.Fill{level, 0n, Th.work_at(d_z(d), d_todo(d))})):
  Arr.fill_is(~Dock, ~(x => m => l => v => CoalAt(x, m, l, v)), ~(x => coal_site(x)), ~(x => l => CoalShut(x, l)), ~coal_enter, 6n, d, unit, level, level, 0n, Th.s_load(Th.z_coal(d_z(d))), Th.work_at(d_z(d), d_todo(d)),
    (Th.z_coal(d_z(d)), (False{}, ({==}, ({==}, (firm, ({==}, {==})))))), A.add_zero(level), few_room(Th.s_load(Th.z_coal(d_z(d)))))

# ---- Sand: belt 2 ----

def SandFirm(+d: Dock) -> Data:
  M.Both(Dr.Wide(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n), M.Both({M.gap() == Th.e_g(d_e(d)) : U32}, M.Both(T.Le(Nat.add(Nat.mul(17n, Th.e_u(d_e(d))), T.val(Th.e_g(d_e(d)))), T.val(Th.e_o(d_e(d)))), M.Both(Gb.Marks(Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d))), M.Both(Gd.Room(Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_pp(d_e(d)), Th.e_u(d_e(d)), 12n, 6n, 18n), M.Both(Th.Lane(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, M.Sand{}, Th.z_sand(d_z(d))), M.Both({Th.s_low(Th.z_sand(d_z(d))) == Dr.lowest(Th.s_load(Th.z_sand(d_z(d)))) : U32}, M.Both(Gb.Apart(Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), Th.s_load(Th.z_sand(d_z(d)))), T.Below(M.entry(False{}), Th.e_y0(d_e(d)))))))))))

def sandfirm_wide(+d: Dock, all: SandFirm(d)) -> Dr.Wide(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x0

def sandfirm_gap(+d: Dock, all: SandFirm(d)) -> {M.gap() == Th.e_g(d_e(d)) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x1

def sandfirm_short(+d: Dock, all: SandFirm(d)) -> T.Le(Nat.add(Nat.mul(17n, Th.e_u(d_e(d))), T.val(Th.e_g(d_e(d)))), T.val(Th.e_o(d_e(d)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x2

def sandfirm_marks(+d: Dock, all: SandFirm(d)) -> Gb.Marks(Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x3

def sandfirm_rm(+d: Dock, all: SandFirm(d)) -> Gd.Room(Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_pp(d_e(d)), Th.e_u(d_e(d)), 12n, 6n, 18n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x4

def sandfirm_lane(+d: Dock, all: SandFirm(d)) -> Th.Lane(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, M.Sand{}, Th.z_sand(d_z(d))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x5

def sandfirm_low(+d: Dock, all: SandFirm(d)) -> {Th.s_low(Th.z_sand(d_z(d))) == Dr.lowest(Th.s_load(Th.z_sand(d_z(d)))) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x6

def sandfirm_apart(+d: Dock, all: SandFirm(d)) -> Gb.Apart(Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), Th.s_load(Th.z_sand(d_z(d)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x7

def sandfirm_zero(+d: Dock, all: SandFirm(d)) -> T.Below(M.entry(False{}), Th.e_y0(d_e(d))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, x8)))))))) = all
  x8

def SandNew(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool) -> Data:
  M.Both(Th.Lane(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, M.Sand{}, s), M.Both({Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(Th.z_sand(d_z(d)))), n) : Nat}, M.Both(T.Le(Dr.rear(Th.s_due(s)), Nat.add(18n, Nat.mul(12n, n))), M.Both({Th.s_nap(s) == 0n : Nat}, M.Both({woke == Nat.is_eq(Th.s_nap(Th.z_sand(d_z(d))), 60n) : Bool}, M.Both(Gb.Apart(Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), Th.s_load(s)), M.Both({Th.s_low(s) == Th.s_low(Th.z_sand(d_z(d))) : U32}, Gb.Young(Th.e_y0(d_e(d)), Th.s_load(s)))))))))

def sandnew_lane(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: SandNew(d, n, s, woke)) -> Th.Lane(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, M.Sand{}, s):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x0

def sandnew_many(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: SandNew(d, n, s, woke)) -> {Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(Th.z_sand(d_z(d)))), n) : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x1

def sandnew_rear(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: SandNew(d, n, s, woke)) -> T.Le(Dr.rear(Th.s_due(s)), Nat.add(18n, Nat.mul(12n, n))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x2

def sandnew_nap(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: SandNew(d, n, s, woke)) -> {Th.s_nap(s) == 0n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x3

def sandnew_woke(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: SandNew(d, n, s, woke)) -> {woke == Nat.is_eq(Th.s_nap(Th.z_sand(d_z(d))), 60n) : Bool}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x4

def sandnew_apart(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: SandNew(d, n, s, woke)) -> Gb.Apart(Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), Th.s_load(s)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x5

def sandnew_low(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: SandNew(d, n, s, woke)) -> {Th.s_low(s) == Th.s_low(Th.z_sand(d_z(d))) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x6

def sandnew_young(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, all: SandNew(d, n, s, woke)) -> Gb.Young(Th.e_y0(d_e(d)), Th.s_load(s)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x7

def SandGrew(+d: Dock, n: Nat, +s: Th.Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({s == Th.z_sand(d_z(d)) : Th.Strip}, {woke == False{} : Bool})
    case 1n++m:
      SandNew(d, 1n+m, s, woke)

def with_sand(+z: Th.Z, +s: Th.Strip) -> Th.Z:
  Th.Z{Th.z_a(z), Th.z_b(z), Th.z_f(z), Th.z_coal(z), s, Th.z_out(z), Th.z_n7(z), Th.z_n8(z), Th.z_done(z), Th.z_sold(z), Th.z_v(z)}

def sand_work(+d: Dock, +s: Th.Strip, +woke: Bool) -> B.Work:
  Th.work_at(with_sand(d_z(d), s), M.wake(woke, 2n, d_todo(d)))

def sand_site(+d: Dock) -> Dr.Site:
  Dr.Site{Th.plan(d_e(d)), Th.e_k(d_e(d)), 8n, Some{2n}, Game.North{}, M.Sand{}}

# n items came onto the belt.
def SandAt(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work) -> Data:
  Sigma<&2, &2, Th.Strip, +s => Sigma<&2, &2, Bool, +woke => M.Both({Th.s_load(s) == load : M.Load}, M.Both({w == sand_work(d, s, woke) : B.Work}, M.Both(SandFirm(d), SandGrew(d, n, s, woke))))>>

def SandShut(+d: Dock, +load: M.Load) -> Data:
  St.OneOf(M.Both(Close(Th.s_load(Th.z_sand(d_z(d)))), T.Le(18n, Dr.rear(Th.s_due(Th.z_sand(d_z(d)))))), T.Le(1n+Arr.room(load), Arr.room(Th.s_load(Th.z_sand(d_z(d))))))

def SandEnters(+d: Dock, +n: Nat, +load: M.Load, +got: Maybe<&2, B.Work>) -> Type:
  Arr.Enters(~Dock, ~(x => m => l => v => SandAt(x, m, l, v)), ~(x => sand_site(x)), ~(x => l => SandShut(x, l)), d, n, load, got)

def sand_free(+s: Th.Strip) -> Maybe<&2, B.Cell>:
  B.belt_in(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Sand{}, M.entry(False{}), Th.s_low(s))

def sand_row(+d: Dock, +firm: SandFirm(d)) -> Dr.Row(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, M.Sand{}, Th.s_due(Th.z_sand(d_z(d))), Th.s_load(Th.z_sand(d_z(d)))):
  Th.lane_row(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, M.Sand{}, Th.z_sand(d_z(d)), sandfirm_lane(d, firm))

def sand_tight(+d: Dock, +firm: SandFirm(d), +up: Clear(Th.s_load(Th.z_sand(d_z(d))))) -> Gd.Tight(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, M.Sand{}, 6n, 18n, Th.s_load(Th.z_sand(d_z(d))), Th.s_due(Th.z_sand(d_z(d)))):
  Gd.tight(Th.s_load(Th.z_sand(d_z(d))), Th.s_due(Th.z_sand(d_z(d))), Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), sandfirm_marks(d, firm), Th.e_u(d_e(d)), 12n, M.Sand{}, 6n, 18n, sandfirm_rm(d, firm), sand_row(d, firm), sandfirm_apart(d, firm), up)

def sand_shut_low(+d: Dock, +firm: SandFirm(d), +no: {B.taken(sand_free(Th.z_sand(d_z(d)))) == False{} : Bool}) -> Close(Th.s_load(Th.z_sand(d_z(d)))):
  why_no(M.open(Th.s_low(Th.z_sand(d_z(d))), False{}), U32.is_le(M.gap(), Dr.lowest(Th.s_load(Th.z_sand(d_z(d))))), Th.s_load(Th.z_sand(d_z(d))), M.Sand{}, M.entry(False{}), Th.s_low(Th.z_sand(d_z(d))), Th.s_due(Th.z_sand(d_z(d))), Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 6n, 18n, {==}, {==}, sand_row(d, firm), sandfirm_low(d, firm), no, +up => sand_tight(d, firm, up))

def sand_shut_far(+d: Dock, +firm: SandFirm(d), +lo: Close(Th.s_load(Th.z_sand(d_z(d))))) -> T.Le(18n, Dr.rear(Th.s_due(Th.z_sand(d_z(d))))):
  En.shut_is(Th.s_load(Th.z_sand(d_z(d))), Th.s_due(Th.z_sand(d_z(d))), Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_u(d_e(d)), 12n, 17n, M.Sand{}, sandfirm_gap(d, firm), sandfirm_short(d, firm), {==}, sand_row(d, firm), Inl{(lo, Unit{})})

def sand_shut(n: Nat, +d: Dock, +s: Th.Strip, +woke: Bool, +firm: SandFirm(d), gr: SandGrew(d, n, s, woke), +no: {B.taken(sand_free(s)) == False{} : Bool}) -> SandShut(d, Th.s_load(s)):
  match n:
    case 0n:
      (es, ew) = gr
      +e2 = es
      +lo = {sand_shut_low(d, firm, (%e2 : {B.taken(sand_free(_)) == False{} : Bool}
        no)) : Close(Th.s_load(Th.z_sand(d_z(d))))}
      Inl{(lo, sand_shut_far(d, firm, lo))}
    case 1n+k:
      +m = k
      +g = gr
      Inr{less_room(Arr.room(Th.s_load(Th.z_sand(d_z(d)))), Arr.room(Th.s_load(s)), Dr.many(Th.s_due(Th.z_sand(d_z(d)))), Dr.many(Th.s_due(s)), m,
        row_room(Th.s_due(Th.z_sand(d_z(d))), Th.s_load(Th.z_sand(d_z(d))), Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, M.Sand{}, sand_row(d, firm)),
        row_room(Th.s_due(s), Th.s_load(s), Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, M.Sand{}, Th.lane_row(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, M.Sand{}, s, sandnew_lane(d, 1n+m, s, woke, g))),
        sandnew_many(d, 1n+m, s, woke, g))}

def sand_next(+s: Th.Strip, +load: M.Load, +dd: Dr.Due) -> Th.Strip:
  Th.Strip{load, Th.s_low(s), 0n, dd, Th.s_room(s)}

# One item more, and the list with it.
def SandStep(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +next: M.Load) -> Data:
  Sigma<&2, &2, Dr.Due, +dd => Sigma<&2, &2, Bool, +w2 => M.Both({M.wake(Nat.is_eq(Th.s_nap(s), 60n), 2n, M.wake(woke, 2n, d_todo(d))) == M.wake(w2, 2n, d_todo(d)) : +List<Nat>}, SandGrew(d, 1n+n, sand_next(s, next, dd), w2))>>

def sand_rear(+m: Nat, +r: Nat, +q: Nat, +old: T.Le(q, Nat.add(18n, Nat.mul(12n, m))), g: En.Grown(12n, 28n, q, r)) -> T.Le(r, Nat.add(18n, Nat.mul(12n, 1n+m))):
  match g:
    case Inl{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{18n}, T.Times{12n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.K{28n}}}], [r, m], (h, Unit{}), {==})
    case Inr{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{18n}, T.Times{12n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{12n}}}, T.Claim{T.V{2n}, T.Plus{T.K{18n}, T.Times{12n, T.V{1n}}}}], [r, m, q], (h, (old, Unit{})), {==})

def sand_tall(d: Dr.Due, +h: T.Le(Dr.rear(d), 18n)) -> T.Le(Dr.rear(d), 1n+Dr.roof(Dr.many(d), 28n, 12n)):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{+e}:
      A.le_trans(e, 18n, 1n+28n, h, {==})
    case Dr.D2{+e, +f}:
      A.le_trans(f, 18n, 1n+Nat.add(28n, 12n), h, {==})
    case Dr.D3{+e, +f, +g}:
      A.le_trans(g, 18n, 1n+Nat.add(Nat.add(28n, 12n), 12n), h, {==})

def sand_comes(+d: Dock, +firm: SandFirm(d), +load: M.Load, +next: M.Load, +dd: Dr.Due, +row: Dr.Row(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, M.Sand{}, dd, load), +tall: T.Le(Dr.rear(dd), 1n+Dr.roof(Dr.many(dd), 28n, 12n)), +in: {M.push(load, M.Sand{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}) -> Gd.Comes(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, M.Sand{}, 28n, 28n, dd, next):
  Gd.comes_is(load, dd, next, Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, 28n, M.Sand{}, M.entry(False{}), {==}, Th.from_start(Th.e_o(d_e(d)), M.entry(False{}), Nat.mul(1n+28n, Th.e_u(d_e(d))), Dr.fst(T.Le(T.val(Th.e_o(d_e(d))), Nat.mul(1n+28n, Th.e_u(d_e(d)))), T.Le(12n, 28n), sandfirm_wide(d, firm))), A.le_refl(28n), row, tall, in)

def sand_put_a(+d: Dock, +firm: SandFirm(d), +next: M.Load, +in: {M.push(Th.s_load(Th.z_sand(d_z(d))), M.Sand{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, t: Gd.Tight(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, M.Sand{}, 6n, 18n, Th.s_load(Th.z_sand(d_z(d))), Th.s_due(Th.z_sand(d_z(d))))) -> SandStep(d, 0n, Th.z_sand(d_z(d)), False{}, next):
  (+dd, t1) = t
  (+row, t2) = t1
  (+m, t3) = t2
  (+r, two) = t3
  +x = {sand_comes(d, firm, Th.s_load(Th.z_sand(d_z(d))), next, dd, row, sand_tall(dd, r), in) : Gd.Comes(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, M.Sand{}, 28n, 28n, dd, next)}
  +many = Th.got_many(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, 28n, M.Sand{}, dd, next, x)
  (En.added(dd, 12n, 28n), (Nat.is_eq(Th.s_nap(Th.z_sand(d_z(d))), 60n), ({==},
    ((Th.got_row(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, 28n, M.Sand{}, dd, next, x), (Th.got_tall(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, 28n, M.Sand{}, dd, next, x), Inr{{==}})),
    (Equal.trans(Nat, Dr.many(En.added(dd, 12n, 28n)), 1n+Dr.many(dd), Nat.add(Dr.many(Th.s_due(Th.z_sand(d_z(d)))), 1n), many, (%m : {1n+Dr.many(dd) == Nat.add(_, 1n) : Nat}
      Th.plus_one(Dr.many(dd)))),
    (sand_rear(0n, Dr.rear(En.added(dd, 12n, 28n)), Dr.rear(dd), r, Th.got_grown(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, 28n, M.Sand{}, dd, next, x)),
    ({==}, ({==}, (Gd.apart_more(Th.s_load(Th.z_sand(d_z(d))), next, Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), sandfirm_marks(d, firm), M.Sand{}, sandfirm_apart(d, firm), in),
    ({==}, push_apart(Th.s_load(Th.z_sand(d_z(d))), M.Sand{}, M.entry(False{}), next, in, Th.e_y0(d_e(d)), sandfirm_zero(d, firm))))))))))))

def sand_put_b(+d: Dock, +firm: SandFirm(d), +m: Nat, +s: Th.Strip, +woke: Bool, +next: M.Load, +in: {M.push(Th.s_load(s), M.Sand{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, +was: SandNew(d, 1n+m, s, woke)) -> SandStep(d, 1n+m, s, woke, next):
  +la = {sandnew_lane(d, 1n+m, s, woke, was) : Th.Lane(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, M.Sand{}, s)}
  +x = {sand_comes(d, firm, Th.s_load(s), next, Th.s_due(s), Th.lane_row(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, M.Sand{}, s, la), Th.lane_tall(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, M.Sand{}, s, la), in) : Gd.Comes(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, M.Sand{}, 28n, 28n, Th.s_due(s), next)}
  +many = Th.got_many(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, 28n, M.Sand{}, Th.s_due(s), next, x)
  (En.added(Th.s_due(s), 12n, 28n), (woke, ((%Equal.sym(Nat, Th.s_nap(s), 0n, sandnew_nap(d, 1n+m, s, woke, was)) : {M.wake(Nat.is_eq(_, 60n), 2n, M.wake(woke, 2n, d_todo(d))) == M.wake(woke, 2n, d_todo(d)) : +List<Nat>}
      {==}),
    ((Th.got_row(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, 28n, M.Sand{}, Th.s_due(s), next, x), (Th.got_tall(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, 28n, M.Sand{}, Th.s_due(s), next, x), Inr{{==}})),
    (Th.more_many(Dr.many(En.added(Th.s_due(s), 12n, 28n)), Dr.many(Th.s_due(s)), Dr.many(Th.s_due(Th.z_sand(d_z(d)))), 1n+m, many, sandnew_many(d, 1n+m, s, woke, was)),
    (sand_rear(1n+m, Dr.rear(En.added(Th.s_due(s), 12n, 28n)), Dr.rear(Th.s_due(s)), sandnew_rear(d, 1n+m, s, woke, was), Th.got_grown(Th.e_o(d_e(d)), Th.e_u(d_e(d)), 12n, 28n, 28n, M.Sand{}, Th.s_due(s), next, x)),
    ({==}, (sandnew_woke(d, 1n+m, s, woke, was), (Gd.apart_more(Th.s_load(s), next, Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), sandfirm_marks(d, firm), M.Sand{}, sandnew_apart(d, 1n+m, s, woke, was), in),
    (sandnew_low(d, 1n+m, s, woke, was), push_apart(Th.s_load(s), M.Sand{}, M.entry(False{}), next, in, Th.e_y0(d_e(d)), sandfirm_zero(d, firm))))))))))))

def sand_put(n: Nat, +d: Dock, +firm: SandFirm(d), +s: Th.Strip, +woke: Bool, +next: M.Load, +gr: SandGrew(d, n, s, woke), +ok: {M.open(Th.s_low(s), False{}) == True{} : Bool}, +in: {M.push(Th.s_load(s), M.Sand{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}) -> SandStep(d, n, s, woke, next):
  match n:
    case 0n:
      +es = {M.fst({s == Th.z_sand(d_z(d)) : Th.Strip}, {woke == False{} : Bool}, gr) : {s == Th.z_sand(d_z(d)) : Th.Strip}}
      +ew = {M.snd({s == Th.z_sand(d_z(d)) : Th.Strip}, {woke == False{} : Bool}, gr) : {woke == False{} : Bool}}
      %Equal.sym(Bool, woke, False{}, ew) : SandStep(d, 0n, s, _, next)
      %Equal.sym(Th.Strip, s, Th.z_sand(d_z(d)), es) : SandStep(d, 0n, _, False{}, next)
      sand_put_a(d, firm, next, (%es : {M.push(Th.s_load(_), M.Sand{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}
        in), sand_tight(d, firm, as_low(Th.s_low(Th.z_sand(d_z(d))), Th.s_load(Th.z_sand(d_z(d))), True{}, sandfirm_low(d, firm), (%es : {M.open(Th.s_low(_), False{}) == True{} : Bool}
          ok))))
    case 1n++m:
      sand_put_b(d, firm, m, s, woke, next, in, gr)

def sand_puts(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: SandFirm(d), +next: M.Load, +in: {M.push(Th.s_load(s), M.Sand{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, x: SandStep(d, n, s, woke, next)) ->
    SandEnters(d, n, Th.s_load(s), Some{B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{2n}, sand_work(d, s, woke))}):
  (+dd, x1) = x
  (+w2, y) = x1
  (+eq, +g) = y
  Inr{(next, (B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{2n}, sand_work(d, s, woke)), ({==}, (push_room(Th.s_load(s), M.Sand{}, M.entry(False{}), next, in),
    (sand_next(s, next, dd), (w2, ({==}, ((%eq : {Th.work_at(with_sand(d_z(d), sand_next(s, next, dd)), M.wake(Nat.is_eq(Th.s_nap(s), 60n), 2n, M.wake(woke, 2n, d_todo(d)))) == Th.work_at(with_sand(d_z(d), sand_next(s, next, dd)), _) : B.Work}
      {==}), (firm, g)))))))))}

def sand_takes(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: SandFirm(d), +gr: SandGrew(d, n, s, woke), +ok: {M.open(Th.s_low(s), False{}) == True{} : Bool},
  x: Th.Taken(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Sand{}, M.entry(False{}), Th.s_low(s))) -> SandEnters(d, n, Th.s_load(s), Some{B.stored(sand_free(s), Nat.is_eq(Th.s_nap(s), 60n), Some{2n}, sand_work(d, s, woke))}):
  (+next, y) = x
  (+in, +is0) = y
  %Equal.sym(Maybe<&2, B.Cell>, sand_free(s), Some{B.Belt{next, Th.s_low(s), 0n}}, is0) : SandEnters(d, n, Th.s_load(s), Some{B.stored(_, Nat.is_eq(Th.s_nap(s), 60n), Some{2n}, sand_work(d, s, woke))})
  sand_puts(d, n, s, woke, firm, next, in, sand_put(n, d, firm, s, woke, next, gr, ok, in))

def sand_sent(ok: Bool, +d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: SandFirm(d), +gr: SandGrew(d, n, s, woke), +is0: {B.taken(sand_free(s)) == ok : Bool}) ->
    SandEnters(d, n, Th.s_load(s), B.sent(ok, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{2n}, Game.North{}, Dr.giver(sand_site(d)), M.Sand{}, sand_work(d, s, woke))):
  match ok:
    case False{}:
      Inl{({==}, sand_shut(n, d, s, woke, firm, gr, is0))}
    case True{}:
      sand_takes(d, n, s, woke, firm, gr, open_if(M.open(Th.s_low(s), False{}), Th.s_load(s), M.Sand{}, M.entry(False{}), Th.s_low(s), is0), Th.belt_got(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Sand{}, M.entry(False{}), Th.s_low(s), is0))

def sand_give(+d: Dock, +w: B.Work) -> Maybe<&2, B.Work>:
  B.give(Dr.parts_of(sand_site(d)), Dr.tick_of(sand_site(d)), Dr.front_of(sand_site(d)), Dr.rot_of(sand_site(d)), Dr.giver(sand_site(d)), Dr.item_of(sand_site(d)), w)

def sand_enter(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work, +h: SandAt(d, n, load, w)) -> SandEnters(d, n, load, sand_give(d, w)):
  (+s, h2) = h
  (+woke, h3) = h2
  (+el, h4) = h3
  (+ew, h5) = h4
  (+firm, +gr) = h5
  %el : SandEnters(d, n, _, sand_give(d, w))
  %Equal.sym(B.Work, w, sand_work(d, s, woke), ew) : SandEnters(d, n, Th.s_load(s), sand_give(d, _))
  sand_sent(B.taken(sand_free(s)), d, n, s, woke, firm, gr, {==})

# All that the feed gives in this tick.
def sand_fills(+d: Dock, +unit: Nat, +level: Nat, +firm: SandFirm(d)) ->
    Arr.Filled(~Dock, ~(x => m => l => v => SandAt(x, m, l, v)), ~(x => sand_site(x)), ~(x => l => SandShut(x, l)), d, unit, level,
      B.fill.go(6n, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{2n}, Game.North{}, 8n, unit, M.Sand{}, B.Fill{level, 0n, Th.work_at(d_z(d), d_todo(d))})):
  Arr.fill_is(~Dock, ~(x => m => l => v => SandAt(x, m, l, v)), ~(x => sand_site(x)), ~(x => l => SandShut(x, l)), ~sand_enter, 6n, d, unit, level, level, 0n, Th.s_load(Th.z_sand(d_z(d))), Th.work_at(d_z(d), d_todo(d)),
    (Th.z_sand(d_z(d)), (False{}, ({==}, ({==}, (firm, ({==}, {==})))))), A.add_zero(level), few_room(Th.s_load(Th.z_sand(d_z(d)))))
