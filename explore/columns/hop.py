B=["Smelter","Node","Conveyor","Titanium","Armored","Plastanium","Junction","Bridge","Phase","Sorter","Inverted","Router","Distributor","Overflow","Underflow","Unloader","Driver","Void"]
hd=open('model/LastStep.bend').read()
o='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastGive.bend as I
import ./LastPlace.bend as G
import ./LastSeat.bend as S
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastTake.bend as U
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# From one own block to another: through a side, by a link, or as a stack.

def side_some(m: Maybe<&2, Game.Rot>, +o: Game.Rot, h: M.Yes(H.on_side(m, o))) -> {m == Some{o} : Maybe<&2, Game.Rot>}:
  match m:
    case None{}:
      S.false_yes({None{} == Some{o} : Maybe<&2, Game.Rot>}, h)
    case Some{+d}:
      %C.rot_true(d, o, h) : {Some{d} == Some{_} : Maybe<&2, Game.Rot>}
      {==}

def Rests(+a: Game.Rot, +d: Game.Rot, +n: Nat) -> Data:
  M.Both({a == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat}))

def rests_d(+a: Game.Rot, +d: Game.Rot, +n: Nat, h: Rests(a, d, n)) -> {a == Game.East{} : Game.Rot}:
  (x, y) = h
  x

def rests_n(+a: Game.Rot, +d: Game.Rot, +n: Nat, h: Rests(a, d, n)) -> {0n == n : Nat}:
  (x, y) = h
  (z, w) = y
  w

# ---- What some kinds are ----

def span_kind(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat) -> M.Yes(K.ask(K.Spans{}, W.link_kind(w, g, lx, ly, ts, n))):
  match w:
    case None{}:
      {==}
    case Some{B.Way{k, d}}:
      {==}

def tray_yes(b: Bool, h: M.Yes(b)) -> {W.tray_if(b) == K.Tray{} : K.K}:
  match b:
    case True{}:
      {==}
    case False{}:
      S.false_yes({W.tray_if(False{}) == K.Tray{} : K.K}, h)

'''
def T(b): return f"B.Tile{{B.{b}{{}}, x, y, r, i, to, ls}}"
def table(name,args,goal,hyp,good,call=""):
    s=f"def {name}(t: B.Tile, {args}) -> {goal('t','B.block_of(t)')}:\n  match t:\n    case B.Tile{{b, +x, +y, +r, +i, +to, +ls}}:\n      match b:\n"
    for b in B:
        g=goal(T(b),f"B.{b}{{}}")
        s+=f"        case B.{b}{{}}:\n          "+(good(b) if good(b) else f"S.false_yes({g}, {hyp})")+"\n"
    return s+"\n"
o+="# A bridge or a phase conveyor.\n"
o+=table("spans","+k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +h: M.Yes(C.is_span(B.block_of(t)))",
  lambda t,b:f"M.Yes(K.ask(K.Spans{{}}, W.kind({t}, k, g, lx, ly, ts, n)))","h",
  lambda b: f"span_kind(B.link_way(ts, {T(b)}), g, lx, ly, ts, n)" if b in("Bridge","Phase") else None)
o+=table("span_link","+k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +h: M.Yes(C.is_span(B.block_of(t)))",
  lambda t,b:f"{{W.kind({t}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, {t}), g, lx, ly, ts, n) : K.K}}","h",
  lambda b: "{==}" if b in("Bridge","Phase") else None)
def st(name,test,goods,doc):
    return doc+table(name,f"+d: Game.Rot, +n: Nat, +a: Game.Rot, +h: M.Yes({test}(B.block_of(t))), +p: M.Yes(I.poised(B.block_of(t), d, n))",
      lambda t,b:f"M.Both({{W.dir_if(W.steers({b}), a) == Game.East{{}} : Game.Rot}}, M.Both({{Game.East{{}} == d : Game.Rot}}, {{0n == n : Nat}}))","h",
      lambda b: "({==}, T.east_is(d, n, p))" if b in goods else None)
o+=st("span_rests","C.is_span",("Bridge","Phase"),"# It holds an item in one way only; so does a plastanium conveyor.\n")
o+=st("tray_rests","B.stack_block",("Plastanium",),"")
o+=table("tray_kind","+k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +i0: M.Item, +h: M.Yes(B.stack_block(B.block_of(t))), +c: M.Yes(C.can(B.block_of(t), t, ts, k, i0))",
  lambda t,b:f"{{W.kind({t}, k, g, lx, ly, ts, n) == K.Tray{{}} : K.K}}","h",
  lambda b: f"tray_yes(C.can(B.Plastanium{{}}, {T(b)}, ts, k, M.Coal{{}}), c)" if b=="Plastanium" else None)
# draws
o+='''# What an unloader draws from is a plastanium conveyor, if it is no smelter.
def drawn_kind(b: B.Block, c: B.Block, +set: Maybe<&2, M.Item>, +item: M.Item, +no: {W.is_oven(b) == False{} : Bool}, +h: M.Yes(C.drawn_by(c, b, set, item))) -> M.Yes(B.stack_block(b)):
  match b c:
'''
for b in B:
    for c in B:
        if b=="Plastanium": p="{==}"
        elif b=="Smelter": p="S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))"
        else: p=f"S.false_yes(M.Yes(B.stack_block(B.{b}{{}})), h)"
        o+=f"    case B.{b}{{}} B.{c}{{}}:\n      {p}\n"
o+='''
def drawn_tray(b: B.Block, q: B.Tile, +item: M.Item, +no: {W.is_oven(b) == False{} : Bool}, +h: M.Yes(C.draws(b, q, item))) -> M.Yes(B.stack_block(b)):
  match q:
    case B.Tile{c, x, y, r, i, to, ls}:
      drawn_kind(b, c, i, item, no, h)
'''
CTX="+v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat"
o+=f'''
# ---- The step ----

# A plastanium conveyor and the block at its side o: the stack goes over.
def stack_met({CTX}, +o: Game.Rot, +pu: M.Yes(I.poised(B.block_of(u), e, m)), +sb: M.Yes(B.stack_block(B.block_of(t))), +c: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +po: M.Yes(I.poised(B.block_of(t), d, n)), +z0: {{0n == m : Nat}},
    x: S.Met(G.js_of(p), G.js_of(q), E.foot(v), G.tn(G.turn_of(E.frame(v)), o))) -> E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)):
  (+j, (+b, (+mj, (+mb, (+a, a2))))) = x
  +y = {{a2 : {{K.side(E.foot(v), b, K.back(G.tn(G.turn_of(E.frame(v)), o))) == K.By{{j}} : K.Side}}}}
  +rs = {{tray_rests(t, d, n, G.tn(G.turn_of(E.frame(v)), d), sb, po) : Rests(E.dir(v, t, d), d, n)}}
  R.and_on(i, E.foot(v), E.view(v), E.at(v, t, d, n), K.At{{j, E.dir(v, t, d), n}}, E.at(v, u, e, m), E.to_tile(v, fa, i, k, t, s, p, h, d, n, po, j, mj),
    R.and_on(i, E.foot(v), E.view(v), K.At{{j, E.dir(v, t, d), n}}, K.At{{b, E.dir(v, u, e), m}}, E.at(v, u, e, m),
      (%z0 : E.carry(v, i, K.At{{j, E.dir(v, t, d), n}}, K.At{{b, E.dir(v, u, e), _}})
        (%rests_n(E.dir(v, t, d), d, n, rs) : E.carry(v, i, K.At{{j, E.dir(v, t, d), _}}, K.At{{b, E.dir(v, u, e), 0n}})
          (%Equal.sym(Game.Rot, E.dir(v, t, d), Game.East{{}}, rests_d(E.dir(v, t, d), d, n, rs)) : E.carry(v, i, K.At{{j, _, 0n}}, K.At{{b, E.dir(v, u, e), 0n}})
            R.slide(i, E.foot(v), E.view(v), j, b, E.dir(v, u, e), G.tn(G.turn_of(E.frame(v)), o), a, y, (%tray_kind(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), W.item_of(i), sb, c) : R.Is(E.view(v), j, _)
              R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), j, E.are_of(v, fa, k, t, s, p, h), mj)))))),
      E.of_tile(v, fa, i, l, u, z, q, hq, e, m, pu, b, mb)))
'''
open('model/LastHop.bend','w').write(o)

o=open('model/LastHop.bend').read()
CB="C.B" 
o+=f"""
# Through its side o.
def by_side({CTX}, +belt: Bool, +mm: Maybe<&2, Game.Rot>, +em: {{B.touching(t, u) == mm : Maybe<&2, Game.Rot>}}, +po: M.Yes(I.poised(B.block_of(t), d, n)), +c: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i))),
    +x: M.Yes(C.by_side(mm, t, u, E.site(v), W.item_of(i), C.Stop{{k, d, n}}, l, C.Stop{{l, e, m}}))) -> E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)):
  match mm:
    case None{{}}:
      S.false_yes(E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)), x)
    case Some{{+o}}:
      +it = {{W.item_of(i) : M.Item}}
      +aa = {{C.same_stop(C.arrive(B.block_of(u), l, o, n), C.Stop{{l, e, m}}) : Bool}}
      +ss = {{C.shallow(C.Stop{{l, e, m}}) : Bool}}
      +gg = {{C.gives(t, E.site(v), k, d, o, it) : Bool}}
      +tt = {{C.takes(u, E.site(v), o, B.is_belt(B.block_of(t)), it) : Bool}}
      +dd = {{C.draws(B.block_of(t), u, it) : Bool}}
      +xa = {{M.left(aa && ss, (gg && tt) || dd, x) : M.Yes(aa && ss)}}
      +ya = {{M.left(aa, ss, xa) : M.Yes(aa)}}
      +ys = {{M.right(aa, ss, xa) : M.Yes(Nat.is_le(m, 2n))}}
      +pu = {{E.lands(B.block_of(u), l, o, n, l, e, m, ya, ys) : M.Yes(I.poised(B.block_of(u), e, m))}}
      +mt = {{E.meet_of(v, fa, k, t, s, p, h, l, u, z, q, hq, o, em) : S.Met(G.js_of(p), G.js_of(q), E.foot(v), G.tn(G.turn_of(E.frame(v)), o))}}
      C.or_do(gg && tt, dd, E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)), M.right(aa && ss, (gg && tt) || dd, x),
        +y => E.side_met(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, o, po, pu, I.gives_ok(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), i, d, n, o, E.s_no(v, k, t, s, p, h), c, po, M.left(gg, tt, y)),
          U.takes_ok(u, l, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), i, o, n, B.is_belt(B.block_of(t)), l, l, e, m, E.s_no(v, l, u, z, q, hq), E.s_nv(v, l, u, z, q, hq), cu, ys, ya, M.right(gg, tt, y)),
          E.meet_of(v, fa, k, t, s, p, h, l, u, z, q, hq, o, em)),
        +y => stack_met(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, o, pu, drawn_tray(B.block_of(t), u, it, E.s_no(v, k, t, s, p, h), y), c, po, drawn_zero(B.block_of(t), u, l, o, n, e, m, it, y, ya), E.meet_of(v, fa, k, t, s, p, h, l, u, z, q, hq, o, em)))
"""
o=o.replace("      +mt = {E.meet_of(v, fa, k, t, s, p, h, l, u, z, q, hq, o, em) : S.Met(G.js_of(p), G.js_of(q), E.foot(v), G.tn(G.turn_of(E.frame(v)), o))}\n","")
dz="""
def body_zero(+l: Nat, +e: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.body(l), C.Stop{l, e, m}))) -> {0n == m : Nat}:
  C.nat_true(0n, m, M.right(P.same_rot(Game.East{}, e), Nat.is_eq(0n, m), M.right(Nat.is_eq(l, l), P.same_rot(Game.East{}, e) && Nat.is_eq(0n, m), a)))

# An unloader holds what it draws in one way only.
def drawn_zero(b: B.Block, q: B.Tile, +l: Nat, +o: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +item: M.Item, +h: M.Yes(C.draws(b, q, item)), +a: M.Yes(C.same_stop(C.arrive(B.block_of(q), l, o, n), C.Stop{l, e, m}))) -> {0n == m : Nat}:
  match q:
    case B.Tile{c, x, y, r, i, to, ls}:
      match c:
"""
for c in B:
    dz+=f"        case B.{c}{{}}:\n          "+("body_zero(l, e, m, a)" if c=="Unloader" else f"S.false_yes({{0n == m : Nat}}, h)")+"\n"
k=o.index("\n# Through its side o.")
o=o[:k]+dz+o[k:]
open('model/LastHop.bend','w').write(o)
