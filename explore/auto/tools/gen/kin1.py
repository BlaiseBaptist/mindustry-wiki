f='/home/user/mindustry-wiki/model/AutoKin.bend'
SP={'Melt':"+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest",'Head':"+fresh, +it, +quick, +due, +hh",'Drain':"+fresh, +quick, +side, +due, +s9",'Idle':"+fresh",'Link':"+fresh, +it, +k2, +odd, +had, +far",'Tail':"+fresh, +it, +k2, +r2, +h2, +from",'Rest':""}
def sp(n): return "Sp.%s{%s}"%(n,SP[n])
def se(n): return sp(n).replace("+","")
LANE=['Head','Link','Tail']; OFF=['Melt','Drain','Idle','Rest']
SEL={'InLine':'+i2, +m2','Yet':'','Did':'','Worth':'','Pot':'+b2','Adds':'+b2','Own':'+b2','Waits':'+b2'}
MS="Maybe<&2, Sp.Spot>"; MI="Maybe<&2, M.Item>"; XS="+List<Sp.Spot>"
def GET(xs,j,x): return "{List.get(&2, Sp.Spot, %s, %s) == Some{%s} : %s}"%(xs,j,x,MS)
o='''import Base
import ./Arith.bend as A
import ./AutoPlan.bend as Pl
import ./AutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./AutoTie.bend as Ti
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# Two lists of spots that differ only where one item's line begins.

def lane(x: Sp.Spot) -> Maybe<&2, M.Item>:
  match x:
    case Sp.Head{fresh, item, quick, due, h}:
      Some{item}
    case Sp.Link{fresh, item, n, odd, had, far}:
      Some{item}
    case Sp.Tail{fresh, item, n, r, h, from}:
      Some{item}
    case o:
      None{}

def Alike(+item: M.Item, +x: Sp.Spot, +y: Sp.Spot) -> Data:
  St.OneOf({x == y : Sp.Spot}, M.Both({lane(x) == Some{item} : Maybe<&2, M.Item>}, {lane(y) == Some{item} : Maybe<&2, M.Item>}))

def Kin(+item: M.Item, xs: +List<Sp.Spot>, ys: +List<Sp.Spot>) -> Data:
  match xs ys:
    case Nil{} Nil{}:
      Unit
    case Con{+x, xr} Con{+y, yr}:
      M.Both(Alike(item, x, y), Kin(item, xr, yr))
    case _ _:
      Empty

def kin_same(+item: M.Item, xs: +List<Sp.Spot>) -> Kin(item, xs, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (Inl{{==}}, kin_same(item, r))

def kin_set(+item: M.Item, xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +y: Sp.Spot, +get: '''+GET('xs','j','x')+''', +lx: {lane(x) == Some{item} : Maybe<&2, M.Item>}, +ly: {lane(y) == Some{item} : Maybe<&2, M.Item>}) -> Kin(item, xs, List.set(&2, Sp.Spot, xs, j, y)):
  match xs j:
    case Nil{} i:
      Unit{}
    case Con{+a, +r} 0n:
      (Inr{((%Equal.sym(Sp.Spot, a, x, Su.some_is(~Sp.Spot, a, x, get)) : {lane(_) == Some{item} : Maybe<&2, M.Item>}
        lx), ly)}, kin_same(item, r))
    case Con{+a, +r} 1n++i:
      (Inl{{==}}, kin_set(item, r, i, x, y, get, lx, ly))

def alike_trans(+item: M.Item, +x: Sp.Spot, +y: Sp.Spot, +z: Sp.Spot, a: Alike(item, x, y), b: Alike(item, y, z)) -> Alike(item, x, z):
  match a b:
    case Inl{+e} Inl{+f}:
      Inl{Equal.trans(Sp.Spot, x, y, z, e, f)}
    case Inl{+e} Inr{+f}:
      Inr{((%Equal.sym(Sp.Spot, x, y, e) : {lane(_) == Some{item} : Maybe<&2, M.Item>}
        M.fst({lane(y) == Some{item} : Maybe<&2, M.Item>}, {lane(z) == Some{item} : Maybe<&2, M.Item>}, f)), M.snd({lane(y) == Some{item} : Maybe<&2, M.Item>}, {lane(z) == Some{item} : Maybe<&2, M.Item>}, f))}
    case Inr{+e} Inl{+f}:
      Inr{(M.fst({lane(x) == Some{item} : Maybe<&2, M.Item>}, {lane(y) == Some{item} : Maybe<&2, M.Item>}, e), (%f : {lane(_) == Some{item} : Maybe<&2, M.Item>}
        M.snd({lane(x) == Some{item} : Maybe<&2, M.Item>}, {lane(y) == Some{item} : Maybe<&2, M.Item>}, e)))}
    case Inr{+e} Inr{+f}:
      Inr{(M.fst({lane(x) == Some{item} : Maybe<&2, M.Item>}, {lane(y) == Some{item} : Maybe<&2, M.Item>}, e), M.snd({lane(y) == Some{item} : Maybe<&2, M.Item>}, {lane(z) == Some{item} : Maybe<&2, M.Item>}, f))}

'''
def three(name,extra,ret,main):
    s=""
    for a in "NC":
        for b in "NC":
            for c in "NC":
                p=lambda t,v: "Nil{}" if t=="N" else "Con{+%s, +%sr}"%(v,v)
                q=lambda t,v: "Nil{}" if t=="N" else "%s <> %sr"%(v,v)
                s+="    case %s %s %s:\n"%(p(a,'x'),p(b,'y'),p(c,'z'))
                if a+b+c=="NNN": s+="      Unit{}\n"
                elif a+b+c=="CCC": s+=main
                else:
                    w = "a" if a!=b else "b"
                    s+="      Empty.absurd(Kin(item, %s, %s), %s)\n"%(q(a,'x'),q(c,'z'),w)
    return s
o+='''def kin_trans(+item: M.Item, xs: +List<Sp.Spot>, ys: +List<Sp.Spot>, zs: +List<Sp.Spot>, a: Kin(item, xs, ys), b: Kin(item, ys, zs)) -> Kin(item, xs, zs):
  match xs ys zs:
'''+three('','','',"""      (a1, a2) = a
      (b1, b2) = b
      (alike_trans(item, x, y, z, a1, b1), kin_trans(item, xr, yr, zr, a2, b2))
""")
o+='''
# ---- The other sums stay ----

# k counts nothing at the start of the item's line.
def minor(k: Ta.Sel, +item: M.Item) -> Bool:
  match k:
    case Ta.InLine{it, m}:
      Bool.not(M.same_item(item, it))
    case o:
      True{}

def some_item(+a: M.Item, +b: M.Item, +e: {Some{a} == Some{b} : Maybe<&2, M.Item>}) -> {a == b : M.Item}:
  Su.some_is(~M.Item, a, b, e)

def is_lane(x: Maybe<&2, M.Item>) -> Bool:
  match x:
    case Some{i}:
      True{}
    case None{}:
      False{}

def no_lane(+item: M.Item, +e: {None{} == Some{item} : Maybe<&2, M.Item>}) -> Empty:
  M.clash(Equal.cong(Maybe<&2, M.Item>, Bool, y => is_lane(y), None{}, Some{item}, e))

def none_when(+it: M.Item, +item: M.Item, +i2: M.Item, +n: Nat, +e: {it == item : M.Item}, +ok: M.Yes(Bool.not(M.same_item(item, i2)))) -> {Ta.when(M.same_item(it, i2), n) == 0n : Nat}:
  %Equal.sym(M.Item, it, item, e) : {Ta.when(M.same_item(_, i2), n) == 0n : Nat}
  none_by(M.same_item(item, i2), n, ok)

'''.replace("def none_when",'''def none_by(b: Bool, +n: Nat, +ok: M.Yes(Bool.not(b))) -> {Ta.when(b, n) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({Ta.when(True{}, n) == 0n : Nat}, M.clash(ok))
    case False{}:
      {==}

def none_when''',1)
for n in LANE:
    ar=SP[n].replace("+","").split(", ")
    ty={'fresh':'Bool','it':'M.Item','quick':'Bool','due':'Dr.Due','hh':'Nat','k2':'Nat','odd':'Bool','had':'Bool','far':'Nat','r2':'Nat','h2':'Nat','from':'Nat'}
    o+="def %s_none(k: Ta.Sel, %s, +item: M.Item, +ok: M.Yes(minor(k, item)), +e: {it == item : M.Item}) -> {Ta.val(k, %s) == 0n : Nat}:\n  match k:\n"%(n.lower(),", ".join("+%s: %s"%(a,ty[a]) for a in ar),se(n))
    for k,v in SEL.items():
        o+="    case Ta.%s{%s}:\n"%(k,v)
        if k=='InLine':
            q="Nat.mul(m2, Sp.worth(it))"
            body={'Head':"Nat.add(Nat.mul(%s, Dr.many(due)), hh)"%q,'Link':"Nat.mul(%s, k2)"%q,'Tail':"Nat.add(Nat.mul(%s, k2), h2)"%q}[n]
            o+="      none_when(it, item, i2, %s, e, ok)\n"%body
        else: o+="      {==}\n"
    o+="\n"
o+="def lane_none(x: Sp.Spot, +k: Ta.Sel, +item: M.Item, +ok: M.Yes(minor(k, item)), +l: {lane(x) == Some{item} : Maybe<&2, M.Item>}) -> {Ta.val(k, x) == 0n : Nat}:\n  match x:\n"
for n in SP:
    o+="    case %s:\n"%sp(n)
    if n in LANE: o+="      %s_none(k, %s, item, ok, some_item(it, item, l))\n"%(n.lower(),SP[n].replace("+",""))
    else: o+="      Empty.absurd({Ta.val(k, %s) == 0n : Nat}, no_lane(item, l))\n"%se(n)
o+='''
def alike_val(+k: Ta.Sel, +item: M.Item, +x: Sp.Spot, +y: Sp.Spot, +ok: M.Yes(minor(k, item)), a: Alike(item, x, y)) -> {Ta.val(k, x) == Ta.val(k, y) : Nat}:
  match a:
    case Inl{+e}:
      Equal.cong(Sp.Spot, Nat, z => Ta.val(k, z), x, y, e)
    case Inr{e}:
      (u, v) = e
      Equal.trans(Nat, Ta.val(k, x), 0n, Ta.val(k, y), lane_none(x, k, item, ok, u), Equal.sym(Nat, Ta.val(k, y), 0n, lane_none(y, k, item, ok, v)))

def add_two(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {a == b : Nat}, +f: {c == d : Nat}) -> {Nat.add(a, c) == Nat.add(b, d) : Nat}:
  %e : {Nat.add(a, c) == Nat.add(_, d) : Nat}
  %f : {Nat.add(a, c) == Nat.add(a, _) : Nat}
  {==}

def kin_sum(+k: Ta.Sel, +item: M.Item, xs: +List<Sp.Spot>, ys: +List<Sp.Spot>, +ok: M.Yes(minor(k, item)), a: Kin(item, xs, ys)) -> {Ta.sum(xs, k) == Ta.sum(ys, k) : Nat}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Con{+x, +xr} Con{+y, +yr}:
      (a1, a2) = a
      add_two(Ta.val(k, x), Ta.val(k, y), Ta.sum(xr, k), Ta.sum(yr, k), alike_val(k, item, x, y, ok, a1), kin_sum(k, item, xr, yr, ok, a2))
    case Nil{} Con{+y, +yr}:
      Empty.absurd({Ta.sum(Nil{}, k) == Ta.sum(y <> yr, k) : Nat}, a)
    case Con{+x, +xr} Nil{}:
      Empty.absurd({Ta.sum(x <> xr, k) == Ta.sum(Nil{}, k) : Nat}, a)

# ---- The other line's spots stay ----

def alike_keep(+item: M.Item, +it: M.Item, +x: Sp.Spot, +y: Sp.Spot, +l: {lane(x) == Some{it} : Maybe<&2, M.Item>}, +no: M.No(M.same_item(it, item)), +si: M.Yes(M.same_item(it, it)), a: Alike(item, x, y)) -> {y == x : Sp.Spot}:
  match a:
    case Inl{+e}:
      Equal.sym(Sp.Spot, x, y, e)
    case Inr{e}:
      (u, v) = e
      Empty.absurd({y == x : Sp.Spot}, A.true_false(Equal.trans(Bool, True{}, M.same_item(it, it), False{}, Equal.sym(Bool, M.same_item(it, it), True{}, si),
        (%Equal.sym(M.Item, it, item, some_item(it, item, Equal.trans(Maybe<&2, M.Item>, Some{it}, lane(x), Some{item}, Equal.sym(Maybe<&2, M.Item>, lane(x), Some{it}, l), u))) : {M.same_item(it, _) == False{} : Bool}
          no))))

def kin_get(+item: M.Item, xs: +List<Sp.Spot>, ys: +List<Sp.Spot>, j: Nat, +it: M.Item, +x: Sp.Spot, +get: '''+GET('xs','j','x')+''', +l: {lane(x) == Some{it} : Maybe<&2, M.Item>}, +no: M.No(M.same_item(it, item)), +si: M.Yes(M.same_item(it, it)), a: Kin(item, xs, ys)) -> '''+GET('ys','j','x')+''':
  match xs ys j:
    case Nil{} +ys +i:
      Empty.absurd('''+GET('ys','i','x')+''', Su.none_no(~Sp.Spot, x, get))
    case Con{+u, +xr} Nil{} +i:
      Empty.absurd('''+GET('Nil{}','i','x')+''', a)
    case Con{+u, +xr} Con{+y, +yr} 0n:
      (a1, a2) = a
      +ux = {Su.some_is(~Sp.Spot, u, x, get) : {u == x : Sp.Spot}}
      Equal.cong(Sp.Spot, Maybe<&2, Sp.Spot>, z => Some{z}, y, x, Equal.trans(Sp.Spot, y, u, x, alike_keep(item, it, u, y, (%Equal.sym(Sp.Spot, u, x, ux) : {lane(_) == Some{it} : Maybe<&2, M.Item>}
        l), no, si, a1), ux))
    case Con{+u, +xr} Con{+y, +yr} 1n++i:
      (a1, a2) = a
      kin_get(item, xr, yr, i, it, x, get, l, no, si, a2)

# ---- The other credit's limit stays ----

'''
o+="def limit_off(y: Sp.Spot, +item: M.Item, +it: M.Item, +c: Nat, +no: M.Yes(Bool.not(M.same_item(item, it))), +l: {lane(y) == Some{item} : Maybe<&2, M.Item>}) -> Ti.Limit(it, c, y):\n  match y:\n"
for n in SP:
    o+="    case %s:\n"%(sp(n).replace("+it,","+i2,"))
    if n in ('Head','Tail'):
        o+="      Ti.lim_other(i2, it, c, %s, (%%Equal.sym(M.Item, i2, item, some_item(i2, item, l)) : M.Yes(Bool.not(M.same_item(_, it)))\n        no))\n"%({'Head':'hh','Tail':'h2'}[n])
    else: o+="      Unit{}\n"
o+='''
def limit_kin(+item: M.Item, +it: M.Item, +c: Nat, +x: Sp.Spot, +y: Sp.Spot, +no: M.Yes(Bool.not(M.same_item(item, it))), a: Alike(item, x, y), h: Ti.Limit(it, c, x)) -> Ti.Limit(it, c, y):
  match a:
    case Inl{+e}:
      %e : Ti.Limit(it, c, _)
      h
    case Inr{e}:
      (u, v) = e
      limit_off(y, item, it, c, no, v)

def limits_kin(+item: M.Item, +it: M.Item, +c: Nat, xs: +List<Sp.Spot>, ys: +List<Sp.Spot>, +no: M.Yes(Bool.not(M.same_item(item, it))), a: Kin(item, xs, ys), h: Ti.Limits(it, c, xs)) -> Ti.Limits(it, c, ys):
  match xs ys:
    case Nil{} Nil{}:
      Unit{}
    case Con{+x, +xr} Con{+y, +yr}:
      (a1, a2) = a
      (h1, h2) = h
      (limit_kin(item, it, c, x, y, no, a1, h1), limits_kin(item, it, c, xr, yr, no, a2, h2))
    case Nil{} Con{+y, +yr}:
      Empty.absurd(Ti.Limits(it, c, y <> yr), a)
    case Con{+x, +xr} Nil{}:
      Unit{}
'''
o=o.replace("import ./Machine.bend as M\n","import ./Drift.bend as Dr\nimport ./Machine.bend as M\n",1)
open(f,'w').write(o)
