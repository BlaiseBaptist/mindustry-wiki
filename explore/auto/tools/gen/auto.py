import sys,re; sys.path.insert(0,'/tmp/gen')
from keep import *
Zr="R.Rate{0n, 0n}"
S0A="+places: +List<B.Tile>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>"
f1="K.first_fed(feeds)"; f2="K.first_fed(K.after_fed(feeds))"
GV={"enc":f"K.entry_of({f1})","dic":f"K.dir_of({f1})","bac":f"K.back_of({f1})","ens":f"K.entry_of({f2})","dis":f"K.dir_of({f2})","bas":f"K.back_of({f2})"}
def gsub(t,m=GV): return re.sub(r"(?<![\w.+])("+"|".join(m)+r")(?![\w:])",lambda q:m[q.group(1)],t)
DS=lambda c,s:f"Tb.made(p, {c}, {s})"
PRT="B.parts(places, 0n, places, t, B.power(places, nodes, own), orders)"
PLX=lambda c,s:f"B.Plant{{{PRT}, K.two_fed(feeds, {c}, {s})}}"
STX=f"B.State{{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{{}}, False{{}}}}"
SITE=lambda c,s:f"B.Site{{places, K.two_fed(feeds, {c}, {s}), nodes, own}}"
CERT="+outs: +List<Nat>, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +k: Nat, +top: Nat"
CK=gsub(f"checks(places, bs, ns, ks, order, outs, enc, dic, bac, ens, dis, bas, jc, qc, js, qs, k, top)")
ND="@"
H=f'''# A print that passes `ok` keeps up: for every neighbour order, both timings
# and every pattern of arrivals that keeps the guarantee.

# ---- The speeds of the game ----

def gears_by(+ts: M.Timing, +o: U32, +g: U32, +sq: U32, +ss: U32, +mid: U32, +st: U32, +w: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat,
  +e1: {{Sp.speed(True{{}}) == sq : U32}}, +e2: {{Sp.speed(False{{}}) == ss : U32}}, +e3: {{M.entry(True{{}}) == mid : U32}}, +e4: {{M.entry(False{{}}) == st : U32}}, +e5: {{Ge.side_room() == w : U32}}, +e6: {{M.gap() == g : U32}},
  +q: Ge.Gear(o, g, sq, w, mid, vq, True{{}}), +s: Ge.Gear(o, g, ss, w, mid, vs, False{{}})) -> Pu.Gears(Sp.Rule{{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{{}}}}, Pu.Sizes{{sq, ss, mid, st, w, g}}):
  (bq, q1) = q
  (nq, q2) = q1
  (rq, sq2) = q2
  (bs, s1) = s
  (ns, s2) = s1
  (rs, ss2) = s2
  (((e1, e2), ((e3, e4), (e5, e6))),
    ((far_belt(o, g, sq, vq, 5n, 12n, st, bq), ((nq, far(o, g, sq, vq, 5n, 12n, st, bq)), (sq2, rq))), (far_belt(o, g, ss, vs, 12n, 28n, st, bs), ((ns, far(o, g, ss, vs, 12n, 28n, st, bs)), (ss2, rs)))))

def gears(+ts: M.Timing, +m: Nat, +owed: Nat) -> Pu.Gears(Sp.Rule{{ts, M.one(), M.gap(), T.val(43003328), T.val(18790450), m, owed, 0n, Sp.Free{{}}}}, Pu.Sizes{{43003360, 18790482, M.middle(), 0, Ge.side_room(), M.gap()}}):
  gears_by(ts, M.one(), M.gap(), 43003360, 18790482, M.middle(), 0, Ge.side_room(), T.val(43003328), T.val(18790450), m, owed, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, Ge.quick_gear(), Ge.slow_gear())

# ---- What k smelters can do ----

# r is at most what k smelters make.
def full(r: R.Rate, +k: Nat, +h: R.Le(r, Tb.rate(Nat.mul(30n, k)))) -> T.Le(H.owed_of(r), Nat.mul(H.per_of(r), k)):
  match r:
    case R.Rate{{+a, +p}}:
      full_num(a, 1n+p, k, h)

# ---- The start of a run ----

def two_zeros(+feeds: +List<B.Feed>, +c: R.Rate, +s: R.Rate) -> {{B.zeros(K.two_fed(feeds, c, s)) == [0n, 0n] : +List<Nat>}}:
  {{==}}

def live_of(+x: B.Site, +t: M.Timing, +l: B.Luck, +bad: Bool) -> B.Live:
  B.Live{{B.plant_of(x, t, l), B.start(x, l, bad)}}

def live_site({S0A}, +t: M.Timing, +orders: +List<B.Row>, +used: +List<B.Row>, +c: R.Rate, +s: R.Rate, +tr: {{B.has_tray(places) == False{{}} : Bool}}) ->
    {{live_of({SITE("c","s")}, t, B.Luck{{orders, used}}, B.dock_short({SITE("c","s")}, B.Luck{{orders, used}})) == B.Live{{{PLX("c","s")}, {STX}}} : B.Live}}:
  %Equal.sym(Bool, B.has_tray(places), False{{}}, tr) : {{B.Live{{B.Plant{{B.trays(_, {PRT}, places, orders), K.two_fed(feeds, c, s)}}, B.State{{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{{}}, B.short_of(B.docked(_, places, orders))}}}} == B.Live{{{PLX("c","s")}, {STX}}} : B.Live}}
  {{==}}

law begin_is:
  for +p: Tb.Print
  for +places: +List<B.Tile>
  for +feeds: +List<B.Feed>
  for +nodes: +List<Nat>
  for +own: +List<Nat>
  for +t: M.Timing
  for +orders: +List<B.Row>
  for +used: +List<B.Row>
  for +c: R.Rate
  for +s: R.Rate
  for +es: {{B.site({DS("c","s")}) == {SITE("c","s")} : B.Site}}
  for +pl: M.Yes(B.placed({DS("c","s")}))
  for +tr: {{B.has_tray(places) == False{{}} : Bool}}
  {{B.Live{{{PLX("c","s")}, {STX}}} == K.begin(p, c, s, t, B.Luck{{orders, used}}) : B.Live}}

def begin_is(p, places, feeds, nodes, own, t, orders, used, c, s, es, pl, tr):
  %Equal.sym(Bool, B.placed({DS("c","s")}), True{{}}, pl) : {{B.Live{{{PLX("c","s")}, {STX}}} == live_of(B.site({DS("c","s")}), t, B.Luck{{orders, used}}, Bool.not(_) || B.dock_short(B.site({DS("c","s")}), B.Luck{{orders, used}})) : B.Live}}
  %Equal.sym(B.Site, B.site({DS("c","s")}), {SITE("c","s")}, es) : {{B.Live{{{PLX("c","s")}, {STX}}} == live_of(_, t, B.Luck{{orders, used}}, B.dock_short(_, B.Luck{{orders, used}})) : B.Live}}
  Equal.sym(B.Live, live_of({SITE("c","s")}, t, B.Luck{{orders, used}}, B.dock_short({SITE("c","s")}, B.Luck{{orders, used}})), B.Live{{{PLX("c","s")}, {STX}}}, live_site(places, feeds, nodes, own, t, orders, used, c, s, tr))
'''
# rates
m_={"ts":"t","on":"B.power(places, nodes, own)","order":"B.order(places, 0n)","m":"H.per_of(r)","owed":"H.owed_of(r)","z":"z"}
def rs(t): return re.sub(r"(?<![\w.+])(ts|on|order|m|owed)(?![\w:(])",lambda q:m_[q.group(1)],gsub(t))
def a2(): return rs(AIM).replace("n1, p1, n2, p2","a, Nat.add(p1, Nat.mul(59n, 1n+p1)), b, Nat.add(p2, Nat.mul(59n, 1n+p2))")
AI=f"aim_of(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, t, orders, r, o, g, vq, vs, z, gc, gd)"
AIt=lambda t:AI.replace(" t,",f" {t},",1)
MI=rs(MIND).replace("False{}, 0n, 0n, 0n, 0n, Sa","False{}, 0n, 0n, 0n, 0n, Sa").replace(", c, d}",", R.per_tick(c), R.per_tick(s)}")
VA="+places: +List<B.Tile>, +bs: +List<B.Part>, +ns: +List<Pl.Ways>, +ks: +List<Sp.Spot>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, "+CERT
VN=re.sub(r"\+(\w+): .*?(?=, \+|$)",r"\1",VA)
RT="+orders: +List<B.Row>, +r: R.Rate, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +z: Pu.Sizes"
RTn="orders, r, o, g, vq, vs, z"
ORD="B.order(places, 0n)"
CKO=CK.replace("order","B.order(places, 0n)",1)
def GEA(t): return f"Pu.Gears(Sp.Rule{{{t}, o, g, vq, vs, H.per_of(r), H.owed_of(r), 0n, Sp.Free{{}}}}, z)"
SEE=lambda i,c="c",s="s":f"S9.seen(w, {i}n, {PLX(c,s)}, {STX})"
SET=f"M.Both(M.Yes(S9.settles({SEE(0)}, R.per_tick(gc), 0n)), M.Yes(S9.settles({SEE(1)}, R.per_tick(gd), 0n)))"
FACTS=f"""  +eb: {{Ds.bares(places, 0n, places, B.power(places, nodes, own)) == bs : +List<B.Part>}}, +en: {{Ds.nears(places, places) == ns : +List<Pl.Ways>}}, +ek: {{Pl.kinds_of(ks) == ks : +List<Sp.Spot>}},
  +h: M.Yes({CKO}), +hk: R.Le(r, Tb.rate(Nat.mul(30n, k))), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{{30n, 0n}}), +od: R.Le(gd, R.Rate{{30n, 0n}})"""
FN="eb, en, ek, h, hk, hc, hd, oc, od"
H+=f'''
# ---- For one request ----

def aim_of({VA}, +t: M.Timing, {RT}, gc: R.Rate, gd: R.Rate) -> Rd.Aim:
  match gc gd:
    case R.Rate{{+a, +p1}} R.Rate{{+b, +p2}}:
      {a2()}

def aim_owes({VA}, +t: M.Timing, {RT}, gc: R.Rate, gd: R.Rate) -> {{Rd.owes({AI}) == H.owed_of(r) : Nat}}:
  match gc gd:
    case R.Rate{{+a, +p1}} R.Rate{{+b, +p2}}:
      {{==}}

def aim_part({VA}, +t: M.Timing, {RT}, gc: R.Rate, gd: R.Rate) -> {{Rd.part({AI}) == H.per_of(r) : Nat}}:
  match gc gd:
    case R.Rate{{+a, +p1}} R.Rate{{+b, +p2}}:
      {{==}}

def mind_of(+places: +List<B.Tile>, +ks: +List<Sp.Spot>, +orders: +List<B.Row>, +used: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> Rd.Mind:
  {MI}

def settled(+m: B.Plant, +x: B.State, +w: +List<S9.Haul>, +gc: R.Rate, +gd: R.Rate, fair: S9.Fair([R.per_tick(gc), R.per_tick(gd)], w, m, x)) -> M.Both(M.Yes(S9.settles(S9.seen(w, 0n, m, x), R.per_tick(gc), 0n)), M.Yes(S9.settles(S9.seen(w, 1n, m, x), R.per_tick(gd), 0n))):
  Th.both_settled(S9.settles(S9.seen(w, 0n, m, x), R.per_tick(gc), 0n), S9.settles(S9.seen(w, 1n, m, x), R.per_tick(gd), 0n), R.per_tick(gc), R.per_tick(gd), w, m, x, {{==}}, {{==}}, fair)

def begins({VA}, +t: M.Timing, {RT}, gc: R.Rate, gd: R.Rate, +used: +List<B.Row>, +c: R.Rate, +s: R.Rate, +w: +List<S9.Haul>, +ge: {GEA("t")},
{FACTS},
  set: {SET}) ->
    An.Keep(t, {AI}, mind_of(places, ks, orders, used, c, s), Ri.Ride{{w, {PLX("c","s")}, {STX}}}):
  match gc gd:
    case R.Rate{{+a, +p1}} R.Rate{{+b, +p2}}:
      (x, y) = set
      Kp.keep_new(places, bs, ns, ks, {ORD}, outs, {", ".join(GV[i] for i in ("enc","dic","bac","ens","dis","bas"))}, jc, qc, js, qs, k, top, t, o, g, vq, vs, H.per_of(r), H.owed_of(r), z, B.power(places, nodes, own), orders, used,
        a, Nat.add(p1, Nat.mul(59n, 1n+p1)), b, Nat.add(p2, Nat.mul(59n, 1n+p2)), R.per_tick(c), R.per_tick(s), w, eb, en, ek, ge, Th.per_some(r), full(r, k, hk), h,
        Th.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 40n), a, Nat.add(p1, Nat.mul(59n, 1n+p1)), {SEE(0)}, Th.under_one(a, p1, oc), Th.coal_use(r, R.Rate{{a, p1}}, hc), x),
        Th.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 20n), b, Nat.add(p2, Nat.mul(59n, 1n+p2)), {SEE(1)}, Th.under_one(b, p2, od), Th.sand_use(r, R.Rate{{b, p2}}, hd), y))

def steady_one({VA}, {RT}, +gc: R.Rate, +gd: R.Rate, +used: +List<B.Row>, +c: R.Rate, +s: R.Rate, +g1: {GEA("M.Nominal{}")}, +g2: {GEA("M.Float{}")},
{FACTS}) ->
    Up.SteadyAny(B.Live{{{PLX("c","s").replace(" t,"," M.Nominal{},")}, {STX}}}, B.Live{{{PLX("c","s").replace(" t,"," M.Float{},")}, {STX}}}, r, [R.per_tick(gc), R.per_tick(gd)]):
'''
def side(t,ge):
    P=PLX("c","s").replace(" t,",f" {t},")
    return f"+w => fair => begins({VN}, {t}, {RTn}, gc, gd, used, c, s, w, {ge}, {FN}, settled({P}, {STX}, w, gc, gd, fair))"
def al(f,t): return f"{f}({VN}, {t}, {RTn}, gc, gd)"
def Pt(t): return PLX("c","s").replace(" t,",f" {t},")
MO="mind_of(places, ks, orders, used, c, s)"
n_,f_="M.Nominal{}","M.Float{}"
H+=f'''  An.steady_by(r, [R.per_tick(gc), R.per_tick(gd)], {al("aim_of",n_)}, {MO}, {Pt(n_)}, {STX}, {al("aim_of",f_)}, {MO}, {Pt(f_)}, {STX},
    {al("aim_owes",n_)}, {al("aim_part",n_)}, {al("aim_owes",f_)}, {al("aim_part",f_)},
    {side(n_,"g1")},
    {side(f_,"g2")})

# ---- The print ----

# The checks of a print whose site is worked out. ks: what each block is for,
# outs: the outlets' belts, jc and js: the first belts of coal and of sand.
def good_site(+x: B.Site, +ks: +List<Sp.Spot>, {CERT}) -> Bool:
  match x:
    case B.Site{{+places, +feeds, +nodes, +own}}:
      Bool.not(B.has_tray(places)) && {CK.replace("checks","Kp.checks").replace("bs,","Ds.bares(places, 0n, places, B.power(places, nodes, own)),",1).replace("ns,","Ds.nears(places, places),",1).replace("ks,","Pl.kinds_of(ks),",1).replace("order,",ORD+",",1)}

# The whole check. For a print given in full it is worked out to True.
def ok(+p: Tb.Print, +ks: +List<Sp.Spot>, {CERT}) -> Bool:
  (Po.ports_ok(Tb.base_of(p)) && (B.placed({DS(Zr,Zr)}) && (R.is_le(Tb.first_cap(Tb.base_of(p)), R.Rate{{30n, 0n}}) && R.is_le(Tb.second_cap(Tb.base_of(p)), R.Rate{{30n, 0n}})))) &&
    good_site(B.site({DS(Zr,Zr)}), ks, outs, jc, qc, js, qs, k, top)
'''
H=H.replace("# ---- What k smelters can do ----","""# ---- What k smelters can do ----

# 20 a <= 30 k d gives 2 a <= 3 d k.
def full_num(+a: Nat, +d: Nat, +k: Nat, +h: T.Le(Nat.mul(a, 20n), Nat.mul(Nat.mul(30n, k), d))) -> T.Le(Nat.mul(2n, a), Nat.mul(Nat.mul(3n, d), k)):
  +u = {Nat.mul(k, d) : Nat}
  R.le_mul_cancel(Nat.mul(2n, a), Nat.mul(Nat.mul(3n, d), k), 9n,
    (%A.mul_comm(10n, Nat.mul(2n, a)) : T.Le(_, Nat.mul(Nat.mul(Nat.mul(3n, d), k), 10n))
      (%A.mul_comm(10n, Nat.mul(Nat.mul(3n, d), k)) : T.Le(Nat.mul(10n, Nat.mul(2n, a)), _)
        (%Equal.sym(Nat, Nat.mul(Nat.mul(3n, d), k), Nat.mul(3n, Nat.mul(d, k)), A.mul_assoc(3n, d, k)) : T.Le(Nat.mul(10n, Nat.mul(2n, a)), Nat.mul(10n, _))
          (%A.mul_comm(k, d) : T.Le(Nat.mul(10n, Nat.mul(2n, a)), Nat.mul(10n, Nat.mul(3n, _)))
            T.lin(T.Claim{T.Times{10n, T.Times{2n, T.V{0n}}}, T.Times{10n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Times{30n, T.V{1n}}}], [a, u],
              ((%A.mul_comm(a, 20n) : T.Le(_, Nat.mul(30n, u))
                (%A.mul_assoc(30n, k, d) : T.Le(Nat.mul(a, 20n), _)
                  h)), Unit{}), {==}))))))
""",1)
H=H.replace("def gears_by(","""# A belt is left behind from its start.
def far(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +st: U32, b: Tf.Belt(o, g, s, v, c, j)) -> Dr.Near(o, st, Nat.mul(1n+j, v)):
  (sp, wi) = b
  (a, x) = wi
  A.le_trans(T.val(o), Nat.mul(1n+j, v), Nat.add(T.val(st), Nat.mul(1n+j, v)), a, A.le_add_l(T.val(st), Nat.mul(1n+j, v)))

def far_belt(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +st: U32, b: Tf.Belt(o, g, s, v, c, j)) -> Tf.Belt(o, g, s, v, c, j):
  b

def gears_by(""",1).replace("(bq, q1) = q","(+bq, q1) = q").replace("(bs, s1) = s","(+bs, s1) = s")
H=re.sub(r"far_belt\((?!\+)[^()]*, (b[qs])\)",r"\1",H); H=re.sub(r"def far_belt.*?\n  b\n\n","",H,flags=re.S)
H=re.sub(r"(?<![\w.])checks\(","Kp.checks(",H)
AXX=[x for x in KX if not x.endswith("as H")]+[f"import ./{f}.bend as {n}" for f,n in [("AutoKeep","Kp"),("AutoPorts","Po"),("AutoGear","Ge"),("Behind","H"),("ThreeFeed","Tf"),("ThreeAny","Th"),("KeepUp","K"),("Table","Tb"),("AnyUp","Up"),("AutoPut","Pu")]]
TAIL=f'''
law sound_site:
  for +p: Tb.Print
{fors(S0A)}  for +ks: +List<Sp.Spot>
{fors(CERT)}  for +e0: {{B.site({DS(Zr,Zr)}) == B.Site{{places, feeds, nodes, own}} : B.Site}}
  for +hp: M.Yes(Po.ports_ok(Tb.base_of(p)))
  for +hq: M.Yes(B.placed({DS(Zr,Zr)}))
  for +c1: R.Le(Tb.first_cap(Tb.base_of(p)), R.Rate{{30n, 0n}})
  for +c2: R.Le(Tb.second_cap(Tb.base_of(p)), R.Rate{{30n, 0n}})
  for +hg: M.Yes(good_site(B.Site{{places, feeds, nodes, own}}, ks, outs, jc, qc, js, qs, k, top))
  Up.AnyUp(p, Tb.rate(Nat.mul(30n, k)))

def fed_twice(+feeds: +List<B.Feed>, +c: R.Rate, +s: R.Rate, +c2: R.Rate, +s2: R.Rate) -> {{K.two_fed(K.two_fed(feeds, c, s), c2, s2) == K.two_fed(feeds, c2, s2) : +List<B.Feed>}}:
  {{==}}

# The site for the rates c and s.
def site_at(+p: Tb.Print, {S0A}, +e0: {{B.site({DS(Zr,Zr)}) == B.Site{{places, feeds, nodes, own}} : B.Site}}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +c: R.Rate, +s: R.Rate) -> {{B.site({DS("c","s")}) == {SITE("c","s")} : B.Site}}:
  %e0 : {{B.site({DS("c","s")}) == Po.refed(_, c, s) : B.Site}}
  Po.site_is(Tb.base_of(p), c, s, hp)

def tray_no(b: Bool, +h: M.Yes(Bool.not(b))) -> {{b == False{{}} : Bool}}:
  match b:
    case True{{}}:
      Empty.absurd({{True{{}} == False{{}} : Bool}}, M.clash(h))
    case False{{}}:
      {{==}}

def asks(+p: Tb.Print, {S0A}, +gc: R.Rate, +gd: R.Rate, +e: {{B.site({DS("gc","gd")}) == {SITE("gc","gd")} : B.Site}}) -> {{[R.per_tick(gc), R.per_tick(gd)] == S9.asked({DS("gc","gd")}) : +List<R.Rate>}}:
  %Equal.sym(B.Site, B.site({DS("gc","gd")}), {SITE("gc","gd")}, e) : {{[R.per_tick(gc), R.per_tick(gd)] == S9.feed_rates(S9.site_feeds(_)) : +List<R.Rate>}}
  {{==}}

def for_luck(l: B.Luck, +p: Tb.Print, {S0A}, +ks: +List<Sp.Spot>, {CERT}, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +z: Pu.Sizes, +r: R.Rate, +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, +g1: {GEA(n_)}, +g2: {GEA(f_)},
  +e0: {{B.site({DS(Zr,Zr)}) == B.Site{{places, feeds, nodes, own}} : B.Site}}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +hq: M.Yes(B.placed({DS(Zr,Zr)})), +hg: M.Yes(good_site(B.Site{{places, feeds, nodes, own}}, ks, outs, jc, qc, js, qs, k, top)),
  +hk: R.Le(r, Tb.rate(Nat.mul(30n, k))), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{{30n, 0n}}), +od: R.Le(gd, R.Rate{{30n, 0n}})) -> Up.SteadyAny(K.begin(p, c, s, M.Nominal{{}}, l), K.begin(p, c, s, M.Float{{}}, l), r, S9.asked({DS("gc","gd")})):
  match l:
    case B.Luck{{+orders, +used}}:
      +bs = {{Ds.bares(places, 0n, places, B.power(places, nodes, own)) : +List<B.Part>}}
      +ns = {{Ds.nears(places, places) : +List<Pl.Ways>}}
      +kz = {{Pl.kinds_of(ks) : +List<Sp.Spot>}}
      +es = {{site_at(p, places, feeds, nodes, own, e0, hp, c, s) : {{B.site({DS("c","s")}) == {SITE("c","s")} : B.Site}}}}
      +pl = {{Po.placed_same(Tb.base_of(p), c, s, hp, hq) : M.Yes(B.placed({DS("c","s")}))}}
      +tr = {{tray_no(B.has_tray(places), M.left(Bool.not(B.has_tray(places)), {CKO.replace("checks","Kp.checks").replace("ks,","kz,",1)}, hg)) : {{B.has_tray(places) == False{{}} : Bool}}}}
      Th.any_as(B.Live{{{Pt(n_)}, {STX}}}, B.Live{{{Pt(f_)}, {STX}}}, K.begin(p, c, s, M.Nominal{{}}, B.Luck{{orders, used}}), K.begin(p, c, s, M.Float{{}}, B.Luck{{orders, used}}), r, [R.per_tick(gc), R.per_tick(gd)], S9.asked({DS("gc","gd")}),
        begin_is(p, places, feeds, nodes, own, M.Nominal{{}}, orders, used, c, s, es, pl, tr), begin_is(p, places, feeds, nodes, own, M.Float{{}}, orders, used, c, s, es, pl, tr), asks(p, places, feeds, nodes, own, gc, gd, site_at(p, places, feeds, nodes, own, e0, hp, gc, gd)),
        steady_one(places, bs, ns, kz, feeds, nodes, own, outs, jc, qc, js, qs, k, top, orders, r, o, g, vq, vs, z, gc, gd, used, c, s, g1, g2, {{==}}, {{==}}, Sa.kinds_twice(ks), M.right(Bool.not(B.has_tray(places)), {CKO.replace("checks","Kp.checks").replace("ks,","kz,",1)}, hg), hk, hc, hd, oc, od))

def sound_site(p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, e0, hp, hq, c1, c2, hg):
  +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    for_enough(p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, e0, hp, hq, c1, c2, hg, r, le, c, s, gc, gd, l, g)

# A checked print keeps up at every rate its smelters can make.
law sound:
  for +p: Tb.Print
  for +ks: +List<Sp.Spot>
{fors(CERT)}  for +h: M.Yes(ok(p, ks, outs, jc, qc, js, qs, k, top))
  Up.AnyUp(p, Tb.rate(Nat.mul(30n, k)))

def sound_go(x: B.Site, +p: Tb.Print, +ks: +List<Sp.Spot>, {CERT}, +e0: {{B.site({DS(Zr,Zr)}) == x : B.Site}}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +hq: M.Yes(B.placed({DS(Zr,Zr)})), +c1: R.Le(Tb.first_cap(Tb.base_of(p)), R.Rate{{30n, 0n}}), +c2: R.Le(Tb.second_cap(Tb.base_of(p)), R.Rate{{30n, 0n}}),
  +hg: M.Yes(good_site(x, ks, outs, jc, qc, js, qs, k, top))) -> Up.AnyUp(p, Tb.rate(Nat.mul(30n, k))):
  match x:
    case B.Site{{+places, +feeds, +nodes, +own}}:
      sound_site(p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, e0, hp, hq, c1, c2, hg)

def sound(p, ks, outs, jc, qc, js, qs, k, top, h):
  +a1 = {{Po.ports_ok(Tb.base_of(p)) : Bool}}
  +a2 = {{B.placed({DS(Zr,Zr)}) : Bool}}
  +a3 = {{R.is_le(Tb.first_cap(Tb.base_of(p)), R.Rate{{30n, 0n}}) : Bool}}
  +a4 = {{R.is_le(Tb.second_cap(Tb.base_of(p)), R.Rate{{30n, 0n}}) : Bool}}
  +gs = {{good_site(B.site({DS(Zr,Zr)}), ks, outs, jc, qc, js, qs, k, top) : Bool}}
  +u = {{M.left(a1 && (a2 && (a3 && a4)), gs, h) : M.Yes(a1 && (a2 && (a3 && a4)))}}
  +v = {{M.right(a1, a2 && (a3 && a4), u) : M.Yes(a2 && (a3 && a4))}}
  +y = {{M.right(a2, a3 && a4, v) : M.Yes(a3 && a4)}}
  sound_go(B.site({DS(Zr,Zr)}), p, ks, outs, jc, qc, js, qs, k, top, {{==}}, M.left(a1, a2 && (a3 && a4), u), M.left(a2, a3 && a4, v), M.left(a3, a4, y), M.right(a3, a4, y), M.right(a1 && (a2 && (a3 && a4)), gs, h))
'''
FE=f'''def for_enough(+p: Tb.Print, {S0A}, +ks: +List<Sp.Spot>, {CERT}, +e0: {{B.site({DS(Zr,Zr)}) == B.Site{{places, feeds, nodes, own}} : B.Site}}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +hq: M.Yes(B.placed({DS(Zr,Zr)})), +c1: R.Le(Tb.first_cap(Tb.base_of(p)), R.Rate{{30n, 0n}}), +c2: R.Le(Tb.second_cap(Tb.base_of(p)), R.Rate{{30n, 0n}}),
  +hg: M.Yes(good_site(B.Site{{places, feeds, nodes, own}}, ks, outs, jc, qc, js, qs, k, top)), +r: R.Rate, +le: R.Le(r, Tb.rate(Nat.mul(30n, k))), +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, +l: B.Luck, g: K.Enough(Tb.base_of(p), r, gc, gd)) -> Up.SteadyAny(K.begin(p, c, s, M.Nominal{{}}, l), K.begin(p, c, s, M.Float{{}}, l), r, S9.asked({DS("gc","gd")})):
  (x, y) = g
  (a, b) = x
  (d, e) = y
  for_luck(l, p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, M.one(), M.gap(), T.val(43003328), T.val(18790450), Pu.Sizes{{43003360, 18790482, M.middle(), 0, Ge.side_room(), M.gap()}}, r, c, s, gc, gd, gears(M.Nominal{{}}, H.per_of(r), H.owed_of(r)), gears(M.Float{{}}, H.per_of(r), H.owed_of(r)),
    e0, hp, hq, hg, le, a, b, R.trans(gc, Tb.first_cap(Tb.base_of(p)), R.Rate{{30n, 0n}}, d, c1), R.trans(gd, Tb.second_cap(Tb.base_of(p)), R.Rate{{30n, 0n}}, e, c2))

'''
TAIL=TAIL.replace("def sound_site(",FE+"def sound_site(",1).replace("Kp.Kp.","Kp.")
if __name__=="__main__":
    H=(H+TAIL).replace("Kp.Kp.","Kp.")
    open('/home/user/mindustry-wiki/model/Auto.bend','w').write(imports(H,AXX)+H)
