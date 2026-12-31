import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./FiveCoal.bend as Cl
import ./FiveFacts.bend as Ff
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Stock.bend as St
import ./ThreeIn.bend as In
import ./ThreeRuns.bend as Th
import ./Timing.bend as T

# The coal feed of the print with five smelters at the start of a tick: coal goes
# onto belt 13, by whatever supply. As ThreeIn.bend, from which
# explore/three/gen/in5.py writes this file.

def Track(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: F.Strip) -> Data:
  M.Both(Dr.Row(o, v, c, it, F.s_due(s), F.s_load(s)), M.Both(T.Le(Dr.rear(F.s_due(s)), 1n+Dr.roof(Dr.many(F.s_due(s)), j, c)), St.OneOf({Dr.many(F.s_due(s)) == 0n : Nat}, {F.s_nap(s) == 0n : Nat})))

def track_row(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: F.Strip, all: Track(o, v, c, j, it, s)) -> Dr.Row(o, v, c, it, F.s_due(s), F.s_load(s)):
  (x0, (x1, x2)) = all
  x0

def track_tall(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: F.Strip, all: Track(o, v, c, j, it, s)) -> T.Le(Dr.rear(F.s_due(s)), 1n+Dr.roof(Dr.many(F.s_due(s)), j, c)):
  (x0, (x1, x2)) = all
  x1

def InNew(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool) -> Data:
  M.Both(Track(o, v, 5n, 12n, it, s), M.Both({Dr.many(F.s_due(s)) == Nat.add(Dr.many(F.s_due(s0)), n) : Nat}, M.Both(St.OneOf(T.Le(Dr.rear(F.s_due(s)), Nat.add(8n, Nat.mul(5n, n))), T.Le(Dr.rear(F.s_due(s)), Nat.add(Dr.rear(F.s_due(s0)), Nat.mul(5n, n)))), M.Both(T.Le(1n, Dr.rear(F.s_due(s))), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Nat.is_eq(F.s_nap(s0), 60n) : Bool})))))

def innew_lane(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> Track(o, v, 5n, 12n, it, s):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x0

def innew_many(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> {Dr.many(F.s_due(s)) == Nat.add(Dr.many(F.s_due(s0)), n) : Nat}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x1

def innew_rear(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> St.OneOf(T.Le(Dr.rear(F.s_due(s)), Nat.add(8n, Nat.mul(5n, n))), T.Le(Dr.rear(F.s_due(s)), Nat.add(Dr.rear(F.s_due(s0)), Nat.mul(5n, n)))):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x2

def innew_far(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> T.Le(1n, Dr.rear(F.s_due(s))):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x3

def innew_nap(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> {F.s_nap(s) == 0n : Nat}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x4

def innew_woke(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, all: InNew(it, i, o, v, n, s0, s, woke)) -> {woke == Nat.is_eq(F.s_nap(s0), 60n) : Bool}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x5

def InGrew(+it: M.Item, +i: Nat, +o: U32, +v: Nat, n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({s == s0 : F.Strip}, {woke == False{} : Bool})
    case 1n++m:
      InNew(it, i, o, v, 1n+m, s0, s, woke)

def in_next(+s: F.Strip, +load: M.Load) -> F.Strip:
  F.Strip{load, F.s_low(s), 0n, En.added(F.s_due(s), 5n, 12n)}

# One item more, and the list with it.
def InStep(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load) -> Data:
  Sigma<&2, &2, Bool, +w2 => M.Both({M.wake(Nat.is_eq(F.s_nap(s), 60n), i, M.wake(woke, i, rest)) == M.wake(w2, i, rest) : +List<Nat>}, InGrew(it, i, o, v, 1n+n, s0, in_next(s, next), w2))>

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

def in_put_a(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +s: F.Strip, +rest: +List<Nat>, +next: M.Load, +x: En.Entered(o, v, 5n, 12n, it, F.s_due(s), next)) -> InStep(it, i, o, v, 0n, s, s, False{}, rest, next):
  +row = Th.got_row(o, v, 5n, 12n, it, F.s_due(s), next, x)
  +many = Th.got_many(o, v, 5n, 12n, it, F.s_due(s), next, x)
  +tall = Th.got_tall(o, v, 5n, 12n, it, F.s_due(s), next, x)
  +gr = Th.got_grown(o, v, 5n, 12n, it, F.s_due(s), next, x)
  (Nat.is_eq(F.s_nap(s), 60n), ({==}, ((row, (tall, Inr{{==}})), (Equal.trans(Nat, Dr.many(En.added(F.s_due(s), 5n, 12n)), 1n+Dr.many(F.s_due(s)), Nat.add(Dr.many(F.s_due(s)), 1n), many, Th.plus_one(Dr.many(F.s_due(s)))),
    (in_rear_a(Dr.rear(En.added(F.s_due(s), 5n, 12n)), Dr.rear(F.s_due(s)), gr), (Th.added_far(F.s_due(s), 5n, 12n, many), ({==}, {==})))))))

def in_put_b(+it: M.Item, +i: Nat, +o: U32, +v: Nat, +m: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +x: En.Entered(o, v, 5n, 12n, it, F.s_due(s), next), +was: InNew(it, i, o, v, 1n+m, s0, s, woke)) -> InStep(it, i, o, v, 1n+m, s0, s, woke, rest, next):
  +row = Th.got_row(o, v, 5n, 12n, it, F.s_due(s), next, x)
  +many = Th.got_many(o, v, 5n, 12n, it, F.s_due(s), next, x)
  +tall = Th.got_tall(o, v, 5n, 12n, it, F.s_due(s), next, x)
  +gr = Th.got_grown(o, v, 5n, 12n, it, F.s_due(s), next, x)
  +nap = {innew_nap(it, i, o, v, 1n+m, s0, s, woke, was) : {F.s_nap(s) == 0n : Nat}}
  (woke, ((%Equal.sym(Nat, F.s_nap(s), 0n, nap) : {M.wake(Nat.is_eq(_, 60n), i, M.wake(woke, i, rest)) == M.wake(woke, i, rest) : +List<Nat>}
      {==}), ((row, (tall, Inr{{==}})), (Th.more_many(Dr.many(En.added(F.s_due(s), 5n, 12n)), Dr.many(F.s_due(s)), Dr.many(F.s_due(s0)), 1n+m, many, innew_many(it, i, o, v, 1n+m, s0, s, woke, was)),
    (in_rear_b(m, Dr.rear(En.added(F.s_due(s), 5n, 12n)), Dr.rear(F.s_due(s)), Dr.rear(F.s_due(s0)), gr, innew_rear(it, i, o, v, 1n+m, s0, s, woke, was)), (Th.added_far(F.s_due(s), 5n, 12n, many), ({==}, innew_woke(it, i, o, v, 1n+m, s0, s, woke, was))))))))

def in_put(+it: M.Item, +i: Nat, +o: U32, +v: Nat, n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +y: U32, +wide: Dr.Wide(o, v, 5n, 12n), +ty: T.Below(y, M.one()),
  +la: Track(o, v, 5n, 12n, it, s0), +gr: InGrew(it, i, o, v, n, s0, s, woke), +in: {M.push(F.s_load(s), it, y) == Some{next} : Maybe<&2, M.Load>}) -> InStep(it, i, o, v, n, s0, s, woke, rest, next):
  match n:
    case 0n:
      +es = {M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, gr) : {s == s0 : F.Strip}}
      +ew = {M.snd({s == s0 : F.Strip}, {woke == False{} : Bool}, gr) : {woke == False{} : Bool}}
      %Equal.sym(Bool, woke, False{}, ew) : InStep(it, i, o, v, 0n, s0, s, _, rest, next)
      %es : InStep(it, i, o, v, 0n, _, s, False{}, rest, next)
      in_put_a(it, i, o, v, s, rest, next, En.enter_is(F.s_load(s), F.s_due(s), next, o, v, 5n, 12n, it, y, wide, ty,
        (%Equal.sym(F.Strip, s, s0, es) : Dr.Row(o, v, 5n, it, F.s_due(_), F.s_load(_))
          track_row(o, v, 5n, 12n, it, s0, la)),
        (%Equal.sym(F.Strip, s, s0, es) : T.Le(Dr.rear(F.s_due(_)), 1n+Dr.roof(Dr.many(F.s_due(_)), 12n, 5n))
          track_tall(o, v, 5n, 12n, it, s0, la)), in))
    case 1n++m:
      +ls = {innew_lane(it, i, o, v, 1n+m, s0, s, woke, gr) : Track(o, v, 5n, 12n, it, s)}
      in_put_b(it, i, o, v, m, s0, s, woke, rest, next, En.enter_is(F.s_load(s), F.s_due(s), next, o, v, 5n, 12n, it, y, wide, ty,
        track_row(o, v, 5n, 12n, it, s, ls), track_tall(o, v, 5n, 12n, it, s, ls), in), gr)

# ---- A feed ----

# e: the tick, z: the print before the feed, todo: the update list.
type Dock is Data:
  Dock{e: Ff.Env, z: F.Z, todo: +List<Nat>}

def d_e(d: Dock) -> Ff.Env:
  match d:
    case Dock{e, z, todo}:
      e

def d_z(d: Dock) -> F.Z:
  match d:
    case Dock{e, z, todo}:
      z

def d_todo(d: Dock) -> +List<Nat>:
  match d:
    case Dock{e, z, todo}:
      todo

# Seven steps of a belt and a gap fit on it.
def Short(+e: Ff.Env) -> Data:
  M.Both({M.gap() == Cl.d_g(Ff.e_d(e)) : U32}, T.Le(Nat.add(Nat.mul(7n, Cl.d_v(Ff.e_d(e))), T.val(Cl.d_g(Ff.e_d(e)))), T.val(Cl.d_o(Ff.e_d(e)))))

def short_gap(+e: Ff.Env, s: Short(e)) -> {M.gap() == Cl.d_g(Ff.e_d(e)) : U32}:
  (a, b) = s
  a

def short_fits(+e: Ff.Env, s: Short(e)) -> T.Le(Nat.add(Nat.mul(7n, Cl.d_v(Ff.e_d(e))), T.val(Cl.d_g(Ff.e_d(e)))), T.val(Cl.d_o(Ff.e_d(e)))):
  (a, b) = s
  b

# ---- Coal: belt 13 ----

def with_coal(+z: F.Z, +s: F.Strip) -> F.Z:
  F.set_lane(F.Kay{}, s, z)

def coal_work(+d: Dock, +s: F.Strip, +woke: Bool) -> B.Work:
  F.work_at(Ff.e_b(d_e(d)), with_coal(d_z(d), s), M.wake(woke, 13n, d_todo(d)))

def coal_site(+d: Dock) -> Dr.Site:
  Dr.Site{Ff.plan(d_e(d)), Ff.e_k(d_e(d)), 17n, Some{13n}, Game.South{}, M.Coal{}}

def CoalFirm(+d: Dock) -> Data:
  M.Both(Dr.Wide(Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, 12n), M.Both(Short(d_e(d)), M.Both(Track(Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, 12n, M.Coal{}, F.z_k(d_z(d))), {F.s_low(F.z_k(d_z(d))) == Dr.lowest(F.s_load(F.z_k(d_z(d)))) : U32})))

def coal_wide(+d: Dock, f: CoalFirm(d)) -> Dr.Wide(Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, 12n):
  (a, (b, (c, e))) = f
  a

def coal_short(+d: Dock, f: CoalFirm(d)) -> Short(d_e(d)):
  (a, (b, (c, e))) = f
  b

def coal_lane(+d: Dock, f: CoalFirm(d)) -> Track(Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, 12n, M.Coal{}, F.z_k(d_z(d))):
  (a, (b, (c, e))) = f
  c

def coal_low(+d: Dock, f: CoalFirm(d)) -> {F.s_low(F.z_k(d_z(d))) == Dr.lowest(F.s_load(F.z_k(d_z(d)))) : U32}:
  (a, (b, (c, e))) = f
  e

def CoalGrew(+d: Dock, +n: Nat, +s: F.Strip, +woke: Bool) -> Data:
  InGrew(M.Coal{}, 13n, Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), n, F.z_k(d_z(d)), s, woke)

# n items came onto the belt.
def CoalAt(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work) -> Data:
  Sigma<&2, &2, F.Strip, +s => Sigma<&2, &2, Bool, +woke => M.Both({F.s_load(s) == load : M.Load}, M.Both({w == coal_work(d, s, woke) : B.Work}, M.Both(CoalFirm(d), CoalGrew(d, n, s, woke))))>>

def CoalShut(+d: Dock, +load: M.Load) -> Data:
  St.OneOf(T.Le(8n, Dr.rear(F.s_due(F.z_k(d_z(d))))), T.Le(1n+Arr.room(load), Arr.room(F.s_load(F.z_k(d_z(d))))))

def CoalEnters(+d: Dock, +n: Nat, +load: M.Load, +got: Maybe<&2, B.Work>) -> Type:
  Arr.Enters(~Dock, ~(x => m => l => v => CoalAt(x, m, l, v)), ~(x => coal_site(x)), ~(x => l => CoalShut(x, l)), d, n, load, got)

def coal_free(+s: F.Strip) -> Maybe<&2, B.Cell>:
  B.belt_in(Bool.and(M.open(F.s_low(s), False{}), True{}), F.s_load(s), M.Coal{}, M.entry(False{}), F.s_low(s))

def coal_shut(n: Nat, +d: Dock, +s: F.Strip, +woke: Bool, +firm: CoalFirm(d), gr: CoalGrew(d, n, s, woke), +no: {B.taken(coal_free(s)) == False{} : Bool}) -> CoalShut(d, F.s_load(s)):
  match n:
    case 0n:
      (es, ew) = gr
      +e2 = es
      Inl{En.shut_is(F.s_load(F.z_k(d_z(d))), F.s_due(F.z_k(d_z(d))), Cl.d_o(Ff.e_d(d_e(d))), Cl.d_g(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, 7n, M.Coal{}, short_gap(d_e(d), coal_short(d, firm)), short_fits(d_e(d), coal_short(d, firm)), {==},
        track_row(Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, 12n, M.Coal{}, F.z_k(d_z(d)), coal_lane(d, firm)),
        In.why_no(M.open(F.s_low(F.z_k(d_z(d))), False{}), F.s_load(F.z_k(d_z(d))), M.Coal{}, M.entry(False{}), F.s_low(F.z_k(d_z(d))), F.s_due(F.z_k(d_z(d))), Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, {==},
          track_row(Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, 12n, M.Coal{}, F.z_k(d_z(d)), coal_lane(d, firm)), coal_low(d, firm),
          (%e2 : {B.taken(coal_free(_)) == False{} : Bool}
            no)))}
    case 1n+k:
      +m = k
      +g = gr
      Inr{In.less_room(Arr.room(F.s_load(F.z_k(d_z(d)))), Arr.room(F.s_load(s)), Dr.many(F.s_due(F.z_k(d_z(d)))), Dr.many(F.s_due(s)), m,
        In.row_room(F.s_due(F.z_k(d_z(d))), F.s_load(F.z_k(d_z(d))), Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, M.Coal{}, track_row(Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, 12n, M.Coal{}, F.z_k(d_z(d)), coal_lane(d, firm))),
        In.row_room(F.s_due(s), F.s_load(s), Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, M.Coal{}, track_row(Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 5n, 12n, M.Coal{}, s,
          innew_lane(M.Coal{}, 13n, Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 1n+m, F.z_k(d_z(d)), s, woke, g))),
        innew_many(M.Coal{}, 13n, Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), 1n+m, F.z_k(d_z(d)), s, woke, g))}

def coal_put(+d: Dock, +n: Nat, +s: F.Strip, +woke: Bool, +firm: CoalFirm(d), +next: M.Load, +in: {M.push(F.s_load(s), M.Coal{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>},
  x: InStep(M.Coal{}, 13n, Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), n, F.z_k(d_z(d)), s, woke, d_todo(d), next)) ->
    CoalEnters(d, n, F.s_load(s), Some{B.stored(Some{B.Belt{next, F.s_low(s), 0n}}, Nat.is_eq(F.s_nap(s), 60n), Some{13n}, coal_work(d, s, woke))}):
  (+w2, y) = x
  (+eq, +g) = y
  Inr{(next, (B.stored(Some{B.Belt{next, F.s_low(s), 0n}}, Nat.is_eq(F.s_nap(s), 60n), Some{13n}, coal_work(d, s, woke)), ({==}, (In.push_room(F.s_load(s), M.Coal{}, M.entry(False{}), next, in),
    (in_next(s, next), (w2, ({==}, ((%eq : {F.work_at(Ff.e_b(d_e(d)), with_coal(d_z(d), in_next(s, next)), M.wake(Nat.is_eq(F.s_nap(s), 60n), 13n, M.wake(woke, 13n, d_todo(d)))) == F.work_at(Ff.e_b(d_e(d)), with_coal(d_z(d), in_next(s, next)), _) : B.Work}
      {==}), (firm, g)))))))))}

def coal_takes(+d: Dock, +n: Nat, +s: F.Strip, +woke: Bool, +firm: CoalFirm(d), +gr: CoalGrew(d, n, s, woke),
  x: Th.Taken(Bool.and(M.open(F.s_low(s), False{}), True{}), F.s_load(s), M.Coal{}, M.entry(False{}), F.s_low(s))) -> CoalEnters(d, n, F.s_load(s), Some{B.stored(coal_free(s), Nat.is_eq(F.s_nap(s), 60n), Some{13n}, coal_work(d, s, woke))}):
  (+next, y) = x
  (+in, +is0) = y
  %Equal.sym(Maybe<&2, B.Cell>, coal_free(s), Some{B.Belt{next, F.s_low(s), 0n}}, is0) : CoalEnters(d, n, F.s_load(s), Some{B.stored(_, Nat.is_eq(F.s_nap(s), 60n), Some{13n}, coal_work(d, s, woke))})
  coal_put(d, n, s, woke, firm, next, in, in_put(M.Coal{}, 13n, Cl.d_o(Ff.e_d(d_e(d))), Cl.d_v(Ff.e_d(d_e(d))), n, F.z_k(d_z(d)), s, woke, d_todo(d), next, M.entry(False{}), coal_wide(d, firm), {==}, coal_lane(d, firm), gr, in))

def coal_sent(ok: Bool, +d: Dock, +n: Nat, +s: F.Strip, +woke: Bool, +firm: CoalFirm(d), +gr: CoalGrew(d, n, s, woke), +is0: {B.taken(coal_free(s)) == ok : Bool}) ->
    CoalEnters(d, n, F.s_load(s), B.sent(ok, Ff.plan(d_e(d)), Ff.e_k(d_e(d)), Some{13n}, Game.South{}, Dr.giver(coal_site(d)), M.Coal{}, coal_work(d, s, woke))):
  match ok:
    case False{}:
      Inl{({==}, coal_shut(n, d, s, woke, firm, gr, is0))}
    case True{}:
      coal_takes(d, n, s, woke, firm, gr, Th.belt_got(Bool.and(M.open(F.s_low(s), False{}), True{}), F.s_load(s), M.Coal{}, M.entry(False{}), F.s_low(s), is0))

def coal_give(+d: Dock, +w: B.Work) -> Maybe<&2, B.Work>:
  B.give(Dr.parts_of(coal_site(d)), Dr.tick_of(coal_site(d)), Dr.front_of(coal_site(d)), Dr.rot_of(coal_site(d)), Dr.giver(coal_site(d)), Dr.item_of(coal_site(d)), w)

def coal_enter(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work, +h: CoalAt(d, n, load, w)) -> CoalEnters(d, n, load, coal_give(d, w)):
  (+s, h2) = h
  (+woke, h3) = h2
  (+el, h4) = h3
  (+ew, h5) = h4
  (+firm, +gr) = h5
  %el : CoalEnters(d, n, _, coal_give(d, w))
  %Equal.sym(B.Work, w, coal_work(d, s, woke), ew) : CoalEnters(d, n, F.s_load(s), coal_give(d, _))
  coal_sent(B.taken(coal_free(s)), d, n, s, woke, firm, gr, {==})

# All that the feed gives in this tick.
def coal_fills(+d: Dock, +unit: Nat, +level: Nat, +firm: CoalFirm(d)) ->
    Arr.Filled(~Dock, ~(x => m => l => v => CoalAt(x, m, l, v)), ~(x => coal_site(x)), ~(x => l => CoalShut(x, l)), d, unit, level,
      B.fill.go(6n, Ff.plan(d_e(d)), Ff.e_k(d_e(d)), Some{13n}, Game.South{}, 17n, unit, M.Coal{}, B.Fill{level, 0n, F.work_at(Ff.e_b(d_e(d)), d_z(d), d_todo(d))})):
  Arr.fill_is(~Dock, ~(x => m => l => v => CoalAt(x, m, l, v)), ~(x => coal_site(x)), ~(x => l => CoalShut(x, l)), ~coal_enter, 6n, d, unit, level, level, 0n, F.s_load(F.z_k(d_z(d))), F.work_at(Ff.e_b(d_e(d)), d_z(d), d_todo(d)),
    (F.z_k(d_z(d)), (False{}, ({==}, ({==}, (firm, ({==}, {==})))))), A.add_zero(level), In.few_room(F.s_load(F.z_k(d_z(d)))))
