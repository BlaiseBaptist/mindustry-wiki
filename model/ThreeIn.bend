import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./ThreeRuns.bend as Th
import ./Timing.bend as T

# The feeds of the 6x3 print at the start of a tick: coal goes onto belt 8 and
# sand onto belt 9, by whatever supply.

# ---- Items onto a belt ----
# As in ThreeRuns for silicon on belt 6, here for any item and the belt i.
# explore/three/gen/enters.py writes this part.

def InNew(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool) -> Data:
  M.Both(Th.Lane(o, v, 5n, 12n, it, s), M.Both({Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(s0)), n) : Nat}, M.Both(St.OneOf(T.Le(Dr.rear(Th.s_due(s)), Nat.add(8n, Nat.mul(5n, n))), T.Le(Dr.rear(Th.s_due(s)), Nat.add(Dr.rear(Th.s_due(s0)), Nat.mul(5n, n)))), M.Both(T.Le(1n, Dr.rear(Th.s_due(s))), M.Both({Th.s_nap(s) == 0n : Nat}, {woke == Nat.is_eq(Th.s_nap(s0), 60n) : Bool})))))

def innew_lane(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> Th.Lane(o, v, 5n, 12n, it, s):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x0

def innew_many(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> {Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(s0)), n) : Nat}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x1

def innew_rear(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> St.OneOf(T.Le(Dr.rear(Th.s_due(s)), Nat.add(8n, Nat.mul(5n, n))), T.Le(Dr.rear(Th.s_due(s)), Nat.add(Dr.rear(Th.s_due(s0)), Nat.mul(5n, n)))):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x2

def innew_far(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> T.Le(1n, Dr.rear(Th.s_due(s))):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x3

def innew_nap(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> {Th.s_nap(s) == 0n : Nat}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x4

def innew_woke(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> {woke == Nat.is_eq(Th.s_nap(s0), 60n) : Bool}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x5

def InGrew(+it: M.Item, +i: Nat, +o: U32, +v: Nat, n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({s == s0 : Th.Strip}, {woke == False{} : Bool})
    case 1n++m:
      InNew(it, i, o, v, 1n+m, s0, s, woke)

def in_next(+s: Th.Strip, +load: M.Load) -> Th.Strip:
  Th.Strip{load, Th.s_low(s), 0n, En.added(Th.s_due(s), 5n, 12n)}

# One item more, and the list with it.
def InStep(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load) -> Data:
  Sigma<&2, &2, Bool, +w2 => M.Both({M.wake(Nat.is_eq(Th.s_nap(s), 60n), i, M.wake(woke, i, rest)) == M.wake(w2, i, rest) : +List<Nat>}, InGrew(it, i, o, v, 1n+n, s0, in_next(s, next), w2))>

def in_rear_a(+r: Nat, +r0: Nat, g: En.Grown(5n, 12n, r0, r)) -> St.OneOf(T.Le(r, Nat.add(8n, Nat.mul(5n, 1n))), T.Le(r, Nat.add(r0, Nat.mul(5n, 1n)))):
  match g:
    case Inl{h}:
      Inl{h}
    case Inr{h}:
      Inr{h}

def in_rear_b(+m: Nat, +r: Nat, +q: Nat, +r0: Nat, g: En.Grown(5n, 12n, q, r), old: St.OneOf(T.Le(q, Nat.add(8n, Nat.mul(5n, 1n+m))), T.Le(q, Nat.add(r0, Nat.mul(5n, 1n+m))))) ->
    St.OneOf(T.Le(r, Nat.add(8n, Nat.mul(5n, 2n+m))), T.Le(r, Nat.add(r0, Nat.mul(5n, 2n+m)))):
  match g old:
    case Inl{h} x:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Times{5n, T.Plus{T.K{2n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.K{12n}}}], [r, m], (h, Unit{}), {==})}
    case Inr{h} Inl{x}:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Times{5n, T.Plus{T.K{2n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{5n}}}, T.Claim{T.V{2n}, T.Plus{T.K{8n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}], [r, m, q], (h, (x, Unit{})), {==})}
    case Inr{h} Inr{x}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.K{2n}, T.V{2n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.K{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.K{1n}, T.V{2n}}}}}], [r, r0, m, q], (h, (x, Unit{})), {==})}

def in_put_a(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +s: Th.Strip, +rest: +List<Nat>, +next: M.Load, +x: En.Entered(o, v, 5n, 12n, it, Th.s_due(s), next)) -> InStep(it, i, o, v, 0n, s, s, False{}, rest, next):
  +row = Th.got_row(o, v, 5n, 12n, it, Th.s_due(s), next, x)
  +many = Th.got_many(o, v, 5n, 12n, it, Th.s_due(s), next, x)
  +tall = Th.got_tall(o, v, 5n, 12n, it, Th.s_due(s), next, x)
  +gr = Th.got_grown(o, v, 5n, 12n, it, Th.s_due(s), next, x)
  (Nat.is_eq(Th.s_nap(s), 60n), ({==}, ((row, (tall, Inr{{==}})), (Equal.trans(Nat, Dr.many(En.added(Th.s_due(s), 5n, 12n)), 1n+Dr.many(Th.s_due(s)), Nat.add(Dr.many(Th.s_due(s)), 1n), many, Th.plus_one(Dr.many(Th.s_due(s)))),
    (in_rear_a(Dr.rear(En.added(Th.s_due(s), 5n, 12n)), Dr.rear(Th.s_due(s)), gr), (Th.added_far(Th.s_due(s), 5n, 12n, many), ({==}, {==})))))))

def in_put_b(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +m: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +x: En.Entered(o, v, 5n, 12n, it, Th.s_due(s), next), +was: InNew(it, i, o, v, 1n+m, s0, s, woke)) -> InStep(it, i, o, v, 1n+m, s0, s, woke, rest, next):
  +row = Th.got_row(o, v, 5n, 12n, it, Th.s_due(s), next, x)
  +many = Th.got_many(o, v, 5n, 12n, it, Th.s_due(s), next, x)
  +tall = Th.got_tall(o, v, 5n, 12n, it, Th.s_due(s), next, x)
  +gr = Th.got_grown(o, v, 5n, 12n, it, Th.s_due(s), next, x)
  +nap = {innew_nap(it, i, o, v, 1n+m, s0, s, woke, was) : {Th.s_nap(s) == 0n : Nat}}
  (woke, ((%Equal.sym(Nat, Th.s_nap(s), 0n, nap) : {M.wake(Nat.is_eq(_, 60n), i, M.wake(woke, i, rest)) == M.wake(woke, i, rest) : +List<Nat>}
      {==}), ((row, (tall, Inr{{==}})), (Th.more_many(Dr.many(En.added(Th.s_due(s), 5n, 12n)), Dr.many(Th.s_due(s)), Dr.many(Th.s_due(s0)), 1n+m, many, innew_many(it, i, o, v, 1n+m, s0, s, woke, was)),
    (in_rear_b(m, Dr.rear(En.added(Th.s_due(s), 5n, 12n)), Dr.rear(Th.s_due(s)), Dr.rear(Th.s_due(s0)), gr, innew_rear(it, i, o, v, 1n+m, s0, s, woke, was)), (Th.added_far(Th.s_due(s), 5n, 12n, many), ({==}, innew_woke(it, i, o, v, 1n+m, s0, s, woke, was))))))))

def in_put(+it: M.Item, +i: Nat, +o: U32, +v: Nat, n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +y: U32, +wide: Dr.Wide(o, v, 5n, 12n), +ty: T.Below(y, M.one()),
  +la: Th.Lane(o, v, 5n, 12n, it, s0), +gr: InGrew(it, i, o, v, n, s0, s, woke), +in: {M.push(Th.s_load(s), it, y) == Some{next} : Maybe<&2, M.Load>}) -> InStep(it, i, o, v, n, s0, s, woke, rest, next):
  match n:
    case 0n:
      +es = {M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr) : {s == s0 : Th.Strip}}
      +ew = {M.snd({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr) : {woke == False{} : Bool}}
      %Equal.sym(Bool, woke, False{}, ew) : InStep(it, i, o, v, 0n, s0, s, _, rest, next)
      %es : InStep(it, i, o, v, 0n, _, s, False{}, rest, next)
      in_put_a(it, i, o, v, s, rest, next, En.enter_is(Th.s_load(s), Th.s_due(s), next, o, v, 5n, 12n, it, y, wide, ty,
        (%Equal.sym(Th.Strip, s, s0, es) : Dr.Row(o, v, 5n, it, Th.s_due(_), Th.s_load(_))
          Th.lane_row(o, v, 5n, 12n, it, s0, la)),
        (%Equal.sym(Th.Strip, s, s0, es) : T.Le(Dr.rear(Th.s_due(_)), 1n+Dr.roof(Dr.many(Th.s_due(_)), 12n, 5n))
          Th.lane_tall(o, v, 5n, 12n, it, s0, la)), in))
    case 1n++m:
      +ls = {innew_lane(it, i, o, v, 1n+m, s0, s, woke, gr) : Th.Lane(o, v, 5n, 12n, it, s)}
      in_put_b(it, i, o, v, m, s0, s, woke, rest, next, En.enter_is(Th.s_load(s), Th.s_due(s), next, o, v, 5n, 12n, it, y, wide, ty,
        Th.lane_row(o, v, 5n, 12n, it, s, ls), Th.lane_tall(o, v, 5n, 12n, it, s, ls), in), gr)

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

# Seven steps of a belt and a gap fit on it.
def Short(+e: Th.Env) -> Data:
  M.Both({M.gap() == Th.e_g(e) : U32}, T.Le(Nat.add(Nat.mul(7n, Th.e_v(e)), T.val(Th.e_g(e))), T.val(Th.e_o(e))))

def short_gap(+e: Th.Env, s: Short(e)) -> {M.gap() == Th.e_g(e) : U32}:
  (a, b) = s
  a

def short_fits(+e: Th.Env, s: Short(e)) -> T.Le(Nat.add(Nat.mul(7n, Th.e_v(e)), T.val(Th.e_g(e))), T.val(Th.e_o(e))):
  (a, b) = s
  b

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

# The belt says no because of its last item, or it is full.
def why_no(free: Bool, +load: M.Load, +it: M.Item, +y: U32, +low: U32, +d: Dr.Due, +o: U32, +v: Nat, +c: Nat, +is0: {M.open(low, False{}) == free : Bool}, +row: Dr.Row(o, v, c, it, d, load), +lo: {low == Dr.lowest(load) : U32},
  +no: {B.taken(B.belt_in(Bool.and(free, True{}), load, it, y, low)) == False{} : Bool}) -> M.Both({U32.is_le(M.gap(), Dr.lowest(load)) == False{} : Bool}, Unit) | T.Le(3n, Dr.many(d)):
  match free:
    case False{}:
      Inl{((%lo : {U32.is_le(M.gap(), _) == False{} : Bool}
        is0), Unit{})}
    case True{}:
      Inr{no_push(load, it, y, low, d, o, v, c, row, no)}

# ---- Coal: belt 8 ----

def with_coal(+z: Th.Z, +s: Th.Strip) -> Th.Z:
  Th.Z{Th.z_a(z), Th.z_b(z), Th.z_c(z), Th.z_f1(z), Th.z_f2(z), Th.z_f7(z), s, Th.z_sand(z), Th.z_out(z), Th.z_side(z), Th.z_n11(z), Th.z_n12(z), Th.z_done(z), Th.z_sold(z), Th.z_v6(z), Th.z_l6(z), Th.z_v10(z), Th.z_l10(z)}

def coal_work(+d: Dock, +s: Th.Strip, +woke: Bool) -> B.Work:
  Th.work_at(with_coal(d_z(d), s), M.wake(woke, 8n, d_todo(d)))

def coal_site(+d: Dock) -> Dr.Site:
  Dr.Site{Th.plan(d_e(d)), Th.e_k(d_e(d)), 11n, Some{8n}, Game.North{}, M.Coal{}}

def CoalFirm(+d: Dock) -> Data:
  M.Both(Dr.Wide(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n), M.Both(Short(d_e(d)), M.Both(Th.Lane(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, Th.z_coal(d_z(d))), {Th.s_low(Th.z_coal(d_z(d))) == Dr.lowest(Th.s_load(Th.z_coal(d_z(d)))) : U32})))

def coal_wide(+d: Dock, f: CoalFirm(d)) -> Dr.Wide(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n):
  (a, (b, (c, e))) = f
  a

def coal_short(+d: Dock, f: CoalFirm(d)) -> Short(d_e(d)):
  (a, (b, (c, e))) = f
  b

def coal_lane(+d: Dock, f: CoalFirm(d)) -> Th.Lane(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, Th.z_coal(d_z(d))):
  (a, (b, (c, e))) = f
  c

def coal_low(+d: Dock, f: CoalFirm(d)) -> {Th.s_low(Th.z_coal(d_z(d))) == Dr.lowest(Th.s_load(Th.z_coal(d_z(d)))) : U32}:
  (a, (b, (c, e))) = f
  e

def CoalGrew(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool) -> Data:
  InGrew(M.Coal{}, 8n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), n, Th.z_coal(d_z(d)), s, woke)

# n items came onto the belt.
def CoalAt(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work) -> Data:
  Sigma<&2, &2, Th.Strip, +s => Sigma<&2, &2, Bool, +woke => M.Both({Th.s_load(s) == load : M.Load}, M.Both({w == coal_work(d, s, woke) : B.Work}, M.Both(CoalFirm(d), CoalGrew(d, n, s, woke))))>>

def CoalShut(+d: Dock, +load: M.Load) -> Data:
  St.OneOf(T.Le(8n, Dr.rear(Th.s_due(Th.z_coal(d_z(d))))), T.Le(1n+Arr.room(load), Arr.room(Th.s_load(Th.z_coal(d_z(d))))))

def CoalEnters(+d: Dock, +n: Nat, +load: M.Load, +got: Maybe<&2, B.Work>) -> Type:
  Arr.Enters(~Dock, ~(x => m => l => v => CoalAt(x, m, l, v)), ~(x => coal_site(x)), ~(x => l => CoalShut(x, l)), d, n, load, got)

def coal_free(+s: Th.Strip) -> Maybe<&2, B.Cell>:
  B.belt_in(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Coal{}, M.entry(False{}), Th.s_low(s))

def coal_shut(n: Nat, +d: Dock, +s: Th.Strip, +woke: Bool, +firm: CoalFirm(d), gr: CoalGrew(d, n, s, woke), +no: {B.taken(coal_free(s)) == False{} : Bool}) -> CoalShut(d, Th.s_load(s)):
  match n:
    case 0n:
      (es, ew) = gr
      +e2 = es
      Inl{En.shut_is(Th.s_load(Th.z_coal(d_z(d))), Th.s_due(Th.z_coal(d_z(d))), Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_v(d_e(d)), 5n, 7n, M.Coal{}, short_gap(d_e(d), coal_short(d, firm)), short_fits(d_e(d), coal_short(d, firm)), {==},
        Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, Th.z_coal(d_z(d)), coal_lane(d, firm)),
        why_no(M.open(Th.s_low(Th.z_coal(d_z(d))), False{}), Th.s_load(Th.z_coal(d_z(d))), M.Coal{}, M.entry(False{}), Th.s_low(Th.z_coal(d_z(d))), Th.s_due(Th.z_coal(d_z(d))), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, {==},
          Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, Th.z_coal(d_z(d)), coal_lane(d, firm)), coal_low(d, firm),
          (%e2 : {B.taken(coal_free(_)) == False{} : Bool}
            no)))}
    case 1n+k:
      +m = k
      +g = gr
      Inr{less_room(Arr.room(Th.s_load(Th.z_coal(d_z(d)))), Arr.room(Th.s_load(s)), Dr.many(Th.s_due(Th.z_coal(d_z(d)))), Dr.many(Th.s_due(s)), m,
        row_room(Th.s_due(Th.z_coal(d_z(d))), Th.s_load(Th.z_coal(d_z(d))), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Coal{}, Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, Th.z_coal(d_z(d)), coal_lane(d, firm))),
        row_room(Th.s_due(s), Th.s_load(s), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Coal{}, Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Coal{}, s,
          innew_lane(M.Coal{}, 8n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), 1n+m, Th.z_coal(d_z(d)), s, woke, g))),
        innew_many(M.Coal{}, 8n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), 1n+m, Th.z_coal(d_z(d)), s, woke, g))}

def coal_put(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: CoalFirm(d), +next: M.Load, +in: {M.push(Th.s_load(s), M.Coal{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>},
  x: InStep(M.Coal{}, 8n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), n, Th.z_coal(d_z(d)), s, woke, d_todo(d), next)) ->
    CoalEnters(d, n, Th.s_load(s), Some{B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{8n}, coal_work(d, s, woke))}):
  (+w2, y) = x
  (+eq, +g) = y
  Inr{(next, (B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{8n}, coal_work(d, s, woke)), ({==}, (push_room(Th.s_load(s), M.Coal{}, M.entry(False{}), next, in),
    (in_next(s, next), (w2, ({==}, ((%eq : {Th.work_at(with_coal(d_z(d), in_next(s, next)), M.wake(Nat.is_eq(Th.s_nap(s), 60n), 8n, M.wake(woke, 8n, d_todo(d)))) == Th.work_at(with_coal(d_z(d), in_next(s, next)), _) : B.Work}
      {==}), (firm, g)))))))))}

def coal_takes(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: CoalFirm(d), +gr: CoalGrew(d, n, s, woke),
  x: Th.Taken(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Coal{}, M.entry(False{}), Th.s_low(s))) -> CoalEnters(d, n, Th.s_load(s), Some{B.stored(coal_free(s), Nat.is_eq(Th.s_nap(s), 60n), Some{8n}, coal_work(d, s, woke))}):
  (+next, y) = x
  (+in, +is0) = y
  %Equal.sym(Maybe<&2, B.Cell>, coal_free(s), Some{B.Belt{next, Th.s_low(s), 0n}}, is0) : CoalEnters(d, n, Th.s_load(s), Some{B.stored(_, Nat.is_eq(Th.s_nap(s), 60n), Some{8n}, coal_work(d, s, woke))})
  coal_put(d, n, s, woke, firm, next, in, in_put(M.Coal{}, 8n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), n, Th.z_coal(d_z(d)), s, woke, d_todo(d), next, M.entry(False{}), coal_wide(d, firm), {==}, coal_lane(d, firm), gr, in))

def coal_sent(ok: Bool, +d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: CoalFirm(d), +gr: CoalGrew(d, n, s, woke), +is0: {B.taken(coal_free(s)) == ok : Bool}) ->
    CoalEnters(d, n, Th.s_load(s), B.sent(ok, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{8n}, Game.North{}, Dr.giver(coal_site(d)), M.Coal{}, coal_work(d, s, woke))):
  match ok:
    case False{}:
      Inl{({==}, coal_shut(n, d, s, woke, firm, gr, is0))}
    case True{}:
      coal_takes(d, n, s, woke, firm, gr, Th.belt_got(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Coal{}, M.entry(False{}), Th.s_low(s), is0))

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
      B.fill.go(6n, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{8n}, Game.North{}, 11n, unit, M.Coal{}, B.Fill{level, 0n, Th.work_at(d_z(d), d_todo(d))})):
  Arr.fill_is(~Dock, ~(x => m => l => v => CoalAt(x, m, l, v)), ~(x => coal_site(x)), ~(x => l => CoalShut(x, l)), ~coal_enter, 6n, d, unit, level, level, 0n, Th.s_load(Th.z_coal(d_z(d))), Th.work_at(d_z(d), d_todo(d)),
    (Th.z_coal(d_z(d)), (False{}, ({==}, ({==}, (firm, ({==}, {==})))))), A.add_zero(level), few_room(Th.s_load(Th.z_coal(d_z(d)))))

# ---- Sand: belt 9 ----

def with_sand(+z: Th.Z, +s: Th.Strip) -> Th.Z:
  Th.Z{Th.z_a(z), Th.z_b(z), Th.z_c(z), Th.z_f1(z), Th.z_f2(z), Th.z_f7(z), Th.z_coal(z), s, Th.z_out(z), Th.z_side(z), Th.z_n11(z), Th.z_n12(z), Th.z_done(z), Th.z_sold(z), Th.z_v6(z), Th.z_l6(z), Th.z_v10(z), Th.z_l10(z)}

def sand_work(+d: Dock, +s: Th.Strip, +woke: Bool) -> B.Work:
  Th.work_at(with_sand(d_z(d), s), M.wake(woke, 9n, d_todo(d)))

def sand_site(+d: Dock) -> Dr.Site:
  Dr.Site{Th.plan(d_e(d)), Th.e_k(d_e(d)), 12n, Some{9n}, Game.North{}, M.Sand{}}

def SandFirm(+d: Dock) -> Data:
  M.Both(Dr.Wide(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n), M.Both(Short(d_e(d)), M.Both(Th.Lane(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Sand{}, Th.z_sand(d_z(d))), {Th.s_low(Th.z_sand(d_z(d))) == Dr.lowest(Th.s_load(Th.z_sand(d_z(d)))) : U32})))

def sand_wide(+d: Dock, f: SandFirm(d)) -> Dr.Wide(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n):
  (a, (b, (c, e))) = f
  a

def sand_short(+d: Dock, f: SandFirm(d)) -> Short(d_e(d)):
  (a, (b, (c, e))) = f
  b

def sand_lane(+d: Dock, f: SandFirm(d)) -> Th.Lane(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Sand{}, Th.z_sand(d_z(d))):
  (a, (b, (c, e))) = f
  c

def sand_low(+d: Dock, f: SandFirm(d)) -> {Th.s_low(Th.z_sand(d_z(d))) == Dr.lowest(Th.s_load(Th.z_sand(d_z(d)))) : U32}:
  (a, (b, (c, e))) = f
  e

def SandGrew(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool) -> Data:
  InGrew(M.Sand{}, 9n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), n, Th.z_sand(d_z(d)), s, woke)

# n items came onto the belt.
def SandAt(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work) -> Data:
  Sigma<&2, &2, Th.Strip, +s => Sigma<&2, &2, Bool, +woke => M.Both({Th.s_load(s) == load : M.Load}, M.Both({w == sand_work(d, s, woke) : B.Work}, M.Both(SandFirm(d), SandGrew(d, n, s, woke))))>>

def SandShut(+d: Dock, +load: M.Load) -> Data:
  St.OneOf(T.Le(8n, Dr.rear(Th.s_due(Th.z_sand(d_z(d))))), T.Le(1n+Arr.room(load), Arr.room(Th.s_load(Th.z_sand(d_z(d))))))

def SandEnters(+d: Dock, +n: Nat, +load: M.Load, +got: Maybe<&2, B.Work>) -> Type:
  Arr.Enters(~Dock, ~(x => m => l => v => SandAt(x, m, l, v)), ~(x => sand_site(x)), ~(x => l => SandShut(x, l)), d, n, load, got)

def sand_free(+s: Th.Strip) -> Maybe<&2, B.Cell>:
  B.belt_in(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Sand{}, M.entry(False{}), Th.s_low(s))

def sand_shut(n: Nat, +d: Dock, +s: Th.Strip, +woke: Bool, +firm: SandFirm(d), gr: SandGrew(d, n, s, woke), +no: {B.taken(sand_free(s)) == False{} : Bool}) -> SandShut(d, Th.s_load(s)):
  match n:
    case 0n:
      (es, ew) = gr
      +e2 = es
      Inl{En.shut_is(Th.s_load(Th.z_sand(d_z(d))), Th.s_due(Th.z_sand(d_z(d))), Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_v(d_e(d)), 5n, 7n, M.Sand{}, short_gap(d_e(d), sand_short(d, firm)), short_fits(d_e(d), sand_short(d, firm)), {==},
        Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Sand{}, Th.z_sand(d_z(d)), sand_lane(d, firm)),
        why_no(M.open(Th.s_low(Th.z_sand(d_z(d))), False{}), Th.s_load(Th.z_sand(d_z(d))), M.Sand{}, M.entry(False{}), Th.s_low(Th.z_sand(d_z(d))), Th.s_due(Th.z_sand(d_z(d))), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, {==},
          Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Sand{}, Th.z_sand(d_z(d)), sand_lane(d, firm)), sand_low(d, firm),
          (%e2 : {B.taken(sand_free(_)) == False{} : Bool}
            no)))}
    case 1n+k:
      +m = k
      +g = gr
      Inr{less_room(Arr.room(Th.s_load(Th.z_sand(d_z(d)))), Arr.room(Th.s_load(s)), Dr.many(Th.s_due(Th.z_sand(d_z(d)))), Dr.many(Th.s_due(s)), m,
        row_room(Th.s_due(Th.z_sand(d_z(d))), Th.s_load(Th.z_sand(d_z(d))), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Sand{}, Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Sand{}, Th.z_sand(d_z(d)), sand_lane(d, firm))),
        row_room(Th.s_due(s), Th.s_load(s), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.Sand{}, Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.Sand{}, s,
          innew_lane(M.Sand{}, 9n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), 1n+m, Th.z_sand(d_z(d)), s, woke, g))),
        innew_many(M.Sand{}, 9n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), 1n+m, Th.z_sand(d_z(d)), s, woke, g))}

def sand_put(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: SandFirm(d), +next: M.Load, +in: {M.push(Th.s_load(s), M.Sand{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>},
  x: InStep(M.Sand{}, 9n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), n, Th.z_sand(d_z(d)), s, woke, d_todo(d), next)) ->
    SandEnters(d, n, Th.s_load(s), Some{B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{9n}, sand_work(d, s, woke))}):
  (+w2, y) = x
  (+eq, +g) = y
  Inr{(next, (B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{9n}, sand_work(d, s, woke)), ({==}, (push_room(Th.s_load(s), M.Sand{}, M.entry(False{}), next, in),
    (in_next(s, next), (w2, ({==}, ((%eq : {Th.work_at(with_sand(d_z(d), in_next(s, next)), M.wake(Nat.is_eq(Th.s_nap(s), 60n), 9n, M.wake(woke, 9n, d_todo(d)))) == Th.work_at(with_sand(d_z(d), in_next(s, next)), _) : B.Work}
      {==}), (firm, g)))))))))}

def sand_takes(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: SandFirm(d), +gr: SandGrew(d, n, s, woke),
  x: Th.Taken(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Sand{}, M.entry(False{}), Th.s_low(s))) -> SandEnters(d, n, Th.s_load(s), Some{B.stored(sand_free(s), Nat.is_eq(Th.s_nap(s), 60n), Some{9n}, sand_work(d, s, woke))}):
  (+next, y) = x
  (+in, +is0) = y
  %Equal.sym(Maybe<&2, B.Cell>, sand_free(s), Some{B.Belt{next, Th.s_low(s), 0n}}, is0) : SandEnters(d, n, Th.s_load(s), Some{B.stored(_, Nat.is_eq(Th.s_nap(s), 60n), Some{9n}, sand_work(d, s, woke))})
  sand_put(d, n, s, woke, firm, next, in, in_put(M.Sand{}, 9n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), n, Th.z_sand(d_z(d)), s, woke, d_todo(d), next, M.entry(False{}), sand_wide(d, firm), {==}, sand_lane(d, firm), gr, in))

def sand_sent(ok: Bool, +d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: SandFirm(d), +gr: SandGrew(d, n, s, woke), +is0: {B.taken(sand_free(s)) == ok : Bool}) ->
    SandEnters(d, n, Th.s_load(s), B.sent(ok, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{9n}, Game.North{}, Dr.giver(sand_site(d)), M.Sand{}, sand_work(d, s, woke))):
  match ok:
    case False{}:
      Inl{({==}, sand_shut(n, d, s, woke, firm, gr, is0))}
    case True{}:
      sand_takes(d, n, s, woke, firm, gr, Th.belt_got(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.Sand{}, M.entry(False{}), Th.s_low(s), is0))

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
      B.fill.go(6n, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{9n}, Game.North{}, 12n, unit, M.Sand{}, B.Fill{level, 0n, Th.work_at(d_z(d), d_todo(d))})):
  Arr.fill_is(~Dock, ~(x => m => l => v => SandAt(x, m, l, v)), ~(x => sand_site(x)), ~(x => l => SandShut(x, l)), ~sand_enter, 6n, d, unit, level, level, 0n, Th.s_load(Th.z_sand(d_z(d))), Th.work_at(d_z(d), d_todo(d)),
    (Th.z_sand(d_z(d)), (False{}, ({==}, ({==}, (firm, ({==}, {==})))))), A.add_zero(level), few_room(Th.s_load(Th.z_sand(d_z(d)))))
