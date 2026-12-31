f='/home/user/mindustry-wiki/model/AutoHop.bend'; s=open(f).read()
mark="# ---- Nothing goes ----"
if mark in s: s=s[:s.index(mark)]
if "AutoDrop.bend" not in s: s=s.replace("import ./AutoDoze.bend as Dz\n","import ./AutoDoze.bend as Dz\nimport ./AutoDrop.bend as De\n")
X="Sp.Link{True{}, item, %s, odd, had, far}"
Y="Sp.Link{False{}, item, %s, %s, True{}, far}"
SET=lambda l,i,y:"List.set(&2, Sp.Spot, %s, %s, %s)"%(l,i,y)
GET=lambda l,i,y:"{List.get(&2, Sp.Spot, %s, %s) == Some{%s} : Maybe<&2, Sp.Spot>}"%(l,i,y)
HD="+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +odd: Bool, +had: Bool, +far: Nat"
HA="e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far"
TL="+end: Bool, +k2: Nat, +r: Nat, +h: Nat"
TA="end, k2, r, h"
TS="Sp.Tail{end, item, k2, r, h, i}"
def H(k):
    x=X%k
    return ("+so: M.Yes(Co.solid(item)), +get: "+GET("xs","i",x)+", +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +g0: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>},\n"
     "  +fit: Sp.Fit(S.h_r(e), p, "+x+", c, c0), +q: Sp.Queue(i, "+x+", c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w)")
HN="so, get, gp, gc, g0, fit, q, st, ou, fu, le"
FA=lambda k:"(S.h_r(e), p, c, c0, True{}, item, %s, odd, had, far, fit)"%k
sel=lambda F: F("Ta.InLine{M.Coal{}, Sp.r_m(S.h_r(e))}")+", "+F("Ta.InLine{M.Sand{}, Sp.r_m(S.h_r(e))}")+", "+F("Ta.Yet{}")+", "+F("Ta.Did{}")+", "+F("Ta.Worth{}")
STK=lambda k,o:"En.stock(Sp.ore(item), %s, tk, tu, M.ones(%s), True{})"%(k,o)
new=Y%("k","odd2")
x=X%"k"
o=mark+f'''

def far_gone(+xs: +List<Sp.Spot>, +i: Nat, +far: Nat, +y: Sp.Spot, +z: Sp.Spot, +ne: M.No(Nat.is_eq(i, far)), +gy: {GET("xs","far","z")}) -> {GET(SET("xs","i","y"),"far","z")}:
  Equal.trans(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, {SET("xs","i","y")}, far), List.get(&2, Sp.Spot, xs, far), Some{{z}}, Ta.get_other(xs, i, far, y, ne), gy)

# What the link at i asks of its end at far, once it is y.
def draws(+zs: +List<Sp.Spot>, +i: Nat, +item: M.Item, +k: Nat, +odd2: Bool, +far: Nat, {TL}, +gz: {GET("zs","far",TS)},
  +lg: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(False{{}}, True{{}}, odd2, Sp.is_full(k2), end)), r)) -> Sp.Tie(zs, i, {new}):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, zs, far), Some{{{TS}}}, gz) : Sp.Drawn(i, False{{}}, item, k, odd2, True{{}}, _)
  ({{==}}, ({{==}}, lg))

def shut_go({HD}, +k: Nat, +odd2: Bool, +tk: M.Item, +tu: Nat, {TL}, +out: B.Work,
  {H("k")},
  +gy: {GET("xs","far",TS)}, +lg: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(False{{}}, True{{}}, odd2, Sp.is_full(k2), end)), r), +ne: M.No(Nat.is_eq(i, far)),
  +cl: Ph.Closed(e, xs, i, {new}, n, top, w, out)) -> Sc.After(e, B.warm_of(t), v, n, top, out):
  ({SET("xs","i",new)}, (Ph.closed_stand(e, xs, i, {new}, n, top, w, out, cl), (Ph.outlets_phase(Pl.p_outs(S.h_p(e)), xs, 0n, 0n, i, {x}, {new}, get, {{==}}, {{==}}, ({{==}}, {{==}}),
      draws({SET("xs","i",new)}, i, item, k, odd2, far, {TA}, far_gone(xs, i, far, {new}, {TS}, ne, gy), lg), ou),
    (Ph.closed_fuel(e, xs, i, {new}, n, top, w, out, cl), level_even(e, B.warm_of(t), v, xs, {SET("xs","i",new)}, w, out, {sel(lambda q: f"Ta.sum_same(xs, i, {q}, {x}, {new}, get, "+"{==})")}, A.le_of_eq(Sl.sold_of(w), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), Ph.closed_sold(e, xs, i, {new}, n, top, w, out, cl))), le)))))

def link_awake(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +fit: Sp.Fit(r, p, Sp.Link{{fresh, item, n, odd, had, far}}, c, c0)) -> {{B.cell_asleep(c) == False{{}} : Bool}}:
  %Equal.sym(B.Cell, c, Sp.stock_cell(item, n, M.ones(odd), had, c), Ph.link_cell(r, p, c, c0, fresh, item, n, odd, had, far, fit)) : {{B.cell_asleep(_) == False{{}} : Bool}}
  Ph.stock_wakes(Sp.ore(item), n, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had)

def new_fit(+r: Sp.Rule, +p: B.Part, +c0: B.Cell, +item: M.Item, +k: Nat, +odd2: Bool, +far: Nat, +tk: M.Item, +tu: Nat, +low: M.No(Sp.is_melt(c0)), +ep: {{p == Sp.span_part(far, p) : B.Part}}, +ten: T.Le(k, 10n)) -> Sp.Fit(r, p, {new}, {STK("k","odd2")}, c0):
  (low, ((ep, Ph.own_stock(item, k, tk, tu, M.ones(odd2), True{{}})), (ten, Unit{{}})))

# The link stays as it is and only its count changes.
def shut({HD}, +k: Nat, +odd2: Bool, +tk: M.Item, +tu: Nat, {TL},
  {H("k")},
  +gy: {GET("xs","far",TS)}, +lg: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(False{{}}, True{{}}, odd2, Sp.is_full(k2), end)), r)) -> Sc.After(e, B.warm_of(t), v, n, top, B.settle(i, B.Moved{{{STK("k","odd2")}, w}})):
  +ep = {{Ph.link_part{FA("k")} : {{p == Sp.span_part(far, p) : B.Part}}}}
  shut_go({HA}, k, odd2, tk, tu, {TA}, B.settle(i, B.Moved{{{STK("k","odd2")}, w}}), {HN}, gy, lg,
    two_places(Nat.is_eq(i, far), xs, i, far, {x}, {TS}, {{==}}, get, gy, {{==}}, {{==}}),
    Ph.stock_close(e, xs, w, i, p, c, c0, {x}, {new}, item, k, tk, tu, M.ones(odd2), True{{}}, n, top, get, gp, gc, g0,
      Ph.plain_as(p, Some{{B.Way{{far, Sp.aim_of(p)}}}}, True{{}}, Sp.open_of(p), Sp.near_of(p), ep), {{==}}, {{==}}, {{==}}, {{==}}, link_awake{FA("k")},
      new_fit(S.h_r(e), p, c0, item, k, odd2, far, tk, tu, Ph.link_low{FA("k")}, ep, Ph.link_ten{FA("k")}), q, st, fu))
'''
open(f,'w').write(s+o)
