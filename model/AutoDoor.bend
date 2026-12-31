import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo

# Where items end in a print, whatever the timing and the order of neighbours.
# A bare print has no clock and no list of neighbours, so it is the same for
# all of them; the ends of an item in the print are those in the bare one
# (outs_bare). A dead end takes nothing, whatever the cells hold (dead_shut).

# ---- The bare print ----

def bare(p: B.Part) -> B.Part:
  match p:
    case B.Oven{powered, gain, full, near}:
      B.Oven{powered, 0, 0, Nil{}}
    case B.Span{phase, powered, to, open, near}:
      B.Span{phase, powered, to, open, Nil{}}
    case o:
      o

def bare_may(p: Maybe<&2, B.Part>) -> Maybe<&2, B.Part>:
  match p:
    case None{}:
      None{}
    case Some{x}:
      Some{bare(x)}

def bare_all(ps: +List<B.Part>) -> +List<B.Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      bare(p) <> bare_all(r)

def bare_door(e: Mo.Door) -> Mo.Door:
  match e:
    case Mo.Door{to, dir, f, part}:
      Mo.Door{to, dir, f, bare_may(part)}

def bare_doors(es: +List<Mo.Door>) -> +List<Mo.Door>:
  match es:
    case Nil{}:
      Nil{}
    case Con{e, r}:
      bare_door(e) <> bare_doors(r)

def bare_get(ps: +List<B.Part>, k: Nat) -> {List.get(&2, B.Part, bare_all(ps), k) == bare_may(List.get(&2, B.Part, ps, k)) : Maybe<&2, B.Part>}:
  match ps k:
    case Nil{} k:
      {==}
    case Con{+p, +r} 0n:
      {==}
    case Con{+p, +r} 1n+j:
      bare_get(r, j)

def bare_at(+ps: +List<B.Part>, i: Maybe<&2, Nat>) -> {B.part_at(bare_all(ps), i) == bare_may(B.part_at(ps, i)) : Maybe<&2, B.Part>}:
  match i:
    case None{}:
      {==}
    case Some{+k}:
      bare_get(ps, k)

def bare_append(es: +List<Mo.Door>, +fs: +List<Mo.Door>) ->
    {bare_doors(List.append(&2, Mo.Door, es, fs)) == List.append(&2, Mo.Door, bare_doors(es), bare_doors(fs)) : +List<Mo.Door>}:
  match es:
    case Nil{}:
      {==}
    case Con{+e, +r}:
      Equal.cong(+List<Mo.Door>, +List<Mo.Door>, x => bare_door(e) <> x, bare_doors(List.append(&2, Mo.Door, r, fs)), List.append(&2, Mo.Door, bare_doors(r), bare_doors(fs)), bare_append(r, fs))

def bare_three(+f: +List<Mo.Door>, +r: +List<Mo.Door>, +l: +List<Mo.Door>) ->
    {bare_doors(List.append(&2, Mo.Door, f, List.append(&2, Mo.Door, r, l))) == List.append(&2, Mo.Door, bare_doors(f), List.append(&2, Mo.Door, bare_doors(r), bare_doors(l))) : +List<Mo.Door>}:
  %bare_append(r, l) : {bare_doors(List.append(&2, Mo.Door, f, List.append(&2, Mo.Door, r, l))) == List.append(&2, Mo.Door, bare_doors(f), _) : +List<Mo.Door>}
  bare_append(f, List.append(&2, Mo.Door, r, l))

def bare_through(third: Bool, kind: B.Valve, straight: Bool, +f: +List<Mo.Door>, +r: +List<Mo.Door>, +l: +List<Mo.Door>) ->
    {bare_doors(Mo.through(third, kind, straight, f, r, l)) == Mo.through(third, kind, straight, bare_doors(f), bare_doors(r), bare_doors(l)) : +List<Mo.Door>}:
  match third kind straight:
    case True{} k s:
      {==}
    case False{} B.Over{} s:
      bare_three(f, r, l)
    case False{} B.Under{} s:
      bare_three(f, r, l)
    case False{} B.Sort{} True{}:
      {==}
    case False{} B.Sort{} False{}:
      bare_append(r, l)
    case False{} B.Invert{} True{}:
      {==}
    case False{} B.Invert{} False{}:
      bare_append(r, l)

def through_same(+third: Bool, +kind: B.Valve, +straight: Bool, +a: +List<Mo.Door>, +b: +List<Mo.Door>, +c: +List<Mo.Door>, +x: +List<Mo.Door>, +y: +List<Mo.Door>, +z: +List<Mo.Door>,
  e: {a == x : +List<Mo.Door>}, f: {b == y : +List<Mo.Door>}, g: {c == z : +List<Mo.Door>}) ->
    {Mo.through(third, kind, straight, a, b, c) == Mo.through(third, kind, straight, x, y, z) : +List<Mo.Door>}:
  %e : {Mo.through(third, kind, straight, a, b, c) == Mo.through(third, kind, straight, _, y, z) : +List<Mo.Door>}
  %f : {Mo.through(third, kind, straight, a, b, c) == Mo.through(third, kind, straight, a, _, z) : +List<Mo.Door>}
  %g : {Mo.through(third, kind, straight, a, b, c) == Mo.through(third, kind, straight, a, b, _) : +List<Mo.Door>}
  {==}

law outs_bare:
  for fuel: Nat
  for part: Maybe<&2, B.Part>
  for +ps: +List<B.Part>
  for +me: Maybe<&2, Nat>
  for +dir: Game.Rot
  for +f: B.From
  for +item: M.Item
  {bare_doors(Mo.outs(fuel, ps, me, part, dir, f, item)) == Mo.outs(fuel, bare_all(ps), me, bare_may(part), dir, f, item) : +List<Mo.Door>}

# The same with the part looked up in the bare print.
def outs_look(+n: Nat, +ps: +List<B.Part>, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  h: {bare_doors(Mo.outs(n, ps, me, B.part_at(ps, me), dir, f, item)) == Mo.outs(n, bare_all(ps), me, bare_may(B.part_at(ps, me)), dir, f, item) : +List<Mo.Door>}) ->
    {bare_doors(Mo.outs(n, ps, me, B.part_at(ps, me), dir, f, item)) == Mo.outs(n, bare_all(ps), me, B.part_at(bare_all(ps), me), dir, f, item) : +List<Mo.Door>}:
  %Equal.sym(Maybe<&2, B.Part>, B.part_at(bare_all(ps), me), bare_may(B.part_at(ps, me)), bare_at(ps, me)) :
    {bare_doors(Mo.outs(n, ps, me, B.part_at(ps, me), dir, f, item)) == Mo.outs(n, bare_all(ps), me, _, dir, f, item) : +List<Mo.Door>}
  h

def outs_bare(fuel, part, ps, me, dir, f, item):
  match fuel part:
    case 0n p:
      {==}
    case 1n++n Some{B.Gate{+kind, +set, +near}}:
      +up = {B.onward(me, kind, f) : B.From}
      +a = {B.pick4(near, dir) : Maybe<&2, Nat>}
      +b = {B.pick4(near, B.right(dir)) : Maybe<&2, Nat>}
      +c = {B.pick4(near, B.left(dir)) : Maybe<&2, Nat>}
      Equal.trans(+List<Mo.Door>, bare_doors(Mo.through(B.third_of(f), kind, B.straight(kind, set, item),
          Mo.outs(n, ps, a, B.part_at(ps, a), dir, up, item), Mo.outs(n, ps, b, B.part_at(ps, b), B.right(dir), up, item), Mo.outs(n, ps, c, B.part_at(ps, c), B.left(dir), up, item))),
        Mo.through(B.third_of(f), kind, B.straight(kind, set, item),
          bare_doors(Mo.outs(n, ps, a, B.part_at(ps, a), dir, up, item)), bare_doors(Mo.outs(n, ps, b, B.part_at(ps, b), B.right(dir), up, item)), bare_doors(Mo.outs(n, ps, c, B.part_at(ps, c), B.left(dir), up, item))),
        Mo.through(B.third_of(f), kind, B.straight(kind, set, item),
          Mo.outs(n, bare_all(ps), a, B.part_at(bare_all(ps), a), dir, up, item), Mo.outs(n, bare_all(ps), b, B.part_at(bare_all(ps), b), B.right(dir), up, item), Mo.outs(n, bare_all(ps), c, B.part_at(bare_all(ps), c), B.left(dir), up, item)),
        bare_through(B.third_of(f), kind, B.straight(kind, set, item),
          Mo.outs(n, ps, a, B.part_at(ps, a), dir, up, item), Mo.outs(n, ps, b, B.part_at(ps, b), B.right(dir), up, item), Mo.outs(n, ps, c, B.part_at(ps, c), B.left(dir), up, item)),
        through_same(B.third_of(f), kind, B.straight(kind, set, item),
          bare_doors(Mo.outs(n, ps, a, B.part_at(ps, a), dir, up, item)), bare_doors(Mo.outs(n, ps, b, B.part_at(ps, b), B.right(dir), up, item)), bare_doors(Mo.outs(n, ps, c, B.part_at(ps, c), B.left(dir), up, item)),
          Mo.outs(n, bare_all(ps), a, B.part_at(bare_all(ps), a), dir, up, item), Mo.outs(n, bare_all(ps), b, B.part_at(bare_all(ps), b), B.right(dir), up, item), Mo.outs(n, bare_all(ps), c, B.part_at(bare_all(ps), c), B.left(dir), up, item),
          outs_look(n, ps, a, dir, up, item, outs_bare(n, B.part_at(ps, a), ps, a, dir, up, item)),
          outs_look(n, ps, b, B.right(dir), up, item, outs_bare(n, B.part_at(ps, b), ps, b, B.right(dir), up, item)),
          outs_look(n, ps, c, B.left(dir), up, item, outs_bare(n, B.part_at(ps, c), ps, c, B.left(dir), up, item))))
    case 1n+n None{}:
      {==}
    case 1n+n Some{B.Sink{}}:
      {==}
    case 1n+n Some{B.Track{y0, y1, y2, y3, y4}}:
      {==}
    case 1n+n Some{B.Oven{y0, y1, y2, y3}}:
      {==}
    case 1n+n Some{B.Hub{y0}}:
      {==}
    case 1n+n Some{B.Cross{y0}}:
      {==}
    case 1n+n Some{B.Span{y0, y1, y2, y3, y4}}:
      {==}
    case 1n+n Some{B.Lifter{y0, y1, y2}}:
      {==}
    case 1n+n Some{B.Stack{y0, y1, y2}}:
      {==}
    case 1n+n Some{B.Fixed{}}:
      {==}

# Where an item ends that is given to block `me`, read off the bare print.
def ends(+ps: +List<B.Part>, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item) -> +List<Mo.Door>:
  Mo.outs(3n, ps, me, B.part_at(ps, me), dir, f, item)

def ends_bare(+ps: +List<B.Part>, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item) ->
    {bare_doors(ends(ps, me, dir, f, item)) == ends(bare_all(ps), me, dir, f, item) : +List<Mo.Door>}:
  outs_look(3n, ps, me, dir, f, item, outs_bare(3n, B.part_at(ps, me), ps, me, dir, f, item))

# ---- Dead ends ----

# How an item gets onto a belt: None if never, else whether from the side.
def way_in(e: M.Exit, armored: Bool, belt: Bool) -> Maybe<&2, Bool>:
  match e:
    case M.Into{k, side}:
      match side:
        case False{}:
          Some{False{}}
        case True{}:
          match armored:
            case False{}:
              Some{True{}}
            case True{}:
              match belt:
                case True{}:
                  Some{True{}}
                case False{}:
                  None{}
    case o:
      None{}

def none_in(x: Maybe<&2, Bool>) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{s}:
      False{}

def no_link(to: Maybe<&2, B.Way>) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{w}:
      False{}

def is_silicon(i: M.Item) -> Bool:
  match i:
    case M.Silicon{}:
      True{}
    case o:
      False{}

def dead_part(part: Maybe<&2, B.Part>, dir: Game.Rot, f: B.From, item: M.Item) -> Bool:
  match part:
    case None{}:
      True{}
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      none_in(way_in(M.meet(0n, dir, rot), armored, B.belt_of(f)))
    case Some{B.Oven{powered, gain, full, near}}:
      is_silicon(item)
    case Some{B.Span{phase, powered, to, open, near}}:
      no_link(to) && Bool.not(B.link_of(f))
    case Some{B.Fixed{}}:
      True{}
    case o:
      False{}

def dead(item: M.Item, e: Mo.Door) -> Bool:
  match e:
    case Mo.Door{to, dir, f, part}:
      dead_part(part, dir, f, item)

def never(a: Bool, +load: M.Load, +item: M.Item, +low: U32) -> {B.belt_in(a && False{}, load, item, M.middle(), low) == None{} : Maybe<&2, B.Cell>}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def no_belt(e: M.Exit, armored: Bool, belt: Bool, +load: M.Load, +item: M.Item, +low: U32, h: M.Yes(none_in(way_in(e, armored, belt)))) ->
    {B.belt_take(e, armored, belt, load, item, low) == None{} : Maybe<&2, B.Cell>}:
  match e armored belt:
    case M.Wall{} a b:
      {==}
    case M.Sink{} a b:
      {==}
    case M.Into{k, False{}} a b:
      Empty.absurd({B.belt_take(M.Into{k, False{}}, a, b, load, item, low) == None{} : Maybe<&2, B.Cell>}, M.clash(h))
    case M.Into{k, True{}} False{} b:
      Empty.absurd({B.belt_take(M.Into{k, True{}}, False{}, b, load, item, low) == None{} : Maybe<&2, B.Cell>}, M.clash(h))
    case M.Into{k, True{}} True{} True{}:
      Empty.absurd({B.belt_take(M.Into{k, True{}}, True{}, True{}, load, item, low) == None{} : Maybe<&2, B.Cell>}, M.clash(h))
    case M.Into{k, True{}} True{} False{}:
      never(M.open(low, True{}), load, item, low)

def no_silicon(+coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, item: M.Item, h: M.Yes(is_silicon(item))) ->
    {B.oven_take(coal, sand, made, p, turn, item) == None{} : Maybe<&2, B.Cell>}:
  match item:
    case M.Silicon{}:
      {==}
    case M.Coal{}:
      Empty.absurd({B.oven_take(coal, sand, made, p, turn, M.Coal{}) == None{} : Maybe<&2, B.Cell>}, M.clash(h))
    case M.Sand{}:
      Empty.absurd({B.oven_take(coal, sand, made, p, turn, M.Sand{}) == None{} : Maybe<&2, B.Cell>}, M.clash(h))

def guard_no(a: Bool, +c: B.Cell) -> {B.guard(a && False{}, c) == None{} : Maybe<&2, B.Cell>}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def no_span(to: Maybe<&2, B.Way>, f: B.From, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +dir: Game.Rot, +item: M.Item,
  h: M.Yes(no_link(to) && Bool.not(B.link_of(f)))) -> {B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item) == None{} : Maybe<&2, B.Cell>}:
  match to f:
    case Some{+w} +g:
      Empty.absurd({B.span_take(Some{w}, sand, coal, silicon, take, turn, buffer, count, had, dir, g, item) == None{} : Maybe<&2, B.Cell>}, M.clash(h))
    case None{} B.From{i, b, n, t, o, True{}}:
      Empty.absurd({B.span_take(None{}, sand, coal, silicon, take, turn, buffer, count, had, dir, B.From{i, b, n, t, o, True{}}, item) == None{} : Maybe<&2, B.Cell>}, M.clash(h))
    case None{} B.From{i, b, n, t, o, False{}}:
      guard_no(Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n), B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had))

def shut_none(+c: Maybe<&2, B.Cell>, e: {c == None{} : Maybe<&2, B.Cell>}) -> M.No(B.taken(c)):
  Equal.cong(Maybe<&2, B.Cell>, Bool, x => B.taken(x), c, None{}, e)

law dead_shut:
  for part: Maybe<&2, B.Part>
  for cell: Maybe<&2, B.Cell>
  for +dir: Game.Rot
  for +f: B.From
  for +item: M.Item
  for +h: M.Yes(dead_part(part, dir, f, item))
  M.No(Mo.taker(part, cell, dir, f, item))

def dead_shut(part, cell, dir, f, item, h):
  match part cell:
    case None{} c:
      {==}
    case Some{B.Fixed{}} c:
      {==}
    case Some{B.Track{speed, +armored, +rot, front, aligned}} Some{B.Belt{+load, +low, nap}}:
      shut_none(B.belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low), no_belt(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, h))
    case Some{B.Oven{powered, gain, full, near}} Some{B.Smelt{+coal, +sand, +made, +p, +turn}}:
      shut_none(B.oven_take(coal, sand, made, p, turn, item), no_silicon(coal, sand, made, p, turn, item, h))
    case Some{B.Span{phase, powered, +to, open, near}} Some{B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}}:
      shut_none(B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item), no_span(to, f, sand, coal, silicon, take, turn, buffer, count, had, dir, item, h))
    case Some{B.Sink{}} c:
      Empty.absurd(M.No(True{}), M.clash(h))
    case Some{B.Gate{x0, x1, x2}} c:
      {==}
    case Some{B.Lifter{x0, x1, x2}} c:
      {==}
    case Some{B.Hub{x0}} +c:
      Empty.absurd(M.No(Mo.taker(Some{B.Hub{x0}}, c, dir, f, item)), M.clash(h))
    case Some{B.Cross{+x0}} +c:
      Empty.absurd(M.No(Mo.taker(Some{B.Cross{x0}}, c, dir, f, item)), M.clash(h))
    case Some{B.Stack{+x0, +x1, +x2}} +c:
      Empty.absurd(M.No(Mo.taker(Some{B.Stack{x0, x1, x2}}, c, dir, f, item)), M.clash(h))
    case Some{B.Track{speed, armored, rot, front, aligned}} None{}:
      {==}
    case Some{B.Track{speed, armored, rot, front, aligned}} Some{B.Smelt{u0, u1, u2, u3, u4}}:
      {==}
    case Some{B.Track{speed, armored, rot, front, aligned}} Some{B.Held{u0, u1, u2, u3, u4, u5, u6}}:
      {==}
    case Some{B.Track{speed, armored, rot, front, aligned}} Some{B.Lanes{u0, u1, u2, u3, u4}}:
      {==}
    case Some{B.Track{speed, armored, rot, front, aligned}} Some{B.Stock{u0, u1, u2, u3, u4, u5, u6, u7}}:
      {==}
    case Some{B.Track{speed, armored, rot, front, aligned}} Some{B.Flips{u0, u1, u2, u3}}:
      {==}
    case Some{B.Track{speed, armored, rot, front, aligned}} Some{B.Lift{u0, u1, u2}}:
      {==}
    case Some{B.Track{speed, armored, rot, front, aligned}} Some{B.Tray{u0, u1, u2, u3, u4, u5}}:
      {==}
    case Some{B.Track{speed, armored, rot, front, aligned}} Some{B.Still{}}:
      {==}
    case Some{B.Oven{powered, gain, full, near}} None{}:
      {==}
    case Some{B.Oven{powered, gain, full, near}} Some{B.Belt{u0, u1, u2}}:
      {==}
    case Some{B.Oven{powered, gain, full, near}} Some{B.Held{u0, u1, u2, u3, u4, u5, u6}}:
      {==}
    case Some{B.Oven{powered, gain, full, near}} Some{B.Lanes{u0, u1, u2, u3, u4}}:
      {==}
    case Some{B.Oven{powered, gain, full, near}} Some{B.Stock{u0, u1, u2, u3, u4, u5, u6, u7}}:
      {==}
    case Some{B.Oven{powered, gain, full, near}} Some{B.Flips{u0, u1, u2, u3}}:
      {==}
    case Some{B.Oven{powered, gain, full, near}} Some{B.Lift{u0, u1, u2}}:
      {==}
    case Some{B.Oven{powered, gain, full, near}} Some{B.Tray{u0, u1, u2, u3, u4, u5}}:
      {==}
    case Some{B.Oven{powered, gain, full, near}} Some{B.Still{}}:
      {==}
    case Some{B.Span{phase, powered, to, open, near}} None{}:
      {==}
    case Some{B.Span{phase, powered, to, open, near}} Some{B.Belt{u0, u1, u2}}:
      {==}
    case Some{B.Span{phase, powered, to, open, near}} Some{B.Smelt{u0, u1, u2, u3, u4}}:
      {==}
    case Some{B.Span{phase, powered, to, open, near}} Some{B.Held{u0, u1, u2, u3, u4, u5, u6}}:
      {==}
    case Some{B.Span{phase, powered, to, open, near}} Some{B.Lanes{u0, u1, u2, u3, u4}}:
      {==}
    case Some{B.Span{phase, powered, to, open, near}} Some{B.Flips{u0, u1, u2, u3}}:
      {==}
    case Some{B.Span{phase, powered, to, open, near}} Some{B.Lift{u0, u1, u2}}:
      {==}
    case Some{B.Span{phase, powered, to, open, near}} Some{B.Tray{u0, u1, u2, u3, u4, u5}}:
      {==}
    case Some{B.Span{phase, powered, to, open, near}} Some{B.Still{}}:
      {==}
