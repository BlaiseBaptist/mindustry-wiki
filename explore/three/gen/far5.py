"""Writes model/FiveFar.bend: from every tick to any time, for five smelters."""
TP='~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand)'
TA='~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, '
PA='~R5.plain, ~R5.plain, ~R5.plain2, ~R5.plain_s, ~R5.plain_s, ~R5.plain_cv, ~R5.plain_sv, ~R5.plain_t, ~R5.plain_t, '
WORK=lambda t: f'~(z => R5.labour({t}, Ri.now(z)))'
SIL='~(z => B.silicon(Ri.now(z)))'
MK=lambda w,k,r: f'C.made(~Ri.Ride, ~Ri.next, {w}, {k}, {r})'
N='M.Nominal{}'
F5=lambda f: f'Nat.add({f("a")}, Nat.add({f("r")}, Nat.add({f("h")}, Nat.add({f("l")}, {f("e")}))))'
X=lambda i: f'T.V{{{i}n}}'
def plus(xs): return xs[0] if len(xs)==1 else f'T.Plus{{{xs[0]}, {plus(xs[1:])}}}'
OUT=f'''import Base
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Cycle.bend as C
import ./Drift.bend as Dr
import ./FiveBook.bend as Bk
import ./FiveBooks.bend as Bs
import ./FiveDays.bend as Dy
import ./FiveDusk.bend as Du
import ./FiveFacts.bend as Ff
import ./FiveLanes.bend as Fl
import ./FiveRide.bend as R5
import ./FiveSeam.bend as Se
import ./FiveSilicon.bend as Sil
import ./FiveState.bend as F
import ./FiveWalk.bend as Wa
import ./Machine.bend as M
import ./Stock.bend as St
import ./ThreeRide.bend as Ri
import ./Timing.bend as T

# The print with five smelters at any time: how far its smelters are behind the
# request, and how much of their work is still in the print. From FiveRide.
# Written by explore/three/gen/far5.py.

# ---- Silicon in the print ----

# m and n: the silicon of two smelters, l and k: their steps left.
def pair_low(+fire: Bool, +phi: Nat, +u: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +shut: Nat, +tl: Nat, +ql: T.Le(l, 39n), +qk: T.Le(k, 39n), h: Sil.Share(fire, phi, u, m, n, l, k, 0n, 0n, shut, tl)) -> T.Le(Nat.mul(40n, Nat.add(m, n)), 136n):
  (a, x) = h
  match x:
    case Inl{{y}}:
      T.lin(T.Claim{{T.V{{0n}}, T.K{{136n}}}}, [T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.Plus{{T.K{{56n}}, T.Plus{{T.Plus{{T.V{{2n}}, T.V{{3n}}}}, T.K{{0n}}}}}}}}, T.Claim{{T.V{{2n}}, T.K{{39n}}}}, T.Claim{{T.V{{3n}}, T.K{{39n}}}}], [Nat.mul(40n, Nat.add(m, n)), Nat.mul(2n, Nat.add(Nat.mul(5n, u), phi)), l, k], (y, (ql, (qk, Unit{{}}))), {{==}})
    case Inr{{y}}:
      (y1, (y2, (y3, (y4, (y5, y6))))) = y
      T.lin(T.Claim{{T.V{{0n}}, T.K{{136n}}}}, [T.Claim{{T.V{{0n}}, T.Plus{{T.K{{58n}}, T.Plus{{T.Plus{{T.V{{1n}}, T.V{{2n}}}}, T.K{{0n}}}}}}}}, T.Claim{{T.V{{1n}}, T.K{{39n}}}}, T.Claim{{T.V{{2n}}, T.K{{39n}}}}], [Nat.mul(40n, Nat.add(m, n)), l, k], (y5, (ql, (qk, Unit{{}}))), {{==}})

def half_low(+fire: Bool, +phi: Nat, +u: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +shut: Nat, +tl: Nat, +ql: T.Le(l, 39n), +qk: T.Le(k, 39n), h: Sil.Half(fire, phi, u, m, n, l, k, 0n, 0n, shut, tl)) -> T.Le(Nat.mul(40n, Nat.add(m, n)), 86n):
  (a, x) = h
  match x:
    case Inl{{y}}:
      T.lin(T.Claim{{T.V{{0n}}, T.K{{86n}}}}, [T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.Plus{{T.K{{6n}}, T.Plus{{T.Plus{{T.V{{2n}}, T.V{{3n}}}}, T.K{{0n}}}}}}}}, T.Claim{{T.V{{2n}}, T.K{{39n}}}}, T.Claim{{T.V{{3n}}, T.K{{39n}}}}], [Nat.mul(40n, Nat.add(m, n)), Nat.mul(2n, Nat.add(Nat.mul(5n, u), phi)), l, k], (y, (ql, (qk, Unit{{}}))), {{==}})
    case Inr{{y}}:
      (y1, (y2, (y3, (y4, (y5, y6))))) = y
      T.lin(T.Claim{{T.V{{0n}}, T.K{{86n}}}}, [T.Claim{{T.V{{0n}}, T.Plus{{T.K{{8n}}, T.Plus{{T.Plus{{T.V{{1n}}, T.V{{2n}}}}, T.K{{0n}}}}}}}}, T.Claim{{T.V{{1n}}, T.K{{39n}}}}, T.Claim{{T.V{{2n}}, T.K{{39n}}}}], [Nat.mul(40n, Nat.add(m, n)), l, k], (y5, (ql, (qk, Unit{{}}))), {{==}})

def few_two(m: Nat, +h: T.Le(Nat.mul(120n, m), 344n)) -> T.Le(m, 2n):
  match m:
    case 0n:
      {{==}}
    case 1n:
      {{==}}
    case 2n:
      {{==}}
    case 3n++x:
      T.lin(T.Claim{{T.K{{1n}}, T.K{{0n}}}}, [T.Claim{{T.Times{{120n, T.Plus{{T.K{{3n}}, T.V{{0n}}}}}}, T.K{{344n}}}}], [x], (h, Unit{{}}), {{==}})

def edge_low(+fire: Bool, +phi: Nat, +u: Nat, +m: Nat, +l: Nat, +k: Nat, +shut: Nat, +tl: Nat, +ql: T.Le(l, 39n), +qk: T.Le(k, 39n), h: Sil.Edge(fire, phi, u, m, l, k, 0n, 0n, shut, tl)) -> T.Le(m, 2n):
  (a, x) = h
  match x:
    case Inl{{y}}:
      few_two(m, T.lin(T.Claim{{T.Times{{120n, T.V{{0n}}}}, T.K{{344n}}}}, [T.Claim{{T.Plus{{T.Times{{120n, T.V{{0n}}}}, T.V{{1n}}}}, T.Plus{{T.K{{24n}}, T.Plus{{T.Times{{3n, T.Plus{{T.V{{2n}}, T.K{{0n}}}}}}, T.Times{{5n, T.Plus{{T.V{{3n}}, T.K{{0n}}}}}}}}}}}}, {', '.join(['T.Claim{T.V{2n}, T.K{39n}}']*3+['T.Claim{T.V{3n}, T.K{39n}}']*5)}], [m, Nat.mul(8n, Nat.add(Nat.mul(5n, u), phi)), l, k], (y, (ql, (ql, (ql, (qk, (qk, (qk, (qk, (qk, Unit{{}}))))))))), {{==}}))
    case Inr{{y}}:
      (y1, (y2, (y3, (y4, (y5, y6))))) = y
      few_two(m, T.lin(T.Claim{{T.Times{{120n, T.V{{0n}}}}, T.K{{344n}}}}, [T.Claim{{T.Times{{120n, T.V{{0n}}}}, T.Plus{{T.K{{32n}}, T.Plus{{T.Times{{3n, T.Plus{{T.V{{1n}}, T.K{{0n}}}}}}, T.Times{{5n, T.Plus{{T.V{{2n}}, T.K{{0n}}}}}}}}}}}}, {', '.join(['T.Claim{T.V{1n}, T.K{39n}}']*3+['T.Claim{T.V{2n}, T.K{39n}}']*5)}], [m, l, k], (y5, (ql, (ql, (ql, (qk, (qk, (qk, (qk, (qk, Unit{{}}))))))))), {{==}}))

# All of it: at most 302 / 40 pieces in the smelters and nine on the belts.
def all_low(+a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat, +u: Nat, +r0: {{r == 0n : Nat}}, +qa: T.Le(Nat.mul(40n, Nat.add(a, h)), 136n), +ql: T.Le(Nat.mul(40n, Nat.add(l, h)), 86n), +qe: T.Le(e, 2n), +qc: T.Le(c, 3n), +qj: T.Le(j, 3n), +qi: T.Le(i, 3n), +qu: T.Le(u, 195n)) ->
    T.Le(Nat.add(Nat.mul(40n, Bk.goods(0n, a, r, h, l, e, c, j, i)), u), 857n):
  T.lin(T.Claim{{T.Plus{{T.Times{{40n, T.Plus{{T.K{{0n}}, T.Plus{{{plus([X(0),X(1),X(2),X(3),X(4)])}, {plus([X(5),X(6),X(7)])}}}}}}}, {X(8)}}}, T.K{{857n}}}}, [{', '.join(['T.Claim{T.V{1n}, T.K{0n}}']*40)}, T.Claim{{T.Times{{40n, T.Plus{{T.V{{0n}}, T.V{{2n}}}}}}, T.K{{136n}}}}, T.Claim{{T.Times{{40n, T.Plus{{T.V{{3n}}, T.V{{2n}}}}}}, T.K{{86n}}}}, T.Claim{{T.Times{{40n, T.V{{4n}}}}, T.K{{80n}}}}, T.Claim{{T.Times{{40n, T.V{{5n}}}}, T.K{{120n}}}}, T.Claim{{T.Times{{40n, T.V{{6n}}}}, T.K{{120n}}}}, T.Claim{{T.Times{{40n, T.V{{7n}}}}, T.K{{120n}}}}, T.Claim{{T.V{{8n}}, T.K{{195n}}}}],
    [a, r, h, l, e, c, j, i, u], ({'(rz, '*39}(rz, (qa, (ql, (A.mul_le_mul_l(40n, e, 2n, qe), (A.mul_le_mul_l(40n, c, 3n, qc), (A.mul_le_mul_l(40n, j, 3n, qj), (A.mul_le_mul_l(40n, i, 3n, qi), (qu, Unit{{}})))))))){')'*39}), {{==}})
'''
# r == 0: replace first instead of forty hypotheses
i=OUT.index('def all_low('); OUT=OUT[:i]+f'''def all_low(+a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat, +u: Nat, +r0: {{r == 0n : Nat}}, +qa: T.Le(Nat.mul(40n, Nat.add(a, h)), 136n), +ql: T.Le(Nat.mul(40n, Nat.add(l, h)), 86n), +qe: T.Le(e, 2n), +qc: T.Le(c, 3n), +qj: T.Le(j, 3n), +qi: T.Le(i, 3n), +qu: T.Le(u, 195n)) ->
    T.Le(Nat.add(Nat.mul(40n, Bk.goods(0n, a, r, h, l, e, c, j, i)), u), 857n):
  %Equal.sym(Nat, r, 0n, r0) : T.Le(Nat.add(Nat.mul(40n, Bk.goods(0n, a, _, h, l, e, c, j, i)), u), 857n)
  T.lin(T.Claim{{T.Plus{{T.Times{{40n, T.Plus{{{plus([X(0),X(1),X(2),X(3)])}, {plus([X(4),X(5),X(6)])}}}}}, {X(7)}}}, T.K{{857n}}}}, [T.Claim{{T.Times{{40n, T.Plus{{T.V{{0n}}, T.V{{1n}}}}}}, T.K{{136n}}}}, T.Claim{{T.Times{{40n, T.Plus{{T.V{{2n}}, T.V{{1n}}}}}}, T.K{{86n}}}}, T.Claim{{T.Times{{40n, T.V{{3n}}}}, T.K{{80n}}}}, T.Claim{{T.Times{{40n, T.V{{4n}}}}, T.K{{120n}}}}, T.Claim{{T.Times{{40n, T.V{{5n}}}}, T.K{{120n}}}}, T.Claim{{T.Times{{40n, T.V{{6n}}}}, T.K{{120n}}}}, T.Claim{{T.V{{7n}}, T.K{{195n}}}}],
    [a, h, l, e, c, j, i, u], (qa, (ql, (A.mul_le_mul_l(40n, e, 2n, qe), (A.mul_le_mul_l(40n, c, 3n, qc), (A.mul_le_mul_l(40n, j, 3n, qj), (A.mul_le_mul_l(40n, i, 3n, qi), (qu, Unit{{}}))))))), {{==}})

def sub_most(+n: Nat) -> T.Le(Nat.sub(195n, n), 195n):
  Bs.sub_less(195n, n)

def held_low(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, dn: Du.Dawn(f, b, c, z, todo)) -> T.Le(Dy.held(z), 857n):
  (hc, d1) = dn
  (fa, lw) = d1
  (o, h1) = fa
  (n, h2) = h1
  (sa, r) = h2
  (c1, (c2, (c3, (c4, (c5, (r0, s6)))))) = sa
  (hf, s7) = s6
  (hs, s8) = s7
  (he, s9) = s8
  +qa = {{Cr.craft_most(Du.f_t(f), F.p_left(F.z_a(z)), F.p_prog(F.z_a(z)), c1) : T.Le(F.p_left(F.z_a(z)), 39n)}}
  +qr = {{Cr.craft_most(Du.f_t(f), F.p_left(F.z_r(z)), F.p_prog(F.z_r(z)), c2) : T.Le(F.p_left(F.z_r(z)), 39n)}}
  +qh = {{Cr.craft_most(Du.f_t(f), F.p_left(F.z_h(z)), F.p_prog(F.z_h(z)), c3) : T.Le(F.p_left(F.z_h(z)), 39n)}}
  +ql = {{Cr.craft_most(Du.f_t(f), F.p_left(F.z_l(z)), F.p_prog(F.z_l(z)), c4) : T.Le(F.p_left(F.z_l(z)), 39n)}}
  +qe = {{Cr.craft_most(Du.f_t(f), F.p_left(F.z_e(z)), F.p_prog(F.z_e(z)), c5) : T.Le(F.p_left(F.z_e(z)), 39n)}}
  held_go(f, b, c, z, todo, r0, hf, hs, he, qa, qr, qh, ql, qe)
'''
FIR='Sm.fire_next(Tn.phi_of(c)), Sm.phi_next(Tn.phi_of(c))'
SH=lambda k,lane: f'Sa.over({k}n, Dr.rear(F.s_due(F.z_{lane}(z))))'
CT=lambda n: f'L.count(todo, {n}n)'
HF=lambda u: f'Sil.Half({FIR}, {u}, F.p_made(F.z_l(z)), F.p_made(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_h(z)), 0n, 0n, {SH(17,"i")}, {CT(16)})'
HS=lambda u: f'Sil.Share({FIR}, {u}, F.p_made(F.z_a(z)), F.p_made(F.z_h(z)), F.p_left(F.z_a(z)), F.p_left(F.z_h(z)), 0n, 0n, {SH(17,"j")}, {CT(15)})'
HE=lambda u: f'M.Both(Sil.Edge({FIR}, {u}, F.p_made(F.z_e(z)), F.p_left(F.z_e(z)), F.p_left(F.z_r(z)), 0n, 0n, {SH(8,"c")}, {CT(6)}), Op.Cee(Du.f_q(f), F.z_c(z), F.p_made(F.z_e(z)), F.p_left(F.z_e(z)), F.p_left(F.z_r(z)), 0n, 0n, {CT(6)}))'
i=OUT.index('def held_low('); 
S=lambda g: f'Sigma<&2, &2, Nat, +u => {g("u")}>'
mids='''
def half_all(+f: Du.Fix, +c: Nat, +z: F.Z, +todo: +List<Nat>, +ql: T.Le(F.p_left(F.z_l(z)), 39n), +qh: T.Le(F.p_left(F.z_h(z)), 39n), h: %s) -> T.Le(Nat.mul(40n, Nat.add(F.p_made(F.z_l(z)), F.p_made(F.z_h(z)))), 86n):
  (+u, x) = h
  half_low(%s, u, F.p_made(F.z_l(z)), F.p_made(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_h(z)), %s, %s, ql, qh, x)

def pair_all(+f: Du.Fix, +c: Nat, +z: F.Z, +todo: +List<Nat>, +qa: T.Le(F.p_left(F.z_a(z)), 39n), +qh: T.Le(F.p_left(F.z_h(z)), 39n), h: %s) -> T.Le(Nat.mul(40n, Nat.add(F.p_made(F.z_a(z)), F.p_made(F.z_h(z)))), 136n):
  (+u, x) = h
  pair_low(%s, u, F.p_made(F.z_a(z)), F.p_made(F.z_h(z)), F.p_left(F.z_a(z)), F.p_left(F.z_h(z)), %s, %s, qa, qh, x)

def edge_all(+f: Du.Fix, +c: Nat, +z: F.Z, +todo: +List<Nat>, +qe: T.Le(F.p_left(F.z_e(z)), 39n), +qr: T.Le(F.p_left(F.z_r(z)), 39n), h: %s) -> T.Le(F.p_made(F.z_e(z)), 2n):
  (+u, y) = h
  (x, op) = y
  edge_low(%s, u, F.p_made(F.z_e(z)), F.p_left(F.z_e(z)), F.p_left(F.z_r(z)), %s, %s, qe, qr, x)

''' % (S(HF),FIR,SH(17,'i'),CT(16),S(HS),FIR,SH(17,'j'),CT(15),S(HE),FIR,SH(8,'c'),CT(6))
OUT=OUT[:i]+mids.lstrip()+OUT[i:]
k=OUT.index('  held_go(')
OUT=OUT[:k]+'''  all_low(F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), Bk.many(F.z_c(z)), Bk.many(F.z_j(z)), Bk.many(F.z_i(z)), Nat.sub(195n, Bk.t_n(Bk.till(z))), r0,
    pair_all(f, c, z, todo, qa, qh, hs), half_all(f, c, z, todo, ql, qh, hf), edge_all(f, c, z, todo, qe, qr, he), Fl.many_most(F.s_due(F.z_c(z))), Fl.many_most(F.s_due(F.z_j(z))), Fl.many_most(F.s_due(F.z_i(z))), sub_most(Bk.t_n(Bk.till(z))))
'''
OUT=OUT.replace('import ./FiveRide.bend as R5\n','import ./FiveOpen.bend as Op\nimport ./FiveRide.bend as R5\n').replace('import ./FiveSilicon.bend as Sil\n','import ./FiveSilica.bend as Sa\nimport ./FiveSilicon.bend as Sil\nimport ./FiveSilicaMore.bend as Sm\n').replace('import ./FiveState.bend as F\n','import ./FiveState.bend as F\nimport ./FiveTurn.bend as Tn\n').replace('import ./Machine.bend as M\n','import ./Law.bend as L\nimport ./Machine.bend as M\n')
OUT+=f'''
def past_low(+f: Du.Fix, x: Dy.Past, +todo: +List<Nat>, dn: Bs.dawn(f, x, todo)) -> T.Le(Dy.held(Dy.x_z(x)), 857n):
  match x:
    case Dy.Past{{+b, +c, +z, lag, gc, gs}}:
      held_low(f, b, c, z, todo, dn)

def ride_held(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +t: M.Timing, a: R5.Aim, g: R5.Mind, r: Ri.Ride, i: R5.Inv(~Coal, ~Sand, t, a, g, r)) -> T.Le(R5.held_on(g), 857n):
  match a g r:
    case R5.Aim{{+f, +m, +owed, n, p, b, q}} R5.Mind{{+x, +todo, l, dc, l2, ds, c, d}} Ri.Ride{{w, pl, s}}:
      (et, i1) = i
      (ep, i2) = i1
      (es, i3) = i2
      (ho, i4) = i3
      (fm, (one, (few, (dn, h4)))) = ho
      past_low(f, x, todo, dn)

# ---- How far behind ----

def most(+lim: Nat, +a: R5.Aim) -> Nat:
  Nat.mul(lim, R5.part(a))

# As FiveSeam.Bounds, but with any number of ticks in place of 1230.
def Bounds(~Sand: Se.Spot -> Data, +lim: Nat) -> Type:
  @+x:Se.Spot -> @+p:Se.Par(x) -> @+s:Sand(x) -> T.Le(Se.s_lag(x), Nat.mul(lim, Se.s_m(x)))

# The sand half shows that the smelters are never further behind than this.
def kept_low(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +f: Du.Fix, +m: Nat, +owed: Nat, +x: Dy.Past, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +lim: Nat, +lo: T.Le(195n, lim), bd: Bounds(~Sand, lim), ke: Dy.Kept(~Coal, ~Sand, f, m, owed, x)) -> T.Le(Dy.x_lag(x), Nat.mul(lim, m)):
  match ke:
    case Inl{{+e}}:
      %Equal.sym(Dy.Past, x, Dy.first(f, m), e) : T.Le(Dy.x_lag(_), Nat.mul(lim, m))
      A.mul_le_mul_r(195n, lim, m, lo)
    case Inr{{g}}:
      (+b, g1) = g
      (+c, g2) = g1
      (+z, g3) = g2
      (+lag, g4) = g3
      (+gc, g5) = g4
      (+gs, g6) = g5
      (+e, g7) = g6
      (hc, g8) = g7
      (bo, fa) = g8
      (co, sa) = bo
      %Equal.sym(Dy.Past, x, Dy.next(b, c, z, lag, gc, gs), e) : T.Le(Dy.x_lag(_), Nat.mul(lim, m))
      bd(Se.Spot{{f, m, owed, b, c, z, lag, gc, gs}}, (fm, (one, (few, hc))), sa)

def ride_low(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +t: M.Timing, a: R5.Aim, g: R5.Mind, r: Ri.Ride, +lim: Nat, +lo: T.Le(195n, lim), bd: Bounds(~Sand, lim), i: R5.Inv(~Coal, ~Sand, t, a, g, r)) -> T.Le(R5.lag_on(g), Nat.mul(lim, R5.part(a))):
  match a g r:
    case R5.Aim{{+f, +m, +owed, n, p, b, q}} R5.Mind{{+x, +todo, l, dc, l2, ds, c, d}} Ri.Ride{{w, pl, s}}:
      (et, i1) = i
      (ep, i2) = i1
      (es, i3) = i2
      (ho, i4) = i3
      (fm, (one, (few, (dn, (hm, ke))))) = ho
      kept_low(~Coal, ~Sand, f, m, owed, x, fm, one, few, lim, lo, bd, ke)

def far_none(+o: Nat, +m: Nat, +d: Nat, +top: Nat, +h: T.Le(d, top)) -> T.Le(Nat.add(Nat.mul(o, 0n), d), Nat.add(Nat.mul(m, 0n), top)):
  %Equal.sym(Nat, Nat.mul(o, 0n), 0n, A.mul_zero(o)) : T.Le(Nat.add(_, d), Nat.add(Nat.mul(m, 0n), top))
  %Equal.sym(Nat, Nat.mul(m, 0n), 0n, A.mul_zero(m)) : T.Le(d, Nat.add(_, top))
  h

def far_on(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +lim: Nat, +t: M.Timing, +k: Nat, +a: R5.Aim, +g: R5.Mind, +r: Ri.Ride, +y: Ri.Ride, +w: Nat, +si: Nat, +rest: Nat, s: R5.Step(~Coal, ~Sand, t, a, g, r, y, w, si),
  go: @+h:R5.Mind -> @+i:R5.Inv(~Coal, ~Sand, t, a, h, y) -> T.Le(Nat.add(Nat.mul(R5.owes(a), k), R5.lag_on(h)), Nat.add(Nat.mul(R5.part(a), rest), most(lim, a)))) ->
    T.Le(Nat.add(Nat.mul(R5.owes(a), 1n+k), R5.lag_on(g)), Nat.add(Nat.mul(R5.part(a), Nat.add(w, rest)), most(lim, a))):
  (+h, s1) = s
  (i, s2) = s1
  (la, no) = s2
  H.booked(R5.owes(a), R5.part(a), k, w, rest, most(lim, a), R5.lag_on(g), R5.lag_on(h), la, go(h, i))

# k ticks from r: what is asked and what was owed before is done, but for lim steps.
def far({TP}, ~t: M.Timing,
  k: Nat, +a: R5.Aim, +g: R5.Mind, +r: Ri.Ride, +i: R5.Inv(~Coal, ~Sand, t, a, g, r), +lim: Nat, +lo: T.Le(195n, lim), bd: Bounds(~Sand, lim)) ->
    T.Le(Nat.add(Nat.mul(R5.owes(a), k), R5.lag_on(g)), Nat.add(Nat.mul(R5.part(a), {MK(WORK('t'),'k','r')}), most(lim, a))):
  match k:
    case 0n:
      far_none(R5.owes(a), R5.part(a), R5.lag_on(g), most(lim, a), ride_low(~Coal, ~Sand, t, a, g, r, lim, lo, bd, i))
    case 1n++j:
      far_on(~Coal, ~Sand, lim, t, j, a, g, r, Ri.next(r), R5.labour(t, Ri.now(r)), B.silicon(Ri.now(r)), {MK(WORK('t'),'j','Ri.next(r)')}, R5.ride({TA}t, a, g, r, i),
        +h => +i2 => far({TA}~t, j, a, h, Ri.next(r), i2, lim, lo, bd))

def behind({TP}, ~t: M.Timing,
  +k: Nat, +a: R5.Aim, +g: R5.Mind, +r: Ri.Ride, +i: R5.Inv(~Coal, ~Sand, t, a, g, r), +lim: Nat, +lo: T.Le(195n, lim), bd: Bounds(~Sand, lim)) ->
    T.Le(Nat.mul(R5.owes(a), k), Nat.add(Nat.mul(R5.part(a), {MK(WORK('t'),'k','r')}), most(lim, a))):
  A.le_trans(Nat.mul(R5.owes(a), k), Nat.add(Nat.mul(R5.owes(a), k), R5.lag_on(g)), Nat.add(Nat.mul(R5.part(a), {MK(WORK('t'),'k','r')}), most(lim, a)), A.le_add_r(Nat.mul(R5.owes(a), k), R5.lag_on(g)), far({TA}~t, k, a, g, r, i, lim, lo, bd))

# ---- What is sold ----

def stage(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +a: R5.Aim, +g: R5.Mind, +r: Ri.Ride, s: R5.Step(~Coal, ~Sand, {N}, a, g, r, Ri.next(r), R5.labour({N}, Ri.now(r)), B.silicon(Ri.now(r)))) ->
    H.Stage(~Ri.Ride, ~Ri.next, {WORK(N)}, {SIL}, ~R5.Aim, ~R5.Mind, ~(a => b => z => R5.Inv(~Coal, ~Sand, {N}, a, b, z)), ~(a => b => z => R5.held_on(b)), a, g, r):
  (+h, s1) = s
  (i, s2) = s1
  (la, no) = s2
  (h, (i, no))

def sells({TP},
  +a: R5.Aim, +g: R5.Mind, +r: Ri.Ride, +i: R5.Inv(~Coal, ~Sand, {N}, a, g, r)) -> H.Sells(~Ri.Ride, ~Ri.next, {WORK(N)}, {SIL}, 857n, r):
  H.sells_by(~Ri.Ride, ~Ri.next, {WORK(N)}, {SIL}, ~R5.Aim, ~R5.Mind, ~(e => b => z => R5.Inv(~Coal, ~Sand, {N}, e, b, z)), ~(e => b => z => R5.held_on(b)), ~(e => 857n),
    ~(+e => +b => +z => +h => stage(~Coal, ~Sand, e, b, z, R5.ride({TA}{N}, e, b, z, h))), ~(+e => +b => +z => +h => ride_held(~Coal, ~Sand, {N}, e, b, z, h)), a, g, r, i)

# ---- Used once, with halves that say nothing (see FiveRide) ----

def behind_plain(+k: Nat, +a: R5.Aim, +g: R5.Mind, +r: Ri.Ride, +i: R5.Inv(~R5.plain, ~R5.plain, M.Nominal{{}}, a, g, r), +lim: Nat, +lo: T.Le(195n, lim), bd: Bounds(~R5.plain, lim)) ->
    T.Le(Nat.mul(R5.owes(a), k), Nat.add(Nat.mul(R5.part(a), {MK(WORK('M.Nominal{}'),'k','r')}), most(lim, a))):
  behind({PA}~M.Nominal{{}}, k, a, g, r, i, lim, lo, bd)

def labour_plain(+k: Nat, +a: R5.Aim, +g: R5.Mind, +r: Ri.Ride, +i: R5.Inv(~R5.plain, ~R5.plain, M.Float{{}}, a, g, r), +lim: Nat, +lo: T.Le(195n, lim), bd: Bounds(~R5.plain, lim)) ->
    T.Le(Nat.mul(R5.owes(a), k), Nat.add(Nat.mul(R5.part(a), {MK(WORK('M.Float{}'),'k','r')}), most(lim, a))):
  behind({PA}~M.Float{{}}, k, a, g, r, i, lim, lo, bd)

def sells_plain(+a: R5.Aim, +g: R5.Mind, +r: Ri.Ride, +i: R5.Inv(~R5.plain, ~R5.plain, {N}, a, g, r)) -> H.Sells(~Ri.Ride, ~Ri.next, {WORK(N)}, {SIL}, 857n, r):
  sells({PA}a, g, r, i)
'''
open('model/FiveFar.bend','w').write(OUT)
