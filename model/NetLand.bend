import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Enter.bend as Et
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetSeam.bend as N
import ./NetState.bend as S
import ./PhaseEnd.bend as En
import ./Timing.bend as T

# Where an item can end that one block of a print hands on, for any print: ore
# in a smelter, silicon on a belt, and ore in the end that a phase conveyor sends to.
# Plan checks (allow, covers) are computed once for a print; the laws use them.

# ---- Doors that never open ----

def is_silicon(i: M.Item) -> Bool:
  match i:
    case M.Silicon{}:
      True{}
    case o:
      False{}

def is_into(e: M.Exit) -> Bool:
  match e:
    case M.Into{k, side}:
      True{}
    case o:
      False{}

# This part never takes the item from there.
def shut(part: Maybe<&2, B.Part>, dir: Game.Rot, f: B.From, item: M.Item) -> Bool:
  match part:
    case None{}:
      True{}
    case Some{B.Oven{powered, gain, full, near}}:
      is_silicon(item)
    case Some{B.Span{phase, powered, to, open, near}}:
      Bool.not(B.link_of(f) || B.not_ahead(to, dir))
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      Bool.not(is_into(M.meet(0n, dir, rot)))
    case Some{B.Lifter{item, unit, full}}:
      True{}
    case Some{B.Fixed{}}:
      True{}
    case o:
      False{}

def and_no(a: Bool, b: Bool, e: M.Yes(Bool.not(b))) -> {(a && b) == False{} : Bool}:
  match a b:
    case False{} b:
      {==}
    case True{} False{}:
      {==}
    case True{} True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(e))

def guard_no(b: Bool, +c: B.Cell, e: {b == False{} : Bool}) -> {B.taken(B.guard(b, c)) == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(e))

def belt_no(x: M.Exit, armored: Bool, belt: Bool, +load: M.Load, +item: M.Item, +low: U32, e: M.Yes(Bool.not(is_into(x)))) -> {B.taken(B.belt_take(x, armored, belt, load, item, low)) == False{} : Bool}:
  match x:
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}
    case M.Into{+k, +side}:
      Empty.absurd({B.taken(B.belt_take(M.Into{k, side}, armored, belt, load, item, low)) == False{} : Bool}, A.false_true(e))

def oven_no(item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, e: M.Yes(is_silicon(item))) -> {B.taken(B.oven_take(coal, sand, made, p, turn, item)) == False{} : Bool}:
  match item:
    case M.Silicon{}:
      {==}
    case M.Coal{}:
      Empty.absurd({B.taken(B.oven_take(coal, sand, made, p, turn, M.Coal{})) == False{} : Bool}, A.false_true(e))
    case M.Sand{}:
      Empty.absurd({B.taken(B.oven_take(coal, sand, made, p, turn, M.Sand{})) == False{} : Bool}, A.false_true(e))

law shut_is:
  for part: Maybe<&2, B.Part>
  for cell: Maybe<&2, B.Cell>
  for +dir: Game.Rot
  for +f: B.From
  for +item: M.Item
  for +e: M.Yes(shut(part, dir, f, item))
  {Mo.taker(part, cell, dir, f, item) == False{} : Bool}

def shut_is(part, cell, dir, f, item, e):
  match part cell:
    case None{} cell:
      {==}
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}} None{}:
      {==}
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}} Some{B.Belt{+y0, +y1, +y2}}:
      belt_no(M.meet(0n, dir, z2), z1, B.belt_of(f), y0, item, y1, e)
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}} Some{B.Smelt{+y0, +y1, +y2, +y3, +y4}}:
      {==}
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}} Some{B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}}:
      {==}
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}} Some{B.Lanes{+y0, +y1, +y2, +y3, +y4}}:
      {==}
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}} Some{B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}}:
      {==}
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}} Some{B.Flips{+y0, +y1, +y2, +y3}}:
      {==}
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}} Some{B.Lift{+y0, +y1, +y2}}:
      {==}
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}} Some{B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}}:
      {==}
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}} Some{B.Still{}}:
      {==}
    case Some{B.Oven{+z0, +z1, +z2, +z3}} None{}:
      {==}
    case Some{B.Oven{+z0, +z1, +z2, +z3}} Some{B.Belt{+y0, +y1, +y2}}:
      {==}
    case Some{B.Oven{+z0, +z1, +z2, +z3}} Some{B.Smelt{+y0, +y1, +y2, +y3, +y4}}:
      oven_no(item, y0, y1, y2, y3, y4, e)
    case Some{B.Oven{+z0, +z1, +z2, +z3}} Some{B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}}:
      {==}
    case Some{B.Oven{+z0, +z1, +z2, +z3}} Some{B.Lanes{+y0, +y1, +y2, +y3, +y4}}:
      {==}
    case Some{B.Oven{+z0, +z1, +z2, +z3}} Some{B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}}:
      {==}
    case Some{B.Oven{+z0, +z1, +z2, +z3}} Some{B.Flips{+y0, +y1, +y2, +y3}}:
      {==}
    case Some{B.Oven{+z0, +z1, +z2, +z3}} Some{B.Lift{+y0, +y1, +y2}}:
      {==}
    case Some{B.Oven{+z0, +z1, +z2, +z3}} Some{B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}}:
      {==}
    case Some{B.Oven{+z0, +z1, +z2, +z3}} Some{B.Still{}}:
      {==}
    case Some{B.Hub{+z0}} +cell:
      Empty.absurd({Mo.taker(Some{B.Hub{z0}}, cell, dir, f, item) == False{} : Bool}, A.false_true(e))
    case Some{B.Cross{+z0}} +cell:
      Empty.absurd({Mo.taker(Some{B.Cross{z0}}, cell, dir, f, item) == False{} : Bool}, A.false_true(e))
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} None{}:
      {==}
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} Some{B.Belt{+y0, +y1, +y2}}:
      {==}
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} Some{B.Smelt{+y0, +y1, +y2, +y3, +y4}}:
      {==}
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} Some{B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}}:
      {==}
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} Some{B.Lanes{+y0, +y1, +y2, +y3, +y4}}:
      {==}
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} Some{B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}}:
      guard_no(Nat.is_lt(Nat.add(y0, Nat.add(y1, y2)), 10n) && (B.link_of(f) || B.not_ahead(z2, dir)), B.stock_add(item, y0, y1, y2, y3, y4, y5, y6, y7), and_no(Nat.is_lt(Nat.add(y0, Nat.add(y1, y2)), 10n), B.link_of(f) || B.not_ahead(z2, dir), e))
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} Some{B.Flips{+y0, +y1, +y2, +y3}}:
      {==}
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} Some{B.Lift{+y0, +y1, +y2}}:
      {==}
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} Some{B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}}:
      {==}
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} Some{B.Still{}}:
      {==}
    case Some{B.Gate{+z0, +z1, +z2}} +cell:
      Empty.absurd({Mo.taker(Some{B.Gate{z0, z1, z2}}, cell, dir, f, item) == False{} : Bool}, A.false_true(e))
    case Some{B.Lifter{+z0, +z1, +z2}} cell:
      {==}
    case Some{B.Stack{+z0, +z1, +z2}} +cell:
      Empty.absurd({Mo.taker(Some{B.Stack{z0, z1, z2}}, cell, dir, f, item) == False{} : Bool}, A.false_true(e))
    case Some{B.Sink{}} +cell:
      Empty.absurd({Mo.taker(Some{B.Sink{}}, cell, dir, f, item) == False{} : Bool}, A.false_true(e))
    case Some{B.Fixed{}} cell:
      {==}

# ---- What the plan says about a door ----

def same_ore(a: En.Ore, b: En.Ore) -> Bool:
  match a b:
    case En.Coal{} En.Coal{}:
      True{}
    case En.Sand{} En.Sand{}:
      True{}
    case _ _:
      False{}

def among(+k: Nat, xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      Nat.is_eq(k, x) || among(k, r)

# What an item is handed to: smelters, silicon belts, or an end.
type Aim is Data:
  Smelters{}
  Belts{}
  Ends{o: En.Ore}

def role_of(a: Aim) -> S.Role:
  match a:
    case Smelters{}:
      S.AStove{}
    case Belts{}:
      S.ASlab{}
    case Ends{o}:
      S.AnEnd{o}

def hits(a: Aim, got: Maybe<&2, S.Role>) -> Bool:
  match a got:
    case Smelters{} Some{S.AStove{}}:
      True{}
    case Belts{} Some{S.ASlab{}}:
      True{}
    case Ends{o} Some{S.AnEnd{p}}:
      same_ore(o, p)
    case _ _:
      False{}

def ore_same(a: En.Ore, b: En.Ore, e: M.Yes(same_ore(a, b))) -> {b == a : En.Ore}:
  match a b:
    case En.Coal{} En.Coal{}:
      {==}
    case En.Coal{} En.Sand{}:
      Empty.absurd({En.Sand{} == En.Coal{} : En.Ore}, A.false_true(e))
    case En.Sand{} En.Coal{}:
      Empty.absurd({En.Coal{} == En.Sand{} : En.Ore}, A.false_true(e))
    case En.Sand{} En.Sand{}:
      {==}

def hits_is(a: Aim, got: Maybe<&2, S.Role>, e: M.Yes(hits(a, got))) -> {got == Some{role_of(a)} : Maybe<&2, S.Role>}:
  match a got:
    case Smelters{} None{}:
      Empty.absurd({None{} == Some{role_of(Smelters{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Smelters{} Some{S.AStove{}}:
      {==}
    case Smelters{} Some{S.AnEnd{+p}}:
      Empty.absurd({Some{S.AnEnd{p}} == Some{role_of(Smelters{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Smelters{} Some{S.ALink{+p}}:
      Empty.absurd({Some{S.ALink{p}} == Some{role_of(Smelters{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Smelters{} Some{S.ASlab{}}:
      Empty.absurd({Some{S.ASlab{}} == Some{role_of(Smelters{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Smelters{} Some{S.AClaw{+p}}:
      Empty.absurd({Some{S.AClaw{p}} == Some{role_of(Smelters{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Smelters{} Some{S.AGate{}}:
      Empty.absurd({Some{S.AGate{}} == Some{role_of(Smelters{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Smelters{} Some{S.ABare{}}:
      Empty.absurd({Some{S.ABare{}} == Some{role_of(Smelters{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Smelters{} Some{S.AStill{}}:
      Empty.absurd({Some{S.AStill{}} == Some{role_of(Smelters{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Belts{} None{}:
      Empty.absurd({None{} == Some{role_of(Belts{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Belts{} Some{S.AStove{}}:
      Empty.absurd({Some{S.AStove{}} == Some{role_of(Belts{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Belts{} Some{S.AnEnd{+p}}:
      Empty.absurd({Some{S.AnEnd{p}} == Some{role_of(Belts{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Belts{} Some{S.ALink{+p}}:
      Empty.absurd({Some{S.ALink{p}} == Some{role_of(Belts{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Belts{} Some{S.ASlab{}}:
      {==}
    case Belts{} Some{S.AClaw{+p}}:
      Empty.absurd({Some{S.AClaw{p}} == Some{role_of(Belts{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Belts{} Some{S.AGate{}}:
      Empty.absurd({Some{S.AGate{}} == Some{role_of(Belts{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Belts{} Some{S.ABare{}}:
      Empty.absurd({Some{S.ABare{}} == Some{role_of(Belts{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Belts{} Some{S.AStill{}}:
      Empty.absurd({Some{S.AStill{}} == Some{role_of(Belts{})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Ends{+o} None{}:
      Empty.absurd({None{} == Some{role_of(Ends{o})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Ends{+o} Some{S.AStove{}}:
      Empty.absurd({Some{S.AStove{}} == Some{role_of(Ends{o})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Ends{+o} Some{S.AnEnd{+p}}:
      Equal.cong(En.Ore, Maybe<&2, S.Role>, z => Some{S.AnEnd{z}}, p, o, ore_same(o, p, e))
    case Ends{+o} Some{S.ALink{+p}}:
      Empty.absurd({Some{S.ALink{p}} == Some{role_of(Ends{o})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Ends{+o} Some{S.ASlab{}}:
      Empty.absurd({Some{S.ASlab{}} == Some{role_of(Ends{o})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Ends{+o} Some{S.AClaw{+p}}:
      Empty.absurd({Some{S.AClaw{p}} == Some{role_of(Ends{o})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Ends{+o} Some{S.AGate{}}:
      Empty.absurd({Some{S.AGate{}} == Some{role_of(Ends{o})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Ends{+o} Some{S.ABare{}}:
      Empty.absurd({Some{S.ABare{}} == Some{role_of(Ends{o})} : Maybe<&2, S.Role>}, A.false_true(e))
    case Ends{+o} Some{S.AStill{}}:
      Empty.absurd({Some{S.AStill{}} == Some{role_of(Ends{o})} : Maybe<&2, S.Role>}, A.false_true(e))

# The door never opens, or it is at a block of that kind in the list rope.
def fine(to: Maybe<&2, Nat>, +ks: +List<S.Role>, +rope: +List<Nat>, +a: Aim) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{+k}:
      among(k, rope) && hits(a, List.get(&2, S.Role, ks, k))

# A belt is entered from behind.
def straight_in(a: Aim, dir: Game.Rot, part: Maybe<&2, B.Part>) -> Bool:
  match a part:
    case Belts{} Some{p}:
      M.straight(M.meet(0n, dir, S.rot_of(p)))
    case Belts{} None{}:
      False{}
    case o p:
      True{}

def allow1(+ks: +List<S.Role>, +item: M.Item, +a: Aim, +rope: +List<Nat>, e: Mo.Door) -> Bool:
  match e:
    case Mo.Door{to, +dir, +f, +part}:
      shut(part, dir, f, item) || (straight_in(a, dir, part) && fine(to, ks, rope, a))

def allow(+ks: +List<S.Role>, +item: M.Item, +a: Aim, +rope: +List<Nat>, es: +List<Mo.Door>) -> Bool:
  match es:
    case Nil{}:
      True{}
    case Con{e, r}:
      allow1(ks, item, a, rope, e) && allow(ks, item, a, rope, r)

# The same for all that is handed to one of the neighbours.
def allow_ways(+parts: +List<B.Part>, +f: B.From, +ks: +List<S.Role>, +item: M.Item, +a: Aim, +rope: +List<Nat>, ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{+w, r}:
      allow(ks, item, a, rope, Mo.beyond(parts, f, item, w)) && allow_ways(parts, f, ks, item, a, rope, r)

def and_l(a: Bool, b: Bool, e: M.Yes(a && b)) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), A.false_true(e))

def and_r(a: Bool, b: Bool, e: M.Yes(a && b)) -> M.Yes(b):
  match a:
    case True{}:
      e
    case False{}:
      Empty.absurd(M.Yes(b), A.false_true(e))

def allow_in(+ks: +List<S.Role>, +item: M.Item, +a: Aim, +rope: +List<Nat>, es: +List<Mo.Door>, +e: Mo.Door, i: Mo.In(e, es), +h: M.Yes(allow(ks, item, a, rope, es))) -> M.Yes(allow1(ks, item, a, rope, e)):
  match es i:
    case Nil{} i:
      Empty.absurd(M.Yes(allow1(ks, item, a, rope, e)), i)
    case Con{+x, +r} Inl{+q}:
      %q : M.Yes(allow1(ks, item, a, rope, _))
      and_l(allow1(ks, item, a, rope, x), allow(ks, item, a, rope, r), h)
    case Con{+x, +r} Inr{j}:
      allow_in(ks, item, a, rope, r, e, j, and_r(allow1(ks, item, a, rope, x), allow(ks, item, a, rope, r), h))

def allow_near(+parts: +List<B.Part>, +f: B.From, +ks: +List<S.Role>, +item: M.Item, +a: Aim, +rope: +List<Nat>, ws: +List<B.Way>, +y: B.Way, i: Mo.Near(y, ws), +h: M.Yes(allow_ways(parts, f, ks, item, a, rope, ws))) ->
    M.Yes(allow(ks, item, a, rope, Mo.beyond(parts, f, item, y))):
  match ws i:
    case Nil{} i:
      Empty.absurd(M.Yes(allow(ks, item, a, rope, Mo.beyond(parts, f, item, y))), i)
    case Con{+x, +r} Inl{+q}:
      %q : M.Yes(allow(ks, item, a, rope, Mo.beyond(parts, f, item, _)))
      and_l(allow(ks, item, a, rope, Mo.beyond(parts, f, item, x)), allow_ways(parts, f, ks, item, a, rope, r), h)
    case Con{+x, +r} Inr{j}:
      allow_near(parts, f, ks, item, a, rope, r, y, j, and_r(allow(ks, item, a, rope, Mo.beyond(parts, f, item, x)), allow_ways(parts, f, ks, item, a, rope, r), h))

def to_of(e: Mo.Door) -> Maybe<&2, Nat>:
  match e:
    case Mo.Door{to, dir, f, part}:
      to

def part_of(e: Mo.Door) -> Maybe<&2, B.Part>:
  match e:
    case Mo.Door{to, dir, f, part}:
      part

def real_in(+parts: +List<B.Part>, es: +List<Mo.Door>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, i: Mo.In(Mo.Door{to, dir, f, part}, es), +h: Mo.Real(parts, es)) -> {B.part_at(parts, to) == part : Maybe<&2, B.Part>}:
  match es i:
    case Nil{} i:
      Empty.absurd({B.part_at(parts, to) == part : Maybe<&2, B.Part>}, i)
    case Con{Mo.Door{+to1, +d1, +f1, +p1}, +r} Inl{+q}:
      +h1 = {M.fst(Mo.Here(parts, to1, p1), Mo.Real(parts, r), h) : Mo.Here(parts, to1, p1)}
      %Equal.cong(Mo.Door, Maybe<&2, Nat>, z => to_of(z), Mo.Door{to1, d1, f1, p1}, Mo.Door{to, dir, f, part}, q) : {B.part_at(parts, _) == part : Maybe<&2, B.Part>}
      %Equal.cong(Mo.Door, Maybe<&2, B.Part>, z => part_of(z), Mo.Door{to1, d1, f1, p1}, Mo.Door{to, dir, f, part}, q) : {B.part_at(parts, to1) == _ : Maybe<&2, B.Part>}
      M.fst({B.part_at(parts, to1) == p1 : Maybe<&2, B.Part>}, M.Yes(Mo.plain(p1)), h1)
    case Con{Mo.Door{+to1, +d1, +f1, +p1}, +r} Inr{j}:
      real_in(parts, r, to, dir, f, part, j, M.snd(Mo.Here(parts, to1, p1), Mo.Real(parts, r), h))

# ---- The block it lands in ----

# The item goes to block k of the list rope, of the kind aimed at.
def Struck(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +item: M.Item, +a: Aim, +rope: +List<Nat>, +v: B.Work) -> Data:
  Sigma<&2, &2, Nat, +k => Sigma<&2, &2, +List<S.Spot>, +ys => Sigma<&2, &2, B.Part, +p => Sigma<&2, &2, Game.Rot, +dir => Sigma<&2, &2, B.From, +f =>
    M.Both(M.Yes(among(k, rope)), M.Both({List.get(&2, S.Role, S.kinds(zs), k) == Some{role_of(a)} : Maybe<&2, S.Role>}, M.Both(S.Flat(zs, ys), M.Both(S.Fit(t, role_of(a), p),
      M.Both({Mo.taker(Some{p}, List.get(&2, B.Cell, S.cells(b, zs), k), dir, f, item) == True{} : Bool},
        M.Both({v == Mo.arrive(Some{p}, Some{k}, List.get(&2, B.Cell, S.cells(b, ys), k), dir, f, item, tk, S.work(b, ys, done, todo, sold)) : B.Work}, M.Yes(straight_in(a, dir, Some{p}))))))))>>>>>

def or_no(a: Bool, b: Bool, +e: {a == False{} : Bool}, h: M.Yes(a || b)) -> M.Yes(b):
  match a:
    case False{}:
      h
    case True{}:
      Empty.absurd(M.Yes(b), A.true_false(e))

def struck_p(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +item: M.Item, +a: Aim, +rope: +List<Nat>, +v: B.Work,
  +ys: +List<S.Spot>, +k: Nat, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +flat: S.Flat(zs, ys), +q: {B.part_at(ps, Some{k}) == part : Maybe<&2, B.Part>},
  +am: M.Yes(among(k, rope)), +hk: {List.get(&2, S.Role, S.kinds(zs), k) == Some{role_of(a)} : Maybe<&2, S.Role>}, +tkn: {Mo.taker(part, B.cell_at(S.cells(b, zs), Some{k}), dir, f, item) == True{} : Bool},
  +out: {v == Mo.arrive(part, Some{k}, B.cell_at(S.cells(b, ys), Some{k}), dir, f, item, tk, S.work(b, ys, done, todo, sold)) : B.Work}, +st: M.Yes(straight_in(a, dir, part)), fg: S.Fitted(t, role_of(a), List.get(&2, B.Part, ps, k))) -> Struck(t, ps, tk, b, zs, done, todo, sold, item, a, rope, v):
  (+p, g) = fg
  (+g1, +ft) = g
  +e = {Equal.trans(Maybe<&2, B.Part>, part, List.get(&2, B.Part, ps, k), Some{p}, Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, ps, k), part, q), g1) : {part == Some{p} : Maybe<&2, B.Part>}}
  (k, (ys, (p, (dir, (f, (am, (hk, (flat, (ft, ((%e : {Mo.taker(_, B.cell_at(S.cells(b, zs), Some{k}), dir, f, item) == True{} : Bool}
    tkn), ((%e : {v == Mo.arrive(_, Some{k}, B.cell_at(S.cells(b, ys), Some{k}), dir, f, item, tk, S.work(b, ys, done, todo, sold)) : B.Work}
    out), (%e : M.Yes(straight_in(a, dir, _))
    st))))))))))))

def struck_k(c: Bool, +t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +item: M.Item, +a: Aim, +rope: +List<Nat>, +v: B.Work,
  +ys: +List<S.Spot>, to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +fits: S.Fits(t, S.kinds(zs), ps), +flat: S.Flat(zs, ys), +q: {B.part_at(ps, to) == part : Maybe<&2, B.Part>},
  +al: M.Yes(allow1(S.kinds(zs), item, a, rope, Mo.Door{to, dir, f, part})), +tkn: {Mo.taker(part, B.cell_at(S.cells(b, zs), to), dir, f, item) == True{} : Bool},
  +out: {v == Mo.arrive(part, to, B.cell_at(S.cells(b, ys), to), dir, f, item, tk, S.work(b, ys, done, todo, sold)) : B.Work}, +cc: {shut(part, dir, f, item) == c : Bool}) -> Struck(t, ps, tk, b, zs, done, todo, sold, item, a, rope, v):
  match c to:
    case True{} +to:
      Empty.absurd(Struck(t, ps, tk, b, zs, done, todo, sold, item, a, rope, v), A.false_true((%shut_is(part, B.cell_at(S.cells(b, zs), to), dir, f, item, cc) : {_ == True{} : Bool}
        tkn)))
    case False{} None{}:
      Empty.absurd(Struck(t, ps, tk, b, zs, done, todo, sold, item, a, rope, v), A.false_true(and_r(straight_in(a, dir, part), False{}, or_no(shut(part, dir, f, item), straight_in(a, dir, part) && False{}, cc, al))))
    case False{} Some{+k}:
      +sf = {or_no(shut(part, dir, f, item), straight_in(a, dir, part) && fine(Some{k}, S.kinds(zs), rope, a), cc, al) : M.Yes(straight_in(a, dir, part) && fine(Some{k}, S.kinds(zs), rope, a))}
      +fi = {and_r(straight_in(a, dir, part), fine(Some{k}, S.kinds(zs), rope, a), sf) : M.Yes(among(k, rope) && hits(a, List.get(&2, S.Role, S.kinds(zs), k)))}
      +hk = {hits_is(a, List.get(&2, S.Role, S.kinds(zs), k), and_r(among(k, rope), hits(a, List.get(&2, S.Role, S.kinds(zs), k)), fi)) : {List.get(&2, S.Role, S.kinds(zs), k) == Some{role_of(a)} : Maybe<&2, S.Role>}}
      struck_p(t, ps, tk, b, zs, done, todo, sold, item, a, rope, v, ys, k, dir, f, part, flat, q, and_l(among(k, rope), hits(a, List.get(&2, S.Role, S.kinds(zs), k)), fi), hk, tkn, out, and_l(straight_in(a, dir, part), fine(Some{k}, S.kinds(zs), rope, a), sf), S.fit_get(t, S.kinds(zs), ps, k, role_of(a), fits, hk))

law strikes:
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +tk: B.Tick
  for +b: N.Beat
  for +zs: +List<S.Spot>
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +item: M.Item
  for +a: Aim
  for +rope: +List<Nat>
  for +es: +List<Mo.Door>
  for +v: B.Work
  for +fits: S.Fits(t, S.kinds(zs), ps)
  for +real: Mo.Real(ps, es)
  for +al: M.Yes(allow(S.kinds(zs), item, a, rope, es))
  for x: Mo.Landing(ps, tk, item, es, S.work(b, zs, done, todo, sold), v)
  Struck(t, ps, tk, b, zs, done, todo, sold, item, a, rope, v)

def strike_at(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +item: M.Item, +a: Aim, +rope: +List<Nat>, +es: +List<Mo.Door>, +v: B.Work, +fits: S.Fits(t, S.kinds(zs), ps), +real: Mo.Real(ps, es),
  +al: M.Yes(allow(S.kinds(zs), item, a, rope, es)), +ds: +List<B.Cell>, e: Mo.Door, i: Mo.In(e, es) & Mo.In(e, es), +tkn: {Mo.takes(S.cells(b, zs), item, e) == True{} : Bool}, +out: {v == Mo.land(e, item, tk, B.Work{ds, done, todo, sold, False{}, False{}}) : B.Work},
  y: S.Turned(b, zs, ds)) -> Struck(t, ps, tk, b, zs, done, todo, sold, item, a, rope, v):
  match e:
    case Mo.Door{+to, +dir, +f, +part}:
      (i1, i2) = i
      (+ys, y1) = y
      (+flat, +c) = y1
      struck_k(shut(part, dir, f, item), t, ps, tk, b, zs, done, todo, sold, item, a, rope, v, ys, to, dir, f, part, fits, flat, real_in(ps, es, to, dir, f, part, i1, real), allow_in(S.kinds(zs), item, a, rope, es, Mo.Door{to, dir, f, part}, i2, al), tkn,
        (%Equal.sym(+List<B.Cell>, S.cells(b, ys), ds, c) : {v == Mo.land(Mo.Door{to, dir, f, part}, item, tk, B.Work{_, done, todo, sold, False{}, False{}}) : B.Work}
          out), {==})

def strikes(t, ps, tk, b, zs, done, todo, sold, item, a, rope, es, v, fits, real, al, x):
  (+ds, x1) = x
  (+e, x2) = x1
  (+fl, x3) = x2
  (i, x4) = x3
  (+tkn, out) = x4
  strike_at(t, ps, tk, b, zs, done, todo, sold, item, a, rope, es, v, fits, real, al, ds, e, Mo.in_two(e, es, i), tkn, out, S.turned(t, b, zs, ps, ds, fits, fl))
