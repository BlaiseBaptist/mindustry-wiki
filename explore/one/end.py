"""The end of model/OneAny.bend: from one tick to every arrival pattern. Run by gen.py."""
import os, re
HERE = os.path.dirname(os.path.abspath(__file__))
four=open(os.path.join(HERE, '..', '..', 'model', 'FourRuns.bend')).read()
a=four.index('def inv_rl('); b=four.index('def cn_start(')
op=four[a:b].replace('+u1: Nat, +u2: Nat','+u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat').replace('md, u1, u2, cc','md, u1, u2, g1, g2, cc')
a=four.index('# The start: 39 steps'); b=four.index('def ldial_emb(')
i0=four[a:b].replace('Inv(t, md, u1, u2, 39n','Inv(t, md, u1, u2, 0n, 0n, 39n')
i0=i0.replace('Nat.mul(md, 0n)','Nat.mul(md, 0n)')
GP='+gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat'
N='M.Nominal{}'
TKS='tock(t, ks, h, u)'
O1='owe(Nat.is_le(5n, l1_of(u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1)'
O2='owe(Nat.is_le(5n, l2_of(u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2)'
SUP='+h3: M.Yes(has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md)'
SA='h3, sup1, sup2, md1, kdmd'
def n(s): return s.replace('(t,','(%s,'%N)
s='''# ---- For ever ----

'''+op.rstrip()+'\n\n'+i0.rstrip()+'''

# What the inlets bring in a tick.
def b1_of(h: S.Haul) -> Bool:
  S.head_bool(S.brings_of(h))

def b2_of(h: S.Haul) -> Bool:
  S.head_bool(S.tail_bool(S.brings_of(h)))

# A tick of the short machine with these arrivals.
def tock(+t: M.Timing, +ks: +List<Which>, +h: S.Haul, +u: U) -> Tk:
  mtick(ks, gain_of(t), full_of(t), rb(b1_of(h)), rb(b2_of(h)), u)

# The work of the smelter in the ticks of w.
def works(w: +List<S.Haul>, +t: M.Timing, +ks: +List<Which>, +u: U) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+h, rest}:
      Nat.add(mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, u_of(tock(t, ks, h, u))), works(rest, t, ks, u_of(tock(t, ks, h, u))))

# The silicon in the ticks of w.
def sells(w: +List<S.Haul>, +t: M.Timing, +ks: +List<Which>, +u: U) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+h, rest}:
      Nat.add(dv(tock(t, ks, h, u)), sells(rest, t, ks, u_of(tock(t, ks, h, u))))

# Neither inlet ever owes a whole item.
def Owes(w: +List<S.Haul>, +t: M.Timing, +ks: +List<Which>, '''+GP+''', +g1: Nat, +g2: Nat, +u: U) -> Data:
  match w:
    case Nil{}:
      Unit
    case Con{+h, rest}:
      M.Both(Le(O1, gp1), M.Both(Le(O2, gp2),
        Owes(rest, t, ks, gn1, gp1, gn2, gp2, O1, O2, u_of(tock(t, ks, h, u)))))

# ---- What the count says about an inlet with nothing at hand ----

def l1_mt3(st: St, +lv1: Nat, +lv2: Nat, +ct1: Nat, +ct2: Nat, +now: Nat, +fault: Bool) -> {l1_of(u_of(mt3(st, lv1, lv2, ct1, ct2, now, fault))) == lv1 : Nat}:
  match st:
    case St{z, done, todo, sold, lost}:
      {==}

def l2_mt3(st: St, +lv1: Nat, +lv2: Nat, +ct1: Nat, +ct2: Nat, +now: Nat, +fault: Bool) -> {l2_of(u_of(mt3(st, lv1, lv2, ct1, ct2, now, fault))) == lv2 : Nat}:
  match st:
    case St{z, done, todo, sold, lost}:
      {==}

def l1_mt2(f2: Fd, +lv1: Nat, +ct1: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) ->
    {l1_of(u_of(mt2(f2, lv1, ct1, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, t, now, fault))) == lv1 : Nat}:
  match f2:
    case Fd{+level, +count, +b2, +n2, +todo}:
      l1_mt3(mrun(32n, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, ct1, count, now, fault)

def l2_mt1(f1: Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) ->
    {l2_of(u_of(mt1(f1, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, rb(False{}), 0n, t, now, fault))) == 0n : Nat}:
  match f1:
    case Fd{+level, +count, +b1, +n1, +todo}:
      l2_mt3(mrun(32n, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), level, 0n, count, 0n, now, fault)

def low1(came: Bool, u: U, +ks: +List<Which>, +g: U32, +fu: U32, +r2: R.Rate, +gn: Nat, +gp: Nat, +g1: Nat,
  +ow: Le(owe(Nat.is_le(5n, l1_of(u_of(mtick(ks, g, fu, rb(came), r2, u)))), gn, gp, came, g1), gp)) -> Low(Nat.add(M.ones(came), l1_of(u)), 1n+gp, owe(False{}, gn, gp, came, g1)):
  match came:
    case True{}:
      Unit{}
    case False{}:
      match u:
        case U{Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}, +order, l1, +l2, +clock, +warm, +fault}:
          match l1:
            case 1n+l:
              Unit{}
            case 0n:
              +e = {l1_mt2(mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, order), 0n, 0n, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, B.tick_of(B.later(clock), warm), B.later(clock), fault) :
                {l1_of(u_of(mtick(ks, g, fu, rb(False{}), r2, U{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, 0n, l2, clock, warm, fault}))) == 0n : Nat}}
              (%e : Le(owe(Nat.is_le(5n, _), gn, gp, False{}, g1), gp); ow)

def low2(came: Bool, u: U, +ks: +List<Which>, +g: U32, +fu: U32, +r1: R.Rate, +gn: Nat, +gp: Nat, +g2: Nat,
  +ow: Le(owe(Nat.is_le(5n, l2_of(u_of(mtick(ks, g, fu, r1, rb(came), u)))), gn, gp, came, g2), gp)) -> Low(Nat.add(M.ones(came), l2_of(u)), 1n+gp, owe(False{}, gn, gp, came, g2)):
  match came:
    case True{}:
      Unit{}
    case False{}:
      match u:
        case U{Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}, +order, +l1, l2, +clock, +warm, +fault}:
          match l2:
            case 1n+l:
              Unit{}
            case 0n:
              +e = {l2_mt1(mfill(1n, U32.is_le(M.gap(), lo1), R.num(r1), R.den(r1), l1, b1, n1, order), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, B.tick_of(B.later(clock), warm), B.later(clock), fault) :
                {l2_of(u_of(mtick(ks, g, fu, r1, rb(False{}), U{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, 0n, clock, warm, fault}))) == 0n : Nat}}
              (%e : Le(owe(Nat.is_le(5n, _), gn, gp, False{}, g2), gp); ow)

# ---- From tick to tick ----

# Post without opening the tick's result.
def Next(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, +c1: Bool, +c2: Bool, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U, +k: Tk) -> Data:
  Sigma<&2, &2, Nat, cc2 => Sigma<&2, &2, Nat, sg2 => Sigma<&2, &2, Nat, rc2 => M.Both(Inv(t, md, 1n+gp1, 1n+gp2, owe(Nat.is_le(5n, l1_of(u_of(k))), gn1, gp1, c1, g1), owe(Nat.is_le(5n, l2_of(u_of(k))), gn2, gp2, c2, g2), cc2, sg2, rc2, u_of(k)),
    M.Both(Le(Nat.add(Nat.add(kd, rc), Nat.mul(md, sg2)), Nat.add(Nat.add(Nat.mul(md, mw(t, ks, rb(c1), rb(c2), u, u_of(k))), Nat.mul(md, sg)), rc2)),
      SlT(t, mw(t, ks, rb(c1), rb(c2), u, u_of(k)), usz(u), usz(u_of(k)), cc, cc2, dv(k))))>>>

def next_of(k: Tk, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, +c1: Bool, +c2: Bool, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U,
  +post: Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, k)) -> Next(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, k):
  match k:
    case Tk{+v, +sold, +coal, +sand}:
      post

def goes(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, +h: S.Haul, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U, '''+SUP+''',
  +w1: Le(O1, gp1), +w2: Le(O2, gp2), +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u)) -> Next(t, kd, md, ks, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, tock(t, ks, h, u)):
  next_of(tock(t, ks, h, u), t, kd, md, ks, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u,
    keep(t, kd, md, ks, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, '''+SA+''',
      low1(b1_of(h), u, ks, gain_of(t), full_of(t), rb(b2_of(h)), gn1, gp1, g1, w1), low2(b2_of(h), u, ks, gain_of(t), full_of(t), rb(b1_of(h)), gn2, gp2, g2, w2), inv))

def Step(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U) -> Data:
  match w:
    case Nil{}:
      Unit
    case Con{+h, rest}:
      Next(t, kd, md, ks, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, tock(t, ks, h, u))

def step_of_w(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U, '''+SUP+''',
  +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u), +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u)) -> Step(w, t, kd, md, ks, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u):
  match w:
    case Nil{}:
      Unit{}
    case Con{+h, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      goes(t, kd, md, ks, h, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, '''+SA+''', w1, w2, inv)

# The smelter falls behind the demand by no more than the allowance, whatever comes.
def beh(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U, '''+SUP+''',
  +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u), +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u), +st: Step(w, t, kd, md, ks, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u)) ->
    Le(Nat.add(Nat.mul(kd, S.ticks(w)), rc), Nat.add(Nat.add(Nat.mul(md, works(w, t, ks, u)), Nat.mul(md, sg)), md)):
  match w:
    case Nil{}:
      @lin{{k0 + rc <= m0 + msg + md ||| k0 <= 0 :: A.le_of_eq(Nat.mul(kd, 0n), 0n, A.mul_zero(kd)) ||| 1 + rc <= md :: inv_rl(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv) ||| k0 := Nat.mul(kd, 0n) ||| m0 := Nat.mul(md, 0n) ||| msg := Nat.mul(md, sg)}}
    case Con{+h, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      (+cc2, +x0) = st
      (+sg2, +x1) = x0
      (+rc2, +x2) = x1
      (+inv2, +x3) = x2
      (+acc, +slt) = x3
      @lin{{kp1 + rc <= mwm + msg + md ||| kp1 <= kd + kp :: A.le_of_eq(Nat.mul(kd, 1n+S.ticks(rest)), Nat.add(kd, Nat.mul(kd, S.ticks(rest))), A.mul_succ(kd, S.ticks(rest)))
        ||| mw_ + mM <= mwm :: A.le_of_eq(Nat.add(Nat.mul(md, WW), Nat.mul(md, WR)), Nat.mul(md, Nat.add(WW, WR)), Equal.sym(Nat, Nat.mul(md, Nat.add(WW, WR)), Nat.add(Nat.mul(md, WW), Nat.mul(md, WR)), A.mul_add(md, WW, WR)))
        ||| kd + rc + msg2 <= mw_ + msg + rc2 :: acc
        ||| kp + rc2 <= mM + msg2 + md :: beh(rest, t, kd, md, ks, gn1, gp1, gn2, gp2, O1, O2, cc2, sg2, rc2, u_of(tock(t, ks, h, u)), '''+SA+''', inv2, ow2, step_of_w(rest, t, kd, md, ks, gn1, gp1, gn2, gp2, O1, O2, cc2, sg2, rc2, u_of(tock(t, ks, h, u)), '''+SA+''', inv2, ow2))
        ||| kp1 := Nat.mul(kd, 1n+S.ticks(rest)) ||| kp := Nat.mul(kd, S.ticks(rest)) ||| msg := Nat.mul(md, sg) ||| msg2 := Nat.mul(md, sg2) ||| mw_ := Nat.mul(md, WW) ||| mM := Nat.mul(md, WR) ||| mwm := Nat.mul(md, Nat.add(WW, WR))}}

# Under Nominal every 40 steps of work become a silicon, but for the craft in progress and the item on the outlet.
def sel(w: +List<S.Haul>, +kd: Nat, +md: Nat, +ks: +List<Which>, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U, '''+SUP+''',
  +inv: Inv(NOM, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u), +ow: Owes(w, NOM, ks, gn1, gp1, gn2, gp2, g1, g2, u), +st: Step(w, NOM, kd, md, ks, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u)) ->
    Le(Nat.add(works(w, NOM, ks, u), Nat.mul(40n, usz(u))), Nat.add(Nat.add(Nat.mul(40n, sells(w, NOM, ks, u)), 40n), cc)):
  match w:
    case Nil{}:
      @lin{{0 + 40*zu <= 0 + 40 + cc ||| zu <= 1 :: inv_sz(u, NOM, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv) ||| zu := usz(u)}}
    case Con{+h, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      (+cc2, +x0) = st
      (+sg2, +x1) = x0
      (+rc2, +x2) = x1
      (+inv2, +x3) = x2
      (+acc, +slt) = x3
      @lin{{w0 + ww + 40*zu <= 40*(d0 + ss) + 40 + cc ||| w0 + 40*zu + cc2 <= 40*d0 + 40*zv + cc :: slt
        ||| ww + 40*zv <= 40*ss + 40 + cc2 :: sel(rest, kd, md, ks, gn1, gp1, gn2, gp2, NO1, NO2, cc2, sg2, rc2, NU, '''+SA+''', inv2, ow2, step_of_w(rest, NOM, kd, md, ks, gn1, gp1, gn2, gp2, NO1, NO2, cc2, sg2, rc2, NU, '''+SA+''', inv2, ow2))
        ||| w0 := mw(NOM, ks, rb(b1_of(h)), rb(b2_of(h)), u, NU) ||| ww := works(rest, NOM, ks, NU) ||| zu := usz(u) ||| zv := usz(NU) ||| d0 := dv(tock(NOM, ks, h, u)) ||| ss := sells(rest, NOM, ks, NU)}}

# ---- The model and the short machine, with arrivals ----

def plant_of(+g: U32, +fu: U32, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate) -> B.Plant:
  B.Plant{parts(g, fu, ways(ks)), feeds2(q1, q2)}

def run_of(+t: M.Timing, +ks: +List<Which>, +h: S.Haul, +u: U) -> Run:
  Run{Env{ks, gain_of(t), full_of(t), rb(b1_of(h)), rb(b2_of(h))}, u}

def after_eq(+t: M.Timing, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate, +h: S.Haul, +u: U) ->
    {S.after(PL, h, state(u)) == state(u_of(tock(t, ks, h, u))) : B.State}:
  %Equal.sym(B.Live, B.step(emb(run_of(t, ks, h, u))), emb(mstep(run_of(t, ks, h, u))), step_eq(run_of(t, ks, h, u))) : {B.live_state(_) == state(u_of(tock(t, ks, h, u))) : B.State}
  {==}

def gain_work(w: +List<S.Haul>, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate, +u: U) ->
    {S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, FPL, state(u)) == works(w, M.Float{}, ks, u) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      %Equal.sym(B.State, S.after(FPL, h, state(u)), state(FU), after_eq(M.Float{}, ks, q1, q2, h, u)) :
        {Nat.add(H.labour_in(~M.Float{}, emb(run_of(M.Float{}, ks, h, u))), S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), rest, FPL, _)) == works(Con{h, rest}, M.Float{}, ks, u) : Nat}
      %Equal.sym(Nat, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), rest, FPL, state(FU)), works(rest, M.Float{}, ks, FU), gain_work(rest, ks, q1, q2, FU)) :
        {Nat.add(H.labour_in(~M.Float{}, emb(run_of(M.Float{}, ks, h, u))), _) == works(Con{h, rest}, M.Float{}, ks, u) : Nat}
      %Equal.sym(Nat, H.labour_in(~M.Float{}, emb(run_of(M.Float{}, ks, h, u))), T.between(M.Float{}, mdial(run_of(M.Float{}, ks, h, u)), mdial(mstep(run_of(M.Float{}, ks, h, u)))), lab_eq_F(run_of(M.Float{}, ks, h, u))) :
        {Nat.add(_, works(rest, M.Float{}, ks, FU)) == works(Con{h, rest}, M.Float{}, ks, u) : Nat}
      {==}

def gain_sil(w: +List<S.Haul>, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate, +u: U) ->
    {S.gained(~B.silicon, w, NPL, state(u)) == sells(w, NOM, ks, u) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      %Equal.sym(B.State, S.after(NPL, h, state(u)), state(NU), after_eq(NOM, ks, q1, q2, h, u)) :
        {Nat.add(B.silicon(emb(run_of(NOM, ks, h, u))), S.gained(~B.silicon, rest, NPL, _)) == sells(Con{h, rest}, NOM, ks, u) : Nat}
      %Equal.sym(Nat, S.gained(~B.silicon, rest, NPL, state(NU)), sells(rest, NOM, ks, NU), gain_sil(rest, ks, q1, q2, NU)) :
        {Nat.add(B.silicon(emb(run_of(NOM, ks, h, u))), _) == sells(Con{h, rest}, NOM, ks, u) : Nat}
      %Equal.sym(Nat, B.silicon(emb(run_of(NOM, ks, h, u))), dv(tock(NOM, ks, h, u)), sil_eq(ks, gain_of(NOM), full_of(NOM), rb(b1_of(h)), rb(b2_of(h)), u)) :
        {Nat.add(_, sells(rest, NOM, ks, NU)) == sells(Con{h, rest}, NOM, ks, u) : Nat}
      {==}

# ---- The guarantee on the short machine ----

def look1(h: S.Haul, v: U) -> {S.look(0n, h, state(v)) == S.Seen{b1_of(h), Nat.is_le(5n, l1_of(v))} : S.Seen}:
  match h:
    case S.Haul{bs}:
      match bs:
        case Nil{}:
          match v:
            case U{z, order, l1, l2, clock, warm, fault}:
              {==}
        case Con{b, r}:
          match v:
            case U{z, order, l1, l2, clock, warm, fault}:
              {==}

def look2(h: S.Haul, v: U) -> {S.look(1n, h, state(v)) == S.Seen{b2_of(h), Nat.is_le(5n, l2_of(v))} : S.Seen}:
  match h:
    case S.Haul{bs}:
      match bs:
        case Nil{}:
          match v:
            case U{z, order, l1, l2, clock, warm, fault}:
              {==}
        case Con{b, Nil{}}:
          match v:
            case U{z, order, l1, l2, clock, warm, fault}:
              {==}
        case Con{b, Con{b2, r}}:
          match v:
            case U{z, order, l1, l2, clock, warm, fault}:
              {==}

LOGS
def owes_of(w: +List<S.Haul>, +t: M.Timing, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate, '''+GP+''', +g1: Nat, +g2: Nat, +u: U,
  +e1: M.Yes(S.settles(S.seen(w, 0n, PL, state(u)), R.Rate{gn1, gp1}, g1)), +e2: M.Yes(S.settles(S.seen(w, 1n, PL, state(u)), R.Rate{gn2, gp2}, g2))) ->
    Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u):
  match w:
    case Nil{}:
      Unit{}
    case Con{+h, +rest}:
      +d1 = {(%log1(t, ks, q1, q2, h, rest, u) : M.Yes(S.settles(_, R.Rate{gn1, gp1}, g1)); e1) : M.Yes(Nat.is_le(O1, gp1) && S.settles(S.seen(rest, 0n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, O1))}
      +d2 = {(%log2(t, ks, q1, q2, h, rest, u) : M.Yes(S.settles(_, R.Rate{gn2, gp2}, g2)); e2) : M.Yes(Nat.is_le(O2, gp2) && S.settles(S.seen(rest, 1n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, O2))}
      (M.left(Nat.is_le(O1, gp1), S.settles(S.seen(rest, 0n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, O1), d1),
        (M.left(Nat.is_le(O2, gp2), S.settles(S.seen(rest, 1n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, O2), d2),
          owes_of(rest, t, ks, q1, q2, gn1, gp1, gn2, gp2, O1, O2, u_of(tock(t, ks, h, u)),
            M.right(Nat.is_le(O1, gp1), S.settles(S.seen(rest, 0n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, O1), d1),
            M.right(Nat.is_le(O2, gp2), S.settles(S.seen(rest, 1n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, O2), d2))))

# Fair can be used once only, so the two counts are read off it by cases.
def both_settle(a: Bool, b: Bool, +r1: R.Rate, +r2: R.Rate, +w: +List<S.Haul>, +m: B.Plant, +s: B.State,
  +e1: {S.settles(S.seen(w, 0n, m, s), r1, 0n) == a : Bool}, +e2: {S.settles(S.seen(w, 1n, m, s), r2, 0n) == b : Bool}, fair: S.Fair([r1, r2], w, m, s)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a:
    case False{}:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b)), S.broke_never(r1, S.seen(w, 0n, m, s), e1, fair(0n)))
    case True{}:
      match b:
        case False{}:
          Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), S.broke_never(r2, S.seen(w, 1n, m, s), e2, fair(1n)))
        case True{}:
          ({==}, {==})

def owes_fair(+w: +List<S.Haul>, +t: M.Timing, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate, '''+GP+''', +u: U, fair: S.Fair([R.Rate{gn1, gp1}, R.Rate{gn2, gp2}], w, PL, state(u))) ->
    Owes(w, t, ks, gn1, gp1, gn2, gp2, 0n, 0n, u):
  +e = {both_settle(SET1, SET2, R.Rate{gn1, gp1}, R.Rate{gn2, gp2}, w, PL, state(u), {==}, {==}, fair) : M.Both(M.Yes(SET1), M.Yes(SET2))}
  owes_of(w, t, ks, q1, q2, gn1, gp1, gn2, gp2, 0n, 0n, u, T.first(M.Yes(SET1), M.Yes(SET2), e), T.second(M.Yes(SET1), M.Yes(SET2), e))

# ---- From the start of the print ----

def beh0(+w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, '''+GP+''', '''+SUP+''', +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, 0n, 0n, u0())) ->
    Le(Nat.mul(kd, S.ticks(w)), Nat.add(Nat.mul(md, works(w, t, ks, u0())), Nat.mul(71n, md))):
  @lin{{kt <= mm + 71*md ||| kt + 0 <= mm + m70 + md :: beh(w, t, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, u0(), '''+SA+''', inv0(t, md, 1n+gp1, 1n+gp2, md1), ow, step_of_w(w, t, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, u0(), '''+SA+''', inv0(t, md, 1n+gp1, 1n+gp2, md1), ow))
    ||| m70 <= 70*md :: A.le_of_eq(Nat.mul(md, 70n), Nat.mul(70n, md), A.mul_comm(md, 70n)) ||| kt := Nat.mul(kd, S.ticks(w)) ||| mm := Nat.mul(md, works(w, t, ks, u0())) ||| m70 := Nat.mul(md, 70n)}}

def sel0(+w: +List<S.Haul>, +kd: Nat, +md: Nat, +ks: +List<Which>, '''+GP+''', '''+SUP+''', +ow: Owes(w, NOM, ks, gn1, gp1, gn2, gp2, 0n, 0n, u0())) ->
    Le(works(w, NOM, ks, u0()), Nat.add(Nat.mul(40n, sells(w, NOM, ks, u0())), 79n)):
  @lin{{ww <= 40*ss + 79 ||| ww + 0 <= 40*ss + 40 + 39 :: sel(w, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, u0(), '''+SA+''', inv0(NOM, md, 1n+gp1, 1n+gp2, md1), ow, step_of_w(w, NOM, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, u0(), '''+SA+''', inv0(NOM, md, 1n+gp1, 1n+gp2, md1), ow))
    ||| ww := works(w, NOM, ks, u0()) ||| ss := sells(w, NOM, ks, u0())}}
'''
log=''
for k in '12':
  i=str(int(k)-1)
  log+='''def log%s(+t: M.Timing, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +u: U) ->
    {S.seen(Con{h, rest}, %sn, PL, state(u)) == S.Seen{b%s_of(h), Nat.is_le(5n, l%s_of(u_of(tock(t, ks, h, u))))} <> S.seen(rest, %sn, PL, state(u_of(tock(t, ks, h, u)))) : +List<S.Seen>}:
  %%Equal.sym(B.State, S.after(PL, h, state(u)), state(u_of(tock(t, ks, h, u))), after_eq(t, ks, q1, q2, h, u)) :
    {S.look(%sn, h, _) <> S.seen(rest, %sn, PL, _) == S.Seen{b%s_of(h), Nat.is_le(5n, l%s_of(u_of(tock(t, ks, h, u))))} <> S.seen(rest, %sn, PL, state(u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  %%Equal.sym(S.Seen, S.look(%sn, h, state(u_of(tock(t, ks, h, u)))), S.Seen{b%s_of(h), Nat.is_le(5n, l%s_of(u_of(tock(t, ks, h, u))))}, look%s(h, u_of(tock(t, ks, h, u)))) :
    {_ <> S.seen(rest, %sn, PL, state(u_of(tock(t, ks, h, u)))) == S.Seen{b%s_of(h), Nat.is_le(5n, l%s_of(u_of(tock(t, ks, h, u))))} <> S.seen(rest, %sn, PL, state(u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  {==}

''' % (k,i,k,k,i, i,i,k,k,i, i,k,k,k, i,k,k,i)
s=s.replace('LOGS\n',log)
W='mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, u_of(tock(t, ks, h, u)))'
for x,y in (('WW',W),('WR','works(rest, t, ks, u_of(tock(t, ks, h, u)))'),('NO1',n(O1)),('NO2',n(O2)),('NU','u_of(tock(%s, ks, h, u))'%N),('FU','u_of(tock(M.Float{}, ks, h, u))'),
  ('SET1','S.settles(S.seen(w, 0n, PL, state(u)), R.Rate{gn1, gp1}, 0n)'),('SET2','S.settles(S.seen(w, 1n, PL, state(u)), R.Rate{gn2, gp2}, 0n)'),
  ('FPL','plant_of(gain_of(M.Float{}), full_of(M.Float{}), ks, q1, q2)'),('NPL','plant_of(gain_of(%s), full_of(%s), ks, q1, q2)'%(N,N)),('PL','plant_of(gain_of(t), full_of(t), ks, q1, q2)'),('NOM',N),('O1',O1),('O2',O2)):
  s=re.sub(r'\b%s\b'%x,lambda m:y,s)
s+=open(os.path.join(HERE, 'claim.bend')).read()
text = s
