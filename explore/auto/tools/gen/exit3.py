exec(open('/tmp/gen/exit2.py').read())
R="S.h_r(e)"
qm="Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))"
TX="Sp.Tail{True{}, item, n, r, h, from}"
TY="Sp.Tail{False{}, item, k, r2, h2, from}"
TY1="Sp.Tail{False{}, item, k, r, h, from}"
TY3="Sp.Tail{False{}, item, n, 3n, h2, from}"
LK="Sp.Link{fr, item, n3, odd, had, i}"
ZS=SET("ys","i",TY)
STK="En.stock(Sp.ore(item), k, tk, tu, count, hd)"
OUT=lambda w:"B.settle(i, B.Moved{%s, %s})"%(STK,w)
LG=lambda k,e,r:"T.Le(Sp.lag_of(Nat.is_lt(n3, 10n), Sp.lag(fr, had, odd, Sp.is_full(%s), %s)), %s)"%(k,e,r)
FND="{List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}"
o+=f'''
# ---- The end of the update ----

def tail_awake(+r0: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +r: Nat, +h: Nat, +from: Nat, +fit: Sp.Fit(r0, p, Sp.Tail{{fresh, item, n, r, h, from}}, c, c0)) -> {{B.cell_asleep(c) == False{{}} : Bool}}:
  %Equal.sym(B.Cell, c, Sp.stock_cell(item, n, Sp.count_of(c), Sp.had_of(c), c), Ph.tail_cell(r0, p, c, c0, fresh, item, n, r, h, from, fit)) : {{B.cell_asleep(_) == False{{}} : Bool}}
  Ph.stock_wakes(Sp.ore(item), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), Sp.had_of(c))

# What the link at the other end asks.
def meets(+ys: +List<Sp.Spot>, +from: Nat, +i: Nat, +item: M.Item, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +k: Nat, +r2: Nat, +gl: {GET("ys","from",LK)}, +lg: {LG("k","False{}","r2")}) -> Tz.Meets(List.get(&2, Sp.Spot, ys, from), False{{}}, k, r2):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, ys, from), Some{{{LK}}}, gl) : Tz.Meets(_, False{{}}, k, r2)
  lg

def pulls(+zs: +List<Sp.Spot>, +from: Nat, +i: Nat, +item: M.Item, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +gl: {GET("zs","from",LK)}) -> Sp.Pulls(i, item, List.get(&2, Sp.Spot, zs, from)):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, zs, from), Some{{{LK}}}, gl) : Sp.Pulls(i, item, _)
  ({{==}}, {{==}})

def exit_after(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n0: Nat, +ys: +List<Sp.Spot>, +w2: B.Work, +i: Nat, +item: M.Item, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +out: B.Work,
  +gx: {GET("ys","i",TX)}, +gl: {GET("ys","from",LK)}, +ne: M.No(Nat.is_eq(from, i)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, 0n, 0n), +lg: {LG("k","False{}","r2")},
  +cl: Ph.Closed(e, ys, i, {TY}, n0, top, w2, out), +lv: Sc.Level(e, warm, v, {ZS}, out)) -> Sc.After(e, warm, v, n0, top, out):
  ({ZS}, (Ph.closed_stand(e, ys, i, {TY}, n0, top, w2, out, cl),
    (Ph.outlets_phase(Pl.p_outs(S.h_p(e)), ys, 0n, 0n, i, {TX}, {TY}, gx, {{==}}, {{==}}, ({{==}}, ({{==}}, meets(ys, from, i, item, fr, n3, odd, had, k, r2, gl, lg))),
      pulls({ZS}, from, i, item, fr, n3, odd, had, Ho.far_gone(ys, i, from, {TY}, {LK}, Ho.turn_ne(from, i, ne), gl)), ou),
    (Ph.closed_fuel(e, ys, i, {TY}, n0, top, w2, out, cl), lv))))

def exit_closed_in(+e: S.Hall, +top: Nat, +n0: Nat, +ys: +List<Sp.Spot>, +w2: B.Work, +i: Nat, +item: M.Item, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool,
  +gx: {GET("ys","i",TX)}, +kn: T.Le(k, 10n), +hh: T.Le(h2, h), +dp: T.Le(Nat.add(h2, Nat.mul(r2, Sp.r_owed({R}))), Nat.mul(5n, {qm})), +st: Pu.Stand(e, Some{{i}}, ys, w2), +fu: Pu.Fuel(n0, top, w2),
  +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {FND}, +g2: {{List.get(&2, B.Cell, B.cells_of(w2), i) == Some{{c}} : Maybe<&2, B.Cell>}}, +g3: {{List.get(&2, B.Cell, S.h_olds(e), i) == Some{{c0}} : Maybe<&2, B.Cell>}},
  +fit: Sp.Fit({R}, p, {TX}, c, c0), +q: Sp.Queue(i, {TX}, c, Pu.before(Some{{i}}, Se.todo_of(w2)), Se.done_of(w2))) -> Ph.Closed(e, ys, i, {TY}, n0, top, w2, {OUT("w2")}):
  +ep = {{Ph.tail_part({R}, p, c, c0, True{{}}, item, n, r, h, from, fit) : {{p == Sp.exit_part(p) : B.Part}}}}
  +lw = {{Ph.tail_low({R}, p, c, c0, True{{}}, item, n, r, h, from, fit) : M.Both(M.No(Sp.is_melt(c0)), Sp.Under(Sp.r_cap({R}), item, h))}}
  Ph.stock_close(e, ys, w2, i, p, c, c0, {TX}, {TY}, item, k, tk, tu, count, hd, n0, top, gx, g1, g2, g3, Ho.exit_plain(p, ep), {{==}}, {{==}}, {{==}}, {{==}}, tail_awake({R}, p, c, c0, True{{}}, item, n, r, h, from, fit),
    ((M.fst(M.No(Sp.is_melt(c0)), Sp.Under(Sp.r_cap({R}), item, h), lw), Sp.under_low(Sp.r_cap({R}), item, h, h2, hh, M.snd(M.No(Sp.is_melt(c0)), Sp.Under(Sp.r_cap({R}), item, h), lw))),
      ((ep, Ph.own_cell(item, k, tk, tu, count, hd)), (kn, dp))), q, st, fu)

def exit_closed(+e: S.Hall, +top: Nat, +n0: Nat, +ys: +List<Sp.Spot>, +w2: B.Work, +i: Nat, +item: M.Item, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool,
  +gx: {GET("ys","i",TX)}, +kn: T.Le(k, 10n), +hh: T.Le(h2, h), +dp: T.Le(Nat.add(h2, Nat.mul(r2, Sp.r_owed({R}))), Nat.mul(5n, {qm})), +st: Pu.Stand(e, Some{{i}}, ys, w2), +fu: Pu.Fuel(n0, top, w2),
  fo: Sp.Found({R}, Pu.before(Some{{i}}, Se.todo_of(w2)), Se.done_of(w2), i, i, {TX}, S.h_parts(e), B.cells_of(w2), S.h_olds(e))) -> Ph.Closed(e, ys, i, {TY}, n0, top, w2, {OUT("w2")}):
  (p, r1) = fo
  (c, r3) = r1
  (c0, r4) = r3
  (gs, r5) = r4
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r5
  exit_closed_in(e, top, n0, ys, w2, i, item, n, k, r, r2, h, h2, from, tk, tu, count, hd, gx, kn, hh, dp, st, fu, p, c, c0, g1, g2, g3, fit, q)

# The line may go down only when it is stuck.
def exit_level(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +w: B.Work, +out: B.Work, +item: M.Item, +h: Nat, +h2: Nat, +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +hh: T.Le(h2, h),
  +fv: {{Co.more_here(h, Co.five(zs, item, Sp.r_m({R}))) == Co.more_here(h2, Co.five(xs, item, Sp.r_m({R}))) : Co.Five}}, +ei: St.OneOf({{h2 == h : Nat}}, T.Le(Nat.add(Nat.mul(Sp.r_m({R}), Pl.brim(Pl.p_k(S.h_p(e)), item, True{{}})), Nat.mul(Sp.r_m({R}), Ta.sum(zs, Ta.Yet{{}}))), Ta.sum(zs, Ta.InLine{{item, Sp.r_m({R})}}))),
  +hs: T.Le(Sl.sold_of(w), Sl.sold_of(out)), +lv: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, zs, out):
  Le.level_five(item, e, warm, v, xs, zs, w, out, h, h2, so, fv,
    (%Equal.sym(Bool, Pl.by_link(S.h_p(e), item), True{{}}, bl) : Tl.Line(Sp.r_m({R}), Pl.brim(Pl.p_k(S.h_p(e)), item, _), Ta.sum(xs, Ta.InLine{{item, Sp.r_m({R})}}), Ta.sum(zs, Ta.InLine{{item, Sp.r_m({R})}}), Ta.sum(zs, Ta.Yet{{}}))
      Ga.line_same(Sp.r_m({R}), Pl.brim(Pl.p_k(S.h_p(e)), item, True{{}}), h, h2, Ta.sum(xs, Ta.InLine{{item, Sp.r_m({R})}}), Ta.sum(zs, Ta.InLine{{item, Sp.r_m({R})}}), Ta.sum(zs, Ta.Yet{{}}), here_eq(h, h2, Co.five(zs, item, Sp.r_m({R})), Co.five(xs, item, Sp.r_m({R})), fv), hh, ei)), hs, lv)
'''
open(f,'w').write(o)
