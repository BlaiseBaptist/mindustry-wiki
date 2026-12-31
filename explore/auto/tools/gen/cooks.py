src=open('/tmp/gen/meal.py').read()
g=open('/home/user/mindustry-wiki/model/AutoMeal.bend').read()
imp=g[:g.index("# What the update of a smelter does")].replace("import ./AutoMelt.bend as Me\n","import ./AutoMeal.bend as Ml\nimport ./AutoMelt.bend as Me\n")
POT="Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}"
BA=f"t, {POT}, ready, n, lf, k, fin, a, s, m2, q"
BP="+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +clock: U32, +turn: Nat, +rest: Nat, +ready: Bool, +n: Nat, +lf: Nat, +k: Nat, +fin: Nat, +a: Nat, +s: Nat, +m2: Nat, +q: U32"
OWN="e, t, i, near, xs, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, M.Coal{}, m, o, g, quick, side, z, n0, top, had"
U="Bk.Owner{"+OWN+"}"
X="Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}"
PO="+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +did0: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +m: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat"
AO="e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had"
PE="+p: B.Part, +c0: B.Cell, +clock: U32, +turn: Nat, +fire: Bool, +ready: Bool"
AE="p, c0, clock, turn, fire, ready"
SITE=f"Site({AO}, {AE})"
Y="Sp.Melt{False{}, d, o, g, a, s, m2, Nat.sub(39n, lf), lf}"
TS="Sp.r_t(S.h_r(e))"
B2=f"Bk.Books({TS}, {POT}, ready, n, lf, k, fin, a, s, m2, q)"
BA2=f"{TS}, {POT}, ready, n, lf, k, fin, a, s, m2, q"
H=imp+f'''# The whole update of a smelter.

# ---- The books tell the counts ----

def left_is(+lf: Nat, +h: T.Le(lf, 39n)) -> {{Nat.add(Nat.sub(39n, lf), lf) == 39n : Nat}}:
  Equal.trans(Nat, Nat.add(Nat.sub(39n, lf), lf), Nat.add(lf, Nat.sub(39n, lf)), 39n, A.add_comm(Nat.sub(39n, lf), lf), A.add_sub_of_le(lf, 39n, h))

def all_num(t: M.Timing, +m0: Nat, +m1: Nat, +n: Nat, +fin: Nat, +rest: Nat, +lf: Nat, +steps: Nat, +st2: Nat, +d: Nat, +h1: T.Le(Nat.add(m0, fin), Nat.add(m1, n)), +h2: Bk.Honest(t, Nat.add(d, lf), Nat.add(rest, Nat.mul(40n, fin))), +e1: {{Nat.add(steps, rest) == 39n : Nat}}, +e2: {{Nat.add(st2, lf) == 39n : Nat}}) ->
    Bk.Honest(t, Nat.add(d, Nat.add(Nat.mul(40n, m0), steps)), Nat.add(Nat.add(Nat.mul(40n, m1), st2), Nat.mul(40n, n))):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      T.lin(T.Claim{{T.Plus{{T.V{{8n}}, T.Plus{{T.Times{{40n, T.V{{0n}}}}, T.V{{6n}}}}}}, T.Plus{{T.Plus{{T.Times{{40n, T.V{{1n}}}}, T.V{{7n}}}}, T.Times{{40n, T.V{{2n}}}}}}}},
        [T.Claim{{T.Times{{40n, T.Plus{{T.V{{0n}}, T.V{{3n}}}}}}, T.Times{{40n, T.Plus{{T.V{{1n}}, T.V{{2n}}}}}}}}, T.Claim{{T.Plus{{T.V{{8n}}, T.V{{5n}}}}, T.Plus{{T.V{{4n}}, T.Times{{40n, T.V{{3n}}}}}}}}, T.Claim{{T.Plus{{T.V{{6n}}, T.V{{4n}}}}, T.K{{39n}}}}, T.Claim{{T.K{{39n}}, T.Plus{{T.V{{7n}}, T.V{{5n}}}}}}],
        [m0, m1, n, fin, rest, lf, steps, st2, d], (A.mul_le_mul_l(40n, Nat.add(m0, fin), Nat.add(m1, n), h1), (h2, (A.le_of_eq(Nat.add(steps, rest), 39n, e1), (A.le_of_eq(39n, Nat.add(st2, lf), Equal.sym(Nat, Nat.add(st2, lf), 39n, e2)), Unit{{}})))), {{==}})

def pay_num(+m0: Nat, +m1: Nat, +n: Nat, +fin: Nat, +rest: Nat, +lf: Nat, +steps: Nat, +st2: Nat, +h1: T.Le(Nat.add(m1, n), Nat.add(m0, fin)), +h2: T.Le(Nat.add(rest, Nat.mul(40n, fin)), 1n+lf), +e1: {{Nat.add(steps, rest) == 39n : Nat}}, +e2: {{Nat.add(st2, lf) == 39n : Nat}}) ->
    T.Le(Nat.add(Nat.add(Nat.mul(40n, m1), st2), Nat.mul(40n, n)), 1n+Nat.add(Nat.mul(40n, m0), steps)):
  T.lin(T.Claim{{T.Plus{{T.Plus{{T.Times{{40n, T.V{{1n}}}}, T.V{{7n}}}}, T.Times{{40n, T.V{{2n}}}}}}, T.Plus{{T.K{{1n}}, T.Plus{{T.Times{{40n, T.V{{0n}}}}, T.V{{6n}}}}}}}},
    [T.Claim{{T.Times{{40n, T.Plus{{T.V{{1n}}, T.V{{2n}}}}}}, T.Times{{40n, T.Plus{{T.V{{0n}}, T.V{{3n}}}}}}}}, T.Claim{{T.Plus{{T.V{{4n}}, T.Times{{40n, T.V{{3n}}}}}}, T.Plus{{T.K{{1n}}, T.V{{5n}}}}}}, T.Claim{{T.Plus{{T.V{{7n}}, T.V{{5n}}}}, T.K{{39n}}}}, T.Claim{{T.K{{39n}}, T.Plus{{T.V{{6n}}, T.V{{4n}}}}}}],
    [m0, m1, n, fin, rest, lf, steps, st2], (A.mul_le_mul_l(40n, Nat.add(m1, n), Nat.add(m0, fin), h1), (h2, (A.le_of_eq(Nat.add(st2, lf), 39n, e2), (A.le_of_eq(39n, Nat.add(steps, rest), Equal.sym(Nat, Nat.add(steps, rest), 39n, e1)), Unit{{}})))), {{==}})

def one_up(+x: Nat, +l: Nat, +y: Nat, +lf: Nat, +d: Nat, +h: T.Le(Nat.add(x, l), Nat.add(y, Nat.add(lf, d)))) -> T.Le(Nat.add(x, 1n+l), Nat.add(Nat.add(y, 1n+lf), d)):
  T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.Plus{{T.K{{1n}}, T.V{{1n}}}}}}, T.Plus{{T.Plus{{T.V{{2n}}, T.Plus{{T.K{{1n}}, T.V{{3n}}}}}}, T.V{{4n}}}}}}, [T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.Plus{{T.V{{2n}}, T.Plus{{T.V{{3n}}, T.V{{4n}}}}}}}}], [x, l, y, lf, d], (h, Unit{{}}), {{==}})

def one_down(+x: Nat, +l: Nat, +y: Nat, +lf: Nat, +h: T.Le(Nat.add(y, lf), Nat.add(x, l))) -> T.Le(Nat.add(y, 1n+lf), Nat.add(x, 1n+l)):
  T.lin(T.Claim{{T.Plus{{T.V{{2n}}, T.Plus{{T.K{{1n}}, T.V{{3n}}}}}}, T.Plus{{T.V{{0n}}, T.Plus{{T.K{{1n}}, T.V{{1n}}}}}}}}, [T.Claim{{T.Plus{{T.V{{2n}}, T.V{{3n}}}}, T.Plus{{T.V{{0n}}, T.V{{1n}}}}}}], [x, l, y, lf], (h, Unit{{}}), {{==}})

def fine_is({BP}, +steps: Nat, +d: Bool, +b: Bk.Books({BA}), +ed: {{k == M.ones(d) : Nat}}, +e1: {{Nat.add(steps, rest) == 39n : Nat}}) -> Ml.Fine(t, coal, sand, made, steps, rest, a, s, m2, Nat.sub(39n, lf), lf, n, d):
  +cx = {{(%ed : T.Le(Nat.add(Nat.mul(40n, coal), rest), Nat.add(Nat.mul(40n, a), Nat.add(lf, _)))
    Bk.books_cx({BA}, b)) : T.Le(Nat.add(Nat.mul(40n, coal), rest), Nat.add(Nat.mul(40n, a), Nat.add(lf, M.ones(d))))}}
  +sx = {{(%ed : T.Le(Nat.add(Nat.mul(20n, sand), rest), Nat.add(Nat.mul(20n, s), Nat.add(lf, _)))
    Bk.books_sx({BA}, b)) : T.Le(Nat.add(Nat.mul(20n, sand), rest), Nat.add(Nat.mul(20n, s), Nat.add(lf, M.ones(d))))}}
  +ho = {{(%ed : Bk.Honest(t, Nat.add(_, lf), Nat.add(rest, Nat.mul(40n, fin)))
    Bk.books_true({BA}, b)) : Bk.Honest(t, Nat.add(M.ones(d), lf), Nat.add(rest, Nat.mul(40n, fin)))}}
  ((one_up(Nat.mul(40n, coal), rest, Nat.mul(40n, a), lf, M.ones(d), cx), one_down(Nat.mul(40n, coal), rest, Nat.mul(40n, a), lf, Bk.books_cy({BA}, b))),
    ((one_up(Nat.mul(20n, sand), rest, Nat.mul(20n, s), lf, M.ones(d), sx), one_down(Nat.mul(20n, sand), rest, Nat.mul(20n, s), lf, Bk.books_sy({BA}, b))),
      all_num(t, made, m2, n, fin, rest, lf, steps, Nat.sub(39n, lf), M.ones(d), Bk.books_all({BA}, b), ho, e1, left_is(lf, Cr.craft_most(t, lf, q, Bk.books_craft({BA}, b))))))

def stall_is(d: Bool, +k: Nat, -R: Data, +ed: {{k == M.ones(d) : Nat}}, h: St.OneOf({{k == 1n : Nat}}, R)) -> St.OneOf({{d == True{{}} : Bool}}, R):
  match d h:
    case True{{}} x:
      Inl{{{{==}}}}
    case False{{}} Inr{{r}}:
      Inr{{r}}
    case False{{}} Inl{{e}}:
      Empty.absurd(St.OneOf({{False{{}} == True{{}} : Bool}}, R), M.clash(Equal.trans(Nat, 0n, k, 1n, Equal.sym(Nat, k, 0n, ed), e)))

# ---- What was checked of the smelter, and its part and cells ----

def Site({PO}, {PE}) -> Data:
  M.Both(M.Both(Bk.Fixed({U}), M.Both(M.Yes(Pl.some_way(near, Pl.Opens{{o, side}}, S.h_parts(e), i)), M.Yes(B.has_nat(Pl.p_outs(S.h_p(e)), o)))),
    M.Both(M.Both({{List.get(&2, B.Part, S.h_parts(e), i) == Some{{p}} : Maybe<&2, B.Part>}}, M.Both({{p == Sp.oven_part({TS}, p) : B.Part}}, {{List.get(&2, B.Cell, S.h_olds(e), i) == Some{{c0}} : Maybe<&2, B.Cell>}})),
      M.Both(M.Both(M.Yes(Sp.is_melt(c0)), {{clock == Sp.clock_of(c0) : U32}}), M.Both(M.Both(M.Both(T.Le(coal, 10n), T.Le(sand, 10n)), Cr.Craft({TS}, rest, clock)), M.Both(M.Both({{Nat.add(steps, rest) == 39n : Nat}}, {{did0 == False{{}} : Bool}}), {{fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}})))))

# d: it did a step.
def Fed(+e: S.Hall, +i: Nat, +m: Nat, +ready: Bool, +coal: Nat, +sand: Nat, +xs: +List<Sp.Spot>, +n0: Nat, +top: Nat, +had: Nat, +out: B.Work) -> Data:
  Sigma<&2, &2, +List<Sp.Spot>, +zs => M.Both(Pu.Stand(e, None{{}}, zs, out), M.Both(Ta.Outlets(Pl.p_outs(S.h_p(e)), zs, 0n, 0n), M.Both(M.Both(Pu.Fuel(2n+n0, 1n+top, out), T.Le(had, Sl.sold_of(out))),
    Sigma<&2, &2, Bool, +d => Ml.Eaten({TS}, m, ready, coal, sand, xs, zs, d)>)))>
'''
open('/home/user/mindustry-wiki/model/AutoCooks.bend','w').write(H)
H=H.replace("M.clash(Equal.trans(Nat, 0n, k, 1n, Equal.sym(Nat, k, 0n, ed), e))","A.false_true(A.le_of_eq(1n, 0n, Equal.trans(Nat, 1n, k, 0n, Equal.sym(Nat, k, 1n, e), ed)))")
CELL="B.Smelt{a, s, m2, q, turn2}"
LP="+w: B.Work, +ys: +List<Sp.Spot>, +n: Nat, +lf: Nat, +k: Nat, +fin: Nat, +a: Nat, +s: Nat, +m2: Nat, +q: U32, +turn2: Nat"
LA="w, ys, n, lf, k, fin, a, s, m2, q, turn2"
SO="M.Yes(Sw.sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side))"
OUT=f"B.settle(i, B.Moved{{{CELL}, w}})"
FED=lambda w:f"Fed(e, i, m, ready, coal, sand, xs, n0, top, had, {w})"
Y2=Y
H+=f'''
def op_some(n: Nat, +s: Nat, +le: T.Le(1n, n), h: St.OneOf({{n == 0n : Nat}}, T.Le(1n, s))) -> T.Le(1n, s):
  match n h:
    case n Inr{{x}}:
      x
    case 0n Inl{{x}}:
      Empty.absurd(T.Le(1n, s), A.false_true(le))
    case 1n++j Inl{{x}}:
      Empty.absurd(T.Le(1n, s), A.false_true(A.le_of_eq(1n+j, 0n, x)))

def quiet_is(+e: S.Hall, +i: Nat, +ys: +List<Sp.Spot>, +w: B.Work, +near: +List<B.Way>, +o: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +t: B.Tick, +fire: Bool, +m2: Nat, +n: Nat, +so: {SO},
  +som: M.Yes(Pl.some_way(near, Pl.Opens{{o, side}}, S.h_parts(e), i)), +hf: {{fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}}, +st: Pu.Stand(e, Some{{i}}, ys, w), +op: St.OneOf({{n == 0n : Nat}}, T.Le(1n, Ta.open_in(ys, o))),
  why: St.OneOf({{fire == False{{}} : Bool}}, St.OneOf({{m2 == 0n : Nat}}, St.OneOf(T.Le(1n, n), Ov.Stuck(Ov.Oven{{S.h_parts(e), t, i, near}}, w))))) -> Ou.Quiet(m2, Ta.open_in(ys, o)):
  match why:
    case Inl{{+no}}:
      Inr{{Me.idle_open(e, Some{{i}}, ys, w, o, quick, side, fire, hf, no, st, Sw.drained(ys, o, quick, side, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(ys), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, Some{{i}}, ys, w, st)) : M.Yes(Sw.sort_of(List.get(&2, Sp.Spot, _, o), quick, side))
        so)))}}
    case Inr{{Inl{{+x}}}}:
      Inl{{x}}
    case Inr{{Inr{{Inl{{+le}}}}}}:
      Inr{{op_some(n, Ta.open_in(ys, o), le, op)}}
    case Inr{{Inr{{Inr{{+dry}}}}}}:
      Inr{{Op.open_is(e, Some{{i}}, ys, w, i, o, quick, side, z, gears, near, st, so, som, dry)}}

def fuel_two(+k: Nat, +n: Nat, +top: Nat, w: B.Work, +le: T.Le(k, 2n), h: Pu.Fuel(Nat.add(k, n), top, w)) -> Pu.Fuel(2n+n, top, w):
  match w:
    case B.Work{{+cells, +done, +todo, sold, wrong, lost}}:
      (a, c) = h
      (A.le_trans(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, S.naps(cells))), Nat.add(k, n), 2n+n, a, A.add_le_add_r(k, 2n, n, le)), c)

# The list at the end. The old cell at i was awake.
def stands_end({PO}, {PE}, {LP}, +d: Bool, +site: {SITE}, +le: T.Le(n, 2n), +hv: T.Le(had, Sl.sold_of(w)), +st: Pu.Stand(e, Some{{i}}, ys, w), +get: {{List.get(&2, Sp.Spot, ys, i) == Some{{{X}}} : Maybe<&2, Sp.Spot>}}, +fu: Pu.Fuel(Nat.add(n, n0), top, w), +fit: Sp.Fit(S.h_r(e), p, {Y}, {CELL}, c0),
  +gp: {{List.get(&2, B.Part, S.h_parts(e), i) == Some{{p}} : Maybe<&2, B.Part>}}, +ep: {{p == Sp.oven_part({TS}, p) : B.Part}}, +go: {{List.get(&2, B.Cell, S.h_olds(e), i) == Some{{c0}} : Maybe<&2, B.Cell>}},
  fo: Sp.Found(S.h_r(e), Pu.before(Some{{i}}, Se.todo_of(w)), Se.done_of(w), i, i, {X}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) ->
    M.Both(Pu.Stand(e, None{{}}, List.set(&2, Sp.Spot, ys, i, {Y}), {OUT}), M.Both(Pu.Fuel(2n+n0, 1n+top, {OUT}), T.Le(had, Sl.sold_of({OUT})))):
  (+p1, r1) = fo
  (+c, r2) = r1
  (+c1, r3) = r2
  (gl, r4) = r3
  (g1, g23) = gl
  (+g2, g3) = g23
  (fit1, q1) = r4
  stands_go({AO}, {AE}, {LA}, d, le, hv, st, get, fu, fit, gp, ep, go, c, g2, q1)
'''
H=H.replace("# The list at the end.",f'''def stands_go({PO}, {PE}, {LP}, +d: Bool, +le: T.Le(n, 2n), +hv: T.Le(had, Sl.sold_of(w)), +st: Pu.Stand(e, Some{{i}}, ys, w), +get: {{List.get(&2, Sp.Spot, ys, i) == Some{{{X}}} : Maybe<&2, Sp.Spot>}}, +fu: Pu.Fuel(Nat.add(n, n0), top, w), +fit: Sp.Fit(S.h_r(e), p, {Y}, {CELL}, c0),
  +gp: {{List.get(&2, B.Part, S.h_parts(e), i) == Some{{p}} : Maybe<&2, B.Part>}}, +ep: {{p == Sp.oven_part({TS}, p) : B.Part}}, +go: {{List.get(&2, B.Cell, S.h_olds(e), i) == Some{{c0}} : Maybe<&2, B.Cell>}}, +c: B.Cell, +g2: {{List.get(&2, B.Cell, B.cells_of(w), i) == Some{{c}} : Maybe<&2, B.Cell>}},
  +qu: Sp.Queue(i, {X}, c, Pu.before(Some{{i}}, Se.todo_of(w)), Se.done_of(w))) ->
    M.Both(Pu.Stand(e, None{{}}, List.set(&2, Sp.Spot, ys, i, {Y}), {OUT}), M.Both(Pu.Fuel(2n+n0, 1n+top, {OUT}), T.Le(had, Sl.sold_of({OUT})))):
  (Ed.stand_end(e, ys, w, i, p, c, c0, {X}, {Y}, {CELL}, get, gp, go, Fi.oven_plain({TS}, p, ep), {{==}}, {{==}}, {{==}}, {{==}}, fit, qu, st),
    (fuel_two(n, n0, 1n+top, {OUT}, le, Ed.fuel_end(Nat.add(n, n0), top, w, i, c, {CELL}, g2, Dz.woken(i, {X}, c, Pu.before(Some{{i}}, Se.todo_of(w)), Se.done_of(w), {{==}}, qu), fu)),
      (%Equal.sym(Nat, Sl.sold_of({OUT}), Sl.sold_of(w), Sl.sold_settle(False{{}}, {CELL}, i, w)) : T.Le(had, _)
        hv)))

# The list at the end.''')
H=H.replace("import ./AutoDrop.bend as De\n","").replace("import ./AutoEnd.bend as Ed\n","import ./AutoDoze.bend as Dz\nimport ./AutoEnd.bend as Ed\n").replace("import ./AutoFlow.bend as Fw\n","import ./AutoGoes.bend as Go\n")
WHY=f"St.OneOf({{fire == False{{}} : Bool}}, St.OneOf({{m2 == 0n : Nat}}, St.OneOf(T.Le(1n, n), Ov.Stuck(Ov.Oven{{S.h_parts(e), t, i, near}}, w))))"
NOW=f"Bk.Now({U}, n, w, ys)"
H+=f'''
# d: it did a step.
def cooks_did({PO}, {PE}, {LP}, +d: Bool, +site: {SITE}, +b: {B2}, +ed: {{k == M.ones(d) : Nat}}, +eq: {{q == Sp.moved(d, {TS}, clock) : U32}}, +le: T.Le(n, 2n), +hv: T.Le(had, Sl.sold_of(w)), +now: {NOW}, why: {WHY}) -> {FED(OUT)}:
  (s1, s2) = site
  (fx, s12) = s1
  (f1, f2) = fx
  (me, gs) = f1
  (f3, ev) = f2
  (+so, gears) = f3
  (som, inn) = s12
  (s3, s4) = s2
  (+gp, s11) = s3
  (+ep, go) = s11
  (s5, s6) = s4
  (mc, ck) = s5
  (s7, s8) = s6
  (s10, cr) = s7
  (+ten1, ten2) = s10
  (s9, hf) = s8
  (+e1, old) = s9
  (+st, n1) = now
  (+sum, n2) = n1
  (+get, n3) = n2
  (+op, n4) = n3
  (+ou, +fu) = n4
  body
'''
open('/tmp/claude-0/s/748341760980/scratchpad/cooks_body.txt','w').write('')
open('/home/user/mindustry-wiki/model/AutoCooks.bend','w').write(H[:H.index("\n# d: it did a step.\ndef cooks_did")]+"\n")
R3="St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n)))"
ZS=f"List.set(&2, Sp.Spot, ys, i, {Y})"
NEXT=f"M.Both(Pu.Stand(e, None{{}}, {ZS}, {OUT}), M.Both(Pu.Fuel(2n+n0, 1n+top, {OUT}), T.Le(had, Sl.sold_of({OUT}))))"
H=H.replace(f"d: Bool, +site: {SITE}, +le: T.Le(n, 2n), +hv","d: Bool, +le: T.Le(n, 2n), +hv")
body=f'''  +st2 = {{Nat.sub(39n, lf) : Nat}}
  +cf = {{Bk.books_craft({BA2}, b) : Cr.Craft({TS}, lf, q)}}
  +su = {{left_is(lf, Cr.craft_most({TS}, lf, q, cf)) : {{Nat.add(Nat.sub(39n, lf), lf) == 39n : Nat}}}}
  cooks_put({AO}, ready, {OUT}, {ZS}, d,
    stands_end({AO}, {AE}, {LA}, d, le, hv, st, get, fu,
      (ep, ({{==}}, ((A.le_trans(a, coal, 10n, Bk.books_ca({BA2}, b), ten1), A.le_trans(s, sand, 10n, Bk.books_sa({BA2}, b), ten2)), (cf, (su, ((mc, (%ck : {{q == Sp.moved(d, {TS}, _) : U32}}
        eq)), {{==}})))))),
      gp, ep, go, Fi.found(e, Some{{i}}, ys, w, i, {X}, get, st)),
    Ou.outlets_end(Pl.p_outs(S.h_p(e)), ys, i, n, did0, d, o, g, coal, sand, made, steps, rest, a, s, m2, Nat.sub(39n, lf), lf, get,
      pay_num(made, m2, n, fin, rest, lf, steps, Nat.sub(39n, lf), Bk.books_out({BA2}, b), Bk.books_grow({BA2}, b), e1, su),
      quiet_is(e, i, ys, w, near, o, quick, side, z, gears, t, fire, m2, n, so, som, hf, st, op, why), ou),
    Ml.eaten_is({TS}, m, ready, i, did0, o, g, coal, sand, made, steps, rest, a, s, m2, Nat.sub(39n, lf), lf, n, d, xs, ys, get, old, sum,
      fine_is({TS}, coal, sand, made, clock, turn, rest, ready, n, lf, k, fin, a, s, m2, q, steps, d, b, ed, e1), stall_is(d, k, {R3}, ed, Bk.books_stall({BA2}, b))))
'''.replace("  +st2 = {Nat.sub(39n, lf) : Nat}\n","")
H=H.replace("\n# d: it did a step.\ndef cooks_did",f'''
def cooks_put({PO}, +ready: Bool, +out: B.Work, +zs: +List<Sp.Spot>, +d: Bool, h: M.Both(Pu.Stand(e, None{{}}, zs, out), M.Both(Pu.Fuel(2n+n0, 1n+top, out), T.Le(had, Sl.sold_of(out)))), ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), zs, 0n, 0n),
  ea: Ml.Eaten({TS}, m, ready, coal, sand, xs, zs, d)) -> {FED('out')}:
  (st, fh) = h
  (zs, (st, (ou, (fh, (d, ea)))))

# d: it did a step.
def cooks_did''')
H=H.replace("  body\n",body)
for a,b in [("(s9, +hf)","(s9, hf)"),("(+e1, +old)","(+e1, old)"),("(+ten1, +ten2)","(+ten1, ten2)"),("(s10, +cr)","(s10, cr)"),("(+mc, +ck)","(mc, ck)"),("(+ep, +go)","(+ep, go)"),("(+som, +inn)","(som, inn)"),("(me, +gs)","(me, gs)"),("(+so, +gears)","(so, gears)"),("(+ou, +fu)","(ou, fu)")]:
    H=H.replace(a+" = ",b+" = ")
DONE=lambda r:f"Bk.Done({U}, {POT}, ready, fire, {r})"
H+=f'''
def cooks_shift({PO}, {PE}, {LP}, +site: {SITE}, +b: {B2}, +le: T.Le(n, 2n), +hv: T.Le(had, Sl.sold_of(w)), +now: {NOW}, +why: {WHY},
  sh: St.OneOf(M.Both({{k == 1n : Nat}}, {{q == T.pace({TS}, clock) : U32}}), M.Both({{k == 0n : Nat}}, {{q == clock : U32}}))) -> {FED(OUT)}:
  match sh:
    case Inl{{x}}:
      (ed, eq) = x
      cooks_did({AO}, {AE}, {LA}, True{{}}, site, b, ed, eq, le, hv, now, why)
    case Inr{{x}}:
      (ed, eq) = x
      cooks_did({AO}, {AE}, {LA}, False{{}}, site, b, ed, eq, le, hv, now, why)

def cooks_gives({PO}, {PE}, +w: B.Work, +n: Nat, +lf: Nat, +k: Nat, +fin: Nat, +a: Nat, +s: Nat, +m2: Nat, +q: U32, +turn2: Nat, +site: {SITE}, +b: {B2}, +le: T.Le(n, 2n), +why: {WHY}, gi: Bk.Gives({U}, n, w)) -> {FED(OUT)}:
  (fh, r) = gi
  (fx, hv) = fh
  (+ys, now) = r
  cooks_shift({AO}, {AE}, {LA}, site, b, le, hv, now, why, Bk.books_shift({BA2}, b))

def cooks_done({PO}, {PE}, +site: {SITE}, r: B.Moved, x: {DONE('r')}) -> {FED('B.settle(i, r)')}:
  match r x:
    case B.Moved{{B.Smelt{{+a, +s, +m2, +q, +turn2}}, +w}} y:
      (+n, x1) = y
      (+lf, x2) = x1
      (+k, x3) = x2
      (+fin, x4) = x3
      (+b, x5) = x4
      (x6, why) = x5
      (+le, gi) = x6
      cooks_gives({AO}, {AE}, w, n, lf, k, fin, a, s, m2, q, turn2, site, b, le, why, gi)
'''
cells={"Belt":3,"Held":7,"Lanes":5,"Stock":8,"Flips":4,"Lift":3,"Tray":6,"Still":0}
for c,n in cells.items():
    a_=", ".join("+y%d"%i for i in range(n)); b_=a_.replace("+","")
    H+=f"    case B.Moved{{B.{c}{{{a_}}}, +w}} y:\n      Empty.absurd({FED(f'B.settle(i, B.Moved{{B.{c}{{{b_}}}, w}})')}, y)\n"
COOK=f"B.cook(ready, coal, sand, made, clock, turn, Cr.gain({TS}), Cr.full({TS}), S.h_parts(e), t, i, near, w)"
DUMP=f"B.dump(fire, S.h_parts(e), t, i, near, {COOK})"
H+=f'''
law cooks_is:
'''+"".join(f"  for {x}\n" for x in (PO+", "+PE).split(", "))+f'''  for +w: B.Work
  for +site: {SITE}
  for +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{X}}} : Maybe<&2, Sp.Spot>}}
  for +st: Pu.Stand(e, Some{{i}}, xs, w)
  for +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n0, top, w)
  for +hv: T.Le(had, Sl.sold_of(w))
  {FED(f'B.settle(i, {DUMP})')}

def cooks_is({AO}, {AE}, w, site, get, st, ou, fu, hv):
  cooks_done({AO}, {AE}, site, {DUMP},
    Bk.burns({U}, ready, fire, coal, sand, made, clock, turn, rest, False{{}}, 0n, craft_in({AO}, {AE}, site), w,
      ((fixed_in({AO}, {AE}, site), hv), (xs, (st, (no_worth(Co.five(xs, M.Coal{{}}, m)), (get, (Inl{{{{==}}}}, (given_none(Pl.p_outs(S.h_p(e)), xs, o, g, own_of(e, xs, o, ou)), fu)))))))))
'''
H=H.replace("\nlaw cooks_is:",f'''
def craft_in({PO}, {PE}, h: {SITE}) -> Cr.Craft({TS}, rest, clock):
  (s1, s2) = h
  (s3, s4) = s2
  (s5, s6) = s4
  (s7, s8) = s6
  (s10, cr) = s7
  cr

def fixed_in({PO}, {PE}, h: {SITE}) -> Bk.Fixed({U}):
  (s1, s2) = h
  (fx, s12) = s1
  fx

def no_worth(a: Co.Five) -> {{a == Co.more_worth(Nat.mul(40n, 0n), a) : Co.Five}}:
  match a:
    case Co.Five{{+h, +o, +y, +d, +w}}:
      %A.add_zero(w) : {{Co.Five{{h, o, y, d, _}} == Co.Five{{h, o, y, d, Nat.add(w, 0n)}} : Co.Five}}
      {{==}}

def own_of(+e: S.Hall, +xs: +List<Sp.Spot>, +o: Nat, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)) -> Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, o, 0n):
  Me.own_zero(Pl.p_outs(S.h_p(e)), xs, o, ou)

def given_none(+bs: +List<Nat>, +xs: +List<Sp.Spot>, +o: Nat, +g: Nat, +h: Ta.Outlets(bs, xs, o, 0n)) -> Ta.Outlets(bs, xs, o, Ou.given(g, 0n)):
  %Equal.sym(Nat, Ou.given(g, 0n), 0n, A.mul_zero(Nat.mul(5n, g))) : Ta.Outlets(bs, xs, o, _)
  h

law cooks_is:''')
open('/home/user/mindustry-wiki/model/AutoCooks.bend','w').write(H)
