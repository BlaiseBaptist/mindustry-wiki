exec(open("explore/cross/mouth.py").read().split("o='''")[0])
D=G+", +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk)))"
d=g+", on, k, tk, ek, uk"
N_="B.tlen(B.shift(T))"
PS="C.site_parts(TS_, on)"
o='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./LeakGroup.bend as G
import ./LeakHollow.bend as Ho
import ./LeakLists.bend as LL
import ./LeakMate.bend as J
import ./LeakMates.bend as Q
import ./LeakMouth.bend as Mo
import ./LeakNear.bend as N
import ./LeakPick.bend as K
import ./LeakPlace.bend as L
import ./LeakSetup.bend as Se
import ./LeakStill.bend as R
import ./LeakVisit.bend as V
import ./LeakWhole.bend as Wh
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Timing.bend as T
import ./Tight.bend as Ti

# The blocks beside the unloader k, sorted: the smelters with the other unloaders that serve them, and
# the rest. What LeakSetup asks about these lists.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- What stands outside ----

def dull(+b: B.Block) -> Bool:
  B.is_belt(b) || (C.is_span(b) || C.is_void(b))

def dull_sm(b: B.Block, +h: Yes(dull(b)), +g: Yes(PF.smelts(b))) -> Empty:
  match b:
DSM
def dull_unl(b: B.Block, +h: Yes(dull(b)), +g: Yes(W.is_unl(b))) -> Empty:
  match b:
DUN
def dull_stack(b: B.Block, +h: Yes(dull(b))) -> No(B.stack_block(b)):
  match b:
DST
def dull_belt(+b: B.Block, +h: Yes(B.is_belt(b))) -> Yes(dull(b)):
  PF.or_l(B.is_belt(b), C.is_span(b) || C.is_void(b), h)

def dull_span(+b: B.Block, +h: Yes(C.is_span(b))) -> Yes(dull(b)):
  PF.or_r(B.is_belt(b), C.is_span(b) || C.is_void(b), PF.or_l(C.is_span(b), C.is_void(b), h))

def dull_out(+l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +h: Yes(dull(b)), +q: B.Tile, +e: {B.outside(b, l, r, to) == q : B.Tile}) -> Yes(dull(B.block_of(q))):
  %e : Yes(dull(B.block_of(_)))
  %Equal.sym(B.Block, B.block_of(B.outside(b, l, r, to)), b, L.kind_is(l, b, r, to)) : Yes(dull(_))
  h

def dull_drain(op: P.Outlet, +q: B.Tile, +e: {C.out_tile(op) == q : B.Tile}) -> Yes(dull(B.block_of(q))):
  match op:
    case P.Outlet{+x, +y, +s}:
      dull_out(C.spot_out(x, y, s, C.G1{}), B.Conveyor{}, s, None{}, {==}, q, e)

def dull_void(op: P.Outlet, +g: C.Gap, +q: B.Tile, +e: {C.void_tile(op, g) == q : B.Tile}) -> Yes(dull(B.block_of(q))):
  match op:
    case P.Outlet{+x, +y, +s}:
      dull_out(C.spot_out(x, y, s, g), B.Void{}, s, None{}, {==}, q, e)

def dull_fed(+I: +List<P.Inlet>, +Os: +List<P.Outlet>, +ts: +List<B.Tile>, +q: B.Tile, h: C.BeltIn(I, q) | (C.SpanIn(I, q) | C.BeltOut(Os, ts, q))) -> Yes(dull(B.block_of(q))):
  match h:
    case Inl{z}:
      (n, h1) = z
      (+p, h2) = h1
      (e, h3) = h2
      (+b, h4) = h3
      (+kb, +eq) = h4
      dull_out(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}), b, B.back(C.in_side(p)), None{}, dull_belt(b, kb), q, eq)
    case Inr{Inl{z}}:
      (n, h1) = z
      (+p, h2) = h1
      (e, h3) = h2
      (+b, h4) = h3
      (+kb, +eq) = h4
      dull_out(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), b, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, dull_span(b, kb), q, eq)
    case Inr{Inr{z}}:
      (n, h1) = z
      (op, h2) = h1
      (e, h3) = h2
      (+eq, h4) = h3
      dull_drain(op, q, eq)

def dull_supply(+I: +List<P.Inlet>, +us: +List<B.Tile>, +ts: +List<B.Tile>, +m: Nat, +q: B.Tile, h: C.Supply(I, us, ts, m, q)) -> Yes(dull(B.block_of(q))):
  (n, h1) = h
  (+p, h2) = h1
  (e, h3) = h2
  (+eq, ah) = h3
  dull_out(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(C.entry_in(us, p))), B.Conveyor{}, B.back(C.in_side(p)), None{}, {==}, q, eq)

def dull_sink(+Os: +List<P.Outlet>, +q: B.Tile, h: C.Voided(Os, q)) -> Yes(dull(B.block_of(q))):
  (n, h1) = h
  (op, h2) = h1
  (+g, h3) = h2
  (e, +eq) = h3
  dull_void(op, g, q, eq)

def Seat(+T: +List<B.Tile>, +j: Nat, +q: B.Tile) -> Type:
  M.Both(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, N_))) | Yes(dull(B.block_of(q)))

def seat2(G_, +j: Nat, +q: B.Tile, r: C.Role(T, I, Os, j, q)) -> Seat(T, j, q):
  match r:
    case Inl{z}:
      (a, l) = z
      Inl{(a, l)}
    case Inr{Inl{z}}:
      (a, h) = z
      Inr{dull_fed(I, Os, TS_, q, h)}
    case Inr{Inr{Inl{z}}}:
      (a, h) = z
      Inr{dull_supply(I, B.shift(T), TS_, C.low(T, I, Os), q, h)}
    case Inr{Inr{Inr{h}}}:
      Inr{dull_sink(Os, q, h)}

# A block of the print, or a belt, a bridge or a void outside.
def seat(G_, +j: Nat, +q: B.Tile, +e: C.At(TS_, j, q)) -> Seat(T, j, q):
  seat2(g_, j, q, C.role(T, I, Os, w, j, q, e))

def own_if(+T: +List<B.Tile>, +j: Nat, +q: B.Tile, -n: Yes(dull(B.block_of(q))) -> Empty, s: Seat(T, j, q)) -> Seat(T, j, q):
  s

def sm_own(+T: +List<B.Tile>, +j: Nat, +q: B.Tile, +g: Yes(PF.sm(q)), s: Seat(T, j, q)) -> M.Both(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, N_))):
  match s:
    case Inl{z}:
      z
    case Inr{h}:
      Empty.absurd(M.Both(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, N_))), dull_sm(B.block_of(q), h, g))

def unl_own(+T: +List<B.Tile>, +j: Nat, +q: B.Tile, +g: Yes(W.is_unl(B.block_of(q))), s: Seat(T, j, q)) -> M.Both(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, N_))):
  match s:
    case Inl{z}:
      z
    case Inr{h}:
      Empty.absurd(M.Both(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, N_))), dull_unl(B.block_of(q), h, g))

def at_in(-A: Data, -B1: Data, h: M.Both(A, B1)) -> A:
  (a, b) = h
  a

def lt_in(-A: Data, -B1: Data, h: M.Both(A, B1)) -> B1:
  (a, b) = h
  b

# ---- Parts and cells by kind ----

def sm_no_unl(b: B.Block, +h: Yes(PF.smelts(b)), +g: Yes(W.is_unl(b))) -> Empty:
  match b:
SNU
def plain_unl(b: B.Block, +h: Yes(PF.smelts(b) || B.is_node(b)), +g: Yes(W.is_unl(b))) -> Empty:
  match b:
PNU
def plain_stack(b: B.Block, +h: Yes(PF.smelts(b) || B.is_node(b))) -> No(B.stack_block(b)):
  match b:
PNS
def unl_stack(b: B.Block, +h: Yes(W.is_unl(b))) -> No(B.stack_block(b)):
  match b:
UNS
def sm_stack(b: B.Block, +h: Yes(PF.smelts(b))) -> No(B.stack_block(b)):
  match b:
SMS
def Oven1(-p: B.Part) -> Data:
  Sigma<&2, &2, Bool, on => Sigma<&2, &2, +List<B.Way>, near => {Some{p} == Some{B.Oven{on, 1, 40, near}} : Maybe<&2, B.Part>}>>

def oven_raw(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +h: Yes(PF.smelts(b))) -> Oven1(B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)):
  match b:
OVR
def oven_put(+P: +List<B.Part>, +j: Nat, +p: B.Part, +e: {List.get(&2, B.Part, P, j) == Some{p} : Maybe<&2, B.Part>}, h: Oven1(p)) -> Q.Oven(j, P):
  (on, h1) = h
  (near, f) = h1
  (on, (near, Equal.trans(Maybe<&2, B.Part>, List.get(&2, B.Part, P, j), Some{p}, Some{B.Oven{on, 1, 40, near}}, e, f)))

def oven_at(+ts: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +q: B.Tile, +e: C.At(ts, j, q), +h: Yes(PF.sm(q))) -> Q.Oven(j, C.site_parts(ts, on)):
  oven_put(C.site_parts(ts, on), j, C.raw_part(ts, on, j, q), Mo.part_raw(ts, on, j, q, e, sm_stack(B.block_of(q), h)), oven_raw(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), h))

def lift_raw(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +h: Yes(W.is_unl(b))) -> {Some{B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}:
  match b:
LIR
def lift_at(+ts: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +q: B.Tile, +e: C.At(ts, j, q), +h: Yes(W.is_unl(B.block_of(q)))) -> {List.get(&2, B.Part, C.site_parts(ts, on), j) == Some{B.Lifter{B.set_of(q), 11, 60}} : Maybe<&2, B.Part>}:
  Equal.trans(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), j), Some{C.raw_part(ts, on, j, q)}, Some{B.Lifter{B.set_of(q), 11, 60}}, Mo.part_raw(ts, on, j, q, e, unl_stack(B.block_of(q), h)),
    lift_raw(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), h))

def loose_raw(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +h: No(B.stack_block(b))) -> Yes(R.unstacked(Some{B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)})):
  match b:
LOR
def loose_at(+ts: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +q: B.Tile, +e: C.At(ts, j, q), +h: No(B.stack_block(B.block_of(q)))) -> Yes(R.unstacked(List.get(&2, B.Part, C.site_parts(ts, on), j))):
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), j), Some{C.raw_part(ts, on, j, q)}, Mo.part_raw(ts, on, j, q, e, h)) : Yes(R.unstacked(_))
  loose_raw(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), h)

def smelt_cell(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +row: +List<Nat>, +h: Yes(PF.smelts(b))) -> {B.fresh(b, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}:
  match b:
SCE
def lift_cell(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +row: +List<Nat>, +h: Yes(W.is_unl(b))) -> {B.fresh(b, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}:
  match b:
LCE
def hollow_cell(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +row: +List<Nat>, +h: Yes(Bool.not(PF.smelts(b)))) -> Yes(Ho.hollow(Some{B.fresh(b, rot, ws, row)})):
  match b:
HCE
def sm_ups(b: B.Block, +h: Yes(PF.smelts(b))) -> Yes(B.updates(b)):
  match b:
SUP
def unl_ups(b: B.Block, +h: Yes(W.is_unl(b))) -> Yes(B.updates(b)):
  match b:
UUP
# ---- The lists ----

def put(b: Bool, x: Nat, r: +List<Nat>) -> +List<Nat>:
  match b:
    case True{}:
      x <> r
    case False{}:
      r

def putm(b: Bool, x: G.Mated, r: +List<G.Mated>) -> +List<G.Mated>:
  match b:
    case True{}:
      x <> r
    case False{}:
      r

# An unloader of the print beside q that isn't k.
def mate(+u: B.Tile, +p: Nat, +n: Nat, +k: Nat, +q: B.Tile) -> Bool:
  (W.is_unl(B.block_of(u)) && Nat.is_lt(p, n)) && (W.touched(B.touching(u, q)) && Bool.not(Nat.is_eq(p, k)))

def us_of(qs: +List<B.Tile>, +p: Nat, +n: Nat, +k: Nat, +q: B.Tile) -> +List<Nat>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{+u, r}:
      put(mate(u, p, n, k, q), p, us_of(r, 1n+p, n, k, q))

def server(+q: B.Tile, +j: Nat, +i: Nat, +tk: B.Tile) -> Bool:
  W.touched(B.touching(tk, q)) && (PF.sm(q) && Bool.not(Nat.is_eq(j, i)))

def js_of(qs: +List<B.Tile>, +j: Nat, +ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +tk: B.Tile) -> +List<G.Mated>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{+q, r}:
      putm(server(q, j, i, tk), G.Mated{j, us_of(ts, 0n, n, k, q)}, js_of(r, 1n+j, ts, n, i, k, tk))

def other(+q: B.Tile, +j: Nat, +o: Nat, +tk: B.Tile) -> Bool:
  W.touched(B.touching(tk, q)) && (Bool.not(PF.sm(q)) && Bool.not(Nat.is_eq(j, o)))

def xs_of(qs: +List<B.Tile>, +j: Nat, +o: Nat, +tk: B.Tile) -> +List<Nat>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{+q, r}:
      put(other(q, j, o, tk), j, xs_of(r, 1n+j, o, tk))

# ---- Being in them ----

def put_here(+b: Bool, +x: Nat, +r: +List<Nat>, +h: Yes(b)) -> Yes(J.member(put(b, x, r), x)):
  %Equal.sym(Bool, b, True{}, h) : Yes(J.member(put(_, x, r), x))
  PF.or_l(Nat.is_eq(x, x), J.member(r, x), M.nat_same(x))

def put_past(b: Bool, +x: Nat, +r: +List<Nat>, +y: Nat, +h: Yes(J.member(r, y))) -> Yes(J.member(put(b, x, r), y)):
  match b:
    case True{}:
      PF.or_r(Nat.is_eq(y, x), J.member(r, y), h)
    case False{}:
      h

def us_has(qs: +List<B.Tile>, m: Nat, +p: Nat, +n: Nat, +k: Nat, +q: B.Tile, +u: B.Tile, +e: C.At(qs, m, u), +h: Yes(mate(u, Nat.add(m, p), n, k, q))) -> Yes(J.member(us_of(qs, p, n, k, q), Nat.add(m, p))):
  match qs m:
    case Nil{} m:
      W.get_nil(m, u, Yes(J.member(Nil{}, Nat.add(m, p))), e)
    case Con{+v, +r} 0n:
      put_here(mate(v, p, n, k, q), p, us_of(r, 1n+p, n, k, q), (%Equal.sym(B.Tile, v, u, W.tile_same(v, u, e)) : Yes(mate(_, p, n, k, q))
        h))
    case Con{+v, +r} 1n++j:
      put_past(mate(v, p, n, k, q), p, us_of(r, 1n+p, n, k, q), 1n+Nat.add(j, p), (%A.add_succ(j, p) : Yes(J.member(us_of(r, 1n+p, n, k, q), _))
        us_has(r, j, {1n+p : Nat}, n, k, q, u, e, (%Equal.sym(Nat, Nat.add(j, 1n+p), 1n+Nat.add(j, p), A.add_succ(j, p)) : Yes(mate(u, _, n, k, q))
          h))))

def xs_has(qs: +List<B.Tile>, m: Nat, +p: Nat, +o: Nat, +tk: B.Tile, +u: B.Tile, +e: C.At(qs, m, u), +h: Yes(other(u, Nat.add(m, p), o, tk))) -> Yes(J.member(xs_of(qs, p, o, tk), Nat.add(m, p))):
  match qs m:
    case Nil{} m:
      W.get_nil(m, u, Yes(J.member(Nil{}, Nat.add(m, p))), e)
    case Con{+v, +r} 0n:
      put_here(other(v, p, o, tk), p, xs_of(r, 1n+p, o, tk), (%Equal.sym(B.Tile, v, u, W.tile_same(v, u, e)) : Yes(other(_, p, o, tk))
        h))
    case Con{+v, +r} 1n++j:
      put_past(other(v, p, o, tk), p, xs_of(r, 1n+p, o, tk), 1n+Nat.add(j, p), (%A.add_succ(j, p) : Yes(J.member(xs_of(r, 1n+p, o, tk), _))
        xs_has(r, j, {1n+p : Nat}, o, tk, u, e, (%Equal.sym(Nat, Nat.add(j, 1n+p), 1n+Nat.add(j, p), A.add_succ(j, p)) : Yes(other(u, _, o, tk))
          h))))

def putm_here(+b: Bool, +x: Nat, +us: +List<Nat>, +r: +List<G.Mated>, +h: Yes(b)) -> Yes(R.mated(putm(b, G.Mated{x, us}, r), x)):
  %Equal.sym(Bool, b, True{}, h) : Yes(R.mated(putm(_, G.Mated{x, us}, r), x))
  PF.or_l(Nat.is_eq(x, x), R.mated(r, x), M.nat_same(x))

def putm_past(b: Bool, +x: Nat, +us: +List<Nat>, +r: +List<G.Mated>, +y: Nat, +h: Yes(R.mated(r, y))) -> Yes(R.mated(putm(b, G.Mated{x, us}, r), y)):
  match b:
    case True{}:
      PF.or_r(Nat.is_eq(y, x), R.mated(r, y), h)
    case False{}:
      h

def js_has(qs: +List<B.Tile>, m: Nat, +p: Nat, +ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +tk: B.Tile, +u: B.Tile, +e: C.At(qs, m, u), +h: Yes(server(u, Nat.add(m, p), i, tk))) -> Yes(R.mated(js_of(qs, p, ts, n, i, k, tk), Nat.add(m, p))):
  match qs m:
    case Nil{} m:
      W.get_nil(m, u, Yes(R.mated(Nil{}, Nat.add(m, p))), e)
    case Con{+v, +r} 0n:
      putm_here(server(v, p, i, tk), p, us_of(ts, 0n, n, k, v), js_of(r, 1n+p, ts, n, i, k, tk), (%Equal.sym(B.Tile, v, u, W.tile_same(v, u, e)) : Yes(server(_, p, i, tk))
        h))
    case Con{+v, +r} 1n++j:
      putm_past(server(v, p, i, tk), p, us_of(ts, 0n, n, k, v), js_of(r, 1n+p, ts, n, i, k, tk), 1n+Nat.add(j, p), (%A.add_succ(j, p) : Yes(R.mated(js_of(r, 1n+p, ts, n, i, k, tk), _))
        js_has(r, j, {1n+p : Nat}, ts, n, i, k, tk, u, e, (%Equal.sym(Nat, Nat.add(j, 1n+p), 1n+Nat.add(j, p), A.add_succ(j, p)) : Yes(server(u, _, i, tk))
          h))))
'''
def ex(goal,bad): return lambda b: goal
A_=lambda ty: (lambda b: "Empty.absurd(%s, M.clash(h))"%ty.replace("BB","B.%s{}"%b))
def sel(keep,ty,good="{==}"): return cases(lambda b: good if b in keep else A_(ty)(b))
notsm=[b for b in blocks if b!="Smelter"]
sub={"DSM":cases(lambda b:"M.clash(h)" if b in("Smelter",) else "M.clash(g)"),
"DUN":cases(lambda b:"M.clash(h)" if b in("Unloader",) else "M.clash(g)"),
"DST":cases(lambda b:"{==}" if b!="Plastanium" else "Empty.absurd(No(True{}), M.clash(h))"),
"SNU":cases(lambda b:"M.clash(h)" if b!="Smelter" else "M.clash(g)"),
"PNU":cases(lambda b:"M.clash(h)" if b=="Unloader" else "M.clash(g)"),
"PNS":cases(lambda b:"{==}" if b!="Plastanium" else "Empty.absurd(No(True{}), M.clash(h))"),
"OVR":sel(["Smelter"],"Oven1(B.part_of(BB, rot, it, t, M.Nominal{}, ts, j, on, ws))","(on, (ws, {==}))"),
"LIR":sel(["Unloader"],"{Some{B.part_of(BB, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}"),
"LOR":cases(lambda b:"{==}" if b!="Plastanium" else "Empty.absurd(Yes(R.unstacked(Some{B.part_of(B.Plastanium{}, rot, it, t, M.Nominal{}, ts, j, on, ws)})), A.true_false(h))"),
"SCE":sel(["Smelter"],"{B.fresh(BB, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}"),
"LCE":sel(["Unloader"],"{B.fresh(BB, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}"),
"SUP":sel(["Smelter"],"Yes(B.updates(BB))"),"UUP":sel(["Unloader"],"Yes(B.updates(BB))"),
"HCE":cases(lambda b:"h" if b=="Smelter" else ("hollow_flips(rot)" if b in("Sorter","Inverted","Overflow","Underflow") else "{==}")),
}
sub["UNS"]=sub["PNS"]; sub["SMS"]=sub["PNS"]
import re
o=o.replace("def hollow_cell(","""def hollow_flips(rot: Game.Rot) -> Yes(Ho.hollow(Some{B.flips_of(rot)})):
  match rot:
"""+"".join(f"    case Game.{x}{{}}:\n      {{==}}\n" for x in R)+"\ndef hollow_cell(")
o=re.sub(r"def own_if.*?\n\n","",o,flags=re.S)
for a,b in sub.items(): o=o.replace("\n"+a+"\n","\n"+b+"\n")
def fin(o):
    for a,b in (("PS_",PS),("D_",D),("d_",d),("G_",G),("g_",g),("N_",N_),("TS_",TS)): o=re.sub(r"(?<![A-Za-z0-9_])"+a+r"(?![A-Za-z0-9_])",lambda m:b,o)
    return o
o=fin(o)
if __name__=="__main__": open("model/LeakSeats.bend","w").write(o)
