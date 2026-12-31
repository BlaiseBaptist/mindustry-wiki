# The sinks behind the outlets are updated too: an Idle spot is an unused belt
# or a block that does nothing (applied once to the generated files).
import re
D='/home/user/mindustry-wiki/model/'
def ed(f,*rs):
    s=open(D+f+'.bend').read()
    for a,b in rs:
        assert s.count(a)==1,(f,s.count(a),a[:80]); s=s.replace(a,b)
    open(D+f+'.bend','w').write(s)
def cut(f,start,end,new):
    s=open(D+f+'.bend').read(); i=s.index(start); j=s.index(end,i+1) if end else len(s)
    open(D+f+'.bend','w').write(s[:i]+new+s[j:])
ed('AutoSpot',("      M.Both(M.No(is_melt(c0)), M.Both(M.Yes(is_track(part)), {cell == B.Belt{M.Empty{}, M.one(), nap_of(cell)} : B.Cell}))","      M.Both(M.No(is_melt(c0)), Lazy(part, cell))"),
 ("def is_track(p: B.Part) -> Bool:","""# The item sinks, and what else does nothing when it is updated.
def is_end(p: B.Part) -> Bool:
  match p:
    case B.Sink{}:
      True{}
    case B.Fixed{}:
      True{}
    case o:
      False{}

def is_track(p: B.Part) -> Bool:"""),
 ("def Fit(","""# A belt nobody uses, or a block that does nothing.
def Lazy(+part: B.Part, +cell: B.Cell) -> Data:
  St.OneOf(M.Both(M.Yes(is_track(part)), {cell == B.Belt{M.Empty{}, M.one(), nap_of(cell)} : B.Cell}), M.Both(M.Yes(is_end(part)), {cell == B.Still{} : B.Cell}))

def Fit("""),
 ("      (n, r) = h\n      (a, y) = r\n      track_plain(p, a)","      (n, r) = h\n      lazy_plain(p, c, r)"),
 ("# A spot that isn't Rest is no gate.","""def end_plain(p: B.Part, h: M.Yes(is_end(p))) -> M.Yes(Mo.plain(Some{p})):
  match p:
    case B.Gate{kind, set, near}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Gate{kind, set, near}})), M.clash(h))
    case B.Track{y0, y1, y2, y3, y4}:
      {==}
    case B.Sink{}:
      {==}
    case B.Oven{y0, y1, y2, y3}:
      {==}
    case B.Hub{y0}:
      {==}
    case B.Cross{y0}:
      {==}
    case B.Span{y0, y1, y2, y3, y4}:
      {==}
    case B.Lifter{y0, y1, y2}:
      {==}
    case B.Stack{y0, y1, y2}:
      {==}
    case B.Fixed{}:
      {==}

def lazy_plain(+p: B.Part, +c: B.Cell, h: Lazy(p, c)) -> M.Yes(Mo.plain(Some{p})):
  match h:
    case Inl{x}:
      (a, y) = x
      track_plain(p, a)
    case Inr{x}:
      (a, y) = x
      end_plain(p, a)

# A spot that isn't Rest is no gate."""))
cut('AutoDoze',"def empty_idle(","# x: its spot, awake","")
cut('AutoDoze',"def track_goes(","def head_dozes_go(","")
cut('AutoDoze',"def idle_dozes_go(",None,'''# d: what the update leaves of the block.
def idle_ends_go(+e: S.Hall, +i: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +n: Nat, +top: Nat, +p0: B.Part, +d: B.Cell, +gp0: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p0} : Maybe<&2, B.Part>}, +lz: Sp.Lazy(p0, d), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w),
  fo: Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, Sp.Idle{True{}}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Dozed(e, i, Sp.Idle{False{}}, xs, n, top, Sl.sold_of(w), B.settle(i, B.Moved{d, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  (nm, r) = fit
  doze_end(e, i, xs, w, n, top, p0, c, c0, Sp.Idle{True{}}, Sp.Idle{False{}}, d, get, gp0, g2, g3, Sp.lazy_plain(p0, d, lz), {==}, {==}, {==}, {==}, {==}, (nm, lz), q, st, fu)

def idle_ends(+e: S.Hall, +i: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +n: Nat, +top: Nat, +p0: B.Part, +d: B.Cell, +gp0: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p0} : Maybe<&2, B.Part>}, +lz: Sp.Lazy(p0, d), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w)) -> Dozed(e, i, Sp.Idle{False{}}, xs, n, top, Sl.sold_of(w), B.settle(i, B.Moved{d, w})):
  idle_ends_go(e, i, xs, w, n, top, p0, d, gp0, lz, get, st, fu, Fi.found(e, Some{i}, xs, w, i, Sp.Idle{True{}}, get, st))

# nap: how long it dozed before.
def idle_dozes(+e: S.Hall, +t: B.Tick, +i: Nat, +speed: U32, +lim: U32, +ln: B.Lane, +xs: +List<Sp.Spot>, +w: B.Work, +n: Nat, +top: Nat, +nap: Nat, +p0: B.Part, +gp0: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p0} : Maybe<&2, B.Part>}, +tr: M.Yes(Sp.is_track(p0)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w)) ->
    Dozed(e, i, Sp.Idle{False{}}, xs, n, top, Sl.sold_of(w), B.settle(i, B.roll(M.Empty{}, nap, speed, lim, S.h_parts(e), t, ln, w))):
  idle_ends(e, i, xs, w, n, top, p0, B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, gp0, Inl{(tr, {==})}, get, st, fu)
''')
s=open(D+'AutoVisit.bend').read()
i=s.index("def idle_goes("); j=s.index("def visit_idle("); k=s.find("\n\n",j)
b=s[i:j]; v=s[j:k]
GP=", +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}"
b=b.replace("+get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>})","+get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>}"+GP+")",1)
b=b.replace("top, nap, get, st, fu))","top, nap, B.Track{speed, armored, rot, front, aligned}, gp, tr, get, st, fu))")
e=b.replace("def idle_goes(","def still_goes(").replace(", +nap: Nat, +tr: M.Yes(Sp.is_track(p))",", +tr: M.Yes(Sp.is_end(p))").replace("B.Belt{M.Empty{}, M.one(), nap}","B.Still{}")
a0=e.index("    case B.Track{"); a1=e.index("    case B.Oven{")
e=e[:a0]+"    case B.Track{+speed, +armored, +rot, +front, +aligned}:\n      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Track{speed, armored, rot, front, aligned}}, B.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))\n"+e[a1:]
for q in ("Sink","Fixed"):
    a0=e.index(f"    case B.{q}{{}}:"); a1=e.index("\n",e.index("\n",a0)+1)
    e=e[:a0]+f"    case B.{q}{{}}:\n      idle_dozed(e, B.warm_of(t), v, top, n, xs, w, i, B.settle(i, B.Moved{{B.Still{{}}, w}}), ou, le, get, Dz.idle_ends(e, i, xs, w, n, top, B.{q}{{}}, B.Still{{}}, gp, Inr{{({{==}}, {{==}})}}, get, st, fu))"+e[a1:]
v0=v.index("  (a, x1) = fit")
sig=v[:v0]
args=re.match(r"def visit_idle\((.*)fit: Sp\.Fit",sig,re.S).group(1)
lz=sig.replace("def visit_idle(","def visit_lazy(").replace("fit: Sp.Fit(S.h_r(e), p, Sp.Idle{True{}}, c, c0)","fit: Sp.Lazy(p, c)")
GO="Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, _, S.h_parts(e), t, i, w)))"
lz+=f'''  match fit:
    case Inl{{x}}:
      (tr, ec) = x
      %Equal.sym(B.Cell, c, B.Belt{{M.Empty{{}}, M.one(), Sp.nap_of(c)}}, ec) : {GO}
      idle_goes(p, e, t, v, top, n, xs, w, i, Sp.nap_of(c), tr, st, ou, fu, le, get, gp)
    case Inr{{x}}:
      (tr, ec) = x
      %Equal.sym(B.Cell, c, B.Still{{}}, ec) : {GO}
      still_goes(p, e, t, v, top, n, xs, w, i, tr, st, ou, fu, le, get, gp)

'''
names=re.findall(r"\+(\w+): ",re.sub(r"\{[^{}]*(\{[^{}]*(\{[^{}]*\}[^{}]*)*\}[^{}]*)*\}","T",args))
v=sig+f"  (a, x1) = fit\n  visit_lazy({', '.join(names)}, x1)"
open(D+'AutoVisit.bend','w').write(s[:i]+b+e+lz+v+s[k:])
cut('AutoWake',"def idle_go(","def melt_all(",'''def lazy_calm(+p: B.Part, +c: B.Cell, h: Sp.Lazy(p, c)) -> M.No(Sp.is_melt(c)):
  match h:
    case Inl{x}:
      (b, e) = x
      Equal.cong(B.Cell, Bool, y => Sp.is_melt(y), c, B.Belt{M.Empty{}, M.one(), Sp.nap_of(c)}, e)
    case Inr{x}:
      (b, e) = x
      Equal.cong(B.Cell, Bool, y => Sp.is_melt(y), c, B.Still{}, e)

def idle_new(+p: B.Part, +c: B.Cell, +c0: B.Cell, h: M.Both(M.No(Sp.is_melt(c0)), Sp.Lazy(p, c))) -> M.Both(M.No(Sp.is_melt(c)), Sp.Lazy(p, c)):
  (a, h1) = h
  +l = h1
  (lazy_calm(p, c, l), l)

''')
ed('AutoPlan',("    case Sp.Idle{fresh}:\n      Sp.is_track(b)","    case Sp.Idle{fresh}:\n      Sp.is_track(b) || Sp.is_end(b)"))
