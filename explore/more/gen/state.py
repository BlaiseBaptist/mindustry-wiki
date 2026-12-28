import sys; sys.path.insert(0,'explore/more/gen')
from lib import *
s='''import Base
import ./Arith.bend as A
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./SixByFourCoal.bend as Co
import ./SixByFourHalf.bend as Ha
import ./SixByFourPlant.bend as Pl
import ./SixByFourSand.bend as Sa
import ./Timing.bend as T

# The state of the 6x4 print in the middle of a tick, and all that holds there
# (explore/more/SIXBYFOUR.md). a, d: the smelters 0 and 3, beside the silicon belts
# 6 and 9. c, e: 7 and 8, behind them.

'''
s+=rec("Pot","Pot","p",[("coal","Nat"),("sand","Nat"),("made","Nat"),("prog","U32"),("turn","Nat"),("left","Nat"),("todo","Nat"),("did","Nat")],
"# A smelter. left: at least that many more steps before the one that ends its craft.\n# todo: 1 until its update in this tick. did: 1 if it worked then.\n")
s+=rec("Strip","Strip","s",[("load","M.Load"),("low","U32"),("nap","Nat"),("due","Dr.Due"),("todo","Nat")],"# A belt, the deadlines of its items, and whether its update is to come.\n")
s+=rec("Ends","Ends","n",[("two","Nat"),("take2","M.Item"),("turn2","Nat"),("todo2","Nat"),("out","Nat"),("take11","M.Item"),("turn11","Nat"),("count","Nat"),("had","Bool"),("todo11","Nat")],
"# The two ends of the sand's bridge: the sand in 2 and in 11.\n")
zf=[(x,"Pot") for x in "adce"]+[("f4","B.Sides"),("f5","B.Sides"),("coal","Strip"),("west","Strip"),("east","Strip"),("ends","Ends"),("n12","Nat"),("n13","Nat"),("fw","Ha.From"),("fe","Ha.From"),("done","+List<Nat>"),("sold","Nat")]
s+=rec("Z","Z","z",zf,"# The print. west, east: belts 6 and 9; fw, fe: who their last item is from.\n")
ef=[("t","M.Timing"),("l","B.Luck"),("now","Nat"),("warm","Bool"),("m","Nat"),("owed","Nat"),("ac","Nat"),("hc","Nat"),("as_","Nat"),("hs","Nat"),("h0","Nat"),("pa","U32"),("pd","U32"),("pc","U32"),("pe","U32"),("o","U32"),("g","U32"),("sg","U32"),("mg","U32"),("v","Nat"),("u","Nat")]
s+=rec("Env","Env","e",ef,"# What stays the same in a tick. ac, as_: what the print held before it, hc, hs: the feeds' credit after\n# them, h0: the silicon at its start, p..: the progress then. o, g, sg, mg: a belt's end, the gaps and its middle as variables,\n# v, u: a step of belt 1 and of the others.\n")
s+='''def e_k(+e: Env) -> B.Tick:
  B.tick_of(e_now(e), e_warm(e))

def smelt(+p: Pot) -> B.Cell:
  B.Smelt{p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p)}

def flips(f: B.Sides) -> B.Cell:
  match f:
    case B.Sides{e, n, w, s}:
      B.Flips{e, n, w, s}

def belt(+s: Strip) -> B.Cell:
  B.Belt{s_load(s), s_low(s), s_nap(s)}

def bare(+n: Nat) -> B.Cell:
  B.Belt{M.Empty{}, M.one(), n}

def two(+n: Ends) -> B.Cell:
  B.Stock{n_two(n), 0n, 0n, n_take2(n), n_turn2(n), Nil{}, 0n, False{}}

def far(+n: Ends) -> B.Cell:
  B.Stock{n_out(n), 0n, 0n, n_take11(n), n_turn11(n), Nil{}, n_count(n), n_had(n)}

def board(+x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +f4: B.Sides, +f5: B.Sides, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell) -> +List<B.Cell>:
  [x0, x1, x2, x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}]

def cells(+z: Z) -> +List<B.Cell>:
  board(smelt(z_a(z)), belt(z_coal(z)), two(z_ends(z)), smelt(z_d(z)), z_f4(z), z_f5(z), belt(z_west(z)), smelt(z_c(z)), smelt(z_e(z)), belt(z_east(z)), far(z_ends(z)), bare(z_n12(z)), bare(z_n13(z)))

def work_at(+z: Z, +todo: +List<Nat>) -> B.Work:
  B.Work{cells(z), z_done(z), todo, z_sold(z), False{}, False{}}

def plan(+e: Env) -> +List<B.Part>:
  Pl.of_luck(e_t(e), e_l(e))

# ---- What is counted ----

def four(+x: Nat, +y: Nat, +v: Nat, +w: Nat) -> Nat:
  Nat.add(x, Nat.add(y, Nat.add(v, w)))

def works(+z: Z) -> Nat:
  four(p_did(z_a(z)), p_did(z_d(z)), p_did(z_c(z)), p_did(z_e(z)))

def todos(+z: Z) -> Nat:
  four(p_todo(z_a(z)), p_todo(z_d(z)), p_todo(z_c(z)), p_todo(z_e(z)))

def lefts(+z: Z) -> Nat:
  four(p_left(z_a(z)), p_left(z_d(z)), p_left(z_c(z)), p_left(z_e(z)))

def coals(+z: Z) -> Nat:
  Nat.add(four(p_coal(z_a(z)), p_coal(z_d(z)), p_coal(z_c(z)), p_coal(z_e(z))), Dr.many(s_due(z_coal(z))))

def sands(+z: Z) -> Nat:
  Nat.add(four(p_sand(z_a(z)), p_sand(z_d(z)), p_sand(z_c(z)), p_sand(z_e(z))), Nat.add(n_two(z_ends(z)), n_out(z_ends(z))))

def coal_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(40n, coals(z)), lefts(z))

def sand_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(20n, sands(z)), lefts(z))

def silicon(+z: Z) -> Nat:
  Nat.add(four(p_made(z_a(z)), p_made(z_d(z)), p_made(z_c(z)), p_made(z_e(z))), Nat.add(Dr.many(s_due(z_west(z))), Nat.add(Dr.many(s_due(z_east(z))), z_sold(z))))

# ---- What holds ----

# Its progress is what it was, or a step more.
def Shift(+t: M.Timing, +todo: Nat, +did: Nat, +p0: U32, +p: U32) -> Data:
  Co.OneOf(M.Both({did == 0n : Nat}, {p0 == p : U32}), M.Both({did == 1n : Nat}, M.Both({todo == 0n : Nat}, {p == T.pace(t, p0) : U32})))

'''
s+=conj("PotOk","pot","+t: M.Timing, +p0: U32, +p: Pot",[("coal","T.Le(p_coal(p), 10n)"),("sand","T.Le(p_sand(p), 10n)"),("craft","Cr.Craft(t, p_left(p), p_prog(p))"),("shift","Shift(t, p_todo(p), p_did(p), p0, p_prog(p))"),("few","T.Le(p_todo(p), 1n)")])
s+=conj("Lane","lane","+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip",[("row","Dr.Row(o, v, c, it, s_due(s), s_load(s))"),("tall","T.Le(Dr.rear(s_due(s)), 1n+Dr.roof(Dr.many(s_due(s)), j, c))"),("nap","Co.OneOf({Dr.many(s_due(s)) == 0n : Nat}, {s_nap(s) == 0n : Nat})"),("few","T.Le(s_todo(s), 1n)")])
s+='''# Every smelter that was updated worked, or the print is short of an item.
def Stall(+u: Nat, +did: Nat, +cx: Nat, +sx: Nat) -> Data:
  Co.OneOf(T.Le(4n, Nat.add(u, did)), Co.OneOf(T.Le(cx, 1476n), T.Le(sx, 1176n)))

# In the first tick there is no power.
def Heat(+warm: Bool, +had: Bool, +sx: Nat, +k: Nat, +c: Nat) -> Data:
  Co.OneOf(M.Both({warm == True{} : Bool}, {had == True{} : Bool}), M.Both({warm == False{} : Bool}, M.Both(T.Le(sx, 1176n), M.Both(T.Le(k, 9n), {c == 0n : Nat}))))

# Is the start of a silicon belt free? low is what it was at the belt's last update.
def Low(+o: U32, +g: U32, +u: Nat, +w: Ha.From, +low: U32, +r: Nat) -> Data:
  Co.OneOf(Dr.Near(o, low, Nat.mul(r, u)), Co.OneOf(M.Both({w == Ha.Side{} : Ha.From}, T.Le(T.val(g), T.val(low))), T.Le(18n, r)))

'''
s+=conj("Wing","wing","+e: Env, +x: Pot, +y: Pot, +s: Strip, +w: Ha.From",[("lane","Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, s)"),("low","Low(e_o(e), e_g(e), e_u(e), w, s_low(s), Dr.rear(s_due(s)))"),("free","{p_made(y) == 0n : Nat}"),
 ("half","Ha.Half(p_made(x), w, Dr.rear(s_due(s)), p_left(x), p_left(y), p_todo(x), p_todo(y), s_todo(s), p_todo(x), e_now(e))")],"# A silicon belt with the smelter beside it (x) and the one behind it (y).\n")
s+='''# Under Nominal: no work is lost.
def Kept(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(Nat.add(h0, Nat.add(did, left)), Nat.add(Nat.mul(40n, si), 156n))

# ---- The order ----

def known(k: Nat) -> Bool:
  match k:
    case 4n:
      False{}
    case 5n:
      False{}
    case 10n:
      False{}
    case 16n+o:
      False{}
    case o:
      True{}

def nods(+n: Nat) -> Nat:
  M.ones(Nat.is_eq(n, 60n))

def dozing(+n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat) -> Nat:
  Nat.add(nods(n1), Nat.add(nods(n6), Nat.add(nods(n9), Nat.add(nods(n12), nods(n13)))))

# Block k is to be updated u more times in this tick, and it was, or it sleeps.
def Listed(+todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +u: Nat, +nod: Nat) -> Data:
  M.Both({Or.tally(todo, k) == u : Nat}, {Nat.add(u, Nat.add(Or.tally(done, k), nod)) == 1n : Nat})

'''
US=["ua","u3","uc","ue","u2","u11"]; NS=["n1","n6","n9","n12","n13"]; ZS=["z1","z6","z9"]
KU={0:"ua",3:"u3",7:"uc",8:"ue",2:"u2",11:"u11",1:"z1",6:"z6",9:"z9"}; KN={1:"n1",6:"n6",9:"n9",12:"n12",13:"n13"}
OV=US+ZS+NS
OA="+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, "+", ".join(f"+{v}: Nat" for v in OV)
ords=[(f"k{k}",f"Listed(todo, done, {k}n, {u}, {'nods('+KN[k]+')' if k in KN else '0n'})") for k,u in KU.items()]+[("todo","Or.All(~known, todo)"),("done","Or.All(~known, done)"),
 ("len","T.Le(Nat.add(M.len(todo), Nat.add(M.len(done), dozing(n1, n6, n9, n12, n13))), 13n)"),("fuel","T.Le(Nat.add(dozing(n1, n6, n9, n12, n13), Nat.mul(2n, M.len(todo))), n)")]
s+=conj("Ord","ord",OA,ords,"# The update list: every block once, or it was updated, or it sleeps. n visits are enough.\n")
facts=[(x,f"PotOk(e_t(e), e_p{x}(e), z_{x}(z))") for x in "adce"]+[
 ("stall","Stall(todos(z), works(z), coal_x(z), sand_x(z))"),
 ("heat","Heat(e_warm(e), n_had(z_ends(z)), sand_x(z), n_out(z_ends(z)), n_count(z_ends(z)))"),
 ("lane","Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z))"),
 ("coal","Co.Going(e_m(e), e_owed(e), Nat.mul(e_m(e), 40n), 40n, 1676n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(7n, s_todo(z_coal(z))), Dr.rear(s_due(z_coal(z))))"),
 ("sand","Sa.Going(e_m(e), e_owed(e), e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), n_two(z_ends(z)), n_out(z_ends(z)), n_count(z_ends(z)), n_todo2(z_ends(z)), n_todo11(z_ends(z)))"),
 ("west","Wing(e, z_a(z), z_c(z), z_west(z), z_fw(z))"),("east","Wing(e, z_d(z), z_e(z), z_east(z), z_fe(z))"),
 ("kept","Kept(e_t(e), e_h0(e), works(z), lefts(z), silicon(z))"),("ord","Ord(n, todo, z_done(z), p_todo(z_a(z)), p_todo(z_d(z)), p_todo(z_c(z)), p_todo(z_e(z)), n_todo2(z_ends(z)), n_todo11(z_ends(z)), s_todo(z_coal(z)), s_todo(z_west(z)), s_todo(z_east(z)), s_nap(z_coal(z)), s_nap(z_west(z)), s_nap(z_east(z)), z_n12(z), z_n13(z))")]
s+=conj("Facts","facts","+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>",facts,"# All that holds before every visit of a tick, with n visits enough for the rest.\n")
gear=[("fast","Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n)"),("wide","Dr.Wide(e_o(e), e_v(e), 5n, 12n)"),("slow","Dr.Speed(e_o(e), e_g(e), 18790482, e_u(e), 12n)"),("broad","Dr.Wide(e_o(e), e_u(e), 12n, 28n)"),
 ("back","T.Le(Nat.add(Nat.mul(17n, e_u(e)), T.val(e_g(e))), T.val(e_o(e)))"),("side","T.Le(Nat.add(Nat.mul(8n, e_u(e)), 1n+T.val(e_sg(e))), T.val(e_o(e)))"),("mid","T.Le(T.val(e_o(e)), Nat.add(Nat.mul(15n, e_u(e)), T.val(e_mg(e))))"),("sgap","{M.side_gap() == e_sg(e) : U32}"),("mgap","{M.middle() == e_mg(e) : U32}"),
 ("clock","T.Le(e_now(e), 19n)"),("one","T.Le(1n, e_m(e))"),("asked","T.Le(e_owed(e), Nat.mul(4n, e_m(e)))")]
s+=conj("Gear","gear","+e: Env",gear,"# The speeds of the belts, where they are open (SixByFourBelts.bend), and what is asked.\n")
s+='''def Holds(+e: Env, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Z, +z => Sigma<&2, &2, +List<Nat>, +todo => M.Both({w == work_at(z, todo) : B.Work}, M.Both(Gear(e), Facts(e, n, z, todo)))>>

# ---- Flip bits ----

def GateBits(+d: B.Cell) -> Data:
  Sigma<&2, &2, B.Sides, +f => {flips(f) == d : B.Cell}>

def gate_bits(+n: B.Four, d: B.Cell, +s: Mo.Sound(Some{Pl.under(n)}, Some{d})) -> GateBits(d):
  match d:
    case B.Flips{+e, +n1, +w, +s1}:
      (B.Sides{e, n1, w, s1}, {==})
'''
for c,k in (("Belt",3),("Smelt",5),("Held",7),("Lanes",5),("Stock",8),("Lift",3),("Tray",6)):
    v=", ".join(f"+y{i}" for i in range(k)); w=v.replace("+","")
    s+=f"    case B.{c}{{{v}}}:\n      Empty.absurd(GateBits(B.{c}{{{w}}}), s)\n"
s+='''    case B.Still{}:
      Empty.absurd(GateBits(B.Still{}), s)

# The first cell of a list with other flip bits.
def Head(+p: B.Part, +ps: +List<B.Part>, +c: B.Cell, +cs: +List<B.Cell>, +ds: +List<B.Cell>) -> Data:
  Sigma<&2, &2, B.Cell, +d => Sigma<&2, &2, +List<B.Cell>, +es => M.Both({Con{d, es} == ds : +List<B.Cell>}, M.Both(Mo.Alike(p, c, d), Mo.Flipped(ps, cs, es)))>>

def head(+p: B.Part, +ps: +List<B.Part>, +c: B.Cell, +cs: +List<B.Cell>, ds: +List<B.Cell>, a: Mo.Flipped(Con{p, ps}, Con{c, cs}, ds)) -> Head(p, ps, c, cs, ds):
  match ds:
    case Nil{}:
      Empty.absurd(Head(p, ps, c, cs, Nil{}), a)
    case Con{+d, +es}:
      (d, (es, ({==}, a)))

'''
# turned: generic over R
P=[("oven(t, a)","x0"),("B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}","x1"),("receiver(s)","x2"),("oven(t, d)","x3"),("under(gate_four())","flips(f4)"),("under(gate_five())","flips(f5)"),
("B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}","x6"),("oven(t, c)","x7"),("oven(t, e)","x8"),("B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}","x9"),("B.Fixed{}","B.Still{}"),("sender(z)","x11"),
("B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}","x12"),("B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}","x13"),("B.Sink{}","B.Still{}"),("B.Sink{}","B.Still{}")]
import re
P=[(re.sub(r"\b(oven|receiver|sender|under|gate_four|gate_five)\(",r"Pl.\1(",p),c) for p,c in P]
way=", ".join(f"+{v}: +List<B.Way>" for v in "adcesz")
cv=[c for _,c in P if re.fullmatch(r"x\d+",c)]
A=f"+t: M.Timing, {way}, "+", ".join(f"+{c}: B.Cell" for c in cv)+", +f4: B.Sides, +f5: B.Sides"
AV="t, a, d, c, e, s, z, "+", ".join(cv)+", f4, f5"
def cl(k,g4="g4",g5="g5"): return "["+", ".join(c.replace("f4",g4).replace("f5",g5) for _,c in P[k:])+"]"
def pl(k): return "["+", ".join(p for p,_ in P[k:])+"]"
def out(k):
    if k<=4: return f"Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {{{cl(k)} == ds : +List<B.Cell>}}>>"
    if k==5: return f"Sigma<&2, &2, B.Sides, +g5 => {{{cl(k)} == ds : +List<B.Cell>}}>"
    return f"{{{cl(k)} == ds : +List<B.Cell>}}"
s+=f"def turned_16({A}, +ds: +List<B.Cell>, fl: Mo.Flipped([], [], ds)) -> {{Nil{{}} == ds : +List<B.Cell>}}:\n  fl\n\n"
def body(k,gs):
    n=len(gs)
    return tup(gs+["%i : {"+"Con{_, "+cl(k+1)+"} == ds : +List<B.Cell>}\n    %j : {Con{"+P[k][1].replace("f4","g4").replace("f5","g5")+", _} == ds : +List<B.Cell>}\n    h"])
for k in range(15,-1,-1):
    p,c=P[k]; gate=k in(4,5); g="g4" if k==4 else "g5"
    H=f"Head({p}, {pl(k+1)}, {c}, {cl(k+1,'f4','f5')}, ds)"
    inner=out(k+1).replace("== ds","== es")
    gs=[] if k>5 else (["g5"] if k==5 else ["g4","g5"])
    innergs=[] if k+1>5 else (["g5"] if k+1==5 else ["g4","g5"])
    target=(c.replace("f4","g4").replace("f5","g5"))
    # join
    gp=f"gb: GateBits(y)" if gate else f"+i: {{{c} == y : B.Cell}}"
    s+=f"def join_{k}({A}, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {{Con{{y, es}} == ds : +List<B.Cell>}}, {gp}, r: {inner}) -> {out(k)}:\n"
    if gate: s+=f"  (+{g}, i0) = gb\n"
    if innergs==["g5"]: s+="  (+g5, j0) = r\n"+("  +i = i0\n" if gate else "")+"  +j = j0\n"
    elif innergs==["g4","g5"]: s+="  (+g4, r1) = r\n  (+g5, j0) = r1\n  +j = j0\n"
    else: s+=("  +j = r\n  +i = i0\n" if gate else "  +j = r\n")
    # goal: [target, tail] == ds, h: y<>es==ds, i: target==y, j: tail==es. rewrite: %Equal.sym(..): replace
    s+="  "+tup(gs+[f"cons_eq({target}, y, {cl(k+1)}, es, ds, i, j, h)"])+"\n\n"
    one=f"gate_bits(Pl.gate_{'four' if k==4 else 'five'}(), y, M.snd(Mo.Sound(Some{{{p}}}, Some{{{c}}}), Mo.Sound(Some{{{p}}}, Some{{y}}), al))" if gate else "al"
    s+=f"def open_{k}({A}, +ds: +List<B.Cell>, x: {H}) -> {out(k)}:\n  (+y, u1) = x\n  (+es, u2) = u1\n  (h, u3) = u2\n  (al, fl) = u3\n  join_{k}({AV}, ds, y, es, h, {one}, turned_{k+1}({AV}, es, fl))\n\n"
    s+=f"def turned_{k}({A}, +ds: +List<B.Cell>, fl: Mo.Flipped({pl(k)}, {cl(k,'f4','f5')}, ds)) -> {out(k)}:\n  open_{k}({AV}, ds, head({p}, {pl(k+1)}, {c}, {cl(k+1,'f4','f5')}, ds, fl))\n\n"
ce='''def cons_eq(+c: B.Cell, +d: B.Cell, +cs: +List<B.Cell>, +es: +List<B.Cell>, +ds: +List<B.Cell>, +i: {c == d : B.Cell}, +j: {cs == es : +List<B.Cell>}, +h: {Con{d, es} == ds : +List<B.Cell>}) -> {Con{c, cs} == ds : +List<B.Cell>}:
  %Equal.sym(B.Cell, c, d, i) : {Con{_, cs} == ds : +List<B.Cell>}
  %Equal.sym(+List<B.Cell>, cs, es, j) : {Con{d, _} == ds : +List<B.Cell>}
  h

'''
s=s.replace("def turned_16(",ce+"def turned_16(",1)
bd="board("+", ".join(["x0","x1","x2","x3","G4","G5","x6","x7","x8","x9","x11","x12","x13"])+")"
s+=f'''# Other flip bits in the gates, and the same print.
def Turned({", ".join("+"+c+": B.Cell" for c in cv)}, +ds: +List<B.Cell>) -> Data:
  Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {{{bd.replace("G4","g4").replace("G5","g5")} == ds : +List<B.Cell>}}>>

def turned(+t: M.Timing, +l: B.Luck, {", ".join("+"+c+": B.Cell" for c in cv)}, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped(Pl.of_luck(t, l), {bd.replace("G4","f4").replace("G5","f5")}, ds)) -> Turned({", ".join(cv)}, ds):
  turned_0(t, Pl.near(l, 0n, Pl.base_a()), Pl.near(l, 3n, Pl.base_d()), Pl.near(l, 7n, Pl.base_c()), Pl.near(l, 8n, Pl.base_e()), Pl.near(l, 2n, Pl.base_two()), Pl.near(l, 11n, Pl.base_link()), {", ".join(cv)}, f4, f5, ds, fl)
'''
open('model/SixByFourState.bend','w').write(s)
