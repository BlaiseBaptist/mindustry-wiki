# Writes model/LastGive.bend. Run at the top of the repository.
R=["East","North","West","South"]; T=["Same","Flip","Swap","Spin"]
def g(r): return f"Game.{r}{{}}"
o='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCheck.bend as V
import ./LastPlace.bend as G
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# What a block of the design gives and takes, its kind gives and takes on the strip.

# ---- Turning ----

'''
def tab(name,sig,concl,vars2):
    s=f"def {name}({sig}) -> {concl}:\n  match {' '.join(v for v,_ in vars2)}:\n"
    import itertools
    for c in itertools.product(*[[ (("G." if k=='t' else "Game.")+x+"{}") for x in (T if k=='t' else R)] for _,k in vars2]):
        s+=f"    case {' '.join(c)}:\n      {{==}}\n"
    return s+"\n"
o+=tab("rot_tn","t: G.Turn, a: Game.Rot, b: Game.Rot","{K.rot(G.tn(t, a), G.tn(t, b)) == P.same_rot(b, a) : Bool}",[("t",'t'),("a",'r'),("b",'r')])
o+=tab("turn_tn","t: G.Turn, a: Game.Rot, b: Game.Rot","{K.turn(G.tn(t, a), G.tn(t, b)) == C.turns(a, b) : Bool}",[("t",'t'),("a",'r'),("b",'r')])
o+=tab("back_tn","t: G.Turn, a: Game.Rot","{K.back(G.tn(t, a)) == G.tn(t, B.back(a)) : Game.Rot}",[("t",'t'),("a",'r')])
o+=tab("tn_un","t: G.Turn, a: Game.Rot","{G.tn(t, G.un(t, a)) == a : Game.Rot}",[("t",'t'),("a",'r')])
o+=tab("un_tn","t: G.Turn, a: Game.Rot","{G.un(t, G.tn(t, a)) == a : Game.Rot}",[("t",'t'),("a",'r')])
o+=tab("rot_flip","a: Game.Rot, b: Game.Rot","{P.same_rot(a, b) == P.same_rot(b, a) : Bool}",[("a",'r'),("b",'r')])
o+='''def to_yes(-a: Bool, -b: Bool, e: {a == b : Bool}, h: M.Yes(b)) -> M.Yes(a):
  %Equal.sym(Bool, a, b, e) : M.Yes(_)
  h

def of_yes(-a: Bool, -b: Bool, e: {a == b : Bool}, h: M.Yes(a)) -> M.Yes(b):
  %e : M.Yes(_)
  h

# ---- Stops as a block leaves them ----

# How an item can stand in a block of this kind.
def poised(b: B.Block, d: Game.Rot, +n: Nat) -> Bool:
  match C.is_gate(b) C.is_junction(b):
    case True{} j:
      Nat.is_lt(n, 3n)
    case False{} True{}:
      K.zero(n)
    case False{} False{}:
      K.east(d, n)

def east_zero(d: Game.Rot, n: Nat, h: M.Yes(K.east(d, n))) -> M.Yes(K.east(Game.East{}, n)):
  match d n:
    case Game.East{} 0n:
      {==}
    case Game.East{} 1n+m:
      h
    case Game.North{} n:
      Empty.absurd(M.Yes(K.east(Game.East{}, n)), M.clash(h))
    case Game.West{} n:
      Empty.absurd(M.Yes(K.east(Game.East{}, n)), M.clash(h))
    case Game.South{} n:
      Empty.absurd(M.Yes(K.east(Game.East{}, n)), M.clash(h))

'''
B=["Smelter","Node","Conveyor","Titanium","Armored","Plastanium","Junction","Bridge","Phase","Sorter","Inverted","Router","Distributor","Overflow","Underflow","Unloader","Driver","Void"]
o=o.replace('''  match C.is_gate(b) C.is_junction(b):
    case True{} j:
      Nat.is_lt(n, 3n)
    case False{} True{}:
      K.zero(n)
    case False{} False{}:
      K.east(d, n)
''','''  match b:
'''+"".join(f"    case B.{b}{{}}:\n      {'Nat.is_lt(n, 3n)' if b in ('Sorter','Inverted','Overflow','Underflow') else 'K.zero(n)' if b=='Junction' else 'K.east(d, n)'}\n" for b in B))
o+='''def pick_set(i: K.Item, +s: Maybe<&2, M.Item>) -> {K.pick(i, B.same_set(s, M.Coal{}), B.same_set(s, M.Sand{}), B.same_set(s, M.Silicon{})) == B.same_set(s, W.item_of(i)) : Bool}:
  match i:
    case K.Coal{}:
      {==}
    case K.Sand{}:
      {==}
    case K.Sil{}:
      {==}

def pick_not(i: K.Item, +s: Maybe<&2, M.Item>) -> {K.pick(i, Bool.not(B.same_set(s, M.Coal{})), Bool.not(B.same_set(s, M.Sand{})), Bool.not(B.same_set(s, M.Silicon{}))) == Bool.not(B.same_set(s, W.item_of(i))) : Bool}:
  match i:
    case K.Coal{}:
      {==}
    case K.Sand{}:
      {==}
    case K.Sil{}:
      {==}

def pick_lets(i: K.Item, +s: Maybe<&2, M.Item>) -> {K.pick(i, H.lets(s, M.Coal{}), H.lets(s, M.Sand{}), H.lets(s, M.Silicon{})) == H.lets(s, W.item_of(i)) : Bool}:
  match i:
    case K.Coal{}:
      {==}
    case K.Sand{}:
      {==}
    case K.Sil{}:
      {==}

def ahead_tn(b: Bool, +t: G.Turn, +d: Game.Rot, +o: Game.Rot) -> {K.ahead(b, G.tn(t, d), G.tn(t, o)) == C.ahead_or(b, d, o) : Bool}:
  match b:
    case True{}:
      rot_tn(t, d, o)
    case False{}:
      turn_tn(t, d, o)

def ways_tn(+t: G.Turn, +d: Game.Rot, +o: Game.Rot) -> {(K.rot(G.tn(t, d), G.tn(t, o)) || K.turn(G.tn(t, d), G.tn(t, o))) == (P.same_rot(o, d) || C.turns(d, o)) : Bool}:
  %Equal.sym(Bool, K.rot(G.tn(t, d), G.tn(t, o)), P.same_rot(o, d), rot_tn(t, d, o)) : {(_ || K.turn(G.tn(t, d), G.tn(t, o))) == (P.same_rot(o, d) || C.turns(d, o)) : Bool}
  %Equal.sym(Bool, K.turn(G.tn(t, d), G.tn(t, o)), C.turns(d, o), turn_tn(t, d, o)) : {(P.same_rot(o, d) || _) == (P.same_rot(o, d) || C.turns(d, o)) : Bool}
  {==}

def link_gives(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +i: K.Item, +d: Game.Rot, +n: Nat, +o: Game.Rot, -b: Bool, h: M.Yes(C.no_way(w) && b), +z: M.Yes(K.east(d, n))) -> M.Yes(K.ask(K.Give{i, Game.East{}, n, o}, W.link_kind(w, g, lx, ly, ts, m))):
  match w:
    case None{}:
      east_zero(d, n, z)
    case Some{v}:
      Empty.absurd(M.Yes(K.ask(K.Give{i, Game.East{}, n, o}, W.link_kind(Some{v}, g, lx, ly, ts, m))), M.clash(h))

def tray_gives(b: Bool, +i: K.Item, +d: Game.Rot, +n: Nat, +o: Game.Rot, h: M.Yes(b), +z: M.Yes(K.east(d, n))) -> M.Yes(K.ask(K.Give{i, Game.East{}, n, o}, W.tray_if(b))):
  match b:
    case True{}:
      east_zero(d, n, z)
    case False{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

'''
ctx="+k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +i: K.Item"
def body(b): return f"B.Tile{{B.{b}{{}}, x, y, r, s, to, ls}}"
o+=f'''# Block k gives item i to its side o: so does its kind.
def gives_ok(t: B.Tile, {ctx}, +d: Game.Rot, +n: Nat, +o: Game.Rot, +no: {{W.is_oven(B.block_of(t)) == False{{}} : Bool}}, +c: M.Yes(C.can(B.block_of(t), t, ts, k, W.item_of(i))), +z: M.Yes(poised(B.block_of(t), d, n)), +h: M.Yes(C.gives(t, ts, k, d, o, W.item_of(i)))) ->
    M.Yes(K.ask(K.Give{{i, W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n, G.tn(G.turn_of(g), o)}}, W.kind(t, k, g, lx, ly, ts, m))):
  match t:
    case B.Tile{{b, +x, +y, +r, +s, +to, +ls}}:
      match b:
'''
def go(e): return e
for b in B:
    goal=f"M.Yes(K.ask(K.Give{{i, W.dir_if(W.steers(B.{b}{{}}), G.tn(u, d)), n, G.tn(u, o)}}, W.kind({body(b)}, k, g, lx, ly, ts, m)))"
    if b=="Smelter": p=f"Empty.absurd({goal}, M.clash(Equal.sym(Bool, True{{}}, False{{}}, no)))"
    elif b in("Node","Driver","Void"): p=f"Empty.absurd({goal}, M.clash(h))"
    elif b in("Conveyor","Titanium"): p="M.joined(K.rot(G.tn(u, r), G.tn(u, o)), K.east(Game.East{}, n), to_yes(K.rot(G.tn(u, r), G.tn(u, o)), P.same_rot(o, r), rot_tn(u, r, o), h), east_zero(d, n, z))"
    elif b=="Armored": p="M.joined(K.rot(G.tn(u, r), G.tn(u, o)), K.east(Game.East{}, n), to_yes(K.rot(G.tn(u, r), G.tn(u, o)), P.same_rot(o, r), rot_tn(u, r, o), h), east_zero(d, n, z))"
    elif b=="Plastanium": p=f"tray_gives(C.can(B.Plastanium{{}}, {body(b)}, ts, k, M.Coal{{}}), i, d, n, G.tn(u, o), c, z)"
    elif b=="Junction": p="M.joined(K.rot(G.tn(u, d), G.tn(u, o)), K.zero(n), to_yes(K.rot(G.tn(u, d), G.tn(u, o)), P.same_rot(o, d), rot_tn(u, d, o), h), z)"
    elif b in("Bridge","Phase"): p=f"link_gives(B.link_way(ts, {body(b)}), g, lx, ly, ts, m, i, d, n, G.tn(u, o), B.bit(B.open_sides(ts, k), o), h, z)"
    elif b=="Sorter":
        q="K.pick(i, B.same_set(s, M.Coal{}), B.same_set(s, M.Sand{}), B.same_set(s, M.Silicon{}))"; w="B.same_set(s, W.item_of(i))"
        p=f"M.joined(K.ahead({q}, G.tn(u, d), G.tn(u, o)), Nat.is_lt(n, 3n), (%Equal.sym(Bool, {q}, {w}, pick_set(i, s)) : M.Yes(K.ahead(_, G.tn(u, d), G.tn(u, o)))\n            to_yes(K.ahead({w}, G.tn(u, d), G.tn(u, o)), C.ahead_or({w}, d, o), ahead_tn({w}, u, d, o), h)), z)"
    elif b=="Inverted":
        q="K.pick(i, Bool.not(B.same_set(s, M.Coal{})), Bool.not(B.same_set(s, M.Sand{})), Bool.not(B.same_set(s, M.Silicon{})))"; w="Bool.not(B.same_set(s, W.item_of(i)))"
        p=f"M.joined(K.ahead({q}, G.tn(u, d), G.tn(u, o)), Nat.is_lt(n, 3n), (%Equal.sym(Bool, {q}, {w}, pick_not(i, s)) : M.Yes(K.ahead(_, G.tn(u, d), G.tn(u, o)))\n            to_yes(K.ahead({w}, G.tn(u, d), G.tn(u, o)), C.ahead_or({w}, d, o), ahead_tn({w}, u, d, o), h)), z)"
    elif b in("Overflow","Underflow"): p="M.joined(K.rot(G.tn(u, d), G.tn(u, o)) || K.turn(G.tn(u, d), G.tn(u, o)), Nat.is_lt(n, 3n), to_yes(K.rot(G.tn(u, d), G.tn(u, o)) || K.turn(G.tn(u, d), G.tn(u, o)), P.same_rot(o, d) || C.turns(d, o), ways_tn(u, d, o), h), z)"
    else: p="east_zero(d, n, z)"
    p=p.replace("(u, ","(G.turn_of(g), ").replace(", u, ",", G.turn_of(g), ")
    o+=f"        case B.{b}{{}}:\n          {p}\n"
open('model/LastGive.bend','w').write(o)
