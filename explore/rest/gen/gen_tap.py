import re
W="B.Work{cells, done, a <> rest, sold, wrong, lost}"
W0="B.Work{cells, done, rest, sold, wrong, lost}"
VI="B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, "+W0+")"
CE="+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick"
ce="cells, done, rest, sold, wrong, lost, a, parts, t"
MOUTH="{List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}"
SINK="{List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}"
KP="{List.get(&2, B.Part, parts, %s) == Some{B.Lifter{None{}, 11, 60}} : Maybe<&2, B.Part>}"
WH="+ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>"
OUT="+rot: Game.Rot, +ud: Nat, +v: Nat"
PARTS="+parts: +List<B.Part>"
def facts(k,w,uses="+"):
    """what is known: types of the pieces of Quiet"""
    return dict(ba=f"U.Bare(o, {w})",uo=f"U.Unlisted(o, {k}, parts, {w})",ck=f"R.Clock(n, {k}, ps, {w})",ok=f"O.Once({k}, {w})",oo=f"O.Once(o, {w})",
      al=f"G.Alives(js, n, {k}, parts, {w})",hx=f"R.Hollows(xs, {w})",pd=f"P.Owed(b, i, parts, {w})",sd=f"U.Sound(parts, {w})")
head='''import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakPick.bend as K
import ./LeakTurn.bend as N
import ./LeakStill.bend as R
'''
yn='''def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}
'''
f=facts("k","w"); fw=facts("k",W); fa=facts("a",W)
still="# While the unloader k moves nothing: the whole state around it, and what one visit makes of it.\n# As in LeakStill, but smelter i is one of the smelters beside k.\n"+head+"import ./TapBill.bend as P\n\n"+yn+f'''
# ---- What the design fixes ----

def Frame(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, {WH}, {PARTS}) -> Data:
  M.Both(M.Both(M.Both(Yes(R.mated(js, i)), U.Hidden(o, parts)), {MOUTH}),
    M.Both(M.Both(M.Both(Y.Geared(M.Nominal{{}}, parts), {KP%"k"}), M.Both(G.Pins(js, k, parts), R.Places(ps, i, o, rot, ud, js, xs, parts))),
      M.Both(M.Both(Yes(R.allin(js, ps)), No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n))), No(Nat.is_eq(k, o)))))

# ---- What holds while k is quiet ----

# All but the bill.
def Hush(+n: Nat, +o: Nat, +k: Nat, {WH}, {PARTS}, +w: B.Work) -> Data:
  M.Both(M.Both(M.Both({f["ba"]}, {f["uo"]}), M.Both(M.Both({f["ck"]}, {f["ok"]}), {f["oo"]})), M.Both({f["al"]}, {f["hx"]}))

def Quiet(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, {WH}, {PARTS}, +w: B.Work) -> Data:
  M.Both(Hush(n, o, k, ps, js, xs, parts, w), M.Both({f["pd"]}, {f["sd"]}))

# ---- A visit to another block than k ----

def quiet_go(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, {WH}, {OUT}, {CE}, +ek: No(Nat.is_eq(a, k)), +mi: Yes(R.mated(js, i)), ho: U.Hidden(o, parts), eo: {MOUTH},
  +g: Y.Geared(M.Nominal{{}}, parts), +pins: G.Pins(js, k, parts), +ba: {fw["ba"]}, +uo: {fw["uo"]},
  +c: {fw["ck"]}, +ok: {fw["ok"]}, +oo: {fw["oo"]}, +al: {fw["al"]}, hx: {fw["hx"]}, +pd: {fw["pd"]}, +sd: {fw["sd"]}) -> Quiet(n, b, i, o, k, ps, js, xs, parts, {VI}):
  +al1 = {{J.alone_step({ce}, k, ek, R.clock_lifts(n, k, ps, {W}, c)) : J.Alone(k, {W}, {VI})}}
  +q1 = {{R.once_todo(k, {W}, ok) : T.Le(J.todo(k, {W}), 1n)}}
  ((((U.bare_step(Nat.is_eq(a, o), {ce}, o, v, k, {{==}}, ek, ho, uo, ba, (rot, eo)), W.avoids_step(List.length(&2, B.Part, parts), {ce}, [k], o, uo)),
      ((R.clock_same(n, k, ps, {W}, {VI}, c, al1), J.once_step({ce}, k, ek, ok)), U.once_keep(Nat.is_eq(a, o), {ce}, o, {{==}}, R.bare_seated(o, {W}, ba), oo))),
    (G.alives_step(js, n, k, {ce}, R.alone_todo(k, {W}, {VI}, al1), q1, ek, pins, al), R.hollows_step(xs, {ce}, hx))),
    (P.owed_step(Nat.is_eq(a, i), {ce}, b, i, n, k, g, sd, {{==}}, q1, P.fits(js, i, n, k, parts, {W}, mi, pins, al), pd), U.sound_step({ce}, g, sd)))

def quiet_other(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, {WH}, {OUT}, {CE}, +ek: No(Nat.is_eq(a, k)), f: Frame(i, o, rot, ud, v, k, ps, js, xs, parts), h: Quiet(n, b, i, o, k, ps, js, xs, parts, {W})) -> Quiet(n, b, i, o, k, ps, js, xs, parts, {VI}):
  (f1, f2) = f
  (f3, eo) = f1
  (mi, ho) = f3
  (f5, f6) = f2
  (f7, f8) = f5
  (g, pk) = f7
  (pins, pl) = f8
  (h1, bi) = h
  (h2, ar) = h1
  (st, tu) = h2
  (ba, uo) = st
  (t1, oo) = tu
  (c, ok) = t1
  (al, hx) = ar
  (pd, sd) = bi
  quiet_go(n, b, i, o, k, ps, js, xs, rot, ud, v, {ce}, ek, mi, ho, eo, g, pins, ba, uo, c, ok, oo, al, hx, pd, sd)

# ---- k's list, as it stands ----

def Seen(+n: Nat, +i: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, {PARTS}, +w: B.Work) -> Data:
  M.Both(Yes(R.mated(js, i)), M.Both(M.Both(G.Pins(js, k, parts), {f["al"]}), {f["hx"]}))

def known_go(q: Bool, m: Bool, +a: Nat, +i: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, {PARTS}, +w: B.Work, +e: {{Nat.is_eq(a, i) == q : Bool}}, +f: {{R.mated(js, a) == m : Bool}}, mi: Yes(R.mated(js, i)), s: G.Pins(js, k, parts), h: {f["al"]}, hx: {f["hx"]},
  +g: Yes(q || (m || (J.member(xs, a) && R.unstacked(List.get(&2, B.Part, parts, a)))))) -> R.Mutes(a, parts, w):
  match q m:
    case True{{}} m:
      %Equal.sym(Nat, a, i, M.nat_sound(a, i, e)) : R.Mutes(_, parts, w)
      R.mated_mute(js, i, n, k, parts, w, mi, s, h)
    case False{{}} True{{}}:
      R.mated_mute(js, a, n, k, parts, w, f, s, h)
    case False{{}} False{{}}:
      R.hollow_mute(List.get(&2, B.Part, parts, a), V.cell(B.cells_of(w), a), M.right(J.member(xs, a), R.unstacked(List.get(&2, B.Part, parts, a)), g), R.hollow_at(xs, a, w, M.left(J.member(xs, a), R.unstacked(List.get(&2, B.Part, parts, a)), g), hx))

def known_mute(+a: Nat, +i: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, {PARTS}, +w: B.Work, z: Seen(n, i, k, js, xs, parts, w), +g: Yes(R.known(a, i, js, xs, parts))) -> R.Mutes(a, parts, w):
  (mi, z2) = z
  (z3, hx) = z2
  (s, h) = z3
  known_go(Nat.is_eq(a, i), R.mated(js, a), a, i, n, k, js, xs, parts, w, {{==}}, {{==}}, mi, s, h, hx, g)
'''
src=open("model/LeakStill.bend").read()
tail=src[src.index("def role_other("):]
for n in ("role","roles","Place","Places","known"): tail=re.sub(r"(?<![\w.])%s\("%n,"R.%s("%n,tail)
still+="\n"+tail
open("model/TapStill.bend","w").write(still)

KNOW=f"""+g: Y.Geared(M.Nominal{{}}, parts), +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, a, parts), +l: Yes(R.allin(js, ps)), +ko: No(Nat.is_eq(a, o)), +sk: Yes(O.seated(V.cell(cells, a))),
  +ba: {fa["ba"]}, +uo: {fa["uo"]}, +ok: {fa["ok"]}, +oo: {fa["oo"]}, +al: {fa["al"]}, hx: {fa["hx"]}, +pd: {fa["pd"]}, +sd: {fa["sd"]}"""
know="g, mi, pins, l, ko, sk, ba, uo, ok, oo, al, hx, pd, sd"
LIFT="B.Lift{N.tmr(1n+n), M.Silicon{}, ps}"
turns="# The visit of the unloader k itself: nothing moves and all stays as told, or coal or sand is on the outlet.\n"+head+"import ./LeakTurns.bend as Z\nimport ./TapBill.bend as P\nimport ./TapStill.bend as D\n\n"+yn+f"""
def Next(y: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, {WH}, {PARTS}, +w: B.Work) -> Data:
  match y:
    case True{{}}:
      Z.Leak(0n, o, w)
    case False{{}}:
      D.Quiet(n, b, i, o, k, ps, js, xs, parts, w)

def Nexts(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, {WH}, {PARTS}, +w: B.Work) -> Data:
  Sigma<&2, &2, Bool, x => Next(x, n, b, i, o, k, ps, js, xs, parts, w)>

def rests(+n: Nat, +b: Nat, +i: Nat, +o: Nat, {WH}, {CE}, +e: Z.Same({ce}, {LIFT}), +hb: Yes(Nat.is_lt(n, 5n) || N.barren(ps, parts, cells, a)),
  {KNOW}) -> D.Quiet(n, b, i, o, a, ps, js, xs, parts, {VI}):
  +z = {{O.head_clear(a, cells, done, rest, sold, wrong, lost, ok) : O.Clear(a, {W0})}}
  +o1 = {{Q.head_one(a, cells, done, rest, sold, wrong, lost, z) : {{J.todo(a, {W}) == 1n : Nat}}}}
  +o0 = {{Z.clear_rest(a, cells, done, rest, sold, wrong, lost, z) : {{V.cnt(rest, a) == 0n : Nat}}}}
  +c = {{{LIFT} : B.Cell}}
  ((((U.bare_same(o, {W}, {VI}, ba, Z.same_cell({ce}, c, e, o, ko)), W.avoids_step(List.length(&2, B.Part, parts), {ce}, [a], o, uo)),
      (((1n+n, ((%Equal.sym(B.Work, {VI}, B.Work{{List.set(&2, B.Cell, cells, a, c), a <> done, rest, sold, wrong, lost}}, e) : {{V.cell(B.cells_of(_), a) == Some{{c}} : Maybe<&2, B.Cell>}}
          V.get_same(cells, a, c, Z.seat_taken(V.cell(cells, a), sk))),
          (%Equal.sym(Nat, J.todo(a, {VI}), 0n, Equal.trans(Nat, J.todo(a, {VI}), V.cnt(rest, a), 0n, Z.same_todo({ce}, c, e, a), o0)) : {{Nat.add(1n+n, _) == 1n+n : Nat}}
            A.add_zero(1n+n)))), U.once_keep(Nat.is_eq(a, a), {ce}, a, {{==}}, sk, ok)),
        J.once_step({ce}, o, ko, oo))),
    (Z.alives_turn(js, n, ps, {ce}, c, e, o1, o0, l, hb, pins, al), R.hollows_step(xs, {ce}, hx))),
    (P.owed_step(Nat.is_eq(a, i), {ce}, b, i, n, a, g, sd, {{==}}, R.once_todo(a, {W}, ok), P.fits(js, i, n, a, parts, {W}, mi, pins, al), pd), U.sound_step({ce}, g, sd)))

def ends(q: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, {WH}, {CE}, +r: B.Moved, +er: {{{VI} == B.settle(a, r) : B.Work}}, h: N.Turn(q, n, o, ps, parts, a, {W0}, r),
  {KNOW}) -> Next(q, n, b, i, o, a, ps, js, xs, parts, {VI}):
  match q:
    case True{{}}:
      Z.leaves({ce}, o, ko, oo, r, er, h)
    case False{{}}:
      (e, hb) = h
      rests(n, b, i, o, ps, js, xs, {ce}, Equal.trans(B.Work, {VI}, B.settle(a, r), B.settle(a, B.Moved{{{LIFT}, {W0}}}), er,
        Equal.cong(B.Moved, B.Work, x => B.settle(a, x), r, B.Moved{{{LIFT}, {W0}}}, e)), hb, {know})

def ended(+n: Nat, +b: Nat, +i: Nat, +o: Nat, {WH}, {CE}, +r: B.Moved, +er: {{{VI} == B.settle(a, r) : B.Work}}, h: N.Turned(n, o, ps, parts, a, {W0}, r),
  {KNOW}) -> Nexts(n, b, i, o, a, ps, js, xs, parts, {VI}):
  (+q, x) = h
  (q, ends(q, n, b, i, o, ps, js, xs, {ce}, r, er, x, {know}))

"""
KNOW2=KNOW.replace(", +sk: Yes(O.seated(V.cell(cells, a)))","").replace("+ba: "+fa["ba"]+", ","").replace(", hx:",", +hx:")
NOWC="{V.cell(cells, a) == Some{B.Lift{N.tmr(%s), M.Silicon{}, ps}} : Maybe<&2, B.Cell>}"
LF="B.Lift{N.tmr(n), M.Silicon{}, ps}"
turns+=f"""def own_turn(+n: Nat, +b: Nat, +i: Nat, +o: Nat, {OUT}, +nap: Nat, +u: Nat, {WH}, {CE}, +pk: {KP%"a"},
  +ck: {NOWC%"u"}, +cu: {{Nat.add(u, J.todo(a, {W})) == 1n+n : Nat}}, +ln: No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n)), +pl: R.Places(ps, i, o, rot, ud, js, xs, parts),
  +eo: {MOUTH}, +co: {{V.cell(cells, o) == K.mouth_cell(nap) : Maybe<&2, B.Cell>}},
  {KNOW2}) -> Nexts(n, b, i, o, a, ps, js, xs, parts, {VI}):
  +un = {{Z.clock_now(n, u, (%Q.head_one(a, cells, done, rest, sold, wrong, lost, O.head_clear(a, cells, done, rest, sold, wrong, lost, ok)) : {{Nat.add(u, _) == 1n+n : Nat}}
    cu)) : {{u == n : Nat}}}}
  +cn = {{(%un : {NOWC%"_"}
    ck) : {NOWC%"n"}}}
  +r = {{B.update(Some{{B.Lifter{{None{{}}, 11, 60}}}}, {LF}, parts, t, a, {W0}) : B.Moved}}
  ended(n, b, i, o, ps, js, xs, {ce}, r,
    (%Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), Some{{{LF}}}, cn) : {{B.visit(_, List.get(&2, B.Part, parts, a), parts, t, a, {W0}) == B.settle(a, r) : B.Work}}
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, a), Some{{B.Lifter{{None{{}}, 11, 60}}}}, pk) : {{B.visit(Some{{{LF}}}, _, parts, t, a, {W0}) == B.settle(a, r) : B.Work}}
      {{==}}),
    N.k_turn(n, parts, t, o, rot, ud, v, nap, a, ps, {W0}, (eo, co), D.lined(ps, i, o, rot, ud, n, a, js, xs, parts, {W}, (mi, ((pins, al), hx)), pl), ln),
    g, mi, pins, l, ko, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), Some{{{LF}}}, cn) : Yes(O.seated(_))
      {{==}}), (nap, co), uo, ok, oo, al, hx, pd, sd)

def own_visit(+n: Nat, +b: Nat, +i: Nat, +o: Nat, {WH}, {OUT}, {CE}, f: D.Frame(i, o, rot, ud, v, a, ps, js, xs, parts), h: D.Quiet(n, b, i, o, a, ps, js, xs, parts, {W})) -> Nexts(n, b, i, o, a, ps, js, xs, parts, {VI}):
  (f1, f2) = f
  (f3, eo) = f1
  (mi, ho) = f3
  (f5, f6) = f2
  (f7, f8) = f5
  (g, pk) = f7
  (pins, pl) = f8
  (f9, ko) = f6
  (l, ln) = f9
  (h1, bi) = h
  (h2, ar) = h1
  (st, tu) = h2
  (ba, uo) = st
  (nap, co) = ba
  (t1, oo) = tu
  (ck, ok) = t1
  (u, ck2) = ck
  (cc, cu) = ck2
  (al, hx) = ar
  (pd, sd) = bi
  own_turn(n, b, i, o, rot, ud, v, nap, u, ps, js, xs, {ce}, pk, cc, cu, ln, pl, eo, co, g, mi, pins, l, ko, uo, ok, oo, al, hx, pd, sd)

def any_visit(q: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, {WH}, {OUT}, {CE}, +e: {{Nat.is_eq(a, k) == q : Bool}}, +f: D.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +h: D.Quiet(n, b, i, o, k, ps, js, xs, parts, {W})) -> Nexts(n, b, i, o, k, ps, js, xs, parts, {VI}):
  match q:
    case True{{}}:
      +n1 = {{M.nat_sound(a, k, e) : {{a == k : Nat}}}}
      +n2 = {{Equal.sym(Nat, a, k, n1) : {{k == a : Nat}}}}
      %n1 : Nexts(n, b, i, o, _, ps, js, xs, parts, {VI})
      own_visit(n, b, i, o, ps, js, xs, rot, ud, v, {ce}, (%n2 : D.Frame(i, o, rot, ud, v, _, ps, js, xs, parts)
        f), (%n2 : D.Quiet(n, b, i, o, _, ps, js, xs, parts, {W})
        h))
    case False{{}}:
      (False{{}}, D.quiet_other(n, b, i, o, k, ps, js, xs, rot, ud, v, {ce}, e, f, h))

# ---- The whole round ----

"""
o=open("model/LeakOut.bend").read(); o=o[o.index("def Round(y: Bool"):]
o=o.replace("R.Quiet","D.Quiet").replace("R.Frame","D.Frame").replace("Z.Next(","Next(").replace("Z.Nexts","Nexts").replace("Z.any_visit","any_visit")
for n in ("Looses","Over","run_loose"): o=re.sub(r"(?<![\w.])%s\("%n,"F.%s("%n,o)
turns+=o
turns=turns.replace("import ./TapBill","import ./LeakOut.bend as F\nimport ./TapBill")
open("model/TapTurns.bend","w").write(turns)
WM="B.Work{cells, done, Nil{}, sold, wrong, lost}"
WR="B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}"
WB="B.Work{cells, Nil{}, order, 0n, False{}, False{}}"
GV="+ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}"
gv="ripe, parts, t, to, dir, back, item, w, v, eg"
PS=f"+n: Nat, +i: Nat, +o: Nat, +k: Nat, {WH}, +c0: Nat"; ps_="n, i, o, k, ps, js, xs, c0"
HY="+ho: U.Hidden(o, parts), +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +fo: Yes(%s)"
hy="ho, mi, pins, "
FILL="B.fill.go(z, parts, t, to, dir, back, unit, item, f)"
day="# The tap law over time: the inlets, the end of a tick, and all ticks. The print faults some day, or it makes\n# no more than all its smelters but one.\n"+head+'''import ./Cycle.bend as Cy
import ./Ports.bend as Po
import ./Rate.bend as Rate
import ./LeakOut.bend as F
import ./LeakPour.bend as E
import ./LeakNight.bend as I
import ./LeakSetup.bend as X
import ./LeakDay.bend as D
import ./LeakAges.bend as H
import ./TapBill.bend as P
import ./TapStill.bend as St
import ./TapTurns.bend as Tu

'''+yn+f'''
# ---- One item from an inlet ----

def gave_hush2(+n: Nat, +o: Nat, +k: Nat, {WH}, {GV}, ho: U.Hidden(o, parts), +fo: Yes(V.away(to, o)),
  ba: {f["ba"]}, +uo: {f["uo"]}, +c: {f["ck"]}, +ok: {f["ok"]}, +oo: {f["oo"]}, al: {f["al"]}, hx: {f["hx"]}) -> St.Hush(n, o, k, ps, js, xs, parts, v):
  (o1, o2) = ho
  +uk = {{R.clock_lifts(n, k, ps, w, c) : Yes(V.lifts(V.cell(B.cells_of(w), k)))}}
  (((U.bare_same(o, w, v, ba, U.kept_cell(o, w, v, E.gave(True{{}}, o, {gv}, o2, fo))), E.gave_avoids(List.length(&2, B.Part, parts), [k], o, {gv}, uo)),
      ((R.clock_same(n, k, ps, w, v, c, E.gave_alone(k, {gv}, uk)), E.gave_once(k, {gv}, ok)), E.gave_once(o, {gv}, oo))),
    (E.gave_alives(js, n, k, {gv}, uk, al), E.gave_hollows(xs, {gv}, hx)))

def gave_hush(+n: Nat, +o: Nat, +k: Nat, {WH}, {GV}, +ho: U.Hidden(o, parts), +fo: Yes(V.away(to, o)), h: St.Hush(n, o, k, ps, js, xs, parts, w)) -> St.Hush(n, o, k, ps, js, xs, parts, v):
  (h2, ar) = h
  (st, tu) = h2
  (ba, uo) = st
  (t1, oo) = tu
  (c, ok) = t1
  (al, hx) = ar
  gave_hush2(n, o, k, ps, js, xs, {gv}, ho, fo, ba, uo, c, ok, oo, al, hx)

def hush_cold(+n: Nat, +i: Nat, +o: Nat, +k: Nat, {WH}, {PARTS}, +w: B.Work, mi: Yes(R.mated(js, i)), pins: G.Pins(js, k, parts), h: St.Hush(n, o, k, ps, js, xs, parts, w)) -> P.Cold(V.core(V.cell(B.cells_of(w), i))):
  (h2, ar) = h
  (al, hx) = ar
  P.fits_cold(n, i, k, parts, w, P.fits(js, i, n, k, parts, w, mi, pins, al))

# ---- All items of one inlet, and all inlets ----

# Quiet, nothing is done yet, and smelter i holds at least c0.
def Eve({PS}, {PARTS}, +w: B.Work) -> Data:
  M.Both(M.Both(St.Hush(n, o, k, ps, js, xs, parts, w), {{V.done_of(w) == Nil{{}} : +List<Nat>}}), T.Le(c0, P.load(i, w)))

def EveF({PS}, {PARTS}, f: B.Fill) -> Data:
  match f:
    case B.Fill{{level, count, +w}}:
      Eve({ps_}, parts, w)

def gave_eve({PS}, {GV}, {HY%"V.away(to, o)"}, h: Eve({ps_}, parts, w)) -> Eve({ps_}, parts, v):
  (h0, le) = h
  (+h1, d) = h0
  ((gave_hush(n, o, k, ps, js, xs, {gv}, ho, fo, h1), Equal.trans(+List<Nat>, V.done_of(v), V.done_of(w), Nil{{}},
      E.rel_done(w, v, E.got_rel(B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w), False{{}}, 0n, w, v, eg, V.ripe_rel(ripe, False{{}}, 0n, parts, {{==}}, t, to, dir, B.supply(back), item, w, {{==}}))), d)),
    A.le_trans(c0, P.load(i, w), P.load(i, v), le, P.load_kept(i, w, v, hush_cold(n, i, o, k, ps, js, xs, parts, w, mi, pins, h1), E.gave_drop(i, {gv}))))

def fed_eve(got: Maybe<&2, B.Work>, {PS}, +ripe: Bool, {PARTS}, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +level: Nat, +unit: Nat, +count: Nat, +e: {{B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == got : Maybe<&2, B.Work>}},
  {HY%"V.away(to, o)"}, h: Eve({ps_}, parts, w)) -> EveF({ps_}, parts, B.fed(got, level, unit, count, w)):
  match got:
    case Some{{+v}}:
      gave_eve({ps_}, ripe, parts, t, to, dir, back, item, w, v, e, {hy}fo, h)
    case None{{}}:
      h

def fill_go_eve(z: Nat, {PS}, {PARTS}, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, f: B.Fill, {HY%"V.away(to, o)"}, h: EveF({ps_}, parts, f)) -> EveF({ps_}, parts, {FILL}):
  match z:
    case 0n:
      h
    case 1n+p:
      match f:
        case B.Fill{{+level, +count, +w}}:
          fill_go_eve(p, {ps_}, parts, t, to, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, to, dir, B.supply(back), item, w), level, unit, count, w), {hy}fo,
            fed_eve(B.ripe_give(Nat.is_le(unit, level), parts, t, to, dir, B.supply(back), item, w), {ps_}, Nat.is_le(unit, level), parts, t, to, dir, back, item, w, level, unit, count, {{==}}, {hy}fo, h))

def capped_eve(-unit: Nat, {PS}, {PARTS}, f: B.Fill, h: EveF({ps_}, parts, f)) -> EveF({ps_}, parts, B.capped(unit, f)):
  match f:
    case B.Fill{{level, count, w}}:
      h

def absorb_eve({PS}, {PARTS}, f: B.Fill, acc: B.Pour, item: M.Item, h: EveF({ps_}, parts, f)) -> Eve({ps_}, parts, B.work_of(B.absorb(f, acc, item))):
  match f acc item:
    case B.Fill{{level, count, w}} B.Pour{{levels, coal, sand, old}} M.Coal{{}}:
      h
    case B.Fill{{level, count, w}} B.Pour{{levels, coal, sand, old}} M.Sand{{}}:
      h
    case B.Fill{{level, count, w}} B.Pour{{levels, coal, sand, old}} M.Silicon{{}}:
      h

def pour_eve(fs: +List<B.Feed>, {PS}, {PARTS}, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, {HY%"X.unfed(fs, o)"}, h: Eve({ps_}, parts, B.work_of(acc))) -> Eve({ps_}, parts, B.work_of(B.pour(fs, parts, t, levels, acc))):
  match fs:
    case Nil{{}}:
      h
    case Con{{B.Feed{{+to, +dir, +back, +item, +rate}}, +r}}:
      pour_eve(r, {ps_}, parts, t, Po.tail0(levels), B.absorb(B.fill(B.Feed{{to, dir, back, item, rate}}, parts, t, Po.head0(levels), B.work_of(acc)), acc, item), {hy}M.right(V.away(to, o), X.unfed(r, o), fo),
        absorb_eve({ps_}, parts, B.fill(B.Feed{{to, dir, back, item, rate}}, parts, t, Po.head0(levels), B.work_of(acc)), acc, item,
          capped_eve(Rate.den(rate), {ps_}, parts, B.fill.go(6n, parts, t, to, dir, back, Rate.den(rate), item, B.Fill{{Nat.add(Rate.num(rate), Po.head0(levels)), 0n, B.work_of(acc)}}),
            fill_go_eve(6n, {ps_}, parts, t, to, dir, back, Rate.den(rate), item, B.Fill{{Nat.add(Rate.num(rate), Po.head0(levels)), 0n, B.work_of(acc)}}, {hy}M.left(V.away(to, o), X.unfed(r, o), fo), h))))

# ---- From the end of the round to the next tick ----

def cold_awake(c: Maybe<&2, B.Cell>, h: P.Cold(V.core(c))) -> {{M.ones(B.asleep(c)) == 0n : Nat}}:
  match c:
    case None{{}}:
      {{==}}
@@AWAKE@@

def night2({"+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, "+WH}, {PARTS}, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, mi: Yes(R.mated(js, i)), pins: G.Pins(js, k, parts), ba: U.Bare(o, {WM}), uo: U.Unlisted(o, k, parts, {WM}), +c: R.Clock(n, k, ps, {WM}), +ok: O.Once(k, {WM}), oo: O.Once(o, {WM}), +al: G.Alives(js, n, k, parts, {WM}), hx: R.Hollows(xs, {WM}), pd: P.Owed(b, i, parts, {WM})) ->
    M.Both(St.Hush(1n+n, o, k, ps, js, xs, parts, {WR}), M.Both(P.Owed(b, i, parts, {WM}), {{V.cnt(done, i) == 1n : Nat}})):
  +tk = {{I.night_todo(k, cells, done, sold, wrong, lost, ok, J.lift_awake(V.cell(cells, k), R.clock_lifts(n, k, ps, {WM}, c))) : {{J.todo(k, {WR}) == 1n : Nat}}}}
  +fi = {{P.fits(js, i, n, k, parts, {WM}, mi, pins, al) : P.Fits(n, i, k, parts, {WM})}}
  ((((ba, uo), ((I.night_clock(n, k, ps, cells, done, sold, wrong, lost, tk, c), I.night_once(k, cells, done, sold, wrong, lost, ok)), I.night_once(o, cells, done, sold, wrong, lost, oo))),
      (I.night_alives(js, n, k, parts, cells, done, sold, wrong, lost, tk, al), I.night_hollows(xs, cells, done, sold, wrong, lost, hx))),
    (pd, I.done_one(V.cnt(done, i), V.nap(cells, i), fits_once(n, i, k, parts, {WM}, fi), cold_awake(V.cell(cells, i), P.fits_cold(n, i, k, parts, {WM}, fi)))))

def night({"+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, "+WH}, {PARTS}, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, mi: Yes(R.mated(js, i)), pins: G.Pins(js, k, parts), h: St.Quiet(n, b, i, o, k, ps, js, xs, parts, {WM})) ->
    M.Both(St.Hush(1n+n, o, k, ps, js, xs, parts, {WR}), M.Both(P.Owed(b, i, parts, {WM}), {{V.cnt(done, i) == 1n : Nat}})):
  (h1, bi) = h
  (h2, ar) = h1
  (st, tu) = h2
  (ba, uo) = st
  (t1, oo) = tu
  (c, ok) = t1
  (al, hx) = ar
  (pd, sd) = bi
  night2(n, b, i, o, k, ps, js, xs, parts, cells, done, sold, wrong, lost, mi, pins, ba, uo, c, ok, oo, al, hx, pd)
'''
aw=""
for n,k in [("Belt",3),("Smelt",5),("Held",7),("Lanes",5),("Stock",8),("Flips",4),("Lift",3),("Tray",6),("Still",0)]:
    a=", ".join(f"+a{j}" for j in range(k)); a2=a.replace("+","")
    body="{==}" if n!="Belt" else f"Empty.absurd({{M.ones(B.asleep(Some{{B.Belt{{{a2}}}}})) == 0n : Nat}}, h)"
    aw+=f"    case Some{{B.{n}{{{a}}}}}:\n      {body}\n"
day=day.replace("@@AWAKE@@",aw.rstrip())
day=day.replace("def night2(","""def fits_once(+n: Nat, +i: Nat, +k: Nat, +parts: +List<B.Part>, +w: B.Work, h: P.Fits(n, i, k, parts, w)) -> O.Once(i, w):
  (a, x) = h
  (ov, on) = a
  on

def night2(""",1)
LV="B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}"
SP="X.Spots{i, o, rot, ud, v, k, ps, js, xs}"
MS="case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:"
ALLP=f"+i: Nat, +o: Nat, {OUT}, +k: Nat, {WH}"; allp="i, o, rot, ud, v, k, ps, js, xs"
SPARE="T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i))))"
FR=f"St.Frame({allp}, parts)"
B0="Nat.add(Y.ex(U.sil(), cells, i), Y.turns(1n, parts, order))"
C0="Y.cwm(U.sil(), V.cell(cells, i))"
PCL="B.close(B.Pour{levels, coal, sand, B.Work{cells, done, %s, sold, wrong, lost}}, now, fault)"
def fate(cl): return f"Fate(n, z, p, {SP}, was, c0, B.report_of({cl}), B.after(B.Plant{{parts, feeds}}, {cl}))"
HB="+hp: "+SPARE+", +hb: T.Le(Nat.add(b, c0), Nat.add(p, was))"
CTX="+n: Nat, +z: Nat, +p: Nat, +b: Nat, +was: Nat, +c0: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>"
ctx="n, z, p, b, was, c0, parts, feeds"
FX=f"+fr: {FR}, +eo: {MOUTH}, +es: {SINK}, +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +fo: Yes(X.unfed(feeds, o)), {HB}"
fx="fr, eo, es, mi, pins, fo, hp, hb"
day+=f'''
# ---- One tick ----

# What smelter i holds.
def kept(s: X.Spots, x: B.Live) -> Nat:
  match s x:
    case X.Spots{{i, o, rot, ud, v, k, ps, js, xs}} B.Live{{m, B.State{{cells, order, levels, clock, warm, fault}}}}:
      Y.cwm(U.sil(), V.cell(cells, i))

# Nothing has leaked for n ticks.
def Rest(+n: Nat, +z: Nat, +p: Nat, s: X.Spots, x: B.Live) -> Data:
  match s x:
    {MS}
      M.Both(M.Both(M.Both({FR}, {SINK}), Yes(X.unfed(feeds, o))), M.Both({SPARE}, St.Hush(n, o, k, ps, js, xs, parts, {WB})))

def Even(+z: Nat, +was: Nat, +c0: Nat, r: M.Report, +s: X.Spots, +y: B.Live) -> Data:
  T.Le(Nat.add(Nat.add(Nat.mul(M.silicon_in(r), 40n), Y.held(U.sil(), y)), c0), Nat.add(Nat.add(z, was), kept(s, y)))

def Fate1(b: Bool, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +was: Nat, +c0: Nat, +r: M.Report, +y: B.Live) -> Data:
  match b:
    case True{{}}:
      D.Gone(1n, s, y)
    case False{{}}:
      M.Both(Rest(1n+n, z, p, s, y), Even(z, was, c0, r, s, y))

def Fate(+n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +was: Nat, +c0: Nat, +r: M.Report, +y: B.Live) -> Data:
  Sigma<&2, &2, Bool, b => Fate1(b, n, z, p, s, was, c0, r, y)>

def even_go(+z: Nat, +p: Nat, +b: Nat, +was: Nat, +ov: Nat, +c: Nat, +got: Nat, +sold: Nat, +left: Nat, +t0: Nat, +t1: Nat, +c0: Nat, +c1: Nat, +le: T.Le(got, sold), +et: {{t1 == t0 : Nat}}, +one: {{c == 1n : Nat}},
  +pd: T.Le(Nat.add(Nat.add(Nat.mul(sold, 40n), Nat.add(left, t0)), Nat.mul(ov, c)), Nat.add(b, c1)), +hb: T.Le(Nat.add(b, c0), Nat.add(p, was)), +hp: T.Le(p, Nat.add(z, ov))) -> T.Le(Nat.add(Nat.add(Nat.mul(got, 40n), Nat.add(left, t1)), c0), Nat.add(Nat.add(z, was), c1)):
  T.lin(T.Claim{{T.Plus{{T.Plus{{T.V{{0n}}, T.Plus{{T.V{{1n}}, T.V{{2n}}}}}}, T.V{{11n}}}}, T.Plus{{T.Plus{{T.V{{3n}}, T.V{{4n}}}}, T.V{{12n}}}}}},
    [T.Claim{{T.V{{0n}}, T.V{{5n}}}},
     T.Claim{{T.V{{2n}}, T.V{{6n}}}},
     T.Claim{{T.Plus{{T.Plus{{T.V{{5n}}, T.Plus{{T.V{{1n}}, T.V{{6n}}}}}}, T.V{{7n}}}}, T.Plus{{T.V{{8n}}, T.V{{12n}}}}}},
     T.Claim{{T.Plus{{T.V{{8n}}, T.V{{11n}}}}, T.Plus{{T.V{{9n}}, T.V{{4n}}}}}},
     T.Claim{{T.V{{9n}}, T.Plus{{T.V{{3n}}, T.V{{10n}}}}}},
     T.Claim{{T.V{{10n}}, T.V{{7n}}}}],
    [Nat.mul(got, 40n), left, t1, z, was, Nat.mul(sold, 40n), t0, Nat.mul(ov, c), b, p, ov, c0, c1],
    (A.mul_le_mul_r(got, sold, 40n, le), (A.le_of_eq(t1, t0, et), (pd, (hb, (hp, (H.one_times(ov, c, one), Unit{{}})))))), {{==}})

def calm_close({ALLP}, {CTX}, +levels: +List<Nat>, +coal: Nat, +sand: Nat, +now: Nat, +fault: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, {FX},
  h: M.Both(St.Hush(1n+n, o, k, ps, js, xs, parts, {WR}), M.Both(P.Owed(b, i, parts, {WM}), {{V.cnt(done, i) == 1n : Nat}}))) -> {fate(PCL%"Nil{}")}:
  (h1, h2) = h
  (pd, one) = h2
  (False{{}}, ((((fr, es), fo), (hp, h1)),
    even_go(z, p, b, was, Y.oven_on(List.get(&2, B.Part, parts, i)), V.cnt(done, i), M.deliver(fault || (lost || wrong), sold), sold, Y.tot(U.sil(), cells), Y.turns(0n, parts, done), Y.turns(0n, parts, List.reverse.go(&2, Nat, done, Nil{{}})), c0, {C0}, H.sold_less(fault || (lost || wrong), sold),
      Equal.trans(Nat, Y.turns(0n, parts, List.reverse.go(&2, Nat, done, Nil{{}})), Nat.add(Y.turns(0n, parts, done), 0n), Y.turns(0n, parts, done), Y.reversed(0n, parts, done, Nil{{}}), A.add_zero(Y.turns(0n, parts, done))), one, pd, hb, hp)))

def round_close(y: Bool, {ALLP}, {CTX}, +levels: +List<Nat>, +coal: Nat, +sand: Nat, +now: Nat, +fault: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, {FX},
  h: Tu.Round(y, n, b, i, o, k, ps, js, xs, parts, B.Work{{cells, done, todo, sold, wrong, lost}}), +ov: F.Over(B.Work{{cells, done, todo, sold, wrong, lost}})) -> {fate(PCL%"todo")}:
  match y todo:
    case True{{}} todo:
      (True{{}}, D.drip_end(0n, {allp}, parts, feeds, B.Pour{{levels, coal, sand, B.Work{{cells, done, todo, sold, wrong, lost}}}}, now, fault, eo, es, h, ov))
    case False{{}} Nil{{}}:
      calm_close({allp}, {ctx}, levels, coal, sand, now, fault, cells, done, sold, wrong, lost, {fx}, night(n, b, i, o, k, ps, js, xs, parts, cells, done, sold, wrong, lost, mi, pins, h))
    case False{{}} Con{{+a, +rest}}:
      (True{{}}, (True{{}}, D.broken(fault, lost || wrong, D.over_more(lost || wrong, ov))))

def round_end({ALLP}, {CTX}, pp: B.Pour, +now: Nat, +fault: Bool, {FX}, h: Tu.Rounds(n, b, i, o, k, ps, js, xs, parts, B.work_of(pp)), +ov: F.Over(B.work_of(pp))) -> {fate("B.close(pp, now, fault)")}:
  match pp:
    case B.Pour{{+levels, +coal, +sand, B.Work{{+cells, +done, +todo, +sold, +wrong, +lost}}}}:
      (y, k0) = h
      round_close(y, {allp}, {ctx}, levels, coal, sand, now, fault, cells, done, todo, sold, wrong, lost, {fx}, k0, ov)

def round_end2({ALLP}, {CTX}, +pp: B.Pour, +now: Nat, +fault: Bool, {FX}, h: M.Both(Tu.Rounds(n, b, i, o, k, ps, js, xs, parts, B.work_of(pp)), F.Over(B.work_of(pp)))) -> {fate("B.close(pp, now, fault)")}:
  (a, c) = h
  round_end({allp}, {ctx}, pp, now, fault, {fx}, a, c)

# ---- The bill at the start of the round ----

def rejoin(+g: Y.Side, xs: +List<B.Cell>, +i: Nat) -> T.Le(Y.tot(g, xs), Nat.add(Y.cwm(g, List.get(&2, B.Cell, xs, i)), Y.ex(g, xs, i))):
  match xs i:
    case Nil{{}} _:
      {{==}}
    case Con{{+x, +t}} 0n:
      A.le_refl(Nat.add(Y.cw(g, x), Y.tot(g, t)))
    case Con{{+x, +t}} 1n+i:
      T.lin(T.Claim{{T.Plus{{T.V{{1n}}, T.V{{3n}}}}, T.Plus{{T.V{{0n}}, T.Plus{{T.V{{1n}}, T.V{{2n}}}}}}}}, [T.Claim{{T.V{{3n}}, T.Plus{{T.V{{0n}}, T.V{{2n}}}}}}],
        [Y.cwm(g, List.get(&2, B.Cell, t, i)), Y.cw(g, x), Y.ex(g, t, i), Y.tot(g, t)], (rejoin(g, t, i), Unit{{}}), {{==}})

def owed_begin(+b: Nat, +i: Nat, {PARTS}, +w: B.Work, +tt: Nat, +c0: Nat, +ex: Nat, +tu: Nat, +h: T.Le(Y.bud(U.sil(), parts, None{{}}, w), Nat.add(tt, tu)), +j: T.Le(tt, Nat.add(c0, ex)), +eb: {{b == Nat.add(ex, tu) : Nat}}, +l: T.Le(c0, P.load(i, w)), +d: {{V.done_of(w) == Nil{{}} : +List<Nat>}}) -> P.Owed(b, i, parts, w):
  %Equal.sym(Nat, V.cnt(V.done_of(w), i), 0n, H.cnt_none(w, i, d)) : T.Le(Nat.add(Y.bud(U.sil(), parts, None{{}}, w), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), _)), Nat.add(b, P.load(i, w)))
  %Equal.sym(Nat, b, Nat.add(ex, tu), eb) : T.Le(Nat.add(Y.bud(U.sil(), parts, None{{}}, w), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), 0n)), Nat.add(_, P.load(i, w)))
  T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.Plus{{T.Plus{{T.V{{2n}}, T.V{{3n}}}}, T.V{{4n}}}}}}, [T.Claim{{T.V{{0n}}, T.Plus{{T.V{{5n}}, T.V{{3n}}}}}}, T.Claim{{T.V{{5n}}, T.Plus{{T.V{{6n}}, T.V{{2n}}}}}}, T.Claim{{T.V{{6n}}, T.V{{4n}}}}, T.Claim{{T.V{{1n}}, T.K{{0n}}}}],
    [Y.bud(U.sil(), parts, None{{}}, w), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), 0n), ex, tu, P.load(i, w), tt, c0], (h, (j, (l, (A.le_of_eq(Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), 0n), 0n, A.mul_zero(Y.oven_on(List.get(&2, B.Part, parts, i)))), Unit{{}})))), {{==}})

def wake({"+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, "+WH}, {PARTS}, +w: B.Work, +tt: Nat, +c0: Nat, +ex: Nat, +tu: Nat, h: Eve({ps_}, parts, w), +pay: T.Le(Y.bud(U.sil(), parts, None{{}}, w), Nat.add(tt, tu)), +j: T.Le(tt, Nat.add(c0, ex)), +eb: {{b == Nat.add(ex, tu) : Nat}}, +snd: T.Le(Y.bud(U.bad(), parts, None{{}}, w), 0n)) -> St.Quiet(n, b, i, o, k, ps, js, xs, parts, w):
  (h0, le) = h
  (h1, d) = h0
  (h1, (owed_begin(b, i, parts, w, tt, c0, ex, tu, pay, j, eb, le, d), snd))

def was_enough(+p: Nat, +t: Nat, +u: Nat, +v: Nat, +tt: Nat, +ex: Nat, +c0: Nat, +h: T.Le(Nat.add(tt, u), p), +j: T.Le(Nat.add(c0, ex), t)) -> T.Le(Nat.add(Nat.add(ex, u), c0), Nat.add(p, Nat.add(t, v))):
  T.lin(T.Claim{{T.Plus{{T.Plus{{T.V{{5n}}, T.V{{1n}}}}, T.V{{6n}}}}, T.Plus{{T.V{{2n}}, T.Plus{{T.V{{0n}}, T.V{{3n}}}}}}}}, [T.Claim{{T.Plus{{T.V{{4n}}, T.V{{1n}}}}, T.V{{2n}}}}, T.Claim{{T.Plus{{T.V{{6n}}, T.V{{5n}}}}, T.V{{0n}}}}], [t, u, p, v, tt, ex, c0], (h, (j, Unit{{}})), {{==}})
'''
P0="B.Pour{Nil{}, 0n, 0n, "+WB+"}"
def fate2(): return f"Fate(n, z, p, {SP}, Y.held(U.sil(), {LV}), {C0}, B.report({LV}), B.step({LV}))"
ST="B.State{cells, order, levels, clock, warm, fault}"
CELLS="+cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool"
cl_="cells, order, levels, clock, warm, fault"
T0="Nat.add(Y.tot(U.%s(), cells), Y.turns(%s, parts, order))"
day+=f'''
# ---- A quiet tick ----

def day({ALLP}, +n: Nat, +z: Nat, +p: Nat, {PARTS}, +feeds: +List<B.Feed>, {CELLS}, +cl: Y.Clean(feeds), +bad: T.Le(Y.cells_held(U.bad(), parts, 0n, {ST}), 0n),
  +most: T.Le(Y.cells_held(Y.Side{{M.Nominal{{}}, Y.OfTurn{{}}}}, parts, 1n, {ST}), p), +fr: {FR}, +eo: {MOUTH}, +es: {SINK}, +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +ho: U.Hidden(o, parts), +fo: Yes(X.unfed(feeds, o)), +hp: {SPARE}, +hu: St.Hush(n, o, k, ps, js, xs, parts, {WB})) -> {fate2()}:
  +t = {{B.tick_of(B.later(clock), warm) : B.Tick}}
  +p1 = {{B.pour(feeds, parts, t, levels, {P0}) : B.Pour}}
  +w2 = {{B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, B.work_of(p1)) : B.Work}}
  +ev = {{pour_eve(feeds, n, i, o, k, ps, js, xs, {C0}, parts, t, levels, {P0}, ho, mi, pins, fo, ((hu, {{==}}), A.le_refl({C0}))) : Eve(n, i, o, k, ps, js, xs, {C0}, parts, B.work_of(p1))}}
  +pay = {{H.pour_bud(parts, p1, {T0%("sil","1n")}, Y.feeds_ok(feeds, U.sil(), parts, t, levels, {P0}, {T0%("sil","1n")}, cl, Y.begin_ok(U.sil(), parts, cells, order))) : T.Le(Y.bud(U.sil(), parts, None{{}}, B.work_of(p1)), {T0%("sil","1n")})}}
  +snd = {{Y.poured_bad(M.Nominal{{}}, parts, p1, {T0%("bad","0n")}, bad, Y.feeds_ok(feeds, U.bad(), parts, t, levels, {P0}, {T0%("bad","0n")}, cl, Y.begin_ok(U.bad(), parts, cells, order))) : T.Le(Y.bud(U.bad(), parts, None{{}}, B.work_of(p1)), 0n)}}
  round_end2({allp}, n, z, p, {B0}, Y.held(U.sil(), {LV}), {C0}, parts, feeds, B.ran(parts, t, p1), B.later(clock), fault, fr, eo, es, mi, pins, fo, hp,
    was_enough(p, Y.tot(U.sil(), cells), Y.turns(1n, parts, order), Y.turns(0n, parts, order), Y.tot(Y.Side{{M.Nominal{{}}, Y.OfTurn{{}}}}, cells), Y.ex(U.sil(), cells, i), {C0}, most, Y.parted(U.sil(), cells, i)),
    (%Equal.sym(B.Work, B.work_of(B.ran(parts, t, p1)), w2, D.ran_work(parts, t, p1)) : M.Both(Tu.Rounds(n, {B0}, i, o, k, ps, js, xs, parts, _), F.Over(_))
      Tu.run_calm(Nat.mul(4n, List.length(&2, B.Part, parts)), n, {B0}, i, o, k, ps, js, xs, rot, ud, v, parts, t, fr, eo, es, B.work_of(p1),
        wake(n, {B0}, i, o, k, ps, js, xs, parts, B.work_of(p1), Y.tot(U.sil(), cells), {C0}, Y.ex(U.sil(), cells, i), Y.turns(1n, parts, order), ev, pay, rejoin(U.sil(), cells, i), {{==}}, snd))))

def Fixed({ALLP}, {PARTS}) -> Data:
  M.Both(M.Both(M.Both(Yes(R.mated(js, i)), G.Pins(js, k, parts)), U.Hidden(o, parts)), {MOUTH})

def frame_fixed({ALLP}, {PARTS}, f: {FR}) -> Fixed({allp}, parts):
  (f1, f2) = f
  (f3, eo) = f1
  (mi, ho) = f3
  (f5, f6) = f2
  (f7, f8) = f5
  (pins, pl) = f8
  (((mi, pins), ho), eo)

def day_go({ALLP}, +n: Nat, +z: Nat, +p: Nat, {PARTS}, +feeds: +List<B.Feed>, {CELLS}, g1: M.Both(Y.Geared(M.Nominal{{}}, parts), Y.Clean(feeds)), g2: M.Both(T.Le(Y.cells_held(U.bad(), parts, 0n, {ST}), 0n), T.Le(Y.cells_held(Y.Side{{M.Nominal{{}}, Y.OfTurn{{}}}}, parts, 1n, {ST}), p)),
  +fr: {FR}, es: {SINK}, fo: Yes(X.unfed(feeds, o)), hp: {SPARE}, hu: St.Hush(n, o, k, ps, js, xs, parts, {WB}), fx: Fixed({allp}, parts)) -> {fate2()}:
  (gd, cl) = g1
  (bad, most) = g2
  (x1, eo) = fx
  (x2, ho) = x1
  (mi, pins) = x2
  day({allp}, n, z, p, parts, feeds, {cl_}, cl, bad, most, fr, eo, es, mi, pins, ho, fo, hp, hu)

def one_day(+n: Nat, +z: Nat, +p: Nat, s: X.Spots, x: B.Live, g: Y.Good(M.Nominal{{}}, p, x), h: Rest(n, z, p, s, x)) -> Fate(n, z, p, s, Y.held(U.sil(), x), kept(s, x), B.report(x), B.step(x)):
  match s x:
    {MS}
      (g1, g2) = g
      (h1, h2) = h
      (h3, fo) = h1
      (+fr, es) = h3
      (hp, hu) = h2
      day_go({allp}, n, z, p, parts, feeds, {cl_}, g1, g2, fr, es, fo, hp, hu, frame_fixed({allp}, parts, fr))

# ---- All ticks ----

def Ages1(b: Bool, +t: Nat, +z: Nat, +s: X.Spots, +x: B.Live) -> Data:
  match b:
    case True{{}}:
      D.FaultDay(x)
    case False{{}}:
      T.Le(Nat.add(Nat.mul(Y.made_s(t, x), 40n), kept(s, x)), Nat.add(Nat.mul(t, z), Y.held(U.sil(), x)))

# A fault some day, or at most z a tick in t ticks.
def Ages(+t: Nat, +z: Nat, +s: X.Spots, +x: B.Live) -> Data:
  Sigma<&2, &2, Bool, b => Ages1(b, t, z, s, x)>

def ages_step(b: Bool, +t: Nat, +z: Nat, +s: X.Spots, +x: B.Live, +ev: Even(z, Y.held(U.sil(), x), kept(s, x), B.report(x), s, B.step(x)), h: Ages1(b, t, z, s, B.step(x))) -> Ages(1n+t, z, s, x):
  match b:
    case True{{}}:
      (True{{}}, D.day_later(x, h))
    case False{{}}:
      (False{{}}, T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.V{{7n}}}}, T.Plus{{T.Plus{{T.V{{1n}}, T.V{{2n}}}}, T.V{{3n}}}}}},
        [T.Claim{{T.V{{0n}}, T.Plus{{T.V{{4n}}, T.V{{5n}}}}}},
         T.Claim{{T.Plus{{T.Plus{{T.V{{4n}}, T.V{{6n}}}}, T.V{{7n}}}}, T.Plus{{T.Plus{{T.V{{1n}}, T.V{{3n}}}}, T.V{{8n}}}}}},
         T.Claim{{T.Plus{{T.V{{5n}}, T.V{{8n}}}}, T.Plus{{T.V{{2n}}, T.V{{6n}}}}}}],
        [Nat.mul(Nat.add(B.silicon(x), Y.made_s(t, B.step(x))), 40n), z, Nat.mul(t, z), Y.held(U.sil(), x), Nat.mul(B.silicon(x), 40n), Nat.mul(Y.made_s(t, B.step(x)), 40n), Y.held(U.sil(), B.step(x)), kept(s, x), kept(s, B.step(x))],
        (Y.split_le(B.silicon(x), Y.made_s(t, B.step(x)), 40n), (ev, (h, Unit{{}}))), {{==}}))

def ages_next(+t: Nat, +z: Nat, +s: X.Spots, +x: B.Live, +ev: Even(z, Y.held(U.sil(), x), kept(s, x), B.report(x), s, B.step(x)), h: Ages(t, z, s, B.step(x))) -> Ages(1n+t, z, s, x):
  (b, k) = h
  ages_step(b, t, z, s, x, ev, k)

def ages_go(b: Bool, +t: Nat, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +x: B.Live, h: Fate1(b, n, z, p, s, Y.held(U.sil(), x), kept(s, x), B.report(x), B.step(x)), next: Rest(1n+n, z, p, s, B.step(x)) -> Ages(t, z, s, B.step(x))) -> Ages(1n+t, z, s, x):
  match b:
    case True{{}}:
      (True{{}}, D.day_later(x, D.drip_ends(29n, 1n, s, B.step(x), {{==}}, h)))
    case False{{}}:
      (r, ev) = h
      ages_next(t, z, s, x, ev, next(r))

def ages_run(+t: Nat, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +x: B.Live, h: Fate(n, z, p, s, Y.held(U.sil(), x), kept(s, x), B.report(x), B.step(x)), next: Rest(1n+n, z, p, s, B.step(x)) -> Ages(t, z, s, B.step(x))) -> Ages(1n+t, z, s, x):
  (b, k) = h
  ages_go(b, t, n, z, p, s, x, k, next)

def kept_held(s: X.Spots, x: B.Live) -> T.Le(kept(s, x), Y.held(U.sil(), x)):
  match s x:
    {MS}
      T.lin(T.Claim{{T.V{{0n}}, T.Plus{{T.V{{2n}}, T.V{{3n}}}}}}, [T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.V{{2n}}}}], [{C0}, Y.ex(U.sil(), cells, i), Y.tot(U.sil(), cells), Y.turns(0n, parts, order)], (Y.parted(U.sil(), cells, i), Unit{{}}), {{==}})

def ages(t: Nat, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +x: B.Live, +g: Y.Good(M.Nominal{{}}, p, x), h: Rest(n, z, p, s, x)) -> Ages(t, z, s, x):
  match t:
    case 0n:
      (False{{}}, kept_held(s, x))
    case 1n++u:
      ages_run(u, n, z, p, s, x, one_day(n, z, p, s, x, g, h), r => ages(u, 1n+n, z, p, s, B.step(x), Y.step_good(M.Nominal{{}}, p, x, g), r))

def ages_plain(b: Bool, +t: Nat, +z: Nat, +s: X.Spots, +x: B.Live, h: Ages1(b, t, z, s, x)) -> H.Ages1(b, t, z, x):
  match b:
    case True{{}}:
      h
    case False{{}}:
      A.le_trans(Nat.mul(Y.made_s(t, x), 40n), Nat.add(Nat.mul(Y.made_s(t, x), 40n), kept(s, x)), Nat.add(Nat.mul(t, z), Y.held(U.sil(), x)), A.le_add_r(Nat.mul(Y.made_s(t, x), 40n), kept(s, x)), h)

def aged(+t: Nat, +z: Nat, +s: X.Spots, +x: B.Live, h: Ages(t, z, s, x)) -> H.Ages(t, z, x):
  (+b, k) = h
  (b, ages_plain(b, t, z, s, x, k))
'''
open("model/TapDay.bend","w").write(day)
