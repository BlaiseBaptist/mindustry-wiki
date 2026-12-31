import Base
import ./AutoDoor.bend as D
import ./AutoPlan.bend as Pl
import ./AutoSpot.bend as Sp
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo

# The blocks of a print in a run: the bare print with its smelters' craft time
# and their neighbours in some order. What is checked of the bare print holds
# for every order and both timings.

# The blocks of the class.
def known(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      True{}
    case B.Node{}:
      True{}
    case B.Conveyor{}:
      True{}
    case B.Titanium{}:
      True{}
    case B.Armored{}:
      True{}
    case B.Plastanium{}:
      False{}
    case B.Junction{}:
      False{}
    case B.Bridge{}:
      False{}
    case B.Phase{}:
      True{}
    case B.Sorter{}:
      True{}
    case B.Inverted{}:
      True{}
    case B.Router{}:
      False{}
    case B.Distributor{}:
      False{}
    case B.Overflow{}:
      True{}
    case B.Underflow{}:
      True{}
    case B.Unloader{}:
      False{}
    case B.Driver{}:
      True{}
    case B.Void{}:
      True{}

# One neighbour a side, where that matters.
def single(b: B.Block, +ws: +List<B.Way>) -> Bool:
  match b:
    case B.Smelter{}:
      True{}
    case B.Node{}:
      True{}
    case B.Void{}:
      True{}
    case B.Phase{}:
      True{}
    case o:
      Lu.spread(ws)

def dress(b: B.Part, +t: M.Timing, +ws: +List<B.Way>) -> B.Part:
  match b:
    case B.Track{+y0, +y1, +y2, +y3, +y4}:
      B.Track{y0, y1, y2, y3, y4}
    case B.Oven{+y0, +y1, +y2, +y3}:
      B.oven(t, y0, ws)
    case B.Hub{+y0}:
      B.Hub{y0}
    case B.Cross{+y0}:
      B.Cross{y0}
    case B.Span{+y0, +y1, +y2, +y3, +y4}:
      B.Span{y0, y1, y2, y3, ws}
    case B.Gate{+y0, +y1, +y2}:
      B.Gate{y0, y1, y2}
    case B.Lifter{+y0, +y1, +y2}:
      B.Lifter{y0, y1, y2}
    case B.Stack{+y0, +y1, +y2}:
      B.Stack{y0, y1, y2}
    case B.Sink{}:
      B.Sink{}
    case B.Fixed{}:
      B.Fixed{}

def bare_dress(b: B.Part, t: M.Timing, +ws: +List<B.Way>) -> {D.bare(dress(D.bare(b), t, ws)) == D.bare(b) : B.Part}:
  match b t:
    case B.Track{+y0, +y1, +y2, +y3, +y4} M.Float{}:
      {==}
    case B.Track{+y0, +y1, +y2, +y3, +y4} M.Nominal{}:
      {==}
    case B.Oven{+y0, +y1, +y2, +y3} M.Float{}:
      {==}
    case B.Oven{+y0, +y1, +y2, +y3} M.Nominal{}:
      {==}
    case B.Hub{+y0} M.Float{}:
      {==}
    case B.Hub{+y0} M.Nominal{}:
      {==}
    case B.Cross{+y0} M.Float{}:
      {==}
    case B.Cross{+y0} M.Nominal{}:
      {==}
    case B.Span{+y0, +y1, +y2, +y3, +y4} M.Float{}:
      {==}
    case B.Span{+y0, +y1, +y2, +y3, +y4} M.Nominal{}:
      {==}
    case B.Gate{+y0, +y1, +y2} M.Float{}:
      {==}
    case B.Gate{+y0, +y1, +y2} M.Nominal{}:
      {==}
    case B.Lifter{+y0, +y1, +y2} M.Float{}:
      {==}
    case B.Lifter{+y0, +y1, +y2} M.Nominal{}:
      {==}
    case B.Stack{+y0, +y1, +y2} M.Float{}:
      {==}
    case B.Stack{+y0, +y1, +y2} M.Nominal{}:
      {==}
    case B.Sink{} M.Float{}:
      {==}
    case B.Sink{} M.Nominal{}:
      {==}
    case B.Fixed{} M.Float{}:
      {==}
    case B.Fixed{} M.Nominal{}:
      {==}

# ---- A block, with its neighbours in any order ----

def part_dress(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +tl: B.Tile, +t: M.Timing, +places: +List<B.Tile>, +i: Nat, +on: Bool, +cs: +List<Nat>, +ws: +List<B.Way>, +kn: M.Yes(known(b)), +sp: M.Yes(single(b, ws))) -> {B.part_of(b, rot, it, tl, t, places, i, on, B.permute(cs, ws)) == dress(D.bare(B.part_of(b, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      %Equal.sym(B.Four, B.four(B.permute(cs, ws)), B.four(ws), Lu.sides_same(cs, ws, sp)) : {B.track(18790482, False{}, rot, B.pick4(_, rot), places) == dress(D.bare(B.part_of(B.Conveyor{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}
      {==}
    case B.Titanium{}:
      %Equal.sym(B.Four, B.four(B.permute(cs, ws)), B.four(ws), Lu.sides_same(cs, ws, sp)) : {B.track(43003360, False{}, rot, B.pick4(_, rot), places) == dress(D.bare(B.part_of(B.Titanium{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}
      {==}
    case B.Armored{}:
      %Equal.sym(B.Four, B.four(B.permute(cs, ws)), B.four(ws), Lu.sides_same(cs, ws, sp)) : {B.track(43003360, True{}, rot, B.pick4(_, rot), places) == dress(D.bare(B.part_of(B.Armored{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}
      {==}
    case B.Plastanium{}:
      Empty.absurd({B.part_of(B.Plastanium{}, rot, it, tl, t, places, i, on, B.permute(cs, ws)) == dress(D.bare(B.part_of(B.Plastanium{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}, M.clash(kn))
    case B.Junction{}:
      Empty.absurd({B.part_of(B.Junction{}, rot, it, tl, t, places, i, on, B.permute(cs, ws)) == dress(D.bare(B.part_of(B.Junction{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}, M.clash(kn))
    case B.Bridge{}:
      Empty.absurd({B.part_of(B.Bridge{}, rot, it, tl, t, places, i, on, B.permute(cs, ws)) == dress(D.bare(B.part_of(B.Bridge{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}, M.clash(kn))
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      %Equal.sym(B.Four, B.four(B.permute(cs, ws)), B.four(ws), Lu.sides_same(cs, ws, sp)) : {B.Gate{B.Sort{}, it, _} == dress(D.bare(B.part_of(B.Sorter{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}
      {==}
    case B.Inverted{}:
      %Equal.sym(B.Four, B.four(B.permute(cs, ws)), B.four(ws), Lu.sides_same(cs, ws, sp)) : {B.Gate{B.Invert{}, it, _} == dress(D.bare(B.part_of(B.Inverted{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}
      {==}
    case B.Router{}:
      Empty.absurd({B.part_of(B.Router{}, rot, it, tl, t, places, i, on, B.permute(cs, ws)) == dress(D.bare(B.part_of(B.Router{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}, M.clash(kn))
    case B.Distributor{}:
      Empty.absurd({B.part_of(B.Distributor{}, rot, it, tl, t, places, i, on, B.permute(cs, ws)) == dress(D.bare(B.part_of(B.Distributor{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}, M.clash(kn))
    case B.Overflow{}:
      %Equal.sym(B.Four, B.four(B.permute(cs, ws)), B.four(ws), Lu.sides_same(cs, ws, sp)) : {B.Gate{B.Over{}, it, _} == dress(D.bare(B.part_of(B.Overflow{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}
      {==}
    case B.Underflow{}:
      %Equal.sym(B.Four, B.four(B.permute(cs, ws)), B.four(ws), Lu.sides_same(cs, ws, sp)) : {B.Gate{B.Under{}, it, _} == dress(D.bare(B.part_of(B.Underflow{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}
      {==}
    case B.Unloader{}:
      Empty.absurd({B.part_of(B.Unloader{}, rot, it, tl, t, places, i, on, B.permute(cs, ws)) == dress(D.bare(B.part_of(B.Unloader{}, rot, it, tl, M.Nominal{}, places, i, on, ws)), t, B.permute(cs, ws)) : B.Part}, M.clash(kn))
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

# ---- All blocks ----

def ways_in(w: Pl.Ways) -> +List<B.Way>:
  match w:
    case Pl.Ways{ws}:
      ws

def bares(ts: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>) -> +List<B.Part>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      D.bare(B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, M.Nominal{}, places, k, B.bool_at(on, k), B.near(places, 0n, t))) <> bares(r, 1n+k, places, on)

def nears(ts: +List<B.Tile>, +places: +List<B.Tile>) -> +List<Pl.Ways>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      Pl.Ways{B.near(places, 0n, t)} <> nears(r, places)

# Every block is one of the class, with one neighbour a side where that matters.
def plain_all(ts: +List<B.Tile>, +places: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, r}:
      (known(B.block_of(t)) && single(B.block_of(t), B.near(places, 0n, t))) && plain_all(r, places)

# p is the bare b with the run's craft time and its neighbours in some order.
def Worn(+t: M.Timing, +p: B.Part, +b: B.Part, +w: Pl.Ways) -> Data:
  Sigma<&2, &2, +List<Nat>, +cs => {p == dress(b, t, B.permute(cs, ways_in(w))) : B.Part}>

# ps: the run's blocks, bs: the bare ones, ns: their neighbours.
def Dressed(+t: M.Timing, ps: +List<B.Part>, bs: +List<B.Part>, ns: +List<Pl.Ways>) -> Data:
  match ps bs ns:
    case Con{+p, +pr} Con{+b, +br} Con{+w, +nr}:
      M.Both(M.Both(Worn(t, p, b, w), {D.bare(p) == b : B.Part}), Dressed(t, pr, br, nr))
    case Nil{} Nil{} Nil{}:
      Unit
    case _ _ _:
      Empty

def one_dressed(+p: B.Part, +b: B.Part, +t: M.Timing, +cs: +List<Nat>, +ws: +List<B.Way>, +e: {p == dress(D.bare(b), t, B.permute(cs, ws)) : B.Part}) -> M.Both(Worn(t, p, D.bare(b), Pl.Ways{ws}), {D.bare(p) == D.bare(b) : B.Part}):
  ((cs, e), (%Equal.sym(B.Part, p, dress(D.bare(b), t, B.permute(cs, ws)), e) : {D.bare(_) == D.bare(b) : B.Part}
    bare_dress(b, t, B.permute(cs, ws))))

law parts_dressed:
  for ts: +List<B.Tile>
  for +k: Nat
  for +places: +List<B.Tile>
  for +t: M.Timing
  for +on: +List<Bool>
  for +orders: +List<B.Row>
  for +ok: M.Yes(plain_all(ts, places))
  Dressed(t, B.parts(ts, k, places, t, on, orders), bares(ts, k, places, on), nears(ts, places))

def parts_dressed(ts, k, places, t, on, orders, ok):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      +a = {M.left(known(B.block_of(x)) && single(B.block_of(x), B.near(places, 0n, x)), plain_all(r, places), ok) : M.Yes(known(B.block_of(x)) && single(B.block_of(x), B.near(places, 0n, x)))}
      (one_dressed(B.part_of(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(places, 0n, x))),
          B.part_of(B.block_of(x), B.rot_of(x), B.set_of(x), x, M.Nominal{}, places, k, B.bool_at(on, k), B.near(places, 0n, x)), t, B.row_at(orders, k), B.near(places, 0n, x),
          part_dress(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, places, k, B.bool_at(on, k), B.row_at(orders, k), B.near(places, 0n, x), M.left(known(B.block_of(x)), single(B.block_of(x), B.near(places, 0n, x)), a), M.right(known(B.block_of(x)), single(B.block_of(x), B.near(places, 0n, x)), a))),
        parts_dressed(r, 1n+k, places, t, on, orders, M.right(known(B.block_of(x)) && single(B.block_of(x), B.near(places, 0n, x)), plain_all(r, places), ok)))

def dressed_bare(+t: M.Timing, ps: +List<B.Part>, bs: +List<B.Part>, ns: +List<Pl.Ways>, h: Dressed(t, ps, bs, ns)) -> {D.bare_all(ps) == bs : +List<B.Part>}:
  match ps bs ns:
    case Con{+p, +pr} Con{+b, +br} Con{+w, +nr}:
      (x, y) = h
      (z, e) = x
      %e : {D.bare(p) <> D.bare_all(pr) == _ <> br : +List<B.Part>}
      Equal.cong(+List<B.Part>, +List<B.Part>, q => D.bare(p) <> q, D.bare_all(pr), br, dressed_bare(t, pr, br, nr, y))
    case Con{+p, +pr} Con{+b, +br} Nil{}:
      Empty.absurd({D.bare_all(p <> pr) == b <> br : +List<B.Part>}, h)
    case Con{+p, +pr} Nil{} Con{+w, +nr}:
      Empty.absurd({D.bare_all(p <> pr) == Nil{} : +List<B.Part>}, h)
    case Con{+p, +pr} Nil{} Nil{}:
      Empty.absurd({D.bare_all(p <> pr) == Nil{} : +List<B.Part>}, h)
    case Nil{} Con{+b, +br} Con{+w, +nr}:
      Empty.absurd({D.bare_all(Nil{}) == b <> br : +List<B.Part>}, h)
    case Nil{} Con{+b, +br} Nil{}:
      Empty.absurd({D.bare_all(Nil{}) == b <> br : +List<B.Part>}, h)
    case Nil{} Nil{} Con{+w, +nr}:
      Empty.absurd({D.bare_all(Nil{}) == Nil{} : +List<B.Part>}, h)
    case Nil{} Nil{} Nil{}:
      {==}

def bare_long(ps: +List<B.Part>) -> {List.length(&2, B.Part, D.bare_all(ps)) == List.length(&2, B.Part, ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      Equal.cong(Nat, Nat, x => 1n+x, List.length(&2, B.Part, D.bare_all(r)), List.length(&2, B.Part, r), bare_long(r))

# ---- The ends of the bare print and of the run's ----

def every_to(+q: Pl.Test, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {D.bare_all(ps) == bs : +List<B.Part>}, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +h: M.Yes(Pl.every(q, D.ends(bs, me, dir, f, item)))) -> M.Yes(Pl.every(q, D.ends(ps, me, dir, f, item))):
  %Pl.every_bare(q, D.ends(ps, me, dir, f, item)) : M.Yes(_)
  %Equal.sym(+List<Mo.Door>, D.bare_doors(D.ends(ps, me, dir, f, item)), D.ends(D.bare_all(ps), me, dir, f, item), D.ends_bare(ps, me, dir, f, item)) : M.Yes(Pl.every(q, _))
  %Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : M.Yes(Pl.every(q, D.ends(_, me, dir, f, item)))
  h

def some_to(+q: Pl.Test, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {D.bare_all(ps) == bs : +List<B.Part>}, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +h: M.Yes(Pl.some(q, D.ends(bs, me, dir, f, item)))) -> M.Yes(Pl.some(q, D.ends(ps, me, dir, f, item))):
  %Pl.some_bare(q, D.ends(ps, me, dir, f, item)) : M.Yes(_)
  %Equal.sym(+List<Mo.Door>, D.bare_doors(D.ends(ps, me, dir, f, item)), D.ends(D.bare_all(ps), me, dir, f, item), D.ends_bare(ps, me, dir, f, item)) : M.Yes(Pl.some(q, _))
  %Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : M.Yes(Pl.some(q, D.ends(_, me, dir, f, item)))
  h

def reaches_bare(xs: +List<Sp.Spot>, +k: Nat, +es: +List<Mo.Door>) -> {Pl.reaches(xs, k, D.bare_doors(es)) == Pl.reaches(xs, k, es) : Bool}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %Equal.sym(Bool, Pl.some(Pl.Mouth{k}, D.bare_doors(es)), Pl.some(Pl.Mouth{k}, es), Pl.some_bare(Pl.Mouth{k}, es)) : {(Bool.not(Pl.is_melt(Some{x})) || _) && Pl.reaches(r, 1n+k, D.bare_doors(es)) == (Bool.not(Pl.is_melt(Some{x})) || Pl.some(Pl.Mouth{k}, es)) && Pl.reaches(r, 1n+k, es) : Bool}
      Equal.cong(Bool, Bool, q => (Bool.not(Pl.is_melt(Some{x})) || Pl.some(Pl.Mouth{k}, es)) && q, Pl.reaches(r, 1n+k, D.bare_doors(es)), Pl.reaches(r, 1n+k, es), reaches_bare(r, 1n+k, es))

def con_bare(es: +List<Mo.Door>) -> {Pl.is_con(D.bare_doors(es)) == Pl.is_con(es) : Bool}:
  match es:
    case Nil{}:
      {==}
    case Con{+e, +r}:
      {==}

def reaches_to(+xs: +List<Sp.Spot>, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {D.bare_all(ps) == bs : +List<B.Part>}, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +h: M.Yes(Pl.reaches(xs, 0n, D.ends(bs, me, dir, f, item)))) -> M.Yes(Pl.reaches(xs, 0n, D.ends(ps, me, dir, f, item))):
  %reaches_bare(xs, 0n, D.ends(ps, me, dir, f, item)) : M.Yes(_)
  %Equal.sym(+List<Mo.Door>, D.bare_doors(D.ends(ps, me, dir, f, item)), D.ends(D.bare_all(ps), me, dir, f, item), D.ends_bare(ps, me, dir, f, item)) : M.Yes(Pl.reaches(xs, 0n, _))
  %Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : M.Yes(Pl.reaches(xs, 0n, D.ends(_, me, dir, f, item)))
  h

def con_to(+ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {D.bare_all(ps) == bs : +List<B.Part>}, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +h: M.Yes(Pl.is_con(D.ends(bs, me, dir, f, item)))) -> M.Yes(Pl.is_con(D.ends(ps, me, dir, f, item))):
  %con_bare(D.ends(ps, me, dir, f, item)) : M.Yes(_)
  %Equal.sym(+List<Mo.Door>, D.bare_doors(D.ends(ps, me, dir, f, item)), D.ends(D.bare_all(ps), me, dir, f, item), D.ends_bare(ps, me, dir, f, item)) : M.Yes(Pl.is_con(_))
  %Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : M.Yes(Pl.is_con(D.ends(_, me, dir, f, item)))
  h

# ---- A smelter's neighbours in any order ----

def all_opt(w: Maybe<&2, B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{x}:
      Pl.every(q, Pl.beyond(ps, i, Pl.about(q), x))

def some_opt(w: Maybe<&2, B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat) -> Bool:
  match w:
    case None{}:
      False{}
    case Some{x}:
      Pl.some(q, Pl.beyond(ps, i, Pl.about(q), x))

def all_keep(+ys: +List<B.Way>, +k: Nat, +w: B.Way, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +a: M.Yes(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), w))), h: M.Both(M.Yes(all_opt(B.nth(ys, k), q, ps, i)), M.Yes(Pl.all_ways(B.drop(ys, k), q, ps, i)))) -> M.Both(M.Yes(all_opt(B.nth(ys, k), q, ps, i)), M.Yes(Pl.all_ways(w <> B.drop(ys, k), q, ps, i))):
  (x, y) = h
  (x, M.joined(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), w)), Pl.all_ways(B.drop(ys, k), q, ps, i), a, y))

def all_pick(ws: +List<B.Way>, n: Nat, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +h: M.Yes(Pl.all_ways(ws, q, ps, i))) -> M.Both(M.Yes(all_opt(B.nth(ws, n), q, ps, i)), M.Yes(Pl.all_ways(B.drop(ws, n), q, ps, i))):
  match ws n:
    case Nil{} +k:
      ({==}, {==})
    case Con{+w, Nil{}} +k:
      (M.left(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), w)), True{}, h), {==})
    case Con{+w, Con{+x, +r}} 0n:
      (M.left(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), w)), Pl.all_ways(x <> r, q, ps, i), h), M.right(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), w)), Pl.all_ways(x <> r, q, ps, i), h))
    case Con{+w, Con{+x, +r}} 1n++k:
      all_keep(x <> r, k, w, q, ps, i, M.left(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), w)), Pl.all_ways(x <> r, q, ps, i), h), all_pick(x <> r, k, q, ps, i, M.right(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), w)), Pl.all_ways(x <> r, q, ps, i), h)))

def all_cons(w: Maybe<&2, B.Way>, +rs: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +a: M.Yes(all_opt(w, q, ps, i)), +b: M.Yes(Pl.all_ways(rs, q, ps, i))) -> M.Yes(Pl.all_ways(B.cons_way(w, rs), q, ps, i)):
  match w:
    case None{}:
      b
    case Some{+x}:
      M.joined(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), x)), Pl.all_ways(rs, q, ps, i), a, b)

def all_perm(cs: +List<Nat>, +ws: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +h: M.Yes(Pl.all_ways(ws, q, ps, i))) -> M.Yes(Pl.all_ways(B.permute(cs, ws), q, ps, i)):
  match cs:
    case Nil{}:
      h
    case Con{+c, +r}:
      +t = {all_pick(ws, c, q, ps, i, h) : M.Both(M.Yes(all_opt(B.nth(ws, c), q, ps, i)), M.Yes(Pl.all_ways(B.drop(ws, c), q, ps, i)))}
      all_cons(B.nth(ws, c), B.permute(r, B.drop(ws, c)), q, ps, i, M.fst(M.Yes(all_opt(B.nth(ws, c), q, ps, i)), M.Yes(Pl.all_ways(B.drop(ws, c), q, ps, i)), t),
        all_perm(r, B.drop(ws, c), q, ps, i, M.snd(M.Yes(all_opt(B.nth(ws, c), q, ps, i)), M.Yes(Pl.all_ways(B.drop(ws, c), q, ps, i)), t)))

def or_any(a: Bool) -> M.Yes(a || True{}):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def or_in(a: Bool, +b: Bool, +c: Bool, -d: Bool, +h: M.Yes(a || d), k: M.Yes(d) -> M.Yes(b || c)) -> M.Yes(b || (a || c)):
  match a:
    case True{}:
      or_any(b)
    case False{}:
      k(h)

def or_map(a: Bool, -b: Bool, -c: Bool, +h: M.Yes(a || b), k: M.Yes(b) -> M.Yes(c)) -> M.Yes(a || c):
  match a:
    case True{}:
      {==}
    case False{}:
      k(h)

def some_pick(ws: +List<B.Way>, n: Nat, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +h: M.Yes(Pl.some_way(ws, q, ps, i))) -> M.Yes(some_opt(B.nth(ws, n), q, ps, i) || Pl.some_way(B.drop(ws, n), q, ps, i)):
  match ws n:
    case Nil{} +k:
      h
    case Con{+w, Nil{}} +k:
      h
    case Con{+w, Con{+x, +r}} 0n:
      h
    case Con{+w, Con{+x, +r}} 1n++k:
      or_in(Pl.some(q, Pl.beyond(ps, i, Pl.about(q), w)), some_opt(B.nth(x <> r, k), q, ps, i), Pl.some_way(B.drop(x <> r, k), q, ps, i), Pl.some_way(x <> r, q, ps, i), h, z => some_pick(x <> r, k, q, ps, i, z))

def some_cons(w: Maybe<&2, B.Way>, +rs: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +a: M.Yes(some_opt(w, q, ps, i) || Pl.some_way(rs, q, ps, i))) -> M.Yes(Pl.some_way(B.cons_way(w, rs), q, ps, i)):
  match w:
    case None{}:
      a
    case Some{+x}:
      a

def some_perm(cs: +List<Nat>, +ws: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +h: M.Yes(Pl.some_way(ws, q, ps, i))) -> M.Yes(Pl.some_way(B.permute(cs, ws), q, ps, i)):
  match cs:
    case Nil{}:
      h
    case Con{+c, +r}:
      some_cons(B.nth(ws, c), B.permute(r, B.drop(ws, c)), q, ps, i, or_map(some_opt(B.nth(ws, c), q, ps, i), Pl.some_way(B.drop(ws, c), q, ps, i), Pl.some_way(B.permute(r, B.drop(ws, c)), q, ps, i), some_pick(ws, c, q, ps, i, h), z => some_perm(r, B.drop(ws, c), q, ps, i, z)))

def all_to(ws: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {D.bare_all(ps) == bs : +List<B.Part>}, +i: Nat, +h: M.Yes(Pl.all_ways(ws, q, bs, i))) -> M.Yes(Pl.all_ways(ws, q, ps, i)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+k, +d}, +r}:
      M.joined(Pl.every(q, D.ends(ps, Some{k}, d, B.plain(i), Pl.about(q))), Pl.all_ways(r, q, ps, i), every_to(q, ps, bs, eb, Some{k}, d, B.plain(i), Pl.about(q), M.left(Pl.every(q, D.ends(bs, Some{k}, d, B.plain(i), Pl.about(q))), Pl.all_ways(r, q, bs, i), h)),
        all_to(r, q, ps, bs, eb, i, M.right(Pl.every(q, D.ends(bs, Some{k}, d, B.plain(i), Pl.about(q))), Pl.all_ways(r, q, bs, i), h)))

def some_way_bare(ws: +List<B.Way>, +q: Pl.Test, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {D.bare_all(ps) == bs : +List<B.Part>}, +i: Nat) -> {Pl.some_way(ws, q, bs, i) == Pl.some_way(ws, q, ps, i) : Bool}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+k, +d}, +r}:
      %some_way_bare(r, q, ps, bs, eb, i) : {Pl.some(q, D.ends(bs, Some{k}, d, B.plain(i), Pl.about(q))) || Pl.some_way(r, q, bs, i) == Pl.some(q, D.ends(ps, Some{k}, d, B.plain(i), Pl.about(q))) || _ : Bool}
      %Pl.some_bare(q, D.ends(ps, Some{k}, d, B.plain(i), Pl.about(q))) : {Pl.some(q, D.ends(bs, Some{k}, d, B.plain(i), Pl.about(q))) || Pl.some_way(r, q, bs, i) == _ || Pl.some_way(r, q, bs, i) : Bool}
      %Equal.sym(+List<Mo.Door>, D.bare_doors(D.ends(ps, Some{k}, d, B.plain(i), Pl.about(q))), D.ends(D.bare_all(ps), Some{k}, d, B.plain(i), Pl.about(q)), D.ends_bare(ps, Some{k}, d, B.plain(i), Pl.about(q))) : {Pl.some(q, D.ends(bs, Some{k}, d, B.plain(i), Pl.about(q))) || Pl.some_way(r, q, bs, i) == Pl.some(q, _) || Pl.some_way(r, q, bs, i) : Bool}
      %Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : {Pl.some(q, D.ends(bs, Some{k}, d, B.plain(i), Pl.about(q))) || Pl.some_way(r, q, bs, i) == Pl.some(q, D.ends(_, Some{k}, d, B.plain(i), Pl.about(q))) || Pl.some_way(r, q, bs, i) : Bool}
      {==}

# Every smelter is reached beyond the neighbours, in any order.
def by_step(b: Bool, +x: Bool, +y: Bool, h: M.Yes(b || x), k: M.Yes(x) -> M.Yes(y)) -> M.Yes(b || y):
  match b:
    case True{}:
      {==}
    case False{}:
      k(h)

def by_perm(xs: +List<Sp.Spot>, +k: Nat, +cs: +List<Nat>, +ws: +List<B.Way>, +ps: +List<B.Part>, +i: Nat, +item: M.Item, +h: M.Yes(Pl.reaches_by(xs, k, ws, ps, i, item))) -> M.Yes(Pl.reaches_by(xs, k, B.permute(cs, ws), ps, i, item)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      M.joined(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(B.permute(cs, ws), Pl.Into{k, item}, ps, i), Pl.reaches_by(r, 1n+k, B.permute(cs, ws), ps, i, item),
        by_step(Bool.not(Pl.is_melt(Some{x})), Pl.some_way(ws, Pl.Into{k, item}, ps, i), Pl.some_way(B.permute(cs, ws), Pl.Into{k, item}, ps, i), M.left(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(ws, Pl.Into{k, item}, ps, i), Pl.reaches_by(r, 1n+k, ws, ps, i, item), h), z => some_perm(cs, ws, Pl.Into{k, item}, ps, i, z)),
        by_perm(r, 1n+k, cs, ws, ps, i, item, M.right(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(ws, Pl.Into{k, item}, ps, i), Pl.reaches_by(r, 1n+k, ws, ps, i, item), h)))

def by_to(xs: +List<Sp.Spot>, +k: Nat, +ws: +List<B.Way>, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {D.bare_all(ps) == bs : +List<B.Part>}, +i: Nat, +item: M.Item, +h: M.Yes(Pl.reaches_by(xs, k, ws, bs, i, item))) -> M.Yes(Pl.reaches_by(xs, k, ws, ps, i, item)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      M.joined(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(ws, Pl.Into{k, item}, ps, i), Pl.reaches_by(r, 1n+k, ws, ps, i, item),
        (%some_way_bare(ws, Pl.Into{k, item}, ps, bs, eb, i) : M.Yes(Bool.not(Pl.is_melt(Some{x})) || _)
          M.left(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(ws, Pl.Into{k, item}, bs, i), Pl.reaches_by(r, 1n+k, ws, bs, i, item), h)),
        by_to(r, 1n+k, ws, ps, bs, eb, i, item, M.right(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(ws, Pl.Into{k, item}, bs, i), Pl.reaches_by(r, 1n+k, ws, bs, i, item), h)))
