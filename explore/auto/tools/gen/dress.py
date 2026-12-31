import sys; sys.path.insert(0,'/tmp/gen')
from ride import *
from tie import SP5, sp
BL="Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void".split()
KN="Smelter Node Conveyor Titanium Armored Sorter Inverted Overflow Underflow Driver Void".split()
PT=[("Track",5),("Oven",4),("Hub",1),("Cross",1),("Span",5),("Gate",3),("Lifter",3),("Stack",3),("Sink",0),("Fixed",0)]
def pc(n,k,pl="+"): return f"B.{n}{{"+", ".join(f"{pl}y{i}" for i in range(k))+"}"
def cases(names,f,ind="    "): return "".join(f"{ind}case {pc(n,k)}:\n{ind}  {f(n,k)}\n" for n,k in names)
HK_=lambda olds,now:HALL(olds,now,FREE)
E_=HK_("Nil{}","0n")
PO="B.part_of(b, rot, it, tl, {t}, places, i, on, {ws})"
Po=lambda t,ws:PO.replace("{t}",t).replace("{ws}",ws)
HP="+rot: Game.Rot, +it: Maybe<&2, M.Item>, +tl: B.Tile, +t: M.Timing, +places: +List<B.Tile>, +i: Nat, +on: Bool, +cs: +List<Nat>, +ws: +List<B.Way>"
HN="rot, it, tl, t, places, i, on, cs, ws"
AW="Pl.all_ways"; SW_="Pl.some_way"
H=f'''# The blocks of a print in a run: the bare print with its smelters' craft time
# and their neighbours in some order. What is checked of the bare print holds
# for every order and both timings.

# The blocks of the class.
def known(b: B.Block) -> Bool:
  match b:
{"".join(f"    case B.{x}{{}}:{chr(10)}      {'True{}' if x in KN else 'False{}'}{chr(10)}" for x in BL)}
# One neighbour a side, where that matters.
def single(b: B.Block, +ws: +List<B.Way>) -> Bool:
  match b:
    case B.Smelter{{}}:
      True{{}}
    case B.Node{{}}:
      True{{}}
    case B.Void{{}}:
      True{{}}
    case o:
      Lu.spread(ws)

def dress(b: B.Part, +t: M.Timing, +ws: +List<B.Way>) -> B.Part:
  match b:
{cases(PT,lambda n,k:"B.oven(t, y0, ws)" if n=="Oven" else pc(n,k,""))}
def bare_dress(b: B.Part, t: M.Timing, +ws: +List<B.Way>) -> {{D.bare(dress(D.bare(b), t, ws)) == D.bare(b) : B.Part}}:
  match b t:
{"".join(f"    case {pc(n,k)} M.{q}{{}}:{chr(10)}      {{==}}{chr(10)}" for n,k in PT for q in ("Float","Nominal"))}
# ---- A block, with its neighbours in any order ----

def part_dress(b: B.Block, {HP}, +kn: M.Yes(known(b)), +sp: M.Yes(single(b, ws))) -> {{{Po("t","B.permute(cs, ws)")} == dress(D.bare({Po("M.Nominal{}","ws")}), t, B.permute(cs, ws)) : B.Part}}:
  match b:
'''
for x in BL:
    H+=f"    case B.{x}{{}}:\n"
    P=Po("t","B.permute(cs, ws)").replace("(b,",f"(B.{x}{{}},"); Q=f"dress(D.bare({Po('M.Nominal{}','ws')}), t, B.permute(cs, ws))".replace("(b,",f"(B.{x}{{}},")
    if x not in KN: H+=f"      Empty.absurd({{{P} == {Q} : B.Part}}, M.clash(kn))\n"
    elif x in ("Conveyor","Titanium","Armored"):
        s="18790482" if x=="Conveyor" else "43003360"; a="True{}" if x=="Armored" else "False{}"
        H+=f"      %Equal.sym(B.Four, B.four(B.permute(cs, ws)), B.four(ws), Lu.sides_same(cs, ws, sp)) : {{B.track({s}, {a}, rot, B.pick4(_, rot), places) == {Q} : B.Part}}\n      {{==}}\n"
    elif x in ("Sorter","Inverted","Overflow","Underflow"):
        v={"Sorter":"Sort","Inverted":"Invert","Overflow":"Over","Underflow":"Under"}[x]
        H+=f"      %Equal.sym(B.Four, B.four(B.permute(cs, ws)), B.four(ws), Lu.sides_same(cs, ws, sp)) : {{B.Gate{{B.{v}{{}}, it, _}} == {Q} : B.Part}}\n      {{==}}\n"
    else: H+="      {==}\n"
H+=f'''
# ---- All blocks ----

def ways_in(w: Pl.Ways) -> +List<B.Way>:
  match w:
    case Pl.Ways{{ws}}:
      ws

def bares(ts: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>) -> +List<B.Part>:
  match ts:
    case Nil{{}}:
      Nil{{}}
    case Con{{+t, r}}:
      D.bare(B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, M.Nominal{{}}, places, k, B.bool_at(on, k), B.near(places, 0n, t))) <> bares(r, 1n+k, places, on)

def nears(ts: +List<B.Tile>, +places: +List<B.Tile>) -> +List<Pl.Ways>:
  match ts:
    case Nil{{}}:
      Nil{{}}
    case Con{{+t, r}}:
      Pl.Ways{{B.near(places, 0n, t)}} <> nears(r, places)

# Every block is one of the class, with one neighbour a side where that matters.
def plain_all(ts: +List<B.Tile>, +places: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{{}}:
      True{{}}
    case Con{{+t, r}}:
      (known(B.block_of(t)) && single(B.block_of(t), B.near(places, 0n, t))) && plain_all(r, places)

# p is the bare b with the run's craft time and its neighbours in some order.
def Worn(+t: M.Timing, +p: B.Part, +b: B.Part, +w: Pl.Ways) -> Data:
  Sigma<&2, &2, +List<Nat>, +cs => {{p == dress(b, t, B.permute(cs, ways_in(w))) : B.Part}}>

# ps: the run's blocks, bs: the bare ones, ns: their neighbours.
def Dressed(+t: M.Timing, ps: +List<B.Part>, bs: +List<B.Part>, ns: +List<Pl.Ways>) -> Data:
  match ps bs ns:
    case Con{{+p, +pr}} Con{{+b, +br}} Con{{+w, +nr}}:
      M.Both(M.Both(Worn(t, p, b, w), {{D.bare(p) == b : B.Part}}), Dressed(t, pr, br, nr))
    case Nil{{}} Nil{{}} Nil{{}}:
      Unit
    case _ _ _:
      Empty

def one_dressed(+p: B.Part, +b: B.Part, +t: M.Timing, +cs: +List<Nat>, +ws: +List<B.Way>, +e: {{p == dress(D.bare(b), t, B.permute(cs, ws)) : B.Part}}) -> M.Both(Worn(t, p, D.bare(b), Pl.Ways{{ws}}), {{D.bare(p) == D.bare(b) : B.Part}}):
  ((cs, e), (%Equal.sym(B.Part, p, dress(D.bare(b), t, B.permute(cs, ws)), e) : {{D.bare(_) == D.bare(b) : B.Part}}
    bare_dress(b, t, B.permute(cs, ws))))

law parts_dressed:
  for ts: +List<B.Tile>
  for +k: Nat
  for +places: +List<B.Tile>
  for +t: M.Timing
  for +on: +List<Bool>
  for +orders: +List<B.Row>
  for +ok: M.Yes(plain_all(ts, places))
  Dressed(t, B.parts(ts, k, places, t, on, orders), bares(ts, k, places, on), nears(ts, places))

def parts_dressed(ts, k, places, t, on, orders, ok):
  match ts:
    case Nil{{}}:
      Unit{{}}
    case Con{{+x, +r}}:
      +a = {{M.left(known(B.block_of(x)) && single(B.block_of(x), B.near(places, 0n, x)), plain_all(r, places), ok) : M.Yes(known(B.block_of(x)) && single(B.block_of(x), B.near(places, 0n, x)))}}
      (one_dressed(B.part_of(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(places, 0n, x))),
          B.part_of(B.block_of(x), B.rot_of(x), B.set_of(x), x, M.Nominal{{}}, places, k, B.bool_at(on, k), B.near(places, 0n, x)), t, B.row_at(orders, k), B.near(places, 0n, x),
          part_dress(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, places, k, B.bool_at(on, k), B.row_at(orders, k), B.near(places, 0n, x), M.left(known(B.block_of(x)), single(B.block_of(x), B.near(places, 0n, x)), a), M.right(known(B.block_of(x)), single(B.block_of(x), B.near(places, 0n, x)), a))),
        parts_dressed(r, 1n+k, places, t, on, orders, M.right(known(B.block_of(x)) && single(B.block_of(x), B.near(places, 0n, x)), plain_all(r, places), ok)))

def dressed_bare(+t: M.Timing, ps: +List<B.Part>, bs: +List<B.Part>, ns: +List<Pl.Ways>, h: Dressed(t, ps, bs, ns)) -> {{D.bare_all(ps) == bs : +List<B.Part>}}:
  match ps bs ns:
'''
import itertools
def mixed(gp,full,nil,goal):
    o=""
    hd=[("p","pr"),("b","br"),("w","nr")]
    for t in itertools.product([1,0],repeat=3):
        pat=" ".join(f"Con{{+{a}, +{b}}}" if q else "Nil{}" for q,(a,b) in zip(t,hd))
        if all(t): o+=f"    case {pat}:\n{full}"
        elif not any(t): o+=f"    case {pat}:\n      {nil}\n"
        else:
            v=[f"{a} <> {b}" if q else "Nil{}" for q,(a,b) in zip(t,hd)]
            o+=f"    case {pat}:\n      Empty.absurd({goal(*v)}, h)\n"
    return o
H+=mixed(None,'''      (x, y) = h
      (z, e) = x
      %e : {D.bare(p) <> D.bare_all(pr) == _ <> br : +List<B.Part>}
      Equal.cong(+List<B.Part>, +List<B.Part>, q => D.bare(p) <> q, D.bare_all(pr), br, dressed_bare(t, pr, br, nr, y))
''',"{==}",lambda a,b,c:f"{{D.bare_all({a}) == {b} : +List<B.Part>}}")
H+=f'''
def bare_long(ps: +List<B.Part>) -> {{List.length(&2, B.Part, D.bare_all(ps)) == List.length(&2, B.Part, ps) : Nat}}:
  match ps:
    case Nil{{}}:
      {{==}}
    case Con{{+p, +r}}:
      Equal.cong(Nat, Nat, x => 1n+x, List.length(&2, B.Part, D.bare_all(r)), List.length(&2, B.Part, r), bare_long(r))

# ---- The ends of the bare print and of the run's ----

def every_to(+q: Pl.Test, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {{D.bare_all(ps) == bs : +List<B.Part>}}, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +h: M.Yes(Pl.every(q, D.ends(bs, me, dir, f, item)))) -> M.Yes(Pl.every(q, D.ends(ps, me, dir, f, item))):
  %Pl.every_bare(q, D.ends(ps, me, dir, f, item)) : M.Yes(_)
  %Equal.sym(+List<Mo.Door>, D.bare_doors(D.ends(ps, me, dir, f, item)), D.ends(D.bare_all(ps), me, dir, f, item), D.ends_bare(ps, me, dir, f, item)) : M.Yes(Pl.every(q, _))
  %Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : M.Yes(Pl.every(q, D.ends(_, me, dir, f, item)))
  h

def some_to(+q: Pl.Test, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {{D.bare_all(ps) == bs : +List<B.Part>}}, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +h: M.Yes(Pl.some(q, D.ends(bs, me, dir, f, item)))) -> M.Yes(Pl.some(q, D.ends(ps, me, dir, f, item))):
  %Pl.some_bare(q, D.ends(ps, me, dir, f, item)) : M.Yes(_)
  %Equal.sym(+List<Mo.Door>, D.bare_doors(D.ends(ps, me, dir, f, item)), D.ends(D.bare_all(ps), me, dir, f, item), D.ends_bare(ps, me, dir, f, item)) : M.Yes(Pl.some(q, _))
  %Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : M.Yes(Pl.some(q, D.ends(_, me, dir, f, item)))
  h

def reaches_bare(xs: +List<Sp.Spot>, +k: Nat, +es: +List<Mo.Door>) -> {{Pl.reaches(xs, k, D.bare_doors(es)) == Pl.reaches(xs, k, es) : Bool}}:
  match xs:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +r}}:
      %Equal.sym(Bool, Pl.some(Pl.Mouth{{k}}, D.bare_doors(es)), Pl.some(Pl.Mouth{{k}}, es), Pl.some_bare(Pl.Mouth{{k}}, es)) : {{(Bool.not(Pl.is_melt(Some{{x}})) || _) && Pl.reaches(r, 1n+k, D.bare_doors(es)) == (Bool.not(Pl.is_melt(Some{{x}})) || Pl.some(Pl.Mouth{{k}}, es)) && Pl.reaches(r, 1n+k, es) : Bool}}
      Equal.cong(Bool, Bool, q => (Bool.not(Pl.is_melt(Some{{x}})) || Pl.some(Pl.Mouth{{k}}, es)) && q, Pl.reaches(r, 1n+k, D.bare_doors(es)), Pl.reaches(r, 1n+k, es), reaches_bare(r, 1n+k, es))

def con_bare(es: +List<Mo.Door>) -> {{Pl.is_con(D.bare_doors(es)) == Pl.is_con(es) : Bool}}:
  match es:
    case Nil{{}}:
      {{==}}
    case Con{{+e, +r}}:
      {{==}}

def reaches_to(+xs: +List<Sp.Spot>, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {{D.bare_all(ps) == bs : +List<B.Part>}}, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +h: M.Yes(Pl.reaches(xs, 0n, D.ends(bs, me, dir, f, item)))) -> M.Yes(Pl.reaches(xs, 0n, D.ends(ps, me, dir, f, item))):
  %reaches_bare(xs, 0n, D.ends(ps, me, dir, f, item)) : M.Yes(_)
  %Equal.sym(+List<Mo.Door>, D.bare_doors(D.ends(ps, me, dir, f, item)), D.ends(D.bare_all(ps), me, dir, f, item), D.ends_bare(ps, me, dir, f, item)) : M.Yes(Pl.reaches(xs, 0n, _))
  %Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : M.Yes(Pl.reaches(xs, 0n, D.ends(_, me, dir, f, item)))
  h

def con_to(+ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {{D.bare_all(ps) == bs : +List<B.Part>}}, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +h: M.Yes(Pl.is_con(D.ends(bs, me, dir, f, item)))) -> M.Yes(Pl.is_con(D.ends(ps, me, dir, f, item))):
  %con_bare(D.ends(ps, me, dir, f, item)) : M.Yes(_)
  %Equal.sym(+List<Mo.Door>, D.bare_doors(D.ends(ps, me, dir, f, item)), D.ends(D.bare_all(ps), me, dir, f, item), D.ends_bare(ps, me, dir, f, item)) : M.Yes(Pl.is_con(_))
  %Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : M.Yes(Pl.is_con(D.ends(_, me, dir, f, item)))
  h

# ---- A smelter's neighbours in any order ----

def all_opt(w: Maybe<&2, B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat) -> Bool:
  match w:
    case None{{}}:
      True{{}}
    case Some{{x}}:
      Pl.every(q, Pl.beyond(ps, i, x))

def some_opt(w: Maybe<&2, B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat) -> Bool:
  match w:
    case None{{}}:
      False{{}}
    case Some{{x}}:
      Pl.some(q, Pl.beyond(ps, i, x))

def all_pick(ws: +List<B.Way>, n: Nat, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +h: M.Yes({AW}(ws, q, ps, i))) -> M.Both(M.Yes(all_opt(B.nth(ws, n), q, ps, i)), M.Yes({AW}(B.drop(ws, n), q, ps, i))):
  match ws n:
    case Nil{{}} +k:
      ({{==}}, {{==}})
    case Con{{+w, Nil{{}}}} +k:
      (M.left(Pl.every(q, Pl.beyond(ps, i, w)), True{{}}, h), {{==}})
    case Con{{+w, Con{{+x, +r}}}} 0n:
      (M.left(Pl.every(q, Pl.beyond(ps, i, w)), {AW}(x <> r, q, ps, i), h), M.right(Pl.every(q, Pl.beyond(ps, i, w)), {AW}(x <> r, q, ps, i), h))
    case Con{{+w, Con{{+x, +r}}}} 1n++k:
      all_keep(x <> r, k, w, q, ps, i, M.left(Pl.every(q, Pl.beyond(ps, i, w)), {AW}(x <> r, q, ps, i), h), all_pick(x <> r, k, q, ps, i, M.right(Pl.every(q, Pl.beyond(ps, i, w)), {AW}(x <> r, q, ps, i), h)))

def all_cons(w: Maybe<&2, B.Way>, +rs: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +a: M.Yes(all_opt(w, q, ps, i)), +b: M.Yes({AW}(rs, q, ps, i))) -> M.Yes({AW}(B.cons_way(w, rs), q, ps, i)):
  match w:
    case None{{}}:
      b
    case Some{{+x}}:
      M.joined(Pl.every(q, Pl.beyond(ps, i, x)), {AW}(rs, q, ps, i), a, b)

def all_perm(cs: +List<Nat>, +ws: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +h: M.Yes({AW}(ws, q, ps, i))) -> M.Yes({AW}(B.permute(cs, ws), q, ps, i)):
  match cs:
    case Nil{{}}:
      h
    case Con{{+c, +r}}:
      +t = {{all_pick(ws, c, q, ps, i, h) : M.Both(M.Yes(all_opt(B.nth(ws, c), q, ps, i)), M.Yes({AW}(B.drop(ws, c), q, ps, i)))}}
      all_cons(B.nth(ws, c), B.permute(r, B.drop(ws, c)), q, ps, i, M.fst(M.Yes(all_opt(B.nth(ws, c), q, ps, i)), M.Yes({AW}(B.drop(ws, c), q, ps, i)), t),
        all_perm(r, B.drop(ws, c), q, ps, i, M.snd(M.Yes(all_opt(B.nth(ws, c), q, ps, i)), M.Yes({AW}(B.drop(ws, c), q, ps, i)), t)))

def or_any(a: Bool) -> M.Yes(a || True{{}}):
  match a:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def or_in(a: Bool, +b: Bool, +c: Bool, -d: Bool, +h: M.Yes(a || d), k: M.Yes(d) -> M.Yes(b || c)) -> M.Yes(b || (a || c)):
  match a:
    case True{{}}:
      or_any(b)
    case False{{}}:
      k(h)

def or_map(a: Bool, -b: Bool, -c: Bool, +h: M.Yes(a || b), k: M.Yes(b) -> M.Yes(c)) -> M.Yes(a || c):
  match a:
    case True{{}}:
      {{==}}
    case False{{}}:
      k(h)

def some_pick(ws: +List<B.Way>, n: Nat, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +h: M.Yes({SW_}(ws, q, ps, i))) -> M.Yes(some_opt(B.nth(ws, n), q, ps, i) || {SW_}(B.drop(ws, n), q, ps, i)):
  match ws n:
    case Nil{{}} +k:
      h
    case Con{{+w, Nil{{}}}} +k:
      h
    case Con{{+w, Con{{+x, +r}}}} 0n:
      h
    case Con{{+w, Con{{+x, +r}}}} 1n++k:
      or_in(Pl.some(q, Pl.beyond(ps, i, w)), some_opt(B.nth(x <> r, k), q, ps, i), {SW_}(B.drop(x <> r, k), q, ps, i), {SW_}(x <> r, q, ps, i), h, z => some_pick(x <> r, k, q, ps, i, z))

def some_cons(w: Maybe<&2, B.Way>, +rs: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +a: M.Yes(some_opt(w, q, ps, i) || {SW_}(rs, q, ps, i))) -> M.Yes({SW_}(B.cons_way(w, rs), q, ps, i)):
  match w:
    case None{{}}:
      a
    case Some{{+x}}:
      a

def some_perm(cs: +List<Nat>, +ws: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +h: M.Yes({SW_}(ws, q, ps, i))) -> M.Yes({SW_}(B.permute(cs, ws), q, ps, i)):
  match cs:
    case Nil{{}}:
      h
    case Con{{+c, +r}}:
      some_cons(B.nth(ws, c), B.permute(r, B.drop(ws, c)), q, ps, i, or_map(some_opt(B.nth(ws, c), q, ps, i), {SW_}(B.drop(ws, c), q, ps, i), {SW_}(B.permute(r, B.drop(ws, c)), q, ps, i), some_pick(ws, c, q, ps, i, h), z => some_perm(r, B.drop(ws, c), q, ps, i, z)))

def all_to(ws: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {{D.bare_all(ps) == bs : +List<B.Part>}}, +i: Nat, +h: M.Yes({AW}(ws, q, bs, i))) -> M.Yes({AW}(ws, q, ps, i)):
  match ws:
    case Nil{{}}:
      {{==}}
    case Con{{B.Way{{+k, +d}}, +r}}:
      M.joined(Pl.every(q, D.ends(ps, Some{{k}}, d, B.plain(i), M.Silicon{{}})), {AW}(r, q, ps, i), every_to(q, ps, bs, eb, Some{{k}}, d, B.plain(i), M.Silicon{{}}, M.left(Pl.every(q, D.ends(bs, Some{{k}}, d, B.plain(i), M.Silicon{{}})), {AW}(r, q, bs, i), h)),
        all_to(r, q, ps, bs, eb, i, M.right(Pl.every(q, D.ends(bs, Some{{k}}, d, B.plain(i), M.Silicon{{}})), {AW}(r, q, bs, i), h)))

def some_way_bare(ws: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {{D.bare_all(ps) == bs : +List<B.Part>}}, +i: Nat) -> {{{SW_}(ws, q, bs, i) == {SW_}(ws, q, ps, i) : Bool}}:
  match ws:
    case Nil{{}}:
      {{==}}
    case Con{{B.Way{{+k, +d}}, +r}}:
      %some_way_bare(r, q, ps, bs, eb, i) : {{Pl.some(q, D.ends(bs, Some{{k}}, d, B.plain(i), M.Silicon{{}})) || {SW_}(r, q, bs, i) == Pl.some(q, D.ends(ps, Some{{k}}, d, B.plain(i), M.Silicon{{}})) || _ : Bool}}
      %Pl.some_bare(q, D.ends(ps, Some{{k}}, d, B.plain(i), M.Silicon{{}})) : {{Pl.some(q, D.ends(bs, Some{{k}}, d, B.plain(i), M.Silicon{{}})) || {SW_}(r, q, bs, i) == _ || {SW_}(r, q, bs, i) : Bool}}
      %Equal.sym(+List<Mo.Door>, D.bare_doors(D.ends(ps, Some{{k}}, d, B.plain(i), M.Silicon{{}})), D.ends(D.bare_all(ps), Some{{k}}, d, B.plain(i), M.Silicon{{}}), D.ends_bare(ps, Some{{k}}, d, B.plain(i), M.Silicon{{}})) : {{Pl.some(q, D.ends(bs, Some{{k}}, d, B.plain(i), M.Silicon{{}})) || {SW_}(r, q, bs, i) == Pl.some(q, _) || {SW_}(r, q, bs, i) : Bool}}
      %Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : {{Pl.some(q, D.ends(bs, Some{{k}}, d, B.plain(i), M.Silicon{{}})) || {SW_}(r, q, bs, i) == Pl.some(q, D.ends(_, Some{{k}}, d, B.plain(i), M.Silicon{{}})) || {SW_}(r, q, bs, i) : Bool}}
      {{==}}
'''
H=H.replace("def all_pick(",'''def all_keep(+ys: +List<B.Way>, +k: Nat, +w: B.Way, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +a: M.Yes(Pl.every(q, Pl.beyond(ps, i, w))), h: M.Both(M.Yes(all_opt(B.nth(ys, k), q, ps, i)), M.Yes(Pl.all_ways(B.drop(ys, k), q, ps, i)))) -> M.Both(M.Yes(all_opt(B.nth(ys, k), q, ps, i)), M.Yes(Pl.all_ways(w <> B.drop(ys, k), q, ps, i))):
  (x, y) = h
  (x, M.joined(Pl.every(q, Pl.beyond(ps, i, w)), Pl.all_ways(B.drop(ys, k), q, ps, i), a, y))

def all_pick(''',1)
EX4=[x.replace("as Da2","as Dy") for x in EX3]+[f"import {f}.bend as {n}" for f,n in [("./Luck","Lu"),("./AutoStow","Sw"),("./AutoDoor","D"),("./Moves","Mo")]]
if __name__=="__main__":
    open('/home/user/mindustry-wiki/model/AutoDress.bend','w').write(imports(H,EX4)+H)
