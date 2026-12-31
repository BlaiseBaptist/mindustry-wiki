import re
o='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetLand.bend as L
import ./NetPut.bend as Pu
import ./NetSeam.bend as N
import ./NetShut.bend as Sh
import ./NetState.bend as S
import ./Oven.bend as Ov
import ./Stock.bend as St
import ./Timing.bend as T

# What a smelter's silicon does to the state of any print: n items went onto
# the belts of the smelter's rope.

# One silicon goes on a belt of the rope; td: the blocks still to come.
def Laying(+rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>) -> Data:
  Sigma<&2, &2, Nat, +k => Sigma<&2, &2, S.Slab, +x => Sigma<&2, &2, M.Load, +load => Sigma<&2, &2, Bool, +side => Sigma<&2, &2, +List<S.Spot>, +fs =>
    M.Both(M.Yes(L.among(k, rope)), M.Both({S.get(zs, k) == Some{S.OnSlab{x}} : Maybe<&2, S.Spot>}, M.Both(M.Yes(M.open(S.s_low(x), side)), M.Both({M.push(S.s_load(x), M.Silicon{}, M.entry(side)) == Some{load} : Maybe<&2, M.Load>}, M.Both(S.Flat(zs, fs),
      M.Both({ys == S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs) : +List<S.Spot>}, {td == M.wake(Nat.is_eq(S.s_nap(x), 60n), k, todo) : +List<Nat>}))))))>>>>>

def Poured(n: Nat, +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>) -> Data:
  match n:
    case 0n:
      M.Both(S.Flat(zs, ys), {td == todo : +List<Nat>})
    case 1n+m:
      Sigma<&2, &2, +List<S.Spot>, +ms => Sigma<&2, &2, +List<Nat>, +mt => M.Both(Poured(m, rope, zs, todo, ms, mt), Laying(rope, ms, mt, ys, td))>>

# ---- The kinds stay ----

def laying_kinds(+rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, h: Laying(rope, zs, todo, ys, td)) -> {S.kinds(zs) == S.kinds(ys) : +List<S.Role>}:
  (+k, (+x, (+load, (+side, (+fs, (+am, (+g, (+op, (+pu, (+flat, (+e, et))))))))))) = h
  %Equal.sym(+List<S.Spot>, ys, S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs), e) : {S.kinds(zs) == S.kinds(_) : +List<S.Role>}
  Equal.trans(+List<S.Role>, S.kinds(zs), S.kinds(fs), S.kinds(S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs)), S.flat_kinds(zs, fs, flat),
    KINDSET)

def poured_kinds(n: Nat, +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, h: Poured(n, rope, zs, todo, ys, td)) -> {S.kinds(zs) == S.kinds(ys) : +List<S.Role>}:
  match n h:
    case 0n x:
      (+flat, e) = x
      S.flat_kinds(zs, ys, flat)
    case 1n++m x:
      (+ms, (+mt, (+p, l))) = x
      Equal.trans(+List<S.Role>, S.kinds(zs), S.kinds(ms), S.kinds(ys), poured_kinds(m, rope, zs, todo, ms, mt, p), laying_kinds(rope, ms, mt, ys, td, l))

# ---- The same but for flips, backwards ----

def same_sym(x: S.Spot, y: S.Spot, h: S.Same(x, y)) -> S.Same(y, x):
SAMESYM
def flat_sym(xs: +List<S.Spot>, ys: +List<S.Spot>, +h: S.Flat(xs, ys)) -> S.Flat(ys, xs):
  match xs ys:
    case Nil{} Nil{}:
      Unit{}
    case Con{+x, +r} Con{+y, +s}:
      (same_sym(x, y, M.fst(S.Same(x, y), S.Flat(r, s), h)), flat_sym(r, s, M.snd(S.Same(x, y), S.Flat(r, s), h)))
    case Nil{} Con{+y, +s}:
      Empty.absurd(S.Flat(Con{y, s}, Nil{}), h)
    case Con{+x, +r} Nil{}:
      Empty.absurd(S.Flat(Nil{}, Con{x, r}), h)

def jams_back(rope: +List<Nat>, +zs: +List<S.Spot>, +ys: +List<S.Spot>, +flat: S.Flat(ys, zs), h: Sh.Jams(ys, rope)) -> Sh.Jams(zs, rope):
  match rope h:
    case Nil{} u:
      Unit{}
    case Con{+k, +r} u:
      (+j, rest) = u
      (+x, (+g, s)) = j
      ((x, (S.flat_get(ys, zs, k, S.OnSlab{x}, flat, g, {==}), s)), jams_back(r, zs, ys, flat, rest))

# ---- The smelter that gives ----

# What the plan says about the smelter at i: near are its neighbours, rope the belts its silicon can go on.
def OvenPlan(+t: M.Timing, +ps: +List<B.Part>, +ks: +List<S.Role>, +i: Nat, +near: +List<B.Way>, +ws: +List<B.Way>, +rope: +List<Nat>) -> Data:
  M.Both(S.Fits(t, ks, ps), M.Both(Sh.Mixed(near, ws), M.Both(M.Yes(L.allow_ways(ps, B.plain(i), ks, M.Silicon{}, L.Belts{}, rope, ws)), M.Yes(Sh.cover(ps, B.plain(i), M.Silicon{}, L.Belts{}, ks, ws, rope)))))

type Hand is Data:
  Hand{t: M.Timing, ps: +List<B.Part>, b: N.Beat, k: B.Tick, i: Nat, near: +List<B.Way>, ws: +List<B.Way>, rope: +List<Nat>, zs: +List<S.Spot>, done: +List<Nat>, todo: +List<Nat>, sold: Nat}

def oven_of(h: Hand) -> Ov.Oven:
  match h:
    case Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}:
      Ov.Oven{ps, k, i, near}

def Gave(h: Hand, +n: Nat, +r: B.Work) -> Data:
  match h:
    case Hand{+t, +ps, +b, k, +i, +near, +ws, +rope, +zs, +done, +todo, +sold}:
      Sigma<&2, &2, +List<S.Spot>, +ys => Sigma<&2, &2, +List<Nat>, +td => M.Both({r == S.work(b, ys, done, td, sold) : B.Work}, M.Both(OvenPlan(t, ps, S.kinds(ys), i, near, ws, rope), Poured(n, rope, zs, todo, ys, td)))>>

def NoRoom(h: Hand) -> Data:
  match h:
    case Hand{t, ps, b, k, i, near, ws, +rope, +zs, done, todo, sold}:
      Sh.Jams(zs, rope)

def gave_valves(h: Hand, +n: Nat, +r: B.Work, +g: Gave(h, n, r)) -> Mo.Valves(Ov.parts_of(oven_of(h)), B.cells_of(r)):
  match h:
    case Hand{+t, +ps, +b, +k, +i, +near, +ws, +rope, +zs, +done, +todo, +sold}:
      gave_valves_go(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, n, r, g)

def gave_pass(h: Hand, +n: Nat, +a: B.Work, +r: B.Work, +g: Gave(h, n, a), x: Ov.Sends(oven_of(h), a, r)) -> Gave(h, 1n+n, r):
  match h:
    case Hand{+t, +ps, +b, +k, +i, +near, +ws, +rope, +zs, +done, +todo, +sold}:
      gave_pass_go(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, n, a, r, g, x)

def gave_none(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +k: B.Tick, +i: Nat, +near: +List<B.Way>, +ws: +List<B.Way>, +rope: +List<Nat>, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +pl: OvenPlan(t, ps, S.kinds(zs), i, near, ws, rope)) ->
    Gave(Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}, 0n, S.work(b, zs, done, todo, sold)):
  (zs, (todo, ({==}, (pl, (S.flat_refl(zs), {==})))))

# Nobody took it.
def stuck_says(h: Hand, n: Nat, +r: B.Work, +g: Gave(h, n, r), +no: Ov.Stuck(oven_of(h), r)) -> St.OneOf(T.Le(1n, n), NoRoom(h)):
  match h n:
    case Hand{+t, +ps, +b, +k, +i, +near, +ws, +rope, +zs, +done, +todo, +sold} 0n:
      Inr{stuck_go(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, r, g, no)}
    case Hand{+t, +ps, +b, +k, +i, +near, +ws, +rope, +zs, +done, +todo, +sold} 1n++m:
      Inl{A.zero_le(m)}
'''
V="+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +k: B.Tick, +i: Nat, +near: +List<B.Way>, +ws: +List<B.Way>, +rope: +List<Nat>, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat"
H="Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}"
pre=f'''def gave_valves_go({V}, +n: Nat, +r: B.Work, g: Gave({H}, n, r)) -> Mo.Valves(ps, B.cells_of(r)):
  (+ys, (+td, (+e, (+pl, po)))) = g
  %Equal.sym(B.Work, r, S.work(b, ys, done, td, sold), e) : Mo.Valves(ps, B.cells_of(_))
  S.valves_at(t, b, ys, ps, M.fst(S.Fits(t, S.kinds(ys), ps), M.Both(Sh.Mixed(near, ws), M.Both(M.Yes(L.allow_ways(ps, B.plain(i), S.kinds(ys), M.Silicon{{}}, L.Belts{{}}, rope, ws)), M.Yes(Sh.cover(ps, B.plain(i), M.Silicon{{}}, L.Belts{{}}, S.kinds(ys), ws, rope)))), pl))

def strike({V}, +a: B.Work, +r: B.Work, +ys: +List<S.Spot>, +td: +List<Nat>, +e: {{a == S.work(b, ys, done, td, sold) : B.Work}}, pl: OvenPlan(t, ps, S.kinds(ys), i, near, ws, rope), x: Ov.Sends(oven_of({H}), a, r)) ->
    Pu.Laid(b, ys, done, td, sold, rope, r):
  (+fits, (+mix, (+al, co))) = pl
  (+y, z) = x
  (ny, l) = z
  Pu.lays(t, ps, k, b, ys, done, td, sold, rope, r,
    L.strikes(t, ps, k, b, ys, done, td, sold, M.Silicon{{}}, L.Belts{{}}, rope, Mo.beyond(ps, B.plain(i), M.Silicon{{}}, y), r, fits, Sh.real_beyond(ps, B.plain(i), M.Silicon{{}}, y),
      L.allow_near(ps, B.plain(i), S.kinds(ys), M.Silicon{{}}, L.Belts{{}}, rope, ws, y, Sh.mixed_in(near, ws, mix, y, ny), al),
      (%e : Mo.Landing(ps, k, M.Silicon{{}}, Mo.beyond(ps, B.plain(i), M.Silicon{{}}, y), _, r)
        l)))

def poured_on({V}, +n: Nat, +r: B.Work, +ys: +List<S.Spot>, +td: +List<Nat>, +pl: OvenPlan(t, ps, S.kinds(ys), i, near, ws, rope), +po: Poured(n, rope, zs, todo, ys, td), h: Pu.Laid(b, ys, done, td, sold, rope, r)) -> Gave({H}, 1n+n, r):
  (+j, (+x, (+load, (+side, (+fs, (+am, (+g, (+op, (+pu, (+flat, e)))))))))) = h
  +vs = {{S.set(j, S.OnSlab{{Pu.loaded(x, load)}}, fs) : +List<S.Spot>}}
  +vt = {{M.wake(Nat.is_eq(S.s_nap(x), 60n), j, td) : +List<Nat>}}
  +la = {{(j, (x, (load, (side, (fs, (am, (g, (op, (pu, (flat, ({{==}}, {{==}}))))))))))) : Laying(rope, ys, td, vs, vt)}}
  (vs, (vt, (e, ((%laying_kinds(rope, ys, td, vs, vt, la) : OvenPlan(t, ps, _, i, near, ws, rope)
    pl), (ys, (td, (po, la)))))))

def gave_pass_go({V}, +n: Nat, +a: B.Work, +r: B.Work, g: Gave({H}, n, a), x: Ov.Sends(oven_of({H}), a, r)) -> Gave({H}, 1n+n, r):
  (+ys, (+td, (+e, (+pl, +po)))) = g
  poured_on(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, n, r, ys, td, pl, po, strike(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, a, r, ys, td, e, pl, x))

def stuck_pl({V}, +r: B.Work, +ys: +List<S.Spot>, +td: +List<Nat>, +e: {{r == S.work(b, ys, done, td, sold) : B.Work}}, pl: OvenPlan(t, ps, S.kinds(ys), i, near, ws, rope), +flat: S.Flat(zs, ys), +no: Ov.Stuck(oven_of({H}), r)) -> Sh.Jams(zs, rope):
  (+fits, (+mix, (+al, co))) = pl
  jams_back(rope, zs, ys, flat_sym(zs, ys, flat), Sh.jams(rope, t, ps, b, ys, B.plain(i), near, ws, fits, mix, co, (%e : Mo.Nobody(near, ps, B.cells_of(_), B.plain(i), M.Silicon{{}})
    no)))

def stuck_go({V}, +r: B.Work, g: Gave({H}, 0n, r), +no: Ov.Stuck(oven_of({H}), r)) -> Sh.Jams(zs, rope):
  (+ys, (+td, (+e, (+pl, (+flat, et))))) = g
  stuck_pl(t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, r, ys, td, e, pl, flat, no)

'''
pre=pre.replace("(+e, (+pl, +po))","(+e, (+pl, po))")
o=o.replace("def gave_valves(h",pre+"def gave_valves(h",1)

D=[("OnStove","x"),("OnEnd","x"),("OnLink","x"),("OnSlab","x"),("OnClaw","x"),("OnGate","f"),("OnBare","nap"),("OnStill",None)]
ss="  match x:\n"; gg="  match y:\n"
for a,v in D:
    p=f"S.{a}{{{'+'+v if v else ''}}}"; q=f"S.{a}{{{v or ''}}}"
    ss+=f"    case {p}:\n      "+(f"gate_back(y, {v}, h)\n" if a=="OnGate" else f"%h : S.Same(_, {q})\n      S.same_refl({q})\n")
    gg+=f"    case {p}:\n      "+("{==}\n" if a=="OnGate" else f"Empty.absurd(S.Same({q}, S.OnGate{{f}}), A.true_false(Equal.cong(S.Role, Bool, r => is_gate(r), S.AGate{{}}, S.kind({q}), e)))\n")
gb="""def is_gate(r: S.Role) -> Bool:
  match r:
    case S.AGate{}:
      True{}
    case o:
      False{}

def gate_back(y: S.Spot, +f: B.Sides, +e: {S.AGate{} == S.kind(y) : S.Role}) -> S.Same(y, S.OnGate{f}):
"""+gg+"\n"
o=o.replace("def same_sym(x: S.Spot, y: S.Spot, h:",gb+"def same_sym(x: S.Spot, +y: S.Spot, +h:")
o=o.replace("SAMESYM",ss)
o=o.replace("KINDSET","Equal.sym(+List<S.Role>, S.kinds(S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs)), S.kinds(fs), S.kind_set(fs, k, S.OnSlab{Pu.loaded(x, load)}, S.OnSlab{x}, S.flat_get(zs, fs, k, S.OnSlab{x}, flat, g, {==}), {==}))")
open("model/NetPan.bend","w").write(o)

# the cook
c=open("model/FiveCook.bend").read()
a=c.index("# One step nearer."); b1=c.index("def NoRoom("); b2=c.index("# On the fifth tick nothing waits")
d1=c.index("# ---- The belt took nothing ----"); d2=c.index("# ---- The craft ----")
body=c[a:b1]+c[b2:d1]+c[d2:]
body=body.replace("Fb.","Pa.").replace("NoRoom(","Pa.NoRoom(").replace("stuck_says(","Pa.stuck_says(")
h="""import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetPan.bend as Pa
import ./Oven.bend as Ov
import ./Stock.bend as St
import ./Timing.bend as T

# A smelter's update in any print, in numbers: what it used and made, how far its
# craft is, and how many silicon went to its belts. FiveCook.bend for any plant.

"""
open("model/NetCook.bend","w").write(h+body)
