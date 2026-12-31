import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenAutoCert.bend as C
import ./GenAutoOk.bend as Ok
import ./GenAutoSpot.bend as Sp
import ./GenBlocks.bend as G
import ./GenLuck.bend as Lu
import ./GenPhaseEnd.bend as En
import ./Machine.bend as M

# What the check (GenAutoOk.fit_at) says of a phase conveyor and its end, for any recipe: they have the shape that
# GenAutoSpot.Fit wants, and at the start every pair is in step (GenAutoSpot.Ties).

# ---- The shapes ----

def bool_same(a: Bool, b: Bool, h: M.Yes(Bool.not(Bool.xor(a, b)))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(h))

def sides_same(a: B.Sides, b: B.Sides, +h: M.Yes(Ok.same_sides(a, b))) -> {a == b : B.Sides}:
  match a b:
    case B.Sides{+e, +n, +w, +s} B.Sides{+e2, +n2, +w2, +s2}:
      +p = {M.left(Bool.not(Bool.xor(e, e2)) && Bool.not(Bool.xor(n, n2)), Bool.not(Bool.xor(w, w2)) && Bool.not(Bool.xor(s, s2)), h) : M.Yes(Bool.not(Bool.xor(e, e2)) && Bool.not(Bool.xor(n, n2)))}
      +q = {M.right(Bool.not(Bool.xor(e, e2)) && Bool.not(Bool.xor(n, n2)), Bool.not(Bool.xor(w, w2)) && Bool.not(Bool.xor(s, s2)), h) : M.Yes(Bool.not(Bool.xor(w, w2)) && Bool.not(Bool.xor(s, s2)))}
      %bool_same(e, e2, M.left(Bool.not(Bool.xor(e, e2)), Bool.not(Bool.xor(n, n2)), p)) : {B.Sides{e, n, w, s} == B.Sides{_, n2, w2, s2} : B.Sides}
      %bool_same(n, n2, M.right(Bool.not(Bool.xor(e, e2)), Bool.not(Bool.xor(n, n2)), p)) : {B.Sides{e, n, w, s} == B.Sides{e, _, w2, s2} : B.Sides}
      %bool_same(w, w2, M.left(Bool.not(Bool.xor(w, w2)), Bool.not(Bool.xor(s, s2)), q)) : {B.Sides{e, n, w, s} == B.Sides{e, n, _, s2} : B.Sides}
      %bool_same(s, s2, M.right(Bool.not(Bool.xor(w, w2)), Bool.not(Bool.xor(s, s2)), q)) : {B.Sides{e, n, w, s} == B.Sides{e, n, w, _} : B.Sides}
      {==}

law link_shape:
  for p: G.Part
  for +far: Nat
  for +h: M.Yes(Ok.is_link(p, far))
  {p == Sp.span_part(far, p) : G.Part}

def link_shape(p, far, h):
  match p:
    case G.Span{True{}, True{}, Some{B.Way{+to, +dir}}, +open, +near}:
      %A.eq_of_is_eq(to, far, h) : {G.Span{True{}, True{}, Some{B.Way{to, dir}}, open, near} == G.Span{True{}, True{}, Some{B.Way{_, dir}}, open, near} : G.Part}
      {==}
    case G.Span{True{}, True{}, None{}, +y3, +y4}:
      Empty.absurd({G.Span{True{}, True{}, None{}, y3, y4} == Sp.span_part(far, G.Span{True{}, True{}, None{}, y3, y4}) : G.Part}, M.clash(h))
    case G.Span{True{}, False{}, +y2, +y3, +y4}:
      Empty.absurd({G.Span{True{}, False{}, y2, y3, y4} == Sp.span_part(far, G.Span{True{}, False{}, y2, y3, y4}) : G.Part}, M.clash(h))
    case G.Span{False{}, +y1, +y2, +y3, +y4}:
      Empty.absurd({G.Span{False{}, y1, y2, y3, y4} == Sp.span_part(far, G.Span{False{}, y1, y2, y3, y4}) : G.Part}, M.clash(h))
    case G.Track{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd({G.Track{y0, y1, y2, y3, y4} == Sp.span_part(far, G.Track{y0, y1, y2, y3, y4}) : G.Part}, M.clash(h))
    case G.Oven{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd({G.Oven{y0, y1, y2, y3, y4} == Sp.span_part(far, G.Oven{y0, y1, y2, y3, y4}) : G.Part}, M.clash(h))
    case G.Hub{+y0}:
      Empty.absurd({G.Hub{y0} == Sp.span_part(far, G.Hub{y0}) : G.Part}, M.clash(h))
    case G.Cross{+y0}:
      Empty.absurd({G.Cross{y0} == Sp.span_part(far, G.Cross{y0}) : G.Part}, M.clash(h))
    case G.Gate{+y0, +y1, +y2}:
      Empty.absurd({G.Gate{y0, y1, y2} == Sp.span_part(far, G.Gate{y0, y1, y2}) : G.Part}, M.clash(h))
    case G.Lifter{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd({G.Lifter{y0, y1, y2, y3, y4} == Sp.span_part(far, G.Lifter{y0, y1, y2, y3, y4}) : G.Part}, M.clash(h))
    case G.Stack{+y0, +y1, +y2}:
      Empty.absurd({G.Stack{y0, y1, y2} == Sp.span_part(far, G.Stack{y0, y1, y2}) : G.Part}, M.clash(h))
    case G.Sink{+y0}:
      Empty.absurd({G.Sink{y0} == Sp.span_part(far, G.Sink{y0}) : G.Part}, M.clash(h))
    case G.Fixed{}:
      Empty.absurd({G.Fixed{} == Sp.span_part(far, G.Fixed{}) : G.Part}, M.clash(h))

law exit_shape:
  for p: G.Part
  for +side: Game.Rot
  for +h: M.Yes(Ok.is_exit(p, side))
  {p == Sp.exit_part(side, p) : G.Part}

def exit_shape(p, side, h):
  match p:
    case G.Span{True{}, +pw, None{}, +open, +near}:
      %sides_same(open, En.open_but(side), h) : {G.Span{True{}, pw, None{}, open, near} == G.Span{True{}, pw, None{}, _, near} : G.Part}
      {==}
    case G.Span{True{}, +y1, Some{+y2}, +y3, +y4}:
      Empty.absurd({G.Span{True{}, y1, Some{y2}, y3, y4} == Sp.exit_part(side, G.Span{True{}, y1, Some{y2}, y3, y4}) : G.Part}, M.clash(h))
    case G.Span{False{}, +y1, +y2, +y3, +y4}:
      Empty.absurd({G.Span{False{}, y1, y2, y3, y4} == Sp.exit_part(side, G.Span{False{}, y1, y2, y3, y4}) : G.Part}, M.clash(h))
    case G.Track{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd({G.Track{y0, y1, y2, y3, y4} == Sp.exit_part(side, G.Track{y0, y1, y2, y3, y4}) : G.Part}, M.clash(h))
    case G.Oven{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd({G.Oven{y0, y1, y2, y3, y4} == Sp.exit_part(side, G.Oven{y0, y1, y2, y3, y4}) : G.Part}, M.clash(h))
    case G.Hub{+y0}:
      Empty.absurd({G.Hub{y0} == Sp.exit_part(side, G.Hub{y0}) : G.Part}, M.clash(h))
    case G.Cross{+y0}:
      Empty.absurd({G.Cross{y0} == Sp.exit_part(side, G.Cross{y0}) : G.Part}, M.clash(h))
    case G.Gate{+y0, +y1, +y2}:
      Empty.absurd({G.Gate{y0, y1, y2} == Sp.exit_part(side, G.Gate{y0, y1, y2}) : G.Part}, M.clash(h))
    case G.Lifter{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd({G.Lifter{y0, y1, y2, y3, y4} == Sp.exit_part(side, G.Lifter{y0, y1, y2, y3, y4}) : G.Part}, M.clash(h))
    case G.Stack{+y0, +y1, +y2}:
      Empty.absurd({G.Stack{y0, y1, y2} == Sp.exit_part(side, G.Stack{y0, y1, y2}) : G.Part}, M.clash(h))
    case G.Sink{+y0}:
      Empty.absurd({G.Sink{y0} == Sp.exit_part(side, G.Sink{y0}) : G.Part}, M.clash(h))
    case G.Fixed{}:
      Empty.absurd({G.Fixed{} == Sp.exit_part(side, G.Fixed{}) : G.Part}, M.clash(h))

# ---- In step at the start ----

# What the check asks of the other end is what Ties asks while the phase conveyor holds nothing.
def drawn_new(y: Maybe<&2, C.Spot>, +j: Nat, +fresh: Bool, +item: Nat, +odd: Bool, +had: Bool, +h: M.Yes(Ok.ends_at(y, item, j))) -> Sp.Drawn(j, fresh, item, 0n, odd, had, y):
  match y:
    case Some{C.Tail{+end, +it, +k, +r, +g, +from, +side}}:
      (A.eq_of_is_eq(it, item, M.left(Nat.is_eq(it, item), Nat.is_eq(from, j), h)), (A.eq_of_is_eq(from, j, M.right(Nat.is_eq(it, item), Nat.is_eq(from, j), h)), A.zero_le(r)))
    case None{}:
      Empty.absurd(Sp.Drawn(j, fresh, item, 0n, odd, had, None{}), M.clash(h))
    case Some{C.Make{+y0, +y1, +y2, +y3, +y4, +y5, +y6}}:
      Empty.absurd(Sp.Drawn(j, fresh, item, 0n, odd, had, Some{C.Make{y0, y1, y2, y3, y4, y5, y6}}), M.clash(h))
    case Some{C.Head{+y0, +y1, +y2, +y3, +y4}}:
      Empty.absurd(Sp.Drawn(j, fresh, item, 0n, odd, had, Some{C.Head{y0, y1, y2, y3, y4}}), M.clash(h))
    case Some{C.Drain{+y0, +y1, +y2, +y3, +y4}}:
      Empty.absurd(Sp.Drawn(j, fresh, item, 0n, odd, had, Some{C.Drain{y0, y1, y2, y3, y4}}), M.clash(h))
    case Some{C.Link{+y0, +y1, +y2, +y3, +y4, +y5}}:
      Empty.absurd(Sp.Drawn(j, fresh, item, 0n, odd, had, Some{C.Link{y0, y1, y2, y3, y4, y5}}), M.clash(h))
    case Some{C.Idle{+y0}}:
      Empty.absurd(Sp.Drawn(j, fresh, item, 0n, odd, had, Some{C.Idle{y0}}), M.clash(h))
    case Some{C.Rest{}}:
      Empty.absurd(Sp.Drawn(j, fresh, item, 0n, odd, had, Some{C.Rest{}}), M.clash(h))

def pulls_new(y: Maybe<&2, C.Spot>, +j: Nat, +item: Nat, +h: M.Yes(Ok.links_to(y, item, j))) -> Sp.Pulls(j, item, y):
  match y:
    case Some{C.Link{+fresh, +it, +n, +odd, +had, +far}}:
      (A.eq_of_is_eq(it, item, M.left(Nat.is_eq(it, item), Nat.is_eq(far, j), h)), A.eq_of_is_eq(far, j, M.right(Nat.is_eq(it, item), Nat.is_eq(far, j), h)))
    case None{}:
      Empty.absurd(Sp.Pulls(j, item, None{}), M.clash(h))
    case Some{C.Make{+y0, +y1, +y2, +y3, +y4, +y5, +y6}}:
      Empty.absurd(Sp.Pulls(j, item, Some{C.Make{y0, y1, y2, y3, y4, y5, y6}}), M.clash(h))
    case Some{C.Head{+y0, +y1, +y2, +y3, +y4}}:
      Empty.absurd(Sp.Pulls(j, item, Some{C.Head{y0, y1, y2, y3, y4}}), M.clash(h))
    case Some{C.Drain{+y0, +y1, +y2, +y3, +y4}}:
      Empty.absurd(Sp.Pulls(j, item, Some{C.Drain{y0, y1, y2, y3, y4}}), M.clash(h))
    case Some{C.Tail{+y0, +y1, +y2, +y3, +y4, +y5, +y6}}:
      Empty.absurd(Sp.Pulls(j, item, Some{C.Tail{y0, y1, y2, y3, y4, y5, y6}}), M.clash(h))
    case Some{C.Idle{+y0}}:
      Empty.absurd(Sp.Pulls(j, item, Some{C.Idle{y0}}), M.clash(h))
    case Some{C.Rest{}}:
      Empty.absurd(Sp.Pulls(j, item, Some{C.Rest{}}), M.clash(h))

# One block that passes, as a print at rest has it.
def tie_new(x: C.Spot, +mk: G.Maker, +ps: +List<G.Part>, +near: +List<Ok.Ways>, +zs: +List<C.Spot>, +outs: +List<Nat>, +k: Nat, +short: Nat, +i: Nat, +b: G.Part, +w: Ok.Ways, +n: Nat, +t: Nat,
  +h: M.Yes(Ok.fit_at(Ok.Plan{mk, ps, near, zs, outs, k, short}, i, b, w, Ok.fresh_spot(n, t, x)))) -> Sp.Tie(zs, i, Ok.fresh_spot(n, t, x)):
  match x:
    case C.Link{fresh, +item, m, odd, had, +far}:
      drawn_new(List.get(&2, C.Spot, zs, far), i, True{}, item, False{}, False{}, M.right(Ok.used(mk, item), Ok.ends_at(List.get(&2, C.Spot, zs, far), item, i), M.right(Ok.is_link(b, far), Ok.used(mk, item) && Ok.ends_at(List.get(&2, C.Spot, zs, far), item, i), h)))
    case C.Tail{fresh, +item, m, r, g, +from, +side}:
      pulls_new(List.get(&2, C.Spot, zs, from), i, item, M.right(Ok.used(mk, item), Ok.links_to(List.get(&2, C.Spot, zs, from), item, i), M.right(Ok.is_exit(b, side), Ok.used(mk, item) && Ok.links_to(List.get(&2, C.Spot, zs, from), item, i), M.left(Ok.is_exit(b, side) && (Ok.used(mk, item) && Ok.links_to(List.get(&2, C.Spot, zs, from), item, i)), Bool.not(Lu.has_dir(Ok.ways_in(w), side)) && Ok.feeds_by(zs, Ok.ways_in(w), ps, i, item), h))))
    case C.Make{y0, y1, y2, y3, y4, y5, y6}:
      Unit{}
    case C.Head{y0, y1, y2, y3, y4}:
      Unit{}
    case C.Drain{y0, y1, y2, y3, y4}:
      Unit{}
    case C.Idle{y0}:
      Unit{}
    case C.Rest{}:
      Unit{}

def all_none(ns: +List<Ok.Ways>, +x: C.Spot, +xr: +List<C.Spot>, +mk: G.Maker, +ps: +List<G.Part>, +near: +List<Ok.Ways>, +zs: +List<C.Spot>, +outs: +List<Nat>, +k: Nat, +short: Nat, +i: Nat, +n: Nat, +t: Nat,
  h: M.Yes(Ok.fit_all(Ok.Plan{mk, ps, near, zs, outs, k, short}, Nil{}, ns, Ok.starts(x <> xr, n, t), i))) -> Empty:
  match ns:
    case Nil{}:
      M.clash(h)
    case Con{w, r}:
      M.clash(h)

# Every phase conveyor of a print that passes is in step with its end when the print starts. zs: all spots.
law ties_new:
  for bs: +List<G.Part>
  for ns: +List<Ok.Ways>
  for xs: +List<C.Spot>
  for +mk: G.Maker
  for +ps: +List<G.Part>
  for +near: +List<Ok.Ways>
  for +zs: +List<C.Spot>
  for +outs: +List<Nat>
  for +k: Nat
  for +short: Nat
  for +i: Nat
  for +n: Nat
  for +t: Nat
  for +h: M.Yes(Ok.fit_all(Ok.Plan{mk, ps, near, zs, outs, k, short}, bs, ns, Ok.starts(xs, n, t), i))
  Sp.Ties(Ok.starts(xs, n, t), zs, i)

def ties_new(bs, ns, xs, mk, ps, near, zs, outs, k, short, i, n, t, h):
  match bs ns xs:
    case bs ns Nil{}:
      Unit{}
    case Con{+b, +br} Con{+w, +nr} Con{+x, +xr}:
      (tie_new(x, mk, ps, near, zs, outs, k, short, i, b, w, n, t, M.left(Ok.fit_at(Ok.Plan{mk, ps, near, zs, outs, k, short}, i, b, w, Ok.fresh_spot(n, t, x)), Ok.fit_all(Ok.Plan{mk, ps, near, zs, outs, k, short}, br, nr, Ok.starts(xr, n, t), 1n+i), h)),
        ties_new(br, nr, xr, mk, ps, near, zs, outs, k, short, 1n+i, n, t, M.right(Ok.fit_at(Ok.Plan{mk, ps, near, zs, outs, k, short}, i, b, w, Ok.fresh_spot(n, t, x)), Ok.fit_all(Ok.Plan{mk, ps, near, zs, outs, k, short}, br, nr, Ok.starts(xr, n, t), 1n+i), h)))
    case Nil{} +ns Con{+x, +xr}:
      Empty.absurd(Sp.Ties(Ok.starts(x <> xr, n, t), zs, i), all_none(ns, x, xr, mk, ps, near, zs, outs, k, short, i, n, t, h))
    case Con{+b, +br} Nil{} Con{+x, +xr}:
      Empty.absurd(Sp.Ties(Ok.starts(x <> xr, n, t), zs, i), M.clash(h))
