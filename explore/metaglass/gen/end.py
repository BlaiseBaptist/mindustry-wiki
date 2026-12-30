"""The end of the 4x2 with one kiln: from one tick to every arrival pattern, after OneAny.bend. Run by gen_any.py."""
import os, re
HERE = os.path.dirname(os.path.abspath(__file__))
four=open(os.path.join(HERE, '..', '..', '..', 'model', 'FourRuns.bend')).read()
a=four.index('def inv_rl('); b=four.index('def cn_start(')
op=four[a:b].replace('+u1: Nat, +u2: Nat','+u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat').replace('md, u1, u2, cc','md, u1, u2, g1, g2, cc')
op='''# Between two ticks the outlet holds one item at most.
def o3_sz(b: Pos, +d3: Nat, +lo: U32, +cc: Nat, +o3: Out3(b, d3, lo, cc, 0n, 0n)) -> Le(sz(b), 1n):
  match b:
    case P0{}:
      {==}
    case P1{p}:
      {==}
    case P2{+p, +q}:
      (+ip, +x0) = o3
      (+pp, +x1) = x0
      (+q0, +x2) = x1
      (+v1, +x3) = x2
      Empty.absurd(Le(2n, 1n), M.clash(v1))
    case P3{+p, +q, +r}:
      Empty.absurd(Le(3n, 1n), o3)

'''+op
i0='''def clk0(t: M.Timing) -> Clk(t, 29n, 0):
  match t:
    case M.Float{}:
      ({==}, ({==}, {==}))
    case M.Nominal{}:
      ({==}, {==})

def cn_start() -> Cn([0n, 1n, 2n, 3n, 5n, 6n, 7n], Nil{}, 0n, 0n, 0n):
  ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))))))

# The start: 29 steps of the first craft left, an allowance of 60, feeds a full interval away.
def inv0(t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +md1: Le(1n, md)) -> Inv(t, md, u1, u2, 0n, 0n, 29n, 60n, 0n, u0()):
  (30n, (30n, (D0{}, (D0{}, (0n, (@lin{{89 + 30 <= 29 + 60 + 30*(0 + 0 + 1)}}, ({==}, ({==}, (KS(u1), (@lin{{89 + 30 <= 29 + 60 + 30*(0 + 0 + 1)}}, ({==}, ({==}, (KS(u2), (({==}, {==}), ({==}, (clk0(t), (md1, ({==}, cn_start()))))))))))))))))))
'''
i0=re.sub(r'KS\((u.)\)', r'@lin{{30*mu + 0 <= 30*mz + mup ||| 30*mu <= mup :: A.le_of_eq(Nat.mul(30n, Nat.mul(md, \1)), Nat.mul(Nat.mul(md, \1), 30n), A.mul_comm(30n, Nat.mul(md, \1))) ||| mu := Nat.mul(md, \1) ||| mz := Nat.mul(md, 0n) ||| mup := Nat.mul(Nat.mul(md, \1), 30n)}}', i0)
GP='+gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat'
TKS='tock(t, ks, h, u)'
O1='owe(Nat.is_le(5n, l1_of(u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1)'
O2='owe(Nat.is_le(5n, l2_of(u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2)'
SUP='+h3: M.Yes(has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(30n, Nat.mul(md, gn1))), +sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(30n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md)'
SA='h3, sup1, sup2, md1, kdmd'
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

# What a tick delivers.
def dv(k: Tk) -> Nat:
  match k:
    case Tk{+u, sold}:
      M.deliver(fault_of(u), sold)

# The metaglass in the ticks of w.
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

def l1_mt3(st: St, +lv1: Nat, +lv2: Nat, +now: Nat, +fault: Bool) -> {l1_of(u_of(mt3(st, lv1, lv2, now, fault))) == lv1 : Nat}:
  match st:
    case St{z, done, todo, sold, lost}:
      {==}

def l2_mt3(st: St, +lv1: Nat, +lv2: Nat, +now: Nat, +fault: Bool) -> {l2_of(u_of(mt3(st, lv1, lv2, now, fault))) == lv2 : Nat}:
  match st:
    case St{z, done, todo, sold, lost}:
      {==}

def l1_mt2(f2: Fd, +lv1: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) ->
    {l1_of(u_of(mt2(f2, lv1, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, t, now, fault))) == lv1 : Nat}:
  match f2:
    case Fd{+level, +count, +b2, +n2, +todo}:
      l1_mt3(mrun(32n, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, now, fault)

def l2_mt1(f1: Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) ->
    {l2_of(u_of(mt1(f1, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, rb(False{}), 0n, t, now, fault))) == 0n : Nat}:
  match f1:
    case Fd{+level, +count, +b1, +n1, +todo}:
      l2_mt3(mrun(32n, ks, g, fu, t, St{Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), level, 0n, now, fault)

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
              +e = {l1_mt2(mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, order), 0n, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, B.tick_of(B.later(clock), warm), B.later(clock), fault) :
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
def Next(+t: M.Timing, +kd: Nat, +md: Nat, +c1: Bool, +c2: Bool, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U, +k: Tk) -> Data:
  Sigma<&2, &2, Nat, cc2 => Sigma<&2, &2, Nat, sg2 => Sigma<&2, &2, Nat, rc2 => M.Both(Inv(t, md, 1n+gp1, 1n+gp2, owe(Nat.is_le(5n, l1_of(u_of(k))), gn1, gp1, c1, g1), owe(Nat.is_le(5n, l2_of(u_of(k))), gn2, gp2, c2, g2), cc2, sg2, rc2, u_of(k)),
    Paid(kd, md, rc, rc2, Nat.mul(30n, usz(u)), Nat.add(sg2, cc2), Nat.mul(30n, dv(k)), Nat.mul(30n, usz(u_of(k))), Nat.add(sg, cc)))>>>

def next_of(k: Tk, +t: M.Timing, +kd: Nat, +md: Nat, +c1: Bool, +c2: Bool, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U,
  +post: Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, k)) -> Next(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, k):
  match k:
    case Tk{+v, +sold}:
      post

def goes(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, +h: S.Haul, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U, '''+SUP+''',
  +w1: Le(O1, gp1), +w2: Le(O2, gp2), +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u)) -> Next(t, kd, md, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, tock(t, ks, h, u)):
  next_of(tock(t, ks, h, u), t, kd, md, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u,
    keep(t, kd, md, ks, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, '''+SA+''',
      low1(b1_of(h), u, ks, gain_of(t), full_of(t), rb(b2_of(h)), gn1, gp1, g1, w1), low2(b2_of(h), u, ks, gain_of(t), full_of(t), rb(b1_of(h)), gn2, gp2, g2, w2), inv))

def Step(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U) -> Data:
  match w:
    case Nil{}:
      Unit
    case Con{+h, rest}:
      Next(t, kd, md, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, tock(t, ks, h, u))

def step_of_w(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U, '''+SUP+''',
  +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u), +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u)) -> Step(w, t, kd, md, ks, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u):
  match w:
    case Nil{}:
      Unit{}
    case Con{+h, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      goes(t, kd, md, ks, h, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, '''+SA+''', w1, w2, inv)

def two_mul(+md: Nat, +x: Nat, +y: Nat) -> Le(Nat.add(Nat.mul(md, Nat.mul(30n, x)), Nat.mul(md, Nat.mul(30n, y))), Nat.mul(md, Nat.mul(30n, Nat.add(x, y)))):
  A.le_trans(Nat.add(Nat.mul(md, Nat.mul(30n, x)), Nat.mul(md, Nat.mul(30n, y))), Nat.mul(md, Nat.add(Nat.mul(30n, x), Nat.mul(30n, y))), Nat.mul(md, Nat.mul(30n, Nat.add(x, y))),
    A.le_of_eq(Nat.add(Nat.mul(md, Nat.mul(30n, x)), Nat.mul(md, Nat.mul(30n, y))), Nat.mul(md, Nat.add(Nat.mul(30n, x), Nat.mul(30n, y))), Equal.sym(Nat, Nat.mul(md, Nat.add(Nat.mul(30n, x), Nat.mul(30n, y))), Nat.add(Nat.mul(md, Nat.mul(30n, x)), Nat.mul(md, Nat.mul(30n, y))), A.mul_add(md, Nat.mul(30n, x), Nat.mul(30n, y)))),
    A.mul_le_mul_l(md, Nat.add(Nat.mul(30n, x), Nat.mul(30n, y)), Nat.mul(30n, Nat.add(x, y)), @lin{{30*x + 30*y <= 30*(x + y)}}))

# What is delivered falls behind the demand by no more than the allowance, the craft in progress and the item on
# the outlet, whatever comes. The same for both timings.
def beh(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, '''+GP+''', +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U, '''+SUP+''',
  +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u), +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u), +st: Step(w, t, kd, md, ks, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u)) ->
    Le(Nat.add(Nat.add(Nat.mul(kd, S.ticks(w)), rc), Nat.mul(md, Nat.mul(30n, usz(u)))), Nat.add(Nat.add(Nat.mul(md, Nat.mul(30n, sells(w, t, ks, u))), Nat.mul(md, Nat.add(sg, cc))), Nat.mul(31n, md))):
  match w:
    case Nil{}:
      @lin{{k0 + rc + mz <= m0 + msg + 31*md ||| k0 <= 0 :: A.le_of_eq(Nat.mul(kd, 0n), 0n, A.mul_zero(kd)) ||| 1 + rc <= md :: inv_rl(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv)
        ||| mz <= m30 :: A.mul_le_mul_l(md, Nat.mul(30n, usz(u)), 30n, @lin{{30*z <= 30 ||| z <= 1 :: inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv) ||| z := usz(u)}}) ||| m30 <= 30*md :: A.le_of_eq(Nat.mul(md, 30n), Nat.mul(30n, md), A.mul_comm(md, 30n))
        ||| k0 := Nat.mul(kd, 0n) ||| m0 := Nat.mul(md, Nat.mul(30n, 0n)) ||| msg := Nat.mul(md, Nat.add(sg, cc)) ||| mz := Nat.mul(md, Nat.mul(30n, usz(u))) ||| m30 := Nat.mul(md, 30n)}}
    case Con{+h, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      (+cc2, +x0) = st
      (+sg2, +x1) = x0
      (+rc2, +x2) = x1
      (+inv2, +acc) = x2
      @lin{{kp1 + rc + mz <= mxs + msg + 31*md ||| kp1 <= kd + kp :: A.le_of_eq(Nat.mul(kd, 1n+S.ticks(rest)), Nat.add(kd, Nat.mul(kd, S.ticks(rest))), A.mul_succ(kd, S.ticks(rest)))
        ||| mx + ms <= mxs :: two_mul(md, DV, SR_)
        ||| kd + rc + (mz + msg2) <= mx + (mv + msg) + rc2 :: acc
        ||| kp + rc2 + mv <= ms + msg2 + 31*md :: beh(rest, t, kd, md, ks, gn1, gp1, gn2, gp2, O1, O2, cc2, sg2, rc2, u_of(tock(t, ks, h, u)), '''+SA+''', inv2, ow2, step_of_w(rest, t, kd, md, ks, gn1, gp1, gn2, gp2, O1, O2, cc2, sg2, rc2, u_of(tock(t, ks, h, u)), '''+SA+''', inv2, ow2))
        ||| kp1 := Nat.mul(kd, 1n+S.ticks(rest)) ||| kp := Nat.mul(kd, S.ticks(rest)) ||| msg := Nat.mul(md, Nat.add(sg, cc)) ||| msg2 := Nat.mul(md, Nat.add(sg2, cc2)) ||| mz := Nat.mul(md, Nat.mul(30n, usz(u))) ||| mv := Nat.mul(md, Nat.mul(30n, usz(u_of(tock(t, ks, h, u)))))
        ||| mx := Nat.mul(md, Nat.mul(30n, DV)) ||| ms := Nat.mul(md, Nat.mul(30n, SR_)) ||| mxs := Nat.mul(md, Nat.mul(30n, Nat.add(DV, SR_)))}}

# ---- The model and the short machine, with arrivals ----

def plant_of(+g: U32, +fu: U32, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate) -> G.Plant:
  G.Plant{parts(g, fu, ways(ks)), feeds2(q1, q2), 0n}

def run_of(+t: M.Timing, +ks: +List<Which>, +h: S.Haul, +u: U) -> Run:
  Run{Env{ks, gain_of(t), full_of(t), rb(b1_of(h)), rb(b2_of(h))}, u}

def after_eq(+t: M.Timing, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate, +h: S.Haul, +u: U) ->
    {L.after(PL, h, state(u)) == state(u_of(tock(t, ks, h, u))) : G.State}:
  %Equal.sym(G.Live, G.step(emb(run_of(t, ks, h, u))), emb(mstep(run_of(t, ks, h, u))), step_eq(run_of(t, ks, h, u))) : {L.live_state(_) == state(u_of(tock(t, ks, h, u))) : G.State}
  {==}

# What the model reports for a tick is what the short machine delivers.
def sil_tk(k: Tk) -> {G.report_of(after_of(k)) == dv(k) : Nat}:
  match k:
    case Tk{u, sold}:
      {==}

def sil_eq(+ks: +List<Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate, +u: U) -> {G.report(emb(Run{Env{ks, g, fu, r1, r2}, u})) == dv(mtick(ks, g, fu, r1, r2, u)) : Nat}:
  %Equal.sym(G.After, G.tick(G.Plant{parts(g, fu, ways(ks)), feeds2(r1, r2), 0n}, state(u)), after_of(mtick(ks, g, fu, r1, r2, u)), tick_eq(u, ks, g, fu, r1, r2)) :
    {G.report_of(_) == dv(mtick(ks, g, fu, r1, r2, u)) : Nat}
  sil_tk(mtick(ks, g, fu, r1, r2, u))

def gain_sil(w: +List<S.Haul>, +t: M.Timing, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate, +u: U) ->
    {L.gained(~G.report, w, PL, state(u)) == sells(w, t, ks, u) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      %Equal.sym(G.State, L.after(PL, h, state(u)), state(u_of(tock(t, ks, h, u))), after_eq(t, ks, q1, q2, h, u)) :
        {Nat.add(G.report(emb(run_of(t, ks, h, u))), L.gained(~G.report, rest, PL, _)) == sells(Con{h, rest}, t, ks, u) : Nat}
      %Equal.sym(Nat, L.gained(~G.report, rest, PL, state(u_of(tock(t, ks, h, u)))), sells(rest, t, ks, u_of(tock(t, ks, h, u))), gain_sil(rest, t, ks, q1, q2, u_of(tock(t, ks, h, u)))) :
        {Nat.add(G.report(emb(run_of(t, ks, h, u))), _) == sells(Con{h, rest}, t, ks, u) : Nat}
      %Equal.sym(Nat, G.report(emb(run_of(t, ks, h, u))), dv(tock(t, ks, h, u)), sil_eq(ks, gain_of(t), full_of(t), rb(b1_of(h)), rb(b2_of(h)), u)) :
        {Nat.add(_, sells(rest, t, ks, u_of(tock(t, ks, h, u)))) == sells(Con{h, rest}, t, ks, u) : Nat}
      {==}

# ---- The guarantee on the short machine ----

def look1(h: S.Haul, v: U) -> {L.look(0n, h, state(v)) == S.Seen{b1_of(h), Nat.is_le(5n, l1_of(v))} : S.Seen}:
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

def look2(h: S.Haul, v: U) -> {L.look(1n, h, state(v)) == S.Seen{b2_of(h), Nat.is_le(5n, l2_of(v))} : S.Seen}:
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
  +e1: M.Yes(S.settles(L.seen(w, 0n, PL, state(u)), R.Rate{gn1, gp1}, g1)), +e2: M.Yes(S.settles(L.seen(w, 1n, PL, state(u)), R.Rate{gn2, gp2}, g2))) ->
    Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u):
  match w:
    case Nil{}:
      Unit{}
    case Con{+h, +rest}:
      +d1 = {(%log1(t, ks, q1, q2, h, rest, u) : M.Yes(S.settles(_, R.Rate{gn1, gp1}, g1)); e1) : M.Yes(Nat.is_le(O1, gp1) && S.settles(L.seen(rest, 0n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, O1))}
      +d2 = {(%log2(t, ks, q1, q2, h, rest, u) : M.Yes(S.settles(_, R.Rate{gn2, gp2}, g2)); e2) : M.Yes(Nat.is_le(O2, gp2) && S.settles(L.seen(rest, 1n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, O2))}
      (M.left(Nat.is_le(O1, gp1), S.settles(L.seen(rest, 0n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, O1), d1),
        (M.left(Nat.is_le(O2, gp2), S.settles(L.seen(rest, 1n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, O2), d2),
          owes_of(rest, t, ks, q1, q2, gn1, gp1, gn2, gp2, O1, O2, u_of(tock(t, ks, h, u)),
            M.right(Nat.is_le(O1, gp1), S.settles(L.seen(rest, 0n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, O1), d1),
            M.right(Nat.is_le(O2, gp2), S.settles(L.seen(rest, 1n, PL, state(u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, O2), d2))))

# Fair can be used once only, so the two counts are read off it by cases.
def both_settle(a: Bool, b: Bool, +r1: R.Rate, +r2: R.Rate, +w: +List<S.Haul>, +m: G.Plant, +s: G.State,
  +e1: {S.settles(L.seen(w, 0n, m, s), r1, 0n) == a : Bool}, +e2: {S.settles(L.seen(w, 1n, m, s), r2, 0n) == b : Bool}, fair: L.Fair([r1, r2], w, m, s)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a:
    case False{}:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b)), S.broke_never(r1, L.seen(w, 0n, m, s), e1, fair(0n)))
    case True{}:
      match b:
        case False{}:
          Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), S.broke_never(r2, L.seen(w, 1n, m, s), e2, fair(1n)))
        case True{}:
          ({==}, {==})

def owes_fair(+w: +List<S.Haul>, +t: M.Timing, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate, '''+GP+''', +u: U, fair: L.Fair([R.Rate{gn1, gp1}, R.Rate{gn2, gp2}], w, PL, state(u))) ->
    Owes(w, t, ks, gn1, gp1, gn2, gp2, 0n, 0n, u):
  +e = {both_settle(SET1, SET2, R.Rate{gn1, gp1}, R.Rate{gn2, gp2}, w, PL, state(u), {==}, {==}, fair) : M.Both(M.Yes(SET1), M.Yes(SET2))}
  owes_of(w, t, ks, q1, q2, gn1, gp1, gn2, gp2, 0n, 0n, u, T.first(M.Yes(SET1), M.Yes(SET2), e), T.second(M.Yes(SET1), M.Yes(SET2), e))

# ---- From the start of the print ----

def beh0(+w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, '''+GP+''', '''+SUP+''', +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, 0n, 0n, u0())) ->
    Le(Nat.mul(kd, S.ticks(w)), Nat.add(Nat.mul(md, Nat.mul(30n, sells(w, t, ks, u0()))), Nat.mul(120n, md))):
  @lin{{kt <= mm + 120*md ||| kt + 0 + mz <= mm + m89 + 31*md :: beh(w, t, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 29n, 60n, 0n, u0(), '''+SA+''', inv0(t, md, 1n+gp1, 1n+gp2, md1), ow, step_of_w(w, t, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 29n, 60n, 0n, u0(), '''+SA+''', inv0(t, md, 1n+gp1, 1n+gp2, md1), ow))
    ||| m89 <= 89*md :: A.le_of_eq(Nat.mul(md, 89n), Nat.mul(89n, md), A.mul_comm(md, 89n)) ||| kt := Nat.mul(kd, S.ticks(w)) ||| mm := Nat.mul(md, Nat.mul(30n, sells(w, t, ks, u0()))) ||| m89 := Nat.mul(md, 89n) ||| mz := Nat.mul(md, Nat.mul(30n, usz(u0())))}}
'''
log=''
for k in '12':
  i=str(int(k)-1)
  log+='''def log%s(+t: M.Timing, +ks: +List<Which>, +q1: R.Rate, +q2: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +u: U) ->
    {L.seen(Con{h, rest}, %sn, PL, state(u)) == S.Seen{b%s_of(h), Nat.is_le(5n, l%s_of(u_of(tock(t, ks, h, u))))} <> L.seen(rest, %sn, PL, state(u_of(tock(t, ks, h, u)))) : +List<S.Seen>}:
  %%Equal.sym(G.State, L.after(PL, h, state(u)), state(u_of(tock(t, ks, h, u))), after_eq(t, ks, q1, q2, h, u)) :
    {L.look(%sn, h, _) <> L.seen(rest, %sn, PL, _) == S.Seen{b%s_of(h), Nat.is_le(5n, l%s_of(u_of(tock(t, ks, h, u))))} <> L.seen(rest, %sn, PL, state(u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  %%Equal.sym(S.Seen, L.look(%sn, h, state(u_of(tock(t, ks, h, u)))), S.Seen{b%s_of(h), Nat.is_le(5n, l%s_of(u_of(tock(t, ks, h, u))))}, look%s(h, u_of(tock(t, ks, h, u)))) :
    {_ <> L.seen(rest, %sn, PL, state(u_of(tock(t, ks, h, u)))) == S.Seen{b%s_of(h), Nat.is_le(5n, l%s_of(u_of(tock(t, ks, h, u))))} <> L.seen(rest, %sn, PL, state(u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  {==}

''' % (k,i,k,k,i, i,i,k,k,i, i,k,k,k, i,k,k,i)
s=s.replace('LOGS\n',log)
for x,y in (('DV','dv(tock(t, ks, h, u))'),('SR_','sells(rest, t, ks, u_of(tock(t, ks, h, u)))'),
  ('SET1','S.settles(L.seen(w, 0n, PL, state(u)), R.Rate{gn1, gp1}, 0n)'),('SET2','S.settles(L.seen(w, 1n, PL, state(u)), R.Rate{gn2, gp2}, 0n)'),
  ('PL','plant_of(gain_of(t), full_of(t), ks, q1, q2)'),('O1',O1),('O2',O2)):
  s=re.sub(r'\b%s\b'%x,lambda m:y,s)
s+=open(os.path.join(HERE, 'claim.bend')).read()
text = s
