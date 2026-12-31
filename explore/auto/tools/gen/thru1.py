import re
D='/home/user/mindustry-wiki/model/'
f=D+'AutoThru.bend'
# the plan's words for how an inlet meets the print
P=D+'AutoPlan.bend'; s=open(P).read()
if "type Lip is Data" not in s:
    s=s.replace("# ---- The plan ----\n","""# How the first block of a line is met: a belt, quick or not, or a phase
# conveyor whose end is the block far.
type Lip is Data:
  Onto{quick: Bool}
  Thru{far: Nat}

# The block that holds the line's credit.
def holder(j: Nat, l: Lip) -> Nat:
  match l:
    case Onto{quick}:
      j
    case Thru{far}:
      far

# A phase conveyor that takes items going to dir.
def opens_up(p: Maybe<&2, B.Part>, dir: Game.Rot) -> Bool:
  match p:
    case Some{B.Span{phase, pw, to, open, near}}:
      B.not_ahead(to, dir)
    case o:
      False{}

# ---- The plan ----
""",1)
    s=s.replace("head: Nat, quick: Bool}\n","head: Nat, lip: Lip}\n").replace("case Gate{entry, dir, back, head, quick}:","case Gate{entry, dir, back, head, lip}:")
    s=s.replace("def g_quick(g: Gate) -> Bool:","def g_lip(g: Gate) -> Lip:")
    i=s.index("def g_lip"); s=s[:i]+s[i:].replace("      quick\n","      lip\n",1)
    open(P,'w').write(s)
MS="Maybe<&2, Sp.Spot>"
def GET(xs,j,x): return "{List.get(&2, Sp.Spot, %s, %s) == Some{%s} : %s}"%(xs,j,x,MS)
def SET(xs,j,x): return "List.set(&2, Sp.Spot, %s, %s, %s)"%(xs,j,x)
def L(k): return "Sp.Link{True{}, item, %s, odd, had, far}"%k
def TL(r,h): return "Sp.Tail{True{}, item, n2, %s, %s, j}"%(r,h)
BASE=SET("xs","far",TL("3n","0n"))
def YS(k): return SET(BASE,"j",L("Nat.add(%s, n)"%k))
C="+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +dir: Game.Rot, +back: Nat, +top: Nat"
cC="e, t, xs, j, far, item, n, odd, had, n2, dir, back, top"
PS="S.h_parts(e)"; W3="Nat.mul(3n, top)"
AT="B.part_at(S.h_parts(e), Some{j})"
DR="Mo.Door{Some{j}, dir, B.supply(back), %s}"%AT
OUTS="Mo.outs(3n, S.h_parts(e), Some{j}, %s, dir, B.supply(back), item)"%AT
GIVE="B.give(S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w)"
FA="+so: M.Yes(Co.solid(item)), +gb: %s, +ap: M.Yes(Pl.opens_up(%s, dir))"%(GET(BASE,"j",L("n")),AT)
cFA="so, gb, ap"
OW="Pu.before(None{}, Se.todo_of(w))"
def FO(x): return "Sp.Found(S.h_r(e), %s, Se.done_of(w), j, j, %s, S.h_parts(e), B.cells_of(w), S.h_olds(e))"%(OW,x)
def FD(x): return ("+p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +g2: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>}, "
  "+fit: Sp.Fit(S.h_r(e), p, %s, c, c0), +q: Sp.Queue(j, %s, c, %s, Se.done_of(w))"%(x,x,OW))
OPEN="""  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
"""
Lk=L("k")
WAY="Some{B.Way{far, Sp.aim_of(p)}}"
SPAN="%s, True{}, Sp.open_of(p), Sp.near_of(p)"%WAY
STK="k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had"
LP="r0, p, c, c0, True{}, item, k, odd, had, far, fit"
o=f'''import Base
import ./Arith.bend as A
import ./AutoCount.bend as Co
import ./AutoFire.bend as Fi
import ./AutoFuel.bend as Fu
import ./AutoFeed.bend as Fd
import ./AutoHop.bend as Ho
import ./AutoPhase.bend as Ph
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTally.bend as Ta
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# An inlet that stands before a phase conveyor gives it its items. While it
# does, the end of the conveyor holds no credit; the true one is beside it.

# ---- The one door ----

def span_door(+parts: +List<B.Part>, +j: Nat, +far: Nat, +p: B.Part, +dir: Game.Rot, +f: B.From, +item: M.Item, +gp: {{List.get(&2, B.Part, parts, j) == Some{{p}} : Maybe<&2, B.Part>}}, +ep: {{p == Sp.span_part(far, p) : B.Part}}) ->
    {{Mo.outs(3n, parts, Some{{j}}, B.part_at(parts, Some{{j}}), dir, f, item) == [Mo.Door{{Some{{j}}, dir, f, B.part_at(parts, Some{{j}})}}] : +List<Mo.Door>}}:
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, j), Some{{p}}, gp) : {{Mo.outs(3n, parts, Some{{j}}, _, dir, f, item) == [Mo.Door{{Some{{j}}, dir, f, _}}] : +List<Mo.Door>}}
  %Equal.sym(B.Part, p, Sp.span_part(far, p), ep) : {{Mo.outs(3n, parts, Some{{j}}, Some{{_}}, dir, f, item) == [Mo.Door{{Some{{j}}, dir, f, Some{{_}}}}] : +List<Mo.Door>}}
  {{==}}

def span_plain(+far: Nat, +p: B.Part, +ep: {{p == Sp.span_part(far, p) : B.Part}}) -> M.Yes(Mo.plain(Some{{p}})):
  Ph.plain_as(p, {SPAN}, ep)

def ahead_is(+far: Nat, +p: B.Part, +dir: Game.Rot, +ep: {{p == Sp.span_part(far, p) : B.Part}}, +ap: M.Yes(Pl.opens_up(Some{{p}}, dir))) -> M.Yes(B.not_ahead({WAY}, dir)):
  %ep : M.Yes(Pl.opens_up(Some{{_}}, dir))
  ap

# It says no only when it is full.
def full_link(+r0: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +so: M.Yes(Co.solid(item)), +ap: M.Yes(Pl.opens_up(Some{{p}}, dir)),
  +fit: Sp.Fit(r0, p, {Lk}, c, c0), +no: M.No(Mo.taker(Some{{p}}, Some{{c}}, dir, B.supply(back), item))) -> M.No(Nat.is_lt(k, 10n)):
  Se.no_both(Nat.is_lt(k, 10n), (%Equal.trans(Bool, B.not_ahead({WAY}, dir), True{{}}, True{{}}, ahead_is(far, p, dir, Ph.link_part({LP}), ap), {{==}}) : M.No(Nat.is_lt(k, 10n) && _)
    %Ph.door_asks(item, {SPAN}, {STK}, dir, B.supply(back), so) : M.No(_)
    %Ph.link_cell({LP}) : M.No(Mo.taker(Some{{Sp.span_part(far, p)}}, Some{{_}}, dir, B.supply(back), item))
    %Ph.link_part({LP}) : M.No(Mo.taker(Some{{_}}, Some{{c}}, dir, B.supply(back), item))
    no))

def full_seen_in(+e: S.Hall, +w: B.Work, +j: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +so: M.Yes(Co.solid(item)), +ap: M.Yes(Pl.opens_up({AT}, dir)), +no: M.No(Mo.any({OUTS}, B.cells_of(w), item)),
  {FD(Lk)}) -> M.No(Nat.is_lt(k, 10n)):
  full_link(S.h_r(e), p, c, c0, item, k, odd, had, far, dir, back, so, (%g1 : M.Yes(Pl.opens_up(_, dir))
    ap), fit,
    (%g2 : M.No(Mo.taker(Some{{p}}, _, dir, B.supply(back), item))
     %g1 : M.No(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), j), dir, B.supply(back), item))
     Pl.or_no_l(Mo.takes(B.cells_of(w), item, {DR}), False{{}},
       (%span_door(S.h_parts(e), j, far, p, dir, B.supply(back), item, g1, Ph.link_part({LP.replace("r0","S.h_r(e)")})) : M.No(Mo.any(_, B.cells_of(w), item))
         no))))

def full_seen(+e: S.Hall, +w: B.Work, +j: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +so: M.Yes(Co.solid(item)), +ap: M.Yes(Pl.opens_up({AT}, dir)), +no: M.No(Mo.any({OUTS}, B.cells_of(w), item)),
  fo: {FO(Lk)}) -> M.No(Nat.is_lt(k, 10n)):
{OPEN}  full_seen_in(e, w, j, item, k, odd, had, far, dir, back, so, ap, no, p, c, c0, g1, g2, g3, fit, q)

# The door is one, and it is no gate.
def door_seen_in(+e: S.Hall, +j: Nat, +item: M.Item, +far: Nat, +dir: Game.Rot, +back: Nat, +p: B.Part, +g1: {{List.get(&2, B.Part, S.h_parts(e), j) == Some{{p}} : Maybe<&2, B.Part>}}, +ep: {{p == Sp.span_part(far, p) : B.Part}}) -> M.Both({{{OUTS} == [{DR}] : +List<Mo.Door>}}, M.Yes(Mo.plain({AT}))):
  (span_door(S.h_parts(e), j, far, p, dir, B.supply(back), item, g1, ep), (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), j), Some{{p}}, g1) : M.Yes(Mo.plain(_))
    span_plain(far, p, ep)))

def door_with(+e: S.Hall, +w: B.Work, +j: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, {FD(Lk)}) -> M.Both({{{OUTS} == [{DR}] : +List<Mo.Door>}}, M.Yes(Mo.plain({AT}))):
  door_seen_in(e, j, item, far, dir, back, p, g1, Ph.link_part({LP.replace("r0","S.h_r(e)")}))

def door_seen(+e: S.Hall, +w: B.Work, +j: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, fo: {FO(Lk)}) -> M.Both({{{OUTS} == [{DR}] : +List<Mo.Door>}}, M.Yes(Mo.plain({AT}))):
{OPEN}  door_with(e, w, j, item, k, odd, had, far, dir, back, p, c, c0, g1, g2, g3, fit, q)
'''
SK="+e: S.Hall, +xs: +List<Sp.Spot>, +w: B.Work, +t: B.Tick, +j: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +top: Nat"
cSK="e, xs, w, t, j, item, k, odd, had, far, dir, back, top"
LAND="Mo.land(%s, item, t, w)"%DR
Lk1=L("1n+k")
MORE=f"Ph.More(e, None{{}}, xs, j, {Lk1}, k, {W3}, top, {LAND})"
DONE=f"{{Se.done_of({LAND}) == Se.done_of(w) : +List<Nat>}}"
TK=f"M.Yes(Mo.takes(B.cells_of(w), item, {DR}))"
STKe="Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had"
o+=f'''
# ---- An item gets in ----

def done_link(+p: B.Part, +c: B.Cell, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +dir: Game.Rot, +back: Nat, +t: B.Tick, +w: B.Work, +j: Nat, +so: M.Yes(Co.solid(item)), +ep: {{p == Sp.span_part(far, p) : B.Part}}, +ec: {{c == Sp.stock_cell(item, k, M.ones(odd), had, c) : B.Cell}}, +g2: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}}, +go: M.Yes(Mo.taker(Some{{p}}, Some{{c}}, dir, B.supply(back), item))) ->
    {{Se.done_of(Mo.land(Mo.Door{{Some{{j}}, dir, B.supply(back), Some{{p}}}}, item, t, w)) == Se.done_of(w) : +List<Nat>}}:
  %Equal.sym(B.Part, p, Sp.span_part(far, p), ep) : {{Se.done_of(Mo.land(Mo.Door{{Some{{j}}, dir, B.supply(back), Some{{_}}}}, item, t, w)) == Se.done_of(w) : +List<Nat>}}
  %Equal.sym(B.Work, Mo.land(Mo.Door{{Some{{j}}, dir, B.supply(back), Some{{Sp.span_part(far, p)}}}}, item, t, w), B.put(j, En.stock(Sp.ore(item), 1n+k, {STKe}), False{{}}, w),
      Ph.span_lands(item, {SPAN}, {STK}, dir, B.supply(back), t, w, j, so, (%ec : {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{_}} : Maybe<&2, B.Cell>}}
        g2), (%Ph.door_asks(item, {SPAN}, {STK}, dir, B.supply(back), so) : M.Yes(_)
        %ec : M.Yes(Mo.taker(Some{{Sp.span_part(far, p)}}, Some{{_}}, dir, B.supply(back), item))
        %ep : M.Yes(Mo.taker(Some{{_}}, Some{{c}}, dir, B.supply(back), item))
        go))) : {{Se.done_of(_) == Se.done_of(w) : +List<Nat>}}
  Fd.done_put(j, En.stock(Sp.ore(item), 1n+k, {STKe}), False{{}}, w)

def item_in_with({SK}, +so: M.Yes(Co.solid(item)), +get: {GET("xs","j",Lk)}, +st: Pu.Stand(e, None{{}}, xs, w), +fu: Pu.Fuel({W3}, top, w), +go: {TK}, {FD(Lk)}) -> M.Both({MORE}, {DONE}):
  +tk = {{(%g2 : M.Yes(Mo.taker(Some{{p}}, _, dir, B.supply(back), item))
     %g1 : M.Yes(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), j), dir, B.supply(back), item))
     go) : M.Yes(Mo.taker(Some{{p}}, Some{{c}}, dir, B.supply(back), item))}}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), j), Some{{p}}, g1) : M.Both(Ph.More(e, None{{}}, xs, j, {Lk1}, k, {W3}, top, Mo.land(Mo.Door{{Some{{j}}, dir, B.supply(back), _}}, item, t, w)), {{Se.done_of(Mo.land(Mo.Door{{Some{{j}}, dir, B.supply(back), _}}, item, t, w)) == Se.done_of(w) : +List<Nat>}})
  (Ph.link_more(e, None{{}}, xs, w, j, p, c, c0, True{{}}, item, k, odd, had, far, dir, B.supply(back), t, {W3}, top, so, get, g1, g2, g3, fit, q, tk, st, fu),
    done_link(p, c, item, k, odd, had, far, dir, back, t, w, j, so, Ph.link_part({LP.replace("r0","S.h_r(e)")}), Ph.link_cell({LP.replace("r0","S.h_r(e)")}), g2, tk))

def item_in({SK}, +so: M.Yes(Co.solid(item)), +get: {GET("xs","j",Lk)}, +st: Pu.Stand(e, None{{}}, xs, w), +fu: Pu.Fuel({W3}, top, w), +go: {TK}, fo: {FO(Lk)}) -> M.Both({MORE}, {DONE}):
{OPEN}  item_in_with({cSK}, so, get, st, fu, go, p, c, c0, g1, g2, g3, fit, q)
'''
def ROOM(k,w): return f"Room({cC}, {k}, {w})"
def ROOMX(k,w): return f"M.Both(Pu.Stand(e, None{{}}, {YS(k)}, {w}), M.Both({{Se.done_of({w}) == Nil{{}} : +List<Nat>}}, Pu.Fuel({W3}, top, {w})))"
KN="Nat.add(k, n)"
o+=f'''
# ---- One round ----

# After k items.
def Room({C}, +k: Nat, +w: B.Work) -> Data:
  {ROOMX("k","w")}

def Round({C}, +k: Nat, +got: Maybe<&2, B.Work>) -> Data:
  St.OneOf(M.Both({{got == None{{}} : Maybe<&2, B.Work>}}, M.No(Nat.is_lt({KN}, 10n))), Sigma<&2, &2, B.Work, +v => M.Both({{got == Some{{v}} : Maybe<&2, B.Work>}}, {ROOM("1n+k","v")})>)

def room_at({C}, {FA}, +k: Nat, +w: B.Work, +ds: +List<B.Cell>, +st: Pu.Stand(e, None{{}}, {YS("k")}, w), +dn: {{Se.done_of(w) == Nil{{}} : +List<Nat>}}, +fu: Pu.Fuel({W3}, top, w), +go: M.Yes(Mo.takes(ds, item, {DR})), +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds)) -> {ROOM("1n+k",f"Mo.land({DR}, item, t, Mo.recell(w, ds))")}:
  +wd = {{Mo.recell(w, ds) : B.Work}}
  +gy = {{Ta.get_set({BASE}, j, {L("n")}, {L(KN)}, gb) : {GET(YS("k"),"j",L(KN))}}}
  +sd = {{Fu.stand_flip(e, None{{}}, {YS("k")}, w, ds, fl, st) : Pu.Stand(e, None{{}}, {YS("k")}, wd)}}
  room_end({cC}, {cFA}, k, wd, Equal.trans(+List<Nat>, Se.done_of(wd), Se.done_of(w), Nil{{}}, Fd.done_cells(ds, w), dn),
    item_in(e, {YS("k")}, wd, t, j, item, {KN}, odd, had, far, dir, back, top, so, gy, sd, Fu.fuel_flip({W3}, top, S.h_parts(e), w, ds, fl, fu),
      (%Equal.sym(+List<B.Cell>, B.cells_of(wd), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, item, {DR}))
        go), Fi.found(e, None{{}}, {YS("k")}, wd, j, {L(KN)}, gy, sd)))

'''.replace("def room_at(",f'''def room_end({C}, {FA}, +k: Nat, +w: B.Work, +dn: {{Se.done_of(w) == Nil{{}} : +List<Nat>}}, h: M.Both(Ph.More(e, None{{}}, {YS("k")}, j, {L("1n+"+KN)}, {KN}, {W3}, top, {LAND}), {DONE})) -> {ROOM("1n+k",LAND)}:
  (+mo, +dd) = h
  ((%Fd.set_set({BASE}, j, {L(KN)}, {L("1n+"+KN)}) : Pu.Stand(e, None{{}}, _, {LAND})
      Ph.more_stand(e, None{{}}, {YS("k")}, j, {L("1n+"+KN)}, {KN}, {W3}, top, {LAND}, mo)), (Equal.trans(+List<Nat>, Se.done_of({LAND}), Se.done_of(w), Nil{{}}, dd, dn), Ph.more_fuel(e, None{{}}, {YS("k")}, j, {L("1n+"+KN)}, {KN}, {W3}, top, {LAND}, mo)))

def room_at(''',1)
RD="Round(%s, k, %s)"
ST3=f'+st: Pu.Stand(e, None{{}}, {YS("k")}, w), +dn: {{Se.done_of(w) == Nil{{}} : +List<Nat>}}, +fu: Pu.Fuel({W3}, top, w)'
DB=f"M.Both({{{OUTS} == [{DR}] : +List<Mo.Door>}}, M.Yes(Mo.plain({AT})))"
o+=f'''def round_in({C}, {FA}, +k: Nat, +w: B.Work, {ST3}, +ds: +List<B.Cell>, +d: Mo.Door, +w2: B.Work,
  +pl: M.Yes(Mo.plain({AT})), +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds), in: Mo.In(d, [{DR}]), +go: M.Yes(Mo.takes(B.cells_of(w), item, d)), +eo: {{w2 == Mo.land(d, item, t, Mo.recell(w, ds)) : B.Work}}) -> {ROOM("1n+k","w2")}:
  match in:
    case Inr{{no}}:
      Empty.absurd({ROOM("1n+k","w2")}, no)
    case Inl{{+ed}}:
      %Equal.sym(B.Work, w2, Mo.land(d, item, t, Mo.recell(w, ds)), eo) : {ROOM("1n+k","_")}
      %ed : {ROOM("1n+k","Mo.land(_, item, t, Mo.recell(w, ds))")}
      room_at({cC}, {cFA}, k, w, ds, st, dn, fu,
        (%Mo.takes_same({DR}, S.h_parts(e), B.cells_of(w), ds, item, fl, ((({{==}}, pl)), Unit{{}})) : M.Yes(_)
          %Equal.sym(Mo.Door, {DR}, d, ed) : M.Yes(Mo.takes(B.cells_of(w), item, _))
          go), fl)

def round_land({C}, {FA}, +k: Nat, +w: B.Work, {ST3}, +w2: B.Work, +pl: M.Yes(Mo.plain({AT})), l: Mo.Landing(S.h_parts(e), t, item, [{DR}], w, w2)) -> {ROOM("1n+k","w2")}:
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (in, l4) = l3
  (go, eo) = l4
  round_in({cC}, {cFA}, k, w, st, dn, fu, ds, d, w2, pl, fl, in, go, eo)

def round_go({C}, {FA}, +k: Nat, +w: B.Work, {ST3}, +got: Maybe<&2, B.Work>, +pl: M.Yes(Mo.plain({AT})), +fo: {FO(L(KN))}, +eo: {{{OUTS} == [{DR}] : +List<Mo.Door>}}, gv: Mo.Given(S.h_parts(e), t, item, [{DR}], w, got)) -> {RD%(cC,"got")}:
  match gv:
    case Inl{{h}}:
      (none, no) = h
      Inl{{(none, full_seen(e, w, j, item, {KN}, odd, had, far, dir, back, so, ap, (%Equal.sym(+List<Mo.Door>, {OUTS}, [{DR}], eo) : M.No(Mo.any(_, B.cells_of(w), item))
        no), fo))}}
    case Inr{{h}}:
      (+out, h1) = h
      (some, l) = h1
      Inr{{(out, (some, round_land({cC}, {cFA}, k, w, st, dn, fu, out, pl, l)))}}

def round_with({C}, {FA}, +k: Nat, +w: B.Work, {ST3}, +fo: {FO(L(KN))}, d: {DB}) -> {RD%(cC,GIVE)}:
  (+eo, +pl) = d
  round_go({cC}, {cFA}, k, w, st, dn, fu, {GIVE}, pl, fo, eo, (%eo : Mo.Given(S.h_parts(e), t, item, _, w, {GIVE})
    Mo.give_is(S.h_parts(e), t, Some{{j}}, dir, B.supply(back), item, w, S.b_valves(e, {YS("k")}, B.cells_of(w), {OW}, Se.done_of(w), Fi.in_todo(e, None{{}}, {YS("k")}, w, st)))))

def round_is({C}, {FA}, +k: Nat, +w: B.Work, h: {ROOM("k","w")}) -> {RD%(cC,GIVE)}:
  (+st, h1) = h
  (dn, fu) = h1
  +fo = {{Fi.found(e, None{{}}, {YS("k")}, w, j, {L(KN)}, Ta.get_set({BASE}, j, {L("n")}, {L(KN)}, gb), st) : {FO(L(KN))}}}
  round_with({cC}, {cFA}, k, w, st, dn, fu, fo, door_seen(e, w, j, item, {KN}, odd, had, far, dir, back, fo))
'''
GO=lambda n,fl: f"B.fill.go({n}, S.h_parts(e), t, Some{{j}}, dir, back, 1n, item, {fl})"
FLD=lambda x: f"Fell({cC}, total, {x})"
o+=f'''
# ---- All rounds of a tick ----

# rest: what still waits, k: what went in.
def Fell({C}, +total: Nat, f: B.Fill) -> Data:
  match f:
    case B.Fill{{+rest, +k, +w}}:
      M.Both({ROOM("k","w")}, M.Both({{Nat.add(rest, k) == total : Nat}}, St.OneOf(T.Le(1n+rest, 1n), St.OneOf(M.No(Nat.is_lt({KN}, 10n)), T.Le(1n, k)))))

def sub_none(l: Nat) -> {{Nat.sub(l, 0n) == l : Nat}}:
  match l:
    case 0n:
      {{==}}
    case 1n+m:
      {{==}}

def fell_some({C}, +total: Nat, +m: Nat, +l: Nat, +k: Nat, +w: B.Work, +i: {ROOM("k","w")}, +sum: {{Nat.add(1n+l, k) == total : Nat}}, r: {RD%(cC,GIVE)},
  next: @+v:B.Work -> @+i2:{ROOM("1n+k","v")} -> {FLD(GO("m","B.Fill{l, 1n+k, v}"))}) -> {FLD(GO("m",f"B.fed({GIVE}, 1n+l, 1n, k, w)"))}:
  match r:
    case Inl{{+h}}:
      +nn = {{M.fst({{{GIVE} == None{{}} : Maybe<&2, B.Work>}}, M.No(Nat.is_lt({KN}, 10n)), h) : {{{GIVE} == None{{}} : Maybe<&2, B.Work>}}}}
      %Equal.sym(Maybe<&2, B.Work>, {GIVE}, None{{}}, nn) : {FLD(GO("m","B.fed(_, 1n+l, 1n, k, w)"))}
      %Equal.sym(B.Fill, {GO("m","B.Fill{1n+l, k, w}")}, B.Fill{{1n+l, k, w}}, Arr.fill_same(m, S.h_parts(e), t, Some{{j}}, dir, back, 1n, item, 1n+l, k, w, (%Equal.sym(Bool, Nat.is_le(1n, 1n+l), True{{}}, A.zero_le(l)) : {{B.ripe_give(_, S.h_parts(e), t, Some{{j}}, dir, B.supply(back), item, w) == None{{}} : Maybe<&2, B.Work>}}
          nn))) : {FLD("_")}
      (i, (sum, Inr{{Inl{{M.snd({{{GIVE} == None{{}} : Maybe<&2, B.Work>}}, M.No(Nat.is_lt({KN}, 10n)), h)}}}}))
    case Inr{{h}}:
      (+v, h1) = h
      (some, i2) = h1
      %Equal.sym(Maybe<&2, B.Work>, {GIVE}, Some{{v}}, some) : {FLD(GO("m","B.fed(_, 1n+l, 1n, k, w)"))}
      %Equal.sym(Nat, Nat.sub(l, 0n), l, sub_none(l)) : {FLD(GO("m","B.Fill{_, 1n+k, v}"))}
      next(v, i2)

law fell_is:
  for m: Nat
{chr(10).join("  for "+x.strip() for x in re.split(r", (?=\+)",C))}
{chr(10).join("  for "+x.strip() for x in re.split(r", (?=\+\w+: )",FA))}
  for +total: Nat
  for l: Nat
  for +k: Nat
  for +w: B.Work
  for +i: {ROOM("k","w")}
  for +sum: {{Nat.add(l, k) == total : Nat}}
  for +more: T.Le(1n, Nat.add(m, k))
  {FLD(GO("m","B.Fill{l, k, w}"))}

def fell_is(m, {cC}, {cFA}, total, l, k, w, i, sum, more):
  match m l:
    case 0n +l:
      (i, (sum, Inr{{Inr{{more}}}}))
    case 1n++m 0n:
      %Equal.sym(B.Fill, {GO("m","B.Fill{0n, k, w}")}, B.Fill{{0n, k, w}}, Arr.fill_same(m, S.h_parts(e), t, Some{{j}}, dir, back, 1n, item, 0n, k, w, {{==}})) : {FLD("_")}
      (i, (sum, Inl{{{{==}}}}))
    case 1n++m 1n++l:
      %Equal.sym(Bool, Nat.is_le(1n, 1n+l), True{{}}, A.zero_le(l)) : {FLD(GO("m","B.fed(B.ripe_give(_, S.h_parts(e), t, Some{j}, dir, B.supply(back), item, w), 1n+l, 1n, k, w)"))}
      fell_some({cC}, total, m, l, k, w, i, sum, round_is({cC}, {cFA}, k, w, i),
        +v => +i2 => fell_is(m, {cC}, {cFA}, total, l, 1n+k, v, i2, Equal.trans(Nat, Nat.add(l, 1n+k), 1n+Nat.add(l, k), total, A.add_succ(l, k), sum),
          (%Equal.sym(Nat, Nat.add(m, 1n+k), 1n+Nat.add(m, k), A.add_succ(m, k)) : T.Le(1n, _)
            A.zero_le(Nat.add(m, k)))))
'''
if __name__=="__main__": open(f,'w').write(o)
