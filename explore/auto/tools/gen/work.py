import sys,itertools; sys.path.insert(0,'/tmp/gen')
from feed import imports, EX
CT=[("Belt",3),("Smelt",5),("Held",7),("Lanes",5),("Stock",8),("Flips",4),("Lift",3),("Tray",6),("Still",0)]
def cell(n,k,plus=True): return f"B.{n}{{"+", ".join(("+" if plus else "")+f"y{i}" for i in range(k))+"}"
def cs(ty,yes,h="h"):
    o=""
    for n,k in CT:
        good=(n=="Smelt")==yes
        o+=f"    case {cell(n,k)}:\n      "+("{==}" if good else f"Empty.absurd({ty(cell(n,k,False))}, {'M.clash' if yes else 'A.true_false'}({h}))")+"\n"
    return o
H='''# The work of a tick, as the laws of the game count it on the crafts' clocks,
# is what the smelters did.

'''
ty1=lambda c:f"{{Lw.clocks({c} <> r) == Sp.clock_of({c}) <> Lw.clocks(r) : +List<U32>}}"
ty2=lambda c:f"{{Lw.clocks({c} <> r) == Lw.clocks(r) : +List<U32>}}"
H+=f'''def clock_melt(c: B.Cell, +r: +List<B.Cell>, +h: M.Yes(Sp.is_melt(c))) -> {ty1("c")}:
  match c:
{cs(ty1,True)}
def clock_other(c: B.Cell, +r: +List<B.Cell>, +h: M.No(Sp.is_melt(c))) -> {ty2("c")}:
  match c:
{cs(ty2,False)}
def belt_other(+c: B.Cell, +e: {{c == Sp.belt_cell(c) : B.Cell}}) -> M.No(Sp.is_melt(c)):
  %Equal.sym(B.Cell, c, Sp.belt_cell(c), e) : M.No(Sp.is_melt(_))
  {{==}}

def idle_other(+c: B.Cell, +n: Nat, +e: {{c == B.Belt{{M.Empty{{}}, M.one(), n}} : B.Cell}}) -> M.No(Sp.is_melt(c)):
  %Equal.sym(B.Cell, c, B.Belt{{M.Empty{{}}, M.one(), n}}, e) : M.No(Sp.is_melt(_))
  {{==}}

# did: the smelters that worked, work: what the laws count.
def Counts(+t: M.Timing, +did: Nat, +work: Nat) -> Data:
  M.Both(T.Le(did, work), Bk.Honest(t, work, did))

def none_new(t: M.Timing) -> Counts(t, 0n, 0n):
  match t:
    case M.Float{{}}:
      ({{==}}, Unit{{}})
    case M.Nominal{{}}:
      ({{==}}, {{==}})

def counts_add(t: M.Timing, +a: Nat, +b: Nat, +c: Nat, +d: Nat, x: Counts(t, a, b), y: Counts(t, c, d)) -> Counts(t, Nat.add(a, c), Nat.add(b, d)):
  match t:
    case M.Float{{}}:
      (x1, x2) = x
      (y1, y2) = y
      (A.add_le_add(a, b, c, d, x1, y1), Unit{{}})
    case M.Nominal{{}}:
      (x1, x2) = x
      (y1, y2) = y
      (A.add_le_add(a, b, c, d, x1, y1), A.add_le_add(b, a, d, c, x2, y2))

# ---- One smelter ----

def one_did(+t: M.Timing, +p0: U32) -> {{M.ones(U32.is_eq(T.pace(t, p0), T.pace(t, p0))) == 1n : Nat}}:
  %Equal.sym(Bool, U32.is_eq(T.pace(t, p0), T.pace(t, p0)), True{{}}, M.u32_same(T.pace(t, p0))) : {{M.ones(_) == 1n : Nat}}
  {{==}}

def same_counts(+t: M.Timing, +n: Nat, +e: {{n == 1n : Nat}}) -> Counts(t, 1n, n):
  %Equal.sym(Nat, n, 1n, e) : Counts(t, 1n, _)
  one_new(t)

def still(t: M.Timing, +p0: U32, +r: Nat, +c: Cr.Craft(t, r, p0)) -> Counts(t, 0n, M.ones(U32.is_eq(p0, T.pace(t, p0)))):
  match t:
    case M.Float{{}}:
      (A.zero_le(M.ones(U32.is_eq(p0, T.pace(M.Float{{}}, p0)))), Unit{{}})
    case M.Nominal{{}}:
      %Equal.sym(Bool, U32.is_eq(p0, T.pace(M.Nominal{{}}, p0)), False{{}}, Cr.craft_still(r, p0, c)) : Counts(M.Nominal{{}}, 0n, M.ones(_))
      ({{==}}, {{==}})

def melt_counts(did: Bool, +t: M.Timing, +p0: U32, +r: Nat, +c: Cr.Craft(t, r, Sp.moved(did, t, p0))) -> Counts(t, M.ones(did), M.ones(U32.is_eq(Sp.moved(did, t, p0), T.pace(t, p0)))):
  match did:
    case True{{}}:
      same_counts(t, M.ones(U32.is_eq(T.pace(t, p0), T.pace(t, p0))), one_did(t, p0))
    case False{{}}:
      still(t, p0, r, c)

# ---- One block ----

# work: what the rest counts. a, b: the lists of the clocks.
def Paces(+t: M.Timing, +did: Nat, +olds: +List<B.Cell>, +cells: +List<B.Cell>) -> Data:
  Counts(t, did, T.paced(t, Lw.clocks(olds), Lw.clocks(cells)))

def skip(+t: M.Timing, +did: Nat, +c0: B.Cell, +os: +List<B.Cell>, +c: B.Cell, +cs: +List<B.Cell>, +a: M.No(Sp.is_melt(c0)), +b: M.No(Sp.is_melt(c)), +h: Paces(t, did, os, cs)) -> Paces(t, did, c0 <> os, c <> cs):
  %Equal.sym(+List<U32>, Lw.clocks(c0 <> os), Lw.clocks(os), clock_other(c0, os, a)) : Counts(t, did, T.paced(t, _, Lw.clocks(c <> cs)))
  %Equal.sym(+List<U32>, Lw.clocks(c <> cs), Lw.clocks(cs), clock_other(c, cs, b)) : Counts(t, did, T.paced(t, Lw.clocks(os), _))
  h

def cook(+t: M.Timing, +d: Bool, +did: Nat, +c0: B.Cell, +os: +List<B.Cell>, +c: B.Cell, +cs: +List<B.Cell>, +rest: Nat, +a: M.Yes(Sp.is_melt(c0)), +b: M.Yes(Sp.is_melt(c)), +e: {{Sp.clock_of(c) == Sp.moved(d, t, Sp.clock_of(c0)) : U32}}, +cr: Cr.Craft(t, rest, Sp.clock_of(c)), +h: Paces(t, did, os, cs)) -> Paces(t, Nat.add(M.ones(d), did), c0 <> os, c <> cs):
  %Equal.sym(+List<U32>, Lw.clocks(c0 <> os), Sp.clock_of(c0) <> Lw.clocks(os), clock_melt(c0, os, a)) : Counts(t, Nat.add(M.ones(d), did), T.paced(t, _, Lw.clocks(c <> cs)))
  %Equal.sym(+List<U32>, Lw.clocks(c <> cs), Sp.clock_of(c) <> Lw.clocks(cs), clock_melt(c, cs, b)) : Counts(t, Nat.add(M.ones(d), did), T.paced(t, Sp.clock_of(c0) <> Lw.clocks(os), _))
  counts_add(t, M.ones(d), M.ones(U32.is_eq(Sp.clock_of(c), T.pace(t, Sp.clock_of(c0)))), did, T.paced(t, Lw.clocks(os), Lw.clocks(cs)),
    (%Equal.sym(U32, Sp.clock_of(c), Sp.moved(d, t, Sp.clock_of(c0)), e) : Counts(t, M.ones(d), M.ones(U32.is_eq(_, T.pace(t, Sp.clock_of(c0)))))
      melt_counts(d, t, Sp.clock_of(c0), rest, (%e : Cr.Craft(t, rest, _)
        cr))), h)

def smelt_is(+c: B.Cell, +a: Nat, +b: Nat, +m: Nat, +p: U32, +u: Nat, +e: {{c == B.Smelt{{a, b, m, p, u}} : B.Cell}}) -> M.Yes(Sp.is_melt(c)):
  %Equal.sym(B.Cell, c, B.Smelt{{a, b, m, p, u}}, e) : M.Yes(Sp.is_melt(_))
  {{==}}

def cook_fit(+r: Sp.Rule, +p: B.Part, +c0: B.Cell, +os: +List<B.Cell>, +c: B.Cell, +cs: +List<B.Cell>, +fresh: Bool, +d: Bool, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +did: Nat, +h: Paces(Sp.r_t(r), did, os, cs), fit: Sp.Melts(r, p, c, c0, fresh, d, coal, sand, made, steps, rest)) -> Paces(Sp.r_t(r), Nat.add(M.ones(d), did), c0 <> os, c <> cs):
  (ep, x1) = fit
  (ec, x2) = x1
  (tens, x3) = x2
  (cr, x4) = x3
  (e1, x5) = x4
  (x6, old) = x5
  (mc, ck) = x6
  cook(Sp.r_t(r), d, did, c0, os, c, cs, rest, mc, smelt_is(c, coal, sand, made, Sp.clock_of(c), Sp.turn_of(c), ec), ck, cr, h)

def runs_other(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, h: Sp.Runs(r, item, quick, p, c, due)) -> M.No(Sp.is_melt(c)):
  (a, h1) = h
  (b, h2) = h1
  belt_other(c, b)

def block(x: Sp.Spot, +r: Sp.Rule, +p: B.Part, +c0: B.Cell, +os: +List<B.Cell>, +c: B.Cell, +cs: +List<B.Cell>, +did: Nat, +h: Paces(Sp.r_t(r), did, os, cs), fit: Sp.Fit(r, p, x, c, c0)) -> Paces(Sp.r_t(r), Nat.add(Ta.val(Ta.Did{{}}, x), did), c0 <> os, c <> cs):
  match x:
    case Sp.Melt{{+fresh, +d, +o, +g, +coal, +sand, +made, +steps, +rest}}:
      cook_fit(r, p, c0, os, c, cs, fresh, d, coal, sand, made, steps, rest, did, h, fit)
    case Sp.Head{{+fresh, +item, +quick, +due, +hh}}:
      (a, h1) = fit
      (nm, u) = a
      (ru, k) = h1
      skip(Sp.r_t(r), did, c0, os, c, cs, nm, runs_other(r, item, quick, p, c, due, ru), h)
    case Sp.Drain{{+fresh, +quick, +side, +due, +s}}:
      (nm, h1) = fit
      (ru, k) = h1
      skip(Sp.r_t(r), did, c0, os, c, cs, nm, runs_other(r, M.Silicon{{}}, quick, p, c, due, ru), h)
    case Sp.Idle{{+fresh}}:
      (nm, h1) = fit
      (tr, e) = h1
      skip(Sp.r_t(r), did, c0, os, c, cs, nm, idle_other(c, Sp.nap_of(c), e), h)
    case Sp.Rest{{}}:
      (nm, h1) = fit
      (nc, e) = h1
      skip(Sp.r_t(r), did, c0, os, c, cs, nm, nc, h)

law work_is:
  for parts: +List<B.Part>
  for xs: +List<Sp.Spot>
  for cells: +List<B.Cell>
  for olds: +List<B.Cell>
  for +r: Sp.Rule
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +k: Nat
  for h: Sp.Good(parts, xs, cells, olds, r, todo, done, k)
  Paces(Sp.r_t(r), Ta.sum(xs, Ta.Did{{}}), olds, cells)

def work_is(parts, xs, cells, olds, r, todo, done, k, h):
  match parts xs cells olds:
    case Nil{{}} Nil{{}} Nil{{}} Nil{{}}:
      none_new(Sp.r_t(r))
    case Con{{+p, +ps}} Con{{+x, +xr}} Con{{+c, +cs}} Con{{+c0, +os}}:
      (hd, tl) = h
      (fit, q) = hd
      block(x, r, p, c0, os, c, cs, Ta.sum(xr, Ta.Did{{}}), work_is(ps, xr, cs, os, r, todo, done, 1n+k, tl), fit)
'''
H=H.replace("  one_new(t)","  one_new(t)").replace("def same_counts",'''def one_new(t: M.Timing) -> Counts(t, 1n, 1n):
  match t:
    case M.Float{}:
      ({==}, Unit{})
    case M.Nominal{}:
      ({==}, {==})

def same_counts''',1)
for t in itertools.product([0,1],repeat=4):
    if len(set(t))==1: continue
    hd=["p","x","c","c0"]; tl=["ps","xr","cs","os"]
    pat=" ".join("Nil{}" if not b else "Con{+%s, +%s}"%(hd[i],tl[i]) for i,b in enumerate(t))
    v=["Nil{}" if not b else f"{hd[i]} <> {tl[i]}" for i,b in enumerate(t)]
    H+=f"    case {pat}:\n      Empty.absurd(Paces(Sp.r_t(r), Ta.sum({v[1]}, Ta.Did{{}}), {v[3]}, {v[2]}), h)\n"
EX3=EX+[f"import ./{f}.bend as {n}" for f,n in [("AutoTally","Ta"),("AutoBooks","Bk"),("Craft","Cr"),("Law","Lw")]]
if __name__=="__main__":
    open('/home/user/mindustry-wiki/model/AutoWork.bend','w').write(imports(H,EX3)+H)
