import sys,itertools; sys.path.insert(0,'/tmp/gen')
from feed import imports, EX
RU=lambda cap,now="now": f"Sp.Rule{{ts, o, g, vq, vs, m, owed, {now}, {cap}}}"
RT="+ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat"
RN="ts, o, g, vq, vs, m, owed, now"
SP5=[("Melt","fresh did out gg coal sand made steps rest"),("Head","fresh item quick due hh"),("Drain","fresh quick side due s"),("Idle","fresh"),("Rest","")]
def sp(k,f,plus=1): return f"Sp.{k}{{"+", ".join(("+" if plus else "")+x for x in f.split())+"}"
def cases(f): return "".join(f"    case {sp(k,x)}:\n      {f(k)}\n" for k,x in SP5)
MB="Maybe<&2, Sp.Spot>"
GET=lambda l,j,v: f"{{List.get(&2, Sp.Spot, {l}, {j}) == Some{{{v}}} : {MB}}}"
def mixed(f,h="h"):
    o=""
    for t in itertools.product([0,1],repeat=4):
        if len(set(t))==1: continue
        hd=["p","x","c","c0"]; tl=["ps","xr","cs","os"]
        pat=" ".join("Nil{}" if not b else "Con{+%s, +%s}"%(hd[i],tl[i]) for i,b in enumerate(t))
        v=["Nil{}" if not b else f"{hd[i]} <> {tl[i]}" for i,b in enumerate(t)]
        o+=f"    case {pat}:\n      Empty.absurd({f(*v)}, {h})\n"
    return o
H=f'''# Between the feeds, the blocks' updates and the evening: the same print with
# another cap on the credits, and what the head of a line is like in the evening.

# ---- Another cap ----

def Held(+a: Sp.Caps, x: Sp.Spot) -> Data:
  match x:
    case Sp.Head{{fresh, +item, quick, due, +h}}:
      Sp.Under(a, item, h)
    case o:
      Unit

def Unders(+a: Sp.Caps, xs: +List<Sp.Spot>) -> Data:
  match xs:
    case Nil{{}}:
      Unit
    case Con{{+x, r}}:
      M.Both(Held(a, x), Unders(a, r))

def held_free(x: Sp.Spot) -> Held(Sp.Free{{}}, x):
  match x:
{cases(lambda k:"Unit{}")}
def unders_free(xs: +List<Sp.Spot>) -> Unders(Sp.Free{{}}, xs):
  match xs:
    case Nil{{}}:
      Unit{{}}
    case Con{{+x, +r}}:
      (held_free(x), unders_free(r))

def fit_cap(x: Sp.Spot, {RT}, +c1: Sp.Caps, +c2: Sp.Caps, +p: B.Part, +c: B.Cell, +c0: B.Cell, +u: Held(c2, x), h: Sp.Fit({RU("c1")}, p, x, c, c0)) -> Sp.Fit({RU("c2")}, p, x, c, c0):
  match x:
    case {sp(*SP5[0])}:
      h
    case {sp(*SP5[1])}:
      (a, h1) = h
      (nm, w) = a
      ((nm, u), h1)
    case {sp(*SP5[2])}:
      h
    case {sp(*SP5[3])}:
      h
    case {sp(*SP5[4])}:
      h

def good_cap(parts: +List<B.Part>, xs: +List<Sp.Spot>, cells: +List<B.Cell>, olds: +List<B.Cell>, {RT}, +c1: Sp.Caps, +c2: Sp.Caps, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +u: Unders(c2, xs), h: Sp.Good(parts, xs, cells, olds, {RU("c1")}, todo, done, k)) -> Sp.Good(parts, xs, cells, olds, {RU("c2")}, todo, done, k):
  match parts xs cells olds:
    case Nil{{}} Nil{{}} Nil{{}} Nil{{}}:
      Unit{{}}
    case Con{{+p, +ps}} Con{{+x, +xr}} Con{{+c, +cs}} Con{{+c0, +os}}:
      (u1, u2) = u
      (hd, tl) = h
      (fit, q) = hd
      ((fit_cap(x, {RN}, c1, c2, p, c, c0, u1, fit), q), good_cap(ps, xr, cs, os, {RN}, c1, c2, todo, done, 1n+k, u2, tl))
{mixed(lambda a,b,c,d: f"Sp.Good({a}, {b}, {c}, {d}, {RU('c2')}, todo, done, k)")}
law stand_cap:
  for +p: Pl.Plan
  for +parts: +List<B.Part>
  for +olds: +List<B.Cell>
  @@RT@@
  for +c1: Sp.Caps
  for +c2: Sp.Caps
  for +xs: +List<Sp.Spot>
  for w: B.Work
  for +u: Unders(c2, xs)
  for h: Pu.Stand(S.Hall{{p, parts, olds, {RU("c1")}}}, None{{}}, xs, w)
  Pu.Stand(S.Hall{{p, parts, olds, {RU("c2")}}}, None{{}}, xs, w)

def stand_cap(p, parts, olds, {RN}, c1, c2, xs, w, u, h):
  match w:
    case B.Work{{+cells, +done, +todo, +sold, +wrong, +lost}}:
      (bl, ok) = h
      (go, re) = bl
      ((good_cap(parts, xs, cells, olds, {RN}, c1, c2, todo, done, 0n, u, go), re), ok)

# ---- One head for each item ----

def lone(x: Sp.Spot, +item: M.Item) -> Bool:
  match x:
    case Sp.Head{{fresh, it, quick, due, h}}:
      Bool.not(M.same_item(it, item))
    case o:
      True{{}}

def no_more(ks: +List<Sp.Spot>, +item: M.Item) -> Bool:
  match ks:
    case Nil{{}}:
      True{{}}
    case Con{{x, r}}:
      lone(x, item) && no_more(r, item)

# The item's only head is the block j.
def solo(ks: +List<Sp.Spot>, j: Nat, +item: M.Item) -> Bool:
  match ks j:
    case Nil{{}} i:
      True{{}}
    case Con{{x, r}} 0n:
      no_more(r, item)
    case Con{{x, r}} 1n+i:
      lone(x, item) && solo(r, i, item)

def Lim(it: M.Item, item: M.Item, +c: Nat, +h: Nat) -> Data:
  match it item:
    case M.Coal{{}} M.Coal{{}}:
      T.Le(h, c)
    case M.Sand{{}} M.Sand{{}}:
      T.Le(h, c)
    case _ _:
      Unit

def Limit(+item: M.Item, +c: Nat, x: Sp.Spot) -> Data:
  match x:
    case Sp.Head{{fresh, +it, quick, due, +h}}:
      Lim(it, item, c, h)
    case o:
      Unit

def Limits(+item: M.Item, +c: Nat, xs: +List<Sp.Spot>) -> Data:
  match xs:
    case Nil{{}}:
      Unit
    case Con{{+x, r}}:
      M.Both(Limit(item, c, x), Limits(item, c, r))

def lim_other(it: M.Item, item: M.Item, +c: Nat, +h: Nat, +no: M.Yes(Bool.not(M.same_item(it, item)))) -> Lim(it, item, c, h):
  match it item:
@@LIMO@@
def lim_own(item: M.Item, +c: Nat, +h: Nat, +le: T.Le(h, c)) -> Lim(item, item, c, h):
  match item:
    case M.Coal{{}}:
      le
    case M.Sand{{}}:
      le
    case M.Silicon{{}}:
      Unit{{}}

def limit_lone(x: Sp.Spot, +item: M.Item, +c: Nat, +no: M.Yes(lone(Pl.kind(x), item))) -> Limit(item, c, x):
  match x:
{cases(lambda k: "lim_other(item2, item, c, hh, no)" if k=="Head" else "Unit{}").replace("+item, +quick, +due, +hh","+item2, +quick, +due, +hh")}
def limits_none(xs: +List<Sp.Spot>, +item: M.Item, +c: Nat, +no: M.Yes(no_more(Pl.kinds_of(xs), item))) -> Limits(item, c, xs):
  match xs:
    case Nil{{}}:
      Unit{{}}
    case Con{{+x, +r}}:
      (limit_lone(x, item, c, M.left(lone(Pl.kind(x), item), no_more(Pl.kinds_of(r), item), no)), limits_none(r, item, c, M.right(lone(Pl.kind(x), item), no_more(Pl.kinds_of(r), item), no)))

def limits_solo(xs: +List<Sp.Spot>, j: Nat, +item: M.Item, +c: Nat, +fresh: Bool, +quick: Bool, +due: Dr.Due, +h: Nat, +no: M.Yes(solo(Pl.kinds_of(xs), j, item)), +get: {GET("xs","j","Sp.Head{fresh, item, quick, due, h}")}, +le: T.Le(h, c)) -> Limits(item, c, xs):
  match xs j:
    case Nil{{}} i:
      Unit{{}}
    case Con{{+x, +r}} 0n:
      ((%Equal.sym(Sp.Spot, x, Sp.Head{{fresh, item, quick, due, h}}, Su.some_is(~Sp.Spot, x, Sp.Head{{fresh, item, quick, due, h}}, get)) : Limit(item, c, _)
        lim_own(item, c, h, le)), limits_none(r, item, c, no))
    case Con{{+x, +r}} 1n++i:
      (limit_lone(x, item, c, M.left(lone(Pl.kind(x), item), solo(Pl.kinds_of(r), i, item), no)), limits_solo(r, i, item, c, fresh, quick, due, h, M.right(lone(Pl.kind(x), item), solo(Pl.kinds_of(r), i, item), no), get, le))

def under_two(it: M.Item, +c: Nat, +s: Nat, +h: Nat, +a: Lim(it, M.Coal{{}}, c, h), +b: Lim(it, M.Sand{{}}, s, h)) -> Sp.Under(Sp.Tied{{c, s}}, it, h):
  match it:
    case M.Coal{{}}:
      a
    case M.Sand{{}}:
      b
    case M.Silicon{{}}:
      Unit{{}}

def held_two(x: Sp.Spot, +c: Nat, +s: Nat, +a: Limit(M.Coal{{}}, c, x), +b: Limit(M.Sand{{}}, s, x)) -> Held(Sp.Tied{{c, s}}, x):
  match x:
    case {sp(*SP5[0])}:
      Unit{{}}
    case {sp(*SP5[1])}:
      under_two(item, c, s, hh, a, b)
    case Sp.Drain{{+fresh, +quick, +side, +due, +s2}}:
      Unit{{}}
    case {sp(*SP5[3])}:
      Unit{{}}
    case {sp(*SP5[4])}:
      Unit{{}}

def unders_two(xs: +List<Sp.Spot>, +c: Nat, +s: Nat, +a: Limits(M.Coal{{}}, c, xs), +b: Limits(M.Sand{{}}, s, xs)) -> Unders(Sp.Tied{{c, s}}, xs):
  match xs:
    case Nil{{}}:
      Unit{{}}
    case Con{{+x, +r}}:
      (a1, a2) = a
      (b1, b2) = b
      (held_two(x, c, s, a1, b1), unders_two(r, c, s, a2, b2))

# ---- Without its credit ----

def zero_found(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +fresh: Bool, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +long: Bo.Long(S.h_r(e), item, quick), +get: {GET("zs","j","Sp.Head{fresh, item, quick, due, g}")}, +st: Pu.Stand(e, None{{}}, zs, w),
  fo: Sp.Found(S.h_r(e), Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Head{{fresh, item, quick, due, g}}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Pu.Stand(e, None{{}}, List.set(&2, Sp.Spot, zs, j, Sp.Head{{fresh, item, quick, due, 0n}}), w):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  +ru = {{Bo.head_runs(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit) : Sp.Runs(S.h_r(e), item, quick, p, c, due)}}
  Pd.stand_note(e, zs, w, j, p, c, c0, fresh, item, quick, due, g, 0n, get, g1, g2, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), item, quick, p, c, due, ru)),
    ((Bo.head_belt(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit), Sp.under_none(Sp.r_cap(S.h_r(e)), item, g, Bo.head_under(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit))), (ru, Bo.free_calm(S.h_r(e), item, quick, due, fresh, long, Bo.runs_tall(S.h_r(e), item, quick, p, c, due, ru)))), q, st)

law zero_head:
  for +e: S.Hall
  for +zs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +fresh: Bool
  for +item: M.Item
  for +quick: Bool
  for +due: Dr.Due
  for +g: Nat
  for +long: Bo.Long(S.h_r(e), item, quick)
  for +get: {GET("zs","j","Sp.Head{fresh, item, quick, due, g}")}
  for +st: Pu.Stand(e, None{{}}, zs, w)
  Pu.Stand(e, None{{}}, List.set(&2, Sp.Spot, zs, j, Sp.Head{{fresh, item, quick, due, 0n}}), w)

def zero_head(e, zs, w, j, fresh, item, quick, due, g, long, get, st):
  zero_found(e, zs, w, j, fresh, item, quick, due, g, long, get, st, Fi.found(e, None{{}}, zs, w, j, Sp.Head{{fresh, item, quick, due, g}}, get, st))

# ---- The other head ----

def item_of(x: Sp.Spot) -> M.Item:
  match x:
    case Sp.Head{{fresh, item, quick, due, h}}:
      item
    case o:
      M.Silicon{{}}

def get_other(xs: +List<Sp.Spot>, i: Nat, j: Nat, +x: Sp.Spot, +y: Sp.Spot, +z: Sp.Spot, +gi: {GET("xs","i","x")}, +gj: {GET("xs","j","y")}, +no: M.No(M.same_item(item_of(x), item_of(y))), +si: M.Yes(M.same_item(item_of(x), item_of(x)))) -> {GET("List.set(&2, Sp.Spot, xs, i, z)","j","y")}:
  match xs i j:
    case Nil{{}} a b:
      Empty.absurd({GET("List.set(&2, Sp.Spot, Nil{}, a, z)","b","y")}, Su.none_no(~Sp.Spot, x, gi))
    case Con{{+u, +r}} 0n 0n:
      Empty.absurd({GET("List.set(&2, Sp.Spot, u <> r, 0n, z)","0n","y")}, A.true_false(Equal.trans(Bool, True{{}}, M.same_item(item_of(x), item_of(x)), False{{}}, Equal.sym(Bool, M.same_item(item_of(x), item_of(x)), True{{}}, si),
        (%Equal.trans(Sp.Spot, y, u, x, Equal.sym(Sp.Spot, u, y, Su.some_is(~Sp.Spot, u, y, gj)), Su.some_is(~Sp.Spot, u, x, gi)) : {{M.same_item(item_of(x), item_of(_)) == False{{}} : Bool}}
          no))))
    case Con{{+u, +r}} 0n 1n++b:
      gj
    case Con{{+u, +r}} 1n++a 0n:
      gj
    case Con{{+u, +r}} 1n++a 1n++b:
      get_other(r, a, b, x, y, z, gi, gj, no, si)

# ---- The head by its kind ----

def Lead(+xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Dr.Due, +due => Sigma<&2, &2, Nat, +h => {GET("xs","j","Sp.Head{fresh, item, quick, due, h}")}>>>

def is_head(x: Sp.Spot) -> Bool:
  match x:
    case Sp.Head{{fresh, item, quick, due, h}}:
      True{{}}
    case o:
      False{{}}

def quick_of(x: Sp.Spot) -> Bool:
  match x:
    case Sp.Head{{fresh, item, quick, due, h}}:
      quick
    case o:
      False{{}}

def head_kind(x: Sp.Spot, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +gx: {GET("xs","j","x")}, +e: {{Pl.kind(x) == Sp.Head{{False{{}}, item, quick, Dr.D0{{}}, 0n}} : Sp.Spot}}) -> Lead(xs, j, item, quick):
  match x:
    case Sp.Head{{+fresh, +it, +qu, +due, +h}}:
      (fresh, (due, (h, (%Equal.cong(Sp.Spot, M.Item, y => item_of(y), Sp.Head{{False{{}}, it, qu, Dr.D0{{}}, 0n}}, Sp.Head{{False{{}}, item, quick, Dr.D0{{}}, 0n}}, e) : {GET("xs","j","Sp.Head{fresh, _, quick, due, h}")}
        %Equal.cong(Sp.Spot, Bool, y => quick_of(y), Sp.Head{{False{{}}, it, qu, Dr.D0{{}}, 0n}}, Sp.Head{{False{{}}, item, quick, Dr.D0{{}}, 0n}}, e) : {GET("xs","j","Sp.Head{fresh, it, _, due, h}")}
        gx))))
@@NOHEAD@@
def lead_kind(xs: +List<Sp.Spot>, j: Nat, +ys: +List<Sp.Spot>, +n: Nat, +item: M.Item, +quick: Bool, +same: {{List.get(&2, Sp.Spot, ys, n) == List.get(&2, Sp.Spot, xs, j) : {MB}}}, +h: {GET("Pl.kinds_of(xs)","j","Sp.Head{False{}, item, quick, Dr.D0{}, 0n}")}) -> Lead(ys, n, item, quick):
  match xs j:
    case Nil{{}} i:
      Empty.absurd(Lead(ys, n, item, quick), Su.none_no(~Sp.Spot, Sp.Head{{False{{}}, item, quick, Dr.D0{{}}, 0n}}, h))
    case Con{{+x, +r}} 0n:
      head_kind(x, ys, n, item, quick, same, Su.some_is(~Sp.Spot, Pl.kind(x), Sp.Head{{False{{}}, item, quick, Dr.D0{{}}, 0n}}, h))
    case Con{{+x, +r}} 1n++i:
      lead_kind(r, i, ys, n, item, quick, same, h)

law lead_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +item: M.Item
  for +quick: Bool
  for +kj: {GET("Pl.p_kinds(S.h_p(e))","j","Sp.Head{False{}, item, quick, Dr.D0{}, 0n}")}
  for +st: Pu.Stand(e, v, xs, w)
  Lead(xs, j, item, quick)

def lead_is(e, v, xs, w, j, item, quick, kj, st):
  lead_kind(xs, j, xs, j, item, quick, {{==}}, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : {GET("_","j","Sp.Head{False{}, item, quick, Dr.D0{}, 0n}")}
    kj))
'''
it=["Coal","Sand","Silicon"]
H=H.replace("@@LIMO@@\n","".join(f"    case M.{a}{{}} M.{b}{{}}:\n      "+(f"Empty.absurd(Lim(M.{a}{{}}, M.{a}{{}}, c, h), M.clash(no))" if a==b!="Silicon" else "Unit{}")+"\n" for a in it for b in it)+"\n")
H=H.replace("@@NOHEAD@@\n","".join(f"    case {sp(k,f).replace('+quick','+qu')}:\n      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(Sp.Spot, Bool, y => is_head(y), Pl.kind({sp(k,f,0).replace('quick','qu')}), Sp.Head{{False{{}}, item, quick, Dr.D0{{}}, 0n}}, e)))\n" for k,f in SP5 if k!="Head")+"\n")
H=H.replace("@@RT@@","\n  ".join("for "+x for x in RT.split(", ")))
EX3=EX+[f"import ./{f}.bend as {n}" for f,n in [("AutoPaid","Pd"),("AutoTally","Ta"),("AutoGoes","Go")]]
if __name__=="__main__":
    open('/home/user/mindustry-wiki/model/AutoTie.bend','w').write(imports(H,EX3)+H)
