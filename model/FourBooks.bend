import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./FourBoard.bend as F
import ./FourDawn.bend as Da
import ./FourDusk.bend as Du
import ./FourFacts.bend as Ff
import ./FourNight.bend as Fn
import ./FourSums.bend as Su
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The books of a tick of the 24-tile print: Behind.bend's two lines, its reason,
# and the work the dials show. Some general lemmas are those of
# model/ThreeDusk.bend of claude/bend2-three 5a1cb2b.

def coal_on(+f: Da.Fix, +x: Da.Past) -> Nat:
  Nat.add(Nat.mul(Da.f_m(f), Da.coal_of(Da.p_z(x))), Da.p_gc(x))

def sand_on(+f: Da.Fix, +x: Da.Past) -> Nat:
  Nat.add(Nat.mul(Da.f_m(f), Da.sand_of(Da.p_z(x))), Da.p_gs(x))

def coal_top(+f: Da.Fix) -> Nat:
  1n+Nat.mul(Da.f_m(f), 2356n)

def sand_top(+f: Da.Fix) -> Nat:
  1n+Nat.mul(Da.f_m(f), 1276n)

# The credit: all of it is kept, or the print was full and it is at its most.
def Gone(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat) -> Data:
  St.OneOf(T.Le(Nat.add(g, w), Nat.add(h, Nat.mul(k, q))), M.Both({h == Nat.mul(5n, q) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, w)), T.Le(10n, Nat.add(k, x)))))

def gone_or(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, c: (T.Le(Nat.add(g, w), Nat.add(h, Nat.mul(k, q))) & (({h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, w))) & (T.Le(1n+h, q) | T.Le(10n, Nat.add(k, x))))) |
  ({h == Nat.mul(5n, q) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, w)) & T.Le(10n, Nat.add(k, x))))) -> Gone(g, w, q, k, h, x):
  match c:
    case Inl{y}:
      (a, y1) = y
      Inl{a}
    case Inr{y}:
      (a, y1) = y
      (b, d) = y1
      Inr{(a, (b, d))}

def gone_is(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, a: Arr.Arrival(g, w, q, k, h, T.Le(10n, Nat.add(k, x)))) -> Gone(g, w, q, k, h, x):
  (top, c) = a
  gone_or(g, w, q, k, h, x, c)

def five_of(+m: Nat, +p: Nat) -> {Nat.mul(5n, Nat.mul(m, p)) == Nat.mul(m, Nat.mul(5n, p)) : Nat}:
  %A.mul_assoc(5n, m, p) : {_ == Nat.mul(m, Nat.mul(5n, p)) : Nat}
  %A.mul_comm(m, 5n) : {Nat.mul(_, p) == Nat.mul(m, Nat.mul(5n, p)) : Nat}
  A.mul_assoc(m, 5n, p)

def low_line(+m: Nat, +x: Nat, +h: Nat, +p: Nat, +a: Nat, +lx: T.Le(x, a), +lh: T.Le(h, Nat.mul(5n, Nat.mul(m, p)))) -> T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+Nat.mul(m, Nat.add(a, Nat.mul(5n, p)))):
  %Equal.sym(Nat, Nat.mul(m, Nat.add(a, Nat.mul(5n, p))), Nat.add(Nat.mul(m, a), Nat.mul(m, Nat.mul(5n, p))), A.mul_add(m, a, Nat.mul(5n, p))) : T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+_)
  %five_of(m, p) : T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+Nat.add(Nat.mul(m, a), _))
  A.add_le_add(Nat.mul(m, x), Nat.mul(m, a), h, Nat.mul(5n, Nat.mul(m, p)), A.mul_le_mul_l(m, x, a, lx), lh)

def all_work(+m: Nat, +owed: Nat, +w: Nat, +some: T.Le(4n, w), +fit: T.Le(owed, Nat.mul(4n, m))) -> T.Le(owed, Nat.mul(m, w)):
  A.le_trans(owed, Nat.mul(4n, m), Nat.mul(m, w), fit, (%A.mul_comm(m, 4n) : T.Le(_, Nat.mul(m, w))
    A.mul_le_mul_l(m, 4n, w, some)))

# k items of worth m u and as many steps of work.
def worth_of(+k: Nat, +m: Nat, +u: Nat) -> {Nat.mul(m, Nat.mul(u, k)) == Nat.mul(k, Nat.mul(m, u)) : Nat}:
  %A.mul_comm(Nat.mul(m, u), k) : {Nat.mul(m, Nat.mul(u, k)) == _ : Nat}
  Equal.sym(Nat, Nat.mul(Nat.mul(m, u), k), Nat.mul(m, Nat.mul(u, k)), A.mul_assoc(m, u, k))

def line_sum(+mb: Nat, +mk: Nat, +mc: Nat, +md: Nat, +me: Nat, +g: Nat, +w: Nat, +h: Nat, +a: T.Le(Nat.add(mb, mk), Nat.add(mc, md)), +c: T.Le(Nat.add(g, w), Nat.add(h, mk)), +e: T.Le(md, me)) -> T.Le(Nat.add(Nat.add(mb, g), w), Nat.add(Nat.add(mc, h), me)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{6n}}, T.Plus{T.Plus{T.V{2n}, T.V{7n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.Plus{T.V{7n}, T.V{1n}}}, T.Claim{T.V{3n}, T.V{4n}}], [mb, mk, mc, md, me, g, w, h], (a, (c, (e, Unit{}))), {==})

# b: the ore before, k items came, b2 and d: the ore and the work after.
def line_kept(+m: Nat, +u: Nat, +b: Nat, +k: Nat, +b2: Nat, +d: Nat, +w2: Nat, +g: Nat, +w: Nat, +h: Nat, +a: T.Le(Nat.add(b, Nat.mul(u, k)), Nat.add(b2, d)), +c: T.Le(Nat.add(g, w), Nat.add(h, Nat.mul(k, Nat.mul(m, u)))), +le: T.Le(d, w2)) ->
    T.Le(Nat.add(Nat.add(Nat.mul(m, b), g), w), Nat.add(Nat.add(Nat.mul(m, b2), h), Nat.mul(m, w2))):
  line_sum(Nat.mul(m, b), Nat.mul(m, Nat.mul(u, k)), Nat.mul(m, b2), Nat.mul(m, d), Nat.mul(m, w2), g, w, h,
    (%A.mul_add(m, b, Nat.mul(u, k)) : T.Le(_, Nat.add(Nat.mul(m, b2), Nat.mul(m, d)))
     %A.mul_add(m, b2, d) : T.Le(Nat.mul(m, Nat.add(b, Nat.mul(u, k))), _)
      A.mul_le_mul_l(m, Nat.add(b, Nat.mul(u, k)), Nat.add(b2, d), a)),
    (%Equal.sym(Nat, Nat.mul(m, Nat.mul(u, k)), Nat.mul(k, Nat.mul(m, u)), worth_of(k, m, u)) : T.Le(Nat.add(g, w), Nat.add(h, _))
      c), A.mul_le_mul_l(m, d, w2, le))

# n: what is short of the top without the credit.
def line_full(+m: Nat, +u: Nat, +n: Nat, +b2: Nat, +h: Nat, +some: T.Le(1n, m), +eh: {h == Nat.mul(5n, Nat.mul(m, u)) : Nat}, +le: T.Le(1n+n, b2)) -> T.Le(1n+Nat.mul(m, Nat.add(n, Nat.mul(5n, u))), Nat.add(Nat.mul(m, b2), h)):
  %Equal.sym(Nat, h, Nat.mul(5n, Nat.mul(m, u)), eh) : T.Le(1n+Nat.mul(m, Nat.add(n, Nat.mul(5n, u))), Nat.add(Nat.mul(m, b2), _))
  %Equal.sym(Nat, Nat.mul(5n, Nat.mul(m, u)), Nat.mul(m, Nat.mul(5n, u)), five_of(m, u)) : T.Le(1n+Nat.mul(m, Nat.add(n, Nat.mul(5n, u))), Nat.add(Nat.mul(m, b2), _))
  %Equal.sym(Nat, Nat.mul(m, Nat.add(n, Nat.mul(5n, u))), Nat.add(Nat.mul(m, n), Nat.mul(m, Nat.mul(5n, u))), A.mul_add(m, n, Nat.mul(5n, u))) : T.Le(1n+_, Nat.add(Nat.mul(m, b2), Nat.mul(m, Nat.mul(5n, u))))
  A.add_le_add_r(1n+Nat.mul(m, n), Nat.mul(m, b2), Nat.mul(m, Nat.mul(5n, u)), A.le_trans(1n+Nat.mul(m, n), Nat.add(m, Nat.mul(m, n)), Nat.mul(m, b2), A.add_le_add_r(1n, m, Nat.mul(m, n), some),
    (%A.mul_succ(m, n) : T.Le(_, Nat.mul(m, b2))
      A.mul_le_mul_l(m, 1n+n, b2, le))))

def came_in(+s: Nat, +p: Nat, +x: Nat, +r: Nat, +k: Nat) -> T.Le(Nat.add(Su.coal_all(s, p, x, r), Nat.mul(40n, k)), Su.coal_all(s, p, Nat.add(k, x), r)):
  T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.Times{40n, T.V{4n}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{2n}}}}}, T.V{3n}}}, [], [s, p, x, r, k], Unit{}, {==})

def sand_in(+s: Nat, +p: Nat, +x: Nat, +r: Nat, +k: Nat) -> T.Le(Nat.add(Su.sand_all(s, p, x, r), Nat.mul(20n, k)), Su.sand_all(s, p, Nat.add(k, x), r)):
  T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{2n}}}}}, T.V{3n}}}, [], [s, p, x, r, k], Unit{}, {==})

def coal_still(+b0: Nat, +b1: Nat, +b2: Nat, +d: Nat, +a: T.Le(2161n, b0), +b: T.Le(b0, b1), +c: T.Le(b1, Nat.add(b2, d)), +few: T.Le(d, 4n)) -> T.Le(2157n, b2):
  T.lin(T.Claim{T.K{2157n}, T.V{2n}}, [T.Claim{T.K{2161n}, T.V{0n}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.K{4n}}], [b0, b1, b2, d], (a, (b, (c, (few, Unit{})))), {==})

def sand_still(+b0: Nat, +b1: Nat, +b2: Nat, +d: Nat, +a: T.Le(1181n, b0), +b: T.Le(b0, b1), +c: T.Le(b1, Nat.add(b2, d)), +few: T.Le(d, 4n)) -> T.Le(1177n, b2):
  T.lin(T.Claim{T.K{1177n}, T.V{2n}}, [T.Claim{T.K{1181n}, T.V{0n}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.K{4n}}], [b0, b1, b2, d], (a, (b, (c, (few, Unit{})))), {==})

def coal_first(+f: Da.Fix, +x: Da.Past, +h: Nat, +k: Nat, +fm: Da.Firm(f), +dn: Da.Dawn(f, x), y: M.Both(T.Le(1n+Nat.add(Nat.mul(5n, Da.coal_worth(f)), Nat.mul(k, Da.coal_worth(f))), Nat.add(Da.p_gc(x), Da.f_owed(f))), T.Le(10n, Nat.add(k, F.k_n(F.z_x(Da.p_z(x))))))) -> T.Le(2161n, Da.coal_of(Da.p_z(x))):
  (a, b) = y
  Fn.coal_lost(Da.p_b(x), Da.coal_of(Da.p_z(x)), F.k_n(F.z_x(Da.p_z(x))), k, Nat.mul(k, Da.coal_worth(f)), Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), h, Da.small_coal(Da.f_m(f), Da.f_owed(f), Da.firm_few(f, fm)), Da.dawn_coal_wait(f, x, dn), Da.some_or(k, Da.coal_worth(f)), Da.dawn_coal_top(f, x, dn), a, b)

def line_coal(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{}), +fm: Da.Firm(f), +dn: Da.Dawn(f, x), +w: Nat, +le: T.Le(Ff.dids(z), w), c: Gone(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), kc, hc, F.k_n(F.z_x(Da.p_z(x))))) -> Be.Line(coal_on(f, x), coal_on(f, Du.dusk(x, z, hc, hs)), Da.f_owed(f), Nat.mul(Da.f_m(f), w), coal_top(f)):
  match c:
    case Inl{+a}:
      Inl{line_kept(Da.f_m(f), 40n, Da.coal_of(Da.p_z(x)), kc, Da.coal_of(z), Ff.dids(z), w, Da.p_gc(x), Da.f_owed(f), hc, A.le_trans(Nat.add(Da.coal_of(Da.p_z(x)), Nat.mul(40n, kc)), Ff.e_cb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(Da.coal_of(z), Ff.dids(z)), came_in(Ff.coals(Da.p_z(x)), F.k_n(F.z_p(Da.p_z(x))), F.k_n(F.z_x(Da.p_z(x))), Ff.lefts(Da.p_z(x)), kc), Du.coal_base(f, x, hc, hs, kc, ks, z, fa)), a, le)}
    case Inr{+y}:
      Inr{line_full(Da.f_m(f), 40n, 2156n, Da.coal_of(z), hc, Da.firm_some(f, fm), M.fst({hc == Nat.mul(5n, Da.coal_worth(f)) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, Da.coal_worth(f)), Nat.mul(kc, Da.coal_worth(f))), Nat.add(Da.p_gc(x), Da.f_owed(f))), T.Le(10n, Nat.add(kc, F.k_n(F.z_x(Da.p_z(x)))))), y),
        coal_still(Da.coal_of(Da.p_z(x)), Ff.e_cb(Da.env(f, x, hc, hs, kc, ks)), Da.coal_of(z), Ff.dids(z), coal_first(f, x, hc, kc, fm, dn, M.snd({hc == Nat.mul(5n, Da.coal_worth(f)) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, Da.coal_worth(f)), Nat.mul(kc, Da.coal_worth(f))), Nat.add(Da.p_gc(x), Da.f_owed(f))), T.Le(10n, Nat.add(kc, F.k_n(F.z_x(Da.p_z(x)))))), y)),
          A.le_trans(Da.coal_of(Da.p_z(x)), Nat.add(Da.coal_of(Da.p_z(x)), Nat.mul(40n, kc)), Ff.e_cb(Da.env(f, x, hc, hs, kc, ks)), A.le_add_r(Da.coal_of(Da.p_z(x)), Nat.mul(40n, kc)), came_in(Ff.coals(Da.p_z(x)), F.k_n(F.z_p(Da.p_z(x))), F.k_n(F.z_x(Da.p_z(x))), Ff.lefts(Da.p_z(x)), kc)), Du.coal_base(f, x, hc, hs, kc, ks, z, fa), Du.dids_low(f, x, hc, hs, kc, ks, z, fa)))}

def sand_first(+f: Da.Fix, +x: Da.Past, +h: Nat, +k: Nat, +fm: Da.Firm(f), +dn: Da.Dawn(f, x), y: M.Both(T.Le(1n+Nat.add(Nat.mul(5n, Da.sand_worth(f)), Nat.mul(k, Da.sand_worth(f))), Nat.add(Da.p_gs(x), Da.f_owed(f))), T.Le(10n, Nat.add(k, F.k_n(F.z_y(Da.p_z(x))))))) -> T.Le(1181n, Da.sand_of(Da.p_z(x))):
  (a, b) = y
  Fn.sand_lost(Da.p_b(x), Da.sand_of(Da.p_z(x)), F.k_n(F.z_y(Da.p_z(x))), k, Nat.mul(k, Da.sand_worth(f)), Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), h, Da.small_sand(Da.f_m(f), Da.f_owed(f), Da.firm_few(f, fm)), Da.dawn_sand_wait(f, x, dn), Da.some_or(k, Da.sand_worth(f)), Da.dawn_sand_top(f, x, dn), a, b)

def line_sand(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{}), +fm: Da.Firm(f), +dn: Da.Dawn(f, x), +w: Nat, +le: T.Le(Ff.dids(z), w), c: Gone(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), ks, hs, F.k_n(F.z_y(Da.p_z(x))))) -> Be.Line(sand_on(f, x), sand_on(f, Du.dusk(x, z, hc, hs)), Da.f_owed(f), Nat.mul(Da.f_m(f), w), sand_top(f)):
  match c:
    case Inl{+a}:
      Inl{line_kept(Da.f_m(f), 20n, Da.sand_of(Da.p_z(x)), ks, Da.sand_of(z), Ff.dids(z), w, Da.p_gs(x), Da.f_owed(f), hs, A.le_trans(Nat.add(Da.sand_of(Da.p_z(x)), Nat.mul(20n, ks)), Ff.e_sb(Da.env(f, x, hc, hs, kc, ks)), Nat.add(Da.sand_of(z), Ff.dids(z)), sand_in(Ff.sands(Da.p_z(x)), F.k_n(F.z_q(Da.p_z(x))), F.k_n(F.z_y(Da.p_z(x))), Ff.lefts(Da.p_z(x)), ks), Du.sand_base(f, x, hc, hs, kc, ks, z, fa)), a, le)}
    case Inr{+y}:
      Inr{line_full(Da.f_m(f), 20n, 1176n, Da.sand_of(z), hs, Da.firm_some(f, fm), M.fst({hs == Nat.mul(5n, Da.sand_worth(f)) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, Da.sand_worth(f)), Nat.mul(ks, Da.sand_worth(f))), Nat.add(Da.p_gs(x), Da.f_owed(f))), T.Le(10n, Nat.add(ks, F.k_n(F.z_y(Da.p_z(x)))))), y),
        sand_still(Da.sand_of(Da.p_z(x)), Ff.e_sb(Da.env(f, x, hc, hs, kc, ks)), Da.sand_of(z), Ff.dids(z), sand_first(f, x, hs, ks, fm, dn, M.snd({hs == Nat.mul(5n, Da.sand_worth(f)) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, Da.sand_worth(f)), Nat.mul(ks, Da.sand_worth(f))), Nat.add(Da.p_gs(x), Da.f_owed(f))), T.Le(10n, Nat.add(ks, F.k_n(F.z_y(Da.p_z(x)))))), y)),
          A.le_trans(Da.sand_of(Da.p_z(x)), Nat.add(Da.sand_of(Da.p_z(x)), Nat.mul(20n, ks)), Ff.e_sb(Da.env(f, x, hc, hs, kc, ks)), A.le_add_r(Da.sand_of(Da.p_z(x)), Nat.mul(20n, ks)), sand_in(Ff.sands(Da.p_z(x)), F.k_n(F.z_q(Da.p_z(x))), F.k_n(F.z_y(Da.p_z(x))), Ff.lefts(Da.p_z(x)), ks)), Du.sand_base(f, x, hc, hs, kc, ks, z, fa), Du.dids_low(f, x, hc, hs, kc, ks, z, fa)))}

def reason_go(+m: Nat, +owed: Nat, +wk: Nat, +w: Nat, +cx: Nat, +sx: Nat, +hc: Nat, +hs: Nat, +le: T.Le(wk, w), +fit: T.Le(owed, Nat.mul(4n, m)), +bc: T.Le(hc, Nat.mul(5n, Nat.mul(m, 40n))), +bs: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), x: Su.Stall(4n, wk, cx, sx)) ->
    Be.Reason(owed, Nat.mul(m, w), Nat.add(Nat.mul(m, cx), hc), 1n+Nat.mul(m, 2356n), Nat.add(Nat.mul(m, sx), hs), 1n+Nat.mul(m, 1276n)):
  match x:
    case Inl{y}:
      Inl{all_work(m, owed, w, A.le_trans(4n, wk, w, y, le), fit)}
    case Inr{Inl{y}}:
      Inr{Inl{low_line(m, cx, hc, 40n, 2156n, y, bc)}}
    case Inr{Inr{y}}:
      Inr{Inr{low_line(m, sx, hs, 20n, 1176n, y, bs)}}

def stall_end(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> Su.Stall(4n, Ff.dids(z), Da.coal_of(z), Da.sand_of(z)):
  %Du.seen_a(f, x, hc, hs, kc, ks, z, fa) : Su.Stall(Nat.add(M.ones(_), Nat.add(1n, Nat.add(1n, 1n))), Ff.dids(z), Da.coal_of(z), Da.sand_of(z))
  %Du.seen_c(f, x, hc, hs, kc, ks, z, fa) : Su.Stall(Nat.add(M.ones(F.p_seen(F.z_a(z))), Nat.add(M.ones(_), Nat.add(1n, 1n))), Ff.dids(z), Da.coal_of(z), Da.sand_of(z))
  %Du.seen_d(f, x, hc, hs, kc, ks, z, fa) : Su.Stall(Nat.add(M.ones(F.p_seen(F.z_a(z))), Nat.add(M.ones(F.p_seen(F.z_c(z))), Nat.add(M.ones(_), 1n))), Ff.dids(z), Da.coal_of(z), Da.sand_of(z))
  %Du.seen_e(f, x, hc, hs, kc, ks, z, fa) : Su.Stall(Nat.add(M.ones(F.p_seen(F.z_a(z))), Nat.add(M.ones(F.p_seen(F.z_c(z))), Nat.add(M.ones(F.p_seen(F.z_d(z))), M.ones(_)))), Ff.dids(z), Da.coal_of(z), Da.sand_of(z))
  Ff.f_stall(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)

def reason_end(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{}), +fm: Da.Firm(f), +w: Nat, +le: T.Le(Ff.dids(z), w), +tc: T.Le(hc, Nat.mul(5n, Da.coal_worth(f))), +ts: T.Le(hs, Nat.mul(5n, Da.sand_worth(f)))) -> Be.Reason(Da.f_owed(f), Nat.mul(Da.f_m(f), w), coal_on(f, Du.dusk(x, z, hc, hs)), coal_top(f), sand_on(f, Du.dusk(x, z, hc, hs)), sand_top(f)):
  reason_go(Da.f_m(f), Da.f_owed(f), Ff.dids(z), w, Da.coal_of(z), Da.sand_of(z), hc, hs, le, Da.firm_few(f, fm), tc, ts, stall_end(f, x, hc, hs, kc, ks, z, fa))

# ---- The dials ----

def ones_most(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def is_nom(t: M.Timing) -> Bool:
  match t:
    case M.Nominal{}:
      True{}
    case M.Float{}:
      False{}

# The dial shows the work of a smelter.
def shows(+t: M.Timing, +p: F.Pot, h: Ff.Track(t, p)) -> T.Le(F.p_did(p), M.ones(U32.is_eq(F.p_prog(p), T.pace(t, F.p_from(p))))):
  match h:
    case Inl{y}:
      (a, b) = y
      A.le_trans(F.p_did(p), 0n, M.ones(U32.is_eq(F.p_prog(p), T.pace(t, F.p_from(p)))), A.le_of_eq(F.p_did(p), 0n, a), A.zero_le(M.ones(U32.is_eq(F.p_prog(p), T.pace(t, F.p_from(p))))))
    case Inr{y}:
      (a, y1) = y
      (b, c) = y1
      %Equal.sym(U32, F.p_prog(p), T.pace(t, F.p_from(p)), b) : T.Le(F.p_did(p), M.ones(U32.is_eq(_, T.pace(t, F.p_from(p)))))
      %Equal.sym(Bool, U32.is_eq(T.pace(t, F.p_from(p)), T.pace(t, F.p_from(p))), True{}, M.u32_same(T.pace(t, F.p_from(p)))) : T.Le(F.p_did(p), M.ones(_))
      A.le_of_eq(F.p_did(p), 1n, a)

# With the exact clock it shows no other.
def shows_nom(+p: F.Pot, +c: Cr.Craft(M.Nominal{}, F.p_left(p), F.p_prog(p)), h: Ff.Track(M.Nominal{}, p)) -> T.Le(M.ones(U32.is_eq(F.p_prog(p), T.pace(M.Nominal{}, F.p_from(p)))), F.p_did(p)):
  match h:
    case Inl{y}:
      (a, b) = y
      %b : T.Le(M.ones(U32.is_eq(F.p_prog(p), T.pace(M.Nominal{}, _))), F.p_did(p))
      %Equal.sym(Bool, U32.is_eq(F.p_prog(p), T.pace(M.Nominal{}, F.p_prog(p))), False{}, Cr.craft_still(F.p_left(p), F.p_prog(p), c)) : T.Le(M.ones(_), F.p_did(p))
      A.zero_le(F.p_did(p))
    case Inr{y}:
      (a, b) = y
      %Equal.sym(Nat, F.p_did(p), 1n, a) : T.Le(M.ones(U32.is_eq(F.p_prog(p), T.pace(M.Nominal{}, F.p_from(p)))), _)
      ones_most(U32.is_eq(F.p_prog(p), T.pace(M.Nominal{}, F.p_from(p))))

def shows_by(t: M.Timing, +p: F.Pot, +nom: {M.Nominal{} == t : M.Timing}, +h: Ff.PotOk(t, p)) -> T.Le(M.ones(U32.is_eq(F.p_prog(p), T.pace(t, F.p_from(p)))), F.p_did(p)):
  match t:
    case M.Nominal{}:
      shows_nom(p, Ff.pot_craft(M.Nominal{}, p, h), Ff.pot_track(M.Nominal{}, p, h))
    case M.Float{}:
      Empty.absurd(T.Le(M.ones(U32.is_eq(F.p_prog(p), T.pace(M.Float{}, F.p_from(p)))), F.p_did(p)), A.true_false(Equal.cong(M.Timing, Bool, y => is_nom(y), M.Nominal{}, M.Float{}, nom)))

def sum_up(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, +y: Nat, +z: Nat, +w: Nat, +p: T.Le(a, x), +q: T.Le(b, y), +r: T.Le(c, z), +s: T.Le(d, w)) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.add(x, Nat.add(y, Nat.add(z, Nat.add(w, 0n))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.K{0n}}}}}}, [T.Claim{T.V{0n}, T.V{4n}}, T.Claim{T.V{1n}, T.V{5n}}, T.Claim{T.V{2n}, T.V{6n}}, T.Claim{T.V{3n}, T.V{7n}}], [a, b, c, d, x, y, z, w], (p, (q, (r, (s, Unit{})))), {==})

def sum_down(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, +y: Nat, +z: Nat, +w: Nat, +p: T.Le(x, a), +q: T.Le(y, b), +r: T.Le(z, c), +s: T.Le(w, d)) -> T.Le(Nat.add(x, Nat.add(y, Nat.add(z, Nat.add(w, 0n)))), Nat.add(a, Nat.add(b, Nat.add(c, d)))):
  T.lin(T.Claim{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.K{0n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [T.Claim{T.V{4n}, T.V{0n}}, T.Claim{T.V{5n}, T.V{1n}}, T.Claim{T.V{6n}, T.V{2n}}, T.Claim{T.V{7n}, T.V{3n}}], [a, b, c, d, x, y, z, w], (p, (q, (r, (s, Unit{})))), {==})

# The work the dials show.
def counted(+t: M.Timing, +x: Da.Past, +z: F.Z) -> Nat:
  T.paced(t, [F.p_prog(F.z_a(Da.p_z(x))), F.p_prog(F.z_c(Da.p_z(x))), F.p_prog(F.z_d(Da.p_z(x))), F.p_prog(F.z_e(Da.p_z(x)))], [F.p_prog(F.z_a(z)), F.p_prog(F.z_c(z)), F.p_prog(F.z_d(z)), F.p_prog(F.z_e(z))])

def work_shown(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{})) -> T.Le(Ff.dids(z), counted(Da.f_t(f), x, z)):
  %Ff.f_from(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa) : T.Le(Ff.dids(z), T.paced(Da.f_t(f), _, [F.p_prog(F.z_a(z)), F.p_prog(F.z_c(z)), F.p_prog(F.z_d(z)), F.p_prog(F.z_e(z))]))
  sum_up(F.p_did(F.z_a(z)), F.p_did(F.z_c(z)), F.p_did(F.z_d(z)), F.p_did(F.z_e(z)), M.ones(U32.is_eq(F.p_prog(F.z_a(z)), T.pace(Da.f_t(f), F.p_from(F.z_a(z))))), M.ones(U32.is_eq(F.p_prog(F.z_c(z)), T.pace(Da.f_t(f), F.p_from(F.z_c(z))))), M.ones(U32.is_eq(F.p_prog(F.z_d(z)), T.pace(Da.f_t(f), F.p_from(F.z_d(z))))), M.ones(U32.is_eq(F.p_prog(F.z_e(z)), T.pace(Da.f_t(f), F.p_from(F.z_e(z))))), shows(Da.f_t(f), F.z_a(z), Ff.pot_track(Da.f_t(f), F.z_a(z), Ff.f_pa(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), shows(Da.f_t(f), F.z_c(z), Ff.pot_track(Da.f_t(f), F.z_c(z), Ff.f_pc(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), shows(Da.f_t(f), F.z_d(z), Ff.pot_track(Da.f_t(f), F.z_d(z), Ff.f_pd(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))), shows(Da.f_t(f), F.z_e(z), Ff.pot_track(Da.f_t(f), F.z_e(z), Ff.f_pe(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa))))

def work_nom(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, kc, ks), z, Nil{}), +nom: {M.Nominal{} == Da.f_t(f) : M.Timing}) -> T.Le(counted(Da.f_t(f), x, z), Ff.dids(z)):
  %Ff.f_from(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa) : T.Le(T.paced(Da.f_t(f), _, [F.p_prog(F.z_a(z)), F.p_prog(F.z_c(z)), F.p_prog(F.z_d(z)), F.p_prog(F.z_e(z))]), Ff.dids(z))
  sum_down(F.p_did(F.z_a(z)), F.p_did(F.z_c(z)), F.p_did(F.z_d(z)), F.p_did(F.z_e(z)), M.ones(U32.is_eq(F.p_prog(F.z_a(z)), T.pace(Da.f_t(f), F.p_from(F.z_a(z))))), M.ones(U32.is_eq(F.p_prog(F.z_c(z)), T.pace(Da.f_t(f), F.p_from(F.z_c(z))))), M.ones(U32.is_eq(F.p_prog(F.z_d(z)), T.pace(Da.f_t(f), F.p_from(F.z_d(z))))), M.ones(U32.is_eq(F.p_prog(F.z_e(z)), T.pace(Da.f_t(f), F.p_from(F.z_e(z))))), shows_by(Da.f_t(f), F.z_a(z), nom, Ff.f_pa(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)), shows_by(Da.f_t(f), F.z_c(z), nom, Ff.f_pc(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)), shows_by(Da.f_t(f), F.z_d(z), nom, Ff.f_pd(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)), shows_by(Da.f_t(f), F.z_e(z), nom, Ff.f_pe(Da.env(f, x, hc, hs, kc, ks), z, Nil{}, fa)))

def work_paid(+x: Da.Past, +z: F.Z, +hc: Nat, +hs: Nat) -> T.Le(Nat.add(Ff.dids(z), Da.p_h0(x)), Nat.add(Nat.mul(40n, F.z_sold(z)), Da.p_h0(Du.dusk(x, z, hc, hs)))):
  %A.add_comm(Da.p_h0(x), Ff.dids(z)) : T.Le(_, Nat.add(Nat.mul(40n, F.z_sold(z)), Da.p_h0(Du.dusk(x, z, hc, hs))))
  Du.paid(Nat.add(Da.p_h0(x), Ff.dids(z)), Nat.mul(40n, F.z_sold(z)), Du.sub_covers(Nat.add(Da.p_h0(x), Ff.dids(z)), Nat.mul(40n, F.z_sold(z)), Nat.is_le(Nat.mul(40n, F.z_sold(z)), Nat.add(Da.p_h0(x), Ff.dids(z))), {==}))
