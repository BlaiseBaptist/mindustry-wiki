# Writes src_bend/WeaverPairRuns.bend: the 4x3 with two weavers over any arrivals.
from gen_pairnext import *
RA = [(n, 'R.Rate') for n in ('ra', 'rb', 'rc')]
BO = [f'Ru.b{i}_of(h)' for i in range(3)]
FEEDS = '[' + ', '.join(f'G.Feed{{Some{{{b[1]}n}}, Game.{b[3]}{{}}, {b[4]}n, {b[2]}n, {RA[b[2]][0]}}}' for b in BE) + ']'
XS = 'Nat.add(top, Nat.add(Nat.mul(3n, V), Nat.mul(187n, D)))'
VL = [('gV', 'T.Le(V, Nat.mul(80n, D))')]
s = HEAD.replace('import ./WeaverPairWhole', 'import ./WeaverPairNext.bend as Pn\nimport ./WeaverRuns.bend as Ru\nimport ./WeaverClose.bend as Cl\nimport ./GenLaw.bend as L\nimport ./WeaverPairWhole') + f'''# The 4x3 with two weavers over any arrivals that keep the guarantee: what it sells under
# Nominal timing and what the weavers work under Float never fall behind by more than a
# constant.
# Written by explore/phase/gen_pairruns.py and fill.py.

# The print as a plant, whatever rates its inlets are connected for. nm: the makers that are counted.
def plant(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, {dec(RA)}, +nm: Nat) -> G.Plant:
  G.Plant{{{PT}, {FEEDS}, nm}}

# The weavers' steps, as the law counts work.
def seen_work(u: Pw.Id, +clock: Nat, +wa: Nat, +wb: Nat, {dec(QD)}, +warm: Bool, da: Lo.Did(0n, wa, Pw.craft_0_of(u), p0, M.Float{{}}), db: Lo.Did(0n, wb, Pw.craft_1_of(u), p1, M.Float{{}})) ->
    T.Le(Nat.add(wa, wb), L.between(Pw.state_of(Pw.Id{{{arg(QD)}}}, clock, warm), Pw.state_of(u, B.later(clock), True{{}}), 9n)):
  match u:
    case Pw.Id{{{', '.join('+u_' + n for n, _ in QD)}}}:
      match u_L u_S u_C u_O L S C O:
        case {' '.join(f'On.Bt{{+b{k}, +w{k}, +n{k}}}' for k in range(8))}:
          +ha = {{Ru.counts(wa, u_p0, p0, da) : T.Le(wa, M.ones(U32.is_eq(u_p0, L.paced(13421773, 1073741824, p0))))}}
          +hb = {{Ru.counts(wb, u_p1, p1, db) : T.Le(wb, M.ones(U32.is_eq(u_p1, L.paced(13421773, 1073741824, p1))))}}
          @lin{{{{ wa + wb <= x + (y + 0) ||| wa <= x :: ha ||| wb <= y :: hb ||| x := M.ones(U32.is_eq(u_p0, L.paced(13421773, 1073741824, p0))) ||| y := M.ones(U32.is_eq(u_p1, L.paced(13421773, 1073741824, p1))) }}}}

def held_most(O: On.Bt) -> T.Le(Lo.held(O), 3n):
  match O:
    case On.Bt{{Li.P0{{}}, low, n}}:
      {{==}}
@each P, vs in P1 | h0 || P2 | h0, h1 || P3 | h0, h1, h2
    case On.Bt{{Li.{{{{P}}}}{{{{{{vs}}}}}}, low, n}}:
      {{==}}
@end

'''
FXL = [z for z in ENV if z[0] != 't'] + NUMQ + EW + GU + RA + FACT2 + GF + HM + VL
SWEEP = dict(q='', )
def kind(nm, tm, gauge, out_, unit, start, konst, doc, body):
    fx = [z for z in FXL if z[0] != 'tm']; fd, fa = dec(fx).replace('(tm,', f'({tm},'), arg(fx)
    st = 'Pw.state_of(u, clock, warm)'; m = f'plant({tm}, late, ca, cb, ra, rb, rc, {gauge})'
    qh = lambda gs: arg(NUMQ) + ', ew0, ew1, ew2, ' + gs
    q = lambda u, gs, c: f'Pw.Quiet_id({tm}, {qh(gs)}, {c}, {u})'
    seen = lambda w, x: ', '.join(f'+e{i}: M.Yes(S.settles(L.seen({w}, {i}n, {m}, {x}), R.Rate{{gn{i}, gp{i}}}, g{i}))' for i in range(3))
    claim = lambda w, u, x: f'T.Le(Nat.add({start}({u}), Nat.mul(N, S.ticks({w}))), Nat.add(Nat.mul({unit}, L.gained(~{out_}, {w}, {m}, {x})), {konst}))'
    QO = arg(QD, **OPEN); OP = f'Pw.Id{{{QO}}}'; OPD = 'Pw.Id{' + re.sub(r'(?<![\w.])([a-zA-Z]\w*)(?=[,}]|$)', r'+\1', QO) + '}'
    sub = lambda t: re.sub(r'\bc([012])_', r'Ru.b\1_of(h)', t).replace('Pa.parts(tm,', f'Pa.parts({tm},')
    EE = sub(TICK).replace(', 0n}, G.State', f', {gauge}}}, G.State'); mt = f'G.Plant{{Pa.parts({tm}, late, ca, cb), Tk.feeds({", ".join(BO)}), {gauge}}}'
    AL = arg(ALLL, tm=tm, c0_=BO[0], c1_=BO[1], c2_=BO[2])
    G_ = [f'Wh.owes(Ne.lev({EE}, {i}n), gn{i}, gp{i}, {BO[i]}, g{i})' for i in range(3)]; GG = ', '.join(G_)
    left = lambda i: f'T.Le({G_[i]}, gp{i})'; rest = lambda i: f'M.Yes(S.settles(L.seen(rest, {i}n, {m}, L.live_state(G.after({mt}, {EE}))), R.Rate{{gn{i}, gp{i}}}, {G_[i]}))'
    opened = f'Pw.state_of({OP}, clock, warm)'; st2 = 'Pw.state_of(u2, B.later(clock), True{})'
    nxt = f'Pn.On_it({tm}, {arg(NUMQ)}, ew0, ew1, ew2, {GUA}, {", ".join(BO)}, g0, g1, g2, B.later(clock), p0, p1, Nat.add(lagS, N), Nat.add(lag, N), {EE})'
    stepL = [z for z in ALLL if z[0] not in ('tm', 'c0_', 'c1_', 'c2_')]
    d = dict(EE=EE, m=m, mt=mt, opened=opened, st2=st2, QO=QO)
    return f'''# ---- {doc} ----

def {nm}_step({dec(stepL).replace('(tm,', f'({tm},')}, +h: S.Haul, +rest: +List<S.Haul>, {dec(RA)}, nx: {nxt},
  k: @+u2: Pw.Id -> @+q2: {q('u2', GG, 'B.later(clock)')} -> @+sold: Nat -> @+eq: {{{EE} == G.After{{{st2}, sold}} : G.After}} -> {claim('rest', 'u2', st2)}) ->
    {claim('Con{h, rest}', OP, opened)}:
  (+u2, v0) = nx
  (+sold, v1) = v0
  (+wa, v2) = v1
  (+wb, v3) = v2
  (+eq, v4) = v3
  (+q2, v5) = v4
  (+hs, v6) = v5
  (+hl, di) = v6
{body(d)}

def {nm}(w: +List<S.Haul>, {fd}, {dec(GD)}, +clock: Nat, +warm: Bool, u: Pw.Id, +qu: {q('u', 'g0, g1, g2', 'clock')}, +cw: Lo.Cold(warm, Nat.add(Pw.lag_of(u), N), top), {seen('w', st)}) ->
    {claim('w', 'u', st)}:
  match w:
    case Nil{{}}:
      {nm}_end({fa}, g0, g1, g2, clock, u, qu)
    case Con{{+h, +rest}}:
      match u:
        case {OPD}:
          +bt = {{Ru.bits(S.brings_of(h)) : M.Both({{S.nth_bool(S.brings_of(h), 0n) == Ru.b0_of(h) : Bool}}, M.Both({{S.nth_bool(S.brings_of(h), 1n) == Ru.b1_of(h) : Bool}}, {{S.nth_bool(S.brings_of(h), 2n) == Ru.b2_of(h) : Bool}}))}}
''' + ''.join(f'''          +tw{i} = {{Ru.split({EE}, h, {i}n, {BO[i]}, gn{i}, gp{i}, g{i}, {mt}, {m}, rest, Ru.bit{i}(S.brings_of(h), bt), e{i}) : M.Both({left(i)}, {rest(i)})}}
''' for i in range(3)) + ''.join(f'''          +st_{i} = {{M.snd({left(i)}, {rest(i)}, tw{i}) : {rest(i)}}}
''' for i in range(3)) + f'''          {nm}_step({arg(stepL)}, h, rest, ra, rb, rc, Pn.next({AL}, qu, Ru.cold_of(late, warm, clock, Nat.add(lag, N), top, cw), ({', '.join(('(' if i == 1 else '') + f"M.fst({left(i)}, {rest(i)}, tw{i})" for i in range(3))}))),
            u2 => q2 => sold => eq => {nm}(rest, {fa}, {GG}, B.later(clock), True{{}}, u2, q2, Unit{{}}, ''' + ', '.join(f'(%eq : M.Yes(S.settles(L.seen(rest, {i}n, {m}, L.live_state(G.after({mt}, _))), R.Rate{{gn{i}, gp{i}}}, {G_[i]})); st_{i})' for i in range(3)) + '))\n\n'
def body_s(d): return f'''  %Equal.sym(G.After, {d['EE']}, G.After{{{d['st2']}, sold}}, eq) :
    T.Le(Nat.add(lagS, Nat.mul(N, S.ticks(Con{{h, rest}}))), Nat.add(Nat.mul(V, Nat.add(G.report_of(_), L.gained(~G.report, rest, {d['m']}, L.live_state(G.after({d['mt']}, _))))), {XS}))
  Ru.sells_sum(N, S.ticks(rest), V, sold, L.gained(~G.report, rest, {d['m']}, {d['st2']}), {XS}, lagS, Pw.lagS_of(u2), hs, k(u2, q2, sold, eq))'''
def body_w(d): return f'''  (da, db) = di
  %Equal.sym(G.After, {d['EE']}, G.After{{{d['st2']}, sold}}, eq) :
    T.Le(Nat.add(lag, Nat.mul(N, S.ticks(Con{{h, rest}}))), Nat.add(Nat.mul(D, Nat.add(L.between({d['opened']}, L.live_state(G.after({d['mt']}, _)), 9n), L.gained(~(q => L.work(q)), rest, {d['m']}, L.live_state(G.after({d['mt']}, _))))), top))
  Ru.works_sum(N, S.ticks(rest), D, Nat.add(wa, wb), L.between({d['opened']}, {d['st2']}, 9n), L.gained(~(q => L.work(q)), rest, {d['m']}, {d['st2']}), top, lag, Pw.lag_of(u2), hl, seen_work(u2, clock, wa, wb, {d['QO']}, warm, da, db), k(u2, q2, sold, eq))'''
def ends(nm, tm, goal, call):
    fx = [z for z in FXL if z[0] != 'tm']
    return f'''def {nm}_end({dec(fx).replace('(tm,', f'({tm},')}, {dec(GD)}, +clock: Nat, u: Pw.Id, qu: Pw.Quiet_id({tm}, {arg(NUMQ)}, ew0, ew1, ew2, g0, g1, g2, clock, u)) -> {goal}:
  match u:
    case Pw.Id{{{', '.join('+' + n for n, _ in QD)}}}:
      (od, v0) = qu
      (cq, v1) = v0
      (i0, v2) = v1
      (i1, v3) = v2
      (i2, v4) = v3
      (lf, v5) = v4
      (o, v6) = v5
      (+pe, v7) = v6
      (kz, v8) = v7
      (+lt, v9) = v8
      (se, v10) = v9
      {call}

'''
s += f'''# What waits in the weavers' stores is worth less than what was sold early.
def stock(+m: Nat, +e: Nat, +k: Nat, +r: Nat, +V: Nat, +D: Nat, +h: T.Le(Nat.add(Nat.mul(240n, k), Nat.add(Nat.mul(80n, m), Nat.add(Nat.mul(16n, e), Nat.mul(3n, Nat.add(0n, 0n))))), Nat.add(86n, Nat.mul(3n, r))), +gV: T.Le(V, Nat.mul(80n, D))) -> T.Le(Nat.mul(k, V), Nat.add(Nat.mul(29n, D), Nat.mul(r, D))):
  +h1 = {{A.mul_le_mul_l(k, V, Nat.mul(80n, D), gV) : T.Le(Nat.mul(k, V), Nat.mul(k, Nat.mul(80n, D)))}}
  +h2 = {{A.le_of_eq(Nat.mul(k, Nat.mul(80n, D)), Nat.mul(Nat.mul(80n, k), D), Equal.trans(Nat, Nat.mul(k, Nat.mul(80n, D)), Nat.mul(Nat.mul(k, 80n), D), Nat.mul(Nat.mul(80n, k), D), Equal.sym(Nat, Nat.mul(Nat.mul(k, 80n), D), Nat.mul(k, Nat.mul(80n, D)), A.mul_assoc(k, 80n, D)), Equal.cong(Nat, Nat, z => Nat.mul(z, D), Nat.mul(k, 80n), Nat.mul(80n, k), A.mul_comm(k, 80n)))) : T.Le(Nat.mul(k, Nat.mul(80n, D)), Nat.mul(Nat.mul(80n, k), D))}}
  +h3 = {{A.mul_le_mul_r(Nat.mul(80n, k), Nat.add(29n, r), D, Cl.cancel(2n, Nat.mul(80n, k), Nat.add(29n, r), @lin{{{{ 3*(80*k) <= 3*(29 + r) ||| 240*k + (80*m + (16*e + 3*(0 + 0))) <= 86 + 3*r :: h }}}}, A.lt_or_ge(Nat.add(29n, r), Nat.mul(80n, k)))) : T.Le(Nat.mul(Nat.mul(80n, k), D), Nat.mul(Nat.add(29n, r), D))}}
  +h4 = {{A.le_of_eq(Nat.mul(Nat.add(29n, r), D), Nat.add(Nat.mul(29n, D), Nat.mul(r, D)), A.add_mul(29n, r, D)) : T.Le(Nat.mul(Nat.add(29n, r), D), Nat.add(Nat.mul(29n, D), Nat.mul(r, D)))}}
  @lin{{{{ a <= 29*D + rD ||| a <= b :: h1 ||| b <= c :: h2 ||| c <= d :: h3 ||| d <= 29*D + rD :: h4 ||| a := Nat.mul(k, V) ||| b := Nat.mul(k, Nat.mul(80n, D)) ||| c := Nat.mul(Nat.mul(80n, k), D) ||| d := Nat.mul(Nat.add(29n, r), D) ||| rD := Nat.mul(r, D) }}}}

def sells_end.at(+lagS: Nat, +rD: Nat, +lag: Nat, +n: Nat, +k: Nat, +V: Nat, +D: Nat, +top: Nat, +N: Nat, +h: T.Le(Nat.add(lagS, rD), Nat.add(lag, Nat.add(Nat.mul(Nat.add(n, k), V), Nat.mul(238n, D)))), +lt: T.Le(lag, top), +hn: T.Le(n, 3n), +hk: T.Le(Nat.mul(k, V), Nat.add(Nat.mul(29n, D), rD))) -> T.Le(Nat.add(lagS, Nat.mul(N, 0n)), Nat.add(Nat.mul(V, 0n), {XS})):
  +m = {{A.mul_le_mul_r(n, 3n, V, hn) : T.Le(Nat.mul(n, V), Nat.mul(3n, V))}}
  +a = {{A.le_of_eq(Nat.mul(Nat.add(n, k), V), Nat.add(Nat.mul(n, V), Nat.mul(k, V)), A.add_mul(n, k, V)) : T.Le(Nat.mul(Nat.add(n, k), V), Nat.add(Nat.mul(n, V), Nat.mul(k, V)))}}
  %Equal.sym(Nat, Nat.mul(N, 0n), 0n, A.mul_zero(N)) : T.Le(Nat.add(lagS, _), Nat.add(Nat.mul(V, 0n), {XS}))
  @lin{{{{ lagS + 0 <= v0 + (top + (3*V + 187*D)) ||| lagS + rD <= lag + (nk + 238*D) :: h ||| lag <= top :: lt ||| nV <= 3*V :: m ||| nk <= nV + kV :: a ||| kV <= 29*D + rD :: hk ||| nk := Nat.mul(Nat.add(n, k), V) ||| nV := Nat.mul(n, V) ||| kV := Nat.mul(k, V) ||| v0 := Nat.mul(V, 0n) }}}}

'''
s += ends('sells', 'M.Nominal{}', f'T.Le(Nat.add(Pw.lagS_of(u), Nat.mul(N, 0n)), Nat.add(Nat.mul(V, 0n), {XS}))', f'sells_end.at(lagS, Nat.mul({RSUM}, D), lag, Lo.held(O), Nat.add(k0, k1), V, D, top, N, se, lt, held_most(O), stock(m, Pw.till(clock), Nat.add(k0, k1), {RSUM}, V, D, pe, gV))')
s += ends('works', 'M.Float{}', 'T.Le(Nat.add(Pw.lag_of(u), Nat.mul(N, 0n)), Nat.add(Nat.mul(D, 0n), top))', 'Ru.works_end.at(lag, D, top, N, lt)')
s += kind('sells', 'M.Nominal{}', '0n', 'G.report', 'V', 'Pw.lagS_of', XS, 'What is sold, under Nominal timing', body_s)
s += kind('works', 'M.Float{}', '9n', '(q => L.work(q))', 'D', 'Pw.lag_of', 'top', 'What the weavers work, under Float timing', body_w)
if __name__ == '__main__': open('explore/phase/src_bend/WeaverPairRuns.bend', 'w').write(s)
