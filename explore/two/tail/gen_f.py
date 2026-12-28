import os
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'gen_e.py')).read().split("P(f'''\n# ---- A whole tick")[0])
HN='Nat.add(Nat.mul(40n, Nat.add(Nat.add(m1, m2), size(bo))), Nat.sub(80n, Nat.add(c1, c2)))'
FAR='Far{c1, c2, tt, ec, es, gc, gs}'; FARP='Far{+c1, +c2, +tt, +ec, +es, +gc, +gs}'
AIM='Aim{m, l, r1, r2, e1, e2}'; AIMP='Aim{+m, +l, +r1, +r2, +e1, +e2}'
ENV='Env{gain_of(t), full_of(t), e1, e2, r1, r2}'
def wild(p,keep):
    return re.sub(r'\+(\w+)',lambda m:('+' if m.group(1) in keep else '')+m.group(1),p)
SC=f'stock_c(m, {NC}, {CC}, gc)'; SS=f'stock_s(m, {NS}, {CC}, gs)'
W12='Nat.add(M.ones(U32.is_eq(p1, T.pace(t, q1))), Nat.add(M.ones(U32.is_eq(p2, T.pace(t, q2))), 0n))'
FACTS=['T.Le(1n, m)','T.Le(l, Nat.mul(2n, m))','T.Le(Nat.mul(l, R.den(r1)), Nat.mul(Nat.mul(40n, m), R.num(r1)))','T.Le(Nat.mul(l, R.den(r2)), Nat.mul(Nat.mul(20n, m), R.num(r2)))']
FN4=['one_','hl','use1','use2']
P(f'''
# ---- For ever ----

# What stays the same: the smelters owe l / m of a tick each tick; r1, r2: coal and sand a tick.
type Aim is Data:
  Aim{{m: Nat, l: Nat, r1: R.Rate, r2: R.Rate, e1: Bool, e2: Bool}}

type Far is Data:
  Far{{c1: Nat, c2: Nat, tt: Nat, ec: Nat, es: Nat, gc: Nat, gs: Nat}}

def aimed(+t: M.Timing, e: Aim, g: Far, x: Run) -> Data:
  match e g x:
    case {AIMP} {FARP} Run{{+env, +u}}:
      M.Both({{env == {ENV} : Env}}, {nest(FACTS+[f'State({QA}, {GHA}, u)'])})

def coal_in(+m: Nat, +c1: Nat, +c2: Nat, +gc: Nat, u: U) -> Nat:
  match u:
    case {UP.replace('+','')if False else UP}:
      {SC}

def sand_in(+m: Nat, +c1: Nat, +c2: Nat, +gs: Nat, u: U) -> Nat:
  match u:
    case {UP}:
      {SS}

# Silicon held, in ticks of work, with what the smelters have done of the next.
def done_in(+c1: Nat, +c2: Nat, u: U) -> Nat:
  match u:
    case {UP}:
      {HN}

def coal_at(e: Aim, g: Far, x: Run) -> Nat:
  match e g x:
    case {AIMP} {FARP} Run{{env, u}}:
      coal_in(m, c1, c2, gc, u)

def sand_at(e: Aim, g: Far, x: Run) -> Nat:
  match e g x:
    case {AIMP} {FARP} Run{{env, u}}:
      sand_in(m, c1, c2, gs, u)

def done_at(e: Aim, g: Far, x: Run) -> Nat:
  match e g x:
    case {AIMP} {FARP} Run{{env, u}}:
      done_in(c1, c2, u)

def owes(e: Aim) -> Nat:
  match e:
    case {AIM}:
      l

def part(e: Aim) -> Nat:
  match e:
    case {AIM}:
      m

def coal_most(e: Aim) -> Nat:
  Nat.mul(part(e), 799n)

def sand_most(e: Aim) -> Nat:
  Nat.mul(part(e), 459n)

def worked(+t: M.Timing, +x: Run) -> Nat:
  T.between(t, mdial(x), mdial(mstep(x)))

def Lined(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(a, owed), Nat.add(b, done)), T.Le(full, b)>

def Cause(+owed: Nat, +done: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat) -> Data:
  Either<&2, &2, T.Le(owed, done), Either<&2, &2, T.Le(1n+a, b), T.Le(1n+c, d)>>

# What a tick with result k owes: the state again, the supply lines, and the silicon.
def After(+t: M.Timing, +m: Nat, +l: Nat, +r1: R.Rate, +r2: R.Rate, +e1: Bool, +e2: Bool, +zc: Nat, +zs: Nat, +zd: Nat, +w: Nat, +k: Tk) -> Data:
  Sigma<&2, &2, Far, +h => M.Both(aimed(t, {AIM}, h, Run{{{ENV}, u_of(k)}}),
    M.Both(Lined(zc, coal_at({AIM}, h, Run{{{ENV}, u_of(k)}}), l, Nat.mul(m, w), Nat.mul(m, 799n)),
      M.Both(Lined(zs, sand_at({AIM}, h, Run{{{ENV}, u_of(k)}}), l, Nat.mul(m, w), Nat.mul(m, 459n)),
        M.Both(Cause(l, Nat.mul(m, w), coal_at({AIM}, h, Run{{{ENV}, u_of(k)}}), Nat.mul(m, 799n), sand_at({AIM}, h, Run{{{ENV}, u_of(k)}}), Nat.mul(m, 459n)),
          Nom(t, T.Le(Nat.add(w, zd), Nat.add(Nat.mul(40n, msold(k)), done_at({AIM}, h, Run{{{ENV}, u_of(k)}}))))))))>

# w is the work that is counted.
def Counted(+t: M.Timing, +n: Nat, +w: Nat) -> Data:
  M.Both(T.Le(w, n), Nom(t, T.Le(n, w)))

def no_clock.at(t: M.Timing, +c: Nat, +p: U32, h: Clock(t, c, p)) -> Counted(t, M.ones(U32.is_eq(p, T.pace(t, p))), 0n):
  match t:
    case M.Float{{}}:
      (A.zero_le(M.ones(U32.is_eq(p, T.pace(M.Float{{}}, p)))), Unit{{}})
    case M.Nominal{{}}:
      %Equal.sym(Bool, U32.is_eq(p, T.pace(M.Nominal{{}}, p)), False{{}}, still_ok(c, p, h)) : Counted(M.Nominal{{}}, M.ones(_), 0n)
      ({{==}}, {{==}})

def one_counted(t: M.Timing) -> Counted(t, 1n, 1n):
  match t:
    case M.Float{{}}:
      ({{==}}, Unit{{}})
    case M.Nominal{{}}:
      ({{==}}, {{==}})

def did_count(+t: M.Timing, +c: Nat, +p: U32, +q: U32, +w: Nat, +ck: Clock(t, c, p), h: Did(t, p, q, w)) -> Counted(t, M.ones(U32.is_eq(q, T.pace(t, p))), w):
  match h:
    case Inl{{(+a, +b)}}:
      %Equal.sym(Nat, w, 1n, b) : Counted(t, M.ones(U32.is_eq(q, T.pace(t, p))), _)
      %Equal.sym(U32, q, T.pace(t, p), a) : Counted(t, M.ones(U32.is_eq(_, T.pace(t, p))), 1n)
      %Equal.sym(Bool, U32.is_eq(T.pace(t, p), T.pace(t, p)), True{{}}, M.u32_same(T.pace(t, p))) : Counted(t, M.ones(_), 1n)
      one_counted(t)
    case Inr{{(+a, +b)}}:
      %Equal.sym(Nat, w, 0n, b) : Counted(t, M.ones(U32.is_eq(q, T.pace(t, p))), _)
      %Equal.sym(U32, q, p, a) : Counted(t, M.ones(U32.is_eq(_, T.pace(t, p))), 0n)
      no_clock.at(t, c, p, ck)

def left_of(-A: Data, -B: Data, p: M.Both(A, B)) -> A:
  (a, b) = p
  a

def stage_of(t: M.Timing, +w1: Nat, +w2: Nat, +n1: Nat, +n2: Nat, +q0: Nat, +q: Nat, +n: Nat, +sold: Nat, +c0: Nat, +cc: Nat, +h0: T.Le(c0, 78n), +h1: T.Le(cc, 78n),
  +a: Counted(t, n1, w1), +b: Counted(t, n2, w2), +k: Keep(t, Nat.mul(40n, q0), c0, Nat.add(w1, w2), cc, q, n, sold)) ->
    Nom(t, T.Le(Nat.add(Nat.add(n1, Nat.add(n2, 0n)), Nat.add(Nat.mul(40n, q0), Nat.sub(80n, c0))), Nat.add(Nat.mul(40n, sold), Nat.add(Nat.mul(40n, Nat.add(q, n)), Nat.sub(80n, cc))))):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      (a0, +a1) = a
      (b0, +b1) = b
      @lin{{(N1 + (N2 + 0)) + (40*QQ + S0) <= 40*S + (40*(Q + N) + S1) ;; N1: n1 ;; N2: n2 ;; QQ: q0 ;; S0: Nat.sub(80n, c0) ;; S1: Nat.sub(80n, cc) ;; S: sold ;; Q: q ;; N: n ;; C0: c0 ;; C: cc ;; W1: w1 ;; W2: w2 ;;
        ((W1 + W2) + 40*QQ) + C <= 40*(S + (Q + N)) + C0 := k ;; N1 <= W1 := a1 ;; N2 <= W2 := b1 ;;
        C0 + S0 <= 80 := A.le_of_eq(Nat.add(c0, Nat.sub(80n, c0)), 80n, A.add_sub_of_le(c0, 80n, A.le_trans(c0, 78n, 80n, h0, {{==}}))) ;;
        80 <= C + S1 := A.le_of_eq(80n, Nat.add(cc, Nat.sub(80n, cc)), Equal.sym(Nat, Nat.add(cc, Nat.sub(80n, cc)), 80n, A.add_sub_of_le(cc, 80n, A.le_trans(cc, 78n, 80n, h1, {{==}}))))}}@

def owed_done(+m: Nat, +l: Nat, +w: Nat, +n: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +a: T.Le(2n, w), +b: T.Le(w, n)) -> T.Le(l, Nat.mul(m, n)):
  @lin{{L <= x1 ;; L: l ;; M0: m ;; x1: Nat.mul(m, n) ;; x2: Nat.mul(m, 2n) ;; L <= 2*M0 := hl ;; x2 <= x1 := mul_up(m, 2n, n, A.le_trans(2n, w, n, a, b)) ;; 2*M0 <= x2 := same_r(Nat.mul(m, 2n), Nat.mul(2n, m), swap_mul(m, 2n))}}@
''')
for x,cap,h in (('c',799,598),('s',459,358)):
    P(f'''
def lined_{x}(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +g: Nat, +w: Nat, +n: Nat, +hw: T.Le(w, 2n), +b: T.Le(w, n), k: Kept_{x}(m, l, z, h, g, w)) -> Lined(z, Nat.add(Nat.mul(m, h), g), l, Nat.mul(m, n), Nat.mul(m, {cap}n)):
  match k:
    case Inl{{+a}}:
      Inl{{@lin{{Z + L <= (x1 + G) + x2 ;; Z: z ;; L: l ;; G: g ;; x1: Nat.mul(m, h) ;; x2: Nat.mul(m, n) ;; x3: Nat.mul(m, w) ;; x4: Nat.mul(m, Nat.add(h, w)) ;; Z + L <= x4 + G := a ;;
        x4 <= x1 + x3 := same_l(Nat.mul(m, Nat.add(h, w)), Nat.add(Nat.mul(m, h), Nat.mul(m, w)), split_mul(m, h, w)) ;; x3 <= x2 := mul_up(m, w, n, b)}}@}}
    case Inr{{+a}}:
      Inr{{@lin{{x5 <= x1 + G ;; G: g ;; M0: m ;; x1: Nat.mul(m, h) ;; x3: Nat.mul(m, w) ;; x4: Nat.mul(m, Nat.add(h, w)) ;; x5: Nat.mul(m, {cap}n) ;; x6: Nat.mul(m, {cap+2}n) ;; x7: Nat.mul(m, 2n) ;; x6 <= x4 + G := a ;;
        x4 <= x1 + x3 := same_l(Nat.mul(m, Nat.add(h, w)), Nat.add(Nat.mul(m, h), Nat.mul(m, w)), split_mul(m, h, w)) ;; x3 <= x7 := mul_up(m, w, 2n, hw) ;;
        x5 + x7 <= x6 := same_r(Nat.mul(m, {cap+2}n), Nat.add(Nat.mul(m, {cap}n), Nat.mul(m, 2n)), split_mul(m, {cap}n, 2n))}}@}}

def low_{x}(+m: Nat, +h: Nat, +g: Nat, +one_: T.Le(1n, m), +a: T.Le(h, {h}n), +top: T.Le(g, Nat.mul({(cap-h-1)}n, m))) -> T.Le(1n+Nat.add(Nat.mul(m, h), g), Nat.mul(m, {cap}n)):
  @lin{{1 + (x1 + G) <= x5 ;; G: g ;; M0: m ;; x1: Nat.mul(m, h) ;; x2: Nat.mul(m, {h}n) ;; x3: Nat.mul(m, {cap-h}n) ;; x4: Nat.mul({cap-h-1}n, m) ;; x5: Nat.mul(m, {cap}n) ;; x6: Nat.mul({cap-h}n, m) ;; G <= x4 := top ;; 1 <= M0 := one_ ;;
    x1 <= x2 := mul_up(m, h, {h}n, a) ;; x2 + x3 <= x5 := same_r(Nat.mul(m, {cap}n), Nat.add(Nat.mul(m, {h}n), Nat.mul(m, {cap-h}n)), split_mul(m, {h}n, {cap-h}n)) ;; x6 <= x3 := same_r(Nat.mul(m, {cap-h}n), Nat.mul({cap-h}n, m), swap_mul(m, {cap-h}n)) ;; M0 + x4 <= x6 := A.le_refl(Nat.mul({cap-h}n, m))}}@
''')
def dest(names,cur,ind='      ',pre='j'):
    r=''
    for i,nm in enumerate(names):
        if i==len(names)-1: r+='' ; break
        last=i==len(names)-2
        r+=f'{ind}(+{nm}, +{names[-1] if last else pre+str(i)}) = {cur}\n'; cur=pre+str(i)
    return r
ck1='Clock(t, c1, p1)'; ck2='Clock(t, c2, p2)'
def deep(names,cur,pre,ind='      '):
    r=''
    for i,nm in enumerate(names[:-1]):
        last=i==len(names)-2
        nn=nm if isinstance(nm,str) else nm[0]
        r+=f"{ind}(+{nn}, +{names[-1] if last else pre+str(i)}) = {cur}\n"; cur=pre+str(i)
        if not isinstance(nm,str): r+=deep(nm[1],nn,nn+'_',ind)
    return r
SD=('st',['ck1','ck2',('sc',['fc','cr1','tc','sc_z']),('ss',['fs_','cr2','ts','ss_z']),'cold','ot','fo','od'])
SN=['ck1','ck2','sc','ss','cold','ot','fo','od']
P(f'''
def cause_of(+m: Nat, +l: Nat, +w: Nat, +n: Nat, +a: Nat, +b: Nat, +gc: Nat, +gs: Nat, +one_: T.Le(1n, m), +hl: T.Le(l, Nat.mul(2n, m)), +up: T.Le(w, n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m)),
  h: Either<&2, &2, T.Le(2n, w), Either<&2, &2, T.Le(a, 598n), T.Le(b, 358n)>>) -> Cause(l, Nat.mul(m, n), Nat.add(Nat.mul(m, a), gc), Nat.mul(m, 799n), Nat.add(Nat.mul(m, b), gs), Nat.mul(m, 459n)):
  match h:
    case Inl{{+x}}:
      Inl{{owed_done(m, l, w, n, hl, x, up)}}
    case Inr{{Inl{{+x}}}}:
      Inr{{Inl{{low_c(m, a, gc, one_, x, tc)}}}}
    case Inr{{Inr{{+x}}}}:
      Inr{{Inr{{low_s(m, b, gs, one_, x, ts)}}}}

def after_ok(k: Tk, {QB}, +e1: Bool, +e2: Bool, +q1: U32, +q2: U32, +f0: Bool, +zc: Nat, +zs: Nat, +q0: Nat, +a1_: Nat, +a2_: Nat, {', '.join(f'+{n}: {f}' for n,f in zip(FN4,FACTS))},
  +old1: Clock(t, a1_, q1), +old2: Clock(t, a2_, q2), +hy: Ticked({QA}, q1, q2, zc, zs, Nat.mul(40n, q0), Nat.add(a1_, a2_), k)) ->
    After({QA}, e1, e2, zc, zs, Nat.add(Nat.mul(40n, q0), Nat.sub(80n, Nat.add(a1_, a2_))), T.between(t, T.Dial{{f0, [q1, q2]}}, udial(u_of(k))), k):
  match k:
    case Tk{{{UP}, +sold, coal, sand}}:
{''.join(f'      (+{g}, +i{n}) = {"hy" if n==0 else "i"+str(n-1)}'+chr(10) for n,g in enumerate(GHN+['w1','w2']))}{deep([SD,'di1','di2','kc_','ks_','wy','kp'],'i8','j')}      +n1 = {{did_count(t, a1_, q1, p1, w1, old1, di1) : Counted(t, M.ones(U32.is_eq(p1, T.pace(t, q1))), w1)}}
      +n2 = {{did_count(t, a2_, q2, p2, w2, old2, di2) : Counted(t, M.ones(U32.is_eq(p2, T.pace(t, q2))), w2)}}
      +up = {{both_up(t, M.ones(U32.is_eq(p1, T.pace(t, q1))), M.ones(U32.is_eq(p2, T.pace(t, q2))), w1, w2, n1, n2) : T.Le({WW}, {W12})}}
      +ww = {{@lin{{X + Y <= 2 ;; X: w1 ;; Y: w2 ;; X <= 1 := did_most(t, q1, p1, w1, di1) ;; Y <= 1 := did_most(t, q2, p2, w2, di2)}}@ : T.Le({WW}, 2n)}}
      %Equal.sym(Bool, fault, False{{}}, fo) : After({QA}, e1, e2, zc, zs, Nat.add(Nat.mul(40n, q0), Nat.sub(80n, Nat.add(a1_, a2_))), T.between(t, T.Dial{{f0, [q1, q2]}}, T.Dial{{_, [p1, p2]}}), Tk{{{UX.replace('fault','_')}, sold, coal, sand}})
      ({FAR}, (({{==}}, (one_, (hl, (use1, (use2, {tup(['ck1','ck2','sc','ss','cold','ot','{==}','od'])}))))),
        (lined_c(m, l, zc, {HC}, gc, {WW}, {W12}, ww, up, kc_), (lined_s(m, l, zs, {HS}, gs, {WW}, {W12}, ww, up, ks_),
          (cause_of(m, l, {WW}, {W12}, {HC}, {HS}, gc, gs, one_, hl, up, tc, ts, wy),
            stage_of(t, w1, w2, M.ones(U32.is_eq(p1, T.pace(t, q1))), M.ones(U32.is_eq(p2, T.pace(t, q2))), q0, Nat.add(m1, m2), size(bo), sold, Nat.add(a1_, a2_), {CC},
              clocks_top(t, a1_, a2_, q1, q2, old1, old2), clocks_top(t, c1, c2, p1, p2, ck1, ck2), n1, n2, kp))))))

def both_up(+t: M.Timing, +n1: Nat, +n2: Nat, +w1: Nat, +w2: Nat, +a: Counted(t, n1, w1), +b: Counted(t, n2, w2)) -> T.Le(Nat.add(w1, w2), Nat.add(n1, Nat.add(n2, 0n))):
  (+x, a1) = a
  (+y, b1) = b
  @lin{{W1 + W2 <= N1 + (N2 + 0) ;; W1: w1 ;; W2: w2 ;; N1: n1 ;; N2: n2 ;; W1 <= N1 := x ;; W2 <= N2 := y}}@

def clocks_top(+t: M.Timing, +c1: Nat, +c2: Nat, +p1: U32, +p2: U32, +a: {ck1}, +b: {ck2}) -> T.Le(Nat.add(c1, c2), 78n):
  @lin{{X + Y <= 78 ;; X: c1 ;; Y: c2 ;; X <= 39 := clock_top(t, c1, p1, a) ;; Y <= 39 := clock_top(t, c2, p2, b)}}@

# One tick of a run.
def Go(+t: M.Timing, +e: Aim, +g: Far, +x: Run) -> Data:
  Sigma<&2, &2, Far, +h => M.Both(aimed(t, e, h, mstep(x)),
    M.Both(Lined(coal_at(e, g, x), coal_at(e, h, mstep(x)), owes(e), Nat.mul(part(e), worked(t, x)), coal_most(e)),
      M.Both(Lined(sand_at(e, g, x), sand_at(e, h, mstep(x)), owes(e), Nat.mul(part(e), worked(t, x)), sand_most(e)),
        M.Both(Cause(owes(e), Nat.mul(part(e), worked(t, x)), coal_at(e, h, mstep(x)), coal_most(e), sand_at(e, h, mstep(x)), sand_most(e)),
          Nom(t, T.Le(Nat.add(worked(t, x), done_at(e, g, x)), Nat.add(Nat.mul(40n, msold(mreport(x))), done_at(e, h, mstep(x)))))))))>

def go_ok(+t: M.Timing, e: Aim, g: Far, x: Run, +i: aimed(t, e, g, x)) -> Go(t, e, g, x):
  match e g x:
    case {AIMP} {FARP} Run{{+env, {UP}}}:
      (+same, +i0) = i
{dest(FN4+['st'],'i0',pre='k_')}{dest(SN,'st',pre='s_')}      %Equal.sym(Env, env, {ENV}, same) : Go(t, {AIM}, {FAR}, Run{{_, {UX}}})
      after_ok({None or f'mtick(gain_of(t), full_of(t), e1, e2, r1, r2, {UX})'}, {QA}, e1, e2, p1, p2, fault, {SC}, {SS}, Nat.add(Nat.add(m1, m2), size(bo)), c1, c2, one_, hl, use1, use2, ck1, ck2,
        tick_ok({QA}, e1, e2, hl, use1, use2, {FA}, order, v1, v2, clock, warm, fault, {GHA}, st))

def lined_is(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat, h: Lined(a, b, owed, done, full)) -> H.Line(a, b, owed, done, full):
  match h:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{x}}:
      Inr{{x}}

def cause_is(+owed: Nat, +done: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, h: Cause(owed, done, a, b, c, d)) -> H.Reason(owed, done, a, b, c, d):
  match h:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{Inl{{x}}}}:
      Inr{{Inl{{x}}}}
    case Inr{{Inr{{x}}}}:
      Inr{{Inr{{x}}}}

def turn_of(~t: M.Timing, +e: Aim, +g: Far, +x: Run, +go: Go(t, e, g, x)) ->
    H.Turn(~Run, ~mstep, ~(z => worked(t, z)), ~Aim, ~Far, ~(a => b => z => aimed(t, a, b, z)), ~coal_at, ~sand_at, ~owes, ~part, ~coal_most, ~sand_most, e, g, x):
  (+h, +r1) = go
  (+i, +r2) = r1
  (+a, +r3) = r2
  (+b, +r4) = r3
  (+c, d) = r4
  (h, (i, (lined_is(coal_at(e, g, x), coal_at(e, h, mstep(x)), owes(e), Nat.mul(part(e), worked(t, x)), coal_most(e), a),
    (lined_is(sand_at(e, g, x), sand_at(e, h, mstep(x)), owes(e), Nat.mul(part(e), worked(t, x)), sand_most(e), b),
      cause_is(owes(e), Nat.mul(part(e), worked(t, x)), coal_at(e, h, mstep(x)), coal_most(e), sand_at(e, h, mstep(x)), sand_most(e), c)))))

def stage_is(+e: Aim, +g: Far, +x: Run, +go: Go(M.Nominal{{}}, e, g, x)) ->
    H.Stage(~Run, ~mstep, ~(z => worked(M.Nominal{{}}, z)), ~(z => msold(mreport(z))), ~Aim, ~Far, ~(a => b => z => aimed(M.Nominal{{}}, a, b, z)), ~done_at, e, g, x):
  (+h, +r1) = go
  (+i, +r2) = r1
  (a, +r3) = r2
  (b, +r4) = r3
  (c, +d) = r4
  (h, (i, d))

def done_most(+t: M.Timing, e: Aim, g: Far, x: Run, +i: aimed(t, e, g, x)) -> T.Le(done_at(e, g, x), 400n):
  match e g x:
    case {AIMP} {FARP} Run{{+env, {UP}}}:
      (same, +i0) = i
{dest(FN4+['st'],'i0',pre='k_')}{deep(['ck1','ck2','sc','ss','cold',('ot',['far','room','wt']),'fo','od'],'st','s_')}      @lin{{40*((M1 + M2) + S) + D <= 400 ;; M1: m1 ;; M2: m2 ;; S: size(bo) ;; D: Nat.sub(80n, {CC}) ;; C1: c1 ;; C2: c2 ;; TT: tt ;; S <= 3 := size_most(bo) ;;
        34*(M2 + M1) + (2*TT + 2*0) <= 58 + (C1 + (C2 + 0)) := room ;; C1 <= 39 := clock_top(t, c1, p1, ck1) ;; C2 <= 39 := clock_top(t, c2, p2, ck2) ;;
        (C1 + C2) + D <= 80 := A.le_of_eq(Nat.add({CC}, Nat.sub(80n, {CC})), 80n, A.add_sub_of_le({CC}, 80n, A.le_trans({CC}, 78n, 80n, clocks_top(t, c1, c2, p1, p2, ck1, ck2), {{==}})))}}@

def coal_ok(+e: Aim) -> T.Le(coal_most(e), coal_most(e)):
  A.le_refl(coal_most(e))

def sand_ok(+e: Aim) -> T.Le(sand_most(e), coal_most(e)):
  mul_up(part(e), 459n, 799n, {{==}})

# The work is never more than most(e) behind what is owed.
def run_behind(~t: M.Timing, +e: Aim, +g: Far, +x: Run, +i: aimed(t, e, g, x)) -> H.Behind(~Run, ~mstep, ~(z => worked(t, z)), owes(e), part(e), coal_most(e), x):
  H.counted_by(~Run, ~mstep, ~(z => worked(t, z)), ~Aim, ~Far, ~(a => b => z => aimed(t, a, b, z)), ~coal_at, ~sand_at, ~owes, ~part, ~coal_most, ~sand_most, ~coal_most,
    ~(+a => +b => +z => +h => turn_of(~t, a, b, z, go_ok(t, a, b, z, h))), ~coal_ok, ~sand_ok, e, g, x, i)

def run_sells(+e: Aim, +g: Far, +x: Run, +i: aimed(M.Nominal{{}}, e, g, x)) -> H.Sells(~Run, ~mstep, ~(z => worked(M.Nominal{{}}, z)), ~(z => msold(mreport(z))), 400n, x):
  H.sells_by(~Run, ~mstep, ~(z => worked(M.Nominal{{}}, z)), ~(z => msold(mreport(z))), ~Aim, ~Far, ~(a => b => z => aimed(M.Nominal{{}}, a, b, z)), ~done_at, ~(a => 400n),
    ~(+a => +b => +z => +h => stage_is(a, b, z, go_ok(M.Nominal{{}}, a, b, z, h))), ~(+a => +b => +z => +h => done_most(M.Nominal{{}}, a, b, z, h)), e, g, x, i)

# The same of the law's machine.
def labour_eq(+t: M.Timing, +x: Run) -> {{T.between(t, L.dial(emb(x)), L.dial(B.step(emb(x)))) == worked(t, x) : Nat}}:
  %Equal.sym(B.Live, B.step(emb(x)), emb(mstep(x)), step_eq(x)) : {{T.between(t, L.dial(emb(x)), L.dial(_)) == worked(t, x) : Nat}}
  %Equal.sym(T.Dial, L.dial(emb(mstep(x))), mdial(mstep(x)), dial_eq(mstep(x))) : {{T.between(t, L.dial(emb(x)), _) == worked(t, x) : Nat}}
  %Equal.sym(T.Dial, L.dial(emb(x)), mdial(x), dial_eq(x)) : {{T.between(t, _, mdial(mstep(x))) == worked(t, x) : Nat}}
  {{==}}

def labour_step(+a: Nat, +a1: Nat, +b: Nat, +b1: Nat, e: {{a == b : Nat}}, f: {{a1 == b1 : Nat}}) -> {{Nat.add(b, b1) == Nat.add(a, a1) : Nat}}:
  %e : {{Nat.add(_, b1) == Nat.add(a, a1) : Nat}}
  %f : {{Nat.add(a, _) == Nat.add(a, a1) : Nat}}
  {{==}}

def made_next(~t: M.Timing, +p: Nat, +x: Run, +y: B.Live, +e: {{B.step(emb(x)) == y : B.Live}}, h: {{C.made(~Run, ~mstep, ~(z => worked(t, z)), p, mstep(x)) == C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), p, y) : Nat}}) -> {{C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), p, B.step(emb(x))) == C.made(~Run, ~mstep, ~(z => worked(t, z)), p, mstep(x)) : Nat}}:
  %Equal.sym(B.Live, B.step(emb(x)), y, e) : {{C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), p, _) == C.made(~Run, ~mstep, ~(z => worked(t, z)), p, mstep(x)) : Nat}}
  Equal.sym(Nat, C.made(~Run, ~mstep, ~(z => worked(t, z)), p, mstep(x)), C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), p, y), h)

def labour_made(~t: M.Timing, u: Nat, +x: Run) ->
    {{C.made(~Run, ~mstep, ~(z => worked(t, z)), u, x) == C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), u, emb(x)) : Nat}}:
  match u:
    case 0n:
      {{==}}
    case 1n+(+p):
      labour_step(T.between(t, L.dial(emb(x)), L.dial(B.step(emb(x)))), C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), p, B.step(emb(x))), worked(t, x), C.made(~Run, ~mstep, ~(z => worked(t, z)), p, mstep(x)),
        labour_eq(t, x), made_next(~t, p, x, emb(mstep(x)), step_eq(x), labour_made(~t, p, mstep(x))))

def silicon_made(+u: Nat, +x: Run) ->
    {{C.made(~Run, ~mstep, ~(z => msold(mreport(z))), u, x) == C.made(~B.Live, ~B.step, ~B.silicon, u, emb(x)) : Nat}}:
  Equal.sym(Nat, C.made(~B.Live, ~B.step, ~B.silicon, u, emb(x)), C.made(~Run, ~mstep, ~(z => msold(mreport(z))), u, x),
    made_eq(~B.silicon, ~(z => msold(mreport(z))), ~(+z => silicon_eq(z)), u, x))

def behind_as(+a: Nat, +b: Nat, +owed: Nat, +per: Nat, +most: Nat, +u: Nat, e: {{a == b : Nat}}, h: T.Le(Nat.mul(owed, u), Nat.add(Nat.mul(per, a), most))) -> T.Le(Nat.mul(owed, u), Nat.add(Nat.mul(per, b), most)):
  %e : T.Le(Nat.mul(owed, u), Nat.add(Nat.mul(per, _), most))
  h

def sells_as(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +kept: Nat, e: {{a == b : Nat}}, f: {{c == d : Nat}}, h: T.Le(a, Nat.add(Nat.mul(40n, c), kept))) -> T.Le(b, Nat.add(Nat.mul(40n, d), kept)):
  %e : T.Le(_, Nat.add(Nat.mul(40n, d), kept))
  %f : T.Le(a, Nat.add(Nat.mul(40n, _), kept))
  h

def live_behind(~t: M.Timing, +owed: Nat, +per: Nat, +most: Nat, +x: Run, h: H.Behind(~Run, ~mstep, ~(z => worked(t, z)), owed, per, most, x)) ->
    H.Behind(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), owed, per, most, emb(x)):
  +u => behind_as(C.made(~Run, ~mstep, ~(z => worked(t, z)), u, x), C.made(~B.Live, ~B.step, ~(z => H.labour_in(~t, z)), u, emb(x)), owed, per, most, u, labour_made(~t, u, x), h(u))

def live_sells(+kept: Nat, +x: Run, h: H.Sells(~Run, ~mstep, ~(z => worked(M.Nominal{{}}, z)), ~(z => msold(mreport(z))), kept, x)) ->
    H.Sells(~B.Live, ~B.step, ~(z => H.labour_in(~M.Nominal{{}}, z)), ~B.silicon, kept, emb(x)):
  +u => sells_as(C.made(~Run, ~mstep, ~(z => worked(M.Nominal{{}}, z)), u, x), C.made(~B.Live, ~B.step, ~(z => H.labour_in(~M.Nominal{{}}, z)), u, emb(x)),
    C.made(~Run, ~mstep, ~(z => msold(mreport(z))), u, x), C.made(~B.Live, ~B.step, ~B.silicon, u, emb(x)), kept, labour_made(~M.Nominal{{}}, u, x), silicon_made(u, x), h(u))

# ---- The start, and the rates ----

def clock_new(t: M.Timing) -> Clock(t, 39n, 0):
  match t:
    case M.Float{{}}:
      ({{==}}, {{==}})
    case M.Nominal{{}}:
      ({{==}}, {{==}})

def store_new_c(+m: Nat, +l: Nat, +r: R.Rate) -> Store_c(m, l, r, 0n, 0n, Sk{{0n, 0n, False{{}}}}, P0{{}}, M.one(), 0n, 78n):
  (({{==}}, {{==}}), (A.zero_le(Nat.mul(Nat.mul(40n, m), 0n)), (A.zero_le(Nat.mul(200n, m)), (belt_new(), (Unit{{}},
    Inl{{@lin{{0 + x1 <= 200*mm + 8*ll ;; mm: m ;; ll: l ;; x1: Nat.mul(l, Nat.add(len_f(0n, P0{{}}), 1n)) ;; x1 <= 1*ll := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}})))))

def store_new_s(+m: Nat, +l: Nat, +r: R.Rate) -> Store_s(m, l, r, 0n, 0n, Sk{{0n, 0n, False{{}}}}, P0{{}}, M.one(), 0n, 78n):
  (({{==}}, {{==}}), (A.zero_le(Nat.mul(Nat.mul(20n, m), 0n)), (A.zero_le(Nat.mul(100n, m)), (belt_new(), (Unit{{}},
    Inl{{@lin{{0 + x1 <= 100*mm + 8*ll ;; mm: m ;; ll: l ;; x1: Nat.mul(l, Nat.add(len_f(0n, P0{{}}), 1n)) ;; x1 <= 1*ll := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}})))))

def belt_new() -> Belt_f(0n, P0{{}}, M.one()):
  (Unit{{}}, (({{==}}, {{==}}), Unit{{}}))

def order_new() -> Ord(44n, P0{{}}, 0n, P0{{}}, 0n, P0{{}}, 0n, Nil{{}}, [0n, 1n, 3n, 6n, 7n, 8n, 9n, 10n]):
  (({{==}}, {{==}}), (({{==}}, {{==}}), (Inl{{({{==}}, ({{==}}, {{==}}))}}, (Inl{{({{==}}, ({{==}}, {{==}}))}}, (Inl{{({{==}}, ({{==}}, {{==}}))}}, ({{==}}, ({{==}}, {{==}})))))))

def outlet_new() -> Outlet0(0n, 0n, 0n, P0{{}}, M.one(), 0n, 39n, 39n):
  (far_empty(0n), ({{==}}, (Inl{{{{==}}}}, Inl{{{{==}}}})))

def new_far() -> Far:
  Far{{39n, 39n, 0n, 0n, 0n, 0n, 0n}}

def aim_of(+r: R.Rate, +c: R.Rate, +s: R.Rate, +l: B.Luck) -> Aim:
  Aim{{H.per_of(r), H.owed_of(r), R.per_tick(c), R.per_tick(s), turn1(l), turn2(l)}}

def coal_use(r: R.Rate, c: R.Rate, +h: R.Le(r, c)) -> T.Le(Nat.mul(H.owed_of(r), R.den(R.per_tick(c))), Nat.mul(Nat.mul(40n, H.per_of(r)), R.num(R.per_tick(c)))):
  match r c:
    case R.Rate{{+a, +p}} R.Rate{{+n, +q}}:
      R.le_cast(Nat.mul(2n, Nat.mul(60n, Nat.mul(a, 1n+q))), Nat.mul(Nat.mul(2n, a), Nat.mul(60n, 1n+q)), Nat.mul(40n, Nat.mul(3n, Nat.mul(n, 1n+p))), Nat.mul(Nat.mul(40n, Nat.mul(3n, 1n+p)), n),
        Equal.sym(Nat, Nat.mul(Nat.mul(2n, a), Nat.mul(60n, 1n+q)), Nat.mul(2n, Nat.mul(60n, Nat.mul(a, 1n+q))), drawn_out(2n, a, 60n, 1n+q)),
        Equal.sym(Nat, Nat.mul(Nat.mul(40n, Nat.mul(3n, 1n+p)), n), Nat.mul(40n, Nat.mul(3n, Nat.mul(n, 1n+p))), drawn_deep(40n, 3n, 1n+p, n)),
        @lin{{2*(60*X) <= 40*(3*Y) ;; X: Nat.mul(a, 1n+q) ;; Y: Nat.mul(n, 1n+p) ;; X <= Y := h}}@)

def sand_use(r: R.Rate, s: R.Rate, +h: R.Le(R.scale(2n, r), s)) -> T.Le(Nat.mul(H.owed_of(r), R.den(R.per_tick(s))), Nat.mul(Nat.mul(20n, H.per_of(r)), R.num(R.per_tick(s)))):
  match r s:
    case R.Rate{{+a, +p}} R.Rate{{+n, +q}}:
      R.le_cast(Nat.mul(60n, Nat.mul(Nat.mul(2n, a), 1n+q)), Nat.mul(Nat.mul(2n, a), Nat.mul(60n, 1n+q)), Nat.mul(20n, Nat.mul(3n, Nat.mul(n, 1n+p))), Nat.mul(Nat.mul(20n, Nat.mul(3n, 1n+p)), n),
        R.mul_left(60n, Nat.mul(2n, a), 1n+q),
        Equal.sym(Nat, Nat.mul(Nat.mul(20n, Nat.mul(3n, 1n+p)), n), Nat.mul(20n, Nat.mul(3n, Nat.mul(n, 1n+p))), drawn_deep(20n, 3n, 1n+p, n)),
        @lin{{60*X <= 20*(3*Y) ;; X: Nat.mul(Nat.mul(2n, a), 1n+q) ;; Y: Nat.mul(n, 1n+p) ;; X <= Y := h}}@)

def drawn_out(+k: Nat, +a: Nat, +j: Nat, +q: Nat) -> {{Nat.mul(Nat.mul(k, a), Nat.mul(j, q)) == Nat.mul(k, Nat.mul(j, Nat.mul(a, q))) : Nat}}:
  %R.mul_left(a, j, q) : {{Nat.mul(Nat.mul(k, a), Nat.mul(j, q)) == Nat.mul(k, _) : Nat}}
  R.mul_assoc(k, a, Nat.mul(j, q))

def drawn_deep(+k: Nat, +j: Nat, +p: Nat, +n: Nat) -> {{Nat.mul(Nat.mul(k, Nat.mul(j, p)), n) == Nat.mul(k, Nat.mul(j, Nat.mul(n, p))) : Nat}}:
  %R.mul_comm(p, n) : {{Nat.mul(Nat.mul(k, Nat.mul(j, p)), n) == Nat.mul(k, Nat.mul(j, _)) : Nat}}
  %R.mul_assoc(j, p, n) : {{Nat.mul(Nat.mul(k, Nat.mul(j, p)), n) == Nat.mul(k, _) : Nat}}
  R.mul_assoc(k, Nat.mul(j, p), n)

# r is at most 3 a second: a smelter crafts once in 40 ticks.
def two_full(r: R.Rate, +h: R.Le(r, R.Rate{{3n, 0n}})) -> T.Le(H.owed_of(r), Nat.mul(2n, H.per_of(r))):
  match r:
    case R.Rate{{+a, +p}}:
      @lin{{2*X <= 2*(3*Y) ;; X: a ;; Y: 1n+p ;; x1: Nat.mul(a, 1n) ;; X <= x1 := A.le_of_eq(a, Nat.mul(a, 1n), Equal.sym(Nat, Nat.mul(a, 1n), a, A.mul_one(a))) ;; x1 <= 3*Y := h}}@

def per_some(r: R.Rate) -> T.Le(1n, H.per_of(r)):
  match r:
    case R.Rate{{a, +p}}:
      A.zero_le(Nat.add(p, Nat.mul(2n, 1n+p)))

def aimed_new(+t: M.Timing, +l: B.Luck, +r: R.Rate, +c: R.Rate, +s: R.Rate, +top: R.Le(r, R.Rate{{3n, 0n}}), +hc: R.Le(r, c), +hs: R.Le(R.scale(2n, r), s)) -> aimed(t, aim_of(r, c, s, l), new_far(), run0(t, l, c, s)):
  ({{==}}, (per_some(r), (two_full(r, top), (coal_use(r, c, hc), (sand_use(r, s, hs),
    (clock_new(t), (clock_new(t), (store_new_c(H.per_of(r), H.owed_of(r), R.per_tick(c)), (store_new_s(H.per_of(r), H.owed_of(r), R.per_tick(s)),
      (Inr{{{{==}}}}, (outlet_new(), ({{==}}, order_new()))))))))))))

def start_at(+c: R.Rate, +s: R.Rate, +t: M.Timing, +l: B.Luck) -> B.Live:
  L.start(L.Filed{{}}, B.Job{{two_fed(c, s), t, l}})

# At any r up to 3 silicon a second, and any supply that holds what r uses, the
# print keeps up for ever, for every luck and under both timings.
law two_keep_up:
  for +r: R.Rate
  for +top: R.Le(r, R.Rate{{3n, 0n}})
  for +c: R.Rate
  for +s: R.Rate
  for +coal: R.Le(r, c)
  for +sand: R.Le(R.scale(2n, r), s)
  for +l: B.Luck
  H.Steady(start_at(c, s, M.Nominal{{}}, l), start_at(c, s, M.Float{{}}, l), r)

def two_keep_up(r, top, c, s, coal, sand, l):
  +e = {{aim_of(r, c, s, l) : Aim}}
  +n = {{aimed_new(M.Nominal{{}}, l, r, c, s, top, coal, sand) : aimed(M.Nominal{{}}, aim_of(r, c, s, l), new_far(), run0(M.Nominal{{}}, l, c, s))}}
  %Equal.sym(B.Live, start_at(c, s, M.Nominal{{}}, l), emb(run0(M.Nominal{{}}, l, c, s)), init_eq(M.Nominal{{}}, l, c, s)) : H.Steady(_, start_at(c, s, M.Float{{}}, l), r)
  %Equal.sym(B.Live, start_at(c, s, M.Float{{}}, l), emb(run0(M.Float{{}}, l, c, s)), init_eq(M.Float{{}}, l, c, s)) : H.Steady(emb(run0(M.Nominal{{}}, l, c, s)), _, r)
  ((coal_most(e), live_behind(~M.Nominal{{}}, owes(e), part(e), coal_most(e), run0(M.Nominal{{}}, l, c, s), run_behind(~M.Nominal{{}}, e, new_far(), run0(M.Nominal{{}}, l, c, s), n))),
    ((400n, live_sells(400n, run0(M.Nominal{{}}, l, c, s), run_sells(e, new_far(), run0(M.Nominal{{}}, l, c, s), n))),
      (coal_most(e), live_behind(~M.Float{{}}, owes(e), part(e), coal_most(e), run0(M.Float{{}}, l, c, s), run_behind(~M.Float{{}}, e, new_far(), run0(M.Float{{}}, l, c, s), aimed_new(M.Float{{}}, l, r, c, s, top, coal, sand))))))
''')
open('f.b','w').write('\n'.join(o))
