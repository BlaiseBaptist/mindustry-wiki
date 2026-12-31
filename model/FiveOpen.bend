import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as Ent
import ./FiveBehind.bend as Be
import ./FiveLanes.bend as Fl
import ./FiveMoves.bend as Fm
import ./FiveSilicon.bend as Sil
import ./FiveSpread.bend as Fs
import ./FiveState.bend as F
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The belt c of the print with five smelters is open to R whenever R ends a
# craft: what holds of its items, joined to the numbers of FiveBehind.bend.

# A little room between the middle and the gap: 64 roundings.
def Room(+q: Fl.Gear) -> Data:
  T.Le(Nat.add(T.val(Fl.q_g(q)), 2048n), T.val(Fl.q_mid(q)))

# Its items all came from the side, or are further on.
def Openly(+q: Fl.Gear, +s: F.Strip) -> Data:
  M.Both(T.Le(Dr.many(F.s_due(s)), 2n), M.Both(T.Below(M.gap(), F.s_low(s)), Sigma<&2, &2, Nat, +n => M.Both(Fs.Spread(T.val(Fl.q_mid(q)), n, F.s_load(s)), T.Le(Nat.add(n, Nat.mul(32n, Dr.rear(F.s_due(s)))), 2048n))>))

# m, l: E's silicon and steps left; k: R's steps left; v, w: E and R were visited; tl: the belt is still to be visited.
def Cee(+q: Fl.Gear, +s: F.Strip, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +tl: Nat) -> Data:
  M.Both(Fs.Spread(0n, 0n, F.s_load(s)), M.Both(St.OneOf(Openly(q, s), Be.Back(Dr.rear(F.s_due(s)), k, w, tl)),
    St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, M.Both(T.Below(M.gap(), F.s_low(s)), Be.Late(Dr.rear(F.s_due(s)), m, l, k, v, w, tl)))))

# ---- R is never refused ----

def open_behind(+low: U32, +o: M.No(M.open(low, False{})), +g: T.Below(M.gap(), low)) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, M.open(low, False{}), False{}, Equal.sym(Bool, M.open(low, False{}), True{}, g), o))

def full_far(+q: Fl.Gear, +f: Fl.Fit(q), +s: F.Strip, +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)), +x: {Fl.is_three(F.s_load(s)) == True{} : Bool}) -> T.Le(18n, Dr.rear(F.s_due(s))):
  Fl.rear_behind(q, f, F.s_due(s), F.s_load(s), Dr.lowest(F.s_load(s)), row, {==}, Inr{x})

def not_open(+q: Fl.Gear, +s: F.Strip, +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)), +h: Openly(q, s), y: Fl.Why(False{}, F.s_low(s), F.s_load(s))) -> Empty:
  match y:
    case Inl{+o}:
      open_behind(F.s_low(s), o, M.fst(T.Below(M.gap(), F.s_low(s)), Sigma<&2, &2, Nat, +n => M.Both(Fs.Spread(T.val(Fl.q_mid(q)), n, F.s_load(s)), T.Le(Nat.add(n, Nat.mul(32n, Dr.rear(F.s_due(s)))), 2048n))>, M.snd(T.Le(Dr.many(F.s_due(s)), 2n), M.Both(T.Below(M.gap(), F.s_low(s)), Sigma<&2, &2, Nat, +n => M.Both(Fs.Spread(T.val(Fl.q_mid(q)), n, F.s_load(s)), T.Le(Nat.add(n, Nat.mul(32n, Dr.rear(F.s_due(s)))), 2048n))>), h)))
    case Inr{+x}:
      A.false_true(A.le_trans(3n, Dr.many(F.s_due(s)), 2n, Fl.many_three(F.s_due(s), F.s_load(s), Fl.q_o(q), Fl.q_v(q), row, x), M.fst(T.Le(Dr.many(F.s_due(s)), 2n), M.Both(T.Below(M.gap(), F.s_low(s)), Sigma<&2, &2, Nat, +n => M.Both(Fs.Spread(T.val(Fl.q_mid(q)), n, F.s_load(s)), T.Le(Nat.add(n, Nat.mul(32n, Dr.rear(F.s_due(s)))), 2048n))>), h)))

def not_near(+q: Fl.Gear, +f: Fl.Fit(q), +s: F.Strip, +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)), +r: T.Le(Dr.rear(F.s_due(s)), 17n), +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +tl: Nat,
  z: St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, M.Both(T.Below(M.gap(), F.s_low(s)), Be.Late(Dr.rear(F.s_due(s)), m, l, k, v, w, tl))), y: Fl.Why(False{}, F.s_low(s), F.s_load(s))) -> Empty:
  match z y:
    case Inl{+e} Inl{+o}:
      A.false_true(A.le_trans(18n, Dr.rear(F.s_due(s)), 17n, Fl.rear_behind(q, f, F.s_due(s), F.s_load(s), F.s_low(s), row, e, Inl{o}), r))
    case Inr{(+g, t)} Inl{+o}:
      open_behind(F.s_low(s), o, g)
    case _ Inr{+x}:
      A.false_true(A.le_trans(18n, Dr.rear(F.s_due(s)), 17n, full_far(q, f, s, row, x), r))

law never_refused:
  for +q: Fl.Gear
  for +f: Fl.Fit(q)
  for +s: F.Strip
  for +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s))
  for +m: Nat
  for +l: Nat
  for +v: Nat
  for +tl: Nat
  for +t1: T.Le(tl, 1n)
  for +h: Cee(q, s, m, l, 0n, v, 0n, tl)
  for +y: Fl.Refused(False{}, s)
  Empty

def never_go(+q: Fl.Gear, +f: Fl.Fit(q), +s: F.Strip, +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)), +m: Nat, +l: Nat, +v: Nat, +tl: Nat, +t1: T.Le(tl, 1n), +y: Fl.Refused(False{}, s),
  o: St.OneOf(Openly(q, s), Be.Back(Dr.rear(F.s_due(s)), 0n, 0n, tl)), +z: St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, M.Both(T.Below(M.gap(), F.s_low(s)), Be.Late(Dr.rear(F.s_due(s)), m, l, 0n, v, 0n, tl)))) -> Empty:
  match o:
    case Inl{+h}:
      not_open(q, s, row, h, Fl.why(False{}, s, y))
    case Inr{+b}:
      not_near(q, f, s, row, Be.open_now(Dr.rear(F.s_due(s)), tl, b, t1), m, l, 0n, v, 0n, tl, z, Fl.why(False{}, s, y))

def never_refused(q, f, s, row, m, l, v, tl, t1, h, y):
  (+a, h1) = h
  (+o, +z) = h1
  never_go(q, f, s, row, m, l, v, tl, t1, y, o, z)

# ---- Where the items are ----

def spot0(+p: U32, +n: Nat, +e: T.Below(p, M.one())) -> Fs.Spot(0n, n, p):
  (e, A.zero_le(Nat.add(T.val(p), n)))

# One more at y, which is short of 0.7.
def tops_push(load: M.Load, +y: U32, +e1: T.Below(y, M.one()), +e2: T.Below(y, Fs.top()), +h: Fs.Spread(0n, 0n, load)) -> Fs.Spread(0n, 0n, Fl.drop(y, load)):
  match load:
    case M.Empty{}:
      spot0(y, 0n, e1)
    case M.One{+a, +p}:
      (h, (spot0(y, 0n, e1), e2))
    case M.Two{+a, +p, +b, +q}:
      (hp, (hq, t)) = h
      (hp, (hq, (spot0(y, 0n, e1), e2)))
    case M.Three{+a, +p, +b, +q, +c, +r}:
      Unit{}

def alone_no(+sg: U32, +low: U32, +q: U32, +a: T.Under(sg, low), +b: T.Below(low, q), +c: T.Below(q, sg)) -> Empty:
  A.lt_not_le(T.val(sg), T.val(sg), A.lt_of_succ_le(T.val(sg), T.val(sg), A.le_trans(1n+T.val(sg), T.val(low), T.val(sg), T.lt_val(sg, low, a), A.le_trans(T.val(low), T.val(q), T.val(sg), T.le_val(low, q, b), T.le_val(q, sg, c)))), A.le_refl(T.val(sg)))

def lower_r(+x: U32, +y: U32) -> T.Below(M.lower(x, y), y):
  Dr.lower_right(x, y, U32.is_lt(y, x), {==})

# If the last item is past 0.7, it is alone.
def alone(load: M.Load, +h: Fs.Spread(0n, 0n, load), +a: T.Under(M.side_gap(), Dr.lowest(load))) -> T.Le(Fs.items(load), 1n):
  match load:
    case M.Empty{}:
      {==}
    case M.One{+i, +p}:
      {==}
    case M.Two{+i, +p, +b, +q}:
      (hp, (hq, +t)) = h
      Empty.absurd(T.Le(2n, 1n), alone_no(M.side_gap(), M.lower(p, q), q, a, lower_r(p, q), t))
    case M.Three{+i, +p, +b, +q, +c, +r}:
      (hp, (hq, (hr, +t))) = h
      Empty.absurd(T.Le(3n, 1n), alone_no(M.side_gap(), M.lower(M.lower(p, q), r), r, a, lower_r(M.lower(p, q), r), t))

def many_items(d: Dr.Due, load: M.Load, +o: U32, +v: Nat, +row: Dr.Row(o, v, 12n, M.Silicon{}, d, load)) -> {Dr.many(d) == Fs.items(load) : Nat}:
  match d load:
    case Dr.D0{} M.Empty{}:
      {==}
    case Dr.D0{} M.One{+a, +p}:
      Empty.absurd({Dr.many(Dr.D0{}) == Fs.items(M.One{a, p}) : Nat}, row)
    case Dr.D0{} M.Two{+a, +p, +b, +q}:
      Empty.absurd({Dr.many(Dr.D0{}) == Fs.items(M.Two{a, p, b, q}) : Nat}, row)
    case Dr.D0{} M.Three{+a, +p, +b, +q, +c, +r}:
      Empty.absurd({Dr.many(Dr.D0{}) == Fs.items(M.Three{a, p, b, q, c, r}) : Nat}, row)
    case Dr.D1{+e} M.Empty{}:
      Empty.absurd({Dr.many(Dr.D1{e}) == Fs.items(M.Empty{}) : Nat}, row)
    case Dr.D1{+e} M.One{+a, +p}:
      {==}
    case Dr.D1{+e} M.Two{+a, +p, +b, +q}:
      Empty.absurd({Dr.many(Dr.D1{e}) == Fs.items(M.Two{a, p, b, q}) : Nat}, row)
    case Dr.D1{+e} M.Three{+a, +p, +b, +q, +c, +r}:
      Empty.absurd({Dr.many(Dr.D1{e}) == Fs.items(M.Three{a, p, b, q, c, r}) : Nat}, row)
    case Dr.D2{+e, +f} M.Empty{}:
      Empty.absurd({Dr.many(Dr.D2{e, f}) == Fs.items(M.Empty{}) : Nat}, row)
    case Dr.D2{+e, +f} M.One{+a, +p}:
      Empty.absurd({Dr.many(Dr.D2{e, f}) == Fs.items(M.One{a, p}) : Nat}, row)
    case Dr.D2{+e, +f} M.Two{+a, +p, +b, +q}:
      {==}
    case Dr.D2{+e, +f} M.Three{+a, +p, +b, +q, +c, +r}:
      Empty.absurd({Dr.many(Dr.D2{e, f}) == Fs.items(M.Three{a, p, b, q, c, r}) : Nat}, row)
    case Dr.D3{+e, +f, +g} M.Empty{}:
      Empty.absurd({Dr.many(Dr.D3{e, f, g}) == Fs.items(M.Empty{}) : Nat}, row)
    case Dr.D3{+e, +f, +g} M.One{+a, +p}:
      Empty.absurd({Dr.many(Dr.D3{e, f, g}) == Fs.items(M.One{a, p}) : Nat}, row)
    case Dr.D3{+e, +f, +g} M.Two{+a, +p, +b, +q}:
      Empty.absurd({Dr.many(Dr.D3{e, f, g}) == Fs.items(M.Two{a, p, b, q}) : Nat}, row)
    case Dr.D3{+e, +f, +g} M.Three{+a, +p, +b, +q, +c, +r}:
      {==}

# E's item, behind nothing or one past 0.7.
def past_mid(+m: U32, +sg: U32, +p: U32, +a: T.Below(m, sg), +b: T.Under(sg, p)) -> T.Below(m, p):
  T.lt_le(m, p, T.lt_of(m, sg, p, a, b))

def mid_spot(+mid: U32, +a: T.Below(mid, M.one())) -> Fs.Spot(T.val(mid), 0n, mid):
  (a, A.le_add_r(T.val(mid), 0n))

def beside(load: M.Load, +mid: U32, +e1: T.Below(mid, M.one()), +e2: T.Below(mid, Fs.top()), +e3: T.Below(mid, M.side_gap()), +one: T.Le(Fs.items(load), 1n), +h: Fs.Spread(0n, 0n, load), +a: T.Under(M.side_gap(), Dr.lowest(load))) -> Fs.Spread(T.val(mid), 0n, Fl.drop(mid, load)):
  match load:
    case M.Empty{}:
      mid_spot(mid, e1)
    case M.One{+i, +p}:
      (hp, z) = h
      ((hp, A.le_trans(T.val(mid), T.val(p), Nat.add(T.val(p), 0n), T.le_val(mid, p, past_mid(mid, M.side_gap(), p, e3, a)), A.le_add_r(T.val(p), 0n))), (mid_spot(mid, e1), e2))
    case M.Two{i, p, b, q}:
      Empty.absurd(Fs.Spread(T.val(mid), 0n, Fl.drop(mid, M.Two{i, p, b, q})), A.false_true(one))
    case M.Three{i, p, b, q, c, r}:
      Empty.absurd(Fs.Spread(T.val(mid), 0n, Fl.drop(mid, M.Three{i, p, b, q, c, r})), A.false_true(one))
