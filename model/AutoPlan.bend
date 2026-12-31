import Base
import ./Arith.bend as A
import ./AutoDoor.bend as D
import ./AutoLine.bend as Li
import ./AutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# What is checked of a print before it runs. All of it is read off the bare
# print and the neighbours in placement order, so it is one computation for
# both timings and every order of neighbours.

# ---- Ends of the right kind ----

def door_way(e: Mo.Door) -> Maybe<&2, Bool>:
  match e:
    case Mo.Door{to, dir, f, part}:
      match part:
        case Some{B.Track{speed, armored, rot, front, aligned}}:
          D.way_in(M.meet(0n, dir, rot), armored, B.belt_of(f))
        case o:
          None{}

def door_to(e: Mo.Door) -> Maybe<&2, Nat>:
  match e:
    case Mo.Door{to, dir, f, part}:
      to

def part_in(e: Mo.Door) -> Maybe<&2, B.Part>:
  match e:
    case Mo.Door{to, dir, f, part}:
      part

def is_oven(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Oven{powered, gain, full, near}}:
      True{}
    case o:
      False{}

def is_sink(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Sink{}}:
      True{}
    case o:
      False{}

def is_melt(x: Maybe<&2, Sp.Spot>) -> Bool:
  match x:
    case Some{Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}}:
      True{}
    case o:
      False{}

def melt_at(xs: +List<Sp.Spot>, to: Maybe<&2, Nat>) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{k}:
      is_melt(List.get(&2, Sp.Spot, xs, k))

# An entry of this kind takes the outlet no more than g rounds.
def fits(+g: Nat, +quick: Bool, +side: Bool, w: Maybe<&2, Bool>) -> Bool:
  match w:
    case None{}:
      False{}
    case Some{False{}}:
      Nat.is_le(2n+Sp.whole(quick), Nat.add(Sp.room(quick, side), Nat.mul(5n, g))) && Nat.is_le(Sp.apart(quick), Nat.mul(5n, g))
    case Some{True{}}:
      Nat.is_le(2n+Sp.half(quick), Nat.add(Sp.room(quick, side), Nat.mul(5n, g))) && Nat.is_le(Sp.apart(quick), Nat.mul(5n, g))

# It has room there if the belt has room of this kind.
def ready(side: Bool, w: Maybe<&2, Bool>) -> Bool:
  match side w:
    case s None{}:
      False{}
    case s Some{False{}}:
      True{}
    case True{} Some{True{}}:
      True{}
    case False{} Some{True{}}:
      False{}

def behind(w: Maybe<&2, Bool>) -> Bool:
  match w:
    case Some{False{}}:
      True{}
    case o:
      False{}

# Melts: only into smelters. Drops: only on the outlet `out`. Feeds: only on the
# belt j, from behind. Sells: only into the sink. Opens: into belt j where it has
# room first. Mouth: into the smelter j. Into: the same for a given item. All but the last three allow dead ends.
type Test is Data:
  Melts{xs: +List<Sp.Spot>, item: M.Item}
  Drops{out: Nat, g: Nat, quick: Bool, side: Bool}
  Feeds{j: Nat, item: M.Item}
  Sells{}
  Opens{j: Nat, side: Bool}
  Mouth{j: Nat}
  Into{j: Nat, item: M.Item}

def passes(q: Test, +e: Mo.Door) -> Bool:
  match q:
    case Melts{xs, item}:
      D.dead(item, e) || (is_oven(part_in(e)) && melt_at(xs, door_to(e)))
    case Drops{out, g, quick, side}:
      D.dead(M.Silicon{}, e) || (B.is_place(door_to(e), out) && fits(g, quick, side, door_way(e)))
    case Feeds{j, item}:
      D.dead(item, e) || (B.is_place(door_to(e), j) && behind(door_way(e)))
    case Sells{}:
      is_sink(part_in(e))
    case Opens{j, side}:
      B.is_place(door_to(e), j) && ready(side, door_way(e))
    case Mouth{j}:
      B.is_place(door_to(e), j) && is_oven(part_in(e))
    case Into{j, item}:
      B.is_place(door_to(e), j) && is_oven(part_in(e))

def every(+q: Test, es: +List<Mo.Door>) -> Bool:
  match es:
    case Nil{}:
      True{}
    case Con{+e, r}:
      passes(q, e) && every(q, r)

def some(+q: Test, es: +List<Mo.Door>) -> Bool:
  match es:
    case Nil{}:
      False{}
    case Con{+e, r}:
      passes(q, e) || some(q, r)

# ---- The bare print shows the same ends ----

def dead_bare(p: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +item: M.Item) -> {D.dead_part(D.bare_may(p), dir, f, item) == D.dead_part(p, dir, f, item) : Bool}:
  match p:
    case None{}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Track{y0, y1, y2, y3, y4}}:
      {==}
    case Some{B.Oven{y0, y1, y2, y3}}:
      {==}
    case Some{B.Hub{y0}}:
      {==}
    case Some{B.Cross{y0}}:
      {==}
    case Some{B.Span{y0, y1, y2, y3, y4}}:
      {==}
    case Some{B.Lifter{y0, y1, y2}}:
      {==}
    case Some{B.Stack{y0, y1, y2}}:
      {==}
    case Some{B.Gate{y0, y1, y2}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def oven_bare(p: Maybe<&2, B.Part>) -> {is_oven(D.bare_may(p)) == is_oven(p) : Bool}:
  match p:
    case None{}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Track{y0, y1, y2, y3, y4}}:
      {==}
    case Some{B.Oven{y0, y1, y2, y3}}:
      {==}
    case Some{B.Hub{y0}}:
      {==}
    case Some{B.Cross{y0}}:
      {==}
    case Some{B.Span{y0, y1, y2, y3, y4}}:
      {==}
    case Some{B.Lifter{y0, y1, y2}}:
      {==}
    case Some{B.Stack{y0, y1, y2}}:
      {==}
    case Some{B.Gate{y0, y1, y2}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def sink_bare(p: Maybe<&2, B.Part>) -> {is_sink(D.bare_may(p)) == is_sink(p) : Bool}:
  match p:
    case None{}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Track{y0, y1, y2, y3, y4}}:
      {==}
    case Some{B.Oven{y0, y1, y2, y3}}:
      {==}
    case Some{B.Hub{y0}}:
      {==}
    case Some{B.Cross{y0}}:
      {==}
    case Some{B.Span{y0, y1, y2, y3, y4}}:
      {==}
    case Some{B.Lifter{y0, y1, y2}}:
      {==}
    case Some{B.Stack{y0, y1, y2}}:
      {==}
    case Some{B.Gate{y0, y1, y2}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def way_bare(+to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, p: Maybe<&2, B.Part>) -> {door_way(Mo.Door{to, dir, f, D.bare_may(p)}) == door_way(Mo.Door{to, dir, f, p}) : Maybe<&2, Bool>}:
  match p:
    case None{}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Track{y0, y1, y2, y3, y4}}:
      {==}
    case Some{B.Oven{y0, y1, y2, y3}}:
      {==}
    case Some{B.Hub{y0}}:
      {==}
    case Some{B.Cross{y0}}:
      {==}
    case Some{B.Span{y0, y1, y2, y3, y4}}:
      {==}
    case Some{B.Lifter{y0, y1, y2}}:
      {==}
    case Some{B.Stack{y0, y1, y2}}:
      {==}
    case Some{B.Gate{y0, y1, y2}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def pass_bare(q: Test, e: Mo.Door) -> {passes(q, D.bare_door(e)) == passes(q, e) : Bool}:
  match q e:
    case Melts{+xs, +item} Mo.Door{+to, +dir, +f, +p}:
      %Equal.sym(Bool, D.dead_part(D.bare_may(p), dir, f, item), D.dead_part(p, dir, f, item), dead_bare(p, dir, f, item)) :
        {Bool.or(_, is_oven(D.bare_may(p)) && melt_at(xs, to)) == passes(Melts{xs, item}, Mo.Door{to, dir, f, p}) : Bool}
      %Equal.sym(Bool, is_oven(D.bare_may(p)), is_oven(p), oven_bare(p)) :
        {Bool.or(D.dead_part(p, dir, f, item), _ && melt_at(xs, to)) == passes(Melts{xs, item}, Mo.Door{to, dir, f, p}) : Bool}
      {==}
    case Drops{+out, +g, +quick, +side} Mo.Door{+to, +dir, +f, +p}:
      %Equal.sym(Bool, D.dead_part(D.bare_may(p), dir, f, M.Silicon{}), D.dead_part(p, dir, f, M.Silicon{}), dead_bare(p, dir, f, M.Silicon{})) :
        {Bool.or(_, B.is_place(to, out) && fits(g, quick, side, door_way(Mo.Door{to, dir, f, D.bare_may(p)}))) == passes(Drops{out, g, quick, side}, Mo.Door{to, dir, f, p}) : Bool}
      %Equal.sym(Maybe<&2, Bool>, door_way(Mo.Door{to, dir, f, D.bare_may(p)}), door_way(Mo.Door{to, dir, f, p}), way_bare(to, dir, f, p)) :
        {Bool.or(D.dead_part(p, dir, f, M.Silicon{}), B.is_place(to, out) && fits(g, quick, side, _)) == passes(Drops{out, g, quick, side}, Mo.Door{to, dir, f, p}) : Bool}
      {==}
    case Feeds{+j, +item} Mo.Door{+to, +dir, +f, +p}:
      %Equal.sym(Bool, D.dead_part(D.bare_may(p), dir, f, item), D.dead_part(p, dir, f, item), dead_bare(p, dir, f, item)) :
        {Bool.or(_, B.is_place(to, j) && behind(door_way(Mo.Door{to, dir, f, D.bare_may(p)}))) == passes(Feeds{j, item}, Mo.Door{to, dir, f, p}) : Bool}
      %Equal.sym(Maybe<&2, Bool>, door_way(Mo.Door{to, dir, f, D.bare_may(p)}), door_way(Mo.Door{to, dir, f, p}), way_bare(to, dir, f, p)) :
        {Bool.or(D.dead_part(p, dir, f, item), B.is_place(to, j) && behind(_)) == passes(Feeds{j, item}, Mo.Door{to, dir, f, p}) : Bool}
      {==}
    case Sells{} Mo.Door{+to, +dir, +f, +p}:
      sink_bare(p)
    case Opens{+j, +side} Mo.Door{+to, +dir, +f, +p}:
      %Equal.sym(Maybe<&2, Bool>, door_way(Mo.Door{to, dir, f, D.bare_may(p)}), door_way(Mo.Door{to, dir, f, p}), way_bare(to, dir, f, p)) :
        {B.is_place(to, j) && ready(side, _) == passes(Opens{j, side}, Mo.Door{to, dir, f, p}) : Bool}
      {==}
    case Mouth{+j} Mo.Door{+to, +dir, +f, +p}:
      %Equal.sym(Bool, is_oven(D.bare_may(p)), is_oven(p), oven_bare(p)) : {B.is_place(to, j) && _ == passes(Mouth{j}, Mo.Door{to, dir, f, p}) : Bool}
      {==}
    case Into{+j, +item} Mo.Door{+to, +dir, +f, +p}:
      %Equal.sym(Bool, is_oven(D.bare_may(p)), is_oven(p), oven_bare(p)) : {B.is_place(to, j) && _ == passes(Into{j, item}, Mo.Door{to, dir, f, p}) : Bool}
      {==}

def every_bare(+q: Test, es: +List<Mo.Door>) -> {every(q, D.bare_doors(es)) == every(q, es) : Bool}:
  match es:
    case Nil{}:
      {==}
    case Con{+e, +r}:
      %Equal.sym(Bool, passes(q, D.bare_door(e)), passes(q, e), pass_bare(q, e)) : {_ && every(q, D.bare_doors(r)) == passes(q, e) && every(q, r) : Bool}
      %Equal.sym(Bool, every(q, D.bare_doors(r)), every(q, r), every_bare(q, r)) : {passes(q, e) && _ == passes(q, e) && every(q, r) : Bool}
      {==}

def some_bare(+q: Test, es: +List<Mo.Door>) -> {some(q, D.bare_doors(es)) == some(q, es) : Bool}:
  match es:
    case Nil{}:
      {==}
    case Con{+e, +r}:
      %Equal.sym(Bool, passes(q, D.bare_door(e)), passes(q, e), pass_bare(q, e)) : {_ || some(q, D.bare_doors(r)) == passes(q, e) || some(q, r) : Bool}
      %Equal.sym(Bool, some(q, D.bare_doors(r)), some(q, r), some_bare(q, r)) : {passes(q, e) || _ == passes(q, e) || some(q, r) : Bool}
      {==}

# An end in the list passes.
def every_in(+q: Test, es: +List<Mo.Door>, +e: Mo.Door, +h: M.Yes(every(q, es)), i: Mo.In(e, es)) -> M.Yes(passes(q, e)):
  match es:
    case Nil{}:
      Empty.absurd(M.Yes(passes(q, e)), i)
    case Con{+x, +r}:
      match i:
        case Inl{y}:
          %y : M.Yes(passes(q, _))
          M.left(passes(q, x), every(q, r), h)
        case Inr{j}:
          every_in(q, r, e, M.right(passes(q, x), every(q, r), h), j)

def or_no_l(a: Bool, b: Bool, h: M.No(a || b)) -> M.No(a):
  match a b:
    case True{} y:
      Empty.absurd(M.No(True{}), A.true_false(h))
    case False{} y:
      {==}

def or_no_r(a: Bool, +b: Bool, h: M.No(a || b)) -> M.No(b):
  match a:
    case True{}:
      Empty.absurd(M.No(b), A.true_false(h))
    case False{}:
      h

# If nothing in the list takes the item, an end that passes doesn't.
def Refuses(+q: Test, +cells: +List<B.Cell>, +item: M.Item) -> Data:
  Sigma<&2, &2, Mo.Door, +e => M.Both(M.Yes(passes(q, e)), M.No(Mo.takes(cells, item, e)))>

def some_go(b: Bool, +q: Test, +x: Mo.Door, +cells: +List<B.Cell>, +item: M.Item, -More: Bool, +is0: {passes(q, x) == b : Bool}, +no: M.No(Mo.takes(cells, item, x)), +h: M.Yes(b || More), next: M.Yes(More) -> Refuses(q, cells, item)) -> Refuses(q, cells, item):
  match b:
    case True{}:
      (x, (is0, no))
    case False{}:
      next(h)

law some_shut:
  for es: +List<Mo.Door>
  for +q: Test
  for +cells: +List<B.Cell>
  for +item: M.Item
  for +h: M.Yes(some(q, es))
  for +no: M.No(Mo.any(es, cells, item))
  Refuses(q, cells, item)

def some_shut(es, q, cells, item, h, no):
  match es:
    case Nil{}:
      Empty.absurd(Refuses(q, cells, item), M.clash(h))
    case Con{+x, +r}:
      some_go(passes(q, x), q, x, cells, item, some(q, r), {==}, or_no_l(Mo.takes(cells, item, x), Mo.any(r, cells, item), no), h,
        m => some_shut(r, q, cells, item, m, or_no_r(Mo.takes(cells, item, x), Mo.any(r, cells, item), no)))

# How the first block of a line is met: a belt, quick or not, or a phase
# conveyor whose end is the block far.
type Lip is Data:
  Onto{quick: Bool}
  Thru{far: Nat}

# The block that holds the line's credit.
def holder(j: Nat, l: Lip) -> Nat:
  match l:
    case Onto{quick}:
      j
    case Thru{far}:
      far

# A phase conveyor that takes items going to dir.
def opens_up(p: Maybe<&2, B.Part>, dir: Game.Rot) -> Bool:
  match p:
    case Some{B.Span{phase, pw, to, open, near}}:
      B.not_ahead(to, dir)
    case o:
      False{}

# ---- The plan ----

type Ways is Data:
  Ways{ws: +List<B.Way>}

# How a feed hands its items over.
type Gate is Data:
  Gate{entry: Maybe<&2, Nat>, dir: Game.Rot, back: Nat, head: Nat, lip: Lip}

# bare: the bare print. near: the neighbours in placement order. kinds: what
# every block is for, as an empty spot. outs: the outlets. k: the smelters.
type Plan is Data:
  Plan{bare: +List<B.Part>, near: +List<Ways>, kinds: +List<Sp.Spot>, outs: +List<Nat>, coal: Gate, sand: Gate, k: Nat}

def p_bare(p: Plan) -> +List<B.Part>:
  match p:
    case Plan{bare, near, kinds, outs, coal, sand, k}:
      bare

def p_near(p: Plan) -> +List<Ways>:
  match p:
    case Plan{bare, near, kinds, outs, coal, sand, k}:
      near

def p_kinds(p: Plan) -> +List<Sp.Spot>:
  match p:
    case Plan{bare, near, kinds, outs, coal, sand, k}:
      kinds

def p_outs(p: Plan) -> +List<Nat>:
  match p:
    case Plan{bare, near, kinds, outs, coal, sand, k}:
      outs

def p_k(p: Plan) -> Nat:
  match p:
    case Plan{bare, near, kinds, outs, coal, sand, k}:
      k

def p_gate(p: Plan, item: M.Item) -> Gate:
  match p item:
    case Plan{bare, near, kinds, outs, coal, sand, k} M.Coal{}:
      coal
    case Plan{bare, near, kinds, outs, coal, sand, k} o:
      sand

def g_entry(g: Gate) -> Maybe<&2, Nat>:
  match g:
    case Gate{entry, dir, back, head, lip}:
      entry

def g_dir(g: Gate) -> Game.Rot:
  match g:
    case Gate{entry, dir, back, head, lip}:
      dir

def g_back(g: Gate) -> Nat:
  match g:
    case Gate{entry, dir, back, head, lip}:
      back

def g_head(g: Gate) -> Nat:
  match g:
    case Gate{entry, dir, back, head, lip}:
      head

def g_lip(g: Gate) -> Lip:
  match g:
    case Gate{entry, dir, back, head, lip}:
      lip

# A spot without what changes.
def kind(x: Sp.Spot) -> Sp.Spot:
  match x:
    case Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      Sp.Melt{False{}, False{}, out, g, 0n, 0n, 0n, 0n, 0n}
    case Sp.Head{fresh, item, quick, due, h}:
      Sp.Head{False{}, item, quick, Dr.D0{}, 0n}
    case Sp.Drain{fresh, quick, side, due, s}:
      Sp.Drain{False{}, quick, side, Dr.D0{}, 0n}
    case Sp.Link{fresh, item, n, odd, had, far}:
      Sp.Link{False{}, item, 0n, False{}, False{}, far}
    case Sp.Tail{fresh, item, n, r, h, from}:
      Sp.Tail{False{}, item, 0n, 0n, 0n, from}
    case Sp.Idle{fresh}:
      Sp.Idle{False{}}
    case Sp.Rest{}:
      Sp.Rest{}

def kinds_of(xs: +List<Sp.Spot>) -> +List<Sp.Spot>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      kind(x) <> kinds_of(r)

def ways_of(w: Maybe<&2, Ways>) -> +List<B.Way>:
  match w:
    case None{}:
      Nil{}
    case Some{Ways{ws}}:
      ws

# The item a test is about, silicon if it names none.
def about(q: Test) -> M.Item:
  match q:
    case Melts{xs, item}:
      item
    case Feeds{j, item}:
      item
    case Into{j, item}:
      item
    case o:
      M.Silicon{}

# Where an item of the block i ends that it offers to a neighbour.
def beyond(+ps: +List<B.Part>, +i: Nat, item: M.Item, w: B.Way) -> +List<Mo.Door>:
  match w:
    case B.Way{to, +dir}:
      D.ends(ps, Some{to}, dir, B.plain(i), item)

def all_ways(ws: +List<B.Way>, +q: Test, +ps: +List<B.Part>, +i: Nat) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{w, r}:
      every(q, beyond(ps, i, about(q), w)) && all_ways(r, q, ps, i)

def some_way(ws: +List<B.Way>, +q: Test, +ps: +List<B.Part>, +i: Nat) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{w, r}:
      some(q, beyond(ps, i, about(q), w)) || some_way(r, q, ps, i)

def on_belt(i: Nat) -> B.From:
  B.From{i, True{}, False{}, False{}, False{}, False{}}

# Where the items of the belt i end.
def leaves(+ps: +List<B.Part>, +i: Nat, p: B.Part, +item: M.Item) -> +List<Mo.Door>:
  match p:
    case B.Track{speed, armored, +rot, +front, aligned}:
      D.ends(ps, front, rot, on_belt(i), item)
    case o:
      Nil{}

def or_fixed(p: Maybe<&2, B.Part>) -> B.Part:
  match p:
    case None{}:
      B.Fixed{}
    case Some{x}:
      x

def quick_at(x: Maybe<&2, Sp.Spot>) -> Bool:
  match x:
    case Some{Sp.Drain{fresh, quick, side, due, s}}:
      quick
    case o:
      False{}

def side_at(x: Maybe<&2, Sp.Spot>) -> Bool:
  match x:
    case Some{Sp.Drain{fresh, quick, side, due, s}}:
      side
    case o:
      False{}

def is_drain(x: Maybe<&2, Sp.Spot>) -> Bool:
  match x:
    case Some{Sp.Drain{fresh, quick, side, due, s}}:
      True{}
    case o:
      False{}

# Every smelter has an end of its own in the list.
def reaches(xs: +List<Sp.Spot>, +k: Nat, +es: +List<Mo.Door>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      (Bool.not(is_melt(Some{x})) || some(Mouth{k}, es)) && reaches(r, 1n+k, es)

# The same beyond the neighbours of the block i.
def reaches_by(xs: +List<Sp.Spot>, +k: Nat, +ws: +List<B.Way>, +ps: +List<B.Part>, +i: Nat, +item: M.Item) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      (Bool.not(is_melt(Some{x})) || some_way(ws, Into{k, item}, ps, i)) && reaches_by(r, 1n+k, ws, ps, i, item)

def is_link(x: Maybe<&2, Sp.Spot>) -> Bool:
  match x:
    case Some{Sp.Link{fresh, item, n, odd, had, far}}:
      True{}
    case o:
      False{}

# Whether the item comes in through a phase conveyor.
def by_link(+p: Plan, +item: M.Item) -> Bool:
  is_link(List.get(&2, Sp.Spot, p_kinds(p), g_head(p_gate(p, item))))

# How many items a line holds with the credit.
def room_for(link: Bool) -> Nat:
  match link:
    case True{}:
      25n
    case False{}:
      8n

# The least a line and the smelters hold of an item when no smelter lacks it, in steps.
def brim(+k: Nat, +item: M.Item, +link: Bool) -> Nat:
  +w = {Sp.worth(item) : Nat}
  1n+Nat.add(Nat.mul(Nat.sub(k, 1n), Nat.add(Nat.mul(10n, w), 40n)), Nat.add(Nat.add(Nat.mul(Nat.sub(Sp.need(item), 1n), w), 40n), Nat.mul(room_for(link), w)))

# The numbers of a line whose head is a belt.
def line_ok(+k: Nat, +item: M.Item, +quick: Bool) -> Bool:
  +w = {Sp.worth(item) : Nat}
  +c = {Sp.apart(quick) : Nat}
  +j = {Sp.whole(quick) : Nat}
  +z = {Sp.room(quick, False{}) : Nat}
  (Nat.is_le(Nat.mul(c, k), Nat.mul(1n, w)) && Nat.is_le(Nat.mul(Nat.sub(1n+j, z), k), Nat.mul(1n, w))) &&
    (Nat.is_le(Nat.mul(Nat.sub(1n+Nat.add(Nat.add(j, c), c), z), k), Nat.mul(4n, w)) &&
      (Nat.is_le(Nat.add(brim(k, item, False{}), Nat.mul(Nat.sub(j, z), k)), Nat.add(Nat.mul(Nat.mul(10n, w), k), Nat.mul(7n, w))) &&
        Nat.is_le(Nat.add(brim(k, item, False{}), Nat.mul(Nat.sub(Nat.add(j, c), z), k)), Nat.add(Nat.mul(Nat.mul(10n, w), k), Nat.mul(8n, w)))))

# The numbers of a line whose head is a phase conveyor.
def link_ok(+k: Nat, +item: M.Item) -> Bool:
  +w = {Sp.worth(item) : Nat}
  Nat.is_le(Nat.mul(4n, k), w) && Nat.is_le(Nat.add(brim(k, item, True{}), Nat.mul(3n, k)), Nat.add(Nat.mul(Nat.mul(10n, w), k), Nat.mul(25n, w)))

def is_belt(p: B.Part, +quick: Bool) -> Bool:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      U32.is_eq(speed, Sp.speed(quick)) && Bool.not(aligned)
    case o:
      False{}

def is_run(p: B.Part) -> Bool:
  match p:
    case B.Oven{powered, gain, full, near}:
      powered
    case o:
      False{}

def is_con(es: +List<Mo.Door>) -> Bool:
  match es:
    case Nil{}:
      False{}
    case Con{e, r}:
      True{}

# An unlinked phase conveyor that a link reaches from the south.
def is_exit(b: B.Part) -> Bool:
  match b:
    case B.Span{True{}, powered, None{}, B.Sides{True{}, True{}, True{}, False{}}, near}:
      True{}
    case o:
      False{}

# A powered phase conveyor that is linked to the block far.
def is_link_to(b: B.Part, far: Nat) -> Bool:
  match b:
    case B.Span{True{}, True{}, Some{B.Way{to, dir}}, open, near}:
      Nat.is_eq(to, far)
    case o:
      False{}

# The numbers of the line that starts at a first block of this kind.
def lip_ok(+k: Nat, +item: M.Item, lip: Lip) -> Bool:
  match lip:
    case Onto{+quick}:
      line_ok(k, item, quick)
    case Thru{far}:
      link_ok(k, item)

# The inlet gives the item to the block j and to no other. Before a phase
# conveyor it has to stand itself.
def Gives(+parts: +List<B.Part>, +entry: Maybe<&2, Nat>, +j: Nat, +item: M.Item, lip: Lip, +dir: Game.Rot, +back: Nat) -> Data:
  match lip:
    case Onto{quick}:
      M.Both(M.Yes(every(Feeds{j, item}, Mo.outs(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), item))),
        M.Yes(some(Opens{j, False{}}, Mo.outs(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), item))))
    case Thru{far}:
      M.Both({entry == Some{j} : Maybe<&2, Nat>}, M.Yes(opens_up(B.part_at(parts, Some{j}), dir)))
