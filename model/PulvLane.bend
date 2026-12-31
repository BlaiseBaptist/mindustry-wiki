import Base
import ./Arith.bend as A
import ./Drift.bend as D
import ./Machine.bend as M
import ./PulvOne.bend as P
import ./Timing.bend as T

# A slow belt that is loaded from behind and nowhere else: when it takes the next item.
# Written by explore/pulver/proof/pre.py from lane.src.
#
# c: after so many visits it surely does. Each item put on it adds 12: a belt looks for
# room only in its own turn, so it can get more than one in a tick. At least v is what a
# visit moves an item. r1, r2, r4: how far from the end the last item, the one before it
# and the lead of three may still be when the belt opens.


def Near1(+o: U32, +v: Nat, +r: Nat, +c: Nat, +x: U32) -> Data:
  D.Near(o, x, Nat.add(Nat.mul(c, v), r))

# One item and how far it is.
def Mid(+o: U32, +v: Nat, +r: Nat, +c: Nat, +x: U32) -> Data:
  M.Both(P.In(x), Near1(o, v, r, c, x))

def Head(+o: U32, +v: Nat, +r4: Nat, c: Nat, +x: U32) -> Data:
  match c:
    case 0n:
      M.Yes(False{})
    case 1n:
      M.Yes(False{})
    case 2n:
      M.Yes(False{})
    case 3n:
      M.Yes(False{})
    case 4n:
      M.Yes(False{})
    case 5n:
      M.Yes(False{})
    case 6n:
      M.Yes(False{})
    case 7n+i:
      Mid(o, v, r4, i, x)

def Lane(+o: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, u: P.Ride, +c: Nat) -> Data:
  match u:
    case P.R0{}:
      {c == 0n : Nat}
    case P.R1{+x}:
      Mid(o, v, r1, c, x)
    case P.R2{+p, +x}:
      M.Both(Mid(o, v, r2, c, p), Mid(o, v, r1, c, x))
    case P.R3{+h, +p, +x}:
      M.Both(Head(o, v, r4, c, h), M.Both(Mid(o, v, r2, c, p), Mid(o, v, r1, c, x)))

# What the belt itself looks at to take an item.
def Open(c: Nat, +low: U32) -> Data:
  match c:
    case 0n:
      T.Below(M.gap(), low)
    case 1n+i:
      Unit

# ---- What the belt's speed has to satisfy ----

# g: the gap between two items.
def Fits(+o: Nat, +g: Nat, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat) -> Data:
  M.Both(M.Both(T.Le(Nat.add(r2, Nat.mul(12n, v)), r1), T.Le(r1, Nat.add(Nat.mul(12n, v), r2))), M.Both(M.Both(T.Le(Nat.add(r4, Nat.mul(5n, v)), r2), T.Le(r2, Nat.add(Nat.mul(5n, v), r4))), M.Both(M.Both(T.Le(r4, v), T.Le(o, Nat.add(Nat.mul(12n, v), r1))), T.Le(Nat.add(g, r1), o))))

def Gear(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat) -> Data:
  M.Both(D.Speed(o, g, s, v, 12n), Fits(T.val(o), T.val(g), v, r1, r2, r4))

def speed(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, gear: Gear(s, o, g, v, r1, r2, r4)) -> D.Speed(o, g, s, v, 12n):
  (a, b) = gear
  a

def fits(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, gear: Gear(s, o, g, v, r1, r2, r4)) -> Fits(T.val(o), T.val(g), v, r1, r2, r4):
  (a, b) = gear
  b

def fit12(+o: Nat, +g: Nat, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, h: Fits(o, g, v, r1, r2, r4)) -> T.Le(Nat.add(r2, Nat.mul(12n, v)), r1):
  ((a, b), ((c, d), ((e, f), i))) = h
  a

def fit21(+o: Nat, +g: Nat, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, h: Fits(o, g, v, r1, r2, r4)) -> T.Le(r1, Nat.add(Nat.mul(12n, v), r2)):
  ((a, b), ((c, d), ((e, f), i))) = h
  b

def fit42(+o: Nat, +g: Nat, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, h: Fits(o, g, v, r1, r2, r4)) -> T.Le(Nat.add(r4, Nat.mul(5n, v)), r2):
  ((a, b), ((c, d), ((e, f), i))) = h
  c

def fit24(+o: Nat, +g: Nat, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, h: Fits(o, g, v, r1, r2, r4)) -> T.Le(r2, Nat.add(Nat.mul(5n, v), r4)):
  ((a, b), ((c, d), ((e, f), i))) = h
  d

def fit4(+o: Nat, +g: Nat, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, h: Fits(o, g, v, r1, r2, r4)) -> T.Le(r4, v):
  ((a, b), ((c, d), ((e, f), i))) = h
  e

def fit_new(+o: Nat, +g: Nat, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, h: Fits(o, g, v, r1, r2, r4)) -> T.Le(o, Nat.add(Nat.mul(12n, v), r1)):
  ((a, b), ((c, d), ((e, f), i))) = h
  f

def fit_gap(+o: Nat, +g: Nat, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, h: Fits(o, g, v, r1, r2, r4)) -> T.Le(Nat.add(g, r1), o):
  ((a, b), ((c, d), ((e, f), i))) = h
  i

# ---- One item's step ----

def mid_in(+o: U32, +v: Nat, +r: Nat, +c: Nat, +x: U32, h: Mid(o, v, r, c, x)) -> P.In(x):
  (a, b) = h
  a

def mid_near(+o: U32, +v: Nat, +r: Nat, +c: Nat, +x: U32, h: Mid(o, v, r, c, x)) -> Near1(o, v, r, c, x):
  (a, b) = h
  b

# c v and what is left, a step less.
def less(c: Nat, +o: Nat, +x: Nat, +v: Nat, +r: Nat, h: T.Le(o, Nat.add(x, Nat.add(Nat.mul(c, v), r)))) -> T.Le(o, Nat.add(x, Nat.add(v, Nat.add(Nat.mul(A.pred(c), v), r)))):
  match c:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{0n}, T.V{3n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.V{3n}}}}], [o, x, v, r], (h, Unit{}), {==})
    case 1n++i:
      +iv = Nat.mul(i, v)
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}}], [o, x, v, iv, r], (h, Unit{}), {==})

def near_lead(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), +r: Nat, +c: Nat, +x: U32, +inx: P.In(x), h: Near1(o, v, r, c, x)) -> Near1(o, v, r, A.pred(c), M.lead(x, s, M.one())):
  D.lead_near(o, g, x, s, v, 12n, Nat.add(Nat.mul(A.pred(c), v), r), speed(s, o, g, v, r1, r2, r4, gear), inx, less(c, T.val(o), T.val(x), v, r, h))

def near_follow(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), +r: Nat, +fa: Nat, +c: Nat, +x: U32, +p: U32, +inx: P.In(x), +inp: P.In(p), h: Near1(o, v, r, c, x), +ahead: D.Near(o, p, fa), +d: T.Le(Nat.add(fa, Nat.mul(12n, v)), Nat.add(Nat.mul(A.pred(c), v), r))) ->
    Near1(o, v, r, A.pred(c), M.follow(x, p, s, M.one())):
  D.follow_near(o, g, x, p, s, v, 12n, fa, Nat.add(Nat.mul(A.pred(c), v), r), speed(s, o, g, v, r1, r2, r4, gear), inx, inp, less(c, T.val(o), T.val(x), v, r, h), ahead, d)

def behind(+n: Nat, +v: Nat, +a: Nat, +b: Nat, +h: T.Le(Nat.add(a, Nat.mul(12n, v)), b)) -> T.Le(Nat.add(Nat.add(n, a), Nat.mul(12n, v)), Nat.add(n, b)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{12n, T.V{2n}}}, T.Plus{T.V{0n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{1n}, T.Times{12n, T.V{2n}}}, T.V{3n}}], [n, a, v, b], (h, Unit{}), {==})

# The one ahead has had its step.
def tail_follow(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), +c: Nat, +x: U32, +p: U32, +ahead: Mid(o, v, r2, A.pred(c), p), +h: Mid(o, v, r1, c, x)) -> Mid(o, v, r1, A.pred(c), M.follow(x, p, s, M.one())):
  (P.in_follow(x, p, s), near_follow(s, o, g, v, r1, r2, r4, gear, r1, Nat.add(Nat.mul(A.pred(c), v), r2), c, x, p, mid_in(o, v, r1, c, x, h), mid_in(o, v, r2, A.pred(c), p, ahead), mid_near(o, v, r1, c, x, h), mid_near(o, v, r2, A.pred(c), p, ahead),
      behind(Nat.mul(A.pred(c), v), v, r2, r1, fit12(T.val(o), T.val(g), v, r1, r2, r4, fits(s, o, g, v, r1, r2, r4, gear)))))

def mid_lead(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), +r: Nat, +c: Nat, +x: U32, +h: Mid(o, v, r, c, x)) -> Mid(o, v, r, A.pred(c), M.lead(x, s, M.one())):
  (P.in_lead(x, s), near_lead(s, o, g, v, r1, r2, r4, gear, r, c, x, mid_in(o, v, r, c, x, h), mid_near(o, v, r, c, x, h)))

def over_soon(+o: Nat, +x: Nat, +v: Nat, +r4: Nat, +h: T.Le(o, Nat.add(x, Nat.add(0n, r4))), +le: T.Le(r4, v)) -> T.Le(o, Nat.add(x, Nat.add(v, 0n))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.V{3n}}}}, T.Claim{T.V{3n}, T.V{2n}}], [o, x, v, r4], (h, (le, Unit{})), {==})

# The lead of three gets out before the last is seven visits from where the belt opens.
def head_stays(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), c: Nat, +x: U32, +off: {U32.is_le(M.one(), M.lead(x, s, M.one())) == False{} : Bool}, h: Head(o, v, r4, c, x)) -> Head(o, v, r4, A.pred(c), M.lead(x, s, M.one())):
  match c:
    case 0n:
      Empty.absurd(Head(o, v, r4, 0n, M.lead(x, s, M.one())), M.clash(h))
    case 1n:
      Empty.absurd(Head(o, v, r4, 0n, M.lead(x, s, M.one())), M.clash(h))
    case 2n:
      Empty.absurd(Head(o, v, r4, 1n, M.lead(x, s, M.one())), M.clash(h))
    case 3n:
      Empty.absurd(Head(o, v, r4, 2n, M.lead(x, s, M.one())), M.clash(h))
    case 4n:
      Empty.absurd(Head(o, v, r4, 3n, M.lead(x, s, M.one())), M.clash(h))
    case 5n:
      Empty.absurd(Head(o, v, r4, 4n, M.lead(x, s, M.one())), M.clash(h))
    case 6n:
      Empty.absurd(Head(o, v, r4, 5n, M.lead(x, s, M.one())), M.clash(h))
    case 7n:
      (inx, near) = h
      Empty.absurd(Head(o, v, r4, 6n, M.lead(x, s, M.one())), D.at_end(o, M.lead(x, s, M.one()), D.speed_one(o, g, s, v, 12n, speed(s, o, g, v, r1, r2, r4, gear)),
        D.lead_near(o, g, x, s, v, 12n, 0n, speed(s, o, g, v, r1, r2, r4, gear), inx, over_soon(T.val(o), T.val(x), v, r4, near, fit4(T.val(o), T.val(g), v, r1, r2, r4, fits(s, o, g, v, r1, r2, r4, gear)))), off))
    case 8n++i:
      mid_lead(s, o, g, v, r1, r2, r4, gear, r4, 1n+i, x, h)

def seven(+iv: Nat, +v: Nat, +r2: Nat, +r4: Nat, +h: T.Le(Nat.add(r4, Nat.mul(5n, v)), r2)) -> T.Le(Nat.add(Nat.add(iv, r4), Nat.mul(12n, v)), Nat.add(Nat.add(v, Nat.add(v, Nat.add(v, Nat.add(v, Nat.add(v, Nat.add(v, Nat.add(v, iv))))))), r2)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{12n, T.V{2n}}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{0n}}}}}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{1n}, T.Times{5n, T.V{2n}}}, T.V{3n}}], [iv, r4, v, r2], (h, Unit{}), {==})

# The second of three, behind a lead that stays.
def mid_follow(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), c: Nat, +x: U32, +p: U32, ahead: Head(o, v, r4, A.pred(c), p), +h: Mid(o, v, r2, c, x)) -> Mid(o, v, r2, A.pred(c), M.follow(x, p, s, M.one())):
  match c:
    case 0n:
      Empty.absurd(Mid(o, v, r2, 0n, M.follow(x, p, s, M.one())), M.clash(ahead))
    case 1n:
      Empty.absurd(Mid(o, v, r2, 0n, M.follow(x, p, s, M.one())), M.clash(ahead))
    case 2n:
      Empty.absurd(Mid(o, v, r2, 1n, M.follow(x, p, s, M.one())), M.clash(ahead))
    case 3n:
      Empty.absurd(Mid(o, v, r2, 2n, M.follow(x, p, s, M.one())), M.clash(ahead))
    case 4n:
      Empty.absurd(Mid(o, v, r2, 3n, M.follow(x, p, s, M.one())), M.clash(ahead))
    case 5n:
      Empty.absurd(Mid(o, v, r2, 4n, M.follow(x, p, s, M.one())), M.clash(ahead))
    case 6n:
      Empty.absurd(Mid(o, v, r2, 5n, M.follow(x, p, s, M.one())), M.clash(ahead))
    case 7n:
      Empty.absurd(Mid(o, v, r2, 6n, M.follow(x, p, s, M.one())), M.clash(ahead))
    case 8n++i:
      (inp, near) = ahead
      (P.in_follow(x, p, s), near_follow(s, o, g, v, r1, r2, r4, gear, r2, Nat.add(Nat.mul(i, v), r4), 8n+i, x, p, mid_in(o, v, r2, 8n+i, x, h), inp, mid_near(o, v, r2, 8n+i, x, h), near,
        seven(Nat.mul(i, v), v, r2, r4, fit42(T.val(o), T.val(g), v, r1, r2, r4, fits(s, o, g, v, r1, r2, r4, gear)))))

# ---- Whether it is open ----

def far_enough(+o: Nat, +g: Nat, +x: Nat, +r: Nat, +h: T.Le(o, Nat.add(x, Nat.add(0n, r))), +f: T.Le(Nat.add(g, r), o)) -> T.Le(g, x):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}], [g, x, o, r], (h, (f, Unit{})), {==})

def past_gap(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), +r: Nat, +x: U32, +f: T.Le(Nat.add(T.val(g), r), T.val(o)), +h: Near1(o, v, r, 0n, x)) -> T.Below(M.gap(), x):
  %Equal.sym(U32, M.gap(), g, D.speed_apart(o, g, s, v, 12n, speed(s, o, g, v, r1, r2, r4, gear))) : T.Below(_, x)
  T.val_le(g, x, far_enough(T.val(o), T.val(g), T.val(x), r, h, f))

def open_tail(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), c: Nat, +x: U32, h: Mid(o, v, r1, c, x)) -> Open(c, x):
  match c:
    case 0n:
      (inx, near) = h
      past_gap(s, o, g, v, r1, r2, r4, gear, r1, x, fit_gap(T.val(o), T.val(g), v, r1, r2, r4, fits(s, o, g, v, r1, r2, r4, gear)), near)
    case 1n+i:
      Unit{}

# Behind y, which is past the gap when x is.
def open_behind(c: Nat, +y: U32, +x: U32, hy: {c == 0n : Nat} -> T.Below(M.gap(), y), h: Open(c, x)) -> Open(c, M.lower(y, x)):
  match c:
    case 0n:
      T.pick_le(U32.is_lt(x, y), M.gap(), x, y, h, hy({==}))
    case 1n+i:
      Unit{}

def gap_mid(+o: Nat, +g: Nat, +v: Nat, +r1: Nat, +r2: Nat, +a: T.Le(Nat.add(r2, Nat.mul(12n, v)), r1), +b: T.Le(Nat.add(g, r1), o)) -> T.Le(Nat.add(g, r2), o):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{1n}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}], [g, r2, o, v, r1], (a, (b, Unit{})), {==})

def mid_past(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), c: Nat, +x: U32, h: Mid(o, v, r2, c, x), +z: {c == 0n : Nat}) -> T.Below(M.gap(), x):
  match c:
    case 0n:
      (inx, near) = h
      past_gap(s, o, g, v, r1, r2, r4, gear, r2, x, gap_mid(T.val(o), T.val(g), v, r1, r2, fit12(T.val(o), T.val(g), v, r1, r2, r4, fits(s, o, g, v, r1, r2, r4, gear)), fit_gap(T.val(o), T.val(g), v, r1, r2, r4, fits(s, o, g, v, r1, r2, r4, gear))), near)
    case 1n+i:
      Empty.absurd(T.Below(M.gap(), x), A.true_false(Equal.cong(Nat, Bool, w => Bool.not(Nat.is_eq(w, 0n)), 1n+i, 0n, z)))

def no_head(c: Nat, +o: U32, +v: Nat, +r4: Nat, +x: U32, h: Head(o, v, r4, c, x), +z: {c == 0n : Nat}) -> T.Below(M.gap(), x):
  match c:
    case 0n:
      Empty.absurd(T.Below(M.gap(), x), M.clash(h))
    case 1n+i:
      Empty.absurd(T.Below(M.gap(), x), A.true_false(Equal.cong(Nat, Bool, w => Bool.not(Nat.is_eq(w, 0n)), 1n+i, 0n, z)))

# ---- One more item ----

def more(u: P.Ride) -> P.Ride:
  match u:
    case P.R0{}:
      P.R1{0}
    case P.R1{p}:
      P.R2{p, 0}
    case P.R2{p, q}:
      P.R3{p, q, 0}
    case P.R3{p, q, z}:
      P.R3{p, q, z}

def full(u: P.Ride) -> Bool:
  match u:
    case P.R0{}:
      False{}
    case P.R1{p}:
      False{}
    case P.R2{p, q}:
      False{}
    case P.R3{p, q, z}:
      True{}

def new_near(+o: Nat, +v: Nat, +r1: Nat, +z: Nat, +c: Nat, +h: T.Le(o, Nat.add(Nat.mul(12n, v), r1))) -> T.Le(o, Nat.add(z, Nat.add(Nat.mul(12n+c, v), r1))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{3n}}}}}}}}}}}}}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{2n}}, T.V{4n}}}], [o, z, v, Nat.mul(c, v), r1], (h, Unit{}), {==})

def up_mid(+o: Nat, +x: Nat, +v: Nat, +r1: Nat, +r2: Nat, +c: Nat, +h: T.Le(o, Nat.add(x, Nat.add(Nat.mul(c, v), r1))), +f: T.Le(r1, Nat.add(Nat.mul(12n, v), r2))) -> T.Le(o, Nat.add(x, Nat.add(Nat.mul(12n+c, v), r2))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{3n}}}}}}}}}}}}}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.V{5n}}}}, T.Claim{T.V{5n}, T.Plus{T.Times{12n, T.V{2n}}, T.V{4n}}}], [o, x, v, Nat.mul(c, v), r2, r1], (h, (f, Unit{})), {==})

def up_head(+o: Nat, +x: Nat, +v: Nat, +r2: Nat, +r4: Nat, +c: Nat, +h: T.Le(o, Nat.add(x, Nat.add(Nat.mul(c, v), r2))), +f: T.Le(r2, Nat.add(Nat.mul(5n, v), r4))) -> T.Le(o, Nat.add(x, Nat.add(Nat.mul(5n+c, v), r4))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{3n}}}}}}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.V{5n}}}}, T.Claim{T.V{5n}, T.Plus{T.Times{5n, T.V{2n}}, T.V{4n}}}], [o, x, v, Nat.mul(c, v), r4, r2], (h, (f, Unit{})), {==})

def lane_new(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), +c: Nat) -> Mid(o, v, r1, 12n+c, 0):
  (D.k10(), new_near(T.val(o), v, r1, T.val(0), c, fit_new(T.val(o), T.val(g), v, r1, r2, r4, fits(s, o, g, v, r1, r2, r4, gear))))

def tail_mid(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), +c: Nat, +x: U32, h: Mid(o, v, r1, c, x)) -> Mid(o, v, r2, 12n+c, x):
  (inx, near) = h
  (inx, up_mid(T.val(o), T.val(x), v, r1, r2, c, near, fit21(T.val(o), T.val(g), v, r1, r2, r4, fits(s, o, g, v, r1, r2, r4, gear))))

def mid_head(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), +c: Nat, +x: U32, h: Mid(o, v, r2, c, x)) -> Head(o, v, r4, 12n+c, x):
  (inx, near) = h
  (inx, up_head(T.val(o), T.val(x), v, r2, r4, c, near, fit24(T.val(o), T.val(g), v, r1, r2, r4, fits(s, o, g, v, r1, r2, r4, gear))))

# One more item, 12 visits more.
def lane_more(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +gear: Gear(s, o, g, v, r1, r2, r4), u: P.Ride, +c: Nat, +free: {full(u) == False{} : Bool}, h: Lane(o, v, r1, r2, r4, u, c)) -> Lane(o, v, r1, r2, r4, more(u), 12n+c):
  match u:
    case P.R0{}:
      lane_new(s, o, g, v, r1, r2, r4, gear, c)
    case P.R1{+x}:
      (tail_mid(s, o, g, v, r1, r2, r4, gear, c, x, h), lane_new(s, o, g, v, r1, r2, r4, gear, c))
    case P.R2{+p, +x}:
      (a, b) = h
      (mid_head(s, o, g, v, r1, r2, r4, gear, c, p, a), (tail_mid(s, o, g, v, r1, r2, r4, gear, c, x, b), lane_new(s, o, g, v, r1, r2, r4, gear, c)))
    case P.R3{+a, +p, +x}:
      Empty.absurd(Lane(o, v, r1, r2, r4, P.R3{a, p, x}, 12n+c), A.true_false(free))

# A belt that must be open has room.
def free_open(u: P.Ride, +o: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat, h: Lane(o, v, r1, r2, r4, u, 0n)) -> {full(u) == False{} : Bool}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{x}:
      {==}
    case P.R2{p, x}:
      {==}
    case P.R3{a, p, x}:
      (x1, y) = h
      Empty.absurd({True{} == False{} : Bool}, M.clash(x1))
