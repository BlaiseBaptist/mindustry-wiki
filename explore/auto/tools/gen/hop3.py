exec(open('/tmp/gen/hop2.py').read())
s=open(f).read()
D1="Mo.Door{Some{far}, dir, B.linked(i), %s}"%P
ST2="Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), far, far, %s, S.h_parts(e), B.cells_of(w), S.h_olds(e))"%TS
G1="{Mo.outs(3n, S.h_parts(e), Some{far}, %s, dir, B.linked(i), item) == [%s] : +List<Mo.Door>}"%(P,D1)
SA="+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: M.Item, +tu: Nat, "+TL
SN="e, t, v, top, n, xs, w, i, item, k, odd, had, far, tk, tu, "+TA
SH="+so: M.Yes(Co.solid(item)), +get: %s, +gy: %s, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w)"%(GET("xs","i",xk),GET("xs","far",TS))
SHN="so, get, gy, ou, le, st, fu"
SOUT=lambda q:"B.settle(i, B.Moved{%s, %s})"%(STK("k","False{}"),q)
UP="Ln.links(Nat.is_le(2n, Nat.add(M.ones(%s), M.ones(%s))), Sp.ore(item), %s, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(%s), M.ones(%s)), S.h_parts(e), t, i, far, Sp.aim_of(p), w)"
Hx=lambda k:H(k)
o=f'''
def end_door(+e: S.Hall, +w: B.Work, +i: Nat, +item: M.Item, +far: Nat, {TL}, +dir: Game.Rot, fo: {ST2}) -> M.Both({G1}, M.Yes(Mo.plain({P}))):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (fit, q) = r4
  end_door_in(e, i, item, far, {TA}, dir, p, c, c0, g1, fit)

# ---- It sends ----

def sent_at({SA}, +dir: Game.Rot, +ds: +List<B.Cell>, {SH},
  +go: M.Yes(Mo.takes(ds, item, {D1})), +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds)) -> Sc.After(e, B.warm_of(t), v, n, top, {SOUT("Mo.land(%s, item, t, Mo.recell(w, ds))"%D1)}):
  +wd = {{Mo.recell(w, ds) : B.Work}}
  +w2 = {{Mo.land({D1}, item, t, wd) : B.Work}}
  +ne = {{two_places(Nat.is_eq(i, far), xs, i, far, {xk}, {TS}, {{==}}, get, gy, {{==}}, {{==}}) : M.No(Nat.is_eq(i, far))}}
  +sd = {{Fu.stand_flip(e, Some{{i}}, xs, w, ds, fl, st) : Pu.Stand(e, Some{{i}}, xs, wd)}}
  +mo = {{lands_at(e, Some{{i}}, xs, wd, t, i, item, far, {TA}, n, top, dir, B.linked(i), so, gy, sd, Fu.fuel_flip(n, top, S.h_parts(e), w, ds, fl, fu),
    (%Equal.sym(+List<B.Cell>, B.cells_of(wd), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, item, {D1}))
      go), Fi.found(e, Some{{i}}, xs, wd, far, {TS}, gy, sd)) : Ph.More(e, Some{{i}}, xs, far, {TS2}, k2, n, top, w2)}}
  +s2 = {{Ph.more_stand(e, Some{{i}}, xs, far, {TS2}, k2, n, top, w2, mo) : Pu.Stand(e, Some{{i}}, {XS1}, w2)}}
  +gi = {{far_gone(xs, far, i, {TS2}, {xk}, turn_ne(i, far, ne), get) : {GET(XS1,"i",xk)}}}
  sent_close(e, B.warm_of(t), v, top, n, xs, w, i, item, k, odd, had, far, tk, tu, {TA}, w2, so, get, gy, gi, ne, ou, le,
    A.le_trans(Sl.sold_of(w), Sl.sold_of(wd), Sl.sold_of(w2), A.le_of_eq(Sl.sold_of(w), Sl.sold_of(wd), Equal.sym(Nat, Sl.sold_of(wd), Sl.sold_of(w), Sl.sold_same(w, ds))), Sd.land_sold({D1}, item, t, wd)),
    s2, Ph.more_fuel(e, Some{{i}}, xs, far, {TS2}, k2, n, top, w2, mo), Fi.found(e, Some{{i}}, {XS1}, w2, i, {xk}, gi, s2))

def sent_in({SA}, +dir: Game.Rot, +ds: +List<B.Cell>, +d: Mo.Door, +w2: B.Work, {SH},
  +pl: M.Yes(Mo.plain({P})), +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds), in: Mo.In(d, [{D1}]), +go: M.Yes(Mo.takes(B.cells_of(w), item, d)), +eo: {{w2 == Mo.land(d, item, t, Mo.recell(w, ds)) : B.Work}}) -> Sc.After(e, B.warm_of(t), v, n, top, {SOUT("w2")}):
  match in:
    case Inr{{no}}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, n, top, {SOUT("w2")}), no)
    case Inl{{+ed}}:
      %Equal.sym(B.Work, w2, Mo.land(d, item, t, Mo.recell(w, ds)), eo) : Sc.After(e, B.warm_of(t), v, n, top, {SOUT("_")})
      %ed : Sc.After(e, B.warm_of(t), v, n, top, {SOUT("Mo.land(_, item, t, Mo.recell(w, ds))")})
      sent_at({SN}, dir, ds, {SHN},
        (%Mo.takes_same({D1}, S.h_parts(e), B.cells_of(w), ds, item, fl, ((({{==}}, pl)), Unit{{}})) : M.Yes(_)
          %Equal.sym(Mo.Door, {D1}, d, ed) : M.Yes(Mo.takes(B.cells_of(w), item, _))
          go), fl)

def sent({SA}, +dir: Game.Rot, +w2: B.Work, {SH}, +dr: M.Both({G1}, M.Yes(Mo.plain({P}))),
  l: Mo.Landing(S.h_parts(e), t, item, [{D1}], w, w2)) -> Sc.After(e, B.warm_of(t), v, n, top, {SOUT("w2")}):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (in, l4) = l3
  (go, eo) = l4
  sent_in({SN}, dir, ds, d, w2, {SHN}, M.snd({G1}, M.Yes(Mo.plain({P})), dr), fl, in, go, eo)

# ---- What it does with both signs up ----

def pred_eq(+a: Nat, +b: Nat, +e: {{1n+a == 1n+b : Nat}}) -> {{a == b : Nat}}:
  Equal.cong(Nat, Nat, z => A.pred(z), 1n+a, 1n+b, e)

def GO(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +n: Nat, +top: Nat, +i: Nat, +r: B.Moved) -> Data:
  Sc.After(e, B.warm_of(t), v, n, top, B.settle(i, r))
'''
HD2=HD.replace(", +odd: Bool, +had: Bool","")
HA2=HA.replace("odd, had","True{}, True{}")
HA3=HA.replace("odd, had, ","")
def T2(x): return x.replace("odd, had","True{}, True{}")
o=o.replace("def GO(","def Goes(")
RET="Goes(e, t, v, n, top, i, %s)"
Q=lambda k,q:"B.Moved{%s, %s}"%(STK(k,"False{}"),q)
DD="Ln.door(S.h_parts(e), i, far, Sp.aim_of(p), Sp.ore(item))"
DRT="M.Both(%s, M.Yes(Mo.plain(%s)))"%(G1.replace(" dir,"," Sp.aim_of(p),"),P)
def dooreq(goal_tmpl):  # rewrites item then outs
    return ""
o+=f'''
def door_as(+e: S.Hall, +i: Nat, +item: M.Item, +far: Nat, +dir: Game.Rot, +so: M.Yes(Co.solid(item)), +dr: {G1}) -> {{Ln.door(S.h_parts(e), i, far, dir, Sp.ore(item)) == [{D1}] : +List<Mo.Door>}}:
  %Equal.sym(M.Item, En.item(Sp.ore(item)), item, ore_item(item, so)) : {{Mo.outs(3n, S.h_parts(e), Some{{far}}, {P}, dir, B.linked(i), _) == [{D1}] : +List<Mo.Door>}}
  dr

def now_shut({HD2}, +k: Nat, +tk: M.Item, +tu: Nat, {TL}, +r1: B.Moved, {T2(H("k"))}, +gy: {GET("xs","far",TS)}, +mt: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(True{{}}, True{{}}, True{{}}, Sp.is_full(k2), end)), r),
  +er: {{r1 == {Q("k","w")} : B.Moved}}, no: {{k == 0n : Nat}} | {{Mo.any({DD}, B.cells_of(w), En.item(Sp.ore(item))) == False{{}} : Bool}}) -> {RET%"r1"}:
  match no:
    case Inl{{+z}}:
      %Equal.sym(B.Moved, r1, {Q("k","w")}, er) : {RET%"_"}
      shut({HA2}, k, False{{}}, tk, tu, {TA}, {HN}, gy, lag_open(Nat.is_lt(k, 10n), Sp.lag(False{{}}, True{{}}, False{{}}, Sp.is_full(k2), end), r,
        (%Equal.sym(Nat, k, 0n, z) : M.Yes(Nat.is_lt(_, 10n))
          {{==}})))
    case Inr{{+a}}:
      %Equal.sym(B.Moved, r1, {Q("k","w")}, er) : {RET%"_"}
      shut({HA2}, k, False{{}}, tk, tu, {TA}, {HN}, gy, lag_room(Nat.is_lt(k, 10n), Sp.lag(False{{}}, True{{}}, False{{}}, Sp.is_full(k2), end), Sp.lag(True{{}}, True{{}}, True{{}}, Sp.is_full(k2), end), r,
        lag_same(Sp.is_full(k2), end, full_found(e, Some{{i}}, w, i, item, far, {TA}, Sp.aim_of(p), so,
          (%ore_item(item, so) : M.No(Mo.any(Mo.outs(3n, S.h_parts(e), Some{{far}}, {P}, Sp.aim_of(p), B.linked(i), _), B.cells_of(w), _))
            a), Fi.found(e, Some{{i}}, xs, w, far, {TS}, gy, st))), mt))

def now_sent({HD2}, k: Nat, +tk: M.Item, +tu: Nat, {TL}, +r1: B.Moved, +k0: Nat, +w2: B.Work, {T2(H("k"))}, +gy: {GET("xs","far",TS)},
  +en: {{k == 1n+k0 : Nat}}, +er: {{r1 == {Q("k0","w2")} : B.Moved}}, l: Mo.Landing(S.h_parts(e), t, En.item(Sp.ore(item)), {DD}, w, w2)) -> {RET%"r1"}:
  match k:
    case 0n:
      Empty.absurd({RET%"r1"}, A.true_false(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), 0n, 1n+k0, en)))
    case 1n++k:
      +dr = {{end_door(e, w, i, item, far, {TA}, Sp.aim_of(p), Fi.found(e, Some{{i}}, xs, w, far, {TS}, gy, st)) : {DRT}}}
      %Equal.sym(B.Moved, r1, {Q("k0","w2")}, er) : {RET%"_"}
      %pred_eq(k, k0, en) : {RET%Q("_","w2")}
      sent(e, t, v, top, n, xs, w, i, item, k, True{{}}, True{{}}, far, tk, tu, {TA}, Sp.aim_of(p), w2, {SHN}, dr,
        (%door_as(e, i, item, far, Sp.aim_of(p), so, M.fst({G1.replace(" dir,"," Sp.aim_of(p),")}, M.Yes(Mo.plain({P})), dr)) : Mo.Landing(S.h_parts(e), t, item, _, w, w2)
          %ore_item(item, so) : Mo.Landing(S.h_parts(e), t, _, {DD}, w, w2)
          l))

def now_is({HD2}, +k: Nat, +tu: Nat, {TL}, +r1: B.Moved, {T2(H("k"))}, +gy: {GET("xs","far",TS)}, +mt: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(True{{}}, True{{}}, True{{}}, Sp.is_full(k2), end)), r),
  s: Ln.Sends(Sp.ore(item), k, 0n, tu, S.h_parts(e), t, i, far, Sp.aim_of(p), w, r1)) -> {RET%"r1"}:
  (+tk, s1) = s
  match s1:
    case Inl{{a}}:
      (er, no) = a
      now_shut({HA3}, k, tk, tu, {TA}, r1, {HN}, gy, mt, er, no)
    case Inr{{a}}:
      (+k0, a1) = a
      (+w2, a2) = a1
      (en, a3) = a2
      (er, l) = a3
      now_sent({HA3}, k, tk, tu, {TA}, r1, k0, w2, {HN}, gy, en, er, l)
'''
o=o.replace(f"def end_door(",f'''def end_door_in(+e: S.Hall, +i: Nat, +item: M.Item, +far: Nat, {TL}, +dir: Game.Rot, +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {{List.get(&2, B.Part, S.h_parts(e), far) == Some{{p}} : Maybe<&2, B.Part>}}, +fit: Sp.Fit(S.h_r(e), p, {TS}, c, c0)) -> M.Both({G1}, M.Yes(Mo.plain({P}))):
  +ep = {{Ph.tail_part(S.h_r(e), p, c, c0, end, item, k2, r, h, i, fit) : {{p == Sp.exit_part(p) : B.Part}}}}
  (one_door(S.h_parts(e), far, p, dir, B.linked(i), item, g1, ep), (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), far), Some{{p}}, g1) : M.Yes(Mo.plain(_))
    exit_plain(p, ep)))

def end_door(''',1)
CT="Nat.add(M.ones(%s), M.ones(%s))"
def upd(a,b,k="k"): return UP%(a,b,k,a,b)
o+=f"""
# ---- Its update ----

def ore_go(item: M.Item, +so: M.Yes(Co.solid(item)), +k: Nat, +tk: M.Item, +tu: Nat, +cnt: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +far: Nat, +aim: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +w: B.Work) ->
    {{B.update(Some{{B.Span{{True{{}}, True{{}}, Some{{B.Way{{far, aim}}}}, open, near}}}}, En.stock(Sp.ore(item), k, tk, tu, cnt, had), parts, t, i, w) ==
      Ln.links(Nat.is_le(2n, Nat.add(cnt, M.ones(B.warm_of(t) && (True{{}} && had)))), Sp.ore(item), k, tk, tu, Nat.add(cnt, M.ones(B.warm_of(t) && (True{{}} && had))), parts, t, i, far, aim, w) : B.Moved}}:
  match item:
    case M.Coal{{}}:
      {{==}}
    case M.Sand{{}}:
      {{==}}
    case M.Silicon{{}}:
      Empty.absurd({{B.update(Some{{B.Span{{True{{}}, True{{}}, Some{{B.Way{{far, aim}}}}, open, near}}}}, En.stock(Sp.ore(M.Silicon{{}}), k, tk, tu, cnt, had), parts, t, i, w) ==
        Ln.links(Nat.is_le(2n, Nat.add(cnt, M.ones(B.warm_of(t) && (True{{}} && had)))), Sp.ore(M.Silicon{{}}), k, tk, tu, Nat.add(cnt, M.ones(B.warm_of(t) && (True{{}} && had))), parts, t, i, far, aim, w) : B.Moved}}, M.clash(so))

def update_is(+p: B.Part, +c: B.Cell, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +so: M.Yes(Co.solid(item)), +ep: {{p == Sp.span_part(far, p) : B.Part}}, +ec: {{c == Sp.stock_cell(item, k, M.ones(odd), had, c) : B.Cell}},
  +lit: M.Yes(Bool.not(had) || B.warm_of(t))) -> {{B.update(Some{{p}}, c, parts, t, i, w) == {upd("odd","had").replace("S.h_parts(e)","parts")} : B.Moved}}:
  %counts(had, B.warm_of(t), lit) : {{B.update(Some{{p}}, c, parts, t, i, w) == Ln.links(Nat.is_le(2n, Nat.add(M.ones(odd), _)), Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(odd), _), parts, t, i, far, Sp.aim_of(p), w) : B.Moved}}
  %ore_go(item, so, k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, parts, t, i, far, Sp.aim_of(p), Sp.open_of(p), Sp.near_of(p), w) : {{B.update(Some{{p}}, c, parts, t, i, w) == _ : B.Moved}}
  part_cell(p, c, Sp.span_part(far, p), Sp.stock_cell(item, k, M.ones(odd), had, c), parts, t, i, w, ep, ec)

def split(odd: Bool, had: Bool, +n: Nat, +k: Nat) -> Unit:
  Unit{{}}

def wait_go({HD}, +k: Nat, +odd2: Bool, {TL}, {H("k")}, +gy: {GET("xs","far",TS)}, +lg: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(False{{}}, True{{}}, odd2, Sp.is_full(k2), end)), r)) ->
    {RET%"Ln.links(False{}, Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), S.h_parts(e), t, i, far, Sp.aim_of(p), w)"}:
  %Equal.sym(B.Moved, Ln.links(False{{}}, Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), S.h_parts(e), t, i, far, Sp.aim_of(p), w), B.Moved{{En.stock(Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), True{{}}), w}},
      Ln.waits(Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), S.h_parts(e), t, i, far, Sp.aim_of(p), w)) : {RET%"_"}
  shut({HA}, k, odd2, Sp.take_of(c), Sp.scan_of(c), {TA}, {HN}, gy, lg)

"""
def LGt(a,b): return "T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(True{}, %s, %s, Sp.is_full(k2), end)), r)"%(b,a)
o=o.replace("""def split(odd: Bool, had: Bool, +n: Nat, +k: Nat) -> Unit:
  Unit{}

""","").replace("def update_is(","""def part_cell(+p: B.Part, +c: B.Cell, +p2: B.Part, +c2: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +ep: {p == p2 : B.Part}, +ec: {c == c2 : B.Cell}) -> {B.update(Some{p}, c, parts, t, i, w) == B.update(Some{p2}, c2, parts, t, i, w) : B.Moved}:
  %ep : {B.update(Some{p}, c, parts, t, i, w) == B.update(Some{_}, c2, parts, t, i, w) : B.Moved}
  %ec : {B.update(Some{p}, c, parts, t, i, w) == B.update(Some{p}, _, parts, t, i, w) : B.Moved}
  {==}

def update_is(""",1)
HB="+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, odd: Bool, had: Bool, +far: Nat"
o+=f"""def goes_by({HB}, +k: Nat, {TL}, {H("k")}, +gy: {GET("xs","far",TS)}, +mt: {LGt("odd","had")}) -> {RET%upd("odd","had")}:
  match odd had:
"""
for a in ("True{}","False{}"):
    for b in ("True{}","False{}"):
        ha=HA.replace("odd, had","%s, %s"%(a,b))
        if a==b=="True{}":
            o+=f"""    case {a} {b}:
      now_is({HA3}, k, Sp.scan_of(c), {TA}, {upd(a,b)}, {HN}, gy, mt,
        Ln.sends_is(Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), 2n, S.h_parts(e), t, i, far, Sp.aim_of(p), w, S.b_valves(e, xs, B.cells_of(w), Pu.before(Some{{i}}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{{i}}, xs, w, st))))
"""
        else:
            o2="False{}" if a==b else "True{}"
            o+=f"""    case {a} {b}:
      wait_go({ha}, k, {o2}, {TA}, {HN}, gy, lag_room(Nat.is_lt(k, 10n), Sp.lag(False{{}}, True{{}}, {o2}, Sp.is_full(k2), end), Sp.lag(True{{}}, {b}, {a}, Sp.is_full(k2), end), r, lag_wait({a}, {b}, Sp.is_full(k2), end, {{==}}), mt))
"""
DR="Ended(i, True{}, item, k, odd, had, List.get(&2, Sp.Spot, xs, far))"
o+=f"""
# A linked phase conveyor is updated.
law hop_is:
"""
import re as _r
def fors(sig):
    out=[];d=0;cur="" 
    for ch in sig.replace("\n"," "):
        if ch in "([{<": d+=1
        if ch in ")]}}>" and not cur.endswith("-"): d-=1
        if ch=="," and d==0: out.append(cur.strip());cur=""
        else: cur+=ch
    out.append(cur.strip())
    return "".join("  for %s\n"%q for q in out)
o+=fors(HD+", +k: Nat, "+H("k"))+f"""  for +lit: Sc.Lit(B.warm_of(t), S.h_olds(e))
  {RET%"B.update(Some{p}, c, S.h_parts(e), t, i, w)"}

def hop_end({HD}, +k: Nat, {H("k")}, en: {DR}) -> {RET%upd("odd","had")}:
  (+end, r1) = en
  (+k2, r2) = r1
  (+r, r3) = r2
  (+h, r4) = r3
  (gy, mt) = r4
  goes_by({HA}, k, {TA}, {HN}, gy, mt)

def hop_is({HA}, k, {HN}, lit):
  %Equal.sym(B.Moved, B.update(Some{{p}}, c, S.h_parts(e), t, i, w), {upd("odd","had")}, update_is(p, c, item, k, odd, had, far, S.h_parts(e), t, i, w, so, Ph.link_part{FA("k")}, Ph.link_cell{FA("k")},
      lit_had(had, B.warm_of(t), S.h_olds(e), i, c0, g0, Ph.link_kept{FA("k")}, lit))) : {RET%"_"}
  hop_end({HA}, k, {HN}, ended(List.get(&2, Sp.Spot, xs, far), i, True{{}}, item, k, odd, had, Tz.tie_at(xs, i, {x}, get, M.snd(Ta.Owes(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), Sp.Ties(xs, xs, 0n), ou))))
"""
open(f,'w').write(s+o)
