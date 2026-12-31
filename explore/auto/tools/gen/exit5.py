exec(open('/tmp/gen/exit4.py').read())
TK=TXn("1n+k")
BY="Mo.beyond(S.h_parts(e), B.plain(i), %s, y)"
MT="Pl.Melts{Pl.p_kinds(S.h_p(e)), item}"
o+=f'''
# It gave an item to a smelter.
def gave_lag(+b: Bool, +k: Nat, +n: Nat, +fr: Bool, +had: Bool, +odd: Bool, +r: Nat, +is0: M.Yes(Nat.is_lt(k, 10n)), +h: T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, Sp.is_full(n), True{{}})), r)) -> T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, Sp.is_full(k), False{{}})), r):
  %Equal.sym(Bool, Nat.is_lt(k, 10n), True{{}}, is0) : T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, Bool.not(_), False{{}})), r)
  Ho.lag_room(b, Sp.lag(fr, had, odd, False{{}}, False{{}}), Sp.lag(fr, had, odd, Sp.is_full(n), True{{}}), r, lag_gave(fr, had, odd, Sp.is_full(n)), h)

def exit_gave({CO}, +k: Nat, +w2: B.Work, +ys: +List<Sp.Spot>, {CF("1n+k")}, +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)),
  +s1: Pu.Stand(e, Some{{i}}, ys, w2), +fv: {{Co.five(ys, item, {ROW}) == Co.more_here({qm}, Co.five(xs, item, {ROW})) : Co.Five}}, +gy: {GET("ys","i",TK)}, +o1: Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, 0n, 0n), +f1: Pu.Fuel(n0, top, w2), li: {LKD("ys","1n+k")}) -> {AFT%OUTk("k","w2")}:
  (+fr, p1) = li
  (+n3, p2) = p1
  (+odd, p3) = p2
  (+had, p4) = p3
  (+gl, +lg) = p4
  +out = {{{OUTk("k","w2")} : B.Work}}
  +cl = {{exit_closed(e, top, n0, ys, w2, i, item, 1n+k, k, r, r, h, h, from, tk, tu, count, hd, gy, A.le_trans(k, 1n+k, 10n, A.le_succ(k), nt), A.le_refl(h), dp, s1, f1, Fi.found(e, Some{{i}}, ys, w2, i, {TK}, gy, s1)) : Ph.Closed(e, ys, i, {TY1}, n0, top, w2, out)}}
  exit_after(e, B.warm_of(t), v, top, n0, ys, w2, i, item, 1n+k, k, r, r, h, h, from, {LLN}, out, gy, gl, Ho.two_places(Nat.is_eq(from, i), ys, from, i, {LK}, {TK}, {{==}}, gl, gy, {{==}}, {{==}}), o1, gave_lag(Nat.is_lt(n3, 10n), k, 1n+k, fr, had, odd, r, A.lt_of_succ_le(k, 10n, nt), lg), cl,
    exit_level(e, B.warm_of(t), v, xs, {SET("ys","i",TY1)}, w, out, item, h, h, so, bl, A.le_refl(h), flow_tail(xs, ys, i, item, True{{}}, 1n+k, k, r, r, h, h, from, {ROW}, so, gy,
        (%Equal.sym(Co.Five, Co.five(ys, item, {ROW}), Co.more_here({qm}, Co.five(xs, item, {ROW})), fv) : {{Co.more_here(Nat.mul(k, {qm}), _) == Co.more_here(Nat.mul(1n+k, {qm}), Co.five(xs, item, {ROW})) : Co.Five}}
          flow_gave(Co.five(xs, item, {ROW}), {qm}, k))), Inl{{{{==}}}},
      A.le_trans(Sl.sold_of(w), Sl.sold_of(w2), Sl.sold_of(out), hs, A.le_of_eq(Sl.sold_of(w2), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w2), Ph.closed_sold(e, ys, i, {TY1}, n0, top, w2, out, cl)))), lv))

def exit_fired({CO}, +k: Nat, +w2: B.Work, {CF("1n+k")}, +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)), fr: Go.Fires(e, Some{{i}}, xs, i, {TK}, item, {ROW}, n0, top, 0n, 0n, w2)) -> {AFT%OUTk("k","w2")}:
  (+ys, r1) = fr
  (s1, r2) = r1
  (fv, r3) = r2
  (+gy, r4) = r3
  (+o1, f1) = r4
  exit_gave({CN}, k, w2, ys, {CFN}, hs, s1, fv, gy, o1, f1, linked(Pl.p_outs(S.h_p(e)), ys, from, i, item, 1n+k, r, h, gy, o1))

def exit_land({CO}, +k: Nat, +w2: B.Work, +ws: +List<B.Way>, +y: B.Way, {CF("1n+k")}, +dr: M.Yes(Pl.all_ways(ws, {MT}, S.h_parts(e), i)), nr: Mo.Near(y, ws),
  sl: T.Le(Sl.sold_of(w), Sl.sold_of(w2)) & Mo.Landing(S.h_parts(e), t, item, {BY%"item"}, w, w2)) -> {AFT%OUTk("k","w2")}:
  (+hs, l) = sl
  exit_fired({CN}, k, w2, {CFN}, hs, Go.goes_is(e, Some{{i}}, xs, i, {TK}, item, {ROW}, n0, top, 0n, 0n, w, t, {BY%"item"}, w2, so, gx, {{==}}, st, ou, fu, Bk.beyond_real(S.h_parts(e), i, item, y),
    (%Equal.sym(+List<Mo.Door>, {BY%"item"}, Pl.beyond(S.h_parts(e), i, item, y), Bk.same_beyond(S.h_parts(e), i, item, y)) : M.Yes(Pl.every({MT}, _))
      Bk.near_all(ws, y, {MT}, S.h_parts(e), i, dr, nr)), l))

def exit_sent({CO}, n: Nat, +k: Nat, +w2: B.Work, +ws: +List<B.Way>, +y: B.Way, {CF("n")}, +dr: M.Yes(Pl.all_ways(ws, {MT}, S.h_parts(e), i)), +en: {{n == 1n+k : Nat}}, nr: Mo.Near(y, ws),
  l: Mo.Landing(S.h_parts(e), t, item, {BY%"item"}, w, w2)) -> {AFT%OUTk("k","w2")}:
  match n:
    case 0n:
      Empty.absurd({AFT%OUTk("k","w2")}, A.true_false(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), 0n, 1n+k, en)))
    case 1n++k0:
      %Ho.pred_eq(k0, k, en) : {AFT%OUTk("_","w2")}
      exit_land({CN}, k0, w2, ws, y, {CFN}, dr, nr, Sd.pass_sold(Sl.sold_of(w), S.h_parts(e), t, item, {BY%"item"}, w, w2, A.le_refl(Sl.sold_of(w)), l))

def exit_stays({CO}, +n: Nat, +ws: +List<B.Way>, {CF("n")}, +rb: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), no: {{n == 0n : Nat}} | Mo.Nobody(ws, S.h_parts(e), B.cells_of(w), B.plain(i), item), li: {LKD("xs","n")}) -> {AFT%OUTk("n","w")}:
  (+fr, p1) = li
  (+n3, p2) = p1
  (+odd, p3) = p2
  (+had, p4) = p3
  (+gl, +lg) = p4
  exit_none({CN}, n, ws, Nat.is_lt(n, 10n), Nat.is_lt(n3, 10n), {LLN}, {{==}}, {{==}}, {CFN}, gl, lg, Ho.two_places(Nat.is_eq(from, i), xs, from, i, {LK}, {TX}, {{==}}, gl, gx, {{==}}, {{==}}), rb, no)

# ---- Its update ----
'''
CO2=CO.replace(", +tu: Nat","").replace(", +hd: Bool","")
CN2=CN.replace("tk, tu, count, hd","tk, u, count, False{}")
O2=lambda k,w:OUTk(k,w).replace("tu, count, hd","u, count, False{}")
o+=f'''
def exit_moved({CO2}, +n: Nat, +ws: +List<B.Way>, mv: B.Moved, {CF("n")}, +rb: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), +dr: M.Yes(Pl.all_ways(ws, {MT}, S.h_parts(e), i)),
  h1: En.Handed(Sp.ore(item), n, tk, count, ws, S.h_parts(e), t, i, w, mv)) -> {AFT%"B.settle(i, mv)"}:
  match mv:
    case B.Moved{{+c, +w2}}:
      match h1:
        case Inl{{a}}:
          (+u, a1) = a
          (ec, a2) = a1
          (ev, no) = a2
          exit_stay2({CN.replace(", tu, count, hd",", u, count")}, n, ws, c, w2, {CFN}, rb, ec, ev, no)
        case Inr{{a}}:
          (+u, a1) = a
          (+k, a2) = a1
          (+y, a3) = a2
          (en, a4) = a3
          (ec, a5) = a4
          (nr, l) = a5
          exit_go2({CN.replace(", tu, count, hd",", u, count")}, n, ws, k, y, c, w2, {CFN}, dr, en, ec, nr, l)

def exit_same(item: M.Item, +so: M.Yes(Co.solid(item)), +n: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool, +pw: Bool, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) ->
    {{B.update(Some{{B.Span{{True{{}}, pw, None{{}}, En.open3(), near}}}}, En.stock(Sp.ore(item), n, tk, tu, count, hd), parts, t, i, w) == En.hands(Sp.ore(item), n, tk, tu, count, parts, t, i, near, w) : B.Moved}}:
  match item:
    case M.Coal{{}}:
      {{==}}
    case M.Sand{{}}:
      {{==}}
    case M.Silicon{{}}:
      Empty.absurd({{B.update(Some{{B.Span{{True{{}}, pw, None{{}}, En.open3(), near}}}}, En.stock(Sp.ore(M.Silicon{{}}), n, tk, tu, count, hd), parts, t, i, w) == En.hands(Sp.ore(M.Silicon{{}}), n, tk, tu, count, parts, t, i, near, w) : B.Moved}}, M.clash(so))

law exit_is:
  for +e: S.Hall
  for +t: B.Tick
  for +z: Pu.Sizes
  for +v: Sc.Eve
  for +top: Nat
  for +n0: Nat
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +i: Nat
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +item: M.Item
  for +n: Nat
  for +r: Nat
  for +h: Nat
  for +from: Nat
  for +fi: Sc.Firm(e, t, z)
  for +get: {GET("xs","i",TX)}
  for si: Sc.SiteTail(e, i, Sp.near_of(p), item)
  for +fit: Sp.Fit({R}, p, {TX}, c, c0)
  for +st: Pu.Stand(e, Some{{i}}, xs, w)
  for +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n0, top, w)
  for +lv: Sc.Level(e, B.warm_of(t), v, xs, w)
  {AFT%"B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))"}

def exit_is(e, t, z, v, top, n0, xs, w, i, p, c, c0, item, n, r, h, from, fi, get, si, fit, st, ou, fu, lv):
  (a, b) = si
  (+so, +lk) = a
  (b1, b2) = b
  (+bl, +hd) = b1
  (+dr, +rb) = b2
  +mv = {{En.hands(Sp.ore(item), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), S.h_parts(e), t, i, Sp.near_of(p), w) : B.Moved}}
  +eq = {{(%exit_same(item, so, n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), Sp.had_of(c), Sp.power_of(p), Sp.near_of(p), S.h_parts(e), t, i, w) : {{B.update(Some{{p}}, c, S.h_parts(e), t, i, w) == _ : B.Moved}}
    Ho.part_cell(p, c, Sp.exit_part(p), Sp.stock_cell(item, n, Sp.count_of(c), Sp.had_of(c), c), S.h_parts(e), t, i, w, Ph.tail_part({R}, p, c, c0, True{{}}, item, n, r, h, from, fit), Ph.tail_cell({R}, p, c, c0, True{{}}, item, n, r, h, from, fit))) : {{B.update(Some{{p}}, c, S.h_parts(e), t, i, w) == mv : B.Moved}}}}
  %Equal.sym(B.Moved, B.update(Some{{p}}, c, S.h_parts(e), t, i, w), mv, eq) : {AFT%"B.settle(i, _)"}
  exit_moved(e, t, z, v, top, n0, xs, w, i, item, r, h, from, Sp.take_of(c), Sp.count_of(c), n, Sp.near_of(p), mv, fi, so, bl, lk, get, Ph.tail_ten({R}, p, c, c0, True{{}}, item, n, r, h, from, fit), Ph.tail_deep({R}, p, c, c0, True{{}}, item, n, r, h, from, fit), st, ou, fu, lv, rb, dr,
    En.hands_is(Sp.ore(item), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), S.h_parts(e), t, i, Sp.near_of(p), w, S.b_valves(e, xs, B.cells_of(w), Pu.before(Some{{i}}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{{i}}, xs, w, st)), hd))
'''
CO3=CO.replace("+tu: Nat","+u: Nat").replace(", +hd: Bool","")
o=o.replace("def exit_moved(",f'''def exit_stay2({CO3}, +n: Nat, +ws: +List<B.Way>, +c: B.Cell, +w2: B.Work, {CF("n")}, +rb: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)),
  +ec: {{c == {stk("n").replace("tu, count, hd","u, count, False{}")} : B.Cell}}, +ev: {{w2 == w : B.Work}}, no: {{n == 0n : Nat}} | Mo.Nobody(ws, S.h_parts(e), B.cells_of(w), B.plain(i), En.item(Sp.ore(item)))) -> {AFT%"B.settle(i, B.Moved{c, w2})"}:
  %Equal.sym(B.Work, w2, w, ev) : {AFT%"B.settle(i, B.Moved{c, _})"}
  %Equal.sym(B.Cell, c, {stk("n").replace("tu, count, hd","u, count, False{}")}, ec) : {AFT%"B.settle(i, B.Moved{_, w})"}
  exit_stays({CN2}, n, ws, {CFN}, rb,
    (%Ho.ore_item(item, so) : {{n == 0n : Nat}} | Mo.Nobody(ws, S.h_parts(e), B.cells_of(w), B.plain(i), _)
      no), linked(Pl.p_outs(S.h_p(e)), xs, from, i, item, n, r, h, gx, ou))

def exit_go2({CO3}, +n: Nat, +ws: +List<B.Way>, +k: Nat, +y: B.Way, +c: B.Cell, +w2: B.Work, {CF("n")}, +dr: M.Yes(Pl.all_ways(ws, {MT}, S.h_parts(e), i)), +en: {{n == 1n+k : Nat}},
  +ec: {{c == {stk("k").replace("tu, count, hd","u, count, False{}")} : B.Cell}}, nr: Mo.Near(y, ws), l: Mo.Landing(S.h_parts(e), t, En.item(Sp.ore(item)), {BY%"En.item(Sp.ore(item))"}, w, w2)) -> {AFT%"B.settle(i, B.Moved{c, w2})"}:
  %Equal.sym(B.Cell, c, {stk("k").replace("tu, count, hd","u, count, False{}")}, ec) : {AFT%"B.settle(i, B.Moved{_, w2})"}
  exit_sent({CN2}, n, k, w2, ws, y, {CFN}, dr, en, nr,
    (%Ho.ore_item(item, so) : Mo.Landing(S.h_parts(e), t, _, {BY%"_"}, w, w2)
      l))

def exit_moved(''',1)
open(f,'w').write(o)
s=open(f).read()
hd_="def exit_is(e, t, z, v, top, n0, xs, w, i, p, c, c0, item, n, r, h, from, fi, get, si, fit, st, ou, fu, lv):\n"
j=s.index("law exit_is:"); k=s.index(hd_); b=s.index("  +mv = ",k)
law=s[j:k]; body=s[b:]
law2=law.replace("law exit_is:","law exit_with:").replace("  for si: Sc.SiteTail(e, i, Sp.near_of(p), item)\n",f"""  for +so: M.Yes(Co.solid(item))
  for +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item))
  for +bl: M.Yes(Pl.by_link(S.h_p(e), item))
  for +hd: M.Yes(Bool.not(Lu.has_dir(Sp.near_of(p), Game.South{{}})))
  for +dr: M.Yes(Pl.all_ways(Sp.near_of(p), {MT}, S.h_parts(e), i))
  for +rb: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, Sp.near_of(p), S.h_parts(e), i, item))
""")
s=s[:j]+law2+hd_.replace("exit_is","exit_with").replace("si,","so, lk, bl, hd, dr, rb,")+body+"\n"+law+hd_+"""  (a, b) = si
  (so, lk) = a
  (b1, b2) = b
  (bl, hd) = b1
  (dr, rb) = b2
  exit_with(e, t, z, v, top, n0, xs, w, i, p, c, c0, item, n, r, h, from, fi, get, so, lk, bl, hd, dr, rb, fit, st, ou, fu, lv)
"""
if "Links.bend as Lu" not in s: 
    import re
    lu=[l for l in open('/home/user/mindustry-wiki/model/AutoScene.bend').read().split("\n") if l.endswith("as Lu")][0]
    s=s.replace("import ./Machine.bend as M\n",lu+"\nimport ./Machine.bend as M\n",1)
open(f,'w').write(s)
