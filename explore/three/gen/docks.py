# Writes the second part of model/ThreeIn.bend: what a feed does to its belt,
# once for coal (belt 8, feed 11) and once for sand (belt 9, feed 12).
import sys
HEAD='''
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
      Inl{((%%lo : {U32.is_le(M.gap(), _) == False{} : Bool}
        is0), Unit{})}
    case True{}:
      Inr{no_push(load, it, y, low, d, o, v, c, row, no)}
'''
Ld={'M.Empty{}':0,'M.One{+a, +p}':1,'M.Two{+a, +p, +b, +q}':2,'M.Three{+a, +p, +b, +q, +k, +r}':3}
Du={'Dr.D0{}':0,'Dr.D1{+e}':1,'Dr.D2{+e, +f}':2,'Dr.D3{+e, +f, +h}':3}
junk=''
for d,i in Du.items():
    for l,j in Ld.items():
        if i!=j: junk+='    case %s %s:\n      Empty.absurd({%dn == 3n : Nat}, row)\n'%(d,l,3-j+i)
HEAD=HEAD.replace('%(junk)s',junk).replace('%%','%')
BODY='''
# ---- @Name@: belt @B@ ----

def with_@n@(+z: Th.Z, +s: Th.Strip) -> Th.Z:
  Th.Z{Th.z_a(z), Th.z_b(z), Th.z_c(z), Th.z_f1(z), Th.z_f2(z), Th.z_f7(z), @coal@, @sand@, Th.z_out(z), Th.z_side(z), Th.z_n11(z), Th.z_n12(z), Th.z_done(z), Th.z_sold(z), Th.z_v6(z), Th.z_l6(z), Th.z_v10(z), Th.z_l10(z)}

def @n@_work(+d: Dock, +s: Th.Strip, +woke: Bool) -> B.Work:
  Th.work_at(with_@n@(d_z(d), s), M.wake(woke, @B@n, d_todo(d)))

def @n@_site(+d: Dock) -> Dr.Site:
  Dr.Site{Th.plan(d_e(d)), Th.e_k(d_e(d)), @F@n, Some{@B@n}, Game.North{}, M.@Name@{}}

def @N@Firm(+d: Dock) -> Data:
  M.Both(Dr.Wide(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n), M.Both(Short(d_e(d)), M.Both(Th.Lane(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.@Name@{}, Th.z_@n@(d_z(d))), {Th.s_low(Th.z_@n@(d_z(d))) == Dr.lowest(Th.s_load(Th.z_@n@(d_z(d)))) : U32})))

def @n@_wide(+d: Dock, f: @N@Firm(d)) -> Dr.Wide(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n):
  (a, (b, (c, e))) = f
  a

def @n@_short(+d: Dock, f: @N@Firm(d)) -> Short(d_e(d)):
  (a, (b, (c, e))) = f
  b

def @n@_lane(+d: Dock, f: @N@Firm(d)) -> Th.Lane(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.@Name@{}, Th.z_@n@(d_z(d))):
  (a, (b, (c, e))) = f
  c

def @n@_low(+d: Dock, f: @N@Firm(d)) -> {Th.s_low(Th.z_@n@(d_z(d))) == Dr.lowest(Th.s_load(Th.z_@n@(d_z(d)))) : U32}:
  (a, (b, (c, e))) = f
  e

def @N@Grew(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool) -> Data:
  InGrew(M.@Name@{}, @B@n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), n, Th.z_@n@(d_z(d)), s, woke)

# n items came onto the belt.
def @N@At(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work) -> Data:
  Sigma<&2, &2, Th.Strip, +s => Sigma<&2, &2, Bool, +woke => M.Both({Th.s_load(s) == load : M.Load}, M.Both({w == @n@_work(d, s, woke) : B.Work}, M.Both(@N@Firm(d), @N@Grew(d, n, s, woke))))>>

def @N@Shut(+d: Dock, +load: M.Load) -> Data:
  St.OneOf(T.Le(8n, Dr.rear(Th.s_due(Th.z_@n@(d_z(d))))), T.Le(1n+Arr.room(load), Arr.room(Th.s_load(Th.z_@n@(d_z(d))))))

def @N@Enters(+d: Dock, +n: Nat, +load: M.Load, +got: Maybe<&2, B.Work>) -> Type:
  Arr.Enters(~Dock, ~(x => m => l => v => @N@At(x, m, l, v)), ~(x => @n@_site(x)), ~(x => l => @N@Shut(x, l)), d, n, load, got)

def @n@_free(+s: Th.Strip) -> Maybe<&2, B.Cell>:
  B.belt_in(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.@Name@{}, M.entry(False{}), Th.s_low(s))

def @n@_shut(n: Nat, +d: Dock, +s: Th.Strip, +woke: Bool, +firm: @N@Firm(d), gr: @N@Grew(d, n, s, woke), +no: {B.taken(@n@_free(s)) == False{} : Bool}) -> @N@Shut(d, Th.s_load(s)):
  match n:
    case 0n:
      (es, ew) = gr
      +e2 = es
      Inl{En.shut_is(Th.s_load(Th.z_@n@(d_z(d))), Th.s_due(Th.z_@n@(d_z(d))), Th.e_o(d_e(d)), Th.e_g(d_e(d)), Th.e_v(d_e(d)), 5n, 7n, M.@Name@{}, short_gap(d_e(d), @n@_short(d, firm)), short_fits(d_e(d), @n@_short(d, firm)), {==},
        Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.@Name@{}, Th.z_@n@(d_z(d)), @n@_lane(d, firm)),
        why_no(M.open(Th.s_low(Th.z_@n@(d_z(d))), False{}), Th.s_load(Th.z_@n@(d_z(d))), M.@Name@{}, M.entry(False{}), Th.s_low(Th.z_@n@(d_z(d))), Th.s_due(Th.z_@n@(d_z(d))), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, {==},
          Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.@Name@{}, Th.z_@n@(d_z(d)), @n@_lane(d, firm)), @n@_low(d, firm),
          (%e2 : {B.taken(@n@_free(_)) == False{} : Bool}
            no)))}
    case 1n+k:
      +m = k
      +g = gr
      Inr{less_room(Arr.room(Th.s_load(Th.z_@n@(d_z(d)))), Arr.room(Th.s_load(s)), Dr.many(Th.s_due(Th.z_@n@(d_z(d)))), Dr.many(Th.s_due(s)), m,
        row_room(Th.s_due(Th.z_@n@(d_z(d))), Th.s_load(Th.z_@n@(d_z(d))), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.@Name@{}, Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.@Name@{}, Th.z_@n@(d_z(d)), @n@_lane(d, firm))),
        row_room(Th.s_due(s), Th.s_load(s), Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, M.@Name@{}, Th.lane_row(Th.e_o(d_e(d)), Th.e_v(d_e(d)), 5n, 12n, M.@Name@{}, s,
          innew_lane(M.@Name@{}, @B@n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), 1n+m, Th.z_@n@(d_z(d)), s, woke, g))),
        innew_many(M.@Name@{}, @B@n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), 1n+m, Th.z_@n@(d_z(d)), s, woke, g))}

def @n@_put(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: @N@Firm(d), +next: M.Load, +in: {M.push(Th.s_load(s), M.@Name@{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>},
  x: InStep(M.@Name@{}, @B@n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), n, Th.z_@n@(d_z(d)), s, woke, d_todo(d), next)) ->
    @N@Enters(d, n, Th.s_load(s), Some{B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{@B@n}, @n@_work(d, s, woke))}):
  (+w2, y) = x
  (+eq, +g) = y
  Inr{(next, (B.stored(Some{B.Belt{next, Th.s_low(s), 0n}}, Nat.is_eq(Th.s_nap(s), 60n), Some{@B@n}, @n@_work(d, s, woke)), ({==}, (push_room(Th.s_load(s), M.@Name@{}, M.entry(False{}), next, in),
    (in_next(s, next), (w2, ({==}, ((%eq : {Th.work_at(with_@n@(d_z(d), in_next(s, next)), M.wake(Nat.is_eq(Th.s_nap(s), 60n), @B@n, M.wake(woke, @B@n, d_todo(d)))) == Th.work_at(with_@n@(d_z(d), in_next(s, next)), _) : B.Work}
      {==}), (firm, g)))))))))}

def @n@_takes(+d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: @N@Firm(d), +gr: @N@Grew(d, n, s, woke),
  x: Th.Taken(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.@Name@{}, M.entry(False{}), Th.s_low(s))) -> @N@Enters(d, n, Th.s_load(s), Some{B.stored(@n@_free(s), Nat.is_eq(Th.s_nap(s), 60n), Some{@B@n}, @n@_work(d, s, woke))}):
  (+next, y) = x
  (+in, +is0) = y
  %%Equal.sym(Maybe<&2, B.Cell>, @n@_free(s), Some{B.Belt{next, Th.s_low(s), 0n}}, is0) : @N@Enters(d, n, Th.s_load(s), Some{B.stored(_, Nat.is_eq(Th.s_nap(s), 60n), Some{@B@n}, @n@_work(d, s, woke))})
  @n@_put(d, n, s, woke, firm, next, in, in_put(M.@Name@{}, @B@n, Th.e_o(d_e(d)), Th.e_v(d_e(d)), n, Th.z_@n@(d_z(d)), s, woke, d_todo(d), next, M.entry(False{}), @n@_wide(d, firm), {==}, @n@_lane(d, firm), gr, in))

def @n@_sent(ok: Bool, +d: Dock, +n: Nat, +s: Th.Strip, +woke: Bool, +firm: @N@Firm(d), +gr: @N@Grew(d, n, s, woke), +is0: {B.taken(@n@_free(s)) == ok : Bool}) ->
    @N@Enters(d, n, Th.s_load(s), B.sent(ok, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{@B@n}, Game.North{}, Dr.giver(@n@_site(d)), M.@Name@{}, @n@_work(d, s, woke))):
  match ok:
    case False{}:
      Inl{({==}, @n@_shut(n, d, s, woke, firm, gr, is0))}
    case True{}:
      @n@_takes(d, n, s, woke, firm, gr, Th.belt_got(Bool.and(M.open(Th.s_low(s), False{}), True{}), Th.s_load(s), M.@Name@{}, M.entry(False{}), Th.s_low(s), is0))

def @n@_give(+d: Dock, +w: B.Work) -> Maybe<&2, B.Work>:
  B.give(Dr.parts_of(@n@_site(d)), Dr.tick_of(@n@_site(d)), Dr.front_of(@n@_site(d)), Dr.rot_of(@n@_site(d)), Dr.giver(@n@_site(d)), Dr.item_of(@n@_site(d)), w)

def @n@_enter(+d: Dock, +n: Nat, +load: M.Load, +w: B.Work, +h: @N@At(d, n, load, w)) -> @N@Enters(d, n, load, @n@_give(d, w)):
  (+s, h2) = h
  (+woke, h3) = h2
  (+el, h4) = h3
  (+ew, h5) = h4
  (+firm, +gr) = h5
  %%el : @N@Enters(d, n, _, @n@_give(d, w))
  %%Equal.sym(B.Work, w, @n@_work(d, s, woke), ew) : @N@Enters(d, n, Th.s_load(s), @n@_give(d, _))
  @n@_sent(B.taken(@n@_free(s)), d, n, s, woke, firm, gr, {==})

# All that the feed gives in this tick.
def @n@_fills(+d: Dock, +unit: Nat, +level: Nat, +firm: @N@Firm(d)) ->
    Arr.Filled(~Dock, ~(x => m => l => v => @N@At(x, m, l, v)), ~(x => @n@_site(x)), ~(x => l => @N@Shut(x, l)), d, unit, level,
      B.fill.go(6n, Th.plan(d_e(d)), Th.e_k(d_e(d)), Some{@B@n}, Game.North{}, @F@n, unit, M.@Name@{}, B.Fill{level, 0n, Th.work_at(d_z(d), d_todo(d))})):
  Arr.fill_is(~Dock, ~(x => m => l => v => @N@At(x, m, l, v)), ~(x => @n@_site(x)), ~(x => l => @N@Shut(x, l)), ~@n@_enter, 6n, d, unit, level, level, 0n, Th.s_load(Th.z_@n@(d_z(d))), Th.work_at(d_z(d), d_todo(d)),
    (Th.z_@n@(d_z(d)), (False{}, ({==}, ({==}, (firm, ({==}, {==})))))), A.add_zero(level), few_room(Th.s_load(Th.z_@n@(d_z(d)))))
'''.replace('%%','%')
def make(n,B,F):
    s={'coal':('s','Th.z_sand(z)'),'sand':('Th.z_coal(z)','s')}[n]
    r=BODY
    for a,b in [('@Name@',n.capitalize()),('@N@',n.capitalize()),('@n@',n),('@B@',B),('@F@',F),('@coal@',s[0]),('@sand@',s[1])]: r=r.replace(a,b)
    return r
sys.stdout.write(HEAD+make('coal','8','11')+make('sand','9','12'))
