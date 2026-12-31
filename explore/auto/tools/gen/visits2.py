import sys; sys.path.insert(0,'/tmp/gen')
from visits import *
import visits
H=visits.H+f'''
# ---- A belt ----

def belt_as(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +quick: Bool, +ep: {{p == Sp.belt_part(quick, p) : B.Part}}, +ec: {{c == Sp.belt_cell(c) : B.Cell}},
  h: {AF(ROLL("Sp.load_of(c)"))}) -> {GO("Some{p}","c")}:
  %Equal.sym(B.Part, p, Sp.belt_part(quick, p), ep) : {GO("Some{_}","c")}
  %Equal.sym(B.Cell, c, Sp.belt_cell(c), ec) : {GO("Some{"+BP("quick")+"}","_")}
  h

def empty_row(+o: U32, +v: Nat, +c: Nat, +it: M.Item, load: M.Load, +h: Dr.Row(o, v, c, it, Dr.D0{{}}, load)) -> {{load == M.Empty{{}} : M.Load}}:
  match load:
    case M.Empty{{}}:
      {{==}}
    case M.One{{+a, +p}}:
      Empty.absurd({{M.One{{a, p}} == M.Empty{{}} : M.Load}}, h)
    case M.Two{{+a, +p, +b, +q}}:
      Empty.absurd({{M.Two{{a, p, b, q}} == M.Empty{{}} : M.Load}}, h)
    case M.Three{{+a, +p, +b, +q, +k, +r}}:
      Empty.absurd({{M.Three{{a, p, b, q, k, r}} == M.Empty{{}} : M.Load}}, h)

'''
D0=lambda x:x.replace("due","Dr.D0{}")
HD1="Sp.Head{True{}, item, quick, due, gg}"; HD0="Sp.Head{True{}, item, quick, Dr.D0{}, gg}"; HE0="Sp.Head{False{}, item, quick, Dr.D0{}, gg}"
DR1="Sp.Drain{True{}, quick, side, due, s}"; DR0="Sp.Drain{True{}, quick, side, Dr.D0{}, s}"; DE0="Sp.Drain{False{}, quick, side, Dr.D0{}, s}"
def dz(name,pars,x,y):
    return f'''def {name}(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, {pars}+out: B.Work, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{x}}} : Maybe<&2, Sp.Spot>}}, h: Dz.Dozed(e, i, {y}, xs, n, top, Sl.sold_of(w), out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (s1, h1) = h
  (f1, so) = h1
  (List.set(&2, Sp.Spot, xs, i, {y}), (s1, (Ta.outlets_same(Pl.p_outs(S.h_p(e)), xs, 0n, 0n, i, {x}, {y}, get, {{==}}, ou), (f1, Le.level_set(e, warm, v, xs, w, out, i, {x}, {y}, get, {{==}}, {{==}}, {{==}}, {{==}},
    (%Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), so) : T.Le(Nat.add(Ta.val(Ta.Worth{{}}, {x}), Nat.mul(40n, Sl.sold_of(w))), Nat.add(Ta.val(Ta.Worth{{}}, {y}), Nat.mul(40n, _)))
      A.le_refl(Nat.add(Ta.val(Ta.Worth{{}}, {x}), Nat.mul(40n, Sl.sold_of(w))))), le)))))

'''
H+=dz("head_dozed","+item: M.Item, +quick: Bool, +gg: Nat, ",HD0,HE0)+dz("drain_dozed","+quick: Bool, +side: Bool, +s: Nat, ",DR0,DE0)+dz("idle_dozed","","Sp.Idle{True{}}","Sp.Idle{False{}}")
SIDE="Dr.Site{S.h_parts(e), t, i, Sp.front_of(p), Sp.rot_of(p), item}"
def ld0(fn): return f"(%Equal.sym(M.Load, Sp.load_of(c), M.Empty{{}}, el) : {AF(ROLL('_'))}\n        {fn})"
TALL=lambda d:f"T.Le(Dr.rear({d}), 1n+Dr.roof(Dr.many({d}), Sp.whole(quick), Sp.apart(quick)))"
ROW=lambda it,d:f"Dr.Row(Sp.r_o({R}), Sp.r_v({R}, quick), Sp.apart(quick), {it}, {d}, Sp.load_of(c))"
NHY=lambda x:f"""+fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{{i}}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{x}}} : Maybe<&2, Sp.Spot>}}"""
CT2="+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell"
CA2="e, t, z, v, top, n, xs, w, i, p, c"
HA2="fi, st, ou, fu, le, get"
CALM=f"Li.Calm(gg, Sp.r_owed({R}), Nat.mul(Sp.r_m({R}), Sp.worth(item)), Sp.room(quick, False{{}}), 0n, A.pred(Dr.rear(due)))"
def branch(kind,x,fn_empty,call):
    out=""
    for d,m in (("Dr.D0{}",0),("Dr.D1{+a}",1),("Dr.D2{+a, +b}",2),("Dr.D3{+a, +b, +d}",3)):
        dd=d.replace("+","")
        out+=f"    case {d}:\n      "+(fn_empty if m==0 else call.replace("DUE",dd))+"\n"
    return out
SITEHEAD=f"M.Both(M.Both(M.Yes(Co.solid(item)), M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick))), M.Both(M.Yes(Pl.every(Pl.Melts{{Pl.p_kinds(S.h_p(e)), item}}, Sc.ends(e, i, p, item))), M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, Sc.ends(e, i, p, item)))))"
H+=f'''def head_done({CT2}, +item: M.Item, +quick: Bool, +due: Dr.Due, +gg: Nat, +out: B.Work, {NHY(HD1)}, +so: M.Yes(Co.solid(item)), +lo: M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick)), +calm: {CALM},
  h: M.Both(Ru.Headed(e, i, item, quick, gg, xs, n, top, out), T.Le(Sl.sold_of(w), Sl.sold_of(out)))) -> {AF("out")}:
  (h0, hs) = h
  (+zs, h1) = h0
  (+d, h2) = h1
  (+g2, h3) = h2
  (+s2, h4) = h3
  (+five, h5) = h4
  (+get2, h6) = h5
  (o2, h7) = h6
  (f2, credit) = h7
  head_put(e, B.warm_of(t), v, top, n, zs, out, s2, o2, f2, Le.level_head(item, e, t, z, B.warm_of(t), v, xs, zs, w, out, i, quick, gg, g2, d, fi, so, lo, s2, five, get2, credit, Ca.calm_five(gg, Sp.r_owed({R}), Nat.mul(Sp.r_m({R}), Sp.worth(item)), Sp.room(quick, False{{}}), A.pred(Dr.rear(due)), calm), hs, le))

def head_goes({CT2}, +item: M.Item, +quick: Bool, +due: Dr.Due, +gg: Nat, {NHY(HD1)}, +some: T.Le(1n, Dr.many(due)), +row: {ROW("item","due")}, +tall: {TALL("due")}, +calm: {CALM}, +so: M.Yes(Co.solid(item)), +lo: M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick)), +ev: M.Yes(Pl.every(Pl.Melts{{Pl.p_kinds(S.h_p(e)), item}}, Sc.ends(e, i, p, item))), +re: M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, Sc.ends(e, i, p, item)))) -> {AF(ROLL("Sp.load_of(c)"))}:
  head_done({CA2}, item, quick, due, gg, {ROLL("Sp.load_of(c)")}, {HA2}, so, lo, calm,
    Rs.head_rolls(e, t, i, Sp.front_of(p), Sp.rot_of(p), item, quick, due, gg, xs, n, top, Sl.sold_of(w), w, Sp.load_of(c), Sp.nap_of(c), z, Sc.firm_gears(e, t, z, fi), some, Sc.long_is({R}, item, quick, Pl.p_k(S.h_p(e)), Sc.firm_owed(e, t, z, fi), lo), calm, (so, ev), re, row, tall, get, st, ou, fu, A.le_refl(Sl.sold_of(w))))

def head_site({CT2}, +item: M.Item, +quick: Bool, +due: Dr.Due, +gg: Nat, {NHY(HD1)}, +some: T.Le(1n, Dr.many(due)), +row: {ROW("item","due")}, +tall: {TALL("due")}, +calm: {CALM}, h: {SITEHEAD}) -> {AF(ROLL("Sp.load_of(c)"))}:
  (h1, h2) = h
  (so, lo) = h1
  (ev, re) = h2
  head_goes({CA2}, item, quick, due, gg, {HA2}, some, row, tall, calm, so, lo, ev, re)

def head_any(due: Dr.Due, {CT2}, +item: M.Item, +quick: Bool, +gg: Nat, {NHY(HD1)}, +row: {ROW("item","due")}, +tall: {TALL("due")}, +calm: {CALM}, +si: {SITEHEAD}) -> {AF(ROLL("Sp.load_of(c)"))}:
  match due:
{branch("h",HD1,f"(%Equal.sym(M.Load, Sp.load_of(c), M.Empty{{}}, empty_row(Sp.r_o({R}), Sp.r_v({R}, quick), Sp.apart(quick), item, Sp.load_of(c), row)) : {AF(ROLL('_'))}"+chr(10)+f"        head_dozed(e, B.warm_of(t), v, top, n, xs, w, i, item, quick, gg, {ROLL('M.Empty{}')}, ou, le, get, Dz.head_dozes(e, t, i, Sp.speed(quick), M.one(), {LN}, item, quick, gg, xs, w, n, top, Sp.nap_of(c), get, st, fu)))",
 f"head_site({CA2}, item, quick, DUE, gg, {HA2}, {{==}}, row, tall, calm, si)")}
def visit_head({CTX}, +item: M.Item, +quick: Bool, +due: Dr.Due, +gg: Nat, {HY(HD1)}, fit: {FIT(HD1)}) -> {GO("Some{p}","c")}:
  (a, x1) = fit
  (runs, calm) = x1
  (ep, y1) = runs
  (ec, y2) = y1
  (row, y3) = y2
  (tall, y4) = y3
  belt_as(e, t, z, v, top, n, w, i, p, c, quick, ep, ec, head_any(due, {CA2}, item, quick, gg, {HA2}, row, tall, calm, si))

'''
H=H.replace("def head_done(",'''def head_put(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +zs: +List<Sp.Spot>, +out: B.Work, +s2: Pu.Stand(e, None{}, zs, out), +o2: Ta.Outlets(Pl.p_outs(S.h_p(e)), zs, 0n, 0n), +f2: Pu.Fuel(n, 1n+top, out), +l2: Sc.Level(e, warm, v, zs, out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (zs, (s2, (o2, (fuel_more(n, 1n+top, out, f2), l2))))

def head_done(''',1)
SITEDR="M.Both(M.Yes(Pl.is_con(Sc.ends(e, i, p, M.Silicon{}))), M.Yes(Pl.every(Pl.Sells{}, Sc.ends(e, i, p, M.Silicon{}))))"
DY="Sp.Drain{False{}, quick, side, d, s}"
H+=f'''# ---- An outlet ----

def sold_num(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {{Nat.add(c, d) == Nat.add(a, b) : Nat}}) -> T.Le(Nat.add(Nat.mul(40n, b), Nat.mul(40n, a)), Nat.add(Nat.mul(40n, d), Nat.mul(40n, c))):
  T.lin(T.Claim{{T.Plus{{T.Times{{40n, T.V{{1n}}}}, T.Times{{40n, T.V{{0n}}}}}}, T.Plus{{T.Times{{40n, T.V{{3n}}}}, T.Times{{40n, T.V{{2n}}}}}}}}, [T.Claim{{T.Times{{40n, T.Plus{{T.V{{0n}}, T.V{{1n}}}}}}, T.Times{{40n, T.Plus{{T.V{{2n}}, T.V{{3n}}}}}}}}], [a, b, c, d], (A.mul_le_mul_l(40n, Nat.add(a, b), Nat.add(c, d), A.le_of_eq(Nat.add(a, b), Nat.add(c, d), Equal.sym(Nat, Nat.add(c, d), Nat.add(a, b), e))), Unit{{}}), {{==}})

def drain_done(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +out: B.Work, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{DR1}}} : Maybe<&2, Sp.Spot>}},
  h: Sl.Sold(e, i, quick, side, s, xs, n, top, Nat.add(Sl.sold_of(w), Dr.many(due)), out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (+d, h1) = h
  (s1, h2) = h1
  (f1, so) = h2
  (List.set(&2, Sp.Spot, xs, i, {DY}), (s1, (Ta.outlets_same(Pl.p_outs(S.h_p(e)), xs, 0n, 0n, i, {DR1}, {DY}, get, {{==}}, ou), (fuel_more(n, 1n+top, out, f1),
    Le.level_set(e, warm, v, xs, w, out, i, {DR1}, {DY}, get, {{==}}, {{==}}, {{==}}, {{==}}, sold_num(Sl.sold_of(w), Dr.many(due), Sl.sold_of(out), Dr.many(d), so), le)))))

def drain_goes({CT2}, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, {NHY(DR1)}, +some: T.Le(1n, Dr.many(due)), +row: {ROW("M.Silicon{}","due")}, +tall: {TALL("due")}, h: {SITEDR}) -> {AF(ROLL("Sp.load_of(c)"))}:
  (con, ev) = h
  drain_done(e, B.warm_of(t), v, top, n, xs, w, i, quick, side, due, s, {ROLL("Sp.load_of(c)")}, ou, le, get,
    Sl.sell_rolls(e, t, i, Sp.front_of(p), Sp.rot_of(p), quick, side, due, s, xs, n, top, w, Sp.load_of(c), Sp.nap_of(c), z, Sc.firm_gears(e, t, z, fi), some, con, ev, row, tall, get, st, fu))

def drain_any(due: Dr.Due, {CT2}, +quick: Bool, +side: Bool, +s: Nat, {NHY(DR1)}, +row: {ROW("M.Silicon{}","due")}, +tall: {TALL("due")}, +si: {SITEDR}) -> {AF(ROLL("Sp.load_of(c)"))}:
  match due:
{branch("d",DR1,f"(%Equal.sym(M.Load, Sp.load_of(c), M.Empty{{}}, empty_row(Sp.r_o({R}), Sp.r_v({R}, quick), Sp.apart(quick), M.Silicon{{}}, Sp.load_of(c), row)) : {AF(ROLL('_'))}"+chr(10)+f"        drain_dozed(e, B.warm_of(t), v, top, n, xs, w, i, quick, side, s, {ROLL('M.Empty{}')}, ou, le, get, Dz.drain_dozes(e, t, i, Sp.speed(quick), M.one(), {LN}, quick, side, s, xs, w, n, top, Sp.nap_of(c), get, st, fu)))",
 f"drain_goes({CA2}, quick, side, DUE, s, {HA2}, {{==}}, row, tall, si)")}
def visit_drain({CTX}, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, {HY(DR1)}, fit: {FIT(DR1)}) -> {GO("Some{p}","c")}:
  (a, x1) = fit
  (runs, x2) = x1
  (ep, y1) = runs
  (ec, y2) = y1
  (row, y3) = y2
  (tall, y4) = y3
  belt_as(e, t, z, v, top, n, w, i, p, c, quick, ep, ec, drain_any(due, {CA2}, quick, side, s, {HA2}, row, tall, si))

# ---- A belt nobody uses ----

'''
IX="Sp.Idle{True{}}"
IC="B.Belt{M.Empty{}, M.one(), Sp.nap_of(c)}"
H+=f'''def idle_goes(p: B.Part, +e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +nap: Nat, +tr: M.Yes(Sp.is_track(p)), +st: Pu.Stand(e, Some{{i}}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{IX}}} : Maybe<&2, Sp.Spot>}}) -> {GO("Some{p}","B.Belt{M.Empty{}, M.one(), nap}")}:
  match p:
    case B.Track{{+speed, +armored, +rot, +front, +aligned}}:
      idle_dozed(e, B.warm_of(t), v, top, n, xs, w, i, B.settle(i, B.roll(M.Empty{{}}, nap, speed, B.limit(aligned, front, B.cells_of(w)), S.h_parts(e), t, B.Lane{{i, front, rot}}, w)), ou, le, get,
        Dz.idle_dozes(e, t, i, speed, B.limit(aligned, front, B.cells_of(w)), B.Lane{{i, front, rot}}, xs, w, n, top, nap, get, st, fu))
'''
for P,a in {"Oven":4,"Hub":1,"Cross":1,"Span":5,"Gate":3,"Lifter":3,"Stack":3,"Sink":0,"Fixed":0}.items():
    pp=f"B.{P}{{"+", ".join(f"+u{k}" for k in range(a))+"}"
    H+=f"    case {pp}:\n      Empty.absurd({GO('Some{'+pp.replace('+','')+'}','B.Belt{M.Empty{}, M.one(), nap}')}, M.clash(tr))\n"
H+=f'''
def visit_idle({CTX}, {HY(IX)}, fit: {FIT(IX)}) -> {GO("Some{p}","c")}:
  (a, x1) = fit
  (tr, ec) = x1
  %Equal.sym(B.Cell, c, {IC}, ec) : {GO("Some{p}","_")}
  idle_goes(p, e, t, v, top, n, xs, w, i, Sp.nap_of(c), tr, st, ou, fu, le, get)
'''
if __name__=="__main__": visits.write(H)
