# Writes model/GateIn.bend: what a feed does to its belt, once for coal (belt 6,
# feed 7, fast) and once for sand (belt 2, feed 8, slow).
from lib import *
from stock import L
HEAD='''import Base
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
%(junk)s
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
  %%lw : {U32.is_le(M.gap(), _) == b : Bool}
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
      %%En.unsome(M.One{it, y}, next, in) : Gb.Young(yy, _)
      z
    case M.One{+a, +p}:
      %%En.unsome(M.Two{a, p, it, y}, next, in) : Gb.Young(yy, _)
      Inr{z}
    case M.Two{+a, +p, +b, +q}:
      %%En.unsome(M.Three{a, p, b, q, it, y}, next, in) : Gb.Young(yy, _)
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
'''
Ld={'M.Empty{}':0,'M.One{+a, +p}':1,'M.Two{+a, +p, +b, +q}':2,'M.Three{+a, +p, +b, +q, +k, +r}':3}
Du={'Dr.D0{}':0,'Dr.D1{+e}':1,'Dr.D2{+e, +f}':2,'Dr.D3{+e, +f, +h}':3}
junk=''
for d,i in Du.items():
    for l,j in Ld.items():
        if i!=j: junk+='    case %s %s:\n      Empty.absurd({%dn == 3n : Nat}, row)\n'%(d,l,3-j+i)
HEAD=HEAD.replace('%(junk)s',junk).replace('%%','%')
P='+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool'; PA='d, n, s, woke'
FIELDS=[('lane', 'Th.Lane(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, M.@Name@{}, s)'), ('many', '{Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(Th.z_@n@(d_z(d)))), n) : Nat}'), ('rear', 'T.Le(Dr.rear(Th.s_due(s)), Nat.add(@b@n, Nat.mul(@c@n, n)))'), ('nap', '{Th.s_nap(s) == 0n : Nat}'), ('woke', '{woke == Nat.is_eq(Th.s_nap(Th.z_@n@(d_z(d))), 60n) : Bool}'), ('apart', 'Gb.Apart(Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), Th.s_load(s))'), ('low', '{Th.s_low(s) == Th.s_low(Th.z_@n@(d_z(d))) : U32}'), ('young', 'Gb.Young(Th.e_y0(d_e(d)), Th.s_load(s))')]
FIRM=[('wide', 'Dr.Wide(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n)'), ('gap', '{M.gap() == Th.e_g(d_e(d)) : U32}'), ('short', 'T.Le(Nat.add(Nat.mul(@d@n, Th.@v@(d_e(d))), T.val(Th.e_g(d_e(d)))), T.val(Th.e_o(d_e(d))))'), ('marks', 'Gb.Marks(Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)))'), ('rm', 'Gd.Room(Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_pp(d_e(d)), Th.@v@(d_e(d)), @c@n, @e@n, @b@n)'), ('lane', 'Th.Lane(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, M.@Name@{}, Th.z_@n@(d_z(d)))'), ('low', '{Th.s_low(Th.z_@n@(d_z(d))) == Dr.lowest(Th.s_load(Th.z_@n@(d_z(d)))) : U32}'), ('apart', 'Gb.Apart(Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), Th.s_load(Th.z_@n@(d_z(d))))'), ('zero', 'T.Below(M.entry(False{}), Th.e_y0(d_e(d)))')]
BODY=r'''def @N@Grew(+d: Dock, n: Nat, +s: Th.Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({s == Th.z_@n@(d_z(d)) : Th.Strip}, {woke == False{} : Bool})
    case 1n++m:
      @N@New(d, 1n+m, s, woke)

def with_@n@(+z: Th.Z, +s: Th.Strip) -> Th.Z:
  Th.Z{Th.z_a(z), Th.z_b(z), Th.z_f(z), @coal@, @sand@, Th.z_out(z), Th.z_n7(z), Th.z_n8(z), Th.z_done(z), Th.z_sold(z), Th.z_v(z)}

def @n@_work(+d: Dock, +s: Th.Strip, +woke: Bool) -> B.Work:
  Th.work_at(with_@n@(d_z(d), s), M.wake(woke, @B@n, d_todo(d)))

def @n@_site(+d: Dock) -> Dr.Site:
  Dr.Site{Th.plan(d_e(d)), Th.e_k(d_e(d)), @F@n, Some{@B@n}, Game.@rot@{}, M.@Name@{}}

# n items came onto the belt.
def @N@At(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work) -> Data:
  Sigma<&2, &2, Th.Strip, +s => Sigma<&2, &2, Bool, +woke => M.Both({Th.s_load(s) == load : M.Load}, M.Both({w == @n@_work(d, s, woke) : B.Work}, M.Both(@N@Firm(d), @N@Grew(d, n, s, woke))))>>

def @N@Shut(+d: Dock, +load: M.Load) -> Data:
  St.OneOf(M.Both(Close(Th.s_load(Th.z_@n@(d_z(d)))), T.Le(@b@n, Dr.rear(Th.s_due(Th.z_@n@(d_z(d)))))), T.Le(1n+Arr.room(load), Arr.room(Th.s_load(Th.z_@n@(d_z(d))))))

def @N@Enters(+d: Dock, +n: Nat, +load: M.Load, +got: Maybe<&2, B.Work>) -> Type:
  Arr.Enters(~Dock, ~(x => m => l => v => @N@At(x, m, l, v)), ~(x => @n@_site(x)), ~(x => l => @N@Shut(x, l)), d, n, load, got)

def @n@_free(+s: Th.Strip) -> Maybe<&2, B.Cell>:
  B.belt_in(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.@Name@{}, M.entry(False{}), Th.s_low(s))

def @n@_row(+d: Dock, +firm: @N@Firm(d)) -> Dr.Row(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, M.@Name@{}, Th.s_due(Th.z_@n@(d_z(d))), Th.s_load(Th.z_@n@(d_z(d)))):
  Th.lane_row(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, M.@Name@{}, Th.z_@n@(d_z(d)), @n@firm_lane(d, firm))

def @n@_tight(+d: Dock, +firm: @N@Firm(d), +up: Clear(Th.s_load(Th.z_@n@(d_z(d))))) -> Gd.Tight(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, M.@Name@{}, @e@n, @b@n, Th.s_load(Th.z_@n@(d_z(d))), Th.s_due(Th.z_@n@(d_z(d)))):
  Gd.tight(Th.s_load(Th.z_@n@(d_z(d))), Th.s_due(Th.z_@n@(d_z(d))), Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), @n@firm_marks(d, firm), Th.@v@(d_e(d)), @c@n, M.@Name@{}, @e@n, @b@n, @n@firm_rm(d, firm), @n@_row(d, firm), @n@firm_apart(d, firm), up)

def @n@_shut_low(+d: Dock, +firm: @N@Firm(d), +no: {B.taken(@n@_free(Th.z_@n@(d_z(d)))) == False{} : Bool}) -> Close(Th.s_load(Th.z_@n@(d_z(d)))):
  why_no(M.open(Th.s_low(Th.z_@n@(d_z(d))), False{}), U32.is_le(M.gap(), Dr.lowest(Th.s_load(Th.z_@n@(d_z(d))))), Th.s_load(Th.z_@n@(d_z(d))), M.@Name@{}, M.entry(False{}), Th.s_low(Th.z_@n@(d_z(d))), Th.s_due(Th.z_@n@(d_z(d))), Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @e@n, @b@n, {==}, {==}, @n@_row(d, firm), @n@firm_low(d, firm), no, +up => @n@_tight(d, firm, up))

def @n@_shut_far(+d: Dock, +firm: @N@Firm(d), +lo: Close(Th.s_load(Th.z_@n@(d_z(d))))) -> T.Le(@b@n, Dr.rear(Th.s_due(Th.z_@n@(d_z(d))))):
  En.shut_is(Th.s_load(Th.z_@n@(d_z(d))), Th.s_due(Th.z_@n@(d_z(d))), Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.@v@(d_e(d)), @c@n, @d@n, M.@Name@{}, @n@firm_gap(d, firm), @n@firm_short(d, firm), {==}, @n@_row(d, firm), Inl{(lo, Unit{})})

def @n@_shut(n: Nat, +d: Dock, +s: Th.Strip, +woke: Bool, +firm: @N@Firm(d), gr: @N@Grew(d, n, s, woke), +no: {B.taken(@n@_free(s)) == False{} : Bool}) -> @N@Shut(d, Th.s_load(s)):
  match n:
    case 0n:
      (es, ew) = gr
      +e2 = es
      +lo = {@n@_shut_low(d, firm, (%e2 : {B.taken(@n@_free(_)) == False{} : Bool}
        no)) : Close(Th.s_load(Th.z_@n@(d_z(d))))}
      Inl{(lo, @n@_shut_far(d, firm, lo))}
    case 1n+k:
      +m = k
      +g = gr
      Inr{less_room(Arr.room(Th.s_load(Th.z_@n@(d_z(d)))), Arr.room(Th.s_load(s)), Dr.many(Th.s_due(Th.z_@n@(d_z(d)))), Dr.many(Th.s_due(s)), m,
        row_room(Th.s_due(Th.z_@n@(d_z(d))), Th.s_load(Th.z_@n@(d_z(d))), Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, M.@Name@{}, @n@_row(d, firm)),
        row_room(Th.s_due(s), Th.s_load(s), Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, M.@Name@{}, Th.lane_row(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, M.@Name@{}, s, @n@new_lane(d, 1n+m, s, woke, g))),
        @n@new_many(d, 1n+m, s, woke, g))}

def @n@_next(+s: Th.Strip, +load: M.Load, +dd: Dr.Due) -> Th.Strip:
  Th.Strip{load, Th.s_low(s), 0n, dd, Th.s_room(s)}

# One item more, and the list with it.
def @N@Step(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +next: M.Load) -> Data:
  Sigma<&2, &2, Dr.Due, +dd => Sigma<&2, &2, Bool, +w2 => M.Both({M.wake(Nat.is_eq(Th.s_nap(s), 60n), @B@n, M.wake(woke, @B@n, d_todo(d))) == M.wake(w2, @B@n, d_todo(d)) : +List<Nat>}, @N@Grew(d, 1n+n, @n@_next(s, next, dd), w2))>>

def @n@_rear(+m: Nat, +r: Nat, +q: Nat, +old: T.Le(q, Nat.add(@b@n, Nat.mul(@c@n, m))), g: En.Grown(@c@n, @j@n, q, r)) -> T.Le(r, Nat.add(@b@n, Nat.mul(@c@n, 1n+m))):
  match g:
    case Inl{h}:
      @L1@
    case Inr{h}:
      @L2@

def @n@_tall(d: Dr.Due, +h: T.Le(Dr.rear(d), @b@n)) -> T.Le(Dr.rear(d), 1n+Dr.roof(Dr.many(d), @j@n, @c@n)):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{+e}:
      A.le_trans(e, @b@n, 1n+@j@n, h, {==})
    case Dr.D2{+e, +f}:
      A.le_trans(f, @b@n, 1n+Nat.add(@j@n, @c@n), h, {==})
    case Dr.D3{+e, +f, +g}:
      A.le_trans(g, @b@n, 1n+Nat.add(Nat.add(@j@n, @c@n), @c@n), h, {==})

def @n@_comes(+d: Dock, +firm: @N@Firm(d), +load: M.Load, +next: M.Load, +dd: Dr.Due, +row: Dr.Row(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, M.@Name@{}, dd, load), +tall: T.Le(Dr.rear(dd), 1n+Dr.roof(Dr.many(dd), @j@n, @c@n)), +in: {M.push(load, M.@Name@{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}) -> Gd.Comes(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, M.@Name@{}, @j@n, @j@n, dd, next):
  Gd.comes_is(load, dd, next, Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, @j@n, M.@Name@{}, M.entry(False{}), {==}, Th.from_start(Th.e_o(d_e(d)), M.entry(False{}), Nat.mul(1n+@j@n, Th.@v@(d_e(d))), Dr.fst(T.Le(T.val(Th.e_o(d_e(d))), Nat.mul(1n+@j@n, Th.@v@(d_e(d)))), T.Le(@c@n, @j@n), @n@firm_wide(d, firm))), A.le_refl(@j@n), row, tall, in)

def @n@_put_a(+d: Dock, +firm: @N@Firm(d), +next: M.Load, +in: {M.push(Th.s_load(Th.z_@n@(d_z(d))), M.@Name@{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, t: Gd.Tight(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, M.@Name@{}, @e@n, @b@n, Th.s_load(Th.z_@n@(d_z(d))), Th.s_due(Th.z_@n@(d_z(d))))) -> @N@Step(d, 0n, Th.z_@n@(d_z(d)), False{}, next):
  (+dd, t1) = t
  (+row, t2) = t1
  (+m, t3) = t2
  (+r, two) = t3
  +x = {@n@_comes(d, firm, Th.s_load(Th.z_@n@(d_z(d))), next, dd, row, @n@_tall(dd, r), in) : Gd.Comes(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, M.@Name@{}, @j@n, @j@n, dd, next)}
  +many = Th.got_many(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, @j@n, M.@Name@{}, dd, next, x)
  (En.added(dd, @c@n, @j@n), (Nat.is_eq(Th.s_nap(Th.z_@n@(d_z(d))), 60n), ({==},
    ((Th.got_row(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, @j@n, M.@Name@{}, dd, next, x), (Th.got_tall(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, @j@n, M.@Name@{}, dd, next, x), Inr{{==}})),
    (Equal.trans(Nat, Dr.many(En.added(dd, @c@n, @j@n)), 1n+Dr.many(dd), Nat.add(Dr.many(Th.s_due(Th.z_@n@(d_z(d)))), 1n), many, (%m : {1n+Dr.many(dd) == Nat.add(_, 1n) : Nat}
      Th.plus_one(Dr.many(dd)))),
    (@n@_rear(0n, Dr.rear(En.added(dd, @c@n, @j@n)), Dr.rear(dd), r, Th.got_grown(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, @j@n, M.@Name@{}, dd, next, x)),
    ({==}, ({==}, (Gd.apart_more(Th.s_load(Th.z_@n@(d_z(d))), next, Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), @n@firm_marks(d, firm), M.@Name@{}, @n@firm_apart(d, firm), in),
    ({==}, push_apart(Th.s_load(Th.z_@n@(d_z(d))), M.@Name@{}, M.entry(False{}), next, in, Th.e_y0(d_e(d)), @n@firm_zero(d, firm))))))))))))

def @n@_put_b(+d: Dock, +firm: @N@Firm(d), +m: Nat, +s: Th.Strip, +woke: Bool, +next: M.Load, +in: {M.push(Th.s_load(s), M.@Name@{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, +was: @N@New(d, 1n+m, s, woke)) -> @N@Step(d, 1n+m, s, woke, next):
  +la = {@n@new_lane(d, 1n+m, s, woke, was) : Th.Lane(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, M.@Name@{}, s)}
  +x = {@n@_comes(d, firm, Th.s_load(s), next, Th.s_due(s), Th.lane_row(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, M.@Name@{}, s, la), Th.lane_tall(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, M.@Name@{}, s, la), in) : Gd.Comes(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, M.@Name@{}, @j@n, @j@n, Th.s_due(s), next)}
  +many = Th.got_many(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, @j@n, M.@Name@{}, Th.s_due(s), next, x)
  (En.added(Th.s_due(s), @c@n, @j@n), (woke, ((%Equal.sym(Nat, Th.s_nap(s), 0n, @n@new_nap(d, 1n+m, s, woke, was)) : {M.wake(Nat.is_eq(_, 60n), @B@n, M.wake(woke, @B@n, d_todo(d))) == M.wake(woke, @B@n, d_todo(d)) : +List<Nat>}
      {==}),
    ((Th.got_row(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, @j@n, M.@Name@{}, Th.s_due(s), next, x), (Th.got_tall(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, @j@n, M.@Name@{}, Th.s_due(s), next, x), Inr{{==}})),
    (Th.more_many(Dr.many(En.added(Th.s_due(s), @c@n, @j@n)), Dr.many(Th.s_due(s)), Dr.many(Th.s_due(Th.z_@n@(d_z(d)))), 1n+m, many, @n@new_many(d, 1n+m, s, woke, was)),
    (@n@_rear(1n+m, Dr.rear(En.added(Th.s_due(s), @c@n, @j@n)), Dr.rear(Th.s_due(s)), @n@new_rear(d, 1n+m, s, woke, was), Th.got_grown(Th.e_o(d_e(d)), Th.@v@(d_e(d)), @c@n, @j@n, @j@n, M.@Name@{}, Th.s_due(s), next, x)),
    ({==}, (@n@new_woke(d, 1n+m, s, woke, was), (Gd.apart_more(Th.s_load(s), next, Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_gg(d_e(d)), Th.e_qq(d_e(d)), Th.e_pp(d_e(d)), @n@firm_marks(d, firm), M.@Name@{}, @n@new_apart(d, 1n+m, s, woke, was), in),
    (@n@new_low(d, 1n+m, s, woke, was), push_apart(Th.s_load(s), M.@Name@{}, M.entry(False{}), next, in, Th.e_y0(d_e(d)), @n@firm_zero(d, firm))))))))))))

def @n@_put(n: Nat, +d: Dock, +firm: @N@Firm(d), +s: Th.Strip, +woke: Bool, +next: M.Load, +gr: @N@Grew(d, n, s, woke), +ok: {M.open(Th.s_low(s), False{}) == True{} : Bool}, +in: {M.push(Th.s_load(s), M.@Name@{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}) -> @N@Step(d, n, s, woke, next):
  match n:
    case 0n:
      +es = {M.fst({s == Th.z_@n@(d_z(d)) : Th.Strip}, {woke == False{} : Bool}, gr) : {s == Th.z_@n@(d_z(d)) : Th.Strip}}
      +ew = {M.snd({s == Th.z_@n@(d_z(d)) : Th.Strip}, {woke == False{} : Bool}, gr) : {woke == False{} : Bool}}
      %Equal.sym(Bool, woke, False{}, ew) : @N@Step(d, 0n, s, _, next)
      %Equal.sym(Th.Strip, s, Th.z_@n@(d_z(d)), es) : @N@Step(d, 0n, _, False{}, next)
      @n@_put_a(d, firm, next, (%es : {M.push(Th.s_load(_), M.@Name@{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}
        in), @n@_tight(d, firm, as_low(Th.s_low(Th.z_@n@(d_z(d))), Th.s_load(Th.z_@n@(d_z(d))), True{}, @n@firm_low(d, firm), (%es : {M.open(Th.s_low(_), False{}) == True{} : Bool}
          ok))))
    case 1n++m:
      @n@_put_b(d, firm, m, s, woke, next, in, gr)

def @n@_puts(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: @N@Firm(d), +next: M.Load, +in: {M.push(Th.s_load(s), M.@Name@{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, x: @N@Step(d, n, s, woke, next)) ->
    @N@Enters(d, n, Th.s_load(s), Some{B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{@B@n}, @n@_work(d, s, woke))}):
  (+dd, x1) = x
  (+w2, y) = x1
  (+eq, +g) = y
  Inr{(next, (B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{@B@n}, @n@_work(d, s, woke)), ({==}, (push_room(Th.s_load(s), M.@Name@{}, M.entry(False{}), next, in),
    (@n@_next(s, next, dd), (w2, ({==}, ((%eq : {Th.work_at(with_@n@(d_z(d), @n@_next(s, next, dd)), M.wake(Nat.is_eq(Th.s_nap(s), 60n), @B@n, M.wake(woke, @B@n, d_todo(d)))) == Th.work_at(with_@n@(d_z(d), @n@_next(s, next, dd)), _) : B.Work}
      {==}), (firm, g)))))))))}

def @n@_takes(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: @N@Firm(d), +gr: @N@Grew(d, n, s, woke), +ok: {M.open(Th.s_low(s), False{}) == True{} : Bool},
  x: Th.Taken(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.@Name@{}, M.entry(False{}), Th.s_low(s))) -> @N@Enters(d, n, Th.s_load(s), Some{B.stored(@n@_free(s), Nat.is_eq(Th.s_nap(s), 60n), Some{@B@n}, @n@_work(d, s, woke))}):
  (+next, y) = x
  (+in, +is0) = y
  %Equal.sym(Maybe<&2, B.Cell>, @n@_free(s), Some{B.Belt{next, Th.s_low(s), 0n}}, is0) : @N@Enters(d, n, Th.s_load(s), Some{B.stored(_, Nat.is_eq(Th.s_nap(s), 60n), Some{@B@n}, @n@_work(d, s, woke))})
  @n@_puts(d, n, s, woke, firm, next, in, @n@_put(n, d, firm, s, woke, next, gr, ok, in))

def @n@_sent(ok: Bool, +d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: @N@Firm(d), +gr: @N@Grew(d, n, s, woke), +is0: {B.taken(@n@_free(s)) == ok : Bool}) ->
    @N@Enters(d, n, Th.s_load(s), B.sent(ok, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{@B@n}, Game.@rot@{}, Dr.giver(@n@_site(d)), M.@Name@{}, @n@_work(d, s, woke))):
  match ok:
    case False{}:
      Inl{({==}, @n@_shut(n, d, s, woke, firm, gr, is0))}
    case True{}:
      @n@_takes(d, n, s, woke, firm, gr, open_if(M.open(Th.s_low(s), False{}), Th.s_load(s), M.@Name@{}, M.entry(False{}), Th.s_low(s), is0), Th.belt_got(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.@Name@{}, M.entry(False{}), Th.s_low(s), is0))

def @n@_give(+d: Dock, +w: B.Work) -> Maybe<&2, B.Work>:
  B.give(Dr.parts_of(@n@_site(d)), Dr.tick_of(@n@_site(d)), Dr.front_of(@n@_site(d)), Dr.rot_of(@n@_site(d)), Dr.giver(@n@_site(d)), Dr.item_of(@n@_site(d)), w)

def @n@_enter(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work, +h: @N@At(d, n, load, w)) -> @N@Enters(d, n, load, @n@_give(d, w)):
  (+s, h2) = h
  (+woke, h3) = h2
  (+el, h4) = h3
  (+ew, h5) = h4
  (+firm, +gr) = h5
  %el : @N@Enters(d, n, _, @n@_give(d, w))
  %Equal.sym(B.Work, w, @n@_work(d, s, woke), ew) : @N@Enters(d, n, Th.s_load(s), @n@_give(d, _))
  @n@_sent(B.taken(@n@_free(s)), d, n, s, woke, firm, gr, {==})

# All that the feed gives in this tick.
def @n@_fills(+d: Dock, +unit: Nat, +level: Nat, +firm: @N@Firm(d)) ->
    Arr.Filled(~Dock, ~(x => m => l => v => @N@At(x, m, l, v)), ~(x => @n@_site(x)), ~(x => l => @N@Shut(x, l)), d, unit, level,
      B.fill.go(6n, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{@B@n}, Game.@rot@{}, @F@n, unit, M.@Name@{}, B.Fill{level, 0n, Th.work_at(d_z(d), d_todo(d))})):
  Arr.fill_is(~Dock, ~(x => m => l => v => @N@At(x, m, l, v)), ~(x => @n@_site(x)), ~(x => l => @N@Shut(x, l)), ~@n@_enter, 6n, d, unit, level, level, 0n, Th.s_load(Th.z_@n@(d_z(d))), Th.work_at(d_z(d), d_todo(d)),
    (Th.z_@n@(d_z(d)), (False{}, ({==}, ({==}, (firm, ({==}, {==})))))), A.add_zero(level), few_room(Th.s_load(Th.z_@n@(d_z(d)))))
'''
def make(n,B,F,rot,c,j,b,e,v):
    N=n.capitalize(); NEW=bundle(N+'New',P,PA,FIELDS)
    NEW=NEW.replace(N+'New',N+'New')
    r='\n# ---- @Name@: belt @B@ ----\n\n'+bundle(N+'Firm','+d: Dock','d',FIRM)+NEW+BODY
    r=r.replace('@REARB@',L('r <= @b@+@c@*(2+m)',[('r <= q+@c@','h'),('q <= @b@+@c@*(1+m)','old')],{}).replace('@b@','@b@')) if False else r
    s={'coal':('s','Th.z_sand(z)'),'sand':('Th.z_coal(z)','s')}[n]
    def lin(goal,hy): 
        for a,b_ in (('Cc',str(c)),('Bb',str(b)),('Jj',str(j))): goal=goal.replace(a,b_); hy=[(x.replace(a,b_),y) for x,y in hy]
        return L(goal,hy,{})
    r=r.replace('@L1@',lin('r <= Bb+Cc*(1+m)',[('r <= 1+Jj','h')])).replace('@L2@',lin('r <= Bb+Cc*(1+m)',[('r <= q+Cc','h'),('q <= Bb+Cc*(m)','old')]))
    for a,b_ in [('@Name@',N),('@N@',N),('@n@',n),('@B@',B),('@F@',F),('@rot@',rot),('@coal@',s[0]),('@sand@',s[1]),('@c@',str(c)),('@j@',str(j)),('@b@',str(b)),('@d@',str(b-1)),('@e@',str(e)),('@v@',v)]: r=r.replace(a,b_)
    return r
if __name__=='__main__': open('../../../model/GateIn.bend','w').write(HEAD+make('coal','6','7','West',5,12,8,3,'e_v')+make('sand','2','8','North',12,28,18,6,'e_u'))
