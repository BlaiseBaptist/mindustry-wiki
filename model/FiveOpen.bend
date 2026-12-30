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
