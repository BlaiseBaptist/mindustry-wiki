import Base
import ./Arith.bend as A
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FiveBehind.bend as Be
import ./FiveKept.bend as Ke
import ./FiveLanes.bend as Fl
import ./FiveMoves.bend as Fm
import ./FiveOpen.bend as Op
import ./FiveSilica.bend as Sa
import ./FiveSilicon.bend as Sil
import ./FiveState.bend as F
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The rest of a tick for the silicon of five smelters: the unloader 6 takes
# some from H, a belt is put on the list, the next tick begins; and that no
# smelter is ever full. Written by explore/three/gen/silica5.py.

# ---- A belt is put on the list ----

def late_up(+r: Nat, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), x: Be.Late(r, m, l, k, v, w, tl)) -> Be.Late(r, m, l, k, v, w, tl1):
  match x:
    case Inl{(+a, b)}:
      Inl{(A.le_trans(1n, tl, tl1, a, c), b)}
    case Inr{Inl{(a, y)}}:
      (b, d) = y
      Inr{Inl{(a, (b, Sa.more_up(1n, v, tl, tl1, c, d)))}}
    case Inr{Inr{Inl{(a, b)}}}:
      Inr{Inr{Inl{(Sa.twice_up(Nat.add(r, 12n), 16n, Nat.add(k, w), tl, tl1, c, a), b)}}}
    case Inr{Inr{Inr{(a, y)}}}:
      (b, d) = y
      Inr{Inr{Inr{(Sa.twice_up(Nat.add(r, 12n), 16n, Nat.add(k, w), tl, tl1, c, a), (b, Sa.twice_up(2n, l, v, tl, tl1, c, d)))}}}

def open_up(+q: Fl.Gear, +s: F.Strip, +k: Nat, +w: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), x: St.OneOf(Op.Openly(q, s), Be.Back(Dr.rear(F.s_due(s)), k, w, tl))) -> St.OneOf(Op.Openly(q, s), Be.Back(Dr.rear(F.s_due(s)), k, w, tl1)):
  match x:
    case Inl{h}:
      Inl{h}
    case Inr{h}:
      Inr{Sa.back_up(Dr.rear(F.s_due(s)), k, w, tl, tl1, c, h)}

def low_up(+s: F.Strip, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), x: St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, M.Both(T.Below(M.gap(), F.s_low(s)), Be.Late(Dr.rear(F.s_due(s)), m, l, k, v, w, tl)))) -> St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, M.Both(T.Below(M.gap(), F.s_low(s)), Be.Late(Dr.rear(F.s_due(s)), m, l, k, v, w, tl1))):
  match x:
    case Inl{h}:
      Inl{h}
    case Inr{(a, h)}:
      Inr{(a, late_up(Dr.rear(F.s_due(s)), m, l, k, v, w, tl, tl1, c, h))}

def cee_up(+q: Fl.Gear, +s: F.Strip, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), h: Op.Cee(q, s, m, l, k, v, w, tl)) -> Op.Cee(q, s, m, l, k, v, w, tl1):
  (a, (o, z)) = h
  (a, (open_up(q, s, k, w, tl, tl1, c, o), low_up(s, m, l, k, v, w, tl, tl1, c, z)))

def edge_list(+q: Fl.Gear, +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +s: F.Strip, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), x: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, v, w, Sa.over(8n, Dr.rear(F.s_due(s))), tl), Op.Cee(q, s, m, l, k, v, w, tl))>) -> Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, v, w, Sa.over(8n, Dr.rear(F.s_due(s))), tl1), Op.Cee(q, s, m, l, k, v, w, tl1))>:
  (+u, y) = x
  (h, z) = y
  (u, (Sa.edge_up(fire, phi, u, m, l, k, v, w, Sa.over(8n, Dr.rear(F.s_due(s))), tl, tl1, c, h), cee_up(q, s, m, l, k, v, w, tl, tl1, c, z)))

def half_list(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), x: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, v, w, shut, tl)>) -> Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, v, w, shut, tl1)>:
  (+u, +h) = x
  (u, Sa.half_up(fire, phi, u, m, n, l, k, v, w, shut, tl, tl1, c, h))

def share_list(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, +tl1: Nat, +c: T.Le(tl, tl1), x: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n, l, k, v, w, shut, tl)>) -> Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n, l, k, v, w, shut, tl1)>:
  (+u, +h) = x
  (u, Sa.share_up(fire, phi, u, m, n, l, k, v, w, shut, tl, tl1, c, h))

def list_c_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +t1: Nat, +c: T.Le(tc, t1), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, vh, Sa.over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, vh, Sa.over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, Sa.over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, t1, tj, ti}):
  (ca, (cr, (ch, (cl, (ce, (zr, (half, (share, (edge_list(q, fire, phi, me, le, lr, ve, vr, sc, tc, t1, c, edge), (lc, (lj, li)))))))))))

# The belt c comes on the list.
law list_c:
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
  for +t1: Nat
  for +c: T.Le(tc, t1)
  for h: Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti})
  Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, t1, tj, ti})

def list_c(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, t1, c, h):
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
  list_c_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, t1, c, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

def list_j_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +t1: Nat, +c: T.Le(tj, t1), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, vh, Sa.over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, vh, Sa.over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, Sa.over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, t1, ti}):
  (ca, (cr, (ch, (cl, (ce, (zr, (half, (share_list(fire, phi, ma, mh, la, lh, va, vh, Sa.over(17n, Dr.rear(F.s_due(sj))), tj, t1, c, share), (edge, (lc, (lj, li)))))))))))

# The belt j comes on the list.
law list_j:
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
  for +t1: Nat
  for +c: T.Le(tj, t1)
  for h: Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti})
  Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, t1, ti})

def list_j(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, t1, c, h):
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
  list_j_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, t1, c, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

def list_i_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +t1: Nat, +c: T.Le(ti, t1), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, vh, Sa.over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, vh, Sa.over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, Sa.over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, t1}):
  (ca, (cr, (ch, (cl, (ce, (zr, (half_list(fire, phi, ml, mh, ll, lh, vl, vh, Sa.over(17n, Dr.rear(F.s_due(si))), ti, t1, c, half), (share, (edge, (lc, (lj, li)))))))))))

# The belt i comes on the list.
law list_i:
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
  for +t1: Nat
  for +c: T.Le(ti, t1)
  for h: Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti})
  Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, t1})

def list_i(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, t1, c, h):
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
  list_i_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, t1, c, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

# ---- The unloader 6 takes silicon from H ----

def half_six(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, x: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, 1n+n, l, k, v, w, shut, tl)>) -> Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, v, w, shut, tl)>:
  (+u, +h) = x
  (u, Sil.half_six(fire, phi, u, m, n, l, k, v, w, shut, tl, h))

def share_six(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, +shut1: Nat, +r: T.Le(shut1, 15n+shut), x: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, 1n+n, l, k, v, w, shut, tl)>) -> Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n, l, k, v, w, shut1, tl)>:
  (+u, +h) = x
  (3n+u, Sil.share_six(fire, phi, u, m, n, l, k, v, w, shut, tl, shut1, h, r))

def six_sells_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +f: Fl.Fit(q), +n: Nat, +s: F.Strip, +woke: Bool, +fi: Fl.More(q, Fm.X{}, 1n, sj, s, woke), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, 1n+n, ll, lh, vl, vh, Sa.over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, 1n+n, la, lh, va, vh, Sa.over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, Sa.over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, va, vr, vh, vl, ve, tc, tj, ti}):
  (ca, (cr, (ch, (cl, (ce, (zr, (half_six(fire, phi, ml, n, ll, lh, vl, vh, Sa.over(17n, Dr.rear(F.s_due(si))), ti, half), (share_six(fire, phi, ma, n, la, lh, va, vh, Sa.over(17n, Dr.rear(F.s_due(sj))), tj, Sa.over(17n, Dr.rear(F.s_due(s))), Sa.far_go(1n, Dr.rear(F.s_due(s)), Dr.rear(F.s_due(sj)), Fl.more_rear(q, Fm.X{}, 1n, sj, s, woke, fi)), share), (edge, (lc, (Fl.more_lane(q, Fm.X{}, 1n, sj, s, woke, fi), li)))))))))))

# One of H goes to the belt j.
law six_sells:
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
  for +n: Nat
  for +s: F.Strip
  for +woke: Bool
  for +fi: Fl.More(q, Fm.X{}, 1n, sj, s, woke)
  for h: Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, 1n+n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti})
  Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, va, vr, vh, vl, ve, tc, tj, ti})

def six_sells(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, n, s, woke, fi, h):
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
  six_sells_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, f, n, s, woke, fi, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

# ---- The next tick ----
# Every fifth tick smelters offer what they hold.

def fire_next(phi: Nat) -> Bool:
  match phi:
    case 0n:
      True{}
    case 1n+n:
      False{}

def phi_next(phi: Nat) -> Nat:
  match phi:
    case 0n:
      4n
    case 1n+n:
      n

# A belt that sleeps isn't on the list.
def up(b: Bool) -> Nat:
  match b:
    case True{}:
      0n
    case False{}:
      1n

def bare_rear(d: Dr.Due, +h: {Dr.many(d) == 0n : Nat}) -> {Dr.rear(d) == 0n : Nat}:
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      Empty.absurd({e == 0n : Nat}, A.false_true(A.le_of_eq(1n, 0n, h)))
    case Dr.D2{e, f}:
      Empty.absurd({f == 0n : Nat}, A.false_true(A.le_of_eq(2n, 0n, h)))
    case Dr.D3{e, f, g}:
      Empty.absurd({g == 0n : Nat}, A.false_true(A.le_of_eq(3n, 0n, h)))

def bare_nap(+s: F.Strip, +h: {Nat.is_eq(F.s_nap(s), 60n) == True{} : Bool}, x: St.OneOf({Dr.many(F.s_due(s)) == 0n : Nat}, {F.s_nap(s) == 0n : Nat})) -> {Dr.rear(F.s_due(s)) == 0n : Nat}:
  match x:
    case Inl{e}:
      bare_rear(F.s_due(s), e)
    case Inr{+e}:
      Empty.absurd({Dr.rear(F.s_due(s)) == 0n : Nat}, A.false_true((%e : {Nat.is_eq(_, 60n) == True{} : Bool}
        h)))

def sleeps(b: Bool, +s: F.Strip, +e: {Nat.is_eq(F.s_nap(s), 60n) == b : Bool}, +x: St.OneOf({Dr.many(F.s_due(s)) == 0n : Nat}, {F.s_nap(s) == 0n : Nat})) -> St.OneOf({b == False{} : Bool}, {Dr.rear(F.s_due(s)) == 0n : Nat}):
  match b:
    case False{}:
      Inl{{==}}
    case True{}:
      Inr{bare_nap(s, e, x)}

def over_bare(+k: Nat, +r: Nat, +z: {r == 0n : Nat}) -> {Sa.over(k, r) == 0n : Nat}:
  %Equal.sym(Nat, r, 0n, z) : {Sa.over(k, _) == 0n : Nat}
  A.le_zero(Sa.over(k, 0n), Sa.over_none(k, 0n, {==}))

def half_down(b: Bool, +fire: Bool, +phi: Nat, +u: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +shut: Nat, x: St.OneOf({b == False{} : Bool}, {shut == 0n : Nat}), h: Sil.Half(fire, phi, u, m, n, l, k, 0n, 0n, shut, 1n)) -> Sil.Half(fire, phi, u, m, n, l, k, 0n, 0n, shut, up(b)):
  match b x:
    case False{} _:
      h
    case True{} Inl{e}:
      Empty.absurd(Sil.Half(fire, phi, u, m, n, l, k, 0n, 0n, shut, 0n), A.true_false(e))
    case True{} Inr{+z}:
      (p, r) = h
      ((%Equal.sym(Nat, shut, 0n, z) : T.Le(_, Nat.add(Nat.mul(5n, u), Nat.add(phi, 0n)))
        A.zero_le(Nat.add(Nat.mul(5n, u), Nat.add(phi, 0n)))), r)

def half_dawn(phi: Nat, u: Nat, +fire: Bool, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +shut: Nat, +a: M.Both(T.Le(l, 39n), T.Le(k, 39n)), h: Sil.Half(fire, phi, u, m, n, l, k, 1n, 1n, shut, 0n)) -> Sigma<&2, &2, Nat, +u => Sil.Half(fire_next(phi), phi_next(phi), u, m, n, l, k, 0n, 0n, shut, 1n)>:
  match phi u:
    case 0n 0n:
      (0n, Sil.half_offer(fire, 0n, 0n, m, n, l, k, shut, h, a))
    case 0n 1n++v:
      (v, Sil.half_offer_more(fire, 0n, v, m, n, l, k, shut, h))
    case 1n++p +v:
      (v, Sil.half_night(fire, p, v, m, n, l, k, shut, h))

def half_new(+b: Bool, +fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +shut: Nat, +x: St.OneOf({b == False{} : Bool}, {shut == 0n : Nat}), h: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, 0n, 0n, shut, 1n)>) -> Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, 0n, 0n, shut, up(b))>:
  (+u, g) = h
  (u, half_down(b, fire, phi, u, m, n, l, k, shut, x, g))

def share_down(b: Bool, +fire: Bool, +phi: Nat, +u: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +shut: Nat, x: St.OneOf({b == False{} : Bool}, {shut == 0n : Nat}), h: Sil.Share(fire, phi, u, m, n, l, k, 0n, 0n, shut, 1n)) -> Sil.Share(fire, phi, u, m, n, l, k, 0n, 0n, shut, up(b)):
  match b x:
    case False{} _:
      h
    case True{} Inl{e}:
      Empty.absurd(Sil.Share(fire, phi, u, m, n, l, k, 0n, 0n, shut, 0n), A.true_false(e))
    case True{} Inr{+z}:
      (p, r) = h
      ((%Equal.sym(Nat, shut, 0n, z) : T.Le(_, Nat.add(Nat.mul(5n, u), Nat.add(phi, 0n)))
        A.zero_le(Nat.add(Nat.mul(5n, u), Nat.add(phi, 0n)))), r)

def share_dawn(phi: Nat, u: Nat, +fire: Bool, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +shut: Nat, +a: M.Both(T.Le(l, 39n), T.Le(k, 39n)), +n0: T.Le(Nat.mul(40n, n), Nat.add(49n, k)), h: Sil.Share(fire, phi, u, m, n, l, k, 1n, 1n, shut, 0n)) -> Sigma<&2, &2, Nat, +u => Sil.Share(fire_next(phi), phi_next(phi), u, m, n, l, k, 0n, 0n, shut, 1n)>:
  match phi u:
    case 0n 0n:
      (0n, Sil.share_offer(fire, 0n, 0n, m, n, l, k, shut, h, a, n0))
    case 0n 1n++v:
      (v, Sil.share_offer_more(fire, 0n, v, m, n, l, k, shut, h, n0))
    case 1n++p +v:
      (v, Sil.share_night(fire, p, v, m, n, l, k, shut, h, n0))

def share_new(+b: Bool, +fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +shut: Nat, +x: St.OneOf({b == False{} : Bool}, {shut == 0n : Nat}), h: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n, l, k, 0n, 0n, shut, 1n)>) -> Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n, l, k, 0n, 0n, shut, up(b))>:
  (+u, g) = h
  (u, share_down(b, fire, phi, u, m, n, l, k, shut, x, g))

def edge_down(b: Bool, +fire: Bool, +phi: Nat, +u: Nat, +m: Nat, +l: Nat, +k: Nat, +shut: Nat, x: St.OneOf({b == False{} : Bool}, {shut == 0n : Nat}), h: Sil.Edge(fire, phi, u, m, l, k, 0n, 0n, shut, 1n)) -> Sil.Edge(fire, phi, u, m, l, k, 0n, 0n, shut, up(b)):
  match b x:
    case False{} _:
      h
    case True{} Inl{e}:
      Empty.absurd(Sil.Edge(fire, phi, u, m, l, k, 0n, 0n, shut, 0n), A.true_false(e))
    case True{} Inr{+z}:
      (p, r) = h
      ((%Equal.sym(Nat, shut, 0n, z) : T.Le(_, Nat.add(Nat.mul(5n, u), Nat.add(phi, 0n)))
        A.zero_le(Nat.add(Nat.mul(5n, u), Nat.add(phi, 0n)))), r)

def edge_dawn(phi: Nat, u: Nat, +fire: Bool, +m: Nat, +l: Nat, +k: Nat, +shut: Nat, +a: M.Both(T.Le(l, 39n), T.Le(k, 39n)), h: Sil.Edge(fire, phi, u, m, l, k, 1n, 1n, shut, 0n)) -> Sigma<&2, &2, Nat, +u => Sil.Edge(fire_next(phi), phi_next(phi), u, m, l, k, 0n, 0n, shut, 1n)>:
  match phi u:
    case 0n 0n:
      (0n, Sil.edge_offer(fire, 0n, 0n, m, l, k, shut, h, a))
    case 0n 1n++v:
      (v, Sil.edge_offer_more(fire, 0n, v, m, l, k, shut, h))
    case 1n++p +v:
      (v, Sil.edge_night(fire, p, v, m, l, k, shut, h))

def edge_new(+b: Bool, +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +shut: Nat, +x: St.OneOf({b == False{} : Bool}, {shut == 0n : Nat}), h: Sigma<&2, &2, Nat, +u => Sil.Edge(fire, phi, u, m, l, k, 0n, 0n, shut, 1n)>) -> Sigma<&2, &2, Nat, +u => Sil.Edge(fire, phi, u, m, l, k, 0n, 0n, shut, up(b))>:
  (+u, g) = h
  (u, edge_down(b, fire, phi, u, m, l, k, shut, x, g))

def low_bare(+s: F.Strip, +z: {Dr.rear(F.s_due(s)) == 0n : Nat}, x: St.OneOf({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, T.Le(9n, Dr.rear(F.s_due(s))))) -> {F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}:
  match x:
    case Inl{e}:
      e
    case Inr{+h}:
      Empty.absurd({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, A.false_true((%z : T.Le(9n, _)
        h)))

def cee_down(b: Bool, +q: Fl.Gear, +s: F.Strip, +m: Nat, +l: Nat, +k: Nat, +la: Fl.Lane(q, F.Cee{}, s), x: St.OneOf({b == False{} : Bool}, {Dr.rear(F.s_due(s)) == 0n : Nat}), h: Op.Cee(q, s, m, l, k, 0n, 0n, 1n)) -> Op.Cee(q, s, m, l, k, 0n, 0n, up(b)):
  match b x:
    case False{} _:
      h
    case True{} Inl{e}:
      Empty.absurd(Op.Cee(q, s, m, l, k, 0n, 0n, 0n), A.true_false(e))
    case True{} Inr{+z}:
      (a, r) = h
      (a, (Inr{Inl{(%Equal.sym(Nat, Dr.rear(F.s_due(s)), 0n, z) : T.Le(_, 17n)
        {==})}}, Inl{low_bare(s, z, Fl.lane_low(q, F.Cee{}, s, la))}))

def shut_bare(+b: Bool, +k: Nat, +s: F.Strip, x: St.OneOf({b == False{} : Bool}, {Dr.rear(F.s_due(s)) == 0n : Nat})) -> St.OneOf({b == False{} : Bool}, {Sa.over(k, Dr.rear(F.s_due(s))) == 0n : Nat}):
  match x:
    case Inl{e}:
      Inl{e}
    case Inr{z}:
      Inr{over_bare(k, Dr.rear(F.s_due(s)), z)}

def edge_join(+q: Fl.Gear, +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +s: F.Strip, +tl: Nat, +c: Op.Cee(q, s, m, l, k, 0n, 0n, tl), x: Sigma<&2, &2, Nat, +u => Sil.Edge(fire, phi, u, m, l, k, 0n, 0n, Sa.over(8n, Dr.rear(F.s_due(s))), tl)>) -> Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, 0n, 0n, Sa.over(8n, Dr.rear(F.s_due(s))), tl), Op.Cee(q, s, m, l, k, 0n, 0n, tl))>:
  (u, h) = x
  (u, (h, c))

def edge_all(+b: Bool, +q: Fl.Gear, +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +s: F.Strip, +a: M.Both(T.Le(l, 39n), T.Le(k, 39n)), +la: Fl.Lane(q, F.Cee{}, s), +z: St.OneOf({b == False{} : Bool}, {Dr.rear(F.s_due(s)) == 0n : Nat}), x: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, 1n, 1n, Sa.over(8n, Dr.rear(F.s_due(s))), 0n), Op.Cee(q, s, m, l, k, 1n, 1n, 0n))>) -> Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire_next(phi), phi_next(phi), u, m, l, k, 0n, 0n, Sa.over(8n, Dr.rear(F.s_due(s))), up(b)), Op.Cee(q, s, m, l, k, 0n, 0n, up(b)))>:
  (+u, y) = x
  (h, c) = y
  edge_join(q, fire_next(phi), phi_next(phi), m, l, k, s, up(b), cee_down(b, q, s, m, l, k, la, z, Ke.night_keeps(q, s, m, l, k, c)),
    edge_new(b, fire_next(phi), phi_next(phi), m, l, k, Sa.over(8n, Dr.rear(F.s_due(s))), shut_bare(b, 8n, s, z), edge_dawn(phi, u, fire, m, l, k, Sa.over(8n, Dr.rear(F.s_due(s))), a, h)))

def half_all(+b: Bool, +fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +s: F.Strip, +a: M.Both(T.Le(l, 39n), T.Le(k, 39n)), +z: St.OneOf({b == False{} : Bool}, {Dr.rear(F.s_due(s)) == 0n : Nat}), x: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, 1n, 1n, Sa.over(17n, Dr.rear(F.s_due(s))), 0n)>) -> Sigma<&2, &2, Nat, +u => Sil.Half(fire_next(phi), phi_next(phi), u, m, n, l, k, 0n, 0n, Sa.over(17n, Dr.rear(F.s_due(s))), up(b))>:
  (+u, h) = x
  half_new(b, fire_next(phi), phi_next(phi), m, n, l, k, Sa.over(17n, Dr.rear(F.s_due(s))), shut_bare(b, 17n, s, z), half_dawn(phi, u, fire, m, n, l, k, Sa.over(17n, Dr.rear(F.s_due(s))), a, h))

def share_all(+b: Bool, +fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +s: F.Strip, +a: M.Both(T.Le(l, 39n), T.Le(k, 39n)), +n0: T.Le(Nat.mul(40n, n), Nat.add(49n, k)), +z: St.OneOf({b == False{} : Bool}, {Dr.rear(F.s_due(s)) == 0n : Nat}), x: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n, l, k, 1n, 1n, Sa.over(17n, Dr.rear(F.s_due(s))), 0n)>) -> Sigma<&2, &2, Nat, +u => Sil.Share(fire_next(phi), phi_next(phi), u, m, n, l, k, 0n, 0n, Sa.over(17n, Dr.rear(F.s_due(s))), up(b))>:
  (+u, h) = x
  share_new(b, fire_next(phi), phi_next(phi), m, n, l, k, Sa.over(17n, Dr.rear(F.s_due(s))), shut_bare(b, 17n, s, z), share_dawn(phi, u, fire, m, n, l, k, Sa.over(17n, Dr.rear(F.s_due(s))), a, n0, h))

def rest_h(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, +a: M.Both(T.Le(l, 39n), T.Le(k, 39n)), +b: M.Both(T.Le(v, 1n), T.Le(w, 1n)), x: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, v, w, shut, tl)>) -> T.Le(Nat.mul(40n, n), Nat.add(49n, k)):
  (+u, +h) = x
  Sil.half_rest(fire, phi, u, m, n, l, k, v, w, shut, tl, h, a, b)

def dawn_in(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, 1n, 1n, Sa.over(17n, Dr.rear(F.s_due(si))), 0n)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, 1n, 1n, Sa.over(17n, Dr.rear(F.s_due(sj))), 0n)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, 1n, 1n, Sa.over(8n, Dr.rear(F.s_due(sc))), 0n), Op.Cee(q, sc, me, le, lr, 1n, 1n, 0n))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> Sa.Facts(t, fire_next(phi), phi_next(phi), q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 0n, 0n, 0n, 0n, 0n, up(Nat.is_eq(F.s_nap(sc), 60n)), up(Nat.is_eq(F.s_nap(sj), 60n)), up(Nat.is_eq(F.s_nap(si), 60n))}):
  (ca, (cr, (ch, (cl, (ce, (zr, (half_all(Nat.is_eq(F.s_nap(si), 60n), fire, phi, ml, mh, ll, lh, si, (Cr.craft_most(t, ll, pl, cl), Cr.craft_most(t, lh, ph, ch)), sleeps(Nat.is_eq(F.s_nap(si), 60n), si, {==}, Fl.lane_nap(q, F.Eye{}, si, li)), half), (share_all(Nat.is_eq(F.s_nap(sj), 60n), fire, phi, ma, mh, la, lh, sj, (Cr.craft_most(t, la, pa, ca), Cr.craft_most(t, lh, ph, ch)), rest_h(fire, phi, ml, mh, ll, lh, 1n, 1n, Sa.over(17n, Dr.rear(F.s_due(si))), 0n, (Cr.craft_most(t, ll, pl, cl), Cr.craft_most(t, lh, ph, ch)), ({==}, {==}), half), sleeps(Nat.is_eq(F.s_nap(sj), 60n), sj, {==}, Fl.lane_nap(q, F.Jay{}, sj, lj)), share), (edge_all(Nat.is_eq(F.s_nap(sc), 60n), q, fire, phi, me, le, lr, sc, (Cr.craft_most(t, le, pe, ce), Cr.craft_most(t, lr, pr, cr)), lc, sleeps(Nat.is_eq(F.s_nap(sc), 60n), sc, {==}, Fl.lane_nap(q, F.Cee{}, sc, lc)), edge), (lc, (lj, li)))))))))))

# All are visited and the next tick begins.
law dawn:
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
  for h: Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 1n, 1n, 1n, 1n, 1n, 0n, 0n, 0n})
  Sa.Facts(t, fire_next(phi), phi_next(phi), q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 0n, 0n, 0n, 0n, 0n, up(Nat.is_eq(F.s_nap(sc), 60n)), up(Nat.is_eq(F.s_nap(sj), 60n)), up(Nat.is_eq(F.s_nap(si), 60n))})

def dawn(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, h):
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
  dawn_in(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)

# ---- None is ever full ----

def most_two(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, +a: M.Both(T.Le(l, 39n), T.Le(k, 39n)), +b: M.Both(T.Le(v, 1n), T.Le(w, 1n)), x: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, m, n, l, k, v, w, shut, tl)>) -> M.Both(T.Le(m, 2n), T.Le(n, 2n)):
  (+u, +h) = x
  Sil.half_most(fire, phi, u, m, n, l, k, v, w, shut, tl, h, a, b)

def most_three(+fire: Bool, +phi: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +shut: Nat, +tl: Nat, +a: M.Both(T.Le(l, 39n), T.Le(k, 39n)), +b: M.Both(T.Le(v, 1n), T.Le(w, 1n)), x: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, m, n, l, k, v, w, shut, tl)>) -> T.Le(m, 3n):
  (+u, +h) = x
  Sil.share_most(fire, phi, u, m, n, l, k, v, w, shut, tl, h, a, b)

def most_edge(+q: Fl.Gear, +fire: Bool, +phi: Nat, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +s: F.Strip, +tl: Nat, +a: M.Both(T.Le(l, 39n), T.Le(k, 39n)), +b: M.Both(T.Le(v, 1n), T.Le(w, 1n)), x: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, m, l, k, v, w, Sa.over(8n, Dr.rear(F.s_due(s))), tl), Op.Cee(q, s, m, l, k, v, w, tl))>) -> T.Le(m, 2n):
  (+u, y) = x
  (h, c) = y
  Sil.edge_most(fire, phi, u, m, l, k, v, w, Sa.over(8n, Dr.rear(F.s_due(s))), tl, h, a, b)

law never_full:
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
  for +ba: T.Le(va, 1n)
  for +br: T.Le(vr, 1n)
  for +bh: T.Le(vh, 1n)
  for +bl: T.Le(vl, 1n)
  for +be: T.Le(ve, 1n)
  for h: Sa.Facts(t, fire, phi, q, Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti})
  M.Both(T.Le(ma, 3n), M.Both({mr == 0n : Nat}, M.Both(T.Le(mh, 2n), M.Both(T.Le(ml, 2n), T.Le(me, 2n)))))

def never_go(+t: M.Timing, +fire: Bool, +phi: Nat, +q: Fl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +va: Nat, +vr: Nat, +vh: Nat, +vl: Nat, +ve: Nat, +tc: Nat, +tj: Nat, +ti: Nat, +ba: T.Le(va, 1n), +br: T.Le(vr, 1n), +bh: T.Le(vh, 1n), +bl: T.Le(vl, 1n), +be: T.Le(ve, 1n), +ca: Cr.Craft(t, la, pa), +cr: Cr.Craft(t, lr, pr), +ch: Cr.Craft(t, lh, ph), +cl: Cr.Craft(t, ll, pl), +ce: Cr.Craft(t, le, pe), +zr: {mr == 0n : Nat}, +half: Sigma<&2, &2, Nat, +u => Sil.Half(fire, phi, u, ml, mh, ll, lh, vl, vh, Sa.over(17n, Dr.rear(F.s_due(si))), ti)>, +share: Sigma<&2, &2, Nat, +u => Sil.Share(fire, phi, u, ma, mh, la, lh, va, vh, Sa.over(17n, Dr.rear(F.s_due(sj))), tj)>, +edge: Sigma<&2, &2, Nat, +u => M.Both(Sil.Edge(fire, phi, u, me, le, lr, ve, vr, Sa.over(8n, Dr.rear(F.s_due(sc))), tc), Op.Cee(q, sc, me, le, lr, ve, vr, tc))>, +lc: Fl.Lane(q, F.Cee{}, sc), +lj: Fl.Lane(q, F.Jay{}, sj), +li: Fl.Lane(q, F.Eye{}, si)) -> M.Both(T.Le(ma, 3n), M.Both({mr == 0n : Nat}, M.Both(T.Le(mh, 2n), M.Both(T.Le(ml, 2n), T.Le(me, 2n))))):
  +y = {most_two(fire, phi, ml, mh, ll, lh, vl, vh, Sa.over(17n, Dr.rear(F.s_due(si))), ti, (Cr.craft_most(t, ll, pl, cl), Cr.craft_most(t, lh, ph, ch)), (bl, bh), half) : M.Both(T.Le(ml, 2n), T.Le(mh, 2n))}
  (most_three(fire, phi, ma, mh, la, lh, va, vh, Sa.over(17n, Dr.rear(F.s_due(sj))), tj, (Cr.craft_most(t, la, pa, ca), Cr.craft_most(t, lh, ph, ch)), (ba, bh), share), (zr, (M.snd(T.Le(ml, 2n), T.Le(mh, 2n), y), (M.fst(T.Le(ml, 2n), T.Le(mh, 2n), y), most_edge(q, fire, phi, me, le, lr, ve, vr, sc, tc, (Cr.craft_most(t, le, pe, ce), Cr.craft_most(t, lr, pr, cr)), (be, br), edge)))))

def never_full(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, ba, br, bh, bl, be, h):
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
  never_go(t, fire, phi, q, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, va, vr, vh, vl, ve, tc, tj, ti, ba, br, bh, bl, be, ca, cr, ch, cl, ce, zr, half, share, edge, lc, lj, h11)
