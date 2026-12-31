import Base
import ./Arith.bend as A
import ./GenAutoDoor.bend as D
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenMoves.bend as Mo
import ./Machine.bend as M

# A dead end never takes the item, and what every end of a list passes, one of them passes.

# used: what the print says of the item. The maker there must agree if it says that no maker needs it.
def Refuses(used: Bool, cell: Maybe<&2, G.Cell>, +item: Nat) -> Data:
  match used cell:
    case False{} Some{G.Craft{k, held, progress, turn}}:
      M.No(G.needed(G.nth0(G.needs_of(k), item)))
    case _ _:
      Unit

def never(a: Bool, +load: G.Load, +item: Nat, +low: U32) -> {G.belt_in(a && False{}, load, item, M.middle(), low) == None{} : Maybe<&2, G.Cell>}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def no_belt(e: M.Exit, armored: Bool, belt: Bool, +load: G.Load, +item: Nat, +low: U32, h: M.Yes(D.none_in(D.way_in(e, armored, belt)))) ->
    {G.belt_take(e, armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}:
  match e armored belt:
    case M.Wall{} a b:
      {==}
    case M.Sink{} a b:
      {==}
    case M.Into{k, False{}} a b:
      Empty.absurd({G.belt_take(M.Into{k, False{}}, a, b, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(h))
    case M.Into{k, True{}} False{} b:
      Empty.absurd({G.belt_take(M.Into{k, True{}}, False{}, b, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(h))
    case M.Into{k, True{}} True{} True{}:
      Empty.absurd({G.belt_take(M.Into{k, True{}}, True{}, True{}, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(h))
    case M.Into{k, True{}} True{} False{}:
      never(M.open(low, True{}), load, item, low)

def guard_no(a: Bool, +c: G.Cell) -> {G.guard(a && False{}, c) == None{} : Maybe<&2, G.Cell>}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def shut_none(+c: Maybe<&2, G.Cell>, e: {c == None{} : Maybe<&2, G.Cell>}) -> M.No(G.taken(c)):
  Equal.cong(Maybe<&2, G.Cell>, Bool, x => G.taken(x), c, None{}, e)

def no_need(used: Bool, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +item: Nat, +h: M.Yes(Bool.not(used)), +no: Refuses(used, Some{G.Craft{k, held, progress, turn}}, item)) ->
    M.No(G.taken(G.oven_take(k, held, progress, turn, item))):
  match used:
    case True{}:
      Empty.absurd(M.No(G.taken(G.oven_take(k, held, progress, turn, item))), M.clash(h))
    case False{}:
      %Equal.sym(Bool, G.needed(G.nth0(G.needs_of(k), item)), False{}, no) :
        M.No(G.taken(G.guard(_ && Nat.is_lt(G.nth0(held, item), G.cap_of(k)), G.Craft{k, G.more_at(held, item), progress, turn})))
      {==}

def no_span(to: Maybe<&2, B.Way>, f: B.From, +held: +List<Nat>, +tk: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +dir: Game.Rot, +item: Nat,
  h: M.Yes(D.no_link(to) && Bool.not(B.link_of(f)))) -> {G.span_take(to, held, tk, turn, buffer, count, had, dir, f, item) == None{} : Maybe<&2, G.Cell>}:
  match to f:
    case Some{+w} +g:
      Empty.absurd({G.span_take(Some{w}, held, tk, turn, buffer, count, had, dir, g, item) == None{} : Maybe<&2, G.Cell>}, M.clash(h))
    case None{} B.From{i, b, n, t, o, True{}}:
      Empty.absurd({G.span_take(None{}, held, tk, turn, buffer, count, had, dir, B.From{i, b, n, t, o, True{}}, item) == None{} : Maybe<&2, G.Cell>}, M.clash(h))
    case None{} B.From{i, b, n, t, o, False{}}:
      guard_no(Nat.is_lt(G.sum(held), 10n), G.Stock{G.more_at(held, item), tk, turn, buffer, count, had})

law dead_shut:
  for part: Maybe<&2, G.Part>
  for cell: Maybe<&2, G.Cell>
  for +dir: Game.Rot
  for +f: B.From
  for +item: Nat
  for +used: Bool
  for +h: M.Yes(D.dead_part(part, dir, f, used))
  for no: Refuses(used, cell, item)
  M.No(Mo.taker(part, cell, dir, f, item))

def dead_shut(part, cell, dir, f, item, used, h, no):
  match part cell:
    case None{} c:
      {==}
    case Some{G.Fixed{}} c:
      {==}
    case Some{G.Track{speed, +armored, +rot, front, aligned}} Some{G.Belt{+load, +low, nap}}:
      shut_none(G.belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low), no_belt(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, h))
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Craft{+k, +held, +progress, +turn}}:
      no_need(used, k, held, progress, turn, item, h, no)
    case Some{G.Span{phase, powered, +to, open, near}} Some{G.Stock{+held, +tk, +turn, +buffer, +count, +had}}:
      shut_none(G.span_take(to, held, tk, turn, buffer, count, had, dir, f, item), no_span(to, f, held, tk, turn, buffer, count, had, dir, item, h))
    case Some{G.Sink{goal}} c:
      Empty.absurd(M.No(True{}), M.clash(h))
    case Some{G.Gate{x0, x1, x2}} c:
      {==}
    case Some{G.Lifter{x0, x1, x2, x3, x4}} c:
      {==}
    case Some{G.Hub{+x0}} +c:
      Empty.absurd(M.No(Mo.taker(Some{G.Hub{x0}}, c, dir, f, item)), M.clash(h))
    case Some{G.Cross{+x0}} +c:
      Empty.absurd(M.No(Mo.taker(Some{G.Cross{x0}}, c, dir, f, item)), M.clash(h))
    case Some{G.Stack{+x0, +x1, +x2}} +c:
      Empty.absurd(M.No(Mo.taker(Some{G.Stack{x0, x1, x2}}, c, dir, f, item)), M.clash(h))
    case Some{G.Track{speed, armored, rot, front, aligned}} None{}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Craft{u0, u1, u2, u3}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Held{u0, u1, u2, u3, u4}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Lanes{u0, u1, u2, u3, u4}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Stock{u0, u1, u2, u3, u4, u5}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Flips{u0, u1, u2, u3}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Lift{u0, u1, u2}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Tray{u0, u1, u2, u3, u4, u5}}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}} Some{G.Still{}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} None{}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Belt{u0, u1, u2}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Held{u0, u1, u2, u3, u4}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Lanes{u0, u1, u2, u3, u4}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Stock{u0, u1, u2, u3, u4, u5}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Flips{u0, u1, u2, u3}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Lift{u0, u1, u2}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Tray{u0, u1, u2, u3, u4, u5}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Still{}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} None{}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Belt{u0, u1, u2}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Craft{u0, u1, u2, u3}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Held{u0, u1, u2, u3, u4}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Lanes{u0, u1, u2, u3, u4}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Flips{u0, u1, u2, u3}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Lift{u0, u1, u2}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Tray{u0, u1, u2, u3, u4, u5}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}} Some{G.Still{}}:
      {==}

# An item that makers need: nothing to know about the maker there.
def dead_used(+part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +h: M.Yes(D.dead_part(part, dir, f, True{}))) -> M.No(Mo.taker(part, cell, dir, f, item)):
  dead_shut(part, cell, dir, f, item, True{}, h, Unit{})

def every_in(+q: D.Test, es: +List<Mo.Door>, +e: Mo.Door, +h: M.Yes(D.every(q, es)), i: Mo.In(e, es)) -> M.Yes(D.passes(q, e)):
  match es:
    case Nil{}:
      Empty.absurd(M.Yes(D.passes(q, e)), i)
    case Con{+x, +r}:
      match i:
        case Inl{y}:
          %y : M.Yes(D.passes(q, _))
          M.left(D.passes(q, x), D.every(q, r), h)
        case Inr{j}:
          every_in(q, r, e, M.right(D.passes(q, x), D.every(q, r), h), j)
