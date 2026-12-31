import Base
import ./Arith.bend as A
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Enter.bend as Ent
import ./FiveBehind.bend as Be
import ./FiveCook.bend as Co
import ./FiveKept.bend as Ke
import ./FiveLanes.bend as Fl
import ./FiveMoves.bend as Fm
import ./FiveOpen.bend as Op
import ./FiveShip.bend as Sh
import ./FiveSilicon.bend as Sil
import ./FiveState.bend as F
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The silicon of the print with five smelters: the three invariants of
# FiveSilicon.bend, the belt c of FiveOpen.bend, the belts and the crafts, and
# that every visit of a smelter, a belt or the unloader 6 keeps all of them.
# Written by explore/three/gen/silica5.py.

# ---- For how many visits a belt is shut ----

def over(k: Nat, r: Nat) -> Nat:
  match k r:
    case 0n r:
      r
    case 1n+k 0n:
      0n
    case 1n+k 1n+r:
      over(k, r)

def over_le(k: Nat, r: Nat) -> T.Le(r, Nat.add(k, over(k, r))):
  match k r:
    case 0n +r:
      A.le_refl(r)
    case 1n+k 0n:
      {==}
    case 1n+k 1n+r:
      over_le(k, r)

def over_most(k: Nat, r: Nat, +c: Nat, +h: T.Le(r, Nat.add(k, c))) -> T.Le(over(k, r), c):
  match k r:
    case 0n r:
      h
    case 1n+k 0n:
      A.zero_le(c)
    case 1n+k 1n+r:
      over_most(k, r, c, h)

def over_some(k: Nat, r: Nat, +h: T.Le(1n+k, r)) -> T.Le(1n, over(k, r)):
  match k r:
    case 0n r:
      h
    case 1n+k 0n:
      h
    case 1n+k 1n+r:
      over_some(k, r, h)

def over_one(k: Nat, r: Nat) -> T.Le(over(k, r), A.pred(over(k, 1n+r))):
  match k r:
    case 0n +r:
      A.le_refl(r)
    case 1n 0n:
      {==}
    case 1n 1n++r:
      A.le_refl(r)
    case 2n+k 0n:
      {==}
    case 2n+k 1n+r:
      over_one(1n+k, r)

def pred_or(+a: Nat, b: Nat, +h: T.Le(a, A.pred(b))) -> St.OneOf(T.Le(1n+a, b), {a == 0n : Nat}):
  match b:
    case 0n:
      Inr{A.le_zero(a, h)}
    case 1n+c:
      Inl{h}

def over_up(k: Nat, a: Nat, b: Nat, +h: T.Le(a, b)) -> T.Le(over(k, a), over(k, b)):
  match k a b:
    case 0n a b:
      h
    case 1n+k 0n +b:
      A.zero_le(over(1n+k, b))
    case 1n+k 1n+a 0n:
      Empty.absurd(T.Le(over(k, a), 0n), A.false_true(h))
    case 1n+k 1n+a 1n+b:
      over_up(k, a, b, h)

def over_none(+k: Nat, +a: Nat, +h: T.Le(a, 0n)) -> T.Le(over(k, a), 0n):
  over_most(k, a, 0n, A.le_trans(a, 0n, Nat.add(k, 0n), h, A.zero_le(Nat.add(k, 0n))))

# A visit of the belt: a deadline less.
def over_less(+k: Nat, +a: Nat, b: Nat, +h: T.Le(a, A.pred(b))) -> St.OneOf(T.Le(1n+over(k, a), over(k, b)), {over(k, a) == 0n : Nat}):
  match b:
    case 0n:
      pred_or(over(k, a), over(k, 0n), A.le_trans(over(k, a), 0n, A.pred(over(k, 0n)), over_none(k, a, h), A.zero_le(A.pred(over(k, 0n)))))
    case 1n++c:
      pred_or(over(k, a), over(k, 1n+c), A.le_trans(over(k, a), over(k, c), A.pred(over(k, 1n+c)), over_up(k, a, c, h), over_one(k, c)))

# n more on the belt, from behind and from the side.
def far_go(+n: Nat, +r: Nat, +r0: Nat, x: St.OneOf(T.Le(r, Nat.add(Nat.mul(12n, n), 17n)), T.Le(r, Nat.add(Nat.mul(12n, n), r0)))) -> T.Le(over(17n, r), Nat.add(Nat.mul(15n, n), over(17n, r0))):
  match x:
    case Inl{+h}:
      over_most(17n, r, Nat.add(Nat.mul(15n, n), over(17n, r0)), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.Times{15n, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.K{17n}}}], [r, n, over(17n, r0)], (h, Unit{}), {==}))
    case Inr{+h}:
      over_most(17n, r, Nat.add(Nat.mul(15n, n), over(17n, r0)), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.Times{15n, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.K{17n}, T.V{2n}}}], [r, n, over(17n, r0), r0], (h, (over_le(17n, r0), Unit{})), {==}))

def side_go(+n: Nat, +r: Nat, +r0: Nat, x: St.OneOf(T.Le(r, Nat.add(Nat.mul(12n, n), 3n)), T.Le(r, Nat.add(Nat.mul(12n, n), r0)))) -> T.Le(over(8n, r), Nat.add(Nat.mul(12n, n), over(8n, r0))):
  match x:
    case Inl{+h}:
      over_most(8n, r, Nat.add(Nat.mul(12n, n), over(8n, r0)), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Plus{T.Times{12n, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.K{3n}}}], [r, n, over(8n, r0)], (h, Unit{}), {==}))
    case Inr{+h}:
      over_most(8n, r, Nat.add(Nat.mul(12n, n), over(8n, r0)), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Plus{T.Times{12n, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.K{8n}, T.V{2n}}}], [r, n, over(8n, r0), r0], (h, (over_le(8n, r0), Unit{})), {==}))

def end_go(+r: Nat, +r0: Nat, x: St.OneOf(T.Le(r, 29n), T.Le(r, Nat.add(12n, r0)))) -> St.OneOf(T.Le(over(8n, r), 24n), T.Le(over(8n, r), 12n+over(8n, r0))):
  match x:
    case Inl{+h}:
      Inl{over_most(8n, r, 24n, A.le_trans(r, 29n, 32n, h, {==}))}
    case Inr{+h}:
      Inr{over_most(8n, r, 12n+over(8n, r0), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{2n}}}, T.Claim{T.V{2n}, T.Plus{T.K{8n}, T.V{1n}}}], [r, over(8n, r0), r0], (h, (over_le(8n, r0), Unit{})), {==}))}

def zero_or(n: Nat) -> St.OneOf({n == 0n : Nat}, T.Le(1n, n)):
  match n:
    case 0n:
      Inl{{==}}
    case 1n+m:
      Inr{A.zero_le(m)}

def far_a(n: Nat, +q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, +h: Fl.Filled(q, Fm.A{}, n, s0, s, woke)) -> T.Le(over(17n, Dr.rear(F.s_due(s))), Nat.add(Nat.mul(15n, n), over(17n, Dr.rear(F.s_due(s0))))):
  match n:
    case 0n:
      %M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, h) : T.Le(over(17n, Dr.rear(F.s_due(s))), over(17n, Dr.rear(F.s_due(_))))
      A.le_refl(over(17n, Dr.rear(F.s_due(s))))
    case 1n++m:
      far_go(1n+m, Dr.rear(F.s_due(s)), Dr.rear(F.s_due(s0)), Fl.more_rear(q, Fm.A{}, 1n+m, s0, s, woke, h))

def far_h(n: Nat, +q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, +h: Fl.Filled(q, Fm.H{}, n, s0, s, woke)) -> T.Le(over(17n, Dr.rear(F.s_due(s))), Nat.add(Nat.mul(15n, n), over(17n, Dr.rear(F.s_due(s0))))):
  match n:
    case 0n:
      %M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, h) : T.Le(over(17n, Dr.rear(F.s_due(s))), over(17n, Dr.rear(F.s_due(_))))
      A.le_refl(over(17n, Dr.rear(F.s_due(s))))
    case 1n++m:
      far_go(1n+m, Dr.rear(F.s_due(s)), Dr.rear(F.s_due(s0)), Fl.more_rear(q, Fm.H{}, 1n+m, s0, s, woke, h))

def far_l(n: Nat, +q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, +h: Fl.Filled(q, Fm.L{}, n, s0, s, woke)) -> T.Le(over(17n, Dr.rear(F.s_due(s))), Nat.add(Nat.mul(15n, n), over(17n, Dr.rear(F.s_due(s0))))):
  match n:
    case 0n:
      %M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, h) : T.Le(over(17n, Dr.rear(F.s_due(s))), over(17n, Dr.rear(F.s_due(_))))
      A.le_refl(over(17n, Dr.rear(F.s_due(s))))
    case 1n++m:
      far_go(1n+m, Dr.rear(F.s_due(s)), Dr.rear(F.s_due(s0)), Fl.more_rear(q, Fm.L{}, 1n+m, s0, s, woke, h))

def side_e(n: Nat, +q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, +h: Fl.Filled(q, Fm.E{}, n, s0, s, woke)) -> T.Le(over(8n, Dr.rear(F.s_due(s))), Nat.add(Nat.mul(12n, n), over(8n, Dr.rear(F.s_due(s0))))):
  match n:
    case 0n:
      %M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, h) : T.Le(over(8n, Dr.rear(F.s_due(s))), over(8n, Dr.rear(F.s_due(_))))
      A.le_refl(over(8n, Dr.rear(F.s_due(s))))
    case 1n++m:
      side_go(1n+m, Dr.rear(F.s_due(s)), Dr.rear(F.s_due(s0)), Fl.more_rear(q, Fm.E{}, 1n+m, s0, s, woke, h))

def lane_of(n: Nat, +w: Fm.Src, +q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, +h: Fl.Filled(q, w, n, s0, s, woke), +la: Fl.Lane(q, Fm.src_lane(w), s0)) -> Fl.Lane(q, Fm.src_lane(w), s):
  match n:
    case 0n:
      %Equal.sym(F.Strip, s, s0, M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, h)) : Fl.Lane(q, Fm.src_lane(w), _)
      la
    case 1n+m:
      Fl.more_lane(q, w, 1n+m, s0, s, woke, h)

# What it offers goes out unless its belt is shut.
def sent_far(+w: Fm.Src, +e1: {Fm.src_side(w) == False{} : Bool}, +q: Fl.Gear, +f: Fl.Fit(q), +fire: Bool, +m: Nat, +g: Nat, +s: F.Strip, +la: Fl.Lane(q, Fm.src_lane(w), s), +e2: {Fl.shut_at(Fm.src_lane(w)) == 18n : Nat},
  x: St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(Fm.src_side(w), s))))) -> Sil.Fired(fire, m, g, over(17n, Dr.rear(F.s_due(s)))):
  match x:
    case Inl{h}:
      Inl{h}
    case Inr{Inl{h}}:
      Inr{Inl{h}}
    case Inr{Inr{Inl{h}}}:
      Inr{Inr{Inl{h}}}
    case Inr{Inr{Inr{+h}}}:
      Inr{Inr{Inr{over_some(17n, Dr.rear(F.s_due(s)), (%e2 : T.Le(_, Dr.rear(F.s_due(s)))
        Fl.refuses(w, q, s, f, la, h)))}}}

def sent_side(+q: Fl.Gear, +f: Fl.Fit(q), +fire: Bool, +m: Nat, +g: Nat, +s: F.Strip, +la: Fl.Lane(q, F.Cee{}, s),
  x: St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(True{}, s))))) -> Sil.Fired(fire, m, g, over(8n, Dr.rear(F.s_due(s)))):
  match x:
    case Inl{h}:
      Inl{h}
    case Inr{Inl{h}}:
      Inr{Inl{h}}
    case Inr{Inr{Inl{h}}}:
      Inr{Inr{Inl{h}}}
    case Inr{Inr{Inr{+h}}}:
      Inr{Inr{Inr{over_some(8n, Dr.rear(F.s_due(s)), Fl.refuses(Fm.E{}, q, s, f, la, h))}}}

# ---- The facts ----
# m, l, p: the silicon a smelter holds, the steps left and its progress. s: the belts.
# v: 1 if a smelter was visited in this tick, t: 1 if a belt is still to be visited.

type Sn is Data:
  Sn{ma: Nat, mr: Nat, mh: Nat, ml: Nat, me: Nat, la: Nat, lr: Nat, lh: Nat, ll: Nat, le: Nat, pa: U32, pr: U32, ph: U32, pl: U32, pe: U32, sc: F.Strip, sj: F.Strip, si: F.Strip, va: Nat, vr: Nat, vh: Nat, vl: Nat, ve: Nat, tc: Nat, tj: Nat, ti: Nat}

def Facts(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, n: Sn) -> Data:
  match n:
    case Sn{+ma, +mr, +mh, +ml, +me, +la, +lr, +lh, +ll, +le, +pa, +pr, +ph, +pl, +pe, +sc, +sj, +si, +va, +vr, +vh, +vl, +ve, +tc, +tj, +ti}:
      M.Both(Cr.Craft(t, la, pa), M.Both(Cr.Craft(t, lr, pr), M.Both(Cr.Craft(t, lh, ph), M.Both(Cr.Craft(t, ll, pl), M.Both(Cr.Craft(t, le, pe), M.Both({mr == 0n : Nat}, M.Both(Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, vh, over(17n, Dr.rear(F.s_due(si))), ti)>, M.Both(Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, vh, over(17n, Dr.rear(F.s_due(sj))), tj)>, M.Both(Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, M.Both(Fl.Lane(q, F.Cee{}, sc), M.Both(Fl.Lane(q, F.Jay{}, sj), Fl.Lane(q, F.Eye{}, si))))))))))))

def half_l(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +w: Nat, +shut: Nat, +tl: Nat, +m1: Nat, +g: Nat, +l1: Nat, +shut1: Nat, +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), l), Nat.add(Nat.mul(40n, m), 1n+l1)), +r: T.Le(shut1, Nat.add(Nat.mul(15n, g), shut)), +o: Sil.Fired(fire, m1, g, shut), x: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, 0n, w, shut, tl)>) -> Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m1, n, l1, k, 1n, w, shut1, tl)>:
  (+u, +h) = x
  (Nat.add(Nat.mul(3n, g), u), Sil.half_first(fire, phi, u, m, n, l, k, w, shut, tl, m1, g, l1, shut1, h, e, r, o, zero_or(g)))

def half_h(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +shut: Nat, +tl: Nat, +n1: Nat, +g: Nat, +k1: Nat, +shut1: Nat, +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(n1, g)), k), Nat.add(Nat.mul(40n, n), 1n+k1)), +r: T.Le(shut1, Nat.add(Nat.mul(15n, g), shut)), +o: Sil.Fired(fire, n1, g, shut), x: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, v, 0n, shut, tl)>) -> Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n1, l, k1, v, 1n, shut1, tl)>:
  (+u, +h) = x
  (Nat.add(Nat.mul(3n, g), u), Sil.half_second(fire, phi, u, n, m, k, l, v, shut, tl, n1, g, k1, shut1, h, e, r, o, zero_or(g)))

def share_a(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +w: Nat, +shut: Nat, +tl: Nat, +m1: Nat, +g: Nat, +l1: Nat, +shut1: Nat, +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), l), Nat.add(Nat.mul(40n, m), 1n+l1)), +r: T.Le(shut1, Nat.add(Nat.mul(15n, g), shut)), +o: Sil.Fired(fire, m1, g, shut), x: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n, l, k, 0n, w, shut, tl)>) -> Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m1, n, l1, k, 1n, w, shut1, tl)>:
  (+u, +h) = x
  (Nat.add(Nat.mul(3n, g), u), Sil.share_first(fire, phi, u, m, n, l, k, w, shut, tl, m1, g, l1, shut1, h, e, r, o, zero_or(g)))

def share_h(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +shut: Nat, +tl: Nat, +n1: Nat, +g: Nat, +k1: Nat, +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(n1, g)), k), Nat.add(Nat.mul(40n, n), 1n+k1)), x: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n, l, k, v, 0n, shut, tl)>) -> Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n1, l, k1, v, 1n, shut, tl)>:
  (+u, +h) = x
  (u, Sil.share_second(fire, phi, u, m, n, l, k, v, shut, tl, n1, g, k1, h, e))

# ---- The smelters ----

def oven_l_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +f: Fl.Fit(q), +m1: Nat, +g: Nat, +l1: Nat, +p1: U32, +s: F.Strip, +woke: Bool, +c1: Cr.Craft(t, l1, p1), +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), ll), Nat.add(Nat.mul(40n, ml), 1n+l1)), +o: St.OneOf({fire == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, si)))), +fi: Fl.Filled(q, Fm.L{}, g, si, s, woke), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, 0n, vh, over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, vh, over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Facts(t, fire, phi, q, Sn{ma, mr, mh, m1, me, la, lr, lh, l1, le, pa, pr, ph, p1, pe, sc, sj, s, va, vr, vh, 1n, ve, tc, tj, ti}):
  (ca, (cr, (ch, (c1, (ce, (zr, (half_l(fire, phi, ml, mh, ll, lh, vh, over(17n, Dr.rear(F.s_due(si))), ti, m1, g, l1, over(17n, Dr.rear(F.s_due(s))), e, far_l(g, q, si, s, woke, fi), sent_far(Fm.L{}, {==}, q, f, fire, m1, g, si, li, {==}, o), half), (share, (edge, (lc, (lj, lane_of(g, Fm.L{}, q, si, s, woke, fi, li))))))))))))

# L is visited. g: what it put on the belt.
law oven_l:
  for +t: M.Timing
  for +fire: Bool
  for +phi: Nat
  for +q: Fl.Gear
  for +ma: Nat
  for +mr: Nat
  for +mh: Nat
  for +ml: Nat
  for +me: Nat
  for +la: Nat
  for +lr: Nat
  for +lh: Nat
  for +ll: Nat
  for +le: Nat
  for +pa: U32
  for +pr: U32
  for +ph: U32
  for +pl: U32
  for +pe: U32
  for +sc: F.Strip
  for +sj: F.Strip
  for +si: F.Strip
  for +va: Nat
  for +vr: Nat
  for +vh: Nat
  for +vl: Nat
  for +ve: Nat
  for +tc: Nat
  for +tj: Nat
  for +ti: Nat
  for +f: Fl.Fit(q)
  for +m1: Nat
  for +g: Nat
  for +l1: Nat
  for +p1: U32
  for +s: F.Strip
  for +woke: Bool
  for +c1: Cr.Craft(t, l1, p1)
  for +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), ll), Nat.add(Nat.mul(40n, ml), 1n+l1))
  for +o: St.OneOf({fire == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, si))))
  for +fi: Fl.Filled(q, Fm.L{}, g, si, s, woke)
  for h: Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, 0n, ve, tc, tj, ti})
  Facts(t, fire, phi, q, Sn{ma, mr, mh, m1, me, la, lr, lh, l1, le, pa, pr, ph, p1, pe, sc, sj, s, va, vr, vh, 1n, ve, tc, tj, ti})

def oven_l(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, m1, g, l1, p1, s, woke, c1, e, o, fi, h):
  (+ca, h1) = h
  (+cr, h2) = h1
  (+ch, h3) = h2
  (+cl, h4) = h3
  (+ce, h5) = h4
  (+zr, h6) = h5
  (+half, h7) = h6
  (+share, h8) = h7
  (+edge, h9) = h8
  (+lc, h10) = h9
  (+lj, h11) = h10
  oven_l_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, m1, g, l1, p1, s, woke, c1, e, o, fi, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

def oven_h_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +f: Fl.Fit(q), +m1: Nat, +g: Nat, +l1: Nat, +p1: U32, +s: F.Strip, +woke: Bool, +c1: Cr.Craft(t, l1, p1), +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), lh), Nat.add(Nat.mul(40n, mh), 1n+l1)), +o: St.OneOf({fire == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, si)))), +fi: Fl.Filled(q, Fm.H{}, g, si, s, woke), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, 0n, over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, 0n, over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Facts(t, fire, phi, q, Sn{ma, mr, m1, ml, me, la, lr, l1, ll, le, pa, pr, p1, pl, pe, sc, sj, s, va, vr, 1n, vl, ve, tc, tj, ti}):
  (ca, (cr, (c1, (cl, (ce, (zr, (half_h(fire, phi, ml, mh, ll, lh, vl, over(17n, Dr.rear(F.s_due(si))), ti, m1, g, l1, over(17n, Dr.rear(F.s_due(s))), e, far_h(g, q, si, s, woke, fi), sent_far(Fm.H{}, {==}, q, f, fire, m1, g, si, li, {==}, o), half), (share_h(fire, phi, ma, mh, la, lh, va, over(17n, Dr.rear(F.s_due(sj))), tj, m1, g, l1, e, share), (edge, (lc, (lj, lane_of(g, Fm.H{}, q, si, s, woke, fi, li))))))))))))

# H is visited.
law oven_h:
  for +t: M.Timing
  for +fire: Bool
  for +phi: Nat
  for +q: Fl.Gear
  for +ma: Nat
  for +mr: Nat
  for +mh: Nat
  for +ml: Nat
  for +me: Nat
  for +la: Nat
  for +lr: Nat
  for +lh: Nat
  for +ll: Nat
  for +le: Nat
  for +pa: U32
  for +pr: U32
  for +ph: U32
  for +pl: U32
  for +pe: U32
  for +sc: F.Strip
  for +sj: F.Strip
  for +si: F.Strip
  for +va: Nat
  for +vr: Nat
  for +vh: Nat
  for +vl: Nat
  for +ve: Nat
  for +tc: Nat
  for +tj: Nat
  for +ti: Nat
  for +f: Fl.Fit(q)
  for +m1: Nat
  for +g: Nat
  for +l1: Nat
  for +p1: U32
  for +s: F.Strip
  for +woke: Bool
  for +c1: Cr.Craft(t, l1, p1)
  for +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), lh), Nat.add(Nat.mul(40n, mh), 1n+l1))
  for +o: St.OneOf({fire == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, si))))
  for +fi: Fl.Filled(q, Fm.H{}, g, si, s, woke)
  for h: Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, 0n, vl, ve, tc, tj, ti})
  Facts(t, fire, phi, q, Sn{ma, mr, m1, ml, me, la, lr, l1, ll, le, pa, pr, p1, pl, pe, sc, sj, s, va, vr, 1n, vl, ve, tc, tj, ti})

def oven_h(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, m1, g, l1, p1, s, woke, c1, e, o, fi, h):
  (+ca, h1) = h
  (+cr, h2) = h1
  (+ch, h3) = h2
  (+cl, h4) = h3
  (+ce, h5) = h4
  (+zr, h6) = h5
  (+half, h7) = h6
  (+share, h8) = h7
  (+edge, h9) = h8
  (+lc, h10) = h9
  (+lj, h11) = h10
  oven_h_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, m1, g, l1, p1, s, woke, c1, e, o, fi, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

def oven_a_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +f: Fl.Fit(q), +m1: Nat, +g: Nat, +l1: Nat, +p1: U32, +s: F.Strip, +woke: Bool, +c1: Cr.Craft(t, l1, p1), +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), la), Nat.add(Nat.mul(40n, ma), 1n+l1)), +o: St.OneOf({fire == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, sj)))), +fi: Fl.Filled(q, Fm.A{}, g, sj, s, woke), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, vh, over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, 0n, vh, over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Facts(t, fire, phi, q, Sn{m1, mr, mh, ml, me, l1, lr, lh, ll, le, p1, pr, ph, pl, pe, sc, s, si, 1n, vr, vh, vl, ve, tc, tj, ti}):
  (c1, (cr, (ch, (cl, (ce, (zr, (half, (share_a(fire, phi, ma, mh, la, lh, vh, over(17n, Dr.rear(F.s_due(sj))), tj, m1, g, l1, over(17n, Dr.rear(F.s_due(s))), e, far_a(g, q, sj, s, woke, fi), sent_far(Fm.A{}, {==}, q, f, fire, m1, g, sj, lj, {==}, o), share), (edge, (lc, (lane_of(g, Fm.A{}, q, sj, s, woke, fi, lj), li)))))))))))

# A is visited.
law oven_a:
  for +t: M.Timing
  for +fire: Bool
  for +phi: Nat
  for +q: Fl.Gear
  for +ma: Nat
  for +mr: Nat
  for +mh: Nat
  for +ml: Nat
  for +me: Nat
  for +la: Nat
  for +lr: Nat
  for +lh: Nat
  for +ll: Nat
  for +le: Nat
  for +pa: U32
  for +pr: U32
  for +ph: U32
  for +pl: U32
  for +pe: U32
  for +sc: F.Strip
  for +sj: F.Strip
  for +si: F.Strip
  for +va: Nat
  for +vr: Nat
  for +vh: Nat
  for +vl: Nat
  for +ve: Nat
  for +tc: Nat
  for +tj: Nat
  for +ti: Nat
  for +f: Fl.Fit(q)
  for +m1: Nat
  for +g: Nat
  for +l1: Nat
  for +p1: U32
  for +s: F.Strip
  for +woke: Bool
  for +c1: Cr.Craft(t, l1, p1)
  for +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), la), Nat.add(Nat.mul(40n, ma), 1n+l1))
  for +o: St.OneOf({fire == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(False{}, sj))))
  for +fi: Fl.Filled(q, Fm.A{}, g, sj, s, woke)
  for h: Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 0n, vr, vh, vl, ve, tc, tj, ti})
  Facts(t, fire, phi, q, Sn{m1, mr, mh, ml, me, l1, lr, lh, ll, le, p1, pr, ph, pl, pe, sc, s, si, 1n, vr, vh, vl, ve, tc, tj, ti})

def oven_a(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, m1, g, l1, p1, s, woke, c1, e, o, fi, h):
  (+ca, h1) = h
  (+cr, h2) = h1
  (+ch, h3) = h2
  (+cl, h4) = h3
  (+ce, h5) = h4
  (+zr, h6) = h5
  (+half, h7) = h6
  (+share, h8) = h7
  (+edge, h9) = h8
  (+lc, h10) = h9
  (+lj, h11) = h10
  oven_a_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, m1, g, l1, p1, s, woke, c1, e, o, fi, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

def with_cee(+q: Fl.Gear, +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +s: F.Strip, +tl: Nat, +c: Op.Cee(q, s, m, l, k, v, w, tl), x: Sigma<&2, &2, Nat, +u => Sil.Edge(fire, phi, u, m, l, k, v, w, over(8n, Dr.rear(F.s_due(s))), tl)>) -> Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, v, w, over(8n, Dr.rear(F.s_due(s))), tl), Op.Cee(q, s, m, l, k, v, w, tl))>:
  (u, h) = x
  (u, (h, c))

def edge_e(+q: Fl.Gear, +f: Fl.Fit(q), +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +w: Nat, +tl: Nat, +m1: Nat, +g: Nat, +l1: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), l), Nat.add(Nat.mul(40n, m), 1n+l1)), +o: Sil.Fired(fire, m1, g, over(8n, Dr.rear(F.s_due(s0)))),
  +fi: Fl.Filled(q, Fm.E{}, g, s0, s, woke), +b: M.Both(T.Le(l, 39n), M.Both(T.Le(k, 39n), M.Both(T.Le(l1, 39n), M.Both(T.Le(w, 1n), T.Le(tl, 1n))))), +la: Fl.Lane(q, F.Cee{}, s0), x: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, 0n, w, over(8n, Dr.rear(F.s_due(s0))), tl), Op.Cee(q, s0, m, l, k, 0n, w, tl))>) -> Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m1, l1, k, 1n, w, over(8n, Dr.rear(F.s_due(s))), tl), Op.Cee(q, s, m1, l1, k, 1n, w, tl))>:
  (+u, +y) = x
  +h = {M.fst(Sil.Edge(fire, phi, u, m, l, k, 0n, w, over(8n, Dr.rear(F.s_due(s0))), tl), Op.Cee(q, s0, m, l, k, 0n, w, tl), y) : Sil.Edge(fire, phi, u, m, l, k, 0n, w, over(8n, Dr.rear(F.s_due(s0))), tl)}
  with_cee(q, fire, phi, m1, l1, k, 1n, w, s, tl, Ke.beside_keeps(g, q, f, s0, s, woke, fire, phi, u, m, l, k, w, over(8n, Dr.rear(F.s_due(s0))), tl, m1, l1, fi, M.snd(Sil.Edge(fire, phi, u, m, l, k, 0n, w, over(8n, Dr.rear(F.s_due(s0))), tl), Op.Cee(q, s0, m, l, k, 0n, w, tl), y), h, e, b, over_le(8n, Dr.rear(F.s_due(s0))), la),
    Sil.edge_first(fire, phi, u, m, l, k, w, over(8n, Dr.rear(F.s_due(s0))), tl, m1, g, l1, over(8n, Dr.rear(F.s_due(s))), h, e, o, side_e(g, q, s0, s, woke, fi)))

def oven_e_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +f: Fl.Fit(q), +m1: Nat, +g: Nat, +l1: Nat, +p1: U32, +s: F.Strip, +woke: Bool, +c1: Cr.Craft(t, l1, p1), +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), le), Nat.add(Nat.mul(40n, me), 1n+l1)), +o: St.OneOf({fire == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(True{}, sc)))), +fi: Fl.Filled(q, Fm.E{}, g, sc, s, woke), +bw: T.Le(vr, 1n), +bt: T.Le(tc, 1n), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, vh, over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, vh, over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, 0n, vr, over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, 0n, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, m1, la, lr, lh, ll, l1, pa, pr, ph, pl, p1, s, sj, si, va, vr, vh, vl, 1n, tc, tj, ti}):
  (ca, (cr, (ch, (cl, (c1, (zr, (half, (share, (edge_e(q, f, fire, phi, me, le, lr, vr, tc, m1, g, l1, sc, s, woke, e, sent_side(q, f, fire, m1, g, sc, lc, o), fi, (Cr.craft_most(t, le, pe, ce), (Cr.craft_most(t, lr, pr, cr), (Cr.craft_most(t, l1, p1, c1), (bw, bt)))), lc, edge), (lane_of(g, Fm.E{}, q, sc, s, woke, fi, lc), (lj, li)))))))))))

# E is visited.
law oven_e:
  for +t: M.Timing
  for +fire: Bool
  for +phi: Nat
  for +q: Fl.Gear
  for +ma: Nat
  for +mr: Nat
  for +mh: Nat
  for +ml: Nat
  for +me: Nat
  for +la: Nat
  for +lr: Nat
  for +lh: Nat
  for +ll: Nat
  for +le: Nat
  for +pa: U32
  for +pr: U32
  for +ph: U32
  for +pl: U32
  for +pe: U32
  for +sc: F.Strip
  for +sj: F.Strip
  for +si: F.Strip
  for +va: Nat
  for +vr: Nat
  for +vh: Nat
  for +vl: Nat
  for +ve: Nat
  for +tc: Nat
  for +tj: Nat
  for +ti: Nat
  for +f: Fl.Fit(q)
  for +m1: Nat
  for +g: Nat
  for +l1: Nat
  for +p1: U32
  for +s: F.Strip
  for +woke: Bool
  for +c1: Cr.Craft(t, l1, p1)
  for +e: T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), le), Nat.add(Nat.mul(40n, me), 1n+l1))
  for +o: St.OneOf({fire == False{} : Bool}, St.OneOf({m1 == 0n : Nat}, St.OneOf(T.Le(1n, g), Fl.Refused(True{}, sc))))
  for +fi: Fl.Filled(q, Fm.E{}, g, sc, s, woke)
  for +bw: T.Le(vr, 1n)
  for +bt: T.Le(tc, 1n)
  for h: Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, 0n, tc, tj, ti})
  Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, m1, la, lr, lh, ll, l1, pa, pr, ph, pl, p1, s, sj, si, va, vr, vh, vl, 1n, tc, tj, ti})

def oven_e(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, m1, g, l1, p1, s, woke, c1, e, o, fi, bw, bt, h):
  (+ca, h1) = h
  (+cr, h2) = h1
  (+ch, h3) = h2
  (+cl, h4) = h3
  (+ce, h5) = h4
  (+zr, h6) = h5
  (+half, h7) = h6
  (+share, h8) = h7
  (+edge, h9) = h8
  (+lc, h10) = h9
  (+lj, h11) = h10
  oven_e_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, m1, g, l1, p1, s, woke, c1, e, o, fi, bw, bt, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

def second_of(+a: Nat, +b: Nat, x: St.OneOf(T.Le(a, 24n), T.Le(a, 12n+b))) -> St.OneOf(M.Both({1n == 0n : Nat}, T.Le(a, b)), St.OneOf(M.Both({1n == 1n : Nat}, T.Le(a, 24n)), M.Both({1n == 1n : Nat}, T.Le(a, 12n+b)))):
  match x:
    case Inl{h}:
      Inr{Inl{({==}, h)}}
    case Inr{h}:
      Inr{Inr{({==}, h)}}

# R: it puts nothing on the belt, or ends a craft and puts one on.
def edge_r_go(g: Nat, +q: Fl.Gear, +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +tl: Nat, +k1: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +fi: Fl.Filled(q, Fm.R{}, g, s0, s, woke), +e: T.Le(Nat.add(Nat.mul(40n, g), k), 1n+k1), +g1: T.Le(g, 1n),
  +b: M.Both(T.Le(l, 39n), M.Both(T.Le(k1, 39n), M.Both(T.Le(v, 1n), T.Le(tl, 1n)))), +u: Nat, +h: Sil.Edge(fire, phi, u, m, l, k, v, 0n, over(8n, Dr.rear(F.s_due(s0))), tl), +c: Op.Cee(q, s0, m, l, k, v, 0n, tl)) -> Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k1, v, 1n, over(8n, Dr.rear(F.s_due(s))), tl), Op.Cee(q, s, m, l, k1, v, 1n, tl))>:
  match g:
    case 0n:
      %Equal.sym(F.Strip, s, s0, M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, fi)) : Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k1, v, 1n, over(8n, Dr.rear(F.s_due(_))), tl), Op.Cee(q, _, m, l, k1, v, 1n, tl))>
      with_cee(q, fire, phi, m, l, k1, v, 1n, s0, tl, Ke.behind_waits(q, s0, m, l, k, v, tl, k1, c, e), Sil.edge_second(fire, phi, u, m, l, k, v, over(8n, Dr.rear(F.s_due(s0))), tl, 0n, k1, over(8n, Dr.rear(F.s_due(s0))), h, e, Inl{({==}, A.le_refl(over(8n, Dr.rear(F.s_due(s0)))))}))
    case 1n:
      with_cee(q, fire, phi, m, l, k1, v, 1n, s, tl, Ke.behind_keeps(q, s0, s, woke, fire, phi, u, m, l, k, v, over(8n, Dr.rear(F.s_due(s0))), tl, k1, fi, c, h, e, b, over_le(8n, Dr.rear(F.s_due(s0)))),
        Sil.edge_second(fire, phi, u, m, l, k, v, over(8n, Dr.rear(F.s_due(s0))), tl, 1n, k1, over(8n, Dr.rear(F.s_due(s))), h, e, second_of(over(8n, Dr.rear(F.s_due(s))), over(8n, Dr.rear(F.s_due(s0))), end_go(Dr.rear(F.s_due(s)), Dr.rear(F.s_due(s0)), Fl.more_rear(q, Fm.R{}, 1n, s0, s, woke, fi)))))
    case 2n+j:
      Empty.absurd(Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k1, v, 1n, over(8n, Dr.rear(F.s_due(s))), tl), Op.Cee(q, s, m, l, k1, v, 1n, tl))>, A.false_true(g1))

def edge_r(+q: Fl.Gear, +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +tl: Nat, +g: Nat, +k1: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +fi: Fl.Filled(q, Fm.R{}, g, s0, s, woke), +e: T.Le(Nat.add(Nat.mul(40n, g), k), 1n+k1), +g1: T.Le(g, 1n),
  +b: M.Both(T.Le(l, 39n), M.Both(T.Le(k1, 39n), M.Both(T.Le(v, 1n), T.Le(tl, 1n)))), x: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, v, 0n, over(8n, Dr.rear(F.s_due(s0))), tl), Op.Cee(q, s0, m, l, k, v, 0n, tl))>) -> Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k1, v, 1n, over(8n, Dr.rear(F.s_due(s))), tl), Op.Cee(q, s, m, l, k1, v, 1n, tl))>:
  (+u, +y) = x
  +h = {M.fst(Sil.Edge(fire, phi, u, m, l, k, v, 0n, over(8n, Dr.rear(F.s_due(s0))), tl), Op.Cee(q, s0, m, l, k, v, 0n, tl), y) : Sil.Edge(fire, phi, u, m, l, k, v, 0n, over(8n, Dr.rear(F.s_due(s0))), tl)}
  edge_r_go(g, q, fire, phi, m, l, k, v, tl, k1, s0, s, woke, fi, e, g1, b, u, h, M.snd(Sil.Edge(fire, phi, u, m, l, k, v, 0n, over(8n, Dr.rear(F.s_due(s0))), tl), Op.Cee(q, s0, m, l, k, v, 0n, tl), y))

def oven_r_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +f: Fl.Fit(q), +g: Nat, +l1: Nat, +p1: U32, +s: F.Strip, +woke: Bool, +c1: Cr.Craft(t, l1, p1), +e: T.Le(Nat.add(Nat.mul(40n, g), lr), 1n+l1), +g1: T.Le(g, 1n), +fi: Fl.Filled(q, Fm.R{}, g, sc, s, woke), +bw: T.Le(ve, 1n), +bt: T.Le(tc, 1n), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, vh, over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, vh, over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, 0n, over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, 0n, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Facts(t, fire, phi, q, Sn{ma, 0n, mh, ml, me, la, l1, lh, ll, le, pa, p1, ph, pl, pe, s, sj, si, va, 1n, vh, vl, ve, tc, tj, ti}):
  (ca, (c1, (ch, (cl, (ce, ({==}, (half, (share, (edge_r(q, fire, phi, me, le, lr, ve, tc, g, l1, sc, s, woke, fi, e, g1, (Cr.craft_most(t, le, pe, ce), (Cr.craft_most(t, l1, p1, c1), (bw, bt))), edge), (lane_of(g, Fm.R{}, q, sc, s, woke, fi, lc), (lj, li)))))))))))

# R is visited: it holds none after it either.
law oven_r:
  for +t: M.Timing
  for +fire: Bool
  for +phi: Nat
  for +q: Fl.Gear
  for +ma: Nat
  for +mr: Nat
  for +mh: Nat
  for +ml: Nat
  for +me: Nat
  for +la: Nat
  for +lr: Nat
  for +lh: Nat
  for +ll: Nat
  for +le: Nat
  for +pa: U32
  for +pr: U32
  for +ph: U32
  for +pl: U32
  for +pe: U32
  for +sc: F.Strip
  for +sj: F.Strip
  for +si: F.Strip
  for +va: Nat
  for +vr: Nat
  for +vh: Nat
  for +vl: Nat
  for +ve: Nat
  for +tc: Nat
  for +tj: Nat
  for +ti: Nat
  for +f: Fl.Fit(q)
  for +g: Nat
  for +l1: Nat
  for +p1: U32
  for +s: F.Strip
  for +woke: Bool
  for +c1: Cr.Craft(t, l1, p1)
  for +e: T.Le(Nat.add(Nat.mul(40n, g), lr), 1n+l1)
  for +g1: T.Le(g, 1n)
  for +fi: Fl.Filled(q, Fm.R{}, g, sc, s, woke)
  for +bw: T.Le(ve, 1n)
  for +bt: T.Le(tc, 1n)
  for h: Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, 0n, vh, vl, ve, tc, tj, ti})
  Facts(t, fire, phi, q, Sn{ma, 0n, mh, ml, me, la, l1, lh, ll, le, pa, p1, ph, pl, pe, s, sj, si, va, 1n, vh, vl, ve, tc, tj, ti})

def oven_r(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, g, l1, p1, s, woke, c1, e, g1, fi, bw, bt, h):
  (+ca, h1) = h
  (+cr, h2) = h1
  (+ch, h3) = h2
  (+cl, h4) = h3
  (+ce, h5) = h4
  (+zr, h6) = h5
  (+half, h7) = h6
  (+share, h8) = h7
  (+edge, h9) = h8
  (+lc, h10) = h9
  (+lj, h11) = h10
  oven_r_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, g, l1, p1, s, woke, c1, e, g1, fi, bw, bt, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

# ---- The belts ----

def half_roll(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, +shut1: Nat, +t1: T.Le(tl, 1n), +r: St.OneOf(T.Le(1n+shut1, shut), {shut1 == 0n : Nat}), x: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, v, w, shut, tl)>) -> Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, v, w, shut1, 0n)>:
  (+u, +h) = x
  (u, Sil.half_belt(fire, phi, u, m, n, l, k, v, w, shut, tl, shut1, 0n, h, r, t1))

def share_roll(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, +shut1: Nat, +t1: T.Le(tl, 1n), +r: St.OneOf(T.Le(1n+shut1, shut), {shut1 == 0n : Nat}), x: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n, l, k, v, w, shut, tl)>) -> Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n, l, k, v, w, shut1, 0n)>:
  (+u, +h) = x
  (u, Sil.share_belt(fire, phi, u, m, n, l, k, v, w, shut, tl, shut1, 0n, h, r, t1))

def edge_roll(+q: Fl.Gear, +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +s0: F.Strip, +tl: Nat, +s: F.Strip, +t1: T.Le(tl, 1n), +r: St.OneOf(T.Le(1n+over(8n, Dr.rear(F.s_due(s))), over(8n, Dr.rear(F.s_due(s0)))), {over(8n, Dr.rear(F.s_due(s))) == 0n : Nat}), +f: Fl.Fit(q), +ro: Op.Room(q), +hr: Sh.Here, +is0: {Sh.strip(Sh.w_of(hr), Sh.z_of(hr)) == s0 : F.Strip}, +la0: Fl.Lane(q, F.Cee{}, s0), +sd: Nat, +mo: Sh.Moves(q, hr, s0, s, sd),
  x: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, v, w, over(8n, Dr.rear(F.s_due(s0))), tl), Op.Cee(q, s0, m, l, k, v, w, tl))>) -> Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, v, w, over(8n, Dr.rear(F.s_due(s))), 0n), Op.Cee(q, s, m, l, k, v, w, 0n))>:
  (+u, +y) = x
  +h = {M.fst(Sil.Edge(fire, phi, u, m, l, k, v, w, over(8n, Dr.rear(F.s_due(s0))), tl), Op.Cee(q, s0, m, l, k, v, w, tl), y) : Sil.Edge(fire, phi, u, m, l, k, v, w, over(8n, Dr.rear(F.s_due(s0))), tl)}
  +c = {M.snd(Sil.Edge(fire, phi, u, m, l, k, v, w, over(8n, Dr.rear(F.s_due(s0))), tl), Op.Cee(q, s0, m, l, k, v, w, tl), y) : Op.Cee(q, s0, m, l, k, v, w, tl)}
  (u, (Sil.edge_belt(fire, phi, u, m, l, k, v, w, over(8n, Dr.rear(F.s_due(s0))), tl, over(8n, Dr.rear(F.s_due(s))), 0n, h, r, t1), Ke.belt_keeps(q, f, ro, hr, s0, s, is0, la0, sd, m, l, k, v, w, tl, t1, mo, c)))

def nap_kept(+a: Nat, +b: Nat, +sd: Nat, +nap: Nat, +full: Nat, x: St.OneOf(M.Both({b == 0n : Nat}, {nap == full : Nat}), M.Both(T.Le(1n, b), {nap == 0n : Nat})), +e: {Nat.add(sd, a) == b : Nat}) -> St.OneOf({a == 0n : Nat}, {nap == 0n : Nat}):
  match x:
    case Inr{(h, z)}:
      Inr{z}
    case Inl{(+z, h)}:
      Inl{A.le_zero(a, A.le_trans(a, Nat.add(sd, a), 0n, A.le_add_l(sd, a), A.le_of_eq(Nat.add(sd, a), 0n, Equal.trans(Nat, Nat.add(sd, a), b, 0n, e, z))))}

# What a visit leaves on a belt has its facts again.
def ship_lane(+n: F.Lane, +q: Fl.Gear, +hr: Sh.Here, +s0: F.Strip, +s: F.Strip, +sd: Nat, +sk: Nat, +sm: {Nat.add(sk, Dr.many(F.s_due(s))) == Dr.many(F.s_due(s0)) : Nat}, mo: Sh.Moves(q, hr, s0, s, sd)) -> Fl.Lane(q, n, s):
  (row, (low, (+tall, (many, (fa, (load, nap)))))) = mo
  (row, (A.le_trans(Dr.rear(F.s_due(s)), Dr.roof(Dr.many(F.s_due(s)), 28n, 12n), 1n+Dr.roof(Dr.many(F.s_due(s)), 28n, 12n), tall, A.le_succ(Dr.roof(Dr.many(F.s_due(s)), 28n, 12n))),
    (nap_kept(Dr.many(F.s_due(s)), Dr.many(F.s_due(s0)), sk, F.s_nap(s), M.doze(Nat.is_lt(F.s_nap(s0), 60n), F.s_nap(s0)), nap, sm), Inl{low})))

def belt_i_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +s: F.Strip, +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(si)))), +la1: Fl.Lane(q, F.Eye{}, s), +t1: T.Le(ti, 1n), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, vh, over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, vh, over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, va, vr, vh, vl, ve, tc, tj, 0n}):
  (ca, (cr, (ch, (cl, (ce, (zr, (half_roll(fire, phi, ml, mh, ll, lh, vl, vh, over(17n, Dr.rear(F.s_due(si))), ti, over(17n, Dr.rear(F.s_due(s))), t1, over_less(17n, Dr.rear(F.s_due(s)), Dr.rear(F.s_due(si)), fa), half), (share, (edge, (lc, (lj, la1)))))))))))

# The belt i is visited.
law belt_i:
  for +t: M.Timing
  for +fire: Bool
  for +phi: Nat
  for +q: Fl.Gear
  for +ma: Nat
  for +mr: Nat
  for +mh: Nat
  for +ml: Nat
  for +me: Nat
  for +la: Nat
  for +lr: Nat
  for +lh: Nat
  for +ll: Nat
  for +le: Nat
  for +pa: U32
  for +pr: U32
  for +ph: U32
  for +pl: U32
  for +pe: U32
  for +sc: F.Strip
  for +sj: F.Strip
  for +si: F.Strip
  for +va: Nat
  for +vr: Nat
  for +vh: Nat
  for +vl: Nat
  for +ve: Nat
  for +tc: Nat
  for +tj: Nat
  for +ti: Nat
  for +s: F.Strip
  for +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(si))))
  for +la1: Fl.Lane(q, F.Eye{}, s)
  for +t1: T.Le(ti, 1n)
  for h: Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti})
  Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, va, vr, vh, vl, ve, tc, tj, 0n})

def belt_i(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, s, fa, la1, t1, h):
  (+ca, h1) = h
  (+cr, h2) = h1
  (+ch, h3) = h2
  (+cl, h4) = h3
  (+ce, h5) = h4
  (+zr, h6) = h5
  (+half, h7) = h6
  (+share, h8) = h7
  (+edge, h9) = h8
  (+lc, h10) = h9
  (+lj, h11) = h10
  belt_i_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, s, fa, la1, t1, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

def belt_j_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +s: F.Strip, +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(sj)))), +la1: Fl.Lane(q, F.Jay{}, s), +t1: T.Le(tj, 1n), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, vh, over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, vh, over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, va, vr, vh, vl, ve, tc, 0n, ti}):
  (ca, (cr, (ch, (cl, (ce, (zr, (half, (share_roll(fire, phi, ma, mh, la, lh, va, vh, over(17n, Dr.rear(F.s_due(sj))), tj, over(17n, Dr.rear(F.s_due(s))), t1, over_less(17n, Dr.rear(F.s_due(s)), Dr.rear(F.s_due(sj)), fa), share), (edge, (lc, (la1, li)))))))))))

# The belt j is visited.
law belt_j:
  for +t: M.Timing
  for +fire: Bool
  for +phi: Nat
  for +q: Fl.Gear
  for +ma: Nat
  for +mr: Nat
  for +mh: Nat
  for +ml: Nat
  for +me: Nat
  for +la: Nat
  for +lr: Nat
  for +lh: Nat
  for +ll: Nat
  for +le: Nat
  for +pa: U32
  for +pr: U32
  for +ph: U32
  for +pl: U32
  for +pe: U32
  for +sc: F.Strip
  for +sj: F.Strip
  for +si: F.Strip
  for +va: Nat
  for +vr: Nat
  for +vh: Nat
  for +vl: Nat
  for +ve: Nat
  for +tc: Nat
  for +tj: Nat
  for +ti: Nat
  for +s: F.Strip
  for +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(sj))))
  for +la1: Fl.Lane(q, F.Jay{}, s)
  for +t1: T.Le(tj, 1n)
  for h: Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti})
  Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, va, vr, vh, vl, ve, tc, 0n, ti})

def belt_j(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, s, fa, la1, t1, h):
  (+ca, h1) = h
  (+cr, h2) = h1
  (+ch, h3) = h2
  (+cl, h4) = h3
  (+ce, h5) = h4
  (+zr, h6) = h5
  (+half, h7) = h6
  (+share, h8) = h7
  (+edge, h9) = h8
  (+lc, h10) = h9
  (+lj, h11) = h10
  belt_j_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, s, fa, la1, t1, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

def belt_c_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +f: Fl.Fit(q), +ro: Op.Room(q), +hr: Sh.Here, +s: F.Strip, +sd: Nat, +is0: {Sh.strip(Sh.w_of(hr), Sh.z_of(hr)) == sc : F.Strip}, +mo: Sh.Moves(q, hr, sc, s, sd), +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(sc)))), +la1: Fl.Lane(q, F.Cee{}, s), +t1: T.Le(tc, 1n), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, vh, over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, vh, over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, va, vr, vh, vl, ve, 0n, tj, ti}):
  (ca, (cr, (ch, (cl, (ce, (zr, (half, (share, (edge_roll(q, fire, phi, me, le, lr, ve, vr, sc, tc, s, t1, over_less(8n, Dr.rear(F.s_due(s)), Dr.rear(F.s_due(sc)), fa), f, ro, hr, is0, lc, sd, mo, edge), (la1, (lj, li)))))))))))

# The belt c is visited.
law belt_c:
  for +t: M.Timing
  for +fire: Bool
  for +phi: Nat
  for +q: Fl.Gear
  for +ma: Nat
  for +mr: Nat
  for +mh: Nat
  for +ml: Nat
  for +me: Nat
  for +la: Nat
  for +lr: Nat
  for +lh: Nat
  for +ll: Nat
  for +le: Nat
  for +pa: U32
  for +pr: U32
  for +ph: U32
  for +pl: U32
  for +pe: U32
  for +sc: F.Strip
  for +sj: F.Strip
  for +si: F.Strip
  for +va: Nat
  for +vr: Nat
  for +vh: Nat
  for +vl: Nat
  for +ve: Nat
  for +tc: Nat
  for +tj: Nat
  for +ti: Nat
  for +f: Fl.Fit(q)
  for +ro: Op.Room(q)
  for +hr: Sh.Here
  for +s: F.Strip
  for +sd: Nat
  for +is0: {Sh.strip(Sh.w_of(hr), Sh.z_of(hr)) == sc : F.Strip}
  for +mo: Sh.Moves(q, hr, sc, s, sd)
  for +fa: T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(sc))))
  for +la1: Fl.Lane(q, F.Cee{}, s)
  for +t1: T.Le(tc, 1n)
  for h: Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti})
  Facts(t, fire, phi, q, Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, va, vr, vh, vl, ve, 0n, tj, ti})

def belt_c(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, ro, hr, s, sd, is0, mo, fa, la1, t1, h):
  (+ca, h1) = h
  (+cr, h2) = h1
  (+ch, h3) = h2
  (+cl, h4) = h3
  (+ce, h5) = h4
  (+zr, h6) = h5
  (+half, h7) = h6
  (+share, h8) = h7
  (+edge, h9) = h8
  (+lc, h10) = h9
  (+lj, h11) = h10
  belt_c_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, ro, hr, s, sd, is0, mo, fa, la1, t1, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

# ---- A belt is put on the list ----

def half_up(+fire: Bool, +phi: Nat, +u: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), h: Sil.Half(fire, phi, u, m, n, l, k, v, w, shut, tl)) -> Sil.Half(fire, phi, u, m, n, l, k, v, w, shut, tl1):
  (+p, r) = h
  (A.le_trans(shut, Nat.add(Nat.mul(5n, u), Nat.add(phi, tl)), Nat.add(Nat.mul(5n, u), Nat.add(phi, tl1)), p, A.add_le_add_l(Nat.mul(5n, u), Nat.add(phi, tl), Nat.add(phi, tl1), A.add_le_add_l(phi, tl, tl1, c))), r)

def share_up(+fire: Bool, +phi: Nat, +u: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), h: Sil.Share(fire, phi, u, m, n, l, k, v, w, shut, tl)) -> Sil.Share(fire, phi, u, m, n, l, k, v, w, shut, tl1):
  (+p, r) = h
  (A.le_trans(shut, Nat.add(Nat.mul(5n, u), Nat.add(phi, tl)), Nat.add(Nat.mul(5n, u), Nat.add(phi, tl1)), p, A.add_le_add_l(Nat.mul(5n, u), Nat.add(phi, tl), Nat.add(phi, tl1), A.add_le_add_l(phi, tl, tl1, c))), r)

def edge_up(+fire: Bool, +phi: Nat, +u: Nat, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), h: Sil.Edge(fire, phi, u, m, l, k, v, w, shut, tl)) -> Sil.Edge(fire, phi, u, m, l, k, v, w, shut, tl1):
  (+p, r) = h
  (A.le_trans(shut, Nat.add(Nat.mul(5n, u), Nat.add(phi, tl)), Nat.add(Nat.mul(5n, u), Nat.add(phi, tl1)), p, A.add_le_add_l(Nat.mul(5n, u), Nat.add(phi, tl), Nat.add(phi, tl1), A.add_le_add_l(phi, tl, tl1, c))), r)

def back_up(+r: Nat, +k: Nat, +w: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), x: Be.Back(r, k, w, tl)) -> Be.Back(r, k, w, tl1):
  match x:
    case Inl{h}:
      Inl{h}
    case Inr{+h}:
      Inr{A.le_trans(1n+r, Nat.add(17n, Nat.add(Nat.add(k, w), tl)), Nat.add(17n, Nat.add(Nat.add(k, w), tl1)), h, A.add_le_add_l(17n, Nat.add(Nat.add(k, w), tl), Nat.add(Nat.add(k, w), tl1), A.add_le_add_l(Nat.add(k, w), tl, tl1, c)))}

def more_up(+a: Nat, +b: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), +h: T.Le(a, Nat.add(b, tl))) -> T.Le(a, Nat.add(b, tl1)):
  A.le_trans(a, Nat.add(b, tl), Nat.add(b, tl1), h, A.add_le_add_l(b, tl, tl1, c))

def twice_up(+a: Nat, +b: Nat, +d: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), +h: T.Le(a, Nat.add(b, Nat.add(d, tl)))) -> T.Le(a, Nat.add(b, Nat.add(d, tl1))):
  A.le_trans(a, Nat.add(b, Nat.add(d, tl)), Nat.add(b, Nat.add(d, tl1)), h, A.add_le_add_l(b, Nat.add(d, tl), Nat.add(d, tl1), A.add_le_add_l(d, tl, tl1, c)))
