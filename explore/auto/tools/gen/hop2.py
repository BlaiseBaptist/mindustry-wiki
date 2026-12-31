exec(open('/tmp/gen/hop1.py').read())
s=open(f).read()
P="B.part_at(S.h_parts(e), Some{far})"
DOOR="Mo.Door{Some{far}, dir, f, %s}"%P
TS2="Sp.Tail{end, item, 1n+k2, r, h, i}"
new1=Y%("k","False{}")
xk=X%"1n+k"
WD="Mo.recell(w, ds)"
LW="Mo.land(%s, item, t, %s)"%(DOOR,WD)
o=f'''
# ---- The end's door ----

def one_door(+parts: +List<B.Part>, +far: Nat, +pf: B.Part, +dir: Game.Rot, +f: B.From, +item: M.Item, +gp: {{List.get(&2, B.Part, parts, far) == Some{{pf}} : Maybe<&2, B.Part>}}, +ep: {{pf == Sp.exit_part(pf) : B.Part}}) ->
    {{Mo.outs(3n, parts, Some{{far}}, B.part_at(parts, Some{{far}}), dir, f, item) == [Mo.Door{{Some{{far}}, dir, f, B.part_at(parts, Some{{far}})}}] : +List<Mo.Door>}}:
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, far), Some{{pf}}, gp) : {{Mo.outs(3n, parts, Some{{far}}, _, dir, f, item) == [Mo.Door{{Some{{far}}, dir, f, _}}] : +List<Mo.Door>}}
  %Equal.sym(B.Part, pf, Sp.exit_part(pf), ep) : {{Mo.outs(3n, parts, Some{{far}}, Some{{_}}, dir, f, item) == [Mo.Door{{Some{{far}}, dir, f, Some{{_}}}}] : +List<Mo.Door>}}
  {{==}}

def exit_plain(+pf: B.Part, +ep: {{pf == Sp.exit_part(pf) : B.Part}}) -> M.Yes(Mo.plain(Some{{pf}})):
  Ph.plain_as(pf, None{{}}, Sp.power_of(pf), En.open3(), Sp.near_of(pf), ep)

# The end refuses what comes over the link only when it is full.
def full_end(+r0: Sp.Rule, +pf: B.Part, +cf: B.Cell, +c0: B.Cell, +end: Bool, +item: M.Item, +k2: Nat, +r: Nat, +h: Nat, +i: Nat, +dir: Game.Rot, +so: M.Yes(Co.solid(item)),
  +fit: Sp.Fit(r0, pf, {TS}, cf, c0), +no: M.No(Mo.taker(Some{{pf}}, Some{{cf}}, dir, B.linked(i), item))) -> M.Yes(Sp.is_full(k2)):
  +a = {{(%Ph.door_asks(item, None{{}}, Sp.power_of(pf), En.open3(), Sp.near_of(pf), k2, Sp.take_of(cf), Sp.scan_of(cf), Sp.count_of(cf), Sp.had_of(cf), dir, B.linked(i), so) : M.No(_)
    %Ph.tail_cell(r0, pf, cf, c0, end, item, k2, r, h, i, fit) : M.No(Mo.taker(Some{{Sp.exit_part(pf)}}, Some{{_}}, dir, B.linked(i), item))
    %Ph.tail_part(r0, pf, cf, c0, end, item, k2, r, h, i, fit) : M.No(Mo.taker(Some{{_}}, Some{{cf}}, dir, B.linked(i), item))
    no) : M.No(Nat.is_lt(k2, 10n) && True{{}})}}
  %Equal.sym(Bool, Nat.is_lt(k2, 10n), False{{}}, Se.no_both(Nat.is_lt(k2, 10n), a)) : M.Yes(Bool.not(_))
  {{==}}

def full_found(+e: S.Hall, +v: Maybe<&2, Nat>, +w: B.Work, +i: Nat, +item: M.Item, +far: Nat, {TL}, +dir: Game.Rot, +so: M.Yes(Co.solid(item)),
  +no: M.No(Mo.any(Mo.outs(3n, S.h_parts(e), Some{{far}}, {P}, dir, B.linked(i), item), B.cells_of(w), item)),
  fo: Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), far, far, {TS}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> M.Yes(Sp.is_full(k2)):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, g3) = g23
  (+fit, q) = r4
  full_end(S.h_r(e), p, c, c0, end, item, k2, r, h, i, dir, so, fit,
    (%g2 : M.No(Mo.taker(Some{{p}}, _, dir, B.linked(i), item))
     %g1 : M.No(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), far), dir, B.linked(i), item))
     St.or_no_left(Mo.takes(B.cells_of(w), item, Mo.Door{{Some{{far}}, dir, B.linked(i), {P}}}), False{{}},
       (%one_door(S.h_parts(e), far, p, dir, B.linked(i), item, g1, Ph.tail_part(S.h_r(e), p, c, c0, end, item, k2, r, h, i, fit)) : M.No(Mo.any(_, B.cells_of(w), item))
         no))))

# ---- An item gets there ----

def lands_at(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +t: B.Tick, +i: Nat, +item: M.Item, +far: Nat, {TL}, +n: Nat, +top: Nat, +dir: Game.Rot, +f: B.From, +so: M.Yes(Co.solid(item)),
  +gy: {GET("xs","far",TS)}, +st: Pu.Stand(e, v, xs, w), +fu: Pu.Fuel(n, top, w), +go: M.Yes(Mo.takes(B.cells_of(w), item, {DOOR})),
  fo: Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), far, far, {TS}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Ph.More(e, v, xs, far, {TS2}, k2, n, top, Mo.land({DOOR}, item, t, w)):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, +g3) = g23
  (+fit, +q) = r4
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), far), Some{{p}}, g1) : Ph.More(e, v, xs, far, {TS2}, k2, n, top, Mo.land(Mo.Door{{Some{{far}}, dir, f, _}}, item, t, w))
  Ph.tail_more(e, v, xs, w, far, p, c, c0, end, item, k2, r, h, i, dir, f, t, n, top, so, gy, g1, g2, g3, fit, q,
    (%g2 : M.Yes(Mo.taker(Some{{p}}, _, dir, f, item))
     %g1 : M.Yes(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), far), dir, f, item))
     go), st, fu)

# The link had 1 + k, its end k2: now k and 1 + k2.
def sum_moved(+m: Nat, +item: M.Item, +it: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, {TL}, +i: Nat) ->
    {{Nat.add(Ta.val(Ta.InLine{{it, m}}, {TS}), Ta.val(Ta.InLine{{it, m}}, {xk})) == Nat.add(Ta.val(Ta.InLine{{it, m}}, {TS2}), Ta.val(Ta.InLine{{it, m}}, {new1})) : Nat}}:
  moved_when(M.same_item(item, it), Nat.mul(m, Sp.worth(item)), k, k2, h)
'''
s=s[:s.index("# ---- The end's door ----")-1] if "# ---- The end's door ----" in s else s
open(f,'w').write(s)
XS1=SET("xs","far",TS2)
L1=SET("xs","i",new1)
ZS=SET(XS1,"i",new1)
SETTLE="B.settle(i, B.Moved{%s, w2})"%STK("k","False{}")
W=lambda q: "sum_moved(Sp.r_m(S.h_r(e)), item, %s, k, odd, had, far, %s, i)"%(q,TA)
def tw(q):
    pr = W("M.Coal{}") if "Coal" in q else W("M.Sand{}") if "Sand" in q else "{==}"
    return "Ph.sum_two(xs, far, i, %s, %s, %s, %s, %s, gy, gi, %s)"%(q,TS,TS2,xk,new1,pr)
o=o.replace("St.or_no_left(","Pl.or_no_l(").replace("# The link had 1 + k",'''def moved_when(b: Bool, +u: Nat, +k: Nat, +k2: Nat, +h: Nat) -> {Nat.add(Ta.when(b, Nat.add(Nat.mul(u, k2), h)), Ta.when(b, Nat.mul(u, 1n+k))) == Nat.add(Ta.when(b, Nat.add(Nat.mul(u, 1n+k2), h)), Ta.when(b, Nat.mul(u, k))) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Nat, Nat.mul(u, 1n+k), Nat.add(u, Nat.mul(u, k)), A.mul_succ(u, k)) : {Nat.add(Nat.add(Nat.mul(u, k2), h), _) == Nat.add(Nat.add(Nat.mul(u, 1n+k2), h), Nat.mul(u, k)) : Nat}
      %Equal.sym(Nat, Nat.mul(u, 1n+k2), Nat.add(u, Nat.mul(u, k2)), A.mul_succ(u, k2)) : {Nat.add(Nat.add(Nat.mul(u, k2), h), Nat.add(u, Nat.mul(u, k))) == Nat.add(Nat.add(_, h), Nat.mul(u, k)) : Nat}
      four_moved(u, Nat.mul(u, k), Nat.mul(u, k2), h)

# The link had 1 + k''').replace("def moved_when",'''def four_moved(+u: Nat, +a: Nat, +b: Nat, +h: Nat) -> {Nat.add(Nat.add(b, h), Nat.add(u, a)) == Nat.add(Nat.add(Nat.add(u, b), h), a) : Nat}:
  A.le_antisym(Nat.add(Nat.add(b, h), Nat.add(u, a)), Nat.add(Nat.add(Nat.add(u, b), h), a),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.V{1n}}}, [], [u, a, b, h], Unit{}, {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}}, [], [u, a, b, h], Unit{}, {==}))

def moved_when''')
o+=f'''
def ore_item(item: M.Item, +so: M.Yes(Co.solid(item))) -> {{En.item(Sp.ore(item)) == item : M.Item}}:
  match item:
    case M.Coal{{}}:
      {{==}}
    case M.Sand{{}}:
      {{==}}
    case M.Silicon{{}}:
      Empty.absurd({{En.item(Sp.ore(M.Silicon{{}})) == M.Silicon{{}} : M.Item}}, M.clash(so))

def turn_ne(+i: Nat, +j: Nat, +ne: M.No(Nat.is_eq(i, j))) -> M.No(Nat.is_eq(j, i)):
  %A.is_eq_sym(i, j) : M.No(_)
  ne

# The outlets: first the link, then its end.
def outs_moved(+bs: +List<Nat>, +xs: +List<Sp.Spot>, +i: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, {TL}, +ne: M.No(Nat.is_eq(i, far)), +get: {GET("xs","i",xk)}, +gy: {GET("xs","far",TS)},
  +ten: M.Yes(Nat.is_lt(k, 10n)), +ou: Ta.Outlets(bs, xs, 0n, 0n)) -> Ta.Outlets(bs, {ZS}, 0n, 0n):
  %Equal.sym(+List<Sp.Spot>, {ZS}, {SET(L1,"far",TS2)}, Ph.set_swap(xs, far, i, {TS2}, {new1}, turn_ne(i, far, ne))) : Ta.Outlets(bs, _, 0n, 0n)
  Ph.outlets_phase(bs, {L1}, 0n, 0n, far, {TS}, {TS2}, far_gone(xs, i, far, {new1}, {TS}, ne, gy), {{==}}, {{==}},
    ({{==}}, ({{==}}, (%Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, {L1}, i), Some{{{new1}}}, Ta.get_set(xs, i, {xk}, {new1}, get)) : Tz.Meets(_, end, 1n+k2, r)
      lag_open(Nat.is_lt(k, 10n), Sp.lag(False{{}}, True{{}}, False{{}}, Sp.is_full(1n+k2), end), r, ten)))),
    (%Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, {SET(L1,"far",TS2)}, i), Some{{{new1}}}, far_gone({L1}, far, i, {TS2}, {new1}, turn_ne(i, far, ne), Ta.get_set(xs, i, {xk}, {new1}, get))) : Sp.Pulls(far, item, _)
      ({{==}}, {{==}})),
    Ph.outlets_phase(bs, xs, 0n, 0n, i, {xk}, {new1}, get, {{==}}, {{==}}, ({{==}}, {{==}}),
      draws({L1}, i, item, k, False{{}}, far, {TA}, far_gone(xs, i, far, {new1}, {TS}, ne, gy), lag_open(Nat.is_lt(k, 10n), Sp.lag(False{{}}, True{{}}, False{{}}, Sp.is_full(k2), end), r, ten)), ou))

def sent_after(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, {TL}, +w2: B.Work, +out: B.Work,
  +get: {GET("xs","i",xk)}, +gy: {GET("xs","far",TS)}, +gi: {GET(XS1,"i",xk)}, +ne: M.No(Nat.is_eq(i, far)), +ten: M.Yes(Nat.is_lt(k, 10n)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)),
  +cl: Ph.Closed(e, {XS1}, i, {new1}, n, top, w2, out)) -> Sc.After(e, warm, v, n, top, out):
  ({ZS}, (Ph.closed_stand(e, {XS1}, i, {new1}, n, top, w2, out, cl), (outs_moved(Pl.p_outs(S.h_p(e)), xs, i, item, k, odd, had, far, {TA}, ne, get, gy, ten, ou), (Ph.closed_fuel(e, {XS1}, i, {new1}, n, top, w2, out, cl),
    level_even(e, warm, v, xs, {ZS}, w, out, {sel(tw)},
      A.le_trans(Sl.sold_of(w), Sl.sold_of(w2), Sl.sold_of(out), hs, A.le_of_eq(Sl.sold_of(w2), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w2), Ph.closed_sold(e, {XS1}, i, {new1}, n, top, w2, out, cl)))), le)))))

def sent_close(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: M.Item, +tu: Nat, {TL}, +w2: B.Work,
  +so: M.Yes(Co.solid(item)), +get: {GET("xs","i",xk)}, +gy: {GET("xs","far",TS)}, +gi: {GET(XS1,"i",xk)}, +ne: M.No(Nat.is_eq(i, far)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)),
  +st: Pu.Stand(e, Some{{i}}, {XS1}, w2), +fu: Pu.Fuel(n, top, w2),
  fo: Sp.Found(S.h_r(e), Pu.before(Some{{i}}, Se.todo_of(w2)), Se.done_of(w2), i, i, {xk}, S.h_parts(e), B.cells_of(w2), S.h_olds(e))) -> Sc.After(e, warm, v, n, top, {SETTLE}):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, +g3) = g23
  (+fit, +q) = r4
  +ep = {{Ph.link_part{FA("1n+k")} : {{p == Sp.span_part(far, p) : B.Part}}}}
  +ten = {{Ph.link_ten{FA("1n+k")} : T.Le(1n+k, 10n)}}
  sent_after(e, warm, v, top, n, xs, w, i, item, k, odd, had, far, {TA}, w2, {SETTLE}, get, gy, gi, ne, A.lt_of_succ_le(k, 10n, ten), ou, le, hs,
    Ph.stock_close(e, {XS1}, w2, i, p, c, c0, {xk}, {new1}, item, k, tk, tu, M.ones(False{{}}), True{{}}, n, top, gi, g1, g2, g3,
      Ph.plain_as(p, Some{{B.Way{{far, Sp.aim_of(p)}}}}, True{{}}, Sp.open_of(p), Sp.near_of(p), ep), {{==}}, {{==}}, {{==}}, {{==}}, link_awake{FA("1n+k")},
      new_fit(S.h_r(e), p, c0, item, k, False{{}}, far, tk, tu, Ph.link_low{FA("1n+k")}, ep, A.le_trans(k, 1n+k, 10n, A.le_succ(k), ten)), q, st, fu))
'''
open(f,'w').write(s+o)
import re
s=open(f).read()
def split(s,name,todo,cells,spot,w_):
    j=s.index("def %s("%name); k=s.index("  fo: Sp.Found(",j)
    b=s.index("  (+p, r1) = fo\n",k); 
    endhead=s.index("  (+fit",b); bodystart=s.index("\n",endhead)+1
    m=re.search(r"\n\n(?=def |#|law )",s[bodystart:]); be=bodystart+m.start() if m else len(s)
    sig=s[j+4+len(name)+1:k].rstrip(); 
    foline=s[k:b]; ret=foline[foline.index(")) -> ")+5:].rstrip().rstrip(":")
    names=re.findall(r"\+(\w+): ",sig)
    inner="def %s_in(%s\n  +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {List.get(&2, B.Part, S.h_parts(e), %s) == Some{p} : Maybe<&2, B.Part>}, +g2: {List.get(&2, B.Cell, B.cells_of(%s), %s) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), %s) == Some{c0} : Maybe<&2, B.Cell>}, +fit: Sp.Fit(S.h_r(e), p, %s, c, c0), +q: Sp.Queue(%s, %s, c, %s, Se.done_of(%s))) -> %s:\n"%(name,sig,cells,w_,cells,cells,spot,cells,spot,todo,w_,ret)
    outer=s[j:b]+"  (p, r1) = fo\n  (c, r2) = r1\n  (c0, r3) = r2\n  (gs, r4) = r3\n  (g1, g23) = gs\n  (g2, g3) = g23\n  (fit, q) = r4\n  %s_in(%s, p, c, c0, g1, g2, g3, fit, q)"%(name,", ".join(names))
    return s[:j]+inner+s[bodystart:be]+"\n\n"+outer+s[be:]
s=split(s,"full_found","Pu.before(v, Se.todo_of(w))","far",TS,"w")
s=split(s,"lands_at","Pu.before(v, Se.todo_of(w))","far",TS,"w")
s=split(s,"sent_close","Pu.before(Some{i}, Se.todo_of(w2))","i",xk,"w2")
s=s.replace('''  %A.is_eq_sym(i, j) : M.No(_)
  ne
''','''  %eq_turn(i, j) : M.No(_)
  ne
''').replace("def turn_ne(",'''def eq_turn(i: Nat, j: Nat) -> {Nat.is_eq(i, j) == Nat.is_eq(j, i) : Bool}:
  match i j:
    case 0n 0n:
      {==}
    case 0n 1n+j:
      {==}
    case 1n+i 0n:
      {==}
    case 1n+i 1n+j:
      eq_turn(i, j)

def turn_ne(''',1)
open(f,'w').write(s)
