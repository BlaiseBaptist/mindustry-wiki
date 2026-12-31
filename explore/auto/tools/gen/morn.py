import sys,itertools; sys.path.insert(0,'/tmp/gen')
from feed import imports, EX
from tie import SP5, sp, GET, MB
EF="p parts ts o g vq vs m owed".split()
ET=dict(p="Pl.Plan",parts="+List<B.Part>",ts="M.Timing",o="U32",g="U32",vq="Nat",vs="Nat",m="Nat",owed="Nat")
EV=", ".join(f"+{x}: {ET[x]}" for x in EF); EN=", ".join(EF)
EFOR="\n  ".join(f"for +{x}: {ET[x]}" for x in EF)
RV="+ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat"
def HALL(olds,now,cap): return f"S.Hall{{p, parts, {olds}, Sp.Rule{{ts, o, g, vq, vs, m, owed, {now}, {cap}}}}}"
FREE="Sp.Free{}"
QC="Nat.mul(m, 40n)"; QS="Nat.mul(m, 20n)"
def Q(it): return f"Nat.mul(m, Sp.worth({it}))"
W0=lambda cells,order: f"B.Work{{{cells}, Nil{{}}, {order}, 0n, False{{}}, False{{}}}}"
# the two gates: block and speed
GT="+jc: Nat, +qc: Bool, +js: Nat, +qs: Bool"; GN="jc, qc, js, qs"
HK=lambda it,q: f"Sp.Head{{False{{}}, {it}, {q}, Dr.D0{{}}, 0n}}"
C="M.Coal{}"; SA="M.Sand{}"
FIXED="Fixed("+EN+", z)"
H=f'''# The print between two ticks, and how the evening becomes the next morning.

# ---- What never changes ----

def Fixed({EV}, +z: Pu.Sizes) -> Data:
  Sc.Firm({HALL("Nil{}","0n",FREE)}, B.tick_of(0n, True{{}}), z)

def site_hall(x: Sp.Spot, {EV}, +o1: +List<B.Cell>, +o2: +List<B.Cell>, +n1: Nat, +n2: Nat, +c1: Sp.Caps, +c2: Sp.Caps, +i: Nat, +b: B.Part, h: Sc.Site({HALL("o1","n1","c1")}, i, b, x)) -> Sc.Site({HALL("o2","n2","c2")}, i, b, x):
  match x:
''' + "".join(f"    case {sp(k,f).replace('+g,','+gg,').replace('+s}','+s9}')}:\n      {'Unit{}' if k in('Idle','Rest') else 'h'}\n" for k,f in SP5) + f'''
def sites_hall(ps: +List<B.Part>, ks: +List<Sp.Spot>, {EV}, +o1: +List<B.Cell>, +o2: +List<B.Cell>, +n1: Nat, +n2: Nat, +c1: Sp.Caps, +c2: Sp.Caps, +i: Nat, h: Sc.Sites({HALL("o1","n1","c1")}, ps, ks, i)) -> Sc.Sites({HALL("o2","n2","c2")}, ps, ks, i):
  match ps ks:
    case Con{{+b, +pr}} Con{{+k, +kr}}:
      (x, y) = h
      (site_hall(k, {EN}, o1, o2, n1, n2, c1, c2, i, b, x), sites_hall(pr, kr, {EN}, o1, o2, n1, n2, c1, c2, 1n+i, y))
    case Nil{{}} Nil{{}}:
      Unit{{}}
    case Nil{{}} Con{{+k, +kr}}:
      Unit{{}}
    case Con{{+b, +pr}} Nil{{}}:
      Unit{{}}

law firm_now:
  {EFOR}
  for +z: Pu.Sizes
  for +olds: +List<B.Cell>
  for +now: Nat
  for +cap: Sp.Caps
  for +warm: Bool
  for h: {FIXED}
  Sc.Firm({HALL("olds","now","cap")}, B.tick_of(now, warm), z)

def firm_now({EN}, z, olds, now, cap, warm, h):
  (a, b) = h
  (ge, fi) = a
  (nu, si) = b
  ((ge, {{==}}), (nu, sites_hall(parts, Pl.p_kinds(p), {EN}, Nil{{}}, olds, 0n, now, {FREE}, cap, 0n, si)))

# ---- The head of a line, between two ticks ----

# g: the credit.
def Front(+xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +owed: Nat, +q: Nat, +g: Nat) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Dr.Due, +due => M.Both({GET("xs","j","Sp.Head{fresh, item, quick, due, g}")}, Li.Calm(g, owed, q, Sp.room(quick, False{{}}), 0n, Dr.rear(due)))>>

def Fronts(+xs: +List<Sp.Spot>, {GT}, +m: Nat, +owed: Nat, +gc: Nat, +gs: Nat) -> Data:
  M.Both(Front(xs, jc, {C}, qc, owed, {QC}, gc), Front(xs, js, {SA}, qs, owed, {QS}, gs))

# top: a bound on the blocks that are due, done or asleep.
def Morn({EV}, {GT}, +top: Nat, +now: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat) -> Data:
  M.Both(Pu.Stand({HALL("cells","now",FREE)}, None{{}}, xs, {W0("cells","order")}), M.Both(Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n), M.Both(Pu.Fuel(Nat.mul(3n, top), top, {W0("cells","order")}),
    M.Both(M.Both({{Ta.sum(xs, Ta.Yet{{}}) == Pl.p_k(p) : Nat}}, {{Ta.sum(xs, Ta.Did{{}}) == 0n : Nat}}), Fronts(xs, {GN}, m, owed, gc, gs)))))

# ---- A head in the evening ----

def none_due(b: Bool, +h: {{0n == M.ones(b) : Nat}}) -> {{b == False{{}} : Bool}}:
  match b:
    case True{{}}:
      Empty.absurd({{True{{}} == False{{}} : Bool}}, A.false_true(A.le_of_eq(1n, 0n, Equal.sym(Nat, 0n, 1n, h))))
    case False{{}}:
      {{==}}

def wake_get(xs: +List<Sp.Spot>, j: Nat, +cs: +List<B.Cell>, +x: Sp.Spot, +h: {GET("xs","j","x")}) -> Sigma<&2, &2, Bool, +n => {GET("Wa.wake_all(xs, cs)","j","Wa.wake_spot(x, n)")}>:
  match xs j:
    case Nil{{}} i:
      Empty.absurd(Sigma<&2, &2, Bool, +n => {GET("Wa.wake_all(Nil{}, cs)","i","Wa.wake_spot(x, n)")}>, Su.none_no(~Sp.Spot, x, h))
    case Con{{+y, +r}} 0n:
      (Wa.nap_head(cs), (%Su.some_is(~Sp.Spot, y, x, h) : {{Some{{Wa.wake_spot(y, Wa.nap_head(cs))}} == Some{{Wa.wake_spot(_, Wa.nap_head(cs))}} : {MB}}}
        {{==}}))
    case Con{{+y, +r}} 1n++i:
      wake_get(r, i, Wa.after_head(cs), x, h)

# The credit is at most its cap, and what the head's spot says of it.
def Even(+zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +owed: Nat, +q: Nat, +a: Sp.Caps) -> Data:
  Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(a, item, h), Sigma<&2, &2, Dr.Due, +due => M.Both({GET("zs","j","Sp.Head{False{}, item, quick, due, h}")}, Li.Calm(h, owed, q, Sp.room(quick, False{{}}), 0n, Dr.rear(due)))>)>

def even_go(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +quick: Bool, fresh: Bool, +due: Dr.Due, +h: Nat, +fr: {{fresh == False{{}} : Bool}}, +get: {GET("zs","j","Sp.Head{fresh, item, quick, due, h}")}, +un: Sp.Under(Sp.r_cap(S.h_r(e)), item, h), +ca: Li.Calm(h, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{{}}), 0n, Sp.togo(fresh, Dr.rear(due)))) -> Even(zs, j, item, quick, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e))):
  match fresh:
    case True{{}}:
      Empty.absurd(Even(zs, j, item, quick, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e))), A.true_false(fr))
    case False{{}}:
      (h, (un, (due, (get, ca))))

def even_found(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +quick: Bool, +fresh: Bool, +due: Dr.Due, +h: Nat, +nil: {{Se.todo_of(w) == Nil{{}} : +List<Nat>}}, +get: {GET("zs","j","Sp.Head{fresh, item, quick, due, h}")},
  fo: Sp.Found(S.h_r(e), Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Head{{fresh, item, quick, due, h}}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Even(zs, j, item, quick, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e))):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (fit, q) = r4
  (a, f1) = fit
  (nm, un) = a
  (ru, ca) = f1
  (qa, qb) = q
  even_go(e, zs, w, j, item, quick, fresh, due, h, none_due(fresh, (%nil : {{L.count(_, j) == M.ones(fresh) : Nat}}
    qa)), get, un, ca)

def even_lead(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +quick: Bool, +st: Pu.Stand(e, None{{}}, zs, w), +nil: {{Se.todo_of(w) == Nil{{}} : +List<Nat>}}, l: Ti.Lead(zs, j, item, quick)) -> Even(zs, j, item, quick, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e))):
  (+fresh, l1) = l
  (+due, l2) = l1
  (+h, +get) = l2
  even_found(e, zs, w, j, item, quick, fresh, due, h, nil, get, Fi.found(e, None{{}}, zs, w, j, Sp.Head{{fresh, item, quick, due, h}}, get, st))

law even_is:
  for +e: S.Hall
  for +zs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +item: M.Item
  for +quick: Bool
  for +kj: {GET("Pl.p_kinds(S.h_p(e))","j",HK("item","quick"))}
  for +st: Pu.Stand(e, None{{}}, zs, w)
  for +nil: {{Se.todo_of(w) == Nil{{}} : +List<Nat>}}
  Even(zs, j, item, quick, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e)))

def even_is(e, zs, w, j, item, quick, kj, st, nil):
  even_lead(e, zs, w, j, item, quick, st, nil, Ti.lead_is(e, None{{}}, zs, w, j, item, quick, kj, st))

def front_woken(+zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, +item: M.Item, +quick: Bool, +owed: Nat, +q: Nat, +h: Nat, +due: Dr.Due, +ca: Li.Calm(h, owed, q, Sp.room(quick, False{{}}), 0n, Dr.rear(due)), g: Sigma<&2, &2, Bool, +n => {GET("Wa.wake_all(zs, cs)","j","Wa.wake_spot(Sp.Head{False{}, item, quick, due, h}, n)")}>) -> Front(Wa.wake_all(zs, cs), j, item, quick, owed, q, h):
  (+n, gn) = g
  (Bool.not(n), (due, (gn, ca)))

# The credit in the morning.
def Dawn(+ys: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +owed: Nat, +q: Nat, +a: Sp.Caps, +zs: +List<Sp.Spot>) -> Data:
  Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(a, item, h), Front(ys, j, item, quick, owed, q, h))>

def dawn_is(+zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, +item: M.Item, +quick: Bool, +owed: Nat, +q: Nat, +a: Sp.Caps, h: Even(zs, j, item, quick, owed, q, a)) -> Dawn(Wa.wake_all(zs, cs), j, item, quick, owed, q, a, zs):
  (+g, h1) = h
  (un, h2) = h1
  (+due, h3) = h2
  (+get, ca) = h3
  (g, (un, front_woken(zs, cs, j, item, quick, owed, q, g, due, ca, wake_get(zs, j, cs, Sp.Head{{False{{}}, item, quick, due, g}}, get))))

# ---- The whole print ----

def stand_wake({EV}, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +zs: +List<Sp.Spot>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +top: T.Le(now, 19n), h: Pu.Stand({HALL("olds","now","cap")}, None{{}}, zs, B.Work{{cells, done, Nil{{}}, sold, wrong, lost}})) ->
    Pu.Stand({HALL("cells","B.later(now)",FREE)}, None{{}}, Wa.wake_all(zs, cells), {W0("cells","Wa.rev(done)")}):
  (bl, ok) = h
  (go, b1) = bl
  (ki, b2) = b1
  (va, b3) = b2
  (a1, a2) = b3
  ((Ti.good_cap(parts, Wa.wake_all(zs, cells), cells, cells, ts, o, g, vq, vs, m, owed, B.later(now), cap, {FREE}, Wa.rev(done), Nil{{}}, 0n, Ti.unders_free(Wa.wake_all(zs, cells)),
      Wa.good_wake(parts, zs, cells, olds, ts, o, g, vq, vs, m, owed, now, cap, top, done, 0n, go)),
    (Equal.trans(+List<Sp.Spot>, Pl.kinds_of(Wa.wake_all(zs, cells)), Pl.kinds_of(zs), Pl.p_kinds(p), Ni.kinds_wake(zs, cells), ki),
      (va, (S.all_reverse(done, Nil{{}}, Pl.p_kinds(p), a2, Unit{{}}), Unit{{}})))), ({{==}}, {{==}}))

def fuel_num(+d: Nat, +x: Nat, +top: Nat, +h: T.Le(Nat.add(Nat.add(0n, d), x), top)) -> M.Both(T.Le(Nat.add(Nat.mul(3n, d), Nat.mul(2n, x)), Nat.mul(3n, top)), T.Le(Nat.add(Nat.add(d, 0n), x), top)):
  (T.lin(T.Claim{{T.Plus{{T.Times{{3n, T.V{{0n}}}}, T.Times{{2n, T.V{{1n}}}}}}, T.Times{{3n, T.V{{2n}}}}}}, [T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.V{{2n}}}}, T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.V{{2n}}}}, T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.V{{2n}}}}], [d, x, top], (h, (h, (h, Unit{{}}))), {{==}}),
    (%Equal.sym(Nat, Nat.add(d, 0n), d, A.add_zero(d)) : T.Le(Nat.add(_, x), top)
      h))

def len_rev(xs: +List<Nat>, +ys: +List<Nat>) -> {{M.len(List.reverse.go(&2, Nat, xs, ys)) == Nat.add(M.len(xs), M.len(ys)) : Nat}}:
  match xs:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +r}}:
      Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, r, x <> ys)), Nat.add(M.len(r), 1n+M.len(ys)), 1n+Nat.add(M.len(r), M.len(ys)), len_rev(r, x <> ys), A.add_succ(M.len(r), M.len(ys)))

def fuel_wake(+n: Nat, +top: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, h: Pu.Fuel(n, top, B.Work{{cells, done, Nil{{}}, sold, wrong, lost}})) -> Pu.Fuel(Nat.mul(3n, top), top, {W0("cells","Wa.rev(done)")}):
  (a, b) = h
  %Equal.sym(Nat, M.len(Wa.rev(done)), M.len(done), Equal.trans(Nat, M.len(Wa.rev(done)), Nat.add(M.len(done), 0n), M.len(done), len_rev(done, Nil{{}}), A.add_zero(M.len(done)))) :
    M.Both(T.Le(Nat.add(Nat.mul(3n, _), Nat.mul(2n, S.naps(cells))), Nat.mul(3n, top)), T.Le(Nat.add(Nat.add(_, 0n), S.naps(cells)), top))
  fuel_num(M.len(done), S.naps(cells), top, b)

def yet_wake({EV}, +zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +ki: {{Pl.kinds_of(zs) == Pl.p_kinds(p) : +List<Sp.Spot>}}, +mk: {{Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}}) -> {{Ta.sum(Wa.wake_all(zs, cs), Ta.Yet{{}}) == Pl.p_k(p) : Nat}}:
  Equal.trans(Nat, Ta.sum(Wa.wake_all(zs, cs), Ta.Yet{{}}), Ca.melts(Pl.kinds_of(zs)), Pl.p_k(p), Ni.yet_wake(zs, cs), (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(zs), Pl.p_kinds(p), ki) : {{Ca.melts(_) == Pl.p_k(p) : Nat}}
    mk))

def few_kinds(bs: +List<Nat>, +xs: +List<Sp.Spot>, h: Ni.Few(bs, Pl.kinds_of(xs))) -> Ni.Few(bs, xs):
  match bs:
    case Nil{{}}:
      Unit{{}}
    case Con{{+b, +r}}:
      (a, t) = h
      ((%Ni.own_kinds(xs, b) : T.Le(_, 40n)
        a), few_kinds(r, xs, t))

# The morning after, with credits below their caps.
def Next({EV}, {GT}, +top: Nat, +now: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +ys: +List<Sp.Spot>, +hc: Nat, +hs: Nat) -> Data:
  Sigma<&2, &2, Nat, +gc => Sigma<&2, &2, Nat, +gs => M.Both(M.Both(T.Le(gc, hc), T.Le(gs, hs)), Morn({EN}, {GN}, top, now, cells, order, ys, gc, gs))>>

def next_by({EV}, {GT}, +top: Nat, +now: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +ys: +List<Sp.Spot>, +hc: Nat, +hs: Nat, +zs: +List<Sp.Spot>,
  +st: Pu.Stand({HALL("cells","now",FREE)}, None{{}}, ys, {W0("cells","order")}), +ou: Ta.Outlets(Pl.p_outs(p), ys, 0n, 0n), +fu: Pu.Fuel(Nat.mul(3n, top), top, {W0("cells","order")}), +ye: M.Both({{Ta.sum(ys, Ta.Yet{{}}) == Pl.p_k(p) : Nat}}, {{Ta.sum(ys, Ta.Did{{}}) == 0n : Nat}}),
  a: Dawn(ys, jc, {C}, qc, owed, {QC}, Sp.Tied{{hc, hs}}, zs), b: Dawn(ys, js, {SA}, qs, owed, {QS}, Sp.Tied{{hc, hs}}, zs)) -> Next({EN}, {GN}, top, now, cells, order, ys, hc, hs):
  (+gc, a1) = a
  (uc, fc) = a1
  (+gs, b1) = b
  (us, fs) = b1
  (gc, (gs, ((uc, us), (st, (ou, (fu, (ye, (fc, fs))))))))

def kinds_in({EV}, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +zs: +List<Sp.Spot>, +w: B.Work, +st: Pu.Stand({HALL("olds","now","cap")}, None{{}}, zs, w)) -> {{Pl.kinds_of(zs) == Pl.p_kinds(p) : +List<Sp.Spot>}}:
  Go.stand_kinds({HALL("olds","now","cap")}, None{{}}, zs, w, st)

def good_in({EV}, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +zs: +List<Sp.Spot>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, h: Pu.Stand({HALL("olds","now","cap")}, None{{}}, zs, B.Work{{cells, done, Nil{{}}, sold, wrong, lost}})) -> Sp.Good(parts, zs, cells, olds, Sp.Rule{{ts, o, g, vq, vs, m, owed, now, cap}}, Nil{{}}, done, 0n):
  (bl, ok) = h
  (go, b1) = bl
  go

law morn_next:
  {EFOR}
  @@GF@@
  for +n: Nat
  for +top: Nat
  for +olds: +List<B.Cell>
  for +now: Nat
  for +hc: Nat
  for +hs: Nat
  for +zs: +List<Sp.Spot>
  for +cells: +List<B.Cell>
  for +done: +List<Nat>
  for +sold: Nat
  for +wrong: Bool
  for +lost: Bool
  for +le: T.Le(now, 19n)
  for +kc: {GET("Pl.p_kinds(p)","jc",HK(C,"qc"))}
  for +ks: {GET("Pl.p_kinds(p)","js",HK(SA,"qs"))}
  for +mk: {{Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}}
  for +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p))
  for +st: Pu.Stand({HALL("olds","now","Sp.Tied{hc, hs}")}, None{{}}, zs, B.Work{{cells, done, Nil{{}}, sold, wrong, lost}})
  for +ou: Ta.Outlets(Pl.p_outs(p), zs, 0n, 0n)
  for +fu: Pu.Fuel(n, top, B.Work{{cells, done, Nil{{}}, sold, wrong, lost}})
  Next({EN}, {GN}, top, B.later(now), cells, Wa.rev(done), Wa.wake_all(zs, cells), hc, hs)

def morn_next({EN}, {GN}, n, top, olds, now, hc, hs, zs, cells, done, sold, wrong, lost, le, kc, ks, mk, few, st, ou, fu):
  +w = {{B.Work{{cells, done, Nil{{}}, sold, wrong, lost}} : B.Work}}
  +cap = {{Sp.Tied{{hc, hs}} : Sp.Caps}}
  +e = {{{HALL("olds","now","Sp.Tied{hc, hs}")} : S.Hall}}
  +ki = {{kinds_in({EN}, olds, now, cap, zs, w, st) : {{Pl.kinds_of(zs) == Pl.p_kinds(p) : +List<Sp.Spot>}}}}
  next_by({EN}, {GN}, top, B.later(now), cells, Wa.rev(done), Wa.wake_all(zs, cells), hc, hs, zs, stand_wake({EN}, olds, now, cap, zs, cells, done, sold, wrong, lost, le, st),
    Ni.outlets_wake(Pl.p_outs(p), parts, zs, cells, olds, Sp.Rule{{ts, o, g, vq, vs, m, owed, now, cap}}, done, 0n, good_in({EN}, olds, now, cap, zs, cells, done, sold, wrong, lost, st),
      few_kinds(Pl.p_outs(p), zs, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(zs), Pl.p_kinds(p), ki) : Ni.Few(Pl.p_outs(p), _)
        few)), ou),
    fuel_wake(n, top, cells, done, sold, wrong, lost, fu), (yet_wake({EN}, zs, cells, ki, mk), Ni.did_wake(zs, cells)),
    dawn_is(zs, cells, jc, {C}, qc, owed, {QC}, cap, even_is(e, zs, w, jc, {C}, qc, kc, st, {{==}})),
    dawn_is(zs, cells, js, {SA}, qs, owed, {QS}, cap, even_is(e, zs, w, js, {SA}, qs, ks, st, {{==}})))
'''
H=H.replace("@@GF@@","\n  ".join("for "+x for x in GT.split(", ")))
EX3=EX+[f"import ./{f}.bend as {n}" for f,n in [("AutoTally","Ta"),("AutoGoes","Go"),("AutoTie","Ti"),("AutoNight","Ni"),("AutoWake","Wa"),("AutoCaps","Ca"),("AutoScene","Sc"),("AutoState","S")]]
if __name__=="__main__":
    open('/home/user/mindustry-wiki/model/AutoMorn.bend','w').write(imports(H,EX3)+H)
