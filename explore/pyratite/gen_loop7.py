# The choice between the mixer's cases and the loop of gen_loop.py (run by it).
FC = f'+o2: {{u0 == 1n : Nat}}, +dd: Did(1n, wk, p, p0, tm)'
ATH = f'{CTXA}, 1n+f, {SAI}, inv'
R79 = 'A.mul_le_mul_r(r, 79n, D, Be.left_most(tm, r, p, left_of(%s)))' % ATH
def rdy(cp, ca, cs, cc, v, ep='ep', ea='ea', es='es', ec='ec'): return f'Equal.trans(Bool, {RD}, {v}, {v}, ready_is(late, t, a, s, c, {cp}, {ca}, {cs}, {cc}, {ep}, {ea}, {es}, {ec}), {{==}})'
out += f'''def over_r({CD}, +f: Nat, {SD}, +inv: {INV0}, {FACTS2}, bb: M.Both({{r == 0n : Nat}}, Be.Left(tm, 79n, {PO})), +dd: Did(1n, wk, p, p0, tm)) -> {RES(vv0)}:
  (+re, bl) = bb
  over({CA}, f, {nOr}, O, (%re : {inv('1n+f', todo='0n <> todo', r='_')}; inv), o2, ep, el, ha, hs, hc, bl, dd)

def works(cl: Bool, {CD}, +f: Nat, {SD}, +inv: {INV0}, {FC}, +ep: {{power(late, t) == True{{}} : Bool}}, +ha: T.Le(2n, a), +hs: T.Le(2n, s), +hc: T.Le(1n, c), +el: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == cl : Bool}}) -> {RES(vv0)}:
  match cl:
    case True{{}}:
      mix_step({CA}, f, {SA}, inv, o2, {rdy('True{}','True{}','True{}','True{}','True{}', ea='ha', es='hs', ec='hc')}, ep, el, Be.beat_on(tm, r, p, left_of({ATH}), el), behind({ATH}), dd)
    case False{{}}:
      over_r({CA}, f, {SA}, inv, o2, ep, el, ha, hs, hc, Be.beat_over(tm, r, p, left_of({ATH}), el), dd)

def choose(cp: Bool, ca: Bool, cs: Bool, cc: Bool, {CD}, +f: Nat, {SD}, +inv: {INV0}, {FC}, +ep: {{power(late, t) == cp : Bool}}, +ea: {{Nat.is_le(2n, a) == ca : Bool}}, +es: {{Nat.is_le(2n, s) == cs : Bool}}, +ec: {{Nat.is_le(1n, c) == cc : Bool}}) -> {RES(vv0)}:
  match cp ca cs cc:
    case False{{}} +ca +cs +cc:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy('False{}','ca','cs','cc','False{}')}, (%ep : Cold(_, lag, top); cold_of({ATH})))
    case True{{}} False{{}} +cs +cc:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy('True{}','False{}','cs','cc','False{}')}, idle_b(L, rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, u5, in_of_5({ATH}), fE0, 1n, top, Nat.mul(79n, D), few(1n, a, ea), {R79}, f9))
    case True{{}} True{{}} False{{}} +cc:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy('True{}','True{}','False{}','cc','False{}')}, idle_b(S, rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, u1, in_of_1({ATH}), fE1, 1n, top, Nat.mul(79n, D), few(1n, s, es), {R79}, f9))
    case True{{}} True{{}} True{{}} False{{}}:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy('True{}','True{}','True{}','False{}','False{}')}, idle_b(C, rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, u6, in_of_6({ATH}), fE2, 0n, top, Nat.mul(79n, D), few(0n, c, ec), {R79}, f9C))
    case True{{}} True{{}} True{{}} True{{}}:
      works(U32.is_lt(Be.after(tm, p), Be.full(tm)), {CA}, f, {SA}, inv, o2, dd, ep, ea, es, ec, {{==}})

def seat_of_0({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Or.Seat(Tu.Of{{0n}}, done, todo, Or.awake(0n), u0):
{split()}  seat_0(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo)

def vis_0.go({CD}, +f: Nat, {SD}, +inv: {INV0}, own: M.Both({{Nat.is_eq(0n, 60n) == False{{}} : Bool}}, {{u0 == 1n : Nat}})) -> {RES(vv0)}:
  (o1, +o2) = own
  choose(power(late, t), Nat.is_le(2n, a), Nat.is_le(2n, s), Nat.is_le(1n, c), {CA}, f, {SA}, inv, o2, (%o2 : Did(_, wk, p, p0, tm); did_of({ATH})), {{==}}, {{==}}, {{==}}, {{==}})

def vis_0({CD}, +f: Nat, {SD}, +inv: {INV0}) -> {RES(vv0)}:
  vis_0.go({CA}, f, {SA}, inv, Or.seat_own(0n, done, todo, 0n, u0, seat_of_0({ATH}), {{==}}))

# ---- The loop ----

def ord_past({ORDD}) -> Or.Cnt(Tu.Past{{11n}}, done, todo, 0n):
  (h0, z0) = h
  (h1, z1) = z0
  (h3, z3) = z1
  (h5, z5) = z3
  (h6, z6) = z5
  (hp, z7) = z6
  (g1, g2) = hp
  g1

def ord_fuel({ORDD}) -> Or.Fuel(todo, o, f):
  (h0, z0) = h
  (h1, z1) = z0
  (h3, z3) = z1
  (h5, z5) = z3
  (h6, z6) = z5
  (hp, z7) = z6
  (hr, hf) = z7
  hf

def past_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Or.Cnt(Tu.Past{{11n}}, done, todo, 0n):
{split()}  ord_past(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo)

def fuel_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Or.Fuel(todo, Or.slept(nap(O)), f):
{split()}  ord_fuel(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo)

# Whichever block is next.
def any_visit(i: Nat, {CD}, +f: Nat, {SD}, +inv: {inv('1n+f', todo='Con{i, todo}')}) -> Res({CTXA}, f, Se.visit(tm, late, codes, t, i, {WM})):
  match i:
''' + ''.join(f'''    case {i}n:
      vis_{i}({CA if i in (0,1,3,5,6) else CTXA}, f, {SA}, inv)
''' for i in range(11)) + f'''    case 11n++j:
      Empty.absurd(Res({CTXA}, f, Se.visit(tm, late, codes, t, 11n+j, {WM})), Or.in_range(11n+j, 11n, done, todo, past_of({CTXA}, 1n+f, {S_(todo='Con{11n+j, todo}')}, inv), A.zero_le(j)))

def empty(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{{}}:
      True{{}}
    case Con{{x, r}}:
      False{{}}

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{{{SA}}}:
      todo

# At the end of the loop nothing is left to visit.
def End({CTX}, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, St, x => M.Both({{w == work_st(x) : G.Work}}, M.Both(M.Yes(empty(todo_of(x))), Inv_st({CTXA}, f, x)))>>

def onward({CTX}, +f: Nat, +w: G.Work, rs2: Res({CTXA}, f, w), k: @+x: St -> @+h: Inv_st({CTXA}, f, x) -> End({CTXA}, G.run(f, {PP}, t, work_st(x)))) -> End({CTXA}, G.run(f, {PP}, t, w)):
  (+x, eh) = rs2
  (+e, +h) = eh
  %Equal.sym(G.Work, w, work_st(x), e) : End({CTXA}, G.run(f, {PP}, t, _))
  k(x, h)

def loop(f: Nat, {CD}, x: St, +inv: Inv_st({CTXA}, f, x)) -> End({CTXA}, G.run(f, {PP}, t, work_st(x))):
  match f x:
    case 0n St{{{', '.join('Nil{}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      (0n, (St{{{S_(todo='Nil{}')}}}, ({{==}}, ({{==}}, inv))))
    case 0n St{{{', '.join('Con{+i, +rest}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      Empty.absurd(End({CTXA}, G.run(0n, {PP}, t, {work(todo='Con{i, rest}')})), M.clash(fuel_of({CTXA}, 0n, {S_(todo='Con{i, rest}')}, inv)))
    case 1n++g St{{{', '.join('Nil{}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      (1n+g, (St{{{S_(todo='Nil{}')}}}, ({{==}}, ({{==}}, inv))))
    case 1n++g St{{{', '.join('Con{+i, +rest}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      onward({CTXA}, g, Se.visit(tm, late, codes, t, i, {work(todo='rest')}), any_visit(i, {CA}, g, {S_(todo='rest')}, inv), x2 => h => loop(g, {CA}, x2, h))
'''
