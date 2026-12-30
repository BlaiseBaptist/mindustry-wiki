# Writes model/LastTake.bend (and LastGive.bend again). Run at the top of the repository.
exec(open('explore/columns/give.py').read())
p1='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCheck.bend as V
import ./LastGive.bend as I
import ./LastPlace.bend as G
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# What a block of the design takes, its kind takes on the strip, and holds it as the block does.

'''
def tab2(name,sig,concl,vs): return tab(name,sig,concl,vs)
o=p1+tab("back_swap","a: Game.Rot, b: Game.Rot","{P.same_rot(a, B.back(b)) == P.same_rot(B.back(a), b) : Bool}",[("a",'r'),("b",'r')])
o+='''# The strip refuses from ahead what the block refuses from ahead.
def back_tn(+t: G.Turn, +r: Game.Rot, +o: Game.Rot) -> {K.rot(G.tn(t, r), K.back(G.tn(t, o))) == P.same_rot(B.back(o), r) : Bool}:
  %Equal.sym(Game.Rot, K.back(G.tn(t, o)), G.tn(t, B.back(o)), I.back_tn(t, o)) : {K.rot(G.tn(t, r), _) == P.same_rot(B.back(o), r) : Bool}
  I.rot_tn(t, r, B.back(o))

def fore_tn(+t: G.Turn, +r: Game.Rot, +o: Game.Rot, h: M.Yes(Bool.not(P.same_rot(o, B.back(r))))) -> M.Yes(Bool.not(K.rot(G.tn(t, r), K.back(G.tn(t, o))))):
  %Equal.sym(Bool, K.rot(G.tn(t, r), K.back(G.tn(t, o))), P.same_rot(B.back(o), r), back_tn(t, r, o)) : M.Yes(Bool.not(_))
  %back_swap(o, r) : M.Yes(Bool.not(_))
  h

# Where the item stands afterwards: sorters and gates, junctions, other blocks.
def at_gate(+t: G.Turn, +j: Nat, +o: Game.Rot, +n: Nat, +i: Nat, +d: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.Stop{j, o, 1n+n}, C.Stop{i, d, m})), +l: M.Yes(Nat.is_le(m, 2n))) -> M.Yes(K.rot(G.tn(t, o), G.tn(t, d)) && (Nat.is_lt(n, 2n) && Nat.is_eq(1n+n, m))):
  +r = {M.right(Nat.is_eq(j, i), P.same_rot(o, d) && Nat.is_eq(1n+n, m), a) : M.Yes(P.same_rot(o, d) && Nat.is_eq(1n+n, m))}
  +e = {M.right(P.same_rot(o, d), Nat.is_eq(1n+n, m), r) : M.Yes(Nat.is_eq(1n+n, m))}
  M.joined(K.rot(G.tn(t, o), G.tn(t, d)), Nat.is_lt(n, 2n) && Nat.is_eq(1n+n, m), I.to_yes(K.rot(G.tn(t, o), G.tn(t, d)), P.same_rot(d, o), I.rot_tn(t, o, d), I.to_yes(P.same_rot(d, o), P.same_rot(o, d), I.rot_flip(d, o), M.left(P.same_rot(o, d), Nat.is_eq(1n+n, m), r))),
    M.joined(Nat.is_lt(n, 2n), Nat.is_eq(1n+n, m), Equal.trans(Bool, Nat.is_lt(n, 2n), Nat.is_le(1n+n, 2n), True{}, A.lt_succ_le(n, 2n), (%Equal.sym(Nat, 1n+n, m, C.nat_true(1n+n, m, e)) : M.Yes(Nat.is_le(_, 2n))
      l)), e))

def at_cross(+t: G.Turn, +j: Nat, +o: Game.Rot, +i: Nat, +d: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.Stop{j, o, 0n}, C.Stop{i, d, m}))) -> M.Yes(K.rot(G.tn(t, o), G.tn(t, d)) && K.zero(m)):
  +r = {M.right(Nat.is_eq(j, i), P.same_rot(o, d) && Nat.is_eq(0n, m), a) : M.Yes(P.same_rot(o, d) && Nat.is_eq(0n, m))}
  M.joined(K.rot(G.tn(t, o), G.tn(t, d)), K.zero(m), I.to_yes(K.rot(G.tn(t, o), G.tn(t, d)), P.same_rot(d, o), I.rot_tn(t, o, d), I.to_yes(P.same_rot(d, o), P.same_rot(o, d), I.rot_flip(d, o), M.left(P.same_rot(o, d), Nat.is_eq(0n, m), r))),
    is_zero(m, M.right(P.same_rot(o, d), Nat.is_eq(0n, m), r)))

def is_zero(m: Nat, h: M.Yes(Nat.is_eq(0n, m))) -> M.Yes(K.zero(m)):
  match m:
    case 0n:
      {==}
    case 1n+k:
      h

def at_rest(+j: Nat, +i: Nat, +d: Game.Rot, m: Nat, +a: M.Yes(C.same_stop(C.Stop{j, Game.East{}, 0n}, C.Stop{i, d, m}))) -> M.Yes(K.east(Game.East{}, m)):
  match m:
    case 0n:
      {==}
    case 1n+k:
      M.right(P.same_rot(Game.East{}, d), False{}, M.right(Nat.is_eq(j, i), P.same_rot(Game.East{}, d) && False{}, a))

def tray_takes(b: Bool, +x: Game.Rot, +n: Nat, +m: Nat, +port: Bool, h: M.Yes(b), +e: M.Yes(K.east(Game.East{}, m))) -> M.Yes(K.takes(W.tray_if(b), x, True{}, port) && K.holds(W.tray_if(b), x, n, Game.East{}, m)):
  match b:
    case True{}:
      e
    case False{}:
      Empty.absurd(M.Yes(K.takes(W.tray_if(False{}), x, True{}, port) && K.holds(W.tray_if(False{}), x, n, Game.East{}, m)), M.clash(h))

def link_takes(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +k: Nat, +o: Game.Rot, +n: Nat, +m: Nat, +h: M.Yes(B.not_ahead(w, o)), +e: M.Yes(K.east(Game.East{}, m))) -> M.Yes(K.ask(K.Take{G.tn(G.turn_of(g), o), n, Game.East{}, m}, W.link_kind(w, g, lx, ly, ts, k))):
  match w:
    case None{}:
      Empty.absurd(M.Yes(K.ask(K.Take{G.tn(G.turn_of(g), o), n, Game.East{}, m}, W.link_kind(None{}, g, lx, ly, ts, k))), M.clash(h))
    case Some{B.Way{+j, +d}}:
      M.joined(Bool.not(K.rot(G.tn(G.turn_of(g), d), K.back(G.tn(G.turn_of(g), o)))), K.east(Game.East{}, m), (%Equal.sym(Bool, K.rot(G.tn(G.turn_of(g), d), K.back(G.tn(G.turn_of(g), o))), P.same_rot(B.back(o), d), back_tn(G.turn_of(g), d, o)) : M.Yes(Bool.not(_))
        h), e)

def link_enters(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +k: Nat, +x: Game.Rot, +m: Nat, +e: M.Yes(K.east(Game.East{}, m))) -> M.Yes(K.ask(K.Enter{x, Game.East{}, m}, W.link_kind(w, g, lx, ly, ts, k))):
  match w:
    case None{}:
      e
    case Some{B.Way{j, d}}:
      e

'''
i=o.index("def at_cross("); j=o.index("def is_zero("); k=o.index("def at_rest(")
o=o[:i]+o[j:k]+o[i:j]+o[k:]
for name,port in (("takes_ok",0),("enters_ok",1)):
    nn="0n" if port else "n"
    Q=lambda bl: f"K.Enter{{G.tn(G.turn_of(g), o), W.dir_if(W.steers({bl}), G.tn(G.turn_of(g), d)), e}}" if port else f"K.Take{{G.tn(G.turn_of(g), o), n, W.dir_if(W.steers({bl}), G.tn(G.turn_of(g), d)), e}}"
    hy="C.is_span(B.block_of(t)) || C.takes(t, ts, o, True{}, W.item_of(i))" if port else "C.takes(t, ts, o, belt, W.item_of(i))"
    o+=f'''# Block k takes item i that moves in o{' from an inlet' if port else ''}, and holds it at the stop: so does its kind.
def {name}(t: B.Tile, {ctx}, +o: Game.Rot, {'' if port else '+n: Nat, +belt: Bool, '}+j: Nat, +v: Nat, +d: Game.Rot, +e: Nat, +no: {{W.is_oven(B.block_of(t)) == False{{}} : Bool}}, +nv: {{C.is_void(B.block_of(t)) == False{{}} : Bool}}, +c: M.Yes(C.can(B.block_of(t), t, ts, k, W.item_of(i))), +l: M.Yes(Nat.is_le(e, 2n)),
    +a: M.Yes(C.same_stop(C.arrive(B.block_of(t), j, o, {nn}), C.Stop{{v, d, e}})), +h: M.Yes({hy})) -> M.Yes(K.ask({Q('B.block_of(t)')}, W.kind(t, k, g, lx, ly, ts, m))):
  match t:
    case B.Tile{{b, +x, +y, +r, +s, +to, +ls}}:
      match b:
'''
    u="G.turn_of(g)"
    for b in B:
        goal=f"M.Yes(K.ask({Q('B.'+b+'{}')}, W.kind({body(b)}, k, g, lx, ly, ts, m)))"
        rest="at_rest(j, v, d, e, a)"
        gate=f"at_gate({u}, j, o, {nn}, v, d, e, a, l)"
        fore=f"fore_tn({u}, r, o, {{}})"
        nb=f"Bool.not(K.rot(G.tn({u}, r), K.back(G.tn({u}, o))))"
        if b=="Smelter": p=f"Empty.absurd({goal}, M.clash(Equal.sym(Bool, True{{}}, False{{}}, no)))"
        elif b in("Node","Driver","Void","Unloader"):
            p=f"Empty.absurd({goal}, M.clash(h))"
            if b=="Void": p=f"Empty.absurd({goal}, M.clash(Equal.sym(Bool, True{{}}, False{{}}, nv)))"
        elif b in("Conveyor","Titanium"): p=f"M.joined({nb}, K.east(Game.East{{}}, e), {fore.format('h')}, {rest})"
        elif b=="Armored":
            q=f"P.same_rot(o, r)"; bl="True{}" if port else "belt"
            p=f"M.joined(K.rot(G.tn({u}, r), G.tn({u}, o)) || {nb}, K.east(Game.East{{}}, e), C.or_do({q}, {bl} && Bool.not(P.same_rot(o, B.back(r))), M.Yes(K.rot(G.tn({u}, r), G.tn({u}, o)) || {nb}), h,\n            +y1 => C.or_l(K.rot(G.tn({u}, r), G.tn({u}, o)), {nb}, I.to_yes(K.rot(G.tn({u}, r), G.tn({u}, o)), {q}, I.rot_tn({u}, r, o), y1)),\n            +y1 => C.or_r(K.rot(G.tn({u}, r), G.tn({u}, o)), {nb}, {fore.format(f'M.right({bl}, Bool.not(P.same_rot(o, B.back(r))), y1)')})), {rest})"
        elif b=="Plastanium": p=f"tray_takes(C.can(B.Plastanium{{}}, {body(b)}, ts, k, M.Coal{{}}), G.tn({u}, o), {nn}, e, {'True{}' if port else 'False{}'}, c, {rest})"
        elif b=="Junction": p=f"at_cross({u}, j, o, v, d, e, a)"
        elif b in("Bridge","Phase"): p=(f"link_enters(B.link_way(ts, {body(b)}), g, lx, ly, ts, m, G.tn({u}, o), e, {rest})" if port else f"link_takes(B.link_way(ts, {body(b)}), g, lx, ly, ts, m, o, n, e, h, {rest})")
        elif b in("Sorter","Inverted","Overflow","Underflow"): p=gate
        else: p=rest
        o+=f"        case B.{b}{{}}:\n          {p}\n"
    o+="\n"
open('model/LastTake.bend','w').write(o)
