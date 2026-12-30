blocks="Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void".split()
def cases(f, ind="    "):
    return "".join(f"{ind}case B.{b}{{}}:\n{ind}  {f(b)}\n" for b in blocks)
rec=lambda t: (lambda b: None)
out='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./LeakLists.bend as LL
import ./LeakMate.bend as J
import ./LeakNear.bend as N
import ./LeakQuiet.bend as U
import ./LeakStep.bend as LS
import ./LeakVisit.bend as V
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF

# LeakQuiet.Hidden and Unlisted at the start, from what holds for each tile. In placement order.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- What a tile may be beside block x ----

# It hands nothing out, or takes what it wants itself.
def silent(b: B.Block) -> Bool:
  match b:
    case B.Node{}:
      True{}
    case B.Unloader{}:
      True{}
    case B.Driver{}:
      True{}
    case B.Void{}:
      True{}
    case o:
      False{}

def some_unlinked(m: Maybe<&2, B.Way>, +x: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{B.Way{k, d}}:
      Bool.not(Nat.is_eq(k, x))

# Tile q gives nothing to block x: it doesn't touch it, or it is of a kind that never gives, or a
# smelter beside one, or a belt that faces elsewhere, or a bridge whose link leads elsewhere.
def Safe(+ts: +List<B.Tile>, +P: +List<B.Part>, +x: Nat, +q: B.Tile) -> Type:
  (Yes(V.avoid(B.near(ts, 0n, q), x)) & Yes(N.unlinked(B.link_way(ts, q), x))) |
    (Yes(silent(B.block_of(q))) | ((Yes(PF.sm(q)) & Yes(V.spurns(List.get(&2, B.Part, P, x), M.Silicon{}))) |
      ((Yes(B.is_belt(B.block_of(q))) & Yes(V.away(C.ahead_of(ts, q), x))) | (Yes(C.is_span(B.block_of(q))) & Yes(some_unlinked(B.link_way(ts, q), x))))))

def safe(+ts: +List<B.Tile>, +P: +List<B.Part>, +x: Nat, +q: B.Tile) -> Bool:
  (V.avoid(B.near(ts, 0n, q), x) && N.unlinked(B.link_way(ts, q), x)) ||
    (silent(B.block_of(q)) || ((PF.sm(q) && V.spurns(List.get(&2, B.Part, P, x), M.Silicon{})) ||
      ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && some_unlinked(B.link_way(ts, q), x)))))

def two(+a: Bool, -b: Bool, +h: Yes(a && b)) -> Yes(a) & Yes(b):
  (M.left(a, b, h), M.right(a, b, h))

def either(a: Bool, -b: Bool, h: Yes(a || b)) -> Yes(a) | Yes(b):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{h}

def open4(+a: Bool, +b: Bool, +c: Bool, +d: Bool, -Z: Type, y: Yes(a && b) | Yes(c && d), f: Yes(a) & Yes(b) -> Z, g: Yes(c) & Yes(d) -> Z) -> Z:
  match y:
    case Inl{h}:
      f(two(a, b, h))
    case Inr{h}:
      g(two(c, d, h))

def open3(+a: Bool, +b: Bool, +r: Bool, -Z: Type, y: Yes(a && b) | Yes(r), f: Yes(a) & Yes(b) -> Z, g: Yes(r) -> Z) -> Z:
  match y:
    case Inl{h}:
      f(two(a, b, h))
    case Inr{h}:
      g(h)

def open2(+a: Bool, +r: Bool, -Z: Type, y: Yes(a) | Yes(r), f: Yes(a) -> Z, g: Yes(r) -> Z) -> Z:
  match y:
    case Inl{h}:
      f(h)
    case Inr{h}:
      g(h)

def opened(+ts: +List<B.Tile>, +P: +List<B.Part>, +x: Nat, +q: B.Tile, +h: Yes(safe(ts, P, x, q))) -> Safe(ts, P, x, q):
  +a1 = {V.avoid(B.near(ts, 0n, q), x) : Bool}
  +a2 = {N.unlinked(B.link_way(ts, q), x) : Bool}
  +b1 = {silent(B.block_of(q)) : Bool}
  +c1 = {PF.sm(q) : Bool}
  +c2 = {V.spurns(List.get(&2, B.Part, P, x), M.Silicon{}) : Bool}
  +d1 = {B.is_belt(B.block_of(q)) : Bool}
  +d2 = {V.away(C.ahead_of(ts, q), x) : Bool}
  +e1 = {C.is_span(B.block_of(q)) : Bool}
  +e2 = {some_unlinked(B.link_way(ts, q), x) : Bool}
  open3(a1, a2, b1 || ((c1 && c2) || ((d1 && d2) || (e1 && e2))), Safe(ts, P, x, q), either(a1 && a2, b1 || ((c1 && c2) || ((d1 && d2) || (e1 && e2))), h), y => Inl{y},
    +r => open2(b1, (c1 && c2) || ((d1 && d2) || (e1 && e2)), Safe(ts, P, x, q), either(b1, (c1 && c2) || ((d1 && d2) || (e1 && e2)), r), y => Inr{Inl{y}},
      +s => open3(c1, c2, (d1 && d2) || (e1 && e2), Safe(ts, P, x, q), either(c1 && c2, (d1 && d2) || (e1 && e2), s), y => Inr{Inr{Inl{y}}},
        +t => open4(d1, d2, e1, e2, Safe(ts, P, x, q), either(d1 && d2, e1 && e2, t), y => Inr{Inr{Inr{Inl{y}}}}, z => Inr{Inr{Inr{Inr{z}}}}))))

def silent_clear(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +x: Nat, +P: +List<B.Part>, +h: Yes(silent(b))) ->
    Yes(LS.clear(True{}, Some{B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)}, x, P)):
  match b:
SILENT1
def oven_clear(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +x: Nat, +P: +List<B.Part>, +h: Yes(PF.smelts(b)), +s: Yes(V.spurns(List.get(&2, B.Part, P, x), M.Silicon{}))) ->
    Yes(LS.clear(True{}, Some{B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)}, x, P)):
  match b:
OVEN1
def belt_clear(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +x: Nat, +P: +List<B.Part>, +h: Yes(B.is_belt(b)), +s: Yes(V.away(B.pick4(B.four(ws), rot), x))) ->
    Yes(LS.clear(True{}, Some{B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)}, x, P)):
  match b:
BELT1
def ends_far(m: Maybe<&2, B.Way>, +ws: +List<B.Way>, +x: Nat, +u: Yes(some_unlinked(m, x))) -> Yes(V.ends(True{}, m, ws, x)):
  match m:
    case None{}:
      Empty.absurd(Yes(V.avoid(ws, x)), M.clash(u))
    case Some{B.Way{k, d}}:
      u

def span_clear(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +x: Nat, +P: +List<B.Part>, +h: Yes(C.is_span(b)), +s: Yes(some_unlinked(B.link_way(ts, t), x))) ->
    Yes(LS.clear(True{}, Some{B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)}, x, P)):
  match b:
SPAN1
# No gate: nothing for bare.
def gateless(+b: B.Block) -> Bool:
  silent(b) || (PF.smelts(b) || (B.is_belt(b) || C.is_span(b)))

def bare_kind(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +x: Nat, +h: Yes(gateless(b))) ->
    Yes(V.bare(B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws), x)):
  match b:
BARE1
def raw_clear(+ts: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +P: +List<B.Part>, +x: Nat, +q: B.Tile, s: Safe(ts, P, x, q)) -> Yes(LS.clear(True{}, Some{C.raw_part(ts, on, j, q)}, x, P)):
  match s:
    case Inl{y}:
      (h, u) = y
      N.clear_off(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), x, P, h, u)
    case Inr{Inl{h}}:
      silent_clear(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), x, P, h)
    case Inr{Inr{Inl{y}}}:
      (h, u) = y
      oven_clear(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), x, P, h, u)
    case Inr{Inr{Inr{Inl{y}}}}:
      (h, u) = y
      belt_clear(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), x, P, h, u)
    case Inr{Inr{Inr{Inr{y}}}}:
      (h, u) = y
      span_clear(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), x, P, h, u)

def raw_bare(+ts: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +P: +List<B.Part>, +x: Nat, +q: B.Tile, s: Safe(ts, P, x, q)) -> Yes(V.bare(C.raw_part(ts, on, j, q), x)):
  match s:
    case Inl{y}:
      (h, u) = y
      N.bare_off(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), x, h)
    case Inr{Inl{h}}:
      bare_kind(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), x, PF.or_l(silent(B.block_of(q)), PF.smelts(B.block_of(q)) || (B.is_belt(B.block_of(q)) || C.is_span(B.block_of(q))), h))
    case Inr{Inr{Inl{y}}}:
      (h, u) = y
      bare_kind(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), x, PF.or_r(silent(B.block_of(q)), PF.smelts(B.block_of(q)) || (B.is_belt(B.block_of(q)) || C.is_span(B.block_of(q))), PF.or_l(PF.smelts(B.block_of(q)), B.is_belt(B.block_of(q)) || C.is_span(B.block_of(q)), h)))
    case Inr{Inr{Inr{Inl{y}}}}:
      (h, u) = y
      bare_kind(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), x, PF.or_r(silent(B.block_of(q)), PF.smelts(B.block_of(q)) || (B.is_belt(B.block_of(q)) || C.is_span(B.block_of(q))), PF.or_r(PF.smelts(B.block_of(q)), B.is_belt(B.block_of(q)) || C.is_span(B.block_of(q)), PF.or_l(B.is_belt(B.block_of(q)), C.is_span(B.block_of(q)), h))))
    case Inr{Inr{Inr{Inr{y}}}}:
      (h, u) = y
      bare_kind(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), x, PF.or_r(silent(B.block_of(q)), PF.smelts(B.block_of(q)) || (B.is_belt(B.block_of(q)) || C.is_span(B.block_of(q))), PF.or_r(PF.smelts(B.block_of(q)), B.is_belt(B.block_of(q)) || C.is_span(B.block_of(q)), PF.or_r(B.is_belt(B.block_of(q)), C.is_span(B.block_of(q)), h))))

# ---- With plastanium conveyors ----

def stack_safe(+b: B.Block, +ts: +List<B.Tile>, +P: +List<B.Part>, +x: Nat, +q: B.Tile, +e: {B.block_of(q) == b : B.Block}, +g: Yes(B.stack_block(b)), s: Safe(ts, P, x, q)) -> Yes(V.avoid(B.near(ts, 0n, q), x)):
  match s:
    case Inl{y}:
      (h, u) = y
      h
    case Inr{Inl{h}}:
      Empty.absurd(Yes(V.avoid(B.near(ts, 0n, q), x)), not_kind(b, g, PF.or_l(silent(b), PF.smelts(b) || (B.is_belt(b) || C.is_span(b)), (%e : Yes(silent(_))
        h))))
    case Inr{Inr{Inl{y}}}:
      (h, u) = y
      Empty.absurd(Yes(V.avoid(B.near(ts, 0n, q), x)), not_kind(b, g, PF.or_r(silent(b), PF.smelts(b) || (B.is_belt(b) || C.is_span(b)), PF.or_l(PF.smelts(b), B.is_belt(b) || C.is_span(b), (%e : Yes(PF.smelts(_))
        h)))))
    case Inr{Inr{Inr{Inl{y}}}}:
      (h, u) = y
      Empty.absurd(Yes(V.avoid(B.near(ts, 0n, q), x)), not_kind(b, g, PF.or_r(silent(b), PF.smelts(b) || (B.is_belt(b) || C.is_span(b)), PF.or_r(PF.smelts(b), B.is_belt(b) || C.is_span(b), PF.or_l(B.is_belt(b), C.is_span(b), (%e : Yes(B.is_belt(_))
        h))))))
    case Inr{Inr{Inr{Inr{y}}}}:
      (h, u) = y
      Empty.absurd(Yes(V.avoid(B.near(ts, 0n, q), x)), not_kind(b, g, PF.or_r(silent(b), PF.smelts(b) || (B.is_belt(b) || C.is_span(b)), PF.or_r(PF.smelts(b), B.is_belt(b) || C.is_span(b), PF.or_r(B.is_belt(b), C.is_span(b), (%e : Yes(C.is_span(_))
        h))))))

def stacked_clear(c: Bool, +p: B.Part, +d: B.Dock, +rot: Game.Rot, +ws: +List<B.Way>, +x: Nat, +P: +List<B.Part>, +a: Yes(LS.clear(True{}, Some{p}, x, P)), f: Yes(c) -> Yes(V.avoid(ws, x))) -> Yes(LS.clear(True{}, Some{B.stacked(c, p, d, B.pick4(B.four(ws), rot), ws)}, x, P)):
  match c:
    case True{}:
      tray_clear(rot, ws, x, f({==}))
    case False{}:
      a

def stacked_bare(c: Bool, +p: B.Part, +d: B.Dock, +fr: Maybe<&2, Nat>, +ws: +List<B.Way>, +x: Nat, +a: Yes(V.bare(p, x))) -> Yes(V.bare(B.stacked(c, p, d, fr, ws), x)):
  match c:
    case True{}:
      {==}
    case False{}:
      a

def raw_both(+ts: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +P: +List<B.Part>, +x: Nat, +q: B.Tile, a: Yes(LS.clear(True{}, Some{C.raw_part(ts, on, j, q)}, x, P)), b: Yes(V.bare(C.raw_part(ts, on, j, q), x)), any: Bool, f: Yes(B.stack_block(B.block_of(q))) -> Yes(V.avoid(B.near(ts, 0n, q), x))) ->
    M.Both(Yes(LS.clear(True{}, Some{C.full_part(any, ts, on, j, q)}, x, P)), Yes(V.bare(C.full_part(any, ts, on, j, q), x))):
  match any:
    case False{}:
      (a, b)
    case True{}:
      (stacked_clear(B.stack_block(B.block_of(q)), C.raw_part(ts, on, j, q), B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{j}), B.rot_of(q), B.near(ts, 0n, q), x, P, a, f),
        stacked_bare(B.stack_block(B.block_of(q)), C.raw_part(ts, on, j, q), B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{j}), C.ahead_of(ts, q), B.near(ts, 0n, q), x, b))

# One block, seen from x: it never gives x anything.
def part_safe(+any: Bool, +ts: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +P: +List<B.Part>, +x: Nat, +q: B.Tile, +h: Yes(safe(ts, P, x, q))) ->
    M.Both(Yes(LS.clear(True{}, Some{C.full_part(any, ts, on, j, q)}, x, P)), Yes(V.bare(C.full_part(any, ts, on, j, q), x))):
  raw_both(ts, on, j, P, x, q, raw_clear(ts, on, j, P, x, q, opened(ts, P, x, q, h)), raw_bare(ts, on, j, P, x, q, opened(ts, P, x, q, h)), any, +g => stack_safe(B.block_of(q), ts, P, x, q, {==}, g, opened(ts, P, x, q, h)))
'''
ab=lambda goal: f"Empty.absurd({goal}, M.clash(h))"
def g1(b): return f"Yes(LS.clear(True{{}}, Some{{B.part_of(B.{b}{{}}, rot, it, t, M.Nominal{{}}, ts, j, on, ws)}}, x, P))"
belts=("Conveyor","Titanium","Armored"); spans=("Bridge","Phase"); sil=("Node","Unloader","Driver","Void"); gates=("Sorter","Inverted","Overflow","Underflow")
S1=cases(lambda b: "{==}" if b in sil else ab(g1(b)))
O1=cases(lambda b: "PF.or_r(V.avoid(ws, x), V.spurns(List.get(&2, B.Part, P, x), M.Silicon{}), s)" if b=="Smelter" else ab(g1(b)))
B1=cases(lambda b: "s" if b in belts else ab(g1(b)))
SP=cases(lambda b: "ends_far(B.link_way(ts, t), ws, x, s)" if b in spans else ab(g1(b)))
BA=cases(lambda b: "Empty.absurd(Yes(V.bare(B.part_of(B.%s{}, rot, it, t, M.Nominal{}, ts, j, on, ws), x)), M.clash(h))"%b if b in gates else "{==}")
out=out.replace("SILENT1",S1).replace("OVEN1",O1).replace("BELT1",B1).replace("SPAN1",SP).replace("BARE1",BA)
nk='''def not_kind(b: B.Block, +g: Yes(B.stack_block(b)), +h: Yes(gateless(b))) -> Empty:
  match b:
'''+cases(lambda b: "M.clash(h)" if b=="Plastanium" else "M.clash(g)")+'''
def tray_clear(+rot: Game.Rot, +ws: +List<B.Way>, +x: Nat, +h: Yes(V.avoid(ws, x))) -> Yes(V.away(B.pick4(B.four(ws), rot), x) && V.avoid(ws, x)):
  Pl.and_i(V.away(B.pick4(B.four(ws), rot), x), V.avoid(ws, x), N.pick_away(B.four(ws), rot, x, N.four_off(ws, x, h)), h)

'''
out=out.replace("def stack_safe(",nk+"def stack_safe(")
open("model/LeakParts.bend","w").write(out)
