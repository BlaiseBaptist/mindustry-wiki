import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as Ent
import ./FiveBoard.bend as P
import ./FiveEnter.bend as Fe
import ./FiveMoves.bend as Fm
import ./FiveSpread.bend as Fs
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Oven.bend as Ov
import ./Stock.bend as St
import ./Timing.bend as T

# The three silicon belts of the print with five smelters: what one block puts on
# its belt in one update, and what it means when the belt takes nothing. After
# FourBelt.bend of claude/bend2-four; these belts are plain ones, and E stands
# beside its belt.

# ---- The speed of a plain belt ----

# The end, the gap behind and at the side, one more than that, where an item
# from the side enters, and the least step; s: the speed. As variables: see
# Drift.Near.
type Gear is Data:
  Gear{o: U32, g: U32, s: U32, sg: U32, sh: U32, mid: U32, v: Nat}

def q_o(q: Gear) -> U32:
  match q:
    case Gear{o, g, s, sg, sh, mid, v}:
      o

def q_g(q: Gear) -> U32:
  match q:
    case Gear{o, g, s, sg, sh, mid, v}:
      g

def q_s(q: Gear) -> U32:
  match q:
    case Gear{o, g, s, sg, sh, mid, v}:
      s

def q_sg(q: Gear) -> U32:
  match q:
    case Gear{o, g, s, sg, sh, mid, v}:
      sg

def q_sh(q: Gear) -> U32:
  match q:
    case Gear{o, g, s, sg, sh, mid, v}:
      sh

def q_mid(q: Gear) -> U32:
  match q:
    case Gear{o, g, s, sg, sh, mid, v}:
      mid

def q_v(q: Gear) -> Nat:
  match q:
    case Gear{o, g, s, sg, sh, mid, v}:
      v

def Fit(+q: Gear) -> Data:
  M.Both(M.Both({q_s(q) == Fs.speed() : U32}, Dr.Speed(q_o(q), q_g(q), q_s(q), q_v(q), 12n)), M.Both(Dr.Wide(q_o(q), q_v(q), 12n, 28n), M.Both(T.Le(Nat.add(Nat.mul(17n, q_v(q)), T.val(q_g(q))), T.val(q_o(q))), M.Both(M.Both({M.side_gap() == q_sg(q) : U32}, T.Under(q_sg(q), q_sh(q))), M.Both(T.Le(Nat.add(Nat.mul(8n, q_v(q)), T.val(q_sh(q))), T.val(q_o(q))), M.Both({M.middle() == q_mid(q) : U32}, T.Le(T.val(q_o(q)), Nat.add(T.val(q_mid(q)), Nat.mul(15n, q_v(q))))))))))

def fit_speed(+q: Gear, h: Fit(q)) -> Dr.Speed(q_o(q), q_g(q), q_s(q), q_v(q), 12n):
  ((e, a), r) = h
  a

def fit_plain(+q: Gear, h: Fit(q)) -> {q_s(q) == Fs.speed() : U32}:
  ((e, a), r) = h
  e

def fit_wide(+q: Gear, h: Fit(q)) -> Dr.Wide(q_o(q), q_v(q), 12n, 28n):
  (a, (b, r)) = h
  b

def fit_behind(+q: Gear, h: Fit(q)) -> T.Le(Nat.add(Nat.mul(17n, q_v(q)), T.val(q_g(q))), T.val(q_o(q))):
  (a, (b, (c, r))) = h
  c

def fit_sides(+q: Gear, h: Fit(q)) -> M.Both({M.side_gap() == q_sg(q) : U32}, T.Under(q_sg(q), q_sh(q))):
  (a, (b, (c, (d, r)))) = h
  d

def fit_beside(+q: Gear, h: Fit(q)) -> T.Le(Nat.add(Nat.mul(8n, q_v(q)), T.val(q_sh(q))), T.val(q_o(q))):
  (a, (b, (c, (d, (e, r))))) = h
  e

def fit_mid(+q: Gear, h: Fit(q)) -> {M.middle() == q_mid(q) : U32}:
  (a, (b, (c, (d, (e, (f, r)))))) = h
  f

def fit_half(+q: Gear, h: Fit(q)) -> T.Le(T.val(q_o(q)), Nat.add(T.val(q_mid(q)), Nat.mul(15n, q_v(q)))):
  (a, (b, (c, (d, (e, (f, r)))))) = h
  r

# ---- A belt ----

# A belt that takes nothing has its last item this far from the end.
def shut_at(n: F.Lane) -> Nat:
  match n:
    case F.Cee{}:
      9n
    case o:
      18n

# Its items have deadlines, 12 visits apart; a belt with items is awake; the place
# of its last item is up to date, or something has just entered.
def Lane(+q: Gear, +n: F.Lane, +s: F.Strip) -> Data:
  M.Both(Dr.Row(q_o(q), q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)), M.Both(T.Le(Dr.rear(F.s_due(s)), 1n+Dr.roof(Dr.many(F.s_due(s)), 28n, 12n)),
    M.Both(St.OneOf({Dr.many(F.s_due(s)) == 0n : Nat}, {F.s_nap(s) == 0n : Nat}), St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, T.Le(shut_at(n), Dr.rear(F.s_due(s)))))))

def lane_row(+q: Gear, +n: F.Lane, +s: F.Strip, x: Lane(q, n, s)) -> Dr.Row(q_o(q), q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)):
  (a, (b, (c, d))) = x
  a

def lane_tall(+q: Gear, +n: F.Lane, +s: F.Strip, x: Lane(q, n, s)) -> T.Le(Dr.rear(F.s_due(s)), 1n+Dr.roof(Dr.many(F.s_due(s)), 28n, 12n)):
  (a, (b, (c, d))) = x
  b

def lane_nap(+q: Gear, +n: F.Lane, +s: F.Strip, x: Lane(q, n, s)) -> St.OneOf({Dr.many(F.s_due(s)) == 0n : Nat}, {F.s_nap(s) == 0n : Nat}):
  (a, (b, (c, d))) = x
  c

def lane_low(+q: Gear, +n: F.Lane, +s: F.Strip, x: Lane(q, n, s)) -> St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, T.Le(shut_at(n), Dr.rear(F.s_due(s)))):
  (a, (b, (c, d))) = x
  d

# ---- The belt takes nothing ----

def Refused(+side: Bool, +s: F.Strip) -> Data:
  {B.taken(B.belt_in(M.open(F.s_low(s), side) && True{}, F.s_load(s), M.Silicon{}, M.entry(side), F.s_low(s))) == False{} : Bool}

def is_three(load: M.Load) -> Bool:
  match load:
    case M.Three{a, p, b, q, c, r}:
      True{}
    case o:
      False{}

# Then its last item is too near, or it is full.
def Why(+side: Bool, +low: U32, +load: M.Load) -> Data:
  St.OneOf({M.open(low, side) == False{} : Bool}, {is_three(load) == True{} : Bool})

def why_full(load: M.Load, +side: Bool, +low: U32, +y: U32, +h: {B.taken(B.belt_in(True{}, load, M.Silicon{}, y, low)) == False{} : Bool}) -> Why(side, low, load):
  match load:
    case M.Three{a, p, b, q, c, r}:
      Inr{{==}}
    case M.Empty{}:
      Empty.absurd(Why(side, low, M.Empty{}), A.true_false(h))
    case M.One{+a, +p}:
      Empty.absurd(Why(side, low, M.One{a, p}), A.true_false(h))
    case M.Two{+a, +p, +b, +q}:
      Empty.absurd(Why(side, low, M.Two{a, p, b, q}), A.true_false(h))

def why_go(o: Bool, +side: Bool, +low: U32, +load: M.Load, +y: U32, +e: {M.open(low, side) == o : Bool}, +h: {B.taken(B.belt_in(o && True{}, load, M.Silicon{}, y, low)) == False{} : Bool}) -> Why(side, low, load):
  match o:
    case False{}:
      Inl{e}
    case True{}:
      why_full(load, side, low, y, h)

def why(+side: Bool, +s: F.Strip, +h: Refused(side, s)) -> Why(side, F.s_low(s), F.s_load(s)):
  why_go(M.open(F.s_low(s), side), side, F.s_low(s), F.s_load(s), M.entry(side), {==}, h)

def many_three(d: Dr.Due, load: M.Load, +o: U32, +v: Nat, +row: Dr.Row(o, v, 12n, M.Silicon{}, d, load), +h: {is_three(load) == True{} : Bool}) -> T.Le(3n, Dr.many(d)):
  match d load:
    case Dr.D0{} M.Empty{}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D0{})), A.false_true(h))
    case Dr.D0{} M.One{+a, +p}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D0{})), row)
    case Dr.D0{} M.Two{+a, +p, +b, +q}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D0{})), row)
    case Dr.D0{} M.Three{+a, +p, +b, +q, +c, +r}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D0{})), row)
    case Dr.D1{+e} M.Empty{}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D1{e})), row)
    case Dr.D1{+e} M.One{+a, +p}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D1{e})), A.false_true(h))
    case Dr.D1{+e} M.Two{+a, +p, +b, +q}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D1{e})), row)
    case Dr.D1{+e} M.Three{+a, +p, +b, +q, +c, +r}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D1{e})), row)
    case Dr.D2{+e, +f} M.Empty{}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D2{e, f})), row)
    case Dr.D2{+e, +f} M.One{+a, +p}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D2{e, f})), row)
    case Dr.D2{+e, +f} M.Two{+a, +p, +b, +q}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D2{e, f})), A.false_true(h))
    case Dr.D2{+e, +f} M.Three{+a, +p, +b, +q, +c, +r}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D2{e, f})), row)
    case Dr.D3{+e, +f, +g} M.Empty{}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D3{e, f, g})), row)
    case Dr.D3{+e, +f, +g} M.One{+a, +p}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D3{e, f, g})), row)
    case Dr.D3{+e, +f, +g} M.Two{+a, +p, +b, +q}:
      Empty.absurd(T.Le(3n, Dr.many(Dr.D3{e, f, g})), row)
    case Dr.D3{+e, +f, +g} M.Three{+a, +p, +b, +q, +c, +r}:
      {==}

def rear_behind(+q: Gear, +f: Fit(q), +d: Dr.Due, +load: M.Load, +low: U32, +row: Dr.Row(q_o(q), q_v(q), 12n, M.Silicon{}, d, load), +e: {low == Dr.lowest(load) : U32}, w: Why(False{}, low, load)) -> T.Le(18n, Dr.rear(d)):
  match w:
    case Inl{+x}:
      Ent.shut_is(load, d, q_o(q), q_g(q), q_v(q), 12n, 17n, M.Silicon{}, Dr.speed_apart(q_o(q), q_g(q), q_s(q), q_v(q), 12n, fit_speed(q, f)), fit_behind(q, f), {==}, row,
        Inl{((%e : {U32.is_le(M.gap(), _) == False{} : Bool}
          x), Unit{})})
    case Inr{+x}:
      Ent.shut_is(load, d, q_o(q), q_g(q), q_v(q), 12n, 17n, M.Silicon{}, Dr.speed_apart(q_o(q), q_g(q), q_s(q), q_v(q), 12n, fit_speed(q, f)), fit_behind(q, f), {==}, row,
        Inr{many_three(d, load, q_o(q), q_v(q), row, x)})

def rear_beside(+q: Gear, +f: Fit(q), +d: Dr.Due, +load: M.Load, +low: U32, +row: Dr.Row(q_o(q), q_v(q), 12n, M.Silicon{}, d, load), +e: {low == Dr.lowest(load) : U32}, w: Why(True{}, low, load)) -> T.Le(9n, Dr.rear(d)):
  match w:
    case Inl{+x}:
      Fe.shut_side(load, d, q_o(q), q_sh(q), q_v(q), 12n, 8n, M.Silicon{}, q_sg(q), fit_sides(q, f), fit_beside(q, f), {==}, row,
        Inl{((%e : {U32.is_lt(M.side_gap(), _) == False{} : Bool}
          x), Unit{})})
    case Inr{+x}:
      Fe.shut_side(load, d, q_o(q), q_sh(q), q_v(q), 12n, 8n, M.Silicon{}, q_sg(q), fit_sides(q, f), fit_beside(q, f), {==}, row,
        Inr{many_three(d, load, q_o(q), q_v(q), row, x)})

def rear_any(w: Fm.Src, +q: Gear, +f: Fit(q), +s: F.Strip, +row: Dr.Row(q_o(q), q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)), +e: {F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, +h: Refused(Fm.src_side(w), s)) ->
    T.Le(shut_at(Fm.src_lane(w)), Dr.rear(F.s_due(s))):
  match w:
    case Fm.E{}:
      rear_beside(q, f, F.s_due(s), F.s_load(s), F.s_low(s), row, e, why(True{}, s, h))
    case Fm.R{}:
      A.le_trans(9n, 18n, Dr.rear(F.s_due(s)), {==}, rear_behind(q, f, F.s_due(s), F.s_load(s), F.s_low(s), row, e, why(False{}, s, h)))
    case Fm.A{}:
      rear_behind(q, f, F.s_due(s), F.s_load(s), F.s_low(s), row, e, why(False{}, s, h))
    case Fm.H{}:
      rear_behind(q, f, F.s_due(s), F.s_load(s), F.s_low(s), row, e, why(False{}, s, h))
    case Fm.L{}:
      rear_behind(q, f, F.s_due(s), F.s_load(s), F.s_low(s), row, e, why(False{}, s, h))
    case Fm.X{}:
      rear_behind(q, f, F.s_due(s), F.s_load(s), F.s_low(s), row, e, why(False{}, s, h))

def refuse_low(+w: Fm.Src, +q: Gear, +f: Fit(q), +s: F.Strip, +row: Dr.Row(q_o(q), q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)), +h: Refused(Fm.src_side(w), s),
  x: St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, T.Le(shut_at(Fm.src_lane(w)), Dr.rear(F.s_due(s))))) -> T.Le(shut_at(Fm.src_lane(w)), Dr.rear(F.s_due(s))):
  match x:
    case Inl{+e}:
      rear_any(w, q, f, s, row, e, h)
    case Inr{r}:
      r

law refuses:
  for +w: Fm.Src
  for +q: Gear
  for +s: F.Strip
  for +f: Fit(q)
  for +la: Lane(q, Fm.src_lane(w), s)
  for +h: Refused(Fm.src_side(w), s)
  T.Le(shut_at(Fm.src_lane(w)), Dr.rear(F.s_due(s)))

def refuses(w, q, s, f, la, h):
  refuse_low(w, q, f, s, lane_row(q, Fm.src_lane(w), s, la), h, lane_low(q, Fm.src_lane(w), s, la))

# ---- One block's silicon on its belt ----

# What is on the belt with n more, entered at y.
def drop(+y: U32, +load: M.Load) -> M.Load:
  Ent.or_load(M.push(load, M.Silicon{}, y))

def heap(n: Nat, +y: U32, +load: M.Load) -> M.Load:
  match n:
    case 0n:
      load
    case 1n+m:
      drop(y, heap(m, y, load))

# With one on it, the last deadline is this and 12.
def fresh(w: Fm.Src) -> Nat:
  match w:
    case Fm.E{}:
      3n
    case o:
      17n

def Rear(+w: Fm.Src, +n: Nat, +r0: Nat, +r: Nat) -> Data:
  St.OneOf(T.Le(r, Nat.add(Nat.mul(12n, n), fresh(w))), T.Le(r, Nat.add(Nat.mul(12n, n), r0)))

def More(+q: Gear, +w: Fm.Src, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool) -> Data:
  M.Both(Lane(q, Fm.src_lane(w), s), M.Both({Dr.many(F.s_due(s)) == Nat.add(n, Dr.many(F.s_due(s0))) : Nat}, M.Both(Rear(w, n, Dr.rear(F.s_due(s0)), Dr.rear(F.s_due(s))),
    M.Both(M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(s0) : Bool}),
      M.Both({F.s_low(s) == F.s_low(s0) : U32}, M.Both({M.open(F.s_low(s0), Fm.src_side(w)) == True{} : Bool}, {F.s_load(s) == heap(n, M.entry(Fm.src_side(w)), F.s_load(s0)) : M.Load}))))))

def more_lane(+q: Gear, +w: Fm.Src, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: More(q, w, n, s0, s, woke)) -> Lane(q, Fm.src_lane(w), s):
  (a, r) = h
  a

def more_many(+q: Gear, +w: Fm.Src, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: More(q, w, n, s0, s, woke)) -> {Dr.many(F.s_due(s)) == Nat.add(n, Dr.many(F.s_due(s0))) : Nat}:
  (a, (b, r)) = h
  b

def more_rear(+q: Gear, +w: Fm.Src, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: More(q, w, n, s0, s, woke)) -> Rear(w, n, Dr.rear(F.s_due(s0)), Dr.rear(F.s_due(s))):
  (a, (b, (c, r))) = h
  c

def more_awake(+q: Gear, +w: Fm.Src, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: More(q, w, n, s0, s, woke)) -> M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(s0) : Bool}):
  (a, (b, (c, (d, r)))) = h
  d

def more_low(+q: Gear, +w: Fm.Src, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: More(q, w, n, s0, s, woke)) -> {F.s_low(s) == F.s_low(s0) : U32}:
  (a, (b, (c, (d, (e, r))))) = h
  e

def more_open(+q: Gear, +w: Fm.Src, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: More(q, w, n, s0, s, woke)) -> {M.open(F.s_low(s0), Fm.src_side(w)) == True{} : Bool}:
  (a, (b, (c, (d, (e, (f, r)))))) = h
  f

def more_load(+q: Gear, +w: Fm.Src, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: More(q, w, n, s0, s, woke)) -> {F.s_load(s) == heap(n, M.entry(Fm.src_side(w)), F.s_load(s0)) : M.Load}:
  (a, (b, (c, (d, (e, (f, r)))))) = h
  r

# The belt was s0 and is s after n items. woke: it is on the list again.
def Filled(+q: Gear, +w: Fm.Src, n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({s == s0 : F.Strip}, {woke == False{} : Bool})
    case 1n++m:
      More(q, w, 1n+m, s0, s, woke)

def more_of(+q: Gear, +w: Fm.Src, n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +some: T.Le(1n, n), +h: Filled(q, w, n, s0, s, woke)) -> More(q, w, n, s0, s, woke):
  match n:
    case 0n:
      Empty.absurd(More(q, w, 0n, s0, s, woke), A.false_true(some))
    case 1n+m:
      h

# The first item, then each one more.
def rear_one(w: Fm.Src, +r: Nat, +r0: Nat, g: Ent.Grown(12n, Fm.src_stay(w), r0, r)) -> Rear(w, 1n, r0, r):
  match w g:
    case Fm.A{} Inl{h}:
      Inl{h}
    case Fm.A{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, r0], (h, Unit{}), {==})}
    case Fm.R{} Inl{h}:
      Inl{h}
    case Fm.R{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, r0], (h, Unit{}), {==})}
    case Fm.H{} Inl{h}:
      Inl{h}
    case Fm.H{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, r0], (h, Unit{}), {==})}
    case Fm.L{} Inl{h}:
      Inl{h}
    case Fm.L{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, r0], (h, Unit{}), {==})}
    case Fm.E{} Inl{h}:
      Inl{h}
    case Fm.E{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, r0], (h, Unit{}), {==})}
    case Fm.X{} Inl{h}:
      Inl{h}
    case Fm.X{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, r0], (h, Unit{}), {==})}

def rear_more(+a: Nat, +m: Nat, +f: Nat, +e: Nat, +e0: Nat, fr: St.OneOf(T.Le(f, Nat.add(12n, a)), T.Le(f, Nat.add(12n, e))), g: St.OneOf(T.Le(e, Nat.add(Nat.mul(12n, 1n+m), a)), T.Le(e, Nat.add(Nat.mul(12n, 1n+m), e0)))) ->
    St.OneOf(T.Le(f, Nat.add(Nat.mul(12n, 2n+m), a)), T.Le(f, Nat.add(Nat.mul(12n, 2n+m), e0))):
  match fr g:
    case Inl{h} x:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.Plus{T.K{2n}, T.V{1n}}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{2n}}}], [f, m, a], (h, Unit{}), {==})}
    case Inr{h} Inl{x}:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.Plus{T.K{2n}, T.V{1n}}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.Times{12n, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}}], [f, m, a, e], (h, (x, Unit{})), {==})}
    case Inr{h} Inr{x}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.Plus{T.K{2n}, T.V{1n}}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.Times{12n, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}}], [f, m, e0, e], (h, (x, Unit{})), {==})}

def rear_step(w: Fm.Src, +r: Nat, +e: Nat, g: Ent.Grown(12n, Fm.src_stay(w), e, r)) -> St.OneOf(T.Le(r, Nat.add(12n, fresh(w))), T.Le(r, Nat.add(12n, e))):
  match w g:
    case Fm.A{} Inl{h}:
      Inl{h}
    case Fm.A{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, e], (h, Unit{}), {==})}
    case Fm.R{} Inl{h}:
      Inl{h}
    case Fm.R{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, e], (h, Unit{}), {==})}
    case Fm.H{} Inl{h}:
      Inl{h}
    case Fm.H{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, e], (h, Unit{}), {==})}
    case Fm.L{} Inl{h}:
      Inl{h}
    case Fm.L{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, e], (h, Unit{}), {==})}
    case Fm.E{} Inl{h}:
      Inl{h}
    case Fm.E{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, e], (h, Unit{}), {==})}
    case Fm.X{} Inl{h}:
      Inl{h}
    case Fm.X{} Inr{+h}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, e], (h, Unit{}), {==})}

def many_more(+m: Nat, +a: Nat, +b: Nat, +c: Nat, +g: {a == 1n+b : Nat}, +h: {b == Nat.add(m, c) : Nat}) -> {a == Nat.add(1n+m, c) : Nat}:
  %h : {a == 1n+_ : Nat}
  g

def Next(+q: Gear, +w: Fm.Src, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +hb: Nat, +todo: +List<Nat>, +next: M.Load) -> Data:
  Sigma<&2, &2, Bool, +again => M.Both({M.wake(Fm.wakes(s), hb, M.wake(woke, hb, todo)) == M.wake(again, hb, todo) : +List<Nat>}, Filled(q, w, 1n+n, s0, Fm.fuller(w, s, next), again))>

def added_long(d: Dr.Due, +c: Nat, +j: Nat, +le: T.Le(Dr.many(Ent.added(d, c, j)), 3n), +m: {Dr.many(Ent.added(d, c, j)) == 1n+Dr.many(d) : Nat}) -> T.Le(1n+j, Dr.rear(Ent.added(d, c, j))):
  match d:
    case Dr.D0{}:
      A.le_refl(1n+j)
    case Dr.D1{+e}:
      Ent.over_a(1n+j, Nat.add(e, c), Ent.greater_of(Nat.is_le(1n+j, Nat.add(e, c)), 1n+j, Nat.add(e, c), {==}))
    case Dr.D2{+e, +f}:
      Ent.over_a(1n+j, Nat.add(f, c), Ent.greater_of(Nat.is_le(1n+j, Nat.add(f, c)), 1n+j, Nat.add(f, c), {==}))
    case Dr.D3{+e, +f, +h}:
      Empty.absurd(T.Le(1n+j, h), A.false_true(A.le_of_eq(4n, 3n, Equal.sym(Nat, 3n, 4n, m))))

def many_most(d: Dr.Due) -> T.Le(Dr.many(d), 3n):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, h}:
      {==}

def stay_shut(w: Fm.Src) -> T.Le(shut_at(Fm.src_lane(w)), 1n+Fm.src_stay(w)):
  match w:
    case Fm.A{}:
      {==}
    case Fm.R{}:
      {==}
    case Fm.H{}:
      {==}
    case Fm.L{}:
      {==}
    case Fm.E{}:
      {==}
    case Fm.X{}:
      {==}

def stay_most(w: Fm.Src) -> T.Le(Fm.src_stay(w), 28n):
  match w:
    case Fm.A{}:
      {==}
    case Fm.R{}:
      {==}
    case Fm.H{}:
      {==}
    case Fm.L{}:
      {==}
    case Fm.E{}:
      {==}
    case Fm.X{}:
      {==}

def Got(+q: Gear, +w: Fm.Src, +s: F.Strip, +next: M.Load) -> Data:
  Fe.Entered(q_o(q), q_v(q), 12n, Fm.src_stay(w), 28n, M.Silicon{}, F.s_due(s), next)

def new_lane(+q: Gear, +w: Fm.Src, +s: F.Strip, +next: M.Load, e: Got(q, w, s, next)) -> Lane(q, Fm.src_lane(w), Fm.fuller(w, s, next)):
  (+row, (+m, (+tall, g))) = e
  (row, (tall, (Inr{{==}}, Inr{A.le_trans(shut_at(Fm.src_lane(w)), 1n+Fm.src_stay(w), Dr.rear(Ent.added(F.s_due(s), 12n, Fm.src_stay(w))), stay_shut(w),
    added_long(F.s_due(s), 12n, Fm.src_stay(w), many_most(Ent.added(F.s_due(s), 12n, Fm.src_stay(w))), m))})))

def new_many(+q: Gear, +w: Fm.Src, +s: F.Strip, +next: M.Load, e: Got(q, w, s, next)) -> {Dr.many(Ent.added(F.s_due(s), 12n, Fm.src_stay(w))) == 1n+Dr.many(F.s_due(s)) : Nat}:
  (row, (m, (tall, g))) = e
  m

def new_rear(+q: Gear, +w: Fm.Src, +s: F.Strip, +next: M.Load, e: Got(q, w, s, next)) -> Ent.Grown(12n, Fm.src_stay(w), Dr.rear(F.s_due(s)), Dr.rear(Ent.added(F.s_due(s), 12n, Fm.src_stay(w)))):
  (row, (m, (tall, g))) = e
  g

def dropped(+y: U32, +load: M.Load, +next: M.Load, +in: {M.push(load, M.Silicon{}, y) == Some{next} : Maybe<&2, M.Load>}) -> {next == drop(y, load) : M.Load}:
  Equal.cong(Maybe<&2, M.Load>, M.Load, x => Ent.or_load(x), Some{next}, M.push(load, M.Silicon{}, y), Equal.sym(Maybe<&2, M.Load>, M.push(load, M.Silicon{}, y), Some{next}, in))

def In(+w: Fm.Src, +s: F.Strip, +next: M.Load) -> Data:
  Fm.Pushed(w, s, next)

def in_push(+w: Fm.Src, +s: F.Strip, +next: M.Load, x: In(w, s, next)) -> {M.push(F.s_load(s), M.Silicon{}, M.entry(Fm.src_side(w))) == Some{next} : Maybe<&2, M.Load>}:
  (a, b) = x
  a

def in_open(+w: Fm.Src, +s: F.Strip, +next: M.Load, x: In(w, s, next)) -> {M.open(F.s_low(s), Fm.src_side(w)) == True{} : Bool}:
  (a, b) = x
  b

def put_first(+q: Gear, +w: Fm.Src, +s: F.Strip, +hb: Nat, +todo: +List<Nat>, +next: M.Load, +e: Got(q, w, s, next), +in: In(w, s, next)) -> Next(q, w, 0n, s, s, False{}, hb, todo, next):
  (Fm.wakes(s), ({==}, (new_lane(q, w, s, next, e), (new_many(q, w, s, next, e), (rear_one(w, Dr.rear(Ent.added(F.s_due(s), 12n, Fm.src_stay(w))), Dr.rear(F.s_due(s)), new_rear(q, w, s, next, e)), (({==}, {==}),
    ({==}, (in_open(w, s, next, in), dropped(M.entry(Fm.src_side(w)), F.s_load(s), next, in_push(w, s, next, in))))))))))

def put_again(+q: Gear, +w: Fm.Src, +m: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +hb: Nat, +todo: +List<Nat>, +next: M.Load, +e: Got(q, w, s, next), +in: In(w, s, next), +h: More(q, w, 1n+m, s0, s, woke)) ->
    Next(q, w, 1n+m, s0, s, woke, hb, todo, next):
  (woke, ((%Equal.sym(Nat, F.s_nap(s), 0n, M.fst({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(s0) : Bool}, more_awake(q, w, 1n+m, s0, s, woke, h))) : {M.wake(Nat.is_eq(_, 60n), hb, M.wake(woke, hb, todo)) == M.wake(woke, hb, todo) : +List<Nat>}
      {==}), (new_lane(q, w, s, next, e), (many_more(1n+m, Dr.many(Ent.added(F.s_due(s), 12n, Fm.src_stay(w))), Dr.many(F.s_due(s)), Dr.many(F.s_due(s0)), new_many(q, w, s, next, e), more_many(q, w, 1n+m, s0, s, woke, h)),
        (rear_more(fresh(w), m, Dr.rear(Ent.added(F.s_due(s), 12n, Fm.src_stay(w))), Dr.rear(F.s_due(s)), Dr.rear(F.s_due(s0)),
            rear_step(w, Dr.rear(Ent.added(F.s_due(s), 12n, Fm.src_stay(w))), Dr.rear(F.s_due(s)), new_rear(q, w, s, next, e)), more_rear(q, w, 1n+m, s0, s, woke, h)),
          (({==}, M.snd({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(s0) : Bool}, more_awake(q, w, 1n+m, s0, s, woke, h))), (more_low(q, w, 1n+m, s0, s, woke, h), (more_open(q, w, 1n+m, s0, s, woke, h),
            (%more_load(q, w, 1n+m, s0, s, woke, h) : {next == drop(M.entry(Fm.src_side(w)), _) : M.Load}
              dropped(M.entry(Fm.src_side(w)), F.s_load(s), next, in_push(w, s, next, in)))))))))))

# An item from where w stands is at the end in time.
def near_go(+o: U32, +y: U32, +mid: U32, +far: Nat, +e: {y == mid : U32}, +h: T.Le(T.val(o), Nat.add(T.val(mid), far))) -> T.Le(T.val(o), Nat.add(T.val(y), far)):
  %Equal.sym(U32, y, mid, e) : T.Le(T.val(o), Nat.add(T.val(_), far))
  h

def near(w: Fm.Src, +q: Gear, +f: Fit(q), +y: U32, +e: {y == M.entry(Fm.src_side(w)) : U32}) -> T.Le(T.val(q_o(q)), Nat.add(T.val(y), Nat.mul(1n+Fm.src_stay(w), q_v(q)))):
  match w:
    case Fm.E{}:
      near_go(q_o(q), y, q_mid(q), Nat.mul(15n, q_v(q)), Equal.trans(U32, y, M.middle(), q_mid(q), e, fit_mid(q, f)), fit_half(q, f))
    case Fm.A{}:
      Dr.afar(q_o(q), y, q_v(q), 12n, 28n, fit_wide(q, f))
    case Fm.R{}:
      Dr.afar(q_o(q), y, q_v(q), 12n, 28n, fit_wide(q, f))
    case Fm.H{}:
      Dr.afar(q_o(q), y, q_v(q), 12n, 28n, fit_wide(q, f))
    case Fm.L{}:
      Dr.afar(q_o(q), y, q_v(q), 12n, 28n, fit_wide(q, f))
    case Fm.X{}:
      Dr.afar(q_o(q), y, q_v(q), 12n, 28n, fit_wide(q, f))

def ty_of(side: Bool) -> T.Below(M.entry(side), M.one()):
  match side:
    case True{}:
      {==}
    case False{}:
      {==}

def got(+q: Gear, +w: Fm.Src, +f: Fit(q), +s: F.Strip, +next: M.Load, +la: Lane(q, Fm.src_lane(w), s), +in: In(w, s, next)) -> Got(q, w, s, next):
  Fe.enter_is(F.s_load(s), F.s_due(s), next, q_o(q), q_v(q), 12n, Fm.src_stay(w), 28n, stay_most(w), M.Silicon{}, M.entry(Fm.src_side(w)), near(w, q, f, M.entry(Fm.src_side(w)), {==}), ty_of(Fm.src_side(w)),
    lane_row(q, Fm.src_lane(w), s, la), lane_tall(q, Fm.src_lane(w), s, la), in_push(w, s, next, in))

def put(+q: Gear, +w: Fm.Src, n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +hb: Nat, +todo: +List<Nat>, +next: M.Load, +f: Fit(q), +la: Lane(q, Fm.src_lane(w), s0),
  +h: Filled(q, w, n, s0, s, woke), +in: In(w, s, next)) -> Next(q, w, n, s0, s, woke, hb, todo, next):
  match n:
    case 0n:
      +es = {M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, h) : {s == s0 : F.Strip}}
      +ew = {M.snd({s == s0 : F.Strip}, {woke == False{} : Bool}, h) : {woke == False{} : Bool}}
      %Equal.sym(Bool, woke, False{}, ew) : Next(q, w, 0n, s0, s, _, hb, todo, next)
      %es : Next(q, w, 0n, _, s, False{}, hb, todo, next)
      +ls = {(%Equal.sym(F.Strip, s, s0, es) : Lane(q, Fm.src_lane(w), _)
        la) : Lane(q, Fm.src_lane(w), s)}
      put_first(q, w, s, hb, todo, next, got(q, w, f, s, next, ls, in), in)
    case 1n++m:
      put_again(q, w, m, s0, s, woke, hb, todo, next, got(q, w, f, s, next, more_lane(q, w, 1n+m, s0, s, woke, h), in), in, h)

# ---- For Oven.bend: the block w, its board and what is still to visit ----

type Hand is Data:
  Hand{t: M.Timing, l: B.Luck, b: F.Beat, k: B.Tick, w: Fm.Src, z: F.Z, todo: +List<Nat>, q: Gear}

def oven_of(h: Hand) -> Ov.Oven:
  match h:
    case Hand{+t, +l, b, k, +w, z, todo, q}:
      Ov.Oven{P.parts(t, l), k, Fm.src_at(w), P.near(l, Fm.src_at(w), Fm.src_base(w))}

# The board after n silicon of w's went to its belt.
def put_on(+w: Fm.Src, +s: F.Strip, +g: Fm.Trio, +z: F.Z) -> F.Z:
  F.set_lane(Fm.src_lane(w), s, Fm.flip(g, z))

def Base(+w: Fm.Src, +z: F.Z, +q: Gear) -> Data:
  M.Both(Fit(q), Lane(q, Fm.src_lane(w), Fm.my_lane(w, z)))

def GaveAt(+b: F.Beat, +w: Fm.Src, +z: F.Z, +todo: +List<Nat>, +q: Gear, +n: Nat, +r: B.Work) -> Data:
  M.Both(Base(w, z, q),
    Sigma<&2, &2, F.Strip, +s => Sigma<&2, &2, Bool, +woke => Sigma<&2, &2, Fm.Trio, +g =>
      M.Both({r == F.work_at(b, put_on(w, s, g, z), M.wake(woke, Fm.lane_no(w), todo)) : B.Work}, Filled(q, w, n, Fm.my_lane(w, z), s, woke))>>>)

def Gave(h: Hand, +n: Nat, +r: B.Work) -> Data:
  match h:
    case Hand{t, l, +b, k, +w, +z, +todo, +q}:
      GaveAt(b, w, z, todo, q, n, r)

def lane_put(w: Fm.Src, +s: F.Strip, +g: Fm.Trio, +z: F.Z) -> {Fm.my_lane(w, put_on(w, s, g, z)) == s : F.Strip}:
  match w:
    case Fm.A{}:
      {==}
    case Fm.R{}:
      {==}
    case Fm.H{}:
      {==}
    case Fm.L{}:
      {==}
    case Fm.E{}:
      {==}
    case Fm.X{}:
      {==}

def put_put(w: Fm.Src, +s: F.Strip, +r: F.Strip, +g: Fm.Trio, +h: Fm.Trio, +z: F.Z) -> {F.set_lane(Fm.src_lane(w), r, Fm.flip(h, put_on(w, s, g, z))) == put_on(w, r, h, z) : F.Z}:
  match w:
    case Fm.A{}:
      {==}
    case Fm.R{}:
      {==}
    case Fm.H{}:
      {==}
    case Fm.L{}:
      {==}
    case Fm.E{}:
      {==}
    case Fm.X{}:
      {==}

def gave_put(+b: F.Beat, +w: Fm.Src, +z: F.Z, +todo: +List<Nat>, +q: Gear, +n: Nat, +s: F.Strip, +woke: Bool, +h: Fm.Trio, +next: M.Load, +r: B.Work, +wl: Base(w, z, q),
  +e: {r == F.work_at(b, put_on(w, Fm.fuller(w, s, next), h, z), M.wake(Fm.wakes(s), Fm.lane_no(w), M.wake(woke, Fm.lane_no(w), todo))) : B.Work}, x: Next(q, w, n, Fm.my_lane(w, z), s, woke, Fm.lane_no(w), todo, next)) ->
    GaveAt(b, w, z, todo, q, 1n+n, r):
  (+again, y) = x
  (+u, f) = y
  (wl, (Fm.fuller(w, s, next), (again, (h, ((%u : {r == F.work_at(b, put_on(w, Fm.fuller(w, s, next), h, z), _) : B.Work}
    e), f)))))

def gave_in(+b: F.Beat, +w: Fm.Src, +z: F.Z, +todo: +List<Nat>, +q: Gear, +n: Nat, +s: F.Strip, +woke: Bool, +g: Fm.Trio, +r: B.Work, +wl: Base(w, z, q), +h: Filled(q, w, n, Fm.my_lane(w, z), s, woke),
  x: Fm.SiliconIn(w, b, put_on(w, s, g, z), M.wake(woke, Fm.lane_no(w), todo), r)) -> GaveAt(b, w, z, todo, q, 1n+n, r):
  (+next, x1) = x
  (+h1, x3) = x1
  (+in, e) = x3
  +ls = {lane_put(w, s, g, z) : {Fm.my_lane(w, put_on(w, s, g, z)) == s : F.Strip}}
  +in2 = {(%ls : In(w, _, next)
    in) : In(w, s, next)}
  +e1 = {(%ls : {r == F.work_at(b, F.set_lane(Fm.src_lane(w), Fm.fuller(w, _, next), Fm.flip(h1, put_on(w, s, g, z))), M.wake(Fm.wakes(_), Fm.lane_no(w), M.wake(woke, Fm.lane_no(w), todo))) : B.Work}
    e) : {r == F.work_at(b, F.set_lane(Fm.src_lane(w), Fm.fuller(w, s, next), Fm.flip(h1, put_on(w, s, g, z))), M.wake(Fm.wakes(s), Fm.lane_no(w), M.wake(woke, Fm.lane_no(w), todo))) : B.Work}}
  gave_put(b, w, z, todo, q, n, s, woke, h1, next, r, wl,
    (%put_put(w, s, Fm.fuller(w, s, next), g, h1, z) : {r == F.work_at(b, _, M.wake(Fm.wakes(s), Fm.lane_no(w), M.wake(woke, Fm.lane_no(w), todo))) : B.Work}
      e1),
    put(q, w, n, Fm.my_lane(w, z), s, woke, Fm.lane_no(w), todo, next, M.fst(Fit(q), Lane(q, Fm.src_lane(w), Fm.my_lane(w, z)), wl), M.snd(Fit(q), Lane(q, Fm.src_lane(w), Fm.my_lane(w, z)), wl), h, in2))

def valves_go(+t: M.Timing, +l: B.Luck, +b: F.Beat, +w: Fm.Src, +z: F.Z, +todo: +List<Nat>, +q: Gear, +n: Nat, +r: B.Work, g: GaveAt(b, w, z, todo, q, n, r)) -> Mo.Valves(P.parts(t, l), B.cells_of(r)):
  (wl, (+s, (+woke, (+g1, (+e, f))))) = g
  %Equal.sym(B.Work, r, F.work_at(b, put_on(w, s, g1, z), M.wake(woke, Fm.lane_no(w), todo)), e) : Mo.Valves(P.parts(t, l), B.cells_of(_))
  F.valves(t, l, b, put_on(w, s, g1, z))

def gave_valves(h: Hand, +n: Nat, +r: B.Work, +g: Gave(h, n, r)) -> Mo.Valves(Ov.parts_of(oven_of(h)), B.cells_of(r)):
  match h:
    case Hand{+t, +l, +b, +k, +w, +z, +todo, +q}:
      valves_go(t, l, b, w, z, todo, q, n, r, g)

def pass_put(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Fm.Src, +z: F.Z, +todo: +List<Nat>, +q: Gear, +n: Nat, +a: B.Work, +r: B.Work, +s: F.Strip, +woke: Bool, +g: Fm.Trio,
  +wl: Base(w, z, q), +e: {a == F.work_at(b, put_on(w, s, g, z), M.wake(woke, Fm.lane_no(w), todo)) : B.Work}, +f: Filled(q, w, n, Fm.my_lane(w, z), s, woke),
  x: Ov.Sends(Ov.Oven{P.parts(t, l), k, Fm.src_at(w), P.near(l, Fm.src_at(w), Fm.src_base(w))}, a, r)) -> GaveAt(b, w, z, todo, q, 1n+n, r):
  (+y, x1) = x
  (near, x2) = x1
  gave_in(b, w, z, todo, q, n, s, woke, g, r, wl, f, Fm.silicon_lands(w, t, l, b, put_on(w, s, g, z), M.wake(woke, Fm.lane_no(w), todo), k, y, r, near,
    (%e : Mo.Landing(P.parts(t, l), k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(Fm.src_at(w)), M.Silicon{}, y), _, r)
      x2)))

def pass_go(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Fm.Src, +z: F.Z, +todo: +List<Nat>, +q: Gear, +n: Nat, +a: B.Work, +r: B.Work, g: GaveAt(b, w, z, todo, q, n, a),
  x: Ov.Sends(Ov.Oven{P.parts(t, l), k, Fm.src_at(w), P.near(l, Fm.src_at(w), Fm.src_base(w))}, a, r)) -> GaveAt(b, w, z, todo, q, 1n+n, r):
  (+wl, (+s, (+woke, (+g1, (+e, f))))) = g
  pass_put(t, l, b, k, w, z, todo, q, n, a, r, s, woke, g1, wl, e, f, x)

def gave_pass(h: Hand, +n: Nat, +a: B.Work, +r: B.Work, +g: Gave(h, n, a), x: Ov.Sends(oven_of(h), a, r)) -> Gave(h, 1n+n, r):
  match h:
    case Hand{+t, +l, +b, +k, +w, +z, +todo, +q}:
      pass_go(t, l, b, k, w, z, todo, q, n, a, r, g, x)

def flips_of(+z: F.Z) -> Fm.Trio:
  Fm.Trio{F.z_fj(z), F.z_fi(z), F.z_fg(z)}

def put_same(w: Fm.Src, +b: F.Beat, +z: F.Z, +todo: +List<Nat>) -> {F.work_at(b, z, todo) == F.work_at(b, put_on(w, Fm.my_lane(w, z), flips_of(z), z), M.wake(False{}, Fm.lane_no(w), todo)) : B.Work}:
  match w:
    case Fm.A{}:
      {==}
    case Fm.R{}:
      {==}
    case Fm.H{}:
      {==}
    case Fm.L{}:
      {==}
    case Fm.E{}:
      {==}
    case Fm.X{}:
      {==}

def gave_none(+b: F.Beat, +w: Fm.Src, +z: F.Z, +todo: +List<Nat>, +q: Gear, +f: Fit(q), +la: Lane(q, Fm.src_lane(w), Fm.my_lane(w, z))) -> GaveAt(b, w, z, todo, q, 0n, F.work_at(b, z, todo)):
  ((f, la), (Fm.my_lane(w, z), (False{}, (flips_of(z), (put_same(w, b, z, todo), ({==}, {==}))))))
