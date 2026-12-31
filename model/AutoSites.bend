import Base
import ./AutoCount.bend as Co
import ./AutoDoor.bend as D
import ./AutoDress.bend as Ds
import ./AutoPlan.bend as Pl
import ./AutoScene.bend as Sc
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStow.bend as Sw
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./PhaseEnd.bend as En

# What is checked of the bare print holds of the run's blocks, for every
# neighbour order and both timings.

# What is checked of the block i: b is its bare part, w its neighbours, x what
# it is there for.
def fit_at(+p: Pl.Plan, +i: Nat, +b: B.Part, +w: Pl.Ways, x: Sp.Spot) -> Bool:
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      Pl.is_run(b) && (Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)) && (B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))))))
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      Pl.is_belt(b, quick) && (Co.solid(item) && ((Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)) && (Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item))))))
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      Pl.is_belt(b, quick) && (Pl.is_con(D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{})) && (Pl.every(Pl.Sells{}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{}))))
    case Sp.Idle{+fresh}:
      True{}
    case Sp.Link{+fresh, +item, +n, +odd, +had, +far}:
      Pl.is_link_to(b, far) && Co.solid(item)
    case Sp.Tail{+fresh, +item, +n, +k, +g, +from}:
      Pl.is_exit(b) && (Co.solid(item) && (Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) &&
        (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))))))
    case Sp.Rest{}:
      True{}

def fits(+p: Pl.Plan, bs: +List<B.Part>, ns: +List<Pl.Ways>, ks: +List<Sp.Spot>, +i: Nat) -> Bool:
  match bs ns ks:
    case Con{+b, +br} Con{+w, +nr} Con{+k, +kr}:
      fit_at(p, i, b, w, k) && fits(p, br, nr, kr, 1n+i)
    case Nil{} Nil{} Nil{}:
      True{}
    case _ _ _:
      False{}

def drain_sort(x: Maybe<&2, Sp.Spot>, +h: M.Yes(Pl.is_drain(x))) -> M.Yes(Sw.sort_of(x, Pl.quick_at(x), Pl.side_at(x))):
  match x:
    case None{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Some{Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Some{Sp.Head{+fresh, +item, +quick, +due, +hh}}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Some{Sp.Drain{+fresh, True{}, True{}, +due, +s}}:
      {==}
    case Some{Sp.Drain{+fresh, True{}, False{}, +due, +s}}:
      {==}
    case Some{Sp.Drain{+fresh, False{}, True{}, +due, +s}}:
      {==}
    case Some{Sp.Drain{+fresh, False{}, False{}, +due, +s}}:
      {==}
    case Some{Sp.Idle{+fresh}}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Some{Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Some{Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Some{Sp.Rest{}}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

def front_go(q: B.Part) -> {Sp.front_of(D.bare(q)) == Sp.front_of(q) : Maybe<&2, Nat>}:
  match q:
    case B.Track{+y0, +y1, +y2, +y3, +y4}:
      {==}
    case B.Oven{+y0, +y1, +y2, +y3}:
      {==}
    case B.Hub{+y0}:
      {==}
    case B.Cross{+y0}:
      {==}
    case B.Span{+y0, +y1, +y2, +y3, +y4}:
      {==}
    case B.Gate{+y0, +y1, +y2}:
      {==}
    case B.Lifter{+y0, +y1, +y2}:
      {==}
    case B.Stack{+y0, +y1, +y2}:
      {==}
    case B.Sink{}:
      {==}
    case B.Fixed{}:
      {==}

def rot_go(q: B.Part) -> {Sp.rot_of(D.bare(q)) == Sp.rot_of(q) : Game.Rot}:
  match q:
    case B.Track{+y0, +y1, +y2, +y3, +y4}:
      {==}
    case B.Oven{+y0, +y1, +y2, +y3}:
      {==}
    case B.Hub{+y0}:
      {==}
    case B.Cross{+y0}:
      {==}
    case B.Span{+y0, +y1, +y2, +y3, +y4}:
      {==}
    case B.Gate{+y0, +y1, +y2}:
      {==}
    case B.Lifter{+y0, +y1, +y2}:
      {==}
    case B.Stack{+y0, +y1, +y2}:
      {==}
    case B.Sink{}:
      {==}
    case B.Fixed{}:
      {==}

def front_bare(+q: B.Part, +b: B.Part, +e: {D.bare(q) == b : B.Part}) -> {Sp.front_of(b) == Sp.front_of(q) : Maybe<&2, Nat>}:
  %e : {Sp.front_of(_) == Sp.front_of(q) : Maybe<&2, Nat>}
  front_go(q)

def rot_bare(+q: B.Part, +b: B.Part, +e: {D.bare(q) == b : B.Part}) -> {Sp.rot_of(b) == Sp.rot_of(q) : Game.Rot}:
  %e : {Sp.rot_of(_) == Sp.rot_of(q) : Game.Rot}
  rot_go(q)

def near_dress(b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +h: M.Yes(Pl.is_run(b))) -> {Sp.near_of(Ds.dress(b, t, zs)) == zs : +List<B.Way>}:
  match b t:
    case B.Track{+y0, +y1, +y2, +y3, +y4} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Track{y0, y1, y2, y3, y4}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Track{+y0, +y1, +y2, +y3, +y4} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Track{y0, y1, y2, y3, y4}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Oven{+y0, +y1, +y2, +y3} M.Float{}:
      {==}
    case B.Oven{+y0, +y1, +y2, +y3} M.Nominal{}:
      {==}
    case B.Hub{+y0} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Hub{y0}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Hub{+y0} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Hub{y0}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Cross{+y0} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Cross{y0}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Cross{+y0} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Cross{y0}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Span{+y0, +y1, +y2, +y3, +y4} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Span{y0, y1, y2, y3, y4}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Span{+y0, +y1, +y2, +y3, +y4} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Span{y0, y1, y2, y3, y4}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Gate{+y0, +y1, +y2} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Gate{y0, y1, y2}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Gate{+y0, +y1, +y2} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Gate{y0, y1, y2}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Lifter{+y0, +y1, +y2} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Lifter{y0, y1, y2}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Lifter{+y0, +y1, +y2} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Lifter{y0, y1, y2}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Stack{+y0, +y1, +y2} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Stack{y0, y1, y2}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Stack{+y0, +y1, +y2} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Stack{y0, y1, y2}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Sink{} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Sink{}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Sink{} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Sink{}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Fixed{} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Fixed{}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Fixed{} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Fixed{}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))

def near_exit(b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +h: M.Yes(Pl.is_exit(b))) -> {Sp.near_of(Ds.dress(b, t, zs)) == zs : +List<B.Way>}:
  match b t:
    case B.Track{+y0, +y1, +y2, +y3, +y4} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Track{y0, y1, y2, y3, y4}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Track{+y0, +y1, +y2, +y3, +y4} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Track{y0, y1, y2, y3, y4}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Oven{+y0, +y1, +y2, +y3} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Oven{y0, y1, y2, y3}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Oven{+y0, +y1, +y2, +y3} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Oven{y0, y1, y2, y3}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Hub{+y0} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Hub{y0}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Hub{+y0} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Hub{y0}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Cross{+y0} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Cross{y0}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Cross{+y0} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Cross{y0}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Span{+y0, +y1, +y2, +y3, +y4} M.Float{}:
      {==}
    case B.Span{+y0, +y1, +y2, +y3, +y4} M.Nominal{}:
      {==}
    case B.Gate{+y0, +y1, +y2} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Gate{y0, y1, y2}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Gate{+y0, +y1, +y2} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Gate{y0, y1, y2}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Lifter{+y0, +y1, +y2} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Lifter{y0, y1, y2}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Lifter{+y0, +y1, +y2} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Lifter{y0, y1, y2}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Stack{+y0, +y1, +y2} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Stack{y0, y1, y2}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Stack{+y0, +y1, +y2} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Stack{y0, y1, y2}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Sink{} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Sink{}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Sink{} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Sink{}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Fixed{} M.Float{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Fixed{}, M.Float{}, zs)) == zs : +List<B.Way>}, M.clash(h))
    case B.Fixed{} M.Nominal{}:
      Empty.absurd({Sp.near_of(Ds.dress(B.Fixed{}, M.Nominal{}, zs)) == zs : +List<B.Way>}, M.clash(h))

def head_line(l: Bool, +a: Bool, h: M.Yes(Bool.not(l) && a)) -> M.Both(M.No(l), M.Yes(a)):
  match l:
    case True{}:
      Empty.absurd(M.Both(M.No(True{}), M.Yes(a)), M.clash(h))
    case False{}:
      ({==}, h)

def tail_site(+p: Pl.Plan, +parts: +List<B.Part>, +r: Sp.Rule, +olds: +List<B.Cell>, +ts: M.Timing, +i: Nat, +item: M.Item, +q: B.Part, +b: B.Part, +w: Pl.Ways, +cs: +List<Nat>, +hq: {q == Ds.dress(b, ts, B.permute(cs, Ds.ways_in(w))) : B.Part}, +eb: {D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>},
  +a: M.Yes(Pl.is_exit(b)), +b1: M.Both(M.Yes(Co.solid(item)), M.Yes(Pl.link_ok(Pl.p_k(p), item))), +l: M.Yes(Pl.by_link(p, item)), +so: M.Yes(Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{}))),
  +f: M.Yes(Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i)), +g: M.Yes(Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))) -> Sc.SiteTail(S.Hall{p, parts, olds, r}, i, Sp.near_of(q), item):
  %Equal.sym(B.Part, q, Ds.dress(b, ts, B.permute(cs, Ds.ways_in(w))), hq) : Sc.SiteTail(S.Hall{p, parts, olds, r}, i, Sp.near_of(_), item)
  %Equal.sym(+List<B.Way>, Sp.near_of(Ds.dress(b, ts, B.permute(cs, Ds.ways_in(w)))), B.permute(cs, Ds.ways_in(w)), near_exit(b, ts, B.permute(cs, Ds.ways_in(w)), a)) : Sc.SiteTail(S.Hall{p, parts, olds, r}, i, _, item)
  (b1, ((l, En.perm_dir(cs, Ds.ways_in(w), Game.South{}, so)), (Ds.all_perm(cs, Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, parts, i, Ds.all_to(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, parts, Pl.p_bare(p), eb, i, f)),
    Ds.by_perm(Pl.p_kinds(p), 0n, cs, Ds.ways_in(w), parts, i, item, Ds.by_to(Pl.p_kinds(p), 0n, Ds.ways_in(w), parts, Pl.p_bare(p), eb, i, item, g)))))

def every_end(+u: Pl.Test, +p: Pl.Plan, +parts: +List<B.Part>, +i: Nat, +q: B.Part, +b: B.Part, +item: M.Item, +hb: {D.bare(q) == b : B.Part}, +eb: {D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}, +h: M.Yes(Pl.every(u, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)))) -> M.Yes(Pl.every(u, D.ends(parts, Sp.front_of(q), Sp.rot_of(q), Pl.on_belt(i), item))):
  %front_bare(q, b, hb) : M.Yes(Pl.every(u, D.ends(parts, _, Sp.rot_of(q), Pl.on_belt(i), item)))
  %rot_bare(q, b, hb) : M.Yes(Pl.every(u, D.ends(parts, Sp.front_of(b), _, Pl.on_belt(i), item)))
  Ds.every_to(u, parts, Pl.p_bare(p), eb, Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item, h)

def reach_end(+p: Pl.Plan, +parts: +List<B.Part>, +i: Nat, +q: B.Part, +b: B.Part, +item: M.Item, +hb: {D.bare(q) == b : B.Part}, +eb: {D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}, +h: M.Yes(Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)))) -> M.Yes(Pl.reaches(Pl.p_kinds(p), 0n, D.ends(parts, Sp.front_of(q), Sp.rot_of(q), Pl.on_belt(i), item))):
  %front_bare(q, b, hb) : M.Yes(Pl.reaches(Pl.p_kinds(p), 0n, D.ends(parts, _, Sp.rot_of(q), Pl.on_belt(i), item)))
  %rot_bare(q, b, hb) : M.Yes(Pl.reaches(Pl.p_kinds(p), 0n, D.ends(parts, Sp.front_of(b), _, Pl.on_belt(i), item)))
  Ds.reaches_to(Pl.p_kinds(p), parts, Pl.p_bare(p), eb, Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item, h)

def con_end(+p: Pl.Plan, +parts: +List<B.Part>, +i: Nat, +q: B.Part, +b: B.Part, +item: M.Item, +hb: {D.bare(q) == b : B.Part}, +eb: {D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}, +h: M.Yes(Pl.is_con(D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)))) -> M.Yes(Pl.is_con(D.ends(parts, Sp.front_of(q), Sp.rot_of(q), Pl.on_belt(i), item))):
  %front_bare(q, b, hb) : M.Yes(Pl.is_con(D.ends(parts, _, Sp.rot_of(q), Pl.on_belt(i), item)))
  %rot_bare(q, b, hb) : M.Yes(Pl.is_con(D.ends(parts, Sp.front_of(b), _, Pl.on_belt(i), item)))
  Ds.con_to(parts, Pl.p_bare(p), eb, Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item, h)

def site_new(x: Sp.Spot, +p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +i: Nat, +q: B.Part, +b: B.Part, +w: Pl.Ways, +cs: +List<Nat>, +hq: {q == Ds.dress(b, ts, B.permute(cs, Ds.ways_in(w))) : B.Part}, +hb: {D.bare(q) == b : B.Part}, +eb: {D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}, +h: M.Yes(fit_at(p, i, b, w, x))) -> Sc.Site(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, i, q, x):
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      %Equal.sym(B.Part, q, Ds.dress(b, ts, B.permute(cs, Ds.ways_in(w))), hq) : Sc.SiteMelt(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, i, Sp.near_of(_), out, gg)
      %Equal.sym(+List<B.Way>, Sp.near_of(Ds.dress(b, ts, B.permute(cs, Ds.ways_in(w)))), B.permute(cs, Ds.ways_in(w)), near_dress(b, ts, B.permute(cs, Ds.ways_in(w)), M.left(Pl.is_run(b), Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)) && (B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))))), h))) : Sc.SiteMelt(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, i, _, out, gg)
      (Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), (Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), ((drain_sort(List.get(&2, Sp.Spot, Pl.p_kinds(p), out), M.left(Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i)))), M.right(Pl.is_run(b), Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)) && (B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))))), h))), (M.left(B.has_nat(Pl.p_outs(p), out), Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))), M.right(Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i)))), M.right(Pl.is_run(b), Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)) && (B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))))), h))), M.left(Nat.is_le(1n, gg), Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i)), M.right(B.has_nat(Pl.p_outs(p), out), Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))), M.right(Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i)))), M.right(Pl.is_run(b), Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)) && (B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))))), h)))))),
        (Ds.all_perm(cs, Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, parts, i, Ds.all_to(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, parts, Pl.p_bare(p), eb, i, M.left(Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i), Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i), M.right(Nat.is_le(1n, gg), Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i)), M.right(B.has_nat(Pl.p_outs(p), out), Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))), M.right(Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i)))), M.right(Pl.is_run(b), Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)) && (B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))))), h))))))),
          Ds.some_perm(cs, Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, parts, i, (%Ds.some_way_bare(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, parts, Pl.p_bare(p), eb, i) : M.Yes(_)
            M.right(Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i), Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i), M.right(Nat.is_le(1n, gg), Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i)), M.right(B.has_nat(Pl.p_outs(p), out), Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))), M.right(Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i)))), M.right(Pl.is_run(b), Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)) && (B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))))), h)))))))))))
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      ((M.left(Co.solid(item), (Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)) && (Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)))), M.right(Pl.is_belt(b, quick), Co.solid(item) && ((Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)) && (Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item))))), h)), head_line(Pl.by_link(p, item), Pl.line_ok(Pl.p_k(p), item, quick), M.left((Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)), Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item))), M.right(Co.solid(item), (Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)) && (Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)))), M.right(Pl.is_belt(b, quick), Co.solid(item) && ((Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)) && (Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item))))), h))))), (every_end(Pl.Melts{Pl.p_kinds(p), item}, p, parts, i, q, b, item, hb, eb, M.left(Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)), Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)), M.right((Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)), Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item))), M.right(Co.solid(item), (Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)) && (Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)))), M.right(Pl.is_belt(b, quick), Co.solid(item) && ((Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)) && (Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item))))), h))))), reach_end(p, parts, i, q, b, item, hb, eb, M.right(Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)), Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)), M.right((Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)), Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item))), M.right(Co.solid(item), (Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)) && (Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)))), M.right(Pl.is_belt(b, quick), Co.solid(item) && ((Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)) && (Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item))))), h)))))))
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      (con_end(p, parts, i, q, b, M.Silicon{}, hb, eb, M.left(Pl.is_con(D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{})), Pl.every(Pl.Sells{}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{})), M.right(Pl.is_belt(b, quick), Pl.is_con(D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{})) && (Pl.every(Pl.Sells{}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{}))), h))), every_end(Pl.Sells{}, p, parts, i, q, b, M.Silicon{}, hb, eb, M.right(Pl.is_con(D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{})), Pl.every(Pl.Sells{}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{})), M.right(Pl.is_belt(b, quick), Pl.is_con(D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{})) && (Pl.every(Pl.Sells{}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{}))), h))))
    case Sp.Idle{+fresh}:
      Unit{}
    case Sp.Link{+fresh, +item, +n, +odd, +had, +far}:
      M.right(Pl.is_link_to(b, far), Co.solid(item), h)
    case Sp.Tail{+fresh, +item, +n, +k, +gg, +from}:
      tail_site(p, parts, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, olds, ts, i, item, q, b, w, cs, hq, eb,
        M.left(Pl.is_exit(b), Co.solid(item) && (Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))))), h), (M.left(Co.solid(item), Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))))), M.right(Pl.is_exit(b), Co.solid(item) && (Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))))), h)), M.left(Pl.link_ok(Pl.p_k(p), item), Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))), M.right(Co.solid(item), Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))))), M.right(Pl.is_exit(b), Co.solid(item) && (Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))))), h)))),
        M.left(Pl.by_link(p, item), Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))), M.right(Pl.link_ok(Pl.p_k(p), item), Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))), M.right(Co.solid(item), Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))))), M.right(Pl.is_exit(b), Co.solid(item) && (Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))))), h)))),
        M.left(Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})), Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)), M.right(Pl.by_link(p, item), Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))), M.right(Pl.link_ok(Pl.p_k(p), item), Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))), M.right(Co.solid(item), Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))))), M.right(Pl.is_exit(b), Co.solid(item) && (Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))))), h))))),
        M.left(Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i), Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item), M.right(Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})), Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)), M.right(Pl.by_link(p, item), Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))), M.right(Pl.link_ok(Pl.p_k(p), item), Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))), M.right(Co.solid(item), Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))))), M.right(Pl.is_exit(b), Co.solid(item) && (Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))))), h)))))),
        M.right(Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i), Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item), M.right(Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})), Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)), M.right(Pl.by_link(p, item), Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))), M.right(Pl.link_ok(Pl.p_k(p), item), Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))), M.right(Co.solid(item), Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))))), M.right(Pl.is_exit(b), Co.solid(item) && (Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) && (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && (Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)))))), h)))))))
    case Sp.Rest{}:
      Unit{}

def site_worn(+x: Sp.Spot, +p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +i: Nat, +q: B.Part, +b: B.Part, +w: Pl.Ways, +hb: {D.bare(q) == b : B.Part}, +eb: {D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}, +h: M.Yes(fit_at(p, i, b, w, x)), hc: Ds.Worn(ts, q, b, w)) -> Sc.Site(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, i, q, x):
  (+cs, +hq) = hc
  site_new(x, p, parts, ts, o, g, vq, vs, m, owed, olds, now, cap, i, q, b, w, cs, hq, hb, eb, h)

def site_hyp(+x: Sp.Spot, +p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +i: Nat, +q: B.Part, +b: B.Part, +w: Pl.Ways, +eb: {D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}, +h: M.Yes(fit_at(p, i, b, w, x)), hx: M.Both(Ds.Worn(ts, q, b, w), {D.bare(q) == b : B.Part})) -> Sc.Site(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, i, q, x):
  (hc, hb) = hx
  site_worn(x, p, parts, ts, o, g, vq, vs, m, owed, olds, now, cap, i, q, b, w, hb, eb, h, hc)

law sites_new:
  for ps: +List<B.Part>
  for bs: +List<B.Part>
  for ns: +List<Pl.Ways>
  for ks: +List<Sp.Spot>
  for +p: Pl.Plan
  for +parts: +List<B.Part>
  for +ts: M.Timing
  for +o: U32
  for +g: U32
  for +vq: Nat
  for +vs: Nat
  for +m: Nat
  for +owed: Nat
  for +olds: +List<B.Cell>
  for +now: Nat
  for +cap: Sp.Caps
  for +i: Nat
  for +eb: {D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}
  for hd: Ds.Dressed(ts, ps, bs, ns)
  for +h: M.Yes(fits(p, bs, ns, ks, i))
  Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, ps, ks, i)

def sites_new(ps, bs, ns, ks, p, parts, ts, o, g, vq, vs, m, owed, olds, now, cap, i, eb, hd, h):
  match ps bs ns ks:
    case Con{+q, +qr} Con{+b, +br} Con{+w, +wr} Con{+k, +kr}:
      (hx, hy) = hd
      (site_hyp(k, p, parts, ts, o, g, vq, vs, m, owed, olds, now, cap, i, q, b, w, eb, M.left(fit_at(p, i, b, w, k), fits(p, br, wr, kr, 1n+i), h), hx), sites_new(qr, br, wr, kr, p, parts, ts, o, g, vq, vs, m, owed, olds, now, cap, 1n+i, eb, hy, M.right(fit_at(p, i, b, w, k), fits(p, br, wr, kr, 1n+i), h)))
    case Con{+q, +qr} Con{+b, +br} Con{+w, +wr} Nil{}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, q <> qr, Nil{}, i), M.clash(h))
    case Con{+q, +qr} Con{+b, +br} Nil{} Con{+k, +kr}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, q <> qr, k <> kr, i), hd)
    case Con{+q, +qr} Con{+b, +br} Nil{} Nil{}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, q <> qr, Nil{}, i), hd)
    case Con{+q, +qr} Nil{} Con{+w, +wr} Con{+k, +kr}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, q <> qr, k <> kr, i), hd)
    case Con{+q, +qr} Nil{} Con{+w, +wr} Nil{}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, q <> qr, Nil{}, i), hd)
    case Con{+q, +qr} Nil{} Nil{} Con{+k, +kr}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, q <> qr, k <> kr, i), hd)
    case Con{+q, +qr} Nil{} Nil{} Nil{}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, q <> qr, Nil{}, i), hd)
    case Nil{} Con{+b, +br} Con{+w, +wr} Con{+k, +kr}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, Nil{}, k <> kr, i), hd)
    case Nil{} Con{+b, +br} Con{+w, +wr} Nil{}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, Nil{}, Nil{}, i), hd)
    case Nil{} Con{+b, +br} Nil{} Con{+k, +kr}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, Nil{}, k <> kr, i), hd)
    case Nil{} Con{+b, +br} Nil{} Nil{}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, Nil{}, Nil{}, i), hd)
    case Nil{} Nil{} Con{+w, +wr} Con{+k, +kr}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, Nil{}, k <> kr, i), hd)
    case Nil{} Nil{} Con{+w, +wr} Nil{}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, Nil{}, Nil{}, i), hd)
    case Nil{} Nil{} Nil{} Con{+k, +kr}:
      Empty.absurd(Sc.Sites(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, Nil{}, k <> kr, i), M.clash(h))
    case Nil{} Nil{} Nil{} Nil{}:
      Unit{}
