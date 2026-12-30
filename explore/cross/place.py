from geo import rim2
import re
blocks="Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void".split()
def cases(f, ind="    "):
    return "".join(f"{ind}case B.{b}{{}}:\n{ind}  {f(b)}\n" for b in blocks)
# shared parameter groups
G="+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os)"
g="T, I, Os, w"
KI="+i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti))"
ki="i, ti, ei, si"
# the outlet X Y S, its belt at o, its sink at v, k's tile over the port
OO="+k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{}))"
oo="k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev"
TS="C.ground(T, I, Os)"
OT="C.out_tile(P.Outlet{X, Y, S})"; VT="C.void_tile(P.Outlet{X, Y, S}, C.G2{})"
OC="C.spot_out(X, Y, S, C.G1{})"
def inbelt(b,x="x",y="y",s="s",gg="g"): return f"B.outside({b}, C.spot_out({x}, {y}, {s}, {gg}), B.back({s}), None{{}})"
out=f'''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Crossed.bend as X
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./LeakMate.bend as J
import ./LeakNear.bend as N
import ./LeakParts.bend as Q
import ./LeakVisit.bend as V
import ./LeakWhole.bend as Wh
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Slope.bend as Sl

# Where the blocks stand: nothing but the unloader k reaches the smelter i, nor the belt outside the
# outlet k stands on.

def Yes(b: Bool) -> Data:
  {{b == True{{}} : Bool}}

def No(b: Bool) -> Data:
  {{b == False{{}} : Bool}}

{rim2()}
# ---- One tile ----

def link_free(m: Maybe<&2, B.Way>, +ts: +List<B.Tile>, +q: B.Tile, +x: Nat, +tx: B.Tile, +e: C.At(ts, x, tx), +n: No(C.is_span(B.block_of(tx))), +em: {{B.link_way(ts, q) == m : Maybe<&2, B.Way>}}) -> Yes(N.unlinked(m, x)):
  match m:
    case None{{}}:
      {{==}}
    case Some{{B.Way{{+j, +d}}}}:
      N.not_no(Nat.is_eq(j, x), Pl.refute(Nat.is_eq(j, x), +y => M.clash(Equal.trans(Bool, False{{}}, C.is_span(B.block_of(tx)), True{{}}, Equal.sym(Bool, C.is_span(B.block_of(tx)), False{{}}, n), (%e : Yes(C.span_at(_))
        %M.nat_sound(j, x, y) : Yes(C.span_at(List.get(&2, B.Tile, ts, _)))
        C.link_target(ts, q, j, d, em))))))

def safe1(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes(V.avoid(B.near(ts, 0n, q), x)), +u: Yes(N.unlinked(B.link_way(ts, q), x))) -> Yes(Q.safe(ts, R, x, q)):
  PF.or_l(V.avoid(B.near(ts, 0n, q), x) && N.unlinked(B.link_way(ts, q), x), Q.silent(B.block_of(q)) || ((PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{{}})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)))),
    Pl.and_i(V.avoid(B.near(ts, 0n, q), x), N.unlinked(B.link_way(ts, q), x), a, u))

def safe2(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes(Q.silent(B.block_of(q)))) -> Yes(Q.safe(ts, R, x, q)):
  PF.or_r(V.avoid(B.near(ts, 0n, q), x) && N.unlinked(B.link_way(ts, q), x), Q.silent(B.block_of(q)) || ((PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{{}})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)))),
    PF.or_l(Q.silent(B.block_of(q)), (PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{{}})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x))), a))

def safe_late(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes((PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{{}})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x))))) -> Yes(Q.safe(ts, R, x, q)):
  PF.or_r(V.avoid(B.near(ts, 0n, q), x) && N.unlinked(B.link_way(ts, q), x), Q.silent(B.block_of(q)) || ((PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{{}})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)))),
    PF.or_r(Q.silent(B.block_of(q)), (PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{{}})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x))), a))

def safe3(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes(PF.sm(q)), +b: Yes(V.spurns(List.get(&2, B.Part, R, x), M.Silicon{{}}))) -> Yes(Q.safe(ts, R, x, q)):
  safe_late(ts, R, x, q, PF.or_l(PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{{}}), (B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)),
    Pl.and_i(PF.sm(q), V.spurns(List.get(&2, B.Part, R, x), M.Silicon{{}}), a, b)))

def safe4(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes(B.is_belt(B.block_of(q))), +b: Yes(V.away(C.ahead_of(ts, q), x))) -> Yes(Q.safe(ts, R, x, q)):
  safe_late(ts, R, x, q, PF.or_r(PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{{}}), (B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)),
    PF.or_l(B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x), C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x), Pl.and_i(B.is_belt(B.block_of(q)), V.away(C.ahead_of(ts, q), x), a, b))))

def safe5(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes(C.is_span(B.block_of(q))), +b: Yes(Q.some_unlinked(B.link_way(ts, q), x))) -> Yes(Q.safe(ts, R, x, q)):
  safe_late(ts, R, x, q, PF.or_r(PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{{}}), (B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)),
    PF.or_r(B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x), C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x), Pl.and_i(C.is_span(B.block_of(q)), Q.some_unlinked(B.link_way(ts, q), x), a, b))))

# A tile that doesn't touch x.
def far(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +tx: B.Tile, +e: C.At(ts, x, tx), +n: No(C.is_span(B.block_of(tx))), +q: B.Tile, +m: {{B.touching(q, tx) == None{{}} : Maybe<&2, Game.Rot>}}) -> Yes(Q.safe(ts, R, x, q)):
  safe1(ts, R, x, q, N.off_at(ts, x, q, tx, e, m), link_free(B.link_way(ts, q), ts, q, x, tx, e, n, {{==}}))

# A bridge: with a link it leads elsewhere, without one it doesn't touch x.
def span_far(m: Maybe<&2, B.Way>, +ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +tx: B.Tile, +e: C.At(ts, x, tx), +n: No(C.is_span(B.block_of(tx))), +q: B.Tile, +sp: Yes(C.is_span(B.block_of(q))), +t: {{B.touching(q, tx) == None{{}} : Maybe<&2, Game.Rot>}}) -> Yes(Q.safe(ts, R, x, q)):
  far(ts, R, x, tx, e, n, q, t)

def off_none(m: Maybe<&2, Game.Rot>, f: @d:Game.Rot -> {{m == Some{{d}} : Maybe<&2, Game.Rot>}} -> Empty) -> {{m == None{{}} : Maybe<&2, Game.Rot>}}:
  match m:
    case None{{}}:
      {{==}}
    case Some{{+d}}:
      Empty.absurd({{Some{{d}} == None{{}} : Maybe<&2, Game.Rot>}}, f(d)({{==}}))

def on_some(+m: Maybe<&2, Game.Rot>, +d: Game.Rot, +e: {{m == Some{{d}} : Maybe<&2, Game.Rot>}}) -> Yes(H.on_side(m, d)):
  %Equal.sym(Maybe<&2, Game.Rot>, m, Some{{d}}, e) : Yes(H.on_side(_, d))
  H.same_rot_self(d)

def meet_some(+p: B.Tile, +q: B.Tile, +d: Game.Rot, +e: {{B.touching(p, q) == Some{{d}} : Maybe<&2, Game.Rot>}}) -> Yes(W.meets(p, q)):
  W.meets_l(p, q, (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(p, q), Some{{d}}, e) : Yes(W.touched(_))
    {{==}}))

def in_one(+a: Nat, +x: Nat, +h: Yes(M.inside(x, a, 1n))) -> {{a == x : Nat}}:
  A.le_antisym(a, x, M.left(Nat.is_le(a, x), Nat.is_lt(x, Nat.add(a, 1n)), h), PF.lt_succ_e(x, a, (%A.add_comm(a, 1n) : Yes(Nat.is_lt(x, _))
    M.right(Nat.is_le(a, x), Nat.is_lt(x, Nat.add(a, 1n)), h))))

# A tile of size one has one cell.
def one_cell(l: Game.Link, m: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +one: {{B.size(b) == 1n : Nat}}, +h: Yes(C.over_link(B.outside(b, l, r, to), m))) -> {{l == m : Game.Link}}:
  match l m:
    case Game.Link{{+a, +c}} Game.Link{{+x, +y}}:
      +z = {{(%one : Yes(M.inside(x, a, _) && M.inside(y, c, _)) h) : Yes(M.inside(x, a, 1n) && M.inside(y, c, 1n))}}
      %in_one(a, x, M.left(M.inside(x, a, 1n), M.inside(y, c, 1n), z)) : {{Game.Link{{a, c}} == Game.Link{{_, y}} : Game.Link}}
      %in_one(c, y, M.right(M.inside(x, a, 1n), M.inside(y, c, 1n), z)) : {{Game.Link{{a, c}} == Game.Link{{a, _}} : Game.Link}}
      {{==}}

def same_at(+ts: +List<B.Tile>, +a: Nat, +b: Nat, +p: B.Tile, +q: B.Tile, +e: {{a == b : Nat}}, +x: C.At(ts, a, p), +y: C.At(ts, b, q)) -> {{p == q : B.Tile}}:
  C.some_eq(p, q, Equal.trans(Maybe<&2, B.Tile>, Some{{p}}, List.get(&2, B.Tile, ts, a), Some{{q}}, Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, a), Some{{p}}, x), (%Equal.sym(Nat, a, b, e) : C.At(ts, _, q)
    y)))

# Two tiles over one cell are one tile.
def one_tile(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +a: Nat, +b: Nat, +p: B.Tile, +q: B.Tile, +l: Game.Link, +x: C.At({TS}, a, p), +y: C.At({TS}, b, q), +h: Yes(C.over_link(p, l)), +g: Yes(C.over_link(q, l))) -> {{p == q : B.Tile}}:
  same_at({TS}, a, b, p, q, C.one_block({TS}, a, b, p, q, l, x, y, h, g, C.world_apart(T, I, Os, w)), x, y)

def port_sm(b: B.Block, +h: Yes(B.is_port(b)), +g: Yes(PF.smelts(b))) -> Empty:
  match b:
{cases(lambda b: "M.clash(h)" if b=="Smelter" else "M.clash(g)")}
def sm_no_span(b: B.Block, +g: Yes(PF.smelts(b))) -> No(C.is_span(b)):
  match b:
{cases(lambda b: "{==}" if b=="Smelter" else f"Empty.absurd(No(C.is_span(B.{b}{{}})), M.clash(g))")}
def unl_silent(b: B.Block, +g: Yes(W.is_unl(b))) -> Yes(Q.silent(b)):
  match b:
{cases(lambda b: "{==}" if b=="Unloader" else f"Empty.absurd(Yes(Q.silent(B.{b}{{}})), M.clash(g))")}
def nd_silent(b: B.Block, +g: Yes(B.is_node(b))) -> Yes(Q.silent(b)):
  match b:
{cases(lambda b: "{==}" if b=="Node" else f"Empty.absurd(Yes(Q.silent(B.{b}{{}})), M.clash(g))")}
def belt_quiet(b: B.Block, +g: Yes(B.is_belt(b))) -> Yes(Bool.not(W.is_unl(b))):
  match b:
{cases(lambda b: "{==}" if b!="Unloader" else "g")}
def span_quiet(b: B.Block, +g: Yes(C.is_span(b))) -> Yes(Bool.not(W.is_unl(b))):
  match b:
{cases(lambda b: "{==}" if b!="Unloader" else "g")}
# ---- The smelter i ----

# The port's own block.
def port_no({G}, {KI}, +x: Nat, +y: Nat, -s: Game.Rot, +c: Yes(C.over_link(ti, C.port_cell(x, y))), h: C.Port(B.shift(T), B.bounds(T), x, y, s)) -> Empty:
  (+a, h1) = h
  (+t, h2) = h1
  (+e, h3) = h2
  (+c2, h4) = h3
  (+pt, lk) = h4
  port_sm(B.block_of(ti), (%one_tile({g}, a, i, t, ti, C.port_cell(x, y), C.in_site(T, I, Os, a, t, e), C.in_site(T, I, Os, i, ti, ei), c2, c) : Yes(B.is_port(B.block_of(_)))
    pt), si)

def g1_only(g: C.Gap, +h: Yes(C.is_g1(g))) -> {{g == C.G1{{}} : C.Gap}}:
  match g:
    case C.G1{{}}:
      {{==}}
    case C.G2{{}}:
      Empty.absurd({{C.G2{{}} == C.G1{{}} : C.Gap}}, M.clash(h))
    case C.G3{{}}:
      Empty.absurd({{C.G3{{}} == C.G1{{}} : C.Gap}}, M.clash(h))

def looks_of(+T: +List<B.Tile>, +x: Nat, +y: Nat, -s: Game.Rot, h: C.Port(B.shift(T), B.bounds(T), x, y, s)) -> Yes(B.looks_out(B.bounds(T), x, y, s)):
  (a, h1) = h
  (t, h2) = h1
  (e, h3) = h2
  (c2, h4) = h3
  (pt, lk) = h4
  lk

# A belt that comes in from outside doesn't face i.
def in_past_i({G}, {KI}, +b: B.Block, +kb: Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), pt: C.Port(B.shift(T), B.bounds(T), x, y, s), +h: Yes(H.on_side(B.touching({inbelt("b")}, ti), B.back(s)))) -> Empty:
  +c = {{C.fronts(s, g, x, y, B.back(s), ti, b, B.back(s), None{{}}, C.belt_one(b, kb), h) : Yes(C.over_link(ti, C.step_link(C.spot_out(x, y, s, g), B.back(s))))}}
  +g1 = {{g1_only(g, M.right(P.same_rot(s, s), C.is_g1(g), C.rim(B.bounds(T), s, g, s, x, y, lk, C.boxed(T, i, ti, C.step_link(C.spot_out(x, y, s, g), B.back(s)), ei, c)))) : {{g == C.G1{{}} : C.Gap}}}}
  port_no({g}, {ki}, x, y, s, (%C.near_cell(s, x, y) : Yes(C.over_link(ti, _))
    %g1 : Yes(C.over_link(ti, C.step_link(C.spot_out(x, y, s, _), B.back(s))))
    c), pt)

def belt_i({G}, +R: +List<B.Part>, {KI}, +q: B.Tile, +b: B.Block, +kb: Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, pt: C.Port(B.shift(T), B.bounds(T), x, y, s), +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +eq: {{{inbelt("b")} == q : B.Tile}}) -> Yes(Q.safe({TS}, R, i, q)):
  %eq : Yes(Q.safe({TS}, R, i, _))
  +u = {{{inbelt("b")} : B.Tile}}
  belt_i2({g}, R, {ki}, b, kb, x, y, s, g, Pl.refute(H.on_side(B.touching(u, ti), B.back(s)), +h => in_past_i({g}, {ki}, b, kb, x, y, s, g, lk, pt, h)))

# A belt outside an outlet doesn't either: its sink is in front.
def out_past_i({G}, {KI}, +x: Nat, +y: Nat, +s: Game.Rot, +n: Nat, +en: C.At({TS}, n, C.void_tile(P.Outlet{{x, y, s}}, C.G2{{}})), +h: Yes(H.on_side(B.touching(C.out_tile(P.Outlet{{x, y, s}}), ti), s))) -> Empty:
  +c = {{(%C.next_cell(s, x, y) : Yes(C.over_link(ti, _))
    C.fronts(s, C.G1{{}}, x, y, s, ti, B.Conveyor{{}}, s, None{{}}, {{==}}, h)) : Yes(C.over_link(ti, C.spot_out(x, y, s, C.G2{{}})))}}
  +sv = {{(%one_tile({g}, i, n, ti, C.void_tile(P.Outlet{{x, y, s}}, C.G2{{}}), C.spot_out(x, y, s, C.G2{{}}), C.in_site(T, I, Os, i, ti, ei), en, c, C.self_over(C.spot_out(x, y, s, C.G2{{}}), B.Void{{}}, s, None{{}}, {{==}})) : Yes(PF.sm(_))
    si) : Yes(PF.smelts(B.block_of(C.void_tile(P.Outlet{{x, y, s}}, C.G2{{}}))))}}
  M.clash((%kind_is(C.spot_out(x, y, s, C.G2{{}}), B.Void{{}}, s, None{{}}) : Yes(PF.smelts(_))
    sv))
'''
out+=f'''
def drain_i({G}, +R: +List<B.Part>, {KI}, +q: B.Tile, op: P.Outlet, +n: Nat, +en: C.At({TS}, n, C.void_tile(op, C.G2{{}})), +eq: {{C.out_tile(op) == q : B.Tile}}) -> Yes(Q.safe({TS}, R, i, q)):
  match op:
    case P.Outlet{{+x, +y, +s}}:
      %eq : Yes(Q.safe({TS}, R, i, _))
      safe4({TS}, R, i, C.out_tile(P.Outlet{{x, y, s}}), out_belt(x, y, s), N.front_away({TS}, C.out_tile(P.Outlet{{x, y, s}}), i, ti, C.in_site(T, I, Os, i, ti, ei), out_side_of(x, y, s, ti, Pl.refute(H.on_side(B.touching(C.out_tile(P.Outlet{{x, y, s}}), ti), s), +h => out_past_i({g}, {ki}, x, y, s, n, en, h)))))
'''
out=out.replace("# A belt outside an outlet doesn't either",f'''# placeholder
# A belt outside an outlet doesn't either''')
b2=f'''def out_tile_is(l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +tx: B.Tile, +h: No(H.on_side(B.touching(B.outside(b, l, r, to), tx), r))) -> No(H.on_side(B.touching(B.outside(b, l, r, to), tx), B.rot_of(B.outside(b, l, r, to)))):
  match l:
    case Game.Link{{x, y}}:
      h

def kind_is(l: Game.Link, +b: B.Block, -r: Game.Rot, -to: Maybe<&2, Game.Link>) -> {{B.block_of(B.outside(b, l, r, to)) == b : B.Block}}:
  match l:
    case Game.Link{{x, y}}:
      {{==}}

def belt_kind(+l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +kb: Yes(B.is_belt(b))) -> Yes(B.is_belt(B.block_of(B.outside(b, l, r, to)))):
  %Equal.sym(B.Block, B.block_of(B.outside(b, l, r, to)), b, kind_is(l, b, r, to)) : Yes(B.is_belt(_))
  kb

def belt_i2({G}, +R: +List<B.Part>, {KI}, +b: B.Block, +kb: Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, +h: No(H.on_side(B.touching({inbelt("b")}, ti), B.back(s)))) -> Yes(Q.safe({TS}, R, i, {inbelt("b")})):
  +u = {{{inbelt("b")} : B.Tile}}
  safe4({TS}, R, i, u, belt_kind(C.spot_out(x, y, s, g), b, B.back(s), None{{}}, kb), N.front_away({TS}, u, i, ti, C.in_site(T, I, Os, i, ti, ei), out_tile_is(C.spot_out(x, y, s, g), b, B.back(s), None{{}}, ti, h)))

def out_belt(+x: Nat, +y: Nat, +s: Game.Rot) -> Yes(B.is_belt(B.block_of(C.out_tile(P.Outlet{{x, y, s}})))):
  belt_kind(C.spot_out(x, y, s, C.G1{{}}), B.Conveyor{{}}, s, None{{}}, {{==}})

def out_side_of(+x: Nat, +y: Nat, +s: Game.Rot, +tx: B.Tile, +h: No(H.on_side(B.touching(C.out_tile(P.Outlet{{x, y, s}}), tx), s))) -> No(H.on_side(B.touching(C.out_tile(P.Outlet{{x, y, s}}), tx), B.rot_of(C.out_tile(P.Outlet{{x, y, s}})))):
  out_tile_is(C.spot_out(x, y, s, C.G1{{}}), B.Conveyor{{}}, s, None{{}}, tx, h)

'''
out=out.replace("def belt_i({",'def belt_i({') 
idx=out.index("# ---- The smelter i ----")
out=out[:idx]+b2+out[idx:]
out=out.replace("# placeholder\n","")
# drop unused span_far
out=re.sub(r"# A bridge: with a link it leads elsewhere.*?\n\n","",out,flags=re.S)
open("model/LeakPlace.bend","w").write(out)
q1='''
def span_kind_f(+l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +kb: Yes(C.is_span(b))) -> Yes(C.is_span(B.block_of(B.outside(b, l, r, to)))):
  %Equal.sym(B.Block, B.block_of(B.outside(b, l, r, to)), b, kind_is(l, b, r, to)) : Yes(C.is_span(_))
  kb

# A block two cells out touches nothing of the print.
def g2_off(G_, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +b: B.Block, +one: {B.size(b) == 1n : Nat}, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +d: Game.Rot, +e: {B.touching(B.outside(b, C.spot_out(x, y, s, C.G2{}), r, to), ti) == Some{d} : Maybe<&2, Game.Rot>}) -> Empty:
  +c = {C.fronts(s, C.G2{}, x, y, d, ti, b, r, to, one, on_some(B.touching(B.outside(b, C.spot_out(x, y, s, C.G2{}), r, to), ti), d, e)) : Yes(C.over_link(ti, C.step_link(C.spot_out(x, y, s, C.G2{}), d)))}
  M.clash(M.right(P.same_rot(B.back(d), s), False{}, C.rim(B.bounds(T), s, C.G2{}, B.back(d), x, y, lk, (%Equal.sym(Game.Rot, B.back(B.back(d)), d, X.back_twice(d)) : Yes(C.in_box(B.bounds(T), C.step_link(C.spot_out(x, y, s, C.G2{}), _)))
    C.boxed(T, i, ti, C.step_link(C.spot_out(x, y, s, C.G2{}), d), ei, c)))))

def span_i(G_, +R: +List<B.Part>, KI_, +q: B.Tile, +b: B.Block, +kb: Yes(C.is_span(b)), +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +eq: {C.far_tile(b, x, y, s) == q : B.Tile}) -> Yes(Q.safe(TS_, R, i, q)):
  %eq : Yes(Q.safe(TS_, R, i, _))
  far(TS_, R, i, ti, C.in_site(T, I, Os, i, ti, ei), sm_no_span(B.block_of(ti), si), C.far_tile(b, x, y, s),
    off_none(B.touching(C.far_tile(b, x, y, s), ti), d => +e => g2_off(g_, i, ti, ei, b, C.span_one(b, kb), B.back(s), Some{C.port_cell(x, y)}, x, y, s, lk, d, e)))

def void_safe(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, h: C.Voided(Os, q)) -> Yes(Q.safe(TS_, R, x, q)):
  (n, h1) = h
  (op, h2) = h1
  (+g, h3) = h2
  (eo, +eq) = h3
  %eq : Yes(Q.safe(TS_, R, x, _))
  void_safe2(TS_, R, x, op, g)

# ---- The print's own blocks and i ----

def as_plain(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +sp: Yes(V.spurns(List.get(&2, B.Part, R, x), M.Silicon{})), y: Yes(PF.sm(q)) | Yes(PF.nd(q))) -> Yes(Q.safe(ts, R, x, q)):
  match y:
    case Inl{a}:
      safe3(ts, R, x, q, a, sp)
    case Inr{a}:
      safe2(ts, R, x, q, nd_silent(B.block_of(q), a))

def is_k(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +k: Nat, +tk: B.Tile, +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +e: {j == k : Nat}) -> Yes(Q.safe(ts, R, x, q)):
  safe2(ts, R, x, q, unl_silent(B.block_of(q), (%Equal.sym(B.Tile, q, tk, same_at(ts, j, k, q, tk, e, eq, ek)) : Yes(W.is_unl(B.block_of(_)))
    uk)))

def near_i(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +k: Nat, +tk: B.Tile, +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +sp: Yes(V.spurns(List.get(&2, B.Part, R, x), M.Silicon{})), y: Yes(W.plain(q)) | Yes(Nat.is_eq(j, k))) -> Yes(Q.safe(ts, R, x, q)):
  match y:
    case Inl{a}:
      as_plain(ts, R, x, q, sp, Q.either(PF.sm(q), PF.nd(q), a))
    case Inr{a}:
      is_k(ts, R, x, j, q, eq, k, tk, ek, uk, M.nat_sound(j, k, a))

def own_i2(m: Maybe<&2, Game.Rot>, +ts: +List<B.Tile>, +n: Nat, +R: +List<B.Part>, +i: Nat, +ti: B.Tile, +ei: C.At(ts, i, ti), +si: Yes(PF.sm(ti)), +k: Nat, +tk: B.Tile, +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +al: Yes(W.alone(ts, 0n, n, ti, k)), +sp: Yes(V.spurns(List.get(&2, B.Part, R, i), M.Silicon{})), +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +lt: Yes(Nat.is_lt(j, n)), +em: {B.touching(q, ti) == m : Maybe<&2, Game.Rot>}) -> Yes(Q.safe(ts, R, i, q)):
  match m:
    case None{}:
      far(ts, R, i, ti, ei, sm_no_span(B.block_of(ti), si), q, em)
    case Some{+d}:
      near_i(ts, R, i, j, q, eq, k, tk, ek, uk, sp, Q.either(W.plain(q), Nat.is_eq(j, k), W.alone_at(ts, j, n, ti, k, q, eq, al, PF.or_l(Nat.is_lt(j, n), C.is_span(B.block_of(q)), lt), meet_some(q, ti, d, em))))

def in_look(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, w: C.World(T, I, Os), +n: Nat, +p: P.Inlet, +e: C.InAt(I, n, p)) -> C.Port(B.shift(T), B.bounds(T), C.in_x(p), C.in_y(p), C.in_side(p)):
  (a, w1) = w
  (b, w2) = w1
  (+c, d) = w2
  C.in_port(I, n, T, B.bounds(T), p, e, c)

def drain_v(G_, +R: +List<B.Part>, KI_, +q: B.Tile, +op: P.Outlet, +eq: {C.out_tile(op) == q : B.Tile}, h: &v:Nat -> C.At(TS_, v, C.void_tile(op, C.G2{}))) -> Yes(Q.safe(TS_, R, i, q)):
  (+v, e0) = h
  +ev = {e0 : C.At(TS_, v, C.void_tile(op, C.G2{}))}
  drain_i(g_, R, ki_, q, op, v, ev, eq)

def feed_i(G_, +R: +List<B.Part>, KI_, +q: B.Tile, h: C.BeltIn(I, q) | (C.SpanIn(I, q) | C.BeltOut(Os, TS_, q))) -> Yes(Q.safe(TS_, R, i, q)):
  match h:
    case Inl{z}:
      (+n, h1) = z
      (+p, h2) = h1
      (+e, h3) = h2
      (+b, h4) = h3
      (+kb, +eq) = h4
      belt_i(g_, R, ki_, q, b, kb, C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}, in_look(T, I, Os, w, n, p, e), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), eq)
    case Inr{Inl{z}}:
      (+n, h1) = z
      (+p, h2) = h1
      (+e, h3) = h2
      (+b, h4) = h3
      (+kb, +eq) = h4
      span_i(g_, R, ki_, q, b, kb, C.in_x(p), C.in_y(p), C.in_side(p), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), eq)
    case Inr{Inr{z}}:
      (n, h1) = z
      (+op, h2) = h1
      (e, h3) = h2
      (+eq, h4) = h3
      drain_v(g_, R, ki_, q, op, eq, h4)

def supply_i(G_, +R: +List<B.Part>, KI_, +q: B.Tile, h: C.Supply(I, B.shift(T), TS_, C.low(T, I, Os), q)) -> Yes(Q.safe(TS_, R, i, q)):
  (+n, h1) = h
  (+p, h2) = h1
  (+e, h3) = h2
  (+eq, ah) = h3
  belt_i(g_, R, ki_, q, B.Conveyor{}, {==}, C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(C.entry_in(B.shift(T), p)), in_look(T, I, Os, w, n, p, e), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), eq)

def safe_i2(G_, +R: +List<B.Part>, KI_, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +al: Yes(W.alone(TS_, 0n, B.tlen(B.shift(T)), ti, k)), +sp: Yes(V.spurns(List.get(&2, B.Part, R, i), M.Silicon{})), +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q), r: C.Role(T, I, Os, j, q)) -> Yes(Q.safe(TS_, R, i, q)):
  match r:
    case Inl{z}:
      (a, l0) = z
      +lt = {l0 : Yes(Nat.is_lt(j, B.tlen(B.shift(T))))}
      own_i2(B.touching(q, ti), TS_, B.tlen(B.shift(T)), R, i, ti, C.in_site(T, I, Os, i, ti, ei), si, k, tk, C.in_site(T, I, Os, k, tk, ek), uk, al, sp, j, q, eq, lt, {==})
    case Inr{Inl{z}}:
      (a, h) = z
      feed_i(g_, R, ki_, q, h)
    case Inr{Inr{Inl{z}}}:
      (a, h) = z
      supply_i(g_, R, ki_, q, h)
    case Inr{Inr{Inr{h}}}:
      void_safe(T, I, Os, R, i, q, h)

# Nothing but k hands anything to i.
def safe_i(G_, +R: +List<B.Part>, KI_, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +al: Yes(W.alone(TS_, 0n, B.tlen(B.shift(T)), ti, k)), +sp: Yes(V.spurns(List.get(&2, B.Part, R, i), M.Silicon{})), +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q)) -> Yes(Q.safe(TS_, R, i, q)):
  safe_i2(g_, R, ki_, k, tk, ek, uk, al, sp, j, q, eq, C.role(T, I, Os, w, j, q, eq))
'''
q0='''
def void_safe2(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, op: P.Outlet, +g: C.Gap) -> Yes(Q.safe(ts, R, x, C.void_tile(op, g))):
  match op:
    case P.Outlet{+a, +b, +s}:
      safe2(ts, R, x, C.void_tile(P.Outlet{a, b, s}, g), (%Equal.sym(B.Block, B.block_of(C.void_tile(P.Outlet{a, b, s}, g)), B.Void{}, kind_is(C.spot_out(a, b, s, g), B.Void{}, s, None{})) : Yes(Q.silent(_))
        {==}))
'''
def fill(z):
    return z.replace("G_",G).replace("g_",g).replace("KI_",KI).replace("ki_",ki).replace("TS_",TS)
out+=fill(q0+q1)
open("model/LeakPlace.bend","w").write(out)
q2='''
# ---- The belt outside the outlet ----

def cell_same(l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +one: {B.size(b) == 1n : Nat}, +m: Game.Link, +h: Yes(C.over_link(B.outside(b, l, r, to), m))) -> {l == m : Game.Link}:
  one_cell(l, m, b, r, to, one, h)

def not_void(+b: B.Block, +nb: No(C.is_void(b)), +l: Game.Link, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +op: P.Outlet, +g: C.Gap, +e: {B.outside(b, l, r, to) == C.void_tile(op, g) : B.Tile}) -> Empty:
  void_no(b, nb, l, r, to, op, g, e)

# A tile at the place of the sink is the sink.
def at_sink(G_, OO_, +j: Nat, +b: B.Block, +nb: No(C.is_void(b)), +one: {B.size(b) == 1n : Nat}, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +l: Game.Link, +el: {l == C.spot_out(X, Y, S, C.G2{}) : Game.Link}, +eq: C.At(TS_, j, B.outside(b, l, r, to))) -> Empty:
  +c = {(%el : Yes(C.over_link(B.outside(b, l, r, to), _))
    C.self_over(l, b, r, to, one)) : Yes(C.over_link(B.outside(b, l, r, to), C.spot_out(X, Y, S, C.G2{})))}
  not_void(b, nb, l, r, to, P.Outlet{X, Y, S}, C.G2{}, one_tile(g_, j, v, B.outside(b, l, r, to), VT_, C.spot_out(X, Y, S, C.G2{}), eq, ev, c, C.self_over(C.spot_out(X, Y, S, C.G2{}), B.Void{}, S, None{}, {==})))

# The belt's cell is one step out from the port, so the port is one step back.
def back_in(+T: +List<B.Tile>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +l: Game.Link, +e: {C.spot_out(X, Y, S, C.G1{}) == l : Game.Link}) -> Yes(C.in_box(B.bounds(T), C.step_link(l, B.back(S)))):
  %e : Yes(C.in_box(B.bounds(T), C.step_link(_, B.back(S))))
  %Equal.sym(Game.Link, C.step_link(C.spot_out(X, Y, S, C.G1{}), B.back(S)), C.port_cell(X, Y), C.near_cell(S, X, Y)) : Yes(C.in_box(B.bounds(T), _))
  C.boxed(T, k, tk, C.port_cell(X, Y), ek, ck)

# One line: where the belt has the first cell of another port, the second cells agree too.
def one_line(+T: +List<B.Tile>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +e: {OC_ == C.spot_out(x, y, s, C.G1{}) : Game.Link}) -> {C.spot_out(x, y, s, C.G2{}) == C.spot_out(X, Y, S, C.G2{}) : Game.Link}:
  +rs = {Sl.same_rot_e(S, s, M.left(P.same_rot(S, s), True{}, C.rim(B.bounds(T), s, C.G1{}, S, x, y, lk, back_in(T, k, tk, ek, X, Y, S, ck, C.spot_out(x, y, s, C.G1{}), e)))) : {S == s : Game.Rot}}
  %C.next_cell(s, x, y) : {_ == C.spot_out(X, Y, S, C.G2{}) : Game.Link}
  %C.next_cell(S, X, Y) : {C.step_link(C.spot_out(x, y, s, C.G1{}), s) == _ : Game.Link}
  %e : {C.step_link(_, s) == C.step_link(OC_, S) : Game.Link}
  %rs : {C.step_link(OC_, _) == C.step_link(OC_, S) : Game.Link}
  {==}

def past_end(+n: Nat, +o: Nat, +a: Nat, +e: {a == o : Nat}, +no: Yes(Nat.is_le(n, o)), +lt: Yes(Nat.is_lt(a, n))) -> Empty:
  M.clash((%A.lt_irrefl(o) : Yes(_)
    A.lt_le_trans(o, n, o, (%e : Yes(Nat.is_lt(_, n))
      lt), no)))

def port_past(G_, OO_, +x: Nat, +y: Nat, -s: Game.Rot, +c: Yes(C.over_link(OT_, C.port_cell(x, y))), h: C.Port(B.shift(T), B.bounds(T), x, y, s)) -> Empty:
  (+a, h1) = h
  (+t, h2) = h1
  (+e, h3) = h2
  (+c2, h4) = h3
  past_end(B.tlen(B.shift(T)), o, a, C.one_block(TS_, a, o, t, OT_, C.port_cell(x, y), C.in_site(T, I, Os, a, t, e), eo, c2, c, C.world_apart(T, I, Os, w)), no, C.at_short(B.shift(T), a, t, e))

# A belt from outside that faces the belt o.
def in_past_o(g: C.Gap, G_, OO_, +j: Nat, +b: B.Block, +kb: Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), pt: C.Port(B.shift(T), B.bounds(T), x, y, s), +eq: C.At(TS_, j, INB), +c: Yes(C.over_link(OT_, C.step_link(C.spot_out(x, y, s, g), B.back(s))))) -> Empty:
  match g:
    case C.G1{}:
      port_past(g_, oo_, x, y, s, (%C.near_cell(s, x, y) : Yes(C.over_link(OT_, _))
        c), pt)
    case C.G2{}:
      at_sink(g_, oo_, j, b, belt_void(b, kb), C.belt_one(b, kb), B.back(s), None{}, C.spot_out(x, y, s, C.G2{}), one_line(T, k, tk, ek, X, Y, S, ck, x, y, s, lk, one_cell(OC_, C.spot_out(x, y, s, C.G1{}), B.Conveyor{}, S, None{}, {==}, (%C.mid_cell(s, x, y) : Yes(C.over_link(OT_, _))
        c))), eq)
    case C.G3{}:
      M.clash(M.right(P.same_rot(S, s), False{}, C.rim(B.bounds(T), s, C.G2{}, S, x, y, lk, back_in(T, k, tk, ek, X, Y, S, ck, C.spot_out(x, y, s, C.G2{}), one_cell(OC_, C.spot_out(x, y, s, C.G2{}), B.Conveyor{}, S, None{}, {==}, (%C.far_cell(s, x, y) : Yes(C.over_link(OT_, _))
        c))))))

def belt_o(G_, +R: +List<B.Part>, OO_, +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q), +b: B.Block, +kb: Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, pt: C.Port(B.shift(T), B.bounds(T), x, y, s), +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +e: {INB == q : B.Tile}) -> Yes(Q.safe(TS_, R, o, q)):
  +u = {INB : B.Tile}
  +eu = {(%Equal.sym(B.Tile, u, q, e) : C.At(TS_, j, _)
    eq) : C.At(TS_, j, u)}
  %e : Yes(Q.safe(TS_, R, o, _))
  safe4(TS_, R, o, u, belt_kind(C.spot_out(x, y, s, g), b, B.back(s), None{}, kb), N.front_away(TS_, u, o, OT_, eo, out_tile_is(C.spot_out(x, y, s, g), b, B.back(s), None{}, OT_,
    Pl.refute(H.on_side(B.touching(u, OT_), B.back(s)), +h => in_past_o(g, g_, oo_, j, b, kb, x, y, s, lk, pt, eu, C.fronts(s, g, x, y, B.back(s), OT_, b, B.back(s), None{}, C.belt_one(b, kb), h))))))

def ot_span(+X: Nat, +Y: Nat, +S: Game.Rot) -> No(C.is_span(B.block_of(OT_))):
  %Equal.sym(B.Block, B.block_of(OT_), B.Conveyor{}, kind_is(OC_, B.Conveyor{}, S, None{})) : No(C.is_span(_))
  {==}

def back_same(S: Game.Rot, s: Game.Rot, +h: Yes(P.same_rot(B.back(S), B.back(s)))) -> {S == s : Game.Rot}:
  match S s:
BACKS
# A bridge outside that touches the belt o has its cell in the sink's place.
def span_past(G_, OO_, +j: Nat, +b: B.Block, +kb: Yes(C.is_span(b)), +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +eq: C.At(TS_, j, C.far_tile(b, x, y, s)), +d: Game.Rot, +e: {B.touching(C.far_tile(b, x, y, s), OT_) == Some{d} : Maybe<&2, Game.Rot>}) -> Empty:
  +c = {one_cell(OC_, C.step_link(C.spot_out(x, y, s, C.G2{}), d), B.Conveyor{}, S, None{}, {==}, C.fronts(s, C.G2{}, x, y, d, OT_, b, B.back(s), Some{C.port_cell(x, y)}, C.span_one(b, kb), on_some(B.touching(C.far_tile(b, x, y, s), OT_), d, e))) : {OC_ == C.step_link(C.spot_out(x, y, s, C.G2{}), d) : Game.Link}}
  +r2 = {rim2(B.bounds(T), s, d, B.back(S), x, y, lk, back_in(T, k, tk, ek, X, Y, S, ck, C.step_link(C.spot_out(x, y, s, C.G2{}), d), c)) : Yes(P.same_rot(d, B.back(s)) && P.same_rot(B.back(S), B.back(s)))}
  +dr = {Sl.same_rot_e(d, B.back(s), M.left(P.same_rot(d, B.back(s)), P.same_rot(B.back(S), B.back(s)), r2)) : {d == B.back(s) : Game.Rot}}
  at_sink(g_, oo_, j, b, span_void(b, kb), C.span_one(b, kb), B.back(s), Some{C.port_cell(x, y)}, C.spot_out(x, y, s, C.G2{}), one_line(T, k, tk, ek, X, Y, S, ck, x, y, s, lk, (%C.mid_cell(s, x, y) : {OC_ == _ : Game.Link}
    %dr : {OC_ == C.step_link(C.spot_out(x, y, s, C.G2{}), _) : Game.Link}
    c)), eq)

def span_o(G_, +R: +List<B.Part>, OO_, +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q), +b: B.Block, +kb: Yes(C.is_span(b)), +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +e: {C.far_tile(b, x, y, s) == q : B.Tile}) -> Yes(Q.safe(TS_, R, o, q)):
  +eu = {(%Equal.sym(B.Tile, C.far_tile(b, x, y, s), q, e) : C.At(TS_, j, _)
    eq) : C.At(TS_, j, C.far_tile(b, x, y, s))}
  %e : Yes(Q.safe(TS_, R, o, _))
  far(TS_, R, o, OT_, eo, ot_span(X, Y, S), C.far_tile(b, x, y, s), off_none(B.touching(C.far_tile(b, x, y, s), OT_), d => +e => span_past(g_, oo_, j, b, kb, x, y, s, lk, eu, d, e)))

def drain_o(G_, +R: +List<B.Part>, OO_, +q: B.Tile, op: P.Outlet, +n: Nat, +en: C.At(TS_, n, C.void_tile(op, C.G2{})), +e: {C.out_tile(op) == q : B.Tile}) -> Yes(Q.safe(TS_, R, o, q)):
  match op:
    case P.Outlet{+x, +y, +s}:
      %e : Yes(Q.safe(TS_, R, o, _))
      safe4(TS_, R, o, C.out_tile(P.Outlet{x, y, s}), out_belt(x, y, s), N.front_away(TS_, C.out_tile(P.Outlet{x, y, s}), o, OT_, eo, out_side_of(x, y, s, OT_, Pl.refute(H.on_side(B.touching(C.out_tile(P.Outlet{x, y, s}), OT_), s), +h =>
        not_void(B.Conveyor{}, {==}, OC_, S, None{}, P.Outlet{x, y, s}, C.G2{}, one_tile(g_, o, n, OT_, C.void_tile(P.Outlet{x, y, s}, C.G2{}), C.spot_out(x, y, s, C.G2{}), eo, en, (%C.next_cell(s, x, y) : Yes(C.over_link(OT_, _))
          C.fronts(s, C.G1{}, x, y, s, OT_, B.Conveyor{}, s, None{}, {==}, h)), C.self_over(C.spot_out(x, y, s, C.G2{}), B.Void{}, s, None{}, {==})))))))

def drain_vo(G_, +R: +List<B.Part>, OO_, +q: B.Tile, +op: P.Outlet, +e: {C.out_tile(op) == q : B.Tile}, h: &n:Nat -> C.At(TS_, n, C.void_tile(op, C.G2{}))) -> Yes(Q.safe(TS_, R, o, q)):
  (+n, e0) = h
  +en = {e0 : C.At(TS_, n, C.void_tile(op, C.G2{}))}
  drain_o(g_, R, oo_, q, op, n, en, e)

def own_o2(m: Maybe<&2, Game.Rot>, G_, +R: +List<B.Part>, OO_, +j: Nat, +q: B.Tile, +eq: C.At(B.shift(T), j, q), +em: {B.touching(q, OT_) == m : Maybe<&2, Game.Rot>}) -> Yes(Q.safe(TS_, R, o, q)):
  match m:
    case None{}:
      far(TS_, R, o, OT_, eo, ot_span(X, Y, S), q, em)
    case Some{+d}:
      safe2(TS_, R, o, q, unl_silent(B.block_of(q), (%one_tile(g_, k, j, tk, q, C.port_cell(X, Y), C.in_site(T, I, Os, k, tk, ek), C.in_site(T, I, Os, j, q, eq), ck, edge_port(q, X, Y, S, d, C.edge(T, j, q, eq, X, Y, S, C.G1{}, d, B.Conveyor{}, S, {==}, lo, on_some(B.touching(q, OT_), d, em)))) : Yes(W.is_unl(B.block_of(_)))
        uk)))

def feed_o(G_, +R: +List<B.Part>, OO_, +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q), h: C.BeltIn(I, q) | (C.SpanIn(I, q) | C.BeltOut(Os, TS_, q))) -> Yes(Q.safe(TS_, R, o, q)):
  match h:
    case Inl{z}:
      (+n, h1) = z
      (+p, h2) = h1
      (+e, h3) = h2
      (+b, h4) = h3
      (+kb, +ez) = h4
      belt_o(g_, R, oo_, j, q, eq, b, kb, C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}, in_look(T, I, Os, w, n, p, e), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), ez)
    case Inr{Inl{z}}:
      (+n, h1) = z
      (+p, h2) = h1
      (+e, h3) = h2
      (+b, h4) = h3
      (+kb, +ez) = h4
      span_o(g_, R, oo_, j, q, eq, b, kb, C.in_x(p), C.in_y(p), C.in_side(p), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), ez)
    case Inr{Inr{z}}:
      (n, h1) = z
      (+op, h2) = h1
      (e, h3) = h2
      (+ez, h4) = h3
      drain_vo(g_, R, oo_, q, op, ez, h4)

def supply_o(G_, +R: +List<B.Part>, OO_, +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q), h: C.Supply(I, B.shift(T), TS_, C.low(T, I, Os), q)) -> Yes(Q.safe(TS_, R, o, q)):
  (+n, h1) = h
  (+p, h2) = h1
  (+e, h3) = h2
  (+ez, ah) = h3
  belt_o(g_, R, oo_, j, q, eq, B.Conveyor{}, {==}, C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(C.entry_in(B.shift(T), p)), in_look(T, I, Os, w, n, p, e), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), ez)

def safe_o2(G_, +R: +List<B.Part>, OO_, +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q), r: C.Role(T, I, Os, j, q)) -> Yes(Q.safe(TS_, R, o, q)):
  match r:
    case Inl{z}:
      (+a, l0) = z
      own_o2(B.touching(q, OT_), g_, R, oo_, j, q, a, {==})
    case Inr{Inl{z}}:
      (a, h) = z
      feed_o(g_, R, oo_, j, q, eq, h)
    case Inr{Inr{Inl{z}}}:
      (a, h) = z
      supply_o(g_, R, oo_, j, q, eq, h)
    case Inr{Inr{Inr{h}}}:
      void_safe(T, I, Os, R, o, q, h)

# Nothing but k hands anything to the belt outside its outlet.
def safe_o(G_, +R: +List<B.Part>, OO_, +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q)) -> Yes(Q.safe(TS_, R, o, q)):
  safe_o2(g_, R, oo_, j, q, eq, C.role(T, I, Os, w, j, q, eq))
'''
pre='''
def void_no(b: B.Block, +nb: No(C.is_void(b)), +l: Game.Link, +r: Game.Rot, +to: Maybe<&2, Game.Link>, op: P.Outlet, +g: C.Gap, +e: {B.outside(b, l, r, to) == C.void_tile(op, g) : B.Tile}) -> Empty:
  match op:
    case P.Outlet{+x, +y, +s}:
      +a = {Equal.cong(B.Tile, B.Block, t => B.block_of(t), B.outside(b, l, r, to), C.void_tile(P.Outlet{x, y, s}, g), e) : {B.block_of(B.outside(b, l, r, to)) == B.block_of(C.void_tile(P.Outlet{x, y, s}, g)) : B.Block}}
      +c = {(%kind_is(l, b, r, to) : {_ == B.block_of(C.void_tile(P.Outlet{x, y, s}, g)) : B.Block}
        a) : {b == B.block_of(C.void_tile(P.Outlet{x, y, s}, g)) : B.Block}}
      +f = {(%kind_is(C.spot_out(x, y, s, g), B.Void{}, s, None{}) : {b == _ : B.Block}
        c) : {b == B.Void{} : B.Block}}
      A.true_false((%f : No(C.is_void(_))
        nb))

def belt_void(b: B.Block, +g: Yes(B.is_belt(b))) -> No(C.is_void(b)):
  match b:
BV
def span_void(b: B.Block, +g: Yes(C.is_span(b))) -> No(C.is_void(b)):
  match b:
BV
def edge_port(+p: B.Tile, +x: Nat, +y: Nat, -s: Game.Rot, -d: Game.Rot, h: C.Edge(p, x, y, s, C.G1{}, d)) -> Yes(C.over_link(p, C.port_cell(x, y))):
  (a, b) = h
  b
'''.replace("BV",cases(lambda b:"{==}" if b!="Void" else "Empty.absurd(No(C.is_void(B.Void{})), M.clash(g))"))
R="East North West South".split()
bk="".join(f"    case Game.{a}{{}} Game.{c}{{}}:\n      "+("{==}" if a==c else f"Empty.absurd({{Game.{a}{{}} == Game.{c}{{}} : Game.Rot}}, M.clash(h))")+"\n" for a in R for c in R)
import re
q2=re.sub(r"def back_same.*?BACKS\n","",q2,flags=re.S)
q2=re.sub(r"def not_void.*?\n\n","",q2,flags=re.S).replace("not_void(","void_no(")
q2=re.sub(r"def cell_same.*?\n\n","",q2,flags=re.S)
def fill2(z):
    return fill(z.replace("OO_",OO).replace("oo_",oo).replace("OT_",OT).replace("VT_",VT).replace("OC_",OC).replace("INB",inbelt("b")))
out+=fill2(pre+q2)
open("model/LeakPlace.bend","w").write(out)
